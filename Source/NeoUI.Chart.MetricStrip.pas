{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.MetricStrip — Faixa/Grid Responsivo de KPIs Executivos (Skia):
  Cards adaptativos ao NeoTheme (Light/Dark), barra de acento com ColorList,
  formatação individual (Currency/Percent/Compact), badge de tendência (Delta)
  e mini sparkline embutida.
*******************************************************************************}
Unit NeoUI.Chart.MetricStrip;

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
   TNeoMetricCard = Class;

   TNeoMetricCardFormatPicker = Record
   Private
      FCard : TNeoMetricCard;
   Public
      Class Function Make(aCard : TNeoMetricCard) : TNeoMetricCardFormatPicker; Static;
      Function Auto     : TNeoMetricCard;
      Function Number   : TNeoMetricCard;
      Function Currency : TNeoMetricCard;
      Function Percent  : TNeoMetricCard;
      Function Compact  : TNeoMetricCard;
   End;

   TNeoMetricCard = Class
   Public
      LabelText  : String;
      SubLabel   : String;
      Value      : Double;
      Color      : TAlphaColor;
      FormatKind : TNeoChartValueFormat;
      HasDelta   : Boolean;
      DeltaPct   : Double;
      SparkData  : TArray<Double>;
      TagStr     : String;
      Constructor Create(Const aLabel : String; Const aValue : Double; Const aColor : TAlphaColor);
      Function Format : TNeoMetricCardFormatPicker;
      Function SubText(Const aText : String) : TNeoMetricCard;
      Function Accent(Const aColor : TAlphaColor) : TNeoMetricCard;
      Function Delta(Const aPercent : Double) : TNeoMetricCard;
      Function Sparkline(Const aValues : TArray<Double>) : TNeoMetricCard;
      Function Tag(Const aTag : String) : TNeoMetricCard;
   End;

   TNeoMetricCardBuildProc = Reference To Procedure(aCard : TNeoMetricCard);

   TNeoChartMetricStrip = Class(TNeoChartBase)
   Private
      FCards    : TObjectList<TNeoMetricCard>;
      FCols     : Integer;
      FGap      : Single;
      FHitCache : TList<TNeoChartHit>;
      Procedure DrawMiniSparkline(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aData : TArray<Double>; Const aColor : TAlphaColor; Const aAnim : Single);
   Protected
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Override;
      Function  HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Mini-DSLs & Fluente }
      Function ValueFormat : TNeoChartFormatPicker<TNeoChartMetricStrip>;
      Function Title(Const aText : String) : TNeoChartMetricStrip;
      Function Subtitle(Const aText : String) : TNeoChartMetricStrip;
      Function Animate(Const aEnabled : Boolean) : TNeoChartMetricStrip;
      Function Cols(Const aCount : Integer) : TNeoChartMetricStrip;
      Function Gap(Const aPixels : Single) : TNeoChartMetricStrip;
      Function ClearData : TNeoChartMetricStrip;
      Function Add(Const aLabel : String; Const aValue : Double;
         Const aColor : TAlphaColor = TAlphaColors.Null) : TNeoChartMetricStrip;
      Function Card(Const aLabel : String; Const aValue : Double;
         Const aBuild : TNeoMetricCardBuildProc = Nil) : TNeoChartMetricStrip;
      Function OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartMetricStrip;
   End;

Implementation

Uses
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

{ TNeoMetricCardFormatPicker }

Class Function TNeoMetricCardFormatPicker.Make(aCard : TNeoMetricCard) : TNeoMetricCardFormatPicker;
Begin
Result.FCard := aCard;
End;

Function TNeoMetricCardFormatPicker.Auto : TNeoMetricCard;
Begin
FCard.FormatKind := TNeoChartValueFormat.Auto;
Result := FCard;
End;

Function TNeoMetricCardFormatPicker.Number : TNeoMetricCard;
Begin
FCard.FormatKind := TNeoChartValueFormat.Number;
Result := FCard;
End;

Function TNeoMetricCardFormatPicker.Currency : TNeoMetricCard;
Begin
FCard.FormatKind := TNeoChartValueFormat.Currency;
Result := FCard;
End;

Function TNeoMetricCardFormatPicker.Percent : TNeoMetricCard;
Begin
FCard.FormatKind := TNeoChartValueFormat.Percent;
Result := FCard;
End;

Function TNeoMetricCardFormatPicker.Compact : TNeoMetricCard;
Begin
FCard.FormatKind := TNeoChartValueFormat.Compact;
Result := FCard;
End;

{ TNeoMetricCard }

Constructor TNeoMetricCard.Create(Const aLabel : String; Const aValue : Double; Const aColor : TAlphaColor);
Begin
Inherited Create;
LabelText  := aLabel;
SubLabel   := '';
Value      := aValue;
Color      := aColor;
FormatKind := TNeoChartValueFormat.Auto;
HasDelta   := False;
DeltaPct   := 0;
SparkData  := Nil;
TagStr     := '';
End;

Function TNeoMetricCard.Format : TNeoMetricCardFormatPicker;
Begin
Result := TNeoMetricCardFormatPicker.Make(Self);
End;

Function TNeoMetricCard.SubText(Const aText : String) : TNeoMetricCard;
Begin
SubLabel := aText;
Result   := Self;
End;

Function TNeoMetricCard.Accent(Const aColor : TAlphaColor) : TNeoMetricCard;
Begin
Color  := aColor;
Result := Self;
End;

Function TNeoMetricCard.Delta(Const aPercent : Double) : TNeoMetricCard;
Begin
HasDelta := True;
DeltaPct := aPercent;
Result   := Self;
End;

Function TNeoMetricCard.Sparkline(Const aValues : TArray<Double>) : TNeoMetricCard;
Begin
SparkData := aValues;
Result    := Self;
End;

Function TNeoMetricCard.Tag(Const aTag : String) : TNeoMetricCard;
Begin
TagStr := aTag;
Result := Self;
End;

{ TNeoChartMetricStrip }

Constructor TNeoChartMetricStrip.Create;
Begin
Inherited Create;
SetLegendPosInternal(TNeoChartLegendPos.None);
SetTooltipModeInternal(TNeoChartTooltipMode.None);
FCards    := TObjectList<TNeoMetricCard>.Create(True);
FHitCache := TList<TNeoChartHit>.Create;
FCols     := 0; { 0 = responsivo automático }
FGap      := 12;
End;

Destructor TNeoChartMetricStrip.Destroy;
Begin
FHitCache.Free;
FCards.Free;
Inherited Destroy;
End;

Procedure TNeoChartMetricStrip.DrawMiniSparkline(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aData : TArray<Double>; Const aColor : TAlphaColor; Const aAnim : Single);
Var
   LN       : Integer;
   Li       : Integer;
   LMinV    : Double;
   LMaxV    : Double;
   LRng     : Double;
   LPts     : TArray<TPointF>;
   LPath    : ISkPath;
   LPaint   : ISkPaint;
Begin
LN := Length(aData);
If (LN < 2) Or (aRect.Width < 12) Or (aRect.Height < 8) Then Exit;
LMinV := aData[0];
LMaxV := aData[0];
For Li := 1 To LN - 1 Do
   Begin
   LMinV := Min(LMinV, aData[Li]);
   LMaxV := Max(LMaxV, aData[Li]);
   End;
LRng := Max(1e-6, LMaxV - LMinV);
SetLength(LPts, LN);
For Li := 0 To LN - 1 Do
   Begin
   LPts[Li].X := aRect.Left + (Li / (LN - 1)) * aRect.Width;
   LPts[Li].Y := aRect.Bottom - ((aData[Li] - LMinV) / LRng) * aRect.Height * aAnim;
   End;

LPath := BuildMonotonicSpline(LPts, FPathBuilder);
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   TNeoNeu.DrawRaisedAccentPath(aCanvas, LPath, 2.4, aColor)
Else
   Begin
   FStrokePaint.PathEffect  := Nil;
   FStrokePaint.StrokeWidth := 2.0;
   FStrokePaint.StrokeCap   := TSkStrokeCap.Round;
   FStrokePaint.Color       := aColor;
   aCanvas.DrawPath(LPath, FStrokePaint);
   End;
End;

Procedure TNeoChartMetricStrip.PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LCount     : Integer;
   LEffCols   : Integer;
   LRows      : Integer;
   LCardW     : Single;
   LCardH     : Single;
   Li         : Integer;
   LCol, LRow : Integer;
   LX, LY     : Single;
   LRect      : TRectF;
   LRRect     : ISkRoundRect;
   LCard      : TNeoMetricCard;
   LClr       : TAlphaColor;
   LBgPaint   : ISkPaint;
   LBdPaint   : ISkPaint;
   LAccPaint  : ISkPaint;
   LTxtPaint  : ISkPaint;
   LValFont   : ISkFont;
   LLblFont   : ISkFont;
   LDeltaFont : ISkFont;
   LValStr    : String;
   LDeltaStr  : String;
   LDeltaClr  : TAlphaColor;
   LDeltaRect : TRectF;
   LDw        : Single;
   LIsHot     : Boolean;
   LHit       : TNeoChartHit;
   LIsNeu     : Boolean;
   LGrooveR   : TRectF;
   LBarBld    : ISkPathBuilder;
Begin
FHitCache.Clear;
LCount := FCards.Count;
If LCount = 0 Then Exit;

LIsNeu := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;

If FCols > 0 Then
   LEffCols := FCols
Else
   LEffCols := Max(1, Min(LCount, Floor((aPlotRect.Width + FGap) / 168)));

LRows  := Ceil(LCount / LEffCols);
LCardW := Max(40, (aPlotRect.Width - (LEffCols - 1) * FGap) / LEffCols);
LCardH := Max(68, Min(112, (aPlotRect.Height - (LRows - 1) * FGap) / Max(1, LRows)));

FFillPaint.Shader        := Nil;
FFillPaint.ImageFilter   := Nil;
FStrokePaint.PathEffect  := Nil;
FStrokePaint.StrokeWidth := 1.0;

LValFont   := MakeFont(19, True);
LLblFont   := MakeFont(11.5, False);
LDeltaFont := MakeFont(10.5, True);

{ Passe 1 em Neumorphism: projeta sombras externas de todos os mini-cards atrás do grid }
If LIsNeu Then
   For Li := 0 To LCount - 1 Do
      Begin
      LCol := Li Mod LEffCols;
      LRow := Li Div LEffCols;
      LX   := aPlotRect.Left + LCol * (LCardW + FGap);
      LY   := aPlotRect.Top + LRow * (LCardH + FGap);
      If LY + LCardH > aPlotRect.Bottom + 4 Then Break;
      LRect := RectF(LX, LY, LX + LCardW, LY + LCardH);
      TNeoNeu.DrawRaisedShadowsOnly(aCanvas, LRect, 12.0, 12.0, 12.0, 12.0, TNeoNeuDepth.ndSubtle);
      End;

For Li := 0 To LCount - 1 Do
   Begin
   LCard  := FCards[Li];
   LCol   := Li Mod LEffCols;
   LRow   := Li Div LEffCols;
   LX     := aPlotRect.Left + LCol * (LCardW + FGap);
   LY     := aPlotRect.Top + LRow * (LCardH + FGap);
   If LY + LCardH > aPlotRect.Bottom + 4 Then Break;

   LRect  := RectF(LX, LY, LX + LCardW, LY + LCardH);
   LClr   := ResolveChartColor(Li, LCard.Color);
   LIsHot := HoverHit.Valid And (HoverHit.PointIndex = Li);

   If LIsNeu Then
      Begin
      TNeoNeu.DrawRaisedSurfaceOnly(aCanvas, LRect, 12.0, 12.0, 12.0, 12.0, TNeoNeuSurface.nsFlat);

      { Barra vertical de acento: sulco vertical profundo + tubo 3D colorido por dentro }
      LGrooveR := RectF(LRect.Left + 8.5, LRect.Top + 12.0, LRect.Left + 16.5, LRect.Bottom - 12.0);
      TNeoNeu.DrawInsetRect(aCanvas, LGrooveR, 4.0, TNeoNeuDepth.ndDeep);
      LBarBld := TSkPathBuilder.Create;
      LBarBld.MoveTo(LGrooveR.CenterPoint.X, LGrooveR.Top + 4.0);
      LBarBld.LineTo(LGrooveR.CenterPoint.X, LGrooveR.Bottom - 4.0);
      TNeoNeu.DrawRaisedAccentPath(aCanvas, LBarBld.Snapshot, 4.2, LClr);
      End
   Else
      Begin
      If LIsHot Then
         FFillPaint.Color := ChartBlendColor(ThemeCardFillColor, LClr, 0.08)
      Else
         FFillPaint.Color := ThemeCardFillColor;
      FStrokePaint.Color := ThemeBorderColor;

      aCanvas.DrawRoundRect(LRect, 12, 12, FFillPaint);
      aCanvas.DrawRoundRect(LRect, 12, 12, FStrokePaint);

      { Barra vertical de acento }
      FFillPaint.Color := LClr;
      aCanvas.DrawRoundRect(
         RectF(LRect.Left + 10, LRect.Top + 14, LRect.Left + 14, LRect.Bottom - 14), 2, 2, FFillPaint);
      End;

   { Rótulo superior }
   FTextPaint.Color := ThemeMutedTextColor;
   DrawTextEllipsis(aCanvas, LCard.LabelText, LRect.Left + 24, LRect.Top + 22,
      LCardW - 34, LLblFont, FTextPaint);

   { Valor principal }
   If LCard.FormatKind <> TNeoChartValueFormat.Auto Then
      LValStr := FormatChartValue(LCard.Value * aAnim, LCard.FormatKind)
   Else
      LValStr := FormatValue(LCard.Value * aAnim);
   FTextPaint.Color := ThemeTextColor;
   DrawTextEllipsis(aCanvas, LValStr, LRect.Left + 24, LRect.Top + 47,
      LCardW - 34, LValFont, FTextPaint);

   { Badge de Delta (tendência) }
   If LCard.HasDelta Then
      Begin
      If LCard.DeltaPct >= 0 Then
         Begin
         LDeltaClr := $FF10B981;
         LDeltaStr := Format('+%.1f%% ', [LCard.DeltaPct]) + #$25B2;
         End
      Else
         Begin
         LDeltaClr := $FFEF4444;
         LDeltaStr := Format('%.1f%% ', [LCard.DeltaPct]) + #$25BC;
         End;
      LDw        := LDeltaFont.MeasureText(LDeltaStr) + 12;
      LDeltaRect := RectF(LRect.Left + 24, Max(LRect.Top + 56, LRect.Bottom - 26),
         LRect.Left + 24 + LDw, Max(LRect.Top + 74, LRect.Bottom - 8));
      If LIsNeu Then
         TNeoNeu.DrawInsetRect(aCanvas, LDeltaRect, 7.0, TNeoNeuDepth.ndSubtle, LDeltaClr, 0.16)
      Else
         Begin
         FFillPaint.Color := ChartWithAlpha(LDeltaClr, 36);
         aCanvas.DrawRoundRect(LDeltaRect, 6, 6, FFillPaint);
         End;
      FTextPaint.Color := LDeltaClr;
      aCanvas.DrawSimpleText(LDeltaStr, LDeltaRect.Left + 6, LDeltaRect.Bottom - 5, LDeltaFont, FTextPaint);
      End
   Else If LCard.SubLabel <> '' Then
      Begin
      FTextPaint.Color := ThemeMutedTextColor;
      DrawTextEllipsis(aCanvas, LCard.SubLabel, LRect.Left + 24, LRect.Bottom - 11,
         LCardW - 34, LDeltaFont, FTextPaint);
      End;

   { Mini Sparkline à direita do card (se fornecida) }
   If (Length(LCard.SparkData) >= 2) And (LCardW >= 150) Then
      DrawMiniSparkline(aCanvas,
         RectF(LRect.Right - 66, LRect.Bottom - 34, LRect.Right - 12, LRect.Bottom - 10),
         LCard.SparkData, LClr, aAnim);

   LHit                := TNeoChartHit.Empty;
   LHit.Valid          := True;
   LHit.SeriesIndex    := 0;
   LHit.PointIndex     := Li;
   LHit.LabelText      := LCard.LabelText;
   LHit.Value          := LCard.Value;
   LHit.FormattedValue := LValStr;
   LHit.Color          := LClr;
   LHit.Bounds         := LRect;
   LHit.AnchorPoint    := TPointF.Create(LRect.Left + LRect.Width * 0.5, LRect.Top);
   LHit.TagStr         := LCard.TagStr;
   FHitCache.Add(LHit);
   End;
End;

Function TNeoChartMetricStrip.HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit;
Var
   Li : Integer;
Begin
Result := TNeoChartHit.Empty;
For Li := 0 To FHitCache.Count - 1 Do
   If FHitCache[Li].Bounds.Contains(aPt) Then
      Exit(FHitCache[Li]);
End;

{ Fluente }

Function TNeoChartMetricStrip.ValueFormat : TNeoChartFormatPicker<TNeoChartMetricStrip>;
Begin
Result := TNeoChartFormatPicker<TNeoChartMetricStrip>.Make(Self);
End;

Function TNeoChartMetricStrip.Title(Const aText : String) : TNeoChartMetricStrip;
Begin
Inherited Title(aText);
Result := Self;
End;

Function TNeoChartMetricStrip.Subtitle(Const aText : String) : TNeoChartMetricStrip;
Begin
Inherited Subtitle(aText);
Result := Self;
End;

Function TNeoChartMetricStrip.Animate(Const aEnabled : Boolean) : TNeoChartMetricStrip;
Begin
Inherited Animate(aEnabled);
Result := Self;
End;

Function TNeoChartMetricStrip.Cols(Const aCount : Integer) : TNeoChartMetricStrip;
Begin
FCols := Max(0, aCount);
InvalidateControl;
Result := Self;
End;

Function TNeoChartMetricStrip.Gap(Const aPixels : Single) : TNeoChartMetricStrip;
Begin
FGap := Max(4, aPixels);
InvalidateControl;
Result := Self;
End;

Function TNeoChartMetricStrip.ClearData : TNeoChartMetricStrip;
Begin
FCards.Clear;
FHitCache.Clear;
OnChartDataChanged;
Result := Self;
End;

Function TNeoChartMetricStrip.Add(Const aLabel : String; Const aValue : Double;
   Const aColor : TAlphaColor) : TNeoChartMetricStrip;
Begin
FCards.Add(TNeoMetricCard.Create(aLabel, aValue, aColor));
OnChartDataChanged;
Result := Self;
End;

Function TNeoChartMetricStrip.Card(Const aLabel : String; Const aValue : Double;
   Const aBuild : TNeoMetricCardBuildProc) : TNeoChartMetricStrip;
Var
   LC : TNeoMetricCard;
Begin
LC := TNeoMetricCard.Create(aLabel, aValue, TAlphaColors.Null);
FCards.Add(LC);
If Assigned(aBuild) Then aBuild(LC);
OnChartDataChanged;
Result := Self;
End;

Function TNeoChartMetricStrip.OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartMetricStrip;
Begin
Inherited OnSelect(aEvent);
Result := Self;
End;

End.
