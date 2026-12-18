unit NeoUI.KineticProvider;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Math,
   NeoUI.Interfaces;

type
   TNeoKineticProvider = class(TInterfacedObject, INeoKineticProvider)
   private
      FInterval       : Integer;
      FCurrentCoord   : TNeoMapCoordinate;
      FOnPosition     : TProc<TNeoMapCoordinate>;
      FIsRunning      : Boolean;
      FLastTick       : TDateTime;
      FCurrentSpeed   : Double; // m/s
      FCurrentBearing : Double;
      FTimer          : TThread;
      procedure DoCalculate;
      procedure StartInternalListeners;
   public
      constructor Create;
      destructor  Destroy; override;

      { INeoKineticProvider }
      function Initial(const aCoord: TNeoMapCoordinate): INeoKineticProvider;
      function Interval(const aMS: Integer): INeoKineticProvider;
      function OnPosition(const aProc: TProc<TNeoMapCoordinate>): INeoKineticProvider;
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
   end;

implementation

uses
   NeoUI.Hardware;

{ TNeoKineticProvider }

constructor TNeoKineticProvider.Create;
begin
inherited Create;
FInterval     := 16; // ~60 FPS para scroll flu�do
FCurrentSpeed := 0;
FIsRunning    := False;
end;

destructor TNeoKineticProvider.Destroy;
begin
Stop;
inherited;
end;

function TNeoKineticProvider.Initial(const aCoord: TNeoMapCoordinate): INeoKineticProvider;
begin
FCurrentCoord := aCoord;
Result        := Self;
end;

function TNeoKineticProvider.Interval(const aMS: Integer): INeoKineticProvider;
begin
FInterval := aMS;
Result    := Self;
end;

function TNeoKineticProvider.OnPosition(const aProc: TProc<TNeoMapCoordinate>): INeoKineticProvider;
begin
FOnPosition := aProc;
Result := Self;
end;

function TNeoKineticProvider.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

procedure TNeoKineticProvider.StartInternalListeners;
begin
// Sincroniza com a bssola em tempo real
Hardware.Magnetometer
   .OnChanged(procedure(aData: TNeoMagnetometerData)
      begin
      if FIsRunning then
         FCurrentBearing := aData.Heading;
      end)
   .Start;
// Sincroniza com o GPS para pegar a velocidade base
Hardware.Location
   .OnLocationChanged(procedure(aData: TNeoLocationData)
      begin
      if FIsRunning then
         begin
         FCurrentCoord := aData.Coordinate; // Sincroniza posio real
         FCurrentSpeed := aData.Speed;      // Sincroniza velocidade real
         // Se o GPS der o Bearing, usamos ele como backup da bssola
         if aData.Bearing > 0 then
            FCurrentBearing := aData.Bearing;
         end;
      end)
   .Start;
end;

procedure TNeoKineticProvider.DoCalculate;
var
   LDeltaSec : Double;
   LDist     : Double;
   LR_Earth  : Double;
   LNow      : TDateTime;
begin
LNow := Now;
if FLastTick = 0 then
   begin
   FLastTick := LNow;
   Exit;
   end;
LDeltaSec := (LNow - FLastTick) * 24 * 60 * 60;
FLastTick := LNow;
if LDeltaSec     <= 0   then Exit;
if FCurrentSpeed <= 0.1 then Exit; // Parado ou muito lento
LR_Earth := 6378137;
LDist    := FCurrentSpeed * LDeltaSec;
// C�lculo Geod�sico
FCurrentCoord.Latitude  := FCurrentCoord.Latitude  + (LDist * Cos(DegToRad(FCurrentBearing))) / LR_Earth * (180 / Pi);
FCurrentCoord.Longitude := FCurrentCoord.Longitude + (LDist * Sin(DegToRad(FCurrentBearing))) / (LR_Earth * Cos(DegToRad(FCurrentCoord.Latitude))) * (180 / Pi);
if Assigned(FOnPosition) then
   TThread.Queue(nil,
      procedure
      begin
      if FIsRunning then FOnPosition(FCurrentCoord);
      end);
end;

procedure TNeoKineticProvider.Start;
begin
if FIsRunning then Exit;
FIsRunning := True;
FLastTick  := 0;
StartInternalListeners;
FTimer := TThread.CreateAnonymousThread(
   procedure
   begin
   while FIsRunning do
      begin
      TThread.Sleep(FInterval);
      if not FIsRunning then Break;
         DoCalculate;
      end;
   end);
FTimer.FreeOnTerminate := True;
FTimer.Start;
end;

procedure TNeoKineticProvider.Stop;
begin
FIsRunning := False;
end;

end.
