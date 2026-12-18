unit NeoUI.Display.Windows;

interface

{$IFDEF MSWINDOWS}
uses
   System.SysUtils,
   System.Classes,
   FMX.Platform,
   NeoUI.Display.Provider;

type
   TNeoWindowsDisplayProvider = class(TInterfacedObject, INeoDisplayProvider)
   private
      [Weak] FOwner : TObject;
      FHooked       : Boolean;
      FScreenOn     : Boolean;
      function HandleAppEvent(AAppEvent: TApplicationEvent; AContext: TObject): Boolean;
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
      function  QueryIsScreenOn: Boolean;
   end;
{$ENDIF}

implementation

{$IFDEF MSWINDOWS}
uses
   NeoUI.Display;

type
   THackDisplay = class(TNeoDisplay);

{ TNeoWindowsDisplayProvider }

constructor TNeoWindowsDisplayProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner    := aOwner;
FHooked   := False;
FScreenOn := True;
end;

destructor TNeoWindowsDisplayProvider.Destroy;
begin
Stop;
inherited;
end;

function TNeoWindowsDisplayProvider.HandleAppEvent(AAppEvent: TApplicationEvent; AContext: TObject): Boolean;
begin
Result := False;
case AAppEvent of
   TApplicationEvent.BecameActive,
   TApplicationEvent.WillBecomeForeground:
      begin
      FScreenOn := True;
      if FOwner <> nil then
         THackDisplay(FOwner).DoDisplayChanged;
      end;
   TApplicationEvent.EnteredBackground,
   TApplicationEvent.WillBecomeInactive:
      begin
      FScreenOn := False;
      if FOwner <> nil then
         THackDisplay(FOwner).DoDisplayChanged;
      end;
end;
end;

function TNeoWindowsDisplayProvider.QueryIsScreenOn: Boolean;
begin
Result := FScreenOn;
end;

procedure TNeoWindowsDisplayProvider.Start;
var
   LSvc : IFMXApplicationEventService;
begin
if FHooked then Exit;
FScreenOn := True;
if TPlatformServices.Current.SupportsPlatformService(IFMXApplicationEventService, LSvc) then
   begin
   LSvc.SetApplicationEventHandler(HandleAppEvent);
   FHooked := True;
   end;
end;

procedure TNeoWindowsDisplayProvider.Stop;
begin
FHooked := False;
end;

{$ENDIF}

end.