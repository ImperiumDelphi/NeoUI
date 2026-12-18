unit NeoUI.Bluetooth.Windows;

interface

{$IFDEF MSWINDOWS}
uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Bluetooth.Provider;

type
   TNeoWindowsBluetoothProvider = class(TInterfacedObject, INeoBluetoothProvider)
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

{$IFDEF MSWINDOWS}
uses
   NeoUI.Bluetooth;

type
   THackBluetooth = class(TNeoBluetooth);

{ TNeoWindowsBluetoothProvider }

constructor TNeoWindowsBluetoothProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoWindowsBluetoothProvider.RequestPermissions;
begin
end;

function TNeoWindowsBluetoothProvider.IsAvailable: Boolean;
begin
Result := False;
end;

function TNeoWindowsBluetoothProvider.IsEnabled: Boolean;
begin
Result := False;
end;

function TNeoWindowsBluetoothProvider.GetBondedDevices: TArray<TNeoBluetoothDevice>;
begin
SetLength(Result, 0);
end;

procedure TNeoWindowsBluetoothProvider.Connect(const aAddress: String);
var
   LDev : TNeoBluetoothDevice;
begin
FillChar(LDev, SizeOf(LDev), 0);
if FOwner <> nil then
   THackBluetooth(FOwner).DoStateChanged(btsError,
      'Bluetooth Classic/SPP ainda não suportado no Windows neste provider.', LDev);
end;

procedure TNeoWindowsBluetoothProvider.Disconnect;
begin
end;

procedure TNeoWindowsBluetoothProvider.Write(const aData: TBytes);
begin
end;

procedure TNeoWindowsBluetoothProvider.Start;
begin
end;

procedure TNeoWindowsBluetoothProvider.Stop;
begin
end;

{$ENDIF}

end.
