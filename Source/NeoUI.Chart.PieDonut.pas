{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.PieDonut — Gráficos Pizza e Rosca 100% Skia GPU Nativo:
  Arco anelar real (transparente no centro para Dark Mode), proteção 360°,
  cores automáticas via NeoTheme.Colors.ColorList, KPI central, SliceGap,
  rótulos internos/externos com callouts, explode ao hover/seleção e legenda interativa.
*******************************************************************************}
Unit NeoUI.Chart.PieDonut;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   Data.DB,
   NeoUI.Interfaces,
   NeoUI.Chart.Types,
   NeoUI.Chart.Engine,
   NeoUI.Chart.Base;

Type
   TNeoPieDonutChart = Class;

   { Mini-DSL: Modo de Rótulos das Fatias }
   TNeoChartLabelPicker = Record
   Private
      FOwner : TNeoPieDonutChart;
   Public
      Class Function Make(aOwner : TNeoPieDonutChart) : TNeoChartLabelPicker; Static;
      Function None           : TNeoPieDonutChart;
      Function InsidePercent  : TNeoPieDonutChart;
      Function InsideValue    : TNeoPieDonutChart;
      Function OutsidePercent : TNeoPieDonutChart;
      Function OutsideValue   : TNeoPieDonutChart;
   End;

   TNeoPieSliceGeo = Record
      Index      : Integer;
      StartDeg   : Single;
      SweepDeg   : Single;
      MidDeg     : Single;
      OuterR     : Single;
      InnerR     : Single;
      Center     : TPointF;
      Color      : TAlphaColor;
      Percent    : Double;
   End;

   TNeoPieDonutChart = Class(TNeoChartBase)
   Private
      FMode           : TNeoChartRadialMode;
      FDonutRatio     : Single;
      FSliceGapDeg    : Single;
      FStartAngleDeg  : Single;
      FLabelMode      : TNeoChartLabelMode;
      FCenterValue    : String;
      FCenterSubLabel : String;
      FExplodeOnHover : Boolean;
      FValues         : TList<TNeoChartPoint>;
      FHidden         : TList<Boolean>;
      FSlices         : TList<TNeoPieSliceGeo>;
      FMorphingMode   : Boolean;
      FMorphFromRatio : Single;
      FMorphToRatio   : Single;
      Function TotalVisibleValue : Double;
      Function BuildParallelSlicePath(Const aCX, aCY, aOuterR, aInnerR,
         aStartDeg, aSweepDeg, aGapPx : Single) : ISkPath;
   Protected
      Procedure CollectLegendItems(aItems : TList<TNeoChartLegendItem>); Override;
      Procedure ToggleLegendItem(Const aIndex : Integer); Override;
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Override;
      Function  HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Mini-DSLs fluentes }
      Function Legend      : TNeoChartLegendPicker<TNeoPieDonutChart>;
      Function Tooltip     : TNeoChartTooltipPicker<TNeoPieDonutChart>;
      Function ValueFormat : TNeoChartFormatPicker<TNeoPieDonutChart>;
      Function Labels      : TNeoChartLabelPicker;

      { API Fluente }
      Function Title(Const aText : String) : TNeoPieDonutChart;
      Function Subtitle(Const aText : String) : TNeoPieDonutChart;
      Function Animate(Const aEnabled : Boolean) : TNeoPieDonutChart;
      Function Pie : TNeoPieDonutChart;
      Function Donut(Const aRatio : Single = 0.60) : TNeoPieDonutChart;
      Function DonutRatio(Const aRatio : Single) : TNeoPieDonutChart;
      Function SliceGap(Const aDegrees : Single) : TNeoPieDonutChart;
      Function StartAngle(Const aDegrees : Single) : TNeoPieDonutChart;
      Function CenterText(Const aMainValue : String; Const aSubLabel : String = '') : TNeoPieDonutChart;
      Function ExplodeOnHover(Const aEnabled : Boolean = True) : TNeoPieDonutChart;
      Function ClearData : TNeoPieDonutChart;
      Function Add(Const aLabel : String; Const aValue : Double;
         Const aColor : TAlphaColor = TAlphaColors.Null; Const aTagStr : String = '') : TNeoPieDonutChart;
      Function FromJson(Const aJsonText : String; Const aLabelField : String = 'label';
         Const aValueField : String = 'value'; Const aColorField : String = 'color') : TNeoPieDonutChart;
      Function FromDataSet(aDataSet : TDataSet; Const aLabelField, aValueField : String;
         Const aColorField : String = '') : TNeoPieDonutChart;
      Function OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoPieDonutChart;
      Function OnHover(Const aEvent : TNeoChartSelectEvent) : TNeoPieDonutChart;
      Function OnFormatValue(Const aEvent : TNeoChartFormatEvent) : TNeoPieDonutChart;
   End;

Implementation

Uses
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

{ TNeoChartLabelPicker }

Class Function TNeoChartLabelPicker.Make(aOwner : TNeoPieDonutChart) : TNeoChartLabelPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoChartLabelPicker.None : TNeoPieDonutChart;
Begin
FOwner.FLabelMode := TNeoChartLabelMode.None;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoChartLabelPicker.InsidePercent : TNeoPieDonutChart;
Begin
FOwner.FLabelMode := TNeoChartLabelMode.InsidePercent;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoChartLabelPicker.InsideValue : TNeoPieDonutChart;
Begin
FOwner.FLabelMode := TNeoChartLabelMode.InsideValue;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoChartLabelPicker.OutsidePercent : TNeoPieDonutChart;
Begin
FOwner.FLabelMode := TNeoChartLabelMode.OutsidePercent;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoChartLabelPicker.OutsideValue : TNeoPieDonutChart;
Begin
FOwner.FLabelMode := TNeoChartLabelMode.OutsideValue;
FOwner.InvalidateControl;
Result := FOwner;
End;

{ TNeoPieDonutChart }

Constructor TNeoPieDonutChart.Create;
Begin
Inherited Create;
FMode           := TNeoChartRadialMode.Donut;
FDonutRatio     := 0.60;
FSliceGapDeg    := 1.5;
FStartAngleDeg  := -90.0;
FLabelMode      := TNeoChartLabelMode.InsidePercent;
FCenterValue    := '';
FCenterSubLabel := '';
FExplodeOnHover := True;
FValues         := TList<TNeoChartPoint>.Create;
FHidden         := TList<Boolean>.Create;
FSlices         := TList<TNeoPieSliceGeo>.Create;
FMorphingMode   := False;
FMorphFromRatio := 0.60;
FMorphToRatio   := 0.60;
End;

Destructor TNeoPieDonutChart.Destroy;
Begin
FSlices.Free;
FHidden.Free;
FValues.Free;
Inherited Destroy;
End;

Function TNeoPieDonutChart.TotalVisibleValue : Double;
Var
   Li : Integer;
Begin
Result := 0;
For Li := 0 To FValues.Count - 1 Do
   If (Not FHidden[Li]) And (FValues[Li].Value > 0) Then
      Result := Result + FValues[Li].Value;
End;

Procedure TNeoPieDonutChart.CollectLegendItems(aItems : TList<TNeoChartLegendItem>);
Var
   Li    : Integer;
   LItem : TNeoChartLegendItem;
Begin
For Li := 0 To FValues.Count - 1 Do
   Begin
   LItem.Index   := Li;
   LItem.Caption := FValues[Li].LabelText;
   LItem.Color   := ResolveChartColor(Li, FValues[Li].Color);
   LItem.Hidden  := FHidden[Li];
   LItem.HitRect := TRectF.Empty;
   aItems.Add(LItem);
   End;
End;

Procedure TNeoPieDonutChart.ToggleLegendItem(Const aIndex : Integer);
Begin
If (aIndex >= 0) And (aIndex < FHidden.Count) Then
   Begin
   FHidden[aIndex] := Not FHidden[aIndex];
   MarkChartDirty(False);
   End;
End;

Function TNeoPieDonutChart.BuildParallelSlicePath(Const aCX, aCY, aOuterR, aInnerR,
   aStartDeg, aSweepDeg, aGapPx : Single) : ISkPath;
Var
   LHalfGap  : Single;
   LOutInset : Single;
   LInInset  : Single;
   LOutStart : Single;
   LOutSweep : Single;
   LInStart  : Single;
   LInSweep  : Single;
   LInEndRad : Single;
   LMidRad   : Single;
   LSinHalf  : Single;
   LApexR    : Single;
   LOutRect  : TRectF;
   LInRect   : TRectF;
   LBld      : ISkPathBuilder;
Begin
If (aGapPx <= 0.05) Or (aSweepDeg >= 359.5) Or (aOuterR <= 2.0) Then
   Exit(BuildAnnularArcPath(aCX, aCY, aOuterR, aInnerR, aStartDeg, aSweepDeg, FPathBuilder));

LHalfGap  := aGapPx * 0.5;
LOutInset := RadToDeg(ArcSin(EnsureRange(LHalfGap / aOuterR, 0.0, 0.95)));
LOutInset := Min(LOutInset, aSweepDeg * 0.46);
LOutStart := aStartDeg + LOutInset;
LOutSweep := Max(0.2, aSweepDeg - (LOutInset * 2.0));
LOutRect  := RectF(aCX - aOuterR, aCY - aOuterR, aCX + aOuterR, aCY + aOuterR);

LBld := FPathBuilder;
LBld.AddArc(LOutRect, LOutStart, LOutSweep);

If aInnerR > 1.5 Then
   Begin
   LInInset := RadToDeg(ArcSin(EnsureRange(LHalfGap / aInnerR, 0.0, 0.95)));
   LInInset := Min(LInInset, aSweepDeg * 0.46);
   LInStart := aStartDeg + LInInset;
   LInSweep := Max(0.2, aSweepDeg - (LInInset * 2.0));
   LInRect  := RectF(aCX - aInnerR, aCY - aInnerR, aCX + aInnerR, aCY + aInnerR);
   LInEndRad := DegToRad(LInStart + LInSweep);
   LBld.LineTo(aCX + Cos(LInEndRad) * aInnerR, aCY + Sin(LInEndRad) * aInnerR);
   LBld.ArcTo(LInRect, LInStart + LInSweep, -LInSweep, False);
   LBld.Close;
   End
Else
   Begin
   LMidRad  := DegToRad(aStartDeg + aSweepDeg * 0.5);
   LSinHalf := Sin(DegToRad(aSweepDeg * 0.5));
   If LSinHalf > 0.05 Then
      LApexR := Min(aOuterR * 0.85, LHalfGap / LSinHalf)
   Else
      LApexR := 0.0;
   LBld.LineTo(aCX + Cos(LMidRad) * LApexR, aCY + Sin(LMidRad) * LApexR);
   LBld.Close;
   End;

Result := LBld.Detach;
End;

Procedure TNeoPieDonutChart.PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LTotal       : Double;
   LCX, LCY     : Single;
   LOuterR      : Single;
   LInnerR      : Single;
   LCurRatio    : Single;
   LSweepAnim   : Single;
   LStart       : Single;
   LSweep       : Single;
   LGapPx       : Single;
   LVisCount    : Integer;
   Li           : Integer;
   LGeo         : TNeoPieSliceGeo;
   LPaint       : ISkPaint;
   LLinePaint   : ISkPaint;
   LTxtPaint    : ISkPaint;
   LFont        : ISkFont;
   LBigFont     : ISkFont;
   LSubFont     : ISkFont;
   LOffset      : Single;
   LMidRad      : Single;
   LDx, LDy     : Single;
   LPath        : ISkPath;
   LIsHot       : Boolean;
   LLbl         : String;
   LRText       : Single;
   LPx, LPy     : Single;
   LPx2, LPy2   : Single;
   LTextW       : Single;
   LCenterAlpha : Byte;
   LIsNeu       : Boolean;
   LBasinR      : Single;
   LDialR       : Single;
   LSlicePaths  : TArray<ISkPath>;
   LSliceColors : TArray<TAlphaColor>;
   LSliceDx     : TArray<Single>;
   LSliceDy     : TArray<Single>;
   Lj           : Integer;
Begin
FSlices.Clear;
LTotal := TotalVisibleValue;
If LTotal <= 0 Then Exit;

LIsNeu    := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
LVisCount := 0;
For Li := 0 To FValues.Count - 1 Do
   If (Not FHidden[Li]) And (FValues[Li].Value > 0) Then
      Inc(LVisCount);

LCX := aPlotRect.Left + aPlotRect.Width * 0.5;
LCY := aPlotRect.Top + aPlotRect.Height * 0.5;

If (FLabelMode = TNeoChartLabelMode.OutsidePercent) Or (FLabelMode = TNeoChartLabelMode.OutsideValue) Then
   LOuterR := Min(aPlotRect.Width, aPlotRect.Height) * 0.34
Else
   LOuterR := Min(aPlotRect.Width, aPlotRect.Height) * 0.44;
LOuterR := Max(12, LOuterR);

If FMorphingMode Then
   Begin
   LSweepAnim := 1.0;
   LCurRatio  := FMorphFromRatio + (FMorphToRatio - FMorphFromRatio) * aAnim;
   LInnerR    := LOuterR * EnsureRange(LCurRatio, 0.0, 0.85);
   If aAnim >= 0.999 Then
      FMorphingMode := False;
   End
Else
   Begin
   LSweepAnim := aAnim;
   If FMode = TNeoChartRadialMode.Donut Then
      LInnerR := LOuterR * EnsureRange(FDonutRatio, 0.25, 0.85)
   Else
      LInnerR := 0;
   End;

If LVisCount > 1 Then LGapPx := FSliceGapDeg Else LGapPx := 0;

FFillPaint.Shader        := Nil;
FFillPaint.ImageFilter   := Nil;
FStrokePaint.PathEffect  := Nil;
FStrokePaint.StrokeWidth := 1.2;
LFont                    := MakeFont(10.5, True);

LStart := FStartAngleDeg;
If LIsNeu Then
   Begin
   { 1. Bacia circular escavada (sulco profundo onde moram as fatias 3D) }
   LBasinR := LOuterR + 4.5;
   TNeoNeu.DrawInsetRect(aCanvas,
      RectF(LCX - LBasinR, LCY - LBasinR, LCX + LBasinR, LCY + LBasinR),
      LBasinR, TNeoNeuDepth.ndDeep);

   SetLength(LSlicePaths, LVisCount);
   SetLength(LSliceColors, LVisCount);
   SetLength(LSliceDx, LVisCount);
   SetLength(LSliceDy, LVisCount);
   Lj := 0;

   For Li := 0 To FValues.Count - 1 Do
      Begin
      If FHidden[Li] Or (FValues[Li].Value <= 0) Then Continue;
      LSweep := (FValues[Li].Value / LTotal) * 360.0 * LSweepAnim;
      If LSweep <= 0.05 Then Continue;

      LGeo.Index    := Li;
      LGeo.StartDeg := LStart;
      LGeo.SweepDeg := LSweep;
      LGeo.MidDeg   := LStart + (LSweep * 0.5);
      LGeo.OuterR   := LOuterR;
      LGeo.InnerR   := LInnerR;
      LGeo.Center   := TPointF.Create(LCX, LCY);
      LGeo.Color    := ResolveChartColor(Li, FValues[Li].Color);
      LGeo.Percent  := (FValues[Li].Value / LTotal) * 100.0;
      FSlices.Add(LGeo);

      LIsHot := (HoverHit.Valid And (HoverHit.PointIndex = Li)) Or
                (SelectedHit.Valid And (SelectedHit.PointIndex = Li));

      LMidRad := DegToRad(LGeo.MidDeg);
      If FExplodeOnHover And LIsHot Then
         LOffset := 7.0
      Else
         LOffset := 0.0;

      LDx := Cos(LMidRad) * LOffset;
      LDy := Sin(LMidRad) * LOffset;

      LSlicePaths[Lj] := BuildParallelSlicePath(LCX + LDx, LCY + LDy, LOuterR, LInnerR, LStart, LSweep, LGapPx);
      If LIsHot Then
         LSliceColors[Lj] := ChartBlendColor(LGeo.Color, $FFFFFFFF, 0.14)
      Else
         LSliceColors[Lj] := LGeo.Color;
      LSliceDx[Lj] := LDx;
      LSliceDy[Lj] := LDy;
      Inc(Lj);

      LStart := LStart + LSweep;
      End;

   { Passe 1: sombras externas de todas as fatias dentro da bacia }
   For Li := 0 To Lj - 1 Do
      TNeoNeu.DrawRaisedShapeShadowsOnly(aCanvas, LSlicePaths[Li], TNeoNeuDepth.ndNormal);

   { Passe 2: corpos 3D convexos + chanfro especular + rótulos }
   For Li := 0 To Lj - 1 Do
      Begin
      LGeo    := FSlices[Li];
      LMidRad := DegToRad(LGeo.MidDeg);
      LDx     := LSliceDx[Li];
      LDy     := LSliceDy[Li];

      TNeoNeu.DrawRaisedShapeSurfaceOnly(aCanvas, LSlicePaths[Li], LSliceColors[Li]);

      If (LSweepAnim > 0.8) And (FLabelMode <> TNeoChartLabelMode.None) And (LGeo.Percent >= 4.0) Then
         Begin
         Case FLabelMode Of
            TNeoChartLabelMode.InsidePercent, TNeoChartLabelMode.OutsidePercent:
               LLbl := Format('%.0f%%', [LGeo.Percent]);
            TNeoChartLabelMode.InsideValue, TNeoChartLabelMode.OutsideValue:
               LLbl := FormatValue(FValues[LGeo.Index].Value);
         Else
            LLbl := '';
            End;

         If (FLabelMode = TNeoChartLabelMode.InsidePercent) Or (FLabelMode = TNeoChartLabelMode.InsideValue) Then
            Begin
            If LInnerR > 0 Then
               LRText := (LOuterR + LInnerR) * 0.5
            Else
               LRText := LOuterR * 0.62;
            LPx := LCX + LDx + Cos(LMidRad) * LRText;
            LPy := LCY + LDy + Sin(LMidRad) * LRText;
            If ChartIsDarkColor(LGeo.Color) Then
               FTextPaint.Color := $FFFFFFFF
            Else
               FTextPaint.Color := $FF111827;
            aCanvas.DrawSimpleText(LLbl, LPx - LFont.MeasureText(LLbl) * 0.5, LPy + 4, LFont, FTextPaint);
            End
         Else
            Begin
            LPx  := LCX + LDx + Cos(LMidRad) * (LOuterR + 7);
            LPy  := LCY + LDy + Sin(LMidRad) * (LOuterR + 7);
            LPx2 := LCX + LDx + Cos(LMidRad) * (LOuterR + 20);
            LPy2 := LCY + LDy + Sin(LMidRad) * (LOuterR + 20);
            FStrokePaint.Color := ChartWithAlpha(LGeo.Color, 180);
            aCanvas.DrawLine(LPx, LPy, LPx2, LPy2, FStrokePaint);
            FTextPaint.Color := ThemeTextColor;
            LTextW := LFont.MeasureText(LLbl);
            If Cos(LMidRad) >= 0 Then
               aCanvas.DrawSimpleText(LLbl, LPx2 + 4, LPy2 + 4, LFont, FTextPaint)
            Else
               aCanvas.DrawSimpleText(LLbl, LPx2 - LTextW - 4, LPy2 + 4, LFont, FTextPaint);
            End;
         End;
      End;

   { 3. Mostrador central circular elevado (acompanha suavemente o morphing Donut <-> Pizza) }
   If LInnerR > 6.0 Then
      Begin
      LDialR := Max(4.0, LInnerR - 3.5);
      TNeoNeu.DrawRaisedRect(aCanvas,
         RectF(LCX - LDialR, LCY - LDialR, LCX + LDialR, LCY + LDialR),
         LDialR, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsConvex);
      End;
   End
Else
   Begin
   For Li := 0 To FValues.Count - 1 Do
      Begin
      If FHidden[Li] Or (FValues[Li].Value <= 0) Then Continue;
      LSweep := (FValues[Li].Value / LTotal) * 360.0 * LSweepAnim;
      If LSweep <= 0.05 Then Continue;

      LGeo.Index    := Li;
      LGeo.StartDeg := LStart;
      LGeo.SweepDeg := LSweep;
      LGeo.MidDeg   := LStart + (LSweep * 0.5);
      LGeo.OuterR   := LOuterR;
      LGeo.InnerR   := LInnerR;
      LGeo.Center   := TPointF.Create(LCX, LCY);
      LGeo.Color    := ResolveChartColor(Li, FValues[Li].Color);
      LGeo.Percent  := (FValues[Li].Value / LTotal) * 100.0;
      FSlices.Add(LGeo);

      LIsHot := (HoverHit.Valid And (HoverHit.PointIndex = Li)) Or
                (SelectedHit.Valid And (SelectedHit.PointIndex = Li));

      LMidRad := DegToRad(LGeo.MidDeg);
      If FExplodeOnHover And LIsHot Then
         LOffset := 7.0
      Else
         LOffset := 0.0;

      LDx := Cos(LMidRad) * LOffset;
      LDy := Sin(LMidRad) * LOffset;

      LPath := BuildParallelSlicePath(LCX + LDx, LCY + LDy, LOuterR, LInnerR, LStart, LSweep, LGapPx);
      If LIsHot Then
         FFillPaint.Color := ChartBlendColor(LGeo.Color, $FFFFFFFF, 0.14)
      Else
         FFillPaint.Color := LGeo.Color;
      aCanvas.DrawPath(LPath, FFillPaint);

      { Rótulos internos ou externos com callout }
      If (LSweepAnim > 0.8) And (FLabelMode <> TNeoChartLabelMode.None) And (LGeo.Percent >= 4.0) Then
         Begin
         Case FLabelMode Of
            TNeoChartLabelMode.InsidePercent, TNeoChartLabelMode.OutsidePercent:
               LLbl := Format('%.0f%%', [LGeo.Percent]);
            TNeoChartLabelMode.InsideValue, TNeoChartLabelMode.OutsideValue:
               LLbl := FormatValue(FValues[Li].Value);
         Else
            LLbl := '';
            End;

         If (FLabelMode = TNeoChartLabelMode.InsidePercent) Or (FLabelMode = TNeoChartLabelMode.InsideValue) Then
            Begin
            If LInnerR > 0 Then
               LRText := (LOuterR + LInnerR) * 0.5
            Else
               LRText := LOuterR * 0.62;
            LPx := LCX + LDx + Cos(LMidRad) * LRText;
            LPy := LCY + LDy + Sin(LMidRad) * LRText;
            If ChartIsDarkColor(LGeo.Color) Then
               FTextPaint.Color := $FFFFFFFF
            Else
               FTextPaint.Color := $FF111827;
            aCanvas.DrawSimpleText(LLbl, LPx - LFont.MeasureText(LLbl) * 0.5, LPy + 4, LFont, FTextPaint);
            End
         Else
            Begin
            LPx  := LCX + LDx + Cos(LMidRad) * (LOuterR + 4);
            LPy  := LCY + LDy + Sin(LMidRad) * (LOuterR + 4);
            LPx2 := LCX + LDx + Cos(LMidRad) * (LOuterR + 18);
            LPy2 := LCY + LDy + Sin(LMidRad) * (LOuterR + 18);
            FStrokePaint.Color := ChartWithAlpha(LGeo.Color, 180);
            aCanvas.DrawLine(LPx, LPy, LPx2, LPy2, FStrokePaint);
            FTextPaint.Color := ThemeTextColor;
            LTextW := LFont.MeasureText(LLbl);
            If Cos(LMidRad) >= 0 Then
               aCanvas.DrawSimpleText(LLbl, LPx2 + 4, LPy2 + 4, LFont, FTextPaint)
            Else
               aCanvas.DrawSimpleText(LLbl, LPx2 - LTextW - 4, LPy2 + 4, LFont, FTextPaint);
            End;
         End;

      LStart := LStart + LSweep;
      End;
   End;

{ KPI Central no modo Donut (com fade suave durante morphing Donut <-> Pizza) }
If (LInnerR > 24) And ((FCenterValue <> '') Or (FCenterSubLabel <> '')) Then
   Begin
   LCenterAlpha := Round(EnsureRange((LInnerR - 24.0) / Max(1.0, LOuterR * 0.22), 0.0, 1.0) * 255.0);
   LBigFont     := MakeFont(Min(24, LInnerR * 0.42), True);
   LSubFont     := MakeFont(Min(12, LInnerR * 0.22), False);
   If FCenterValue <> '' Then
      Begin
      FTextPaint.Color := ChartWithAlpha(ThemeTextColor, LCenterAlpha);
      LTextW := LBigFont.MeasureText(FCenterValue);
      If FCenterSubLabel <> '' Then
         aCanvas.DrawSimpleText(FCenterValue, LCX - LTextW * 0.5, LCY + 2, LBigFont, FTextPaint)
      Else
         aCanvas.DrawSimpleText(FCenterValue, LCX - LTextW * 0.5, LCY + LBigFont.Size * 0.35, LBigFont, FTextPaint);
      End;
   If FCenterSubLabel <> '' Then
      Begin
      FTextPaint.Color := ChartWithAlpha(ThemeMutedTextColor, LCenterAlpha);
      LTextW := LSubFont.MeasureText(FCenterSubLabel);
      aCanvas.DrawSimpleText(FCenterSubLabel, LCX - LTextW * 0.5, LCY + 18, LSubFont, FTextPaint);
      End;
   End;
End;

Function TNeoPieDonutChart.HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit;
Var
   Li      : Integer;
   LGeo    : TNeoPieSliceGeo;
   LDist   : Single;
   LAng    : Single;
   LRel    : Single;
   LMidRad : Single;
   LPt     : TNeoChartPoint;
Begin
Result := TNeoChartHit.Empty;
If FSlices.Count = 0 Then Exit;

For Li := 0 To FSlices.Count - 1 Do
   Begin
   LGeo  := FSlices[Li];
   LDist := Hypot(aPt.X - LGeo.Center.X, aPt.Y - LGeo.Center.Y);
   If (LDist > LGeo.OuterR + 4) Or (LDist < LGeo.InnerR) Then Continue;

   LAng := RadToDeg(ArcTan2(aPt.Y - LGeo.Center.Y, aPt.X - LGeo.Center.X));
   LRel := LAng - LGeo.StartDeg;
   While LRel < 0 Do LRel := LRel + 360.0;
   While LRel >= 360.0 Do LRel := LRel - 360.0;

   If LRel <= LGeo.SweepDeg Then
      Begin
      LPt                   := FValues[LGeo.Index];
      LMidRad               := DegToRad(LGeo.MidDeg);
      Result.Valid          := True;
      Result.SeriesIndex    := 0;
      Result.PointIndex     := LGeo.Index;
      Result.LabelText      := LPt.LabelText;
      Result.Value          := LPt.Value;
      Result.FormattedValue := FormatValue(LPt.Value);
      Result.Percent        := LGeo.Percent;
      Result.Color          := LGeo.Color;
      Result.TagStr         := LPt.TagStr;
      Result.AnchorPoint    := TPointF.Create(
         LGeo.Center.X + Cos(LMidRad) * ((LGeo.OuterR + LGeo.InnerR) * 0.5),
         LGeo.Center.Y + Sin(LMidRad) * ((LGeo.OuterR + LGeo.InnerR) * 0.5));
      Exit;
      End;
   End;
End;

{ Mini-DSLs & Fluente }

Function TNeoPieDonutChart.Legend : TNeoChartLegendPicker<TNeoPieDonutChart>;
Begin
Result := TNeoChartLegendPicker<TNeoPieDonutChart>.Make(Self);
End;

Function TNeoPieDonutChart.Tooltip : TNeoChartTooltipPicker<TNeoPieDonutChart>;
Begin
Result := TNeoChartTooltipPicker<TNeoPieDonutChart>.Make(Self);
End;

Function TNeoPieDonutChart.ValueFormat : TNeoChartFormatPicker<TNeoPieDonutChart>;
Begin
Result := TNeoChartFormatPicker<TNeoPieDonutChart>.Make(Self);
End;

Function TNeoPieDonutChart.Labels : TNeoChartLabelPicker;
Begin
Result := TNeoChartLabelPicker.Make(Self);
End;

Function TNeoPieDonutChart.Title(Const aText : String) : TNeoPieDonutChart;
Begin
Inherited Title(aText);
Result := Self;
End;

Function TNeoPieDonutChart.Subtitle(Const aText : String) : TNeoPieDonutChart;
Begin
Inherited Subtitle(aText);
Result := Self;
End;

Function TNeoPieDonutChart.Animate(Const aEnabled : Boolean) : TNeoPieDonutChart;
Begin
Inherited Animate(aEnabled);
Result := Self;
End;

Function TNeoPieDonutChart.Pie : TNeoPieDonutChart;
Begin
If (FMode <> TNeoChartRadialMode.Pie) And (FValues.Count > 0) Then
   Begin
   FMorphFromRatio := FDonutRatio;
   FMorphToRatio   := 0.0;
   FMorphingMode   := True;
   FMode           := TNeoChartRadialMode.Pie;
   StartAnimation;
   End
Else
   Begin
   FMorphingMode := False;
   FMode         := TNeoChartRadialMode.Pie;
   InvalidateControl;
   End;
Result := Self;
End;

Function TNeoPieDonutChart.Donut(Const aRatio : Single) : TNeoPieDonutChart;
Var
   LNewRatio : Single;
Begin
LNewRatio := EnsureRange(aRatio, 0.25, 0.85);
If ((FMode <> TNeoChartRadialMode.Donut) Or (Abs(FDonutRatio - LNewRatio) > 0.01)) And (FValues.Count > 0) Then
   Begin
   If FMode = TNeoChartRadialMode.Pie Then
      FMorphFromRatio := 0.0
   Else
      FMorphFromRatio := FDonutRatio;
   FMorphToRatio := LNewRatio;
   FMorphingMode := True;
   FMode         := TNeoChartRadialMode.Donut;
   FDonutRatio   := LNewRatio;
   StartAnimation;
   End
Else
   Begin
   FMorphingMode := False;
   FMode         := TNeoChartRadialMode.Donut;
   FDonutRatio   := LNewRatio;
   InvalidateControl;
   End;
Result := Self;
End;

Function TNeoPieDonutChart.DonutRatio(Const aRatio : Single) : TNeoPieDonutChart;
Begin
FDonutRatio := EnsureRange(aRatio, 0.25, 0.85);
InvalidateControl;
Result := Self;
End;

Function TNeoPieDonutChart.SliceGap(Const aDegrees : Single) : TNeoPieDonutChart;
Begin
FSliceGapDeg := EnsureRange(aDegrees, 0.0, 12.0);
InvalidateControl;
Result := Self;
End;

Function TNeoPieDonutChart.StartAngle(Const aDegrees : Single) : TNeoPieDonutChart;
Begin
FStartAngleDeg := aDegrees;
InvalidateControl;
Result := Self;
End;

Function TNeoPieDonutChart.CenterText(Const aMainValue, aSubLabel : String) : TNeoPieDonutChart;
Begin
FCenterValue    := aMainValue;
FCenterSubLabel := aSubLabel;
InvalidateControl;
Result := Self;
End;

Function TNeoPieDonutChart.ExplodeOnHover(Const aEnabled : Boolean) : TNeoPieDonutChart;
Begin
FExplodeOnHover := aEnabled;
Result := Self;
End;

Function TNeoPieDonutChart.ClearData : TNeoPieDonutChart;
Begin
FValues.Clear;
FHidden.Clear;
FSlices.Clear;
OnChartDataChanged;
Result := Self;
End;

Function TNeoPieDonutChart.Add(Const aLabel : String; Const aValue : Double;
   Const aColor : TAlphaColor; Const aTagStr : String) : TNeoPieDonutChart;
Begin
FValues.Add(TNeoChartPoint.Create(aLabel, aValue, aColor, '', aTagStr));
FHidden.Add(False);
OnChartDataChanged;
Result := Self;
End;

Function TNeoPieDonutChart.FromJson(Const aJsonText, aLabelField, aValueField, aColorField : String) : TNeoPieDonutChart;
Var
   LPts : TArray<TNeoChartPoint>;
   LPt  : TNeoChartPoint;
Begin
FValues.Clear;
FHidden.Clear;
LPts := ChartParseJsonPoints(aJsonText, aLabelField, aValueField, aColorField);
For LPt In LPts Do
   Begin
   FValues.Add(LPt);
   FHidden.Add(False);
   End;
OnChartDataChanged;
Result := Self;
End;

Function TNeoPieDonutChart.FromDataSet(aDataSet : TDataSet; Const aLabelField, aValueField, aColorField : String) : TNeoPieDonutChart;
Var
   LPts : TArray<TNeoChartPoint>;
   LPt  : TNeoChartPoint;
Begin
FValues.Clear;
FHidden.Clear;
LPts := ChartReadDataSetPoints(aDataSet, aLabelField, aValueField, aColorField);
For LPt In LPts Do
   Begin
   FValues.Add(LPt);
   FHidden.Add(False);
   End;
OnChartDataChanged;
Result := Self;
End;

Function TNeoPieDonutChart.OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoPieDonutChart;
Begin
Inherited OnSelect(aEvent);
Result := Self;
End;

Function TNeoPieDonutChart.OnHover(Const aEvent : TNeoChartSelectEvent) : TNeoPieDonutChart;
Begin
Inherited OnHover(aEvent);
Result := Self;
End;

Function TNeoPieDonutChart.OnFormatValue(Const aEvent : TNeoChartFormatEvent) : TNeoPieDonutChart;
Begin
Inherited OnFormatValue(aEvent);
Result := Self;
End;

End.
