{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Camera.Vision.Fake — Simulador multi-detecção de QRCode, Barcode e OCR
  para testes em Windows/Desktop no TNeoCamera (com cenas BR reais: Pix EMV,
  EAN-13, Boleto ITF-44, NFC-e e blocos OCR com CPF/CNPJ/Placa/R$).
*******************************************************************************}
Unit NeoUI.Camera.Vision.Fake;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Math,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.Camera.Vision.Types;

Type
   TNeoVisionResultCallback = TProc<TNeoVisionFrameResult>;

   TNeoVisionFakeBackend = Class(TInterfacedObject, INeoVisionBackend)
   Private
      FMode       : TNeoVisionMode;
      FThrottleMs : Integer;
      FRunning    : Boolean;
      FSceneIndex : Integer;
      FPhase      : Single;
      FTimer      : TTimer;
      FOnResult   : TNeoVisionResultCallback;
      Procedure OnTimerTick(Sender : TObject);
      Function  MakeCorners(Const aRect : TRectF; Const aTilt : Single = 0.0) : TArray<TPointF>;
      Function  BuildSimulatedFrame : TNeoVisionFrameResult;
   Public
      Constructor Create(Const aOnResult : TNeoVisionResultCallback);
      Destructor  Destroy; Override;

      Procedure Configure(Const aMode : TNeoVisionMode; Const aThrottleMs : Integer);
      Procedure Start;
      Procedure Stop;
      Procedure ProcessFrame(Const aFrame : TNeoCameraFrame);
      Procedure ScanImage(Const aWidth, aHeight : Integer; Const aPixels : TBytes);
      Function  IsRunning : Boolean;

      Procedure NextScene;
      Procedure SetScene(Const aIndex : Integer);
      Property  SceneIndex : Integer Read FSceneIndex;
   End;

Implementation

Constructor TNeoVisionFakeBackend.Create(Const aOnResult : TNeoVisionResultCallback);
Begin
Inherited Create;
FOnResult   := aOnResult;
FMode       := TNeoVisionMode.vmOff;
FThrottleMs := 220;
FRunning    := False;
FSceneIndex := 0;
FPhase      := 0.0;

FTimer          := TTimer.Create(Nil);
FTimer.Enabled  := False;
FTimer.Interval := FThrottleMs;
FTimer.OnTimer  := OnTimerTick;
End;

Destructor TNeoVisionFakeBackend.Destroy;
Begin
Stop;
FTimer.Free;
Inherited Destroy;
End;

Procedure TNeoVisionFakeBackend.Configure(Const aMode : TNeoVisionMode; Const aThrottleMs : Integer);
Begin
FMode       := aMode;
FThrottleMs := Max(60, aThrottleMs);
If FTimer <> Nil Then
   FTimer.Interval := FThrottleMs;
If FMode = TNeoVisionMode.vmOff Then
   Stop
Else If FRunning And (FTimer <> Nil) Then
   FTimer.Enabled := True;
End;

Procedure TNeoVisionFakeBackend.Start;
Begin
If FMode = TNeoVisionMode.vmOff Then
   Exit;
FRunning := True;
If FTimer <> Nil Then
   Begin
   FTimer.Interval := Max(60, FThrottleMs);
   FTimer.Enabled  := True;
   End;
OnTimerTick(Nil);
End;

Procedure TNeoVisionFakeBackend.Stop;
Begin
FRunning := False;
If FTimer <> Nil Then
   FTimer.Enabled := False;
End;

Function TNeoVisionFakeBackend.IsRunning : Boolean;
Begin
Result := FRunning;
End;

Procedure TNeoVisionFakeBackend.ProcessFrame(Const aFrame : TNeoCameraFrame);
Begin
{ No Windows/Fake os frames simulados são gerados pelo timer interno }
End;

Procedure TNeoVisionFakeBackend.ScanImage(Const aWidth, aHeight : Integer; Const aPixels : TBytes);
Var
   LRes : TNeoVisionFrameResult;
Begin
If (Not Assigned(FOnResult)) Or (FMode = TNeoVisionMode.vmOff) Then
   Exit;
LRes := BuildSimulatedFrame;
FOnResult(LRes);
End;

Procedure TNeoVisionFakeBackend.NextScene;
Begin
FSceneIndex := (FSceneIndex + 1) Mod 2;
If FRunning Then
   OnTimerTick(Nil);
End;

Procedure TNeoVisionFakeBackend.SetScene(Const aIndex : Integer);
Begin
FSceneIndex := Abs(aIndex) Mod 2;
If FRunning Then
   OnTimerTick(Nil);
End;

Function TNeoVisionFakeBackend.MakeCorners(Const aRect : TRectF; Const aTilt : Single) : TArray<TPointF>;
Begin
SetLength(Result, 4);
Result[0] := PointF(aRect.Left  + aTilt, aRect.Top);
Result[1] := PointF(aRect.Right + aTilt, aRect.Top    + aTilt * 0.6);
Result[2] := PointF(aRect.Right - aTilt, aRect.Bottom);
Result[3] := PointF(aRect.Left  - aTilt, aRect.Bottom - aTilt * 0.6);
End;

Function TNeoVisionFakeBackend.BuildSimulatedFrame : TNeoVisionFrameResult;
Var
   LDx, LDy   : Single;
   LNeedQR    : Boolean;
   LNeedBar   : Boolean;
   LNeedOCR   : Boolean;
   LItems     : TArray<TNeoBarcodeItem>;
   LCount     : Integer;
   LItem      : TNeoBarcodeItem;
   LBlocks    : TArray<TNeoOCRBlock>;
   LR         : TRectF;

   Procedure PushBarcode(Const aRaw : String; Const aFmt : TNeoBarcodeFormat;
      Const aRect : TRectF; Const aTilt : Single);
   Begin
   LItem := Default(TNeoBarcodeItem);
   LItem.RawValue     := aRaw;
   LItem.DisplayValue := aRaw;
   LItem.Format       := aFmt;
   LItem.Kind         := NeoClassifyBarcodeKind(aRaw, aFmt);
   LItem.Bounds       := aRect;
   LItem.Corners      := MakeCorners(aRect, aTilt);
   LItem.Confidence   := 0.98;
   Inc(LCount);
   SetLength(LItems, LCount);
   LItems[LCount - 1] := LItem;
   End;

   Function MakeBlock(Const aText : String; Const aRect : TRectF) : TNeoOCRBlock;
   Begin
   Result         := Default(TNeoOCRBlock);
   Result.Text    := aText;
   Result.Bounds  := aRect;
   Result.Corners := MakeCorners(aRect, 0.0);
   SetLength(Result.Lines, 1);
   Result.Lines[0].Text       := aText;
   Result.Lines[0].Bounds     := aRect;
   Result.Lines[0].Corners    := Result.Corners;
   Result.Lines[0].Confidence := 0.96;
   End;

Begin
Result := Default(TNeoVisionFrameResult);
Result.TimestampMs := TThread.GetTickCount64;

FPhase := FPhase + 0.14;
LDx    := Sin(FPhase) * 0.008;
LDy    := Cos(FPhase * 0.8) * 0.006;

LNeedQR  := FMode In [TNeoVisionMode.vmQRCode, TNeoVisionMode.vmBarcodeAndQR, TNeoVisionMode.vmAll];
LNeedBar := FMode In [TNeoVisionMode.vmBarcode, TNeoVisionMode.vmBarcodeAndQR, TNeoVisionMode.vmAll];
LNeedOCR := FMode In [TNeoVisionMode.vmOCR, TNeoVisionMode.vmAll];

LCount := 0;
LItems := Nil;

If FSceneIndex = 0 Then
   Begin
   If LNeedQR Then
      Begin
      LR := RectF(0.22 + LDx, 0.24 + LDy, 0.56 + LDx, 0.52 + LDy);
      PushBarcode(
         '00020126510014BR.GOV.BCB.PIX0129contato@imperiumdelphi.com.br5204000053039865406149.905802BR5915IMPERIUM DELPHI6008CURITIBA62110507NEOUI266304ABCD',
         TNeoBarcodeFormat.bfQRCode, LR, 0.008);
      End;

   If LNeedBar Then
      Begin
      LR := RectF(0.24 - LDx, 0.58 + LDy, 0.78 - LDx, 0.69 + LDy);
      PushBarcode('7894900011517', TNeoBarcodeFormat.bfEAN13, LR, 0.003);
      End;

   If LNeedOCR Then
      Begin
      SetLength(LBlocks, 3);
      LBlocks[0] := MakeBlock('NF-e 004.812 - Total R$ 1.249,90', RectF(0.14 + LDx, 0.14, 0.86 + LDx, 0.21));
      LBlocks[1] := MakeBlock('CPF: 123.456.789-01 | CNPJ: 12.345.678/0001-99', RectF(0.12, 0.73 + LDy, 0.88, 0.79 + LDy));
      LBlocks[2] := MakeBlock('Placa: ABC1D23 - CEP: 80010-000', RectF(0.18 - LDx, 0.81, 0.82 - LDx, 0.87));
      Result.OCR.Blocks   := LBlocks;
      Result.OCR.FullText := LBlocks[0].Text + sLineBreak + LBlocks[1].Text + sLineBreak + LBlocks[2].Text;
      End;
   End
Else
   Begin
   If LNeedQR Then
      Begin
      LR := RectF(0.54 + LDx, 0.25 + LDy, 0.84 + LDx, 0.50 + LDy);
      PushBarcode(
         'https://www.fazenda.pr.gov.br/nfce/qrcode?p=41261212345678000199650010000048121000048123|2|1|1|ABCD',
         TNeoBarcodeFormat.bfQRCode, LR, -0.007);
      End;

   If LNeedBar Then
      Begin
      LR := RectF(0.12 - LDx, 0.56 + LDy, 0.88 - LDx, 0.68 + LDy);
      PushBarcode('34191090080000089050012345678901234567890123', TNeoBarcodeFormat.bfITF, LR, 0.002);
      End;

   If LNeedOCR Then
      Begin
      SetLength(LBlocks, 2);
      LBlocks[0] := MakeBlock('Boleto Bancario - Vencimento 15/12/2026', RectF(0.14, 0.14 + LDy, 0.86, 0.21 + LDy));
      LBlocks[1] := MakeBlock('Valor Documento: R$ 890,50 | Tel: (41) 99876-5432', RectF(0.12 + LDx, 0.74, 0.88 + LDx, 0.81));
      Result.OCR.Blocks   := LBlocks;
      Result.OCR.FullText := LBlocks[0].Text + sLineBreak + LBlocks[1].Text;
      End;
   End;

Result.Barcodes := LItems;
End;

Procedure TNeoVisionFakeBackend.OnTimerTick(Sender : TObject);
Var
   LRes : TNeoVisionFrameResult;
Begin
If (Not FRunning) Or (FMode = TNeoVisionMode.vmOff) Or (Not Assigned(FOnResult)) Then
   Exit;
LRes := BuildSimulatedFrame;
FOnResult(LRes);
End;

End.
