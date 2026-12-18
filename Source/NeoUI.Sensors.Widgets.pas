{*******************************************************************************
  NeoUI.Sensors.Widgets - Instrumentos Visuais Skia para Sensores (120fps)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Widgets incluídos (todos zero-alocação no Paint e adaptáveis ao tema):
  - TNeoInclinometer       : Nível Bolha 2D (SpiritLevel) e Horizonte Artificial (Horizon)
  - TNeoAccelerometerMeter : Radar Força-G 2D + Vetor + Pico G + Barras X/Y/Z
  - TNeoGyroscopeMeter     : Indicador Orbital 3-Anéis (Pitch/Roll/Yaw) + Barras X/Y/Z
*******************************************************************************}
Unit NeoUI.Sensors.Widgets;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.WidgetBase,
   NeoUI.Theme;

Type
   TNeoInclinometer       = Class;
   TNeoAccelerometerMeter = Class;
   TNeoGyroscopeMeter     = Class;

   { Mini-DSL: Estilo do Inclinômetro (Regra 13) }
   TNeoInclinometerStylePicker = Class
   Private
      FOwner : TNeoInclinometer;
   Public
      Constructor Create(Const aOwner : TNeoInclinometer);
      Function SpiritLevel : TNeoInclinometer;
      Function Horizon     : TNeoInclinometer;
   End;

   { Mini-DSL: Unidade do Giroscópio (Regra 13) }
   TNeoGyroUnitPicker = Class
   Private
      FOwner : TNeoGyroscopeMeter;
   Public
      Constructor Create(Const aOwner : TNeoGyroscopeMeter);
      Function RadPerSec : TNeoGyroscopeMeter;
      Function DegPerSec : TNeoGyroscopeMeter;
   End;

   { 1. Inclinômetro: Nível Bolha 2D + Horizonte Artificial de Aviação }
   TNeoInclinometer = Class(TNeoWidget)
   Private
      FStyle          : TNeoInclinometerStyle;
      FPitch          : Single;
      FRoll           : Single;
      FMaxTilt        : Single;
      FLevelTolerance : Single;
      FSmoothing      : Single;
      FHasSample      : Boolean;
      FShowReadout    : Boolean;
      FStylePicker    : TNeoInclinometerStylePicker;
      FFillPaint      : ISkPaint;
      FStrokePaint    : ISkPaint;
      FTextPaint      : ISkPaint;
      FPathBuilder    : ISkPathBuilder;
      FValFont        : ISkFont;
      FLblFont        : ISkFont;
      FLastRadius     : Single;
      Procedure EnsureFonts(Const aRadius : Single);
      Procedure PaintSpiritLevel(Const aCanvas : ISkCanvas; Const aCenter : TPointF; Const aRadius : Single;
         Const aDark : Boolean; Const aBgCol, aTextCol, aAccentCol : TAlphaColor);
      Procedure PaintHorizon(Const aCanvas : ISkCanvas; Const aCenter : TPointF; Const aRadius : Single;
         Const aTextCol : TAlphaColor);
   Protected
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function Style          : TNeoInclinometerStylePicker;
      Function Pitch          (Const aDegrees : Single) : TNeoInclinometer;
      Function Roll           (Const aDegrees : Single) : TNeoInclinometer;
      Function Tilt           (Const aPitchDeg, aRollDeg : Single) : TNeoInclinometer;
      Function MaxTilt        (Const aDegrees : Single) : TNeoInclinometer;
      Function LevelTolerance (Const aDegrees : Single) : TNeoInclinometer;
      Function Smoothing      (Const aAlpha : Single)   : TNeoInclinometer;
      Function ShowReadout    (Const aValue : Boolean = True) : TNeoInclinometer;

      Function IsLevel : Boolean;
      Property PropPitch : Single Read FPitch;
      Property PropRoll  : Single Read FRoll;
      Property PropStyle : TNeoInclinometerStyle Read FStyle;
   End;

   { 2. Medidor de Acelerômetro / Força-G 3D }
   TNeoAccelerometerMeter = Class(TNeoWidget)
   Private
      FAccelX       : Single;
      FAccelY       : Single;
      FAccelZ       : Single;
      FPeakG        : Single;
      FMaxG         : Single;
      FShowVector   : Boolean;
      FShowAxisBars : Boolean;
      FFillPaint    : ISkPaint;
      FStrokePaint  : ISkPaint;
      FTextPaint    : ISkPaint;
      FValFont      : ISkFont;
      FLblFont      : ISkFont;
      FLastH        : Single;
      Procedure EnsureFonts(Const aHeight : Single);
      Procedure DrawAxisBar(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aAxisName : String; Const aVal, aMaxVal : Single;
         Const aBarCol, aTrackCol, aTextCol : TAlphaColor);
   Protected
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function Acceleration(Const aX, aY, aZ : Single) : TNeoAccelerometerMeter;
      Function MaxG        (Const aValue : Single) : TNeoAccelerometerMeter;
      Function ShowVector  (Const aValue : Boolean = True) : TNeoAccelerometerMeter;
      Function ShowAxisBars(Const aValue : Boolean = True) : TNeoAccelerometerMeter;
      Function ResetPeak   : TNeoAccelerometerMeter;

      Function TotalG : Single;
      Property PropX     : Single Read FAccelX;
      Property PropY     : Single Read FAccelY;
      Property PropZ     : Single Read FAccelZ;
      Property PropPeakG : Single Read FPeakG;
   End;

   { 3. Medidor de Giroscópio 3D (Anéis Orbitais X/Y/Z + Velocidade Angular) }
   TNeoGyroscopeMeter = Class(TNeoWidget)
   Private
      FRateX       : Single;
      FRateY       : Single;
      FRateZ       : Single;
      FMaxRate     : Single;
      FUnitMode    : TNeoGyroUnitMode;
      FUnitPicker  : TNeoGyroUnitPicker;
      FFillPaint   : ISkPaint;
      FStrokePaint : ISkPaint;
      FTextPaint   : ISkPaint;
      FValFont     : ISkFont;
      FLblFont     : ISkFont;
      FLastH       : Single;
      Procedure EnsureFonts(Const aHeight : Single);
      Procedure DrawAxisBar(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aAxisName : String; Const aVal, aMaxVal : Single; Const aUnitSuffix : String;
         Const aBarCol, aTrackCol, aTextCol : TAlphaColor);
   Protected
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function UnitMode    : TNeoGyroUnitPicker;
      Function RotationRate(Const aX, aY, aZ : Single) : TNeoGyroscopeMeter;
      Function MaxRate     (Const aRadPerSec : Single) : TNeoGyroscopeMeter;

      Function TotalSpeed : Single;
      Property PropX : Single Read FRateX;
      Property PropY : Single Read FRateY;
      Property PropZ : Single Read FRateZ;
   End;

Implementation

Uses
   NeoUI.Style.Neumorphism;

Const
   CGravityMs2 = 9.80665;
   CRadToDeg   = 57.2957795;

{ Pickers }

Constructor TNeoInclinometerStylePicker.Create(Const aOwner : TNeoInclinometer);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoInclinometerStylePicker.SpiritLevel : TNeoInclinometer;
Begin
FOwner.FStyle := TNeoInclinometerStyle.isSpiritLevel;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoInclinometerStylePicker.Horizon : TNeoInclinometer;
Begin
FOwner.FStyle := TNeoInclinometerStyle.isHorizon;
FOwner.InvalidateControl;
Result := FOwner;
End;

Constructor TNeoGyroUnitPicker.Create(Const aOwner : TNeoGyroscopeMeter);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoGyroUnitPicker.RadPerSec : TNeoGyroscopeMeter;
Begin
FOwner.FUnitMode := TNeoGyroUnitMode.guRadPerSec;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoGyroUnitPicker.DegPerSec : TNeoGyroscopeMeter;
Begin
FOwner.FUnitMode := TNeoGyroUnitMode.guDegPerSec;
FOwner.InvalidateControl;
Result := FOwner;
End;

{ TNeoInclinometer }

Constructor TNeoInclinometer.Create;
Begin
Inherited Create;
PropWidth       := 200;
PropHeight      := 200;
FStyle          := TNeoInclinometerStyle.isSpiritLevel;
FPitch          := 0;
FRoll           := 0;
FMaxTilt        := 45.0;
FLevelTolerance := 2.0;
FSmoothing      := 0.12;
FHasSample      := False;
FShowReadout    := True;
FLastRadius     := -1;
FStylePicker    := TNeoInclinometerStylePicker.Create(Self);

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

FPathBuilder := TSkPathBuilder.Create;
End;

Destructor TNeoInclinometer.Destroy;
Begin
FreeAndNil(FStylePicker);
FFillPaint   := Nil;
FStrokePaint := Nil;
FTextPaint   := Nil;
FPathBuilder := Nil;
FValFont     := Nil;
FLblFont     := Nil;
Inherited Destroy;
End;

Function TNeoInclinometer.Style : TNeoInclinometerStylePicker;
Begin
Result := FStylePicker;
End;

Function TNeoInclinometer.Pitch(Const aDegrees : Single) : TNeoInclinometer;
Var
   LTarget : Single;
   LNext   : Single;
Begin
LTarget := EnsureRange(aDegrees, -90.0, 90.0);
If (Not FHasSample) Or (FSmoothing >= 0.999) Then
   Begin
   FPitch     := LTarget;
   FHasSample := True;
   End
Else
   Begin
   LNext := FPitch + (LTarget - FPitch) * FSmoothing;
   If Abs(LNext - FPitch) < 0.05 Then
      Exit(Self);
   FPitch := LNext;
   End;
InvalidateControl;
Result := Self;
End;

Function TNeoInclinometer.Roll(Const aDegrees : Single) : TNeoInclinometer;
Var
   LTarget : Single;
   LNext   : Single;
Begin
LTarget := EnsureRange(aDegrees, -90.0, 90.0);
If (Not FHasSample) Or (FSmoothing >= 0.999) Then
   Begin
   FRoll      := LTarget;
   FHasSample := True;
   End
Else
   Begin
   LNext := FRoll + (LTarget - FRoll) * FSmoothing;
   If Abs(LNext - FRoll) < 0.05 Then
      Exit(Self);
   FRoll := LNext;
   End;
InvalidateControl;
Result := Self;
End;

Function TNeoInclinometer.Tilt(Const aPitchDeg, aRollDeg : Single) : TNeoInclinometer;
Var
   LPTarget : Single;
   LRTarget : Single;
   LPNext   : Single;
   LRNext   : Single;
Begin
LPTarget := EnsureRange(aPitchDeg, -90.0, 90.0);
LRTarget := EnsureRange(aRollDeg,  -90.0, 90.0);
If (Not FHasSample) Or (FSmoothing >= 0.999) Then
   Begin
   FPitch     := LPTarget;
   FRoll      := LRTarget;
   FHasSample := True;
   End
Else
   Begin
   LPNext := FPitch + (LPTarget - FPitch) * FSmoothing;
   LRNext := FRoll  + (LRTarget - FRoll)  * FSmoothing;
   If (Abs(LPNext - FPitch) < 0.05) And (Abs(LRNext - FRoll) < 0.05) Then
      Exit(Self);
   FPitch := LPNext;
   FRoll  := LRNext;
   End;
InvalidateControl;
Result := Self;
End;

Function TNeoInclinometer.MaxTilt(Const aDegrees : Single) : TNeoInclinometer;
Begin
FMaxTilt := Max(5.0, aDegrees);
InvalidateControl;
Result := Self;
End;

Function TNeoInclinometer.LevelTolerance(Const aDegrees : Single) : TNeoInclinometer;
Begin
FLevelTolerance := Max(0.2, aDegrees);
InvalidateControl;
Result := Self;
End;

Function TNeoInclinometer.Smoothing(Const aAlpha : Single) : TNeoInclinometer;
Begin
FSmoothing := EnsureRange(aAlpha, 0.02, 1.0);
Result := Self;
End;

Function TNeoInclinometer.ShowReadout(Const aValue : Boolean) : TNeoInclinometer;
Begin
FShowReadout := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoInclinometer.IsLevel : Boolean;
Begin
Result := (Abs(FPitch) <= FLevelTolerance) And (Abs(FRoll) <= FLevelTolerance);
End;

Procedure TNeoInclinometer.EnsureFonts(Const aRadius : Single);
Begin
If Abs(aRadius - FLastRadius) < 0.5 Then
   Exit;
FLastRadius := aRadius;
FValFont    := CachedFont('', Max(10.0, aRadius * 0.16), TSkFontStyle.Bold);
FLblFont    := CachedFont('', Max(8.5,  aRadius * 0.12), TSkFontStyle.Normal);
End;

Procedure TNeoInclinometer.PaintSpiritLevel(Const aCanvas : ISkCanvas; Const aCenter : TPointF;
   Const aRadius : Single; Const aDark : Boolean; Const aBgCol, aTextCol, aAccentCol : TAlphaColor);
Var
   LNx, LNy   : Single;
   LMag       : Single;
   LBubR      : Single;
   LMaxOff    : Single;
   LBubPos    : TPointF;
   LLevel     : Boolean;
   LBubCol    : TAlphaColor;
   LRingCol   : TAlphaColor;
   LIsNeu     : Boolean;
   LInnerR    : Single;
Begin
LIsNeu := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
LLevel := IsLevel;
If LLevel Then
   LBubCol := $FF10B981
Else
   LBubCol := aAccentCol;
LRingCol := TNeoColors.WithAlpha(aTextCol, 0.18);

{ Base circular do nível bolha }
If LIsNeu Then
   Begin
   TNeoNeu.DrawRaisedRect(aCanvas,
      RectF(aCenter.X - aRadius, aCenter.Y - aRadius, aCenter.X + aRadius, aCenter.Y + aRadius),
      aRadius, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsFlat);
   LInnerR := aRadius * 0.90;
   TNeoNeu.DrawInsetRect(aCanvas,
      RectF(aCenter.X - LInnerR, aCenter.Y - LInnerR, aCenter.X + LInnerR, aCenter.Y + LInnerR),
      LInnerR, TNeoNeuDepth.ndDeep);
   End
Else
   Begin
   FFillPaint.Color := aBgCol;
   aCanvas.DrawCircle(aCenter, aRadius, FFillPaint);

   FStrokePaint.Color       := LRingCol;
   FStrokePaint.StrokeWidth := 2.0;
   aCanvas.DrawCircle(aCenter, aRadius, FStrokePaint);
   End;

{ Anéis concêntricos de referência (33%, 66% e alvo central) }
FStrokePaint.Color       := TNeoColors.WithAlpha(aTextCol, 0.12);
FStrokePaint.StrokeWidth := 1.0;
aCanvas.DrawCircle(aCenter, aRadius * 0.66, FStrokePaint);
aCanvas.DrawCircle(aCenter, aRadius * 0.34, FStrokePaint);

{ Mira em cruz }
aCanvas.DrawLine(aCenter.X - aRadius * 0.88, aCenter.Y, aCenter.X + aRadius * 0.88, aCenter.Y, FStrokePaint);
aCanvas.DrawLine(aCenter.X, aCenter.Y - aRadius * 0.88, aCenter.X, aCenter.Y + aRadius * 0.88, FStrokePaint);

{ Posição da bolha normalizada dentro do disco }
LBubR   := aRadius * 0.17;
LMaxOff := aRadius - LBubR - 6.0;
LNx     := FRoll  / FMaxTilt;
LNy     := -FPitch / FMaxTilt;
LMag    := Sqrt(LNx * LNx + LNy * LNy);
If LMag > 1.0 Then
   Begin
   LNx := LNx / LMag;
   LNy := LNy / LMag;
   End;
LBubPos := PointF(aCenter.X + LNx * LMaxOff, aCenter.Y + LNy * LMaxOff);

{ Halo suave + bolha translúcida + reflexo especular }
If LIsNeu Then
   TNeoNeu.DrawRaisedSphere(aCanvas, LBubPos, LBubR, LBubCol, True)
Else
   Begin
   FFillPaint.Color := TNeoColors.WithAlpha(LBubCol, 0.22);
   aCanvas.DrawCircle(LBubPos, LBubR * 1.38, FFillPaint);

   FFillPaint.Color := LBubCol;
   aCanvas.DrawCircle(LBubPos, LBubR, FFillPaint);

   FFillPaint.Color := $66FFFFFF;
   aCanvas.DrawCircle(PointF(LBubPos.X - LBubR * 0.28, LBubPos.Y - LBubR * 0.28), LBubR * 0.32, FFillPaint);
   End;

{ Anel alvo central (fica verde quando nivelado) }
If LLevel Then
   FStrokePaint.Color := $FF10B981
Else
   FStrokePaint.Color := TNeoColors.WithAlpha(aTextCol, 0.45);
FStrokePaint.StrokeWidth := 1.8;
aCanvas.DrawCircle(aCenter, LBubR * 1.15, FStrokePaint);
End;

Procedure TNeoInclinometer.PaintHorizon(Const aCanvas : ISkCanvas; Const aCenter : TPointF;
   Const aRadius : Single; Const aTextCol : TAlphaColor);
Var
   LClipPath : ISkPath;
   LPitchPx  : Single;
   LDeg      : Integer;
   LY        : Single;
   LW        : Single;
   LI        : Integer;
   LRad      : Single;
   LRetCol   : TAlphaColor;
   LIsNeu    : Boolean;
   LVisorR   : Single;
Begin
LIsNeu := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
If LIsNeu Then
   Begin
   TNeoNeu.DrawRaisedRect(aCanvas,
      RectF(aCenter.X - aRadius, aCenter.Y - aRadius, aCenter.X + aRadius, aCenter.Y + aRadius),
      aRadius, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsFlat);
   LVisorR := aRadius * 0.90;
   End
Else
   LVisorR := aRadius;

FPathBuilder.AddCircle(aCenter.X, aCenter.Y, LVisorR);
LClipPath := FPathBuilder.Detach;

aCanvas.Save;
Try
   aCanvas.ClipPath(LClipPath, TSkClipOp.Intersect, True);
   aCanvas.Translate(aCenter.X, aCenter.Y);
   aCanvas.Rotate(-FRoll);

   LPitchPx := EnsureRange(FPitch / FMaxTilt, -1.0, 1.0) * (aRadius * 0.75);

   { Céu (azul aeronáutico) }
   FFillPaint.Color := $FF0284C7;
   aCanvas.DrawRect(TRectF.Create(-aRadius * 2.0, -aRadius * 2.0, aRadius * 2.0, LPitchPx), FFillPaint);

   { Solo (âmbar/terracota aeronáutico) }
   FFillPaint.Color := $FF78350F;
   aCanvas.DrawRect(TRectF.Create(-aRadius * 2.0, LPitchPx, aRadius * 2.0, aRadius * 2.0), FFillPaint);

   { Linha do horizonte }
   FStrokePaint.Color       := $FFFFFFFF;
   FStrokePaint.StrokeWidth := 2.0;
   aCanvas.DrawLine(-aRadius * 1.5, LPitchPx, aRadius * 1.5, LPitchPx, FStrokePaint);

   { Escala de Pitch (-30° a +30° a cada 10°) }
   FStrokePaint.Color       := $CCFFFFFF;
   FStrokePaint.StrokeWidth := 1.4;
   For LDeg := -30 To 30 Do
      If (LDeg <> 0) And ((LDeg Mod 10) = 0) Then
         Begin
         LY := LPitchPx - (LDeg / FMaxTilt) * (aRadius * 0.75);
         If (LDeg Mod 20) = 0 Then
            LW := aRadius * 0.28
         Else
            LW := aRadius * 0.16;
         aCanvas.DrawLine(-LW, LY, LW, LY, FStrokePaint);
         End;
Finally
   aCanvas.Restore;
   End;

{ Arco de rolagem (Bank Angle) no topo }
FStrokePaint.Color       := $CCFFFFFF;
FStrokePaint.StrokeWidth := 1.3;
For LI := -3 To 3 Do
   Begin
   LRad := DegToRad(LI * 15.0 - 90.0);
   aCanvas.DrawLine(
      aCenter.X + Cos(LRad) * (aRadius * 0.85),
      aCenter.Y + Sin(LRad) * (aRadius * 0.85),
      aCenter.X + Cos(LRad) * (aRadius * 0.94),
      aCenter.Y + Sin(LRad) * (aRadius * 0.94),
      FStrokePaint);
   End;

{ Retículo fixo da aeronave no centro }
LRetCol := $FFFACC15;
FStrokePaint.Color       := LRetCol;
FStrokePaint.StrokeWidth := 2.8;
aCanvas.DrawLine(aCenter.X - aRadius * 0.34, aCenter.Y, aCenter.X - aRadius * 0.10, aCenter.Y, FStrokePaint);
aCanvas.DrawLine(aCenter.X + aRadius * 0.10, aCenter.Y, aCenter.X + aRadius * 0.34, aCenter.Y, FStrokePaint);
aCanvas.DrawLine(aCenter.X - aRadius * 0.10, aCenter.Y, aCenter.X - aRadius * 0.10, aCenter.Y + 6.0, FStrokePaint);
aCanvas.DrawLine(aCenter.X + aRadius * 0.10, aCenter.Y, aCenter.X + aRadius * 0.10, aCenter.Y + 6.0, FStrokePaint);
FFillPaint.Color := LRetCol;
aCanvas.DrawCircle(aCenter, 3.0, FFillPaint);

{ Bezel externo }
If Not LIsNeu Then
   Begin
   FStrokePaint.Color       := TNeoColors.WithAlpha(aTextCol, 0.26);
   FStrokePaint.StrokeWidth := 2.2;
   aCanvas.DrawCircle(aCenter, aRadius, FStrokePaint);
   End;
End;

Procedure TNeoInclinometer.PaintMidground(Const aCanvas : ISkCanvas);
Var
   LRect      : TRectF;
   LDark      : Boolean;
   LBgCol     : TAlphaColor;
   LTextCol   : TAlphaColor;
   LAccentCol : TAlphaColor;
   LPillBg    : TAlphaColor;
   LReadH     : Single;
   LDialRect  : TRectF;
   LCenter    : TPointF;
   LRadius    : Single;
   LTxt       : String;
   LBounds    : TRectF;
   LPillR     : TRectF;
Begin
LRect := GetLocalRect;
LDark := NeoTheme.Mode = TNeoThemeMode.tmDark;

LBgCol := NeoTheme.ActiveRole(FRole).Panels.Primary.Background.Color;
If LBgCol = TAlphaColors.Null Then
   Begin
   If LDark Then LBgCol := $FF1E293B Else LBgCol := $FFFFFFFF;
   End;
LTextCol := NeoTheme.ActiveRole(FRole).Typography.Title.Color;
If LTextCol = TAlphaColors.Null Then
   Begin
   If LDark Then LTextCol := $FFF8FAFC Else LTextCol := $FF0F172A;
   End;
LAccentCol := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
If LAccentCol = TAlphaColors.Null Then
   LAccentCol := $FF2563EB;
If LDark Then
   LPillBg := $FF0F172A
Else
   LPillBg := $FFF1F5F9;

If FShowReadout Then
   LReadH := 28.0
Else
   LReadH := 0.0;

LDialRect := TRectF.Create(LRect.Left, LRect.Top, LRect.Right, LRect.Bottom - LReadH);
LCenter   := LDialRect.CenterPoint;
LRadius   := (Min(LDialRect.Width, LDialRect.Height) * 0.5) - 4.0;
If LRadius < 20.0 Then
   Exit;

EnsureFonts(LRadius);

If FStyle = TNeoInclinometerStyle.isHorizon Then
   PaintHorizon(aCanvas, LCenter, LRadius, LTextCol)
Else
   PaintSpiritLevel(aCanvas, LCenter, LRadius, LDark, LBgCol, LTextCol, LAccentCol);

If FShowReadout Then
   Begin
   If IsLevel Then
      LTxt := Format('Pitch %+.1f°  ·  Roll %+.1f°  ·  OK', [FPitch, FRoll])
   Else
      LTxt := Format('Pitch %+.1f°  ·  Roll %+.1f°', [FPitch, FRoll]);
   FLblFont.MeasureText(LTxt, LBounds);
   LPillR := TRectF.Create(
      LRect.CenterPoint.X - LBounds.Width * 0.5 - 12.0,
      LRect.Bottom - 24.0,
      LRect.CenterPoint.X + LBounds.Width * 0.5 + 12.0,
      LRect.Bottom - 2.0);
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      TNeoNeu.DrawInsetRect(aCanvas, LPillR, 10.0, TNeoNeuDepth.ndSubtle, TNeoNeu.ActiveTokens.Surface, 0.92)
   Else
      Begin
      FFillPaint.Color := LPillBg;
      aCanvas.DrawRoundRect(LPillR, 10, 10, FFillPaint);
      End;
   If IsLevel Then
      FTextPaint.Color := $FF10B981
   Else
      FTextPaint.Color := LTextCol;
   aCanvas.DrawSimpleText(LTxt,
      LPillR.CenterPoint.X - LBounds.Width * 0.5,
      LPillR.CenterPoint.Y + LBounds.Height * 0.35,
      FLblFont, FTextPaint);
   End;
End;

{ TNeoAccelerometerMeter }

Constructor TNeoAccelerometerMeter.Create;
Begin
Inherited Create;
PropWidth     := 300;
PropHeight    := 156;
FAccelX       := 0;
FAccelY       := 0;
FAccelZ       := CGravityMs2;
FPeakG        := 1.0;
FMaxG         := 2.5;
FShowVector   := True;
FShowAxisBars := True;
FLastH        := -1;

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
End;

Destructor TNeoAccelerometerMeter.Destroy;
Begin
FFillPaint   := Nil;
FStrokePaint := Nil;
FTextPaint   := Nil;
FValFont     := Nil;
FLblFont     := Nil;
Inherited Destroy;
End;

Function TNeoAccelerometerMeter.Acceleration(Const aX, aY, aZ : Single) : TNeoAccelerometerMeter;
Var
   LG : Single;
Begin
FAccelX := aX;
FAccelY := aY;
FAccelZ := aZ;
LG      := TotalG;
If LG > FPeakG Then
   FPeakG := LG;
InvalidateControl;
Result := Self;
End;

Function TNeoAccelerometerMeter.MaxG(Const aValue : Single) : TNeoAccelerometerMeter;
Begin
FMaxG := Max(0.5, aValue);
InvalidateControl;
Result := Self;
End;

Function TNeoAccelerometerMeter.ShowVector(Const aValue : Boolean) : TNeoAccelerometerMeter;
Begin
FShowVector := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoAccelerometerMeter.ShowAxisBars(Const aValue : Boolean) : TNeoAccelerometerMeter;
Begin
FShowAxisBars := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoAccelerometerMeter.ResetPeak : TNeoAccelerometerMeter;
Begin
FPeakG := TotalG;
InvalidateControl;
Result := Self;
End;

Function TNeoAccelerometerMeter.TotalG : Single;
Begin
Result := Sqrt(FAccelX * FAccelX + FAccelY * FAccelY + FAccelZ * FAccelZ) / CGravityMs2;
End;

Procedure TNeoAccelerometerMeter.EnsureFonts(Const aHeight : Single);
Begin
If Abs(aHeight - FLastH) < 0.5 Then
   Exit;
FLastH   := aHeight;
FValFont := CachedFont('', 12.0, TSkFontStyle.Bold);
FLblFont := CachedFont('', 10.5, TSkFontStyle.Normal);
End;

Procedure TNeoAccelerometerMeter.DrawAxisBar(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aAxisName : String; Const aVal, aMaxVal : Single;
   Const aBarCol, aTrackCol, aTextCol : TAlphaColor);
Var
   LBarR   : TRectF;
   LMidX   : Single;
   LNorm   : Single;
   LFillR  : TRectF;
   LValTxt : String;
   LBounds : TRectF;
Begin
FTextPaint.Color := aBarCol;
aCanvas.DrawSimpleText(aAxisName, aRect.Left, aRect.Top + 11.0, FValFont, FTextPaint);

LValTxt := Format('%+.2f m/s²', [aVal]);
FLblFont.MeasureText(LValTxt, LBounds);
FTextPaint.Color := aTextCol;
aCanvas.DrawSimpleText(LValTxt, aRect.Right - LBounds.Width, aRect.Top + 11.0, FLblFont, FTextPaint);

LBarR := TRectF.Create(aRect.Left, aRect.Top + 15.0, aRect.Right, aRect.Top + 26.0);
LMidX := LBarR.CenterPoint.X;
LNorm := EnsureRange(aVal / Max(0.1, aMaxVal), -1.0, 1.0);
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   TNeoNeu.DrawInsetRect(aCanvas, LBarR, LBarR.Height * 0.5, TNeoNeuDepth.ndDeep);
   If Abs(LNorm) >= 0.02 Then
      Begin
      Var LPad  : Single := LBarR.Height * 0.5;
      Var LEndX : Single := LMidX + ((LBarR.Width * 0.5 - LPad) * LNorm);
      Var LBld  : ISkPathBuilder := TSkPathBuilder.Create;
      LBld.MoveTo(LMidX, LBarR.CenterPoint.Y);
      LBld.LineTo(LEndX, LBarR.CenterPoint.Y);
      TNeoNeu.DrawRaisedAccentPath(aCanvas, LBld.Snapshot, Max(4.5, LBarR.Height - 4.0), aBarCol);
      End;
   End
Else
   Begin
   LBarR := TRectF.Create(aRect.Left, aRect.Top + 16.0, aRect.Right, aRect.Top + 24.0);
   FFillPaint.Color := aTrackCol;
   aCanvas.DrawRoundRect(LBarR, 4, 4, FFillPaint);

   If LNorm >= 0 Then
      LFillR := TRectF.Create(LMidX, LBarR.Top, LMidX + (LBarR.Width * 0.5 * LNorm), LBarR.Bottom)
   Else
      LFillR := TRectF.Create(LMidX + (LBarR.Width * 0.5 * LNorm), LBarR.Top, LMidX, LBarR.Bottom);

   If LFillR.Width >= 1.5 Then
      Begin
      FFillPaint.Color := aBarCol;
      aCanvas.DrawRoundRect(LFillR, 4, 4, FFillPaint);
      End;
   End;

FStrokePaint.Color       := TNeoColors.WithAlpha(aTextCol, 0.35);
FStrokePaint.StrokeWidth := 1.0;
aCanvas.DrawLine(LMidX, LBarR.Top - 1.5, LMidX, LBarR.Bottom + 1.5, FStrokePaint);
End;

Procedure TNeoAccelerometerMeter.PaintMidground(Const aCanvas : ISkCanvas);
Var
   LRect      : TRectF;
   LDark      : Boolean;
   LBgCol     : TAlphaColor;
   LTextCol   : TAlphaColor;
   LTrackCol  : TAlphaColor;
   LAccentCol : TAlphaColor;
   LRadarSide : Single;
   LCenter    : TPointF;
   LRadius    : Single;
   LGx, LGy   : Single;
   LMag       : Single;
   LBallPos   : TPointF;
   LPeakR     : Single;
   LBarsX     : Single;
   LBarsW     : Single;
   LBarY      : Single;
   LMaxMs2    : Single;
   LTxt       : String;
   LBounds    : TRectF;
Begin
LRect := GetLocalRect;
If (LRect.Width < 80) Or (LRect.Height < 80) Then
   Exit;

EnsureFonts(LRect.Height);

LDark := NeoTheme.Mode = TNeoThemeMode.tmDark;
LBgCol := NeoTheme.ActiveRole(FRole).Panels.Primary.Background.Color;
If LBgCol = TAlphaColors.Null Then
   Begin
   If LDark Then LBgCol := $FF1E293B Else LBgCol := $FFFFFFFF;
   End;
LTextCol := NeoTheme.ActiveRole(FRole).Typography.Title.Color;
If LTextCol = TAlphaColors.Null Then
   Begin
   If LDark Then LTextCol := $FFF8FAFC Else LTextCol := $FF0F172A;
   End;
LAccentCol := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
If LAccentCol = TAlphaColors.Null Then
   LAccentCol := $FF2563EB;
If LDark Then
   LTrackCol := $FF334155
Else
   LTrackCol := $FFE2E8F0;

If FShowAxisBars And (LRect.Width >= 220) Then
   LRadarSide := Min(LRect.Height - 8.0, LRect.Width * 0.44)
Else
   LRadarSide := Min(LRect.Width, LRect.Height) - 8.0;

LCenter := PointF(LRect.Left + LRadarSide * 0.5 + 4.0, LRect.CenterPoint.Y);
LRadius := Max(24.0, LRadarSide * 0.5 - 4.0);

{ 1. Radar G-Force 2D }
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   TNeoNeu.DrawRaisedRect(aCanvas,
      RectF(LCenter.X - LRadius, LCenter.Y - LRadius, LCenter.X + LRadius, LCenter.Y + LRadius),
      LRadius, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsFlat);
   Var LWellR : Single := LRadius * 0.90;
   TNeoNeu.DrawInsetRect(aCanvas,
      RectF(LCenter.X - LWellR, LCenter.Y - LWellR, LCenter.X + LWellR, LCenter.Y + LWellR),
      LWellR, TNeoNeuDepth.ndDeep);
   End
Else
   Begin
   FFillPaint.Color := LBgCol;
   aCanvas.DrawCircle(LCenter, LRadius, FFillPaint);

   FStrokePaint.Color       := TNeoColors.WithAlpha(LTextCol, 0.16);
   FStrokePaint.StrokeWidth := 1.5;
   aCanvas.DrawCircle(LCenter, LRadius, FStrokePaint);
   End;

FStrokePaint.Color       := TNeoColors.WithAlpha(LTextCol, 0.11);
FStrokePaint.StrokeWidth := 1.0;
aCanvas.DrawCircle(LCenter, LRadius * 0.66, FStrokePaint);
aCanvas.DrawCircle(LCenter, LRadius * 0.33, FStrokePaint);
aCanvas.DrawLine(LCenter.X - LRadius * 0.90, LCenter.Y, LCenter.X + LRadius * 0.90, LCenter.Y, FStrokePaint);
aCanvas.DrawLine(LCenter.X, LCenter.Y - LRadius * 0.90, LCenter.X, LCenter.Y + LRadius * 0.90, FStrokePaint);

{ Anel de Pico G }
LPeakR := EnsureRange(FPeakG / FMaxG, 0.05, 1.0) * (LRadius - 4.0);
FStrokePaint.Color       := $66F59E0B;
FStrokePaint.StrokeWidth := 1.5;
aCanvas.DrawCircle(LCenter, LPeakR, FStrokePaint);

{ Vetor + Esfera G }
LGx  := (FAccelX / CGravityMs2) / FMaxG;
LGy  := -(FAccelY / CGravityMs2) / FMaxG;
LMag := Sqrt(LGx * LGx + LGy * LGy);
If LMag > 1.0 Then
   Begin
   LGx := LGx / LMag;
   LGy := LGy / LMag;
   End;
LBallPos := PointF(LCenter.X + LGx * (LRadius - 10.0), LCenter.Y + LGy * (LRadius - 10.0));

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   If FShowVector And ((Abs(LBallPos.X - LCenter.X) > 1.0) Or (Abs(LBallPos.Y - LCenter.Y) > 1.0)) Then
      Begin
      Var LVecBld : ISkPathBuilder := TSkPathBuilder.Create;
      LVecBld.MoveTo(LCenter.X, LCenter.Y);
      LVecBld.LineTo(LBallPos.X, LBallPos.Y);
      TNeoNeu.DrawRaisedAccentPath(aCanvas, LVecBld.Snapshot, 3.2, LAccentCol);
      End;
   TNeoNeu.DrawRaisedSphere(aCanvas, LBallPos, 7.5, LAccentCol, True);
   End
Else
   Begin
   If FShowVector Then
      Begin
      FStrokePaint.Color       := TNeoColors.WithAlpha(LAccentCol, 0.70);
      FStrokePaint.StrokeWidth := 2.4;
      aCanvas.DrawLine(LCenter.X, LCenter.Y, LBallPos.X, LBallPos.Y, FStrokePaint);
      End;

   FFillPaint.Color := TNeoColors.WithAlpha(LAccentCol, 0.25);
   aCanvas.DrawCircle(LBallPos, 11.0, FFillPaint);
   FFillPaint.Color := LAccentCol;
   aCanvas.DrawCircle(LBallPos, 6.5, FFillPaint);
   End;

{ 2. Barras bidirecionais X / Y / Z + Total G }
If FShowAxisBars And (LRect.Width >= 220) Then
   Begin
   LBarsX  := LRect.Left + LRadarSide + 16.0;
   LBarsW  := Max(60.0, LRect.Right - LBarsX - 6.0);
   LMaxMs2 := FMaxG * CGravityMs2;
   LBarY   := LRect.Top + 8.0;

   DrawAxisBar(aCanvas, TRectF.Create(LBarsX, LBarY, LBarsX + LBarsW, LBarY + 28.0),
      'X', FAccelX, LMaxMs2, $FFEF4444, LTrackCol, LTextCol);
   DrawAxisBar(aCanvas, TRectF.Create(LBarsX, LBarY + 34.0, LBarsX + LBarsW, LBarY + 62.0),
      'Y', FAccelY, LMaxMs2, $FF10B981, LTrackCol, LTextCol);
   DrawAxisBar(aCanvas, TRectF.Create(LBarsX, LBarY + 68.0, LBarsX + LBarsW, LBarY + 96.0),
      'Z', FAccelZ, LMaxMs2, $FF3B82F6, LTrackCol, LTextCol);

   LTxt := Format('|G| %.2fg   ·   Pico %.2fg', [TotalG, FPeakG]);
   FLblFont.MeasureText(LTxt, LBounds);
   FTextPaint.Color := TNeoColors.WithAlpha(LTextCol, 0.78);
   aCanvas.DrawSimpleText(LTxt, LBarsX, LBarY + 116.0, FLblFont, FTextPaint);
   End;
End;

{ TNeoGyroscopeMeter }

Constructor TNeoGyroscopeMeter.Create;
Begin
Inherited Create;
PropWidth    := 300;
PropHeight   := 156;
FRateX       := 0;
FRateY       := 0;
FRateZ       := 0;
FMaxRate     := 6.0;
FUnitMode    := TNeoGyroUnitMode.guRadPerSec;
FLastH       := -1;
FUnitPicker  := TNeoGyroUnitPicker.Create(Self);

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
End;

Destructor TNeoGyroscopeMeter.Destroy;
Begin
FreeAndNil(FUnitPicker);
FFillPaint   := Nil;
FStrokePaint := Nil;
FTextPaint   := Nil;
FValFont     := Nil;
FLblFont     := Nil;
Inherited Destroy;
End;

Function TNeoGyroscopeMeter.UnitMode : TNeoGyroUnitPicker;
Begin
Result := FUnitPicker;
End;

Function TNeoGyroscopeMeter.RotationRate(Const aX, aY, aZ : Single) : TNeoGyroscopeMeter;
Begin
FRateX := aX;
FRateY := aY;
FRateZ := aZ;
InvalidateControl;
Result := Self;
End;

Function TNeoGyroscopeMeter.MaxRate(Const aRadPerSec : Single) : TNeoGyroscopeMeter;
Begin
FMaxRate := Max(0.5, aRadPerSec);
InvalidateControl;
Result := Self;
End;

Function TNeoGyroscopeMeter.TotalSpeed : Single;
Begin
Result := Sqrt(FRateX * FRateX + FRateY * FRateY + FRateZ * FRateZ);
End;

Procedure TNeoGyroscopeMeter.EnsureFonts(Const aHeight : Single);
Begin
If Abs(aHeight - FLastH) < 0.5 Then
   Exit;
FLastH   := aHeight;
FValFont := CachedFont('', 12.0, TSkFontStyle.Bold);
FLblFont := CachedFont('', 10.5, TSkFontStyle.Normal);
End;

Procedure TNeoGyroscopeMeter.DrawAxisBar(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aAxisName : String; Const aVal, aMaxVal : Single; Const aUnitSuffix : String;
   Const aBarCol, aTrackCol, aTextCol : TAlphaColor);
Var
   LBarR   : TRectF;
   LMidX   : Single;
   LNorm   : Single;
   LFillR  : TRectF;
   LValTxt : String;
   LBounds : TRectF;
Begin
FTextPaint.Color := aBarCol;
aCanvas.DrawSimpleText(aAxisName, aRect.Left, aRect.Top + 11.0, FValFont, FTextPaint);

LValTxt := Format('%+.1f %s', [aVal, aUnitSuffix]);
FLblFont.MeasureText(LValTxt, LBounds);
FTextPaint.Color := aTextCol;
aCanvas.DrawSimpleText(LValTxt, aRect.Right - LBounds.Width, aRect.Top + 11.0, FLblFont, FTextPaint);

LBarR := TRectF.Create(aRect.Left, aRect.Top + 15.0, aRect.Right, aRect.Top + 26.0);
LMidX := LBarR.CenterPoint.X;
LNorm := EnsureRange(aVal / Max(0.1, aMaxVal), -1.0, 1.0);
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   TNeoNeu.DrawInsetRect(aCanvas, LBarR, LBarR.Height * 0.5, TNeoNeuDepth.ndDeep);
   If Abs(LNorm) >= 0.02 Then
      Begin
      Var LPad  : Single := LBarR.Height * 0.5;
      Var LEndX : Single := LMidX + ((LBarR.Width * 0.5 - LPad) * LNorm);
      Var LBld  : ISkPathBuilder := TSkPathBuilder.Create;
      LBld.MoveTo(LMidX, LBarR.CenterPoint.Y);
      LBld.LineTo(LEndX, LBarR.CenterPoint.Y);
      TNeoNeu.DrawRaisedAccentPath(aCanvas, LBld.Snapshot, Max(4.5, LBarR.Height - 4.0), aBarCol);
      End;
   End
Else
   Begin
   LBarR := TRectF.Create(aRect.Left, aRect.Top + 16.0, aRect.Right, aRect.Top + 24.0);
   FFillPaint.Color := aTrackCol;
   aCanvas.DrawRoundRect(LBarR, 4, 4, FFillPaint);

   If LNorm >= 0 Then
      LFillR := TRectF.Create(LMidX, LBarR.Top, LMidX + (LBarR.Width * 0.5 * LNorm), LBarR.Bottom)
   Else
      LFillR := TRectF.Create(LMidX + (LBarR.Width * 0.5 * LNorm), LBarR.Top, LMidX, LBarR.Bottom);

   If LFillR.Width >= 1.5 Then
      Begin
      FFillPaint.Color := aBarCol;
      aCanvas.DrawRoundRect(LFillR, 4, 4, FFillPaint);
      End;
   End;

FStrokePaint.Color       := TNeoColors.WithAlpha(aTextCol, 0.35);
FStrokePaint.StrokeWidth := 1.0;
aCanvas.DrawLine(LMidX, LBarR.Top - 1.5, LMidX, LBarR.Bottom + 1.5, FStrokePaint);
End;

Procedure TNeoGyroscopeMeter.PaintMidground(Const aCanvas : ISkCanvas);
Var
   LRect     : TRectF;
   LDark     : Boolean;
   LTextCol  : TAlphaColor;
   LTrackCol : TAlphaColor;
   LOrbSide  : Single;
   LCenter   : TPointF;
   LOuterR   : Single;
   LMidR     : Single;
   LInnerR   : Single;
   LStrokeW  : Single;
   LMul      : Single;
   LUnitTxt  : String;
   LBarsX    : Single;
   LBarsW    : Single;
   LBarY     : Single;
   LTxt      : String;
   LBounds   : TRectF;

   Procedure DrawOrbitalRing(Const aRingR, aRate : Single; Const aCol : TAlphaColor);
   Var
      LOval  : TRectF;
      LSweep : Single;
      LBld   : ISkPathBuilder;
   Begin
   LOval  := TRectF.Create(LCenter.X - aRingR, LCenter.Y - aRingR, LCenter.X + aRingR, LCenter.Y + aRingR);
   LSweep := EnsureRange(aRate / FMaxRate, -1.0, 1.0) * 165.0;
   If Abs(LSweep) < 2.0 Then
      LSweep := 2.0;

   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      Begin
      TNeoNeu.DrawInsetArc(aCanvas, LOval, 0.0, 360.0, LStrokeW + 1.5);
      LBld := TSkPathBuilder.Create;
      LBld.AddArc(LOval, -90.0, LSweep);
      TNeoNeu.DrawRaisedAccentPath(aCanvas, LBld.Snapshot, Max(3.2, LStrokeW - 1.5), aCol);
      End
   Else
      Begin
      FStrokePaint.Color       := LTrackCol;
      FStrokePaint.StrokeWidth := LStrokeW;
      aCanvas.DrawCircle(LCenter, aRingR, FStrokePaint);

      FStrokePaint.Color := aCol;
      aCanvas.DrawArc(LOval, -90.0, LSweep, False, FStrokePaint);
      End;
   End;

Begin
LRect := GetLocalRect;
If (LRect.Width < 80) Or (LRect.Height < 80) Then
   Exit;

EnsureFonts(LRect.Height);

LDark := NeoTheme.Mode = TNeoThemeMode.tmDark;
LTextCol := NeoTheme.ActiveRole(FRole).Typography.Title.Color;
If LTextCol = TAlphaColors.Null Then
   Begin
   If LDark Then LTextCol := $FFF8FAFC Else LTextCol := $FF0F172A;
   End;
If LDark Then
   LTrackCol := $FF334155
Else
   LTrackCol := $FFE2E8F0;

If FUnitMode = TNeoGyroUnitMode.guDegPerSec Then
   Begin
   LMul     := CRadToDeg;
   LUnitTxt := '°/s';
   End
Else
   Begin
   LMul     := 1.0;
   LUnitTxt := 'rad/s';
   End;

If LRect.Width >= 220 Then
   LOrbSide := Min(LRect.Height - 8.0, LRect.Width * 0.44)
Else
   LOrbSide := Min(LRect.Width, LRect.Height) - 8.0;

LCenter  := PointF(LRect.Left + LOrbSide * 0.5 + 4.0, LRect.CenterPoint.Y);
LOuterR  := Max(24.0, LOrbSide * 0.5 - 6.0);
LStrokeW := Max(4.5, LOuterR * 0.14);
LMidR    := LOuterR - (LStrokeW + 5.0);
LInnerR  := LMidR   - (LStrokeW + 5.0);

{ 1. Três anéis orbitais concêntricos (Z = azul, Y = verde, X = vermelho) }
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   Var LChamR : Single := LOuterR + LStrokeW * 0.5 + 3.0;
   TNeoNeu.DrawRaisedRect(aCanvas,
      RectF(LCenter.X - LChamR, LCenter.Y - LChamR, LCenter.X + LChamR, LCenter.Y + LChamR),
      LChamR, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsFlat);
   End;
DrawOrbitalRing(LOuterR, FRateZ, $FF3B82F6);
If LMidR > 12.0 Then
   DrawOrbitalRing(LMidR, FRateY, $FF10B981);
If LInnerR > 10.0 Then
   DrawOrbitalRing(LInnerR, FRateX, $FFEF4444);

{ Mostrador central elevado no modo Neumorphism }
If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And (LInnerR - LStrokeW * 0.5 > 8.0) Then
   Begin
   Var LCoreR : Single := LInnerR - LStrokeW * 0.5 - 2.0;
   TNeoNeu.DrawRaisedRect(aCanvas,
      RectF(LCenter.X - LCoreR, LCenter.Y - LCoreR, LCenter.X + LCoreR, LCenter.Y + LCoreR),
      LCoreR, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsConvex);
   End;

{ Velocidade angular total ω no centro }
LTxt := Format('%.1f', [TotalSpeed * LMul]);
FValFont.MeasureText(LTxt, LBounds);
FTextPaint.Color := LTextCol;
aCanvas.DrawSimpleText(LTxt, LCenter.X - LBounds.Width * 0.5, LCenter.Y + LBounds.Height * 0.35, FValFont, FTextPaint);

{ 2. Barras bidirecionais X / Y / Z }
If LRect.Width >= 220 Then
   Begin
   LBarsX := LRect.Left + LOrbSide + 16.0;
   LBarsW := Max(60.0, LRect.Right - LBarsX - 6.0);
   LBarY  := LRect.Top + 8.0;

   DrawAxisBar(aCanvas, TRectF.Create(LBarsX, LBarY, LBarsX + LBarsW, LBarY + 28.0),
      'X (Pitch)', FRateX * LMul, FMaxRate * LMul, LUnitTxt, $FFEF4444, LTrackCol, LTextCol);
   DrawAxisBar(aCanvas, TRectF.Create(LBarsX, LBarY + 34.0, LBarsX + LBarsW, LBarY + 62.0),
      'Y (Roll)', FRateY * LMul, FMaxRate * LMul, LUnitTxt, $FF10B981, LTrackCol, LTextCol);
   DrawAxisBar(aCanvas, TRectF.Create(LBarsX, LBarY + 68.0, LBarsX + LBarsW, LBarY + 96.0),
      'Z (Yaw)', FRateZ * LMul, FMaxRate * LMul, LUnitTxt, $FF3B82F6, LTrackCol, LTextCol);

   LTxt := Format('ω = %.2f %s', [TotalSpeed * LMul, LUnitTxt]);
   FLblFont.MeasureText(LTxt, LBounds);
   FTextPaint.Color := TNeoColors.WithAlpha(LTextCol, 0.78);
   aCanvas.DrawSimpleText(LTxt, LBarsX, LBarY + 116.0, FLblFont, FTextPaint);
   End;
End;

End.
