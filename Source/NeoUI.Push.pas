{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Cliente multiplataforma de Push Notifications (Android FCM, iOS APNs/FCM e Windows)
********************************************************************************}
Unit NeoUI.Push;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.JSON,
   System.Notification,
   NeoUI.Interfaces;

Type
   TNeoPushSettings = Class(TPersistent)
   Private
      [Weak] FOwner          : TPersistent;
      FEnabled               : Boolean;
      FAutoStart             : Boolean;
      FAndroidChannelId      : String;
      FAndroidChannelName    : String;
      FShowLocalInForeground : Boolean;
      FWindowsPollIntervalMs : Integer;
   Protected
      Function GetOwner : TPersistent; Override;
   Public
      Constructor Create(aOwner : TPersistent);
      Procedure Assign(aSource : TPersistent); Override;
   Published
      Property Enabled               : Boolean Read FEnabled               Write FEnabled               Default False;
      Property AutoStart             : Boolean Read FAutoStart             Write FAutoStart             Default False;
      Property AndroidChannelId      : String  Read FAndroidChannelId      Write FAndroidChannelId;
      Property AndroidChannelName    : String  Read FAndroidChannelName    Write FAndroidChannelName;
      Property ShowLocalInForeground : Boolean Read FShowLocalInForeground Write FShowLocalInForeground Default True;
      Property WindowsPollIntervalMs : Integer Read FWindowsPollIntervalMs Write FWindowsPollIntervalMs Default 5000;
   End;

   TNeoPushManager = Class(TObject)
   Private
      Class Var FCurrent              : TNeoPushManager;
      Class Var FRequestingPermission : Boolean;
   Private
      [Weak] FOwner        : TComponent;
      FSettings            : TNeoPushSettings;
      FPlatform            : TNeoPushPlatform;
      FState               : TNeoPushState;
      FCurrentToken        : String;
      FAuthToken           : String;
      FWindowsEndpoint     : String;
      FNotificationCenter  : TNotificationCenter;
      FLastLocalMsg        : TNeoPushMessage;
      FHasLastLocalMsg     : Boolean;
      FOnToken             : TNeoPushTokenEvent;
      FOnReceive           : TNeoPushMessageEvent;
      FOnClick             : TNeoPushMessageEvent;
      FOnError             : TNeoPushErrorEvent;
      {$IFDEF MSWINDOWS}
      FRunning             : Boolean;
      FStopFlag            : Boolean;
      FPollThread          : TThread;
      Function  LoadOrCreateWindowsToken : String;
      Procedure StartWindowsPolling;
      Procedure StopWindowsPolling;
      {$ENDIF}
      {$IF Defined(ANDROID) Or Defined(IOS)}
      FPushConn            : TObject;
      Procedure ActivateMobileService;
      Procedure StartMobilePush;
      Procedure StopMobilePush;
      Procedure HandleMobileServiceChange(Sender : TObject; AChange : Integer);
      Procedure HandleMobileNotification(Sender : TObject; Const AJson : String; AFromClick : Boolean);
      {$ENDIF}
      Procedure HandleLocalNotificationClick(Sender : TObject; ANotification : TNotification);
      Function  ParsePushJson(Const AJson : String; AFromClick : Boolean) : TNeoPushMessage;
      Procedure DispatchToken(Const AToken : String);
      Procedure DispatchReceive(Const AMsg : TNeoPushMessage);
      Procedure DispatchClick(Const AMsg : TNeoPushMessage);
      Procedure DispatchError(Const AError : String);
   Public
      Constructor Create(aOwner : TComponent; aSettings : TNeoPushSettings);
      Destructor  Destroy; Override;

      Class Function Current : TNeoPushManager;
      Class Function IsRequestingPermission : Boolean;

      { API Fluente }
      Function AuthToken      (Const aBearer : String) : TNeoPushManager;
      Function WindowsEndpoint(Const aUrl    : String) : TNeoPushManager;
      Function Start                                   : TNeoPushManager;
      Function Stop                                    : TNeoPushManager;
      Function ShowLocal(Const aTitle, aBody : String; Const aName : String = '') : TNeoPushManager;

      Function PlatformName : String;
      Function DeviceLabel  : String;

      Property CurrentToken : String               Read FCurrentToken;
      Property Platform     : TNeoPushPlatform     Read FPlatform;
      Property State        : TNeoPushState        Read FState;
      Property Settings     : TNeoPushSettings     Read FSettings;
      Property OnToken      : TNeoPushTokenEvent   Read FOnToken   Write FOnToken;
      Property OnReceive    : TNeoPushMessageEvent Read FOnReceive Write FOnReceive;
      Property OnClick      : TNeoPushMessageEvent Read FOnClick   Write FOnClick;
      Property OnError      : TNeoPushErrorEvent   Read FOnError   Write FOnError;
   End;

Function NeoPush : TNeoPushManager;

Implementation

Uses
   System.IOUtils,
   System.Net.HttpClient,
   System.Net.URLClient,
   {$IFDEF ANDROID}
   System.Types,
   System.PushNotification,
   FMX.PushNotification.Android,
   System.Permissions,
   {$ENDIF}
   {$IFDEF IOS}
   System.PushNotification,
   FMX.PushNotification.IOS,
   {$ENDIF}
   System.Rtti,
   NeoUI.PubSub,
   NeoUI.VSync;

{$IF Defined(ANDROID) Or Defined(IOS)}
Type
   TNeoMobilePushBridge = Class(TObject)
   Private
      [Weak] FOwner : TNeoPushManager;
      FConn         : TPushServiceConnection;
      Procedure OnServiceChange(Sender : TObject; AChange : TPushService.TChanges);
      Procedure OnReceiveNotif(Sender : TObject; Const ANotification : TPushServiceNotification);
   Public
      Constructor Create(aOwner : TNeoPushManager; aService : TPushService);
      Destructor  Destroy; Override;
      Property Connection : TPushServiceConnection Read FConn;
   End;
{$ENDIF}

Function NeoPush : TNeoPushManager;
Begin
Result := TNeoPushManager.Current;
End;

Function JsonStr(AObj : TJSONObject; Const AName : String) : String;
Var
   LNode : TJSONValue;
Begin
Result := '';
If AObj = Nil Then
   Exit;
LNode := AObj.GetValue(AName);
If (LNode <> Nil) And (Not (LNode Is TJSONNull)) Then
   Result := LNode.Value;
End;

{ ============================================================================ }
{ TNeoPushSettings }
{ ============================================================================ }

Constructor TNeoPushSettings.Create(aOwner : TPersistent);
Begin
Inherited Create;
FOwner                 := aOwner;
FEnabled               := False;
FAutoStart             := False;
FAndroidChannelId      := 'neoui_default';
FAndroidChannelName    := 'Notificações';
FShowLocalInForeground := True;
FWindowsPollIntervalMs := 5000;
End;

Function TNeoPushSettings.GetOwner : TPersistent;
Begin
Result := FOwner;
End;

Procedure TNeoPushSettings.Assign(aSource : TPersistent);
Var
   LSrc : TNeoPushSettings;
Begin
If aSource Is TNeoPushSettings Then
   Begin
   LSrc                   := TNeoPushSettings(aSource);
   FEnabled               := LSrc.FEnabled;
   FAutoStart             := LSrc.FAutoStart;
   FAndroidChannelId      := LSrc.FAndroidChannelId;
   FAndroidChannelName    := LSrc.FAndroidChannelName;
   FShowLocalInForeground := LSrc.FShowLocalInForeground;
   FWindowsPollIntervalMs := LSrc.FWindowsPollIntervalMs;
   End
Else
   Inherited Assign(aSource);
End;

{$IF Defined(ANDROID) Or Defined(IOS)}
{ ============================================================================ }
{ TNeoMobilePushBridge }
{ ============================================================================ }

Constructor TNeoMobilePushBridge.Create(aOwner : TNeoPushManager; aService : TPushService);
Begin
Inherited Create;
FOwner                        := aOwner;
FConn                         := TPushServiceConnection.Create(aService);
FConn.OnChange                := OnServiceChange;
FConn.OnReceiveNotification   := OnReceiveNotif;
FConn.Active                  := True;
End;

Destructor TNeoMobilePushBridge.Destroy;
Begin
If Assigned(FConn) Then
   Begin
   FConn.OnChange              := Nil;
   FConn.OnReceiveNotification := Nil;
   FConn.Active                := False;
   FConn.Free;
   FConn := Nil;
   End;
Inherited Destroy;
End;

Procedure TNeoMobilePushBridge.OnServiceChange(Sender : TObject; AChange : TPushService.TChanges);
Var
   LFlags : Integer;
Begin
If FOwner = Nil Then
   Exit;
LFlags := 0;
If TPushService.TChange.DeviceToken In AChange Then
   LFlags := LFlags Or 1;
If TPushService.TChange.Status In AChange Then
   LFlags := LFlags Or 2;
FOwner.HandleMobileServiceChange(Self, LFlags);
End;

Procedure TNeoMobilePushBridge.OnReceiveNotif(Sender : TObject; Const ANotification : TPushServiceNotification);
Begin
If (FOwner = Nil) Or (ANotification = Nil) Or (ANotification.Json = Nil) Then
   Exit;
FOwner.HandleMobileNotification(Self, ANotification.Json.ToJSON, False);
End;
{$ENDIF}

{ ============================================================================ }
{ TNeoPushManager }
{ ============================================================================ }

Constructor TNeoPushManager.Create(aOwner : TComponent; aSettings : TNeoPushSettings);
Begin
Inherited Create;
FOwner    := aOwner;
FSettings := aSettings;
FState    := TNeoPushState.psIdle;
{$IFDEF ANDROID}
FPlatform := TNeoPushPlatform.ppAndroid;
{$ELSE}
   {$IFDEF IOS}
   FPlatform := TNeoPushPlatform.ppIOS;
   {$ELSE}
      {$IFDEF MSWINDOWS}
      FPlatform := TNeoPushPlatform.ppWindows;
      {$ELSE}
      FPlatform := TNeoPushPlatform.ppUnknown;
      {$ENDIF}
   {$ENDIF}
{$ENDIF}

FNotificationCenter := TNotificationCenter.Create(Nil);
FNotificationCenter.OnReceiveLocalNotification := HandleLocalNotificationClick;
FCurrent := Self;
End;

Destructor TNeoPushManager.Destroy;
Begin
Stop;
If FCurrent = Self Then
   FCurrent := Nil;
FreeAndNil(FNotificationCenter);
Inherited Destroy;
End;

Class Function TNeoPushManager.Current : TNeoPushManager;
Begin
Result := FCurrent;
End;

Class Function TNeoPushManager.IsRequestingPermission : Boolean;
Begin
Result := FRequestingPermission;
End;

Function TNeoPushManager.PlatformName : String;
Begin
Case FPlatform Of
   TNeoPushPlatform.ppAndroid: Result := 'android';
   TNeoPushPlatform.ppIOS:     Result := 'ios';
   TNeoPushPlatform.ppWindows: Result := 'windows';
Else
   Result := 'unknown';
   End;
End;

Function TNeoPushManager.DeviceLabel : String;
Begin
Result := TOSVersion.Name + ' ' + IntToStr(TOSVersion.Major) + '.' + IntToStr(TOSVersion.Minor);
End;

Function TNeoPushManager.AuthToken(Const aBearer : String) : TNeoPushManager;
Begin
FAuthToken := Trim(aBearer);
Result     := Self;
End;

Function TNeoPushManager.WindowsEndpoint(Const aUrl : String) : TNeoPushManager;
Begin
FWindowsEndpoint := Trim(aUrl);
Result           := Self;
End;

Function TNeoPushManager.ShowLocal(Const aTitle, aBody : String; Const aName : String) : TNeoPushManager;
Var
   LNotif : TNotification;
Begin
Result := Self;
If FNotificationCenter = Nil Then
   Exit;
LNotif := FNotificationCenter.CreateNotification;
Try
   If Trim(aName) <> '' Then
      LNotif.Name := Trim(aName)
   Else
      LNotif.Name := 'neoui_push_' + IntToStr(TThread.GetTickCount);
   LNotif.Title       := aTitle;
   LNotif.AlertBody   := aBody;
   LNotif.EnableSound := True;
   FNotificationCenter.PresentNotification(LNotif);
Finally
   LNotif.Free;
   End;
End;

Procedure TNeoPushManager.HandleLocalNotificationClick(Sender : TObject; ANotification : TNotification);
Var
   LMsg : TNeoPushMessage;
Begin
If FHasLastLocalMsg Then
   Begin
   LMsg           := FLastLocalMsg;
   LMsg.FromClick := True;
   DispatchClick(LMsg);
   End
Else If ANotification <> Nil Then
   Begin
   LMsg            := Default(TNeoPushMessage);
   LMsg.Id         := ANotification.Name;
   LMsg.Title      := ANotification.Title;
   LMsg.Body       := ANotification.AlertBody;
   LMsg.FromClick  := True;
   LMsg.ReceivedAt := Now;
   DispatchClick(LMsg);
   End;
End;

Function TNeoPushManager.ParsePushJson(Const AJson : String; AFromClick : Boolean) : TNeoPushMessage;
Var
   LRoot  : TJSONValue;
   LObj   : TJSONObject;
   LData  : TJSONValue;
   LDObj  : TJSONObject;
   LPair  : TJSONPair;
   LItem  : TNeoPushPair;
   I      : Integer;
Begin
Result                 := Default(TNeoPushMessage);
Result.PayloadJson     := AJson;
Result.FromClick       := AFromClick;
Result.WasInForeground := Not AFromClick;
Result.ReceivedAt      := Now;

LRoot := TJSONObject.ParseJSONValue(AJson);
Try
   If Not (LRoot Is TJSONObject) Then
      Exit;
   LObj := TJSONObject(LRoot);

   Result.Id    := JsonStr(LObj, 'id');
   Result.Title := JsonStr(LObj, 'title');
   Result.Body  := JsonStr(LObj, 'body');
   If Result.Body = '' Then
      Result.Body := JsonStr(LObj, 'message');
   If Result.Body = '' Then
      Result.Body := JsonStr(LObj, 'gcm.notification.body');
   If Result.Title = '' Then
      Result.Title := JsonStr(LObj, 'gcm.notification.title');

   LData := LObj.GetValue('data');
   If LData Is TJSONObject Then
      LDObj := TJSONObject(LData)
   Else
      LDObj := LObj;

   SetLength(Result.Data, LDObj.Count);
   For I := 0 To LDObj.Count - 1 Do
      Begin
      LPair       := LDObj.Pairs[I];
      LItem.Key   := LPair.JsonString.Value;
      If (LPair.JsonValue <> Nil) And (Not (LPair.JsonValue Is TJSONNull)) Then
         LItem.Value := LPair.JsonValue.Value
      Else
         LItem.Value := '';
      Result.Data[I] := LItem;
      End;
Finally
   LRoot.Free;
   End;
End;

Procedure TNeoPushManager.DispatchToken(Const AToken : String);
Begin
If Trim(AToken) = '' Then
   Exit;
FCurrentToken := Trim(AToken);
FState        := TNeoPushState.psRegistered;
If Assigned(FOnToken) Then
   TNeoVSyncManager.GetInstance.PostTask(
      Procedure
      Begin
      If Assigned(FOnToken) Then
         FOnToken(FOwner, FCurrentToken, FPlatform);
      End);
End;

Procedure TNeoPushManager.DispatchReceive(Const AMsg : TNeoPushMessage);
Begin
FLastLocalMsg    := AMsg;
FHasLastLocalMsg := True;
If Assigned(FOnReceive) Then
   TNeoVSyncManager.GetInstance.PostTask(
      Procedure
      Begin
      If Assigned(FOnReceive) Then
         FOnReceive(FOwner, AMsg);
      End);
End;

Procedure TNeoPushManager.DispatchClick(Const AMsg : TNeoPushMessage);
Begin
If Assigned(FOnClick) Then
   TNeoVSyncManager.GetInstance.PostTask(
      Procedure
      Begin
      If Assigned(FOnClick) Then
         FOnClick(FOwner, AMsg);
      End);
End;

Procedure TNeoPushManager.DispatchError(Const AError : String);
Begin
FState := TNeoPushState.psError;
If Assigned(FOnError) Then
   TNeoVSyncManager.GetInstance.PostTask(
      Procedure
      Begin
      If Assigned(FOnError) Then
         FOnError(FOwner, AError);
      End);
End;

{$IFDEF MSWINDOWS}
Function TNeoPushManager.LoadOrCreateWindowsToken : String;
Var
   LFile : String;
   LGuid : TGUID;
Begin
LFile := TPath.Combine(TPath.GetHomePath, 'neoui_push_device.id');
Try
   If TFile.Exists(LFile) Then
      Begin
      Result := Trim(TFile.ReadAllText(LFile, TEncoding.UTF8));
      If Result <> '' Then
         Exit;
      End;
   CreateGUID(LGuid);
   Result := 'win-' + LowerCase(StringReplace(StringReplace(GUIDToString(LGuid), '{', '', [rfReplaceAll]), '}', '', [rfReplaceAll]));
   TFile.WriteAllText(LFile, Result, TEncoding.UTF8);
Except
   CreateGUID(LGuid);
   Result := 'win-' + LowerCase(StringReplace(StringReplace(GUIDToString(LGuid), '{', '', [rfReplaceAll]), '}', '', [rfReplaceAll]));
   End;
End;

Procedure TNeoPushManager.StartWindowsPolling;
Var
   LIntervalMs : Integer;
Begin
StopWindowsPolling;
FStopFlag := False;
FRunning  := True;
DispatchToken(LoadOrCreateWindowsToken);

If FSettings <> Nil Then
   LIntervalMs := FSettings.WindowsPollIntervalMs
Else
   LIntervalMs := 5000;
If LIntervalMs < 1500 Then
   LIntervalMs := 1500;

FPollThread := TThread.CreateAnonymousThread(
   Procedure
   Var
      LClient  : THTTPClient;
      LResp    : IHTTPResponse;
      LBody    : String;
      LHead    : TNetHeaders;
      LRoot    : TJSONValue;
      LArrNode : TJSONValue;
      LArr     : TJSONArray;
      LMsg     : TNeoPushMessage;
      I        : Integer;
      LSlept   : Integer;
      LUrl     : String;
      LTok     : String;
   Begin
   LClient := THTTPClient.Create;
   Try
      LClient.ConnectionTimeout := 6000;
      LClient.ResponseTimeout   := 10000;
      While Not FStopFlag Do
         Begin
         LUrl := FWindowsEndpoint;
         LTok := FAuthToken;
         If (LUrl <> '') And (LTok <> '') Then
            Begin
            Try
               LHead := [TNameValuePair.Create('Authorization', 'Bearer ' + LTok)];
               LResp := LClient.Get(LUrl, Nil, LHead);
               If (LResp.StatusCode >= 200) And (LResp.StatusCode < 300) Then
                  Begin
                  LBody := LResp.ContentAsString(TEncoding.UTF8);
                  LRoot := TJSONObject.ParseJSONValue(LBody);
                  Try
                     If LRoot Is TJSONObject Then
                        Begin
                        LArrNode := TJSONObject(LRoot).GetValue('items');
                        If LArrNode Is TJSONArray Then
                           Begin
                           LArr := TJSONArray(LArrNode);
                           For I := 0 To LArr.Count - 1 Do
                              If LArr.Items[I] Is TJSONObject Then
                                 Begin
                                 LMsg := ParsePushJson(LArr.Items[I].ToJSON, False);
                                 If (FSettings = Nil) Or FSettings.ShowLocalInForeground Then
                                    TNeoVSyncManager.GetInstance.PostTask(
                                       Procedure
                                       Begin
                                       ShowLocal(LMsg.Title, LMsg.Body, LMsg.Id);
                                       End);
                                 DispatchReceive(LMsg);
                                 End;
                           End;
                        End;
                  Finally
                     LRoot.Free;
                     End;
                  End;
            Except
               { Falha transitória de rede: tenta novamente no próximo ciclo }
               End;
            End;
         LSlept := 0;
         While (Not FStopFlag) And (LSlept < LIntervalMs) Do
            Begin
            Sleep(250);
            Inc(LSlept, 250);
            End;
         End;
   Finally
      LClient.Free;
      FRunning := False;
      End;
   End);
FPollThread.FreeOnTerminate := False;
FPollThread.Start;
End;

Procedure TNeoPushManager.StopWindowsPolling;
Begin
FStopFlag := True;
If Assigned(FPollThread) Then
   Begin
   FPollThread.WaitFor;
   FreeAndNil(FPollThread);
   End;
FRunning := False;
End;
{$ENDIF}

{$IF Defined(ANDROID) Or Defined(IOS)}
Procedure TNeoPushManager.HandleMobileServiceChange(Sender : TObject; AChange : Integer);
Var
   LBridge : TNeoMobilePushBridge;
   LToken  : String;
Begin
LBridge := TNeoMobilePushBridge(FPushConn);
If (LBridge = Nil) Or (LBridge.Connection = Nil) Or (LBridge.Connection.Service = Nil) Then
   Exit;
If (AChange And 1) <> 0 Then
   Begin
   LToken := LBridge.Connection.Service.DeviceTokenValue[TPushService.TDeviceTokenNames.DeviceToken];
   If Trim(LToken) <> '' Then
      DispatchToken(LToken);
   End;
If (AChange And 2) <> 0 Then
   Begin
   If LBridge.Connection.Service.Status = TPushService.TStatus.StartupError Then
      DispatchError(LBridge.Connection.Service.StartupError);
   End;
End;

Procedure TNeoPushManager.HandleMobileNotification(Sender : TObject; Const AJson : String; AFromClick : Boolean);
Var
   LMsg : TNeoPushMessage;
Begin
LMsg := ParsePushJson(AJson, AFromClick);
If AFromClick Then
   DispatchClick(LMsg)
Else
   Begin
   If (FSettings <> Nil) And FSettings.ShowLocalInForeground And (Trim(LMsg.Body) <> '') Then
      ShowLocal(LMsg.Title, LMsg.Body, LMsg.Id);
   DispatchReceive(LMsg);
   End;
End;

Procedure TNeoPushManager.ActivateMobileService;
Var
   LService : TPushService;
   LBridge  : TNeoMobilePushBridge;
   LToken   : String;
   LNotif   : TPushServiceNotification;
Begin
StopMobilePush;
LService := TPushServiceManager.Instance.GetServiceByName(TPushService.TServiceNames.FCM);
{$IFDEF IOS}
If LService = Nil Then
   LService := TPushServiceManager.Instance.GetServiceByName(TPushService.TServiceNames.APS);
{$ENDIF}
If LService = Nil Then
   Begin
   DispatchError('Serviço de Push FCM/APNs não disponível neste build.');
   Exit;
   End;

LBridge   := TNeoMobilePushBridge.Create(Self, LService);
FPushConn := LBridge;

LToken := LService.DeviceTokenValue[TPushService.TDeviceTokenNames.DeviceToken];
If Trim(LToken) <> '' Then
   DispatchToken(LToken);

For LNotif In LService.StartupNotifications Do
   If (LNotif <> Nil) And (LNotif.Json <> Nil) Then
      HandleMobileNotification(Self, LNotif.Json.ToJSON, True);
End;

Procedure TNeoPushManager.StartMobilePush;
Begin
{$IFDEF ANDROID}
If TOSVersion.Check(13) And (Not PermissionsService.IsPermissionGranted('android.permission.POST_NOTIFICATIONS')) Then
   Begin
   If FRequestingPermission Then
      Exit;
   FRequestingPermission := True;
   PermissionsService.RequestPermissions(['android.permission.POST_NOTIFICATIONS'],
      Procedure(Const APermissions : TClassicStringDynArray; Const AGrantResults : TClassicPermissionStatusDynArray)
      Begin
      FRequestingPermission := False;
      If (Length(AGrantResults) > 0) And (AGrantResults[0] = TPermissionStatus.Granted) Then
         ActivateMobileService
      Else
         Begin
         FState := TNeoPushState.psPermissionDenied;
         DispatchError('Permissão de notificações negada pelo usuário.');
         End;
      TNeoMessageBus.Current.Publish('NEOUI_PUSH_PERM_DONE', TValue.Empty);
      End);
   End
Else
   Begin
   FRequestingPermission := False;
   ActivateMobileService;
   TNeoMessageBus.Current.Publish('NEOUI_PUSH_PERM_DONE', TValue.Empty);
   End;
{$ELSE}
ActivateMobileService;
{$ENDIF}
End;

Procedure TNeoPushManager.StopMobilePush;
Begin
If Assigned(FPushConn) Then
   FreeAndNil(FPushConn);
End;
{$ENDIF}

Function TNeoPushManager.Start : TNeoPushManager;
Begin
Result := Self;
If (FSettings <> Nil) And (Not FSettings.Enabled) Then
   Exit;
FState := TNeoPushState.psStarting;
{$IFDEF MSWINDOWS}
StartWindowsPolling;
{$ENDIF}
{$IF Defined(ANDROID) Or Defined(IOS)}
StartMobilePush;
{$ENDIF}
End;

Function TNeoPushManager.Stop : TNeoPushManager;
Begin
Result := Self;
{$IFDEF MSWINDOWS}
StopWindowsPolling;
{$ENDIF}
{$IF Defined(ANDROID) Or Defined(IOS)}
StopMobilePush;
{$ENDIF}
FState := TNeoPushState.psIdle;
End;

End.
