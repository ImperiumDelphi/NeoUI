unit NeoUI.ScreenRotation;

{ Orientacao fisica do aparelho via acelerometro (flat + hysterese).
  Nao depende da rotacao da Activity — adequado a UI locked em portrait. }

interface

uses
   System.SysUtils,
   System.Classes,
   System.Math,
   NeoUI.Interfaces,
   NeoUI.Accelerometer;

type
   TNeoScreenRotation = class(TInterfacedObject, INeoScreenRotation)
   private
      FAccelerometer : INeoAccelerometer;
      FOnChanged     : TProc<TNeoCaptureRotation>;
      FIsRunning     : Boolean;
      FCurrent       : TNeoCaptureRotation;
      FHysteresis    : Integer;
      procedure OnAccelerometerData(aData: TNeoAccelerometerData);
      function  IsDeviceFlat(const aData: TNeoAccelerometerData): Boolean;
      function  RotationFromAccelerometer(const aData: TNeoAccelerometerData): TNeoCaptureRotation;
      function  DeviceAngleDegrees(const aData: TNeoAccelerometerData): Integer;
      procedure ApplyRotation(const aValue: TNeoCaptureRotation);
   public
      constructor Create(const aAccelerometer: INeoAccelerometer = nil);
      destructor  Destroy; override;

      class function CompensationAngle(const aValue: TNeoCaptureRotation): Single; static;
      class function ToDegrees(const aValue: TNeoCaptureRotation): Integer; static;

      { INeoScreenRotation }
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  Current   : TNeoCaptureRotation;
      function  Degrees   : Integer;
      function  OnChanged(const aProc: TProc<TNeoCaptureRotation>): INeoScreenRotation;
      function  Hysteresis(const aDegrees: Integer): INeoScreenRotation;
   end;

implementation

{ TNeoScreenRotation }

constructor TNeoScreenRotation.Create(const aAccelerometer: INeoAccelerometer);
begin
inherited Create;
FHysteresis := 35;
FCurrent    := TNeoCaptureRotation.crRotation0;
FIsRunning  := False;
if aAccelerometer <> nil then
   FAccelerometer := aAccelerometer
else
   FAccelerometer := TNeoAccelerometer.Create;
end;

destructor TNeoScreenRotation.Destroy;
begin
Stop;
FAccelerometer := nil;
inherited;
end;

class function TNeoScreenRotation.ToDegrees(const aValue: TNeoCaptureRotation): Integer;
begin
case aValue of
   TNeoCaptureRotation.crRotation90:  Result := 90;
   TNeoCaptureRotation.crRotation180: Result := 180;
   TNeoCaptureRotation.crRotation270: Result := 270;
else
   Result := 0;
end;
end;

class function TNeoScreenRotation.CompensationAngle(const aValue: TNeoCaptureRotation): Single;
begin
{ Compensa UI travada em portrait: icones permanecem "para cima" no aparelho. }
Result := ToDegrees(aValue);
end;

function TNeoScreenRotation.IsDeviceFlat(const aData: TNeoAccelerometerData): Boolean;
var
   LXY2 : Double;
   LZ2  : Double;
begin
{ Heuristica do OrientationEventListener do Android. }
LXY2 := (aData.X * aData.X) + (aData.Y * aData.Y);
LZ2  := aData.Z * aData.Z;
Result := (LXY2 * 4) < LZ2;
end;

function TNeoScreenRotation.DeviceAngleDegrees(const aData: TNeoAccelerometerData): Integer;
begin
Result := Round(RadToDeg(ArcTan2(-aData.X, aData.Y)));
if Result < 0 then
   Inc(Result, 360);
end;

function TNeoScreenRotation.RotationFromAccelerometer(const aData: TNeoAccelerometerData): TNeoCaptureRotation;
var
   LAngle : Integer;
begin
LAngle := DeviceAngleDegrees(aData);
if (LAngle >= 45) and (LAngle < 135) then
   Result := TNeoCaptureRotation.crRotation270
else if (LAngle >= 135) and (LAngle < 225) then
   Result := TNeoCaptureRotation.crRotation180
else if (LAngle >= 225) and (LAngle < 315) then
   Result := TNeoCaptureRotation.crRotation90
else
   Result := TNeoCaptureRotation.crRotation0;
end;

procedure TNeoScreenRotation.ApplyRotation(const aValue: TNeoCaptureRotation);
begin
if not FIsRunning then
   Exit;
if aValue = FCurrent then
   Exit;
FCurrent := aValue;
if Assigned(FOnChanged) then
   FOnChanged(aValue);
end;

procedure TNeoScreenRotation.OnAccelerometerData(aData: TNeoAccelerometerData);
var
   LNew   : TNeoCaptureRotation;
   LAngle : Integer;
   LDist  : Integer;
   LRot   : TNeoCaptureRotation;
begin
if IsDeviceFlat(aData) then
   Exit;

LNew := RotationFromAccelerometer(aData);
if LNew = FCurrent then
   Exit;

LAngle := DeviceAngleDegrees(aData);
case LNew of
   TNeoCaptureRotation.crRotation270: LDist := Abs(LAngle - 90);
   TNeoCaptureRotation.crRotation180: LDist := Abs(LAngle - 180);
   TNeoCaptureRotation.crRotation90:  LDist := Abs(LAngle - 270);
else
   LDist := Min(LAngle, 360 - LAngle);
end;
if LDist > FHysteresis then
   Exit;

LRot := LNew;
TThread.Queue(nil,
   procedure
   begin
   ApplyRotation(LRot);
   end);
end;

procedure TNeoScreenRotation.Start;
begin
if FIsRunning then
   Exit;
FCurrent := TNeoCaptureRotation.crRotation0;
FAccelerometer
   .OnChanged(
      procedure(aData: TNeoAccelerometerData)
      begin
      OnAccelerometerData(aData);
      end)
   .Start;
FIsRunning := FAccelerometer.IsRunning;
if Assigned(FOnChanged) then
   FOnChanged(FCurrent);
end;

procedure TNeoScreenRotation.Stop;
begin
if not FIsRunning then
   Exit;
if FAccelerometer.IsRunning then
   FAccelerometer.Stop;
FIsRunning := False;
FOnChanged := nil; { evita Queue atrasado tocar UI/câmera após Hide }
end;

function TNeoScreenRotation.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

function TNeoScreenRotation.Current: TNeoCaptureRotation;
begin
Result := FCurrent;
end;

function TNeoScreenRotation.Degrees: Integer;
begin
Result := ToDegrees(FCurrent);
end;

function TNeoScreenRotation.OnChanged(const aProc: TProc<TNeoCaptureRotation>): INeoScreenRotation;
begin
FOnChanged := aProc;
Result := Self;
end;

function TNeoScreenRotation.Hysteresis(const aDegrees: Integer): INeoScreenRotation;
begin
if aDegrees < 0 then
   FHysteresis := 35
else
   FHysteresis := aDegrees;
Result := Self;
end;

end.
