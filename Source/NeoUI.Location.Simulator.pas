Unit NeoUI.Location.Simulator;

Interface

Uses
   System.SysUtils, System.Classes, System.Math,
   NeoUI.Interfaces, NeoUI.Threads;

Type
   TNeoLocationSimulator = Class
   Private
      FRoute      : TArray<TNeoMapCoordinate>;
      FSpeedKmh   : Double;
      FIsRunning  : Boolean;
      FIsPaused   : Boolean;
      FShouldStop : Boolean;
      FSegmentDistance : TArray<Double>;
      FCumulativeDist  : TArray<Double>;
      FSegmentBearing  : TArray<Double>;
      FSimulationRoute : TArray<TNeoMapCoordinate>;
      FTotalDistance   : Double;
      FRoutePrepared   : Boolean;

      Procedure SimulationLoop;
      Procedure BuildRouteProfile;
      Procedure ResolveDistanceState(const aDistance: Double; var aCursor: Integer;
         out aCoord: TNeoMapCoordinate; out aBearing: Double);
      Function CalculateDistance(const aPt1, aPt2: TNeoMapCoordinate): Double;
      Function CalculateBearing(const aPt1, aPt2: TNeoMapCoordinate): Double;
      Function Interpolate(const aPt1, aPt2: TNeoMapCoordinate; const aFraction: Double): TNeoMapCoordinate;
   Public
      Constructor Create;
      Destructor Destroy; Override;

      Function Route(const aCoords: TArray<TNeoMapCoordinate>): TNeoLocationSimulator;
      Function Speed(const aSpeedKmh: Double): TNeoLocationSimulator;

      Procedure Start;
      Procedure Pause;
      Procedure Resume;
      Procedure Stop;

      Property IsRunning: Boolean Read FIsRunning;
      Property IsPaused: Boolean Read FIsPaused;
   End;

Implementation

Uses
   NeoUI.Hardware;

{ TNeoLocationSimulator }

Constructor TNeoLocationSimulator.Create;
Begin
Inherited Create;
FSpeedKmh      := 50.0;
FIsRunning     := False;
FIsPaused      := False;
FShouldStop    := False;
FTotalDistance := 0.0;
FRoutePrepared := False;
End;

Destructor TNeoLocationSimulator.Destroy;
Begin
Stop;
Inherited;
End;

Function TNeoLocationSimulator.Route(const aCoords: TArray<TNeoMapCoordinate>): TNeoLocationSimulator;
Begin
FRoute := aCoords;
FRoutePrepared := False;
Result := Self;
End;

Function TNeoLocationSimulator.Speed(const aSpeedKmh: Double): TNeoLocationSimulator;
Begin
FSpeedKmh := aSpeedKmh;
Result := Self;
End;

Procedure TNeoLocationSimulator.Start;
Begin
If FIsRunning Then Exit;
If Length(FRoute) < 2 Then Exit;

// Desliga o GPS Nativo para poupar bateria
Hardware.Location.Stop;

FIsRunning  := True;
FIsPaused   := False;
FShouldStop := False;

TNeoThreads.AddTask('GPS_Simulator', SimulationLoop);
End;

Procedure TNeoLocationSimulator.Pause;
Begin
FIsPaused := True;
End;

Procedure TNeoLocationSimulator.Resume;
Begin
FIsPaused := False;
End;

Procedure TNeoLocationSimulator.Stop;
Begin
FShouldStop := True;
End;

Procedure TNeoLocationSimulator.BuildRouteProfile;
Var
   I, LSegmentCount, LStepMs, LPreparedCount: Integer;
   LDist, LMinSegMeters, LSpeedMs: Double;
   LPreparedRoute: TArray<TNeoMapCoordinate>;
Begin
SetLength(FSegmentDistance, 0);
SetLength(FCumulativeDist, 0);
SetLength(FSegmentBearing, 0);
SetLength(FSimulationRoute, 0);
FTotalDistance := 0.0;

If Length(FRoute) < 2 Then
   Begin
   FRoutePrepared := True;
   Exit;
   End;

LStepMs := Hardware.Location.PropInterval;
If LStepMs < 50 Then LStepMs := 50;
LSpeedMs := (Max(FSpeedKmh, 1.0) * 1000.0) / 3600.0;
{ Filtra micro-segmentos: mantém malha proporcional ao passo de entrega sem "quebrar" curvas. }
LMinSegMeters := Max(1.0, LSpeedMs * (LStepMs / 1000.0) * 0.35);

SetLength(LPreparedRoute, 0);
SetLength(LPreparedRoute, 1);
LPreparedRoute[0] := FRoute[0];
LPreparedCount := 1;
For I := 1 To High(FRoute) - 1 Do
   Begin
   LDist := CalculateDistance(LPreparedRoute[LPreparedCount - 1], FRoute[I]);
   If LDist >= LMinSegMeters Then
      Begin
      Inc(LPreparedCount);
      SetLength(LPreparedRoute, LPreparedCount);
      LPreparedRoute[LPreparedCount - 1] := FRoute[I];
      End;
   End;

LDist := CalculateDistance(LPreparedRoute[LPreparedCount - 1], FRoute[High(FRoute)]);
If LDist > 0.001 Then
   Begin
   Inc(LPreparedCount);
   SetLength(LPreparedRoute, LPreparedCount);
   LPreparedRoute[LPreparedCount - 1] := FRoute[High(FRoute)];
   End
Else
   LPreparedRoute[LPreparedCount - 1] := FRoute[High(FRoute)];

If Length(LPreparedRoute) < 2 Then
   Begin
   SetLength(LPreparedRoute, 2);
   LPreparedRoute[0] := FRoute[0];
   LPreparedRoute[1] := FRoute[High(FRoute)];
   End;

FSimulationRoute := LPreparedRoute;

LSegmentCount := Length(FSimulationRoute) - 1;
SetLength(FSegmentDistance, LSegmentCount);
SetLength(FSegmentBearing, LSegmentCount);
SetLength(FCumulativeDist, Length(FSimulationRoute));
FCumulativeDist[0] := 0.0;

For I := 0 To LSegmentCount - 1 Do
   Begin
   LDist := CalculateDistance(FSimulationRoute[I], FSimulationRoute[I + 1]);
   FSegmentDistance[I] := LDist;
   If LDist > 0.001 Then
      FSegmentBearing[I] := CalculateBearing(FSimulationRoute[I], FSimulationRoute[I + 1])
   Else If I > 0 Then
      FSegmentBearing[I] := FSegmentBearing[I - 1]
   Else
      FSegmentBearing[I] := 0.0;

   FCumulativeDist[I + 1] := FCumulativeDist[I] + LDist;
   End;

FTotalDistance := FCumulativeDist[High(FCumulativeDist)];
FRoutePrepared := True;
End;

Function TNeoLocationSimulator.CalculateDistance(const aPt1, aPt2: TNeoMapCoordinate): Double;
Var
   LDLat, LDLon, LA, LC: Double;
Begin
LDLat := DegToRad(aPt2.Latitude - aPt1.Latitude);
LDLon := DegToRad(aPt2.Longitude - aPt1.Longitude);
LA := Sin(LDLat / 2) * Sin(LDLat / 2) +
      Cos(DegToRad(aPt1.Latitude)) * Cos(DegToRad(aPt2.Latitude)) *
      Sin(LDLon / 2) * Sin(LDLon / 2);
LC := 2 * ArcTan2(Sqrt(LA), Sqrt(1 - LA));
Result := 6371000.0 * LC; // Metros
End;

Function TNeoLocationSimulator.CalculateBearing(const aPt1, aPt2: TNeoMapCoordinate): Double;
Var
   LDLon, LY, LX: Double;
Begin
LDLon := DegToRad(aPt2.Longitude - aPt1.Longitude);
LY := Sin(LDLon) * Cos(DegToRad(aPt2.Latitude));
LX := Cos(DegToRad(aPt1.Latitude)) * Sin(DegToRad(aPt2.Latitude)) -
      Sin(DegToRad(aPt1.Latitude)) * Cos(DegToRad(aPt2.Latitude)) * Cos(LDLon);
Result := RadToDeg(ArcTan2(LY, LX));
If Result < 0 Then Result := Result + 360.0;
End;

Function TNeoLocationSimulator.Interpolate(const aPt1, aPt2: TNeoMapCoordinate; const aFraction: Double): TNeoMapCoordinate;
Begin
Result.Latitude  := aPt1.Latitude + (aPt2.Latitude - aPt1.Latitude) * aFraction;
Result.Longitude := aPt1.Longitude + (aPt2.Longitude - aPt1.Longitude) * aFraction;
End;

Procedure TNeoLocationSimulator.ResolveDistanceState(const aDistance: Double; var aCursor: Integer;
   out aCoord: TNeoMapCoordinate; out aBearing: Double);
Var
   LDistance, LSegDist, LSegStart, LFraction: Double;
   LSegmentHigh, LBearingIdx: Integer;
Begin
if Length(FSimulationRoute) = 0 then
   begin
   aCoord := TNeoMapCoordinate.Create(0, 0);
   aBearing := 0.0;
   Exit;
   end;

if Length(FSimulationRoute) = 1 then
   begin
   aCoord := FSimulationRoute[0];
   aBearing := 0.0;
   Exit;
   end;

LDistance := EnsureRange(aDistance, 0.0, FTotalDistance);
LSegmentHigh := High(FSegmentDistance);
if LSegmentHigh < 0 then
   begin
   aCoord := FSimulationRoute[High(FSimulationRoute)];
   aBearing := 0.0;
   Exit;
   end;

if aCursor < 0 then aCursor := 0;
if aCursor > LSegmentHigh then aCursor := LSegmentHigh;

while (aCursor < LSegmentHigh) and (FCumulativeDist[aCursor + 1] < LDistance) do
   Inc(aCursor);

while (aCursor > 0) and (FCumulativeDist[aCursor] > LDistance) do
   Dec(aCursor);

LSegDist := FSegmentDistance[aCursor];
LSegStart := FCumulativeDist[aCursor];

if LSegDist <= 0.001 then
   begin
   aCoord := FSimulationRoute[aCursor + 1];
   LBearingIdx := aCursor;
   while (LBearingIdx < LSegmentHigh) and (FSegmentDistance[LBearingIdx] <= 0.001) do
      Inc(LBearingIdx);
   if LBearingIdx > LSegmentHigh then
      LBearingIdx := aCursor;
   aBearing := FSegmentBearing[LBearingIdx];
   Exit;
   end;

LFraction := (LDistance - LSegStart) / LSegDist;
LFraction := EnsureRange(LFraction, 0.0, 1.0);

aCoord := Interpolate(FSimulationRoute[aCursor], FSimulationRoute[aCursor + 1], LFraction);
aBearing := FSegmentBearing[aCursor];
End;

Procedure TNeoLocationSimulator.SimulationLoop;
Var
   LStepMs: Integer;
   LSpeedMs: Double;
   LStepDistance: Double;
   LDistanceTraveled: Double;
   LCoord: TNeoMapCoordinate;
   LBearing: Double;
   LSegmentCursor: Integer;
   LCurrSpeedKmh: Double;
   LData: TNeoLocationData;
   LCopy: TNeoLocationData;
Begin
Try
   if not FRoutePrepared then
      BuildRouteProfile;

   if Length(FSimulationRoute) < 2 then
      Exit;

   LStepMs := Hardware.Location.PropInterval; // Frequência exata informada pelo usuário (ex: 1000ms = 1Hz)
   If LStepMs < 50 Then LStepMs := 50; // Proteção para evitar travamentos

   LSegmentCursor := 0;
   LDistanceTraveled := 0.0;

   ResolveDistanceState(0.0, LSegmentCursor, LCoord, LBearing);
   LData.Coordinate := LCoord;
   LData.Speed      := 0.0;
   LData.Bearing    := LBearing;
   LData.Accuracy   := 5.0;
   { Synchronize + copia: Queue capturava LData por referencia e injetava lixo/zeros. }
   LCopy := LData;
   TThread.Synchronize(Nil,
      Procedure
      Begin
      Hardware.Location.InjectLocation(LCopy);
      End);

   While True Do
      Begin
      If FShouldStop Or TThread.CheckTerminated Then Exit;

      If FIsPaused Then
         Begin
         Sleep(100);
         Continue;
         End;

      If LDistanceTraveled >= FTotalDistance Then Break;

      LCurrSpeedKmh := FSpeedKmh;
      If LCurrSpeedKmh <= 0 Then LCurrSpeedKmh := 1.0; // Evitar travar em loop infinito

      LSpeedMs := (LCurrSpeedKmh * 1000.0) / 3600.0; // Metros por segundo
      LStepDistance := LSpeedMs * (LStepMs / 1000.0);
      LDistanceTraveled := Min(FTotalDistance, LDistanceTraveled + LStepDistance);

      ResolveDistanceState(LDistanceTraveled, LSegmentCursor, LCoord, LBearing);

      LData.Coordinate := LCoord;
      LData.Speed      := LSpeedMs; // O GPS Nativo sempre entrega em Metros por Segundo
      LData.Bearing    := LBearing;
      LData.Accuracy   := 5.0;

      LCopy := LData;
      TThread.Synchronize(Nil,
         Procedure
         Begin
         Hardware.Location.InjectLocation(LCopy);
         End);

      If LDistanceTraveled >= FTotalDistance Then Break;
      Sleep(LStepMs);
      End;

   // Quando o loop termina (seja por chegar ao fim ou por Stop()), 
   // envia a última posição registrada com velocidade ZERO para informar parada.
   LData.Speed := 0.0;
   LCopy := LData;
   TThread.Synchronize(Nil,
      Procedure
      Begin
      Hardware.Location.InjectLocation(LCopy);
      End);

   // Se terminou naturalmente (sem o usuário dar Stop explícito), faz a pausa de 10 segundos
   If Not FShouldStop And Not TThread.CheckTerminated Then
      Begin
      // Aguarda 10 segundos, reemitindo o sinal de "parado" a cada 1 segundo
      For LSegmentCursor := 1 To 100 Do // 100 * 100ms = 10 segundos
         Begin
         If FShouldStop Or TThread.CheckTerminated Then Break;
         
         // A cada 10 ciclos de 100ms (1 segundo), envia a coordenada novamente
         If (LSegmentCursor Mod 10) = 0 Then
            Begin
            LCopy := LData;
            TThread.Synchronize(Nil,
               Procedure
               Begin
               Hardware.Location.InjectLocation(LCopy);
               End);
            End;

         Sleep(100);
         End;
      End;
      
   // Restaura o GPS Nativo (volta a ler o sensor físico real) sempre que a thread terminar (seja naturalmente ou via Stop)
   If Not TThread.CheckTerminated Then
      TThread.Synchronize(Nil,
         Procedure
         Begin
         Hardware.Location.Start;
         End);

Finally
   FIsRunning := False;
   End;
End;

End.
