unit NeoUI.SpeechRecognizer.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Permissions,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Os,
   Androidapi.JNI.Speech,
   Androidapi.Helpers,
   NeoUI.SpeechRecognizer.Provider;

type
   TNeoSpeechRecognizerAndroid = class;

   TNeoRecognitionListener = class(TJavaLocal, JRecognitionListener)
   private
      [Weak] FOwner : TNeoSpeechRecognizerAndroid;
   public
      constructor Create(aOwner: TNeoSpeechRecognizerAndroid);
      procedure onBeginningOfSpeech; cdecl;
      procedure onBufferReceived(buffer: TJavaArray<Byte>); cdecl;
      procedure onEndOfSegmentedSession; cdecl;
      procedure onEndOfSpeech; cdecl;
      procedure onError(error: Integer); cdecl;
      procedure onEvent(eventType: Integer; params: JBundle); cdecl;
      procedure onLanguageDetection(results: JBundle); cdecl;
      procedure onPartialResults(partialResults: JBundle); cdecl;
      procedure onReadyForSpeech(params: JBundle); cdecl;
      procedure onResults(results: JBundle); cdecl;
      procedure onRmsChanged(rmsdB: Single); cdecl;
      procedure onSegmentResults(segmentResults: JBundle); cdecl;
   end;

   TNeoSpeechRecognizerAndroid = class(TInterfacedObject, INeoSpeechRecognizerProvider)
   private
      FLanguage     : string;
      FContinuous   : Boolean;
      FIsListening  : Boolean;
      FWantListen   : Boolean;
      FRecognizer   : JSpeechRecognizer;
      FListener     : JRecognitionListener;
      FOnTranscription : TProc<string, Boolean>;
      FOnError         : TProc<string>;
      FOnRMS           : TProc<Single>;
      FPermissionAudio : string;
      procedure EnsureRecognizer;
      procedure InternalStartListening;
      procedure DestroyRecognizer;
      function  BundleFirstResult(const aBundle: JBundle): string;
      function  ErrorToMessage(const aError: Integer): string;
      procedure NotifyTranscription(const aText: string; const aIsFinal: Boolean);
      procedure NotifyError(const aMsg: string);
      procedure NotifyRMS(const aRms: Single);
      procedure MaybeRestart;
   public
      constructor Create(const aOnTranscription: TProc<string, Boolean>;
         const aOnError: TProc<string>; const aOnRMS: TProc<Single>);
      destructor Destroy; override;

      procedure SetLanguage(const aLocale: string);
      procedure SetContinuous(const aValue: Boolean);
      procedure Start;
      procedure Stop;
      procedure Cancel;
      procedure Pause;
      procedure Resume;
      function IsListening: Boolean;

      procedure HandleResults(const aBundle: JBundle; const aIsFinal: Boolean);
      procedure HandleError(const aError: Integer);
      procedure HandleRMS(const aRms: Single);
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}

{ TNeoRecognitionListener }

constructor TNeoRecognitionListener.Create(aOwner: TNeoSpeechRecognizerAndroid);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoRecognitionListener.onBeginningOfSpeech;
begin
end;

procedure TNeoRecognitionListener.onBufferReceived(buffer: TJavaArray<Byte>);
begin
end;

procedure TNeoRecognitionListener.onEndOfSegmentedSession;
begin
end;

procedure TNeoRecognitionListener.onEndOfSpeech;
begin
end;

procedure TNeoRecognitionListener.onError(error: Integer);
begin
if FOwner <> nil then
   FOwner.HandleError(error);
end;

procedure TNeoRecognitionListener.onEvent(eventType: Integer; params: JBundle);
begin
end;

procedure TNeoRecognitionListener.onLanguageDetection(results: JBundle);
begin
end;

procedure TNeoRecognitionListener.onPartialResults(partialResults: JBundle);
begin
if FOwner <> nil then
   FOwner.HandleResults(partialResults, False);
end;

procedure TNeoRecognitionListener.onReadyForSpeech(params: JBundle);
begin
end;

procedure TNeoRecognitionListener.onResults(results: JBundle);
begin
if FOwner <> nil then
   FOwner.HandleResults(results, True);
end;

procedure TNeoRecognitionListener.onRmsChanged(rmsdB: Single);
begin
if FOwner <> nil then
   FOwner.HandleRMS(rmsdB);
end;

procedure TNeoRecognitionListener.onSegmentResults(segmentResults: JBundle);
begin
end;

{ TNeoSpeechRecognizerAndroid }

constructor TNeoSpeechRecognizerAndroid.Create(const aOnTranscription: TProc<string, Boolean>;
   const aOnError: TProc<string>; const aOnRMS: TProc<Single>);
begin
inherited Create;
FOnTranscription := aOnTranscription;
FOnError         := aOnError;
FOnRMS           := aOnRMS;
FLanguage        := 'pt-BR';
FContinuous      := False;
FIsListening     := False;
FWantListen      := False;
FPermissionAudio := 'android.permission.RECORD_AUDIO';
end;

destructor TNeoSpeechRecognizerAndroid.Destroy;
begin
Cancel;
DestroyRecognizer;
inherited;
end;

procedure TNeoSpeechRecognizerAndroid.SetLanguage(const aLocale: string);
begin
FLanguage := aLocale;
end;

procedure TNeoSpeechRecognizerAndroid.SetContinuous(const aValue: Boolean);
begin
FContinuous := aValue;
end;

function TNeoSpeechRecognizerAndroid.IsListening: Boolean;
begin
Result := FIsListening;
end;

procedure TNeoSpeechRecognizerAndroid.NotifyTranscription(const aText: string; const aIsFinal: Boolean);
begin
if Assigned(FOnTranscription) and (aText <> '') then
   FOnTranscription(aText, aIsFinal);
end;

procedure TNeoSpeechRecognizerAndroid.NotifyError(const aMsg: string);
begin
if Assigned(FOnError) then
   FOnError(aMsg);
end;

procedure TNeoSpeechRecognizerAndroid.NotifyRMS(const aRms: Single);
begin
if Assigned(FOnRMS) then
   FOnRMS(aRms);
end;

function TNeoSpeechRecognizerAndroid.BundleFirstResult(const aBundle: JBundle): string;
var
   LMatches : JArrayList;
   LObj     : JObject;
begin
Result := '';
if aBundle = nil then
   Exit;
LMatches := aBundle.getStringArrayList(TJSpeechRecognizer.JavaClass.RESULTS_RECOGNITION);
if (LMatches = nil) or (LMatches.size = 0) then
   Exit;
LObj := LMatches.get(0);
if LObj <> nil then
   Result := JStringToString(TJString.Wrap(TAndroidHelper.JObjectToID(LObj)));
end;

function TNeoSpeechRecognizerAndroid.ErrorToMessage(const aError: Integer): string;
begin
{ JavaClass.ERROR_* não são constantes de compilação — não usar em case. }
if aError = TJSpeechRecognizer.JavaClass.ERROR_AUDIO                    then Result := 'SpeechRecognizer: audio error'                    else
if aError = TJSpeechRecognizer.JavaClass.ERROR_CLIENT                   then Result := 'SpeechRecognizer: client error'                   else
if aError = TJSpeechRecognizer.JavaClass.ERROR_INSUFFICIENT_PERMISSIONS then Result := 'SpeechRecognizer: RECORD_AUDIO permission denied' else
if aError = TJSpeechRecognizer.JavaClass.ERROR_NETWORK                  then Result := 'SpeechRecognizer: network error'                  else
if aError = TJSpeechRecognizer.JavaClass.ERROR_NETWORK_TIMEOUT          then Result := 'SpeechRecognizer: network timeout'                else
if aError = TJSpeechRecognizer.JavaClass.ERROR_NO_MATCH                 then Result := 'SpeechRecognizer: no match'                       else
if aError = TJSpeechRecognizer.JavaClass.ERROR_RECOGNIZER_BUSY          then Result := 'SpeechRecognizer: busy'                           else
if aError = TJSpeechRecognizer.JavaClass.ERROR_SERVER                   then Result := 'SpeechRecognizer: server error'                   else
if aError = TJSpeechRecognizer.JavaClass.ERROR_SPEECH_TIMEOUT           then Result := 'SpeechRecognizer: speech timeout'
else
   Result := Format('SpeechRecognizer: error %d', [aError]);
end;

procedure TNeoSpeechRecognizerAndroid.EnsureRecognizer;
begin
if FRecognizer <> nil then
   Exit;
if not TJSpeechRecognizer.JavaClass.isRecognitionAvailable(TAndroidHelper.Context) then
   raise Exception.Create('Speech recognition not available on this device');
FListener   := TNeoRecognitionListener.Create(Self);
FRecognizer := TJSpeechRecognizer.JavaClass.createSpeechRecognizer(TAndroidHelper.Context);
FRecognizer.setRecognitionListener(FListener);
end;

procedure TNeoSpeechRecognizerAndroid.DestroyRecognizer;
begin
if FRecognizer <> nil then
   begin
   try
      FRecognizer.destroy;
   except
   end;
   FRecognizer := nil;
   end;
FListener := nil;
end;

procedure TNeoSpeechRecognizerAndroid.InternalStartListening;
var
   LIntent : JIntent;
begin
EnsureRecognizer;
LIntent := TJIntent.JavaClass.init(TJRecognizerIntent.JavaClass.ACTION_RECOGNIZE_SPEECH);
LIntent.putExtra(TJRecognizerIntent.JavaClass.EXTRA_LANGUAGE_MODEL,
   TJRecognizerIntent.JavaClass.LANGUAGE_MODEL_FREE_FORM);
LIntent.putExtra(TJRecognizerIntent.JavaClass.EXTRA_PARTIAL_RESULTS, True);
if FLanguage <> '' then
   LIntent.putExtra(TJRecognizerIntent.JavaClass.EXTRA_LANGUAGE, StringToJString(FLanguage))
else
   LIntent.putExtra(TJRecognizerIntent.JavaClass.EXTRA_LANGUAGE,
      TJLocale.JavaClass.getDefault.toString);
FRecognizer.startListening(LIntent);
FIsListening := True;
end;

procedure TNeoSpeechRecognizerAndroid.Start;
begin
FWantListen := True;
PermissionsService.RequestPermissions([FPermissionAudio],
   procedure(const APermissions: TClassicStringDynArray;
      const AGrantResults: TClassicPermissionStatusDynArray)
   begin
   if (Length(AGrantResults) > 0) and (AGrantResults[0] = TPermissionStatus.Granted) then
      begin
      if not FWantListen then
         Exit;
      try
         InternalStartListening;
      except
         on E: Exception do
            begin
            FIsListening := False;
            NotifyError(E.Message);
            end;
      end;
      end
   else
      begin
      FWantListen  := False;
      FIsListening := False;
      NotifyError('Audio record permission not granted');
      end;
   end);
end;

procedure TNeoSpeechRecognizerAndroid.Stop;
begin
FWantListen := False;
if FRecognizer <> nil then
   begin
   try
      FRecognizer.stopListening;
   except
   end;
   end;
FIsListening := False;
end;

procedure TNeoSpeechRecognizerAndroid.Cancel;
begin
FWantListen := False;
if FRecognizer <> nil then
   begin
   try
      FRecognizer.cancel;
   except
   end;
   end;
FIsListening := False;
end;

procedure TNeoSpeechRecognizerAndroid.Pause;
begin
{ Headless SpeechRecognizer has no pause — treat as Stop. }
Stop;
end;

procedure TNeoSpeechRecognizerAndroid.Resume;
begin
if FWantListen then
   Exit;
Start;
end;

procedure TNeoSpeechRecognizerAndroid.MaybeRestart;
begin
if FWantListen and FContinuous then
   begin
   TThread.Queue(nil,
      procedure
      begin
      if FWantListen and FContinuous then
         try
            InternalStartListening;
         except
            on E: Exception do
               NotifyError(E.Message);
         end;
      end);
   end
else
   FIsListening := False;
end;

procedure TNeoSpeechRecognizerAndroid.HandleResults(const aBundle: JBundle; const aIsFinal: Boolean);
var
   LText : string;
begin
LText := BundleFirstResult(aBundle);
NotifyTranscription(LText, aIsFinal);
if aIsFinal then
   MaybeRestart;
end;

procedure TNeoSpeechRecognizerAndroid.HandleError(const aError: Integer);
begin
{ NO_MATCH / TIMEOUT are soft in continuous mode — restart without surfacing. }
if FWantListen and FContinuous and
   ((aError = TJSpeechRecognizer.JavaClass.ERROR_NO_MATCH) or
    (aError = TJSpeechRecognizer.JavaClass.ERROR_SPEECH_TIMEOUT)) then
   begin
   MaybeRestart;
   Exit;
   end;

NotifyError(ErrorToMessage(aError));

if FWantListen and FContinuous and
   (aError <> TJSpeechRecognizer.JavaClass.ERROR_INSUFFICIENT_PERMISSIONS) and
   (aError <> TJSpeechRecognizer.JavaClass.ERROR_CLIENT) then
   MaybeRestart
else
   begin
   if not FContinuous then
      FWantListen := False;
   FIsListening := False;
   end;
end;

procedure TNeoSpeechRecognizerAndroid.HandleRMS(const aRms: Single);
begin
NotifyRMS(aRms);
end;

{$ENDIF}

end.
