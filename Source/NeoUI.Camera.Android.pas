unit NeoUI.Camera.Android;

interface

uses
  System.SysUtils,
  System.Classes,
  System.SyncObjs,
  System.Types,
  System.UITypes,
  System.Generics.Collections,
  System.Skia,
  SYstem.Math,
  System.Math.Vectors,
  FMX.Types,
  FMX.Graphics,
  FMX.Helpers.Android,
  FMX.Forms,
  FMX.Platform.Android,
  Androidapi.JNI.JavaTypes,
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.OpenGL,
  Androidapi.JNI.Media,
  Androidapi.Helpers,
  Androidapi.JNIBridge,
  Androidapi.JNI.View,
  Androidapi.JNI.Os,
  Androidapi.JNI.Widget,
//  Androidapi.JNI.Util,   <- N�o possui defini��o atualizada de JRational - migrado para Android.Util
  Androidapi.JNI,
  Androidapi.JNI.Util2,
  Androidapi.JNI.Android.Util,
  Androidapi.JNI.AndroidX.Camera,
  Androidapi.JNI.AndroidX.Camera.Lifecycle,
  Androidapi.JNI.AndroidX.Lifecycle,
  Androidapi.JNI.Concurrent,
  Androidapi.JNI.Guava,
  Androidapi.Egl,
  Androidapi.EglPlatform,
  Androidapi.Gles2,
  Androidapi.NativeWindow,
  FMX.Skia,
  NeoUI.Interfaces,
  NeoUI.Camera.Provider,
  NeoUI.CoreControl,
  FMX.Objects;

type
   TNeoAndroidCameraProvider = class;
   JMediaRecorder_Surface   = interface; { forward - necess�ria para JMediaRecorder_SurfaceClass.init }

   { Delivers Surface from TextureView to CameraX }
   TPreviewSurfaceProvider = class(TJavaLocal, JPreview_SurfaceProvider)
   private
      [Weak] FOwner : TNeoAndroidCameraProvider;
   public
      constructor Create(aOwner : TNeoAndroidCameraProvider);
      procedure onSurfaceRequested(request : JSurfaceRequest); cdecl;
   end;

   { Fakes a SurfaceOutput for the processor }
   TNeoManualSurfaceOutput = class(TJavaLocal, JSurfaceOutput)
   private
      FSurface         : JSurface;
      FSize            : Jutil_Size;
      FRotationDegrees : Integer;
   public
      constructor Create(aSurface : JSurface; aSize : Jutil_Size; aRotationDegrees : Integer = 0);
      procedure close; cdecl;
      function getRotationDegrees: Integer; cdecl;
      function getSize: Jutil_Size; cdecl;
      function getTargets: Integer; cdecl;
      procedure updateTransformMatrix(fArray: TJavaArray<Single>; fArray1: TJavaArray<Single>); cdecl;
      function getSurface(executor: JExecutor; consumer: Jutil_Consumer): JSurface; cdecl;
   end;

   { Monitors TextureView readiness }
   TTextureSurfaceListener = class(TJavaLocal, JTextureView_SurfaceTextureListener)
   private
      [Weak] FOwner : TNeoAndroidCameraProvider;
   public
      constructor Create(aOwner : TNeoAndroidCameraProvider);
      procedure onSurfaceTextureAvailable  (tex : JSurfaceTexture; w, h : Integer); cdecl;
      function  onSurfaceTextureDestroyed  (tex : JSurfaceTexture) : Boolean; cdecl;
      procedure onSurfaceTextureSizeChanged(tex : JSurfaceTexture; w, h : Integer); cdecl;
      procedure onSurfaceTextureUpdated    (tex : JSurfaceTexture); cdecl;
   end;

   { Consumer for provideSurface callback }
   TSurfaceResultConsumer = class(TJavaLocal, Jutil_Consumer)
   public
      procedure accept(obj : JObject); cdecl;
   end;

   TNeoOutputCache = record
      SurfaceOutput : JSurfaceOutput;
      EGLSurface    : EGLSurface;
      NativeWindow  : PANativeWindow;
      SkSurface     : ISkSurface;
      Width, Height : Integer;
      IsPreview     : Boolean; { True = output do TextureView (preview) }
      { Transform por saída — preview e MediaRecorder têm size/rot diferentes;
        cache global único fazia o preview girar 90° ao começar a gravar. }
      TransformDirty : Boolean;
      CachedRot      : Integer;
      CachedDest     : TRectF;
      CachedSrc      : TRectF;
      CachedMatrix   : TMatrix;
   end;

   { Surface Processor for WithOverlay }
   TNeoSurfaceProcessor = class(TJavaLocal, JSurfaceProcessor, JSurfaceTexture_OnFrameAvailableListener)
   private
      [Weak] FOwner   : TNeoAndroidCameraProvider;
      FInputTexture   : JSurfaceTexture;
      FInputSurface   : JSurface;
      FInputTexId     : Integer;
      FOutputCache    : TList<TNeoOutputCache>;
      FMatrix         : TJavaArray<Single>;
      FUpdatePending  : Boolean;
      FEGLDisplay     : EGLDisplay;
      FEGLContext     : EGLContext;
      FEGLConfig      : EGLConfig;
      FGrContext      : IGrDirectContext;
      FCameraImage    : ISkImage;
      FPaint          : ISkPaint;
      FSwapConfigured : Boolean;
      FSampling       : TSkSamplingOptions;
      FCurrentSurface : EGLSurface;
      procedure InitEGL;
      procedure TerminateEGL;
      procedure CreateInputSurface(aWidth, aHeight: Integer);
      procedure RenderFrame;
      function  GetCacheFor(const aOutput: JSurfaceOutput): Integer;
      procedure RemovePreviewOutputs;
      procedure RemoveNonPreviewOutputs;
      procedure MarkAllTransformsDirty;
      procedure EnsureOutputTransform(var aCache : TNeoOutputCache);
   public
      FSkipOverlayOnPreview : Boolean; { Quando True, o overlay N�O � desenhado no preview }
      constructor Create(aOwner : TNeoAndroidCameraProvider);
      destructor  Destroy; override;
      { JSurfaceProcessor }
      procedure onInputSurface(surfaceRequest: JSurfaceRequest); cdecl;
      procedure onOutputSurface(surfaceOutput: JSurfaceOutput); cdecl;
      { JSurfaceTexture_OnFrameAvailableListener }
      procedure onFrameAvailable(surfaceTexture: JSurfaceTexture); cdecl;
   end;

   { Video saved callback }
   TVideoSavedCallback = class(TJavaLocal, JVideoCapture_OnVideoSavedCallback)
   private
      FOnResult : TProc<String, Boolean>;
      FFilePath : String;
   public
      constructor Create(const aFilePath: String; aOnResult : TProc<String, Boolean>);
      procedure onError(i: Integer; string_: JString; throwable: JThrowable); cdecl;
      procedure onVideoSaved(outputFileResults: JVideoCapture_OutputFileResults); cdecl;
   end;

   { File-based photo callback (interface � works with TJavaLocal) }
   TPhotoSavedCallback = class(TJavaLocal, JImageCapture_OnImageSavedCallback)
   private
      FPath             : String;
      FOnResult         : TProc<TBitmap>;
      FOverlaySnapshot  : TNeoSubtitleElements;
      [Weak] FOwner     : TNeoAndroidCameraProvider;
   public
      constructor Create(aOwner : TNeoAndroidCameraProvider; const aPath : String;
         const aOverlay : TNeoSubtitleElements; aOnResult : TProc<TBitmap>);
      procedure onImageSaved(results : JImageCapture_OutputFileResults); cdecl;
      procedure onError     (exc : JImageCaptureException); cdecl;
   end;

   { Runnable for ProcessCameraProvider future }
   TProviderReadyCallback = class(TJavaLocal, JRunnable)
   private
      [Weak] FOwner : TNeoAndroidCameraProvider;
      FFuture       : JListenableFuture;
   public
      constructor Create(aOwner : TNeoAndroidCameraProvider; aFuture : JListenableFuture);
      procedure run; cdecl;
   end;

   { Frame analyzer for OnFrame callback }
   TFrameAnalyzer = class(TJavaLocal, JImageAnalysis_Analyzer)
   private
      [Weak] FOwner : TNeoAndroidCameraProvider;
   public
      constructor Create(aOwner : TNeoAndroidCameraProvider);
      procedure analyze(imageProxy : JImageProxy); cdecl;
      function  getDefaultTargetResolution : Jutil_Size; cdecl;
      function  getTargetCoordinateSystem : Integer; cdecl;
      procedure updateTransform(matrix: JMatrix); cdecl;
   end;

   JZoomStateClass = interface(IJavaClass)
      ['{D6B33C67-4E8F-4D2A-B6A9-D8C9BC7643E1}']
   end;

   [JavaSignature('androidx/camera/core/ZoomState')]
   JZoomState = interface(IJavaInstance)
      ['{C6B33C67-4E8F-4D2A-B6A9-D8C9BC7643E1}']
      function getZoomRatio: Single; cdecl;
      function getMaxZoomRatio: Single; cdecl;
      function getMinZoomRatio: Single; cdecl;
      function getLinearZoom: Single; cdecl;
   end;
   TJZoomState = class(TJavaGenericImport<JZoomStateClass, JZoomState>) end;

   [JavaSignature('androidx/camera/core/SurfaceOrientedMeteringPointFactory')]
   JSurfaceOrientedMeteringPointFactory = interface(JMeteringPointFactory)
      ['{C6B33C67-4E8F-4D2A-B6A9-C6B33C674E8F}']
   end;

   [JavaSignature('androidx/camera/core/SurfaceOrientedMeteringPointFactory')]
   JSurfaceOrientedMeteringPointFactoryClass = interface(IJavaClass)
      ['{E8C9BC76-43E1-4E8F-BD53-BC7643E1C6B3}']
      function init(width, height: Single): JSurfaceOrientedMeteringPointFactory; cdecl;
   end;
   TJSurfaceOrientedMeteringPointFactory = class(TJavaGenericImport<JSurfaceOrientedMeteringPointFactoryClass, JSurfaceOrientedMeteringPointFactory>) end;

   { Resultado do auto-foco }
   JFocusMeteringResultClass = interface(JObjectClass)
      ['{A1B2C3D4-E5F6-1234-ABCD-EF1234567890}']
   end;

   [JavaSignature('androidx/camera/core/FocusMeteringResult')]
   JFocusMeteringResult = interface(JObject)
      ['{B1C2D3E4-F5A6-1234-BCDE-FA1234567891}']
      function isFocusSuccessful : Boolean; cdecl;
   end;
   TJFocusMeteringResult = class(TJavaGenericImport<JFocusMeteringResultClass, JFocusMeteringResult>) end;

   { Extens�o do MediaRecorder com getSurface (API 23+) - necess�ria para gravar v�deo com overlay }
   JMediaRecorder_SurfaceClass = interface(JMediaRecorderClass)
      ['{C1D2E3F4-A5B6-1890-C1D2-E3F4A5B67891}']
      { Redeclara init para retornar o tipo correto, evitando incompatibilidade de tipos }
      function init : JMediaRecorder_Surface; cdecl;
   end;

   [JavaSignature('android/media/MediaRecorder')]
   JMediaRecorder_Surface = interface(JMediaRecorder)
      ['{D1E2F3A4-B5C6-1890-D1E2-F3A4B5C67892}']
      function getSurface : JSurface; cdecl;
   end;
   TJMediaRecorder_Surface = class(TJavaGenericImport<JMediaRecorder_SurfaceClass, JMediaRecorder_Surface>) end;

   { Runnable que captura o resultado do foco de forma ass�ncrona }
   TFocusResultRunnable = class(TJavaLocal, JRunnable)
   private
      FFuture   : JListenableFuture;
      FCallback : TProc<Boolean>;
   public
      constructor Create(aFuture : JListenableFuture; aCallback : TProc<Boolean>);
      procedure run; cdecl;
   end;

   TNeoAndroidCameraProvider = class(TNeoCameraProvider, INeoNativeZOrderControl)
   private
      FControl          : TNeoCoreControl;
      FLastRect         : TRectF;
      FTextureView      : JTextureView;
      FPreview          : JPreview;
      FImageAnalysis    : JImageAnalysis;
      FImageCapture     : JImageCapture;
      FCamera           : Jcore_Camera;
      FCameraProvider   : JProcessCameraProvider;
      FSurfaceProvider  : JPreview_SurfaceProvider;
      FTextureListener  : JTextureView_SurfaceTextureListener;
      FProviderCallback : JRunnable;
      FAnalyzer         : JImageAnalysis_Analyzer;
      FSurfaceConsumer  : Jutil_Consumer;
      FPhotoCallback    : JImageCapture_OnImageSavedCallback;
      FPendingPhotoCallbacks : TList<TPhotoSavedCallback>;
      FSurfaceRequest   : JSurfaceRequest;
      FCameraExecutor   : JExecutor;
      FMainExecutor     : JExecutor;
      FVideoCapture     : JVideoCapture;
      FVideoCallback    : JVideoCapture_OnVideoSavedCallback;
      FOnVideoSaved     : TProc<String, Boolean>;
      FContainer        : JFrameLayout;
      FOutlineProvider  : JViewOutlineProvider;
      FSurfaceProcessor : JSurfaceProcessor;
      FCameraEffect     : JCameraEffect;
      FActiveRecording  : JRecording;
      FIsActive         : Boolean;
      FRecordAudio      : Boolean;
      FFlashMode        : TNeoFlashMode;
      FFacing           : TNeoCameraFacing;
      FFrameBitmap      : TBitmap;
      FCamWidth         : Integer;
      FCamHeight        : Integer;
      FViewWidth        : Integer; { Largura f�sica da view em pixels (mantida atualizada por UpdateBounds) }
      FViewHeight       : Integer; { Altura f�sica da view em pixels }
      FShutterSound     : JMediaActionSound;
      FWasActiveBeforePause : Boolean;
      FLastRotation     : Integer;
      FPhotoResolution      : TNeoPhotoResolution;
      FVideoResolution      : TNeoVideoResolution;
      FFocusResultCallback  : TProc<Boolean>;
      FOnError              : TProc<String>;
      FSubtitlePaint        : ISkPaint;
      FSubtitleSampling     : TSkSamplingOptions;
      FSubtitleElements       : TNeoSubtitleElements;
      FSubtitleGate         : TObject;
      FBurnDestCacheW       : Single;
      FBurnDestCacheH       : Single;
      FBurnDestCache        : TRectF;
      FBurnDestCacheValid   : Boolean;
      FSurfaceProcessorImpl : TObject; { TNeoSurfaceProcessor - ref tipada sem depend�ncia circular }
      FMediaRecorder        : JMediaRecorder_Surface;
      FOverlayVideoPath     : String;
      FOverlayInputConnected : Boolean;
      FDesiredZoomRatio      : Single;
      function  HasOverlay : Boolean;
      function  CaptureRotationToSurface(const aValue : TNeoCaptureRotation) : Integer;
      function  GetOverlaySensorRotationDegrees : Integer;
      function  GetCaptureSensorRotationDegrees : Integer;
      procedure BindUseCases;
      procedure ApplyDesiredZoom;
      procedure ApplyImageCaptureTargetRotation;
      procedure OnProviderAvailable(aFuture : JListenableFuture);
      procedure ProvideSurface;
      procedure ConnectOverlayPreview;
      procedure ConnectOverlayOutputToTexture;
      procedure ApplyPreviewTransform(const aViewW, aViewH : Single);
      procedure SyncCorners;
      procedure AspectChanged; override;

      { Provedor }
      procedure StartVideoRecording(const aFilePath : String; aOnResult : TProc<String, Boolean>); override;
      procedure StopVideoRecording; override;
      procedure SetRecordAudio(const aValue : Boolean); override;
      procedure SetPhotoResolution(const aValue : TNeoPhotoResolution); override;
      procedure SetVideoResolution(const aValue : TNeoVideoResolution); override;
      procedure SetSubtitleElements(const aElements : TNeoSubtitleElements); override;
      procedure DrawNativeOverlay(const aCanvas : ISkCanvas; const aWidth, aHeight : Single; const aRotation : Integer = 0);
      procedure DrawNativeOverlayElements(const aCanvas : ISkCanvas; const aWidth, aHeight : Single;
         const aElements : TNeoSubtitleElements; const aRotation : Integer = 0);
      function  BuildPhotoBitmapFromPath(const aPath : String; const aOverlay : TNeoSubtitleElements) : TBitmap;
      procedure NormalizeCaptureBitmap(const aBitmap : TBitmap);
      function  SkiaSurfaceToBitmap(aSurface : ISkSurface; aW, aH : Integer) : TBitmap;
      function  NewCachePhotoFile : JFile;
      procedure ReleasePhotoCallback(aCallback : TPhotoSavedCallback);
   public
      constructor Create;
      destructor  Destroy; override;
      procedure Setup      (const aControl : TNeoCoreControl); override;
      procedure UpdateBounds(const aRect : TRectF; const aScale : Single); override;
      procedure SetActive   (const aValue : Boolean); override;
      function  GetActive   : Boolean; override;
      procedure SetTorch    (const aValue : Boolean); override;
      function  GetTorch    : Boolean; override;
      procedure SetFlashMode(const aValue : TNeoFlashMode); override;
      function  GetFlashMode: TNeoFlashMode; override;
      procedure SetFacing(const aValue : TNeoCameraFacing); override;
      function  GetFacing : TNeoCameraFacing; override;
      procedure SetTargetRotation(const aValue : TNeoCaptureRotation); override;
      procedure SetZoomRatio(const aValue : Single); override;
      function  GetZoomRatio: Single; override;
      function  GetNativeView: IInterface; override;
      procedure FocusAt     (const aX, aY : Single); override;
      procedure TakePhoto   (const aOnResult : TProc<TBitmap>); override;
      procedure PlayShutterSound; override;

      { Controles Adicionais }
      procedure SetWhiteBalance(const aValue : TNeoWhiteBalance); override;
      function  GetWhiteBalance : TNeoWhiteBalance; override;
      procedure SetExposureCompensation(const aValue : Single); override;
      function  GetExposureRange : TNeoExposureRange; override;

      { Callbacks e Estado }
      function  GetIsRecording  : Boolean; override;
      procedure SetOnFocusResult(const aEvent : TProc<Boolean>); override;
      procedure SetOnError      (const aEvent : TProc<String>);  override;

      { INeoNativeZOrderControl }
      Procedure BringNativeToFront;
      Procedure SendNativeToBack;

      { INeoNativeLifecycle }
      procedure LowMemory; override;
      procedure Pause; override;
      procedure Resume; override;
   end;

implementation

uses
  System.Permissions,
  Androidapi.JNI.App,
  NeoUI.Camera,
  NeoUI.NativeLayer,
  NeoUI.FrameManager,
  NeoUI.MediaPaths;

type
  THackCamera = class(TNeoCamera);

function ANativeWindow_fromSurface(Env: PJNIEnv; Surface: JNIObject): PANativeWindow; cdecl; external AndroidLib name 'ANativeWindow_fromSurface';
procedure ANativeWindow_release(window: PANativeWindow); cdecl; external AndroidLib name 'ANativeWindow_release';

{ TPreviewSurfaceProvider }

constructor TPreviewSurfaceProvider.Create(aOwner : TNeoAndroidCameraProvider);
begin
Inherited Create;
FOwner := aOwner;
end;

procedure TPreviewSurfaceProvider.onSurfaceRequested(request : JSurfaceRequest); cdecl;
var
   LSize : Jutil_Size;
begin
If Not Assigned(FOwner) Then Exit;
LSize := request.getResolution;
FOwner.FCamWidth       := LSize.getWidth;
FOwner.FCamHeight      := LSize.getHeight;
FOwner.FSurfaceRequest := request;
If FOwner.HasOverlay Then
   FOwner.ConnectOverlayPreview
Else
   FOwner.ProvideSurface;
end;

{ TNeoManualSurfaceOutput }

constructor TNeoManualSurfaceOutput.Create(aSurface: JSurface; aSize: Jutil_Size; aRotationDegrees : Integer = 0);
begin
inherited Create;
FSurface         := aSurface;
FSize            := aSize;
FRotationDegrees := aRotationDegrees;
end;

procedure TNeoManualSurfaceOutput.close; cdecl; begin end;
function TNeoManualSurfaceOutput.getRotationDegrees: Integer; cdecl; begin Result := FRotationDegrees; end;
function TNeoManualSurfaceOutput.getSize: Jutil_Size; cdecl; begin Result := FSize; end;
function TNeoManualSurfaceOutput.getTargets: Integer; cdecl; begin Result := 1; { PREVIEW } end;
procedure TNeoManualSurfaceOutput.updateTransformMatrix(fArray, fArray1: TJavaArray<Single>); cdecl; begin end;

function TNeoManualSurfaceOutput.getSurface(executor: JExecutor; consumer: Jutil_Consumer): JSurface; cdecl;
begin
Result := FSurface;
end;

{ TTextureSurfaceListener }

constructor TTextureSurfaceListener.Create(aOwner : TNeoAndroidCameraProvider);
begin
Inherited Create;
FOwner := aOwner;
end;

procedure TTextureSurfaceListener.onSurfaceTextureAvailable(tex : JSurfaceTexture; w, h : Integer); cdecl;
begin
If Assigned(FOwner) Then
   Begin
   FOwner.FViewWidth  := w;
   FOwner.FViewHeight := h;
   If FOwner.HasOverlay Then
      FOwner.ConnectOverlayPreview
   Else
      FOwner.ProvideSurface;
   End;
end;

function TTextureSurfaceListener.onSurfaceTextureDestroyed(tex : JSurfaceTexture) : Boolean; cdecl;
begin
Result := True;
end;

procedure TTextureSurfaceListener.onSurfaceTextureSizeChanged(tex : JSurfaceTexture; w, h : Integer); cdecl;
begin
If Assigned(FOwner) Then
   Begin
   FOwner.FViewWidth  := w;
   FOwner.FViewHeight := h;
   If FOwner.HasOverlay Then
      FOwner.ConnectOverlayPreview
   Else
      FOwner.ProvideSurface;
   End;
end;

procedure TTextureSurfaceListener.onSurfaceTextureUpdated(tex : JSurfaceTexture); cdecl;
begin
end;

{ TSurfaceResultConsumer }

procedure TSurfaceResultConsumer.accept(obj : JObject); cdecl;
begin
end;

{ TVideoSavedCallback }

constructor TVideoSavedCallback.Create(const aFilePath: String; aOnResult : TProc<String, Boolean>);
begin
  Inherited Create;
  FFilePath := aFilePath;
  FOnResult := aOnResult;
end;

procedure TVideoSavedCallback.onError(i: Integer; string_: JString; throwable: JThrowable); cdecl;
begin
  if Assigned(FOnResult) then
    TThread.Queue(nil, procedure begin FOnResult(FFilePath, False); end);
end;

procedure TVideoSavedCallback.onVideoSaved(outputFileResults: JVideoCapture_OutputFileResults); cdecl;
begin
  if FFilePath <> '' then
     TNeoMediaPaths.ExtractVideoThumbnail(FFilePath, TNeoMediaPaths.VideoThumbPath(FFilePath));
  if Assigned(FOnResult) then
    TThread.Queue(nil, procedure begin FOnResult(FFilePath, True); end);
end;

{ TNeoSurfaceProcessor }

constructor TNeoSurfaceProcessor.Create(aOwner: TNeoAndroidCameraProvider);
begin
inherited Create;
FOwner          := aOwner;
FOutputCache    := TList<TNeoOutputCache>.Create;
FMatrix         := TJavaArray<Single>.Create(16);
FPaint          := TSkPaint.Create;
FSwapConfigured := False;
FSkipOverlayOnPreview := True; { Preview usa o SubtitleGroup do NeoUI; burn-in só em foto/vídeo }
FSampling       := TSkSamplingOptions.Create(TSkFilterMode.Linear, TSkMipmapMode.None);
end;

destructor TNeoSurfaceProcessor.Destroy;
begin
TerminateEGL;
FOutputCache.Free;
FMatrix.Free;
inherited;
end;

function TNeoSurfaceProcessor.GetCacheFor(const aOutput: JSurfaceOutput): Integer;
var
   I : Integer;
begin
Result := -1;
for I := 0 to FOutputCache.Count - 1 do
   if (FOutputCache[I].SurfaceOutput as ILocalObject).GetObjectID = (aOutput as ILocalObject).GetObjectID then
      Exit(I);
end;

procedure TNeoSurfaceProcessor.RemovePreviewOutputs;
var
   I     : Integer;
   LCache: TNeoOutputCache;
begin
for I := FOutputCache.Count - 1 Downto 0 do
   begin
   LCache := FOutputCache[I];
   if not LCache.IsPreview then
      Continue;
   if LCache.EGLSurface <> EGL_NO_SURFACE then
      eglDestroySurface(FEGLDisplay, LCache.EGLSurface);
   if LCache.NativeWindow <> Nil then
      ANativeWindow_release(LCache.NativeWindow);
   FOutputCache.Delete(I);
   end;
FCameraImage    := Nil;
FCurrentSurface := EGL_NO_SURFACE;
end;

procedure TNeoSurfaceProcessor.RemoveNonPreviewOutputs;
var
   I     : Integer;
   LCache: TNeoOutputCache;
begin
{ MediaRecorder / capturas: remover ANTES de release da Surface nativa,
  senão RenderFrame faz eglSwapBuffers em surface morta (abort nativo). }
for I := FOutputCache.Count - 1 Downto 0 do
   begin
   LCache := FOutputCache[I];
   if LCache.IsPreview then
      Continue;
   if LCache.EGLSurface <> EGL_NO_SURFACE then
      eglDestroySurface(FEGLDisplay, LCache.EGLSurface);
   if LCache.NativeWindow <> Nil then
      ANativeWindow_release(LCache.NativeWindow);
   FOutputCache.Delete(I);
   end;
FCurrentSurface := EGL_NO_SURFACE;
end;

procedure TNeoSurfaceProcessor.CreateInputSurface(aWidth, aHeight: Integer);
var
   LTexId : Integer;
   LAttribs : array[0..4] of EGLint;
   LPbuffer : EGLSurface;
begin
if FEGLContext = EGL_NO_CONTEXT then
   begin
   InitEGL;
   { Create a dummy pbuffer surface to make context current }
   LAttribs[0] := EGL_WIDTH;  LAttribs[1] := 1;
   LAttribs[2] := EGL_HEIGHT; LAttribs[3] := 1;
   LAttribs[4] := EGL_NONE;
   LPbuffer := eglCreatePbufferSurface(FEGLDisplay, FEGLConfig, @LAttribs[0]);
   end;
if FInputTexId = 0 then
   begin
   glGenTextures(1, @LTexId);
   FInputTexId := LTexId;
   end;
FInputTexture := TJSurfaceTexture.JavaClass.init(FInputTexId);
FInputTexture.setDefaultBufferSize(aWidth, aHeight);
FInputTexture.setOnFrameAvailableListener(Self);
FInputSurface := TJSurface.JavaClass.init(FInputTexture);
FOwner.FCamWidth  := aWidth;
FOwner.FCamHeight := aHeight;
end;

procedure TNeoSurfaceProcessor.onInputSurface(surfaceRequest: JSurfaceRequest); cdecl;
var
   LSize : Jutil_Size;
   LConsumer : TSurfaceResultConsumer;
   LCache : TNeoOutputCache;
begin
{ � obrigat�rio limpar o cache de sa�da quando uma nova superf�cie � solicitada (ex: na rota��o) }
{ Sem isso, a renderiza��o continua desenhando na superf�cie morta da orienta��o anterior }
FCameraImage    := Nil;
FSwapConfigured := False;
for LCache in FOutputCache do
   begin
   if LCache.EGLSurface <> EGL_NO_SURFACE then eglDestroySurface(FEGLDisplay, LCache.EGLSurface);
   if LCache.NativeWindow <> Nil then ANativeWindow_release(LCache.NativeWindow);
   end;
FOutputCache.Clear;
if Assigned(FInputSurface) then
   begin
   FInputSurface.release;
   FInputSurface := Nil;
   end;
LSize := surfaceRequest.getResolution;
CreateInputSurface(LSize.getWidth, LSize.getHeight);
LConsumer := TSurfaceResultConsumer.Create;
surfaceRequest.provideSurface(FInputSurface, FOwner.FCameraExecutor, LConsumer);
FCurrentSurface := EGL_NO_SURFACE;
end;

procedure TNeoSurfaceProcessor.onOutputSurface(surfaceOutput: JSurfaceOutput); cdecl;
var
   LCache : TNeoOutputCache;
begin
   var LIdx : Integer := GetCacheFor(surfaceOutput);
   if LIdx >= 0 then
      begin
      LCache := FOutputCache[LIdx];
      LCache.Width  := surfaceOutput.getSize().getWidth();
      LCache.Height := surfaceOutput.getSize().getHeight();
      LCache.SkSurface := Nil;
      LCache.TransformDirty := True;
      FOutputCache[LIdx] := LCache;
      Exit;
      end;
FillChar(LCache, SizeOf(LCache), 0);
LCache.SurfaceOutput := surfaceOutput;
LCache.Width         := surfaceOutput.getSize().getWidth();
LCache.Height        := surfaceOutput.getSize().getHeight();
LCache.TransformDirty := True;
FOutputCache.Add(LCache);
end;

procedure TNeoSurfaceProcessor.onFrameAvailable(surfaceTexture: JSurfaceTexture); cdecl;
begin
FUpdatePending := True;
RenderFrame;
end;

procedure TNeoSurfaceProcessor.InitEGL;
var
   LAttribs    : array[0..12] of EGLint;
   LCtxAttribs : array[0..2] of EGLint;
   LNumConfigs : EGLint;
begin
FEGLDisplay := eglGetDisplay(EGL_DEFAULT_DISPLAY);
eglInitialize(FEGLDisplay, Nil, Nil);
LAttribs[0]  := EGL_RED_SIZE;   LAttribs[1]  := 8;
LAttribs[2]  := EGL_GREEN_SIZE; LAttribs[3]  := 8;
LAttribs[4]  := EGL_BLUE_SIZE;  LAttribs[5]  := 8;
LAttribs[6]  := EGL_ALPHA_SIZE; LAttribs[7]  := 8;
LAttribs[8]  := EGL_RENDERABLE_TYPE; LAttribs[9] := EGL_OPENGL_ES2_BIT;
LAttribs[10] := EGL_SURFACE_TYPE; LAttribs[11] := EGL_WINDOW_BIT;
LAttribs[12] := EGL_NONE;
eglChooseConfig(FEGLDisplay, @LAttribs[0], @FEGLConfig, 1, @LNumConfigs);
LCtxAttribs[0] := EGL_CONTEXT_CLIENT_VERSION;
LCtxAttribs[1] := 2;
LCtxAttribs[2] := EGL_NONE;
FEGLContext := eglCreateContext(FEGLDisplay, FEGLConfig, EGL_NO_CONTEXT, @LCtxAttribs[0]);
end;


procedure TNeoSurfaceProcessor.MarkAllTransformsDirty;
var
   I : Integer;
   LCache : TNeoOutputCache;
begin
for I := 0 to FOutputCache.Count - 1 do
   begin
   LCache := FOutputCache[I];
   LCache.TransformDirty := True;
   FOutputCache[I] := LCache;
   end;
end;

procedure TNeoSurfaceProcessor.EnsureOutputTransform(var aCache : TNeoOutputCache);
var
   LCamEffW, LCamEffH, LScale : Single;
   LCenterX, LCenterY : Single;
begin
If not aCache.TransformDirty Then Exit;
aCache.CachedRot := aCache.SurfaceOutput.getRotationDegrees;
LCenterX := aCache.Width / 2;
LCenterY := aCache.Height / 2;
If (aCache.CachedRot = 90) Or (aCache.CachedRot = 270) Then
   Begin
   LCamEffW := FOwner.FCamHeight;
   LCamEffH := FOwner.FCamWidth;
   End
Else
   Begin
   LCamEffW := FOwner.FCamWidth;
   LCamEffH := FOwner.FCamHeight;
   End;
If LCamEffW > 0 Then
   LScale := Max(aCache.Width / LCamEffW, aCache.Height / LCamEffH)
Else
   LScale := 1;
aCache.CachedDest := TRectF.Create(
   -(FOwner.FCamWidth  * LScale) / 2,
   -(FOwner.FCamHeight * LScale) / 2,
    (FOwner.FCamWidth  * LScale) / 2,
    (FOwner.FCamHeight * LScale) / 2);
If FCameraImage <> Nil Then
   aCache.CachedSrc := TRectF.Create(0, 0, FCameraImage.Width, FCameraImage.Height)
Else
   aCache.CachedSrc := TRectF.Empty;
aCache.CachedMatrix := TMatrix.CreateRotation(DegToRad(aCache.CachedRot)) *
                       TMatrix.CreateTranslation(LCenterX, LCenterY);
aCache.TransformDirty := False;
end;

procedure TNeoSurfaceProcessor.RenderFrame;
var
   I         : Integer;
   LCache    : TNeoOutputCache;
   LEnv      : PJNIEnv;
   LRT       : IGrBackendRenderTarget;
   LGLInfo   : TGrGlFramebufferInfo;
   LBT       : IGrBackendTexture;
   LBTInfo   : TGrGlTextureInfo;
   LConsumer : TSurfaceResultConsumer;
   LCanvas   : ISkCanvas;
begin
if not (FUpdatePending and Assigned(FInputTexture)) then Exit;
{ Após Hide/Stop a sessão some — não renderizar em surfaces liberadas. }
if (FOwner = nil) or (not FOwner.FIsActive) then
   begin
   FUpdatePending := False;
   Exit;
   end;
if FEGLContext = EGL_NO_CONTEXT then InitEGL;
LEnv := TJNIResolver.GetJNIEnv;

{ 1. Garante que pelo menos a primeira sa�da esteja pronta }
if (FOutputCache.Count > 0) and (FOutputCache[0].EGLSurface = EGL_NO_SURFACE) then
   begin
   LCache              := FOutputCache[0];
   LConsumer           := TSurfaceResultConsumer.Create;
   LCache.NativeWindow := ANativeWindow_fromSurface(LEnv, (LCache.SurfaceOutput.getSurface(FOwner.FCameraExecutor, LConsumer) as ILocalObject).GetObjectID);
   LCache.EGLSurface   := eglCreateWindowSurface(FEGLDisplay, FEGLConfig, EGLNativeWindowType(LCache.NativeWindow), Nil);
   FOutputCache[0]     := LCache;
   end;

{ 2. Ativa contexto na primeira sa�da para atualizar textura }
if (FOutputCache.Count > 0) and (FOutputCache[0].EGLSurface <> EGL_NO_SURFACE) then
   begin
   eglMakeCurrent(FEGLDisplay, FOutputCache[0].EGLSurface, FOutputCache[0].EGLSurface, FEGLContext);
   { Desabilita VSync na thread da c�mera para n�o bloquear o pipeline }
   if not FSwapConfigured then
      begin
      eglSwapInterval(FEGLDisplay, 0);
      FSwapConfigured := True;
      end;
   end;

FInputTexture.updateTexImage;
FUpdatePending := False;

if FGrContext = Nil then FGrContext := TGrDirectContext.MakeGl;

{ 3. Cache da imagem da c�mera (OES Texture -> Skia Image) }
if FCameraImage = Nil then
   begin
   LBTInfo.ID     := FInputTexId;
   LBTInfo.Target := $8D65; // GL_TEXTURE_EXTERNAL_OES
   LBTInfo.Format := $8058;
   LBT            := TGrBackendTexture.CreateGl(FOwner.FCamWidth, FOwner.FCamHeight, False, LBTInfo);
   FCameraImage   := TSkImage.MakeFromTexture(FGrContext, LBT, TGrSurfaceOrigin.TopLeft, TSkColorType.RGBA8888, TSkAlphaType.Opaque, TSkColorSpace.MakeSRGB);
   MarkAllTransformsDirty;
   end;

{ 4. Renderiza em cada saida }
for I := 0 to FOutputCache.Count - 1 do
   begin
   LCache := FOutputCache[I];
   if LCache.EGLSurface = EGL_NO_SURFACE then
      begin
      LConsumer           := TSurfaceResultConsumer.Create;
      LCache.NativeWindow := ANativeWindow_fromSurface(LEnv, (LCache.SurfaceOutput.getSurface(FOwner.FCameraExecutor, LConsumer) as ILocalObject).GetObjectID);
      LCache.EGLSurface   := eglCreateWindowSurface(FEGLDisplay, FEGLConfig, EGLNativeWindowType(LCache.NativeWindow), Nil);
      FOutputCache[I]     := LCache;
      end;

   if FCurrentSurface <> LCache.EGLSurface then
      begin
      eglMakeCurrent(FEGLDisplay, LCache.EGLSurface, LCache.EGLSurface, FEGLContext);
      FCurrentSurface := LCache.EGLSurface;
      end;

   if LCache.SkSurface = Nil then
      begin
      LGLInfo.FBOID    := 0;
      LGLInfo.Format   := $8058; // GR_GL_RGBA8
      LRT := TGrBackendRenderTarget.CreateGl(LCache.Width, LCache.Height, 0, 8, LGLInfo);
      { BottomLeft: origem padrao OpenGL; Skia inverte Y (0,0 no topo-esquerdo). }
      LCache.SkSurface := TSkSurface.MakeFromRenderTarget(FGrContext, LRT, TGrSurfaceOrigin.BottomLeft, TSkColorType.RGBA8888, Nil);
      LCache.TransformDirty := True;
      FOutputCache[I] := LCache;
      end;

   EnsureOutputTransform(LCache);
   FOutputCache[I] := LCache;

   glViewport(0, 0, LCache.Width, LCache.Height);
   LCanvas := LCache.SkSurface.Canvas;
   LCanvas.SetMatrix(LCache.CachedMatrix);
   LCanvas.DrawImageRect(FCameraImage, LCache.CachedSrc, LCache.CachedDest, FSampling, FPaint);
   LCanvas.ResetMatrix;

   { Preview: overlay vem da layer NeoUI (FSubtitleGroup). Burn-in so em outputs
     nao-preview (MediaRecorder / surfaces de captura). }
   If (Not LCache.IsPreview) Or (Not FSkipOverlayOnPreview) Then
      FOwner.DrawNativeOverlay(LCanvas, LCache.Width, LCache.Height, LCache.CachedRot);

   LCache.SkSurface.Flush;
   eglSwapBuffers(FEGLDisplay, LCache.EGLSurface);
   end;
end;

procedure TNeoSurfaceProcessor.TerminateEGL;
var
   LCache : TNeoOutputCache;
begin
FCameraImage := Nil;
for LCache in FOutputCache do
   begin
   if LCache.EGLSurface <> EGL_NO_SURFACE then eglDestroySurface(FEGLDisplay, LCache.EGLSurface);
   if LCache.NativeWindow <> Nil then ANativeWindow_release(LCache.NativeWindow);
   end;
FOutputCache.Clear;

if FEGLDisplay <> EGL_NO_DISPLAY then
   begin
   eglMakeCurrent(FEGLDisplay, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
   if FEGLContext <> EGL_NO_CONTEXT then eglDestroyContext(FEGLDisplay, FEGLContext);
   eglTerminate(FEGLDisplay);
   end;
FEGLContext := EGL_NO_CONTEXT;
FEGLDisplay := EGL_NO_DISPLAY;
FCurrentSurface := EGL_NO_SURFACE;
FGrContext  := Nil;
end;

{ TPhotoSavedCallback }

constructor TPhotoSavedCallback.Create(aOwner : TNeoAndroidCameraProvider; const aPath : String;
   const aOverlay : TNeoSubtitleElements; aOnResult : TProc<TBitmap>);
begin
   Inherited Create;
   FOwner            := aOwner;
   FPath             := aPath;
   FOverlaySnapshot  := Copy(aOverlay);
   FOnResult         := aOnResult;
end;

procedure TPhotoSavedCallback.onImageSaved(results : JImageCapture_OutputFileResults); cdecl;
var
   LBmp      : TBitmap;
   LOwner    : TNeoAndroidCameraProvider;
   LOnResult : TProc<TBitmap>;
   LPath     : String;
   LOverlay  : TNeoSubtitleElements;
begin
   { MainExecutor: sem JNI aqui — path e overlay já copiados no Create }
   LOwner    := FOwner;
   LOnResult := FOnResult;
   LPath     := FPath;
   LOverlay  := FOverlaySnapshot;
   try
      LBmp := nil;
      if Assigned(LOwner) then
         LBmp := LOwner.BuildPhotoBitmapFromPath(LPath, LOverlay)
      else if LPath <> '' then
         LBmp := TBitmap.CreateFromFile(LPath);
      if Assigned(LOnResult) then
         LOnResult(LBmp);
   except
      if Assigned(LOnResult) then
         LOnResult(nil);
   end;
   { Cache CameraX (neo_photo_*) não é mais necessário após o bitmap. }
   if (LPath <> '') and FileExists(LPath) then
      DeleteFile(LPath);
   if Assigned(LOwner) then
      LOwner.ReleasePhotoCallback(Self);
end;

procedure TPhotoSavedCallback.onError(exc : JImageCaptureException); cdecl;
var
   LOwner    : TNeoAndroidCameraProvider;
   LOnResult : TProc<TBitmap>;
   LPath     : String;
begin
   LOwner    := FOwner;
   LOnResult := FOnResult;
   LPath     := FPath;
   if exc <> nil then
      Log.d('NeoUI: TakePhoto onError: ' + JStringToString(exc.getMessage));
   if Assigned(LOnResult) then
      LOnResult(nil);
   if (LPath <> '') and FileExists(LPath) then
      DeleteFile(LPath);
   if Assigned(LOwner) then
      LOwner.ReleasePhotoCallback(Self);
end;

{ TProviderReadyCallback }

constructor TProviderReadyCallback.Create(aOwner : TNeoAndroidCameraProvider; aFuture : JListenableFuture);
begin
Inherited Create;
FOwner := aOwner;
FFuture := aFuture;
end;

procedure TProviderReadyCallback.run; cdecl;
begin
If Assigned(FOwner) Then
   FOwner.OnProviderAvailable(FFuture);
end;

{ TFrameAnalyzer }

constructor TFrameAnalyzer.Create(aOwner : TNeoAndroidCameraProvider);
begin
Inherited Create;
FOwner := aOwner;
end;

function BufferPosition(const aBuffer : JByteBuffer) : Integer;
var
   LEnv : PJNIEnv;
   LObj : JNIObject;
   LCls : JNIClass;
   LMid : JNIMethodID;
begin
Result := 0;
if aBuffer = Nil then Exit;
LEnv := TJNIResolver.GetJNIEnv;
LObj := (aBuffer as ILocalObject).GetObjectID;
LCls := LEnv^.GetObjectClass(LEnv, LObj);
if LCls = Nil then Exit;
try
   LMid := LEnv^.GetMethodID(LEnv, LCls, MarshaledAString(AnsiString('position')), MarshaledAString(AnsiString('()I')));
   if LEnv^.ExceptionCheck(LEnv) <> 0 then
      begin
      LEnv^.ExceptionClear(LEnv);
      Exit;
      end;
   if LMid <> Nil then
      Result := LEnv^.CallIntMethod(LEnv, LObj, LMid);
finally
   LEnv^.DeleteLocalRef(LEnv, LCls);
   end;
end;

function PlaneBytes(const aPlane : JImageProxy_PlaneProxy; out aCap : Integer) : PByte;
var
   LBuffer : JByteBuffer;
   LRaw    : Pointer;
   LPos    : Integer;
begin
Result := Nil;
aCap := 0;
if aPlane = Nil then Exit;
LBuffer := aPlane.getBuffer;
if LBuffer = Nil then Exit;
{ remaining conta a partir de position. O endereço direto é a base do buffer. }
aCap := LBuffer.remaining;
if aCap <= 0 then
   begin
   aCap := 0;
   Exit;
   end;
LRaw := TJNIResolver.GetJNIEnv^.GetDirectBufferAddress(TJNIResolver.GetJNIEnv, TJNIResolver.JavaInstanceToID(LBuffer));
if LRaw = Nil then
   begin
   aCap := 0;
   Exit;
   end;
LPos := BufferPosition(LBuffer);
if LPos < 0 then
   LPos := 0;
Result := PByte(LRaw) + LPos;
end;

function PackImageProxyNv21(const imageProxy : JImageProxy) : TBytes;
var
   LPlanes : TJavaObjectArray<JImageProxy_PlaneProxy>;
   LW, LH, LYSize, LCW, LCH, LRow, LCol : Integer;
   LYPtr, LUPtr, LVPtr, LDst : PByte;
   LYCap, LUCap, LVCap : Integer;
   LYStride, LUStride, LVStride, LUPix, LVPix, LUi, LVi : Integer;
begin
Result := Nil;
if imageProxy = Nil then Exit;
LW := imageProxy.getWidth;
LH := imageProxy.getHeight;
if (LW <= 1) or (LH <= 1) then Exit;
LPlanes := imageProxy.getPlanes;
if (LPlanes = Nil) or (LPlanes.Length < 3) then Exit;
LYPtr := PlaneBytes(LPlanes.Items[0], LYCap);
LUPtr := PlaneBytes(LPlanes.Items[1], LUCap);
LVPtr := PlaneBytes(LPlanes.Items[2], LVCap);
if (LYPtr = Nil) or (LUPtr = Nil) or (LVPtr = Nil) then Exit;
LYStride := LPlanes.Items[0].getRowStride;
LUStride := LPlanes.Items[1].getRowStride;
LVStride := LPlanes.Items[2].getRowStride;
LUPix := LPlanes.Items[1].getPixelStride;
LVPix := LPlanes.Items[2].getPixelStride;
if (LYStride <= 0) or (LUStride <= 0) or (LVStride <= 0) or (LUPix <= 0) or (LVPix <= 0) then Exit;
LYSize := LW * LH;
SetLength(Result, LYSize + (LW * LH) div 2);
LDst := @Result[0];
for LRow := 0 to LH - 1 do
   begin
   if (LRow * LYStride) + LW > LYCap then
      begin
      Result := Nil;
      Exit;
      end;
   Move((LYPtr + LRow * LYStride)^, (LDst + LRow * LW)^, LW);
   end;
LCW := LW div 2;
LCH := LH div 2;
for LRow := 0 to LCH - 1 do
   for LCol := 0 to LCW - 1 do
      begin
      LVi := LRow * LVStride + LCol * LVPix;
      LUi := LRow * LUStride + LCol * LUPix;
      if (LVi >= 0) and (LVi < LVCap) then
         LDst[LYSize + LRow * LW + LCol * 2] := LVPtr[LVi]
      else
         LDst[LYSize + LRow * LW + LCol * 2] := 128;
      if (LUi >= 0) and (LUi < LUCap) then
         LDst[LYSize + LRow * LW + LCol * 2 + 1] := LUPtr[LUi]
      else
         LDst[LYSize + LRow * LW + LCol * 2 + 1] := 128;
      end;
end;

procedure TFrameAnalyzer.analyze(imageProxy : JImageProxy); cdecl;
var
   LFrame : TNeoCameraFrame;
   LNv21  : TBytes;
   LInfo  : JImageInfo;
begin
if imageProxy = Nil then
   begin
   Log.d('NeoUI: analyze() - imageProxy is NIL');
   Exit;
   end;
try
   try
      if Assigned(FOwner) and Assigned(FOwner.OnFrame) then
         begin
         LNv21 := PackImageProxyNv21(imageProxy);
         if Length(LNv21) > 0 then
            begin
            LFrame := Default(TNeoCameraFrame);
            LFrame.Width := imageProxy.getWidth;
            LFrame.Height := imageProxy.getHeight;
            LFrame.Format := TNeoFrameFormat.ffNV21;
            LFrame.Data := @LNv21[0];
            LFrame.DataSize := Length(LNv21);
            LInfo := imageProxy.getImageInfo;
            if LInfo <> Nil then
               LFrame.Rotation := LInfo.getRotationDegrees;
            FOwner.OnFrame(FOwner.FControl, LFrame);
            end;
         end;
   finally
      imageProxy.close;
   end;
except
   on E: Exception do
      Log.d('NeoUI: analyze() - EXCEPTION FATAL: ' + E.Message);
   end;
end;

function TFrameAnalyzer.getDefaultTargetResolution : Jutil_Size;
begin
Result := Nil;
end;

function TFrameAnalyzer.getTargetCoordinateSystem : Integer;
begin
Result := 0; { COORDINATE_SYSTEM_ORIGINAL }
end;

procedure TFrameAnalyzer.updateTransform(matrix: JMatrix);
begin
{ No-op }
end;

{ TFocusResultRunnable }

constructor TFocusResultRunnable.Create(aFuture : JListenableFuture; aCallback : TProc<Boolean>);
Begin
Inherited Create;
FFuture   := aFuture;
FCallback := aCallback;
End;

procedure TFocusResultRunnable.run; cdecl;
var
   LObj     : JObject;
   LSuccess : Boolean;
Begin
LSuccess := False;
Try
   LObj := FFuture.get;
   If Assigned(LObj) Then
      LSuccess := TJFocusMeteringResult.Wrap((LObj as ILocalObject).GetObjectID).isFocusSuccessful;
Except
   End;
If Assigned(FCallback) Then
   TThread.Queue(Nil, procedure Begin FCallback(LSuccess); End);
End;

{ TNeoAndroidCameraProvider }

constructor TNeoAndroidCameraProvider.Create;
begin
Inherited;
FLastRotation    := -1;
FIsActive        := False;
FFlashMode       := TNeoFlashMode.fmAuto;
FFacing          := TNeoCameraFacing.cfBack;
FWasActiveBeforePause := False;
FPhotoResolution      := TNeoPhotoResolution.prHigh_1080p;
FVideoResolution      := TNeoVideoResolution.vrFullHD_1080p;
FCameraExecutor       := TJExecutor.Wrap((TJExecutors.JavaClass.newSingleThreadExecutor as ILocalObject).GetObjectID);
FPendingPhotoCallbacks := TList<TPhotoSavedCallback>.Create;
FSurfaceProvider := TPreviewSurfaceProvider.Create(Self);
FTextureListener := TTextureSurfaceListener.Create(Self);
FSubtitlePaint := TSkPaint.Create;
FSubtitlePaint.AntiAlias := True;
FSubtitleSampling := TSkSamplingOptions.Create(TSkFilterMode.Linear, TSkMipmapMode.None);
FSubtitleGate := TObject.Create;
FBurnDestCacheValid := False;
FOverlayInputConnected := False;
FDesiredZoomRatio := 1.0;
end;

destructor TNeoAndroidCameraProvider.Destroy;
begin
If Assigned(FCameraProvider) Then
   FCameraProvider.unbindAll;
FreeAndNil(FFrameBitmap);
FreeAndNil(FPendingPhotoCallbacks);
FreeAndNil(FSubtitleGate);
Inherited;
end;


procedure TNeoAndroidCameraProvider.Setup(const aControl : TNeoCoreControl);
var
   LFuture : JListenableFuture;
begin
FControl := aControl;
TThread.Queue(Nil, TThreadProcedure(procedure
   var
      LActivity : JActivity;
   Begin
   LActivity := TAndroidHelper.Activity;
   If Not Assigned(FContainer) Then
      Begin
      Try
         FContainer := TJFrameLayout.JavaClass.init(LActivity);
         FContainer.setClickable(False);
         FContainer.setFocusable(False);
         FContainer.setEnabled(False);

         FTextureView := TJTextureView.JavaClass.init(LActivity);
         FTextureView.setSurfaceTextureListener(FTextureListener);
         FTextureView.setClickable(False);
         FTextureView.setFocusable(False);
         FTextureView.setEnabled(False);
         FTextureView.setOpaque(False);

         FContainer.addView(FTextureView);

         TNeoNativeLayerManager.AttachBackgroundView(Pointer(FContainer));
      Except
         On E : Exception Do
            Begin
            Log.d('NeoUI: Error Creating Preview Container: ' + E.Message);
            Exit;
            End;
         End;
      End;

   UpdateBounds(FControl.AbsoluteRect, Screen.Displays[0].Scale);

   Try
      TJProcessCameraProvider.JavaClass.configureInstance(TJCamera2Config.JavaClass.defaultConfig);
   Except
      On E : Exception Do Log.d('NeoUI: Error: ' + E.Message);
      End;
   Try
      LFuture := TJProcessCameraProvider.JavaClass.getInstance(LActivity);
      FProviderCallback := TProviderReadyCallback.Create(Self, LFuture);
      LFuture.addListener(FProviderCallback, FCameraExecutor);
   Except
      On E : Exception Do Log.d('NeoUI: Error getting CameraProvider: ' + E.Message);
      End;
   End));
end;

procedure TNeoAndroidCameraProvider.OnProviderAvailable(aFuture : JListenableFuture);
var
   LObj : JObject;
begin
Try
   LObj := aFuture.get;
Except
   Exit;
   End;
TThread.Queue(Nil, TThreadProcedure(procedure
   Begin
   If Assigned(LObj) Then
      Begin
      FCameraProvider := TJProcessCameraProvider.Wrap(
         (LObj as ILocalObject).GetObjectID);
      If FIsActive Then
         BindUseCases;
      End
   Else
      Begin
      Log.d('NeoUI: CameraProvider Object is Nil');
      If Assigned(FOnError) Then
         TThread.Queue(Nil, procedure Begin FOnError('Camera provider unavailable'); End);
      End;
   End));
end;

function TNeoAndroidCameraProvider.HasOverlay: Boolean;
begin
   Result := Length(FSubtitleElements) > 0;
end;

function TNeoAndroidCameraProvider.CaptureRotationToSurface(const aValue : TNeoCaptureRotation) : Integer;
begin
case aValue of
   TNeoCaptureRotation.crRotation90:  Result := 1; { Surface.ROTATION_90 }
   TNeoCaptureRotation.crRotation180: Result := 2; { Surface.ROTATION_180 }
   TNeoCaptureRotation.crRotation270: Result := 3; { Surface.ROTATION_270 }
else
   Result := 0; { Surface.ROTATION_0 }
end;
end;

function TNeoAndroidCameraProvider.GetOverlaySensorRotationDegrees : Integer;
var
   LTargetRot : Integer;
begin
{ Preview: relativo ao Display (Activity portrait-locked → quase sempre 0). }
LTargetRot := FLastRotation;
If LTargetRot < 0 Then
   LTargetRot := 0;
If Assigned(FCamera) Then
   Result := FCamera.getCameraInfo.getSensorRotationDegrees(LTargetRot)
Else
   Case LTargetRot Of
      0: Result := 90;
      1: Result := 0;
      2: Result := 270;
      3: Result := 180;
   Else
      Result := 90;
   End;
end;

function TNeoAndroidCameraProvider.GetCaptureSensorRotationDegrees : Integer;
var
   LTargetRot : Integer;
begin
{ Gravação/captura: relativo a TargetRotation (acelerômetro), não ao Display.
  Senão MediaRecorder em paisagem (W>H) ainda desenha com matriz de retrato. }
LTargetRot := CaptureRotationToSurface(FTargetRotation);
If Assigned(FCamera) Then
   Result := FCamera.getCameraInfo.getSensorRotationDegrees(LTargetRot)
Else
   Case LTargetRot Of
      0: Result := 90;
      1: Result := 0;
      2: Result := 270;
      3: Result := 180;
   Else
      Result := 90;
   End;
end;

procedure TNeoAndroidCameraProvider.ApplyImageCaptureTargetRotation;
begin
If Not Assigned(FImageCapture) Then
   Exit;
Try
   FImageCapture.setTargetRotation(CaptureRotationToSurface(FTargetRotation));
Except
   on E: Exception do
      Log.d('NeoUI: setTargetRotation failed: ' + E.Message);
End;
end;

procedure TNeoAndroidCameraProvider.BindUseCases;
var
   LSelector     : JCameraSelector;
   LOwner        : JLifecycleOwner;
   LNeedAnalysis : Boolean;
   LGroupBuilder : JUseCaseGroup_Builder;
   LRecorder     : JRecorder;
   LRational     : JRational;
   LViewPort     : JViewPort;
   LDisplay      : JDisplay;
   LRotation     : Integer;
   LImgCapBuilder: JImageCapture_Builder;
   LRecBuilder   : JRecorder_Builder;
   LFitPrev      : TRectF;
   LW, LH        : Integer;
   LAnW, LAnH    : Integer;
begin
if not Assigned(FCameraProvider) then
   begin
   Log.d('NeoUI: BindUseCases failed - CameraProvider not ready');
   Exit;
   end;
try
   FCameraProvider.unbindAll;
   FOverlayInputConnected := False;
   if TNeoCameraProvider.IsFourThreeFamily(FAspect) then
      FPreview := TJPreview_Builder.JavaClass.init
         .setTargetAspectRatio(TJAspectRatio.JavaClass.RATIO_4_3)
         .build
   else
      FPreview := TJPreview_Builder.JavaClass.init
         .setTargetAspectRatio(TJAspectRatio.JavaClass.RATIO_16_9)
         .build;
   FPreview.setSurfaceProvider(FSurfaceProvider);
   
   LImgCapBuilder := TJImageCapture_Builder.JavaClass.init
      .setCaptureMode(TJImageCapture.JavaClass.CAPTURE_MODE_MAXIMIZE_QUALITY);
   
   TNeoCameraProvider.PhotoTargetSize(FAspect, FPhotoResolution, LW, LH);
   LImgCapBuilder.setTargetResolution(TJutil_Size.JavaClass.init(LW, LH));
   LImgCapBuilder.setTargetRotation(CaptureRotationToSurface(FTargetRotation));
   
   FImageCapture := LImgCapBuilder.build;

   { No modo overlay, o v�deo � gravado pelo MediaRecorder via TNeoSurfaceProcessor }
   { No modo normal, usa o VideoCapture use case do CameraX }
   If Not HasOverlay Then
      Begin
      LRecBuilder   := TJRecorder_Builder.JavaClass.init.setExecutor(FCameraExecutor);
      Case FVideoResolution Of
         TNeoVideoResolution.vrSD_480p:      LRecBuilder.setQualitySelector(TJQualitySelector.JavaClass.&from(TJQuality.JavaClass.SD));
         TNeoVideoResolution.vrHD_720p:      LRecBuilder.setQualitySelector(TJQualitySelector.JavaClass.&from(TJQuality.JavaClass.HD));
         TNeoVideoResolution.vrFullHD_1080p: LRecBuilder.setQualitySelector(TJQualitySelector.JavaClass.&from(TJQuality.JavaClass.FHD));
         TNeoVideoResolution.vrUHD_4K:       LRecBuilder.setQualitySelector(TJQualitySelector.JavaClass.&from(TJQuality.JavaClass.UHD));
         End;
      LRecorder     := LRecBuilder.build;
      FVideoCapture := TJVideoCapture.JavaClass.withOutput(LRecorder);
      End;

   LNeedAnalysis := Assigned(FOnFrame);
   if LNeedAnalysis then
      begin
      if TNeoCameraProvider.IsFourThreeFamily(FAspect) then
         begin
         if FAspect = TNeoCameraAspect.ca3x4 then
            begin
            LAnW := 480;
            LAnH := 640;
            end
         else
            begin
            LAnW := 640;
            LAnH := 480;
            end;
         end
      else if FAspect = TNeoCameraAspect.ca9x16 then
         begin
         LAnW := 360;
         LAnH := 640;
         end
      else
         begin
         LAnW := 640;
         LAnH := 360;
         end;
      FImageAnalysis := TJImageAnalysis_Builder.JavaClass.init
         .setBackpressureStrategy(TJImageAnalysis.JavaClass.STRATEGY_KEEP_ONLY_LATEST)
         .setTargetResolution(TJutil_Size.JavaClass.init(LAnW, LAnH))
         .build;
      FAnalyzer := TFrameAnalyzer.Create(Self);
      FImageAnalysis.setAnalyzer(FCameraExecutor, FAnalyzer);
      end
   else
      FImageAnalysis := Nil;
   if FFacing = TNeoCameraFacing.cfFront then
      LSelector := TJCameraSelector_Builder.JavaClass.init.requireLensFacing(TJCameraSelector.JavaClass.LENS_FACING_FRONT).build
   else
      LSelector := TJCameraSelector_Builder.JavaClass.init.requireLensFacing(TJCameraSelector.JavaClass.LENS_FACING_BACK).build;
   LOwner := TJProcessLifecycleOwner.JavaClass.get;
   TJLifecycleRegistry.Wrap((LOwner.getLifecycle as ILocalObject).GetObjectID).setCurrentState(TJLifecycle_State.JavaClass.RESUMED);
   LGroupBuilder := TJUseCaseGroup_Builder.JavaClass.init;
   case FAspect of
      TNeoCameraAspect.ca9x16: LRational := TJRational.JavaClass.init(9, 16);
      TNeoCameraAspect.ca4x3:  LRational := TJRational.JavaClass.init(4, 3);
      TNeoCameraAspect.ca3x4:  LRational := TJRational.JavaClass.init(3, 4);
   else
      LRational := TJRational.JavaClass.init(16, 9);
   end;
   LDisplay      := FTextureView.getDisplay;
   If Not Assigned(LDisplay) Then
      LDisplay := TAndroidHelper.Activity.getWindowManager.getDefaultDisplay;
   If Assigned(LDisplay) Then
      LRotation := LDisplay.getRotation
   Else
      LRotation := 0;
   LViewPort := TJViewPort_Builder.JavaClass.init(LRational, LRotation).setScaleType(TJViewPort.JavaClass.FILL_CENTER).build;
   LGroupBuilder.setViewPort(LViewPort);
   LGroupBuilder.addUseCase(FPreview as JUseCase);
   LGroupBuilder.addUseCase(FImageCapture as JUseCase);
   { VideoCapture s� entra no grupo quando overlay est� inativo }
   If Not HasOverlay And Assigned(FVideoCapture) Then
      LGroupBuilder.addUseCase(FVideoCapture as JUseCase);
   if LNeedAnalysis then
      LGroupBuilder.addUseCase(FImageAnalysis as JUseCase);
   FCamera := FCameraProvider.bindToLifecycle(LOwner, LSelector, LGroupBuilder.build);
   SetFlashMode(FFlashMode);
   ApplyDesiredZoom;
   if not HasOverlay then
      begin
      LFitPrev := FitPreviewRect(FLastRect, FAspect);
      If Assigned(FControl) And (FControl.PropScene <> Nil) Then
         Begin
         LFitPrev := SnapRectToDevicePixels(LFitPrev, FControl.PropScene.GetSceneScale);
         ApplyPreviewTransform(LFitPrev.Width * FControl.PropScene.GetSceneScale, LFitPrev.Height * FControl.PropScene.GetSceneScale);
         End;
      end;
   if Assigned(FContainer) then
      begin
      FContainer.setVisibility(TJView.JavaClass.VISIBLE);
      TNeoNativeLayerManager.BringBackgroundToFront(Pointer(FContainer));
      end;
   ConnectOverlayPreview;
   TNeoFrameManager.SyncNativeLayers;
except
   on E: Exception do
      Begin
      Log.d('NeoUI: Error in BindUseCases: ' + E.Message);
      If Assigned(FOnError) Then
         TThread.Queue(Nil, procedure Begin FOnError(E.Message); End);
      End;
   end;
end;


procedure TNeoAndroidCameraProvider.ConnectOverlayOutputToTexture;
var
   LManualOutput : TNeoManualSurfaceOutput;
   LSurf         : JSurface;
   LRot          : Integer;
   LPreviewIdx   : Integer;
   LCacheItem    : TNeoOutputCache;
begin
If Not Assigned(FTextureView) Then Exit;
If FTextureView.getSurfaceTexture = Nil Then Exit;
If Not Assigned(FSurfaceProcessor) Then Exit;
(FSurfaceProcessor As TNeoSurfaceProcessor).RemovePreviewOutputs;
LRot := GetOverlaySensorRotationDegrees;
If (FViewWidth <= 0) Or (FViewHeight <= 0) Then
   Begin
   FViewWidth  := FCamWidth;
   FViewHeight := FCamHeight;
   End;
If (FViewWidth <= 0) Or (FViewHeight <= 0) Then Exit;
FTextureView.getSurfaceTexture.setDefaultBufferSize(FViewWidth, FViewHeight);
LSurf         := TJSurface.JavaClass.init(FTextureView.getSurfaceTexture);
LManualOutput := TNeoManualSurfaceOutput.Create(
   LSurf,
   TJutil_Size.JavaClass.init(FViewWidth, FViewHeight),
   LRot);
FSurfaceProcessor.onOutputSurface(LManualOutput);
LPreviewIdx := (FSurfaceProcessor As TNeoSurfaceProcessor).FOutputCache.Count - 1;
If LPreviewIdx >= 0 Then
   Begin
   LCacheItem := (FSurfaceProcessor As TNeoSurfaceProcessor).FOutputCache[LPreviewIdx];
   LCacheItem.IsPreview := True;
   (FSurfaceProcessor As TNeoSurfaceProcessor).FOutputCache[LPreviewIdx] := LCacheItem;
   End;
If Assigned(FContainer) Then
   FContainer.invalidate;
end;

procedure TNeoAndroidCameraProvider.ConnectOverlayPreview;
begin
If Not HasOverlay Or Not Assigned(FTextureView) Then Exit;
If FTextureView.getSurfaceTexture = Nil Then
   Begin
   Log.d('NeoUI: ConnectOverlayPreview deferred - SurfaceTexture not ready');
   Exit;
   End;
If Not Assigned(FSurfaceProcessor) Then
   FSurfaceProcessor := TNeoSurfaceProcessor.Create(Self);
If Assigned(FSurfaceRequest) Then
   Begin
   FSurfaceProcessor.onInputSurface(FSurfaceRequest);
   FSurfaceRequest         := Nil;
   FOverlayInputConnected  := True;
   End;
ConnectOverlayOutputToTexture;
end;

procedure TNeoAndroidCameraProvider.ProvideSurface;
var
   LTex  : JSurfaceTexture;
   LSize : Jutil_Size;
   LSurf : JSurface;
begin
If Not Assigned(FSurfaceRequest) Or Not Assigned(FTextureView) Then Exit;
LTex := FTextureView.getSurfaceTexture;
If LTex = Nil Then Exit;
LSize := FSurfaceRequest.getResolution;
If Assigned(LSize) Then
   Begin
   FCamWidth := LSize.getWidth;
   FCamHeight := LSize.getHeight;
   LTex.setDefaultBufferSize(FCamWidth, FCamHeight);
   End;
LSurf := TJSurface.JavaClass.init(LTex);
FSurfaceConsumer := TSurfaceResultConsumer.Create;
FSurfaceRequest.provideSurface(LSurf, FCameraExecutor, FSurfaceConsumer);
FSurfaceRequest := Nil;
ApplyPreviewTransform(FTextureView.getWidth, FTextureView.getHeight);
end;

procedure TNeoAndroidCameraProvider.ApplyPreviewTransform(const aViewW, aViewH : Single);
var
   LMatrix    : JMatrix;
   LCenterX   : Single;
   LCenterY   : Single;
   LViewW     : Single;
   LViewH     : Single;
   LScaleX    : Single;
   LScaleY    : Single;
   LRotDeg    : Integer;
   LBufferW   : Single;
   LBufferH   : Single;
   LFitScale  : Single;

   function GetImageRotation(FLastRotation: Integer; LRotDeg: Integer; IsFrontCamera: Boolean): Integer;
   var
      DeviceDegrees: Integer;
   begin
   case FLastRotation of
      0: DeviceDegrees := 90;
      1: DeviceDegrees := 0;
      2: DeviceDegrees := 270;
      3: DeviceDegrees := 180;
      End;
   if not IsFrontCamera then
      Result := (LRotDeg - DeviceDegrees + 360) mod 360
   else
      begin
      Result := (LRotDeg + DeviceDegrees) mod 360;
      Result := (360 - Result) mod 360;
      end;
   end;

begin
if Not(Assigned(FCamera)) Or
  (FCamWidth  = 0)        Or
  (FCamHeight = 0)        Or
  (aViewW     = 0)        Or
  (aViewW     = 0)        Or
  not Assigned(FTextureView) then Exit;
LViewW   := aViewW;
LViewH   := aViewH;
LMatrix  := TJMatrix.JavaClass.init;
LCenterX := LViewW / 2;
LCenterY := LViewH / 2;
LRotDeg  := FCamera.getCameraInfo.getSensorRotationDegrees(FLastRotation);
LRotDeg  := GetImageRotation(FlastRotation, LRotDeg, FFacing  = TNeoCameraFacing.cfFront);
if (LRotDeg = 90) or (LRotDeg = 270) then
   begin
   LBufferW := FCamHeight;
   LBufferH := FCamWidth;
   end
else
   begin
   LBufferW := FCamWidth;
   LBufferH := FCamHeight;
   end;
LScaleX   := LViewW / FCamWidth;
LScaleY   := LViewH / FCamHeight;
LFitScale := Max(LViewW / LBufferW, LViewH / LBufferH);
LMatrix.postScale(1 / LScaleX, 1 / LScaleY, LCenterX, LCenterY);
LMatrix.postRotate(LRotDeg, LCenterX, LCenterY);
LMatrix.postScale(LFitScale, LFitScale, LCenterX, LCenterY);
FTextureView.setTransform(LMatrix);
end;

procedure TNeoAndroidCameraProvider.SyncCorners;
begin
TThread.Queue(Nil, procedure
   var
      LRadius   : Single;
      LDrawable : JGradientDrawable;
      LScale    : Single;
   begin
   if not Assigned(FContainer) or not Assigned(FControl) then Exit;
   try
      LRadius := FControl.PropCornerRadius;
      LScale  := Screen.Displays[0].Scale;
      if LRadius > 0 then
         begin
         LDrawable := TJGradientDrawable.JavaClass.init;
         LDrawable.setShape(TJGradientDrawable.JavaClass.RECTANGLE);
         LDrawable.setColor(TJColor.JavaClass.TRANSPARENT);
         LDrawable.setCornerRadius(LRadius * LScale);
         FContainer.setBackground(LDrawable);
         FContainer.setClipToOutline(True);
         end
      else
         begin
         FContainer.setBackground(nil);
         FContainer.setClipToOutline(False);
         end;
   except
      on E: Exception do
         Log.d('NeoUI: SyncCorners Error: ' + E.Message);
   end;
   end);
end;

procedure TNeoAndroidCameraProvider.AspectChanged;
begin
inherited;
if FIsActive and Assigned(FCameraProvider) then
   BindUseCases;
end;

procedure TNeoAndroidCameraProvider.UpdateBounds(const aRect : TRectF; const aScale : Single);
var
   LRotation : Integer;
   LDisplay  : JDisplay;
   LViewWidth, LViewHeight : Integer;
   LFit      : TRectF;
begin
FLastRect := aRect;
LFit := FitPreviewRect(aRect, FAspect);
If (aScale > 0) Then
   LFit := SnapRectToDevicePixels(LFit, aScale);
If Not Assigned(FContainer) Or Not Assigned(FControl) Then Exit;
LDisplay := FContainer.getDisplay;
If Not Assigned(LDisplay) Then
   LDisplay := TAndroidHelper.Activity.getWindowManager.getDefaultDisplay;
If Assigned(LDisplay) Then
   LRotation := LDisplay.getRotation
Else
   LRotation := 0;
If (FLastRotation <> -1) And (FLastRotation <> LRotation) Then
   Begin
   FLastRotation := LRotation;
   If FIsActive And Assigned(FCameraProvider) Then
      BindUseCases;
   If Assigned(FSurfaceProcessor) Then
      (FSurfaceProcessor As TNeoSurfaceProcessor).MarkAllTransformsDirty;
   End
Else If FLastRotation = -1 Then
   FLastRotation := LRotation;

{ Dimensões físicas do preview fit (não do widget inteiro).
  Após SnapRectToDevicePixels, Width/Height × scale são inteiros. }
LViewWidth  := Trunc(LFit.Width  * aScale + 0.5);
LViewHeight := Trunc(LFit.Height * aScale + 0.5);
If LViewWidth  < 1 Then LViewWidth  := 1;
If LViewHeight < 1 Then LViewHeight := 1;

If (FViewWidth <> LViewWidth) Or (FViewHeight <> LViewHeight) Then
   Begin
   FViewWidth  := LViewWidth;
   FViewHeight := LViewHeight;
   If Assigned(FSurfaceProcessor) Then
      (FSurfaceProcessor As TNeoSurfaceProcessor).MarkAllTransformsDirty;
   End;

TThread.Queue(Nil, procedure
   var
      LParams : JViewGroup_LayoutParams;
      LScale  : Single;
      LFitQ   : TRectF;
      LX, LY, LW, LH : Integer;
   Begin
   Try
      LScale := FControl.PropScene.GetSceneScale;
      LFitQ  := FitPreviewRect(FLastRect, FAspect);
      If LScale > 0 Then
         LFitQ := SnapRectToDevicePixels(LFitQ, LScale);
      { Inteiros exatos após o snap — mesmos pixels do PreviewRectLocal }
      LX := Round(LFitQ.Left   * LScale);
      LY := Round(LFitQ.Top    * LScale);
      LW := Round(LFitQ.Width  * LScale);
      LH := Round(LFitQ.Height * LScale);
      If LW < 1 Then LW := 1;
      If LH < 1 Then LH := 1;
      FContainer.setX(LX);
      FContainer.setY(LY);
      LParams := FContainer.getLayoutParams;
      If Assigned(LParams) Then
         Begin
         LParams.width  := LW;
         LParams.height := LH;
         FContainer.setLayoutParams(LParams);
         End;

      FTextureView.setX(0);
      FTextureView.setY(0);
      LParams := FTextureView.getLayoutParams;
      If Assigned(LParams) Then
         Begin
         LParams.width  := LW;
         LParams.height := LH;
         FTextureView.setLayoutParams(LParams);
         End;

      FContainer.setVisibility(TJView.JavaClass.VISIBLE);
      { Só garante attachment — não BringToFront. UpdateBounds durante MorphTo
        roubava o z-order e cobria o mapa em PIP. Z-order fica com
        BringNativeToFront / SendNativeToBack / SyncNativeLayers. }
      TNeoNativeLayerManager.EnsureBackgroundAttachment(Pointer(FContainer));
      FContainer.invalidate;
      SyncCorners;
   Except
      End;
   End);
if not HasOverlay then
   ApplyPreviewTransform(LFit.Width * aScale, LFit.Height * aScale)
else
   FTextureView.setTransform(TJMatrix.JavaClass.init);
end;

procedure TNeoAndroidCameraProvider.SetActive(const aValue : Boolean);
begin
FIsActive := aValue;
If FIsActive And Assigned(FCameraProvider) Then
   Begin
   BindUseCases;
   If Assigned(FControl) And (FControl.PropScene <> Nil) Then
      UpdateBounds(FControl.AbsoluteRect, FControl.PropScene.GetSceneScale);
   End
Else If Not FIsActive Then
   Begin
   { Encerra gravação overlay residual antes do unbind (evita surface morta no GL). }
   If Assigned(FMediaRecorder) Then
      Begin
      If Assigned(FSurfaceProcessor) Then
         (FSurfaceProcessor As TNeoSurfaceProcessor).RemoveNonPreviewOutputs;
      Try FMediaRecorder.stop; Except End;
      Try FMediaRecorder.release; Except End;
      FMediaRecorder := Nil;
      End;
   If Assigned(FCameraProvider) Then
      FCameraProvider.unbindAll;
   { Espelha o iOS (setHidden): sem isso o TextureView fica no background nativo
     e o buraco do preview continua “vazando” atrás do frame de cima (ex.: AddMarker). }
   If Assigned(FContainer) Then
      TThread.Queue(Nil,
         procedure
         begin
         Try
            FContainer.setVisibility(TJView.JavaClass.GONE);
            TNeoNativeLayerManager.SendBackgroundToBack(Pointer(FContainer));
            TNeoFrameManager.SyncNativeLayers;
         Except
            End;
         end);
   If Assigned(FControl) Then
      FControl.InvalidateControl;
   End;
end;

function TNeoAndroidCameraProvider.GetActive : Boolean;
begin
Result := FIsActive;
end;

procedure TNeoAndroidCameraProvider.SetTorch(const aValue : Boolean);
begin
If Assigned(FCamera) Then
   FCamera.getCameraControl.enableTorch(aValue);
end;

function TNeoAndroidCameraProvider.GetTorch : Boolean;
begin
Result := False;
If Assigned(FCamera) Then
   Result := (FCamera.getCameraInfo.getTorchState.getValue as JInteger).intValue = 1;
end;

procedure TNeoAndroidCameraProvider.SetFlashMode(const aValue : TNeoFlashMode);
begin
FFlashMode := aValue;
If Assigned(FImageCapture) Then
   Case FFlashMode Of
      TNeoFlashMode.fmAuto: FImageCapture.setFlashMode(TJImageCapture.JavaClass.FLASH_MODE_AUTO);
      TNeoFlashMode.fmOn:   FImageCapture.setFlashMode(TJImageCapture.JavaClass.FLASH_MODE_ON);
      TNeoFlashMode.fmOff:  FImageCapture.setFlashMode(TJImageCapture.JavaClass.FLASH_MODE_OFF);
      End;
end;

function TNeoAndroidCameraProvider.GetFlashMode : TNeoFlashMode;
begin
Result := FFlashMode;
end;

procedure TNeoAndroidCameraProvider.SetFacing(const aValue : TNeoCameraFacing);
begin
If FFacing = aValue Then Exit;
FFacing := aValue;
If FIsActive And Assigned(FCameraProvider) Then
   BindUseCases;
end;

function TNeoAndroidCameraProvider.GetFacing : TNeoCameraFacing;
begin
Result := FFacing;
end;

procedure TNeoAndroidCameraProvider.SetTargetRotation(const aValue : TNeoCaptureRotation);
begin
inherited SetTargetRotation(aValue);
ApplyImageCaptureTargetRotation;
end;

procedure TNeoAndroidCameraProvider.ApplyDesiredZoom;
var
   LVal  : JObject;
   LZoom : JZoomState;
   LMin, LMax, LRatio : Single;
begin
If Not Assigned(FCamera) Then
   Exit;
LRatio := FDesiredZoomRatio;
If LRatio <= 0 Then
   LRatio := 1.0;
Try
   LVal := FCamera.getCameraInfo.getZoomState.getValue;
   If Assigned(LVal) Then
      Begin
      LZoom := TJZoomState.Wrap(LVal);
      LMin  := LZoom.getMinZoomRatio;
      LMax  := LZoom.getMaxZoomRatio;
      If LMax < LMin Then
         LMax := LMin;
      LRatio := EnsureRange(LRatio, LMin, LMax);
      End;
   FDesiredZoomRatio := LRatio;
   FCamera.getCameraControl.setZoomRatio(LRatio);
Except
   On E: Exception Do
      Log.d('NeoUI: ApplyDesiredZoom failed: ' + E.Message);
   End;
end;

procedure TNeoAndroidCameraProvider.SetZoomRatio(const aValue : Single);
begin
If aValue > 0 Then
   FDesiredZoomRatio := aValue
Else
   FDesiredZoomRatio := 1.0;
ApplyDesiredZoom;
end;

function TNeoAndroidCameraProvider.GetZoomRatio : Single;
var
   LVal : JObject;
begin
Result := FDesiredZoomRatio;
if Assigned(FCamera) then
   begin
   try
      LVal := FCamera.getCameraInfo.getZoomState.getValue;
      if Assigned(LVal) then
         Result := TJZoomState.Wrap(LVal).getZoomRatio;
   except
      on E: Exception do
         Log.d('NeoUI: Error getting ZoomRatio: ' + E.Message);
      end;
   end;
end;

function TNeoAndroidCameraProvider.GetNativeView : IInterface;
begin
Result := FTextureView as IInterface;
end;

procedure TNeoAndroidCameraProvider.FocusAt(const aX, aY : Single);
var
   LFactory : JSurfaceOrientedMeteringPointFactory;
   LPoint   : JMeteringPoint;
   LAction  : JFocusMeteringAction;
   LScale   : Single;
   LFuture  : JListenableFuture;
begin
if (FCamera = nil) or (FTextureView = nil) or (FControl = nil) then Exit;
try
   LScale := 1.0;
   if FControl.PropScene <> nil then
      LScale := FControl.PropScene.GetSceneScale;
   { 1. Cria a f�brica de pontos baseada no tamanho atual da View }
   LFactory := TJSurfaceOrientedMeteringPointFactory.JavaClass.init(FTextureView.getWidth, FTextureView.getHeight);
   { 2. Cria o ponto de medi��o (convertendo de l�gico para f�sico) }
   LPoint := LFactory.createPoint(aX * LScale, aY * LScale);
   { 3. Constr�i a a��o de foco + exposi��o }
   LAction := TJFocusMeteringAction_Builder.JavaClass.init(LPoint, TJFocusMeteringAction.JavaClass.FLAG_AF or TJFocusMeteringAction.JavaClass.FLAG_AE).build;
   { 4. Executa o foco e opcionalmente captura o resultado }
   LFuture := FCamera.getCameraControl.startFocusAndMetering(LAction);
   If Assigned(FFocusResultCallback) Then
      LFuture.addListener(TFocusResultRunnable.Create(LFuture, FFocusResultCallback), FCameraExecutor);
except
   on E: Exception do
      Log.d('NeoUI: Error focusing camera: ' + E.Message);
   end;
end;

procedure TNeoAndroidCameraProvider.TakePhoto(const aOnResult : TProc<TBitmap>);
var
   LFile     : JFile;
   LOpts     : JImageCapture_OutputFileOptions;
   LCallback : TPhotoSavedCallback;
   LPath     : String;
   LSnapshot : TNeoSubtitleElements;
begin
   LCallback := nil;
If Not Assigned(FImageCapture) Then
   Begin
   If Assigned(aOnResult) Then
      TThread.Queue(Nil, procedure Begin aOnResult(Nil); End);
   Exit;
   End;
try
   { Garante zoom no request de captura (rebind/overlay refresh pode ter resetado a sessão). }
   ApplyDesiredZoom;
   ApplyImageCaptureTargetRotation;
   if FMainExecutor = nil then
      FMainExecutor := TAndroidHelper.Context.getMainExecutor;
   TMonitor.Enter(FSubtitleGate);
   try
      LSnapshot := Copy(FSubtitleElements);
   finally
      TMonitor.Exit(FSubtitleGate);
   end;
   LFile     := NewCachePhotoFile;
   LPath     := JStringToString(LFile.getAbsolutePath);
   LCallback := TPhotoSavedCallback.Create(Self, LPath, LSnapshot, aOnResult);
   FPendingPhotoCallbacks.Add(LCallback);
   FPhotoCallback := LCallback;
   LOpts := TJImageCapture_OutputFileOptions_Builder.JavaClass.init(LFile).build;
   FImageCapture.takePicture(LOpts, FMainExecutor, LCallback);
except
   on E: Exception do
      begin
      Log.d('NeoUI: TakePhoto failed: ' + E.Message);
      if LCallback <> nil then
         ReleasePhotoCallback(LCallback);
      if Assigned(aOnResult) then
         TThread.Queue(Nil, procedure Begin aOnResult(Nil); End);
      end;
end;
end;

procedure TNeoAndroidCameraProvider.PlayShutterSound;
begin
if FShutterSound = nil then
   FShutterSound := TJMediaActionSound.JavaClass.init;
FShutterSound.play(TJMediaActionSound.JavaClass.SHUTTER_CLICK);
end;

procedure TNeoAndroidCameraProvider.SetWhiteBalance(const aValue : TNeoWhiteBalance);
begin
{ TODO: Implementar JNI para CameraX White Balance }
end;

function TNeoAndroidCameraProvider.GetWhiteBalance : TNeoWhiteBalance;
begin
Result := TNeoWhiteBalance.wbAuto;
end;

procedure TNeoAndroidCameraProvider.SetExposureCompensation(const aValue : Single);
begin
if Assigned(FCamera) then
   FCamera.getCameraControl.setExposureCompensationIndex(Round(aValue));
end;

function TNeoAndroidCameraProvider.GetExposureRange : TNeoExposureRange;
var
   LState : JExposureState;
   LObj   : JObject;
begin
Result.Min := 0;
Result.Max := 0;
Result.Current := 0;
if Assigned(FCamera) then
   begin
   try
      LState := FCamera.getCameraInfo.getExposureState;
      if Assigned(LState) then
         begin
         Result.Min := TJInteger.Wrap(LState.getExposureCompensationRange.getLower).intValue;
         Result.Max := TJInteger.Wrap(LState.getExposureCompensationRange.getUpper).intValue;
         Result.Current := LState.getExposureCompensationIndex;
         end;
   except
      on E: Exception do
         Log.d('NeoUI: Error getting ExposureRange: ' + E.Message);
      end;
   end;
end;

function TNeoAndroidCameraProvider.GetIsRecording : Boolean;
Begin
Result := Assigned(FActiveRecording) Or Assigned(FMediaRecorder);
End;

procedure TNeoAndroidCameraProvider.SetOnFocusResult(const aEvent : TProc<Boolean>);
Begin
FFocusResultCallback := aEvent;
End;

procedure TNeoAndroidCameraProvider.SetOnError(const aEvent : TProc<String>);
Begin
FOnError := aEvent;
End;

{ INeoNativeZOrderControl }

Procedure TNeoAndroidCameraProvider.BringNativeToFront;
Begin
If Not Assigned(FContainer) Then Exit;
TThread.Queue(Nil, procedure
   Begin
   Try
      TNeoNativeLayerManager.BringBackgroundToFront(Pointer(FContainer));
      FContainer.invalidate;
   Except
      End;
   End);
End;

Procedure TNeoAndroidCameraProvider.SendNativeToBack;
Begin
If Not Assigned(FContainer) Then Exit;
TThread.Queue(Nil, procedure
   Begin
   Try
      TNeoNativeLayerManager.SendBackgroundToBack(Pointer(FContainer));
   Except
      End;
   End);
End;
procedure TNeoAndroidCameraProvider.LowMemory;
begin
{ Opcional: Limpeza de mem�ria se necess�rio }
end;

procedure TNeoAndroidCameraProvider.Pause;
begin
FWasActiveBeforePause := FIsActive;
If FIsActive Then
   SetActive(False);
end;

procedure TNeoAndroidCameraProvider.Resume;
begin
If FWasActiveBeforePause Then
   SetActive(True);
end;

procedure TNeoAndroidCameraProvider.SetRecordAudio(const aValue: Boolean);
begin
if FRecordAudio <> aValue then
   begin
   FRecordAudio := aValue;
   if FIsActive then BindUseCases;
   end;
end;

procedure TNeoAndroidCameraProvider.SetPhotoResolution(const aValue: TNeoPhotoResolution);
begin
if FPhotoResolution <> aValue then
   begin
   FPhotoResolution := aValue;
   if FIsActive then BindUseCases;
   end;
end;

procedure TNeoAndroidCameraProvider.SetVideoResolution(const aValue: TNeoVideoResolution);
begin
if FVideoResolution <> aValue then
   begin
   FVideoResolution := aValue;
   if FIsActive then BindUseCases;
   end;
end;

procedure TNeoAndroidCameraProvider.StartVideoRecording(const aFilePath: String; aOnResult: TProc<String, Boolean>);
const
   { Constantes do MediaRecorder para modo Surface }
   MR_VIDEO_SOURCE_SURFACE = 2;
   MR_OUTPUT_FORMAT_MPEG4  = 2;
   MR_VIDEO_ENCODER_H264   = 2;
   MR_AUDIO_SOURCE_MIC     = 1;
   MR_AUDIO_ENCODER_AAC    = 3;
var
   LVW, LVH, LSwap : Integer;
begin
FOnVideoSaved   := aOnResult;
FOverlayVideoPath := aFilePath;

If HasOverlay Then
   Begin
   { Modo Overlay: MediaRecorder consome a surface do TNeoSurfaceProcessor }
   Try
      { 1. Dimensões a partir de FVideoResolution; NeoRoute é portrait-locked —
        com TargetRotation 0/180 grava em retrato (H>W), como a Fake/Windows. }
      Case FVideoResolution Of
         TNeoVideoResolution.vrSD_480p:      Begin LVW :=  854; LVH :=  480; End;
         TNeoVideoResolution.vrHD_720p:      Begin LVW := 1280; LVH :=  720; End;
         TNeoVideoResolution.vrUHD_4K:       Begin LVW := 3840; LVH := 2160; End;
         Else            Begin LVW := 1920; LVH := 1080; End; { TNeoVideoResolution.vrFullHD_1080p e TNeoVideoResolution.vrMax }
         End;
      If not (FTargetRotation In [TNeoCaptureRotation.crRotation90, TNeoCaptureRotation.crRotation270]) Then
         Begin
         LSwap := LVW;
         LVW := LVH;
         LVH := LSwap;
         End;
      { 2. Configura e prepara o MediaRecorder
        Ordem obrigatória da API:
        setAudioSource (se houver) → setVideoSource → setOutputFormat →
        setAudioEncoder → setVideoEncoder → size/rate/bitrate → setOutputFile → prepare }
      FMediaRecorder := TJMediaRecorder_Surface.JavaClass.init;
      If FRecordAudio Then
         FMediaRecorder.setAudioSource(MR_AUDIO_SOURCE_MIC);
      FMediaRecorder.setVideoSource(MR_VIDEO_SOURCE_SURFACE);
      FMediaRecorder.setOutputFormat(MR_OUTPUT_FORMAT_MPEG4);
      If FRecordAudio Then
         FMediaRecorder.setAudioEncoder(MR_AUDIO_ENCODER_AAC);
      FMediaRecorder.setVideoEncoder(MR_VIDEO_ENCODER_H264);
      FMediaRecorder.setVideoSize(LVW, LVH);
      FMediaRecorder.setVideoFrameRate(30);
      FMediaRecorder.setVideoEncodingBitRate(5 * 1000 * 1000); { 5 Mbps }
      FMediaRecorder.setOutputFile(StringToJString(aFilePath));
      FMediaRecorder.prepare;
      { 3. Conecta a surface do MediaRecorder ao TNeoSurfaceProcessor como output adicional }
      If Assigned(FSurfaceProcessor) Then
         Begin
         { Preview continua com GetOverlaySensorRotationDegrees (Display).
           Recorder usa TargetRotation — cada output tem CachedRot próprio. }
         FSurfaceProcessor.onOutputSurface(
            TNeoManualSurfaceOutput.Create(
               FMediaRecorder.getSurface,
               TJutil_Size.JavaClass.init(LVW, LVH),
               GetCaptureSensorRotationDegrees));
         End;
      { 4. Inicia grava��o }
      FMediaRecorder.start;
   Except
      On E : Exception Do
         Begin
         Log.d('NeoUI: Error starting overlay video recording: ' + E.Message);
         If Assigned(FSurfaceProcessor) Then
            (FSurfaceProcessor As TNeoSurfaceProcessor).RemoveNonPreviewOutputs;
         If Assigned(FMediaRecorder) Then
            Begin
            Try FMediaRecorder.release; Except End;
            FMediaRecorder := Nil;
            End;
         If Assigned(aOnResult) Then
            TThread.Queue(Nil, procedure Begin aOnResult(aFilePath, False); End);
         End;
      End;
   End
Else
   Begin
   { Modo Normal: usa VideoCapture use case do CameraX }
   Try
      Var LFile    := TJFile.JavaClass.init(StringToJString(aFilePath));
      Var LOptions := TJvideo_OutputFileOptions_Builder.JavaClass.init(LFile).build;
      Var LRecorder := FVideoCapture.getOutput as JRecorder;
      Var LPending := LRecorder.prepareRecording(TAndroidHelper.Context, LOptions);
      If FRecordAudio Then
         LPending := LPending.withAudioEnabled;
      FActiveRecording := LPending.start(FCameraExecutor, TSurfaceResultConsumer.Create);
   Except
      On E : Exception Do
         Begin
         Log.d('NeoUI: Error starting video recording: ' + E.Message);
         If Assigned(aOnResult) Then
            TThread.Queue(Nil, procedure Begin aOnResult(aFilePath, False); End);
         End;
      End;
   End;
end;

procedure TNeoAndroidCameraProvider.SetSubtitleElements(const aElements: TNeoSubtitleElements);
var
   LWasOverlay : Boolean;
   LNowOverlay : Boolean;
   LNeedRebind : Boolean;
begin
   { Rebind só quando o modo overlay (pipeline de vídeo) muda de fato.
     RefreshOverlay (clear+add) não pode resetar a sessão — isso zera o zoom. }
   TMonitor.Enter(FSubtitleGate);
   try
      LWasOverlay := Length(FSubtitleElements) > 0;
      LNowOverlay := Length(aElements) > 0;
      LNeedRebind := FIsActive and (LWasOverlay <> LNowOverlay);
      FSubtitleElements := Copy(aElements);
      FBurnDestCacheValid := False;
   finally
      TMonitor.Exit(FSubtitleGate);
   end;
   if LNeedRebind then
      TThread.Queue(Nil, procedure Begin BindUseCases; End);
end;

procedure TNeoAndroidCameraProvider.DrawNativeOverlay(const aCanvas: ISkCanvas; const aWidth, aHeight: Single; const aRotation : Integer);
begin
   TMonitor.Enter(FSubtitleGate);
   try
      DrawNativeOverlayElements(aCanvas, aWidth, aHeight, FSubtitleElements, aRotation);
   finally
      TMonitor.Exit(FSubtitleGate);
   end;
end;

procedure TNeoAndroidCameraProvider.DrawNativeOverlayElements(const aCanvas: ISkCanvas; const aWidth, aHeight: Single;
   const aElements : TNeoSubtitleElements; const aRotation : Integer);
var
   i         : Integer;
   LElement  : TNeoSubtitleElement;
   LRect     : TRectF;
begin
   if Length(aElements) = 0 then Exit;

   { Caminho quente: 1 bitmap pré-composto full-frame. }
   if (Length(aElements) = 1) and aElements[0].StretchToFrame and (aElements[0].SkImage <> nil) then
      begin
      if (not FBurnDestCacheValid) or (FBurnDestCacheW <> aWidth) or (FBurnDestCacheH <> aHeight) then
         begin
         FBurnDestCache := RectF(0, 0, aWidth, aHeight);
         FBurnDestCacheW := aWidth;
         FBurnDestCacheH := aHeight;
         FBurnDestCacheValid := True;
         end;
      FSubtitlePaint.AlphaF := EnsureRange(aElements[0].Opacity, 0, 1);
      aCanvas.DrawImageRect(aElements[0].SkImage, FBurnDestCache, FSubtitleSampling, FSubtitlePaint);
      Exit;
      end;

   for i := 0 to High(aElements) do
      begin
      LElement := aElements[i];
      if LElement.ElementType <> TNeoSubtitleElementType.setGroupBitmap then
         Continue;
      if LElement.SkImage = nil then
         Continue;

      LRect := TNeoCameraProvider.LayoutBurnOverlayRect(aWidth, aHeight, LElement);
      if (LRect.Width <= 0) or (LRect.Height <= 0) then
         Continue;

      FSubtitlePaint.AlphaF := EnsureRange(LElement.Opacity, 0, 1);
      aCanvas.DrawImageRect(LElement.SkImage, LRect, FSubtitleSampling, FSubtitlePaint);
      end;
end;

function TNeoAndroidCameraProvider.SkiaSurfaceToBitmap(aSurface : ISkSurface; aW, aH : Integer) : TBitmap;
var
   LImg : ISkImage;
begin
   Result := nil;
   if aSurface = nil then
      Exit;
   LImg := aSurface.MakeImageSnapshot;
   if LImg = nil then
      Exit;
   Result := TBitmap.Create(aW, aH);
   { ReadPixels direto inverte Y no FMX; SkiaDraw preserva orientação correta. }
   Result.SkiaDraw(
      procedure(const aCanvas : ISkCanvas)
      begin
         aCanvas.DrawImage(LImg, 0, 0, TSkSamplingOptions.Create(TSkFilterMode.Linear, TSkMipmapMode.None));
      end,
      True);
end;

function TNeoAndroidCameraProvider.NewCachePhotoFile : JFile;
var
   LName : String;
begin
   LName := TGUID.NewGuid.ToString;
   LName := StringReplace(LName, '{', '', [rfReplaceAll]);
   LName := StringReplace(LName, '}', '', [rfReplaceAll]);
   LName := StringReplace(LName, '-', '', [rfReplaceAll]);
   Result := TJFile.JavaClass.init(TAndroidHelper.Context.getCacheDir,
      StringToJString('neo_photo_' + LName + '.jpg'));
end;

procedure TNeoAndroidCameraProvider.ReleasePhotoCallback(aCallback : TPhotoSavedCallback);
begin
   if (FPendingPhotoCallbacks <> nil) and (aCallback <> nil) then
      FPendingPhotoCallbacks.Remove(aCallback);
end;

procedure TNeoAndroidCameraProvider.NormalizeCaptureBitmap(const aBitmap : TBitmap);
var
   LWantLandscape : Boolean;
begin
if (aBitmap = nil) or (aBitmap.Width <= 0) or (aBitmap.Height <= 0) then
   Exit;
LWantLandscape := FTargetRotation in [TNeoCaptureRotation.crRotation90, TNeoCaptureRotation.crRotation270];
if LWantLandscape then
   begin
   if aBitmap.Height > aBitmap.Width then
      aBitmap.Rotate(90);
   end
else if aBitmap.Width > aBitmap.Height then
   aBitmap.Rotate(90);
end;

function TNeoAndroidCameraProvider.BuildPhotoBitmapFromPath(const aPath : String;
   const aOverlay : TNeoSubtitleElements) : TBitmap;
var
   LSkImg  : ISkImage;
   LSkSurf : ISkSurface;
   LInfo   : TSkImageInfo;
   LW, LH  : Integer;
   LMem    : TMemoryStream;
begin
   Result := nil;
   if aPath = '' then
      Exit;
   try
      { CreateFromFile no Android costuma aplicar EXIF; depois normaliza vs TargetRotation. }
      Result := TBitmap.CreateFromFile(aPath);
      if Result = nil then
         Exit;
      NormalizeCaptureBitmap(Result);
      if Length(aOverlay) = 0 then
         Exit;

      LMem := TMemoryStream.Create;
      try
         Result.SaveToStream(LMem);
         LMem.Position := 0;
         LSkImg := TSkImage.MakeFromEncodedStream(LMem);
      finally
         LMem.Free;
      end;
      FreeAndNil(Result);
      if LSkImg = nil then
         begin
         Result := TBitmap.CreateFromFile(aPath);
         NormalizeCaptureBitmap(Result);
         Exit;
         end;

      LW := LSkImg.Width;
      LH := LSkImg.Height;
      LInfo := TSkImageInfo.Create(LW, LH, TSkColorType.BGRA8888, TSkAlphaType.Premul);
      LSkSurf := TSkSurface.MakeRaster(LInfo);
      if LSkSurf = nil then
         begin
         Result := TBitmap.CreateFromFile(aPath);
         NormalizeCaptureBitmap(Result);
         Exit;
         end;
      LSkSurf.Canvas.DrawImage(LSkImg, 0, 0, TSkSamplingOptions.Create(TSkFilterMode.Linear, TSkMipmapMode.None));
      { Overlay já vem pré-composto/rotacionado via PushBurnOverlays (OverlayBurnRotation).
        Passa graus efetivos para o caminho de elementos individuais (fallback). }
      case FTargetRotation of
         TNeoCaptureRotation.crRotation90:  DrawNativeOverlayElements(LSkSurf.Canvas, LW, LH, aOverlay, 90);
         TNeoCaptureRotation.crRotation180: DrawNativeOverlayElements(LSkSurf.Canvas, LW, LH, aOverlay, 180);
         TNeoCaptureRotation.crRotation270: DrawNativeOverlayElements(LSkSurf.Canvas, LW, LH, aOverlay, 270);
      else
         DrawNativeOverlayElements(LSkSurf.Canvas, LW, LH, aOverlay, 0);
      end;
      LSkSurf.Flush;
      Result := SkiaSurfaceToBitmap(LSkSurf, LW, LH);
      if Result = nil then
         begin
         Result := TBitmap.CreateFromFile(aPath);
         NormalizeCaptureBitmap(Result);
         end;
   except
      FreeAndNil(Result);
   end;
end;

procedure TNeoAndroidCameraProvider.StopVideoRecording;
var
   LPath : String;
begin
If Assigned(FMediaRecorder) Then
   Begin
   { Modo Overlay: tira o output do MediaRecorder do GL ANTES do release. }
   If Assigned(FSurfaceProcessor) Then
      (FSurfaceProcessor As TNeoSurfaceProcessor).RemoveNonPreviewOutputs;
   Try
      FMediaRecorder.stop;
   Except
      End;
   Try
      FMediaRecorder.release;
   Except
      End;
   FMediaRecorder := Nil;
   LPath := FOverlayVideoPath;
   If LPath <> '' Then
      TNeoMediaPaths.ExtractVideoThumbnail(LPath, TNeoMediaPaths.VideoThumbPath(LPath));
   If Assigned(FOnVideoSaved) Then
      TThread.Queue(Nil, procedure Begin FOnVideoSaved(FOverlayVideoPath, True); End);
   End
Else If Assigned(FActiveRecording) Then
   Begin
   { Modo Normal: para o CameraX recording }
   FActiveRecording.stop;
   FActiveRecording := Nil;
   LPath := FOverlayVideoPath;
   If LPath <> '' Then
      TNeoMediaPaths.ExtractVideoThumbnail(LPath, TNeoMediaPaths.VideoThumbPath(LPath));
   If Assigned(FOnVideoSaved) Then
      TThread.Queue(Nil, procedure Begin FOnVideoSaved(FOverlayVideoPath, True); End);
   End;
end;

end.
