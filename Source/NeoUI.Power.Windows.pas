unit NeoUI.Power.Windows;

interface

{$IFDEF MSWINDOWS}
uses
   System.SysUtils,
   System.Classes,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.Power.Provider;

type
   TNeoWindowsPowerProvider = class(TInterfacedObject, INeoPowerProvider)
   private
      [Weak] FOwner : TObject;
      FTimer        : TTimer;
      procedure OnPoll(Sender: TObject);
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
      function  QueryPower: TNeoPowerInfo;
   end;
{$ENDIF}

implementation

{$IFDEF MSWINDOWS}
uses
   Winapi.Windows,
   NeoUI.Power;

type
   THackPower = class(TNeoPower);

{ TNeoWindowsPowerProvider }

constructor TNeoWindowsPowerProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner := aOwner;
FTimer := TTimer.Create(nil);
FTimer.Enabled := False;
FTimer.Interval := 2000;
FTimer.OnTimer := OnPoll;
end;

destructor TNeoWindowsPowerProvider.Destroy;
begin
Stop;
FreeAndNil(FTimer);
inherited;
end;

procedure TNeoWindowsPowerProvider.OnPoll(Sender: TObject);
begin
if FOwner <> nil then
   THackPower(FOwner).DoPowerChanged;
end;

function TNeoWindowsPowerProvider.QueryPower: TNeoPowerInfo;
var
   LStatus : TSystemPowerStatus;
begin
FillChar(Result, SizeOf(Result), 0);
Result.State := bsUnknown;
if not GetSystemPowerStatus(LStatus) then
   Exit;
if LStatus.BatteryLifePercent <> 255 then
   Result.Level := LStatus.BatteryLifePercent / 100.0
else
   Result.Level := 0;
{ ACLineStatus: 0=offline, 1=online, 255=unknown }
if LStatus.ACLineStatus = 1 then
   begin
   if LStatus.BatteryLifePercent = 100 then
      Result.State := bsFull
   else
      Result.State := bsCharging;
   end
else if LStatus.ACLineStatus = 0 then
   Result.State := bsUnplugged
else
   Result.State := bsUnknown;
Result.IsCharging := Result.State in [bsCharging, bsFull];
end;

procedure TNeoWindowsPowerProvider.Start;
begin
if FTimer <> nil then
   FTimer.Enabled := True;
end;

procedure TNeoWindowsPowerProvider.Stop;
begin
if FTimer <> nil then
   FTimer.Enabled := False;
end;

{$ENDIF}

end.