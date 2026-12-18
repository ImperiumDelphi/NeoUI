unit NeoUI.Display.Provider;

interface

type
   INeoDisplayProvider = interface
      ['{C4D5E6F7-A8B9-4C0D-1E2F-3A4B5C6D7E8F}']
      procedure Start;
      procedure Stop;
      function  QueryIsScreenOn: Boolean;
   end;

implementation

end.
