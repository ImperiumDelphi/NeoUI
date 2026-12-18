unit NeoUI.Power;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Power.Provider;

type
   TNeoPower = class(TInterfacedObject, INeoPower)
   private
      FProvider   : INeoPowerProvider;
      FOnChanged  : TProc<TNeoPowerInfo>;
      FIsRunning  : Boolean;
      FCurrent    : TNeoPowerInfo;
      FHasEmitted : Boolean;
      procedure CheckProvider;
      procedure ApplyInfo(const aInfo: TNeoPowerInfo; const aForceEmit: Boolean);
   public
      constructor Create;
      destructor  Destroy; override;
      procedure DoPowerChanged;

      procedure Start;
      procedure Stop;
      function  IsRunning  : Boolean;
      function  Current    : TNeoPowerInfo;
      function  Level      : Single;
      function  IsCharging : Boolean;
      function  OnChanged(const aProc: TProc<TNeoPowerInfo>): INeoPower;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.Power.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Power.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.Power.Windows,
   {$ENDIF}
   System.Math;

function SamePower(const A, B: TNeoPowerInfo): Boolean;
begin
Result := (A.State = B.State) and (A.IsCharging = B.IsCharging) and
          (Abs(A.Level - B.Level) < 0.005);
end;

{ TNeoPower }

constructor TNeoPower.Create;
begin
inherited Create;
FillChar(FCurrent, SizeOf(FCurrent), 0);
FCurrent.State := bsUnknown;
FIsRunning  := False;
FHasEmitted := False;
end;

destructor TNeoPower.Destroy;
begin
Stop;
inherited;
end;

procedure TNeoPower.CheckProvider;
begin
if FProvider <> nil then Exit;
{$IFDEF ANDROID}
FProvider := TNeoAndroidPowerProvider.Create(Self);
{$ENDIF}
{$IFDEF IOS}
FProvider := TNeoiOSPowerProvider.Create(Self);
{$ENDIF}
{$IFDEF MSWINDOWS}
FProvider := TNeoWindowsPowerProvider.Create(Self);
{$ENDIF}
end;

procedure TNeoPower.ApplyInfo(const aInfo: TNeoPowerInfo; const aForceEmit: Boolean);
var
   LInfo : TNeoPowerInfo;
begin
LInfo := aInfo;
LInfo.Level := EnsureRange(LInfo.Level, 0, 1);
LInfo.IsCharging := LInfo.State in [bsCharging, bsFull];
if (not aForceEmit) and FHasEmitted and SamePower(LInfo, FCurrent) then
   Exit;
FCurrent := LInfo;
FHasEmitted := True;
if Assigned(FOnChanged) then
   FOnChanged(FCurrent);
end;

procedure TNeoPower.DoPowerChanged;
var
   LInfo : TNeoPowerInfo;
begin
if FProvider = nil then Exit;
LInfo := FProvider.QueryPower;
TThread.Queue(nil,
   procedure
   begin
   ApplyInfo(LInfo, False);
   end);
end;

function TNeoPower.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

function TNeoPower.Current: TNeoPowerInfo;
begin
Result := FCurrent;
end;

function TNeoPower.Level: Single;
begin
Result := FCurrent.Level;
end;

function TNeoPower.IsCharging: Boolean;
begin
Result := FCurrent.IsCharging;
end;

function TNeoPower.OnChanged(const aProc: TProc<TNeoPowerInfo>): INeoPower;
begin
FOnChanged := aProc;
Result := Self;
end;

procedure TNeoPower.Start;
begin
if FIsRunning then Exit;
CheckProvider;
if FProvider = nil then
   begin
   FIsRunning := True;
   ApplyInfo(FCurrent, True);
   Exit;
   end;
FProvider.Start;
FIsRunning := True;
ApplyInfo(FProvider.QueryPower, True);
end;

procedure TNeoPower.Stop;
begin
if not FIsRunning then Exit;
if FProvider <> nil then
   FProvider.Stop;
FIsRunning := False;
end;

end.
