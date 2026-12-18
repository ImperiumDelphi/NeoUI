unit NeoUI.Power.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.Power.Provider;

type
   TNeoiOSPowerProvider = class(TInterfacedObject, INeoPowerProvider)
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

{$IFDEF IOS}
uses
   iOSapi.UIKit,
   Macapi.Helpers,
   NeoUI.Power;

type
   THackPower = class(TNeoPower);

{ TNeoiOSPowerProvider }

constructor TNeoiOSPowerProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner := aOwner;
FTimer := TTimer.Create(nil);
FTimer.Enabled := False;
FTimer.Interval := 2000;
FTimer.OnTimer := OnPoll;
end;

destructor TNeoiOSPowerProvider.Destroy;
begin
Stop;
FreeAndNil(FTimer);
inherited;
end;

procedure TNeoiOSPowerProvider.OnPoll(Sender: TObject);
begin
if FOwner <> nil then
   THackPower(FOwner).DoPowerChanged;
end;

function TNeoiOSPowerProvider.QueryPower: TNeoPowerInfo;
var
   LDevice : UIDevice;
   LLevel  : Single;
   LState  : UIDeviceBatteryState;
begin
FillChar(Result, SizeOf(Result), 0);
Result.State := bsUnknown;
try
   LDevice := TUIDevice.Wrap(TUIDevice.OCClass.currentDevice);
   LDevice.setBatteryMonitoringEnabled(True);
   LLevel := LDevice.batteryLevel;
   if LLevel < 0 then
      Result.Level := 0
   else
      Result.Level := LLevel;
   LState := LDevice.batteryState;
   case LState of
      UIDeviceBatteryStateUnplugged: Result.State := bsUnplugged;
      UIDeviceBatteryStateCharging:  Result.State := bsCharging;
      UIDeviceBatteryStateFull:      Result.State := bsFull;
   else
      Result.State := bsUnknown;
   end;
   Result.IsCharging := Result.State in [bsCharging, bsFull];
except
   Result.State := bsUnknown;
end;
end;

procedure TNeoiOSPowerProvider.Start;
begin
if FTimer <> nil then
   FTimer.Enabled := True;
end;

procedure TNeoiOSPowerProvider.Stop;
begin
if FTimer <> nil then
   FTimer.Enabled := False;
end;

{$ENDIF}

end.
