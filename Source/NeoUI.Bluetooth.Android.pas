unit NeoUI.Bluetooth.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   System.Generics.Collections,
   Androidapi.JNI.Bluetooth,
   Androidapi.JNIBridge,
   Androidapi.JNI.Embarcadero,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.JavaTypes,
   NeoUI.Interfaces,
   NeoUI.Bluetooth.Provider;

type
   TNeoAndroidBluetoothProvider = class;

   TNeoBtBondListener = class(TJavaLocal, JFMXBroadcastReceiverListener)
   private
      [Weak] FProvider : TNeoAndroidBluetoothProvider;
   public
      constructor Create(aProvider: TNeoAndroidBluetoothProvider);
      procedure onReceive(context: JContext; intent: JIntent); cdecl;
   end;

   TNeoAndroidBluetoothProvider = class(TInterfacedObject, INeoBluetoothProvider)
   private
      [Weak] FOwner     : TObject;
      FSocket           : JBluetoothSocket;
      FStopRead         : Boolean;
      FReadThread       : TThread;
      FConnectedAddress : String;
      FConnectedName    : String;
      FLock             : TObject;
      FBondListener     : TNeoBtBondListener;
      FBondReceiver     : JBroadcastReceiver;
      procedure CloseSocket;
      procedure StartReadLoop;
      procedure RegisterBondWatch;
      procedure UnregisterBondWatch;
      function  GetAdapter: JBluetoothAdapter;
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      procedure NotifyBondedChanged;
      procedure RequestPermissions;
      function  IsAvailable: Boolean;
      function  IsEnabled: Boolean;
      function  GetBondedDevices: TArray<TNeoBluetoothDevice>;
      procedure Connect(const aAddress: String);
      procedure Disconnect;
      procedure Write(const aData: TBytes);
      procedure Start;
      procedure Stop;
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}
uses
   Androidapi.Helpers,
   System.Permissions,
   System.Types,
   NeoUI.Bluetooth,
   NeoUI.Logs;

type
   THackBluetooth = class(TNeoBluetooth);

const
   SPP_UUID = '00001101-0000-1000-8000-00805F9B34FB';
   ACT_BOND = 'android.bluetooth.device.action.BOND_STATE_CHANGED';
   ACT_ACL  = 'android.bluetooth.device.action.ACL_CONNECTED';

{ TNeoBtBondListener }

constructor TNeoBtBondListener.Create(aProvider: TNeoAndroidBluetoothProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TNeoBtBondListener.onReceive(context: JContext; intent: JIntent);
var
   LAction : String;
begin
if intent = nil then
   Exit;
LAction := JStringToString(intent.getAction);
ISLog.LogD.Log('[BT.Android] broadcast ' + LAction);
if Assigned(FProvider) then
   FProvider.NotifyBondedChanged;
end;

{ TNeoAndroidBluetoothProvider }

constructor TNeoAndroidBluetoothProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner := aOwner;
FStopRead := True;
FLock := TObject.Create;
RegisterBondWatch;
end;

destructor TNeoAndroidBluetoothProvider.Destroy;
begin
UnregisterBondWatch;
Stop;
FreeAndNil(FLock);
inherited;
end;

procedure TNeoAndroidBluetoothProvider.NotifyBondedChanged;
begin
if FOwner <> nil then
   THackBluetooth(FOwner).DoBondedChanged;
end;

procedure TNeoAndroidBluetoothProvider.RegisterBondWatch;
var
   LFilter : JIntentFilter;
begin
if FBondReceiver <> nil then
   Exit;
try
   FBondListener := TNeoBtBondListener.Create(Self);
   FBondReceiver := TJFMXBroadcastReceiver.JavaClass.init(FBondListener);
   LFilter := TJIntentFilter.JavaClass.init;
   LFilter.addAction(StringToJString(ACT_BOND));
   LFilter.addAction(StringToJString(ACT_ACL));
   TAndroidHelper.Context.registerReceiver(FBondReceiver, LFilter);
   ISLog.LogD.Log('[BT.Android] Bond/ACL receiver registered');
except
   on E: Exception do
      ISLog.LogD.Log('[BT.Android] Bond receiver fail: ' + E.Message);
end;
end;

procedure TNeoAndroidBluetoothProvider.UnregisterBondWatch;
begin
if FBondReceiver = nil then
   Exit;
try
   TAndroidHelper.Context.unregisterReceiver(FBondReceiver);
except
end;
FBondReceiver := nil;
FBondListener := nil;
end;

function TNeoAndroidBluetoothProvider.GetAdapter: JBluetoothAdapter;
begin
Result := TJBluetoothAdapter.JavaClass.getDefaultAdapter;
end;

procedure TNeoAndroidBluetoothProvider.RequestPermissions;
var
   LPerms : TArray<String>;
begin
if TOSVersion.Major >= 12 then
   LPerms := [
      'android.permission.BLUETOOTH_CONNECT',
      'android.permission.BLUETOOTH_SCAN']
else
   LPerms := [
      'android.permission.BLUETOOTH',
      'android.permission.BLUETOOTH_ADMIN',
      'android.permission.ACCESS_FINE_LOCATION'];
PermissionsService.RequestPermissions(LPerms,
   procedure(const APermissions: TClassicStringDynArray;
      const AGrantResults: TClassicPermissionStatusDynArray)
   begin
   end);
end;

function TNeoAndroidBluetoothProvider.IsAvailable: Boolean;
begin
Result := GetAdapter <> nil;
end;

function TNeoAndroidBluetoothProvider.IsEnabled: Boolean;
var
   LAdapter : JBluetoothAdapter;
begin
LAdapter := GetAdapter;
Result := Assigned(LAdapter) and LAdapter.isEnabled;
end;

function TNeoAndroidBluetoothProvider.GetBondedDevices: TArray<TNeoBluetoothDevice>;
var
   LAdapter : JBluetoothAdapter;
   LSet     : JSet;
   LIt      : JIterator;
   LDev     : JBluetoothDevice;
   LList    : TList<TNeoBluetoothDevice>;
   LItem    : TNeoBluetoothDevice;
   LName    : JString;
begin
SetLength(Result, 0);
LAdapter := GetAdapter;
if (LAdapter = nil) or (not LAdapter.isEnabled) then
   Exit;
LSet := LAdapter.getBondedDevices;
if LSet = nil then
   Exit;
LList := TList<TNeoBluetoothDevice>.Create;
try
   LIt := LSet.iterator;
   while LIt.hasNext do
      begin
      LDev := TJBluetoothDevice.Wrap((LIt.next as ILocalObject).GetObjectID);
      if LDev = nil then
         Continue;
      FillChar(LItem, SizeOf(LItem), 0);
      LItem.Address := JStringToString(LDev.getAddress);
      LName := LDev.getName;
      if LName <> nil then
         LItem.Name := JStringToString(LName)
      else
         LItem.Name := LItem.Address;
      LItem.Bonded := True;
      LList.Add(LItem);
      end;
   Result := LList.ToArray;
finally
   LList.Free;
end;
end;

procedure TNeoAndroidBluetoothProvider.CloseSocket;
var
   LSock : JBluetoothSocket;
begin
TMonitor.Enter(FLock);
try
   FStopRead := True;
   LSock := FSocket;
   FSocket := nil;
finally
   TMonitor.Exit(FLock);
end;
FReadThread := nil;
if LSock <> nil then
   try
      LSock.close;
   except
   end;
FConnectedAddress := '';
FConnectedName := '';
end;

procedure TNeoAndroidBluetoothProvider.StartReadLoop;
var
   LOwner : TObject;
   LSock  : JBluetoothSocket;
begin
TMonitor.Enter(FLock);
try
   LSock := FSocket;
finally
   TMonitor.Exit(FLock);
end;
if LSock = nil then
   Exit;
FStopRead := False;
LOwner := FOwner;
ISLog.LogD.Log('[BT.Android] StartReadLoop');
FReadThread := TThread.CreateAnonymousThread(
   procedure
   var
      LIn    : JInputStream;
      LBuf   : TJavaArray<Byte>;
      LN     : Integer;
      LBytes : TBytes;
      I      : Integer;
      LDev   : TNeoBluetoothDevice;
      LTotal : Integer;
   begin
   LTotal := 0;
   try
      LIn := LSock.getInputStream;
      if LIn = nil then
         begin
         ISLog.LogD.Log('[BT.Android] InputStream nil');
         Exit;
         end;
      LBuf := TJavaArray<Byte>.Create(1024);
      try
         while (not FStopRead) and (not TThread.CheckTerminated) do
            begin
            try
               LN := LIn.read(LBuf);
            except
               on E: Exception do
                  begin
                  ISLog.LogD.Log('[BT.Android] read exception: ' + E.Message);
                  Break;
                  end;
            end;
            if LN < 0 then
               begin
               ISLog.LogD.Log('[BT.Android] read EOF (n<0)');
               Break;
               end;
            if LN = 0 then
               begin
               Sleep(10);
               Continue;
               end;
            Inc(LTotal, LN);
            ISLog.LogD.Log(Format('[BT.Android] read %d bytes (total=%d)', [LN, LTotal]));
            SetLength(LBytes, LN);
            for I := 0 to LN - 1 do
               LBytes[I] := Byte(LBuf[I]);
            if LOwner <> nil then
               THackBluetooth(LOwner).DoDataReceived(LBytes);
            end;
      finally
         LBuf.Free;
      end;
   except
      on E: Exception do
         ISLog.LogD.Log('[BT.Android] read loop fatal: ' + E.Message);
   end;
   ISLog.LogD.Log(Format('[BT.Android] read loop end stop=%s total=%d',
      [BoolToStr(FStopRead, True), LTotal]));
   if (not FStopRead) and (LOwner <> nil) then
      begin
      FillChar(LDev, SizeOf(LDev), 0);
      THackBluetooth(LOwner).DoStateChanged(btsDisconnected, 'Conexão Bluetooth encerrada.', LDev);
      end;
   end);
FReadThread.FreeOnTerminate := True;
FReadThread.Start;
end;

procedure TNeoAndroidBluetoothProvider.Connect(const aAddress: String);
var
   LOwner : TObject;
begin
LOwner := FOwner;
ISLog.LogD.Log('[BT.Android] Connect thread start addr=' + aAddress);
TThread.CreateAnonymousThread(
   procedure
   var
      LAdapter : JBluetoothAdapter;
      LDev     : JBluetoothDevice;
      LUuid    : JUUID;
      LSock    : JBluetoothSocket;
      LInfo    : TNeoBluetoothDevice;
      LName    : JString;
      LErr     : String;
   begin
   LErr := '';
   FillChar(LInfo, SizeOf(LInfo), 0);
   try
      CloseSocket;
      LAdapter := GetAdapter;
      if LAdapter = nil then
         raise Exception.Create('Adaptador Bluetooth indisponível.');
      if not LAdapter.isEnabled then
         raise Exception.Create('Bluetooth desligado.');
      ISLog.LogD.Log('[BT.Android] getRemoteDevice ' + aAddress);
      LDev := LAdapter.getRemoteDevice(StringToJString(aAddress));
      if LDev = nil then
         raise Exception.Create('Dispositivo Bluetooth não encontrado: ' + aAddress);
      LUuid := TJUUID.JavaClass.fromString(StringToJString(SPP_UUID));
      LSock := nil;
      try
         ISLog.LogD.Log('[BT.Android] createRfcommSocket (secure) UUID=' + SPP_UUID);
         LSock := LDev.createRfcommSocketToServiceRecord(LUuid);
         LSock.connect;
         ISLog.LogD.Log('[BT.Android] secure connect OK');
      except
         on E: Exception do
            begin
            ISLog.LogD.Log('[BT.Android] secure connect fail: ' + E.Message + ' — trying insecure');
            try
               if LSock <> nil then
                  LSock.close;
            except
            end;
            LSock := LDev.createInsecureRfcommSocketToServiceRecord(LUuid);
            LSock.connect;
            ISLog.LogD.Log('[BT.Android] insecure connect OK');
            end;
         end;
      TMonitor.Enter(FLock);
      try
         FSocket := LSock;
      finally
         TMonitor.Exit(FLock);
      end;
      FConnectedAddress := JStringToString(LDev.getAddress);
      LName := LDev.getName;
      if LName <> nil then
         FConnectedName := JStringToString(LName)
      else
         FConnectedName := FConnectedAddress;
      LInfo.Address := FConnectedAddress;
      LInfo.Name := FConnectedName;
      LInfo.Bonded := True;
      ISLog.LogD.Log(Format('[BT.Android] connected name=%s addr=%s',
         [FConnectedName, FConnectedAddress]));
      StartReadLoop;
      if LOwner <> nil then
         THackBluetooth(LOwner).DoStateChanged(btsConnected, '', LInfo);
   except
      on E: Exception do
         begin
         CloseSocket;
         LErr := E.Message;
         ISLog.LogD.Log('[BT.Android] Connect FAILED: ' + LErr);
         if LOwner <> nil then
            THackBluetooth(LOwner).DoStateChanged(btsError, LErr, LInfo);
         end;
      end;
   end).Start;
end;

procedure TNeoAndroidBluetoothProvider.Disconnect;
var
   LDev : TNeoBluetoothDevice;
begin
CloseSocket;
FillChar(LDev, SizeOf(LDev), 0);
if FOwner <> nil then
   THackBluetooth(FOwner).DoStateChanged(btsDisconnected, '', LDev);
end;

procedure TNeoAndroidBluetoothProvider.Write(const aData: TBytes);
var
   LSock : JBluetoothSocket;
   LOut  : JOutputStream;
   LBuf  : TJavaArray<Byte>;
   I     : Integer;
begin
if Length(aData) = 0 then
   Exit;
TMonitor.Enter(FLock);
try
   LSock := FSocket;
finally
   TMonitor.Exit(FLock);
end;
if LSock = nil then
   Exit;
LOut := LSock.getOutputStream;
LBuf := TJavaArray<Byte>.Create(Length(aData));
try
   for I := 0 to High(aData) do
      LBuf[I] := aData[I];
   LOut.write(LBuf);
   LOut.flush;
finally
   LBuf.Free;
end;
end;

procedure TNeoAndroidBluetoothProvider.Start;
begin
end;

procedure TNeoAndroidBluetoothProvider.Stop;
begin
CloseSocket;
end;

{$ENDIF}

end.
