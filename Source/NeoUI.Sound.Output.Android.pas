{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Sound.Output.Android;

Interface

{$IFDEF ANDROID}

Uses
   System.SysUtils,
   System.Math,
   Androidapi.JNIBridge,
   Androidapi.JNI.Media,
   NeoUI.Interfaces;

Type
   TNeoAndroidSoundOutput = Class(TInterfacedObject, INeoSoundOutput)
   Private
      FTrack       : JAudioTrack;
      FJavaBuf     : TJavaArray<SmallInt>;
      FChannels    : Integer;
      FMaxSamples  : Integer;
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

{$IFDEF ANDROID}

{ TNeoAndroidSoundOutput }

Constructor TNeoAndroidSoundOutput.Create;
Begin
Inherited Create;
FIsOpen := False;
End;

Destructor TNeoAndroidSoundOutput.Destroy;
Begin
Close;
Inherited Destroy;
End;

Function TNeoAndroidSoundOutput.Open(Const aSampleRate, aChannels, aBufferFrames : Integer) : Boolean;
Var
   LChannelCfg : Integer;
   LMinBytes   : Integer;
   LBufBytes   : Integer;
Begin
Close;
FChannels   := aChannels;
FMaxSamples := aBufferFrames * aChannels;

If aChannels = 1 Then
   LChannelCfg := TJAudioFormat.JavaClass.CHANNEL_OUT_MONO
Else
   LChannelCfg := TJAudioFormat.JavaClass.CHANNEL_OUT_STEREO;

LMinBytes := TJAudioTrack.JavaClass.getMinBufferSize(
   aSampleRate, LChannelCfg, TJAudioFormat.JavaClass.ENCODING_PCM_16BIT);
If LMinBytes <= 0 Then
   Exit(False);

LBufBytes := Max(LMinBytes, aBufferFrames * aChannels * SizeOf(SmallInt) * 2);

Try
   FTrack := TJAudioTrack.JavaClass.init(
      TJAudioManager.JavaClass.STREAM_MUSIC,
      aSampleRate,
      LChannelCfg,
      TJAudioFormat.JavaClass.ENCODING_PCM_16BIT,
      LBufBytes,
      TJAudioTrack.JavaClass.MODE_STREAM);
   If (FTrack = Nil) Or (FTrack.getState <> TJAudioTrack.JavaClass.STATE_INITIALIZED) Then
      Begin
      FTrack := Nil;
      Exit(False);
      End;
   FJavaBuf := TJavaArray<SmallInt>.Create(FMaxSamples);
   FTrack.play;
   FIsOpen := True;
   Result  := True;
Except
   Close;
   Result := False;
   End;
End;

Procedure TNeoAndroidSoundOutput.WritePCM(Const aData : PSmallInt; Const aFrameCount : Integer);
Var
   LSamples : Integer;
Begin
If (Not FIsOpen) Or (FTrack = Nil) Or (FJavaBuf = Nil) Or (aData = Nil) Or (aFrameCount <= 0) Then
   Exit;
LSamples := Min(aFrameCount * FChannels, FMaxSamples);
Move(aData^, FJavaBuf.Data^, LSamples * SizeOf(SmallInt));
FTrack.write(FJavaBuf, 0, LSamples);
End;

Procedure TNeoAndroidSoundOutput.Flush;
Begin
If FIsOpen And (FTrack <> Nil) Then
   FTrack.flush;
End;

Procedure TNeoAndroidSoundOutput.Close;
Begin
FIsOpen := False;
If FTrack <> Nil Then
   Begin
   Try
      FTrack.stop;
   Except
      End;
   Try
      FTrack.release;
   Except
      End;
   FTrack := Nil;
   End;
FreeAndNil(FJavaBuf);
End;

Function TNeoAndroidSoundOutput.IsOpen : Boolean;
Begin
Result := FIsOpen;
End;

{$ENDIF}

End.
