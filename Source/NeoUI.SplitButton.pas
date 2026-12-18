{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
********************************************************************************}
Unit NeoUI.SplitButton;

Interface

Uses
   System.Types,
   System.UITypes,
   System.Classes,
   System.SysUtils,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   FMX.Skia,
   FMX.Types,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.I18n,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Theme,
   NeoUI.WidgetBase,
   NeoUI.Buttons,
   NeoUI.Ani,
   NeoUI.TouchManager,
   NeoUI.Dialogs.PopUp,
   NeoUI.Style.Neumorphism;

Type
   TNeoSplitButton = Class;

   TNeoSplitButtonModePicker = Class(TObject)
   Private
      FSplitButton : TNeoSplitButton;
      Function Pick(Const aMode : TNeoSplitButtonMode) : TNeoSplitButton;
   Public
      Constructor Create(aSplitButton : TNeoSplitButton);
      Function Execute : TNeoSplitButton;
      Function Select  : TNeoSplitButton;
   End;

   TNeoSplitButtonAction = Class(TObject)
   Private
      FCaptionLoc : TNeoLocalizedText;
      FIconName   : String;
      FIconColor  : TAlphaColor;
      FTextColor  : TAlphaColor;
      FOnClick    : TProc;
      FTag        : Integer;
      Function  GetCaption : String;
      Procedure SetCaption(Const aValue : String);
   Public
      Constructor Create(Const aCaption, aIconName : String;
         Const aIconColor, aTextColor : TAlphaColor;
         Const aOnClick : TProc; Const aTag : Integer = 0); Overload;
      Constructor Create(Const aCaptionLoc : TNeoLocalizedText; Const aIconName : String;
         Const aIconColor, aTextColor : TAlphaColor;
         Const aOnClick : TProc; Const aTag : Integer = 0); Overload;

      Property CaptionLoc : TNeoLocalizedText Read FCaptionLoc Write FCaptionLoc;
      Property Caption    : String      Read GetCaption Write SetCaption;
      Property IconName   : String      Read FIconName  Write FIconName;
      Property IconColor  : TAlphaColor Read FIconColor Write FIconColor;
      Property TextColor  : TAlphaColor Read FTextColor Write FTextColor;
      Property OnClick    : TProc       Read FOnClick   Write FOnClick;
      Property Tag        : Integer     Read FTag       Write FTag;
   End;

   TNeoSplitButtonActionBuilder = Class(TObject)
   Private
      FSplitButton : TNeoSplitButton;
      FCaptionLoc  : TNeoLocalizedText;
      FIconName    : String;
      FIconColor   : TAlphaColor;
      FTextColor   : TAlphaColor;
      FOnClick     : TProc;
      FTag         : Integer;
   Public
      Constructor Create(aSplitButton : TNeoSplitButton);
      Function Caption  (Const aValue : String)      : TNeoSplitButtonActionBuilder; Overload;
      Function Caption  (Const aLang : TNeoLang; Const aValue : String) : TNeoSplitButtonActionBuilder; Overload;
      Function Caption  (Const aItems : Array Of TNeoLangText) : TNeoSplitButtonActionBuilder; Overload;
      Function IconName (Const aName  : String)      : TNeoSplitButtonActionBuilder;
      Function IconColor(Const aColor : TAlphaColor) : TNeoSplitButtonActionBuilder;
      Function TextColor(Const aColor : TAlphaColor) : TNeoSplitButtonActionBuilder;
      Function Color    (Const aColor : TAlphaColor) : TNeoSplitButtonActionBuilder;
      Function OnClick  (Const aProc  : TProc)       : TNeoSplitButtonActionBuilder;
      Function Tag      (Const aValue : Integer)     : TNeoSplitButtonActionBuilder;
      Function Done                                  : TNeoSplitButton;
   End;

   INeoDSLSplitButton = Interface
      ['{C0E10038-5A10-4E21-9B01-000000000038}']
      Function MainIcon      : TNeoIconDefBuilder<TNeoSplitButton>; Overload;
      Function SideIcon      : TNeoIconDefBuilder<TNeoSplitButton>; Overload;
      Function MainText      : TNeoTextDefBuilder<TNeoSplitButton>; Overload;
      Function MainIcon      (Const aName  : String)      : TNeoSplitButton; Overload;
      Function SideIcon      (Const aName  : String)      : TNeoSplitButton; Overload;
      Function MainText      (Const aText  : String)      : TNeoSplitButton; Overload;
      Function MainText      (Const aLang : TNeoLang; Const aText : String) : TNeoSplitButton; Overload;
      Function MainText      (Const aItems : Array Of TNeoLangText) : TNeoSplitButton; Overload;
      Function Bg            (Const aColor : TAlphaColor) : TNeoSplitButton;
      Function AccentColor   (Const aColor : TAlphaColor) : TNeoSplitButton;
      Function RotationAngle (Const aAngle : Single)      : TNeoSplitButton;
   End;

   TNeoSplitButton = Class(TNeoClickableWidget, INeoDSLSplitButton)
   Strict Private
      FMainBtn          : TNeoIconTextButton;
      FSideBtn          : TNeoIconButton;
      FActions          : TObjectList<TNeoSplitButtonAction>;
      FMode             : TNeoSplitButtonMode;
      FSelectedIndex    : Integer;
      FIsOpen           : Boolean;
      FCornerRadius     : Single;
      FSideWidth        : Single;
      FDividerColor     : TAlphaColor;
      FMainBgColor      : TAlphaColor;
      FSideBgColor      : TAlphaColor;
      FHasCustomSideBg  : Boolean;
      FMenuWidth        : Single;
      FMenuCornerRadius : Single;
      FMenuItemHeight   : Single;
      FMenuItemSpacing  : Single;
      FMenuBgColor      : TAlphaColor;
      FMenuBorderColor  : TAlphaColor;
      FMenuTextColor    : TAlphaColor;
      FMenuIconColor    : TAlphaColor;
      FRotationAngle    : Single;
      FChevronAniID     : Integer;
      FDividerPaint     : ISkPaint;
      FOnMainClick      : TProc<TObject>;
      FOnSideClick      : TProc<TObject>;
      FOnActionSelected : TProc<Integer, TNeoSplitButtonAction>;

      Function  DarkenColor(Const aColor : TAlphaColor; Const aFactor : Single) : TAlphaColor;
      Procedure AnimateChevron(Const aExpanded : Boolean);
      Procedure ExecuteActionAt(Const aIndex : Integer);
      Procedure ApplySelectedAction(Const aIndex : Integer);
   Protected
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure Resize; Override;
      Procedure DoEnabledChanged; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure   SetRole(Const aRole : TNeoRole); Override;
      Procedure   SetMode(Const aMode : TNeoSplitButtonMode);
      Function    Role : TNeoRoleBuilder<TNeoSplitButton>; Overload;

      { API Fluente - Builders }
      Function MainIcon : TNeoIconDefBuilder<TNeoSplitButton>; Overload;
      Function SideIcon : TNeoIconDefBuilder<TNeoSplitButton>; Overload;
      Function MainText : TNeoTextDefBuilder<TNeoSplitButton>; Overload;

      { API Fluente - Ações do Menu }
      Function AddAction : TNeoSplitButtonActionBuilder; Overload;
      Function AddAction(Const aCaption, aIconName : String;
         Const aOnClick : TProc) : TNeoSplitButton; Overload;
      Function AddAction(Const aCaption, aIconName : String;
         Const aColor : TAlphaColor;
         Const aOnClick : TProc) : TNeoSplitButton; Overload;
      Function AddAction(Const aCaption, aIconName : String;
         Const aIconColor, aTextColor : TAlphaColor;
         Const aOnClick : TProc; Const aTag : Integer = 0) : TNeoSplitButton; Overload;
      Function AddActionLoc(Const aCaptionLoc : TNeoLocalizedText; Const aIconName : String;
         Const aIconColor, aTextColor : TAlphaColor;
         Const aOnClick : TProc; Const aTag : Integer = 0) : TNeoSplitButton;
      Function ClearActions : TNeoSplitButton;
      Function Mode : TNeoSplitButtonModePicker;
      Function SelectedIndex(Const aIndex : Integer) : TNeoSplitButton;
      Function OnActionSelected(Const aEvent : TProc<Integer, TNeoSplitButtonAction>) : TNeoSplitButton;

      { API Fluente - Aparência e Menu }
      Function MainIcon        (Const aName  : String)      : TNeoSplitButton; Overload;
      Function SideIcon        (Const aName  : String)      : TNeoSplitButton; Overload;
      Function MainText        (Const aText  : String)      : TNeoSplitButton; Overload;
      Function MainText        (Const aLang : TNeoLang; Const aText : String) : TNeoSplitButton; Overload;
      Function MainText        (Const aItems : Array Of TNeoLangText) : TNeoSplitButton; Overload;
      Function OnMainClick     (Const aEvent : TProc<TObject>) : TNeoSplitButton;
      Function OnSideClick     (Const aEvent : TProc<TObject>) : TNeoSplitButton;
      Function Bg              (Const aColor : TAlphaColor) : TNeoSplitButton; Reintroduce;
      Function SideBg          (Const aColor : TAlphaColor) : TNeoSplitButton;
      Function DividerColor    (Const aColor : TAlphaColor) : TNeoSplitButton;
      Function AccentColor     (Const aColor : TAlphaColor) : TNeoSplitButton; Reintroduce;
      Function Radius          (Const aValue : Single)      : TNeoSplitButton;
      Function SideWidth       (Const aValue : Single)      : TNeoSplitButton;
      Function MenuWidth       (Const aValue : Single)      : TNeoSplitButton;
      Function MenuCornerRadius(Const aValue : Single)      : TNeoSplitButton;
      Function MenuItemHeight  (Const aValue : Single)      : TNeoSplitButton;
      Function MenuBgColor     (Const aColor : TAlphaColor) : TNeoSplitButton;
      Function MenuBorderColor (Const aColor : TAlphaColor) : TNeoSplitButton;
      Function MenuTextColor   (Const aColor : TAlphaColor) : TNeoSplitButton;
      Function MenuIconColor   (Const aColor : TAlphaColor) : TNeoSplitButton;
      Function RotationAngle   (Const aAngle : Single)      : TNeoSplitButton;
      Function Enabled         (Const aValue : Boolean = True) : TNeoSplitButton; Reintroduce; Overload;
      Function OpenMenu                                     : TNeoSplitButton;
      Function Restore                                      : TNeoSplitButton;

      Property PropRotationAngle  : Single              Read FRotationAngle  Write FRotationAngle;
   End;

Implementation

Uses
   NeoUI.Widget,
   NeoUI.Layouts,
   NeoUI.FrameManager;

{ ============================================================================ }
{ TNeoSplitButtonModePicker }
{ ============================================================================ }

Constructor TNeoSplitButtonModePicker.Create(aSplitButton : TNeoSplitButton);
Begin
Inherited Create;
FSplitButton := aSplitButton;
End;

Function TNeoSplitButtonModePicker.Pick(Const aMode : TNeoSplitButtonMode) : TNeoSplitButton;
Begin
Result := FSplitButton;
If Assigned(FSplitButton) Then
   FSplitButton.SetMode(aMode);
Free;
End;

Function TNeoSplitButtonModePicker.Execute : TNeoSplitButton;
Begin
Result := Pick(TNeoSplitButtonMode.sbmExecute);
End;

Function TNeoSplitButtonModePicker.Select : TNeoSplitButton;
Begin
Result := Pick(TNeoSplitButtonMode.sbmSelect);
End;

{ ============================================================================ }
{ TNeoSplitButtonAction }
{ ============================================================================ }

Constructor TNeoSplitButtonAction.Create(Const aCaption, aIconName : String;
   Const aIconColor, aTextColor : TAlphaColor;
   Const aOnClick : TProc; Const aTag : Integer);
Begin
Inherited Create;
FCaptionLoc.SetNeutral(aCaption);
FIconName  := aIconName;
FIconColor := aIconColor;
FTextColor := aTextColor;
FOnClick   := aOnClick;
FTag       := aTag;
End;

Constructor TNeoSplitButtonAction.Create(Const aCaptionLoc : TNeoLocalizedText; Const aIconName : String;
   Const aIconColor, aTextColor : TAlphaColor;
   Const aOnClick : TProc; Const aTag : Integer);
Begin
Inherited Create;
FCaptionLoc := aCaptionLoc;
FIconName   := aIconName;
FIconColor  := aIconColor;
FTextColor  := aTextColor;
FOnClick    := aOnClick;
FTag        := aTag;
End;

Function TNeoSplitButtonAction.GetCaption : String;
Begin
Result := FCaptionLoc.Resolve;
End;

Procedure TNeoSplitButtonAction.SetCaption(Const aValue : String);
Begin
FCaptionLoc.SetNeutral(aValue);
End;

{ ============================================================================ }
{ TNeoSplitButtonActionBuilder }
{ ============================================================================ }

Constructor TNeoSplitButtonActionBuilder.Create(aSplitButton : TNeoSplitButton);
Begin
Inherited Create;
FSplitButton := aSplitButton;
FCaptionLoc.Clear;
FIconName    := '';
FIconColor   := TAlphaColors.Null;
FTextColor   := TAlphaColors.Null;
FOnClick     := Nil;
FTag         := 0;
End;

Function TNeoSplitButtonActionBuilder.Caption(Const aValue : String) : TNeoSplitButtonActionBuilder;
Begin
FCaptionLoc.SetNeutral(aValue);
Result := Self;
End;

Function TNeoSplitButtonActionBuilder.Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoSplitButtonActionBuilder;
Begin
FCaptionLoc.SetLang(aLang, aValue);
Result := Self;
End;

Function TNeoSplitButtonActionBuilder.Caption(Const aItems : Array Of TNeoLangText) : TNeoSplitButtonActionBuilder;
Begin
FCaptionLoc.SetMany(aItems);
Result := Self;
End;

Function TNeoSplitButtonActionBuilder.IconName(Const aName : String) : TNeoSplitButtonActionBuilder;
Begin
FIconName := aName;
Result    := Self;
End;

Function TNeoSplitButtonActionBuilder.IconColor(Const aColor : TAlphaColor) : TNeoSplitButtonActionBuilder;
Begin
FIconColor := aColor;
Result     := Self;
End;

Function TNeoSplitButtonActionBuilder.TextColor(Const aColor : TAlphaColor) : TNeoSplitButtonActionBuilder;
Begin
FTextColor := aColor;
Result     := Self;
End;

Function TNeoSplitButtonActionBuilder.Color(Const aColor : TAlphaColor) : TNeoSplitButtonActionBuilder;
Begin
FIconColor := aColor;
FTextColor := aColor;
Result     := Self;
End;

Function TNeoSplitButtonActionBuilder.OnClick(Const aProc : TProc) : TNeoSplitButtonActionBuilder;
Begin
FOnClick := aProc;
Result   := Self;
End;

Function TNeoSplitButtonActionBuilder.Tag(Const aValue : Integer) : TNeoSplitButtonActionBuilder;
Begin
FTag   := aValue;
Result := Self;
End;

Function TNeoSplitButtonActionBuilder.Done : TNeoSplitButton;
Begin
Result := FSplitButton;
If Assigned(FSplitButton) Then
   FSplitButton.AddActionLoc(FCaptionLoc, FIconName, FIconColor, FTextColor, FOnClick, FTag);
Free;
End;

{ ============================================================================ }
{ TNeoSplitButton }
{ ============================================================================ }

Constructor TNeoSplitButton.Create;
Begin
Inherited Create;
FActions          := TObjectList<TNeoSplitButtonAction>.Create(True);
PropUseTheme      := False;
FMode             := TNeoSplitButtonMode.sbmExecute;
FSelectedIndex    := -1;
FIsOpen           := False;
FCornerRadius     := 12;
FSideWidth        := 42;
FDividerColor     := $55FFFFFF;
FMainBgColor      := TAlphaColors.Null;
FSideBgColor      := TAlphaColors.Null;
FHasCustomSideBg  := False;
FMenuWidth        := 0;
FMenuCornerRadius := 12;
FMenuItemHeight   := 42;
FMenuItemSpacing  := 2;
FMenuBgColor      := TAlphaColors.White;
FMenuBorderColor  := $FFE5E7EB;
FMenuTextColor    := $FF1F2937;
FMenuIconColor    := $FF4B5563;
FRotationAngle    := 180;
FChevronAniID     := 0;
FDividerPaint     := TSkPaint.Create;
FDividerPaint.Style := TSkPaintStyle.Stroke;
FDividerPaint.StrokeWidth := 1;
FDividerPaint.AntiAlias := True;

Inherited Bg(TAlphaColors.Null);
HitTest(True);
PropSiblingShadowPass := True;

FSideBtn := TNeoIconButton.Create;
FSideBtn.SetRole(TNeoRole.nrPrimary);
FSideBtn
   .Icon.Name('Down').Size(0.42).Done
   .HitTest(True)
   .Align.Right;

FMainBtn := TNeoIconTextButton.Create;
FMainBtn.PropAlign := TNeoAlign.Client;
FMainBtn.HitTest(True);
FMainBtn.SetRole(TNeoRole.nrPrimary);

FMainBtn.OnClick(
   Procedure(Sender : TObject)
   Begin
   If Not PropEnabled Then
      Exit;
   If (FMode = TNeoSplitButtonMode.sbmSelect) And
      (FSelectedIndex >= 0) And (FSelectedIndex < FActions.Count) And
      Assigned(FActions[FSelectedIndex].OnClick) Then
      FActions[FSelectedIndex].OnClick()
   Else If Assigned(FOnMainClick) Then
      FOnMainClick(Self);
   End);

FSideBtn.OnClick(
   Procedure(Sender : TObject)
   Begin
   If Not PropEnabled Then
      Exit;
   If FActions.Count > 0 Then
      OpenMenu
   Else
      AnimateChevron(Not FIsOpen);
   If Assigned(FOnSideClick) Then
      FOnSideClick(Self);
   End);

Self.Children([FSideBtn, FMainBtn]);
Size(180, 40);
Resize;
End;

Destructor TNeoSplitButton.Destroy;
Begin
If FChevronAniID <> 0 Then
   TNeoAnimator.FreeAnimation(FChevronAniID);
FActions.Free;
FDividerPaint := Nil;
Inherited Destroy;
End;

Function TNeoSplitButton.DarkenColor(Const aColor : TAlphaColor; Const aFactor : Single) : TAlphaColor;
Var
   LRec : TAlphaColorRec;
Begin
LRec := TAlphaColorRec(aColor);
LRec.R := Round(LRec.R * aFactor);
LRec.G := Round(LRec.G * aFactor);
LRec.B := Round(LRec.B * aFactor);
Result := LRec.Color;
End;

Procedure TNeoSplitButton.SetRole(Const aRole : TNeoRole);
Begin
Inherited SetRole(aRole);
If Assigned(FMainBtn) Then
   FMainBtn.SetRole(aRole);
If Assigned(FSideBtn) Then
   FSideBtn.SetRole(aRole);
End;

Function TNeoSplitButton.Role : TNeoRoleBuilder<TNeoSplitButton>;
Begin
Result := TNeoRoleBuilder<TNeoSplitButton>.Create(Self);
End;

Procedure TNeoSplitButton.DoEnabledChanged;
Begin
Inherited DoEnabledChanged;
If Assigned(FMainBtn) Then
   FMainBtn.Enabled(PropEnabled);
If Assigned(FSideBtn) Then
   FSideBtn.Enabled(PropEnabled);
End;

Procedure TNeoSplitButton.Resize;
Var
   LR : Single;
   LW : Single;
Begin
If (FMainBtn = Nil) Or (FSideBtn = Nil) Then
   Exit;
Inherited Resize;
LR := Min(FCornerRadius, PropHeight / 2);
LW := FSideWidth;
If LW <= 0 Then
   LW := Max(36, PropHeight);
If LW > PropWidth * 0.5 Then
   LW := PropWidth * 0.5;

FSideBtn.Visible(True);
FSideBtn.Align.Right;
FSideBtn.Width(LW);
FSideBtn.Background.Radius(0, LR, LR, 0).Done;

FMainBtn.Visible(True);
FMainBtn.PropMargins.Right := 0;
FMainBtn.Background.Radius(LR, 0, 0, LR).Done;
InvalidateControl;
End;

Procedure TNeoSplitButton.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LX : Single;
Begin
Inherited PaintForeground(aCanvas);
If (FSideBtn = Nil) Or (FDividerColor = TAlphaColors.Null) Or (PropWidth <= 0) Or (PropHeight <= 0) Then
   Exit;
LX := PropWidth - FSideBtn.PropWidth;
If (LX <= 1) Or (LX >= PropWidth - 1) Then
   Exit;
FDividerPaint.Color := FDividerColor;
aCanvas.DrawLine(LX, 1, LX, PropHeight - 1, FDividerPaint);
End;

Procedure TNeoSplitButton.AnimateChevron(Const aExpanded : Boolean);
Var
   LTarget : Single;
Begin
FIsOpen := aExpanded;
If FChevronAniID <> 0 Then
   TNeoAnimator.FreeAnimation(FChevronAniID);
LTarget := IfThen(aExpanded, FRotationAngle, 0);
If Abs(LTarget - FSideBtn.PropIcon.PropAngle) < 0.001 Then
   Exit;
FChevronAniID := TNeoAnimator.Setup
   .StartFrom(FSideBtn.PropIcon.PropAngle)
   .FinishAt(LTarget)
   .Duration(0.22)
   .Interpolation.Cubic
   .AnimateFloat(
      Procedure(aID : Integer; aValue : Single)
      Begin
      If Assigned(FSideBtn) Then
         Begin
         FSideBtn.PropIcon.PropAngle := aValue;
         InvalidateControl;
         End;
      End)
   .OnFinish(
      Procedure
      Begin
      FChevronAniID := 0;
      End)
   .Start;
End;

Procedure TNeoSplitButton.ApplySelectedAction(Const aIndex : Integer);
Var
   LAction : TNeoSplitButtonAction;
Begin
If (aIndex < 0) Or (aIndex >= FActions.Count) Then
   Exit;
FSelectedIndex := aIndex;
LAction := FActions[aIndex];
FMainBtn.Caption(LAction.Caption);
If LAction.IconName <> '' Then
   FMainBtn.IconName(LAction.IconName);
End;

Procedure TNeoSplitButton.ExecuteActionAt(Const aIndex : Integer);
Var
   LAction : TNeoSplitButtonAction;
Begin
If (aIndex < 0) Or (aIndex >= FActions.Count) Then
   Exit;
LAction := FActions[aIndex];
If FMode = TNeoSplitButtonMode.sbmSelect Then
   Begin
   ApplySelectedAction(aIndex);
   If Assigned(FOnActionSelected) Then
      FOnActionSelected(aIndex, LAction);
   End
Else
   Begin
   If Assigned(LAction.OnClick) Then
      LAction.OnClick();
   End;
End;

Function TNeoSplitButton.OpenMenu : TNeoSplitButton;
Var
   LPopUp      : TNeoPopUp;
   LContainer  : TNeoCoreControl;
   LAnchorRect : TRectF;
   LScroll     : TNeoScroll;
   LPanelW     : Single;
   LScreenW    : Single;
   LScreenH    : Single;
   LContentH   : Single;
   LTargetH    : Single;
   LShowX      : Single;
   LShowY      : Single;
   LBelowY     : Single;
   LAboveY     : Single;
   Li          : Integer;
   LAction     : TNeoSplitButtonAction;
   LBtn        : TNeoIconTextButton;
   LTextCol    : TAlphaColor;
   LIconCol    : TAlphaColor;
Begin
Result := Self;
If FActions.Count = 0 Then
   Exit;

LContainer := TNeoFrameManager.Current.MainContainer;
If LContainer <> Nil Then
   Begin
   LScreenW    := LContainer.PropWidth;
   LScreenH    := LContainer.PropHeight;
   LAnchorRect := GetAbsoluteRectIn(LContainer);
   End
Else
   Begin
   LScreenW    := 400;
   LScreenH    := 700;
   LAnchorRect := GetAbsoluteRect;
   End;

If FMenuWidth > 0 Then
   LPanelW := FMenuWidth
Else
   LPanelW := Max(210, PropWidth);
If LPanelW > LScreenW - 16 Then
   LPanelW := LScreenW - 16;

LContentH := (FActions.Count * (FMenuItemHeight + FMenuItemSpacing)) + FMenuItemSpacing + 12;
LTargetH  := Min(LContentH, Max(120, LScreenH * 0.55));

LPopUp := TNeoPopUp.Create;
LPopUp.FreeOnHide(True);
LPopUp.SetRole(TNeoRole.nrPrimary);
LPopUp.PropEntrance       := TNeoPopUpEntrance.Fade;
LPopUp.PropPosition       := TNeoPopUpPosition.Sticky;
LPopUp.PropScreenMargins  := 8;
LPopUp.PropPanelWidth     := LPanelW;
LPopUp.PropDimmerColor    := TAlphaColors.Null;
LPopUp.PropDimmerOpacity  := 0;
LPopUp.PropDimmerFade     := False;
LPopUp.PropCornerRadiusTL := FMenuCornerRadius;
LPopUp.PropCornerRadiusTR := FMenuCornerRadius;
LPopUp.PropCornerRadiusBR := FMenuCornerRadius;
LPopUp.PropCornerRadiusBL := FMenuCornerRadius;
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   LPopUp.PropPanelBgCustom := False
Else
   Begin
   LPopUp.PropPanelBgColor   := FMenuBgColor;
   LPopUp.PropPanelBgCustom  := True;
   LPopUp.PropPanel.Background
      .Color(FMenuBgColor)
      .Radius(FMenuCornerRadius)
      .BorderColor(FMenuBorderColor)
      .Thickness(1)
      .Done;
   LPopUp.PropPanel.Shadow
      .Color($24000000)
      .Blur(18)
      .Offset(0, 6)
      .Done;
   End;

LPopUp.OnClick(
   Procedure(Sender : TObject)
   Begin
   AnimateChevron(False);
   LPopUp.Hide;
   End);
LPopUp.OnHide(
   Procedure
   Begin
   AnimateChevron(False);
   End);

LScroll := Widget.Layout.Scroll;
LScroll
   .ScrollVertical
   .Align.Top
   .Width(LPanelW)
   .Height(LTargetH);

For Li := 0 To FActions.Count - 1 Do
   Begin
   LAction := FActions[Li];
   If LAction.TextColor <> TAlphaColors.Null Then
      LTextCol := LAction.TextColor
   Else
      LTextCol := FMenuTextColor;
   If LAction.IconColor <> TAlphaColors.Null Then
      LIconCol := LAction.IconColor
   Else
      LIconCol := FMenuIconColor;

   LBtn := TNeoIconTextButton.Create;
   LBtn.Tag(Li);
   LBtn.TextAlign.Right;
   LBtn.ContentMargin(14);
   LBtn.Spacing(12);
   LBtn.Caption(LAction.Caption);
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      Begin
      LBtn.UseTheme(True);
      If LAction.IconName <> '' Then
         Begin
         If LAction.IconColor <> TAlphaColors.Null Then
            LBtn.Icon.Name(LAction.IconName).Color(LAction.IconColor).Size(0.5).Done
         Else
            LBtn.Icon.Name(LAction.IconName).Size(0.5).Done;
         End;
      If (FMode = TNeoSplitButtonMode.sbmSelect) And (Li = FSelectedIndex) Then
         Begin
         LBtn.Text.Font.Size(14).Weight.Medium.Done.Done;
         LBtn.StayPressed(True).Pressed(True);
         End
      Else
         Begin
         LBtn.Background.Color(TAlphaColors.Null).Radius(8).Done;
         If LAction.TextColor <> TAlphaColors.Null Then
            LBtn.Text.Font.Size(14).Weight.Medium.Color(LAction.TextColor).Done.Done
         Else
            LBtn.Text.Font.Size(14).Weight.Medium.Color(TNeoNeu.ActiveTokens.TextPrimary).Done.Done;
         End;
      End
   Else
      Begin
      LBtn.Theme.Ignore.Done;
      LBtn.UseThemeColors(False);
      LBtn.Text.Font.Size(14).Weight.Medium.Color(LTextCol).Done.Done;
      If LAction.IconName <> '' Then
         LBtn.Icon.Name(LAction.IconName).Color(LIconCol).Size(0.5).Done;
      If (FMode = TNeoSplitButtonMode.sbmSelect) And (Li = FSelectedIndex) Then
         LBtn.Background.Color($FFF3F4F6).Radius(8).Done
      Else
         LBtn.Background.Color(TAlphaColors.Null).Radius(8).Done;
      End;
   LBtn.Align.Top;
   LBtn.Height(FMenuItemHeight);
   LBtn.Margins(6, IfThen(Li = 0, 6, FMenuItemSpacing), 6, IfThen(Li = FActions.Count - 1, 6, 0));
   LBtn.PropOnClickProc :=
      Procedure(Sender : TObject)
      Var
         LIdx : Integer;
      Begin
      LIdx := TNeoIconTextButton(Sender).Tag;
      AnimateChevron(False);
      LPopUp.Hide;
      ExecuteActionAt(LIdx);
      End;
   LScroll.Child(LBtn);
   End;

LPopUp.AddContent(LScroll);

LBelowY := LAnchorRect.Bottom + 6;
LAboveY := LAnchorRect.Top - LTargetH - 6;
If LBelowY + LTargetH <= LScreenH - 8 Then
   LShowY := LBelowY
Else If LAboveY >= 8 Then
   LShowY := LAboveY
Else
   LShowY := Max(8, LScreenH - LTargetH - 8);

LShowX := LAnchorRect.Right - LPanelW;
If LShowX < 8 Then
   LShowX := LAnchorRect.Left;
If LShowX + LPanelW > LScreenW - 8 Then
   LShowX := LScreenW - LPanelW - 8;
If LShowX < 8 Then
   LShowX := 8;

AnimateChevron(True);
LPopUp.ShowAt(LShowX, LShowY);
End;

{ API Fluente - Builders }

Function TNeoSplitButton.MainIcon : TNeoIconDefBuilder<TNeoSplitButton>;
Begin
Result := TNeoIconDefBuilder<TNeoSplitButton>.Create(Self, FMainBtn.PropIcon);
End;

Function TNeoSplitButton.SideIcon : TNeoIconDefBuilder<TNeoSplitButton>;
Begin
Result := TNeoIconDefBuilder<TNeoSplitButton>.Create(Self, FSideBtn.PropIcon);
End;

Function TNeoSplitButton.MainText : TNeoTextDefBuilder<TNeoSplitButton>;
Begin
Result := TNeoTextDefBuilder<TNeoSplitButton>.Create(Self, FMainBtn.PropTextSettings);
End;

{ API Fluente - Ações do Menu }

Function TNeoSplitButton.AddAction : TNeoSplitButtonActionBuilder;
Begin
Result := TNeoSplitButtonActionBuilder.Create(Self);
End;

Function TNeoSplitButton.AddAction(Const aCaption, aIconName : String; Const aOnClick : TProc) : TNeoSplitButton;
Begin
Result := AddAction(aCaption, aIconName, TAlphaColors.Null, TAlphaColors.Null, aOnClick, FActions.Count);
End;

Function TNeoSplitButton.AddAction(Const aCaption, aIconName : String;
   Const aColor : TAlphaColor;
   Const aOnClick : TProc) : TNeoSplitButton;
Begin
Result := AddAction(aCaption, aIconName, aColor, aColor, aOnClick, FActions.Count);
End;

Function TNeoSplitButton.AddAction(Const aCaption, aIconName : String;
   Const aIconColor, aTextColor : TAlphaColor;
   Const aOnClick : TProc; Const aTag : Integer) : TNeoSplitButton;
Begin
FActions.Add(TNeoSplitButtonAction.Create(aCaption, aIconName, aIconColor, aTextColor, aOnClick, aTag));
If (FMode = TNeoSplitButtonMode.sbmSelect) And (FSelectedIndex < 0) Then
   ApplySelectedAction(0);
Result := Self;
End;

Function TNeoSplitButton.AddActionLoc(Const aCaptionLoc : TNeoLocalizedText; Const aIconName : String;
   Const aIconColor, aTextColor : TAlphaColor;
   Const aOnClick : TProc; Const aTag : Integer) : TNeoSplitButton;
Begin
FActions.Add(TNeoSplitButtonAction.Create(aCaptionLoc, aIconName, aIconColor, aTextColor, aOnClick, aTag));
If (FMode = TNeoSplitButtonMode.sbmSelect) And (FSelectedIndex < 0) Then
   ApplySelectedAction(0);
Result := Self;
End;

Function TNeoSplitButton.ClearActions : TNeoSplitButton;
Begin
FActions.Clear;
FSelectedIndex := -1;
Result := Self;
End;

Procedure TNeoSplitButton.SetMode(Const aMode : TNeoSplitButtonMode);
Begin
FMode := aMode;
If (FMode = TNeoSplitButtonMode.sbmSelect) And (FSelectedIndex < 0) And (FActions.Count > 0) Then
   ApplySelectedAction(0);
End;

Function TNeoSplitButton.Mode : TNeoSplitButtonModePicker;
Begin
Result := TNeoSplitButtonModePicker.Create(Self);
End;

Function TNeoSplitButton.SelectedIndex(Const aIndex : Integer) : TNeoSplitButton;
Begin
If (aIndex >= 0) And (aIndex < FActions.Count) Then
   ApplySelectedAction(aIndex);
Result := Self;
End;

Function TNeoSplitButton.OnActionSelected(Const aEvent : TProc<Integer, TNeoSplitButtonAction>) : TNeoSplitButton;
Begin
FOnActionSelected := aEvent;
Result := Self;
End;

{ API Fluente - Aparência e Menu }

Function TNeoSplitButton.MainIcon(Const aName : String) : TNeoSplitButton;
Begin
FMainBtn.IconName(aName);
Result := Self;
End;

Function TNeoSplitButton.MainText(Const aText : String) : TNeoSplitButton;
Begin
FMainBtn.Caption(aText);
Result := Self;
End;

Function TNeoSplitButton.MainText(Const aLang : TNeoLang; Const aText : String) : TNeoSplitButton;
Begin
FMainBtn.Caption(aLang, aText);
Result := Self;
End;

Function TNeoSplitButton.MainText(Const aItems : Array Of TNeoLangText) : TNeoSplitButton;
Begin
FMainBtn.Caption(aItems);
Result := Self;
End;

Function TNeoSplitButton.OnMainClick(Const aEvent : TProc<TObject>) : TNeoSplitButton;
Begin
FOnMainClick := aEvent;
Result       := Self;
End;

Function TNeoSplitButton.OnSideClick(Const aEvent : TProc<TObject>) : TNeoSplitButton;
Begin
FOnSideClick := aEvent;
Result       := Self;
End;

Function TNeoSplitButton.SideIcon(Const aName : String) : TNeoSplitButton;
Begin
FSideBtn.PropIcon.PropName := aName;
Result := Self;
End;

Function TNeoSplitButton.Bg(Const aColor : TAlphaColor) : TNeoSplitButton;
Begin
FMainBgColor := aColor;
FMainBtn.Theme.Ignore.Done;
FSideBtn.Theme.Ignore.Done;
FMainBtn.UseThemeColors(False);
FSideBtn.UseThemeColors(False);
FMainBtn.Bg(aColor);
If FHasCustomSideBg Then
   FSideBtn.Bg(FSideBgColor)
Else
   FSideBtn.Bg(DarkenColor(aColor, 0.88));
Result := Self;
End;

Function TNeoSplitButton.SideBg(Const aColor : TAlphaColor) : TNeoSplitButton;
Begin
FSideBgColor     := aColor;
FHasCustomSideBg := True;
FSideBtn.Theme.Ignore.Done;
FSideBtn.UseThemeColors(False);
FSideBtn.Bg(aColor);
Result := Self;
End;

Function TNeoSplitButton.DividerColor(Const aColor : TAlphaColor) : TNeoSplitButton;
Begin
FDividerColor := aColor;
InvalidateControl;
Result := Self;
End;

Function TNeoSplitButton.AccentColor(Const aColor : TAlphaColor) : TNeoSplitButton;
Begin
FMainBtn.Text.Font.Color(aColor).Done.Done;
FMainBtn.Icon.Color(aColor).Size(0.5).Done;
FSideBtn.Icon.Color(aColor).Done;
Result := Self;
End;

Function TNeoSplitButton.Radius(Const aValue : Single) : TNeoSplitButton;
Begin
FCornerRadius := Max(0, aValue);
Resize;
Result := Self;
End;

Function TNeoSplitButton.SideWidth(Const aValue : Single) : TNeoSplitButton;
Begin
FSideWidth := Max(28, aValue);
Resize;
Result := Self;
End;

Function TNeoSplitButton.MenuWidth(Const aValue : Single) : TNeoSplitButton;
Begin
FMenuWidth := Max(0, aValue);
Result     := Self;
End;

Function TNeoSplitButton.MenuCornerRadius(Const aValue : Single) : TNeoSplitButton;
Begin
FMenuCornerRadius := Max(0, aValue);
Result            := Self;
End;

Function TNeoSplitButton.MenuItemHeight(Const aValue : Single) : TNeoSplitButton;
Begin
FMenuItemHeight := Max(28, aValue);
Result          := Self;
End;

Function TNeoSplitButton.MenuBgColor(Const aColor : TAlphaColor) : TNeoSplitButton;
Begin
FMenuBgColor := aColor;
Result       := Self;
End;

Function TNeoSplitButton.MenuBorderColor(Const aColor : TAlphaColor) : TNeoSplitButton;
Begin
FMenuBorderColor := aColor;
Result           := Self;
End;

Function TNeoSplitButton.MenuTextColor(Const aColor : TAlphaColor) : TNeoSplitButton;
Begin
FMenuTextColor := aColor;
Result         := Self;
End;

Function TNeoSplitButton.MenuIconColor(Const aColor : TAlphaColor) : TNeoSplitButton;
Begin
FMenuIconColor := aColor;
Result         := Self;
End;

Function TNeoSplitButton.RotationAngle(Const aAngle : Single) : TNeoSplitButton;
Begin
FRotationAngle := aAngle;
Result         := Self;
End;

Function TNeoSplitButton.Enabled(Const aValue : Boolean) : TNeoSplitButton;
Begin
Inherited Enabled(aValue);
Result := Self;
End;

Function TNeoSplitButton.Restore : TNeoSplitButton;
Begin
Result := Self;
If FIsOpen Then
   AnimateChevron(False);
End;

End.
