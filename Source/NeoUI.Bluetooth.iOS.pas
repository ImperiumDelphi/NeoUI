unit NeoUI.Bluetooth.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Bluetooth.Provider;

type
   TNeoiOSBluetoothProvider = class(TInterfacedObject, INeoBluetoothProvider)
   private
      [Weak] FOwner : TObject;
   public
      constructor Create(aOwner: TObject);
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

{$IFDEF IOS}
uses
   NeoUI.Bluetooth;

type
   THackBluetooth = class(TNeoBluetooth);

{ TNeoiOSBluetoothProvider }

constructor TNeoiOSBluetoothProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoiOSBluetoothProvider.RequestPermissions;
begin
end;

function TNeoiOSBluetoothProvider.IsAvailable: Boolean;
begin
Result := False;
end;

function TNeoiOSBluetoothProvider.IsEnabled: Boolean;
begin
Result := False;
end;

function TNeoiOSBluetoothProvider.GetBondedDevices: TArray<TNeoBluetoothDevice>;
begin
SetLength(Result, 0);
end;

procedure TNeoiOSBluetoothProvider.Connect(const aAddress: String);
var
   LDev : TNeoBluetoothDevice;
begin
FillChar(LDev, SizeOf(LDev), 0);
if FOwner <> nil then
   THackBluetooth(FOwner).DoStateChanged(btsError,
      'Bluetooth Classic/SPP ainda não suportado no iOS neste provider.', LDev);
end;

procedure TNeoiOSBluetoothProvider.Disconnect;
begin
end;

procedure TNeoiOSBluetoothProvider.Write(const aData: TBytes);
begin
end;

procedure TNeoiOSBluetoothProvider.Start;
begin
end;

procedure TNeoiOSBluetoothProvider.Stop;
begin
end;

{$ENDIF}

end.
