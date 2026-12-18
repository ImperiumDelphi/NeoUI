{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Sound.FM;

Interface

Uses
   System.SysUtils,
   System.Math,
   NeoUI.Interfaces;

Type
   TNeoFMRawPatch = Array[0..7] Of Byte;

   TNeoFMOperatorParams = Record
      Mult      : Byte;    // 0..15 (0 = 0.5x, 1..15 = 1x..15x)
      Attack    : Byte;    // 0..15 (maior = mais rápido)
      Decay     : Byte;    // 0..15
      Sustain   : Byte;    // 0..15 (0 = mais alto, 15 = silêncio)
      Release   : Byte;    // 0..15
      HalfSine  : Boolean; // True = meia-senoide, False = senoide completa
      Sustained : Boolean; // True = mantém nível de sustain enquanto tecla ativa
      Vibrato   : Boolean;
      Tremolo   : Boolean;
   End;

   TNeoFMPatch = Record
      Modulator : TNeoFMOperatorParams;
      Carrier   : TNeoFMOperatorParams;
      ModLevel  : Byte;    // 0..63 (0 = modulação máxima, 63 = sem modulação)
      Feedback  : Byte;    // 0..7
      Class Function FromRaw(Const aBytes : TNeoFMRawPatch) : TNeoFMPatch; Static;
      Function ToRaw : TNeoFMRawPatch;
   End;

   { Banco global de patches FM (@0..@255): @1..@15 são os 15 timbres FM clássicos }
   TNeoFMPatchBank = Class
   Private
      Class Var FPatches : Array[0..255] Of TNeoFMPatch;
      Class Var FReady   : Boolean;
      Class Procedure EnsureInit;
   Public
      Class Function  GetPatch(Const aIndex : Integer) : TNeoFMPatch; Static;
      Class Procedure SetPatch(Const aIndex : Integer; Const aPatch : TNeoFMPatch); Static;
      Class Procedure SetRawByte(Const aPatchIndex, aRegIndex : Integer; Const aValue : Byte); Static;
   End;

   TNeoFMEnvStage = (fesOff, fesAttack, fesDecay, fesSustain, fesRelease);

   { Canal de síntese FM de 2 operadores (Modulador -> Portadora) }
   TNeoFMVoice = Record
   Private
      FSampleRate  : Single;
      FFrequency   : Single;
      FVolume      : Single;
      FFineVolume  : Single;
      FPatch       : TNeoFMPatch;
      FModPhase    : Single;
      FCarPhase    : Single;
      FModPrev1    : Single;
      FModPrev2    : Single;
      FModEnv      : Single;
      FCarEnv      : Single;
      FModStage    : TNeoFMEnvStage;
      FCarStage    : TNeoFMEnvStage;
      FLfoPhase    : Single;
      FGateOn      : Boolean;
      Class Function MultFactor(Const aMult : Byte) : Single; Static;
      Class Function AttackStep(Const aRate : Byte; Const aSampleRate : Single) : Single; Static;
      Class Function DecayStep(Const aRate : Byte; Const aSampleRate : Single) : Single; Static;
      Procedure StepEnv(Var aEnv : Single; Var aStage : TNeoFMEnvStage; Const aOp : TNeoFMOperatorParams);
   Public
      Procedure Init(Const aSampleRate : Integer);
      Procedure SetPatch(Const aPatch : TNeoFMPatch);
      Procedure SetVolume(Const aVol : Integer);
      Procedure SetFineVolume(Const aFine : Integer);
      Procedure NoteOn(Const aFreq : Single; Const aTie : Boolean = False);
      Procedure NoteOff;
      Function  IsActive : Boolean;
      Function  NextSample : Single;
   End;

   { Sintetizador de percussão FM de 5 peças (Bumbo, Caixa, Hi-Hat, Prato, Tom) }
   TNeoFMRhythm = Record
   Private
      FSampleRate : Single;
      FVolume     : Single;
      FFineVolume : Single;
      FLfsr       : Cardinal;
      { Bumbo (Bass Drum) }
      FBdEnv      : Single;
      FBdPhase    : Single;
      FBdFreq     : Single;
      { Caixa (Snare) }
      FSdEnv      : Single;
      FSdPhase    : Single;
      { Hi-Hat }
      FHhEnv      : Single;
      FHhPhase1   : Single;
      FHhPhase2   : Single;
      { Prato (Top Cymbal) }
      FCyEnv      : Single;
      FCyPhase1   : Single;
      FCyPhase2   : Single;
      { Tom }
      FTmEnv      : Single;
      FTmPhase    : Single;
      FTmFreq     : Single;
      Function NextNoise : Single;
   Public
      Procedure Init(Const aSampleRate : Integer);
      Procedure SetVolume(Const aVol : Integer);
      Procedure SetFineVolume(Const aFine : Integer);
      Procedure Trigger(Const aPieces : TNeoSoundRhythmPieces);
      Function  IsActive : Boolean;
      Function  NextSample : Single;
   End;

Implementation

Const
   cLutSize = 2048;
   cLutMask = cLutSize - 1;

   { Tabela dos 15 timbres FM clássicos (8 bytes por instrumento) + @0 customizável }
   cClassicPatches : Array[0..15] Of TNeoFMRawPatch = (
      ($21, $01, $18, $06, $E4, $C4, $25, $25), // @0  Custom (Electric Bell/Piano padrão)
      ($71, $61, $1E, $17, $D0, $78, $00, $17), // @1  Violin
      ($13, $41, $1A, $0D, $D8, $F7, $23, $13), // @2  Guitar
      ($13, $01, $99, $00, $F2, $C4, $11, $23), // @3  Piano
      ($31, $61, $0E, $07, $A8, $64, $70, $27), // @4  Flute
      ($32, $21, $1E, $06, $E0, $76, $00, $28), // @5  Clarinet
      ($31, $22, $16, $05, $E0, $71, $00, $18), // @6  Oboe
      ($21, $61, $1D, $07, $82, $81, $10, $07), // @7  Trumpet
      ($23, $21, $2D, $14, $A2, $72, $00, $07), // @8  Organ
      ($61, $61, $1B, $06, $64, $65, $10, $17), // @9  Horn
      ($41, $61, $0B, $18, $85, $F7, $71, $07), // @10 Synthesizer
      ($13, $01, $83, $11, $FA, $E4, $10, $04), // @11 Harpsichord
      ($17, $C1, $24, $07, $F8, $F8, $22, $12), // @12 Vibraphone
      ($61, $50, $0C, $05, $C2, $F5, $20, $42), // @13 Synth Bass
      ($01, $01, $55, $03, $C9, $95, $03, $02), // @14 Acoustic Bass
      ($61, $41, $89, $03, $F1, $E4, $40, $13)  // @15 Electric Guitar
   );

   cFMVolTable : Array[0..15] Of Single = (
      0.0000, 0.0316, 0.0447, 0.0631,
      0.0891, 0.1259, 0.1778, 0.2512,
      0.3548, 0.5012, 0.6310, 0.7079,
      0.7943, 0.8913, 0.9441, 1.0000
   );

Var
   GSineLut     : Array[0..cLutSize - 1] Of Single;
   GHalfSineLut : Array[0..cLutSize - 1] Of Single;
   GLutReady    : Boolean = False;

Procedure EnsureLut;
Var
   I     : Integer;
   LAng  : Double;
   LSin  : Double;
Begin
If GLutReady Then
   Exit;
For I := 0 To cLutSize - 1 Do
   Begin
   LAng := (2.0 * Pi * I) / cLutSize;
   LSin := Sin(LAng);
   GSineLut[I] := LSin;
   If LSin > 0 Then
      GHalfSineLut[I] := LSin
   Else
      GHalfSineLut[I] := 0.0;
   End;
GLutReady := True;
End;

Function SampleWave(Const aPhase : Single; Const aHalfSine : Boolean) : Single; Inline;
Var
   LIdx : Integer;
Begin
LIdx := Trunc(aPhase * cLutSize) And cLutMask;
If aHalfSine Then
   Result := GHalfSineLut[LIdx]
Else
   Result := GSineLut[LIdx];
End;

{ TNeoFMPatch }

Class Function TNeoFMPatch.FromRaw(Const aBytes : TNeoFMRawPatch) : TNeoFMPatch;
Begin
Result := Default(TNeoFMPatch);
{ Byte 0: Modulator (AM, VIB, EG, KSR, MULT[3..0]) }
Result.Modulator.Tremolo   := (aBytes[0] And $80) <> 0;
Result.Modulator.Vibrato   := (aBytes[0] And $40) <> 0;
Result.Modulator.Sustained := (aBytes[0] And $20) <> 0;
Result.Modulator.Mult      := aBytes[0] And $0F;

{ Byte 1: Carrier (AM, VIB, EG, KSR, MULT[3..0]) }
Result.Carrier.Tremolo     := (aBytes[1] And $80) <> 0;
Result.Carrier.Vibrato     := (aBytes[1] And $40) <> 0;
Result.Carrier.Sustained   := (aBytes[1] And $20) <> 0;
Result.Carrier.Mult        := aBytes[1] And $0F;

{ Byte 2: Modulator KSL[7..6] + TL[5..0] }
Result.ModLevel            := aBytes[2] And $3F;

{ Byte 3: Carrier KSL[7..6], DC[4], DM[3], FB[2..0] }
Result.Carrier.HalfSine    := (aBytes[3] And $10) <> 0;
Result.Modulator.HalfSine  := (aBytes[3] And $08) <> 0;
Result.Feedback            := aBytes[3] And $07;

{ Byte 4: Modulator AR[7..4], DR[3..0] }
Result.Modulator.Attack    := (aBytes[4] Shr 4) And $0F;
Result.Modulator.Decay     := aBytes[4] And $0F;

{ Byte 5: Carrier AR[7..4], DR[3..0] }
Result.Carrier.Attack      := (aBytes[5] Shr 4) And $0F;
Result.Carrier.Decay       := aBytes[5] And $0F;

{ Byte 6: Modulator SL[7..4], RR[3..0] }
Result.Modulator.Sustain   := (aBytes[6] Shr 4) And $0F;
Result.Modulator.Release   := aBytes[6] And $0F;

{ Byte 7: Carrier SL[7..4], RR[3..0] }
Result.Carrier.Sustain     := (aBytes[7] Shr 4) And $0F;
Result.Carrier.Release     := aBytes[7] And $0F;
End;

Function TNeoFMPatch.ToRaw : TNeoFMRawPatch;
Begin
Result[0] := (Modulator.Mult And $0F);
If Modulator.Sustained Then Result[0] := Result[0] Or $20;
If Modulator.Vibrato   Then Result[0] := Result[0] Or $40;
If Modulator.Tremolo   Then Result[0] := Result[0] Or $80;

Result[1] := (Carrier.Mult And $0F);
If Carrier.Sustained Then Result[1] := Result[1] Or $20;
If Carrier.Vibrato   Then Result[1] := Result[1] Or $40;
If Carrier.Tremolo   Then Result[1] := Result[1] Or $80;

Result[2] := ModLevel And $3F;

Result[3] := Feedback And $07;
If Modulator.HalfSine Then Result[3] := Result[3] Or $08;
If Carrier.HalfSine   Then Result[3] := Result[3] Or $10;

Result[4] := ((Modulator.Attack And $0F) Shl 4) Or (Modulator.Decay And $0F);
Result[5] := ((Carrier.Attack And $0F) Shl 4) Or (Carrier.Decay And $0F);
Result[6] := ((Modulator.Sustain And $0F) Shl 4) Or (Modulator.Release And $0F);
Result[7] := ((Carrier.Sustain And $0F) Shl 4) Or (Carrier.Release And $0F);
End;

{ TNeoFMPatchBank }

Class Procedure TNeoFMPatchBank.EnsureInit;
Var
   I : Integer;
Begin
If FReady Then
   Exit;
For I := 0 To 15 Do
   FPatches[I] := TNeoFMPatch.FromRaw(cClassicPatches[I]);
For I := 16 To 255 Do
   FPatches[I] := FPatches[0];
FReady := True;
End;

Class Function TNeoFMPatchBank.GetPatch(Const aIndex : Integer) : TNeoFMPatch;
Begin
EnsureInit;
Result := FPatches[EnsureRange(aIndex, 0, 255)];
End;

Class Procedure TNeoFMPatchBank.SetPatch(Const aIndex : Integer; Const aPatch : TNeoFMPatch);
Begin
EnsureInit;
FPatches[EnsureRange(aIndex, 0, 255)] := aPatch;
End;

Class Procedure TNeoFMPatchBank.SetRawByte(Const aPatchIndex, aRegIndex : Integer; Const aValue : Byte);
Var
   LRaw : TNeoFMRawPatch;
   LIdx : Integer;
Begin
EnsureInit;
If (aRegIndex < 0) Or (aRegIndex > 7) Then
   Exit;
LIdx := EnsureRange(aPatchIndex, 0, 255);
LRaw := FPatches[LIdx].ToRaw;
LRaw[aRegIndex] := aValue;
FPatches[LIdx] := TNeoFMPatch.FromRaw(LRaw);
End;

{ TNeoFMVoice }

Class Function TNeoFMVoice.MultFactor(Const aMult : Byte) : Single;
Const
   cMultTable : Array[0..15] Of Single = (
      0.5, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0,
      8.0, 9.0, 10.0, 10.0, 12.0, 12.0, 15.0, 15.0
   );
Begin
Result := cMultTable[aMult And $0F];
End;

Class Function TNeoFMVoice.AttackStep(Const aRate : Byte; Const aSampleRate : Single) : Single;
Var
   LSec : Single;
Begin
If aRate = 0 Then
   Exit(0.0);
If aRate >= 15 Then
   Exit(1.0);
{ Curva exponencial de tempo de ataque: ~2.5s (1) até ~0.002s (14) }
LSec := 2.6 * Power(0.58, aRate - 1);
Result := 1.0 / Max(1.0, LSec * aSampleRate);
End;

Class Function TNeoFMVoice.DecayStep(Const aRate : Byte; Const aSampleRate : Single) : Single;
Var
   LSec : Single;
Begin
If aRate = 0 Then
   Exit(0.0);
If aRate >= 15 Then
   Exit(1.0 / Max(1.0, 0.006 * aSampleRate));
{ Curva exponencial de decaimento/release: ~6.0s (1) até ~0.012s (14) }
LSec := 6.0 * Power(0.62, aRate - 1);
Result := 1.0 / Max(1.0, LSec * aSampleRate);
End;

Procedure TNeoFMVoice.Init(Const aSampleRate : Integer);
Begin
EnsureLut;
FSampleRate := Max(8000, aSampleRate);
FFrequency  := 0;
FVolume     := cFMVolTable[12];
FFineVolume := 1.0;
FPatch      := TNeoFMPatchBank.GetPatch(3); // Piano por padrão
FModPhase   := 0;
FCarPhase   := 0;
FModPrev1   := 0;
FModPrev2   := 0;
FModEnv     := 0;
FCarEnv     := 0;
FModStage   := TNeoFMEnvStage.fesOff;
FCarStage   := TNeoFMEnvStage.fesOff;
FLfoPhase   := 0;
FGateOn     := False;
End;

Procedure TNeoFMVoice.SetPatch(Const aPatch : TNeoFMPatch);
Begin
FPatch := aPatch;
End;

Procedure TNeoFMVoice.SetVolume(Const aVol : Integer);
Begin
FVolume := cFMVolTable[EnsureRange(aVol, 0, 15)];
End;

Procedure TNeoFMVoice.SetFineVolume(Const aFine : Integer);
Begin
FFineVolume := EnsureRange(aFine, 0, 127) / 127.0;
End;

Procedure TNeoFMVoice.NoteOn(Const aFreq : Single; Const aTie : Boolean);
Begin
FFrequency := aFreq;
FGateOn    := aFreq > 0;
If Not FGateOn Then
   Exit;
If Not aTie Then
   Begin
   FModPhase := 0;
   FCarPhase := 0;
   FModPrev1 := 0;
   FModPrev2 := 0;
   If FPatch.Modulator.Attack >= 15 Then
      Begin
      FModEnv   := 1.0;
      FModStage := TNeoFMEnvStage.fesDecay;
      End
   Else
      Begin
      FModEnv   := 0.0;
      FModStage := TNeoFMEnvStage.fesAttack;
      End;
   If FPatch.Carrier.Attack >= 15 Then
      Begin
      FCarEnv   := 1.0;
      FCarStage := TNeoFMEnvStage.fesDecay;
      End
   Else
      Begin
      FCarEnv   := 0.0;
      FCarStage := TNeoFMEnvStage.fesAttack;
      End;
   End;
End;

Procedure TNeoFMVoice.NoteOff;
Begin
FGateOn := False;
If FModStage <> TNeoFMEnvStage.fesOff Then
   FModStage := TNeoFMEnvStage.fesRelease;
If FCarStage <> TNeoFMEnvStage.fesOff Then
   FCarStage := TNeoFMEnvStage.fesRelease;
End;

Function TNeoFMVoice.IsActive : Boolean;
Begin
Result := (FCarStage <> TNeoFMEnvStage.fesOff) And (FCarEnv > 0.0005);
End;

Procedure TNeoFMVoice.StepEnv(Var aEnv : Single; Var aStage : TNeoFMEnvStage; Const aOp : TNeoFMOperatorParams);
Var
   LSustainLevel : Single;
   LStep         : Single;
Begin
LSustainLevel := Power(10.0, -(aOp.Sustain * 3.0) / 20.0);
If aOp.Sustain >= 15 Then
   LSustainLevel := 0.0;

Case aStage Of
   TNeoFMEnvStage.fesAttack :
      Begin
      aEnv := aEnv + AttackStep(aOp.Attack, FSampleRate);
      If aEnv >= 1.0 Then
         Begin
         aEnv   := 1.0;
         aStage := TNeoFMEnvStage.fesDecay;
         End;
      End;

   TNeoFMEnvStage.fesDecay :
      Begin
      LStep := DecayStep(aOp.Decay, FSampleRate);
      If LStep > 0 Then
         aEnv := aEnv - (LStep * (0.25 + 0.75 * aEnv));
      If aEnv <= LSustainLevel Then
         Begin
         aEnv := LSustainLevel;
         If aOp.Sustained Then
            aStage := TNeoFMEnvStage.fesSustain
         Else
            aStage := TNeoFMEnvStage.fesRelease;
         End;
      End;

   TNeoFMEnvStage.fesSustain :
      Begin
      If Not FGateOn Then
         aStage := TNeoFMEnvStage.fesRelease;
      End;

   TNeoFMEnvStage.fesRelease :
      Begin
      LStep := DecayStep(Max(Byte(3), aOp.Release), FSampleRate);
      aEnv  := aEnv - (LStep * (0.20 + 0.80 * aEnv));
      If aEnv <= 0.0005 Then
         Begin
         aEnv   := 0.0;
         aStage := TNeoFMEnvStage.fesOff;
         End;
      End;
   End;
End;

Function TNeoFMVoice.NextSample : Single;
Var
   LFreq        : Single;
   LVib         : Single;
   LAm          : Single;
   LFbScale     : Single;
   LFb          : Single;
   LModIndex    : Single;
   LModOut      : Single;
   LCarOut      : Single;
   LModPhaseEff : Single;
   LCarPhaseEff : Single;
Begin
If (FCarStage = TNeoFMEnvStage.fesOff) Or (FFrequency <= 0) Then
   Exit(0.0);

StepEnv(FModEnv, FModStage, FPatch.Modulator);
StepEnv(FCarEnv, FCarStage, FPatch.Carrier);
If FCarStage = TNeoFMEnvStage.fesOff Then
   Exit(0.0);

{ LFO suave (~6.1 Hz vibrato / ~3.7 Hz tremolo) }
FLfoPhase := FLfoPhase + (6.1 / FSampleRate);
If FLfoPhase >= 1.0 Then
   FLfoPhase := FLfoPhase - 1.0;

LVib := 1.0;
If FPatch.Carrier.Vibrato Or FPatch.Modulator.Vibrato Then
   LVib := 1.0 + (SampleWave(FLfoPhase, False) * 0.008);

LAm := 1.0;
If FPatch.Carrier.Tremolo Then
   LAm := 1.0 - ((SampleWave(FLfoPhase * 0.6, False) * 0.5 + 0.5) * 0.12);

LFreq := FFrequency * LVib;

{ Avança fases do modulador e da portadora }
FModPhase := FModPhase + ((LFreq * MultFactor(FPatch.Modulator.Mult)) / FSampleRate);
If FModPhase >= 1.0 Then
   FModPhase := FModPhase - Trunc(FModPhase);

FCarPhase := FCarPhase + ((LFreq * MultFactor(FPatch.Carrier.Mult)) / FSampleRate);
If FCarPhase >= 1.0 Then
   FCarPhase := FCarPhase - Trunc(FCarPhase);

{ Self-feedback do modulador }
If FPatch.Feedback > 0 Then
   Begin
   LFbScale := Power(2.0, FPatch.Feedback - 7) * 0.5;
   LFb      := (FModPrev1 + FModPrev2) * 0.5 * LFbScale;
   End
Else
   LFb := 0.0;

LModPhaseEff := FModPhase + LFb;
If LModPhaseEff < 0 Then
   LModPhaseEff := LModPhaseEff - Floor(LModPhaseEff);

{ Índice de modulação derivado de ModLevel (0.75 dB por degrau) }
LModIndex := Power(10.0, -(FPatch.ModLevel * 0.75) / 20.0) * 1.45;
LModOut   := SampleWave(LModPhaseEff, FPatch.Modulator.HalfSine) * FModEnv * LModIndex;

FModPrev2 := FModPrev1;
FModPrev1 := LModOut;

{ Portadora modulada em fase pelo modulador }
LCarPhaseEff := FCarPhase + LModOut;
If LCarPhaseEff < 0 Then
   LCarPhaseEff := LCarPhaseEff - Floor(LCarPhaseEff);

LCarOut := SampleWave(LCarPhaseEff, FPatch.Carrier.HalfSine) * FCarEnv * LAm;
Result  := LCarOut * FVolume * FFineVolume * 0.42;
End;

{ TNeoFMRhythm }

Procedure TNeoFMRhythm.Init(Const aSampleRate : Integer);
Begin
EnsureLut;
FSampleRate := Max(8000, aSampleRate);
FVolume     := cFMVolTable[13];
FFineVolume := 1.0;
FLfsr       := $ACE1;
FBdEnv      := 0;
FSdEnv      := 0;
FHhEnv      := 0;
FCyEnv      := 0;
FTmEnv      := 0;
End;

Procedure TNeoFMRhythm.SetVolume(Const aVol : Integer);
Begin
FVolume := cFMVolTable[EnsureRange(aVol, 0, 15)];
End;

Procedure TNeoFMRhythm.SetFineVolume(Const aFine : Integer);
Begin
FFineVolume := EnsureRange(aFine, 0, 127) / 127.0;
End;

Function TNeoFMRhythm.NextNoise : Single;
Var
   LBit : Cardinal;
Begin
LBit  := ((FLfsr Shr 0) Xor (FLfsr Shr 2) Xor (FLfsr Shr 3) Xor (FLfsr Shr 5)) And 1;
FLfsr := (FLfsr Shr 1) Or (LBit Shl 15);
If (FLfsr And 1) <> 0 Then
   Result := 1.0
Else
   Result := -1.0;
End;

Procedure TNeoFMRhythm.Trigger(Const aPieces : TNeoSoundRhythmPieces);
Begin
If TNeoSoundRhythmPiece.srpBassDrum In aPieces Then
   Begin
   FBdEnv   := 1.0;
   FBdPhase := 0;
   FBdFreq  := 165.0;
   End;
If TNeoSoundRhythmPiece.srpSnare In aPieces Then
   Begin
   FSdEnv   := 1.0;
   FSdPhase := 0;
   End;
If TNeoSoundRhythmPiece.srpHiHat In aPieces Then
   Begin
   FHhEnv    := 1.0;
   FHhPhase1 := 0;
   FHhPhase2 := 0;
   End;
If TNeoSoundRhythmPiece.srpCymbal In aPieces Then
   Begin
   FCyEnv    := 1.0;
   FCyPhase1 := 0;
   FCyPhase2 := 0;
   End;
If TNeoSoundRhythmPiece.srpTom In aPieces Then
   Begin
   FTmEnv   := 1.0;
   FTmPhase := 0;
   FTmFreq  := 240.0;
   End;
End;

Function TNeoFMRhythm.IsActive : Boolean;
Begin
Result := (FBdEnv > 0.001) Or (FSdEnv > 0.001) Or (FHhEnv > 0.001) Or
          (FCyEnv > 0.001) Or (FTmEnv > 0.001);
End;

Function TNeoFMRhythm.NextSample : Single;
Var
   LSum   : Single;
   LNoise : Single;
   LMetal : Single;
Begin
LSum   := 0.0;
LNoise := NextNoise;

{ Bumbo: senoide com queda rápida de pitch 165 Hz -> 48 Hz }
If FBdEnv > 0.001 Then
   Begin
   FBdPhase := FBdPhase + (FBdFreq / FSampleRate);
   If FBdPhase >= 1.0 Then FBdPhase := FBdPhase - 1.0;
   LSum    := LSum + (SampleWave(FBdPhase, False) * FBdEnv * 0.95);
   FBdFreq := 48.0 + ((FBdFreq - 48.0) * 0.9978);
   FBdEnv  := FBdEnv * 0.99935;
   End;

{ Caixa: corpo tonal ~190 Hz + ruído crisp }
If FSdEnv > 0.001 Then
   Begin
   FSdPhase := FSdPhase + (190.0 / FSampleRate);
   If FSdPhase >= 1.0 Then FSdPhase := FSdPhase - 1.0;
   LSum   := LSum + ((SampleWave(FSdPhase, False) * 0.35 + LNoise * 0.65) * FSdEnv * 0.72);
   FSdEnv := FSdEnv * 0.9992;
   End;

{ Hi-Hat: anel metálico FM + ruído curto }
If FHhEnv > 0.001 Then
   Begin
   FHhPhase1 := FHhPhase1 + (3170.0 / FSampleRate);
   If FHhPhase1 >= 1.0 Then FHhPhase1 := FHhPhase1 - 1.0;
   FHhPhase2 := FHhPhase2 + (4730.0 / FSampleRate);
   If FHhPhase2 >= 1.0 Then FHhPhase2 := FHhPhase2 - 1.0;
   LMetal := SampleWave(FHhPhase1, False) * SampleWave(FHhPhase2, False);
   LSum   := LSum + ((LMetal * 0.45 + LNoise * 0.55) * FHhEnv * 0.42);
   FHhEnv := FHhEnv * 0.9978;
   End;

{ Prato: shimmer metálico mais longo }
If FCyEnv > 0.001 Then
   Begin
   FCyPhase1 := FCyPhase1 + (2850.0 / FSampleRate);
   If FCyPhase1 >= 1.0 Then FCyPhase1 := FCyPhase1 - 1.0;
   FCyPhase2 := FCyPhase2 + (4190.0 / FSampleRate);
   If FCyPhase2 >= 1.0 Then FCyPhase2 := FCyPhase2 - 1.0;
   LMetal := SampleWave(FCyPhase1, False) * SampleWave(FCyPhase2, False);
   LSum   := LSum + ((LMetal * 0.55 + LNoise * 0.45) * FCyEnv * 0.45);
   FCyEnv := FCyEnv * 0.99965;
   End;

{ Tom: senoide com queda de pitch 240 Hz -> 110 Hz }
If FTmEnv > 0.001 Then
   Begin
   FTmPhase := FTmPhase + (FTmFreq / FSampleRate);
   If FTmPhase >= 1.0 Then FTmPhase := FTmPhase - 1.0;
   LSum    := LSum + (SampleWave(FTmPhase, False) * FTmEnv * 0.75);
   FTmFreq := 110.0 + ((FTmFreq - 110.0) * 0.9988);
   FTmEnv  := FTmEnv * 0.99945;
   End;

Result := LSum * FVolume * FFineVolume * 0.45;
End;

End.
