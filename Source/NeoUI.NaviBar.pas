{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.NaviBar;

{ ============================================================================ }
{ TNeoNaviBar - Barra de Navegação com Indicador Animado                        }
{                                                                              }
{ Componente que gerencia botões de navegação com indicador animado.           }
{ ============================================================================ }

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Text,
   NeoUI.Objects,
   NeoUI.WidgetBase,
   NeoUI.Buttons,
   NeoUI.Ani,
   NeoUI.Style.Neumorphism;

Type

   { Forward Declarations }
   TNeoNaviBar                  = Class;
   TNeoNaviBarBuilder           = Class;
   TNeoNaviBarBgBuilder         = Class;
   TNeoNaviBarBorderBuilder     = Class;
   TNeoNaviBarButtonBuilder     = Class;
   TNeoNaviBarBtnIconBuilder    = Class;
   TNeoNaviBarBtnTextBuilder    = Class;
   TNeoNaviBarBtnBadgeBuilder   = Class;
   TNeoNaviBarIndexBuilder      = Class;
   TNeoNaviBarIndexBgBuilder    = Class;
   TNeoNaviBarIndexBorderBuilder= Class;

   TNeoNaviBarButtonInfo = Record
      Button          : TNeoIconTextButton;
      Margins         : TRectF;
      HasCorners      : Boolean;
      Corners         : TRectF;
      FrameName       : String;
      IconColor       : TAlphaColor;
      TextColor       : TAlphaColor;
      SelectIconColor : TAlphaColor;
      SelectTextColor : TAlphaColor;
      IconSize        : Single;
      IconMargins     : Single;
   End;

   { ======================================================================== }
   { TNeoNaviBar                                                               }
   { ======================================================================== }
   INeoDSLNaviBar = interface
      ['{C0E10046-5A10-4E21-9B01-000000000046}']
      Function BeginConfig : TNeoNaviBarBuilder;
   End;

   TNeoNaviBar = Class(TNeoClickableWidget, INeoDSLNaviBar)
   Private
      FIndex           : TNeoRectangle;
      FButtons         : TArray<TNeoNaviBarButtonInfo>;
      FSelectedIndex   : Integer;
      FBarHeight       : Single;
      FIndexMargins    : TRectF;
      FIconColor       : TAlphaColor;
      FSelectIconColor : TAlphaColor;
      FTextColor       : TAlphaColor;
      FSelectTextColor : TAlphaColor;
      FIconSize        : Single;
      FIconMargins     : Single;
      FIndexAnimId       : Integer;
      FTrackingProgress  : Boolean;
      FIndicatorProgress : Single;
      FOnChange        : TProc<Integer>;
      FOnSelect        : TProc<Integer, String>;
      Procedure SetIconSize   (Const aValue : Single);
      Procedure SetIconMargins(Const aValue : Single);
      Function  GetButtonWidth : Single;
      Function  GetBarHeight   : Single;
      Function  GetThemeNaviBarSpec : TNeoNaviBarSpec;
      Procedure ResolveButtonColors(Const aIndex : Integer; Const aSpec : TNeoNaviBarSpec;
         Out aNormalIcon, aSelectIcon, aNormalStroke, aSelectStroke,
             aNormalText, aSelectText : TAlphaColor);
      Procedure UpdateButtonsColorProgress(Const aProgress : Single);
   Protected
      Function  ThemedFill           : TAlphaColor; Override;
      Function  ResolveRenderBgColor : TAlphaColor; Override;
      Procedure ApplyDefaultColors; Override;
      Procedure UpdateButtonsColors;
   Public
      Procedure ApplyThemeColors; Override;
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure   DoAlign; Override;
      Procedure   AddButtonInfo(Const aInfo : TNeoNaviBarButtonInfo);
      Procedure   SelectIndex  (Const aIndex : Integer);
      Procedure   SetIndicatorProgress(Const aProgress : Single);
      Procedure   SyncSelectedIndex   (Const aIndex : Integer; Const aAnimateIndicator : Boolean = False);
      Function    SetBadge(Const aIndex : Integer; Const aValue : String)  : TNeoNaviBar; Overload;
      Function    SetBadge(Const aIndex : Integer; Const aValue : Integer) : TNeoNaviBar; Overload;
      Function    BeginConfig       : TNeoNaviBarBuilder;
      Function    Role              : TNeoRoleBuilder<TNeoNaviBar>;
      Function    Roles             : TNeoRoleBuilder<TNeoNaviBar>;
      Property    PropRole          : TNeoRole                     Read FRole;
      Property    PropSelectedIndex : Integer                      Read FSelectedIndex;
      Property    PropButtons       : TArray<TNeoNaviBarButtonInfo> Read FButtons;
      Property    PropBarHeight     : Single                       Read GetBarHeight     Write FBarHeight;
      Property    PropIconSize        : Single                       Read FIconSize        Write SetIconSize;
      Property    PropIconMargins     : Single                       Read FIconMargins     Write SetIconMargins;
      Property    PropOnChange      : TProc<Integer>               Read FOnChange        Write FOnChange;
      Property    PropOnSelect      : TProc<Integer, String>       Read FOnSelect        Write FOnSelect;
   End;

   { ======================================================================== }
   { TNeoNaviBarBgBuilder - Wrapper Background do Container                    }
   { ======================================================================== }
   TNeoNaviBarBgBuilder = Class
   Private
      FParent : TNeoNaviBarBuilder;
      FTarget : TNeoNaviBar;
   Public
      Constructor Create(aParent : TNeoNaviBarBuilder; aTarget : TNeoNaviBar);
      Function Color         (Const aV : TAlphaColor)                              : TNeoNaviBarBgBuilder;
      Function Opacity       (Const aV : Single)                                   : TNeoNaviBarBgBuilder;
      Function Radius        (Const aV : Single)                                   : TNeoNaviBarBgBuilder; Overload;
      Function Radius        (Const aTL, aTR, aBR, aBL : Single)                   : TNeoNaviBarBgBuilder; Overload;
      Function GradientLinear(Const aC1, aC2 : TAlphaColor; Const aAngle : Single) : TNeoNaviBarBgBuilder;
      Function None                                                                : TNeoNaviBarBgBuilder;
      Function Done                                                                : TNeoNaviBarBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarBorderBuilder - Wrapper Border do Container                    }
   { ======================================================================== }
   TNeoNaviBarBorderBuilder = Class
   Private
      FParent : TNeoNaviBarBuilder;
      FTarget : TNeoNaviBar;
   Public
      Constructor Create(aParent : TNeoNaviBarBuilder; aTarget : TNeoNaviBar);
      Function Color  (Const aV : TAlphaColor) : TNeoNaviBarBorderBuilder;
      Function Width  (Const aV : Single)      : TNeoNaviBarBorderBuilder;
      Function Dashed (Const aGap : Single)    : TNeoNaviBarBorderBuilder;
      Function None                            : TNeoNaviBarBorderBuilder;
      Function Done                            : TNeoNaviBarBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarIndexBgBuilder - Wrapper Background do Index                   }
   { ======================================================================== }
   TNeoNaviBarIndexBgBuilder = Class
   Private
      FParent : TNeoNaviBarIndexBuilder;
      FTarget : TNeoRectangle;
   Public
      Constructor Create(aParent : TNeoNaviBarIndexBuilder; aTarget : TNeoRectangle);
      Function Color         (Const aV : TAlphaColor)                          : TNeoNaviBarIndexBgBuilder;
      Function Opacity       (Const aV : Single)                               : TNeoNaviBarIndexBgBuilder;
      Function Radius        (Const aV : Single)                               : TNeoNaviBarIndexBgBuilder; Overload;
      Function Radius        (Const aTL, aTR, aBR, aBL : Single)               : TNeoNaviBarIndexBgBuilder; Overload;
      Function Radius        (Const aRadius : TNeoRadius)                      : TNeoNaviBarIndexBgBuilder; Overload;
      Function GradientLinear(Const aC1, aC2 : TAlphaColor; Const aAngle : Single) : TNeoNaviBarIndexBgBuilder;
      Function None                                                            : TNeoNaviBarIndexBgBuilder;
      Function Done                                                            : TNeoNaviBarIndexBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarIndexBorderBuilder - Wrapper Border do Index                   }
   { ======================================================================== }
   TNeoNaviBarIndexBorderBuilder = Class
   Private
      FParent : TNeoNaviBarIndexBuilder;
      FTarget : TNeoRectangle;
   Public
      Constructor Create(aParent : TNeoNaviBarIndexBuilder; aTarget : TNeoRectangle);
      Function Color  (Const aV : TAlphaColor) : TNeoNaviBarIndexBorderBuilder;
      Function Width  (Const aV : Single)      : TNeoNaviBarIndexBorderBuilder;
      Function Dashed (Const aGap : Single)    : TNeoNaviBarIndexBorderBuilder;
      Function None                            : TNeoNaviBarIndexBorderBuilder;
      Function Done                            : TNeoNaviBarIndexBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarBtnIconBuilder - Wrapper Icon do Botão                         }
   { ======================================================================== }
   TNeoNaviBarBtnIconBuilder = Class
   Private
      FParent  : TNeoNaviBarButtonBuilder;
      FIconDef : TNeoIconDefinitions;
   Public
      Constructor Create(aParent : TNeoNaviBarButtonBuilder; aIconDef : TNeoIconDefinitions);
      Function Name   (Const aValue : String)      : TNeoNaviBarBtnIconBuilder;
      Function Color       (Const aValue : TAlphaColor) : TNeoNaviBarBtnIconBuilder;
      Function Thickness   (Const aValue : Single)      : TNeoNaviBarBtnIconBuilder;
      Function StrokeColor (Const aValue : TAlphaColor) : TNeoNaviBarBtnIconBuilder;
      Function SelectColor (Const aValue : TAlphaColor) : TNeoNaviBarBtnIconBuilder;
      Function Angle  (Const aValue : Single)      : TNeoNaviBarBtnIconBuilder;
      Function Margins(Const aValue : Single)      : TNeoNaviBarBtnIconBuilder;
      Function Size   (Const aValue : Single)      : TNeoNaviBarBtnIconBuilder;
      Function Done                                : TNeoNaviBarButtonBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarBtnTextBuilder - Wrapper Text do Botão                         }
   { ======================================================================== }
   TNeoNaviBarBtnTextBuilder = Class
   Private
      FParent  : TNeoNaviBarButtonBuilder;
      FTextDef : TNeoTextDefinitions;
   Public
      Constructor Create(aParent : TNeoNaviBarButtonBuilder; aTextDef : TNeoTextDefinitions);
      Function Value     (Const aValue : String)      : TNeoNaviBarBtnTextBuilder; Overload;
      Function Value     (Const aLang : TNeoLang; Const aValue : String) : TNeoNaviBarBtnTextBuilder; Overload;
      Function Value     (Const aItems : Array Of TNeoLangText) : TNeoNaviBarBtnTextBuilder; Overload;
      Function FontFamily(Const aValue : String)      : TNeoNaviBarBtnTextBuilder;
      Function FontSize  (Const aValue : Single)      : TNeoNaviBarBtnTextBuilder;
      Procedure SetFontWeight(Const aValue : TSkFontWeight);
      Function FontWeight                               : TNeoFontWeightValuePicker<TNeoNaviBarBtnTextBuilder>;
      Function FontColor   (Const aValue : TAlphaColor) : TNeoNaviBarBtnTextBuilder;
      Function SelectColor (Const aValue : TAlphaColor) : TNeoNaviBarBtnTextBuilder;
      Function HorzAlignLeading                       : TNeoNaviBarBtnTextBuilder;
      Function HorzAlignCenter                        : TNeoNaviBarBtnTextBuilder;
      Function HorzAlignTrailing                      : TNeoNaviBarBtnTextBuilder;
      Function VertAlignLeading                       : TNeoNaviBarBtnTextBuilder;
      Function VertAlignCenter                        : TNeoNaviBarBtnTextBuilder;
      Function VertAlignTrailing                      : TNeoNaviBarBtnTextBuilder;
      Function HorzAlign                              : TNeoTextAlignValuePicker<TNeoNaviBarBtnTextBuilder>;
      Function VertAlign                              : TNeoTextAlignValuePicker<TNeoNaviBarBtnTextBuilder>;
      Function Done                                   : TNeoNaviBarButtonBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarBtnBadgeBuilder — Wrapper Badge do Botão                      }
   { ======================================================================== }
   TNeoNaviBarBtnBadgeBuilder = Class
   Private
      FParent : TNeoNaviBarButtonBuilder;
      FBadge  : TNeoBadge;
   Public
      Constructor Create(aParent : TNeoNaviBarButtonBuilder; aBadge : TNeoBadge);
      Function Value    (Const aValue : String)                          : TNeoNaviBarBtnBadgeBuilder; Overload;
      Function Value    (Const aValue : Integer)                         : TNeoNaviBarBtnBadgeBuilder; Overload;
      Procedure SetBadgeAlign(Const aHorz, aVert : TNeoBadgeAlignment);
      Function Align                                                      : TNeoBadgeCornerPicker<TNeoNaviBarBtnBadgeBuilder>;
      Function MidOnBorder(Const aValue : Boolean = True)                 : TNeoNaviBarBtnBadgeBuilder;
      Function Color       (Const aValue : TAlphaColor)                   : TNeoNaviBarBtnBadgeBuilder;
      Function TextColor   (Const aValue : TAlphaColor)                   : TNeoNaviBarBtnBadgeBuilder;
      Function BorderColor (Const aValue : TAlphaColor)                   : TNeoNaviBarBtnBadgeBuilder;
      Function Thickness   (Const aValue : Single)                        : TNeoNaviBarBtnBadgeBuilder;
      Function Size        (Const aValue : Single)                        : TNeoNaviBarBtnBadgeBuilder;
      Function Done                                                       : TNeoNaviBarButtonBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarButtonBuilder — Sub-Builder para cada botão                    }
   { ======================================================================== }
   TNeoNaviBarButtonBuilder = Class
   Private
      FParent     : TNeoNaviBarBuilder;
      FButton     : TNeoIconTextButton;
      FMargins    : TRectF;
      FHasCorners : Boolean;
      FCorners    : TRectF;
      FFrameName  : String;
      FIconColor       : TAlphaColor;
      FTextColor       : TAlphaColor;
      FSelectIconColor : TAlphaColor;
      FSelectTextColor : TAlphaColor;
      FIconSize        : Single;
      FIconMargins     : Single;
   Public
      Constructor Create(aParent : TNeoNaviBarBuilder);
      Function Margin (Const aAll : Single)                         : TNeoNaviBarButtonBuilder; Overload;
      Function Margin (Const aLeft, aTop, aRight, aBottom : Single) : TNeoNaviBarButtonBuilder; Overload;
      Function Radius(Const aAll : Single)                         : TNeoNaviBarButtonBuilder; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single)           : TNeoNaviBarButtonBuilder; Overload;
      Function Icon                                                 : TNeoNaviBarBtnIconBuilder;
      Function Text                                                 : TNeoNaviBarBtnTextBuilder;
      Function Badge                                                : TNeoNaviBarBtnBadgeBuilder;
      Function Frame  (Const aName : String)                        : TNeoNaviBarButtonBuilder;
      Function Done                                                 : TNeoNaviBarBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarIndexBuilder - Sub-Builder para o indicador de Índice          }
   { ======================================================================== }
   TNeoNaviBarIndexBuilder = Class
   Private
      FParent : TNeoNaviBarBuilder;
      FOwner  : TNeoNaviBar;
   Public
      Constructor Create(aParent : TNeoNaviBarBuilder; aOwner : TNeoNaviBar);
      Function Margin     (Const aAll : Single)                         : TNeoNaviBarIndexBuilder; Overload;
      Function Margin     (Const aLeft, aTop, aRight, aBottom : Single) : TNeoNaviBarIndexBuilder; Overload;
      Function Background                                               : TNeoNaviBarIndexBgBuilder;
      Function Border                                                   : TNeoNaviBarIndexBorderBuilder;
      Function Done                                                     : TNeoNaviBarBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarBuilder - Builder Principal                                    }
   { ======================================================================== }
   TNeoNaviBarBuilder = Class
   Private
      FOwner : TNeoNaviBar;
   Public
      Constructor Create(aOwner : TNeoNaviBar);
      Function Role                                                     : TNeoRolePicker<TNeoNaviBarBuilder>;
      Function Roles                                                    : TNeoRolePicker<TNeoNaviBarBuilder>;
      Function Margin     (Const aAll : Single)                         : TNeoNaviBarBuilder; Overload;
      Function Margin     (Const aLeft, aTop, aRight, aBottom : Single) : TNeoNaviBarBuilder; Overload;
      Function Height     (Const aV : Single)                           : TNeoNaviBarBuilder;
      Function Radius    (Const aAll : Single)                         : TNeoNaviBarBuilder; Overload;
      Function Radius    (Const aTL, aTR, aBR, aBL : Single)           : TNeoNaviBarBuilder; Overload;
      Function Background                                               : TNeoNaviBarBgBuilder;
      Function Border                                                   : TNeoNaviBarBorderBuilder;
      Function Index                                                    : TNeoNaviBarIndexBuilder;
      Function AddButton                                                : TNeoNaviBarButtonBuilder;
      Function IconSize   (Const aV : Single)                           : TNeoNaviBarBuilder;
      Function IconMargins(Const aV : Single)                           : TNeoNaviBarBuilder;
      Function StartIndex (Const aV : Integer)                          : TNeoNaviBarBuilder;
      Function OnChange   (Const aV : TProc<Integer>)                   : TNeoNaviBarBuilder;
      Function Done                                                     : TNeoNaviBar;
   End;

Implementation

Uses
   NeoUI.Theme;

Type
   TNeoShapeFillAccess = Class(TNeoCoreShape);

{ Grava o preenchimento sem passar por Background.Color, que desliga o tema
  e chama ApplyTheme de novo. }
Procedure SetOwnedFill(aShape : TNeoCoreShape; aColor : TAlphaColor);
Begin
TNeoShapeFillAccess(aShape).FBgColor       := aColor;
TNeoShapeFillAccess(aShape).FBgGradient    := Nil;
TNeoShapeFillAccess(aShape).FBgShader      := Nil;
TNeoShapeFillAccess(aShape).FBgShaderDirty := False;
TNeoShapeFillAccess(aShape).FBuffer        := Nil;
TNeoShapeFillAccess(aShape).MarkDirty;
End;

Function LerpAlphaColor(Const aFrom, aTo : TAlphaColor; Const aT : Single) : TAlphaColor;
Var
   LT    : Single;
   LFrom : TAlphaColorRec;
   LTo   : TAlphaColorRec;
   LOut  : TAlphaColorRec;
Begin
LT := EnsureRange(aT, 0.0, 1.0);
If (LT <= 0.0) Or (aFrom = aTo) Then
   Exit(aFrom);
If LT >= 1.0 Then
   Exit(aTo);
LFrom  := TAlphaColorRec(aFrom);
LTo    := TAlphaColorRec(aTo);
LOut.A := Round(LFrom.A + ((LTo.A - LFrom.A) * LT));
LOut.R := Round(LFrom.R + ((LTo.R - LFrom.R) * LT));
LOut.G := Round(LFrom.G + ((LTo.G - LFrom.G) * LT));
LOut.B := Round(LFrom.B + ((LTo.B - LFrom.B) * LT));
Result := LOut.Color;
End;

{ ============================================================================ }
{ TNeoNaviBar                                                                   }
{ ============================================================================ }

Constructor TNeoNaviBar.Create;
Begin
Inherited Create;
FRole            := TNeoRole.nrPrimary;
FSelectedIndex   := -1;
FBarHeight       := 0;
FIconColor       := TAlphaColorRec.Null;
FSelectIconColor := TAlphaColorRec.Null;
FTextColor       := TAlphaColorRec.Null;
FSelectTextColor := TAlphaColorRec.Null;
FIconSize        := 0;
FIconMargins     := 0;
FIndexMargins    := TRectF.Create(0, 0, 0, 0);
FIndexAnimId     := 0;
FIndex           := TNeoRectangle.Create; FIndex.Name('FIndex');
FIndex.HitTest(False);
FIndex.UseTheme(False);
Child(FIndex);
End;

Destructor TNeoNaviBar.Destroy;
Begin
If FIndexAnimId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FIndexAnimId);
   FIndexAnimId := 0;
   End;
SetLength(FButtons, 0);
Inherited;
End;

Procedure TNeoNaviBar.SetIconSize(Const aValue : Single);
Var
   LVal : Single;
   Li   : Integer;
Begin
LVal := aValue;
If LVal > 1.0 Then
   LVal := LVal / 100.0;
LVal := EnsureRange(LVal, 0.0, 1.0);
If FIconSize <> LVal Then
   Begin
   FIconSize    := LVal;
   FIconMargins := 1.0 - LVal;
   For Li := 0 To High(FButtons) Do
      FButtons[Li].Button.PropIcon.Size(FIconSize);
   End;
End;

Procedure TNeoNaviBar.SetIconMargins(Const aValue : Single);
Var
   LVal : Single;
   Li   : Integer;
Begin
LVal := aValue;
If LVal > 1.0 Then
   LVal := LVal / 100.0;
LVal := EnsureRange(LVal, 0.0, 1.0);
If FIconMargins <> LVal Then
   Begin
   FIconMargins := LVal;
   FIconSize    := 1.0 - LVal;
   For Li := 0 To High(FButtons) Do
      FButtons[Li].Button.PropIcon.Size(FIconSize);
   End;
End;

Procedure TNeoNaviBar.AddButtonInfo(Const aInfo : TNeoNaviBarButtonInfo);
Var
   LIdx    : Integer;
   LButton : TNeoIconTextButton;
Begin
SetLength(FButtons, Length(FButtons) + 1);
LIdx := High(FButtons);
FButtons[LIdx] := aInfo;
FButtons[LIdx].Button.Background.None.Done;
FButtons[LIdx].Button.TextAlign.Bottom;
FButtons[LIdx].Button.Spacing(2);
FButtons[LIdx].Button.UseTheme(False);
If aInfo.IconSize > 0 Then
   FButtons[LIdx].Button.PropIcon.Size(aInfo.IconSize)
Else If aInfo.IconMargins > 0 Then
   FButtons[LIdx].Button.PropIcon.Size(1.0 - aInfo.IconMargins)
Else If FIconSize > 0 Then
   FButtons[LIdx].Button.PropIcon.Size(FIconSize)
Else If FIconMargins > 0 Then
   FButtons[LIdx].Button.PropIcon.Size(1.0 - FIconMargins)
Else If NeoTheme.ActiveRole(FRole).NaviBar.Items.Icon.Size > 0 Then
   FButtons[LIdx].Button.PropIcon.Size(NeoTheme.ActiveRole(FRole).NaviBar.Items.Icon.Size)
Else If NeoTheme.ActiveRole(FRole).Bars.Icons.Size > 0 Then
   FButtons[LIdx].Button.PropIcon.Size(NeoTheme.ActiveRole(FRole).Bars.Icons.Size)
Else
   FButtons[LIdx].Button.PropIcon.Size(0.6);
LButton := FButtons[LIdx].Button;
LButton.PropOnClickProc :=
   Procedure(Sender: TObject)
   Var
      Li : Integer;
   Begin
   For Li := 0 To High(FButtons) Do
      Begin
      If FButtons[Li].Button = LButton Then
         Begin
         SelectIndex(Li);
         Exit;
         End;
      End;
   End;
AddChild(FButtons[LIdx].Button);
UpdateButtonsColors;
End;

Function TNeoNaviBar.GetButtonWidth : Single;
Begin
If Length(FButtons) = 0 Then
   Result := 0
Else
   Result := PropWidth / Length(FButtons);
End;

Function TNeoNaviBar.GetBarHeight : Single;
Begin
Result := FBarHeight;
If Result <= 0 Then
   Result := NeoTheme.ActiveRole(FRole).NaviBar.BarHeight;
If Result <= 0 Then
   Result := 56;
End;

Procedure TNeoNaviBar.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
{ Background.Color zera o uso do tema e reaplica estas rotinas, apagando a cor
  explícita. O preenchimento do tema grava o campo direto. }
If PropUseThemeBackground Then
   Begin
   SetOwnedFill(Self, TAlphaColors.White);
   Background.Radius(0).Done;
   End;
If Assigned(FIndex) And FIndex.PropUseThemeBackground Then
   Begin
   SetOwnedFill(FIndex, TAlphaColorRec.Dodgerblue);
   FIndex.Background.Radius(3).Done;
   FIndexMargins := TRectF.Create(4, 4, 4, 4);
   End;
If FBarHeight = 0 Then FBarHeight := 60;
End;

Function TNeoNaviBar.ThemedFill : TAlphaColor;
Begin
If FLockFill Then
   Exit(FBgColor);
If FUseThemeBackground Then
   Exit(NeoTheme.ActiveRole(FRole).NaviBar.Background.Color);
Result := FBgColor;
End;

Function TNeoNaviBar.ResolveRenderBgColor : TAlphaColor;
Begin
Result := ThemedFill;
End;

Function TNeoNaviBar.GetThemeNaviBarSpec : TNeoNaviBarSpec;
Begin
{ Tema 100% soberano: usa exatamente a NaviBar configurada no papel atual, sem herdar de outro papel }
Result := NeoTheme.ActiveRole(FRole).NaviBar;
End;

Procedure TNeoNaviBar.ApplyThemeColors;
Var
   LNaviBarDef : TNeoNaviBarSpec;
Begin
LNaviBarDef := GetThemeNaviBarSpec;

{ 1. Background do Container (o Painel onde os itens são colocados) }
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   FLockFill           := False;
   FBuffer             := Nil;
   FUseTheme           := True;
   FUseThemeBackground := True;
   FUseThemeBorder     := False;
   FUseThemeShadows    := True;
   FPanelSlot          := TNeoPanelKind.Accent;
   If Not LNaviBarDef.Background.Corners.IsEmpty Then
      Self.Background.Radius(
         LNaviBarDef.Background.Corners.TopLeft,
         LNaviBarDef.Background.Corners.TopRight,
         LNaviBarDef.Background.Corners.BottomRight,
         LNaviBarDef.Background.Corners.BottomLeft).Done
   Else If LNaviBarDef.Background.Radius > 0 Then
      Self.Background.Radius(LNaviBarDef.Background.Radius).Done
   Else If (LNaviBarDef.Margins.Left > 0) Or (LNaviBarDef.Margins.Right > 0) Or (LNaviBarDef.Margins.Bottom > 0) Then
      Self.Background.Radius(14).Done
   Else
      Self.Background.Radius(0).Done;
   BorderColor(TAlphaColors.Null);
   BorderSize(0);
   End
Else
   Begin
   If LNaviBarDef.Background.Color <> TAlphaColors.Null Then
      Self.Background.Color(LNaviBarDef.Background.Color).Done
   Else
      Self.Background.None.Done;

   If Not LNaviBarDef.Background.Corners.IsEmpty Then
      Self.Background.Radius(
         LNaviBarDef.Background.Corners.TopLeft,
         LNaviBarDef.Background.Corners.TopRight,
         LNaviBarDef.Background.Corners.BottomRight,
         LNaviBarDef.Background.Corners.BottomLeft).Done
   Else
      Self.Background.Radius(LNaviBarDef.Background.Radius).Done;

   If (LNaviBarDef.Background.BorderColor <> TAlphaColors.Null) And (LNaviBarDef.Background.Thickness > 0) Then
      Begin
      BorderColor(LNaviBarDef.Background.BorderColor);
      BorderSize(LNaviBarDef.Background.Thickness);
      End
   Else
      Begin
      BorderColor(TAlphaColors.Null);
      BorderSize(0);
      End;

   Elevation(LNaviBarDef.Background.Elevation);
   End;

{ 2. Margens do Background da NaviBar: posicionamento no frame/tela }
Margins(LNaviBarDef.Margins.Left, LNaviBarDef.Margins.Top,
        LNaviBarDef.Margins.Right, LNaviBarDef.Margins.Bottom);

{ 3. Altura da Barra }
If LNaviBarDef.BarHeight > 0 Then
   FBarHeight := LNaviBarDef.BarHeight
Else If FBarHeight = 0 Then
   FBarHeight := 56;
PropHeight := FBarHeight;

{ 4. Indicador (Index) — Move todas as informações de IndexSettings para o Index }
If Assigned(FIndex) Then
   Begin
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      FIndex.Visible(False)
   Else
      Begin
      If LNaviBarDef.IndexSettings.Color <> TAlphaColors.Null Then
         FIndex.Background.Color(LNaviBarDef.IndexSettings.Color).Done
      Else
         FIndex.Background.None.Done;

      If Not LNaviBarDef.IndexSettings.Radius.IsEmpty Then
         FIndex.Background.Radius(
            LNaviBarDef.IndexSettings.Radius.TopLeft,
            LNaviBarDef.IndexSettings.Radius.TopRight,
            LNaviBarDef.IndexSettings.Radius.BottomRight,
            LNaviBarDef.IndexSettings.Radius.BottomLeft).Done
      Else
         FIndex.Background.Radius(0).Done;

      If (LNaviBarDef.IndexSettings.BorderThickness > 0) And
         (LNaviBarDef.IndexSettings.BorderColor <> TAlphaColors.Null) Then
         Begin
         FIndex.Background.BorderColor(LNaviBarDef.IndexSettings.BorderColor).Done;
         FIndex.Background.Thickness(LNaviBarDef.IndexSettings.BorderThickness).Done;
         End
      Else
         FIndex.Background.BorderNone.Done;

      FIndexMargins := LNaviBarDef.IndexSettings.Margins;
      End;
   End;

{ 5. Botões e Alinhamento }
UpdateButtonsColors;
DoAlign;
End;

Function TNeoNaviBar.Role : TNeoRoleBuilder<TNeoNaviBar>;
Begin
Result := TNeoRoleBuilder<TNeoNaviBar>.Create(Self);
End;

Function TNeoNaviBar.Roles : TNeoRoleBuilder<TNeoNaviBar>;
Begin
Result := Role;
End;

Procedure TNeoNaviBar.ResolveButtonColors(Const aIndex : Integer; Const aSpec : TNeoNaviBarSpec;
   Out aNormalIcon, aSelectIcon, aNormalStroke, aSelectStroke,
       aNormalText, aSelectText : TAlphaColor);
Begin
{ 1. Icone Fill }
aNormalIcon := FButtons[aIndex].IconColor;
If (aNormalIcon = TAlphaColors.Null) And FUseThemeColors Then
   aNormalIcon := aSpec.Items.Icon.Fill;
If aNormalIcon = TAlphaColors.Null Then
   aNormalIcon := FIconColor;

aSelectIcon := FButtons[aIndex].SelectIconColor;
If (aSelectIcon = TAlphaColors.Null) And FUseThemeColors Then
   aSelectIcon := aSpec.SelectedItem.Icon.Fill;
If aSelectIcon = TAlphaColors.Null Then
   aSelectIcon := aNormalIcon;

{ 2. Icone Stroke }
If FUseThemeColors Then
   Begin
   aNormalStroke := aSpec.Items.Icon.Stroke;
   aSelectStroke := aSpec.SelectedItem.Icon.Stroke;
   If aSelectStroke = TAlphaColors.Null Then
      aSelectStroke := aNormalStroke;
   End
Else
   Begin
   aNormalStroke := TAlphaColors.Null;
   aSelectStroke := TAlphaColors.Null;
   End;

{ 3. Texto }
aNormalText := FButtons[aIndex].TextColor;
If (aNormalText = TAlphaColors.Null) And FUseThemeColors Then
   aNormalText := aSpec.Items.Text.Color;
If aNormalText = TAlphaColors.Null Then
   aNormalText := FTextColor;

aSelectText := FButtons[aIndex].SelectTextColor;
If (aSelectText = TAlphaColors.Null) And FUseThemeColors Then
   aSelectText := aSpec.SelectedItem.Text.Color;
If aSelectText = TAlphaColors.Null Then
   aSelectText := aNormalText;
End;

Procedure TNeoNaviBar.UpdateButtonsColorProgress(Const aProgress : Single);
Var
   Li            : Integer;
   LSpec         : TNeoNaviBarSpec;
   LWeight       : Single;
   LNormalIcon   : TAlphaColor;
   LSelectIcon   : TAlphaColor;
   LNormalStroke : TAlphaColor;
   LSelectStroke : TAlphaColor;
   LNormalText   : TAlphaColor;
   LSelectText   : TAlphaColor;
   LIconCol      : TAlphaColor;
   LStrokeCol    : TAlphaColor;
   LTextCol      : TAlphaColor;
Begin
If Length(FButtons) = 0 Then Exit;
LSpec := GetThemeNaviBarSpec;
For Li := 0 To High(FButtons) Do
   Begin
   LWeight := EnsureRange(1.0 - Abs(aProgress - Li), 0.0, 1.0);
   ResolveButtonColors(Li, LSpec, LNormalIcon, LSelectIcon, LNormalStroke, LSelectStroke, LNormalText, LSelectText);

   If FButtons[Li].Button.PropIcon <> Nil Then
      Begin
      If (LNormalIcon <> TAlphaColors.Null) Or (LSelectIcon <> TAlphaColors.Null) Then
         Begin
         LIconCol := LerpAlphaColor(LNormalIcon, LSelectIcon, LWeight);
         If (LIconCol <> TAlphaColors.Null) And (FButtons[Li].Button.PropIcon.PropColor <> LIconCol) Then
            FButtons[Li].Button.PropIcon.PropColor := LIconCol;
         End;
      If (LNormalStroke <> TAlphaColors.Null) Or (LSelectStroke <> TAlphaColors.Null) Then
         Begin
         LStrokeCol := LerpAlphaColor(LNormalStroke, LSelectStroke, LWeight);
         If (LStrokeCol <> TAlphaColors.Null) And (FButtons[Li].Button.PropIcon.PropStrokeColor <> LStrokeCol) Then
            FButtons[Li].Button.PropIcon.StrokeColor(LStrokeCol);
         End;
      End;

   If FButtons[Li].Button.PropText <> Nil Then
      Begin
      If (LNormalText <> TAlphaColors.Null) Or (LSelectText <> TAlphaColors.Null) Then
         Begin
         LTextCol := LerpAlphaColor(LNormalText, LSelectText, LWeight);
         If (LTextCol <> TAlphaColors.Null) And (FButtons[Li].Button.PropText.PropFontColor <> LTextCol) Then
            FButtons[Li].Button.PropText.PropFontColor := LTextCol;
         End;
      End;
   End;
End;

Procedure TNeoNaviBar.UpdateButtonsColors;
Var
   Li          : Integer;
   LIconColor  : TAlphaColor;
   LTextColor  : TAlphaColor;
   LThemed     : Boolean;
   LNaviBarDef : TNeoNaviBarSpec;
   LItemSpec   : TNeoNaviBarItemSpec;
   LHasBadge   : Boolean;
Begin
LThemed     := FUseThemeColors;
LNaviBarDef := GetThemeNaviBarSpec;

For Li := 0 To High(FButtons) Do
   Begin
   If Li = FSelectedIndex Then
      LItemSpec := LNaviBarDef.SelectedItem
   Else
      LItemSpec := LNaviBarDef.Items;

   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      Begin
      { Teclas Neumorphism individuais: elevadas quando inativas, afundadas em cavidade quando selecionadas }
      TNeoShapeFillAccess(FButtons[Li].Button).FLockFill := False;
      TNeoShapeFillAccess(FButtons[Li].Button).FBuffer   := Nil;
      FButtons[Li].Button.UseTheme(True);
      FButtons[Li].Button.UseThemeBackground(True);
      FButtons[Li].Button.UseThemeBorder(False);
      FButtons[Li].Button.UseThemeShadows(True);
      If Not FButtons[Li].HasCorners Then
         FButtons[Li].Button.Background.Radius(10).BorderNone.Done;
      FButtons[Li].Button.StayPressed(True).Pressed(Li = FSelectedIndex);

      If FButtons[Li].Button.PropIcon <> Nil Then
         Begin
         FButtons[Li].Button.PropIcon.ClearThemeLocks;
         If Li = FSelectedIndex Then
            Begin
            LIconColor := FButtons[Li].SelectIconColor;
            If (LIconColor = TAlphaColors.Null) And LThemed Then
               LIconColor := LItemSpec.Icon.Fill;
            If LIconColor <> TAlphaColors.Null Then
               FButtons[Li].Button.PropIcon.Color(LIconColor);
            End;
         If FButtons[Li].IconSize > 0 Then
            FButtons[Li].Button.PropIcon.Size(FButtons[Li].IconSize)
         Else If LThemed And (LItemSpec.Icon.Size > 0) Then
            FButtons[Li].Button.PropIcon.Size(LItemSpec.Icon.Size)
         Else If FIconSize > 0 Then
            FButtons[Li].Button.PropIcon.Size(FIconSize);
         End;

      If FButtons[Li].Button.PropText <> Nil Then
         Begin
         If LThemed Then
            Begin
            If LItemSpec.Text.Size > 0 Then
               FButtons[Li].Button.PropText.FontSize(LItemSpec.Text.Size);
            If LItemSpec.Text.FontFamily <> '' Then
               FButtons[Li].Button.PropText.FontFamily(LItemSpec.Text.FontFamily);
            FButtons[Li].Button.PropText.PropFontWeight := NeoFontWeightToSkia(LItemSpec.Text.Weight);
            End;
         If Li = FSelectedIndex Then
            LTextColor := FButtons[Li].SelectTextColor
         Else
            LTextColor := FButtons[Li].TextColor;
         If (LTextColor = TAlphaColors.Null) And LThemed Then
            LTextColor := LItemSpec.Text.Color;
         If LTextColor <> TAlphaColors.Null Then
            FButtons[Li].Button.PropText.PropFontColor := LTextColor
         Else
            FButtons[Li].Button.PropText.PropFontColor := TNeoNeu.ActiveTokens.TextPrimary;
         End;
      End
   Else
      Begin
      { Desliga o tema generico de botao do form para que a NaviBar governe 100% o estilo Flat }
      FButtons[Li].Button.StayPressed(False).Pressed(False);
      FButtons[Li].Button.Background.None.Done;
      FButtons[Li].Button.UseTheme(False);

      { 1. ICONE }
      If FButtons[Li].Button.PropIcon <> Nil Then
         Begin
         If Li = FSelectedIndex Then
            LIconColor := FButtons[Li].SelectIconColor
         Else
            LIconColor := FButtons[Li].IconColor;

         If (LIconColor = TAlphaColors.Null) And LThemed Then
            LIconColor := LItemSpec.Icon.Fill;

         If LIconColor = TAlphaColors.Null Then
            LIconColor := FIconColor;

         If LIconColor <> TAlphaColors.Null Then
            FButtons[Li].Button.PropIcon.PropColor := LIconColor;

         If LThemed Then
            Begin
            If LItemSpec.Icon.Stroke <> TAlphaColors.Null Then
               FButtons[Li].Button.PropIcon.StrokeColor(LItemSpec.Icon.Stroke);

            If LItemSpec.Icon.Thickness > 0 Then
               FButtons[Li].Button.PropIcon.Thickness(LItemSpec.Icon.Thickness);
            End;

         If FButtons[Li].IconSize > 0 Then
            FButtons[Li].Button.PropIcon.Size(FButtons[Li].IconSize)
         Else If LThemed And (LItemSpec.Icon.Size > 0) Then
            FButtons[Li].Button.PropIcon.Size(LItemSpec.Icon.Size)
         Else If FIconSize > 0 Then
            FButtons[Li].Button.PropIcon.Size(FIconSize);
         End;

      { 2. TEXTO }
      If FButtons[Li].Button.PropText <> Nil Then
         Begin
         If Li = FSelectedIndex Then
            LTextColor := FButtons[Li].SelectTextColor
         Else
            LTextColor := FButtons[Li].TextColor;

         If (LTextColor = TAlphaColors.Null) And LThemed Then
            LTextColor := LItemSpec.Text.Color;

         If LTextColor = TAlphaColors.Null Then
            LTextColor := FTextColor;

         If LTextColor <> TAlphaColors.Null Then
            FButtons[Li].Button.PropText.FontColor(LTextColor);

         If LThemed Then
            Begin
            If LItemSpec.Text.Size > 0 Then
               FButtons[Li].Button.PropText.FontSize(LItemSpec.Text.Size);

            If LItemSpec.Text.FontFamily <> '' Then
               FButtons[Li].Button.PropText.FontFamily(LItemSpec.Text.FontFamily);

            FButtons[Li].Button.PropText.PropFontWeight := NeoFontWeightToSkia(LItemSpec.Text.Weight);
            End;
         End;
      End;

   { 3. BADGE }
   LHasBadge := FButtons[Li].Button.HasBadge;
   If LHasBadge Then
      Begin
      FButtons[Li].Button.PropBadge.Visible(True);
      If LThemed Then
         Begin
         If LItemSpec.Badge.Color <> TAlphaColors.Null Then
            FButtons[Li].Button.PropBadge.Background.Color(LItemSpec.Badge.Color).Done;

         If LItemSpec.Badge.TextColor <> TAlphaColors.Null Then
            FButtons[Li].Button.PropBadge.PropTextSettings.FontColor(LItemSpec.Badge.TextColor);

         If LItemSpec.Badge.BorderColor <> TAlphaColors.Null Then
            FButtons[Li].Button.PropBadge.Background.BorderColor(LItemSpec.Badge.BorderColor).Done;

         If LItemSpec.Badge.Thickness > 0 Then
            FButtons[Li].Button.PropBadge.Background.Thickness(LItemSpec.Badge.Thickness).Done;

         If LItemSpec.Badge.Size > 0 Then
            FButtons[Li].Button.PropBadge.PropHeight := LItemSpec.Badge.Size;

         FButtons[Li].Button.PropBadge.SetBadgeAlign(LItemSpec.Badge.HorzAlign, LItemSpec.Badge.VertAlign);
         FButtons[Li].Button.PropBadge.MidOnBorder(LItemSpec.Badge.MidOnBorder);
         FButtons[Li].Button.PropBadge.Elevation(LItemSpec.Badge.Elevation);
         End;
      End
   Else
      Begin
      If FButtons[Li].Button.PropBadge <> Nil Then
         FButtons[Li].Button.PropBadge.Visible(False);
      End;

   End;
End;

Procedure TNeoNaviBar.DoAlign;
Var
   LButtonWidth : Single;
   Li           : Integer;
   LBarH        : Single;
Begin
Inherited;
If PropWidth <= 0 Then Exit;
LBarH := PropBarHeight;
If PropHeight <= 0 Then
   PropHeight := LBarH;
If PropHeight <= 0 Then Exit;

LButtonWidth := GetButtonWidth;
For Li := 0 To High(FButtons) Do
   Begin
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      Begin
      FButtons[Li].Button.PropX      := (Li * LButtonWidth) + Max(FButtons[Li].Margins.Left, 5.0);
      FButtons[Li].Button.PropY      := Max(FButtons[Li].Margins.Top, 6.0);
      FButtons[Li].Button.PropWidth  := Max(12.0, LButtonWidth - Max(FButtons[Li].Margins.Left, 5.0) - Max(FButtons[Li].Margins.Right, 5.0));
      FButtons[Li].Button.PropHeight := Max(12.0, LBarH - Max(FButtons[Li].Margins.Top, 6.0) - Max(FButtons[Li].Margins.Bottom, 6.0));
      End
   Else
      Begin
      FButtons[Li].Button.PropX      := (Li * LButtonWidth) + FButtons[Li].Margins.Left;
      FButtons[Li].Button.PropY      := FButtons[Li].Margins.Top;
      FButtons[Li].Button.PropWidth  := LButtonWidth - FButtons[Li].Margins.Left - FButtons[Li].Margins.Right;
      FButtons[Li].Button.PropHeight := LBarH - FButtons[Li].Margins.Top - FButtons[Li].Margins.Bottom;
      End;

   If FButtons[Li].HasCorners Then
      FButtons[Li].Button.Background.Radius(
         FButtons[Li].Corners.Left, FButtons[Li].Corners.Top,
         FButtons[Li].Corners.Right, FButtons[Li].Corners.Bottom).Done;
   End;

If Length(FButtons) > 0 Then
   Begin
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      FIndex.Visible(False)
   Else
      Begin
      FIndex.PropWidth  := LButtonWidth  - FIndexMargins.Left - FIndexMargins.Right;
      FIndex.PropHeight := LBarH         - FIndexMargins.Top  - FIndexMargins.Bottom;
      FIndex.PropY      := FIndexMargins.Top;
      If FSelectedIndex >= 0 Then
         Begin
         FIndex.Visible(True);
         If FTrackingProgress Then
            FIndex.PropX := (FIndicatorProgress * LButtonWidth) + FIndexMargins.Left
         Else If FIndexAnimId = 0 Then
            FIndex.PropX := (FSelectedIndex * LButtonWidth) + FIndexMargins.Left;
         End
      Else
         FIndex.Visible(False);
      End;
   End;
End;

Procedure TNeoNaviBar.SelectIndex(Const aIndex : Integer);
Var
   LTargetX     : Single;
   LButtonWidth : Single;
   LWasSelected : Integer;
Begin
If (aIndex < 0) Or (aIndex > High(FButtons)) Then Exit;
If FSelectedIndex = aIndex Then Exit;

LWasSelected      := FSelectedIndex;
FSelectedIndex    := aIndex;
FTrackingProgress := False;
LButtonWidth      := GetButtonWidth;

LTargetX := (aIndex * LButtonWidth) + FIndexMargins.Left;
If FIndexAnimId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FIndexAnimId);
   FIndexAnimId := 0;
   End;

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   FIndex.Visible(False);
   UpdateButtonsColors;
   End
Else If (LWasSelected < 0) Or (FIndex.PropWidth <= 0) Then
   Begin
   FIndex.PropX := LTargetX;
   FIndex.Visible(True);
   UpdateButtonsColors;
   End
Else
   Begin
   FIndexAnimId := TNeoAnimator.Setup
      .StartFrom(FIndex.PropX)
      .FinishAt(LTargetX)
      .Duration(0.25)
      .Interpolation.Cubic
      .AniType.EaseOut
      .AnimateFloat(
         Procedure(aId : Integer; aValue : Single)
         Begin
         FIndex.PropX := aValue;
         If LButtonWidth > 0 Then
            UpdateButtonsColorProgress(EnsureRange((aValue - FIndexMargins.Left) / LButtonWidth, 0.0, High(FButtons)));
         End)
      .OnFinish(
         Procedure
         Begin
         FIndexAnimId := 0;
         UpdateButtonsColors;
         End)
      .Start;
   End;

If Assigned(FOnChange) Then FOnChange(aIndex);
If Assigned(FOnSelect) Then FOnSelect(aIndex, FButtons[aIndex].FrameName);
End;

Procedure TNeoNaviBar.SetIndicatorProgress(Const aProgress : Single);
Var
   LButtonWidth : Single;
   LMaxIdx      : Single;
   LClamped     : Single;
   LNewX        : Single;
Begin
If (Length(FButtons) = 0) Or (Not Assigned(FIndex)) Then Exit;
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then Exit;
LButtonWidth := GetButtonWidth;
If LButtonWidth <= 0 Then Exit;
If FIndexAnimId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FIndexAnimId);
   FIndexAnimId := 0;
   End;
LMaxIdx            := Length(FButtons) - 1;
LClamped           := EnsureRange(aProgress, -0.15, LMaxIdx + 0.15);
FTrackingProgress  := True;
FIndicatorProgress := LClamped;
LNewX              := (LClamped * LButtonWidth) + FIndexMargins.Left;
If Not FIndex.PropVisible Then
   FIndex.Visible(True);
If Not SameValue(FIndex.PropX, LNewX, 0.25) Then
   FIndex.PropX := LNewX;
UpdateButtonsColorProgress(EnsureRange(aProgress, 0.0, LMaxIdx));
End;

Procedure TNeoNaviBar.SyncSelectedIndex(Const aIndex : Integer; Const aAnimateIndicator : Boolean);
Var
   LButtonWidth : Single;
Begin
If (aIndex < 0) Or (aIndex > High(FButtons)) Then Exit;
If aAnimateIndicator Then
   Begin
   SelectIndex(aIndex);
   Exit;
   End;
If FIndexAnimId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FIndexAnimId);
   FIndexAnimId := 0;
   End;
FTrackingProgress := False;
FSelectedIndex    := aIndex;
UpdateButtonsColors;
LButtonWidth := GetButtonWidth;
If Assigned(FIndex) And (LButtonWidth > 0) Then
   Begin
   FIndex.Visible(True);
   FIndex.PropX := (aIndex * LButtonWidth) + FIndexMargins.Left;
   End;
InvalidateControl;
End;

Function TNeoNaviBar.SetBadge(Const aIndex : Integer; Const aValue : String) : TNeoNaviBar;
Begin
Result := Self;
If (aIndex < 0) Or (aIndex > High(FButtons)) Then Exit;
FButtons[aIndex].Button.PropBadge.Caption(aValue);
UpdateButtonsColors;
FButtons[aIndex].Button.PropBadge.Visible(aValue <> '');
InvalidateControl;
End;

Function TNeoNaviBar.SetBadge(Const aIndex : Integer; Const aValue : Integer) : TNeoNaviBar;
Begin
If aValue <= 0 Then
   Result := SetBadge(aIndex, '')
Else
   Result := SetBadge(aIndex, IntToStr(aValue));
End;

Function TNeoNaviBar.BeginConfig : TNeoNaviBarBuilder;
Begin
Result := TNeoNaviBarBuilder.Create(Self);
End;

{ ============================================================================ }
{ TNeoNaviBarBuilder                                                            }
{ ============================================================================ }

Constructor TNeoNaviBarBuilder.Create(aOwner : TNeoNaviBar);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoNaviBarBuilder.Role : TNeoRolePicker<TNeoNaviBarBuilder>;
Begin
Result := TNeoRolePicker<TNeoNaviBarBuilder>.Create(
   Procedure(aRole : TNeoRole)
   Begin
   FOwner.SetRole(aRole);
   End, Self);
End;

Function TNeoNaviBarBuilder.Roles : TNeoRolePicker<TNeoNaviBarBuilder>;
Begin
Result := Role;
End;

Function TNeoNaviBarBuilder.Margin(Const aAll : Single) : TNeoNaviBarBuilder;
Begin
FOwner.Margins(aAll, aAll, aAll, aAll);
Result := Self;
End;

Function TNeoNaviBarBuilder.Margin(Const aLeft, aTop, aRight, aBottom : Single) : TNeoNaviBarBuilder;
Begin
FOwner.Margins(aLeft, aTop, aRight, aBottom);
Result := Self;
End;

Function TNeoNaviBarBuilder.Height(Const aV : Single) : TNeoNaviBarBuilder;
Begin
FOwner.PropBarHeight := aV;
FOwner.PropHeight    := aV;
Result := Self;
End;

Function TNeoNaviBarBuilder.Radius(Const aAll : Single) : TNeoNaviBarBuilder;
Begin
FOwner.Background.Radius(aAll).Done;
Result := Self;
End;

Function TNeoNaviBarBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoNaviBarBuilder;
Begin
FOwner.Background.Radius(aTL, aTR, aBR, aBL).Done;
Result := Self;
End;

Function TNeoNaviBarBuilder.Background : TNeoNaviBarBgBuilder;
Begin
Result := TNeoNaviBarBgBuilder.Create(Self, FOwner);
End;

Function TNeoNaviBarBuilder.Border : TNeoNaviBarBorderBuilder;
Begin
Result := TNeoNaviBarBorderBuilder.Create(Self, FOwner);
End;

Function TNeoNaviBarBuilder.Index : TNeoNaviBarIndexBuilder;
Begin
Result := TNeoNaviBarIndexBuilder.Create(Self, FOwner);
End;

Function TNeoNaviBarBuilder.AddButton : TNeoNaviBarButtonBuilder;
Begin
Result := TNeoNaviBarButtonBuilder.Create(Self);
End;

Function TNeoNaviBarBuilder.IconSize(Const aV : Single) : TNeoNaviBarBuilder;
Begin
FOwner.PropIconSize := aV;
Result := Self;
End;

Function TNeoNaviBarBuilder.IconMargins(Const aV : Single) : TNeoNaviBarBuilder;
Begin
FOwner.PropIconMargins := aV;
Result := Self;
End;

Function TNeoNaviBarBuilder.StartIndex(Const aV : Integer) : TNeoNaviBarBuilder;
Begin
FOwner.SelectIndex(aV);
Result := Self;
End;

Function TNeoNaviBarBuilder.OnChange(Const aV : TProc<Integer>) : TNeoNaviBarBuilder;
Begin
FOwner.PropOnChange := aV;
Result := Self;
End;

Function TNeoNaviBarBuilder.Done : TNeoNaviBar;
Begin
FOwner.UpdateButtonsColors;
FOwner.DoAlign;
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarBgBuilder                                                          }
{ ============================================================================ }

Constructor TNeoNaviBarBgBuilder.Create(aParent : TNeoNaviBarBuilder; aTarget : TNeoNaviBar);
Begin
Inherited Create;
FParent := aParent;
FTarget := aTarget;
End;

Function TNeoNaviBarBgBuilder.Color(Const aV : TAlphaColor) : TNeoNaviBarBgBuilder;
Begin
FTarget.Background.Color(aV).Done;
Result := Self;
End;

Function TNeoNaviBarBgBuilder.Opacity(Const aV : Single) : TNeoNaviBarBgBuilder;
Begin
FTarget.Background.Opacity(aV).Done;
Result := Self;
End;

Function TNeoNaviBarBgBuilder.Radius(Const aV : Single) : TNeoNaviBarBgBuilder;
Begin
FTarget.Background.Radius(aV).Done;
Result := Self;
End;

Function TNeoNaviBarBgBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoNaviBarBgBuilder;
Begin
FTarget.Background.Radius(aTL, aTR, aBR, aBL).Done;
Result := Self;
End;

Function TNeoNaviBarBgBuilder.GradientLinear(Const aC1, aC2 : TAlphaColor; Const aAngle : Single) : TNeoNaviBarBgBuilder;
Begin
FTarget.Background.GradientLinear(aC1, aC2, aAngle).Done;
Result := Self;
End;

Function TNeoNaviBarBgBuilder.None : TNeoNaviBarBgBuilder;
Begin
FTarget.Background.None.Done;
Result := Self;
End;

Function TNeoNaviBarBgBuilder.Done : TNeoNaviBarBuilder;
Begin
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarBorderBuilder                                                      }
{ ============================================================================ }

Constructor TNeoNaviBarBorderBuilder.Create(aParent : TNeoNaviBarBuilder; aTarget : TNeoNaviBar);
Begin
Inherited Create;
FParent := aParent;
FTarget := aTarget;
End;

Function TNeoNaviBarBorderBuilder.Color(Const aV : TAlphaColor) : TNeoNaviBarBorderBuilder;
Begin
FTarget.Background.BorderColor(aV).Done;
Result := Self;
End;

Function TNeoNaviBarBorderBuilder.Width(Const aV : Single) : TNeoNaviBarBorderBuilder;
Begin
FTarget.Background.Thickness(aV).Done;
Result := Self;
End;

Function TNeoNaviBarBorderBuilder.Dashed(Const aGap : Single) : TNeoNaviBarBorderBuilder;
Begin
FTarget.Background.Dashed(aGap).Done;
Result := Self;
End;

Function TNeoNaviBarBorderBuilder.None : TNeoNaviBarBorderBuilder;
Begin
FTarget.Background.BorderNone.Done;
Result := Self;
End;

Function TNeoNaviBarBorderBuilder.Done : TNeoNaviBarBuilder;
Begin
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarIndexBuilder                                                       }
{ ============================================================================ }

Constructor TNeoNaviBarIndexBuilder.Create(aParent : TNeoNaviBarBuilder; aOwner : TNeoNaviBar);
Begin
Inherited Create;
FParent := aParent;
FOwner  := aOwner;
End;

Function TNeoNaviBarIndexBuilder.Margin(Const aAll : Single) : TNeoNaviBarIndexBuilder;
Begin
FOwner.FIndexMargins := TRectF.Create(aAll, aAll, aAll, aAll);
Result := Self;
End;

Function TNeoNaviBarIndexBuilder.Margin(Const aLeft, aTop, aRight, aBottom : Single) : TNeoNaviBarIndexBuilder;
Begin
FOwner.FIndexMargins := TRectF.Create(aLeft, aTop, aRight, aBottom);
Result := Self;
End;

Function TNeoNaviBarIndexBuilder.Background : TNeoNaviBarIndexBgBuilder;
Begin
Result := TNeoNaviBarIndexBgBuilder.Create(Self, FOwner.FIndex);
End;

Function TNeoNaviBarIndexBuilder.Border : TNeoNaviBarIndexBorderBuilder;
Begin
Result := TNeoNaviBarIndexBorderBuilder.Create(Self, FOwner.FIndex);
End;

Function TNeoNaviBarIndexBuilder.Done : TNeoNaviBarBuilder;
Begin
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarIndexBgBuilder                                                     }
{ ============================================================================ }

Constructor TNeoNaviBarIndexBgBuilder.Create(aParent : TNeoNaviBarIndexBuilder; aTarget : TNeoRectangle);
Begin
Inherited Create;
FParent := aParent;
FTarget := aTarget;
End;

Function TNeoNaviBarIndexBgBuilder.Color(Const aV : TAlphaColor) : TNeoNaviBarIndexBgBuilder;
Begin
FTarget.Background.Color(aV).Done;
Result := Self;
End;

Function TNeoNaviBarIndexBgBuilder.Opacity(Const aV : Single) : TNeoNaviBarIndexBgBuilder;
Begin
FTarget.Background.Opacity(aV).Done;
Result := Self;
End;

Function TNeoNaviBarIndexBgBuilder.Radius(Const aV : Single) : TNeoNaviBarIndexBgBuilder;
Begin
FTarget.Background.Radius(aV).Done;
Result := Self;
End;

Function TNeoNaviBarIndexBgBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoNaviBarIndexBgBuilder;
Begin
FTarget.Background.Radius(aTL, aTR, aBR, aBL).Done;
Result := Self;
End;

Function TNeoNaviBarIndexBgBuilder.Radius(Const aRadius : TNeoRadius) : TNeoNaviBarIndexBgBuilder;
Begin
FTarget.Background.Radius(aRadius).Done;
Result := Self;
End;

Function TNeoNaviBarIndexBgBuilder.GradientLinear(Const aC1, aC2 : TAlphaColor; Const aAngle : Single) : TNeoNaviBarIndexBgBuilder;
Begin
FTarget.Background.GradientLinear(aC1, aC2, aAngle).Done;
Result := Self;
End;

Function TNeoNaviBarIndexBgBuilder.None : TNeoNaviBarIndexBgBuilder;
Begin
FTarget.Background.None.Done;
Result := Self;
End;

Function TNeoNaviBarIndexBgBuilder.Done : TNeoNaviBarIndexBuilder;
Begin
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarIndexBorderBuilder                                                 }
{ ============================================================================ }

Constructor TNeoNaviBarIndexBorderBuilder.Create(aParent : TNeoNaviBarIndexBuilder; aTarget : TNeoRectangle);
Begin
Inherited Create;
FParent := aParent;
FTarget := aTarget;
End;

Function TNeoNaviBarIndexBorderBuilder.Color(Const aV : TAlphaColor) : TNeoNaviBarIndexBorderBuilder;
Begin
FTarget.Background.BorderColor(aV).Done;
Result := Self;
End;

Function TNeoNaviBarIndexBorderBuilder.Width(Const aV : Single) : TNeoNaviBarIndexBorderBuilder;
Begin
FTarget.Background.Thickness(aV).Done;
Result := Self;
End;

Function TNeoNaviBarIndexBorderBuilder.Dashed(Const aGap : Single) : TNeoNaviBarIndexBorderBuilder;
Begin
FTarget.Background.Dashed(aGap).Done;
Result := Self;
End;

Function TNeoNaviBarIndexBorderBuilder.None : TNeoNaviBarIndexBorderBuilder;
Begin
FTarget.Background.BorderNone.Done;
Result := Self;
End;

Function TNeoNaviBarIndexBorderBuilder.Done : TNeoNaviBarIndexBuilder;
Begin
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarButtonBuilder                                                      }
{ ============================================================================ }

Constructor TNeoNaviBarButtonBuilder.Create(aParent : TNeoNaviBarBuilder);
Begin
Inherited Create;
FParent     := aParent;
FButton     := TNeoIconTextButton.Create;
FButton.UseTheme(False);
FMargins    := TRectF.Create(0, 0, 0, 0);
FHasCorners := False;
FCorners    := TRectF.Create(0, 0, 0, 0);
FFrameName  := '';
FIconColor       := TAlphaColorRec.Null;
FTextColor       := TAlphaColorRec.Null;
FSelectIconColor := TAlphaColorRec.Null;
FSelectTextColor := TAlphaColorRec.Null;
FIconSize        := 0;
FIconMargins     := 0;
End;

Function TNeoNaviBarButtonBuilder.Margin(Const aAll : Single) : TNeoNaviBarButtonBuilder;
Begin
FMargins := TRectF.Create(aAll, aAll, aAll, aAll);
Result   := Self;
End;

Function TNeoNaviBarButtonBuilder.Margin(Const aLeft, aTop, aRight, aBottom : Single) : TNeoNaviBarButtonBuilder;
Begin
FMargins := TRectF.Create(aLeft, aTop, aRight, aBottom);
Result   := Self;
End;

Function TNeoNaviBarButtonBuilder.Radius(Const aAll : Single) : TNeoNaviBarButtonBuilder;
Begin
FHasCorners := True;
FCorners    := TRectF.Create(aAll, aAll, aAll, aAll);
Result      := Self;
End;

Function TNeoNaviBarButtonBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoNaviBarButtonBuilder;
Begin
FHasCorners := True;
FCorners    := TRectF.Create(aTL, aTR, aBR, aBL);
Result      := Self;
End;

Function TNeoNaviBarButtonBuilder.Frame(Const aName : String) : TNeoNaviBarButtonBuilder;
Begin
FFrameName := aName;
Result     := Self;
End;

Function TNeoNaviBarButtonBuilder.Icon : TNeoNaviBarBtnIconBuilder;
Begin
Result := TNeoNaviBarBtnIconBuilder.Create(Self, FButton.PropIcon);
End;

Function TNeoNaviBarButtonBuilder.Text : TNeoNaviBarBtnTextBuilder;
Begin
Result := TNeoNaviBarBtnTextBuilder.Create(Self, FButton.propText);
End;

Function TNeoNaviBarButtonBuilder.Badge : TNeoNaviBarBtnBadgeBuilder;
Begin
Result := TNeoNaviBarBtnBadgeBuilder.Create(Self, FButton.PropBadge);
End;

Function TNeoNaviBarButtonBuilder.Done : TNeoNaviBarBuilder;
Var
   LInfo : TNeoNaviBarButtonInfo;
Begin
LInfo.Button     := FButton;
LInfo.Margins    := FMargins;
LInfo.HasCorners := FHasCorners;
LInfo.Corners    := FCorners;
LInfo.FrameName  := FFrameName;
LInfo.IconColor       := FIconColor;
LInfo.TextColor       := FTextColor;
LInfo.SelectIconColor := FSelectIconColor;
LInfo.SelectTextColor := FSelectTextColor;
LInfo.IconSize        := FIconSize;
LInfo.IconMargins     := FIconMargins;
FParent.FOwner.AddButtonInfo(LInfo);
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarBtnIconBuilder                                                     }
{ ============================================================================ }

Constructor TNeoNaviBarBtnIconBuilder.Create(aParent : TNeoNaviBarButtonBuilder; aIconDef : TNeoIconDefinitions);
Begin
Inherited Create;
FParent  := aParent;
FIconDef := aIconDef;
End;

Function TNeoNaviBarBtnIconBuilder.Name(Const aValue : String) : TNeoNaviBarBtnIconBuilder;
Begin
FIconDef.Name(aValue);
Result := Self;
End;

Function TNeoNaviBarBtnIconBuilder.Color(Const aValue : TAlphaColor) : TNeoNaviBarBtnIconBuilder;
Begin
FIconDef.Color(aValue);
FParent.FIconColor := aValue;
Result := Self;
End;

Function TNeoNaviBarBtnIconBuilder.Thickness(Const aValue : Single) : TNeoNaviBarBtnIconBuilder;
Begin
FIconDef.Thickness(aValue);
Result := Self;
End;

Function TNeoNaviBarBtnIconBuilder.StrokeColor(Const aValue : TAlphaColor) : TNeoNaviBarBtnIconBuilder;
Begin
FIconDef.StrokeColor(aValue);
Result := Self;
End;

Function TNeoNaviBarBtnIconBuilder.SelectColor(Const aValue : TAlphaColor) : TNeoNaviBarBtnIconBuilder;
Begin
FParent.FSelectIconColor := aValue;
Result := Self;
End;

Function TNeoNaviBarBtnIconBuilder.Angle(Const aValue : Single) : TNeoNaviBarBtnIconBuilder;
Begin
FIconDef.Angle(aValue);
Result := Self;
End;

Function TNeoNaviBarBtnIconBuilder.Margins(Const aValue : Single) : TNeoNaviBarBtnIconBuilder;
Begin
FIconDef.Size(1.0 - aValue);
FParent.FIconMargins := aValue;
FParent.FIconSize    := FIconDef.PropSize;
Result := Self;
End;

Function TNeoNaviBarBtnIconBuilder.Size(Const aValue : Single) : TNeoNaviBarBtnIconBuilder;
Begin
FIconDef.Size(aValue);
FParent.FIconSize    := FIconDef.PropSize;
FParent.FIconMargins := 1.0 - FIconDef.PropSize;
Result := Self;
End;

Function TNeoNaviBarBtnIconBuilder.Done : TNeoNaviBarButtonBuilder;
Begin
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarBtnTextBuilder                                                     }
{ ============================================================================ }

Constructor TNeoNaviBarBtnTextBuilder.Create(aParent : TNeoNaviBarButtonBuilder; aTextDef : TNeoTextDefinitions);
Begin
Inherited Create;
FParent  := aParent;
FTextDef := aTextDef;
End;

Function TNeoNaviBarBtnTextBuilder.Value(Const aValue : String) : TNeoNaviBarBtnTextBuilder;
Begin
FTextDef.Text(aValue);
Result := Self;
End;

Function TNeoNaviBarBtnTextBuilder.Value(Const aLang : TNeoLang; Const aValue : String) : TNeoNaviBarBtnTextBuilder;
Begin
FTextDef.Text(aLang, aValue);
Result := Self;
End;

Function TNeoNaviBarBtnTextBuilder.Value(Const aItems : Array Of TNeoLangText) : TNeoNaviBarBtnTextBuilder;
Begin
FTextDef.Text(aItems);
Result := Self;
End;

Function TNeoNaviBarBtnTextBuilder.FontFamily(Const aValue : String) : TNeoNaviBarBtnTextBuilder;
Begin
FTextDef.FontFamily(aValue);
Result := Self;
End;

Function TNeoNaviBarBtnTextBuilder.FontSize(Const aValue : Single) : TNeoNaviBarBtnTextBuilder;
Begin
FTextDef.FontSize(aValue);
Result := Self;
End;

Procedure TNeoNaviBarBtnTextBuilder.SetFontWeight(Const aValue : TSkFontWeight);
Begin
FTextDef.PropFontWeight := aValue;
End;

Function TNeoNaviBarBtnTextBuilder.FontWeight : TNeoFontWeightValuePicker<TNeoNaviBarBtnTextBuilder>;
Begin
Result := TNeoFontWeightValuePicker<TNeoNaviBarBtnTextBuilder>.Create(
   Procedure(aValue : TSkFontWeight)
   Begin
   FTextDef.PropFontWeight := aValue;
   End, Self);
End;

Function TNeoNaviBarBtnTextBuilder.FontColor(Const aValue : TAlphaColor) : TNeoNaviBarBtnTextBuilder;
Begin
FTextDef.FontColor(aValue);
FParent.FTextColor := aValue;
Result := Self;
End;

Function TNeoNaviBarBtnTextBuilder.SelectColor(Const aValue : TAlphaColor) : TNeoNaviBarBtnTextBuilder;
Begin
FParent.FSelectTextColor := aValue;
Result := Self;
End;

Function TNeoNaviBarBtnTextBuilder.HorzAlignLeading  : TNeoNaviBarBtnTextBuilder; Begin FTextDef.HorzAlignLeading;  Result := Self; End;
Function TNeoNaviBarBtnTextBuilder.HorzAlignCenter   : TNeoNaviBarBtnTextBuilder; Begin FTextDef.HorzAlignCenter;   Result := Self; End;
Function TNeoNaviBarBtnTextBuilder.HorzAlignTrailing : TNeoNaviBarBtnTextBuilder; Begin FTextDef.HorzAlignTrailing; Result := Self; End;
Function TNeoNaviBarBtnTextBuilder.VertAlignLeading  : TNeoNaviBarBtnTextBuilder; Begin FTextDef.VertAlignLeading;  Result := Self; End;
Function TNeoNaviBarBtnTextBuilder.VertAlignCenter   : TNeoNaviBarBtnTextBuilder; Begin FTextDef.VertAlignCenter;   Result := Self; End;
Function TNeoNaviBarBtnTextBuilder.VertAlignTrailing : TNeoNaviBarBtnTextBuilder; Begin FTextDef.VertAlignTrailing; Result := Self; End;

Function TNeoNaviBarBtnTextBuilder.HorzAlign : TNeoTextAlignValuePicker<TNeoNaviBarBtnTextBuilder>;
Begin
Result := TNeoTextAlignValuePicker<TNeoNaviBarBtnTextBuilder>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   FTextDef.PropHorzAlign := aValue;
   End, Self);
End;

Function TNeoNaviBarBtnTextBuilder.VertAlign : TNeoTextAlignValuePicker<TNeoNaviBarBtnTextBuilder>;
Begin
Result := TNeoTextAlignValuePicker<TNeoNaviBarBtnTextBuilder>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   FTextDef.PropVertAlign := aValue;
   End, Self);
End;

Function TNeoNaviBarBtnTextBuilder.Done : TNeoNaviBarButtonBuilder;
Begin
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarBtnBadgeBuilder                                                    }
{ ============================================================================ }

Constructor TNeoNaviBarBtnBadgeBuilder.Create(aParent : TNeoNaviBarButtonBuilder; aBadge : TNeoBadge);
Begin
Inherited Create;
FParent := aParent;
FBadge  := aBadge;
End;

Function TNeoNaviBarBtnBadgeBuilder.Value(Const aValue : String) : TNeoNaviBarBtnBadgeBuilder;
Begin
FBadge.Caption(aValue);
FBadge.Visible(aValue <> '');
Result := Self;
End;

Function TNeoNaviBarBtnBadgeBuilder.Value(Const aValue : Integer) : TNeoNaviBarBtnBadgeBuilder;
Begin
If aValue <= 0 Then
   Result := Value('')
Else
   Result := Value(IntToStr(aValue));
End;

Procedure TNeoNaviBarBtnBadgeBuilder.SetBadgeAlign(Const aHorz, aVert : TNeoBadgeAlignment);
Begin
FBadge.SetBadgeAlign(aHorz, aVert);
End;

Function TNeoNaviBarBtnBadgeBuilder.Align : TNeoBadgeCornerPicker<TNeoNaviBarBtnBadgeBuilder>;
Begin
Result := TNeoBadgeCornerPicker<TNeoNaviBarBtnBadgeBuilder>.Create(
   Procedure(aHorz, aVert : TNeoBadgeAlignment)
   Begin
   FBadge.SetBadgeAlign(aHorz, aVert);
   End, Self);
End;

Function TNeoNaviBarBtnBadgeBuilder.MidOnBorder(Const aValue : Boolean) : TNeoNaviBarBtnBadgeBuilder;
Begin
FBadge.MidOnBorder(aValue);
Result := Self;
End;

Function TNeoNaviBarBtnBadgeBuilder.Color(Const aValue : TAlphaColor) : TNeoNaviBarBtnBadgeBuilder;
Begin
If aValue <> TAlphaColorRec.Null Then
   FBadge.Background.Color(aValue).Done;
Result := Self;
End;

Function TNeoNaviBarBtnBadgeBuilder.TextColor(Const aValue : TAlphaColor) : TNeoNaviBarBtnBadgeBuilder;
Begin
If aValue <> TAlphaColorRec.Null Then
   FBadge.PropTextSettings.FontColor(aValue);
Result := Self;
End;

Function TNeoNaviBarBtnBadgeBuilder.BorderColor(Const aValue : TAlphaColor) : TNeoNaviBarBtnBadgeBuilder;
Begin
If aValue <> TAlphaColorRec.Null Then
   FBadge.Background.BorderColor(aValue).Done;
Result := Self;
End;

Function TNeoNaviBarBtnBadgeBuilder.Thickness(Const aValue : Single) : TNeoNaviBarBtnBadgeBuilder;
Begin
FBadge.Background.Thickness(aValue).Done;
Result := Self;
End;

Function TNeoNaviBarBtnBadgeBuilder.Size(Const aValue : Single) : TNeoNaviBarBtnBadgeBuilder;
Begin
If aValue > 0 Then
   FBadge.PropHeight := aValue;
Result := Self;
End;

Function TNeoNaviBarBtnBadgeBuilder.Done : TNeoNaviBarButtonBuilder;
Begin
Result := FParent;
Free;
End;

end.
