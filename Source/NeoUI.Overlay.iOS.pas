unit NeoUI.Overlay.iOS;

{ ============================================================================ }
{ NeoUI Framework — iOS Native Overlay (Metal + Skia GPU Pipeline)             }
{ ============================================================================ }
{                                                                              }
{ Implementação equivalente ao TNeoNativeOverlay do Android, porém usando       }
{ Metal em vez de EGL/OpenGL ES.                                               }
{                                                                              }
{ Pipeline de Render:                                                          }
{   CADisplayLink (VSync) → Render → CAMetalLayer.nextDrawable                 }
{   → TGrDirectContext (Metal) → TSkSurface (GPU-backed)                       }
{   → FOnDraw (InternalDraw) → commandBuffer.present + commit                  }
{                                                                              }
{ Zero CPU copy. Nenhum encode PNG por frame. Nenhum TThread.Synchronize.      }
{ ============================================================================ }

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Skia,
   System.Generics.Collections,
   iOSapi.Foundation,
   iOSapi.UIKit,
   iOSapi.QuartzCore,
   iOSapi.CoreGraphics,
   Macapi.ObjectiveC,
   Macapi.ObjCRuntime,
   Macapi.Helpers,
   Macapi.Metal,
   Macapi.MetalKit,
   FMX.Skia,
   FMX.Types,
   FMX.Forms,
   FMX.Controls,
   FMX.Platform.iOS,
   NeoUI.CoreControl;

type
   { ------------------------------------------------------------------ }
   { TNeoiOSOverlay                                                        }
   {   Layer Metal gerenciada pela GPU, equivalente ao TNeoNativeOverlay   }
   {   do Android. Usa CAMetalLayer como surface e Skia Metal como        }
   {   backend de renderização.                                           }
   { ------------------------------------------------------------------ }
   TNeoiOSOverlay = class
   Private
      FForm          : TObject;            { TNeoCustomForm (weak ref) }
      FOnDraw        : TProc<ISkCanvas>;   { Callback: InternalDraw do Overlay }
      FScale         : Single;             { Content Scale Factor do display }
      FWidth         : Integer;            { Largura em pontos }
      FHeight        : Integer;            { Altura em pontos }
      FTouchIds      : Array[0..9] Of NativeInt; { Mapa para IDs sequenciais 0..9 }
      { Metal resources }
      FMetalDevice   : MTLDevice;          { Handle da GPU }
      FCommandQueue  : MTLCommandQueue;    { Fila de comandos Metal }
      FMetalLayer    : CAMetalLayer;       { Surface layer da GPU }
      FGrContext     : IGrDirectContext;   { Skia GrDirectContext Metal }
      { View container }
      FContainerView : UIView;
      Procedure InitMetal;
      Procedure TerminateMetal;
      Procedure InitLayer;
      Procedure UpdateLayerSize;
      Procedure EnsureOverlayOnTop;
   Public
      Constructor Create(aForm : TObject; const aOnDraw : TProc<ISkCanvas>);
      Destructor  Destroy; override;
      Procedure Render;
      Procedure Resize;
      Function  GetScale : Single;
      Function  GetWidth : Integer;
      Function  GetHeight : Integer;
      Property  Scale     : Single           Read GetScale;
      Property  Width     : Integer          Read GetWidth;
      Property  Height    : Integer          Read GetHeight;
      Property  GrContext : IGrDirectContext Read FGrContext;
      Procedure HandleTouches(const aTouches : Pointer; const aEvent : Pointer; const aAction : TTouchAction);
   End;

   { Interface para o proxy de toque Objective-C deletada em favor de callbacks diretos }
{$ENDIF}

implementation

{$IFDEF IOS}
uses
   NeoUI.TouchManager,
   NeoUI.NativeLayer;

{ ------------------------------------------------------------------ }
{ TNeoiOSOverlay }

{$IFDEF IOS}
const
   libobjc = '/usr/lib/libobjc.A.dylib';

function objc_msgSend_id(self: id; op: SEL): id; cdecl;
   external libobjc name 'objc_msgSend';

function objc_msgSend_id_rect(self: id; op: SEL; frame: CGRect): id; cdecl;
   external libobjc name 'objc_msgSend';

procedure objc_setAssociatedObject(obj: id; key: Pointer; value: id; policy: NativeUInt); cdecl;
   external libobjc name 'objc_setAssociatedObject';

function objc_getAssociatedObject(obj: id; key: Pointer): id; cdecl;
   external libobjc name 'objc_getAssociatedObject';

{ ------------------------------------------------------------------ }
{ Callbacks Nativo -> Pascal (ISTouchView)                           }
{ ------------------------------------------------------------------ }

Procedure touchesBegan(self: id; _cmd: SEL; touches: Pointer; event: Pointer); cdecl;
Var
   LOverlay : TNeoiOSOverlay;
Begin
LOverlay := TNeoiOSOverlay(objc_getAssociatedObject(self, Pointer(1)));
If LOverlay <> Nil Then
   LOverlay.HandleTouches(touches, event, TTouchAction.Down);
End;

Procedure touchesMoved(self: id; _cmd: SEL; touches: Pointer; event: Pointer); cdecl;
Var
   LOverlay : TNeoiOSOverlay;
Begin
LOverlay := TNeoiOSOverlay(objc_getAssociatedObject(self, Pointer(1)));
If LOverlay <> Nil Then
   LOverlay.HandleTouches(touches, event, TTouchAction.Move);
End;

Procedure touchesEnded(self: id; _cmd: SEL; touches: Pointer; event: Pointer); cdecl;
Var
   LOverlay : TNeoiOSOverlay;
Begin
LOverlay := TNeoiOSOverlay(objc_getAssociatedObject(self, Pointer(1)));
If LOverlay <> Nil Then
   LOverlay.HandleTouches(touches, event, TTouchAction.Up);
End;

Procedure touchesCancelled(self: id; _cmd: SEL; touches: Pointer; event: Pointer); cdecl;
Var
   LOverlay : TNeoiOSOverlay;
Begin
LOverlay := TNeoiOSOverlay(objc_getAssociatedObject(self, Pointer(1)));
If LOverlay <> Nil Then
   LOverlay.HandleTouches(touches, event, TTouchAction.Cancel);
End;

function pointInside(self: id; _cmd: SEL; point: CGPoint; event: Pointer): Boolean; cdecl;
Var
   LOverlay : TNeoiOSOverlay;
   LApp     : UIApplication;
   LWindow  : UIWindow;
   LRootVC  : UIViewController;
Begin
   LApp := TUIApplication.Wrap(TUIApplication.OCClass.sharedApplication);
   LWindow := LApp.keyWindow;
   
   If Assigned(LWindow) Then
      Begin
      LRootVC := LWindow.rootViewController;
      { Se houver uma tela modal nativa (como ShowMessage/UIAlertController) na frente, não intercepta }
      If Assigned(LRootVC) And Assigned(LRootVC.presentedViewController) Then
         Begin
         Result := False; 
         Exit;
         End;
      End;

   LOverlay := TNeoiOSOverlay(objc_getAssociatedObject(self, Pointer(1)));
   If LOverlay <> Nil Then
      Result := TouchManager.ShouldHijackNativeTouch(TPointF.Create(point.x, point.y))
   Else
      Result := False;
End;

Var
   GClassRegistered : Boolean = False;

Procedure RegisterTouchView;
Var
   LClass : Pointer;
   LSuper : Pointer;
Begin
If GClassRegistered Then Exit;
LSuper := objc_getClass('UIView');
If LSuper = Nil Then Exit;
LClass := objc_allocateClassPair(LSuper, 'ISTouchView', 0);
If LClass <> Nil Then
   Begin
   class_addMethod(LClass, sel_getUid('touchesBegan:withEvent:'),     @touchesBegan,     'v@:@@');
   class_addMethod(LClass, sel_getUid('touchesMoved:withEvent:'),     @touchesMoved,     'v@:@@');
   class_addMethod(LClass, sel_getUid('touchesEnded:withEvent:'),     @touchesEnded,     'v@:@@');
   class_addMethod(LClass, sel_getUid('touchesCancelled:withEvent:'), @touchesCancelled, 'v@:@@');
   class_addMethod(LClass, sel_getUid('pointInside:withEvent:'),      @pointInside,      'B@:{CGPoint=dd}@');
   objc_registerClassPair(LClass);
   End;
GClassRegistered := True;
End;
{$ENDIF}

{ TNeoiOSOverlay }
{ ------------------------------------------------------------------ }

Constructor TNeoiOSOverlay.Create(aForm : TObject; const aOnDraw : TProc<ISkCanvas>);
Begin
Inherited Create;
FForm   := aForm;
FOnDraw := aOnDraw;
FScale  := Screen.Displays[0].Scale;
TThread.Queue(Nil,
   Procedure
   Begin
   InitMetal;
   InitLayer;
   End);
End;

Destructor TNeoiOSOverlay.Destroy;
Begin
If FMetalLayer <> Nil Then
   Begin
   FMetalLayer.removeFromSuperlayer;
   FMetalLayer := Nil;
   End;
TerminateMetal;
Inherited;
End;

{ ------------------------------------------------------------------ }
{ InitMetal                                                          }
{ Cria o device Metal, a command queue e o GrDirectContext Skia.     }
{ Espelho direto de InitEGL + InitSkia do TNeoNativeOverlay Android.  }
{ ------------------------------------------------------------------ }
Procedure TNeoiOSOverlay.InitMetal;
Var
   LBackendContext : TGrMtlBackendContext;
Begin
{ Obter a GPU padrão do sistema }
FMetalDevice := TMTLDevice.Wrap(MTLCreateSystemDefaultDevice);
If FMetalDevice = Nil Then Exit;

{ Criar a fila de comandos (equivalente ao EGLContext) }
FCommandQueue := FMetalDevice.newCommandQueue;
If FCommandQueue = Nil Then
   Begin
   FMetalDevice := Nil;
   Exit;
   End;

{ Criar o GrDirectContext Skia com backend Metal }
LBackendContext.Device        := (FMetalDevice  as ILocalObject).GetObjectID;
LBackendContext.Queue         := (FCommandQueue as ILocalObject).GetObjectID;
LBackendContext.BinaryArchive := Nil;
FGrContext                    := TGrDirectContext.MakeMetal(LBackendContext);
End;

{ ------------------------------------------------------------------ }
{ TerminateMetal                                                       }
{ Libera o contexto Skia e os recursos Metal.                         }
{ ------------------------------------------------------------------ }
Procedure TNeoiOSOverlay.TerminateMetal;
Begin
FGrContext    := Nil;
FCommandQueue := Nil;
FMetalDevice  := Nil;
End;

{ ------------------------------------------------------------------ }
{ InitLayer                                                            }
{ Cria um UIView container com uma CAMetalLayer como sua layer        }
{ principal, e adiciona à hierarquia da janela FMX.                   }
{ ------------------------------------------------------------------ }
Procedure TNeoiOSOverlay.InitLayer;
Var
   LForm  : TCommonCustomForm;
   LRoot  : UIView;
   LWindow : UIWindow;
   LFrame : CGRect;
   LClass : Pointer;
Begin
LForm := TCommonCustomForm(FForm);
If LForm = Nil Then Exit;
LRoot   := WindowHandleToPlatform(LForm.Handle).View;
LWindow := WindowHandleToPlatform(LForm.Handle).Wnd;
FScale  := Screen.Displays[0].Scale;
LFrame  := CGRect.Create(0, 0, Screen.Width, Screen.Height);
{ Criar CAMetalLayer como sublayer do container }
FMetalLayer := TCAMetalLayer.Wrap(TCAMetalLayer.OCClass.layer);
FMetalLayer.setDevice(FMetalDevice);
FMetalLayer.setPixelFormat(MTLPixelFormatBGRA8Unorm);
FMetalLayer.setFramebufferOnly(False);
FMetalLayer.setOpaque(False);              { Transparência necessária para overlay }
FMetalLayer.setAllowsNextDrawableTimeout(True);
FMetalLayer.setHidden(False);
FWidth  := Trunc(LFrame.size.width);
FHeight := Trunc(LFrame.size.height);
UpdateLayerSize;
{ Criar UIView container transparente usando nossa classe customizada }
RegisterTouchView;
LClass := objc_getClass('ISTouchView');
If LClass <> Nil Then
   Begin
   FContainerView := TUIView.Wrap(objc_msgSend_id_rect(objc_msgSend_id(LClass, sel_getUid('alloc')), sel_getUid('initWithFrame:'), LFrame));
   End
Else
   Begin
   FContainerView := TUIView.Alloc;
   FContainerView := TUIView.Wrap(FContainerView.initWithFrame(LFrame));
   End;
FContainerView.setOpaque(False);
FContainerView.setBackgroundColor(TUIColor.OCClass.clearColor);
FContainerView.setUserInteractionEnabled(True);
FContainerView.setContentScaleFactor(FScale);
FContainerView.setMultipleTouchEnabled(True);
FContainerView.setHidden(False);
objc_setAssociatedObject((FContainerView as ILocalObject).GetObjectID, Pointer(1), Self, 0); { Vincula a View ao TNeoiOSOverlay }
FMetalLayer.setFrame(FContainerView.bounds);
FMetalLayer.setOpaque(False);
FMetalLayer.setMasksToBounds(False);
FContainerView.setClipsToBounds(False);
If LWindow <> Nil Then
   Begin
   LWindow.addSubview(FContainerView);
   FContainerView.layer.addSublayer(FMetalLayer);
   End
Else If LRoot <> Nil Then
   Begin
   LRoot.addSubview(FContainerView);
   FContainerView.layer.addSublayer(FMetalLayer);
   End;
TNeoNativeLayerManager.RegisterOverlayView(Pointer(FContainerView));
End;

{ ------------------------------------------------------------------ }
{ UpdateLayerSize                                                      }
{ Sincroniza o drawableSize da CAMetalLayer com as dimensões atuais   }
{ em pixels físicos (pós-scale). Equivalente a setSize do EGL.        }
{ ------------------------------------------------------------------ }
Procedure TNeoiOSOverlay.UpdateLayerSize;
Var
   LSize : CGSize;
Begin
If FMetalLayer = Nil Then Exit;
LSize.width  := FWidth  * FScale;
LSize.height := FHeight * FScale;
FMetalLayer.setDrawableSize(LSize);
FMetalLayer.setContentsScale(FScale);
FMetalLayer.setFrame(CGRectMake(0, 0, FWidth, FHeight));
End;

{ ------------------------------------------------------------------ }
{ Resize                                                               }
{ Chamado quando o form muda de tamanho (ex: rotação).                }
{ ------------------------------------------------------------------ }
Procedure TNeoiOSOverlay.Resize;
Var
   LForm  : TCommonCustomForm;
   LFrame : CGRect;
Begin
If FMetalLayer = Nil Then Exit;
LForm  := TCommonCustomForm(FForm);
If LForm = Nil Then Exit;
FScale  := Screen.Displays[0].Scale;
FWidth  := Trunc(Screen.Width);
FHeight := Trunc(Screen.Height);
UpdateLayerSize;
EnsureOverlayOnTop;
End;

{ ------------------------------------------------------------------ }
{ Render                                                               }
{ Chamado a cada VSync pelo TNeoVSyncManager (via DoNativeRender).      }
{ Espelho exato de TNeoNativeOverlay.Render no Android.                }
{                                                                      }
{ Fluxo:                                                               }
{   1. Adquire nextDrawable (backbuffer GPU)                           }
{   2. Cria TGrBackendRenderTarget apontando para a textura do drawable}
{   3. Cria TSkSurface wrapping o render target                        }
{   4. Chama FOnDraw(canvas) → InternalDraw                           }
{   5. GrContext.Flush → envia comandos à GPU                          }
{   6. commandBuffer.present + commit → entrega ao compositor iOS      }
{ ------------------------------------------------------------------ }
Procedure TNeoiOSOverlay.Render;
Var
   LDrawable      : CAMetalDrawable;
   LTexture       : MTLTexture;
   LTextureInfo   : TGrMtlTextureInfo;
   LRenderTarget  : IGrBackendRenderTarget;
   LSkSurface     : ISkSurface;
   LCanvas        : ISkCanvas;
   LCommandBuffer : MTLCommandBuffer;
   LPaint         : ISkPaint;
   LRenderPassDesc: MTLRenderPassDescriptor;
   LRenderEncoder : MTLRenderCommandEncoder;
   LClearColor    : MTLClearColor;
Begin
If FMetalLayer   = Nil              Then Exit;
If FGrContext    = Nil              Then Exit;
If FCommandQueue = Nil              Then Exit;
If (FWidth <= 0) Or (FHeight <= 0)  Then Exit;

{ Adquirir o próximo backbuffer da GPU }
LDrawable := FMetalLayer.nextDrawable;
If LDrawable = Nil Then Exit;

{ Obter a textura Metal associada ao drawable }
LTexture := LDrawable.texture;
If LTexture = Nil Then Exit;

{ Criar o GrBackendRenderTarget apontando para a textura GPU }
LTextureInfo.Texture := (LTexture as ILocalObject).GetObjectID;
LRenderTarget := TGrBackendRenderTarget.CreateMetal(LTexture.width, LTexture.height, LTextureInfo);

{ Criar a ISkSurface wrapping o render target Metal }
LSkSurface := TSkSurface.MakeFromRenderTarget(
      FGrContext,
      LRenderTarget,
      TGrSurfaceOrigin.TopLeft,
      TSkColorType.BGRA8888);

If LSkSurface = Nil Then Exit;

{ Executar o draw via callback (InternalDraw do TNeoOverlayForm faz o Clear único) }
LCanvas := LSkSurface.Canvas;
If Assigned(FOnDraw) Then
   FOnDraw(LCanvas);

{ Flush assíncrono (SyncCpu = False): mantém pipelining CPU/GPU sem stall }
FGrContext.FlushAndSubmit(False);

{ Apresentação do Frame }
LCommandBuffer := FCommandQueue.commandBuffer;
If LCommandBuffer <> Nil Then
   Begin
   LCommandBuffer.presentDrawable(LDrawable);
   LCommandBuffer.commit;
   End;
End;

Procedure TNeoiOSOverlay.EnsureOverlayOnTop;
Begin
TNeoNativeLayerManager.EnforceOverlayTier;
End;

Function TNeoiOSOverlay.GetScale : Single;
Begin
Result := FScale;
End;

Function TNeoiOSOverlay.GetWidth : Integer;
Begin
Result := FWidth;
End;

Function TNeoiOSOverlay.GetHeight : Integer;
Begin
Result := FHeight;
End;

Procedure TNeoiOSOverlay.HandleTouches(const aTouches: Pointer; const aEvent: Pointer; const aAction: TTouchAction);
Var
   LTouches    : TTouches;
   LEvent      : UIEvent;
   LAllTouches : NSSet;
   LTouchArray : NSArray;
   I           : Integer;
   J           : Integer;
   LTouchId    : Integer;
   LTouch      : Pointer; { id nativo bruto }
   LTouchWrap  : UITouch;
   LPos        : CGPoint;
   LPhase      : UITouchPhase;
Begin
If (FContainerView = Nil) Or (aEvent = Nil) Then Exit;
LEvent      := TUIEvent.Wrap(aEvent);
LAllTouches := LEvent.allTouches;
If LAllTouches = Nil Then Exit;
LTouchArray := LAllTouches.allObjects;
SetLength(LTouches, LTouchArray.count);
For I := 0 To LTouchArray.count - 1 Do
   Begin
   LTouch     := LTouchArray.objectAtIndex(I); { id nativo bruto }
   LTouchWrap := TUITouch.Wrap(LTouch);
   LPos       := LTouchWrap.locationInView(FContainerView);
   LPhase     := LTouchWrap.phase;
   LTouchId := -1;
   For J := 0 To High(FTouchIds) Do
      If FTouchIds[J] = NativeInt(LTouch) Then
         Begin
         LTouchId := J;
         Break;
         End;
   If LTouchId = -1 Then
      For J := 0 To High(FTouchIds) Do
         If FTouchIds[J] = 0 Then
            Begin
            FTouchIds[J] := NativeInt(LTouch);
            LTouchId := J;
            Break;
            End;
   LTouches[I].ID       := LTouchId;
   LTouches[I].Location := TPointF.Create(LPos.x, LPos.y);
   Case LPhase Of
      UITouchPhaseBegan      : LTouches[I].Action := TTouchAction.Down;
      UITouchPhaseMoved,
      UITouchPhaseStationary : LTouches[I].Action := TTouchAction.Move;
      UITouchPhaseEnded      : LTouches[I].Action := TTouchAction.Up;
      UITouchPhaseCancelled  : LTouches[I].Action := TTouchAction.Cancel;
      Else
         LTouches[I].Action := TTouchAction.None;
      End;
   If (LPhase = UITouchPhaseEnded) Or (LPhase = UITouchPhaseCancelled) Then
      For J := 0 To High(FTouchIds) Do
         If FTouchIds[J] = NativeInt(LTouch) Then
            FTouchIds[J] := 0;
   End;
TouchManager.ProcessTouches(LTouches, aAction);
End;

{$ENDIF}

end.
