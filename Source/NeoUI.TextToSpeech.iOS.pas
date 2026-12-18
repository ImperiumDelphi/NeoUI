unit NeoUI.TextToSpeech.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   System.Math,
   Macapi.ObjectiveC,
   Macapi.Helpers,
   iOSapi.Foundation,
   iOSapi.AVFoundation,
   DW.iOSapi.AVFAudio,
   NeoUI.TextToSpeech.Provider;

type
   TNeoTextToSpeechIOS = class;

   TNeoSpeechSynthesizerDelegate = class(TOCLocal, AVSpeechSynthesizerDelegate)
   private
      [Weak] FOwner : TNeoTextToSpeechIOS;
   public
      constructor Create(aOwner: TNeoTextToSpeechIOS);
      [MethodName('speechSynthesizer:didCancelSpeechUtterance:')]
      procedure speechSynthesizerDidCancelSpeechUtterance(synthesizer: AVSpeechSynthesizer;
         didCancelSpeechUtterance: AVSpeechUtterance); cdecl;
      [MethodName('speechSynthesizer:didContinueSpeechUtterance:')]
      procedure speechSynthesizerDidContinueSpeechUtterance(synthesizer: AVSpeechSynthesizer;
         didContinueSpeechUtterance: AVSpeechUtterance); cdecl;
      [MethodName('speechSynthesizer:didFinishSpeechUtterance:')]
      procedure speechSynthesizerDidFinishSpeechUtterance(synthesizer: AVSpeechSynthesizer;
         didFinishSpeechUtterance: AVSpeechUtterance); cdecl;
      [MethodName('speechSynthesizer:didPauseSpeechUtterance:')]
      procedure speechSynthesizerDidPauseSpeechUtterance(synthesizer: AVSpeechSynthesizer;
         didPauseSpeechUtterance: AVSpeechUtterance); cdecl;
      [MethodName('speechSynthesizer:didStartSpeechUtterance:')]
      procedure speechSynthesizerDidStartSpeechUtterance(synthesizer: AVSpeechSynthesizer;
         didStartSpeechUtterance: AVSpeechUtterance); cdecl;
      [MethodName('speechSynthesizer:willSpeakRangeOfSpeechString:utterance:')]
      procedure speechSynthesizerWillSpeakRangeOfSpeechString(synthesizer: AVSpeechSynthesizer;
         willSpeakRangeOfSpeechString: NSRange; utterance: AVSpeechUtterance); cdecl;
   end;

   TNeoTextToSpeechIOS = class(TInterfacedObject, INeoTextToSpeechProvider)
   private
      FLanguage     : string;
      FRate         : Single;
      FPitch        : Single;
      FSynth        : AVSpeechSynthesizer;
      FDelegate     : TNeoSpeechSynthesizerDelegate;
      FStarted      : Boolean;
      FOnStart      : TProc;
      FOnDone       : TProc;
      FOnError      : TProc<string>;
      procedure EnsureAudioSession;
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

      procedure HandleStarted;
      procedure HandleStopped;
   end;
{$ENDIF}

implementation

{$IFDEF IOS}

{ TNeoSpeechSynthesizerDelegate }

constructor TNeoSpeechSynthesizerDelegate.Create(aOwner: TNeoTextToSpeechIOS);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoSpeechSynthesizerDelegate.speechSynthesizerDidCancelSpeechUtterance(
   synthesizer: AVSpeechSynthesizer; didCancelSpeechUtterance: AVSpeechUtterance);
begin
if FOwner <> nil then
   FOwner.HandleStopped;
end;

procedure TNeoSpeechSynthesizerDelegate.speechSynthesizerDidContinueSpeechUtterance(
   synthesizer: AVSpeechSynthesizer; didContinueSpeechUtterance: AVSpeechUtterance);
begin
end;

procedure TNeoSpeechSynthesizerDelegate.speechSynthesizerDidFinishSpeechUtterance(
   synthesizer: AVSpeechSynthesizer; didFinishSpeechUtterance: AVSpeechUtterance);
begin
if FOwner <> nil then
   FOwner.HandleStopped;
end;

procedure TNeoSpeechSynthesizerDelegate.speechSynthesizerDidPauseSpeechUtterance(
   synthesizer: AVSpeechSynthesizer; didPauseSpeechUtterance: AVSpeechUtterance);
begin
end;

procedure TNeoSpeechSynthesizerDelegate.speechSynthesizerDidStartSpeechUtterance(
   synthesizer: AVSpeechSynthesizer; didStartSpeechUtterance: AVSpeechUtterance);
begin
if FOwner <> nil then
   FOwner.HandleStarted;
end;

procedure TNeoSpeechSynthesizerDelegate.speechSynthesizerWillSpeakRangeOfSpeechString(
   synthesizer: AVSpeechSynthesizer; willSpeakRangeOfSpeechString: NSRange;
   utterance: AVSpeechUtterance);
begin
if FOwner <> nil then
   FOwner.HandleStarted;
end;

{ TNeoTextToSpeechIOS }

constructor TNeoTextToSpeechIOS.Create(const aOnStart, aOnDone: TProc; const aOnError: TProc<string>);
begin
inherited Create;
FOnStart  := aOnStart;
FOnDone   := aOnDone;
FOnError  := aOnError;
FLanguage := 'pt-BR';
FRate     := 1.0;
FPitch    := 1.0;
FStarted  := False;
FSynth    := TAVSpeechSynthesizer.Create;
FDelegate := TNeoSpeechSynthesizerDelegate.Create(Self);
FSynth.setDelegate(FDelegate.GetObjectID);
end;

destructor TNeoTextToSpeechIOS.Destroy;
begin
Stop;
FreeAndNil(FDelegate);
if FSynth <> nil then
   begin
   FSynth.release;
   FSynth := nil;
   end;
inherited;
end;

procedure TNeoTextToSpeechIOS.NotifyStart;
begin
if Assigned(FOnStart) then
   FOnStart();
end;

procedure TNeoTextToSpeechIOS.NotifyDone;
begin
if Assigned(FOnDone) then
   FOnDone();
end;

procedure TNeoTextToSpeechIOS.NotifyError(const aMsg: string);
begin
if Assigned(FOnError) then
   FOnError(aMsg);
end;

procedure TNeoTextToSpeechIOS.HandleStarted;
begin
if FStarted then
   Exit;
FStarted := True;
NotifyStart;
end;

procedure TNeoTextToSpeechIOS.HandleStopped;
begin
FStarted := False;
NotifyDone;
end;

procedure TNeoTextToSpeechIOS.EnsureAudioSession;
var
   LSession : AVAudioSession;
   LPointer : Pointer;
begin
LPointer := nil;
LSession := TAVAudioSession.OCClass.sharedInstance;
LSession.setCategory(AVAudioSessionCategoryPlayback, @LPointer);
LSession.setActive(True, @LPointer);
end;

procedure TNeoTextToSpeechIOS.SetLanguage(const aLocale: string);
begin
FLanguage := aLocale;
end;

procedure TNeoTextToSpeechIOS.SetRate(const aValue: Single);
begin
FRate := aValue;
end;

procedure TNeoTextToSpeechIOS.SetPitch(const aValue: Single);
begin
FPitch := aValue;
end;

procedure TNeoTextToSpeechIOS.Speak(const aText: string);
var
   LUtterance : AVSpeechUtterance;
   LRate      : Single;
begin
if aText = '' then
   begin
   NotifyError('TextToSpeech: empty text');
   Exit;
   end;

Stop;
EnsureAudioSession;
FStarted := False;

LUtterance := TAVSpeechUtterance.Wrap(
   TAVSpeechUtterance.OCClass.speechUtteranceWithString(StrToNSStr(aText)));

{ API Rate 1.0 ~= default ~0.5 on iOS }
LRate := EnsureRange(0.5 * FRate, 0.0, 1.0);
LUtterance.setRate(LRate);
LUtterance.setPitchMultiplier(EnsureRange(FPitch, 0.5, 2.0));

if FLanguage <> '' then
   LUtterance.setVoice(TAVSpeechSynthesisVoice.OCClass.voiceWithLanguage(StrToNSStr(FLanguage)));

FSynth.speakUtterance(LUtterance);
end;

procedure TNeoTextToSpeechIOS.Stop;
begin
if (FSynth <> nil) and FSynth.isSpeaking then
   FSynth.stopSpeakingAtBoundary(AVSpeechBoundaryImmediate);
FStarted := False;
end;

function TNeoTextToSpeechIOS.IsSpeaking: Boolean;
begin
Result := (FSynth <> nil) and FSynth.isSpeaking;
end;

{$ENDIF}

end.
