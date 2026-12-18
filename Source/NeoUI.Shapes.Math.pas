unit NeoUI.Shapes.Math;

interface

uses
   System.Types, System.Math, System.Math.Vectors, System.Generics.Collections;

const
   DistanceEpsilon        = 1E-4;
   AngleEpsilon           = 1E-6;
   RelaxedDistanceEpsilon = 5E-3;
   FloatPi                = PI;
   TwoPi                  = 2 * PI;

type
   TNeoPoint = TPointF;

   TNeoPointTransformer = Reference To Function(const aX, aY : Single) : TNeoPoint;

   TNeoTransform = Class
   Public
      Class Function Scale(const aX, aY : Single) : TNeoPointTransformer;
      Class Function Rotate(const aAngleDegrees : Single; const aCenterX : Single = 0; const aCenterY : Single = 0) : TNeoPointTransformer;
      Class Function Translate(const aDX, aDY : Single) : TNeoPointTransformer;
   End;

   TNeoPointHelper = record helper for TNeoPoint
   public
      Function GetDistance: Single;
      Function GetDistanceSquared: Single;
      Function DotProduct(const aOther: TNeoPoint): Single; Overload;
      Function DotProduct(const aOtherX, aOtherY: Single): Single; Overload;
      Function Clockwise(const aOther: TNeoPoint): Boolean;
      Function GetDirection: TNeoPoint;
      Function Rotate90 : TNeoPoint;
      Function Modulo(const aOperand : Single) : TNeoPoint;
      Function AngleDegrees : Single;
   End;

   TNeoCubic = class
   protected
      FPoints: TArray<Single>;
      Function  GetPoint(const aIndex: Integer): Single; inline;
   public
      Constructor Create(const aPoints: TArray<Single>); Overload;
      Constructor Create(const aAnchor0X, aAnchor0Y, aControl0X, aControl0Y, aControl1X, aControl1Y, aAnchor1X, aAnchor1Y: Single); Overload;
      Constructor Create(const aAnchor0, aControl0, aControl1, aAnchor1: TNeoPoint); Overload;

      Property Anchor0X  : Single Index 0 Read GetPoint;
      Property Anchor0Y  : Single Index 1 Read GetPoint;
      Property Control0X : Single Index 2 Read GetPoint;
      Property Control0Y : Single Index 3 Read GetPoint;
      Property Control1X : Single Index 4 Read GetPoint;
      Property Control1Y : Single Index 5 Read GetPoint;
      Property Anchor1X  : Single Index 6 Read GetPoint;
      Property Anchor1Y  : Single Index 7 Read GetPoint;
      Property Points    : TArray<Single> Read FPoints;

      Function  PointOnCurve(const aT: Single): TNeoPoint;
      Function  ZeroLength: Boolean;
      Function  ConvexTo(const aNext: TNeoCubic): Boolean;
      Procedure CalculateBounds(Var aBounds: TArray<Single>; const aApproximate: Boolean = False);
      Function  Split(const aT: Single): TPair<TNeoCubic, TNeoCubic>;
      Function  Reverse: TNeoCubic;

      Function  Add(const aOther: TNeoCubic): TNeoCubic;
      Function  Multiply(const aX: Single): TNeoCubic;
      Function  Divide(const aX: Single): TNeoCubic;
      Function  Transformed(const aF: TNeoPointTransformer): TNeoCubic;

      Class Function StraightLine(const aX0, aY0, aX1, aY1: Single): TNeoCubic;
      Class Function CircularArc(const aCenterX, aCenterY, aX0, aY0, aX1, aY1: Single): TNeoCubic;
      Class Function Empty(const aX0, aY0: Single): TNeoCubic;
   end;

   TNeoMutableCubic = class(TNeoCubic)
   private
      Procedure TransformOnePoint(const aF: TNeoPointTransformer; const aIx: Integer);
   public
      Procedure Transform(const aF: TNeoPointTransformer);
      Procedure Interpolate(const aC1, aC2: TNeoCubic; const aProgress: Single);
   end;

   TNeoFindMinimumFunction = reference to function(const aValue: Single): Single;

   TNeoShapesMath = class
   public
      Class Function PositiveModulo(const aNum, aMod: Single): Single;
      Class Function CollinearIsh(const aX, aY, aBX, aBY, aCX, aCY: Single; const aTolerance: Single = DistanceEpsilon): Boolean;
      Class Function Convex(const aPrevious, aCurrent, aNext: TNeoPoint): Boolean;
      Class Function FindMinimum(const aV0, aV1: Single; const aTolerance: Single; const aF: TNeoFindMinimumFunction): Single;
      Class Function DirectionVector(const aAngleRadians: Single): TNeoPoint; Overload;
      Class Function DirectionVector(const aX, aY: Single): TNeoPoint; Overload;
      Class Function Interpolate(const aStart, aStop, aFraction: Single): Single; Overload;
      Class Function Interpolate(const aStart, aStop: TNeoPoint; const aFraction: Single): TNeoPoint; Overload;
      Class Function LineIntersection(const aP0, aD0, aP1, aD1: TNeoPoint; Var aIntersect: TNeoPoint): Boolean;
   end;

implementation

{ TNeoPointHelper }

function TNeoPointHelper.GetDistance: Single;
begin
Result := Sqrt(X * X + Y * Y);
end;

function TNeoPointHelper.GetDistanceSquared: Single;
begin
Result := X * X + Y * Y;
end;

function TNeoPointHelper.DotProduct(const aOther: TNeoPoint): Single;
begin
Result := X * aOther.X + Y * aOther.Y;
end;

function TNeoPointHelper.DotProduct(const aOtherX, aOtherY: Single): Single;
begin
Result := X * aOtherX + Y * aOtherY;
end;

function TNeoPointHelper.Clockwise(const aOther: TNeoPoint): Boolean;
begin
Result := X * aOther.Y - Y * aOther.X > 0;
end;

function TNeoPointHelper.GetDirection: TNeoPoint;
Var
   LD: Single;
begin
LD := GetDistance;
If LD > 0 Then Result := TNeoPoint.Create(X / LD, Y / LD)
Else Result           := TNeoPoint.Create(0, 0);
end;

function TNeoPointHelper.Rotate90: TNeoPoint;
begin
// Rotação 90° horária (igual ao Kotlin/Compose): (X, Y) → (Y, -X)
Result := TNeoPoint.Create(Y, -X);
end;

Function TNeoPointHelper.Modulo(const aOperand : Single) : TNeoPoint;
Begin
Result := TNeoPoint.Create(X - Trunc(X / aOperand) * aOperand, Y - Trunc(Y / aOperand) * aOperand);
End;

Function TNeoPointHelper.AngleDegrees : Single;
Begin
Result := RadToDeg(ArcTan2(Y, X));
End;

{ TNeoTransform }

Class Function TNeoTransform.Scale(const aX, aY : Single) : TNeoPointTransformer;
Begin
Result := Function(const aPX, aPY : Single) : TNeoPoint
   Begin
   Result := TNeoPoint.Create(aPX * aX, aPY * aY);
   End;
End;

Class Function TNeoTransform.Rotate(const aAngleDegrees, aCenterX, aCenterY : Single) : TNeoPointTransformer;
Var
   LAngle : Single;
Begin
LAngle := DegToRad(aAngleDegrees);
Result := Function(const aPX, aPY : Single) : TNeoPoint
   Var
      LDX : Single;
      LDY : Single;
   Begin
   LDX := aPX - aCenterX;
   LDY := aPY - aCenterY;
   Result := TNeoPoint.Create(LDX * Cos(LAngle) - LDY * Sin(LAngle) + aCenterX, LDX * Sin(LAngle) + LDY * Cos(LAngle) + aCenterY);
   End;
End;

Class Function TNeoTransform.Translate(const aDX, aDY : Single) : TNeoPointTransformer;
Begin
Result := Function(const aPX, aPY : Single) : TNeoPoint
   Begin
   Result := TNeoPoint.Create(aPX + aDX, aPY + aDY);
   End;
End;

{ TNeoCubic }

constructor TNeoCubic.Create(const aPoints: TArray<Single>);
begin
SetLength(FPoints, 8);
Move(aPoints[0], FPoints[0], SizeOf(Single) * 8);
end;

constructor TNeoCubic.Create(const aAnchor0X, aAnchor0Y, aControl0X, aControl0Y, aControl1X, aControl1Y, aAnchor1X, aAnchor1Y: Single);
begin
SetLength(FPoints, 8);
FPoints[0] := aAnchor0X;
FPoints[1] := aAnchor0Y;
FPoints[2] := aControl0X;
FPoints[3] := aControl0Y;
FPoints[4] := aControl1X;
FPoints[5] := aControl1Y;
FPoints[6] := aAnchor1X;
FPoints[7] := aAnchor1Y;
end;

constructor TNeoCubic.Create(const aAnchor0, aControl0, aControl1, aAnchor1: TNeoPoint);
begin
Create(aAnchor0.X, aAnchor0.Y, aControl0.X, aControl0.Y, aControl1.X, aControl1.Y, aAnchor1.X, aAnchor1.Y);
end;

function TNeoCubic.GetPoint(const aIndex: Integer): Single;
begin
Result := FPoints[aIndex];
end;

function TNeoCubic.PointOnCurve(const aT: Single): TNeoPoint;
Var
   LU: Single;
begin
LU := 1 - aT;
Result.X := Anchor0X * (LU * LU * LU) +
            Control0X * (3 * aT * LU * LU) +
            Control1X * (3 * aT * aT * LU) +
            Anchor1X * (aT * aT * aT);
Result.Y := Anchor0Y * (LU * LU * LU) +
            Control0Y * (3 * aT * LU * LU) +
            Control1Y * (3 * aT * aT * LU) +
            Anchor1Y * (aT * aT * aT);
end;

function TNeoCubic.ZeroLength: Boolean;
begin
Result := (Abs(Anchor0X - Anchor1X) < DistanceEpsilon) And (Abs(Anchor0Y - Anchor1Y) < DistanceEpsilon);
end;

function TNeoCubic.ConvexTo(const aNext: TNeoCubic): Boolean;
Var
   LPrevVertex, LCurrVertex, LNextVertex: TNeoPoint;
begin
LPrevVertex := TNeoPoint.Create(Anchor0X, Anchor0Y);
LCurrVertex := TNeoPoint.Create(Anchor1X, Anchor1Y);
LNextVertex := TNeoPoint.Create(aNext.Anchor1X, aNext.Anchor1Y);
Result := TNeoShapesMath.Convex(LPrevVertex, LCurrVertex, LNextVertex);
end;

function ZeroIsh(const aValue: Single): Boolean;
begin
Result := Abs(aValue) < DistanceEpsilon;
end;

procedure TNeoCubic.CalculateBounds(Var aBounds: TArray<Single>; const aApproximate: Boolean);
Var
   LMinX, LMinY, LMaxX, LMaxY: Single;
   LXa, LXb, LXc, LYa, LYb, LYc: Single;
   LT, LTs1, LTs2: Single;
   LDescX, LDescY: Single;
begin
If Length(aBounds) < 4 Then SetLength(aBounds, 4);

If ZeroLength Then
   Begin
   aBounds[0] := Anchor0X;
   aBounds[1] := Anchor0Y;
   aBounds[2] := Anchor0X;
   aBounds[3] := Anchor0Y;
   Exit;
   End;

LMinX := Min(Anchor0X, Anchor1X);
LMinY := Min(Anchor0Y, Anchor1Y);
LMaxX := Max(Anchor0X, Anchor1X);
LMaxY := Max(Anchor0Y, Anchor1Y);

If aApproximate Then
   Begin
   aBounds[0] := Min(LMinX, Min(Control0X, Control1X));
   aBounds[1] := Min(LMinY, Min(Control0Y, Control1Y));
   aBounds[2] := Max(LMaxX, Max(Control0X, Control1X));
   aBounds[3] := Max(LMaxY, Max(Control0Y, Control1Y));
   Exit;
   End;

// Derivativos X
LXa := -Anchor0X + 3 * Control0X - 3 * Control1X + Anchor1X;
LXb := 2 * Anchor0X - 4 * Control0X + 2 * Control1X;
LXc := -Anchor0X + Control0X;

If ZeroIsh(LXa) Then
   Begin
   // Caso degenrado: derivada é linear (Lb·t + Lc = 0) → t = -Lc/Lb
   If Not ZeroIsh(LXb) Then
      Begin
      LT := -LXc / LXb;
      If (LT >= 0) And (LT <= 1) Then
         Begin
         LMinX := Min(LMinX, PointOnCurve(LT).X);
         LMaxX := Max(LMaxX, PointOnCurve(LT).X);
         End;
      End;
   End
Else
   Begin
   LDescX := LXb * LXb - 4 * LXa * LXc;
   If LDescX >= 0 Then
      Begin
      LTs1 := (-LXb + Sqrt(LDescX)) / (2 * LXa);
      If (LTs1 >= 0) And (LTs1 <= 1) Then
         Begin
         LMinX := Min(LMinX, PointOnCurve(LTs1).X);
         LMaxX := Max(LMaxX, PointOnCurve(LTs1).X);
         End;
      LTs2 := (-LXb - Sqrt(LDescX)) / (2 * LXa);
      If (LTs2 >= 0) And (LTs2 <= 1) Then
         Begin
         LMinX := Min(LMinX, PointOnCurve(LTs2).X);
         LMaxX := Max(LMaxX, PointOnCurve(LTs2).X);
         End;
      End;
   End;

// Derivativos Y
LYa := -Anchor0Y + 3 * Control0Y - 3 * Control1Y + Anchor1Y;
LYb := 2 * Anchor0Y - 4 * Control0Y + 2 * Control1Y;
LYc := -Anchor0Y + Control0Y;

If ZeroIsh(LYa) Then
   Begin
   // Caso degenrado: derivada é linear (Lb·t + Lc = 0) → t = -Lc/Lb
   If Not ZeroIsh(LYb) Then
      Begin
      LT := -LYc / LYb;
      If (LT >= 0) And (LT <= 1) Then
         Begin
         LMinY := Min(LMinY, PointOnCurve(LT).Y);
         LMaxY := Max(LMaxY, PointOnCurve(LT).Y);
         End;
      End;
   End
Else
   Begin
   LDescY := LYb * LYb - 4 * LYa * LYc;
   If LDescY >= 0 Then
      Begin
      LTs1 := (-LYb + Sqrt(LDescY)) / (2 * LYa);
      If (LTs1 >= 0) And (LTs1 <= 1) Then
         Begin
         LMinY := Min(LMinY, PointOnCurve(LTs1).Y);
         LMaxY := Max(LMaxY, PointOnCurve(LTs1).Y);
         End;
      LTs2 := (-LYb - Sqrt(LDescY)) / (2 * LYa);
      If (LTs2 >= 0) And (LTs2 <= 1) Then
         Begin
         LMinY := Min(LMinY, PointOnCurve(LTs2).Y);
         LMaxY := Max(LMaxY, PointOnCurve(LTs2).Y);
         End;
      End;
   End;

aBounds[0] := LMinX;
aBounds[1] := LMinY;
aBounds[2] := LMaxX;
aBounds[3] := LMaxY;
end;

function TNeoCubic.Split(const aT: Single): TPair<TNeoCubic, TNeoCubic>;
Var
   LU: Single;
   LP: TNeoPoint;
   LC1, LC2: TNeoCubic;
begin
LU := 1 - aT;
LP := PointOnCurve(aT);

LC1 := TNeoCubic.Create(
   Anchor0X,
   Anchor0Y,
   Anchor0X * LU + Control0X * aT,
   Anchor0Y * LU + Control0Y * aT,
   Anchor0X * (LU * LU) + Control0X * (2 * LU * aT) + Control1X * (aT * aT),
   Anchor0Y * (LU * LU) + Control0Y * (2 * LU * aT) + Control1Y * (aT * aT),
   LP.X,
   LP.Y
);

LC2 := TNeoCubic.Create(
   LP.X,
   LP.Y,
   Control0X * (LU * LU) + Control1X * (2 * LU * aT) + Anchor1X * (aT * aT),
   Control0Y * (LU * LU) + Control1Y * (2 * LU * aT) + Anchor1Y * (aT * aT),
   Control1X * LU + Anchor1X * aT,
   Control1Y * LU + Anchor1Y * aT,
   Anchor1X,
   Anchor1Y
);

Result := TPair<TNeoCubic, TNeoCubic>.Create(LC1, LC2);
end;

function TNeoCubic.Reverse: TNeoCubic;
begin
Result := TNeoCubic.Create(Anchor1X, Anchor1Y, Control1X, Control1Y, Control0X, Control0Y, Anchor0X, Anchor0Y);
end;

function TNeoCubic.Add(const aOther: TNeoCubic): TNeoCubic;
Var
   I: Integer;
   LNew: TArray<Single>;
begin
SetLength(LNew, 8);
For I := 0 To 7 Do LNew[I] := FPoints[I] + aOther.FPoints[I];
Result := TNeoCubic.Create(LNew);
end;

function TNeoCubic.Multiply(const aX: Single): TNeoCubic;
Var
   I: Integer;
   LNew: TArray<Single>;
begin
SetLength(LNew, 8);
For I := 0 To 7 Do LNew[I] := FPoints[I] * aX;
Result := TNeoCubic.Create(LNew);
end;

function TNeoCubic.Divide(const aX: Single): TNeoCubic;
begin
Result := Multiply(1.0 / aX);
end;

function TNeoCubic.Transformed(const aF: TNeoPointTransformer): TNeoCubic;
Var
   LNew: TArray<Single>;
   L0, L1, L2, L3: TNeoPoint;
begin
L0 := aF(FPoints[0], FPoints[1]);
L1 := aF(FPoints[2], FPoints[3]);
L2 := aF(FPoints[4], FPoints[5]);
L3 := aF(FPoints[6], FPoints[7]);

SetLength(LNew, 8);
LNew[0] := L0.X; LNew[1] := L0.Y;
LNew[2] := L1.X; LNew[3] := L1.Y;
LNew[4] := L2.X; LNew[5] := L2.Y;
LNew[6] := L3.X; LNew[7] := L3.Y;
Result := TNeoCubic.Create(LNew);
end;

class function TNeoCubic.StraightLine(const aX0, aY0, aX1, aY1: Single): TNeoCubic;
begin
Result := TNeoCubic.Create(
   aX0,
   aY0,
   TNeoShapesMath.Interpolate(aX0, aX1, 1 / 3),
   TNeoShapesMath.Interpolate(aY0, aY1, 1 / 3),
   TNeoShapesMath.Interpolate(aX0, aX1, 2 / 3),
   TNeoShapesMath.Interpolate(aY0, aY1, 2 / 3),
   aX1,
   aY1
);
end;

class function TNeoCubic.CircularArc(const aCenterX, aCenterY, aX0, aY0, aX1, aY1: Single): TNeoCubic;
Var
   LP0d, LP1d, LRotatedP0, LRotatedP1: TNeoPoint;
   LClockwise: Boolean;
   LCosa, LK: Single;
begin
LP0d := TNeoShapesMath.DirectionVector(aX0 - aCenterX, aY0 - aCenterY);
LP1d := TNeoShapesMath.DirectionVector(aX1 - aCenterX, aY1 - aCenterY);
LRotatedP0 := LP0d.Rotate90;
LRotatedP1 := LP1d.Rotate90;

LClockwise := LRotatedP0.DotProduct(aX1 - aCenterX, aY1 - aCenterY) >= 0;
LCosa := LP0d.DotProduct(LP1d);

If LCosa > 0.999 Then
   Begin
   Result := StraightLine(aX0, aY0, aX1, aY1);
   Exit;
   End;

LK := TNeoPoint.Create(aX0 - aCenterX, aY0 - aCenterY).GetDistance * 4 / 3 *
      (Sqrt(2 * (1 - LCosa)) - Sqrt(1 - LCosa * LCosa)) / (1 - LCosa);
If Not LClockwise Then LK := -LK;

Result := TNeoCubic.Create(
   aX0,
   aY0,
   aX0 + LRotatedP0.X * LK,
   aY0 + LRotatedP0.Y * LK,
   aX1 - LRotatedP1.X * LK,
   aY1 - LRotatedP1.Y * LK,
   aX1,
   aY1
);
end;

class function TNeoCubic.Empty(const aX0, aY0: Single): TNeoCubic;
begin
Result := TNeoCubic.Create(aX0, aY0, aX0, aY0, aX0, aY0, aX0, aY0);
end;

{ TNeoMutableCubic }

procedure TNeoMutableCubic.TransformOnePoint(const aF: TNeoPointTransformer; const aIx: Integer);
Var
   LRes: TNeoPoint;
begin
LRes := aF(FPoints[aIx], FPoints[aIx + 1]);
FPoints[aIx] := LRes.X;
FPoints[aIx + 1] := LRes.Y;
end;

procedure TNeoMutableCubic.Transform(const aF: TNeoPointTransformer);
begin
TransformOnePoint(aF, 0);
TransformOnePoint(aF, 2);
TransformOnePoint(aF, 4);
TransformOnePoint(aF, 6);
end;

procedure TNeoMutableCubic.Interpolate(const aC1, aC2: TNeoCubic; const aProgress: Single);
Var
   I: Integer;
begin
For I := 0 To 7 Do
   Begin
   FPoints[I] := TNeoShapesMath.Interpolate(aC1.FPoints[I], aC2.FPoints[I], aProgress);
   End;
end;

{ TNeoShapesMath }

class function TNeoShapesMath.PositiveModulo(const aNum, aMod: Single): Single;
begin
Result := ((aNum - Trunc(aNum / aMod) * aMod) + aMod);
Result := Result - Trunc(Result / aMod) * aMod;
end;

class function TNeoShapesMath.CollinearIsh(const aX, aY, aBX, aBY, aCX, aCY: Single; const aTolerance: Single): Boolean;
Var
   LAb, LAc: TNeoPoint;
   LDotProduct, LRelativeTolerance: Single;
begin
LAb := TNeoPoint.Create(aBX - aX, aBY - aY).Rotate90;
LAc := TNeoPoint.Create(aCX - aX, aCY - aY);
LDotProduct := Abs(LAb.DotProduct(LAc));
LRelativeTolerance := aTolerance * LAb.GetDistance * LAc.GetDistance;

Result := (LDotProduct < aTolerance) Or (LDotProduct < LRelativeTolerance);
end;

class function TNeoShapesMath.Convex(const aPrevious, aCurrent, aNext: TNeoPoint): Boolean;
begin
Result := (aCurrent - aPrevious).Clockwise(aNext - aCurrent);
end;

class function TNeoShapesMath.FindMinimum(const aV0, aV1: Single; const aTolerance: Single; const aF: TNeoFindMinimumFunction): Single;
Var
   LA, LB, LC1, LC2: Single;
begin
LA := aV0;
LB := aV1;
While (LB - LA) > aTolerance Do
   Begin
   LC1 := (2 * LA + LB) / 3;
   LC2 := (2 * LB + LA) / 3;
   If aF(LC1) < aF(LC2) Then LB := LC2
   Else LA := LC1;
   End;
Result := (LA + LB) / 2;
end;

class function TNeoShapesMath.DirectionVector(const aAngleRadians: Single): TNeoPoint;
begin
Result := TNeoPoint.Create(Cos(aAngleRadians), Sin(aAngleRadians));
end;

class function TNeoShapesMath.DirectionVector(const aX, aY: Single): TNeoPoint;
Var
   LD: Single;
begin
LD := Sqrt(aX * aX + aY * aY);
If LD > 0 Then Result := TNeoPoint.Create(aX / LD, aY / LD)
Else Result := TNeoPoint.Create(0, 0);
end;

class function TNeoShapesMath.Interpolate(const aStart, aStop, aFraction: Single): Single;
begin
Result := (1 - aFraction) * aStart + aFraction * aStop;
end;

class function TNeoShapesMath.Interpolate(const aStart, aStop: TNeoPoint; const aFraction: Single): TNeoPoint;
begin
Result.X := Interpolate(aStart.X, aStop.X, aFraction);
Result.Y := Interpolate(aStart.Y, aStop.Y, aFraction);
end;

class function TNeoShapesMath.LineIntersection(const aP0, aD0, aP1, aD1: TNeoPoint; Var aIntersect: TNeoPoint): Boolean;
Var
   LRotatedD1: TNeoPoint;
   LDen, LNum, LK: Single;
begin
Result := False;
LRotatedD1 := aD1.Rotate90;
LDen := aD0.DotProduct(LRotatedD1);
If Abs(LDen) < DistanceEpsilon Then Exit;

LNum := (aP1 - aP0).DotProduct(LRotatedD1);
If Abs(LDen) < (DistanceEpsilon * Abs(LNum)) Then Exit;

LK := LNum / LDen;
aIntersect := aP0 + aD0 * LK;
Result := True;
end;

end.
