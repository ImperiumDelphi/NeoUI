unit NeoUI.Thermal.Provider;

interface

uses
   NeoUI.Interfaces;

type
   INeoThermalProvider = interface
      ['{D5E6F7A8-B9C0-4D1E-2F3A-4B5C6D7E8F9A}']
      procedure Start;
      procedure Stop;
      function  QueryState: TNeoThermalState;
   end;

implementation

end.
