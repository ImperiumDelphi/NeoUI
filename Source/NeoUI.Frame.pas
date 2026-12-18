Unit NeoUI.Frame;

Interface

Uses
   System.SysUtils,
   System.Classes,
   NeoUI.FrameBase,
   NeoUI.FrameManager,
   NeoUI.FrameTransition,
   NeoUI.TitleBar,
   NeoUI.Interfaces;

Type
   TNeoFrameTransitionPicker<T> = Record
   Private
      FApply : TProc<TNeoFrameTransitionKind>;
      FBack  : T;
      Function Pick(Const aValue : TNeoFrameTransitionKind) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoFrameTransitionKind>; Const aBack : T) : TNeoFrameTransitionPicker<T>; Static;
      Function None            : T;
      Function Fade            : T;
      Function SlideFromLeft   : T;
      Function SlideFromTop    : T;
      Function SlideFromRight  : T;
      Function SlideFromBottom : T;
      Function ScaleUp         : T;
      Function SlideFade       : T;
   End;

   TNeoFrameInterpPicker<T> = Record
   Private
      FApply : TProc<TNeoFrameInterpolation>;
      FBack  : T;
      Function Pick(Const aValue : TNeoFrameInterpolation) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoFrameInterpolation>; Const aBack : T) : TNeoFrameInterpPicker<T>; Static;
      Function Linear      : T;
      Function Quadratic   : T;
      Function Cubic       : T;
      Function Quartic     : T;
      Function Quintic     : T;
      Function Sinusoidal  : T;
      Function Exponential : T;
      Function Circular    : T;
      Function Elastic     : T;
      Function Back        : T;
      Function Bounce      : T;
   End;

   TNeoFrameCoverPicker<T> = Record
   Private
      FApply : TProc<TNeoFrameCoverBehavior>;
      FBack  : T;
      Function Pick(Const aValue : TNeoFrameCoverBehavior) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoFrameCoverBehavior>; Const aBack : T) : TNeoFrameCoverPicker<T>; Static;
      Function Stay           : T;
      Function FollowIncoming : T;
   End;

   TNeoFrameBuilder<T : TNeoFrameBase, constructor> = Class
   Private
      FFrame            : T;
      FName             : String;
      FShowKind         : TNeoFrameTransitionKind;
      FHideKind         : TNeoFrameTransitionKind;
      FDuration         : Single;
      FInterpolation    : TNeoFrameInterpolation;
      FCoverBehavior    : TNeoFrameCoverBehavior;
      FReverseOnHide    : Boolean;
      FHasDuration      : Boolean;
      FHasInterpolation : Boolean;
      FHasCover         : Boolean;
      FHasReverse       : Boolean;
   Public
      Constructor Create; Overload;
      Constructor Create(aFrame : T); Overload;
      Destructor  Destroy; Override;

      Function Name(const aName : String) : TNeoFrameBuilder<T>;
      Function FreeOnHide(const aValue : Boolean = True) : TNeoFrameBuilder<T>;
      Function KeepOnHide : TNeoFrameBuilder<T>;

      Function ShowTransition : TNeoFrameTransitionPicker<TNeoFrameBuilder<T>>;
      Function HideTransition : TNeoFrameTransitionPicker<TNeoFrameBuilder<T>>;
      Function TransitionDuration(const aSeconds : Single) : TNeoFrameBuilder<T>;
      Function TransitionInterpolation : TNeoFrameInterpPicker<TNeoFrameBuilder<T>>;
      Function CoverBehavior : TNeoFrameCoverPicker<TNeoFrameBuilder<T>>;
      Function ReverseOnHide(const aValue : Boolean = True) : TNeoFrameBuilder<T>;

      // Original TitleBar Procedure Method (highly customizable)
      Function TitleBar(const aConfigProc : TProc<TNeoTitleBarBuilder>) : TNeoFrameBuilder<T>;

      // Direct AppBar/TitleBar Shortcut Methods
      Function AppBarTitle(const aTitle : String) : TNeoFrameBuilder<T>;
      Function AppBarVisible(const aVisible : Boolean = True) : TNeoFrameBuilder<T>;
      Function AppBarBackButton(const aVisible : Boolean = True) : TNeoFrameBuilder<T>;
      Function AppBarActionButton(const aVisible : Boolean = True) : TNeoFrameBuilder<T>;
      Function AppBarUserButtons(const aVisible : Boolean = True) : TNeoFrameBuilder<T>;

      Function ClickTitleButton(aEvent : TNeoTitleBarButtonEvent) : TNeoFrameBuilder<T>; Overload;
      Function ClickTitleButton(aProc : TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>) : TNeoFrameBuilder<T>; Overload;
      Function LongClickTitleButton(aEvent : TNeoTitleBarButtonEvent) : TNeoFrameBuilder<T>; Overload;
      Function LongClickTitleButton(aProc : TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>) : TNeoFrameBuilder<T>; Overload;

      Function Register : T; Overload;
      Function Register(const aName : String) : T; Overload;
      Function Build : T;
      Procedure Show;
   End;

Implementation

{ TNeoFrameBuilder<T> }

Constructor TNeoFrameBuilder<T>.Create;
Begin
Inherited Create;
FFrame            := T.Create;
FName             := '';
FShowKind         := TNeoFrameTransitionKind.None;
FHideKind         := TNeoFrameTransitionKind.None;
FDuration         := 0.3;
FInterpolation    := TNeoFrameInterpolation.Back;
FCoverBehavior    := TNeoFrameCoverBehavior.Stay;
FReverseOnHide    := True;
FHasDuration      := False;
FHasInterpolation := False;
FHasCover         := False;
FHasReverse       := False;
End;

Constructor TNeoFrameBuilder<T>.Create(aFrame : T);
Begin
Inherited Create;
FFrame            := aFrame;
FName             := '';
FShowKind         := TNeoFrameTransitionKind.None;
FHideKind         := TNeoFrameTransitionKind.None;
FDuration         := 0.3;
FInterpolation    := TNeoFrameInterpolation.Back;
FCoverBehavior    := TNeoFrameCoverBehavior.Stay;
FReverseOnHide    := True;
FHasDuration      := False;
FHasInterpolation := False;
FHasCover         := False;
FHasReverse       := False;
End;

Destructor TNeoFrameBuilder<T>.Destroy;
Begin
Inherited Destroy;
End;

Function TNeoFrameBuilder<T>.Name(const aName : String) : TNeoFrameBuilder<T>;
Begin
FName := aName;
If FFrame <> Nil Then
   FFrame.PropName := aName;
Result := Self;
End;

Function TNeoFrameBuilder<T>.FreeOnHide(const aValue : Boolean) : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.FreeOnHide(aValue);
Result := Self;
End;

Function TNeoFrameBuilder<T>.KeepOnHide : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.FreeOnHide(False);
Result := Self;
End;

{ TNeoFrameTransitionPicker<T> }

Class Function TNeoFrameTransitionPicker<T>.Create(Const aApply : TProc<TNeoFrameTransitionKind>; Const aBack : T) : TNeoFrameTransitionPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoFrameTransitionPicker<T>.Pick(Const aValue : TNeoFrameTransitionKind) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoFrameTransitionPicker<T>.None            : T; Begin Result := Pick(TNeoFrameTransitionKind.None);            End;
Function TNeoFrameTransitionPicker<T>.Fade            : T; Begin Result := Pick(TNeoFrameTransitionKind.Fade);            End;
Function TNeoFrameTransitionPicker<T>.SlideFromLeft   : T; Begin Result := Pick(TNeoFrameTransitionKind.SlideFromLeft);   End;
Function TNeoFrameTransitionPicker<T>.SlideFromTop    : T; Begin Result := Pick(TNeoFrameTransitionKind.SlideFromTop);    End;
Function TNeoFrameTransitionPicker<T>.SlideFromRight  : T; Begin Result := Pick(TNeoFrameTransitionKind.SlideFromRight);  End;
Function TNeoFrameTransitionPicker<T>.SlideFromBottom : T; Begin Result := Pick(TNeoFrameTransitionKind.SlideFromBottom); End;
Function TNeoFrameTransitionPicker<T>.ScaleUp         : T; Begin Result := Pick(TNeoFrameTransitionKind.ScaleUp);         End;
Function TNeoFrameTransitionPicker<T>.SlideFade       : T; Begin Result := Pick(TNeoFrameTransitionKind.SlideFade);       End;

{ TNeoFrameInterpPicker<T> }

Class Function TNeoFrameInterpPicker<T>.Create(Const aApply : TProc<TNeoFrameInterpolation>; Const aBack : T) : TNeoFrameInterpPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoFrameInterpPicker<T>.Pick(Const aValue : TNeoFrameInterpolation) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoFrameInterpPicker<T>.Linear      : T; Begin Result := Pick(TNeoFrameInterpolation.Linear);      End;
Function TNeoFrameInterpPicker<T>.Quadratic   : T; Begin Result := Pick(TNeoFrameInterpolation.Quadratic);   End;
Function TNeoFrameInterpPicker<T>.Cubic       : T; Begin Result := Pick(TNeoFrameInterpolation.Cubic);       End;
Function TNeoFrameInterpPicker<T>.Quartic     : T; Begin Result := Pick(TNeoFrameInterpolation.Quartic);     End;
Function TNeoFrameInterpPicker<T>.Quintic     : T; Begin Result := Pick(TNeoFrameInterpolation.Quintic);     End;
Function TNeoFrameInterpPicker<T>.Sinusoidal  : T; Begin Result := Pick(TNeoFrameInterpolation.Sinusoidal);  End;
Function TNeoFrameInterpPicker<T>.Exponential : T; Begin Result := Pick(TNeoFrameInterpolation.Exponential); End;
Function TNeoFrameInterpPicker<T>.Circular    : T; Begin Result := Pick(TNeoFrameInterpolation.Circular);    End;
Function TNeoFrameInterpPicker<T>.Elastic     : T; Begin Result := Pick(TNeoFrameInterpolation.Elastic);     End;
Function TNeoFrameInterpPicker<T>.Back        : T; Begin Result := Pick(TNeoFrameInterpolation.Back);        End;
Function TNeoFrameInterpPicker<T>.Bounce      : T; Begin Result := Pick(TNeoFrameInterpolation.Bounce);      End;

{ TNeoFrameCoverPicker<T> }

Class Function TNeoFrameCoverPicker<T>.Create(Const aApply : TProc<TNeoFrameCoverBehavior>; Const aBack : T) : TNeoFrameCoverPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoFrameCoverPicker<T>.Pick(Const aValue : TNeoFrameCoverBehavior) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoFrameCoverPicker<T>.Stay           : T; Begin Result := Pick(TNeoFrameCoverBehavior.Stay);           End;
Function TNeoFrameCoverPicker<T>.FollowIncoming : T; Begin Result := Pick(TNeoFrameCoverBehavior.FollowIncoming); End;

Function TNeoFrameBuilder<T>.ShowTransition : TNeoFrameTransitionPicker<TNeoFrameBuilder<T>>;
Begin
Result := TNeoFrameTransitionPicker<TNeoFrameBuilder<T>>.Create(
   Procedure(aKind : TNeoFrameTransitionKind)
   Begin
   FShowKind := aKind;
   End, Self);
End;

Function TNeoFrameBuilder<T>.HideTransition : TNeoFrameTransitionPicker<TNeoFrameBuilder<T>>;
Begin
Result := TNeoFrameTransitionPicker<TNeoFrameBuilder<T>>.Create(
   Procedure(aKind : TNeoFrameTransitionKind)
   Begin
   FHideKind := aKind;
   End, Self);
End;

Function TNeoFrameBuilder<T>.TransitionDuration(const aSeconds : Single) : TNeoFrameBuilder<T>;
Begin
FDuration    := aSeconds;
FHasDuration := True;
Result       := Self;
End;

Function TNeoFrameBuilder<T>.TransitionInterpolation : TNeoFrameInterpPicker<TNeoFrameBuilder<T>>;
Begin
Result := TNeoFrameInterpPicker<TNeoFrameBuilder<T>>.Create(
   Procedure(aInterpolation : TNeoFrameInterpolation)
   Begin
   FInterpolation    := aInterpolation;
   FHasInterpolation := True;
   End, Self);
End;

Function TNeoFrameBuilder<T>.CoverBehavior : TNeoFrameCoverPicker<TNeoFrameBuilder<T>>;
Begin
Result := TNeoFrameCoverPicker<TNeoFrameBuilder<T>>.Create(
   Procedure(aBehavior : TNeoFrameCoverBehavior)
   Begin
   FCoverBehavior := aBehavior;
   FHasCover      := True;
   End, Self);
End;

Function TNeoFrameBuilder<T>.ReverseOnHide(const aValue : Boolean) : TNeoFrameBuilder<T>;
Begin
FReverseOnHide := aValue;
FHasReverse    := True;
Result         := Self;
End;

Function TNeoFrameBuilder<T>.TitleBar(const aConfigProc : TProc<TNeoTitleBarBuilder>) : TNeoFrameBuilder<T>;
Var
   LBuilder : TNeoTitleBarBuilder;
Begin
If FFrame <> Nil Then
   Begin
   LBuilder := FFrame.TitleBar;
   Try
      aConfigProc(LBuilder);
   Finally
      LBuilder.Free;
      End;
   End;
Result := Self;
End;

Function TNeoFrameBuilder<T>.AppBarTitle(const aTitle : String) : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.TitleBarSettings.TitleDef.Text := aTitle;
Result := Self;
End;

Function TNeoFrameBuilder<T>.AppBarVisible(const aVisible : Boolean) : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.TitleBarSettings.Visible := aVisible;
Result := Self;
End;

Function TNeoFrameBuilder<T>.AppBarBackButton(const aVisible : Boolean) : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.TitleBarSettings.Back.Visible := aVisible;
Result := Self;
End;

Function TNeoFrameBuilder<T>.AppBarActionButton(const aVisible : Boolean) : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.TitleBarSettings.Action.Visible := aVisible;
Result := Self;
End;

Function TNeoFrameBuilder<T>.AppBarUserButtons(const aVisible : Boolean) : TNeoFrameBuilder<T>;
Var
   LI : Integer;
Begin
If (FFrame <> Nil) And (FFrame.TitleBarSettings.ButtonsDef <> Nil) Then
   Begin
   For LI := 0 To FFrame.TitleBarSettings.ButtonsDef.Buttons.Count - 1 Do
      FFrame.TitleBarSettings.ButtonsDef.Buttons.Items[LI].Visible := aVisible;
   End;
Result := Self;
End;

Function TNeoFrameBuilder<T>.ClickTitleButton(aEvent : TNeoTitleBarButtonEvent) : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.ClickTitleButton(aEvent);
Result := Self;
End;

Function TNeoFrameBuilder<T>.ClickTitleButton(aProc : TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>) : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.ClickTitleButton(aProc);
Result := Self;
End;

Function TNeoFrameBuilder<T>.LongClickTitleButton(aEvent : TNeoTitleBarButtonEvent) : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.LongClickTitleButton(aEvent);
Result := Self;
End;

Function TNeoFrameBuilder<T>.LongClickTitleButton(aProc : TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>) : TNeoFrameBuilder<T>;
Begin
If FFrame <> Nil Then
   FFrame.LongClickTitleButton(aProc);
Result := Self;
End;

Function TNeoFrameBuilder<T>.Build : T;
Begin
If FFrame <> Nil Then
   FFrame.ApplyAnimation(
      FShowKind,
      FHideKind,
      FDuration,
      FInterpolation,
      FCoverBehavior,
      FReverseOnHide,
      FHasDuration,
      FHasInterpolation,
      FHasCover,
      FHasReverse);
Result := FFrame;
End;

Function TNeoFrameBuilder<T>.Register(const aName : String) : T;
Begin
Name(aName);
Build;
TNeoFrameManager.RegisterInstance(aName, FFrame);
Result := FFrame;
End;

Function TNeoFrameBuilder<T>.Register : T;
Begin
If FName = '' Then
   FName := FFrame.ClassName;
Result := Register(FName);
End;

Procedure TNeoFrameBuilder<T>.Show;
Begin
Build;
If FFrame <> Nil Then
   FFrame.Show;
End;

End.
