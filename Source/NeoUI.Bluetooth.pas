unit NeoUI.Bluetooth;

interface

uses
   System.SysUtils,
   System.Generics.Collections,
   NeoUI.Interfaces,
   NeoUI.Bluetooth.Provider;

type
   TNeoBluetooth = class(TInterfacedObject, INeoBluetooth)
   private
      FProvider        : INeoBluetoothProvider;
      FIsRunning       : Boolean;
      FState           : TNeoBluetoothState;
      FConnectedDevice : TNeoBluetoothDevice;
      FLastError       : String;
      FLineBuf         : String;
      FOnStateChanged  : TProc<TNeoBluetoothState>;
      FOnData          : TProc<TBytes>;
      FOnLine          : TProc<String>;
      FOnBondedChanged : TProc;
      procedure CheckProvider;
      procedure SetState(const aState: TNeoBluetoothState; const aError: String = '');
      procedure AppendLines(const aText: String);
   public
      constructor Create;
      destructor  Destroy; override;

      { Called by platform provider (may be off main thread). }
      procedure DoStateChanged(const aState: TNeoBluetoothState; const aError: String;
         const aDevice: TNeoBluetoothDevice);
      procedure DoDataReceived(const aData: TBytes);
      procedure DoBondedChanged;

      function  RequestPermissions: INeoBluetooth;
      function  IsAvailable: Boolean;
      function  IsEnabled: Boolean;
      function  GetBondedDevices: TArray<TNeoBluetoothDevice>;
      procedure Connect(const aAddress: String);
      procedure Disconnect;
      function  State: TNeoBluetoothState;
      function  ConnectedDevice: TNeoBluetoothDevice;
      function  LastError: String;
      function  OnStateChanged(const aProc: TProc<TNeoBluetoothState>): INeoBluetooth;
      function  OnData(const aProc: TProc<TBytes>): INeoBluetooth;
      function  OnLine(const aProc: TProc<String>): INeoBluetooth;
      function  OnBondedChanged(const aProc: TProc): INeoBluetooth;
      procedure Write(const aData: TBytes);
      procedure WriteText(const aText: String);
      procedure Start;
      procedure Stop;
      function  IsRunning: Boolean;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.Bluetooth.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Bluetooth.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.Bluetooth.Windows,
   {$ENDIF}
   System.Classes,
   NeoUI.Logs;

function BtStateToStr(const aState: TNeoBluetoothState): String;
begin
case aState of
   btsDisconnected: Result := 'Disconnected';
   btsConnecting:   Result := 'Connecting';
   btsConnected:    Result := 'Connected';
   btsError:        Result := 'Error';
else
   Result := 'Unknown';
end;
end;

{ TNeoBluetooth }

constructor TNeoBluetooth.Create;
begin
inherited Create;
FState := btsDisconnected;
FillChar(FConnectedDevice, SizeOf(FConnectedDevice), 0);
end;

destructor TNeoBluetooth.Destroy;
begin
Stop;
inherited;
end;

procedure TNeoBluetooth.CheckProvider;
begin
if FProvider <> nil then
   Exit;
{$IFDEF ANDROID}
FProvider := TNeoAndroidBluetoothProvider.Create(Self);
{$ENDIF}
{$IFDEF IOS}
FProvider := TNeoiOSBluetoothProvider.Create(Self);
{$ENDIF}
{$IFDEF MSWINDOWS}
FProvider := TNeoWindowsBluetoothProvider.Create(Self);
{$ENDIF}
end;

procedure TNeoBluetooth.SetState(const aState: TNeoBluetoothState; const aError: String);
begin
FState := aState;
if aError <> '' then
   FLastError := aError
else if aState <> btsError then
   FLastError := '';
if aError <> '' then
   ISLog.LogD.Log(Format('[BT] State=%s err=%s', [BtStateToStr(aState), aError]))
else
   ISLog.LogD.Log(Format('[BT] State=%s', [BtStateToStr(aState)]));
if Assigned(FOnStateChanged) then
   FOnStateChanged(FState);
end;

procedure TNeoBluetooth.AppendLines(const aText: String);
var
   LAll  : String;
   LParts: TArray<String>;
   I     : Integer;
   LLine : String;
   LEnds : Boolean;
begin
if aText = '' then
   Exit;
LAll := FLineBuf + aText;
LAll := StringReplace(LAll, #13#10, #10, [rfReplaceAll]);
LAll := StringReplace(LAll, #13, #10, [rfReplaceAll]);
LEnds := (Length(LAll) > 0) and (LAll[Length(LAll)] = #10);
LParts := LAll.Split([#10]);
if not LEnds then
   begin
   if Length(LParts) > 0 then
      begin
      FLineBuf := LParts[High(LParts)];
      SetLength(LParts, Length(LParts) - 1);
      end
   else
      FLineBuf := '';
   end
else
   FLineBuf := '';
if not Assigned(FOnLine) then
   begin
   ISLog.LogD.Log('[BT] AppendLines: OnLine nil — linhas descartadas');
   Exit;
   end;
for I := 0 to High(LParts) do
   begin
   LLine := Trim(LParts[I]);
   if LLine <> '' then
      begin
      ISLog.LogD.Log('[BT] Line: ' + LLine);
      FOnLine(LLine);
      end;
   end;
end;

procedure TNeoBluetooth.DoStateChanged(const aState: TNeoBluetoothState; const aError: String;
   const aDevice: TNeoBluetoothDevice);
begin
TThread.Queue(nil,
   procedure
   begin
   if aState = btsConnected then
      FConnectedDevice := aDevice
   else if aState in [btsDisconnected, btsError] then
      FillChar(FConnectedDevice, SizeOf(FConnectedDevice), 0);
   SetState(aState, aError);
   end);
end;

procedure TNeoBluetooth.DoDataReceived(const aData: TBytes);
var
   LCopy : TBytes;
   LText : String;
   LPreview : String;
begin
if Length(aData) = 0 then
   Exit;
LCopy := Copy(aData);
LPreview := TEncoding.ASCII.GetString(LCopy);
if Length(LPreview) > 120 then
   LPreview := Copy(LPreview, 1, 120) + '…';
LPreview := StringReplace(LPreview, #13, '\r', [rfReplaceAll]);
LPreview := StringReplace(LPreview, #10, '\n', [rfReplaceAll]);
ISLog.LogD.Log(Format('[BT] DataReceived %d bytes: %s', [Length(LCopy), LPreview]));
TThread.Queue(nil,
   procedure
   begin
   if Assigned(FOnData) then
      FOnData(LCopy);
   if Assigned(FOnLine) then
      begin
      LText := TEncoding.ASCII.GetString(LCopy);
      AppendLines(LText);
      end
   else
      ISLog.LogD.Log('[BT] DataReceived: OnLine nil (chunk sem parser)');
   end);
end;

function TNeoBluetooth.RequestPermissions: INeoBluetooth;
begin
CheckProvider;
if FProvider <> nil then
   FProvider.RequestPermissions;
Result := Self;
end;

function TNeoBluetooth.IsAvailable: Boolean;
begin
CheckProvider;
Result := (FProvider <> nil) and FProvider.IsAvailable;
end;

function TNeoBluetooth.IsEnabled: Boolean;
begin
CheckProvider;
Result := (FProvider <> nil) and FProvider.IsEnabled;
end;

function TNeoBluetooth.GetBondedDevices: TArray<TNeoBluetoothDevice>;
begin
CheckProvider;
if FProvider = nil then
   SetLength(Result, 0)
else
   Result := FProvider.GetBondedDevices;
end;

procedure TNeoBluetooth.Connect(const aAddress: String);
begin
ISLog.LogD.Log('[BT] Connect request addr=' + aAddress);
CheckProvider;
if FProvider = nil then
   begin
   SetState(btsError, 'Bluetooth não disponível nesta plataforma.');
   Exit;
   end;
if Trim(aAddress) = '' then
   begin
   SetState(btsError, 'Endereço Bluetooth vazio.');
   Exit;
   end;
SetState(btsConnecting);
FProvider.Connect(aAddress);
end;

procedure TNeoBluetooth.Disconnect;
begin
ISLog.LogD.Log('[BT] Disconnect');
if FProvider <> nil then
   FProvider.Disconnect;
FLineBuf := '';
SetState(btsDisconnected);
end;

function TNeoBluetooth.State: TNeoBluetoothState;
begin
Result := FState;
end;

function TNeoBluetooth.ConnectedDevice: TNeoBluetoothDevice;
begin
Result := FConnectedDevice;
end;

function TNeoBluetooth.LastError: String;
begin
Result := FLastError;
end;

function TNeoBluetooth.OnStateChanged(const aProc: TProc<TNeoBluetoothState>): INeoBluetooth;
begin
FOnStateChanged := aProc;
Result := Self;
end;

function TNeoBluetooth.OnData(const aProc: TProc<TBytes>): INeoBluetooth;
begin
FOnData := aProc;
Result := Self;
end;

function TNeoBluetooth.OnLine(const aProc: TProc<String>): INeoBluetooth;
begin
FOnLine := aProc;
Result := Self;
end;

function TNeoBluetooth.OnBondedChanged(const aProc: TProc): INeoBluetooth;
begin
FOnBondedChanged := aProc;
Result := Self;
end;

procedure TNeoBluetooth.DoBondedChanged;
begin
TThread.Queue(nil,
   procedure
   begin
   ISLog.LogD.Log('[BT] Bonded/ACL changed');
   if Assigned(FOnBondedChanged) then
      FOnBondedChanged();
   end);
end;

procedure TNeoBluetooth.Write(const aData: TBytes);
begin
if FProvider <> nil then
   FProvider.Write(aData);
end;

procedure TNeoBluetooth.WriteText(const aText: String);
begin
Write(TEncoding.UTF8.GetBytes(aText));
end;

procedure TNeoBluetooth.Start;
begin
if FIsRunning then
   begin
   ISLog.LogD.Log('[BT] Start ignored (already running)');
   Exit;
   end;
ISLog.LogD.Log(Format('[BT] Start available=%s enabled=%s',
   [BoolToStr(IsAvailable, True), BoolToStr(IsEnabled, True)]));
CheckProvider;
if FProvider <> nil then
   FProvider.Start;
FIsRunning := True;
end;

procedure TNeoBluetooth.Stop;
begin
if not FIsRunning then
   Exit;
ISLog.LogD.Log('[BT] Stop');
Disconnect;
if FProvider <> nil then
   FProvider.Stop;
FIsRunning := False;
end;

function TNeoBluetooth.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

end.
