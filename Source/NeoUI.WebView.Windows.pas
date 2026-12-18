{*******************************************************************************
  NeoUI - Provedor Nativo Windows Edge WebView2 (ICoreWebView2) para TNeoWebView
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1
*******************************************************************************}
Unit NeoUI.WebView.Windows;

Interface

{$IFDEF MSWINDOWS}
Uses
   Winapi.Windows,
   Winapi.ActiveX,
   Winapi.ShellAPI,
   Winapi.WebView2,
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Math,
   System.IOUtils,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.WebView.Provider;

Type
   TNeoWebViewWindowsProvider = Class(TNeoWebViewProvider)
   Private
      FHostWnd       : HWND;
      FEnv           : ICoreWebView2Environment;
      FController    : ICoreWebView2Controller;
      FWebView       : ICoreWebView2;
      FReady         : Boolean;
      FInitializing  : Boolean;
      FDetached      : Boolean;
      FPendingUrl    : String;
      FPendingHtml   : String;
      FHasPendingUrl : Boolean;
      FHasPendingHtml: Boolean;

      FNavStartTok   : EventRegistrationToken;
      FNavDoneTok    : EventRegistrationToken;
      FSourceTok     : EventRegistrationToken;
      FHistoryTok    : EventRegistrationToken;
      FTitleTok      : EventRegistrationToken;
      FMsgTok        : EventRegistrationToken;
      FNewWinTok     : EventRegistrationToken;
      FPermTok       : EventRegistrationToken;
      FDialogTok     : EventRegistrationToken;

      Procedure OnEnvironmentCreated(aResult : HResult; Const aEnv : ICoreWebView2Environment);
      Procedure OnControllerCreated(aResult : HResult; Const aController : ICoreWebView2Controller);
      Procedure RegisterWebViewEvents;
      Procedure UnregisterWebViewEvents;
      Procedure ApplyAllSettingsNow;
      Procedure ApplyBoundsNow;
      Procedure ApplyVisibilityNow;
      Procedure FlushPendingNavigation;
      Procedure UpdateNavCapabilities;
      Procedure HandleNavigationStarting(Const aSender : ICoreWebView2; Const aArgs : ICoreWebView2NavigationStartingEventArgs);
      Procedure HandleNavigationCompleted(Const aSender : ICoreWebView2; Const aArgs : ICoreWebView2NavigationCompletedEventArgs);
      Procedure HandleSourceChanged(Const aSender : ICoreWebView2);
      Procedure HandleHistoryChanged(Const aSender : ICoreWebView2);
      Procedure HandleTitleChanged(Const aSender : ICoreWebView2);
      Procedure HandleWebMessage(Const aSender : ICoreWebView2; Const aArgs : ICoreWebView2WebMessageReceivedEventArgs);
      Procedure HandleNewWindow(Const aSender : ICoreWebView2; Const aArgs : ICoreWebView2NewWindowRequestedEventArgs);
      Procedure HandlePermission(Const aSender : ICoreWebView2; Const aArgs : ICoreWebView2PermissionRequestedEventArgs);
      Procedure HandleScriptDialog(Const aSender : ICoreWebView2; Const aArgs : ICoreWebView2ScriptDialogOpeningEventArgs);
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

      Procedure SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie); Override;
      Procedure GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>); Override;
      Procedure ClearCookies; Override;
      Procedure ClearCache; Override;
      Procedure ClearStorage; Override;

      Procedure CaptureScreenshot(Const aCallback : TProc<ISkImage>); Override;
      Procedure PrintToPdf(Const aFilePath : String; Const aCallback : TProc<Boolean>); Override;
      Procedure OpenDevTools; Override;

      Procedure ApplySettings(Const aSettings : TNeoWebSettings); Override;
      Function  NeedsAirspaceFreeze : Boolean; Override;
   End;
{$ENDIF}

Implementation

{$IFDEF MSWINDOWS}
Type
   TCreateCoreWebView2EnvironmentWithOptionsFunc = Function(
      browserExecutableFolder : PWideChar;
      userDataFolder : PWideChar;
      Const environmentOptions : ICoreWebView2EnvironmentOptions;
      Const environmentCreatedHandler : ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler) : HResult; StdCall;

   TEnvCompletedHandler = Class(TInterfacedObject, ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler)
   Private
      FProc : TProc<HResult, ICoreWebView2Environment>;
   Public
      Constructor Create(Const aProc : TProc<HResult, ICoreWebView2Environment>);
      Function Invoke(errorCode : HResult; Const createdEnvironment : ICoreWebView2Environment) : HResult; StdCall;
   End;

   TControllerCompletedHandler = Class(TInterfacedObject, ICoreWebView2CreateCoreWebView2ControllerCompletedHandler)
   Private
      FProc : TProc<HResult, ICoreWebView2Controller>;
   Public
      Constructor Create(Const aProc : TProc<HResult, ICoreWebView2Controller>);
      Function Invoke(errorCode : HResult; Const createdController : ICoreWebView2Controller) : HResult; StdCall;
   End;

   TNavStartHandler = Class(TInterfacedObject, ICoreWebView2NavigationStartingEventHandler)
   Private
      FProc : TProc<ICoreWebView2, ICoreWebView2NavigationStartingEventArgs>;
   Public
      Constructor Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2NavigationStartingEventArgs>);
      Function Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2NavigationStartingEventArgs) : HResult; StdCall;
   End;

   TNavCompletedHandler = Class(TInterfacedObject, ICoreWebView2NavigationCompletedEventHandler)
   Private
      FProc : TProc<ICoreWebView2, ICoreWebView2NavigationCompletedEventArgs>;
   Public
      Constructor Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2NavigationCompletedEventArgs>);
      Function Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2NavigationCompletedEventArgs) : HResult; StdCall;
   End;

   TSourceChangedHandler = Class(TInterfacedObject, ICoreWebView2SourceChangedEventHandler)
   Private
      FProc : TProc<ICoreWebView2>;
   Public
      Constructor Create(Const aProc : TProc<ICoreWebView2>);
      Function Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2SourceChangedEventArgs) : HResult; StdCall;
   End;

   THistoryChangedHandler = Class(TInterfacedObject, ICoreWebView2HistoryChangedEventHandler)
   Private
      FProc : TProc<ICoreWebView2>;
   Public
      Constructor Create(Const aProc : TProc<ICoreWebView2>);
      Function Invoke(Const sender : ICoreWebView2; Const args : IUnknown) : HResult; StdCall;
   End;

   TTitleChangedHandler = Class(TInterfacedObject, ICoreWebView2DocumentTitleChangedEventHandler)
   Private
      FProc : TProc<ICoreWebView2>;
   Public
      Constructor Create(Const aProc : TProc<ICoreWebView2>);
      Function Invoke(Const sender : ICoreWebView2; Const args : IUnknown) : HResult; StdCall;
   End;

   TWebMessageHandler = Class(TInterfacedObject, ICoreWebView2WebMessageReceivedEventHandler)
   Private
      FProc : TProc<ICoreWebView2, ICoreWebView2WebMessageReceivedEventArgs>;
   Public
      Constructor Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2WebMessageReceivedEventArgs>);
      Function Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2WebMessageReceivedEventArgs) : HResult; StdCall;
   End;

   TNewWindowHandler = Class(TInterfacedObject, ICoreWebView2NewWindowRequestedEventHandler)
   Private
      FProc : TProc<ICoreWebView2, ICoreWebView2NewWindowRequestedEventArgs>;
   Public
      Constructor Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2NewWindowRequestedEventArgs>);
      Function Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2NewWindowRequestedEventArgs) : HResult; StdCall;
   End;

   TPermissionHandler = Class(TInterfacedObject, ICoreWebView2PermissionRequestedEventHandler)
   Private
      FProc : TProc<ICoreWebView2, ICoreWebView2PermissionRequestedEventArgs>;
   Public
      Constructor Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2PermissionRequestedEventArgs>);
      Function Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2PermissionRequestedEventArgs) : HResult; StdCall;
   End;

   TScriptDialogHandler = Class(TInterfacedObject, ICoreWebView2ScriptDialogOpeningEventHandler)
   Private
      FProc : TProc<ICoreWebView2, ICoreWebView2ScriptDialogOpeningEventArgs>;
   Public
      Constructor Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2ScriptDialogOpeningEventArgs>);
      Function Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2ScriptDialogOpeningEventArgs) : HResult; StdCall;
   End;

   TExecScriptHandler = Class(TInterfacedObject, ICoreWebView2ExecuteScriptCompletedHandler)
   Private
      FCallback : TProc<String>;
   Public
      Constructor Create(Const aCallback : TProc<String>);
      Function Invoke(errorCode : HResult; resultObjectAsJson : PWideChar) : HResult; StdCall;
   End;

   TCapturePreviewHandler = Class(TInterfacedObject, ICoreWebView2CapturePreviewCompletedHandler)
   Private
      FStream   : TMemoryStream;
      FCallback : TProc<ISkImage>;
   Public
      Constructor Create(aStream : TMemoryStream; Const aCallback : TProc<ISkImage>);
      Destructor  Destroy; Override;
      Function Invoke(errorCode : HResult) : HResult; StdCall;
   End;

   TPrintToPdfHandler = Class(TInterfacedObject, ICoreWebView2PrintToPdfCompletedHandler)
   Private
      FCallback : TProc<Boolean>;
   Public
      Constructor Create(Const aCallback : TProc<Boolean>);
      Function Invoke(errorCode : HResult; isSuccessful : Integer) : HResult; StdCall;
   End;

   TGetCookiesHandler = Class(TInterfacedObject, ICoreWebView2GetCookiesCompletedHandler)
   Private
      FCallback : TProc<TNeoWebCookies>;
   Public
      Constructor Create(Const aCallback : TProc<TNeoWebCookies>);
      Function Invoke(aErrorCode : HResult; Const cookieList : ICoreWebView2CookieList) : HResult; StdCall;
   End;

Var
   GWebView2LoaderLib : HMODULE = 0;
   GCreateEnvFunc     : TCreateCoreWebView2EnvironmentWithOptionsFunc = Nil;

Function EnsureWebView2Loader : Boolean;
Var
   LCandidates : TArray<String>;
   LPath       : String;
Begin
If Assigned(GCreateEnvFunc) Then
   Exit(True);

If GWebView2LoaderLib = 0 Then
   Begin
   LCandidates := [
      TPath.Combine(ExtractFilePath(ParamStr(0)), 'WebView2Loader.dll'),
      'WebView2Loader.dll',
      {$IFDEF WIN64}
      'C:\Program Files (x86)\Embarcadero\Studio\37.0\Redist\win64\WebView2Loader.dll',
      'C:\Program Files (x86)\Embarcadero\Studio\23.0\Redist\win64\WebView2Loader.dll'
      {$ELSE}
      'C:\Program Files (x86)\Embarcadero\Studio\37.0\Redist\win32\WebView2Loader.dll',
      'C:\Program Files (x86)\Embarcadero\Studio\23.0\Redist\win32\WebView2Loader.dll'
      {$ENDIF}
   ];
   For LPath In LCandidates Do
      Begin
      GWebView2LoaderLib := LoadLibrary(PChar(LPath));
      If GWebView2LoaderLib <> 0 Then
         Break;
      End;
   End;

If GWebView2LoaderLib <> 0 Then
   @GCreateEnvFunc := GetProcAddress(GWebView2LoaderLib, 'CreateCoreWebView2EnvironmentWithOptions');

Result := Assigned(GCreateEnvFunc);
End;

Function CoTaskStrToDelphi(aPtr : PWideChar) : String;
Begin
If aPtr <> Nil Then
   Begin
   Result := String(aPtr);
   CoTaskMemFree(aPtr);
   End
Else
   Result := '';
End;

{ COM Handlers }

Constructor TEnvCompletedHandler.Create(Const aProc : TProc<HResult, ICoreWebView2Environment>);
Begin Inherited Create; FProc := aProc; End;

Function TEnvCompletedHandler.Invoke(errorCode : HResult; Const createdEnvironment : ICoreWebView2Environment) : HResult;
Begin
If Assigned(FProc) Then FProc(errorCode, createdEnvironment);
Result := S_OK;
End;

Constructor TControllerCompletedHandler.Create(Const aProc : TProc<HResult, ICoreWebView2Controller>);
Begin Inherited Create; FProc := aProc; End;

Function TControllerCompletedHandler.Invoke(errorCode : HResult; Const createdController : ICoreWebView2Controller) : HResult;
Begin
If Assigned(FProc) Then FProc(errorCode, createdController);
Result := S_OK;
End;

Constructor TNavStartHandler.Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2NavigationStartingEventArgs>);
Begin Inherited Create; FProc := aProc; End;

Function TNavStartHandler.Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2NavigationStartingEventArgs) : HResult;
Begin
If Assigned(FProc) Then FProc(sender, args);
Result := S_OK;
End;

Constructor TNavCompletedHandler.Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2NavigationCompletedEventArgs>);
Begin Inherited Create; FProc := aProc; End;

Function TNavCompletedHandler.Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2NavigationCompletedEventArgs) : HResult;
Begin
If Assigned(FProc) Then FProc(sender, args);
Result := S_OK;
End;

Constructor TSourceChangedHandler.Create(Const aProc : TProc<ICoreWebView2>);
Begin Inherited Create; FProc := aProc; End;

Function TSourceChangedHandler.Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2SourceChangedEventArgs) : HResult;
Begin
If Assigned(FProc) Then FProc(sender);
Result := S_OK;
End;

Constructor THistoryChangedHandler.Create(Const aProc : TProc<ICoreWebView2>);
Begin Inherited Create; FProc := aProc; End;

Function THistoryChangedHandler.Invoke(Const sender : ICoreWebView2; Const args : IUnknown) : HResult;
Begin
If Assigned(FProc) Then FProc(sender);
Result := S_OK;
End;

Constructor TTitleChangedHandler.Create(Const aProc : TProc<ICoreWebView2>);
Begin Inherited Create; FProc := aProc; End;

Function TTitleChangedHandler.Invoke(Const sender : ICoreWebView2; Const args : IUnknown) : HResult;
Begin
If Assigned(FProc) Then FProc(sender);
Result := S_OK;
End;

Constructor TWebMessageHandler.Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2WebMessageReceivedEventArgs>);
Begin Inherited Create; FProc := aProc; End;

Function TWebMessageHandler.Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2WebMessageReceivedEventArgs) : HResult;
Begin
If Assigned(FProc) Then FProc(sender, args);
Result := S_OK;
End;

Constructor TNewWindowHandler.Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2NewWindowRequestedEventArgs>);
Begin Inherited Create; FProc := aProc; End;

Function TNewWindowHandler.Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2NewWindowRequestedEventArgs) : HResult;
Begin
If Assigned(FProc) Then FProc(sender, args);
Result := S_OK;
End;

Constructor TPermissionHandler.Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2PermissionRequestedEventArgs>);
Begin Inherited Create; FProc := aProc; End;

Function TPermissionHandler.Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2PermissionRequestedEventArgs) : HResult;
Begin
If Assigned(FProc) Then FProc(sender, args);
Result := S_OK;
End;

Constructor TScriptDialogHandler.Create(Const aProc : TProc<ICoreWebView2, ICoreWebView2ScriptDialogOpeningEventArgs>);
Begin Inherited Create; FProc := aProc; End;

Function TScriptDialogHandler.Invoke(Const sender : ICoreWebView2; Const args : ICoreWebView2ScriptDialogOpeningEventArgs) : HResult;
Begin
If Assigned(FProc) Then FProc(sender, args);
Result := S_OK;
End;

Constructor TExecScriptHandler.Create(Const aCallback : TProc<String>);
Begin Inherited Create; FCallback := aCallback; End;

Function TExecScriptHandler.Invoke(errorCode : HResult; resultObjectAsJson : PWideChar) : HResult;
Var
   LRaw : String;
Begin
If Assigned(FCallback) Then
   Begin
   If Succeeded(errorCode) And (resultObjectAsJson <> Nil) Then
      LRaw := TNeoWebViewProvider.UnescapeJsonString(String(resultObjectAsJson))
   Else
      LRaw := '';
   FCallback(LRaw);
   End;
Result := S_OK;
End;

Constructor TCapturePreviewHandler.Create(aStream : TMemoryStream; Const aCallback : TProc<ISkImage>);
Begin
Inherited Create;
FStream   := aStream;
FCallback := aCallback;
End;

Destructor TCapturePreviewHandler.Destroy;
Begin
FStream.Free;
Inherited Destroy;
End;

Function TCapturePreviewHandler.Invoke(errorCode : HResult) : HResult;
Var
   LImg   : ISkImage;
   LBytes : TBytes;
Begin
LImg := Nil;
If Succeeded(errorCode) And Assigned(FStream) And (FStream.Size > 0) Then
   Begin
   SetLength(LBytes, FStream.Size);
   FStream.Position := 0;
   FStream.ReadBuffer(LBytes[0], Length(LBytes));
   LImg := TSkImage.MakeFromEncoded(LBytes);
   End;
If Assigned(FCallback) Then
   FCallback(LImg);
Result := S_OK;
End;

Constructor TPrintToPdfHandler.Create(Const aCallback : TProc<Boolean>);
Begin Inherited Create; FCallback := aCallback; End;

Function TPrintToPdfHandler.Invoke(errorCode : HResult; isSuccessful : Integer) : HResult;
Begin
If Assigned(FCallback) Then
   FCallback(Succeeded(errorCode) And (isSuccessful <> 0));
Result := S_OK;
End;

Constructor TGetCookiesHandler.Create(Const aCallback : TProc<TNeoWebCookies>);
Begin Inherited Create; FCallback := aCallback; End;

Function TGetCookiesHandler.Invoke(aErrorCode : HResult; Const cookieList : ICoreWebView2CookieList) : HResult;
Var
   LCount   : SYSUINT;
   I        : SYSUINT;
   LCookie  : ICoreWebView2Cookie;
   LOut     : TNeoWebCookies;
   LPtr     : PWideChar;
   LBool    : Integer;
   LExp     : Double;
Begin
SetLength(LOut, 0);
If Succeeded(aErrorCode) And Assigned(cookieList) And Succeeded(cookieList.Get_Count(LCount)) And (LCount > 0) Then
   Begin
   SetLength(LOut, LCount);
   For I := 0 To LCount - 1 Do
      If Succeeded(cookieList.GetValueAtIndex(I, LCookie)) And Assigned(LCookie) Then
         Begin
         LPtr := Nil; If Succeeded(LCookie.Get_name(LPtr)) Then LOut[I].Name := CoTaskStrToDelphi(LPtr);
         LPtr := Nil; If Succeeded(LCookie.Get_value(LPtr)) Then LOut[I].Value := CoTaskStrToDelphi(LPtr);
         LPtr := Nil; If Succeeded(LCookie.Get_Domain(LPtr)) Then LOut[I].Domain := CoTaskStrToDelphi(LPtr);
         LPtr := Nil; If Succeeded(LCookie.Get_Path(LPtr)) Then LOut[I].Path := CoTaskStrToDelphi(LPtr);
         LBool := 0;  If Succeeded(LCookie.Get_IsSecure(LBool)) Then LOut[I].Secure := LBool <> 0;
         LBool := 0;  If Succeeded(LCookie.Get_IsHttpOnly(LBool)) Then LOut[I].HttpOnly := LBool <> 0;
         LExp := 0;   If Succeeded(LCookie.Get_Expires(LExp)) Then LOut[I].ExpiresUnix := Trunc(LExp);
         End;
   End;
If Assigned(FCallback) Then
   FCallback(LOut);
Result := S_OK;
End;

{ TNeoWebViewWindowsProvider }

Constructor TNeoWebViewWindowsProvider.Create;
Begin
Inherited Create;
FHostWnd        := 0;
FReady          := False;
FInitializing   := False;
FDetached       := False;
FHasPendingUrl  := False;
FHasPendingHtml := False;
End;

Destructor TNeoWebViewWindowsProvider.Destroy;
Begin
DetachFromHost;
Inherited Destroy;
End;

Function TNeoWebViewWindowsProvider.NeedsAirspaceFreeze : Boolean;
Begin
Result := True;
End;

Procedure TNeoWebViewWindowsProvider.AttachToHost(Const aHostHandle : Pointer; Const aBounds : TRectF; Const aScale : Single);
Var
   LDataDir : String;
   LHr      : HResult;
Begin
FHostWnd  := HWND(aHostHandle);
FBounds   := aBounds;
FScale    := Max(0.5, aScale);
FDetached := False;

If FReady Or FInitializing Or (FHostWnd = 0) Then
   Exit;

If Not EnsureWebView2Loader Then
   Begin
   If Assigned(FCallbacks.OnLoadError) Then
      Begin
      Var LErr : TNeoWebErrorInfo := Default(TNeoWebErrorInfo);
      LErr.Kind        := TNeoWebErrorKind.wekUnknown;
      LErr.Description := 'WebView2Loader.dll não encontrada. Copie WebView2Loader.dll para a pasta do executável.';
      FCallbacks.OnLoadError(LErr);
      End;
   Exit;
   End;

FInitializing := True;
If FSettings.PrivateMode Then
   LDataDir := TPath.Combine(TPath.GetTempPath, 'NeoUI_WebView2_' + IntToHex(GetTickCount64, 8))
Else
   LDataDir := TPath.Combine(TPath.GetCachePath, 'NeoUI_WebView2');
ForceDirectories(LDataDir);

LHr := GCreateEnvFunc(Nil, PWideChar(LDataDir), Nil,
   TEnvCompletedHandler.Create(
      Procedure(aRes : HResult; aEnv : ICoreWebView2Environment)
      Begin
      OnEnvironmentCreated(aRes, aEnv);
      End));
If Failed(LHr) Then
   FInitializing := False;
End;

Procedure TNeoWebViewWindowsProvider.OnEnvironmentCreated(aResult : HResult; Const aEnv : ICoreWebView2Environment);
Begin
If FDetached Or Failed(aResult) Or (aEnv = Nil) Then
   Begin
   FInitializing := False;
   Exit;
   End;
FEnv := aEnv;
FEnv.CreateCoreWebView2Controller(FHostWnd,
   TControllerCompletedHandler.Create(
      Procedure(aRes : HResult; aCtrl : ICoreWebView2Controller)
      Begin
      OnControllerCreated(aRes, aCtrl);
      End));
End;

Procedure TNeoWebViewWindowsProvider.OnControllerCreated(aResult : HResult; Const aController : ICoreWebView2Controller);
Var
   LScript : String;
Begin
FInitializing := False;
If FDetached Or Failed(aResult) Or (aController = Nil) Then
   Exit;

FController := aController;
If Failed(FController.Get_CoreWebView2(FWebView)) Or (FWebView = Nil) Then
   Exit;

FReady := True;
RegisterWebViewEvents;
ApplyAllSettingsNow;
ApplyBoundsNow;
ApplyVisibilityNow;

{ Injeta o shim universal window.NeoUI + scripts de inicialização do usuário }
FWebView.AddScriptToExecuteOnDocumentCreated(PWideChar(BuildBridgeShimScript), Nil);
For LScript In FInitScripts Do
   FWebView.AddScriptToExecuteOnDocumentCreated(PWideChar(LScript), Nil);

FlushPendingNavigation;
End;

Procedure TNeoWebViewWindowsProvider.RegisterWebViewEvents;
Begin
If FWebView = Nil Then Exit;
FWebView.add_NavigationStarting(TNavStartHandler.Create(
   Procedure(aSender : ICoreWebView2; aArgs : ICoreWebView2NavigationStartingEventArgs)
   Begin HandleNavigationStarting(aSender, aArgs); End), FNavStartTok);
FWebView.add_NavigationCompleted(TNavCompletedHandler.Create(
   Procedure(aSender : ICoreWebView2; aArgs : ICoreWebView2NavigationCompletedEventArgs)
   Begin HandleNavigationCompleted(aSender, aArgs); End), FNavDoneTok);
FWebView.add_SourceChanged(TSourceChangedHandler.Create(
   Procedure(aSender : ICoreWebView2)
   Begin HandleSourceChanged(aSender); End), FSourceTok);
FWebView.add_HistoryChanged(THistoryChangedHandler.Create(
   Procedure(aSender : ICoreWebView2)
   Begin HandleHistoryChanged(aSender); End), FHistoryTok);
FWebView.add_DocumentTitleChanged(TTitleChangedHandler.Create(
   Procedure(aSender : ICoreWebView2)
   Begin HandleTitleChanged(aSender); End), FTitleTok);
FWebView.add_WebMessageReceived(TWebMessageHandler.Create(
   Procedure(aSender : ICoreWebView2; aArgs : ICoreWebView2WebMessageReceivedEventArgs)
   Begin HandleWebMessage(aSender, aArgs); End), FMsgTok);
FWebView.add_NewWindowRequested(TNewWindowHandler.Create(
   Procedure(aSender : ICoreWebView2; aArgs : ICoreWebView2NewWindowRequestedEventArgs)
   Begin HandleNewWindow(aSender, aArgs); End), FNewWinTok);
FWebView.add_PermissionRequested(TPermissionHandler.Create(
   Procedure(aSender : ICoreWebView2; aArgs : ICoreWebView2PermissionRequestedEventArgs)
   Begin HandlePermission(aSender, aArgs); End), FPermTok);
FWebView.add_ScriptDialogOpening(TScriptDialogHandler.Create(
   Procedure(aSender : ICoreWebView2; aArgs : ICoreWebView2ScriptDialogOpeningEventArgs)
   Begin HandleScriptDialog(aSender, aArgs); End), FDialogTok);
End;

Procedure TNeoWebViewWindowsProvider.UnregisterWebViewEvents;
Begin
If FWebView = Nil Then Exit;
FWebView.remove_NavigationStarting(FNavStartTok);
FWebView.remove_NavigationCompleted(FNavDoneTok);
FWebView.remove_SourceChanged(FSourceTok);
FWebView.remove_HistoryChanged(FHistoryTok);
FWebView.remove_DocumentTitleChanged(FTitleTok);
FWebView.remove_WebMessageReceived(FMsgTok);
FWebView.remove_NewWindowRequested(FNewWinTok);
FWebView.remove_PermissionRequested(FPermTok);
FWebView.remove_ScriptDialogOpening(FDialogTok);
End;

Procedure TNeoWebViewWindowsProvider.DetachFromHost;
Begin
FDetached := True;
If Assigned(FWebView) Then
   UnregisterWebViewEvents;
If Assigned(FController) Then
   FController.Close;
FWebView    := Nil;
FController := Nil;
FEnv        := Nil;
FReady      := False;
FHostWnd    := 0;
End;

Procedure TNeoWebViewWindowsProvider.ApplyBoundsNow;
Var
   LR : tagRECT;
Begin
If Not Assigned(FController) Then Exit;
LR.Left   := Round(FBounds.Left   * FScale);
LR.Top    := Round(FBounds.Top    * FScale);
LR.Right  := Round(FBounds.Right  * FScale);
LR.Bottom := Round(FBounds.Bottom * FScale);
FController.Set_Bounds(LR);
End;

Procedure TNeoWebViewWindowsProvider.ApplyVisibilityNow;
Begin
If Not Assigned(FController) Then Exit;
If FVisible Then
   FController.Set_IsVisible(1)
Else
   FController.Set_IsVisible(0);
End;

Procedure TNeoWebViewWindowsProvider.ApplyAllSettingsNow;
Var
   LSet   : ICoreWebView2Settings;
   LSet2  : ICoreWebView2Settings2;
   LCtrl2 : ICoreWebView2Controller2;
   LWv13  : ICoreWebView2_13;
   LProf  : ICoreWebView2Profile;
   LBg    : COREWEBVIEW2_COLOR;
Begin
If Not Assigned(FWebView) Then Exit;
If Succeeded(FWebView.Get_Settings(LSet)) And Assigned(LSet) Then
   Begin
   LSet.Set_IsScriptEnabled(Ord(FSettings.JavaScriptEnabled));
   LSet.Set_IsWebMessageEnabled(1);
   LSet.Set_AreDevToolsEnabled(Ord(FSettings.DevToolsEnabled));
   LSet.Set_IsZoomControlEnabled(Ord(FSettings.ZoomControls));
   LSet.Set_AreDefaultScriptDialogsEnabled(Ord(Not FSettings.NativeDialogs));
   If (FSettings.UserAgent <> '') And Supports(LSet, ICoreWebView2Settings2, LSet2) Then
      LSet2.Set_UserAgent(PWideChar(FSettings.UserAgent));
   End;

If Assigned(FController) Then
   Begin
   FController.Set_ZoomFactor(EnsureRange(FSettings.ZoomFactor, 0.25, 5.0));
   If Supports(FController, ICoreWebView2Controller2, LCtrl2) Then
      Begin
      If FSettings.TransparentBackground Then
         Begin
         LBg.A := 0; LBg.R := 0; LBg.G := 0; LBg.B := 0;
         End
      Else If FSettings.ColorScheme = TNeoWebColorScheme.wcsDark Then
         Begin
         LBg.A := 255; LBg.R := 17; LBg.G := 24; LBg.B := 39;
         End
      Else
         Begin
         LBg.A := 255; LBg.R := 255; LBg.G := 255; LBg.B := 255;
         End;
      LCtrl2.Set_DefaultBackgroundColor(LBg);
      End;
   End;

If Supports(FWebView, ICoreWebView2_13, LWv13) And Succeeded(LWv13.Get_Profile(LProf)) And Assigned(LProf) Then
   Begin
   Case FSettings.ColorScheme Of
      TNeoWebColorScheme.wcsLight: LProf.Set_PreferredColorScheme(COREWEBVIEW2_PREFERRED_COLOR_SCHEME_LIGHT);
      TNeoWebColorScheme.wcsDark:  LProf.Set_PreferredColorScheme(COREWEBVIEW2_PREFERRED_COLOR_SCHEME_DARK);
   Else
      LProf.Set_PreferredColorScheme(COREWEBVIEW2_PREFERRED_COLOR_SCHEME_AUTO);
      End;
   End;
End;

Procedure TNeoWebViewWindowsProvider.FlushPendingNavigation;
Begin
If Not FReady Then Exit;
If FHasPendingHtml Then
   Begin
   FHasPendingHtml := False;
   FWebView.NavigateToString(PWideChar(FPendingHtml));
   End
Else If FHasPendingUrl Then
   Begin
   FHasPendingUrl := False;
   FWebView.Navigate(PWideChar(FPendingUrl));
   End;
End;

Procedure TNeoWebViewWindowsProvider.UpdateNavCapabilities;
Var
   LB, LF : Integer;
Begin
If Not Assigned(FWebView) Then Exit;
LB := 0; LF := 0;
FWebView.Get_CanGoBack(LB);
FWebView.Get_CanGoForward(LF);
FCanGoBack    := LB <> 0;
FCanGoForward := LF <> 0;
End;

Procedure TNeoWebViewWindowsProvider.HandleNavigationStarting(Const aSender : ICoreWebView2;
   Const aArgs : ICoreWebView2NavigationStartingEventArgs);
Var
   LPtr    : PWideChar;
   LUrl    : String;
   LRedir  : Integer;
   LUser   : Integer;
   LReq    : TNeoWebNavRequest;
   LAction : TNeoWebNavAction;
Begin
LPtr := Nil;
aArgs.Get_uri(LPtr);
LUrl := CoTaskStrToDelphi(LPtr);
LRedir := 0; aArgs.Get_IsRedirected(LRedir);
LUser  := 0; aArgs.Get_IsUserInitiated(LUser);

LReq.Url           := LUrl;
LReq.IsMainFrame   := True;
LReq.IsRedirect    := LRedir <> 0;
LReq.IsUserGesture := LUser <> 0;

LAction := CheckNavigationPolicy(LReq);
Case LAction Of
   TNeoWebNavAction.wnaCancel:
      Begin
      aArgs.Set_Cancel(1);
      Exit;
      End;
   TNeoWebNavAction.wnaOpenExternal:
      Begin
      aArgs.Set_Cancel(1);
      ShellExecute(0, 'open', PChar(LUrl), Nil, Nil, SW_SHOWNORMAL);
      Exit;
      End;
   End;

FIsLoading  := True;
FProgress   := 0.15;
FCurrentUrl := LUrl;
If Assigned(FCallbacks.OnLoadStart) Then FCallbacks.OnLoadStart(LUrl);
If Assigned(FCallbacks.OnProgress) Then FCallbacks.OnProgress(FProgress);
End;

Procedure TNeoWebViewWindowsProvider.HandleNavigationCompleted(Const aSender : ICoreWebView2;
   Const aArgs : ICoreWebView2NavigationCompletedEventArgs);
Var
   LOk     : Integer;
   LStatus : COREWEBVIEW2_WEB_ERROR_STATUS;
   LErr    : TNeoWebErrorInfo;
Begin
FIsLoading := False;
FProgress  := 1.0;
UpdateNavCapabilities;
If Assigned(FCallbacks.OnProgress) Then FCallbacks.OnProgress(1.0);

LOk := 1;
aArgs.Get_IsSuccess(LOk);
If LOk <> 0 Then
   Begin
   If Assigned(FCallbacks.OnLoadFinish) Then
      FCallbacks.OnLoadFinish(FCurrentUrl);
   End
Else If Assigned(FCallbacks.OnLoadError) Then
   Begin
   LStatus := COREWEBVIEW2_WEB_ERROR_STATUS_UNKNOWN;
   aArgs.Get_WebErrorStatus(LStatus);
   LErr             := Default(TNeoWebErrorInfo);
   LErr.Code        := Integer(LStatus);
   LErr.Url         := FCurrentUrl;
   LErr.Description := Format('WebView2 error (%d)', [LErr.Code]);
   Case LStatus Of
      COREWEBVIEW2_WEB_ERROR_STATUS_TIMEOUT:                    LErr.Kind := TNeoWebErrorKind.wekTimeout;
      COREWEBVIEW2_WEB_ERROR_STATUS_OPERATION_CANCELED:         LErr.Kind := TNeoWebErrorKind.wekCancelled;
      COREWEBVIEW2_WEB_ERROR_STATUS_HOST_NAME_NOT_RESOLVED:     LErr.Kind := TNeoWebErrorKind.wekHostNotFound;
      COREWEBVIEW2_WEB_ERROR_STATUS_CERTIFICATE_COMMON_NAME_IS_INCORRECT,
      COREWEBVIEW2_WEB_ERROR_STATUS_CERTIFICATE_EXPIRED,
      COREWEBVIEW2_WEB_ERROR_STATUS_CERTIFICATE_REVOKED,
      COREWEBVIEW2_WEB_ERROR_STATUS_CERTIFICATE_IS_INVALID:     LErr.Kind := TNeoWebErrorKind.wekSsl;
   Else
      LErr.Kind := TNeoWebErrorKind.wekNetwork;
      End;
   FCallbacks.OnLoadError(LErr);
   End;
End;

Procedure TNeoWebViewWindowsProvider.HandleSourceChanged(Const aSender : ICoreWebView2);
Var
   LPtr : PWideChar;
Begin
LPtr := Nil;
If Succeeded(aSender.Get_Source(LPtr)) Then
   Begin
   FCurrentUrl := CoTaskStrToDelphi(LPtr);
   If Assigned(FCallbacks.OnUrlChanged) Then
      FCallbacks.OnUrlChanged(FCurrentUrl);
   End;
End;

Procedure TNeoWebViewWindowsProvider.HandleHistoryChanged(Const aSender : ICoreWebView2);
Begin
UpdateNavCapabilities;
End;

Procedure TNeoWebViewWindowsProvider.HandleTitleChanged(Const aSender : ICoreWebView2);
Var
   LPtr : PWideChar;
Begin
LPtr := Nil;
If Succeeded(aSender.Get_DocumentTitle(LPtr)) Then
   Begin
   FPageTitle := CoTaskStrToDelphi(LPtr);
   If Assigned(FCallbacks.OnTitleChanged) Then
      FCallbacks.OnTitleChanged(FPageTitle);
   End;
End;

Procedure TNeoWebViewWindowsProvider.HandleWebMessage(Const aSender : ICoreWebView2;
   Const aArgs : ICoreWebView2WebMessageReceivedEventArgs);
Var
   LPtr : PWideChar;
   LRaw : String;
Begin
LPtr := Nil;
If Succeeded(aArgs.TryGetWebMessageAsString(LPtr)) And (LPtr <> Nil) Then
   LRaw := CoTaskStrToDelphi(LPtr)
Else If Succeeded(aArgs.Get_webMessageAsJson(LPtr)) And (LPtr <> Nil) Then
   LRaw := CoTaskStrToDelphi(LPtr)
Else
   Exit;
DispatchJsBridgePayload(LRaw);
End;

Procedure TNeoWebViewWindowsProvider.HandleNewWindow(Const aSender : ICoreWebView2;
   Const aArgs : ICoreWebView2NewWindowRequestedEventArgs);
Var
   LPtr : PWideChar;
   LUrl : String;
Begin
LPtr := Nil;
aArgs.Get_uri(LPtr);
LUrl := CoTaskStrToDelphi(LPtr);
If Assigned(FCallbacks.OnNewWindow) Then
   Begin
   aArgs.Set_Handled(1);
   FCallbacks.OnNewWindow(LUrl);
   End;
End;

Procedure TNeoWebViewWindowsProvider.HandlePermission(Const aSender : ICoreWebView2;
   Const aArgs : ICoreWebView2PermissionRequestedEventArgs);
Var
   LKind   : COREWEBVIEW2_PERMISSION_KIND;
   LPtr    : PWideChar;
   LOrigin : String;
   LNeoK   : TNeoWebPermissionKind;
   LAllow  : Boolean;
Begin
If Not Assigned(FCallbacks.OnPermission) Then Exit;
aArgs.Get_PermissionKind(LKind);
LPtr := Nil;
aArgs.Get_uri(LPtr);
LOrigin := CoTaskStrToDelphi(LPtr);
Case LKind Of
   COREWEBVIEW2_PERMISSION_KIND_CAMERA:        LNeoK := TNeoWebPermissionKind.wpkCamera;
   COREWEBVIEW2_PERMISSION_KIND_MICROPHONE:    LNeoK := TNeoWebPermissionKind.wpkMicrophone;
   COREWEBVIEW2_PERMISSION_KIND_GEOLOCATION:   LNeoK := TNeoWebPermissionKind.wpkGeolocation;
   COREWEBVIEW2_PERMISSION_KIND_NOTIFICATIONS: LNeoK := TNeoWebPermissionKind.wpkNotifications;
   COREWEBVIEW2_PERMISSION_KIND_CLIPBOARD_READ:LNeoK := TNeoWebPermissionKind.wpkClipboard;
Else
   LNeoK := TNeoWebPermissionKind.wpkUnknown;
   End;
LAllow := False;
FCallbacks.OnPermission(LNeoK, LOrigin, LAllow);
If LAllow Then
   aArgs.Set_State(COREWEBVIEW2_PERMISSION_STATE_ALLOW)
Else
   aArgs.Set_State(COREWEBVIEW2_PERMISSION_STATE_DENY);
End;

Procedure TNeoWebViewWindowsProvider.HandleScriptDialog(Const aSender : ICoreWebView2;
   Const aArgs : ICoreWebView2ScriptDialogOpeningEventArgs);
Var
   LKind     : COREWEBVIEW2_SCRIPT_DIALOG_KIND;
   LPtr      : PWideChar;
   LMsg      : String;
   LDefText  : String;
   LNeoK     : TNeoWebDialogKind;
   LDeferral : ICoreWebView2Deferral;
   LArgsRef  : ICoreWebView2ScriptDialogOpeningEventArgs;
Begin
If Not Assigned(FCallbacks.OnJsDialog) Then Exit;
aArgs.Get_Kind(LKind);
LPtr := Nil; aArgs.Get_Message(LPtr);     LMsg     := CoTaskStrToDelphi(LPtr);
LPtr := Nil; aArgs.Get_DefaultText(LPtr); LDefText := CoTaskStrToDelphi(LPtr);
Case LKind Of
   COREWEBVIEW2_SCRIPT_DIALOG_KIND_CONFIRM: LNeoK := TNeoWebDialogKind.wdkConfirm;
   COREWEBVIEW2_SCRIPT_DIALOG_KIND_PROMPT:  LNeoK := TNeoWebDialogKind.wdkPrompt;
Else
   LNeoK := TNeoWebDialogKind.wdkAlert;
   End;

LArgsRef := aArgs;
aArgs.GetDeferral(LDeferral);
FCallbacks.OnJsDialog(LNeoK, LMsg, LDefText,
   Procedure(aAccepted : Boolean; aResultText : String)
   Begin
   If aAccepted Then
      Begin
      If LNeoK = TNeoWebDialogKind.wdkPrompt Then
         LArgsRef.Set_ResultText(PWideChar(aResultText));
      LArgsRef.Accept;
      End;
   If Assigned(LDeferral) Then
      LDeferral.Complete;
   End);
End;

Procedure TNeoWebViewWindowsProvider.UpdateBounds(Const aBounds : TRectF; Const aScale : Single);
Begin
FBounds := aBounds;
FScale  := Max(0.5, aScale);
ApplyBoundsNow;
End;

Procedure TNeoWebViewWindowsProvider.SetVisible(Const aVisible : Boolean);
Begin
FVisible := aVisible;
ApplyVisibilityNow;
End;

Procedure TNeoWebViewWindowsProvider.SetFocusNative;
Begin
If Assigned(FController) Then
   FController.MoveFocus(COREWEBVIEW2_MOVE_FOCUS_REASON_PROGRAMMATIC);
End;

Procedure TNeoWebViewWindowsProvider.LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders);
Begin
If FReady And Assigned(FWebView) Then
   FWebView.Navigate(PWideChar(aUrl))
Else
   Begin
   FPendingUrl     := aUrl;
   FHasPendingUrl  := True;
   FHasPendingHtml := False;
   End;
End;

Procedure TNeoWebViewWindowsProvider.LoadHtml(Const aHtml : String; Const aBaseUrl : String);
Begin
If FReady And Assigned(FWebView) Then
   FWebView.NavigateToString(PWideChar(aHtml))
Else
   Begin
   FPendingHtml    := aHtml;
   FHasPendingHtml := True;
   FHasPendingUrl  := False;
   End;
End;

Procedure TNeoWebViewWindowsProvider.GoBack;
Begin
If FReady And Assigned(FWebView) And FCanGoBack Then
   FWebView.GoBack;
End;

Procedure TNeoWebViewWindowsProvider.GoForward;
Begin
If FReady And Assigned(FWebView) And FCanGoForward Then
   FWebView.GoForward;
End;

Procedure TNeoWebViewWindowsProvider.Reload;
Begin
If FReady And Assigned(FWebView) Then
   FWebView.Reload;
End;

Procedure TNeoWebViewWindowsProvider.Stop;
Begin
If FReady And Assigned(FWebView) Then
   FWebView.Stop;
End;

Procedure TNeoWebViewWindowsProvider.EvalJS(Const aScript : String; Const aCallback : TProc<String>);
Begin
If FReady And Assigned(FWebView) Then
   FWebView.ExecuteScript(PWideChar(aScript), TExecScriptHandler.Create(aCallback))
Else If Assigned(aCallback) Then
   aCallback('');
End;

Procedure TNeoWebViewWindowsProvider.AddInitScript(Const aScript : String);
Begin
Inherited AddInitScript(aScript);
If FReady And Assigned(FWebView) And (Trim(aScript) <> '') Then
   FWebView.AddScriptToExecuteOnDocumentCreated(PWideChar(aScript), Nil);
End;

Procedure TNeoWebViewWindowsProvider.SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie);
Var
   LWv2 : ICoreWebView2_2;
   LMgr : ICoreWebView2CookieManager;
   LCk  : ICoreWebView2Cookie;
   LDom : String;
   LPth : String;
Begin
If (Not FReady) Or (Not Supports(FWebView, ICoreWebView2_2, LWv2)) Then Exit;
If Failed(LWv2.Get_CookieManager(LMgr)) Or (LMgr = Nil) Then Exit;
LDom := aCookie.Domain;
If LDom = '' Then LDom := ExtractDomainFromUrl(aUrl);
LPth := aCookie.Path;
If LPth = '' Then LPth := '/';
If Succeeded(LMgr.CreateCookie(PWideChar(aCookie.Name), PWideChar(aCookie.Value), PWideChar(LDom), PWideChar(LPth), LCk)) And Assigned(LCk) Then
   Begin
   LCk.Set_IsSecure(Ord(aCookie.Secure));
   LCk.Set_IsHttpOnly(Ord(aCookie.HttpOnly));
   If aCookie.ExpiresUnix > 0 Then
      LCk.Set_Expires(aCookie.ExpiresUnix);
   LMgr.AddOrUpdateCookie(LCk);
   End;
End;

Procedure TNeoWebViewWindowsProvider.GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>);
Var
   LWv2 : ICoreWebView2_2;
   LMgr : ICoreWebView2CookieManager;
Begin
If FReady And Supports(FWebView, ICoreWebView2_2, LWv2) And Succeeded(LWv2.Get_CookieManager(LMgr)) And Assigned(LMgr) Then
   LMgr.GetCookies(PWideChar(aUrl), TGetCookiesHandler.Create(aCallback))
Else If Assigned(aCallback) Then
   aCallback(Nil);
End;

Procedure TNeoWebViewWindowsProvider.ClearCookies;
Var
   LWv2 : ICoreWebView2_2;
   LMgr : ICoreWebView2CookieManager;
Begin
If FReady And Supports(FWebView, ICoreWebView2_2, LWv2) And Succeeded(LWv2.Get_CookieManager(LMgr)) And Assigned(LMgr) Then
   LMgr.DeleteAllCookies;
End;

Procedure TNeoWebViewWindowsProvider.ClearCache;
Begin
If FReady And Assigned(FWebView) Then
   FWebView.CallDevToolsProtocolMethod('Network.clearBrowserCache', '{}', Nil);
End;

Procedure TNeoWebViewWindowsProvider.ClearStorage;
Begin
If FReady And Assigned(FWebView) Then
   Begin
   FWebView.ExecuteScript('try{localStorage.clear();sessionStorage.clear();}catch(e){}', Nil);
   ClearCookies;
   ClearCache;
   End;
End;

Procedure TNeoWebViewWindowsProvider.CaptureScreenshot(Const aCallback : TProc<ISkImage>);
Var
   LMem : TMemoryStream;
   LStm : IStream;
Begin
If (Not FReady) Or (FWebView = Nil) Then
   Begin
   If Assigned(aCallback) Then aCallback(Nil);
   Exit;
   End;
LMem := TMemoryStream.Create;
LStm := TStreamAdapter.Create(LMem, soReference);
FWebView.CapturePreview(COREWEBVIEW2_CAPTURE_PREVIEW_IMAGE_FORMAT_PNG, LStm,
   TCapturePreviewHandler.Create(LMem, aCallback));
End;

Procedure TNeoWebViewWindowsProvider.PrintToPdf(Const aFilePath : String; Const aCallback : TProc<Boolean>);
Var
   LWv7 : ICoreWebView2_7;
Begin
If FReady And Supports(FWebView, ICoreWebView2_7, LWv7) Then
   LWv7.PrintToPdf(PWideChar(aFilePath), Nil, TPrintToPdfHandler.Create(aCallback))
Else If Assigned(aCallback) Then
   aCallback(False);
End;

Procedure TNeoWebViewWindowsProvider.OpenDevTools;
Begin
If FReady And Assigned(FWebView) Then
   FWebView.OpenDevToolsWindow;
End;

Procedure TNeoWebViewWindowsProvider.ApplySettings(Const aSettings : TNeoWebSettings);
Begin
Inherited ApplySettings(aSettings);
ApplyAllSettingsNow;
End;

Initialization
RegisterNeoWebViewProvider(TNeoWebViewWindowsProvider, 100);
{$ENDIF}

End.
