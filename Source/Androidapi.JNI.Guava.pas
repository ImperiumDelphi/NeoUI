unit Androidapi.JNI.Guava;

interface

uses
  {$IF CompilerVersion < 36}
  Androidapi.JNI.Util
  {$ENDIF}
  Androidapi.JNIBridge, 
  Androidapi.JNI.JavaTypes, 
  Androidapi.JNI.Java.Security, 
  Androidapi.JNI.Java.Net;

type
  JAbstractMultimap = interface;
  JAsyncFunction = interface;
  JBaseImmutableMultimap = interface;
  JImmutableCollection = interface;
  JImmutableCollection_ArrayBasedBuilder = interface;
  JImmutableCollection_Builder = interface;
  JImmutableList = interface;
  JImmutableList_Builder = interface;
  JImmutableMap = interface;
  JImmutableMap_Builder = interface;
  JImmutableMultimap = interface;
  JImmutableMultimap_Builder = interface;
  JImmutableMultiset = interface;
  JImmutableMultiset_Builder = interface;
  JImmutableMultisetGwtSerializationDependencies = interface;
  JImmutableSet = interface;
  JImmutableSet_Builder = interface;
  JImmutableSetMultimap = interface;
  JImmutableSetMultimap_Builder = interface;
  JListenableFuture = interface;
  JMultimap = interface;
  JMultiset = interface;
  JUnmodifiableIterator = interface;
  JUnmodifiableListIterator = interface;

  JAbstractMultimapClass = interface(JObjectClass)
    ['{427ADE39-9541-40A0-8BC3-3D9C3594FD1E}']
  end;

  [JavaSignature('com/google/common/collect/AbstractMultimap')]
  JAbstractMultimap = interface(JObject)
    ['{6E9C0D5F-0958-467D-99E6-A80FB7513E8A}']
    function asMap: JMap; cdecl;
    function containsEntry(object_1: JObject; object_2: JObject): Boolean; cdecl;
    function containsValue(object_1: JObject): Boolean; cdecl;
    function entries: JCollection; cdecl;
    function equals(object_1: JObject): Boolean; cdecl;
    function hashCode: Integer; cdecl;
    function isEmpty: Boolean; cdecl;
    function keySet: JSet; cdecl;
    function keys: JMultiset; cdecl;
    function put(k: JObject; v: JObject): Boolean; cdecl;
    function putAll(k: JObject; iterable: JIterable): Boolean; cdecl; overload;
    function putAll(multimap: JMultimap): Boolean; cdecl; overload;
    function remove(object_1: JObject; object_2: JObject): Boolean; cdecl;
    function replaceValues(k: JObject; iterable: JIterable): JCollection; cdecl;
    function toString: JString; cdecl;
    function values: JCollection; cdecl;
  end;
  TJAbstractMultimap = class(TJavaGenericImport<JAbstractMultimapClass, JAbstractMultimap>) end;

  JBaseImmutableMultimapClass = interface(JAbstractMultimapClass)
    ['{147DD16F-B81B-4178-8A1C-3A3392C54BE8}']
  end;

  [JavaSignature('com/google/common/collect/BaseImmutableMultimap')]
  JBaseImmutableMultimap = interface(JAbstractMultimap)
    ['{020268F4-9C92-4CC6-8F1D-929A8215F61C}']
  end;
  TJBaseImmutableMultimap = class(TJavaGenericImport<JBaseImmutableMultimapClass, JBaseImmutableMultimap>) end;


  JListenableFutureClass = interface(JFutureClass)
    ['{BD7CEE85-D3BD-4B44-9667-A1F83535C6B9}']
  end;

  [JavaSignature('com/google/common/util/concurrent/ListenableFuture')]
  JListenableFuture = interface(JFuture)
    ['{A7E912C2-B507-4663-ABF1-0AB085DEFAD8}']
    procedure addListener(runnable: JRunnable; executor: JExecutor); cdecl;
  end;
  TJListenableFuture = class(TJavaGenericImport<JListenableFutureClass, JListenableFuture>) end;

  JAsyncFunctionClass = interface(IJavaClass)
    ['{9B5710F5-1670-4CBC-857F-E475C6910101}']
  end;

  [JavaSignature('com/google/common/util/concurrent/AsyncFunction')]
  JAsyncFunction = interface(IJavaInstance)
    ['{2A9CCA82-F489-433C-89E2-535F0243779F}']
    function apply(i: JObject): JListenableFuture; cdecl;
  end;
  TJAsyncFunction = class(TJavaGenericImport<JAsyncFunctionClass, JAsyncFunction>) end;

  JUnmodifiableIteratorClass = interface(JObjectClass)
    ['{E10F6330-DAC8-4C70-B586-255CE5F8AB71}']
  end;

  [JavaSignature('com/google/common/collect/UnmodifiableIterator')]
  JUnmodifiableIterator = interface(JObject)
    ['{6301A616-3AC4-4360-BBE8-52501FF68B14}']
    procedure remove; cdecl;
  end;
  TJUnmodifiableIterator = class(TJavaGenericImport<JUnmodifiableIteratorClass, JUnmodifiableIterator>) end;

  JMultisetClass = interface(JCollectionClass)
    ['{3E0859FD-F862-412C-B824-54FE36DCF68D}']
  end;

  [JavaSignature('com/google/common/collect/Multiset')]
  JMultiset = interface(JCollection)
    ['{7FE0E0DD-2FBA-4CE1-9B9A-AD3044E5D53E}']
    function add(e: JObject): Boolean; cdecl; overload;
    function add(e: JObject; int: Integer): Integer; cdecl; overload;
    function contains(object_1: JObject): Boolean; cdecl;
    function containsAll(collection: JCollection): Boolean; cdecl;
    function count(object_1: JObject): Integer; cdecl;
    function elementSet: JSet; cdecl;
    function entrySet: JSet; cdecl;
    function equals(object_1: JObject): Boolean; cdecl;
    function hashCode: Integer; cdecl;
    function iterator: JIterator; cdecl;
    function remove(object_1: JObject; int: Integer): Integer; cdecl; overload;
    function remove(object_1: JObject): Boolean; cdecl; overload;
    function removeAll(collection: JCollection): Boolean; cdecl;
    function retainAll(collection: JCollection): Boolean; cdecl;
    function setCount(e: JObject; int: Integer; int_1: Integer): Boolean; cdecl; overload;
    function setCount(e: JObject; int: Integer): Integer; cdecl; overload;
    function size: Integer; cdecl;
    function toString: JString; cdecl;
  end;
  TJMultiset = class(TJavaGenericImport<JMultisetClass, JMultiset>) end;

  JMultimapClass = interface(IJavaClass)
    ['{A3B7BE97-DA18-4A1B-A456-4A351FF372CF}']
  end;

  [JavaSignature('com/google/common/collect/Multimap')]
  JMultimap = interface(IJavaInstance)
    ['{51E61ED3-CF31-4D67-85C9-3B70E7828D7E}']
    function asMap: JMap; cdecl;
    procedure clear; cdecl;
    function containsEntry(object_1: JObject; object_2: JObject): Boolean; cdecl;
    function containsKey(object_1: JObject): Boolean; cdecl;
    function containsValue(object_1: JObject): Boolean; cdecl;
    function entries: JCollection; cdecl;
    function equals(object_1: JObject): Boolean; cdecl;
    function get(k: JObject): JCollection; cdecl;
    function hashCode: Integer; cdecl;
    function isEmpty: Boolean; cdecl;
    function keySet: JSet; cdecl;
    function keys: JMultiset; cdecl;
    function put(k: JObject; v: JObject): Boolean; cdecl;
    function putAll(k: JObject; iterable: JIterable): Boolean; cdecl; overload;
    function putAll(multimap: JMultimap): Boolean; cdecl; overload;
    function remove(object_1: JObject; object_2: JObject): Boolean; cdecl;
    function removeAll(object_1: JObject): JCollection; cdecl;
    function replaceValues(k: JObject; iterable: JIterable): JCollection; cdecl;
    function size: Integer; cdecl;
    function values: JCollection; cdecl;
  end;
  TJMultimap = class(TJavaGenericImport<JMultimapClass, JMultimap>) end;

  JImmutableCollectionClass = interface(JAbstractCollectionClass)
    ['{BC824F62-631C-4C37-868C-71A434100C76}']
  end;

  [JavaSignature('com/google/common/collect/ImmutableCollection')]
  JImmutableCollection = interface(JAbstractCollection)
    ['{8EC3D340-DCCF-418A-BD38-035187572475}']
    function add(e: JObject): Boolean; cdecl;
    function addAll(collection: JCollection): Boolean; cdecl;
    function asList: JImmutableList; cdecl;
    procedure clear; cdecl;
    function contains(object_1: JObject): Boolean; cdecl;
    function iterator: JUnmodifiableIterator; cdecl; // overload;
    // function iterator: JIterator; cdecl; overload;
    function remove(object_1: JObject): Boolean; cdecl;
    function removeAll(collection: JCollection): Boolean; cdecl;
    function retainAll(collection: JCollection): Boolean; cdecl;
    function toArray: TJavaObjectArray<JObject>; cdecl; overload;
    function toArray(ts: TJavaObjectArray<JObject>): TJavaObjectArray<JObject>; cdecl; overload;
  end;
  TJImmutableCollection = class(TJavaGenericImport<JImmutableCollectionClass, JImmutableCollection>) end;

  JImmutableCollection_BuilderClass = interface(JObjectClass)
    ['{2EC8EDBC-0568-47EB-BAB1-A0B0287F1AA5}']
  end;

  [JavaSignature('com/google/common/collect/ImmutableCollection$Builder')]
  JImmutableCollection_Builder = interface(JObject)
    ['{AF04ECF2-2135-4808-B005-5ADA2D6A8688}']
    function add(e: JObject): JImmutableCollection_Builder; cdecl; overload;
    // function add(e: JObject): JImmutableCollection_Builder; cdecl; overload;
    function addAll(iterator: JIterator): JImmutableCollection_Builder; cdecl; overload;
    function addAll(iterable: JIterable): JImmutableCollection_Builder; cdecl; overload;
    function build: JImmutableCollection; cdecl;
  end;
  TJImmutableCollection_Builder = class(TJavaGenericImport<JImmutableCollection_BuilderClass, JImmutableCollection_Builder>) end;

  JImmutableMap_BuilderClass = interface(JObjectClass)
    ['{5AEBA669-2958-4311-B1A9-72E32943FE6F}']
    {class} function init: JImmutableMap_Builder; cdecl;
  end;

  [JavaSignature('com/google/common/collect/ImmutableMap$Builder')]
  JImmutableMap_Builder = interface(JObject)
    ['{747545E7-7A58-4D3F-9043-010160BB8F53}']
    function build: JImmutableMap; cdecl;
    function buildKeepingLast: JImmutableMap; cdecl;
    function buildOrThrow: JImmutableMap; cdecl;
    function orderEntriesByValue(comparator: JComparator): JImmutableMap_Builder; cdecl;
    function put(entry: JMap_Entry): JImmutableMap_Builder; cdecl; overload;
    function put(k: JObject; v: JObject): JImmutableMap_Builder; cdecl; overload;
    function putAll(iterable: JIterable): JImmutableMap_Builder; cdecl; overload;
    function putAll(map: JMap): JImmutableMap_Builder; cdecl; overload;
  end;
  TJImmutableMap_Builder = class(TJavaGenericImport<JImmutableMap_BuilderClass, JImmutableMap_Builder>) end;

  JImmutableMapClass = interface(JObjectClass)
    ['{A83DD34F-057F-4404-8F53-BC97376CB707}']
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject; k_4: JObject;
      v_4: JObject; k_5: JObject; v_5: JObject): JImmutableMap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject; k_4: JObject;
      v_4: JObject; k_5: JObject; v_5: JObject; k_6: JObject; v_6: JObject): JImmutableMap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject; k_4: JObject;
      v_4: JObject; k_5: JObject; v_5: JObject; k_6: JObject; v_6: JObject; k_7: JObject; v_7: JObject): JImmutableMap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject; k_4: JObject;
      v_4: JObject; k_5: JObject; v_5: JObject; k_6: JObject; v_6: JObject; k_7: JObject; v_7: JObject; k_8: JObject;
      v_8: JObject): JImmutableMap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject; k_4: JObject;
      v_4: JObject; k_5: JObject; v_5: JObject; k_6: JObject; v_6: JObject; k_7: JObject; v_7: JObject; k_8: JObject; v_8: JObject; k_9: JObject;
      v_9: JObject): JImmutableMap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject; k_4: JObject;
      v_4: JObject): JImmutableMap; cdecl; overload;
    {class} function &of: JImmutableMap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject): JImmutableMap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject): JImmutableMap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject): JImmutableMap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject;
      v_3: JObject): JImmutableMap; cdecl; overload;
    {class} function builder: JImmutableMap_Builder; cdecl;
    {class} function builderWithExpectedSize(int: Integer): JImmutableMap_Builder; cdecl;
    {class} function copyOf(map: JMap): JImmutableMap; cdecl; overload;
    {class} function copyOf(iterable: JIterable): JImmutableMap; cdecl; overload;
    {class} function ofEntries(entry: JMap_Entry): JImmutableMap; cdecl;
  end;

  [JavaSignature('com/google/common/collect/ImmutableMap')]
  JImmutableMap = interface(JObject)
    ['{32FB6E39-B268-4275-997E-2D5E0BBEA930}']
    function asMultimap: JImmutableSetMultimap; cdecl;
    procedure clear; cdecl;
    function containsKey(object_1: JObject): Boolean; cdecl;
    function containsValue(object_1: JObject): Boolean; cdecl;
    function entrySet: JImmutableSet; cdecl; // overload;
    // function entrySet: JSet; cdecl; overload;
    function equals(object_1: JObject): Boolean; cdecl;
    function get(object_1: JObject): JObject; cdecl;
    function getOrDefault(object_1: JObject; v: JObject): JObject; cdecl;
    function hashCode: Integer; cdecl;
    function isEmpty: Boolean; cdecl;
    function keySet: JSet; cdecl; // overload;
    // function keySet: JImmutableSet; cdecl; overload;
    function put(k: JObject; v: JObject): JObject; cdecl;
    procedure putAll(map: JMap); cdecl;
    function remove(object_1: JObject): JObject; cdecl;
    function toString: JString; cdecl;
    function values: JCollection; cdecl; // overload;
    // function values: JImmutableCollection; cdecl; overload;
  end;
  TJImmutableMap = class(TJavaGenericImport<JImmutableMapClass, JImmutableMap>) end;

  JImmutableSetClass = interface(JImmutableCollectionClass)
    ['{C0E7B6ED-E8F9-4F83-B8CC-180404E7B4E7}']
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject): JImmutableSet; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject): JImmutableSet; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject; e_5: JObject;
      e_6: JObject): JImmutableSet; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject): JImmutableSet; cdecl; overload;
    {class} function &of: JImmutableSet; cdecl; overload;
    {class} function &of(e: JObject): JImmutableSet; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject): JImmutableSet; cdecl; overload;
    {class} function builder: JImmutableSet_Builder; cdecl;
    {class} function builderWithExpectedSize(int: Integer): JImmutableSet_Builder; cdecl;
    {class} function copyOf(es: TJavaObjectArray<JObject>): JImmutableSet; cdecl; overload;
    {class} function copyOf(iterator: JIterator): JImmutableSet; cdecl; overload;
    {class} function copyOf(iterable: JIterable): JImmutableSet; cdecl; overload;
    {class} function copyOf(collection: JCollection): JImmutableSet; cdecl; overload;
  end;

  JImmutableMultisetGwtSerializationDependenciesClass = interface(JImmutableCollectionClass)
    ['{9F7B4603-5B90-4B85-AE37-DA5DEE8AC6E2}']
  end;

  [JavaSignature('com/google/common/collect/ImmutableMultisetGwtSerializationDependencies')]
  JImmutableMultisetGwtSerializationDependencies = interface(JImmutableCollection)
    ['{5578C3B4-B2C1-4734-AD8E-03F50115C31A}']
  end;
  TJImmutableMultisetGwtSerializationDependencies = class(TJavaGenericImport<JImmutableMultisetGwtSerializationDependenciesClass,
    JImmutableMultisetGwtSerializationDependencies>) end;

  JImmutableCollection_ArrayBasedBuilderClass = interface(JImmutableCollection_BuilderClass)
    ['{19F8831F-14E3-444A-9A72-A26CD91E2685}']
  end;

  [JavaSignature('com/google/common/collect/ImmutableCollection$ArrayBasedBuilder')]
  JImmutableCollection_ArrayBasedBuilder = interface(JImmutableCollection_Builder)
    ['{E438D6B1-C856-43FD-97A2-E3C7A14D7BC9}']
    function add(object_1: JObject): JImmutableCollection_Builder; cdecl; overload;
    // function add(e: JObject): JImmutableCollection_Builder; cdecl; overload;
    // function add(e: JObject): JImmutableCollection_ArrayBasedBuilder; cdecl; overload;
    function addAll(iterable: JIterable): JImmutableCollection_Builder; cdecl;
  end;
  TJImmutableCollection_ArrayBasedBuilder = class(TJavaGenericImport<JImmutableCollection_ArrayBasedBuilderClass, JImmutableCollection_ArrayBasedBuilder>) end;

  [JavaSignature('com/google/common/collect/ImmutableSet')]
  JImmutableSet = interface(JImmutableCollection)
    ['{61B5CC53-DD01-4868-8C52-21E561D6D3AC}']
    function asList: JImmutableList; cdecl;
    function equals(object_1: JObject): Boolean; cdecl;
    function hashCode: Integer; cdecl;
    function iterator: JUnmodifiableIterator; cdecl; // overload;
    // function iterator: JIterator; cdecl; overload;
  end;
  TJImmutableSet = class(TJavaGenericImport<JImmutableSetClass, JImmutableSet>) end;

  JImmutableSet_BuilderClass = interface(JImmutableCollection_ArrayBasedBuilderClass)
    ['{E244DE61-8D8C-4C61-89BB-ED2FBD93F6D9}']
    {class} function init: JImmutableSet_Builder; cdecl;
  end;

  [JavaSignature('com/google/common/collect/ImmutableSet$Builder')]
  JImmutableSet_Builder = interface(JImmutableCollection_ArrayBasedBuilder)
    ['{923E2521-8799-4122-8D07-7E7A05186EE2}']
    function add(objects: TJavaObjectArray<JObject>): JImmutableCollection_Builder; cdecl; overload;
    function add(object_1: JObject): JImmutableCollection_ArrayBasedBuilder; cdecl; overload;
    // function add(e: JObject): JImmutableSet_Builder; cdecl; overload;
    // function add(object_1: JObject): JImmutableCollection_Builder; cdecl; overload;
    // function add(e: JObject): JImmutableSet_Builder; cdecl; overload;
    function addAll(iterable: JIterable): JImmutableCollection_Builder; cdecl; overload;
    // function addAll(iterable: JIterable): JImmutableSet_Builder; cdecl; overload;
    function addAll(iterator: JIterator): JImmutableSet_Builder; cdecl; overload;
    // function addAll(iterator: JIterator): JImmutableCollection_Builder; cdecl; overload;
    function build: JImmutableCollection; cdecl; // overload;
    // function build: JImmutableSet; cdecl; overload;
  end;
  TJImmutableSet_Builder = class(TJavaGenericImport<JImmutableSet_BuilderClass, JImmutableSet_Builder>) end;

  JImmutableMultisetClass = interface(JImmutableMultisetGwtSerializationDependenciesClass)
    ['{6F2865BB-120A-48AD-9836-0786DE8BC8ED}']
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject): JImmutableMultiset; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject): JImmutableMultiset; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject; e_5: JObject; e_6: JObject): JImmutableMultiset; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject): JImmutableMultiset; cdecl; overload;
    {class} function &of: JImmutableMultiset; cdecl; overload;
    {class} function &of(e: JObject): JImmutableMultiset; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject): JImmutableMultiset; cdecl; overload;
    {class} function builder: JImmutableMultiset_Builder; cdecl;
    {class} function copyOf(es: TJavaObjectArray<JObject>): JImmutableMultiset; cdecl; overload;
    {class} function copyOf(iterable: JIterable): JImmutableMultiset; cdecl; overload;
    {class} function copyOf(iterator: JIterator): JImmutableMultiset; cdecl; overload;
  end;

  [JavaSignature('com/google/common/collect/ImmutableMultiset')]
  JImmutableMultiset = interface(JImmutableMultisetGwtSerializationDependencies)
    ['{3683AEF8-93A1-4505-B582-77B8C0925ED4}']
    function add(e: JObject; int: Integer): Integer; cdecl;
    function asList: JImmutableList; cdecl;
    function contains(object_1: JObject): Boolean; cdecl;
    function elementSet: JSet; cdecl; overload;
    // function elementSet: JImmutableSet; cdecl; overload;
    function entrySet: JImmutableSet; cdecl; overload;
    // function entrySet: JSet; cdecl; overload;
    function equals(object_1: JObject): Boolean; cdecl;
    function hashCode: Integer; cdecl;
    function iterator: JUnmodifiableIterator; cdecl; overload;
    // function iterator: JIterator; cdecl; overload;
    function remove(object_1: JObject; int: Integer): Integer; cdecl;
    function setCount(e: JObject; int: Integer; int_1: Integer): Boolean; cdecl; overload;
    function setCount(e: JObject; int: Integer): Integer; cdecl; overload;
    function toString: JString; cdecl;
  end;
  TJImmutableMultiset = class(TJavaGenericImport<JImmutableMultisetClass, JImmutableMultiset>) end;

  JImmutableMultiset_BuilderClass = interface(JImmutableCollection_BuilderClass)
    ['{26468FC1-8580-4667-AE2E-FC97F35D5F89}']
    {class} function init: JImmutableMultiset_Builder; cdecl;
  end;

  [JavaSignature('com/google/common/collect/ImmutableMultiset$Builder')]
  JImmutableMultiset_Builder = interface(JImmutableCollection_Builder)
    ['{39A2FB70-F284-4380-90A4-F085F04D684D}']
    function add(objects: TJavaObjectArray<JObject>): JImmutableCollection_Builder; cdecl; overload;
    function add(e: JObject): JImmutableMultiset_Builder; cdecl; overload;
    // function add(object_1: JObject): JImmutableCollection_Builder; cdecl; overload;
    // function add(e: JObject): JImmutableMultiset_Builder; cdecl; overload;
    function addAll(iterator: JIterator): JImmutableCollection_Builder; cdecl; overload;
    function addAll(iterable: JIterable): JImmutableCollection_Builder; cdecl; overload;
    // function addAll(iterator: JIterator): JImmutableMultiset_Builder; cdecl; overload;
    // function addAll(iterable: JIterable): JImmutableMultiset_Builder; cdecl; overload;
    function addCopies(e: JObject; int: Integer): JImmutableMultiset_Builder; cdecl;
    function build: JImmutableMultiset; cdecl; overload;
    // function build: JImmutableCollection; cdecl; overload;
    function setCount(e: JObject; int: Integer): JImmutableMultiset_Builder; cdecl;
  end;
  TJImmutableMultiset_Builder = class(TJavaGenericImport<JImmutableMultiset_BuilderClass, JImmutableMultiset_Builder>) end;

  JImmutableListClass = interface(JImmutableCollectionClass)
    ['{B29673C7-A35A-4281-8D31-D915D039CDED}']
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject; e_5: JObject; e_6: JObject; e_7: JObject;
      e_8: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject; e_5: JObject; e_6: JObject;
      e_7: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject; e_5: JObject;
      e_6: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject; e_5: JObject; e_6: JObject; e_7: JObject;
      e_8: JObject; e_9: JObject; e_10: JObject; e_11: JObject; e_12: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject; e_5: JObject; e_6: JObject; e_7: JObject; e_8: JObject;
      e_9: JObject; e_10: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject; e_5: JObject; e_6: JObject; e_7: JObject; e_8: JObject;
      e_9: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject; e_5: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject): JImmutableList; cdecl; overload;
    {class} function &of: JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject; e_4: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject; e_3: JObject): JImmutableList; cdecl; overload;
    {class} function &of(e: JObject; e_1: JObject; e_2: JObject): JImmutableList; cdecl; overload;
    {class} function builder: JImmutableList_Builder; cdecl;
    {class} function builderWithExpectedSize(int: Integer): JImmutableList_Builder; cdecl;
    {class} function copyOf(es: TJavaObjectArray<JObject>): JImmutableList; cdecl; overload;
    {class} function copyOf(iterator: JIterator): JImmutableList; cdecl; overload;
    {class} function copyOf(collection: JCollection): JImmutableList; cdecl; overload;
    {class} function copyOf(iterable: JIterable): JImmutableList; cdecl; overload;
    {class} function sortedCopyOf(iterable: JIterable): JImmutableList; cdecl; overload;
    {class} function sortedCopyOf(comparator: JComparator; iterable: JIterable): JImmutableList; cdecl; overload;
  end;

  [JavaSignature('com/google/common/collect/ImmutableList')]
  JImmutableList = interface(JImmutableCollection)
    ['{EB79CB73-8250-4BAE-92F1-5BB867E1C8C0}']
    function &set(int: Integer; e: JObject): JObject; cdecl;
    procedure add(int: Integer; e: JObject); cdecl;
    function addAll(int: Integer; collection: JCollection): Boolean; cdecl;
    function asList: JImmutableList; cdecl;
    function contains(object_1: JObject): Boolean; cdecl;
    function equals(object_1: JObject): Boolean; cdecl;
    function hashCode: Integer; cdecl;
    function indexOf(object_1: JObject): Integer; cdecl;
    function iterator: JIterator; cdecl; overload;
    // function iterator: JUnmodifiableIterator; cdecl; overload;
    function lastIndexOf(object_1: JObject): Integer; cdecl;
    function listIterator: JUnmodifiableListIterator; cdecl; overload;
    // function listIterator: JListIterator; cdecl; overload;
    function listIterator(int: Integer): JListIterator; cdecl; overload;
    // function listIterator(int: Integer): JUnmodifiableListIterator; cdecl; overload;
    function remove(int: Integer): JObject; cdecl;
    function reverse: JImmutableList; cdecl;
    function subList(int: Integer; int_1: Integer): JList; cdecl; overload;
    // function subList(int: Integer; int_1: Integer): JImmutableList; cdecl; overload;
  end;
  TJImmutableList = class(TJavaGenericImport<JImmutableListClass, JImmutableList>) end;

  JImmutableList_BuilderClass = interface(JImmutableCollection_ArrayBasedBuilderClass)
    ['{55FE83B0-E2FC-426B-96F0-A341596993F7}']
    {class} function init: JImmutableList_Builder; cdecl;
  end;

  [JavaSignature('com/google/common/collect/ImmutableList$Builder')]
  JImmutableList_Builder = interface(JImmutableCollection_ArrayBasedBuilder)
    ['{2A64FF38-4E22-4EF4-956C-15F6594198C9}']
    function add(objects: TJavaObjectArray<JObject>): JImmutableCollection_Builder; cdecl; overload;
    function add(object_1: JObject): JImmutableCollection_ArrayBasedBuilder; cdecl; overload;
    // function add(e: JObject): JImmutableList_Builder; cdecl; overload;
    // function add(object_1: JObject): JImmutableCollection_Builder; cdecl; overload;
    // function add(e: JObject): JImmutableList_Builder; cdecl; overload;
    function addAll(iterable: JIterable): JImmutableCollection_Builder; cdecl; overload;
    // function addAll(iterable: JIterable): JImmutableList_Builder; cdecl; overload;
    function addAll(iterator: JIterator): JImmutableList_Builder; cdecl; overload;
    // function addAll(iterator: JIterator): JImmutableCollection_Builder; cdecl; overload;
    function build: JImmutableCollection; cdecl; overload;
    // function build: JImmutableList; cdecl; overload;
  end;
  TJImmutableList_Builder = class(TJavaGenericImport<JImmutableList_BuilderClass, JImmutableList_Builder>) end;

  JImmutableMultimapClass = interface(JBaseImmutableMultimapClass)
    ['{0559B3B6-7C55-4C3B-80EF-D6ECAB627046}']
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject): JImmutableMultimap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject): JImmutableMultimap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject; k_4: JObject; v_4: JObject): JImmutableMultimap; cdecl; overload;
    {class} function &of: JImmutableMultimap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject): JImmutableMultimap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject): JImmutableMultimap; cdecl; overload;
    {class} function builder: JImmutableMultimap_Builder; cdecl;
    {class} function copyOf(iterable: JIterable): JImmutableMultimap; cdecl; overload;
    {class} function copyOf(multimap: JMultimap): JImmutableMultimap; cdecl; overload;
  end;

  [JavaSignature('com/google/common/collect/ImmutableMultimap')]
  JImmutableMultimap = interface(JBaseImmutableMultimap)
    ['{CF563DB6-3131-487B-82C8-CB4C59940DAA}']
    function asMap: JMap; cdecl; overload;
    // function asMap: JImmutableMap; cdecl; overload;
    procedure clear; cdecl;
    function containsEntry(object_1: JObject; object_2: JObject): Boolean; cdecl;
    function containsKey(object_1: JObject): Boolean; cdecl;
    function containsValue(object_1: JObject): Boolean; cdecl;
    function entries: JCollection; cdecl; overload;
    // function entries: JImmutableCollection; cdecl; overload;
    function equals(object_1: JObject): Boolean; cdecl;
    function get(object_1: JObject): JCollection; cdecl; overload;
    // function get(k: JObject): JImmutableCollection; cdecl; overload;
    function hashCode: Integer; cdecl;
    function inverse: JImmutableMultimap; cdecl;
    function isEmpty: Boolean; cdecl;
    function keySet: JSet; cdecl; overload;
    // function keySet: JImmutableSet; cdecl; overload;
    function keys: JMultiset; cdecl; overload;
    // function keys: JImmutableMultiset; cdecl; overload;
    function put(k: JObject; v: JObject): Boolean; cdecl;
    function putAll(multimap: JMultimap): Boolean; cdecl; overload;
    function putAll(k: JObject; iterable: JIterable): Boolean; cdecl; overload;
    function remove(object_1: JObject; object_2: JObject): Boolean; cdecl;
    function removeAll(object_1: JObject): JCollection; cdecl; overload;
    // function removeAll(object_1: JObject): JImmutableCollection; cdecl; overload;
    function replaceValues(object_1: JObject; iterable: JIterable): JCollection; cdecl; overload;
    // function replaceValues(k: JObject; iterable: JIterable): JImmutableCollection; cdecl; overload;
    function size: Integer; cdecl;
    function toString: JString; cdecl;
    function values: JCollection; cdecl; overload;
    // function values: JImmutableCollection; cdecl; overload;
  end;
  TJImmutableMultimap = class(TJavaGenericImport<JImmutableMultimapClass, JImmutableMultimap>) end;

  JImmutableMultimap_BuilderClass = interface(JObjectClass)
    ['{507FDEF0-0FE9-4787-B56D-D0E0847B3EAD}']
    {class} function init: JImmutableMultimap_Builder; cdecl;
  end;

  [JavaSignature('com/google/common/collect/ImmutableMultimap$Builder')]
  JImmutableMultimap_Builder = interface(JObject)
    ['{0AF16098-01FC-48FD-ACBE-624D35C19C38}']
    function build: JImmutableMultimap; cdecl;
    function orderKeysBy(comparator: JComparator): JImmutableMultimap_Builder; cdecl;
    function orderValuesBy(comparator: JComparator): JImmutableMultimap_Builder; cdecl;
    function put(entry: JMap_Entry): JImmutableMultimap_Builder; cdecl; overload;
    function put(k: JObject; v: JObject): JImmutableMultimap_Builder; cdecl; overload;
    function putAll(multimap: JMultimap): JImmutableMultimap_Builder; cdecl; overload;
    function putAll(iterable: JIterable): JImmutableMultimap_Builder; cdecl; overload;
    function putAll(k: JObject; iterable: JIterable): JImmutableMultimap_Builder; cdecl; overload;
    function putAll(k: JObject; v: JObject): JImmutableMultimap_Builder; cdecl; overload;
  end;
  TJImmutableMultimap_Builder = class(TJavaGenericImport<JImmutableMultimap_BuilderClass, JImmutableMultimap_Builder>) end;

  JImmutableSetMultimapClass = interface(JImmutableMultimapClass)
    ['{1D126248-8D5E-468D-BBEC-3E1E4CF65EEF}']
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject): JImmutableSetMultimap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject): JImmutableSetMultimap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject; k_2: JObject; v_2: JObject; k_3: JObject; v_3: JObject; k_4: JObject; v_4: JObject): JImmutableSetMultimap; cdecl; overload;
    {class} function &of: JImmutableSetMultimap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject): JImmutableSetMultimap; cdecl; overload;
    {class} function &of(k: JObject; v: JObject; k_1: JObject; v_1: JObject): JImmutableSetMultimap; cdecl; overload;
    {class} function builder: JImmutableSetMultimap_Builder; cdecl;
    {class} function copyOf(iterable: JIterable): JImmutableSetMultimap; cdecl; overload;
    {class} function copyOf(multimap: JMultimap): JImmutableSetMultimap; cdecl; overload;
  end;

  [JavaSignature('com/google/common/collect/ImmutableSetMultimap')]
  JImmutableSetMultimap = interface(JImmutableMultimap)
    ['{028C5CB7-2862-4ACF-B168-8A3CAB7DE118}']
    function entries: JImmutableCollection; cdecl; overload;
    // function entries: JImmutableSet; cdecl; overload;
    // function entries: JCollection; cdecl; overload;
    // function entries: JSet; cdecl; overload;
    function get(object_1: JObject): JImmutableCollection; cdecl; overload;
    // function get(object_1: JObject): JCollection; cdecl; overload;
    // function get(object_1: JObject): JSet; cdecl; overload;
    // function get(k: JObject): JImmutableSet; cdecl; overload;
    function inverse: JImmutableSetMultimap; cdecl; overload;
    // function inverse: JImmutableMultimap; cdecl; overload;
    function removeAll(object_1: JObject): JCollection; cdecl; overload;
    // function removeAll(object_1: JObject): JImmutableSet; cdecl; overload;
    // function removeAll(object_1: JObject): JSet; cdecl; overload;
    // function removeAll(object_1: JObject): JImmutableCollection; cdecl; overload;
    function replaceValues(k: JObject; iterable: JIterable): JImmutableSet; cdecl; overload;
    // function replaceValues(object_1: JObject; iterable: JIterable): JSet; cdecl; overload;
    // function replaceValues(object_1: JObject; iterable: JIterable): JImmutableCollection; cdecl; overload;
    // function replaceValues(object_1: JObject; iterable: JIterable): JCollection; cdecl; overload;
  end;
  TJImmutableSetMultimap = class(TJavaGenericImport<JImmutableSetMultimapClass, JImmutableSetMultimap>) end;

  JImmutableSetMultimap_BuilderClass = interface(JImmutableMultimap_BuilderClass)
    ['{7A3D3933-DAFB-4730-AAD9-D79144A8C912}']
    {class} function init: JImmutableSetMultimap_Builder; cdecl;
  end;

  [JavaSignature('com/google/common/collect/ImmutableSetMultimap$Builder')]
  JImmutableSetMultimap_Builder = interface(JImmutableMultimap_Builder)
    ['{EE4FDB37-8D41-4A6D-94A7-BD3779832E9B}']
    function build: JImmutableMultimap; cdecl; overload;
    // function build: JImmutableSetMultimap; cdecl; overload;
    function orderKeysBy(comparator: JComparator): JImmutableMultimap_Builder; cdecl; overload;
    // function orderKeysBy(comparator: JComparator): JImmutableSetMultimap_Builder; cdecl; overload;
    function orderValuesBy(comparator: JComparator): JImmutableSetMultimap_Builder; cdecl; overload;
    // function orderValuesBy(comparator: JComparator): JImmutableMultimap_Builder; cdecl; overload;
    function put(entry: JMap_Entry): JImmutableSetMultimap_Builder; cdecl; overload;
    function put(object_1: JObject; object_2: JObject): JImmutableMultimap_Builder; cdecl; overload;
    // function put(entry: JMap_Entry): JImmutableMultimap_Builder; cdecl; overload;
    // function put(k: JObject; v: JObject): JImmutableSetMultimap_Builder; cdecl; overload;
    function putAll(iterable: JIterable): JImmutableMultimap_Builder; cdecl; overload;
    function putAll(object_1: JObject; iterable: JIterable): JImmutableMultimap_Builder; cdecl; overload;
    // function putAll(k: JObject; iterable: JIterable): JImmutableSetMultimap_Builder; cdecl; overload;
    // function putAll(iterable: JIterable): JImmutableSetMultimap_Builder; cdecl; overload;
    function putAll(multimap: JMultimap): JImmutableSetMultimap_Builder; cdecl; overload;
    function putAll(k: JObject; v: JObject): JImmutableSetMultimap_Builder; cdecl; overload;
    // function putAll(multimap: JMultimap): JImmutableMultimap_Builder; cdecl; overload;
    function putAll(object_1: JObject; objects: TJavaObjectArray<JObject>): JImmutableMultimap_Builder; cdecl; overload;
  end;
  TJImmutableSetMultimap_Builder = class(TJavaGenericImport<JImmutableSetMultimap_BuilderClass, JImmutableSetMultimap_Builder>) end;

  JUnmodifiableListIteratorClass = interface(JUnmodifiableIteratorClass)
    ['{AE96549D-3391-4117-9DED-E4939991803D}']
  end;

  [JavaSignature('com/google/common/collect/UnmodifiableListIterator')]
  JUnmodifiableListIterator = interface(JUnmodifiableIterator)
    ['{E47E20B2-91FC-4E7D-AE35-2F4C4748C441}']
    procedure &set(e: JObject); cdecl;
    procedure add(e: JObject); cdecl;
  end;
  TJUnmodifiableListIterator = class(TJavaGenericImport<JUnmodifiableListIteratorClass, JUnmodifiableListIterator>) end;

implementation

end.

