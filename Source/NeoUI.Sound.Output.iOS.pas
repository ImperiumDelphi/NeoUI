{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Sound.Output.iOS;

Interface

{$IFDEF IOS}

Uses
   System.SysUtils,
   System.SyncObjs,
   System.Math,
   NeoUI.Interfaces;

Type
   TNeoiOSSoundOutput = Class(TInterfacedObject, INeoSoundOutput)
   Private Const
      cBufCount = 3;
   Private
      FQueue       : Pointer;
      FBuffers     : Array[0..cBufCount - 1] Of Pointer;
      FInUse       : Array[0..cBufCount - 1] Of Boolean;
      FLock        : TCriticalSection;
      FEvent       : TEvent;
      FChannels    : Integer;
      FBufferBytes : Integer;
      FIsOpen      : Boolean;
      Procedure MarkBufferFree(Const aBuffer : Pointer);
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

{$IFDEF IOS}

Const
   libAudioToolbox = '/System/Library/Frameworks/AudioToolbox.framework/AudioToolbox';
   kAudioFormatLinearPCM     = $6C70636D; // 'lpcm'
   kAudioFormatFlagIsSigned  = 4;
   kAudioFormatFlagIsPacked  = 8;

Type
   TAudioStreamBasicDescription = Record
      mSampleRate       : Double;
      mFormatID         : UInt32;
      mFormatFlags      : UInt32;
      mBytesPerPacket   : UInt32;
      mFramesPerPacket  : UInt32;
      mBytesPerFrame    : UInt32;
      mChannelsPerFrame : UInt32;
      mBitsPerChannel   : UInt32;
      mReserved         : UInt32;
   End;
   PAudioStreamBasicDescription = ^TAudioStreamBasicDescription;

   PAudioQueueBuffer = ^TAudioQueueBuffer;
   TAudioQueueBuffer = Record
      mAudioDataBytesCapacity : UInt32;
      mAudioData              : Pointer;
      mAudioDataByteSize      : UInt32;
      mUserData               : Pointer;
      mPacketDescriptionCapacity : UInt32;
      mPacketDescriptions     : Pointer;
      mPacketDescriptionCount : UInt32;
   End;

   TAudioQueueOutputCallback = Procedure(inUserData : Pointer; inAQ : Pointer; inBuffer : PAudioQueueBuffer); Cdecl;

Function AudioQueueNewOutput(
   inFormat : PAudioStreamBasicDescription;
   inCallbackProc : TAudioQueueOutputCallback;
   inUserData : Pointer;
   inCallbackRunLoop : Pointer;
   inCallbackRunLoopMode : Pointer;
   inFlags : UInt32;
   outAQ : PPointer) : Int32; Cdecl; External libAudioToolbox;

Function AudioQueueAllocateBuffer(
   inAQ : Pointer;
   inBufferByteSize : UInt32;
   outBuffer : PPointer) : Int32; Cdecl; External libAudioToolbox;

Function AudioQueueEnqueueBuffer(
   inAQ : Pointer;
   inBuffer : PAudioQueueBuffer;
   inNumPacketDescs : UInt32;
   inPacketDescs : Pointer) : Int32; Cdecl; External libAudioToolbox;

Function AudioQueueStart(inAQ : Pointer; inStartTime : Pointer) : Int32; Cdecl; External libAudioToolbox;
Function AudioQueueStop(inAQ : Pointer; inImmediate : ByteBool) : Int32; Cdecl; External libAudioToolbox;
Function AudioQueueDispose(inAQ : Pointer; inImmediate : ByteBool) : Int32; Cdecl; External libAudioToolbox;

Procedure NeoAudioQueueCallback(inUserData : Pointer; inAQ : Pointer; inBuffer : PAudioQueueBuffer); Cdecl;
Begin
If inUserData <> Nil Then
   TNeoiOSSoundOutput(inUserData).MarkBufferFree(inBuffer);
End;

{ TNeoiOSSoundOutput }

Constructor TNeoiOSSoundOutput.Create;
Begin
Inherited Create;
FLock   := TCriticalSection.Create;
FEvent  := TEvent.Create(Nil, False, False, '');
FQueue  := Nil;
FIsOpen := False;
End;

Destructor TNeoiOSSoundOutput.Destroy;
Begin
Close;
FEvent.Free;
FLock.Free;
Inherited Destroy;
End;

Procedure TNeoiOSSoundOutput.MarkBufferFree(Const aBuffer : Pointer);
Var
   I : Integer;
Begin
FLock.Enter;
Try
   For I := 0 To cBufCount - 1 Do
      If FBuffers[I] = aBuffer Then
         Begin
         FInUse[I] := False;
         Break;
         End;
Finally
   FLock.Leave;
   End;
FEvent.SetEvent;
End;

Function TNeoiOSSoundOutput.Open(Const aSampleRate, aChannels, aBufferFrames : Integer) : Boolean;
Var
   LFmt : TAudioStreamBasicDescription;
   I    : Integer;
Begin
Close;
FChannels    := aChannels;
FBufferBytes := aBufferFrames * aChannels * SizeOf(SmallInt);

FillChar(LFmt, SizeOf(LFmt), 0);
LFmt.mSampleRate       := aSampleRate;
LFmt.mFormatID         := kAudioFormatLinearPCM;
LFmt.mFormatFlags      := kAudioFormatFlagIsSigned Or kAudioFormatFlagIsPacked;
LFmt.mBitsPerChannel   := 16;
LFmt.mChannelsPerFrame := UInt32(aChannels);
LFmt.mBytesPerFrame    := UInt32(aChannels * SizeOf(SmallInt));
LFmt.mFramesPerPacket  := 1;
LFmt.mBytesPerPacket   := LFmt.mBytesPerFrame;

If AudioQueueNewOutput(@LFmt, @NeoAudioQueueCallback, Self, Nil, Nil, 0, @FQueue) <> 0 Then
   Begin
   FQueue := Nil;
   Exit(False);
   End;

For I := 0 To cBufCount - 1 Do
   Begin
   FBuffers[I] := Nil;
   FInUse[I]   := False;
   If AudioQueueAllocateBuffer(FQueue, UInt32(FBufferBytes), @FBuffers[I]) <> 0 Then
      Begin
      Close;
      Exit(False);
      End;
   End;

If AudioQueueStart(FQueue, Nil) <> 0 Then
   Begin
   Close;
   Exit(False);
   End;

FIsOpen := True;
Result  := True;
End;

Procedure TNeoiOSSoundOutput.WritePCM(Const aData : PSmallInt; Const aFrameCount : Integer);
Var
   LIdx   : Integer;
   I      : Integer;
   LBuf   : PAudioQueueBuffer;
   LBytes : Integer;
Begin
If (Not FIsOpen) Or (FQueue = Nil) Or (aData = Nil) Or (aFrameCount <= 0) Then
   Exit;

LIdx := -1;
While FIsOpen And (LIdx < 0) Do
   Begin
   FLock.Enter;
   Try
      For I := 0 To cBufCount - 1 Do
         If Not FInUse[I] Then
            Begin
            LIdx      := I;
            FInUse[I] := True;
            Break;
            End;
   Finally
      FLock.Leave;
      End;
   If LIdx < 0 Then
      FEvent.WaitFor(50);
   End;

If (Not FIsOpen) Or (LIdx < 0) Then
   Exit;

LBuf   := PAudioQueueBuffer(FBuffers[LIdx]);
LBytes := Min(aFrameCount * FChannels * SizeOf(SmallInt), FBufferBytes);
Move(aData^, LBuf^.mAudioData^, LBytes);
LBuf^.mAudioDataByteSize := UInt32(LBytes);
AudioQueueEnqueueBuffer(FQueue, LBuf, 0, Nil);
End;

Procedure TNeoiOSSoundOutput.Flush;
Var
   I     : Integer;
   LBusy : Boolean;
   LWait : Integer;
Begin
If Not FIsOpen Then
   Exit;
LWait := 0;
Repeat
   FLock.Enter;
   Try
      LBusy := False;
      For I := 0 To cBufCount - 1 Do
         If FInUse[I] Then
            LBusy := True;
   Finally
      FLock.Leave;
      End;
   If LBusy Then
      Begin
      FEvent.WaitFor(20);
      Inc(LWait);
      End;
Until (Not LBusy) Or (LWait > 40) Or (Not FIsOpen);
End;

Procedure TNeoiOSSoundOutput.Close;
Var
   I : Integer;
Begin
FIsOpen := False;
If FQueue <> Nil Then
   Begin
   AudioQueueStop(FQueue, True);
   AudioQueueDispose(FQueue, True);
   FQueue := Nil;
   End;
For I := 0 To cBufCount - 1 Do
   Begin
   FBuffers[I] := Nil;
   FInUse[I]   := False;
   End;
FEvent.SetEvent;
End;

Function TNeoiOSSoundOutput.IsOpen : Boolean;
Begin
Result := FIsOpen;
End;

{$ENDIF}

End.
