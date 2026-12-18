{*******************************************************************************
  NeoUI.Style.Neumorphism - Motor Central de Primitivas Skia para Neumorphism
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Arquitetura Zero-SaveLayer / Zero-Alocação por Frame (60-120 FPS):
  - 6 paletas calibradas (3 Light + 3 Dark: SoftGray, OffWhite, SlateBlue)
  - Primitivas reutilizáveis para todos os widgets (DrawRaisedRect, DrawInsetRect,
    DrawRaisedSphere, DrawGrooveBead, DrawRaisedRing, MakeEngravedIconShader)
  - 100% isolado: nunca interfere em tsFlat ou tsClaymorphism.
*******************************************************************************}
Unit NeoUI.Style.Neumorphism;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.Core;

Type
   TNeoNeuTokens = Record
      Surface       : TAlphaColor;
      SurfaceLight  : TAlphaColor;
      SurfaceDark   : TAlphaColor;
      GrooveFloor   : TAlphaColor;
      LightShadow   : TAlphaColor;
      DarkShadow    : TAlphaColor;
      IconGradStart : TAlphaColor;
      IconGradEnd   : TAlphaColor;
      TextPrimary   : TAlphaColor;
      TextMuted     : TAlphaColor;
      IsDark        : Boolean;
   End;

   TNeoNeu = Class
   Private
      Class Var FFillPaint    : ISkPaint;
      Class Var FShadowPaint  : ISkPaint;
      Class Var FRimPaint     : ISkPaint;
      Class Var FBlurSubtle   : ISkMaskFilter;
      Class Var FBlurNormal   : ISkMaskFilter;
      Class Var FBlurDeep     : ISkMaskFilter;
      Class Var FBlurTight    : ISkMaskFilter;
      Class Var FBlurInner    : ISkMaskFilter;
      Class Procedure EnsureResources; Static;
      Class Function  DepthMultiplier(Const aGlobal, aLocal : TNeoNeuDepth) : Single; Static;
      Class Function  BlurForDepth(Const aDepth : TNeoNeuDepth) : ISkMaskFilter; Static;
      Class Function  MakeRoundRect(Const aRect : TRectF; Const aTL, aTR, aBR, aBL : Single) : ISkRoundRect; Static;
   Public
      Class Function Tokens(Const aPalette : TNeoNeuPalette; Const aDark : Boolean) : TNeoNeuTokens; Overload; Static;
      Class Function ActiveTokens : TNeoNeuTokens; Static;
      Class Function ActiveAccentColor : TAlphaColor; Static;

      { Superfície elevada (cards, botões soltos, dials) — zero SaveLayer }
      Class Procedure DrawRaisedRect(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aTL, aTR, aBR, aBL : Single;
         Const aDepth : TNeoNeuDepth = TNeoNeuDepth.ndNormal;
         Const aSurface : TNeoNeuSurface = TNeoNeuSurface.nsFlat;
         Const aFillOverride : TAlphaColor = TAlphaColors.Null); Overload; Static;
      Class Procedure DrawRaisedRect(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aRadius : Single;
         Const aDepth : TNeoNeuDepth = TNeoNeuDepth.ndNormal;
         Const aSurface : TNeoNeuSurface = TNeoNeuSurface.nsFlat;
         Const aFillOverride : TAlphaColor = TAlphaColors.Null); Overload; Static;

      { Passe 1 / Passe 2 de DrawRaisedRect (para grupos contíguos sem vazamento de sombra entre vizinhos) }
      Class Procedure DrawRaisedShadowsOnly(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aTL, aTR, aBR, aBL : Single;
         Const aDepth : TNeoNeuDepth = TNeoNeuDepth.ndNormal); Static;
      Class Procedure DrawRaisedSurfaceOnly(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aTL, aTR, aBR, aBL : Single;
         Const aSurface : TNeoNeuSurface = TNeoNeuSurface.nsFlat;
         Const aFillOverride : TAlphaColor = TAlphaColors.Null); Static;

      { Cavidade / sulco esculpido para dentro (botão pressionado, sulcos, edits) — zero SaveLayer }
      Class Procedure DrawInsetRect(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aTL, aTR, aBR, aBL : Single;
         Const aDepth : TNeoNeuDepth = TNeoNeuDepth.ndNormal;
         Const aTintColor : TAlphaColor = TAlphaColors.Null;
         Const aTintAmount : Single = 0.0); Overload; Static;
      Class Procedure DrawInsetRect(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aRadius : Single;
         Const aDepth : TNeoNeuDepth = TNeoNeuDepth.ndNormal;
         Const aTintColor : TAlphaColor = TAlphaColors.Null;
         Const aTintAmount : Single = 0.0); Overload; Static;

      { Esfera 3D elevada (bolinha rolando no sulco ou sobre trilha) }
      Class Procedure DrawRaisedSphere(Const aCanvas : ISkCanvas; Const aCenter : TPointF;
         Const aRadius : Single; Const aAccentDot : TAlphaColor = TAlphaColors.Null;
         Const aInsideGroove : Boolean = False); Static;

      { Pequena esfera/marcação flutuando no chão do sulco (PillSelect) }
      Class Procedure DrawGrooveBead(Const aCanvas : ISkCanvas; Const aCenter : TPointF;
         Const aRadius : Single; Const aActiveColor : TAlphaColor = TAlphaColors.Null); Static;

      { Aro circular em relevo (RadioButton) }
      Class Procedure DrawRaisedRing(Const aCanvas : ISkCanvas; Const aCenter : TPointF;
         Const aOuterRadius, aStrokeWidth : Single); Static;

      { Cordão/trilha vetorial 3D em relevo com gradiente Accent (WavyProgress / WavyTracker) }
      Class Procedure DrawRaisedAccentPath(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
         Const aStrokeWidth : Single; Const aAccentOverride : TAlphaColor = TAlphaColors.Null); Static;

      { Arco em sulco escavado para trilhas circulares inativas (WavyProgress Circular) }
      Class Procedure DrawInsetArc(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aStartAngle, aSweepAngle, aThickness : Single); Static;

      { Contorno retangular arredondado em alto-relevo (Edits sem fundo, apenas aro 3D) }
      Class Procedure DrawRaisedOutline(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aRadius, aStrokeWidth : Single;
         Const aDepth : TNeoNeuDepth = TNeoNeuDepth.ndNormal;
         Const aAccentTint : TAlphaColor = TAlphaColors.Null;
         Const aGapLeft : Single = 0; Const aGapRight : Single = 0); Static;

      { Forma vetorial entalhada/gravada na superfície (ex.: estrela vazia do Rating) }
      Class Procedure DrawEngravedShape(Const aCanvas : ISkCanvas; Const aPath : ISkPath); Static;

      { Forma vetorial em alto-relevo 3D com gradiente luminoso (ex.: estrela ativa do Rating) }
      Class Procedure DrawRaisedShape(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
         Const aFillColor : TAlphaColor); Static;
      { Passe 1 / Passe 2 de forma vetorial 3D (para formas contíguas como Funil / Pizza) }
      Class Procedure DrawRaisedShapeShadowsOnly(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
         Const aDepth : TNeoNeuDepth = TNeoNeuDepth.ndNormal); Static;
      Class Procedure DrawRaisedShapeSurfaceOnly(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
         Const aFillColor : TAlphaColor); Static;

      { Forma vetorial preenchida apenas com gradiente luminoso (encaixada em molde entalhado) }
      Class Procedure DrawGradientShape(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
         Const aFillColor : TAlphaColor); Static;

      { Shader diagonal para ícones / checkmarks gravados (estilo referência) }
      Class Function MakeEngravedIconShader(Const aRect : TRectF; Const aPressed : Boolean = False;
         Const aAccentColor : TAlphaColor = TAlphaColors.Null) : ISkShader; Static;
   End;

Implementation

Uses
   NeoUI.Theme;

{ TNeoNeu }

Class Procedure TNeoNeu.EnsureResources;
Begin
If FFillPaint = Nil Then
   Begin
   FFillPaint           := TSkPaint.Create;
   FFillPaint.AntiAlias := True;
   FFillPaint.Style     := TSkPaintStyle.Fill;
   End;
If FShadowPaint = Nil Then
   Begin
   FShadowPaint           := TSkPaint.Create;
   FShadowPaint.AntiAlias := True;
   FShadowPaint.Style     := TSkPaintStyle.Fill;
   End;
If FRimPaint = Nil Then
   Begin
   FRimPaint           := TSkPaint.Create;
   FRimPaint.AntiAlias := True;
   FRimPaint.Style     := TSkPaintStyle.Stroke;
   FRimPaint.StrokeCap := TSkStrokeCap.Round;
   FRimPaint.StrokeJoin:= TSkStrokeJoin.Round;
   End;
If FBlurSubtle = Nil Then
   FBlurSubtle := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 2.6);
If FBlurNormal = Nil Then
   FBlurNormal := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 3.8);
If FBlurDeep = Nil Then
   FBlurDeep := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 5.8);
If FBlurTight = Nil Then
   FBlurTight := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 1.8);
If FBlurInner = Nil Then
   FBlurInner := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 2.6);
End;

Class Function TNeoNeu.Tokens(Const aPalette : TNeoNeuPalette; Const aDark : Boolean) : TNeoNeuTokens;
Begin
Result.IsDark := aDark;
Case aPalette Of
   TNeoNeuPalette.npOffWhite:
      If aDark Then
         Begin
         Result.Surface       := $FF262421;
         Result.SurfaceLight  := $FF302D29;
         Result.SurfaceDark   := $FF1E1C19;
         Result.GrooveFloor   := $FF1B1917;
         Result.LightShadow   := $B0393530;
         Result.DarkShadow    := $D812100E;
         Result.IconGradStart := $FFA8A29E;
         Result.IconGradEnd   := $FF57534E;
         Result.TextPrimary   := $FFF5F5F4;
         Result.TextMuted     := $FFA8A29E;
         End
      Else
         Begin
         Result.Surface       := $FFECEAE4;
         Result.SurfaceLight  := $FFF4F2ED;
         Result.SurfaceDark   := $FFE2DFD7;
         Result.GrooveFloor   := $FFDFDCD4;
         Result.LightShadow   := $FAFFFFFF;
         Result.DarkShadow    := $DCA8A194;
         Result.IconGradStart := $FF6B655D;
         Result.IconGradEnd   := $FFCBC5BA;
         Result.TextPrimary   := $FF292524;
         Result.TextMuted     := $FF78716C;
         End;

   TNeoNeuPalette.npSlateBlue:
      If aDark Then
         Begin
         Result.Surface       := $FF162235;
         Result.SurfaceLight  := $FF1F2F48;
         Result.SurfaceDark   := $FF0F1827;
         Result.GrooveFloor   := $FF0C1421;
         Result.LightShadow   := $B8283C5C;
         Result.DarkShadow    := $E2080E18;
         Result.IconGradStart := $FF8EB0DA;
         Result.IconGradEnd   := $FF3D5678;
         Result.TextPrimary   := $FFF1F5F9;
         Result.TextMuted     := $FF94ADC8;
         End
      Else
         Begin
         Result.Surface       := $FFD2DFEE;
         Result.SurfaceLight  := $FFE2ECF7;
         Result.SurfaceDark   := $FFC1D2E6;
         Result.GrooveFloor   := $FFBCCEE3;
         Result.LightShadow   := $F5F4F9FF;
         Result.DarkShadow    := $DC7D96B8;
         Result.IconGradStart := $FF334E6E;
         Result.IconGradEnd   := $FF9CB4D1;
         Result.TextPrimary   := $FF0F1D33;
         Result.TextMuted     := $FF506885;
         End;
Else { npSoftGray }
   If aDark Then
      Begin
      Result.Surface       := $FF242528;
      Result.SurfaceLight  := $FF2F3135;
      Result.SurfaceDark   := $FF1C1D20;
      Result.GrooveFloor   := $FF18191C;
      Result.LightShadow   := $B53A3C42;
      Result.DarkShadow    := $DE101113;
      Result.IconGradStart := $FFA1A6B0;
      Result.IconGradEnd   := $FF52565E;
      Result.TextPrimary   := $FFF3F4F6;
      Result.TextMuted     := $FF9CA3AF;
      End
   Else
      Begin
      Result.Surface       := $FFE2E4E8;
      Result.SurfaceLight  := $FFECEEF1;
      Result.SurfaceDark   := $FFD6D9DF;
      Result.GrooveFloor   := $FFD2D5DC;
      Result.LightShadow   := $FAFFFFFF;
      Result.DarkShadow    := $DC9FA4AE;
      Result.IconGradStart := $FF5F6570;
      Result.IconGradEnd   := $FFC3C7D0;
      Result.TextPrimary   := $FF1F242D;
      Result.TextMuted     := $FF686F7A;
      End;
   End;
End;

Class Function TNeoNeu.ActiveTokens : TNeoNeuTokens;
Begin
Result := Tokens(NeoTheme.Neumorphism.Palette, NeoTheme.Mode = TNeoThemeMode.tmDark);
End;

Class Function TNeoNeu.ActiveAccentColor : TAlphaColor;
Begin
Result := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
If Result = TAlphaColors.Null Then
   Result := $FF2563EB;
End;

Class Function TNeoNeu.DepthMultiplier(Const aGlobal, aLocal : TNeoNeuDepth) : Single;
Var
   LG, LL : Single;
Begin
Case aGlobal Of
   TNeoNeuDepth.ndSubtle: LG := 0.75;
   TNeoNeuDepth.ndDeep:   LG := 1.30;
Else
   LG := 1.0;
   End;
Case aLocal Of
   TNeoNeuDepth.ndSubtle: LL := 0.72;
   TNeoNeuDepth.ndDeep:   LL := 1.28;
Else
   LL := 1.0;
   End;
Result := LG * LL;
End;

Class Function TNeoNeu.BlurForDepth(Const aDepth : TNeoNeuDepth) : ISkMaskFilter;
Begin
EnsureResources;
Case aDepth Of
   TNeoNeuDepth.ndSubtle: Result := FBlurSubtle;
   TNeoNeuDepth.ndDeep:   Result := FBlurDeep;
Else
   Result := FBlurNormal;
   End;
End;

Class Function TNeoNeu.MakeRoundRect(Const aRect : TRectF; Const aTL, aTR, aBR, aBL : Single) : ISkRoundRect;
Var
   LRadii : TSkRoundRectRadii;
   LMaxR  : Single;
Begin
LMaxR := Min(aRect.Width, aRect.Height) * 0.5;
LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(Min(LMaxR, Max(0, aTL)), Min(LMaxR, Max(0, aTL)));
LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(Min(LMaxR, Max(0, aTR)), Min(LMaxR, Max(0, aTR)));
LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(Min(LMaxR, Max(0, aBR)), Min(LMaxR, Max(0, aBR)));
LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(Min(LMaxR, Max(0, aBL)), Min(LMaxR, Max(0, aBL)));
Result := TSkRoundRect.Create;
Result.SetRect(aRect, LRadii);
End;

Class Procedure TNeoNeu.DrawRaisedShadowsOnly(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aTL, aTR, aBR, aBL : Single; Const aDepth : TNeoNeuDepth);
Var
   LT   : TNeoNeuTokens;
   LMul : Single;
   LOff : Single;
   LRR  : ISkRoundRect;
Begin
If (aRect.Width <= 1) Or (aRect.Height <= 1) Then
   Exit;
EnsureResources;
LT   := ActiveTokens;
LMul := DepthMultiplier(NeoTheme.Neumorphism.Depth, aDepth);
LOff := EnsureRange(3.5 * LMul, 1.8, 7.0);
LRR  := MakeRoundRect(aRect, aTL, aTR, aBR, aBL);

FShadowPaint.Style      := TSkPaintStyle.Fill;
FShadowPaint.AlphaF     := 1.0;
FShadowPaint.MaskFilter := BlurForDepth(aDepth);

{ 1. Sombra clara topo-esquerda }
FShadowPaint.Color := LT.LightShadow;
aCanvas.Save;
Try
   aCanvas.Translate(-LOff, -LOff);
   aCanvas.DrawRoundRect(LRR, FShadowPaint);
Finally
   aCanvas.Restore;
   End;

{ 2. Sombra escura base-direita }
FShadowPaint.Color := LT.DarkShadow;
aCanvas.Save;
Try
   aCanvas.Translate(LOff, LOff);
   aCanvas.DrawRoundRect(LRR, FShadowPaint);
Finally
   aCanvas.Restore;
   End;
End;

Class Procedure TNeoNeu.DrawRaisedSurfaceOnly(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aTL, aTR, aBR, aBL : Single; Const aSurface : TNeoNeuSurface;
   Const aFillOverride : TAlphaColor);
Var
   LT    : TNeoNeuTokens;
   LRR   : ISkRoundRect;
   LBase : TAlphaColor;
   LTop  : TAlphaColor;
   LBot  : TAlphaColor;
Begin
If (aRect.Width <= 1) Or (aRect.Height <= 1) Then
   Exit;
EnsureResources;
LT  := ActiveTokens;
LRR := MakeRoundRect(aRect, aTL, aTR, aBR, aBL);

If aFillOverride <> TAlphaColors.Null Then
   LBase := aFillOverride
Else
   LBase := LT.Surface;

FFillPaint.Style  := TSkPaintStyle.Fill;
FFillPaint.AlphaF := 1.0;
FFillPaint.Shader := Nil;
FFillPaint.Color  := LBase;
If aSurface = TNeoNeuSurface.nsConvex Then
   Begin
   If aFillOverride <> TAlphaColors.Null Then
      Begin
      LTop := TNeoColors.Blend(TAlphaColors.White, LBase, 0.28);
      LBot := TNeoColors.Blend(TAlphaColors.Black, LBase, 0.24);
      FFillPaint.Shader := TSkShader.MakeGradientLinear(
         aRect.TopLeft, aRect.BottomRight, [LTop, LBase, LBot], [0.0, 0.50, 1.0], TSkTileMode.Clamp);
      End
   Else
      Begin
      LTop := LT.SurfaceLight;
      LBot := LT.SurfaceDark;
      FFillPaint.Shader := TSkShader.MakeGradientLinear(
         aRect.TopLeft, aRect.BottomRight, [LTop, LBot], [0.0, 1.0], TSkTileMode.Clamp);
      End;
   End
Else If aSurface = TNeoNeuSurface.nsConcave Then
   Begin
   If aFillOverride <> TAlphaColors.Null Then
      Begin
      LTop := TNeoColors.Blend(TAlphaColors.Black, LBase, 0.16);
      LBot := TNeoColors.Blend(TAlphaColors.White, LBase, 0.18);
      End
   Else
      Begin
      LTop := LT.SurfaceDark;
      LBot := LT.SurfaceLight;
      End;
   FFillPaint.Shader := TSkShader.MakeGradientLinear(
      aRect.TopLeft, aRect.BottomRight, [LTop, LBot], [0.0, 1.0], TSkTileMode.Clamp);
   End;
aCanvas.DrawRoundRect(LRR, FFillPaint);
FFillPaint.Shader := Nil;

{ 4. Chanfro especular sutil de 1px (nitidez escultórica da borda elevada) }
FRimPaint.Style       := TSkPaintStyle.Stroke;
FRimPaint.StrokeWidth := 1.0;
FRimPaint.AlphaF      := 1.0;
If aFillOverride <> TAlphaColors.Null Then
   FRimPaint.Shader := TSkShader.MakeGradientLinear(
      aRect.TopLeft, aRect.BottomRight,
      [TNeoColors.WithAlpha(TAlphaColors.White, 0.42),
       TAlphaColors.Null,
       TNeoColors.WithAlpha(TAlphaColors.Black, 0.24)],
      [0.0, 0.48, 1.0], TSkTileMode.Clamp)
Else If LT.IsDark Then
   FRimPaint.Shader := TSkShader.MakeGradientLinear(
      aRect.TopLeft, aRect.BottomRight,
      [TNeoColors.WithAlpha(TAlphaColors.White, 0.14),
       TAlphaColors.Null,
       TNeoColors.WithAlpha(TAlphaColors.Black, 0.22)],
      [0.0, 0.45, 1.0], TSkTileMode.Clamp)
Else
   FRimPaint.Shader := TSkShader.MakeGradientLinear(
      aRect.TopLeft, aRect.BottomRight,
      [TNeoColors.WithAlpha(TAlphaColors.White, 0.65),
       TAlphaColors.Null,
       TNeoColors.WithAlpha(LT.DarkShadow, 0.22)],
      [0.0, 0.48, 1.0], TSkTileMode.Clamp);
aCanvas.DrawRoundRect(
   MakeRoundRect(
      RectF(aRect.Left + 0.5, aRect.Top + 0.5, aRect.Right - 0.5, aRect.Bottom - 0.5),
      Max(0, aTL - 0.5), Max(0, aTR - 0.5), Max(0, aBR - 0.5), Max(0, aBL - 0.5)),
   FRimPaint);
FRimPaint.Shader := Nil;
End;

Class Procedure TNeoNeu.DrawRaisedRect(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aTL, aTR, aBR, aBL : Single; Const aDepth : TNeoNeuDepth;
   Const aSurface : TNeoNeuSurface; Const aFillOverride : TAlphaColor);
Begin
If (aRect.Width <= 1) Or (aRect.Height <= 1) Then
   Exit;
DrawRaisedShadowsOnly(aCanvas, aRect, aTL, aTR, aBR, aBL, aDepth);
DrawRaisedSurfaceOnly(aCanvas, aRect, aTL, aTR, aBR, aBL, aSurface, aFillOverride);
End;

Class Procedure TNeoNeu.DrawRaisedRect(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aRadius : Single; Const aDepth : TNeoNeuDepth;
   Const aSurface : TNeoNeuSurface; Const aFillOverride : TAlphaColor);
Begin
DrawRaisedRect(aCanvas, aRect, aRadius, aRadius, aRadius, aRadius, aDepth, aSurface, aFillOverride);
End;

Class Procedure TNeoNeu.DrawInsetRect(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aTL, aTR, aBR, aBL : Single; Const aDepth : TNeoNeuDepth;
   Const aTintColor : TAlphaColor; Const aTintAmount : Single);
Var
   LT      : TNeoNeuTokens;
   LMul    : Single;
   LOff    : Single;
   LStroke : Single;
   LRR     : ISkRoundRect;
   LOuter  : ISkRoundRect;
   LFloor  : TAlphaColor;
   LExpand : TRectF;
Begin
If (aRect.Width <= 1) Or (aRect.Height <= 1) Then
   Exit;
EnsureResources;
LT      := ActiveTokens;
LMul    := DepthMultiplier(NeoTheme.Neumorphism.Depth, aDepth);
LOff    := EnsureRange(2.6 * LMul, 1.4, 5.0);
LStroke := EnsureRange(3.4 * LMul, 2.0, 6.0);
LRR     := MakeRoundRect(aRect, aTL, aTR, aBR, aBL);

LFloor := LT.GrooveFloor;
If (aTintColor <> TAlphaColors.Null) And (aTintAmount > 0.001) Then
   LFloor := TNeoColors.Blend(aTintColor, LFloor, EnsureRange(aTintAmount, 0.0, 1.0));

{ 1. Chão da cavidade / sulco }
FFillPaint.Style  := TSkPaintStyle.Fill;
FFillPaint.AlphaF := 1.0;
FFillPaint.Shader := Nil;
FFillPaint.Color  := LFloor;
aCanvas.DrawRoundRect(LRR, FFillPaint);

{ 2. Paredes internas com sombra escura topo-esquerda e brilho base-direita (zero SaveLayer!) }
LExpand := aRect;
LExpand.Inflate(LStroke * 0.45, LStroke * 0.45);
LOuter := MakeRoundRect(LExpand, aTL + LStroke * 0.3, aTR + LStroke * 0.3,
   aBR + LStroke * 0.3, aBL + LStroke * 0.3);

aCanvas.Save;
Try
   aCanvas.ClipRoundRect(LRR, TSkClipOp.Intersect, True);
   FRimPaint.StrokeWidth := LStroke;
   FRimPaint.MaskFilter  := FBlurInner;

   { Sombra interna topo-esquerda }
   FRimPaint.Color := LT.DarkShadow;
   aCanvas.Save;
   Try
      aCanvas.Translate(LOff, LOff);
      aCanvas.DrawRoundRect(LOuter, FRimPaint);
   Finally
      aCanvas.Restore;
      End;

   { Brilho interno base-direita }
   FRimPaint.Color := LT.LightShadow;
   aCanvas.Save;
   Try
      aCanvas.Translate(-LOff, -LOff);
      aCanvas.DrawRoundRect(LOuter, FRimPaint);
   Finally
      aCanvas.Restore;
      End;
Finally
   aCanvas.Restore;
   End;
End;

Class Procedure TNeoNeu.DrawInsetRect(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aRadius : Single; Const aDepth : TNeoNeuDepth;
   Const aTintColor : TAlphaColor; Const aTintAmount : Single);
Begin
DrawInsetRect(aCanvas, aRect, aRadius, aRadius, aRadius, aRadius, aDepth, aTintColor, aTintAmount);
End;

Class Procedure TNeoNeu.DrawRaisedSphere(Const aCanvas : ISkCanvas; Const aCenter : TPointF;
   Const aRadius : Single; Const aAccentDot : TAlphaColor; Const aInsideGroove : Boolean);
Var
   LT       : TNeoNeuTokens;
   LOff     : Single;
   LSpecPt  : TPointF;
   LSpecCol : TAlphaColor;
Begin
If aRadius <= 1.5 Then
   Exit;
EnsureResources;
LT := ActiveTokens;

{ 1. Sombra projetada da esfera }
If aInsideGroove Then
   Begin
   LOff := Max(1.2, aRadius * 0.16);
   FShadowPaint.MaskFilter := FBlurTight;
   FShadowPaint.Color      := LT.DarkShadow;
   aCanvas.DrawCircle(PointF(aCenter.X + LOff, aCenter.Y + LOff), aRadius * 0.96, FShadowPaint);
   End
Else
   Begin
   LOff := Max(2.0, aRadius * 0.24);
   FShadowPaint.MaskFilter := FBlurSubtle;
   FShadowPaint.Color      := LT.LightShadow;
   aCanvas.DrawCircle(PointF(aCenter.X - LOff, aCenter.Y - LOff), aRadius * 0.94, FShadowPaint);
   FShadowPaint.Color      := LT.DarkShadow;
   aCanvas.DrawCircle(PointF(aCenter.X + LOff, aCenter.Y + LOff), aRadius * 0.96, FShadowPaint);
   End;

{ 2. Corpo 3D da esfera com gradiente radial especular }
LSpecPt := PointF(aCenter.X - aRadius * 0.32, aCenter.Y - aRadius * 0.32);
If LT.IsDark Then
   LSpecCol := TNeoColors.Blend(TAlphaColors.White, LT.SurfaceLight, 0.16)
Else
   LSpecCol := $FFFFFFFF;

FFillPaint.Shader := TSkShader.MakeGradientRadial(
   LSpecPt, aRadius * 1.45,
   [LSpecCol, LT.Surface, LT.SurfaceDark],
   [0.0, 0.55, 1.0],
   TSkTileMode.Clamp);
FFillPaint.Color := LT.Surface;
aCanvas.DrawCircle(aCenter, aRadius, FFillPaint);
FFillPaint.Shader := Nil;

{ 3. Ponto / micro-LED opcional no centro }
If aAccentDot <> TAlphaColors.Null Then
   Begin
   FFillPaint.Color := aAccentDot;
   aCanvas.DrawCircle(aCenter, Max(2.2, aRadius * 0.28), FFillPaint);
   End;
End;

Class Procedure TNeoNeu.DrawGrooveBead(Const aCanvas : ISkCanvas; Const aCenter : TPointF;
   Const aRadius : Single; Const aActiveColor : TAlphaColor);
Var
   LT    : TNeoNeuTokens;
   LCol  : TAlphaColor;
   LSpec : TAlphaColor;
Begin
If aRadius <= 1.0 Then
   Exit;
EnsureResources;
LT := ActiveTokens;
If aActiveColor <> TAlphaColors.Null Then
   LCol := aActiveColor
Else
   LCol := TNeoColors.Blend(LT.DarkShadow, LT.GrooveFloor, 0.35);

If LT.IsDark Then
   LSpec := TNeoColors.Blend(TAlphaColors.White, LCol, 0.28)
Else
   LSpec := TNeoColors.Blend(TAlphaColors.White, LCol, 0.55);

{ Sombrinha no chão do sulco }
FFillPaint.Shader := Nil;
FFillPaint.Color  := TNeoColors.WithAlpha(LT.DarkShadow, 0.55);
aCanvas.DrawCircle(PointF(aCenter.X + 0.8, aCenter.Y + 0.9), aRadius, FFillPaint);

{ Pequena esfera flutuante }
FFillPaint.Shader := TSkShader.MakeGradientRadial(
   PointF(aCenter.X - aRadius * 0.3, aCenter.Y - aRadius * 0.3), aRadius * 1.4,
   [LSpec, LCol], [0.0, 1.0], TSkTileMode.Clamp);
aCanvas.DrawCircle(aCenter, aRadius, FFillPaint);
FFillPaint.Shader := Nil;
End;

Class Procedure TNeoNeu.DrawRaisedRing(Const aCanvas : ISkCanvas; Const aCenter : TPointF;
   Const aOuterRadius, aStrokeWidth : Single);
Var
   LT      : TNeoNeuTokens;
   LR      : Single;
   LInnerR : Single;
   LOff    : Single;
Begin
If aOuterRadius <= 3.0 Then
   Exit;
EnsureResources;
LT      := ActiveTokens;
LR      := aOuterRadius - aStrokeWidth * 0.5;
LInnerR := Max(2.0, aOuterRadius - aStrokeWidth);
LOff    := Max(1.6, aStrokeWidth * 0.55);

{ 1. Relevo externo do anel }
FShadowPaint.MaskFilter := FBlurTight;
FShadowPaint.Color      := LT.LightShadow;
aCanvas.DrawCircle(PointF(aCenter.X - LOff, aCenter.Y - LOff), aOuterRadius, FShadowPaint);
FShadowPaint.Color      := LT.DarkShadow;
aCanvas.DrawCircle(PointF(aCenter.X + LOff, aCenter.Y + LOff), aOuterRadius, FShadowPaint);

{ 2. Aro sólido elevado }
FFillPaint.Shader := TSkShader.MakeGradientLinear(
   PointF(aCenter.X - aOuterRadius, aCenter.Y - aOuterRadius),
   PointF(aCenter.X + aOuterRadius, aCenter.Y + aOuterRadius),
   [LT.SurfaceLight, LT.SurfaceDark], [0.0, 1.0], TSkTileMode.Clamp);
aCanvas.DrawCircle(aCenter, aOuterRadius, FFillPaint);
FFillPaint.Shader := Nil;

{ 3. Miolo cavado para dar sensação de anel em relevo }
DrawInsetRect(aCanvas,
   TRectF.Create(aCenter.X - LInnerR, aCenter.Y - LInnerR, aCenter.X + LInnerR, aCenter.Y + LInnerR),
   LInnerR, TNeoNeuDepth.ndSubtle);
End;

Class Procedure TNeoNeu.DrawRaisedAccentPath(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
   Const aStrokeWidth : Single; Const aAccentOverride : TAlphaColor);
Var
   LT      : TNeoNeuTokens;
   LBounds : TRectF;
   LAcc    : TAlphaColor;
   LAccTop : TAlphaColor;
   LAccBot : TAlphaColor;
Begin
If (aCanvas = Nil) Or (aPath = Nil) Or (aStrokeWidth <= 0) Then Exit;
EnsureResources;
LT      := ActiveTokens;
LBounds := aPath.Bounds;
If aAccentOverride <> TAlphaColors.Null Then
   LAcc := aAccentOverride
Else
   LAcc := ActiveAccentColor;

LAccTop := TNeoColors.Blend(TAlphaColors.Black, LAcc, 0.12);
LAccBot := TNeoColors.Blend(TAlphaColors.White, LAcc, 0.34);

{ 1. Sombra projetada suave na superfície }
FShadowPaint.Reset;
FShadowPaint.AntiAlias   := True;
FShadowPaint.Style       := TSkPaintStyle.Stroke;
FShadowPaint.StrokeWidth := aStrokeWidth;
FShadowPaint.StrokeCap   := TSkStrokeCap.Round;
FShadowPaint.StrokeJoin  := TSkStrokeJoin.Round;
FShadowPaint.Color       := LT.DarkShadow;
FShadowPaint.AlphaF      := 0.72;
FShadowPaint.MaskFilter  := FBlurTight;
aCanvas.Save;
Try
   aCanvas.Translate(1.8, 2.4);
   aCanvas.DrawPath(aPath, FShadowPaint);
Finally
   aCanvas.Restore;
   End;

{ 2. Realce luminoso superior-esquerdo }
FShadowPaint.Color  := LT.LightShadow;
FShadowPaint.AlphaF := 0.50;
aCanvas.Save;
Try
   aCanvas.Translate(-1.0, -1.2);
   aCanvas.DrawPath(aPath, FShadowPaint);
Finally
   aCanvas.Restore;
   End;
FShadowPaint.MaskFilter := Nil;
FShadowPaint.Style      := TSkPaintStyle.Fill;

{ 3. Corpo principal do cordão com gradiente Accent (mesma linguagem do Rádio/Ponto) }
FFillPaint.Reset;
FFillPaint.AntiAlias   := True;
FFillPaint.Style       := TSkPaintStyle.Stroke;
FFillPaint.StrokeWidth := aStrokeWidth;
FFillPaint.StrokeCap   := TSkStrokeCap.Round;
FFillPaint.StrokeJoin  := TSkStrokeJoin.Round;
FFillPaint.Shader      := TSkShader.MakeGradientLinear(
   PointF(LBounds.Left, LBounds.Top - aStrokeWidth * 0.5),
   PointF(LBounds.Left, LBounds.Bottom + aStrokeWidth * 0.5),
   [LAccTop, LAccBot], [0.0, 1.0], TSkTileMode.Clamp);
aCanvas.DrawPath(aPath, FFillPaint);
FFillPaint.Shader := Nil;

{ 4. Filete especular fino no topo do cordão para volume tubular 3D }
FFillPaint.StrokeWidth := Max(1.0, aStrokeWidth * 0.24);
FFillPaint.Color       := TAlphaColors.White;
FFillPaint.AlphaF      := 0.26;
aCanvas.Save;
Try
   aCanvas.Translate(0, -aStrokeWidth * 0.18);
   aCanvas.DrawPath(aPath, FFillPaint);
Finally
   aCanvas.Restore;
   End;
FFillPaint.AlphaF := 1.0;
FFillPaint.Style  := TSkPaintStyle.Fill;
FShadowPaint.AlphaF := 1.0;
End;

Class Procedure TNeoNeu.DrawInsetArc(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aStartAngle, aSweepAngle, aThickness : Single);
Var
   LT    : TNeoNeuTokens;
   LRect : TRectF;
Begin
If (aCanvas = Nil) Or (aSweepAngle <= 0.5) Or (aThickness <= 0) Then Exit;
EnsureResources;
LT := ActiveTokens;

{ 1. Fundo do sulco curvo }
FFillPaint.Reset;
FFillPaint.AntiAlias   := True;
FFillPaint.Style       := TSkPaintStyle.Stroke;
FFillPaint.StrokeCap   := TSkStrokeCap.Round;
FFillPaint.StrokeWidth := aThickness;
FFillPaint.Color       := LT.GrooveFloor;
aCanvas.DrawArc(aRect, aStartAngle, aSweepAngle, False, FFillPaint);

{ 2. Sombra interna superior-esquerda (profundidade do canal) }
FShadowPaint.Reset;
FShadowPaint.AntiAlias   := True;
FShadowPaint.Style       := TSkPaintStyle.Stroke;
FShadowPaint.StrokeCap   := TSkStrokeCap.Round;
FShadowPaint.StrokeWidth := Max(2.0, aThickness * 0.55);
FShadowPaint.Color       := LT.DarkShadow;
FShadowPaint.AlphaF      := 0.65;
FShadowPaint.MaskFilter  := FBlurTight;
LRect := aRect;
LRect.Offset(-1.0, -1.2);
aCanvas.DrawArc(LRect, aStartAngle, aSweepAngle, False, FShadowPaint);

{ 3. Reflexo luminoso inferior-direito }
FShadowPaint.Color  := LT.LightShadow;
FShadowPaint.AlphaF := 0.85;
LRect := aRect;
LRect.Offset(1.2, 1.4);
aCanvas.DrawArc(LRect, aStartAngle, aSweepAngle, False, FShadowPaint);

FShadowPaint.MaskFilter := Nil;
FShadowPaint.AlphaF     := 1.0;
FShadowPaint.Style      := TSkPaintStyle.Fill;
FFillPaint.AlphaF       := 1.0;
FFillPaint.Style        := TSkPaintStyle.Fill;
End;

Class Procedure TNeoNeu.DrawRaisedOutline(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aRadius, aStrokeWidth : Single; Const aDepth : TNeoNeuDepth;
   Const aAccentTint : TAlphaColor; Const aGapLeft, aGapRight : Single);
Var
   LT       : TNeoNeuTokens;
   LMul     : Single;
   LOff     : Single;
   LBox     : TRectF;
   LR       : Single;
   LRR      : ISkRoundRect;
   LPath    : ISkPath;
   LBuilder : ISkPathBuilder;
   LGapL    : Single;
   LGapR    : Single;
   LTop     : TAlphaColor;
   LBot     : TAlphaColor;
Begin
If (aCanvas = Nil) Or (aRect.Width <= 2) Or (aRect.Height <= 2) Or (aStrokeWidth <= 0) Then Exit;
EnsureResources;
LT   := ActiveTokens;
LMul := DepthMultiplier(NeoTheme.Neumorphism.Depth, aDepth);
LOff := EnsureRange(1.8 * LMul, 1.0, 3.2);

LBox := aRect;
LBox.Inflate(-aStrokeWidth * 0.5, -aStrokeWidth * 0.5);
LR   := EnsureRange(aRadius, 0.0, Min(LBox.Width, LBox.Height) * 0.5);

LPath := Nil;
LRR   := Nil;
If aGapRight > aGapLeft + 1.0 Then
   Begin
   { Caminho aberto com pontas arredondadas (StrokeCap.Round) para a sombra e luz morrerem suavemente }
   LGapL := EnsureRange(aGapLeft,  LBox.Left + LR, LBox.Right - LR);
   LGapR := EnsureRange(aGapRight, LGapL,          LBox.Right - LR);
   LBuilder := TSkPathBuilder.Create;
   LBuilder.MoveTo(LGapR, LBox.Top);
   If LGapR < LBox.Right - LR Then
      LBuilder.LineTo(LBox.Right - LR, LBox.Top);
   If LR > 0.5 Then
      LBuilder.ArcTo(RectF(LBox.Right - 2 * LR, LBox.Top, LBox.Right, LBox.Top + 2 * LR), -90, 90, False);
   LBuilder.LineTo(LBox.Right, LBox.Bottom - LR);
   If LR > 0.5 Then
      LBuilder.ArcTo(RectF(LBox.Right - 2 * LR, LBox.Bottom - 2 * LR, LBox.Right, LBox.Bottom), 0, 90, False);
   LBuilder.LineTo(LBox.Left + LR, LBox.Bottom);
   If LR > 0.5 Then
      LBuilder.ArcTo(RectF(LBox.Left, LBox.Bottom - 2 * LR, LBox.Left + 2 * LR, LBox.Bottom), 90, 90, False);
   LBuilder.LineTo(LBox.Left, LBox.Top + LR);
   If LR > 0.5 Then
      LBuilder.ArcTo(RectF(LBox.Left, LBox.Top, LBox.Left + 2 * LR, LBox.Top + 2 * LR), 180, 90, False);
   If LGapL > LBox.Left + LR Then
      LBuilder.LineTo(LGapL, LBox.Top);
   LPath := LBuilder.Detach;
   End
Else
   LRR := MakeRoundRect(LBox, LR, LR, LR, LR);

{ 1. Sombra escura inferior-direita do aro elevado }
FShadowPaint.Reset;
FShadowPaint.AntiAlias   := True;
FShadowPaint.Style       := TSkPaintStyle.Stroke;
FShadowPaint.StrokeCap   := TSkStrokeCap.Round;
FShadowPaint.StrokeJoin  := TSkStrokeJoin.Round;
FShadowPaint.StrokeWidth := aStrokeWidth;
FShadowPaint.Color       := LT.DarkShadow;
FShadowPaint.AlphaF      := 0.80;
FShadowPaint.MaskFilter  := FBlurTight;
aCanvas.Save;
Try
   aCanvas.Translate(LOff, LOff);
   If LPath <> Nil Then
      aCanvas.DrawPath(LPath, FShadowPaint)
   Else
      aCanvas.DrawRoundRect(LRR, FShadowPaint);
Finally
   aCanvas.Restore;
   End;

{ 2. Realce luminoso superior-esquerdo do aro elevado }
FShadowPaint.Color  := LT.LightShadow;
FShadowPaint.AlphaF := 0.92;
aCanvas.Save;
Try
   aCanvas.Translate(-LOff, -LOff);
   If LPath <> Nil Then
      aCanvas.DrawPath(LPath, FShadowPaint)
   Else
      aCanvas.DrawRoundRect(LRR, FShadowPaint);
Finally
   aCanvas.Restore;
   End;
FShadowPaint.MaskFilter := Nil;
FShadowPaint.AlphaF     := 1.0;
FShadowPaint.Style      := TSkPaintStyle.Fill;

{ 3. Corpo do contorno em alto-relevo }
If aAccentTint <> TAlphaColors.Null Then
   Begin
   LTop := TNeoColors.Blend(aAccentTint, LT.SurfaceLight, 0.55);
   LBot := TNeoColors.Blend(aAccentTint, LT.SurfaceDark,  0.55);
   End
Else
   Begin
   LTop := LT.SurfaceLight;
   LBot := LT.SurfaceDark;
   End;

FFillPaint.Reset;
FFillPaint.AntiAlias   := True;
FFillPaint.Style       := TSkPaintStyle.Stroke;
FFillPaint.StrokeCap   := TSkStrokeCap.Round;
FFillPaint.StrokeJoin  := TSkStrokeJoin.Round;
FFillPaint.StrokeWidth := aStrokeWidth;
FFillPaint.AlphaF      := 1.0;
FFillPaint.Shader      := TSkShader.MakeGradientLinear(
   LBox.TopLeft, LBox.BottomRight, [LTop, LBot], [0.0, 1.0], TSkTileMode.Clamp);
If LPath <> Nil Then
   aCanvas.DrawPath(LPath, FFillPaint)
Else
   aCanvas.DrawRoundRect(LRR, FFillPaint);
FFillPaint.Shader := Nil;
FFillPaint.Style  := TSkPaintStyle.Fill;
End;

Class Procedure TNeoNeu.DrawEngravedShape(Const aCanvas : ISkCanvas; Const aPath : ISkPath);
Var
   LT      : TNeoNeuTokens;
   LBounds : TRectF;
Begin
If (aCanvas = Nil) Or (aPath = Nil) Then Exit;
EnsureResources;
LT      := ActiveTokens;
LBounds := aPath.Bounds;
If LBounds.IsEmpty Then Exit;

{ 1. Realce luminoso inferior-direito (borda do entalhe recebendo luz) }
FShadowPaint.Reset;
FShadowPaint.AntiAlias  := True;
FShadowPaint.Style      := TSkPaintStyle.Fill;
FShadowPaint.Color      := LT.LightShadow;
FShadowPaint.AlphaF     := 0.85;
FShadowPaint.MaskFilter := FBlurTight;
aCanvas.Save;
Try
   aCanvas.Translate(1.0, 1.2);
   aCanvas.DrawPath(aPath, FShadowPaint);
Finally
   aCanvas.Restore;
   End;
FShadowPaint.MaskFilter := Nil;
FShadowPaint.AlphaF     := 1.0;

{ 2. Miolo escavado com gradiente suave do sulco }
FFillPaint.Reset;
FFillPaint.AntiAlias := True;
FFillPaint.Style     := TSkPaintStyle.Fill;
FFillPaint.AlphaF    := 1.0;
FFillPaint.Shader    := TSkShader.MakeGradientLinear(
   LBounds.TopLeft, LBounds.BottomRight,
   [TNeoColors.Blend(LT.DarkShadow, LT.GrooveFloor, 0.32), LT.GrooveFloor],
   [0.0, 1.0], TSkTileMode.Clamp);
aCanvas.DrawPath(aPath, FFillPaint);
FFillPaint.Shader := Nil;

{ 3. Sombra interna sutil no topo-esquerdo do entalhe }
aCanvas.Save;
Try
   aCanvas.ClipPath(aPath, TSkClipOp.Intersect, True);
   FRimPaint.StrokeWidth := 2.0;
   FRimPaint.MaskFilter  := FBlurTight;
   FRimPaint.Color       := LT.DarkShadow;
   FRimPaint.AlphaF      := 0.55;
   aCanvas.Translate(1.0, 1.2);
   aCanvas.DrawPath(aPath, FRimPaint);
Finally
   aCanvas.Restore;
   End;
FRimPaint.AlphaF     := 1.0;
FRimPaint.MaskFilter := Nil;
End;

Class Procedure TNeoNeu.DrawRaisedShape(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
   Const aFillColor : TAlphaColor);
Var
   LT      : TNeoNeuTokens;
   LBounds : TRectF;
   LColor  : TAlphaColor;
   LTop    : TAlphaColor;
   LBot    : TAlphaColor;
Begin
If (aCanvas = Nil) Or (aPath = Nil) Then Exit;
EnsureResources;
LT      := ActiveTokens;
LBounds := aPath.Bounds;
If LBounds.IsEmpty Then Exit;

If aFillColor <> TAlphaColors.Null Then
   LColor := aFillColor
Else
   LColor := ActiveAccentColor;

{ 1. Sombra escura projetada na superfície }
FShadowPaint.Reset;
FShadowPaint.AntiAlias  := True;
FShadowPaint.Style      := TSkPaintStyle.Fill;
FShadowPaint.Color      := LT.DarkShadow;
FShadowPaint.AlphaF     := 0.78;
FShadowPaint.MaskFilter := FBlurTight;
aCanvas.Save;
Try
   aCanvas.Translate(2.0, 2.5);
   aCanvas.DrawPath(aPath, FShadowPaint);
Finally
   aCanvas.Restore;
   End;

{ 2. Realce luminoso superior-esquerdo }
FShadowPaint.Color  := LT.LightShadow;
FShadowPaint.AlphaF := 0.72;
aCanvas.Save;
Try
   aCanvas.Translate(-1.2, -1.4);
   aCanvas.DrawPath(aPath, FShadowPaint);
Finally
   aCanvas.Restore;
   End;
FShadowPaint.MaskFilter := Nil;
FShadowPaint.AlphaF     := 1.0;

{ 3. Corpo 3D com gradiente luminoso da cor ativa }
LTop := TNeoColors.Blend(TAlphaColors.White, LColor, 0.30);
LBot := TNeoColors.Blend(TAlphaColors.Black, LColor, 0.14);
FFillPaint.Reset;
FFillPaint.AntiAlias := True;
FFillPaint.Style     := TSkPaintStyle.Fill;
FFillPaint.AlphaF    := 1.0;
FFillPaint.Shader    := TSkShader.MakeGradientLinear(
   LBounds.TopLeft, LBounds.BottomRight, [LTop, LBot], [0.0, 1.0], TSkTileMode.Clamp);
aCanvas.DrawPath(aPath, FFillPaint);
FFillPaint.Shader := Nil;
End;

Class Procedure TNeoNeu.DrawRaisedShapeShadowsOnly(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
   Const aDepth : TNeoNeuDepth);
Var
   LT   : TNeoNeuTokens;
   LMul : Single;
   LOff : Single;
Begin
If (aCanvas = Nil) Or (aPath = Nil) Then Exit;
EnsureResources;
LT   := ActiveTokens;
LMul := DepthMultiplier(NeoTheme.Neumorphism.Depth, aDepth);
LOff := EnsureRange(3.5 * LMul, 1.8, 7.0);

FShadowPaint.Style      := TSkPaintStyle.Fill;
FShadowPaint.AlphaF     := 1.0;
FShadowPaint.MaskFilter := BlurForDepth(aDepth);

{ 1. Sombra clara topo-esquerda }
FShadowPaint.Color := LT.LightShadow;
aCanvas.Save;
Try
   aCanvas.Translate(-LOff, -LOff);
   aCanvas.DrawPath(aPath, FShadowPaint);
Finally
   aCanvas.Restore;
   End;

{ 2. Sombra escura base-direita }
FShadowPaint.Color := LT.DarkShadow;
aCanvas.Save;
Try
   aCanvas.Translate(LOff, LOff);
   aCanvas.DrawPath(aPath, FShadowPaint);
Finally
   aCanvas.Restore;
   End;
End;

Class Procedure TNeoNeu.DrawRaisedShapeSurfaceOnly(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
   Const aFillColor : TAlphaColor);
Var
   LBnd : TRectF;
   LTop : TAlphaColor;
   LBot : TAlphaColor;
Begin
If (aCanvas = Nil) Or (aPath = Nil) Then Exit;
EnsureResources;
LBnd := aPath.Bounds;
If (LBnd.Width <= 0.5) Or (LBnd.Height <= 0.5) Then Exit;

{ 1. Corpo com gradiente convexo 3D em 3 paradas }
LTop := TNeoColors.Blend(TAlphaColors.White, aFillColor, 0.28);
LBot := TNeoColors.Blend(TAlphaColors.Black, aFillColor, 0.24);
FFillPaint.Style      := TSkPaintStyle.Fill;
FFillPaint.AlphaF     := 1.0;
FFillPaint.MaskFilter := Nil;
FFillPaint.Shader     := TSkShader.MakeGradientLinear(
   LBnd.TopLeft, LBnd.BottomRight, [LTop, aFillColor, LBot], [0.0, 0.50, 1.0], TSkTileMode.Clamp);
aCanvas.DrawPath(aPath, FFillPaint);
FFillPaint.Shader := Nil;

{ 2. Chanfro especular interno de 1px clipado ao contorno do path }
aCanvas.Save;
Try
   aCanvas.ClipPath(aPath, TSkClipOp.Intersect, True);
   FRimPaint.Style       := TSkPaintStyle.Stroke;
   FRimPaint.StrokeWidth := 2.0;
   FRimPaint.AlphaF      := 1.0;
   FRimPaint.MaskFilter  := Nil;
   FRimPaint.Shader      := TSkShader.MakeGradientLinear(
      LBnd.TopLeft, LBnd.BottomRight,
      [TNeoColors.WithAlpha(TAlphaColors.White, 0.45),
       TAlphaColors.Null,
       TNeoColors.WithAlpha(TAlphaColors.Black, 0.26)],
      [0.0, 0.48, 1.0], TSkTileMode.Clamp);
   aCanvas.DrawPath(aPath, FRimPaint);
   FRimPaint.Shader := Nil;
Finally
   aCanvas.Restore;
   End;
End;

Class Procedure TNeoNeu.DrawGradientShape(Const aCanvas : ISkCanvas; Const aPath : ISkPath;
   Const aFillColor : TAlphaColor);
Var
   LBounds : TRectF;
   LColor  : TAlphaColor;
   LTop    : TAlphaColor;
   LBot    : TAlphaColor;
Begin
If (aCanvas = Nil) Or (aPath = Nil) Then Exit;
EnsureResources;
LBounds := aPath.Bounds;
If LBounds.IsEmpty Then Exit;

If aFillColor <> TAlphaColors.Null Then
   LColor := aFillColor
Else
   LColor := ActiveAccentColor;

LTop := TNeoColors.Blend(TAlphaColors.White, LColor, 0.28);
LBot := TNeoColors.Blend(TAlphaColors.Black, LColor, 0.16);
FFillPaint.Reset;
FFillPaint.AntiAlias := True;
FFillPaint.Style     := TSkPaintStyle.Fill;
FFillPaint.AlphaF    := 1.0;
FFillPaint.Shader    := TSkShader.MakeGradientLinear(
   LBounds.TopLeft, LBounds.BottomRight, [LTop, LBot], [0.0, 1.0], TSkTileMode.Clamp);
aCanvas.DrawPath(aPath, FFillPaint);
FFillPaint.Shader := Nil;
End;

Class Function TNeoNeu.MakeEngravedIconShader(Const aRect : TRectF; Const aPressed : Boolean;
   Const aAccentColor : TAlphaColor) : ISkShader;
Var
   LT     : TNeoNeuTokens;
   LStart : TAlphaColor;
   LEnd   : TAlphaColor;
   LAcc   : TAlphaColor;
Begin
LT := ActiveTokens;
If aPressed Then
   Begin
   If aAccentColor <> TAlphaColors.Null Then
      LAcc := aAccentColor
   Else
      LAcc := ActiveAccentColor;
   LStart := TNeoColors.Blend(TAlphaColors.White, LAcc, 0.18);
   LEnd   := TNeoColors.Blend(TAlphaColors.Black, LAcc, 0.16);
   End
Else
   Begin
   LStart := LT.IconGradStart;
   LEnd   := LT.IconGradEnd;
   End;
Result := TSkShader.MakeGradientLinear(
   aRect.TopLeft, aRect.BottomRight,
   [LStart, LEnd], [0.0, 1.0], TSkTileMode.Clamp);
End;

End.
