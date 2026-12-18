unit NeoUI.AppBars;

interface

uses
   System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math, System.Skia,
   System.Rtti,
   FMX.Types, FMX.Graphics, FMX.Controls, FMX.Layouts,
   NeoUI.Interfaces,
   NeoUI.WidgetBase,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CoreText,
   NeoUI.CoreIcon,
   NeoUI.Buttons,
   NeoUI.Layouts,
   NeoUI.Text,
   NeoUI.Theme,
   NeoUI.Objects,
   NeoUI.PhysicalInertia,
   NeoUI.Core;

type
   TNeoAppBar = class;

   TNeoAppBarVariant    = (avSmall, avMedium, avLarge);
   TAlignAppBarButton  = (abLeft, abRight);

   TNeoAppBarAlignPicker<T> = Record
   Private
      FApply : TProc<TAlignAppBarButton>;
      FBack  : T;
      Function Pick(Const aValue : TAlignAppBarButton) : T;
   Public
      Class Function Create(Const aApply : TProc<TAlignAppBarButton>; Const aBack : T) : TNeoAppBarAlignPicker<T>; Static;
      Function Left  : T;
      Function Right : T;
   End;

   TNeoAppBarVariantPicker<T> = Record
   Private
      FApply : TProc<TNeoAppBarVariant>;
      FBack  : T;
      Function Pick(Const aValue : TNeoAppBarVariant) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoAppBarVariant>; Const aBack : T) : TNeoAppBarVariantPicker<T>; Static;
      Function Small  : T;
      Function Medium : T;
      Function Large  : T;
   End;
   TNeoAppBarActionType = (atCustom, atBack, atShowFrame, atHideFrame, atOpenMenu, atOpenOverlay, atMessage, atPublish);

   { Builder de Botão (usa TNeoIconDefBuilder do Core) }
   TNeoAppBarButtonBuilder = class;

   { Builder Principal }
   TNeoAppBarBuilder = class;

   { Configurações de um Botão Dynamico }
   TNeoAppBarItem = class(TCollectionItem)
   private
      FIconDef    : TNeoIconDefinitions;
      FAlign      : TAlignAppBarButton;
      FActionType : TNeoAppBarActionType;
      FToFrame    : String;
      FCommand    : String;
      FPayload    : TValue;
      FOnClick    : TProc<INeoFrame>;
      FVisible    : Boolean;
      FBadge      : String;
   public
      constructor Create(Collection: TCollection); override;
      destructor Destroy; override;
      procedure Assign(Source: TPersistent); override;
      property Icon    : TNeoIconDefinitions read FIconDef;
      property Align   : TAlignAppBarButton read FAlign write FAlign;
      property Action  : TNeoAppBarActionType read FActionType write FActionType;
      property ToFrame : String read FToFrame write FToFrame;
      property Command : String read FCommand write FCommand;
      property Payload : TValue read FPayload write FPayload;
      property OnClick : TProc<INeoFrame> read FOnClick write FOnClick;
      property Visible : Boolean read FVisible write FVisible;
      property Badge   : String read FBadge write FBadge;
   end;

   TNeoAppBarItems = class(TCollection)
   private
      FOnChanged : TNotifyEvent;
      procedure Update(Item: TCollectionItem); override;
   public
      constructor Create;
      property OnChanged : TNotifyEvent read FOnChanged write FOnChanged;
   end;

   { Configurações Agrupadas da AppBar }
   TNeoAppBarSettings = class(TPersistent)
   private
      FTitleDef     : TNeoTextDefinitions;
      FSubtitle     : String;
      FTitleAlign   : TTextAlign;
      FVariant      : TNeoAppBarVariant;
      FFlexible     : Boolean;
      FItems        : TNeoAppBarItems;
      FOnChanged    : TNotifyEvent;
      FIsCustomized : Boolean;
      procedure SetSubtitle(const Value: String);
      procedure Changed(Sender: TObject = nil);
   public
      constructor Create;
      destructor Destroy; override;
      procedure Assign(Source: TPersistent); override;
      procedure Clear;
      procedure MarkAsCustomized;
      property TitleDef     : TNeoTextDefinitions read FTitleDef;
      property Subtitle     : String read FSubtitle write SetSubtitle;
      property TitleAlign   : TTextAlign read FTitleAlign write FTitleAlign;
      property Variant      : TNeoAppBarVariant read FVariant write FVariant;
      property Flexible     : Boolean read FFlexible write FFlexible;
      property Items        : TNeoAppBarItems read FItems;
      property IsCustomized : Boolean read FIsCustomized;
      property OnChanged    : TNotifyEvent read FOnChanged write FOnChanged;
   end;

   { Builders Implementation }

   TNeoAppBarButtonBuilder = class
   private
      FParent : TNeoAppBarBuilder;
      FItem   : TNeoAppBarItem;
   public
      constructor Create(aParent: TNeoAppBarBuilder; aItem: TNeoAppBarItem);
      function Done                                                          : TNeoAppBarBuilder;
      function Icon                                                          : TNeoIconDefBuilder<TNeoAppBarButtonBuilder>;
      function BackOnClick                                                   : TNeoAppBarButtonBuilder;
      function OpenMenuOnClick                                               : TNeoAppBarButtonBuilder;
      function OpenOverlayOnClick                                            : TNeoAppBarButtonBuilder;
      function Align                                                         : TNeoAppBarAlignPicker<TNeoAppBarButtonBuilder>;
      function OnClick              (aProc            : TProc<INeoFrame>)     : TNeoAppBarButtonBuilder;
      function ShowFrameOnClick     (const aFrameName : String)              : TNeoAppBarButtonBuilder;
      function HideFrameOnClick     (const aFrameName : String)              : TNeoAppBarButtonBuilder;
      function SendMessageOnClick   (const aToFrame, aCommand  : String; const aPayload : TValue) : TNeoAppBarButtonBuilder;
      function PublishMessageOnClick(const aCommand            : String; const aPayload : TValue) : TNeoAppBarButtonBuilder;
   end;

   TNeoAppBarBuilder = class
   private
      FSettings : TNeoAppBarSettings;
   public
      constructor Create(aSettings: TNeoAppBarSettings);
      function AddButton                           : TNeoAppBarButtonBuilder;
      function Text                                : TNeoTextDefBuilder<TNeoAppBarBuilder>;
      function Done                                : TNeoAppBarSettings;
      function Update                              : TNeoAppBarSettings;
      function Variant                             : TNeoAppBarVariantPicker<TNeoAppBarBuilder>;
      function Flexible (aValue: Boolean)          : TNeoAppBarBuilder;
      function Subtitle (const aValue: String)     : TNeoAppBarBuilder;
      function Title    (const aValue: String)     : TNeoAppBarBuilder;
   end;

   { AppBar Control }
   TNeoAppBar = class(TNeoWidget, INeoPhysicalInertiaListener)
   private
      FSyncing        : Boolean;
      FSettings       : TNeoAppBarSettings;
      FRowTop         : TNeoStackLayout;   // Linha principal (64dp) - sempre visível
      FAreaTitleSmall : TNeoStackLayout;   // Centro flex da linha principal
      FTitleSmall     : TNeoText;          // Título compacto (linha principal)
      FSubtitleSmall  : TNeoText;          // Subtítulo compacto (linha principal)
      FStartIcons     : TNeoStackLayout;   // Leading icons (esquerda)
      FEndIcons       : TNeoStackLayout;   // Trailing icons (direita)
      FTitleLarge     : TNeoText;          // Título expandido (Medium/Large)

      FScrollOffset   : Single;
      FMaxExpandedH   : Single;
      FMinCollapsedH  : Single;
      FIsCollapsed    : Boolean;
      FFlexible       : Boolean;
      FLastInertiaY   : Single;
      FOnStateChange  : TNotifyEvent;

      procedure ConfigureLayouts;
      procedure ApplySettings;
      procedure DoSyncScroll;
      procedure SettingsChanged(Sender: TObject);
   protected
      procedure Resize;         override;  // Propaga PropWidth ao FRowTop
      procedure ApplyThemeColors; override;  // Mantém Background=Surface
      function GetIsExpanded : Boolean; virtual;
      function GetSubtitle   : String;  virtual;
      function GetTitle      : String;  virtual;
   public
      constructor Create; override;
      destructor Destroy; override;
      procedure Sync(aSettings: TNeoAppBarSettings; aFrame: INeoFrame = nil);
      function Edit: TNeoAppBarBuilder;
      function Role: TNeoRoleBuilder<TNeoAppBar>; overload;

      { INeoPhysicalInertiaListener }
      procedure OnPhysicalInertiaChanged(const aNewPosition: TPointF);
      procedure OnPhysicalInertiaStopped;

      property Settings   : TNeoAppBarSettings read FSettings;
      property IsExpanded : Boolean           read GetIsExpanded;
      property IsFlexible : Boolean           read FFlexible      write FFlexible;
      property Subtitle   : String            read GetSubtitle;
      property Title      : String            read GetTitle;
   end;


implementation

{ TNeoAppBarItem }

constructor TNeoAppBarItem.Create(Collection: TCollection);
begin
inherited Create(Collection);
FIconDef := TNeoIconDefinitions.Create(nil);
FAlign   := abRight;
FVisible := True;
end;

destructor TNeoAppBarItem.Destroy;
begin
FIconDef.Free;
inherited;
end;

procedure TNeoAppBarItem.Assign(Source: TPersistent);
begin
if Source is TNeoAppBarItem then
   begin
   FIconDef.Assign(TNeoAppBarItem(Source).Icon);
   FAlign      := TNeoAppBarItem(Source).Align;
   FActionType := TNeoAppBarItem(Source).Action;
   FToFrame    := TNeoAppBarItem(Source).ToFrame;
   FCommand    := TNeoAppBarItem(Source).Command;
   FPayload    := TNeoAppBarItem(Source).Payload;
   FOnClick    := TNeoAppBarItem(Source).OnClick;
   FVisible    := TNeoAppBarItem(Source).Visible;
   FBadge      := TNeoAppBarItem(Source).Badge;
   end
else
   inherited;
end;

{ TNeoAppBarItems }

constructor TNeoAppBarItems.Create;
begin
inherited Create(TNeoAppBarItem);
end;

procedure TNeoAppBarItems.Update(Item: TCollectionItem);
begin
inherited;
if Assigned(FOnChanged) then FOnChanged(Self);
end;

{ TNeoAppBarSettings }

constructor TNeoAppBarSettings.Create;
begin
inherited Create;
FItems             := TNeoAppBarItems.Create;
FItems.OnChanged   := Changed;
FTitleDef          := TNeoTextDefinitions.Create(nil);
FTitleDef.OnChanged:= Changed;
FVariant           := avSmall;
FIsCustomized      := False;
end;

destructor TNeoAppBarSettings.Destroy;
begin
FTitleDef.Free;
FItems.Free;
inherited;
end;

procedure TNeoAppBarSettings.Assign(Source: TPersistent);
begin
if Source is TNeoAppBarSettings then
   begin
   FTitleDef.Assign(TNeoAppBarSettings(Source).TitleDef);
   FSubtitle     := TNeoAppBarSettings(Source).Subtitle;
   FTitleAlign   := TNeoAppBarSettings(Source).TitleAlign;
   FVariant      := TNeoAppBarSettings(Source).Variant;
   FFlexible     := TNeoAppBarSettings(Source).Flexible;
   FIsCustomized := TNeoAppBarSettings(Source).IsCustomized;
   FItems.Assign(TNeoAppBarSettings(Source).Items);
   Changed;
   end
else
   inherited;
end;

procedure TNeoAppBarSettings.Changed(Sender: TObject);
begin
if Assigned(FOnChanged) then FOnChanged(Self);
end;

procedure TNeoAppBarSettings.Clear;
begin
FItems.Clear;
FTitleDef.PropText := '';
FSubtitle          := '';
FIsCustomized      := False;
Changed;
end;

procedure TNeoAppBarSettings.MarkAsCustomized;
begin
FIsCustomized := True;
end;

procedure TNeoAppBarSettings.SetSubtitle(const Value: String);
begin
if FSubtitle <> Value then
   begin
   FSubtitle     := Value;
   FIsCustomized := True;
   Changed;
   end;
end;

{ TNeoAppBarButtonBuilder }

constructor TNeoAppBarButtonBuilder.Create(aParent: TNeoAppBarBuilder; aItem: TNeoAppBarItem);
begin
inherited Create;
FParent := aParent;
FItem   := aItem;
end;

{ TNeoAppBarAlignPicker<T> }

Class Function TNeoAppBarAlignPicker<T>.Create(Const aApply : TProc<TAlignAppBarButton>; Const aBack : T) : TNeoAppBarAlignPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoAppBarAlignPicker<T>.Pick(Const aValue : TAlignAppBarButton) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoAppBarAlignPicker<T>.Left  : T; Begin Result := Pick(TAlignAppBarButton.abLeft);  End;
Function TNeoAppBarAlignPicker<T>.Right : T; Begin Result := Pick(TAlignAppBarButton.abRight); End;

{ TNeoAppBarVariantPicker<T> }

Class Function TNeoAppBarVariantPicker<T>.Create(Const aApply : TProc<TNeoAppBarVariant>; Const aBack : T) : TNeoAppBarVariantPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoAppBarVariantPicker<T>.Pick(Const aValue : TNeoAppBarVariant) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoAppBarVariantPicker<T>.Small  : T; Begin Result := Pick(TNeoAppBarVariant.avSmall);  End;
Function TNeoAppBarVariantPicker<T>.Medium : T; Begin Result := Pick(TNeoAppBarVariant.avMedium); End;
Function TNeoAppBarVariantPicker<T>.Large  : T; Begin Result := Pick(TNeoAppBarVariant.avLarge);  End;

Function TNeoAppBarButtonBuilder.Align : TNeoAppBarAlignPicker<TNeoAppBarButtonBuilder>;
Begin
Result := TNeoAppBarAlignPicker<TNeoAppBarButtonBuilder>.Create(
   Procedure(aValue : TAlignAppBarButton)
   Begin
   FItem.Align := aValue;
   End, Self);
End;

function TNeoAppBarButtonBuilder.BackOnClick: TNeoAppBarButtonBuilder;
begin
FItem.Action := atBack;
Result := Self;
end;

function TNeoAppBarButtonBuilder.Done: TNeoAppBarBuilder;
begin
Result := FParent;
end;

function TNeoAppBarButtonBuilder.HideFrameOnClick(const aFrameName: String): TNeoAppBarButtonBuilder;
begin
FItem.Action  := atHideFrame;
FItem.ToFrame := aFrameName;
Result := Self;
end;

function TNeoAppBarButtonBuilder.Icon: TNeoIconDefBuilder<TNeoAppBarButtonBuilder>;
begin
Result := TNeoIconDefBuilder<TNeoAppBarButtonBuilder>.Create(Self, FItem.Icon);
end;

function TNeoAppBarButtonBuilder.OnClick(aProc: TProc<INeoFrame>): TNeoAppBarButtonBuilder;
begin
FItem.Action  := atCustom;
FItem.OnClick := aProc;
Result := Self;
end;

function TNeoAppBarButtonBuilder.OpenMenuOnClick: TNeoAppBarButtonBuilder;
begin
FItem.Action := atOpenMenu;
Result := Self;
end;

function TNeoAppBarButtonBuilder.OpenOverlayOnClick: TNeoAppBarButtonBuilder;
begin
FItem.Action := atOpenOverlay;
Result := Self;
end;

function TNeoAppBarButtonBuilder.PublishMessageOnClick(const aCommand : String;
                                                       const aPayload : TValue): TNeoAppBarButtonBuilder;
begin
FItem.Action  := atPublish;
FItem.Command := aCommand;
FItem.Payload := aPayload;
Result := Self;
end;

function TNeoAppBarButtonBuilder.SendMessageOnClick(const aToFrame,
                                                         aCommand  : String;
                                                   const aPayload  : TValue): TNeoAppBarButtonBuilder;
begin
FItem.Action  := atMessage;
FItem.ToFrame := aToFrame;
FItem.Command := aCommand;
FItem.Payload := aPayload;
Result := Self;
end;

function TNeoAppBarButtonBuilder.ShowFrameOnClick(const aFrameName: String): TNeoAppBarButtonBuilder;
begin
FItem.Action  := atShowFrame;
FItem.ToFrame := aFrameName;
Result := Self;
end;

{ TNeoAppBarBuilder }

function TNeoAppBarBuilder.Subtitle(const aValue: String): TNeoAppBarBuilder;
begin
FSettings.Subtitle := aValue; // SetSubtitle já chama MarkAsCustomized
Result := Self;
end;

function TNeoAppBarBuilder.Title(const aValue: String): TNeoAppBarBuilder;
begin
FSettings.MarkAsCustomized;
FSettings.TitleDef.PropText := aValue;
Result := Self;
end;

function TNeoAppBarBuilder.Update: TNeoAppBarSettings;
begin
Result := Done;
end;

function TNeoAppBarBuilder.AddButton: TNeoAppBarButtonBuilder;
begin
FSettings.MarkAsCustomized;
Result := TNeoAppBarButtonBuilder.Create(Self, TNeoAppBarItem(FSettings.Items.Add));
end;

constructor TNeoAppBarBuilder.Create(aSettings: TNeoAppBarSettings);
begin
inherited Create;
FSettings := aSettings;
end;

function TNeoAppBarBuilder.Done: TNeoAppBarSettings;
begin
Result := FSettings;
Free;
end;

function TNeoAppBarBuilder.Flexible(aValue: Boolean): TNeoAppBarBuilder;
begin
FSettings.MarkAsCustomized;
FSettings.Flexible := aValue;
Result := Self;
end;

function TNeoAppBarBuilder.Text: TNeoTextDefBuilder<TNeoAppBarBuilder>;
begin
FSettings.MarkAsCustomized;
Result := TNeoTextDefBuilder<TNeoAppBarBuilder>.Create(Self, FSettings.TitleDef);
end;

Function TNeoAppBarBuilder.Variant : TNeoAppBarVariantPicker<TNeoAppBarBuilder>;
Begin
Result := TNeoAppBarVariantPicker<TNeoAppBarBuilder>.Create(
   Procedure(aValue : TNeoAppBarVariant)
   Begin
   FSettings.MarkAsCustomized;
   FSettings.Variant := aValue;
   End, Self);
End;

{ TNeoAppBar }

constructor TNeoAppBar.Create;
begin
inherited Create;
FSyncing := True;
Try
   FSettings           := TNeoAppBarSettings.Create;
   FSettings.OnChanged := SettingsChanged;

   SetRole(TNeoRole.nrPrimary);
   FMaxExpandedH  := 64.0;   // M3 Small padrão
   FMinCollapsedH := 64.0;
   FFlexible      := False;
   FScrollOffset  := 0;
   FIsCollapsed   := False;
   ConfigureLayouts;
   DoSyncScroll;
Finally
   FSyncing := False;
   End;
end;

destructor TNeoAppBar.Destroy;
begin
FSettings.Free;
inherited;
end;

Function TNeoAppBar.Role : TNeoRoleBuilder<TNeoAppBar>;
Begin
Result := TNeoRoleBuilder<TNeoAppBar>.Create(Self);
End;

Procedure TNeoAppBar.Resize;
Begin
Inherited;
{ Propaga largura do AppBar ao FRowTop para que o TNeoStackLayout.DoAlign
  calcule corretamente os items flex (Width=0) e fixos (Width>0) }
If Assigned(FRowTop) And (PropWidth > 0) Then
   FRowTop.Width(PropWidth);
If Assigned(FTitleLarge) And (PropWidth > 0) Then
   FTitleLarge.Width(PropWidth);
End;

Procedure TNeoAppBar.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
If Assigned(FRowTop) Then
   DoSyncScroll;
End;

procedure TNeoAppBar.ConfigureLayouts;
begin
{ ── Linha principal: navigation icon + título compacto + actions ── }
{ Corresponde ao SingleRowTopAppBar do Material 3                     }
{ Usa TNeoAlign.Top pois é filho direto do AppBar (sistema FMX)   }
FRowTop := TNeoStackLayout.Create;
Child(FRowTop);
FRowTop
   .Orientation.Horizontal
   .Spacing(0)
   .Background.None.Done
   .Align.Top   // Sistema FMX: ancora no topo do AppBar
   .Height(64)
   .Padding(4, 0, 4, 0);

{ Leading Slot: botões de navegação (menu / back).
  Inicia invisível (sem botões). ApplySettings mostra e define a largura. }
FStartIcons := TNeoStackLayout.Create;
FStartIcons
   .Orientation.Horizontal
   .Spacing(0)
   .Background.None.Done
   .Width(48)     // Valor fixo temporário — Width=0 seria flex
   .Visible(False); // Oculto até ter botões
FRowTop.AddChild(FStartIcons);

{ Centro flex: área do título e subtítulo compactos.
  Width = 0 → TNeoStackLayout interpreta como flex (expande para preencher o espaço restante). }
FAreaTitleSmall := TNeoStackLayout.Create;
FAreaTitleSmall
   .Orientation.Vertical
   .Spacing(0)
   .Background.None.Done
   .Width(0)
   .Padding(12, 0, 0, 0);
FRowTop.AddChild(FAreaTitleSmall);

{ Título compacto: Width=0 e Height=0 → flex nos dois eixos dentro do FAreaTitleSmall vertical }
FTitleSmall := TNeoText.Create;
FTitleSmall.SetRole(TNeoRole.nrPrimary);
FTitleSmall
   .Width(0)    // Flex horizontal
   .Height(0);  // Flex vertical (preenche o que sobrar após o subtítulo)
FTitleSmall.Text
   .Text('')
   .Font.Size(22).Weight.Medium.Done
   .Align.VerticalCenter
   .Align.HorizontalLeading
   .Done;
FAreaTitleSmall.AddChild(FTitleSmall);

{ Subtítulo compacto: Width=0 flex horizontal, Height fixo }
FSubtitleSmall := TNeoText.Create;
FSubtitleSmall
   .Width(0)    // Flex horizontal
   .Height(16); // Altura fixa
FSubtitleSmall.SetRole(TNeoRole.nrPrimary);
FSubtitleSmall.Text
   .Text('')
   .Font.Size(12).Done
   .Align.VerticalCenter
   .Align.HorizontalLeading
   .Done;
FSubtitleSmall.Visible(False); // Oculto até ter texto

FAreaTitleSmall.AddChild(FSubtitleSmall);

{ Trailing slot: ações à direita.
  Inicia invisível (sem botões). }
FEndIcons := TNeoStackLayout.Create;
FEndIcons
   .Orientation.Horizontal
   .Spacing(0)
   .Background.None.Done
   .Width(48)
   .Visible(False); // Oculto até ter botões
FRowTop.AddChild(FEndIcons);

{ ── Título grande: área expandida abaixo da linha principal ── }
{ Corresponde à segunda linha do TwoRowsTopAppBar do Material 3.   }
{ Filho direto do AppBar → usa sistema FMX: Align=Client           }
FTitleLarge := TNeoText.Create;
FTitleLarge.SetRole(TNeoRole.nrPrimary);
Child(FTitleLarge);
FTitleLarge
   .Align.Client
   .Visible(False);
FTitleLarge.Text
   .Text('')
   .Font.Size(28).Weight.Normal.Done
   .Align.VerticalTrailing
   .Align.HorizontalLeading
   .Done;
FTitleLarge.PropMargins.Left   := 16;
FTitleLarge.PropMargins.Bottom := 16;
end;

function TNeoAppBar.Edit: TNeoAppBarBuilder;
begin
Result := TNeoAppBarBuilder.Create(FSettings);
end;

function TNeoAppBar.GetIsExpanded: Boolean;
begin
Result := Abs(PropHeight - FMaxExpandedH) < 1.0;
end;

procedure TNeoAppBar.OnPhysicalInertiaChanged(const aNewPosition: TPointF);
Var
   LOldCollapsed : Boolean;
   LDeltaY       : Single;
begin
if not FFlexible then Exit;

LDeltaY       := aNewPosition.Y - FLastInertiaY;
FLastInertiaY := aNewPosition.Y;

LOldCollapsed := FIsCollapsed;
FScrollOffset := FScrollOffset - LDeltaY;
FScrollOffset := System.Math.Max(0.0, System.Math.Min(FScrollOffset, FMaxExpandedH - FMinCollapsedH));

DoSyncScroll;

FIsCollapsed := (FMaxExpandedH - FScrollOffset) <= FMinCollapsedH;

If LOldCollapsed <> FIsCollapsed Then
   begin
   If Assigned(FOnStateChange) Then FOnStateChange(Self);
   end;
end;

procedure TNeoAppBar.OnPhysicalInertiaStopped;
begin
// Not handled needed for basic tinting yet
end;

procedure TNeoAppBar.Sync(aSettings: TNeoAppBarSettings; aFrame: INeoFrame);
begin
FSyncing := True;
Try
   If FSettings <> aSettings Then
      FSettings.Assign(aSettings);
   ApplySettings;
Finally
   FSyncing := False;
   End;
end;

procedure TNeoAppBar.ApplySettings;
Var
   I     : Integer;
   LItem : TNeoAppBarItem;
   LBtn  : TNeoIconButton;
begin
{ Limpa ícones anteriores }
FStartIcons.DeleteChildren;
FEndIcons  .DeleteChildren;

{ Alturas M3 Canônicas }
Case FSettings.Variant Of
   avSmall : Begin FMinCollapsedH := 64;  FMaxExpandedH := 64;  End;
   avMedium: Begin FMinCollapsedH := 64;  FMaxExpandedH := 112; End;
   avLarge : Begin FMinCollapsedH := 64;  FMaxExpandedH := 152; End;
   End;

FFlexible     := FSettings.Flexible;
FScrollOffset := 0;

{ Título compacto }
FTitleSmall   .Caption(FSettings.TitleDef.PropText);
FTitleSmall   .PropTextSettings.FontSize      (FSettings.TitleDef.PropFontSize);
FTitleSmall   .PropTextSettings.PropFontWeight := FSettings.TitleDef.PropFontWeight;
If FSettings.TitleDef.PropThemeColorLocked Then
   FTitleSmall.PropTextSettings.PropFontColor := FSettings.TitleDef.PropFontColor;

{ Subtítulo }
FSubtitleSmall.Caption(FSettings.Subtitle);
FSubtitleSmall.Visible(FSettings.Subtitle <> '');
If FSettings.Subtitle <> '' Then
   FTitleSmall.PropMargins.Bottom := 2
Else
   FTitleSmall.PropMargins.Bottom := 0;

{ Título grande (Medium/Large): usa mesmo texto do TitleDef mas maior }
FTitleLarge   .Caption(FSettings.TitleDef.PropText);
FTitleLarge   .PropTextSettings.FontSize      (28);
FTitleLarge   .PropTextSettings.PropFontWeight := TSkFontWeight.Normal;
If FSettings.TitleDef.PropThemeColorLocked Then
   FTitleLarge.PropTextSettings.PropFontColor := FSettings.TitleDef.PropFontColor;

{ Cria botões }
For I := 0 To FSettings.Items.Count - 1 Do
   Begin
   LItem := TNeoAppBarItem(FSettings.Items.Items[I]);
   If Not LItem.Visible Then Continue;

   LBtn := TNeoIconButton.Create;
   LBtn.PropIcon.Assign(LItem.Icon);

   Case LItem.Action Of
      atBack        : LBtn.PublishMessageOnClick('App:Back',        TValue.Empty);
      atMessage     : LBtn.SendMessageOnClick   (LItem.ToFrame,     LItem.Command, LItem.Payload);
      atPublish     : LBtn.PublishMessageOnClick(LItem.Command,     LItem.Payload);
      atShowFrame   : LBtn.PublishMessageOnClick('App:ShowFrame',   TValue.From<String>(LItem.ToFrame));
      atHideFrame   : LBtn.PublishMessageOnClick('App:HideFrame',   TValue.From<String>(LItem.ToFrame));
      atOpenMenu    : LBtn.PublishMessageOnClick('App:OpenMenu',    TValue.Empty);
      atOpenOverlay : LBtn.PublishMessageOnClick('App:OpenOverlay', TValue.Empty);
      atCustom      :
         begin
         If Assigned(LItem.OnClick) Then
            LBtn.PropOnClickProc := Procedure(Sender: TObject) Begin LItem.OnClick(Nil); End;
         end;
      End;

   If LItem.Align = abLeft Then
      FStartIcons.AddChild(LBtn)
   Else
      FEndIcons.AddChild(LBtn);
   End;

{ --- StartIcons: visível e com largura fixa somente se tiver botões.
  Invisible = TNeoStackLayout.DoAlign ignora o slot e FAreaTitleSmall expande
  para preencher toda a largura disponível (único flex). }
If FStartIcons.GetChildren.Count = 0 Then
   FStartIcons.Visible(False)
Else
   Begin
   FStartIcons.Visible(True);
   FStartIcons.Width(FStartIcons.GetChildren.Count * 48);
   End;

{ --- EndIcons: mesma lógica de visibilidade. }
If FEndIcons.GetChildren.Count = 0 Then
   FEndIcons.Visible(False)
Else
   Begin
   FEndIcons.Visible(True);
   FEndIcons.Width(FEndIcons.GetChildren.Count * 48);
   End;

DoSyncScroll;
InvalidateControl;
end;

procedure TNeoAppBar.SettingsChanged(Sender: TObject);
begin
if not FSyncing then
   Begin
   FSyncing := True;
   Try
      ApplySettings;
   Finally
      FSyncing := False;
      End;
   End;
end;

procedure TNeoAppBar.DoSyncScroll;
Var
   LScrollClamped : Single;
   LNewHeight     : Single;
   LProgress      : Single;

   Procedure ApplyScrollFill(Const aColor : TAlphaColor);
   Begin
   If FLockFill Then Exit;
   FBgColor       := aColor;
   FBgGradient    := Nil;
   FBgShader      := Nil;
   FBgShaderDirty := False;
   FBuffer        := Nil;
   MarkDirty;
   End;

Begin
{ M3 Small: sem expansão, título compacto sempre visível }
If FMaxExpandedH <= FMinCollapsedH Then
   Begin
   PropHeight := FMinCollapsedH;
   FRowTop   .Height(FMinCollapsedH);
   FTitleLarge.Visible(False);
   FTitleSmall.Visible(True);
   ApplyScrollFill(NeoTheme.ActiveRole(FRole).Panels.Primary.Background.Color);
   Shadow.Clear.Done;
   Exit;
   End;

{ M3 Medium/Large: animação de colapso }
LScrollClamped := System.Math.Max(0.0, System.Math.Min(FScrollOffset, FMaxExpandedH - FMinCollapsedH));
LNewHeight     := FMaxExpandedH - LScrollClamped;
LProgress      := LScrollClamped / (FMaxExpandedH - FMinCollapsedH); // 0=expandido 1=colapsado

PropHeight := LNewHeight;
FRowTop   .Height(FMinCollapsedH);

{ Título grande: some ao colapsar }
FTitleLarge.PropOpacity := 1.0 - (LProgress * 2.5);
FTitleLarge.Visible(FTitleLarge.PropOpacity > 0.01);

{ Título compacto: aparece ao colapsar (cross-fade M3) }
If LProgress > 0.4 Then
   Begin
   FTitleSmall.Visible(True);
   FAreaTitleSmall.PropOpacity := (LProgress - 0.4) * 2.0;
   End
Else
   Begin
   FTitleSmall.Visible(False);
   FAreaTitleSmall.PropOpacity := 0;
   End;

{ Elevação: mistura a superfície com a trilha inativa. Sem isso o colapso
  ficava preso em branco/cinza claro. }
If LProgress > 0 Then
   ApplyScrollFill(TNeoColors.Blend(NeoTheme.Colors.Divider,
                                    NeoTheme.ActiveRole(FRole).Panels.Primary.Background.Color,
                                    LProgress))
Else
   ApplyScrollFill(NeoTheme.ActiveRole(FRole).Panels.Primary.Background.Color);
Shadow.Clear.Done;
End;

function TNeoAppBar.GetSubtitle : String;
begin
Result := '';
If Assigned(FSubtitleSmall) Then
   Result := FSubtitleSmall.GetCaption;
end;

function TNeoAppBar.GetTitle : String;
begin
Result := '';
If Assigned(FTitleSmall) Then
   Result := FTitleSmall.GetCaption;
end;

end.
