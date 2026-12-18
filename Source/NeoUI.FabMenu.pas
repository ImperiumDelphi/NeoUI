Unit NeoUI.FabMenu;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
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
   NeoUI.Buttons,
   NeoUI.Core;

Type
   TNeoFabMenuAlign = (BottomRight, BottomLeft, TopRight, TopLeft);

   TNeoFabMenuAlignPicker<T> = Record
   Private
      FApply : TProc<TNeoFabMenuAlign>;
      FBack  : T;
      Function Pick(Const aValue : TNeoFabMenuAlign) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoFabMenuAlign>; Const aBack : T) : TNeoFabMenuAlignPicker<T>; Static;
      Function BottomRight : T;
      Function BottomLeft  : T;
      Function TopRight    : T;
      Function TopLeft     : T;
   End;

   TNeoFabMenu = Class;
   TNeoFabMenuBuilder = Class;
   
   { ======================================================================== }
   { TNeoFabMenuItemBuilder }
   { ======================================================================== }
   TNeoFabMenuItemBuilder = Class
   Private
      FParent : TNeoFabMenuBuilder;
      FMenu   : TNeoFabMenu;
      FButton : TNeoIconTextButton;
   Public
      Constructor Create(aParent : TNeoFabMenuBuilder; aMenu : TNeoFabMenu);
      Function IconName (const aValor : String) : TNeoFabMenuItemBuilder;
      Function Caption  (const aValor : String) : TNeoFabMenuItemBuilder;
      Function OnClick  (aEvent : TNotifyEvent) : TNeoFabMenuItemBuilder;
      Function Done     : TNeoFabMenuBuilder;
   End;

   { ======================================================================== }
   { TNeoFabMenuBuilder }
   { ======================================================================== }
   TNeoFabMenuBuilder = Class
   Private
      FOwner : TNeoFabMenu;
   Public
      Constructor Create;
      Function Align                                        : TNeoFabMenuAlignPicker<TNeoFabMenuBuilder>;
      Function MainIcon   (const aValor : String) : TNeoFabMenuBuilder;
      Function CloseIcon  (const aValor : String) : TNeoFabMenuBuilder;
      Function PrimaryColor (const aValor : TAlphaColor) : TNeoFabMenuBuilder;
      Function Margin     (const aValor : Single) : TNeoFabMenuBuilder;
      
      Function MenuItem   : TNeoFabMenuItemBuilder;
      
      Function Done : TNeoFabMenu;
      Function Build(aParent : TNeoCoreControl) : TNeoFabMenu;
   End;

   { ======================================================================== }
   { TNeoFabMenu }
   { ======================================================================== }
   TNeoFabMenu = Class(TNeoClickableWidget)
   Private
      FAlign       : TNeoFabMenuAlign;
      FMargin      : Single;
      FColor       : TAlphaColor;
      FMainIcon    : String;
      FCloseIcon   : String;
      
      FMainFab     : TNeoIconButton;
      FItemsLayout : TNeoStackLayout;
      FScrim       : TNeoClickableWidget;
      
      FIsOpen      : Boolean;
      FAniID       : Integer;
      
      Procedure AdjustPosition;
      Procedure ToggleMenu(Sender : TObject);
      Procedure CloseMenu (Sender : TObject);
      Procedure AnimateMenu;
   Protected
      Procedure Resize; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      
      Function BeginMenu : TNeoFabMenuBuilder;
      Function Role      : TNeoRoleBuilder<TNeoFabMenu>; Overload;
   End;

Implementation

{ ============================================================================ }
{ TNeoFabMenuBuilder }
{ ============================================================================ }

Constructor TNeoFabMenuBuilder.Create;
Begin
FOwner := TNeoFabMenu.Create;
End;

{ TNeoFabMenuAlignPicker<T> }

Class Function TNeoFabMenuAlignPicker<T>.Create(Const aApply : TProc<TNeoFabMenuAlign>; Const aBack : T) : TNeoFabMenuAlignPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoFabMenuAlignPicker<T>.Pick(Const aValue : TNeoFabMenuAlign) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoFabMenuAlignPicker<T>.BottomRight : T; Begin Result := Pick(TNeoFabMenuAlign.BottomRight); End;
Function TNeoFabMenuAlignPicker<T>.BottomLeft  : T; Begin Result := Pick(TNeoFabMenuAlign.BottomLeft);  End;
Function TNeoFabMenuAlignPicker<T>.TopRight    : T; Begin Result := Pick(TNeoFabMenuAlign.TopRight);    End;
Function TNeoFabMenuAlignPicker<T>.TopLeft     : T; Begin Result := Pick(TNeoFabMenuAlign.TopLeft);     End;

Function TNeoFabMenuBuilder.Align : TNeoFabMenuAlignPicker<TNeoFabMenuBuilder>;
Begin
Result := TNeoFabMenuAlignPicker<TNeoFabMenuBuilder>.Create(
   Procedure(aValor : TNeoFabMenuAlign)
   Begin
   FOwner.FAlign := aValor;
   End, Self);
End;

Function TNeoFabMenuBuilder.MainIcon(const aValor : String) : TNeoFabMenuBuilder;
Begin
FOwner.FMainIcon := aValor;
FOwner.FMainFab.IconName(aValor);
Result := Self;
End;

Function TNeoFabMenuBuilder.CloseIcon(const aValor : String) : TNeoFabMenuBuilder;
Begin
FOwner.FCloseIcon := aValor;
Result := Self;
End;

Function TNeoFabMenuBuilder.PrimaryColor(const aValor : TAlphaColor) : TNeoFabMenuBuilder;
Begin
FOwner.FColor := aValor;
FOwner.FMainFab.Background.Color(aValor).Done;
Result := Self;
End;

Function TNeoFabMenuBuilder.Margin(const aValor : Single) : TNeoFabMenuBuilder;
Begin
FOwner.FMargin := aValor;
Result := Self;
End;

Function TNeoFabMenuBuilder.MenuItem : TNeoFabMenuItemBuilder;
Begin
Result := TNeoFabMenuItemBuilder.Create(Self, FOwner);
End;

Function TNeoFabMenuBuilder.Done : TNeoFabMenu;
Begin
FOwner.AdjustPosition;
Result := FOwner;
Free;
End;

Function TNeoFabMenuBuilder.Build(aParent : TNeoCoreControl) : TNeoFabMenu;
Begin
aParent.Child(FOwner);
FOwner.AdjustPosition;
Result := FOwner;
End;

{ ============================================================================ }
{ TNeoFabMenuItemBuilder }
{ ============================================================================ }

Constructor TNeoFabMenuItemBuilder.Create(aParent : TNeoFabMenuBuilder; aMenu : TNeoFabMenu);
Begin
FParent := aParent;
FMenu   := aMenu;
FButton := TNeoIconTextButton.Create;

// M3 Fab Menu Item spec: Pill shaped (total radius), usually secondary container color
FButton.PropHeight := 56;
FButton.Background.Color(NeoTheme.ActiveRole(aMenu.FRole).Panels.Secondary.Background.Color).Radius(28).Done;
FButton.Background.BorderColor($00000000).Done;
FButton.Shadow.Blur(4).OffsetY(2).Color($40000000).Done;
FButton.PropShadowEnabled := True;
FButton.PropOpacity := 0; // Starts hidden
FButton.HitTest(False);   // Cannot be clicked when hidden
FButton.PropMargins.Bottom := 12; // M3 spacing between items
FButton.PropAlign := TNeoAlign.Top;

aMenu.FItemsLayout.AddChild(FButton);
End;

Function TNeoFabMenuItemBuilder.IconName(const aValor : String) : TNeoFabMenuItemBuilder;
Begin
FButton.IconName(aValor);
Result := Self;
End;

Function TNeoFabMenuItemBuilder.Caption(const aValor : String) : TNeoFabMenuItemBuilder;
Begin
FButton.Caption(aValor);
Result := Self;
End;

Function TNeoFabMenuItemBuilder.OnClick(aEvent : TNotifyEvent) : TNeoFabMenuItemBuilder;
Begin
FButton.PropOnClick := aEvent;
Result := Self;
End;

Function TNeoFabMenuItemBuilder.Done : TNeoFabMenuBuilder;
Begin
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoFabMenu }
{ ============================================================================ }

Constructor TNeoFabMenu.Create;
Begin
Inherited Create;
// O TNeoFabMenu em si ocupará todo o Parent para interceptar os cliques no Scrim (Fundo Escuro)
Self.PropAlign := TNeoAlign.Client;
Self.HitTest(False); // Inicialmente o fundo não bloqueia nada

FAlign     := TNeoFabMenuAlign.BottomRight;
FMargin    := 16;
FMainIcon  := 'add';
FCloseIcon := 'close';
FColor     := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
If FColor = TAlphaColors.Null Then
   FColor := NeoTheme.ActiveRole(TNeoRole.nrAccent).Panels.Primary.Background.Color;
FIsOpen    := False;

// Scrim (Fundo preto M3 com Opacidade animável)
FScrim := TNeoClickableWidget.Create;
FScrim.PropAlign := TNeoAlign.Client;
FScrim.Background.Color($00000000).Done;
FScrim.PropOpacity := 0;
FScrim.HitTest(False);
FScrim.PropOnClick := CloseMenu;
Self.AddChild(FScrim);

// Layout que empilha os itens suspensos (Cresce de baixo pra cima no BottomRight)
FItemsLayout := TNeoStackLayout.Create;
FItemsLayout.Orientation.Vertical.Spacing(0);
{ TODO: Ajeitar o anchor/align dinâmico desse layout baseado no FAlign }
Self.AddChild(FItemsLayout);

// O botão Flutuador Principal (Anchor)
FMainFab := TNeoIconButton.Create;
FMainFab.PropWidth  := 56;
FMainFab.PropHeight := 56;
FMainFab.Background.Color(FColor).Radius(16).Done; // M3 Rounded Corners for FAB
FMainFab.IconName(FMainIcon);
FMainFab.Shadow.Blur(6).OffsetY(3).Color($40000000).Done; // Elevation Level 3
FMainFab.PropShadowEnabled := True;
FMainFab.PropOnClick := ToggleMenu;
Self.AddChild(FMainFab);
End;

Destructor TNeoFabMenu.Destroy;
Begin
Inherited Destroy;
End;

Function TNeoFabMenu.Role : TNeoRoleBuilder<TNeoFabMenu>;
Begin
Result := TNeoRoleBuilder<TNeoFabMenu>.Create(Self);
End;

Procedure TNeoFabMenu.AdjustPosition;
Begin
If PropParent = Nil Then Exit;

// Posiciona o FMainFab ancorado no canto escolhido com as Margens
Case FAlign of
   TNeoFabMenuAlign.BottomRight:
      Begin
      FMainFab.PropX := Self.PropWidth  - FMainFab.PropWidth  - FMargin;
      FMainFab.PropY := Self.PropHeight - FMainFab.PropHeight - FMargin;
      
      FItemsLayout.PropWidth  := 200; // Será dinâmico dps baseado no maior Item
      FItemsLayout.PropHeight := FItemsLayout.GetChildren.Count * (56 + 12); // Pílula(56) + Margin(12)

      FItemsLayout.PropX := Self.PropWidth  - FItemsLayout.PropWidth  - FMargin;
      FItemsLayout.PropY := FMainFab.PropY  - FItemsLayout.PropHeight - 8; // Fica acima do FAB
      End;
   // TODO: Add outras âncoras
End;
End;

Procedure TNeoFabMenu.Resize;
Begin
Inherited;
AdjustPosition;
End;

Procedure TNeoFabMenu.ToggleMenu(Sender : TObject);
Begin
FIsOpen := Not FIsOpen;
If FIsOpen Then
   Begin
   Self.HitTest(True);
   FScrim.HitTest(True);
   End
Else
   Begin
   FScrim.HitTest(False);
   // Self continua interceptando ate o fim da ani
   End;
AnimateMenu;
End;

Procedure TNeoFabMenu.CloseMenu(Sender : TObject);
Begin
If FIsOpen Then ToggleMenu(Self);
End;

Procedure TNeoFabMenu.AnimateMenu;
Var
   Li : Integer;
   LItem : TNeoIconTextButton;
Begin
If FAniID <> 0 Then TNeoAnimator.CancelAnimation(FAniID);

If FIsOpen Then
   Begin
   // Troca Ícone instantâneo com alpha
   FMainFab.IconName(FCloseIcon);

   // Habilita HitTest logo no início
   For Li := 0 to FItemsLayout.GetChildren.Count - 1 Do
      Begin
      LItem := TNeoIconTextButton(FItemsLayout.GetChildren[Li]);
      LItem.HitTest(True);
      // Posição inicial da Animação: Escondido 20 pixels abaixo do destino
      LItem.Transform.Reset.TranslateY(20).Done;
      End;

   FAniID := TNeoAnimator.Setup
      .Duration(0.3)
      .AnimateFloat(
         Procedure(aIt : Integer; aVal : Single)
         Var
            LSubVal, LDelay: Single;
            Lidx: Integer;
         Begin
         // 1. Gira o FAB
         FMainFab.Transform.Reset.Pivot(0.5, 0.5).RotateZ(aVal * 90).Done;

         // 2. Fica escuro o Fundo
         FScrim.Background.Color( (Round(aVal * ($33)) Shl 24) Or ($00000000) ).Done; // Max ~20% Opacidade Preta
         FScrim.PropOpacity := aVal;
         
         // 3. Spawna os itens cascateados (Staggered)
         For Lidx := 0 to FItemsLayout.GetChildren.Count - 1 Do
            Begin
            LItem  := TNeoIconTextButton(FItemsLayout.GetChildren[Lidx]);
            // Para BottomRight a lista cresce de cima pra baixo no array, o ultimo item está colado no FAB
            // Queremos q o item colado no FAB suba primeiro
            LDelay := (FItemsLayout.GetChildren.Count - 1 - Lidx) * 0.1;
            LSubVal := Min(1.0, Max(0.0, (aVal - LDelay) * 1.5)); // Acelera a subida compesando o delay
            
            LItem.PropOpacity := LSubVal;
            LItem.Transform.Reset.TranslateY(20 * (1 - LSubVal)).Done;
            End;
         End)
      .Start;
   End
Else
   Begin
   // Desabilita os HitTests imediatamente para Ninguem clicar fantasma
   For Li := 0 to FItemsLayout.GetChildren.Count - 1 Do
      TNeoIconTextButton(FItemsLayout.GetChildren[Li]).HitTest(False);

   FAniID := TNeoAnimator.Setup
      .Duration(0.2) // Fechar é mais rápido e seco no M3
      .AnimateFloat(
         Procedure(aIt : Integer; aVal : Single)
         Var
            Lidx: Integer;
            LItem : TNeoIconTextButton;
         Begin
         aVal := 1.0 - aVal; // Anima de 1 pra 0
         
         FMainFab.Transform.Reset.Pivot(0.5, 0.5).RotateZ(aVal * 90).Done;
         FScrim.Background.Color( (Round(aVal * ($33)) Shl 24) Or ($00000000) ).Done; 
         FScrim.PropOpacity := aVal;
         
         For Lidx := 0 to FItemsLayout.GetChildren.Count - 1 Do
            Begin
            LItem  := TNeoIconTextButton(FItemsLayout.GetChildren[Lidx]);
            // No close todo mundo some rapido, FadeOut bruto
            LItem.PropOpacity := aVal;
            End;
         End)
      .OnFinish(
         Procedure
         Begin
         Self.HitTest(False); // Libera o app por trás do FAB Menu
         FMainFab.IconName(FMainIcon); // Volta ao cruz normal
         FMainFab.Transform.Reset.RotateZ(0).Done;
         End)
      .Start;
   End;
End;

Function TNeoFabMenu.BeginMenu : TNeoFabMenuBuilder;
Begin
Result := TNeoFabMenuBuilder.Create;
// O Parent Builder criará uma instância nova ou repassaremos essa lógica
End;

End.
