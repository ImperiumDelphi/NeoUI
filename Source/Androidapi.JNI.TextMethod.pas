{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Wrapper JNI para interfaces de texto do Android (android.text.method)
*******************************************************************************}

unit Androidapi.JNI.TextMethod;

interface

{$IFDEF ANDROID}
uses
  Androidapi.JNIBridge,
  Androidapi.JNI.JavaTypes,
  Androidapi.JNI.Widget,
  Androidapi.JNI.GraphicsContentViewText;

type

  { JScrollingMovementMethod }
  JScrollingMovementMethodClass = interface(JMovementMethodClass)
    ['{B0B2AE59-24D4-4820-9AC0-60A441FA6AB8}']
    function getInstance: JMovementMethod; cdecl;
  end;

  [JavaSignature('android/text/method/ScrollingMovementMethod')]
  JScrollingMovementMethod = interface(JMovementMethod)
    ['{CDCF6ED8-A8A2-4B2D-8AFB-0F40FE5DDCB7}']
  end;
  TJScrollingMovementMethod = class(TJavaGenericImport<JScrollingMovementMethodClass, JScrollingMovementMethod>) end;

{$ENDIF}

implementation

end.
