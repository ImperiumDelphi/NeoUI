unit NeoUI.Internet;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Internet.Provider;

type
   TNeoInternet = class(TInterfacedObject, INeoInternet)
   private
      FProvider        : INeoInternetProvider;
      FOnOnline        : TProc;
      FOnOffline       : TProc;
      FIsRunning       : Boolean;
      FIsOnline        : Boolean;
      FConnectionKind  : TNeoConnectionKind;
      FHasEmitted      : Boolean;
      procedure CheckProvider;
      procedure ApplyState(const aOnline: Boolean; const aKind: TNeoConnectionKind;
         const aForceEmit: Boolean);
   public
      constructor Create;
      destructor  Destroy; override;
      procedure DoConnectivityChanged;

      { INeoInternet }
      procedure Start;
      procedure Stop;
      function  IsRunning      : Boolean;
      function  IsOnline       : Boolean;
      function  ConnectionKind : TNeoConnectionKind;
      function  IsWifi         : Boolean;
      function  IsCellular     : Boolean;
      function  IsEthernet     : Boolean;
      function  IsCable        : Boolean;
      function  OnOnline (const aProc: TProc): INeoInternet;
      function  OnOffline(const aProc: TProc): INeoInternet;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.Internet.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Internet.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.Internet.Windows,
   {$ENDIF}
   System.Types,
   FMX.Types;

{ TNeoInternet }

constructor TNeoInternet.Create;
begin
inherited Create;
FIsRunning      := False;
FIsOnline       := False;
FConnectionKind := ckNone;
FHasEmitted     := False;
end;

destructor TNeoInternet.Destroy;
begin
Stop;
inherited;
end;

procedure TNeoInternet.CheckProvider;
begin
if FProvider <> nil then
   Exit;
{$IFDEF ANDROID}
FProvider := TNeoAndroidInternetProvider.Create(Self);
{$ENDIF}
{$IFDEF IOS}
FProvider := TNeoiOSInternetProvider.Create(Self);
{$ENDIF}
{$IFDEF MSWINDOWS}
FProvider := TNeoWindowsInternetProvider.Create(Self);
{$ENDIF}
end;

procedure TNeoInternet.ApplyState(const aOnline: Boolean; const aKind: TNeoConnectionKind;
   const aForceEmit: Boolean);
var
   LOnline : Boolean;
   LKind   : TNeoConnectionKind;
   LChanged: Boolean;
begin
LOnline := aOnline;
if not LOnline then
   LKind := ckNone
else
   LKind := aKind;

LChanged := (not FHasEmitted) or aForceEmit or (LOnline <> FIsOnline) or (LKind <> FConnectionKind);
FIsOnline       := LOnline;
FConnectionKind := LKind;
if not LChanged then
   Exit;

FHasEmitted := True;
if FIsOnline then
   begin
   if Assigned(FOnOnline) then
      FOnOnline();
   end
else
   begin
   if Assigned(FOnOffline) then
      FOnOffline();
   end;
end;

procedure TNeoInternet.DoConnectivityChanged;
var
   LOnline : Boolean;
   LKind   : TNeoConnectionKind;
begin
if FProvider = nil then
   Exit;
LOnline := FProvider.QueryIsOnline;
if LOnline then
   LKind := FProvider.QueryConnectionKind
else
   LKind := ckNone;
Log.d(Format('NeoUI.Internet DoConnectivityChanged online=%s kind=%d queue UI',
   [BoolToStr(LOnline, True), Ord(LKind)]));

TThread.Queue(nil,
   procedure
   begin
   Log.d(Format('NeoUI.Internet ApplyState queued online=%s kind=%d',
      [BoolToStr(LOnline, True), Ord(LKind)]));
   ApplyState(LOnline, LKind, False);
   end);
end;

function TNeoInternet.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

function TNeoInternet.IsOnline: Boolean;
begin
Result := FIsOnline;
end;

function TNeoInternet.ConnectionKind: TNeoConnectionKind;
begin
Result := FConnectionKind;
end;

function TNeoInternet.IsWifi: Boolean;
begin
Result := FIsOnline and (FConnectionKind = ckWifi);
end;

function TNeoInternet.IsCellular: Boolean;
begin
Result := FIsOnline and (FConnectionKind = ckCellular);
end;

function TNeoInternet.IsEthernet: Boolean;
begin
Result := FIsOnline and (FConnectionKind = ckEthernet);
end;

function TNeoInternet.IsCable: Boolean;
begin
Result := IsEthernet;
end;

function TNeoInternet.OnOnline(const aProc: TProc): INeoInternet;
begin
FOnOnline := aProc;
Result := Self;
end;

function TNeoInternet.OnOffline(const aProc: TProc): INeoInternet;
begin
FOnOffline := aProc;
Result := Self;
end;

procedure TNeoInternet.Start;
var
   LOnline : Boolean;
   LKind   : TNeoConnectionKind;
begin
if FIsRunning then
   Exit;
Log.d('NeoUI.Internet Start (register NetworkCallback)');
CheckProvider;
if FProvider = nil then
   begin
   { Plataforma sem provider: permanece offline. }
   FIsRunning := True;
   ApplyState(False, ckNone, True);
   Exit;
   end;
FProvider.Start;
FIsRunning := True;
LOnline := FProvider.QueryIsOnline;
if LOnline then
   LKind := FProvider.QueryConnectionKind
else
   LKind := ckNone;
ApplyState(LOnline, LKind, True);
end;

procedure TNeoInternet.Stop;
begin
if not FIsRunning then
   Exit;
if FProvider <> nil then
   FProvider.Stop;
FIsRunning := False;
end;

end.
