Unit NeoUI.ActivityBar;

Interface

Uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   System.Skia,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Theme,
   NeoUI.Ani;

Type
   TNeoActivityBar = Class;

   INeoDSLActivityBar = Interface
      ['{C0E10077-5A10-4E21-9B01-000000000077}']
      Function BarColor    (Const aValue   : TAlphaColor) : TNeoActivityBar;
      Function TrackColor  (Const aValue   : TAlphaColor) : TNeoActivityBar;
      Function SegmentRatio(Const aValue   : Single)      : TNeoActivityBar;
      Function Duration    (Const aSeconds : Single)      : TNeoActivityBar;
      Function Active      (Const aValue   : Boolean)     : TNeoActivityBar;
      Function Start                                      : TNeoActivityBar;
      Function Stop                                       : TNeoActivityBar;
      Function ForceStop                                  : TNeoActivityBar;
   End;

   TNeoActivityBar = Class(TNeoWidget, INeoDSLActivityBar)
   Strict Private
      FBarColor     : TAlphaColor;
      FTrackColor   : TAlphaColor;
      FLockBar      : Boolean;
      FLockTrack    : Boolean;
      FSegmentRatio : Single;
      FDuration     : Single;
      FPhase        : Single;
      FOpacity      : Single;
      FActiveCount  : Integer;
      FRunRequested : Boolean;
      FMoveAniID    : Integer;
      FFadeAniID    : Integer;
      FPaint        : ISkPaint;

      Procedure EnsureMoveRunning;
      Procedure CancelMoveAnimation;
      Procedure CancelFadeAnimation;
      Procedure DoMoveAnimation(aIndex : Integer; aValue : Single);
      Procedure DoFadeAnimation(aIndex : Integer; aValue : Single);
      Procedure StartFadeTo(Const aTarget : Single);
   Protected
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
      Procedure ApplyThemeColors; Override;
      Procedure RenderViewChanged(Const aInView : Boolean); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function Role         : TNeoRoleBuilder<TNeoActivityBar>; Overload;
      Function Panel        : TNeoPanelKindBuilder<TNeoActivityBar>;
      Function BarColor    (Const aValue   : TAlphaColor) : TNeoActivityBar;
      Function TrackColor  (Const aValue   : TAlphaColor) : TNeoActivityBar;
      Function SegmentRatio(Const aValue   : Single)      : TNeoActivityBar;
      Function Duration    (Const aSeconds : Single)      : TNeoActivityBar;
      Function Active      (Const aValue   : Boolean)     : TNeoActivityBar;
      Function Start                                      : TNeoActivityBar;
      Function Stop                                       : TNeoActivityBar;
      Function ForceStop                                  : TNeoActivityBar;
   End;

Implementation

Function ScaleAlpha(Const aColor : TAlphaColor; Const aFactor : Single) : TAlphaColor;
Var
   LRec   : TAlphaColorRec;
   LAlpha : Integer;
Begin
LRec   := TAlphaColorRec(aColor);
LAlpha := Round(LRec.A * EnsureRange(aFactor, 0.0, 1.0));
If LAlpha < 0 Then LAlpha := 0;
If LAlpha > 255 Then LAlpha := 255;
LRec.A := Byte(LAlpha);
Result := LRec.Color;
End;

{ TNeoActivityBar }

Constructor TNeoActivityBar.Create;
Begin
Inherited Create;
FMoveAniID    := -1;
FFadeAniID    := -1;
FBarColor     := $FF38BDF8;
FTrackColor   := $1AFFFFFF;
FLockBar      := False;
FLockTrack    := False;
FSegmentRatio := 0.42;
FDuration     := 1.15;
FPhase        := 0.0;
FOpacity      := 0.0;
FActiveCount  := 0;
FRunRequested := False;
PropWidth     := 200;
PropHeight    := 4;
PropHitTest   := False;
Bg(TAlphaColors.Null);
FPaint := TSkPaint.Create;
FPaint.AntiAlias := True;
FPaint.Style     := TSkPaintStyle.Fill;
ApplyThemeColors;
End;

Destructor TNeoActivityBar.Destroy;
Begin
ForceStop;
Inherited Destroy;
End;

Function TNeoActivityBar.Role : TNeoRoleBuilder<TNeoActivityBar>;
Begin
Result := TNeoRoleBuilder<TNeoActivityBar>.Create(Self);
End;

Function TNeoActivityBar.Panel : TNeoPanelKindBuilder<TNeoActivityBar>;
Begin
Result := TNeoPanelKindBuilder<TNeoActivityBar>.Create(Self);
End;

Procedure TNeoActivityBar.ApplyThemeColors;
Var
   LRoleDef : TNeoRoleDefinition;
Begin
Inherited ApplyThemeColors;
LRoleDef := NeoTheme.ActiveRole(FRole);
If Not FLockBar Then
   FBarColor := LRoleDef.Bars.Progress.ActiveTrackColor;
If Not FLockTrack Then
   FTrackColor := ScaleAlpha(LRoleDef.Bars.Progress.TrackColor, 0.25);
InvalidateControl;
End;

Function TNeoActivityBar.BarColor(Const aValue : TAlphaColor) : TNeoActivityBar;
Begin
FBarColor := aValue;
FLockBar  := True;
InvalidateControl;
Result := Self;
End;

Function TNeoActivityBar.TrackColor(Const aValue : TAlphaColor) : TNeoActivityBar;
Begin
FTrackColor := aValue;
FLockTrack  := True;
InvalidateControl;
Result := Self;
End;

Function TNeoActivityBar.SegmentRatio(Const aValue : Single) : TNeoActivityBar;
Begin
FSegmentRatio := EnsureRange(aValue, 0.15, 0.85);
InvalidateControl;
Result := Self;
End;

Function TNeoActivityBar.Duration(Const aSeconds : Single) : TNeoActivityBar;
Begin
FDuration := Max(0.35, aSeconds);
If FMoveAniID <> -1 Then
   Begin
   CancelMoveAnimation;
   EnsureMoveRunning;
   End;
Result := Self;
End;

Function TNeoActivityBar.Active(Const aValue : Boolean) : TNeoActivityBar;
Begin
If aValue Then
   Result := Start
Else
   Result := Stop;
End;

Procedure TNeoActivityBar.CancelMoveAnimation;
Begin
If FMoveAniID <> -1 Then
   Begin
   TNeoAnimator.CancelAnimation(FMoveAniID);
   FMoveAniID := -1;
   End;
End;

Procedure TNeoActivityBar.CancelFadeAnimation;
Begin
If FFadeAniID <> -1 Then
   Begin
   TNeoAnimator.CancelAnimation(FFadeAniID);
   FFadeAniID := -1;
   End;
End;

Procedure TNeoActivityBar.EnsureMoveRunning;
Begin
If Not FRunRequested Then
   Exit;
If Not FInRenderView Then
   Exit;
If FMoveAniID <> -1 Then
   Exit;
FMoveAniID := TNeoAnimator.Setup
   .StartFrom(0.0)
   .FinishAt(1.0)
   .Duration(FDuration)
   .Loop(True)
   .AnimateFloat(DoMoveAnimation)
   .Start;
End;

Procedure TNeoActivityBar.StartFadeTo(Const aTarget : Single);
Begin
CancelFadeAnimation;
If Abs(FOpacity - aTarget) < 0.01 Then
   Begin
   FOpacity := aTarget;
   If (aTarget <= 0.001) And (Not FRunRequested) Then
      CancelMoveAnimation;
   InvalidateControl;
   Exit;
   End;
FFadeAniID := TNeoAnimator.Setup
   .StartFrom(FOpacity)
   .FinishAt(aTarget)
   .Duration(0.22)
   .AnimateFloat(DoFadeAnimation)
   .Start;
End;

Function TNeoActivityBar.Start : TNeoActivityBar;
Begin
Result := Self;
Inc(FActiveCount);
FRunRequested := True;
EnsureMoveRunning;
StartFadeTo(1.0);
End;

Function TNeoActivityBar.Stop : TNeoActivityBar;
Begin
Result := Self;
If FActiveCount > 0 Then
   Dec(FActiveCount);
If FActiveCount <= 0 Then
   Begin
   FActiveCount  := 0;
   FRunRequested := False;
   StartFadeTo(0.0);
   End;
End;

Function TNeoActivityBar.ForceStop : TNeoActivityBar;
Begin
Result := Self;
FActiveCount  := 0;
FRunRequested := False;
CancelFadeAnimation;
CancelMoveAnimation;
FOpacity := 0.0;
InvalidateControl;
End;

Procedure TNeoActivityBar.RenderViewChanged(Const aInView : Boolean);
Begin
Inherited;
If aInView Then
   Begin
   If FRunRequested Then
      Begin
      EnsureMoveRunning;
      FOpacity := 1.0;
      InvalidateControl;
      End;
   End
Else
   Begin
   CancelMoveAnimation;
   CancelFadeAnimation;
   End;
End;

Procedure TNeoActivityBar.DoMoveAnimation(aIndex : Integer; aValue : Single);
Begin
FPhase := aValue;
InvalidateControl;
End;

Procedure TNeoActivityBar.DoFadeAnimation(aIndex : Integer; aValue : Single);
Begin
FOpacity := aValue;
If (FOpacity <= 0.005) And (Not FRunRequested) Then
   Begin
   FOpacity := 0.0;
   CancelMoveAnimation;
   End;
InvalidateControl;
End;

Procedure TNeoActivityBar.PaintMidground(Const aCanvas : ISkCanvas);
Var
   LW, LH    : Single;
   LSegW     : Single;
   LEased    : Single;
   LStartX   : Single;
   LEndX     : Single;
   LR        : Single;
   LTrackCol : TAlphaColor;
   LBarCol   : TAlphaColor;
   LBarZero  : TAlphaColor;
   LShader   : ISkShader;
Begin
Inherited;
If FOpacity <= 0.005 Then
   Exit;
LW := PropWidth;
LH := PropHeight;
If (LW <= 1) Or (LH <= 0.5) Then
   Exit;

LR := LH * 0.5;
aCanvas.Save;
Try
   aCanvas.ClipRect(RectF(0, 0, LW, LH));

   LTrackCol := ScaleAlpha(FTrackColor, FOpacity);
   If TAlphaColorRec(LTrackCol).A > 0 Then
      Begin
      FPaint.Shader := Nil;
      FPaint.Color  := LTrackCol;
      aCanvas.DrawRect(RectF(0, 0, LW, LH), FPaint);
      End;

   LSegW   := Max(36.0, LW * FSegmentRatio);
   LEased  := 0.5 - 0.5 * Cos(FPhase * Pi);
   LStartX := -LSegW + (LW + LSegW) * LEased;
   LEndX   := LStartX + LSegW;

   LBarCol  := ScaleAlpha(FBarColor, FOpacity);
   LBarZero := ScaleAlpha(FBarColor, 0.0);
   LShader  := TSkShader.MakeGradientLinear(
      PointF(LStartX, 0),
      PointF(LEndX, 0),
      [LBarZero, LBarCol, LBarCol, LBarZero],
      [0.0, 0.25, 0.75, 1.0],
      TSkTileMode.Clamp);
   FPaint.Shader := LShader;
   FPaint.Color  := TAlphaColors.White;
   aCanvas.DrawRoundRect(RectF(LStartX, 0, LEndX, LH), LR, LR, FPaint);
   FPaint.Shader := Nil;
Finally
   aCanvas.Restore;
   End;
End;

End.
