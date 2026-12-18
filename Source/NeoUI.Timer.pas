unit NeoUI.Timer;

interface

uses
   System.SysUtils,
   FMX.Types;

type
   TNeoTimer = class
   private
      FTimer          : TTimer;
      FIntervalMs     : Cardinal;
      FDelay          : Cardinal;
      FRepeats        : Cardinal;
      FTickCount      : Cardinal;
      FOnTick         : TProc;
      FOnTickTimer    : TProc<TNeoTimer>;
      FWaitingDelay   : Boolean;
      FPaused         : Boolean;
      FPendingDestroy : Boolean;
      FDestroyQueued  : Boolean;
      FCallbackDepth  : Integer;
      FUserScheduled  : Boolean;
      procedure EnsureTimer;
      procedure DisableTimer;
      procedure ArmPeriod;
      procedure QueueDestroy;
      function  DispatchTick : Boolean;
      procedure HandleTimer(Sender : TObject);
   public
      constructor Create;
      destructor  Destroy; override;

      function Interval(aMs : Cardinal) : TNeoTimer;
      function Delay(aMs : Cardinal) : TNeoTimer;
      function Repeats(aCount : Cardinal) : TNeoTimer;
      function OnTick(const aProc : TProc) : TNeoTimer; overload;
      function OnTick(const aProc : TProc<TNeoTimer>) : TNeoTimer; overload;
      function Tick : TNeoTimer;
      function TickCount : Cardinal;

      function Start   : TNeoTimer;
      function Pause   : TNeoTimer;
      function Resume  : TNeoTimer;
      function Restart : TNeoTimer;
      procedure Stop;
   end;

   Timer = class
   public
      class function Create : TNeoTimer;
   end;

implementation

uses
   System.Classes;

{ TNeoTimer }

constructor TNeoTimer.Create;
begin
inherited Create;
FIntervalMs := 1000;
end;

destructor TNeoTimer.Destroy;
begin
FPendingDestroy := True;
if FTimer <> nil then
   begin
   FTimer.OnTimer := nil;
   FTimer.Enabled := False;
   FreeAndNil(FTimer);
   end;
inherited;
end;

procedure TNeoTimer.EnsureTimer;
begin
if (FTimer <> nil) or FPendingDestroy then
   Exit;
FTimer := TTimer.Create(nil);
FTimer.Enabled := False;
FTimer.Interval := FIntervalMs;
FTimer.OnTimer := HandleTimer;
end;

procedure TNeoTimer.DisableTimer;
begin
if (FTimer <> nil) and FTimer.Enabled then
   FTimer.Enabled := False;
end;

procedure TNeoTimer.ArmPeriod;
begin
if (FTimer = nil) or FPendingDestroy then
   Exit;
FWaitingDelay := False;
FPaused := False;
if FTimer.Enabled then
   FTimer.Enabled := False;
if FIntervalMs = 0 then
   Exit;
if not Assigned(FTimer.OnTimer) then
   FTimer.OnTimer := HandleTimer;
if FTimer.Interval <> FIntervalMs then
   FTimer.Interval := FIntervalMs;
FTimer.Enabled := True;
end;

procedure TNeoTimer.QueueDestroy;
var
   LSelf : TNeoTimer;
begin
if FDestroyQueued then
   Exit;
FDestroyQueued := True;
LSelf := Self;
TThread.ForceQueue(nil,
   procedure
   begin
   LSelf.Free;
   end);
end;

function TNeoTimer.DispatchTick : Boolean;
begin
Result := FPendingDestroy;
if FPendingDestroy then
   Exit;

Inc(FTickCount);
Inc(FCallbackDepth);
try
   if Assigned(FOnTick) and (not FPendingDestroy) then
      FOnTick();
   if Assigned(FOnTickTimer) and (not FPendingDestroy) then
      FOnTickTimer(Self);
   if (not FPendingDestroy) and (FRepeats > 0) and (FTickCount >= FRepeats) then
      Stop;
finally
   Dec(FCallbackDepth);
   if FPendingDestroy and (FCallbackDepth = 0) then
      QueueDestroy;
   end;
Result := FPendingDestroy;
end;

procedure TNeoTimer.HandleTimer(Sender : TObject);
begin
if FPendingDestroy or (FTimer = nil) then
   Exit;

if FWaitingDelay then
   begin
   FWaitingDelay := False;
   if FIntervalMs = 0 then
      begin
      FTimer.Enabled := False;
      Exit;
      end;
   if FTimer.Interval <> FIntervalMs then
      FTimer.Interval := FIntervalMs;
   Exit;
   end;

DispatchTick;
end;

function TNeoTimer.Interval(aMs : Cardinal) : TNeoTimer;
begin
Result := Self;
FIntervalMs := aMs;
if (FTimer <> nil) and FTimer.Enabled and (not FWaitingDelay) and (not FPaused) and (not FPendingDestroy) then
   begin
   if FTimer.Interval <> aMs then
      FTimer.Interval := aMs;
   end;
end;

function TNeoTimer.Delay(aMs : Cardinal) : TNeoTimer;
begin
Result := Self;
FDelay := aMs;
if FPendingDestroy or (FTimer = nil) or (not FWaitingDelay) then
   Exit;
if aMs = 0 then
   begin
   ArmPeriod;
   Exit;
   end;
if FTimer.Interval <> aMs then
   FTimer.Interval := aMs;
end;

function TNeoTimer.Repeats(aCount : Cardinal) : TNeoTimer;
begin
Result := Self;
FRepeats := aCount;
end;

function TNeoTimer.OnTick(const aProc : TProc) : TNeoTimer;
begin
Result := Self;
FOnTick := aProc;
end;

function TNeoTimer.OnTick(const aProc : TProc<TNeoTimer>) : TNeoTimer;
begin
Result := Self;
FOnTickTimer := aProc;
end;

function TNeoTimer.Tick : TNeoTimer;
var
   LSelf : TNeoTimer;
begin
LSelf := Self;
if FPendingDestroy then
   Exit(nil);

EnsureTimer;
FWaitingDelay := False;
FPaused := False;
DisableTimer;
FUserScheduled := False;
if DispatchTick then
   Exit(nil);
if FPendingDestroy then
   Exit(nil);
if FUserScheduled or FPaused then
   Exit(LSelf);

ArmPeriod;
Result := LSelf;
end;

function TNeoTimer.TickCount : Cardinal;
begin
Result := FTickCount;
end;

function TNeoTimer.Start : TNeoTimer;
begin
Result := Self;
if FPendingDestroy then
   Exit;

FUserScheduled := True;
FTickCount := 0;
FPaused := False;
EnsureTimer;
DisableTimer;
if FDelay > 0 then
   begin
   FWaitingDelay := True;
   if FTimer.Interval <> FDelay then
      FTimer.Interval := FDelay;
   FTimer.Enabled := True;
   end
else
   ArmPeriod;
end;

function TNeoTimer.Pause : TNeoTimer;
begin
Result := Self;
if FPendingDestroy then
   Exit;
FUserScheduled := True;
FPaused := True;
DisableTimer;
end;

function TNeoTimer.Resume : TNeoTimer;
begin
Result := Self;
if FPendingDestroy or (FTimer = nil) then
   Exit;
FUserScheduled := True;
FPaused := False;
FWaitingDelay := False;
ArmPeriod;
end;

function TNeoTimer.Restart : TNeoTimer;
begin
Result := Self;
if FPendingDestroy then
   Exit;
FUserScheduled := True;
FTickCount := 0;
FPaused := False;
FWaitingDelay := False;
EnsureTimer;
ArmPeriod;
end;

procedure TNeoTimer.Stop;
begin
if FPendingDestroy then
   Exit;
FPendingDestroy := True;
FUserScheduled := True;
if FTimer <> nil then
   begin
   FTimer.OnTimer := nil;
   FTimer.Enabled := False;
   end;
if FCallbackDepth > 0 then
   Exit;
Free;
end;

{ Timer }

class function Timer.Create : TNeoTimer;
begin
Result := TNeoTimer.Create;
end;

end.
