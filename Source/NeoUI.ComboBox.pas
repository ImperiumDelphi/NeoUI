{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
********************************************************************************}
Unit NeoUI.ComboBox;

Interface

Uses
   System.Classes,
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Generics.Collections,
   System.Skia,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.I18n,
   NeoUI.CoreControl,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Text,
   NeoUI.CoreShape,
   NeoUI.Buttons,
   NeoUI.Messages,
   NeoUI.Dialogs.PopUp,
   NeoUI.Style.Neumorphism;

Type
   TNeoComboBox = Class;
   TNeoComboBoxPopUpPresentationBuilder = Class;
   TNeoComboBoxPopUpRoleBuilder = Class;
   TNeoComboBoxPopUpPanelBuilder = Class;
   TNeoComboBoxItemBuilder = Class;
   TNeoComboBoxDropDownIconBuilder = Class;
   TNeoComboBoxItemIconBuilder = Class;

   TNeoComboBoxItem = Class(TObject)
   Private
      FIconName   : String;
      FText       : String;
      FDataObject : TObject;
   Public
      Constructor Create(Const aText : String); Overload;
      Constructor Create(Const aText : String; aDataObject : TObject); Overload;
      Constructor Create(Const aIconName, aText : String; aDataObject : TObject); Overload;

      Property IconName   : String  Read FIconName;
      Property Text       : String  Read FText;
      Property DataObject : TObject Read FDataObject;
   End;

    INeoDSLComboBox = interface
       ['{C0E10026-5A10-4E21-9B01-000000000026}']
       Function ItemIndex(Const aValue : Integer) : TNeoComboBox;
       Function Placeholder(Const aValue : String) : TNeoComboBox; Overload;
       Function Placeholder(Const aLang : TNeoLang; Const aValue : String) : TNeoComboBox; Overload;
       Function Placeholder(Const aItems : Array Of TNeoLangText) : TNeoComboBox; Overload;
       Function PopUpPresentation : TNeoComboBoxPopUpPresentationBuilder;
       Function PopUp : TNeoComboBoxPopUpPresentationBuilder;
       Function DropDownIcon : TNeoComboBoxDropDownIconBuilder;
       Function ItemIcon : TNeoComboBoxItemIconBuilder;
       Function ItemHeight(Const aValue : Single) : TNeoComboBox;
       Function ItemSpacing(Const aValue : Single) : TNeoComboBox;
       Function Columns(Const aValue : Integer) : TNeoComboBox;
       Function PopUpMaxHeight(Const aValue : Single) : TNeoComboBox;
       Function TextLeftMargins(Const aValue : Single) : TNeoComboBox;
    End;

    TNeoComboBox = Class(TNeoText, INeoTouch, INeoDSLComboBox)
    Private
       FItems                      : TObjectList<TNeoComboBoxItem>;
       FItemIndex                  : Integer;
       FPlaceholderLoc             : TNeoLocalizedText;
       FLastLangVer                : Integer;
       FIconDef                    : TNeoIconDefinitions;
       FItemIconDef                : TNeoIconDefinitions;
       FIconPath                   : ISkPath;
       FOnSelectionChanged         : TNotifyEvent;
       FOnSelectionChangedProc     : TProc<TObject>;
       FIsDown                     : Boolean;
       FPopUpRole                  : TNeoRole;
       FPopUpPanel                 : TNeoPanelKind;
       FDownTime                   : Cardinal;
       FLastX                      : Single;
       FLastY                      : Single;
       FPopUpEntrance              : TNeoPopUpEntrance;
       FPopUpPosition              : TNeoPopUpPosition;
       FPopUpScreenMargins         : Single;
       FPopUpWidth                 : Single;
       FPopUpDimmerColor           : TAlphaColor;
       FPopUpDimmerOpacity         : Single;
       FPopUpDimmerFade            : Boolean;
       FPopUpCornerRadiusTL        : Single;
       FPopUpCornerRadiusTR        : Single;
       FPopUpCornerRadiusBR        : Single;
       FPopUpCornerRadiusBL        : Single;
       FPopUpItemIconColor         : TAlphaColor;
       FPopUpItemIconColorSelected : TAlphaColor;
       FPopUpItemIconMargins       : Single;
       FPopUpItemIconSize          : Single;
       FPopUpItemHeight            : Single;
       FPopUpItemSpacing           : Single;
       FPopUpColumns               : Integer;
       FPopUpMaxHeight             : Single;
       FDropDownIconSize           : Single;
       FDropDownIconRightMargin    : Single;
       FDropDownIconAniID          : Integer;
       FUserTextLeftMargin         : Single;
       FIsExpanded                 : Boolean;

       Procedure UpdateTextRightMargin;
       Procedure SetItemIndex  (Const aValue : Integer);
       Procedure SetPlaceholder(Const aValue : String);
       Procedure SyncText;
       Procedure AnimateDropDownIcon(Const aExpanded : Boolean);
       Function  ResolvePopUpItemHeight(Const aHasIcon : Boolean) : Single;
       Function  CreatePopUpItemButton(
          Const aIndex : Integer;
          Const aItem  : TNeoComboBoxItem;
          Const aPopUp : TNeoPopUp;
          Const aIsLastInColumn : Boolean) : TNeoIconTextButton;
 
       { INeoTouch }
       Function  TouchControl : TNeoTouchControl;
       Procedure MouseEvent   (aType : TNeoTouchType; aX, aY : Single);
    Protected
       Function  RequiresBuffer : Boolean; Override;
       Function  PaintNeumorphismBackground(Const aCanvas : ISkCanvas) : Boolean; Override;
       Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
       Procedure ApplyThemeColors; Override;
       Function  ResolveRenderBgColor : TAlphaColor; Override;
       Procedure CopyThemeFrom(aSource : TNeoCoreShape); Override;
       Procedure OpenPopUp; Virtual;
    Public
       Constructor Create; Override;
       Destructor  Destroy; Override;
       Function Role : TNeoRoleBuilder<TNeoComboBox>; Overload;
       Function Panel : TNeoPanelKindBuilder<TNeoComboBox>;
       Function Theme : TNeoThemeDefBuilder<TNeoComboBox>; Overload;
       Function Theme(Const aName : String) : TNeoComboBox; Overload;
 
       Function AddItem : TNeoComboBoxItemBuilder; Overload;
       Function AddItem (Const aText : String) : TNeoComboBox; Overload;
       Function AddItem (Const aText : String; aDataObject : TObject) : TNeoComboBox; Overload;
       Function AddItem (Const aIconName, aText : String; aDataObject : TObject) : TNeoComboBox; Overload;
       Function AddItems(Const aTexts : TArray<String>) : TNeoComboBox; Overload;
       Function AddItems(Const aItems : TArray<TNeoComboBoxItem>) : TNeoComboBox; Overload;
       Function ClearItems : TNeoComboBox;
 
       Function ItemIndex  (Const aValue : Integer) : TNeoComboBox; Overload;
       Function GetItemIndex : Integer;
       Function GetSelected : TNeoComboBoxItem;
 
       Function Placeholder(Const aValue : String)  : TNeoComboBox; Overload;
       Function Placeholder(Const aLang : TNeoLang; Const aValue : String) : TNeoComboBox; Overload;
       Function Placeholder(Const aItems : Array Of TNeoLangText) : TNeoComboBox; Overload;
 
       Function OnSelectionChanged(aEvent : TNotifyEvent) : TNeoComboBox; Overload;
       Function OnSelectionChanged(aEvent : TProc<TObject>) : TNeoComboBox; Overload;
       Function PopUpPresentation : TNeoComboBoxPopUpPresentationBuilder;
       Function PopUp             : TNeoComboBoxPopUpPresentationBuilder;
       Function DropDownIcon      : TNeoComboBoxDropDownIconBuilder;
       Function ItemIcon          : TNeoComboBoxItemIconBuilder;
       Function ItemHeight        (Const aValue : Single) : TNeoComboBox;
       Function ItemSpacing       (Const aValue : Single) : TNeoComboBox;
       Function Columns           (Const aValue : Integer) : TNeoComboBox;
       Function PopUpMaxHeight    (Const aValue : Single) : TNeoComboBox;
       Function TextLeftMargins(Const aValue : Single) : TNeoComboBox; Reintroduce;
       Property PropItemIndex   : Integer      Read FItemIndex   Write SetItemIndex   Default -1;
    End;

   TNeoComboBoxPopUpRoleBuilder = Class
   Private
      FBuilder : TNeoComboBoxPopUpPresentationBuilder;
   Public
      Constructor Create(aBuilder : TNeoComboBoxPopUpPresentationBuilder);
      Function Primary   : TNeoComboBoxPopUpPresentationBuilder;
      Function Secondary : TNeoComboBoxPopUpPresentationBuilder;
      Function Accent    : TNeoComboBoxPopUpPresentationBuilder;
      Function Main      : TNeoComboBoxPopUpPresentationBuilder;
   End;

   TNeoComboBoxPopUpPanelBuilder = Class
   Private
      FBuilder : TNeoComboBoxPopUpPresentationBuilder;
   Public
      Constructor Create(aBuilder : TNeoComboBoxPopUpPresentationBuilder);
      Function Main      : TNeoComboBoxPopUpPresentationBuilder;
      Function Primary   : TNeoComboBoxPopUpPresentationBuilder;
      Function Secondary : TNeoComboBoxPopUpPresentationBuilder;
      Function Accent    : TNeoComboBoxPopUpPresentationBuilder;
   End;

   TNeoComboBoxPopUpPresentationBuilder = Class(TObject)
   Private
      FComboBox : TNeoComboBox;
   Public
      Constructor Create(aComboBox : TNeoComboBox);
      Function Role                                 : TNeoComboBoxPopUpRoleBuilder;
      Function Panel                                : TNeoComboBoxPopUpPanelBuilder;
      Function Context                              : TNeoComboBoxPopUpPresentationBuilder;
      Function SlideTop                             : TNeoComboBoxPopUpPresentationBuilder;
      Function SlideBottom                          : TNeoComboBoxPopUpPresentationBuilder;
      Function SlideLeft                            : TNeoComboBoxPopUpPresentationBuilder;
      Function SlideRight                           : TNeoComboBoxPopUpPresentationBuilder;
      Function Fade                                 : TNeoComboBoxPopUpPresentationBuilder;
      Function Center                               : TNeoComboBoxPopUpPresentationBuilder;
      Function Sticky                               : TNeoComboBoxPopUpPresentationBuilder;
      Function ScreenMargins(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
      Function Width(Const aValue : Single)         : TNeoComboBoxPopUpPresentationBuilder;
      Function DimmerColor(Const aColor : TAlphaColor; Const aOpacity : Single) : TNeoComboBoxPopUpPresentationBuilder;
      Function DimmerFade(Const aValue : Boolean = True) : TNeoComboBoxPopUpPresentationBuilder;
      Function Radius(Const aRadius : Single) : TNeoComboBoxPopUpPresentationBuilder; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoComboBoxPopUpPresentationBuilder; Overload;
      Function IconColor(Const aColor : TAlphaColor) : TNeoComboBoxPopUpPresentationBuilder;
      Function IconColorSelected(Const aColor : TAlphaColor) : TNeoComboBoxPopUpPresentationBuilder;
      Function IconMargins(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
      Function IconSize(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
      Function ItemHeight(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
      Function ItemSpacing(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
      Function Columns(Const aValue : Integer) : TNeoComboBoxPopUpPresentationBuilder;
      Function MaxHeight(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
      Function Done                                 : TNeoComboBox;
   End;

   TNeoComboBoxDropDownIconBuilder = Class(TObject)
   Private
      FComboBox : TNeoComboBox;
   Public
      Constructor Create(aComboBox : TNeoComboBox);
      Function Color (Const aColor : TAlphaColor) : TNeoComboBoxDropDownIconBuilder;
      Function Size  (Const aValue : Single)      : TNeoComboBoxDropDownIconBuilder;
      Function Margin(Const aRight : Single)        : TNeoComboBoxDropDownIconBuilder;
      Function Done                                 : TNeoComboBox;
   End;

   TNeoComboBoxItemIconBuilder = Class(TObject)
   Private
      FComboBox : TNeoComboBox;
   Public
      Constructor Create(aComboBox : TNeoComboBox);
      Function Color         (Const aColor : TAlphaColor) : TNeoComboBoxItemIconBuilder;
      Function ColorSelected (Const aColor : TAlphaColor) : TNeoComboBoxItemIconBuilder;
      Function Size          (Const aValue : Single)      : TNeoComboBoxItemIconBuilder;
      Function Margins       (Const aValue : Single)      : TNeoComboBoxItemIconBuilder;
      Function Done                                         : TNeoComboBox;
   End;

   TNeoComboBoxItemBuilder = Class(TObject)
   Private
      FComboBox   : TNeoComboBox;
      FIconName   : String;
      FText       : String;
      FDataObject : TObject;
   Public
      Constructor Create(aComboBox : TNeoComboBox);
      Function IconName  (Const aValue : String)  : TNeoComboBoxItemBuilder;
      Function Text      (Const aValue : String)  : TNeoComboBoxItemBuilder;
      Function ItemObject(aValue : TObject)       : TNeoComboBoxItemBuilder;
      Function Done                               : TNeoComboBox;
   End;

Implementation

Uses
   System.Math,
   NeoUI.Theme,
   NeoUI.Widget,
   NeoUI.WidgetBase,
   NeoUI.Layouts,
   NeoUI.Ani,
   NeoUI.TouchManager,
   NeoUI.FrameManager;

{ ============================================================================ }
{ TNeoComboBoxItem }
{ ============================================================================ }

Constructor TNeoComboBoxItem.Create(Const aText : String);
Begin
Inherited Create;
FText       := aText;
FIconName   := '';
FDataObject := Nil;
End;

Constructor TNeoComboBoxItem.Create(Const aText : String; aDataObject : TObject);
Begin
Inherited Create;
FText       := aText;
FIconName   := '';
FDataObject := aDataObject;
End;

Constructor TNeoComboBoxItem.Create(Const aIconName, aText : String; aDataObject : TObject);
Begin
Inherited Create;
FIconName   := aIconName;
FText       := aText;
FDataObject := aDataObject;
End;

{ ============================================================================ }
{ TNeoComboBox }
{ ============================================================================ }

Constructor TNeoComboBox.Create;
Begin
FItems               := TObjectList<TNeoComboBoxItem>.Create(True);
FItemIndex           := -1;
FPlaceholderLoc.SetNeutral(TNeoUIMessages.PropSelecionePlaceholder);
FLastLangVer         := -1;
FIconDef             := TNeoIconDefinitions.Create(Self);
FItemIconDef         := TNeoIconDefinitions.Create(Self);
FIconDef.PropName    := 'Down';
FIconPath            := TNeoCoreIcon.GetIconPath(FIconDef.PropName);
Inherited Create;
PropCornerRadius := 8;
UseThemeBorder(True);
SetRole(TNeoRole.nrPrimary);
FPopUpRole           := TNeoRole.nrPrimary;
FPopUpPanel          := TNeoPanelKind.Primary;
TouchManager.Subscribe(Self);
FIsDown              := False;
FPopUpEntrance       := TNeoPopUpEntrance.Fade;
FPopUpPosition       := TNeoPopUpPosition.Sticky;
FPopUpScreenMargins  := 0.0;
FPopUpWidth          := -1.0;
FPopUpDimmerColor    := TAlphaColors.Null;
FPopUpDimmerOpacity  := 0.0;
FPopUpDimmerFade     := True;
FPopUpCornerRadiusTL := 8.0;
FPopUpCornerRadiusTR := 8.0;
FPopUpCornerRadiusBR := 8.0;
FPopUpCornerRadiusBL := 8.0;
FPopUpItemIconColor         := TAlphaColors.Null;
FPopUpItemIconColorSelected := TAlphaColors.Null;
FPopUpItemIconMargins       := 0.0;
FPopUpItemIconSize          := 16.0;
FPopUpItemHeight            := 0.0;
FPopUpItemSpacing           := 8.0;
FPopUpColumns               := 1;
FPopUpMaxHeight             := 0.0;
FDropDownIconSize           := 16.0;
FDropDownIconRightMargin    := 12.0;
FDropDownIconAniID          := 0;
{ Mesma folga do texto do Edit (MIN_PAD). }
FUserTextLeftMargin         := 16.0;
FIconDef.PropAngle          := 0;
UpdateTextRightMargin;
SyncText;
End;

Procedure TNeoComboBox.UpdateTextRightMargin;
Begin
TextRightMargins(FDropDownIconRightMargin + FDropDownIconSize + 8);
End;

Destructor TNeoComboBox.Destroy;
Begin
If FDropDownIconAniID <> 0 Then
   TNeoAnimator.FreeAnimation(FDropDownIconAniID);
TouchManager.Unsubscribe(Self);
FItems.Free;
FItemIconDef.Free;
FIconDef.Free;
Inherited Destroy;
End;

Procedure TNeoComboBox.SetItemIndex(Const aValue : Integer);
Begin
If FItemIndex <> aValue Then
   Begin
   FItemIndex := aValue;
   SyncText;
   ApplyTheme;
   If Assigned(FOnSelectionChanged) Then
      FOnSelectionChanged(Self);
   If Assigned(FOnSelectionChangedProc) Then
      FOnSelectionChangedProc(Self);
   End;
End;

Procedure TNeoComboBox.SetPlaceholder(Const aValue : String);
Begin
FPlaceholderLoc.SetNeutral(aValue);
SyncText;
End;

Procedure TNeoComboBox.SyncText;
Var
   LItem : TNeoComboBoxItem;
Begin
FLastLangVer := NeoLang.Version;
If (FItemIndex >= 0) And (FItemIndex < FItems.Count) Then
   Begin
   LItem := FItems[FItemIndex];
   Caption(LItem.Text);
   If LItem.IconName <> '' Then
      Inherited TextLeftMargins(FUserTextLeftMargin + FPopUpItemIconSize + 8)
   Else
      Inherited TextLeftMargins(FUserTextLeftMargin);
   End
Else
   Begin
   PropTextSettings.SetTextLoc(FPlaceholderLoc);
   Inherited TextLeftMargins(FUserTextLeftMargin);
   End;
End;

Function TNeoComboBox.TouchControl : TNeoTouchControl;
Begin
Result := TNeoTouchControl.tcClick;
End;

Procedure TNeoComboBox.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
Begin
Case aType Of
   TNeoTouchType.ttDown:
      Begin
      FIsDown   := True;
      ApplyTheme;
      FDownTime := TThread.GetTickCount;
      FLastX    := aX;
      FLastY    := aY;
      End;
   TNeoTouchType.ttUp:
      Begin
      If FIsDown Then
         Begin
         FIsDown := False;
         ApplyTheme;
         If TThread.GetTickCount - FDownTime < 600 Then
            OpenPopUp;
         End;
      End;
   TNeoTouchType.ttCancel:
      Begin
      FIsDown := False;
      ApplyTheme;
      End;
   End;
End;

Function TNeoComboBox.RequiresBuffer : Boolean;
Begin
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Exit(False);
Result := Inherited RequiresBuffer;
End;

Function TNeoComboBox.PaintNeumorphismBackground(Const aCanvas : ISkCanvas) : Boolean;
Var
   LRect    : TRectF;
   LRad     : Single;
   LStrokeW : Single;
Begin
Result := False;
If Not FUseTheme Then Exit;
If (PropWidth <= 2) Or (PropHeight <= 2) Then Exit(True);

LRect := RectF(0, 0, PropWidth, PropHeight);
LRad  := Max(Max(FBgRadiusTL, FBgRadiusTR), Max(FBgRadiusBR, FBgRadiusBL));
If LRad <= 0 Then
   LRad := 10.0;

If FIsDown Or FIsExpanded Then
   LStrokeW := 3.0
Else
   LStrokeW := 2.4;

TNeoNeu.DrawRaisedOutline(aCanvas, LRect, LRad, LStrokeW, TNeoNeuDepth.ndNormal);
Result := True;
End;

Procedure TNeoComboBox.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LIconRect     : TRectF;
   LIconSize     : Single;
   LItemSelected : TNeoComboBoxItem;
   LItemIconPath : ISkPath;
   LAsset        : ISkPath;
   LShader       : ISkShader;
   LIconClr      : TAlphaColor;
Begin
Inherited PaintForeground(aCanvas);

LItemSelected := GetSelected;
If (LItemSelected <> Nil) And (LItemSelected.IconName <> '') Then
   Begin
   LItemIconPath := TNeoCoreIcon.GetIconPath(LItemSelected.IconName);
   If LItemIconPath <> Nil Then
      Begin
      LIconSize := FPopUpItemIconSize;
      LIconRect := RectF(FUserTextLeftMargin, (PropHeight - LIconSize) / 2, FUserTextLeftMargin + LIconSize, (PropHeight + LIconSize) / 2);
      FItemIconDef.PropName := LItemSelected.IconName;
      If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And FUseTheme Then
         Begin
         LAsset := TNeoCoreIcon.GetAsset(FItemIconDef, LIconRect, LItemIconPath);
         If LAsset <> Nil Then
            Begin
            LShader  := Nil;
            LIconClr := TNeoNeu.ActiveTokens.IconGradStart;
            If NeoTheme.Neumorphism.IconStyle = TNeoNeuIconStyle.nisEngraved Then
               LShader := TNeoNeu.MakeEngravedIconShader(LAsset.Bounds, FIsDown Or FIsExpanded)
            Else If FIsDown Or FIsExpanded Then
               LIconClr := TNeoNeu.ActiveAccentColor;
            TNeoCoreIcon.DrawIconPath(aCanvas, LAsset, LIconClr, PropOpacity,
               FItemIconDef.PropThickness, FItemIconDef.PropStrokeColor, LShader);
            End;
         End
      Else
         Begin
         If FPopUpItemIconColorSelected <> TAlphaColors.Null Then
            FItemIconDef.PropColor := FPopUpItemIconColorSelected
         Else If FPopUpItemIconColor <> TAlphaColors.Null Then
            FItemIconDef.PropColor := FPopUpItemIconColor
         Else
            FItemIconDef.PropColor := FIconDef.PropColor;
         TNeoCoreIcon.DrawIcon(aCanvas, FItemIconDef, LIconRect, LItemIconPath, PropOpacity);
         End;
      End;
   End;

If FIconPath <> Nil Then
   Begin
   LIconSize := FDropDownIconSize;
   LIconRect := RectF(PropWidth - LIconSize - FDropDownIconRightMargin, (PropHeight - LIconSize) / 2, PropWidth - FDropDownIconRightMargin, (PropHeight + LIconSize) / 2);
   If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And FUseTheme Then
      Begin
      LAsset := TNeoCoreIcon.GetAsset(FIconDef, LIconRect, FIconPath);
      If LAsset <> Nil Then
         Begin
         LShader  := Nil;
         LIconClr := TNeoNeu.ActiveTokens.IconGradStart;
         If NeoTheme.Neumorphism.IconStyle = TNeoNeuIconStyle.nisEngraved Then
            LShader := TNeoNeu.MakeEngravedIconShader(LAsset.Bounds, FIsDown Or FIsExpanded)
         Else If FIsDown Or FIsExpanded Then
            LIconClr := TNeoNeu.ActiveAccentColor;
         TNeoCoreIcon.DrawIconPath(aCanvas, LAsset, LIconClr, PropOpacity,
            FIconDef.PropThickness, FIconDef.PropStrokeColor, LShader);
         End;
      End
   Else
      TNeoCoreIcon.DrawIcon(aCanvas, FIconDef, LIconRect, FIconPath, PropOpacity);
   End;
End;

Procedure TNeoComboBox.ApplyThemeColors;
Var
   LEdits : TNeoEditsCatalog;
   LState : TNeoEditVisualState;
Begin
Inherited ApplyThemeColors;
LEdits := NeoTheme.ActiveRole(FRole).Edits;
If Not PropEnabled Then
   LState := LEdits.Disabled
Else If FIsDown Then
   LState := LEdits.Focused
Else
   LState := LEdits.Unfocused;

If Not FLockFill Then
   FBgColor := LState.Background.Color;

If Not FLockBorderColor Then
   FBdColor := LState.Background.BorderColor;

If Not FLockBorderWidth Then
   Begin
   If LState.Background.Thickness > 0 Then
      FBdWidth := LState.Background.Thickness
   Else If FBdColor <> TAlphaColors.Null Then
      FBdWidth := IfThen(FIsDown, 2.0, 1.0);

   If (FBdWidth > 0) And (FBdColor <> TAlphaColors.Null) Then
      FBdStyle := TBrushKind.Solid
   Else
      FBdStyle := TBrushKind.None;
   End;

{ O raio do Edit fica em Edits.Radius, não no fundo de cada estado. }
If (Not FLockRadius) And (LEdits.Radius > 0) Then
   Radius(LEdits.Radius);

If LEdits.Font.FontFamily <> '' Then
   PropTextSettings.ApplyThemeFont(LEdits.Font)
Else
   PropTextSettings.ApplyThemeFont(NeoTheme.ActiveRole(FRole).Typography.Body);

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   If FItemIndex < 0 Then
      PropTextSettings.FontColor(TNeoNeu.ActiveTokens.TextMuted)
   Else
      PropTextSettings.FontColor(TNeoNeu.ActiveTokens.TextPrimary);
   End
Else
   Begin
   If FItemIndex < 0 Then
      PropTextSettings.FontColor(LState.PromptColor)
   Else
      PropTextSettings.FontColor(LState.TextColor);
   End;

FIconDef.PropColor := LState.Icon.Fill;
InvalidateControl;
End;

Function TNeoComboBox.ResolveRenderBgColor : TAlphaColor;
Begin
{ O texto pinta o painel da tipografia. Aqui o fundo visível é o do Edit. }
If FLockFill Or (Not FUseTheme) Then
   Exit(FBgColor);
Result := FBgColor;
End;

Function TNeoComboBox.Theme : TNeoThemeDefBuilder<TNeoComboBox>;
Begin
Result := TNeoThemeDefBuilder<TNeoComboBox>.Create(Self);
End;

Function TNeoComboBox.Theme(Const aName : String) : TNeoComboBox;
Begin
Result := TNeoComboBox(Inherited Theme(aName));
End;

Procedure TNeoComboBox.CopyThemeFrom(aSource : TNeoCoreShape);
Begin
Inherited;
End;

Function TNeoComboBox.ResolvePopUpItemHeight(Const aHasIcon : Boolean) : Single;
Begin
If FPopUpItemHeight > 0 Then
   Result := FPopUpItemHeight
Else If aHasIcon Then
   Result := Max(32, FPopUpItemIconSize * 2 + 8)
Else
   Result := 32;
End;

Function TNeoComboBox.CreatePopUpItemButton(
   Const aIndex : Integer;
   Const aItem  : TNeoComboBoxItem;
   Const aPopUp : TNeoPopUp;
   Const aIsLastInColumn : Boolean) : TNeoIconTextButton;
Var
   LRoleDef : TNeoRoleDefinition;
Begin
Result := TNeoIconTextButton.Create;
Result.Tag(aIndex);
Result.Align.Top;
Result.Height(ResolvePopUpItemHeight(aItem.IconName <> ''));
Result.Caption(aItem.Text);
Result.Margins(8, FPopUpItemSpacing, 8, IfThen(aIsLastInColumn, FPopUpItemSpacing, 0));

If aItem.IconName <> '' Then
   If FPopUpItemIconSize > 0 Then
      Result.Icon.Name(aItem.IconName).Size(FPopUpItemIconSize).Done
   Else If FPopUpItemIconMargins > 0 Then
      Result.Icon.Name(aItem.IconName).Size(1.0 - FPopUpItemIconMargins).Done
   Else
      Result.Icon.Name(aItem.IconName).Done;

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   If aIndex = FItemIndex Then
      Begin
      Result.UseTheme(True);
      Result.StayPressed(True).Pressed(True);
      End
   Else
      Begin
      Result.UseTheme(True);
      Result.Background.Color(TAlphaColors.Null).Done;
      Result.Text.Font.Color(TNeoNeu.ActiveTokens.TextPrimary).Done.Done;
      End;
   End
Else
   Begin
   Result.UseThemeColors(False);
   LRoleDef := NeoTheme.ActiveRole(FPopUpRole);

   If aIndex = FItemIndex Then
      Begin
      Result.Background.Color(LRoleDef.Panels.Secondary.Background.Color).Done;
      Result.Text.Font.Color(LRoleDef.Typography.Body.Color).Done.Done;
      If FPopUpItemIconColorSelected <> TAlphaColors.Null Then
         Result.Icon.Color(FPopUpItemIconColorSelected).Done
      Else
         Result.Icon.Color(NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color).Done;
      End
   Else
      Begin
      Result.Background.Color(TAlphaColors.Null).Done;
      Result.Text.Font.Color(LRoleDef.Typography.Body.Color).Done.Done;
      If FPopUpItemIconColor <> TAlphaColors.Null Then
         Result.Icon.Color(FPopUpItemIconColor).Done
      Else
         Result.Icon.Color(LRoleDef.Icons.Standard.Fill).Done;
      End;
   End;

Result.PropOnClickProc :=
   Procedure(Sender : TObject)
   Begin
   Self.SetItemIndex(TNeoIconTextButton(Sender).Tag);
   AnimateDropDownIcon(False);
   aPopUp.Hide;
   End;
End;

Procedure TNeoComboBox.AnimateDropDownIcon(Const aExpanded : Boolean);
Var
   LTarget : Single;
Begin
FIsExpanded := aExpanded;
InvalidateVisual;
If FDropDownIconAniID <> 0 Then
   TNeoAnimator.FreeAnimation(FDropDownIconAniID);
LTarget := IfThen(aExpanded, 180, 0);
If Abs(LTarget - FIconDef.PropAngle) < 0.001 Then
   Exit;
FDropDownIconAniID := TNeoAnimator.Setup
   .StartFrom(FIconDef.PropAngle)
   .FinishAt(LTarget)
   .Duration(0.25)
   .Interpolation.Cubic
   .AnimateFloat(
      Procedure(aID : Integer; aValue : Single)
      Begin
      FIconDef.PropAngle := aValue;
      Invalidate(Self);
      End)
   .OnFinish(
      Procedure
      Begin
      FDropDownIconAniID := 0;
      End)
   .Start;
End;

Procedure TNeoComboBox.OpenPopUp;
Var
   LPopUp      : TNeoPopUp;
   LAnchorRect : TRectF;
   LContainer  : TNeoCoreControl;
   Li          : Integer;
   LItem       : TNeoComboBoxItem;
   LBtn        : TNeoIconTextButton;
   LHost       : TNeoLayout;
   LCols       : TArray<TNeoLayout>;
   LColCount   : Integer;
   LRows       : Integer;
   LColIndex   : Integer;
   LColWidth   : Single;
   LPanelWidth : Single;
   LLastInCol  : Boolean;
   LItemH      : Single;
   LColH       : Single;
   LHasIcon    : Boolean;
   LScroll     : TNeoScroll;
   LScreenH    : Single;
   LMaxAllowed : Single;
   LMaxH       : Single;
   LTargetH    : Single;
Begin
If FItems.Count = 0 Then Exit;

LBtn   := Nil;
LPopUp := TNeoPopUp.Create;
LPopUp.FreeOnHide(True);
LPopUp.SetRole(FPopUpRole);
LPopUp.SetPanelKind(FPopUpPanel);
LPopUp.OnClick(
   Procedure
   Begin
   AnimateDropDownIcon(False);
   LPopUp.Hide;
   End);

LPopUp.PropEntrance       := FPopUpEntrance;
LPopUp.PropPosition       := FPopUpPosition;
LPopUp.PropScreenMargins  := FPopUpScreenMargins;

If FPopUpWidth > 0 Then
   LPanelWidth := FPopUpWidth
Else
   LPanelWidth := Max(200, PropWidth);
LPopUp.PropPanelWidth := LPanelWidth;

LPopUp.PropDimmerColor    := FPopUpDimmerColor;
LPopUp.PropDimmerOpacity  := FPopUpDimmerOpacity;
LPopUp.PropDimmerFade     := FPopUpDimmerFade;
LPopUp.PropCornerRadiusTL := FPopUpCornerRadiusTL;
LPopUp.PropCornerRadiusTR := FPopUpCornerRadiusTR;
LPopUp.PropCornerRadiusBR := FPopUpCornerRadiusBR;
LPopUp.PropCornerRadiusBL := FPopUpCornerRadiusBL;

LColCount := Max(1, FPopUpColumns);
If LColCount > FItems.Count Then
   LColCount := FItems.Count;

LRows := (FItems.Count + LColCount - 1) Div LColCount;

LHasIcon := False;
For Li := 0 To FItems.Count - 1 Do
   If FItems[Li].IconName <> '' Then
      Begin
      LHasIcon := True;
      Break;
      End;
LItemH := ResolvePopUpItemHeight(LHasIcon);

{ Altura total necessária para comportar todas as linhas }
LColH := (LRows * (LItemH + FPopUpItemSpacing)) + FPopUpItemSpacing;
If LColH < LItemH Then
   LColH := LItemH;

{ Obtém o limite vertical da tela/container }
LContainer := TNeoFrameManager.Current.MainContainer;
If LContainer <> Nil Then
   LScreenH := LContainer.PropHeight
Else
   LScreenH := 600;

LMaxAllowed := LScreenH - Max(32, FPopUpScreenMargins * 2);
If (FPopUpMaxHeight > 0) And (FPopUpMaxHeight < LMaxAllowed) Then
   LMaxH := FPopUpMaxHeight
Else
   LMaxH := LMaxAllowed;

{ Altura dinâmica: encolhe quando couber, trava no máximo com scroll quando exceder }
LTargetH := Min(LColH, LMaxH);

{ Container de rolagem vertical }
LScroll := Widget.Layout.Scroll;
LScroll
   .ScrollVertical
   .Align.Top
   .Width(LPanelWidth)
   .Height(LTargetH);

If LColCount <= 1 Then
   Begin
   For Li := 0 To FItems.Count - 1 Do
      Begin
      LItem := FItems[Li];
      LBtn  := CreatePopUpItemButton(Li, LItem, LPopUp, Li = FItems.Count - 1);
      LScroll.Child(LBtn);
      End;
   End
Else
   Begin
   LColWidth := LPanelWidth / LColCount;
   If LColWidth < 1 Then
      LColWidth := 1;

   LHost := TNeoLayout.Create;
   LHost.UseTheme(False);
   LHost.Bg(0);
   LHost.Align.Top;
   LHost.Width(LPanelWidth);
   LHost.Height(LColH);

   SetLength(LCols, LColCount);
   For LColIndex := 0 To LColCount - 1 Do
      Begin
      LCols[LColIndex] := TNeoLayout.Create;
      LCols[LColIndex].UseTheme(False);
      LCols[LColIndex].Bg(0);
      LCols[LColIndex].Align.Left;
      LCols[LColIndex].Width(LColWidth);
      LCols[LColIndex].Height(LColH);
      LHost.Child(LCols[LColIndex]);
      End;

   For Li := 0 To FItems.Count - 1 Do
      Begin
      LItem := FItems[Li];
      LColIndex := Li Div LRows;
      If LColIndex >= LColCount Then
         LColIndex := LColCount - 1;
      LLastInCol := (Li = FItems.Count - 1) Or
                    (((Li + 1) Div LRows) <> (Li Div LRows));
      LBtn := CreatePopUpItemButton(Li, LItem, LPopUp, LLastInCol);
      LCols[LColIndex].Child(LBtn);
      End;

   LScroll.Child(LHost);
   End;

LPopUp.AddContent(LScroll);

If LContainer <> Nil Then
   LAnchorRect := GetAbsoluteRectIn(LContainer)
Else
   LAnchorRect := GetAbsoluteRect;
AnimateDropDownIcon(True);
LPopUp.ShowAt(LAnchorRect.Left, LAnchorRect.Bottom);
End;

Function TNeoComboBox.AddItem : TNeoComboBoxItemBuilder;
Begin
Result := TNeoComboBoxItemBuilder.Create(Self);
End;

Function TNeoComboBox.AddItem(Const aText : String) : TNeoComboBox;
Begin
FItems.Add(TNeoComboBoxItem.Create(aText));
SyncText;
Result := Self;
End;

Function TNeoComboBox.AddItem(Const aText : String; aDataObject : TObject) : TNeoComboBox;
Begin
FItems.Add(TNeoComboBoxItem.Create(aText, aDataObject));
SyncText;
Result := Self;
End;

Function TNeoComboBox.AddItem(Const aIconName, aText : String; aDataObject : TObject) : TNeoComboBox;
Begin
FItems.Add(TNeoComboBoxItem.Create(aIconName, aText, aDataObject));
SyncText;
Result := Self;
End;

Function TNeoComboBox.AddItems(Const aTexts : TArray<String>) : TNeoComboBox;
Var
   LText : String;
Begin
For LText In aTexts Do
   FItems.Add(TNeoComboBoxItem.Create(LText));
SyncText;
Result := Self;
End;

Function TNeoComboBox.AddItems(Const aItems : TArray<TNeoComboBoxItem>) : TNeoComboBox;
Var
   LItem : TNeoComboBoxItem;
Begin
For LItem In aItems Do
   FItems.Add(LItem);
SyncText;
Result := Self;
End;

Function TNeoComboBox.ClearItems : TNeoComboBox;
Begin
FItems.Clear;
FItemIndex := -1;
SyncText;
Result := Self;
End;

Function TNeoComboBox.ItemIndex(Const aValue : Integer) : TNeoComboBox;
Begin
SetItemIndex(aValue);
Result := Self;
End;

Function TNeoComboBox.GetItemIndex : Integer;
Begin
Result := FItemIndex;
End;

Function TNeoComboBox.GetSelected : TNeoComboBoxItem;
Begin
If (FItemIndex >= 0) And (FItemIndex < FItems.Count) Then
   Result := FItems[FItemIndex]
Else
   Result := Nil;
End;

Function TNeoComboBox.Placeholder(Const aValue : String) : TNeoComboBox;
Begin
SetPlaceholder(aValue);
Result := Self;
End;

Function TNeoComboBox.Placeholder(Const aLang : TNeoLang; Const aValue : String) : TNeoComboBox;
Begin
FPlaceholderLoc.SetLang(aLang, aValue);
SyncText;
Result := Self;
End;

Function TNeoComboBox.Placeholder(Const aItems : Array Of TNeoLangText) : TNeoComboBox;
Begin
FPlaceholderLoc.SetMany(aItems);
SyncText;
Result := Self;
End;

Function TNeoComboBox.OnSelectionChanged(aEvent : TNotifyEvent) : TNeoComboBox;
Begin
FOnSelectionChanged := aEvent;
Result := Self;
End;

Function TNeoComboBox.OnSelectionChanged(aEvent : TProc<TObject>) : TNeoComboBox;
Begin
FOnSelectionChangedProc := aEvent;
Result := Self;
End;

Function TNeoComboBox.Role : TNeoRoleBuilder<TNeoComboBox>;
Begin
Result := TNeoRoleBuilder<TNeoComboBox>.Create(Self);
End;

Function TNeoComboBox.Panel : TNeoPanelKindBuilder<TNeoComboBox>;
Begin
Result := TNeoPanelKindBuilder<TNeoComboBox>.Create(Self);
End;

Function TNeoComboBox.PopUpPresentation : TNeoComboBoxPopUpPresentationBuilder;
Begin
Result := TNeoComboBoxPopUpPresentationBuilder.Create(Self);
End;

Function TNeoComboBox.PopUp : TNeoComboBoxPopUpPresentationBuilder;
Begin
Result := PopUpPresentation;
End;

Function TNeoComboBox.DropDownIcon : TNeoComboBoxDropDownIconBuilder;
Begin
Result := TNeoComboBoxDropDownIconBuilder.Create(Self);
End;

Function TNeoComboBox.ItemIcon : TNeoComboBoxItemIconBuilder;
Begin
Result := TNeoComboBoxItemIconBuilder.Create(Self);
End;

Function TNeoComboBox.ItemHeight(Const aValue : Single) : TNeoComboBox;
Begin
FPopUpItemHeight := aValue;
Result := Self;
End;

Function TNeoComboBox.ItemSpacing(Const aValue : Single) : TNeoComboBox;
Begin
FPopUpItemSpacing := aValue;
Result := Self;
End;

Function TNeoComboBox.Columns(Const aValue : Integer) : TNeoComboBox;
Begin
FPopUpColumns := Max(1, aValue);
Result := Self;
End;

Function TNeoComboBox.PopUpMaxHeight(Const aValue : Single) : TNeoComboBox;
Begin
FPopUpMaxHeight := aValue;
Result := Self;
End;

Function TNeoComboBox.TextLeftMargins(Const aValue : Single) : TNeoComboBox;
Begin
FUserTextLeftMargin := aValue;
Inherited TextLeftMargins(aValue);
Result := Self;
End;

{ ============================================================================ }
{ TNeoComboBoxPopUpRoleBuilder }
{ ============================================================================ }

Constructor TNeoComboBoxPopUpRoleBuilder.Create(aBuilder : TNeoComboBoxPopUpPresentationBuilder);
Begin
Inherited Create;
FBuilder := aBuilder;
End;

Function TNeoComboBoxPopUpRoleBuilder.Primary : TNeoComboBoxPopUpPresentationBuilder;
Begin
FBuilder.FComboBox.FPopUpRole  := TNeoRole.nrPrimary;
FBuilder.FComboBox.FPopUpPanel := TNeoPanelKind.Primary;
Result := FBuilder;
Free;
End;

Function TNeoComboBoxPopUpRoleBuilder.Secondary : TNeoComboBoxPopUpPresentationBuilder;
Begin
FBuilder.FComboBox.FPopUpRole  := TNeoRole.nrSecondary;
FBuilder.FComboBox.FPopUpPanel := TNeoPanelKind.Primary;
Result := FBuilder;
Free;
End;

Function TNeoComboBoxPopUpRoleBuilder.Accent : TNeoComboBoxPopUpPresentationBuilder;
Begin
FBuilder.FComboBox.FPopUpRole  := TNeoRole.nrAccent;
FBuilder.FComboBox.FPopUpPanel := TNeoPanelKind.Primary;
Result := FBuilder;
Free;
End;

Function TNeoComboBoxPopUpRoleBuilder.Main : TNeoComboBoxPopUpPresentationBuilder;
Begin
FBuilder.FComboBox.FPopUpRole  := TNeoRole.nrMain;
FBuilder.FComboBox.FPopUpPanel := TNeoPanelKind.Primary;
Result := FBuilder;
Free;
End;

{ ============================================================================ }
{ TNeoComboBoxPopUpPanelBuilder }
{ ============================================================================ }

Constructor TNeoComboBoxPopUpPanelBuilder.Create(aBuilder : TNeoComboBoxPopUpPresentationBuilder);
Begin
Inherited Create;
FBuilder := aBuilder;
End;

Function TNeoComboBoxPopUpPanelBuilder.Main : TNeoComboBoxPopUpPresentationBuilder;
Begin
FBuilder.FComboBox.FPopUpPanel := TNeoPanelKind.Main;
Result := FBuilder;
Free;
End;

Function TNeoComboBoxPopUpPanelBuilder.Primary : TNeoComboBoxPopUpPresentationBuilder;
Begin
FBuilder.FComboBox.FPopUpPanel := TNeoPanelKind.Primary;
Result := FBuilder;
Free;
End;

Function TNeoComboBoxPopUpPanelBuilder.Secondary : TNeoComboBoxPopUpPresentationBuilder;
Begin
FBuilder.FComboBox.FPopUpPanel := TNeoPanelKind.Secondary;
Result := FBuilder;
Free;
End;

Function TNeoComboBoxPopUpPanelBuilder.Accent : TNeoComboBoxPopUpPresentationBuilder;
Begin
FBuilder.FComboBox.FPopUpPanel := TNeoPanelKind.Accent;
Result := FBuilder;
Free;
End;

{ ============================================================================ }
{ TNeoComboBoxPopUpPresentationBuilder }
{ ============================================================================ }

Constructor TNeoComboBoxPopUpPresentationBuilder.Create(aComboBox : TNeoComboBox);
Begin
Inherited Create;
FComboBox := aComboBox;
End;

Function TNeoComboBoxPopUpPresentationBuilder.Role : TNeoComboBoxPopUpRoleBuilder;
Begin
Result := TNeoComboBoxPopUpRoleBuilder.Create(Self);
End;

Function TNeoComboBoxPopUpPresentationBuilder.Panel : TNeoComboBoxPopUpPanelBuilder;
Begin
Result := TNeoComboBoxPopUpPanelBuilder.Create(Self);
End;

Function TNeoComboBoxPopUpPresentationBuilder.Context : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpEntrance := TNeoPopUpEntrance.Context;
FComboBox.FPopUpPosition := TNeoPopUpPosition.Center;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.SlideTop : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpEntrance := TNeoPopUpEntrance.SlideTop;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.SlideBottom : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpEntrance := TNeoPopUpEntrance.SlideBottom;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.SlideLeft : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpEntrance := TNeoPopUpEntrance.SlideLeft;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.SlideRight : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpEntrance := TNeoPopUpEntrance.SlideRight;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.Fade : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpEntrance := TNeoPopUpEntrance.Fade;
FComboBox.FPopUpPosition := TNeoPopUpPosition.Sticky;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.Center : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpPosition := TNeoPopUpPosition.Center;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.Sticky : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpPosition := TNeoPopUpPosition.Sticky;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.ScreenMargins(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpScreenMargins := aValue;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.Width(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpWidth := aValue;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.DimmerColor(Const aColor : TAlphaColor; Const aOpacity : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpDimmerColor   := aColor;
FComboBox.FPopUpDimmerOpacity := aOpacity;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.DimmerFade(Const aValue : Boolean) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpDimmerFade := aValue;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpCornerRadiusTL := aTL;
FComboBox.FPopUpCornerRadiusTR := aTR;
FComboBox.FPopUpCornerRadiusBR := aBR;
FComboBox.FPopUpCornerRadiusBL := aBL;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.Radius(Const aRadius : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpCornerRadiusTL := aRadius;
FComboBox.FPopUpCornerRadiusTR := aRadius;
FComboBox.FPopUpCornerRadiusBR := aRadius;
FComboBox.FPopUpCornerRadiusBL := aRadius;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.IconColor(Const aColor : TAlphaColor) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpItemIconColor := aColor;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.IconColorSelected(Const aColor : TAlphaColor) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpItemIconColorSelected := aColor;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.IconMargins(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpItemIconMargins := aValue;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.IconSize(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpItemIconSize := aValue;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.ItemHeight(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpItemHeight := aValue;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.ItemSpacing(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpItemSpacing := aValue;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.Columns(Const aValue : Integer) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpColumns := Max(1, aValue);
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.MaxHeight(Const aValue : Single) : TNeoComboBoxPopUpPresentationBuilder;
Begin
FComboBox.FPopUpMaxHeight := aValue;
Result := Self;
End;

Function TNeoComboBoxPopUpPresentationBuilder.Done : TNeoComboBox;
Begin
Result := FComboBox;
Free;
End;

{ ============================================================================ }
{ TNeoComboBoxItemBuilder }
{ ============================================================================ }

Constructor TNeoComboBoxItemBuilder.Create(aComboBox : TNeoComboBox);
Begin
Inherited Create;
FComboBox   := aComboBox;
FIconName   := '';
FText       := '';
FDataObject := Nil;
End;

Function TNeoComboBoxItemBuilder.IconName(Const aValue : String) : TNeoComboBoxItemBuilder;
Begin
FIconName := aValue;
Result    := Self;
End;

Function TNeoComboBoxItemBuilder.Text(Const aValue : String) : TNeoComboBoxItemBuilder;
Begin
FText  := aValue;
Result := Self;
End;

Function TNeoComboBoxItemBuilder.ItemObject(aValue : TObject) : TNeoComboBoxItemBuilder;
Begin
FDataObject := aValue;
Result      := Self;
End;

Function TNeoComboBoxItemBuilder.Done : TNeoComboBox;
Begin
FComboBox.FItems.Add(TNeoComboBoxItem.Create(FIconName, FText, FDataObject));
FComboBox.SyncText;
Result := FComboBox;
Free;
End;

{ ============================================================================ }
{ TNeoComboBoxDropDownIconBuilder }
{ ============================================================================ }

Constructor TNeoComboBoxDropDownIconBuilder.Create(aComboBox : TNeoComboBox);
Begin
Inherited Create;
FComboBox := aComboBox;
End;

Function TNeoComboBoxDropDownIconBuilder.Color(Const aColor : TAlphaColor) : TNeoComboBoxDropDownIconBuilder;
Begin
FComboBox.FIconDef.PropColor := aColor;
FComboBox.Invalidate(FComboBox);
Result := Self;
End;

Function TNeoComboBoxDropDownIconBuilder.Size(Const aValue : Single) : TNeoComboBoxDropDownIconBuilder;
Begin
FComboBox.FDropDownIconSize := aValue;
FComboBox.UpdateTextRightMargin;
FComboBox.Invalidate(FComboBox);
Result := Self;
End;

Function TNeoComboBoxDropDownIconBuilder.Margin(Const aRight : Single) : TNeoComboBoxDropDownIconBuilder;
Begin
FComboBox.FDropDownIconRightMargin := aRight;
FComboBox.UpdateTextRightMargin;
FComboBox.Invalidate(FComboBox);
Result := Self;
End;

Function TNeoComboBoxDropDownIconBuilder.Done : TNeoComboBox;
Begin
Result := FComboBox;
Free;
End;

{ ============================================================================ }
{ TNeoComboBoxItemIconBuilder }
{ ============================================================================ }

Constructor TNeoComboBoxItemIconBuilder.Create(aComboBox : TNeoComboBox);
Begin
Inherited Create;
FComboBox := aComboBox;
End;

Function TNeoComboBoxItemIconBuilder.Color(Const aColor : TAlphaColor) : TNeoComboBoxItemIconBuilder;
Begin
FComboBox.FPopUpItemIconColor := aColor;
FComboBox.Invalidate(FComboBox);
Result := Self;
End;

Function TNeoComboBoxItemIconBuilder.ColorSelected(Const aColor : TAlphaColor) : TNeoComboBoxItemIconBuilder;
Begin
FComboBox.FPopUpItemIconColorSelected := aColor;
FComboBox.Invalidate(FComboBox);
Result := Self;
End;

Function TNeoComboBoxItemIconBuilder.Size(Const aValue : Single) : TNeoComboBoxItemIconBuilder;
Begin
FComboBox.FPopUpItemIconSize := aValue;
FComboBox.SyncText;
FComboBox.Invalidate(FComboBox);
Result := Self;
End;

Function TNeoComboBoxItemIconBuilder.Margins(Const aValue : Single) : TNeoComboBoxItemIconBuilder;
Begin
FComboBox.FPopUpItemIconMargins := aValue;
Result := Self;
End;

Function TNeoComboBoxItemIconBuilder.Done : TNeoComboBox;
Begin
Result := FComboBox;
Free;
End;

End.
