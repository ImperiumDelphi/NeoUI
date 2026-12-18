unit NeoUI.TextToSpeech.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Speech,
   Androidapi.Helpers,
   NeoUI.TextToSpeech.Provider;

type
   TNeoTextToSpeechAndroid = class;

   TNeoTTSInitListener = class(TJavaLocal, JTextToSpeech_OnInitListener)
   private
      [Weak] FOwner : TNeoTextToSpeechAndroid;
   public
      constructor Create(aOwner: TNeoTextToSpeechAndroid);
      procedure onInit(status: Integer); cdecl;
   end;

   TNeoTTSUtteranceListener = class(TJavaLocal, JTextToSpeech_OnUtteranceCompletedListener)
   private
      [Weak] FOwner : TNeoTextToSpeechAndroid;
   public
      constructor Create(aOwner: TNeoTextToSpeechAndroid);
      procedure onUtteranceCompleted(utteranceId: JString); cdecl;
   end;

   TNeoTextToSpeechAndroid = class(TInterfacedObject, INeoTextToSpeechProvider)
   private
      FLanguage    : string;
      FRate        : Single;
      FPitch       : Single;
      FReady       : Boolean;
      FPendingText : string;
      FTTS         : JTextToSpeech;
      FInitListener : JTextToSpeech_OnInitListener;
      FDoneListener : JTextToSpeech_OnUtteranceCompletedListener;
      FParams      : JHashMap;
      FOnStart     : TProc;
      FOnDone      : TProc;
      FOnError     : TProc<string>;
      procedure ApplyVoiceSettings;
      procedure SpeakInternal(const aText: string);
      procedure NotifyStart;
      procedure NotifyDone;
      procedure NotifyError(const aMsg: string);
   public
      constructor Create(const aOnStart, aOnDone: TProc; const aOnError: TProc<string>);
      destructor Destroy; override;

      procedure SetLanguage(const aLocale: string);
      procedure SetRate(const aValue: Single);
      procedure SetPitch(const aValue: Single);
      procedure Speak(const aText: string);
      procedure Stop;
      function IsSpeaking: Boolean;

      procedure HandleInit(const aStatus: Integer);
      procedure HandleUtteranceCompleted;
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}

{ TNeoTTSInitListener }

constructor TNeoTTSInitListener.Create(aOwner: TNeoTextToSpeechAndroid);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoTTSInitListener.onInit(status: Integer);
begin
if FOwner <> nil then
   FOwner.HandleInit(status);
end;

{ TNeoTTSUtteranceListener }

constructor TNeoTTSUtteranceListener.Create(aOwner: TNeoTextToSpeechAndroid);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoTTSUtteranceListener.onUtteranceCompleted(utteranceId: JString);
begin
if FOwner <> nil then
   FOwner.HandleUtteranceCompleted;
end;

{ TNeoTextToSpeechAndroid }

constructor TNeoTextToSpeechAndroid.Create(const aOnStart, aOnDone: TProc; const aOnError: TProc<string>);
begin
inherited Create;
FOnStart  := aOnStart;
FOnDone   := aOnDone;
FOnError  := aOnError;
FLanguage := 'pt-BR';
FRate     := 1.0;
FPitch    := 1.0;
FReady    := False;
FInitListener := TNeoTTSInitListener.Create(Self);
FDoneListener := TNeoTTSUtteranceListener.Create(Self);
FTTS := TJTextToSpeech.JavaClass.init(TAndroidHelper.Context, FInitListener);
end;

destructor TNeoTextToSpeechAndroid.Destroy;
begin
Stop;
if FTTS <> nil then
   begin
   try
      FTTS.shutdown;
   except
   end;
   FTTS := nil;
   end;
FInitListener := nil;
FDoneListener := nil;
FParams := nil;
inherited;
end;

procedure TNeoTextToSpeechAndroid.NotifyStart;
begin
if Assigned(FOnStart) then
   FOnStart();
end;

procedure TNeoTextToSpeechAndroid.NotifyDone;
begin
if Assigned(FOnDone) then
   FOnDone();
end;

procedure TNeoTextToSpeechAndroid.NotifyError(const aMsg: string);
begin
if Assigned(FOnError) then
   FOnError(aMsg);
end;

procedure TNeoTextToSpeechAndroid.HandleInit(const aStatus: Integer);
begin
if aStatus = TJTextToSpeech.JavaClass.SUCCESS then
   begin
   FReady := True;
   FParams := TJHashMap.Create;
   FParams.put(TJTextToSpeech_Engine.JavaClass.KEY_PARAM_UTTERANCE_ID,
      StringToJString('NeoUITTS'));
   FTTS.setOnUtteranceCompletedListener(FDoneListener);
   ApplyVoiceSettings;
   if FPendingText <> '' then
      begin
      SpeakInternal(FPendingText);
      FPendingText := '';
      end;
   end
else
   NotifyError('TextToSpeech engine failed to initialize');
end;

procedure TNeoTextToSpeechAndroid.HandleUtteranceCompleted;
begin
NotifyDone;
end;

procedure TNeoTextToSpeechAndroid.ApplyVoiceSettings;
var
   LParts : TArray<string>;
   LLoc   : JLocale;
begin
if (FTTS = nil) or (not FReady) then
   Exit;

if FLanguage.Contains('-') or FLanguage.Contains('_') then
   begin
   LParts := FLanguage.Replace('_', '-').Split(['-']);
   if Length(LParts) >= 2 then
      LLoc := TJLocale.JavaClass.init(StringToJString(LParts[0]), StringToJString(LParts[1]))
   else
      LLoc := TJLocale.JavaClass.init(StringToJString(FLanguage));
   end
else
   LLoc := TJLocale.JavaClass.init(StringToJString(FLanguage));

FTTS.setLanguage(LLoc);
FTTS.setSpeechRate(FRate);
FTTS.setPitch(FPitch);
end;

procedure TNeoTextToSpeechAndroid.SetLanguage(const aLocale: string);
begin
FLanguage := aLocale;
ApplyVoiceSettings;
end;

procedure TNeoTextToSpeechAndroid.SetRate(const aValue: Single);
begin
FRate := aValue;
if (FTTS <> nil) and FReady then
   FTTS.setSpeechRate(FRate);
end;

procedure TNeoTextToSpeechAndroid.SetPitch(const aValue: Single);
begin
FPitch := aValue;
if (FTTS <> nil) and FReady then
   FTTS.setPitch(FPitch);
end;

procedure TNeoTextToSpeechAndroid.SpeakInternal(const aText: string);
var
   LResult : Integer;
begin
ApplyVoiceSettings;
NotifyStart;
LResult := FTTS.speak(StringToJString(aText), TJTextToSpeech.JavaClass.QUEUE_FLUSH, FParams);
if LResult <> TJTextToSpeech.JavaClass.SUCCESS then
   NotifyError('TextToSpeech.speak failed');
end;

procedure TNeoTextToSpeechAndroid.Speak(const aText: string);
begin
if aText = '' then
   Exit;
if not FReady then
   begin
   FPendingText := aText;
   Exit;
   end;
SpeakInternal(aText);
end;

procedure TNeoTextToSpeechAndroid.Stop;
begin
FPendingText := '';
if FTTS <> nil then
   FTTS.stop;
end;

function TNeoTextToSpeechAndroid.IsSpeaking: Boolean;
begin
Result := (FTTS <> nil) and FTTS.isSpeaking;
end;

{$ENDIF}

end.
