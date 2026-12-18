unit NeoUI.Internet.Windows;

interface

{$IFDEF MSWINDOWS}
uses
   System.SysUtils,
   System.Classes,
   System.Win.WinRT,
   Winapi.WinRT,
   Winapi.CommonTypes,
   Winapi.Networking.Connectivity,
   NeoUI.Interfaces,
   NeoUI.Internet.Provider;

type
   TNeoWindowsInternetProvider = class;

   TNetworkStatusChangedHandler = class(TInterfacedObject, NetworkStatusChangedEventHandler)
   private
      [Weak] FProvider : TNeoWindowsInternetProvider;
   public
      constructor Create(aProvider: TNeoWindowsInternetProvider);
      procedure Invoke(sender: IInspectable); safecall;
   end;

   TNeoWindowsInternetProvider = class(TInterfacedObject, INeoInternetProvider)
   private
      [Weak] FOwner    : TObject;
      FToken           : EventRegistrationToken;
      FHandler         : NetworkStatusChangedEventHandler;
      FRegistered      : Boolean;
      procedure NotifyOwner;
      function  ProfileKind(const aProfile: IConnectionProfile): TNeoConnectionKind;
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

{$IFDEF MSWINDOWS}
uses
   NeoUI.Internet;

type
   THackInternet = class(TNeoInternet);

const
   { IANA interface types }
   IANA_ETHERNET     = 6;
   IANA_IEEE80211    = 71;
   IANA_WWAN_PACK1   = 243;
   IANA_WWAN_PACK2   = 244;

{ TNetworkStatusChangedHandler }

constructor TNetworkStatusChangedHandler.Create(aProvider: TNeoWindowsInternetProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TNetworkStatusChangedHandler.Invoke(sender: IInspectable);
begin
if FProvider <> nil then
   FProvider.NotifyOwner;
end;

{ TNeoWindowsInternetProvider }

constructor TNeoWindowsInternetProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner      := aOwner;
FRegistered := False;
FHandler    := TNetworkStatusChangedHandler.Create(Self);
end;

destructor TNeoWindowsInternetProvider.Destroy;
begin
Stop;
FHandler := nil;
inherited;
end;

procedure TNeoWindowsInternetProvider.NotifyOwner;
begin
if FOwner <> nil then
   THackInternet(FOwner).DoConnectivityChanged;
end;

function TNeoWindowsInternetProvider.ProfileKind(const aProfile: IConnectionProfile): TNeoConnectionKind;
var
   LProfile2 : IConnectionProfile2;
   LAdapter  : INetworkAdapter;
   LIana     : Cardinal;
begin
Result := ckNone;
if aProfile = nil then
   Exit;

if Supports(aProfile, IConnectionProfile2, LProfile2) then
   begin
   if LProfile2.IsWlanConnectionProfile then
      Exit(ckWifi);
   if LProfile2.IsWwanConnectionProfile then
      Exit(ckCellular);
   end;

try
   LAdapter := aProfile.NetworkAdapter;
   if LAdapter <> nil then
      begin
      LIana := LAdapter.IanaInterfaceType;
      if LIana = IANA_ETHERNET then
         Exit(ckEthernet);
      if LIana = IANA_IEEE80211 then
         Exit(ckWifi);
      if (LIana = IANA_WWAN_PACK1) or (LIana = IANA_WWAN_PACK2) then
         Exit(ckCellular);
      { Fallback: muitos adaptadores Ethernet usam outros IANA — se não for Wi‑Fi/WWAN, cabo. }
      if not (Supports(aProfile, IConnectionProfile2, LProfile2) and
         (LProfile2.IsWlanConnectionProfile or LProfile2.IsWwanConnectionProfile)) then
         Exit(ckEthernet);
      end;
except
end;
end;

function TNeoWindowsInternetProvider.QueryIsOnline: Boolean;
var
   LProfile : IConnectionProfile;
begin
Result := False;
try
   LProfile := TNetworkInformation.GetInternetConnectionProfile;
   if LProfile = nil then
      Exit;
   Result := LProfile.GetNetworkConnectivityLevel = NetworkConnectivityLevel.InternetAccess;
except
   Result := False;
end;
end;

function TNeoWindowsInternetProvider.QueryConnectionKind: TNeoConnectionKind;
var
   LProfile : IConnectionProfile;
begin
Result := ckNone;
try
   LProfile := TNetworkInformation.GetInternetConnectionProfile;
   if (LProfile = nil) or
      (LProfile.GetNetworkConnectivityLevel <> NetworkConnectivityLevel.InternetAccess) then
      Exit;
   Result := ProfileKind(LProfile);
except
   Result := ckNone;
end;
end;

procedure TNeoWindowsInternetProvider.Start;
begin
if FRegistered or (FHandler = nil) then
   Exit;
try
   FToken := TNetworkInformation.add_NetworkStatusChanged(FHandler);
   FRegistered := True;
except
   FRegistered := False;
end;
end;

procedure TNeoWindowsInternetProvider.Stop;
begin
if not FRegistered then
   Exit;
try
   TNetworkInformation.remove_NetworkStatusChanged(FToken);
except
end;
FRegistered := False;
end;

{$ENDIF}

end.
