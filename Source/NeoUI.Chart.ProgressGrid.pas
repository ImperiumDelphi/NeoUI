{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.ProgressGrid — Grade Responsiva de Barras de Progresso (Skia):
  Tema Light/Dark automático, cores via NeoTheme.Colors.ColorList, clamp 0..Max,
  animação suave, hover highlight, tooltip e OnSelect.
*******************************************************************************}
Unit NeoUI.Chart.ProgressGrid;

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
   TNeoChartProgressGrid = Class(TNeoChartBase)
   Private
      FValues    : TList<TNeoChartPoint>;
      FCols      : Integer;
      FMaxValue  : Double;
      FBarHeight : Single;
      FRowHeight : Single;
      FGap       : Single;
      FHitCache  : TList<TNeoChartHit>;
   Protected
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Override;
      Function  HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Mini-DSLs & Fluente }
      Function Tooltip     : TNeoChartTooltipPicker<TNeoChartProgressGrid>;
      Function ValueFormat : TNeoChartFormatPicker<TNeoChartProgressGrid>;
      Function Title(Const aText : String) : TNeoChartProgressGrid;
      Function Subtitle(Const aText : String) : TNeoChartProgressGrid;
      Function Animate(Const aEnabled : Boolean) : TNeoChartProgressGrid;
      Function Cols(Const aCount : Integer) : TNeoChartProgressGrid;
      Function MaxValue(Const aMax : Double) : TNeoChartProgressGrid;
      Function BarHeight(Const aHeight : Single) : TNeoChartProgressGrid;
      Function RowHeight(Const aHeight : Single) : TNeoChartProgressGrid;
      Function ClearData : TNeoChartProgressGrid;
      Function Add(Const aLabel : String; Const aValue : Double;
         Const aColor : TAlphaColor = TAlphaColors.Null; Const aSubLabel : String = '') : TNeoChartProgressGrid;
      Function OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartProgressGrid;
   End;

Implementation

Uses
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

Constructor TNeoChartProgressGrid.Create;
Begin
Inherited Create;
SetLegendPosInternal(TNeoChartLegendPos.None);
SetValueFormatInternal(TNeoChartValueFormat.Percent);
FValues    := TList<TNeoChartPoint>.Create;
FHitCache  := TList<TNeoChartHit>.Create;
FCols      := 2;
FMaxValue  := 100.0;
FBarHeight := 10.0;
FRowHeight := 48.0;
FGap       := 16.0;
End;

Destructor TNeoChartProgressGrid.Destroy;
Begin
FHitCache.Free;
FValues.Free;
Inherited Destroy;
End;

Procedure TNeoChartProgressGrid.PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LCount     : Integer;
   LEffCols   : Integer;
   LSlotW     : Single;
   LRowH      : Single;
   Li         : Integer;
   LCol, LRow : Integer;
   LX, LY     : Single;
   LPt        : TNeoChartPoint;
   LClr       : TAlphaColor;
   LRatio     : Single;
   LTrackR    : TRectF;
   LFillR     : TRectF;
   LTrackP    : ISkPaint;
   LFillP     : ISkPaint;
   LTxtP      : ISkPaint;
   LLblFont   : ISkFont;
   LValFont   : ISkFont;
   LValStr    : String;
   LValW      : Single;
   LRadius    : Single;
   LIsHot     : Boolean;
   LHit       : TNeoChartHit;
   LIsNeu     : Boolean;
   LDrawClr   : TAlphaColor;
   LGrooveH   : Single;
   LGrooveR   : TRectF;
   LTubeThick : Single;
   LTubePad   : Single;
   LStartX    : Single;
   LEndX      : Single;
   LMidY      : Single;
   LTubeBld   : ISkPathBuilder;
Begin
FHitCache.Clear;
LCount := FValues.Count;
If LCount = 0 Then Exit;

LIsNeu  := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
LEffCols := Max(1, FCols);
If (aPlotRect.Width < 340) And (LEffCols > 1) Then
   LEffCols := 1;

LSlotW  := Max(40, (aPlotRect.Width - (LEffCols - 1) * FGap) / LEffCols);
LRowH   := FRowHeight;
LRadius := FBarHeight * 0.5;

FFillPaint.Shader      := Nil;
FFillPaint.ImageFilter := Nil;
LLblFont := MakeFont(12, False);
LValFont := MakeFont(12, True);

For Li := 0 To LCount - 1 Do
   Begin
   LPt  := FValues[Li];
   LCol := Li Mod LEffCols;
   LRow := Li Div LEffCols;
   LX   := aPlotRect.Left + LCol * (LSlotW + FGap);
   LY   := aPlotRect.Top + LRow * LRowH;
   If LY + LRowH > aPlotRect.Bottom + 8 Then Break;

   LClr   := ResolveChartColor(Li, LPt.Color);
   LRatio := EnsureRange(LPt.Value / Max(1e-6, FMaxValue), 0.0, 1.0) * aAnim;
   LIsHot := HoverHit.Valid And (HoverHit.PointIndex = Li);

   LValStr := FormatValue(LPt.Value);
   LValW   := LValFont.MeasureText(LValStr);

   FTextPaint.Color := ThemeTextColor;
   DrawTextEllipsis(aCanvas, LPt.LabelText, LX, LY + IfThen(LRowH < 42, 13, 15), Max(20, LSlotW - LValW - 10), LLblFont, FTextPaint);

   FTextPaint.Color := LClr;
   aCanvas.DrawSimpleText(LValStr, LX + LSlotW - LValW, LY + IfThen(LRowH < 42, 13, 15), LValFont, FTextPaint);

   LTrackR := RectF(LX, LY + IfThen(LRowH < 42, 20, 24), LX + LSlotW, LY + IfThen(LRowH < 42, 20, 24) + FBarHeight);
   If LIsNeu Then
      Begin
      LGrooveH := Max(14.0, FBarHeight + 4.0);
      LMidY    := LTrackR.CenterPoint.Y;
      LGrooveR := RectF(LX, LMidY - LGrooveH * 0.5, LX + LSlotW, LMidY + LGrooveH * 0.5);
      TNeoNeu.DrawInsetRect(aCanvas, LGrooveR, LGrooveH * 0.5, TNeoNeuDepth.ndDeep);

      If LRatio > 0.002 Then
         Begin
         LTubeThick := Max(6.0, LGrooveH - 4.5);
         LTubePad   := LGrooveH * 0.5;
         LStartX    := LGrooveR.Left + LTubePad;
         LEndX      := LStartX + Max(0.5, (LGrooveR.Width - (LTubePad * 2)) * LRatio);
         If LEndX > LGrooveR.Right - LTubePad Then
            LEndX := LGrooveR.Right - LTubePad;
         If LIsHot Then
            LDrawClr := ChartBlendColor(LClr, $FFFFFFFF, 0.16)
         Else
            LDrawClr := LClr;

         LTubeBld := TSkPathBuilder.Create;
         LTubeBld.MoveTo(LStartX, LMidY);
         LTubeBld.LineTo(LEndX, LMidY);
         TNeoNeu.DrawRaisedAccentPath(aCanvas, LTubeBld.Snapshot, LTubeThick, LDrawClr);
         End;
      End
   Else
      Begin
      FFillPaint.Color := ThemeTrackColor;
      aCanvas.DrawRoundRect(LTrackR, LRadius, LRadius, FFillPaint);

      If LRatio > 0.002 Then
         Begin
         LFillR := RectF(LX, LTrackR.Top, LX + Max(FBarHeight, LSlotW * LRatio), LTrackR.Bottom);
         If LFillR.Right > LTrackR.Right Then LFillR.Right := LTrackR.Right;
         If LIsHot Then
            FFillPaint.Color := ChartBlendColor(LClr, $FFFFFFFF, 0.16)
         Else
            FFillPaint.Color := LClr;
         aCanvas.DrawRoundRect(LFillR, LRadius, LRadius, FFillPaint);
         End;
      End;

   LHit                := TNeoChartHit.Empty;
   LHit.Valid          := True;
   LHit.SeriesIndex    := 0;
   LHit.PointIndex     := Li;
   LHit.LabelText      := LPt.LabelText;
   LHit.Value          := LPt.Value;
   LHit.FormattedValue := LValStr;
   LHit.Color          := LClr;
   LHit.Bounds         := RectF(LX, LY, LX + LSlotW, LY + LRowH - 6);
   LHit.AnchorPoint    := TPointF.Create(LX + LSlotW * 0.5, LY + 20);
   LHit.TagStr         := LPt.TagStr;
   FHitCache.Add(LHit);
   End;
End;

Function TNeoChartProgressGrid.HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit;
Var
   Li : Integer;
Begin
Result := TNeoChartHit.Empty;
For Li := 0 To FHitCache.Count - 1 Do
   If FHitCache[Li].Bounds.Contains(aPt) Then
      Exit(FHitCache[Li]);
End;

{ Fluente }

Function TNeoChartProgressGrid.Tooltip : TNeoChartTooltipPicker<TNeoChartProgressGrid>;
Begin
Result := TNeoChartTooltipPicker<TNeoChartProgressGrid>.Make(Self);
End;

Function TNeoChartProgressGrid.ValueFormat : TNeoChartFormatPicker<TNeoChartProgressGrid>;
Begin
Result := TNeoChartFormatPicker<TNeoChartProgressGrid>.Make(Self);
End;

Function TNeoChartProgressGrid.Title(Const aText : String) : TNeoChartProgressGrid;
Begin
Inherited Title(aText);
Result := Self;
End;

Function TNeoChartProgressGrid.Subtitle(Const aText : String) : TNeoChartProgressGrid;
Begin
Inherited Subtitle(aText);
Result := Self;
End;

Function TNeoChartProgressGrid.Animate(Const aEnabled : Boolean) : TNeoChartProgressGrid;
Begin
Inherited Animate(aEnabled);
Result := Self;
End;

Function TNeoChartProgressGrid.Cols(Const aCount : Integer) : TNeoChartProgressGrid;
Begin
FCols := Max(1, aCount);
InvalidateControl;
Result := Self;
End;

Function TNeoChartProgressGrid.MaxValue(Const aMax : Double) : TNeoChartProgressGrid;
Begin
FMaxValue := Max(1e-6, aMax);
InvalidateControl;
Result := Self;
End;

Function TNeoChartProgressGrid.BarHeight(Const aHeight : Single) : TNeoChartProgressGrid;
Begin
FBarHeight := EnsureRange(aHeight, 4, 24);
InvalidateControl;
Result := Self;
End;

Function TNeoChartProgressGrid.RowHeight(Const aHeight : Single) : TNeoChartProgressGrid;
Begin
FRowHeight := Max(28.0, aHeight);
InvalidateControl;
Result := Self;
End;

Function TNeoChartProgressGrid.ClearData : TNeoChartProgressGrid;
Begin
FValues.Clear;
FHitCache.Clear;
OnChartDataChanged;
Result := Self;
End;

Function TNeoChartProgressGrid.Add(Const aLabel : String; Const aValue : Double;
   Const aColor : TAlphaColor; Const aSubLabel : String) : TNeoChartProgressGrid;
Begin
FValues.Add(TNeoChartPoint.Create(aLabel, aValue, aColor, aSubLabel));
OnChartDataChanged;
Result := Self;
End;

Function TNeoChartProgressGrid.OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartProgressGrid;
Begin
Inherited OnSelect(aEvent);
Result := Self;
End;

End.
