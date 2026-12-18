unit NeoUI.AudioRecorder;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.AudioRecorder.Provider;

type
   TNeoAudioRecorder = class(TInterfacedObject, INeoAudioRecorder)
   private
      FProvider    : INeoAudioRecorderProvider;
      FFileName    : string;
      FIsRecording : Boolean;
      FIsPaused    : Boolean;
      FOnProgress  : TProc<Integer>;
      FOnError     : TProc<string>;
      FRecordTime  : Integer;
      FTimerActive : Boolean;
      procedure CheckProvider;
      procedure StartTimer;
      procedure StopTimer;
      procedure RunTimer;
   protected
      procedure DoProgress(const aTimeMs : Integer);
      procedure DoError(const aErrorMsg : string);
   public
      constructor Create;
      destructor  Destroy; override;

      { INeoAudioRecorder }
      function OutputFile(const aFileName : string) : INeoAudioRecorder;
      procedure Start;
      procedure Stop;
      procedure Pause;
      procedure Resume;
      function IsRecording : Boolean;
      function IsPaused    : Boolean;
      function OnProgress(const aProc : TProc<Integer>) : INeoAudioRecorder;
      function OnError(const aProc : TProc<string>) : INeoAudioRecorder;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.AudioRecorder.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.AudioRecorder.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.AudioRecorder.Windows,
   {$ENDIF}
   System.Threading;

constructor TNeoAudioRecorder.Create;
begin
inherited Create;
FIsRecording := False;
FIsPaused    := False;
FRecordTime  := 0;
FTimerActive := False;
end;

destructor TNeoAudioRecorder.Destroy;
begin
Stop;
inherited Destroy;
end;

procedure TNeoAudioRecorder.CheckProvider;
begin
if FProvider = nil then
   begin
   {$IFDEF ANDROID}
   FProvider := TNeoAndroidAudioRecorderProvider.Create(Self);
   {$ENDIF}
   {$IFDEF IOS}
   FProvider := TNeoiOSAudioRecorderProvider.Create(Self);
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   FProvider := TNeoWindowsAudioRecorderProvider.Create(Self);
   {$ENDIF}
   end;
end;

procedure TNeoAudioRecorder.StartTimer;
begin
if FTimerActive then Exit;
FTimerActive := True;
TThread.CreateAnonymousThread(
   procedure
   begin
   RunTimer;
   end).Start;
end;

procedure TNeoAudioRecorder.StopTimer;
begin
FTimerActive := False;
end;

procedure TNeoAudioRecorder.RunTimer;
begin
while FTimerActive and FIsRecording and not FIsPaused do
   begin
   TThread.Sleep(100);
   if FTimerActive and FIsRecording and not FIsPaused then
      begin
      FRecordTime := FRecordTime + 100;
      TThread.Queue(nil,
         procedure
         begin
         DoProgress(FRecordTime);
         end);
      end;
   end;
end;

procedure TNeoAudioRecorder.DoProgress(const aTimeMs : Integer);
begin
if Assigned(FOnProgress) then
   FOnProgress(aTimeMs);
end;

procedure TNeoAudioRecorder.DoError(const aErrorMsg : string);
begin
if Assigned(FOnError) then
   FOnError(aErrorMsg);
end;

function TNeoAudioRecorder.OutputFile(const aFileName : string) : INeoAudioRecorder;
begin
FFileName := aFileName;
CheckProvider;
if FProvider <> nil then
   FProvider.SetOutputFile(aFileName);
Result := Self;
end;

procedure TNeoAudioRecorder.Start;
begin
if FIsRecording then Exit;
CheckProvider;
if FProvider <> nil then
   try
      FProvider.Start;
      FIsRecording := True;
      FIsPaused    := False;
      FRecordTime  := 0;
      StartTimer;
   except
      on E : Exception do
         begin
         DoError(E.Message);
         end;
      end;
end;

procedure TNeoAudioRecorder.Stop;
begin
if not FIsRecording then Exit;
StopTimer;
if FProvider <> nil then
   try
      FProvider.Stop;
   except
      on E : Exception do
         begin
         DoError(E.Message);
         end;
      end;
FIsRecording := False;
FIsPaused    := False;
end;

procedure TNeoAudioRecorder.Pause;
begin
if (not FIsRecording) or FIsPaused then Exit;
if FProvider <> nil then
   try
      FProvider.Pause;
      FIsPaused := True;
      StopTimer;
   except
      on E : Exception do
         begin
         DoError(E.Message);
         end;
      end;
end;

procedure TNeoAudioRecorder.Resume;
begin
if (not FIsRecording) or (not FIsPaused) then Exit;
if FProvider <> nil then
   try
      FProvider.Resume;
      FIsPaused := False;
      StartTimer;
   except
      on E : Exception do
         begin
         DoError(E.Message);
         end;
      end;
end;

function TNeoAudioRecorder.IsRecording : Boolean;
begin
Result := FIsRecording;
end;

function TNeoAudioRecorder.IsPaused : Boolean;
begin
Result := FIsPaused;
end;

function TNeoAudioRecorder.OnProgress(const aProc : TProc<Integer>) : INeoAudioRecorder;
begin
FOnProgress := aProc;
Result      := Self;
end;

function TNeoAudioRecorder.OnError(const aProc : TProc<string>) : INeoAudioRecorder;
begin
FOnError := aProc;
Result   := Self;
end;

end.
