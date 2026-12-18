Unit NeoUI.Chart.Engine;

{ ============================================================================ }
{ NeoUI.Chart.Engine — Motor Matemático, Escala Nice-Numbers, Spline           }
{ Monotônica (Fritsch-Carlson), Formatação pt-BR e DataBind JSON/DataSet       }
{ ============================================================================ }

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Math,
   System.JSON,
   System.Skia,
   Data.DB,
   NeoUI.Interfaces,
   NeoUI.Chart.Types;

Procedure ComputeNiceScale(Const aMinVal, aMaxVal : Double; Const aTargetTicks : Integer;
   Const aAnchorZero : Boolean; Out aNiceMin, aNiceMax, aStep : Double; Out aTicks : TArray<Double>);

Function BuildMonotonicSpline(Const aPts : TArray<TPointF>; Const aBuilder : ISkPathBuilder) : ISkPath;
Function BuildStepPath(Const aPts : TArray<TPointF>; Const aBuilder : ISkPathBuilder) : ISkPath;
Function BuildPolylinePath(Const aPts : TArray<TPointF>; Const aBuilder : ISkPathBuilder) : ISkPath;
Function BuildAnnularArcPath(Const aCX, aCY, aOuterR, aInnerR, aStartDeg, aSweepDeg : Single; Const aBuilder : ISkPathBuilder) : ISkPath;

Function FormatChartValue(Const aValue : Double; Const aFmt : TNeoChartValueFormat;
   Const aDecimals : Integer = -1; Const aPrefix : String = ''; Const aSuffix : String = '') : String;

Function ChartWithAlpha(Const aColor : TAlphaColor; Const aAlpha : Byte) : TAlphaColor;
Function ChartBlendColor(Const aBase, aOverlay : TAlphaColor; Const aFactor : Single) : TAlphaColor;
Function ChartIsDarkColor(Const aColor : TAlphaColor) : Boolean;
Function ChartEaseOutCubic(Const aT : Single) : Single;
Function ChartHexToColor(Const aHex : String; Const aDefault : TAlphaColor = TAlphaColors.Null) : TAlphaColor;

Function ChartParseJsonPoints(Const aJsonText : String;
   Const aLabelField : String = 'label';
   Const aValueField : String = 'value';
   Const aColorField : String = 'color';
   Const aSubField   : String = 'sublabel') : TArray<TNeoChartPoint>;

Function ChartReadDataSetPoints(aDataSet : TDataSet;
   Const aLabelField, aValueField : String;
   Const aColorField : String = '';
   Const aSubField   : String = '') : TArray<TNeoChartPoint>;

Implementation

Uses
   System.Generics.Collections,
   NeoUI.I18n;

Function NiceNum(Const aRange : Double; Const aRound : Boolean) : Double;
Var
   LExp  : Double;
   LFrac : Double;
   LNice : Double;
Begin
If aRange <= 0 Then
   Exit(1);
LExp  := Floor(Log10(aRange));
LFrac := aRange / Power(10, LExp);
If aRound Then
   Begin
   If LFrac < 1.5 Then
      LNice := 1
   Else If LFrac < 3 Then
      LNice := 2
   Else If LFrac < 7 Then
      LNice := 5
   Else
      LNice := 10;
   End
Else
   Begin
   If LFrac <= 1 Then
      LNice := 1
   Else If LFrac <= 2 Then
      LNice := 2
   Else If LFrac <= 5 Then
      LNice := 5
   Else
      LNice := 10;
   End;
Result := LNice * Power(10, LExp);
End;

Procedure ComputeNiceScale(Const aMinVal, aMaxVal : Double; Const aTargetTicks : Integer;
   Const aAnchorZero : Boolean; Out aNiceMin, aNiceMax, aStep : Double; Out aTicks : TArray<Double>);
Var
   LMin   : Double;
   LMax   : Double;
   LRange : Double;
   LTicks : Integer;
   LList  : TList<Double>;
   LCur   : Double;
   LGuard : Integer;
Begin
LMin := aMinVal;
LMax := aMaxVal;
If aAnchorZero Then
   Begin
   If LMin > 0 Then LMin := 0;
   If LMax < 0 Then LMax := 0;
   End;

If SameValue(LMin, LMax, 1e-9) Then
   Begin
   If LMax >= 0 Then
      LMax := LMin + 10
   Else
      LMin := LMax - 10;
   End;

LTicks := Max(2, aTargetTicks);
LRange := NiceNum(LMax - LMin, False);
aStep  := NiceNum(LRange / (LTicks - 1), True);
If aStep <= 0 Then aStep := 1;

aNiceMin := Floor(LMin / aStep) * aStep;
aNiceMax := Ceil(LMax / aStep) * aStep;
If SameValue(aNiceMin, aNiceMax, 1e-9) Then
   aNiceMax := aNiceMin + aStep;

LList := TList<Double>.Create;
Try
   LCur   := aNiceMin;
   LGuard := 0;
   While (LCur <= aNiceMax + (aStep * 0.5)) And (LGuard < 32) Do
      Begin
      If Abs(LCur) < (aStep * 1e-6) Then
         LCur := 0;
      LList.Add(LCur);
      LCur := LCur + aStep;
      Inc(LGuard);
      End;
   aTicks := LList.ToArray;
Finally
   LList.Free;
   End;
End;

{ Cubic Hermite Monotônica (Fritsch-Carlson) — curva suave sem overshoot }
Function BuildMonotonicSpline(Const aPts : TArray<TPointF>; Const aBuilder : ISkPathBuilder) : ISkPath;
Var
   LBuilder : ISkPathBuilder;
   LN       : Integer;
   Li       : Integer;
   LDx      : TArray<Single>;
   LDy      : TArray<Single>;
   LSlope   : TArray<Single>;
   LTan     : TArray<Single>;
   LC1, LC2 : TPointF;
   LStepX   : Single;
Begin
LN := Length(aPts);
LBuilder := aBuilder;
If LN = 0 Then
   Exit(LBuilder.Detach);

LBuilder.MoveTo(aPts[0].X, aPts[0].Y);
If LN = 1 Then
   Exit(LBuilder.Detach);
If LN = 2 Then
   Begin
   LBuilder.LineTo(aPts[1].X, aPts[1].Y);
   Exit(LBuilder.Detach);
   End;

SetLength(LDx, LN - 1);
SetLength(LDy, LN - 1);
SetLength(LSlope, LN - 1);
SetLength(LTan, LN);

For Li := 0 To LN - 2 Do
   Begin
   LDx[Li] := aPts[Li + 1].X - aPts[Li].X;
   LDy[Li] := aPts[Li + 1].Y - aPts[Li].Y;
   If Abs(LDx[Li]) > 1e-4 Then
      LSlope[Li] := LDy[Li] / LDx[Li]
   Else
      LSlope[Li] := 0;
   End;

LTan[0]      := LSlope[0];
LTan[LN - 1] := LSlope[LN - 2];

For Li := 1 To LN - 2 Do
   Begin
   If (LSlope[Li - 1] * LSlope[Li]) <= 0 Then
      LTan[Li] := 0
   Else
      LTan[Li] := (LSlope[Li - 1] + LSlope[Li]) * 0.5;
   End;

{ Limitação de Fritsch-Carlson para garantir monotonicidade }
For Li := 0 To LN - 2 Do
   Begin
   If Abs(LSlope[Li]) < 1e-6 Then
      Begin
      LTan[Li]     := 0;
      LTan[Li + 1] := 0;
      End
   Else
      Begin
      Var LAlpha : Single := LTan[Li] / LSlope[Li];
      Var LBeta  : Single := LTan[Li + 1] / LSlope[Li];
      Var LMag   : Single := Hypot(LAlpha, LBeta);
      If LMag > 3.0 Then
         Begin
         Var LTau : Single := 3.0 / LMag;
         LTan[Li]     := LTau * LAlpha * LSlope[Li];
         LTan[Li + 1] := LTau * LBeta  * LSlope[Li];
         End;
      End;
   End;

For Li := 0 To LN - 2 Do
   Begin
   LStepX := LDx[Li] / 3.0;
   LC1 := TPointF.Create(aPts[Li].X + LStepX, aPts[Li].Y + LStepX * LTan[Li]);
   LC2 := TPointF.Create(aPts[Li + 1].X - LStepX, aPts[Li + 1].Y - LStepX * LTan[Li + 1]);
   LBuilder.CubicTo(LC1.X, LC1.Y, LC2.X, LC2.Y, aPts[Li + 1].X, aPts[Li + 1].Y);
   End;

Result := LBuilder.Detach;
End;

Function BuildStepPath(Const aPts : TArray<TPointF>; Const aBuilder : ISkPathBuilder) : ISkPath;
Var
   LBuilder : ISkPathBuilder;
   Li       : Integer;
Begin
LBuilder := aBuilder;
If Length(aPts) = 0 Then
   Exit(LBuilder.Detach);
LBuilder.MoveTo(aPts[0].X, aPts[0].Y);
For Li := 1 To High(aPts) Do
   Begin
   LBuilder.LineTo(aPts[Li].X, aPts[Li - 1].Y);
   LBuilder.LineTo(aPts[Li].X, aPts[Li].Y);
   End;
Result := LBuilder.Detach;
End;

Function BuildPolylinePath(Const aPts : TArray<TPointF>; Const aBuilder : ISkPathBuilder) : ISkPath;
Var
   LBuilder : ISkPathBuilder;
   Li       : Integer;
Begin
LBuilder := aBuilder;
If Length(aPts) = 0 Then
   Exit(LBuilder.Detach);
LBuilder.MoveTo(aPts[0].X, aPts[0].Y);
For Li := 1 To High(aPts) Do
   LBuilder.LineTo(aPts[Li].X, aPts[Li].Y);
Result := LBuilder.Detach;
End;

{ Arco anelar real (Pie se aInnerR <= 0, Donut transparente se aInnerR > 0) }
Function BuildAnnularArcPath(Const aCX, aCY, aOuterR, aInnerR, aStartDeg, aSweepDeg : Single; Const aBuilder : ISkPathBuilder) : ISkPath;
Var
   LBuilder : ISkPathBuilder;
   LSweep   : Single;
   LOuter   : TRectF;
   LInner   : TRectF;
   LStartR  : Single;
   LEndR    : Single;
Begin
LBuilder := aBuilder;
If (aOuterR <= 0.5) Or (Abs(aSweepDeg) < 0.01) Then
   Exit(LBuilder.Detach);

LSweep := aSweepDeg;
{ Proteção total para 360 graus completos }
If Abs(LSweep) >= 359.95 Then
   Begin
   LBuilder.FillType := TSkPathFillType.EvenOdd;
   LBuilder.AddCircle(aCX, aCY, aOuterR);
   If aInnerR > 0.5 Then
      LBuilder.AddCircle(aCX, aCY, aInnerR);
   Exit(LBuilder.Detach);
   End;

LOuter  := RectF(aCX - aOuterR, aCY - aOuterR, aCX + aOuterR, aCY + aOuterR);
LStartR := DegToRad(aStartDeg);
LEndR   := DegToRad(aStartDeg + LSweep);

If aInnerR <= 0.5 Then
   Begin
   LBuilder.MoveTo(aCX, aCY);
   LBuilder.LineTo(aCX + Cos(LStartR) * aOuterR, aCY + Sin(LStartR) * aOuterR);
   LBuilder.ArcTo(LOuter, aStartDeg, LSweep, False);
   LBuilder.Close;
   End
Else
   Begin
   LInner := RectF(aCX - aInnerR, aCY - aInnerR, aCX + aInnerR, aCY + aInnerR);
   LBuilder.MoveTo(aCX + Cos(LStartR) * aOuterR, aCY + Sin(LStartR) * aOuterR);
   LBuilder.ArcTo(LOuter, aStartDeg, LSweep, False);
   LBuilder.LineTo(aCX + Cos(LEndR) * aInnerR, aCY + Sin(LEndR) * aInnerR);
   LBuilder.ArcTo(LInner, aStartDeg + LSweep, -LSweep, False);
   LBuilder.Close;
   End;

Result := LBuilder.Detach;
End;

Function FormatChartValue(Const aValue : Double; Const aFmt : TNeoChartValueFormat;
   Const aDecimals : Integer; Const aPrefix : String; Const aSuffix : String) : String;
Var
   LFS  : TFormatSettings;
   LAbs : Double;
   LDec : Integer;
   LMask : String;
Begin
LFS := NeoLang.FormatSettings;

Case aFmt Of
   TNeoChartValueFormat.Currency:
      Result := 'R$ ' + FormatFloat('#,##0.00', aValue, LFS);

   TNeoChartValueFormat.Percent:
      Begin
      If aDecimals >= 0 Then LDec := aDecimals Else LDec := 1;
      If LDec = 0 Then
         Result := FormatFloat('#,##0', aValue, LFS) + '%'
      Else
         Result := FormatFloat('#,##0.' + StringOfChar('0', LDec), aValue, LFS) + '%';
      End;

   TNeoChartValueFormat.Compact:
      Begin
      LAbs := Abs(aValue);
      If LAbs >= 1e9 Then
         Result := FormatFloat('0.#', aValue / 1e9, LFS) + 'B'
      Else If LAbs >= 1e6 Then
         Result := FormatFloat('0.#', aValue / 1e6, LFS) + 'M'
      Else If LAbs >= 1e3 Then
         Result := FormatFloat('0.#', aValue / 1e3, LFS) + 'k'
      Else If SameValue(Frac(aValue), 0, 1e-4) Then
         Result := FormatFloat('#,##0', aValue, LFS)
      Else
         Result := FormatFloat('#,##0.#', aValue, LFS);
      End;

   TNeoChartValueFormat.Number:
      Begin
      If aDecimals >= 0 Then LDec := aDecimals Else LDec := 2;
      If LDec = 0 Then
         LMask := '#,##0'
      Else
         LMask := '#,##0.' + StringOfChar('0', LDec);
      Result := FormatFloat(LMask, aValue, LFS);
      End;

   TNeoChartValueFormat.Auto:
      Begin
      LAbs := Abs(aValue);
      If LAbs >= 1e6 Then
         Result := FormatFloat('0.#', aValue / 1e6, LFS) + 'M'
      Else If SameValue(Frac(aValue), 0, 1e-4) Then
         Result := FormatFloat('#,##0', aValue, LFS)
      Else
         Result := FormatFloat('#,##0.##', aValue, LFS);
      End;
   End;

If aPrefix <> '' Then Result := aPrefix + Result;
If aSuffix <> '' Then Result := Result + aSuffix;
End;

Function ChartWithAlpha(Const aColor : TAlphaColor; Const aAlpha : Byte) : TAlphaColor;
Begin
Result := (aColor And $00FFFFFF) Or (Cardinal(aAlpha) Shl 24);
End;

Function ChartBlendColor(Const aBase, aOverlay : TAlphaColor; Const aFactor : Single) : TAlphaColor;
Var
   LF       : Single;
   LR, LG, LB, LA : Byte;
   LBRec    : TAlphaColorRec;
   LORec    : TAlphaColorRec;
   LRes     : TAlphaColorRec;
Begin
LF := EnsureRange(aFactor, 0.0, 1.0);
LBRec.Color := aBase;
LORec.Color := aOverlay;
LA := Round(LBRec.A + (LORec.A - LBRec.A) * LF);
LR := Round(LBRec.R + (LORec.R - LBRec.R) * LF);
LG := Round(LBRec.G + (LORec.G - LBRec.G) * LF);
LB := Round(LBRec.B + (LORec.B - LBRec.B) * LF);
LRes.A := LA;
LRes.R := LR;
LRes.G := LG;
LRes.B := LB;
Result := LRes.Color;
End;

Function ChartIsDarkColor(Const aColor : TAlphaColor) : Boolean;
Var
   LR : TAlphaColorRec;
   LLum : Single;
Begin
LR.Color := aColor;
LLum := (0.299 * LR.R) + (0.587 * LR.G) + (0.114 * LR.B);
Result := LLum < 128;
End;

Function ChartEaseOutCubic(Const aT : Single) : Single;
Var
   LT : Single;
Begin
LT := EnsureRange(aT, 0.0, 1.0);
Result := 1.0 - Power(1.0 - LT, 3);
End;

Function ChartHexToColor(Const aHex : String; Const aDefault : TAlphaColor) : TAlphaColor;
Var
   LS : String;
   LV : Cardinal;
Begin
LS := Trim(aHex);
If LS = '' Then Exit(aDefault);
If LS.StartsWith('#') Then LS := LS.Substring(1);
If LS.StartsWith('$') Then LS := LS.Substring(1);
If Length(LS) = 6 Then LS := 'FF' + LS;
If (Length(LS) = 8) And TryStrToUInt('$' + LS, LV) Then
   Result := TAlphaColor(LV)
Else
   Result := aDefault;
End;

Function ChartParseJsonPoints(Const aJsonText : String;
   Const aLabelField, aValueField, aColorField, aSubField : String) : TArray<TNeoChartPoint>;
Var
   LRoot  : TJSONValue;
   LArr   : TJSONArray;
   LObj   : TJSONObject;
   LList  : TList<TNeoChartPoint>;
   Li     : Integer;
   LPt    : TNeoChartPoint;
   LVal   : Double;
   LLbl   : String;
   LSub   : String;
   LClr   : String;
Begin
Result := Nil;
If Trim(aJsonText) = '' Then Exit;
LRoot := TJSONObject.ParseJSONValue(aJsonText);
If LRoot = Nil Then Exit;
LList := TList<TNeoChartPoint>.Create;
Try
   LArr := Nil;
   If LRoot Is TJSONArray Then
      LArr := TJSONArray(LRoot)
   Else If LRoot Is TJSONObject Then
      Begin
      If Not TJSONObject(LRoot).TryGetValue<TJSONArray>('items', LArr) Then
         TJSONObject(LRoot).TryGetValue<TJSONArray>('data', LArr);
      End;

   If LArr <> Nil Then
      Begin
      For Li := 0 To LArr.Count - 1 Do
         Begin
         If Not (LArr.Items[Li] Is TJSONObject) Then Continue;
         LObj := TJSONObject(LArr.Items[Li]);
         LLbl := '';
         LSub := '';
         LClr := '';
         LVal := 0;
         LObj.TryGetValue<String>(aLabelField, LLbl);
         LObj.TryGetValue<Double>(aValueField, LVal);
         If aSubField <> '' Then
            LObj.TryGetValue<String>(aSubField, LSub);
         If aColorField <> '' Then
            LObj.TryGetValue<String>(aColorField, LClr);
         LPt := TNeoChartPoint.Create(LLbl, LVal, ChartHexToColor(LClr), LSub);
         LList.Add(LPt);
         End;
      End;
   Result := LList.ToArray;
Finally
   LList.Free;
   LRoot.Free;
   End;
End;

Function ChartReadDataSetPoints(aDataSet : TDataSet;
   Const aLabelField, aValueField, aColorField, aSubField : String) : TArray<TNeoChartPoint>;
Var
   LList   : TList<TNeoChartPoint>;
   LBM     : TBookmark;
   LLblFld : TField;
   LValFld : TField;
   LClrFld : TField;
   LSubFld : TField;
   LPt     : TNeoChartPoint;
Begin
Result := Nil;
If (aDataSet = Nil) Or (Not aDataSet.Active) Then Exit;
LLblFld := aDataSet.FindField(aLabelField);
LValFld := aDataSet.FindField(aValueField);
If (LLblFld = Nil) Or (LValFld = Nil) Then Exit;
LClrFld := Nil;
LSubFld := Nil;
If aColorField <> '' Then LClrFld := aDataSet.FindField(aColorField);
If aSubField <> '' Then LSubFld := aDataSet.FindField(aSubField);

LList := TList<TNeoChartPoint>.Create;
LBM   := aDataSet.GetBookmark;
aDataSet.DisableControls;
Try
   aDataSet.First;
   While Not aDataSet.Eof Do
      Begin
      LPt := TNeoChartPoint.Create(
         LLblFld.AsString,
         LValFld.AsFloat,
         TAlphaColors.Null,
         '');
      If LClrFld <> Nil Then
         LPt.Color := ChartHexToColor(LClrFld.AsString);
      If LSubFld <> Nil Then
         LPt.SubLabel := LSubFld.AsString;
      LList.Add(LPt);
      aDataSet.Next;
      End;
   Result := LList.ToArray;
Finally
   If aDataSet.BookmarkValid(LBM) Then
      aDataSet.GotoBookmark(LBM);
   aDataSet.FreeBookmark(LBM);
   aDataSet.EnableControls;
   LList.Free;
   End;
End;

End.
