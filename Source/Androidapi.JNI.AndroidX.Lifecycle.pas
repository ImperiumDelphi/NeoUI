unit Androidapi.JNI.AndroidX.Lifecycle;

interface

uses
  Androidapi.JNIBridge, 
  Androidapi.JNI.JavaTypes, 
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.Concurrent;

type
  JLiveData = interface;
  JMutableLiveData = interface;
  JLifecycle = interface;
  JLifecycleObserver = interface;
  JLifecycleOwner = interface;
  JLifecycle_State = interface;
  JProcessLifecycleOwner = interface;
  JLifecycleRegistry = interface;
  JViewModel = interface;
  JViewModelProvider_Factory = interface;
  JViewModelStore = interface;

  JLiveDataClass = interface(JObjectClass)
    ['{9895E79A-C1DD-4BD7-A60C-3FD1393D13C5}']
    {class} function init: JLiveData; cdecl;
  end;

  [JavaSignature('androidx/lifecycle/LiveData')]
  JLiveData = interface(JObject)
    ['{BCF6498C-290D-4517-ABB9-126AFAF87AB9}']
    function getValue: JObject; cdecl;
    function hasActiveObservers: Boolean; cdecl;
    function hasObservers: Boolean; cdecl;
    procedure observe(owner: JLifecycleOwner; observer: JLifecycleObserver); cdecl;
    procedure observeForever(observer: JLifecycleObserver); cdecl;
    procedure removeObserver(observer: JLifecycleObserver); cdecl;
    procedure removeObservers(owner: JLifecycleOwner); cdecl;
  end;
  TJLiveData = class(TJavaGenericImport<JLiveDataClass, JLiveData>) end;

  JMutableLiveDataClass = interface(JLiveDataClass)
    ['{8F9F3A42-3277-46BF-AB04-D8C1828296EF}']
    {class} function init: JMutableLiveData; cdecl;
  end;

  [JavaSignature('androidx/lifecycle/MutableLiveData')]
  JMutableLiveData = interface(JLiveData)
    ['{23C5F868-9AED-489E-AA6C-8C1836C4B163}']
    procedure postValue(object_: JObject); cdecl;
    procedure setValue(object_: JObject); cdecl;
  end;
  TJMutableLiveData = class(TJavaGenericImport<JMutableLiveDataClass, JMutableLiveData>) end;

  JLifecycleClass = interface(JObjectClass)
    ['{E631C0DF-F4A9-4E8F-A547-4C3388D47033}']
    {class} function init: JLifecycle; cdecl;
  end;

  [JavaSignature('androidx/lifecycle/Lifecycle')]
  JLifecycle = interface(JObject)
    ['{C986B6C1-82D8-4944-8D3C-1DE6AED6DEB3}']
    procedure addObserver(observer: JLifecycleObserver); cdecl;
    function getCurrentState: JLifecycle_State; cdecl;
    procedure removeObserver(observer: JLifecycleObserver); cdecl;
  end;
  TJLifecycle = class(TJavaGenericImport<JLifecycleClass, JLifecycle>) end;

  JLifecycleObserverClass = interface(IJavaClass)
    ['{AA681C70-A8E2-4FE6-BAD0-55CD88D9376E}']
  end;

  [JavaSignature('androidx/lifecycle/LifecycleObserver')]
  JLifecycleObserver = interface(IJavaInstance)
    ['{C60CC231-7551-4E26-BED3-0B2FFD51E566}']
  end;
  TJlifecycle_Observer = class(TJavaGenericImport<JLifecycleObserverClass, JLifecycleObserver>) end;

  JLifecycle_StateClass = interface(JEnumClass)
    ['{AF9B9307-A190-488B-9797-EB12ED7C73E5}']
    {class} function _GetCREATED: JLifecycle_State; cdecl;
    {class} function _GetDESTROYED: JLifecycle_State; cdecl;
    {class} function _GetINITIALIZED: JLifecycle_State; cdecl;
    {class} function _GetRESUMED: JLifecycle_State; cdecl;
    {class} function _GetSTARTED: JLifecycle_State; cdecl;
    {class} function valueOf(name: JString): JLifecycle_State; cdecl;
    {class} function values: TJavaObjectArray<JLifecycle_State>; cdecl;
    {class} property CREATED: JLifecycle_State read _GetCREATED;
    {class} property DESTROYED: JLifecycle_State read _GetDESTROYED;
    {class} property INITIALIZED: JLifecycle_State read _GetINITIALIZED;
    {class} property RESUMED: JLifecycle_State read _GetRESUMED;
    {class} property STARTED: JLifecycle_State read _GetSTARTED;
  end;

  [JavaSignature('androidx/lifecycle/Lifecycle$State')]
  JLifecycle_State = interface(JEnum)
    ['{1DCF4EB7-1B65-461F-A767-58D13D09D86F}']
    function isAtLeast(state: JLifecycle_State): Boolean; cdecl;
  end;
  TJLifecycle_State = class(TJavaGenericImport<JLifecycle_StateClass, JLifecycle_State>) end;

  JLifecycleRegistryClass = interface(JLifecycleClass)
    ['{D1A2B3C4-E5F6-7890-ABCD-EF1234567890}']
    {class} function init(provider: JLifecycleOwner): JLifecycleRegistry; cdecl;
  end;

  [JavaSignature('androidx/lifecycle/LifecycleRegistry')]
  JLifecycleRegistry = interface(JLifecycle)
    ['{A1B2C3D4-E5F6-7890-1234-567890ABCDEF}']
    procedure setCurrentState(state: JLifecycle_State); cdecl;
  end;
  TJLifecycleRegistry = class(TJavaGenericImport<JLifecycleRegistryClass, JLifecycleRegistry>) end;

  JLifecycleOwnerClass = interface(IJavaClass)
    ['{47620F12-80E9-4671-B84E-8401B4E2B84E}']
  end;

  [JavaSignature('androidx/lifecycle/LifecycleOwner')]
  JLifecycleOwner = interface(IJavaInstance)
    ['{8304FE77-1555-4724-AC9A-002AAC48DB2B}']
    function getLifecycle: JLifecycle; cdecl;
  end;
  TJLifecycleOwner = class(TJavaGenericImport<JLifecycleOwnerClass, JLifecycleOwner>) end;

  JProcessLifecycleOwnerClass = interface(JLifecycleOwnerClass)
    ['{7869F9F5-FD35-4238-B575-8EBFA16DEC84}']
    {class} function _GetTIMEOUT_MS: Int64; cdecl;
    {class} function &get: JLifecycleOwner; cdecl;
    {class} property TIMEOUT_MS: Int64 read _GetTIMEOUT_MS;
  end;

  [JavaSignature('androidx/lifecycle/ProcessLifecycleOwner')]
  JProcessLifecycleOwner = interface(JLifecycleOwner)
    ['{B5171823-4D85-4FE2-815C-964C9E8E73F7}']
    function getLifecycle: JLifecycle; cdecl;
  end;
  TJProcessLifecycleOwner = class(TJavaGenericImport<JProcessLifecycleOwnerClass, JProcessLifecycleOwner>) end;

  JViewModelClass = interface(JObjectClass)
    ['{4EFD2F09-0751-4D4A-B6D7-F6F7C2B1B6F6}']
    {class} function init: JViewModel; cdecl;
  end;

  [JavaSignature('androidx/lifecycle/ViewModel')]
  JViewModel = interface(JObject)
    ['{69E385A3-F9DD-4AB0-97D9-138C00D4F3E7}']
  end;
  TJViewModel = class(TJavaGenericImport<JViewModelClass, JViewModel>) end;

  JViewModelProvider_FactoryClass = interface(IJavaClass)
    ['{7E92F1AE-2288-42D5-994F-9399107FF69A}']
  end;

  [JavaSignature('androidx/lifecycle/ViewModelProvider$Factory')]
  JViewModelProvider_Factory = interface(IJavaInstance)
    ['{740C82C8-1693-457F-A616-90337D3494CE}']
    function create(modelClass: Jlang_Class): JViewModel; cdecl;
  end;
  TJViewModelProvider_Factory = class(TJavaGenericImport<JViewModelProvider_FactoryClass, JViewModelProvider_Factory>) end;

  JViewModelStoreClass = interface(JObjectClass)
    ['{2C4FF960-2A00-4411-9FF8-F7C663CC407E}']
    {class} function init: JViewModelStore; cdecl;
  end;

  [JavaSignature('androidx/lifecycle/ViewModelStore')]
  JViewModelStore = interface(JObject)
    ['{96AB1337-7D0A-48B4-AEEC-A8FFDF07B77F}']
    procedure clear; cdecl;
  end;
  TJViewModelStore = class(TJavaGenericImport<JViewModelStoreClass, JViewModelStore>) end;

implementation

end.

