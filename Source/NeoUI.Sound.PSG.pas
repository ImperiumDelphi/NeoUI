{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Sound.PSG;

Interface

Uses
   System.SysUtils,
   System.Math;

Type
   { Gerador de Som Programável (PSG): onda quadrada + curva logarítmica +
     envelope de hardware (S0..15 / M1..65535) compatível com MSX BASIC. }
   TNeoPSGChannel = Record
   Private
      FSampleRate   : Single;
      FFrequency    : Single;
      FPhase        : Single;
      FGateOn       : Boolean;
      FVolume       : Integer;  // 0..15 fixo; 16 = envelope de hardware
      FFineVolume   : Single;   // 0..1
      FEnvShape     : Integer;  // 0..15
      FEnvPeriod    : Integer;  // 1..65535
      FEnvLevel     : Integer;  // 0..15
      FEnvStepDir   : Integer;  // +1 ou -1
      FEnvHolding   : Boolean;
      FEnvPhase     : Single;
      FEnvStepHz    : Single;
      Procedure UpdateEnvStepHz;
      Procedure TriggerEnvelope;
      Procedure StepEnvelope;
   Public
      Procedure Init(Const aSampleRate : Integer);
      Procedure SetVolume(Const aVol : Integer);
      Procedure SetFineVolume(Const aFine : Integer);
      Procedure SetEnvelopeShape(Const aShape : Integer);
      Procedure SetEnvelopePeriod(Const aPeriod : Integer);
      Procedure NoteOn(Const aFreq : Single; Const aTie : Boolean = False);
      Procedure NoteOff;
      Function  NextSample : Single;
   End;

Implementation

Const
   { Curva logarítmica clássica de 16 níveis (3 dB por degrau) }
   cPSGVolTable : Array[0..15] Of Single = (
      0.0000, 0.0156, 0.0221, 0.0313,
      0.0442, 0.0625, 0.0884, 0.1250,
      0.1768, 0.2500, 0.3536, 0.5000,
      0.7071, 0.8409, 0.9200, 1.0000
   );
   { Clock base PSG NTSC (1,7897725 MHz / 256) }
   cPSGEnvClock = 1789772.5 / 256.0;

{ TNeoPSGChannel }

Procedure TNeoPSGChannel.Init(Const aSampleRate : Integer);
Begin
FSampleRate := Max(8000, aSampleRate);
FFrequency  := 0;
FPhase      := 0;
FGateOn     := False;
FVolume     := 8;
FFineVolume := 1.0;
FEnvShape   := 0;
FEnvPeriod  := 2000;
FEnvLevel   := 15;
FEnvStepDir := -1;
FEnvHolding := False;
FEnvPhase   := 0;
UpdateEnvStepHz;
End;

Procedure TNeoPSGChannel.UpdateEnvStepHz;
Begin
{ 16 passos por ciclo de período do envelope }
FEnvStepHz := (cPSGEnvClock / Max(1, FEnvPeriod)) * 16.0;
End;

Procedure TNeoPSGChannel.TriggerEnvelope;
Var
   LAttack : Boolean;
Begin
LAttack := (FEnvShape And 4) <> 0;
If LAttack Then
   Begin
   FEnvLevel   := 0;
   FEnvStepDir := 1;
   End
Else
   Begin
   FEnvLevel   := 15;
   FEnvStepDir := -1;
   End;
FEnvHolding := False;
FEnvPhase   := 0;
End;

Procedure TNeoPSGChannel.StepEnvelope;
Var
   LContinue  : Boolean;
   LAttack    : Boolean;
   LAlternate : Boolean;
   LHold      : Boolean;
Begin
If FEnvHolding Then
   Exit;

FEnvLevel := FEnvLevel + FEnvStepDir;
If (FEnvLevel >= 0) And (FEnvLevel <= 15) Then
   Exit;

{ Atingiu o fim do ciclo de 16 níveis: aplica regras dos bits Continue/Attack/Alternate/Hold }
LContinue  := (FEnvShape And 8) <> 0;
LAttack    := (FEnvShape And 4) <> 0;
LAlternate := (FEnvShape And 2) <> 0;
LHold      := (FEnvShape And 1) <> 0;

If Not LContinue Then
   Begin
   FEnvLevel   := 0;
   FEnvHolding := True;
   Exit;
   End;

If LHold Then
   Begin
   If LAlternate Then
      Begin
      If LAttack Then
         FEnvLevel := 0
      Else
         FEnvLevel := 15;
      End
   Else
      Begin
      If LAttack Then
         FEnvLevel := 15
      Else
         FEnvLevel := 0;
      End;
   FEnvHolding := True;
   Exit;
   End;

If LAlternate Then
   Begin
   FEnvStepDir := -FEnvStepDir;
   If FEnvStepDir > 0 Then
      FEnvLevel := 0
   Else
      FEnvLevel := 15;
   End
Else
   Begin
   If LAttack Then
      FEnvLevel := 0
   Else
      FEnvLevel := 15;
   End;
End;

Procedure TNeoPSGChannel.SetVolume(Const aVol : Integer);
Begin
FVolume := EnsureRange(aVol, 0, 16);
End;

Procedure TNeoPSGChannel.SetFineVolume(Const aFine : Integer);
Begin
FFineVolume := EnsureRange(aFine, 0, 127) / 127.0;
End;

Procedure TNeoPSGChannel.SetEnvelopeShape(Const aShape : Integer);
Begin
FEnvShape := EnsureRange(aShape, 0, 15);
TriggerEnvelope;
End;

Procedure TNeoPSGChannel.SetEnvelopePeriod(Const aPeriod : Integer);
Begin
FEnvPeriod := EnsureRange(aPeriod, 1, 65535);
UpdateEnvStepHz;
End;

Procedure TNeoPSGChannel.NoteOn(Const aFreq : Single; Const aTie : Boolean);
Begin
FFrequency := aFreq;
FGateOn    := aFreq > 0;
If Not aTie Then
   Begin
   If FVolume = 16 Then
      TriggerEnvelope;
   End;
End;

Procedure TNeoPSGChannel.NoteOff;
Begin
FGateOn := False;
End;

Function TNeoPSGChannel.NextSample : Single;
Var
   LVolIdx : Integer;
   LWave   : Single;
Begin
If (Not FGateOn) Or (FFrequency <= 0) Then
   Exit(0);

{ Avança envelope de hardware quando em modo V16 }
If FVolume = 16 Then
   Begin
   FEnvPhase := FEnvPhase + (FEnvStepHz / FSampleRate);
   While FEnvPhase >= 1.0 Do
      Begin
      FEnvPhase := FEnvPhase - 1.0;
      StepEnvelope;
      End;
   LVolIdx := EnsureRange(FEnvLevel, 0, 15);
   End
Else
   LVolIdx := EnsureRange(FVolume, 0, 15);

If LVolIdx = 0 Then
   Exit(0);

{ Onda quadrada 50% duty }
FPhase := FPhase + (FFrequency / FSampleRate);
If FPhase >= 1.0 Then
   FPhase := FPhase - Trunc(FPhase);

If FPhase < 0.5 Then
   LWave := 1.0
Else
   LWave := -1.0;

Result := LWave * cPSGVolTable[LVolIdx] * FFineVolume * 0.35;
End;

End.
