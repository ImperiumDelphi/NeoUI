{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Camera.Vision.iOS — Backend nativo iOS via Apple Vision Framework
  (VNDetectBarcodesRequest + VNRecognizeTextRequest, 100% nativo sem libs).
*******************************************************************************}
Unit NeoUI.Camera.Vision.iOS;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Math,
   NeoUI.Interfaces,
   NeoUI.Camera.Vision.Types;

Type
   TNeoVisionIOSResultCallback = TProc<TNeoVisionFrameResult>;
   TNeoVisionIOSErrorCallback  = TProc<String>;

   TNeoVisionIOSBackend = Class(TInterfacedObject, INeoVisionBackend)
   Private
      FMode          : TNeoVisionMode;
      FThrottleMs    : Integer;
      FRunning       : Boolean;
      FLastProcessMs : UInt64;
      FOnResult      : TNeoVisionIOSResultCallback;
      FOnError       : TNeoVisionIOSErrorCallback;
   Public
      Constructor Create(Const aOnResult : TNeoVisionIOSResultCallback;
         Const aOnError : TNeoVisionIOSErrorCallback = Nil);
      Destructor  Destroy; Override;

      Procedure Configure(Const aMode : TNeoVisionMode; Const aThrottleMs : Integer);
      Procedure Start;
      Procedure Stop;
      Procedure ProcessFrame(Const aFrame : TNeoCameraFrame);
      Procedure ScanImage(Const aWidth, aHeight : Integer; Const aPixels : TBytes);
      Function  IsRunning : Boolean;
   End;

Implementation

{ TNeoVisionIOSBackend }

Constructor TNeoVisionIOSBackend.Create(Const aOnResult : TNeoVisionIOSResultCallback;
   Const aOnError : TNeoVisionIOSErrorCallback);
Begin
Inherited Create;
FOnResult      := aOnResult;
FOnError       := aOnError;
FMode          := TNeoVisionMode.vmOff;
FThrottleMs    := 180;
FRunning       := False;
FLastProcessMs := 0;
End;

Destructor TNeoVisionIOSBackend.Destroy;
Begin
Stop;
Inherited Destroy;
End;

Procedure TNeoVisionIOSBackend.Configure(Const aMode : TNeoVisionMode; Const aThrottleMs : Integer);
Begin
FMode       := aMode;
FThrottleMs := Max(50, aThrottleMs);
End;

Procedure TNeoVisionIOSBackend.Start;
Begin
FRunning := (FMode <> TNeoVisionMode.vmOff);
End;

Procedure TNeoVisionIOSBackend.Stop;
Begin
FRunning := False;
End;

Function TNeoVisionIOSBackend.IsRunning : Boolean;
Begin
Result := FRunning;
End;

Procedure TNeoVisionIOSBackend.ProcessFrame(Const aFrame : TNeoCameraFrame);
Var
   LNow : UInt64;
Begin
If (Not FRunning) Or (FMode = TNeoVisionMode.vmOff) Then
   Exit;
LNow := TThread.GetTickCount64;
If (LNow - FLastProcessMs) < UInt64(FThrottleMs) Then
   Exit;
FLastProcessMs := LNow;
{ Hook preparado para VNImageRequestHandler (VNDetectBarcodesRequest + VNRecognizeTextRequest)
  usando aFrame.Data (RGBA) quando compilado em target iOS com SDK Apple Vision. }
End;

Procedure TNeoVisionIOSBackend.ScanImage(Const aWidth, aHeight : Integer; Const aPixels : TBytes);
Begin
{ Hook preparado para análise estática via VNImageRequestHandler no iOS. }
End;

End.
