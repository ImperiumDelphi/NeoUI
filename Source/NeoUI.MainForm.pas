Unit NeoUI.MainForm;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Rtti,
   System.Threading,
   System.UITypes,
   FMX.Types,
   FMX.Controls,
   FMX.Forms,
   NeoUI.Form,
   NeoUI.FrameManager,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreIcon,
   NeoUI.CoreImage,
   NeoUI.CoreText,
   NeoUI.FrameBase,
   NeoUI.TitleBar,
   NeoUI.Theme,
   NeoUI.I18n,
   NeoUI.PubSub,
   NeoUI.Push,
   NeoUI.CoreIDE;

Type
   TNeoMainForm = Class;

   TNeoMainFormFrames = Class(TPersistent)
   Private
      [Weak] FOwner : TNeoMainForm;
      FSplash       : String;
      FLogin        : String;
      FMain         : String;
      Procedure SetSplash(Const aValue : String);
      Procedure SetLogin (Const aValue : String);
      Procedure SetMain  (Const aValue : String);
   Protected
      Function GetOwner : TPersistent; Override;
   Public
      Constructor Create(aOwner : TNeoMainForm);
   Published
      Property Splash : String Read FSplash Write SetSplash;
      Property Login  : String Read FLogin  Write SetLogin;
      Property Main   : String Read FMain   Write SetMain;
   End;

   TNeoMobileForm = Class(TPersistent)
   Private
      FOwner                      : TNeoMainForm;
      Function  GetStatusBarColor : TAlphaColor;
      Function  GetNaviBarColor   : TAlphaColor;
      Function  GetKeepScreenOn   : Boolean;
      Procedure SetStatusBarColor (const aValue : TAlphaColor);
      Procedure SetNaviBarColor   (const aValue : TAlphaColor);
      Procedure SetKeepScreenOn   (const aValue : Boolean);
   Protected
      Function GetOwner : TPersistent; Override;
   Public
      Constructor Create (aOwner : TNeoMainForm);
   Published
      Property StatusBarColor : TAlphaColor Read GetStatusBarColor Write SetStatusBarColor;
      Property NaviBarColor   : TAlphaColor Read GetNaviBarColor   Write SetNaviBarColor;
      Property KeepScreenOn   : Boolean     Read GetKeepScreenOn   Write SetKeepScreenOn;
   End;

   TNeoAppLanguageSettings = Class(TPersistent)
   Private
      [Weak] FOwner     : TNeoMainForm;
      FDefaultLanguage  : String;
      FFallbackLanguage : String;
      FAutoDetectDevice : Boolean;
      Procedure SetDefaultLanguage(Const aValue : String);
      Procedure SetFallbackLanguage(Const aValue : String);
      Procedure SetAutoDetectDevice(Const aValue : Boolean);
   Protected
      Function GetOwner : TPersistent; Override;
   Public
      Constructor Create(aOwner : TNeoMainForm);
      Procedure   Apply;
   Published
      Property DefaultLanguage  : String  Read FDefaultLanguage  Write SetDefaultLanguage;
      Property FallbackLanguage : String  Read FFallbackLanguage Write SetFallbackLanguage;
      Property AutoDetectDevice : Boolean Read FAutoDetectDevice Write SetAutoDetectDevice Default False;
   End;

   TNeoMainForm = Class(TNeoCustomForm)
   Private
      FTitleBar                  : TNeoTitleBar;
      FAppTitleSettings          : TNeoTitleBarSettings;
      FFrames                    : TNeoMainFormFrames;
      FAppForm                   : TNeoMobileForm;
      FAppTheme                  : TNeoAppThemeSettings;
      FAppLanguage               : TNeoAppLanguageSettings;
      FAppPush                   : TNeoPushSettings;
      FPush                      : TNeoPushManager;
      FAppIcons                  : TNeoCollectionIcons;
      FAppImages                 : TNeoCollectionImages;
      FOnTitleBarButtonClick     : TNeoTitleBarButtonEvent;
      FOnTitleBarButtonLongClick : TNeoTitleBarButtonEvent;
      FOnPushToken               : TNeoPushTokenEvent;
      FOnPushReceive             : TNeoPushMessageEvent;
      FOnPushClick               : TNeoPushMessageEvent;
      FOnPushError               : TNeoPushErrorEvent;
      FApplicationStarted        : Boolean;
      FExitBackTick              : UInt64;
      FExitConfirmOpen           : Boolean;
      Procedure SetListIcons     (Const aValue : TNeoCollectionIcons);
      Procedure SetAppImages     (Const aValue : TNeoCollectionImages);
      Procedure OnThemeChangedHandler(aSender : TObject);
      Procedure SetAppTheme          (const aValue : TNeoAppThemeSettings);
      Procedure SetAppTitle          (const aValue : TNeoTitleBarSettings);
      Procedure SetAppPush           (const aValue : TNeoPushSettings);
      Procedure HandlePushToken      (Sender : TObject; Const aToken : String; Const aPlatform : TNeoPushPlatform);
      Procedure HandlePushReceive    (Sender : TObject; Const aMessage : TNeoPushMessage);
      Procedure HandlePushClick      (Sender : TObject; Const aMessage : TNeoPushMessage);
      Procedure HandlePushError      (Sender : TObject; Const aError : String);
      Procedure OnTitleBarSettingsChanged(aSender : TObject);
      Procedure SyncTitleBarFromCurrentFrame;
      Procedure HandleTitleBarButtonClick(const aButtonType : TNeoTitleBarButtonType; const aIndex : Integer; const aItem : TNeoTitleBarItem);
      Procedure HandleTitleBarButtonLongClick(const aButtonType : TNeoTitleBarButtonType; const aIndex : Integer; const aItem : TNeoTitleBarItem);
      Procedure StartApplication;
      Procedure ShowConfiguredStartupFrame;
      Procedure HandleAppFramesMainChanged;
      Procedure HandleAppBack;
      Procedure ExecuteExitOnRoot;
      Procedure CloseApplication;
   Protected
      Procedure InitializeInternal; Override;
      Procedure Loaded;             Override;
      Procedure DoShow;             Override;
      Procedure DoShowApplication;  Virtual;
   Public
      Constructor Create   (aOwner : TComponent);                        Override;
      Constructor CreateNew(aOwner : TComponent; Dummy : NativeInt = 0); Override;
      Destructor  Destroy;                                               Override;
      Procedure   KeyDown(Var Key : Word; Var KeyChar : WideChar; Shift : TShiftState); Override;
      Property    Push     : TNeoPushManager Read FPush;
   Published
      Property AppIcons      : TNeoCollectionIcons  Read FAppIcons         Write SetListIcons;
      Property AppImages     : TNeoCollectionImages Read FAppImages        Write SetAppImages;
      Property AppTitle      : TNeoTitleBarSettings Read FAppTitleSettings Write SetAppTitle;
      Property AppFrames     : TNeoMainFormFrames   Read FFrames           Write FFrames;
      { Alias legado / atalho — mesmo objeto que AppFrames }
      Property Frames        : TNeoMainFormFrames   Read FFrames           Write FFrames;
      Property AppForm       : TNeoMobileForm       Read FAppForm          Write FAppForm;
      Property AppTheme      : TNeoAppThemeSettings    Read FAppTheme         Write SetAppTheme;
      Property AppLanguage   : TNeoAppLanguageSettings Read FAppLanguage      Write FAppLanguage;
      Property AppPush       : TNeoPushSettings        Read FAppPush          Write SetAppPush;
      Property OnTitleBarButtonClick     : TNeoTitleBarButtonEvent Read FOnTitleBarButtonClick     Write FOnTitleBarButtonClick;
      Property OnTitleBarButtonLongClick : TNeoTitleBarButtonEvent Read FOnTitleBarButtonLongClick Write FOnTitleBarButtonLongClick;
      Property OnPushToken               : TNeoPushTokenEvent      Read FOnPushToken               Write FOnPushToken;
      Property OnPushReceive             : TNeoPushMessageEvent    Read FOnPushReceive             Write FOnPushReceive;
      Property OnPushClick               : TNeoPushMessageEvent    Read FOnPushClick               Write FOnPushClick;
      Property OnPushError               : TNeoPushErrorEvent      Read FOnPushError               Write FOnPushError;

      { Propriedades FMX Republicadas }
      Property Action;
      Property BiDiMode;
      Property Border;
      Property BorderIcons;
      Property BorderStyle;
      Property Caption;
      Property ClientHeight;
      Property ClientWidth;
      Property Cursor;
      Property Fill;
      Property Height;
      Property Left;
      Property Padding;
      Property Position;
      Property Transparency;
      Property Top;
      Property FormStyle;
      Property Visible;
      Property WindowState;
      Property Width;
      Property FormFactor;
      Property FormFamily;
      Property FullScreen;
      Property ShowFullScreenIcon;
      Property ShowHint;

      { Eventos FMX Republicados }
      Property OnActivate;
      Property OnCreate;
      Property OnClose;
      Property OnCloseQuery;
      Property OnDeactivate;
      Property OnDestroy;
      Property OnKeyDown;
      Property OnKeyUp;
      Property OnMouseDown;
      Property OnMouseMove;
      Property OnMouseUp;
      Property OnMouseWheel;
      Property OnResize;
      Property OnShow;
      Property OnHide;
      Property OnFocusChanged;
      Property OnVirtualKeyboardShown;
      Property OnVirtualKeyboardHidden;
      Property Touch;
      Property OnGesture;
      Property OnSaveState;
      Property OnTap;
      Property OnTouch;
   End;

Implementation

Uses
   {$IFDEF ANDROID}
   Androidapi.Helpers,
   {$ENDIF}
   NeoUI.SplashFrame,
   NeoUI.Dialogs,
   NeoUI.Widget,
   NeoUI.Text;

{ TNeoMainForm }

Constructor TNeoMainForm.Create(aOwner : TComponent);
Begin
{ Instancia antes do streaming (inherited Create) }
FAppIcons         := TNeoCollectionIcons.Create(Self);
FAppImages        := TNeoCollectionImages.Create(Self);
FTitleBar         := TNeoTitleBar        .Create;
FAppTitleSettings := TNeoTitleBarSettings.Create(Self);
FFrames           := TNeoMainFormFrames  .Create(Self);
FAppForm          := TNeoMobileForm      .Create(Self);
FAppTheme         := TNeoAppThemeSettings   .Create(Self);
FAppLanguage      := TNeoAppLanguageSettings.Create(Self);
FAppPush          := TNeoPushSettings       .Create(Self);
FPush             := TNeoPushManager     .Create(Self, FAppPush);
Inherited Create(aOwner);
End;

Constructor TNeoMainForm.CreateNew(aOwner : TComponent; Dummy : NativeInt);
Begin
{ Instancia antes do streaming (inherited CreateNew) }
FAppIcons         := TNeoCollectionIcons.Create(Self);
FAppImages        := TNeoCollectionImages.Create(Self);
FTitleBar         := TNeoTitleBar        .Create;
FAppTitleSettings := TNeoTitleBarSettings.Create(Self);
FFrames           := TNeoMainFormFrames  .Create(Self);
FAppForm          := TNeoMobileForm      .Create(Self);
FAppTheme         := TNeoAppThemeSettings   .Create(Self);
FAppLanguage      := TNeoAppLanguageSettings.Create(Self);
FAppPush          := TNeoPushSettings       .Create(Self);
FPush             := TNeoPushManager     .Create(Self, FAppPush);
Inherited CreateNew(aOwner, Dummy);
End;

Procedure TNeoMainForm.InitializeInternal;
Begin
Inherited InitializeInternal;
FAppTitleSettings.OnChanged             := OnTitleBarSettingsChanged;
FAppTheme        .OnChanged             := OnTitleBarSettingsChanged;
FPush.OnToken                           := HandlePushToken;
FPush.OnReceive                         := HandlePushReceive;
FPush.OnClick                           := HandlePushClick;
FPush.OnError                           := HandlePushError;
FTitleBar.PropName                      := 'TitleBar';
FTitleBar.Align.Top;
FTitleBar.OnButtonClick                 := HandleTitleBarButtonClick;
FTitleBar.OnButtonLongClick             := HandleTitleBarButtonLongClick;
AddChild(FTitleBar);
TNeoFrameManager.Current .MainContainer  := FContainer;
TNeoFrameManager.Current .RootFrameName  := FFrames.Main;
TNeoThemeManager.Instance.OnThemeChanged := OnThemeChangedHandler;
OnThemeChangedHandler(Self);

{ Inscrição para controle da AppBar e Navegação }
TNeoMessageBus.Current.Subscribe('App:ShowFrame', Self,
   Procedure(aMsg : INeoMessage)
   Begin
   TNeoFrameManager.Current.Show(aMsg.Payload.AsString);
   End);

TNeoMessageBus.Current.Subscribe('App:Back', Self,
   Procedure(aMsg : INeoMessage)
   Begin
   HandleAppBack;
   End);

TNeoMessageBus.Current.Subscribe('FRAME_ACTIVATED', Self,
   Procedure(aMsg : INeoMessage)
   Begin
   SyncTitleBarFromCurrentFrame;
   End);

TNeoMessageBus.Current.Subscribe('TITLEBAR_SYNC', Self,
   Procedure(aMsg : INeoMessage)
   Begin
   SyncTitleBarFromCurrentFrame;
   End);

TNeoMessageBus.Current.Subscribe('LANGUAGE_CHANGED', Self,
   Procedure(aMsg : INeoMessage)
   Begin
   SyncTitleBarFromCurrentFrame;
   InvalidateControl;
   End);

TNeoMessageBus.Current.Subscribe('APP_LOGIN_SUCCESS', Self,
   Procedure(aMsg : INeoMessage)
   Begin
   If Not FFrames.Main.IsEmpty Then
      TNeoFrameManager.Current.Show(FFrames.Main);
   End);

SyncTitleBarFromCurrentFrame;
End;

Destructor TNeoMainForm.Destroy;
Begin
TNeoMessageBus.Current.Unsubscribe('App:ShowFrame', Self);
TNeoMessageBus.Current.Unsubscribe('App:Back', Self);
TNeoMessageBus.Current.Unsubscribe('FRAME_ACTIVATED', Self);
TNeoMessageBus.Current.Unsubscribe('TITLEBAR_SYNC', Self);
TNeoMessageBus.Current.Unsubscribe('LANGUAGE_CHANGED', Self);
TNeoMessageBus.Current.Unsubscribe('APP_LOGIN_SUCCESS', Self);

If TNeoFrameManager.Current.MainContainer = FContainer Then
   Begin
   TNeoFrameManager.Current.MainContainer := Nil;
   TNeoFrameManager.Current.Clear;
   End;

TNeoThemeManager.Instance.OnThemeChanged := Nil;
If Assigned(FPush) Then
   FPush.Stop;
FreeAndNil(FPush);
FreeAndNil(FAppPush);
FreeAndNil(FFrames);
FreeAndNil(FAppTitleSettings);
FreeAndNil(FAppForm);
FreeAndNil(FAppTheme);
FreeAndNil(FAppLanguage);
FreeAndNil(FAppIcons);
FreeAndNil(FAppImages);
Inherited Destroy;
End;

Procedure TNeoMainForm.Loaded;
Var
   Li    : Integer;
   LItem : TNeoImageItem;
Begin
Inherited;
If Assigned(FAppIcons) Then
   FAppIcons.SyncToRegistry;
If Not (csDesigning In ComponentState) Then
   Begin
   If Assigned(FAppLanguage) Then
      FAppLanguage.Apply;
   TNeoFrameManager.Current.RootFrameName := FFrames.Main;
   SyncTitleBarFromCurrentFrame;
   For Li := 0 To FAppImages.Count - 1 Do
      Begin
      LItem := FAppImages.Items[Li];
      NeoImages.AddImageFromBase64(LItem.PropName, LItem.PropBase64);
      End;
   { Create+DFM: Loaded roda antes do Show. CreateNew: Loaded pode não rodar —
     StartApplication também é chamado em DoShow. }
   StartApplication;
   End;
End;

Procedure TNeoMainForm.DoShow;
Begin
Inherited;
If Not (csDesigning In ComponentState) Then
   StartApplication;
End;

Procedure TNeoMainForm.StartApplication;
Begin
If FApplicationStarted Then
   Begin
   { Reentrada (DoShow após Loaded, ou Show após mudar Main).
     Não atropela Splash/Login ainda em andamento. }
   If (FFrames <> Nil) And FFrames.Splash.IsEmpty And FFrames.Login.IsEmpty Then
      ShowConfiguredStartupFrame;
   Exit;
   End;
FApplicationStarted := True;
DoShowApplication;
End;

Procedure TNeoMainForm.ShowConfiguredStartupFrame;
Var
   LActive : INeoFrame;
Begin
If (FFrames = Nil) Or FFrames.Main.IsEmpty Then
   Exit;
If Not FFrames.Login.IsEmpty Then
   Exit; { fluxo com login — Main vem em APP_LOGIN_SUCCESS }
LActive := TNeoFrameManager.Current.ActiveFrame;
If (LActive <> Nil) And SameText(LActive.PropName, FFrames.Main) Then
   Exit;
TNeoFrameManager.Current.Show(FFrames.Main);
SyncTitleBarFromCurrentFrame;
End;

Procedure TNeoMainForm.HandleAppFramesMainChanged;
Begin
TNeoFrameManager.Current.RootFrameName := FFrames.Main;
{ Só reage se o form já passou pelo boot — senão DoShowApplication usa o valor. }
If Not FApplicationStarted Then
   Exit;
If csDesigning In ComponentState Then
   Exit;
{ Com Splash, o Main é aberto no callback de DoShowApplication. }
If (FFrames <> Nil) And (Not FFrames.Splash.IsEmpty) Then
   Exit;
ShowConfiguredStartupFrame;
End;

Procedure TNeoMainForm.DoShowApplication;
Var
   LSplashName : String;
   LSplash     : TNeoSplashFrame;
   LFrame      : INeoFrame;
Begin
If FFrames = Nil Then Exit;

LSplashName := FFrames.Splash;
LSplash     := Nil;
If Not LSplashName.IsEmpty Then
   Begin
   TNeoFrameManager.Current.Show(LSplashName);
   LFrame := TNeoFrameManager.Current.Frame(LSplashName);
   If (LFrame <> Nil) And (LFrame Is TNeoSplashFrame) Then
      LSplash := LFrame As TNeoSplashFrame;
   End;

{ A thread de boot espera o splash. A UI segue livre para a animação. }
TThread.CreateAnonymousThread(
   Procedure
   Begin
   If LSplash <> Nil Then
      LSplash.WaitUntilCanStart;
   If LSplash <> Nil Then
      TThread.Synchronize(Nil,
         Procedure
         Begin
         LSplash.NotifyCreateStart;
         End);

   { Login/Main não: o mapa nativo faz onResume no Create e liga GPS/tiles
     enquanto o parallax do login ainda está na tela. Main nasce no Show. }
   TNeoFrameManager.Current.InitializeAutoCreateFrames([FFrames.Login, FFrames.Main]);

   If LSplash <> Nil Then
      TThread.Synchronize(Nil,
         Procedure
         Begin
         LSplash.NotifyCreateEnd;
         End);
   If LSplash <> Nil Then
      LSplash.WaitUntilCanClose;

   TThread.Synchronize(Nil,
      Procedure
      Begin
      If Not LSplashName.IsEmpty Then
         TNeoFrameManager.Current.Hide(LSplashName);
      If Not FFrames.Login.IsEmpty Then
         TNeoFrameManager.Current.Show(FFrames.Login)
      Else
         ShowConfiguredStartupFrame;
      If FAppPush.Enabled And FAppPush.AutoStart Then
         FPush.Start;
      End);
   End).Start;
End;

Procedure TNeoMainForm.OnThemeChangedHandler(aSender : TObject);
Var
   LTheme : TNeoTheme;
Begin
LTheme := NeoTheme;
If Assigned(LTheme) Then
   LTheme.ApplyToForm(Self);
TNeoMessageBus.Current.Publish('THEME_CHANGED', TValue.Empty);
End;

Procedure TNeoMainForm.SetAppTheme(const aValue : TNeoAppThemeSettings);
Begin
FAppTheme.Assign(aValue);
End;

Procedure TNeoMainForm.SetAppTitle(const aValue : TNeoTitleBarSettings);
Begin
FAppTitleSettings.Assign(aValue);
End;

Procedure TNeoMainForm.SetAppPush(const aValue : TNeoPushSettings);
Begin
FAppPush.Assign(aValue);
End;

Procedure TNeoMainForm.HandlePushToken(Sender : TObject; Const aToken : String; Const aPlatform : TNeoPushPlatform);
Begin
If Assigned(FOnPushToken) Then
   FOnPushToken(Self, aToken, aPlatform);
End;

Procedure TNeoMainForm.HandlePushReceive(Sender : TObject; Const aMessage : TNeoPushMessage);
Begin
If Assigned(FOnPushReceive) Then
   FOnPushReceive(Self, aMessage);
End;

Procedure TNeoMainForm.HandlePushClick(Sender : TObject; Const aMessage : TNeoPushMessage);
Begin
If Assigned(FOnPushClick) Then
   FOnPushClick(Self, aMessage);
End;

Procedure TNeoMainForm.HandlePushError(Sender : TObject; Const aError : String);
Begin
If Assigned(FOnPushError) Then
   FOnPushError(Self, aError);
End;

Procedure TNeoMainForm.OnTitleBarSettingsChanged(aSender : TObject);
Begin
If Assigned(FTitleBar) Then
   Begin
   SyncTitleBarFromCurrentFrame;
   FTitleBar.InvalidateControl;
   InvalidateControl;
   End;
End;

Procedure TNeoMainForm.SyncTitleBarFromCurrentFrame;
Var
   LFrame     : INeoFrame;
   LSettings  : TNeoTitleBarSettings;
   LHandler   : INeoBackHandler;
   LCanGoBack : Boolean;
Begin
If Not Assigned(FTitleBar) Then Exit;
LSettings := FAppTitleSettings;
LFrame    := TNeoFrameManager.Current.ActiveFrame;
If (LFrame <> Nil) And (LFrame Is TNeoFrameBase) Then
   LSettings := TNeoFrameBase(LFrame).TitleBarSettings;
FTitleBar.Sync(LSettings);

If FAppTitleSettings.Back.AutoHideOnRoot And LSettings.Back.Visible Then
   Begin
   If TNeoFrameManager.Current.TopDialog <> Nil Then
      LCanGoBack := True
   Else If Not TNeoFrameManager.Current.IsAtRoot Then
      LCanGoBack := True
   Else If (LFrame <> Nil) And Supports(LFrame, INeoBackHandler, LHandler) Then
      LCanGoBack := LHandler.CanGoBack
   Else
      LCanGoBack := False;
   FTitleBar.SetBackVisualVisible(LCanGoBack);
   End;
End;

Procedure TNeoMainForm.KeyDown(Var Key : Word; Var KeyChar : WideChar; Shift : TShiftState);
Begin
Inherited KeyDown(Key, KeyChar, Shift);
If Key = 0 Then
   Exit;
{$IFDEF ANDROID}
If (Key = vkHardwareBack) And FAppTitleSettings.Back.HandleAndroidBack Then
   Begin
   Key := 0;
   HandleAppBack;
   End;
{$ENDIF}
{$IFDEF MSWINDOWS}
If (Key = vkEscape) And FAppTitleSettings.Back.HandleWindowsEsc Then
   Begin
   Key := 0;
   HandleAppBack;
   End;
{$ENDIF}
End;

Procedure TNeoMainForm.HandleAppBack;
Var
   LDialog  : INeoFrame;
   LFrame   : INeoFrame;
   LHandler : INeoBackHandler;
Begin
{ 1. Fecha Dialog/PopUp aberto no topo, se permitido por CancelWait }
LDialog := TNeoFrameManager.Current.TopDialog;
If LDialog <> Nil Then
   Begin
   If FAppTitleSettings.Back.CancelWait Then
      Begin
      FExitConfirmOpen := False;
      TNeoFrameManager.Current.Hide(LDialog);
      SyncTitleBarFromCurrentFrame;
      End;
   Exit;
   End;

{ 2. Delega ao frame ativo (OnBack / StepIndicator / NaviBarFrame) }
LFrame := TNeoFrameManager.Current.ActiveFrame;
If (LFrame <> Nil) And Supports(LFrame, INeoBackHandler, LHandler) Then
   Begin
   If LHandler.HandleBack Then
      Begin
      SyncTitleBarFromCurrentFrame;
      Exit;
      End;
   End;

{ 3. Desempilha o frame ativo, exceto se for o MainFrame (raiz) }
If Not TNeoFrameManager.Current.IsAtRoot Then
   Begin
   TNeoFrameManager.Current.PopFrame;
   SyncTitleBarFromCurrentFrame;
   Exit;
   End;

{ 4. Na raiz (MainFrame): nunca desempilha — aplica ExitMode }
ExecuteExitOnRoot;
End;

Procedure TNeoMainForm.ExecuteExitOnRoot;
Var
   LNow  : UInt64;
   LMsg  : String;
   LPill : TNeoText;
Begin
Case FAppTitleSettings.Back.ExitMode Of
   TNeoBackExitMode.beNone:
      Exit;

   TNeoBackExitMode.beImmediate:
      CloseApplication;

   TNeoBackExitMode.beDoubleTap:
      Begin
      LNow := TThread.GetTickCount64;
      If (FExitBackTick > 0) And ((LNow - FExitBackTick) <= 2000) Then
         Begin
         FExitBackTick := 0;
         CloseApplication;
         End
      Else
         Begin
         FExitBackTick := LNow;
         LMsg := FAppTitleSettings.Back.ExitDoubleTapMessage;
         If (Trim(LMsg) = '') Or (LMsg = 'Pressione voltar novamente para sair') Then
            LMsg := NeoLang.T('app.exit.double_tap', 'Pressione voltar novamente para sair');
         LPill := Widget.Text;
         LPill.Caption(LMsg)
            .Text.Font.Size(13).Color($FFFFFFFF).Done.Done
            .Background.Color($E61E293B).Radius(20).Done;
         LPill.PropTextSettings.PropHorzAlign := TTextAlign.Center;
         LPill.PropTextSettings.PropVertAlign := TTextAlign.Center;
         LPill.Size(280, 40);
         Dialogs.Toast.Dialog(LPill).Show;
         End;
      End;

   TNeoBackExitMode.beConfirm:
      Begin
      If FExitConfirmOpen Then
         Exit;
      FExitConfirmOpen := True;
      LMsg := FAppTitleSettings.Back.ExitConfirmMessage;
      If (Trim(LMsg) = '') Or (LMsg = 'Deseja sair do aplicativo?') Then
         LMsg := NeoLang.T('app.exit.confirm', 'Deseja sair do aplicativo?');
      Dialogs.Confirm
         .Title(NeoLang.T('app.exit.title', 'Sair'))
         .Text(LMsg)
         .OkButton(NeoLang.T('app.exit.title', 'Sair'))
         .CancelButton(NeoLang.T('dlg.cancel', 'Cancelar'))
         .OnOk(Procedure
            Begin
            FExitConfirmOpen := False;
            CloseApplication;
            End)
         .OnCancel(Procedure
            Begin
            FExitConfirmOpen := False;
            End)
         .Show;
      End;
   End;
End;

Procedure TNeoMainForm.CloseApplication;
Begin
{$IFDEF ANDROID}
TAndroidHelper.Activity.finish;
{$ELSE}
Close;
{$ENDIF}
End;

Procedure TNeoMainForm.HandleTitleBarButtonClick(const aButtonType: TNeoTitleBarButtonType; const aIndex: Integer; const aItem: TNeoTitleBarItem);
Var
   LFrame : INeoFrame;
Begin
If Assigned(FOnTitleBarButtonClick) Then
   FOnTitleBarButtonClick(aButtonType, aIndex, aItem);

LFrame := TNeoFrameManager.Current.ActiveFrame;
If (LFrame <> Nil) And (LFrame Is TNeoFrameBase) Then
   TNeoFrameBase(LFrame).NotifyTitleBarButtonClick(aButtonType, aIndex, aItem);
End;

Procedure TNeoMainForm.HandleTitleBarButtonLongClick(const aButtonType: TNeoTitleBarButtonType; const aIndex: Integer; const aItem: TNeoTitleBarItem);
Var
   LFrame : INeoFrame;
Begin
If Assigned(FOnTitleBarButtonLongClick) Then
   FOnTitleBarButtonLongClick(aButtonType, aIndex, aItem);

LFrame := TNeoFrameManager.Current.ActiveFrame;
If (LFrame <> Nil) And (LFrame Is TNeoFrameBase) Then
   TNeoFrameBase(LFrame).NotifyTitleBarButtonLongClick(aButtonType, aIndex, aItem);
End;

Procedure TNeoMainForm.SetListIcons(Const aValue : TNeoCollectionIcons);
Begin
If aValue <> Nil Then
   FAppIcons.Assign(aValue);
End;

Procedure TNeoMainForm.SetAppImages(Const aValue : TNeoCollectionImages);
Begin
If aValue <> Nil Then
   FAppImages.Assign(aValue);
End;

{ TNeoMainFormFrames }

Constructor TNeoMainFormFrames.Create(aOwner : TNeoMainForm);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoMainFormFrames.GetOwner : TPersistent;
Begin
Result := FOwner;
End;

Procedure TNeoMainFormFrames.SetSplash(Const aValue : String);
Begin
FSplash := aValue;
End;

Procedure TNeoMainFormFrames.SetLogin(Const aValue : String);
Begin
FLogin := aValue;
End;

Procedure TNeoMainFormFrames.SetMain(Const aValue : String);
Begin
If FMain = aValue Then
   Exit;
FMain := aValue;
If Assigned(FOwner) Then
   FOwner.HandleAppFramesMainChanged;
End;

{ TNeoMobileForm }

Constructor TNeoMobileForm.Create(aOwner : TNeoMainForm);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoMobileForm.GetOwner : TPersistent;
Begin
Result := FOwner;
End;

Function TNeoMobileForm.GetStatusBarColor : TAlphaColor;
Begin
Result := FOwner.StatusBarColor;
End;

Procedure TNeoMobileForm.SetStatusBarColor(const aValue : TAlphaColor);
Begin
FOwner.StatusBarColor := aValue;
End;

Function TNeoMobileForm.GetNaviBarColor : TAlphaColor;
Begin
Result := FOwner.NaviBarColor;
End;

Procedure TNeoMobileForm.SetNaviBarColor(const aValue : TAlphaColor);
Begin
FOwner.NaviBarColor := aValue;
End;

Function TNeoMobileForm.GetKeepScreenOn : Boolean;
Begin
Result := FOwner.KeepScreenOn;
End;

Procedure TNeoMobileForm.SetKeepScreenOn(const aValue : Boolean);
Begin
FOwner.KeepScreenOn := aValue;
End;

{ TNeoAppLanguageSettings }

Constructor TNeoAppLanguageSettings.Create(aOwner : TNeoMainForm);
Begin
Inherited Create;
FOwner            := aOwner;
FDefaultLanguage  := 'pt-BR';
FFallbackLanguage := 'en-US';
FAutoDetectDevice := False;
End;

Function TNeoAppLanguageSettings.GetOwner : TPersistent;
Begin
Result := FOwner;
End;

Procedure TNeoAppLanguageSettings.Apply;
Begin
If FFallbackLanguage <> '' Then
   NeoLang.SetFallback(FFallbackLanguage);
If FAutoDetectDevice Then
   NeoLang.UseDeviceLanguage
Else If FDefaultLanguage <> '' Then
   NeoLang.SetLanguage(FDefaultLanguage);
End;

Procedure TNeoAppLanguageSettings.SetDefaultLanguage(Const aValue : String);
Begin
FDefaultLanguage := Trim(aValue);
If (FOwner <> Nil) And (Not (csDesigning In FOwner.ComponentState)) And (Not FAutoDetectDevice) And (FDefaultLanguage <> '') Then
   NeoLang.SetLanguage(FDefaultLanguage);
End;

Procedure TNeoAppLanguageSettings.SetFallbackLanguage(Const aValue : String);
Begin
FFallbackLanguage := Trim(aValue);
If (FOwner <> Nil) And (Not (csDesigning In FOwner.ComponentState)) And (FFallbackLanguage <> '') Then
   NeoLang.SetFallback(FFallbackLanguage);
End;

Procedure TNeoAppLanguageSettings.SetAutoDetectDevice(Const aValue : Boolean);
Begin
FAutoDetectDevice := aValue;
If (FOwner <> Nil) And (Not (csDesigning In FOwner.ComponentState)) And FAutoDetectDevice Then
   NeoLang.UseDeviceLanguage;
End;

Initialization
RegisterFMXClasses([TNeoMainForm]);

End.
