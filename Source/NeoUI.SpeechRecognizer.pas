unit NeoUI.SpeechRecognizer;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.SpeechRecognizer.Provider;

type
   TNeoSpeechRecognizer = class(TInterfacedObject, INeoSpeechRecognizer)
   private
      FProvider        : INeoSpeechRecognizerProvider;
      FLanguage        : string;
      FContinuous      : Boolean;
      FOnTranscription : TProc<string, Boolean>;
      FOnError         : TProc<string>;
      FOnRMS           : TProc<Single>;
      procedure CheckProvider;
   protected
      procedure DoTranscription(const aText: string; const aIsFinal: Boolean);
      procedure DoError(const aErrorMsg: string);
      procedure DoRMS(const aRms: Single);
   public
      constructor Create;
      destructor Destroy; override;

      { INeoSpeechRecognizer }
      function Language(const aLocale: string): INeoSpeechRecognizer;
      function Continuous(const aValue: Boolean = True): INeoSpeechRecognizer;
      function OnTranscription(const aProc: TProc<string, Boolean>): INeoSpeechRecognizer;
      function OnError(const aProc: TProc<string>): INeoSpeechRecognizer;
      function OnRMS(const aProc: TProc<Single>): INeoSpeechRecognizer;
      procedure Start;
      procedure Stop;
      procedure Cancel;
      procedure Pause;
      procedure Resume;
      function IsListening: Boolean;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.SpeechRecognizer.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.SpeechRecognizer.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.SpeechRecognizer.Windows,
   {$ENDIF}
   System.Threading;

constructor TNeoSpeechRecognizer.Create;
begin
inherited Create;
FLanguage   := 'pt-BR';
FContinuous := False;
FProvider   := nil;

{$IFDEF ANDROID}
FProvider := TNeoSpeechRecognizerAndroid.Create(
   procedure(A: string; B: Boolean) begin Self.DoTranscription(A, B); end,
   procedure(A: string) begin Self.DoError(A); end,
   procedure(A: Single) begin Self.DoRMS(A); end);
{$ENDIF}
{$IFDEF IOS}
FProvider := TNeoSpeechRecognizerIOS.Create(
   procedure(A: string; B: Boolean) begin Self.DoTranscription(A, B); end,
   procedure(A: string) begin Self.DoError(A); end,
   procedure(A: Single) begin Self.DoRMS(A); end);
{$ENDIF}
{$IFDEF MSWINDOWS}
FProvider := TNeoSpeechRecognizerWindows.Create(
   procedure(A: string; B: Boolean) begin Self.DoTranscription(A, B); end,
   procedure(A: string) begin Self.DoError(A); end,
   procedure(A: Single) begin Self.DoRMS(A); end);
{$ENDIF}

if FProvider <> nil then
   begin
   FProvider.SetLanguage(FLanguage);
   FProvider.SetContinuous(FContinuous);
   end;
end;

destructor TNeoSpeechRecognizer.Destroy;
begin
if (FProvider <> nil) and FProvider.IsListening then
   Cancel;
FProvider := nil;
inherited Destroy;
end;

procedure TNeoSpeechRecognizer.CheckProvider;
begin
if FProvider = nil then
   raise Exception.Create('Speech Recognizer provider not supported on this platform.');
end;

procedure TNeoSpeechRecognizer.DoTranscription(const aText: string; const aIsFinal: Boolean);
begin
if not Assigned(FOnTranscription) then
   Exit;
TThread.Queue(nil,
   procedure
   begin
   if Assigned(FOnTranscription) then
      FOnTranscription(aText, aIsFinal);
   end);
end;

procedure TNeoSpeechRecognizer.DoError(const aErrorMsg: string);
begin
if not Assigned(FOnError) then
   Exit;
TThread.Queue(nil,
   procedure
   begin
   if Assigned(FOnError) then
      FOnError(aErrorMsg);
   end);
end;

procedure TNeoSpeechRecognizer.DoRMS(const aRms: Single);
begin
if not Assigned(FOnRMS) then
   Exit;
TThread.Queue(nil,
   procedure
   begin
   if Assigned(FOnRMS) then
      FOnRMS(aRms);
   end);
end;

function TNeoSpeechRecognizer.Language(const aLocale: string): INeoSpeechRecognizer;
begin
FLanguage := aLocale;
if FProvider <> nil then
   FProvider.SetLanguage(FLanguage);
Result := Self;
end;

function TNeoSpeechRecognizer.Continuous(const aValue: Boolean): INeoSpeechRecognizer;
begin
FContinuous := aValue;
if FProvider <> nil then
   FProvider.SetContinuous(FContinuous);
Result := Self;
end;

function TNeoSpeechRecognizer.OnTranscription(const aProc: TProc<string, Boolean>): INeoSpeechRecognizer;
begin
FOnTranscription := aProc;
Result := Self;
end;

function TNeoSpeechRecognizer.OnError(const aProc: TProc<string>): INeoSpeechRecognizer;
begin
FOnError := aProc;
Result := Self;
end;

function TNeoSpeechRecognizer.OnRMS(const aProc: TProc<Single>): INeoSpeechRecognizer;
begin
FOnRMS := aProc;
Result := Self;
end;

procedure TNeoSpeechRecognizer.Start;
begin
CheckProvider;
try
   FProvider.Start;
except
   on E: Exception do
      DoError(E.Message);
end;
end;

procedure TNeoSpeechRecognizer.Stop;
begin
if FProvider = nil then
   Exit;
try
   FProvider.Stop;
except
   on E: Exception do
      DoError(E.Message);
end;
end;

procedure TNeoSpeechRecognizer.Cancel;
begin
if FProvider = nil then
   Exit;
try
   FProvider.Cancel;
except
   on E: Exception do
      DoError(E.Message);
end;
end;

procedure TNeoSpeechRecognizer.Pause;
begin
if FProvider = nil then
   Exit;
try
   FProvider.Pause;
except
   on E: Exception do
      DoError(E.Message);
end;
end;

procedure TNeoSpeechRecognizer.Resume;
begin
if FProvider = nil then
   Exit;
try
   FProvider.Resume;
except
   on E: Exception do
      DoError(E.Message);
end;
end;

function TNeoSpeechRecognizer.IsListening: Boolean;
begin
Result := (FProvider <> nil) and FProvider.IsListening;
end;

end.
