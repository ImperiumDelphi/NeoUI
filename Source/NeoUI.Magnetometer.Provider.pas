unit NeoUI.Magnetometer.Provider;

interface

uses
   NeoUI.Interfaces;

type
   INeoMagnetometerProvider = interface
      ['{B01A9400-988F-4B80-9ED9-F00676452A63}']
      procedure Start;
      procedure Stop;
   end;

implementation

end.
