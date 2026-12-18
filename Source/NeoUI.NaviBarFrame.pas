{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.NaviBarFrame;

{ ============================================================================ }
{ TNeoNaviBarFrame — Frame da pilha + container dos tabs                        }
{                                                                              }
{ Este frame entra/sai via FrameManager.Show (animacoes de transicao normais).  }
{ Os frames filhos em FContentArea NAO vao para a pilha: LoadFrames,           }
{ SelectIndex e scroll horizontal controlam apenas os tabs.                    }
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
   NeoUI.Objects,
   NeoUI.WidgetBase,
   NeoUI.Buttons,
   NeoUI.Text,
   NeoUI.FrameBase,
   NeoUI.NaviBar,
   NeoUI.Ani,
   NeoUI.Theme,
   NeoUI.PubSub;

Type

   { Forward Declarations }
   TNeoNaviBarFrame                   = Class;
   TNeoNaviBarFrameBuilder            = Class;
   TNeoNaviBarFrameWidgetBuilder      = Class;
   TNeoNaviBarFrameBgBuilder          = Class;
   TNeoNaviBarFrameBorderBuilder      = Class;
   TNeoNaviBarFrameIndexBuilder       = Class;
   TNeoNaviBarFrameIndexBgBuilder     = Class;
   TNeoNaviBarFrameIndexBorderBuilder = Class;
   TNeoNaviBarFrameButtonBuilder      = Class;
   TNeoNaviBarFrameBtnIconBuilder     = Class;
   TNeoNaviBarFrameBtnTextBuilder     = Class;
   TNeoNaviBarFrameBtnBadgeBuilder    = Class;

   TNeoNaviBarFramePosition = (Top, Bottom);

   { Mini-DSL: Comportamento do Voltar na NaviBar }
   TNeoNaviBarBackPicker = Record
   Private
      FOwner : TNeoNaviBarFrame;
   Public
      Class Function Make(aOwner : TNeoNaviBarFrame) : TNeoNaviBarBackPicker; Static;
      Function PopFrame     : TNeoNaviBarFrame;
      Function StepPrevious : TNeoNaviBarFrame;
      Function BackToFirst  : TNeoNaviBarFrame;
   End;

   TNeoNaviBarBuilderBackPicker = Record
   Private
      FOwner : TNeoNaviBarFrameBuilder;
   Public
      Class Function Make(aOwner : TNeoNaviBarFrameBuilder) : TNeoNaviBarBuilderBackPicker; Static;
      Function PopFrame     : TNeoNaviBarFrameBuilder;
      Function StepPrevious : TNeoNaviBarFrameBuilder;
      Function BackToFirst  : TNeoNaviBarFrameBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarFrame                                                         }
   { ======================================================================== }
   TNeoNaviBarFrame = Class(TNeoFrameBase, INeoTouchAxis)
   Private
      FNaviBar         : TNeoNaviBar;
      FContentArea     : TNeoCoreControl;
      FPosition        : TNeoNaviBarFramePosition;
      FSelectedIndex   : Integer;
      FActiveIndex     : Integer;
      FStartIndex      : Integer;
      FScrollAnimId    : Integer;
      FScrollGen       : Integer;
      FScrollSettled   : Boolean;
      FCurrentScroll   : Single;
      FOnChange        : TProc<Integer>;
      FOnSelectFrame   : TProc<Integer, String>;
      FFloatingButtons : Boolean;
      FSwipeTabs       : Boolean;
      FDragging        : Boolean;
      FDragStartX      : Single;
      FDragStartScroll : Single;
      FLastDragX       : Single;
      FLastDragTick    : UInt64;
      FDragVelocityX   : Single;
      FBackBehavior    : TNeoBackStepBehavior;
      Function  FrameAt(Const aIndex : Integer) : TNeoFrameBase;
      Function  EnsureFrameAttached(Const aIndex : Integer) : TNeoFrameBase;
      Procedure AttachAllFrames;
      Procedure UpdateFramePositions;
      Procedure FinishTabHandoff;
      Procedure QueueTabHandoff(Const aGen : Integer);
      Procedure BeginDrag(Const aX, aY : Single);
      Procedure UpdateDrag(Const aX : Single);
      Procedure EndDrag;
   Protected
      Procedure DoShow; Override;
      Procedure DoHide; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure   DoAlign; Override;
      Function    TouchControl : TNeoTouchControl; Override;
      Procedure   MouseEvent(aType : TNeoTouchType; aX, aY : Single); Override;
      Function    CanHandleDrag(Const aDx, aDy : Single) : Boolean;
      Procedure   SelectIndex  (Const aIndex : Integer);
      Function    SwipeTabs    (Const aValue : Boolean = True) : TNeoNaviBarFrame;
      Function    SetBadge(Const aIndex : Integer; Const aValue : String)  : TNeoNaviBarFrame; Overload;
      Function    SetBadge(Const aIndex : Integer; Const aValue : Integer) : TNeoNaviBarFrame; Overload;
      Procedure   LoadFrames;
      Function    BeginConfig  : TNeoNaviBarFrameBuilder;
      Function    BackBehavior : TNeoNaviBarBackPicker;
      Procedure   SetBackBehaviorInternal(Const aValue : TNeoBackStepBehavior);
      Function    HandleBack : Boolean; Override;
      Function    CanGoBack  : Boolean; Override;
      Property    PropSelectedIndex : Integer                Read FSelectedIndex;
      Property    PropNaviBar       : TNeoNaviBar            Read FNaviBar;
      Property    PropBackBehavior  : TNeoBackStepBehavior   Read FBackBehavior;
   End;

   { ======================================================================== }
   { Proxies de Builder para TNeoNaviBar                                       }
   { ======================================================================== }

   TNeoNaviBarFrameWidgetBuilder = Class
   Private
      FOwner  : TNeoNaviBar;
      FParent : TNeoNaviBarFrameBuilder;
      FReal   : TNeoNaviBarBuilder;
   Public
      Constructor Create(aOwner : TNeoNaviBar; aParent : TNeoNaviBarFrameBuilder);
      Destructor  Destroy; Override;
      Function Role                                                     : TNeoRolePicker<TNeoNaviBarFrameWidgetBuilder>;
      Function Roles                                                    : TNeoRolePicker<TNeoNaviBarFrameWidgetBuilder>;
      Function Margin     (Const aAll : Single)                         : TNeoNaviBarFrameWidgetBuilder; Overload;
      Function Margin     (Const aLeft, aTop, aRight, aBottom : Single) : TNeoNaviBarFrameWidgetBuilder; Overload;
      Function Height     (Const aV : Single)                           : TNeoNaviBarFrameWidgetBuilder;
      Function Radius    (Const aAll : Single)                         : TNeoNaviBarFrameWidgetBuilder; Overload;
      Function Radius    (Const aTL, aTR, aBR, aBL : Single)           : TNeoNaviBarFrameWidgetBuilder; Overload;
      Function Background                                               : TNeoNaviBarFrameBgBuilder;
      Function Border                                                   : TNeoNaviBarFrameBorderBuilder;
      Function Index                                                    : TNeoNaviBarFrameIndexBuilder;
      Function AddButton                                                : TNeoNaviBarFrameButtonBuilder;
      Function IconSize   (Const aV : Single)                           : TNeoNaviBarFrameWidgetBuilder;
      Function IconMargins(Const aV : Single)                           : TNeoNaviBarFrameWidgetBuilder;
      Function StartIndex (Const aV : Integer)                          : TNeoNaviBarFrameWidgetBuilder;
      Function OnChange   (Const aV : TProc<Integer>)                   : TNeoNaviBarFrameWidgetBuilder;
      Function Done                                                     : TNeoNaviBarFrameBuilder;
   End;

   TNeoNaviBarFrameBgBuilder = Class
   Private
      FParent : TNeoNaviBarFrameWidgetBuilder;
      FReal   : TNeoNaviBarBgBuilder;
   Public
      Constructor Create(aParent : TNeoNaviBarFrameWidgetBuilder; aReal : TNeoNaviBarBgBuilder);
      Destructor  Destroy; Override;
      Function Color (Const aValue : TAlphaColor)            : TNeoNaviBarFrameBgBuilder;
      Function Radius(Const aAll : Single)                   : TNeoNaviBarFrameBgBuilder; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single)     : TNeoNaviBarFrameBgBuilder; Overload;
      Function Done                                          : TNeoNaviBarFrameWidgetBuilder;
   End;

   TNeoNaviBarFrameBorderBuilder = Class
   Private
      FParent : TNeoNaviBarFrameWidgetBuilder;
      FReal   : TNeoNaviBarBorderBuilder;
   Public
      Constructor Create(aParent : TNeoNaviBarFrameWidgetBuilder; aReal : TNeoNaviBarBorderBuilder);
      Destructor  Destroy; Override;
      Function Color(Const aValue : TAlphaColor) : TNeoNaviBarFrameBorderBuilder;
      Function Width(Const aValue : Single)      : TNeoNaviBarFrameBorderBuilder;
      Function Done                              : TNeoNaviBarFrameWidgetBuilder;
   End;

   TNeoNaviBarFrameIndexBuilder = Class
   Private
      FParent : TNeoNaviBarFrameWidgetBuilder;
      FReal   : TNeoNaviBarIndexBuilder;
   Public
      Constructor Create(aParent : TNeoNaviBarFrameWidgetBuilder; aReal : TNeoNaviBarIndexBuilder);
      Destructor  Destroy; Override;
      Function Margin (Const aAll : Single)                  : TNeoNaviBarFrameIndexBuilder; Overload;
      Function Margin (Const aL, aT, aR, aB : Single)        : TNeoNaviBarFrameIndexBuilder; Overload;
      Function Background                                    : TNeoNaviBarFrameIndexBgBuilder;
      Function Border                                        : TNeoNaviBarFrameIndexBorderBuilder;
      Function Done                                          : TNeoNaviBarFrameWidgetBuilder;
   End;

   TNeoNaviBarFrameIndexBgBuilder = Class
   Private
      FParent : TNeoNaviBarFrameIndexBuilder;
      FReal   : TNeoNaviBarIndexBgBuilder;
   Public
      Constructor Create(aParent : TNeoNaviBarFrameIndexBuilder; aReal : TNeoNaviBarIndexBgBuilder);
      Destructor  Destroy; Override;
      Function Color (Const aValue : TAlphaColor)            : TNeoNaviBarFrameIndexBgBuilder;
      Function Radius(Const aAll : Single)                   : TNeoNaviBarFrameIndexBgBuilder; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single)     : TNeoNaviBarFrameIndexBgBuilder; Overload;
      Function Radius(Const aRadius : TNeoRadius)            : TNeoNaviBarFrameIndexBgBuilder; Overload;
      Function Done                                          : TNeoNaviBarFrameIndexBuilder;
   End;

   TNeoNaviBarFrameIndexBorderBuilder = Class
   Private
      FParent : TNeoNaviBarFrameIndexBuilder;
      FReal   : TNeoNaviBarIndexBorderBuilder;
   Public
      Constructor Create(aParent : TNeoNaviBarFrameIndexBuilder; aReal : TNeoNaviBarIndexBorderBuilder);
      Destructor  Destroy; Override;
      Function Color(Const aValue : TAlphaColor) : TNeoNaviBarFrameIndexBorderBuilder;
      Function Width(Const aValue : Single)      : TNeoNaviBarFrameIndexBorderBuilder;
      Function Done                              : TNeoNaviBarFrameIndexBuilder;
   End;

   TNeoNaviBarFrameButtonBuilder = Class
   Private
      FParent : TNeoNaviBarFrameWidgetBuilder;
      FReal   : TNeoNaviBarButtonBuilder;
   Public
      Constructor Create(aParent : TNeoNaviBarFrameWidgetBuilder; aReal : TNeoNaviBarButtonBuilder);
      Destructor  Destroy; Override;
      Function Icon  : TNeoNaviBarFrameBtnIconBuilder;
      Function Text  : TNeoNaviBarFrameBtnTextBuilder;
      Function Badge : TNeoNaviBarFrameBtnBadgeBuilder;
      Function Frame (Const aName : String)                  : TNeoNaviBarFrameButtonBuilder;
      Function Margin(Const aAll : Single)                   : TNeoNaviBarFrameButtonBuilder;
      Function Radius(Const aAll : Single)                   : TNeoNaviBarFrameButtonBuilder; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single)     : TNeoNaviBarFrameButtonBuilder; Overload;
      Function Done                                          : TNeoNaviBarFrameWidgetBuilder;
   End;

   TNeoNaviBarFrameBtnIconBuilder = Class
   Private
      FParent : TNeoNaviBarFrameButtonBuilder;
      FReal   : TNeoNaviBarBtnIconBuilder;
   Public
      Constructor Create(aParent : TNeoNaviBarFrameButtonBuilder; aReal : TNeoNaviBarBtnIconBuilder);
      Destructor  Destroy; Override;
      Function Name  (Const aValue : String)                 : TNeoNaviBarFrameBtnIconBuilder;
      Function Color       (Const aValue : TAlphaColor)       : TNeoNaviBarFrameBtnIconBuilder;
      Function Thickness   (Const aValue : Single)            : TNeoNaviBarFrameBtnIconBuilder;
      Function StrokeColor (Const aValue : TAlphaColor)       : TNeoNaviBarFrameBtnIconBuilder;
      Function SelectColor (Const aValue : TAlphaColor)       : TNeoNaviBarFrameBtnIconBuilder;
      Function Margins    (Const aValue : Single)            : TNeoNaviBarFrameBtnIconBuilder;
      Function Size       (Const aValue : Single)            : TNeoNaviBarFrameBtnIconBuilder;
      Function Done                                          : TNeoNaviBarFrameButtonBuilder;
   End;

   TNeoNaviBarFrameBtnTextBuilder = Class
   Private
      FParent : TNeoNaviBarFrameButtonBuilder;
      FReal   : TNeoNaviBarBtnTextBuilder;
   Public
      Constructor Create(aParent : TNeoNaviBarFrameButtonBuilder; aReal : TNeoNaviBarBtnTextBuilder);
      Destructor  Destroy; Override;
      Function Value    (Const aValue : String)              : TNeoNaviBarFrameBtnTextBuilder; Overload;
      Function Value    (Const aLang : TNeoLang; Const aValue : String) : TNeoNaviBarFrameBtnTextBuilder; Overload;
      Function Value    (Const aItems : Array Of TNeoLangText) : TNeoNaviBarFrameBtnTextBuilder; Overload;
      Function FontSize    (Const aValue : Single)            : TNeoNaviBarFrameBtnTextBuilder;
      Function FontWeight                                     : TNeoFontWeightValuePicker<TNeoNaviBarFrameBtnTextBuilder>;
      Function FontColor   (Const aValue : TAlphaColor)       : TNeoNaviBarFrameBtnTextBuilder;
      Function SelectColor (Const aValue : TAlphaColor)       : TNeoNaviBarFrameBtnTextBuilder;
      Function Done                                          : TNeoNaviBarFrameButtonBuilder;
   End;

   TNeoNaviBarFrameBtnBadgeBuilder = Class
   Private
      FParent : TNeoNaviBarFrameButtonBuilder;
      FReal   : TNeoNaviBarBtnBadgeBuilder;
   Public
      Constructor Create(aParent : TNeoNaviBarFrameButtonBuilder; aReal : TNeoNaviBarBtnBadgeBuilder);
      Destructor  Destroy; Override;
      Function Value    (Const aValue : String)                      : TNeoNaviBarFrameBtnBadgeBuilder; Overload;
      Function Value    (Const aValue : Integer)                     : TNeoNaviBarFrameBtnBadgeBuilder; Overload;
      Function Align                                                  : TNeoBadgeCornerPicker<TNeoNaviBarFrameBtnBadgeBuilder>;
      Function MidOnBorder(Const aValue : Boolean = True)             : TNeoNaviBarFrameBtnBadgeBuilder;
      Function Color       (Const aValue : TAlphaColor)               : TNeoNaviBarFrameBtnBadgeBuilder;
      Function TextColor   (Const aValue : TAlphaColor)               : TNeoNaviBarFrameBtnBadgeBuilder;
      Function BorderColor (Const aValue : TAlphaColor)               : TNeoNaviBarFrameBtnBadgeBuilder;
      Function Thickness   (Const aValue : Single)                    : TNeoNaviBarFrameBtnBadgeBuilder;
      Function Size        (Const aValue : Single)                    : TNeoNaviBarFrameBtnBadgeBuilder;
      Function Done                                                   : TNeoNaviBarFrameButtonBuilder;
   End;

   { ======================================================================== }
   { TNeoNaviBarFrameBuilder — Builder Principal                                    }
   { ======================================================================== }
   TNeoNaviBarFrameBuilder = Class
   Private
      FOwner : TNeoNaviBarFrame;
   Public
      Constructor Create(aOwner : TNeoNaviBarFrame);
      Function Top                                         : TNeoNaviBarFrameBuilder;
      Function Bottom                                      : TNeoNaviBarFrameBuilder;
      Function NaviBar                                     : TNeoNaviBarFrameWidgetBuilder;
      Function StartIndex      (Const aV : Integer)        : TNeoNaviBarFrameBuilder;
      Function FloatingButtons (Const aV : Boolean = True) : TNeoNaviBarFrameBuilder;
      Function SwipeTabs       (Const aV : Boolean = True) : TNeoNaviBarFrameBuilder;
      Function BackBehavior                                : TNeoNaviBarBuilderBackPicker;
      Function OnChange        (Const aV : TProc<Integer>) : TNeoNaviBarFrameBuilder;
      Function Done                                        : TNeoNaviBarFrame;
   End;

Implementation

Uses
   System.Rtti,
   NeoUI.FrameManager,
   NeoUI.VSync;

{ TNeoNaviBarBackPicker }

Class Function TNeoNaviBarBackPicker.Make(aOwner : TNeoNaviBarFrame) : TNeoNaviBarBackPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoNaviBarBackPicker.PopFrame : TNeoNaviBarFrame;
Begin
FOwner.SetBackBehaviorInternal(TNeoBackStepBehavior.bsPopFrame);
Result := FOwner;
End;

Function TNeoNaviBarBackPicker.StepPrevious : TNeoNaviBarFrame;
Begin
FOwner.SetBackBehaviorInternal(TNeoBackStepBehavior.bsStepPrevious);
Result := FOwner;
End;

Function TNeoNaviBarBackPicker.BackToFirst : TNeoNaviBarFrame;
Begin
FOwner.SetBackBehaviorInternal(TNeoBackStepBehavior.bsBackToFirst);
Result := FOwner;
End;

{ TNeoNaviBarBuilderBackPicker }

Class Function TNeoNaviBarBuilderBackPicker.Make(aOwner : TNeoNaviBarFrameBuilder) : TNeoNaviBarBuilderBackPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoNaviBarBuilderBackPicker.PopFrame : TNeoNaviBarFrameBuilder;
Begin
FOwner.FOwner.SetBackBehaviorInternal(TNeoBackStepBehavior.bsPopFrame);
Result := FOwner;
End;

Function TNeoNaviBarBuilderBackPicker.StepPrevious : TNeoNaviBarFrameBuilder;
Begin
FOwner.FOwner.SetBackBehaviorInternal(TNeoBackStepBehavior.bsStepPrevious);
Result := FOwner;
End;

Function TNeoNaviBarBuilderBackPicker.BackToFirst : TNeoNaviBarFrameBuilder;
Begin
FOwner.FOwner.SetBackBehaviorInternal(TNeoBackStepBehavior.bsBackToFirst);
Result := FOwner;
End;

{ ============================================================================ }
{ TNeoNaviBarFrame                                                             }
{ ============================================================================ }

Constructor TNeoNaviBarFrame.Create;
Begin
Inherited Create;
FPosition        := TNeoNaviBarFramePosition.Bottom;
FSelectedIndex   := -1;
FActiveIndex     := -1;
FStartIndex      := 0;
FScrollAnimId    := 0;
FScrollGen       := 0;
FScrollSettled   := True;
FCurrentScroll   := 0;
FFloatingButtons := False;
FSwipeTabs       := True;
FDragging        := False;
FDragStartX      := 0;
FDragStartScroll := 0;
FLastDragX       := 0;
FLastDragTick    := 0;
FDragVelocityX   := 0;
FBackBehavior    := TNeoBackStepBehavior.bsPopFrame;
FContentArea     := TNeoCoreControl.Create; FContentArea.Name('FContentArea');
FNaviBar         := TNeoNaviBar    .Create; FNaviBar    .Name('FNaviBar');
FNaviBar.PropOnSelect :=
   Procedure(aIndex : Integer; aFrame : String)
   Begin
   SelectIndex(aIndex);
   If Assigned(FOnSelectFrame) Then FOnSelectFrame(aIndex, aFrame);
   End;

Children([
   FContentArea.ClipChildren(True),
   FNaviBar
   ]);
FNaviBar.ApplyThemeColors;
TNeoMessageBus.Current.Subscribe('THEME_CHANGED', Self,
   Procedure(aMessage : INeoMessage)
   Begin
   If Assigned(FNaviBar) Then
      FNaviBar.ApplyThemeColors;
   DoAlign;
   End);
End;

Destructor TNeoNaviBarFrame.Destroy;
Var
   Li : Integer;
Begin
TNeoMessageBus.Current.Unsubscribe(Self);
Inc(FScrollGen);
If FScrollAnimId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FScrollAnimId);
   FScrollAnimId := 0;
   End;
If Assigned(FContentArea) And (FContentArea.ChildrenList <> Nil) Then
   For Li := FContentArea.ChildrenList.Count - 1 DownTo 0 Do
      If FContentArea.ChildrenList[Li] Is TNeoFrameBase Then
         TNeoFrameBase(FContentArea.ChildrenList[Li]).HideFrame;
Inherited;
End;

Function TNeoNaviBarFrame.FrameAt(Const aIndex : Integer) : TNeoFrameBase;
Var
   LName  : String;
   LIIntF : INeoFrame;
Begin
Result := Nil;
If Not Assigned(FNaviBar) Then Exit;
If (aIndex < 0) Or (aIndex > High(FNaviBar.PropButtons)) Then Exit;
LName := FNaviBar.PropButtons[aIndex].FrameName;
If LName = '' Then Exit;
LIIntF := TNeoFrameManager.Current.Frame(LName);
If Assigned(LIIntF) And (LIIntF Is TNeoFrameBase) Then
   Result := TNeoFrameBase(LIIntF);
End;

Function TNeoNaviBarFrame.EnsureFrameAttached(Const aIndex : Integer) : TNeoFrameBase;
Begin
Result := FrameAt(aIndex);
If (Result <> Nil) And (Result.PropParent <> FContentArea) Then
   Begin
   Result.Align.None;
   FContentArea.Child(Result);
   Result.ShowFrame;
   End;
End;

Procedure TNeoNaviBarFrame.AttachAllFrames;
Var
   Li : Integer;
Begin
If Not Assigned(FNaviBar) Then Exit;
For Li := 0 To High(FNaviBar.PropButtons) Do
   EnsureFrameAttached(Li);
End;

Procedure TNeoNaviBarFrame.DoAlign;
Var
   LContentY    : Single;
   LContentH    : Single;
   LBarH        : Single;
   LSnapHandoff : Boolean;
Begin
Inherited;
LSnapHandoff := False;
If PropWidth <= 0 Then Exit;
If PropHeight <= 0 Then Exit;

LBarH := FNaviBar.PropBarHeight;
If LBarH <= 0 Then
   LBarH := 56;

{ 1. Posiciona FNaviBar: no modo FloatingButtons, usa as margens do tema (NaviBar.Margins)
  para afastar o fundo flutuante das bordas do frame; no modo fixo, encaixa de ponta a ponta. }
LContentY := 0;
LContentH := PropHeight;

If FFloatingButtons Then
   Begin
   FNaviBar.PropX      := FNaviBar.PropMargins.Left;
   FNaviBar.PropWidth  := Max(0, PropWidth - FNaviBar.PropMargins.Left - FNaviBar.PropMargins.Right);
   FNaviBar.PropHeight := LBarH;
   If FPosition = TNeoNaviBarFramePosition.Bottom Then
      FNaviBar.PropY := PropHeight - LBarH - FNaviBar.PropMargins.Bottom
   Else
      FNaviBar.PropY := FNaviBar.PropMargins.Top;
   End
Else
   Begin
   FNaviBar.PropX      := 0;
   FNaviBar.PropWidth  := PropWidth;
   FNaviBar.PropHeight := LBarH;
   LContentH := Max(0, PropHeight - LBarH);
   If FPosition = TNeoNaviBarFramePosition.Bottom Then
      FNaviBar.PropY := PropHeight - LBarH
   Else
      Begin
      FNaviBar.PropY := 0;
      LContentY      := LBarH;
      End;
   End;

{ Atualiza o scroll horizontal com base no redimensionamento da largura }
If (FContentArea.PropWidth > 0) And Not SameValue(FContentArea.PropWidth, PropWidth, 0.5) Then
   Begin
   If FScrollAnimId <> 0 Then
      Begin
      TNeoAnimator.CancelAnimation(FScrollAnimId);
      FScrollAnimId := 0;
      End;
   Inc(FScrollGen);
   FScrollSettled := True;
   If (FSelectedIndex >= 0) And (FSelectedIndex <= High(FNaviBar.PropButtons)) Then
      FCurrentScroll := FSelectedIndex * PropWidth;
   LSnapHandoff := True;
   End;

{ 2. Posiciona FContentArea }
FContentArea.PropX      := 0;
FContentArea.PropY      := LContentY;
FContentArea.PropWidth  := PropWidth;
FContentArea.PropHeight := LContentH;

{ 3. Posiciona Frames no ContentArea }
UpdateFramePositions;
If LSnapHandoff Or ((FScrollAnimId = 0) And FScrollSettled And (FActiveIndex <> FSelectedIndex)) Then
   QueueTabHandoff(FScrollGen);
If Assigned(FNaviBar) Then
   FNaviBar.DoAlign;
End;

{ OnActivate do frame que entrou e OnDeactivate do que saiu.
  Só corre com o scroll parado e o frame selecionado encostado na tela. }
Procedure TNeoNaviBarFrame.FinishTabHandoff;
Var
   LPrev     : Integer;
   LPrevFrm  : TNeoFrameBase;
   LSelFrm   : TNeoFrameBase;
Begin
If FScrollAnimId <> 0 Then Exit;
If Not FScrollSettled Then Exit;
If FContentArea.PropWidth <= 1 Then Exit;
If FActiveIndex = FSelectedIndex Then Exit;
LSelFrm := FrameAt(FSelectedIndex);
If (LSelFrm <> Nil) And (Abs(LSelFrm.PropX) > 1) Then Exit;
LPrev        := FActiveIndex;
FActiveIndex := FSelectedIndex;
LPrevFrm     := FrameAt(LPrev);
If LPrevFrm <> Nil Then
   LPrevFrm.DeactivateFrame;
If LSelFrm <> Nil Then
   LSelFrm.ActivateFrame;
End;

Procedure TNeoNaviBarFrame.QueueTabHandoff(Const aGen : Integer);
Begin
TNeoVSyncManager.GetInstance.PostTask(
   Procedure
   Begin
   If FScrollGen <> aGen Then Exit;
   FinishTabHandoff;
   End);
End;

Procedure TNeoNaviBarFrame.UpdateFramePositions;
Var
   Li       : Integer;
   LFrame   : TNeoFrameBase;
   LPageW   : Single;
   LPageH   : Single;
   LPosX    : Single;
   LVisible : Boolean;
Begin
If (Not Assigned(FNaviBar)) Or (FContentArea = Nil) Then Exit;
LPageW := FContentArea.PropWidth;
LPageH := FContentArea.PropHeight;
If LPageW <= 0 Then Exit;
For Li := 0 To High(FNaviBar.PropButtons) Do
   Begin
   LFrame := FrameAt(Li);
   If (LFrame <> Nil) And (LFrame.PropParent = FContentArea) Then
      Begin
      LPosX    := (Li * LPageW) - FCurrentScroll;
      LVisible := (LPosX + LPageW > -1) And (LPosX < LPageW + 1);
      If LFrame.PropVisible <> LVisible Then
         LFrame.PropVisible := LVisible;
      If LVisible Then
         Begin
         If Not SameValue(LFrame.PropX, LPosX, 0.25) Then
            LFrame.PropX := LPosX;
         If Not SameValue(LFrame.PropY, 0, 0.25) Then
            LFrame.PropY := 0;
         If Not SameValue(LFrame.PropWidth, LPageW, 0.25) Then
            LFrame.PropWidth := LPageW;
         If Not SameValue(LFrame.PropHeight, LPageH, 0.25) Then
            LFrame.PropHeight := LPageH;
         End;
      End;
   End;
End;

Procedure TNeoNaviBarFrame.LoadFrames;
Begin
AttachAllFrames;
DoAlign;
If (FSelectedIndex < 0) And (FStartIndex >= 0) Then
   SelectIndex(FStartIndex);
End;

Procedure TNeoNaviBarFrame.DoShow;
Begin
Inherited;
AttachAllFrames;
If Assigned(FNaviBar) Then
   FNaviBar.ApplyThemeColors;
DoAlign;
End;

Procedure TNeoNaviBarFrame.DoHide;
Var
   Li     : Integer;
   LFrame : TNeoFrameBase;
Begin
If Assigned(FNaviBar) Then
   For Li := 0 To High(FNaviBar.PropButtons) Do
      Begin
      LFrame := FrameAt(Li);
      If (LFrame <> Nil) And (LFrame.PropParent = FContentArea) Then
         LFrame.HideFrame;
      End;
Inherited;
End;

Procedure TNeoNaviBarFrame.SelectIndex(Const aIndex : Integer);
Var
   LTargetScroll : Single;
   LAnimId       : Integer;
   LGen          : Integer;
Begin
If (aIndex < 0) Or (aIndex > High(FNaviBar.PropButtons)) Then Exit;
If FSelectedIndex = aIndex Then Exit;
FDragging      := False;
FSelectedIndex := aIndex;

EnsureFrameAttached(aIndex);

{ Sincroniza com a Barra se necessário }
If FNaviBar.PropSelectedIndex <> aIndex Then
   FNaviBar.SelectIndex(aIndex);

{ Anima o scroll. OnActivate e OnDeactivate ficam no OnFinish, com o frame parado. }
If Length(FNaviBar.PropButtons) > 0 Then
   Begin
   Inc(FScrollGen);
   LGen := FScrollGen;
   If FScrollAnimId <> 0 Then
      Begin
      TNeoAnimator.CancelAnimation(FScrollAnimId);
      FScrollAnimId := 0;
      End;
   LTargetScroll := aIndex * FContentArea.PropWidth;
   If SameValue(FCurrentScroll, LTargetScroll, 0.5) Then
      Begin
      FScrollSettled := True;
      FCurrentScroll := LTargetScroll;
      UpdateFramePositions;
      QueueTabHandoff(LGen);
      End
   Else
      Begin
      FScrollSettled := False;
      LAnimId := TNeoAnimator.Setup
         .StartFrom(FCurrentScroll)
         .FinishAt(LTargetScroll)
         .Duration(0.3)
         .Interpolation.Cubic
         .AnimateFloat(
            Procedure(aId : Integer; aValue : Single)
            Begin
            If (FScrollGen <> LGen) Or FScrollSettled Then Exit;
            FCurrentScroll := aValue;
            UpdateFramePositions;
            End)
         .OnFinish(
            Procedure
            Begin
            If FScrollGen <> LGen Then Exit;
            FScrollSettled   := True;
            FScrollAnimId    := 0;
            FCurrentScroll   := FSelectedIndex * FContentArea.PropWidth;
            UpdateFramePositions;
            QueueTabHandoff(LGen);
            End)
         .Start;
      FScrollAnimId := LAnimId;
      End;
   End
Else
   Begin
   FScrollSettled := True;
   QueueTabHandoff(FScrollGen);
   End;

If Assigned(FOnChange)      Then FOnChange     (aIndex);
If Assigned(FOnSelectFrame) Then FOnSelectFrame(aIndex, FNaviBar.PropButtons[aIndex].FrameName);
TNeoMessageBus.Current.Publish('TITLEBAR_SYNC', TValue.Empty);
End;

Procedure TNeoNaviBarFrame.SetBackBehaviorInternal(Const aValue : TNeoBackStepBehavior);
Begin
FBackBehavior := aValue;
End;

Function TNeoNaviBarFrame.BackBehavior : TNeoNaviBarBackPicker;
Begin
Result := TNeoNaviBarBackPicker.Make(Self);
End;

Function TNeoNaviBarFrame.HandleBack : Boolean;
Var
   LTabFrame : TNeoFrameBase;
Begin
Result := False;
If FSelectedIndex >= 0 Then
   Begin
   LTabFrame := FrameAt(FSelectedIndex);
   If (LTabFrame <> Nil) And LTabFrame.HandleBack Then
      Exit(True);
   End;
Case FBackBehavior Of
   TNeoBackStepBehavior.bsPopFrame:
      Result := False;
   TNeoBackStepBehavior.bsStepPrevious:
      If FSelectedIndex > 0 Then
         Begin
         SelectIndex(FSelectedIndex - 1);
         Result := True;
         End;
   TNeoBackStepBehavior.bsBackToFirst:
      If (FSelectedIndex >= 0) And (FSelectedIndex <> FStartIndex) Then
         Begin
         SelectIndex(FStartIndex);
         Result := True;
         End;
   End;
End;

Function TNeoNaviBarFrame.CanGoBack : Boolean;
Var
   LTabFrame : TNeoFrameBase;
Begin
Result := False;
If FSelectedIndex >= 0 Then
   Begin
   LTabFrame := FrameAt(FSelectedIndex);
   If (LTabFrame <> Nil) And LTabFrame.CanGoBack Then
      Exit(True);
   End;
Case FBackBehavior Of
   TNeoBackStepBehavior.bsPopFrame:
      Result := False;
   TNeoBackStepBehavior.bsStepPrevious:
      Result := FSelectedIndex > 0;
   TNeoBackStepBehavior.bsBackToFirst:
      Result := (FSelectedIndex >= 0) And (FSelectedIndex <> FStartIndex);
   End;
End;

Function TNeoNaviBarFrame.TouchControl : TNeoTouchControl;
Begin
If FSwipeTabs And Assigned(FNaviBar) And (Length(FNaviBar.PropButtons) > 1) Then
   Result := TNeoTouchControl.tcScroll
Else
   Result := Inherited TouchControl;
End;

Function TNeoNaviBarFrame.CanHandleDrag(Const aDx, aDy : Single) : Boolean;
Begin
Result := FSwipeTabs And Assigned(FNaviBar) And (Length(FNaviBar.PropButtons) > 1) And
          (Abs(aDx) > (Abs(aDy) * 1.25));
End;

Function TNeoNaviBarFrame.SwipeTabs(Const aValue : Boolean) : TNeoNaviBarFrame;
Begin
FSwipeTabs := aValue;
Result     := Self;
End;

Procedure TNeoNaviBarFrame.BeginDrag(Const aX, aY : Single);
Begin
If (Not FSwipeTabs) Or (Not Assigned(FNaviBar)) Or (Length(FNaviBar.PropButtons) <= 1) Then
   Exit;
If (FContentArea = Nil) Or (FContentArea.PropWidth <= 1) Then
   Exit;
{ Ignora arrastos iniciados sobre a própria barra de botões }
If (aY < FContentArea.PropY) Or (aY > (FContentArea.PropY + FContentArea.PropHeight)) Then
   Exit;

If FScrollAnimId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FScrollAnimId);
   FScrollAnimId := 0;
   End;
Inc(FScrollGen);

If FSelectedIndex > 0 Then
   EnsureFrameAttached(FSelectedIndex - 1);
If FSelectedIndex < High(FNaviBar.PropButtons) Then
   EnsureFrameAttached(FSelectedIndex + 1);

FDragging        := True;
FScrollSettled   := False;
FDragStartX      := aX;
FDragStartScroll := FCurrentScroll;
FLastDragX       := aX;
FLastDragTick    := TThread.GetTickCount64;
FDragVelocityX   := 0;
End;

Procedure TNeoNaviBarFrame.UpdateDrag(Const aX : Single);
Const
   cRubberBand = 0.25;
Var
   LPageW     : Single;
   LMaxScroll : Single;
   LNewScroll : Single;
   LNowTick   : UInt64;
   LDtMs      : UInt64;
   LInstVel   : Single;
Begin
If Not FDragging Then
   Exit;
LPageW := FContentArea.PropWidth;
If LPageW <= 1 Then
   Exit;

LNowTick := TThread.GetTickCount64;
LDtMs    := LNowTick - FLastDragTick;
If LDtMs >= 4 Then
   Begin
   LInstVel       := ((aX - FLastDragX) / LDtMs) * 1000.0;
   FDragVelocityX := (LInstVel * 0.65) + (FDragVelocityX * 0.35);
   FLastDragX     := aX;
   FLastDragTick  := LNowTick;
   End;

LMaxScroll := High(FNaviBar.PropButtons) * LPageW;
LNewScroll := FDragStartScroll - (aX - FDragStartX);
If LNewScroll < 0 Then
   LNewScroll := LNewScroll * cRubberBand
Else If LNewScroll > LMaxScroll Then
   LNewScroll := LMaxScroll + ((LNewScroll - LMaxScroll) * cRubberBand);

FCurrentScroll := LNewScroll;
UpdateFramePositions;
FNaviBar.SetIndicatorProgress(FCurrentScroll / LPageW);
End;

Procedure TNeoNaviBarFrame.EndDrag;
Const
   cInertiaFactor = 0.22;
   cSwitchRatio   = 0.55;
Var
   LPageW          : Single;
   LMaxIdx         : Integer;
   LOldIdx         : Integer;
   LTargetIdx      : Integer;
   LDelta          : Single;
   LProjectedDelta : Single;
   LTargetScroll   : Single;
   LDuration       : Single;
   LGen            : Integer;
Begin
If Not FDragging Then
   Exit;
FDragging := False;

If (Not Assigned(FNaviBar)) Or (Length(FNaviBar.PropButtons) = 0) Or
   (FContentArea = Nil) Or (FContentArea.PropWidth <= 1) Then
   Exit;

LPageW  := FContentArea.PropWidth;
LMaxIdx := High(FNaviBar.PropButtons);
LOldIdx := FSelectedIndex;
If (LOldIdx < 0) Or (LOldIdx > LMaxIdx) Then
   LOldIdx := EnsureRange(Round(FCurrentScroll / LPageW), 0, LMaxIdx);

If (TThread.GetTickCount64 - FLastDragTick) > 120 Then
   FDragVelocityX := 0;

{ Arrastar o dedo para a esquerda (vx < 0) avança FCurrentScroll (positivo). }
LDelta          := FCurrentScroll - (LOldIdx * LPageW);
LProjectedDelta := EnsureRange(LDelta - (FDragVelocityX * cInertiaFactor), -LPageW, LPageW);

LTargetIdx := LOldIdx;
If (LProjectedDelta >= (LPageW * cSwitchRatio)) And (LOldIdx < LMaxIdx) Then
   LTargetIdx := LOldIdx + 1
Else If (LProjectedDelta <= -(LPageW * cSwitchRatio)) And (LOldIdx > 0) Then
   LTargetIdx := LOldIdx - 1;

EnsureFrameAttached(LTargetIdx);
LTargetScroll := LTargetIdx * LPageW;
LDuration     := EnsureRange((Abs(LTargetScroll - FCurrentScroll) / LPageW) * 0.30, 0.14, 0.30);

Inc(FScrollGen);
LGen := FScrollGen;

If SameValue(FCurrentScroll, LTargetScroll, 0.5) Then
   Begin
   FScrollSettled := True;
   FCurrentScroll := LTargetScroll;
   UpdateFramePositions;
   FNaviBar.SyncSelectedIndex(LTargetIdx, False);
   If LTargetIdx <> LOldIdx Then
      Begin
      FSelectedIndex := LTargetIdx;
      QueueTabHandoff(LGen);
      If Assigned(FOnChange) Then FOnChange(LTargetIdx);
      If Assigned(FOnSelectFrame) Then FOnSelectFrame(LTargetIdx, FNaviBar.PropButtons[LTargetIdx].FrameName);
      End;
   Exit;
   End;

FScrollAnimId := TNeoAnimator.Setup
   .StartFrom(FCurrentScroll)
   .FinishAt(LTargetScroll)
   .Duration(LDuration)
   .Interpolation.Cubic
   .AniType.EaseOut
   .AnimateFloat(
      Procedure(aId : Integer; aValue : Single)
      Begin
      If (FScrollGen <> LGen) Or FDragging Then Exit;
      FCurrentScroll := aValue;
      UpdateFramePositions;
      If LPageW > 1 Then
         FNaviBar.SetIndicatorProgress(FCurrentScroll / LPageW);
      End)
   .OnFinish(
      Procedure
      Begin
      If (FScrollGen <> LGen) Or FDragging Then Exit;
      FScrollSettled := True;
      FScrollAnimId  := 0;
      FCurrentScroll := LTargetScroll;
      UpdateFramePositions;
      FNaviBar.SyncSelectedIndex(LTargetIdx, False);
      If LTargetIdx <> LOldIdx Then
         Begin
         FSelectedIndex := LTargetIdx;
         QueueTabHandoff(LGen);
         If Assigned(FOnChange) Then FOnChange(LTargetIdx);
         If Assigned(FOnSelectFrame) Then FOnSelectFrame(LTargetIdx, FNaviBar.PropButtons[LTargetIdx].FrameName);
         End;
      End)
   .Start;
End;

Procedure TNeoNaviBarFrame.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
Begin
If FSwipeTabs And Assigned(FNaviBar) And (Length(FNaviBar.PropButtons) > 1) Then
   Begin
   Case aType Of
      TNeoTouchType.ttDown:   BeginDrag(aX, aY);
      TNeoTouchType.ttMove:   UpdateDrag(aX);
      TNeoTouchType.ttUp,
      TNeoTouchType.ttCancel: EndDrag;
      End;
   Exit;
   End;
Inherited MouseEvent(aType, aX, aY);
End;

Function TNeoNaviBarFrame.BeginConfig : TNeoNaviBarFrameBuilder;
Begin
Result := TNeoNaviBarFrameBuilder.Create(Self);
End;

Function TNeoNaviBarFrame.SetBadge(Const aIndex : Integer; Const aValue : String) : TNeoNaviBarFrame;
Begin
FNaviBar.SetBadge(aIndex, aValue);
Result := Self;
End;

Function TNeoNaviBarFrame.SetBadge(Const aIndex : Integer; Const aValue : Integer) : TNeoNaviBarFrame;
Begin
FNaviBar.SetBadge(aIndex, aValue);
Result := Self;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameBuilder                                                            }
{ ============================================================================ }

Constructor TNeoNaviBarFrameBuilder.Create(aOwner : TNeoNaviBarFrame);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoNaviBarFrameBuilder.Top : TNeoNaviBarFrameBuilder;
Begin
FOwner.FPosition := TNeoNaviBarFramePosition.Top;
Result := Self;
End;

Function TNeoNaviBarFrameBuilder.Bottom : TNeoNaviBarFrameBuilder;
Begin
FOwner.FPosition := TNeoNaviBarFramePosition.Bottom;
Result := Self;
End;

Function TNeoNaviBarFrameBuilder.NaviBar : TNeoNaviBarFrameWidgetBuilder;
Begin
Result := TNeoNaviBarFrameWidgetBuilder.Create(FOwner.FNaviBar, Self);
End;

Function TNeoNaviBarFrameBuilder.StartIndex(Const aV : Integer) : TNeoNaviBarFrameBuilder;
Begin
FOwner.FStartIndex := aV;
Result := Self;
End;

Function TNeoNaviBarFrameBuilder.FloatingButtons(Const aV : Boolean) : TNeoNaviBarFrameBuilder;
Begin
FOwner.FFloatingButtons := aV;
Result := Self;
End;

Function TNeoNaviBarFrameBuilder.SwipeTabs(Const aV : Boolean) : TNeoNaviBarFrameBuilder;
Begin
FOwner.FSwipeTabs := aV;
Result := Self;
End;

Function TNeoNaviBarFrameBuilder.OnChange(Const aV : TProc<Integer>) : TNeoNaviBarFrameBuilder;
Begin
FOwner.FOnChange := aV;
Result := Self;
End;

Function TNeoNaviBarFrameBuilder.Done : TNeoNaviBarFrame;
Begin
FOwner.LoadFrames;
FOwner.DoAlign;
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameWidgetBuilder                                                 }
{ ============================================================================ }

Constructor TNeoNaviBarFrameWidgetBuilder.Create(aOwner : TNeoNaviBar; aParent : TNeoNaviBarFrameBuilder);
Begin
Inherited Create;
FOwner  := aOwner;
FParent := aParent;
FReal   := FOwner.BeginConfig;
End;

Destructor TNeoNaviBarFrameWidgetBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameWidgetBuilder.Role : TNeoRolePicker<TNeoNaviBarFrameWidgetBuilder>;
Begin
Result := TNeoRolePicker<TNeoNaviBarFrameWidgetBuilder>.Create(
   Procedure(aRole : TNeoRole)
   Begin
   FOwner.SetRole(aRole);
   End, Self);
End;

Function TNeoNaviBarFrameWidgetBuilder.Roles : TNeoRolePicker<TNeoNaviBarFrameWidgetBuilder>;
Begin
Result := Role;
End;

Function TNeoNaviBarFrameWidgetBuilder.Margin(Const aAll : Single) : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.Margin(aAll);
Result := Self;
End;

Function TNeoNaviBarFrameWidgetBuilder.Margin(Const aLeft, aTop, aRight, aBottom : Single) : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.Margin(aLeft, aTop, aRight, aBottom);
Result := Self;
End;

Function TNeoNaviBarFrameWidgetBuilder.Height(Const aV : Single) : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.Height(aV);
Result := Self;
End;

Function TNeoNaviBarFrameWidgetBuilder.Radius(Const aAll : Single) : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.Radius(aAll);
Result := Self;
End;

Function TNeoNaviBarFrameWidgetBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.Radius(aTL, aTR, aBR, aBL);
Result := Self;
End;

Function TNeoNaviBarFrameWidgetBuilder.Background : TNeoNaviBarFrameBgBuilder;
Begin
Result := TNeoNaviBarFrameBgBuilder.Create(Self, FReal.Background);
End;

Function TNeoNaviBarFrameWidgetBuilder.Border : TNeoNaviBarFrameBorderBuilder;
Begin
Result := TNeoNaviBarFrameBorderBuilder.Create(Self, FReal.Border);
End;

Function TNeoNaviBarFrameWidgetBuilder.Index : TNeoNaviBarFrameIndexBuilder;
Begin
Result := TNeoNaviBarFrameIndexBuilder.Create(Self, FReal.Index);
End;

Function TNeoNaviBarFrameWidgetBuilder.AddButton : TNeoNaviBarFrameButtonBuilder;
Begin
Result := TNeoNaviBarFrameButtonBuilder.Create(Self, FReal.AddButton);
End;

Function TNeoNaviBarFrameWidgetBuilder.IconSize(Const aV : Single) : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.IconSize(aV);
Result := Self;
End;

Function TNeoNaviBarFrameWidgetBuilder.IconMargins(Const aV : Single) : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.IconMargins(aV);
Result := Self;
End;

Function TNeoNaviBarFrameWidgetBuilder.StartIndex(Const aV : Integer) : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.StartIndex(aV);
Result := Self;
End;

Function TNeoNaviBarFrameWidgetBuilder.OnChange(Const aV : TProc<Integer>) : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.OnChange(aV);
Result := Self;
End;

Function TNeoNaviBarFrameWidgetBuilder.Done : TNeoNaviBarFrameBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameBgBuilder                                                     }
{ ============================================================================ }

Constructor TNeoNaviBarFrameBgBuilder.Create(aParent : TNeoNaviBarFrameWidgetBuilder; aReal : TNeoNaviBarBgBuilder);
Begin
FParent := aParent;
FReal   := aReal;
End;

Destructor TNeoNaviBarFrameBgBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameBgBuilder.Color(Const aValue : TAlphaColor) : TNeoNaviBarFrameBgBuilder;
Begin
FReal.Color(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBgBuilder.Radius(Const aAll : Single) : TNeoNaviBarFrameBgBuilder;
Begin
FReal.Radius(aAll);
Result := Self;
End;

Function TNeoNaviBarFrameBgBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoNaviBarFrameBgBuilder;
Begin
FReal.Radius(aTL, aTR, aBR, aBL);
Result := Self;
End;

Function TNeoNaviBarFrameBgBuilder.Done : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameBorderBuilder                                                 }
{ ============================================================================ }

Constructor TNeoNaviBarFrameBorderBuilder.Create(aParent : TNeoNaviBarFrameWidgetBuilder; aReal : TNeoNaviBarBorderBuilder);
Begin
FParent := aParent;
FReal   := aReal;
End;

Destructor TNeoNaviBarFrameBorderBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameBorderBuilder.Color(Const aValue : TAlphaColor) : TNeoNaviBarFrameBorderBuilder;
Begin
FReal.Color(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBorderBuilder.Width(Const aValue : Single) : TNeoNaviBarFrameBorderBuilder;
Begin
FReal.Width(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBorderBuilder.Done : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameIndexBuilder                                                  }
{ ============================================================================ }

Constructor TNeoNaviBarFrameIndexBuilder.Create(aParent : TNeoNaviBarFrameWidgetBuilder; aReal : TNeoNaviBarIndexBuilder);
Begin
FParent := aParent;
FReal   := aReal;
End;

Destructor TNeoNaviBarFrameIndexBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameIndexBuilder.Margin(Const aAll : Single) : TNeoNaviBarFrameIndexBuilder;
Begin
FReal.Margin(aAll);
Result := Self;
End;

Function TNeoNaviBarFrameIndexBuilder.Margin(Const aL, aT, aR, aB : Single) : TNeoNaviBarFrameIndexBuilder;
Begin
FReal.Margin(aL, aT, aR, aB);
Result := Self;
End;

Function TNeoNaviBarFrameIndexBuilder.Background : TNeoNaviBarFrameIndexBgBuilder;
Begin
Result := TNeoNaviBarFrameIndexBgBuilder.Create(Self, FReal.Background);
End;

Function TNeoNaviBarFrameIndexBuilder.Border : TNeoNaviBarFrameIndexBorderBuilder;
Begin
Result := TNeoNaviBarFrameIndexBorderBuilder.Create(Self, FReal.Border);
End;

Function TNeoNaviBarFrameIndexBuilder.Done : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameIndexBgBuilder                                                }
{ ============================================================================ }

Constructor TNeoNaviBarFrameIndexBgBuilder.Create(aParent : TNeoNaviBarFrameIndexBuilder; aReal : TNeoNaviBarIndexBgBuilder);
Begin
FParent := aParent;
FReal   := aReal;
End;

Destructor TNeoNaviBarFrameIndexBgBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameIndexBgBuilder.Color(Const aValue : TAlphaColor) : TNeoNaviBarFrameIndexBgBuilder;
Begin
FReal.Color(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameIndexBgBuilder.Radius(Const aAll : Single) : TNeoNaviBarFrameIndexBgBuilder;
Begin
FReal.Radius(aAll);
Result := Self;
End;

Function TNeoNaviBarFrameIndexBgBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoNaviBarFrameIndexBgBuilder;
Begin
FReal.Radius(aTL, aTR, aBR, aBL);
Result := Self;
End;

Function TNeoNaviBarFrameIndexBgBuilder.Radius(Const aRadius : TNeoRadius) : TNeoNaviBarFrameIndexBgBuilder;
Begin
FReal.Radius(aRadius);
Result := Self;
End;

Function TNeoNaviBarFrameIndexBgBuilder.Done : TNeoNaviBarFrameIndexBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameIndexBorderBuilder                                            }
{ ============================================================================ }

Constructor TNeoNaviBarFrameIndexBorderBuilder.Create(aParent : TNeoNaviBarFrameIndexBuilder; aReal : TNeoNaviBarIndexBorderBuilder);
Begin
FParent := aParent;
FReal   := aReal;
End;

Destructor TNeoNaviBarFrameIndexBorderBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameIndexBorderBuilder.Color(Const aValue : TAlphaColor) : TNeoNaviBarFrameIndexBorderBuilder;
Begin
FReal.Color(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameIndexBorderBuilder.Width(Const aValue : Single) : TNeoNaviBarFrameIndexBorderBuilder;
Begin
FReal.Width(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameIndexBorderBuilder.Done : TNeoNaviBarFrameIndexBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameButtonBuilder                                                 }
{ ============================================================================ }

Constructor TNeoNaviBarFrameButtonBuilder.Create(aParent : TNeoNaviBarFrameWidgetBuilder; aReal : TNeoNaviBarButtonBuilder);
Begin
FParent := aParent;
FReal   := aReal;
End;

Destructor TNeoNaviBarFrameButtonBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameButtonBuilder.Icon : TNeoNaviBarFrameBtnIconBuilder;
Begin
Result := TNeoNaviBarFrameBtnIconBuilder.Create(Self, FReal.Icon);
End;

Function TNeoNaviBarFrameButtonBuilder.Text : TNeoNaviBarFrameBtnTextBuilder;
Begin
Result := TNeoNaviBarFrameBtnTextBuilder.Create(Self, FReal.Text);
End;

Function TNeoNaviBarFrameButtonBuilder.Badge : TNeoNaviBarFrameBtnBadgeBuilder;
Begin
Result := TNeoNaviBarFrameBtnBadgeBuilder.Create(Self, FReal.Badge);
End;

Function TNeoNaviBarFrameButtonBuilder.Frame(Const aName : String) : TNeoNaviBarFrameButtonBuilder;
Begin
FReal.Frame(aName);
Result := Self;
End;

Function TNeoNaviBarFrameButtonBuilder.Margin(Const aAll : Single) : TNeoNaviBarFrameButtonBuilder;
Begin
FReal.Margin(aAll);
Result := Self;
End;

Function TNeoNaviBarFrameButtonBuilder.Radius(Const aAll : Single) : TNeoNaviBarFrameButtonBuilder;
Begin
FReal.Radius(aAll);
Result := Self;
End;

Function TNeoNaviBarFrameButtonBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoNaviBarFrameButtonBuilder;
Begin
FReal.Radius(aTL, aTR, aBR, aBL);
Result := Self;
End;

Function TNeoNaviBarFrameButtonBuilder.Done : TNeoNaviBarFrameWidgetBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameBtnIconBuilder                                                }
{ ============================================================================ }

Constructor TNeoNaviBarFrameBtnIconBuilder.Create(aParent : TNeoNaviBarFrameButtonBuilder; aReal : TNeoNaviBarBtnIconBuilder);
Begin
FParent := aParent;
FReal   := aReal;
End;

Destructor TNeoNaviBarFrameBtnIconBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameBtnIconBuilder.Name(Const aValue : String) : TNeoNaviBarFrameBtnIconBuilder;
Begin
FReal.Name(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnIconBuilder.Color(Const aValue : TAlphaColor) : TNeoNaviBarFrameBtnIconBuilder;
Begin
FReal.Color(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnIconBuilder.Thickness(Const aValue : Single) : TNeoNaviBarFrameBtnIconBuilder;
Begin
FReal.Thickness(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnIconBuilder.StrokeColor(Const aValue : TAlphaColor) : TNeoNaviBarFrameBtnIconBuilder;
Begin
FReal.StrokeColor(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnIconBuilder.SelectColor(Const aValue : TAlphaColor) : TNeoNaviBarFrameBtnIconBuilder;
Begin
FReal.SelectColor(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnIconBuilder.Margins(Const aValue : Single) : TNeoNaviBarFrameBtnIconBuilder;
Begin
FReal.Margins(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnIconBuilder.Size(Const aValue : Single) : TNeoNaviBarFrameBtnIconBuilder;
Begin
FReal.Size(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnIconBuilder.Done : TNeoNaviBarFrameButtonBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameBtnTextBuilder                                                }
{ ============================================================================ }

Constructor TNeoNaviBarFrameBtnTextBuilder.Create(aParent : TNeoNaviBarFrameButtonBuilder; aReal : TNeoNaviBarBtnTextBuilder);
Begin
FParent := aParent;
FReal   := aReal;
End;

Destructor TNeoNaviBarFrameBtnTextBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameBtnTextBuilder.Value(Const aValue : String) : TNeoNaviBarFrameBtnTextBuilder;
Begin
FReal.Value(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnTextBuilder.Value(Const aLang : TNeoLang; Const aValue : String) : TNeoNaviBarFrameBtnTextBuilder;
Begin
FReal.Value(aLang, aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnTextBuilder.Value(Const aItems : Array Of TNeoLangText) : TNeoNaviBarFrameBtnTextBuilder;
Begin
FReal.Value(aItems);
Result := Self;
End;

Function TNeoNaviBarFrameBtnTextBuilder.FontSize(Const aValue : Single) : TNeoNaviBarFrameBtnTextBuilder;
Begin
FReal.FontSize(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnTextBuilder.FontWeight : TNeoFontWeightValuePicker<TNeoNaviBarFrameBtnTextBuilder>;
Begin
Result := TNeoFontWeightValuePicker<TNeoNaviBarFrameBtnTextBuilder>.Create(
   Procedure(aValue : TSkFontWeight)
   Begin
   FReal.SetFontWeight(aValue);
   End, Self);
End;

Function TNeoNaviBarFrameBtnTextBuilder.FontColor(Const aValue : TAlphaColor) : TNeoNaviBarFrameBtnTextBuilder;
Begin
FReal.FontColor(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnTextBuilder.SelectColor(Const aValue : TAlphaColor) : TNeoNaviBarFrameBtnTextBuilder;
Begin
FReal.SelectColor(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnTextBuilder.Done : TNeoNaviBarFrameButtonBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNaviBarFrameBtnBadgeBuilder                                               }
{ ============================================================================ }

Constructor TNeoNaviBarFrameBtnBadgeBuilder.Create(aParent : TNeoNaviBarFrameButtonBuilder; aReal : TNeoNaviBarBtnBadgeBuilder);
Begin
FParent := aParent;
FReal   := aReal;
End;

Destructor TNeoNaviBarFrameBtnBadgeBuilder.Destroy;
Begin
If FReal <> Nil Then FReal.Free;
Inherited;
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.Value(Const aValue : String) : TNeoNaviBarFrameBtnBadgeBuilder;
Begin
FReal.Value(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.Value(Const aValue : Integer) : TNeoNaviBarFrameBtnBadgeBuilder;
Begin
FReal.Value(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.Align : TNeoBadgeCornerPicker<TNeoNaviBarFrameBtnBadgeBuilder>;
Begin
Result := TNeoBadgeCornerPicker<TNeoNaviBarFrameBtnBadgeBuilder>.Create(
   Procedure(aHorz, aVert : TNeoBadgeAlignment)
   Begin
   FReal.SetBadgeAlign(aHorz, aVert);
   End, Self);
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.MidOnBorder(Const aValue : Boolean) : TNeoNaviBarFrameBtnBadgeBuilder;
Begin
FReal.MidOnBorder(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.Color(Const aValue : TAlphaColor) : TNeoNaviBarFrameBtnBadgeBuilder;
Begin
FReal.Color(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.TextColor(Const aValue : TAlphaColor) : TNeoNaviBarFrameBtnBadgeBuilder;
Begin
FReal.TextColor(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.BorderColor(Const aValue : TAlphaColor) : TNeoNaviBarFrameBtnBadgeBuilder;
Begin
FReal.BorderColor(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.Thickness(Const aValue : Single) : TNeoNaviBarFrameBtnBadgeBuilder;
Begin
FReal.Thickness(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.Size(Const aValue : Single) : TNeoNaviBarFrameBtnBadgeBuilder;
Begin
FReal.Size(aValue);
Result := Self;
End;

Function TNeoNaviBarFrameBtnBadgeBuilder.Done : TNeoNaviBarFrameButtonBuilder;
Begin
FReal.Done;
FReal  := Nil;
Result := FParent;
Free;
End;

Function TNeoNaviBarFrameBuilder.BackBehavior : TNeoNaviBarBuilderBackPicker;
Begin
Result := TNeoNaviBarBuilderBackPicker.Make(Self);
End;

End.
