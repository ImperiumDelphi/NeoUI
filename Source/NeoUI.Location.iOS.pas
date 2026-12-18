unit NeoUI.Location.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   iOSapi.CoreLocation,
   iOSapi.Foundation,
   Macapi.ObjectiveC,
   Macapi.Helpers,
   NeoUI.Interfaces,
   NeoUI.Location,
   NeoUI.Location.Provider;

type
   { Redefinicao da interface nativa para implementar apenas o necessario via TOCLocal }
   CLLocationManagerDelegate = Interface(IObjectiveC)
      ['{60309970-7612-4B2E-A4E5-B8097E90B0F3}']
      [MethodName('locationManager:didUpdateLocations:')]
      procedure locationManagerDidUpdateLocations(manager: CLLocationManager; didUpdateLocations: NSArray); cdecl;

      [MethodName('locationManager:didUpdateHeading:')]
      procedure locationManagerDidUpdateHeading(manager: CLLocationManager; didUpdateHeading: CLHeading); cdecl;

      [MethodName('locationManager:didFailWithError:')]
      procedure locationManagerDidFailWithError(manager: CLLocationManager; didFailWithError: NSError); cdecl;

      [MethodName('locationManagerDidChangeAuthorization:')]
      procedure locationManagerDidChangeAuthorization(manager: CLLocationManager); cdecl;
   End;

   TNeoiOSLocationProvider = class(TOCLocal, CLLocationManagerDelegate, INeoLocationProvider)
   private
      [Weak] FParent : TNeoLocation;
      FManager       : CLLocationManager;
      FIsRunning     : Boolean;
   public
      constructor Create(const aParent: TNeoLocation);
      destructor  Destroy; override;

      { INeoLocationProvider }
      procedure Setup(const aPriority: TNeoLocationPriority; const aInterval: Integer; const aDistance: Single; const aContext: TNeoLocationContext);
      procedure Start;
      procedure Stop;
      procedure RequestPermissions;
      function  IsRunning: Boolean;

      { CLLocationManagerDelegate }
      [MethodName('locationManager:didUpdateLocations:')]
      procedure locationManagerDidUpdateLocations(manager: CLLocationManager; didUpdateLocations: NSArray); cdecl;
      [MethodName('locationManager:didUpdateHeading:')]
      procedure locationManagerDidUpdateHeading(manager: CLLocationManager; didUpdateHeading: CLHeading); cdecl;
      [MethodName('locationManager:didFailWithError:')]
      procedure locationManagerDidFailWithError(manager: CLLocationManager; didFailWithError: NSError); cdecl;
      [MethodName('locationManagerDidChangeAuthorization:')]
      procedure locationManagerDidChangeAuthorization(manager: CLLocationManager); cdecl;
   end;
{$ENDIF}

implementation

{$IFDEF IOS}

type
   THackLocation = class(TNeoLocation);

{ TNeoiOSLocationProvider }

constructor TNeoiOSLocationProvider.Create(const aParent: TNeoLocation);
begin
inherited Create;
FParent  := aParent;
FManager := TCLLocationManager.Create;
FManager.setDelegate(GetObjectID);
FIsRunning := False;
end;

destructor TNeoiOSLocationProvider.Destroy;
begin
Stop;
FManager.setDelegate(nil);
inherited;
end;

function TNeoiOSLocationProvider.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

procedure TNeoiOSLocationProvider.RequestPermissions;
begin
FManager.requestWhenInUseAuthorization;
end;

procedure TNeoiOSLocationProvider.Setup(const aPriority: TNeoLocationPriority; const aInterval: Integer; const aDistance: Single; const aContext: TNeoLocationContext);
begin
case aPriority of
   TNeoLocationPriority.HighAccuracy: FManager.setDesiredAccuracy(kCLLocationAccuracyBest);
   TNeoLocationPriority.Balanced:     FManager.setDesiredAccuracy(kCLLocationAccuracyNearestTenMeters);
   TNeoLocationPriority.PowerSave:    FManager.setDesiredAccuracy(kCLLocationAccuracyHundredMeters);
   TNeoLocationPriority.NoPower:      FManager.setDesiredAccuracy(kCLLocationAccuracyThreeKilometers);
   end;

FManager.setDistanceFilter(aDistance);

{ Evita que o iOS pause o GPS por inatividade }
FManager.setPausesLocationUpdatesAutomatically(False);

{ No iOS 9+, se quisermos atualizações constantes, podemos ser mais agressivos }
// FManager.setAllowsBackgroundLocationUpdates(True); // Requer chave no plist

case aContext of
   TNeoLocationContext.Automotive: FManager.setActivityType(CLActivityTypeAutomotiveNavigation);
   TNeoLocationContext.Fitness:    FManager.setActivityType(CLActivityTypeFitness);
   TNeoLocationContext.Navigation: FManager.setActivityType(CLActivityTypeOtherNavigation);
else
   FManager.setActivityType(CLActivityTypeOther);
   end;
end;

procedure TNeoiOSLocationProvider.Start;
begin
if not FIsRunning then
   begin
   FManager.startUpdatingLocation;
   FManager.startUpdatingHeading;
   FIsRunning := True;
   end;
end;

procedure TNeoiOSLocationProvider.Stop;
begin
if FIsRunning then
   begin
   FManager.stopUpdatingLocation;
   FManager.stopUpdatingHeading;
   FIsRunning := False;
   end;
end;

procedure TNeoiOSLocationProvider.locationManagerDidUpdateLocations(manager: CLLocationManager; didUpdateLocations: NSArray);
var
   LLoc   : CLLocation;
   LData  : TNeoLocationData;
   LCoord : CLLocationCoordinate2D;
begin
if (didUpdateLocations.count > 0) and Assigned(FParent) then
   begin
   LLoc             := TCLLocation.Wrap(didUpdateLocations.lastObject);
   LCoord           := LLoc.coordinate;
   LData.Coordinate := TNeoMapCoordinate.Create(LCoord.latitude, LCoord.longitude);
   LData.Altitude   := LLoc.altitude;
   LData.Speed      := LLoc.speed;
   LData.Bearing    := LLoc.course;
   LData.Accuracy   := LLoc.horizontalAccuracy;
   LData.Timestamp  := Now;
   TThread.Queue(Nil, 
      Procedure
      Begin
      If Assigned(FParent) Then
         THackLocation(FParent).DoLocationChanged(LData);
      End);
   end;
end;

procedure TNeoiOSLocationProvider.locationManagerDidUpdateHeading(manager: CLLocationManager; didUpdateHeading: CLHeading);
begin
if Assigned(FParent) then
   THackLocation(FParent).DoHeadingChanged(didUpdateHeading.trueHeading);
end;

procedure TNeoiOSLocationProvider.locationManagerDidChangeAuthorization(manager: CLLocationManager);
begin
// Opcional: Tratar mudanca de permissao
end;

procedure TNeoiOSLocationProvider.locationManagerDidFailWithError(manager: CLLocationManager; didFailWithError: NSError);
begin
   { Se houver erro nativo (ex: GPS desligado), marcamos como parado }
   FIsRunning := False;
end;

{$ENDIF}

end.
