unit NeoUI.Location.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   System.Types,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.Os,
   Androidapi.JNI.Location,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.Helpers,
   NeoUI.Interfaces,
   NeoUI.Location,
   NeoUI.Location.Provider;

type
   TNeoLocationListener = class(TJavaLocal, JLocationListener)
   private
      [Weak] FOwner : TObject;
   public
      constructor Create(aOwner : TObject);
      { JLocationListener }
      procedure onLocationChanged(location : JLocation); overload; cdecl;
      procedure onLocationChanged(locations : JList); overload; cdecl;
      procedure onProviderDisabled(provider : JString); cdecl;
      procedure onProviderEnabled(provider : JString); cdecl;
      procedure onStatusChanged(provider : JString; status : Integer; extras : JBundle); cdecl;
      procedure onFlushComplete(requestCode : Integer); cdecl;
   end;

   TNeoAndroidLocationProvider = class(TInterfacedObject, INeoLocationProvider)
   private
      [Weak] FParent    : TNeoLocation;
      FLocationManager  : JLocationManager;
      FLocationListener : TNeoLocationListener;
      FIsRunning        : Boolean;
      
      FPriority         : TNeoLocationPriority;
      FInterval         : Integer;
      FDistance         : Single;
      
      procedure CheckManager;
   public
      constructor Create(const aParent : TNeoLocation);
      destructor  Destroy; override;
      
      { INeoLocationProvider }
      procedure Setup(const aPriority : TNeoLocationPriority; const aInterval : Integer; const aDistance : Single; const aContext : TNeoLocationContext);
      procedure Start;
      procedure Stop;
      procedure RequestPermissions;
      function  IsRunning : Boolean;
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}
uses
   FMX.Types,
   NeoUI.Threads,
   System.Permissions;

type
   THackLocation = class(TNeoLocation);

{ TNeoLocationListener }

constructor TNeoLocationListener.Create(aOwner : TObject);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoLocationListener.onFlushComplete(requestCode : Integer);
begin
end;

procedure TNeoLocationListener.onLocationChanged(location : JLocation);
var
   LData : TNeoLocationData;
begin
if Assigned(FOwner) and (location <> nil) then
   begin
   LData.Coordinate := TNeoMapCoordinate.Create(location.getLatitude, location.getLongitude);
   LData.Altitude   := location.getAltitude;
   LData.Accuracy   := location.getAccuracy;
   LData.Speed      := location.getSpeed;
   LData.Bearing    := location.getBearing;
   LData.Timestamp  := Now;
   TThread.Queue(nil,
      procedure
      begin
      THackLocation(FOwner).DoLocationChanged(LData);
      end);
   end;
end;

procedure TNeoLocationListener.onLocationChanged(locations : JList);
begin
if (locations <> nil) and (locations.size > 0) then
   onLocationChanged(TJLocation.Wrap(locations.get(locations.size - 1)));
end;

procedure TNeoLocationListener.onProviderDisabled(provider : JString); begin end;
procedure TNeoLocationListener.onProviderEnabled(provider : JString);  begin end;
procedure TNeoLocationListener.onStatusChanged(provider : JString; status : Integer; extras : JBundle); begin end;

{ TNeoAndroidLocationProvider }

constructor TNeoAndroidLocationProvider.Create(const aParent : TNeoLocation);
begin
inherited Create;
FParent    := aParent;
FIsRunning := False;
FInterval  := 5000;
FDistance  := 0;
FPriority  := TNeoLocationPriority.Balanced;
end;

destructor TNeoAndroidLocationProvider.Destroy;
begin
Stop;
inherited;
end;

procedure TNeoAndroidLocationProvider.CheckManager;
var
   LService : JObject;
begin
if FLocationManager = nil then
   begin
   Log.d('NeoUI Location: Initializing LocationManager');
   LService := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.LOCATION_SERVICE);
   FLocationManager := TJLocationManager.Wrap((LService as ILocalObject).GetObjectID);
   FLocationListener := TNeoLocationListener.Create(FParent);
   end;
end;

function TNeoAndroidLocationProvider.IsRunning : Boolean;
begin
Result := FIsRunning;
end;

procedure TNeoAndroidLocationProvider.RequestPermissions;
begin
PermissionsService.RequestPermissions(
   [JStringToString(TJManifest_permission.JavaClass.ACCESS_FINE_LOCATION), JStringToString(TJManifest_permission.JavaClass.ACCESS_COARSE_LOCATION)],
   procedure(const aPermissions : TClassicStringDynArray; const aGrantResults : TClassicPermissionStatusDynArray)
   begin
   if (Length(AGrantResults) > 0) and (AGrantResults[0] = TPermissionStatus.Granted) then
      Log.d('NeoUI Location: Permissions GRANTED')
   else
       Log.d('NeoUI Location: Permissions DENIED');
   end);
end;

procedure TNeoAndroidLocationProvider.Setup(const aPriority : TNeoLocationPriority; const aInterval : Integer;
  const aDistance : Single; const aContext : TNeoLocationContext);
begin
FPriority := aPriority;
FInterval := aInterval;
FDistance := aDistance;
end;

procedure TNeoAndroidLocationProvider.Start;
var
   LProvider : JString;
   LHasPerm  : Boolean;
begin
if FIsRunning then Exit;
{ Verifica permiss�o antes de tentar o Start para evitar AV/SecurityException }
LHasPerm := (TAndroidHelper.Context.checkCallingOrSelfPermission(TJManifest_permission.JavaClass.ACCESS_FINE_LOCATION)   = TJPackageManager.JavaClass.PERMISSION_GRANTED) or
            (TAndroidHelper.Context.checkCallingOrSelfPermission(TJManifest_permission.JavaClass.ACCESS_COARSE_LOCATION) = TJPackageManager.JavaClass.PERMISSION_GRANTED);
if not LHasPerm then
   begin
   Log.d('NeoUI Location: Cannot Start - No Permissions yet');
   Exit;
   end;
try
   CheckManager;
   if FLocationManager <> nil then
      begin
      LProvider := TJLocationManager.JavaClass.GPS_PROVIDER;
      if FLocationManager.isProviderEnabled(LProvider) then
         begin
         FLocationManager.requestLocationUpdates(LProvider, FInterval, FDistance, FLocationListener, TJLooper.JavaClass.getMainLooper);
         if Assigned(FLocationListener) then
            FLocationListener.onLocationChanged(FLocationManager.getLastKnownLocation(LProvider));
         end;
      LProvider := TJLocationManager.JavaClass.NETWORK_PROVIDER;
      if FLocationManager.isProviderEnabled(LProvider) then
         begin
         FLocationManager.requestLocationUpdates(LProvider, FInterval, FDistance, FLocationListener, TJLooper.JavaClass.getMainLooper);
         if Assigned(FLocationListener) then
            FLocationListener.onLocationChanged(FLocationManager.getLastKnownLocation(LProvider));
         end;
      FIsRunning := True;
      end;
except
   on E: Exception do
      Log.d('NeoUI Location: Error in Start: ' + E.Message);
   end;
end;

procedure TNeoAndroidLocationProvider.Stop;
begin
if not FIsRunning then Exit;
try
   if Assigned(FLocationManager) and Assigned(FLocationListener) then
      FLocationManager.removeUpdates(FLocationListener);
except
   on E: Exception do
      Log.d('NeoUI Location: Error in Stop: ' + E.Message);
   end;
FIsRunning := False;
end;

{$ENDIF}

end.
