unit Androidapi.JNI.NeoUIInternet;

{ Ponte JNI para com.imperium.neoui.internet.NeoUINetworkCallback (JAR).
  NetworkCallback é classe Java — não dá para implementar com TJavaLocal. }

interface

{$IFDEF ANDROID}

uses
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.Net;

type
   JNeoUINetworkCallback_Listener = interface;
   JNeoUINetworkCallback = interface;

   JNeoUINetworkCallback_ListenerClass = interface(IJavaClass)
      ['{A7C1E2F0-3B4D-4E5F-9A1B-2C3D4E5F6071}']
   end;

   [JavaSignature('com/imperium/neoui/internet/NeoUINetworkCallback$Listener')]
   JNeoUINetworkCallback_Listener = interface(IJavaInstance)
      ['{B8D2F301-4C5E-4F60-0B2C-3D4E5F607182}']
      procedure onAvailable(network: JNetwork); cdecl;
      procedure onLost(network: JNetwork); cdecl;
      procedure onUnavailable; cdecl;
      procedure onCapabilitiesChanged(network: JNetwork; networkCapabilities: JNetworkCapabilities); cdecl;
      procedure onBlockedStatusChanged(network: JNetwork; blocked: Boolean); cdecl;
   end;
   TJNeoUINetworkCallback_Listener = class(TJavaGenericImport<JNeoUINetworkCallback_ListenerClass, JNeoUINetworkCallback_Listener>) end;

   JNeoUINetworkCallbackClass = interface(JConnectivityManager_NetworkCallbackClass)
      ['{C9E30412-5D6F-4071-1C3D-4E5F60718293}']
      function init(listener: JNeoUINetworkCallback_Listener): JNeoUINetworkCallback; cdecl;
   end;

   [JavaSignature('com/imperium/neoui/internet/NeoUINetworkCallback')]
   JNeoUINetworkCallback = interface(JConnectivityManager_NetworkCallback)
      ['{DAF41523-6E70-4182-2D4E-5F6071829304}']
   end;
   TJNeoUINetworkCallback = class(TJavaGenericImport<JNeoUINetworkCallbackClass, JNeoUINetworkCallback>) end;

{$ENDIF}

implementation

end.
