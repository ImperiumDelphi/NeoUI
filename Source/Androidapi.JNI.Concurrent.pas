unit Androidapi.JNI.Concurrent;

interface

uses
  Androidapi.JNIBridge, 
  Androidapi.JNI.JavaTypes, 
  Androidapi.JNI.Java.Security;

type
  JAtomicBoolean = interface;
  JAtomicReference = interface;
  JExecutors = interface;
  JFuture = interface;
  JScheduledExecutorService = interface;

  JAtomicBooleanClass = interface(JObjectClass)
    ['{CFCDE992-013E-4C97-899A-20FF5F5650C1}']
    {class} function init(initialValue: Boolean): JAtomicBoolean; cdecl; overload;
    {class} function init: JAtomicBoolean; cdecl; overload;
    {class} procedure lazySet(newValue: Boolean); cdecl;
    {class} procedure &set(newValue: Boolean); cdecl;
    {class} function toString: JString; cdecl;
  end;

  [JavaSignature('java/util/concurrent/atomic/AtomicBoolean')]
  JAtomicBoolean = interface(JObject)
    ['{1E88A95B-D8B1-4C47-B59D-4960DAB5B43B}']
    function compareAndSet(expect: Boolean; update: Boolean): Boolean; cdecl;
    function &get: Boolean; cdecl;
    function getAndSet(newValue: Boolean): Boolean; cdecl;
    function weakCompareAndSet(expect: Boolean; update: Boolean): Boolean; cdecl;
  end;
  TJAtomicBoolean = class(TJavaGenericImport<JAtomicBooleanClass, JAtomicBoolean>) end;

  JAtomicReferenceClass = interface(JObjectClass)
    ['{61D377DA-E77F-44C0-B0EF-8BF73971CA51}']
    {class} function init(initialValue: JObject): JAtomicReference; cdecl; overload;
    {class} function init: JAtomicReference; cdecl; overload;
    {class} function getAndSet(newValue: JObject): JObject; cdecl;
    {class} procedure lazySet(newValue: JObject); cdecl;
    {class} procedure &set(newValue: JObject); cdecl;
  end;

  [JavaSignature('java/util/concurrent/atomic/AtomicReference')]
  JAtomicReference = interface(JObject)
    ['{2CF65985-CF13-4B4A-851E-CD0E1CCC9EA7}']
    function compareAndSet(expect: JObject; update: JObject): Boolean; cdecl;
    function &get: JObject; cdecl;
    function toString: JString; cdecl;
    function weakCompareAndSet(expect: JObject; update: JObject): Boolean; cdecl;
  end;
  TJAtomicReference = class(TJavaGenericImport<JAtomicReferenceClass, JAtomicReference>) end;

  JScheduledExecutorServiceClass = interface(IJavaClass)
    ['{0702C99B-0CB4-4CB0-8406-D164974A02CB}']
  end;

  [JavaSignature('java/util/concurrent/ScheduledExecutorService')]
  JScheduledExecutorService = interface(IJavaInstance)
    ['{5A9799B5-B7AA-4577-B77A-B097A9D94994}']
    function schedule(callable: JCallable; delay: Int64; &unit: JTimeUnit): JScheduledFuture; cdecl; overload;
    function schedule(runnable: JRunnable; delay: Int64; &unit: JTimeUnit): JScheduledFuture; cdecl; overload;
    function scheduleAtFixedRate(runnable: JRunnable; initialDelay: Int64; period: Int64; &unit: JTimeUnit): JScheduledFuture; cdecl;
    function scheduleWithFixedDelay(runnable: JRunnable; initialDelay: Int64; period: Int64; &unit: JTimeUnit): JScheduledFuture; cdecl;
  end;
  TJScheduledExecutorService = class(TJavaGenericImport<JScheduledExecutorServiceClass, JScheduledExecutorService>)
  end;

  JExecutorsClass = interface(JObjectClass)
    ['{EB3239F0-AF53-43BC-B92E-C0E329384BDC}']
    {class} function callable(task: JRunnable; result: JObject): JCallable; cdecl; overload;
    {class} function callable(task: JRunnable): JCallable; cdecl; overload;
    {class} function callable(action: JPrivilegedAction): JCallable; cdecl; overload;
    {class} function callable(action: JPrivilegedExceptionAction): JCallable; cdecl; overload;
    {class} function defaultThreadFactory: JThreadFactory; cdecl;
    {class} function newCachedThreadPool: JExecutorService; cdecl; overload;
    {class} function newCachedThreadPool(threadFactory: JThreadFactory): JExecutorService; cdecl; overload;
    {class} function newFixedThreadPool(nThreads: Integer): JExecutorService; cdecl; overload;
    {class} function newFixedThreadPool(nThreads: Integer; threadFactory: JThreadFactory): JExecutorService; cdecl; overload;
    {class} function newScheduledThreadPool(corePoolSize: Integer): JScheduledExecutorService; cdecl; overload;
    {class} function newScheduledThreadPool(corePoolSize: Integer; threadFactory: JThreadFactory): JScheduledExecutorService; cdecl; overload;
    {class} function newSingleThreadExecutor: JExecutorService; cdecl; overload;
    {class} function newSingleThreadExecutor(threadFactory: JThreadFactory): JExecutorService; cdecl; overload;
    {class} function newSingleThreadScheduledExecutor: JScheduledExecutorService; cdecl; overload;
    {class} function newSingleThreadScheduledExecutor(threadFactory: JThreadFactory): JScheduledExecutorService; cdecl; overload;
    {class} function privilegedCallable(callable: JCallable): JCallable; cdecl;
    {class} function privilegedCallableUsingCurrentClassLoader(callable: JCallable): JCallable; cdecl;
    {class} function privilegedThreadFactory: JThreadFactory; cdecl;
    {class} function unconfigurableExecutorService(executor: JExecutorService): JExecutorService; cdecl;
    {class} function unconfigurableScheduledExecutorService(executor: JScheduledExecutorService): JScheduledExecutorService; cdecl;
  end;

  [JavaSignature('java/util/concurrent/Executors')]
  JExecutors = interface(JObject)
    ['{504E00BD-E4E9-4500-B825-64E339499948}']
  end;
  TJExecutors = class(TJavaGenericImport<JExecutorsClass, JExecutors>) end;

  JFutureClass = interface(IJavaClass)
    ['{B7625B2E-4ED9-4252-9AEC-48B598F80C91}']
  end;

  [JavaSignature('java/util/concurrent/Future')]
  JFuture = interface(IJavaInstance)
    ['{169B45DB-6E66-4736-9E5A-98C8EDD609F1}']
    function cancel(boolean: Boolean): Boolean; cdecl;
    function get(long: Int64; timeunit: JTimeUnit): JObject; cdecl; overload;
    function get: JObject; cdecl; overload;
    function isCancelled: Boolean; cdecl;
    function isDone: Boolean; cdecl;
  end;
  TJFuture = class(TJavaGenericImport<JFutureClass, JFuture>) end;

implementation

end.

