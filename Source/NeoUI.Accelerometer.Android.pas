unit NeoUI.Accelerometer.Android;

interface

{ ANDROID}
uses
   System.SysUtils,
   System.Classes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Hardware,
   Androidapi.JNIBridge,
   Androidapi.Helpers,
   NeoUI.Interfaces,
   NeoUI.Accelerometer.Provider;

type
   [JavaSignature('android/hardware/SensorEventListener')]
   TNeoAccelerometerListener = class(TJavaLocal, JSensorEventListener)
   private
      [Weak] FOwner : TObject;
   public
      constructor Create(aOwner : TObject);
      { JSensorEventListener }
      procedure onAccuracyChanged(sensor : JSensor; accuracy : Integer); cdecl;
      procedure onSensorChanged(event : JSensorEvent); cdecl;
   end;

   TNeoAndroidAccelerometerProvider = class(TInterfacedObject, INeoAccelerometerProvider)
   private
      [Weak] FOwner  : TObject;
      FSensorManager : JSensorManager;
      FAccSensor     : JSensor;
      FListener      : JSensorEventListener;
      FRate          : TNeoSensorRate;
      FIsRunning     : Boolean;
      function RateToDelay(const aRate: TNeoSensorRate): Integer;
   public
      constructor Create(aOwner : TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
      procedure SetRate(const aRate: TNeoSensorRate);
   end;
{}

implementation

{ ANDROID}
uses
   NeoUI.Accelerometer,
   Androidapi.JNI.JavaTypes,
   System.Math;

type
   THackAccelerometer = class(TNeoAccelerometer);

{ TNeoAccelerometerListener }

constructor TNeoAccelerometerListener.Create(aOwner : TObject);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoAccelerometerListener.onAccuracyChanged(sensor : JSensor; accuracy : Integer);
begin
end;

procedure TNeoAccelerometerListener.onSensorChanged(event : JSensorEvent);
var
   LData   : TNeoAccelerometerData;
   LValues : TJavaArray<Single>;
   LX, LY, LZ : Double;
   LSensor : JSensor;
begin
if (event = nil) or (FOwner = nil) then Exit;
LSensor := event.sensor;
if (LSensor = nil) or (LSensor.getType <> TJSensor.JavaClass.TYPE_ACCELEROMETER) then Exit;

{ event.values cria GlobalRef via WrapJNIArray — liberar sempre (senao abort apos idle). }
LValues := event.values;
if LValues = nil then Exit;
try
   if LValues.Length < 3 then Exit;
   LX := LValues.Items[0];
   LY := LValues.Items[1];
   LZ := LValues.Items[2];
finally
   LValues.Free;
   end;

LData.X := LX;
LData.Y := LY;
LData.Z := LZ;
{ Eixos do Android em retrato (tela para cima): +X direita, +Y topo, +Z cima.
  Pitch = inclinação frente/trás (eixo Y); Roll = inclinação esquerda/direita (eixo X).
  Alinhado com a convenção do iOS CMDeviceMotion.attitude.pitch / roll. }
LData.Pitch     := RadToDeg(ArcTan2(LY, Sqrt(LX * LX + LZ * LZ)));
LData.Roll      := RadToDeg(ArcTan2(-LX, LZ));
LData.Timestamp := Now;
THackAccelerometer(FOwner).DoChanged(LData);
end;

{ TNeoAndroidAccelerometerProvider }

constructor TNeoAndroidAccelerometerProvider.Create(aOwner : TObject);
var
   LService : JObject;
begin
inherited Create;
FOwner     := aOwner;
FRate      := srUI;
FIsRunning := False;
LService   := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.SENSOR_SERVICE);
FSensorManager := TJSensorManager.Wrap((LService as ILocalObject).GetObjectID);
FAccSensor := FSensorManager.getDefaultSensor(TJSensor.JavaClass.TYPE_ACCELEROMETER);
FListener  := TNeoAccelerometerListener.Create(FOwner);
end;

destructor TNeoAndroidAccelerometerProvider.Destroy;
begin
Stop;
inherited;
end;

function TNeoAndroidAccelerometerProvider.RateToDelay(const aRate: TNeoSensorRate): Integer;
begin
case aRate of
   srNormal:  Result := TJSensorManager.JavaClass.SENSOR_DELAY_NORMAL;
   srUI:      Result := TJSensorManager.JavaClass.SENSOR_DELAY_UI;
   srGame:    Result := TJSensorManager.JavaClass.SENSOR_DELAY_GAME;
   srFastest: Result := TJSensorManager.JavaClass.SENSOR_DELAY_FASTEST;
else
   Result := TJSensorManager.JavaClass.SENSOR_DELAY_UI;
   end;
end;

procedure TNeoAndroidAccelerometerProvider.Start;
begin
if FIsRunning then Exit;
if FAccSensor <> nil then
   begin
   FSensorManager.registerListener(FListener, FAccSensor, RateToDelay(FRate));
   FIsRunning := True;
   end;
end;

procedure TNeoAndroidAccelerometerProvider.Stop;
begin
if not FIsRunning then Exit;
if Assigned(FSensorManager) and (FListener <> nil) then
   begin
   FSensorManager.unregisterListener(FListener);
   FIsRunning := False;
   end;
end;

procedure TNeoAndroidAccelerometerProvider.SetRate(const aRate: TNeoSensorRate);
begin
if FRate = aRate then Exit;
FRate := aRate;
if FIsRunning and (FAccSensor <> nil) and (FSensorManager <> nil) and (FListener <> nil) then
   begin
   FSensorManager.unregisterListener(FListener);
   FSensorManager.registerListener(FListener, FAccSensor, RateToDelay(FRate));
   end;
end;

{}

end.
