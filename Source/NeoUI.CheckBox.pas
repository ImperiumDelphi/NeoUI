{*******************************************************************************
  NeoFMX - Framework para Deseolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.CheckBox;

interface

uses
   System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, System.Math,
   FMX.Types, FMX.Graphics, FMX.Controls, FMX.Effects, FMX.Utils, System.Math.Vectors,
   System.Skia, FMX.Skia,
   NeoUI.Ani,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.Theme,
   NeoUI.MotionScheme,
   NeoUI.PhysicalMotion,
   NeoUI.WidgetBase,
   NeoUI.Objects,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CorePath,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Style.Neumorphism;

Type

   TNeoCheckBox = Class;

   { Configurador Visual de Cores e Estilos do Checkbox }
   TNeoChecksAppearance = Class(TObject)
      Private
         [Weak] FOwner      : TNeoCheckBox;
         FCheckType         : TNeoCheckButtonType;
         FCheckAlign        : TTextAlign;
         FCheckMargins      : TBounds;
         FCheckSize         : Single;
         FAutoExclusive     : Boolean;
         FRequireSelection  : Boolean;
         FColorChecked      : TAlphaColor;
         FColorUnchecked    : TAlphaColor;
         FColorThumb        : TAlphaColor;
         FLockChecked       : Boolean;
         FLockUnchecked     : Boolean;
         FLockThumb         : Boolean;
         FLockSlider        : Boolean;
         FIconDef           : TNeoIconDefinitions;
         FPillTextOn        : String;
         FPillTextOff       : String;
         FSliderFillColor   : TAlphaColor;
         FCheckOnly         : Boolean;
         Procedure OnCheckMarginsChanged(Sender : TObject);
         Procedure OnIconDefChanged(Sender : TObject);
         Procedure DoChange;
         Procedure SetCheckType(Const Value : TNeoCheckButtonType);
         Procedure SetCheckAlign(Const Value : TTextAlign);
      Public
         Constructor Create(AOwner: TNeoCheckBox);
         Destructor Destroy; Override;
         Function Assign(Source : TNeoChecksAppearance): TNeoChecksAppearance;
         Function Done: TNeoCheckBox;

         Function CheckMargins      (Const Value : Single)                 : TNeoChecksAppearance; Overload;
         Function CheckMargins      (ALeft, ATop, ARight, ABottom: Single) : TNeoChecksAppearance; Overload;
         Function CheckSize         (Const Value : Single)                 : TNeoChecksAppearance; Overload;
         Function AutoExclusive     (Const Value : Boolean = True)         : TNeoChecksAppearance; Overload;
         Function RequireSelection  (Const Value : Boolean = True)         : TNeoChecksAppearance; Overload;
         Function ColorChecked      (Const Value : TAlphaColor)            : TNeoChecksAppearance; Overload;
         Function ColorUnchecked    (Const Value : TAlphaColor)            : TNeoChecksAppearance; Overload;
         Function ColorThumb        (Const Value : TAlphaColor)            : TNeoChecksAppearance; Overload;
         Function IconDef           (Const Value : TNeoIconDefinitions)     : TNeoChecksAppearance; Overload;
         Function PillTextOn        (Const Value : String)                 : TNeoChecksAppearance; Overload;
         Function PillTextOff       (Const Value : String)                 : TNeoChecksAppearance; Overload;
         Function SliderFillColor   (Const Value : TAlphaColor)            : TNeoChecksAppearance; Overload;
         Function CheckOnly         (Const Value : Boolean = True)         : TNeoChecksAppearance; Overload;

         Function CheckType       : TNeoCheckButtonType;
         Function CheckAlign      : TTextAlign;
         Function CheckMargins    : TBounds;            Overload;
         Function CheckSize       : Single;             Overload;
         Function AutoExclusive   : Boolean;            Overload;
         Function RequireSelection: Boolean;           Overload;
         Function ColorChecked    : TAlphaColor;        Overload;
         Function ColorUnchecked  : TAlphaColor;        Overload;
         Function ColorThumb      : TAlphaColor;        Overload;
         Function IconDef         : TNeoIconDefinitions; Overload;
         Function PillTextOn      : String;             Overload;
         Function PillTextOff     : String;             Overload;
         Function SliderFillColor : TAlphaColor;        Overload;
         Function CheckOnly       : Boolean;            Overload;
      End;

   TNeoCheckBoxBackground = Class(TNeoRectangle)
      Private
         FType : TNeoCheckButtonType;
      Protected
      Public
         Function SetCheckType(Const Value : TNeoCheckButtonType) : TNeoCheckBoxBackground;
      End;

   TNeoCheckBoxSlider = Class(TNeoCorePath)
      Private
         FType       : TNeoCheckButtonType;
         FCheckWidth : Single;
         FCheckSize  : Single;
         FMasterPath : ISkPath;
      Protected
         Procedure BuildPath; Override;
      Public
         Function SetCheckWidth(Const Value : Single)             : TNeoCheckBoxSlider;
         Function SetCheckSize (Const Value : Single)             : TNeoCheckBoxSlider;
         Function SetCheckType (Const Value : TNeoCheckButtonType) : TNeoCheckBoxSlider;
         Property MasterPath   : ISkPath Read FMasterPath;
      End;

   { Componente Base CheckBox com Motor de Renderiza??o SkCanvas }
   [ComponentPlatformsAttribute(pidAllPlatforms)]
   INeoDSLCheckBox = interface
      ['{C0E10023-5A10-4E21-9B01-000000000023}']
      Function Appearance : TNeoChecksAppearance;
      Function Text(Const aValue: String) : TNeoCheckBox; Overload;
      Function Text(Const aLang : TNeoLang; Const aValue : String) : TNeoCheckBox; Overload;
      Function Text(Const aItems : Array Of TNeoLangText) : TNeoCheckBox; Overload;
      Function Checked(Const aValue : Boolean = True) : TNeoCheckBox;
      Function Error(Const aValue : Boolean = True) : TNeoCheckBox;
      function AsCheck : TNeoCheckBox;
      function AsCheckBox : TNeoCheckBox;
      function AsCheckCircle : TNeoCheckBox;
      function AsDot : TNeoCheckBox;
      function AsIcon : TNeoCheckBox;
      function AsPill : TNeoCheckBox;
      function AsRadioButton : TNeoCheckBox;
      function AsSwitch : TNeoCheckBox;
      function AsSwitchSquare : TNeoCheckBox;
      function AsTrack : TNeoCheckBox;
      function AsTrackSquare : TNeoCheckBox;
      function AlignLeading : TNeoCheckBox;
      function AlignCenter : TNeoCheckBox;
      function AlignTrailing : TNeoCheckBox;
   End;

   TNeoCheckBox = Class(TNeoClickableWidget, INeoPhysicalMotionListener, INeoDSLCheckBox)
      Private
         FAppearance      : TNeoChecksAppearance;
         FTextSettings    : TNeoTextDefinitions;
         FTextPara        : ISkParagraph;
         FTextKey         : String;
         FCheckBack       : TNeoCheckBoxBackground;
         FCheckSlider     : TNeoCheckBoxSlider;
         FChecked         : Boolean;
         FError           : Boolean;
         FReadOnly        : Boolean;
         FThumbPos        : Single;
         FOpacityVal      : Single;
         FSpringEngine    : INeoPhysicalMotion; // Motor MD3 Acoplado + RefCount
         FIsEngineSetup   : Boolean;
         FOnChange        : TNotifyEvent;
         FOnChangeProc    : TProc<TObject>;
         FColorChecked    : TAlphaColor;
         FColorUnchecked  : TAlphaColor;
         FColorThumb      : TAlphaColor;
         FSliderFillColor : TAlphaColor;
         FCheckWidth      : Single;
         FCheckSize       : Single;
         FCheckRect       : TRectF;
         FNeuPaint        : ISkPaint;
         Procedure DrawNeuCheckMark(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aProgress : Single; Const aShowGhost : Boolean = False);
         Procedure PaintNeumorphismCheck(Const aCanvas : ISkCanvas);
         Procedure SetChecked(Const Value : Boolean);
         Procedure SetThumbPos(Const Value : Single);
         Procedure SetOpacityVal(Const Value : Single);
         Procedure OnAppearanceChanged(Sender : TObject);
         Procedure OnSpringPhysicsChanged(const aValue: Single);
         Procedure OnSpringPhysicsStopped;
         Procedure SwitchAnimations(aIsChecked: Boolean);
      Protected
         Procedure SetTextSettings(Const Value : TNeoTextDefinitions); Virtual;
         Procedure DoChanged; Override;
         Procedure MouseDown (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
         Procedure DoClick(Const aX, aY : Single); Override;
         Procedure ApplyDefaultColors; Override;
         Procedure ApplyThemeColors; Override;
         Procedure Resize; Override;
         Procedure Uncheck;
         Procedure DefineChecks;
      Public
         Constructor Create; Override;
         Destructor Destroy; Override;
         Procedure PaintChildren(Const aCanvas : ISkCanvas); Override;
         Function  PaintsOwnChildren: Boolean; Override;
         Function Appearance   : TNeoChecksAppearance;
         Function TextSettings : TNeoTextDefBuilder<TNeoCheckBox>;
         Function Text(Const aValue: String) : TNeoCheckBox; Overload;
         Function Text(Const aLang : TNeoLang; Const aValue : String) : TNeoCheckBox; Overload;
         Function Text(Const aItems : Array Of TNeoLangText) : TNeoCheckBox; Overload;
         Function OnChange(Const aValue: TNotifyEvent)   : TNeoCheckBox; Overload;
         Function OnChange(Const aValue: TProc<TObject>) : TNeoCheckBox; Overload;
         Function Checked(Const aValue : Boolean = True) : TNeoCheckBox;
         Function Role : TNeoRoleBuilder<TNeoCheckBox>; Overload;
         Function Panel : TNeoPanelKindBuilder<TNeoCheckBox>;
         Function Error(Const aValue : Boolean = True) : TNeoCheckBox;
         function AsCheck                                : TNeoCheckBox;
         function AsCheckBox                             : TNeoCheckBox;
         function AsCheckCircle                          : TNeoCheckBox;
         function AsDot                                  : TNeoCheckBox;
         function AsIcon                                 : TNeoCheckBox;
         function AsPill                                 : TNeoCheckBox;
         function AsRadioButton                          : TNeoCheckBox;
         function AsSwitch                               : TNeoCheckBox;
         function AsSwitchSquare                         : TNeoCheckBox;
         function AsTrack                                : TNeoCheckBox;
         function AsTrackSquare                          : TNeoCheckBox;
         function AlignLeading                           : TNeoCheckBox;
         function AlignCenter                            : TNeoCheckBox;
         function AlignTrailing                          : TNeoCheckBox;
         Property ThumbPos          : Single Read FThumbPos   Write SetThumbPos stored False;
         Property OpacityVal        : Single Read FOpacityVal Write SetOpacityVal stored False;
         Property IsChecked  : Boolean             Read FChecked    Write SetChecked;
         Property ReadOnly   : Boolean             Read FReadOnly   Write FReadOnly;
      End;

implementation

{ TNeoChecksAppearance }

Constructor TNeoChecksAppearance.Create(AOwner: TNeoCheckBox);
Begin
Inherited Create;
FOwner                 := AOwner;
FCheckMargins          := TBounds.Create(TRectF.Empty);
FCheckMargins.OnChange := OnCheckMarginsChanged;
FCheckType             := TNeoCheckButtonType.ctCheck;
FCheckAlign            := TTextAlign.Leading;
FCheckSize             := 0; // Auto
FAutoExclusive         := False;
FRequireSelection      := False;
FColorChecked          := TAlphaColorRec.Dodgerblue;
FColorUnchecked        := TAlphaColorRec.Silver;
FColorThumb            := TAlphaColorRec.White;
FIconDef               := TNeoIconDefinitions.Create(Nil);
FIconDef.OnChanged     := OnIconDefChanged;
FIconDef
   .Name('Star')
   .Color(TAlphaColorRec.Dodgerblue);
FPillTextOn            := 'ON';
FPillTextOff           := 'OFF';
FSliderFillColor       := TAlphaColorRec.Dodgerblue;
End;

Destructor TNeoChecksAppearance.Destroy;
Begin
FreeAndNil(FCheckMargins);
FreeAndNil(FIconDef);
Inherited;
End;

Function TNeoChecksAppearance.Assign(Source : TNeoChecksAppearance): TNeoChecksAppearance;
Begin
FCheckType         := Source.FCheckType;
FCheckAlign        := Source.FCheckAlign;
FCheckMargins.Assign(Source.FCheckMargins);
FCheckSize         := Source.FCheckSize;
FAutoExclusive     := Source.FAutoExclusive;
FRequireSelection  := Source.FRequireSelection;
FColorChecked      := Source.FColorChecked;
FColorUnchecked    := Source.FColorUnchecked;
FColorThumb        := Source.FColorThumb;
FIconDef.Assign(Source.FIconDef);
FPillTextOn        := Source.FPillTextOn;
FPillTextOff       := Source.FPillTextOff;
FSliderFillColor   := Source.FSliderFillColor;
FCheckOnly         := Source.FCheckOnly;
DoChange;
Result := Self;
End;

Function TNeoChecksAppearance.Done: TNeoCheckBox;
Begin
Result := FOwner;
End;

Procedure TNeoChecksAppearance.DoChange;
Begin
If FOwner <> Nil Then
   Begin
   FOwner.DefineChecks;
   FOwner.DoChanged;
   End;
End;

Procedure TNeoChecksAppearance.SetCheckType(Const Value : TNeoCheckButtonType);
Begin
If FCheckType <> Value Then
   Begin
   FCheckType := Value;
   DoChange;
   End;
End;

Procedure TNeoChecksAppearance.SetCheckAlign(Const Value : TTextAlign);
Begin
If FCheckAlign <> Value Then
   Begin
   FCheckAlign := Value;
   DoChange;
   End;
End;

Function TNeoChecksAppearance.CheckMargins(Const Value : Single) : TNeoChecksAppearance; 
Begin
FCheckMargins.Rect := RectF(Value, Value, Value, Value);
Result := Self;
End;

Function TNeoChecksAppearance.CheckMargins(ALeft, ATop, ARight, ABottom: Single) : TNeoChecksAppearance; 
Begin
FCheckMargins.Rect := RectF(ALeft, ATop, ARight, ABottom);
Result := Self;
End;

Function TNeoChecksAppearance.CheckSize(Const Value : Single): TNeoChecksAppearance;
Begin
If FCheckSize <> Value Then
   Begin
   FCheckSize := Value;
   DoChange;
   End;
Result := Self;
End;

Function TNeoChecksAppearance.AutoExclusive(Const Value : Boolean): TNeoChecksAppearance;
Begin
If FAutoExclusive <> Value Then
   Begin
   FAutoExclusive := Value;
   DoChange;
   End;
Result := Self;
End;

Function TNeoChecksAppearance.RequireSelection(Const Value : Boolean): TNeoChecksAppearance;
Begin
If FRequireSelection <> Value Then
   Begin
   FRequireSelection := Value;
   DoChange;
   End;
Result := Self;
End;

Function TNeoChecksAppearance.ColorChecked(Const Value : TAlphaColor): TNeoChecksAppearance;
Begin
FLockChecked := True;
If FColorChecked <> Value Then
   Begin
   FColorChecked := Value;
   DoChange;
   End;
Result := Self;
End;

Function TNeoChecksAppearance.ColorUnchecked(Const Value : TAlphaColor): TNeoChecksAppearance;
Begin
FLockUnchecked := True;
If FColorUnchecked <> Value Then
   Begin
   FColorUnchecked := Value;
   DoChange;
   End;
Result := Self;
End;

Function TNeoChecksAppearance.ColorThumb(Const Value : TAlphaColor): TNeoChecksAppearance;
Begin
FLockThumb := True;
If FColorThumb <> Value Then
   Begin
   FColorThumb := Value;
   DoChange;
   End;
Result := Self;
End;

Function TNeoChecksAppearance.PillTextOn(Const Value : String): TNeoChecksAppearance;
Begin
If FPillTextOn <> Value Then
   Begin
   FPillTextOn := Value;
   DoChange;
   End;
Result := Self;
End;

Function TNeoChecksAppearance.PillTextOff(Const Value : String): TNeoChecksAppearance;
Begin
If FPillTextOff <> Value Then
   Begin
   FPillTextOff := Value;
   DoChange;
   End;
Result := Self;
End;

Function TNeoChecksAppearance.SliderFillColor(Const Value : TAlphaColor): TNeoChecksAppearance;
Begin
FLockSlider := True;
If FSliderFillColor <> Value Then
   Begin
   FSliderFillColor := Value;
   DoChange;
   End;
Result := Self;
End;

Procedure TNeoChecksAppearance.OnCheckMarginsChanged(Sender : TObject);
Begin
DoChange;
End;

Function TNeoChecksAppearance.IconDef(Const Value : TNeoIconDefinitions): TNeoChecksAppearance;
Begin
FIconDef.Assign(Value);
Result := Self;
End;

Procedure TNeoChecksAppearance.OnIconDefChanged(Sender : TObject);
Begin
DoChange;
End;

Function TNeoChecksAppearance.CheckOnly(Const Value : Boolean): TNeoChecksAppearance;
Begin
If FCheckOnly <> Value Then
   Begin
   FCheckOnly := Value;
   DoChange;
   End;
Result := Self;
End;

{ Getters TNeoChecksAppearance }
Function TNeoChecksAppearance.CheckType        : TNeoCheckButtonType; Begin Result := FCheckType; End;
Function TNeoChecksAppearance.CheckAlign       : TTextAlign;         Begin Result := FCheckAlign; End;
Function TNeoChecksAppearance.CheckMargins     : TBounds;            Begin Result := FCheckMargins; End;
Function TNeoChecksAppearance.CheckSize        : Single;             Begin Result := FCheckSize; End;
Function TNeoChecksAppearance.AutoExclusive    : Boolean;            Begin Result := FAutoExclusive; End;
Function TNeoChecksAppearance.RequireSelection : Boolean;            Begin Result := FRequireSelection; End;
Function TNeoChecksAppearance.ColorChecked     : TAlphaColor;        Begin Result := FColorChecked; End;
Function TNeoChecksAppearance.ColorUnchecked   : TAlphaColor;        Begin Result := FColorUnchecked; End;
Function TNeoChecksAppearance.ColorThumb       : TAlphaColor;        Begin Result := FColorThumb; End;
Function TNeoChecksAppearance.IconDef          : TNeoIconDefinitions; Begin Result := FIconDef; End;
Function TNeoChecksAppearance.PillTextOn       : String;             Begin Result := FPillTextOn; End;
Function TNeoChecksAppearance.PillTextOff      : String;             Begin Result := FPillTextOff; End;
Function TNeoChecksAppearance.SliderFillColor  : TAlphaColor;        Begin Result := FSliderFillColor; End;
Function TNeoChecksAppearance.CheckOnly        : Boolean;            Begin Result := FCheckOnly; End;

{ TNeoCheckBox }

Constructor TNeoCheckBox.Create;
Begin
Inherited Create;
FAppearance                 := TNeoChecksAppearance.Create(Self);
FTextSettings               := TNeoTextDefinitions.Create(Nil);
FTextSettings.PropVertAlign := TTextAlign.Center;
FTextSettings.OnChanged     := OnAppearanceChanged;
FTextSettings.PropFontColor := TAlphaColors.Black;
FTextSettings.PropFontSize  := 14;
FSpringEngine               := TNeoSpringMotion.Create(Self);
FCheckBack                  := TNeoCheckBoxBackground.Create;
FCheckSlider                := TNeoCheckBoxSlider    .Create;
FCheckBack
   .UseTheme(False)
   .HitTest(False);
FCheckSlider
   .UseTheme(False)
   .HitTest(False);
Child(FCheckBack.Child(FCheckSlider));
FChecked      := False;
FThumbPos     := 0;
FOpacityVal   := 0;
PropWidth     := 120;
PropHeight    := 32;
PropHitTest   := True;
UseThemeBackground(False);
UseThemeBorder(False);
UseThemeShadows(False);
FBgColor      := TAlphaColors.Null;
FBdStyle      := TBrushKind.None;
FBdWidth      := 0;
SetRole(TNeoRole.nrPrimary);
DefineChecks;
ApplyTheme;
End;

Procedure TNeoCheckBox.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
If FAppearance = Nil Then Exit;
FColorChecked    := FAppearance  .FColorChecked;
FColorUnchecked  := FAppearance  .FColorUnchecked;
FColorThumb      := FAppearance  .FColorThumb;
FSliderFillColor := FAppearance  .FSliderFillColor;
End;

Procedure TNeoCheckBox.ApplyThemeColors;
Var
   LRoleDef : TNeoRoleDefinition;
   LToggle  : TNeoToggleVisualSpec;
Begin
Inherited ApplyThemeColors;
If (FAppearance = Nil) Or (Not PropUseThemeColors) Then Exit;

LRoleDef := NeoTheme.ActiveRole(FRole);
LToggle  := LRoleDef.Bars.Toggle;

If FError Then
   Begin
   If Not FAppearance.FLockChecked Then
      FColorChecked := LRoleDef.Edits.Error.Background.Color;
   If Not FAppearance.FLockUnchecked Then
      FColorUnchecked := LRoleDef.Edits.Error.Background.BorderColor;
   End
Else
   Begin
   If Not FAppearance.FLockChecked Then
      Begin
      If LToggle.BoxColorChecked <> TAlphaColors.Null Then
         FColorChecked := LToggle.BoxColorChecked
      Else
         FColorChecked := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
      End;
   If Not FAppearance.FLockUnchecked Then
      Begin
      If LToggle.BoxColorUnchecked <> TAlphaColors.Null Then
         FColorUnchecked := LToggle.BoxColorUnchecked
      Else
         FColorUnchecked := LRoleDef.Panels.Primary.Background.BorderColor;
      End;
   End;

If Not FAppearance.FLockThumb Then
   Begin
   If LToggle.CheckMarkColor <> TAlphaColors.Null Then
      FColorThumb := LToggle.CheckMarkColor
   Else
      FColorThumb := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
   End;

If Not FAppearance.FLockSlider Then
   Begin
   If LToggle.BoxColorChecked <> TAlphaColors.Null Then
      FSliderFillColor := LToggle.BoxColorChecked
   Else
      FSliderFillColor := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
   End;

FTextSettings.ApplyThemeFont(LRoleDef.Typography.Body);
If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And (Not FTextSettings.PropThemeColorLocked) Then
   FTextSettings.PropFontColor := TNeoNeu.ActiveTokens.TextPrimary;

If Assigned(FCheckBack) And Assigned(FCheckSlider) Then
   Begin
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      FCheckBack.PropVisible := False
   Else
      Begin
      FCheckBack.PropVisible := True;
      If Appearance.CheckType = TNeoCheckButtonType.ctRadioButton Then
         FCheckBack.Background.None.Thickness(2).BorderColor(FColorChecked).Done;
      OnSpringPhysicsChanged(FThumbPos);
      End;
   End;

InvalidateControl;
End;

function TNeoCheckBox.AsCheck: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctCheck);
end;

function TNeoCheckBox.AsCheckBox: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctCheckBox);
end;

function TNeoCheckBox.AsCheckCircle: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctCheckCircle);
end;

function TNeoCheckBox.AsRadioButton: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctRadioButton);
end;

function TNeoCheckBox.AsSwitch: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctSwitch);
end;

function TNeoCheckBox.AsSwitchSquare: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctSwitchSquare);
end;

function TNeoCheckBox.AsTrack: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctTrack);
end;

function TNeoCheckBox.AsTrackSquare: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctTrackSquare);
end;

function TNeoCheckBox.AsDot: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctDot);
end;

function TNeoCheckBox.AsIcon: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctIcon);
end;

function TNeoCheckBox.AsPill: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckType(TNeoCheckButtonType.ctPill);
end;

function TNeoCheckBox.AlignLeading: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckAlign(TTextAlign.Leading);
end;

function TNeoCheckBox.AlignCenter: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckAlign(TTextAlign.Center);
end;

function TNeoCheckBox.AlignTrailing: TNeoCheckBox;
begin
Result := Self;
FAppearance.SetCheckAlign(TTextAlign.Trailing);
end;

Procedure TNeoCheckBox.DefineChecks;
Var
   LCheckWidth    : Single;
   LCheckSize     : Single;
   LBoxH          : Single;
   LVerticalCenter: Single;
   LOffsetY       : Single;
Begin
If Not Assigned(FCheckBack) Then Exit;

// 1. Determinar Tamanhos
If Appearance.CheckSize > 0 Then
   LCheckSize := Appearance.CheckSize
Else
   LCheckSize := Min(PropWidth, PropHeight) * 0.7;

Case Appearance.CheckType Of
   TNeoCheckButtonType.ctSwitch, TNeoCheckButtonType.ctSwitchSquare: LCheckWidth := LCheckSize * 1.8;
   TNeoCheckButtonType.ctTrack, TNeoCheckButtonType.ctTrackSquare:   LCheckWidth := LCheckSize * 2.0;
   TNeoCheckButtonType.ctPill:                   LCheckWidth := LCheckSize * 2.5;
Else
   LCheckWidth := LCheckSize;
   End;

FCheckWidth := LCheckWidth;
FCheckSize  := LCheckSize;

// 2. Determinar Posi??o (Rect) e Offset para Trilhas
LVerticalCenter := (PropHeight - LCheckSize) / 2;
LOffsetY        := 0;

If Appearance.CheckType In [TNeoCheckButtonType.ctTrack, TNeoCheckButtonType.ctTrackSquare] Then
   LOffsetY := LCheckSize / 3;

Case Appearance.CheckAlign Of
   TTextAlign.Leading  : FCheckRect := TRectF.Create(Appearance.CheckMargins.Left + 6, LVerticalCenter, Appearance.CheckMargins.Left + 6 + LCheckWidth, LVerticalCenter + LCheckSize);
   TTextAlign.Trailing : FCheckRect := TRectF.Create(PropWidth - LCheckWidth - Appearance.CheckMargins.Right - 6, LVerticalCenter, PropWidth - Appearance.CheckMargins.Right - 6, LVerticalCenter + LCheckSize);
   TTextAlign.Center   : FCheckRect := TRectF.Create((PropWidth - LCheckWidth) / 2, LVerticalCenter, (PropWidth - LCheckWidth) / 2 + LCheckWidth, LVerticalCenter + LCheckSize);
   End;

// 3. Configurar Background (Ajustado para Trilhas)
LBoxH := LCheckSize - (LOffsetY * 2);
FCheckBack
   .SetCheckType(Appearance.CheckType)
   .Background.BorderNone.Done
   .Pos (FCheckRect.Left, FCheckRect.Top + LOffsetY)
   .Size(LCheckWidth, LBoxH);

If Appearance.CheckType = TNeoCheckButtonType.ctRadioButton Then
   FCheckBack
      .Background.None.Thickness(2).BorderColor(FColorChecked).Done;

{ O raio usa a altura final da caixa. PropHeight, antes do Size, ainda é a altura anterior. }
If Appearance.CheckType In [
   TNeoCheckButtonType.ctRadioButton,
   TNeoCheckButtonType.ctSwitch,
   TNeoCheckButtonType.ctCheckCircle,
   TNeoCheckButtonType.ctDot,
   TNeoCheckButtonType.ctIcon,
   TNeoCheckButtonType.ctPill] Then
   FCheckBack.Background.Radius(LBoxH * 0.5).Done;


// 4. Configurar Slider usando os m?todos da classe
FCheckSlider
   .SetCheckWidth(FCheckWidth)
   .SetCheckSize (FCheckSize)
   .SetCheckType (Appearance.CheckType)
   .Background.None.Done
   .UseThemeBackground(False)
   .Size(FCheckSize, FCheckSize)
   .Align.None; // Permitir movimenta??o manual pelo OnSpringPhysicsChanged

// Ajuste Fixo de alinhamento para tipos que n?o deslizam
If Not (Appearance.CheckType In [TNeoCheckButtonType.ctSwitch, TNeoCheckButtonType.ctSwitchSquare, TNeoCheckButtonType.ctTrack, TNeoCheckButtonType.ctTrackSquare, TNeoCheckButtonType.ctPill]) Then
   Begin
   FCheckSlider.Align.Client.Pos(0, 0);
   End;

// Acionar anima??o inicial para refletir estado atual
OnSpringPhysicsChanged(FThumbPos);
End;

Destructor TNeoCheckBox.Destroy;
Begin
FAppearance.Free;
FTextSettings.Free;
FTextPara := Nil;
FNeuPaint := Nil;
FSpringEngine := Nil;
Inherited;
End;

Procedure TNeoCheckBox.OnAppearanceChanged(Sender : TObject);
Begin
DefineChecks;
Realign;
End;

Function TNeoCheckBox.PaintsOwnChildren: Boolean;
Begin
Result := False;
End;

procedure TNeoCheckBox.Resize;
begin
inherited;
DefineChecks;
end;

Function TNeoCheckBox.Appearance: TNeoChecksAppearance;
Begin
Result := FAppearance;
End;

Function TNeoCheckBox.TextSettings: TNeoTextDefBuilder<TNeoCheckBox>;
Begin
Result := TNeoTextDefBuilder<TNeoCheckBox>.Create(Self, FTextSettings);
End;

Function TNeoCheckBox.Text(Const aValue: String): TNeoCheckBox;
Begin
FTextSettings.PropText := aValue;
Result := Self;
End;

Function TNeoCheckBox.Text(Const aLang : TNeoLang; Const aValue : String) : TNeoCheckBox;
Begin
FTextSettings.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoCheckBox.Text(Const aItems : Array Of TNeoLangText) : TNeoCheckBox;
Begin
FTextSettings.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoCheckBox.OnChange(Const aValue: TNotifyEvent): TNeoCheckBox;
Begin
FOnChange := aValue;
Result := Self;
End;

Function TNeoCheckBox.OnChange(Const aValue: TProc<TObject>): TNeoCheckBox;
Begin
FOnChangeProc := aValue;
Result := Self;
End;

Function TNeoCheckBox.Role : TNeoRoleBuilder<TNeoCheckBox>;
Begin
Result := TNeoRoleBuilder<TNeoCheckBox>.Create(Self);
End;

Function TNeoCheckBox.Panel : TNeoPanelKindBuilder<TNeoCheckBox>;
Begin
UseThemeBackground(True);
UseThemeBorder(True);
UseThemeShadows(True);
Result := TNeoPanelKindBuilder<TNeoCheckBox>.Create(Self);
End;


Function TNeoCheckBox.Checked(Const aValue : Boolean) : TNeoCheckBox;
Begin
IsChecked := aValue;
Result    := Self;
End;

Function TNeoCheckBox.Error(Const aValue : Boolean) : TNeoCheckBox;
Begin
FError := aValue;
ApplyTheme;
Result := Self;
End;

Procedure TNeoCheckBox.SetTextSettings(Const Value : TNeoTextDefinitions);
Begin
FTextSettings.Assign(Value);
End;

Procedure TNeoCheckBox.DoChanged;
Begin
Inherited;
End;

Procedure TNeoCheckBox.SetThumbPos(Const Value : Single);
Begin
If FThumbPos <> Value Then
   Begin
   FThumbPos := Value;
   DoChanged;
   End;
End;

Procedure TNeoCheckBox.SetOpacityVal(Const Value : Single);
Begin
If FOpacityVal <> Value Then
   Begin
   FOpacityVal := Value;
   DoChanged;
   End;
End;

Procedure TNeoCheckBox.OnSpringPhysicsChanged(const aValue: Single);
Var
   LPathMeasure: ISkPathMeasure;
   LRect       : TRectF;
   LPathBuilder: ISkPathBuilder;
   LOffsetY    : Single;
Begin
FThumbPos   := aValue;
FOpacityVal := aValue;

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   InvalidateVisual;
   Exit;
   End;

If FCheckSlider.MasterPath = Nil Then Exit; // Seguran?a contra caminhos nulos
LOffsetY := 0;
If Appearance.CheckType In [TNeoCheckButtonType.ctTrack, TNeoCheckButtonType.ctTrackSquare] Then LOffsetY := FCheckSize / 3;

// 1. Atualizar Cores do Background (Exceto TNeoCheckButtonType.ctCheck)
If Appearance.CheckType in [TNeoCheckButtonType.ctCheck, TNeoCheckButtonType.ctRadioButton] Then
   FCheckBack.Bg(TAlphaColors.Null)
Else
   FCheckBack.Bg(TNeoColors.Blend(FColorChecked, FColorUnchecked, aValue));

// 2. Atualizar Geometria de Anima??o
Case Appearance.CheckType Of
   TNeoCheckButtonType.ctSwitch, TNeoCheckButtonType.ctSwitchSquare, TNeoCheckButtonType.ctPill:
      Begin
      FCheckSlider
         .UseTheme(False)
         .Background
            .Color(FColorThumb)
            .BorderColor($26000000)
            .Thickness(0.8)
            .Done
         .Shadow
            .Color($28000000)
            .Blur(3)
            .OffsetX(0)
            .OffsetY(1)
            .Done
         .Opacity(1.0)
         .Pos((FCheckWidth - FCheckSize) * aValue, -LOffsetY);
      End;

   TNeoCheckButtonType.ctTrack, TNeoCheckButtonType.ctTrackSquare:
      Begin
      FCheckSlider
         .UseTheme(False)
         .Background
            .Color(FColorThumb)
            .BorderColor(TNeoColors.Blend(FColorChecked, FColorUnchecked, aValue))
            .Thickness(2.0)
            .Done
         .Shadow
            .Color($30000000)
            .Blur(4)
            .OffsetX(0)
            .OffsetY(1.5)
            .Done
         .Opacity(1.0)
         .Pos((FCheckWidth - FCheckSize) * aValue, -LOffsetY);
      End;

   TNeoCheckButtonType.ctCheck:
      Begin
      LPathMeasure := TSkPathMeasure.Create(FCheckSlider.MasterPath);
      FCheckSlider
         .Background.None.BorderColor(FColorChecked).Thickness(3).Done
         .SetPathData(LPathMeasure.GetSegment(0, LPathMeasure.Length * aValue, True));
      End;

   TNeoCheckButtonType.ctCheckBox, TNeoCheckButtonType.ctCheckCircle:
      Begin
      FCheckSlider.UseThemeBackground(False).Background.None.Done;
      If (aValue > 0.01) Then
         Begin
         LPathMeasure := TSkPathMeasure.Create(FCheckSlider.MasterPath);
         FCheckSlider
            .Background.None.BorderColor(TNeoColors.Blend(FColorThumb, FColorUnchecked, aValue)).Thickness(3).Done
            .SetPathData(LPathMeasure.GetSegment(0, LPathMeasure.Length * aValue, True));
         End
      Else
         FCheckSlider.SetPathData(Nil);
      End;

   TNeoCheckButtonType.ctRadioButton:
      Begin
      LRect := RectF(0, 0, FCheckSize, FCheckSize);
      LRect.Inflate(-(LRect.Width / 2) * (1 - (aValue * 0.5)), -(LRect.Height / 2) * (1 - (aValue * 0.5)));
      LPathBuilder := TSkPathBuilder.Create;
      LPathBuilder.AddOval(LRect);
      FCheckSlider
         .Background.Color(FColorChecked).Done
         .Background.BorderNone.Done
         .SetPathData(LPathBuilder.Snapshot)
         .Opacity(aValue);
      End;

   TNeoCheckButtonType.ctDot:
      Begin
      LRect := RectF(0, 0, FCheckSize, FCheckSize);
      LRect.Inflate(-(LRect.Width / 2) * (1 - (aValue * 0.5)), -(LRect.Height / 2) * (1 - (aValue * 0.5)));
      LPathBuilder := TSkPathBuilder.Create;
      LPathBuilder.AddOval(LRect);
      FCheckSlider
         .Background.Color(FColorThumb).Done
         .Background.BorderNone.Done
         .SetPathData(LPathBuilder.Snapshot)
         .Opacity(aValue);
      End;
   End;
End;

Procedure TNeoCheckBox.OnSpringPhysicsStopped;
Begin
End;

Procedure TNeoCheckBox.SwitchAnimations(aIsChecked: Boolean);
Var
   LSpec: TNeoSpringSpec;
Begin
If Not FIsEngineSetup Then
   Begin
   If (TNeoThemeManager.Instance.Theme <> Nil) Then
      Begin
      LSpec := TNeoThemeManager.Instance.Theme.Motion.Expressive.FastSpatial;
      FSpringEngine.Setup(LSpec.Stiffness, LSpec.Damping, 1.0);
      End
   Else
      Begin
      FSpringEngine.Setup(400.0, 20.0, 1.0);
      End;
   FIsEngineSetup := True;
   End;
If aIsChecked Then
   FSpringEngine.AnimateTo(1.0)
Else
   FSpringEngine.AnimateTo(0.0);
End;

Procedure TNeoCheckBox.SetChecked(Const Value : Boolean);

   Procedure UncheckAll;
   Var
      i    : Integer;
      LObj : TNeoCoreControl;
      LCore: TNeoCheckBox;
   Begin
   If Not (Parent Is TNeoCoreControl) Then Exit;
   LObj := Parent As TNeoCoreControl;
   For i := 0 To LObj.GetChildren.Count - 1 Do
      Begin
      If LObj.GetChildren[i] Is TNeoCheckBox Then
         Begin
         LCore := TNeoCheckBox(LObj.GetChildren[i]);
         If (LCore <> Self) And (Not LCore.ReadOnly) And (LCore.Appearance.FAutoExclusive) Then
            LCore.Uncheck;
         End;
      End;
   End;
Var
   LVal : Boolean;
Begin
LVal := Value;
If (FChecked <> LVal) And Not(FReadOnly) Then
   Begin
   If (FAppearance.FRequireSelection) And FChecked And Not(LVal) Then
      Exit;
   If LVal And FAppearance.FAutoExclusive Then UncheckAll;
   FChecked := LVal;
   SwitchAnimations(FChecked);
   If Assigned(FOnChange)     Then FOnChange(Self);
   If Assigned(FOnChangeProc) Then FOnChangeProc(Self);
   End;
End;

Procedure TNeoCheckBox.Uncheck;
Begin
If FChecked Then
   Begin
   FChecked := False;
   SwitchAnimations(False);
   If Assigned(FOnChange)     Then FOnChange(Self);
   If Assigned(FOnChangeProc) Then FOnChangeProc(Self);
   End;
End;

Procedure TNeoCheckBox.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
Inherited;
End;

Procedure TNeoCheckBox.DoClick(Const aX, aY : Single);
Begin
Inherited;
If Not FReadOnly Then
   SetChecked(Not FChecked);
End;

Procedure TNeoCheckBox.DrawNeuCheckMark(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aProgress : Single; Const aShowGhost : Boolean);
Var
   LP1, LP2, LP3 : TPointF;
   LSeg1, LSeg2  : Single;
   LTotal, LCur  : Single;
   LMid          : TPointF;
   LStrokeW      : Single;
   LTokens       : TNeoNeuTokens;
   LColor        : TAlphaColorRec;
Begin
If FNeuPaint = Nil Then
   FNeuPaint := TSkPaint.Create;

LP1 := PointF(aRect.Left + aRect.Width * 0.24, aRect.Top + aRect.Height * 0.52);
LP2 := PointF(aRect.Left + aRect.Width * 0.44, aRect.Top + aRect.Height * 0.72);
LP3 := PointF(aRect.Left + aRect.Width * 0.78, aRect.Top + aRect.Height * 0.30);

LStrokeW := Max(2.2, Min(aRect.Width, aRect.Height) * 0.13);
LTokens  := TNeoNeu.ActiveTokens;

If aShowGhost And (aProgress < 0.05) Then
   Begin
   LColor.Color := LTokens.DarkShadow;
   LColor.A     := Round(LColor.A * 0.45);
   FNeuPaint.Reset;
   FNeuPaint.AntiAlias   := True;
   FNeuPaint.Style       := TSkPaintStyle.Stroke;
   FNeuPaint.StrokeWidth := LStrokeW;
   FNeuPaint.StrokeCap   := TSkStrokeCap.Round;
   FNeuPaint.StrokeJoin  := TSkStrokeJoin.Round;
   FNeuPaint.Color       := LColor.Color;
   aCanvas.DrawLine(LP1, LP2, FNeuPaint);
   aCanvas.DrawLine(LP2, LP3, FNeuPaint);
   Exit;
   End;

If aProgress <= 0.02 Then Exit;

LSeg1  := LP1.Distance(LP2);
LSeg2  := LP2.Distance(LP3);
LTotal := LSeg1 + LSeg2;
LCur   := LTotal * EnsureRange(aProgress, 0.0, 1.0);

{ 1. Realce gravado (bevel inferior-direito) para sensação de entalhe }
FNeuPaint.Reset;
FNeuPaint.AntiAlias   := True;
FNeuPaint.Style       := TSkPaintStyle.Stroke;
FNeuPaint.StrokeWidth := LStrokeW;
FNeuPaint.StrokeCap   := TSkStrokeCap.Round;
FNeuPaint.StrokeJoin  := TSkStrokeJoin.Round;
FNeuPaint.Color       := LTokens.LightShadow;
FNeuPaint.AlphaF      := 0.65 * EnsureRange(aProgress, 0.0, 1.0);
If LCur <= LSeg1 Then
   Begin
   LMid := PointF(LP1.X + (LP2.X - LP1.X) * (LCur / Max(0.001, LSeg1)),
                  LP1.Y + (LP2.Y - LP1.Y) * (LCur / Max(0.001, LSeg1)));
   aCanvas.DrawLine(PointF(LP1.X + 0.6, LP1.Y + 0.8), PointF(LMid.X + 0.6, LMid.Y + 0.8), FNeuPaint);
   End
Else
   Begin
   LMid := PointF(LP2.X + (LP3.X - LP2.X) * ((LCur - LSeg1) / Max(0.001, LSeg2)),
                  LP2.Y + (LP3.Y - LP2.Y) * ((LCur - LSeg1) / Max(0.001, LSeg2)));
   aCanvas.DrawLine(PointF(LP1.X + 0.6, LP1.Y + 0.8), PointF(LP2.X + 0.6, LP2.Y + 0.8), FNeuPaint);
   aCanvas.DrawLine(PointF(LP2.X + 0.6, LP2.Y + 0.8), PointF(LMid.X + 0.6, LMid.Y + 0.8), FNeuPaint);
   End;

{ 2. Traço principal com gradiente gravado ou cor de destaque }
FNeuPaint.Reset;
FNeuPaint.AntiAlias   := True;
FNeuPaint.Style       := TSkPaintStyle.Stroke;
FNeuPaint.StrokeWidth := LStrokeW;
FNeuPaint.StrokeCap   := TSkStrokeCap.Round;
FNeuPaint.StrokeJoin  := TSkStrokeJoin.Round;
If NeoTheme.Neumorphism.IconStyle = TNeoNeuIconStyle.nisEngraved Then
   FNeuPaint.Shader := TNeoNeu.MakeEngravedIconShader(aRect, False)
Else
   FNeuPaint.Color  := LTokens.IconGradStart;
FNeuPaint.AlphaF := EnsureRange(aProgress * 1.4, 0.0, 1.0);
If LCur <= LSeg1 Then
   aCanvas.DrawLine(LP1, LMid, FNeuPaint)
Else
   Begin
   aCanvas.DrawLine(LP1, LP2, FNeuPaint);
   aCanvas.DrawLine(LP2, LMid, FNeuPaint);
   End;
FNeuPaint.Shader := Nil;
End;

Procedure TNeoCheckBox.PaintNeumorphismCheck(Const aCanvas : ISkCanvas);
Var
   Lt         : Single;
   LR         : TRectF;
   LAccent    : TAlphaColor;
   LDotColor  : TAlphaColorRec;
   LPad       : Single;
   LBallR     : Single;
   LCx, LCy   : Single;
   LThumbW    : Single;
   LThumbX    : Single;
   LThumbRect : TRectF;
   LTrackH    : Single;
   LTrackRect : TRectF;
   LFillRect  : TRectF;
   LDialR     : Single;
   LDialS     : Single;
   LDialX     : Single;
   LDialRect  : TRectF;
   LOuterR    : Single;
   LDotR      : Single;
   LDotRect   : TRectF;
   LClipRRect : ISkRoundRect;
   LAccTop    : TAlphaColor;
   LAccBot    : TAlphaColor;
   LInnerR    : Single;
Begin
LR := FCheckRect;
If (LR.Width <= 0) Or (LR.Height <= 0) Then Exit;

If FNeuPaint = Nil Then
   FNeuPaint := TSkPaint.Create;

Lt      := EnsureRange(FThumbPos, 0.0, 1.0);
LAccent := TNeoNeu.ActiveAccentColor;
If FError Then
   LAccent := NeoTheme.ActiveRole(FRole).Edits.Error.Background.BorderColor;

LDotColor.Color := LAccent;
LDotColor.A     := Round(255 * Lt);
LCy             := LR.Top + LR.Height * 0.5;

Case Appearance.CheckType Of
   TNeoCheckButtonType.ctSwitch, TNeoCheckButtonType.ctPill:
      Begin
      { Sulco pílula escavado puro + esfera 3D rolando DENTRO do sulco }
      TNeoNeu.DrawInsetRect(aCanvas, LR, LR.Height * 0.5, TNeoNeuDepth.ndDeep);

      LPad   := 3.0;
      LBallR := Max(4.0, (LR.Height * 0.5) - LPad);
      LCx    := (LR.Left + LPad + LBallR) + (LR.Width - (LPad + LBallR) * 2) * Lt;

      LClipRRect := TSkRoundRect.Create(LR, LR.Height * 0.5, LR.Height * 0.5);
      aCanvas.Save;
      Try
         aCanvas.ClipRoundRect(LClipRRect, TSkClipOp.Intersect, True);
         If Lt > 0.05 Then
            TNeoNeu.DrawRaisedSphere(aCanvas, PointF(LCx, LCy), LBallR, LDotColor.Color, True)
         Else
            TNeoNeu.DrawRaisedSphere(aCanvas, PointF(LCx, LCy), LBallR, TAlphaColors.Null, True);
      Finally
         aCanvas.Restore;
         End;
      End;

   TNeoCheckButtonType.ctSwitchSquare:
      Begin
      { Sulco quadrado escavado puro + bloco quadrado elevado deslizando DENTRO do sulco }
      TNeoNeu.DrawInsetRect(aCanvas, LR, 6.0, TNeoNeuDepth.ndDeep);
      LPad       := 3.0;
      LThumbW    := Max(8.0, LR.Height - LPad * 2);
      LThumbX    := (LR.Left + LPad) + (LR.Width - LPad * 2 - LThumbW) * Lt;
      LThumbRect := RectF(LThumbX, LR.Top + LPad, LThumbX + LThumbW, LR.Bottom - LPad);

      LClipRRect := TSkRoundRect.Create(LR, 6.0, 6.0);
      aCanvas.Save;
      Try
         aCanvas.ClipRoundRect(LClipRRect, TSkClipOp.Intersect, True);
         TNeoNeu.DrawRaisedRect(aCanvas, LThumbRect, 4.0, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsConvex);
         If Lt > 0.05 Then
            Begin
            FNeuPaint.Reset;
            FNeuPaint.AntiAlias := True;
            FNeuPaint.Style     := TSkPaintStyle.Fill;
            FNeuPaint.Color     := LDotColor.Color;
            aCanvas.DrawRoundRect(
               RectF(LThumbRect.CenterPoint.X - 1.4, LThumbRect.Top + LThumbW * 0.28,
                     LThumbRect.CenterPoint.X + 1.4, LThumbRect.Bottom - LThumbW * 0.28),
               1.4, 1.4, FNeuPaint);
            End;
      Finally
         aCanvas.Restore;
         End;
      End;

   TNeoCheckButtonType.ctCheckBox:
      Begin
      { Caixa quadrada em relevo + check gravado monocromático }
      TNeoNeu.DrawRaisedRect(aCanvas, LR, Max(4.0, LR.Height * 0.24), TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsFlat);
      DrawNeuCheckMark(aCanvas, LR, Lt, False);
      End;

   TNeoCheckButtonType.ctCheckCircle:
      Begin
      { Círculo em relevo + check gravado monocromático }
      TNeoNeu.DrawRaisedRect(aCanvas, LR, LR.Height * 0.5, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsConvex);
      DrawNeuCheckMark(aCanvas, LR, Lt, False);
      End;

   TNeoCheckButtonType.ctRadioButton:
      Begin
      { 1ª imagem: anel externo em relevo + cavidade suave + bolinha central com gradiente Accent }
      LCx     := LR.Left + LR.Width * 0.5;
      LOuterR := Min(LR.Width, LR.Height) * 0.5;
      TNeoNeu.DrawRaisedRect(aCanvas, LR, LOuterR, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsConvex);
      LInnerR := Max(2.0, LOuterR * 0.74);
      TNeoNeu.DrawInsetRect(aCanvas,
         RectF(LCx - LInnerR, LCy - LInnerR, LCx + LInnerR, LCy + LInnerR),
         LInnerR, TNeoNeuDepth.ndSubtle);
      If Lt > 0.02 Then
         Begin
         LDotR   := Max(2.0, LOuterR * 0.46 * Lt);
         LAccTop := TNeoColors.Blend(TAlphaColors.Black, LAccent, 0.10);
         LAccBot := TNeoColors.Blend(TAlphaColors.White, LAccent, 0.35);
         FNeuPaint.Reset;
         FNeuPaint.AntiAlias := True;
         FNeuPaint.Style     := TSkPaintStyle.Fill;
         FNeuPaint.Shader    := TSkShader.MakeGradientLinear(
            PointF(LCx, LCy - LDotR), PointF(LCx, LCy + LDotR),
            LAccTop, LAccBot, TSkTileMode.Clamp);
         FNeuPaint.AlphaF    := EnsureRange(Lt * 1.4, 0.0, 1.0);
         aCanvas.DrawCircle(LCx, LCy, LDotR, FNeuPaint);
         FNeuPaint.Shader    := Nil;
         End;
      End;

   TNeoCheckButtonType.ctDot:
      Begin
      { 3ª imagem: cavidade escavada (2ª imagem quando off) + anel gradiente Accent + esfera clara no centro }
      LCx     := LR.Left + LR.Width * 0.5;
      LOuterR := Min(LR.Width, LR.Height) * 0.5;
      TNeoNeu.DrawInsetRect(aCanvas, LR, LOuterR, TNeoNeuDepth.ndDeep);
      If Lt > 0.02 Then
         Begin
         LInnerR := Max(2.0, LOuterR - 1.6);
         LAccTop := TNeoColors.Blend(TAlphaColors.Black, LAccent, 0.10);
         LAccBot := TNeoColors.Blend(TAlphaColors.White, LAccent, 0.35);
         FNeuPaint.Reset;
         FNeuPaint.AntiAlias := True;
         FNeuPaint.Style     := TSkPaintStyle.Fill;
         FNeuPaint.Shader    := TSkShader.MakeGradientLinear(
            PointF(LCx, LCy - LInnerR), PointF(LCx, LCy + LInnerR),
            LAccTop, LAccBot, TSkTileMode.Clamp);
         FNeuPaint.AlphaF    := EnsureRange(Lt * 1.2, 0.0, 1.0);
         aCanvas.DrawCircle(LCx, LCy, LInnerR, FNeuPaint);
         FNeuPaint.Shader    := Nil;

         LDotR := Max(2.0, LOuterR * 0.52 * Lt);
         TNeoNeu.DrawRaisedSphere(aCanvas, PointF(LCx, LCy), LDotR, TAlphaColors.Null, True);
         End;
      End;

   TNeoCheckButtonType.ctTrack:
      Begin
      { Trilha em sulco fino puro + dial circular elevado ACIMA do sulco (fader de som) }
      LTrackH    := Max(7.0, LR.Height * 0.36);
      LTrackRect := RectF(LR.Left, LCy - LTrackH * 0.5, LR.Right, LCy + LTrackH * 0.5);
      TNeoNeu.DrawInsetRect(aCanvas, LTrackRect, LTrackH * 0.5, TNeoNeuDepth.ndDeep);

      LDialR := LR.Height * 0.50;
      LDialX := (LR.Left + LDialR) + (LR.Width - LDialR * 2) * Lt;
      If Lt > 0.05 Then
         TNeoNeu.DrawRaisedSphere(aCanvas, PointF(LDialX, LCy), LDialR, LDotColor.Color, False)
      Else
         TNeoNeu.DrawRaisedSphere(aCanvas, PointF(LDialX, LCy), LDialR, TAlphaColors.Null, False);
      End;

   TNeoCheckButtonType.ctTrackSquare:
      Begin
      { Trilha em sulco fino puro + dial quadrado elevado ACIMA do sulco (fader retangular) }
      LTrackH    := Max(7.0, LR.Height * 0.36);
      LTrackRect := RectF(LR.Left, LCy - LTrackH * 0.5, LR.Right, LCy + LTrackH * 0.5);
      TNeoNeu.DrawInsetRect(aCanvas, LTrackRect, 3.5, TNeoNeuDepth.ndDeep);

      LDialS    := LR.Height * 0.96;
      LDialX    := LR.Left + (LR.Width - LDialS) * Lt;
      LDialRect := RectF(LDialX, LCy - LDialS * 0.5, LDialX + LDialS, LCy + LDialS * 0.5);

      TNeoNeu.DrawRaisedRect(aCanvas, LDialRect, 5.0, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsConvex);
      FNeuPaint.Reset;
      FNeuPaint.AntiAlias := True;
      FNeuPaint.Style     := TSkPaintStyle.Fill;
      If Lt > 0.05 Then
         Begin
         FNeuPaint.Color := LDotColor.Color;
         aCanvas.DrawRoundRect(
            RectF(LDialRect.CenterPoint.X - 1.3, LDialRect.Top + LDialS * 0.25,
                  LDialRect.CenterPoint.X + 1.3, LDialRect.Bottom - LDialS * 0.25),
            1.3, 1.3, FNeuPaint);
         End
      Else
         Begin
         FNeuPaint.Color  := TNeoNeu.ActiveTokens.DarkShadow;
         FNeuPaint.AlphaF := 0.55;
         aCanvas.DrawRoundRect(
            RectF(LDialRect.CenterPoint.X - 1.0, LDialRect.Top + LDialS * 0.25,
                  LDialRect.CenterPoint.X + 0.5, LDialRect.Bottom - LDialS * 0.25),
            1.0, 1.0, FNeuPaint);
         FNeuPaint.Color  := TNeoNeu.ActiveTokens.LightShadow;
         FNeuPaint.AlphaF := 0.70;
         aCanvas.DrawRoundRect(
            RectF(LDialRect.CenterPoint.X + 0.5, LDialRect.Top + LDialS * 0.25,
                  LDialRect.CenterPoint.X + 2.0, LDialRect.Bottom - LDialS * 0.25),
            1.0, 1.0, FNeuPaint);
         End;
      End;

   TNeoCheckButtonType.ctCheck:
      Begin
      { Apenas a marca gravada/gradiente (sem caixa) }
      DrawNeuCheckMark(aCanvas, LR, Lt, True);
      End;

   TNeoCheckButtonType.ctIcon:
      Begin
      { Botão circular em relevo (afunda quando marcado) }
      If Lt > 0.5 Then
         TNeoNeu.DrawInsetRect(aCanvas, LR, LR.Height * 0.5, TNeoNeuDepth.ndNormal)
      Else
         TNeoNeu.DrawRaisedRect(aCanvas, LR, LR.Height * 0.5, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsConvex);
      DrawNeuCheckMark(aCanvas, LR, Lt, False);
      End;
   End;
End;

Procedure TNeoCheckBox.Paintchildren(Const aCanvas : ISkCanvas);
Var
   LRText : TRectF;
   LKey   : String;
Begin
Inherited;
If (GetRenderContext <> Nil) And (PropLayer <> GetRenderContext.CurrentLayerFilter) Then
   Exit;

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   PaintNeumorphismCheck(aCanvas);

LRText := TRectF.Create(0, 0, PropWidth, PropHeight);
Case Appearance.CheckAlign Of
   TTextAlign.Leading  : LRText.Left  := FCheckRect.Right + Appearance.CheckMargins.Right + 8;
   TTextAlign.Trailing : LRText.Right := FCheckRect.Left  - Appearance.CheckMargins.Left  - 8;
   End;
If (Not Appearance.FCheckOnly) And (FTextSettings.PropText <> '') Then
   Begin
   LKey := FTextSettings.PropText + '|' + FTextSettings.PropFontFamily + '|' +
      FTextSettings.PropFontSize.ToString + '|' +
      Integer(FTextSettings.PropFontColor).ToString + '|' +
      Ord(FTextSettings.PropFontWeight).ToString + '|' +
      Ord(FTextSettings.PropFontSlant).ToString + '|' +
      Ord(FTextSettings.PropHorzAlign).ToString + '|' +
      Round(LRText.Width).ToString;
   If LKey <> FTextKey Then
      Begin
      FTextKey  := LKey;
      FTextPara := Nil;
      End;
   TNeoCoreText.DrawCachedText(aCanvas, FTextSettings, LRText, FTextPara, 1.0);
   End;
End;

{ TNeoCheckBoxBackground }

function TNeoCheckBoxBackground.SetCheckType(const Value: TNeoCheckButtonType): TNeoCheckBoxBackground;
begin
Result := Self;
FType  := Value;
Case FType Of
   TNeoCheckButtonType.ctCheck :
      Background.None.Done;
   TNeoCheckButtonType.ctCheckBox,
   TNeoCheckButtonType.ctSwitchSquare,
   TNeoCheckButtonType.ctTrack,
   TNeoCheckButtonType.ctTrackSquare:
      Background.Radius(2).Done;
   TNeoCheckButtonType.ctRadioButton :
      Background.None.Thickness(2).Done;
   End;
end;

{ TNeoCheckBoxSlider }

Procedure TNeoCheckBoxSlider.BuildPath;
Begin
If Not (FType In [TNeoCheckButtonType.ctCheck, TNeoCheckButtonType.ctCheckBox, TNeoCheckButtonType.ctCheckCircle]) Then
   FPathData := FMasterPath;
End;


function TNeoCheckBoxSlider.SetCheckWidth(const Value: Single): TNeoCheckBoxSlider;
begin
Result      := Self;
FCheckWidth := Value;
end;

function TNeoCheckBoxSlider.SetCheckSize(const Value: Single): TNeoCheckBoxSlider;
begin
Result     := Self;
FCheckSize := Value;
end;

function TNeoCheckBoxSlider.SetCheckType(const Value: TNeoCheckButtonType): TNeoCheckBoxSlider;
Var
   LPathBuilder   : ISkPathBuilder;
begin
Result       := Self;
FType        := Value;
LPathBuilder := TSkPathBuilder.Create;
Case FType of
   TNeoCheckButtonType.ctCheck, TNeoCheckButtonType.ctCheckBox, TNeoCheckButtonType.ctCheckCircle :
      Begin
      LPathBuilder.MoveTo(FCheckWidth * 0.25, FCheckSize * 0.5);
      LPathBuilder.LineTo(FCheckWidth * 0.45, FCheckSize * 0.7);
      LPathBuilder.LineTo(FCheckWidth * 0.8,  FCheckSize * 0.3);
      Background.Thickness(3).Done;
      End;
   TNeoCheckButtonType.ctRadioButton:
      Begin
      LPathBuilder.AddOval(RectF(0, 0, FCheckSize*1.1, FCheckSize*1.1));
      Background.Thickness(1).Done;
      End;
   TNeoCheckButtonType.ctTrackSquare, TNeoCheckButtonType.ctSwitchSquare:
      Begin
      LPathBuilder.AddRoundRect(TSkRoundRect.Create(TRectF.Create(2, 2, FCheckSize - 2, FCheckSize - 2), 3, 3));
      Background.Thickness(1).Done;
      End;
   TNeoCheckButtonType.ctSwitch, TNeoCheckButtonType.ctTrack, TNeoCheckButtonType.ctPill:
      Begin
      LPathBuilder.AddCircle(FCheckSize / 2, FCheckSize / 2, (FCheckSize - 4) / 2);
      Background.Thickness(1).Done;
      End;
   TNeoCheckButtonType.ctDot:
      Begin
      LPathBuilder.AddOval(RectF(0, 0, FCheckSize, FCheckSize));
      Background.Thickness(1).Done;
      End;
   End;
FMasterPath := LPathBuilder.Snapshot;
SetPathData(FMasterPath);
end;

end.
