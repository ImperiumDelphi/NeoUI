{*******************************************************************************
  NeoUI - TNeoWebView (Widget.WebView) — Navegador Web Nativo Multiplataforma
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Engines nativas (sem FMX.TWebBrowser):
   - Windows : Microsoft Edge WebView2 (ICoreWebView2 / Winapi.WebView2)
   - Android : android.webkit.WebView (JNI + TNeoNativeLayerManager + NativeHole)
   - iOS     : WKWebView (iOSapi.WebKit + TNeoNativeLayerManager + NativeHole)
   - macOS   : WKWebView (Macapi.WebKit)
   - Testes  : TNeoWebViewFakeProvider (headless)
*******************************************************************************}
Unit NeoUI.WebView;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Math,
   System.Skia,
   FMX.Types,
   FMX.Forms,
   NeoUI.Interfaces,
   NeoUI.I18n,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Theme,
   NeoUI.NativeHole,
   NeoUI.PubSub,
   NeoUI.WebView.Provider;

Type
   TNeoWebView = Class;

   { Mini-DSL: Configurações do WebView (.Settings ... .Done) }
   TNeoWebViewSettingsBuilder = Class
   Private
      FOwner : TNeoWebView;
   Public
      Constructor Create(aOwner : TNeoWebView);
      Function JavaScript           (Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function DomStorage           (Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function MediaAutoplay        (Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function ZoomControls         (Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function Zoom                 (Const aFactor : Single)        : TNeoWebViewSettingsBuilder;
      Function UserAgent            (Const aValue : String)         : TNeoWebViewSettingsBuilder;
      Function TransparentBackground(Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function PrivateMode          (Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function DevTools             (Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function ScrollEnabled        (Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function BounceEnabled        (Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function NativeDialogs        (Const aValue : Boolean = True) : TNeoWebViewSettingsBuilder;
      Function Done                                                 : TNeoWebView;
   End;

   { Mini-DSL: Política de Cache (.Cache.Default / .NoCache / .CacheElseNetwork / .CacheOnly) }
   TNeoWebViewCachePicker = Class
   Private
      FOwner : TNeoWebView;
      Function Pick(Const aMode : TNeoWebCacheMode) : TNeoWebView;
   Public
      Constructor Create(aOwner : TNeoWebView);
      Function Default          : TNeoWebView;
      Function NoCache          : TNeoWebView;
      Function CacheElseNetwork : TNeoWebView;
      Function CacheOnly        : TNeoWebView;
   End;

   { Mini-DSL: Esquema de Cores (.ColorScheme.Auto / .Light / .Dark) }
   TNeoWebViewColorSchemePicker = Class
   Private
      FOwner : TNeoWebView;
      Function Pick(Const aScheme : TNeoWebColorScheme) : TNeoWebView;
   Public
      Constructor Create(aOwner : TNeoWebView);
      Function Auto  : TNeoWebView;
      Function Light : TNeoWebView;
      Function Dark  : TNeoWebView;
   End;

   { Widget Fluente TNeoWebView }
   TNeoWebView = Class(TNeoWidget)
   Private
      FProvider             : TNeoWebViewProvider;
      FSettings             : TNeoWebSettings;
      FCallbacks            : TNeoWebViewCallbacks;
      FAttached             : Boolean;
      FShowProgressBar      : Boolean;
      FHandleBackNavigation : Boolean;
      FProgressColor        : TAlphaColor;
      FProgressHeight       : Single;
      FVisualProgress       : Single;
      FProgressAlpha        : Single;
      FProgressAnimId       : Integer;
      FProgressFadeId       : Integer;
      FPendingUrl           : String;
      FPendingHeaders       : TNeoWebHeaders;
      FPendingHtml          : String;
      FPendingBaseUrl       : String;
      FHasPendingHtml       : Boolean;
      FHasPendingUrl        : Boolean;
      FLastAbsRect          : TRectF;
      FLastScale            : Single;

      { Airspace Freeze-Snapshot (Windows HWND sob overlays/popups) }
      FAirspaceFrozen       : Boolean;
      FFrozenSnapshot       : ISkImage;
      FDrawPaint            : ISkPaint;

      Procedure EnsureProvider;
      Procedure TryAttachProvider;
      Procedure SyncProviderBounds;
      Procedure SyncProviderVisibility;
      Procedure SyncEffectiveColorScheme;
      Procedure PushCallbacksToProvider;
      Procedure CancelProgressAnimations;
      Procedure AnimateProgressTo(Const aTarget : Single; Const aFadeOutAfter : Boolean);
      Function  ResolveHostHandle : Pointer;
      Function  FindOwnerFrame : TObject;
      Procedure OnFrameActivated(aMsg : INeoMessage);
      Procedure FreezeAirspace;
      Procedure UnfreezeAirspace;
      Procedure HandleDefaultJsDialog(Const aKind : TNeoWebDialogKind;
                                      Const aMessage, aDefaultPrompt : String;
                                      Const aRespond : TProc<Boolean, String>);
      Function  GetCurrentUrl : String;
      Function  GetPageTitle : String;
      Function  GetProgress : Single;
      Function  GetIsLoading : Boolean;
      Function  GetCanGoBack : Boolean;
      Function  GetCanGoForward : Boolean;
      Procedure ApplySettingsInternal;
   Protected
      Procedure Resize; Override;
      Procedure RenderViewChanged(Const aInView : Boolean); Override;
      Procedure ApplyThemeColors; Override;
      Function  NeedsNativeBackgroundHole : Boolean; Override;
      Function  GetNativeHoleCorners : TNeoNativeHoleCorners; Override;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Mini-DSLs Fluentes }
      Function Role        : TNeoRoleBuilder<TNeoWebView>; Overload;
      Function Settings    : TNeoWebViewSettingsBuilder;
      Function Cache       : TNeoWebViewCachePicker;
      Function ColorScheme : TNeoWebViewColorSchemePicker;

      { Navegação }
      Function Url(Const aUrl : String) : TNeoWebView;
      Function LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders = Nil) : TNeoWebView;
      Function LoadHtml(Const aHtml : String; Const aBaseUrl : String = '') : TNeoWebView;
      Function LoadFile(Const aFilePath : String) : TNeoWebView;
      Function GoBack : TNeoWebView;
      Function GoForward : TNeoWebView;
      Function Reload : TNeoWebView;
      Function Stop : TNeoWebView;

      { JavaScript & Bridge }
      Function EvalJS(Const aScript : String; Const aCallback : TProc<String> = Nil) : TNeoWebView;
      Function InjectScriptOnStart(Const aScript : String) : TNeoWebView;

      { Segurança & Cookies & Cache }
      Function AllowedDomains(Const aDomains : Array Of String) : TNeoWebView;
      Function BlockedSchemes(Const aSchemes : Array Of String) : TNeoWebView;
      Function SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie) : TNeoWebView;
      Function GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>) : TNeoWebView;
      Function ClearCookies : TNeoWebView;
      Function ClearCache : TNeoWebView;
      Function ClearStorage : TNeoWebView;

      { UX, Captura, Impressão & DevTools }
      Function ShowProgressBar(Const aValue : Boolean = True; Const aHeight : Single = 3.0) : TNeoWebView;
      Function NativeDialogs(Const aValue : Boolean = True) : TNeoWebView;
      Function HandleBackNavigation(Const aValue : Boolean = True) : TNeoWebView;
      Function CaptureScreenshot(Const aCallback : TProc<ISkImage>) : TNeoWebView;
      Function PrintToPdf(Const aFilePath : String; Const aCallback : TProc<Boolean> = Nil) : TNeoWebView;
      Function OpenDevTools : TNeoWebView;
      Function TryHandleBack : Boolean;

      { Eventos Fluentes }
      Function OnNavigationStart(Const aProc : TNeoWebNavStartProc)    : TNeoWebView;
      Function OnLoadStart      (Const aProc : TNeoWebUrlProc)         : TNeoWebView;
      Function OnLoadFinish     (Const aProc : TNeoWebUrlProc)         : TNeoWebView;
      Function OnProgress       (Const aProc : TNeoWebProgressProc)    : TNeoWebView;
      Function OnTitleChanged   (Const aProc : TNeoWebTitleProc)       : TNeoWebView;
      Function OnUrlChanged     (Const aProc : TNeoWebUrlProc)         : TNeoWebView;
      Function OnNewWindow      (Const aProc : TNeoWebUrlProc)         : TNeoWebView;
      Function OnJsMessage      (Const aProc : TNeoWebJsMessageProc)   : TNeoWebView;
      Function OnLoadError      (Const aProc : TNeoWebErrorProc)       : TNeoWebView;
      Function OnDownload       (Const aProc : TNeoWebDownloadProc)    : TNeoWebView;
      Function OnConsoleMessage (Const aProc : TNeoWebConsoleProc)     : TNeoWebView;
      Function OnPermission     (Const aProc : TNeoWebPermissionProc)  : TNeoWebView;
      Function OnSslError       (Const aProc : TNeoWebSslErrorProc)    : TNeoWebView;
      Function OnJsDialog       (Const aProc : TNeoWebJsDialogProc)    : TNeoWebView;
      Function OnFileChooser    (Const aProc : TNeoWebFileChooserProc) : TNeoWebView;

      { Estado Somente Leitura }
      Property Provider     : TNeoWebViewProvider Read FProvider;
      Property CurrentUrl   : String  Read GetCurrentUrl;
      Property PageTitle    : String  Read GetPageTitle;
      Property Progress     : Single  Read GetProgress;
      Property IsLoading    : Boolean Read GetIsLoading;
      Property CanGoBack    : Boolean Read GetCanGoBack;
      Property CanGoForward : Boolean Read GetCanGoForward;
      Property PropSettings : TNeoWebSettings Read FSettings;
   End;

Implementation

Uses
   {$IFDEF MSWINDOWS}
   FMX.Platform.Win,
   NeoUI.WebView.Windows,
   {$ENDIF}
   {$IFDEF ANDROID}
   NeoUI.WebView.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.WebView.iOS,
   {$ENDIF}
   {$IFDEF MACOS}
   {$IFNDEF IOS}
   NeoUI.WebView.macOS,
   {$ENDIF}
   {$ENDIF}
   NeoUI.WebView.Fake,
   NeoUI.Ani,
   NeoUI.FrameBase,
   NeoUI.FrameManager,
   NeoUI.Dialogs,
   NeoUI.Dialogs.Default,
   NeoUI.Dialogs.PopUp,
   NeoUI.Text,
   NeoUI.Edit,
   NeoUI.Buttons;

{ TNeoWebViewSettingsBuilder }

Constructor TNeoWebViewSettingsBuilder.Create(aOwner : TNeoWebView);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoWebViewSettingsBuilder.JavaScript(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.JavaScriptEnabled := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.DomStorage(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.DomStorageEnabled := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.MediaAutoplay(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.MediaAutoplay := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.ZoomControls(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.ZoomControls := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.Zoom(Const aFactor : Single) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.ZoomFactor := EnsureRange(aFactor, 0.25, 5.0);
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.UserAgent(Const aValue : String) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.UserAgent := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.TransparentBackground(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.TransparentBackground := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.PrivateMode(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.PrivateMode := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.DevTools(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.DevToolsEnabled := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.ScrollEnabled(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.ScrollEnabled := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.BounceEnabled(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.BounceEnabled := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.NativeDialogs(Const aValue : Boolean) : TNeoWebViewSettingsBuilder;
Begin
FOwner.FSettings.NativeDialogs := aValue;
Result := Self;
End;

Function TNeoWebViewSettingsBuilder.Done : TNeoWebView;
Begin
FOwner.ApplySettingsInternal;
Result := FOwner;
Free;
End;

{ TNeoWebViewCachePicker }

Constructor TNeoWebViewCachePicker.Create(aOwner : TNeoWebView);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoWebViewCachePicker.Pick(Const aMode : TNeoWebCacheMode) : TNeoWebView;
Begin
FOwner.FSettings.CacheMode := aMode;
FOwner.ApplySettingsInternal;
Result := FOwner;
Free;
End;

Function TNeoWebViewCachePicker.Default : TNeoWebView;
Begin
Result := Pick(TNeoWebCacheMode.wcmDefault);
End;

Function TNeoWebViewCachePicker.NoCache : TNeoWebView;
Begin
Result := Pick(TNeoWebCacheMode.wcmNoCache);
End;

Function TNeoWebViewCachePicker.CacheElseNetwork : TNeoWebView;
Begin
Result := Pick(TNeoWebCacheMode.wcmCacheElseNetwork);
End;

Function TNeoWebViewCachePicker.CacheOnly : TNeoWebView;
Begin
Result := Pick(TNeoWebCacheMode.wcmCacheOnly);
End;

{ TNeoWebViewColorSchemePicker }

Constructor TNeoWebViewColorSchemePicker.Create(aOwner : TNeoWebView);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoWebViewColorSchemePicker.Pick(Const aScheme : TNeoWebColorScheme) : TNeoWebView;
Begin
FOwner.FSettings.ColorScheme := aScheme;
FOwner.SyncEffectiveColorScheme;
Result := FOwner;
Free;
End;

Function TNeoWebViewColorSchemePicker.Auto : TNeoWebView;
Begin
Result := Pick(TNeoWebColorScheme.wcsAuto);
End;

Function TNeoWebViewColorSchemePicker.Light : TNeoWebView;
Begin
Result := Pick(TNeoWebColorScheme.wcsLight);
End;

Function TNeoWebViewColorSchemePicker.Dark : TNeoWebView;
Begin
Result := Pick(TNeoWebColorScheme.wcsDark);
End;

{ TNeoWebView }

Constructor TNeoWebView.Create;
Begin
Inherited Create;
FSettings             := DefaultNeoWebSettings;
FAttached             := False;
FShowProgressBar      := True;
FHandleBackNavigation := True;
FProgressHeight       := 3.0;
FProgressColor        := $FF1E3A5F;
FVisualProgress       := 0.0;
FProgressAlpha        := 0.0;
FProgressAnimId       := 0;
FProgressFadeId       := 0;
FHasPendingUrl        := False;
FHasPendingHtml       := False;
FLastAbsRect          := TRectF.Empty;
FLastScale            := 1.0;
FAirspaceFrozen       := False;
FFrozenSnapshot       := Nil;
FDrawPaint            := TSkPaint.Create;
FDrawPaint.AntiAlias  := True;
PropWidth             := 320;
PropHeight            := 240;

EnsureProvider;
ApplyTheme;

TNeoMessageBus.Current.Subscribe('FRAME_ACTIVATED', Self, OnFrameActivated);
End;

Destructor TNeoWebView.Destroy;
Begin
CancelProgressAnimations;
TNeoMessageBus.Current.Unsubscribe(Self);
FFrozenSnapshot := Nil;
FDrawPaint := Nil;
If Assigned(FProvider) Then
   Begin
   If FAttached Then
      FProvider.DetachFromHost;
   FreeAndNil(FProvider);
   End;
Inherited Destroy;
End;

Procedure TNeoWebView.EnsureProvider;
Begin
If FProvider = Nil Then
   Begin
   FProvider := CreateNeoWebViewProvider;
   If Assigned(FProvider) Then
      Begin
      PushCallbacksToProvider;
      SyncEffectiveColorScheme;
      If FProvider Is TNeoWebViewFakeProvider Then
         Begin
         FAttached := True;
         FProvider.AttachToHost(Nil, TRectF.Create(0, 0, 800, 600), 1.0);
         End;
      End;
   End;
End;

Procedure TNeoWebView.CancelProgressAnimations;
Begin
If FProgressAnimId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FProgressAnimId);
   FProgressAnimId := 0;
   End;
If FProgressFadeId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FProgressFadeId);
   FProgressFadeId := 0;
   End;
End;

Procedure TNeoWebView.AnimateProgressTo(Const aTarget : Single; Const aFadeOutAfter : Boolean);
Var
   LFrom : Single;
   LTo   : Single;
Begin
LTo := EnsureRange(aTarget, 0.0, 1.0);
If FProgressAnimId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FProgressAnimId);
   FProgressAnimId := 0;
   End;
If FProgressFadeId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FProgressFadeId);
   FProgressFadeId := 0;
   End;
If (Not aFadeOutAfter) And (LTo <= 0.0) Then
   Begin
   FVisualProgress := 0.0;
   FProgressAlpha  := 0.0;
   InvalidateControl;
   Exit;
   End;
FProgressAlpha := 1.0;
LFrom := FVisualProgress;
If LFrom < 0.05 Then
   LFrom := 0.05;
If LTo < LFrom Then
   LFrom := LTo;
FProgressAnimId := TNeoAnimator.Setup
   .StartFrom(LFrom)
   .FinishAt(LTo)
   .Duration(0.18)
   .AniType.EaseOut
   .Interpolation.Cubic
   .AnimateFloat(Procedure(aIdx : Integer; aVal : Single)
      Begin
      FVisualProgress := aVal;
      InvalidateControl;
      End)
   .OnFinish(Procedure
      Begin
      FProgressAnimId := 0;
      FVisualProgress := LTo;
      InvalidateControl;
      If aFadeOutAfter Then
         Begin
         FProgressFadeId := TNeoAnimator.Setup
            .StartFrom(1.0)
            .FinishAt(0.0)
            .Duration(0.22)
            .AniType.EaseOut
            .Interpolation.Quadratic
            .AnimateFloat(Procedure(aIdx : Integer; aVal : Single)
               Begin
               FProgressAlpha := aVal;
               InvalidateControl;
               End)
            .OnFinish(Procedure
               Begin
               FProgressFadeId := 0;
               FProgressAlpha  := 0.0;
               FVisualProgress := 0.0;
               InvalidateControl;
               End)
            .Start;
         End;
      End)
   .Start;
End;

Procedure TNeoWebView.PushCallbacksToProvider;
Var
   LCb : TNeoWebViewCallbacks;
Begin
If FProvider = Nil Then
   Exit;
LCb := FCallbacks;

{ Encapsula OnProgress para animar a barra de progresso do NeoUI }
Var LUserProgress := FCallbacks.OnProgress;
LCb.OnProgress := Procedure(Const aProgress : Single)
   Begin
   If aProgress >= 0.999 Then
      AnimateProgressTo(1.0, True)
   Else If aProgress > FVisualProgress Then
      AnimateProgressTo(aProgress, False);
   If Assigned(LUserProgress) Then
      LUserProgress(aProgress);
   End;

Var LUserFinish := FCallbacks.OnLoadFinish;
LCb.OnLoadFinish := Procedure(Const aUrl : String)
   Begin
   AnimateProgressTo(1.0, True);
   If Assigned(LUserFinish) Then
      LUserFinish(aUrl);
   End;

Var LUserStart := FCallbacks.OnLoadStart;
LCb.OnLoadStart := Procedure(Const aUrl : String)
   Begin
   CancelProgressAnimations;
   FVisualProgress := 0.08;
   FProgressAlpha  := 1.0;
   InvalidateControl;
   If Assigned(LUserStart) Then
      LUserStart(aUrl);
   End;

{ Interceptação padrão de alert/confirm/prompt usando Dialogs nativos do NeoUI }
If (Not Assigned(LCb.OnJsDialog)) And FSettings.NativeDialogs Then
   LCb.OnJsDialog := HandleDefaultJsDialog;

FProvider.SetCallbacks(LCb);
End;

Procedure TNeoWebView.HandleDefaultJsDialog(Const aKind : TNeoWebDialogKind;
   Const aMessage, aDefaultPrompt : String; Const aRespond : TProc<Boolean, String>);
Var
   LTit    : TNeoText;
   LEdit   : TNeoEdit;
   LBtnRow : TNeoCoreControl;
   LBtnOk  : TNeoTextButton;
   LBtnCnl : TNeoTextButton;
   LReplied: Boolean;
Begin
If Not Assigned(aRespond) Then
   Exit;
Case aKind Of
   TNeoWebDialogKind.wdkAlert:
      Begin
      Dialogs.ShowMessage
         .Text(aMessage)
         .Show;
      aRespond(True, '');
      End;

   TNeoWebDialogKind.wdkConfirm:
      Begin
      LReplied := False;
      Dialogs.Confirm
         .Text(aMessage)
         .OnOk(Procedure
            Begin
            If Not LReplied Then
               Begin
               LReplied := True;
               aRespond(True, '');
               End;
            End)
         .OnCancel(Procedure
            Begin
            If Not LReplied Then
               Begin
               LReplied := True;
               aRespond(False, '');
               End;
            End)
         .Show;
      End;

   TNeoWebDialogKind.wdkPrompt:
      Begin
      LReplied := False;
      LTit := TNeoText.Create;
      LTit
         .Caption(aMessage)
         .Text.Font.Size(14).Weight.SemiBold.Done.WordWrap.Done
         .AutoHeight
         .Align.Top
         .Margins(16, 14, 16, 8);

      LEdit := TNeoEdit.Create;
      LEdit
         .Text(aDefaultPrompt)
         .Align.Top
         .Height(44)
         .Margins(16, 4, 16, 12);

      LBtnCnl := TNeoTextButton.Create;
      LBtnCnl
         .Caption(NeoLang.T('dlg.cancel'))
         .OnClick(Procedure
            Begin
            If Not LReplied Then
               Begin
               LReplied := True;
               aRespond(False, '');
               End;
            Dialogs.PopUp('PopNeoWebPrompt').Hide;
            End)
         .Role.Secondary
         .Align.Left
         .Width(110)
         .Margins(0, 0, 8, 0);

      LBtnOk := TNeoTextButton.Create;
      LBtnOk
         .Caption(NeoLang.T('dlg.ok'))
         .OnClick(Procedure
            Begin
            If Not LReplied Then
               Begin
               LReplied := True;
               aRespond(True, LEdit.Text);
               End;
            Dialogs.PopUp('PopNeoWebPrompt').Hide;
            End)
         .Role.Accent
         .Align.Client;

      LBtnRow := TNeoWidget.Create;
      LBtnRow
         .Align.Top
         .Height(40)
         .Margins(16, 0, 16, 14)
         .Children([LBtnCnl, LBtnOk]);

      Dialogs.PopUp('PopNeoWebPrompt')
         .Presentation
            .AppBar(False)
            .Radius(14)
            .ScreenMargins(24)
            .Center
            .Fade
            .DimmerFade
            .DimmerColor(NeoTheme.Colors.Overlay, 1)
            .Done
         .AutoHeight
         .Children([LTit, LEdit, LBtnRow])
         .Show;
      End;
   End;
End;

Function TNeoWebView.ResolveHostHandle : Pointer;
{$IFDEF MSWINDOWS}
Var
   LObj  : TObject;
   LForm : TCommonCustomForm;
{$ENDIF}
Begin
Result := Nil;
{$IFDEF MSWINDOWS}
If PropScene = Nil Then
   Exit;
LObj := PropScene.GetObject;
If (LObj <> Nil) And (LObj Is TCommonCustomForm) Then
   Begin
   LForm := TCommonCustomForm(LObj);
   If LForm.Handle <> Nil Then
      Result := Pointer(WindowHandleToPlatform(LForm.Handle).Wnd);
   End;
{$ELSE}
Result := Pointer(Self);
{$ENDIF}
End;

Function TNeoWebView.FindOwnerFrame : TObject;
Var
   LCur : TNeoCoreControl;
Begin
Result := Nil;
LCur := Self;
While LCur <> Nil Do
   Begin
   If LCur Is TNeoFrameBase Then
      Exit(LCur);
   If LCur.Parent Is TNeoCoreControl Then
      LCur := TNeoCoreControl(LCur.Parent)
   Else
      LCur := Nil;
   End;
End;

Procedure TNeoWebView.OnFrameActivated(aMsg : INeoMessage);
Var
   LActive : INeoFrame;
   LOwner  : TObject;
   LTopObj : TObject;
Begin
If (FProvider = Nil) Or (Not FProvider.NeedsAirspaceFreeze) Then
   Exit;
If Not FInRenderView Then
   Exit;
LOwner := FindOwnerFrame;
If LOwner = Nil Then
   Exit;

LActive := TNeoFrameManager.Current.ActiveFrame;
If LActive = Nil Then
   Exit;
LTopObj := TObject(LActive);

If (LTopObj <> LOwner) And (Not FAirspaceFrozen) Then
   FreezeAirspace
Else If (LTopObj = LOwner) And FAirspaceFrozen Then
   UnfreezeAirspace;
End;

Procedure TNeoWebView.FreezeAirspace;
Begin
If FAirspaceFrozen Or (FProvider = Nil) Or (Not FAttached) Then
   Exit;
FAirspaceFrozen := True;
FProvider.CaptureScreenshot(
   Procedure(aImg : ISkImage)
   Begin
   If FAirspaceFrozen Then
      Begin
      FFrozenSnapshot := aImg;
      FProvider.SetVisible(False);
      InvalidateControl;
      End;
   End);
End;

Procedure TNeoWebView.UnfreezeAirspace;
Begin
If Not FAirspaceFrozen Then
   Exit;
FAirspaceFrozen := False;
FFrozenSnapshot := Nil;
SyncProviderVisibility;
InvalidateControl;
End;

Procedure TNeoWebView.TryAttachProvider;
Var
   LHost  : Pointer;
   LAbs   : TRectF;
   LScale : Single;
Begin
If FAttached Or (FProvider = Nil) Then
   Exit;
If (PropScene = Nil) Or (PropWidth <= 0) Or (PropHeight <= 0) Then
   Exit;
LHost := ResolveHostHandle;
If LHost = Nil Then
   Exit;

LScale := PropScene.GetSceneScale;
If LScale <= 0 Then
   LScale := 1.0;
LAbs         := AbsoluteRect;
FLastAbsRect := LAbs;
FLastScale   := LScale;
FAttached    := True;

FProvider.AttachToHost(LHost, LAbs, LScale);
SyncEffectiveColorScheme;
SyncProviderVisibility;

If FHasPendingHtml Then
   Begin
   FHasPendingHtml := False;
   FProvider.LoadHtml(FPendingHtml, FPendingBaseUrl);
   End
Else If FHasPendingUrl Then
   Begin
   FHasPendingUrl := False;
   FProvider.LoadUrl(FPendingUrl, FPendingHeaders);
   End;
End;

Procedure TNeoWebView.SyncProviderBounds;
Var
   LAbs   : TRectF;
   LScale : Single;
Begin
If (FProvider = Nil) Or (PropScene = Nil) Then
   Exit;
If Not FAttached Then
   Begin
   TryAttachProvider;
   Exit;
   End;
LScale := PropScene.GetSceneScale;
If LScale <= 0 Then
   LScale := 1.0;
LAbs := AbsoluteRect;
If (Not SameValue(LAbs.Left, FLastAbsRect.Left, 0.5)) Or
   (Not SameValue(LAbs.Top, FLastAbsRect.Top, 0.5)) Or
   (Not SameValue(LAbs.Width, FLastAbsRect.Width, 0.5)) Or
   (Not SameValue(LAbs.Height, FLastAbsRect.Height, 0.5)) Or
   (Not SameValue(LScale, FLastScale, 0.01)) Then
   Begin
   FLastAbsRect := LAbs;
   FLastScale   := LScale;
   FProvider.UpdateBounds(LAbs, LScale);
   End;
End;

Procedure TNeoWebView.SyncProviderVisibility;
Var
   LShow : Boolean;
Begin
If (FProvider = Nil) Or (Not FAttached) Then
   Exit;
LShow := FInRenderView And PropVisible And (Not FAirspaceFrozen);
FProvider.SetVisible(LShow);
End;

Procedure TNeoWebView.SyncEffectiveColorScheme;
Var
   LEff : TNeoWebSettings;
Begin
If FProvider = Nil Then
   Exit;
LEff := FSettings;
If LEff.ColorScheme = TNeoWebColorScheme.wcsAuto Then
   Begin
   If NeoTheme.Mode = TNeoThemeMode.tmDark Then
      LEff.ColorScheme := TNeoWebColorScheme.wcsDark
   Else
      LEff.ColorScheme := TNeoWebColorScheme.wcsLight;
   End;
FProvider.ApplySettings(LEff);
End;

Procedure TNeoWebView.ApplySettingsInternal;
Begin
PushCallbacksToProvider;
SyncEffectiveColorScheme;
End;

Procedure TNeoWebView.Resize;
Begin
Inherited Resize;
SyncProviderBounds;
End;

Procedure TNeoWebView.RenderViewChanged(Const aInView : Boolean);
Begin
Inherited RenderViewChanged(aInView);
If aInView Then
   Begin
   TryAttachProvider;
   SyncProviderBounds;
   SyncProviderVisibility;
   If Assigned(FProvider) And FAttached Then
      FProvider.Resume;
   End
Else
   Begin
   If Assigned(FProvider) And FAttached Then
      Begin
      FProvider.SetVisible(False);
      FProvider.Pause;
      End;
   End;
End;

Procedure TNeoWebView.ApplyThemeColors;
Var
   LRoleDef : TNeoRoleDefinition;
Begin
Inherited ApplyThemeColors;
LRoleDef       := NeoTheme.ActiveRole(FRole);
FProgressColor := LRoleDef.Bars.Progress.ActiveTrackColor;
If FProgressColor = TAlphaColors.Null Then
   FProgressColor := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
SyncEffectiveColorScheme;
InvalidateControl;
End;

Function TNeoWebView.NeedsNativeBackgroundHole : Boolean;
Begin
Result := Assigned(FProvider) And FProvider.UsesNativeHole And FInRenderView And PropVisible And (Not FAirspaceFrozen);
End;

Function TNeoWebView.GetNativeHoleCorners : TNeoNativeHoleCorners;
Begin
Result.TopLeft     := FBgRadiusTL;
Result.TopRight    := FBgRadiusTR;
Result.BottomRight := FBgRadiusBR;
Result.BottomLeft  := FBgRadiusBL;
End;

Procedure TNeoWebView.PaintBackground(Const aCanvas : ISkCanvas);
Begin
If Not FAttached Then
   TryAttachProvider
Else
   SyncProviderBounds;

If NeedsNativeBackgroundHole Then
   NeoPunchNativeHole(aCanvas, RectF(0, 0, PropWidth, PropHeight), GetNativeHoleCorners)
Else
   Inherited PaintBackground(aCanvas);
End;

Procedure TNeoWebView.PaintMidground(Const aCanvas : ISkCanvas);
Var
   LPaint : ISkPaint;
   LDst   : TRectF;
Begin
Inherited PaintMidground(aCanvas);
{ No Windows, quando um PopUp/Dialog cobre o WebView, desenha o snapshot congelado }
If FAirspaceFrozen And Assigned(FFrozenSnapshot) Then
   Begin
   LDst   := RectF(0, 0, PropWidth, PropHeight);
   LPaint := FDrawPaint;
   LPaint.AntiAlias := True;
   aCanvas.DrawImageRect(FFrozenSnapshot, LDst, TSkSamplingOptions.Medium, LPaint);
   End;
End;

Procedure TNeoWebView.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LProg  : Single;
   LPaint : ISkPaint;
   LClr   : TAlphaColorRec;
Begin
Inherited PaintForeground(aCanvas);
If FShowProgressBar And (FVisualProgress > 0.001) And (FProgressAlpha > 0.001) Then
   Begin
   LProg := EnsureRange(FVisualProgress, 0.0, 1.0);
   LPaint := FDrawPaint;
   LPaint.Style := TSkPaintStyle.Fill;
   LClr := TAlphaColorRec(FProgressColor);
   LClr.A := Round(LClr.A * EnsureRange(FProgressAlpha, 0.0, 1.0));
   LPaint.Color := LClr.Color;
   aCanvas.DrawRect(RectF(0, 0, PropWidth * LProg, FProgressHeight), LPaint);
   End;
End;

{ Mini-DSLs }

Function TNeoWebView.Role : TNeoRoleBuilder<TNeoWebView>;
Begin
Result := TNeoRoleBuilder<TNeoWebView>.Create(Self);
End;

Function TNeoWebView.Settings : TNeoWebViewSettingsBuilder;
Begin
Result := TNeoWebViewSettingsBuilder.Create(Self);
End;

Function TNeoWebView.Cache : TNeoWebViewCachePicker;
Begin
Result := TNeoWebViewCachePicker.Create(Self);
End;

Function TNeoWebView.ColorScheme : TNeoWebViewColorSchemePicker;
Begin
Result := TNeoWebViewColorSchemePicker.Create(Self);
End;

{ Navegação }

Function TNeoWebView.Url(Const aUrl : String) : TNeoWebView;
Begin
Result := LoadUrl(aUrl);
End;

Function TNeoWebView.LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders) : TNeoWebView;
Begin
Result := Self;
EnsureProvider;
If FAttached And Assigned(FProvider) Then
   FProvider.LoadUrl(aUrl, aHeaders)
Else
   Begin
   FPendingUrl     := aUrl;
   FPendingHeaders := Copy(aHeaders);
   FHasPendingUrl  := True;
   FHasPendingHtml := False;
   End;
End;

Function TNeoWebView.LoadHtml(Const aHtml : String; Const aBaseUrl : String) : TNeoWebView;
Begin
Result := Self;
EnsureProvider;
If FAttached And Assigned(FProvider) Then
   FProvider.LoadHtml(aHtml, aBaseUrl)
Else
   Begin
   FPendingHtml    := aHtml;
   FPendingBaseUrl := aBaseUrl;
   FHasPendingHtml := True;
   FHasPendingUrl  := False;
   End;
End;

Function TNeoWebView.LoadFile(Const aFilePath : String) : TNeoWebView;
Begin
Result := Self;
EnsureProvider;
If FAttached And Assigned(FProvider) Then
   FProvider.LoadFile(aFilePath)
Else
   Begin
   FPendingUrl     := 'file:///' + StringReplace(aFilePath, '\', '/', [rfReplaceAll]);
   FPendingHeaders := Nil;
   FHasPendingUrl  := True;
   FHasPendingHtml := False;
   End;
End;

Function TNeoWebView.GoBack : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.GoBack;
End;

Function TNeoWebView.GoForward : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.GoForward;
End;

Function TNeoWebView.Reload : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.Reload;
End;

Function TNeoWebView.Stop : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.Stop;
End;

{ JavaScript & Bridge }

Function TNeoWebView.EvalJS(Const aScript : String; Const aCallback : TProc<String>) : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.EvalJS(aScript, aCallback)
Else If Assigned(aCallback) Then
   aCallback('');
End;

Function TNeoWebView.InjectScriptOnStart(Const aScript : String) : TNeoWebView;
Begin
Result := Self;
EnsureProvider;
If Assigned(FProvider) Then
   FProvider.AddInitScript(aScript);
End;

{ Segurança, Cookies & Cache }

Function TNeoWebView.AllowedDomains(Const aDomains : Array Of String) : TNeoWebView;
Var
   LArr : TArray<String>;
   I    : Integer;
Begin
Result := Self;
SetLength(LArr, Length(aDomains));
For I := 0 To High(aDomains) Do
   LArr[I] := aDomains[I];
EnsureProvider;
If Assigned(FProvider) Then
   FProvider.SetAllowedDomains(LArr);
End;

Function TNeoWebView.BlockedSchemes(Const aSchemes : Array Of String) : TNeoWebView;
Var
   LArr : TArray<String>;
   I    : Integer;
Begin
Result := Self;
SetLength(LArr, Length(aSchemes));
For I := 0 To High(aSchemes) Do
   LArr[I] := aSchemes[I];
EnsureProvider;
If Assigned(FProvider) Then
   FProvider.SetBlockedSchemes(LArr);
End;

Function TNeoWebView.SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie) : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.SetCookie(aUrl, aCookie);
End;

Function TNeoWebView.GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>) : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.GetCookies(aUrl, aCallback)
Else If Assigned(aCallback) Then
   aCallback(Nil);
End;

Function TNeoWebView.ClearCookies : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.ClearCookies;
End;

Function TNeoWebView.ClearCache : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.ClearCache;
End;

Function TNeoWebView.ClearStorage : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.ClearStorage;
End;

{ UX, Captura, Impressão & DevTools }

Function TNeoWebView.ShowProgressBar(Const aValue : Boolean; Const aHeight : Single) : TNeoWebView;
Begin
FShowProgressBar := aValue;
If aHeight > 0 Then
   FProgressHeight := aHeight;
InvalidateControl;
Result := Self;
End;

Function TNeoWebView.NativeDialogs(Const aValue : Boolean) : TNeoWebView;
Begin
FSettings.NativeDialogs := aValue;
ApplySettingsInternal;
Result := Self;
End;

Function TNeoWebView.HandleBackNavigation(Const aValue : Boolean) : TNeoWebView;
Begin
FHandleBackNavigation := aValue;
Result := Self;
End;

Function TNeoWebView.CaptureScreenshot(Const aCallback : TProc<ISkImage>) : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.CaptureScreenshot(aCallback)
Else If Assigned(aCallback) Then
   aCallback(Nil);
End;

Function TNeoWebView.PrintToPdf(Const aFilePath : String; Const aCallback : TProc<Boolean>) : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.PrintToPdf(aFilePath, aCallback)
Else If Assigned(aCallback) Then
   aCallback(False);
End;

Function TNeoWebView.OpenDevTools : TNeoWebView;
Begin
Result := Self;
If Assigned(FProvider) Then
   FProvider.OpenDevTools;
End;

Function TNeoWebView.TryHandleBack : Boolean;
Begin
Result := FHandleBackNavigation And CanGoBack;
If Result Then
   GoBack;
End;

{ Eventos Fluentes }

Function TNeoWebView.OnNavigationStart(Const aProc : TNeoWebNavStartProc) : TNeoWebView;
Begin
FCallbacks.OnNavigationStart := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnLoadStart(Const aProc : TNeoWebUrlProc) : TNeoWebView;
Begin
FCallbacks.OnLoadStart := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnLoadFinish(Const aProc : TNeoWebUrlProc) : TNeoWebView;
Begin
FCallbacks.OnLoadFinish := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnProgress(Const aProc : TNeoWebProgressProc) : TNeoWebView;
Begin
FCallbacks.OnProgress := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnTitleChanged(Const aProc : TNeoWebTitleProc) : TNeoWebView;
Begin
FCallbacks.OnTitleChanged := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnUrlChanged(Const aProc : TNeoWebUrlProc) : TNeoWebView;
Begin
FCallbacks.OnUrlChanged := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnNewWindow(Const aProc : TNeoWebUrlProc) : TNeoWebView;
Begin
FCallbacks.OnNewWindow := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnJsMessage(Const aProc : TNeoWebJsMessageProc) : TNeoWebView;
Begin
FCallbacks.OnJsMessage := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnLoadError(Const aProc : TNeoWebErrorProc) : TNeoWebView;
Begin
FCallbacks.OnLoadError := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnDownload(Const aProc : TNeoWebDownloadProc) : TNeoWebView;
Begin
FCallbacks.OnDownload := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnConsoleMessage(Const aProc : TNeoWebConsoleProc) : TNeoWebView;
Begin
FCallbacks.OnConsoleMessage := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnPermission(Const aProc : TNeoWebPermissionProc) : TNeoWebView;
Begin
FCallbacks.OnPermission := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnSslError(Const aProc : TNeoWebSslErrorProc) : TNeoWebView;
Begin
FCallbacks.OnSslError := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnJsDialog(Const aProc : TNeoWebJsDialogProc) : TNeoWebView;
Begin
FCallbacks.OnJsDialog := aProc;
PushCallbacksToProvider;
Result := Self;
End;

Function TNeoWebView.OnFileChooser(Const aProc : TNeoWebFileChooserProc) : TNeoWebView;
Begin
FCallbacks.OnFileChooser := aProc;
PushCallbacksToProvider;
Result := Self;
End;

{ Getters }

Function TNeoWebView.GetCurrentUrl : String;
Begin
If Assigned(FProvider) Then
   Result := FProvider.CurrentUrl
Else
   Result := FPendingUrl;
End;

Function TNeoWebView.GetPageTitle : String;
Begin
If Assigned(FProvider) Then
   Result := FProvider.PageTitle
Else
   Result := '';
End;

Function TNeoWebView.GetProgress : Single;
Begin
If Assigned(FProvider) Then
   Result := FProvider.Progress
Else
   Result := 0.0;
End;

Function TNeoWebView.GetIsLoading : Boolean;
Begin
If Assigned(FProvider) Then
   Result := FProvider.IsLoading
Else
   Result := False;
End;

Function TNeoWebView.GetCanGoBack : Boolean;
Begin
If Assigned(FProvider) Then
   Result := FProvider.CanGoBack
Else
   Result := False;
End;

Function TNeoWebView.GetCanGoForward : Boolean;
Begin
If Assigned(FProvider) Then
   Result := FProvider.CanGoForward
Else
   Result := False;
End;

End.
