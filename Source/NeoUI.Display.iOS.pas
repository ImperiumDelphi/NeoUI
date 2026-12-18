unit NeoUI.Display.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   FMX.Platform,
   NeoUI.Display.Provider;

type
   TNeoiOSDisplayProvider = class(TInterfacedObject, INeoDisplayProvider)
   private
      [Weak] FOwner : TObject;
      FHooked       : Boolean;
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

{$IFDEF IOS}
uses
   iOSapi.UIKit,
   NeoUI.Display;

type
   THackDisplay = class(TNeoDisplay);

{ TNeoiOSDisplayProvider }

constructor TNeoiOSDisplayProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner  := aOwner;
FHooked := False;
end;

destructor TNeoiOSDisplayProvider.Destroy;
begin
Stop;
inherited;
end;

function TNeoiOSDisplayProvider.HandleAppEvent(AAppEvent: TApplicationEvent; AContext: TObject): Boolean;
begin
Result := False;
case AAppEvent of
   TApplicationEvent.BecameActive,
   TApplicationEvent.WillBecomeForeground,
   TApplicationEvent.EnteredBackground,
   TApplicationEvent.WillBecomeInactive,
   TApplicationEvent.FinishedLaunching:
      if FOwner <> nil then
         THackDisplay(FOwner).DoDisplayChanged;
end;
end;

function TNeoiOSDisplayProvider.QueryIsScreenOn: Boolean;
var
   LApp : UIApplication;
begin
Result := True;
try
   LApp := TUIApplication.Wrap(TUIApplication.OCClass.sharedApplication);
   Result := LApp.applicationState = UIApplicationStateActive;
except
   Result := True;
end;
end;

procedure TNeoiOSDisplayProvider.Start;
var
   LSvc : IFMXApplicationEventService;
begin
if FHooked then Exit;
if TPlatformServices.Current.SupportsPlatformService(IFMXApplicationEventService, LSvc) then
   begin
   LSvc.SetApplicationEventHandler(HandleAppEvent);
   FHooked := True;
   end;
end;

procedure TNeoiOSDisplayProvider.Stop;
begin
{ FMX não oferece API limpa para desregistrar — flag local basta. }
FHooked := False;
end;

{$ENDIF}

end.
