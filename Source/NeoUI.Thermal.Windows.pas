unit NeoUI.Thermal.Windows;

interface

{$IFDEF MSWINDOWS}
uses
   System.SysUtils,
   NeoUI.Interfaces,
   NeoUI.Thermal.Provider;

type
   { Windows desktop não expõe thermal state móvel equivalente — stub estável. }
   TNeoWindowsThermalProvider = class(TInterfacedObject, INeoThermalProvider)
   private
      [Weak] FOwner : TObject;
   public
      constructor Create(aOwner: TObject);
      procedure Start;
      procedure Stop;
      function  QueryState: TNeoThermalState;
   end;
{$ENDIF}

implementation

{$IFDEF MSWINDOWS}

constructor TNeoWindowsThermalProvider.Create(aOwner: TObject);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoWindowsThermalProvider.Start;
begin
end;

procedure TNeoWindowsThermalProvider.Stop;
begin
end;

function TNeoWindowsThermalProvider.QueryState: TNeoThermalState;
begin
Result := tsNominal;
end;

{$ENDIF}

end.