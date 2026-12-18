# Áudio Procedural e MML (`NeoUI.Sound`)

O NeoUI inclui um motor de áudio **100% em Pascal puro** (`uses NeoUI.Sound`), sem arquivos `.mp3`/`.wav` externos e sem bibliotecas de terceiros, rodando em **Windows (`waveOut`)**, **Android (`AudioTrack`)** e **iOS (`AudioQueue`)**.

> Fonte de verdade: `NeoUI.Sound.pas`, `NeoUI.Sound.Engine.pas`, `NeoUI.Sound.MML.pas`, `NeoUI.Sound.FM.pas`, `NeoUI.Sound.PSG.pas`, `NeoUI.Sound.Output.*.pas`, `NeoUI.Interfaces.pas`.
> Manual completo do usuário: `C:\Delphi\NeoUI\Manuais\NeoUI.Sound.md`.

## Arquitetura e Performance
- **Thread dedicada de áudio:** toda a síntese PCM (44,1 kHz, 16-bit estéreo) roda fora da main thread — **0% de impacto nas animações VSync / Skia**.
- **0% de CPU em silêncio:** a thread dorme em `TEvent` quando não há áudio ativo.
- **Canais ilimitados + polifonia global:** misture livremente canais **FM**, **PSG** e **Percussão**, com múltiplas reproduções sobrepostas (ex.: trilha em loop + efeitos de UI por cima) e *soft limiter* na saída.
- **Estéreo por canal via mini-DSL:** a string MML permanece pura (100% compatível com MML clássica `PLAY` + extensões FM), enquanto o posicionamento estéreo é definido por canal com `.Left`, `.Right`, `.Both` ou `.Pan(-1.0..1.0)`.

## Facade Fluente `Sound`

### 1. Reprodução rápida (1 linha)
```pascal
Uses NeoUI.Sound;

Sound.Play('@3 T150 O5 L16 C E G > C4');          // motor FM (padrão Both)
Sound.PSG.Play('S0 M6000 V16 T160 O5 L16 C E G > C'); // motor PSG
```

### 2. Multi-canal com estéreo independente por canal
```pascal
Sound.FM
   .Tempo(132)
   .Channel('@3  V12 Q7 O4 L8 C E G B > C4').Left     // 100% esquerda
   .Channel('@15 V11 Q7 O4 L8 E G B > D E4').Right    // 100% direita
   .Channel('@13 V10 O2 L4 C G C2').Both              // centro (ambos)
   .Channel('@4  V10 O5 L8 G E C2').Pan(-0.4)         // balanço intermediário (-1..+1)
   .Rhythm('L8 B H S H B B S H').Both                 // percussão FM dedicada
   .Play;
```

### 3. Arrays MML clássicos e fila sequencial (`.Queue`)
```pascal
// PSG clássico (N canais, todos em Both por padrão):
Sound.PSG.Play([LCh1, LCh2, LCh3]);

// FM clássico com 7º canal (índice 6) como ritmo:
Sound.FM.RhythmMode(True).Play([LCh1, LCh2, LCh3, LCh4, LCh5, LCh6, LRhythm]);

// Fila preservando estado (O, L, T, V, @) entre frases:
Sound.FM
   .Queue(['@3 O4 L8 C D E F', '@13 O2 L4 C G'])
   .Queue(['G A B > C', 'C2'])
   .Play;
```

### 4. Loop, Repetição, Tag, Callback e Fade-Out
```pascal
Sound.FM
   .Tag('bgm')
   .Loop(True)              // ou .RepeatCount(3)
   .Channel('@11 V12 O5 ...').Pan(-0.45)
   .Channel('@13 V11 O2 ...').Both
   .OnFinished(             // executado na thread principal (UI)
      Procedure
      Begin
      // ação ao encerrar
      End)
   .Play;

// Controle por tag (não interrompe efeitos de UI tocando por cima):
If Sound.IsPlaying('bgm') Then
   Sound.FadeOut('bgm', 800);  // fade suave em 800 ms
Sound.Stop('bgm');             // parada imediata por tag

// Controle global:
Sound.MasterVolume(0.85);      // 0.0 .. 1.0
Sound.FadeOut(500);            // fade-out em todas as sequências
Sound.StopAll;                 // silencia tudo imediatamente
```

### 5. Instrumentos FM via mini-DSL (sem decorar `@1..@15`)
```pascal
Sound.Instrument.Vibraphone.Play('T180 O5 L16 E G > C4');
// Disponíveis: Custom (@0), Violin (@1), Guitar (@2), Piano (@3), Flute (@4),
// Clarinet (@5), Oboe (@6), Trumpet (@7), Organ (@8), Horn (@9), Synth (@10),
// Harpsichord (@11), Vibraphone (@12), SynthBass (@13), AcousticBass (@14),
// ElectricGuitar (@15).
```

### 6. Patches FM customizados (`@0` e `@16..@255`)
```pascal
// Via DSL:
Sound.Voice(0)
   .Carrier.Mult(1).Attack(12).Decay(4).Sustain(2).Release(5).Done
   .Modulator.Mult(2).Level(28).Feedback(3).Attack(14).Decay(6).Done
   .Save;

// Via 8 bytes crus (compatível com patches FM clássicos):
Sound.Voice(16).Raw([$21, $01, $1C, $07, $F4, $C4, $25, $25]).Save;
```

### 7. Presets de UI integrados (cacheados em PCM após o 1º disparo)
```pascal
Sound.UI.Tap.Play;
Sound.UI.Success.Play;
Sound.UI.Error.Play;
Sound.UI.Warning.Play;
Sound.UI.Notification.Play;
Sound.UI.CashIn.Play;          // também aceita .Left / .Right / .Both / .Pan(...)
```

## Referência Rápida MML
- **Notas:** `A`..`G` (`#`/`+` sustenido, `-` bemol, duração `1..64`, pontos `.` `..` `...`), `N0..96` (nota absoluta), `R`/`P` (pausa), `&`/`_` (ligadura).
- **Estrutura:** `O1..8` (oitava, default 4), `>`/`<`, `L1..64` (duração padrão, default 4), `T32..255` (BPM, default 120), `Q1..8` (gate/articulação, default 8).
- **Volume e Envelope PSG:** `V0..15` (fixo), `V16` (ativa envelope de hardware), `S0..15` (16 curvas de envelope), `M1..65535` (período do envelope).
- **FM e Ritmo:** `@0..255` (timbre), `@V0..127` (volume fino), `Y0..7,<val>` (altera byte do patch `@0` em tempo real), percussão `B` (Bumbo), `S` (Caixa), `H` (Hi-Hat), `C` (Prato), `M` (Tom) — aceita simultâneos como `BC`, `BS`, `BH`.
