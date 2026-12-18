unit NeoUI.Power.Provider;

interface

uses
   NeoUI.Interfaces;

type
   INeoPowerProvider = interface
      ['{B3C4D5E6-F7A8-4B9C-0D1E-2F3A4B5C6D7E}']
      procedure Start;
      procedure Stop;
      function  QueryPower: TNeoPowerInfo;
   end;

implementation

end.
