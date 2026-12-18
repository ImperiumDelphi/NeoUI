{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Haptics;

Interface

Uses
   System.SysUtils,
   System.Math,
   NeoUI.Interfaces;

Type
   TNeoHapticsBuilder = Record
   Private
      FProvider         : INeoHapticsProvider;
      FSteps            : TArray<TNeoHapticStep>;
      FDefaultIntensity : Single;
      FDefaultSharpness : Single;
      FLoop             : Boolean;
      FRepeatCount      : Integer;
      Procedure AddStep(Const aDurationMs : Integer; Const aIntensity, aSharpness : Single; Const aIsPause : Boolean);
   Public
      Class Function Create(Const aProvider : INeoHapticsProvider) : TNeoHapticsBuilder; Static;
      Function  Pulse(Const aDurationMs : Integer) : TNeoHapticsBuilder; Overload;
      Function  Pulse(Const aDurationMs : Integer; Const aIntensity : Single; Const aSharpness : Single = 0.5) : TNeoHapticsBuilder; Overload;
      Function  Intensity(Const aValue : Single) : TNeoHapticsBuilder;
      Function  Sharpness(Const aValue : Single) : TNeoHapticsBuilder;
      Function  Frequency(Const aHz : Single) : TNeoHapticsBuilder;
      Function  Pause(Const aDurationMs : Integer) : TNeoHapticsBuilder;
      Function  Ramp(Const aDurationMs : Integer; Const aFromIntensity, aToIntensity : Single; Const aSteps : Integer = 12) : TNeoHapticsBuilder;
      Function  Loop(Const aValue : Boolean = True) : TNeoHapticsBuilder;
      Function  RepeatCount(Const aCount : Integer) : TNeoHapticsBuilder;
      Procedure Play;
   End;

   TNeoHaptics = Class
   Private
      FProvider : INeoHapticsProvider;
      Function CreateProvider : INeoHapticsProvider;
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Function  IsSupported : Boolean;
      Procedure Tick;
      Procedure Click;
      Procedure Light;
      Procedure Medium;
      Procedure Heavy;
      Procedure Success;
      Procedure Warning;
      Procedure Error;
      Function  Pulse(Const aDurationMs : Integer) : TNeoHapticsBuilder; Overload;
      Function  Pulse(Const aDurationMs : Integer; Const aIntensity : Single; Const aSharpness : Single = 0.5) : TNeoHapticsBuilder; Overload;
      Function  Pause(Const aDurationMs : Integer) : TNeoHapticsBuilder;
      Function  Ramp(Const aDurationMs : Integer; Const aFromIntensity, aToIntensity : Single; Const aSteps : Integer = 12) : TNeoHapticsBuilder;
      Procedure Stop;
   End;

   { Fachada estática direta (alternativa a Hardware.Haptics) }
   Haptics = Class
   Private
      Class Var FInstance : TNeoHaptics;
      Class Function Current : TNeoHaptics; Static;
   Public
      Class Function  IsSupported : Boolean; Static;
      Class Procedure Tick; Static;
      Class Procedure Click; Static;
      Class Procedure Light; Static;
      Class Procedure Medium; Static;
      Class Procedure Heavy; Static;
      Class Procedure Success; Static;
      Class Procedure Warning; Static;
      Class Procedure Error; Static;
      Class Function  Pulse(Const aDurationMs : Integer) : TNeoHapticsBuilder; Overload; Static;
      Class Function  Pulse(Const aDurationMs : Integer; Const aIntensity : Single; Const aSharpness : Single = 0.5) : TNeoHapticsBuilder; Overload; Static;
      Class Function  Pause(Const aDurationMs : Integer) : TNeoHapticsBuilder; Static;
      Class Function  Ramp(Const aDurationMs : Integer; Const aFromIntensity, aToIntensity : Single; Const aSteps : Integer = 12) : TNeoHapticsBuilder; Static;
      Class Procedure Stop; Static;
      Class Procedure Release; Static;
   End;

Implementation

Uses
   {$IFDEF MSWINDOWS}
   NeoUI.Haptics.Windows;
   {$ENDIF}
   {$IFDEF ANDROID}
   NeoUI.Haptics.Android;
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Haptics.iOS;
   {$ENDIF}

{ TNeoHapticsBuilder }

Class Function TNeoHapticsBuilder.Create(Const aProvider : INeoHapticsProvider) : TNeoHapticsBuilder;
Begin
Result := Default(TNeoHapticsBuilder);
Result.FProvider         := aProvider;
Result.FDefaultIntensity := 0.80;
Result.FDefaultSharpness := 0.50;
Result.FLoop             := False;
Result.FRepeatCount      := 1;
End;

Procedure TNeoHapticsBuilder.AddStep(Const aDurationMs : Integer; Const aIntensity, aSharpness : Single;
   Const aIsPause : Boolean);
Var
   LIdx : Integer;
Begin
LIdx := Length(FSteps);
SetLength(FSteps, LIdx + 1);
FSteps[LIdx].DurationMs := Max(1, aDurationMs);
FSteps[LIdx].Intensity  := EnsureRange(aIntensity, 0.0, 1.0);
FSteps[LIdx].Sharpness  := EnsureRange(aSharpness, 0.0, 1.0);
FSteps[LIdx].IsPause    := aIsPause;
End;

Function TNeoHapticsBuilder.Pulse(Const aDurationMs : Integer) : TNeoHapticsBuilder;
Begin
AddStep(aDurationMs, FDefaultIntensity, FDefaultSharpness, False);
Result := Self;
End;

Function TNeoHapticsBuilder.Pulse(Const aDurationMs : Integer; Const aIntensity, aSharpness : Single) : TNeoHapticsBuilder;
Begin
AddStep(aDurationMs, aIntensity, aSharpness, False);
Result := Self;
End;

Function TNeoHapticsBuilder.Intensity(Const aValue : Single) : TNeoHapticsBuilder;
Var
   LVal : Single;
Begin
LVal := EnsureRange(aValue, 0.0, 1.0);
If (Length(FSteps) > 0) And (Not FSteps[High(FSteps)].IsPause) Then
   FSteps[High(FSteps)].Intensity := LVal
Else
   FDefaultIntensity := LVal;
Result := Self;
End;

Function TNeoHapticsBuilder.Sharpness(Const aValue : Single) : TNeoHapticsBuilder;
Var
   LVal : Single;
Begin
LVal := EnsureRange(aValue, 0.0, 1.0);
If (Length(FSteps) > 0) And (Not FSteps[High(FSteps)].IsPause) Then
   FSteps[High(FSteps)].Sharpness := LVal
Else
   FDefaultSharpness := LVal;
Result := Self;
End;

Function TNeoHapticsBuilder.Frequency(Const aHz : Single) : TNeoHapticsBuilder;
Var
   LSharp : Single;
Begin
{ Mapeia 20 Hz .. 250 Hz para Sharpness 0.0 .. 1.0 }
LSharp := EnsureRange((aHz - 20.0) / 230.0, 0.0, 1.0);
Result := Sharpness(LSharp);
End;

Function TNeoHapticsBuilder.Pause(Const aDurationMs : Integer) : TNeoHapticsBuilder;
Begin
AddStep(aDurationMs, 0.0, 0.0, True);
Result := Self;
End;

Function TNeoHapticsBuilder.Ramp(Const aDurationMs : Integer; Const aFromIntensity, aToIntensity : Single;
   Const aSteps : Integer) : TNeoHapticsBuilder;
Var
   LCount   : Integer;
   LStepMs  : Integer;
   I        : Integer;
   LT       : Single;
   LInt     : Single;
   LShp     : Single;
Begin
LCount  := EnsureRange(aSteps, 2, 48);
LStepMs := Max(10, aDurationMs Div LCount);
For I := 0 To LCount - 1 Do
   Begin
   LT   := I / (LCount - 1);
   LInt := aFromIntensity + ((aToIntensity - aFromIntensity) * LT);
   LShp := 0.25 + (0.65 * LT);
   AddStep(LStepMs, LInt, LShp, False);
   End;
Result := Self;
End;

Function TNeoHapticsBuilder.Loop(Const aValue : Boolean) : TNeoHapticsBuilder;
Begin
FLoop  := aValue;
Result := Self;
End;

Function TNeoHapticsBuilder.RepeatCount(Const aCount : Integer) : TNeoHapticsBuilder;
Begin
FRepeatCount := Max(1, aCount);
FLoop        := False;
Result       := Self;
End;

Procedure TNeoHapticsBuilder.Play;
Begin
If (FProvider <> Nil) And (Length(FSteps) > 0) Then
   FProvider.PlayPattern(FSteps, FLoop, FRepeatCount);
End;

{ TNeoHaptics }

Constructor TNeoHaptics.Create;
Begin
Inherited Create;
FProvider := CreateProvider;
End;

Destructor TNeoHaptics.Destroy;
Begin
Stop;
FProvider := Nil;
Inherited Destroy;
End;

Function TNeoHaptics.CreateProvider : INeoHapticsProvider;
Begin
Result := Nil;
{$IFDEF MSWINDOWS}
Result := TNeoWindowsHapticsProvider.Create;
{$ENDIF}
{$IFDEF ANDROID}
Result := TNeoAndroidHapticsProvider.Create;
{$ENDIF}
{$IFDEF IOS}
Result := TNeoiOSHapticsProvider.Create;
{$ENDIF}
End;

Function TNeoHaptics.IsSupported : Boolean;
Begin
Result := (FProvider <> Nil) And FProvider.IsSupported;
End;

Procedure TNeoHaptics.Tick;    Begin If FProvider <> Nil Then FProvider.PlayPreset(TNeoHapticPreset.hpTick);    End;
Procedure TNeoHaptics.Click;   Begin If FProvider <> Nil Then FProvider.PlayPreset(TNeoHapticPreset.hpClick);   End;
Procedure TNeoHaptics.Light;   Begin If FProvider <> Nil Then FProvider.PlayPreset(TNeoHapticPreset.hpLight);   End;
Procedure TNeoHaptics.Medium;  Begin If FProvider <> Nil Then FProvider.PlayPreset(TNeoHapticPreset.hpMedium);  End;
Procedure TNeoHaptics.Heavy;   Begin If FProvider <> Nil Then FProvider.PlayPreset(TNeoHapticPreset.hpHeavy);   End;
Procedure TNeoHaptics.Success; Begin If FProvider <> Nil Then FProvider.PlayPreset(TNeoHapticPreset.hpSuccess); End;
Procedure TNeoHaptics.Warning; Begin If FProvider <> Nil Then FProvider.PlayPreset(TNeoHapticPreset.hpWarning); End;
Procedure TNeoHaptics.Error;   Begin If FProvider <> Nil Then FProvider.PlayPreset(TNeoHapticPreset.hpError);   End;

Function TNeoHaptics.Pulse(Const aDurationMs : Integer) : TNeoHapticsBuilder;
Begin
Result := TNeoHapticsBuilder.Create(FProvider).Pulse(aDurationMs);
End;

Function TNeoHaptics.Pulse(Const aDurationMs : Integer; Const aIntensity, aSharpness : Single) : TNeoHapticsBuilder;
Begin
Result := TNeoHapticsBuilder.Create(FProvider).Pulse(aDurationMs, aIntensity, aSharpness);
End;

Function TNeoHaptics.Pause(Const aDurationMs : Integer) : TNeoHapticsBuilder;
Begin
Result := TNeoHapticsBuilder.Create(FProvider).Pause(aDurationMs);
End;

Function TNeoHaptics.Ramp(Const aDurationMs : Integer; Const aFromIntensity, aToIntensity : Single;
   Const aSteps : Integer) : TNeoHapticsBuilder;
Begin
Result := TNeoHapticsBuilder.Create(FProvider).Ramp(aDurationMs, aFromIntensity, aToIntensity, aSteps);
End;

Procedure TNeoHaptics.Stop;
Begin
If FProvider <> Nil Then
   FProvider.Stop;
End;

{ Haptics }

Class Function Haptics.Current : TNeoHaptics;
Begin
If FInstance = Nil Then
   FInstance := TNeoHaptics.Create;
Result := FInstance;
End;

Class Function  Haptics.IsSupported : Boolean; Begin Result := Current.IsSupported; End;
Class Procedure Haptics.Tick;                  Begin Current.Tick;                  End;
Class Procedure Haptics.Click;                 Begin Current.Click;                 End;
Class Procedure Haptics.Light;                 Begin Current.Light;                 End;
Class Procedure Haptics.Medium;                Begin Current.Medium;                End;
Class Procedure Haptics.Heavy;                 Begin Current.Heavy;                 End;
Class Procedure Haptics.Success;               Begin Current.Success;               End;
Class Procedure Haptics.Warning;               Begin Current.Warning;               End;
Class Procedure Haptics.Error;                 Begin Current.Error;                 End;
Class Procedure Haptics.Stop;                  Begin Current.Stop;                  End;

Class Function Haptics.Pulse(Const aDurationMs : Integer) : TNeoHapticsBuilder;
Begin
Result := Current.Pulse(aDurationMs);
End;

Class Function Haptics.Pulse(Const aDurationMs : Integer; Const aIntensity, aSharpness : Single) : TNeoHapticsBuilder;
Begin
Result := Current.Pulse(aDurationMs, aIntensity, aSharpness);
End;

Class Function Haptics.Pause(Const aDurationMs : Integer) : TNeoHapticsBuilder;
Begin
Result := Current.Pause(aDurationMs);
End;

Class Function Haptics.Ramp(Const aDurationMs : Integer; Const aFromIntensity, aToIntensity : Single;
   Const aSteps : Integer) : TNeoHapticsBuilder;
Begin
Result := Current.Ramp(aDurationMs, aFromIntensity, aToIntensity, aSteps);
End;

Class Procedure Haptics.Release;
Begin
FreeAndNil(FInstance);
End;

Initialization

Finalization
Haptics.Release;

End.
