{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Sound.MML;

Interface

Uses
   System.SysUtils,
   System.Math,
   System.Generics.Collections,
   NeoUI.Interfaces;

Type
   TNeoMMLState = Record
      Octave      : Integer;
      DefaultLen  : Integer;
      Tempo       : Integer;
      Volume      : Integer;
      FineVolume  : Integer;
      Voice       : Integer;
      Gate        : Integer;
      EnvShape    : Integer;
      EnvPeriod   : Integer;
      Class Function DefaultState(Const aTempo : Integer = 120; Const aVoice : Integer = 3) : TNeoMMLState; Static;
   End;

   TNeoMMLEvent = Record
      Kind          : TNeoSoundEventKind;
      Frequency     : Single;
      DurationSec   : Single;
      GateSec       : Single;
      IntParam      : Integer;
      IntParam2     : Integer;
      TieFromPrev   : Boolean;
      RhythmPieces  : TNeoSoundRhythmPieces;
   End;

   TNeoMMLParser = Class
   Private
      Class Function NoteNumberToFreq(Const aNoteNumber : Integer) : Single; Static;
      Class Function CalcDurationSec(Const aTempo, aLen, aDots : Integer) : Single; Static;
      Class Function ParseInt(Const aText : String; Var aPos : Integer; Const aDefault : Integer) : Integer; Static;
      Class Function ParseDots(Const aText : String; Var aPos : Integer) : Integer; Static;
      Class Procedure SkipSpaces(Const aText : String; Var aPos : Integer); Static;
      Class Procedure EmitVoiceIfNeeded(Const aList : TList<TNeoMMLEvent>; Const aVoice : Integer); Static;
   Public
      Class Function Parse(Const aMML : String; Var aState : TNeoMMLState;
         Const aIsRhythm : Boolean = False) : TArray<TNeoMMLEvent>; Static;
   End;

Implementation

{ TNeoMMLState }

Class Function TNeoMMLState.DefaultState(Const aTempo : Integer; Const aVoice : Integer) : TNeoMMLState;
Begin
Result.Octave     := 4;
Result.DefaultLen := 4;
Result.Tempo      := EnsureRange(aTempo, 32, 255);
Result.Volume     := 12;
Result.FineVolume := 127;
Result.Voice      := EnsureRange(aVoice, 0, 255);
Result.Gate       := 8;
Result.EnvShape   := 0;
Result.EnvPeriod  := 2000;
End;

{ TNeoMMLParser }

Class Function TNeoMMLParser.NoteNumberToFreq(Const aNoteNumber : Integer) : Single;
Var
   LMidi : Integer;
Begin
{ No MML MSX: N1 = O1 C (MIDI 24), N46 = O4 A (440 Hz, MIDI 69) }
If aNoteNumber <= 0 Then
   Exit(0);
LMidi := aNoteNumber + 23;
Result := 440.0 * Power(2.0, (LMidi - 69) / 12.0);
End;

Class Function TNeoMMLParser.CalcDurationSec(Const aTempo, aLen, aDots : Integer) : Single;
Var
   LLen  : Integer;
   LBase : Double;
   LAdd  : Double;
   I     : Integer;
Begin
LLen := EnsureRange(aLen, 1, 64);
{ Semínima (L4) = 60 / Tempo segundos; semibreve (L1) = 240 / Tempo }
LBase := 240.0 / (EnsureRange(aTempo, 32, 255) * LLen);
LAdd  := LBase;
Result := LBase;
For I := 1 To aDots Do
   Begin
   LAdd   := LAdd * 0.5;
   Result := Result + LAdd;
   End;
End;

Class Procedure TNeoMMLParser.SkipSpaces(Const aText : String; Var aPos : Integer);
Begin
While (aPos <= Length(aText)) And CharInSet(aText[aPos], [' ', #9, #10, #13, ',']) Do
   Inc(aPos);
End;

Class Function TNeoMMLParser.ParseInt(Const aText : String; Var aPos : Integer; Const aDefault : Integer) : Integer;
Var
   LStart : Integer;
   LVal   : Integer;
Begin
SkipSpaces(aText, aPos);
LStart := aPos;
While (aPos <= Length(aText)) And CharInSet(aText[aPos], ['0'..'9']) Do
   Inc(aPos);
If aPos = LStart Then
   Exit(aDefault);
If TryStrToInt(Copy(aText, LStart, aPos - LStart), LVal) Then
   Result := LVal
Else
   Result := aDefault;
End;

Class Function TNeoMMLParser.ParseDots(Const aText : String; Var aPos : Integer) : Integer;
Begin
Result := 0;
While (aPos <= Length(aText)) And (aText[aPos] = '.') Do
   Begin
   Inc(Result);
   Inc(aPos);
   End;
End;

Class Procedure TNeoMMLParser.EmitVoiceIfNeeded(Const aList : TList<TNeoMMLEvent>; Const aVoice : Integer);
Var
   LEv : TNeoMMLEvent;
Begin
LEv := Default(TNeoMMLEvent);
LEv.Kind     := TNeoSoundEventKind.sekVoice;
LEv.IntParam := aVoice;
aList.Add(LEv);
End;

Class Function TNeoMMLParser.Parse(Const aMML : String; Var aState : TNeoMMLState;
   Const aIsRhythm : Boolean) : TArray<TNeoMMLEvent>;
Var
   LList       : TList<TNeoMMLEvent>;
   LPos        : Integer;
   LLenText    : Integer;
   LCh         : Char;
   LNextCh     : Char;
   LSemi       : Integer;
   LNoteNum    : Integer;
   LNoteLen    : Integer;
   LDots       : Integer;
   LDur        : Single;
   LGateRatio  : Single;
   LTieNext    : Boolean;
   LTiePending : Boolean;
   LVal        : Integer;
   LVal2       : Integer;
   LEv         : TNeoMMLEvent;
   LPrev       : TNeoMMLEvent;
   LPieces     : TNeoSoundRhythmPieces;
Begin
LList := TList<TNeoMMLEvent>.Create;
Try
   { Sincroniza estado inicial do canal no início da sequência }
   EmitVoiceIfNeeded(LList, aState.Voice);
   LEv := Default(TNeoMMLEvent);
   LEv.Kind     := TNeoSoundEventKind.sekVolume;
   LEv.IntParam := aState.Volume;
   LList.Add(LEv);

   LPos        := 1;
   LLenText    := Length(aMML);
   LTiePending := False;

   While LPos <= LLenText Do
      Begin
      LCh := UpCase(aMML[LPos]);
      If CharInSet(LCh, [' ', #9, #10, #13, ';', '|', ':']) Then
         Begin
         Inc(LPos);
         Continue;
         End;

      { Modo Ritmo: B (Bumbo), S (Caixa), H (Hi-Hat), C (Prato), M (Tom) — aceita simultâneos como BS, BH, CH }
      If aIsRhythm And CharInSet(LCh, ['B', 'S', 'H', 'C', 'M']) Then
         Begin
         LPieces := [];
         While (LPos <= LLenText) And CharInSet(UpCase(aMML[LPos]), ['B', 'S', 'H', 'C', 'M']) Do
            Begin
            Case UpCase(aMML[LPos]) Of
               'B' : Include(LPieces, TNeoSoundRhythmPiece.srpBassDrum);
               'S' : Include(LPieces, TNeoSoundRhythmPiece.srpSnare);
               'H' : Include(LPieces, TNeoSoundRhythmPiece.srpHiHat);
               'C' : Include(LPieces, TNeoSoundRhythmPiece.srpCymbal);
               'M' : Include(LPieces, TNeoSoundRhythmPiece.srpTom);
               End;
            Inc(LPos);
            End;
         LNoteLen := ParseInt(aMML, LPos, aState.DefaultLen);
         LDots    := ParseDots(aMML, LPos);
         LDur     := CalcDurationSec(aState.Tempo, LNoteLen, LDots);
         LEv := Default(TNeoMMLEvent);
         LEv.Kind         := TNeoSoundEventKind.sekRhythm;
         LEv.RhythmPieces := LPieces;
         LEv.DurationSec  := LDur;
         LEv.GateSec      := LDur;
         LList.Add(LEv);
         LTiePending := False;
         Continue;
         End;

      Case LCh Of
         'A'..'G' :
            Begin
            Case LCh Of
               'C' : LSemi := 0;
               'D' : LSemi := 2;
               'E' : LSemi := 4;
               'F' : LSemi := 5;
               'G' : LSemi := 7;
               'A' : LSemi := 9;
               'B' : LSemi := 11;
            Else
               LSemi := 0;
               End;
            Inc(LPos);
            While (LPos <= LLenText) And CharInSet(aMML[LPos], ['#', '+', '-']) Do
               Begin
               If aMML[LPos] = '-' Then
                  Dec(LSemi)
               Else
                  Inc(LSemi);
               Inc(LPos);
               End;
            LNoteLen := ParseInt(aMML, LPos, aState.DefaultLen);
            LDots    := ParseDots(aMML, LPos);
            LDur     := CalcDurationSec(aState.Tempo, LNoteLen, LDots);

            { Verifica ligadura (& ou _) logo após a nota }
            SkipSpaces(aMML, LPos);
            LTieNext := (LPos <= LLenText) And CharInSet(aMML[LPos], ['&', '_']);
            If LTieNext Then
               Inc(LPos);

            LNoteNum := ((aState.Octave - 1) * 12) + LSemi + 1;
            LNoteNum := EnsureRange(LNoteNum, 1, 96);

            If LTieNext Then
               LGateRatio := 1.0
            Else If aState.Gate >= 8 Then
               LGateRatio := 0.96
            Else
               LGateRatio := EnsureRange(aState.Gate / 8.0, 0.125, 0.96);

            { Se veio de tie da mesma altura, estende diretamente o evento anterior }
            If LTiePending And (LList.Count > 0) And
               (LList[LList.Count - 1].Kind = TNeoSoundEventKind.sekNote) And
               (Abs(LList[LList.Count - 1].Frequency - NoteNumberToFreq(LNoteNum)) < 0.01) Then
               Begin
               LPrev := LList[LList.Count - 1];
               LPrev.DurationSec := LPrev.DurationSec + LDur;
               If LTieNext Then
                  LPrev.GateSec := LPrev.DurationSec
               Else
                  LPrev.GateSec := LPrev.DurationSec - (LDur * (1.0 - LGateRatio));
               LList[LList.Count - 1] := LPrev;
               End
            Else
               Begin
               LEv := Default(TNeoMMLEvent);
               LEv.Kind        := TNeoSoundEventKind.sekNote;
               LEv.Frequency   := NoteNumberToFreq(LNoteNum);
               LEv.DurationSec := LDur;
               LEv.GateSec     := LDur * LGateRatio;
               LEv.TieFromPrev := LTiePending;
               LList.Add(LEv);
               End;
            LTiePending := LTieNext;
            End;

         'N' :
            Begin
            Inc(LPos);
            LNoteNum := ParseInt(aMML, LPos, 0);
            LDots    := ParseDots(aMML, LPos);
            LDur     := CalcDurationSec(aState.Tempo, aState.DefaultLen, LDots);
            SkipSpaces(aMML, LPos);
            LTieNext := (LPos <= LLenText) And CharInSet(aMML[LPos], ['&', '_']);
            If LTieNext Then
               Inc(LPos);
            LEv := Default(TNeoMMLEvent);
            If LNoteNum <= 0 Then
               Begin
               LEv.Kind        := TNeoSoundEventKind.sekRest;
               LEv.DurationSec := LDur;
               LTiePending     := False;
               End
            Else
               Begin
               LEv.Kind        := TNeoSoundEventKind.sekNote;
               LEv.Frequency   := NoteNumberToFreq(EnsureRange(LNoteNum, 1, 96));
               LEv.DurationSec := LDur;
               If LTieNext Then
                  LEv.GateSec := LDur
               Else If aState.Gate >= 8 Then
                  LEv.GateSec := LDur * 0.96
               Else
                  LEv.GateSec := LDur * EnsureRange(aState.Gate / 8.0, 0.125, 0.96);
               LEv.TieFromPrev := LTiePending;
               LTiePending     := LTieNext;
               End;
            LList.Add(LEv);
            End;

         'R', 'P' :
            Begin
            Inc(LPos);
            LNoteLen := ParseInt(aMML, LPos, aState.DefaultLen);
            LDots    := ParseDots(aMML, LPos);
            LEv := Default(TNeoMMLEvent);
            LEv.Kind        := TNeoSoundEventKind.sekRest;
            LEv.DurationSec := CalcDurationSec(aState.Tempo, LNoteLen, LDots);
            LList.Add(LEv);
            LTiePending := False;
            End;

         'O' :
            Begin
            Inc(LPos);
            aState.Octave := EnsureRange(ParseInt(aMML, LPos, aState.Octave), 1, 8);
            End;

         '>' :
            Begin
            Inc(LPos);
            If aState.Octave < 8 Then
               Inc(aState.Octave);
            End;

         '<' :
            Begin
            Inc(LPos);
            If aState.Octave > 1 Then
               Dec(aState.Octave);
            End;

         'L' :
            Begin
            Inc(LPos);
            aState.DefaultLen := EnsureRange(ParseInt(aMML, LPos, aState.DefaultLen), 1, 64);
            End;

         'T' :
            Begin
            Inc(LPos);
            aState.Tempo := EnsureRange(ParseInt(aMML, LPos, aState.Tempo), 32, 255);
            End;

         'V' :
            Begin
            Inc(LPos);
            aState.Volume := EnsureRange(ParseInt(aMML, LPos, aState.Volume), 0, 16);
            LEv := Default(TNeoMMLEvent);
            LEv.Kind     := TNeoSoundEventKind.sekVolume;
            LEv.IntParam := aState.Volume;
            LList.Add(LEv);
            End;

         'Q' :
            Begin
            Inc(LPos);
            aState.Gate := EnsureRange(ParseInt(aMML, LPos, aState.Gate), 1, 8);
            End;

         'S' :
            Begin
            Inc(LPos);
            aState.EnvShape := EnsureRange(ParseInt(aMML, LPos, aState.EnvShape), 0, 15);
            LEv := Default(TNeoMMLEvent);
            LEv.Kind     := TNeoSoundEventKind.sekEnvelopeShape;
            LEv.IntParam := aState.EnvShape;
            LList.Add(LEv);
            End;

         'M' :
            Begin
            Inc(LPos);
            aState.EnvPeriod := EnsureRange(ParseInt(aMML, LPos, aState.EnvPeriod), 1, 65535);
            LEv := Default(TNeoMMLEvent);
            LEv.Kind     := TNeoSoundEventKind.sekEnvelopePeriod;
            LEv.IntParam := aState.EnvPeriod;
            LList.Add(LEv);
            End;

         '@' :
            Begin
            Inc(LPos);
            If (LPos <= LLenText) And (UpCase(aMML[LPos]) = 'V') Then
               Begin
               Inc(LPos);
               aState.FineVolume := EnsureRange(ParseInt(aMML, LPos, aState.FineVolume), 0, 127);
               LEv := Default(TNeoMMLEvent);
               LEv.Kind     := TNeoSoundEventKind.sekFineVolume;
               LEv.IntParam := aState.FineVolume;
               LList.Add(LEv);
               End
            Else
               Begin
               aState.Voice := EnsureRange(ParseInt(aMML, LPos, aState.Voice), 0, 255);
               EmitVoiceIfNeeded(LList, aState.Voice);
               End;
            End;

         'Y' :
            Begin
            Inc(LPos);
            LVal := ParseInt(aMML, LPos, -1);
            SkipSpaces(aMML, LPos);
            LVal2 := ParseInt(aMML, LPos, -1);
            If (LVal >= 0) And (LVal2 >= 0) Then
               Begin
               LEv := Default(TNeoMMLEvent);
               LEv.Kind      := TNeoSoundEventKind.sekRegisterWrite;
               LEv.IntParam  := LVal;
               LEv.IntParam2 := LVal2;
               LList.Add(LEv);
               End;
            End;

         '&', '_' :
            Begin
            Inc(LPos);
            LTiePending := True;
            End;
      Else
         Begin
         LNextCh := LCh;
         If LNextCh <> #0 Then
            Inc(LPos);
         End;
         End;
      End;

   Result := LList.ToArray;
Finally
   LList.Free;
   End;
End;

End.
