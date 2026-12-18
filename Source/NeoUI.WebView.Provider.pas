{*******************************************************************************
  NeoUI - Contrato de Provider Multiplataforma para TNeoWebView
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1
*******************************************************************************}
Unit NeoUI.WebView.Provider;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Skia,
   NeoUI.Interfaces;

Type
   TNeoWebNavStartProc    = Reference To Procedure(Const aReq : TNeoWebNavRequest; Var aAction : TNeoWebNavAction);
   TNeoWebUrlProc         = Reference To Procedure(Const aUrl : String);
   TNeoWebProgressProc    = Reference To Procedure(Const aProgress : Single);
   TNeoWebTitleProc       = Reference To Procedure(Const aTitle : String);
   TNeoWebJsMessageProc   = Reference To Procedure(Const aChannel, aPayload : String);
   TNeoWebErrorProc       = Reference To Procedure(Const aError : TNeoWebErrorInfo);
   TNeoWebDownloadProc    = Reference To Procedure(Const aInfo : TNeoWebDownloadInfo);
   TNeoWebConsoleProc     = Reference To Procedure(Const aLevel : TNeoWebConsoleLevel;
                                                   Const aMessage, aSource : String; Const aLine : Integer);
   TNeoWebPermissionProc  = Reference To Procedure(Const aKind : TNeoWebPermissionKind; Const aOrigin : String;
                                                   Var aAllow : Boolean);
   TNeoWebSslErrorProc    = Reference To Procedure(Const aUrl, aReason : String; Var aProceed : Boolean);
   TNeoWebJsDialogProc    = Reference To Procedure(Const aKind : TNeoWebDialogKind;
                                                   Const aMessage, aDefaultPrompt : String;
                                                   Const aRespond : TProc<Boolean, String>);
   TNeoWebFileChooserProc = Reference To Procedure(Const aAcceptTypes : TArray<String>; Const aMultiple : Boolean;
                                                   Const aRespond : TProc<TArray<String>>);

   TNeoWebViewCallbacks = Record
      OnNavigationStart : TNeoWebNavStartProc;
      OnLoadStart       : TNeoWebUrlProc;
      OnLoadFinish      : TNeoWebUrlProc;
      OnProgress        : TNeoWebProgressProc;
      OnTitleChanged    : TNeoWebTitleProc;
      OnUrlChanged      : TNeoWebUrlProc;
      OnNewWindow       : TNeoWebUrlProc;
      OnJsMessage       : TNeoWebJsMessageProc;
      OnLoadError       : TNeoWebErrorProc;
      OnDownload        : TNeoWebDownloadProc;
      OnConsoleMessage  : TNeoWebConsoleProc;
      OnPermission      : TNeoWebPermissionProc;
      OnSslError        : TNeoWebSslErrorProc;
      OnJsDialog        : TNeoWebJsDialogProc;
      OnFileChooser     : TNeoWebFileChooserProc;
   End;

   { Base abstrata para os provedores nativos de WebView (Windows, Android, iOS, macOS, Fake) }
   TNeoWebViewProvider = Class Abstract(TObject, IInterface)
   Protected
      FCallbacks      : TNeoWebViewCallbacks;
      FSettings       : TNeoWebSettings;
      FInitScripts    : TArray<String>;
      FAllowedDomains : TArray<String>;
      FBlockedSchemes : TArray<String>;
      FVisible        : Boolean;
      FBounds         : TRectF;
      FScale          : Single;
      FCurrentUrl     : String;
      FPageTitle      : String;
      FProgress       : Single;
      FIsLoading      : Boolean;
      FCanGoBack      : Boolean;
      FCanGoForward   : Boolean;
      { IInterface }
      Function QueryInterface(Const IID : TGUID; Out Obj) : HResult; StdCall;
      Function _AddRef  : Integer; StdCall;
      Function _Release : Integer; StdCall;

      Function CheckNavigationPolicy(Const aReq : TNeoWebNavRequest) : TNeoWebNavAction;
      Procedure DispatchJsBridgePayload(Const aRawJson : String);
   Public
      Class Function BuildBridgeShimScript : String; Static;
      Class Function ExtractDomainFromUrl(Const aUrl : String) : String; Static;
      Class Function ExtractSchemeFromUrl(Const aUrl : String) : String; Static;
      Class Function UnescapeJsonString(Const aRaw : String) : String; Static;
      Constructor Create; Virtual;
      Destructor  Destroy; Override;

      { Ciclo de vida e hospedagem nativa }
      Procedure AttachToHost(Const aHostHandle : Pointer; Const aBounds : TRectF; Const aScale : Single); Virtual; Abstract;
      Procedure DetachFromHost; Virtual; Abstract;
      Procedure UpdateBounds(Const aBounds : TRectF; Const aScale : Single); Virtual; Abstract;
      Procedure SetVisible(Const aVisible : Boolean); Virtual; Abstract;
      Procedure SetFocusNative; Virtual;
      Procedure Pause; Virtual;
      Procedure Resume; Virtual;

      { Navegação }
      Procedure LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders = Nil); Virtual; Abstract;
      Procedure LoadHtml(Const aHtml : String; Const aBaseUrl : String = ''); Virtual; Abstract;
      Procedure LoadFile(Const aFilePath : String); Virtual;
      Procedure GoBack; Virtual; Abstract;
      Procedure GoForward; Virtual; Abstract;
      Procedure Reload; Virtual; Abstract;
      Procedure Stop; Virtual; Abstract;

      { JavaScript & Bridge }
      Procedure EvalJS(Const aScript : String; Const aCallback : TProc<String> = Nil); Virtual; Abstract;
      Procedure AddInitScript(Const aScript : String); Virtual;

      { Cookies, Cache e Sessão }
      Procedure SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie); Virtual;
      Procedure GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>); Virtual;
      Procedure ClearCookies; Virtual;
      Procedure ClearCache; Virtual;
      Procedure ClearStorage; Virtual;

      { Captura, Impressão e DevTools }
      Procedure CaptureScreenshot(Const aCallback : TProc<ISkImage>); Virtual;
      Procedure PrintToPdf(Const aFilePath : String; Const aCallback : TProc<Boolean>); Virtual;
      Procedure OpenDevTools; Virtual;

      { Configuração e Callbacks }
      Procedure ApplySettings(Const aSettings : TNeoWebSettings); Virtual;
      Procedure SetAllowedDomains(Const aDomains : TArray<String>);
      Procedure SetBlockedSchemes(Const aSchemes : TArray<String>);
      Procedure SetCallbacks(Const aCallbacks : TNeoWebViewCallbacks);

      { Estado }
      Function UsesNativeHole : Boolean; Virtual;
      Function NeedsAirspaceFreeze : Boolean; Virtual;
      Property CurrentUrl   : String  Read FCurrentUrl;
      Property PageTitle    : String  Read FPageTitle;
      Property Progress     : Single  Read FProgress;
      Property IsLoading    : Boolean Read FIsLoading;
      Property CanGoBack    : Boolean Read FCanGoBack;
      Property CanGoForward : Boolean Read FCanGoForward;
      Property Settings     : TNeoWebSettings Read FSettings;
   End;

   TNeoWebViewProviderClass = Class Of TNeoWebViewProvider;

Function  DefaultNeoWebSettings : TNeoWebSettings;
Procedure RegisterNeoWebViewProvider(Const aProviderClass : TNeoWebViewProviderClass; Const aPriority : Integer = 0);
Function  CreateNeoWebViewProvider : TNeoWebViewProvider;
Function  HasNeoWebViewProvider : Boolean;

Implementation

Uses
   System.JSON,
   System.NetEncoding;

Var
   GWebViewProviderClass    : TNeoWebViewProviderClass = Nil;
   GWebViewProviderPriority : Integer = Low(Integer);

Function DefaultNeoWebSettings : TNeoWebSettings;
Begin
Result.JavaScriptEnabled     := True;
Result.DomStorageEnabled     := True;
Result.MediaAutoplay         := False;
Result.ZoomControls          := False;
Result.ZoomFactor            := 1.0;
Result.UserAgent             := '';
Result.TransparentBackground := False;
Result.PrivateMode           := False;
Result.DevToolsEnabled       := {$IFDEF DEBUG}True{$ELSE}False{$ENDIF};
Result.ScrollEnabled         := True;
Result.BounceEnabled         := True;
Result.CacheMode             := TNeoWebCacheMode.wcmDefault;
Result.ColorScheme           := TNeoWebColorScheme.wcsAuto;
Result.NativeDialogs         := True;
End;

Procedure RegisterNeoWebViewProvider(Const aProviderClass : TNeoWebViewProviderClass; Const aPriority : Integer);
Begin
If (aProviderClass <> Nil) And ((GWebViewProviderClass = Nil) Or (aPriority >= GWebViewProviderPriority)) Then
   Begin
   GWebViewProviderClass    := aProviderClass;
   GWebViewProviderPriority := aPriority;
   End;
End;

Function HasNeoWebViewProvider : Boolean;
Begin
Result := GWebViewProviderClass <> Nil;
End;

Function CreateNeoWebViewProvider : TNeoWebViewProvider;
Begin
If GWebViewProviderClass <> Nil Then
   Result := GWebViewProviderClass.Create
Else
   Result := Nil;
End;

{ TNeoWebViewProvider }

Constructor TNeoWebViewProvider.Create;
Begin
Inherited Create;
FSettings     := DefaultNeoWebSettings;
FVisible      := False;
FScale        := 1.0;
FProgress     := 0.0;
FIsLoading    := False;
FCanGoBack    := False;
FCanGoForward := False;
End;

Destructor TNeoWebViewProvider.Destroy;
Begin
Inherited Destroy;
End;

Function TNeoWebViewProvider.QueryInterface(Const IID : TGUID; Out Obj) : HResult;
Begin
If GetInterface(IID, Obj) Then
   Result := S_OK
Else
   Result := E_NOINTERFACE;
End;

Function TNeoWebViewProvider._AddRef : Integer;
Begin
Result := -1;
End;

Function TNeoWebViewProvider._Release : Integer;
Begin
Result := -1;
End;

Class Function TNeoWebViewProvider.BuildBridgeShimScript : String;
Begin
Result :=
   '(function(){' +
   '  if(window.NeoUI && window.NeoUI.__installed) return;' +
   '  window.NeoUI = {' +
   '    __installed: true,' +
   '    postMessage: function(channel, payload){' +
   '      var msg = JSON.stringify({c: String(channel || ""), p: (typeof payload === "string") ? payload : JSON.stringify(payload === undefined ? "" : payload)});' +
   '      if(window.chrome && window.chrome.webview && window.chrome.webview.postMessage){' +
   '        window.chrome.webview.postMessage(msg);' +
   '      } else if(window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.NeoUI){' +
   '        window.webkit.messageHandlers.NeoUI.postMessage(msg);' +
   '      } else if(window.__NeoUIBridge && window.__NeoUIBridge.postMessage){' +
   '        window.__NeoUIBridge.postMessage(msg);' +
   '      } else {' +
   '        try { window.location.href = "neoui-bridge://" + encodeURIComponent(msg); } catch(e){}' +
   '      }' +
   '    }' +
   '  };' +
   '})();';
End;

Class Function TNeoWebViewProvider.ExtractSchemeFromUrl(Const aUrl : String) : String;
Var
   LPos : Integer;
Begin
LPos := Pos(':', aUrl);
If LPos > 1 Then
   Result := LowerCase(Trim(Copy(aUrl, 1, LPos - 1)))
Else
   Result := '';
End;

Class Function TNeoWebViewProvider.ExtractDomainFromUrl(Const aUrl : String) : String;
Var
   LS   : String;
   LPos : Integer;
Begin
LS := LowerCase(Trim(aUrl));
LPos := Pos('://', LS);
If LPos > 0 Then
   Delete(LS, 1, LPos + 2);
LPos := Pos('/', LS);
If LPos > 0 Then
   LS := Copy(LS, 1, LPos - 1);
LPos := Pos('?', LS);
If LPos > 0 Then
   LS := Copy(LS, 1, LPos - 1);
LPos := Pos(':', LS);
If LPos > 0 Then
   LS := Copy(LS, 1, LPos - 1);
Result := LS;
End;

Class Function TNeoWebViewProvider.UnescapeJsonString(Const aRaw : String) : String;
Var
   LVal : TJSONValue;
Begin
Result := aRaw;
If Trim(aRaw) = '' Then
   Exit;
LVal := TJSONObject.ParseJSONValue(aRaw);
If LVal <> Nil Then
   Try
      If LVal Is TJSONString Then
         Result := TJSONString(LVal).Value
      Else If LVal Is TJSONNull Then
         Result := ''
      Else
         Result := LVal.ToString;
   Finally
      LVal.Free;
      End;
End;

Procedure TNeoWebViewProvider.DispatchJsBridgePayload(Const aRawJson : String);
Var
   LObj     : TJSONObject;
   LVal     : TJSONValue;
   LChannel : String;
   LPayload : String;
Begin
If Not Assigned(FCallbacks.OnJsMessage) Then
   Exit;
LChannel := '';
LPayload := aRawJson;
LVal := TJSONObject.ParseJSONValue(aRawJson);
If LVal <> Nil Then
   Try
      If LVal Is TJSONObject Then
         Begin
         LObj := TJSONObject(LVal);
         LObj.TryGetValue<String>('c', LChannel);
         LObj.TryGetValue<String>('p', LPayload);
         End
      Else If LVal Is TJSONString Then
         Begin
         { Duplo-encapsulamento (ex.: JSON stringificado em WebView2) }
         LPayload := TJSONString(LVal).Value;
         Var LInner := TJSONObject.ParseJSONValue(LPayload);
         If LInner <> Nil Then
            Try
               If LInner Is TJSONObject Then
                  Begin
                  TJSONObject(LInner).TryGetValue<String>('c', LChannel);
                  TJSONObject(LInner).TryGetValue<String>('p', LPayload);
                  End;
            Finally
               LInner.Free;
               End;
         End;
   Finally
      LVal.Free;
      End;
FCallbacks.OnJsMessage(LChannel, LPayload);
End;

Function TNeoWebViewProvider.CheckNavigationPolicy(Const aReq : TNeoWebNavRequest) : TNeoWebNavAction;
Var
   LScheme  : String;
   LDomain  : String;
   LItem    : String;
   LAllowed : Boolean;
Begin
Result := TNeoWebNavAction.wnaAllow;

{ 1. Interceptação interna da bridge URL (fallback universal) }
If aReq.Url.StartsWith('neoui-bridge://', True) Then
   Begin
   DispatchJsBridgePayload(TNetEncoding.URL.Decode(Copy(aReq.Url, 16, MaxInt)));
   Exit(TNeoWebNavAction.wnaCancel);
   End;

{ 2. Esquemas bloqueados }
If Length(FBlockedSchemes) > 0 Then
   Begin
   LScheme := ExtractSchemeFromUrl(aReq.Url);
   For LItem In FBlockedSchemes Do
      If SameText(LScheme, Trim(LItem)) Then
         Exit(TNeoWebNavAction.wnaCancel);
   End;

{ 3. Lista branca de domínios (apenas para http/https) }
If Length(FAllowedDomains) > 0 Then
   Begin
   LScheme := ExtractSchemeFromUrl(aReq.Url);
   If SameText(LScheme, 'http') Or SameText(LScheme, 'https') Then
      Begin
      LDomain  := ExtractDomainFromUrl(aReq.Url);
      LAllowed := False;
      For LItem In FAllowedDomains Do
         Begin
         Var LPat := LowerCase(Trim(LItem));
         If (LPat <> '') And ((LDomain = LPat) Or LDomain.EndsWith('.' + LPat)) Then
            Begin
            LAllowed := True;
            Break;
            End;
         End;
      If Not LAllowed Then
         Exit(TNeoWebNavAction.wnaCancel);
      End;
   End;

{ 4. Callback do usuário }
If Assigned(FCallbacks.OnNavigationStart) Then
   FCallbacks.OnNavigationStart(aReq, Result);
End;

Procedure TNeoWebViewProvider.SetFocusNative;
Begin
End;

Procedure TNeoWebViewProvider.Pause;
Begin
End;

Procedure TNeoWebViewProvider.Resume;
Begin
End;

Procedure TNeoWebViewProvider.LoadFile(Const aFilePath : String);
Var
   LUrl : String;
Begin
If Trim(aFilePath) = '' Then
   Exit;
LUrl := 'file:///' + StringReplace(aFilePath, '\', '/', [rfReplaceAll]);
LoadUrl(LUrl);
End;

Procedure TNeoWebViewProvider.AddInitScript(Const aScript : String);
Begin
If Trim(aScript) = '' Then
   Exit;
SetLength(FInitScripts, Length(FInitScripts) + 1);
FInitScripts[High(FInitScripts)] := aScript;
End;

Procedure TNeoWebViewProvider.SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie);
Begin
End;

Procedure TNeoWebViewProvider.GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>);
Begin
If Assigned(aCallback) Then
   aCallback(Nil);
End;

Procedure TNeoWebViewProvider.ClearCookies;
Begin
End;

Procedure TNeoWebViewProvider.ClearCache;
Begin
End;

Procedure TNeoWebViewProvider.ClearStorage;
Begin
End;

Procedure TNeoWebViewProvider.CaptureScreenshot(Const aCallback : TProc<ISkImage>);
Begin
If Assigned(aCallback) Then
   aCallback(Nil);
End;

Procedure TNeoWebViewProvider.PrintToPdf(Const aFilePath : String; Const aCallback : TProc<Boolean>);
Begin
If Assigned(aCallback) Then
   aCallback(False);
End;

Procedure TNeoWebViewProvider.OpenDevTools;
Begin
End;

Procedure TNeoWebViewProvider.ApplySettings(Const aSettings : TNeoWebSettings);
Begin
FSettings := aSettings;
End;

Procedure TNeoWebViewProvider.SetAllowedDomains(Const aDomains : TArray<String>);
Begin
FAllowedDomains := Copy(aDomains);
End;

Procedure TNeoWebViewProvider.SetBlockedSchemes(Const aSchemes : TArray<String>);
Begin
FBlockedSchemes := Copy(aSchemes);
End;

Procedure TNeoWebViewProvider.SetCallbacks(Const aCallbacks : TNeoWebViewCallbacks);
Begin
FCallbacks := aCallbacks;
End;

Function TNeoWebViewProvider.UsesNativeHole : Boolean;
Begin
Result := False;
End;

Function TNeoWebViewProvider.NeedsAirspaceFreeze : Boolean;
Begin
Result := False;
End;

End.
