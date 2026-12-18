unit NeoUI.Internet.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   FMX.Types,
   Macapi.CoreFoundation,
   Macapi.ObjCRuntime,
   NeoUI.Interfaces,
   NeoUI.Internet.Provider;

type
   TNeoiOSInternetProvider = class(TInterfacedObject, INeoInternetProvider)
   private
      [Weak] FOwner : TObject;
      FReachability : Pointer; { SCNetworkReachabilityRef }
      FTimer        : TTimer;
      FLastOnline   : Boolean;
      FLastKind     : TNeoConnectionKind;
      procedure NotifyOwner;
      procedure OnPollTimer(Sender: TObject);
      procedure ReadFlags(out aOnline: Boolean; out aKind: TNeoConnectionKind);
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

{$IFDEF IOS}
uses
   NeoUI.Internet;

type
   THackInternet = class(TNeoInternet);

   SCNetworkReachabilityFlags = UInt32;
   SCNetworkReachabilityRef   = Pointer;

const
   libSystemConfiguration = '/System/Library/Frameworks/SystemConfiguration.framework/SystemConfiguration';

   kSCNetworkReachabilityFlagsReachable            = 1 shl 1;
   kSCNetworkReachabilityFlagsConnectionRequired   = 1 shl 2;
   kSCNetworkReachabilityFlagsIsWWAN               = 1 shl 18;

function SCNetworkReachabilityCreateWithName(allocator: CFAllocatorRef; name: PAnsiChar): SCNetworkReachabilityRef; cdecl;
   external libSystemConfiguration name _PU + 'SCNetworkReachabilityCreateWithName';
function SCNetworkReachabilityGetFlags(target: SCNetworkReachabilityRef; var flags: SCNetworkReachabilityFlags): Boolean; cdecl;
   external libSystemConfiguration name _PU + 'SCNetworkReachabilityGetFlags';

{ TNeoiOSInternetProvider }

constructor TNeoiOSInternetProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner := aOwner;
FReachability := SCNetworkReachabilityCreateWithName(kCFAllocatorDefault, 'one.one.one.one');
FLastOnline := False;
FLastKind   := ckNone;
FTimer := TTimer.Create(nil);
FTimer.Enabled := False;
FTimer.Interval := 1500;
FTimer.OnTimer := OnPollTimer;
end;

destructor TNeoiOSInternetProvider.Destroy;
begin
Stop;
FreeAndNil(FTimer);
if FReachability <> nil then
   begin
   CFRelease(FReachability);
   FReachability := nil;
   end;
inherited;
end;

procedure TNeoiOSInternetProvider.NotifyOwner;
begin
if FOwner <> nil then
   THackInternet(FOwner).DoConnectivityChanged;
end;

procedure TNeoiOSInternetProvider.ReadFlags(out aOnline: Boolean; out aKind: TNeoConnectionKind);
var
   LFlags : SCNetworkReachabilityFlags;
begin
aOnline := False;
aKind   := ckNone;
if FReachability = nil then
   Exit;
if not SCNetworkReachabilityGetFlags(FReachability, LFlags) then
   Exit;
aOnline := ((LFlags and kSCNetworkReachabilityFlagsReachable) <> 0) and
           ((LFlags and kSCNetworkReachabilityFlagsConnectionRequired) = 0);
if not aOnline then
   Exit;
if (LFlags and kSCNetworkReachabilityFlagsIsWWAN) <> 0 then
   aKind := ckCellular
else
   aKind := ckWifi; { iOS reachability não distingue Ethernet facilmente }
end;

procedure TNeoiOSInternetProvider.OnPollTimer(Sender: TObject);
var
   LOnline : Boolean;
   LKind   : TNeoConnectionKind;
begin
ReadFlags(LOnline, LKind);
if (LOnline <> FLastOnline) or (LKind <> FLastKind) then
   begin
   FLastOnline := LOnline;
   FLastKind   := LKind;
   NotifyOwner;
   end;
end;

function TNeoiOSInternetProvider.QueryIsOnline: Boolean;
var
   LKind : TNeoConnectionKind;
begin
ReadFlags(Result, LKind);
end;

function TNeoiOSInternetProvider.QueryConnectionKind: TNeoConnectionKind;
var
   LOnline : Boolean;
begin
ReadFlags(LOnline, Result);
if not LOnline then
   Result := ckNone;
end;

procedure TNeoiOSInternetProvider.Start;
begin
ReadFlags(FLastOnline, FLastKind);
if FTimer <> nil then
   FTimer.Enabled := True;
end;

procedure TNeoiOSInternetProvider.Stop;
begin
if FTimer <> nil then
   FTimer.Enabled := False;
end;

{$ENDIF}

end.
