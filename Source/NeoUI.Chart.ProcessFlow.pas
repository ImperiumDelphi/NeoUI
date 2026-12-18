{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.ProcessFlow — Funil de Conversão & Fluxo de Etapas (Skia Nativo):
  Modo Funnel (trapézios proporcionais com taxa de conversão automática) e modo
  Chevron (responsivo horizontal/vertical), tema Light/Dark e ColorList.
*******************************************************************************}
Unit NeoUI.Chart.ProcessFlow;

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
   TNeoChartProcessFlow = Class;

   TNeoFunnelModePicker = Record
   Private
      FOwner : TNeoChartProcessFlow;
   Public
      Class Function Make(aOwner : TNeoChartProcessFlow) : TNeoFunnelModePicker; Static;
      Function Funnel  : TNeoChartProcessFlow;
      Function Chevron : TNeoChartProcessFlow;
   End;

   TNeoChartProcessFlow = Class(TNeoChartBase)
   Private
      FValues         : TList<TNeoChartPoint>;
      FMode           : TNeoChartFunnelMode;
      FShowConversion : Boolean;
      FHitCache       : TList<TNeoChartHit>;
      Procedure PaintFunnel(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
      Procedure PaintChevron(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
   Protected
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Override;
      Function  HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Mini-DSLs & Fluente }
      Function Mode        : TNeoFunnelModePicker;
      Function Tooltip     : TNeoChartTooltipPicker<TNeoChartProcessFlow>;
      Function ValueFormat : TNeoChartFormatPicker<TNeoChartProcessFlow>;
      Function Title(Const aText : String) : TNeoChartProcessFlow;
      Function Subtitle(Const aText : String) : TNeoChartProcessFlow;
      Function Animate(Const aEnabled : Boolean) : TNeoChartProcessFlow;
      Function ShowConversion(Const aShow : Boolean = True) : TNeoChartProcessFlow;
      Function ClearData : TNeoChartProcessFlow;
      Function Add(Const aLabel : String; Const aValue : Double;
         Const aColor : TAlphaColor = TAlphaColors.Null) : TNeoChartProcessFlow;
      Function OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartProcessFlow;
   End;

Implementation

Uses
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

{ TNeoFunnelModePicker }

Class Function TNeoFunnelModePicker.Make(aOwner : TNeoChartProcessFlow) : TNeoFunnelModePicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoFunnelModePicker.Funnel : TNeoChartProcessFlow;
Begin
FOwner.FMode := TNeoChartFunnelMode.Funnel;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoFunnelModePicker.Chevron : TNeoChartProcessFlow;
Begin
FOwner.FMode := TNeoChartFunnelMode.Chevron;
FOwner.InvalidateControl;
Result := FOwner;
End;

{ TNeoChartProcessFlow }

Constructor TNeoChartProcessFlow.Create;
Begin
Inherited Create;
SetLegendPosInternal(TNeoChartLegendPos.None);
FValues         := TList<TNeoChartPoint>.Create;
FHitCache       := TList<TNeoChartHit>.Create;
FMode           := TNeoChartFunnelMode.Funnel;
FShowConversion := True;
End;

Destructor TNeoChartProcessFlow.Destroy;
Begin
FHitCache.Free;
FValues.Free;
Inherited Destroy;
End;

Procedure TNeoChartProcessFlow.PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Begin
FHitCache.Clear;
If FValues.Count = 0 Then Exit;
If FMode = TNeoChartFunnelMode.Funnel Then
   PaintFunnel(aCanvas, aPlotRect, aAnim)
Else
   PaintChevron(aCanvas, aPlotRect, aAnim);
End;

Procedure TNeoChartProcessFlow.PaintFunnel(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LN         : Integer;
   Li         : Integer;
   LMaxV      : Double;
   LFirstV    : Double;
   LYTop      : Single;
   LTotalH    : Single;
   LStepH     : Single;
   LGap       : Single;
   LCX        : Single;
   LMaxHalfW  : Single;
   LMinHalfW  : Single;
   LY         : TArray<Single>;
   LHW        : TArray<Single>;
   LD         : TArray<Single>;
   LM         : TArray<Single>;
   LRatio     : Single;
   LP0, LP1   : Single;
   LP2, LP3   : Single;
   LQ0, LQ1   : Single;
   LQ2, LQ3   : Single;
   Lt0, Lt1   : Single;
   LSY0, LSY1 : Single;
   LSYC1      : Single;
   LSYC2      : Single;
   LMidHalfW  : Single;
   LMidW      : Single;
   LSegH      : Single;
   LPt        : TNeoChartPoint;
   LClr       : TAlphaColor;
   LBld       : ISkPathBuilder;
   LPaint     : ISkPaint;
   LTxtP      : ISkPaint;
   LFont      : ISkFont;
   LSubFont   : ISkFont;
   LValStr    : String;
   LPct       : Double;
   LLine1     : String;
   LLine2     : String;
   LSingle    : String;
   LTw        : Single;
   LTw1, LTw2 : Single;
   LIsHot     : Boolean;
   LHit       : TNeoChartHit;
   LIsNeu     : Boolean;
   LPaths     : TArray<ISkPath>;
   LSegSY0    : TArray<Single>;
   LSegSY1    : TArray<Single>;
   LSegQ0     : TArray<Single>;
   LSegQ1     : TArray<Single>;
   LSegQ2     : TArray<Single>;
   LSegQ3     : TArray<Single>;
   LDrawClr   : TAlphaColor;

   Function LerpF(Const aA, aB, aT : Single) : Single; Inline;
   Begin
   Result := aA + (aB - aA) * aT;
   End;

   Procedure SubdivideCubic1D(Const aP0, aP1, aP2, aP3, aT0, aT1 : Single;
      Out aQ0, aQ1, aQ2, aQ3 : Single);
   Var
      LA0, LA1, LA2 : Single;
      LB0, LB1, LC0 : Single;
      LU            : Single;
      LD0, LD1, LD2 : Single;
      LE0, LE1      : Single;
   Begin
   LA0 := LerpF(aP0, aP1, aT0);
   LA1 := LerpF(aP1, aP2, aT0);
   LA2 := LerpF(aP2, aP3, aT0);
   LB0 := LerpF(LA0, LA1, aT0);
   LB1 := LerpF(LA1, LA2, aT0);
   LC0 := LerpF(LB0, LB1, aT0);

   If (1.0 - aT0) > 1e-6 Then
      LU := (aT1 - aT0) / (1.0 - aT0)
   Else
      LU := 1.0;

   LD0 := LerpF(LC0, LB1, LU);
   LD1 := LerpF(LB1, LA2, LU);
   LD2 := LerpF(LA2, aP3, LU);
   LE0 := LerpF(LD0, LD1, LU);
   LE1 := LerpF(LD1, LD2, LU);

   aQ0 := LC0;
   aQ1 := LD0;
   aQ2 := LE0;
   aQ3 := LerpF(LE0, LE1, LU);
   End;

Begin
LN    := FValues.Count;
LMaxV := 0;
For Li := 0 To LN - 1 Do
   LMaxV := Max(LMaxV, FValues[Li].Value);
If LMaxV <= 0 Then LMaxV := 1;
LFirstV := Max(1e-6, FValues[0].Value);

LYTop     := aPlotRect.Top + 2.0;
LTotalH   := Max(LN * 26.0, aPlotRect.Height - 4.0);
LStepH    := LTotalH / LN;
LGap      := 3.5;
LCX       := aPlotRect.Left + aPlotRect.Width * 0.5;
LMaxHalfW := (aPlotRect.Width * 0.90) * 0.5;
LMinHalfW := Min(LMaxHalfW * 0.72, Max(56.0, LMaxHalfW * 0.34));

{ 1. Nós verticais e meias-larguras suavizadas para silhueta contínua }
SetLength(LY, LN + 1);
SetLength(LHW, LN + 1);
For Li := 0 To LN Do
   LY[Li] := LYTop + Li * LStepH;

For Li := 0 To LN - 1 Do
   Begin
   LRatio  := Power(EnsureRange(FValues[Li].Value / LMaxV, 0.0, 1.0), 0.75);
   LHW[Li] := (LMinHalfW + LRatio * (LMaxHalfW - LMinHalfW)) * aAnim;
   End;
LHW[LN] := Max(LMinHalfW * 0.82 * aAnim, LHW[LN - 1] * 0.86);

{ 2. Derivadas monotônicas (Fritsch-Carlson) para continuidade C1 sem degraus }
SetLength(LD, LN);
SetLength(LM, LN + 1);
For Li := 0 To LN - 1 Do
   LD[Li] := (LHW[Li + 1] - LHW[Li]) / Max(1.0, LStepH);

LM[0]  := LD[0] * 0.75;
LM[LN] := LD[LN - 1] * 0.55;
For Li := 1 To LN - 1 Do
   Begin
   If (LD[Li - 1] * LD[Li]) <= 0.0 Then
      LM[Li] := 0.0
   Else
      LM[Li] := (2.0 * LD[Li - 1] * LD[Li]) / (LD[Li - 1] + LD[Li]);
   End;

FFillPaint.Shader      := Nil;
FFillPaint.ImageFilter := Nil;
LFont                  := MakeFont(12, True);
LSubFont               := MakeFont(10.5, False);
LIsNeu                 := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;

{ 3. Constrói os paths recortando exatamente a mesma curva contínua }
SetLength(LPaths, LN);
SetLength(LSegSY0, LN);
SetLength(LSegSY1, LN);
SetLength(LSegQ0, LN);
SetLength(LSegQ1, LN);
SetLength(LSegQ2, LN);
SetLength(LSegQ3, LN);
For Li := 0 To LN - 1 Do
   Begin
   LP0 := LHW[Li];
   LP1 := LHW[Li] + LM[Li] * (LStepH / 3.0);
   LP2 := LHW[Li + 1] - LM[Li + 1] * (LStepH / 3.0);
   LP3 := LHW[Li + 1];

   If Li > 0 Then
      Lt0 := EnsureRange((LGap * 0.5) / LStepH, 0.0, 0.25)
   Else
      Lt0 := 0.0;
   If Li < LN - 1 Then
      Lt1 := EnsureRange(1.0 - (LGap * 0.5) / LStepH, 0.75, 1.0)
   Else
      Lt1 := 1.0;

   SubdivideCubic1D(LP0, LP1, LP2, LP3, Lt0, Lt1, LQ0, LQ1, LQ2, LQ3);

   LSY0  := LY[Li] + Lt0 * LStepH;
   LSY1  := LY[Li] + Lt1 * LStepH;
   LSegH := LSY1 - LSY0;
   LSYC1 := LSY0 + LSegH / 3.0;
   LSYC2 := LSY1 - LSegH / 3.0;

   LBld := FPathBuilder;
   LBld.MoveTo(LCX - LQ0, LSY0);
   LBld.LineTo(LCX + LQ0, LSY0);
   LBld.CubicTo(LCX + LQ1, LSYC1, LCX + LQ2, LSYC2, LCX + LQ3, LSY1);
   LBld.LineTo(LCX - LQ3, LSY1);
   LBld.CubicTo(LCX - LQ2, LSYC2, LCX - LQ1, LSYC1, LCX - LQ0, LSY0);
   LBld.Close;

   LPaths[Li]  := LBld.Detach;
   LSegSY0[Li] := LSY0;
   LSegSY1[Li] := LSY1;
   LSegQ0[Li]  := LQ0;
   LSegQ1[Li]  := LQ1;
   LSegQ2[Li]  := LQ2;
   LSegQ3[Li]  := LQ3;
   End;

{ Passe 1 em Neumorphism: sombras externas de todos os estágios atrás do funil inteiro }
If LIsNeu Then
   For Li := 0 To LN - 1 Do
      TNeoNeu.DrawRaisedShapeShadowsOnly(aCanvas, LPaths[Li], TNeoNeuDepth.ndNormal);

{ Passe 2: corpos (3D convexos + chanfro em Neumorphism, ou sólidos em Flat) + rótulos }
For Li := 0 To LN - 1 Do
   Begin
   LPt    := FValues[Li];
   LClr   := ResolveChartColor(Li, LPt.Color);
   LSY0   := LSegSY0[Li];
   LSY1   := LSegSY1[Li];
   LSegH  := LSY1 - LSY0;
   LQ0    := LSegQ0[Li];
   LQ1    := LSegQ1[Li];
   LQ2    := LSegQ2[Li];
   LQ3    := LSegQ3[Li];
   LIsHot := HoverHit.Valid And (HoverHit.PointIndex = Li);

   If LIsHot Then
      LDrawClr := ChartBlendColor(LClr, $FFFFFFFF, 0.16)
   Else
      LDrawClr := LClr;

   If LIsNeu Then
      TNeoNeu.DrawRaisedShapeSurfaceOnly(aCanvas, LPaths[Li], LDrawClr)
   Else
      Begin
      FFillPaint.Color := LDrawClr;
      aCanvas.DrawPath(LPaths[Li], FFillPaint);
      End;

   { 4. Rótulo legível (1 linha quando cabe, ou 2 linhas centralizadas) }
   LValStr := FormatValue(LPt.Value);
   LPct    := (LPt.Value / LFirstV) * 100.0;
   LLine1  := LPt.LabelText;
   If FShowConversion Then
      LLine2 := Format('%s (%.0f%%)', [LValStr, LPct])
   Else
      LLine2 := LValStr;
   LSingle := LLine1 + ' ' + #$00B7 + ' ' + LLine2;

   If ChartIsDarkColor(LClr) Then
      FTextPaint.Color := $FFFFFFFF
   Else
      FTextPaint.Color := $FF111827;

   LMidHalfW := (LQ0 + 3.0 * LQ1 + 3.0 * LQ2 + LQ3) / 8.0;
   LMidW     := Max(28.0, (LMidHalfW * 2.0) - 18.0);
   LTw       := LFont.MeasureText(LSingle);

   If LTw <= LMidW Then
      aCanvas.DrawSimpleText(LSingle, LCX - LTw * 0.5, LSY0 + LSegH * 0.5 + 4.0, LFont, FTextPaint)
   Else If LSegH >= 32.0 Then
      Begin
      LTw1 := LFont.MeasureText(LLine1);
      If LTw1 <= LMidW Then
         aCanvas.DrawSimpleText(LLine1, LCX - LTw1 * 0.5, LSY0 + LSegH * 0.5 - 2.0, LFont, FTextPaint)
      Else
         DrawTextEllipsis(aCanvas, LLine1, LCX - LMidW * 0.5, LSY0 + LSegH * 0.5 - 2.0, LMidW, LFont, FTextPaint);

      LTw2 := LSubFont.MeasureText(LLine2);
      If LTw2 <= LMidW Then
         aCanvas.DrawSimpleText(LLine2, LCX - LTw2 * 0.5, LSY0 + LSegH * 0.5 + 12.0, LSubFont, FTextPaint)
      Else
         DrawTextEllipsis(aCanvas, LLine2, LCX - LMidW * 0.5, LSY0 + LSegH * 0.5 + 12.0, LMidW, LSubFont, FTextPaint);
      End
   Else
      DrawTextEllipsis(aCanvas, LSingle, LCX - LMidW * 0.5, LSY0 + LSegH * 0.5 + 4.0, LMidW, LSubFont, FTextPaint);

   LHit                := TNeoChartHit.Empty;
   LHit.Valid          := True;
   LHit.SeriesIndex    := 0;
   LHit.PointIndex     := Li;
   LHit.LabelText      := LPt.LabelText;
   LHit.Value          := LPt.Value;
   LHit.FormattedValue := LValStr;
   LHit.Percent        := LPct;
   LHit.Color          := LClr;
   LHit.Bounds         := RectF(LCX - Max(LQ0, LQ3), LSY0, LCX + Max(LQ0, LQ3), LSY1);
   LHit.AnchorPoint    := TPointF.Create(LCX, LSY0);
   LHit.TagStr         := LPt.TagStr;
   FHitCache.Add(LHit);
   End;
End;

Procedure TNeoChartProcessFlow.PaintChevron(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LN        : Integer;
   Li        : Integer;
   LSlotW    : Single;
   LGap      : Single;
   LPieceW   : Single;
   LTip      : Single;
   LX, LY    : Single;
   LH        : Single;
   LPt       : TNeoChartPoint;
   LClr      : TAlphaColor;
   LBld      : ISkPathBuilder;
   LPaths    : TArray<ISkPath>;
   LFont     : ISkFont;
   LSubFont  : ISkFont;
   LValStr   : String;
   LIsHot    : Boolean;
   LHit      : TNeoChartHit;
   LIsNeu    : Boolean;
   LTok      : TNeoNeuTokens;
   LDotX     : Single;
   LDotY     : Single;
   LSockR    : TRectF;
   LLightC   : TAlphaColor;
   LDarkC    : TAlphaColor;
Begin
LN := FValues.Count;
{ Se tela estreita (mobile), cai automaticamente para Funil vertical }
If (aPlotRect.Width / Max(1, LN)) < 96 Then
   Begin
   PaintFunnel(aCanvas, aPlotRect, aAnim);
   Exit;
   End;

LIsNeu := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
If LIsNeu Then
   LTok := TNeoNeu.ActiveTokens;

LGap    := IfThen(LIsNeu, 5.0, 0.0);
LSlotW  := (aPlotRect.Width - LGap * Max(0, LN - 1)) / LN;
LPieceW := LSlotW;
LTip    := 12;
LH      := Min(64, aPlotRect.Height - 12);
LY      := aPlotRect.Top + (aPlotRect.Height - LH) * 0.5;

FFillPaint.Shader        := Nil;
FFillPaint.ImageFilter   := Nil;
FStrokePaint.PathEffect  := Nil;
FStrokePaint.StrokeWidth := 1.2;
FStrokePaint.Color       := ThemeBorderColor;
LFont                    := MakeFont(12, True);
LSubFont                 := MakeFont(10.5, False);

{ Pré-constrói todos os polígonos Chevron }
SetLength(LPaths, LN);
For Li := 0 To LN - 1 Do
   Begin
   LX   := aPlotRect.Left + Li * (LSlotW + LGap);
   LBld := FPathBuilder;
   LBld.MoveTo(LX, LY);
   If Li < LN - 1 Then
      Begin
      LBld.LineTo(LX + LPieceW - LTip, LY);
      LBld.LineTo(LX + LPieceW, LY + LH * 0.5);
      LBld.LineTo(LX + LPieceW - LTip, LY + LH);
      End
   Else
      Begin
      LBld.LineTo(LX + LPieceW, LY);
      LBld.LineTo(LX + LPieceW, LY + LH);
      End;
   LBld.LineTo(LX, LY + LH);
   If Li > 0 Then
      LBld.LineTo(LX + LTip, LY + LH * 0.5);
   LBld.Close;
   LPaths[Li] := LBld.Detach;
   End;

{ Pass 1 (Neumorphism): Sombras externas de todos os chevrons sem sobrepor vizinhos }
If LIsNeu Then
   Begin
   For Li := 0 To LN - 1 Do
      TNeoNeu.DrawRaisedShapeShadowsOnly(aCanvas, LPaths[Li], TNeoNeuDepth.ndNormal);
   End;

{ Pass 2: Superfícies, indicadores e textos }
For Li := 0 To LN - 1 Do
   Begin
   LPt    := FValues[Li];
   LClr   := ResolveChartColor(Li, LPt.Color);
   LX     := aPlotRect.Left + Li * (LSlotW + LGap);
   LIsHot := HoverHit.Valid And (HoverHit.PointIndex = Li);

   FFillPaint.Shader      := Nil;
   FFillPaint.ImageFilter := Nil;
   If LIsNeu Then
      Begin
      If LIsHot Then
         FFillPaint.Color := ChartBlendColor(LTok.Surface, LClr, 0.10)
      Else
         FFillPaint.Color := LTok.Surface;
      aCanvas.DrawPath(LPaths[Li], FFillPaint);

      { Filete especular sutil de relevo }
      FStrokePaint.StrokeWidth := 1.0;
      FStrokePaint.Color       := ChartWithAlpha(LTok.LightShadow, 140);
      aCanvas.DrawPath(LPaths[Li], FStrokePaint);
      End
   Else
      Begin
      If LIsHot Then
         FFillPaint.Color := ChartBlendColor(ThemeCardFillColor, LClr, 0.14)
      Else
         FFillPaint.Color := ThemeCardFillColor;
      aCanvas.DrawPath(LPaths[Li], FFillPaint);
      aCanvas.DrawPath(LPaths[Li], FStrokePaint);
      End;

   { Indicador colorido }
   LDotX := LX + IfThen(Li > 0, 26, 20);
   LDotY := LY + LH * 0.5;
   If LIsNeu Then
      Begin
      { Cavidade circular (sulco) + esfera 3D colorida no centro }
      LSockR := RectF(LDotX - 10, LDotY - 10, LDotX + 10, LDotY + 10);
      TNeoNeu.DrawInsetRect(aCanvas, LSockR, 10, TNeoNeuDepth.ndSubtle);

      FFillPaint.Color       := LTok.DarkShadow;
      FFillPaint.ImageFilter := TSkImageFilter.MakeBlur(1.8, 1.8);
      aCanvas.DrawCircle(LDotX + 1.0, LDotY + 1.4, 5.2, FFillPaint);
      FFillPaint.ImageFilter := Nil;

      LLightC := ChartBlendColor(LClr, TAlphaColors.White, 0.42);
      LDarkC  := ChartBlendColor(LClr, TAlphaColors.Black, 0.22);
      FFillPaint.Shader := TSkShader.MakeGradientRadial(
         TPointF.Create(LDotX - 1.5, LDotY - 1.5),
         6.0,
         [LLightC, LClr, LDarkC],
         [0.0, 0.55, 1.0],
         TSkTileMode.Clamp);
      aCanvas.DrawCircle(LDotX, LDotY, 5.0, FFillPaint);
      FFillPaint.Shader := Nil;
      End
   Else
      Begin
      FFillPaint.Color := ChartWithAlpha(LClr, 42);
      aCanvas.DrawCircle(LDotX, LDotY, 11, FFillPaint);
      FFillPaint.Color := LClr;
      aCanvas.DrawCircle(LDotX, LDotY, 5, FFillPaint);
      End;

   LValStr := FormatValue(LPt.Value);
   FTextPaint.Color := ThemeTextColor;
   DrawTextEllipsis(aCanvas, LPt.LabelText, LDotX + 16, LDotY - 3, Max(20, LPieceW - (LDotX - LX) - 24), LFont, FTextPaint);
   FTextPaint.Color := ThemeMutedTextColor;
   DrawTextEllipsis(aCanvas, LValStr, LDotX + 16, LDotY + 13, Max(20, LPieceW - (LDotX - LX) - 24), LSubFont, FTextPaint);

   LHit                := TNeoChartHit.Empty;
   LHit.Valid          := True;
   LHit.SeriesIndex    := 0;
   LHit.PointIndex     := Li;
   LHit.LabelText      := LPt.LabelText;
   LHit.Value          := LPt.Value;
   LHit.FormattedValue := LValStr;
   LHit.Color          := LClr;
   LHit.Bounds         := RectF(LX, LY, LX + LPieceW, LY + LH);
   LHit.AnchorPoint    := TPointF.Create(LX + LPieceW * 0.5, LY);
   LHit.TagStr         := LPt.TagStr;
   FHitCache.Add(LHit);
   End;
End;

Function TNeoChartProcessFlow.HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit;
Var
   Li : Integer;
Begin
Result := TNeoChartHit.Empty;
For Li := 0 To FHitCache.Count - 1 Do
   If FHitCache[Li].Bounds.Contains(aPt) Then
      Exit(FHitCache[Li]);
End;

{ Fluente }

Function TNeoChartProcessFlow.Mode : TNeoFunnelModePicker;
Begin
Result := TNeoFunnelModePicker.Make(Self);
End;

Function TNeoChartProcessFlow.Tooltip : TNeoChartTooltipPicker<TNeoChartProcessFlow>;
Begin
Result := TNeoChartTooltipPicker<TNeoChartProcessFlow>.Make(Self);
End;

Function TNeoChartProcessFlow.ValueFormat : TNeoChartFormatPicker<TNeoChartProcessFlow>;
Begin
Result := TNeoChartFormatPicker<TNeoChartProcessFlow>.Make(Self);
End;

Function TNeoChartProcessFlow.Title(Const aText : String) : TNeoChartProcessFlow;
Begin
Inherited Title(aText);
Result := Self;
End;

Function TNeoChartProcessFlow.Subtitle(Const aText : String) : TNeoChartProcessFlow;
Begin
Inherited Subtitle(aText);
Result := Self;
End;

Function TNeoChartProcessFlow.Animate(Const aEnabled : Boolean) : TNeoChartProcessFlow;
Begin
Inherited Animate(aEnabled);
Result := Self;
End;

Function TNeoChartProcessFlow.ShowConversion(Const aShow : Boolean) : TNeoChartProcessFlow;
Begin
FShowConversion := aShow;
InvalidateControl;
Result := Self;
End;

Function TNeoChartProcessFlow.ClearData : TNeoChartProcessFlow;
Begin
FValues.Clear;
FHitCache.Clear;
OnChartDataChanged;
Result := Self;
End;

Function TNeoChartProcessFlow.Add(Const aLabel : String; Const aValue : Double;
   Const aColor : TAlphaColor) : TNeoChartProcessFlow;
Begin
FValues.Add(TNeoChartPoint.Create(aLabel, aValue, aColor));
OnChartDataChanged;
Result := Self;
End;

Function TNeoChartProcessFlow.OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartProcessFlow;
Begin
Inherited OnSelect(aEvent);
Result := Self;
End;

End.
