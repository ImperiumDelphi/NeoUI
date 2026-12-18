unit NeoUI.Location.Provider;

interface

uses
   NeoUI.Interfaces;

type
   INeoLocationProvider = interface
      ['{D4E5F6A7-B8C9-4D0E-1F2A-3B4C5D6E7F8A}']
      procedure Setup(const aPriority: TNeoLocationPriority; const aInterval: Integer; const aDistance: Single; const aContext: TNeoLocationContext);
      procedure Start;
      procedure Stop;
      procedure RequestPermissions;
      function  IsRunning: Boolean;
   end;

implementation

end.
