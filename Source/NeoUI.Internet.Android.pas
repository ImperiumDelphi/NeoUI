unit NeoUI.Internet.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Net,
   Androidapi.Helpers,
   Androidapi.JNI.NeoUIInternet,
   NeoUI.Interfaces,
   NeoUI.Internet.Provider;

type
   TNeoAndroidInternetProvider = class;

   { Listener da classe Java NeoUINetworkCallback — interface, ok com TJavaLocal. }
   TNeoNetworkCallbackListener = class(TJavaLocal, JNeoUINetworkCallback_Listener)
   private
      [Weak] FProvider : TNeoAndroidInternetProvider;
   public
      constructor Create(aProvider: TNeoAndroidInternetProvider);
      procedure onAvailable(network: JNetwork); cdecl;
      procedure onLost(network: JNetwork); cdecl;
      procedure onUnavailable; cdecl;
      procedure onCapabilitiesChanged(network: JNetwork; networkCapabilities: JNetworkCapabilities); cdecl;
      procedure onBlockedStatusChanged(network: JNetwork; blocked: Boolean); cdecl;
   end;

   TNeoAndroidInternetProvider = class(TInterfacedObject, INeoInternetProvider)
   private
      [Weak] FOwner   : TObject;
      FConnMgr        : JConnectivityManager;
      FListener       : JNeoUINetworkCallback_Listener;
      FCallback       : JConnectivityManager_NetworkCallback;
      FRegistered     : Boolean;
      procedure NotifyOwner;
      function  CapsToKind(const aCaps: JNetworkCapabilities): TNeoConnectionKind;
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
      function  QueryIsOnline        : Boolean;
      function  QueryConnectionKind : TNeoConnectionKind;
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}
uses
   NeoUI.Internet,
   FMX.Types;

type
   THackInternet = class(TNeoInternet);

{ TNeoNetworkCallbackListener }

constructor TNeoNetworkCallbackListener.Create(aProvider: TNeoAndroidInternetProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TNeoNetworkCallbackListener.onAvailable(network: JNetwork);
begin
Log.d('NeoUI.Internet callback: onAvailable');
if FProvider <> nil then
   FProvider.NotifyOwner;
end;

procedure TNeoNetworkCallbackListener.onLost(network: JNetwork);
begin
Log.d('NeoUI.Internet callback: onLost');
if FProvider <> nil then
   FProvider.NotifyOwner;
end;

procedure TNeoNetworkCallbackListener.onUnavailable;
begin
Log.d('NeoUI.Internet callback: onUnavailable');
if FProvider <> nil then
   FProvider.NotifyOwner;
end;

procedure TNeoNetworkCallbackListener.onCapabilitiesChanged(network: JNetwork;
   networkCapabilities: JNetworkCapabilities);
begin
Log.d('NeoUI.Internet callback: onCapabilitiesChanged');
if FProvider <> nil then
   FProvider.NotifyOwner;
end;

procedure TNeoNetworkCallbackListener.onBlockedStatusChanged(network: JNetwork; blocked: Boolean);
begin
Log.d('NeoUI.Internet callback: onBlockedStatusChanged blocked=' + BoolToStr(blocked, True));
if FProvider <> nil then
   FProvider.NotifyOwner;
end;

{ TNeoAndroidInternetProvider }

constructor TNeoAndroidInternetProvider.Create(aOwner: TObject);
var
   LService : JObject;
begin
inherited Create;
FOwner := aOwner;
LService := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.CONNECTIVITY_SERVICE);
if LService <> nil then
   FConnMgr := TJConnectivityManager.Wrap((LService as ILocalObject).GetObjectID);
FListener := TNeoNetworkCallbackListener.Create(Self);
FCallback := TJNeoUINetworkCallback.JavaClass.init(FListener);
FRegistered := False;
end;

destructor TNeoAndroidInternetProvider.Destroy;
begin
Stop;
FCallback := nil;
FListener := nil;
inherited;
end;

procedure TNeoAndroidInternetProvider.NotifyOwner;
begin
if FOwner <> nil then
   THackInternet(FOwner).DoConnectivityChanged;
end;

function TNeoAndroidInternetProvider.CapsToKind(const aCaps: JNetworkCapabilities): TNeoConnectionKind;
begin
Result := ckNone;
if aCaps = nil then
   Exit;
{ Prioridade: Ethernet > Wi-Fi > Cellular }
if aCaps.hasTransport(TJNetworkCapabilities.JavaClass.TRANSPORT_ETHERNET) then
   Result := ckEthernet
else if aCaps.hasTransport(TJNetworkCapabilities.JavaClass.TRANSPORT_WIFI) then
   Result := ckWifi
else if aCaps.hasTransport(TJNetworkCapabilities.JavaClass.TRANSPORT_CELLULAR) then
   Result := ckCellular;
end;

function TNeoAndroidInternetProvider.QueryIsOnline: Boolean;
var
   LNet  : JNetwork;
   LCaps : JNetworkCapabilities;
begin
Result := False;
if FConnMgr = nil then
   Exit;
LNet := FConnMgr.getActiveNetwork;
if LNet = nil then
   Exit;
LCaps := FConnMgr.getNetworkCapabilities(LNet);
if LCaps = nil then
   Exit;
if not LCaps.hasCapability(TJNetworkCapabilities.JavaClass.NET_CAPABILITY_INTERNET) then
   Exit;
Result := True;
end;

function TNeoAndroidInternetProvider.QueryConnectionKind: TNeoConnectionKind;
var
   LNet  : JNetwork;
   LCaps : JNetworkCapabilities;
begin
Result := ckNone;
if FConnMgr = nil then
   Exit;
LNet := FConnMgr.getActiveNetwork;
if LNet = nil then
   Exit;
LCaps := FConnMgr.getNetworkCapabilities(LNet);
Result := CapsToKind(LCaps);
end;

procedure TNeoAndroidInternetProvider.Start;
begin
if (FConnMgr = nil) or FRegistered or (FCallback = nil) then
   Exit;
try
   FConnMgr.registerDefaultNetworkCallback(FCallback);
   FRegistered := True;
except
   FRegistered := False;
end;
end;

procedure TNeoAndroidInternetProvider.Stop;
begin
if (FConnMgr = nil) or (not FRegistered) or (FCallback = nil) then
   Exit;
try
   FConnMgr.unregisterNetworkCallback(FCallback);
except
end;
FRegistered := False;
end;

{$ENDIF}

end.
