unit NeoUI.Accelerometer;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Accelerometer.Provider;

type
   TNeoAccelerometer = class(TInterfacedObject, INeoAccelerometer)
   private
      FProvider  : INeoAccelerometerProvider;
      FOnChanged : TProc<TNeoAccelerometerData>;
      FIsRunning : Boolean;
      FRate      : TNeoSensorRate;
      procedure CheckProvider;
   protected
      procedure DoChanged(const aData: TNeoAccelerometerData);
   public
      constructor Create;
      destructor  Destroy; override;
      
      { INeoAccelerometer }
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  OnChanged(const aProc: TProc<TNeoAccelerometerData>): INeoAccelerometer;
      function  RateNormal : INeoAccelerometer;
      function  RateUI : INeoAccelerometer;
      function  RateGame : INeoAccelerometer;
      function  RateFastest : INeoAccelerometer;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.Accelerometer.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Accelerometer.iOS,
   {$ENDIF}
   System.Types;

{ TNeoAccelerometer }

constructor TNeoAccelerometer.Create;
begin
inherited Create;
FIsRunning := False;
FRate      := srUI;
end;

destructor TNeoAccelerometer.Destroy;
begin
Stop;
inherited;
end;

procedure TNeoAccelerometer.CheckProvider;
begin
if FProvider = nil then
   begin
   {$IFDEF ANDROID}
   FProvider := TNeoAndroidAccelerometerProvider.Create(Self);
   {$ENDIF}
   {$IFDEF IOS}
   FProvider := TNeoiOSAccelerometerProvider.Create(Self);
   {$ENDIF}
   if FProvider <> nil then
      FProvider.SetRate(FRate);
   end;
end;

procedure TNeoAccelerometer.DoChanged(const aData: TNeoAccelerometerData);
begin
if Assigned(FOnChanged) then
   FOnChanged(aData);
end;

function TNeoAccelerometer.IsRunning: Boolean;
begin
Result := FIsRunning;
end;

function TNeoAccelerometer.OnChanged(const aProc: TProc<TNeoAccelerometerData>): INeoAccelerometer;
begin
FOnChanged := aProc;
Result := Self;
end;

function TNeoAccelerometer.RateNormal: INeoAccelerometer;
begin
FRate := srNormal;
if FProvider <> nil then
   FProvider.SetRate(FRate);
Result := Self;
end;

function TNeoAccelerometer.RateUI: INeoAccelerometer;
begin
FRate := srUI;
if FProvider <> nil then
   FProvider.SetRate(FRate);
Result := Self;
end;

function TNeoAccelerometer.RateGame: INeoAccelerometer;
begin
FRate := srGame;
if FProvider <> nil then
   FProvider.SetRate(FRate);
Result := Self;
end;

function TNeoAccelerometer.RateFastest: INeoAccelerometer;
begin
FRate := srFastest;
if FProvider <> nil then
   FProvider.SetRate(FRate);
Result := Self;
end;

procedure TNeoAccelerometer.Start;
begin
if FIsRunning then Exit;
CheckProvider;
if FProvider <> nil then
   begin
   FProvider.Start;
   FIsRunning := True;
   end;
end;

procedure TNeoAccelerometer.Stop;
begin
if not FIsRunning then Exit;
if FProvider <> nil then
   begin
   FProvider.Stop;
   FIsRunning := False;
   end;
end;

end.
