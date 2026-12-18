{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Sound;

Interface

Uses
   System.SysUtils,
   System.Math,
   NeoUI.Interfaces,
   NeoUI.Sound.MML,
   NeoUI.Sound.FM,
   NeoUI.Sound.Engine;

Type
   TNeoSoundDraftTrack = Record
      Engine   : TNeoSoundEngine;
      IsRhythm : Boolean;
      Pan      : Single;
      MML      : String;
      Events   : TArray<TNeoMMLEvent>;
      HasEvent : Boolean;
   End;

   TNeoSoundBuilder = Record
   Private
      FEngine       : TNeoSoundEngine;
      FDefaultTempo : Integer;
      FDefaultVoice : Integer;
      FDefaultPan   : Single;
      FRhythmMode   : Boolean;
      FTag          : String;
      FLoop         : Boolean;
      FRepeatCount  : Integer;
      FOnFinished   : TProc;
      FTracks       : TArray<TNeoSoundDraftTrack>;
      FQueueStates  : TArray<TNeoMMLState>;
      FQueueTracks  : TArray<TNeoSoundTrackSpec>;
      Function  EnsureTrackIndex : Integer;
      Procedure AppendEvents(Var aDest : TArray<TNeoMMLEvent>; Const aSrc : TArray<TNeoMMLEvent>);
   Public
      Class Function Create(Const aEngine : TNeoSoundEngine; Const aVoice : Integer = 3) : TNeoSoundBuilder; Static;
      Function Tempo(Const aBPM : Integer) : TNeoSoundBuilder;
      Function RhythmMode(Const aValue : Boolean = True) : TNeoSoundBuilder;
      Function Tag(Const aId : String) : TNeoSoundBuilder;
      Function Loop(Const aValue : Boolean = True) : TNeoSoundBuilder;
      Function RepeatCount(Const aCount : Integer) : TNeoSoundBuilder;
      Function OnFinished(Const aProc : TProc) : TNeoSoundBuilder;
      Function Channel(Const aMML : String) : TNeoSoundBuilder;
      Function Rhythm(Const aMML : String) : TNeoSoundBuilder;
      Function FM : TNeoSoundBuilder;
      Function PSG : TNeoSoundBuilder;
      Function Left : TNeoSoundBuilder;
      Function Right : TNeoSoundBuilder;
      Function Both : TNeoSoundBuilder;
      Function Pan(Const aValue : Single) : TNeoSoundBuilder;
      Function Queue(Const aChannels : TArray<String>) : TNeoSoundBuilder;
      Procedure Play; Overload;
      Procedure Play(Const aMML : String); Overload;
      Procedure Play(Const aChannels : TArray<String>); Overload;
   End;

   TNeoSoundInstrumentPicker = Record
   Private
      Function Make(Const aInst : TNeoSoundInstrument) : TNeoSoundBuilder;
   Public
      Function Custom         : TNeoSoundBuilder;
      Function Violin         : TNeoSoundBuilder;
      Function Guitar         : TNeoSoundBuilder;
      Function Piano          : TNeoSoundBuilder;
      Function Flute          : TNeoSoundBuilder;
      Function Clarinet       : TNeoSoundBuilder;
      Function Oboe           : TNeoSoundBuilder;
      Function Trumpet        : TNeoSoundBuilder;
      Function Organ          : TNeoSoundBuilder;
      Function Horn           : TNeoSoundBuilder;
      Function Synth          : TNeoSoundBuilder;
      Function Harpsichord    : TNeoSoundBuilder;
      Function Vibraphone     : TNeoSoundBuilder;
      Function SynthBass      : TNeoSoundBuilder;
      Function AcousticBass   : TNeoSoundBuilder;
      Function ElectricGuitar : TNeoSoundBuilder;
   End;

   TNeoSoundVoiceBuilder = Record
   Private
      FIndex : Integer;
      FPatch : TNeoFMPatch;
   Public
      Type
         TOpBuilder = Record
         Private
            FIndex     : Integer;
            FPatch     : TNeoFMPatch;
            FIsCarrier : Boolean;
         Public
            Function Mult     (Const aValue : Byte)           : TOpBuilder;
            Function Attack   (Const aValue : Byte)           : TOpBuilder;
            Function Decay    (Const aValue : Byte)           : TOpBuilder;
            Function Sustain  (Const aValue : Byte)           : TOpBuilder;
            Function Release  (Const aValue : Byte)           : TOpBuilder;
            Function HalfSine (Const aValue : Boolean = True) : TOpBuilder;
            Function Sustained(Const aValue : Boolean = True) : TOpBuilder;
            Function Vibrato  (Const aValue : Boolean = True) : TOpBuilder;
            Function Tremolo  (Const aValue : Boolean = True) : TOpBuilder;
            Function Level    (Const aValue : Byte)           : TOpBuilder;
            Function Feedback (Const aValue : Byte)           : TOpBuilder;
            Function Done : TNeoSoundVoiceBuilder;
         End;
      Class Function Create(Const aIndex : Integer) : TNeoSoundVoiceBuilder; Static;
      Function  Carrier   : TOpBuilder;
      Function  Modulator : TOpBuilder;
      Function  Raw(Const aBytes : TNeoFMRawPatch) : TNeoSoundVoiceBuilder;
      Procedure Save;
   End;

   TNeoSoundUIPresetRunner = Record
   Private
      FPreset : TNeoSoundUIPreset;
      FPan    : Single;
   Public
      Class Function Create(Const aPreset : TNeoSoundUIPreset) : TNeoSoundUIPresetRunner; Static;
      Function  Left  : TNeoSoundUIPresetRunner;
      Function  Right : TNeoSoundUIPresetRunner;
      Function  Both  : TNeoSoundUIPresetRunner;
      Function  Pan(Const aValue : Single) : TNeoSoundUIPresetRunner;
      Procedure Play;
   End;

   TNeoSoundUIPicker = Record
   Public
      Function Tap          : TNeoSoundUIPresetRunner;
      Function Success      : TNeoSoundUIPresetRunner;
      Function Error        : TNeoSoundUIPresetRunner;
      Function Warning      : TNeoSoundUIPresetRunner;
      Function Notification : TNeoSoundUIPresetRunner;
      Function CashIn       : TNeoSoundUIPresetRunner;
   End;

   { Fachada fluente de áudio procedural NeoUI (padrão Widget / Dialogs / Hardware) }
   Sound = Class
   Public
      Class Function  FM  : TNeoSoundBuilder; Static;
      Class Function  PSG : TNeoSoundBuilder; Static;
      Class Function  Channel(Const aMML : String) : TNeoSoundBuilder; Static;
      Class Function  Rhythm(Const aMML : String) : TNeoSoundBuilder; Static;
      Class Function  Instrument : TNeoSoundInstrumentPicker; Static;
      Class Function  Voice(Const aIndex : Integer = 0) : TNeoSoundVoiceBuilder; Static;
      Class Function  UI : TNeoSoundUIPicker; Static;
      Class Procedure Play(Const aMML : String); Overload; Static;
      Class Procedure Play(Const aChannels : TArray<String>); Overload; Static;
      Class Procedure MasterVolume(Const aValue : Single); Static;
      Class Procedure Stop(Const aTag : String); Static;
      Class Procedure FadeOut(Const aDurationMs : Integer = 600); Overload; Static;
      Class Procedure FadeOut(Const aTag : String; Const aDurationMs : Integer = 600); Overload; Static;
      Class Procedure StopAll; Static;
      Class Function  IsPlaying : Boolean; Overload; Static;
      Class Function  IsPlaying(Const aTag : String) : Boolean; Overload; Static;
   End;

Implementation

{ TNeoSoundBuilder }

Class Function TNeoSoundBuilder.Create(Const aEngine : TNeoSoundEngine; Const aVoice : Integer) : TNeoSoundBuilder;
Begin
Result := Default(TNeoSoundBuilder);
Result.FEngine       := aEngine;
Result.FDefaultTempo := 120;
Result.FDefaultVoice := EnsureRange(aVoice, 0, 255);
Result.FDefaultPan   := 0.0;
Result.FRhythmMode   := False;
Result.FTag          := '';
Result.FLoop         := False;
Result.FRepeatCount  := 1;
Result.FOnFinished   := Nil;
End;

Function TNeoSoundBuilder.EnsureTrackIndex : Integer;
Begin
Result := High(FTracks);
End;

Procedure TNeoSoundBuilder.AppendEvents(Var aDest : TArray<TNeoMMLEvent>; Const aSrc : TArray<TNeoMMLEvent>);
Var
   LOldLen : Integer;
   I       : Integer;
Begin
If Length(aSrc) = 0 Then
   Exit;
LOldLen := Length(aDest);
SetLength(aDest, LOldLen + Length(aSrc));
For I := 0 To High(aSrc) Do
   aDest[LOldLen + I] := aSrc[I];
End;

Function TNeoSoundBuilder.Tempo(Const aBPM : Integer) : TNeoSoundBuilder;
Begin
FDefaultTempo := EnsureRange(aBPM, 32, 255);
Result := Self;
End;

Function TNeoSoundBuilder.RhythmMode(Const aValue : Boolean) : TNeoSoundBuilder;
Begin
FRhythmMode := aValue;
Result := Self;
End;

Function TNeoSoundBuilder.Tag(Const aId : String) : TNeoSoundBuilder;
Begin
FTag   := Trim(aId);
Result := Self;
End;

Function TNeoSoundBuilder.Loop(Const aValue : Boolean) : TNeoSoundBuilder;
Begin
FLoop  := aValue;
Result := Self;
End;

Function TNeoSoundBuilder.RepeatCount(Const aCount : Integer) : TNeoSoundBuilder;
Begin
FRepeatCount := Max(1, aCount);
FLoop        := False;
Result       := Self;
End;

Function TNeoSoundBuilder.OnFinished(Const aProc : TProc) : TNeoSoundBuilder;
Begin
FOnFinished := aProc;
Result      := Self;
End;

Function TNeoSoundBuilder.Channel(Const aMML : String) : TNeoSoundBuilder;
Var
   LIdx : Integer;
Begin
LIdx := Length(FTracks);
SetLength(FTracks, LIdx + 1);
FTracks[LIdx].Engine   := FEngine;
FTracks[LIdx].IsRhythm := False;
FTracks[LIdx].Pan      := FDefaultPan;
FTracks[LIdx].MML      := aMML;
FTracks[LIdx].HasEvent := False;
Result := Self;
End;

Function TNeoSoundBuilder.Rhythm(Const aMML : String) : TNeoSoundBuilder;
Var
   LIdx : Integer;
Begin
LIdx := Length(FTracks);
SetLength(FTracks, LIdx + 1);
FTracks[LIdx].Engine   := TNeoSoundEngine.seFM;
FTracks[LIdx].IsRhythm := True;
FTracks[LIdx].Pan      := FDefaultPan;
FTracks[LIdx].MML      := aMML;
FTracks[LIdx].HasEvent := False;
Result := Self;
End;

Function TNeoSoundBuilder.FM : TNeoSoundBuilder;
Var
   LIdx : Integer;
Begin
FEngine := TNeoSoundEngine.seFM;
LIdx    := EnsureTrackIndex;
If LIdx >= 0 Then
   FTracks[LIdx].Engine := TNeoSoundEngine.seFM;
Result := Self;
End;

Function TNeoSoundBuilder.PSG : TNeoSoundBuilder;
Var
   LIdx : Integer;
Begin
FEngine := TNeoSoundEngine.sePSG;
LIdx    := EnsureTrackIndex;
If LIdx >= 0 Then
   FTracks[LIdx].Engine := TNeoSoundEngine.sePSG;
Result := Self;
End;

Function TNeoSoundBuilder.Left : TNeoSoundBuilder;
Begin
Result := Pan(-1.0);
End;

Function TNeoSoundBuilder.Right : TNeoSoundBuilder;
Begin
Result := Pan(1.0);
End;

Function TNeoSoundBuilder.Both : TNeoSoundBuilder;
Begin
Result := Pan(0.0);
End;

Function TNeoSoundBuilder.Pan(Const aValue : Single) : TNeoSoundBuilder;
Var
   LIdx : Integer;
   LPan : Single;
Begin
LPan := EnsureRange(aValue, -1.0, 1.0);
LIdx := EnsureTrackIndex;
If LIdx >= 0 Then
   FTracks[LIdx].Pan := LPan
Else
   FDefaultPan := LPan;
Result := Self;
End;

Function TNeoSoundBuilder.Queue(Const aChannels : TArray<String>) : TNeoSoundBuilder;
Var
   I         : Integer;
   LOldCount : Integer;
   LIsRhythm : Boolean;
   LEvents   : TArray<TNeoMMLEvent>;
Begin
If Length(aChannels) > Length(FQueueStates) Then
   Begin
   LOldCount := Length(FQueueStates);
   SetLength(FQueueStates, Length(aChannels));
   SetLength(FQueueTracks, Length(aChannels));
   For I := LOldCount To High(aChannels) Do
      Begin
      FQueueStates[I] := TNeoMMLState.DefaultState(FDefaultTempo, FDefaultVoice);
      FQueueTracks[I].Engine   := FEngine;
      FQueueTracks[I].IsRhythm := FRhythmMode And (FEngine = TNeoSoundEngine.seFM) And (I = 6);
      FQueueTracks[I].Pan      := FDefaultPan;
      End;
   End;

For I := 0 To High(aChannels) Do
   Begin
   If Trim(aChannels[I]) = '' Then
      Continue;
   LIsRhythm := FQueueTracks[I].IsRhythm;
   LEvents   := TNeoMMLParser.Parse(aChannels[I], FQueueStates[I], LIsRhythm);
   AppendEvents(FQueueTracks[I].Events, LEvents);
   End;

Result := Self;
End;

Procedure TNeoSoundBuilder.Play;
Var
   LSpecs : TArray<TNeoSoundTrackSpec>;
   LState : TNeoMMLState;
   I      : Integer;
   LCount : Integer;
Begin
LCount := Length(FQueueTracks) + Length(FTracks);
If LCount = 0 Then
   Exit;

SetLength(LSpecs, LCount);
For I := 0 To High(FQueueTracks) Do
   LSpecs[I] := FQueueTracks[I];

For I := 0 To High(FTracks) Do
   Begin
   LState := TNeoMMLState.DefaultState(FDefaultTempo, FDefaultVoice);
   LSpecs[Length(FQueueTracks) + I].Engine   := FTracks[I].Engine;
   LSpecs[Length(FQueueTracks) + I].IsRhythm := FTracks[I].IsRhythm;
   LSpecs[Length(FQueueTracks) + I].Pan      := FTracks[I].Pan;
   LSpecs[Length(FQueueTracks) + I].Events   := TNeoMMLParser.Parse(FTracks[I].MML, LState, FTracks[I].IsRhythm);
   End;

TNeoSoundEngineManager.Current.PlayTracks(LSpecs, FTag, FLoop, FRepeatCount, FOnFinished);
End;

Procedure TNeoSoundBuilder.Play(Const aMML : String);
Begin
Channel(aMML).Play;
End;

Procedure TNeoSoundBuilder.Play(Const aChannels : TArray<String>);
Var
   I : Integer;
Begin
For I := 0 To High(aChannels) Do
   Begin
   If Trim(aChannels[I]) = '' Then
      Continue;
   If FRhythmMode And (FEngine = TNeoSoundEngine.seFM) And (I = 6) Then
      Rhythm(aChannels[I])
   Else
      Channel(aChannels[I]);
   End;
Play;
End;

{ TNeoSoundInstrumentPicker }

Function TNeoSoundInstrumentPicker.Make(Const aInst : TNeoSoundInstrument) : TNeoSoundBuilder;
Begin
Result := TNeoSoundBuilder.Create(TNeoSoundEngine.seFM, Ord(aInst));
End;

Function TNeoSoundInstrumentPicker.Custom         : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siCustom); End;
Function TNeoSoundInstrumentPicker.Violin         : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siViolin); End;
Function TNeoSoundInstrumentPicker.Guitar         : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siGuitar); End;
Function TNeoSoundInstrumentPicker.Piano          : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siPiano); End;
Function TNeoSoundInstrumentPicker.Flute          : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siFlute); End;
Function TNeoSoundInstrumentPicker.Clarinet       : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siClarinet); End;
Function TNeoSoundInstrumentPicker.Oboe           : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siOboe); End;
Function TNeoSoundInstrumentPicker.Trumpet        : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siTrumpet); End;
Function TNeoSoundInstrumentPicker.Organ          : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siOrgan); End;
Function TNeoSoundInstrumentPicker.Horn           : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siHorn); End;
Function TNeoSoundInstrumentPicker.Synth          : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siSynth); End;
Function TNeoSoundInstrumentPicker.Harpsichord    : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siHarpsichord); End;
Function TNeoSoundInstrumentPicker.Vibraphone     : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siVibraphone); End;
Function TNeoSoundInstrumentPicker.SynthBass      : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siSynthBass); End;
Function TNeoSoundInstrumentPicker.AcousticBass   : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siAcousticBass); End;
Function TNeoSoundInstrumentPicker.ElectricGuitar : TNeoSoundBuilder; Begin Result := Make(TNeoSoundInstrument.siElectricGuitar); End;

{ TNeoSoundVoiceBuilder.TOpBuilder }

Function TNeoSoundVoiceBuilder.TOpBuilder.Mult(Const aValue : Byte) : TOpBuilder;
Begin
If FIsCarrier Then
   FPatch.Carrier.Mult := aValue And $0F
Else
   FPatch.Modulator.Mult := aValue And $0F;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Attack(Const aValue : Byte) : TOpBuilder;
Begin
If FIsCarrier Then
   FPatch.Carrier.Attack := aValue And $0F
Else
   FPatch.Modulator.Attack := aValue And $0F;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Decay(Const aValue : Byte) : TOpBuilder;
Begin
If FIsCarrier Then
   FPatch.Carrier.Decay := aValue And $0F
Else
   FPatch.Modulator.Decay := aValue And $0F;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Sustain(Const aValue : Byte) : TOpBuilder;
Begin
If FIsCarrier Then
   FPatch.Carrier.Sustain := aValue And $0F
Else
   FPatch.Modulator.Sustain := aValue And $0F;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Release(Const aValue : Byte) : TOpBuilder;
Begin
If FIsCarrier Then
   FPatch.Carrier.Release := aValue And $0F
Else
   FPatch.Modulator.Release := aValue And $0F;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.HalfSine(Const aValue : Boolean) : TOpBuilder;
Begin
If FIsCarrier Then
   FPatch.Carrier.HalfSine := aValue
Else
   FPatch.Modulator.HalfSine := aValue;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Sustained(Const aValue : Boolean) : TOpBuilder;
Begin
If FIsCarrier Then
   FPatch.Carrier.Sustained := aValue
Else
   FPatch.Modulator.Sustained := aValue;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Vibrato(Const aValue : Boolean) : TOpBuilder;
Begin
If FIsCarrier Then
   FPatch.Carrier.Vibrato := aValue
Else
   FPatch.Modulator.Vibrato := aValue;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Tremolo(Const aValue : Boolean) : TOpBuilder;
Begin
If FIsCarrier Then
   FPatch.Carrier.Tremolo := aValue
Else
   FPatch.Modulator.Tremolo := aValue;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Level(Const aValue : Byte) : TOpBuilder;
Begin
FPatch.ModLevel := aValue And $3F;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Feedback(Const aValue : Byte) : TOpBuilder;
Begin
FPatch.Feedback := aValue And $07;
Result := Self;
End;

Function TNeoSoundVoiceBuilder.TOpBuilder.Done : TNeoSoundVoiceBuilder;
Begin
Result.FIndex := FIndex;
Result.FPatch := FPatch;
End;

{ TNeoSoundVoiceBuilder }

Class Function TNeoSoundVoiceBuilder.Create(Const aIndex : Integer) : TNeoSoundVoiceBuilder;
Begin
Result.FIndex := EnsureRange(aIndex, 0, 255);
Result.FPatch := TNeoFMPatchBank.GetPatch(Result.FIndex);
End;

Function TNeoSoundVoiceBuilder.Carrier : TOpBuilder;
Begin
Result.FIndex     := FIndex;
Result.FPatch     := FPatch;
Result.FIsCarrier := True;
End;

Function TNeoSoundVoiceBuilder.Modulator : TOpBuilder;
Begin
Result.FIndex     := FIndex;
Result.FPatch     := FPatch;
Result.FIsCarrier := False;
End;

Function TNeoSoundVoiceBuilder.Raw(Const aBytes : TNeoFMRawPatch) : TNeoSoundVoiceBuilder;
Begin
FPatch := TNeoFMPatch.FromRaw(aBytes);
Result := Self;
End;

Procedure TNeoSoundVoiceBuilder.Save;
Begin
TNeoFMPatchBank.SetPatch(FIndex, FPatch);
End;

{ TNeoSoundUIPresetRunner }

Class Function TNeoSoundUIPresetRunner.Create(Const aPreset : TNeoSoundUIPreset) : TNeoSoundUIPresetRunner;
Begin
Result.FPreset := aPreset;
Result.FPan    := 0.0;
End;

Function TNeoSoundUIPresetRunner.Left  : TNeoSoundUIPresetRunner; Begin FPan := -1.0; Result := Self; End;
Function TNeoSoundUIPresetRunner.Right : TNeoSoundUIPresetRunner; Begin FPan :=  1.0; Result := Self; End;
Function TNeoSoundUIPresetRunner.Both  : TNeoSoundUIPresetRunner; Begin FPan :=  0.0; Result := Self; End;

Function TNeoSoundUIPresetRunner.Pan(Const aValue : Single) : TNeoSoundUIPresetRunner;
Begin
FPan   := EnsureRange(aValue, -1.0, 1.0);
Result := Self;
End;

Procedure TNeoSoundUIPresetRunner.Play;
Begin
TNeoSoundEngineManager.Current.PlayUIPreset(FPreset, FPan);
End;

{ TNeoSoundUIPicker }

Function TNeoSoundUIPicker.Tap          : TNeoSoundUIPresetRunner; Begin Result := TNeoSoundUIPresetRunner.Create(TNeoSoundUIPreset.supTap); End;
Function TNeoSoundUIPicker.Success      : TNeoSoundUIPresetRunner; Begin Result := TNeoSoundUIPresetRunner.Create(TNeoSoundUIPreset.supSuccess); End;
Function TNeoSoundUIPicker.Error        : TNeoSoundUIPresetRunner; Begin Result := TNeoSoundUIPresetRunner.Create(TNeoSoundUIPreset.supError); End;
Function TNeoSoundUIPicker.Warning      : TNeoSoundUIPresetRunner; Begin Result := TNeoSoundUIPresetRunner.Create(TNeoSoundUIPreset.supWarning); End;
Function TNeoSoundUIPicker.Notification : TNeoSoundUIPresetRunner; Begin Result := TNeoSoundUIPresetRunner.Create(TNeoSoundUIPreset.supNotification); End;
Function TNeoSoundUIPicker.CashIn       : TNeoSoundUIPresetRunner; Begin Result := TNeoSoundUIPresetRunner.Create(TNeoSoundUIPreset.supCashIn); End;

{ Sound }

Class Function Sound.FM : TNeoSoundBuilder;
Begin
Result := TNeoSoundBuilder.Create(TNeoSoundEngine.seFM, 3);
End;

Class Function Sound.PSG : TNeoSoundBuilder;
Begin
Result := TNeoSoundBuilder.Create(TNeoSoundEngine.sePSG, 0);
End;

Class Function Sound.Channel(Const aMML : String) : TNeoSoundBuilder;
Begin
Result := FM.Channel(aMML);
End;

Class Function Sound.Rhythm(Const aMML : String) : TNeoSoundBuilder;
Begin
Result := FM.Rhythm(aMML);
End;

Class Function Sound.Instrument : TNeoSoundInstrumentPicker;
Begin
Result := Default(TNeoSoundInstrumentPicker);
End;

Class Function Sound.Voice(Const aIndex : Integer) : TNeoSoundVoiceBuilder;
Begin
Result := TNeoSoundVoiceBuilder.Create(aIndex);
End;

Class Function Sound.UI : TNeoSoundUIPicker;
Begin
Result := Default(TNeoSoundUIPicker);
End;

Class Procedure Sound.Play(Const aMML : String);
Begin
FM.Play(aMML);
End;

Class Procedure Sound.Play(Const aChannels : TArray<String>);
Begin
FM.Play(aChannels);
End;

Class Procedure Sound.MasterVolume(Const aValue : Single);
Begin
TNeoSoundEngineManager.Current.SetMasterVolume(aValue);
End;

Class Procedure Sound.Stop(Const aTag : String);
Begin
TNeoSoundEngineManager.Current.Stop(aTag);
End;

Class Procedure Sound.FadeOut(Const aDurationMs : Integer);
Begin
TNeoSoundEngineManager.Current.FadeOut('', aDurationMs);
End;

Class Procedure Sound.FadeOut(Const aTag : String; Const aDurationMs : Integer);
Begin
TNeoSoundEngineManager.Current.FadeOut(aTag, aDurationMs);
End;

Class Procedure Sound.StopAll;
Begin
TNeoSoundEngineManager.Current.StopAll;
End;

Class Function Sound.IsPlaying : Boolean;
Begin
Result := TNeoSoundEngineManager.Current.IsPlaying;
End;

Class Function Sound.IsPlaying(Const aTag : String) : Boolean;
Begin
Result := TNeoSoundEngineManager.Current.IsPlaying(aTag);
End;

End.
