Unit NeoUI.CorePath;

Interface

Uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   FMX.Types, FMX.Graphics, System.Skia, FMX.Skia,
   NeoUI.Theme,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Core,
   NeoUI.CoreShape,
   NeoUI.Style.Neumorphism;

Type
   TNeoCorePath = Class;

   INeoDSLCorePath = interface
      ['{C0E10007-5A10-4E21-9B01-000000000007}']
      { Background, Shadow e Transform reabrem o builder em TNeoCorePath.
        O genérico exige a classe já descendente de TNeoCoreShape, e a interface
        tem de nascer antes dela; Supports desses três continua em INeoDSLBackground,
        INeoDSLShadow e INeoDSLTransform. }
      Function SetPathData(aPath : ISKPath) : TNeoCorePath;
   End;

   {$M+}
   TNeoCorePath = Class(TNeoCoreShape, INeoDSLCorePath)
   Private
      FIsOpaque     : Boolean;
      FBufferMargin : Single;
      Function  CalcShadowMargin(const aShadows : TArray<TNeoShadow>) : Single;
      Function  ResolveRenderShadows : TArray<TNeoShadow>;
   Protected
      FPathData    : ISkPath;
      FInnerBuilder: ISkPathBuilder;
      FNeedUpdate : Boolean;   // Compatibilidade com subclasses � sinaliza rebuild completo
      Procedure UpdateIsOpaque(const aBgColor, aBdColor : TAlphaColor; const aShadows : TArray<TNeoShadow>); Overload;
      Procedure UpdateIsOpaque; Overload;

      Function  ResolveRenderBgColor : TAlphaColor; Virtual;
      Function  PaintNeumorphismOuterShadow(Const aCanvas : ISkCanvas) : Boolean; Virtual;
      Function  PaintNeumorphismBackground (Const aCanvas : ISkCanvas) : Boolean; Virtual;
      Procedure PaintOuterShadow(Const aCanvas : ISkCanvas); Override;
      Function  RequiresBuffer : Boolean; Override;
      Procedure BuildPath;     Virtual;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintMidground (Const aCanvas : ISkCanvas); Override;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure RebuildBuffer  (Const aCanvas : ISkCanvas); Override;
      Procedure Resize; Override;
      Procedure MarkDirty; Override;
      Function  ResolveShadows : TArray<TNeoShadow>;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Reintrodu��es dos builders com tipo TNeoCorePath }
      Function Background : TNeoBackgroundBuilder<TNeoCorePath>;
      Function Shadow     : TNeoShadowBuilder<TNeoCorePath>;
      Function Transform  : TNeoTransformBuilder<TNeoCorePath>;
      Function SetPathData(aPath : ISKPath) : TNeoCorePath;

      Function  GetPropPathData : ISkPath;
      Function  PropRenderBgColor : TAlphaColor;
      Property PropPathData        : ISkPath  Read GetPropPathData;
   End;
   {$M-}

Implementation

var
   GNeoPathFillPaint   : ISkPaint;
   GNeoPathStrokePaint : ISkPaint;
   GNeoPathShadowPaint : ISkPaint;

Function NeoPathFillPaint : ISkPaint;
Begin
If GNeoPathFillPaint = Nil Then
   GNeoPathFillPaint := TSkPaint.Create;
Result := GNeoPathFillPaint;
End;

Function NeoPathStrokePaint : ISkPaint;
Begin
If GNeoPathStrokePaint = Nil Then
   GNeoPathStrokePaint := TSkPaint.Create;
Result := GNeoPathStrokePaint;
End;

Function NeoPathShadowPaint : ISkPaint;
Begin
If GNeoPathShadowPaint = Nil Then
   GNeoPathShadowPaint := TSkPaint.Create;
Result := GNeoPathShadowPaint;
End;

{ TNeoCorePath }

Procedure TNeoCorePath.UpdateIsOpaque(const aBgColor, aBdColor : TAlphaColor; const aShadows : TArray<TNeoShadow>);
Begin
FIsOpaque := (PropOpacity >= 1.0 - 0.001)
          And (TAlphaColorRec(aBgColor).A = 255)
          And (TAlphaColorRec(aBdColor).A = 255)
          And ((Length(aShadows) = 0) Or (TAlphaColorRec(aShadows[0].Color).A = 255));
End;

Procedure TNeoCorePath.UpdateIsOpaque;
Begin
UpdateIsOpaque(ResolveRenderBgColor, FBdColor, ResolveRenderShadows);
End;

Function TNeoCorePath.PropRenderBgColor : TAlphaColor;
Begin
Result := ResolveRenderBgColor;
End;

Function TNeoCorePath.ResolveRenderBgColor : TAlphaColor;
Begin
Result := ThemedFill;
End;

Function TNeoCorePath.ResolveRenderShadows : TArray<TNeoShadow>;
Begin
If ResolveRenderBgColor = TAlphaColors.Null Then
   SetLength(Result, 0)
Else
   Result := ResolveShadows;
End;

Function TNeoCorePath.ResolveShadows: TArray<TNeoShadow>;
Var
   LOwn    : TArray<TNeoShadow>;
   LFill   : TAlphaColorRec;
   LScale  : Single;
   LPoints : Integer;
   LExtra  : Integer;
   LMag    : Single;
   LOff    : Single;
   Li      : Integer;

   Procedure AddThemeShadow(Var aShadows: TArray<TNeoShadow>; aColor: TAlphaColor; aBlur, aOffX, aOffY: Single; aInner: Boolean);
   Var LIdx : Integer;
   Begin
   LIdx := Length(aShadows);
   SetLength(aShadows, LIdx + 1);
   aShadows[LIdx].Color   := aColor;
   aShadows[LIdx].Blur    := aBlur;
   aShadows[LIdx].OffsetX := aOffX;
   aShadows[LIdx].OffsetY := aOffY;
   aShadows[LIdx].Inner   := aInner;
   aShadows[LIdx].Spread  := 0;
   End;

   Function ClayDark(aAlpha : Byte) : TAlphaColor;
   Var
      C : TAlphaColorRec;
   Begin
   { 45% do canal. Branco vira cinza 115, que aparece sobre o controle. }
   C   := LFill;
   C.R := Byte(Round(C.R * 0.45));
   C.G := Byte(Round(C.G * 0.45));
   C.B := Byte(Round(C.B * 0.45));
   C.A := aAlpha;
   Result := C.Color;
   End;

   Function ClayLight : TAlphaColor;
   Var
      C : TAlphaColorRec;
   Begin
   { Anda 65% do caminho até o branco. Branco permanece branco. }
   C   := LFill;
   C.R := Byte(Round(C.R + (255 - C.R) * 0.65));
   C.G := Byte(Round(C.G + (255 - C.G) * 0.65));
   C.B := Byte(Round(C.B + (255 - C.B) * 0.65));
   C.A := $FF;
   Result := C.Color;
   End;

   Function ClayPx(aValue : Single) : Single;
   Begin
   Result := aValue * LScale;
   End;

   Procedure PrepareSurface;
   Begin
   { A altura de 0 e 1 é a de um IconButton 36x36. O tamanho do controle não entra. }
   LFill.Color := ResolveRenderBgColor;
   LScale := 36 / 200;
   End;

Begin
{ A receita gravada no controle pinta mesmo com o tema de sombra desligado.
  O popup copia a elevação do slot e o painel segue com Theme.Ignore. }
If (Not FUseThemeShadows) And (Not FLockShadow) And (Length(FShadows) = 0) Then
   Exit(Nil);

{ FShadows é a sombra do controle. Neu e Clay não leem a receita do tema. }
LOwn := Copy(FShadows);
SetLength(Result, 0);

If FUseThemeShadows Then
   Begin
   LPoints := Round(FCustomElevation);
   Case NeoTheme.Style Of
      TNeoThemeStyle.tsNeumorphism:
         Begin
         { 0 e 1 são o par fixo. Cada inteiro além soma 1 ponto real ao deslocamento. }
         PrepareSurface;
         If (FStylePressed Or (FElevation = TNeoElevation.evPressed)) And (LPoints >= 0) Then
            LPoints := -Max(LPoints, 1);
         LExtra := 0;
         If LPoints > 1 Then
            LExtra := LPoints - 1
         Else If LPoints < -1 Then
            LExtra := -LPoints - 1;
         { O desfoque fica o dobro do deslocamento, a proporção do par de 8/16.
           Assim a mancha cresce com a elevação e continua cobrindo as quinas. }
         LMag := ClayPx(8) + LExtra;
         If LPoints < 0 Then
            Begin
            AddThemeShadow(Result, ClayDark($99), LMag * 2, LMag, LMag, True);
            AddThemeShadow(Result, ClayLight, LMag * 2, -LMag, -LMag, True);
            End
         Else
            Begin
            AddThemeShadow(Result, ClayDark($80), LMag * 2, LMag, LMag, False);
            AddThemeShadow(Result, ClayLight, LMag * 2, -LMag, -LMag, False);
            End;
         End;

      TNeoThemeStyle.tsFlat:
         Begin
         { A receita já entrou em FShadows. Aqui só fica a tabela quando ela está vazia. }
         If Length(FShadows) = 0 Then
            Case FElevation Of
               TNeoElevation.evRaised:
                  Begin
                  LOff := 2;
                  If FCustomElevation < 0 Then LOff := -2;
                  AddThemeShadow(Result, $44000000, 4, 0, LOff, False);
                  End;
               TNeoElevation.evFloating:
                  Begin
                  LOff := 4;
                  If FCustomElevation < 0 Then LOff := -4;
                  AddThemeShadow(Result, $22000000, 8, 0, LOff, False);
                  End;
               TNeoElevation.evPressed:
                  AddThemeShadow(Result, $66000000, 2, 0, 1, False);
               TNeoElevation.evCustom:
                  If LPoints <> 0 Then
                     AddThemeShadow(Result, $33000000, Abs(LPoints) * 2, 0, LPoints, False);
               End;
         End;

      TNeoThemeStyle.tsClaymorphism:
         Begin
         PrepareSurface;
         LExtra := 0;
         If LPoints > 1 Then
            LExtra := LPoints - 1
         Else If LPoints < -1 Then
            LExtra := -LPoints - 1;
         LMag := ClayPx(35) + LExtra;
         If LPoints < 0 Then
            AddThemeShadow(Result, ClayDark($80), ClayPx(68), -LMag, -LMag, False)
         Else
            AddThemeShadow(Result, ClayDark($80), ClayPx(68), LMag, LMag, False);
         AddThemeShadow(Result, ClayLight,    ClayPx(28), 0,           ClayPx(11), True);
         AddThemeShadow(Result, ClayDark($99), ClayPx(16), -ClayPx(8), -ClayPx(8), True);
         End;
      End;
   End;

For Li := 0 To High(LOwn) Do
   Begin
   SetLength(Result, Length(Result) + 1);
   Result[High(Result)] := LOwn[Li];
   End;
End;

Function TNeoCorePath.CalcShadowMargin(const aShadows : TArray<TNeoShadow>) : Single;
Var
   Li        : Integer;
   LMaxBlur  : Single;
   LMaxOfs   : Single;
   LMaxSpread: Single;
Begin
LMaxBlur := 0;
LMaxOfs  := 0;
LMaxSpread := 0;
For Li := 0 To High(aShadows) Do
   If Not aShadows[Li].Inner Then
      Begin
      LMaxBlur := Max(LMaxBlur, aShadows[Li].Blur);
      LMaxOfs  := Max(LMaxOfs,  Max(Abs(aShadows[Li].OffsetX), Abs(aShadows[Li].OffsetY)));
      LMaxSpread := Max(LMaxSpread, Abs(aShadows[Li].Spread));
      End;
Result := 2 + (LMaxBlur * 2.0) + LMaxOfs + LMaxSpread;
End;

Procedure TNeoCorePath.BuildPath;
Begin
{ Sobrescrever nos descendentes }
End;

Function TNeoCorePath.GetPropPathData : ISkPath;
Begin
If (FPathData = Nil) Or FNeedUpdate Then
   Begin
   FPathData   := Nil;
   FNeedUpdate := False;
   BuildPath;
   End;
Result := FPathData;
End;

Function TNeoCorePath.RequiresBuffer : Boolean;
Begin
Result := False;
If FExternalShadowHandled And (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) Then
   Exit(False);
If Length(FShadows) > 0 Then Exit(True);
If FBgGradient <> Nil Then Exit(True);
If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And FUseTheme And FUseThemeBackground And (Not FLockFill) And
   (ResolveRenderBgColor <> TAlphaColors.Null) And (FPanelSlot <> TNeoPanelKind.Main) Then
   Exit(True);
{ Se o tema tiver sombras (Neumorphism / Claymorphism), o buffer � obrigat�rio para performance }
If FUseThemeShadows And (FElevation <> TNeoElevation.evNone) Then
   Begin
   If FElevation = TNeoElevation.evCustom Then
      Begin
      If FCustomElevation <> 0 Then Exit(True);
      End
   Else
      Exit(True);
   End;
End;

Constructor TNeoCorePath.Create;
Begin
Inherited Create;
FBuffer          := Nil;
FIsOpaque        := True;
FPathData        := Nil;
FInnerBuilder    := TSkPathBuilder.Create;
End;

Destructor TNeoCorePath.Destroy;
Begin
FPathData := Nil;
FInnerBuilder := Nil;
Inherited;
End;



Procedure TNeoCorePath.Resize;
Begin
Inherited;
FPathData  := Nil;
End;

Procedure TNeoCorePath.MarkDirty;
Begin
FNeedUpdate := True;
Inherited;
End;

Procedure TNeoCorePath.RebuildBuffer(Const aCanvas : ISkCanvas);
Var
   LSurface      : ISkSurface;
   LImageCanvas  : ISkCanvas;
   LInfo         : TSkImageInfo;
   LRender       : TNeoCoreRender;
   LGrContext    : IGrDirectContext;
   LMargin       : Single;
   LWidthScaled  : Integer;
   LHeightScaled : Integer;
Begin
If (PropWidth <= 0) Or (PropHeight <= 0) Then Exit;
TNeoCoreControl.NoteBufferRebuild;

FBuffer       := Nil;
FBufferMargin := 0;

If (FPathData = Nil) Or FNeedUpdate Then
   Begin
   FPathData   := Nil;
   FNeedUpdate := False;
   BuildPath;
   End;

{ Resolvemos as sombras reais para saber a margem exata necess�ria }
If FExternalShadowHandled Then
   LMargin := 2.0
Else
   Begin
   LMargin := CalcShadowMargin(ResolveRenderShadows);
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      LMargin := Max(LMargin, 24.0);
   End;
FBufferMargin := LMargin;

LWidthScaled  := Round((PropWidth  + (LMargin * 2)) * FScale);
LHeightScaled := Round((PropHeight + (LMargin * 2)) * FScale);

If (LWidthScaled = 0) Or (LHeightScaled = 0) Then Exit;

LInfo := TSkImageInfo.Create(LWidthScaled, LHeightScaled);
{ Superfície GPU isolada no mesmo GrDirectContext: não herda o Clear do furo nativo
  e mantém DropShadow/Blur na GPU. Fallback para MakeRaster só sem contexto GPU. }
LSurface   := Nil;
LGrContext := Nil;
LRender    := GetRenderContext;
If LRender <> Nil Then
   LGrContext := LRender.GrContext;
If LGrContext <> Nil Then
   LSurface := TSkSurface.MakeRenderTarget(LGrContext, True, LInfo);
If LSurface = Nil Then
   LSurface := TSkSurface.MakeRaster(LInfo);
If LSurface = Nil Then Exit;

LImageCanvas := LSurface.Canvas;
LImageCanvas.Clear(TAlphaColors.Null);

LImageCanvas.Scale(FScale, FScale);
LImageCanvas.Translate(LMargin, LMargin);
PaintBackground(LImageCanvas);
FBuffer                   := LSurface.MakeImageSnapshot;
FBufferWithoutOuterShadow := FExternalShadowHandled;
FIsDirty                  := False;
FNeedUpdate               := False;
End;

Function TNeoCorePath.PaintNeumorphismOuterShadow(Const aCanvas : ISkCanvas) : Boolean;
Var
   LRect : TRectF;
   LRad  : Single;
Begin
Result := False;
If (Not FUseTheme) Or (Not FUseThemeBackground) Or FLockFill Or (FBgGradient <> Nil) Then Exit;
If ResolveRenderBgColor = TAlphaColors.Null Then Exit;
If (PropWidth <= 0) Or (PropHeight <= 0) Then Exit(True);

LRect := RectF(0, 0, PropWidth, PropHeight);
LRad  := Max(Max(FBgRadiusTL, FBgRadiusTR), Max(FBgRadiusBR, FBgRadiusBL));

Case FPanelSlot Of
   TNeoPanelKind.Main,
   TNeoPanelKind.Secondary:
      Result := True;
   TNeoPanelKind.Primary:
      Begin
      If Not FStylePressed Then
         TNeoNeu.DrawRaisedShadowsOnly(aCanvas, LRect, LRad, LRad, LRad, LRad, TNeoNeuDepth.ndSubtle);
      Result := True;
      End;
   TNeoPanelKind.Accent:
      Begin
      If Not FStylePressed Then
         TNeoNeu.DrawRaisedShadowsOnly(aCanvas, LRect, LRad, LRad, LRad, LRad, TNeoNeuDepth.ndNormal);
      Result := True;
      End;
   End;
End;

Procedure TNeoCorePath.PaintOuterShadow(Const aCanvas : ISkCanvas);
Var
   LRenderShadows : TArray<TNeoShadow>;
   LHasOuter      : Boolean;
   Li             : Integer;
   LShadow        : TNeoShadow;
   LMargin        : Single;
   LWidthScaled   : Integer;
   LHeightScaled  : Integer;
   LInfo          : TSkImageInfo;
   LRender        : TNeoCoreRender;
   LGrContext     : IGrDirectContext;
   LSurface       : ISkSurface;
   LImageCanvas   : ISkCanvas;
   LPaintFill     : ISkPaint;
   LSnapX         : Single;
   LSnapY         : Single;
Begin
If (PropWidth <= 0) Or (PropHeight <= 0) Then Exit;

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   If PaintNeumorphismOuterShadow(aCanvas) Then
      Exit;
   End;

If FShadowBuffer <> Nil Then
   Begin
   aCanvas.Save;
   aCanvas.Scale(1 / FScale, 1 / FScale);
   Try
      LSnapX := -FShadowBufferMargin * FScale;
      LSnapY := -FShadowBufferMargin * FScale;
      aCanvas.DrawImage(FShadowBuffer, LSnapX, LSnapY, TSkSamplingOptions.Medium);
   Finally
      aCanvas.Restore;
      End;
   Exit;
   End;

LRenderShadows := ResolveRenderShadows;
LHasOuter      := False;
For Li := 0 To High(LRenderShadows) Do
   If Not LRenderShadows[Li].Inner Then
      Begin
      LHasOuter := True;
      Break;
      End;
If Not LHasOuter Then Exit;
If GetPropPathData = Nil Then Exit;

LMargin             := CalcShadowMargin(LRenderShadows);
FShadowBufferMargin := LMargin;
LWidthScaled        := Round((PropWidth  + (LMargin * 2)) * FScale);
LHeightScaled       := Round((PropHeight + (LMargin * 2)) * FScale);
If (LWidthScaled <= 0) Or (LHeightScaled <= 0) Then Exit;

LInfo      := TSkImageInfo.Create(LWidthScaled, LHeightScaled);
LSurface   := Nil;
LGrContext := Nil;
LRender    := GetRenderContext;
If LRender <> Nil Then
   LGrContext := LRender.GrContext;
If LGrContext <> Nil Then
   LSurface := TSkSurface.MakeRenderTarget(LGrContext, True, LInfo);
If LSurface = Nil Then
   LSurface := TSkSurface.MakeRaster(LInfo);
If LSurface = Nil Then Exit;

LImageCanvas := LSurface.Canvas;
LImageCanvas.Clear(TAlphaColors.Null);
LImageCanvas.Scale(FScale, FScale);
LImageCanvas.Translate(LMargin, LMargin);

For Li := 0 To High(LRenderShadows) Do
   Begin
   LShadow := LRenderShadows[Li];
   If LShadow.Inner Then Continue;

   LPaintFill := NeoPathShadowPaint;
   LPaintFill.Reset;
   LPaintFill.ImageFilter :=
      TSkImageFilter.MakeDropShadowOnly(
         LShadow.OffsetX, LShadow.OffsetY,
         LShadow.Blur,    LShadow.Blur,
         LShadow.Color);
   LImageCanvas.SaveLayer(LPaintFill);
   LPaintFill           := NeoPathFillPaint;
   LPaintFill.Reset;
   LPaintFill.Style     := TSkPaintStyle.Fill;
   LPaintFill.Color     := TAlphaColors.Black;
   LPaintFill.AntiAlias := True;
   LImageCanvas.DrawPath(FPathData, LPaintFill);
   LImageCanvas.Restore;
   End;

FShadowBuffer := LSurface.MakeImageSnapshot;
If FShadowBuffer <> Nil Then
   Begin
   aCanvas.Save;
   aCanvas.Scale(1 / FScale, 1 / FScale);
   Try
      LSnapX := -FShadowBufferMargin * FScale;
      LSnapY := -FShadowBufferMargin * FScale;
      aCanvas.DrawImage(FShadowBuffer, LSnapX, LSnapY, TSkSamplingOptions.Medium);
   Finally
      aCanvas.Restore;
      End;
   End;
End;

Function TNeoCorePath.PaintNeumorphismBackground(Const aCanvas : ISkCanvas) : Boolean;
Var
   LRect  : TRectF;
   LRad   : Single;
   LPaint : ISkPaint;
Begin
Result := False;
If (Not FUseTheme) Or (Not FUseThemeBackground) Or FLockFill Or (FBgGradient <> Nil) Then Exit;
If ResolveRenderBgColor = TAlphaColors.Null Then Exit;
If (PropWidth <= 0) Or (PropHeight <= 0) Then Exit(True);

LRect := RectF(0, 0, PropWidth, PropHeight);
LRad  := Max(Max(FBgRadiusTL, FBgRadiusTR), Max(FBgRadiusBR, FBgRadiusBL));

Case FPanelSlot Of
   TNeoPanelKind.Main:
      Begin
      LPaint := NeoPathFillPaint;
      LPaint.Reset;
      LPaint.Style     := TSkPaintStyle.Fill;
      LPaint.Color     := TNeoNeu.ActiveTokens.Surface;
      LPaint.AlphaF    := FBgOpacity;
      LPaint.AntiAlias := True;
      If FPathData <> Nil Then
         aCanvas.DrawPath(FPathData, LPaint)
      Else If LRad > 0 Then
         aCanvas.DrawRoundRect(LRect, LRad, LRad, LPaint)
      Else
         aCanvas.DrawRect(LRect, LPaint);
      Result := True;
      End;
   TNeoPanelKind.Primary:
      Begin
      If FStylePressed Then
         TNeoNeu.DrawInsetRect(aCanvas, LRect, LRad, TNeoNeuDepth.ndSubtle)
      Else If FExternalShadowHandled Then
         TNeoNeu.DrawRaisedSurfaceOnly(aCanvas, LRect, LRad, LRad, LRad, LRad)
      Else
         TNeoNeu.DrawRaisedRect(aCanvas, LRect, LRad, TNeoNeuDepth.ndSubtle);
      Result := True;
      End;
   TNeoPanelKind.Secondary:
      Begin
      TNeoNeu.DrawInsetRect(aCanvas, LRect, LRad, TNeoNeuDepth.ndSubtle);
      Result := True;
      End;
   TNeoPanelKind.Accent:
      Begin
      If FStylePressed Then
         TNeoNeu.DrawInsetRect(aCanvas, LRect, LRad, TNeoNeuDepth.ndNormal)
      Else If FExternalShadowHandled Then
         TNeoNeu.DrawRaisedSurfaceOnly(aCanvas, LRect, LRad, LRad, LRad, LRad)
      Else
         TNeoNeu.DrawRaisedRect(aCanvas, LRect, LRad, TNeoNeuDepth.ndNormal);
      Result := True;
      End;
   End;
End;

Procedure TNeoCorePath.PaintBackground(Const aCanvas : ISkCanvas);
Var
   LPaintFill     : ISkPaint;
   LPaintStroke   : ISkPaint;
   LFrameBuilder  : ISkPathBuilder;
   LFrame         : ISkPath;
   LMargin        : Single;
   LSnapX         : Single;
   LSnapY         : Single;
   Li             : Integer;
   LShadow        : TNeoShadow;

   // Vari�veis de Renderiza��o (Resolvidas)
   LRenderBgColor    : TAlphaColor;
   LRenderShader     : ISkShader;
   LRenderShadows    : TArray<TNeoShadow>;
   LRenderBdStyle    : TBrushKind;
   LRenderBdColor    : TAlphaColor;
   LRenderBdWidth    : Single;

   Procedure AddThemeShadow(aColor: TAlphaColor; aBlur, aOffX, aOffY: Single; aInner: Boolean);
   Var LIdx : Integer;
   Begin
   LIdx := Length(LRenderShadows);
   SetLength(LRenderShadows, LIdx + 1);
   LRenderShadows[LIdx].Color   := aColor;
   LRenderShadows[LIdx].Blur    := aBlur;
   LRenderShadows[LIdx].OffsetX := aOffX;
   LRenderShadows[LIdx].OffsetY := aOffY;
   LRenderShadows[LIdx].Inner   := aInner;
   LRenderShadows[LIdx].Spread  := 0;
   End;

Begin
{ Fast path: blit direto do buffer sem recalcular sombras nem alocar arrays }
If FBuffer <> Nil Then
   Begin
   aCanvas.Save;
   aCanvas.Scale(1 / FScale, 1 / FScale);
   Try
      LSnapX := -FBufferMargin * FScale;
      LSnapY := -FBufferMargin * FScale;
      aCanvas.DrawImage(FBuffer, LSnapX, LSnapY, TSkSamplingOptions.Medium);
   Finally
      aCanvas.Restore;
      End;
   Exit;
   End;

If GetPropPathData = Nil Then Exit;

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   If PaintNeumorphismBackground(aCanvas) Then
      Exit;
   End;

// Reconstr�i shader se necess�rio (do usu�rio)
If (FBgGradient <> Nil) And FBgShaderDirty Then
   Begin
   FBgShader      := FBgGradient.MakeShader(RectF(0, 0, PropWidth, PropHeight));
   FBgShaderDirty := False;
   End;

{ 1. Resolu��o do Fundo (Fill) }
LRenderBgColor := ResolveRenderBgColor;

// Reconstr�i shader se necess�rio (do usu�rio)
If (FBgGradient <> Nil) And FBgShaderDirty Then
   Begin
   FBgShader      := FBgGradient.MakeShader(RectF(0, 0, PropWidth, PropHeight));
   FBgShaderDirty := False;
   End;
LRenderShader  := FBgShader;

If FUseThemeBackground And (Not FLockFill) Then
   Begin
   LRenderShader := Nil; // Tema SEMPRE usa cor s�lida (fill solid)
   End;

//If LRenderBgColor = TAlphaColors.Null Then exit;

{ 2. Resolu��o da Borda (Stroke) }
LRenderBdStyle := FBdStyle;
LRenderBdColor := FBdColor;
LRenderBdWidth := FBdWidth;
If FUseThemeBorder Then
   Begin
   Case NeoTheme.Style Of
      TNeoThemeStyle.tsNeumorphism: LRenderBdStyle := TBrushKind.None;
      End;
   End;

{ 3. Resolu��o das Sombras }
LRenderShadows := ResolveRenderShadows;

UpdateIsOpaque(LRenderBgColor, LRenderBdColor, LRenderShadows);

// Margem do buffer � baseada nas sombras resolvidas
LMargin := CalcShadowMargin(LRenderShadows);

// Blit do buffer (j� inclui tudo � path, sombras, filhos composites)
If FBuffer <> Nil Then
   Exit;

// -----------------------------------------------------------------------
// Sombras EXTERNAS
// -----------------------------------------------------------------------
If Not FExternalShadowHandled Then
   Begin
   For Li := 0 To High(LRenderShadows) Do
      Begin
      LShadow := LRenderShadows[Li];
      If LShadow.Inner Then Continue;

      LPaintFill             := NeoPathShadowPaint;
      LPaintFill.Reset;
      LPaintFill.ImageFilter :=
         TSkImageFilter.MakeDropShadowOnly(
            LShadow.OffsetX, LShadow.OffsetY,
            LShadow.Blur,    LShadow.Blur,
            LShadow.Color);
      aCanvas.SaveLayer(LPaintFill);
      LPaintFill           := NeoPathFillPaint;
      LPaintFill.Reset;
      LPaintFill.Style     := TSkPaintStyle.Fill;
      LPaintFill.Color     := TAlphaColors.Black;
      LPaintFill.AntiAlias := True;
      aCanvas.DrawPath(FPathData, LPaintFill);
      aCanvas.Restore;
      End;
   End;

// Pinta o fill do shape POR CIMA das sombras
If (LRenderShader <> Nil) Or (LRenderBgColor <> TAlphaColors.Null) Then
   Begin
   LPaintFill := NeoPathFillPaint;
   LPaintFill.Reset;
   LPaintFill.Style     := TSkPaintStyle.Fill;
   LPaintFill.AlphaF    := FBgOpacity;
   LPaintFill.AntiAlias := True;
   If LRenderShader <> Nil Then LPaintFill.Shader := LRenderShader
   Else                         LPaintFill.Color  := LRenderBgColor;
   aCanvas.DrawPath(FPathData, LPaintFill);
   End;

// -----------------------------------------------------------------------
// Bordas
// -----------------------------------------------------------------------
If (LRenderBdStyle <> TBrushKind.None) And (LRenderBdWidth > 0) Then
   Begin
   LPaintStroke := NeoPathStrokePaint;
   LPaintStroke.Reset;
   LPaintStroke.Style       := TSkPaintStyle.Stroke;
   LPaintStroke.Color       := LRenderBdColor;
   LPaintStroke.StrokeWidth := LRenderBdWidth;
   LPaintStroke.AntiAlias   := True;
   If FBdStroke <> Nil Then
      Begin
      LPaintStroke.StrokeCap   := FBdStroke.SkiaStrokeCap;
      LPaintStroke.StrokeJoin  := FBdStroke.SkiaStrokeJoin;
      LPaintStroke.StrokeMiter := FBdStroke.MiterLimit;
      LPaintStroke.PathEffect  := FBdStroke.MakePathEffect;
      End;
   aCanvas.DrawPath(FPathData, LPaintStroke);
   End;

// -----------------------------------------------------------------------
// Inner Shadows
// -----------------------------------------------------------------------
For Li := 0 To High(LRenderShadows) Do
   Begin
   LShadow := LRenderShadows[Li];
   If Not LShadow.Inner Then Continue;

   FInnerBuilder.FillType := TSkPathFillType.EvenOdd;
   LFrameBuilder := FInnerBuilder;
   LFrameBuilder.AddRect(RectF(-PropWidth * 3, -PropHeight * 3, PropWidth * 4, PropHeight * 4));
   LFrameBuilder.AddPath(FPathData);
   LFrame := LFrameBuilder.Detach;

   aCanvas.Save;
   aCanvas.ClipPath(FPathData, TSkClipOp.Intersect, True);

   LPaintFill := NeoPathShadowPaint;
   LPaintFill.Reset;
   LPaintFill.ImageFilter := TSkImageFilter.MakeDropShadow(
                                 LShadow.OffsetX, LShadow.OffsetY,
                                 LShadow.Blur,    LShadow.Blur,
                                 LShadow.Color);
   aCanvas.SaveLayer(LPaintFill);

   LPaintFill := NeoPathFillPaint;
   LPaintFill.Reset;
   LPaintFill.Style     := TSkPaintStyle.Fill;
   LPaintFill.AntiAlias := True;
   LPaintFill.Color     := LShadow.Color;
   aCanvas.DrawPath(LFrame, LPaintFill);

   aCanvas.Restore;
   aCanvas.Restore;
   End;
End;

Procedure TNeoCorePath.PaintMidground(Const aCanvas : ISkCanvas);
Begin
{ Sobrescrever nos descendentes para Ripple e highlights }
End;

Procedure TNeoCorePath.PaintForeground(Const aCanvas : ISkCanvas);
Begin
{ Sobrescrever nos descendentes para �cones e Textos }
End;

{ ============================================================================ }
{ TNeoCorePath � Reintrodu��es dos Builders }
{ ============================================================================ }

Function TNeoCorePath.Background : TNeoBackgroundBuilder<TNeoCorePath>; Begin Result := TNeoBackgroundBuilder<TNeoCorePath>.Create(Self); End;

function TNeoCorePath.SetPathData(aPath: ISKPath): TNeoCorePath;
begin
Result      := Self;
FPathData   := aPath;
FNeedUpdate := False;
end;

Function TNeoCorePath.Shadow     : TNeoShadowBuilder<TNeoCorePath>;     Begin Result := TNeoShadowBuilder<TNeoCorePath>.Create(Self);     End;
Function TNeoCorePath.Transform  : TNeoTransformBuilder<TNeoCorePath>;  Begin Result := TNeoTransformBuilder<TNeoCorePath>.Create(Self);  End;

End.
