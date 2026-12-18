unit NeoUI.Morph;

interface

uses
   System.SysUtils, System.Math, System.Generics.Collections, System.Generics.Defaults, FMX.Types,
   NeoUI.Shapes.Math, NeoUI.Shapes.Polygon;

type
   TNeoDoubleMapper = class
   public
      // Mapeia um valor [0..1] do polígono de início para [0..1] no polígono de fim
      Function Map(const aValue: Single): Single; Virtual; Abstract;
      Function MapBack(const aValue: Single): Single; Virtual; Abstract;
   end;

   // Mapper linear simples entre dois intervalos (fallback)
   TNeoLinearDoubleMapper = class(TNeoDoubleMapper)
   private
      FStart1, FEnd1, FStart2, FEnd2: Single;
   public
      Constructor Create(const aStart1, aEnd1, aStart2, aEnd2: Single);
      Function Map(const aValue: Single): Single; Override;
      Function MapBack(const aValue: Single): Single; Override;
   end;

   // Mapper linear por partes: recebe N pares de pontos âncora [(v1_i, v2_i)]
   // e interpola linearmente entre eles, respeitando o wrap-around [0..1]
   TNeoPiecewiseDoubleMapper = class(TNeoDoubleMapper)
   private
      FMappings: TArray<TPair<Single, Single>>; // sorted by first (poly1 progress)
      Function ProgressDistance(const aA, aB: Single): Single;
      Function ProgressInRange(const aValue, aFrom, aTo: Single): Boolean;
      Function MapLinear(const aValue, aFrom1, aTo1, aFrom2, aTo2: Single): Single;
   public
      Constructor Create(const aMappings: TArray<TPair<Single, Single>>);
      Function Map(const aValue: Single): Single; Override;
      Function MapBack(const aValue: Single): Single; Override;
   end;

   TNeoCubicMatch = class
   public
      First: TNeoCubic;
      Second: TNeoCubic;
      Constructor Create(const aFirst, aSecond: TNeoCubic);
      Destructor Destroy; Override;
   end;

   TNeoMorph = class
   strict private
      FMorphMatch: TObjectList<TNeoCubicMatch>;
      FSample    : TNeoMutableCubic;
      Procedure MatchPolygons(const aStart, aEnd: TNeoRoundedPolygon);
   public
      Constructor Create(const aStart, aEnd: TNeoRoundedPolygon);
      Destructor Destroy; Override;

      Property MorphMatch: TObjectList<TNeoCubicMatch> Read FMorphMatch;

      Procedure CalculateBounds(Var aBounds: TArray<Single>; const aApproximate: Boolean = True);
      Procedure CalculateMaxBounds(Var aBounds: TArray<Single>);

      Function  AsCubics(const aProgress: Single): TObjectList<TNeoCubic>;
      Procedure ForEachCubic(const aProgress: Single; const aCallback: TProc<TNeoMutableCubic>);
   end;

   TNeoFeatureMapping = class
   public
      Class Function FeatureMapper(const aFeatures1, aFeatures2: TList<TNeoProgressableFeature>): TNeoDoubleMapper;
   end;

implementation

{ TNeoLinearDoubleMapper }

constructor TNeoLinearDoubleMapper.Create(const aStart1, aEnd1, aStart2, aEnd2: Single);
begin
FStart1 := aStart1; FEnd1   := aEnd1; FStart2 := aStart2; FEnd2   := aEnd2;
end;

function TNeoLinearDoubleMapper.Map(const aValue: Single): Single;
begin
If FEnd1 = FStart1 Then Exit(FStart2);
Result := TNeoShapesMath.Interpolate(FStart2, FEnd2, (aValue - FStart1) / (FEnd1 - FStart1));
end;

function TNeoLinearDoubleMapper.MapBack(const aValue: Single): Single;
begin
If FEnd2 = FStart2 Then Exit(FStart1);
Result := TNeoShapesMath.Interpolate(FStart1, FEnd1, (aValue - FStart2) / (FEnd2 - FStart2));
end;

{ TNeoPiecewiseDoubleMapper }

constructor TNeoPiecewiseDoubleMapper.Create(const aMappings: TArray<TPair<Single, Single>>);
begin
FMappings := aMappings;
end;

function TNeoPiecewiseDoubleMapper.ProgressDistance(const aA, aB: Single): Single;
Var LD: Single;
begin
LD := Abs(aA - aB); If LD > 0.5 Then LD := 1 - LD; Result := LD;
end;

function TNeoPiecewiseDoubleMapper.ProgressInRange(const aValue, aFrom, aTo: Single): Boolean;
begin
If aFrom <= aTo Then Result := (aValue >= aFrom) And (aValue <= aTo)
Else Result := (aValue >= aFrom) Or (aValue <= aTo);
end;

function TNeoPiecewiseDoubleMapper.MapLinear(const aValue, aFrom1, aTo1, aFrom2, aTo2: Single): Single;
Var LRange1, LFrac: Single;
begin
LRange1 := ProgressDistance(aFrom1, aTo1); If LRange1 < DistanceEpsilon Then Exit(aFrom2);
LFrac := ProgressDistance(aFrom1, aValue) / LRange1;
Result := TNeoShapesMath.PositiveModulo(aFrom2 + LFrac * ProgressDistance(aFrom2, aTo2), 1.0);
end;

function TNeoPiecewiseDoubleMapper.Map(const aValue: Single): Single;
Var LN, I, LNext: Integer; LV: Single;
begin
If aValue >= 1.0 - 1E-6 Then Exit(1.0);
If aValue <= 1E-6 Then Exit(0.0);
LN := Length(FMappings); If LN = 0 Then Exit(aValue); If LN = 1 Then Exit(FMappings[0].Value);
LV := TNeoShapesMath.PositiveModulo(aValue, 1.0);
For I := 0 To LN - 1 Do Begin
   LNext := (I + 1) Mod LN;
   If ProgressInRange(LV, FMappings[I].Key, FMappings[LNext].Key) Then Exit(MapLinear(LV, FMappings[I].Key, FMappings[LNext].Key, FMappings[I].Value, FMappings[LNext].Value));
   End;
Result := FMappings[0].Value;
end;

function TNeoPiecewiseDoubleMapper.MapBack(const aValue: Single): Single;
Var LN, I, LNext: Integer; LV: Single;
begin
If aValue >= 1.0 - 1E-6 Then Exit(1.0);
If aValue <= 1E-6 Then Exit(0.0);
LN := Length(FMappings); If LN = 0 Then Exit(aValue); If LN = 1 Then Exit(FMappings[0].Key);
LV := TNeoShapesMath.PositiveModulo(aValue, 1.0);
For I := 0 To LN - 1 Do Begin
   LNext := (I + 1) Mod LN;
   If ProgressInRange(LV, FMappings[I].Value, FMappings[LNext].Value) Then Exit(MapLinear(LV, FMappings[I].Value, FMappings[LNext].Value, FMappings[I].Key, FMappings[LNext].Key));
   End;
Result := FMappings[0].Key;
end;

{ TNeoCubicMatch }

constructor TNeoCubicMatch.Create(const aFirst, aSecond: TNeoCubic);
begin
First := TNeoCubic.Create(aFirst.Points); Second := TNeoCubic.Create(aSecond.Points);
end;

destructor TNeoCubicMatch.Destroy;
begin
First.Free; Second.Free; inherited;
end;

{ Helpers de Feature Mapping }

Function FeatureRepresentativePoint(const aFeature: TNeoFeature): TNeoPoint;
begin
Result.X := (aFeature.Cubics.First.Anchor0X + aFeature.Cubics.Last.Anchor1X) / 2;
Result.Y := (aFeature.Cubics.First.Anchor0Y + aFeature.Cubics.Last.Anchor1Y) / 2;
end;

Function FeatureDistSquared(const aF1, aF2: TNeoFeature): Single;
Var LP1, LP2: TNeoPoint; LDX, LDY: Single;
begin
If (aF1 Is TNeoCornerFeature) And (aF2 Is TNeoCornerFeature) Then Begin
   If TNeoCornerFeature(aF1).IsConvexCorner <> TNeoCornerFeature(aF2).IsConvexCorner Then Exit(MaxSingle);
   End;
LP1 := FeatureRepresentativePoint(aF1); LP2 := FeatureRepresentativePoint(aF2);
LDX := LP1.X - LP2.X; LDY := LP1.Y - LP2.Y; Result := LDX * LDX + LDY * LDY;
end;

Function ProgressDistance(const aA, aB: Single): Single;
Var LD: Single;
begin
LD := Abs(aA - aB); If LD > 0.5 Then LD := 1 - LD; Result := LD;
end;

Function ProgressInRange(const aValue, aFrom, aTo: Single): Boolean;
begin
If aFrom <= aTo Then Result := (aValue >= aFrom) And (aValue <= aTo)
Else Result := (aValue >= aFrom) Or (aValue <= aTo);
end;

type
   TNeoDistanceVertex = record
      Distance: Single; F1Index, F2Index: Integer;
   end;

Function DoMapping(const aFiltered1, aFiltered2: TList<TNeoProgressableFeature>): TArray<TPair<Single, Single>>;
Var
   LDistances : TList<TNeoDistanceVertex>; LDV : TNeoDistanceVertex;
   LMapping   : TList<TPair<Single, Single>>; LUsedF1, LUsedF2 : TList<Integer>;
   I, J, LN, LInsertAt : Integer; LD, LP1, LP2, LBefore2, LAfter2 : Single; LFound : Boolean;
begin
LDistances := TList<TNeoDistanceVertex>.Create; LMapping := TList<TPair<Single, Single>>.Create;
LUsedF1 := TList<Integer>.Create; LUsedF2 := TList<Integer>.Create;
Try
   For I := 0 To aFiltered1.Count - 1 Do For J := 0 To aFiltered2.Count - 1 Do Begin
      LD := FeatureDistSquared(aFiltered1[I].Feature, aFiltered2[J].Feature);
      If LD < MaxSingle Then Begin
         LDV.Distance := LD; LDV.F1Index := I; LDV.F2Index := J; LDistances.Add(LDV);
         End;
      End;
   For I := 1 To LDistances.Count - 1 Do Begin
      Var LCurr := LDistances[I]; J := I - 1;
      While (J >= 0) And (LDistances[J].Distance > LCurr.Distance) Do Begin LDistances[J + 1] := LDistances[J]; Dec(J); End;
      LDistances[J + 1] := LCurr;
      End;
   If LDistances.Count = 0 Then Begin
      SetLength(Result, 2); Result[0] := TPair<Single, Single>.Create(0, 0); Result[1] := TPair<Single, Single>.Create(0.5, 0.5); Exit;
      End;
   If LDistances.Count = 1 Then Begin
      LP1 := aFiltered1[LDistances[0].F1Index].Progress; LP2 := aFiltered2[LDistances[0].F2Index].Progress;
      SetLength(Result, 2); Result[0] := TPair<Single, Single>.Create(LP1, LP2);
      Result[1] := TPair<Single, Single>.Create(TNeoShapesMath.PositiveModulo(LP1 + 0.5, 1.0), TNeoShapesMath.PositiveModulo(LP2 + 0.5, 1.0));
      Exit;
      End;
   For LDV In LDistances Do Begin
      If LUsedF1.Contains(LDV.F1Index) Or LUsedF2.Contains(LDV.F2Index) Then Continue;
      LP1 := aFiltered1[LDV.F1Index].Progress; LP2 := aFiltered2[LDV.F2Index].Progress;
      LN := LMapping.Count; LFound := False;
      For I := 0 To LN - 1 Do If (ProgressDistance(LP1, LMapping[I].Key) < DistanceEpsilon) Or (ProgressDistance(LP2, LMapping[I].Value) < DistanceEpsilon) Then Begin LFound := True; Break; End;
      If LFound Then Continue;
      LInsertAt := LN; For I := 0 To LN - 1 Do If LP1 < LMapping[I].Key Then Begin LInsertAt := I; Break; End;
      If LN >= 2 Then Begin
         LBefore2 := LMapping[(LInsertAt + LN - 1) Mod LN].Value; LAfter2 := LMapping[LInsertAt Mod LN].Value;
         If Not ProgressInRange(LP2, LBefore2, LAfter2) Then Continue;
         End;
      LMapping.Insert(LInsertAt, TPair<Single, Single>.Create(LP1, LP2)); LUsedF1.Add(LDV.F1Index); LUsedF2.Add(LDV.F2Index);
      End;
   SetLength(Result, LMapping.Count); For I := 0 To LMapping.Count - 1 Do Result[I] := LMapping[I];
Finally
   LDistances.Free; LMapping.Free; LUsedF1.Free; LUsedF2.Free;
   End;
end;

{ TNeoMorph }

procedure TNeoMorph.MatchPolygons(const aStart, aEnd: TNeoRoundedPolygon);
Var
   LMeasurer : TNeoLengthMeasurer; LMeasuredPolygon1, LMeasuredPolygon2, LCutPoly1, LCutPoly2 : TNeoMeasuredPolygon;
   LMappings, LRelMappings : TArray<TPair<Single, Single>>; LMapper : TNeoDoubleMapper;
   LStart1, LStart2, LStartPoint, LEndPoint : Single; I, J, K : Integer;
   LCubics1, LCubics2 : TNeoMeasuredPolygon; LC1, LC2 : TNeoMeasuredCubic; LRange1, LRange2, LRange1B, LRange2B : TPair<TNeoMeasuredCubic, TNeoMeasuredCubic>;
   LSplit1, LSplit2 : TNeoCubic; LFiltered1, LFiltered2 : TList<TNeoProgressableFeature>; LPF : TNeoProgressableFeature;
begin
LMeasuredPolygon1 := Nil;
LMeasuredPolygon2 := Nil;
LMeasurer         := TNeoLengthMeasurer.Create;
Try
   LMeasuredPolygon1 := TNeoMeasuredPolygon.MeasurePolygon(LMeasurer, aStart);
   LMeasuredPolygon2 := TNeoMeasuredPolygon.MeasurePolygon(LMeasurer, aEnd);
   LFiltered1 := TList<TNeoProgressableFeature>.Create; LFiltered2 := TList<TNeoProgressableFeature>.Create;
   Try
      For LPF In LMeasuredPolygon1.Features Do If LPF.Feature Is TNeoCornerFeature Then LFiltered1.Add(LPF);
      For LPF In LMeasuredPolygon2.Features Do If LPF.Feature Is TNeoCornerFeature Then LFiltered2.Add(LPF);
      LMappings := DoMapping(LFiltered1, LFiltered2);
   Finally LFiltered1.Free; LFiltered2.Free; End;
   If Length(LMappings) > 0 Then Begin
      LStart1   := LMappings[0].Key;
      LStart2   := LMappings[0].Value;
      LCutPoly1 := LMeasuredPolygon1.CutAndShift(LStart1);
      LCutPoly2 := LMeasuredPolygon2.CutAndShift(LStart2);
      SetLength(LRelMappings, Length(LMappings));
      For K := 0 To Length(LMappings) - 1 Do LRelMappings[K] := TPair<Single, Single>.Create(TNeoShapesMath.PositiveModulo(LMappings[K].Key - LStart1, 1.0), TNeoShapesMath.PositiveModulo(LMappings[K].Value - LStart2, 1.0));
      LMapper := TNeoPiecewiseDoubleMapper.Create(LRelMappings);
      End
   Else Begin
      LCutPoly1 := LMeasuredPolygon1; LCutPoly2 := LMeasuredPolygon2; LMapper := TNeoLinearDoubleMapper.Create(0, 1, 0, 1);
      End;
   Try
      LCubics1 := LCutPoly1; LCubics2 := LCutPoly2; I := 0; J := 0;
      While (I < LCubics1.Count) And (J < LCubics2.Count) Do Begin
         LC1 := LCubics1[I]; LC2 := LCubics2[J];
         LStartPoint := Max(LC1.StartOutlineProgress, LMapper.MapBack(LC2.StartOutlineProgress));
         LEndPoint := Min(LC1.EndOutlineProgress, LMapper.MapBack(LC2.EndOutlineProgress));
         If LEndPoint > LStartPoint + 1E-7 Then Begin
            LRange1 := LC1.CutAtProgress(LStartPoint);
            LRange2 := LRange1.Value.CutAtProgress(LEndPoint);
            LSplit1 := LRange2.Key.Cubic;
            LRange1B := LC2.CutAtProgress(LMapper.Map(LStartPoint));
            LRange2B := LRange1B.Value.CutAtProgress(LMapper.Map(LEndPoint));
            LSplit2 := LRange2B.Key.Cubic;
            FMorphMatch.Add(TNeoCubicMatch.Create(LSplit1, LSplit2));
            LRange1.Key  .Free;
            LRange1.Value.Free;
            LRange2.Key  .Free;
            LRange2.Value.Free;
            LRange1B.Key  .Free;
            LRange1B.Value.Free;
            LRange2B.Key  .Free;
            LRange2B.Value.Free;
            End;
         Var LPrevI := I; Var LPrevJ := J;
         If LEndPoint >= LC1.EndOutlineProgress - 1E-5 Then Inc(I);
         If LMapper.Map(LEndPoint) >= LC2.EndOutlineProgress - 1E-5 Then Inc(J);
         If (I = LPrevI) And (J = LPrevJ) Then Begin If LC1.EndOutlineProgress < LMapper.MapBack(LC2.EndOutlineProgress) Then Inc(I) Else Inc(J); End;
         End;
   Finally
      LMapper.Free; If LCutPoly1 <> LMeasuredPolygon1 Then LCutPoly1.Free; If LCutPoly2 <> LMeasuredPolygon2 Then LCutPoly2.Free;
      End;
Finally LMeasurer.Free; LMeasuredPolygon1.Free; LMeasuredPolygon2.Free; End;
end;

constructor TNeoMorph.Create(const aStart, aEnd: TNeoRoundedPolygon);
begin
FMorphMatch := TObjectList<TNeoCubicMatch>.Create(True);
MatchPolygons(aStart, aEnd);
FSample := TNeoMutableCubic.Create(0, 0, 0, 0, 0, 0, 0, 0);
end;

destructor TNeoMorph.Destroy;
begin
FSample.Free;
FMorphMatch.Free;
inherited;
end;

procedure TNeoMorph.CalculateBounds(Var aBounds: TArray<Single>; const aApproximate: Boolean);
Var I: Integer;
begin
For I := 0 To FMorphMatch.Count - 1 Do Begin
   FMorphMatch[I].First.CalculateBounds(aBounds, aApproximate);
   FMorphMatch[I].Second.CalculateBounds(aBounds, aApproximate);
   End;
end;

procedure TNeoMorph.CalculateMaxBounds(Var aBounds: TArray<Single>);
Var I: Integer;
begin
For I := 0 To FMorphMatch.Count - 1 Do Begin
   FMorphMatch[I].First.CalculateBounds(aBounds, True);
   FMorphMatch[I].Second.CalculateBounds(aBounds, True);
   End;
end;

function TNeoMorph.AsCubics(const aProgress: Single): TObjectList<TNeoCubic>;
Var I, J: Integer; LPoints: TArray<Single>; LFirstCubic, LNewCubic: TNeoCubic;
begin
Result := TObjectList<TNeoCubic>.Create(True); SetLength(LPoints, 8); LFirstCubic := Nil;
For I := 0 To FMorphMatch.Count - 1 Do Begin
   For J := 0 To 7 Do LPoints[J] := TNeoShapesMath.Interpolate(FMorphMatch[I].First.Points[J], FMorphMatch[I].Second.Points[J], aProgress);
   LNewCubic := TNeoCubic.Create(LPoints); If I = 0 Then LFirstCubic := LNewCubic;
   Result.Add(LNewCubic);
   End;
If (Result.Count > 0) And (LFirstCubic <> Nil) Then Begin
   Var LLast := Result.Last;
   Result[Result.Count - 1] := TNeoCubic.Create(LLast.Anchor0X, LLast.Anchor0Y, LLast.Control0X, LLast.Control0Y, LLast.Control1X, LLast.Control1Y, LFirstCubic.Anchor0X, LFirstCubic.Anchor0Y);
   LLast.Free;
   End;
end;

procedure TNeoMorph.ForEachCubic(const aProgress: Single; const aCallback: TProc<TNeoMutableCubic>);
Var
   I : Integer;
begin
For I := 0 To FMorphMatch.Count - 1 Do
   Begin
   FSample.Interpolate(FMorphMatch[I].First, FMorphMatch[I].Second, aProgress);
   aCallback(FSample);
   End;
end;

{ TNeoFeatureMapping }

class function TNeoFeatureMapping.FeatureMapper(const aFeatures1, aFeatures2: TList<TNeoProgressableFeature>): TNeoDoubleMapper;
Var LFiltered1, LFiltered2 : TList<TNeoProgressableFeature>; LPF: TNeoProgressableFeature; LMappings: TArray<TPair<Single, Single>>;
begin
LFiltered1 := TList<TNeoProgressableFeature>.Create; LFiltered2 := TList<TNeoProgressableFeature>.Create;
Try
   For LPF In aFeatures1 Do If LPF.Feature Is TNeoCornerFeature Then LFiltered1.Add(LPF);
   For LPF In aFeatures2 Do If LPF.Feature Is TNeoCornerFeature Then LFiltered2.Add(LPF);
   If (LFiltered1.Count = 0) Or (LFiltered2.Count = 0) Then Exit(TNeoLinearDoubleMapper.Create(0, 1, 0, 1));
   LMappings := DoMapping(LFiltered1, LFiltered2); Result := TNeoPiecewiseDoubleMapper.Create(LMappings);
Finally LFiltered1.Free; LFiltered2.Free; End;
end;

end.
