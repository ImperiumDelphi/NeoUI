{*******************************************************************************
  NeoUI - Provedor Nativo macOS (WKWebView) para TNeoWebView
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Usa WKWebView diretamente via Macapi.WebKit (sem FMX.TWebBrowser),
  com bridge JS nativa via WKUserContentController ('NeoUI').
*******************************************************************************}
Unit NeoUI.WebView.macOS;

Interface

{$IF Defined(MACOS) And Not Defined(IOS)}

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Skia,
   Macapi.ObjectiveC,
   Macapi.Helpers,
   Macapi.Foundation,
   Macapi.AppKit,
   Macapi.WebKit,
   FMX.Platform.Mac,
   NeoUI.Interfaces,
   NeoUI.WebView.Provider;

Type
   TNeoWebViewMacProvider = Class;

   TNeoMacMessageHandler = Class(TOCLocal, WKScriptMessageHandler)
   Private
      FProvider : TNeoWebViewMacProvider;
   Public
      Constructor Create(Const aProvider : TNeoWebViewMacProvider);
      Procedure userContentController(userContentController : WKUserContentController;
         didReceiveScriptMessage : WKScriptMessage); Cdecl;
   End;

   TNeoMacNavigationDelegate = Class(TOCLocal, WKNavigationDelegate)
   Private
      FProvider : TNeoWebViewMacProvider;
   Public
      Constructor Create(Const aProvider : TNeoWebViewMacProvider);
      Procedure webView(webView : WKWebView; didStartProvisionalNavigation : WKNavigation); Overload; Cdecl;
      [MethodName('webView:didFinishNavigation:')]
      Procedure webViewDidFinishNavigation(webView : WKWebView; didFinishNavigation : WKNavigation); Cdecl;
      [MethodName('webView:didFailNavigation:withError:')]
      Procedure webViewDidFailNavigation(webView : WKWebView; didFailNavigation : WKNavigation; withError : NSError); Cdecl;
   End;

   TNeoWebViewMacProvider = Class(TNeoWebViewProvider)
   Private
      FHostView    : NSView;
      FWebView     : WKWebView;
      FConfig      : WKWebViewConfiguration;
      FUserContent : WKUserContentController;
      FMsgHandler  : TNeoMacMessageHandler;
      FNavDelegate : TNeoMacNavigationDelegate;
      FAttached    : Boolean;
      Function  ToMacFrame(Const aBounds : TRectF) : NSRect;
      Procedure SyncNavState;
      Procedure HandleNavigationStart;
      Procedure HandleNavigationFinish;
      Procedure HandleNavigationError(Const aError : NSError);
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Procedure AttachToHost(Const aHostHandle : Pointer; Const aBounds : TRectF; Const aScale : Single); Override;
      Procedure DetachFromHost; Override;
      Procedure UpdateBounds(Const aBounds : TRectF; Const aScale : Single); Override;
      Procedure SetVisible(Const aVisible : Boolean); Override;

      Procedure LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders = Nil); Override;
      Procedure LoadHtml(Const aHtml : String; Const aBaseUrl : String = ''); Override;
      Procedure GoBack; Override;
      Procedure GoForward; Override;
      Procedure Reload; Override;
      Procedure Stop; Override;

      Procedure EvalJS(Const aScript : String; Const aCallback : TProc<String> = Nil); Override;
      Procedure AddInitScript(Const aScript : String); Override;
      Procedure ApplySettings(Const aSettings : TNeoWebSettings); Override;
   End;

{$ENDIF}

Implementation

{$IF Defined(MACOS) And Not Defined(IOS)}

{ TNeoMacMessageHandler }

Constructor TNeoMacMessageHandler.Create(Const aProvider : TNeoWebViewMacProvider);
Begin
Inherited Create;
FProvider := aProvider;
End;

Procedure TNeoMacMessageHandler.userContentController(userContentController : WKUserContentController;
   didReceiveScriptMessage : WKScriptMessage);
Var
   LRaw : String;
Begin
If (FProvider = Nil) Or (didReceiveScriptMessage = Nil) Then
   Exit;
If didReceiveScriptMessage.body <> Nil Then
   LRaw := NSStrToStr(TNSString.Wrap(didReceiveScriptMessage.body))
Else
   LRaw := '';
If LRaw <> '' Then
   FProvider.DispatchJsBridgePayload(LRaw);
End;

{ TNeoMacNavigationDelegate }

Constructor TNeoMacNavigationDelegate.Create(Const aProvider : TNeoWebViewMacProvider);
Begin
Inherited Create;
FProvider := aProvider;
End;

Procedure TNeoMacNavigationDelegate.webView(webView : WKWebView; didStartProvisionalNavigation : WKNavigation);
Begin
If FProvider <> Nil Then
   FProvider.HandleNavigationStart;
End;

Procedure TNeoMacNavigationDelegate.webViewDidFinishNavigation(webView : WKWebView; didFinishNavigation : WKNavigation);
Begin
If FProvider <> Nil Then
   FProvider.HandleNavigationFinish;
End;

Procedure TNeoMacNavigationDelegate.webViewDidFailNavigation(webView : WKWebView; didFailNavigation : WKNavigation;
   withError : NSError);
Begin
If FProvider <> Nil Then
   FProvider.HandleNavigationError(withError);
End;

{ TNeoWebViewMacProvider }

Constructor TNeoWebViewMacProvider.Create;
Begin
Inherited Create;
End;

Destructor TNeoWebViewMacProvider.Destroy;
Begin
DetachFromHost;
Inherited Destroy;
End;

Function TNeoWebViewMacProvider.ToMacFrame(Const aBounds : TRectF) : NSRect;
Var
   LParentH : Double;
Begin
LParentH := 0;
If FHostView <> Nil Then
   LParentH := FHostView.bounds.size.height;
Result.origin.x    := aBounds.Left;
If LParentH > 0 Then
   Result.origin.y := LParentH - aBounds.Bottom
Else
   Result.origin.y := aBounds.Top;
Result.size.width  := aBounds.Width;
Result.size.height := aBounds.Height;
End;

Procedure TNeoWebViewMacProvider.AttachToHost(Const aHostHandle : Pointer; Const aBounds : TRectF; Const aScale : Single);
Var
   LScript : WKUserScript;
   LI      : Integer;
Begin
FBounds := aBounds;
If aScale > 0 Then
   FScale := aScale
Else
   FScale := 1.0;
If FAttached And (FWebView <> Nil) Then
   Begin
   UpdateBounds(aBounds, FScale);
   Exit;
   End;
If aHostHandle <> Nil Then
   FHostView := TNSView.Wrap(aHostHandle);
If FHostView = Nil Then
   Exit;

FConfig      := TWKWebViewConfiguration.Create;
FUserContent := TWKUserContentController.Create;
FMsgHandler  := TNeoMacMessageHandler.Create(Self);
FUserContent.addScriptMessageHandler(FMsgHandler, StrToNSStr('NeoUI'));

LScript := TWKUserScript.Wrap(TWKUserScript.Alloc.initWithSource(
   StrToNSStr(BuildBridgeShimScript),
   WKUserScriptInjectionTimeAtDocumentStart,
   False));
FUserContent.addUserScript(LScript);
For LI := 0 To High(FInitScripts) Do
   Begin
   LScript := TWKUserScript.Wrap(TWKUserScript.Alloc.initWithSource(
      StrToNSStr(FInitScripts[LI]),
      WKUserScriptInjectionTimeAtDocumentStart,
      False));
   FUserContent.addUserScript(LScript);
   End;
FConfig.setUserContentController(FUserContent);

FWebView := TWKWebView.Wrap(TWKWebView.Alloc.initWithFrame(ToMacFrame(aBounds), FConfig));
FNavDelegate := TNeoMacNavigationDelegate.Create(Self);
FWebView.setNavigationDelegate(FNavDelegate);
FWebView.setHidden(Not FVisible);
FHostView.addSubview(FWebView);
FAttached := True;
End;

Procedure TNeoWebViewMacProvider.DetachFromHost;
Begin
If Not FAttached Then
   Exit;
FAttached := False;
If FUserContent <> Nil Then
   FUserContent.removeScriptMessageHandlerForName(StrToNSStr('NeoUI'));
If FWebView <> Nil Then
   Begin
   FWebView.stopLoading;
   FWebView.setNavigationDelegate(Nil);
   FWebView.removeFromSuperview;
   FWebView := Nil;
   End;
FreeAndNil(FNavDelegate);
FreeAndNil(FMsgHandler);
FUserContent := Nil;
FConfig      := Nil;
FHostView    := Nil;
End;

Procedure TNeoWebViewMacProvider.UpdateBounds(Const aBounds : TRectF; Const aScale : Single);
Begin
FBounds := aBounds;
If aScale > 0 Then
   FScale := aScale;
If FWebView <> Nil Then
   FWebView.setFrame(ToMacFrame(aBounds));
End;

Procedure TNeoWebViewMacProvider.SetVisible(Const aVisible : Boolean);
Begin
FVisible := aVisible;
If FWebView <> Nil Then
   FWebView.setHidden(Not FVisible);
End;

Procedure TNeoWebViewMacProvider.ApplySettings(Const aSettings : TNeoWebSettings);
Begin
Inherited ApplySettings(aSettings);
If (FWebView <> Nil) And (FSettings.UserAgent <> '') Then
   FWebView.setCustomUserAgent(StrToNSStr(FSettings.UserAgent));
End;

Procedure TNeoWebViewMacProvider.SyncNavState;
Begin
If FWebView = Nil Then
   Exit;
FCanGoBack    := FWebView.canGoBack;
FCanGoForward := FWebView.canGoForward;
If FWebView.URL <> Nil Then
   FCurrentUrl := NSStrToStr(FWebView.URL.absoluteString);
If FWebView.title <> Nil Then
   FPageTitle := NSStrToStr(FWebView.title);
End;

Procedure TNeoWebViewMacProvider.HandleNavigationStart;
Begin
FIsLoading := True;
FProgress  := 0.1;
SyncNavState;
If Assigned(FCallbacks.OnLoadStart) Then
   FCallbacks.OnLoadStart(FCurrentUrl);
End;

Procedure TNeoWebViewMacProvider.HandleNavigationFinish;
Begin
FIsLoading := False;
FProgress  := 1.0;
SyncNavState;
If Assigned(FCallbacks.OnProgress) Then
   FCallbacks.OnProgress(1.0);
If Assigned(FCallbacks.OnTitleChanged) And (FPageTitle <> '') Then
   FCallbacks.OnTitleChanged(FPageTitle);
If Assigned(FCallbacks.OnUrlChanged) Then
   FCallbacks.OnUrlChanged(FCurrentUrl);
If Assigned(FCallbacks.OnLoadFinish) Then
   FCallbacks.OnLoadFinish(FCurrentUrl);
End;

Procedure TNeoWebViewMacProvider.HandleNavigationError(Const aError : NSError);
Var
   LInfo : TNeoWebErrorInfo;
Begin
FIsLoading := False;
FProgress  := 0.0;
If Assigned(FCallbacks.OnLoadError) Then
   Begin
   LInfo.Url  := FCurrentUrl;
   LInfo.Kind := wekUnknown;
   If aError <> Nil Then
      Begin
      LInfo.Code    := Integer(aError.code);
      LInfo.Message := NSStrToStr(aError.localizedDescription);
      End
   Else
      Begin
      LInfo.Code    := -1;
      LInfo.Message := 'Erro de navegação WKWebView (macOS).';
      End;
   FCallbacks.OnLoadError(LInfo);
   End;
End;

Procedure TNeoWebViewMacProvider.LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders);
Var
   LReq    : TNeoWebNavRequest;
   LAction : TNeoWebNavAction;
   LUrl    : NSURL;
   LMutReq : NSMutableURLRequest;
   LI      : Integer;
Begin
LReq.Url          := aUrl;
LReq.IsMainFrame  := True;
LReq.IsUserAction := True;
LReq.IsRedirect   := False;
LAction := CheckNavigationPolicy(LReq);
If LAction = wnaCancel Then
   Exit;
FCurrentUrl := aUrl;
If FWebView = Nil Then
   Exit;
LUrl := TNSURL.Wrap(TNSURL.OCClass.URLWithString(StrToNSStr(aUrl)));
If LUrl = Nil Then
   Exit;
LMutReq := TNSMutableURLRequest.Wrap(TNSMutableURLRequest.OCClass.requestWithURL(LUrl));
For LI := 0 To High(aHeaders) Do
   LMutReq.setValue(StrToNSStr(aHeaders[LI].Value), StrToNSStr(aHeaders[LI].Name));
FWebView.loadRequest(LMutReq);
End;

Procedure TNeoWebViewMacProvider.LoadHtml(Const aHtml : String; Const aBaseUrl : String);
Var
   LBase : NSURL;
Begin
FCurrentUrl := aBaseUrl;
If FWebView = Nil Then
   Exit;
If aBaseUrl <> '' Then
   LBase := TNSURL.Wrap(TNSURL.OCClass.URLWithString(StrToNSStr(aBaseUrl)))
Else
   LBase := Nil;
FWebView.loadHTMLString(StrToNSStr(aHtml), LBase);
End;

Procedure TNeoWebViewMacProvider.GoBack;
Begin
If (FWebView <> Nil) And FWebView.canGoBack Then
   FWebView.goBack;
End;

Procedure TNeoWebViewMacProvider.GoForward;
Begin
If (FWebView <> Nil) And FWebView.canGoForward Then
   FWebView.goForward;
End;

Procedure TNeoWebViewMacProvider.Reload;
Begin
If FWebView <> Nil Then
   FWebView.reload;
End;

Procedure TNeoWebViewMacProvider.Stop;
Begin
If FWebView <> Nil Then
   FWebView.stopLoading;
End;

Procedure TNeoWebViewMacProvider.EvalJS(Const aScript : String; Const aCallback : TProc<String>);
Begin
If FWebView = Nil Then
   Begin
   If Assigned(aCallback) Then
      aCallback('');
   Exit;
   End;
FWebView.evaluateJavaScript(StrToNSStr(aScript),
   Procedure(aResult : Pointer; aError : NSError)
   Var
      LStr : String;
   Begin
   LStr := '';
   If aResult <> Nil Then
      LStr := NSStrToStr(TNSObject.Wrap(aResult).description);
   If Assigned(aCallback) Then
      aCallback(LStr);
   End);
End;

Procedure TNeoWebViewMacProvider.AddInitScript(Const aScript : String);
Var
   LScript : WKUserScript;
Begin
Inherited AddInitScript(aScript);
If FUserContent <> Nil Then
   Begin
   LScript := TWKUserScript.Wrap(TWKUserScript.Alloc.initWithSource(
      StrToNSStr(aScript),
      WKUserScriptInjectionTimeAtDocumentStart,
      False));
   FUserContent.addUserScript(LScript);
   End;
End;

Initialization
   RegisterNeoWebViewProvider(TNeoWebViewMacProvider, 100);

{$ENDIF}

End.
