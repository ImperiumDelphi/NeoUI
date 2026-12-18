unit NeoUI.Shapes.Polygon;

interface

uses
   System.Types, System.SysUtils, System.Math, System.Generics.Collections,
   System.Skia,
   NeoUI.Shapes.Math;

type
   TNeoCornerRounding = record
      Radius    : Single;
      Smoothing : Single;
      Constructor Create(const aRadius : Single; const aSmoothing : Single = 0);
      Class Function Unrounded : TNeoCornerRounding; Static;
   end;

   TNeoPointNRound = Record
      Point    : TNeoPoint;
      Rounding : TNeoCornerRounding;
      Constructor Create(const aPoint : TNeoPoint); Overload;
      Constructor Create(const aPoint : TNeoPoint; const aRounding : TNeoCornerRounding); Overload;
      Constructor Create(const aX, aY : Single); Overload;
      Constructor Create(const aX, aY : Single; const aRounding : TNeoCornerRounding); Overload;
   End;

   TNeoFeature = class
   strict private
      FCubics: TObjectList<TNeoCubic>;
   public
      Constructor Create(const aCubics: TEnumerable<TNeoCubic>); Virtual;
      Destructor Destroy; Override;

      Property Cubics: TObjectList<TNeoCubic> Read FCubics;

      Function Transformed(const aF: TNeoPointTransformer): TNeoFeature; Virtual; Abstract;
      Function Reversed: TNeoFeature; Virtual; Abstract;
      Function IsIgnorableFeature: Boolean; Virtual; Abstract;
      Function IsEdge: Boolean; Virtual; Abstract;
      Function IsConvexCorner: Boolean; Virtual; Abstract;
      Function IsConcaveCorner: Boolean; Virtual; Abstract;

      Class Function BuildIgnorableFeature(const aCubics: TEnumerable<TNeoCubic>): TNeoFeature;
      Class Function BuildEdge(const aCubic: TNeoCubic): TNeoFeature;
      Class Function BuildConvexCorner(const aCubics: TEnumerable<TNeoCubic>): TNeoFeature;
      Class Function BuildConcaveCorner(const aCubics: TEnumerable<TNeoCubic>): TNeoFeature;
   end;

   TNeoEdgeFeature = class(TNeoFeature)
   public
      Function Transformed(const aF: TNeoPointTransformer): TNeoFeature; Override;
      Function Reversed: TNeoFeature; Override;
      Function IsIgnorableFeature: Boolean; Override;
      Function IsEdge: Boolean; Override;
      Function IsConvexCorner: Boolean; Override;
      Function IsConcaveCorner: Boolean; Override;
   end;

   TNeoCornerFeature = class(TNeoFeature)
   private
      FConvex: Boolean;
   public
      Constructor Create(const aCubics: TEnumerable<TNeoCubic>; const aConvex: Boolean = True); Reintroduce;
      Destructor Destroy; Override;
      Function Transformed(const aF: TNeoPointTransformer): TNeoFeature; Override;
      Function Reversed: TNeoFeature; Override;
      Function IsIgnorableFeature: Boolean; Override;
      Function IsEdge: Boolean; Override;
      Function IsConvexCorner: Boolean; Override;
      Function IsConcaveCorner: Boolean; Override;
   end;

   TNeoRoundedPolygon = class
   strict private
      FFeatures: TObjectList<TNeoFeature>;
      FCubics: TObjectList<TNeoCubic>;
      FCenter: TNeoPoint;
      Function GetCenterX: Single;
      Function GetCenterY: Single;
   public
      Constructor Create(const aFeatures: TEnumerable<TNeoFeature>; const aCenter: TNeoPoint); Overload;
      Constructor Create(const aNumVertices: Integer; const aRounding: TNeoCornerRounding; const aRadius: Single = 1; const aCenterX: Single = 0; const aCenterY: Single = 0); Overload;
      Constructor Create(const aNumVertices: Integer; const aRadius: Single = 1; const aCenterX: Single = 0; const aCenterY: Single = 0); Overload;
      Constructor Create(const aVertices: TArray<Single>; const aRounding: TArray<TNeoCornerRounding>; const aCenterX: Single = -MaxSingle; const aCenterY: Single = -MaxSingle); Overload;
      Constructor Create(const aVertices: TArray<Single>; const aRounding: TNeoCornerRounding; const aCenterX: Single = -MaxSingle; const aCenterY: Single = -MaxSingle); Overload;
      Constructor Create(const aVertices: TArray<Single>; const aCenterX: Single = -MaxSingle; const aCenterY: Single = -MaxSingle); Overload;
      
      Destructor Destroy; Override;

      Property Features: TObjectList<TNeoFeature> Read FFeatures;
      Property Cubics  : TObjectList<TNeoCubic> Read FCubics;
      Property Center  : TNeoPoint Read FCenter;
      Property CenterX : Single Read GetCenterX;
      Property CenterY : Single Read GetCenterY;

      Function Transformed(const aF: TNeoPointTransformer): TNeoRoundedPolygon;
      Function Normalized: TNeoRoundedPolygon;
      Function Clone: TNeoRoundedPolygon;
      Procedure CalculateMaxBounds(Var aBounds: TArray<Single>);
      Procedure CalculateBounds(Var aBounds: TArray<Single>; const aApproximate: Boolean = True);
      Function  GetSkPath: ISkPath;
   end;

   TNeoShapes = class
   public
      Class Function Circle(const aNumVertices : Integer = 8; const aRadius : Single = 1; const aCenterX : Single = 0; const aCenterY : Single = 0) : TNeoRoundedPolygon;
      Class Function Rectangle(const aRounding : TNeoCornerRounding; const aWidth : Single = 2; const aHeight : Single = 2; const aCenterX : Single = 0; const aCenterY : Single = 0) : TNeoRoundedPolygon; Overload;
      Class Function Rectangle(const aRoundings : TArray<TNeoCornerRounding>; const aWidth : Single = 2; const aHeight : Single = 2; const aCenterX : Single = 0; const aCenterY : Single = 0) : TNeoRoundedPolygon; Overload;
      Class Function Rectangle(const aWidth : Single = 2; const aHeight : Single = 2; const aCenterX : Single = 0; const aCenterY : Single = 0) : TNeoRoundedPolygon; Overload;
      Class Function Star(const aRounding : TNeoCornerRounding; const aNumVerticesPerRadius : Integer; const aRadius : Single = 1; const aInnerRadius : Single = 0.5; const aCenterX : Single = 0; const aCenterY : Single = 0) : TNeoRoundedPolygon; Overload;
      Class Function Star(const aNumVerticesPerRadius : Integer; const aRadius : Single = 1; const aInnerRadius : Single = 0.5; const aCenterX : Single = 0; const aCenterY : Single = 0) : TNeoRoundedPolygon; Overload;
      Class Function Pill(const aWidth : Single = 2; const aHeight : Single = 1; const aSmoothing : Single = 0; const aCenterX : Single = 0; const aCenterY : Single = 0) : TNeoRoundedPolygon;
      Class Function Polygon(const aVertices : TArray<Single>; const aRounding : TNeoCornerRounding; const aCenterX : Single = -MaxSingle; const aCenterY : Single = -MaxSingle) : TNeoRoundedPolygon; Overload;
      Class Function Polygon(const aVertices : TArray<Single>; const aRounding : TArray<TNeoCornerRounding>; const aCenterX : Single = -MaxSingle; const aCenterY : Single = -MaxSingle) : TNeoRoundedPolygon; Overload;
      Class Function Custom(const aPointsNRound : TArray<TNeoPointNRound>; const aReps : Integer; const aCenterX : Single = 0.5; const aCenterY : Single = 0.5; const aMirroring : Boolean = False) : TNeoRoundedPolygon;
   end;

   TNeoProgressableFeature = record
      Progress: Single;
      Feature: TNeoFeature;
      Constructor Create(const aProgress: Single; const aFeature: TNeoFeature);
   end;

   TNeoMeasurer = class abstract
   public
      Function MeasureCubic(const aC: TNeoCubic): Single; Virtual; Abstract;
      Function FindCubicCutPoint(const aC: TNeoCubic; const aM: Single): Single; Virtual; Abstract;
   end;

   TNeoMeasuredCubic = class
   private
      FCubic: TNeoCubic;
      FStartOutlineProgress: Single;
      FEndOutlineProgress: Single;
      FMeasuredSize: Single;
      FMeasurer: TNeoMeasurer;
   public
      Constructor Create(const aCubic: TNeoCubic; const aStartOutlineProgress, aEndOutlineProgress: Single; const aMeasurer: TNeoMeasurer);
      Destructor Destroy; Override;

      Property Cubic: TNeoCubic Read FCubic;
      Property StartOutlineProgress: Single Read FStartOutlineProgress;
      Property EndOutlineProgress: Single Read FEndOutlineProgress;
      Property MeasuredSize: Single Read FMeasuredSize;

      Procedure UpdateProgressRange(const aStartOutlineProgress, aEndOutlineProgress: Single);
      Function CutAtProgress(const aCutOutlineProgress: Single): TPair<TNeoMeasuredCubic, TNeoMeasuredCubic>;
   end;

   TNeoMeasuredPolygon = class
   private
      FMeasurer: TNeoMeasurer;
      FFeatures: TList<TNeoProgressableFeature>;
      FCubics: TObjectList<TNeoMeasuredCubic>;
      Function GetCount: Integer;
      Function GetItem(const aIndex: Integer): TNeoMeasuredCubic;
   public
      Constructor Create(const aMeasurer: TNeoMeasurer; const aFeatures: TEnumerable<TNeoProgressableFeature>; const aCubics: TEnumerable<TNeoCubic>; const aOutlineProgress: TArray<Single>);
      Destructor Destroy; Override;

      Property Count: Integer Read GetCount;
      Property Items[const aIndex: Integer]: TNeoMeasuredCubic Read GetItem; Default;
      Property Features: TList<TNeoProgressableFeature> Read FFeatures;

      Function CutAndShift(const aCuttingPoint: Single): TNeoMeasuredPolygon;
      Class Function MeasurePolygon(const aMeasurer: TNeoMeasurer; const aPolygon: TNeoRoundedPolygon): TNeoMeasuredPolygon;
   end;

   TNeoLengthMeasurer = class(TNeoMeasurer)
   private
      FSegments: Integer;
      Function ClosestProgressTo(const aCubic: TNeoCubic; const aThreshold: Single): TPointF; // X=Progress, Y=Total
   public
      Constructor Create;
      Function MeasureCubic(const aC: TNeoCubic): Single; Override;
      Function FindCubicCutPoint(const aC: TNeoCubic; const aM: Single): Single; Override;
   end;

implementation

type
   TNeoRoundedCorner = class
   private
      FP0, FP1, FP2: TNeoPoint;
      FRounding: TNeoCornerRounding;
      FD1, FD2: TNeoPoint;
      FCornerRadius, FSmoothing: Single;
      FCosAngle, FSinAngle: Single;
      FExpectedRoundCut: Single;
      FCenter: TNeoPoint;
      Function GetExpectedCut: Single;
      Function CalculateActualSmoothingValue(const aAllowedCut: Single): Single;
      Function ComputeFlankingCurve(const aActualRoundCut, aActualSmoothingValues: Single; const aCorner, aSideStart, aCircleSegmentIntersection, aOtherCircleSegmentIntersection, aCircleCenter: TNeoPoint; const aActualR: Single): TNeoCubic;
   public
      Constructor Create(const aP0, aP1, aP2: TNeoPoint; const aRounding: TNeoCornerRounding);
      Property  ExpectedRoundCut: Single Read FExpectedRoundCut;
      Property  ExpectedCut: Single Read GetExpectedCut;
      Function  GetCubics(const aAllowedCut0, aAllowedCut1: Single): TObjectList<TNeoCubic>;
   end;

{ TNeoRoundedCorner }

constructor TNeoRoundedCorner.Create(const aP0, aP1, aP2: TNeoPoint; const aRounding: TNeoCornerRounding);
Var
   LV01, LV21: TNeoPoint;
   LD01, LD21: Single;
begin
FP0 := aP0;
FP1 := aP1;
FP2 := aP2;
FRounding := aRounding;
FCosAngle := 0; FSinAngle := 0;
FExpectedRoundCut := 0;
FCornerRadius := 0; FSmoothing := 0;
FD1 := TPointF.Create(0,0);
FD2 := TPointF.Create(0,0);
FCenter := TPointF.Create(0,0);

LV01 := FP0 - FP1;
LV21 := FP2 - FP1;
LD01 := LV01.GetDistance;
LD21 := LV21.GetDistance;

If (LD01 > 0) And (LD21 > 0) Then
   Begin
   FD1 := LV01 / LD01;
   FD2 := LV21 / LD21;
   FCornerRadius := FRounding.Radius;
   FSmoothing    := FRounding.Smoothing;

   FCosAngle     := FD1.DotProduct(FD2);
   FSinAngle     := Sqrt(1 - Sqr(FCosAngle));

   If FSinAngle > 1e-3 Then
      FExpectedRoundCut := FCornerRadius * (FCosAngle + 1) / FSinAngle
   Else
      FExpectedRoundCut := 0;
   End;
end;

function TNeoRoundedCorner.GetExpectedCut: Single;
begin
Result := (1 + FSmoothing) * FExpectedRoundCut;
end;

function TNeoRoundedCorner.CalculateActualSmoothingValue(const aAllowedCut: Single): Single;
begin
If aAllowedCut > ExpectedCut Then Result := FSmoothing
Else If aAllowedCut > FExpectedRoundCut Then Result := FSmoothing * (aAllowedCut - FExpectedRoundCut) / (ExpectedCut - FExpectedRoundCut)
Else Result := 0;
end;

function TNeoRoundedCorner.ComputeFlankingCurve(const aActualRoundCut, aActualSmoothingValues: Single; const aCorner, aSideStart, aCircleSegmentIntersection, aOtherCircleSegmentIntersection, aCircleCenter: TNeoPoint; const aActualR: Single): TNeoCubic;
Var
   LSideDirection, LCurveStart, LP, LCurveEnd, LCircleTangent, LAnchorEnd, LAnchorStart: TNeoPoint;
begin
LSideDirection := (aSideStart - aCorner).GetDirection;
LCurveStart := aCorner + LSideDirection * aActualRoundCut * (1 + aActualSmoothingValues);

LP := TNeoShapesMath.Interpolate(aCircleSegmentIntersection, (aCircleSegmentIntersection + aOtherCircleSegmentIntersection) / 2, aActualSmoothingValues);

LCurveEnd := aCircleCenter + TNeoShapesMath.DirectionVector(LP.X - aCircleCenter.X, LP.Y - aCircleCenter.Y) * aActualR;
LCircleTangent := (LCurveEnd - aCircleCenter).Rotate90;

If Not TNeoShapesMath.LineIntersection(aSideStart, LSideDirection, LCurveEnd, LCircleTangent, LAnchorEnd) Then
   LAnchorEnd := aCircleSegmentIntersection;

LAnchorStart := (LCurveStart + LAnchorEnd * 2) / 3;

Result := TNeoCubic.Create(LCurveStart, LAnchorStart, LAnchorEnd, LCurveEnd);
end;

function TNeoRoundedCorner.GetCubics(const aAllowedCut0, aAllowedCut1: Single): TObjectList<TNeoCubic>;
Var
   LAllowedCut, LActualRoundCut, LActualSmoothing0, LActualSmoothing1, LActualR, LCenterDistance: Single;
   LCircleIntersection0, LCircleIntersection2: TNeoPoint;
   LFlanking0, LFlanking2, LRevFlanking2: TNeoCubic;
begin
Result := TObjectList<TNeoCubic>.Create(True); // Dona dos cubics criados aqui dentro

LAllowedCut := Min(aAllowedCut0, aAllowedCut1);

If (FExpectedRoundCut < DistanceEpsilon) Or (LAllowedCut < DistanceEpsilon) Or (FCornerRadius < DistanceEpsilon) Then
   Begin
   FCenter := FP1;
   Result.Add(TNeoCubic.StraightLine(FP1.X, FP1.Y, FP1.X, FP1.Y));
   Exit;
   End;

LActualRoundCut := Min(LAllowedCut, FExpectedRoundCut);
LActualSmoothing0 := CalculateActualSmoothingValue(aAllowedCut0);
LActualSmoothing1 := CalculateActualSmoothingValue(aAllowedCut1);

LActualR := FCornerRadius * LActualRoundCut / FExpectedRoundCut;
LCenterDistance := Sqrt(Sqr(LActualR) + Sqr(LActualRoundCut));

FCenter := FP1 + ((FD1 + FD2) / 2).GetDirection * LCenterDistance;
LCircleIntersection0 := FP1 + FD1 * LActualRoundCut;
LCircleIntersection2 := FP1 + FD2 * LActualRoundCut;

LFlanking0    := ComputeFlankingCurve(LActualRoundCut, LActualSmoothing0, FP1, FP0, LCircleIntersection0, LCircleIntersection2, FCenter, LActualR);
LFlanking2    := ComputeFlankingCurve(LActualRoundCut, LActualSmoothing1, FP1, FP2, LCircleIntersection2, LCircleIntersection0, FCenter, LActualR);
LRevFlanking2 := LFlanking2.Reverse;
LFlanking2.Free; // LFlanking2 foi revertido: o Reversed é o que usamos; libera o original

Result.Add(LFlanking0);
Result.Add(TNeoCubic.CircularArc(FCenter.X, FCenter.Y, LFlanking0.Anchor1X, LFlanking0.Anchor1Y, LRevFlanking2.Anchor0X, LRevFlanking2.Anchor0Y));
Result.Add(LRevFlanking2);
// Não liberar LFlanking0 nem LRevFlanking2: foram adicionados à lista dona (Create=True)
end;

{ TNeoCornerRounding }

Constructor TNeoCornerRounding.Create(const aRadius : Single; const aSmoothing : Single);
Begin
Radius    := aRadius;
Smoothing := aSmoothing;
End;

Class Function TNeoCornerRounding.Unrounded : TNeoCornerRounding;
Begin
Result := TNeoCornerRounding.Create(0, 0);
End;

{ TNeoPointNRound }

Constructor TNeoPointNRound.Create(const aPoint : TNeoPoint);
Begin
Point    := aPoint;
Rounding := TNeoCornerRounding.Unrounded;
End;

Constructor TNeoPointNRound.Create(const aPoint : TNeoPoint; const aRounding : TNeoCornerRounding);
Begin
Point    := aPoint;
Rounding := aRounding;
End;

Constructor TNeoPointNRound.Create(const aX, aY : Single);
Begin
Point    := TNeoPoint.Create(aX, aY);
Rounding := TNeoCornerRounding.Unrounded;
End;

Constructor TNeoPointNRound.Create(const aX, aY : Single; const aRounding : TNeoCornerRounding);
Begin
Point    := TNeoPoint.Create(aX, aY);
Rounding := aRounding;
End;

{ TNeoFeature }

constructor TNeoFeature.Create(const aCubics: TEnumerable<TNeoCubic>);
Var
   LCubic: TNeoCubic;
begin
FCubics := TObjectList<TNeoCubic>.Create(True);
For LCubic In aCubics Do
   Begin
   FCubics.Add(TNeoCubic.Create(LCubic.Points)); // Owner of copies
   End;
end;

destructor TNeoFeature.Destroy;
begin
FCubics.Free;
inherited;
end;

class function TNeoFeature.BuildIgnorableFeature(const aCubics: TEnumerable<TNeoCubic>): TNeoFeature;
begin
Result := TNeoEdgeFeature.Create(aCubics);
end;

class function TNeoFeature.BuildEdge(const aCubic: TNeoCubic): TNeoFeature;
Var
   LArr: TObjectList<TNeoCubic>;
begin
LArr := TObjectList<TNeoCubic>.Create(True);
Try
   LArr.Add(aCubic);
   Result := TNeoEdgeFeature.Create(LArr);
Finally
   LArr.Free;
   End;
end;

class function TNeoFeature.BuildConvexCorner(const aCubics: TEnumerable<TNeoCubic>): TNeoFeature;
begin
Result := TNeoCornerFeature.Create(aCubics, True);
end;

class function TNeoFeature.BuildConcaveCorner(const aCubics: TEnumerable<TNeoCubic>): TNeoFeature;
begin
Result := TNeoCornerFeature.Create(aCubics, False);
end;

{ TNeoEdgeFeature }

function TNeoEdgeFeature.Transformed(const aF: TNeoPointTransformer): TNeoFeature;
Var
   LArr: TObjectList<TNeoCubic>;
   I: Integer;
begin
LArr := TObjectList<TNeoCubic>.Create(True);
Try
   For I := 0 To Cubics.Count - 1 Do
      LArr.Add(Cubics[I].Transformed(aF));
   Result := TNeoEdgeFeature.Create(LArr);
Finally
//   For I := 0 To LArr.Count - 1 Do LArr[I].Free; // Cleanup created copies during transform
   LArr.Free;
   End;
end;

function TNeoEdgeFeature.Reversed: TNeoFeature;
Var
   LArr: TObjectList<TNeoCubic>;
   I: Integer;
begin
LArr := TObjectList<TNeoCubic>.Create(True);
Try
   For I := Cubics.Count - 1 DownTo 0 Do
      LArr.Add(Cubics[I].Reverse);
   Result := TNeoEdgeFeature.Create(LArr);
Finally
//   For I := 0 To LArr.Count - 1 Do LArr[I].Free;
   LArr.Free;
   End;
end;

function TNeoEdgeFeature.IsIgnorableFeature: Boolean; begin Result := True; end;
function TNeoEdgeFeature.IsEdge: Boolean; begin Result := True; end;
function TNeoEdgeFeature.IsConvexCorner: Boolean; begin Result := False; end;
function TNeoEdgeFeature.IsConcaveCorner: Boolean; begin Result := False; end;

{ TNeoCornerFeature }

constructor TNeoCornerFeature.Create(const aCubics: TEnumerable<TNeoCubic>; const aConvex: Boolean);
begin
inherited Create(aCubics);
FConvex := aConvex;
end;

function TNeoCornerFeature.Transformed(const aF: TNeoPointTransformer): TNeoFeature;
Var
   LArr: TObjectList<TNeoCubic>;
   I: Integer;
begin
LArr := TObjectList<TNeoCubic>.Create(True);
Try
   For I := 0 To Cubics.Count - 1 Do LArr.Add(Cubics[I].Transformed(aF));
   Result := TNeoCornerFeature.Create(LArr, FConvex);
Finally
//   For I := 0 To LArr.Count - 1 Do LArr[I].Free;
   LArr.Free;
   End;
end;

function TNeoCornerFeature.Reversed: TNeoFeature;
Var
   LArr: TObjectList<TNeoCubic>;
   I: Integer;
begin
LArr := TObjectList<TNeoCubic>.Create(True);
Try
   For I := Cubics.Count - 1 DownTo 0 Do LArr.Add(Cubics[I].Reverse);
   Result := TNeoCornerFeature.Create(LArr, Not FConvex);
Finally
//   For I := 0 To LArr.Count - 1 Do LArr[I].Free;
   LArr.Free;
   End;
end;

function TNeoCornerFeature.IsIgnorableFeature: Boolean; begin Result := False; end;
function TNeoCornerFeature.IsEdge: Boolean; begin Result := False; end;
function TNeoCornerFeature.IsConvexCorner: Boolean; begin Result := FConvex; end;

destructor TNeoCornerFeature.Destroy;
begin
inherited;
end;

function TNeoCornerFeature.IsConcaveCorner: Boolean; begin Result := Not FConvex; end;

{ TNeoRoundedPolygon }

function TNeoRoundedPolygon.GetCenterX: Single;
begin
Result := FCenter.X;
end;

function TNeoRoundedPolygon.GetCenterY: Single;
begin
Result := FCenter.Y;
end;

constructor TNeoRoundedPolygon.Create(const aFeatures: TEnumerable<TNeoFeature>; const aCenter: TNeoPoint);
Var
   LFeature: TNeoFeature;
   LCubic: TNeoCubic;
begin
FFeatures := TObjectList<TNeoFeature>.Create(True);
For LFeature In aFeatures Do
   Begin
   If LFeature Is TNeoEdgeFeature Then FFeatures.Add(TNeoEdgeFeature.Create(LFeature.Cubics))
   Else IF LFeature Is TNeoCornerFeature Then FFeatures.Add(TNeoCornerFeature.Create(LFeature.Cubics, LFeature.IsConvexCorner));
   End;

FCubics := TObjectList<TNeoCubic>.Create(True);
FCenter := aCenter;

For LFeature In FFeatures Do
   For LCubic In LFeature.Cubics Do
      FCubics.Add(TNeoCubic.Create(LCubic.Points));
end;



constructor TNeoRoundedPolygon.Create(const aVertices: TArray<Single>; const aCenterX, aCenterY: Single);
begin
Create(aVertices, TNeoCornerRounding.Unrounded, aCenterX, aCenterY);
end;

constructor TNeoRoundedPolygon.Create(const aNumVertices: Integer; const aRounding: TNeoCornerRounding; const aRadius: Single; const aCenterX, aCenterY: Single);
Var
   LArr: TArray<Single>;
   I, LIndex: Integer;
   LVertex: TNeoPoint;
begin
SetLength(LArr, aNumVertices * 2);
LIndex := 0;
For I := 0 To aNumVertices - 1 Do
   Begin
   LVertex := TNeoShapesMath.DirectionVector(FloatPi / aNumVertices * 2 * I) * aRadius;
   LArr[LIndex] := LVertex.X + aCenterX;
   Inc(LIndex);
   LArr[LIndex] := LVertex.Y + aCenterY;
   Inc(LIndex);
   End;
Create(LArr, aRounding, aCenterX, aCenterY);
end;

constructor TNeoRoundedPolygon.Create(const aNumVertices: Integer; const aRadius: Single; const aCenterX, aCenterY: Single);
begin
Create(aNumVertices, TNeoCornerRounding.Unrounded, aRadius, aCenterX, aCenterY);
end;

constructor TNeoRoundedPolygon.Create(const aVertices: TArray<Single>; const aRounding: TNeoCornerRounding; const aCenterX, aCenterY: Single);
Var
   I : Integer;
   LRoundings: TArray<TNeoCornerRounding>;
begin
SetLength(LRoundings, Length(aVertices) Div 2);
For I := 0 To High(LRoundings) Do LRoundings[I] := aRounding;
Create(aVertices, LRoundings, aCenterX, aCenterY);
end;

constructor TNeoRoundedPolygon.Create(const aVertices: TArray<Single>; const aRounding: TArray<TNeoCornerRounding>; const aCenterX, aCenterY: Single);
Var
   LCenterX, LCenterY: Single;
   LX, LY: Single;
   LNumVertices: Integer;
   I, LPrevIndex, LNextIndex: Integer;
   LFeats : TObjectList<TNeoFeature>;
   LCorners: TObjectList<TNeoRoundedCorner>;
   LCutAdjustsRatio, LCutAdjustsDist: TArray<Single>;
   LCubicsList: TObjectList<TObjectList<TNeoCubic>>;
   LAllowedCuts: TArray<Single>;
   LRoundCutRatio, LCutRatio: Single;
   LExpectedRoundCut, LExpectedCut, LSideSize, LVtxX, LVtxY, LNextVtxX, LNextVtxY: Single;
   LCurrVertex, LPrevVertex, LNextVertex: TNeoPoint;
   LConvex: Boolean;
begin
LCenterX := aCenterX;
LCenterY := aCenterY;

LNumVertices := Length(aVertices) Div 2;

If (LCenterX = -MaxSingle) Or (LCenterY = -MaxSingle) Then
   Begin
   LX := 0; LY := 0;
   For I := 0 To LNumVertices - 1 Do
      Begin
      LX := LX + aVertices[I * 2];
      LY := LY + aVertices[I * 2 + 1];
      End;
   LCenterX := LX / LNumVertices;
   LCenterY := LY / LNumVertices;
   End;

FCenter := TNeoPoint.Create(LCenterX, LCenterY);

LCorners := TObjectList<TNeoRoundedCorner>.Create(True);
For I := 0 To LNumVertices - 1 Do
   Begin
   LPrevIndex := ((I + LNumVertices - 1) Mod LNumVertices) * 2;
   LNextIndex := ((I + 1) Mod LNumVertices) * 2;
   LCorners.Add(TNeoRoundedCorner.Create(
      TNeoPoint.Create(aVertices[LPrevIndex], aVertices[LPrevIndex + 1]),
      TNeoPoint.Create(aVertices[I * 2], aVertices[I * 2 + 1]),
      TNeoPoint.Create(aVertices[LNextIndex], aVertices[LNextIndex + 1]),
      aRounding[I]
   ));
   End;

SetLength(LCutAdjustsRatio, LNumVertices);
SetLength(LCutAdjustsDist, LNumVertices);
For I := 0 To LNumVertices - 1 Do
   Begin
   LExpectedRoundCut := LCorners[I].ExpectedRoundCut + LCorners[(I + 1) Mod LNumVertices].ExpectedRoundCut;
   LExpectedCut := LCorners[I].ExpectedCut + LCorners[(I + 1) Mod LNumVertices].ExpectedCut;
   LVtxX := aVertices[I * 2];
   LVtxY := aVertices[I * 2 + 1];
   LNextVtxX := aVertices[((I + 1) Mod LNumVertices) * 2];
   LNextVtxY := aVertices[((I + 1) Mod LNumVertices) * 2 + 1];
   LSideSize := TPointF.Create(LVtxX - LNextVtxX, LVtxY - LNextVtxY).GetDistance;

   If LExpectedRoundCut > LSideSize Then
      Begin
      LCutAdjustsRatio[I] := LSideSize / LExpectedRoundCut;
      LCutAdjustsDist[I]  := 0.0;
      End
   Else If LExpectedCut > LSideSize Then
      Begin
      LCutAdjustsRatio[I] := 1.0;
      LCutAdjustsDist[I]  := (LSideSize - LExpectedRoundCut) / (LExpectedCut - LExpectedRoundCut);
      End
   Else
      Begin
      LCutAdjustsRatio[I] := 1.0;
      LCutAdjustsDist[I]  := 1.0;
      End;
   End;

LCubicsList := TObjectList<TObjectList<TNeoCubic>>.Create(True);
SetLength(LAllowedCuts, 2);
For I := 0 To LNumVertices - 1 Do
   Begin
   For Var LDelta := 0 To 1 Do
      Begin
      LRoundCutRatio := LCutAdjustsRatio[(I + LNumVertices - 1 + LDelta) Mod LNumVertices];
      LCutRatio      := LCutAdjustsDist[(I + LNumVertices - 1 + LDelta) Mod LNumVertices];
      LAllowedCuts[LDelta] := LCorners[I].ExpectedRoundCut * LRoundCutRatio + (LCorners[I].ExpectedCut - LCorners[I].ExpectedRoundCut) * LCutRatio;
      End;
   LCubicsList.Add(LCorners[I].GetCubics(LAllowedCuts[0], LAllowedCuts[1]));
   End;

LFeats := TObjectList<TNeoFeature>.Create(True);
For I := 0 To LNumVertices - 1 Do
   Begin
   LPrevIndex := (I + LNumVertices - 1) Mod LNumVertices;
   LNextIndex := (I + 1) Mod LNumVertices;
   LCurrVertex := TNeoPoint.Create(aVertices[I * 2], aVertices[I * 2 + 1]);
   LPrevVertex := TNeoPoint.Create(aVertices[LPrevIndex * 2], aVertices[LPrevIndex * 2 + 1]);
   LNextVertex := TNeoPoint.Create(aVertices[LNextIndex * 2], aVertices[LNextIndex * 2 + 1]);
   
   LConvex := TNeoShapesMath.Convex(LPrevVertex, LCurrVertex, LNextVertex);
   
   Var LClonedList := TObjectList<TNeoCubic>.Create(True);
   Try
      For Var LC In LCubicsList[I] Do LClonedList.Add(TNeoCubic.Create(LC.Points));
      LFeats.Add(TNeoCornerFeature.Create(LClonedList, LConvex));
   Finally
      LClonedList.Free;
      End;

   Var LStrLine := TObjectList<TNeoCubic>.Create(True);
   Try
      Var LLastCubic := LCubicsList[I].Last;
      Var LFirstOfNext := LCubicsList[(I + 1) Mod LNumVertices].First;
      LStrLine.Add(TNeoCubic.StraightLine(LLastCubic.Anchor1X, LLastCubic.Anchor1Y, LFirstOfNext.Anchor0X, LFirstOfNext.Anchor0Y));
      LFeats.Add(TNeoEdgeFeature.Create(LStrLine));
   Finally
//      For Var LTempCubic In LStrLine Do LTempCubic.Free; // Free the temporary StraightLine
      LStrLine.Free;
      End;
   End;

Create(LFeats, FCenter);

LCorners.Free;
LCubicsList.Free;
LFeats.Free;
end;

destructor TNeoRoundedPolygon.Destroy;
begin
FFeatures.Free;
If Assigned (FCubics) Then FCubics.Free;
inherited;
end;

function TNeoRoundedPolygon.Transformed(const aF: TNeoPointTransformer): TNeoRoundedPolygon;
Var
   LList: TObjectList<TNeoFeature>;
   LFeature: TNeoFeature;
   LTransCenter: TNeoPoint;
begin
LList := TObjectList<TNeoFeature>.Create(True);
Try
   For LFeature In FFeatures Do LList.Add(LFeature.Transformed(aF));
   LTransCenter := aF(FCenter.X, FCenter.Y);
   Result := TNeoRoundedPolygon.Create(LList, LTransCenter);
Finally
   LList.Free;
   End;
end;

function TNeoRoundedPolygon.Clone: TNeoRoundedPolygon;
begin
{ Clona através de uma transformação identidade }
Result := Transformed(Function(const aX, aY: Single): TNeoPoint
   Begin
   Result := TNeoPoint.Create(aX, aY);
   End);
end;

function TNeoRoundedPolygon.Normalized: TNeoRoundedPolygon;
Var
   LBounds     : TArray<Single>;
   LWidth, LHeight, LSide, LOffsetX, LOffsetY: Single;
begin
SetLength(LBounds, 4);
CalculateBounds(LBounds, False);
LWidth  := LBounds[2] - LBounds[0];
LHeight := LBounds[3] - LBounds[1];
LSide   := Max(LWidth, LHeight);
If LSide < DistanceEpsilon Then
   Begin
   Result := Clone;
   Exit;
   End;

{ Otimização: Se já estiver centralizado em [0,1], apenas clonamos para respeitar a propriedade de objeto novo }
If SameValue(LBounds[0], 0, DistanceEpsilon) And
   SameValue(LBounds[1], 0, DistanceEpsilon) And
   SameValue(LSide, 1.0, DistanceEpsilon) Then
   Begin
   Result := Clone;
   Exit;
   End;

// Centraliza caso bounds não sejam quadrados e dimensiona para [0,1]
LOffsetX := (LSide - LWidth)  / 2 - LBounds[0];
LOffsetY := (LSide - LHeight) / 2 - LBounds[1];
Result := Transformed(Function(const aX, aY: Single): TNeoPoint
   Begin
   Result := TNeoPoint.Create((aX + LOffsetX) / LSide, (aY + LOffsetY) / LSide);
   End);
end;

procedure TNeoRoundedPolygon.CalculateMaxBounds(Var aBounds: TArray<Single>);
Var
   LCubic          : TNeoCubic;
   LMaxDistSquared : Single;
   LAnchorDist     : Single;
   LMiddlePt       : TNeoPoint;
   LMiddleDist     : Single;
   LDist           : Single;
begin
If Length(aBounds) < 4 Then SetLength(aBounds, 4);
LMaxDistSquared := 0;
For LCubic In FCubics Do
   Begin
   LAnchorDist  := Sqr(LCubic.Anchor0X - FCenter.X) + Sqr(LCubic.Anchor0Y - FCenter.Y);
   LMiddlePt    := LCubic.PointOnCurve(0.5);
   LMiddleDist  := Sqr(LMiddlePt.X - FCenter.X)  + Sqr(LMiddlePt.Y - FCenter.Y);
   LMaxDistSquared := Max(LMaxDistSquared, Max(LAnchorDist, LMiddleDist));
   End;
LDist       := Sqrt(LMaxDistSquared);
aBounds[0]  := FCenter.X - LDist;
aBounds[1]  := FCenter.Y - LDist;
aBounds[2]  := FCenter.X + LDist;
aBounds[3]  := FCenter.Y + LDist;
end;

procedure TNeoRoundedPolygon.CalculateBounds(Var aBounds: TArray<Single>; const aApproximate: Boolean);
Var
   LMinX, LMinY, LMaxX, LMaxY : Single;
   LTmpBounds                  : TArray<Single>;
   LCubic                      : TNeoCubic;
begin
If Length(aBounds) < 4 Then SetLength(aBounds, 4);
SetLength(LTmpBounds, 4);
LMinX := MaxSingle;  LMinY := MaxSingle;
LMaxX := -MaxSingle; LMaxY := -MaxSingle;
For LCubic In FCubics Do
   Begin
   LCubic.CalculateBounds(LTmpBounds, aApproximate);
   LMinX := Min(LMinX, LTmpBounds[0]);
   LMinY := Min(LMinY, LTmpBounds[1]);
   LMaxX := Max(LMaxX, LTmpBounds[2]);
   LMaxY := Max(LMaxY, LTmpBounds[3]);
   End;
aBounds[0] := LMinX;
aBounds[1] := LMinY;
aBounds[2] := LMaxX;
aBounds[3] := LMaxY;
end;

{ TNeoShapes }

Class Function TNeoShapes.Circle(const aNumVertices : Integer; const aRadius, aCenterX, aCenterY : Single) : TNeoRoundedPolygon;
Var
   LTheta, LPolyRadius : Single;
Begin
LTheta := FloatPi / aNumVertices;
LPolyRadius := aRadius / Cos(LTheta);
// Para o polígono parecer um círculo, precisamos aplicar um arredondamento nos vértices.
// Usamos o próprio raio como valor de arredondamento, o que suaviza as arestas do polígono.
Result := TNeoRoundedPolygon.Create(aNumVertices, TNeoCornerRounding.Create(aRadius), LPolyRadius, aCenterX, aCenterY);
End;

Class Function TNeoShapes.Rectangle(const aRounding : TNeoCornerRounding; const aWidth, aHeight : Single; const aCenterX, aCenterY : Single) : TNeoRoundedPolygon;
Var
   LLeft, LTop, LRight, LBottom : Single;
Begin
LLeft   := aCenterX - aWidth / 2;
LTop    := aCenterY - aHeight / 2;
LRight  := aCenterX + aWidth / 2;
LBottom := aCenterY + aHeight / 2;

Result := TNeoRoundedPolygon.Create([LRight, LBottom, LLeft, LBottom, LLeft, LTop, LRight, LTop], aRounding, aCenterX, aCenterY);
End;

Class Function TNeoShapes.Rectangle(const aRoundings : TArray<TNeoCornerRounding>; const aWidth, aHeight : Single; const aCenterX, aCenterY : Single) : TNeoRoundedPolygon;
Var
   LLeft, LTop, LRight, LBottom : Single;
Begin
LLeft   := aCenterX - aWidth / 2;
LTop    := aCenterY - aHeight / 2;
LRight  := aCenterX + aWidth / 2;
LBottom := aCenterY + aHeight / 2;

Result := TNeoRoundedPolygon.Create([LRight, LBottom, LLeft, LBottom, LLeft, LTop, LRight, LTop], aRoundings, aCenterX, aCenterY);
End;

Class Function TNeoShapes.Rectangle(const aWidth, aHeight : Single; const aCenterX, aCenterY : Single) : TNeoRoundedPolygon;
Begin
Result := Rectangle(TNeoCornerRounding.Unrounded, aWidth, aHeight, aCenterX, aCenterY);
End;

class function TNeoShapes.Star(const aRounding: TNeoCornerRounding; const aNumVerticesPerRadius: Integer; const aRadius, aInnerRadius: Single; const aCenterX, aCenterY: Single): TNeoRoundedPolygon;
Var
   LArr: TArray<Single>;
   I, LNumVertices, LIndex: Integer;
   LCurrentRadius: Single;
   LVertex: TNeoPoint;
begin
LNumVertices := aNumVerticesPerRadius * 2;
SetLength(LArr, LNumVertices * 2);
LIndex := 0;
For I := 0 To LNumVertices - 1 Do
   Begin
   // Offset de -Pi/2 para que a primeira ponta aponte para o TOPO (padrão Material 3)
   LCurrentRadius := IfThen(I Mod 2 = 0, aRadius, aInnerRadius);
   LVertex := TNeoShapesMath.DirectionVector(-FloatPi / 2 + FloatPi / LNumVertices * 2 * I) * LCurrentRadius;
   LArr[LIndex] := LVertex.X + aCenterX;
   Inc(LIndex);
   LArr[LIndex] := LVertex.Y + aCenterY;
   Inc(LIndex);
   End;
Result := TNeoRoundedPolygon.Create(LArr, aRounding, aCenterX, aCenterY);
end;

class function TNeoShapes.Star(const aNumVerticesPerRadius: Integer; const aRadius, aInnerRadius: Single; const aCenterX, aCenterY: Single): TNeoRoundedPolygon;
begin
Result := Star(TNeoCornerRounding.Unrounded, aNumVerticesPerRadius, aRadius, aInnerRadius, aCenterX, aCenterY);
end;

Class Function TNeoShapes.Pill(const aWidth, aHeight, aSmoothing, aCenterX, aCenterY : Single) : TNeoRoundedPolygon;
Var
   LLeft, LTop, LRight, LBottom : Single;
Begin
LLeft   := aCenterX - aWidth / 2;
LTop    := aCenterY - aHeight / 2;
LRight  := aCenterX + aWidth / 2;
LBottom := aCenterY + aHeight / 2;

Result := TNeoRoundedPolygon.Create([LRight, LBottom, LLeft, LBottom, LLeft, LTop, LRight, LTop], TNeoCornerRounding.Create(Min(aWidth, aHeight) / 2, aSmoothing), aCenterX, aCenterY);
End;

Class Function TNeoShapes.Custom(const aPointsNRound : TArray<TNeoPointNRound>; const aReps : Integer; const aCenterX, aCenterY : Single; const aMirroring : Boolean) : TNeoRoundedPolygon;
Var
   LActualPoints : TList<TNeoPointNRound>;
   LNP           : Integer;
   LI, LJ, LK    : Integer;
   LActualReps   : Integer;
   LSectionAngle : Single;
   LAngle        : Single;
   LFinalPoint   : TNeoPoint;
   LBaseAngles   : TArray<Single>;
   LDistances    : TArray<Single>;
   LCenter       : TNeoPoint;
   LVertices     : TArray<Single>;
   LRoundings    : TArray<TNeoCornerRounding>;
Begin
LCenter := TNeoPoint.Create(aCenterX, aCenterY);
LActualPoints := TList<TNeoPointNRound>.Create;
Try
   LNP := Length(aPointsNRound);
   If aMirroring Then
      Begin
      LActualReps := aReps * 2;
      LSectionAngle := 360 / LActualReps;
      SetLength(LBaseAngles, LNP);
      SetLength(LDistances,  LNP);
      For LI := 0 To LNP - 1 Do
         Begin
         LBaseAngles[LI] := (aPointsNRound[LI].Point - LCenter).AngleDegrees;
         LDistances [LI] := (aPointsNRound[LI].Point - LCenter).GetDistance;
         End;
      
      For LI := 0 To LActualReps - 1 Do
         Begin
         For LJ := 0 To LNP - 1 Do
            Begin
            If LI Mod 2 = 0 Then LK := LJ Else LK := LNP - 1 - LJ;
            
            If (LK > 0) Or (LI Mod 2 = 0) Then
               Begin
               If LI Mod 2 = 0 Then LAngle := LSectionAngle * LI + LBaseAngles[LK]
               Else                 LAngle := LSectionAngle * LI + (LSectionAngle - LBaseAngles[LK] + 2 * LBaseAngles[0]);
               
               LFinalPoint := TNeoShapesMath.DirectionVector(DegToRad(LAngle)) * LDistances[LK] + LCenter;
               LActualPoints.Add(TNeoPointNRound.Create(LFinalPoint, aPointsNRound[LK].Rounding));
               End;
            End;
         End;
      End
   Else
      Begin
      For LI := 0 To aReps - 1 Do
         Begin
         For LJ := 0 To LNP - 1 Do
            Begin
            LFinalPoint := (TNeoTransform.Rotate(LI * 360 / aReps, aCenterX, aCenterY))(aPointsNRound[LJ].Point.X, aPointsNRound[LJ].Point.Y);
            LActualPoints.Add(TNeoPointNRound.Create(LFinalPoint, aPointsNRound[LJ].Rounding));
            End;
         End;
      End;
   
   SetLength(LVertices,  LActualPoints.Count * 2);
   SetLength(LRoundings, LActualPoints.Count);
   For LI := 0 To LActualPoints.Count - 1 Do
      Begin
      LVertices[LI * 2]     := LActualPoints[LI].Point.X;
      LVertices[LI * 2 + 1] := LActualPoints[LI].Point.Y;
      LRoundings[LI]        := LActualPoints[LI].Rounding;
      End;
   
   Result := TNeoRoundedPolygon.Create(LVertices, LRoundings, aCenterX, aCenterY);
Finally
   LActualPoints.Free;
   End;
End;

{ TNeoMeasuredCubic }
constructor TNeoMeasuredCubic.Create(const aCubic: TNeoCubic; const aStartOutlineProgress, aEndOutlineProgress: Single; const aMeasurer: TNeoMeasurer);
begin
FCubic := TNeoCubic.Create(aCubic.Points);
FStartOutlineProgress := aStartOutlineProgress;
FEndOutlineProgress := aEndOutlineProgress;
FMeasurer := aMeasurer;
FMeasuredSize := FMeasurer.MeasureCubic(FCubic);
end;

destructor TNeoMeasuredCubic.Destroy;
begin
FCubic.Free;
inherited;
end;

procedure TNeoMeasuredCubic.UpdateProgressRange(const aStartOutlineProgress, aEndOutlineProgress: Single);
begin
FStartOutlineProgress := aStartOutlineProgress;
FEndOutlineProgress := aEndOutlineProgress;
end;

function TNeoMeasuredCubic.CutAtProgress(const aCutOutlineProgress: Single): TPair<TNeoMeasuredCubic, TNeoMeasuredCubic>;
Var
   LBoundT, LProgressFromStart, LOutlineProgressSize, LRelativeProgress, LT: Single;
   LCubics: TPair<TNeoCubic, TNeoCubic>;
   LM1, LM2: TNeoMeasuredCubic;
begin
LBoundT := System.Math.EnsureRange(aCutOutlineProgress, FStartOutlineProgress, FEndOutlineProgress);
LOutlineProgressSize := FEndOutlineProgress - FStartOutlineProgress;
LProgressFromStart := LBoundT - FStartOutlineProgress;
LRelativeProgress := LProgressFromStart / LOutlineProgressSize;
LT := FMeasurer.FindCubicCutPoint(FCubic, LRelativeProgress * FMeasuredSize);

LCubics := FCubic.Split(LT);
LM1 := TNeoMeasuredCubic.Create(LCubics.Key, FStartOutlineProgress, LBoundT, FMeasurer);
LM2 := TNeoMeasuredCubic.Create(LCubics.Value, LBoundT, FEndOutlineProgress, FMeasurer);

LCubics.Key.Free;
LCubics.Value.Free;

Result := TPair<TNeoMeasuredCubic, TNeoMeasuredCubic>.Create(LM1, LM2);
end;

{ TNeoLengthMeasurer }

constructor TNeoLengthMeasurer.Create;
begin
FSegments := 3;
end;

function TNeoLengthMeasurer.ClosestProgressTo(const aCubic: TNeoCubic; const aThreshold: Single): TPointF;
Var
   LTotal, LRemainder, LProgress, LSegment: Single;
   LPrev, LPoint: TNeoPoint;
   I: Integer;
begin
LTotal := 0;
LRemainder := aThreshold;
LPrev := TNeoPoint.Create(aCubic.Anchor0X, aCubic.Anchor0Y);

For I := 1 To FSegments Do
   Begin
   LProgress := I / FSegments;
   LPoint := aCubic.PointOnCurve(LProgress);
   LSegment := (LPoint - LPrev).GetDistance;

   If LSegment >= LRemainder Then
      Exit(TPointF.Create(LProgress - (1.0 - LRemainder / LSegment) / FSegments, aThreshold));

   LRemainder := LRemainder - LSegment;
   LTotal := LTotal + LSegment;
   LPrev := LPoint;
   End;

Result := TPointF.Create(1.0, LTotal);
end;

{ TNeoProgressableFeature }

constructor TNeoProgressableFeature.Create(const aProgress: Single; const aFeature: TNeoFeature);
begin
Progress := aProgress;
Feature  := aFeature;
end;

function TNeoLengthMeasurer.MeasureCubic(const aC: TNeoCubic): Single;
begin
Result := ClosestProgressTo(aC, MaxSingle).Y;
end;

function TNeoLengthMeasurer.FindCubicCutPoint(const aC: TNeoCubic; const aM: Single): Single;
begin
Result := ClosestProgressTo(aC, aM).X;
end;

{ TNeoMeasuredPolygon }

constructor TNeoMeasuredPolygon.Create(const aMeasurer: TNeoMeasurer; const aFeatures: TEnumerable<TNeoProgressableFeature>; const aCubics: TEnumerable<TNeoCubic>; const aOutlineProgress: TArray<Single>);
Var
   I: Integer;
   LPropFunc: TFunc<Integer, Single>;
   LCubicArray: TArray<TNeoCubic>;
   LFeat: TNeoProgressableFeature;
begin
FMeasurer := aMeasurer;

FFeatures := TList<TNeoProgressableFeature>.Create;
For LFeat In aFeatures Do FFeatures.Add(LFeat);

FCubics := TObjectList<TNeoMeasuredCubic>.Create(True);
LCubicArray := aCubics.ToArray;

If Length(aOutlineProgress) > 0 Then
   LPropFunc := Function(aIndx: Integer): Single Begin Result := aOutlineProgress[aIndx]; End
Else
   Begin
   // Fallback se nulo
   LPropFunc := Function(aIndx: Integer): Single
      Begin
      Result := aIndx / Length(LCubicArray);
      End;
   End;

For I := 0 To Length(LCubicArray) - 1 Do
   Begin
   FCubics.Add(TNeoMeasuredCubic.Create(LCubicArray[I], LPropFunc(I), LPropFunc(I + 1), FMeasurer));
   End;
end;

destructor TNeoMeasuredPolygon.Destroy;
begin
FFeatures.Free;
FCubics.Free;
inherited;
end;

function TNeoMeasuredPolygon.GetCount: Integer;
begin
Result := FCubics.Count;
end;

function TNeoMeasuredPolygon.GetItem(const aIndex: Integer): TNeoMeasuredCubic;
begin
Result := FCubics[aIndex];
end;

class function TNeoShapes.Polygon(const aVertices: TArray<Single>; const aRounding: TNeoCornerRounding; const aCenterX, aCenterY: Single): TNeoRoundedPolygon;
begin
Result := TNeoRoundedPolygon.Create(aVertices, aRounding, aCenterX, aCenterY);
end;

class function TNeoShapes.Polygon(const aVertices: TArray<Single>; const aRounding: TArray<TNeoCornerRounding>; const aCenterX, aCenterY: Single): TNeoRoundedPolygon;
begin
Result := TNeoRoundedPolygon.Create(aVertices, aRounding, aCenterX, aCenterY);
end;

function TNeoMeasuredPolygon.CutAndShift(const aCuttingPoint: Single): TNeoMeasuredPolygon;
Var
   LCuttingPoint: Single;
   LCutIndex: Integer;
   I: Integer;
   LCutCubic: TNeoMeasuredCubic;
   LSplits: TPair<TNeoMeasuredCubic, TNeoMeasuredCubic>;
   LNewCubics: TList<TNeoCubic>;
   LNewProgress: TList<Single>;
   LNewFeatures: TList<TNeoProgressableFeature>;
   LCubic: TNeoMeasuredCubic;
   LFeat: TNeoProgressableFeature;
begin
LCuttingPoint := TNeoShapesMath.PositiveModulo(aCuttingPoint, 1.0);
If LCuttingPoint = 0.0 Then LCuttingPoint := 1.0;

LCutIndex := -1;
For I := 0 To FCubics.Count - 1 Do
   Begin
   If (LCuttingPoint >= FCubics[I].StartOutlineProgress) And
      (LCuttingPoint < FCubics[I].EndOutlineProgress) Then
      Begin
      LCutIndex := I;
      Break;
      End;
   End;

If LCutIndex = -1 Then Exit(Self); // Fallback: return unchanged if not found

LNewCubics   := TList<TNeoCubic>.Create;
LNewProgress := TList<Single>.Create;
Try
   LCutCubic := FCubics[LCutIndex];
   LSplits := LCutCubic.CutAtProgress(LCuttingPoint);
   
   // A segunda metade da curva dividida torna-se a primeira curva do novo polígono
   LNewCubics.Add(LSplits.Value.Cubic);
   LNewProgress.Add(0.0);
   
   // Adiciona o resto das curvas originais
   For I := LCutIndex + 1 To FCubics.Count - 1 Do
      Begin
      LCubic := FCubics[I];
      LNewCubics.Add(LCubic.Cubic);
      LNewProgress.Add(LCubic.StartOutlineProgress - LCuttingPoint);
      End;
      
   // Adiciona do começo até o ponto de corte original
   For I := 0 To LCutIndex - 1 Do
      Begin
      LCubic := FCubics[I];
      LNewCubics.Add(LCubic.Cubic);
      LNewProgress.Add(1.0 + LCubic.StartOutlineProgress - LCuttingPoint);
      End;
      
   // A Primeira metade do corte torna-se o Fim
   LNewCubics.Add(LSplits.Key.Cubic);
   LNewProgress.Add(1.0 + LSplits.Key.StartOutlineProgress - LCuttingPoint);
   LNewProgress.Add(1.0); // Fechamento final em 1.0
   
   // Shift nas features
   LNewFeatures := TList<TNeoProgressableFeature>.Create;
   For LFeat In FFeatures Do
      LNewFeatures.Add(TNeoProgressableFeature.Create(TNeoShapesMath.PositiveModulo(LFeat.Progress - LCuttingPoint, 1.0), LFeat.Feature));
      
   // Como o Ownership muda, o Constructor precisa aceitar e clonar
   Result := TNeoMeasuredPolygon.Create(FMeasurer, LNewFeatures, LNewCubics, LNewProgress.ToArray);
   LNewFeatures.Free;
Finally
   LNewCubics.Free;
   LNewProgress.Free;
   LSplits.Key.Free;
   LSplits.Value.Free;
   End;
end;

class function TNeoMeasuredPolygon.MeasurePolygon(const aMeasurer: TNeoMeasurer; const aPolygon: TNeoRoundedPolygon): TNeoMeasuredPolygon;
Var
   LCubicsParam : TList<TNeoCubic>;
   LProgFeat    : TList<TNeoProgressableFeature>;
   LCubic       : TNeoCubic;
   LFeat        : TNeoFeature;
   LTotals      : TList<Single>;
   LProgress    : TList<Single>;
   LTotalSize   : Single;
   LVal         : Single;
   I            : Integer;
begin
LCubicsParam := TList<TNeoCubic>.Create;
LProgFeat    := TList<TNeoProgressableFeature>.Create;
LTotals      := TList<Single>.Create;
LProgress    := TList<Single>.Create;
Try
   LTotalSize := 0;
   For LFeat In aPolygon.Features Do
      Begin
      LProgFeat.Add(TNeoProgressableFeature.Create(LTotalSize, LFeat));
      For LCubic In LFeat.Cubics Do
         Begin
         LCubicsParam.Add(LCubic);
         LTotals.Add(LTotalSize);
         LTotalSize := LTotalSize + aMeasurer.MeasureCubic(LCubic);
         End;
      End;
   
   If LTotalSize = 0 Then
      Begin
      // Previne Div Por Zero
      For I := 0 To LTotals.Count - 1 Do LProgress.Add(I / LTotals.Count);
      For I := 0 To LProgFeat.Count - 1 Do
         Begin
         Var LTemp := LProgFeat[I];
         LTemp.Progress := I / LProgFeat.Count;
         LProgFeat[I] := LTemp;
         End;
      End
   Else
      Begin
      For LVal In LTotals Do LProgress.Add(LVal / LTotalSize);
      For I := 0 To LProgFeat.Count - 1 Do
         Begin
         Var LTemp := LProgFeat[I];
         LTemp.Progress := LTemp.Progress / LTotalSize;
         LProgFeat[I] := LTemp;
         End;
      End;
   
   LProgress.Add(1.0); // O endpoint da última
   Result := TNeoMeasuredPolygon.Create(aMeasurer, LProgFeat, LCubicsParam, LProgress.ToArray);
Finally
   LCubicsParam.Free;
   LProgFeat.Free;
   LTotals.Free;
   LProgress.Free;
   End;
end;

Function TNeoRoundedPolygon.GetSkPath: ISkPath;
Var
   LBuilder : ISkPathBuilder;
   LCubic   : TNeoCubic;
   LFirst   : Boolean;
Begin
LBuilder := TSkPathBuilder.Create;
LFirst   := True;
For LCubic In FCubics Do
   Begin
   If LFirst Then
      Begin
      LBuilder.MoveTo(LCubic.Anchor0X, LCubic.Anchor0Y);
      LFirst := False;
      End;
   LBuilder.CubicTo(LCubic.Control0X, LCubic.Control0Y,
                    LCubic.Control1X, LCubic.Control1Y,
                    LCubic.Anchor1X,  LCubic.Anchor1Y);
   End;
LBuilder.Close;
Result := LBuilder.Detach;
End;

end.
