Unit NeoUI.TitleBar;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Rtti,
   System.Generics.Collections,
   System.Skia,
   FMX.Types,
   FMX.Graphics,
   FMX.Dialogs,
   NeoUI.Interfaces,
   NeoUI.I18n,
   NeoUI.CoreControl,
   NeoUI.Layouts,
   NeoUI.CoreText,
   NeoUI.CoreIcon,
   NeoUI.CoreIDE,
   NeoUI.Buttons,
   NeoUI.Text,
   NeoUI.WidgetBase,
   NeoUI.CoreShape,
   NeoUI.Theme,
   NeoUI.Style.Neumorphism,
   NeoUI.PubSub,
   FMX.Skia;

Type
   TNeoTitleBar        = Class;
   TNeoTitleBarItem    = Class;
   TNeoTitleBarButtonEvent = Procedure(const aButtonType : TNeoTitleBarButtonType; const aIndex : Integer; const aItem : TNeoTitleBarItem) Of Object;


   TNeoTitleBarOrder = Class(TPersistent)
   Private
      FOwner     : TComponent;
      FPos1      : TNeoTitleBarElement;
      FPos2      : TNeoTitleBarElement;
      FPos3      : TNeoTitleBarElement;
      FPos4      : TNeoTitleBarElement;
      FOnChanged : TNotifyEvent;
      Procedure Changed;
      Procedure SetPos1(const aValue : TNeoTitleBarElement);
      Procedure SetPos2(const aValue : TNeoTitleBarElement);
      Procedure SetPos3(const aValue : TNeoTitleBarElement);
      Procedure SetPos4(const aValue : TNeoTitleBarElement);
      Procedure SetSlot(var aSlot : TNeoTitleBarElement; const aValue : TNeoTitleBarElement);
      Function GetElement(const aIndex : Integer) : TNeoTitleBarElement;
   Protected
      Function GetOwner: TPersistent; Override;
   Public
      Constructor Create(aOwner: TComponent);
      Procedure Assign(Source: TPersistent); Override;
      Property Elements[const aIndex : Integer] : TNeoTitleBarElement Read GetElement;
      Property OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Pos1 : TNeoTitleBarElement Read FPos1 Write SetPos1;
      Property Pos2 : TNeoTitleBarElement Read FPos2 Write SetPos2;
      Property Pos3 : TNeoTitleBarElement Read FPos3 Write SetPos3;
      Property Pos4 : TNeoTitleBarElement Read FPos4 Write SetPos4;
   End;

   { Configurações do Botão Back }
   TNeoTitleBarBackSettings = Class(TPersistent)
   Private
      FVisible              : Boolean;
      FEnabled              : Boolean;
      FCanCloseForm         : Boolean;
      FCancelWait           : Boolean;
      FExitMode             : TNeoBackExitMode;
      FExitConfirmMessage   : String;
      FExitDoubleTapMessage : String;
      FHandleAndroidBack    : Boolean;
      FHandleWindowsEsc     : Boolean;
      FAutoHideOnRoot       : Boolean;
      FIconName             : String;
      FOnChanged            : TNotifyEvent;
      Procedure Changed(Sender: TObject);
      Procedure SetIconName(const aValue : String);
      Procedure SetVisible (const aValue : Boolean);
      Procedure SetEnabled (const aValue : Boolean);
      Procedure SetCanCloseForm(const aValue : Boolean);
      Procedure SetExitMode(const aValue : TNeoBackExitMode);
      Procedure SetAutoHideOnRoot(const aValue : Boolean);
   Public
      Constructor Create;
      Procedure   Assign(Source: TPersistent); Override;
   Published
      Property    IconName             : String           Read FIconName             Write SetIconName;
      Property    Visible              : Boolean          Read FVisible              Write SetVisible      Default True;
      Property    Enabled              : Boolean          Read FEnabled              Write SetEnabled      Default True;
      Property    CanCloseForm         : Boolean          Read FCanCloseForm         Write SetCanCloseForm Default False;
      Property    ExitMode             : TNeoBackExitMode Read FExitMode             Write SetExitMode     Default TNeoBackExitMode.beNone;
      Property    ExitConfirmMessage   : String           Read FExitConfirmMessage   Write FExitConfirmMessage;
      Property    ExitDoubleTapMessage : String           Read FExitDoubleTapMessage Write FExitDoubleTapMessage;
      Property    HandleAndroidBack    : Boolean          Read FHandleAndroidBack    Write FHandleAndroidBack Default True;
      Property    HandleWindowsEsc     : Boolean          Read FHandleWindowsEsc     Write FHandleWindowsEsc  Default True;
      Property    AutoHideOnRoot       : Boolean          Read FAutoHideOnRoot       Write SetAutoHideOnRoot  Default True;
      Property    CancelWait           : Boolean          Read FCancelWait           Write FCancelWait        Default True;
      Property    OnChanged            : TNotifyEvent     Read FOnChanged            Write FOnChanged;
   End;

   { Configurações do Botão Action }
   TNeoTitleBarActionSettings = Class(TPersistent)
   Private
      FVisible             : Boolean;
      FIconName            : String;
      FOnChanged           : TNotifyEvent;
      Procedure Changed(Sender: TObject);
      Procedure SetIconName(const aValue : String);
      Procedure SetVisible (const aValue : Boolean);
   Public
      Constructor Create;
      Procedure   Assign(Source: TPersistent); Override;
   Published
      Property    IconName           : String                Read FIconName     Write SetIconName;
      Property    Visible            : Boolean               Read FVisible      Write SetVisible;
      Property    OnChanged          : TNotifyEvent          Read FOnChanged    Write FOnChanged;
   End;

   { Configurações de Botões da TitleBar }
   TNeoTitleBarItem = Class(TCollectionItem)
   Private
      FIconName           : String;
      FCommand            : String;
      FClickFrameShow     : String;
      FClickFrameHide     : String;
      FLongClickFrameShow : String;
      FLongClickFrameHide : String;
      FPayload            : TValue;
      FOnClick            : TProc<TObject>;
      FVisible            : Boolean;
      FBadge              : Integer;
      Procedure SetIconName(const aValue : String);
      Procedure SetVisible (const aValue : Boolean);
   Public
      Constructor Create(Collection: TCollection); Override;
      Procedure   Assign(Source: TPersistent); Override;
      Property    Payload  : TValue               Read FPayload           Write FPayload;
      Property    OnClick  : TProc<TObject>       Read FOnClick           Write FOnClick;
   Published
      Property    IconName           : String     Read FIconName           Write SetIconName;
      Property    Command            : String     Read FCommand            Write FCommand;
      Property    ClickFrameShow     : String     Read FClickFrameShow     Write FClickFrameShow;
      Property    ClickFrameHide     : String     Read FClickFrameHide     Write FClickFrameHide;
      Property    LongClickFrameShow : String     Read FLongClickFrameShow Write FLongClickFrameShow;
      Property    LongClickFrameHide : String     Read FLongClickFrameHide Write FLongClickFrameHide;
      Property    Visible            : Boolean    Read FVisible            Write SetVisible;
      Property    Badge              : Integer    Read FBadge              Write FBadge;
   Public
   End;

   TNeoTitleBarItems = Class(TCollection)
   Private
      FOwner     : TComponent;
      FOnChanged : TNotifyEvent;
      Function  GetItem(Index: Integer): TNeoTitleBarItem;
      Procedure SetItem(Index: Integer; Value: TNeoTitleBarItem);
   Protected
      Function  GetOwner: TPersistent; Override;
      Procedure Update(Item: TCollectionItem); Override;
   Public
      Constructor Create(AOwner: TComponent);
      Function Add: TNeoTitleBarItem;
      Procedure Delete(Index: Integer);
      Property Items[Index: Integer]: TNeoTitleBarItem Read GetItem Write SetItem; Default;
      Property OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   End;

   TNeoTitleBarButtons = Class(TPersistent)
   Private
      FOwner         : TComponent;
      FButtons       : TNeoTitleBarItems;
      FSpacing       : Single;
      FOnChanged     : TNotifyEvent;
      Procedure Changed(Sender: TObject);
      Procedure SetButtons(const aValue : TNeoTitleBarItems);
      Procedure SetSpacing(const aValue : Single);
   Protected
      Function GetOwner: TPersistent; Override;
   Public
      Constructor Create(aOwner : TComponent);
      Destructor Destroy; Override;
      Procedure Assign(Source: TPersistent); Override;
   Published
      Property Spacing        : Single                  Read FSpacing Write SetSpacing;
      Property Buttons        : TNeoTitleBarItems        Read FButtons Write SetButtons;
      Property OnChanged      : TNotifyEvent            Read FOnChanged Write FOnChanged;
   End;

   TNeoTitleBarTitleSettings = Class(TPersistent)
   Private
      FTextLoc   : TNeoLocalizedText;
      FOnChanged : TNotifyEvent;
      Procedure Changed;
      Function  GetText : String;
      Procedure SetText(const aValue : String);
   Public
      Constructor Create;
      Procedure Assign(Source: TPersistent); Override;
      Procedure SetTextLang(Const aLang : TNeoLang; Const aValue : String);
      Procedure SetTextLangs(Const aItems : Array Of TNeoLangText);
      Property LocText   : TNeoLocalizedText Read FTextLoc;
      Property OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Text : String Read GetText Write SetText;
   End;

   { Configurações Gerais da TitleBar }
   TNeoTitleBarSettings = Class(TPersistent)
   Private
      FOwner         : TComponent;
      FOrder         : TNeoTitleBarOrder;
      FButtonsDef    : TNeoTitleBarButtons;
      FBackSettings  : TNeoTitleBarBackSettings;
      FActionSettings: TNeoTitleBarActionSettings;
      FTitleDef      : TNeoTitleBarTitleSettings;
      FVisible       : Boolean;
      FColor         : TAlphaColor;
      FHeight        : Single;
      FOnChanged     : TNotifyEvent;
      Procedure Changed(Sender: TObject);
      Procedure SetBack          (const aValue : TNeoTitleBarBackSettings);
      Procedure SetAction        (const aValue : TNeoTitleBarActionSettings);
      Procedure SetTitleDef      (const aValue : TNeoTitleBarTitleSettings);
      Procedure SetVisible       (const aValue : Boolean);
      Procedure SetColor         (const aValue : TAlphaColor);
      Procedure SetHeight        (const aValue : Single);
      Procedure SetButtonsDef    (const aValue : TNeoTitleBarButtons);
      Procedure SetOrder         (const aValue : TNeoTitleBarOrder);
   Protected
      Function GetOwner: TPersistent; Override;
   Public
      Constructor Create(aOwner : TComponent);
      Destructor  Destroy; Override;
      Procedure   Assign(Source: TPersistent); Override;
      Procedure   Clear;
   Published
      Property Order          : TNeoTitleBarOrder          Read FOrder        Write SetOrder;
      Property ButtonsDef     : TNeoTitleBarButtons        Read FButtonsDef   Write SetButtonsDef;
      Property Back           : TNeoTitleBarBackSettings   Read FBackSettings   Write SetBack;
      Property Action         : TNeoTitleBarActionSettings Read FActionSettings Write SetAction;
      Property TitleDef       : TNeoTitleBarTitleSettings Read FTitleDef       Write SetTitleDef;
      Property Visible        : Boolean                   Read FVisible        Write SetVisible;
      Property Color          : TAlphaColor               Read FColor          Write SetColor;
      Property Height         : Single                    Read FHeight         Write SetHeight;
      Property OnChanged      : TNotifyEvent              Read FOnChanged      Write FOnChanged;
   End;

   { Builders para API Fluente }
   TNeoTitleBarBuilder      = Class;
   TNeoTitleBarOrderBuilder = Class;
   TNeoTitleBarButtonBuilder= Class;
   TNeoTitleBarTitleBuilder = Class;
   TNeoTitleBarBackBuilder  = Class;
   TNeoTitleBarActionBuilder= Class;

   TNeoTitleBarOrderBuilder = Class
   Private
      FOwner : TNeoTitleBarBuilder;
      FNext  : Integer;
      Procedure Push(const aElement : TNeoTitleBarElement);
   Public
      Constructor Create(aOwner : TNeoTitleBarBuilder);
      Function Back    : TNeoTitleBarOrderBuilder;
      Function Title   : TNeoTitleBarOrderBuilder;
      Function Buttons : TNeoTitleBarOrderBuilder;
      Function Customs : TNeoTitleBarOrderBuilder;
      Function Action  : TNeoTitleBarOrderBuilder;
      Function Done    : TNeoTitleBarBuilder;
   End;

   TNeoTitleBarExitModePicker = Record
   Private
      FOwner    : TNeoTitleBarBackBuilder;
      FSettings : TNeoTitleBarBackSettings;
   Public
      Class Function Make(aOwner : TNeoTitleBarBackBuilder; aSettings : TNeoTitleBarBackSettings) : TNeoTitleBarExitModePicker; Static;
      Function None      : TNeoTitleBarBackBuilder;
      Function Immediate : TNeoTitleBarBackBuilder;
      Function DoubleTap : TNeoTitleBarBackBuilder;
      Function Confirm   : TNeoTitleBarBackBuilder;
   End;

   TNeoTitleBarBackBuilder = Class
   Private
      FOwner : TNeoTitleBarBuilder;
      FSettings : TNeoTitleBarBackSettings;
   Public
      Constructor Create(aOwner : TNeoTitleBarBuilder; aSettings : TNeoTitleBarBackSettings);
      Function Visible             (aValue : Boolean)       : TNeoTitleBarBackBuilder;
      Function Enabled             (aValue : Boolean)       : TNeoTitleBarBackBuilder;
      Function IconName            (const aName : String)   : TNeoTitleBarBackBuilder;
      Function HandleAndroidBack   (aValue : Boolean)       : TNeoTitleBarBackBuilder;
      Function HandleWindowsEsc    (aValue : Boolean)       : TNeoTitleBarBackBuilder;
      Function AutoHideOnRoot      (aValue : Boolean)       : TNeoTitleBarBackBuilder;
      Function CancelWait          (aValue : Boolean)       : TNeoTitleBarBackBuilder;
      Function ExitConfirmMessage  (const aText : String)   : TNeoTitleBarBackBuilder;
      Function ExitDoubleTapMessage(const aText : String)   : TNeoTitleBarBackBuilder;
      Function ExitMode                                     : TNeoTitleBarExitModePicker;
      Function Done : TNeoTitleBarBuilder;
   End;

   TNeoTitleBarActionBuilder = Class
   Private
      FOwner : TNeoTitleBarBuilder;
      FSettings : TNeoTitleBarActionSettings;
   Public
      Constructor Create(aOwner : TNeoTitleBarBuilder; aSettings : TNeoTitleBarActionSettings);
      Function Visible(aValue : Boolean) : TNeoTitleBarActionBuilder;
      Function IconName(const aName : String) : TNeoTitleBarActionBuilder;
      Function Done : TNeoTitleBarBuilder;
   End;

   TNeoTitleBarButtonBuilder = Class
   Private
      FOwner : TNeoTitleBarBuilder;
      FItem  : TNeoTitleBarItem;
   Public
      Constructor Create(aOwner : TNeoTitleBarBuilder; aItem : TNeoTitleBarItem);
      Function IconName(const aName : String) : TNeoTitleBarButtonBuilder;
      Function ClickFrameShow(const aFrameName : String) : TNeoTitleBarButtonBuilder;
      Function ClickFrameHide(const aFrameName : String) : TNeoTitleBarButtonBuilder;
      Function LongClickFrameShow(const aFrameName : String) : TNeoTitleBarButtonBuilder;
      Function LongClickFrameHide(const aFrameName : String) : TNeoTitleBarButtonBuilder;
      Function Done : TNeoTitleBarBuilder;
   End;

   TNeoTitleBarTitleBuilder = Class
   Private
      FOwner : TNeoTitleBarBuilder;
      FDef   : TNeoTitleBarTitleSettings;
   Public
      Constructor Create(aOwner : TNeoTitleBarBuilder; aDef : TNeoTitleBarTitleSettings);
      Function Caption(const aValue : String) : TNeoTitleBarTitleBuilder; Overload;
      Function Caption(const aLang : TNeoLang; const aValue : String) : TNeoTitleBarTitleBuilder; Overload;
      Function Caption(const aItems : Array Of TNeoLangText) : TNeoTitleBarTitleBuilder; Overload;
      Function Done : TNeoTitleBarBuilder;
   End;

   TNeoTitleBarBuilder = Class
   Private
      FSettings : TNeoTitleBarSettings;
   Public
      Constructor Create(aSettings : TNeoTitleBarSettings);
      Function Order     : TNeoTitleBarOrderBuilder;
      Function AddButton : TNeoTitleBarButtonBuilder;
      Function Title     : TNeoTitleBarTitleBuilder;
      Function Back      : TNeoTitleBarBackBuilder; Overload;
      Function Action    : TNeoTitleBarActionBuilder;
      Function Color     (aValue : TAlphaColor) : TNeoTitleBarBuilder;
      Function Height    (aValue : Single)      : TNeoTitleBarBuilder;
      Function Visible   (aValue : Boolean)     : TNeoTitleBarBuilder;
      Function Back      (aVisible : Boolean)   : TNeoTitleBarBuilder; Overload;
      Function Done      : TNeoTitleBarSettings;
   End;

   { Componente TNeoTitleBar }
   TNeoTitleBar = Class(TNeoWidget)
   Private
      FSettings          : TNeoTitleBarSettings;
      FBackButton        : TNeoIconButton;
      FActionButton      : TNeoIconButton;
      FTitleText         : TNeoText;
      FSyncing           : Boolean;
      FOnButtonClick     : TNeoTitleBarButtonEvent;
      FOnButtonLongClick : TNeoTitleBarButtonEvent;

      Procedure ConfigureLayouts;
      Procedure ApplySettings;
      Procedure SettingsChanged(Sender: TObject);
      Procedure DoBackClick(Sender: TObject);
      Procedure DoBackLongClick(Sender: TObject);
      Procedure DoActionClick(Sender: TObject);
      Procedure DoActionLongClick(Sender: TObject);
      Procedure DoCustomButtonClick(Sender: TObject);
      Procedure DoCustomButtonLongClick(Sender: TObject);
      Procedure NotifyButtonClick(const aButtonType : TNeoTitleBarButtonType; const aIndex : Integer; const aItem : TNeoTitleBarItem);
      Procedure NotifyButtonLongClick(const aButtonType : TNeoTitleBarButtonType; const aIndex : Integer; const aItem : TNeoTitleBarItem);
      Procedure SetSettings(const aValue : TNeoTitleBarSettings);
   Protected
      Procedure Resize; Override;
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure   Sync(aSettings: TNeoTitleBarSettings);
      Procedure   SetBackVisualVisible(Const aVisible : Boolean);
      Function    Edit: TNeoTitleBarBuilder;
      Function    Role: TNeoRoleBuilder<TNeoTitleBar>; Overload;
   Published
      Property    Settings : TNeoTitleBarSettings Read FSettings Write SetSettings;
      Property    PropAlign;
      Property    PropAnchors;
      Property    PropHeight;
      Property    PropMargins;
      Property    PropOpacity;
      Property    PropPadding;
      Property    PropVisible;
      Property    PropWidth;
      Property    OnButtonClick     : TNeoTitleBarButtonEvent Read FOnButtonClick     Write FOnButtonClick;
      Property    OnButtonLongClick : TNeoTitleBarButtonEvent Read FOnButtonLongClick Write FOnButtonLongClick;
   End;

Implementation
Uses
   NeoUI.Widget;

Type
   TNeoTitleBarShapeAccess = Class(TNeoCoreShape);

{ TNeoTitleBarOrder }

Constructor TNeoTitleBarOrder.Create(aOwner: TComponent);
Begin
Inherited Create;
FOwner  := aOwner;
FPos1 := TNeoTitleBarElement.teBack;
FPos2 := TNeoTitleBarElement.teTitle;
FPos3 := TNeoTitleBarElement.teButtons;
FPos4 := TNeoTitleBarElement.teAction;
End;

Function TNeoTitleBarOrder.GetOwner: TPersistent;
Begin
Result := TPersistent(FOwner);
End;

Procedure TNeoTitleBarOrder.Assign(Source: TPersistent);
Begin
If Source Is TNeoTitleBarOrder Then
   Begin
   FPos1 := TNeoTitleBarOrder(Source).Pos1;
   FPos2 := TNeoTitleBarOrder(Source).Pos2;
   FPos3 := TNeoTitleBarOrder(Source).Pos3;
   FPos4 := TNeoTitleBarOrder(Source).Pos4;
   Changed;
   End
Else
   Inherited;
End;

Procedure TNeoTitleBarOrder.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoTitleBarOrder.SetSlot(var aSlot: TNeoTitleBarElement; const aValue: TNeoTitleBarElement);
Var
   LOld : TNeoTitleBarElement;
Begin
If aSlot = aValue Then Exit;
LOld := aSlot;
If FPos1 = aValue Then FPos1 := LOld
Else If FPos2 = aValue Then FPos2 := LOld
Else If FPos3 = aValue Then FPos3 := LOld
Else If FPos4 = aValue Then FPos4 := LOld;
aSlot := aValue;
Changed;
End;

Procedure TNeoTitleBarOrder.SetPos1(const aValue: TNeoTitleBarElement);
Begin
SetSlot(FPos1, aValue);
End;

Procedure TNeoTitleBarOrder.SetPos2(const aValue: TNeoTitleBarElement);
Begin
SetSlot(FPos2, aValue);
End;

Procedure TNeoTitleBarOrder.SetPos3(const aValue: TNeoTitleBarElement);
Begin
SetSlot(FPos3, aValue);
End;

Procedure TNeoTitleBarOrder.SetPos4(const aValue: TNeoTitleBarElement);
Begin
SetSlot(FPos4, aValue);
End;

Function TNeoTitleBarOrder.GetElement(const aIndex: Integer): TNeoTitleBarElement;
Begin
Case aIndex Of
   0 : Result := FPos1;
   1 : Result := FPos2;
   2 : Result := FPos3;
   3 : Result := FPos4;
   Else
      Result := FPos1;
   End;
End;

{ TNeoTitleBarItem }

Constructor TNeoTitleBarItem.Create(Collection: TCollection);
Begin
Inherited Create(Collection);
FVisible := True;
End;

Procedure TNeoTitleBarItem.SetIconName(const aValue: String);
Begin
If FIconName = aValue Then Exit;
FIconName := aValue;
Changed(False);
End;

Procedure TNeoTitleBarItem.SetVisible(const aValue: Boolean);
Begin
FVisible := aValue; Changed(True);
End;

Procedure TNeoTitleBarItem.Assign(Source: TPersistent);
Begin
If Source Is TNeoTitleBarItem Then
   Begin
   FIconName := TNeoTitleBarItem(Source).IconName;
   FCommand := TNeoTitleBarItem(Source).Command;
   FClickFrameShow     := TNeoTitleBarItem(Source).ClickFrameShow;
   FClickFrameHide     := TNeoTitleBarItem(Source).ClickFrameHide;
   FLongClickFrameShow := TNeoTitleBarItem(Source).LongClickFrameShow;
   FLongClickFrameHide := TNeoTitleBarItem(Source).LongClickFrameHide;
   FPayload := TNeoTitleBarItem(Source).Payload;
   FOnClick := TNeoTitleBarItem(Source).OnClick;
   FVisible := TNeoTitleBarItem(Source).Visible;
   FBadge   := TNeoTitleBarItem(Source).Badge;
   End
Else
   Inherited;
End;

{ TNeoTitleBarItems }

Constructor TNeoTitleBarItems.Create(AOwner: TComponent);
Begin
Inherited Create(TNeoTitleBarItem);
FOwner := AOwner;
End;

Function TNeoTitleBarItems.GetOwner: TPersistent;
Begin
Result := TPersistent(FOwner);
End;

Function TNeoTitleBarItems.GetItem(Index: Integer): TNeoTitleBarItem;
Begin
Result := TNeoTitleBarItem(Inherited GetItem(Index));
End;

Procedure TNeoTitleBarItems.SetItem(Index: Integer; Value: TNeoTitleBarItem);
Begin
Inherited SetItem(Index, Value);
End;

Function TNeoTitleBarItems.Add: TNeoTitleBarItem;
Begin
Result := TNeoTitleBarItem(Inherited Add);
End;

Procedure TNeoTitleBarItems.Delete(Index: Integer);
Begin
Inherited Delete(Index);
End;

Procedure TNeoTitleBarItems.Update(Item: TCollectionItem);
Begin
Inherited;
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

{ TNeoTitleBarButtons }

Constructor TNeoTitleBarButtons.Create(aOwner: TComponent);
Begin
Inherited Create;
FOwner             := aOwner;
FButtons           := TNeoTitleBarItems.Create(aOwner);
FSpacing           := 8;
FButtons.OnChanged := Changed;
End;

Destructor TNeoTitleBarButtons.Destroy;
Begin
FButtons.Free;
Inherited;
End;

Function TNeoTitleBarButtons.GetOwner: TPersistent;
Begin
Result := TPersistent(FOwner);
End;

Procedure TNeoTitleBarButtons.Assign(Source: TPersistent);
Begin
If Source Is TNeoTitleBarButtons Then
   Begin
   FSpacing := TNeoTitleBarButtons(Source).Spacing;
   FButtons.Assign(TNeoTitleBarButtons(Source).Buttons);
   Changed(Self);
   End
Else
   Inherited;
End;

Procedure TNeoTitleBarButtons.Changed(Sender: TObject);
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoTitleBarButtons.SetButtons(const aValue: TNeoTitleBarItems);
Begin
FButtons.Assign(aValue);
End;

Procedure TNeoTitleBarButtons.SetSpacing(const aValue: Single);
Begin
FSpacing := aValue;
Changed(Self);
End;

{ TNeoTitleBarBackSettings }

Constructor TNeoTitleBarBackSettings.Create;
Begin
Inherited Create;
FVisible              := True;
FEnabled              := True;
FCanCloseForm         := False;
FCancelWait           := True;
FExitMode             := TNeoBackExitMode.beNone;
FExitConfirmMessage   := 'Deseja sair do aplicativo?';
FExitDoubleTapMessage := 'Pressione voltar novamente para sair';
FHandleAndroidBack    := True;
FHandleWindowsEsc     := True;
FAutoHideOnRoot       := True;
FIconName             := 'Prev';
End;

Procedure TNeoTitleBarBackSettings.Changed(Sender: TObject);
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoTitleBarBackSettings.SetIconName(const aValue: String);
Begin
If FIconName = aValue Then Exit;
FIconName := aValue;
Changed(Self);
End;

Procedure TNeoTitleBarBackSettings.SetVisible(const aValue: Boolean);
Begin
FVisible := aValue; Changed(Self);
End;

Procedure TNeoTitleBarBackSettings.SetEnabled(const aValue: Boolean);
Begin
If FEnabled = aValue Then Exit;
FEnabled := aValue;
Changed(Self);
End;

Procedure TNeoTitleBarBackSettings.SetCanCloseForm(const aValue : Boolean);
Begin
FCanCloseForm := aValue;
If aValue And (FExitMode = TNeoBackExitMode.beNone) Then
   FExitMode := TNeoBackExitMode.beImmediate
Else If (Not aValue) And (FExitMode = TNeoBackExitMode.beImmediate) Then
   FExitMode := TNeoBackExitMode.beNone;
Changed(Self);
End;

Procedure TNeoTitleBarBackSettings.SetExitMode(const aValue : TNeoBackExitMode);
Begin
If FExitMode = aValue Then Exit;
FExitMode     := aValue;
FCanCloseForm := (aValue <> TNeoBackExitMode.beNone);
Changed(Self);
End;

Procedure TNeoTitleBarBackSettings.SetAutoHideOnRoot(const aValue : Boolean);
Begin
If FAutoHideOnRoot = aValue Then Exit;
FAutoHideOnRoot := aValue;
Changed(Self);
End;

Procedure TNeoTitleBarBackSettings.Assign(Source: TPersistent);
Begin
If Source Is TNeoTitleBarBackSettings Then
   Begin
   FVisible              := TNeoTitleBarBackSettings(Source).Visible;
   FEnabled              := TNeoTitleBarBackSettings(Source).Enabled;
   FCanCloseForm         := TNeoTitleBarBackSettings(Source).CanCloseForm;
   FCancelWait           := TNeoTitleBarBackSettings(Source).CancelWait;
   FExitMode             := TNeoTitleBarBackSettings(Source).ExitMode;
   FExitConfirmMessage   := TNeoTitleBarBackSettings(Source).ExitConfirmMessage;
   FExitDoubleTapMessage := TNeoTitleBarBackSettings(Source).ExitDoubleTapMessage;
   FHandleAndroidBack    := TNeoTitleBarBackSettings(Source).HandleAndroidBack;
   FHandleWindowsEsc     := TNeoTitleBarBackSettings(Source).HandleWindowsEsc;
   FAutoHideOnRoot       := TNeoTitleBarBackSettings(Source).AutoHideOnRoot;
   FIconName             := TNeoTitleBarBackSettings(Source).IconName;
   End
Else
   Inherited;
End;

{ TNeoTitleBarActionSettings }

Constructor TNeoTitleBarActionSettings.Create;
Begin
Inherited Create;
FVisible           := True;
FIconName          := 'Menu';
End;

Procedure TNeoTitleBarActionSettings.Changed(Sender: TObject);
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoTitleBarActionSettings.SetVisible(const aValue: Boolean);
Begin
FVisible := aValue; Changed(Self);
End;

Procedure TNeoTitleBarActionSettings.SetIconName(const aValue: String);
Begin
If FIconName = aValue Then Exit;
FIconName := aValue;
Changed(Self);
End;

Procedure TNeoTitleBarActionSettings.Assign(Source: TPersistent);
Begin
If Source Is TNeoTitleBarActionSettings Then
   Begin
   FVisible  := TNeoTitleBarActionSettings(Source).Visible;
   FIconName := TNeoTitleBarActionSettings(Source).IconName;
   End
Else
   Inherited;
End;

{ TNeoTitleBarTitleSettings }

Constructor TNeoTitleBarTitleSettings.Create;
Begin
Inherited Create;
End;

Procedure TNeoTitleBarTitleSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Function TNeoTitleBarTitleSettings.GetText : String;
Begin
Result := FTextLoc.Resolve;
End;

Procedure TNeoTitleBarTitleSettings.SetText(const aValue: String);
Begin
If (Not FTextLoc.HasTranslations) And (FTextLoc.NeutralText = aValue) Then Exit;
FTextLoc.SetNeutral(aValue);
Changed;
End;

Procedure TNeoTitleBarTitleSettings.SetTextLang(Const aLang : TNeoLang; Const aValue : String);
Begin
FTextLoc.SetLang(aLang, aValue);
Changed;
End;

Procedure TNeoTitleBarTitleSettings.SetTextLangs(Const aItems : Array Of TNeoLangText);
Begin
FTextLoc.SetMany(aItems);
Changed;
End;

Procedure TNeoTitleBarTitleSettings.Assign(Source: TPersistent);
Begin
If Source Is TNeoTitleBarTitleSettings Then
   Begin
   FTextLoc := TNeoTitleBarTitleSettings(Source).FTextLoc;
   Changed;
   End
Else
   Inherited;
End;

{ TNeoTitleBarSettings }

Function TNeoTitleBarSettings.GetOwner: TPersistent;
Begin
Result := FOwner;
End;

Constructor TNeoTitleBarSettings.Create(aOwner : TComponent);
Begin
Inherited Create;
FOwner          := aOwner;
FOrder          := TNeoTitleBarOrder.Create(aOwner);
FButtonsDef     := TNeoTitleBarButtons.Create(aOwner);
FBackSettings   := TNeoTitleBarBackSettings.Create;
FActionSettings := TNeoTitleBarActionSettings.Create;
FTitleDef       := TNeoTitleBarTitleSettings.Create;
FVisible        := True;
FHeight         := 56;
FColor          := TAlphaColors.Null;
FOrder         .OnChanged := Changed;
FButtonsDef    .OnChanged := Changed;
FBackSettings  .OnChanged := Changed;
FActionSettings.OnChanged := Changed;
FTitleDef      .OnChanged := Changed;
End;

Destructor TNeoTitleBarSettings.Destroy;
Begin
FreeAndNil(FTitleDef);
FreeAndNil(FBackSettings);
FreeAndNil(FActionSettings);
FreeAndNil(FButtonsDef);
FreeAndNil(FOrder);
Inherited;
End;

Procedure TNeoTitleBarSettings.Assign(Source: TPersistent);
Begin
If Source Is TNeoTitleBarSettings Then
   Begin
   FVisible      := TNeoTitleBarSettings(Source).Visible;
   FHeight       := TNeoTitleBarSettings(Source).Height;
   FColor        := TNeoTitleBarSettings(Source).Color;
   FTitleDef.Assign(TNeoTitleBarSettings(Source).TitleDef);
   FButtonsDef.Assign(TNeoTitleBarSettings(Source).ButtonsDef);
   FBackSettings.Assign(TNeoTitleBarSettings(Source).Back);
   FActionSettings.Assign(TNeoTitleBarSettings(Source).Action);
   FOrder.Assign(TNeoTitleBarSettings(Source).Order);
   Changed(Self);
   End
Else
   Inherited;
End;

Procedure TNeoTitleBarSettings.Clear;
Begin
FButtonsDef.Buttons.Clear;
FTitleDef.Text := '';
Changed(Self);
End;

Procedure TNeoTitleBarSettings.Changed(Sender: TObject);
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoTitleBarSettings.SetAction(const aValue: TNeoTitleBarActionSettings);
Begin
FActionSettings.Assign(aValue);
End;

Procedure TNeoTitleBarSettings.SetBack(const aValue: TNeoTitleBarBackSettings);
Begin
FBackSettings.Assign(aValue);
End;

Procedure TNeoTitleBarSettings.SetColor(const aValue: TAlphaColor);
Begin
FColor := aValue; Changed(Self);
End;

Procedure TNeoTitleBarSettings.SetHeight(const aValue: Single);
Begin
FHeight := aValue; Changed(Self);
End;

Procedure TNeoTitleBarSettings.SetTitleDef(const aValue: TNeoTitleBarTitleSettings);
Begin
FTitleDef.Assign(aValue);
End;

Procedure TNeoTitleBarSettings.SetButtonsDef(const aValue: TNeoTitleBarButtons);
Begin
FButtonsDef.Assign(aValue);
End;

Procedure TNeoTitleBarSettings.SetOrder(const aValue: TNeoTitleBarOrder);
Begin
FOrder.Assign(aValue);
End;

Procedure TNeoTitleBarSettings.SetVisible(const aValue: Boolean);
Begin
FVisible := aValue; Changed(Self);
End;

{ TNeoTitleBarOrderBuilder }

Constructor TNeoTitleBarOrderBuilder.Create(aOwner: TNeoTitleBarBuilder);
Begin
Inherited Create;
FOwner := aOwner;
FNext  := 0;
FOwner.FSettings.Order.Pos1 := TNeoTitleBarElement.teBack;
FOwner.FSettings.Order.Pos2 := TNeoTitleBarElement.teTitle;
FOwner.FSettings.Order.Pos3 := TNeoTitleBarElement.teButtons;
FOwner.FSettings.Order.Pos4 := TNeoTitleBarElement.teAction;
End;

Procedure TNeoTitleBarOrderBuilder.Push(const aElement: TNeoTitleBarElement);
Begin
Case FNext Of
   0 : FOwner.FSettings.Order.Pos1 := aElement;
   1 : FOwner.FSettings.Order.Pos2 := aElement;
   2 : FOwner.FSettings.Order.Pos3 := aElement;
   3 : FOwner.FSettings.Order.Pos4 := aElement;
   End;
If FNext < 4 Then
   Inc(FNext);
End;

Function TNeoTitleBarOrderBuilder.Back: TNeoTitleBarOrderBuilder;
Begin
Push(TNeoTitleBarElement.teBack);
Result := Self;
End;

Function TNeoTitleBarOrderBuilder.Title: TNeoTitleBarOrderBuilder;
Begin
Push(TNeoTitleBarElement.teTitle);
Result := Self;
End;

Function TNeoTitleBarOrderBuilder.Buttons: TNeoTitleBarOrderBuilder;
Begin
Push(TNeoTitleBarElement.teButtons);
Result := Self;
End;

Function TNeoTitleBarOrderBuilder.Customs: TNeoTitleBarOrderBuilder;
Begin
Result := Buttons;
End;

Function TNeoTitleBarOrderBuilder.Action: TNeoTitleBarOrderBuilder;
Begin
Push(TNeoTitleBarElement.teAction);
Result := Self;
End;

Function TNeoTitleBarOrderBuilder.Done: TNeoTitleBarBuilder;
Begin
Result := FOwner;
Free;
End;

{ TNeoTitleBarButtonBuilder }

Constructor TNeoTitleBarButtonBuilder.Create(aOwner: TNeoTitleBarBuilder; aItem: TNeoTitleBarItem);
Begin
FOwner := aOwner;
FItem  := aItem;
End;

Function TNeoTitleBarButtonBuilder.IconName(const aName: String): TNeoTitleBarButtonBuilder;
Begin
FItem.IconName := aName;
Result := Self;
End;

Function TNeoTitleBarButtonBuilder.ClickFrameShow(const aFrameName: String): TNeoTitleBarButtonBuilder;
Begin
FItem.ClickFrameShow := aFrameName;
Result := Self;
End;

Function TNeoTitleBarButtonBuilder.ClickFrameHide(const aFrameName: String): TNeoTitleBarButtonBuilder;
Begin
FItem.ClickFrameHide := aFrameName;
Result := Self;
End;

Function TNeoTitleBarButtonBuilder.LongClickFrameShow(const aFrameName: String): TNeoTitleBarButtonBuilder;
Begin
FItem.LongClickFrameShow := aFrameName;
Result := Self;
End;

Function TNeoTitleBarButtonBuilder.LongClickFrameHide(const aFrameName: String): TNeoTitleBarButtonBuilder;
Begin
FItem.LongClickFrameHide := aFrameName;
Result := Self;
End;

Function TNeoTitleBarButtonBuilder.Done: TNeoTitleBarBuilder;
Begin
Result := FOwner;
Free;
End;

{ TNeoTitleBarTitleBuilder }

Constructor TNeoTitleBarTitleBuilder.Create(aOwner: TNeoTitleBarBuilder; aDef: TNeoTitleBarTitleSettings);
Begin
FOwner := aOwner;
FDef   := aDef;
End;

Function TNeoTitleBarTitleBuilder.Caption(const aValue: String): TNeoTitleBarTitleBuilder;
Begin
FDef.Text := aValue;
Result := Self;
End;

Function TNeoTitleBarTitleBuilder.Caption(const aLang : TNeoLang; const aValue : String) : TNeoTitleBarTitleBuilder;
Begin
FDef.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoTitleBarTitleBuilder.Caption(const aItems : Array Of TNeoLangText) : TNeoTitleBarTitleBuilder;
Begin
FDef.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoTitleBarTitleBuilder.Done: TNeoTitleBarBuilder;
Begin
Result := FOwner;
Free;
End;

{ TNeoTitleBarBuilder }

Constructor TNeoTitleBarBuilder.Create(aSettings: TNeoTitleBarSettings);
Begin
Inherited Create;
FSettings := aSettings;
End;

Function TNeoTitleBarBuilder.Order: TNeoTitleBarOrderBuilder;
Begin
Result := TNeoTitleBarOrderBuilder.Create(Self);
End;

Function TNeoTitleBarBuilder.AddButton: TNeoTitleBarButtonBuilder;
Begin
Result := TNeoTitleBarButtonBuilder.Create(Self, TNeoTitleBarItem(FSettings.ButtonsDef.Buttons.Add));
End;

Function TNeoTitleBarBuilder.Title: TNeoTitleBarTitleBuilder;
Begin
Result := TNeoTitleBarTitleBuilder.Create(Self, FSettings.TitleDef);
End;

Function TNeoTitleBarBuilder.Back: TNeoTitleBarBackBuilder;
Begin
Result := TNeoTitleBarBackBuilder.Create(Self, FSettings.Back);
End;

Function TNeoTitleBarBuilder.Action: TNeoTitleBarActionBuilder;
Begin
Result := TNeoTitleBarActionBuilder.Create(Self, FSettings.Action);
End;

Function TNeoTitleBarBuilder.Color(aValue: TAlphaColor): TNeoTitleBarBuilder;
Begin
FSettings.Color := aValue;
Result := Self;
End;

Function TNeoTitleBarBuilder.Height(aValue: Single): TNeoTitleBarBuilder;
Begin
FSettings.Height := aValue;
Result := Self;
End;

Function TNeoTitleBarBuilder.Visible(aValue: Boolean): TNeoTitleBarBuilder;
Begin
FSettings.Visible := aValue;
Result := Self;
End;

Function TNeoTitleBarBuilder.Back(aVisible: Boolean): TNeoTitleBarBuilder;
Begin
FSettings.Back.Visible := aVisible;
Result := Self;
End;

Function TNeoTitleBarBuilder.Done: TNeoTitleBarSettings;
Begin
Result := FSettings;
Free;
End;

{ TNeoTitleBar }

Constructor TNeoTitleBar.Create;
Begin
Inherited Create;
SetRole(TNeoRole.nrPrimary);
FSettings           := TNeoTitleBarSettings.Create(Nil);
FSettings.OnChanged := SettingsChanged;
PropHeight          := 56;
Align.Top;
bg(TAlphaColors.Null);
UseTheme(False);
ConfigureLayouts;
{ UseTheme(False) troca o aviso do tema. A barra precisa repintar ao mudar o estilo. }
TNeoMessageBus.Current.Subscribe('THEME_CHANGED', Self,
   Procedure(aMessage : INeoMessage)
   Begin
   If Not FSyncing Then
      ApplySettings;
   End);
End;

Function TNeoTitleBar.Role : TNeoRoleBuilder<TNeoTitleBar>;
Begin
Result := TNeoRoleBuilder<TNeoTitleBar>.Create(Self);
End;

Destructor TNeoTitleBar.Destroy;
Begin
FSettings.Free;
Inherited;
End;

Procedure TNeoTitleBar.ConfigureLayouts;
Begin
FBackButton := Widget.IconButton
   .Theme.Use.Colors(False).Background(False).Done
   .Icon.Name('Prev').Color(TAlphaColors.White).Done
   .OnClick(DoBackClick)
   .OnLongClick(DoBackLongClick)
   .bg(TAlphaColors.Null)
   .Radius(8)
   .Size(40, 40)
   .Name('TitleBarBackButton')
   .Margins(5) As TNeoIconButton;

FActionButton := Widget.IconButton
   .Theme.Use.Colors(False).Background(False).Done
   .Icon.Name('Menu').Color(TAlphaColors.White).Done
   .OnClick(DoActionClick)
   .OnLongClick(DoActionLongClick)
   .bg(TAlphaColors.Null)
   .Radius(8)
   .Size( 40, 40)
   .Name('TitleBarActionButton')
   .Margins(5) As TNeoIconButton;

FTitleText := Widget.Text
   .Theme.Use.Colors(True).Background(False).Border(False).Shadows(False).Done
   .Text
      .Font.Size(18).Weight.Medium.Color(TAlphaColors.White).Done
      .Align.VerticalCenter
      .Align.HorizontalLeading
      .Done
   .Bg(TAlphaColors.Null)
   .Margins(4) As TNeotext;

ApplySettings;
End;

Procedure TNeoTitleBar.ApplySettings;
Var
   Li           : Integer;
   LTitleIndex  : Integer;
   LButtonSide  : Single;
   LBadgeSize   : Single;
   LBadgeFont   : Single;
   LBar         : TNeoTitleBarSpec;
   LBarBg       : TAlphaColor;
   LBarBorder   : TAlphaColor;
   LBarThick    : Single;
   LBarRadius   : Single;
   LBarElevation: Single;
   LBtnBg       : TAlphaColor;
   LBtnBorder   : TAlphaColor;
   LBtnThick    : Single;
   LBtnRadius   : Single;
   LBtnElevation: Single;
   LBtnShadow   : TNeoShadowSpec;
   LIconFill    : TAlphaColor;
   LTextColor   : TAlphaColor;
   LFontFamily  : String;
   LFontSize    : Single;
   LFontWeight  : TSkFontWeight;
   LBadgeBgColor   : TAlphaColor;
   LBadgeTextColor : TAlphaColor;

   Procedure ConfigureBadge(aButton : TNeoIconButton; const aValue : Integer);
   Begin
   aButton
      .Badge
         .Background
            .Color(LBadgeBgColor)
            .Done
         .Text
            .Font.Color(LBadgeTextColor).Size(LBadgeFont).Done
            .Done
         .Value(aValue)
         .Align.TopRight
         .Done
      .PropBadge.PropHeight := LBadgeSize;
   End;

   Procedure ApplyButtonChrome(aButton : TNeoIconButton);
   Begin
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      Begin
      TNeoTitleBarShapeAccess(aButton).FLockFill := False;
      TNeoTitleBarShapeAccess(aButton).FBuffer   := Nil;
      aButton.UseTheme(True);
      aButton.UseThemeBackground(True);
      aButton.UseThemeBorder(False);
      aButton.UseThemeShadows(True);
      aButton.PropShadowEnabled := False;
      If LBtnRadius > 10.0 Then
         aButton.Background.Radius(LBtnRadius).BorderNone.Done
      Else
         aButton.Background.Radius(10.0).BorderNone.Done;
      Exit;
      End;
   { O tema generico do botao pinta fundo e elevacao do papel.
     A TitleBar governa o corpo. Cor Null e elevacao 0 ficam sem fundo no Flat. }
   aButton.UseTheme(False);
   If LBtnBg <> TAlphaColors.Null Then
      aButton.Background.Color(LBtnBg)
   Else If (LBtnElevation > 0) Or
           (NeoTheme.Style In [TNeoThemeStyle.tsClaymorphism, TNeoThemeStyle.tsNeumorphism]) Then
      aButton.Background.Color(LBarBg)
   Else
      aButton.Background.None;
   aButton.Background
      .Radius(LBtnRadius)
      .BorderColor(LBtnBorder)
      .Thickness(LBtnThick)
      .Done;
   { Neu e Clay usam a elevação na geometria fixa. A receita Shadow só entra no Flat. }
   aButton.UseThemeShadows(True);
   If NeoTheme.Style In [TNeoThemeStyle.tsNeumorphism, TNeoThemeStyle.tsClaymorphism] Then
      Begin
      aButton.PropShadowEnabled := False;
      aButton.Elevation(LBtnElevation);
      End
   Else If (LBtnElevation > 0) And (LBtnShadow.Color <> TAlphaColors.Null) And (LBtnShadow.Blur > 0) Then
      Begin
      If LBtnShadow.Inner Then
         aButton.Shadow.Color(LBtnShadow.Color).Blur(LBtnShadow.Blur).Offset(LBtnShadow.OffsetX * LBtnElevation, LBtnShadow.OffsetY * LBtnElevation).Inner.Done
      Else
         aButton.Shadow.Color(LBtnShadow.Color).Blur(LBtnShadow.Blur).Offset(LBtnShadow.OffsetX * LBtnElevation, LBtnShadow.OffsetY * LBtnElevation).Done;
      End
   Else
      Begin
      { Back e Action sobrevivem entre as aplicações. Zerar a receita não apaga o número antigo. }
      aButton.PropShadowEnabled := False;
      aButton.Elevation(0);
      End;
   End;

   Procedure ApplyIconTheme(aButton : TNeoIconButton);
   Begin
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      Begin
      If LBar.Buttons.Icon.Size > 0 Then
         aButton.Icon.Size(LBar.Buttons.Icon.Size).Done;
      Exit;
      End;
   If LBar.Buttons.Icon.Size > 0 Then
      aButton.Icon.Size(LBar.Buttons.Icon.Size);
   If LBar.Buttons.Icon.Stroke <> TAlphaColors.Null Then
      aButton.Icon.StrokeColor(LBar.Buttons.Icon.Stroke);
   If LBar.Buttons.Icon.Thickness > 0 Then
      aButton.Icon.Thickness(LBar.Buttons.Icon.Thickness);
   If LBar.Buttons.Icon.Fill <> TAlphaColors.Null Then
      aButton.PropIcon.PropColor := LBar.Buttons.Icon.Fill;
   End;

    Procedure AddCustomButtons(const aRightSide : Boolean);
    Var
       Lk      : Integer;
       LIColor : TAlphaColor;
       LItem   : TNeoTitleBarItem;
       LBtn    : TNeoIconButton;
    Begin
    For Lk := FSettings.ButtonsDef.Buttons.Count - 1 Downto 0 Do
       Begin
       LItem := FSettings.ButtonsDef.Buttons.Items[Lk];
       If LIconFill <> TAlphaColors.Null Then
          LIColor := LIconFill
       Else
          LIColor := TAlphaColors.White;

       LBtn := TNeoIconButton.Create;
       LBtn
          .Theme
             .Use
             .Colors(False)
             .Background(False)
             .Done
          .Icon
             .Name   (LItem.IconName)
             .Size   (1)
             .Color  (LIColor)
             .Done
          .OnClick(DoCustomButtonClick)
          .OnLongClick(DoCustomButtonLongClick)
          .Size(LButtonSide, LButtonSide)
          .Visible(LItem.Visible)
          .Tag(Lk)
          .Name('TitleBarUserButton_'+Lk.ToString);
       If LItem.ClickFrameShow     <> '' Then LBtn.ClickOpen     (LItem.ClickFrameShow);
       If LItem.ClickFrameHide     <> '' Then LBtn.ClickClose    (LItem.ClickFrameHide);
       If LItem.LongClickFrameShow <> '' Then LBtn.LongClickOpen (LItem.LongClickFrameShow);
       If LItem.LongClickFrameHide <> '' Then LBtn.LongClickClose(LItem.LongClickFrameHide);
       ConfigureBadge(LBtn, LItem.Badge);
       If aRightSide Then
          LBtn
             .Align.Right
             .Margins(0, 8, FSettings.ButtonsDef.Spacing, 8)
       Else
          LBtn
             .Align.Left
             .Margins(FSettings.ButtonsDef.Spacing, 8, 0, 8);
       AddChild(LBtn);
       ApplyButtonChrome(LBtn);
       ApplyIconTheme(LBtn);
       LBtn.Icon.Color(LIColor).Done;
       End;
    End;

    Procedure AddElement(const aElem : TNeoTitleBarElement; const aRightSide : Boolean);
    Var
       LColor : TAlphaColor;
    Begin
    Case aElem Of
       TNeoTitleBarElement.teBack:
          Begin
          If LIconFill <> TAlphaColors.Null Then
             LColor := LIconFill
          Else
             Lcolor := TAlphaColors.White;
          AddChild(FBackButton);
          FBackButton
             .Icon
                .Name   (FSettings.Back.IconName)
                .Size   (1)
                .Color  (LColor)
                .Done
             .Size(LButtonSide, LButtonSide)
             .Visible(FSettings.Back.Visible);
          FBackButton.PropEnabled := FSettings.Back.Enabled;
          ApplyButtonChrome(FBackButton);
          ApplyIconTheme(FBackButton);
          ConfigureBadge(FBackButton, 0);
          If aRightSide Then
             Begin
             FBackButton
                .Align.Right
                .Margins(0, 8, FSettings.ButtonsDef.Spacing, 8);
             End
          Else
             Begin
             FBackButton
                .Align.Left
                .Margins(FSettings.ButtonsDef.Spacing, 8, 0, 8);
             End;
          End;
       TNeoTitleBarElement.teButtons:
          AddCustomButtons(aRightSide);
       TNeoTitleBarElement.teAction:
          Begin
          If LIconFill <> TAlphaColors.Null Then
             LColor := LIconFill
          Else
             Lcolor := TAlphaColors.White;
          AddChild(FActionButton);
          FActionButton
             .Icon
                .Name   (FSettings.Action.IconName)
                .Size   (1)
                .Color  (LColor)
                .Done
             .Size(LButtonSide, LButtonSide)
             .Visible(FSettings.Action.Visible);
          ApplyButtonChrome(FActionButton);
          ApplyIconTheme(FActionButton);
          ConfigureBadge(FActionButton, 0);
          If aRightSide Then
             Begin
             FActionButton
                .Align.Right
                .Margins(0, 8, FSettings.ButtonsDef.Spacing, 8);
             End
          Else
             Begin
             FActionButton
                .Align.Left
                .Margins(FSettings.ButtonsDef.Spacing, 8, 0, 8);
             End;
          End;
       End;
    End;

Begin
If FSyncing Then Exit;
If (FBackButton = Nil) Or (FActionButton = Nil) Or (FTitleText = Nil) Then Exit;
FSyncing := True;
Try
   { Lógica de definição de cores e geometria }
   LBadgeSize := 0;
   LBadgeFont := 0;
   LBar            := NeoTheme.ActiveRole(PropRole).TitleBar;
      LBarBg          := LBar.Background.Color;
      LBarBorder      := LBar.Background.BorderColor;
      LBarThick       := LBar.Background.Thickness;
      LBarRadius      := LBar.Background.Radius;
      LBarElevation   := LBar.Background.Elevation;
      LBtnBg          := LBar.Buttons.Background.Color;
      LBtnBorder      := LBar.Buttons.Background.BorderColor;
      LBtnThick       := LBar.Buttons.Background.Thickness;
      LBtnRadius      := LBar.Buttons.Background.Radius;
      LBtnElevation   := LBar.Buttons.Background.Elevation;
      LBtnShadow      := LBar.Buttons.Shadow;
      LIconFill       := LBar.Buttons.Icon.Fill;
      LTextColor      := LBar.Title.Color;
      LFontFamily     := LBar.Title.FontFamily;
      LFontSize       := LBar.Title.Size;
      LFontWeight     := NeoFontWeightToSkia(LBar.Title.Weight);
      LBadgeBgColor   := LBar.Badges.Color;
      LBadgeTextColor := LBar.Badges.TextColor;
      If LBar.Badges.Size > 0 Then
         LBadgeSize := LBar.Badges.Size;
      If LBar.Badges.FontSize > 0 Then
         LBadgeFont := LBar.Badges.FontSize;
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      Begin
      LBarBg        := TNeoNeu.ActiveTokens.Surface;
      LBarBorder    := TAlphaColors.Null;
      LBarThick     := 0;
      LBarElevation := 0;
      LBtnBg        := TNeoNeu.ActiveTokens.Surface;
      LBtnBorder    := TAlphaColors.Null;
      LBtnThick     := 0;
      LIconFill     := TNeoNeu.ActiveTokens.IconGradStart;
      LTextColor    := TNeoNeu.ActiveTokens.TextPrimary;
      End;
   If LFontFamily = '' Then
      LFontFamily := 'Inter';
   If LFontSize <= 0 Then
      LFontSize := 18;
   Background
      .Color(LBarBg)
      .Radius(LBarRadius)
      .BorderColor(LBarBorder)
      .Thickness(LBarThick)
      .Done;
   If LBarElevation > 0 Then
      Background.Elevation(LBarElevation).Done;

   Height(FSettings.Height);

   LButtonSide := PropHeight - (8 * 2);
   If LButtonSide < 1 Then LButtonSide := 1;
   If LBadgeSize < 1 Then LBadgeSize := 24;
   If LBadgeFont < 1 Then LBadgeFont := 12;

   FBackButton  .PropParent := Nil;
   FActionButton.PropParent := Nil;
   FTitleText   .PropParent := Nil;
   DeleteChildren;

   LTitleIndex := -1;
   For Li := 0 To 3 Do
      Begin
      If FSettings.Order.Elements[Li] = TNeoTitleBarElement.teTitle Then
         Begin
         LTitleIndex := Li;
         Break;
         End;
      End;

   If LTitleIndex = -1 Then
      Begin
      For Li := 0 To 3 Do AddElement(FSettings.Order.Elements[Li], False);
      End
   Else
      Begin
      For Li := 0 To LTitleIndex - 1 Do AddElement(FSettings.Order.Elements[Li], False);
      AddChild(FTitleText);
      FTitleText
         .Align.Client
         .Margins(FSettings.ButtonsDef.Spacing, 8, FSettings.ButtonsDef.Spacing, 8);
      For Li := 3 Downto LTitleIndex + 1 Do AddElement(FSettings.Order.Elements[Li], True);
      End;
   FTitleText.PropTextSettings.PropHorzAlign := TTextAlign.Leading;
   FTitleText.PropTextSettings.PropVertAlign := TTextAlign.Center;
   FTitleText.PropTextSettings.SetTextLoc(FSettings.TitleDef.LocText);
   FTitleText
      .Text
         .Font.Family(LFontFamily)
            .Color(LTextColor)
            .Size(LFontSize)
            .Done
         .Done;
   FTitleText.PropTextSettings.PropFontWeight := LFontWeight;
   FTitleText.PropTextSettings.PropFontSlant := LBar.Title.Slant;
   PropVisible := FSettings.Visible;
   InvalidateControl;
Finally
   FSyncing := False;
   End;
End;

Procedure TNeoTitleBar.SettingsChanged(Sender: TObject);
Begin
ApplySettings;
End;

Procedure TNeoTitleBar.Resize;
Begin
Inherited;
If (FBackButton = Nil) Or (FActionButton = Nil) Or (FTitleText = Nil) Then
   Exit;
ApplySettings;
End;

Procedure TNeoTitleBar.SetSettings(const aValue: TNeoTitleBarSettings);
Begin
FSettings.Assign(aValue);
End;

Procedure TNeoTitleBar.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
ApplySettings;
End;

Procedure TNeoTitleBar.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
If Not FLockFill Then
   bg($FFFFFFFF);
If Assigned(FTitleText) Then FTitleText.Text.Font.Color(TAlphaColors.Black).Done.Done;
End;

Procedure TNeoTitleBar.Sync(aSettings: TNeoTitleBarSettings);
Begin
If aSettings = Nil Then
   Begin
   ApplySettings;
   Exit;
   End;
FSyncing := True;
Try
   FSettings.Assign(aSettings);
Finally
   FSyncing := False;
   End;
ApplySettings;
End;

Procedure TNeoTitleBar.SetBackVisualVisible(Const aVisible : Boolean);
Begin
If FBackButton = Nil Then Exit;
If FBackButton.PropVisible = aVisible Then Exit;
FBackButton.Visible(aVisible);
Realign;
InvalidateControl;
End;

Function TNeoTitleBar.Edit: TNeoTitleBarBuilder;
Begin
Result := TNeoTitleBarBuilder.Create(FSettings);
End;

Procedure TNeoTitleBar.NotifyButtonClick(const aButtonType: TNeoTitleBarButtonType; const aIndex: Integer; const aItem: TNeoTitleBarItem);
Begin
If Assigned(FOnButtonClick) Then
   FOnButtonClick(aButtonType, aIndex, aItem);
End;

Procedure TNeoTitleBar.NotifyButtonLongClick(const aButtonType: TNeoTitleBarButtonType; const aIndex: Integer; const aItem: TNeoTitleBarItem);
Begin
If Assigned(FOnButtonLongClick) Then
   FOnButtonLongClick(aButtonType, aIndex, aItem);
End;

Procedure TNeoTitleBar.DoBackClick(Sender: TObject);
Begin
NotifyButtonClick(TNeoTitleBarButtonType.tbBack, -1, Nil);
TNeoMessageBus.Current.Publish('App:Back', TValue.Empty);
End;

Procedure TNeoTitleBar.DoBackLongClick(Sender: TObject);
Begin
NotifyButtonLongClick(TNeoTitleBarButtonType.tbBack, -1, Nil);
End;

Procedure TNeoTitleBar.DoActionClick(Sender: TObject);
Begin
NotifyButtonClick(TNeoTitleBarButtonType.tbAction, -1, Nil);
End;

Procedure TNeoTitleBar.DoActionLongClick(Sender: TObject);
Begin
NotifyButtonLongClick(TNeoTitleBarButtonType.tbAction, -1, Nil);
End;

Procedure TNeoTitleBar.DoCustomButtonClick(Sender: TObject);
Var
   LIndex : Integer;
   LItem  : TNeoTitleBarItem;
Begin
If Not (Sender Is TNeoIconButton) Then Exit;
LIndex := TNeoIconButton(Sender).Tag;
If (LIndex < 0) Or (LIndex >= FSettings.ButtonsDef.Buttons.Count) Then Exit;
LItem := TNeoTitleBarItem(FSettings.ButtonsDef.Buttons.Items[LIndex]);
If Assigned(LItem.OnClick) Then
   LItem.OnClick(Sender);
NotifyButtonClick(TNeoTitleBarButtonType.tbCustom, LIndex, LItem);
End;

Procedure TNeoTitleBar.DoCustomButtonLongClick(Sender: TObject);
Var
   LIndex : Integer;
   LItem  : TNeoTitleBarItem;
Begin
If Not (Sender Is TNeoIconButton) Then Exit;
LIndex := TNeoIconButton(Sender).Tag;
If (LIndex < 0) Or (LIndex >= FSettings.ButtonsDef.Buttons.Count) Then Exit;
LItem := TNeoTitleBarItem(FSettings.ButtonsDef.Buttons.Items[LIndex]);
NotifyButtonLongClick(TNeoTitleBarButtonType.tbCustom, LIndex, LItem);
End;

{ TNeoTitleBarExitModePicker }

Class Function TNeoTitleBarExitModePicker.Make(aOwner : TNeoTitleBarBackBuilder; aSettings : TNeoTitleBarBackSettings) : TNeoTitleBarExitModePicker;
Begin
Result.FOwner    := aOwner;
Result.FSettings := aSettings;
End;

Function TNeoTitleBarExitModePicker.None : TNeoTitleBarBackBuilder;
Begin
FSettings.ExitMode := TNeoBackExitMode.beNone;
Result := FOwner;
End;

Function TNeoTitleBarExitModePicker.Immediate : TNeoTitleBarBackBuilder;
Begin
FSettings.ExitMode := TNeoBackExitMode.beImmediate;
Result := FOwner;
End;

Function TNeoTitleBarExitModePicker.DoubleTap : TNeoTitleBarBackBuilder;
Begin
FSettings.ExitMode := TNeoBackExitMode.beDoubleTap;
Result := FOwner;
End;

Function TNeoTitleBarExitModePicker.Confirm : TNeoTitleBarBackBuilder;
Begin
FSettings.ExitMode := TNeoBackExitMode.beConfirm;
Result := FOwner;
End;

{ TNeoTitleBarBackBuilder }

Constructor TNeoTitleBarBackBuilder.Create(aOwner: TNeoTitleBarBuilder; aSettings: TNeoTitleBarBackSettings);
Begin
FOwner    := aOwner;
FSettings := aSettings;
End;

Function TNeoTitleBarBackBuilder.Visible(aValue: Boolean): TNeoTitleBarBackBuilder;
Begin
FSettings.Visible := aValue;
Result := Self;
End;

Function TNeoTitleBarBackBuilder.Enabled(aValue : Boolean) : TNeoTitleBarBackBuilder;
Begin
FSettings.Enabled := aValue;
Result := Self;
End;

Function TNeoTitleBarBackBuilder.IconName(const aName: String): TNeoTitleBarBackBuilder;
Begin
FSettings.IconName := aName;
Result := Self;
End;

Function TNeoTitleBarBackBuilder.HandleAndroidBack(aValue : Boolean) : TNeoTitleBarBackBuilder;
Begin
FSettings.HandleAndroidBack := aValue;
Result := Self;
End;

Function TNeoTitleBarBackBuilder.HandleWindowsEsc(aValue : Boolean) : TNeoTitleBarBackBuilder;
Begin
FSettings.HandleWindowsEsc := aValue;
Result := Self;
End;

Function TNeoTitleBarBackBuilder.AutoHideOnRoot(aValue : Boolean) : TNeoTitleBarBackBuilder;
Begin
FSettings.AutoHideOnRoot := aValue;
Result := Self;
End;

Function TNeoTitleBarBackBuilder.CancelWait(aValue : Boolean) : TNeoTitleBarBackBuilder;
Begin
FSettings.CancelWait := aValue;
Result := Self;
End;

Function TNeoTitleBarBackBuilder.ExitConfirmMessage(const aText : String) : TNeoTitleBarBackBuilder;
Begin
FSettings.ExitConfirmMessage := aText;
Result := Self;
End;

Function TNeoTitleBarBackBuilder.ExitDoubleTapMessage(const aText : String) : TNeoTitleBarBackBuilder;
Begin
FSettings.ExitDoubleTapMessage := aText;
Result := Self;
End;

Function TNeoTitleBarBackBuilder.ExitMode : TNeoTitleBarExitModePicker;
Begin
Result := TNeoTitleBarExitModePicker.Make(Self, FSettings);
End;

Function TNeoTitleBarBackBuilder.Done: TNeoTitleBarBuilder;
Begin
Result := FOwner;
Free;
End;

{ TNeoTitleBarActionBuilder }

Constructor TNeoTitleBarActionBuilder.Create(aOwner: TNeoTitleBarBuilder; aSettings: TNeoTitleBarActionSettings);
Begin
FOwner    := aOwner;
FSettings := aSettings;
End;

Function TNeoTitleBarActionBuilder.Visible(aValue: Boolean): TNeoTitleBarActionBuilder;
Begin
FSettings.Visible := aValue;
Result := Self;
End;

Function TNeoTitleBarActionBuilder.IconName(const aName: String): TNeoTitleBarActionBuilder;
Begin
FSettings.IconName := aName;
Result := Self;
End;

Function TNeoTitleBarActionBuilder.Done: TNeoTitleBarBuilder;
Begin
Result := FOwner;
Free;
End;

Initialization

End.
