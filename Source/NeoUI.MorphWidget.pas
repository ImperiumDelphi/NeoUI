unit NeoUI.MorphWidget;

interface

Uses
   System.Types, System.SysUtils, System.Math, System.Math.Vectors,
   System.UITypes,
   System.Generics.Collections,
   System.Skia,
   FMX.Types, NeoUI.Interfaces, NeoUI.Core, NeoUI.CoreControl, NeoUI.CorePath,
   NeoUI.WidgetBase, NeoUI.Shapes.Polygon,
   NeoUI.Morph, NeoUI.Morph.Sequencer, NeoUI.Ani,
   NeoUI.Objects,
   NeoUI.Theme;

Type
   TNeoMorphWidget = Class;

   { Builder Fluente para o MorphWidget }
   TNeoMorphBuilder = Class
   Strict Private
      FWidget : TNeoMorphWidget;
   Public
      Constructor Create(aWidget: TNeoMorphWidget);
      Function From      (aPoly: TNeoRoundedPolygon) : TNeoMorphBuilder;
      Function ToShape   (aPoly: TNeoRoundedPolygon) : TNeoMorphBuilder;
      Function AddShape  (aPoly: TNeoRoundedPolygon) : TNeoMorphBuilder;
      Function Duration  (const aValue: Single)     : TNeoMorphBuilder;
      Function Loop      (aV : Boolean)             : TNeoMorphBuilder;
      Function Reverse   (aV : Boolean)             : TNeoMorphBuilder;
      Function AutoRotate(aV : Boolean)             : TNeoMorphBuilder;
      Function Start                                : TNeoMorphWidget;
   End;

   { Componente de Morphing Nativo (2 ou N formas em sequência contínua) }
   TNeoMorphWidget = Class(TNeoPath)
   Strict Private
      FShapes      : TList<TNeoRoundedPolygon>;
      FSequencer   : TNeoMorphSequencer;
      FDuration    : Single;
      FLoop        : Boolean;
      FReverse     : Boolean;
      FAutoRotate  : Boolean;
      FRotation    : Single;
      FAnimationID : Integer;
      FRotAnimID   : Integer;
      FRunRequested: Boolean;
      FStyleAware  : Boolean;

      { Recursos Skia pré-alocados e cacheados (zero alocação por frame) }
      FFillPaint   : ISkPaint;
      FShadowPaint : ISkPaint;
      FRimPaint    : ISkPaint;
      FOuterBlur   : ISkMaskFilter;
      FInnerBlur   : ISkMaskFilter;
      FBodyShader  : ISkShader;
      FCacheStyle  : TNeoThemeStyle;
      FCacheDark   : Boolean;
      FCacheColor  : TAlphaColor;
      FCacheSize   : Single;
      FCacheValid  : Boolean;

      Function  CreateMorphEngine : TNeoMorph;
      Procedure DoSequencerProcess(aIteration : Integer; aPath : ISkPath);
      Procedure AcceptPath(aPath : ISkPath);
      Procedure HaltEngines;
      Procedure InvalidateStyleCache;
      Procedure EnsureStyleCache(Const aSize : Single; Const aBaseCol : TAlphaColor;
         Const aStyle : TNeoThemeStyle; Const aDark : Boolean);
   Protected
      Function  RequiresBuffer : Boolean; Override;
      Procedure ApplyThemeColors; Override;
      Procedure RenderViewChanged(const aInView : Boolean); Override;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function Morph      : TNeoMorphBuilder;
      Function StyleAware (Const aValue : Boolean = True) : TNeoMorphWidget;

      { Propriedades Fluentes Internas }
      Procedure SetStartShape(aValue: TNeoRoundedPolygon);
      Procedure SetEndShape  (aValue: TNeoRoundedPolygon);
      Procedure AddShapeItem (aValue: TNeoRoundedPolygon);
      Procedure ClearShapes;
      Procedure SetDuration  (Const aValue : Single);
      Procedure SetLoop      (Const aValue : Boolean);
      Procedure SetReverse   (Const aValue : Boolean);
      Procedure SetAutoRotate(Const aValue : Boolean);
      Procedure StartAnimation;
      Procedure StopAnimation;
   End;

implementation

{ TNeoMorphBuilder }

constructor TNeoMorphBuilder.Create(aWidget: TNeoMorphWidget);
begin
FWidget := aWidget;
end;

function TNeoMorphBuilder.From(aPoly: TNeoRoundedPolygon): TNeoMorphBuilder;
begin
FWidget.SetStartShape(aPoly);
Result := Self;
end;

function TNeoMorphBuilder.ToShape(aPoly: TNeoRoundedPolygon): TNeoMorphBuilder;
begin
FWidget.AddShapeItem(aPoly);
Result := Self;
end;

function TNeoMorphBuilder.AddShape(aPoly : TNeoRoundedPolygon) : TNeoMorphBuilder;
begin
FWidget.AddShapeItem(aPoly);
Result := Self;
end;

function TNeoMorphBuilder.Duration(const aValue: Single): TNeoMorphBuilder;
begin
FWidget.SetDuration(aValue);
Result := Self;
end;

function TNeoMorphBuilder.Loop(aV: Boolean): TNeoMorphBuilder;
begin
FWidget.SetLoop(aV);
Result := Self;
end;

function TNeoMorphBuilder.Reverse(aV: Boolean): TNeoMorphBuilder;
begin
FWidget.SetReverse(aV);
Result := Self;
end;

function TNeoMorphBuilder.AutoRotate(aV: Boolean): TNeoMorphBuilder;
begin
FWidget.SetAutoRotate(aV);
Result := Self;
end;

function TNeoMorphBuilder.Start: TNeoMorphWidget;
begin
FWidget.StartAnimation;
Result := FWidget;
Free;
end;

{ TNeoMorphWidget }

constructor TNeoMorphWidget.Create;
begin
Inherited Create;
FShapes      := TList<TNeoRoundedPolygon>.Create;
FSequencer   := Nil;
FDuration    := 1.2; // Padrão M3 Expressive
FLoop        := True;
FReverse     := True;
FAutoRotate  := False;
FRotation    := 0;
FAnimationID  := -1;
FRotAnimID    := -1;
FRunRequested := False;
FStyleAware   := True;
FCacheValid   := False;
FCacheSize    := -1;

FFillPaint           := TSkPaint.Create;
FFillPaint.AntiAlias := True;
FFillPaint.Style     := TSkPaintStyle.Fill;

FShadowPaint           := TSkPaint.Create;
FShadowPaint.AntiAlias := True;
FShadowPaint.Style     := TSkPaintStyle.Fill;

FRimPaint           := TSkPaint.Create;
FRimPaint.AntiAlias := True;
FRimPaint.Style     := TSkPaintStyle.Stroke;
FRimPaint.StrokeCap := TSkStrokeCap.Round;
FRimPaint.StrokeJoin := TSkStrokeJoin.Round;

UseThemeBorder(False);
UseThemeShadows(False);
BorderSize(0);
end;

destructor TNeoMorphWidget.Destroy;
begin
StopAnimation;
InvalidateStyleCache;
FFillPaint   := Nil;
FShadowPaint := Nil;
FRimPaint    := Nil;
FreeAndNil(FShapes);
Inherited;
end;

Function TNeoMorphWidget.RequiresBuffer : Boolean;
Begin
Result := False;
End;

Procedure TNeoMorphWidget.InvalidateStyleCache;
Begin
FCacheValid := False;
FOuterBlur  := Nil;
FInnerBlur  := Nil;
FBodyShader := Nil;
End;

Procedure TNeoMorphWidget.EnsureStyleCache(Const aSize : Single; Const aBaseCol : TAlphaColor;
   Const aStyle : TNeoThemeStyle; Const aDark : Boolean);
Var
   LTopCol : TAlphaColor;
   LBotCol : TAlphaColor;
   LHalf   : Single;
   LCx, LCy: Single;
Begin
If FCacheValid And (FCacheStyle = aStyle) And (FCacheDark = aDark) And
   (FCacheColor = aBaseCol) And (Abs(FCacheSize - aSize) < 1.0) Then
   Exit;

FCacheStyle := aStyle;
FCacheDark  := aDark;
FCacheColor := aBaseCol;
FCacheSize  := aSize;
FCacheValid := True;
FOuterBlur  := Nil;
FInnerBlur  := Nil;
FBodyShader := Nil;

LCx   := PropWidth * 0.5;
LCy   := PropHeight * 0.5;
LHalf := aSize * 0.5;

Case aStyle Of
   TNeoThemeStyle.tsClaymorphism:
      Begin
      FOuterBlur := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, Max(3.0, aSize * 0.095));
      FInnerBlur := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, Max(2.0, aSize * 0.055));
      LTopCol    := TNeoColors.Blend(aBaseCol, TAlphaColors.White, 0.24);
      LBotCol    := TNeoColors.Blend(aBaseCol, TAlphaColors.Black, 0.18);
      FBodyShader := TSkShader.MakeGradientLinear(
         PointF(LCx - LHalf, LCy - LHalf),
         PointF(LCx + LHalf, LCy + LHalf),
         [LTopCol, aBaseCol, LBotCol],
         [0.0, 0.50, 1.0],
         TSkTileMode.Clamp);
      End;

   TNeoThemeStyle.tsNeumorphism:
      Begin
      FOuterBlur := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, Max(3.0, aSize * 0.085));
      If aDark Then
         Begin
         LTopCol := TNeoColors.Blend(aBaseCol, TAlphaColors.White, 0.10);
         LBotCol := TNeoColors.Blend(aBaseCol, TAlphaColors.Black, 0.16);
         End
      Else
         Begin
         LTopCol := TNeoColors.Blend(aBaseCol, TAlphaColors.White, 0.12);
         LBotCol := TNeoColors.Blend(aBaseCol, TAlphaColors.Black, 0.08);
         End;
      FBodyShader := TSkShader.MakeGradientLinear(
         PointF(LCx - LHalf, LCy - LHalf),
         PointF(LCx + LHalf, LCy + LHalf),
         [LTopCol, aBaseCol, LBotCol],
         [0.0, 0.50, 1.0],
         TSkTileMode.Clamp);
      End;
   End;
End;

Function TNeoMorphWidget.StyleAware(Const aValue : Boolean) : TNeoMorphWidget;
Begin
FStyleAware := aValue;
InvalidateStyleCache;
InvalidateControl;
Result := Self;
End;

procedure TNeoMorphWidget.ApplyThemeColors;
begin
Inherited ApplyThemeColors;
If Not FLockFill Then
   FBgColor := NeoTheme.ActiveRole(FRole).Waits.PrimaryColor;
InvalidateStyleCache;
InvalidateControl;
End;

function TNeoMorphWidget.Morph: TNeoMorphBuilder;
begin
Result := TNeoMorphBuilder.Create(Self);
end;

Function TNeoMorphWidget.CreateMorphEngine : TNeoMorph;
Var
   LNormStart, LNormEnd : TNeoRoundedPolygon;
Begin
Result := Nil;
If (FShapes <> Nil) And (FShapes.Count >= 2) And Assigned(FShapes[0]) And Assigned(FShapes[1]) Then
   Begin
   LNormStart := FShapes[0].Normalized;
   LNormEnd   := FShapes[1].Normalized;
   Try
      Result := TNeoMorph.Create(LNormStart, LNormEnd);
   Finally
      LNormStart.Free;
      LNormEnd.Free;
      End;
   End;
End;

Procedure TNeoMorphWidget.AcceptPath(aPath : ISkPath);
Begin
If IsDestroying Or (aPath = Nil) Or (Not FInRenderView) Then Exit;
FBuffer        := Nil;
FNeedUpdate    := False;
FIsDirtyParent := True;
FPathData      := aPath;
Invalidate(Self);
End;

Procedure TNeoMorphWidget.DoSequencerProcess(aIteration : Integer; aPath : ISkPath);
Begin
AcceptPath(aPath);
End;

Procedure TNeoMorphWidget.PaintBackground(Const aCanvas : ISkCanvas);
Var
   LScale      : Single;
   LOffX       : Single;
   LOffY       : Single;
   LStyle      : TNeoThemeStyle;
   LDark       : Boolean;
   LBaseCol    : TAlphaColor;
   LMatrix     : TMatrix;
   LRenderPath : ISkPath;
   LOutOff     : Single;
   LInOff      : Single;
Begin
If (FPathData = Nil) Or (PropWidth <= 0) Or (PropHeight <= 0) Then
   Begin
   Inherited;
   Exit;
   End;

LBaseCol := ResolveRenderBgColor;
If LBaseCol = TAlphaColors.Null Then
   Exit;

If FStyleAware Then
   LStyle := NeoTheme.Style
Else
   LStyle := TNeoThemeStyle.tsFlat;
LDark := NeoTheme.Mode = TNeoThemeMode.tmDark;

LScale := Min(PropWidth, PropHeight);
If LStyle <> TNeoThemeStyle.tsFlat Then
   LScale := LScale * 0.86;
If LScale < 4.0 Then
   Exit;

{ Transforma o path [0..1] para pixels reais para que blurs/sombras fiquem em
  escala real e a fonte de luz permaneça fixa mesmo durante AutoRotate }
If FAutoRotate Then
   LMatrix := TMatrix.CreateTranslation(-0.5, -0.5)
            * TMatrix.CreateRotation(DegToRad(FRotation))
            * TMatrix.CreateScaling(LScale, LScale)
            * TMatrix.CreateTranslation(PropWidth * 0.5, PropHeight * 0.5)
Else
   Begin
   LOffX   := (PropWidth  - LScale) * 0.5;
   LOffY   := (PropHeight - LScale) * 0.5;
   LMatrix := TMatrix.CreateScaling(LScale, LScale)
            * TMatrix.CreateTranslation(LOffX, LOffY);
   End;

LRenderPath := FPathData.Transform(LMatrix);
If LRenderPath = Nil Then
   Exit;

EnsureStyleCache(LScale, LBaseCol, LStyle, LDark);

Case LStyle Of
   TNeoThemeStyle.tsClaymorphism:
      Begin
      LOutOff := Max(3.0, LScale * 0.085);
      LInOff  := Max(2.0, LScale * 0.055);

      { 1. Sombra externa difusa (zero SaveLayer via MaskFilter) }
      FShadowPaint.MaskFilter := FOuterBlur;
      FShadowPaint.Color      := TNeoColors.WithAlpha(
         TNeoColors.Blend(LBaseCol, TAlphaColors.Black, 0.58), 0.42);
      aCanvas.Save;
      Try
         aCanvas.Translate(LOutOff, LOutOff);
         aCanvas.DrawPath(LRenderPath, FShadowPaint);
      Finally
         aCanvas.Restore;
         End;

      { 2. Corpo 3D com gradiente Clay pré-cacheado }
      FFillPaint.Shader := FBodyShader;
      FFillPaint.Color  := LBaseCol;
      FFillPaint.AlphaF := FBgOpacity;
      aCanvas.DrawPath(LRenderPath, FFillPaint);

      { 3. Brilho interno topo-esquerdo + sombra interna base-direita (zero SaveLayer) }
      aCanvas.Save;
      Try
         aCanvas.ClipPath(LRenderPath, TSkClipOp.Intersect, True);
         FRimPaint.StrokeWidth := Max(3.0, LScale * 0.08);
         FRimPaint.MaskFilter  := FInnerBlur;

         { Highlight superior esquerdo }
         FRimPaint.Color := $B0FFFFFF;
         aCanvas.Save;
         Try
            aCanvas.Translate(LInOff, LInOff);
            aCanvas.DrawPath(LRenderPath, FRimPaint);
         Finally
            aCanvas.Restore;
            End;

         { Sombra interna inferior direita }
         FRimPaint.Color := TNeoColors.WithAlpha(
            TNeoColors.Blend(LBaseCol, TAlphaColors.Black, 0.62), 0.46);
         aCanvas.Save;
         Try
            aCanvas.Translate(-LInOff, -LInOff);
            aCanvas.DrawPath(LRenderPath, FRimPaint);
         Finally
            aCanvas.Restore;
            End;
      Finally
         aCanvas.Restore;
         End;
      End;

   TNeoThemeStyle.tsNeumorphism:
      Begin
      LOutOff := Max(3.0, LScale * 0.075);
      FShadowPaint.MaskFilter := FOuterBlur;

      { 1. Sombra clara topo-esquerda (zero SaveLayer) }
      If LDark Then
         FShadowPaint.Color := $28FFFFFF
      Else
         FShadowPaint.Color := $CCFFFFFF;
      aCanvas.Save;
      Try
         aCanvas.Translate(-LOutOff, -LOutOff);
         aCanvas.DrawPath(LRenderPath, FShadowPaint);
      Finally
         aCanvas.Restore;
         End;

      { 2. Sombra escura base-direita (zero SaveLayer) }
      If LDark Then
         FShadowPaint.Color := $99000000
      Else
         FShadowPaint.Color := $400F172A;
      aCanvas.Save;
      Try
         aCanvas.Translate(LOutOff, LOutOff);
         aCanvas.DrawPath(LRenderPath, FShadowPaint);
      Finally
         aCanvas.Restore;
         End;

      { 3. Corpo principal com relevo suave }
      FFillPaint.Shader := FBodyShader;
      FFillPaint.Color  := LBaseCol;
      FFillPaint.AlphaF := FBgOpacity;
      aCanvas.DrawPath(LRenderPath, FFillPaint);
      End;

Else
   Begin
   { tsFlat: caminho ultrarrápido — 1 único DrawPath sem shader nem blur }
   FFillPaint.Shader := Nil;
   FFillPaint.Color  := LBaseCol;
   FFillPaint.AlphaF := FBgOpacity;
   aCanvas.DrawPath(LRenderPath, FFillPaint);
   End;
   End;
End;

Procedure TNeoMorphWidget.RenderViewChanged(const aInView : Boolean);
Begin
Inherited;
If aInView Then
   Begin
   If FRunRequested Then StartAnimation;
   End
Else
   HaltEngines;
End;

procedure TNeoMorphWidget.SetStartShape(aValue: TNeoRoundedPolygon);
begin
FShapes.Clear;
If Assigned(aValue) Then
   FShapes.Add(aValue);
end;

procedure TNeoMorphWidget.SetEndShape(aValue: TNeoRoundedPolygon);
begin
AddShapeItem(aValue);
end;

Procedure TNeoMorphWidget.AddShapeItem(aValue : TNeoRoundedPolygon);
Begin
If Assigned(aValue) Then
   FShapes.Add(aValue);
End;

Procedure TNeoMorphWidget.ClearShapes;
Begin
StopAnimation;
FShapes.Clear;
End;

procedure TNeoMorphWidget.SetDuration(const aValue: Single);
begin
FDuration := aValue;
end;

procedure TNeoMorphWidget.SetLoop(const aValue: Boolean);
begin
FLoop := aValue;
end;

procedure TNeoMorphWidget.SetReverse(const aValue: Boolean);
begin
FReverse := aValue;
end;

procedure TNeoMorphWidget.SetAutoRotate(const aValue: Boolean);
begin
FAutoRotate := aValue;
end;

procedure TNeoMorphWidget.HaltEngines;
begin
If Assigned(FSequencer) Then
   Begin
   FSequencer.Stop;
   FreeAndNil(FSequencer);
   End;
If FRotAnimID <> -1 Then
   Begin
   TNeoAnimator.CancelAnimation(FRotAnimID);
   FRotAnimID := -1;
   End;
If FAnimationID <> -1 Then
   Begin
   TNeoAnimator.CancelAnimation(FAnimationID);
   FAnimationID := -1;
   End;
end;

procedure TNeoMorphWidget.StartAnimation;
Var
   LAni   : TNeoAnimation;
   LMorph : TNeoMorph;
   LPoly  : TNeoRoundedPolygon;
begin
FRunRequested := True;
HaltEngines;
If Not FInRenderView Then Exit;
If (FShapes = Nil) Or (FShapes.Count < 2) Then Exit;

{ Sequência multi-formas (3+ polígonos): usa TNeoMorphSequencer }
If FShapes.Count >= 3 Then
   Begin
   FSequencer           := TNeoMorphSequencer.Create;
   FSequencer.Loop      := FLoop;
   FSequencer.OnProcess := DoSequencerProcess;
   For LPoly In FShapes Do
      If Assigned(LPoly) Then
         FSequencer.Frame(LPoly.Normalized).Duration(FDuration).AniType.InOut.Interpolation.Quartic.Done;
   If FLoop And Assigned(FShapes[0]) Then
      FSequencer.Frame(FShapes[0].Normalized).Duration(FDuration).AniType.InOut.Interpolation.Quartic.Done;

   If FAutoRotate Then
      Begin
      FRotAnimID := TNeoAnimator.Setup
         .StartFrom(0.0)
         .FinishAt(360.0)
         .Duration(Max(1.0, FDuration * 2.5))
         .Loop(True)
         .AnimateFloat(Procedure(aIdx : Integer; aVal : Single)
            Begin
            FRotation := aVal;
            End)
         .Start;
      End;

   FSequencer.Play;
   Exit;
   End;

LMorph := CreateMorphEngine;
If Not Assigned(LMorph) Then Exit;

LAni := TNeoAnimator.Setup;
FAnimationID := LAni.PropID;

LAni
   .Duration(FDuration)
   .Loop(FLoop)
   .Reverse(FReverse)
   .Interpolation.Quartic
   .AniType.InOut
   .AnimateMorph(LMorph,
      Procedure(aCurrentLoop: Integer; aPath: ISkPath)
      Begin
      If FAutoRotate Then
         FRotation := 360 * LAni.PropProgress;
      AcceptPath(aPath);
      End)
   .Start;
end;

procedure TNeoMorphWidget.StopAnimation;
begin
FRunRequested := False;
HaltEngines;
end;


end.
