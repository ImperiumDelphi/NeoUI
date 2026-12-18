unit NeoUI.Power.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   FMX.Types,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.JavaTypes,
   Androidapi.Helpers,
   NeoUI.Interfaces,
   NeoUI.Power.Provider;

type
   TNeoAndroidPowerProvider = class(TInterfacedObject, INeoPowerProvider)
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

{$IFDEF ANDROID}
uses
   NeoUI.Power;

type
   THackPower = class(TNeoPower);

const
   BATTERY_STATUS_CHARGING     = 2;
   BATTERY_STATUS_DISCHARGING  = 3;
   BATTERY_STATUS_NOT_CHARGING = 4;
   BATTERY_STATUS_FULL         = 5;

{ TNeoAndroidPowerProvider }

constructor TNeoAndroidPowerProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner := aOwner;
FTimer := TTimer.Create(nil);
FTimer.Enabled := False;
FTimer.Interval := 2000;
FTimer.OnTimer := OnPoll;
end;

destructor TNeoAndroidPowerProvider.Destroy;
begin
Stop;
FreeAndNil(FTimer);
inherited;
end;

procedure TNeoAndroidPowerProvider.OnPoll(Sender: TObject);
begin
if FOwner <> nil then
   THackPower(FOwner).DoPowerChanged;
end;

function TNeoAndroidPowerProvider.QueryPower: TNeoPowerInfo;
var
   LFilter : JIntentFilter;
   LIntent : JIntent;
   LLevel  : Integer;
   LScale  : Integer;
   LStatus : Integer;
begin
FillChar(Result, SizeOf(Result), 0);
Result.State := bsUnknown;
try
   LFilter := TJIntentFilter.JavaClass.init(TJIntent.JavaClass.ACTION_BATTERY_CHANGED);
   LIntent := TAndroidHelper.Context.registerReceiver(nil, LFilter);
   if LIntent = nil then
      Exit;
   LLevel  := LIntent.getIntExtra(StringToJString('level'), -1);
   LScale  := LIntent.getIntExtra(StringToJString('scale'), -1);
   LStatus := LIntent.getIntExtra(StringToJString('status'), -1);
   if (LLevel >= 0) and (LScale > 0) then
      Result.Level := LLevel / LScale;
   case LStatus of
      BATTERY_STATUS_CHARGING:     Result.State := bsCharging;
      BATTERY_STATUS_FULL:         Result.State := bsFull;
      BATTERY_STATUS_DISCHARGING,
      BATTERY_STATUS_NOT_CHARGING: Result.State := bsUnplugged;
   else
      Result.State := bsUnknown;
   end;
   Result.IsCharging := Result.State in [bsCharging, bsFull];
except
   Result.State := bsUnknown;
end;
end;

procedure TNeoAndroidPowerProvider.Start;
begin
if FTimer <> nil then
   FTimer.Enabled := True;
end;

procedure TNeoAndroidPowerProvider.Stop;
begin
if FTimer <> nil then
   FTimer.Enabled := False;
end;

{$ENDIF}

end.
