unit Androidapi.JNI.AndroidX.Camera.Lifecycle;

interface

uses
  Androidapi.JNIBridge,
  Androidapi.JNI.JavaTypes,
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.Guava,
  Androidapi.JNI.AndroidX.Lifecycle,
  Androidapi.JNI.AndroidX.Camera;

type
  { Forward declarations }
  JProcessCameraProvider = interface;

  JProcessCameraProviderClass = interface(JObjectClass)
    ['{745188EB-9D7C-425C-ABED-1F788F9E1E85}']
    {class} procedure configureInstance(config: JCameraXConfig); cdecl;
    {class} function getInstance(context: JContext): JListenableFuture; cdecl;
    {class} function shutdownAsync: JListenableFuture; cdecl;
  end;

  [JavaSignature('androidx/camera/lifecycle/ProcessCameraProvider')]
  JProcessCameraProvider = interface(JObject)
    ['{D0139FC1-B0BD-496D-99A9-2F30CE49106B}']
    { bindToLifecycle - Varargs version (Always use TJavaObjectArray for varargs in JNI) }
    function bindToLifecycle(lifecycleOwner: JLifecycleOwner; cameraSelector: JCameraSelector; useCases: TJavaObjectArray<JUseCase>): Jcore_Camera; cdecl; overload;
    function bindToLifecycle(lifecycleOwner: JLifecycleOwner; cameraSelector: JCameraSelector; useCaseGroup: JUseCaseGroup): Jcore_Camera; cdecl; overload;
    
    function getAvailableCameraInfos: JList; cdecl;
    function getAvailableConcurrentCameraInfos: JList; cdecl;
    function getCameraInfo(cameraSelector: JCameraSelector): JCameraInfo; cdecl;
    function hasCamera(cameraSelector: JCameraSelector): Boolean; cdecl;
    function isBound(useCase: JUseCase): Boolean; cdecl;
    function isConcurrentCameraModeOn: Boolean; cdecl;
    
    procedure unbind(useCase: JUseCase); cdecl; overload;
    procedure unbind(useCase1: JUseCase; useCase2: JUseCase); cdecl; overload;
    procedure unbind(useCases: TJavaObjectArray<JUseCase>); cdecl; overload;
    procedure unbindAll; cdecl;

    { Listeners (Optional but good to have) }
    procedure addCameraPresenceListener(executor: JExecutor; listener: JObject); cdecl;
    procedure removeCameraPresenceListener(listener: JObject); cdecl;
  end;
  TJProcessCameraProvider = class(TJavaGenericImport<JProcessCameraProviderClass, JProcessCameraProvider>) end;

implementation

end.
