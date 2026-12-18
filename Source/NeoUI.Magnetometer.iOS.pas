unit NeoUI.Magnetometer.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   iOSapi.CoreLocation,
   iOSapi.Foundation,
   Macapi.ObjectiveC,
   NeoUI.Interfaces,
   NeoUI.Magnetometer.Provider;

type
   { Redefini��o local da interface para simplificar a implementa��o }
   CLLocationManagerDelegate = Interface(IObjectiveC)
      ['{60309970-7612-4B2E-A4E5-B8097E90B0F3}']
      [MethodName('locationManager:didUpdateHeading:')]               procedure locationManagerDidUpdateHeading(manager: CLLocationManager; didUpdateHeading: CLHeading); cdecl;
      [MethodName('locationManager:didFailWithError:')]               procedure locationManagerDidFailWithError(manager: CLLocationManager; didFailWithError: NSError); cdecl;
      [MethodName('locationManagerShouldDisplayHeadingCalibration:')] function locationManagerShouldDisplayHeadingCalibration(manager: CLLocationManager): Boolean; cdecl;
   End;

   TNeoiOSMagnetometerProvider = class(TOCLocal, CLLocationManagerDelegate, INeoMagnetometerProvider)
   private
      [Weak] FOwner : TObject;
      FLocationManager : CLLocationManager;
      procedure CheckManager;
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      
      { INeoMagnetometerProvider }
      procedure Start;
      procedure Stop;

      { CLLocationManagerDelegate }
      [MethodName('locationManager:didUpdateHeading:')]               procedure locationManagerDidUpdateHeading(manager: CLLocationManager; didUpdateHeading: CLHeading); cdecl;
      [MethodName('locationManager:didFailWithError:')]               procedure locationManagerDidFailWithError(manager: CLLocationManager; didFailWithError: NSError); cdecl;
      [MethodName('locationManagerShouldDisplayHeadingCalibration:')] function  locationManagerShouldDisplayHeadingCalibration(manager: CLLocationManager): Boolean; cdecl;
   end;

{$ENDIF}

implementation

{$IFDEF IOS}

uses
   NeoUI.Magnetometer;

type
   THackMagnetometer = class(TNeoMagnetometer);

{ TNeoiOSMagnetometerProvider }

constructor TNeoiOSMagnetometerProvider.Create(aOwner: TObject);
begin
   inherited Create;
   FOwner := aOwner;
end;

destructor TNeoiOSMagnetometerProvider.Destroy;
begin
   Stop;
   if FLocationManager <> nil then
   begin
      FLocationManager.setDelegate(nil);
      FLocationManager.release;
   end;
   inherited;
end;

procedure TNeoiOSMagnetometerProvider.CheckManager;
begin
   if FLocationManager = nil then
   begin
      FLocationManager := TCLLocationManager.Create;
      FLocationManager.setDelegate(GetObjectID);
      FLocationManager.setHeadingFilter(1.0); 
   end;
end;

procedure TNeoiOSMagnetometerProvider.Start;
begin
   CheckManager;
   FLocationManager.startUpdatingHeading;
end;

procedure TNeoiOSMagnetometerProvider.Stop;
begin
   if FLocationManager <> nil then
      FLocationManager.stopUpdatingHeading;
end;

{ CLLocationManagerDelegate }

procedure TNeoiOSMagnetometerProvider.locationManagerDidUpdateHeading(manager: CLLocationManager; didUpdateHeading: CLHeading);
var
   LData : TNeoMagnetometerData;
begin
   if FOwner = nil then Exit;
   
   LData.Heading     := didUpdateHeading.magneticHeading;
   LData.TrueHeading := didUpdateHeading.trueHeading;
   LData.Accuracy    := didUpdateHeading.headingAccuracy;
   LData.X           := didUpdateHeading.x;
   LData.Y           := didUpdateHeading.y;
   LData.Z           := didUpdateHeading.z;
   LData.Timestamp   := Now;
   
   THackMagnetometer(FOwner).DoChanged(LData);
end;

procedure TNeoiOSMagnetometerProvider.locationManagerDidFailWithError(manager: CLLocationManager; didFailWithError: NSError);
begin
end;

function TNeoiOSMagnetometerProvider.locationManagerShouldDisplayHeadingCalibration(manager: CLLocationManager): Boolean;
begin
   Result := False;
end;

{$ENDIF}

end.
