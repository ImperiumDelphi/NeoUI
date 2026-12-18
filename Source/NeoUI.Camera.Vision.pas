{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Camera.Vision — Scanner unificado de QRCode, Código de Barras e OCR
  acoplado à TNeoCamera, com multi-detecção (Bounds + Corners + Format + Kind +
  RawValue), Overlay Skia 60fps (Mira, Laser e Caixas Clicáveis), Smart Parsers
  BR, Beep/Haptics e backends Android (ML Kit), iOS (Vision) e Windows (Fake).
*******************************************************************************}
Unit NeoUI.Camera.Vision;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Ani,
   NeoUI.Camera.Vision.Types;

Type
   TNeoCameraScanner = Class;

   { Mini-DSL: Modo de Captura Vision }
   TNeoVisionModePicker = Record
   Private
      FOwner : TNeoCameraScanner;
   Public
      Class Function Make(aOwner : TNeoCameraScanner) : TNeoVisionModePicker; Static;
      Function Off          : TNeoCameraScanner;
      Function QRCode       : TNeoCameraScanner;
      Function Barcode      : TNeoCameraScanner;
      Function BarcodeAndQR : TNeoCameraScanner;
      Function OCR          : TNeoCameraScanner;
      Function All          : TNeoCameraScanner;
   End;

   { Mini-DSL: Estilo do Overlay Skia }
   TNeoVisionOverlayPicker = Record
   Private
      FOwner : TNeoCameraScanner;
   Public
      Class Function Make(aOwner : TNeoCameraScanner) : TNeoVisionOverlayPicker; Static;
      Function None         : TNeoCameraScanner;
      Function Reticle      : TNeoCameraScanner;
      Function ReticleLaser : TNeoCameraScanner;
      Function BoxesOnly    : TNeoCameraScanner;
   End;

   { Controlador acoplado à TNeoCamera }
   TNeoCameraScanner = Class
   Private
      [Weak] FOwnerCamera : TNeoCoreControl;
      FBackend            : INeoVisionBackend;
      FMode               : TNeoVisionMode;
      FOverlayStyle       : TNeoVisionOverlayStyle;
      FHighlightDetected  : Boolean;
      FRestrictToROI      : Boolean;
      FROIRect            : TRectF;
      FThrottleMs         : Integer;
      FCooldownMs         : Integer;
      FBeepOnDetect       : Boolean;
      FVibrateOnDetect    : Boolean;
      FReticleColor       : TAlphaColor;
      FLaserColor         : TAlphaColor;
      FBarcodeBoxColor    : TAlphaColor;
      FOCRBoxColor        : TAlphaColor;

      { Últimos resultados para renderização no overlay e hit-test }
      FLastBarcodes       : TNeoBarcodeArray;
      FLastOCR            : TNeoOCRResult;
      FLastSingleRaw      : String;
      FLastSingleTick     : UInt64;
      FDetectFlashAlpha   : Single;
      FLaserPos           : Single;
      FLaserDir           : Single;
      FLaserAnimId        : Integer;
      FFlashAnimId        : Integer;
      FScrimPaint         : ISkPaint;
      FCornerPaint        : ISkPaint;
      FLaserPaint         : ISkPaint;
      FBoxFillPaint       : ISkPaint;
      FBoxStrokePaint     : ISkPaint;
      FPillPaint          : ISkPaint;
      FTextPaint          : ISkPaint;
      FPathBuilder        : ISkPathBuilder;
      FRoundRect          : ISkRoundRect;

      { Callbacks }
      FOnBarcodes         : TNeoOnBarcodesEvent;
      FOnBarcode          : TNeoOnBarcodeEvent;
      FOnBarcodeTap       : TNeoOnBarcodeEvent;
      FOnOCR              : TNeoOnOCREvent;
      FOnOCRBlockTap      : TNeoOnOCRBlockEvent;
      FOnError            : TProc<String>;

      Procedure EnsureBackend;
      Procedure InvalidateOwner;
      Procedure StartLaserAnimation;
      Procedure StopLaserAnimation;
      Procedure TriggerDetectFeedback;
      Procedure HandleBackendResult(Const aResult : TNeoVisionFrameResult);
      Procedure HandleBackendError(Const aError : String);
      Function  FilterBarcodesByROI(Const aItems : TNeoBarcodeArray) : TNeoBarcodeArray;
      Function  FilterOCRByROI(Const aOCR : TNeoOCRResult) : TNeoOCRResult;
      Function  SelectPrimaryBarcode(Const aItems : TNeoBarcodeArray) : Integer;
      Function  MakeBadgeLabel(Const aItem : TNeoBarcodeItem) : String;
   Public
      Constructor Create(aOwnerCamera : TNeoCoreControl);
      Destructor  Destroy; Override;

      { Setters internos das Mini-DSLs }
      Procedure SetModeInternal(Const aMode : TNeoVisionMode);
      Procedure SetOverlayInternal(Const aStyle : TNeoVisionOverlayStyle);

      { Mini-DSLs fluentes }
      Function Mode    : TNeoVisionModePicker;
      Function Overlay : TNeoVisionOverlayPicker;

      { API Fluente }
      Function HighlightDetected(Const aValue : Boolean = True) : TNeoCameraScanner;
      Function RestrictToROI    (Const aValue : Boolean = True) : TNeoCameraScanner;
      Function ROIRect          (Const aNormRect : TRectF)      : TNeoCameraScanner;
      Function ThrottleMs       (Const aMs : Integer)           : TNeoCameraScanner;
      Function CooldownMs       (Const aMs : Integer)           : TNeoCameraScanner;
      Function BeepOnDetect     (Const aValue : Boolean = True) : TNeoCameraScanner;
      Function VibrateOnDetect  (Const aValue : Boolean = True) : TNeoCameraScanner;
      Function ReticleColor     (Const aColor : TAlphaColor)    : TNeoCameraScanner;
      Function LaserColor       (Const aColor : TAlphaColor)    : TNeoCameraScanner;
      Function BarcodeBoxColor  (Const aColor : TAlphaColor)    : TNeoCameraScanner;
      Function OCRBoxColor      (Const aColor : TAlphaColor)    : TNeoCameraScanner;

      Function OnBarcodes   (Const aProc : TNeoOnBarcodesEvent) : TNeoCameraScanner;
      Function OnBarcode    (Const aProc : TNeoOnBarcodeEvent)  : TNeoCameraScanner;
      Function OnBarcodeTap (Const aProc : TNeoOnBarcodeEvent)  : TNeoCameraScanner;
      Function OnOCR        (Const aProc : TNeoOnOCREvent)      : TNeoCameraScanner;
      Function OnOCRBlockTap(Const aProc : TNeoOnOCRBlockEvent) : TNeoCameraScanner;
      Function OnError      (Const aProc : TProc<String>)       : TNeoCameraScanner;

      { Controle de execução }
      Function  Start : TNeoCameraScanner;
      Function  Stop  : TNeoCameraScanner;
      Procedure ScanBitmap(aBitmap : TBitmap);
      Procedure NextSimulatedScene;
      Function  Done : TNeoCoreControl;

      { Hooks chamados internamente por TNeoCamera }
      Procedure ProcessCameraFrame(Const aFrame : TNeoCameraFrame);
      Procedure PaintOverlay(Const aCanvas : ISkCanvas; Const aViewRect : TRectF);
      Function  HandleTap(Const aPt : TPointF; Const aViewRect : TRectF) : Boolean;

      { Propriedades de leitura }
      Property PropMode         : TNeoVisionMode         Read FMode;
      Property PropOverlayStyle : TNeoVisionOverlayStyle Read FOverlayStyle;
      Property LastBarcodes     : TNeoBarcodeArray       Read FLastBarcodes;
      Property LastOCR          : TNeoOCRResult          Read FLastOCR;
   End;

Implementation

Uses
   NeoUI.Sound,
   NeoUI.Hardware,
   NeoUI.Haptics,
   {$IFDEF ANDROID}
   NeoUI.Camera.Vision.Android;
   {$ELSE}
   {$IFDEF IOS}
   NeoUI.Camera.Vision.iOS;
   {$ELSE}
   NeoUI.Camera.Vision.Fake;
   {$ENDIF}
   {$ENDIF}

{ TNeoVisionModePicker }

Class Function TNeoVisionModePicker.Make(aOwner : TNeoCameraScanner) : TNeoVisionModePicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoVisionModePicker.Off : TNeoCameraScanner;
Begin
FOwner.SetModeInternal(TNeoVisionMode.vmOff);
Result := FOwner;
End;

Function TNeoVisionModePicker.QRCode : TNeoCameraScanner;
Begin
FOwner.SetModeInternal(TNeoVisionMode.vmQRCode);
Result := FOwner;
End;

Function TNeoVisionModePicker.Barcode : TNeoCameraScanner;
Begin
FOwner.SetModeInternal(TNeoVisionMode.vmBarcode);
Result := FOwner;
End;

Function TNeoVisionModePicker.BarcodeAndQR : TNeoCameraScanner;
Begin
FOwner.SetModeInternal(TNeoVisionMode.vmBarcodeAndQR);
Result := FOwner;
End;

Function TNeoVisionModePicker.OCR : TNeoCameraScanner;
Begin
FOwner.SetModeInternal(TNeoVisionMode.vmOCR);
Result := FOwner;
End;

Function TNeoVisionModePicker.All : TNeoCameraScanner;
Begin
FOwner.SetModeInternal(TNeoVisionMode.vmAll);
Result := FOwner;
End;

{ TNeoVisionOverlayPicker }

Class Function TNeoVisionOverlayPicker.Make(aOwner : TNeoCameraScanner) : TNeoVisionOverlayPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoVisionOverlayPicker.None : TNeoCameraScanner;
Begin
FOwner.SetOverlayInternal(TNeoVisionOverlayStyle.voNone);
Result := FOwner;
End;

Function TNeoVisionOverlayPicker.Reticle : TNeoCameraScanner;
Begin
FOwner.SetOverlayInternal(TNeoVisionOverlayStyle.voReticle);
Result := FOwner;
End;

Function TNeoVisionOverlayPicker.ReticleLaser : TNeoCameraScanner;
Begin
FOwner.SetOverlayInternal(TNeoVisionOverlayStyle.voReticleLaser);
Result := FOwner;
End;

Function TNeoVisionOverlayPicker.BoxesOnly : TNeoCameraScanner;
Begin
FOwner.SetOverlayInternal(TNeoVisionOverlayStyle.voBoxesOnly);
Result := FOwner;
End;

{ TNeoCameraScanner }

Constructor TNeoCameraScanner.Create(aOwnerCamera : TNeoCoreControl);
Begin
Inherited Create;
FOwnerCamera       := aOwnerCamera;
FMode              := TNeoVisionMode.vmOff;
FOverlayStyle      := TNeoVisionOverlayStyle.voReticleLaser;
FHighlightDetected := True;
FRestrictToROI     := False;
FROIRect           := RectF(0.10, 0.18, 0.90, 0.76);
FThrottleMs        := 200;
FCooldownMs        := 1500;
FBeepOnDetect      := False;
FVibrateOnDetect   := False;
FReticleColor      := $FFFFFFFF;
FLaserColor        := $FF10B981;
FBarcodeBoxColor   := $FF10B981;
FOCRBoxColor       := $FF38BDF8;
FLastSingleTick    := 0;
FDetectFlashAlpha  := 0.0;
FLaserPos          := 0.0;
FLaserDir          := 1.0;
FLaserAnimId       := 0;
FFlashAnimId       := 0;
FScrimPaint        := TSkPaint.Create;
FCornerPaint       := TSkPaint.Create;
FCornerPaint.AntiAlias := True;
FLaserPaint        := TSkPaint.Create;
FLaserPaint.AntiAlias := True;
FBoxFillPaint      := TSkPaint.Create;
FBoxFillPaint.AntiAlias := True;
FBoxStrokePaint    := TSkPaint.Create;
FBoxStrokePaint.AntiAlias := True;
FPillPaint         := TSkPaint.Create;
FPillPaint.AntiAlias := True;
FTextPaint         := TSkPaint.Create;
FTextPaint.AntiAlias := True;
FPathBuilder       := TSkPathBuilder.Create;
FRoundRect         := TSkRoundRect.Create;
End;

Destructor TNeoCameraScanner.Destroy;
Begin
StopLaserAnimation;
TNeoAnimator.CancelAnimation(FFlashAnimId);
FFlashAnimId := 0;
If FBackend <> Nil Then
   Begin
   FBackend.Stop;
   FBackend := Nil;
   End;
Inherited Destroy;
End;

Procedure TNeoCameraScanner.EnsureBackend;
Var
   LOnRes : TProc<TNeoVisionFrameResult>;
   LOnErr : TProc<String>;
Begin
If FBackend <> Nil Then
   Exit;
LOnRes := Procedure(aRes : TNeoVisionFrameResult)
   Begin
   HandleBackendResult(aRes);
   End;
LOnErr := Procedure(aErr : String)
   Begin
   HandleBackendError(aErr);
   End;
{$IFDEF ANDROID}
FBackend := TNeoVisionAndroidBackend.Create(LOnRes, LOnErr);
{$ELSE}
{$IFDEF IOS}
FBackend := TNeoVisionIOSBackend.Create(LOnRes, LOnErr);
{$ELSE}
If Assigned(LOnErr) Then ;
FBackend := TNeoVisionFakeBackend.Create(LOnRes);
{$ENDIF}
{$ENDIF}
FBackend.Configure(FMode, FThrottleMs);
End;

Procedure TNeoCameraScanner.InvalidateOwner;
Begin
If FOwnerCamera <> Nil Then
   FOwnerCamera.InvalidateControl;
End;

Procedure TNeoCameraScanner.StartLaserAnimation;
Var
   LFrom, LTo : Single;
Begin
If (FMode = TNeoVisionMode.vmOff) Or (FOverlayStyle <> TNeoVisionOverlayStyle.voReticleLaser) Then
   Begin
   StopLaserAnimation;
   Exit;
   End;
If FLaserAnimId <> 0 Then
   Exit;
If FLaserDir >= 0 Then
   Begin
   LFrom := 0.0;
   LTo   := 1.0;
   End
Else
   Begin
   LFrom := 1.0;
   LTo   := 0.0;
   End;

FLaserAnimId := TNeoAnimator.Setup
   .StartFrom(LFrom)
   .FinishAt(LTo)
   .Duration(1.5)
   .AniType.InOut
   .Interpolation.Quadratic
   .AnimateFloat(Procedure(aIdx : Integer; aVal : Single)
      Begin
      FLaserPos := aVal;
      InvalidateOwner;
      End)
   .OnFinish(Procedure
      Begin
      FLaserAnimId := 0;
      FLaserDir    := -FLaserDir;
      If (FMode <> TNeoVisionMode.vmOff) And (FOverlayStyle = TNeoVisionOverlayStyle.voReticleLaser) Then
         StartLaserAnimation;
      End)
   .Start;
End;

Procedure TNeoCameraScanner.StopLaserAnimation;
Begin
If FLaserAnimId <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FLaserAnimId);
   FLaserAnimId := 0;
   End;
End;

Procedure TNeoCameraScanner.TriggerDetectFeedback;
Begin
If FBeepOnDetect Then
   Sound.UI.Success.Play;
If FVibrateOnDetect Then
   Hardware.Haptics.Success;

TNeoAnimator.CancelAnimation(FFlashAnimId);
FDetectFlashAlpha := 1.0;
FFlashAnimId := TNeoAnimator.Setup
   .StartFrom(1.0)
   .FinishAt(0.0)
   .Duration(0.45)
   .AniType.EaseOut
   .Interpolation.Cubic
   .AnimateFloat(Procedure(aIdx : Integer; aVal : Single)
      Begin
      FDetectFlashAlpha := aVal;
      InvalidateOwner;
      End)
   .OnFinish(Procedure
      Begin
      FFlashAnimId      := 0;
      FDetectFlashAlpha := 0.0;
      InvalidateOwner;
      End)
   .Start;
End;

Function TNeoCameraScanner.FilterBarcodesByROI(Const aItems : TNeoBarcodeArray) : TNeoBarcodeArray;
Var
   Li, LCnt : Integer;
   LCtr     : TPointF;
Begin
If (Not FRestrictToROI) Or (Length(aItems) = 0) Then
   Exit(aItems);
LCnt := 0;
SetLength(Result, Length(aItems));
For Li := 0 To High(aItems) Do
   Begin
   LCtr := aItems[Li].Bounds.CenterPoint;
   If FROIRect.Contains(LCtr) Then
      Begin
      Result[LCnt] := aItems[Li];
      Inc(LCnt);
      End;
   End;
SetLength(Result, LCnt);
End;

Function TNeoCameraScanner.FilterOCRByROI(Const aOCR : TNeoOCRResult) : TNeoOCRResult;
Var
   Li, LCnt : Integer;
   LCtr     : TPointF;
   LSB      : TStringBuilder;
Begin
If (Not FRestrictToROI) Or (Length(aOCR.Blocks) = 0) Then
   Exit(aOCR);
Result := Default(TNeoOCRResult);
SetLength(Result.Blocks, Length(aOCR.Blocks));
LCnt := 0;
LSB  := TStringBuilder.Create;
Try
   For Li := 0 To High(aOCR.Blocks) Do
      Begin
      LCtr := aOCR.Blocks[Li].Bounds.CenterPoint;
      If FROIRect.Contains(LCtr) Then
         Begin
         Result.Blocks[LCnt] := aOCR.Blocks[Li];
         Inc(LCnt);
         If LSB.Length > 0 Then
            LSB.AppendLine;
         LSB.Append(aOCR.Blocks[Li].Text);
         End;
      End;
   SetLength(Result.Blocks, LCnt);
   Result.FullText := LSB.ToString;
Finally
   LSB.Free;
   End;
End;

Function TNeoCameraScanner.SelectPrimaryBarcode(Const aItems : TNeoBarcodeArray) : Integer;
Var
   Li        : Integer;
   LBestDist : Single;
   LDist     : Single;
   LTarget   : TPointF;
   LCtr      : TPointF;
Begin
Result := -1;
If Length(aItems) = 0 Then
   Exit;
LTarget   := FROIRect.CenterPoint;
LBestDist := 1e9;
For Li := 0 To High(aItems) Do
   Begin
   LCtr  := aItems[Li].Bounds.CenterPoint;
   LDist := Hypot(LCtr.X - LTarget.X, LCtr.Y - LTarget.Y);
   If LDist < LBestDist Then
      Begin
      LBestDist := LDist;
      Result    := Li;
      End;
   End;
End;

Procedure TNeoCameraScanner.HandleBackendResult(Const aResult : TNeoVisionFrameResult);
Var
   LBarcodes : TNeoBarcodeArray;
   LOCR      : TNeoOCRResult;
   LMainIdx  : Integer;
   LNow      : UInt64;
   LMainItem : TNeoBarcodeItem;
Begin
If FMode = TNeoVisionMode.vmOff Then
   Exit;

LBarcodes     := FilterBarcodesByROI(aResult.Barcodes);
LOCR          := FilterOCRByROI(aResult.OCR);
FLastBarcodes := LBarcodes;
FLastOCR      := LOCR;

If Length(LBarcodes) > 0 Then
   Begin
   If Assigned(FOnBarcodes) Then
      FOnBarcodes(LBarcodes);

   LMainIdx := SelectPrimaryBarcode(LBarcodes);
   If LMainIdx >= 0 Then
      Begin
      LMainItem := LBarcodes[LMainIdx];
      LNow      := TThread.GetTickCount64;
      If (LMainItem.RawValue <> FLastSingleRaw) Or ((LNow - FLastSingleTick) >= UInt64(FCooldownMs)) Then
         Begin
         FLastSingleRaw  := LMainItem.RawValue;
         FLastSingleTick := LNow;
         TriggerDetectFeedback;
         If Assigned(FOnBarcode) Then
            FOnBarcode(LMainItem);
         End;
      End;
   End;

If (Not LOCR.IsEmpty) And Assigned(FOnOCR) Then
   FOnOCR(LOCR);

InvalidateOwner;
End;

Procedure TNeoCameraScanner.HandleBackendError(Const aError : String);
Begin
If Assigned(FOnError) Then
   FOnError(aError);
End;

Procedure TNeoCameraScanner.SetModeInternal(Const aMode : TNeoVisionMode);
Begin
FMode := aMode;
FLastBarcodes := Nil;
FLastOCR      := Default(TNeoOCRResult);
If FMode = TNeoVisionMode.vmOff Then
   Begin
   StopLaserAnimation;
   If FBackend <> Nil Then
      FBackend.Stop;
   End
Else
   Begin
   EnsureBackend;
   FBackend.Configure(FMode, FThrottleMs);
   FBackend.Start;
   StartLaserAnimation;
   End;
InvalidateOwner;
End;

Procedure TNeoCameraScanner.SetOverlayInternal(Const aStyle : TNeoVisionOverlayStyle);
Begin
FOverlayStyle := aStyle;
If (FMode <> TNeoVisionMode.vmOff) And (FOverlayStyle = TNeoVisionOverlayStyle.voReticleLaser) Then
   StartLaserAnimation
Else
   StopLaserAnimation;
InvalidateOwner;
End;

Function TNeoCameraScanner.Mode : TNeoVisionModePicker;
Begin
Result := TNeoVisionModePicker.Make(Self);
End;

Function TNeoCameraScanner.Overlay : TNeoVisionOverlayPicker;
Begin
Result := TNeoVisionOverlayPicker.Make(Self);
End;

Function TNeoCameraScanner.HighlightDetected(Const aValue : Boolean) : TNeoCameraScanner;
Begin
FHighlightDetected := aValue;
InvalidateOwner;
Result := Self;
End;

Function TNeoCameraScanner.RestrictToROI(Const aValue : Boolean) : TNeoCameraScanner;
Begin
FRestrictToROI := aValue;
Result := Self;
End;

Function TNeoCameraScanner.ROIRect(Const aNormRect : TRectF) : TNeoCameraScanner;
Begin
FROIRect := aNormRect;
InvalidateOwner;
Result := Self;
End;

Function TNeoCameraScanner.ThrottleMs(Const aMs : Integer) : TNeoCameraScanner;
Begin
FThrottleMs := Max(50, aMs);
If FBackend <> Nil Then
   FBackend.Configure(FMode, FThrottleMs);
Result := Self;
End;

Function TNeoCameraScanner.CooldownMs(Const aMs : Integer) : TNeoCameraScanner;
Begin
FCooldownMs := Max(0, aMs);
Result := Self;
End;

Function TNeoCameraScanner.BeepOnDetect(Const aValue : Boolean) : TNeoCameraScanner;
Begin
FBeepOnDetect := aValue;
Result := Self;
End;

Function TNeoCameraScanner.VibrateOnDetect(Const aValue : Boolean) : TNeoCameraScanner;
Begin
FVibrateOnDetect := aValue;
Result := Self;
End;

Function TNeoCameraScanner.ReticleColor(Const aColor : TAlphaColor) : TNeoCameraScanner;
Begin
FReticleColor := aColor;
InvalidateOwner;
Result := Self;
End;

Function TNeoCameraScanner.LaserColor(Const aColor : TAlphaColor) : TNeoCameraScanner;
Begin
FLaserColor := aColor;
InvalidateOwner;
Result := Self;
End;

Function TNeoCameraScanner.BarcodeBoxColor(Const aColor : TAlphaColor) : TNeoCameraScanner;
Begin
FBarcodeBoxColor := aColor;
InvalidateOwner;
Result := Self;
End;

Function TNeoCameraScanner.OCRBoxColor(Const aColor : TAlphaColor) : TNeoCameraScanner;
Begin
FOCRBoxColor := aColor;
InvalidateOwner;
Result := Self;
End;

Function TNeoCameraScanner.OnBarcodes(Const aProc : TNeoOnBarcodesEvent) : TNeoCameraScanner;
Begin
FOnBarcodes := aProc;
Result := Self;
End;

Function TNeoCameraScanner.OnBarcode(Const aProc : TNeoOnBarcodeEvent) : TNeoCameraScanner;
Begin
FOnBarcode := aProc;
Result := Self;
End;

Function TNeoCameraScanner.OnBarcodeTap(Const aProc : TNeoOnBarcodeEvent) : TNeoCameraScanner;
Begin
FOnBarcodeTap := aProc;
Result := Self;
End;

Function TNeoCameraScanner.OnOCR(Const aProc : TNeoOnOCREvent) : TNeoCameraScanner;
Begin
FOnOCR := aProc;
Result := Self;
End;

Function TNeoCameraScanner.OnOCRBlockTap(Const aProc : TNeoOnOCRBlockEvent) : TNeoCameraScanner;
Begin
FOnOCRBlockTap := aProc;
Result := Self;
End;

Function TNeoCameraScanner.OnError(Const aProc : TProc<String>) : TNeoCameraScanner;
Begin
FOnError := aProc;
Result := Self;
End;

Function TNeoCameraScanner.Start : TNeoCameraScanner;
Begin
If FMode = TNeoVisionMode.vmOff Then
   FMode := TNeoVisionMode.vmBarcodeAndQR;
EnsureBackend;
FBackend.Configure(FMode, FThrottleMs);
FBackend.Start;
StartLaserAnimation;
InvalidateOwner;
Result := Self;
End;

Function TNeoCameraScanner.Stop : TNeoCameraScanner;
Begin
StopLaserAnimation;
If FBackend <> Nil Then
   FBackend.Stop;
FLastBarcodes := Nil;
FLastOCR      := Default(TNeoOCRResult);
InvalidateOwner;
Result := Self;
End;

Procedure TNeoCameraScanner.ScanBitmap(aBitmap : TBitmap);
Var
   LData   : TBitmapData;
   LPixels : TBytes;
   LRowLen : Integer;
   Ly      : Integer;
Begin
If (aBitmap = Nil) Or (aBitmap.Width <= 0) Or (aBitmap.Height <= 0) Then
   Exit;
If FMode = TNeoVisionMode.vmOff Then
   FMode := TNeoVisionMode.vmAll;
EnsureBackend;
FBackend.Configure(FMode, FThrottleMs);

If aBitmap.Map(TMapAccess.Read, LData) Then
   Try
      LRowLen := aBitmap.Width * 4;
      SetLength(LPixels, LRowLen * aBitmap.Height);
      For Ly := 0 To aBitmap.Height - 1 Do
         Move(PByte(LData.Data)[Ly * LData.Pitch], LPixels[Ly * LRowLen], LRowLen);
   Finally
      aBitmap.Unmap(LData);
      End;
FBackend.ScanImage(aBitmap.Width, aBitmap.Height, LPixels);
End;

Procedure TNeoCameraScanner.NextSimulatedScene;
Begin
{$IF Not Defined(ANDROID) And Not Defined(IOS)}
EnsureBackend;
If FBackend Is TNeoVisionFakeBackend Then
   TNeoVisionFakeBackend(FBackend).NextScene;
{$ENDIF}
End;

Function TNeoCameraScanner.Done : TNeoCoreControl;
Begin
Result := FOwnerCamera;
End;

Procedure TNeoCameraScanner.ProcessCameraFrame(Const aFrame : TNeoCameraFrame);
Begin
If (FMode = TNeoVisionMode.vmOff) Or (FBackend = Nil) Then
   Exit;
FBackend.ProcessFrame(aFrame);
End;

Function TNeoCameraScanner.MakeBadgeLabel(Const aItem : TNeoBarcodeItem) : String;
Var
   LPix : TNeoPixInfo;
   LBol : TNeoBoletoInfo;
   LVal : String;
Begin
If aItem.IsPix Then
   Begin
   LPix := aItem.ParsePix;
   If LPix.Amount > 0 Then
      Exit(Format('Pix · R$ %.2f', [LPix.Amount]))
   Else
      Exit('Pix · ' + Copy(LPix.MerchantName, 1, 18));
   End;
If aItem.IsBoleto Then
   Begin
   LBol := aItem.ParseBoleto;
   If LBol.Amount > 0 Then
      Exit(Format('Boleto · R$ %.2f', [LBol.Amount]))
   Else
      Exit('Boleto · Banco ' + LBol.BankCode);
   End;
LVal := aItem.DisplayValue;
If Length(LVal) > 20 Then
   LVal := Copy(LVal, 1, 19) + #$2026;
Result := aItem.FormatName + ' ' + #$00B7 + ' ' + LVal;
End;

Procedure TNeoCameraScanner.PaintOverlay(Const aCanvas : ISkCanvas; Const aViewRect : TRectF);
Var
   LROI       : TRectF;
   LScrimP    : ISkPaint;
   LCornerP   : ISkPaint;
   LLaserP    : ISkPaint;
   LBoxFillP  : ISkPaint;
   LBoxStrP   : ISkPaint;
   LPillP     : ISkPaint;
   LTxtP      : ISkPaint;
   LFont      : ISkFont;
   LRRect     : ISkRoundRect;
   LBld       : ISkPathBuilder;
   LCornerLen : Single;
   LRad       : Single;
   LRadii     : TSkRoundRectRadii;
   LLaserY    : Single;
   Li, Lj     : Integer;
   LBox       : TRectF;
   LPts       : TArray<TPointF>;
   LLbl       : String;
   LTw        : Single;
   LPillR     : TRectF;
   LRetColor  : TAlphaColor;
Begin
If (FMode = TNeoVisionMode.vmOff) Or (FOverlayStyle = TNeoVisionOverlayStyle.voNone) Then
   Exit;
If (aViewRect.Width <= 10) Or (aViewRect.Height <= 10) Then
   Exit;

LROI := RectF(
   aViewRect.Left + FROIRect.Left   * aViewRect.Width,
   aViewRect.Top  + FROIRect.Top    * aViewRect.Height,
   aViewRect.Left + FROIRect.Right  * aViewRect.Width,
   aViewRect.Top  + FROIRect.Bottom * aViewRect.Height);

{ 1. Máscara escurecida + Mira + Laser (quando Reticle ou ReticleLaser) }
If FOverlayStyle In [TNeoVisionOverlayStyle.voReticle, TNeoVisionOverlayStyle.voReticleLaser] Then
   Begin
   LRad := 16.0;
   LRadii[TSkRoundRectCorner.UpperLeft]  := PointF(LRad, LRad);
   LRadii[TSkRoundRectCorner.UpperRight] := PointF(LRad, LRad);
   LRadii[TSkRoundRectCorner.LowerRight] := PointF(LRad, LRad);
   LRadii[TSkRoundRectCorner.LowerLeft]  := PointF(LRad, LRad);
   FRoundRect.SetRect(LROI, LRadii);
   LRRect := FRoundRect;

   { Scrim escurecido ao redor da janela de mira }
   aCanvas.Save;
   Try
      aCanvas.ClipRoundRect(LRRect, TSkClipOp.Difference, True);
      LScrimP       := FScrimPaint;
      LScrimP.Color := $78000000;
      aCanvas.DrawRect(aViewRect, LScrimP);
   Finally
      aCanvas.Restore;
      End;

   { Cantos arredondados da mira (pulsa verde na detecção) }
   If FDetectFlashAlpha > 0.05 Then
      LRetColor := FBarcodeBoxColor
   Else
      LRetColor := FReticleColor;

   LCornerP             := FCornerPaint;
   LCornerP.AntiAlias   := True;
   LCornerP.Style       := TSkPaintStyle.Stroke;
   LCornerP.StrokeWidth := 3.5;
   LCornerP.StrokeCap   := TSkStrokeCap.Round;
   LCornerP.Color       := LRetColor;

   LCornerLen := Min(28.0, Min(LROI.Width, LROI.Height) * 0.20);
   LBld := FPathBuilder;
   { Topo-Esquerdo }
   LBld.MoveTo(LROI.Left, LROI.Top + LCornerLen);
   LBld.LineTo(LROI.Left, LROI.Top + LRad);
   LBld.QuadTo(LROI.Left, LROI.Top, LROI.Left + LRad, LROI.Top);
   LBld.LineTo(LROI.Left + LCornerLen, LROI.Top);
   { Topo-Direito }
   LBld.MoveTo(LROI.Right - LCornerLen, LROI.Top);
   LBld.LineTo(LROI.Right - LRad, LROI.Top);
   LBld.QuadTo(LROI.Right, LROI.Top, LROI.Right, LROI.Top + LRad);
   LBld.LineTo(LROI.Right, LROI.Top + LCornerLen);
   { Base-Direito }
   LBld.MoveTo(LROI.Right, LROI.Bottom - LCornerLen);
   LBld.LineTo(LROI.Right, LROI.Bottom - LRad);
   LBld.QuadTo(LROI.Right, LROI.Bottom, LROI.Right - LRad, LROI.Bottom);
   LBld.LineTo(LROI.Right - LCornerLen, LROI.Bottom);
   { Base-Esquerdo }
   LBld.MoveTo(LROI.Left + LCornerLen, LROI.Bottom);
   LBld.LineTo(LROI.Left + LRad, LROI.Bottom);
   LBld.QuadTo(LROI.Left, LROI.Bottom, LROI.Left, LROI.Bottom - LRad);
   LBld.LineTo(LROI.Left, LROI.Bottom - LCornerLen);
   aCanvas.DrawPath(LBld.Detach, LCornerP);

   { Linha Laser Animada 60fps }
   If FOverlayStyle = TNeoVisionOverlayStyle.voReticleLaser Then
      Begin
      LLaserY := LROI.Top + 12.0 + FLaserPos * Max(4.0, LROI.Height - 24.0);
      LLaserP             := FLaserPaint;
      LLaserP.AntiAlias   := True;
      LLaserP.Style       := TSkPaintStyle.Stroke;
      LLaserP.StrokeWidth := 2.4;
      LLaserP.Shader      := TSkShader.MakeGradientLinear(
         PointF(LROI.Left + 8, LLaserY),
         PointF(LROI.Right - 8, LLaserY),
         [TAlphaColors.Null, FLaserColor, TAlphaColors.Null],
         [0.0, 0.5, 1.0]);
      aCanvas.DrawLine(LROI.Left + 8, LLaserY, LROI.Right - 8, LLaserY, LLaserP);
      End;
   End;

If Not FHighlightDetected Then
   Exit;

LFont := TNeoCoreControl.CachedFont('Segoe UI', 11.0, TSkFontStyle.Bold);

LBoxFillP           := FBoxFillPaint;
LBoxFillP.AntiAlias := True;
LBoxFillP.Style     := TSkPaintStyle.Fill;

LBoxStrP             := FBoxStrokePaint;
LBoxStrP.AntiAlias   := True;
LBoxStrP.Style       := TSkPaintStyle.Stroke;
LBoxStrP.StrokeWidth := 2.2;
LBoxStrP.StrokeJoin  := TSkStrokeJoin.Round;

LPillP           := FPillPaint;
LPillP.AntiAlias := True;
LPillP.Style     := TSkPaintStyle.Fill;

LTxtP           := FTextPaint;
LTxtP.AntiAlias := True;
LTxtP.Color     := $FFFFFFFF;

{ 2. Caixas dos Blocos OCR detectados }
If Length(FLastOCR.Blocks) > 0 Then
   Begin
   LBoxFillP.Color := (FOCRBoxColor And $00FFFFFF) Or $30000000;
   LBoxStrP.Color  := FOCRBoxColor;
   LBoxStrP.StrokeWidth := 1.6;
   For Li := 0 To High(FLastOCR.Blocks) Do
      Begin
      LBox := FLastOCR.Blocks[Li].BoundsInRect(aViewRect);
      If (LBox.Width <= 2) Or (LBox.Height <= 2) Then Continue;
      aCanvas.DrawRoundRect(LBox, 6, 6, LBoxFillP);
      aCanvas.DrawRoundRect(LBox, 6, 6, LBoxStrP);
      End;
   End;

{ 3. Polígonos / Caixas + Badges de TODOS os QRCodes/Barcodes detectados }
If Length(FLastBarcodes) > 0 Then
   Begin
   LBoxFillP.Color      := (FBarcodeBoxColor And $00FFFFFF) Or $38000000;
   LBoxStrP.Color       := FBarcodeBoxColor;
   LBoxStrP.StrokeWidth := 2.4;
   LPillP.Color         := $E60F172A;

   For Li := 0 To High(FLastBarcodes) Do
      Begin
      LBox := FLastBarcodes[Li].BoundsInRect(aViewRect);
      LPts := FLastBarcodes[Li].CornersInRect(aViewRect);
      If Length(LPts) >= 4 Then
         Begin
         LBld := FPathBuilder;
         LBld.MoveTo(LPts[0].X, LPts[0].Y);
         For Lj := 1 To High(LPts) Do
            LBld.LineTo(LPts[Lj].X, LPts[Lj].Y);
         LBld.Close;
         Var LPoly : ISkPath := LBld.Detach;
         aCanvas.DrawPath(LPoly, LBoxFillP);
         aCanvas.DrawPath(LPoly, LBoxStrP);
         End
      Else If (LBox.Width > 2) And (LBox.Height > 2) Then
         Begin
         aCanvas.DrawRoundRect(LBox, 8, 8, LBoxFillP);
         aCanvas.DrawRoundRect(LBox, 8, 8, LBoxStrP);
         End;

      LLbl   := MakeBadgeLabel(FLastBarcodes[Li]);
      LTw    := LFont.MeasureText(LLbl);
      LPillR := RectF(
         EnsureRange(LBox.CenterPoint.X - (LTw * 0.5) - 8, aViewRect.Left + 6, Max(aViewRect.Left + 6, aViewRect.Right - LTw - 22)),
         Max(aViewRect.Top + 6, LBox.Top - 24),
         0, 0);
      LPillR.Right  := LPillR.Left + LTw + 16;
      LPillR.Bottom := LPillR.Top + 20;
      aCanvas.DrawRoundRect(LPillR, 10, 10, LPillP);
      aCanvas.DrawSimpleText(LLbl, LPillR.Left + 8, LPillR.Top + 14, LFont, LTxtP);
      End;
   End;
End;

Function TNeoCameraScanner.HandleTap(Const aPt : TPointF; Const aViewRect : TRectF) : Boolean;
Var
   Li   : Integer;
   LBox : TRectF;
Begin
Result := False;
If FMode = TNeoVisionMode.vmOff Then
   Exit;

If Assigned(FOnBarcodeTap) And (Length(FLastBarcodes) > 0) Then
   For Li := 0 To High(FLastBarcodes) Do
      Begin
      LBox := FLastBarcodes[Li].BoundsInRect(aViewRect);
      LBox.Inflate(8, 8);
      If LBox.Contains(aPt) Then
         Begin
         FOnBarcodeTap(FLastBarcodes[Li]);
         Exit(True);
         End;
      End;

If Assigned(FOnOCRBlockTap) And (Length(FLastOCR.Blocks) > 0) Then
   For Li := 0 To High(FLastOCR.Blocks) Do
      Begin
      LBox := FLastOCR.Blocks[Li].BoundsInRect(aViewRect);
      LBox.Inflate(6, 6);
      If LBox.Contains(aPt) Then
         Begin
         FOnOCRBlockTap(FLastOCR.Blocks[Li]);
         Exit(True);
         End;
      End;
End;

End.
