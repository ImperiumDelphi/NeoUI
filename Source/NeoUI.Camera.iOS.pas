unit NeoUI.Camera.iOS;

interface

uses
   System.SysUtils, System.Classes, System.Types, System.UITypes, System.Generics.Collections,
   System.Skia, FMX.Skia,
   System.Math, System.Math.Vectors,
   FMX.Controls,
   FMX.Graphics,
   FMX.Forms,

   Macapi.ObjectiveC,
   Macapi.Helpers,
   Macapi.ObjCRuntime,
   Macapi.CoreFoundation,
   Macapi.Dispatch,

   iOSapi.CocoaTypes,
   iOSapi.Foundation,
   iOSapi.UIKit,
   iOSapi.QuartzCore,
   iOSapi.CoreGraphics,
   iOSapi.AVFoundation,
   iOSapi.CoreMedia,
   iOSapi.CoreVideo,
   iOSapi.ImageIO,
   iOSapi.CoreText,

   FMX.Platform.iOS,
   FMX.ZOrder.iOS,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Camera.Provider;

type
   { Provedor de C�mera iOS }
   TNeoiOSCameraProvider = class(TNeoCameraProvider, INeoNativeZOrderControl)
   private
      FControl      : TNeoCoreControl;
      FSession      : AVCaptureSession;
      FPhotoOutput  : AVCapturePhotoOutput;
      FDataOutput   : AVCaptureVideoDataOutput;
      FPreviewLayer : AVCaptureVideoPreviewLayer;
      FOverlayLayer : CALayer;
      FView         : UIView;
      FIsActive     : Boolean;
      FFacing       : TNeoCameraFacing;
      FOnTakePhoto  : TProc<TBitmap>;
      FOnFocusResult: TProc<Boolean>;
      FOnError            : TProc<String>;
      FSubtitleElements  : TNeoSubtitleElements;
      FSubtitleCache     : TDictionary<Pointer, Pointer>; { ISkImage -> CGImageRef }
      FVideoDelegate: IInterface;
      FVideoQueue   : dispatch_queue_t;
      FDelegates    : TList<IInterface>;
      procedure CreateNativeView;
      procedure UpdateOrientation;
      procedure ApplyPreviewOrientation;
      procedure ApplyCaptureOrientation;
      function  CaptureRotationToAVOrientation(const aValue : TNeoCaptureRotation) : AVCaptureVideoOrientation;
      procedure DrawNativeOverlay(const AContext: CGContextRef; const AWidth, AHeight: Single);
      procedure CompositeOverlaysOntoBitmap(const aBitmap: TBitmap);
      procedure NormalizeCaptureBitmap(const aBitmap: TBitmap);
      function GetZOrderManager: TiOSZOrderManager;
      procedure AspectChanged; override;
   public
      constructor Create;
      destructor Destroy; override;
      procedure Setup(const AControl: TNeoCoreControl); override;
      procedure UpdateBounds(const ARect: TRectF; const AScale: Single); override;
      procedure SetActive(const Value: Boolean); override;
      function GetActive: Boolean; override;
      procedure SetTorch(const Value: Boolean); override;
      function GetTorch: Boolean; override;
      procedure SetFlashMode(const Value: TNeoFlashMode); override;
      function GetFlashMode: TNeoFlashMode; override;
      procedure SetFacing(const Value: TNeoCameraFacing); override;
      function GetFacing: TNeoCameraFacing; override;
      procedure SetTargetRotation(const aValue: TNeoCaptureRotation); override;
      procedure FocusAt(const AX, AY: Single); override;
      function GetNativeView: IInterface; override;
      procedure TakePhoto(const AOnResult: TProc<TBitmap>); override;
      procedure SetZoomRatio(const aValue: Single); override;
      function GetZoomRatio: Single; override;
      procedure PlayShutterSound; override;
      procedure SetRecordAudio(const aValue: Boolean); override;
      procedure SetPhotoResolution(const aValue: TNeoPhotoResolution); override;
      procedure SetVideoResolution(const aValue: TNeoVideoResolution); override;
      procedure StartVideoRecording(const aFilePath: String; aOnResult: TProc<String, Boolean>); override;
      procedure StopVideoRecording; override;
      function GetIsRecording: Boolean; override;
      procedure SetOnFocusResult(const aEvent: TProc<Boolean>); override;
      procedure SetOnError        (const aEvent : TProc<String>); override;
      procedure SetSubtitleElements(const aElements : TNeoSubtitleElements); override;
      procedure SetWhiteBalance(const aValue: TNeoWhiteBalance); override;
      function GetWhiteBalance: TNeoWhiteBalance; override;
      procedure SetExposureCompensation(const aValue: Single); override;
      function GetExposureRange: TNeoExposureRange; override;

      { INeoNativeZOrderControl }
      Procedure BringNativeToFront;
      Procedure SendNativeToBack;
   End;

   TNeoPhotoCaptureDelegate = class(TOCLocal, AVCapturePhotoCaptureDelegate)
   private
      [weak] FProvider : TNeoiOSCameraProvider;
      FOnResult        : TProc<TBitmap>;
   public
      constructor Create(AProvider : TNeoiOSCameraProvider; AOnResult : TProc<TBitmap>);
      procedure captureOutput(output : AVCapturePhotoOutput; didFinishProcessingPhotoSampleBuffer : CMSampleBufferRef; previewPhotoSampleBuffer : CMSampleBufferRef; resolvedSettings : AVCaptureResolvedPhotoSettings; bracketSettings : AVCaptureBracketedStillImageSettings; error : NSError); overload; cdecl;
      procedure captureOutput(output : AVCapturePhotoOutput; didFinishRecordingLivePhotoMovieForEventualFileAtURL : NSURL; resolvedSettings : AVCaptureResolvedPhotoSettings); overload; cdecl;
      procedure captureOutput(output : AVCapturePhotoOutput; didFinishProcessingLivePhotoToMovieFileAtURL : NSURL; duration : CMTime; photoDisplayTime : CMTime; resolvedSettings : AVCaptureResolvedPhotoSettings; error : NSError); overload; cdecl;
      procedure captureOutput(output : AVCapturePhotoOutput; didFinishCaptureForResolvedSettings : AVCaptureResolvedPhotoSettings; error : NSError); overload; cdecl;
      procedure captureOutput(output : AVCapturePhotoOutput; didFinishCapturingDeferredPhotoProxy : AVCaptureDeferredPhotoProxy; error : NSError); overload; cdecl;
      procedure captureOutput(output : AVCapturePhotoOutput; didFinishProcessingPhoto : AVCapturePhoto; error : NSError); overload; cdecl;
      procedure captureOutput(output : AVCapturePhotoOutput; willBeginCaptureForResolvedSettings : AVCaptureResolvedPhotoSettings); overload; cdecl;
      procedure captureOutputDidCapturePhotoForResolvedSettings(output : AVCapturePhotoOutput; didCapturePhotoForResolvedSettings : AVCaptureResolvedPhotoSettings); cdecl;
      procedure captureOutputDidFinishProcessingRawPhotoSampleBuffer(output : AVCapturePhotoOutput; didFinishProcessingRawPhotoSampleBuffer : CMSampleBufferRef; previewPhotoSampleBuffer : CMSampleBufferRef; resolvedSettings : AVCaptureResolvedPhotoSettings; bracketSettings : AVCaptureBracketedStillImageSettings; error : NSError); cdecl;
      procedure captureOutputWillCapturePhotoForResolvedSettings(output : AVCapturePhotoOutput; willCapturePhotoForResolvedSettings : AVCaptureResolvedPhotoSettings); cdecl;
   End;

   TNeoVideoDataDelegate = class(TOCLocal, AVCaptureVideoDataOutputSampleBufferDelegate)
   private
      [weak] FProvider : TNeoiOSCameraProvider;
   public
      constructor Create(AProvider : TNeoiOSCameraProvider);
      procedure captureOutput(output: AVCaptureOutput; didOutputSampleBuffer: CMSampleBufferRef; fromConnection: AVCaptureConnection); cdecl;
      [MethodName('captureOutput:didDropSampleBuffer:fromConnection:')]
      procedure captureOutputDidDropSampleBuffer(output: AVCaptureOutput; didDropSampleBuffer: CMSampleBufferRef; fromConnection: AVCaptureConnection); cdecl;
   End;

Implementation

Uses
   NeoUI.Camera, FMX.Dialogs, NeoUI.NativeLayer, NeoUI.FrameManager;

{ TNeoiOSCameraProvider }

constructor TNeoiOSCameraProvider.Create;
Begin
   inherited;
   FIsActive := False;
   FFacing := TNeoCameraFacing.cfBack;
   FDelegates := TList<IInterface>.Create;
   FSubtitleCache := TDictionary<Pointer, Pointer>.Create;
End;

destructor TNeoiOSCameraProvider.Destroy;
Begin
   SetActive(False);
   If Assigned(FView) Then
      FView.release;
   If FVideoQueue <> 0 Then
      dispatch_release(FVideoQueue);
   FDelegates.Free;
   If Assigned(FSubtitleCache) Then
      Begin
      For Var LPnt In FSubtitleCache.Values Do
         CGImageRelease(CGImageRef(LPnt));
      FSubtitleCache.Free;
      End;
   inherited;
End;


{ INeoNativeZOrderControl }

Procedure TNeoiOSCameraProvider.BringNativeToFront;
Begin
If Not Assigned(FView) Then Exit;
TNeoNativeLayerManager.BringBackgroundToFront(Pointer(FView));
End;

Procedure TNeoiOSCameraProvider.SendNativeToBack;
Begin
If Not Assigned(FView) Then Exit;
TNeoNativeLayerManager.SendBackgroundToBack(Pointer(FView));
End;
procedure TNeoiOSCameraProvider.CreateNativeView;
Begin
   If Not Assigned(FView) Then
      Begin
      FView := TUIView.Create;
      FView.setFrame(CGRectMake(0, 0, 100, 100));
      FView.setBackgroundColor(TUIColor.OCClass.blackColor);
      End;
End;

procedure TNeoiOSCameraProvider.UpdateOrientation;
Begin
   ApplyPreviewOrientation;
   ApplyCaptureOrientation;
End;

function TNeoiOSCameraProvider.CaptureRotationToAVOrientation(
   const aValue : TNeoCaptureRotation) : AVCaptureVideoOrientation;
Begin
   Case aValue Of
      TNeoCaptureRotation.crRotation90:
         Result := AVCaptureVideoOrientationLandscapeRight;
      TNeoCaptureRotation.crRotation180:
         Result := AVCaptureVideoOrientationPortraitUpsideDown;
      TNeoCaptureRotation.crRotation270:
         Result := AVCaptureVideoOrientationLandscapeLeft;
   Else
      Result := AVCaptureVideoOrientationPortrait;
   End;
End;

procedure TNeoiOSCameraProvider.ApplyPreviewOrientation;
Var
   LConn   : AVCaptureConnection;
   LOrient : AVCaptureVideoOrientation;
Begin
   Case TUIApplication.OCClass.sharedApplication.statusBarOrientation Of
      UIInterfaceOrientationPortrait:           LOrient := AVCaptureVideoOrientationPortrait;
      UIInterfaceOrientationPortraitUpsideDown: LOrient := AVCaptureVideoOrientationPortraitUpsideDown;
      UIInterfaceOrientationLandscapeLeft:      LOrient := AVCaptureVideoOrientationLandscapeLeft;
      UIInterfaceOrientationLandscapeRight:     LOrient := AVCaptureVideoOrientationLandscapeRight;
      Else LOrient := AVCaptureVideoOrientationPortrait;
      End;

   If Assigned(FPreviewLayer) Then
      Begin
      LConn := FPreviewLayer.connection;
      If Assigned(LConn) And LConn.isVideoOrientationSupported Then
         LConn.setVideoOrientation(LOrient);
      End;

   If Assigned(FDataOutput) Then
      Begin
      LConn := FDataOutput.connectionWithMediaType(AVMediaTypeVideo);
      If Assigned(LConn) And LConn.isVideoOrientationSupported Then
         LConn.setVideoOrientation(LOrient);
      End;
End;

procedure TNeoiOSCameraProvider.ApplyCaptureOrientation;
Var
   LConn   : AVCaptureConnection;
   LOrient : AVCaptureVideoOrientation;
Begin
   LOrient := CaptureRotationToAVOrientation(FTargetRotation);
   If Assigned(FPhotoOutput) Then
      Begin
      LConn := FPhotoOutput.connectionWithMediaType(AVMediaTypeVideo);
      If Assigned(LConn) And LConn.isVideoOrientationSupported Then
         LConn.setVideoOrientation(LOrient);
      End;
End;

procedure TNeoiOSCameraProvider.SetTargetRotation(const aValue: TNeoCaptureRotation);
Begin
   inherited SetTargetRotation(aValue);
   ApplyCaptureOrientation;
End;

procedure TNeoiOSCameraProvider.NormalizeCaptureBitmap(const aBitmap: TBitmap);
Var
   LWantLandscape : Boolean;
Begin
   If (aBitmap = Nil) Or (aBitmap.Width <= 0) Or (aBitmap.Height <= 0) Then
      Exit;
   LWantLandscape := FTargetRotation In [TNeoCaptureRotation.crRotation90, TNeoCaptureRotation.crRotation270];
   If LWantLandscape Then
      Begin
      If aBitmap.Height > aBitmap.Width Then
         aBitmap.Rotate(90);
      End
   Else If aBitmap.Width > aBitmap.Height Then
      aBitmap.Rotate(90);
End;

procedure TNeoiOSCameraProvider.Setup(const AControl: TNeoCoreControl);
Begin
   FControl := AControl;
   CreateNativeView;

   If Assigned(FControl) And (FControl.PropScene <> Nil) Then
      UpdateBounds(FControl.AbsoluteRect, FControl.PropScene.GetSceneScale);
End;

procedure TNeoiOSCameraProvider.AspectChanged;
Begin
   Inherited;
   If Assigned(FControl) And (FControl.PropScene <> Nil) Then
      UpdateBounds(FControl.AbsoluteRect, FControl.PropScene.GetSceneScale);
End;

procedure TNeoiOSCameraProvider.UpdateBounds(const ARect: TRectF; const AScale: Single);
Var
   LFrame  : CGRect;
   LFit    : TRectF;
   LForm   : TCommonCustomForm;
   LRoot   : UIView;
   LWindow : UIWindow;
   LCamera : TNeoCamera;
Begin
   If Not Assigned(FView) Or Not Assigned(FControl) Then Exit;

   LFit := FitPreviewRect(ARect, FAspect);
   If AScale > 0 Then
      LFit := SnapRectToDevicePixels(LFit, AScale);
   LFrame.origin.x := LFit.Left;
   LFrame.origin.y := LFit.Top;
   LFrame.size.width := LFit.Width;
   LFrame.size.height := LFit.Height;

   FView.setFrame(LFrame);
   If Assigned(FPreviewLayer) Then
      Begin
      FPreviewLayer.setFrame(FView.bounds);
      { View já está no aspect escolhido — fill dentro do frame fit }
      FPreviewLayer.setVideoGravity(AVLayerVideoGravityResizeAspectFill);
      UpdateOrientation;
      End;

   If Assigned(FOverlayLayer) Then
      Begin
      FOverlayLayer.setFrame(FView.bounds);
      { Preview: overlay fica na layer NeoUI. FOverlayLayer só para burn-in em captura. }
      FOverlayLayer.setHidden(True);
      End;

   If Assigned(FPreviewLayer) Then
      FPreviewLayer.setHidden(False);

   If FControl Is TNeoCamera Then
      Begin
      LCamera := TNeoCamera(FControl);
      If LCamera.PropCornerRadius > 0 Then
         Begin
         FView.layer.setCornerRadius(LCamera.PropCornerRadius);
         FView.layer.setMasksToBounds(True);
         End
      Else
         Begin
         FView.layer.setCornerRadius(0);
         FView.layer.setMasksToBounds(False);
         End;
      End;

   If (FControl.PropScene <> Nil) And (FControl.PropScene.GetObject is TCommonCustomForm) Then
      Begin
      LForm := TCommonCustomForm(FControl.PropScene.GetObject);
      LRoot := WindowHandleToPlatform(LForm.Handle).View;
      LWindow := WindowHandleToPlatform(LForm.Handle).Wnd;

      If FControl.IsVisible And (FControl.PropParent <> Nil) And FIsActive Then
         Begin
         FView.setHidden(False);
         If LWindow <> Nil Then
            LWindow.addSubview(FView)
         Else If LRoot <> Nil Then
            LRoot.addSubview(FView);
         TNeoNativeLayerManager.AttachBackgroundView(Pointer(FView));
         End
      Else
         Begin
         FView.setHidden(True);
         FView.removeFromSuperview;
         End;
      End;
End;

function TNeoiOSCameraProvider.GetZOrderManager: TiOSZOrderManager;
Begin
   Result := Nil; // ZOM obsoleto para NeoUI
End;

procedure TNeoiOSCameraProvider.SetActive(const Value: Boolean);
Var
   LSettings  : NSMutableDictionary;
   LKey       : NSString;
   LValue     : NSNumber;

Begin
FIsActive := Value;

If FIsActive Then
   Begin
   { Inicialização Preguiçosa }
   If Not Assigned(FSession) Then
      Begin
      FSession := TAVCaptureSession.Create;
      If Assigned(FSession) Then
         Begin
         FSession.beginConfiguration;
         Try
            FSession.setSessionPreset(AVCaptureSessionPresetHigh);
            { Configura Câmera }
            SetFacing(FFacing);
            { Preview Layer }
            FPreviewLayer := TAVCaptureVideoPreviewLayer.Wrap(TAVCaptureVideoPreviewLayer.OCClass.layerWithSession(FSession));
            If Assigned(FPreviewLayer) And Assigned(FView) Then
               Begin
               FPreviewLayer.setVideoGravity(AVLayerVideoGravityResizeAspectFill);
               FPreviewLayer.setFrame(FView.bounds);
               FView.layer.addSublayer(FPreviewLayer);
               End;
            { Overlay Layer (para renderização manual) }
            FOverlayLayer := TCALayer.Create;
            If Assigned(FOverlayLayer) And Assigned(FView) Then
               Begin
               FOverlayLayer.setFrame(FView.bounds);
               FOverlayLayer.setContentsGravity(kCAGravityResizeAspectFill);
               FView.layer.addSublayer(FOverlayLayer);
               End;
            { Output de Foto }
            FPhotoOutput := TAVCapturePhotoOutput.Create;
            If Assigned(FPhotoOutput) Then
               FSession.addOutput(FPhotoOutput);
            { Output de Vídeo (Data Output para Overlays) }
            FDataOutput := TAVCaptureVideoDataOutput.Create;
            If Assigned(FDataOutput) Then
               Begin
               FDataOutput.setAlwaysDiscardsLateVideoFrames(True);
               { Formato 32BGRA para facilitar desenho com Core Graphics }
               LSettings := TNSMutableDictionary.Create;
               LKey      := TNSString.Wrap(kCVPixelBufferPixelFormatTypeKey);
               LValue    := TNSNumber.OCClass.numberWithInt(kCVPixelFormatType_32BGRA);
               LSettings.setObject((LValue as ILocalObject).GetObjectID, (LKey as ILocalObject).GetObjectID);
               FDataOutput.setVideoSettings(TNSDictionary.Wrap((LSettings as ILocalObject).GetObjectID));
               FVideoDelegate := TNeoVideoDataDelegate.Create(Self);
               FDelegates.Add(FVideoDelegate);
               { Cria uma fila serial dedicada para o processamento de frames }
               If FVideoQueue = 0 Then
                  FVideoQueue := dispatch_queue_create(MarshaledAString('com.neoui.camera.queue'), 0);
               FDataOutput.setSampleBufferDelegate((FVideoDelegate as ILocalObject).GetObjectID, FVideoQueue);
               FSession.addOutput(FDataOutput);
               End;
         Finally
            FSession.commitConfiguration;
            End;
         End;
      End;

   If Assigned(FSession) Then
      Begin
      UpdateOrientation;
      FSession.startRunning;
      { Força a sincronização do Z-Order e visibilidade agora que está ativa }
      UpdateBounds(FControl.AbsoluteRect, 1.0);
      if Assigned(FView) then
         TNeoNativeLayerManager.BringBackgroundToFront(Pointer(FView));
      TNeoFrameManager.SyncNativeLayers;
      End;
   End
Else
   Begin
   If Assigned(FSession) Then
      Begin
      If Assigned(FDataOutput) Then
         FDataOutput.setSampleBufferDelegate(Nil, FVideoQueue);
      FSession.stopRunning;
      End;
   If Assigned(FView) Then
      Begin
      FView.setHidden(True);
      { Remove do Z-Order imediatamente ao desativar }
      UpdateBounds(FControl.AbsoluteRect, 1.0);
      End;
   End;
End;

function TNeoiOSCameraProvider.GetActive: Boolean;
Begin
   Result := FIsActive;
End;

procedure TNeoiOSCameraProvider.SetTorch(const Value: Boolean);
Var
   LDevice : AVCaptureDevice;
Begin
   LDevice := TAVCaptureDevice.OCClass.defaultDeviceWithMediaType(AVMediaTypeVideo);
   If Assigned(LDevice) And LDevice.hasTorch Then
      Begin
      If LDevice.lockForConfiguration(Nil) Then
         Try
            If Value Then
               LDevice.setTorchMode(AVCaptureTorchModeOn)
            Else
               LDevice.setTorchMode(AVCaptureTorchModeOff);
         Finally
            LDevice.unlockForConfiguration;
            End;
      End;
End;

function TNeoiOSCameraProvider.GetTorch: Boolean;
Var
   LDevice : AVCaptureDevice;
Begin
   Result := False;
   LDevice := TAVCaptureDevice.OCClass.defaultDeviceWithMediaType(AVMediaTypeVideo);
   If Assigned(LDevice) Then
      Result := LDevice.torchMode = AVCaptureTorchModeOn;
End;

procedure TNeoiOSCameraProvider.SetFlashMode(const Value: TNeoFlashMode);
Var
   LDevice : AVCaptureDevice;
Begin
   LDevice := TAVCaptureDevice.OCClass.defaultDeviceWithMediaType(AVMediaTypeVideo);
   If Assigned(LDevice) And LDevice.hasFlash Then
      Begin
      If LDevice.lockForConfiguration(Nil) Then
         Try
            Case Value Of
               TNeoFlashMode.fmAuto: LDevice.setFlashMode(AVCaptureFlashModeAuto);
               TNeoFlashMode.fmOn:   LDevice.setFlashMode(AVCaptureFlashModeOn);
               TNeoFlashMode.fmOff:  LDevice.setFlashMode(AVCaptureFlashModeOff);
               End;
         Finally
            LDevice.unlockForConfiguration;
            End;
      End;
End;

function TNeoiOSCameraProvider.GetFlashMode: TNeoFlashMode;
Var
   LDevice : AVCaptureDevice;
Begin
   Result := TNeoFlashMode.fmAuto;
   LDevice := TAVCaptureDevice.OCClass.defaultDeviceWithMediaType(AVMediaTypeVideo);
   If Assigned(LDevice) Then
      Begin
      Case LDevice.flashMode Of
         AVCaptureFlashModeAuto: Result := TNeoFlashMode.fmAuto;
         AVCaptureFlashModeOn:   Result := TNeoFlashMode.fmOn;
         AVCaptureFlashModeOff:  Result := TNeoFlashMode.fmOff;
         End;
      End;
End;

procedure TNeoiOSCameraProvider.SetFacing(const Value: TNeoCameraFacing);
Var
   LDevice   : AVCaptureDevice;
   LInput    : AVCaptureDeviceInput;
   LError    : Pointer;
   LPosition : NSInteger;
   LDevices  : NSArray;
   I         : Integer;
Begin
   FFacing := Value;
   If Not Assigned(FSession) Then Exit;

   FSession.beginConfiguration;
   Try
      { Limpar inputs anteriores de forma oficial }
      If (FSession.inputs <> Nil) And (FSession.inputs.count > 0) Then
         Begin
         While FSession.inputs.count > 0 Do
            FSession.removeInput(TAVCaptureDeviceInput.Wrap(FSession.inputs.objectAtIndex(0)));
         End;

      Case FFacing Of
         TNeoCameraFacing.cfBack:  LPosition := AVCaptureDevicePositionBack;
         TNeoCameraFacing.cfFront: LPosition := AVCaptureDevicePositionFront;
         Else LPosition := AVCaptureDevicePositionBack;
         End;

      { Buscar dispositivo da forma oficial }
      LDevice := TAVCaptureDevice.OCClass.defaultDeviceWithMediaType(AVMediaTypeVideo);
      
      If LPosition = AVCaptureDevicePositionFront Then
         Begin
         LDevices := TAVCaptureDevice.OCClass.devicesWithMediaType(AVMediaTypeVideo);
         If Assigned(LDevices) Then
            Begin
            For I := 0 To LDevices.count - 1 Do
               Begin
               LDevice := TAVCaptureDevice.Wrap(LDevices.objectAtIndex(I));
               If Assigned(LDevice) And (LDevice.position = AVCaptureDevicePositionFront) Then
                  Break;
               End;
            End;
         End;

      If Assigned(LDevice) Then
         Begin
         LError := Nil;
         LInput := TAVCaptureDeviceInput.Wrap(TAVCaptureDeviceInput.OCClass.deviceInputWithDevice(LDevice, @LError));
         If Assigned(LInput) Then
            FSession.addInput(LInput);
         End;
   Finally
      FSession.commitConfiguration;
      UpdateOrientation;
      End;
End;

function TNeoiOSCameraProvider.GetFacing: TNeoCameraFacing;
Begin
   Result := FFacing;
End;

procedure TNeoiOSCameraProvider.FocusAt(const AX, AY: Single);
Var
   LInput  : AVCaptureDeviceInput;
   LDevice : AVCaptureDevice;
   LPoint  : CGPoint;
Begin
If Not Assigned(FSession) Or (FSession.inputs.count = 0) Then Exit;
LInput := TAVCaptureDeviceInput.Wrap(FSession.inputs.objectAtIndex(0));
If Not Assigned(LInput) Then Exit;
LDevice := LInput.device;
If Assigned(LDevice) Then
   Begin
   { O iOS usa coordenadas normalizadas (0,0 a 1,1) para o ponto de interesse. }
   LPoint.x := AX / FControl.PropWidth;
   LPoint.y := AY / FControl.PropHeight;
   If LDevice.lockForConfiguration(Nil) Then
      Try
         If LDevice.isFocusPointOfInterestSupported Then
            Begin
            LDevice.setFocusPointOfInterest(LPoint);
            LDevice.setFocusMode(AVCaptureFocusModeAutoFocus);
            End;
         If LDevice.isExposurePointOfInterestSupported Then
            Begin
            LDevice.setExposurePointOfInterest(LPoint);
            LDevice.setExposureMode(AVCaptureExposureModeAutoExpose);
            End;
      Finally
         LDevice.unlockForConfiguration;
         End;
   End;
End;

function TNeoiOSCameraProvider.GetNativeView: IInterface;
Begin
Result := FView;
End;

{ TNeoPhotoCaptureDelegate }

constructor TNeoPhotoCaptureDelegate.Create(AProvider : TNeoiOSCameraProvider; AOnResult : TProc<TBitmap>);
Begin
inherited Create;
FProvider := AProvider;
FOnResult := AOnResult;
End;

procedure TNeoPhotoCaptureDelegate.captureOutput(output: AVCapturePhotoOutput; didFinishProcessingPhoto: AVCapturePhoto; error: NSError);
Var
   LData    : NSData;
   LStream  : TMemoryStream;
   LBitmap  : TBitmap;
   LSuccess : Boolean;
Begin
LSuccess := (error = Nil) Or (error.code = 0);

If LSuccess And Assigned(didFinishProcessingPhoto) Then
   Begin
   Try
      LData := didFinishProcessingPhoto.fileDataRepresentation;
      If Assigned(LData) And (LData.length > 0) And (LData.bytes <> Nil) Then
         Begin
         LStream := TMemoryStream.Create;
         Try
            LStream.Write(LData.bytes^, LData.length);
            LStream.Position := 0;
            TThread.Synchronize(Nil,
               Procedure
               Begin
               Try
                  LBitmap := TBitmap.Create;
                  Try
                     LBitmap.LoadFromStream(LStream);
                     { Normaliza vs TargetRotation (tela pode estar locked em portrait). }
                     If Assigned(FProvider) Then
                        FProvider.NormalizeCaptureBitmap(LBitmap);
                     If Assigned(FProvider) Then
                        FProvider.CompositeOverlaysOntoBitmap(LBitmap);
                     If Assigned(FOnResult) Then
                        FOnResult(LBitmap);
                  Finally
                     // O chamador � respons�vel por liberar o Bitmap (Double Free Fix)
                     End;
               Except
                  End;
               End);
         Finally
            LStream.Free;
            End;
         End;
   Except
      End;
   End;

TThread.ForceQueue(Nil,
   Procedure
   Begin
   If Assigned(FProvider) Then
      FProvider.FDelegates.Remove(Self as IObjectiveC);
   End);
End;

procedure TNeoPhotoCaptureDelegate.captureOutput(output: AVCapturePhotoOutput; didFinishProcessingPhotoSampleBuffer: CMSampleBufferRef; previewPhotoSampleBuffer: CMSampleBufferRef; resolvedSettings: AVCaptureResolvedPhotoSettings; bracketSettings: AVCaptureBracketedStillImageSettings; error: NSError);
Begin
End;

procedure TNeoPhotoCaptureDelegate.captureOutput(output: AVCapturePhotoOutput; didFinishRecordingLivePhotoMovieForEventualFileAtURL: NSURL; resolvedSettings: AVCaptureResolvedPhotoSettings);
Begin
End;

procedure TNeoPhotoCaptureDelegate.captureOutput(output: AVCapturePhotoOutput; didFinishProcessingLivePhotoToMovieFileAtURL: NSURL; duration: CMTime; photoDisplayTime: CMTime; resolvedSettings: AVCaptureResolvedPhotoSettings; error: NSError);
Begin
End;

procedure TNeoPhotoCaptureDelegate.captureOutput(output: AVCapturePhotoOutput; didFinishCaptureForResolvedSettings: AVCaptureResolvedPhotoSettings; error: NSError);
Begin
End;

procedure TNeoPhotoCaptureDelegate.captureOutput(output: AVCapturePhotoOutput; didFinishCapturingDeferredPhotoProxy: AVCaptureDeferredPhotoProxy; error: NSError);
Begin
End;

procedure TNeoPhotoCaptureDelegate.captureOutput(output: AVCapturePhotoOutput; willBeginCaptureForResolvedSettings: AVCaptureResolvedPhotoSettings);
Begin
End;

procedure TNeoPhotoCaptureDelegate.captureOutputDidCapturePhotoForResolvedSettings(output: AVCapturePhotoOutput; didCapturePhotoForResolvedSettings: AVCaptureResolvedPhotoSettings);
Begin
End;

procedure TNeoPhotoCaptureDelegate.captureOutputDidFinishProcessingRawPhotoSampleBuffer(output: AVCapturePhotoOutput; didFinishProcessingRawPhotoSampleBuffer: CMSampleBufferRef; previewPhotoSampleBuffer: CMSampleBufferRef; resolvedSettings: AVCaptureResolvedPhotoSettings; bracketSettings: AVCaptureBracketedStillImageSettings; error: NSError);
Begin
End;

procedure TNeoPhotoCaptureDelegate.captureOutputWillCapturePhotoForResolvedSettings(output: AVCapturePhotoOutput; willCapturePhotoForResolvedSettings: AVCaptureResolvedPhotoSettings);
Begin
End;

{ TNeoVideoDataDelegate }

constructor TNeoVideoDataDelegate.Create(AProvider: TNeoiOSCameraProvider);
begin
inherited Create;
FProvider := AProvider;
end;

procedure TNeoVideoDataDelegate.captureOutput(output: AVCaptureOutput; didOutputSampleBuffer: CMSampleBufferRef; fromConnection: AVCaptureConnection);
var
   LPixelBuffer : CVPixelBufferRef;
   LBaseAddress : Pointer;
   LWidth       : NativeUInt;
   LHeight      : NativeUInt;
   LBytesPerRow : NativeUInt;
   LColorSpace  : CGColorSpaceRef;
   LContext     : CGContextRef;
begin
{ Preview: legenda só na layer NeoUI. Sem burn-in / FOverlayLayer (evita duplicar).
  Burn-in no sample buffer só durante gravação, quando esse pipeline estiver ativo. }
if not Assigned(FProvider) then Exit;
if not FProvider.GetIsRecording then Exit;

LPixelBuffer := CMSampleBufferGetImageBuffer(didOutputSampleBuffer);
if LPixelBuffer = nil then Exit;
CVPixelBufferLockBaseAddress(LPixelBuffer, 0);
try
   LBaseAddress := CVPixelBufferGetBaseAddress(LPixelBuffer);
   LWidth       := CVPixelBufferGetWidth(LPixelBuffer);
   LHeight      := CVPixelBufferGetHeight(LPixelBuffer);
   LBytesPerRow := CVPixelBufferGetBytesPerRow(LPixelBuffer);
   LColorSpace  := CGColorSpaceCreateDeviceRGB;
   try
      LContext := CGBitmapContextCreate(LBaseAddress, LWidth, LHeight, 8, LBytesPerRow, LColorSpace, Cardinal(kCGImageAlphaPremultipliedFirst) or Cardinal(kCGBitmapByteOrder32Little));
      if LContext <> nil then
         try
            FProvider.DrawNativeOverlay(LContext, LWidth, LHeight);
         finally
            CGContextRelease(LContext);
            end;
   finally
      if LColorSpace <> nil then CGColorSpaceRelease(LColorSpace);
      end;
finally
   CVPixelBufferUnlockBaseAddress(LPixelBuffer, 0);
   end;
end;

procedure TNeoVideoDataDelegate.captureOutputDidDropSampleBuffer(output: AVCaptureOutput; didDropSampleBuffer: CMSampleBufferRef; fromConnection: AVCaptureConnection);
begin
{ M�todo chamado quando um frame � descartado por lentid�o no processamento }
end;

procedure TNeoiOSCameraProvider.DrawNativeOverlay(const AContext: CGContextRef; const AWidth, AHeight: Single);
var
   i         : Integer;
   LElement  : TNeoSubtitleElement;
   LProvider : CGDataProviderRef;
   LCS       : CGColorSpaceRef;
   LCGImg    : CGImageRef;
   LSkPtr    : Pointer;
   LPixmap   : ISkPixmap;
   LSkRect   : TRectF;
   LDestRect : CGRect;
begin
if Length(FSubtitleElements) = 0 then Exit;

for i := 0 to High(FSubtitleElements) do
   begin
   LElement := FSubtitleElements[i];
   if LElement.ElementType <> TNeoSubtitleElementType.setGroupBitmap then
      Continue;
   if LElement.SkImage = nil then
      Continue;

   LSkRect := TNeoCameraProvider.LayoutBurnOverlayRect(AWidth, AHeight, LElement);
   if (LSkRect.Width <= 0) or (LSkRect.Height <= 0) then
      Continue;

   LCGImg := Nil;
   LSkPtr := Pointer(LElement.SkImage);

   if not FSubtitleCache.TryGetValue(LSkPtr, Pointer(LCGImg)) then
      begin
      LPixmap := LElement.SkImage.PeekPixels;
      if LPixmap <> nil then
         begin
         LProvider := CGDataProviderCreateWithData(nil, LPixmap.Pixels, LPixmap.RowBytes * LPixmap.Height, nil);
         LCS       := CGColorSpaceCreateDeviceRGB;
         LCGImg    := CGImageCreate(LPixmap.Width, LPixmap.Height, 8, 32, LPixmap.RowBytes, LCS, kCGImageAlphaPremultipliedFirst or kCGBitmapByteOrder32Little, LProvider, Nil, True, kCGRenderingIntentDefault);
         CGColorSpaceRelease(LCS);
         CGDataProviderRelease(LProvider);
         if LCGImg <> Nil then
            FSubtitleCache.Add(LSkPtr, Pointer(LCGImg));
         end;
      end;

   if LCGImg = Nil then
      Continue;

   CGContextSaveGState(AContext);
   CGContextTranslateCTM(AContext, 0, AHeight);
   CGContextScaleCTM(AContext, 1.0, -1.0);

   LDestRect.origin.x    := LSkRect.Left;
   LDestRect.origin.y    := AHeight - LSkRect.Bottom;
   LDestRect.size.width  := LSkRect.Width;
   LDestRect.size.height := LSkRect.Height;

   CGContextSetAlpha(AContext, EnsureRange(LElement.Opacity, 0, 1));
   CGContextDrawImage(AContext, LDestRect, LCGImg);
   CGContextRestoreGState(AContext);
   end;
end;

procedure TNeoiOSCameraProvider.CompositeOverlaysOntoBitmap(const aBitmap: TBitmap);
var
   LSrc   : ISkImage;
   LPaint : ISkPaint;
   I      : Integer;
   LElem  : TNeoSubtitleElement;
   LRect  : TRectF;
begin
if (aBitmap = nil) or aBitmap.IsEmpty or (Length(FSubtitleElements) = 0) then
   Exit;

LSrc := aBitmap.ToSkImage;
if LSrc = nil then
   Exit;

LPaint := TSkPaint.Create;
LPaint.AntiAlias := True;

aBitmap.SkiaDraw(
   procedure(const aCanvas: ISkCanvas)
   begin
   aCanvas.DrawImage(LSrc, 0, 0);
   for I := 0 to High(FSubtitleElements) do
      begin
      LElem := FSubtitleElements[I];
      if LElem.ElementType <> TNeoSubtitleElementType.setGroupBitmap then
         Continue;
      if LElem.SkImage = nil then
         Continue;
      LRect := TNeoCameraProvider.LayoutBurnOverlayRect(aBitmap.Width, aBitmap.Height, LElem);
      if (LRect.Width <= 0) or (LRect.Height <= 0) then
         Continue;
      LPaint.Reset;
      LPaint.AntiAlias := True;
      LPaint.AlphaF := EnsureRange(LElem.Opacity, 0, 1);
      aCanvas.DrawImageRect(LElem.SkImage, LRect, TSkSamplingOptions.Medium, LPaint);
      end;
   end);
end;

procedure TNeoiOSCameraProvider.TakePhoto(const AOnResult : TProc<TBitmap>);
Var
   LSettings : AVCapturePhotoSettings;
   LDelegate : TNeoPhotoCaptureDelegate;
Begin
   If Assigned(FPhotoOutput) Then
      Begin
      LSettings := TAVCapturePhotoSettings.Wrap(TAVCapturePhotoSettings.OCClass.photoSettings);
      If Not Assigned(LSettings) Then Exit;
      Case GetFlashMode Of
         TNeoFlashMode.fmAuto: LSettings.setFlashMode(AVCaptureFlashModeAuto);
         TNeoFlashMode.fmOn:   LSettings.setFlashMode(AVCaptureFlashModeOn);
         TNeoFlashMode.fmOff:  LSettings.setFlashMode(AVCaptureFlashModeOff);
         End;
      LDelegate := TNeoPhotoCaptureDelegate.Create(Self, AOnResult);
      FDelegates.Add(LDelegate);
      ApplyPreviewOrientation;
      ApplyCaptureOrientation;
      FPhotoOutput.capturePhotoWithSettings(LSettings, LDelegate.GetObjectID);
      End;
End;

procedure TNeoiOSCameraProvider.SetZoomRatio(const aValue: Single);
var
   LDevice : AVCaptureDevice;
begin
   LDevice := TAVCaptureDevice.OCClass.defaultDeviceWithMediaType(AVMediaTypeVideo);
   if Assigned(LDevice) then
   begin
      if LDevice.lockForConfiguration(Nil) then
      try
         LDevice.setVideoZoomFactor(aValue);
      finally
         LDevice.unlockForConfiguration;
      end;
   end;
end;

function TNeoiOSCameraProvider.GetZoomRatio: Single;
var
   LDevice : AVCaptureDevice;
begin
   Result := 1.0;
   LDevice := TAVCaptureDevice.OCClass.defaultDeviceWithMediaType(AVMediaTypeVideo);
   if Assigned(LDevice) then
      Result := LDevice.videoZoomFactor;
end;

procedure TNeoiOSCameraProvider.PlayShutterSound;
begin
   // O iOS j� toca o som nativamente na captura de foto.
end;

procedure TNeoiOSCameraProvider.SetRecordAudio(const aValue: Boolean);
begin
end;

procedure TNeoiOSCameraProvider.SetPhotoResolution(const aValue: TNeoPhotoResolution);
begin
end;

procedure TNeoiOSCameraProvider.SetVideoResolution(const aValue: TNeoVideoResolution);
begin
end;

procedure TNeoiOSCameraProvider.StartVideoRecording(const aFilePath: String; aOnResult: TProc<String, Boolean>);
begin
end;

procedure TNeoiOSCameraProvider.StopVideoRecording;
begin
end;

function TNeoiOSCameraProvider.GetIsRecording: Boolean;
begin
   Result := False;
end;

procedure TNeoiOSCameraProvider.SetOnFocusResult(const aEvent: TProc<Boolean>);
begin
   FOnFocusResult := aEvent;
end;

procedure TNeoiOSCameraProvider.SetOnError(const aEvent: TProc<String>);
begin
   FOnError := aEvent;
end;

procedure TNeoiOSCameraProvider.SetSubtitleElements(const aElements: TNeoSubtitleElements);
begin
   FSubtitleElements := Copy(aElements);
   { Limpa o cache para liberar os Bitmaps antigos e forçar a nova conversão no próximo frame }
   if Assigned(FSubtitleCache) then
      begin
      for var LPnt in FSubtitleCache.Values do
         CGImageRelease(CGImageRef(LPnt));
      FSubtitleCache.Clear;
      end;
end;

procedure TNeoiOSCameraProvider.SetWhiteBalance(const aValue: TNeoWhiteBalance);
begin
end;

function TNeoiOSCameraProvider.GetWhiteBalance: TNeoWhiteBalance;
begin
   Result := TNeoWhiteBalance.wbAuto;
end;

procedure TNeoiOSCameraProvider.SetExposureCompensation(const aValue: Single);
Var
   LInput  : AVCaptureDeviceInput;
   LDevice : AVCaptureDevice;
begin
   If Not Assigned(FSession) Or (FSession.inputs.count = 0) Then Exit;
   LInput := TAVCaptureDeviceInput.Wrap(FSession.inputs.objectAtIndex(0));
   If Not Assigned(LInput) Then Exit;
   LDevice := LInput.device;
   If Assigned(LDevice) Then
      Begin
      If LDevice.lockForConfiguration(Nil) Then
         Try
            LDevice.setExposureTargetBias(aValue, Nil);
         Finally
            LDevice.unlockForConfiguration;
         End;
      End;
end;

function TNeoiOSCameraProvider.GetExposureRange: TNeoExposureRange;
Var
   LInput  : AVCaptureDeviceInput;
   LDevice : AVCaptureDevice;
begin
   Result.Min := 0;
   Result.Max := 0;
   Result.Current := 0;
   If Not Assigned(FSession) Or (FSession.inputs.count = 0) Then Exit;
   LInput := TAVCaptureDeviceInput.Wrap(FSession.inputs.objectAtIndex(0));
   If Not Assigned(LInput) Then Exit;
   LDevice := LInput.device;
   If Assigned(LDevice) Then
      Begin
      Result.Min     := LDevice.minExposureTargetBias;
      Result.Max     := LDevice.maxExposureTargetBias;
      Result.Current := LDevice.exposureTargetBias;
      End;
end;

End.
