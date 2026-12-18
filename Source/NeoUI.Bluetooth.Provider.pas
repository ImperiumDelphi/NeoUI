unit NeoUI.Bluetooth.Provider;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces;

type
   INeoBluetoothProvider = interface
      ['{C8F5D3B2-0E69-4A1C-9F4B-2D7E6A0B3C81}']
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

implementation

end.
