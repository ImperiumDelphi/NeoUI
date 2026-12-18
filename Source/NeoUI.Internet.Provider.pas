unit NeoUI.Internet.Provider;

interface

uses
   NeoUI.Interfaces;

type
   INeoInternetProvider = interface
      ['{E1F2A3B4-C5D6-4E7F-8A9B-0C1D2E3F4A5B}']
      procedure Start;
      procedure Stop;
      function  QueryIsOnline       : Boolean;
      function  QueryConnectionKind: TNeoConnectionKind;
   end;

implementation

end.
