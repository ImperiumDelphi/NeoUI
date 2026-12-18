unit NeoUI.Magnetometer.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Hardware,
   Androidapi.JNIBridge,
   Androidapi.Helpers,
   NeoUI.Interfaces,
   NeoUI.Magnetometer.Provider;

type
   TNeoMagnetometerListener = class(TJavaLocal, JSensorEventListener)
   private
      [Weak] FOwner     : TObject;
      FMagValues        : TArray<Single>;
      FAccValues        : TArray<Single>;
      FMagStatus        : Integer;
      FAccStatus        : Integer;
      FHasRotVector     : Boolean;
      FHasSmooth        : Boolean;
      FSinSmooth        : Double;
      FCosSmooth        : Double;
      function  StatusToAccuracyDegrees(const aStatus: Integer): Double;
      function  CombinedAccuracyDegrees: Double;
      function  SmoothHeading(const aRawDeg: Double): Double;
      procedure EmitHeadingFromMatrix(const aR: TJavaArray<Single>);
      procedure UpdateHeading;
   public
      constructor Create(aOwner : TObject; const aHasRotVector : Boolean);
      { JSensorEventListener }
      procedure onAccuracyChanged(sensor : JSensor; accuracy : Integer); cdecl;
      procedure onSensorChanged(event : JSensorEvent); cdecl;
   end;

   TNeoAndroidMagnetometerProvider = class(TInterfacedObject, INeoMagnetometerProvider)
   private
      [Weak] FOwner  : TObject;
      FSensorManager : JSensorManager;
      FRotSensor     : JSensor;
      FMagSensor     : JSensor;
      FAccSensor     : JSensor;
      FListener      : TNeoMagnetometerListener;
   public
      constructor Create(aOwner : TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}
uses
   NeoUI.Magnetometer,
   Androidapi.JNI.JavaTypes,
   System.Math;

type
   THackMagnetometer = class(TNeoMagnetometer);

{ TNeoMagnetometerListener }

constructor TNeoMagnetometerListener.Create(aOwner : TObject; const aHasRotVector : Boolean);
begin
inherited Create;
FOwner        := aOwner;
FHasRotVector := aHasRotVector;
FHasSmooth    := False;
FSinSmooth    := 0;
FCosSmooth    := 1;
SetLength(FMagValues, 3);
SetLength(FAccValues, 3);
{ Ainda sem callback → tratar como não confiável (mesmo espírito do iOS: Accuracy < 0). }
FMagStatus := TJSensorManager.JavaClass.SENSOR_STATUS_UNRELIABLE;
FAccStatus := TJSensorManager.JavaClass.SENSOR_STATUS_UNRELIABLE;
end;

function TNeoMagnetometerListener.StatusToAccuracyDegrees(const aStatus: Integer): Double;
begin
{ Android só expõe enum qualitativo; mapeamos para incerteza aproximada em graus
  (mesma unidade do iOS headingAccuracy). Negativo = inválido/não confiável. }
if aStatus = TJSensorManager.JavaClass.SENSOR_STATUS_ACCURACY_HIGH then
   Result := 10
else if aStatus = TJSensorManager.JavaClass.SENSOR_STATUS_ACCURACY_MEDIUM then
   Result := 25
else if aStatus = TJSensorManager.JavaClass.SENSOR_STATUS_ACCURACY_LOW then
   Result := 45
else
   { UNRELIABLE / NO_CONTACT / desconhecido }
   Result := -1;
end;

function TNeoMagnetometerListener.CombinedAccuracyDegrees: Double;
var
   LMag : Double;
   LAcc : Double;
begin
{ Heading usa mag + accel; reporta a pior (maior incerteza). Negativo ganha. }
LMag := StatusToAccuracyDegrees(FMagStatus);
LAcc := StatusToAccuracyDegrees(FAccStatus);
if (LMag < 0) or (LAcc < 0) then
   Result := -1
else
   Result := Max(LMag, LAcc);
end;

procedure TNeoMagnetometerListener.onAccuracyChanged(sensor : JSensor; accuracy : Integer);
begin
if sensor = nil then
   Exit;
if sensor.getType = TJSensor.JavaClass.TYPE_MAGNETIC_FIELD then
   FMagStatus := accuracy
else if sensor.getType = TJSensor.JavaClass.TYPE_ACCELEROMETER then
   FAccStatus := accuracy;
end;

procedure TNeoMagnetometerListener.onSensorChanged(event : JSensorEvent);
var
   I       : Integer;
   LValues : TJavaArray<Single>;
   LSensor : JSensor;
   LType   : Integer;
   LR      : TJavaArray<Single>;
begin
If event = nil Then Exit;
LSensor := event.sensor;
If LSensor = nil Then Exit;
LType := LSensor.getType;

LValues := event.values;
If LValues = nil Then Exit;
try
   If LValues.Length < 3 Then Exit;
   If LType = TJSensor.JavaClass.TYPE_ROTATION_VECTOR Then
      begin
      FAccStatus := event.accuracy;
      LR := TJavaArray<Single>.Create(9);
      try
         TJSensorManager.JavaClass.getRotationMatrixFromVector(LR, LValues);
         EmitHeadingFromMatrix(LR);
      finally
         LR.Free;
         end;
      end
   Else If LType = TJSensor.JavaClass.TYPE_MAGNETIC_FIELD Then
      begin
      For I := 0 To 2 do
         FMagValues[I] := LValues.Items[I];
      FMagStatus := event.accuracy;
      If Not FHasRotVector Then
         UpdateHeading;
      end
   Else If LType = TJSensor.JavaClass.TYPE_ACCELEROMETER Then
      begin
      For I := 0 To 2 do
         FAccValues[I] := LValues.Items[I];
      FAccStatus := event.accuracy;
      If Not FHasRotVector Then
         UpdateHeading;
      end;
finally
   LValues.Free;
   end;
end;

function TNeoMagnetometerListener.SmoothHeading(const aRawDeg: Double): Double;
const
   CAlpha = 0.25;
var
   LRad : Double;
   LSin : Double;
   LCos : Double;
begin
LRad := DegToRad(aRawDeg);
LSin := Sin(LRad);
LCos := Cos(LRad);
if not FHasSmooth then
   begin
   FSinSmooth := LSin;
   FCosSmooth := LCos;
   FHasSmooth := True;
   end
else
   begin
   FSinSmooth := FSinSmooth + CAlpha * (LSin - FSinSmooth);
   FCosSmooth := FCosSmooth + CAlpha * (LCos - FCosSmooth);
   end;
Result := RadToDeg(ArcTan2(FSinSmooth, FCosSmooth));
if Result < 0 then
   Result := Result + 360.0;
end;

procedure TNeoMagnetometerListener.EmitHeadingFromMatrix(const aR: TJavaArray<Single>);
var
   LUseR       : TJavaArray<Single>;
   LRemapped   : TJavaArray<Single>;
   Orientation : TJavaArray<Single>;
   LData       : TNeoMagnetometerData;
   LHeading    : Double;
begin
LRemapped   := nil;
Orientation := TJavaArray<Single>.Create(3);
try
   LUseR := aR;
   { Quando o celular está inclinado quase em pé (> 60°), remapeia eixos para evitar
     gimbal lock e inversão de 180° ao apontar o aparelho na vertical. }
   if Abs(aR.Items[8]) < 0.5 then
      begin
      LRemapped := TJavaArray<Single>.Create(9);
      if TJSensorManager.JavaClass.remapCoordinateSystem(
            aR,
            TJSensorManager.JavaClass.AXIS_X,
            TJSensorManager.JavaClass.AXIS_Z,
            LRemapped) then
         LUseR := LRemapped;
      end;

   TJSensorManager.JavaClass.getOrientation(LUseR, Orientation);
   LHeading := RadToDeg(Orientation.Items[0]);
   if LHeading < 0 then
      LHeading := LHeading + 360.0;
   LHeading := SmoothHeading(LHeading);

   LData.Heading     := LHeading;
   LData.TrueHeading := LHeading;
   LData.X           := FMagValues[0];
   LData.Y           := FMagValues[1];
   LData.Z           := FMagValues[2];
   LData.Accuracy    := CombinedAccuracyDegrees;
   LData.Timestamp   := Now;

   if Assigned(FOwner) then
      THackMagnetometer(FOwner).DoChanged(LData);
finally
   Orientation.Free;
   if LRemapped <> nil then
      LRemapped.Free;
   end;
end;

procedure TNeoMagnetometerListener.UpdateHeading;
var
   R, I        : TJavaArray<Single>;
   JMag, JAcc  : TJavaArray<Single>;
   K           : Integer;
begin
if (FMagValues[0] = 0) and (FMagValues[1] = 0) and (FMagValues[2] = 0) then Exit;
if (FAccValues[0] = 0) and (FAccValues[1] = 0) and (FAccValues[2] = 0) then Exit;

R    := TJavaArray<Single>.Create(9);
I    := TJavaArray<Single>.Create(9);
JAcc := TJavaArray<Single>.Create(3);
JMag := TJavaArray<Single>.Create(3);
for K := 0 to 2 do
   begin
   JAcc.Items[K] := FAccValues[K];
   JMag.Items[K] := FMagValues[K];
   end;

try
   if TJSensorManager.JavaClass.getRotationMatrix(R, I, JAcc, JMag) then
      EmitHeadingFromMatrix(R);
finally
   R.Free;
   I.Free;
   JAcc.Free;
   JMag.Free;
   end;
end;

{ TNeoAndroidMagnetometerProvider }

constructor TNeoAndroidMagnetometerProvider.Create(aOwner : TObject);
var
   LService : JObject;
begin
inherited Create;
FOwner := aOwner;
LService := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.SENSOR_SERVICE);
FSensorManager := TJSensorManager.Wrap((LService as ILocalObject).GetObjectID);

FRotSensor := FSensorManager.getDefaultSensor(TJSensor.JavaClass.TYPE_ROTATION_VECTOR);
FMagSensor := FSensorManager.getDefaultSensor(TJSensor.JavaClass.TYPE_MAGNETIC_FIELD);
FAccSensor := FSensorManager.getDefaultSensor(TJSensor.JavaClass.TYPE_ACCELEROMETER);

FListener := TNeoMagnetometerListener.Create(FOwner, FRotSensor <> nil);
end;

destructor TNeoAndroidMagnetometerProvider.Destroy;
begin
Stop;
inherited;
end;

procedure TNeoAndroidMagnetometerProvider.Start;
begin
if FRotSensor <> nil then
   FSensorManager.registerListener(FListener, FRotSensor, TJSensorManager.JavaClass.SENSOR_DELAY_UI);
if FMagSensor <> nil then
   FSensorManager.registerListener(FListener, FMagSensor, TJSensorManager.JavaClass.SENSOR_DELAY_UI);
if (FRotSensor = nil) and (FAccSensor <> nil) then
   FSensorManager.registerListener(FListener, FAccSensor, TJSensorManager.JavaClass.SENSOR_DELAY_UI);
end;

procedure TNeoAndroidMagnetometerProvider.Stop;
begin
if Assigned(FSensorManager) and Assigned(FListener) then
   FSensorManager.unregisterListener(FListener);
end;

{$ENDIF}

end.
