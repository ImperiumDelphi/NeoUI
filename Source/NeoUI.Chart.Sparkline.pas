{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.Sparkline — Micro-Gráfico Ultraleve 100% Skia GPU Nativo:
  Modos Line, Area (com gradiente) e Bar, sem eixos, com destaque opcional
  do último ponto e animação suave. Ideal para cards, KPIs e cabeçalhos.
*******************************************************************************}
Unit NeoUI.Chart.Sparkline;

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
   TNeoSparklineChart = Class;

   TNeoSparklineKindPicker = Record
   Private
      FOwner : TNeoSparklineChart;
   Public
      Class Function Make(aOwner : TNeoSparklineChart) : TNeoSparklineKindPicker; Static;
      Function Line : TNeoSparklineChart;
      Function Area : TNeoSparklineChart;
      Function Bar  : TNeoSparklineChart;
   End;

   TNeoSparklineChart = Class(TNeoChartBase)
   Private
      FData          : TList<Double>;
      FKind          : TNeoChartSparklineKind;
      FColor         : TAlphaColor;
      FThickness     : Single;
      FHighlightLast : Boolean;
   Protected
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function Kind : TNeoSparklineKindPicker;
      Function Color(Const aColor : TAlphaColor) : TNeoSparklineChart;
      Function Thickness(Const aWidth : Single) : TNeoSparklineChart;
      Function HighlightLast(Const aEnabled : Boolean = True) : TNeoSparklineChart;
      Function Animate(Const aEnabled : Boolean) : TNeoSparklineChart;
      Function Values(Const aValues : TArray<Double>) : TNeoSparklineChart;
      Function Add(Const aValue : Double) : TNeoSparklineChart;
      Function ClearData : TNeoSparklineChart;
   End;

Implementation

Uses
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

{ TNeoSparklineKindPicker }

Class Function TNeoSparklineKindPicker.Make(aOwner : TNeoSparklineChart) : TNeoSparklineKindPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoSparklineKindPicker.Line : TNeoSparklineChart;
Begin
FOwner.FKind := TNeoChartSparklineKind.Line;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoSparklineKindPicker.Area : TNeoSparklineChart;
Begin
FOwner.FKind := TNeoChartSparklineKind.Area;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoSparklineKindPicker.Bar : TNeoSparklineChart;
Begin
FOwner.FKind := TNeoChartSparklineKind.Bar;
FOwner.InvalidateControl;
Result := FOwner;
End;

{ TNeoSparklineChart }

Constructor TNeoSparklineChart.Create;
Begin
Inherited Create;
SetLegendPosInternal(TNeoChartLegendPos.None);
SetTooltipModeInternal(TNeoChartTooltipMode.None);
ChartPadding(4);
FData          := TList<Double>.Create;
FKind          := TNeoChartSparklineKind.Area;
FColor         := TAlphaColors.Null;
FThickness     := 2.2;
FHighlightLast := True;
End;

Destructor TNeoSparklineChart.Destroy;
Begin
FData.Free;
Inherited Destroy;
End;

Procedure TNeoSparklineChart.PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LN       : Integer;
   Li       : Integer;
   LMinV    : Double;
   LMaxV    : Double;
   LRng     : Double;
   LClr     : TAlphaColor;
   LPts     : TArray<TPointF>;
   LPath    : ISkPath;
   LBld     : ISkPathBuilder;
   LSlotW   : Single;
   LBarW    : Single;
   LBarH    : Single;
   LRect    : TRectF;
   LIsNeu   : Boolean;
   LTok     : TNeoNeuTokens;
   LBarRects: TArray<TRectF>;
   LBarClr  : TAlphaColor;
   LLightC  : TAlphaColor;
   LDarkC   : TAlphaColor;
   LRadius  : Single;
Begin
LN := FData.Count;
If LN = 0 Then Exit;
LIsNeu := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
If LIsNeu Then
   LTok := TNeoNeu.ActiveTokens;
LClr  := ResolveChartColor(0, FColor);
LMinV := FData[0];
LMaxV := FData[0];
For Li := 1 To LN - 1 Do
   Begin
   LMinV := Min(LMinV, FData[Li]);
   LMaxV := Max(LMaxV, FData[Li]);
   End;
If FKind = TNeoChartSparklineKind.Bar Then
   If LMinV > 0 Then LMinV := 0;
LRng := Max(1e-6, LMaxV - LMinV);

If FKind = TNeoChartSparklineKind.Bar Then
   Begin
   LSlotW := aPlotRect.Width / LN;
   If LIsNeu Then
      LBarW := Max(3, LSlotW * 0.64)
   Else
      LBarW := Max(2, LSlotW * 0.72);
   LRadius := Min(4.0, LBarW * 0.35);

   If LIsNeu Then
      Begin
      SetLength(LBarRects, LN);
      For Li := 0 To LN - 1 Do
         Begin
         LBarH := Max(4, ((FData[Li] - LMinV) / LRng) * (aPlotRect.Height - 4) * aAnim);
         LBarRects[Li] := RectF(
            aPlotRect.Left + Li * LSlotW + (LSlotW - LBarW) * 0.5,
            aPlotRect.Bottom - 2 - LBarH,
            aPlotRect.Left + Li * LSlotW + (LSlotW + LBarW) * 0.5,
            aPlotRect.Bottom - 2);
         End;

      { Pass 1: Sombras externas de todas as barras }
      For Li := 0 To LN - 1 Do
         TNeoNeu.DrawRaisedShadowsOnly(aCanvas, LBarRects[Li], LRadius, LRadius, LRadius, LRadius, TNeoNeuDepth.ndSubtle);

      { Pass 2: Superfície 3D convexa das barras }
      FFillPaint.ImageFilter := Nil;
      For Li := 0 To LN - 1 Do
         Begin
         If FHighlightLast And (Li = LN - 1) Then
            LBarClr := LClr
         Else
            LBarClr := ChartWithAlpha(LClr, 195);
         LLightC := ChartBlendColor(LBarClr, TAlphaColors.White, 0.24);
         LDarkC  := ChartBlendColor(LBarClr, TAlphaColors.Black, 0.16);
         FFillPaint.Shader := TSkShader.MakeGradientLinear(
            TPointF.Create(LBarRects[Li].Left, LBarRects[Li].Top),
            TPointF.Create(LBarRects[Li].Right, LBarRects[Li].Bottom),
            [LLightC, LBarClr, LDarkC],
            [0.0, 0.45, 1.0],
            TSkTileMode.Clamp);
         aCanvas.DrawRoundRect(LBarRects[Li], LRadius, LRadius, FFillPaint);
         End;
      FFillPaint.Shader := Nil;
      Exit;
      End;

   FFillPaint.Shader      := Nil;
   FFillPaint.ImageFilter := Nil;
   For Li := 0 To LN - 1 Do
      Begin
      LBarH := Max(2, ((FData[Li] - LMinV) / LRng) * aPlotRect.Height * aAnim);
      LRect := RectF(
         aPlotRect.Left + Li * LSlotW + (LSlotW - LBarW) * 0.5,
         aPlotRect.Bottom - LBarH,
         aPlotRect.Left + Li * LSlotW + (LSlotW + LBarW) * 0.5,
         aPlotRect.Bottom);
      If FHighlightLast And (Li = LN - 1) Then
         FFillPaint.Color := LClr
      Else
         FFillPaint.Color := ChartWithAlpha(LClr, 170);
      aCanvas.DrawRoundRect(LRect, 2.5, 2.5, FFillPaint);
      End;
   Exit;
   End;

If LN < 2 Then Exit;
SetLength(LPts, LN);
For Li := 0 To LN - 1 Do
   Begin
   LPts[Li].X := aPlotRect.Left + 4 + (Li / (LN - 1)) * Max(1, aPlotRect.Width - 8);
   LPts[Li].Y := aPlotRect.Bottom - ((FData[Li] - LMinV) / LRng) * Max(1, aPlotRect.Height - 10) * aAnim - 5;
   End;

LPath := BuildMonotonicSpline(LPts, FPathBuilder);

If FKind = TNeoChartSparklineKind.Area Then
   Begin
   LBld := FPathBuilder;
   LBld.AddPath(LPath);
   LBld.LineTo(LPts[LN - 1].X, aPlotRect.Bottom - 2);
   LBld.LineTo(LPts[0].X, aPlotRect.Bottom - 2);
   LBld.Close;

   FFillPaint.ImageFilter := Nil;
   FFillPaint.Shader      := TSkShader.MakeGradientLinear(
      TPointF.Create(0, aPlotRect.Top),
      TPointF.Create(0, aPlotRect.Bottom),
      ChartWithAlpha(LClr, IfThen(LIsNeu, 68, 85)),
      ChartWithAlpha(LClr, 4),
      TSkTileMode.Clamp);
   aCanvas.DrawPath(LBld.Detach, FFillPaint);
   FFillPaint.Shader := Nil;
   End;

FStrokePaint.PathEffect  := Nil;
FStrokePaint.StrokeCap   := TSkStrokeCap.Round;
FStrokePaint.StrokeJoin  := TSkStrokeJoin.Round;

If LIsNeu Then
   Begin
   { Sombra suave sob o tubo 3D }
   FStrokePaint.StrokeWidth := FThickness + 0.8;
   FStrokePaint.Color       := LTok.DarkShadow;
   FStrokePaint.ImageFilter := TSkImageFilter.MakeBlur(2.2, 2.2);
   aCanvas.Save;
   aCanvas.Translate(1.5, 2.2);
   aCanvas.DrawPath(LPath, FStrokePaint);
   aCanvas.Restore;

   { Realce especular superior esquerdo }
   FStrokePaint.StrokeWidth := FThickness + 0.4;
   FStrokePaint.Color       := LTok.LightShadow;
   FStrokePaint.ImageFilter := TSkImageFilter.MakeBlur(1.5, 1.5);
   aCanvas.Save;
   aCanvas.Translate(-0.9, -0.9);
   aCanvas.DrawPath(LPath, FStrokePaint);
   aCanvas.Restore;
   FStrokePaint.ImageFilter := Nil;
   End;

FStrokePaint.StrokeWidth := FThickness;
FStrokePaint.Color       := LClr;
aCanvas.DrawPath(LPath, FStrokePaint);

If LIsNeu Then
   Begin
   { Filete especular fino no topo do tubo }
   FStrokePaint.StrokeWidth := Max(0.9, FThickness * 0.32);
   FStrokePaint.Color       := ChartWithAlpha(TAlphaColors.White, 110);
   aCanvas.Save;
   aCanvas.Translate(-0.4, -0.6);
   aCanvas.DrawPath(LPath, FStrokePaint);
   aCanvas.Restore;
   End;

If FHighlightLast Then
   Begin
   If LIsNeu Then
      Begin
      { Esfera 3D elevada no último ponto }
      FFillPaint.Shader      := Nil;
      FFillPaint.Color       := LTok.DarkShadow;
      FFillPaint.ImageFilter := TSkImageFilter.MakeBlur(2.2, 2.2);
      aCanvas.DrawCircle(LPts[LN - 1].X + 1.4, LPts[LN - 1].Y + 1.8, 4.2, FFillPaint);
      FFillPaint.ImageFilter := Nil;

      LLightC := ChartBlendColor(LClr, TAlphaColors.White, 0.42);
      LDarkC  := ChartBlendColor(LClr, TAlphaColors.Black, 0.22);
      FFillPaint.Shader := TSkShader.MakeGradientRadial(
         TPointF.Create(LPts[LN - 1].X - 1.3, LPts[LN - 1].Y - 1.3),
         5.0,
         [LLightC, LClr, LDarkC],
         [0.0, 0.55, 1.0],
         TSkTileMode.Clamp);
      aCanvas.DrawCircle(LPts[LN - 1].X, LPts[LN - 1].Y, 4.0, FFillPaint);
      FFillPaint.Shader := Nil;
      End
   Else
      Begin
      FFillPaint.Shader := Nil;
      FFillPaint.Color  := LClr;
      aCanvas.DrawCircle(LPts[LN - 1].X, LPts[LN - 1].Y, 3.2, FFillPaint);
      End;
   End;
End;

{ Fluente }

Function TNeoSparklineChart.Kind : TNeoSparklineKindPicker;
Begin
Result := TNeoSparklineKindPicker.Make(Self);
End;

Function TNeoSparklineChart.Color(Const aColor : TAlphaColor) : TNeoSparklineChart;
Begin
FColor := aColor;
InvalidateControl;
Result := Self;
End;

Function TNeoSparklineChart.Thickness(Const aWidth : Single) : TNeoSparklineChart;
Begin
FThickness := Max(1.0, aWidth);
InvalidateControl;
Result := Self;
End;

Function TNeoSparklineChart.HighlightLast(Const aEnabled : Boolean) : TNeoSparklineChart;
Begin
FHighlightLast := aEnabled;
InvalidateControl;
Result := Self;
End;

Function TNeoSparklineChart.Animate(Const aEnabled : Boolean) : TNeoSparklineChart;
Begin
Inherited Animate(aEnabled);
Result := Self;
End;

Function TNeoSparklineChart.Values(Const aValues : TArray<Double>) : TNeoSparklineChart;
Var
   LV : Double;
Begin
FData.Clear;
For LV In aValues Do
   FData.Add(LV);
OnChartDataChanged;
Result := Self;
End;

Function TNeoSparklineChart.Add(Const aValue : Double) : TNeoSparklineChart;
Begin
FData.Add(aValue);
OnChartDataChanged;
Result := Self;
End;

Function TNeoSparklineChart.ClearData : TNeoSparklineChart;
Begin
FData.Clear;
OnChartDataChanged;
Result := Self;
End;

End.
