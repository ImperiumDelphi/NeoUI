Unit NeoUI.FrameBase;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Rtti,
   System.Generics.Collections,
   System.Generics.Defaults,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.PubSub,
   NeoUI.TitleBar,
   NeoUI.Objects,
   NeoUI.WidgetBase,
   NeoUI.FrameTransition;

Type
   TNeoFrameBase      = Class;
   TNeoFrameBaseClass = class of TNeoFrameBase;
   TNeoFrameAnimationBuilder = Class;

   TNeoFrameParamKind = (fpEmpty, fpString, fpInteger, fpFloat, fpBoolean, fpDateTime, fpObject);

   TNeoFrameParam = Record
   Private
      FKind      : TNeoFrameParamKind;
      FStrValue  : String;
      FIntValue  : Int64;
      FFltValue  : Double;
      FBoolValue : Boolean;
      FDateValue : TDateTime;
      FObjValue  : TObject;
   Public
      Class Function Empty                                  : TNeoFrameParam; Static;
      Class Function FromString  (Const aValue : String)    : TNeoFrameParam; Static;
      Class Function FromInteger (Const aValue : Integer)   : TNeoFrameParam; Static;
      Class Function FromInt64   (Const aValue : Int64)     : TNeoFrameParam; Static;
      Class Function FromFloat   (Const aValue : Double)    : TNeoFrameParam; Static;
      Class Function FromBoolean (Const aValue : Boolean)   : TNeoFrameParam; Static;
      Class Function FromDateTime(Const aValue : TDateTime) : TNeoFrameParam; Static;
      Class Function FromObject  (Const aValue : TObject)   : TNeoFrameParam; Static;

      Function Exists                                         : Boolean;
      Function Kind                                           : TNeoFrameParamKind;
      Function AsString  (Const aDefault : String    = '')    : String;
      Function AsInteger (Const aDefault : Integer   = 0)     : Integer;
      Function AsInt64   (Const aDefault : Int64     = 0)     : Int64;
      Function AsFloat   (Const aDefault : Double    = 0.0)   : Double;
      Function AsBoolean (Const aDefault : Boolean   = False) : Boolean;
      Function AsDateTime(Const aDefault : TDateTime = 0)     : TDateTime;
      Function AsObject                                       : TObject;
      Function AsObjectOf<T : Class>                          : T;
   End;

   TNeoFrameBase = Class(TNeoClickableWidget, INeoFrame, INeoBackHandler)
   Private
      FTitleBarSettings              : TNeoTitleBarSettings;
      FOnTitleBarButtonClick         : TNeoTitleBarButtonEvent;
      FOnTitleBarButtonLongClick     : TNeoTitleBarButtonEvent;
      FOnTitleBarButtonClickProc     : TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>;
      FOnTitleBarButtonLongClickProc : TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>;
      FOnBack                        : TFunc<Boolean>;
      FFreeOnHide                    : Boolean;
      FShowTransition                : TNeoFrameTransitionKind;
      FHideTransition                : TNeoFrameTransitionKind;
      FCoverBehavior                 : TNeoFrameCoverBehavior;
      FTransitionDuration            : Single;
      FTransitionInterpolation       : TNeoFrameInterpolation;
      FReverseOnHide                 : Boolean;
      FShownInStack                  : Boolean;
      FEnterAnimId                   : Integer;
      FExitAnimId                    : Integer;
      FStatusBarColor                : TAlphaColor;
      FNaviBarColor                  : TAlphaColor;
      FOnShow                        : TNotifyEvent;
      FOnHide                        : TNotifyEvent;
      FOnActivate                    : TNotifyEvent;
      FOnDeactivate                  : TNotifyEvent;
      FParams                        : TDictionary<String, TNeoFrameParam>;
      Function EnsureParams : TDictionary<String, TNeoFrameParam>;
   Protected
      Procedure DoShow;       Virtual;
      Procedure DoHide;       Virtual;
      Procedure DoActivate;   Virtual;
      Procedure DoDeactivate; Virtual;
      Procedure ApplyTheme;   Reintroduce; Virtual;
      { Reaplica StatusBar/NaviBar do frame no Form (Show e Activate). }
      Procedure ApplySystemBarColors; Virtual;
      Procedure SetParent (const aValue : TObject);
      Procedure SetAlign  (const aValue : TNeoAlign);
      Procedure SetVisible(const aValue : Boolean);
      Procedure FreeObject;
      Function  GetName      : String;
      Function  GetClassType : TClass;
      Function  GetParent    : TObject;
      Function  GetAlign     : TNeoAlign;
      Function  GetVisible   : Boolean;
      Function  GetFreeOnHide: Boolean;
      Procedure SetFreeOnHide(const aValue : Boolean);
   Public
      Constructor Create;  Override;
      Destructor  Destroy; Override;
      Procedure   SetBounds(Const aX, aY, aW, aH : Single); Reintroduce;
      Procedure Show;  Virtual;
      Procedure Hide;  Virtual;
      Procedure ShowFrame;
      Procedure HideFrame;
      Procedure ActivateFrame;
      Procedure DeactivateFrame;

      { Builders Reintroduzidos com tipo genérico TNeoFrameBase }
      Function Background : TNeoBackgroundBuilder<TNeoFrameBase>;
      Function Shadow     : TNeoShadowBuilder    <TNeoFrameBase>;
      Function Radius (Const aV : Single)                       : TNeoFrameBase; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL: Single)               : TNeoFrameBase; Overload;

      Function  GetShowTransitionSettings : TNeoFrameTransitionSettings;
      Function  GetHideTransitionSettings : TNeoFrameTransitionSettings;
      Function  ShownInStack              : Boolean;
      Procedure MarkShownInStack;
      Procedure ClearShownInStack;
      Procedure CancelTransitionAnimations;
      Procedure SetEnterAnimationId(const aValue : Integer);
      Procedure SetExitAnimationId (const aValue : Integer);

      Function FreeOnHide(const aValue : Boolean = True) : TNeoFrameBase;
      Function StatusBarColor(const aValue : TAlphaColor) : TNeoFrameBase;
      Function NaviBarColor(const aValue : TAlphaColor) : TNeoFrameBase;
      Function Animation : TNeoFrameAnimationBuilder;
      Procedure ApplyAnimation(
         const aShowKind, aHideKind     : TNeoFrameTransitionKind;
         const aDuration                : Single;
         const aInterpolation           : TNeoFrameInterpolation;
         const aCoverBehavior           : TNeoFrameCoverBehavior;
         const aReverseOnHide           : Boolean;
         const aHasDuration, aHasInterpolation, aHasCover, aHasReverse : Boolean);

      Function TitleBar : TNeoTitleBarBuilder;
      Function ClearParams                                                       : TNeoFrameBase;
      Function AddParam(Const aName : String; Const aValue : String)             : TNeoFrameBase; Overload;
      Function AddParam(Const aName : String; Const aValue : Integer)            : TNeoFrameBase; Overload;
      Function AddParam(Const aName : String; Const aValue : Int64)              : TNeoFrameBase; Overload;
      Function AddParam(Const aName : String; Const aValue : Double)             : TNeoFrameBase; Overload;
      Function AddParam(Const aName : String; Const aValue : Boolean)            : TNeoFrameBase; Overload;
      Function AddParam(Const aName : String; Const aValue : TDateTime)          : TNeoFrameBase; Overload;
      Function AddParam(Const aName : String; Const aValue : TObject)            : TNeoFrameBase; Overload;
      Function HasParam  (Const aName : String)                                  : Boolean;
      Function FrameParam(Const aName : String)                                  : TNeoFrameParam;
      Function ClickTitleButton              (aEvent            : TNeoTitleBarButtonEvent)                                 : TNeoFrameBase; Overload;
      Function ClickTitleButton              (aProc             : TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>) : TNeoFrameBase; Overload;
      Function LongClickTitleButton          (aEvent            : TNeoTitleBarButtonEvent)                                 : TNeoFrameBase; Overload;
      Function LongClickTitleButton          (aProc             : TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>) : TNeoFrameBase; Overload;
      Procedure NotifyTitleBarButtonClick    (const aButtonType : TNeoTitleBarButtonType; const aIndex : Integer; const aItem : TNeoTitleBarItem); Virtual;
      Procedure NotifyTitleBarButtonLongClick(const aButtonType : TNeoTitleBarButtonType; const aIndex : Integer; const aItem : TNeoTitleBarItem); Virtual;
      Function  OnBack(Const aHandler : TFunc<Boolean>) : TNeoFrameBase;
      Function  HandleBack : Boolean; Virtual;
      Function  CanGoBack  : Boolean; Virtual;
      Property TitleBarSettings          : TNeoTitleBarSettings    read FTitleBarSettings;
      Property OnTitleBarButtonClick     : TNeoTitleBarButtonEvent Read FOnTitleBarButtonClick     Write FOnTitleBarButtonClick;
      Property OnTitleBarButtonLongClick : TNeoTitleBarButtonEvent Read FOnTitleBarButtonLongClick Write FOnTitleBarButtonLongClick;
      Property OnShow                    : TNotifyEvent           Read FOnShow                    Write FOnShow;
      Property OnHide                    : TNotifyEvent           Read FOnHide                    Write FOnHide;
      Property OnActivate                : TNotifyEvent           Read FOnActivate                Write FOnActivate;
      Property OnDeactivate              : TNotifyEvent           Read FOnDeactivate              Write FOnDeactivate;
   End;

   { DSL: Frame.Animation.EnterSlideFromRight.InterpolationBack.OnCoverStay.Duration(0.3).Done }
   TNeoFrameAnimationBuilder = Class
   Private
      FFrame              : TNeoFrameBase;
      FShowKind           : TNeoFrameTransitionKind;
      FHideKind           : TNeoFrameTransitionKind;
      FDuration           : Single;
      FInterpolation      : TNeoFrameInterpolation;
      FCoverBehavior      : TNeoFrameCoverBehavior;
      FReverseOnHide      : Boolean;
      FHasDuration        : Boolean;
      FHasInterpolation   : Boolean;
      FHasCover           : Boolean;
      FHasReverse         : Boolean;
   Public
      Constructor Create(aFrame : TNeoFrameBase);
      Function InterpolationLinear      : TNeoFrameAnimationBuilder;
      Function InterpolationQuadratic   : TNeoFrameAnimationBuilder;
      Function InterpolationCubic       : TNeoFrameAnimationBuilder;
      Function InterpolationQuartic     : TNeoFrameAnimationBuilder;
      Function InterpolationQuintic     : TNeoFrameAnimationBuilder;
      Function InterpolationSinusoidal  : TNeoFrameAnimationBuilder;
      Function InterpolationExponential : TNeoFrameAnimationBuilder;
      Function InterpolationCircular    : TNeoFrameAnimationBuilder;
      Function InterpolationElastic     : TNeoFrameAnimationBuilder;
      Function InterpolationBack        : TNeoFrameAnimationBuilder;
      Function InterpolationBounce      : TNeoFrameAnimationBuilder;
      Function EnterNone                : TNeoFrameAnimationBuilder;
      Function EnterFade                : TNeoFrameAnimationBuilder;
      Function EnterSlideFromLeft       : TNeoFrameAnimationBuilder;
      Function EnterSlideFromTop        : TNeoFrameAnimationBuilder;
      Function EnterSlideFromRight      : TNeoFrameAnimationBuilder;
      Function EnterSlideFromBottom     : TNeoFrameAnimationBuilder;
      Function EnterScaleUp             : TNeoFrameAnimationBuilder;
      Function EnterSlideFade           : TNeoFrameAnimationBuilder;
      Function ExitNone                 : TNeoFrameAnimationBuilder;
      Function ExitFade                 : TNeoFrameAnimationBuilder;
      Function ExitSlideFromLeft        : TNeoFrameAnimationBuilder;
      Function ExitSlideFromTop         : TNeoFrameAnimationBuilder;
      Function ExitSlideFromRight       : TNeoFrameAnimationBuilder;
      Function ExitSlideFromBottom      : TNeoFrameAnimationBuilder;
      Function ExitScaleUp              : TNeoFrameAnimationBuilder;
      Function ExitSlideFade            : TNeoFrameAnimationBuilder;
      Function OnCoverStay              : TNeoFrameAnimationBuilder;
      Function OnCoverFollowIncoming    : TNeoFrameAnimationBuilder;
      Function Duration(const aSeconds : Single) : TNeoFrameAnimationBuilder;
      Function ReverseOnHide            : TNeoFrameAnimationBuilder;
      Function NoReverseOnHide          : TNeoFrameAnimationBuilder;
      Function Done                     : TNeoFrameBase;
   End;

Function Frame(Const aName : String) : TNeoFrameBase;

Implementation

Uses
   NeoUI.FrameManager, 
   NeoUI.Form;

Function Frame(Const aName : String) : TNeoFrameBase;
Var
   LFrame : INeoFrame;
Begin
LFrame := TNeoFrameManager.Current.Frame(aName);
If (LFrame <> Nil) And (LFrame Is TNeoFrameBase) Then
   Result := TNeoFrameBase(LFrame)
Else
   Raise Exception.CreateFmt('Frame "%s" not registered in TNeoFrameManager.', [aName]);
End;

{ TNeoFrameParam }

Class Function TNeoFrameParam.Empty : TNeoFrameParam;
Begin
Result            := Default(TNeoFrameParam);
Result.FKind      := TNeoFrameParamKind.fpEmpty;
End;

Class Function TNeoFrameParam.FromString(Const aValue : String) : TNeoFrameParam;
Begin
Result           := Empty;
Result.FKind     := TNeoFrameParamKind.fpString;
Result.FStrValue := aValue;
End;

Class Function TNeoFrameParam.FromInteger(Const aValue : Integer) : TNeoFrameParam;
Begin
Result           := Empty;
Result.FKind     := TNeoFrameParamKind.fpInteger;
Result.FIntValue := aValue;
End;

Class Function TNeoFrameParam.FromInt64(Const aValue : Int64) : TNeoFrameParam;
Begin
Result           := Empty;
Result.FKind     := TNeoFrameParamKind.fpInteger;
Result.FIntValue := aValue;
End;

Class Function TNeoFrameParam.FromFloat(Const aValue : Double) : TNeoFrameParam;
Begin
Result           := Empty;
Result.FKind     := TNeoFrameParamKind.fpFloat;
Result.FFltValue := aValue;
End;

Class Function TNeoFrameParam.FromBoolean(Const aValue : Boolean) : TNeoFrameParam;
Begin
Result            := Empty;
Result.FKind      := TNeoFrameParamKind.fpBoolean;
Result.FBoolValue := aValue;
End;

Class Function TNeoFrameParam.FromDateTime(Const aValue : TDateTime) : TNeoFrameParam;
Begin
Result            := Empty;
Result.FKind      := TNeoFrameParamKind.fpDateTime;
Result.FDateValue := aValue;
End;

Class Function TNeoFrameParam.FromObject(Const aValue : TObject) : TNeoFrameParam;
Begin
Result           := Empty;
Result.FKind     := TNeoFrameParamKind.fpObject;
Result.FObjValue := aValue;
End;

Function TNeoFrameParam.Exists : Boolean;
Begin
Result := FKind <> TNeoFrameParamKind.fpEmpty;
End;

Function TNeoFrameParam.Kind : TNeoFrameParamKind;
Begin
Result := FKind;
End;

Function TNeoFrameParam.AsString(Const aDefault : String) : String;
Begin
Case FKind Of
   TNeoFrameParamKind.fpString:   Result := FStrValue;
   TNeoFrameParamKind.fpInteger:  Result := IntToStr(FIntValue);
   TNeoFrameParamKind.fpFloat:    Result := FloatToStr(FFltValue);
   TNeoFrameParamKind.fpBoolean:  Result := BoolToStr(FBoolValue, True);
   TNeoFrameParamKind.fpDateTime: Result := DateTimeToStr(FDateValue);
Else
   Result := aDefault;
   End;
End;

Function TNeoFrameParam.AsInteger(Const aDefault : Integer) : Integer;
Begin
Case FKind Of
   TNeoFrameParamKind.fpInteger: Result := Integer(FIntValue);
   TNeoFrameParamKind.fpFloat:   Result := Trunc(FFltValue);
   TNeoFrameParamKind.fpBoolean: Result := Ord(FBoolValue);
   TNeoFrameParamKind.fpString:  Result := StrToIntDef(Trim(FStrValue), aDefault);
Else
   Result := aDefault;
   End;
End;

Function TNeoFrameParam.AsInt64(Const aDefault : Int64) : Int64;
Begin
Case FKind Of
   TNeoFrameParamKind.fpInteger: Result := FIntValue;
   TNeoFrameParamKind.fpFloat:   Result := Trunc(FFltValue);
   TNeoFrameParamKind.fpBoolean: Result := Ord(FBoolValue);
   TNeoFrameParamKind.fpString:  Result := StrToInt64Def(Trim(FStrValue), aDefault);
Else
   Result := aDefault;
   End;
End;

Function TNeoFrameParam.AsFloat(Const aDefault : Double) : Double;
Begin
Case FKind Of
   TNeoFrameParamKind.fpFloat:    Result := FFltValue;
   TNeoFrameParamKind.fpInteger:  Result := FIntValue;
   TNeoFrameParamKind.fpDateTime: Result := Double(FDateValue);
   TNeoFrameParamKind.fpString:   Result := StrToFloatDef(Trim(FStrValue), aDefault);
Else
   Result := aDefault;
   End;
End;

Function TNeoFrameParam.AsBoolean(Const aDefault : Boolean) : Boolean;
Var
   LTrim : String;
Begin
Case FKind Of
   TNeoFrameParamKind.fpBoolean: Result := FBoolValue;
   TNeoFrameParamKind.fpInteger: Result := FIntValue <> 0;
   TNeoFrameParamKind.fpFloat:   Result := FFltValue <> 0;
   TNeoFrameParamKind.fpString:
      Begin
      LTrim := Trim(FStrValue);
      If SameText(LTrim, 'true') Or (LTrim = '1') Or SameText(LTrim, 'yes') Or SameText(LTrim, 'sim') Then
         Result := True
      Else If SameText(LTrim, 'false') Or (LTrim = '0') Or SameText(LTrim, 'no') Or SameText(LTrim, 'nao') Or SameText(LTrim, 'não') Then
         Result := False
      Else
         Result := aDefault;
      End;
Else
   Result := aDefault;
   End;
End;

Function TNeoFrameParam.AsDateTime(Const aDefault : TDateTime) : TDateTime;
Begin
Case FKind Of
   TNeoFrameParamKind.fpDateTime: Result := FDateValue;
   TNeoFrameParamKind.fpFloat:    Result := TDateTime(FFltValue);
   TNeoFrameParamKind.fpString:   Result := StrToDateTimeDef(Trim(FStrValue), aDefault);
Else
   Result := aDefault;
   End;
End;

Function TNeoFrameParam.AsObject : TObject;
Begin
If FKind = TNeoFrameParamKind.fpObject Then
   Result := FObjValue
Else
   Result := Nil;
End;

Function TNeoFrameParam.AsObjectOf<T> : T;
Begin
If (FKind = TNeoFrameParamKind.fpObject) And (FObjValue Is T) Then
   Result := T(FObjValue)
Else
   Result := Nil;
End;

{ TNeoFrameBase }

Constructor TNeoFrameBase.Create;
Begin
Inherited Create;
UseTheme(False);

FStatusBarColor := TAlphaColors.Null;
FNaviBarColor   := TAlphaColors.Null;

PropClipChildren := True;
FTitleBarSettings := TNeoTitleBarSettings.Create(Nil);
FFreeOnHide       := False;
FShowTransition   := TNeoFrameTransitionKind.None;
FHideTransition   := TNeoFrameTransitionKind.None;
FCoverBehavior    := TNeoFrameCoverBehavior.Stay;
FTransitionDuration      := 0.3;
FTransitionInterpolation := TNeoFrameInterpolation.Back;
FReverseOnHide    := True;
FShownInStack     := False;
FEnterAnimId      := 0;
FExitAnimId       := 0;
End;

Destructor TNeoFrameBase.Destroy;
Begin
CancelTransitionAnimations;
FreeAndNil(FParams);
FreeAndNil(FTitleBarSettings);
Inherited Destroy;
End;

Function TNeoFrameBase.GetShowTransitionSettings : TNeoFrameTransitionSettings;
Begin
Result.InitDefaults;
Result.Kind          := FShowTransition;
Result.Duration      := FTransitionDuration;
Result.Interpolation := FTransitionInterpolation;
Result.CoverBehavior := FCoverBehavior;
Result.ReverseOnHide := FReverseOnHide;
End;

Function TNeoFrameBase.GetHideTransitionSettings : TNeoFrameTransitionSettings;
Var
   LHideKind : TNeoFrameTransitionKind;
Begin
Result := GetShowTransitionSettings;
LHideKind := TNeoFrameTransitionExecutor.ResolveHideKind(FShowTransition, FHideTransition, FReverseOnHide);
Result.Kind := LHideKind;
End;

Function TNeoFrameBase.ShownInStack : Boolean;
Begin
Result := FShownInStack;
End;

Procedure TNeoFrameBase.MarkShownInStack;
Begin
FShownInStack := True;
End;

Procedure TNeoFrameBase.ClearShownInStack;
Begin
FShownInStack := False;
End;

Procedure TNeoFrameBase.CancelTransitionAnimations;
Begin
TNeoFrameTransitionExecutor.CancelAnimation(FEnterAnimId);
TNeoFrameTransitionExecutor.CancelAnimation(FExitAnimId);
FEnterAnimId := 0;
FExitAnimId  := 0;
End;

Procedure TNeoFrameBase.SetEnterAnimationId(const aValue : Integer);
Begin
FEnterAnimId := aValue;
End;

Procedure TNeoFrameBase.SetExitAnimationId(const aValue : Integer);
Begin
FExitAnimId := aValue;
End;

Function TNeoFrameBase.Animation : TNeoFrameAnimationBuilder;
Begin
Result := TNeoFrameAnimationBuilder.Create(Self);
End;

Procedure TNeoFrameBase.ApplyAnimation(
   const aShowKind, aHideKind       : TNeoFrameTransitionKind;
   const aDuration                  : Single;
   const aInterpolation           : TNeoFrameInterpolation;
   const aCoverBehavior           : TNeoFrameCoverBehavior;
   const aReverseOnHide           : Boolean;
   const aHasDuration, aHasInterpolation, aHasCover, aHasReverse : Boolean);
Begin
FShowTransition := aShowKind;
FHideTransition := aHideKind;
If aHasDuration Then
   FTransitionDuration := aDuration;
If aHasInterpolation Then
   FTransitionInterpolation := aInterpolation;
If aHasCover Then
   FCoverBehavior := aCoverBehavior;
If aHasReverse Then
   FReverseOnHide := aReverseOnHide;
End;

Function TNeoFrameBase.TitleBar: TNeoTitleBarBuilder;
Begin
Result := TNeoTitleBarBuilder.Create(FTitleBarSettings);
End;

Function TNeoFrameBase.EnsureParams : TDictionary<String, TNeoFrameParam>;
Begin
If FParams = Nil Then
   FParams := TDictionary<String, TNeoFrameParam>.Create(TIStringComparer.Ordinal);
Result := FParams;
End;

Function TNeoFrameBase.ClearParams : TNeoFrameBase;
Begin
If FParams <> Nil Then
   FParams.Clear;
Result := Self;
End;

Function TNeoFrameBase.AddParam(Const aName : String; Const aValue : String) : TNeoFrameBase;
Begin
EnsureParams.AddOrSetValue(aName, TNeoFrameParam.FromString(aValue));
Result := Self;
End;

Function TNeoFrameBase.AddParam(Const aName : String; Const aValue : Integer) : TNeoFrameBase;
Begin
EnsureParams.AddOrSetValue(aName, TNeoFrameParam.FromInteger(aValue));
Result := Self;
End;

Function TNeoFrameBase.AddParam(Const aName : String; Const aValue : Int64) : TNeoFrameBase;
Begin
EnsureParams.AddOrSetValue(aName, TNeoFrameParam.FromInt64(aValue));
Result := Self;
End;

Function TNeoFrameBase.AddParam(Const aName : String; Const aValue : Double) : TNeoFrameBase;
Begin
EnsureParams.AddOrSetValue(aName, TNeoFrameParam.FromFloat(aValue));
Result := Self;
End;

Function TNeoFrameBase.AddParam(Const aName : String; Const aValue : Boolean) : TNeoFrameBase;
Begin
EnsureParams.AddOrSetValue(aName, TNeoFrameParam.FromBoolean(aValue));
Result := Self;
End;

Function TNeoFrameBase.AddParam(Const aName : String; Const aValue : TDateTime) : TNeoFrameBase;
Begin
EnsureParams.AddOrSetValue(aName, TNeoFrameParam.FromDateTime(aValue));
Result := Self;
End;

Function TNeoFrameBase.AddParam(Const aName : String; Const aValue : TObject) : TNeoFrameBase;
Begin
EnsureParams.AddOrSetValue(aName, TNeoFrameParam.FromObject(aValue));
Result := Self;
End;

Function TNeoFrameBase.HasParam(Const aName : String) : Boolean;
Begin
Result := (FParams <> Nil) And FParams.ContainsKey(aName);
End;

Function TNeoFrameBase.FrameParam(Const aName : String) : TNeoFrameParam;
Begin
If (FParams = Nil) Or Not FParams.TryGetValue(aName, Result) Then
   Result := TNeoFrameParam.Empty;
End;

Function TNeoFrameBase.FreeOnHide(const aValue: Boolean): TNeoFrameBase;
Begin
FFreeOnHide := aValue;
Result      := Self;
End;

Function TNeoFrameBase.StatusBarColor(const aValue: TAlphaColor): TNeoFrameBase;
Begin
FStatusBarColor := aValue;
Result := Self;
If PropVisible Then
   ApplySystemBarColors;
End;

Function TNeoFrameBase.NaviBarColor(const aValue: TAlphaColor): TNeoFrameBase;
Begin
FNaviBarColor := aValue;
Result := Self;
If PropVisible Then
   ApplySystemBarColors;
End;

Function TNeoFrameBase.ClickTitleButton(aEvent: TNeoTitleBarButtonEvent): TNeoFrameBase;
Begin
FOnTitleBarButtonClick := aEvent;
Result := Self;
End;

Function TNeoFrameBase.ClickTitleButton(aProc: TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>): TNeoFrameBase;
Begin
FOnTitleBarButtonClickProc := aProc;
Result := Self;
End;

Function TNeoFrameBase.LongClickTitleButton(aEvent: TNeoTitleBarButtonEvent): TNeoFrameBase;
Begin
FOnTitleBarButtonLongClick := aEvent;
Result := Self;
End;

Function TNeoFrameBase.LongClickTitleButton(aProc: TProc<TNeoTitleBarButtonType, Integer, TNeoTitleBarItem>): TNeoFrameBase;
Begin
FOnTitleBarButtonLongClickProc := aProc;
Result := Self;
End;

Procedure TNeoFrameBase.NotifyTitleBarButtonClick(const aButtonType: TNeoTitleBarButtonType; const aIndex: Integer; const aItem: TNeoTitleBarItem);
Begin
If Assigned(FOnTitleBarButtonClick) Then
   FOnTitleBarButtonClick(aButtonType, aIndex, aItem);
If Assigned(FOnTitleBarButtonClickProc) Then
   FOnTitleBarButtonClickProc(aButtonType, aIndex, aItem);
End;

Procedure TNeoFrameBase.NotifyTitleBarButtonLongClick(const aButtonType: TNeoTitleBarButtonType; const aIndex: Integer; const aItem: TNeoTitleBarItem);
Begin
If Assigned(FOnTitleBarButtonLongClick) Then
   FOnTitleBarButtonLongClick(aButtonType, aIndex, aItem);
If Assigned(FOnTitleBarButtonLongClickProc) Then
   FOnTitleBarButtonLongClickProc(aButtonType, aIndex, aItem);
End;

Procedure TNeoFrameBase.DoShow;
Begin
If Assigned(FOnShow) Then FOnShow(Self);
End;

Procedure TNeoFrameBase.DoHide;
Begin
If Assigned(FOnHide) Then FOnHide(Self);
End;

Procedure TNeoFrameBase.ApplySystemBarColors;
Var
   LForm : TNeoCustomForm;
Begin
If (AppScene = Nil) Or Not (AppScene.GetObject Is TNeoCustomForm) Then
   Exit;
LForm := TNeoCustomForm(AppScene.GetObject);
If FStatusBarColor <> TAlphaColors.Null Then
   LForm.StatusBarColor := FStatusBarColor;
If FNaviBarColor <> TAlphaColors.Null Then
   LForm.NaviBarColor := FNaviBarColor;
End;

Procedure TNeoFrameBase.DoActivate;
Begin
If Assigned(FOnActivate) Then FOnActivate(Self);
{ Depois do OnActivate: o handler pode ter ajustado as cores do frame. }
ApplySystemBarColors;
End;

Procedure TNeoFrameBase.DoDeactivate;
Begin
If Assigned(FOnDeactivate) Then FOnDeactivate(Self);
End;

Procedure TNeoFrameBase.ApplyTheme;
Begin
Inherited ApplyTheme;
End;

Procedure TNeoFrameBase.Show;
Begin
TNeoFrameManager.Current.Show(Self);
End;

Procedure TNeoFrameBase.Hide;
Begin
TNeoFrameManager.Current.Hide(Self);
End;

Procedure TNeoFrameBase.HideFrame;
Begin
PropVisible := False;
ClearShownInStack;
DoHide;
ClearParams;
End;

Procedure TNeoFrameBase.ActivateFrame;
Begin
DoActivate;
End;

Procedure TNeoFrameBase.DeactivateFrame;
Begin
DoDeactivate;
End;

Procedure TNeoFrameBase.ShowFrame;
Begin
DoShow;
PropVisible := True;
{ Depois do OnShow/DoShow: overrides (ex. MainFrame) e OnShow podem
  ter definido StatusBarColor/NaviBarColor durante o show. }
ApplySystemBarColors;
End;

Function TNeoFrameBase.GetParent : TObject;
Begin
Result := PropParent;
End;

Procedure TNeoFrameBase.SetParent(const aValue : TObject);
Begin
PropParent := aValue;
End;

Function TNeoFrameBase.GetAlign : TNeoAlign;
Begin
Result := PropAlign;
End;

Procedure TNeoFrameBase.SetAlign(const aValue : TNeoAlign);
Begin
PropAlign := aValue;
End;

Procedure TNeoFrameBase.SetBounds(const aX, aY, aW, aH : Single);
Begin
Inherited SetBounds(RectF(aX, aY, aX + aW, aY + aH));
End;

Function TNeoFrameBase.GetVisible : Boolean;
Begin
Result := PropVisible;
End;

Procedure TNeoFrameBase.SetVisible(const aValue : Boolean);
Begin
PropVisible := aValue;
End;

Function TNeoFrameBase.GetName : String;
Begin
Result := PropName;
End;

Function TNeoFrameBase.GetClassType : TClass;
Begin
Result := ClassType;
End;

Function TNeoFrameBase.GetFreeOnHide: Boolean;
Begin
Result := FFreeOnHide;
End;

Procedure TNeoFrameBase.SetFreeOnHide(const aValue: Boolean);
Begin
FFreeOnHide := aValue;
End;

Procedure TNeoFrameBase.FreeObject;
Begin
Free;
End;

Function TNeoFrameBase.Background : TNeoBackgroundBuilder<TNeoFrameBase>;
Begin
Result := TNeoBackgroundBuilder<TNeoFrameBase>.Create(Self);
End;

Function TNeoFrameBase.Shadow : TNeoShadowBuilder<TNeoFrameBase>;
Begin
Result := TNeoShadowBuilder<TNeoFrameBase>.Create(Self);
End;

Function TNeoFrameBase.Radius(Const aV : Single) : TNeoFrameBase;
Begin
Background.Radius(aV).Done;
Result := Self;
End;

Function TNeoFrameBase.Radius(Const aTL, aTR, aBR, aBL: Single) : TNeoFrameBase;
Begin
Background.Radius(aTL, aTR, aBR, aBL).Done;
Result := Self;
End;

{ TNeoFrameAnimationBuilder }

Constructor TNeoFrameAnimationBuilder.Create(aFrame : TNeoFrameBase);
Begin
Inherited Create;
FFrame              := aFrame;
FShowKind           := TNeoFrameTransitionKind.None;
FHideKind           := TNeoFrameTransitionKind.None;
FDuration           := 0.3;
FInterpolation      := TNeoFrameInterpolation.Back;
FCoverBehavior      := TNeoFrameCoverBehavior.Stay;
FReverseOnHide      := True;
FHasDuration        := False;
FHasInterpolation   := False;
FHasCover           := False;
FHasReverse         := False;
End;

Function TNeoFrameAnimationBuilder.InterpolationLinear : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Linear;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationQuadratic : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Quadratic;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationCubic : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Cubic;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationQuartic : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Quartic;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationQuintic : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Quintic;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationSinusoidal : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Sinusoidal;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationExponential : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Exponential;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationCircular : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Circular;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationElastic : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Elastic;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationBack : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Back;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.InterpolationBounce : TNeoFrameAnimationBuilder;
Begin
FInterpolation    := TNeoFrameInterpolation.Bounce;
FHasInterpolation := True;
Result            := Self;
End;

Function TNeoFrameAnimationBuilder.EnterNone : TNeoFrameAnimationBuilder;
Begin
FShowKind := TNeoFrameTransitionKind.None;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.EnterFade : TNeoFrameAnimationBuilder;
Begin
FShowKind := TNeoFrameTransitionKind.Fade;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.EnterSlideFromLeft : TNeoFrameAnimationBuilder;
Begin
FShowKind := TNeoFrameTransitionKind.SlideFromLeft;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.EnterSlideFromTop : TNeoFrameAnimationBuilder;
Begin
FShowKind := TNeoFrameTransitionKind.SlideFromTop;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.EnterSlideFromRight : TNeoFrameAnimationBuilder;
Begin
FShowKind := TNeoFrameTransitionKind.SlideFromRight;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.EnterSlideFromBottom : TNeoFrameAnimationBuilder;
Begin
FShowKind := TNeoFrameTransitionKind.SlideFromBottom;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.EnterScaleUp : TNeoFrameAnimationBuilder;
Begin
FShowKind := TNeoFrameTransitionKind.ScaleUp;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.EnterSlideFade : TNeoFrameAnimationBuilder;
Begin
FShowKind := TNeoFrameTransitionKind.SlideFade;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.ExitNone : TNeoFrameAnimationBuilder;
Begin
FHideKind := TNeoFrameTransitionKind.None;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.ExitFade : TNeoFrameAnimationBuilder;
Begin
FHideKind := TNeoFrameTransitionKind.Fade;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.ExitSlideFromLeft : TNeoFrameAnimationBuilder;
Begin
FHideKind := TNeoFrameTransitionKind.SlideFromLeft;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.ExitSlideFromTop : TNeoFrameAnimationBuilder;
Begin
FHideKind := TNeoFrameTransitionKind.SlideFromTop;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.ExitSlideFromRight : TNeoFrameAnimationBuilder;
Begin
FHideKind := TNeoFrameTransitionKind.SlideFromRight;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.ExitSlideFromBottom : TNeoFrameAnimationBuilder;
Begin
FHideKind := TNeoFrameTransitionKind.SlideFromBottom;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.ExitScaleUp : TNeoFrameAnimationBuilder;
Begin
FHideKind := TNeoFrameTransitionKind.ScaleUp;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.ExitSlideFade : TNeoFrameAnimationBuilder;
Begin
FHideKind := TNeoFrameTransitionKind.SlideFade;
Result    := Self;
End;

Function TNeoFrameAnimationBuilder.OnCoverStay : TNeoFrameAnimationBuilder;
Begin
FCoverBehavior := TNeoFrameCoverBehavior.Stay;
FHasCover      := True;
Result         := Self;
End;

Function TNeoFrameAnimationBuilder.OnCoverFollowIncoming : TNeoFrameAnimationBuilder;
Begin
FCoverBehavior := TNeoFrameCoverBehavior.FollowIncoming;
FHasCover      := True;
Result         := Self;
End;

Function TNeoFrameAnimationBuilder.Duration(const aSeconds : Single) : TNeoFrameAnimationBuilder;
Begin
FDuration    := aSeconds;
FHasDuration := True;
Result       := Self;
End;

Function TNeoFrameAnimationBuilder.ReverseOnHide : TNeoFrameAnimationBuilder;
Begin
FReverseOnHide := True;
FHasReverse    := True;
Result         := Self;
End;

Function TNeoFrameAnimationBuilder.NoReverseOnHide : TNeoFrameAnimationBuilder;
Begin
FReverseOnHide := False;
FHasReverse    := True;
Result         := Self;
End;

Function TNeoFrameAnimationBuilder.Done : TNeoFrameBase;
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

Function TNeoFrameBase.OnBack(Const aHandler : TFunc<Boolean>) : TNeoFrameBase;
Begin
FOnBack := aHandler;
Result  := Self;
End;

Function TNeoFrameBase.HandleBack : Boolean;

   Function DispatchChildBack(aControl : TNeoCoreControl) : Boolean;
   Var
      LChild   : TNeoCoreControl;
      LHandler : INeoBackHandler;
   Begin
   Result := False;
   If (aControl = Nil) Or (aControl.ChildrenList = Nil) Then
      Exit;
   For LChild In aControl.ChildrenList Do
      Begin
      If Not LChild.PropVisible Then
         Continue;
      If Supports(LChild, INeoBackHandler, LHandler) Then
         Begin
         If LHandler.HandleBack Then
            Exit(True);
         End
      Else If DispatchChildBack(LChild) Then
         Exit(True);
      End;
   End;

Begin
If Assigned(FOnBack) And FOnBack() Then
   Exit(True);
Result := DispatchChildBack(Self);
End;

Function TNeoFrameBase.CanGoBack : Boolean;

   Function CheckChildCanGoBack(aControl : TNeoCoreControl) : Boolean;
   Var
      LChild   : TNeoCoreControl;
      LHandler : INeoBackHandler;
   Begin
   Result := False;
   If (aControl = Nil) Or (aControl.ChildrenList = Nil) Then
      Exit;
   For LChild In aControl.ChildrenList Do
      Begin
      If Not LChild.PropVisible Then
         Continue;
      If Supports(LChild, INeoBackHandler, LHandler) Then
         Begin
         If LHandler.CanGoBack Then
            Exit(True);
         End
      Else If CheckChildCanGoBack(LChild) Then
         Exit(True);
      End;
   End;

Begin
Result := CheckChildCanGoBack(Self);
End;

End.
