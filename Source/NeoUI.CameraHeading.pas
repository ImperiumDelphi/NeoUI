{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes

  Azimute da lente da câmera (Hardware.CameraHeading).
  Combina Magnetometer + ScreenRotation + Facing.

  Convenção de offsets (validar no device):
  - TNeoCaptureRotation.crRotation0   → +0
  - TNeoCaptureRotation.crRotation90  → +90   (landscape, topo à esquerda)
  - TNeoCaptureRotation.crRotation180 → +180
  - TNeoCaptureRotation.crRotation270 → +270  (landscape, topo à direita)
  - TNeoCameraFacing.cfFront       → +180
*******************************************************************************}
unit NeoUI.CameraHeading;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Math,
   NeoUI.Interfaces;

type
   TNeoCameraHeading = class(TInterfacedObject, INeoCameraHeading)
   private
      FMagnetometer : INeoMagnetometer;
      FScreenRot    : INeoScreenRotation;
      FOnChanged    : TProc<TNeoCameraHeadingData>;
      FIsRunning    : Boolean;
      FFacing       : TNeoCameraFacing;
      FCurrent      : TNeoCameraHeadingData;
      FHasMagSample : Boolean;
      FLastMag      : TNeoMagnetometerData;

      class function Normalize360(const aDegrees: Double): Double; static;
      class function RotationOffset(const aRotation: TNeoCaptureRotation): Double; static;
      class function FacingOffset(const aFacing: TNeoCameraFacing): Double; static;

      procedure ApplyFromSensors(const aMag: TNeoMagnetometerData; const aRotation: TNeoCaptureRotation);
      procedure EmitCurrent;
      procedure OnMagChanged(const aData: TNeoMagnetometerData);
      procedure OnRotationChanged(const aRotation: TNeoCaptureRotation);
   public
      constructor Create(const aMagnetometer: INeoMagnetometer = nil;
         const aScreenRotation: INeoScreenRotation = nil);
      destructor Destroy; override;

      { INeoCameraHeading }
      procedure Start;
      procedure Stop;
      function  IsRunning: Boolean;
      function  Current: TNeoCameraHeadingData;
      Function  Facing : TNeoCameraFacingValuePicker<INeoCameraHeading>;
      function  OnChanged(const aProc: TProc<TNeoCameraHeadingData>): INeoCameraHeading;
   end;

implementation

uses
   NeoUI.Magnetometer,
   NeoUI.ScreenRotation;

{ TNeoCameraHeading }

class function TNeoCameraHeading.Normalize360(const aDegrees: Double): Double;
begin
Result := aDegrees;
while Result < 0 do
   Result := Result + 360;
while Result >= 360 do
   Result := Result - 360;
end;

class function TNeoCameraHeading.RotationOffset(const aRotation: TNeoCaptureRotation): Double;
begin
case aRotation of
   TNeoCaptureRotation.crRotation90:  Result := 90;
   TNeoCaptureRotation.crRotation180: Result := 180;
   TNeoCaptureRotation.crRotation270: Result := 270;
else
   Result := 0;
end;
end;

class function TNeoCameraHeading.FacingOffset(const aFacing: TNeoCameraFacing): Double;
begin
if aFacing = TNeoCameraFacing.cfFront then
   Result := 180
else
   Result := 0;
end;

constructor TNeoCameraHeading.Create(const aMagnetometer: INeoMagnetometer;
   const aScreenRotation: INeoScreenRotation);
begin
inherited Create;
FFacing       := TNeoCameraFacing.cfBack;
FIsRunning    := False;
FHasMagSample := False;

if aMagnetometer <> nil then
   FMagnetometer := aMagnetometer
else
   FMagnetometer := TNeoMagnetometer.Create;

if aScreenRotation <> nil then
   FScreenRot := aScreenRotation
else
   FScreenRot := TNeoScreenRotation.Create;

FillChar(FCurrent, SizeOf(FCurrent), 0);
FCurrent.Facing   := FFacing;
FCurrent.Rotation := TNeoCaptureRotation.crRotation0;
end;

destructor TNeoCameraHeading.Destroy;
begin
Stop;
FMagnetometer := nil;
FScreenRot    := nil;
inherited;
end;

procedure TNeoCameraHeading.ApplyFromSensors(const aMag: TNeoMagnetometerData;
   const aRotation: TNeoCaptureRotation);
var
   LOffset : Double;
   LTrue   : Double;
begin
LOffset := RotationOffset(aRotation) + FacingOffset(FFacing);

FCurrent.Heading     := Normalize360(aMag.Heading + LOffset);
LTrue                := aMag.TrueHeading;
if (LTrue < 0) or IsNan(LTrue) then
   LTrue := aMag.Heading;
FCurrent.TrueHeading := Normalize360(LTrue + LOffset);
FCurrent.Accuracy    := aMag.Accuracy;
FCurrent.Rotation    := aRotation;
FCurrent.Facing      := FFacing;
FCurrent.Timestamp   := aMag.Timestamp;
if FCurrent.Timestamp = 0 then
   FCurrent.Timestamp := Now;
end;

procedure TNeoCameraHeading.EmitCurrent;
begin
if Assigned(FOnChanged) then
   FOnChanged(FCurrent);
end;

procedure TNeoCameraHeading.OnMagChanged(const aData: TNeoMagnetometerData);
var
   LRot : TNeoCaptureRotation;
begin
FLastMag      := aData;
FHasMagSample := True;
if FScreenRot <> nil then
   LRot := FScreenRot.Current
else
   LRot := FCurrent.Rotation;
ApplyFromSensors(aData, LRot);
EmitCurrent;
end;

procedure TNeoCameraHeading.OnRotationChanged(const aRotation: TNeoCaptureRotation);
begin
if not FHasMagSample then
   begin
   FCurrent.Rotation := aRotation;
   FCurrent.Facing   := FFacing;
   Exit;
   end;
ApplyFromSensors(FLastMag, aRotation);
EmitCurrent;
end;

procedure TNeoCameraHeading.Start;
begin
if FIsRunning then
   Exit;

FScreenRot
   .OnChanged(
      procedure(aRot: TNeoCaptureRotation)
      begin
      OnRotationChanged(aRot);
      end)
   .Start;

FMagnetometer
   .OnChanged(
      procedure(aData: TNeoMagnetometerData)
      begin
      OnMagChanged(aData);
      end)
   .Start;

FIsRunning := FMagnetometer.IsRunning;
FCurrent.Facing   := FFacing;
FCurrent.Rotation := FScreenRot.Current;
if FHasMagSample then
   begin
   ApplyFromSensors(FLastMag, FScreenRot.Current);
   EmitCurrent;
   end;
end;

procedure TNeoCameraHeading.Stop;
begin
if not FIsRunning then
   Exit;
{ MVP: uso exclusivo — para os sensores que esta fachada iniciou. }
if FMagnetometer.IsRunning then
   FMagnetometer.Stop;
if FScreenRot.IsRunning then
   FScreenRot.Stop;
FIsRunning := False;
end;

function TNeoCameraHeading.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

function TNeoCameraHeading.Current: TNeoCameraHeadingData;
begin
Result := FCurrent;
end;

Function TNeoCameraHeading.Facing : TNeoCameraFacingValuePicker<INeoCameraHeading>;
Begin
Result := TNeoCameraFacingValuePicker<INeoCameraHeading>.Create(
   Procedure(aValue : TNeoCameraFacing)
   Begin
   FFacing         := aValue;
   FCurrent.Facing := aValue;
   If FIsRunning And FHasMagSample Then
      Begin
      ApplyFromSensors(FLastMag, FScreenRot.Current);
      EmitCurrent;
      End;
   End, Self);
End;

function TNeoCameraHeading.OnChanged(const aProc: TProc<TNeoCameraHeadingData>): INeoCameraHeading;
begin
FOnChanged := aProc;
Result := Self;
end;

end.
