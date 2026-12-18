unit NeoUI.Gyroscope.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   iOSapi.CoreMotion,
   iOSapi.Foundation,
   Macapi.ObjectiveC,
   NeoUI.Interfaces,
   NeoUI.Gyroscope.Provider;

type
   TNeoiOSGyroscopeProvider = class(TInterfacedObject, INeoGyroscopeProvider)
   private
      [Weak] FOwner  : TObject;
      FMotionManager : CMMotionManager;
      FHandlerGyro   : CMGyroHandler;
      FQueue         : NSOperationQueue;
      procedure HandleGyro(aData: CMGyroData; aError: NSError);
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
   end;
{$ENDIF}

implementation

{$IFDEF IOS}
uses
   NeoUI.Gyroscope;

type
   THackGyroscope = class(TNeoGyroscope);

{ TNeoiOSGyroscopeProvider }

constructor TNeoiOSGyroscopeProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner         := aOwner;
FMotionManager := TCMMotionManager.Create;
FQueue         := TNSOperationQueue.Create;
FHandlerGyro   := HandleGyro;
end;

destructor TNeoiOSGyroscopeProvider.Destroy;
begin
Stop;
FMotionManager.release;
FQueue.release;
inherited;
end;

procedure TNeoiOSGyroscopeProvider.HandleGyro(aData: CMGyroData; aError: NSError);
var
   LData : TNeoGyroscopeData;
begin
if (aError <> nil) or (aData = nil) or (FOwner = nil) then Exit;
LData.X := aData.rotationRate.x;
LData.Y := aData.rotationRate.y;
LData.Z := aData.rotationRate.z;
LData.Timestamp := Now;
THackGyroscope(FOwner).DoChanged(LData);
end;

procedure TNeoiOSGyroscopeProvider.Start;
begin
if not FMotionManager.isGyroAvailable then Exit;
FMotionManager.setGyroUpdateInterval(0.02); // 50Hz
FMotionManager.startGyroUpdatesToQueue(FQueue, HandleGyro);
end;

procedure TNeoiOSGyroscopeProvider.Stop;
begin
if FMotionManager.isGyroActive then
   FMotionManager.stopGyroUpdates;
end;

{$ENDIF}

end.
