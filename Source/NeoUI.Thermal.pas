unit NeoUI.Thermal;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Thermal.Provider;

type
   TNeoThermal = class(TInterfacedObject, INeoThermal)
   private
      FProvider   : INeoThermalProvider;
      FOnChanged  : TProc<TNeoThermalState>;
      FIsRunning  : Boolean;
      FCurrent    : TNeoThermalState;
      FHasEmitted : Boolean;
      procedure CheckProvider;
      procedure ApplyState(const aState: TNeoThermalState; const aForceEmit: Boolean);
   public
      constructor Create;
      destructor  Destroy; override;
      procedure DoThermalChanged;

      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  Current   : TNeoThermalState;
      function  OnChanged(const aProc: TProc<TNeoThermalState>): INeoThermal;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.Thermal.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Thermal.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.Thermal.Windows,
   {$ENDIF}
   System.Types;

{ TNeoThermal }

constructor TNeoThermal.Create;
begin
inherited Create;
FCurrent    := tsNominal;
FIsRunning  := False;
FHasEmitted := False;
end;

destructor TNeoThermal.Destroy;
begin
Stop;
inherited;
end;

procedure TNeoThermal.CheckProvider;
begin
if FProvider <> nil then Exit;
{$IFDEF ANDROID}
FProvider := TNeoAndroidThermalProvider.Create(Self);
{$ENDIF}
{$IFDEF IOS}
FProvider := TNeoiOSThermalProvider.Create(Self);
{$ENDIF}
{$IFDEF MSWINDOWS}
FProvider := TNeoWindowsThermalProvider.Create(Self);
{$ENDIF}
end;

procedure TNeoThermal.ApplyState(const aState: TNeoThermalState; const aForceEmit: Boolean);
begin
if (not aForceEmit) and FHasEmitted and (aState = FCurrent) then
   Exit;
FCurrent := aState;
FHasEmitted := True;
if Assigned(FOnChanged) then
   FOnChanged(FCurrent);
end;

procedure TNeoThermal.DoThermalChanged;
var
   LState : TNeoThermalState;
begin
if FProvider = nil then Exit;
LState := FProvider.QueryState;
TThread.Queue(nil,
   procedure
   begin
   ApplyState(LState, False);
   end);
end;

function TNeoThermal.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

function TNeoThermal.Current: TNeoThermalState;
begin
Result := FCurrent;
end;

function TNeoThermal.OnChanged(const aProc: TProc<TNeoThermalState>): INeoThermal;
begin
FOnChanged := aProc;
Result := Self;
end;

procedure TNeoThermal.Start;
begin
if FIsRunning then Exit;
CheckProvider;
if FProvider = nil then
   begin
   FIsRunning := True;
   ApplyState(tsNominal, True);
   Exit;
   end;
FProvider.Start;
FIsRunning := True;
ApplyState(FProvider.QueryState, True);
end;

procedure TNeoThermal.Stop;
begin
if not FIsRunning then Exit;
if FProvider <> nil then
   FProvider.Stop;
FIsRunning := False;
end;

end.
