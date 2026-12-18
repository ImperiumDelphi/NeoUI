unit NeoUI.Thermal.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.Thermal.Provider;

type
   TNeoiOSThermalProvider = class(TInterfacedObject, INeoThermalProvider)
   private
      [Weak] FOwner : TObject;
      FTimer        : TTimer;
      procedure OnPoll(Sender: TObject);
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
      function  QueryState: TNeoThermalState;
   end;
{$ENDIF}

implementation

{$IFDEF IOS}
uses
   iOSapi.Foundation,
   NeoUI.Thermal;

type
   THackThermal = class(TNeoThermal);

{ TNeoiOSThermalProvider }

constructor TNeoiOSThermalProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner := aOwner;
FTimer := TTimer.Create(nil);
FTimer.Enabled := False;
FTimer.Interval := 3000;
FTimer.OnTimer := OnPoll;
end;

destructor TNeoiOSThermalProvider.Destroy;
begin
Stop;
FreeAndNil(FTimer);
inherited;
end;

procedure TNeoiOSThermalProvider.OnPoll(Sender: TObject);
begin
if FOwner <> nil then
   THackThermal(FOwner).DoThermalChanged;
end;

function TNeoiOSThermalProvider.QueryState: TNeoThermalState;
var
   LInfo  : NSProcessInfo;
   LState : NSProcessInfoThermalState;
begin
Result := tsNominal;
try
   LInfo := TNSProcessInfo.Wrap(TNSProcessInfo.OCClass.processInfo);
   LState := LInfo.thermalState;
   case LState of
      NSProcessInfoThermalStateNominal:  Result := tsNominal;
      NSProcessInfoThermalStateFair:     Result := tsFair;
      NSProcessInfoThermalStateSerious:  Result := tsSerious;
      NSProcessInfoThermalStateCritical: Result := tsCritical;
   else
      Result := tsNominal;
   end;
except
   Result := tsNominal;
end;
end;

procedure TNeoiOSThermalProvider.Start;
begin
if FTimer <> nil then
   FTimer.Enabled := True;
end;

procedure TNeoiOSThermalProvider.Stop;
begin
if FTimer <> nil then
   FTimer.Enabled := False;
end;

{$ENDIF}

end.
