unit NeoUI.Gyroscope;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Gyroscope.Provider;

type
   TNeoGyroscope = class(TInterfacedObject, INeoGyroscope)
   private
      FProvider : INeoGyroscopeProvider;
      FOnChanged : TProc<TNeoGyroscopeData>;
      FIsRunning : Boolean;
      procedure CheckProvider;
   protected
      procedure DoChanged(const aData: TNeoGyroscopeData);
   public
      constructor Create;
      destructor  Destroy; override;
      
      { INeoGyroscope }
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  OnChanged(const aProc: TProc<TNeoGyroscopeData>): INeoGyroscope;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.Gyroscope.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Gyroscope.iOS,
   {$ENDIF}
   System.Types;

{ TNeoGyroscope }

constructor TNeoGyroscope.Create;
begin
   inherited Create;
   FIsRunning := False;
end;

destructor TNeoGyroscope.Destroy;
begin
   Stop;
   inherited;
end;

procedure TNeoGyroscope.CheckProvider;
begin
   if FProvider = nil then
   begin
      {$IFDEF ANDROID}
      FProvider := TNeoAndroidGyroscopeProvider.Create(Self);
      {$ENDIF}
      {$IFDEF IOS}
      FProvider := TNeoiOSGyroscopeProvider.Create(Self);
      {$ENDIF}
   end;
end;

procedure TNeoGyroscope.DoChanged(const aData: TNeoGyroscopeData);
begin
   if Assigned(FOnChanged) then
      FOnChanged(aData);
end;

function TNeoGyroscope.IsRunning: Boolean;
begin
   Result := FIsRunning;
end;

function TNeoGyroscope.OnChanged(const aProc: TProc<TNeoGyroscopeData>): INeoGyroscope;
begin
   FOnChanged := aProc;
   Result := Self;
end;

procedure TNeoGyroscope.Start;
begin
   if FIsRunning then Exit;
   CheckProvider;
   if FProvider <> nil then
   begin
      FProvider.Start;
      FIsRunning := True;
   end;
end;

procedure TNeoGyroscope.Stop;
begin
   if not FIsRunning then Exit;
   if FProvider <> nil then
   begin
      FProvider.Stop;
      FIsRunning := False;
   end;
end;

end.
