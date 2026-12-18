unit NeoUI.Thermal.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   Androidapi.JNIBridge,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Os,
   Androidapi.JNI.JavaTypes,
   Androidapi.Helpers,
   NeoUI.Interfaces,
   NeoUI.Thermal.Provider;

type
   TNeoAndroidThermalProvider = class;

   TNeoThermalStatusListener = class(TJavaLocal, JPowerManager_OnThermalStatusChangedListener)
   private
      [Weak] FProvider : TNeoAndroidThermalProvider;
   public
      constructor Create(aProvider: TNeoAndroidThermalProvider);
      procedure onThermalStatusChanged(status: Integer); cdecl;
   end;

   TNeoAndroidThermalProvider = class(TInterfacedObject, INeoThermalProvider)
   private
      [Weak] FOwner : TObject;
      FPowerMgr     : JPowerManager;
      FListener     : JPowerManager_OnThermalStatusChangedListener;
      FRegistered   : Boolean;
      function MapStatus(const aStatus: Integer): TNeoThermalState;
      procedure NotifyOwner;
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
      function  QueryState: TNeoThermalState;
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}
uses
   NeoUI.Thermal;

type
   THackThermal = class(TNeoThermal);

const
   { android.os.PowerManager thermal constants }
   THERMAL_STATUS_NONE      = 0;
   THERMAL_STATUS_LIGHT     = 1;
   THERMAL_STATUS_MODERATE  = 2;
   THERMAL_STATUS_SEVERE    = 3;
   THERMAL_STATUS_CRITICAL  = 4;
   THERMAL_STATUS_EMERGENCY = 5;
   THERMAL_STATUS_SHUTDOWN  = 6;

{ TNeoThermalStatusListener }

constructor TNeoThermalStatusListener.Create(aProvider: TNeoAndroidThermalProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TNeoThermalStatusListener.onThermalStatusChanged(status: Integer);
begin
if FProvider <> nil then
   FProvider.NotifyOwner;
end;

{ TNeoAndroidThermalProvider }

constructor TNeoAndroidThermalProvider.Create(aOwner: TObject);
var
   LService : JObject;
begin
inherited Create;
FOwner := aOwner;
LService := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.POWER_SERVICE);
if LService <> nil then
   FPowerMgr := TJPowerManager.Wrap((LService as ILocalObject).GetObjectID);
FListener   := TNeoThermalStatusListener.Create(Self);
FRegistered := False;
end;

destructor TNeoAndroidThermalProvider.Destroy;
begin
Stop;
FListener := nil;
inherited;
end;

procedure TNeoAndroidThermalProvider.NotifyOwner;
begin
if FOwner <> nil then
   THackThermal(FOwner).DoThermalChanged;
end;

function TNeoAndroidThermalProvider.MapStatus(const aStatus: Integer): TNeoThermalState;
begin
case aStatus of
   THERMAL_STATUS_NONE:
      Result := tsNominal;
   THERMAL_STATUS_LIGHT:
      Result := tsFair;
   THERMAL_STATUS_MODERATE,
   THERMAL_STATUS_SEVERE:
      Result := tsSerious;
   THERMAL_STATUS_CRITICAL,
   THERMAL_STATUS_EMERGENCY,
   THERMAL_STATUS_SHUTDOWN:
      Result := tsCritical;
else
   Result := tsNominal;
end;
end;

function TNeoAndroidThermalProvider.QueryState: TNeoThermalState;
begin
Result := tsNominal;
if FPowerMgr = nil then
   Exit;
try
   Result := MapStatus(FPowerMgr.getCurrentThermalStatus);
except
   Result := tsNominal; { API < 29 }
end;
end;

procedure TNeoAndroidThermalProvider.Start;
begin
if (FPowerMgr = nil) or FRegistered or (FListener = nil) then
   Exit;
try
   FPowerMgr.addThermalStatusListener(FListener);
   FRegistered := True;
except
   FRegistered := False; { API < 29 }
end;
end;

procedure TNeoAndroidThermalProvider.Stop;
begin
if (FPowerMgr = nil) or (not FRegistered) or (FListener = nil) then
   Exit;
try
   FPowerMgr.removeThermalStatusListener(FListener);
except
end;
FRegistered := False;
end;

{$ENDIF}

end.
