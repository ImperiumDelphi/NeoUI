unit NeoUI.Overlay.Android;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Skia,
  System.Generics.Collections,
  Androidapi.JNIBridge,
  Androidapi.JNI,
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.JavaTypes,
  Androidapi.Egl,
  Androidapi.EglPlatform,
  Androidapi.Gles2,
  Androidapi.NativeWindow,
  Androidapi.Helpers,
  Androidapi.JNI.App,
  Androidapi.JNI.Os,
  Androidapi.JNI.Widget,
  FMX.Types,
  FMX.Forms,
  FMX.Controls,
  FMX.Platform.Android,
  FMX.Skia,
  System.Diagnostics,
  NeoUI.CoreControl;

type

  TNeoNativeOverlay = class(TJavaLocal, JTextureView_SurfaceTextureListener)
  private
     FTextureView    : JTextureView;
     FSurfaceTexture : JSurfaceTexture;
     FWidth          : Integer;
     FHeight         : Integer;
     FScale          : Single;
     FEGLDisplay     : EGLDisplay;
     FEGLContext     : EGLContext;
     FEGLSurface     : EGLSurface;
     FEGLConfig      : EGLConfig;
     FNativeWindow   : PANativeWindow;
     FGrContext      : IGrDirectContext;
     FSkSurface      : ISkSurface;
     FOnDraw         : TProc<ISkCanvas>;
     FForm           : TObject;
     FIsVisible      : Boolean;
     FTouchListener  : ILocalObject;
     FLastRenderTick : Int64;
     Procedure InitEGL;
     Procedure TerminateEGL;
     Procedure InitSkia;
     Procedure TerminateSkia;
     Procedure UpdateSurface;
     Procedure InitView;
  public
     Constructor Create(aForm: TObject; const aOnDraw : TProc<ISkCanvas>);
     Destructor  Destroy; Override;
     Procedure Render;
     Procedure SetVisible(const aValue : Boolean);
     Procedure onSurfaceTextureAvailable  (surface: JSurfaceTexture; width, height: Integer); cdecl;
     Function  onSurfaceTextureDestroyed  (surface: JSurfaceTexture): Boolean; cdecl;
     Procedure onSurfaceTextureSizeChanged(surface: JSurfaceTexture; width, height: Integer); cdecl;
     Procedure onSurfaceTextureUpdated    (surface: JSurfaceTexture); cdecl;
     Function  DoTouch(v: JView; event: JMotionEvent): Boolean;
     Property  GrContext : IGrDirectContext Read FGrContext;
  end;

  TNeoOverlayTouchListener = class(TJavaLocal, JView_OnTouchListener)
  private
     [Weak] FOverlay: TNeoNativeOverlay;
  public
     constructor Create(aOverlay: TNeoNativeOverlay);
     function onTouch(v: JView; event: JMotionEvent): Boolean; cdecl;
  end;

function ANativeWindow_fromSurface(Env: PJNIEnv; Surface: JNIObject): PANativeWindow; cdecl; external AndroidLib name 'ANativeWindow_fromSurface';

implementation

uses
  Androidapi.Log,
  NeoUI.Interfaces,
  NeoUI.TouchManager,
  NeoUI.NativeLayer;

{ TNeoNativeOverlay }

Constructor TNeoNativeOverlay.Create(aForm: TObject; const aOnDraw : TProc<ISkCanvas>);
Begin
Inherited Create;
FForm   := aForm;
FOnDraw := aOnDraw;
FScale  := Screen.Displays[0].Scale;
TThread.Queue(Nil,
   Procedure
   Begin
   InitView;
   End);
End;

Destructor TNeoNativeOverlay.Destroy;
Begin
TerminateSkia;
TerminateEGL;
Inherited;
End;

Procedure TNeoNativeOverlay.InitView;
Var
   LDecorView : JViewGroup;
   LParams    : JViewGroup_MarginLayoutParams;
Begin
FTextureView := TJTextureView.JavaClass.init(TAndroidHelper.Activity);
{ O Listener de superfície continua sendo a própria classe (estável) }
FTextureView.setSurfaceTextureListener(Self);
{ O Listener de toque é separado para evitar conflito de JNI Multi-Interface }
FTouchListener := TNeoOverlayTouchListener.Create(Self);
FTextureView.setOnTouchListener(JView_OnTouchListener(FTouchListener));
FTextureView.setOpaque    (False);
FTextureView.setAlpha     (1.0);
FTextureView.setFocusable (False);
FTextureView.setFocusableInTouchMode(False);
FTextureView.setClickable (True);
FTextureView.setEnabled   (True);
LParams := TJViewGroup_MarginLayoutParams.JavaClass.init(TJViewGroup_MarginLayoutParams.JavaClass.MATCH_PARENT, TJViewGroup_MarginLayoutParams.JavaClass.MATCH_PARENT);
LParams.setMargins(0, 0, 0, 0);
TNeoNativeLayerManager.RegisterOverlayView(Pointer(FTextureView));
End;

Procedure TNeoNativeOverlay.SetVisible(const aValue : Boolean);
Begin
FIsVisible := aValue;
If FTextureView <> Nil Then
   Begin
   If aValue Then
      FTextureView.setVisibility(TJView.JavaClass.VISIBLE)
   Else
      FTextureView.setVisibility(TJView.JavaClass.INVISIBLE);
   End;
End;

{ EGL (C API) & Skia }

Procedure TNeoNativeOverlay.InitEGL;
Var
   LAttribs    : array[0..12] of EGLint;
   LCtxAttribs : array[0..2] of EGLint;
   LNumConfigs : EGLint;
   LSurface    : JSurface;
   LEnv        : PJNIEnv;
const
   EGL_SURFACE_TYPE                = $3033;
   EGL_WINDOW_BIT                  = $0004;
   EGL_SWAP_BEHAVIOR_PRESERVED_BIT = $0400;
   EGL_SWAP_BEHAVIOR               = $3093;
   EGL_BUFFER_PRESERVED            = $3094;
Begin
If FSurfaceTexture = Nil Then Exit;
Log.d('FMXQuery: InitEGL Start');
FEGLDisplay := eglGetDisplay(EGL_DEFAULT_DISPLAY);
If FEGLDisplay = EGL_NO_DISPLAY Then
   Begin
   Log.d('FMXQuery: EGL_NO_DISPLAY');
   Exit;
   End;
If eglInitialize(FEGLDisplay, Nil, Nil) = 0 Then
   Begin
   Log.d('FMXQuery: eglInitialize Failed');
   Exit;
   End;
// Configuração Manual (OpenGL ES 2.0, RGBA 8888)
LAttribs[0]  := EGL_RED_SIZE;
LAttribs[1]  := 8;
LAttribs[2]  := EGL_GREEN_SIZE;
LAttribs[3]  := 8;
LAttribs[4]  := EGL_BLUE_SIZE;
LAttribs[5]  := 8;
LAttribs[6]  := EGL_ALPHA_SIZE;
LAttribs[7]  := 8;
LAttribs[8]  := EGL_RENDERABLE_TYPE;
LAttribs[9]  := EGL_OPENGL_ES2_BIT;
LAttribs[10] := EGL_SURFACE_TYPE;
LAttribs[11] := EGL_WINDOW_BIT;
LAttribs[12] := EGL_NONE;
If eglChooseConfig(FEGLDisplay, @LAttribs[0], @FEGLConfig, 1, @LNumConfigs) = 0 Then
   Begin
   Log.d('FMXQuery: eglChooseConfig Failed');
   Exit;
   End;
If LNumConfigs = 0 Then
   Begin
   Log.d('FMXQuery: No Configs Found');
   Exit;
   End;
LCtxAttribs[0] := EGL_CONTEXT_CLIENT_VERSION;
LCtxAttribs[1] := 2;
LCtxAttribs[2] := EGL_NONE;
FEGLContext    := eglCreateContext(FEGLDisplay, FEGLConfig, EGL_NO_CONTEXT, @LCtxAttribs[0]);
LSurface       := TJSurface.JavaClass.init(FSurfaceTexture);
LEnv           := TJNIResolver.GetJNIEnv;
FNativeWindow  := ANativeWindow_fromSurface(LEnv, (LSurface as ILocalObject).GetObjectID);
If FNativeWindow = Nil Then
   Begin
   Log.d('FMXQuery: NativeWindow is Nil');
   Exit;
   End;
FEGLSurface := eglCreateWindowSurface(FEGLDisplay, FEGLConfig, EGLNativeWindowType(FNativeWindow), Nil);
If eglMakeCurrent(FEGLDisplay, FEGLSurface, FEGLSurface, FEGLContext) = EGL_TRUE Then
   Begin
   eglSwapInterval(FEGLDisplay, 0);
   End;
// Limpa o framebuffer para evitar flash de lixo de GPU
glClearColor(0.0, 0.0, 0.0, 0.0);
glClear(GL_COLOR_BUFFER_BIT);
eglSwapBuffers(FEGLDisplay, FEGLSurface);
Log.d('FMXQuery: InitEGL End. Surface: ' + IntToStr(Integer(FEGLSurface)));
End;

Procedure TNeoNativeOverlay.TerminateEGL;
Begin
If FEGLDisplay <> EGL_NO_DISPLAY Then
   Begin
   eglMakeCurrent(FEGLDisplay, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
   If FEGLContext <> EGL_NO_CONTEXT Then eglDestroyContext(FEGLDisplay, FEGLContext);
   If FEGLSurface <> EGL_NO_SURFACE Then eglDestroySurface(FEGLDisplay, FEGLSurface);
   eglTerminate(FEGLDisplay);
   End;
FEGLContext := EGL_NO_CONTEXT;
FEGLSurface := EGL_NO_SURFACE;
FEGLDisplay := EGL_NO_DISPLAY;
If FNativeWindow <> Nil Then
   Begin
   ANativeWindow_release(FNativeWindow);
   FNativeWindow := Nil;
   End;
End;

Procedure TNeoNativeOverlay.InitSkia;
Begin
If FGrContext = Nil Then
   FGrContext := TGrDirectContext.MakeGl;
End;

Procedure TNeoNativeOverlay.TerminateSkia;
Begin
FSkSurface := Nil;
FGrContext := Nil;
End;

Procedure TNeoNativeOverlay.UpdateSurface;
Var
   LRenderTarget : IGrBackendRenderTarget;
   LGlInfo       : TGrGlFramebufferInfo;
   LColorType    : TSkColorType;
   LColorSpace   : ISkColorSpace;
Begin
If (FWidth <= 0) Or (FHeight <= 0) Then Exit;
InitSkia;
LGlInfo.FBOID  := 0;
LGlInfo.Format := $8058; // GL_RGBA8
LRenderTarget  := TGrBackendRenderTarget.CreateGl(FWidth, FHeight, 0, 8, LGlInfo);
LColorType     := TSkColorType.RGBA8888;
LColorSpace    := TSkColorSpace.MakeSRGB;
FSkSurface     := TSkSurface.MakeFromRenderTarget(FGrContext, LRenderTarget, TGrSurfaceOrigin.BottomLeft, LColorType, LColorSpace);
End;

Procedure TNeoNativeOverlay.Render;
Begin
If (FEGLDisplay = EGL_NO_DISPLAY) Or (FEGLSurface = EGL_NO_SURFACE) Or (FEGLContext = EGL_NO_CONTEXT) Then Exit;
If eglGetCurrentContext <> FEGLContext Then
   If eglMakeCurrent(FEGLDisplay, FEGLSurface, FEGLSurface, FEGLContext) = 0 Then Exit;
InitSkia;
If FSkSurface = Nil Then UpdateSurface;
If (FSkSurface <> Nil) And Assigned(FOnDraw) Then
   Begin
   FOnDraw(FSkSurface.Canvas);
   FGrContext.Flush;
   End;
eglSwapBuffers(FEGLDisplay, FEGLSurface);
End;

{ JTextureView_SurfaceTextureListener }

Procedure TNeoNativeOverlay.onSurfaceTextureAvailable(surface: JSurfaceTexture; width, height: Integer);
Begin
FSurfaceTexture := surface;
FWidth          := width;
FHeight         := height;
InitEGL;
Render;
End;

Function TNeoNativeOverlay.onSurfaceTextureDestroyed(surface: JSurfaceTexture): Boolean;
Begin
TerminateSkia;
TerminateEGL;
FSurfaceTexture := Nil;
Result          := True;
End;

Procedure TNeoNativeOverlay.onSurfaceTextureSizeChanged(surface: JSurfaceTexture; width, height: Integer);
Begin
FWidth     := width;
FHeight    := height;
FSkSurface := Nil;
Render;
End;

Procedure TNeoNativeOverlay.onSurfaceTextureUpdated(surface: JSurfaceTexture);
Begin
End;

{ Delegado de Toque }

constructor TNeoOverlayTouchListener.Create(aOverlay: TNeoNativeOverlay);
begin
  inherited Create;
  FOverlay := aOverlay;
end;

function TNeoOverlayTouchListener.onTouch(v: JView; event: JMotionEvent): Boolean;
begin
  Result := False;
  if Assigned(FOverlay) then Result := FOverlay.DoTouch(v, event);
end;

Function TNeoNativeOverlay.DoTouch(v: JView; event: JMotionEvent): Boolean;
Begin
Result := TouchManager.HandleAndroidMotionEvent(v, event, FScale, 0);
End;

end.
