Unit NeoUI.FrameTransition;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   FMX.Types,
   NeoUI.Ani,
   NeoUI.Interfaces,
   NeoUI.CoreControl;

Type
   TNeoFrameTransitionKind = (
      None,
      Fade,
      SlideFromLeft,
      SlideFromTop,
      SlideFromRight,
      SlideFromBottom,
      ScaleUp,
      SlideFade
   );

   TNeoFrameCoverBehavior = (
      Stay,
      FollowIncoming
   );

   { Curvas de animacao � independente de NeoUI.Ani no codigo do app }
   TNeoFrameInterpolation = (
      Linear,
      Quadratic,
      Cubic,
      Quartic,
      Quintic,
      Sinusoidal,
      Exponential,
      Circular,
      Elastic,
      Back,
      Bounce
   );

   TNeoFrameTransitionSettings = Record
      Kind          : TNeoFrameTransitionKind;
      Duration      : Single;
      Interpolation : TNeoFrameInterpolation;
      CoverBehavior : TNeoFrameCoverBehavior;
      ReverseOnHide : Boolean;
      Procedure InitDefaults;
   End;

   TNeoFrameTransitionExecutor = Class
   Public
      Class Function  ToAnimatorInterpolation(const aValue : TNeoFrameInterpolation) : TNeoInterpolationType;
      Class Function  DefaultSettings : TNeoFrameTransitionSettings;
      Class Function  ResolveHideKind(const aShow, aHide : TNeoFrameTransitionKind; const aReverseOnHide : Boolean) : TNeoFrameTransitionKind;
      Class Procedure PrepareEnter(aFrame : TNeoCoreControl; const aSettings : TNeoFrameTransitionSettings);
      Class Function  PlayEnter (aFrame : TNeoCoreControl; const aSettings : TNeoFrameTransitionSettings; const aOnFinish : TProc) : Integer;
      Class Function  PlayExit  (aFrame : TNeoCoreControl; const aSettings : TNeoFrameTransitionSettings; const aOnFinish : TProc) : Integer;
      Class Procedure CancelAnimation(const aAnimId : Integer);
      Class Procedure ResetVisualState(aFrame : TNeoCoreControl);
      Class Function  HasAnimation(const aKind : TNeoFrameTransitionKind) : Boolean;
   End;

Implementation


Function SetupWithInterp(Const aInterp : TNeoFrameInterpolation) : TNeoAnimation;
Begin
Result := TNeoAnimator.Setup;
Result.PropInterpolation := TNeoFrameTransitionExecutor.ToAnimatorInterpolation(aInterp);
End;

Function ParallelWithInterp(Const aAnim : TNeoAnimation; Const aInterp : TNeoFrameInterpolation) : TNeoAnimation;
Begin
Result := aAnim.Parallel;
Result.PropInterpolation := TNeoFrameTransitionExecutor.ToAnimatorInterpolation(aInterp);
End;

{ TNeoFrameTransitionSettings }

Procedure TNeoFrameTransitionSettings.InitDefaults;
Begin
Kind          := TNeoFrameTransitionKind.None;
Duration      := 0.3;
Interpolation := TNeoFrameInterpolation.Back;
CoverBehavior := TNeoFrameCoverBehavior.Stay;
ReverseOnHide := True;
End;

{ TNeoFrameTransitionExecutor }

Class Function TNeoFrameTransitionExecutor.ToAnimatorInterpolation(const aValue : TNeoFrameInterpolation) : TNeoInterpolationType;
Begin
Case aValue Of
   TNeoFrameInterpolation.Linear      : Result := TNeoInterpolationType.Linear;
   TNeoFrameInterpolation.Quadratic   : Result := TNeoInterpolationType.Quadratic;
   TNeoFrameInterpolation.Cubic       : Result := TNeoInterpolationType.Cubic;
   TNeoFrameInterpolation.Quartic     : Result := TNeoInterpolationType.Quartic;
   TNeoFrameInterpolation.Quintic     : Result := TNeoInterpolationType.Quintic;
   TNeoFrameInterpolation.Sinusoidal  : Result := TNeoInterpolationType.Sinusoidal;
   TNeoFrameInterpolation.Exponential : Result := TNeoInterpolationType.Exponential;
   TNeoFrameInterpolation.Circular    : Result := TNeoInterpolationType.Circular;
   TNeoFrameInterpolation.Elastic     : Result := TNeoInterpolationType.Elastic;
   TNeoFrameInterpolation.Back        : Result := TNeoInterpolationType.Back;
   TNeoFrameInterpolation.Bounce      : Result := TNeoInterpolationType.Bounce;
Else
   Result := TNeoInterpolationType.Back;
   End;
End;

Class Function TNeoFrameTransitionExecutor.DefaultSettings : TNeoFrameTransitionSettings;
Begin
Result.InitDefaults;
End;

Class Function TNeoFrameTransitionExecutor.HasAnimation(const aKind : TNeoFrameTransitionKind) : Boolean;
Begin
Result := aKind <> TNeoFrameTransitionKind.None;
End;

Class Function TNeoFrameTransitionExecutor.ResolveHideKind(const aShow, aHide : TNeoFrameTransitionKind; const aReverseOnHide : Boolean) : TNeoFrameTransitionKind;
Begin
If aHide <> TNeoFrameTransitionKind.None Then
   Exit(aHide);
If aReverseOnHide And (aShow <> TNeoFrameTransitionKind.None) Then
   Exit(aShow);
Result := TNeoFrameTransitionKind.None;
End;

Class Procedure TNeoFrameTransitionExecutor.ResetVisualState(aFrame : TNeoCoreControl);
Begin
If aFrame = Nil Then Exit;
aFrame
   .X(0)
   .Y(0)
   .Opacity(1)
   .Align.Client;
End;

Class Procedure TNeoFrameTransitionExecutor.PrepareEnter(aFrame : TNeoCoreControl; const aSettings : TNeoFrameTransitionSettings);
Var
   LW, LH : Single;
Begin
If (aFrame = Nil) Or Not HasAnimation(aSettings.Kind) Then Exit;

aFrame.Align.None;
LW := aFrame.PropWidth;
LH := aFrame.PropHeight;
If LW <= 0 Then LW := 1;
If LH <= 0 Then LH := 1;

Case aSettings.Kind Of
   TNeoFrameTransitionKind.Fade,
   TNeoFrameTransitionKind.SlideFade       : aFrame.X(0)  .Y(0)  .Opacity(0);
   TNeoFrameTransitionKind.SlideFromLeft   : aFrame.X(-LW).Y(0)  .Opacity(1);
   TNeoFrameTransitionKind.SlideFromTop    : aFrame.X(0)  .Y(-LH).Opacity(1);
   TNeoFrameTransitionKind.SlideFromRight  : aFrame.X(LW) .Y(0)  .Opacity(1);
   TNeoFrameTransitionKind.SlideFromBottom : aFrame.X(0)  .Y(LH) .Opacity(1);
   TNeoFrameTransitionKind.ScaleUp         :
      aFrame
         .X(LW * 0.04)
         .Y(LH * 0.04)
         .Width(LW * 0.92)
         .Height(LH * 0.92)
         .Opacity(0);
   End;
End;

Class Function TNeoFrameTransitionExecutor.PlayEnter(aFrame : TNeoCoreControl; const aSettings : TNeoFrameTransitionSettings; const aOnFinish : TProc) : Integer;
Var
   LW, LH    : Single;
   LDestRect : TRectF;
   LStartX   : Single;
   LStartY   : Single;
   LAnim     : TNeoAnimation;
Begin
Result := 0;
If aFrame = Nil Then Exit;

If Not HasAnimation(aSettings.Kind) Then
   Begin
   ResetVisualState(aFrame);
   If Assigned(aOnFinish) Then aOnFinish();
   Exit;
   End;

LW := aFrame.PropWidth;
LH := aFrame.PropHeight;
If LW <= 0 Then LW := 1;
If LH <= 0 Then LH := 1;
LDestRect := RectF(0, 0, LW, LH);
LStartX   := aFrame.PropX;
LStartY   := aFrame.PropY;

Case aSettings.Kind Of
   TNeoFrameTransitionKind.Fade:
      Result := TNeoAnimator.Setup
         .StartFrom(0)
         .FinishAt(1)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.Opacity(aVal);
            End)
         .OnFinish(
            Procedure
            Begin
            ResetVisualState(aFrame);
            If Assigned(aOnFinish) Then aOnFinish();
            End)
         .Start;

   TNeoFrameTransitionKind.SlideFromLeft,
   TNeoFrameTransitionKind.SlideFromRight:
      Result := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(LStartX)
         .FinishAt(0)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.X(aVal);
            End)
         .OnFinish(
            Procedure
            Begin
            ResetVisualState(aFrame);
            If Assigned(aOnFinish) Then aOnFinish();
            End)
         .Start;

   TNeoFrameTransitionKind.SlideFromTop,
   TNeoFrameTransitionKind.SlideFromBottom:
      Result := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(LStartY)
         .FinishAt(0)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.Y(aVal);
            End)
         .OnFinish(
            Procedure
            Begin
            ResetVisualState(aFrame);
            If Assigned(aOnFinish) Then aOnFinish();
            End)
         .Start;

   TNeoFrameTransitionKind.ScaleUp:
      Begin
      LAnim := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(RectF(aFrame.PropX, aFrame.PropY, aFrame.PropX + aFrame.PropWidth, aFrame.PropY + aFrame.PropHeight))
         .FinishAt(LDestRect)
         .Duration(aSettings.Duration)
         .AnimateRect(
            Procedure(aID : Integer; aV : TRectF)
            Begin
            aFrame.X(aV.Left).Y(aV.Top).Width(aV.Width).Height(aV.Height);
            End);
      ParallelWithInterp(LAnim, aSettings.Interpolation)
         .StartFrom(0)
         .FinishAt(1)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.Opacity(aVal);
            End);
      Result := LAnim
         .OnFinish(
            Procedure
            Begin
            ResetVisualState(aFrame);
            If Assigned(aOnFinish) Then aOnFinish();
            End)
         .Start;
      End;

   TNeoFrameTransitionKind.SlideFade:
      Begin
      LAnim := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(LStartX)
         .FinishAt(0)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.X(aVal);
            End);
      ParallelWithInterp(LAnim, aSettings.Interpolation)
         .StartFrom(0)
         .FinishAt(1)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.Opacity(aVal);
            End);
      Result := LAnim
         .OnFinish(
            Procedure
            Begin
            ResetVisualState(aFrame);
            If Assigned(aOnFinish) Then aOnFinish();
            End)
         .Start;
      End;
   End;
End;

Class Function TNeoFrameTransitionExecutor.PlayExit(aFrame : TNeoCoreControl; const aSettings : TNeoFrameTransitionSettings; const aOnFinish : TProc) : Integer;
Var
   LW, LH     : Single;
   LStartRect : TRectF;
   LFinishX   : Single;
   LFinishY   : Single;
   LAnim      : TNeoAnimation;
Begin
Result := 0;
If aFrame = Nil Then Exit;

If Not HasAnimation(aSettings.Kind) Then
   Begin
   If Assigned(aOnFinish) Then aOnFinish();
   Exit;
   End;

aFrame.Align.None;
LW := aFrame.PropWidth;
LH := aFrame.PropHeight;
If LW <= 0 Then LW := 1;
If LH <= 0 Then LH := 1;

Case aSettings.Kind Of
   TNeoFrameTransitionKind.Fade:
      Result := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(aFrame.PropOpacity)
         .FinishAt(0)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.Opacity(aVal);
            End)
         .OnFinish(aOnFinish)
         .Start;

   TNeoFrameTransitionKind.SlideFromLeft:
      Begin
      LFinishX := -LW;
      Result := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(aFrame.PropX)
         .FinishAt(LFinishX)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.X(aVal);
            End)
         .OnFinish(aOnFinish)
         .Start;
      End;

   TNeoFrameTransitionKind.SlideFromTop:
      Begin
      LFinishY := -LH;
      Result := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(aFrame.PropY)
         .FinishAt(LFinishY)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.Y(aVal);
            End)
         .OnFinish(aOnFinish)
         .Start;
      End;

   TNeoFrameTransitionKind.SlideFromRight:
      Begin
      LFinishX := LW;
      Result := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(aFrame.PropX)
         .FinishAt(LFinishX)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.X(aVal);
            End)
         .OnFinish(aOnFinish)
         .Start;
      End;

   TNeoFrameTransitionKind.SlideFromBottom:
      Begin
      LFinishY := LH;
      Result := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(aFrame.PropY)
         .FinishAt(LFinishY)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.Y(aVal);
            End)
         .OnFinish(aOnFinish)
         .Start;
      End;

   TNeoFrameTransitionKind.ScaleUp:
      Begin
      LStartRect := RectF(aFrame.PropX, aFrame.PropY, aFrame.PropX + aFrame.PropWidth, aFrame.PropY + aFrame.PropHeight);
      LAnim := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(LStartRect)
         .FinishAt(RectF(LW * 0.04, LH * 0.04, LW * 0.96, LH * 0.96))
         .Duration(aSettings.Duration)
         .AnimateRect(
            Procedure(aID : Integer; aV : TRectF)
            Begin
            aFrame.X(aV.Left).Y(aV.Top).Width(aV.Width).Height(aV.Height);
            End);
      ParallelWithInterp(LAnim, aSettings.Interpolation)
         .StartFrom(aFrame.PropOpacity)
         .FinishAt(0)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.Opacity(aVal);
            End);
      Result := LAnim.OnFinish(aOnFinish).Start;
      End;

   TNeoFrameTransitionKind.SlideFade:
      Begin
      If aFrame.PropX < 0 Then
         LFinishX := -LW
      Else
         LFinishX := LW;
      LAnim := SetupWithInterp(aSettings.Interpolation)
         .StartFrom(aFrame.PropX)
         .FinishAt(LFinishX)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.X(aVal);
            End);
      ParallelWithInterp(LAnim, aSettings.Interpolation)
         .StartFrom(aFrame.PropOpacity)
         .FinishAt(0)
         .Duration(aSettings.Duration)
         .AnimateFloat(
            Procedure(aID : Integer; aVal : Single)
            Begin
            aFrame.Opacity(aVal);
            End);
      Result := LAnim.OnFinish(aOnFinish).Start;
      End;
   End;
End;

Class Procedure TNeoFrameTransitionExecutor.CancelAnimation(const aAnimId : Integer);
Begin
If aAnimId <> 0 Then
   TNeoAnimator.CancelAnimation(aAnimId);
End;

End.
