unit NeoUI.Location;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.Location.Provider;

type
   TNeoLocationContextPicker<T> = Record
   Private
      FApply : TProc<TNeoLocationContext>;
      FBack  : T;
      Function Pick(Const aValue : TNeoLocationContext) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoLocationContext>; Const aBack : T) : TNeoLocationContextPicker<T>; Static;
      Function Other      : T;
      Function Automotive : T;
      Function Fitness    : T;
      Function Navigation : T;
   End;

   TNeoLocation = class
   private
      FProvider       : INeoLocationProvider;
      FPriority       : TNeoLocationPriority;
      FInterval       : Integer;
      FDistanceFilter : Single;
      FContext        : TNeoLocationContext;
      FBackground     : Boolean;
      
      FOnLocation     : TProc<TNeoLocationData>;
      FOnHeading      : TProc<Double>;
      FLastPosition   : TNeoLocationData;
      
      procedure CheckProvider;
   protected
      procedure DoLocationChanged(const aData: TNeoLocationData);
      procedure DoHeadingChanged(const aHeading: Double);
   public
      constructor Create;
      destructor  Destroy; override;
      
      { Fluent API - Config }
      function HighAccuracy      : TNeoLocation;
      function Balanced          : TNeoLocation;
      function PowerSave         : TNeoLocation;
      function NoPower           : TNeoLocation;
      function Interval(const aValue: Integer) : TNeoLocation;
      function DistanceFilter(const aValue: Single) : TNeoLocation;
      Function Context : TNeoLocationContextPicker<TNeoLocation>;
      
      { Fluent API - Events }
      function OnLocationChanged(const aValue: TProc<TNeoLocationData>) : TNeoLocation;
      function OnHeadingChanged(const aValue: TProc<Double>) : TNeoLocation;
      
      { Injection }
      procedure InjectLocation(const aData: TNeoLocationData);
      
      { Execution }
      function RequestPermissions : TNeoLocation;
      procedure Start;
      procedure Stop;
      
      property IsRunning    : Boolean read FBackground;
      property LastPosition : TNeoLocationData read FLastPosition;
      property PropInterval : Integer read FInterval;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.Location.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Location.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.Location.Windows,
   {$ENDIF}
   System.Types;

{ TNeoLocation }

constructor TNeoLocation.Create;
begin
   inherited Create;
   FPriority       := TNeoLocationPriority.Balanced;
   FInterval       := 5000;
   FDistanceFilter := 0;
   FContext        := TNeoLocationContext.Other;
   FBackground     := False;
end;

destructor TNeoLocation.Destroy;
begin
   Stop;
   inherited;
end;

procedure TNeoLocation.DoLocationChanged(const aData: TNeoLocationData);
begin
   FLastPosition := aData;
   if Assigned(FOnLocation) then
      FOnLocation(aData);
end;

procedure TNeoLocation.InjectLocation(const aData: TNeoLocationData);
begin
   DoLocationChanged(aData);
end;

procedure TNeoLocation.DoHeadingChanged(const aHeading: Double);
begin
   if Assigned(FOnHeading) then
      FOnHeading(aHeading);
end;

procedure TNeoLocation.CheckProvider;
begin
   if FProvider = nil then
   begin
      {$IFDEF ANDROID}
      FProvider := TNeoAndroidLocationProvider.Create(Self);
      {$ENDIF}
      {$IFDEF IOS}
      FProvider := TNeoiOSLocationProvider.Create(Self);
      {$ENDIF}
      {$IFDEF MSWINDOWS}
      FProvider := TNeoWindowsLocationProvider.Create(Self);
      {$ENDIF}
   end;
end;

function TNeoLocation.HighAccuracy: TNeoLocation;
begin
   FPriority := TNeoLocationPriority.HighAccuracy;
   Result := Self;
end;

function TNeoLocation.Balanced: TNeoLocation;
begin
   FPriority := TNeoLocationPriority.Balanced;
   Result := Self;
end;

function TNeoLocation.PowerSave: TNeoLocation;
begin
   FPriority := TNeoLocationPriority.PowerSave;
   Result := Self;
end;

function TNeoLocation.NoPower: TNeoLocation;
begin
   FPriority := TNeoLocationPriority.NoPower;
   Result := Self;
end;

function TNeoLocation.Interval(const aValue: Integer): TNeoLocation;
begin
   FInterval := aValue;
   Result := Self;
end;

function TNeoLocation.DistanceFilter(const aValue: Single): TNeoLocation;
begin
   FDistanceFilter := aValue;
   Result := Self;
end;

{ TNeoLocationContextPicker<T> }

Class Function TNeoLocationContextPicker<T>.Create(Const aApply : TProc<TNeoLocationContext>; Const aBack : T) : TNeoLocationContextPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoLocationContextPicker<T>.Pick(Const aValue : TNeoLocationContext) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoLocationContextPicker<T>.Other      : T; Begin Result := Pick(TNeoLocationContext.Other);      End;
Function TNeoLocationContextPicker<T>.Automotive : T; Begin Result := Pick(TNeoLocationContext.Automotive); End;
Function TNeoLocationContextPicker<T>.Fitness    : T; Begin Result := Pick(TNeoLocationContext.Fitness);    End;
Function TNeoLocationContextPicker<T>.Navigation : T; Begin Result := Pick(TNeoLocationContext.Navigation); End;

Function TNeoLocation.Context : TNeoLocationContextPicker<TNeoLocation>;
Begin
Result := TNeoLocationContextPicker<TNeoLocation>.Create(
   Procedure(aValue : TNeoLocationContext)
   Begin
   FContext := aValue;
   End, Self);
End;

function TNeoLocation.OnLocationChanged(const aValue: TProc<TNeoLocationData>): TNeoLocation;
begin
   FOnLocation := aValue;
   Result := Self;
end;

function TNeoLocation.OnHeadingChanged(const aValue: TProc<Double>): TNeoLocation;
begin
   FOnHeading := aValue;
   Result := Self;
end;

function TNeoLocation.RequestPermissions: TNeoLocation;
begin
   CheckProvider;
   if FProvider <> nil then
      FProvider.RequestPermissions;
   Result := Self;
end;

procedure TNeoLocation.Start;
begin
   CheckProvider;
   if (FProvider <> nil) and not FProvider.IsRunning then
   begin
      FProvider.Setup(FPriority, FInterval, FDistanceFilter, FContext);
      FProvider.Start;
   end;
end;

procedure TNeoLocation.Stop;
begin
   if (FProvider <> nil) and FProvider.IsRunning then
      FProvider.Stop;
end;

end.
