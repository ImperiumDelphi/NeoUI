{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Sound.Output.Windows;

Interface

{$IFDEF MSWINDOWS}

Uses
   System.SysUtils,
   System.Classes,
   Winapi.Windows,
   Winapi.MMSystem,
   NeoUI.Interfaces;

Type
   TNeoWindowsSoundOutput = Class(TInterfacedObject, INeoSoundOutput)
   Private Const
      cBufCount = 3;
   Private
      FWaveOut     : HWAVEOUT;
      FEvent       : THandle;
      FChannels    : Integer;
      FBufferBytes : Integer;
      FHeaders     : Array[0..cBufCount - 1] Of TWaveHdr;
      FBuffers     : Array[0..cBufCount - 1] Of TBytes;
      FNextIdx     : Integer;
      FIsOpen      : Boolean;
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Function  Open(Const aSampleRate, aChannels, aBufferFrames : Integer) : Boolean;
      Procedure WritePCM(Const aData : PSmallInt; Const aFrameCount : Integer);
      Procedure Flush;
      Procedure Close;
      Function  IsOpen : Boolean;
   End;

{$ENDIF}

Implementation

{$IFDEF MSWINDOWS}

{ TNeoWindowsSoundOutput }

Constructor TNeoWindowsSoundOutput.Create;
Begin
Inherited Create;
FWaveOut := 0;
FEvent   := 0;
FIsOpen  := False;
End;

Destructor TNeoWindowsSoundOutput.Destroy;
Begin
Close;
Inherited Destroy;
End;

Function TNeoWindowsSoundOutput.Open(Const aSampleRate, aChannels, aBufferFrames : Integer) : Boolean;
Var
   LFmt : TWaveFormatEx;
   I    : Integer;
Begin
Close;
FChannels    := aChannels;
FBufferBytes := aBufferFrames * aChannels * SizeOf(SmallInt);
FNextIdx     := 0;

FillChar(LFmt, SizeOf(LFmt), 0);
LFmt.wFormatTag      := WAVE_FORMAT_PCM;
LFmt.nChannels       := Word(aChannels);
LFmt.nSamplesPerSec  := DWORD(aSampleRate);
LFmt.wBitsPerSample  := 16;
LFmt.nBlockAlign     := LFmt.nChannels * (LFmt.wBitsPerSample Div 8);
LFmt.nAvgBytesPerSec := LFmt.nSamplesPerSec * LFmt.nBlockAlign;

FEvent := CreateEvent(Nil, False, False, Nil);
If FEvent = 0 Then
   Exit(False);

If waveOutOpen(@FWaveOut, WAVE_MAPPER, @LFmt, NativeUInt(FEvent), 0, CALLBACK_EVENT) <> MMSYSERR_NOERROR Then
   Begin
   CloseHandle(FEvent);
   FEvent   := 0;
   FWaveOut := 0;
   Exit(False);
   End;

For I := 0 To cBufCount - 1 Do
   Begin
   SetLength(FBuffers[I], FBufferBytes);
   FillChar(FHeaders[I], SizeOf(TWaveHdr), 0);
   FHeaders[I].lpData         := PAnsiChar(@FBuffers[I][0]);
   FHeaders[I].dwBufferLength := DWORD(FBufferBytes);
   waveOutPrepareHeader(FWaveOut, @FHeaders[I], SizeOf(TWaveHdr));
   FHeaders[I].dwFlags := FHeaders[I].dwFlags Or WHDR_DONE;
   End;

FIsOpen := True;
Result  := True;
End;

Procedure TNeoWindowsSoundOutput.WritePCM(Const aData : PSmallInt; Const aFrameCount : Integer);
Var
   LBytes : Integer;
   LIdx   : Integer;
Begin
If (Not FIsOpen) Or (aData = Nil) Or (aFrameCount <= 0) Then
   Exit;

LIdx := FNextIdx;
While FIsOpen And ((FHeaders[LIdx].dwFlags And WHDR_DONE) = 0) Do
   WaitForSingleObject(FEvent, 50);

If Not FIsOpen Then
   Exit;

LBytes := aFrameCount * FChannels * SizeOf(SmallInt);
If LBytes > FBufferBytes Then
   LBytes := FBufferBytes;

Move(aData^, FBuffers[LIdx][0], LBytes);
FHeaders[LIdx].dwBufferLength := DWORD(LBytes);
FHeaders[LIdx].dwFlags        := FHeaders[LIdx].dwFlags And (Not WHDR_DONE);
waveOutWrite(FWaveOut, @FHeaders[LIdx], SizeOf(TWaveHdr));
FNextIdx := (LIdx + 1) Mod cBufCount;
End;

Procedure TNeoWindowsSoundOutput.Flush;
Var
   I     : Integer;
   LDone : Boolean;
   LWait : Integer;
Begin
If Not FIsOpen Then
   Exit;
LWait := 0;
Repeat
   LDone := True;
   For I := 0 To cBufCount - 1 Do
      If (FHeaders[I].dwFlags And WHDR_DONE) = 0 Then
         Begin
         LDone := False;
         Break;
         End;
   If Not LDone Then
      Begin
      WaitForSingleObject(FEvent, 20);
      Inc(LWait);
      End;
Until LDone Or (LWait > 40) Or (Not FIsOpen);
End;

Procedure TNeoWindowsSoundOutput.Close;
Var
   I : Integer;
Begin
If Not FIsOpen Then
   Exit;
FIsOpen := False;
If FWaveOut <> 0 Then
   Begin
   waveOutReset(FWaveOut);
   For I := 0 To cBufCount - 1 Do
      Begin
      waveOutUnprepareHeader(FWaveOut, @FHeaders[I], SizeOf(TWaveHdr));
      SetLength(FBuffers[I], 0);
      End;
   waveOutClose(FWaveOut);
   FWaveOut := 0;
   End;
If FEvent <> 0 Then
   Begin
   CloseHandle(FEvent);
   FEvent := 0;
   End;
End;

Function TNeoWindowsSoundOutput.IsOpen : Boolean;
Begin
Result := FIsOpen;
End;

{$ENDIF}

End.
