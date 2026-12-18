{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Haptics.iOS;

Interface

{$IFDEF IOS}

Uses
   System.SysUtils,
   System.Classes,
   System.Math,
   System.SyncObjs,
   iOSapi.UIKit,
   NeoUI.Interfaces;

Type
   TNeoiOSHapticsProvider = Class(TInterfacedObject, INeoHapticsProvider)
   Private
      FLock       : TCriticalSection;
      FStopEvent  : TEvent;
      FGeneration : Integer;
      Procedure TriggerImpact(Const aIntensity, aSharpness : Single);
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

{$IFDEF IOS}

{ TNeoiOSHapticsProvider }

Constructor TNeoiOSHapticsProvider.Create;
Begin
Inherited Create;
FLock       := TCriticalSection.Create;
FStopEvent  := TEvent.Create(Nil, True, False, '');
FGeneration := 0;
End;

Destructor TNeoiOSHapticsProvider.Destroy;
Begin
Stop;
FStopEvent.Free;
FLock.Free;
Inherited Destroy;
End;

Function TNeoiOSHapticsProvider.IsSupported : Boolean;
Begin
Result := True;
End;

Procedure TNeoiOSHapticsProvider.TriggerImpact(Const aIntensity, aSharpness : Single);
Var
   LStyle : UIImpactFeedbackStyle;
   LGen   : UIImpactFeedbackGenerator;
Begin
If aSharpness >= 0.72 Then
   LStyle := UIImpactFeedbackStyleRigid
Else If aSharpness <= 0.28 Then
   LStyle := UIImpactFeedbackStyleSoft
Else If aIntensity <= 0.38 Then
   LStyle := UIImpactFeedbackStyleLight
Else If aIntensity <= 0.72 Then
   LStyle := UIImpactFeedbackStyleMedium
Else
   LStyle := UIImpactFeedbackStyleHeavy;

LGen := TUIImpactFeedbackGenerator.Wrap(
   TUIImpactFeedbackGenerator.Alloc.initWithStyle(LStyle));
LGen.prepare;
LGen.impactOccurredWithIntensity(EnsureRange(aIntensity, 0.05, 1.0));
End;

Procedure TNeoiOSHapticsProvider.PlayPreset(Const aPreset : TNeoHapticPreset);
Var
   LSel : UISelectionFeedbackGenerator;
   LNot : UINotificationFeedbackGenerator;
Begin
TThread.Queue(Nil,
   Procedure
   Begin
   Case aPreset Of
      TNeoHapticPreset.hpTick :
         Begin
         LSel := TUISelectionFeedbackGenerator.Wrap(TUISelectionFeedbackGenerator.Alloc.init);
         LSel.prepare;
         LSel.selectionChanged;
         End;
      TNeoHapticPreset.hpClick  : TriggerImpact(0.65, 0.80);
      TNeoHapticPreset.hpLight  : TriggerImpact(0.35, 0.45);
      TNeoHapticPreset.hpMedium : TriggerImpact(0.68, 0.50);
      TNeoHapticPreset.hpHeavy  : TriggerImpact(1.00, 0.50);
      TNeoHapticPreset.hpSuccess :
         Begin
         LNot := TUINotificationFeedbackGenerator.Wrap(TUINotificationFeedbackGenerator.Alloc.init);
         LNot.prepare;
         LNot.notificationOccurred(UINotificationFeedbackTypeSuccess);
         End;
      TNeoHapticPreset.hpWarning :
         Begin
         LNot := TUINotificationFeedbackGenerator.Wrap(TUINotificationFeedbackGenerator.Alloc.init);
         LNot.prepare;
         LNot.notificationOccurred(UINotificationFeedbackTypeWarning);
         End;
      TNeoHapticPreset.hpError :
         Begin
         LNot := TUINotificationFeedbackGenerator.Wrap(TUINotificationFeedbackGenerator.Alloc.init);
         LNot.prepare;
         LNot.notificationOccurred(UINotificationFeedbackTypeError);
         End;
      End;
   End);
End;

Procedure TNeoiOSHapticsProvider.PlayPattern(Const aSteps : TArray<TNeoHapticStep>;
   Const aLoop : Boolean; Const aRepeatCount : Integer);
Var
   LSteps : TArray<TNeoHapticStep>;
   LGenId : Integer;
   LCycles: Integer;
Begin
If Length(aSteps) = 0 Then
   Exit;

LSteps := Copy(aSteps);
FLock.Enter;
Try
   Inc(FGeneration);
   LGenId := FGeneration;
   FStopEvent.ResetEvent;
Finally
   FLock.Leave;
   End;

LCycles := Max(1, aRepeatCount);

TThread.CreateAnonymousThread(
   Procedure
   Var
      C, I   : Integer;
      LStep  : TNeoHapticStep;
      LAlive : Boolean;
   Begin
   C := 0;
   Repeat
      Inc(C);
      For I := 0 To High(LSteps) Do
         Begin
         FLock.Enter;
         Try
            LAlive := (FGeneration = LGenId);
         Finally
            FLock.Leave;
            End;
         If Not LAlive Then
            Exit;

         LStep := LSteps[I];
         If (Not LStep.IsPause) And (LStep.Intensity > 0.001) Then
            TThread.Queue(Nil,
               Procedure
               Var
                  LInt : Single;
                  LShp : Single;
               Begin
               LInt := LStep.Intensity;
               LShp := LStep.Sharpness;
               TriggerImpact(LInt, LShp);
               End);

         If FStopEvent.WaitFor(Max(1, LStep.DurationMs)) = TWaitResult.wrSignaled Then
            Exit;
         End;
   Until (Not aLoop) And (C >= LCycles);
   End).Start;
End;

Procedure TNeoiOSHapticsProvider.Stop;
Begin
FLock.Enter;
Try
   Inc(FGeneration);
   FStopEvent.SetEvent;
Finally
   FLock.Leave;
   End;
End;

{$ENDIF}

End.
