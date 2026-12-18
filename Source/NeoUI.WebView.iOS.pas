{*******************************************************************************
  NeoUI - Provedor Nativo iOS (WKWebView) para TNeoWebView
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Usa WKWebView diretamente via iOSapi.WebKit (sem FMX.TWebBrowser),
  integrado ao TNeoNativeLayerManager (UsesNativeHole = True) e com bridge JS
  nativa via WKUserContentController ('NeoUI').
*******************************************************************************}
Unit NeoUI.WebView.iOS;

Interface

{$IFDEF IOS}

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Skia,
   Macapi.ObjectiveC,
   Macapi.Helpers,
   iOSapi.Foundation,
   iOSapi.CoreGraphics,
   iOSapi.UIKit,
   iOSapi.WebKit,
   iOSapi.Helpers,
   NeoUI.Interfaces,
   NeoUI.WebView.Provider,
   NeoUI.NativeLayer;

Type
   TNeoWebViewiOSProvider = Class;

   TNeoIOSMessageHandler = Class(TOCLocal, WKScriptMessageHandler)
   Private
      FProvider : TNeoWebViewiOSProvider;
   Public
      Constructor Create(Const aProvider : TNeoWebViewiOSProvider);
      Procedure userContentController(userContentController : WKUserContentController;
         didReceiveScriptMessage : WKScriptMessage); Cdecl;
   End;

   TNeoIOSNavigationDelegate = Class(TOCLocal, WKNavigationDelegate)
   Private
      FProvider : TNeoWebViewiOSProvider;
   Public
      Constructor Create(Const aProvider : TNeoWebViewiOSProvider);
      Procedure webView(webView : WKWebView; didStartProvisionalNavigation : WKNavigation); Overload; Cdecl;
      [MethodName('webView:didFinishNavigation:')]
      Procedure webViewDidFinishNavigation(webView : WKWebView; didFinishNavigation : WKNavigation); Cdecl;
      [MethodName('webView:didFailNavigation:withError:')]
      Procedure webViewDidFailNavigation(webView : WKWebView; didFailNavigation : WKNavigation; withError : NSError); Cdecl;
      [MethodName('webView:didFailProvisionalNavigation:withError:')]
      Procedure webViewDidFailProvisionalNavigation(webView : WKWebView; didFailProvisionalNavigation : WKNavigation;
         withError : NSError); Cdecl;
   End;

   TNeoWebViewiOSProvider = Class(TNeoWebViewProvider)
   Private
      FWebView       : WKWebView;
      FConfig        : WKWebViewConfiguration;
      FUserContent   : WKUserContentController;
      FMsgHandler    : TNeoIOSMessageHandler;
      FNavDelegate   : TNeoIOSNavigationDelegate;
      FAttached      : Boolean;
      Procedure ApplySettingsNative;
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
      Procedure SetFocusNative; Override;

      Procedure LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders = Nil); Override;
      Procedure LoadHtml(Const aHtml : String; Const aBaseUrl : String = ''); Override;
      Procedure GoBack; Override;
      Procedure GoForward; Override;
      Procedure Reload; Override;
      Procedure Stop; Override;

      Procedure EvalJS(Const aScript : String; Const aCallback : TProc<String> = Nil); Override;
      Procedure AddInitScript(Const aScript : String); Override;

      Procedure ClearCookies; Override;
      Procedure ClearCache; Override;
      Procedure ClearStorage; Override;

      Procedure CaptureScreenshot(Const aCallback : TProc<ISkImage>); Override;
      Procedure PrintToPdf(Const aFilePath : String; Const aCallback : TProc<Boolean>); Override;
      Procedure ApplySettings(Const aSettings : TNeoWebSettings); Override;
      Function  UsesNativeHole : Boolean; Override;
   End;

{$ENDIF}

Implementation

{$IFDEF IOS}

Uses
   System.IOUtils;

{ TNeoIOSMessageHandler }

Constructor TNeoIOSMessageHandler.Create(Const aProvider : TNeoWebViewiOSProvider);
Begin
Inherited Create;
FProvider := aProvider;
End;

Procedure TNeoIOSMessageHandler.userContentController(userContentController : WKUserContentController;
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

{ TNeoIOSNavigationDelegate }

Constructor TNeoIOSNavigationDelegate.Create(Const aProvider : TNeoWebViewiOSProvider);
Begin
Inherited Create;
FProvider := aProvider;
End;

Procedure TNeoIOSNavigationDelegate.webView(webView : WKWebView; didStartProvisionalNavigation : WKNavigation);
Begin
If FProvider <> Nil Then
   FProvider.HandleNavigationStart;
End;

Procedure TNeoIOSNavigationDelegate.webViewDidFinishNavigation(webView : WKWebView; didFinishNavigation : WKNavigation);
Begin
If FProvider <> Nil Then
   FProvider.HandleNavigationFinish;
End;

Procedure TNeoIOSNavigationDelegate.webViewDidFailNavigation(webView : WKWebView; didFailNavigation : WKNavigation;
   withError : NSError);
Begin
If FProvider <> Nil Then
   FProvider.HandleNavigationError(withError);
End;

Procedure TNeoIOSNavigationDelegate.webViewDidFailProvisionalNavigation(webView : WKWebView;
   didFailProvisionalNavigation : WKNavigation; withError : NSError);
Begin
If FProvider <> Nil Then
   FProvider.HandleNavigationError(withError);
End;

{ TNeoWebViewiOSProvider }

Constructor TNeoWebViewiOSProvider.Create;
Begin
Inherited Create;
End;

Destructor TNeoWebViewiOSProvider.Destroy;
Begin
DetachFromHost;
Inherited Destroy;
End;

Function TNeoWebViewiOSProvider.UsesNativeHole : Boolean;
Begin
Result := True;
End;

Procedure TNeoWebViewiOSProvider.AttachToHost(Const aHostHandle : Pointer; Const aBounds : TRectF; Const aScale : Single);
Var
   LFrame  : CGRect;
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
FConfig      := TWKWebViewConfiguration.Create;
FUserContent := TWKUserContentController.Create;
FMsgHandler  := TNeoIOSMessageHandler.Create(Self);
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

LFrame := CGRectMake(aBounds.Left, aBounds.Top, aBounds.Width, aBounds.Height);
FWebView := TWKWebView.Wrap(TWKWebView.Alloc.initWithFrame(LFrame, FConfig));
FNavDelegate := TNeoIOSNavigationDelegate.Create(Self);
FWebView.setNavigationDelegate(FNavDelegate);
ApplySettingsNative;
FWebView.setHidden(Not FVisible);

TNeoNativeLayerManager.AttachBackgroundView(NSObjectToID(FWebView), True);
FAttached := True;
End;

Procedure TNeoWebViewiOSProvider.DetachFromHost;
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
End;

Procedure TNeoWebViewiOSProvider.UpdateBounds(Const aBounds : TRectF; Const aScale : Single);
Begin
FBounds := aBounds;
If aScale > 0 Then
   FScale := aScale;
If FWebView <> Nil Then
   FWebView.setFrame(CGRectMake(aBounds.Left, aBounds.Top, aBounds.Width, aBounds.Height));
End;

Procedure TNeoWebViewiOSProvider.SetVisible(Const aVisible : Boolean);
Begin
FVisible := aVisible;
If FWebView <> Nil Then
   Begin
   FWebView.setHidden(Not FVisible);
   If FVisible Then
      TNeoNativeLayerManager.EnforceOverlayTier;
   End;
End;

Procedure TNeoWebViewiOSProvider.SetFocusNative;
Begin
If FWebView <> Nil Then
   FWebView.becomeFirstResponder;
End;

Procedure TNeoWebViewiOSProvider.ApplySettingsNative;
Begin
If FWebView = Nil Then
   Exit;
If FSettings.UserAgent <> '' Then
   FWebView.setCustomUserAgent(StrToNSStr(FSettings.UserAgent));
FWebView.setAllowsBackForwardNavigationGestures(True);
If FSettings.TransparentBackground Then
   Begin
   FWebView.setOpaque(False);
   FWebView.setBackgroundColor(TUIColor.OCClass.clearColor);
   End
Else
   FWebView.setOpaque(True);
End;

Procedure TNeoWebViewiOSProvider.ApplySettings(Const aSettings : TNeoWebSettings);
Begin
Inherited ApplySettings(aSettings);
ApplySettingsNative;
End;

Procedure TNeoWebViewiOSProvider.SyncNavState;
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

Procedure TNeoWebViewiOSProvider.HandleNavigationStart;
Begin
FIsLoading := True;
FProgress  := 0.1;
SyncNavState;
If Assigned(FCallbacks.OnLoadStart) Then
   FCallbacks.OnLoadStart(FCurrentUrl);
If Assigned(FCallbacks.OnProgress) Then
   FCallbacks.OnProgress(FProgress);
End;

Procedure TNeoWebViewiOSProvider.HandleNavigationFinish;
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

Procedure TNeoWebViewiOSProvider.HandleNavigationError(Const aError : NSError);
Var
   LInfo : TNeoWebErrorInfo;
Begin
FIsLoading := False;
FProgress  := 0.0;
If Assigned(FCallbacks.OnLoadError) Then
   Begin
   LInfo.Url := FCurrentUrl;
   LInfo.Kind := wekUnknown;
   If aError <> Nil Then
      Begin
      LInfo.Code    := Integer(aError.code);
      LInfo.Message := NSStrToStr(aError.localizedDescription);
      End
   Else
      Begin
      LInfo.Code    := -1;
      LInfo.Message := 'Erro de navegação WKWebView.';
      End;
   FCallbacks.OnLoadError(LInfo);
   End;
End;

Procedure TNeoWebViewiOSProvider.LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders);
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

Procedure TNeoWebViewiOSProvider.LoadHtml(Const aHtml : String; Const aBaseUrl : String);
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

Procedure TNeoWebViewiOSProvider.GoBack;
Begin
If (FWebView <> Nil) And FWebView.canGoBack Then
   FWebView.goBack;
End;

Procedure TNeoWebViewiOSProvider.GoForward;
Begin
If (FWebView <> Nil) And FWebView.canGoForward Then
   FWebView.goForward;
End;

Procedure TNeoWebViewiOSProvider.Reload;
Begin
If FWebView <> Nil Then
   FWebView.reload;
End;

Procedure TNeoWebViewiOSProvider.Stop;
Begin
If FWebView <> Nil Then
   FWebView.stopLoading;
End;

Procedure TNeoWebViewiOSProvider.EvalJS(Const aScript : String; Const aCallback : TProc<String>);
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

Procedure TNeoWebViewiOSProvider.AddInitScript(Const aScript : String);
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

Procedure TNeoWebViewiOSProvider.ClearCookies;
Var
   LStore : WKWebsiteDataStore;
   LTypes : NSSet;
Begin
LStore := TWKWebsiteDataStore.OCClass.defaultDataStore;
If LStore <> Nil Then
   Begin
   LTypes := TNSSet.Wrap(TNSSet.OCClass.setWithObject(NSObjectToID(WKWebsiteDataTypeCookies)));
   LStore.removeDataOfTypes(LTypes, TNSDate.Wrap(TNSDate.OCClass.dateWithTimeIntervalSince1970(0)), Nil);
   End;
End;

Procedure TNeoWebViewiOSProvider.ClearCache;
Var
   LStore : WKWebsiteDataStore;
   LTypes : NSSet;
Begin
LStore := TWKWebsiteDataStore.OCClass.defaultDataStore;
If LStore <> Nil Then
   Begin
   LTypes := TNSSet.Wrap(TNSSet.OCClass.setWithObject(NSObjectToID(WKWebsiteDataTypeDiskCache)));
   LStore.removeDataOfTypes(LTypes, TNSDate.Wrap(TNSDate.OCClass.dateWithTimeIntervalSince1970(0)), Nil);
   End;
End;

Procedure TNeoWebViewiOSProvider.ClearStorage;
Var
   LStore : WKWebsiteDataStore;
   LTypes : NSSet;
Begin
LStore := TWKWebsiteDataStore.OCClass.defaultDataStore;
If LStore <> Nil Then
   Begin
   LTypes := TWKWebsiteDataStore.OCClass.allWebsiteDataTypes;
   LStore.removeDataOfTypes(LTypes, TNSDate.Wrap(TNSDate.OCClass.dateWithTimeIntervalSince1970(0)), Nil);
   End;
End;

Procedure TNeoWebViewiOSProvider.CaptureScreenshot(Const aCallback : TProc<ISkImage>);
Begin
If (FWebView = Nil) Or (Not Assigned(aCallback)) Then
   Begin
   If Assigned(aCallback) Then
      aCallback(Nil);
   Exit;
   End;
FWebView.takeSnapshotWithConfiguration(Nil,
   Procedure(aImage : UIImage; aError : NSError)
   Var
      LData  : NSData;
      LBytes : TBytes;
      LSkImg : ISkImage;
   Begin
   LSkImg := Nil;
   If (aImage <> Nil) And (aError = Nil) Then
      Begin
      LData := TNSData.Wrap(UIImagePNGRepresentation(NSObjectToID(aImage)));
      If (LData <> Nil) And (LData.length > 0) Then
         Begin
         SetLength(LBytes, LData.length);
         Move(LData.bytes^, LBytes[0], LData.length);
         LSkImg := TSkImage.MakeFromEncoded(LBytes);
         End;
      End;
   aCallback(LSkImg);
   End);
End;

Procedure TNeoWebViewiOSProvider.PrintToPdf(Const aFilePath : String; Const aCallback : TProc<Boolean>);
Begin
If FWebView = Nil Then
   Begin
   If Assigned(aCallback) Then
      aCallback(False);
   Exit;
   End;
FWebView.createPDFWithConfiguration(Nil,
   Procedure(aData : NSData; aError : NSError)
   Var
      LBytes : TBytes;
      LOk    : Boolean;
   Begin
   LOk := False;
   If (aData <> Nil) And (aError = Nil) And (aData.length > 0) Then
      Begin
      SetLength(LBytes, aData.length);
      Move(aData.bytes^, LBytes[0], aData.length);
      TFile.WriteAllBytes(aFilePath, LBytes);
      LOk := True;
      End;
   If Assigned(aCallback) Then
      aCallback(LOk);
   End);
End;

Initialization
   RegisterNeoWebViewProvider(TNeoWebViewiOSProvider, 100);

{$ENDIF}

End.
