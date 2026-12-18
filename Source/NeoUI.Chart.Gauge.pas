{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.Gauge — Velocímetro / Medidor Semântico 100% Skia GPU Nativo:
  Arco 180° ou 270°, faixas coloridas (Zones), ponteiro opcional, valor central
  formatado, unidade/subtítulo e animação suave EaseOutCubic.
*******************************************************************************}
Unit NeoUI.Chart.Gauge;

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
   NeoUI.I18n,
   NeoUI.Chart.Types,
   NeoUI.Chart.Engine,
   NeoUI.Chart.Base;

Type
   TNeoGaugeChart = Class;

   { Mini-DSL: Abertura do Arco }
   TNeoGaugeSweepPicker = Record
   Private
      FOwner : TNeoGaugeChart;
   Public
      Class Function Make(aOwner : TNeoGaugeChart) : TNeoGaugeSweepPicker; Static;
      Function Half180         : TNeoGaugeChart;
      Function ThreeQuarter270 : TNeoGaugeChart;
   End;

   TNeoGaugeChart = Class(TNeoChartBase)
   Private
      FMinValue   : Double;
      FMaxValue   : Double;
      FValue      : Double;
      FUnitText   : String;
      FCaptionLoc : TNeoLocalizedText;
      FAccentClr  : TAlphaColor;
      FArcWidth   : Single;
      FSweep      : TNeoChartGaugeSweep;
      FShowNeedle : Boolean;
      FZones      : TList<TNeoChartGaugeZone>;
      Function ResolveActiveColor : TAlphaColor;
   Protected
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Mini-DSLs }
      Function Sweep       : TNeoGaugeSweepPicker;
      Function ValueFormat : TNeoChartFormatPicker<TNeoGaugeChart>;

      { API Fluente }
      Function Title(Const aText : String) : TNeoGaugeChart; Overload;
      Function Title(Const aLang : TNeoLang; Const aText : String) : TNeoGaugeChart; Overload;
      Function Title(Const aItems : Array Of TNeoLangText) : TNeoGaugeChart; Overload;
      Function Subtitle(Const aText : String) : TNeoGaugeChart; Overload;
      Function Subtitle(Const aLang : TNeoLang; Const aText : String) : TNeoGaugeChart; Overload;
      Function Subtitle(Const aItems : Array Of TNeoLangText) : TNeoGaugeChart; Overload;
      Function Animate(Const aEnabled : Boolean) : TNeoGaugeChart;
      Function Range(Const aMin, aMax : Double) : TNeoGaugeChart;
      Function Value(Const aVal : Double) : TNeoGaugeChart;
      Function UnitText(Const aUnit : String) : TNeoGaugeChart;
      Function Caption(Const aText : String) : TNeoGaugeChart; Overload;
      Function Caption(Const aLang : TNeoLang; Const aText : String) : TNeoGaugeChart; Overload;
      Function Caption(Const aItems : Array Of TNeoLangText) : TNeoGaugeChart; Overload;
      Function AccentColor(Const aColor : TAlphaColor) : TNeoGaugeChart;
      Function ArcWidth(Const aWidth : Single) : TNeoGaugeChart;
      Function ShowNeedle(Const aShow : Boolean = True) : TNeoGaugeChart;
      Function AddZone(Const aFromVal, aToVal : Double; Const aColor : TAlphaColor;
         Const aLabel : String = '') : TNeoGaugeChart;
      Function ClearZones : TNeoGaugeChart;
      Function OnFormatValue(Const aEvent : TNeoChartFormatEvent) : TNeoGaugeChart;
   End;

Implementation

Uses
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

{ TNeoGaugeSweepPicker }

Class Function TNeoGaugeSweepPicker.Make(aOwner : TNeoGaugeChart) : TNeoGaugeSweepPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoGaugeSweepPicker.Half180 : TNeoGaugeChart;
Begin
FOwner.FSweep := TNeoChartGaugeSweep.Half180;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoGaugeSweepPicker.ThreeQuarter270 : TNeoGaugeChart;
Begin
FOwner.FSweep := TNeoChartGaugeSweep.ThreeQuarter270;
FOwner.InvalidateControl;
Result := FOwner;
End;

{ TNeoGaugeChart }

Constructor TNeoGaugeChart.Create;
Begin
Inherited Create;
SetLegendPosInternal(TNeoChartLegendPos.None);
SetTooltipModeInternal(TNeoChartTooltipMode.None);
FMinValue   := 0;
FMaxValue   := 100;
FValue      := 0;
FUnitText   := '';
FCaptionLoc.Clear;
FAccentClr  := TAlphaColors.Null;
FArcWidth   := 16;
FSweep      := TNeoChartGaugeSweep.Half180;
FShowNeedle := False;
FZones      := TList<TNeoChartGaugeZone>.Create;
End;

Destructor TNeoGaugeChart.Destroy;
Begin
FZones.Free;
Inherited Destroy;
End;

Function TNeoGaugeChart.ResolveActiveColor : TAlphaColor;
Var
   LZ : TNeoChartGaugeZone;
Begin
For LZ In FZones Do
   If (FValue >= LZ.FromVal) And (FValue <= LZ.ToVal) Then
      Exit(LZ.Color);
Result := ResolveChartColor(0, FAccentClr);
End;

Procedure TNeoGaugeChart.PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LCX, LCY      : Single;
   LRadius       : Single;
   LStartDeg     : Single;
   LTotalSweep   : Single;
   LEndDeg       : Single;
   LArcRect      : TRectF;
   LROut, LRIn   : Single;
   LHalfW        : Single;
   LStartX       : Single;
   LStartY       : Single;
   LEndX         : Single;
   LEndY         : Single;
   LTrackClip    : ISkPath;
   LPaint        : ISkPaint;
   LTxtPaint     : ISkPaint;
   LHaloPaint    : ISkPaint;
   LBigFont      : ISkFont;
   LSubFont      : ISkFont;
   LRange        : Double;
   LNorm         : Single;
   LValSweep     : Single;
   LZ            : TNeoChartGaugeZone;
   LZStart       : Single;
   LZSweep       : Single;
   LActiveClr    : TAlphaColor;
   LNeedleAng    : Single;
   LNeedleLen    : Single;
   LTipX, LTipY  : Single;
   LPerpX, LPerpY: Single;
   LValStr       : String;
   LTextW        : Single;
   LValY         : Single;
   LCaptionY     : Single;
   LLabelY       : Single;
   LBottomPad    : Single;
   LMinStr       : String;
   LMaxStr       : String;
   LBld          : ISkPathBuilder;
   LIsNeu        : Boolean;
   LValBld       : ISkPathBuilder;
   LTubeThick    : Single;
   LCardBg       : TAlphaColor;
Begin
LIsNeu := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
If LIsNeu Then
   LCardBg := TNeoNeu.ActiveTokens.Surface
Else
   LCardBg := ThemeCardFillColor;
LRange := Max(1e-9, FMaxValue - FMinValue);
LNorm  := EnsureRange((FValue - FMinValue) / LRange, 0.0, 1.0) * aAnim;

If FSweep = TNeoChartGaugeSweep.Half180 Then
   Begin
   LStartDeg   := 180.0;
   LTotalSweep := 180.0;
   LBottomPad  := 34.0;
   If FCaptionLoc.Resolve <> '' Then
      LBottomPad := 38.0;
   LCX         := aPlotRect.Left + aPlotRect.Width * 0.5;
   LCY         := aPlotRect.Bottom - LBottomPad;
   LRadius     := Min(aPlotRect.Width * 0.42, (LCY - aPlotRect.Top) - (FArcWidth * 0.5) - 4.0);
   End
Else
   Begin
   LStartDeg   := 135.0;
   LTotalSweep := 270.0;
   LRadius     := Min(aPlotRect.Width, aPlotRect.Height) * 0.41 - (FArcWidth * 0.5);
   LCX         := aPlotRect.Left + aPlotRect.Width * 0.5;
   LCY         := aPlotRect.Top + aPlotRect.Height * 0.50;
   End;

LRadius  := Max(18, LRadius);
LEndDeg  := LStartDeg + LTotalSweep;
LArcRect := RectF(LCX - LRadius, LCY - LRadius, LCX + LRadius, LCY + LRadius);

{ Constrói o contorno exato da trilha com pontas arredondadas para clip perfeito }
LHalfW  := FArcWidth * 0.5;
LROut   := LRadius + LHalfW;
LRIn    := Max(1.0, LRadius - LHalfW);
LStartX := LCX + Cos(DegToRad(LStartDeg)) * LRadius;
LStartY := LCY + Sin(DegToRad(LStartDeg)) * LRadius;
LEndX   := LCX + Cos(DegToRad(LEndDeg)) * LRadius;
LEndY   := LCY + Sin(DegToRad(LEndDeg)) * LRadius;

LBld := FPathBuilder;
LBld.AddArc(RectF(LCX - LROut, LCY - LROut, LCX + LROut, LCY + LROut), LStartDeg, LTotalSweep);
LBld.ArcTo(RectF(LEndX - LHalfW, LEndY - LHalfW, LEndX + LHalfW, LEndY + LHalfW), LEndDeg, 180.0, False);
LBld.ArcTo(RectF(LCX - LRIn, LCY - LRIn, LCX + LRIn, LCY + LRIn), LEndDeg, -LTotalSweep, False);
LBld.ArcTo(RectF(LStartX - LHalfW, LStartY - LHalfW, LStartX + LHalfW, LStartY + LHalfW), LStartDeg + 180.0, 180.0, False);
LBld.Close;
LTrackClip := LBld.Detach;

FFillPaint.Shader        := Nil;
FFillPaint.ImageFilter   := Nil;
FStrokePaint.PathEffect  := Nil;

{ 1. Trilha de fundo (preenche o contorno arredondado exato) }
If LIsNeu Then
   TNeoNeu.DrawEngravedShape(aCanvas, LTrackClip)
Else
   Begin
   FFillPaint.Color := ThemeTrackColor;
   aCanvas.DrawPath(LTrackClip, FFillPaint);
   End;

{ 2. Faixas semânticas e arco de progresso }
LActiveClr := ResolveActiveColor;
LValSweep  := LNorm * LTotalSweep;
aCanvas.Save;
Try
   aCanvas.ClipPath(LTrackClip, TSkClipOp.Intersect, True);

   FStrokePaint.StrokeWidth := FArcWidth + 1.0;

   If FZones.Count > 0 Then
      Begin
      FStrokePaint.StrokeCap := TSkStrokeCap.Butt;
      For LZ In FZones Do
         Begin
         LZStart := LStartDeg + EnsureRange((LZ.FromVal - FMinValue) / LRange, 0.0, 1.0) * LTotalSweep;
         LZSweep := (EnsureRange((LZ.ToVal - FMinValue) / LRange, 0.0, 1.0) -
                     EnsureRange((LZ.FromVal - FMinValue) / LRange, 0.0, 1.0)) * LTotalSweep;
         If LZSweep > 0.2 Then
            Begin
            { Estende extremidades que tocam 0% ou 100% para preencher 100% da ponta arredondada }
            If LZ.FromVal <= FMinValue + 1e-6 Then
               Begin
               LZStart := LZStart - 16.0;
               LZSweep := LZSweep + 16.0;
               End;
            If LZ.ToVal >= FMaxValue - 1e-6 Then
               LZSweep := LZSweep + 16.0;
            If LIsNeu Then
               FStrokePaint.Color := ChartWithAlpha(LZ.Color, 52)
            Else
               FStrokePaint.Color := ChartWithAlpha(LZ.Color, 75);
            aCanvas.DrawArc(LArcRect, LZStart, LZSweep, False, FStrokePaint);
            End;
         End;
      End;

   { 3. Arco de progresso ativo }
   If LValSweep > 0.2 Then
      Begin
      If LIsNeu Then
         Begin
         LTubeThick := Max(6.0, FArcWidth - 4.5);
         LValBld    := TSkPathBuilder.Create;
         LValBld.AddArc(LArcRect, LStartDeg, LValSweep);
         TNeoNeu.DrawRaisedAccentPath(aCanvas, LValBld.Snapshot, LTubeThick, LActiveClr);
         End
      Else
         Begin
         FStrokePaint.StrokeWidth := FArcWidth;
         FStrokePaint.StrokeCap   := TSkStrokeCap.Round;
         FStrokePaint.Color       := LActiveClr;
         aCanvas.DrawArc(LArcRect, LStartDeg, LValSweep, False, FStrokePaint);
         End;
      End;
Finally
   aCanvas.Restore;
   End;

{ 4. Ponteiro opcional (agulha cônica elegante desenhada atrás do valor) }
If FShowNeedle Then
   Begin
   LNeedleAng := DegToRad(LStartDeg + LValSweep);
   LNeedleLen := LRadius - (FArcWidth * 0.62);
   LTipX      := LCX + Cos(LNeedleAng) * LNeedleLen;
   LTipY      := LCY + Sin(LNeedleAng) * LNeedleLen;
   LPerpX     := -Sin(LNeedleAng);
   LPerpY     :=  Cos(LNeedleAng);

   LBld := FPathBuilder;
   LBld.MoveTo(LCX + LPerpX * 3.0, LCY + LPerpY * 3.0);
   LBld.LineTo(LTipX + LPerpX * 0.9, LTipY + LPerpY * 0.9);
   LBld.LineTo(LTipX - LPerpX * 0.9, LTipY - LPerpY * 0.9);
   LBld.LineTo(LCX - LPerpX * 3.0, LCY - LPerpY * 3.0);
   LBld.Close;

   FFillPaint.Color := ChartWithAlpha(ThemeTextColor, 215);
   aCanvas.DrawPath(LBld.Detach, FFillPaint);

   FFillPaint.Color := ThemeTextColor;
   aCanvas.DrawCircle(LCX, LCY, 5.5, FFillPaint);
   FFillPaint.Color := LCardBg;
   aCanvas.DrawCircle(LCX, LCY, 2.2, FFillPaint);
   End;

{ 5. Valor central + Unidade + Legenda }
LBigFont := MakeFont(Min(28, LRadius * 0.42), True);
LSubFont := MakeFont(11.5, False);

LValStr := FormatValue(FMinValue + (FValue - FMinValue) * aAnim);
If FUnitText <> '' Then
   LValStr := LValStr + ' ' + FUnitText;
LTextW := LBigFont.MeasureText(LValStr);

If FSweep = TNeoChartGaugeSweep.Half180 Then
   Begin
   If FShowNeedle Then
      LValY := LCY - 18.0
   Else
      LValY := LCY - 8.0;
   LCaptionY := LCY + LHalfW + 18.0;
   LLabelY   := LCaptionY;
   End
Else
   Begin
   If FShowNeedle Then
      LValY := LCY + LRadius * 0.48
   Else
      LValY := LCY + 8.0;
   LCaptionY := LValY + 18.0;
   LLabelY   := LCaptionY;
   End;

{ Halo sutil atrás do valor quando o ponteiro está ativo para leitura limpa }
If FShowNeedle Then
   Begin
   FStrokePaint.StrokeWidth := 4.5;
   FStrokePaint.StrokeJoin  := TSkStrokeJoin.Round;
   FStrokePaint.Color       := LCardBg;
   aCanvas.DrawSimpleText(LValStr, LCX - LTextW * 0.5, LValY, LBigFont, FStrokePaint);
   End;

FTextPaint.Color := ThemeTextColor;
aCanvas.DrawSimpleText(LValStr, LCX - LTextW * 0.5, LValY, LBigFont, FTextPaint);

If FCaptionLoc.Resolve <> '' Then
   Begin
   FTextPaint.Color := ThemeMutedTextColor;
   aCanvas.DrawSimpleText(FCaptionLoc.Resolve, LCX - LSubFont.MeasureText(FCaptionLoc.Resolve) * 0.5, LCaptionY, LSubFont, FTextPaint);
   End;

{ 6. Rótulos Min / Max }
FTextPaint.Color := ThemeMutedTextColor;
LMinStr := FormatValue(FMinValue);
LMaxStr := FormatValue(FMaxValue);
If FSweep = TNeoChartGaugeSweep.Half180 Then
   Begin
   aCanvas.DrawSimpleText(LMinStr, LCX - LRadius - LSubFont.MeasureText(LMinStr) * 0.5, LLabelY, LSubFont, FTextPaint);
   aCanvas.DrawSimpleText(LMaxStr, LCX + LRadius - LSubFont.MeasureText(LMaxStr) * 0.5, LLabelY, LSubFont, FTextPaint);
   End;
End;

{ Mini-DSLs & Fluente }

Function TNeoGaugeChart.Sweep : TNeoGaugeSweepPicker;
Begin
Result := TNeoGaugeSweepPicker.Make(Self);
End;

Function TNeoGaugeChart.ValueFormat : TNeoChartFormatPicker<TNeoGaugeChart>;
Begin
Result := TNeoChartFormatPicker<TNeoGaugeChart>.Make(Self);
End;

Function TNeoGaugeChart.Title(Const aText : String) : TNeoGaugeChart;
Begin
Inherited Title(aText);
Result := Self;
End;

Function TNeoGaugeChart.Title(Const aLang : TNeoLang; Const aText : String) : TNeoGaugeChart;
Begin
Inherited Title(aLang, aText);
Result := Self;
End;

Function TNeoGaugeChart.Title(Const aItems : Array Of TNeoLangText) : TNeoGaugeChart;
Begin
Inherited Title(aItems);
Result := Self;
End;

Function TNeoGaugeChart.Subtitle(Const aText : String) : TNeoGaugeChart;
Begin
Inherited Subtitle(aText);
Result := Self;
End;

Function TNeoGaugeChart.Subtitle(Const aLang : TNeoLang; Const aText : String) : TNeoGaugeChart;
Begin
Inherited Subtitle(aLang, aText);
Result := Self;
End;

Function TNeoGaugeChart.Subtitle(Const aItems : Array Of TNeoLangText) : TNeoGaugeChart;
Begin
Inherited Subtitle(aItems);
Result := Self;
End;

Function TNeoGaugeChart.Animate(Const aEnabled : Boolean) : TNeoGaugeChart;
Begin
Inherited Animate(aEnabled);
Result := Self;
End;

Function TNeoGaugeChart.Range(Const aMin, aMax : Double) : TNeoGaugeChart;
Begin
FMinValue := aMin;
FMaxValue := aMax;
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.Value(Const aVal : Double) : TNeoGaugeChart;
Begin
FValue := aVal;
OnChartDataChanged;
Result := Self;
End;

Function TNeoGaugeChart.UnitText(Const aUnit : String) : TNeoGaugeChart;
Begin
FUnitText := aUnit;
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.Caption(Const aText : String) : TNeoGaugeChart;
Begin
FCaptionLoc.SetNeutral(aText);
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.Caption(Const aLang : TNeoLang; Const aText : String) : TNeoGaugeChart;
Begin
FCaptionLoc.SetLang(aLang, aText);
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.Caption(Const aItems : Array Of TNeoLangText) : TNeoGaugeChart;
Begin
FCaptionLoc.SetMany(aItems);
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.AccentColor(Const aColor : TAlphaColor) : TNeoGaugeChart;
Begin
FAccentClr := aColor;
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.ArcWidth(Const aWidth : Single) : TNeoGaugeChart;
Begin
FArcWidth := EnsureRange(aWidth, 4, 40);
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.ShowNeedle(Const aShow : Boolean) : TNeoGaugeChart;
Begin
FShowNeedle := aShow;
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.AddZone(Const aFromVal, aToVal : Double; Const aColor : TAlphaColor;
   Const aLabel : String) : TNeoGaugeChart;
Var
   LZ : TNeoChartGaugeZone;
Begin
LZ.FromVal   := aFromVal;
LZ.ToVal     := aToVal;
LZ.Color     := aColor;
LZ.LabelText := aLabel;
FZones.Add(LZ);
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.ClearZones : TNeoGaugeChart;
Begin
FZones.Clear;
InvalidateControl;
Result := Self;
End;

Function TNeoGaugeChart.OnFormatValue(Const aEvent : TNeoChartFormatEvent) : TNeoGaugeChart;
Begin
Inherited OnFormatValue(aEvent);
Result := Self;
End;

End.
