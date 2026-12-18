# NeoUI — Instrumentos Visuais de Sensores (`NeoUI.Compass` & `NeoUI.Sensors.Widgets`)

Widgets vetoriais Skia (120fps, zero alocação no `Paint` e 100% adaptáveis ao Tema Claro/Escuro) para visualização profissional de sensores nativos (`Hardware.Magnetometer`, `Hardware.Accelerometer`, `Hardware.Gyroscope`).

## 1. Bússola Digital — `Widget.Compass` (`TNeoCompass`)

Unit: `NeoUI.Compass`

### Recursos
- Interpolação angular com mola inercial pelo **menor arco** (`359° ↔ 0°` sem dar volta completa).
- Mini-DSL fluente `.Mode.RotatingDial` / `.Mode.RotatingNeedle`.
- Bezel duplo, 72 marcações graduadas (5°/30°/90°), pontos cardeais sempre eretos (`N` em destaque vermelho), colaterais (`NE`/`SE`/`SO`/`NO`), agulha bicolor com pivô e pill digital com graus, direção e campo magnético (µT).

### Exemplo Fluente
```delphi
FCompass := Widget.Compass('MinhaBussola')
   .Mode.RotatingDial
   .ShowDegrees(True)
   .ShowIntercardinals(True)
   .ShowMagneticField(True)
   .Align.Top.Height(200);

Hardware.Magnetometer
   .OnChanged(Procedure(aData : TNeoMagnetometerData)
      Var
         LMag : Single;
      Begin
      LMag := Sqrt(aData.X * aData.X + aData.Y * aData.Y + aData.Z * aData.Z);
      TThread.Queue(Nil, Procedure
         Begin
         FCompass.Bearing(aData.Heading).MagneticField(LMag);
         End);
      End)
   .Start;
```

## 2. Inclinômetro — `Widget.Inclinometer` (`TNeoInclinometer`)

Unit: `NeoUI.Sensors.Widgets`

### Estilos (Mini-DSL `.Style`)
- `.Style.SpiritLevel`: Nível bolha circular 2D com mira em cruz, anéis concêntricos, bolha translúcida com reflexo especular e destaque verde automático quando nivelado dentro de `.LevelTolerance(aDeg)`.
- `.Style.Horizon`: Horizonte artificial aeronáutico (céu azul / solo terracota rotacionados por `Roll` e deslocados por `Pitch`, escala de pitch `-30°..+30°`, arco de *bank angle* no topo e retículo fixo da aeronave).

### Métodos Fluentes
- `.Style.SpiritLevel` / `.Style.Horizon`
- `.Pitch(aDegrees)` / `.Roll(aDegrees)` / `.Tilt(aPitchDeg, aRollDeg)`
- `.MaxTilt(aDegrees)` (padrão `45°`)
- `.LevelTolerance(aDegrees)` (padrão `2°`)
- `.ShowReadout(True)`
- `IsLevel : Boolean`

## 3. Acelerômetro 3D & Força-G — `Widget.AccelerometerMeter` (`TNeoAccelerometerMeter`)

Unit: `NeoUI.Sensors.Widgets`

### Recursos
- Radar circular 2D de força-G com anéis de referência, mira, vetor da aceleração a partir do centro, esfera G e anel de pico máximo (`Peak G`).
- Três barras bidirecionais coloridas (`X`, `Y`, `Z` em `m/s²`) com eixo zero central e leitura total `|G|` e `Pico G`.

### Métodos Fluentes
- `.Acceleration(aX, aY, aZ)` (em `m/s²`)
- `.MaxG(aValue)` (padrão `2.5g`)
- `.ShowVector(True)` / `.ShowAxisBars(True)`
- `.ResetPeak`
- `TotalG : Single`

## 4. Giroscópio 3D — `Widget.GyroscopeMeter` (`TNeoGyroscopeMeter`)

Unit: `NeoUI.Sensors.Widgets`

### Recursos
- Indicador orbital de 3 anéis concêntricos (`Z Yaw` externo, `Y Roll` intermediário, `X Pitch` interno) com arcos direcionais proporcionais à velocidade angular e leitura total `ω` no centro.
- Barras bidirecionais `X (Pitch)`, `Y (Roll)` e `Z (Yaw)` com seleção de unidade via Mini-DSL `.UnitMode.RadPerSec` / `.UnitMode.DegPerSec`.

### Métodos Fluentes
- `.RotationRate(aX, aY, aZ)` (em `rad/s`)
- `.MaxRate(aRadPerSec)` (padrão `6.0 rad/s`)
- `.UnitMode.RadPerSec` / `.UnitMode.DegPerSec`
- `TotalSpeed : Single`
