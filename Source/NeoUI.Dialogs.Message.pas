unit NeoUI.Dialogs.Message;

interface

uses
   System.SysUtils, System.Classes, System.UITypes, System.Generics.Collections,
   System.Math, System.Rtti,
   FMX.Types,
   NeoUI.CoreControl,
   NeoUI.FrameBase,
   NeoUI.Objects,
   NeoUI.Layouts,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Buttons,
   NeoUI.WaitWidget,
   NeoUI.Theme,
   NeoUI.Interfaces,
   NeoUI.Text,
   NeoUI.Ani,
   NeoUI.FrameManager,
   NeoUI.CoreShape,
   NeoUI.Widget,
   NeoUI.WidgetBase,
   System.Skia;

type
   TNeoDialogMessageFrame = class;
   TNeoDialogMessageBuilder = class;
   TNeoDialogMessageContentBuilder = class;
   TNeoDialogWaitBuilder = class;
   TNeoDialogMessageButtonBuilder = class;
   TNeoDialogBackgroundBuilder = class;

   { Frame que contém o visual do diálogo }
   TNeoDialogMessageFrame = class(TNeoFrameBase, INeoDialogFrame)
   private
      FBody          : TNeoWidget;
      FContentPanel  : TNeoClickableWidget;
      FButtonStack   : TNeoStackLayout;
      FCancelable    : Boolean;
      FPersistent    : Boolean;
      FIsShowing     : Boolean;
      FCustomBg      : Boolean;
      FAnimIds       : TArray<Integer>;
      Procedure OverlayClick(Sender : TObject);
      Procedure ApplyDialogTheme;
   protected
      Procedure DoActivate; Override;
      Procedure ApplyTheme; Override;
   public
      Constructor Create; Override;
      Procedure CloseDialog;
      Procedure Hide; Override;
      Property Body          : TNeoWidget          read FBody;
      Property ContentPanel  : TNeoClickableWidget read FContentPanel;
      Property ButtonStack   : TNeoStackLayout     read FButtonStack;
      Property Cancelable    : Boolean             read FCancelable write FCancelable;
      Property Persistent    : Boolean             read FPersistent write FPersistent;
      Property CustomBg      : Boolean             read FCustomBg   write FCustomBg;
   end;

   { Builder principal }
   TNeoDialogMessageBuilder = class
   private
      FName        : String;
      FFrame       : TNeoDialogMessageFrame;
      FIsEditing   : Boolean;
      Procedure EnsureFrame;
      Function  FindSegment(const aTag : String) : TNeoCoreControl;
   public
      Constructor Create; overload;
      Constructor Create(const aName : String); overload;
      Procedure AppendToContent(const aWidget : TNeoCoreControl);
      Function Name      (const aValue : String)  : TNeoDialogMessageBuilder;
      Function Cancelable(const aValue : Boolean) : TNeoDialogMessageBuilder;
      Function Persistent(const aValue : Boolean) : TNeoDialogMessageBuilder;
      Function FreeOnHide(const aValue : Boolean = True) : TNeoDialogMessageBuilder;
      Function Background   : TNeoDialogBackgroundBuilder;
      Function Icon         : TNeoIconDefBuilder<TNeoDialogMessageBuilder>;
      Function Wait         : TNeoDialogWaitBuilder;
      Function Title        : TNeoTextDefBuilder<TNeoDialogMessageBuilder>;
      Function Message      : TNeoTextDefBuilder<TNeoDialogMessageBuilder>;
      Function Content      : TNeoDialogMessageContentBuilder;
      Function AddButton    : TNeoDialogMessageButtonBuilder;
      Procedure Show;
      Procedure Hide;
      Function  Done : TNeoDialogMessageBuilder;
   end;

   { Builder para conteúdo customizado (padrão PopUp.Child) }
   TNeoDialogMessageContentBuilder = class
   private
      FParent : TNeoDialogMessageBuilder;
   public
      Constructor Create(aParent : TNeoDialogMessageBuilder);
      Function Child    (const aWidget  : TNeoCoreControl)          : TNeoDialogMessageContentBuilder;
      Function Children (const aWidgets : array of TNeoCoreControl) : TNeoDialogMessageContentBuilder;
      Function Done : TNeoDialogMessageBuilder;
   end;

   { Builder para WaitWidget }
   TNeoDialogWaitBuilder = class
   private
      FParent : TNeoDialogMessageBuilder;
      FWait   : TNeoWaitWidget;
   public
      Constructor Create(aParent : TNeoDialogMessageBuilder; aWait : TNeoWaitWidget);
      Function WaitType                                : TNeoWaitTypePicker<TNeoDialogWaitBuilder>;
      Function WaitColor(const aValue : TAlphaColor) : TNeoDialogWaitBuilder;
      Function Done : TNeoDialogMessageBuilder;
   end;

   { Builder para Botões }
   TNeoDialogMessageButtonBuilder = class
   private
      FParentBuilder : TNeoDialogMessageBuilder;
      FFrame         : TNeoDialogMessageFrame;
      FButton        : TNeoIconTextButton;
   public
      Constructor Create(aParent : TNeoDialogMessageBuilder; aFrame : TNeoDialogMessageFrame);
      Function Button : TNeoIconTextButton;
      Function Accent (const aValue : Boolean = True)            : TNeoDialogMessageButtonBuilder;
      Function Caption(const aValue : String)                    : TNeoDialogMessageButtonBuilder; Overload;
      Function Caption(const aLang : TNeoLang; const aValue : String) : TNeoDialogMessageButtonBuilder; Overload;
      Function Caption(const aItems : Array Of TNeoLangText)     : TNeoDialogMessageButtonBuilder; Overload;
      Function Bg     (const aValue : TAlphaColor)               : TNeoDialogMessageButtonBuilder;
      Function IconName(const aValue : String)                   : TNeoDialogMessageButtonBuilder;
      Function Width  (const aValue : Single)                    : TNeoDialogMessageButtonBuilder;
      Function OnClick(const aEvent : TNotifyEvent)              : TNeoDialogMessageButtonBuilder; overload;
      Function OnClick(const aProc : TProc<TObject>)             : TNeoDialogMessageButtonBuilder; overload;
      Function CloseDialogOnClick(const aValue : Boolean = True) : TNeoDialogMessageButtonBuilder;
      Function Done : TNeoDialogMessageBuilder;
   end;

   { Wrapper para Background Builder }
   TNeoDialogBackgroundBuilder = class
   private
      FParent  : TNeoDialogMessageBuilder;
      FBuilder : TNeoBackgroundBuilder<TNeoWidget>;
   public
      Constructor Create(aParent : TNeoDialogMessageBuilder; aBody : TNeoWidget);
      Destructor  Destroy; Override;
      Function Color          (aV      : TAlphaColor)                     : TNeoDialogBackgroundBuilder;
      Function Radius         (aV      : Single)                          : TNeoDialogBackgroundBuilder; Overload;
      Function Radius         (aTL, aTR, aBR, aBL : Single)               : TNeoDialogBackgroundBuilder; Overload;
      Function Done : TNeoDialogMessageBuilder;
   end;

implementation

{ TNeoDialogMessageFrame }

Constructor TNeoDialogMessageFrame.Create;
Begin
Inherited Create;
TitleBar.Visible(False);
FIsShowing := False;
Align.Contents;
FPersistent := False;
FCancelable := False;
PropOpacity := 0.999;

OnClick(OverlayClick);
Background.Color($01000000).Done;
UseThemeColors(False);
UseThemeBackground(False);
HitTest(True);

FBody := TNeoClickableWidget.Create;
FBody
   .AutoHeight
   .Role.Primary
   .Padding(24)
   .Align.Center
   .Width(380)
   .Name('FBODY');
AddChild(FBody);

{ Painel de conteúdo ordenado (padrão PopUp.FPanel) }
FContentPanel := TNeoClickableWidget.Create;
FContentPanel
   .AutoHeight(True)
   .UseTheme(False)
   .Align.Top
   .Name('ContentPanel');
FBody.Child(FContentPanel);

{ Stack de Botões — fixo no rodapé do card }
FButtonStack := TNeoStackLayout.Create;
FButtonStack
   .Orientation.Horizontal
   .Alignment.Center
   .Spacing(12)
   .UseTheme(False)
   .Align.Top
   .Height(50)
   .Margins(0, 20, 0, 0)
   .Name('Buttons');
FBody.Child(FButtonStack);
ApplyDialogTheme;
End;

Procedure TNeoDialogMessageFrame.ApplyDialogTheme;
Var
   LDialogs    : TNeoDialogsCatalog;
   LCard       : TNeoBackgroundSpec;
   LBgColor    : TAlphaColor;
   LBdColor    : TAlphaColor;
   LShadowClr  : TAlphaColor;
   LRadius     : Single;
   LElevation  : Single;
Begin
If FBody = Nil Then
   Exit;
LDialogs := NeoTheme.Dialogs;
LCard    := LDialogs.CardSurface;

{ Backdrop translúcido do tema para separar o diálogo do fundo do app }
If LDialogs.OverlayBackdrop <> TAlphaColors.Null Then
   Background.Color(LDialogs.OverlayBackdrop).Done
Else
   Background.Color($660F172A).Done;

LBgColor := LCard.Color;
If LBgColor = TAlphaColors.Null Then
   LBgColor := TAlphaColors.White;
LBdColor := LCard.BorderColor;
LRadius  := LCard.Radius;
If LRadius <= 0 Then
   LRadius := 18;
LElevation := LCard.Elevation;
If LElevation <= 0 Then
   LElevation := 2;

If Not FCustomBg Then
   FBody.Background
      .Color(LBgColor)
      .BorderColor(LBdColor)
      .Thickness(Max(1.0, LCard.Thickness))
      .Radius(LRadius)
      .Elevation(LElevation)
      .Done
Else
   FBody.Background
      .Elevation(LElevation)
      .Done;

If NeoTheme.Mode = TNeoThemeMode.tmDark Then
   LShadowClr := $78000000
Else
   LShadowClr := $380F172A;

FBody.Shadow
   .Color(LShadowClr)
   .Blur(24)
   .OffsetX(0)
   .OffsetY(10)
   .Done;

{ Garante que Título e Mensagem acompanhem a tipografia do tema (Light/Dark) }
If FContentPanel <> Nil Then
   Begin
   Var LC : TNeoCoreControl;
   For LC In FContentPanel.ChildrenList Do
      Begin
      If LC Is TNeoText Then
         Begin
         If SameText(LC.TagString, 'TITLE') Then
            TNeoText(LC).PropTextSettings.ApplyThemeFont(LDialogs.TitleFont)
         Else If SameText(LC.TagString, 'MESSAGE') Then
            TNeoText(LC).PropTextSettings.ApplyThemeFont(LDialogs.MessageFont);
         End;
      End;
   End;
End;

Procedure TNeoDialogMessageFrame.ApplyTheme;
Begin
Inherited ApplyTheme;
ApplyDialogTheme;
End;

Procedure TNeoDialogMessageFrame.OverlayClick(Sender : TObject);
Begin
If FCancelable Then CloseDialog;
End;

Procedure TNeoDialogMessageFrame.CloseDialog;
Begin
Hide;
End;

Procedure TNeoDialogMessageFrame.DoActivate;
Begin
Inherited;
FIsShowing := True;
SetLength(FAnimIds, 0);

ApplyDialogTheme;
FBody
   .Opacity(0)
   .Width(Min(380, PropWidth * 0.86));
FContentPanel.Realign;
FButtonStack.BringToFront;
FBody.DoAlign;
Realign;

PropOpacity := 0;
FAnimIds := FAnimIds + [TNeoAnimator.Setup
   .StartFrom(0)
   .FinishAt(0.999)
   .Duration(0.5)
   .AniType.EaseOut
   .Interpolation.Quartic
   .AnimateFloat(Procedure(aIdx: Integer; aV: Single)
      Begin
      SetPropOpacity(aV);
      End)
   .Start];

FAnimIds := FAnimIds + [TNeoAnimator.Setup
   .StartFrom(0)
   .FinishAt(1)
   .Duration(0.8)
   .AniType.EaseOut
   .Interpolation.Back
   .AnimateFloat(Procedure(aIdx: Integer; aV: Single)
      Begin
      FBody.Opacity(aV);
      End)
   .OnFinish(Procedure
      Begin
      If TNeoCoreControl.ActiveRender <> Nil Then
         TNeoCoreControl.ActiveRender.NeedRebuildList;
      End)
   .Start];
End;

Procedure TNeoDialogMessageFrame.Hide;
Var
   I : Integer;
Begin
If Not FIsShowing Then Exit;
FIsShowing := False;

For I := Low(FAnimIds) To High(FAnimIds) Do
   TNeoAnimator.CancelAnimation(FAnimIds[I]);
SetLength(FAnimIds, 0);

TNeoAnimator.Setup
   .StartFrom(0.999)
   .FinishAt(0)
   .Duration(0.2)
   .AniType.EaseIn
   .Interpolation.Quartic
   .OnFinish(Procedure
      Begin
      Inherited Hide;
      If TNeoCoreControl.ActiveRender <> Nil Then
         TNeoCoreControl.ActiveRender.NeedRebuildList;
      End)
   .AnimateFloat(Procedure(aIdx: Integer; aV: Single)
      Begin
      SetPropOpacity(aV);
      FBody.Opacity(aV);
      End)
   .Start;
End;

{ TNeoDialogMessageBuilder }

Constructor TNeoDialogMessageBuilder.Create;
Begin
Inherited Create;
FIsEditing := False;
EnsureFrame;
End;

Constructor TNeoDialogMessageBuilder.Create(const aName : String);
Var
   LFrame : INeoFrame;
Begin
Inherited Create;
FName := aName;
LFrame := TNeoFrameManager.Current.Frame(aName);
If Assigned(LFrame) And (LFrame Is TNeoDialogMessageFrame) Then
   Begin
   FFrame := TNeoDialogMessageFrame(LFrame);
   FIsEditing := True;
   End
Else
   Begin
   EnsureFrame;
   FFrame.Name(aName);
   End;
End;

Procedure TNeoDialogMessageBuilder.EnsureFrame;
Begin
If FFrame = Nil Then
   Begin
   FFrame := TNeoDialogMessageFrame.Create;
   If FName <> '' Then FFrame.Name(FName);
   End;
End;

Function TNeoDialogMessageBuilder.FindSegment(const aTag : String) : TNeoCoreControl;
Var
   LCtrl : TNeoCoreControl;
Begin
Result := Nil;
If (FFrame = Nil) Or (FFrame.ContentPanel = Nil) Then Exit;
For LCtrl In FFrame.ContentPanel.ChildrenList Do
   Begin
   If LCtrl.TagString = aTag Then
      Exit(LCtrl);
   End;
End;

Procedure TNeoDialogMessageBuilder.AppendToContent(const aWidget : TNeoCoreControl);
Begin
If (aWidget = Nil) Or (FFrame = Nil) Or (FFrame.ContentPanel = Nil) Then Exit;
If aWidget.PropAlign = TNeoAlign.None Then
   aWidget.Align.Top;
FFrame.ContentPanel.Child(aWidget);
End;

Function TNeoDialogMessageBuilder.Name(const aValue : String) : TNeoDialogMessageBuilder;
Begin
FName := aValue;
FFrame.Name(aValue);
Result := Self;
End;

Function TNeoDialogMessageBuilder.Cancelable(const aValue : Boolean) : TNeoDialogMessageBuilder;
Begin
FFrame.Cancelable := aValue;
Result := Self;
End;

Function TNeoDialogMessageBuilder.Persistent(const aValue : Boolean) : TNeoDialogMessageBuilder;
Begin
FFrame.Persistent := aValue;
Result := Self;
End;

Function TNeoDialogMessageBuilder.FreeOnHide(const aValue: Boolean): TNeoDialogMessageBuilder;
Begin
FFrame.FreeOnHide(aValue);
Result := Self;
End;

Function TNeoDialogMessageBuilder.Background : TNeoDialogBackgroundBuilder;
Begin
Result := TNeoDialogBackgroundBuilder.Create(Self, FFrame.Body);
End;

Function TNeoDialogMessageBuilder.Icon : TNeoIconDefBuilder<TNeoDialogMessageBuilder>;
Var
   LIcon : TNeoCoreIcon;
Begin
LIcon := TNeoCoreIcon(FindSegment('ICON'));
If LIcon = Nil Then
   Begin
   LIcon := TNeoCoreIcon.Create;
   LIcon
      .TagString('ICON')
      .Size(48, 48)
      .Margins(16, 16, 16, 0)
      .Name('Icon');
   AppendToContent(LIcon);
   End;
LIcon.PropIcon.Color(TAlphaColors.Dodgerblue).Done;
Result := TNeoIconDefBuilder<TNeoDialogMessageBuilder>.Create(Self, LIcon.PropIcon);
End;

Function TNeoDialogMessageBuilder.Wait : TNeoDialogWaitBuilder;
Var
   LWait : TNeoWaitWidget;
Begin
LWait := TNeoWaitWidget(FindSegment('WAIT'));
If LWait = Nil Then
   Begin
   LWait := TNeoWaitWidget.Create;
   LWait
      .TagString('WAIT')
      .Margins(16, 16, 16, 0)
      .Name('Wait');
   AppendToContent(LWait);
   End;
Result := TNeoDialogWaitBuilder.Create(Self, LWait);
End;

Function TNeoDialogMessageBuilder.Title : TNeoTextDefBuilder<TNeoDialogMessageBuilder>;
Var
   LText : TNeoText;
Begin
LText := TNeoText(FindSegment('TITLE'));
If LText = Nil Then
   Begin
   LText := TNeoText.Create;
   LText.Role.Primary;
   LText.Text
      .Font.Weight.Bold.Size(20).Done
      .Align.HorizontalCenter
      .Done
      .AutoHeight
      .TagString('TITLE')
      .Margins(16, 16, 16, 0)
      .Name('Title');
   LText.PropTextSettings.ApplyThemeFont(NeoTheme.Dialogs.TitleFont);
   AppendToContent(LText);
   End;
Result := TNeoTextDefBuilder<TNeoDialogMessageBuilder>.Create(Self, LText.PropTextSettings);
End;

Function TNeoDialogMessageBuilder.Message : TNeoTextDefBuilder<TNeoDialogMessageBuilder>;
Var
   LText : TNeoText;
Begin
LText := TNeoText(FindSegment('MESSAGE'));
If LText = Nil Then
   Begin
   LText := TNeoText.Create;
   LText.Role.Primary;
   LText.Text
      .Font.Size(15).Done
      .Align.HorizontalCenter
      .WordWrap(True)
      .Done
      .AutoHeight
      .TagString('MESSAGE')
      .Margins(16, 16, 16, 0)
      .Name('Message');
   LText.PropTextSettings.ApplyThemeFont(NeoTheme.Dialogs.MessageFont);
   AppendToContent(LText);
   End;
Result := TNeoTextDefBuilder<TNeoDialogMessageBuilder>.Create(Self, LText.PropTextSettings);
End;

Function TNeoDialogMessageBuilder.Content : TNeoDialogMessageContentBuilder;
Begin
Result := TNeoDialogMessageContentBuilder.Create(Self);
End;

Function TNeoDialogMessageBuilder.AddButton : TNeoDialogMessageButtonBuilder;
Begin
Result := TNeoDialogMessageButtonBuilder.Create(Self, FFrame);
End;

Procedure TNeoDialogMessageBuilder.Show;
Begin
If Assigned(FFrame) Then
   TNeoFrameManager.Current.Show(FFrame);
End;

Procedure TNeoDialogMessageBuilder.Hide;
Begin
FFrame.Hide;
End;

Function TNeoDialogMessageBuilder.Done : TNeoDialogMessageBuilder;
Begin
Result := Self;
End;

{ TNeoDialogMessageContentBuilder }

Constructor TNeoDialogMessageContentBuilder.Create(aParent : TNeoDialogMessageBuilder);
Begin
Inherited Create;
FParent := aParent;
End;

Function TNeoDialogMessageContentBuilder.Child(const aWidget : TNeoCoreControl) : TNeoDialogMessageContentBuilder;
Begin
FParent.AppendToContent(aWidget);
Result := Self;
End;

Function TNeoDialogMessageContentBuilder.Children(const aWidgets : array of TNeoCoreControl) : TNeoDialogMessageContentBuilder;
Var
   LWidget : TNeoCoreControl;
Begin
For LWidget In aWidgets Do
   FParent.AppendToContent(LWidget);
Result := Self;
End;

Function TNeoDialogMessageContentBuilder.Done : TNeoDialogMessageBuilder;
Begin
Result := FParent;
Free;
End;

{ TNeoDialogWaitBuilder }

Constructor TNeoDialogWaitBuilder.Create(aParent : TNeoDialogMessageBuilder; aWait : TNeoWaitWidget);
Begin
Inherited Create;
FParent := aParent;
FWait   := aWait;
FWait.Size(64, 64);
End;

Function TNeoDialogWaitBuilder.WaitType : TNeoWaitTypePicker<TNeoDialogWaitBuilder>;
Begin
Result := TNeoWaitTypePicker<TNeoDialogWaitBuilder>.Create(
   Procedure(aValue : TNeoWaitType)
   Begin
   FWait.PropWaitType := aValue;
   End, Self);
End;

Function TNeoDialogWaitBuilder.WaitColor(const aValue : TAlphaColor) : TNeoDialogWaitBuilder;
Begin
FWait.WaitColor(aValue);
Result := Self;
End;

Function TNeoDialogWaitBuilder.Done : TNeoDialogMessageBuilder;
Begin
Result := FParent;
Free;
End;

{ TNeoDialogMessageButtonBuilder }

Constructor TNeoDialogMessageButtonBuilder.Create(aParent : TNeoDialogMessageBuilder; aFrame : TNeoDialogMessageFrame);
Var
   LFrame : TNeoDialogMessageFrame;
Begin
Inherited Create;
FParentBuilder := aParent;
FFrame         := aFrame;
FButton        := TNeoIconTextButton.Create;
FButton
   .Role.Primary
   .Align.None
   .Height(44)
   .Width(120)
   .Name('_MessageButton');

FFrame.ButtonStack.Child(FButton);

LFrame := aFrame;
TNeoClickableWidget(FButton).OnClick(
   TProc<TObject>(
      Procedure(Sender : TObject)
      Begin
      LFrame.CloseDialog;
      End));
End;

Function TNeoDialogMessageButtonBuilder.Button : TNeoIconTextButton;
Begin
Result := FButton;
End;

Function TNeoDialogMessageButtonBuilder.Accent(const aValue : Boolean = True) : TNeoDialogMessageButtonBuilder;
Begin
FButton.Accent(aValue);
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.Caption(const aValue: String): TNeoDialogMessageButtonBuilder;
Begin
FButton.Caption(aValue);
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.Caption(const aLang : TNeoLang; const aValue : String) : TNeoDialogMessageButtonBuilder;
Begin
FButton.Caption(aLang, aValue);
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.Caption(const aItems : Array Of TNeoLangText) : TNeoDialogMessageButtonBuilder;
Begin
FButton.Caption(aItems);
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.Bg(const aValue: TAlphaColor): TNeoDialogMessageButtonBuilder;
Begin
FButton.Bg(aValue);
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.IconName(const aValue: String): TNeoDialogMessageButtonBuilder;
Begin
FButton.IconName(aValue);
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.Width(const aValue: Single): TNeoDialogMessageButtonBuilder;
Begin
FButton.Width(aValue);
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.OnClick(const aEvent : TNotifyEvent) : TNeoDialogMessageButtonBuilder;
Var
   LFrame : TNeoDialogMessageFrame;
Begin
LFrame := FFrame;
TNeoClickableWidget(FButton).OnClick(
   TProc<TObject>(
      Procedure(Sender : TObject)
      Begin
      LFrame.CloseDialog;
      If Assigned(aEvent) Then aEvent(Sender);
      End));
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.OnClick(const aProc : TProc<TObject>) : TNeoDialogMessageButtonBuilder;
Var
   LFrame : TNeoDialogMessageFrame;
Begin
LFrame := FFrame;
TNeoClickableWidget(FButton).OnClick(
   TProc<TObject>(
      Procedure(Sender : TObject)
      Begin
      LFrame.CloseDialog;
      If Assigned(aProc) Then aProc(Sender);
      End));
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.CloseDialogOnClick(const aValue : Boolean) : TNeoDialogMessageButtonBuilder;
Var
   LFrame : TNeoDialogMessageFrame;
Begin
If Not aValue Then
   TNeoClickableWidget(FButton).OnClick(TProc<TObject>(Nil))
Else
   Begin
   LFrame := FFrame;
   TNeoClickableWidget(FButton).OnClick(
      TProc<TObject>(
         Procedure(Sender : TObject)
         Begin
         LFrame.CloseDialog;
         End));
   End;
Result := Self;
End;

Function TNeoDialogMessageButtonBuilder.Done : TNeoDialogMessageBuilder;
Begin
Result := FParentBuilder;
Free;
End;

{ TNeoDialogBackgroundBuilder }

Constructor TNeoDialogBackgroundBuilder.Create(aParent : TNeoDialogMessageBuilder; aBody : TNeoWidget);
Begin
Inherited Create;
FParent  := aParent;
FBuilder := TNeoBackgroundBuilder<TNeoWidget>.Create(aBody);
End;

Destructor TNeoDialogBackgroundBuilder.Destroy;
Begin
FBuilder.Free;
Inherited;
End;

Function TNeoDialogBackgroundBuilder.Color(aV : TAlphaColor) : TNeoDialogBackgroundBuilder;
Begin
If (FParent <> Nil) And (FParent.FFrame <> Nil) Then
   FParent.FFrame.CustomBg := True;
FBuilder.Color(aV);
Result := Self;
End;

Function TNeoDialogBackgroundBuilder.Radius(aV : Single) : TNeoDialogBackgroundBuilder;
Begin
FBuilder.Radius(aV);
Result := Self;
End;

Function TNeoDialogBackgroundBuilder.Radius(aTL, aTR, aBR, aBL : Single) : TNeoDialogBackgroundBuilder;
Begin
FBuilder.Radius(aTL, aTR, aBR, aBL);
Result := Self;
End;

Function TNeoDialogBackgroundBuilder.Done : TNeoDialogMessageBuilder;
Begin
Result := FParent;
Free;
End;

end.
