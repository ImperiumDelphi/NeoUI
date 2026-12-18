unit NeoUI.Display;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Display.Provider;

type
   TNeoDisplay = class(TInterfacedObject, INeoDisplay)
   private
      FProvider    : INeoDisplayProvider;
      FOnScreenOn  : TProc;
      FOnScreenOff : TProc;
      FIsRunning   : Boolean;
      FIsScreenOn  : Boolean;
      FHasEmitted  : Boolean;
      procedure CheckProvider;
      procedure ApplyState(const aOn: Boolean; const aForceEmit: Boolean);
   public
      constructor Create;
      destructor  Destroy; override;
      procedure DoDisplayChanged;

      procedure Start;
      procedure Stop;
      function  IsRunning  : Boolean;
      function  IsScreenOn : Boolean;
      function  OnScreenOn (const aProc: TProc): INeoDisplay;
      function  OnScreenOff(const aProc: TProc): INeoDisplay;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.Display.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Display.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.Display.Windows,
   {$ENDIF}
   System.Types;

{ TNeoDisplay }

constructor TNeoDisplay.Create;
begin
inherited Create;
FIsRunning  := False;
FIsScreenOn := True;
FHasEmitted := False;
end;

destructor TNeoDisplay.Destroy;
begin
Stop;
inherited;
end;

procedure TNeoDisplay.CheckProvider;
begin
if FProvider <> nil then Exit;
{$IFDEF ANDROID}
FProvider := TNeoAndroidDisplayProvider.Create(Self);
{$ENDIF}
{$IFDEF IOS}
FProvider := TNeoiOSDisplayProvider.Create(Self);
{$ENDIF}
{$IFDEF MSWINDOWS}
FProvider := TNeoWindowsDisplayProvider.Create(Self);
{$ENDIF}
end;

procedure TNeoDisplay.ApplyState(const aOn: Boolean; const aForceEmit: Boolean);
begin
if (not aForceEmit) and FHasEmitted and (aOn = FIsScreenOn) then
   Exit;
FIsScreenOn := aOn;
FHasEmitted := True;
if FIsScreenOn then
   begin
   if Assigned(FOnScreenOn) then
      FOnScreenOn();
   end
else
   begin
   if Assigned(FOnScreenOff) then
      FOnScreenOff();
   end;
end;

procedure TNeoDisplay.DoDisplayChanged;
var
   LOn : Boolean;
begin
if FProvider = nil then Exit;
LOn := FProvider.QueryIsScreenOn;
TThread.Queue(nil,
   procedure
   begin
   ApplyState(LOn, False);
   end);
end;

function TNeoDisplay.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

function TNeoDisplay.IsScreenOn: Boolean;
begin
Result := FIsScreenOn;
end;

function TNeoDisplay.OnScreenOn(const aProc: TProc): INeoDisplay;
begin
FOnScreenOn := aProc;
Result := Self;
end;

function TNeoDisplay.OnScreenOff(const aProc: TProc): INeoDisplay;
begin
FOnScreenOff := aProc;
Result := Self;
end;

procedure TNeoDisplay.Start;
begin
if FIsRunning then Exit;
CheckProvider;
if FProvider = nil then
   begin
   FIsRunning := True;
   ApplyState(True, True);
   Exit;
   end;
FProvider.Start;
FIsRunning := True;
ApplyState(FProvider.QueryIsScreenOn, True);
end;

procedure TNeoDisplay.Stop;
begin
if not FIsRunning then Exit;
if FProvider <> nil then
   FProvider.Stop;
FIsRunning := False;
end;

end.
