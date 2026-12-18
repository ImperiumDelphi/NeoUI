unit NeoUI.Accelerometer.iOS;

interface

{ IOS}
uses
   System.SysUtils,
   System.Classes,
   iOSapi.CoreMotion,
   iOSapi.Foundation,
   Macapi.ObjectiveC,
   NeoUI.Interfaces,
   NeoUI.Accelerometer.Provider;

type
   TNeoiOSAccelerometerProvider = class(TInterfacedObject, INeoAccelerometerProvider)
   private
      [Weak] FOwner  : TObject;
      FMotionManager : CMMotionManager;
      FHandlerMotion : CMDeviceMotionHandler;
      FQueue         : NSOperationQueue;
      FRate          : TNeoSensorRate;
      procedure HandleMotion(aMotion: CMDeviceMotion; aError: NSError);
      function  RateToInterval(const aRate: TNeoSensorRate): Double;
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
      procedure SetRate(const aRate: TNeoSensorRate);
   end;
{}

implementation

{ IOS}
uses
   NeoUI.Accelerometer,
   System.Math;

type
   THackAccelerometer = class(TNeoAccelerometer);

{ TNeoiOSAccelerometerProvider }

constructor TNeoiOSAccelerometerProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner         := aOwner;
FRate          := srUI;
FMotionManager := TCMMotionManager.Create;
FQueue         := TNSOperationQueue.Create;
FHandlerMotion := HandleMotion;
end;

destructor TNeoiOSAccelerometerProvider.Destroy;
begin
Stop;
FMotionManager.release;
FQueue.release;
inherited;
end;

function TNeoiOSAccelerometerProvider.RateToInterval(const aRate: TNeoSensorRate): Double;
begin
case aRate of
   srNormal:  Result := 0.20;
   srUI:      Result := 0.05;
   srGame:    Result := 0.0166667;
   srFastest: Result := 0.010;
else
   Result := 0.05;
   end;
end;

procedure TNeoiOSAccelerometerProvider.HandleMotion(aMotion: CMDeviceMotion; aError: NSError);
var
   LData : TNeoAccelerometerData;
begin
if (aError <> nil) or (aMotion = nil) or (FOwner = nil) then Exit;
// m/s^2 (G * 9.8)
LData.X := aMotion.gravity.x * 9.8 + aMotion.userAcceleration.x * 9.8;
LData.Y := aMotion.gravity.y * 9.8 + aMotion.userAcceleration.y * 9.8;
LData.Z := aMotion.gravity.z * 9.8 + aMotion.userAcceleration.z * 9.8;
// Orientation (Euler Angles)
LData.Pitch     := RadToDeg(aMotion.attitude.pitch);
LData.Roll      := RadToDeg(aMotion.attitude.roll);
LData.Timestamp := Now;
THackAccelerometer(FOwner).DoChanged(LData);
end;

procedure TNeoiOSAccelerometerProvider.Start;
begin
if not FMotionManager.isDeviceMotionAvailable then Exit;
FMotionManager.setDeviceMotionUpdateInterval(RateToInterval(FRate));
FMotionManager.startDeviceMotionUpdatesToQueue(FQueue, FHandlerMotion);
end;

procedure TNeoiOSAccelerometerProvider.Stop;
begin
if FMotionManager.isDeviceMotionActive then
   FMotionManager.stopDeviceMotionUpdates;
end;

procedure TNeoiOSAccelerometerProvider.SetRate(const aRate: TNeoSensorRate);
begin
FRate := aRate;
if FMotionManager <> nil then
   FMotionManager.setDeviceMotionUpdateInterval(RateToInterval(FRate));
end;

{}

end.
