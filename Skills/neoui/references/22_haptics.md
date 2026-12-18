# Vibração e Feedback Tátil (`Hardware.Haptics` / `NeoUI.Haptics`)

O NeoUI fornece uma DSL fluente para controle de vibração e feedback tátil em **Android (`VibrationEffect` / `Vibrator`)**, **iOS (`UIImpactFeedbackGenerator` / `UINotificationFeedbackGenerator` / `UISelectionFeedbackGenerator`)** e **Windows (no-op seguro)**.

> Fonte de verdade: `NeoUI.Haptics.pas`, `NeoUI.Haptics.Android.pas`, `NeoUI.Haptics.iOS.pas`, `NeoUI.Haptics.Windows.pas`, `NeoUI.Hardware.pas`, `NeoUI.Interfaces.pas`.
> Manual completo: `C:\Delphi\NeoUI\Manuais\NeoUI.Haptics.md`.

## Acesso
- Via **`NeoUI.Hardware`**: `Hardware.Haptics.*`
- Ou direto via **`NeoUI.Haptics`**: `Haptics.*`

## 1. Presets táteis prontos (1 linha)
```pascal
Hardware.Haptics.Tick;     // micro-toque de rolagem / seleção
Hardware.Haptics.Click;    // clique tátil nítido
Hardware.Haptics.Light;    // impacto leve
Hardware.Haptics.Medium;   // impacto médio
Hardware.Haptics.Heavy;    // impacto forte
Hardware.Haptics.Success;  // confirmação (padrão duplo)
Hardware.Haptics.Warning;  // alerta
Hardware.Haptics.Error;    // erro (padrão triplo firme)
```

## 2. Pulsos customizados, intensidade e frequência/nitidez
```pascal
Hardware.Haptics
   .Pulse(80)             // duração em ms
   .Intensity(0.85)       // 0.0 .. 1.0 (amplitude)
   .Sharpness(0.75)       // 0.0 (grave/suave) .. 1.0 (agudo/seco)
   .Play;

// Ou informando frequência aproximada em Hz (20..250 Hz -> Sharpness 0..1):
Hardware.Haptics
   .Pulse(60)
   .Intensity(0.90)
   .Frequency(180)
   .Play;
```

## 3. Sequências, rampas e repetição
```pascal
// Batimento cardíaco ("tum-tum ... tum-tum"):
Hardware.Haptics
   .Pulse(55, 0.90, 0.30)  // ms, intensidade, sharpness
   .Pause(90)
   .Pulse(40, 0.60, 0.25)
   .Pause(500)
   .RepeatCount(3)         // ou .Loop(True)
   .Play;

// Rampa de vibração (600 ms subindo de 15% a 100%):
Hardware.Haptics
   .Ramp(600, 0.15, 1.0)
   .Play;

// Parar vibração em andamento:
Hardware.Haptics.Stop;

// Verificar suporte do dispositivo:
If Hardware.Haptics.IsSupported Then ...
```

## Permissão no Android
- Adicione `<uses-permission android:name="android.permission.VIBRATE" />` no `AndroidManifest.template.xml` (permissão normal — não exibe diálogo ao usuário).
