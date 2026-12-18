unit Androidapi.JNI.Util2;

interface

uses
  Androidapi.JNIBridge, 
  Androidapi.JNI.JavaTypes, 
  Androidapi.JNI.App, 
  Androidapi.JNI.Os,
  Androidapi.JNI.Concurrent;

type
  JArrayDeque = interface;
  JExecutors = interface;
  JFormatter = interface;
  JInflater = interface;
  JLinkedHashSet = interface;
  JMap_Entry = interface;
  JNavigableMap = interface;
  JNavigableSet = interface;
  JSortedSet = interface;
  JTimerTask = interface;
  JTimer = interface;
  JTreeMap = interface;
  JStatus = interface;

  JExecutorsClass = interface(JObjectClass)
    ['{D67F2534-62E8-445B-9DFE-863B0E64B194}']
    {class} function callable(task: JRunnable; result: JObject): JCallable; cdecl; overload;
    {class} function callable(task: JRunnable): JCallable; cdecl; overload;
    // {class} function callable(action: JPrivilegedAction): JCallable; cdecl; overload;
    // {class} function callable(action: JPrivilegedExceptionAction): JCallable; cdecl; overload;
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
    ['{2CCF19D3-3895-435B-80F6-17B2E335EFD5}']
  end;
  TJExecutors = class(TJavaGenericImport<JExecutorsClass, JExecutors>) end;

  JArrayDequeClass = interface(JAbstractCollectionClass)
    ['{5BF3A658-0657-44DF-AB62-296181CB2455}']
    {class} function init: JArrayDeque; cdecl; overload;
    {class} function init(numElements: Integer): JArrayDeque; cdecl; overload;
    {class} function init(c: JCollection): JArrayDeque; cdecl; overload;
    {class} function add(e: JObject): Boolean; cdecl;
    {class} procedure addFirst(e: JObject); cdecl;
    {class} function &contains(o: JObject): Boolean; cdecl;
    {class} function descendingIterator: JIterator; cdecl;
    {class} function element: JObject; cdecl;
    {class} function isEmpty: Boolean; cdecl;
    {class} function iterator: JIterator; cdecl;
    {class} function offer(e: JObject): Boolean; cdecl;
    {class} function peekFirst: JObject; cdecl;
    {class} function peekLast: JObject; cdecl;
    {class} function poll: JObject; cdecl;
    {class} procedure push(e: JObject); cdecl;
    {class} function remove: JObject; cdecl; overload;
    {class} function remove(o: JObject): Boolean; cdecl; overload;
    {class} function removeLastOccurrence(o: JObject): Boolean; cdecl;
    {class} function size: Integer; cdecl;
    {class} function toArray: TJavaObjectArray<JObject>; cdecl; overload;
  end;

  [JavaSignature('java/util/ArrayDeque')]
  JArrayDeque = interface(JAbstractCollection)
    ['{9B166BDD-5F75-48DF-B3D0-01AEF0A48E92}']
    procedure addLast(e: JObject); cdecl;
    procedure clear; cdecl;
    function clone: JArrayDeque; cdecl;
    function getFirst: JObject; cdecl;
    function getLast: JObject; cdecl;
    function offerFirst(e: JObject): Boolean; cdecl;
    function offerLast(e: JObject): Boolean; cdecl;
    function peek: JObject; cdecl;
    function pollFirst: JObject; cdecl;
    function pollLast: JObject; cdecl;
    function pop: JObject; cdecl;
    function removeFirst: JObject; cdecl;
    function removeFirstOccurrence(o: JObject): Boolean; cdecl;
    function removeLast: JObject; cdecl;
    function toArray(a: TJavaObjectArray<JObject>): TJavaObjectArray<JObject>; cdecl; overload;
  end;
  TJArrayDeque = class(TJavaGenericImport<JArrayDequeClass, JArrayDeque>) end;

  JSortedSetClass = interface(JSetClass)
    ['{6DA8B962-B752-4ABC-8366-86E971C1E713}']
    {class} function last: JObject; cdecl;
    {class} function subSet(start: JObject; end_: JObject): JSortedSet; cdecl;
    {class} function tailSet(start: JObject): JSortedSet; cdecl;
  end;

  [JavaSignature('java/util/SortedSet')]
  JSortedSet = interface(JSet)
    ['{2057BEB1-BFB3-4CEF-B282-1F522191773A}']
    function comparator: JComparator; cdecl;
    function first: JObject; cdecl;
    function headSet(end_: JObject): JSortedSet; cdecl;
  end;
  TJSortedSet = class(TJavaGenericImport<JSortedSetClass, JSortedSet>) end;

  JNavigableSetClass = interface(JSortedSetClass)
    ['{0BD6A9FC-748D-412B-94B0-4B4451B4C48C}']
    {class} function ceiling(e: JObject): JObject; cdecl;
    {class} function headSet(toElement: JObject; inclusive: Boolean): JNavigableSet; cdecl; overload;
    {class} function headSet(toElement: JObject): JSortedSet; cdecl; overload;
    {class} function pollFirst: JObject; cdecl;
    {class} function pollLast: JObject; cdecl;
    {class} function subSet(fromElement: JObject; fromInclusive: Boolean; toElement: JObject; toInclusive: Boolean): JNavigableSet; cdecl; overload;
  end;

  [JavaSignature('java/util/NavigableSet')]
  JNavigableSet = interface(JSortedSet)
    ['{F6256915-5D4F-4F7E-A07B-67543358E5F6}']
    function descendingIterator: JIterator; cdecl;
    function descendingSet: JNavigableSet; cdecl;
    function floor(e: JObject): JObject; cdecl;
    function higher(e: JObject): JObject; cdecl;
    function iterator: JIterator; cdecl;
    function lower(e: JObject): JObject; cdecl;
    function subSet(fromElement: JObject; toElement: JObject): JSortedSet; cdecl; overload;
    function tailSet(fromElement: JObject; inclusive: Boolean): JNavigableSet; cdecl; overload;
    function tailSet(fromElement: JObject): JSortedSet; cdecl; overload;
  end;
  TJNavigableSet = class(TJavaGenericImport<JNavigableSetClass, JNavigableSet>) end;

  JMap_EntryClass = interface(IJavaClass)
    ['{7A7B1403-6FFB-4996-B80A-8E00D3FC22BB}']
    {class} function equals(object_: JObject): Boolean; cdecl;
    {class} function getKey: JObject; cdecl;
    {class} function getValue: JObject; cdecl;
  end;

  [JavaSignature('java/util/Map$Entry')]
  JMap_Entry = interface(IJavaInstance)
    ['{1826E615-0960-47AF-99BC-78CAFF8F7FB2}']
    function hashCode: Integer; cdecl;
    function setValue(object_: JObject): JObject; cdecl;
  end;
  TJMap_Entry = class(TJavaGenericImport<JMap_EntryClass, JMap_Entry>) end;

  JNavigableMapClass = interface(JSortedMapClass)
    ['{98D04162-E32A-4077-A812-BED85114C115}']
    {class} function ceilingEntry(key: JObject): JMap_Entry; cdecl;
    {class} function ceilingKey(key: JObject): JObject; cdecl;
    {class} function floorEntry(key: JObject): JMap_Entry; cdecl;
    {class} function floorKey(key: JObject): JObject; cdecl;
    {class} function headMap(toKey: JObject; inclusive: Boolean): JNavigableMap; cdecl; overload;
    {class} function lastEntry: JMap_Entry; cdecl;
    {class} function lowerEntry(key: JObject): JMap_Entry; cdecl;
    {class} function lowerKey(key: JObject): JObject; cdecl;
    {class} function pollLastEntry: JMap_Entry; cdecl;
    {class} function subMap(fromKey: JObject; fromInclusive: Boolean; toKey: JObject; toInclusive: Boolean): JNavigableMap; cdecl; overload;
    {class} function subMap(fromKey: JObject; toKey: JObject): JSortedMap; cdecl; overload;
  end;

  [JavaSignature('java/util/NavigableMap')]
  JNavigableMap = interface(JSortedMap)
    ['{0AF31D78-6D39-4B21-89D4-EEF1DD86680F}']
    function descendingKeySet: JNavigableSet; cdecl;
    function descendingMap: JNavigableMap; cdecl;
    function firstEntry: JMap_Entry; cdecl;
    function headMap(toKey: JObject): JSortedMap; cdecl; overload;
    function higherEntry(key: JObject): JMap_Entry; cdecl;
    function higherKey(key: JObject): JObject; cdecl;
    function navigableKeySet: JNavigableSet; cdecl;
    function pollFirstEntry: JMap_Entry; cdecl;
    function tailMap(fromKey: JObject; inclusive: Boolean): JNavigableMap; cdecl; overload;
    function tailMap(fromKey: JObject): JSortedMap; cdecl; overload;
  end;
  TJNavigableMap = class(TJavaGenericImport<JNavigableMapClass, JNavigableMap>) end;

  JTreeMapClass = interface(JAbstractMapClass)
    ['{C3712B5F-9394-4E83-BB6D-EC010BC54157}']
    {class} function init: JTreeMap; cdecl; overload;
    {class} function init(copyFrom: JMap): JTreeMap; cdecl; overload;
    {class} function init(comparator: JComparator): JTreeMap; cdecl; overload;
    {class} function init(copyFrom: JSortedMap): JTreeMap; cdecl; overload;
    {class} function ceilingEntry(key: JObject): JMap_Entry; cdecl;
    {class} function comparator: JComparator; cdecl;
    {class} function containsKey(key: JObject): Boolean; cdecl;
    {class} function descendingKeySet: JNavigableSet; cdecl;
    {class} function firstKey: JObject; cdecl;
    {class} function floorEntry(key: JObject): JMap_Entry; cdecl;
    {class} function floorKey(key: JObject): JObject; cdecl;
    {class} function higherEntry(key: JObject): JMap_Entry; cdecl;
    {class} function higherKey(key: JObject): JObject; cdecl;
    {class} function isEmpty: Boolean; cdecl;
    {class} function lowerEntry(key: JObject): JMap_Entry; cdecl;
    {class} function lowerKey(key: JObject): JObject; cdecl;
    {class} function navigableKeySet: JNavigableSet; cdecl;
    {class} function put(key: JObject; value: JObject): JObject; cdecl;
    {class} function remove(key: JObject): JObject; cdecl;
    {class} function size: Integer; cdecl;
    {class} function tailMap(fromInclusive: JObject): JSortedMap; cdecl; overload;
  end;

  [JavaSignature('java/util/TreeMap')]
  JTreeMap = interface(JAbstractMap)
    ['{616E83D0-C001-4DDA-B94F-9E5E78835755}']
    function ceilingKey(key: JObject): JObject; cdecl;
    procedure clear; cdecl;
    function clone: JObject; cdecl;
    function descendingMap: JNavigableMap; cdecl;
    function entrySet: JSet; cdecl;
    function firstEntry: JMap_Entry; cdecl;
    function &get(key: JObject): JObject; cdecl;
    function headMap(to_: JObject; inclusive: Boolean): JNavigableMap; cdecl; overload;
    function headMap(toExclusive: JObject): JSortedMap; cdecl; overload;
    function keySet: JSet; cdecl;
    function lastEntry: JMap_Entry; cdecl;
    function lastKey: JObject; cdecl;
    function pollFirstEntry: JMap_Entry; cdecl;
    function pollLastEntry: JMap_Entry; cdecl;
    function subMap(from: JObject; fromInclusive: Boolean; to_: JObject; toInclusive: Boolean): JNavigableMap; cdecl; overload;
    function subMap(fromInclusive: JObject; toExclusive: JObject): JSortedMap; cdecl; overload;
    function tailMap(from: JObject; inclusive: Boolean): JNavigableMap; cdecl; overload;
  end;
  TJTreeMap = class(TJavaGenericImport<JTreeMapClass, JTreeMap>) end;

  JLinkedHashSetClass = interface(JHashSetClass)
    ['{C4B705AB-4EE3-45E9-9F60-C7EAB1CC8900}']
    {class} function init: JLinkedHashSet; cdecl; overload;
    {class} function init(capacity: Integer): JLinkedHashSet; cdecl; overload;
    {class} function init(capacity: Integer; loadFactor: Single): JLinkedHashSet; cdecl; overload;
    {class} function init(collection: JCollection): JLinkedHashSet; cdecl; overload;
  end;

  [JavaSignature('java/util/LinkedHashSet')]
  JLinkedHashSet = interface(JHashSet)
    ['{508DB760-DB52-412B-8D84-62B15B2AE69E}']
  end;
  TJLinkedHashSet = class(TJavaGenericImport<JLinkedHashSetClass, JLinkedHashSet>) end;

  JTimerClass = interface(JObjectClass)
    ['{B024CEAA-906F-47B4-9F72-81E64EFCC151}']
    function init: JTimer; cdecl; overload;
    function init(name: JString): JTimer; cdecl; overload;
    function init(name: JString; isDaemon: boolean): JTimer; cdecl; overload;
    function init(isDaemon: boolean): JTimer; cdecl; overload;
  end;

  [JavaSignature('java/util/Timer')]
  JTimer = interface(JObject)
    ['{44959C44-4DC7-4E72-A79B-796E405F6E15}']
    procedure cancel; cdecl;
    function purge: Integer; cdecl;
    procedure schedule(task: JTimerTask; delay: Int64); cdecl; overload;
    procedure schedule(task: JTimerTask; delay: Int64; period: Int64); cdecl; overload;
    procedure schedule(task: JTimerTask; firstTime: JDate; period: Int64); cdecl; overload;
    procedure schedule(task: JTimerTask; time: JDate); cdecl; overload;
    procedure scheduleAtFixedRate(task: JTimerTask; delay: Int64; period: Int64); cdecl; overload;
    procedure scheduleAtFixedRate(task: JTimerTask; firstTime: JDate; period: Int64); cdecl; overload;
  end;
  TJTimer = class(TJavaGenericImport<JTimerClass, JTimer>)
  end;

  JTimerTaskClass = interface(JObjectClass)
    ['{12437664-1B5C-4195-87E8-92FA9801F382}']
  end;

  [JavaSignature('java/util/TimerTask')]
  JTimerTask = interface(JObject)
    ['{88BB0973-BB92-41AA-9148-AC40D1245D06}']
    function cancel: boolean; cdecl;
    procedure run; cdecl;
    function scheduledExecutionTime: Int64; cdecl;
  end;
  TJTimerTask = class(TJavaGenericImport<JTimerTaskClass, JTimerTask>)
  end;

  JInflaterClass = interface(JObjectClass)
    ['{4060CC02-838E-4A0D-B60F-50E1E057F94B}']
    {class} function init: JInflater; cdecl; overload;
    {class} function init(boolean: Boolean): JInflater; cdecl; overload;
  end;

  [JavaSignature('java/util/zip/Inflater')]
  JInflater = interface(JObject)
    ['{C52C38E4-F0B1-45A6-A890-C822809C533E}']
    procedure &end; cdecl;
    function finished: Boolean; cdecl;
    function getAdler: Integer; cdecl;
    function getBytesRead: Int64; cdecl;
    function getBytesWritten: Int64; cdecl;
    function getRemaining: Integer; cdecl;
    function getTotalIn: Integer; cdecl;
    function getTotalOut: Integer; cdecl;
    function inflate(bytes: TJavaArray<Byte>): Integer; cdecl; overload;
    function inflate(bytes: TJavaArray<Byte>; int: Integer; int_1: Integer): Integer; cdecl; overload;
    function inflate(bytebuffer: JByteBuffer): Integer; cdecl; overload;
    function needsDictionary: Boolean; cdecl;
    function needsInput: Boolean; cdecl;
    procedure reset; cdecl;
    procedure setDictionary(bytes: TJavaArray<Byte>; int: Integer; int_1: Integer); cdecl; overload;
    procedure setDictionary(bytes: TJavaArray<Byte>); cdecl; overload;
    procedure setDictionary(bytebuffer: JByteBuffer); cdecl; overload;
    procedure setInput(bytes: TJavaArray<Byte>; int: Integer; int_1: Integer); cdecl; overload;
    procedure setInput(bytes: TJavaArray<Byte>); cdecl; overload;
    procedure setInput(bytebuffer: JByteBuffer); cdecl; overload;
  end;
  TJInflater = class(TJavaGenericImport<JInflaterClass, JInflater>) end;

  JFormatterClass = interface(JObjectClass)
    ['{D3919F1A-8C03-4B56-848D-F4A48BC8D7A7}']
    {class} function init(outputstream: JOutputStream): JFormatter; cdecl; overload;
    {class} function init(printstream: JPrintStream): JFormatter; cdecl; overload;
    {class} function init(file_1: JFile; charset: JCharset; locale: JLocale): JFormatter; cdecl; overload;
    {class} function init(outputstream: JOutputStream; charset: JCharset; locale: JLocale): JFormatter; cdecl; overload;
    {class} function init(outputstream: JOutputStream; string_1: JString; locale: JLocale): JFormatter; cdecl; overload;
    {class} function init(outputstream: JOutputStream; string_1: JString): JFormatter; cdecl; overload;
    {class} function init: JFormatter; cdecl; overload;
    {class} function init(string_1: JString): JFormatter; cdecl; overload;
    {class} function init(appendable: JAppendable): JFormatter; cdecl; overload;
    {class} function init(appendable: JAppendable; locale: JLocale): JFormatter; cdecl; overload;
    {class} function init(locale: JLocale): JFormatter; cdecl; overload;
    {class} function init(string_1: JString; string_2: JString): JFormatter; cdecl; overload;
    {class} function init(file_1: JFile; string_1: JString; locale: JLocale): JFormatter; cdecl; overload;
    {class} function init(file_1: JFile; string_1: JString): JFormatter; cdecl; overload;
    {class} function init(file_1: JFile): JFormatter; cdecl; overload;
    {class} function init(string_1: JString; string_2: JString; locale: JLocale): JFormatter; cdecl; overload;
    {class} function init(string_1: JString; charset: JCharset; locale: JLocale): JFormatter; cdecl; overload;
  end;

  [JavaSignature('java/util/Formatter')]
  JFormatter = interface(JObject)
    ['{3F807B02-6450-40F6-ABEE-58B9CB3F4411}']
    function &out: JAppendable; cdecl;
    procedure close; cdecl;
    procedure flush; cdecl;
    function format(locale: JLocale; string_1: JString; object_1: JObject): JFormatter; cdecl; overload;
    function format(string_1: JString; object_1: JObject): JFormatter; cdecl; overload;
    function ioException: JIOException; cdecl;
    function locale: JLocale; cdecl;
    function toString: JString; cdecl;
  end;
  TJFormatter = class(TJavaGenericImport<JFormatterClass, JFormatter>) end;

  JStatusClass = interface(JObjectClass)
    ['{C1B26422-26E3-48C5-B335-9B4C25775E93}']
    function _GetCREATOR: JParcelable_Creator; cdecl;
    function _GetRESULT_CANCELED: JStatus; cdecl;
    function _GetRESULT_DEAD_CLIENT: JStatus; cdecl;
    function _GetRESULT_INTERNAL_ERROR: JStatus; cdecl;
    function _GetRESULT_INTERRUPTED: JStatus; cdecl;
    function _GetRESULT_SUCCESS: JStatus; cdecl;
    function _GetRESULT_TIMEOUT: JStatus; cdecl;
    function init(statusCode: Integer): JStatus; cdecl; overload;
    function init(statusCode: Integer; statusMessage: JString): JStatus; cdecl; overload;
    function init(statusCode: Integer; statusMessage: JString; pendingIntent: JPendingIntent): JStatus; cdecl; overload;
    // function init(connectionResult: JConnectionResult; statusMessage: JString): JStatus; cdecl; overload;
    property CREATOR: JParcelable_Creator read _GetCREATOR;
    property RESULT_CANCELED: JStatus read _GetRESULT_CANCELED;
    property RESULT_DEAD_CLIENT: JStatus read _GetRESULT_DEAD_CLIENT;
    property RESULT_INTERNAL_ERROR: JStatus read _GetRESULT_INTERNAL_ERROR;
    property RESULT_INTERRUPTED: JStatus read _GetRESULT_INTERRUPTED;
    property RESULT_SUCCESS: JStatus read _GetRESULT_SUCCESS;
    property RESULT_TIMEOUT: JStatus read _GetRESULT_TIMEOUT;
  end;

  [JavaSignature('com/google/android/gms/common/api/Status')]
  JStatus = interface(JObject)
    ['{81785CF5-50A4-480B-A7A3-88B5B0AEBC24}']
    function equals(obj: JObject): boolean; cdecl;
    // function getConnectionResult: JConnectionResult; cdecl;
    function getResolution: JPendingIntent; cdecl;
    function getStatus: JStatus; cdecl;
    function getStatusCode: Integer; cdecl;
    function getStatusMessage: JString; cdecl;
    function hasResolution: boolean; cdecl;
    function hashCode: Integer; cdecl;
    function isCanceled: boolean; cdecl;
    function isInterrupted: boolean; cdecl;
    function isSuccess: boolean; cdecl;
    function toString: JString; cdecl;
    procedure startResolutionForResult(activity: JActivity; requestCode: Integer); cdecl;
    procedure writeToParcel(parcel: JParcel; flags: Integer); cdecl;
  end;
  TJStatus = class(TJavaGenericImport<JStatusClass, JStatus>) end;

implementation

end.

