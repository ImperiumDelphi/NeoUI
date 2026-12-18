Unit NeoUI.Buttons;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Rtti,
   FMX.Types,
   FMX.Graphics,
   FMX.Controls,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Objects,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Theme,
   NeoUI.CoreShape,
   NeoUI.VSync,
   NeoUI.Ani,
   NeoUI.PubSub,
   NeoUI.Layouts,
   NeoUI.WidgetBase,
   NeoUI.PhysicalMotion,
   NeoUI.MotionScheme,
   NeoUI.Core,
   NeoUI.Text,
   NeoUI.Style.Neumorphism;

Type

   TNeoButtonBase = Class;
   TNeoIconButton = Class;
   TNeoTextButton = Class;
   TNeoIconTextButton = Class;

   TNeoBadgeBuilder           = Class;
   TNeoBadgeBackgroundBuilder = Class;
   TNeoButtonTextAlignPicker  = Class;

   { ======================================================================== }
   { TNeoButtonTextAlignPicker — .TextAlign.Left sem enumerado                  }
   { Devolve o IconTextButton no mesmo passo (como .Align.Top).                }
   { ======================================================================== }
   TNeoButtonTextAlignPicker = Class
   Private
      FApply : TProc<TNeoButtonAlignText>;
      FBack  : TNeoIconTextButton;
      Function Pick(aValue : TNeoButtonAlignText) : TNeoIconTextButton;
   Public
      Constructor Create(aApply : TProc<TNeoButtonAlignText>; aBack : TNeoIconTextButton);
      Function Top    : TNeoIconTextButton;
      Function Bottom : TNeoIconTextButton;
      Function Left   : TNeoIconTextButton;
      Function Right  : TNeoIconTextButton;
   End;

   { ======================================================================== }
   { TNeoBadgeBuilder }
   { ======================================================================== }
   TNeoBadgeBuilder = Class(TObject)
   Private
      FButton : TNeoButtonBase;
      FBadge  : TNeoBadge;
   Public
      Constructor Create(aButton : TNeoButtonBase; aBadge : TNeoBadge);
      Function Value       (Const aValue : String)                     : TNeoBadgeBuilder; Overload;
      Function Value       (Const aValue : Integer)                    : TNeoBadgeBuilder; Overload;
      Function Align                                                    : TNeoBadgeCornerPicker<TNeoBadgeBuilder>;
      Function MidOnBorder (Const aValue : Boolean = True)              : TNeoBadgeBuilder;
      Function Color       (Const aValue : TAlphaColor)                 : TNeoBadgeBuilder;
      Function TextColor   (Const aValue : TAlphaColor)                 : TNeoBadgeBuilder;
      Function BorderColor (Const aValue : TAlphaColor)                 : TNeoBadgeBuilder;
      Function Thickness   (Const aValue : Single)                      : TNeoBadgeBuilder;
      Function Size        (Const aValue : Single)                      : TNeoBadgeBuilder;
      Function Background                                               : TNeoBadgeBackgroundBuilder;
      Function Text                                                     : TNeoTextDefBuilder <TNeoBadgeBuilder>;
      Function Done                                                     : TNeoButtonBase;
   End;

   { ======================================================================== }
   { TNeoBadgeBackgroundBuilder }
   { ======================================================================== }
   TNeoBadgeBackgroundBuilder = Class
   Private
      FBuilder : TNeoBadgeBuilder;
      FBadge   : TNeoBadge;
   Public
      Constructor Create(aBuilder : TNeoBadgeBuilder; aBadge : TNeoBadge);
      Function Color       (Const aV : TAlphaColor) : TNeoBadgeBackgroundBuilder;
      Function BorderColor (Const aV : TAlphaColor) : TNeoBadgeBackgroundBuilder;
      Function Thickness   (Const aV : Single)      : TNeoBadgeBackgroundBuilder;
      Function BorderSize  (Const aV : Single)      : TNeoBadgeBackgroundBuilder;
      Function Radius      (Const aV : Single)      : TNeoBadgeBackgroundBuilder;
      Function Done : TNeoBadgeBuilder;
   End;

   INeoDSLButton = interface
      ['{C0E1000A-5A10-4E21-9B01-00000000000A}']
      Function Accent(Const aValue : Boolean = True) : TNeoButtonBase; Overload;
      Function StayPressed(Const aValue : Boolean = True) : TNeoButtonBase; Overload;
      Function Pressed(Const aValue : Boolean = True) : TNeoButtonBase; Overload;
      Function Badge : TNeoBadgeBuilder;
   End;

   INeoDSLIconButton = interface
      ['{C0E1001C-5A10-4E21-9B01-00000000001C}']
      Function IconName(const aValue : String) : TNeoIconButton;
   End;

   INeoDSLTextButton = interface
      ['{C0E1001D-5A10-4E21-9B01-00000000001D}']
      Function Caption(const aValue : String) : TNeoTextButton; Overload;
      Function Caption(const aLang : TNeoLang; const aValue : String) : TNeoTextButton; Overload;
      Function Caption(const aItems : Array Of TNeoLangText) : TNeoTextButton; Overload;
      Function ContentMargin(const aValue : Single) : TNeoTextButton;
   End;

   INeoDSLIconTextButton = interface
      ['{C0E1001E-5A10-4E21-9B01-00000000001E}']
      Function Caption(const aValue : String) : TNeoIconTextButton; Overload;
      Function Caption(const aLang : TNeoLang; const aValue : String) : TNeoIconTextButton; Overload;
      Function Caption(const aItems : Array Of TNeoLangText) : TNeoIconTextButton; Overload;
      Function IconName(const aValue : String) : TNeoIconTextButton;
      Function Spacing(const aValue : Single) : TNeoIconTextButton;
      Function TextAlign : TNeoButtonTextAlignPicker;
      Function ContentMargin(const aValue : Single) : TNeoIconTextButton;
   End;

   { ======================================================================== }
   { TNeoButtonBase }
   { ======================================================================== }
   TNeoButtonBase = Class(TNeoClickableWidget, INeoPhysicalMotionListener, INeoDSLButton)
   Private
      FInApplyTheme    : Boolean;
      FIsPressed       : Boolean;
      FIsHovered       : Boolean;
      FStayPressed     : Boolean;
      FPressed         : Boolean;
      FOnPressedChange : TProc<TNeoButtonBase, Boolean>;
      FRippleX         : Single;
      FRippleY        : Single;
      FRippleRad      : Single;
      FRippleAlpha    : Single;
      FRipplePaint    : ISkPaint;
      FRippleAniID    : Integer;
      FLastRippleTick : Cardinal;
      FWasLongClick   : Boolean;

      { Física M3 Expressive }
      FSpringEngine   : INeoPhysicalMotion;
      FAnchorsSaved   : Boolean;
      FBaseTL, FBaseTR, FBaseBR, FBaseBL: Single;

      { Mensagens NeoUI }
      FBadge          : TNeoBadge;

      FAccent         : Boolean;
      Procedure SetAccent(Const aValue : Boolean);

      Function GetBadge : TNeoBadge;

      { INeoPhysicalMotionListener }
      Procedure OnSpringPhysicsChanged(const aValue: Single);
      Procedure OnSpringPhysicsStopped;
   Protected
      Procedure MouseEnter (Const aX, aY  : Single); Override;
      Procedure MouseLeave (Const aX, aY  : Single); Override;
      Procedure MouseMove  (Const aShift  : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseEvent (aType : TNeoTouchType; aX, aY : Single); Override;
      Procedure ReleasePress;
      Function  OutsideBounds(Const aX, aY : Single) : Boolean;
      Procedure Resize; Override;
      procedure DoRipple   (const aX, aY: Single);  Virtual;
      Procedure MouseDown  (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseUp    (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure DoClick    (Const aX, aY : Single); Override;
      Procedure DoLongClick(Const aX, aY : Single); Override;
      Procedure OnRadiusChanged; Override;

      Function  GetButtonSpec : TNeoButtonThemeSpec; Virtual;
      Function  GetVisualState : TNeoButtonVisualState; Virtual;
      Procedure ApplyThemeColors; Override;
      Procedure ApplyThemeBadge(Const aBadgeSpec : TNeoBadgeSpec); Virtual;
      Function  ResolveRenderBgColor : TAlphaColor; Override;
      Function  PaintNeumorphismOuterShadow(Const aCanvas : ISkCanvas) : Boolean; Override;
      Function  PaintNeumorphismBackground (Const aCanvas : ISkCanvas) : Boolean; Override;
      Procedure UpdateThemeRole; Virtual;
      Procedure DoEnabledChanged; Override;
      Procedure PaintMidground(const aCanvas: ISkCanvas); Override;
      
      var FContentMargin : Single;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function GetIsPressed    : Boolean;
      Procedure SetStayPressed(Const aValue : Boolean);
      Procedure SetPressed    (Const aValue : Boolean);

      { API Fluente de Botão }
      Function Accent     (Const aValue : Boolean = True) : TNeoButtonBase; Overload;
      Function StayPressed(Const aValue : Boolean = True) : TNeoButtonBase; Overload;
      Function Pressed    (Const aValue : Boolean = True) : TNeoButtonBase; Overload;
      Function OnPressed  (Const aProc : TProc<TNeoButtonBase, Boolean>) : TNeoButtonBase; Overload;
      Function Enabled    (Const aValue : Boolean = True) : TNeoButtonBase; Reintroduce; Overload;

      { API Fluente de Badge }
      Function Badge     : TNeoBadgeBuilder;
      Property PropBadge : TNeoBadge Read GetBadge;
      Function HasBadge  : Boolean;
   End;

   { ======================================================================== }
   { TNeoIconButton }
   { ======================================================================== }
   TNeoIconButton = Class(TNeoButtonBase, INeoDSLIcon, INeoDSLIconButton)
   Private
      FIconDef          : TNeoIconDefinitions;
      FIconRender       : TNeoIconDefinitions;
      FPath             : ISkPath;
      FAssetPath        : ISkPath;
      FAssetRect        : TRectF;
      Procedure IconChanged(Sender : TObject);
      Procedure InvalidateAsset;
      Procedure EnsureAsset(Const aRect : TRectF);
   Protected
      Procedure Resize; Override;
      Procedure PaintForeground(const aCanvas : ISkCanvas); Override;
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function Background : TNeoBackgroundBuilder<TNeoIconButton>;
      Function Shadow     : TNeoShadowBuilder<TNeoIconButton>;
      Function Transform  : TNeoTransformBuilder<TNeoIconButton>;

      { Métodos Fluentes Estilo Flutter }
      Function Accent     (Const aValue : Boolean = True) : TNeoIconButton; Overload;
      Function StayPressed(Const aValue : Boolean = True) : TNeoIconButton; Overload;
      Function Pressed    (Const aValue : Boolean = True) : TNeoIconButton; Overload;
      Function OnPressed  (Const aProc : TProc<TNeoButtonBase, Boolean>) : TNeoIconButton; Overload;
      Function Enabled    (Const aValue : Boolean = True) : TNeoIconButton; Reintroduce; Overload;
      Function Theme      : TNeoThemeDefBuilder<TNeoIconButton>; Overload;
      Function Theme(Const aName : String) : TNeoIconButton; Overload;
      Function Icon       : TNeoIconDefBuilder<TNeoIconButton>;
      Function DSLIcon    : TNeoIconDefinitions;
      Function IconName   (const aValue: String): TNeoIconButton;
      Property PropIcon : TNeoIconDefinitions Read FIconDef;
   End;

   { ======================================================================== }
   { TNeoTextButton }
   { ======================================================================== }
   TNeoTextButton = Class(TNeoButtonBase, INeoDSLTextButton)
   Private
      FTextDef : TNeoTextDefinitions;
      FParagraph : ISkParagraph;
      Procedure TextDefChanged(Sender : TObject);
      Function  GetTextSettings : TNeoTextDefinitions;
   Protected
      Procedure Resize; Override;
      Procedure PaintForeground(const aCanvas : ISkCanvas); Override;
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function Background : TNeoBackgroundBuilder<TNeoTextButton>;
      Function Shadow     : TNeoShadowBuilder<TNeoTextButton>;
      Function Transform  : TNeoTransformBuilder<TNeoTextButton>;

      { Métodos Fluentes Estilo Flutter }
      Function Accent     (Const aValue : Boolean = True) : TNeoTextButton; Overload;
      Function StayPressed(Const aValue : Boolean = True) : TNeoTextButton; Overload;
      Function Pressed    (Const aValue : Boolean = True) : TNeoTextButton; Overload;
      Function OnPressed  (Const aProc : TProc<TNeoButtonBase, Boolean>) : TNeoTextButton; Overload;
      Function Enabled    (Const aValue : Boolean = True) : TNeoTextButton; Reintroduce; Overload;
      Function Text       : TNeoTextDefBuilder<TNeoTextButton>;
      Function Caption    (const aValue: String): TNeoTextButton; Overload;
      Function Caption    (const aLang : TNeoLang; const aValue : String) : TNeoTextButton; Overload;
      Function Caption    (const aItems : Array Of TNeoLangText) : TNeoTextButton; Overload;
      Function ContentMargin(const aValue: Single): TNeoTextButton;
      Property PropTextSettings : TNeoTextDefinitions Read GetTextSettings;
   End;

   { ======================================================================== }
   { TNeoIconTextButton }
   { ======================================================================== }
   TNeoIconTextButton = Class(TNeoButtonBase, INeoDSLIcon, INeoDSLIconTextButton)
   Private
      FIconDef    : TNeoIconDefinitions;
      FIconRender : TNeoIconDefinitions;
      FPath       : ISkPath;
      FAssetPath  : ISkPath;
      FAssetRect  : TRectF;
      FTextDef    : TNeoTextDefinitions;
      FTextPara  : ISkParagraph;
      FTextAlign : TNeoButtonAlignText;
      FSpacing   : Single;
      Procedure IconChanged   (Sender : TObject);
      Procedure TextDefChanged(Sender : TObject);
      Procedure InvalidateAsset;
      Procedure EnsureAsset(Const aRect : TRectF);
      Procedure SetPropTextAlign(const aValue : TNeoButtonAlignText);
      Procedure SetPropSpacing  (const aValue : Single);
      Function  GetTextSettings : TNeoTextDefinitions;
   Protected
      Procedure Resize; Override;
      Procedure PaintForeground(const aCanvas: ISkCanvas); Override;
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function Background : TNeoBackgroundBuilder<TNeoIconTextButton>;
      Function Shadow     : TNeoShadowBuilder<TNeoIconTextButton>;
      Function Transform  : TNeoTransformBuilder<TNeoIconTextButton>;

      { Métodos Fluentes Estilo Flutter }
      Function Accent     (Const aValue : Boolean = True) : TNeoIconTextButton; Overload;
      Function StayPressed(Const aValue : Boolean = True) : TNeoIconTextButton; Overload;
      Function Pressed    (Const aValue : Boolean = True) : TNeoIconTextButton; Overload;
      Function OnPressed  (Const aProc : TProc<TNeoButtonBase, Boolean>) : TNeoIconTextButton; Overload;
      Function Enabled    (Const aValue : Boolean = True) : TNeoIconTextButton; Reintroduce; Overload;
      Function Theme      : TNeoThemeDefBuilder<TNeoIconTextButton>; Overload;
      Function Theme(Const aName : String) : TNeoIconTextButton; Overload;
      Function Icon       : TNeoIconDefBuilder<TNeoIconTextButton>;
      Function Text       : TNeoTextDefBuilder<TNeoIconTextButton>;
      Function DSLIcon    : TNeoIconDefinitions;
      Function Caption    (const aValue: String): TNeoIconTextButton; Overload;
      Function Caption    (const aLang : TNeoLang; const aValue : String) : TNeoIconTextButton; Overload;
      Function Caption    (const aItems : Array Of TNeoLangText) : TNeoIconTextButton; Overload;
      Function IconName   (const aValue: String): TNeoIconTextButton;
      Function Spacing    (const aValue : Single) : TNeoIconTextButton;
      Function TextAlign  : TNeoButtonTextAlignPicker;
      Function ContentMargin(const aValue: Single): TNeoIconTextButton;
      Property PropIcon         : TNeoIconDefinitions Read FIconDef;
      Property PropText         : TNeoTextDefinitions Read FTextDef;
      Property PropTextSettings : TNeoTextDefinitions Read GetTextSettings;
      Property PropTextAlign    : TNeoButtonAlignText Read FTextAlign Write SetPropTextAlign Default TNeoButtonAlignText.Right;
      Property PropSpacing      : Single             Read FSpacing   Write SetPropSpacing;
   End;

   { ======================================================================== }
   { TNeoButtonGroupBuilder / TNeoButtonGroupBtnBuilder                        }
   { ======================================================================== }

   TNeoButtonGroup = class; // Forward

   TNeoButtonGroupBtnBuilder = class;

   TNeoButtonGroupBuilder = class
   private
      FOwner: TNeoButtonGroup;
   public
      constructor Create(aOwner: TNeoButtonGroup);
      function Style(const aStyle: Integer): TNeoButtonGroupBuilder;
      function Button: TNeoButtonGroupBtnBuilder;
      function Done: TNeoButtonGroup;
      function Build(aOwner: TObject = nil): TNeoButtonGroup;
   end;

   TNeoButtonGroupBtnBuilder = class
   private
      FParentBuilder: TNeoButtonGroupBuilder;
      FButton: TNeoIconTextButton;
   public
      constructor Create(aParent: TNeoButtonGroupBuilder; aGroup: TNeoButtonGroup);
      function Icon(const aIconDef: TNeoIconDefinitions): TNeoButtonGroupBtnBuilder;
      function IconName(const aValue: String): TNeoButtonGroupBtnBuilder;
      function Text(const aStr: String): TNeoButtonGroupBtnBuilder; Overload;
      function Text(const aLang : TNeoLang; const aStr : String) : TNeoButtonGroupBtnBuilder; Overload;
      function Text(const aItems : Array Of TNeoLangText) : TNeoButtonGroupBtnBuilder; Overload;
      function Caption(const aStr: String): TNeoButtonGroupBtnBuilder; Overload;
      function Caption(const aLang : TNeoLang; const aStr : String) : TNeoButtonGroupBtnBuilder; Overload;
      function Caption(const aItems : Array Of TNeoLangText) : TNeoButtonGroupBtnBuilder; Overload;
      function Click(aEvent: System.Classes.TNotifyEvent): TNeoButtonGroupBtnBuilder;
      function Done: TNeoButtonGroupBuilder;
   end;

   { ======================================================================== }
   { TNeoButtonGroup }
   { ======================================================================== }

   TNeoButtonGroup = class(TNeoWidget)
   private
      FStack: TNeoStackLayout;
      FCornerRadius: Single;
      procedure SetCornerRadius(const aValue: Single);
   public
      constructor Create; override;
      destructor Destroy; override;

      function Background: TNeoBackgroundBuilder<TNeoButtonGroup>;

      procedure RefreshCorners;
      function BeginGroup: TNeoButtonGroupBuilder;
      property Stack: TNeoStackLayout read FStack;
   protected
      Procedure Resize; Override;
      Procedure ApplyThemeColors; Override;
   Public
      property PropCornerRadius: Single read FCornerRadius write SetCornerRadius;
   end;

Implementation

Type
   TBadgeCracker = Class(TNeoBadge);

{ ============================================================================ }
{ TNeoButtonBase }
{ ============================================================================ }

Constructor TNeoButtonBase.Create;
Begin
Inherited Create;
FContentMargin      := -1;
PropWidth           := 120;
PropHeight          := 40;
FElevation          := TNeoElevation.evNone;
SetRole(TNeoRole.nrPrimary);
FIsPressed          := False;
FIsHovered          := False;
FStayPressed        := False;
FPressed            := False;
FRippleAniID        := 0;
FRipplePaint        := Nil;
FAnchorsSaved       := False;
HitTest(True);

{ Prepara o motor M3 }
FSpringEngine := TNeoSpringMotion.Create(Self);
// Configura com uma mola genérica rápida temporária, o Setup real roda no ApplyCurrentState quando pego do Theme
FSpringEngine.Setup(400.0, 20.0, 1.0);
FSpringEngine.Reset(1.0); // O Scale flutua em volta de 1.0
{ O papel já nasce Primary: SetRole não reaplica. Sem isto o Normal do tema
  só entra no primeiro hover e o Leave deixa contorno e sombra na tela. }
ApplyTheme;
End;

Destructor TNeoButtonBase.Destroy;
Begin
// Cancela animação de ripple ativa para que o closure não acesse Self destruído
If FRippleAniID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FRippleAniID);
   FRippleAniID := 0;
   End;
FRipplePaint := Nil;
FBadge.Free;
Inherited;
End;

{ ============================================================================ }
{ TNeoBadgeBuilder }
{ ============================================================================ }

Constructor TNeoBadgeBuilder.Create(aButton : TNeoButtonBase; aBadge : TNeoBadge);
Begin
Inherited Create;
FButton := aButton;
FBadge  := aBadge;
End;

Function TNeoBadgeBuilder.Value(Const aValue : String) : TNeoBadgeBuilder;
Begin
FBadge.Caption(aValue);
FBadge.Visible(aValue <> '');
Result := Self;
End;

Function TNeoBadgeBuilder.Value(Const aValue : Integer) : TNeoBadgeBuilder;
Begin
If aValue <= 0 Then
   Result := Value('')
Else
   Result := Value(IntToStr(aValue));
End;

Function TNeoBadgeBuilder.Align : TNeoBadgeCornerPicker<TNeoBadgeBuilder>;
Begin
Result := TNeoBadgeCornerPicker<TNeoBadgeBuilder>.Create(
   Procedure(aHorz, aVert : TNeoBadgeAlignment)
   Begin
   FBadge.SetBadgeAlign(aHorz, aVert);
   End, Self);
End;

Function TNeoBadgeBuilder.MidOnBorder(Const aValue : Boolean) : TNeoBadgeBuilder;
Begin
FBadge.MidOnBorder(aValue);
Result := Self;
End;

Function TNeoBadgeBuilder.Color(Const aValue : TAlphaColor) : TNeoBadgeBuilder;
Begin
If aValue <> TAlphaColorRec.Null Then
   FBadge.Background.Color(aValue).Done;
Result := Self;
End;

Function TNeoBadgeBuilder.TextColor(Const aValue : TAlphaColor) : TNeoBadgeBuilder;
Begin
If aValue <> TAlphaColorRec.Null Then
   FBadge.PropTextSettings.FontColor(aValue);
Result := Self;
End;

Function TNeoBadgeBuilder.BorderColor(Const aValue : TAlphaColor) : TNeoBadgeBuilder;
Begin
If aValue <> TAlphaColorRec.Null Then
   FBadge.Background.BorderColor(aValue).Done;
Result := Self;
End;

Function TNeoBadgeBuilder.Thickness(Const aValue : Single) : TNeoBadgeBuilder;
Begin
FBadge.Background.Thickness(aValue).Done;
Result := Self;
End;

Function TNeoBadgeBuilder.Size(Const aValue : Single) : TNeoBadgeBuilder;
Begin
If aValue > 0 Then
   Begin
   FBadge.PropHeight := aValue;
   FBadge.LockSize;
   End;
Result := Self;
End;

Function TNeoBadgeBuilder.Background : TNeoBadgeBackgroundBuilder;
Begin
Result := TNeoBadgeBackgroundBuilder.Create(Self, FBadge);
End;

Function TNeoBadgeBuilder.Text : TNeoTextDefBuilder<TNeoBadgeBuilder>;
Begin
Result := TNeoTextDefBuilder<TNeoBadgeBuilder>.Create(Self, FBadge.PropTextSettings);
End;

Function TNeoBadgeBuilder.Done : TNeoButtonBase;
Begin
Result := FButton;
Free;
End;

{ ============================================================================ }
{ TNeoBadgeBackgroundBuilder }
{ ============================================================================ }

Constructor TNeoBadgeBackgroundBuilder.Create(aBuilder : TNeoBadgeBuilder; aBadge : TNeoBadge);
Begin
Inherited Create;
FBuilder := aBuilder;
FBadge   := aBadge;
End;

Function TNeoBadgeBackgroundBuilder.Color(Const aV : TAlphaColor) : TNeoBadgeBackgroundBuilder;
Begin
FBadge.Background.Color(aV).Done;
Result := Self;
End;

Function TNeoBadgeBackgroundBuilder.BorderColor(Const aV : TAlphaColor) : TNeoBadgeBackgroundBuilder;
Begin
FBadge.Background.BorderColor(aV).Done;
Result := Self;
End;

Function TNeoBadgeBackgroundBuilder.Thickness(Const aV : Single) : TNeoBadgeBackgroundBuilder;
Begin
FBadge.Background.Thickness(aV).Done;
Result := Self;
End;

Function TNeoBadgeBackgroundBuilder.BorderSize(Const aV : Single) : TNeoBadgeBackgroundBuilder;
Begin
Result := Thickness(aV);
End;

Function TNeoBadgeBackgroundBuilder.Radius(Const aV : Single) : TNeoBadgeBackgroundBuilder;
Begin
FBadge.Background.Radius(aV).Done;
Result := Self;
End;

Function TNeoBadgeBackgroundBuilder.Done : TNeoBadgeBuilder;
Begin
Result := FBuilder;
Free;
End;

Procedure TNeoButtonBase.ApplyThemeBadge(Const aBadgeSpec : TNeoBadgeSpec);
Var
   LBadgeSpec  : TNeoBadgeSpec;
   LRoleDef    : TNeoRoleDefinition;
   LNormalSpec : TNeoBadgeSpec;
Begin
If FBadge = Nil Then Exit;
LRoleDef    := NeoTheme.ActiveRole(FRole);
LBadgeSpec  := aBadgeSpec;
LNormalSpec := GetButtonSpec.Normal.Badge;

If LBadgeSpec.Color = TAlphaColors.Null Then
   Begin
   If LNormalSpec.Color <> TAlphaColors.Null Then
      LBadgeSpec.Color := LNormalSpec.Color
   Else If LRoleDef.Badges.Color <> TAlphaColors.Null Then
      LBadgeSpec.Color := LRoleDef.Badges.Color;
   End;

If LBadgeSpec.TextColor = TAlphaColors.Null Then
   Begin
   If LNormalSpec.TextColor <> TAlphaColors.Null Then
      LBadgeSpec.TextColor := LNormalSpec.TextColor
   Else If LRoleDef.Badges.TextColor <> TAlphaColors.Null Then
      LBadgeSpec.TextColor := LRoleDef.Badges.TextColor;
   End;

If LBadgeSpec.BorderColor = TAlphaColors.Null Then
   Begin
   If (LNormalSpec.BorderColor <> TAlphaColors.Null) And (LNormalSpec.Thickness > 0) Then
      Begin
      LBadgeSpec.BorderColor := LNormalSpec.BorderColor;
      If LBadgeSpec.Thickness <= 0 Then
         LBadgeSpec.Thickness := LNormalSpec.Thickness;
      End;
   End;

If (LBadgeSpec.Thickness <= 0) Or (LBadgeSpec.BorderColor = TAlphaColors.Null) Then
   Begin
   LBadgeSpec.Thickness   := 0;
   LBadgeSpec.BorderColor := TAlphaColors.Null;
   End;

If LBadgeSpec.Size <= 0 Then
   Begin
   If LNormalSpec.Size > 0 Then
      LBadgeSpec.Size := LNormalSpec.Size
   Else If LRoleDef.Badges.Size > 0 Then
      LBadgeSpec.Size := LRoleDef.Badges.Size;
   End;

If LBadgeSpec.FontSize <= 0 Then
   Begin
   If LNormalSpec.FontSize > 0 Then
      LBadgeSpec.FontSize := LNormalSpec.FontSize
   Else If LRoleDef.Badges.FontSize > 0 Then
      LBadgeSpec.FontSize := LRoleDef.Badges.FontSize;
   End;

If (LBadgeSpec.Color <> TAlphaColors.Null) And (Not TBadgeCracker(FBadge).FLockFill) Then
   TBadgeCracker(FBadge).FBgColor := LBadgeSpec.Color;

If (LBadgeSpec.TextColor <> TAlphaColors.Null) And (Not FBadge.PropTextSettings.PropThemeColorLocked) Then
   FBadge.PropTextSettings.PropFontColor := LBadgeSpec.TextColor;

If Not TBadgeCracker(FBadge).FLockBorderColor Then
   TBadgeCracker(FBadge).FBdColor := LBadgeSpec.BorderColor;

If Not TBadgeCracker(FBadge).FLockBorderWidth Then
   Begin
   TBadgeCracker(FBadge).FBdWidth := LBadgeSpec.Thickness;
   If (LBadgeSpec.Thickness > 0) And (LBadgeSpec.BorderColor <> TAlphaColors.Null) Then
      TBadgeCracker(FBadge).FBdStyle := TBrushKind.Solid
   Else
      TBadgeCracker(FBadge).FBdStyle := TBrushKind.None;
   End;

If (LBadgeSpec.Size > 0) And (Not FBadge.PropLockSize) Then
   FBadge.PropHeight := LBadgeSpec.Size;

If (LBadgeSpec.FontSize > 0) And (Not FBadge.PropTextSettings.PropThemeSizeLocked) Then
   FBadge.PropTextSettings.PropFontSize := LBadgeSpec.FontSize;

TBadgeCracker(FBadge).FBuffer := Nil;
TBadgeCracker(FBadge).Resize;
TBadgeCracker(FBadge).MarkDirty;
TBadgeCracker(FBadge).Invalidate(FBadge);
End;

Function TNeoButtonBase.HasBadge : Boolean;
Begin
Result := (FBadge <> Nil) And (FBadge.PropTextSettings.PropText <> '') And
          (FBadge.PropTextSettings.PropText <> 'ISCoreText');
End;

Function TNeoButtonBase.GetBadge : TNeoBadge;
Begin
If FBadge = Nil Then
   Begin
   FBadge := TNeoBadge.Create;
   FBadge.HitTest(False);
   FBadge.PropIsButtonBadge := True;
   FBadge.SetRole(FRole);
   FBadge.PropParent := Self;
   FBadge.Visible(False);
   ApplyThemeBadge(GetVisualState.Badge);
   End;
Result := FBadge;
End;

Function TNeoButtonBase.Badge : TNeoBadgeBuilder;
Begin
Result := TNeoBadgeBuilder.Create(Self, GetBadge);
End;

Procedure TNeoButtonBase.Resize;
Begin
Inherited;
If FBadge <> Nil Then TBadgeCracker(FBadge).Resize;
End;

Procedure TNeoButtonBase.SetAccent(Const aValue : Boolean);
Begin
If FAccent <> aValue Then
   Begin
   FAccent := aValue;
   If aValue Then
      FRole := TNeoRole.nrAccent
   Else
      FRole := TNeoRole.nrPrimary;
   ApplyTheme;
   End;
End;

Function TNeoButtonBase.GetIsPressed : Boolean;
Begin
Result := FIsPressed Or FPressed;
End;

Procedure TNeoButtonBase.SetStayPressed(Const aValue : Boolean);
Begin
If FStayPressed <> aValue Then
   Begin
   FStayPressed := aValue;
   If (Not FStayPressed) And FPressed Then
      SetPressed(False);
   End;
End;

Procedure TNeoButtonBase.SetPressed(Const aValue : Boolean);
Begin
If FPressed <> aValue Then
   Begin
   FPressed := aValue;
   UpdateThemeRole;
   If Assigned(FOnPressedChange) Then
      FOnPressedChange(Self, FPressed);
   End;
End;

Function TNeoButtonBase.StayPressed(Const aValue : Boolean = True) : TNeoButtonBase;
Begin
SetStayPressed(aValue);
Result := Self;
End;

Function TNeoButtonBase.Pressed(Const aValue : Boolean = True) : TNeoButtonBase;
Begin
SetPressed(aValue);
Result := Self;
End;

Function TNeoButtonBase.OnPressed(Const aProc : TProc<TNeoButtonBase, Boolean>) : TNeoButtonBase;
Begin
FOnPressedChange := aProc;
Result           := Self;
End;

Function TNeoButtonBase.Enabled(Const aValue : Boolean = True) : TNeoButtonBase;
Begin
PropEnabled := aValue;
Result      := Self;
End;

Procedure TNeoButtonBase.DoEnabledChanged;
Begin
Inherited DoEnabledChanged;
If Not PropEnabled Then
   Begin
   FIsPressed := False;
   FIsHovered := False;
   End;
UpdateThemeRole;
End;

Function TNeoButtonBase.Accent(Const aValue : Boolean = True) : TNeoButtonBase;
Begin
SetAccent(aValue);
Result := Self;
End;

Function TNeoButtonBase.GetButtonSpec : TNeoButtonThemeSpec;
Begin
Result := NeoTheme.ActiveRole(FRole).Buttons;
End;

Function TNeoButtonBase.GetVisualState : TNeoButtonVisualState;
Var
   LSpec : TNeoButtonThemeSpec;
Begin
LSpec := GetButtonSpec;
If Not PropEnabled Then
   Result := LSpec.Disabled
Else If FIsPressed Or FPressed Then
   Result := LSpec.Pressed
Else If FIsHovered Then
   Result := LSpec.Hover
Else
   Result := LSpec.Normal;
End;

Procedure TNeoButtonBase.ApplyThemeColors;
Var
   LMotionSpec : TNeoSpringSpec;
   LState      : TNeoButtonVisualState;
   LElev       : Single;
Begin
If FInApplyTheme Then Exit;
FInApplyTheme := True;
Try
   Inherited ApplyThemeColors;
   LState := GetVisualState;

   If FUseThemeBackground And (Not FLockFill) Then
      Begin
      If (NeoTheme.Style In [TNeoThemeStyle.tsClaymorphism, TNeoThemeStyle.tsNeumorphism]) And
         (FIsPressed Or FPressed) Then
         FBgColor := GetButtonSpec.Normal.Background.Color
      Else
         FBgColor := LState.Background.Color;
      End;

   If FUseThemeBorder Then
      Begin
      If Not FLockBorderColor Then
         FBdColor := LState.Background.BorderColor;
      If Not FLockBorderWidth Then
         Begin
         FBdWidth := LState.Background.Thickness;
         If (LState.Background.Thickness > 0) And (FBdColor <> TAlphaColors.Null) Then
            FBdStyle := TBrushKind.Solid
         Else
            FBdStyle := TBrushKind.None;
         End;
      End;

   If FUseThemeShadows And (Not FLockShadow) Then
      Begin
      { A receita Pressed zera a elevação. No Neu o clique usa a altura do estado normal. }
      LElev := LState.Background.Elevation;
      If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And (FIsPressed Or FPressed) Then
         LElev := GetButtonSpec.Normal.Background.Elevation;
      ApplyShadowSpec(LState.Shadow, LElev);
      End
   Else If (Not FUseThemeShadows) And (Not FLockShadow) Then
      Begin
      SetLength(FShadows, 0);
      FElevation       := TNeoElevation.evNone;
      FCustomElevation := 0;
      End;

   If FUseThemeBackground And (Not FLockRadius) Then
      Begin
      If Not LState.Background.Corners.IsEmpty Then
         Begin
         FBgRadiusTL := LState.Background.Corners.TopLeft;
         FBgRadiusTR := LState.Background.Corners.TopRight;
         FBgRadiusBR := LState.Background.Corners.BottomRight;
         FBgRadiusBL := LState.Background.Corners.BottomLeft;
         End
      Else
         Begin
         FBgRadiusTL := LState.Background.Radius;
         FBgRadiusTR := LState.Background.Radius;
         FBgRadiusBR := LState.Background.Radius;
         FBgRadiusBL := LState.Background.Radius;
         End;
      OnRadiusChanged;
      FBuffer := Nil;
      MarkDirty;
      End;

   If Assigned(FSpringEngine) Then
      Begin
      LMotionSpec := TNeoThemeManager.Instance.Theme.Motion.Expressive.FastSpatial;
      FSpringEngine.Setup(LMotionSpec.Stiffness, LMotionSpec.Damping, 1.0);
      End;

   If FBadge <> Nil Then
      Begin
      ApplyThemeBadge(LState.Badge);
      End;
Finally
   FInApplyTheme := False;
   End;
End;

Function TNeoButtonBase.ResolveRenderBgColor : TAlphaColor;
Var
   LState : TNeoButtonVisualState;
Begin
If FLockFill Or (Not FUseTheme) Or (Not FUseThemeBackground) Then
   Begin
   Result := Inherited ResolveRenderBgColor;
   If (FIsPressed Or FPressed) And (Result <> TAlphaColors.Null) And
      Not (NeoTheme.Style In [TNeoThemeStyle.tsClaymorphism, TNeoThemeStyle.tsNeumorphism]) Then
      Result := NeoTheme.PressedFill(Result);
   Exit;
   End;

If (NeoTheme.Style In [TNeoThemeStyle.tsClaymorphism, TNeoThemeStyle.tsNeumorphism]) And
   (FIsPressed Or FPressed) Then
   LState := GetButtonSpec.Normal
Else
   LState := GetVisualState;
{ Tema soberano: devolve exatamente a cor configurada para o estado (inclusive Null = transparente). }
Result := LState.Background.Color;
End;

Function TNeoButtonBase.PaintNeumorphismOuterShadow(Const aCanvas : ISkCanvas) : Boolean;
Var
   LRect    : TRectF;
   LTL, LTR : Single;
   LBR, LBL : Single;
   LBg      : TAlphaColor;
Begin
Result := False;
If (Not FUseTheme) Or (FBgGradient <> Nil) Then Exit;
LBg := ResolveRenderBgColor;
If LBg = TAlphaColors.Null Then Exit;
If (PropWidth <= 0) Or (PropHeight <= 0) Then Exit(True);

If Not (FIsPressed Or FPressed) Then
   Begin
   LRect := RectF(0, 0, PropWidth, PropHeight);
   LTL   := FBgRadiusTL;
   LTR   := FBgRadiusTR;
   LBR   := FBgRadiusBR;
   LBL   := FBgRadiusBL;
   If (LTL <= 0) And (LTR <= 0) And (LBR <= 0) And (LBL <= 0) Then
      Begin
      LTL := 12.0; LTR := 12.0; LBR := 12.0; LBL := 12.0;
      End;
   TNeoNeu.DrawRaisedShadowsOnly(aCanvas, LRect, LTL, LTR, LBR, LBL, TNeoNeuDepth.ndNormal);
   End;
Result := True;
End;

Function TNeoButtonBase.PaintNeumorphismBackground(Const aCanvas : ISkCanvas) : Boolean;
Var
   LRect      : TRectF;
   LTL, LTR   : Single;
   LBR, LBL   : Single;
   LPressed   : Boolean;
   LBg        : TAlphaColor;
   LFillColor : TAlphaColor;
   LSurface   : TNeoNeuSurface;
Begin
Result := False;
If (Not FUseTheme) Or (FBgGradient <> Nil) Then Exit;
LBg := ResolveRenderBgColor;
If LBg = TAlphaColors.Null Then Exit;
If (PropWidth <= 0) Or (PropHeight <= 0) Then Exit(True);

LRect := RectF(0, 0, PropWidth, PropHeight);
LTL   := FBgRadiusTL;
LTR   := FBgRadiusTR;
LBR   := FBgRadiusBR;
LBL   := FBgRadiusBL;
If (LTL <= 0) And (LTR <= 0) And (LBR <= 0) And (LBL <= 0) Then
   Begin
   LTL := 12.0; LTR := 12.0; LBR := 12.0; LBL := 12.0;
   End;

LPressed := FIsPressed Or FPressed;
LSurface := TNeoNeuSurface.nsFlat;
If FLockFill Or (Not FUseThemeBackground) Then
   Begin
   LFillColor := LBg;
   LSurface   := TNeoNeuSurface.nsConvex;
   End
Else If (FRole = TNeoRole.nrAccent) And NeoTheme.Neumorphism.AccentFill Then
   LFillColor := TNeoNeu.ActiveAccentColor
Else
   LFillColor := TAlphaColors.Null;

If LPressed Then
   Begin
   If LFillColor <> TAlphaColors.Null Then
      TNeoNeu.DrawInsetRect(aCanvas, LRect, LTL, LTR, LBR, LBL, TNeoNeuDepth.ndNormal, LFillColor, 0.92)
   Else
      TNeoNeu.DrawInsetRect(aCanvas, LRect, LTL, LTR, LBR, LBL, TNeoNeuDepth.ndNormal, TNeoNeu.ActiveTokens.Surface, 1.0);
   End
Else If FExternalShadowHandled Then
   TNeoNeu.DrawRaisedSurfaceOnly(aCanvas, LRect, LTL, LTR, LBR, LBL, LSurface, LFillColor)
Else
   TNeoNeu.DrawRaisedRect(aCanvas, LRect, LTL, LTR, LBR, LBL, TNeoNeuDepth.ndNormal, LSurface, LFillColor);
Result := True;
End;

Procedure TNeoButtonBase.UpdateThemeRole;
Begin
If NeoTheme.Style In [TNeoThemeStyle.tsClaymorphism, TNeoThemeStyle.tsNeumorphism] Then
   SetStylePressed(FIsPressed Or FPressed)
Else If FStylePressed Then
   SetStylePressed(False);
FBuffer := Nil;
ApplyThemeColors;
MarkDirty;
End;

Procedure TNeoButtonBase.OnRadiusChanged;
Begin
Inherited;
// Só atualizamos os âncoras se não estivermos no meio de um clique/animação.
// Isso blinda as âncoras contra resets vindos do Tema ou Badges durante o morphing.
If Not FIsPressed Then
   Begin
   FBaseTL := FBgRadiusTL; FBaseTR := FBgRadiusTR;
   FBaseBR := FBgRadiusBR; FBaseBL := FBgRadiusBL;
   FAnchorsSaved := True;
   End;
End;

Procedure TNeoButtonBase.OnSpringPhysicsChanged(const aValue: Single);
Var
   LFactor        : Single;
   LRadiusChanged : Boolean;
Begin
{ M3 Expressive Scale Bouncy & Shape Morphing }
Transform.Reset
         .Pivot(0.5, 0.5)
         .Scale(aValue)
         .Done;
// State Morphing: Enquadrando os lados conforme a mola afunda
LRadiusChanged := False;
If (NeoTheme.Style <> TNeoThemeStyle.tsNeumorphism) And
   FAnchorsSaved And ((FBaseTL > 0) Or (FBaseTR > 0) Or (FBaseBR > 0) Or (FBaseBL > 0)) Then
   Begin
   // aValue flutua em aprox. 1.0 a 0.92. (1.0 - 0.92) * 12.5 = 1.0 -> 0.0 multi
   LFactor := Max(0.1, 1.0 - ((1.0 - aValue) * 8.0));
   FBgRadiusTL := FBaseTL * LFactor;
   FBgRadiusTR := FBaseTR * LFactor;
   FBgRadiusBR := FBaseBR * LFactor;
   FBgRadiusBL := FBaseBL * LFactor;
   LRadiusChanged := True;
   End;
// Só invalida buffer se o radius realmente mudou; escala pura preserva FBuffer
If LRadiusChanged Then
   MarkDirty
Else
   InvalidateVisual;
End;

Procedure TNeoButtonBase.OnSpringPhysicsStopped;
Begin
If FAnchorsSaved Then
   Begin
   // Garante recuperação absoluta da Geometria Original (Morphing End)
   If Abs(FSpringEngine.Goal - 1.0) < 0.01 Then
      Begin
      FBgRadiusTL := FBaseTL; FBgRadiusTR := FBaseTR;
      FBgRadiusBR := FBaseBR; FBgRadiusBL := FBaseBL;
      FBuffer     := Nil; // Limpa o buffer Skia para forçar o redesenho com a geometria restaurada
      MarkDirty;
      End;
   End;
End;

Procedure TNeoButtonBase.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
If Not PropEnabled Then Exit;
Inherited;
If aButton = TMouseButton.mbLeft Then
   Begin
   FIsPressed := True;

   // Se por algum motivo as âncoras não foram salvas ainda (ex: criação dinâmica muito rápida), salvamos agora
   If Not FAnchorsSaved Then
      Begin
      FBaseTL := FBgRadiusTL; FBaseTR := FBgRadiusTR;
      FBaseBR := FBgRadiusBR; FBaseBL := FBgRadiusBL;
      FAnchorsSaved := True;
      End;

   UpdateThemeRole;

   // Expressive M3 Bouncy: Afunda elásticamente
   If Assigned(FSpringEngine) Then
      Begin
      If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
         FSpringEngine.AnimateTo(0.97)
      Else
         FSpringEngine.AnimateTo(0.92);
      End;
   End;
End;

Procedure TNeoButtonBase.DoRipple(Const aX, aY : Single);
Var
   LMaxRad : Single;
Begin
{ O círculo é a resposta do Flat. Neu e Clay já respondem pelo desenho. }
If NeoTheme.Style <> TNeoThemeStyle.tsFlat Then Exit;
FLastRippleTick := TThread.GetTickCount;
// Cancela ripple anterior se ainda estiver rodando
If FRippleAniID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FRippleAniID);
   FRippleAniID := -1;
   End;

// Dispara o Ripple Nativo Skia
If (aX = 0) And (aY = 0) Then
   Begin
   FRippleX := PropWidth / 2;
   FRippleY := PropHeight / 2;
   End
Else
   Begin
   FRippleX := aX;
   FRippleY := aY;
   End;
FRippleAlpha := 0.4;
If FRipplePaint = Nil Then
   Begin
   FRipplePaint           := TSkPaint.Create;
   FRipplePaint.Style     := TSkPaintStyle.Fill;
   FRipplePaint.AntiAlias := True;
   End;
LMaxRad      := Sqrt(Sqr(PropWidth) + Sqr(PropHeight));

FRippleAniID := TNeoAnimator.Setup
   .StartFrom  (Single(0))
   .FinishAt   (LMaxRad)
   .Duration   (0.4)
   .AnimateFloat(
      Procedure(aIt : Integer; aVal : Single)
      Begin
      FRippleRad   := aVal;
      FRippleAlpha := 0.4 * (1 - (aVal / LMaxRad));
      InvalidateVisual;
      End)
   .OnFinish(
      Procedure
      Begin
      FRippleAlpha := 0;
      FRippleAniID := 0;
      FRipplePaint := Nil;
      InvalidateVisual;
      End)
   .Start;
End;

Procedure TNeoButtonBase.DoClick(Const aX, aY : Single);
Begin
If Not PropEnabled Then Exit;
If FStayPressed Then
   SetPressed(Not FPressed);
Inherited;
End;

procedure TNeoButtonBase.DoLongClick(const aX, aY: Single);
Begin
If Not PropEnabled Then Exit;
Inherited;
// Dispara o Ripple imediatamente ao reconhecer o LongClick
// e sinaliza o MouseUp para não duplicar o efeito
FWasLongClick := True;
DoRipple(aX, aY);
End;

Procedure TNeoButtonBase.ReleasePress;
Begin
FIsDown       := False;
FIsPressed    := False;
FIsHovered    := False;
FWasLongClick := False;
UpdateThemeRole;
If Assigned(FSpringEngine) Then FSpringEngine.AnimateTo(1.0);
MarkDirty;
End;

Function TNeoButtonBase.OutsideBounds(Const aX, aY : Single) : Boolean;
Begin
Result := (aX < 0) Or (aY < 0) Or (aX > PropWidth) Or (aY > PropHeight);
End;

Procedure TNeoButtonBase.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
Begin
Inherited;
If FIsPressed And OutsideBounds(aX, aY) Then
   ReleasePress;
End;

Procedure TNeoButtonBase.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
Begin
If aType = TNeoTouchType.ttCancel Then
   Begin
   ReleasePress;
   If Assigned(PropOnMouseLeave) Then
      PropOnMouseLeave(Self);
   End;
Inherited;
End;

Procedure TNeoButtonBase.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
If Not PropEnabled Then Exit;
If (aButton = TMouseButton.mbLeft) And OutsideBounds(aX, aY) Then
   Begin
   ReleasePress;
   If Assigned(PropOnMouseUp) Then
      PropOnMouseUp(Self, aButton, aShift, aX, aY);
   Exit;
   End;
Inherited;
If aButton = TMouseButton.mbLeft Then
   Begin
   If FIsPressed Then
      Begin
      If FWasLongClick Then
         FWasLongClick := False
      Else
         DoRipple(aX, aY);
      End;

   FIsPressed := False;
   FIsHovered := Not OutsideBounds(aX, aY);
   UpdateThemeRole;

   If Assigned(FSpringEngine) Then FSpringEngine.AnimateTo(1.0);

   MarkDirty;
   End;
End;

Procedure TNeoButtonBase.MouseEnter(Const aX, aY  : Single);
Begin
If Not PropEnabled Then Exit;
Inherited;
FIsHovered := True;
UpdateThemeRole;
MarkDirty;
End;

Procedure TNeoButtonBase.MouseLeave(Const aX, aY  : Single);
Begin
Inherited;
FIsHovered := False;
If FIsPressed Then
   ReleasePress
Else
   Begin
   UpdateThemeRole;
   MarkDirty;
   End;
End;

Procedure TNeoButtonBase.PaintMidground(const aCanvas: ISkCanvas);
Var
   LColor : TAlphaColor;
Begin
If (PropWidth <= 2) Or (PropHeight <= 2) Then Exit;

aCanvas.Save;
Try
   // Reduz 1px (comportamento de Inflate -1) para esconder o vazamento do antialiasing nas bordas do botão
   aCanvas.Translate(PropWidth / 2, PropHeight / 2);
   aCanvas.Scale((PropWidth - 2) / PropWidth, (PropHeight - 2) / PropHeight);
   aCanvas.Translate(-PropWidth / 2, -PropHeight / 2);

   If (FRipplePaint <> Nil) And (FRippleAlpha > 0) And (FRippleRad > 0) Then
      Begin
      aCanvas.Save;
      Try
         If PropPathData <> Nil Then
            aCanvas.ClipPath(PropPathData, TSkClipOp.Intersect, True)
         Else
            aCanvas.ClipRect(TRectF.Create(0, 0, PropWidth, PropHeight), TSkClipOp.Intersect, True);
         If NeoTheme.Mode = TNeoThemeMode.tmDark Then
            LColor := TAlphaColors.White
         Else
            LColor := TAlphaColors.Black;
         LColor               := (LColor And $00FFFFFF) Or (Round(FRippleAlpha * 255) Shl 24);
         FRipplePaint.Color   := LColor;
         aCanvas.DrawCircle(FRippleX, FRippleY, FRippleRad, FRipplePaint);
      Finally
         aCanvas.Restore;
         End;
      End;
Finally
   aCanvas.Restore;
   End;
End;

{ ============================================================================ }
{ TNeoIconButton }
{ ============================================================================ }

Constructor TNeoIconButton.Create;
Begin
{ Defs antes do Inherited: ApplyThemeColors no Widget.Create usa FIconRender. }
FIconRender        := TNeoIconDefinitions.Create(Nil);
FIconDef           := TNeoIconDefinitions.Create(Nil);
FIconDef.OnChanged := IconChanged;
Inherited Create;
PropWidth  := 50;
PropHeight := 50;
End;

Destructor TNeoIconButton.Destroy;
Begin
FIconRender.Free;
FIconDef   .Free;
Inherited Destroy;
End;

Procedure TNeoIconButton.IconChanged(Sender : TObject);
Begin
FPath := TNeoCoreIcon.GetIconPath(FIconDef.PropName);
InvalidateAsset;
If FUseTheme Then
   ApplyThemeColors
Else
   FIconRender.Assign(FIconDef);
Resize;
Realign;
End;

Procedure TNeoIconButton.InvalidateAsset;
Begin
FAssetPath := Nil;
FAssetRect := TRectF.Empty;
End;

Procedure TNeoIconButton.EnsureAsset(Const aRect : TRectF);
Begin
If FPath = Nil Then
   Begin
   FAssetPath := Nil;
   Exit;
   End;
If (FAssetPath <> Nil) And
   SameValue(FAssetRect.Left, aRect.Left, 0.01) And
   SameValue(FAssetRect.Top, aRect.Top, 0.01) And
   SameValue(FAssetRect.Width, aRect.Width, 0.01) And
   SameValue(FAssetRect.Height, aRect.Height, 0.01) Then
   Exit;
FAssetRect := aRect;
FAssetPath := TNeoCoreIcon.GetAsset(FIconRender, aRect, FPath);
End;

Procedure TNeoIconButton.Resize;
Begin
Inherited;
InvalidateAsset;
End;

Procedure TNeoIconButton.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
FIconRender.Assign(FIconDef);
End;

Procedure TNeoIconButton.ApplyThemeColors;
Var
   LState : TNeoButtonVisualState;
Begin
Inherited ApplyThemeColors;
If Not FUseTheme Then Exit;
LState := GetVisualState;
FIconRender.Assign(FIconDef);
FIconRender.ApplyThemeIcon(LState.Icon);

If Not FIconDef.PropThemeColorLocked Then
   FIconRender.PropColor := LState.Icon.Fill;

If Not FIconDef.PropThemeStrokeLocked Then
   FIconRender.PropStrokeColor := LState.Icon.Stroke;

If Not FIconDef.PropThemeThicknessLocked Then
   Begin
   If FIconRender.PropStrokeColor = TAlphaColors.Null Then
      FIconRender.PropThickness := 0
   Else If LState.Icon.Thickness > 0 Then
      FIconRender.PropThickness := LState.Icon.Thickness
   Else
      FIconRender.PropThickness := 0;
   End;
If (Not FIconDef.PropThemeSizeLocked) And (LState.Icon.Size > 0) Then
   FIconRender.PropSize := LState.Icon.Size;
InvalidateAsset;
End;

Function TNeoIconButton.Accent(Const aValue : Boolean = True) : TNeoIconButton;
Begin
SetAccent(aValue);
Result := Self;
End;

Function TNeoIconButton.StayPressed(Const aValue : Boolean = True) : TNeoIconButton;
Begin
SetStayPressed(aValue);
Result := Self;
End;

Function TNeoIconButton.Pressed(Const aValue : Boolean = True) : TNeoIconButton;
Begin
SetPressed(aValue);
Result := Self;
End;

Function TNeoIconButton.OnPressed(Const aProc : TProc<TNeoButtonBase, Boolean>) : TNeoIconButton;
Begin
FOnPressedChange := aProc;
Result           := Self;
End;

Function TNeoIconButton.Enabled(Const aValue : Boolean = True) : TNeoIconButton;
Begin
PropEnabled := aValue;
Result      := Self;
End;

Procedure TNeoIconButton.PaintForeground(const aCanvas : ISkCanvas);
Var
   LIconRect  : TRectF;
   LIconColor : TAlphaColor;
   LShader    : ISkShader;
Begin
Inherited;
If FPath <> Nil Then
   Begin
   LIconRect := RectF(0, 0, PropWidth, PropHeight);
   EnsureAsset(LIconRect);
   If FAssetPath <> Nil Then
      Begin
      LIconColor := FIconRender.PropColor;
      LShader    := Nil;
      If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And FUseTheme And (Not FIconDef.PropThemeColorLocked) Then
         Begin
         If (FRole = TNeoRole.nrAccent) And NeoTheme.Neumorphism.AccentFill Then
            LIconColor := TAlphaColors.White
         Else If NeoTheme.Neumorphism.IconStyle = TNeoNeuIconStyle.nisEngraved Then
            LShader := TNeoNeu.MakeEngravedIconShader(FAssetPath.Bounds, FIsPressed Or FPressed)
         Else If FIsPressed Or FPressed Then
            LIconColor := TNeoNeu.ActiveAccentColor
         Else
            LIconColor := TNeoNeu.ActiveTokens.IconGradStart;
         End;
      TNeoCoreIcon.DrawIconPath(aCanvas, FAssetPath, LIconColor, PropOpacity, FIconRender.PropThickness, FIconRender.PropStrokeColor, LShader);
      End;
   End;
End;

Function TNeoIconButton.Background : TNeoBackgroundBuilder<TNeoIconButton>; Begin Result := TNeoBackgroundBuilder<TNeoIconButton>.Create(Self); End;
Function TNeoIconButton.Shadow     : TNeoShadowBuilder<TNeoIconButton>;     Begin Result := TNeoShadowBuilder    <TNeoIconButton>.Create(Self); End;
Function TNeoIconButton.Transform  : TNeoTransformBuilder<TNeoIconButton>;  Begin Result := TNeoTransformBuilder <TNeoIconButton>.Create(Self); End;
Function TNeoIconButton.Theme      : TNeoThemeDefBuilder<TNeoIconButton>;   Begin Result := TNeoThemeDefBuilder  <TNeoIconButton>.Create(Self); End;
Function TNeoIconButton.Theme(Const aName : String) : TNeoIconButton; Begin Result := TNeoIconButton(Inherited Theme(aName)); End;
Function TNeoIconButton.Icon       : TNeoIconDefBuilder<TNeoIconButton>;    Begin Result := TNeoIconDefBuilder   <TNeoIconButton>.Create(Self, FIconDef); End;
Function TNeoIconButton.DSLIcon    : TNeoIconDefinitions; Begin Result := FIconDef; End;

Function TNeoIconButton.IconName(const aValue: String): TNeoIconButton;
Begin
FIconDef.PropName := aValue;
Result            := Self;
End;

{ ============================================================================ }
{ TNeoTextButton }
{ ============================================================================ }

Constructor TNeoTextButton.Create;
Begin
FTextDef := TNeoTextDefinitions.Create(Nil);
FTextDef.PropText      := 'Button';
FTextDef.PropHorzAlign := TTextAlign.Center;
FTextDef.PropVertAlign := TTextAlign.Center;
FTextDef.PropFontSize  := 14;
FTextDef.PropFontFamily:= 'Inter';
FTextDef.OnChanged     := TextDefChanged;
Inherited Create;
End;

Destructor TNeoTextButton.Destroy;
Begin
FTextDef.Free;
Inherited Destroy;
End;

Function TNeoTextButton.GetTextSettings : TNeoTextDefinitions;
Begin
Result := FTextDef;
End;

Procedure TNeoTextButton.TextDefChanged(Sender : TObject);
Begin
FParagraph := Nil;
Realign;
End;

Procedure TNeoTextButton.Resize;
Begin
Inherited;
End;

Procedure TNeoTextButton.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
End;

Procedure TNeoTextButton.ApplyThemeColors;
Var
   LState : TNeoButtonVisualState;
Begin
Inherited ApplyThemeColors;
If Not FUseTheme Then Exit;
LState := GetVisualState;
If Assigned(FTextDef) Then
   Begin
   FTextDef.ApplyThemeFont(LState.Text);
   If Not FTextDef.PropThemeColorLocked Then
      Begin
      If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
         Begin
         If (FRole = TNeoRole.nrAccent) And NeoTheme.Neumorphism.AccentFill Then
            FTextDef.PropFontColor := TAlphaColors.White
         Else If FIsPressed Or FPressed Then
            FTextDef.PropFontColor := TNeoNeu.ActiveAccentColor
         Else
            FTextDef.PropFontColor := TNeoNeu.ActiveTokens.TextPrimary;
         End
      Else
         FTextDef.PropFontColor := LState.Text.Color;
      End;
   FParagraph := Nil;
   End;
End;

Function TNeoTextButton.Accent(Const aValue : Boolean = True) : TNeoTextButton;
Begin
SetAccent(aValue);
Result := Self;
End;

Function TNeoTextButton.StayPressed(Const aValue : Boolean = True) : TNeoTextButton;
Begin
SetStayPressed(aValue);
Result := Self;
End;

Function TNeoTextButton.Pressed(Const aValue : Boolean = True) : TNeoTextButton;
Begin
SetPressed(aValue);
Result := Self;
End;

Function TNeoTextButton.OnPressed(Const aProc : TProc<TNeoButtonBase, Boolean>) : TNeoTextButton;
Begin
FOnPressedChange := aProc;
Result           := Self;
End;

Function TNeoTextButton.Enabled(Const aValue : Boolean = True) : TNeoTextButton;
Begin
PropEnabled := aValue;
Result      := Self;
End;

Procedure TNeoTextButton.PaintForeground(const aCanvas: ISkCanvas);
Var
   LRect : TRectF;
   LMargin : Single;
Begin
Inherited;
If Assigned(FTextDef) And (FTextDef.PropText <> '') Then
   Begin
   If FContentMargin >= 0 Then
      LMargin := FContentMargin
   Else
      LMargin := 16;
   LRect := TRectF.Create(LMargin, 0, PropWidth - LMargin, PropHeight);
   
   aCanvas.Save;
   Try
      If PropPathData <> Nil Then
         aCanvas.ClipPath(PropPathData, TSkClipOp.Intersect, True)
      Else
         aCanvas.ClipRect(TRectF.Create(0, 0, PropWidth, PropHeight), TSkClipOp.Intersect, True);
         
      TNeoCoreText.DrawCachedText(aCanvas, FTextDef, LRect, FParagraph, PropOpacity);
   Finally
      aCanvas.Restore;
      End;
   End;
End;

{ ============================================================================ }
{ TNeoIconTextButton }
{ ============================================================================ }

Constructor TNeoIconTextButton.Create;
Begin
{ Defs antes do Inherited: ApplyThemeColors no Widget.Create usa FIconRender. }
FIconRender            := TNeoIconDefinitions.Create(Nil);
FIconDef               := TNeoIconDefinitions.Create(Nil);
FIconDef.OnChanged     := IconChanged;

FTextDef               := TNeoTextDefinitions.Create(Nil);
FTextDef.PropText      := 'Button';
FTextDef.PropHorzAlign := TTextAlign.Center;
FTextDef.PropVertAlign := TTextAlign.Center;
FTextDef.PropFontSize  := 14;
FTextDef.PropFontFamily:= 'Inter';
FTextDef.OnChanged     := TextDefChanged;

Inherited Create;
PropTextAlign  := TNeoButtonAlignText.Right;
PropSpacing    := 8;
PropWidth      := 140;

Resize;
End;

Destructor TNeoIconTextButton.Destroy;
Begin
FIconRender.Free;
FIconDef.Free;
FTextDef.Free;
Inherited Destroy;
End;

Procedure TNeoIconTextButton.IconChanged(Sender : TObject);
Begin
FPath := TNeoCoreIcon.GetIconPath(FIconDef.PropName);
InvalidateAsset;
If FUseTheme Then
   ApplyThemeColors
Else
   FIconRender.Assign(FIconDef);
Resize;
Realign;
End;

Procedure TNeoIconTextButton.InvalidateAsset;
Begin
FAssetPath := Nil;
FAssetRect := TRectF.Empty;
End;

Procedure TNeoIconTextButton.EnsureAsset(Const aRect : TRectF);
Begin
If FPath = Nil Then
   Begin
   FAssetPath := Nil;
   Exit;
   End;
If (FAssetPath <> Nil) And
   SameValue(FAssetRect.Left, aRect.Left, 0.01) And
   SameValue(FAssetRect.Top, aRect.Top, 0.01) And
   SameValue(FAssetRect.Width, aRect.Width, 0.01) And
   SameValue(FAssetRect.Height, aRect.Height, 0.01) Then
   Exit;
FAssetRect := aRect;
FAssetPath := TNeoCoreIcon.GetAsset(FIconRender, aRect, FPath);
End;

Function TNeoIconTextButton.GetTextSettings : TNeoTextDefinitions;
Begin
Result := FTextDef;
End;

Procedure TNeoIconTextButton.TextDefChanged(Sender : TObject);
Begin
FTextPara := Nil;
Resize;
Realign;
End;

Procedure TNeoIconTextButton.SetPropTextAlign(const aValue : TNeoButtonAlignText);
Begin
If FTextAlign <> aValue Then
   Begin
   FTextAlign := aValue;
   Resize;
   End;
End;

Procedure TNeoIconTextButton.SetPropSpacing(const aValue : Single);
Begin
If FSpacing <> aValue Then
   Begin
   FSpacing := aValue;
   Resize;
   End;
End;

function TNeoIconTextButton.Spacing(const aValue: Single): TNeoIconTextButton;
begin
SetPropSpacing(aValue);
Result := Self;
end;

function TNeoIconTextButton.TextAlign: TNeoButtonTextAlignPicker;
begin
Result := TNeoButtonTextAlignPicker.Create(
   procedure(aValue: TNeoButtonAlignText)
   begin
   SetPropTextAlign(aValue);
   end,
   Self);
end;

{ TNeoButtonTextAlignPicker }

Constructor TNeoButtonTextAlignPicker.Create(aApply: TProc<TNeoButtonAlignText>;
   aBack: TNeoIconTextButton);
Begin
Inherited Create;
FApply := aApply;
FBack  := aBack;
End;

Function TNeoButtonTextAlignPicker.Pick(aValue: TNeoButtonAlignText): TNeoIconTextButton;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoButtonTextAlignPicker.Top: TNeoIconTextButton;
Begin
Result := Pick(TNeoButtonAlignText.Top);
End;

Function TNeoButtonTextAlignPicker.Bottom: TNeoIconTextButton;
Begin
Result := Pick(TNeoButtonAlignText.Bottom);
End;

Function TNeoButtonTextAlignPicker.Left: TNeoIconTextButton;
Begin
Result := Pick(TNeoButtonAlignText.Left);
End;

Function TNeoButtonTextAlignPicker.Right: TNeoIconTextButton;
Begin
Result := Pick(TNeoButtonAlignText.Right);
End;

Procedure TNeoIconTextButton.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
FIconRender.Assign(FIconDef);
End;

Procedure TNeoIconTextButton.ApplyThemeColors;
Var
   LState : TNeoButtonVisualState;
Begin
Inherited ApplyThemeColors;
If Not FUseTheme Then Exit;
LState := GetVisualState;
FIconRender.Assign(FIconDef);
FIconRender.ApplyThemeIcon(LState.Icon);

If Not FIconDef.PropThemeColorLocked Then
   FIconRender.PropColor := LState.Icon.Fill;

If Not FIconDef.PropThemeStrokeLocked Then
   FIconRender.PropStrokeColor := LState.Icon.Stroke;

If Not FIconDef.PropThemeThicknessLocked Then
   Begin
   If FIconRender.PropStrokeColor = TAlphaColors.Null Then
      FIconRender.PropThickness := 0
   Else If LState.Icon.Thickness > 0 Then
      FIconRender.PropThickness := LState.Icon.Thickness
   Else
      FIconRender.PropThickness := 0;
   End;
If (Not FIconDef.PropThemeSizeLocked) And (LState.Icon.Size > 0) Then
   FIconRender.PropSize := LState.Icon.Size;

If Assigned(FTextDef) Then
   Begin
   FTextDef.ApplyThemeFont(LState.Text);
   If Not FTextDef.PropThemeColorLocked Then
      Begin
      If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
         Begin
         If (FRole = TNeoRole.nrAccent) And NeoTheme.Neumorphism.AccentFill Then
            FTextDef.PropFontColor := TAlphaColors.White
         Else If FIsPressed Or FPressed Then
            FTextDef.PropFontColor := TNeoNeu.ActiveAccentColor
         Else
            FTextDef.PropFontColor := TNeoNeu.ActiveTokens.TextPrimary;
         End
      Else
         FTextDef.PropFontColor := LState.Text.Color;
      End;
   FTextPara := Nil;
   End;
End;

Function TNeoIconTextButton.Accent(Const aValue : Boolean = True) : TNeoIconTextButton;
Begin
SetAccent(aValue);
Result := Self;
End;

Function TNeoIconTextButton.StayPressed(Const aValue : Boolean = True) : TNeoIconTextButton;
Begin
SetStayPressed(aValue);
Result := Self;
End;

Function TNeoIconTextButton.Pressed(Const aValue : Boolean = True) : TNeoIconTextButton;
Begin
SetPressed(aValue);
Result := Self;
End;

Function TNeoIconTextButton.OnPressed(Const aProc : TProc<TNeoButtonBase, Boolean>) : TNeoIconTextButton;
Begin
FOnPressedChange := aProc;
Result           := Self;
End;

Function TNeoIconTextButton.Enabled(Const aValue : Boolean = True) : TNeoIconTextButton;
Begin
PropEnabled := aValue;
Result      := Self;
End;

Procedure TNeoIconTextButton.Resize;
Var
   LHorz : TTextAlign;
   LVert : TTextAlign;
Begin
Inherited;
InvalidateAsset;

If Not Assigned(FTextDef) Then Exit;

// Lógica Atômica: Decide o alinhamento final de uma vez para evitar ping-pong de notificações (Stack Overflow)
If Not Assigned(FPath) Then
   Begin
   LHorz := TTextAlign.Center;
   LVert := TTextAlign.Center;
   End
Else
   Begin
   Case FTextAlign Of
      TNeoButtonAlignText.Right  : Begin LHorz := TTextAlign.Leading;   LVert := TTextAlign.Center;   End;
      TNeoButtonAlignText.Left   : Begin LHorz := TTextAlign.Trailing;  LVert := TTextAlign.Center;   End;
      TNeoButtonAlignText.Bottom : Begin LHorz := TTextAlign.Center;    LVert := TTextAlign.Leading;  End;
      TNeoButtonAlignText.Top    : Begin LHorz := TTextAlign.Center;    LVert := TTextAlign.Trailing; End;
      Else
         Begin
         LHorz := TTextAlign.Center;
         LVert := TTextAlign.Center;
         End;
      End;
   End;

FTextDef.PropHorzAlign := LHorz;
FTextDef.PropVertAlign := LVert;
End;

Procedure TNeoIconTextButton.PaintForeground(const aCanvas: ISkCanvas);
Var
   LIconRect   : TRectF;
   LTextRect   : TRectF;
   LIconSize   : Single;
   LIconPad    : Single;
   LCenterX    : Single;
   LCenterY    : Single;
   LMargin     : Single;
   LScale      : Single;
   LReqHeight  : Single;
   LRectW      : Single;
   LRectH      : Single;
   LTextHeight : Single;
   LIconColor  : TAlphaColor;
   LShader     : ISkShader;
Begin
Inherited;

If Assigned(FTextDef) Then
   Begin
   If FContentMargin >= 0 Then
      LMargin := FContentMargin
   Else
      LMargin := FSpacing;

   LCenterX := PropWidth / 2;
   LCenterY := PropHeight / 2;

   If FTextDef.PropText = '' Then
      Begin
      LIconSize := Min(PropWidth, PropHeight);
      LIconRect := RectF(LCenterX - (LIconSize / 2), LCenterY - (LIconSize / 2), LCenterX + (LIconSize / 2), LCenterY + (LIconSize / 2));
      LTextRect := TRectF.Empty;
      End
   Else
   If Not Assigned(FPath) Then
      Begin
      LIconRect := TRectF.Empty;
      LTextRect := RectF(FSpacing, 0, PropWidth - FSpacing, PropHeight);
      End
   Else
      Begin
      Case FTextAlign Of
         TNeoButtonAlignText.Right: // Texto à Direita, Ícone à Esquerda: compensa folga interna do LIconRect
            Begin
            LIconSize := Min(PropHeight, Max(0, PropWidth - LMargin - (FSpacing * 2)));
            LIconPad  := (LIconSize - (LIconSize * EnsureRange(FIconRender.PropSize, 0.1, 1.0))) * 0.5;
            LIconRect := RectF(LMargin - LIconPad, LCenterY - (LIconSize / 2), LMargin - LIconPad + LIconSize, LCenterY + (LIconSize / 2));
            LTextRect := RectF(LIconRect.Right - LIconPad + FSpacing, 0, PropWidth - LMargin, PropHeight);
            End;
         TNeoButtonAlignText.Left:  // Texto à Esquerda, Ícone à Direita: compensa folga interna do LIconRect
            Begin
            LIconSize := Min(PropHeight, Max(0, PropWidth - LMargin - (FSpacing * 2)));
            LIconPad  := (LIconSize - (LIconSize * EnsureRange(FIconRender.PropSize, 0.1, 1.0))) * 0.5;
            LIconRect := RectF(PropWidth - LMargin - LIconSize + LIconPad, LCenterY - (LIconSize / 2), PropWidth - LMargin + LIconPad, LCenterY + (LIconSize / 2));
            LTextRect := RectF(LMargin, 0, LIconRect.Left + LIconPad - FSpacing, PropHeight);
            End;
         TNeoButtonAlignText.Bottom: // Texto Embaixo, Ícone no Topo
            Begin
            LTextHeight := Max(FTextDef.PropFontSize * 1.25, 12.0);
            If FContentMargin >= 0 Then
               LMargin := FContentMargin
            Else
               LMargin := Min(FSpacing, 4.0);
            LTextRect := RectF(FSpacing, PropHeight - LTextHeight - LMargin, PropWidth - FSpacing, PropHeight - LMargin);
            LIconRect := RectF(0, LMargin, PropWidth, Max(LMargin, LTextRect.Top - Min(FSpacing, 4.0)));
            { A NaviBar é quem usa o texto embaixo. Sobe 2 pontos sem encolher o ícone. }
            LTextRect.Offset(0, -2);
            End;
         TNeoButtonAlignText.Top:    // Texto Em Cima, Ícone em Baixo
            Begin
            LTextHeight := Max(FTextDef.PropFontSize * 1.25, 12.0);
            If FContentMargin >= 0 Then
               LMargin := FContentMargin
            Else
               LMargin := Min(FSpacing, 4.0);
            LTextRect := RectF(FSpacing, LMargin, PropWidth - FSpacing, LMargin + LTextHeight);
            LIconRect := RectF(0, Min(PropHeight - LMargin, LTextRect.Bottom + Min(FSpacing, 4.0)), PropWidth, PropHeight - LMargin);
            End;
         Else
            Begin
            LIconRect := TRectF.Empty;
            LTextRect := TRectF.Empty;
            End;
         End;
      End;

   aCanvas.Save;
   Try
      // Clipping de segurança rigoroso atrelado ao Shape ou Box limítrofe
      If PropPathData <> Nil Then
         aCanvas.ClipPath(PropPathData, TSkClipOp.Intersect, True)
      Else
         aCanvas.ClipRect(TRectF.Create(0, 0, PropWidth, PropHeight), TSkClipOp.Intersect, True);

      If Assigned(FPath) Then
         Begin
         EnsureAsset(LIconRect);
         If FAssetPath <> Nil Then
            Begin
            LIconColor := FIconRender.PropColor;
            LShader    := Nil;
            If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And FUseTheme And
               FUseThemeBackground And (Not FLockFill) And (Not FIconDef.PropThemeColorLocked) Then
               Begin
               If (FRole = TNeoRole.nrAccent) And NeoTheme.Neumorphism.AccentFill Then
                  LIconColor := TAlphaColors.White
               Else If NeoTheme.Neumorphism.IconStyle = TNeoNeuIconStyle.nisEngraved Then
                  LShader := TNeoNeu.MakeEngravedIconShader(FAssetPath.Bounds, FIsPressed Or FPressed)
               Else If FIsPressed Or FPressed Then
                  LIconColor := TNeoNeu.ActiveAccentColor
               Else
                  LIconColor := TNeoNeu.ActiveTokens.IconGradStart;
               End;
            TNeoCoreIcon.DrawIconPath(aCanvas, FAssetPath, LIconColor, PropOpacity, FIconRender.PropThickness, FIconRender.PropStrokeColor, LShader);
            End;
         End;

      If (FTextDef.PropText <> '') And (LTextRect.Height > 0) And (LTextRect.Width > 0) Then
         Begin
         aCanvas.Save;
         Try
            LReqHeight := FTextDef.PropFontSize * 1.2;
            LScale := 1.0;
            If LReqHeight > LTextRect.Height Then
               LScale := LTextRect.Height / LReqHeight;

            If LScale < 1.0 Then
               Begin
               aCanvas.Translate(LTextRect.Left + LTextRect.Width / 2, LTextRect.Top + LTextRect.Height / 2);
               aCanvas.Scale(LScale, LScale);
               aCanvas.Translate(-(LTextRect.Left + LTextRect.Width / 2), -(LTextRect.Top + LTextRect.Height / 2));

               LRectW := LTextRect.Width / LScale;
               LRectH := LTextRect.Height / LScale;
               LTextRect := RectF(
                  LTextRect.Left + (LTextRect.Width - LRectW) / 2,
                  LTextRect.Top + (LTextRect.Height - LRectH) / 2,
                  LTextRect.Left + (LTextRect.Width + LRectW) / 2,
                  LTextRect.Top + (LTextRect.Height + LRectH) / 2);
               End;
            TNeoCoreText.DrawCachedText(aCanvas, FTextDef, LTextRect, FTextPara, PropOpacity);
         Finally
            aCanvas.Restore;
            End;
         End;
   Finally
      aCanvas.Restore;
      End;
   End;
End;

{ ============================================================================ }
{ TNeoTextButton Builders }
{ ============================================================================ }
Function TNeoTextButton.Background : TNeoBackgroundBuilder<TNeoTextButton>; Begin Result := TNeoBackgroundBuilder<TNeoTextButton>.Create(Self); End;
Function TNeoTextButton.Shadow     : TNeoShadowBuilder<TNeoTextButton>;     Begin Result := TNeoShadowBuilder    <TNeoTextButton>.Create(Self); End;
Function TNeoTextButton.Transform  : TNeoTransformBuilder<TNeoTextButton>;  Begin Result := TNeoTransformBuilder <TNeoTextButton>.Create(Self); End;
Function TNeoTextButton.Text       : TNeoTextDefBuilder<TNeoTextButton>;    Begin Result := TNeoTextDefBuilder   <TNeoTextButton>.Create(Self, GetTextSettings); End;

Function TNeoTextButton.Caption(const aValue: String): TNeoTextButton;
Begin
FTextDef.PropText := aValue;
Result            := Self;
End;

Function TNeoTextButton.Caption(const aLang : TNeoLang; const aValue : String) : TNeoTextButton;
Begin
FTextDef.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoTextButton.Caption(const aItems : Array Of TNeoLangText) : TNeoTextButton;
Begin
FTextDef.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoTextButton.ContentMargin(const aValue: Single): TNeoTextButton;
Begin
FContentMargin := aValue;
Result         := Self;
End;

{ ============================================================================ }
{ TNeoIconTextButton Builders }
{ ============================================================================ }
Function TNeoIconTextButton.Background : TNeoBackgroundBuilder<TNeoIconTextButton>; Begin Result := TNeoBackgroundBuilder<TNeoIconTextButton>.Create(Self); End;
Function TNeoIconTextButton.Shadow     : TNeoShadowBuilder<TNeoIconTextButton>;     Begin Result := TNeoShadowBuilder    <TNeoIconTextButton>.Create(Self); End;
Function TNeoIconTextButton.Transform  : TNeoTransformBuilder<TNeoIconTextButton>;  Begin Result := TNeoTransformBuilder <TNeoIconTextButton>.Create(Self); End;
Function TNeoIconTextButton.Theme      : TNeoThemeDefBuilder<TNeoIconTextButton>;   Begin Result := TNeoThemeDefBuilder <TNeoIconTextButton>.Create(Self); End;
Function TNeoIconTextButton.Theme(Const aName : String) : TNeoIconTextButton; Begin Result := TNeoIconTextButton(Inherited Theme(aName)); End;
Function TNeoIconTextButton.Icon       : TNeoIconDefBuilder<TNeoIconTextButton>;    Begin Result := TNeoIconDefBuilder  <TNeoIconTextButton>.Create(Self, FIconDef); End;
Function TNeoIconTextButton.DSLIcon    : TNeoIconDefinitions; Begin Result := FIconDef; End;
Function TNeoIconTextButton.Text       : TNeoTextDefBuilder<TNeoIconTextButton>;    Begin Result := TNeoTextDefBuilder   <TNeoIconTextButton>.Create(Self, GetTextSettings); End;

Function TNeoIconTextButton.Caption(const aValue: String): TNeoIconTextButton;
Begin
FTextDef.PropText := aValue;
Result := Self;
End;

Function TNeoIconTextButton.Caption(const aLang : TNeoLang; const aValue : String) : TNeoIconTextButton;
Begin
FTextDef.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoIconTextButton.Caption(const aItems : Array Of TNeoLangText) : TNeoIconTextButton;
Begin
FTextDef.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoIconTextButton.IconName(const aValue: String): TNeoIconTextButton;
Begin
  FIconDef.PropName := aValue;
  Result := Self;
End;

Function TNeoIconTextButton.ContentMargin(const aValue: Single): TNeoIconTextButton;
Begin
  FContentMargin := aValue;
  Result := Self;
End;

{ ============================================================================ }
{ TNeoButtonGroupBuilder }
{ ============================================================================ }

constructor TNeoButtonGroupBuilder.Create(aOwner: TNeoButtonGroup);
begin
FOwner := aOwner;
end;

function TNeoButtonGroupBuilder.Style(const aStyle: Integer): TNeoButtonGroupBuilder;
begin
// TODO: Acoplar as customizações de Outline / Tonal M3 Expressive
Result := Self;
end;

function TNeoButtonGroupBuilder.Button: TNeoButtonGroupBtnBuilder;
begin
Result := TNeoButtonGroupBtnBuilder.Create(Self, FOwner);
end;

function TNeoButtonGroupBuilder.Done: TNeoButtonGroup;
begin
FOwner.RefreshCorners;
Result := FOwner;
Free;
end;

function TNeoButtonGroupBuilder.Build(aOwner: TObject = nil): TNeoButtonGroup;
begin
FOwner.RefreshCorners;
If aOwner <> Nil Then TNeoCoreControl(aOwner).Child(FOwner);
Result := FOwner;
end;

{ ============================================================================ }
{ TNeoButtonGroupBtnBuilder }
{ ============================================================================ }

constructor TNeoButtonGroupBtnBuilder.Create(aParent: TNeoButtonGroupBuilder; aGroup: TNeoButtonGroup);
begin
FParentBuilder := aParent;
FButton := TNeoIconTextButton.Create;
// Flex / Proporção no Motor de Stack do M3 para preencher uniformemente
FButton.PropWidth := 10;
FButton.HitTest(True);
aGroup.Stack.AddChild(FButton);
end;

function TNeoButtonGroupBtnBuilder.Icon(const aIconDef: TNeoIconDefinitions): TNeoButtonGroupBtnBuilder;
begin
// Caso houvesse atribuição direta `FButton.PropIcon := aIconDef`
Result := Self;
end;

function TNeoButtonGroupBtnBuilder.IconName(const aValue: String): TNeoButtonGroupBtnBuilder;
begin
FButton.IconName(aValue);
Result := Self;
end;

function TNeoButtonGroupBtnBuilder.Text(const aStr: String): TNeoButtonGroupBtnBuilder;
begin
FButton.Caption(aStr);
Result := Self;
end;

function TNeoButtonGroupBtnBuilder.Text(const aLang : TNeoLang; const aStr : String) : TNeoButtonGroupBtnBuilder;
begin
FButton.Caption(aLang, aStr);
Result := Self;
end;

function TNeoButtonGroupBtnBuilder.Text(const aItems : Array Of TNeoLangText) : TNeoButtonGroupBtnBuilder;
begin
FButton.Caption(aItems);
Result := Self;
end;

function TNeoButtonGroupBtnBuilder.Caption(const aStr: String): TNeoButtonGroupBtnBuilder;
begin
FButton.Caption(aStr);
Result := Self;
end;

function TNeoButtonGroupBtnBuilder.Caption(const aLang : TNeoLang; const aStr : String) : TNeoButtonGroupBtnBuilder;
begin
FButton.Caption(aLang, aStr);
Result := Self;
end;

function TNeoButtonGroupBtnBuilder.Caption(const aItems : Array Of TNeoLangText) : TNeoButtonGroupBtnBuilder;
begin
FButton.Caption(aItems);
Result := Self;
end;

function TNeoButtonGroupBtnBuilder.Click(aEvent: System.Classes.TNotifyEvent): TNeoButtonGroupBtnBuilder;
begin
FButton.PropOnClick := aEvent;
Result := Self;
end;

function TNeoButtonGroupBtnBuilder.Done: TNeoButtonGroupBuilder;
begin
Result := FParentBuilder;
Free;
end;

{ ============================================================================ }
{ TNeoButtonGroup }
{ ============================================================================ }

constructor TNeoButtonGroup.Create;
begin
inherited Create;
PropWidth := 300;
PropHeight := 48;
Background.None.Done;
FCornerRadius := 8;
FStack := TNeoStackLayout.Create;
FStack.Orientation.Horizontal.Spacing(0);
FStack.PropWidth := PropWidth;
FStack.PropHeight := PropHeight;
FStack.Align.Client;
AddChild(FStack);

ApplyTheme;
end;

Procedure TNeoButtonGroup.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
RefreshCorners;
End;

destructor TNeoButtonGroup.Destroy;
begin
inherited;
end;

function TNeoButtonGroup.Background: TNeoBackgroundBuilder<TNeoButtonGroup>;
begin
Result := TNeoBackgroundBuilder<TNeoButtonGroup>.Create(Self);
end;

procedure TNeoButtonGroup.SetCornerRadius(const aValue: Single);
begin
FCornerRadius := aValue;
RefreshCorners;
end;

procedure TNeoButtonGroup.Resize;
begin
inherited;
RefreshCorners;
end;

function TNeoButtonGroup.BeginGroup: TNeoButtonGroupBuilder;
begin
Result := TNeoButtonGroupBuilder.Create(Self);
end;

procedure TNeoButtonGroup.RefreshCorners;
var
   Li     : Integer;
   LChild : TNeoIconTextButton;
   LCount : Integer;
begin
LCount := 0;
// Conta quantos botões formatáveis de texto/iÍconex o dev empilhou
For Li := 0 to FStack. GetChildren.Count - 1 do
   If FStack.GetChildren[Li] is TNeoIconTextButton then Inc(LCount);

If LCount = 0 Then Exit;

// Regras de Enquadramento M3 Button Groups:
// - Único: Tem raios totais
// - Múltiplos: First = TR=0,BR=0 | Middle = TL=0,BR=0,BL=0,TR=0 | Last = TL=0,BL=0
For Li := 0 to FStack.GetChildren.Count - 1 do
   Begin
   If FStack.GetChildren[Li] is TNeoIconTextButton Then
      Begin
      LChild := TNeoIconTextButton(FStack.GetChildren[Li]);
      LChild.PropWidth  := Self.PropWidth / LCount; // Dynamic Flex Base
      LChild.PropHeight := Self.PropHeight;         // Stretches to fill Group
      
      If LCount = 1 Then
         LChild.Background.Radius(FCornerRadius).Done
      Else If Li = 0 Then
         LChild.Background.Radius(FCornerRadius, 0, 0, FCornerRadius).Done
      Else If Li = LCount - 1 Then
         LChild.Background.Radius(0, FCornerRadius, FCornerRadius, 0).Done
      Else
         LChild.Background.Radius(0).Done;
      End;
   End;
end;

End.
