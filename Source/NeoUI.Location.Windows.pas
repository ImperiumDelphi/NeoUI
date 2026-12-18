Unit NeoUI.Location.Windows;

Interface

{$IFDEF MSWINDOWS}
Uses
   System.SysUtils,
   System.Classes,
   System.Math,
   System.SyncObjs,
   System.Win.WinRT,
   Winapi.WinRT,
   Winapi.CommonTypes,
   Winapi.Foundation,
   Winapi.Devices.Geolocation,
   NeoUI.Interfaces,
   NeoUI.Location,
   NeoUI.Location.Provider;

Type
   TNeoWindowsLocationProvider = Class;

   TLocationPositionChangedHandler = Class(TInterfacedObject, TypedEventHandler_2__IGeolocator__IPositionChangedEventArgs)
   Private
      [Weak] FProvider : TNeoWindowsLocationProvider;
   Public
      Constructor Create(aProvider: TNeoWindowsLocationProvider);
      Procedure Invoke(sender: IGeolocator; args: IPositionChangedEventArgs); Safecall;
   End;

   TLocationStatusChangedHandler = Class(TInterfacedObject, TypedEventHandler_2__IGeolocator__IStatusChangedEventArgs)
   Private
      [Weak] FProvider : TNeoWindowsLocationProvider;
   Public
      Constructor Create(aProvider: TNeoWindowsLocationProvider);
      Procedure Invoke(sender: IGeolocator; args: IStatusChangedEventArgs); Safecall;
   End;

   TNeoWindowsLocationProvider = Class(TInterfacedObject, INeoLocationProvider)
   Private
      FCore            : TNeoLocation;
      FGeolocator      : IGeolocator;
      FPositionToken   : EventRegistrationToken;
      FStatusToken     : EventRegistrationToken;
      FPositionHandler : TypedEventHandler_2__IGeolocator__IPositionChangedEventArgs;
      FStatusHandler   : TypedEventHandler_2__IGeolocator__IStatusChangedEventArgs;
      FIsRunning       : Boolean;
      FGotFix          : Boolean;
      FFetchLock       : TCriticalSection;

      FPriority       : TNeoLocationPriority;
      FInterval       : Integer;
      FDistanceFilter : Single;
      FContext        : TNeoLocationContext;

      Class Function  MsToTimeSpan(Const aMs : Integer) : TimeSpan; Static;
      Class Function  AwaitAsync(Const aInfo : IAsyncInfo; Const aTimeoutMs : Integer) : Boolean; Static;
      Procedure ApplyDesiredAccuracy(Const aHigh : Boolean);
      Procedure TryAllowConsentless;
      Function  AwaitAccessAllowed(Const aTimeoutMs : Integer) : Boolean;
      Function  TryFillFromCoordinate(Const aCoord : IGeocoordinate; Out aData : TNeoLocationData) : Boolean;
      Function  TryFillFromGeoposition(Const aPos : IGeoposition; Out aData : TNeoLocationData) : Boolean;
      Procedure PublishLocation(Const aData : TNeoLocationData);
      Function  TryGetPositionOnce(Out aData : TNeoLocationData) : Boolean;
      Procedure FetchInitialPosition;
      Procedure OnPositionChanged(sender: IGeolocator; args: IPositionChangedEventArgs);
      Procedure OnStatusChanged(sender: IGeolocator; args: IStatusChangedEventArgs);
   Public
      Constructor Create(aCore: TNeoLocation);
      Destructor Destroy; Override;

      Procedure RequestPermissions;
      Procedure Setup(const aPriority: TNeoLocationPriority; const aInterval: Integer; const aDistance: Single; const aContext: TNeoLocationContext);
      Procedure Start;
      Procedure Stop;
      Function IsRunning: Boolean;
   End;
{$ENDIF}

Implementation

{$IFDEF MSWINDOWS}

Const
   cAccessTimeoutMs   = 15000;
   cPositionTimeoutMs = 12000;
   cPositionMaxAgeMs  = 120000; { aceita fix em cache ate 2 min }
   cAccessRetryMs     = 2000;
   cAccessRetryMax    = 30;
   cFallbackWatchMs   = 8000;

{ TLocationPositionChangedHandler }

Constructor TLocationPositionChangedHandler.Create(aProvider: TNeoWindowsLocationProvider);
Begin
Inherited Create;
FProvider := aProvider;
End;

Procedure TLocationPositionChangedHandler.Invoke(sender: IGeolocator; args: IPositionChangedEventArgs);
Begin
If Assigned(FProvider) Then
   FProvider.OnPositionChanged(sender, args);
End;

{ TLocationStatusChangedHandler }

Constructor TLocationStatusChangedHandler.Create(aProvider: TNeoWindowsLocationProvider);
Begin
Inherited Create;
FProvider := aProvider;
End;

Procedure TLocationStatusChangedHandler.Invoke(sender: IGeolocator; args: IStatusChangedEventArgs);
Begin
If Assigned(FProvider) Then
   FProvider.OnStatusChanged(sender, args);
End;

{ TNeoWindowsLocationProvider }

Class Function TNeoWindowsLocationProvider.MsToTimeSpan(Const aMs : Integer) : TimeSpan;
Begin
{ WinRT TimeSpan.Duration = 100-nanosecond ticks. }
Result.Duration := Int64(aMs) * Int64(10000);
End;

Class Function TNeoWindowsLocationProvider.AwaitAsync(Const aInfo : IAsyncInfo; Const aTimeoutMs : Integer) : Boolean;
Var
   LElapsed : Integer;
Begin
Result := False;
If aInfo = Nil Then
   Exit;
LElapsed := 0;
While aInfo.Status = AsyncStatus.Started Do
   Begin
   If (aTimeoutMs > 0) And (LElapsed >= aTimeoutMs) Then
      Begin
      Try
         aInfo.Cancel;
      Except
         End;
      Exit(False);
      End;
   Sleep(20);
   Inc(LElapsed, 20);
   End;
Result := aInfo.Status = AsyncStatus.Completed;
End;

Constructor TNeoWindowsLocationProvider.Create(aCore: TNeoLocation);
Begin
Inherited Create;
FCore      := aCore;
FIsRunning := False;
FGotFix    := False;
FFetchLock := TCriticalSection.Create;
End;

Destructor TNeoWindowsLocationProvider.Destroy;
Begin
Stop;
FreeAndNil(FFetchLock);
Inherited;
End;

Procedure TNeoWindowsLocationProvider.ApplyDesiredAccuracy(Const aHigh : Boolean);
Begin
If FGeolocator = Nil Then
   Exit;
If aHigh Then
   FGeolocator.DesiredAccuracy := PositionAccuracy.High
Else
   FGeolocator.DesiredAccuracy := PositionAccuracy.Default;
End;

Procedure TNeoWindowsLocationProvider.TryAllowConsentless;
Var
   LGeo2 : IGeolocator2;
Begin
If FGeolocator = Nil Then
   Exit;
If Supports(FGeolocator, IGeolocator2, LGeo2) Then
   Try
      LGeo2.AllowFallbackToConsentlessPositions;
   Except
      End;
End;

Function TNeoWindowsLocationProvider.AwaitAccessAllowed(Const aTimeoutMs : Integer) : Boolean;
Var
   LOp     : IAsyncOperation_1__GeolocationAccessStatus;
   LInfo   : IAsyncInfo;
   LStatus : GeolocationAccessStatus;
Begin
Result := False;
Try
   LOp := TGeolocator.RequestAccessAsync;
   If LOp = Nil Then
      Exit;
   LInfo := LOp as IAsyncInfo;
   If Not AwaitAsync(LInfo, aTimeoutMs) Then
      Exit;
   LStatus := LOp.GetResults;
   Result := LStatus = GeolocationAccessStatus.Allowed;
Except
   Result := False;
   End;
End;

Procedure TNeoWindowsLocationProvider.RequestPermissions;
Begin
TThread.CreateAnonymousThread(
   Procedure
   Begin
   AwaitAccessAllowed(cAccessTimeoutMs);
   End).Start;
End;

Procedure TNeoWindowsLocationProvider.Setup(const aPriority: TNeoLocationPriority; const aInterval: Integer; const aDistance: Single; const aContext: TNeoLocationContext);
Begin
FPriority       := aPriority;
FInterval       := aInterval;
FDistanceFilter := aDistance;
FContext        := aContext;
End;

Function TNeoWindowsLocationProvider.TryFillFromCoordinate(Const aCoord : IGeocoordinate; Out aData : TNeoLocationData) : Boolean;
Var
   LWithPoint : IGeocoordinateWithPoint;
   LPoint     : IGeopoint;
   LPos       : BasicGeoposition;
   LLat, LLng : Double;
Begin
Result := False;
aData  := Default(TNeoLocationData);
If aCoord = Nil Then
   Exit;

LLat := 0;
LLng := 0;

{ WinRT moderno: Latitude/Longitude obsoletos (costumam vir 0). Usar Point.Position. }
If Supports(aCoord, IGeocoordinateWithPoint, LWithPoint) Then
   Begin
   LPoint := LWithPoint.Point;
   If LPoint <> Nil Then
      Begin
      LPos := LPoint.Position;
      LLat := LPos.Latitude;
      LLng := LPos.Longitude;
      If (Not IsNaN(LPos.Altitude)) Then
         aData.Altitude := LPos.Altitude;
      End;
   End;

If (LLat = 0) And (LLng = 0) Then
   Begin
   Try
      LLat := aCoord.Latitude;
      LLng := aCoord.Longitude;
   Except
      End;
   End;

If IsNaN(LLat) Or IsNaN(LLng) Then
   Exit;

{ Null Island — quase sempre dado invalido / nao preenchido. }
If (Abs(LLat) < 1E-8) And (Abs(LLng) < 1E-8) Then
   Exit;

aData.Coordinate.Latitude  := LLat;
aData.Coordinate.Longitude := LLng;
Try
   aData.Accuracy := aCoord.Accuracy;
Except
   aData.Accuracy := 0;
   End;
aData.Timestamp := Now;

Try
   If Assigned(aCoord.Altitude) And (Not IsNaN(aCoord.Altitude.Value)) Then
      aData.Altitude := aCoord.Altitude.Value;
Except
   End;
Try
   If Assigned(aCoord.Speed) And (Not IsNaN(aCoord.Speed.Value)) Then
      aData.Speed := aCoord.Speed.Value;
Except
   End;
Try
   If Assigned(aCoord.Heading) And (Not IsNaN(aCoord.Heading.Value)) Then
      aData.Bearing := aCoord.Heading.Value;
Except
   End;

Result := True;
End;

Function TNeoWindowsLocationProvider.TryFillFromGeoposition(Const aPos : IGeoposition; Out aData : TNeoLocationData) : Boolean;
Begin
Result := False;
If aPos = Nil Then
   Exit;
Result := TryFillFromCoordinate(aPos.Coordinate, aData);
End;

Procedure TNeoWindowsLocationProvider.PublishLocation(Const aData : TNeoLocationData);
Var
   LCopy     : TNeoLocationData;
   LFirstFix : Boolean;
Begin
LCopy := aData;
LFirstFix := Not FGotFix;
FGotFix := True;
{ Synchronize (nao Queue): closures Delphi capturam locals por referencia.
  Com Queue o callback WinRT ja saiu da stack e LData vira lixo/zeros. }
If TThread.Current.ThreadID = MainThreadID Then
   Begin
   If Assigned(FCore) Then
      FCore.InjectLocation(LCopy);
   End
Else
   TThread.Synchronize(Nil,
      Procedure
      Begin
      If Assigned(FCore) Then
         FCore.InjectLocation(LCopy);
      End);

If LFirstFix And (FPriority = TNeoLocationPriority.HighAccuracy) And FIsRunning And (FGeolocator <> Nil) Then
   ApplyDesiredAccuracy(True);
End;

Function TNeoWindowsLocationProvider.TryGetPositionOnce(Out aData : TNeoLocationData) : Boolean;
Var
   LOp      : IAsyncOperation_1__IGeoposition;
   LInfo    : IAsyncInfo;
   LPos     : IGeoposition;
   LMaxAge  : TimeSpan;
   LTimeout : TimeSpan;
Begin
Result := False;
aData  := Default(TNeoLocationData);
If (Not FIsRunning) Or (FGeolocator = Nil) Then
   Exit;

Try
   LMaxAge  := MsToTimeSpan(cPositionMaxAgeMs);
   LTimeout := MsToTimeSpan(cPositionTimeoutMs);
   LOp := FGeolocator.GetGeopositionAsync(LMaxAge, LTimeout);
   If LOp = Nil Then
      Exit;
   LInfo := LOp as IAsyncInfo;
   If Not AwaitAsync(LInfo, cPositionTimeoutMs + 2000) Then
      Exit;
   LPos := LOp.GetResults;
   Result := TryFillFromGeoposition(LPos, aData);
Except
   End;
End;

Procedure TNeoWindowsLocationProvider.FetchInitialPosition;
Begin
TThread.CreateAnonymousThread(
   Procedure
   Var
      LData    : TNeoLocationData;
      LTry     : Integer;
      LAllowed : Boolean;
      LElapsed : Integer;
   Begin
   Try
      FFetchLock.Enter;
      Try
         LAllowed := False;
         For LTry := 1 To cAccessRetryMax Do
            Begin
            If Not FIsRunning Then
               Exit;
            LAllowed := AwaitAccessAllowed(cAccessTimeoutMs);
            If LAllowed Then
               Break;
            LElapsed := 0;
            While (LElapsed < cAccessRetryMs) And FIsRunning Do
               Begin
               Sleep(50);
               Inc(LElapsed, 50);
               End;
            End;

         If Not LAllowed Then
            Exit;
         If (Not FIsRunning) Or (FGeolocator = Nil) Then
            Exit;

         If TryGetPositionOnce(LData) Then
            Begin
            PublishLocation(LData);
            Exit;
            End;
      Finally
         FFetchLock.Leave;
         End;

      LElapsed := 0;
      While (LElapsed < cFallbackWatchMs) And FIsRunning And (Not FGotFix) Do
         Begin
         Sleep(100);
         Inc(LElapsed, 100);
         End;
      If FIsRunning And (Not FGotFix) Then
         Begin
         FFetchLock.Enter;
         Try
            If TryGetPositionOnce(LData) Then
               PublishLocation(LData);
         Finally
            FFetchLock.Leave;
            End;
         End;
   Except
      End;
   End).Start;
End;

Procedure TNeoWindowsLocationProvider.Start;
Begin
If FIsRunning Then Exit;

Try
   FGotFix := False;

   If FGeolocator = Nil Then
      FGeolocator := TGeolocator.Create;

   TryAllowConsentless;

   If FInterval > 0 Then
      FGeolocator.ReportInterval := Cardinal(FInterval)
   Else
      FGeolocator.ReportInterval := 1000;
   FGeolocator.MovementThreshold := FDistanceFilter;

   { Windows desktop: Default primeiro (Wi-Fi/IP). Depois do 1o fix, se High, eleva. }
   ApplyDesiredAccuracy(False);

   FPositionHandler := TLocationPositionChangedHandler.Create(Self);
   FStatusHandler   := TLocationStatusChangedHandler.Create(Self);
   FPositionToken   := FGeolocator.add_PositionChanged(FPositionHandler);
   FStatusToken     := FGeolocator.add_StatusChanged(FStatusHandler);
   FIsRunning       := True;

   FetchInitialPosition;
Except
   FIsRunning       := False;
   FPositionHandler := Nil;
   FStatusHandler   := Nil;
   FGeolocator      := Nil;
   End;
End;

Procedure TNeoWindowsLocationProvider.Stop;
Begin
If not FIsRunning Then Exit;
FIsRunning := False;

Try
   If FGeolocator <> Nil Then
      Begin
      Try
         FGeolocator.remove_PositionChanged(FPositionToken);
      Except
         End;
      Try
         FGeolocator.remove_StatusChanged(FStatusToken);
      Except
         End;
      End;
Except
   End;

FPositionHandler := Nil;
FStatusHandler   := Nil;
FGeolocator      := Nil;
FGotFix          := False;
End;

Function TNeoWindowsLocationProvider.IsRunning: Boolean;
Begin
Result := FIsRunning;
End;

Procedure TNeoWindowsLocationProvider.OnPositionChanged(sender: IGeolocator; args: IPositionChangedEventArgs);
Var
   LData : TNeoLocationData;
Begin
If not Assigned(FCore) Then Exit;
If not Assigned(args) Then Exit;

Try
   If TryFillFromGeoposition(args.Position, LData) Then
      PublishLocation(LData);
Except
   End;
End;

Procedure TNeoWindowsLocationProvider.OnStatusChanged(sender: IGeolocator; args: IStatusChangedEventArgs);
Var
   LStatus : PositionStatus;
Begin
If Not Assigned(args) Then
   Exit;
Try
   LStatus := args.Status;
   If (LStatus = PositionStatus.Ready) And FIsRunning And (Not FGotFix) Then
      TThread.CreateAnonymousThread(
         Procedure
         Var
            LData : TNeoLocationData;
         Begin
         FFetchLock.Enter;
         Try
            If FIsRunning And (Not FGotFix) And TryGetPositionOnce(LData) Then
               PublishLocation(LData);
         Finally
            FFetchLock.Leave;
            End;
         End).Start;
Except
   End;
End;

{$ENDIF}

End.
