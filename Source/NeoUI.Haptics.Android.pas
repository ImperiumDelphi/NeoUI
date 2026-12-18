{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Haptics.Android;

Interface

{$IFDEF ANDROID}

Uses
   System.SysUtils,
   System.Math,
   System.Generics.Collections,
   Androidapi.Helpers,
   Androidapi.JNIBridge,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Os,
   Androidapi.JNI.JavaTypes,
   NeoUI.Interfaces;

Type
   TNeoAndroidHapticsProvider = Class(TInterfacedObject, INeoHapticsProvider)
   Private
      FVibrator : JVibrator;
      Function  EnsureVibrator : Boolean;
      Function  ApiLevel : Integer;
      Procedure AppendStep(Const aStep : TNeoHapticStep;
         Const aTimings : TList<Int64>; Const aAmps : TList<Integer>);
      Procedure VibrateWaveform(Const aTimings : TList<Int64>;
         Const aAmps : TList<Integer>; Const aRepeat : Integer);
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Function  IsSupported : Boolean;
      Procedure PlayPreset(Const aPreset : TNeoHapticPreset);
      Procedure PlayPattern(Const aSteps : TArray<TNeoHapticStep>; Const aLoop : Boolean; Const aRepeatCount : Integer);
      Procedure Stop;
   End;

{$ENDIF}

Implementation

{$IFDEF ANDROID}

{ TNeoAndroidHapticsProvider }

Constructor TNeoAndroidHapticsProvider.Create;
Begin
Inherited Create;
FVibrator := Nil;
End;

Destructor TNeoAndroidHapticsProvider.Destroy;
Begin
Stop;
FVibrator := Nil;
Inherited Destroy;
End;

Function TNeoAndroidHapticsProvider.ApiLevel : Integer;
Begin
Result := TJBuild_VERSION.JavaClass.SDK_INT;
End;

Function TNeoAndroidHapticsProvider.EnsureVibrator : Boolean;
Var
   LObj : JObject;
Begin
If FVibrator <> Nil Then
   Exit(True);
Try
   LObj := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.VIBRATOR_SERVICE);
   If LObj <> Nil Then
      FVibrator := TJVibrator.Wrap(LObj);
   Result := (FVibrator <> Nil) And FVibrator.hasVibrator;
Except
   FVibrator := Nil;
   Result    := False;
   End;
End;

Function TNeoAndroidHapticsProvider.IsSupported : Boolean;
Begin
Result := EnsureVibrator;
End;

Procedure TNeoAndroidHapticsProvider.AppendStep(Const aStep : TNeoHapticStep;
   Const aTimings : TList<Int64>; Const aAmps : TList<Integer>);
Var
   LDur       : Integer;
   LAmp       : Integer;
   LSharp     : Single;
   LSliceOn   : Integer;
   LSliceOff  : Integer;
   LRem       : Integer;
   LChunk     : Integer;
Begin
LDur := Max(1, aStep.DurationMs);
If aStep.IsPause Or (aStep.Intensity <= 0.001) Then
   Begin
   aTimings.Add(LDur);
   aAmps.Add(0);
   Exit;
   End;

LAmp   := EnsureRange(Round(aStep.Intensity * 255.0), 1, 255);
LSharp := EnsureRange(aStep.Sharpness, 0.0, 1.0);

{ Em motores LRA com controle de amplitude, modula pulsos longos com Sharpness > 0.55
  em micro-pulsos para sensação de textura nítida; em motores ERM mantém pulso contínuo. }
If (FVibrator <> Nil) And FVibrator.hasAmplitudeControl And (LSharp > 0.55) And (LDur >= 36) Then
   Begin
   LSliceOn  := EnsureRange(Round(18.0 - ((LSharp - 0.55) * 20.0)), 8, 16);
   LSliceOff := EnsureRange(Round(14.0 - ((LSharp - 0.55) * 14.0)), 6, 12);
   LRem      := LDur;
   While LRem > 0 Do
      Begin
      LChunk := Min(LSliceOn, LRem);
      aTimings.Add(LChunk);
      aAmps.Add(LAmp);
      Dec(LRem, LChunk);
      If LRem > 0 Then
         Begin
         LChunk := Min(LSliceOff, LRem);
         aTimings.Add(LChunk);
         aAmps.Add(0);
         Dec(LRem, LChunk);
         End;
      End;
   End
Else
   Begin
   aTimings.Add(LDur);
   aAmps.Add(LAmp);
   End;
End;

Procedure TNeoAndroidHapticsProvider.VibrateWaveform(Const aTimings : TList<Int64>;
   Const aAmps : TList<Integer>; Const aRepeat : Integer);
Var
   LJTimings : TJavaArray<Int64>;
   LJAmps    : TJavaArray<Integer>;
   LAlt      : TList<Int64>;
   LEffect   : JVibrationEffect;
   LHasAmp   : Boolean;
   LIsOn     : Boolean;
   LCurOn    : Boolean;
   I         : Integer;
Begin
If (aTimings.Count = 0) Or (Not EnsureVibrator) Then
   Exit;
Try
   FVibrator.cancel;
   If ApiLevel >= 26 Then
      Begin
      LHasAmp := FVibrator.hasAmplitudeControl;
      If LHasAmp Then
         Begin
         If (aTimings.Count = 1) And (aAmps[0] > 0) And (aRepeat < 0) Then
            Begin
            LEffect := TJVibrationEffect.JavaClass.createOneShot(aTimings[0], EnsureRange(aAmps[0], 1, 255));
            If LEffect <> Nil Then
               FVibrator.vibrate(LEffect);
            Exit;
            End;
         LJTimings := TJavaArray<Int64>.Create(aTimings.Count);
         LJAmps    := TJavaArray<Integer>.Create(aAmps.Count);
         Try
            For I := 0 To aTimings.Count - 1 Do
               Begin
               LJTimings.Items[I] := aTimings[I];
               LJAmps.Items[I]    := aAmps[I];
               End;
            LEffect := TJVibrationEffect.JavaClass.createWaveform(LJTimings, LJAmps, aRepeat);
            If LEffect <> Nil Then
               FVibrator.vibrate(LEffect);
         Finally
            LJAmps.Free;
            LJTimings.Free;
            End;
         End
      Else
         Begin
         { Sem controle de amplitude (motor ERM): createWaveform(timings, repeat) exige
           array alternado estrito [OFF, ON, OFF, ON, ...], começando sempre em OFF! }
         LAlt := TList<Int64>.Create;
         Try
            LCurOn := False;
            LAlt.Add(0); { índice 0 = atraso inicial OFF }
            For I := 0 To aTimings.Count - 1 Do
               Begin
               LIsOn := (I < aAmps.Count) And (aAmps[I] > 0);
               If LIsOn = LCurOn Then
                  LAlt[LAlt.Count - 1] := LAlt[LAlt.Count - 1] + aTimings[I]
               Else
                  Begin
                  LAlt.Add(aTimings[I]);
                  LCurOn := LIsOn;
                  End;
               End;
            If (LAlt.Count = 2) And (LAlt[0] = 0) And (aRepeat < 0) Then
               LEffect := TJVibrationEffect.JavaClass.createOneShot(
                  Max(1, LAlt[1]), TJVibrationEffect.JavaClass.DEFAULT_AMPLITUDE)
            Else If LAlt.Count >= 2 Then
               Begin
               LJTimings := TJavaArray<Int64>.Create(LAlt.Count);
               Try
                  For I := 0 To LAlt.Count - 1 Do
                     LJTimings.Items[I] := LAlt[I];
                  LEffect := TJVibrationEffect.JavaClass.createWaveform(LJTimings, aRepeat);
               Finally
                  LJTimings.Free;
                  End;
               End
            Else
               LEffect := Nil;
            If LEffect <> Nil Then
               FVibrator.vibrate(LEffect);
         Finally
            LAlt.Free;
            End;
         End;
      End
   Else
      Begin
      If aTimings.Count > 0 Then
         FVibrator.vibrate(aTimings[0]);
      End;
Except
   { Ignora erro caso a permissão android.permission.VIBRATE não esteja no manifest }
   End;
End;

Procedure TNeoAndroidHapticsProvider.PlayPreset(Const aPreset : TNeoHapticPreset);
Var
   LSteps : TArray<TNeoHapticStep>;
Begin
If Not EnsureVibrator Then
   Exit;

Try
   Case aPreset Of
      TNeoHapticPreset.hpTick :
         Begin
         SetLength(LSteps, 1);
         LSteps[0].DurationMs := 16; LSteps[0].Intensity := 0.45; LSteps[0].Sharpness := 0.5;
         End;
      TNeoHapticPreset.hpClick :
         Begin
         SetLength(LSteps, 1);
         LSteps[0].DurationMs := 25; LSteps[0].Intensity := 0.68; LSteps[0].Sharpness := 0.5;
         End;
      TNeoHapticPreset.hpLight :
         Begin
         SetLength(LSteps, 1);
         LSteps[0].DurationMs := 20; LSteps[0].Intensity := 0.40; LSteps[0].Sharpness := 0.4;
         End;
      TNeoHapticPreset.hpMedium :
         Begin
         SetLength(LSteps, 1);
         LSteps[0].DurationMs := 40; LSteps[0].Intensity := 0.75; LSteps[0].Sharpness := 0.5;
         End;
      TNeoHapticPreset.hpHeavy :
         Begin
         SetLength(LSteps, 1);
         LSteps[0].DurationMs := 75; LSteps[0].Intensity := 1.00; LSteps[0].Sharpness := 0.5;
         End;
      TNeoHapticPreset.hpSuccess :
         Begin
         { Duplo pulso crescente: curto + pausa + forte }
         SetLength(LSteps, 3);
         LSteps[0].DurationMs := 30; LSteps[0].Intensity := 0.65; LSteps[0].Sharpness := 0.5;
         LSteps[1].DurationMs := 70; LSteps[1].IsPause   := True;
         LSteps[2].DurationMs := 65; LSteps[2].Intensity := 1.00; LSteps[2].Sharpness := 0.5;
         End;
      TNeoHapticPreset.hpWarning :
         Begin
         { Dois pulsos longos e cadenciados }
         SetLength(LSteps, 3);
         LSteps[0].DurationMs := 65; LSteps[0].Intensity := 0.85; LSteps[0].Sharpness := 0.4;
         LSteps[1].DurationMs := 95; LSteps[1].IsPause   := True;
         LSteps[2].DurationMs := 65; LSteps[2].Intensity := 0.70; LSteps[2].Sharpness := 0.4;
         End;
      TNeoHapticPreset.hpError :
         Begin
         { Triplo pulso rápido e enfático }
         SetLength(LSteps, 5);
         LSteps[0].DurationMs := 45; LSteps[0].Intensity := 1.00; LSteps[0].Sharpness := 0.5;
         LSteps[1].DurationMs := 60; LSteps[1].IsPause   := True;
         LSteps[2].DurationMs := 45; LSteps[2].Intensity := 1.00; LSteps[2].Sharpness := 0.5;
         LSteps[3].DurationMs := 60; LSteps[3].IsPause   := True;
         LSteps[4].DurationMs := 90; LSteps[4].Intensity := 1.00; LSteps[4].Sharpness := 0.5;
         End;
      End;

   PlayPattern(LSteps, False, 1);
Except
   End;
End;

Procedure TNeoAndroidHapticsProvider.PlayPattern(Const aSteps : TArray<TNeoHapticStep>;
   Const aLoop : Boolean; Const aRepeatCount : Integer);
Var
   LTimings : TList<Int64>;
   LAmps    : TList<Integer>;
   LCycles  : Integer;
   C, I     : Integer;
   LRepeat  : Integer;
Begin
If (Length(aSteps) = 0) Or (Not EnsureVibrator) Then
   Exit;

LTimings := TList<Int64>.Create;
LAmps    := TList<Integer>.Create;
Try
   If aLoop Then
      Begin
      LCycles := 1;
      LRepeat := 0;
      End
   Else
      Begin
      LCycles := Max(1, aRepeatCount);
      LRepeat := -1;
      End;

   For C := 1 To LCycles Do
      For I := 0 To High(aSteps) Do
         AppendStep(aSteps[I], LTimings, LAmps);

   VibrateWaveform(LTimings, LAmps, LRepeat);
Finally
   LAmps.Free;
   LTimings.Free;
   End;
End;

Procedure TNeoAndroidHapticsProvider.Stop;
Begin
If FVibrator <> Nil Then
   Try
      FVibrator.cancel;
   Except
      End;
End;

{$ENDIF}

End.
