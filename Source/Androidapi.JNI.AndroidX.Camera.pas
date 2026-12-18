unit Androidapi.JNI.AndroidX.Camera;

interface

uses
  Androidapi.JNIBridge,
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.JavaTypes,
  Androidapi.JNI.Location,
  Androidapi.JNI.Media,
  Androidapi.JNI.Net,
  Androidapi.JNI.Os,
  Androidapi.JNI.Util,
  Androidapi.JNI.OpenGL,
  Androidapi.JNI.Util2,
  Androidapi.JNI.Widget,
  Androidapi.JNI.Hardware.Camera2,
  Androidapi.JNI.View,
  Androidapi.JNI.Concurrent,
  Androidapi.JNI.AndroidX.Lifecycle,
  Androidapi.JNI.Android.Util,
  Androidapi.JNI.Guava;

type
  JAspectRatio = interface;
  JImageAnalysis = interface;
  JImageAnalysis_Builder = interface;
  JImageAnalysis_Analyzer = interface;
  JCaptureProcessor = interface;
  JCaptureStage = interface;
  JCaptureStage_DefaultCaptureStage = interface;
  JCameraCaptureCallback = interface;
  JCameraCaptureFailure = interface;
  JCameraCaptureFailure_Reason = interface;
  JCameraCaptureMetaData_AeState = interface;
  JCameraCaptureMetaData_AfMode = interface;
  JCameraCaptureMetaData_AfState = interface;
  JCameraCaptureMetaData_AwbState = interface;
  JCameraCaptureMetaData_FlashState = interface;
  JCameraCaptureResult = interface;
  JCameraConfig = interface;
  JCamera2Config = interface;
  JCameraControl = interface;
  JCameraControlInternal = interface;
  JCameraController = interface;
  JCameraDeviceSurfaceManager = interface;
  JCameraDeviceSurfaceManager_Provider = interface;
  JCameraFactory = interface;
  JCameraFactory_Provider = interface;
  JCameraFilter = interface;
  JCameraInfo = interface;
  JCameraInfoInternal = interface;
  JCameraInternal = interface;
  JCameraSelector = interface;
  JCameraSelector_Builder = interface;
  JCameraThreadConfig = interface;
  JCameraUseCaseAdapter = interface;
  JCameraUseCaseAdapter_CameraId = interface;
  JCameraXConfig = interface;
  JCameraXConfig_Builder = interface;
  JCameraXConfig_Provider = interface;
  JCaptureConfig = interface;
  JCaptureConfig_Builder = interface;
  JCaptureConfig_OptionUnpacker = interface;
  Jcore_Camera = interface;
  JConfig_Option = interface;
  JConfig_OptionMatcher = interface;
  JConfig_OptionPriority = interface;
  JConfigProvider = interface;
  JDeferrableSurface = interface;
  JExifData_Builder = interface;
  JExifData_WhiteBalanceMode = interface;
  JExposureState = interface;
  JFocusMeteringAction = interface;
  JFocusMeteringAction_Builder = interface;
  JFocusMeteringAction_MeteringMode = interface;
  JFocusMeteringResult = interface;
  JImageAnalysis_Defaults = interface;
  JImageAnalysisConfig = interface;
  JImageCapture = interface;
  JImageCapture_Builder = interface;
  JImageCaptureException = interface;
  JImageCapture_Metadata = interface;
  JImageCapture_OnImageCapturedCallback = interface;
  JImageCapture_OnImageSavedCallback = interface;
  JImageCapture_OutputFileOptions = interface;
  JImageCapture_OutputFileOptions_Builder = interface;
  JImageCapture_OutputFileResults = interface;
  JImageInfo = interface;
  JImageInfoProcessor = interface;
  JImageProxy = interface;
  JImageProxyBundle = interface;
  JImageProxy_PlaneProxy = interface;
  JImageReaderProxy = interface;
  JImageReaderProxy_OnImageAvailableListener = interface;
  JImageReaderProxyProvider = interface;
  Jimpl_Config = interface;
  Jimpl_Observable = interface;
  JMeteringPoint = interface;
  JMeteringPointFactory = interface;
  JMutableConfig = interface;
  JContextCompat = interface;
  JObservable_Observer = interface;
  JOptionsBundle = interface;
  JOutputTransform = interface;
  JPreview = interface;
  JPreview_Builder = interface;
  JPreviewConfig = interface;
  JPreview_Defaults = interface;
  JPreview_SurfaceProvider = interface;
  JPreviewTransformation = interface;
  JPreviewView = interface;
  JPreviewView_ImplementationMode = interface;
  JPreviewView_ScaleType = interface;
  JPreviewViewImplementation = interface;
  JPreviewViewImplementation_OnSurfaceNotInUseListener = interface;
  JPreviewViewMeteringPointFactory = interface;
  JQuirk = interface;
  JQuirks = interface;
  JReadableConfig = interface;
  JSensorRotationListener = interface;
  JSessionConfig = interface;
  JSessionConfig_BaseBuilder = interface;
  JSessionConfig_Builder = interface;
  JSessionConfig_ErrorListener = interface;
  JSessionConfig_SessionError = interface;
  JSessionConfig_OptionUnpacker = interface;
  JSessionConfig_ValidatingBuilder = interface;
  JSurfaceConfig = interface;
  JSurfaceConfig_ConfigSize = interface;
  JSurfaceConfig_ConfigType = interface;
  JSurfaceRequest = interface;
  JSurfaceRequest_TransformationInfo = interface;
  JSurfaceRequest_TransformationInfoListener = interface;
  JTagBundle = interface;
  JTargetConfig = interface;
  JTargetConfig_Builder = interface;
  JCameraEffect = interface;
  JSurfaceProcessor = interface;
  JUseCase = interface;
  JUseCaseConfig = interface;
  JUseCaseConfig_Builder = interface;
  JUseCaseConfigFactory = interface;
  JUseCaseConfigFactory_CaptureType = interface;
  JUseCaseConfigFactory_Provider = interface;
  JUseCase_EventCallback = interface;
  JUseCaseGroup = interface;
  JUseCaseGroup_Builder = interface;
  Jvideo_OutputFileOptions = interface;
  Jvideo_OutputFileOptions_Builder = interface;
  JVideoCapture = interface;
  JVideoCaptureConfig = interface;
  JVideoCapture_Defaults = interface;
  JVideoCapture_Metadata = interface;
  JVideoCapture_OutputFileResults = interface;
  JVideoCapture_OnVideoSavedCallback = interface;
  JVideoCapture_OutputFileOptions = interface;
  JRecorder = interface;
  JRecorder_Builder = interface;
  JVideoRecordEvent = interface;
  JVideoOutput = interface;
  JPendingRecording = interface;
  JRecording = interface;
  JViewPort = interface;
  JViewPort_Builder = interface;
  JQuality = interface;
  JQualitySelector = interface;
  
  Jutil_ConsumerClass = interface(IJavaClass)
    ['{6953C793-F597-4860-93F5-F415053D27BE}']
  end;

  [JavaSignature('androidx/core/util/Consumer')]
  Jutil_Consumer = interface(IJavaInstance)
    ['{6926979F-0782-4C6C-81F1-1379737E17A8}']
    procedure accept(obj: JObject); cdecl;
  end;
  TJutil_Consumer = class(TJavaGenericImport<Jutil_ConsumerClass, Jutil_Consumer>) end;

  JDeferrableSurfaceClass = interface(JObjectClass)
    ['{F98824A9-41B2-43E3-9A49-1EB950EA439B}']
    {class} function init: JDeferrableSurface; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/DeferrableSurface')]
  JDeferrableSurface = interface(JObject)
    ['{10904AB2-4E3C-43CB-A76A-913CB08D733A}']
    procedure close; cdecl;
    procedure decrementUseCount; cdecl;
    function getSurface: JListenableFuture; cdecl;
    function getTerminationFuture: JListenableFuture; cdecl;
    function getUseCount: Integer; cdecl;
    procedure incrementUseCount; cdecl;
  end;
  TJDeferrableSurface = class(TJavaGenericImport<JDeferrableSurfaceClass, JDeferrableSurface>) end;

  JObservable_ObserverClass = interface(IJavaClass)
    ['{F96A7853-3637-43A1-AB45-B145B39F9AC2}']
  end;

  [JavaSignature('androidx/camera/core/impl/Observable$Observer')]
  JObservable_Observer = interface(IJavaInstance)
    ['{531B247E-917D-42F2-BE80-1089E1A24ADC}']
    procedure onError(throwable: JThrowable); cdecl;
    procedure onNewData(object_: JObject); cdecl;
  end;
  TJObservable_Observer = class(TJavaGenericImport<JObservable_ObserverClass, JObservable_Observer>) end;

  Jimpl_ObservableClass = interface(IJavaClass)
    ['{DF5920CE-2584-4D7D-978A-57656CAED3D0}']
  end;

  [JavaSignature('androidx/camera/core/impl/Observable')]
  Jimpl_Observable = interface(IJavaInstance)
    ['{1FBADE58-D5A3-4837-B101-4AA4F6AD02D1}']
    procedure addObserver(executor: JExecutor; observer: JObservable_Observer); cdecl;
    function fetchData: JListenableFuture; cdecl;
    procedure removeObserver(observer: JObservable_Observer); cdecl;
  end;
  TJimpl_Observable = class(TJavaGenericImport<Jimpl_ObservableClass, Jimpl_Observable>) end;

  JQuirkClass = interface(IJavaClass)
    ['{FA76B937-A32E-49F4-B788-E9AAD620EB8A}']
  end;

  [JavaSignature('androidx/camera/core/impl/Quirk')]
  JQuirk = interface(IJavaInstance)
    ['{7F85AC2A-9CB0-469B-9576-A8ABC4C3C939}']
  end;
  TJQuirk = class(TJavaGenericImport<JQuirkClass, JQuirk>) end;

  JQuirksClass = interface(JObjectClass)
    ['{E3398142-6802-47F8-A607-346639472B19}']
    {class} function init(list: JList): JQuirks; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/Quirks')]
  JQuirks = interface(JObject)
    ['{ED9E4E7E-8E1C-49E4-BAB6-2EA0F72C576E}']
    function &contains(class_: Jlang_Class): Boolean; cdecl;
    function &get(class_: Jlang_Class): JQuirk; cdecl;
  end;
  TJQuirks = class(TJavaGenericImport<JQuirksClass, JQuirks>) end;

  JExifData_WhiteBalanceModeClass = interface(JEnumClass)
    ['{7C732676-5ED8-46B6-B5CE-A83987625014}']
    {class} function _GetAUTO: JExifData_WhiteBalanceMode; cdecl;
    {class} function _GetMANUAL: JExifData_WhiteBalanceMode; cdecl;
    {class} function valueOf(string_: JString): JExifData_WhiteBalanceMode; cdecl;
    {class} function values: TJavaObjectArray<JExifData_WhiteBalanceMode>; cdecl;
    {class} property AUTO: JExifData_WhiteBalanceMode read _GetAUTO;
    {class} property MANUAL: JExifData_WhiteBalanceMode read _GetMANUAL;
  end;

  [JavaSignature('androidx/camera/core/impl/utils/ExifData$WhiteBalanceMode')]
  JExifData_WhiteBalanceMode = interface(JEnum)
    ['{6B297AB7-0BEB-476F-B28A-318FCE7B67A8}']
  end;
  TJExifData_WhiteBalanceMode = class(TJavaGenericImport<JExifData_WhiteBalanceModeClass, JExifData_WhiteBalanceMode>) end;

  JExifDataClass = interface(JObjectClass)
    ['{779B2578-FB0C-43FD-902E-C63A169CF8B0}']
    {class} function _GetIFD_FORMAT_NAMES: TJavaObjectArray<JString>; cdecl;
    {class} function builderForDevice: JExifData_Builder; cdecl;
    {class} property IFD_FORMAT_NAMES: TJavaObjectArray<JString> read _GetIFD_FORMAT_NAMES;
  end;

  [JavaSignature('androidx/camera/core/impl/utils/ExifData')]
  JExifData = interface(JObject)
    ['{23F272FD-309F-4FAA-9B22-0A7F0E106E50}']
    function getAttribute(string_: JString): JString; cdecl;
    function getByteOrder: JByteOrder; cdecl;
  end;
  TJExifData = class(TJavaGenericImport<JExifDataClass, JExifData>) end;

  JExifData_BuilderClass = interface(JObjectClass)
    ['{E932C81A-E0C0-4B50-AB0F-5E9E2E0B2763}']
    {class} function _GetsExifTagMapsForWriting: JList; cdecl;
    {class} function init(byteOrder: JByteOrder): JExifData_Builder; cdecl;
    {class} property sExifTagMapsForWriting: JList read _GetsExifTagMapsForWriting;
  end;

  [JavaSignature('androidx/camera/core/impl/utils/ExifData$Builder')]
  JExifData_Builder = interface(JObject)
    ['{CB172DAD-E835-4CBF-B1AF-34E518E3D2CD}']
    function build: JExifData; cdecl;
    function removeAttribute(string_: JString): JExifData_Builder; cdecl;
    function setAttribute(string_: JString; string_1: JString): JExifData_Builder; cdecl;
    function setExposureTimeNanos(l: Int64): JExifData_Builder; cdecl;
    function setFlashState(flashState: JCameraCaptureMetaData_FlashState): JExifData_Builder; cdecl;
    function setFocalLength(f: Single): JExifData_Builder; cdecl;
    function setImageHeight(i: Integer): JExifData_Builder; cdecl;
    function setImageWidth(i: Integer): JExifData_Builder; cdecl;
    function setIso(i: Integer): JExifData_Builder; cdecl;
    function setLensFNumber(f: Single): JExifData_Builder; cdecl;
    function setOrientationDegrees(i: Integer): JExifData_Builder; cdecl;
    function setWhiteBalanceMode(whiteBalanceMode: JExifData_WhiteBalanceMode): JExifData_Builder; cdecl;
  end;
  TJExifData_Builder = class(TJavaGenericImport<JExifData_BuilderClass, JExifData_Builder>) end;

  JTagBundleClass = interface(JObjectClass)
    ['{1EBFE7A8-7B02-4E24-B02E-79DDDF9803B3}']
    {class} function create(pair: JPair): JTagBundle; cdecl;
    {class} function emptyBundle: JTagBundle; cdecl;
    {class} function from(tagBundle: JTagBundle): JTagBundle; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/TagBundle')]
  JTagBundle = interface(JObject)
    ['{CAEBBD73-AB2C-43CA-9EB2-1AF2E6BDE42B}']
    function _GetmTagMap: JMap; cdecl;
    function getTag(string_: JString): JInteger; cdecl;
    function listKeys: JSet; cdecl;
    property mTagMap: JMap read _GetmTagMap;
  end;
  TJTagBundle = class(TJavaGenericImport<JTagBundleClass, JTagBundle>) end;

  JCameraCaptureFailure_ReasonClass = interface(JEnumClass)
    ['{787CEAA8-8AF6-42AC-9D27-7EC2958CC481}']
    {class} function _GetERROR: JCameraCaptureFailure_Reason; cdecl;
    {class} function valueOf(string_: JString): JCameraCaptureFailure_Reason; cdecl;
    {class} function values: TJavaObjectArray<JCameraCaptureFailure_Reason>; cdecl;
    {class} property ERROR: JCameraCaptureFailure_Reason read _GetERROR;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraCaptureFailure$Reason')]
  JCameraCaptureFailure_Reason = interface(JEnum)
    ['{9BF90226-F087-4E53-87B2-D0F3EC747447}']
  end;
  TJCameraCaptureFailure_Reason = class(TJavaGenericImport<JCameraCaptureFailure_ReasonClass, JCameraCaptureFailure_Reason>) end;

  JCameraCaptureFailureClass = interface(JObjectClass)
    ['{615D23B5-A505-4371-92D0-DEB4FAC166D1}']
    {class} function init(reason: JCameraCaptureFailure_Reason): JCameraCaptureFailure; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraCaptureFailure')]
  JCameraCaptureFailure = interface(JObject)
    ['{79CE29A7-5A7C-49B5-96D3-AA615D5933BA}']
    function getReason: JCameraCaptureFailure_Reason; cdecl;
  end;
  TJCameraCaptureFailure = class(TJavaGenericImport<JCameraCaptureFailureClass, JCameraCaptureFailure>) end;

  JCameraCaptureMetaData_AeStateClass = interface(JEnumClass)
    ['{41AA7CE0-F1D5-49AF-BAA7-86A265B1A4C9}']
    {class} function _GetCONVERGED: JCameraCaptureMetaData_AeState; cdecl;
    {class} function _GetFLASH_REQUIRED: JCameraCaptureMetaData_AeState; cdecl;
    {class} function _GetINACTIVE: JCameraCaptureMetaData_AeState; cdecl;
    {class} function _GetLOCKED: JCameraCaptureMetaData_AeState; cdecl;
    {class} function _GetSEARCHING: JCameraCaptureMetaData_AeState; cdecl;
    {class} function _GetUNKNOWN: JCameraCaptureMetaData_AeState; cdecl;
    {class} function valueOf(string_: JString): JCameraCaptureMetaData_AeState; cdecl;
    {class} function values: TJavaObjectArray<JCameraCaptureMetaData_AeState>; cdecl;
    {class} property CONVERGED: JCameraCaptureMetaData_AeState read _GetCONVERGED;
    {class} property FLASH_REQUIRED: JCameraCaptureMetaData_AeState read _GetFLASH_REQUIRED;
    {class} property INACTIVE: JCameraCaptureMetaData_AeState read _GetINACTIVE;
    {class} property LOCKED: JCameraCaptureMetaData_AeState read _GetLOCKED;
    {class} property SEARCHING: JCameraCaptureMetaData_AeState read _GetSEARCHING;
    {class} property UNKNOWN: JCameraCaptureMetaData_AeState read _GetUNKNOWN;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraCaptureMetaData$AeState')]
  JCameraCaptureMetaData_AeState = interface(JEnum)
    ['{A54AFE57-FCEF-4D51-9E83-DE4329DE13A3}']
  end;
  TJCameraCaptureMetaData_AeState = class(TJavaGenericImport<JCameraCaptureMetaData_AeStateClass, JCameraCaptureMetaData_AeState>) end;

  JCameraCaptureMetaData_AfModeClass = interface(JEnumClass)
    ['{1FDC79A1-2603-4742-91C2-B053177DD536}']
    {class} function _GetOFF: JCameraCaptureMetaData_AfMode; cdecl;
    {class} function _GetON_CONTINUOUS_AUTO: JCameraCaptureMetaData_AfMode; cdecl;
    {class} function _GetON_MANUAL_AUTO: JCameraCaptureMetaData_AfMode; cdecl;
    {class} function _GetUNKNOWN: JCameraCaptureMetaData_AfMode; cdecl;
    {class} function valueOf(string_: JString): JCameraCaptureMetaData_AfMode; cdecl;
    {class} function values: TJavaObjectArray<JCameraCaptureMetaData_AfMode>; cdecl;
    {class} property OFF: JCameraCaptureMetaData_AfMode read _GetOFF;
    {class} property ON_CONTINUOUS_AUTO: JCameraCaptureMetaData_AfMode read _GetON_CONTINUOUS_AUTO;
    {class} property ON_MANUAL_AUTO: JCameraCaptureMetaData_AfMode read _GetON_MANUAL_AUTO;
    {class} property UNKNOWN: JCameraCaptureMetaData_AfMode read _GetUNKNOWN;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraCaptureMetaData$AfMode')]
  JCameraCaptureMetaData_AfMode = interface(JEnum)
    ['{5306656A-DE6C-4A1E-94D7-A904553D6C19}']
  end;
  TJCameraCaptureMetaData_AfMode = class(TJavaGenericImport<JCameraCaptureMetaData_AfModeClass, JCameraCaptureMetaData_AfMode>) end;

  JCameraCaptureMetaData_AfStateClass = interface(JEnumClass)
    ['{2BC214B9-98FE-49A0-9EDF-F9C2D72FFD18}']
    {class} function _GetFOCUSED: JCameraCaptureMetaData_AfState; cdecl;
    {class} function _GetINACTIVE: JCameraCaptureMetaData_AfState; cdecl;
    {class} function _GetLOCKED_FOCUSED: JCameraCaptureMetaData_AfState; cdecl;
    {class} function _GetLOCKED_NOT_FOCUSED: JCameraCaptureMetaData_AfState; cdecl;
    {class} function _GetSCANNING: JCameraCaptureMetaData_AfState; cdecl;
    {class} function _GetUNKNOWN: JCameraCaptureMetaData_AfState; cdecl;
    {class} function valueOf(string_: JString): JCameraCaptureMetaData_AfState; cdecl;
    {class} function values: TJavaObjectArray<JCameraCaptureMetaData_AfState>; cdecl;
    {class} property FOCUSED: JCameraCaptureMetaData_AfState read _GetFOCUSED;
    {class} property INACTIVE: JCameraCaptureMetaData_AfState read _GetINACTIVE;
    {class} property LOCKED_FOCUSED: JCameraCaptureMetaData_AfState read _GetLOCKED_FOCUSED;
    {class} property LOCKED_NOT_FOCUSED: JCameraCaptureMetaData_AfState read _GetLOCKED_NOT_FOCUSED;
    {class} property SCANNING: JCameraCaptureMetaData_AfState read _GetSCANNING;
    {class} property UNKNOWN: JCameraCaptureMetaData_AfState read _GetUNKNOWN;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraCaptureMetaData$AfState')]
  JCameraCaptureMetaData_AfState = interface(JEnum)
    ['{26C60095-D001-4CB4-99FD-BC28CA8F3D10}']
  end;
  TJCameraCaptureMetaData_AfState = class(TJavaGenericImport<JCameraCaptureMetaData_AfStateClass, JCameraCaptureMetaData_AfState>) end;

  JCameraCaptureMetaData_AwbStateClass = interface(JEnumClass)
    ['{486A729B-D44B-458F-8F61-000AA28147F2}']
    {class} function _GetCONVERGED: JCameraCaptureMetaData_AwbState; cdecl;
    {class} function _GetINACTIVE: JCameraCaptureMetaData_AwbState; cdecl;
    {class} function _GetLOCKED: JCameraCaptureMetaData_AwbState; cdecl;
    {class} function _GetMETERING: JCameraCaptureMetaData_AwbState; cdecl;
    {class} function _GetUNKNOWN: JCameraCaptureMetaData_AwbState; cdecl;
    {class} function valueOf(string_: JString): JCameraCaptureMetaData_AwbState; cdecl;
    {class} function values: TJavaObjectArray<JCameraCaptureMetaData_AwbState>; cdecl;
    {class} property CONVERGED: JCameraCaptureMetaData_AwbState read _GetCONVERGED;
    {class} property INACTIVE: JCameraCaptureMetaData_AwbState read _GetINACTIVE;
    {class} property LOCKED: JCameraCaptureMetaData_AwbState read _GetLOCKED;
    {class} property METERING: JCameraCaptureMetaData_AwbState read _GetMETERING;
    {class} property UNKNOWN: JCameraCaptureMetaData_AwbState read _GetUNKNOWN;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraCaptureMetaData$AwbState')]
  JCameraCaptureMetaData_AwbState = interface(JEnum)
    ['{209460B4-8EA1-471C-A376-9A570B2D488D}']
  end;
  TJCameraCaptureMetaData_AwbState = class(TJavaGenericImport<JCameraCaptureMetaData_AwbStateClass, JCameraCaptureMetaData_AwbState>) end;

  JCameraCaptureMetaData_FlashStateClass = interface(JEnumClass)
    ['{0334F66A-4086-482C-8A30-CE74E8476D02}']
    {class} function _GetFIRED: JCameraCaptureMetaData_FlashState; cdecl;
    {class} function _GetNONE: JCameraCaptureMetaData_FlashState; cdecl;
    {class} function _GetREADY: JCameraCaptureMetaData_FlashState; cdecl;
    {class} function _GetUNKNOWN: JCameraCaptureMetaData_FlashState; cdecl;
    {class} function valueOf(string_: JString): JCameraCaptureMetaData_FlashState; cdecl;
    {class} function values: TJavaObjectArray<JCameraCaptureMetaData_FlashState>; cdecl;
    {class} property FIRED: JCameraCaptureMetaData_FlashState read _GetFIRED;
    {class} property NONE: JCameraCaptureMetaData_FlashState read _GetNONE;
    {class} property READY: JCameraCaptureMetaData_FlashState read _GetREADY;
    {class} property UNKNOWN: JCameraCaptureMetaData_FlashState read _GetUNKNOWN;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraCaptureMetaData$FlashState')]
  JCameraCaptureMetaData_FlashState = interface(JEnum)
    ['{E24E0453-D540-4C7E-9876-4AF11332A094}']
  end;
  TJCameraCaptureMetaData_FlashState = class(TJavaGenericImport<JCameraCaptureMetaData_FlashStateClass, JCameraCaptureMetaData_FlashState>) end;

  JCameraCaptureResultClass = interface(IJavaClass)
    ['{B355ADFB-D828-4328-A8FC-2EE26F647E91}']
  end;

  [JavaSignature('androidx/camera/core/impl/CameraCaptureResult')]
  JCameraCaptureResult = interface(IJavaInstance)
    ['{7321957D-05D4-42BC-A39A-179A33B75488}']
    function getAeState: JCameraCaptureMetaData_AeState; cdecl;
    function getAfMode: JCameraCaptureMetaData_AfMode; cdecl;
    function getAfState: JCameraCaptureMetaData_AfState; cdecl;
    function getAwbState: JCameraCaptureMetaData_AwbState; cdecl;
    function getFlashState: JCameraCaptureMetaData_FlashState; cdecl;
    function getTagBundle: JTagBundle; cdecl;
    function getTimestamp: Int64; cdecl;
    procedure populateExifData(builder: JExifData_Builder); cdecl;
  end;
  TJCameraCaptureResult = class(TJavaGenericImport<JCameraCaptureResultClass, JCameraCaptureResult>) end;

  JCameraCaptureCallbackClass = interface(JObjectClass)
    ['{D7C4963B-C99F-4EA7-ACE0-F8B0B969DB66}']
    {class} function init: JCameraCaptureCallback; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraCaptureCallback')]
  JCameraCaptureCallback = interface(JObject)
    ['{6CA87231-5E38-4753-9AEF-5B851B0C9B0D}']
    procedure onCaptureCancelled; cdecl;
    procedure onCaptureCompleted(cameraCaptureResult: JCameraCaptureResult); cdecl;
    procedure onCaptureFailed(cameraCaptureFailure: JCameraCaptureFailure); cdecl;
  end;
  TJCameraCaptureCallback = class(TJavaGenericImport<JCameraCaptureCallbackClass, JCameraCaptureCallback>) end;

  JUseCaseConfigFactory_CaptureTypeClass = interface(JEnumClass)
    ['{02EE6F4F-2755-4A1A-9BD3-42AB4601D40D}']
    {class} function _GetIMAGE_ANALYSIS: JUseCaseConfigFactory_CaptureType; cdecl;
    {class} function _GetIMAGE_CAPTURE: JUseCaseConfigFactory_CaptureType; cdecl;
    {class} function _GetPREVIEW: JUseCaseConfigFactory_CaptureType; cdecl;
    {class} function _GetVIDEO_CAPTURE: JUseCaseConfigFactory_CaptureType; cdecl;
    {class} function valueOf(string_: JString): JUseCaseConfigFactory_CaptureType; cdecl;
    {class} function values: TJavaObjectArray<JUseCaseConfigFactory_CaptureType>; cdecl;
    {class} property IMAGE_ANALYSIS: JUseCaseConfigFactory_CaptureType read _GetIMAGE_ANALYSIS;
    {class} property IMAGE_CAPTURE: JUseCaseConfigFactory_CaptureType read _GetIMAGE_CAPTURE;
    {class} property PREVIEW: JUseCaseConfigFactory_CaptureType read _GetPREVIEW;
    {class} property VIDEO_CAPTURE: JUseCaseConfigFactory_CaptureType read _GetVIDEO_CAPTURE;
  end;

  [JavaSignature('androidx/camera/core/impl/UseCaseConfigFactory$CaptureType')]
  JUseCaseConfigFactory_CaptureType = interface(JEnum)
    ['{B79FB85D-6F7A-4689-9CB6-736D501B1652}']
  end;
  TJUseCaseConfigFactory_CaptureType = class(TJavaGenericImport<JUseCaseConfigFactory_CaptureTypeClass, JUseCaseConfigFactory_CaptureType>) end;

  JUseCaseConfigFactoryClass = interface(IJavaClass)
    ['{98A8F059-766C-4950-9E00-3EA10033A348}']
  end;

  [JavaSignature('androidx/camera/core/impl/UseCaseConfigFactory')]
  JUseCaseConfigFactory = interface(IJavaInstance)
    ['{5D53E5BF-CD0E-487F-9867-F6DDB54DFF63}']
    function getConfig(captureType: JUseCaseConfigFactory_CaptureType): Jimpl_Config; cdecl;
  end;
  TJUseCaseConfigFactory = class(TJavaGenericImport<JUseCaseConfigFactoryClass, JUseCaseConfigFactory>) end;

  JCameraFilterClass = interface(IJavaClass)
    ['{871908F3-74E6-4811-893F-49D15AB4426E}']
  end;

  [JavaSignature('androidx/camera/core/CameraFilter')]
  JCameraFilter = interface(IJavaInstance)
    ['{B8561C46-3695-47AA-938E-642A4BD79392}']
    function filter(list: JList): JList; cdecl;
  end;
  TJCameraFilter = class(TJavaGenericImport<JCameraFilterClass, JCameraFilter>) end;

  JConfig_OptionMatcherClass = interface(IJavaClass)
    ['{6329CDD1-02FE-4E5E-85DB-C763841EAF00}']
  end;

  [JavaSignature('androidx/camera/core/impl/Config$OptionMatcher')]
  JConfig_OptionMatcher = interface(IJavaInstance)
    ['{BDE9F087-9531-4D54-802E-48E81EFC1F6D}']
    function onOptionMatched(option: JConfig_Option): Boolean; cdecl;
  end;
  TJConfig_OptionMatcher = class(TJavaGenericImport<JConfig_OptionMatcherClass, JConfig_OptionMatcher>) end;

  JConfig_OptionPriorityClass = interface(JEnumClass)
    ['{52D96C22-006A-4948-84AC-F2F694C4515A}']
    {class} function _GetALWAYS_OVERRIDE: JConfig_OptionPriority; cdecl;
    {class} function _GetOPTIONAL: JConfig_OptionPriority; cdecl;
    {class} function _GetREQUIRED: JConfig_OptionPriority; cdecl;
    {class} function valueOf(string_: JString): JConfig_OptionPriority; cdecl;
    {class} function values: TJavaObjectArray<JConfig_OptionPriority>; cdecl;
    {class} property ALWAYS_OVERRIDE: JConfig_OptionPriority read _GetALWAYS_OVERRIDE;
    {class} property OPTIONAL: JConfig_OptionPriority read _GetOPTIONAL;
    {class} property REQUIRED: JConfig_OptionPriority read _GetREQUIRED;
  end;

  [JavaSignature('androidx/camera/core/impl/Config$OptionPriority')]
  JConfig_OptionPriority = interface(JEnum)
    ['{7BB78DF2-27BF-41A3-AE2D-E640D8FA1710}']
  end;
  TJConfig_OptionPriority = class(TJavaGenericImport<JConfig_OptionPriorityClass, JConfig_OptionPriority>) end;

  JConfig_OptionClass = interface(JObjectClass)
    ['{9659C3C9-EAF1-4AEA-BA13-F480F9E914A3}']
    {class} function create(string_: JString; class_: Jlang_Class): JConfig_Option; cdecl; overload;
    {class} function create(string_: JString; class_: Jlang_Class; object_: JObject): JConfig_Option; cdecl; overload;
    {class} function init: JConfig_Option; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/Config$Option')]
  JConfig_Option = interface(JObject)
    ['{C6E5169D-E194-4B84-84C8-3473E3C22442}']
    function getId: JString; cdecl;
    function getToken: JObject; cdecl;
    function getValueClass: Jlang_Class; cdecl;
  end;
  TJConfig_Option = class(TJavaGenericImport<JConfig_OptionClass, JConfig_Option>) end;

  Jimpl_ConfigClass = interface(IJavaClass)
    ['{58AADED4-3B0C-4B06-AC5A-278F94B53674}']
    {class} function hasConflict(optionPriority: JConfig_OptionPriority; optionPriority1: JConfig_OptionPriority): Boolean; cdecl;
    {class} function mergeConfigs(config: Jimpl_Config; config1: Jimpl_Config): Jimpl_Config; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/Config')]
  Jimpl_Config = interface(IJavaInstance)
    ['{DC3C342D-FA4E-4724-B347-74B66DC26F8E}']
    function containsOption(option: JConfig_Option): Boolean; cdecl;
    procedure findOptions(string_: JString; optionMatcher: JConfig_OptionMatcher); cdecl;
    function getOptionPriority(option: JConfig_Option): JConfig_OptionPriority; cdecl;
    function getPriorities(option: JConfig_Option): JSet; cdecl;
    function listOptions: JSet; cdecl;
    //*** function retrieveOption(option: JConfig_Option): J; cdecl; overload;
    //*** function retrieveOption(option: JConfig_Option; valueT: J): J; cdecl; overload;
    //*** function retrieveOptionWithPriority(option: JConfig_Option; optionPriority: JConfig_OptionPriority): J; cdecl;
  end;
  TJimpl_Config = class(TJavaGenericImport<Jimpl_ConfigClass, Jimpl_Config>) end;

  JReadableConfigClass = interface(Jimpl_ConfigClass)
    ['{0447CC9B-C59D-4B5A-BD30-9A402EE57661}']
  end;

  [JavaSignature('androidx/camera/core/impl/ReadableConfig')]
  JReadableConfig = interface(Jimpl_Config)
    ['{5AE13905-6213-412D-A8CF-680AFFD46574}']
    function containsOption(option: JConfig_Option): Boolean; cdecl;
    procedure findOptions(string_: JString; optionMatcher: JConfig_OptionMatcher); cdecl;
    function getConfig: Jimpl_Config; cdecl;
    function getOptionPriority(option: JConfig_Option): JConfig_OptionPriority; cdecl;
    function getPriorities(option: JConfig_Option): JSet; cdecl;
    function listOptions: JSet; cdecl;
    //*** function retrieveOption(option: JConfig_Option): J; cdecl; overload;
    //*** function retrieveOption(option: JConfig_Option; valueT: J): J; cdecl; overload;
    //*** function retrieveOptionWithPriority(option: JConfig_Option; optionPriority: JConfig_OptionPriority): J; cdecl;
  end;
  TJReadableConfig = class(TJavaGenericImport<JReadableConfigClass, JReadableConfig>) end;

  JTargetConfigClass = interface(JReadableConfigClass)
    ['{C59D03B6-64AB-4638-BF13-3CCBADCCD8D5}']
    {class} function _GetOPTION_TARGET_CLASS: JConfig_Option; cdecl;
    {class} function _GetOPTION_TARGET_NAME: JConfig_Option; cdecl;
    {class} function getTargetClass(class_: Jlang_Class): Jlang_Class; cdecl; overload;
    {class} property OPTION_TARGET_CLASS: JConfig_Option read _GetOPTION_TARGET_CLASS;
    {class} property OPTION_TARGET_NAME: JConfig_Option read _GetOPTION_TARGET_NAME;
  end;

  [JavaSignature('androidx/camera/core/internal/TargetConfig')]
  JTargetConfig = interface(JReadableConfig)
    ['{71D9B24A-6E4D-47E3-B99E-786336704D2B}']
    function getTargetClass: Jlang_Class; cdecl; overload;
    function getTargetName: JString; cdecl; overload;
    function getTargetName(string_: JString): JString; cdecl; overload;
  end;
  TJTargetConfig = class(TJavaGenericImport<JTargetConfigClass, JTargetConfig>) end;

  JCameraThreadConfigClass = interface(JObjectClass)
    ['{A0E559DB-FE12-4021-9E1D-28DB8997D914}']
    {class} function create(executor: JExecutor; handler: JHandler): JCameraThreadConfig; cdecl;
    {class} function init: JCameraThreadConfig; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraThreadConfig')]
  JCameraThreadConfig = interface(JObject)
    ['{6540B6A4-C31C-420E-B7C0-FBE3B5A53F35}']
    function getCameraExecutor: JExecutor; cdecl;
    function getSchedulerHandler: JHandler; cdecl;
  end;
  TJCameraThreadConfig = class(TJavaGenericImport<JCameraThreadConfigClass, JCameraThreadConfig>) end;

  JCameraFactoryClass = interface(IJavaClass)
    ['{C31B65C9-38DB-4D20-AA3C-9EDB3BE9FD68}']
  end;

  [JavaSignature('androidx/camera/core/impl/CameraFactory')]
  JCameraFactory = interface(IJavaInstance)
    ['{0FCA694F-F121-4FEA-BD3D-0C42743A7B90}']
    function getAvailableCameraIds: JSet; cdecl;
    function getCamera(string_: JString): JCameraInternal; cdecl;
    function getCameraManager: JObject; cdecl;
  end;
  TJCameraFactory = class(TJavaGenericImport<JCameraFactoryClass, JCameraFactory>) end;

  JCameraFactory_ProviderClass = interface(IJavaClass)
    ['{E3E8FAB4-03D3-4428-B024-40708302AA49}']
  end;

  [JavaSignature('androidx/camera/core/impl/CameraFactory$Provider')]
  JCameraFactory_Provider = interface(IJavaInstance)
    ['{026F1AAA-CDDD-4750-8EDF-AB4231EBC86A}']
    function newInstance(context: JContext; cameraThreadConfig: JCameraThreadConfig; cameraSelector: JCameraSelector): JCameraFactory; cdecl;
  end;
  TJCameraFactory_Provider = class(TJavaGenericImport<JCameraFactory_ProviderClass, JCameraFactory_Provider>) end;

  JSurfaceConfig_ConfigSizeClass = interface(JEnumClass)
    ['{91EBF0D0-BBA0-4879-B23D-DE1ED8E92987}']
    {class} function _GetANALYSIS: JSurfaceConfig_ConfigSize; cdecl;
    {class} function _GetMAXIMUM: JSurfaceConfig_ConfigSize; cdecl;
    {class} function _GetNOT_SUPPORT: JSurfaceConfig_ConfigSize; cdecl;
    {class} function _GetPREVIEW: JSurfaceConfig_ConfigSize; cdecl;
    {class} function _GetRECORD: JSurfaceConfig_ConfigSize; cdecl;
    {class} function valueOf(string_: JString): JSurfaceConfig_ConfigSize; cdecl;
    {class} function values: TJavaObjectArray<JSurfaceConfig_ConfigSize>; cdecl;//Deprecated
    {class} property ANALYSIS: JSurfaceConfig_ConfigSize read _GetANALYSIS;
    {class} property MAXIMUM: JSurfaceConfig_ConfigSize read _GetMAXIMUM;
    {class} property NOT_SUPPORT: JSurfaceConfig_ConfigSize read _GetNOT_SUPPORT;
    {class} property PREVIEW: JSurfaceConfig_ConfigSize read _GetPREVIEW;
    {class} property &RECORD: JSurfaceConfig_ConfigSize read _GetRECORD;
  end;

  [JavaSignature('androidx/camera/core/impl/SurfaceConfig$ConfigSize')]
  JSurfaceConfig_ConfigSize = interface(JEnum)
    ['{F869C8E7-42BA-4FF5-86AA-D5197A9A344E}']
  end;
  TJSurfaceConfig_ConfigSize = class(TJavaGenericImport<JSurfaceConfig_ConfigSizeClass, JSurfaceConfig_ConfigSize>) end;

  JSurfaceConfig_ConfigTypeClass = interface(JEnumClass)
    ['{0D4CFDB0-35F7-4434-9040-876AD3A081B3}']
    {class} function _GetJPEG: JSurfaceConfig_ConfigType; cdecl;
    {class} function _GetPRIV: JSurfaceConfig_ConfigType; cdecl;
    {class} function _GetRAW: JSurfaceConfig_ConfigType; cdecl;
    {class} function _GetYUV: JSurfaceConfig_ConfigType; cdecl;
    {class} function valueOf(string_: JString): JSurfaceConfig_ConfigType; cdecl;
    {class} function values: TJavaObjectArray<JSurfaceConfig_ConfigType>; cdecl;//Deprecated
    {class} property JPEG: JSurfaceConfig_ConfigType read _GetJPEG;
    {class} property PRIV: JSurfaceConfig_ConfigType read _GetPRIV;
    {class} property RAW: JSurfaceConfig_ConfigType read _GetRAW;
    {class} property YUV: JSurfaceConfig_ConfigType read _GetYUV;
  end;

  [JavaSignature('androidx/camera/core/impl/SurfaceConfig$ConfigType')]
  JSurfaceConfig_ConfigType = interface(JEnum)
    ['{A94B5E21-5965-4487-8382-8D6EA45490CE}']
  end;
  TJSurfaceConfig_ConfigType = class(TJavaGenericImport<JSurfaceConfig_ConfigTypeClass, JSurfaceConfig_ConfigType>) end;

  JSurfaceConfigClass = interface(JObjectClass)
    ['{0B5D46D5-2AE5-4422-BF18-32C6C2D121F4}']
    {class} function create(configType: JSurfaceConfig_ConfigType; configSize: JSurfaceConfig_ConfigSize): JSurfaceConfig; cdecl;
    {class} function init: JSurfaceConfig; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/SurfaceConfig')]
  JSurfaceConfig = interface(JObject)
    ['{63B6BEDE-32D4-4258-9C21-228A0BBD7496}']
    function getConfigSize: JSurfaceConfig_ConfigSize; cdecl;
    function getConfigType: JSurfaceConfig_ConfigType; cdecl;
    function isSupported(surfaceConfig: JSurfaceConfig): Boolean; cdecl;
  end;
  TJSurfaceConfig = class(TJavaGenericImport<JSurfaceConfigClass, JSurfaceConfig>) end;

  JCameraDeviceSurfaceManagerClass = interface(IJavaClass)
    ['{C9A873E9-7944-4D14-AF71-F7F444586FA7}']
  end;

  [JavaSignature('androidx/camera/core/impl/CameraDeviceSurfaceManager')]
  JCameraDeviceSurfaceManager = interface(IJavaInstance)
    ['{B6591356-A7F1-4C52-9F67-41DC4661B180}']
    function checkSupported(string_: JString; list: JList): Boolean; cdecl;
    function getSuggestedResolutions(string_: JString; list: JList; list1: JList): JMap; cdecl;
    function transformSurfaceConfig(string_: JString; i: Integer; size: Jutil_Size): JSurfaceConfig; cdecl;
  end;
  TJCameraDeviceSurfaceManager = class(TJavaGenericImport<JCameraDeviceSurfaceManagerClass, JCameraDeviceSurfaceManager>) end;

  JCameraDeviceSurfaceManager_ProviderClass = interface(IJavaClass)
    ['{56590B7F-2AB0-49B4-81B6-C3C19EE6844B}']
  end;

  [JavaSignature('androidx/camera/core/impl/CameraDeviceSurfaceManager$Provider')]
  JCameraDeviceSurfaceManager_Provider = interface(IJavaInstance)
    ['{75647A88-FAB7-4176-AC94-C9C24B931020}']
    function newInstance(context: JContext; object_: JObject; set_: JSet): JCameraDeviceSurfaceManager; cdecl;
  end;
  TJCameraDeviceSurfaceManager_Provider = class(TJavaGenericImport<JCameraDeviceSurfaceManager_ProviderClass, JCameraDeviceSurfaceManager_Provider>) end;

  JUseCaseConfigFactory_ProviderClass = interface(IJavaClass)
    ['{EFECEDC4-86BA-4082-A4DB-C9009E7ECB44}']
  end;

  [JavaSignature('androidx/camera/core/impl/UseCaseConfigFactory$Provider')]
  JUseCaseConfigFactory_Provider = interface(IJavaInstance)
    ['{B4FC489A-03BC-47FF-AC02-D3A62E84FF79}']
    function newInstance(context: JContext): JUseCaseConfigFactory; cdecl;
  end;
  TJUseCaseConfigFactory_Provider = class(TJavaGenericImport<JUseCaseConfigFactory_ProviderClass, JUseCaseConfigFactory_Provider>) end;

  JTargetConfig_BuilderClass = interface(IJavaClass)
    ['{1CA92F52-CF1B-4F45-BA5F-317962C21200}']
  end;

  [JavaSignature('androidx/camera/core/internal/TargetConfig$Builder')]
  JTargetConfig_Builder = interface(IJavaInstance)
    ['{A71B92B4-85FC-4024-9F17-9C15DA84ED85}']
    function setTargetClass(class_: Jlang_Class): JObject; cdecl;
    function setTargetName(string_: JString): JObject; cdecl;
  end;
  TJTargetConfig_Builder = class(TJavaGenericImport<JTargetConfig_BuilderClass, JTargetConfig_Builder>) end;

  JCameraXConfigClass = interface(JTargetConfigClass)
    ['{49DB71AC-1DD4-4E18-8B64-4F2C00D44219}']
    {class} function _GetOPTION_CAMERA_FACTORY_PROVIDER: JConfig_Option; cdecl;
    {class} property OPTION_CAMERA_FACTORY_PROVIDER: JConfig_Option read _GetOPTION_CAMERA_FACTORY_PROVIDER;
  end;

  [JavaSignature('androidx/camera/core/CameraXConfig')]
  JCameraXConfig = interface(JTargetConfig)
    ['{711C12C0-B411-4CA3-A353-60D3FC920179}']
    function getAvailableCamerasLimiter(cameraSelector: JCameraSelector): JCameraSelector; cdecl;
    function getCameraExecutor(executor: JExecutor): JExecutor; cdecl;
    function getCameraFactoryProvider(provider: JCameraFactory_Provider): JCameraFactory_Provider; cdecl;
    function getConfig: Jimpl_Config; cdecl;
    function getDeviceSurfaceManagerProvider(provider: JCameraDeviceSurfaceManager_Provider): JCameraDeviceSurfaceManager_Provider; cdecl;
    function getMinimumLoggingLevel: Integer; cdecl;
    function getSchedulerHandler(handler: JHandler): JHandler; cdecl;
    function getUseCaseConfigFactoryProvider(provider: JUseCaseConfigFactory_Provider): JUseCaseConfigFactory_Provider; cdecl;
  end;
  TJCameraXConfig = class(TJavaGenericImport<JCameraXConfigClass, JCameraXConfig>) end;

  JCameraConfigClass = interface(JReadableConfigClass)
    ['{0B048682-97EA-4E6F-9BDD-10F1CFD5CD60}']
    {class} function _GetOPTION_CAMERA_FILTER: JConfig_Option; cdecl;
    {class} function _GetOPTION_USECASE_CONFIG_FACTORY: JConfig_Option; cdecl;
    {class} function getCameraFilter: JCameraFilter; cdecl;
    {class} property OPTION_CAMERA_FILTER: JConfig_Option read _GetOPTION_CAMERA_FILTER;
    {class} property OPTION_USECASE_CONFIG_FACTORY: JConfig_Option read _GetOPTION_USECASE_CONFIG_FACTORY;
  end;

  JCameraXConfig_BuilderClass = interface(JTargetConfig_BuilderClass)
    ['{EE32D118-C428-4CEE-825A-DBCFD43893AA}']
    {class} function fromConfig(cameraXConfig: JCameraXConfig): JCameraXConfig_Builder; cdecl;
    {class} function init: JCameraXConfig_Builder; cdecl;//Deprecated
  end;

  [JavaSignature('androidx/camera/core/CameraXConfig$Builder')]
  JCameraXConfig_Builder = interface(JTargetConfig_Builder)
    ['{F4B932DC-9B27-4E5D-95F1-BC101C842169}']
    function build: JCameraXConfig; cdecl;
    function setAvailableCamerasLimiter(cameraSelector: JCameraSelector): JCameraXConfig_Builder; cdecl;
    function setCameraExecutor(executor: JExecutor): JCameraXConfig_Builder; cdecl;
    function setCameraFactoryProvider(provider: JCameraFactory_Provider): JCameraXConfig_Builder; cdecl;
    function setDeviceSurfaceManagerProvider(provider: JCameraDeviceSurfaceManager_Provider): JCameraXConfig_Builder; cdecl;
    function setMinimumLoggingLevel(i: Integer): JCameraXConfig_Builder; cdecl;
    function setSchedulerHandler(handler: JHandler): JCameraXConfig_Builder; cdecl;
    function setTargetClass(class_: Jlang_Class): JCameraXConfig_Builder; cdecl;
    function setTargetName(string_: JString): JCameraXConfig_Builder; cdecl;
    function setUseCaseConfigFactoryProvider(provider: JUseCaseConfigFactory_Provider): JCameraXConfig_Builder; cdecl;
  end;
  TJCameraXConfig_Builder = class(TJavaGenericImport<JCameraXConfig_BuilderClass, JCameraXConfig_Builder>) end;

  JCameraXConfig_ProviderClass = interface(IJavaClass)
    ['{BF4E09EC-7F6D-41FE-9917-50787E722EDD}']
  end;

  [JavaSignature('androidx/camera/core/CameraXConfig$Provider')]
  JCameraXConfig_Provider = interface(IJavaInstance)
    ['{41B3AC4F-D22A-404D-999E-6D012FCFE5CF}']
    function getCameraXConfig: JCameraXConfig; cdecl;
  end;
  TJCameraXConfig_Provider = class(TJavaGenericImport<JCameraXConfig_ProviderClass, JCameraXConfig_Provider>) end;

  [JavaSignature('androidx/camera/core/impl/CameraConfig')]
  JCameraConfig = interface(JReadableConfig)
    ['{826C96E1-292E-451B-80E8-E7ACAAC33A12}']
    function getUseCaseConfigFactory: JUseCaseConfigFactory; cdecl;
  end;
  TJCameraConfig = class(TJavaGenericImport<JCameraConfigClass, JCameraConfig>) end;

  JCameraConfig_BuilderClass = interface(IJavaClass)
    ['{BE7CB8FA-E9B6-4CB7-8951-822C7F5C06DF}']
  end;

  [JavaSignature('androidx/camera/core/impl/CameraConfig$Builder')]
  JCameraConfig_Builder = interface(IJavaInstance)
    ['{07BE4B6A-D094-4D51-A588-8B44B203C669}']
    function setCameraFilter(cameraFilter: JCameraFilter): JObject; cdecl;
    function setUseCaseConfigFactory(useCaseConfigFactory: JUseCaseConfigFactory): JObject; cdecl;
  end;
  TJCameraConfig_Builder = class(TJavaGenericImport<JCameraConfig_BuilderClass, JCameraConfig_Builder>) end;

  JExposureStateClass = interface(IJavaClass)
    ['{A95B7FC9-FB3F-4B3D-A77A-466A3CED77E8}']
  end;

  [JavaSignature('androidx/camera/core/ExposureState')]
  JExposureState = interface(IJavaInstance)
    ['{EE0B94A5-508A-4892-8C04-5F9C2A0591BE}']
    function getExposureCompensationIndex: Integer; cdecl;
    function getExposureCompensationRange: JRange; cdecl;
    function getExposureCompensationStep: JRational; cdecl;
    function isExposureCompensationSupported: Boolean; cdecl;
  end;
  TJExposureState = class(TJavaGenericImport<JExposureStateClass, JExposureState>) end;

  JFocusMeteringActionClass = interface(JObjectClass)
    ['{38E07BE8-8676-4988-AC15-BCD99E4C27C1}']
    {class} function _GetFLAG_AE: Integer; cdecl;
    {class} function _GetFLAG_AF: Integer; cdecl;
    {class} function _GetFLAG_AWB: Integer; cdecl;
    {class} property FLAG_AE: Integer read _GetFLAG_AE;
    {class} property FLAG_AF: Integer read _GetFLAG_AF;
    {class} property FLAG_AWB: Integer read _GetFLAG_AWB;
  end;

  [JavaSignature('androidx/camera/core/FocusMeteringAction')]
  JFocusMeteringAction = interface(JObject)
    ['{13B718A8-C78D-440A-90EF-86A45E0FBB8D}']
    function getAutoCancelDurationInMillis: Int64; cdecl;
    function getMeteringPointsAe: JList; cdecl;
    function getMeteringPointsAf: JList; cdecl;
    function getMeteringPointsAwb: JList; cdecl;
    function isAutoCancelEnabled: Boolean; cdecl;
  end;
  TJFocusMeteringAction = class(TJavaGenericImport<JFocusMeteringActionClass, JFocusMeteringAction>) end;

  JFocusMeteringAction_BuilderClass = interface(JObjectClass)
    ['{AF195FF7-7F37-4D90-BDA5-1CCE2BA63EB9}']
    {class} function init(meteringPoint: JMeteringPoint): JFocusMeteringAction_Builder; cdecl; overload;
    {class} function init(meteringPoint: JMeteringPoint; i: Integer): JFocusMeteringAction_Builder; cdecl; overload;
  end;

  [JavaSignature('androidx/camera/core/FocusMeteringAction$Builder')]
  JFocusMeteringAction_Builder = interface(JObject)
    ['{EE6C33D6-6483-4FAE-A7CB-A4B659D83150}']
    function addPoint(meteringPoint: JMeteringPoint): JFocusMeteringAction_Builder; cdecl; overload;
    function addPoint(meteringPoint: JMeteringPoint; i: Integer): JFocusMeteringAction_Builder; cdecl; overload;
    function build: JFocusMeteringAction; cdecl;
    function disableAutoCancel: JFocusMeteringAction_Builder; cdecl;
    function setAutoCancelDuration(l: Int64; timeUnit: JTimeUnit): JFocusMeteringAction_Builder; cdecl;
  end;
  TJFocusMeteringAction_Builder = class(TJavaGenericImport<JFocusMeteringAction_BuilderClass, JFocusMeteringAction_Builder>) end;

  JFocusMeteringAction_MeteringModeClass = interface(JAnnotationClass)
    ['{CB17A5B0-63D2-4649-88D2-104F32E85FC8}']
  end;

  [JavaSignature('androidx/camera/core/FocusMeteringAction$MeteringMode')]
  JFocusMeteringAction_MeteringMode = interface(JAnnotation)
    ['{F2D2CEBC-25D1-476E-B76E-B6492068AAC6}']
  end;
  TJFocusMeteringAction_MeteringMode = class(TJavaGenericImport<JFocusMeteringAction_MeteringModeClass, JFocusMeteringAction_MeteringMode>) end;

  JFocusMeteringResultClass = interface(JObjectClass)
    ['{C05F3687-5E91-48C6-8187-3D38F3D4C845}']
    {class} function create(b: Boolean): JFocusMeteringResult; cdecl;
    {class} function emptyInstance: JFocusMeteringResult; cdecl;
  end;

  [JavaSignature('androidx/camera/core/FocusMeteringResult')]
  JFocusMeteringResult = interface(JObject)
    ['{C1CE2E9D-8810-4FCC-9FE0-BA5BBDB1FF82}']
    function isFocusSuccessful: Boolean; cdecl;
  end;
  TJFocusMeteringResult = class(TJavaGenericImport<JFocusMeteringResultClass, JFocusMeteringResult>) end;

  Jcore_CameraClass = interface(IJavaClass)
    ['{61958830-FC21-4562-8259-693CEB0B9EA0}']
  end;

  [JavaSignature('androidx/camera/core/Camera')]
  Jcore_Camera = interface(IJavaInstance)
    ['{384DC1FC-6200-4731-9CE6-8D13DC1B13A0}']
    function getCameraControl: JCameraControl; cdecl;
    function getCameraInfo: JCameraInfo; cdecl;
    function getCameraInternals: JLinkedHashSet; cdecl;
    function getExtendedConfig: JCameraConfig; cdecl;
    procedure setExtendedConfig(cameraConfig: JCameraConfig); cdecl;
  end;
  TJcore_Camera = class(TJavaGenericImport<Jcore_CameraClass, Jcore_Camera>) end;

  JCameraUseCaseAdapterClass = interface(Jcore_CameraClass)
    ['{B4A3D8AD-2B00-4271-B040-AB04B1C4E63A}']
    {class} function generateCameraId(linkedHashSet: JLinkedHashSet): JCameraUseCaseAdapter_CameraId; cdecl;
    {class} function init(linkedHashSet: JLinkedHashSet; cameraDeviceSurfaceManager: JCameraDeviceSurfaceManager; useCaseConfigFactory: JUseCaseConfigFactory): JCameraUseCaseAdapter; cdecl;//Deprecated
  end;

  [JavaSignature('androidx/camera/core/internal/CameraUseCaseAdapter')]
  JCameraUseCaseAdapter = interface(Jcore_Camera)
    ['{1292C6AC-9947-4172-9CF1-AA2C02D58504}']
    procedure addUseCases(collection: JCollection); cdecl;
    procedure attachUseCases; cdecl;
    procedure checkAttachUseCases(list: JList); cdecl;
    procedure detachUseCases; cdecl;
    function getCameraControl: JCameraControl; cdecl;
    function getCameraId: JCameraUseCaseAdapter_CameraId; cdecl;
    function getCameraInfo: JCameraInfo; cdecl;
    function getCameraInternals: JLinkedHashSet; cdecl;
    function getExtendedConfig: JCameraConfig; cdecl;
    function getUseCases: JList; cdecl;
    function isEquivalent(cameraUseCaseAdapter: JCameraUseCaseAdapter): Boolean; cdecl;
    procedure removeUseCases(collection: JCollection); cdecl;
    procedure setExtendedConfig(cameraConfig: JCameraConfig); cdecl;
    procedure setViewPort(viewPort: JViewPort); cdecl;
  end;
  TJCameraUseCaseAdapter = class(TJavaGenericImport<JCameraUseCaseAdapterClass, JCameraUseCaseAdapter>) end;

  JCameraControlClass = interface(IJavaClass)
    ['{83EE906E-403C-404F-8115-9810F0527E2B}']
  end;

  [JavaSignature('androidx/camera/core/CameraControl')]
  JCameraControl = interface(IJavaInstance)
    ['{5C601780-8DC7-457A-AA42-AABD7D625C37}']
    function cancelFocusAndMetering: JListenableFuture; cdecl;
    function enableTorch(b: Boolean): JListenableFuture; cdecl;
    function setExposureCompensationIndex(i: Integer): JListenableFuture; cdecl;
    function setLinearZoom(f: Single): JListenableFuture; cdecl;
    function setZoomRatio(f: Single): JListenableFuture; cdecl;
    function startFocusAndMetering(focusMeteringAction: JFocusMeteringAction): JListenableFuture; cdecl;
  end;
  TJCameraControl = class(TJavaGenericImport<JCameraControlClass, JCameraControl>) end;

  JCameraControlInternalClass = interface(JCameraControlClass)
    ['{C0A475DB-5FEA-4363-8FC8-80E6C54CA624}']
    {class} function _GetDEFAULT_EMPTY_INSTANCE: JCameraControlInternal; cdecl;
    {class} property DEFAULT_EMPTY_INSTANCE: JCameraControlInternal read _GetDEFAULT_EMPTY_INSTANCE;
  end;

  [JavaSignature('androidx/camera/core/impl/CameraControlInternal')]
  JCameraControlInternal = interface(JCameraControl)
    ['{4B0D6B97-2AFE-46BF-8877-677A89EB5CA0}']
    procedure addInteropConfig(config: Jimpl_Config); cdecl;
    procedure cancelAfAeTrigger(b: Boolean; b1: Boolean); cdecl;
    procedure clearInteropConfig; cdecl;
    function getFlashMode: Integer; cdecl;
    function getInteropConfig: Jimpl_Config; cdecl;
    function getSensorRect: JRect; cdecl;
    function setExposureCompensationIndex(i: Integer): JListenableFuture; cdecl;
    procedure setFlashMode(i: Integer); cdecl;
    procedure submitCaptureRequests(list: JList); cdecl;
    function triggerAePrecapture: JListenableFuture; cdecl;
    function triggerAf: JListenableFuture; cdecl;
  end;
  TJCameraControlInternal = class(TJavaGenericImport<JCameraControlInternalClass, JCameraControlInternal>) end;

  JCameraInfoClass = interface(IJavaClass)
    ['{8314C5B1-74EC-418C-B8F6-06519C1E512A}']
    {class} function _GetIMPLEMENTATION_TYPE_CAMERA2: JString; cdecl;
    {class} function _GetIMPLEMENTATION_TYPE_CAMERA2_LEGACY: JString; cdecl;
    {class} function _GetIMPLEMENTATION_TYPE_FAKE: JString; cdecl;
    {class} function _GetIMPLEMENTATION_TYPE_UNKNOWN: JString; cdecl;
    {class} function getSensorRotationDegrees: Integer; cdecl; overload;
    {class} property IMPLEMENTATION_TYPE_CAMERA2: JString read _GetIMPLEMENTATION_TYPE_CAMERA2;
    {class} property IMPLEMENTATION_TYPE_CAMERA2_LEGACY: JString read _GetIMPLEMENTATION_TYPE_CAMERA2_LEGACY;
    {class} property IMPLEMENTATION_TYPE_FAKE: JString read _GetIMPLEMENTATION_TYPE_FAKE;
    {class} property IMPLEMENTATION_TYPE_UNKNOWN: JString read _GetIMPLEMENTATION_TYPE_UNKNOWN;
  end;

  [JavaSignature('androidx/camera/core/CameraInfo')]
  JCameraInfo = interface(IJavaInstance)
    ['{D43FD48A-13A2-4648-8858-BB2EEA32A738}']
    function getExposureState: JExposureState; cdecl;
    function getImplementationType: JString; cdecl;
    function getSensorRotationDegrees(i: Integer): Integer; cdecl; overload;
    function getTorchState: JLiveData; cdecl;
    function getZoomState: JLiveData; cdecl;
    function hasFlashUnit: Boolean; cdecl;
  end;
  TJCameraInfo = class(TJavaGenericImport<JCameraInfoClass, JCameraInfo>) end;

  JCameraInfoInternalClass = interface(JCameraInfoClass)
    ['{FF20F1AE-ABB4-49BC-930B-795119668D39}']
  end;

  [JavaSignature('androidx/camera/core/impl/CameraInfoInternal')]
  JCameraInfoInternal = interface(JCameraInfo)
    ['{3243CF90-3747-46BB-995B-CB1DD7137DD1}']
    procedure addSessionCaptureCallback(executor: JExecutor; cameraCaptureCallback: JCameraCaptureCallback); cdecl;
    function getCameraId: JString; cdecl;
    function getCameraQuirks: JQuirks; cdecl;
    function getLensFacing: JInteger; cdecl;
    procedure removeSessionCaptureCallback(cameraCaptureCallback: JCameraCaptureCallback); cdecl;
  end;
  TJCameraInfoInternal = class(TJavaGenericImport<JCameraInfoInternalClass, JCameraInfoInternal>) end;

  JCameraInternalClass = interface(Jcore_CameraClass)
    ['{E93B8C13-3718-419D-8EBD-F7E5C551B5B1}']
  end;

  [JavaSignature('androidx/camera/core/impl/CameraInternal')]
  JCameraInternal = interface(Jcore_Camera)
    ['{1E3EEB63-D25F-4CB6-A188-D37910F84B56}']
    procedure attachUseCases(collection: JCollection); cdecl;
    procedure close; cdecl;
    procedure detachUseCases(collection: JCollection); cdecl;
    function getCameraControl: JCameraControl; cdecl;
    function getCameraControlInternal: JCameraControlInternal; cdecl;
    function getCameraInfo: JCameraInfo; cdecl;
    function getCameraInfoInternal: JCameraInfoInternal; cdecl;
    function getCameraInternals: JLinkedHashSet; cdecl;
    function getCameraState: Jimpl_Observable; cdecl;
    function getExtendedConfig: JCameraConfig; cdecl;
    procedure open; cdecl;
    function release: JListenableFuture; cdecl;
    procedure setExtendedConfig(cameraConfig: JCameraConfig); cdecl;
  end;
  TJCameraInternal = class(TJavaGenericImport<JCameraInternalClass, JCameraInternal>) end;

  JSurfaceRequest_TransformationInfoClass = interface(JObjectClass)
    ['{81AC9F8B-18D1-41BF-AAE9-28AC076BE26E}']
    {class} function &of(rect: JRect; i: Integer; i1: Integer): JSurfaceRequest_TransformationInfo; cdecl;
  end;

  [JavaSignature('androidx/camera/core/SurfaceRequest$TransformationInfo')]
  JSurfaceRequest_TransformationInfo = interface(JObject)
    ['{D20B49DC-5182-4CA4-B720-C2D67C4310C0}']
    function getCropRect: JRect; cdecl;
    function getRotationDegrees: Integer; cdecl;
    function getTargetRotation: Integer; cdecl;
  end;
  TJSurfaceRequest_TransformationInfo = class(TJavaGenericImport<JSurfaceRequest_TransformationInfoClass, JSurfaceRequest_TransformationInfo>) end;

  JSurfaceRequest_TransformationInfoListenerClass = interface(IJavaClass)
    ['{67E1281C-F2A9-4D5A-A72F-C35DDAA66ED4}']
  end;

  [JavaSignature('androidx/camera/core/SurfaceRequest$TransformationInfoListener')]
  JSurfaceRequest_TransformationInfoListener = interface(IJavaInstance)
    ['{CA561C8E-E65D-425C-A82E-FC5340CD4678}']
    procedure onTransformationInfoUpdate(transformationInfo: JSurfaceRequest_TransformationInfo); cdecl;
  end;
  TJSurfaceRequest_TransformationInfoListener = class(TJavaGenericImport<JSurfaceRequest_TransformationInfoListenerClass, JSurfaceRequest_TransformationInfoListener>) end;

  JSurfaceRequestClass = interface(JObjectClass)
    ['{1C9FD42B-B6C5-45E8-A07D-8328DC420E6E}']
    {class} function init(size: Jutil_Size; cameraInternal: JCameraInternal; b: Boolean): JSurfaceRequest; cdecl;
  end;

  [JavaSignature('androidx/camera/core/SurfaceRequest')]
  JSurfaceRequest = interface(JObject)
    ['{337626B5-6987-4770-B795-41C7767194BF}']
    function _GetmSurfaceFuture: JListenableFuture; cdecl;
    procedure addRequestCancellationListener(executor: JExecutor; runnable: JRunnable); cdecl;
    procedure clearTransformationInfoListener; cdecl;
    function getCamera: JCameraInternal; cdecl;
    function getDeferrableSurface: JDeferrableSurface; cdecl;
    function getResolution: Jutil_Size; cdecl;
    function isRGBA8888Required: Boolean; cdecl;
    procedure provideSurface(surface: JSurface; executor: JExecutor; consumer: Jutil_Consumer); cdecl;
    procedure setTransformationInfoListener(executor: JExecutor; transformationInfoListener: JSurfaceRequest_TransformationInfoListener); cdecl;
    procedure updateTransformationInfo(transformationInfo: JSurfaceRequest_TransformationInfo); cdecl;
    function willNotProvideSurface: Boolean; cdecl;
    property mSurfaceFuture: JListenableFuture read _GetmSurfaceFuture;
  end;
  TJSurfaceRequest = class(TJavaGenericImport<JSurfaceRequestClass, JSurfaceRequest>) end;

  JCameraEffectClass = interface(JObjectClass)
    ['{6A4B92C3-1F4A-4D2A-B6A9-D8C9BC7643E4}']
    {class} function _GetIMAGE_CAPTURE: Integer; cdecl;
    {class} function _GetPREVIEW: Integer; cdecl;
    {class} function _GetVIDEO_CAPTURE: Integer; cdecl;
    {class} property IMAGE_CAPTURE: Integer read _GetIMAGE_CAPTURE;
    {class} property PREVIEW: Integer read _GetPREVIEW;
    {class} property VIDEO_CAPTURE: Integer read _GetVIDEO_CAPTURE;
    {class} function init(targets: Integer; executor: JExecutor; surfaceProcessor: JSurfaceProcessor; errorListener: JObject): JCameraEffect; cdecl;
  end;

  [JavaSignature('androidx/camera/core/CameraEffect')]
  JCameraEffect = interface(JObject)
    ['{C6B33C67-4E8F-4D2A-B6A9-C6B33C674E90}']
  end;
  TJCameraEffect = class(TJavaGenericImport<JCameraEffectClass, JCameraEffect>) end;

  JSurfaceOutputClass = interface(IJavaClass)
    ['{D6B33C67-4E8F-4D2A-B6A9-D8C9BC7643E1}']
  end;

  [JavaSignature('androidx/camera/core/SurfaceOutput')]
  JSurfaceOutput = interface(IJavaInstance)
    ['{E8C9BC76-43E1-4E8F-BD53-BC7643E1C6B3}']
    procedure close; cdecl;
    function getRotationDegrees: Integer; cdecl;
    function getSize: Jutil_Size; cdecl;
    function getTargets: Integer; cdecl;
    procedure updateTransformMatrix(fArray: TJavaArray<Single>; fArray1: TJavaArray<Single>); cdecl;
    function getSurface(executor: JExecutor; consumer: Jutil_Consumer): JSurface; cdecl;
  end;
  TJSurfaceOutput = class(TJavaGenericImport<JSurfaceOutputClass, JSurfaceOutput>) end;

  JSurfaceProcessorClass = interface(IJavaClass)
    ['{F8C9BC76-43E1-4E8F-BD53-BC7643E1C6B3}']
  end;

  [JavaSignature('androidx/camera/core/SurfaceProcessor')]
  JSurfaceProcessor = interface(IJavaInstance)
    ['{A8C9BC76-43E1-4E8F-BD53-BC7643E1C6B3}']
    procedure onInputSurface(surfaceRequest: JSurfaceRequest); cdecl;
    procedure onOutputSurface(surfaceOutput: JSurfaceOutput); cdecl;
  end;
  TJSurfaceProcessor = class(TJavaGenericImport<JSurfaceProcessorClass, JSurfaceProcessor>) end;

  JPreviewTransformationClass = interface(JObjectClass)
    ['{9812BA81-AEFB-462C-B746-2C24BB11D00B}']
    {class} function init: JPreviewTransformation; cdecl;
  end;

  [JavaSignature('androidx/camera/view/PreviewTransformation')]
  JPreviewTransformation = interface(JObject)
    ['{AD86DD84-2638-4638-BD48-31EA74431F99}']
    function createTransformedBitmap(bitmap: JBitmap; size: Jutil_Size; i: Integer): JBitmap; cdecl;
    function getPreviewViewToNormalizedSurfaceMatrix(size: Jutil_Size; i: Integer): JMatrix; cdecl;
    function getPreviewViewViewportRectForMismatchedAspectRatios(size: Jutil_Size; i: Integer): JRectF; cdecl;
    function getSurfaceToPreviewViewMatrix(size: Jutil_Size; i: Integer): JMatrix; cdecl;
    function getTextureViewCorrectionMatrix: JMatrix; cdecl;
    function isViewportAspectRatioMatchPreviewView(size: Jutil_Size): Boolean; cdecl;
    procedure setScaleType(scaleType: JPreviewView_ScaleType); cdecl;
    procedure transformView(size: Jutil_Size; i: Integer; view: JView); cdecl;
  end;
  TJPreviewTransformation = class(TJavaGenericImport<JPreviewTransformationClass, JPreviewTransformation>) end;

  JCameraSelectorClass = interface(JObjectClass)
    ['{8999677E-854F-4659-9955-BE6BA81DEF76}']
    {class} function _GetDEFAULT_BACK_CAMERA: JCameraSelector; cdecl;
    {class} function _GetDEFAULT_FRONT_CAMERA: JCameraSelector; cdecl;
    {class} function _GetLENS_FACING_BACK: Integer; cdecl;
    {class} function _GetLENS_FACING_FRONT: Integer; cdecl;
    {class} property DEFAULT_BACK_CAMERA: JCameraSelector read _GetDEFAULT_BACK_CAMERA;
    {class} property DEFAULT_FRONT_CAMERA: JCameraSelector read _GetDEFAULT_FRONT_CAMERA;
    {class} property LENS_FACING_BACK: Integer read _GetLENS_FACING_BACK;
    {class} property LENS_FACING_FRONT: Integer read _GetLENS_FACING_FRONT;
  end;

  [JavaSignature('androidx/camera/core/CameraSelector')]
  JCameraSelector = interface(JObject)
    ['{7380B23A-AE3D-47BB-8E30-E1E8EEA89516}']
    function filter(linkedHashSet: JLinkedHashSet): JLinkedHashSet; cdecl; overload;
    function filter(list: JList): JList; cdecl; overload;
    function getCameraFilterSet: JLinkedHashSet; cdecl;
    function getLensFacing: JInteger; cdecl;
    function select(linkedHashSet: JLinkedHashSet): JCameraInternal; cdecl;
  end;
  TJCameraSelector = class(TJavaGenericImport<JCameraSelectorClass, JCameraSelector>) end;

  JCameraSelector_BuilderClass = interface(JObjectClass)
    ['{3DCF7808-7B81-4AAD-9F76-925267B63168}']
    {class} function fromSelector(cameraSelector: JCameraSelector): JCameraSelector_Builder; cdecl;
    {class} function init: JCameraSelector_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/core/CameraSelector$Builder')]
  JCameraSelector_Builder = interface(JObject)
    ['{FC50C226-3446-4E0E-BCDE-FA4AC84CBE0B}']
    function addCameraFilter(cameraFilter: JCameraFilter): JCameraSelector_Builder; cdecl;
    function build: JCameraSelector; cdecl;
    function requireLensFacing(i: Integer): JCameraSelector_Builder; cdecl;
  end;
  TJCameraSelector_Builder = class(TJavaGenericImport<JCameraSelector_BuilderClass, JCameraSelector_Builder>) end;

  JCameraSelector_LensFacingClass = interface(JAnnotationClass)
    ['{8E810843-BA49-4C39-982E-8BA9DAD10A38}']
  end;

  [JavaSignature('androidx/camera/core/CameraSelector$LensFacing')]
  JCameraSelector_LensFacing = interface(JAnnotation)
    ['{927F214F-1DAB-4037-BF2E-38CD751BA84E}']
  end;
  TJCameraSelector_LensFacing = class(TJavaGenericImport<JCameraSelector_LensFacingClass, JCameraSelector_LensFacing>) end;

  JCaptureConfigClass = interface(JObjectClass)
    ['{B0A95416-1272-485C-B8C1-9E2947BF00DA}']
    {class} function _GetOPTION_JPEG_QUALITY: JConfig_Option; cdecl;
    {class} function _GetOPTION_ROTATION: JConfig_Option; cdecl;
    {class} function defaultEmptyCaptureConfig: JCaptureConfig; cdecl;
    {class} property OPTION_JPEG_QUALITY: JConfig_Option read _GetOPTION_JPEG_QUALITY;
    {class} property OPTION_ROTATION: JConfig_Option read _GetOPTION_ROTATION;
  end;

  [JavaSignature('androidx/camera/core/impl/CaptureConfig')]
  JCaptureConfig = interface(JObject)
    ['{CDB7D4D4-2346-4A6C-B54D-B33ADFFCB1DA}']
    function getCameraCaptureCallbacks: JList; cdecl;
    function getImplementationOptions: Jimpl_Config; cdecl;
    function getSurfaces: JList; cdecl;
    function getTagBundle: JTagBundle; cdecl;
    function getTemplateType: Integer; cdecl;
    function isUseRepeatingSurface: Boolean; cdecl;
  end;
  TJCaptureConfig = class(TJavaGenericImport<JCaptureConfigClass, JCaptureConfig>) end;

  JCaptureConfig_BuilderClass = interface(JObjectClass)
    ['{C559D055-A38E-44D8-9070-300BF133F8DF}']
    {class} function createFrom(useCaseConfig: JUseCaseConfig): JCaptureConfig_Builder; cdecl;
    {class} function from(captureConfig: JCaptureConfig): JCaptureConfig_Builder; cdecl;
    {class} function init: JCaptureConfig_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/CaptureConfig$Builder')]
  JCaptureConfig_Builder = interface(JObject)
    ['{81B3F5BD-23AB-4286-8DB7-86A8B1A2F961}']
    procedure addAllCameraCaptureCallbacks(collection: JCollection); cdecl;
    procedure addAllTags(tagBundle: JTagBundle); cdecl;
    procedure addCameraCaptureCallback(cameraCaptureCallback: JCameraCaptureCallback); cdecl;
    procedure addImplementationOption(option: JConfig_Option; object_: JObject); cdecl;
    procedure addImplementationOptions(config: Jimpl_Config); cdecl;
    procedure addSurface(deferrableSurface: JDeferrableSurface); cdecl;
    procedure addTag(string_: JString; integer_: JInteger); cdecl;
    function build: JCaptureConfig; cdecl;
    procedure clearSurfaces; cdecl;
    function getImplementationOptions: Jimpl_Config; cdecl;
    function getSurfaces: JSet; cdecl;
    function getTag(string_: JString): JInteger; cdecl;
    function getTemplateType: Integer; cdecl;
    procedure removeSurface(deferrableSurface: JDeferrableSurface); cdecl;
    procedure setImplementationOptions(config: Jimpl_Config); cdecl;
    procedure setTemplateType(i: Integer); cdecl;
    procedure setUseRepeatingSurface(b: Boolean); cdecl;
  end;
  TJCaptureConfig_Builder = class(TJavaGenericImport<JCaptureConfig_BuilderClass, JCaptureConfig_Builder>) end;

  JCaptureConfig_OptionUnpackerClass = interface(IJavaClass)
    ['{553FEF6B-4899-4777-A64F-82D656391ACE}']
  end;

  [JavaSignature('androidx/camera/core/impl/CaptureConfig$OptionUnpacker')]
  JCaptureConfig_OptionUnpacker = interface(IJavaInstance)
    ['{77EF5F2C-7431-4D59-B141-B6AAD7DEEEB3}']
    procedure unpack(useCaseConfig: JUseCaseConfig; builder: JCaptureConfig_Builder); cdecl;
  end;
  TJCaptureConfig_OptionUnpacker = class(TJavaGenericImport<JCaptureConfig_OptionUnpackerClass, JCaptureConfig_OptionUnpacker>) end;

  JSessionConfig_OptionUnpackerClass = interface(IJavaClass)
    ['{D6446843-B3FF-4840-846E-3E96825B6555}']
  end;

  [JavaSignature('androidx/camera/core/impl/SessionConfig$OptionUnpacker')]
  JSessionConfig_OptionUnpacker = interface(IJavaInstance)
    ['{A31EEC3A-DD00-466A-A2A3-89D709E19F4F}']
    procedure unpack(useCaseConfig: JUseCaseConfig; builder: JSessionConfig_Builder); cdecl;
  end;
  TJSessionConfig_OptionUnpacker = class(TJavaGenericImport<JSessionConfig_OptionUnpackerClass, JSessionConfig_OptionUnpacker>) end;

  JSessionConfig_SessionErrorClass = interface(JEnumClass)
    ['{F34AC4E6-2A9D-4813-9B69-75EC54EE1224}']
    {class} function _GetSESSION_ERROR_SURFACE_NEEDS_RESET: JSessionConfig_SessionError; cdecl;
    {class} function _GetSESSION_ERROR_UNKNOWN: JSessionConfig_SessionError; cdecl;
    {class} function valueOf(string_: JString): JSessionConfig_SessionError; cdecl;
    {class} function values: TJavaObjectArray<JSessionConfig_SessionError>; cdecl;
    {class} property SESSION_ERROR_SURFACE_NEEDS_RESET: JSessionConfig_SessionError read _GetSESSION_ERROR_SURFACE_NEEDS_RESET;
    {class} property SESSION_ERROR_UNKNOWN: JSessionConfig_SessionError read _GetSESSION_ERROR_UNKNOWN;
  end;

  [JavaSignature('androidx/camera/core/impl/SessionConfig$SessionError')]
  JSessionConfig_SessionError = interface(JEnum)
    ['{3BDE5556-C530-4BEE-8AB6-83E479A2B380}']
  end;
  TJSessionConfig_SessionError = class(TJavaGenericImport<JSessionConfig_SessionErrorClass, JSessionConfig_SessionError>) end;

  JSessionConfig_ErrorListenerClass = interface(IJavaClass)
    ['{01160559-C474-4099-9980-2E518D1A8678}']
  end;

  [JavaSignature('androidx/camera/core/impl/SessionConfig$ErrorListener')]
  JSessionConfig_ErrorListener = interface(IJavaInstance)
    ['{6CEC6FFB-FA34-4A85-B85B-57C29C86F1E3}']
    procedure onError(sessionConfig: JSessionConfig; sessionError: JSessionConfig_SessionError); cdecl;
  end;
  TJSessionConfig_ErrorListener = class(TJavaGenericImport<JSessionConfig_ErrorListenerClass, JSessionConfig_ErrorListener>) end;

  JSessionConfigClass = interface(JObjectClass)
    ['{8C64D1C8-8FD9-4A35-B935-ABCCD86B4D8C}']
    {class} function defaultEmptySessionConfig: JSessionConfig; cdecl;
    {class} function init(list: JList; list1: JList; list2: JList; list3: JList; list4: JList; captureConfig: JCaptureConfig): JSessionConfig; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/SessionConfig')]
  JSessionConfig = interface(JObject)
    ['{D4AB8A4E-8EE2-4674-9469-F712B618CD42}']
    function getDeviceStateCallbacks: JList; cdecl;
    function getErrorListeners: JList; cdecl;
    function getImplementationOptions: Jimpl_Config; cdecl;
    function getRepeatingCameraCaptureCallbacks: JList; cdecl;
    function getRepeatingCaptureConfig: JCaptureConfig; cdecl;
    function getSessionStateCallbacks: JList; cdecl;
    function getSingleCameraCaptureCallbacks: JList; cdecl;
    function getSurfaces: JList; cdecl;
    function getTemplateType: Integer; cdecl;
  end;
  TJSessionConfig = class(TJavaGenericImport<JSessionConfigClass, JSessionConfig>) end;

  JSessionConfig_BaseBuilderClass = interface(JObjectClass)
    ['{4CEB55CB-8B0A-430B-B9A9-4562848D23BB}']
    {class} function _GetmDeviceStateCallbacks: JList; cdecl;
    {class} function _GetmErrorListeners: JList; cdecl;
    {class} function _GetmSessionStateCallbacks: JList; cdecl;
    {class} function init: JSessionConfig_BaseBuilder; cdecl;
    {class} property mDeviceStateCallbacks: JList read _GetmDeviceStateCallbacks;
    {class} property mErrorListeners: JList read _GetmErrorListeners;
    {class} property mSessionStateCallbacks: JList read _GetmSessionStateCallbacks;
  end;

  [JavaSignature('androidx/camera/core/impl/SessionConfig$BaseBuilder')]
  JSessionConfig_BaseBuilder = interface(JObject)
    ['{8F1C7952-82FD-4074-9B67-58B2060CF236}']
  end;
  TJSessionConfig_BaseBuilder = class(TJavaGenericImport<JSessionConfig_BaseBuilderClass, JSessionConfig_BaseBuilder>) end;

  JSessionConfig_BuilderClass = interface(JSessionConfig_BaseBuilderClass)
    ['{1DF73B03-BBE3-45D4-A67D-DD999414A7F9}']
    {class} function createFrom(useCaseConfig: JUseCaseConfig): JSessionConfig_Builder; cdecl;
    {class} function init: JSessionConfig_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/SessionConfig$Builder')]
  JSessionConfig_Builder = interface(JSessionConfig_BaseBuilder)
    ['{E2C2F41A-5498-4F51-AC23-943360570EA7}']
    procedure addAllCameraCaptureCallbacks(collection: JCollection); cdecl;
    procedure addAllDeviceStateCallbacks(collection: JCollection); cdecl;
    procedure addAllRepeatingCameraCaptureCallbacks(collection: JCollection); cdecl;
    procedure addAllSessionStateCallbacks(list: JList); cdecl;
    procedure addCameraCaptureCallback(cameraCaptureCallback: JCameraCaptureCallback); cdecl;
    procedure addDeviceStateCallback(stateCallback: JCameraDevice_StateCallback); cdecl;
    procedure addErrorListener(errorListener: JSessionConfig_ErrorListener); cdecl;
    procedure addImplementationOptions(config: Jimpl_Config); cdecl;
    procedure addNonRepeatingSurface(deferrableSurface: JDeferrableSurface); cdecl;
    procedure addRepeatingCameraCaptureCallback(cameraCaptureCallback: JCameraCaptureCallback); cdecl;
    procedure addSessionStateCallback(stateCallback: JCameraCaptureSession_StateCallback); cdecl;
    procedure addSurface(deferrableSurface: JDeferrableSurface); cdecl;
    procedure addTag(string_: JString; integer_: JInteger); cdecl;
    function build: JSessionConfig; cdecl;
    procedure clearSurfaces; cdecl;
    function getSingleCameraCaptureCallbacks: JList; cdecl;
    procedure removeSurface(deferrableSurface: JDeferrableSurface); cdecl;
    procedure setImplementationOptions(config: Jimpl_Config); cdecl;
    procedure setTemplateType(i: Integer); cdecl;
  end;
  TJSessionConfig_Builder = class(TJavaGenericImport<JSessionConfig_BuilderClass, JSessionConfig_Builder>) end;

  JSessionConfig_ValidatingBuilderClass = interface(JSessionConfig_BaseBuilderClass)
    ['{F14349D2-895C-4963-80F2-745D4D9550BD}']
    {class} function init: JSessionConfig_ValidatingBuilder; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/SessionConfig$ValidatingBuilder')]
  JSessionConfig_ValidatingBuilder = interface(JSessionConfig_BaseBuilder)
    ['{51E19959-4E18-4B5D-A68A-0D52E5468713}']
    procedure add(sessionConfig: JSessionConfig); cdecl;
    function build: JSessionConfig; cdecl;
    function isValid: Boolean; cdecl;
  end;
  TJSessionConfig_ValidatingBuilder = class(TJavaGenericImport<JSessionConfig_ValidatingBuilderClass, JSessionConfig_ValidatingBuilder>) end;

  JCameraUseCaseAdapter_CameraIdClass = interface(JObjectClass)
    ['{C06D7A5B-94FD-47CF-A356-6812E9256DB6}']
  end;

  [JavaSignature('androidx/camera/core/internal/CameraUseCaseAdapter$CameraId')]
  JCameraUseCaseAdapter_CameraId = interface(JObject)
    ['{479817C6-13CA-45D0-A37D-C66F6832DC24}']
    function equals(object_: JObject): Boolean; cdecl;
    function hashCode: Integer; cdecl;
  end;
  TJCameraUseCaseAdapter_CameraId = class(TJavaGenericImport<JCameraUseCaseAdapter_CameraIdClass, JCameraUseCaseAdapter_CameraId>) end;

  JUseCaseConfig_BuilderClass = interface(JTargetConfig_BuilderClass)
    ['{5B5B02EB-3537-4603-81CC-B6552030D621}']
  end;

  [JavaSignature('androidx/camera/core/impl/UseCaseConfig$Builder')]
  JUseCaseConfig_Builder = interface(JTargetConfig_Builder)
    ['{1243D993-7837-421E-9D83-40C10A6D2355}']
    function getUseCaseConfig: JUseCaseConfig; cdecl;
    function setCameraSelector(cameraSelector: JCameraSelector): JObject; cdecl;
    function setCaptureOptionUnpacker(optionUnpacker: JCaptureConfig_OptionUnpacker): JObject; cdecl;
    function setDefaultCaptureConfig(captureConfig: JCaptureConfig): JObject; cdecl;
    function setDefaultSessionConfig(sessionConfig: JSessionConfig): JObject; cdecl;
    function setSessionOptionUnpacker(optionUnpacker: JSessionConfig_OptionUnpacker): JObject; cdecl;
    function setSurfaceOccupancyPriority(i: Integer): JObject; cdecl;
  end;
  TJUseCaseConfig_Builder = class(TJavaGenericImport<JUseCaseConfig_BuilderClass, JUseCaseConfig_Builder>) end;

  JUseCaseConfigClass = interface(JTargetConfigClass)
    ['{FD6FB475-7E6D-469F-8541-549F78913565}']
    {class} function _GetOPTION_CAMERA_SELECTOR: JConfig_Option; cdecl;
    {class} function _GetOPTION_CAPTURE_CONFIG_UNPACKER: JConfig_Option; cdecl;
    {class} function _GetOPTION_DEFAULT_CAPTURE_CONFIG: JConfig_Option; cdecl;
    {class} function _GetOPTION_DEFAULT_SESSION_CONFIG: JConfig_Option; cdecl;
    {class} function _GetOPTION_SESSION_CONFIG_UNPACKER: JConfig_Option; cdecl;
    {class} function _GetOPTION_SURFACE_OCCUPANCY_PRIORITY: JConfig_Option; cdecl;
    {class} function getDefaultSessionConfig(sessionConfig: JSessionConfig): JSessionConfig; cdecl; overload;
    {class} property OPTION_CAMERA_SELECTOR: JConfig_Option read _GetOPTION_CAMERA_SELECTOR;
    {class} property OPTION_CAPTURE_CONFIG_UNPACKER: JConfig_Option read _GetOPTION_CAPTURE_CONFIG_UNPACKER;
    {class} property OPTION_DEFAULT_CAPTURE_CONFIG: JConfig_Option read _GetOPTION_DEFAULT_CAPTURE_CONFIG;
    {class} property OPTION_DEFAULT_SESSION_CONFIG: JConfig_Option read _GetOPTION_DEFAULT_SESSION_CONFIG;
    {class} property OPTION_SESSION_CONFIG_UNPACKER: JConfig_Option read _GetOPTION_SESSION_CONFIG_UNPACKER;
    {class} property OPTION_SURFACE_OCCUPANCY_PRIORITY: JConfig_Option read _GetOPTION_SURFACE_OCCUPANCY_PRIORITY;
  end;

  [JavaSignature('androidx/camera/core/impl/UseCaseConfig')]
  JUseCaseConfig = interface(JTargetConfig)
    ['{399EC0B2-D7DB-4E1B-B7B7-B6C656FC6674}']
    function getCameraSelector: JCameraSelector; cdecl; overload;
    function getCameraSelector(cameraSelector: JCameraSelector): JCameraSelector; cdecl; overload;
    function getCaptureOptionUnpacker: JCaptureConfig_OptionUnpacker; cdecl; overload;
    function getCaptureOptionUnpacker(optionUnpacker: JCaptureConfig_OptionUnpacker): JCaptureConfig_OptionUnpacker; cdecl; overload;
    function getDefaultCaptureConfig: JCaptureConfig; cdecl; overload;
    function getDefaultCaptureConfig(captureConfig: JCaptureConfig): JCaptureConfig; cdecl; overload;
    function getDefaultSessionConfig: JSessionConfig; cdecl; overload;
    function getSessionOptionUnpacker: JSessionConfig_OptionUnpacker; cdecl; overload;
    function getSessionOptionUnpacker(optionUnpacker: JSessionConfig_OptionUnpacker): JSessionConfig_OptionUnpacker; cdecl; overload;
    function getSurfaceOccupancyPriority: Integer; cdecl; overload;
    function getSurfaceOccupancyPriority(i: Integer): Integer; cdecl; overload;
  end;
  TJUseCaseConfig = class(TJavaGenericImport<JUseCaseConfigClass, JUseCaseConfig>) end;

  JUseCaseGroupClass = interface(JObjectClass)
    ['{2F741960-8A4B-43B4-967F-8218C46A6176}']
    {class} function init(viewPort: JViewPort; list: JList): JUseCaseGroup; cdecl;
  end;

  [JavaSignature('androidx/camera/core/UseCaseGroup')]
  JUseCaseGroup = interface(JObject)
    ['{9B491C0E-CF45-4491-B55D-3BBF5816040B}']
    function getUseCases: JList; cdecl;
    function getViewPort: JViewPort; cdecl;
  end;
  TJUseCaseGroup = class(TJavaGenericImport<JUseCaseGroupClass, JUseCaseGroup>) end;

  JUseCaseGroup_BuilderClass = interface(JObjectClass)
    ['{5A76E173-E314-4110-9F20-F4E4B96F6EF8}']
    {class} function init: JUseCaseGroup_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/core/UseCaseGroup$Builder')]
  JUseCaseGroup_Builder = interface(JObject)
    ['{40328687-40DC-4DC3-BCD1-048FF3ADD429}']
    function addUseCase(useCase: JUseCase): JUseCaseGroup_Builder; cdecl;
    function addEffect(cameraEffect: JCameraEffect): JUseCaseGroup_Builder; cdecl;
    function build: JUseCaseGroup; cdecl;
    function setViewPort(viewPort: JViewPort): JUseCaseGroup_Builder; cdecl;
  end;
  TJUseCaseGroup_Builder = class(TJavaGenericImport<JUseCaseGroup_BuilderClass, JUseCaseGroup_Builder>) end;

  JUseCaseClass = interface(JObjectClass)
    ['{EFC51A12-4E14-4EC3-A432-83C3A155A1D6}']
    {class} function init(useCaseConfig: JUseCaseConfig): JUseCase; cdecl;
  end;

  [JavaSignature('androidx/camera/core/UseCase')]
  JUseCase = interface(JObject)
    ['{9F63FF56-F974-4927-9F78-EECF2D384549}']
    function getAttachedSurfaceResolution: Jutil_Size; cdecl;
    function getCamera: JCameraInternal; cdecl;
    function getCurrentConfig: JUseCaseConfig; cdecl;
    function getDefaultConfig(b: Boolean; useCaseConfigFactory: JUseCaseConfigFactory): JUseCaseConfig; cdecl;
    function getImageFormat: Integer; cdecl;
    function getName: JString; cdecl;
    function getSessionConfig: JSessionConfig; cdecl;
    function getUseCaseConfigBuilder(config: Jimpl_Config): JUseCaseConfig_Builder; cdecl;
    function getViewPortCropRect: JRect; cdecl;
    function mergeConfigs(cameraInfoInternal: JCameraInfoInternal; useCaseConfig: JUseCaseConfig; useCaseConfig1: JUseCaseConfig): JUseCaseConfig; cdecl;
    procedure notifyState; cdecl;
    procedure onAttach(cameraInternal: JCameraInternal; useCaseConfig: JUseCaseConfig; useCaseConfig1: JUseCaseConfig); cdecl;
    procedure onAttached; cdecl;
    procedure onDetach(cameraInternal: JCameraInternal); cdecl;
    procedure onDetached; cdecl;
    procedure onStateAttached; cdecl;
    procedure onStateDetached; cdecl;
    procedure setViewPortCropRect(rect: JRect); cdecl;
    procedure updateSuggestedResolution(size: Jutil_Size); cdecl;
  end;
  TJUseCase = class(TJavaGenericImport<JUseCaseClass, JUseCase>) end;

  JConfigProviderClass = interface(IJavaClass)
    ['{69552AE7-F301-49D8-BB9F-6CF3A6C69AD6}']
  end;

  [JavaSignature('androidx/camera/core/impl/ConfigProvider')]
  JConfigProvider = interface(IJavaInstance)
    ['{9540A6C9-E85F-4780-9046-AA23C6178D16}']
    function getConfig: Jimpl_Config; cdecl;
  end;
  TJConfigProvider = class(TJavaGenericImport<JConfigProviderClass, JConfigProvider>) end;

  JOptionsBundleClass = interface(Jimpl_ConfigClass)
    ['{3DB0422E-3A61-463D-99C2-894A71555785}']
    {class} function _GetID_COMPARE: JComparator; cdecl;
    {class} function emptyBundle: JOptionsBundle; cdecl;
    {class} function from(config: Jimpl_Config): JOptionsBundle; cdecl;
    {class} function init(treeMap: JTreeMap): JOptionsBundle; cdecl;
    {class} property ID_COMPARE: JComparator read _GetID_COMPARE;
  end;

  [JavaSignature('androidx/camera/core/impl/OptionsBundle')]
  JOptionsBundle = interface(Jimpl_Config)
    ['{9689DC52-E65F-46E0-87BB-413589972553}']
    function containsOption(option: JConfig_Option): Boolean; cdecl;
    procedure findOptions(string_: JString; optionMatcher: JConfig_OptionMatcher); cdecl;
    function getOptionPriority(option: JConfig_Option): JConfig_OptionPriority; cdecl;
    function getPriorities(option: JConfig_Option): JSet; cdecl;
    function listOptions: JSet; cdecl;
    //*** function retrieveOption(option: JConfig_Option): J; cdecl; overload;
    //*** function retrieveOption(option: JConfig_Option; valueT: J): J; cdecl; overload;
    //*** function retrieveOptionWithPriority(option: JConfig_Option; optionPriority: JConfig_OptionPriority): J; cdecl;
  end;
  TJOptionsBundle = class(TJavaGenericImport<JOptionsBundleClass, JOptionsBundle>) end;

  JImageInfoClass = interface(IJavaClass)
    ['{7F8052B5-2F14-412E-B436-7881BADFEB61}']
  end;

  [JavaSignature('androidx/camera/core/ImageInfo')]
  JImageInfo = interface(IJavaInstance)
    ['{8BDEBFE0-A572-4F6C-B0E6-1ED9445B5835}']
    function getRotationDegrees: Integer; cdecl;
    function getTagBundle: JTagBundle; cdecl;
    function getTimestamp: Int64; cdecl;
    procedure populateExifData(builder: JExifData_Builder); cdecl;
  end;
  TJImageInfo = class(TJavaGenericImport<JImageInfoClass, JImageInfo>) end;

  JImageProxy_PlaneProxyClass = interface(IJavaClass)
    ['{DF362DF8-3503-46EA-924A-37885CAB7F60}']
  end;

  [JavaSignature('androidx/camera/core/ImageProxy$PlaneProxy')]
  JImageProxy_PlaneProxy = interface(IJavaInstance)
    ['{8EAEA500-1FC1-42CA-832B-AA3C4E2362FA}']
    function getBuffer: JByteBuffer; cdecl;
    function getPixelStride: Integer; cdecl;
    function getRowStride: Integer; cdecl;
  end;
  TJImageProxy_PlaneProxy = class(TJavaGenericImport<JImageProxy_PlaneProxyClass, JImageProxy_PlaneProxy>) end;

  JImageProxyClass = interface(JAutoCloseableClass)
    ['{538B03B7-0836-47EC-8AD6-F96527653766}']
  end;

  [JavaSignature('androidx/camera/core/ImageProxy')]
  JImageProxy = interface(JAutoCloseable)
    ['{57EBBC77-CF84-4BBE-AE6C-6D30B5973156}']
    procedure close; cdecl;
    function getCropRect: JRect; cdecl;
    function getFormat: Integer; cdecl;
    function getHeight: Integer; cdecl;
    function getImage: JImage; cdecl;
    function getImageInfo: JImageInfo; cdecl;
    function getPlanes: TJavaObjectArray<JImageProxy_PlaneProxy>; cdecl;
    function getWidth: Integer; cdecl;
    procedure setCropRect(rect: JRect); cdecl;
  end;
  TJImageProxy = class(TJavaGenericImport<JImageProxyClass, JImageProxy>) end;

  JImageReaderProxy_OnImageAvailableListenerClass = interface(IJavaClass)
    ['{42684831-DBEC-46EF-A0C5-0408089B519B}']
  end;

  [JavaSignature('androidx/camera/core/impl/ImageReaderProxy$OnImageAvailableListener')]
  JImageReaderProxy_OnImageAvailableListener = interface(IJavaInstance)
    ['{8405FBF7-201A-4279-A2CE-FE12256A8209}']
    procedure onImageAvailable(imageReaderProxy: JImageReaderProxy); cdecl;
  end;
  TJImageReaderProxy_OnImageAvailableListener = class(TJavaGenericImport<JImageReaderProxy_OnImageAvailableListenerClass,
    JImageReaderProxy_OnImageAvailableListener>) end;

  JImageReaderProxyClass = interface(IJavaClass)
    ['{7239499A-AA1D-4327-803A-09D038623510}']
  end;

  [JavaSignature('androidx/camera/core/impl/ImageReaderProxy')]
  JImageReaderProxy = interface(IJavaInstance)
    ['{C883E1B8-09DE-490C-AB9F-F3E6E3D60548}']
    function acquireLatestImage: JImageProxy; cdecl;
    function acquireNextImage: JImageProxy; cdecl;
    procedure clearOnImageAvailableListener; cdecl;
    procedure close; cdecl;
    function getHeight: Integer; cdecl;
    function getImageFormat: Integer; cdecl;
    function getMaxImages: Integer; cdecl;
    function getSurface: JSurface; cdecl;
    function getWidth: Integer; cdecl;
    procedure setOnImageAvailableListener(onImageAvailableListener: JImageReaderProxy_OnImageAvailableListener; executor: JExecutor); cdecl;
  end;
  TJImageReaderProxy = class(TJavaGenericImport<JImageReaderProxyClass, JImageReaderProxy>) end;

  JImageReaderProxyProviderClass = interface(IJavaClass)
    ['{8C413A55-C527-485B-ABDB-07A5BDF06DCD}']
  end;

  [JavaSignature('androidx/camera/core/ImageReaderProxyProvider')]
  JImageReaderProxyProvider = interface(IJavaInstance)
    ['{B0E6320B-1441-45EA-820D-FAEBD295A63F}']
    function newInstance(i: Integer; i1: Integer; i2: Integer; i3: Integer; l: Int64): JImageReaderProxy; cdecl;
  end;
  TJImageReaderProxyProvider = class(TJavaGenericImport<JImageReaderProxyProviderClass, JImageReaderProxyProvider>) end;

  JImageAnalysisConfigClass = interface(JUseCaseConfigClass)
    ['{9D32B516-965B-49D6-ABE3-5CD63D03FAF9}']
    {class} function _GetOPTION_BACKPRESSURE_STRATEGY: JConfig_Option; cdecl;
    {class} function _GetOPTION_IMAGE_QUEUE_DEPTH: JConfig_Option; cdecl;
    {class} function _GetOPTION_IMAGE_READER_PROXY_PROVIDER: JConfig_Option; cdecl;
    {class} function init(optionsBundle: JOptionsBundle): JImageAnalysisConfig; cdecl;
    {class} property OPTION_BACKPRESSURE_STRATEGY: JConfig_Option read _GetOPTION_BACKPRESSURE_STRATEGY;
    {class} property OPTION_IMAGE_QUEUE_DEPTH: JConfig_Option read _GetOPTION_IMAGE_QUEUE_DEPTH;
    {class} property OPTION_IMAGE_READER_PROXY_PROVIDER: JConfig_Option read _GetOPTION_IMAGE_READER_PROXY_PROVIDER;
  end;

  [JavaSignature('androidx/camera/core/impl/ImageAnalysisConfig')]
  JImageAnalysisConfig = interface(JUseCaseConfig)
    ['{FED0B9F4-D173-4E99-BA65-2C6985D25EBF}']
    function getBackpressureStrategy: Integer; cdecl; overload;
    function getBackpressureStrategy(i: Integer): Integer; cdecl; overload;
    function getConfig: Jimpl_Config; cdecl;
    function getImageQueueDepth: Integer; cdecl; overload;
    function getImageQueueDepth(i: Integer): Integer; cdecl; overload;
    function getImageReaderProxyProvider: JImageReaderProxyProvider; cdecl;
    function getInputFormat: Integer; cdecl;
  end;
  TJImageAnalysisConfig = class(TJavaGenericImport<JImageAnalysisConfigClass, JImageAnalysisConfig>) end;

  JImageAnalysis_DefaultsClass = interface(JConfigProviderClass)
    ['{D7A4CCB3-7DBE-4862-AF1D-E4FCEFE4577D}']
    {class} function init: JImageAnalysis_Defaults; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ImageAnalysis$Defaults')]
  JImageAnalysis_Defaults = interface(JConfigProvider)
    ['{DA3DE173-370B-4245-B8AF-A30EB56BF784}']
    function getConfig: JImageAnalysisConfig; cdecl;
  end;
  TJImageAnalysis_Defaults = class(TJavaGenericImport<JImageAnalysis_DefaultsClass, JImageAnalysis_Defaults>) end;

  JImageAnalysisClass = interface(JUseCaseClass)
    ['{5D440BAD-B2B7-4C1D-AA86-24EFE8DCE339}']
    {class} function _GetDEFAULT_CONFIG: JImageAnalysis_Defaults; cdecl;
    {class} function _GetSTRATEGY_BLOCK_PRODUCER: Integer; cdecl;
    {class} function _GetSTRATEGY_KEEP_ONLY_LATEST: Integer; cdecl;
    {class} function _GetOUTPUT_IMAGE_FORMAT_RGBA_8888: Integer; cdecl;
    {class} function _GetOUTPUT_IMAGE_FORMAT_YUV_420_888: Integer; cdecl;
    {class} property DEFAULT_CONFIG: JImageAnalysis_Defaults read _GetDEFAULT_CONFIG;
    {class} property STRATEGY_BLOCK_PRODUCER: Integer read _GetSTRATEGY_BLOCK_PRODUCER;
    {class} property STRATEGY_KEEP_ONLY_LATEST: Integer read _GetSTRATEGY_KEEP_ONLY_LATEST;
    {class} property OUTPUT_IMAGE_FORMAT_RGBA_8888: Integer read _GetOUTPUT_IMAGE_FORMAT_RGBA_8888;
    {class} property OUTPUT_IMAGE_FORMAT_YUV_420_888: Integer read _GetOUTPUT_IMAGE_FORMAT_YUV_420_888;
  end;

  [JavaSignature('androidx/camera/core/ImageAnalysis')]
  JImageAnalysis = interface(JUseCase)
    ['{B85AFA57-E080-4FB2-8808-D9DE6F3D9BCB}']
    procedure clearAnalyzer; cdecl;
    function getBackpressureStrategy: Integer; cdecl;
    function getDefaultConfig(b: Boolean; useCaseConfigFactory: JUseCaseConfigFactory): JUseCaseConfig; cdecl;
    function getImageQueueDepth: Integer; cdecl;
    function getTargetRotation: Integer; cdecl;
    function getUseCaseConfigBuilder(config: Jimpl_Config): JUseCaseConfig_Builder; cdecl;
    procedure onAttached; cdecl;
    procedure onDetached; cdecl;
    procedure setAnalyzer(executor: JExecutor; analyzer: JImageAnalysis_Analyzer); cdecl;
    procedure setTargetRotation(i: Integer); cdecl;
    function toString: JString; cdecl;
  end;
  TJImageAnalysis = class(TJavaGenericImport<JImageAnalysisClass, JImageAnalysis>) end;

  JImageAnalysis_BuilderClass = interface(JUseCaseConfig_BuilderClass)
    ['{EE7B92BB-8745-4DFD-AFF9-0C8D914777B0}']
    {class} function init: JImageAnalysis_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ImageAnalysis$Builder')]
  JImageAnalysis_Builder = interface(JUseCaseConfig_Builder)
    ['{4184CB8C-4636-4E5F-869C-125174F86E4D}']
    function build: JImageAnalysis; cdecl;
    function setBackpressureStrategy(i: Integer): JImageAnalysis_Builder; cdecl;
    function setImageQueueDepth(i: Integer): JImageAnalysis_Builder; cdecl;
    function setOutputImageFormat(i: Integer): JImageAnalysis_Builder; cdecl;
    function setTargetResolution(size: Jutil_Size): JImageAnalysis_Builder; cdecl;
    function setTargetRotation(i: Integer): JImageAnalysis_Builder; cdecl;
  end;
  TJImageAnalysis_Builder = class(TJavaGenericImport<JImageAnalysis_BuilderClass, JImageAnalysis_Builder>) end;

  JImageAnalysis_AnalyzerClass = interface(IJavaClass)
    ['{E6E86871-1EEA-445E-A43B-5FCB8912914A}']
  end;

  [JavaSignature('androidx/camera/core/ImageAnalysis$Analyzer')]
  JImageAnalysis_Analyzer = interface(IJavaInstance)
    ['{F527BE60-5EFB-4A2B-A12C-344895BFD3B8}']
    procedure analyze(imageProxy: JImageProxy); cdecl;
    function getDefaultTargetResolution: Jutil_Size; cdecl;
    function getTargetCoordinateSystem: Integer; cdecl;
    procedure updateTransform(matrix: JMatrix); cdecl;
  end;
  TJImageAnalysis_Analyzer = class(TJavaGenericImport<JImageAnalysis_AnalyzerClass, JImageAnalysis_Analyzer>) end;

  JPreview_DefaultsClass = interface(JConfigProviderClass)
    ['{8D592EAF-9B1A-4F37-832F-B2B4A1EAA1ED}']
    {class} function init: JPreview_Defaults; cdecl;
  end;

  [JavaSignature('androidx/camera/core/Preview$Defaults')]
  JPreview_Defaults = interface(JConfigProvider)
    ['{05D73596-9F68-4A97-9B23-079FBBCBB047}']
    function getConfig: JPreviewConfig; cdecl;
  end;
  TJPreview_Defaults = class(TJavaGenericImport<JPreview_DefaultsClass, JPreview_Defaults>) end;

  JPreview_SurfaceProviderClass = interface(IJavaClass)
    ['{FCC1FDFE-42A1-40F0-AB9C-4AB4A330D963}']
  end;

  [JavaSignature('androidx/camera/core/Preview$SurfaceProvider')]
  JPreview_SurfaceProvider = interface(IJavaInstance)
    ['{1D296045-0660-41CD-80EC-469B4C3B43A4}']
    procedure onSurfaceRequested(surfaceRequest: JSurfaceRequest); cdecl;
  end;
  TJPreview_SurfaceProvider = class(TJavaGenericImport<JPreview_SurfaceProviderClass, JPreview_SurfaceProvider>) end;

  JImageProxyBundleClass = interface(IJavaClass)
    ['{455B0D4D-10EE-4961-9B61-5B135F1AF6D2}']
  end;

  [JavaSignature('androidx/camera/core/impl/ImageProxyBundle')]
  JImageProxyBundle = interface(IJavaInstance)
    ['{C90E7736-0A8C-480A-8790-61C36EE7446A}']
    function getCaptureIds: JList; cdecl;
    function getImageProxy(i: Integer): JListenableFuture; cdecl;
  end;
  TJImageProxyBundle = class(TJavaGenericImport<JImageProxyBundleClass, JImageProxyBundle>) end;

  JCaptureProcessorClass = interface(IJavaClass)
    ['{27514D8B-ECC7-47FF-A070-C1A50F6CDD91}']
  end;

  [JavaSignature('androidx/camera/core/impl/CaptureProcessor')]
  JCaptureProcessor = interface(IJavaInstance)
    ['{3F8449F7-9E58-46E6-8E0E-C71EEAB3550B}']
    procedure onOutputSurface(surface: JSurface; i: Integer); cdecl;
    procedure onResolutionUpdate(size: Jutil_Size); cdecl;
    procedure process(imageProxyBundle: JImageProxyBundle); cdecl;
  end;
  TJCaptureProcessor = class(TJavaGenericImport<JCaptureProcessorClass, JCaptureProcessor>) end;

  JCaptureStageClass = interface(IJavaClass)
    ['{48A04757-1677-4B04-A24E-3DFE3D385AD3}']
  end;

  [JavaSignature('androidx/camera/core/impl/CaptureStage')]
  JCaptureStage = interface(IJavaInstance)
    ['{B16AFD2D-16B7-4C41-B572-2D1D6976A3BD}']
    function getCaptureConfig: JCaptureConfig; cdecl;
    function getId: Integer; cdecl;
  end;
  TJCaptureStage = class(TJavaGenericImport<JCaptureStageClass, JCaptureStage>) end;

  JCaptureStage_DefaultCaptureStageClass = interface(JCaptureStageClass)
    ['{966C6AFE-E56E-49B2-8237-17C356D3C30A}']
    {class} function init: JCaptureStage_DefaultCaptureStage; cdecl;
  end;

  [JavaSignature('androidx/camera/core/impl/CaptureStage$DefaultCaptureStage')]
  JCaptureStage_DefaultCaptureStage = interface(JCaptureStage)
    ['{F765D478-C82E-411A-AB1B-A65B493D4C74}']
    function getCaptureConfig: JCaptureConfig; cdecl;
    function getId: Integer; cdecl;
  end;
  TJCaptureStage_DefaultCaptureStage = class(TJavaGenericImport<JCaptureStage_DefaultCaptureStageClass, JCaptureStage_DefaultCaptureStage>) end;

  JImageInfoProcessorClass = interface(IJavaClass)
    ['{8055B815-A2B5-432D-83A4-EC23D93FA839}']
  end;

  [JavaSignature('androidx/camera/core/impl/ImageInfoProcessor')]
  JImageInfoProcessor = interface(IJavaInstance)
    ['{C52FE672-9CA5-4CC4-9F61-E370450894BF}']
    function getCaptureStage: JCaptureStage; cdecl;
    function process(imageInfo: JImageInfo): Boolean; cdecl;
  end;
  TJImageInfoProcessor = class(TJavaGenericImport<JImageInfoProcessorClass, JImageInfoProcessor>) end;

  JPreviewConfigClass = interface(JUseCaseConfigClass)
    ['{EBB37D7A-F651-400A-B238-DA0FC5132AC3}']
    {class} function _GetIMAGE_INFO_PROCESSOR: JConfig_Option; cdecl;
    {class} function _GetOPTION_PREVIEW_CAPTURE_PROCESSOR: JConfig_Option; cdecl;
    {class} function init(optionsBundle: JOptionsBundle): JPreviewConfig; cdecl;
    {class} property IMAGE_INFO_PROCESSOR: JConfig_Option read _GetIMAGE_INFO_PROCESSOR;
    {class} property OPTION_PREVIEW_CAPTURE_PROCESSOR: JConfig_Option read _GetOPTION_PREVIEW_CAPTURE_PROCESSOR;
  end;

  [JavaSignature('androidx/camera/core/impl/PreviewConfig')]
  JPreviewConfig = interface(JUseCaseConfig)
    ['{54E83AA4-2367-4DDA-8AF0-B9F498D0A4FE}']
    function getCaptureProcessor: JCaptureProcessor; cdecl; overload;
    function getCaptureProcessor(captureProcessor: JCaptureProcessor): JCaptureProcessor; cdecl; overload;
    function getConfig: Jimpl_Config; cdecl;
    function getImageInfoProcessor(imageInfoProcessor: JImageInfoProcessor): JImageInfoProcessor; cdecl; overload;
    function getInputFormat: Integer; cdecl;
  end;
  TJPreviewConfig = class(TJavaGenericImport<JPreviewConfigClass, JPreviewConfig>) end;

  JMutableConfigClass = interface(Jimpl_ConfigClass)
    ['{A2AAD8BE-DD7B-469A-8EC1-1554026BEDED}']
  end;

  [JavaSignature('androidx/camera/core/impl/MutableConfig')]
  JMutableConfig = interface(Jimpl_Config)
    ['{F2A85577-9CF4-4EBB-AE5F-52EAA9762E69}']
    //*** procedure insertOption(option: JConfig_Option; valueT: J); cdecl; overload;
    //*** procedure insertOption(option: JConfig_Option; optionPriority: JConfig_OptionPriority; valueT: J); cdecl; overload;
    //*** function removeOption(option: JConfig_Option): J; cdecl;
  end;
  TJMutableConfig = class(TJavaGenericImport<JMutableConfigClass, JMutableConfig>) end;

  JUseCase_EventCallbackClass = interface(IJavaClass)
    ['{260CCDE9-C9A7-4B3D-939C-D8C9BC7643E1}']
  end;

  [JavaSignature('androidx/camera/core/UseCase$EventCallback')]
  JUseCase_EventCallback = interface(IJavaInstance)
    ['{1DD7D69E-542F-4CCE-ACF9-EA03C262E9DA}']
    procedure onAttach(cameraInfo: JCameraInfo); cdecl;
    procedure onDetach; cdecl;
  end;
  TJUseCase_EventCallback = class(TJavaGenericImport<JUseCase_EventCallbackClass, JUseCase_EventCallback>) end;

  JPreview_BuilderClass = interface(JUseCaseConfig_BuilderClass)
    ['{22E61F3D-933F-4098-A477-F54D8BE5B8EA}']
    {class} function fromConfig(previewConfig: JPreviewConfig): JPreview_Builder; cdecl; overload;
    {class} function init: JPreview_Builder; cdecl;//Deprecated
  end;

  [JavaSignature('androidx/camera/core/Preview$Builder')]
  JPreview_Builder = interface(JUseCaseConfig_Builder)
    ['{07C3A678-477A-4E8C-A08D-B3F27B93ED8C}']
    function build: JPreview; cdecl;
    function getMutableConfig: JMutableConfig; cdecl;
    function getUseCaseConfig: JPreviewConfig; cdecl;
    function setBackgroundExecutor(executor: JExecutor): JPreview_Builder; cdecl;
    function setCameraSelector(cameraSelector: JCameraSelector): JPreview_Builder; cdecl;
    function setCaptureOptionUnpacker(optionUnpacker: JCaptureConfig_OptionUnpacker): JPreview_Builder; cdecl;
    function setCaptureProcessor(captureProcessor: JCaptureProcessor): JPreview_Builder; cdecl;
    function setDefaultCaptureConfig(captureConfig: JCaptureConfig): JPreview_Builder; cdecl;
    function setDefaultResolution(size: Jutil_Size): JPreview_Builder; cdecl;
    function setDefaultSessionConfig(sessionConfig: JSessionConfig): JPreview_Builder; cdecl;
    function setImageInfoProcessor(imageInfoProcessor: JImageInfoProcessor): JPreview_Builder; cdecl;
    function setMaxResolution(size: Jutil_Size): JPreview_Builder; cdecl;
    function setSessionOptionUnpacker(optionUnpacker: JSessionConfig_OptionUnpacker): JPreview_Builder; cdecl;
    function setSupportedResolutions(list: JList): JPreview_Builder; cdecl;
    function setSurfaceOccupancyPriority(i: Integer): JPreview_Builder; cdecl;
    function setTargetAspectRatio(i: Integer): JPreview_Builder; cdecl;
    function setTargetClass(class_: Jlang_Class): JPreview_Builder; cdecl;
    function setTargetName(string_: JString): JPreview_Builder; cdecl;
    function setTargetResolution(size: Jutil_Size): JPreview_Builder; cdecl;
    function setTargetRotation(i: Integer): JPreview_Builder; cdecl;
    function setUseCaseEventCallback(eventCallback: JUseCase_EventCallback): JPreview_Builder; cdecl;
  end;
  TJPreview_Builder = class(TJavaGenericImport<JPreview_BuilderClass, JPreview_Builder>) end;

  JPreviewClass = interface(JUseCaseClass)
    ['{CFD97754-C93C-4C1C-96ED-789DB3796A0B}']
    {class} function _GetDEFAULT_CONFIG: JPreview_Defaults; cdecl;
    {class} function init(previewConfig: JPreviewConfig): JPreview; cdecl;
    {class} property DEFAULT_CONFIG: JPreview_Defaults read _GetDEFAULT_CONFIG;
  end;

  [JavaSignature('androidx/camera/core/Preview')]
  JPreview = interface(JUseCase)
    ['{A12D0CD0-BC5F-4F3C-A813-87AC875BB6A7}']
    function getDefaultConfig(b: Boolean; useCaseConfigFactory: JUseCaseConfigFactory): JUseCaseConfig; cdecl;
    function getTargetRotation: Integer; cdecl;
    function getUseCaseConfigBuilder(config: Jimpl_Config): JUseCaseConfig_Builder; cdecl;
    procedure onDetached; cdecl;
    procedure setSurfaceProvider(surfaceProvider: JPreview_SurfaceProvider); cdecl; overload;
    procedure setSurfaceProvider(executor: JExecutor; surfaceProvider: JPreview_SurfaceProvider); cdecl; overload;
    procedure setTargetRotation(i: Integer); cdecl;
    procedure setViewPortCropRect(rect: JRect); cdecl;
    function toString: JString; cdecl;
  end;
  TJPreview = class(TJavaGenericImport<JPreviewClass, JPreview>) end;

  JSensorRotationListenerClass = interface(JOrientationEventListenerClass)
    ['{284A9289-2334-4374-BA81-509104119152}']
    {class} function _GetINVALID_SURFACE_ROTATION: Integer; cdecl;
    {class} function init(context: JContext): JSensorRotationListener; cdecl;
    {class} property INVALID_SURFACE_ROTATION: Integer read _GetINVALID_SURFACE_ROTATION;
  end;

  [JavaSignature('androidx/camera/view/SensorRotationListener')]
  JSensorRotationListener = interface(JOrientationEventListener)
    ['{C49B8EE8-2EFF-4B5B-91D6-4F1805147E6F}']
    procedure onOrientationChanged(i: Integer); cdecl;
    procedure onRotationChanged(i: Integer); cdecl;
  end;
  TJSensorRotationListener = class(TJavaGenericImport<JSensorRotationListenerClass, JSensorRotationListener>) end;

  JVideoCaptureConfigClass = interface(JUseCaseConfigClass)
    ['{F312CC25-9F72-412C-9960-F642B0703FC8}']
    {class} function _GetOPTION_AUDIO_BIT_RATE: JConfig_Option; cdecl;
    {class} function _GetOPTION_AUDIO_CHANNEL_COUNT: JConfig_Option; cdecl;
    {class} function _GetOPTION_AUDIO_MIN_BUFFER_SIZE: JConfig_Option; cdecl;
    {class} function _GetOPTION_AUDIO_RECORD_SOURCE: JConfig_Option; cdecl;
    {class} function _GetOPTION_AUDIO_SAMPLE_RATE: JConfig_Option; cdecl;
    {class} function _GetOPTION_BIT_RATE: JConfig_Option; cdecl;
    {class} function _GetOPTION_INTRA_FRAME_INTERVAL: JConfig_Option; cdecl;
    {class} function _GetOPTION_VIDEO_FRAME_RATE: JConfig_Option; cdecl;
    {class} function init(optionsBundle: JOptionsBundle): JVideoCaptureConfig; cdecl;
    {class} property OPTION_AUDIO_BIT_RATE: JConfig_Option read _GetOPTION_AUDIO_BIT_RATE;
    {class} property OPTION_AUDIO_CHANNEL_COUNT: JConfig_Option read _GetOPTION_AUDIO_CHANNEL_COUNT;
    {class} property OPTION_AUDIO_MIN_BUFFER_SIZE: JConfig_Option read _GetOPTION_AUDIO_MIN_BUFFER_SIZE;
    {class} property OPTION_AUDIO_RECORD_SOURCE: JConfig_Option read _GetOPTION_AUDIO_RECORD_SOURCE;
    {class} property OPTION_AUDIO_SAMPLE_RATE: JConfig_Option read _GetOPTION_AUDIO_SAMPLE_RATE;
    {class} property OPTION_BIT_RATE: JConfig_Option read _GetOPTION_BIT_RATE;
    {class} property OPTION_INTRA_FRAME_INTERVAL: JConfig_Option read _GetOPTION_INTRA_FRAME_INTERVAL;
    {class} property OPTION_VIDEO_FRAME_RATE: JConfig_Option read _GetOPTION_VIDEO_FRAME_RATE;
  end;

  [JavaSignature('androidx/camera/core/impl/VideoCaptureConfig')]
  JVideoCaptureConfig = interface(JUseCaseConfig)
    ['{A56927D9-12E6-4A79-9A37-A665FE61BC7F}']
    function getAudioBitRate: Integer; cdecl; overload;
    function getAudioBitRate(i: Integer): Integer; cdecl; overload;
    function getAudioChannelCount: Integer; cdecl; overload;
    function getAudioChannelCount(i: Integer): Integer; cdecl; overload;
    function getAudioMinBufferSize: Integer; cdecl; overload;
    function getAudioMinBufferSize(i: Integer): Integer; cdecl; overload;
    function getAudioRecordSource: Integer; cdecl; overload;
    function getAudioRecordSource(i: Integer): Integer; cdecl; overload;
    function getAudioSampleRate: Integer; cdecl; overload;
    function getAudioSampleRate(i: Integer): Integer; cdecl; overload;
    function getBitRate: Integer; cdecl; overload;
    function getBitRate(i: Integer): Integer; cdecl; overload;
    function getConfig: Jimpl_Config; cdecl;
    function getIFrameInterval: Integer; cdecl; overload;
    function getIFrameInterval(i: Integer): Integer; cdecl; overload;
    function getInputFormat: Integer; cdecl;
    function getVideoFrameRate: Integer; cdecl; overload;
    function getVideoFrameRate(i: Integer): Integer; cdecl; overload;
  end;
  TJVideoCaptureConfig = class(TJavaGenericImport<JVideoCaptureConfigClass, JVideoCaptureConfig>) end;

  JVideoCapture_DefaultsClass = interface(JConfigProviderClass)
    ['{89D53D5E-4EE1-4AC1-9E29-5358D57F0333}']
    {class} function init: JVideoCapture_Defaults; cdecl;
  end;

  [JavaSignature('androidx/camera/core/VideoCapture$Defaults')]
  JVideoCapture_Defaults = interface(JConfigProvider)
    ['{7695C1D6-894A-466D-9038-6BC43BCEF8BE}']
    function getConfig: JVideoCaptureConfig; cdecl;
  end;
  TJVideoCapture_Defaults = class(TJavaGenericImport<JVideoCapture_DefaultsClass, JVideoCapture_Defaults>) end;

  JVideoCapture_MetadataClass = interface(JObjectClass)
    ['{2A7AD7AC-2F4E-4E95-B007-EB3CC22A74AB}']
    {class} function init: JVideoCapture_Metadata; cdecl;
  end;

  [JavaSignature('androidx/camera/core/VideoCapture$Metadata')]
  JVideoCapture_Metadata = interface(JObject)
    ['{A905E7F8-0EBE-45D1-A0C6-B0D7CCDC5978}']
    function _Getlocation: JLocation; cdecl;
    procedure _Setlocation(Value: JLocation); cdecl;
    property location: JLocation read _Getlocation write _Setlocation;
  end;
  TJVideoCapture_Metadata = class(TJavaGenericImport<JVideoCapture_MetadataClass, JVideoCapture_Metadata>) end;

  JVideoCapture_OutputFileResultsClass = interface(JObjectClass)
    ['{D0618E82-1BF9-4946-8B9B-89C060C65B6D}']
    {class} function init(uri: Jnet_Uri): JVideoCapture_OutputFileResults; cdecl;
  end;

  [JavaSignature('androidx/camera/core/VideoCapture$OutputFileResults')]
  JVideoCapture_OutputFileResults = interface(JObject)
    ['{FDC43F09-DE30-46E9-A697-A094CBE18C44}']
    function getSavedUri: Jnet_Uri; cdecl;
  end;
  TJVideoCapture_OutputFileResults = class(TJavaGenericImport<JVideoCapture_OutputFileResultsClass, JVideoCapture_OutputFileResults>) end;

  JVideoCapture_OnVideoSavedCallbackClass = interface(IJavaClass)
    ['{D134629C-CDED-456E-A599-F36CBAF337C2}']
  end;

  [JavaSignature('androidx/camera/core/VideoCapture$OnVideoSavedCallback')]
  JVideoCapture_OnVideoSavedCallback = interface(IJavaInstance)
    ['{24B6F310-1162-47D3-AF2B-F3206A87F8DC}']
    procedure onError(i: Integer; string_: JString; throwable: JThrowable); cdecl;
    procedure onVideoSaved(outputFileResults: JVideoCapture_OutputFileResults); cdecl;
  end;
  TJVideoCapture_OnVideoSavedCallback = class(TJavaGenericImport<JVideoCapture_OnVideoSavedCallbackClass, JVideoCapture_OnVideoSavedCallback>) end;

  JVideoCapture_OutputFileOptionsClass = interface(JObjectClass)
    ['{793C980F-5334-49AF-8569-EEA6CB254641}']
    {class} function init(file_: JFile; fileDescriptor: JFileDescriptor; contentResolver: JContentResolver; uri: Jnet_Uri;
      contentValues: JContentValues; metadata: JVideoCapture_Metadata): JVideoCapture_OutputFileOptions; cdecl;
  end;

  [JavaSignature('androidx/camera/core/VideoCapture$OutputFileOptions')]
  JVideoCapture_OutputFileOptions = interface(JObject)
    ['{48C2BDD4-C86B-466E-B70A-F093229BBA1E}']
  end;
  TJVideoCapture_OutputFileOptions = class(TJavaGenericImport<JVideoCapture_OutputFileOptionsClass, JVideoCapture_OutputFileOptions>) end;

  Jvideo_OutputFileOptionsClass = interface(JObjectClass)
    ['{3A9D1C2E-5F8A-4B9D-9E7A-F2C3D4E5F6A1}']
  end;

  [JavaSignature('androidx/camera/video/FileOutputOptions')]
  Jvideo_OutputFileOptions = interface(JObject)
    ['{B2C3D4E5-F6A1-4B9D-9E7A-3A9D1C2E5F8A}']
  end;
  TJvideo_OutputFileOptions = class(TJavaGenericImport<Jvideo_OutputFileOptionsClass, Jvideo_OutputFileOptions>) end;

  Jvideo_OutputFileOptions_BuilderClass = interface(JObjectClass)
    ['{C3D4E5F6-A1B2-4B9D-9E7A-F2C3D4E5F6A1}']
    {class} function init(file_: JFile): Jvideo_OutputFileOptions_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/video/FileOutputOptions$Builder')]
  Jvideo_OutputFileOptions_Builder = interface(JObject)
    ['{D4E5F6A1-B2C3-4B9D-9E7A-F2C3D4E5F6A1}']
    function build: Jvideo_OutputFileOptions; cdecl;
  end;
  TJvideo_OutputFileOptions_Builder = class(TJavaGenericImport<Jvideo_OutputFileOptions_BuilderClass, Jvideo_OutputFileOptions_Builder>) end;

  JVideoCaptureClass = interface(JUseCaseClass)
    ['{E1F2A3B4-C5D6-4E7F-8A9B-0C1D2E3F4A5B}']
    {class} function withOutput(videoOutput: JVideoOutput): JVideoCapture; cdecl;
  end;

  [JavaSignature('androidx/camera/video/VideoOutput')]
  JVideoOutput = interface(IJavaInstance)
    ['{A1B2C3D4-E5F6-4A1B-8C9D-0E1F2A3B4C5D}']
  end;

  [JavaSignature('androidx/camera/video/VideoCapture')]
  JVideoCapture = interface(JUseCase)
    ['{F2A3B4C5-D6E1-4F2A-8B9C-0D1E2F3A4B5C}']
    function getOutput: JObject; cdecl;
  end;
  TJVideoCapture = class(TJavaGenericImport<JVideoCaptureClass, JVideoCapture>) end;

  JRecorderClass = interface(JObjectClass)
    ['{A1B2C3D4-E5F6-4A1B-8C9D-0E1F2A3B4C5D}']
  end;

  [JavaSignature('androidx/camera/video/Recorder')]
  JRecorder = interface(JVideoOutput)
    ['{B2C3D4E5-F6A1-4B2C-9D0E-1F2A3B4C5D6E}']
    function prepareRecording(context: JContext; outputFileOptions: Jvideo_OutputFileOptions): JPendingRecording; cdecl;
  end;
  TJRecorder = class(TJavaGenericImport<JRecorderClass, JRecorder>) end;

  JRecorder_BuilderClass = interface(JObjectClass)
    ['{C3D4E5F6-B7A8-4C1D-9E0A-1F2B3C4D5E6F}']
    {class} function init: JRecorder_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/video/Recorder$Builder')]
  JRecorder_Builder = interface(JObject)
    ['{D4E5F6A1-C8B9-4D2E-AF1B-2C3D4E5F6A1B}']
    function build: JRecorder; cdecl;
    function setExecutor(executor: JExecutor): JRecorder_Builder; cdecl;
    function setQualitySelector(qualitySelector: JQualitySelector): JRecorder_Builder; cdecl;
  end;
  TJRecorder_Builder = class(TJavaGenericImport<JRecorder_BuilderClass, JRecorder_Builder>) end;

  JVideoRecordEventClass = interface(JObjectClass)
    ['{E5F6A1B2-D9C0-4E3F-B02A-3B4C5D6E7F8A}']
  end;

  [JavaSignature('androidx/camera/video/VideoRecordEvent')]
  JVideoRecordEvent = interface(JObject)
    ['{F6A1B2C3-E0D1-4F4A-B13B-4C5D6E7F8A9B}']
  end;
  TJVideoRecordEvent = class(TJavaGenericImport<JVideoRecordEventClass, JVideoRecordEvent>) end;

  JPendingRecordingClass = interface(JObjectClass)
    ['{A1B2C3D4-F1E2-4D5C-B23C-4D5E6F7A8B9C}']
  end;

  [JavaSignature('androidx/camera/video/PendingRecording')]
  JPendingRecording = interface(JObject)
    ['{B2C3D4E5-02F1-4E6D-C34D-5E6F7A8B9C0D}']
    function start(executor: JExecutor; listener: Jutil_Consumer): JRecording; cdecl;
    function withAudioEnabled: JPendingRecording; cdecl;
  end;
  TJPendingRecording = class(TJavaGenericImport<JPendingRecordingClass, JPendingRecording>) end;

  JRecordingClass = interface(JObjectClass)
    ['{C3D4E5F6-1302-4F7E-D45E-6F7A8B9C0D1E}']
  end;

  [JavaSignature('androidx/camera/video/Recording')]
  JRecording = interface(JObject)
    ['{D4E5F6A1-2413-4E8F-E56F-7A8B9C0D1E2F}']
    procedure close; cdecl;
    procedure pause; cdecl;
    procedure resume; cdecl;
    procedure stop; cdecl;
  end;
  TJRecording = class(TJavaGenericImport<JRecordingClass, JRecording>) end;

  JViewPortClass = interface(JObjectClass)
    ['{03902949-07CE-4649-A019-1250A81F5AAF}']
    {class} function _GetFILL_CENTER: Integer; cdecl;
    {class} function _GetFILL_END: Integer; cdecl;
    {class} function _GetFILL_START: Integer; cdecl;
    {class} function _GetFIT: Integer; cdecl;
    {class} property FILL_CENTER: Integer read _GetFILL_CENTER;
    {class} property FILL_END: Integer read _GetFILL_END;
    {class} property FILL_START: Integer read _GetFILL_START;
    {class} property FIT: Integer read _GetFIT;
  end;

  [JavaSignature('androidx/camera/core/ViewPort')]
  JViewPort = interface(JObject)
    ['{636BEA9D-8F66-462B-811C-B17F2D37326A}']
    function getAspectRatio: JRational; cdecl;
    function getLayoutDirection: Integer; cdecl;
    function getRotation: Integer; cdecl;
    function getScaleType: Integer; cdecl;
  end;
  TJViewPort = class(TJavaGenericImport<JViewPortClass, JViewPort>) end;

  JViewPort_BuilderClass = interface(JObjectClass)
    ['{A1B2C3D4-E5F6-4A1B-8C9D-0E1F2A3B4C5D}']
    {class} function init(aspectRatio: JRational; rotation: Integer): JViewPort_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ViewPort$Builder')]
  JViewPort_Builder = interface(JObject)
    ['{B2C3D4E5-F6A1-4B2C-9D0E-1F2A3B4C5D6E}']
    function build: JViewPort; cdecl;
    function setScaleType(i: Integer): JViewPort_Builder; cdecl;
  end;
  TJViewPort_Builder = class(TJavaGenericImport<JViewPort_BuilderClass, JViewPort_Builder>) end;

  JOnVideoSavedCallbackClass = interface(IJavaClass)
    ['{BFA6AB21-B2CC-4F41-9FB1-F84F3707AA63}']
  end;

  [JavaSignature('androidx/camera/core/VideoCapture$OnVideoSavedCallback')]
  JOnVideoSavedCallback = interface(IJavaInstance)
    ['{24B6F310-1162-47D3-AF2B-F3206A87F8DC}']
    procedure onError(i: Integer; string_: JString; throwable: JThrowable); cdecl;
  end;
  TJOnVideoSavedCallback = class(TJavaGenericImport<JOnVideoSavedCallbackClass, JOnVideoSavedCallback>) end;

  JImageCaptureExceptionClass = interface(JExceptionClass)
    ['{7836E022-06FD-4287-BF37-E63C9C0A66FD}']
    {class} function init(i: Integer; string_: JString; throwable: JThrowable): JImageCaptureException; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ImageCaptureException')]
  JImageCaptureException = interface(JException)
    ['{6052C1F5-E9E4-4344-86AB-34859F3F8519}']
    function getImageCaptureError: Integer; cdecl;
  end;
  TJImageCaptureException = class(TJavaGenericImport<JImageCaptureExceptionClass, JImageCaptureException>) end;

  JImageCapture_OnImageCapturedCallbackClass = interface(JObjectClass)
    ['{A17214F0-FE1D-4708-A83C-C00BA4A05696}']
    {class} function init: JImageCapture_OnImageCapturedCallback; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ImageCapture$OnImageCapturedCallback')]
  JImageCapture_OnImageCapturedCallback = interface(IJavaInstance)
    ['{9D6F28E9-C42F-4C5C-9E4E-E45772EC475A}']
    procedure onCaptureSuccess(imageProxy: JImageProxy); cdecl;
    procedure onError(imageCaptureException: JImageCaptureException); cdecl;
  end;
  TJImageCapture_OnImageCapturedCallback = class(TJavaGenericImport<JImageCapture_OnImageCapturedCallbackClass,
    JImageCapture_OnImageCapturedCallback>) end;

  JImageCapture_MetadataClass = interface(JObjectClass)
    ['{D25C13E9-354D-4190-A0CD-50500FD1CA0F}']
    {class} function init: JImageCapture_Metadata; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ImageCapture$Metadata')]
  JImageCapture_Metadata = interface(JObject)
    ['{56BF9552-44FF-4374-98E5-1059612EDB00}']
    function getLocation: JLocation; cdecl;
    function isReversedHorizontal: Boolean; cdecl;
    function isReversedHorizontalSet: Boolean; cdecl;
    function isReversedVertical: Boolean; cdecl;
    procedure setLocation(location: JLocation); cdecl;
    procedure setReversedHorizontal(b: Boolean); cdecl;
    procedure setReversedVertical(b: Boolean); cdecl;
  end;
  TJImageCapture_Metadata = class(TJavaGenericImport<JImageCapture_MetadataClass, JImageCapture_Metadata>) end;

  JImageCapture_OutputFileOptionsClass = interface(JObjectClass)
    ['{C9E58862-5E9D-4F93-A8F5-C3DAB068F62D}']
    {class} function init(file_: JFile; contentResolver: JContentResolver; uri: Jnet_Uri; contentValues: JContentValues; outputStream: JOutputStream;
      metadata: JImageCapture_Metadata): JImageCapture_OutputFileOptions; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ImageCapture$OutputFileOptions')]
  JImageCapture_OutputFileOptions = interface(JObject)
    ['{43B11628-F939-453B-BF35-FEA6DC35F6B1}']
    function getMetadata: JImageCapture_Metadata; cdecl;
  end;
  TJImageCapture_OutputFileOptions = class(TJavaGenericImport<JImageCapture_OutputFileOptionsClass, JImageCapture_OutputFileOptions>) end;

  JImageCapture_OutputFileOptions_BuilderClass = interface(IJavaClass)
    ['{F2C79383-D0E1-4D6F-9204-7C78E298F27E}']
    {class} function init(file_: JFile): JImageCapture_OutputFileOptions_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ImageCapture$OutputFileOptions$Builder')]
  JImageCapture_OutputFileOptions_Builder = interface(IJavaInstance)
    ['{74F7549C-3E4E-43A1-AF38-660341B66D60}']
    function build: JImageCapture_OutputFileOptions; cdecl;
    function setMetadata(metadata: JImageCapture_Metadata): JImageCapture_OutputFileOptions_Builder; cdecl;
  end;
  TJImageCapture_OutputFileOptions_Builder = class(TJavaGenericImport<JImageCapture_OutputFileOptions_BuilderClass, JImageCapture_OutputFileOptions_Builder>) end;

  JImageCapture_OutputFileResultsClass = interface(JObjectClass)
    ['{45889170-64FE-4C20-8405-74B98B3C8C16}']
    {class} function init(uri: Jnet_Uri): JImageCapture_OutputFileResults; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ImageCapture$OutputFileResults')]
  JImageCapture_OutputFileResults = interface(JObject)
    ['{A3288DE7-D9F3-4FAF-B959-8E7737E6C3BC}']
    function getSavedUri: Jnet_Uri; cdecl;
  end;
  TJImageCapture_OutputFileResults = class(TJavaGenericImport<JImageCapture_OutputFileResultsClass, JImageCapture_OutputFileResults>) end;

  JImageCapture_OnImageSavedCallbackClass = interface(IJavaClass)
    ['{8590F036-BDDA-440A-81EE-3A7A90BD1BF9}']
  end;

  [JavaSignature('androidx/camera/core/ImageCapture$OnImageSavedCallback')]
  JImageCapture_OnImageSavedCallback = interface(IJavaInstance)
    ['{67A7B6BC-A116-4CA5-B2E2-5D6CC6BD9C52}']
    procedure onError(imageCaptureException: JImageCaptureException); cdecl;
    procedure onImageSaved(outputFileResults: JImageCapture_OutputFileResults); cdecl;
  end;
  TJImageCapture_OnImageSavedCallback = class(TJavaGenericImport<JImageCapture_OnImageSavedCallbackClass, JImageCapture_OnImageSavedCallback>) end;

  JImageCaptureClass = interface(JUseCaseClass)
    ['{98F84B01-4475-4702-8695-0219491CC03D}']
    {class} function _GetCAPTURE_MODE_MAXIMIZE_QUALITY: Integer; cdecl;
    {class} function _GetCAPTURE_MODE_MINIMIZE_LATENCY: Integer; cdecl;
    {class} function _GetFLASH_MODE_AUTO: Integer; cdecl;
    {class} function _GetFLASH_MODE_OFF: Integer; cdecl;
    {class} function _GetFLASH_MODE_ON: Integer; cdecl;
    {class} property CAPTURE_MODE_MAXIMIZE_QUALITY: Integer read _GetCAPTURE_MODE_MAXIMIZE_QUALITY;
    {class} property CAPTURE_MODE_MINIMIZE_LATENCY: Integer read _GetCAPTURE_MODE_MINIMIZE_LATENCY;
    {class} property FLASH_MODE_AUTO: Integer read _GetFLASH_MODE_AUTO;
    {class} property FLASH_MODE_OFF: Integer read _GetFLASH_MODE_OFF;
    {class} property FLASH_MODE_ON: Integer read _GetFLASH_MODE_ON;
  end;

  [JavaSignature('androidx/camera/core/ImageCapture')]
  JImageCapture = interface(JUseCase)
    ['{8841B9F4-136D-48BA-A69D-2A20B7FA0C05}']
    function getTargetRotation: Integer; cdecl;
    procedure takePicture(executor: JExecutor; callback: JImageCapture_OnImageCapturedCallback); cdecl; overload;
    procedure takePicture(outputFileOptions: JImageCapture_OutputFileOptions; executor: JExecutor; callback: JImageCapture_OnImageSavedCallback); cdecl; overload;
    procedure setFlashMode(i: Integer); cdecl;
    procedure setTargetRotation(i: Integer); cdecl;
  end;
  TJImageCapture = class(TJavaGenericImport<JImageCaptureClass, JImageCapture>) end;

  JImageCapture_BuilderClass = interface(JUseCaseConfig_BuilderClass)
    ['{C539A722-1B2F-4A9A-A372-84956C2B41C5}']
    {class} function init: JImageCapture_Builder; cdecl;
  end;

  [JavaSignature('androidx/camera/core/ImageCapture$Builder')]
  JImageCapture_Builder = interface(JUseCaseConfig_Builder)
    ['{9991475A-0E7E-4DB3-9366-64F4EDD68167}']
    function build: JImageCapture; cdecl;
    function setCaptureMode(i: Integer): JImageCapture_Builder; cdecl;
    function setTargetAspectRatio(i: Integer): JImageCapture_Builder; cdecl;
    function setTargetResolution(size: Jutil_Size): JImageCapture_Builder; cdecl;
    function setTargetRotation(i: Integer): JImageCapture_Builder; cdecl;
  end;
  TJImageCapture_Builder = class(TJavaGenericImport<JImageCapture_BuilderClass, JImageCapture_Builder>) end;

  JCameraControllerClass = interface(JObjectClass)
    ['{CE05A4F7-BB46-4153-91E7-852C80A0A754}']
    {class} function _GetIMAGE_ANALYSIS: Integer; cdecl;
    {class} function _GetIMAGE_CAPTURE: Integer; cdecl;
    {class} function _GetVIDEO_CAPTURE: Integer; cdecl;
    // {class} function _GetmCameraProvider: JProcessCameraProvider; cdecl; // Internal??
    {class} function _GetmCameraSelector: JCameraSelector; cdecl;
    {class} function _GetmImageAnalysis: JImageAnalysis; cdecl;
    {class} function _GetmPreview: JPreview; cdecl;
    {class} function _GetmSensorRotationListener: JSensorRotationListener; cdecl;
    {class} function _GetmSurfaceProvider: JPreview_SurfaceProvider; cdecl;
    {class} function _GetmVideoCapture: JVideoCapture; cdecl;
    {class} function _GetmVideoIsRecording: JAtomicBoolean; cdecl;
    {class} function _GetmViewPort: JViewPort; cdecl;
    {class} function init(context: JContext): JCameraController; cdecl;
    {class} property IMAGE_ANALYSIS: Integer read _GetIMAGE_ANALYSIS;
    {class} property IMAGE_CAPTURE: Integer read _GetIMAGE_CAPTURE;
    {class} property VIDEO_CAPTURE: Integer read _GetVIDEO_CAPTURE;
    {class} property mCameraSelector: JCameraSelector read _GetmCameraSelector;
    {class} property mImageAnalysis: JImageAnalysis read _GetmImageAnalysis;
    {class} property mPreview: JPreview read _GetmPreview;
    {class} property mSensorRotationListener: JSensorRotationListener read _GetmSensorRotationListener;
    {class} property mSurfaceProvider: JPreview_SurfaceProvider read _GetmSurfaceProvider;
    {class} property mVideoCapture: JVideoCapture read _GetmVideoCapture;
    {class} property mVideoIsRecording: JAtomicBoolean read _GetmVideoIsRecording;
    {class} property mViewPort: JViewPort read _GetmViewPort;
  end;

  JAspectRatioClass = interface(IJavaClass)
    ['{6968037C-7A1A-4927-BB91-885E4E4E42B4}']
    {class} function _GetRATIO_4_3: Integer; cdecl;
    {class} function _GetRATIO_16_9: Integer; cdecl;
    {class} property RATIO_4_3: Integer read _GetRATIO_4_3;
    {class} property RATIO_16_9: Integer read _GetRATIO_16_9;
  end;

  [JavaSignature('androidx/camera/core/AspectRatio')]
  JAspectRatio = interface(IJavaInstance)
    ['{B8A28751-68D7-49D5-8664-946761BB84CC}']
  end;
  TJAspectRatio = class(TJavaGenericImport<JAspectRatioClass, JAspectRatio>) end;

  [JavaSignature('androidx/camera/view/CameraController')]
  JCameraController = interface(JObject)
    ['{9E305813-EC91-4B9D-8D36-03A0BC3F313E}']
    procedure clearImageAnalysisAnalyzer; cdecl;
    function enableTorch(b: Boolean): JListenableFuture; cdecl;
    function getCameraInfo: JCameraInfo; cdecl;
    function getCameraSelector: JCameraSelector; cdecl;
    function getImageAnalysisBackpressureStrategy: Integer; cdecl;
    function getImageAnalysisImageQueueDepth: Integer; cdecl;
    function getImageCaptureFlashMode: Integer; cdecl;
    function getInitializationFuture: JListenableFuture; cdecl;
    function getTorchState: JLiveData; cdecl;
    function getZoomState: JLiveData; cdecl;
    function hasCamera(cameraSelector: JCameraSelector): Boolean; cdecl;
    function isImageAnalysisEnabled: Boolean; cdecl;
    function isImageCaptureEnabled: Boolean; cdecl;
    function isPinchToZoomEnabled: Boolean; cdecl;
    function isRecording: Boolean; cdecl;
    function isTapToFocusEnabled: Boolean; cdecl;
    function isVideoCaptureEnabled: Boolean; cdecl;
    procedure setCameraSelector(cameraSelector: JCameraSelector); cdecl;
    procedure setEnabledUseCases(i: Integer); cdecl;
    procedure setImageAnalysisAnalyzer(executor: JExecutor; analyzer: JImageAnalysis_Analyzer); cdecl;
    procedure setImageAnalysisBackpressureStrategy(i: Integer); cdecl;
    procedure setImageAnalysisImageQueueDepth(i: Integer); cdecl;
    procedure setImageCaptureFlashMode(i: Integer); cdecl;
    function setLinearZoom(f: Single): JListenableFuture; cdecl;
    procedure setPinchToZoomEnabled(b: Boolean); cdecl;
    procedure setTapToFocusEnabled(b: Boolean); cdecl;
    function setZoomRatio(f: Single): JListenableFuture; cdecl;
    procedure startRecording(outputFileOptions: Jvideo_OutputFileOptions; executor: JExecutor; onVideoSavedCallback: JOnVideoSavedCallback); cdecl;
    procedure stopRecording; cdecl;
    procedure takePicture(executor: JExecutor; onImageCapturedCallback: JImageCapture_OnImageCapturedCallback); cdecl; overload;
    procedure takePicture(outputFileOptions: JImageCapture_OutputFileOptions; executor: JExecutor;
      onImageSavedCallback: JImageCapture_OnImageSavedCallback); cdecl; overload;
  end;
  TJCameraController = class(TJavaGenericImport<JCameraControllerClass, JCameraController>) end;

  JMeteringPointClass = interface(JObjectClass)
    ['{94F1B7C1-2C7B-487B-9D01-CC45D38C8198}']
    {class} function init(f: Single; f1: Single; f2: Single; rational: JRational): JMeteringPoint; cdecl;
  end;

  [JavaSignature('androidx/camera/core/MeteringPoint')]
  JMeteringPoint = interface(JObject)
    ['{BA88A138-A5CF-4577-9A0C-E241DF690F0E}']
    function getSize: Single; cdecl;
    function getSurfaceAspectRatio: JRational; cdecl;
    function getX: Single; cdecl;
    function getY: Single; cdecl;
  end;
  TJMeteringPoint = class(TJavaGenericImport<JMeteringPointClass, JMeteringPoint>) end;

  JMeteringPointFactoryClass = interface(JObjectClass)
    ['{139F49B6-7729-4B16-A065-7937B162E978}']
    {class} function getDefaultPointSize: Single; cdecl;
    {class} function init: JMeteringPointFactory; cdecl; overload;
    {class} function init(rational: JRational): JMeteringPointFactory; cdecl; overload;
  end;

  [JavaSignature('androidx/camera/core/MeteringPointFactory')]
  JMeteringPointFactory = interface(JObject)
    ['{1A02B3C2-9471-4F5C-B206-216DA2B841FC}']
    function createPoint(f: Single; f1: Single): JMeteringPoint; cdecl; overload;
    function createPoint(f: Single; f1: Single; f2: Single): JMeteringPoint; cdecl; overload;
  end;
  TJMeteringPointFactory = class(TJavaGenericImport<JMeteringPointFactoryClass, JMeteringPointFactory>) end;

  JOutputTransformClass = interface(JObjectClass)
    ['{D7F89B0A-6C5C-42C7-9EC0-AE5DAE29452B}']
    {class} function init(matrix: JMatrix; size: Jutil_Size): JOutputTransform; cdecl;
  end;

  [JavaSignature('androidx/camera/view/transform/OutputTransform')]
  JOutputTransform = interface(JObject)
    ['{2A416722-15E1-4501-889C-4AEA2E909D01}']
    function _GetmMatrix: JMatrix; cdecl;
    property mMatrix: JMatrix read _GetmMatrix;
  end;
  TJOutputTransform = class(TJavaGenericImport<JOutputTransformClass, JOutputTransform>) end;

  JPreviewViewClass = interface(JFrameLayoutClass)
    ['{0E523E4C-67B2-41FD-AE72-A264D81635F8}']
    {class} function _GetDEFAULT_BACKGROUND_COLOR: Integer; cdecl;
    {class} function init(context: JContext): JPreviewView; cdecl; overload;
    {class} function init(context: JContext; attributeSet: JAttributeSet): JPreviewView; cdecl; overload;
    {class} function init(context: JContext; attributeSet: JAttributeSet; i: Integer): JPreviewView; cdecl; overload;
    {class} function init(context: JContext; attributeSet: JAttributeSet; i: Integer; i1: Integer): JPreviewView; cdecl; overload;
    {class} function shouldUseTextureView(surfaceRequest: JSurfaceRequest; implementationMode: JPreviewView_ImplementationMode): Boolean; cdecl;
    {class} property DEFAULT_BACKGROUND_COLOR: Integer read _GetDEFAULT_BACKGROUND_COLOR;
  end;

  [JavaSignature('androidx/camera/view/PreviewView')]
  JPreviewView = interface(JFrameLayout)
    ['{5CB8BDBB-5EBF-49E9-83C7-58742F272AD2}']
    function getBitmap: JBitmap; cdecl;
    function getController: JCameraController; cdecl;
    function getImplementationMode: JPreviewView_ImplementationMode; cdecl;
    function getMeteringPointFactory: JMeteringPointFactory; cdecl;
    function getOutputTransform: JOutputTransform; cdecl;
    function getPreviewStreamState: JLiveData; cdecl;
    function getScaleType: JPreviewView_ScaleType; cdecl;
    function getSurfaceProvider: JPreview_SurfaceProvider; cdecl;
    function getViewPort: JViewPort; cdecl; overload;
    function getViewPort(i: Integer): JViewPort; cdecl; overload;
    procedure onAttachedToWindow; cdecl;
    function onTouchEvent(motionEvent: JMotionEvent): Boolean; cdecl;
    function performClick: Boolean; cdecl;
    procedure redrawPreview; cdecl;
    procedure setController(cameraController: JCameraController); cdecl;
    procedure setImplementationMode(implementationMode: JPreviewView_ImplementationMode); cdecl;
    procedure setScaleType(scaleType: JPreviewView_ScaleType); cdecl;
  end;
  TJPreviewView = class(TJavaGenericImport<JPreviewViewClass, JPreviewView>) end;

  JPreviewView_ImplementationModeClass = interface(JEnumClass)
    ['{DEED7DE6-7C2B-4BF7-9474-02FA2B5C703B}']
    {class} function _GetCOMPATIBLE: JPreviewView_ImplementationMode; cdecl;
    {class} function _GetPERFORMANCE: JPreviewView_ImplementationMode; cdecl;
    {class} function fromId(i: Integer): JPreviewView_ImplementationMode; cdecl;
    {class} function valueOf(string_: JString): JPreviewView_ImplementationMode; cdecl;
    {class} function values: TJavaObjectArray<JPreviewView_ImplementationMode>; cdecl;
    {class} property COMPATIBLE: JPreviewView_ImplementationMode read _GetCOMPATIBLE;
    {class} property PERFORMANCE: JPreviewView_ImplementationMode read _GetPERFORMANCE;
  end;

  [JavaSignature('androidx/camera/view/PreviewView$ImplementationMode')]
  JPreviewView_ImplementationMode = interface(JEnum)
    ['{FCA419C5-03B7-46E8-B5DB-5BA661DB28E2}']
    function getId: Integer; cdecl;
  end;
  TJPreviewView_ImplementationMode = class(TJavaGenericImport<JPreviewView_ImplementationModeClass, JPreviewView_ImplementationMode>) end;

  JPreviewView_ScaleTypeClass = interface(JEnumClass)
    ['{959E4F1C-1522-4E71-A25A-DEB3B6FEB9DA}']
    {class} function _GetFILL_CENTER: JPreviewView_ScaleType; cdecl;
    {class} function _GetFILL_END: JPreviewView_ScaleType; cdecl;
    {class} function _GetFILL_START: JPreviewView_ScaleType; cdecl;
    {class} function _GetFIT_CENTER: JPreviewView_ScaleType; cdecl;
    {class} function _GetFIT_END: JPreviewView_ScaleType; cdecl;
    {class} function _GetFIT_START: JPreviewView_ScaleType; cdecl;
    {class} function fromId(i: Integer): JPreviewView_ScaleType; cdecl;
    {class} function valueOf(string_: JString): JPreviewView_ScaleType; cdecl;
    {class} function values: TJavaObjectArray<JPreviewView_ScaleType>; cdecl;
    {class} property FILL_CENTER: JPreviewView_ScaleType read _GetFILL_CENTER;
    {class} property FILL_END: JPreviewView_ScaleType read _GetFILL_END;
    {class} property FILL_START: JPreviewView_ScaleType read _GetFILL_START;
    {class} property FIT_CENTER: JPreviewView_ScaleType read _GetFIT_CENTER;
    {class} property FIT_END: JPreviewView_ScaleType read _GetFIT_END;
    {class} property FIT_START: JPreviewView_ScaleType read _GetFIT_START;
  end;

  [JavaSignature('androidx/camera/view/PreviewView$ScaleType')]
  JPreviewView_ScaleType = interface(JEnum)
    ['{96FCB859-49E1-41A2-ADE8-7312D6357101}']
    function getId: Integer; cdecl;
  end;
  TJPreviewView_ScaleType = class(TJavaGenericImport<JPreviewView_ScaleTypeClass, JPreviewView_ScaleType>) end;

  JPreviewViewImplementationClass = interface(JObjectClass)
    ['{8BD56D5F-4E38-4E1F-95BB-5223382B1432}']
    {class} function init(frameLayout: JFrameLayout; previewTransformation: JPreviewTransformation): JPreviewViewImplementation; cdecl;
  end;

  [JavaSignature('androidx/camera/view/PreviewViewImplementation')]
  JPreviewViewImplementation = interface(JObject)
    ['{6B9ED98F-238E-479C-8887-987FF9AA5BB3}']
    function getPreviewBitmap: JBitmap; cdecl;
    procedure onAttachedToWindow; cdecl;
    procedure onDetachedFromWindow; cdecl;
    procedure onSurfaceRequested(surfaceRequest: JSurfaceRequest;
      onSurfaceNotInUseListener: JPreviewViewImplementation_OnSurfaceNotInUseListener); cdecl;
    procedure redrawPreview; cdecl;
    function waitForNextFrame: JListenableFuture; cdecl;
  end;
  TJPreviewViewImplementation = class(TJavaGenericImport<JPreviewViewImplementationClass, JPreviewViewImplementation>) end;

  JPreviewViewImplementation_OnSurfaceNotInUseListenerClass = interface(IJavaClass)
    ['{BA1772F2-DC81-445F-8379-FC9FEC8BA240}']
  end;

  [JavaSignature('androidx/camera/view/PreviewViewImplementation$OnSurfaceNotInUseListener')]
  JPreviewViewImplementation_OnSurfaceNotInUseListener = interface(IJavaInstance)
    ['{8DEDBE10-5D7D-4684-9871-A16ABB72F8ED}']
    procedure onSurfaceNotInUse; cdecl;
  end;
  TJPreviewViewImplementation_OnSurfaceNotInUseListener = class(TJavaGenericImport<JPreviewViewImplementation_OnSurfaceNotInUseListenerClass,
    JPreviewViewImplementation_OnSurfaceNotInUseListener>) end;

  JPreviewViewMeteringPointFactoryClass = interface(JMeteringPointFactoryClass)
    ['{28176A83-5C6B-4B3D-B020-FE5FCF569F8D}']
    {class} function _GetINVALID_POINT: JPointF; cdecl;
    {class} property INVALID_POINT: JPointF read _GetINVALID_POINT;
  end;

  [JavaSignature('androidx/camera/view/PreviewViewMeteringPointFactory')]
  JPreviewViewMeteringPointFactory = interface(JMeteringPointFactory)
    ['{0F481110-ADA3-49E3-B0EC-11C094FD114A}']
    procedure recalculate(size: Jutil_Size; i: Integer); cdecl;
  end;
  TJPreviewViewMeteringPointFactory = class(TJavaGenericImport<JPreviewViewMeteringPointFactoryClass, JPreviewViewMeteringPointFactory>) end;

  JCamera2ConfigClass = interface(JObjectClass)
    ['{341EA4AA-A5B4-4F46-97EC-7D64C50BD160}']
    {class} function defaultConfig: JCameraXConfig; cdecl;
  end;

  [JavaSignature('androidx/camera/camera2/Camera2Config')]
  JCamera2Config = interface(JObject)
    ['{E21EFC7E-46BC-472A-9307-607FDD0E40FC}']
  end;
  TJCamera2Config = class(TJavaGenericImport<JCamera2ConfigClass, JCamera2Config>) end;

  JQualityClass = interface(IJavaClass)
    ['{B9A1B2C3-D4E5-4F6A-A1B2-C3D4E5F6A1B2}']
    {class} function _GetFHD: JQuality; cdecl;
    {class} function _GetHD: JQuality; cdecl;
    {class} function _GetSD: JQuality; cdecl;
    {class} function _GetUHD: JQuality; cdecl;
    {class} property FHD: JQuality read _GetFHD;
    {class} property HD: JQuality read _GetHD;
    {class} property SD: JQuality read _GetSD;
    {class} property UHD: JQuality read _GetUHD;
  end;

  [JavaSignature('androidx/camera/video/Quality')]
  JQuality = interface(IJavaInstance)
    ['{C9A1B2C3-D4E5-4F6A-A1B2-C3D4E5F6A1B3}']
  end;
  TJQuality = class(TJavaGenericImport<JQualityClass, JQuality>) end;

  JQualitySelectorClass = interface(IJavaClass)
    ['{D9A1B2C3-D4E5-4F6A-A1B2-C3D4E5F6A1B4}']
    {class} function &from(quality: JQuality): JQualitySelector; cdecl;
  end;

  [JavaSignature('androidx/camera/video/QualitySelector')]
  JQualitySelector = interface(IJavaInstance)
    ['{E9A1B2C3-D4E5-4F6A-A1B2-C3D4E5F6A1B5}']
  end;
  TJQualitySelector = class(TJavaGenericImport<JQualitySelectorClass, JQualitySelector>) end;

  JContextCompatClass = interface(IJavaClass)
    ['{6E7E91D1-789A-40C2-91A2-8926F76E237C}']
    {class} function getMainExecutor(context: JContext): JExecutor; cdecl;
  end;

  [JavaSignature('androidx/core/content/ContextCompat')]
  JContextCompat = interface(IJavaInstance)
    ['{7E79A171-884A-4927-B891-885E4E4E42B4}']
  end;
  TJContextCompat = class(TJavaGenericImport<JContextCompatClass, JContextCompat>) end;

implementation

end.

