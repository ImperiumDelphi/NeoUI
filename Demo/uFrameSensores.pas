Unit uFrameSensores;

{ Sub-frame de Sensores & Instrumentos Visuais do NeoUI:
  - Bússola Digital (Widget.Compass) — Hardware.Magnetometer
  - Inclinômetro Nível Bolha / Horizonte Artificial (Widget.Inclinometer) — Hardware.Accelerometer
  - Acelerômetro 3D & Força-G (Widget.AccelerometerMeter) — Hardware.Accelerometer
  - Giroscópio 3D Orbital (Widget.GyroscopeMeter) — Hardware.Gyroscope }

Interface

Uses
   FMX.Types,
   NeoUI.FrameBase;

Type
   TFrameSensores = Class(TNeoFrameBase)
   Private
      FSimTimer   : TTimer;
      FSimulating : Boolean;
      FSimPhase   : Single;
      Procedure StartSensors;
      Procedure StopSensors;
      Procedure ToggleSimulation;
      Procedure OnSimTimerTick(aSender : TObject);
   Protected
      Procedure DoShow; Override;
      Procedure DoHide; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.Math,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Layouts,
   NeoUI.Text,
   NeoUI.Hardware,
   NeoUI.Widget,
   NeoUI.FrameManager,
   uDemoHelpers;

Constructor TFrameSensores.Create;
Begin
Inherited Create;
UseTheme(True);
Role.Main;
Panel.Main;
TitleBar.Visible(False).Done;

Children([
   Widget.Layout.Simple
      .Role.Primary
      .Align.Top
      .Height(52)
      .Children([
         Widget.IconButton
            .Icon.Name('ArrowLeft').Size(0.55).Done
            .ClickClose('Sensores')
            .Align.Left
            .Width(46)
            .Margins(6, 4, 2, 4),
         Widget.Text
            .Text.Font.Size(15).Weight.Bold.Done.Done
            .Caption('Sensores & Instrumentos')
            .Align.Client
            .Margins(6, 14, 6, 8),
         Widget.TextButton('SensorSimBtn')
            .Caption('Simular')
            .OnClick(ToggleSimulation)
            .Role.Accent
            .Align.Right
            .Width(84)
            .Margins(4, 8, 8, 8)
      ]),
   Widget.Layout.Scroll
      .ScrollVertical
      .Align.Client
      .Children([
         MakeDemoCard(
            'Bússola Digital (Magnetômetro)',
            'Widget.Compass · Mola inercial pelo menor arco 360° + campo µT',
            [
               Widget.Compass('DemoCompass')
                  .Mode.RotatingDial
                  .ShowDegrees(True)
                  .ShowIntercardinals(True)
                  .ShowMagneticField(True)
                  .Align.Top.Height(200).Margins(14, 6, 14, 6),
               Widget.Layout.Simple
                  .Align.Top.Height(38).Margins(14, 2, 14, 12)
                  .Children([
                     Widget.TextButton
                        .Caption('Dial Giratório')
                        .OnClick(Procedure Begin Widget.Compass('DemoCompass').Mode.RotatingDial; End)
                        .Role.Primary
                        .Align.Left.Width(144).Margins(0, 2, 6, 2),
                     Widget.TextButton
                        .Caption('Agulha Giratória')
                        .OnClick(Procedure Begin Widget.Compass('DemoCompass').Mode.RotatingNeedle; End)
                        .Role.Secondary
                        .Align.Client.Margins(0, 2, 0, 2)
                  ])
            ],
            318),
         MakeDemoCard(
            'Inclinômetro (Pitch & Roll)',
            'Widget.Inclinometer · Nível bolha 2D com tolerância verde e horizonte aeronáutico',
            [
               Widget.Inclinometer('DemoInclinometer')
                  .Style.SpiritLevel
                  .MaxTilt(45.0)
                  .LevelTolerance(2.0)
                  .ShowReadout(True)
                  .Align.Top.Height(216).Margins(14, 6, 14, 6),
               Widget.Layout.Simple
                  .Align.Top.Height(38).Margins(14, 2, 14, 12)
                  .Children([
                     Widget.TextButton
                        .Caption('Nível Bolha')
                        .OnClick(Procedure Begin Widget.Inclinometer('DemoInclinometer').Style.SpiritLevel; End)
                        .Role.Primary
                        .Align.Left.Width(144).Margins(0, 2, 6, 2),
                     Widget.TextButton
                        .Caption('Horizonte Artificial')
                        .OnClick(Procedure Begin Widget.Inclinometer('DemoInclinometer').Style.Horizon; End)
                        .Role.Secondary
                        .Align.Client.Margins(0, 2, 0, 2)
                  ])
            ],
            334),
         MakeDemoCard(
            'Acelerômetro 3D & Força-G',
            'Widget.AccelerometerMeter · Radar 2D, vetor G, anel de pico e barras X/Y/Z',
            [
               Widget.AccelerometerMeter('DemoAccelMeter')
                  .MaxG(2.5)
                  .ShowVector(True)
                  .ShowAxisBars(True)
                  .Align.Top.Height(156).Margins(14, 4, 14, 6),
               Widget.Layout.Simple
                  .Align.Top.Height(36).Margins(14, 2, 14, 12)
                  .Child(
                     Widget.TextButton
                        .Caption('Zerar Pico G')
                        .OnClick(Procedure Begin Widget.AccelerometerMeter('DemoAccelMeter').ResetPeak; End)
                        .Role.Secondary
                        .Align.Left.Width(130).Margins(0, 2, 0, 2))
            ],
            272),
         MakeDemoCard(
            'Giroscópio 3D (Velocidade Angular)',
            'Widget.GyroscopeMeter · Anéis orbitais Pitch/Roll/Yaw e leitura em tempo real',
            [
               Widget.GyroscopeMeter('DemoGyroMeter')
                  .MaxRate(6.0)
                  .UnitMode.RadPerSec
                  .Align.Top.Height(156).Margins(14, 4, 14, 6),
               Widget.Layout.Simple
                  .Align.Top.Height(36).Margins(14, 2, 14, 12)
                  .Children([
                     Widget.TextButton
                        .Caption('rad/s')
                        .OnClick(Procedure Begin Widget.GyroscopeMeter('DemoGyroMeter').UnitMode.RadPerSec; End)
                        .Role.Primary
                        .Align.Left.Width(120).Margins(0, 2, 6, 2),
                     Widget.TextButton
                        .Caption('°/s')
                        .OnClick(Procedure Begin Widget.GyroscopeMeter('DemoGyroMeter').UnitMode.DegPerSec; End)
                        .Role.Secondary
                        .Align.Left.Width(120).Margins(0, 2, 0, 2)
                  ])
            ],
            272),
         Widget.Layout.Simple.Align.Top.Height(18)
      ])
]);
End;

Destructor TFrameSensores.Destroy;
Begin
StopSensors;
FreeAndNil(FSimTimer);
Inherited Destroy;
End;

Procedure TFrameSensores.StartSensors;
Begin
Hardware.Magnetometer
   .OnChanged(Procedure(aData : TNeoMagnetometerData)
      Var
         LMag : Single;
      Begin
      If FSimulating Then
         Exit;
      LMag := Sqrt(aData.X * aData.X + aData.Y * aData.Y + aData.Z * aData.Z);
      TThread.Queue(Nil, TThreadProcedure(
         Procedure
         Begin
         Widget.Compass('DemoCompass').Bearing(aData.Heading).MagneticField(LMag);
         End));
      End)
   .Start;

Hardware.Accelerometer
   .RateUI
   .OnChanged(Procedure(aData : TNeoAccelerometerData)
      Begin
      If FSimulating Then
         Exit;
      TThread.Queue(Nil, TThreadProcedure(
         Procedure
         Begin
         Widget.Inclinometer('DemoInclinometer').Tilt(aData.Pitch, aData.Roll);
         Widget.AccelerometerMeter('DemoAccelMeter').Acceleration(aData.X, aData.Y, aData.Z);
         End));
      End)
   .Start;

Hardware.Gyroscope
   .OnChanged(Procedure(aData : TNeoGyroscopeData)
      Begin
      If FSimulating Then
         Exit;
      TThread.Queue(Nil, TThreadProcedure(
         Procedure
         Begin
         Widget.GyroscopeMeter('DemoGyroMeter').RotationRate(aData.X, aData.Y, aData.Z);
         End));
      End)
   .Start;
End;

Procedure TFrameSensores.StopSensors;
Begin
If FSimTimer <> Nil Then
   FSimTimer.Enabled := False;
FSimulating := False;
Widget.TextButton('SensorSimBtn').Caption('Simular');

Try
   Hardware.Magnetometer.OnChanged(Nil).Stop;
   Hardware.Accelerometer.OnChanged(Nil).Stop;
   Hardware.Gyroscope.OnChanged(Nil).Stop;
Except
   End;
End;

Procedure TFrameSensores.ToggleSimulation;
Begin
FSimulating := Not FSimulating;
If FSimulating Then
   Begin
   If FSimTimer = Nil Then
      Begin
      FSimTimer          := TTimer.Create(Nil);
      FSimTimer.Interval := 33;
      FSimTimer.OnTimer  := OnSimTimerTick;
      End;
   FSimTimer.Enabled := True;
   Widget.TextButton('SensorSimBtn').Caption('Parar');
   End
Else
   Begin
   If FSimTimer <> Nil Then
      FSimTimer.Enabled := False;
   Widget.TextButton('SensorSimBtn').Caption('Simular');
   End;
End;

Procedure TFrameSensores.OnSimTimerTick(aSender : TObject);
Var
   LPitch, LRoll : Single;
   LHead         : Single;
   LAx, LAy, LAz : Single;
   LGx, LGy, LGz : Single;
Begin
FSimPhase := FSimPhase + 0.045;
LHead     := FMod(FSimPhase * 32.0, 360.0);
LPitch    := Sin(FSimPhase * 0.9) * 28.0;
LRoll     := Cos(FSimPhase * 0.7) * 32.0;
LAx       := Sin(FSimPhase * 1.3) * 8.5;
LAy       := Cos(FSimPhase * 1.1) * 7.2;
LAz       := 9.81 + Sin(FSimPhase * 2.1) * 2.4;
LGx       := Sin(FSimPhase * 1.5) * 3.8;
LGy       := Cos(FSimPhase * 1.2) * 3.1;
LGz       := Sin(FSimPhase * 0.8) * 4.5;

Widget.Compass('DemoCompass').Bearing(LHead).MagneticField(46.5 + Sin(FSimPhase) * 4.2);
Widget.Inclinometer('DemoInclinometer').Tilt(LPitch, LRoll);
Widget.AccelerometerMeter('DemoAccelMeter').Acceleration(LAx, LAy, LAz);
Widget.GyroscopeMeter('DemoGyroMeter').RotationRate(LGx, LGy, LGz);
End;

Procedure TFrameSensores.DoShow;
Begin
Inherited DoShow;
StartSensors;
{$IFDEF MSWINDOWS}
If Not FSimulating Then
   ToggleSimulation;
{$ENDIF}
End;

Procedure TFrameSensores.DoHide;
Begin
StopSensors;
Inherited DoHide;
End;

Initialization
TNeoFrameManager.Register('Sensores', TFrameSensores);

End.
