unit NeoUI.Magnetometer;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Magnetometer.Provider;

type
   TNeoMagnetometer = class(TInterfacedObject, INeoMagnetometer)
   private
      FProvider : INeoMagnetometerProvider;
      FOnChanged : TProc<TNeoMagnetometerData>;
      FIsRunning : Boolean;
      procedure CheckProvider;
   protected
      procedure DoChanged(const aData: TNeoMagnetometerData);
   public
      constructor Create;
      destructor  Destroy; override;
      
      { INeoMagnetometer }
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  OnChanged(const aProc: TProc<TNeoMagnetometerData>): INeoMagnetometer;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.Magnetometer.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Magnetometer.iOS,
   {$ENDIF}
   System.Types;

{ TNeoMagnetometer }

constructor TNeoMagnetometer.Create;
begin
   inherited Create;
   FIsRunning := False;
end;

destructor TNeoMagnetometer.Destroy;
begin
   Stop;
   inherited;
end;

procedure TNeoMagnetometer.CheckProvider;
begin
   if FProvider = nil then
   begin
      {$IFDEF ANDROID}
      FProvider := TNeoAndroidMagnetometerProvider.Create(Self);
      {$ENDIF}
      {$IFDEF IOS}
      FProvider := TNeoiOSMagnetometerProvider.Create(Self);
      {$ENDIF}
   end;
end;

procedure TNeoMagnetometer.DoChanged(const aData: TNeoMagnetometerData);
begin
   if Assigned(FOnChanged) then
      FOnChanged(aData);
end;

function TNeoMagnetometer.IsRunning: Boolean;
begin
   Result := FIsRunning;
end;

function TNeoMagnetometer.OnChanged(const aProc: TProc<TNeoMagnetometerData>): INeoMagnetometer;
begin
   FOnChanged := aProc;
   Result := Self;
end;

procedure TNeoMagnetometer.Start;
begin
   if FIsRunning then Exit;
   CheckProvider;
   if FProvider <> nil then
   begin
      FProvider.Start;
      FIsRunning := True;
   end;
end;

procedure TNeoMagnetometer.Stop;
begin
   if not FIsRunning then Exit;
   if FProvider <> nil then
   begin
      FProvider.Stop;
      FIsRunning := False;
   end;
end;

end.
