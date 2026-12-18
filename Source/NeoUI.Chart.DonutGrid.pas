{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.DonutGrid — Grade Responsiva de Mini-Roscas KPI (Skia Nativo):
  Arcos Skia reais com proteção 100% (360°), tema Light/Dark automático,
  cores via NeoTheme.Colors.ColorList, hover, tooltip e OnSelect.
*******************************************************************************}
Unit NeoUI.Chart.DonutGrid;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.Chart.Types,
   NeoUI.Chart.Engine,
   NeoUI.Chart.Base;

Type
   TNeoChartDonutGrid = Class(TNeoChartBase)
   Private
      FValues    : TList<TNeoChartPoint>;
      FCols      : Integer;
      FMaxValue  : Double;
      FArcWidth  : Single;
      FGap       : Single;
      FHitCache  : TList<TNeoChartHit>;
   Protected
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Override;
      Function  HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Mini-DSLs & Fluente }
      Function Tooltip     : TNeoChartTooltipPicker<TNeoChartDonutGrid>;
      Function ValueFormat : TNeoChartFormatPicker<TNeoChartDonutGrid>;
      Function Title(Const aText : String) : TNeoChartDonutGrid;
      Function Subtitle(Const aText : String) : TNeoChartDonutGrid;
      Function Animate(Const aEnabled : Boolean) : TNeoChartDonutGrid;
      Function Cols(Const aCount : Integer) : TNeoChartDonutGrid;
      Function MaxValue(Const aMax : Double) : TNeoChartDonutGrid;
      Function ArcWidth(Const aWidth : Single) : TNeoChartDonutGrid;
      Function ClearData : TNeoChartDonutGrid;
      Function Add(Const aLabel : String; Const aValue : Double;
         Const aColor : TAlphaColor = TAlphaColors.Null) : TNeoChartDonutGrid;
      Function OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartDonutGrid;
   End;

Implementation

Uses
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

Constructor TNeoChartDonutGrid.Create;
Begin
Inherited Create;
SetLegendPosInternal(TNeoChartLegendPos.None);
SetValueFormatInternal(TNeoChartValueFormat.Percent);
FValues   := TList<TNeoChartPoint>.Create;
FHitCache := TList<TNeoChartHit>.Create;
FCols     := 3;
FMaxValue := 100.0;
FArcWidth := 9.0;
FGap      := 12.0;
End;

Destructor TNeoChartDonutGrid.Destroy;
Begin
FHitCache.Free;
FValues.Free;
Inherited Destroy;
End;

Procedure TNeoChartDonutGrid.PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LCount     : Integer;
   LEffCols   : Integer;
   LRows      : Integer;
   LSlotW     : Single;
   LRowH      : Single;
   Li         : Integer;
   LCol, LRow : Integer;
   LX, LY     : Single;
   LCX, LCY   : Single;
   LRadius    : Single;
   LArcRect   : TRectF;
   LPt        : TNeoChartPoint;
   LClr       : TAlphaColor;
   LRatio     : Single;
   LSweep     : Single;
   LTrackP    : ISkPaint;
   LArcP      : ISkPaint;
   LTxtP      : ISkPaint;
   LValFont   : ISkFont;
   LLblFont   : ISkFont;
   LValStr    : String;
   LIsHot       : Boolean;
   LBld         : ISkPathBuilder;
   LHit         : TNeoChartHit;
   LIsNeu       : Boolean;
   LGrooveThick : Single;
   LOuterR      : Single;
   LInnerR      : Single;
   LOuterRect   : TRectF;
   LInnerRect   : TRectF;
   LTubeThick   : Single;
   LDrawClr     : TAlphaColor;
Begin
FHitCache.Clear;
LCount := FValues.Count;
If LCount = 0 Then Exit;

LIsNeu   := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
LEffCols := Max(1, FCols);
LRows    := Ceil(LCount / LEffCols);
LSlotW   := Max(44, (aPlotRect.Width - (LEffCols - 1) * FGap) / LEffCols);
LRowH    := Max(76, (aPlotRect.Height - (LRows - 1) * FGap) / Max(1, LRows));

FGridPaint.StrokeWidth   := FArcWidth;
FGridPaint.Color         := ThemeTrackColor;
FStrokePaint.PathEffect  := Nil;
FStrokePaint.StrokeCap   := TSkStrokeCap.Round;

LLblFont := MakeFont(11, False);

For Li := 0 To LCount - 1 Do
   Begin
   LPt    := FValues[Li];
   LCol   := Li Mod LEffCols;
   LRow   := Li Div LEffCols;
   LX     := aPlotRect.Left + LCol * (LSlotW + FGap);
   LY     := aPlotRect.Top + LRow * (LRowH + FGap);
   If LY + LRowH > aPlotRect.Bottom + 6 Then Break;

   LRadius := Max(14, Min(LSlotW, LRowH - 22) * 0.42 - (FArcWidth * 0.5));
   LCX     := LX + LSlotW * 0.5;
   LCY     := LY + LRadius + FArcWidth * 0.5 + 4;
   LArcRect := RectF(LCX - LRadius, LCY - LRadius, LCX + LRadius, LCY + LRadius);

   LClr   := ResolveChartColor(Li, LPt.Color);
   LRatio := EnsureRange(LPt.Value / Max(1e-6, FMaxValue), 0.0, 1.0) * aAnim;
   LSweep := LRatio * 360.0;
   LIsHot := HoverHit.Valid And (HoverHit.PointIndex = Li);

   If LIsNeu Then
      Begin
      LGrooveThick := Max(13.0, FArcWidth + 4.0);
      LOuterR      := LRadius + LGrooveThick * 0.5;
      LInnerR      := Max(8.0, LRadius - LGrooveThick * 0.5);
      LOuterRect   := RectF(LCX - LOuterR, LCY - LOuterR, LCX + LOuterR, LCY + LOuterR);
      LInnerRect   := RectF(LCX - LInnerR, LCY - LInnerR, LCX + LInnerR, LCY + LInnerR);

      { 1. Bacia circular escavada (canaleta externa profunda) }
      TNeoNeu.DrawInsetRect(aCanvas, LOuterRect, LOuterR, TNeoNeuDepth.ndDeep);

      { 2. Tubo cilíndrico 3D colorido correndo dentro da canaleta }
      If LSweep > 0.2 Then
         Begin
         LTubeThick := Max(6.0, LGrooveThick - 4.0);
         If LIsHot Then
            Begin
            LTubeThick := LTubeThick + 1.5;
            LDrawClr   := ChartBlendColor(LClr, $FFFFFFFF, 0.14);
            End
         Else
            LDrawClr := LClr;

         LBld := TSkPathBuilder.Create;
         If LSweep >= 359.5 Then
            LBld.AddCircle(LCX, LCY, LRadius)
         Else
            LBld.AddArc(LArcRect, -90.0, LSweep);
         TNeoNeu.DrawRaisedAccentPath(aCanvas, LBld.Snapshot, LTubeThick, LDrawClr);
         End;

      { 3. Mostrador circular central elevado (isola a canaleta e dá apoio ao texto) }
      If LInnerR >= 10.0 Then
         TNeoNeu.DrawRaisedRect(aCanvas, LInnerRect, LInnerR, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsConvex);
      End
   Else
      Begin
      aCanvas.DrawCircle(LCX, LCY, LRadius, FGridPaint);

      If LSweep > 0.2 Then
         Begin
         If LIsHot Then
            Begin
            FStrokePaint.StrokeWidth := FArcWidth + 2.5;
            FStrokePaint.Color       := ChartBlendColor(LClr, $FFFFFFFF, 0.14);
            End
         Else
            Begin
            FStrokePaint.StrokeWidth := FArcWidth;
            FStrokePaint.Color       := LClr;
            End;
         If LSweep >= 359.5 Then
            aCanvas.DrawCircle(LCX, LCY, LRadius, FStrokePaint)
         Else
            aCanvas.DrawArc(LArcRect, -90.0, LSweep, False, FStrokePaint);
         End;
      End;

   LValFont         := MakeFont(Min(15, LRadius * 0.48), True);
   LValStr          := FormatValue(LPt.Value);
   FTextPaint.Color := ThemeTextColor;
   aCanvas.DrawSimpleText(LValStr, LCX - LValFont.MeasureText(LValStr) * 0.5,
      LCY + LValFont.Size * 0.35, LValFont, FTextPaint);

   FTextPaint.Color := ThemeMutedTextColor;
   Var LLblW : Single := LLblFont.MeasureText(LPt.LabelText);
   If LLblW <= LSlotW - 4 Then
      aCanvas.DrawSimpleText(LPt.LabelText, LCX - LLblW * 0.5, LCY + LRadius + FArcWidth * 0.5 + 16, LLblFont, FTextPaint)
   Else
      DrawTextEllipsis(aCanvas, LPt.LabelText, LX + 2, LCY + LRadius + FArcWidth * 0.5 + 16, LSlotW - 4, LLblFont, FTextPaint);

   LHit                := TNeoChartHit.Empty;
   LHit.Valid          := True;
   LHit.SeriesIndex    := 0;
   LHit.PointIndex     := Li;
   LHit.LabelText      := LPt.LabelText;
   LHit.Value          := LPt.Value;
   LHit.FormattedValue := LValStr;
   LHit.Color          := LClr;
   LHit.Bounds         := RectF(LX, LY, LX + LSlotW, LY + LRowH);
   LHit.AnchorPoint    := TPointF.Create(LCX, LCY - LRadius);
   LHit.TagStr         := LPt.TagStr;
   FHitCache.Add(LHit);
   End;
End;

Function TNeoChartDonutGrid.HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit;
Var
   Li : Integer;
Begin
Result := TNeoChartHit.Empty;
For Li := 0 To FHitCache.Count - 1 Do
   If FHitCache[Li].Bounds.Contains(aPt) Then
      Exit(FHitCache[Li]);
End;

{ Fluente }

Function TNeoChartDonutGrid.Tooltip : TNeoChartTooltipPicker<TNeoChartDonutGrid>;
Begin
Result := TNeoChartTooltipPicker<TNeoChartDonutGrid>.Make(Self);
End;

Function TNeoChartDonutGrid.ValueFormat : TNeoChartFormatPicker<TNeoChartDonutGrid>;
Begin
Result := TNeoChartFormatPicker<TNeoChartDonutGrid>.Make(Self);
End;

Function TNeoChartDonutGrid.Title(Const aText : String) : TNeoChartDonutGrid;
Begin
Inherited Title(aText);
Result := Self;
End;

Function TNeoChartDonutGrid.Subtitle(Const aText : String) : TNeoChartDonutGrid;
Begin
Inherited Subtitle(aText);
Result := Self;
End;

Function TNeoChartDonutGrid.Animate(Const aEnabled : Boolean) : TNeoChartDonutGrid;
Begin
Inherited Animate(aEnabled);
Result := Self;
End;

Function TNeoChartDonutGrid.Cols(Const aCount : Integer) : TNeoChartDonutGrid;
Begin
FCols := Max(1, aCount);
InvalidateControl;
Result := Self;
End;

Function TNeoChartDonutGrid.MaxValue(Const aMax : Double) : TNeoChartDonutGrid;
Begin
FMaxValue := Max(1e-6, aMax);
InvalidateControl;
Result := Self;
End;

Function TNeoChartDonutGrid.ArcWidth(Const aWidth : Single) : TNeoChartDonutGrid;
Begin
FArcWidth := EnsureRange(aWidth, 3, 24);
InvalidateControl;
Result := Self;
End;

Function TNeoChartDonutGrid.ClearData : TNeoChartDonutGrid;
Begin
FValues.Clear;
FHitCache.Clear;
OnChartDataChanged;
Result := Self;
End;

Function TNeoChartDonutGrid.Add(Const aLabel : String; Const aValue : Double;
   Const aColor : TAlphaColor) : TNeoChartDonutGrid;
Begin
FValues.Add(TNeoChartPoint.Create(aLabel, aValue, aColor));
OnChartDataChanged;
Result := Self;
End;

Function TNeoChartDonutGrid.OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartDonutGrid;
Begin
Inherited OnSelect(aEvent);
Result := Self;
End;

End.
