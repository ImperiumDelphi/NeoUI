# 31. Instrumentos Visuais de Sensores (`Widget.Compass`, `Inclinometer`, `AccelerometerMeter`, `GyroscopeMeter`)

Widgets Skia 120fps (zero alocação no `Paint`, tema Light/Dark automático) para feedback visual dos sensores nativos em `NeoUI.Hardware`.

- `Widget.Compass` (`TNeoCompass` — `NeoUI.Compass`):
  - `.Mode.RotatingDial` / `.Mode.RotatingNeedle`
  - `.Bearing(aDeg)` (mola inercial pelo menor arco 359° ↔ 0°), `.MagneticField(aMicroTesla)`, `.ShowDegrees(True)`, `.ShowIntercardinals(True)`, `.ShowMagneticField(True)`
- `Widget.Inclinometer` (`TNeoInclinometer` — `NeoUI.Sensors.Widgets`):
  - `.Style.SpiritLevel` (nível bolha 2D com destaque verde quando `IsLevel`) / `.Style.Horizon` (horizonte artificial aeronáutico)
  - `.Pitch(aDeg)`, `.Roll(aDeg)`, `.Tilt(aPitch, aRoll)`, `.MaxTilt(45)`, `.LevelTolerance(2.0)`, `.ShowReadout(True)`
- `Widget.AccelerometerMeter` (`TNeoAccelerometerMeter` — `NeoUI.Sensors.Widgets`):
  - Radar 2D de força-G + vetor + anel de pico + barras bidirecionais `X/Y/Z` (`m/s²`)
  - `.Acceleration(aX, aY, aZ)`, `.MaxG(2.5)`, `.ShowVector(True)`, `.ShowAxisBars(True)`, `.ResetPeak`, `TotalG`
- `Widget.GyroscopeMeter` (`TNeoGyroscopeMeter` — `NeoUI.Sensors.Widgets`):
  - 3 anéis orbitais concêntricos (`Z`/`Y`/`X`) + barras bidirecionais + `ω`
  - `.RotationRate(aX, aY, aZ)`, `.MaxRate(6.0)`, `.UnitMode.RadPerSec` / `.UnitMode.DegPerSec`, `TotalSpeed`

Sempre inicie sensores em `DoShow` e pare em `DoHide`/`Destroy` (`OnChanged(Nil).Stop`), atualizando a UI via `TThread.Queue`.
