unit NeoUI.SpeechRecognizer.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   Macapi.ObjectiveC,
   Macapi.Helpers,
   iOSapi.Foundation,
   iOSapi.AVFoundation,
   DW.iOSapi.Speech,
   DW.iOSapi.AVFoundation,
   NeoUI.SpeechRecognizer.Provider;

type
   TNeoSpeechRecognizerIOS = class(TInterfacedObject, INeoSpeechRecognizerProvider)
   private
      FLanguage        : string;
      FContinuous      : Boolean;
      FIsListening     : Boolean;
      FWantListen      : Boolean;
      FPendingStart    : Boolean;
      FAudioEngine     : AVAudioEngine;
      FInputNode       : AVAudioInputNode;
      FRecognizer      : SFSpeechRecognizer;
      FRequest         : SFSpeechAudioBufferRecognitionRequest;
      FTask            : SFSpeechRecognitionTask;
      FOnTranscription : TProc<string, Boolean>;
      FOnError         : TProc<string>;
      FOnRMS           : TProc<Single>;
      procedure EnsureRecognizer;
      procedure DoStartRecording;
      procedure DoStopRecording(const aCancel: Boolean);
      procedure InputNodeInstallTapOnBusHandler(buffer: AVAudioPCMBuffer; when: AVAudioTime);
      procedure RecognitionResultHandler(result: SFSpeechRecognitionResult; error: NSError);
      procedure SpeechAuthHandler(status: SFSpeechRecognizerAuthorizationStatus);
      procedure MicAuthHandler(granted: Boolean);
      procedure RequestAuthorizationsThenStart;
      procedure NotifyTranscription(const aText: string; const aIsFinal: Boolean);
      procedure NotifyError(const aMsg: string);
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
   end;
{$ENDIF}

implementation

{$IFDEF IOS}

{ TNeoSpeechRecognizerIOS }

constructor TNeoSpeechRecognizerIOS.Create(const aOnTranscription: TProc<string, Boolean>;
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
FPendingStart    := False;
end;

destructor TNeoSpeechRecognizerIOS.Destroy;
begin
Cancel;
if FRecognizer <> nil then
   begin
   FRecognizer.release;
   FRecognizer := nil;
   end;
if FAudioEngine <> nil then
   begin
   FAudioEngine.release;
   FAudioEngine := nil;
   end;
inherited;
end;

procedure TNeoSpeechRecognizerIOS.SetLanguage(const aLocale: string);
begin
FLanguage := aLocale;
if FRecognizer <> nil then
   begin
   FRecognizer.release;
   FRecognizer := nil;
   end;
end;

procedure TNeoSpeechRecognizerIOS.SetContinuous(const aValue: Boolean);
begin
FContinuous := aValue;
end;

function TNeoSpeechRecognizerIOS.IsListening: Boolean;
begin
Result := FIsListening;
end;

procedure TNeoSpeechRecognizerIOS.NotifyTranscription(const aText: string; const aIsFinal: Boolean);
begin
if Assigned(FOnTranscription) and (aText <> '') then
   FOnTranscription(aText, aIsFinal);
end;

procedure TNeoSpeechRecognizerIOS.NotifyError(const aMsg: string);
begin
if Assigned(FOnError) then
   FOnError(aMsg);
end;

procedure TNeoSpeechRecognizerIOS.EnsureRecognizer;
var
   LLocale : NSLocale;
begin
if FRecognizer <> nil then
   Exit;
FRecognizer := TSFSpeechRecognizer.Create;
if FLanguage <> '' then
   LLocale := TNSLocale.Wrap(TNSLocale.OCClass.localeWithLocaleIdentifier(StrToNSStr(FLanguage)))
else
   LLocale := TNSLocale.Wrap(TNSLocale.OCClass.currentLocale);
FRecognizer.initWithLocale(LLocale);
end;

procedure TNeoSpeechRecognizerIOS.InputNodeInstallTapOnBusHandler(buffer: AVAudioPCMBuffer; when: AVAudioTime);
begin
if FRequest <> nil then
   FRequest.appendAudioPCMBuffer(buffer);
end;

procedure TNeoSpeechRecognizerIOS.RecognitionResultHandler(result: SFSpeechRecognitionResult; error: NSError);
var
   LText    : string;
   LIsFinal : Boolean;
begin
if not FWantListen then
   Exit;

if error <> nil then
   begin
   NotifyError(NSStrToStr(error.localizedDescription));
   DoStopRecording(False);
   MaybeRestart;
   Exit;
   end;

if result = nil then
   Exit;

LText    := NSStrToStr(result.bestTranscription.formattedString);
LIsFinal := result.isFinal;
NotifyTranscription(LText, LIsFinal);

if LIsFinal then
   begin
   DoStopRecording(False);
   MaybeRestart;
   end;
end;

procedure TNeoSpeechRecognizerIOS.DoStartRecording;
var
   LSession : AVAudioSession;
   LPointer : Pointer;
begin
LPointer := nil;
EnsureRecognizer;

if not FRecognizer.isAvailable then
   begin
   NotifyError('Speech recognition not available');
   FWantListen  := False;
   FIsListening := False;
   Exit;
   end;

if FAudioEngine = nil then
   FAudioEngine := TAVAudioEngine.Create;

LSession := TAVAudioSession.OCClass.sharedInstance;
LSession.setCategory(AVAudioSessionCategoryRecord, @LPointer);
LSession.setActive(True, @LPointer);

FRequest := TSFSpeechAudioBufferRecognitionRequest.Create;
FRequest.setShouldReportPartialResults(True);
FInputNode := FAudioEngine.inputNode;
FTask := FRecognizer.recognitionTaskWithRequest(FRequest, RecognitionResultHandler);
FInputNode.installTapOnBus(0, 4096, FInputNode.outputFormatForBus(0), InputNodeInstallTapOnBusHandler);
FAudioEngine.prepare;
if not FAudioEngine.startAndReturnError(@LPointer) then
   begin
   NotifyError('Failed to start AVAudioEngine');
   DoStopRecording(True);
   Exit;
   end;
FIsListening := True;
end;

procedure TNeoSpeechRecognizerIOS.DoStopRecording(const aCancel: Boolean);
begin
if (FAudioEngine <> nil) and FAudioEngine.isRunning then
   begin
   FAudioEngine.stop;
   if FRequest <> nil then
      FRequest.endAudio;
   end;

if FInputNode <> nil then
   begin
   try
      FInputNode.removeTapOnBus(0);
   except
   end;
   end;

if aCancel and (FTask <> nil) then
   FTask.cancel;

FRequest     := nil;
FTask        := nil;
FInputNode   := nil;
FIsListening := False;
end;

procedure TNeoSpeechRecognizerIOS.MaybeRestart;
begin
if FWantListen and FContinuous then
   TThread.Queue(nil,
      procedure
      begin
      if FWantListen and FContinuous and (not FIsListening) then
         try
            DoStartRecording;
         except
            on E: Exception do
               NotifyError(E.Message);
         end;
      end)
else
   FWantListen := False;
end;

procedure TNeoSpeechRecognizerIOS.MicAuthHandler(granted: Boolean);
begin
TThread.Queue(nil,
   procedure
   begin
   if not granted then
      begin
      FPendingStart := False;
      FWantListen   := False;
      NotifyError('Microphone permission denied');
      Exit;
      end;
   if FPendingStart and FWantListen then
      begin
      FPendingStart := False;
      try
         DoStartRecording;
      except
         on E: Exception do
            NotifyError(E.Message);
      end;
      end;
   end);
end;

procedure TNeoSpeechRecognizerIOS.SpeechAuthHandler(status: SFSpeechRecognizerAuthorizationStatus);
begin
TThread.Queue(nil,
   procedure
   begin
   if status <> SFSpeechRecognizerAuthorizationStatusAuthorized then
      begin
      FPendingStart := False;
      FWantListen   := False;
      NotifyError('Speech recognition permission denied');
      Exit;
      end;

   case TAVCaptureDevice.OCClass.authorizationStatusForMediaType(AVMediaTypeAudio) of
      AVAuthorizationStatusAuthorized:
         begin
         if FPendingStart and FWantListen then
            begin
            FPendingStart := False;
            try
               DoStartRecording;
            except
               on E: Exception do
                  NotifyError(E.Message);
            end;
            end;
         end;
      AVAuthorizationStatusNotDetermined:
         TAVCaptureDevice.OCClass.requestAccessForMediaType(AVMediaTypeAudio, MicAuthHandler);
   else
      begin
      FPendingStart := False;
      FWantListen   := False;
      NotifyError('Microphone permission denied');
      end;
   end;
   end);
end;

procedure TNeoSpeechRecognizerIOS.RequestAuthorizationsThenStart;
begin
FPendingStart := True;
case TSFSpeechRecognizer.OCClass.authorizationStatus of
   SFSpeechRecognizerAuthorizationStatusAuthorized:
      SpeechAuthHandler(SFSpeechRecognizerAuthorizationStatusAuthorized);
   SFSpeechRecognizerAuthorizationStatusNotDetermined:
      TSFSpeechRecognizer.OCClass.requestAuthorization(SpeechAuthHandler);
else
   begin
   FPendingStart := False;
   FWantListen   := False;
   NotifyError('Speech recognition permission denied');
   end;
end;
end;

procedure TNeoSpeechRecognizerIOS.Start;
begin
if FIsListening then
   Exit;
FWantListen := True;
RequestAuthorizationsThenStart;
end;

procedure TNeoSpeechRecognizerIOS.Stop;
begin
FWantListen   := False;
FPendingStart := False;
DoStopRecording(False);
end;

procedure TNeoSpeechRecognizerIOS.Cancel;
begin
FWantListen   := False;
FPendingStart := False;
DoStopRecording(True);
end;

procedure TNeoSpeechRecognizerIOS.Pause;
begin
Stop;
end;

procedure TNeoSpeechRecognizerIOS.Resume;
begin
Start;
end;

{$ENDIF}

end.
