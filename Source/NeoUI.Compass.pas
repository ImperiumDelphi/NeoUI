{*******************************************************************************
  NeoUI.Compass - Bússola Vetorial Profissional (Skia 120fps) com Mola Inercial
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Recursos:
  - Interpolação angular pelo menor arco (zero salto ao cruzar 359° -> 0°)
  - Mini-DSL fluente: .Mode.RotatingDial / .Mode.RotatingNeedle
  - Bezel circular, 72 marcações graduadas (5°/30°/90°), cardeais + colaterais,
    agulha bicolor com pivô central e leitura digital (042° NE + µT opcional)
  - Zero alocações no Paint (paints, path builders e fontes pré-alocadas)
  - Totalmente adaptável ao Tema Claro/Escuro do NeoUI
*******************************************************************************}
Unit NeoUI.Compass;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.UITypes,
   System.Types,
   System.Math,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Theme,
   NeoUI.PhysicalMotion;

Type
   TNeoCompass = Class;

   { Mini-DSL Fluente para Seleção de Modo (Regra 13) }
   TNeoCompassModePicker = Class
   Private
      FOwner : TNeoCompass;
   Public
      Constructor Create(Const aOwner : TNeoCompass);
      Function RotatingDial   : TNeoCompass;
      Function RotatingNeedle : TNeoCompass;
   End;

   TNeoCompass = Class(TNeoClickableWidget, INeoPhysicalMotionListener)
   Private
      FMode              : TNeoCompassMode;
      FBearing           : Single;
      FTargetAngle       : Single;
      FMagneticField     : Single;
      FShowDegrees       : Boolean;
      FShowIntercardinal : Boolean;
      FShowMagneticField : Boolean;
      FModePicker        : TNeoCompassModePicker;
      FBearingSpring     : INeoPhysicalMotion;

      { Recursos Skia pré-alocados (zero alocação no Paint) }
      FFillPaint         : ISkPaint;
      FStrokePaint       : ISkPaint;
      FTextPaint         : ISkPaint;
      FNeedleBuilder     : ISkPathBuilder;
      FCardFont          : ISkFont;
      FInterFont         : ISkFont;
      FDegFont           : ISkFont;
      FSubFont           : ISkFont;
      FLastRadius        : Single;

      Procedure SetBearingInternal(Const aValue : Single);
      Procedure EnsureFonts(Const aRadius : Single);
      Class Function CardinalLabel(Const aDegrees : Single) : String; Static;

      { INeoPhysicalMotionListener }
      Procedure OnSpringPhysicsChanged(Const aValue : Single);
      Procedure OnSpringPhysicsStopped;
   Protected
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure DoClick(Const aX, aY : Single); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function Role : TNeoRoleBuilder<TNeoCompass>; Overload;

      { Mini-DSL & API Fluente }
      Function Mode              : TNeoCompassModePicker;
      Function Bearing           (Const aValue : Single)  : TNeoCompass;
      Function MagneticField     (Const aMicroTesla : Single) : TNeoCompass;
      Function ShowDegrees       (Const aValue : Boolean = True) : TNeoCompass;
      Function ShowIntercardinals(Const aValue : Boolean = True) : TNeoCompass;
      Function ShowMagneticField (Const aValue : Boolean = True) : TNeoCompass;

      Property PropBearing       : Single          Read FBearing;
      Property PropMode          : TNeoCompassMode Read FMode;
      Property PropMagneticField : Single          Read FMagneticField;
   End;

Implementation

Uses
   NeoUI.Style.Neumorphism;

Const
   CCardLabels  : Array[0..3] Of String = ('N', 'L', 'S', 'O');
   CInterLabels : Array[0..3] Of String = ('NE', 'SE', 'SO', 'NO');

{ TNeoCompassModePicker }

Constructor TNeoCompassModePicker.Create(Const aOwner : TNeoCompass);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoCompassModePicker.RotatingDial : TNeoCompass;
Begin
FOwner.FMode := TNeoCompassMode.cmRotatingDial;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoCompassModePicker.RotatingNeedle : TNeoCompass;
Begin
FOwner.FMode := TNeoCompassMode.cmRotatingNeedle;
FOwner.InvalidateControl;
Result := FOwner;
End;

{ TNeoCompass }

Constructor TNeoCompass.Create;
Begin
Inherited Create;
SetRole(TNeoRole.nrPrimary);
PropWidth          := 180;
PropHeight         := 180;
FMode              := TNeoCompassMode.cmRotatingDial;
FBearing           := 0;
FTargetAngle       := 0;
FMagneticField     := 0;
FShowDegrees       := True;
FShowIntercardinal := True;
FShowMagneticField := False;
FLastRadius        := -1;

FModePicker := TNeoCompassModePicker.Create(Self);

FFillPaint           := TSkPaint.Create;
FFillPaint.AntiAlias := True;
FFillPaint.Style     := TSkPaintStyle.Fill;

FStrokePaint           := TSkPaint.Create;
FStrokePaint.AntiAlias := True;
FStrokePaint.Style     := TSkPaintStyle.Stroke;
FStrokePaint.StrokeCap := TSkStrokeCap.Round;

FTextPaint           := TSkPaint.Create;
FTextPaint.AntiAlias := True;
FTextPaint.Style     := TSkPaintStyle.Fill;

FNeedleBuilder := TSkPathBuilder.Create;

FBearingSpring := TNeoSpringMotion.Create(Self);
FBearingSpring.Setup(160, 22);
End;

Destructor TNeoCompass.Destroy;
Begin
If FBearingSpring <> Nil Then
   FBearingSpring.Stop;
FreeAndNil(FModePicker);
FFillPaint     := Nil;
FStrokePaint   := Nil;
FTextPaint     := Nil;
FNeedleBuilder := Nil;
FCardFont      := Nil;
FInterFont     := Nil;
FDegFont       := Nil;
FSubFont       := Nil;
Inherited Destroy;
End;

Function TNeoCompass.Role : TNeoRoleBuilder<TNeoCompass>;
Begin
Result := TNeoRoleBuilder<TNeoCompass>.Create(Self);
End;

Function TNeoCompass.Mode : TNeoCompassModePicker;
Begin
Result := FModePicker;
End;

Procedure TNeoCompass.DoClick(Const aX, aY : Single);
Begin
Inherited DoClick(aX, aY);
End;

Procedure TNeoCompass.OnSpringPhysicsChanged(Const aValue : Single);
Begin
InvalidateControl;
End;

Procedure TNeoCompass.OnSpringPhysicsStopped;
Begin
End;

Procedure TNeoCompass.SetBearingInternal(Const aValue : Single);
Var
   LNorm  : Single;
   LCur   : Single;
   LDelta : Single;
Begin
LNorm := aValue - Floor(aValue / 360.0) * 360.0;
If LNorm < 0 Then
   LNorm := LNorm + 360.0;
FBearing := LNorm;

{ Calcula o menor arco (-180..+180) para cruzar 359° <-> 0° sem dar volta completa }
LCur   := FBearingSpring.Position;
LDelta := LNorm - (LCur - Floor(LCur / 360.0) * 360.0);
If LDelta > 180.0 Then
   LDelta := LDelta - 360.0
Else If LDelta < -180.0 Then
   LDelta := LDelta + 360.0;

FTargetAngle := LCur + LDelta;
FBearingSpring.AnimateTo(FTargetAngle);
End;

Function TNeoCompass.Bearing(Const aValue : Single) : TNeoCompass;
Begin
SetBearingInternal(aValue);
Result := Self;
End;

Function TNeoCompass.MagneticField(Const aMicroTesla : Single) : TNeoCompass;
Begin
FMagneticField     := aMicroTesla;
FShowMagneticField := True;
InvalidateControl;
Result := Self;
End;

Function TNeoCompass.ShowDegrees(Const aValue : Boolean) : TNeoCompass;
Begin
FShowDegrees := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoCompass.ShowIntercardinals(Const aValue : Boolean) : TNeoCompass;
Begin
FShowIntercardinal := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoCompass.ShowMagneticField(Const aValue : Boolean) : TNeoCompass;
Begin
FShowMagneticField := aValue;
InvalidateControl;
Result := Self;
End;

Procedure TNeoCompass.EnsureFonts(Const aRadius : Single);
Begin
If Abs(aRadius - FLastRadius) < 0.5 Then
   Exit;
FLastRadius := aRadius;
FCardFont   := CachedFont('', Max(10.0, aRadius * 0.19), TSkFontStyle.Bold);
FInterFont  := CachedFont('', Max(8.0,  aRadius * 0.115), TSkFontStyle.Normal);
FDegFont    := CachedFont('', Max(11.0, aRadius * 0.21), TSkFontStyle.Bold);
FSubFont    := CachedFont('', Max(8.5,  aRadius * 0.11), TSkFontStyle.Normal);
End;

Class Function TNeoCompass.CardinalLabel(Const aDegrees : Single) : String;
Const
   CDirs : Array[0..7] Of String = ('N', 'NE', 'L', 'SE', 'S', 'SO', 'O', 'NO');
Var
   LIdx : Integer;
Begin
LIdx := Round(aDegrees / 45.0) Mod 8;
If LIdx < 0 Then
   LIdx := LIdx + 8;
Result := CDirs[LIdx];
End;

Procedure TNeoCompass.PaintBackground(Const aCanvas : ISkCanvas);
Var
   LRect       : TRectF;
   LCenter     : TPointF;
   LRadius     : Single;
   LI          : Integer;
   LAngle      : Single;
   LDispDeg    : Single;
   LDark       : Boolean;
   LDialBg     : TAlphaColor;
   LBezelCol   : TAlphaColor;
   LTextCol    : TAlphaColor;
   LMutedCol   : TAlphaColor;
   LNorthCol   : TAlphaColor;
   LAccentCol  : TAlphaColor;
   LPillBg     : TAlphaColor;
   LTickIn     : Single;
   LTickOut    : Single;
   LBounds     : TRectF;
   LLabel      : String;
   LSub        : String;
   LPillR      : TRectF;
   LRad        : Single;
   LCos, LSin  : Single;
   LLabelR     : Single;
   LIsNeu      : Boolean;
   LTok        : TNeoNeuTokens;
   LInnerR     : Single;
   LNorthPath  : ISkPath;
   LSouthPath  : ISkPath;
Begin
LRect   := GetLocalRect;
LCenter := LRect.CenterPoint;
LRadius := (Min(LRect.Width, LRect.Height) * 0.5) - 6.0;
If LRadius < 18.0 Then
   Exit;

EnsureFonts(LRadius);

LIsNeu := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
LDark  := NeoTheme.Mode = TNeoThemeMode.tmDark;
If LIsNeu Then
   Begin
   LTok       := TNeoNeu.ActiveTokens;
   LDialBg    := LTok.Surface;
   LTextCol   := LTok.TextPrimary;
   LMutedCol  := LTok.TextMuted;
   LBezelCol  := TNeoColors.WithAlpha(LTextCol, 0.14);
   If LTok.IsDark Then
      LNorthCol := $FFF87171
   Else
      LNorthCol := $FFE03E3E;
   LAccentCol := TNeoNeu.ActiveAccentColor;
   LPillBg    := LTok.Surface;
   End
Else
   Begin
   LDialBg := NeoTheme.ActiveRole(FRole).Panels.Primary.Background.Color;
   If LDialBg = TAlphaColors.Null Then
      Begin
      If LDark Then
         LDialBg := $FF1E293B
      Else
         LDialBg := $FFFFFFFF;
      End;
   LTextCol := NeoTheme.ActiveRole(FRole).Typography.Title.Color;
   If LTextCol = TAlphaColors.Null Then
      Begin
      If LDark Then
         LTextCol := $FFF8FAFC
      Else
         LTextCol := $FF0F172A;
      End;
   LMutedCol  := TNeoColors.WithAlpha(LTextCol, 0.42);
   LBezelCol  := TNeoColors.WithAlpha(LTextCol, 0.16);
   LNorthCol  := $FFEF4444;
   LAccentCol := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
   If LAccentCol = TAlphaColors.Null Then
      LAccentCol := $FF2563EB;
   If LDark Then
      LPillBg := $E00F172A
   Else
      LPillBg := $EBFFFFFF;
   End;

{ 1. Disco principal e bezel duplo }
If LIsNeu Then
   Begin
   TNeoNeu.DrawRaisedRect(aCanvas,
      RectF(LCenter.X - LRadius, LCenter.Y - LRadius, LCenter.X + LRadius, LCenter.Y + LRadius),
      LRadius, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsFlat);
   LInnerR := LRadius * 0.90;
   TNeoNeu.DrawInsetRect(aCanvas,
      RectF(LCenter.X - LInnerR, LCenter.Y - LInnerR, LCenter.X + LInnerR, LCenter.Y + LInnerR),
      LInnerR, TNeoNeuDepth.ndDeep);
   End
Else
   Begin
   FFillPaint.Color := LDialBg;
   aCanvas.DrawCircle(LCenter, LRadius, FFillPaint);

   FStrokePaint.Color       := LBezelCol;
   FStrokePaint.StrokeWidth := Max(1.5, LRadius * 0.025);
   aCanvas.DrawCircle(LCenter, LRadius, FStrokePaint);

   FStrokePaint.Color       := TNeoColors.WithAlpha(LTextCol, 0.08);
   FStrokePaint.StrokeWidth := 1.0;
   aCanvas.DrawCircle(LCenter, LRadius * 0.80, FStrokePaint);
   End;

{ 2. Dial graduado (72 ticks + cardeais + colaterais) }
LAngle := FBearingSpring.Position;
aCanvas.Save;
Try
   aCanvas.Translate(LCenter.X, LCenter.Y);
   If FMode = TNeoCompassMode.cmRotatingDial Then
      aCanvas.Rotate(-LAngle);

   LTickOut := LRadius * 0.94;
   For LI := 0 To 71 Do
      Begin
      LRad := DegToRad(LI * 5.0 - 90.0);
      LCos := Cos(LRad);
      LSin := Sin(LRad);
      If (LI Mod 18) = 0 Then
         Begin
         LTickIn                  := LRadius * 0.81;
         FStrokePaint.StrokeWidth := 2.2;
         If LI = 0 Then
            FStrokePaint.Color := LNorthCol
         Else
            FStrokePaint.Color := LTextCol;
         End
      Else If (LI Mod 6) = 0 Then
         Begin
         LTickIn                  := LRadius * 0.84;
         FStrokePaint.StrokeWidth := 1.4;
         FStrokePaint.Color       := TNeoColors.WithAlpha(LTextCol, 0.65);
         End
      Else
         Begin
         LTickIn                  := LRadius * 0.88;
         FStrokePaint.StrokeWidth := 1.0;
         FStrokePaint.Color       := LMutedCol;
         End;
      aCanvas.DrawLine(LCos * LTickIn, LSin * LTickIn, LCos * LTickOut, LSin * LTickOut, FStrokePaint);
      End;

   { Cardeais (N, L, S, O) sempre eretos para leitura instantânea }
   LLabelR := LRadius * 0.67;
   For LI := 0 To 3 Do
      Begin
      LRad := DegToRad(LI * 90.0 - 90.0);
      LCos := Cos(LRad) * LLabelR;
      LSin := Sin(LRad) * LLabelR;
      aCanvas.Save;
      Try
         aCanvas.Translate(LCos, LSin);
         If FMode = TNeoCompassMode.cmRotatingDial Then
            aCanvas.Rotate(LAngle);
         LLabel := CCardLabels[LI];
         FCardFont.MeasureText(LLabel, LBounds);
         If LI = 0 Then
            FTextPaint.Color := LNorthCol
         Else
            FTextPaint.Color := LTextCol;
         aCanvas.DrawSimpleText(LLabel, -LBounds.Width * 0.5, LBounds.Height * 0.36, FCardFont, FTextPaint);
      Finally
         aCanvas.Restore;
         End;
      End;

   { Colaterais (NE, SE, SO, NO) }
   If FShowIntercardinal And (LRadius >= 55.0) Then
      Begin
      LLabelR := LRadius * 0.68;
      FTextPaint.Color := LMutedCol;
      For LI := 0 To 3 Do
         Begin
         LRad := DegToRad(LI * 90.0 + 45.0 - 90.0);
         LCos := Cos(LRad) * LLabelR;
         LSin := Sin(LRad) * LLabelR;
         aCanvas.Save;
         Try
            aCanvas.Translate(LCos, LSin);
            If FMode = TNeoCompassMode.cmRotatingDial Then
               aCanvas.Rotate(LAngle);
            LLabel := CInterLabels[LI];
            FInterFont.MeasureText(LLabel, LBounds);
            aCanvas.DrawSimpleText(LLabel, -LBounds.Width * 0.5, LBounds.Height * 0.36, FInterFont, FTextPaint);
         Finally
            aCanvas.Restore;
            End;
         End;
      End;
Finally
   aCanvas.Restore;
   End;

{ 3. Agulha bicolor com pivô }
aCanvas.Save;
Try
   aCanvas.Translate(LCenter.X, LCenter.Y);
   If FMode = TNeoCompassMode.cmRotatingNeedle Then
      aCanvas.Rotate(-LAngle);

   { Ponta Norte (Vermelho vivo) }
   FNeedleBuilder.MoveTo(0, -(LRadius * 0.50));
   FNeedleBuilder.LineTo(LRadius * 0.10, 0);
   FNeedleBuilder.LineTo(-(LRadius * 0.10), 0);
   FNeedleBuilder.Close;
   LNorthPath := FNeedleBuilder.Detach;

   { Ponta Sul (Cinza/Accent suave) }
   FNeedleBuilder.MoveTo(0, LRadius * 0.44);
   FNeedleBuilder.LineTo(LRadius * 0.085, 0);
   FNeedleBuilder.LineTo(-(LRadius * 0.085), 0);
   FNeedleBuilder.Close;
   LSouthPath := FNeedleBuilder.Detach;

   If LIsNeu Then
      Begin
      TNeoNeu.DrawRaisedShapeShadowsOnly(aCanvas, LNorthPath, TNeoNeuDepth.ndSubtle);
      TNeoNeu.DrawRaisedShapeShadowsOnly(aCanvas, LSouthPath, TNeoNeuDepth.ndSubtle);
      TNeoNeu.DrawRaisedShapeSurfaceOnly(aCanvas, LNorthPath, LNorthCol);
      TNeoNeu.DrawRaisedShapeSurfaceOnly(aCanvas, LSouthPath, LTok.IconGradStart);
      TNeoNeu.DrawRaisedSphere(aCanvas, PointF(0, 0), Max(5.5, LRadius * 0.10), LAccentCol);
      End
   Else
      Begin
      FFillPaint.Color := LNorthCol;
      aCanvas.DrawPath(LNorthPath, FFillPaint);

      FFillPaint.Color := TNeoColors.WithAlpha(LTextCol, 0.28);
      aCanvas.DrawPath(LSouthPath, FFillPaint);

      { Pivô central }
      FFillPaint.Color := LDialBg;
      aCanvas.DrawCircle(PointF(0, 0), LRadius * 0.095, FFillPaint);
      FStrokePaint.Color       := LAccentCol;
      FStrokePaint.StrokeWidth := 2.0;
      aCanvas.DrawCircle(PointF(0, 0), LRadius * 0.095, FStrokePaint);
      End;
Finally
   aCanvas.Restore;
   End;

{ 4. Triângulo indicador fixo no topo (Linha de fé no modo Dial) }
If FMode = TNeoCompassMode.cmRotatingDial Then
   Begin
   FFillPaint.Color := LNorthCol;
   FNeedleBuilder.MoveTo(LCenter.X, LCenter.Y - LRadius + 1.0);
   FNeedleBuilder.LineTo(LCenter.X - 6.0, LCenter.Y - LRadius - 4.0);
   FNeedleBuilder.LineTo(LCenter.X + 6.0, LCenter.Y - LRadius - 4.0);
   FNeedleBuilder.Close;
   aCanvas.DrawPath(FNeedleBuilder.Detach, FFillPaint);
   End;

{ 5. Pill digital central/inferior com graus e ponto cardeal }
If FShowDegrees And (LRadius >= 54.0) Then
   Begin
   LDispDeg := LAngle - Floor(LAngle / 360.0) * 360.0;
   If LDispDeg < 0 Then
      LDispDeg := LDispDeg + 360.0;
   LLabel := Format('%.0f° %s', [LDispDeg, CardinalLabel(LDispDeg)]);
   FDegFont.MeasureText(LLabel, LBounds);

   LPillR := TRectF.Create(
      LCenter.X - Max(LRadius * 0.34, LBounds.Width * 0.5 + 10.0),
      LCenter.Y + LRadius * 0.16,
      LCenter.X + Max(LRadius * 0.34, LBounds.Width * 0.5 + 10.0),
      LCenter.Y + LRadius * 0.16 + LBounds.Height + 12.0);
   If FShowMagneticField Then
      LPillR.Bottom := LPillR.Bottom + LRadius * 0.14;

   If LIsNeu Then
      TNeoNeu.DrawInsetRect(aCanvas, LPillR, 10.0, TNeoNeuDepth.ndSubtle, LTok.Surface, 0.92)
   Else
      Begin
      FFillPaint.Color := LPillBg;
      aCanvas.DrawRoundRect(LPillR, 10, 10, FFillPaint);
      FStrokePaint.Color       := LBezelCol;
      FStrokePaint.StrokeWidth := 1.0;
      aCanvas.DrawRoundRect(LPillR, 10, 10, FStrokePaint);
      End;

   FTextPaint.Color := LTextCol;
   aCanvas.DrawSimpleText(LLabel,
      LPillR.CenterPoint.X - LBounds.Width * 0.5,
      LPillR.Top + LBounds.Height + 5.0,
      FDegFont, FTextPaint);

   If FShowMagneticField Then
      Begin
      LSub := Format('%.1f µT', [FMagneticField]);
      FSubFont.MeasureText(LSub, LBounds);
      FTextPaint.Color := LMutedCol;
      aCanvas.DrawSimpleText(LSub,
         LPillR.CenterPoint.X - LBounds.Width * 0.5,
         LPillR.Bottom - 5.0,
         FSubFont, FTextPaint);
      End;
   End;
End;

End.
