{*******************************************************************************
  NeoUI - Provedor Nativo Android (android.webkit.WebView via JNI) para TNeoWebView
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Usa android.webkit.WebView diretamente via JNI (sem FMX.TWebBrowser),
  integrado ao TNeoNativeLayerManager (UsesNativeHole = True) para compor
  perfeitamente sob o overlay Skia do NeoUI (PopUps, Dialogs, NaviBar).
*******************************************************************************}
Unit NeoUI.WebView.Android;

Interface

{$IFDEF ANDROID}

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Skia,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Widget,
   Androidapi.JNI.Webkit,
   Androidapi.JNI.Net,
   Androidapi.JNI.Os,
   Androidapi.Helpers,
   FMX.Types,
   FMX.Helpers.Android,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.TouchManager,
   NeoUI.WebView.Provider,
   NeoUI.NativeLayer;

Type
   TNeoWebViewAndroidProvider = Class;

   INeoAndroidCancelToken = Interface
      ['{8B7F3C2E-6E51-4A9D-9E4A-2C5F7D8B1A04}']
      Function  GetCancelled : Boolean;
      Procedure SetCancelled(Const aValue : Boolean);
      Property  Cancelled : Boolean Read GetCancelled Write SetCancelled;
   End;

   TNeoAndroidCancelToken = Class(TInterfacedObject, INeoAndroidCancelToken)
   Private
      FCancelled : Boolean;
      Function  GetCancelled : Boolean;
      Procedure SetCancelled(Const aValue : Boolean);
   Public
      Property Cancelled : Boolean Read GetCancelled Write SetCancelled;
   End;

   TNeoAndroidValueCallback = Class(TJavaLocal, JValueCallback)
   Private
      FCallback : TProc<String>;
      FToken    : INeoAndroidCancelToken;
   Public
      Constructor Create(Const aCallback : TProc<String>; Const aToken : INeoAndroidCancelToken);
      Procedure onReceiveValue(value : JObject); Cdecl;
   End;

   TNeoWebViewAndroidProvider = Class(TNeoWebViewProvider)
   Private
      FWebView       : JWebView;
      [Weak] FOwner  : TNeoCoreControl;
      FAttached      : Boolean;
      FCancelToken   : INeoAndroidCancelToken;
      FProgressTimer : TTimer;
      FBridgeTimer   : TTimer;
      FBridgePolling : Boolean;
      Procedure ApplySettingsUI;
      Procedure UpdateLayoutParamsUI(Const aBounds : TRectF; Const aScale : Single);
      Procedure InjectBridgeAndInitScriptsUI;
      Procedure SyncNavStateUI;
      Procedure StartProgressMonitor;
      Procedure StopProgressMonitor;
      Procedure OnProgressTimerTick(aSender : TObject);
      Procedure StartBridgeMonitor;
      Procedure StopBridgeMonitor;
      Procedure OnBridgeTimerTick(aSender : TObject);
      Procedure HandleBridgeDrainJson(Const aJson : String);
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Procedure AttachToHost(Const aHostHandle : Pointer; Const aBounds : TRectF; Const aScale : Single); Override;
      Procedure DetachFromHost; Override;
      Procedure UpdateBounds(Const aBounds : TRectF; Const aScale : Single); Override;
      Procedure SetVisible(Const aVisible : Boolean); Override;
      Procedure SetFocusNative; Override;
      Procedure Pause; Override;
      Procedure Resume; Override;

      Procedure LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders = Nil); Override;
      Procedure LoadHtml(Const aHtml : String; Const aBaseUrl : String = ''); Override;
      Procedure GoBack; Override;
      Procedure GoForward; Override;
      Procedure Reload; Override;
      Procedure Stop; Override;

      Procedure EvalJS(Const aScript : String; Const aCallback : TProc<String> = Nil); Override;
      Procedure AddInitScript(Const aScript : String); Override;

      Procedure SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie); Override;
      Procedure GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>); Override;
      Procedure ClearCookies; Override;
      Procedure ClearCache; Override;
      Procedure ClearStorage; Override;

      Procedure CaptureScreenshot(Const aCallback : TProc<ISkImage>); Override;
      Procedure ApplySettings(Const aSettings : TNeoWebSettings); Override;
      Function  UsesNativeHole : Boolean; Override;
   End;

{$ENDIF}

Implementation

{$IFDEF ANDROID}

Uses
   System.Math,
   System.JSON,
   FMX.Skia;

Var
   GActiveValueCallbacks : TInterfaceList = Nil;

{ TNeoAndroidCancelToken }

Function TNeoAndroidCancelToken.GetCancelled : Boolean;
Begin
Result := FCancelled;
End;

Procedure TNeoAndroidCancelToken.SetCancelled(Const aValue : Boolean);
Begin
FCancelled := aValue;
End;

{ TNeoAndroidValueCallback }

Constructor TNeoAndroidValueCallback.Create(Const aCallback : TProc<String>; Const aToken : INeoAndroidCancelToken);
Begin
Inherited Create;
FCallback := aCallback;
FToken    := aToken;
End;

Procedure TNeoAndroidValueCallback.onReceiveValue(value : JObject);
Var
   LStr   : String;
   LKeep  : JValueCallback;
   LCb    : TProc<String>;
   LToken : INeoAndroidCancelToken;
Begin
LStr := '';
If value <> Nil Then
   LStr := JStringToString(TJString.Wrap(value));
LKeep     := Self;
LCb       := FCallback;
LToken    := FToken;
FCallback := Nil;
FToken    := Nil;
TThread.Queue(Nil,
   Procedure
   Begin
   Try
      If Assigned(LCb) And ((LToken = Nil) Or (Not LToken.Cancelled)) Then
         LCb(LStr);
   Finally
      If GActiveValueCallbacks <> Nil Then
         GActiveValueCallbacks.Remove(LKeep);
      LKeep := Nil;
      End;
   End);
End;

{ TNeoWebViewAndroidProvider }

Constructor TNeoWebViewAndroidProvider.Create;
Begin
Inherited Create;
FCancelToken := TNeoAndroidCancelToken.Create;
End;

Destructor TNeoWebViewAndroidProvider.Destroy;
Begin
If FCancelToken <> Nil Then
   FCancelToken.Cancelled := True;
StopProgressMonitor;
StopBridgeMonitor;
FreeAndNil(FProgressTimer);
FreeAndNil(FBridgeTimer);
DetachFromHost;
FCancelToken := Nil;
Inherited Destroy;
End;

Procedure TNeoWebViewAndroidProvider.StartBridgeMonitor;
Begin
If FBridgeTimer = Nil Then
   Begin
   FBridgeTimer          := TTimer.Create(Nil);
   FBridgeTimer.Interval := 140;
   FBridgeTimer.OnTimer  := OnBridgeTimerTick;
   End;
FBridgeTimer.Enabled := True;
End;

Procedure TNeoWebViewAndroidProvider.StopBridgeMonitor;
Begin
FBridgePolling := False;
If FBridgeTimer <> Nil Then
   FBridgeTimer.Enabled := False;
End;

Procedure TNeoWebViewAndroidProvider.HandleBridgeDrainJson(Const aJson : String);
Var
   LVal   : TJSONValue;
   LInner : TJSONValue;
   LArr   : TJSONArray;
   LI     : Integer;
   LMsg   : String;
Begin
FBridgePolling := False;
If (aJson = '') Or (aJson = 'null') Or (aJson = '""') Or (aJson = '[]') Then
   Exit;
LVal := TJSONObject.ParseJSONValue(aJson);
If LVal = Nil Then
   Exit;
Try
   LArr   := Nil;
   LInner := Nil;
   If LVal Is TJSONArray Then
      LArr := TJSONArray(LVal)
   Else If LVal Is TJSONString Then
      Begin
      LInner := TJSONObject.ParseJSONValue(TJSONString(LVal).Value);
      If LInner Is TJSONArray Then
         LArr := TJSONArray(LInner);
      End;
   Try
      If LArr <> Nil Then
         For LI := 0 To LArr.Count - 1 Do
            Begin
            LMsg := LArr.Items[LI].Value;
            If LMsg <> '' Then
               DispatchJsBridgePayload(LMsg);
            End;
   Finally
      LInner.Free;
      End;
Finally
   LVal.Free;
   End;
End;

Procedure TNeoWebViewAndroidProvider.OnBridgeTimerTick(aSender : TObject);
Const
   CDrainScript =
      '(function(){' +
      '  var q = window.__NeoUIOutbox;' +
      '  if(!q || !q.length) return "";' +
      '  window.__NeoUIOutbox = [];' +
      '  return JSON.stringify(q);' +
      '})()';
Begin
If (Not FAttached) Or (Not FVisible) Or (FWebView = Nil) Or FBridgePolling Then
   Exit;
FBridgePolling := True;
EvalJS(CDrainScript,
   Procedure(aRes : String)
   Begin
   HandleBridgeDrainJson(aRes);
   End);
End;

Procedure TNeoWebViewAndroidProvider.StartProgressMonitor;
Begin
If FProgressTimer = Nil Then
   Begin
   FProgressTimer          := TTimer.Create(Nil);
   FProgressTimer.Interval := 80;
   FProgressTimer.OnTimer  := OnProgressTimerTick;
   End;
FProgressTimer.Enabled := True;
End;

Procedure TNeoWebViewAndroidProvider.StopProgressMonitor;
Begin
If FProgressTimer <> Nil Then
   FProgressTimer.Enabled := False;
End;

Procedure TNeoWebViewAndroidProvider.OnProgressTimerTick(aSender : TObject);
Begin
If (Not FAttached) Or (FWebView = Nil) Or (Not FIsLoading) Then
   Begin
   StopProgressMonitor;
   Exit;
   End;
CallInUIThread(
   Procedure
   Var
      LProgInt : Integer;
      LUrl     : String;
      LTitle   : String;
   Begin
   If FWebView = Nil Then
      Exit;
   LProgInt := FWebView.getProgress;
   If LProgInt >= 100 Then
      Begin
      SyncNavStateUI;
      InjectBridgeAndInitScriptsUI;
      LUrl   := FCurrentUrl;
      LTitle := FPageTitle;
      TThread.Queue(Nil,
         Procedure
         Begin
         FProgress  := 1.0;
         FIsLoading := False;
         StopProgressMonitor;
         If Assigned(FCallbacks.OnProgress) Then
            FCallbacks.OnProgress(1.0);
         If Assigned(FCallbacks.OnTitleChanged) And (LTitle <> '') Then
            FCallbacks.OnTitleChanged(LTitle);
         If Assigned(FCallbacks.OnUrlChanged) And (LUrl <> '') Then
            FCallbacks.OnUrlChanged(LUrl);
         If Assigned(FCallbacks.OnLoadFinish) Then
            FCallbacks.OnLoadFinish(LUrl);
         End);
      End
   Else If LProgInt > 0 Then
      Begin
      TThread.Queue(Nil,
         Procedure
         Var
            LP : Single;
         Begin
         LP := LProgInt / 100.0;
         If LP > FProgress Then
            Begin
            FProgress := LP;
            If Assigned(FCallbacks.OnProgress) Then
               FCallbacks.OnProgress(FProgress);
            End;
         End);
      End;
   End);
End;

Function TNeoWebViewAndroidProvider.UsesNativeHole : Boolean;
Begin
Result := True;
End;

Procedure TNeoWebViewAndroidProvider.AttachToHost(Const aHostHandle : Pointer; Const aBounds : TRectF; Const aScale : Single);
Begin
If (aHostHandle <> Nil) And (TObject(aHostHandle) Is TNeoCoreControl) Then
   FOwner := TNeoCoreControl(aHostHandle);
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
CallInUIThreadAndWaitFinishing(
   Procedure
   Begin
   FWebView := TJWebView.JavaClass.init(TAndroidHelper.Activity);
   FWebView.setWebViewClient(TJWebViewClient.JavaClass.init);
   FWebView.setWebChromeClient(TJWebChromeClient.JavaClass.init);
   FWebView.setClickable(True);
   FWebView.setFocusable(True);
   FWebView.setFocusableInTouchMode(True);
   ApplySettingsUI;
   TNeoNativeLayerManager.AttachBackgroundView(Pointer(FWebView), True);
   UpdateLayoutParamsUI(FBounds, FScale);
   If FVisible Then
      Begin
      FWebView.setVisibility(TJView.JavaClass.VISIBLE);
      If FOwner <> Nil Then
         TouchManager.RegisterNativeTarget(FWebView As IInterface, FOwner, Nil);
      TThread.Queue(Nil, Procedure Begin StartBridgeMonitor; End);
      End
   Else
      FWebView.setVisibility(TJView.JavaClass.GONE);
   FAttached := True;
   End);
End;

Procedure TNeoWebViewAndroidProvider.DetachFromHost;
Begin
StopProgressMonitor;
StopBridgeMonitor;
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
FAttached := False;
TouchManager.UnregisterNativeTarget(FWebView As IInterface);
CallInUIThreadAndWaitFinishing(
   Procedure
   Var
      LParent : JViewParent;
   Begin
   If FWebView <> Nil Then
      Begin
      FWebView.stopLoading;
      LParent := FWebView.getParent;
      If LParent <> Nil Then
         TJViewGroup.Wrap(LParent).removeView(FWebView);
      FWebView.destroy;
      FWebView := Nil;
      End;
   End);
End;

Procedure TNeoWebViewAndroidProvider.UpdateLayoutParamsUI(Const aBounds : TRectF; Const aScale : Single);
Var
   LScale  : Single;
   LLeft   : Integer;
   LTop    : Integer;
   LWidth  : Integer;
   LHeight : Integer;
   LParams : JFrameLayout_LayoutParams;
Begin
If FWebView = Nil Then
   Exit;
LScale := Max(0.5, aScale);
LLeft   := Round(aBounds.Left * LScale);
LTop    := Round(aBounds.Top * LScale);
LWidth  := Max(0, Round(aBounds.Width * LScale));
LHeight := Max(0, Round(aBounds.Height * LScale));
LParams := TJFrameLayout_LayoutParams.JavaClass.init(LWidth, LHeight);
LParams.setMargins(LLeft, LTop, 0, 0);
FWebView.setLayoutParams(LParams);
FWebView.requestLayout;
End;

Procedure TNeoWebViewAndroidProvider.UpdateBounds(Const aBounds : TRectF; Const aScale : Single);
Begin
FBounds := aBounds;
If aScale > 0 Then
   FScale := aScale;
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   UpdateLayoutParamsUI(FBounds, FScale);
   End);
End;

Procedure TNeoWebViewAndroidProvider.SetVisible(Const aVisible : Boolean);
Begin
FVisible := aVisible;
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   If FWebView = Nil Then
      Exit;
   If FVisible Then
      Begin
      FWebView.setVisibility(TJView.JavaClass.VISIBLE);
      TNeoNativeLayerManager.EnforceOverlayTier;
      If FOwner <> Nil Then
         TouchManager.RegisterNativeTarget(FWebView As IInterface, FOwner, Nil);
      TThread.Queue(Nil, Procedure Begin StartBridgeMonitor; End);
      End
   Else
      Begin
      TThread.Queue(Nil, Procedure Begin StopBridgeMonitor; End);
      TouchManager.UnregisterNativeTarget(FWebView As IInterface);
      FWebView.setVisibility(TJView.JavaClass.GONE);
      End;
   End);
End;

Procedure TNeoWebViewAndroidProvider.SetFocusNative;
Begin
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   If FWebView <> Nil Then
      FWebView.requestFocus(TJView.JavaClass.FOCUS_DOWN, Nil);
   End);
End;

Procedure TNeoWebViewAndroidProvider.Pause;
Begin
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   If FWebView <> Nil Then
      FWebView.onPause;
   End);
End;

Procedure TNeoWebViewAndroidProvider.Resume;
Begin
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   If FWebView <> Nil Then
      FWebView.onResume;
   End);
End;

Procedure TNeoWebViewAndroidProvider.ApplySettingsUI;
Var
   LSettings : JWebSettings;
Begin
If FWebView = Nil Then
   Exit;
LSettings := FWebView.getSettings;
If LSettings = Nil Then
   Exit;
LSettings.setJavaScriptEnabled(FSettings.JavaScriptEnabled);
LSettings.setDomStorageEnabled(FSettings.DomStorageEnabled);
LSettings.setMediaPlaybackRequiresUserGesture(Not FSettings.MediaAutoplay);
LSettings.setSupportZoom(FSettings.ZoomControls);
LSettings.setBuiltInZoomControls(FSettings.ZoomControls);
LSettings.setDisplayZoomControls(False);
LSettings.setAllowFileAccess(True);
LSettings.setAllowContentAccess(True);
LSettings.setUseWideViewPort(True);
LSettings.setLoadWithOverviewMode(True);
If FSettings.UserAgent <> '' Then
   LSettings.setUserAgentString(StringToJString(FSettings.UserAgent));
Case FSettings.CacheMode Of
   wcmDefault:       LSettings.setCacheMode(TJWebSettings.JavaClass.LOAD_DEFAULT);
   wcmNoCache:       LSettings.setCacheMode(TJWebSettings.JavaClass.LOAD_NO_CACHE);
   wcmCacheOnly:     LSettings.setCacheMode(TJWebSettings.JavaClass.LOAD_CACHE_ONLY);
   wcmCacheElseNetwork: LSettings.setCacheMode(TJWebSettings.JavaClass.LOAD_CACHE_ELSE_NETWORK);
   End;
If FSettings.TransparentBackground Then
   FWebView.setBackgroundColor(0);
If FSettings.DevToolsEnabled Then
   TJWebView.JavaClass.setWebContentsDebuggingEnabled(True);
End;

Procedure TNeoWebViewAndroidProvider.ApplySettings(Const aSettings : TNeoWebSettings);
Begin
Inherited ApplySettings(aSettings);
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   ApplySettingsUI;
   End);
End;

Procedure TNeoWebViewAndroidProvider.InjectBridgeAndInitScriptsUI;
Const
   CAndroidOutboxShim =
      '(function(){' +
      '  if(window.__NeoUIBridge) return;' +
      '  window.__NeoUIOutbox = [];' +
      '  window.__NeoUIBridge = {' +
      '    postMessage: function(msg){ window.__NeoUIOutbox.push(String(msg || "")); }' +
      '  };' +
      '})();';
Var
   LI : Integer;
Begin
If FWebView = Nil Then
   Exit;
FWebView.evaluateJavascript(StringToJString(CAndroidOutboxShim + BuildBridgeShimScript), Nil);
For LI := 0 To High(FInitScripts) Do
   FWebView.evaluateJavascript(StringToJString(FInitScripts[LI]), Nil);
End;

Procedure TNeoWebViewAndroidProvider.SyncNavStateUI;
Var
   LUrl   : String;
   LTitle : String;
Begin
If FWebView = Nil Then
   Exit;
FCanGoBack    := FWebView.canGoBack;
FCanGoForward := FWebView.canGoForward;
If FWebView.getUrl <> Nil Then
   LUrl := JStringToString(FWebView.getUrl)
Else
   LUrl := FCurrentUrl;
If FWebView.getTitle <> Nil Then
   LTitle := JStringToString(FWebView.getTitle)
Else
   LTitle := FPageTitle;
FCurrentUrl := LUrl;
FPageTitle  := LTitle;
End;

Procedure TNeoWebViewAndroidProvider.LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders);
Var
   LReq    : TNeoWebNavRequest;
   LAction : TNeoWebNavAction;
   LUrl    : String;
   LHdrs   : TNeoWebHeaders;
Begin
LReq.Url          := aUrl;
LReq.IsMainFrame  := True;
LReq.IsUserGesture := True;
LReq.IsRedirect   := False;
LAction := CheckNavigationPolicy(LReq);
If LAction = wnaCancel Then
   Exit;
LUrl  := aUrl;
LHdrs := aHeaders;
FCurrentUrl := LUrl;
FIsLoading  := True;
FProgress   := 0.1;
If Assigned(FCallbacks.OnLoadStart) Then
   FCallbacks.OnLoadStart(LUrl);
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
StartProgressMonitor;
CallInUIThread(
   Procedure
   Var
      LHashMap : JHashMap;
      LMap     : JMap;
      LI       : Integer;
   Begin
   If FWebView = Nil Then
      Exit;
   If Length(LHdrs) > 0 Then
      Begin
      LHashMap := TJHashMap.JavaClass.init;
      For LI := 0 To High(LHdrs) Do
         LHashMap.put(StringToJString(LHdrs[LI].Name), StringToJString(LHdrs[LI].Value));
      LMap := TJMap.Wrap((LHashMap As ILocalObject).GetObjectID);
      FWebView.loadUrl(StringToJString(LUrl), LMap);
      End
   Else
      FWebView.loadUrl(StringToJString(LUrl));
   InjectBridgeAndInitScriptsUI;
   SyncNavStateUI;
   End);
End;

Procedure TNeoWebViewAndroidProvider.LoadHtml(Const aHtml : String; Const aBaseUrl : String);
Var
   LHtml    : String;
   LBaseUrl : String;
Begin
LHtml := aHtml;
If aBaseUrl = '' Then
   LBaseUrl := 'https://neoui.local/'
Else
   LBaseUrl := aBaseUrl;
FCurrentUrl := LBaseUrl;
FIsLoading  := True;
FProgress   := 0.1;
If Assigned(FCallbacks.OnLoadStart) Then
   FCallbacks.OnLoadStart(LBaseUrl);
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
StartProgressMonitor;
CallInUIThread(
   Procedure
   Begin
   If FWebView = Nil Then
      Exit;
   FWebView.loadDataWithBaseURL(
      StringToJString(LBaseUrl),
      StringToJString(LHtml),
      StringToJString('text/html'),
      StringToJString('UTF-8'),
      Nil);
   InjectBridgeAndInitScriptsUI;
   SyncNavStateUI;
   End);
End;

Procedure TNeoWebViewAndroidProvider.GoBack;
Begin
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   If (FWebView <> Nil) And FWebView.canGoBack Then
      Begin
      FWebView.goBack;
      SyncNavStateUI;
      End;
   End);
End;

Procedure TNeoWebViewAndroidProvider.GoForward;
Begin
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   If (FWebView <> Nil) And FWebView.canGoForward Then
      Begin
      FWebView.goForward;
      SyncNavStateUI;
      End;
   End);
End;

Procedure TNeoWebViewAndroidProvider.Reload;
Begin
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   If FWebView <> Nil Then
      FWebView.reload;
   End);
End;

Procedure TNeoWebViewAndroidProvider.Stop;
Begin
StopProgressMonitor;
FIsLoading := False;
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   If FWebView <> Nil Then
      FWebView.stopLoading;
   End);
End;

Procedure TNeoWebViewAndroidProvider.EvalJS(Const aScript : String; Const aCallback : TProc<String>);
Var
   LScript : String;
   LCb     : TProc<String>;
   LToken  : INeoAndroidCancelToken;
Begin
LScript := aScript;
LCb     := aCallback;
LToken  := FCancelToken;
If (Not FAttached) Or (FWebView = Nil) Then
   Begin
   If Assigned(LCb) Then
      LCb('');
   Exit;
   End;
CallInUIThread(
   Procedure
   Var
      LValCb : JValueCallback;
   Begin
   If (FWebView = Nil) Or ((LToken <> Nil) And LToken.Cancelled) Then
      Exit;
   If Assigned(LCb) Then
      Begin
      LValCb := TNeoAndroidValueCallback.Create(LCb, LToken);
      If GActiveValueCallbacks <> Nil Then
         GActiveValueCallbacks.Add(LValCb);
      End
   Else
      LValCb := Nil;
   FWebView.evaluateJavascript(StringToJString(LScript), LValCb);
   End);
End;

Procedure TNeoWebViewAndroidProvider.AddInitScript(Const aScript : String);
Begin
Inherited AddInitScript(aScript);
If FAttached And (FWebView <> Nil) Then
   EvalJS(aScript);
End;

Procedure TNeoWebViewAndroidProvider.SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie);
Var
   LUrl : String;
   LVal : String;
Begin
LUrl := aUrl;
LVal := aCookie.Name + '=' + aCookie.Value;
If aCookie.Path <> '' Then
   LVal := LVal + '; Path=' + aCookie.Path;
If aCookie.Domain <> '' Then
   LVal := LVal + '; Domain=' + aCookie.Domain;
If aCookie.Secure Then
   LVal := LVal + '; Secure';
If aCookie.HttpOnly Then
   LVal := LVal + '; HttpOnly';
CallInUIThread(
   Procedure
   Var
      LMgr : JCookieManager;
   Begin
   LMgr := TJCookieManager.JavaClass.getInstance;
   If LMgr <> Nil Then
      Begin
      LMgr.setCookie(StringToJString(LUrl), StringToJString(LVal));
      LMgr.flush;
      End;
   End);
End;

Procedure TNeoWebViewAndroidProvider.GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>);
Var
   LUrl : String;
   LCb  : TProc<TNeoWebCookies>;
Begin
If Not Assigned(aCallback) Then
   Exit;
LUrl := aUrl;
LCb  := aCallback;
CallInUIThread(
   Procedure
   Var
      LMgr    : JCookieManager;
      LRaw    : String;
      LParts  : TArray<String>;
      LPair   : String;
      LEq     : Integer;
      LRes    : TNeoWebCookies;
      LI      : Integer;
      LIdx    : Integer;
   Begin
   LRes := Nil;
   LMgr := TJCookieManager.JavaClass.getInstance;
   If (LMgr <> Nil) And (LMgr.getCookie(StringToJString(LUrl)) <> Nil) Then
      Begin
      LRaw := JStringToString(LMgr.getCookie(StringToJString(LUrl)));
      LParts := LRaw.Split([';']);
      SetLength(LRes, Length(LParts));
      LIdx := 0;
      For LI := 0 To High(LParts) Do
         Begin
         LPair := Trim(LParts[LI]);
         LEq := Pos('=', LPair);
         If LEq > 1 Then
            Begin
            LRes[LIdx].Name  := Trim(Copy(LPair, 1, LEq - 1));
            LRes[LIdx].Value := Trim(Copy(LPair, LEq + 1, MaxInt));
            Inc(LIdx);
            End;
         End;
      SetLength(LRes, LIdx);
      End;
   TThread.Queue(Nil,
      Procedure
      Begin
      If Assigned(LCb) Then
         LCb(LRes);
      End);
   End);
End;

Procedure TNeoWebViewAndroidProvider.ClearCookies;
Begin
CallInUIThread(
   Procedure
   Var
      LMgr : JCookieManager;
   Begin
   LMgr := TJCookieManager.JavaClass.getInstance;
   If LMgr <> Nil Then
      Begin
      LMgr.removeAllCookies(Nil);
      LMgr.flush;
      End;
   End);
End;

Procedure TNeoWebViewAndroidProvider.ClearCache;
Begin
If (Not FAttached) Or (FWebView = Nil) Then
   Exit;
CallInUIThread(
   Procedure
   Begin
   If FWebView <> Nil Then
      FWebView.clearCache(True);
   End);
End;

Procedure TNeoWebViewAndroidProvider.ClearStorage;
Begin
CallInUIThread(
   Procedure
   Var
      LStorage : JWebStorage;
   Begin
   LStorage := TJWebStorage.JavaClass.getInstance;
   If LStorage <> Nil Then
      LStorage.deleteAllData;
   End);
End;

Procedure TNeoWebViewAndroidProvider.CaptureScreenshot(Const aCallback : TProc<ISkImage>);
Begin
If Assigned(aCallback) Then
   aCallback(Nil);
End;

Initialization
   GActiveValueCallbacks := TInterfaceList.Create;
   RegisterNeoWebViewProvider(TNeoWebViewAndroidProvider, 100);

Finalization
   FreeAndNil(GActiveValueCallbacks);

{$ENDIF}

End.
