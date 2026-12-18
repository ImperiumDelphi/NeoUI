unit NeoUI.SpeechRecognizer.Windows;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.SpeechRecognizer.Provider;

type
   TNeoSpeechRecognizerWindows = class(TInterfacedObject, INeoSpeechRecognizerProvider)
   private
      FLanguage        : string;
      FContinuous      : Boolean;
      FIsListening     : Boolean;
      FWantListen      : Boolean;
      FThread          : TThread;
      FOnTranscription : TProc<string, Boolean>;
      FOnError         : TProc<string>;
      FOnRMS           : TProc<Single>;
      procedure StopThread;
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

implementation

{ TNeoSpeechRecognizerWindows }

constructor TNeoSpeechRecognizerWindows.Create(const aOnTranscription: TProc<string, Boolean>;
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
end;

destructor TNeoSpeechRecognizerWindows.Destroy;
begin
Cancel;
inherited;
end;

procedure TNeoSpeechRecognizerWindows.SetLanguage(const aLocale: string);
begin
FLanguage := aLocale;
end;

procedure TNeoSpeechRecognizerWindows.SetContinuous(const aValue: Boolean);
begin
FContinuous := aValue;
end;

function TNeoSpeechRecognizerWindows.IsListening: Boolean;
begin
Result := FIsListening;
end;

procedure TNeoSpeechRecognizerWindows.StopThread;
begin
if Assigned(FThread) then
   begin
   FThread.Terminate;
   FThread.WaitFor;
   FreeAndNil(FThread);
   end;
FIsListening := False;
end;

procedure TNeoSpeechRecognizerWindows.Start;
begin
if FIsListening then
   Exit;
FWantListen  := True;
FIsListening := True;

FThread := TThread.CreateAnonymousThread(
   procedure
   var
      LTime  : Integer;
      LCount : Integer;
   begin
   LTime  := 0;
   LCount := 1;
   while (not TThread.CurrentThread.CheckTerminated) and FWantListen do
      begin
      Sleep(100);
      Inc(LTime, 100);

      if Assigned(FOnRMS) then
         FOnRMS(Sin(LTime / 200.0) * 5.0);

      if (LTime mod 1500 = 0) and Assigned(FOnTranscription) then
         begin
         FOnTranscription(Format('[%s] Simulacao de reconhecimento %d...',
            [FLanguage, LCount]), False);
         Inc(LCount);
         end;

      if (not FContinuous) and (LTime >= 3000) then
         begin
         if Assigned(FOnTranscription) then
            FOnTranscription('Texto finalizado no Windows (mock STT).', True);
         FWantListen := False;
         Break;
         end;

      if FContinuous and (LTime mod 4000 = 0) and Assigned(FOnTranscription) then
         FOnTranscription(Format('[%s] Sessao final %d.', [FLanguage, LCount]), True);
      end;
   FIsListening := False;
   end);
FThread.FreeOnTerminate := False;
FThread.Start;
end;

procedure TNeoSpeechRecognizerWindows.Stop;
begin
FWantListen := False;
if Assigned(FThread) and FIsListening and Assigned(FOnTranscription) then
   FOnTranscription('Texto finalizado no Windows (mock STT).', True);
StopThread;
end;

procedure TNeoSpeechRecognizerWindows.Cancel;
begin
FWantListen := False;
StopThread;
end;

procedure TNeoSpeechRecognizerWindows.Pause;
begin
Stop;
end;

procedure TNeoSpeechRecognizerWindows.Resume;
begin
Start;
end;

end.
