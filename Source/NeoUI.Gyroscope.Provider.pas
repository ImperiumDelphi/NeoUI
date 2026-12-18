unit NeoUI.Gyroscope.Provider;

interface

uses
   NeoUI.Interfaces;

type
   INeoGyroscopeProvider = interface
      ['{C2D3E4F5-B6C7-D8E9-F0A1-123456789ABC}']
      procedure Start;
      procedure Stop;
   end;

implementation

end.
