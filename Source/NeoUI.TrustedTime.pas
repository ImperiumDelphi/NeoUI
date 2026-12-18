unit NeoUI.TrustedTime;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Diagnostics,
   System.DateUtils,
   System.Generics.Collections,
   System.Threading,
   FMX.Types,
   NeoUI.Interfaces;

type
   TNeoTrustedTime = class(TInterfacedObject, INeoTrustedTime)
   private
      FIsRunning      : Boolean;
      FIsSynced       : Boolean;
      FSyncing        : Boolean;
      FInterrupted    : Boolean;
      FAutoFailover   : Boolean;
      FPreferSet      : Boolean;
      FPreferId       : TNeoTimeProviderId;
      FActiveProvider : TNeoTimeProviderId;
      FAnchorUtc      : TDateTime;
      FAnchorMono     : Int64; { TStopwatch ticks at sync }
      FStopwatch      : TStopwatch;
      FLastSyncAt     : TDateTime;
      FLastTickSec    : Int64;
      FOnSynced       : TProc;
      FOnFailed       : TProc;
      FOnTick         : TProc<TDateTime>;
      FTickTimer      : TTimer;
      FInternetHooked : Boolean;
      FLastOnlineSync : TDateTime;
      procedure EnsureInternetHooks;
      procedure HandleOnline;
      procedure HandleOffline;
      procedure OnTickTimer(Sender: TObject);
      function  MonoElapsedSeconds: Double;
      function  TrySyncProvider(const aId: TNeoTimeProviderId; out aUtc: TDateTime): Boolean;
      function  TrySntp(const aHost: string; out aUtc: TDateTime): Boolean;
      function  TryHttpWorldTime(out aUtc: TDateTime): Boolean;
      procedure ApplySync(const aUtc: TDateTime; const aId: TNeoTimeProviderId);
      procedure RunSyncAsync;
      function  BuildProviderOrder: TArray<TNeoTimeProviderId>;
   public
      constructor Create;
      destructor  Destroy; override;

      { INeoTrustedTime }
      procedure Start;
      procedure Stop;
      function  IsRunning      : Boolean;
      function  IsSynced       : Boolean;
      function  Now            : TDateTime;
      function  UtcNow         : TDateTime;
      function  TryNow(out aLocal: TDateTime): Boolean;
      function  TryUtcNow(out aUtc: TDateTime): Boolean;
      function  LastSyncAt     : TDateTime;
      function  ActiveProvider : TNeoTimeProviderId;
      Function  Prefer : TNeoTimeProviderPicker<INeoTrustedTime>;
      function  AutoFailover(const aEnabled: Boolean): INeoTrustedTime;
      function  SyncNow: INeoTrustedTime;
      function  OnSynced(const aProc: TProc): INeoTrustedTime;
      function  OnFailed(const aProc: TProc): INeoTrustedTime;
      function  OnTick(const aProc: TProc<TDateTime>): INeoTrustedTime;
   end;

implementation

uses
   System.Net.Socket,
   System.Net.HttpClient,
   System.JSON,
   NeoUI.Hardware;

const
   SNTP_TIMEOUT_MS   = 3000;
   SNTP_PORT         = 123;
   ONLINE_DEBOUNCE_S = 5;

type
   TSntpPacket = packed array[0..47] of Byte;

function ProviderHost(const aId: TNeoTimeProviderId): string;
begin
case aId of
   ttpGoogle:     Result := 'time.google.com';
   ttpCloudflare: Result := 'time.cloudflare.com';
   ttpNist:       Result := 'time.nist.gov';
   ttpPool:       Result := 'pool.ntp.org';
   ttpBrasil:     Result := 'a.st1.ntp.br';
else
   Result := '';
end;
end;

function NtpToDateTime(const aSeconds: UInt32; const aFraction: UInt32): TDateTime;
const
   NTP_EPOCH_OFFSET = 2208988800; { seconds between 1900 and 1970 }
var
   LUnix : Int64;
   LFrac : Double;
begin
LUnix := Int64(aSeconds) - NTP_EPOCH_OFFSET;
if LUnix < 0 then
   LUnix := 0;
LFrac := aFraction / 4294967296.0; { 2^32 }
Result := UnixToDateTime(LUnix, False) + (LFrac / SecsPerDay);
end;

{ TNeoTrustedTime }

constructor TNeoTrustedTime.Create;
begin
inherited Create;
FIsRunning      := False;
FIsSynced       := False;
FSyncing        := False;
FInterrupted    := True; { força sync no primeiro online }
FAutoFailover   := True;
FPreferSet      := False;
FPreferId       := ttpGoogle;
FActiveProvider := ttpGoogle;
FAnchorUtc      := 0;
FAnchorMono     := 0;
FLastSyncAt     := 0;
FLastTickSec    := -1;
FLastOnlineSync := 0;
FInternetHooked := False;
FStopwatch := TStopwatch.StartNew;
FTickTimer := TTimer.Create(nil);
FTickTimer.Enabled := False;
FTickTimer.Interval := 250;
FTickTimer.OnTimer := OnTickTimer;
end;

destructor TNeoTrustedTime.Destroy;
begin
Stop;
FreeAndNil(FTickTimer);
inherited;
end;

procedure TNeoTrustedTime.EnsureInternetHooks;
begin
if FInternetHooked then
   Exit;
Hardware.Internet
   .OnOnline(HandleOnline)
   .OnOffline(HandleOffline);
FInternetHooked := True;
if not Hardware.Internet.IsRunning then
   Hardware.Internet.Start;
end;

procedure TNeoTrustedTime.HandleOffline;
begin
FInterrupted := True;
end;

procedure TNeoTrustedTime.HandleOnline;
begin
if not FIsRunning then
   Exit;
if FIsSynced and (not FInterrupted) then
   Exit;
if (FLastOnlineSync > 0) and
   (SecondsBetween(System.SysUtils.Now, FLastOnlineSync) < ONLINE_DEBOUNCE_S) then
   Exit;
FInterrupted := False;
SyncNow;
end;

function TNeoTrustedTime.MonoElapsedSeconds: Double;
begin
if not FStopwatch.IsRunning then
   FStopwatch.Start;
Result := (FStopwatch.ElapsedTicks - FAnchorMono) / FStopwatch.Frequency;
end;

function TNeoTrustedTime.UtcNow: TDateTime;
begin
if not FIsSynced then
   Exit(0);
Result := FAnchorUtc + (MonoElapsedSeconds / SecsPerDay);
end;

function TNeoTrustedTime.Now: TDateTime;
begin
if not FIsSynced then
   Exit(0);
Result := TTimeZone.Local.ToLocalTime(UtcNow);
end;

function TNeoTrustedTime.TryUtcNow(out aUtc: TDateTime): Boolean;
begin
Result := FIsSynced;
if Result then
   aUtc := UtcNow
else
   aUtc := 0;
end;

function TNeoTrustedTime.TryNow(out aLocal: TDateTime): Boolean;
begin
Result := FIsSynced;
if Result then
   aLocal := Now
else
   aLocal := 0;
end;

function TNeoTrustedTime.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

function TNeoTrustedTime.IsSynced: Boolean;
begin
Result := FIsSynced;
end;

function TNeoTrustedTime.LastSyncAt: TDateTime;
begin
Result := FLastSyncAt;
end;

function TNeoTrustedTime.ActiveProvider: TNeoTimeProviderId;
begin
Result := FActiveProvider;
end;

Function TNeoTrustedTime.Prefer : TNeoTimeProviderPicker<INeoTrustedTime>;
Begin
Result := TNeoTimeProviderPicker<INeoTrustedTime>.Create(
   Procedure(aId : TNeoTimeProviderId)
   Begin
   FPreferId  := aId;
   FPreferSet := True;
   End, Self);
End;

function TNeoTrustedTime.AutoFailover(const aEnabled: Boolean): INeoTrustedTime;
begin
FAutoFailover := aEnabled;
Result := Self;
end;

function TNeoTrustedTime.OnSynced(const aProc: TProc): INeoTrustedTime;
begin
FOnSynced := aProc;
Result := Self;
end;

function TNeoTrustedTime.OnFailed(const aProc: TProc): INeoTrustedTime;
begin
FOnFailed := aProc;
Result := Self;
end;

function TNeoTrustedTime.OnTick(const aProc: TProc<TDateTime>): INeoTrustedTime;
begin
FOnTick := aProc;
if (FTickTimer <> nil) and FIsRunning then
   FTickTimer.Enabled := Assigned(FOnTick);
Result := Self;
end;

procedure TNeoTrustedTime.OnTickTimer(Sender: TObject);
var
   LSec : Int64;
   LNow : TDateTime;
begin
if not Assigned(FOnTick) then
   Exit;
{ Self.Now / Self.UtcNow — NÃO System.SysUtils.Now (relógio do aparelho).
  Com IsSynced: ancora NTP + TStopwatch monotônico (imune a mudança de data/hora do SO). }
if not FIsSynced then
   Exit;
LNow := Self.Now;
LSec := DateTimeToUnix(Self.UtcNow, False);
if LSec = FLastTickSec then
   Exit;
FLastTickSec := LSec;
FOnTick(LNow);
end;

function TNeoTrustedTime.TrySntp(const aHost: string; out aUtc: TDateTime): Boolean;
var
   LSocket   : TSocket;
   LEndpoint : TNetEndpoint;
   LFrom     : TNetEndpoint;
   LReq      : TSntpPacket;
   LRsp      : TSntpPacket;
   LRead     : Integer;
   LSec      : UInt32;
   LFrac     : UInt32;
begin
Result := False;
aUtc := 0;
if aHost = '' then
   Exit;
FillChar(LReq, SizeOf(LReq), 0);
FillChar(LRsp, SizeOf(LRsp), 0);
{ LI=0, VN=3, Mode=3 (client) }
LReq[0] := $1B;
try
   { UDP: Bind local + SendTo/ReceiveFrom com buffer fixo de 48 bytes.
     Evitar ReceiveFrom(TBytes, Count): com Available=0 a RTL tenta ler 1 byte
     e gera WSAEMSGSIZE (10040) no datagrama SNTP. }
   LEndpoint := TNetEndpoint.Create(TIPAddress.LookupName(aHost, True), SNTP_PORT);
   LSocket := TSocket.Create(TSocketType.UDP);
   try
      LSocket.ReceiveTimeout := SNTP_TIMEOUT_MS;
      LSocket.SendTimeout    := SNTP_TIMEOUT_MS;
      LSocket.Bind(TNetEndpoint.Create(TIPAddress.Any, 0));
      if LSocket.SendTo(LReq[0], SizeOf(LReq), LEndpoint) <= 0 then
         Exit;
      LRead := LSocket.ReceiveFrom(LRsp[0], SizeOf(LRsp), LFrom);
      if LRead < 48 then
         Exit;
      LSec  := (UInt32(LRsp[40]) shl 24) or (UInt32(LRsp[41]) shl 16) or
               (UInt32(LRsp[42]) shl 8) or UInt32(LRsp[43]);
      LFrac := (UInt32(LRsp[44]) shl 24) or (UInt32(LRsp[45]) shl 16) or
               (UInt32(LRsp[46]) shl 8) or UInt32(LRsp[47]);
      if LSec = 0 then
         Exit;
      aUtc := NtpToDateTime(LSec, LFrac);
      Result := aUtc > EncodeDate(2000, 1, 1);
   finally
      LSocket.Close;
      LSocket.Free;
   end;
except
   Result := False;
end;
end;

function TNeoTrustedTime.TryHttpWorldTime(out aUtc: TDateTime): Boolean;
var
   LHttp : THTTPClient;
   LRsp  : IHTTPResponse;
   LJson : TJSONValue;
   LObj  : TJSONObject;
   LUnix : Int64;
begin
Result := False;
aUtc := 0;
LHttp := THTTPClient.Create;
try
   LHttp.ConnectionTimeout := SNTP_TIMEOUT_MS;
   LHttp.ResponseTimeout   := SNTP_TIMEOUT_MS;
   try
      LRsp := LHttp.Get('https://worldtimeapi.org/api/timezone/Etc/UTC');
      if (LRsp = nil) or (LRsp.StatusCode < 200) or (LRsp.StatusCode >= 300) then
         Exit;
      LJson := TJSONObject.ParseJSONValue(LRsp.ContentAsString);
      if LJson = nil then
         Exit;
      try
         if not (LJson is TJSONObject) then
            Exit;
         LObj := TJSONObject(LJson);
         if not LObj.TryGetValue<Int64>('unixtime', LUnix) then
            Exit;
         aUtc := UnixToDateTime(LUnix, False);
         Result := aUtc > EncodeDate(2000, 1, 1);
      finally
         LJson.Free;
      end;
   except
      Result := False;
   end;
finally
   LHttp.Free;
end;
end;

function TNeoTrustedTime.TrySyncProvider(const aId: TNeoTimeProviderId; out aUtc: TDateTime): Boolean;
begin
if aId = ttpHttpWorldTime then
   Result := TryHttpWorldTime(aUtc)
else
   Result := TrySntp(ProviderHost(aId), aUtc);
end;

function TNeoTrustedTime.BuildProviderOrder: TArray<TNeoTimeProviderId>;
var
   LList : TList<TNeoTimeProviderId>;
   LId   : TNeoTimeProviderId;
begin
LList := TList<TNeoTimeProviderId>.Create;
try
   if FPreferSet then
      LList.Add(FPreferId)
   else
      LList.Add(ttpGoogle);
   if FAutoFailover then
      for LId := Low(TNeoTimeProviderId) to High(TNeoTimeProviderId) do
         if LList.IndexOf(LId) < 0 then
            LList.Add(LId);
   Result := LList.ToArray;
finally
   LList.Free;
end;
end;

procedure TNeoTrustedTime.ApplySync(const aUtc: TDateTime; const aId: TNeoTimeProviderId);
begin
if not FStopwatch.IsRunning then
   FStopwatch.Start;
FAnchorUtc      := aUtc;
FAnchorMono     := FStopwatch.ElapsedTicks;
FActiveProvider := aId;
FIsSynced       := True;
FInterrupted    := False;
FLastSyncAt     := System.SysUtils.Now;
FLastOnlineSync := FLastSyncAt;
if Assigned(FOnSynced) then
   FOnSynced();
end;

procedure TNeoTrustedTime.RunSyncAsync;
begin
if FSyncing then
   Exit;
FSyncing := True;
TTask.Run(
   procedure
   var
      LOrder : TArray<TNeoTimeProviderId>;
      LId    : TNeoTimeProviderId;
      LUtc   : TDateTime;
      LOk    : Boolean;
      LUsed  : TNeoTimeProviderId;
      I      : Integer;
   begin
   LOk := False;
   LUsed := ttpGoogle;
   LUtc := 0;
   try
      LOrder := BuildProviderOrder;
      for I := 0 to High(LOrder) do
         begin
         LId := LOrder[I];
         if TrySyncProvider(LId, LUtc) then
            begin
            LOk := True;
            LUsed := LId;
            Break;
            end;
         end;
   finally
      TThread.Queue(nil,
         procedure
         begin
         FSyncing := False;
         if LOk then
            ApplySync(LUtc, LUsed)
         else if Assigned(FOnFailed) then
            FOnFailed();
         end);
   end;
   end);
end;

function TNeoTrustedTime.SyncNow: INeoTrustedTime;
begin
Result := Self;
if not Hardware.Internet.IsOnline then
   begin
   FInterrupted := True;
   Exit;
   end;
RunSyncAsync;
end;

procedure TNeoTrustedTime.Start;
begin
if FIsRunning then
   Exit;
FIsRunning := True;
EnsureInternetHooks;
if FTickTimer <> nil then
   FTickTimer.Enabled := Assigned(FOnTick);
if Hardware.Internet.IsOnline and ((not FIsSynced) or FInterrupted) then
   SyncNow;
end;

procedure TNeoTrustedTime.Stop;
begin
if not FIsRunning then
   Exit;
FIsRunning := False;
if FTickTimer <> nil then
   FTickTimer.Enabled := False;
end;

end.
