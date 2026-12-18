{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Sound.Engine;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Math,
   System.SyncObjs,
   System.Generics.Collections,
   NeoUI.Interfaces,
   NeoUI.Sound.MML,
   NeoUI.Sound.PSG,
   NeoUI.Sound.FM;

Const
   cNeoSoundSampleRate   = 44100;
   cNeoSoundChannels     = 2;
   cNeoSoundBufferFrames = 1024;

Type
   TNeoSoundTrackSpec = Record
      Engine   : TNeoSoundEngine;
      IsRhythm : Boolean;
      Pan      : Single; // -1.0 = Left, 0.0 = Both, +1.0 = Right
      Events   : TArray<TNeoMMLEvent>;
   End;

   TNeoSoundChannelPlayer = Class
   Private
      FEngine       : TNeoSoundEngine;
      FIsRhythm     : Boolean;
      FLGain        : Single;
      FRGain        : Single;
      FEvents       : TArray<TNeoMMLEvent>;
      FEventIdx     : Integer;
      FSamplesLeft  : Integer;
      FGateLeft     : Integer;
      FNoteActive   : Boolean;
      FFinished     : Boolean;
      FPSG          : TNeoPSGChannel;
      FFM           : TNeoFMVoice;
      FRhythm       : TNeoFMRhythm;
      FCurrentVoice : Integer;
      Procedure ApplyPan(Const aPan : Single);
      Procedure AdvanceEvents;
   Public
      Constructor Create(Const aSpec : TNeoSoundTrackSpec; Const aSampleRate : Integer);
      Procedure Restart;
      Procedure MixInto(Var aLeft, aRight : Single);
      Property Finished : Boolean Read FFinished;
   End;

   TNeoSoundSequence = Class
   Private
      FChannels          : TObjectList<TNeoSoundChannelPlayer>;
      FTag               : String;
      FLoop              : Boolean;
      FRepeatLeft        : Integer;
      FOnFinished        : TProc;
      FFadeGain          : Single;
      FFadeStepPerSample : Single;
      FFadingOut         : Boolean;
   Public
      Constructor Create(Const aTracks : TArray<TNeoSoundTrackSpec>; Const aSampleRate : Integer;
         Const aTag : String = ''; Const aLoop : Boolean = False; Const aRepeatCount : Integer = 1;
         Const aOnFinished : TProc = Nil);
      Destructor  Destroy; Override;
      Procedure StartFadeOut(Const aDurationMs : Integer);
      Function  MixFrame(Var aLeft, aRight : Single) : Boolean;
      Property  Tag        : String Read FTag;
      Property  OnFinished : TProc  Read FOnFinished;
   End;

   TNeoSoundClipPlayer = Class
   Private
      FData   : TArray<SmallInt>;
      FPos    : Integer;
      FLGain  : Single;
      FRGain  : Single;
   Public
      Constructor Create(Const aStereoPCM : TArray<SmallInt>; Const aPan : Single);
      Function MixFrame(Var aLeft, aRight : Single) : Boolean;
   End;

   TNeoSoundAudioThread = Class(TThread)
   Private
      FOwner : TObject;
   Protected
      Procedure Execute; Override;
   Public
      Constructor Create(Const aOwner : TObject);
   End;

   TNeoSoundEngineManager = Class
   Private
      Class Var FInstance : TNeoSoundEngineManager;
      FLock         : TCriticalSection;
      FWakeEvent    : TEvent;
      FThread       : TNeoSoundAudioThread;
      FOutput       : INeoSoundOutput;
      FSequences    : TObjectList<TNeoSoundSequence>;
      FClips        : TObjectList<TNeoSoundClipPlayer>;
      FPresetCache  : TDictionary<TNeoSoundUIPreset, TArray<SmallInt>>;
      FMasterVolume : Single;
      FShuttingDown : Boolean;
      Function  CreateOutput : INeoSoundOutput;
      Function  HasActiveAudio : Boolean;
      Function  RenderBlock(Var aOutPCM : TArray<SmallInt>) : Boolean;
      Procedure RunLoop;
      Function  RenderToPCM(Const aTracks : TArray<TNeoSoundTrackSpec>) : TArray<SmallInt>;
      Function  GetOrBuildPresetPCM(Const aPreset : TNeoSoundUIPreset) : TArray<SmallInt>;
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Class Function  Current : TNeoSoundEngineManager; Static;
      Class Procedure Release; Static;
      Procedure PlayTracks(Const aTracks : TArray<TNeoSoundTrackSpec>;
         Const aTag : String = ''; Const aLoop : Boolean = False;
         Const aRepeatCount : Integer = 1; Const aOnFinished : TProc = Nil);
      Procedure PlayUIPreset(Const aPreset : TNeoSoundUIPreset; Const aPan : Single);
      Procedure Stop(Const aTag : String);
      Procedure FadeOut(Const aTag : String; Const aDurationMs : Integer);
      Procedure StopAll;
      Procedure SetMasterVolume(Const aValue : Single);
      Function  GetMasterVolume : Single;
      Function  IsPlaying : Boolean; Overload;
      Function  IsPlaying(Const aTag : String) : Boolean; Overload;
   End;

Implementation

Uses
   {$IFDEF MSWINDOWS}
   NeoUI.Sound.Output.Windows;
   {$ENDIF}
   {$IFDEF ANDROID}
   NeoUI.Sound.Output.Android;
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Sound.Output.iOS;
   {$ENDIF}

Procedure ComputeStereoGains(Const aPan : Single; Out aLeft, aRight : Single); Inline;
Var
   LPan   : Single;
   LAngle : Single;
Begin
LPan := EnsureRange(aPan, -1.0, 1.0);
If LPan <= -0.999 Then
   Begin
   aLeft  := 1.0;
   aRight := 0.0;
   End
Else If LPan >= 0.999 Then
   Begin
   aLeft  := 0.0;
   aRight := 1.0;
   End
Else If Abs(LPan) < 0.001 Then
   Begin
   aLeft  := 1.0;
   aRight := 1.0;
   End
Else
   Begin
   LAngle := (LPan + 1.0) * (Pi * 0.25);
   aLeft  := Min(1.0, Cos(LAngle) * 1.41421356);
   aRight := Min(1.0, Sin(LAngle) * 1.41421356);
   End;
End;

Function SoftLimit(Const aValue : Single) : SmallInt; Inline;
Var
   LVal : Single;
Begin
{ Soft limiter suave para evitar clipping mesmo com dezenas de canais simultâneos }
LVal := aValue / (1.0 + Abs(aValue) * 0.28);
LVal := EnsureRange(LVal, -1.0, 1.0);
Result := SmallInt(Round(LVal * 32767.0));
End;

{ TNeoSoundChannelPlayer }

Constructor TNeoSoundChannelPlayer.Create(Const aSpec : TNeoSoundTrackSpec; Const aSampleRate : Integer);
Begin
Inherited Create;
FEngine       := aSpec.Engine;
FIsRhythm     := aSpec.IsRhythm;
FEvents       := aSpec.Events;
FEventIdx     := 0;
FSamplesLeft  := 0;
FGateLeft     := 0;
FNoteActive   := False;
FFinished     := Length(FEvents) = 0;
FCurrentVoice := 3;
ApplyPan(aSpec.Pan);
FPSG.Init(aSampleRate);
FFM.Init(aSampleRate);
FRhythm.Init(aSampleRate);
End;

Procedure TNeoSoundChannelPlayer.Restart;
Begin
FEventIdx    := 0;
FSamplesLeft := 0;
FGateLeft    := 0;
FNoteActive  := False;
FFinished    := Length(FEvents) = 0;
End;

Procedure TNeoSoundChannelPlayer.ApplyPan(Const aPan : Single);
Begin
ComputeStereoGains(aPan, FLGain, FRGain);
End;

Procedure TNeoSoundChannelPlayer.AdvanceEvents;
Var
   LEv : TNeoMMLEvent;
Begin
While (FSamplesLeft <= 0) And (FEventIdx < Length(FEvents)) Do
   Begin
   LEv := FEvents[FEventIdx];
   Inc(FEventIdx);

   Case LEv.Kind Of
      TNeoSoundEventKind.sekVoice :
         Begin
         FCurrentVoice := LEv.IntParam;
         FFM.SetPatch(TNeoFMPatchBank.GetPatch(FCurrentVoice));
         End;

      TNeoSoundEventKind.sekVolume :
         Begin
         FPSG.SetVolume(LEv.IntParam);
         FFM.SetVolume(LEv.IntParam);
         FRhythm.SetVolume(LEv.IntParam);
         End;

      TNeoSoundEventKind.sekFineVolume :
         Begin
         FPSG.SetFineVolume(LEv.IntParam);
         FFM.SetFineVolume(LEv.IntParam);
         FRhythm.SetFineVolume(LEv.IntParam);
         End;

      TNeoSoundEventKind.sekEnvelopeShape :
         FPSG.SetEnvelopeShape(LEv.IntParam);

      TNeoSoundEventKind.sekEnvelopePeriod :
         FPSG.SetEnvelopePeriod(LEv.IntParam);

      TNeoSoundEventKind.sekRegisterWrite :
         Begin
         { Y0..7,<val> atualiza o patch customizado @0 em tempo real (compatível com FM-PAC) }
         If (LEv.IntParam >= 0) And (LEv.IntParam <= 7) Then
            Begin
            TNeoFMPatchBank.SetRawByte(0, LEv.IntParam, Byte(LEv.IntParam2 And $FF));
            If FCurrentVoice = 0 Then
               FFM.SetPatch(TNeoFMPatchBank.GetPatch(0));
            End;
         End;

      TNeoSoundEventKind.sekRest :
         Begin
         If FNoteActive Then
            Begin
            If FEngine = TNeoSoundEngine.sePSG Then
               FPSG.NoteOff
            Else
               FFM.NoteOff;
            FNoteActive := False;
            End;
         FSamplesLeft := Max(1, Round(LEv.DurationSec * cNeoSoundSampleRate));
         FGateLeft    := 0;
         End;

      TNeoSoundEventKind.sekNote :
         Begin
         FSamplesLeft := Max(1, Round(LEv.DurationSec * cNeoSoundSampleRate));
         FGateLeft    := Max(1, Round(LEv.GateSec * cNeoSoundSampleRate));
         FNoteActive  := True;
         If FEngine = TNeoSoundEngine.sePSG Then
            FPSG.NoteOn(LEv.Frequency, LEv.TieFromPrev)
         Else
            FFM.NoteOn(LEv.Frequency, LEv.TieFromPrev);
         End;

      TNeoSoundEventKind.sekRhythm :
         Begin
         FSamplesLeft := Max(1, Round(LEv.DurationSec * cNeoSoundSampleRate));
         FGateLeft    := FSamplesLeft;
         FRhythm.Trigger(LEv.RhythmPieces);
         End;
      End;
   End;
End;

Procedure TNeoSoundChannelPlayer.MixInto(Var aLeft, aRight : Single);
Var
   LSample : Single;
Begin
If FFinished Then
   Exit;

If FSamplesLeft <= 0 Then
   AdvanceEvents;

If FSamplesLeft > 0 Then
   Begin
   Dec(FSamplesLeft);
   If FNoteActive And (FGateLeft > 0) Then
      Begin
      Dec(FGateLeft);
      If FGateLeft = 0 Then
         Begin
         If FEngine = TNeoSoundEngine.sePSG Then
            FPSG.NoteOff
         Else
            FFM.NoteOff;
         FNoteActive := False;
         End;
      End;
   End
Else If FEventIdx >= Length(FEvents) Then
   Begin
   { Aguarda a cauda de release FM ou percussão terminar suavemente }
   If FIsRhythm Then
      Begin
      If Not FRhythm.IsActive Then
         Begin
         FFinished := True;
         Exit;
         End;
      End
   Else If FEngine = TNeoSoundEngine.sePSG Then
      Begin
      FPSG.NoteOff;
      FFinished := True;
      Exit;
      End
   Else
      Begin
      If FNoteActive Then
         Begin
         FFM.NoteOff;
         FNoteActive := False;
         End;
      If Not FFM.IsActive Then
         Begin
         FFinished := True;
         Exit;
         End;
      End;
   End;

If FIsRhythm Then
   LSample := FRhythm.NextSample
Else If FEngine = TNeoSoundEngine.sePSG Then
   LSample := FPSG.NextSample
Else
   LSample := FFM.NextSample;

If LSample <> 0 Then
   Begin
   aLeft  := aLeft + (LSample * FLGain);
   aRight := aRight + (LSample * FRGain);
   End;
End;

{ TNeoSoundSequence }

Constructor TNeoSoundSequence.Create(Const aTracks : TArray<TNeoSoundTrackSpec>; Const aSampleRate : Integer;
   Const aTag : String; Const aLoop : Boolean; Const aRepeatCount : Integer; Const aOnFinished : TProc);
Var
   I : Integer;
Begin
Inherited Create;
FChannels          := TObjectList<TNeoSoundChannelPlayer>.Create(True);
FTag               := Trim(aTag);
FLoop              := aLoop;
FRepeatLeft        := Max(0, aRepeatCount - 1);
FOnFinished        := aOnFinished;
FFadeGain          := 1.0;
FFadeStepPerSample := 0.0;
FFadingOut         := False;
For I := 0 To High(aTracks) Do
   If Length(aTracks[I].Events) > 0 Then
      FChannels.Add(TNeoSoundChannelPlayer.Create(aTracks[I], aSampleRate));
End;

Destructor TNeoSoundSequence.Destroy;
Begin
FChannels.Free;
Inherited Destroy;
End;

Procedure TNeoSoundSequence.StartFadeOut(Const aDurationMs : Integer);
Var
   LSamples : Integer;
Begin
LSamples := Max(1, Round(Max(10, aDurationMs) * 0.001 * cNeoSoundSampleRate));
FFadeStepPerSample := FFadeGain / LSamples;
FFadingOut         := True;
End;

Function TNeoSoundSequence.MixFrame(Var aLeft, aRight : Single) : Boolean;
Var
   I       : Integer;
   LCh     : TNeoSoundChannelPlayer;
   LActive : Boolean;
   LSeqL   : Single;
   LSeqR   : Single;
Begin
If FFadingOut Then
   Begin
   FFadeGain := FFadeGain - FFadeStepPerSample;
   If FFadeGain <= 0.0005 Then
      Begin
      FFadeGain := 0.0;
      Exit(False);
      End;
   End;

LActive := False;
LSeqL   := 0.0;
LSeqR   := 0.0;
For I := 0 To FChannels.Count - 1 Do
   Begin
   LCh := FChannels[I];
   If Not LCh.Finished Then
      Begin
      LCh.MixInto(LSeqL, LSeqR);
      If Not LCh.Finished Then
         LActive := True;
      End;
   End;

If (Not LActive) And (Not FFadingOut) And (FChannels.Count > 0) And (FLoop Or (FRepeatLeft > 0)) Then
   Begin
   If Not FLoop Then
      Dec(FRepeatLeft);
   For I := 0 To FChannels.Count - 1 Do
      FChannels[I].Restart;
   LActive := True;
   End;

If (LSeqL <> 0) Or (LSeqR <> 0) Then
   Begin
   aLeft  := aLeft + (LSeqL * FFadeGain);
   aRight := aRight + (LSeqR * FFadeGain);
   End;

Result := LActive;
End;

{ TNeoSoundClipPlayer }

Constructor TNeoSoundClipPlayer.Create(Const aStereoPCM : TArray<SmallInt>; Const aPan : Single);
Begin
Inherited Create;
FData := aStereoPCM;
FPos  := 0;
ComputeStereoGains(aPan, FLGain, FRGain);
End;

Function TNeoSoundClipPlayer.MixFrame(Var aLeft, aRight : Single) : Boolean;
Var
   LL : Single;
   LR : Single;
Begin
If (FPos + 1) >= Length(FData) Then
   Exit(False);
LL := FData[FPos] / 32767.0;
LR := FData[FPos + 1] / 32767.0;
Inc(FPos, 2);
aLeft  := aLeft + (LL * FLGain);
aRight := aRight + (LR * FRGain);
Result := (FPos + 1) < Length(FData);
End;

{ TNeoSoundAudioThread }

Constructor TNeoSoundAudioThread.Create(Const aOwner : TObject);
Begin
Inherited Create(False);
FreeOnTerminate := False;
FOwner          := aOwner;
End;

Procedure TNeoSoundAudioThread.Execute;
Begin
If FOwner <> Nil Then
   TNeoSoundEngineManager(FOwner).RunLoop;
End;

{ TNeoSoundEngineManager }

Constructor TNeoSoundEngineManager.Create;
Begin
Inherited Create;
FLock         := TCriticalSection.Create;
FWakeEvent    := TEvent.Create(Nil, False, False, '');
FSequences    := TObjectList<TNeoSoundSequence>.Create(True);
FClips        := TObjectList<TNeoSoundClipPlayer>.Create(True);
FPresetCache  := TDictionary<TNeoSoundUIPreset, TArray<SmallInt>>.Create;
FMasterVolume := 0.90;
FShuttingDown := False;
FThread       := TNeoSoundAudioThread.Create(Self);
End;

Destructor TNeoSoundEngineManager.Destroy;
Begin
FShuttingDown := True;
StopAll;
FWakeEvent.SetEvent;
If FThread <> Nil Then
   Begin
   FThread.Terminate;
   FWakeEvent.SetEvent;
   FThread.WaitFor;
   FreeAndNil(FThread);
   End;
If FOutput <> Nil Then
   Begin
   FOutput.Close;
   FOutput := Nil;
   End;
FPresetCache.Free;
FClips.Free;
FSequences.Free;
FWakeEvent.Free;
FLock.Free;
Inherited Destroy;
End;

Class Function TNeoSoundEngineManager.Current : TNeoSoundEngineManager;
Begin
If FInstance = Nil Then
   FInstance := TNeoSoundEngineManager.Create;
Result := FInstance;
End;

Class Procedure TNeoSoundEngineManager.Release;
Begin
FreeAndNil(FInstance);
End;

Function TNeoSoundEngineManager.CreateOutput : INeoSoundOutput;
Begin
Result := Nil;
{$IFDEF MSWINDOWS}
Result := TNeoWindowsSoundOutput.Create;
{$ENDIF}
{$IFDEF ANDROID}
Result := TNeoAndroidSoundOutput.Create;
{$ENDIF}
{$IFDEF IOS}
Result := TNeoiOSSoundOutput.Create;
{$ENDIF}
End;

Function TNeoSoundEngineManager.HasActiveAudio : Boolean;
Begin
FLock.Enter;
Try
   Result := (FSequences.Count > 0) Or (FClips.Count > 0);
Finally
   FLock.Leave;
   End;
End;

Function TNeoSoundEngineManager.RenderBlock(Var aOutPCM : TArray<SmallInt>) : Boolean;
Var
   LFrame    : Integer;
   I         : Integer;
   LL        : Single;
   LR        : Single;
   LMaster   : Single;
   LAny      : Boolean;
   LFinished : TList<TProc>;
   LProc     : TProc;
Begin
LAny      := False;
LFinished := Nil;
FLock.Enter;
Try
   LMaster := FMasterVolume;
   If (FSequences.Count = 0) And (FClips.Count = 0) Then
      Exit(False);

   For LFrame := 0 To cNeoSoundBufferFrames - 1 Do
      Begin
      LL := 0.0;
      LR := 0.0;

      For I := FSequences.Count - 1 DownTo 0 Do
         If Not FSequences[I].MixFrame(LL, LR) Then
            Begin
            If Assigned(FSequences[I].OnFinished) Then
               Begin
               If LFinished = Nil Then
                  LFinished := TList<TProc>.Create;
               LFinished.Add(FSequences[I].OnFinished);
               End;
            FSequences.Delete(I);
            End
         Else
            LAny := True;

      For I := FClips.Count - 1 DownTo 0 Do
         If Not FClips[I].MixFrame(LL, LR) Then
            FClips.Delete(I)
         Else
            LAny := True;

      aOutPCM[LFrame * 2]     := SoftLimit(LL * LMaster);
      aOutPCM[LFrame * 2 + 1] := SoftLimit(LR * LMaster);
      End;

   Result := LAny Or (FSequences.Count > 0) Or (FClips.Count > 0);
Finally
   FLock.Leave;
   End;

If LFinished <> Nil Then
   Try
      If Not FShuttingDown Then
         For LProc In LFinished Do
            TThread.Queue(Nil,
               Procedure
               Var
                  LCb : TProc;
               Begin
               LCb := LProc;
               If Assigned(LCb) Then
                  LCb();
               End);
   Finally
      LFinished.Free;
      End;
End;

Procedure TNeoSoundEngineManager.RunLoop;
Var
   LPcm : TArray<SmallInt>;
Begin
SetLength(LPcm, cNeoSoundBufferFrames * cNeoSoundChannels);
While Not FShuttingDown Do
   Begin
   If Not HasActiveAudio Then
      Begin
      If (FOutput <> Nil) And FOutput.IsOpen Then
         Begin
         FOutput.Flush;
         FOutput.Close;
         End;
      FWakeEvent.WaitFor(INFINITE);
      Continue;
      End;

   If FOutput = Nil Then
      FOutput := CreateOutput;
   If FOutput = Nil Then
      Begin
      StopAll;
      Continue;
      End;

   If Not FOutput.IsOpen Then
      If Not FOutput.Open(cNeoSoundSampleRate, cNeoSoundChannels, cNeoSoundBufferFrames) Then
         Begin
         StopAll;
         Continue;
         End;

   While (Not FShuttingDown) And RenderBlock(LPcm) Do
      FOutput.WritePCM(@LPcm[0], cNeoSoundBufferFrames);
   End;

If FOutput <> Nil Then
   FOutput.Close;
End;

Procedure TNeoSoundEngineManager.PlayTracks(Const aTracks : TArray<TNeoSoundTrackSpec>;
   Const aTag : String; Const aLoop : Boolean; Const aRepeatCount : Integer; Const aOnFinished : TProc);
Var
   LSeq : TNeoSoundSequence;
Begin
If FShuttingDown Or (Length(aTracks) = 0) Then
   Exit;
LSeq := TNeoSoundSequence.Create(aTracks, cNeoSoundSampleRate, aTag, aLoop, aRepeatCount, aOnFinished);
FLock.Enter;
Try
   FSequences.Add(LSeq);
Finally
   FLock.Leave;
   End;
FWakeEvent.SetEvent;
End;

Function TNeoSoundEngineManager.RenderToPCM(Const aTracks : TArray<TNeoSoundTrackSpec>) : TArray<SmallInt>;
Var
   LSeq    : TNeoSoundSequence;
   LList   : TList<SmallInt>;
   LL      : Single;
   LR      : Single;
   LMaxFrm : Integer;
   LCount  : Integer;
Begin
LSeq  := TNeoSoundSequence.Create(aTracks, cNeoSoundSampleRate);
LList := TList<SmallInt>.Create;
Try
   LMaxFrm := cNeoSoundSampleRate * 4; // Limite de segurança de 4s para presets curtos
   LCount  := 0;
   While LCount < LMaxFrm Do
      Begin
      LL := 0.0;
      LR := 0.0;
      If Not LSeq.MixFrame(LL, LR) Then
         Break;
      LList.Add(SoftLimit(LL));
      LList.Add(SoftLimit(LR));
      Inc(LCount);
      End;
   Result := LList.ToArray;
Finally
   LList.Free;
   LSeq.Free;
   End;
End;

Function TNeoSoundEngineManager.GetOrBuildPresetPCM(Const aPreset : TNeoSoundUIPreset) : TArray<SmallInt>;
Var
   LState  : TNeoMMLState;
   LTracks : TArray<TNeoSoundTrackSpec>;
   LMML    : String;
   LEng    : TNeoSoundEngine;
Begin
FLock.Enter;
Try
   If FPresetCache.TryGetValue(aPreset, Result) Then
      Exit;
Finally
   FLock.Leave;
   End;

LEng := TNeoSoundEngine.seFM;
Case aPreset Of
   TNeoSoundUIPreset.supTap :
      LMML := '@12 T240 V10 Q4 O6 L32 G';
   TNeoSoundUIPreset.supSuccess :
      LMML := '@12 T210 V12 Q7 O5 L16 C E G > C8';
   TNeoSoundUIPreset.supError :
      LMML := '@13 T190 V13 Q6 O3 L16 G R32 D8';
   TNeoSoundUIPreset.supWarning :
      LMML := '@7 T200 V11 Q5 O5 L16 A R32 A8';
   TNeoSoundUIPreset.supNotification :
      LMML := '@12 T200 V12 Q8 O5 L16 E > C8';
   TNeoSoundUIPreset.supCashIn :
      LMML := '@11 T230 V13 Q7 O5 L32 B > E16 G#16 B8';
Else
   LMML := '@12 T220 V11 O5 L16 C';
   End;

LState := TNeoMMLState.DefaultState(120, 12);
SetLength(LTracks, 1);
LTracks[0].Engine   := LEng;
LTracks[0].IsRhythm := False;
LTracks[0].Pan      := 0.0;
LTracks[0].Events   := TNeoMMLParser.Parse(LMML, LState, False);

Result := RenderToPCM(LTracks);

FLock.Enter;
Try
   FPresetCache.AddOrSetValue(aPreset, Result);
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoSoundEngineManager.PlayUIPreset(Const aPreset : TNeoSoundUIPreset; Const aPan : Single);
Var
   LPcm  : TArray<SmallInt>;
   LClip : TNeoSoundClipPlayer;
Begin
If FShuttingDown Then
   Exit;
LPcm := GetOrBuildPresetPCM(aPreset);
If Length(LPcm) = 0 Then
   Exit;
LClip := TNeoSoundClipPlayer.Create(LPcm, aPan);
FLock.Enter;
Try
   FClips.Add(LClip);
Finally
   FLock.Leave;
   End;
FWakeEvent.SetEvent;
End;

Procedure TNeoSoundEngineManager.Stop(Const aTag : String);
Var
   I    : Integer;
   LTag : String;
Begin
LTag := Trim(aTag);
If LTag = '' Then
   Exit;
FLock.Enter;
Try
   For I := FSequences.Count - 1 DownTo 0 Do
      If SameText(FSequences[I].Tag, LTag) Then
         FSequences.Delete(I);
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoSoundEngineManager.FadeOut(Const aTag : String; Const aDurationMs : Integer);
Var
   I    : Integer;
   LTag : String;
Begin
LTag := Trim(aTag);
FLock.Enter;
Try
   For I := 0 To FSequences.Count - 1 Do
      If (LTag = '') Or SameText(FSequences[I].Tag, LTag) Then
         FSequences[I].StartFadeOut(aDurationMs);
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoSoundEngineManager.StopAll;
Begin
FLock.Enter;
Try
   FSequences.Clear;
   FClips.Clear;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoSoundEngineManager.SetMasterVolume(Const aValue : Single);
Begin
FLock.Enter;
Try
   FMasterVolume := EnsureRange(aValue, 0.0, 1.0);
Finally
   FLock.Leave;
   End;
End;

Function TNeoSoundEngineManager.GetMasterVolume : Single;
Begin
FLock.Enter;
Try
   Result := FMasterVolume;
Finally
   FLock.Leave;
   End;
End;

Function TNeoSoundEngineManager.IsPlaying : Boolean;
Begin
Result := HasActiveAudio;
End;

Function TNeoSoundEngineManager.IsPlaying(Const aTag : String) : Boolean;
Var
   I    : Integer;
   LTag : String;
Begin
Result := False;
LTag   := Trim(aTag);
If LTag = '' Then
   Exit(HasActiveAudio);
FLock.Enter;
Try
   For I := 0 To FSequences.Count - 1 Do
      If SameText(FSequences[I].Tag, LTag) Then
         Exit(True);
Finally
   FLock.Leave;
   End;
End;

Initialization

Finalization
TNeoSoundEngineManager.Release;

End.
