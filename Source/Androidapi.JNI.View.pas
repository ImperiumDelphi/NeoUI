unit Androidapi.JNI.View;

{*******************************************************}
{                                                       }
{                      Kastri                           }
{                                                       }
{         Delphi Worlds Cross-Platform Library          }
{                                                       }
{  Copyright 2020-2024 Dave Nottage under MIT license   }
{  which is located in the root folder of this library  }
{                                                       }
{*******************************************************}

interface

uses
  Androidapi.JNIBridge,
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.JavaTypes,
  Androidapi.JNI.Util,
  Androidapi.JNI.Animation;

type
  JGravity = interface;
  JInterpolator = interface;
  JOrientationEventListener = interface;
  JTextureView = interface;
  JTextureView_SurfaceTextureListener = interface;
  JViewAnimationUtils = interface;

  JOrientationEventListenerClass = interface(JObjectClass)
    ['{426275FA-9922-4F4D-9FFA-460A180E8E6A}']
    {class} function _GetORIENTATION_UNKNOWN: Integer; cdecl;
    {class} function init(context: JContext): JOrientationEventListener; cdecl; overload;
    {class} function init(context: JContext; rate: Integer): JOrientationEventListener; cdecl; overload;
    {class} procedure enable; cdecl;
    {class} procedure onOrientationChanged(orientation: Integer); cdecl;
    {class} property ORIENTATION_UNKNOWN: Integer read _GetORIENTATION_UNKNOWN;
  end;

  [JavaSignature('android/view/OrientationEventListener')]
  JOrientationEventListener = interface(JObject)
    ['{BD5AC10D-6ACD-4950-8033-1405B0AA052E}']
    function canDetectOrientation: Boolean; cdecl;
    procedure disable; cdecl;
  end;
  TJOrientationEventListener = class(TJavaGenericImport<JOrientationEventListenerClass, JOrientationEventListener>) end;

  JGravityClass = interface(JObjectClass)
    ['{629EA15D-613E-46F5-885D-62B4284C503C}']
    {class} function _GetAXIS_CLIP: Integer; cdecl;
    {class} function _GetAXIS_PULL_AFTER: Integer; cdecl;
    {class} function _GetAXIS_PULL_BEFORE: Integer; cdecl;
    {class} function _GetAXIS_SPECIFIED: Integer; cdecl;
    {class} function _GetAXIS_X_SHIFT: Integer; cdecl;
    {class} function _GetAXIS_Y_SHIFT: Integer; cdecl;
    {class} function _GetBOTTOM: Integer; cdecl;
    {class} function _GetCENTER: Integer; cdecl;
    {class} function _GetCENTER_HORIZONTAL: Integer; cdecl;
    {class} function _GetCENTER_VERTICAL: Integer; cdecl;
    {class} function _GetCLIP_HORIZONTAL: Integer; cdecl;
    {class} function _GetCLIP_VERTICAL: Integer; cdecl;
    {class} function _GetDISPLAY_CLIP_HORIZONTAL: Integer; cdecl;
    {class} function _GetDISPLAY_CLIP_VERTICAL: Integer; cdecl;
    {class} function _GetEND: Integer; cdecl;
    {class} function _GetFILL: Integer; cdecl;
    {class} function _GetFILL_HORIZONTAL: Integer; cdecl;
    {class} function _GetFILL_VERTICAL: Integer; cdecl;
    {class} function _GetHORIZONTAL_GRAVITY_MASK: Integer; cdecl;
    {class} function _GetLEFT: Integer; cdecl;
    {class} function _GetNO_GRAVITY: Integer; cdecl;
    {class} function _GetRELATIVE_HORIZONTAL_GRAVITY_MASK: Integer; cdecl;
    {class} function _GetRELATIVE_LAYOUT_DIRECTION: Integer; cdecl;
    {class} function _GetRIGHT: Integer; cdecl;
    {class} function _GetSTART: Integer; cdecl;
    {class} function _GetTOP: Integer; cdecl;
    {class} function _GetVERTICAL_GRAVITY_MASK: Integer; cdecl;
    {class} function init: JGravity; cdecl;
    {class} procedure apply(gravity: Integer; w: Integer; h: Integer; container: JRect; outRect: JRect); cdecl; overload;
    {class} procedure apply(gravity: Integer; w: Integer; h: Integer; container: JRect; outRect: JRect; layoutDirection: Integer); cdecl; overload;
    {class} procedure apply(gravity: Integer; w: Integer; h: Integer; container: JRect; xAdj: Integer; yAdj: Integer; outRect: JRect); cdecl; overload;
    {class} procedure apply(gravity: Integer; w: Integer; h: Integer; container: JRect; xAdj: Integer; yAdj: Integer; outRect: JRect;
      layoutDirection: Integer); cdecl; overload;
    {class} procedure applyDisplay(gravity: Integer; display: JRect; inoutObj: JRect); cdecl; overload;
    {class} procedure applyDisplay(gravity: Integer; display: JRect; inoutObj: JRect; layoutDirection: Integer); cdecl; overload;
    {class} function getAbsoluteGravity(gravity: Integer; layoutDirection: Integer): Integer; cdecl;
    {class} function isHorizontal(gravity: Integer): Boolean; cdecl;
    {class} function isVertical(gravity: Integer): Boolean; cdecl;
    {class} property AXIS_CLIP: Integer read _GetAXIS_CLIP;
    {class} property AXIS_PULL_AFTER: Integer read _GetAXIS_PULL_AFTER;
    {class} property AXIS_PULL_BEFORE: Integer read _GetAXIS_PULL_BEFORE;
    {class} property AXIS_SPECIFIED: Integer read _GetAXIS_SPECIFIED;
    {class} property AXIS_X_SHIFT: Integer read _GetAXIS_X_SHIFT;
    {class} property AXIS_Y_SHIFT: Integer read _GetAXIS_Y_SHIFT;
    {class} property BOTTOM: Integer read _GetBOTTOM;
    {class} property CENTER: Integer read _GetCENTER;
    {class} property CENTER_HORIZONTAL: Integer read _GetCENTER_HORIZONTAL;
    {class} property CENTER_VERTICAL: Integer read _GetCENTER_VERTICAL;
    {class} property CLIP_HORIZONTAL: Integer read _GetCLIP_HORIZONTAL;
    {class} property CLIP_VERTICAL: Integer read _GetCLIP_VERTICAL;
    {class} property DISPLAY_CLIP_HORIZONTAL: Integer read _GetDISPLAY_CLIP_HORIZONTAL;
    {class} property DISPLAY_CLIP_VERTICAL: Integer read _GetDISPLAY_CLIP_VERTICAL;
    {class} property &END: Integer read _GetEND;
    {class} property FILL: Integer read _GetFILL;
    {class} property FILL_HORIZONTAL: Integer read _GetFILL_HORIZONTAL;
    {class} property FILL_VERTICAL: Integer read _GetFILL_VERTICAL;
    {class} property HORIZONTAL_GRAVITY_MASK: Integer read _GetHORIZONTAL_GRAVITY_MASK;
    {class} property LEFT: Integer read _GetLEFT;
    {class} property NO_GRAVITY: Integer read _GetNO_GRAVITY;
    {class} property RELATIVE_HORIZONTAL_GRAVITY_MASK: Integer read _GetRELATIVE_HORIZONTAL_GRAVITY_MASK;
    {class} property RELATIVE_LAYOUT_DIRECTION: Integer read _GetRELATIVE_LAYOUT_DIRECTION;
    {class} property RIGHT: Integer read _GetRIGHT;
    {class} property START: Integer read _GetSTART;
    {class} property TOP: Integer read _GetTOP;
    {class} property VERTICAL_GRAVITY_MASK: Integer read _GetVERTICAL_GRAVITY_MASK;
  end;

  [JavaSignature('android/view/Gravity')]
  JGravity = interface(JObject)
    ['{6D989B42-3A04-4FEE-84D3-1907D0F57745}']
  end;
  TJGravity = class(TJavaGenericImport<JGravityClass, JGravity>) end;

  JTextureViewClass = interface(JViewClass)
    ['{B2DAF780-6227-41E8-90BF-1B2CFD55E2AD}']
    {class} function init(context: JContext): JTextureView; cdecl; overload;
    {class} function init(context: JContext; attrs: JAttributeSet): JTextureView; cdecl; overload;
    {class} function init(context: JContext; attrs: JAttributeSet; defStyleAttr: Integer): JTextureView; cdecl; overload;
    {class} function init(context: JContext; attrs: JAttributeSet; defStyleAttr: Integer; defStyleRes: Integer): JTextureView; cdecl; overload;
  end;

  [JavaSignature('android/view/TextureView')]
  JTextureView = interface(JView)
    ['{D98ABB1C-8965-4A18-BA43-93A48AB5DA03}']
    procedure buildLayer; cdecl;
    procedure draw(canvas: JCanvas); cdecl;
    function getBitmap: JBitmap; cdecl; overload;
    function getBitmap(width: Integer; height: Integer): JBitmap; cdecl; overload;
    function getLayerType: Integer; cdecl;
    function getSurfaceTexture: JSurfaceTexture; cdecl;
    function getSurfaceTextureListener: JTextureView_SurfaceTextureListener; cdecl;
    function getTransform(transform: JMatrix): JMatrix; cdecl;
    function isAvailable: Boolean; cdecl;
    function isOpaque: Boolean; cdecl;
    function lockCanvas: JCanvas; cdecl; overload;
    function lockCanvas(dirty: JRect): JCanvas; cdecl; overload;
    procedure setLayerPaint(paint: JPaint); cdecl;
    procedure setLayerType(layerType: Integer; paint: JPaint); cdecl;
    procedure setOpaque(opaque: Boolean); cdecl;
    procedure setSurfaceTexture(surfaceTexture: JSurfaceTexture); cdecl;
    procedure setSurfaceTextureListener(listener: JTextureView_SurfaceTextureListener); cdecl;
    procedure setTransform(transform: JMatrix); cdecl;
    procedure unlockCanvasAndPost(canvas: JCanvas); cdecl;
  end;
  TJTextureView = class(TJavaGenericImport<JTextureViewClass, JTextureView>) end;

  JTextureView_SurfaceTextureListenerClass = interface(IJavaClass)
    ['{3A0F53A3-43F5-4BBA-854B-21BD95A52027}']
  end;

  [JavaSignature('android/view/TextureView$SurfaceTextureListener')]
  JTextureView_SurfaceTextureListener = interface(IJavaInstance)
    ['{166E1746-FC4A-41A0-A3F2-18E147E21479}']
    procedure onSurfaceTextureAvailable(texture: JSurfaceTexture; width: Integer; height: Integer); cdecl;
    function onSurfaceTextureDestroyed(texture: JSurfaceTexture): Boolean; cdecl;
    procedure onSurfaceTextureUpdated(texture: JSurfaceTexture); cdecl;
    procedure onSurfaceTextureSizeChanged(texture: JSurfaceTexture; width: Integer; height: Integer); cdecl;
  end;
  TJTextureView_SurfaceTextureListener = class(TJavaGenericImport<JTextureView_SurfaceTextureListenerClass, JTextureView_SurfaceTextureListener>) end;

  [JavaSignature('android/view/ViewAnimationUtils')]
  JViewAnimationUtils = interface(JObject)
    ['{F501CAA8-FC90-49FF-8425-FE062FD340D2}']
  end;
  TJViewAnimationUtils = class(TJavaGenericImport<JViewAnimationUtilsClass, JViewAnimationUtils>) end;

  JInterpolatorClass = interface(JTimeInterpolatorClass)
    ['{8805CDC5-87A8-4FCF-8DD5-FA38FD17088B}']
  end;

  [JavaSignature('android/view/animation/Interpolator')]
  JInterpolator = interface(JTimeInterpolator)
    ['{10C023D5-403B-4947-B2B5-9E59749C13DE}']
  end;
  TJInterpolator = class(TJavaGenericImport<JInterpolatorClass, JInterpolator>) end;

implementation

end.


