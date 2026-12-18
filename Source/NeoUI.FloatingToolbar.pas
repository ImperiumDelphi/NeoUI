unit NeoUI.FloatingToolbar;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   FMX.Types,
   FMX.Graphics,
   FMX.Controls,
   System.Skia,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.Theme,
   NeoUI.CoreShape,
   NeoUI.CoreControl,
   NeoUI.WidgetBase,
   NeoUI.Buttons,
   NeoUI.Layouts,
   NeoUI.Objects,
   NeoUI.Ani;

Type

   TNeoFloatingToolbar = class;
   TNeoFloatingToolbarBuilder = class;
   TNeoFloatingToolbarFabBuilder = class;
   TNeoFloatingToolbarBtnBuilder = class;
   TNeoFloatingToolbarSubBtnBuilder = class;

   TNeoFabPositionPicker<T> = Record
   Private
      FApply : TProc<TNeoFabPosition>;
      FBack  : T;
      Function Pick(Const aValue : TNeoFabPosition) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoFabPosition>; Const aBack : T) : TNeoFabPositionPicker<T>; Static;
      Function Start    : T;
      Function Left     : T;
      Function Trailing : T;
      Function Right    : T;
   End;

   TNeoFloatingToolbarBuilder = class
   private
      FOwner: TNeoFloatingToolbar;
   public
      constructor Create(aOwner: TNeoFloatingToolbar);
      function AlignFab : TNeoFabPositionPicker<TNeoFloatingToolbarBuilder>;
      function Expanded(const aValue: Boolean): TNeoFloatingToolbarBuilder;
      function ScrollBehavior(const aAutoCollapse: Boolean): TNeoFloatingToolbarBuilder;
      function Fab: TNeoFloatingToolbarFabBuilder;
      function Toolbar: TNeoFloatingToolbarBtnBuilder;
      function Done: TNeoFloatingToolbar;
   end;

   TNeoFloatingToolbarFabBuilder = class
   private
      FParent: TNeoFloatingToolbarBuilder;
      FButton: TNeoIconTextButton;
   public
      constructor Create(aParent: TNeoFloatingToolbarBuilder; aButton: TNeoIconTextButton);
      function IconName(const aValue: String): TNeoFloatingToolbarFabBuilder;
      function Bg(const aColor: TAlphaColor): TNeoFloatingToolbarFabBuilder;
      function IconColor(const aColor: TAlphaColor): TNeoFloatingToolbarFabBuilder;
      function Click(aEvent: TNotifyEvent): TNeoFloatingToolbarFabBuilder;
      function Done: TNeoFloatingToolbarBuilder;
   end;

   TNeoFloatingToolbarBtnBuilder = class
   private
      FParent: TNeoFloatingToolbarBuilder;
      FToolbar: TNeoFloatingToolbar;
   public
      constructor Create(aParent: TNeoFloatingToolbarBuilder; aToolbar: TNeoFloatingToolbar);
      function Button: TNeoFloatingToolbarSubBtnBuilder;
      function Done: TNeoFloatingToolbarBuilder;
   end;

   TNeoFloatingToolbarSubBtnBuilder = class
   private
      FParent: TNeoFloatingToolbarBtnBuilder;
      FButton: TNeoIconTextButton;
   public
      constructor Create(aParent: TNeoFloatingToolbarBtnBuilder; aButton: TNeoIconTextButton);
      function IconName(const aValue: String): TNeoFloatingToolbarSubBtnBuilder;
      function Bg(const aColor: TAlphaColor): TNeoFloatingToolbarSubBtnBuilder;
      function IconColor(const aColor: TAlphaColor): TNeoFloatingToolbarSubBtnBuilder;
      function Click(aEvent: TNotifyEvent): TNeoFloatingToolbarSubBtnBuilder;
      function Done: TNeoFloatingToolbarBtnBuilder;
   end;

   TNeoFloatingToolbar = class(TNeoWidget)
   private
      FContainer: TNeoRectangle;
      FStack: TNeoStackLayout;
      FFab: TNeoIconTextButton;
      
      FFabPosition: TNeoFabPosition;
      FExpanded: Boolean;
      FAutoCollapseOnScroll: Boolean;
      
      FAnimID: Integer;
      FAnimStep: Single;
      
      FGap: Single;
      
      procedure SetExpanded(const aValue: Boolean);
      procedure FabClick(Sender: TObject);
      procedure AnimateExpansion(const aTarget: Single);
   public
      constructor Create; override;
      
      function BeginToolbar: TNeoFloatingToolbarBuilder;
      function Role: TNeoRoleBuilder<TNeoFloatingToolbar>; Overload;
      
      procedure ApplyProgress;
      property PropStack: TNeoStackLayout read FStack;
      property PropFab: TNeoIconTextButton read FFab;
   protected
      procedure Resize; override;
      Procedure ApplyThemeColors; Override;
   Public
      property PropFabPosition: TNeoFabPosition read FFabPosition write FFabPosition;
      property PropExpanded: Boolean read FExpanded write SetExpanded;
      property PropAutoCollapseOnScroll: Boolean read FAutoCollapseOnScroll write FAutoCollapseOnScroll;
   end;

implementation

Type
   TNeoShapeAccess = Class(TNeoCoreShape);

{ Grava o fundo do tema sem ligar a trava. Fundo já travado fica. }
Procedure WriteThemeFill(aShape : TNeoCoreShape; aColor : TAlphaColor);
Begin
If TNeoShapeAccess(aShape).FLockFill Then Exit;
TNeoShapeAccess(aShape).FUseThemeBackground := False;
TNeoShapeAccess(aShape).FBgColor            := aColor;
TNeoShapeAccess(aShape).FBgGradient         := Nil;
TNeoShapeAccess(aShape).FBgShader           := Nil;
TNeoShapeAccess(aShape).FBgShaderDirty      := False;
TNeoShapeAccess(aShape).FBuffer             := Nil;
TNeoShapeAccess(aShape).MarkDirty;
End;

{ ============================================================================ }
{ TNeoFloatingToolbarBuilder }
{ ============================================================================ }

constructor TNeoFloatingToolbarBuilder.Create(aOwner: TNeoFloatingToolbar);
begin
FOwner := aOwner;
end;

{ TNeoFabPositionPicker<T> }

Class Function TNeoFabPositionPicker<T>.Create(Const aApply : TProc<TNeoFabPosition>; Const aBack : T) : TNeoFabPositionPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoFabPositionPicker<T>.Pick(Const aValue : TNeoFabPosition) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoFabPositionPicker<T>.Start    : T; Begin Result := Pick(TNeoFabPosition.fbStart);    End;
Function TNeoFabPositionPicker<T>.Left     : T; Begin Result := Pick(TNeoFabPosition.fbStart);    End;
Function TNeoFabPositionPicker<T>.Trailing : T; Begin Result := Pick(TNeoFabPosition.fbTrailing); End;
Function TNeoFabPositionPicker<T>.Right    : T; Begin Result := Pick(TNeoFabPosition.fbTrailing); End;

Function TNeoFloatingToolbarBuilder.AlignFab : TNeoFabPositionPicker<TNeoFloatingToolbarBuilder>;
Begin
Result := TNeoFabPositionPicker<TNeoFloatingToolbarBuilder>.Create(
   Procedure(aValue : TNeoFabPosition)
   Begin
   FOwner.PropFabPosition := aValue;
   End, Self);
End;

function TNeoFloatingToolbarBuilder.Expanded(const aValue: Boolean): TNeoFloatingToolbarBuilder;
begin
FOwner.PropExpanded := aValue;
Result := Self;
end;

function TNeoFloatingToolbarBuilder.ScrollBehavior(const aAutoCollapse: Boolean): TNeoFloatingToolbarBuilder;
begin
FOwner.PropAutoCollapseOnScroll := aAutoCollapse;
Result := Self;
end;

function TNeoFloatingToolbarBuilder.Fab: TNeoFloatingToolbarFabBuilder;
begin
Result := TNeoFloatingToolbarFabBuilder.Create(Self, FOwner.PropFab);
end;

function TNeoFloatingToolbarBuilder.Toolbar: TNeoFloatingToolbarBtnBuilder;
begin
Result := TNeoFloatingToolbarBtnBuilder.Create(Self, FOwner);
end;

function TNeoFloatingToolbarBuilder.Done: TNeoFloatingToolbar;
begin
FOwner.ApplyProgress;
FOwner.Resize; // Força uma dupla calibracao de dimensões no Owner.
Result := FOwner;
end;

{ ============================================================================ }
{ TNeoFloatingToolbarFabBuilder }
{ ============================================================================ }

constructor TNeoFloatingToolbarFabBuilder.Create(aParent: TNeoFloatingToolbarBuilder; aButton: TNeoIconTextButton);
begin
FParent := aParent;
FButton := aButton;
end;

function TNeoFloatingToolbarFabBuilder.IconName(const aValue: String): TNeoFloatingToolbarFabBuilder;
begin
FButton.IconName(aValue);
Result := Self;
end;

function TNeoFloatingToolbarFabBuilder.Bg(const aColor: TAlphaColor): TNeoFloatingToolbarFabBuilder;
begin
FButton.Background.Color(aColor).Done;
Result := Self;
end;

function TNeoFloatingToolbarFabBuilder.IconColor(const aColor: TAlphaColor): TNeoFloatingToolbarFabBuilder;
begin
FButton.Icon.Color(aColor).Done;
Result := Self;
end;

function TNeoFloatingToolbarFabBuilder.Click(aEvent: TNotifyEvent): TNeoFloatingToolbarFabBuilder;
begin
FButton.PropOnClick := aEvent;
Result := Self;
end;

function TNeoFloatingToolbarFabBuilder.Done: TNeoFloatingToolbarBuilder;
begin
Result := FParent;
end;

{ ============================================================================ }
{ TNeoFloatingToolbarBtnBuilder }
{ ============================================================================ }

constructor TNeoFloatingToolbarBtnBuilder.Create(aParent: TNeoFloatingToolbarBuilder; aToolbar: TNeoFloatingToolbar);
begin
FParent := aParent;
FToolbar := aToolbar;
end;

function TNeoFloatingToolbarBtnBuilder.Button: TNeoFloatingToolbarSubBtnBuilder;
var
   LBtn: TNeoIconTextButton;
begin
LBtn := TNeoIconTextButton.Create;
LBtn.PropWidth := 48;
LBtn.PropHeight := 48;
LBtn.Caption('');
LBtn.Background.Color(TAlphaColors.Null).Done;
LBtn.Background.Radius(12).Done;
LBtn.Icon.Color($FF1D192B).Done; // Dark Purple nativo pro ToolBar
FToolbar.PropStack.AddChild(LBtn);
Result := TNeoFloatingToolbarSubBtnBuilder.Create(Self, LBtn);
end;

function TNeoFloatingToolbarBtnBuilder.Done: TNeoFloatingToolbarBuilder;
begin
Result := FParent;
end;

{ ============================================================================ }
{ TNeoFloatingToolbarSubBtnBuilder }
{ ============================================================================ }

constructor TNeoFloatingToolbarSubBtnBuilder.Create(aParent: TNeoFloatingToolbarBtnBuilder; aButton: TNeoIconTextButton);
begin
FParent := aParent;
FButton := aButton;
end;

function TNeoFloatingToolbarSubBtnBuilder.IconName(const aValue: String): TNeoFloatingToolbarSubBtnBuilder;
begin
FButton.IconName(aValue);
Result := Self;
end;

function TNeoFloatingToolbarSubBtnBuilder.Bg(const aColor: TAlphaColor): TNeoFloatingToolbarSubBtnBuilder;
begin
FButton.Background.Color(aColor).Done;
Result := Self;
end;

function TNeoFloatingToolbarSubBtnBuilder.IconColor(const aColor: TAlphaColor): TNeoFloatingToolbarSubBtnBuilder;
begin
FButton.Icon.Color(aColor).Done;
Result := Self;
end;

function TNeoFloatingToolbarSubBtnBuilder.Click(aEvent: TNotifyEvent): TNeoFloatingToolbarSubBtnBuilder;
begin
FButton.PropOnClick := aEvent;
Result := Self;
end;

function TNeoFloatingToolbarSubBtnBuilder.Done: TNeoFloatingToolbarBtnBuilder;
begin
Result := FParent;
end;

{ ============================================================================ }
{ TNeoFloatingToolbar }
{ ============================================================================ }

constructor TNeoFloatingToolbar.Create;
begin
inherited Create;
PropWidth := 300;
PropHeight := 64;
Background.Color(TAlphaColors.Null).Done; // Garante que a barra toda NÂO é um retangulo branco gigante

FExpanded := False;
FAnimStep := 0;
FAnimID := 0;
FGap := 16;
FFabPosition := TNeoFabPosition.fbTrailing;
FAutoCollapseOnScroll := True;

FContainer := TNeoRectangle.Create;
FContainer.PropHeight := 56;
FContainer.PropOpacity := 1; // Alpha 1 (Opacidade sólida para casca branca). Ela animará pela PropWidth.
FContainer.PropClipChildren := True; // Limpa os excessos
AddChild(FContainer);

FStack := TNeoStackLayout.Create;
FStack.Orientation.Horizontal.Alignment.Center.Spacing(4);
FStack.PropHeight := 56;
FStack.Background.Color(TAlphaColors.Null).Done; 
AddChild(FStack); // <-- MUDANÇA CRÍTICA: Agora FStack compartilha a raiz Z-Index, flutuando SOBRE a casca!

FFab := TNeoIconTextButton.Create;
FFab.PropWidth := 56;
FFab.PropHeight := 56;
FFab.Caption('');
FFab.PropOnClick := FabClick;
AddChild(FFab);

ApplyThemeColors;
end;

Procedure TNeoFloatingToolbar.ApplyThemeColors;
Var
   Li       : Integer;
   LRoleDef : TNeoRoleDefinition;
Begin
Inherited ApplyThemeColors;
If FContainer = Nil Then Exit;

LRoleDef := NeoTheme.ActiveRole(FRole);

FContainer.Background.Radius(28).Done;
WriteThemeFill(FContainer, LRoleDef.Panels.Primary.Background.Color);

FFab.Background.Radius(16).Done;
WriteThemeFill(FFab, NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color);
FFab.Icon.Color(NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Text.Color).Done;

For Li := 0 To FStack.GetChildren.Count - 1 Do
   Begin
   If FStack.GetChildren[Li] is TNeoIconTextButton Then
      Begin
      TNeoIconTextButton(FStack.GetChildren[Li]).Icon.Color(LRoleDef.Icons.Standard.Fill).Done;
      End;
   End;

ApplyProgress;
End;

Function TNeoFloatingToolbar.Role : TNeoRoleBuilder<TNeoFloatingToolbar>;
Begin
Result := TNeoRoleBuilder<TNeoFloatingToolbar>.Create(Self);
End;

function TNeoFloatingToolbar.BeginToolbar: TNeoFloatingToolbarBuilder;
begin
Result := TNeoFloatingToolbarBuilder.Create(Self);
end;

procedure TNeoFloatingToolbar.Resize;
begin
inherited;
ApplyProgress;
end;

procedure TNeoFloatingToolbar.ApplyProgress;
var
   LToolbarMaxW: Single;
   LToolbarCurrentW: Single;
   LItemOpac: Single;
   Li: Integer;
begin
if not Assigned(FStack) then Exit;

// 1. Morph do Fab
FFab.PropWidth := 56;
FFab.PropHeight := 56;
FFab.Background.Radius(16 + (12 * FAnimStep)).Done; // De 16px (Quadrado Fechado) para 28px (Circulo Aberto)

// 2. Extensao da Toolbar
LToolbarMaxW := 0;
for Li := 0 to FStack.GetChildren.Count - 1 do
   begin
   if FStack.GetChildren[Li] is TNeoIconTextButton then
      LToolbarMaxW := LToolbarMaxW + FStack.GetChildren[Li].PropWidth + 4;
   end;
if LToolbarMaxW > 0 then LToolbarMaxW := LToolbarMaxW - 4; // Tira o ultimo gap
if LToolbarMaxW < 0 then LToolbarMaxW := 0;

LToolbarMaxW := LToolbarMaxW + 16; // Margins da Container Box

LToolbarCurrentW := LToolbarMaxW * FAnimStep;

FContainer.PropWidth := LToolbarCurrentW;
FContainer.PropHeight := 56;
FContainer.Background.Radius(28).Done; // O Container (Pill) sempre tem raio de 28

FStack.PropWidth := LToolbarMaxW; 
FStack.PropHeight := 56;

// 3. Centralizacao Vertical (Y) e Estática de Y
FFab.PropY := (PropHeight - 56) / 2;
FContainer.PropY := (PropHeight - 56) / 2;
FStack.PropY := FContainer.PropY;

// 4. Parallax Horizontal (X)
if FFabPosition = TNeoFabPosition.fbTrailing then
   begin
   // Âncora direita
   FFab.PropX := PropWidth - 56;
   // FContainer Branco cresce para a esquerda a partir do FAB - Gap (recuando as costas para esquerda)
   FContainer.PropX := FFab.PropX - FGap - LToolbarCurrentW;
   // FStack X estático colado na posição final de Exibição
   FStack.PropX := FFab.PropX - FGap - LToolbarMaxW; 
   end
else
   begin
   // Âncora Esquerda
   FFab.PropX := 0;
   // FContainer Branco cresce para a direita a partir do FAB + Gap
   FContainer.PropX := 56 + FGap;
   // FStack X estático colado na posição final de Exibição
   FStack.PropX := 56 + FGap;
   end;

// 5. Opacidade Total dos Ícones Anima Junto Com Abertura/Fechamento!
LItemOpac := FAnimStep;
FStack.PropOpacity := LItemOpac;
for Li := 0 to FStack.GetChildren.Count - 1 do
   FStack.GetChildren[Li].PropOpacity := LItemOpac;

// 6. Quando Fechado Totalmente: Recolher centralizado com o botao (Evita ghost clicks)
if FAnimStep = 0 then
   begin
   FStack.PropX := FFab.PropX + (56 / 2) - (LToolbarMaxW / 2);
   end;

FStack.DoAlign;

FContainer.Visible(FAnimStep > 0);

InvalidateControl;
end;

procedure TNeoFloatingToolbar.AnimateExpansion(const aTarget: Single);
begin
if FAnimID <> 0 then
   begin
   TNeoAnimator.CancelAnimation(FAnimID);
   FAnimID := 0;
   end;

FAnimID := TNeoAnimator.Setup
   .StartFrom(FAnimStep)
   .FinishAt(aTarget)
   .Duration(0.25) // Mais rapido
   .AnimateFloat(
      procedure(aId: Integer; aValue: Single)
      begin
      FAnimStep := aValue;
      ApplyProgress;
      end)
   .OnFinish(
      procedure
      begin
      FAnimID := 0;
      FAnimStep := aTarget;
      ApplyProgress;
      end)
   .Start;
end;

procedure TNeoFloatingToolbar.SetExpanded(const aValue: Boolean);
begin
if FExpanded = aValue then Exit;
FExpanded := aValue;

if FExpanded then
   AnimateExpansion(1.0)
else
   AnimateExpansion(0.0);
end;

procedure TNeoFloatingToolbar.FabClick(Sender: TObject);
begin
PropExpanded := not PropExpanded;
end;

end.
