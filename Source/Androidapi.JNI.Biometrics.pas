Unit Androidapi.JNI.Biometrics;

Interface

{$IFDEF ANDROID}
Uses
   Androidapi.JNIBridge, Androidapi.JNI.JavaTypes, Androidapi.JNI.Os,
   Androidapi.JNI.GraphicsContentViewText;

Type
   JBiometricPrompt_AuthenticationResult = interface;
   JBiometricPrompt_AuthenticationCallback = interface;
   
   // Nossa ponte customizada (JAR)
   JNeoUIBiometricsCallback_Listener = interface;
   JNeoUIBiometricsCallback = interface;
   
   JBiometricPrompt_Builder = interface;
   JBiometricPrompt = interface;

   { AuthenticationResult }
   JBiometricPrompt_AuthenticationResultClass = interface(JObjectClass)
      ['{ED1F6B6F-3F1E-4BA1-A8BC-1F1B4E8C2B3F}']
   end;
   [JavaSignature('android/hardware/biometrics/BiometricPrompt$AuthenticationResult')]
   JBiometricPrompt_AuthenticationResult = interface(JObject)
      ['{B0E2A1C3-1F4A-4B6A-B7D8-3F1B4E8C2B3F}']
   end;
   TJBiometricPrompt_AuthenticationResult = class(TJavaGenericImport<JBiometricPrompt_AuthenticationResultClass, JBiometricPrompt_AuthenticationResult>) end;

   { AuthenticationCallback }
   JBiometricPrompt_AuthenticationCallbackClass = interface(JObjectClass)
      ['{C0E2A1C3-1F4A-4B6A-B7D8-3F1B4E8C2B3F}']
   end;
   [JavaSignature('android/hardware/biometrics/BiometricPrompt$AuthenticationCallback')]
   JBiometricPrompt_AuthenticationCallback = interface(IJavaInstance)
      ['{D0E2A1C3-1F4A-4B6A-B7D8-3F1B4E8C2B3F}']
      procedure onAuthenticationError(errorCode: Integer; errString: JCharSequence); cdecl;
      procedure onAuthenticationFailed; cdecl;
      procedure onAuthenticationHelp(helpCode: Integer; helpString: JCharSequence); cdecl;
      procedure onAuthenticationSucceeded(result: JBiometricPrompt_AuthenticationResult); cdecl;
   end;
   TJBiometricPrompt_AuthenticationCallback = class(TJavaGenericImport<JBiometricPrompt_AuthenticationCallbackClass, JBiometricPrompt_AuthenticationCallback>) end;

   { NeoUIBiometricsCallback.Listener (Interface do JAR que o Delphi vai implementar) }
   JNeoUIBiometricsCallback_ListenerClass = interface(IJavaClass)
      ['{1A2B3C4D-5E6F-7A8B-9C0D-1E2F3A4B5C6D}']
   end;
   [JavaSignature('com/imperium/neoui/biometrics/NeoUIBiometricsCallback$Listener')]
   JNeoUIBiometricsCallback_Listener = interface(IJavaInstance)
      ['{2B3C4D5E-6F7A-8B9C-0D1E-2F3A4B5C6D7E}']
      procedure onAuthenticationError(errorCode: Integer; errString: JCharSequence); cdecl;
      procedure onAuthenticationFailed; cdecl;
      procedure onAuthenticationHelp(helpCode: Integer; helpString: JCharSequence); cdecl;
      procedure onAuthenticationSucceeded(result: JBiometricPrompt_AuthenticationResult); cdecl;
   end;
   TJNeoUIBiometricsCallback_Listener = class(TJavaGenericImport<JNeoUIBiometricsCallback_ListenerClass, JNeoUIBiometricsCallback_Listener>) end;

   { NeoUIBiometricsCallback (Classe Java do JAR que estende a classe abstrata) }
   JNeoUIBiometricsCallbackClass = interface(JBiometricPrompt_AuthenticationCallbackClass)
      ['{3C4D5E6F-7A8B-9C0D-1E2F-3A4B5C6D7E8F}']
      function init(listener: JNeoUIBiometricsCallback_Listener): JNeoUIBiometricsCallback; cdecl;
   end;
   [JavaSignature('com/imperium/neoui/biometrics/NeoUIBiometricsCallback')]
   JNeoUIBiometricsCallback = interface(JBiometricPrompt_AuthenticationCallback)
      ['{4D5E6F7A-8B9C-0D1E-2F3A-4B5C6D7E8F90}']
   end;
   TJNeoUIBiometricsCallback = class(TJavaGenericImport<JNeoUIBiometricsCallbackClass, JNeoUIBiometricsCallback>) end;

   { Builder }
   JBiometricPrompt_BuilderClass = interface(JObjectClass)
      ['{E0E2A1C3-1F4A-4B6A-B7D8-3F1B4E8C2B3F}']
      function init(context: JContext): JBiometricPrompt_Builder; cdecl;
   end;
   [JavaSignature('android/hardware/biometrics/BiometricPrompt$Builder')]
   JBiometricPrompt_Builder = interface(JObject)
      ['{F0E2A1C3-1F4A-4B6A-B7D8-3F1B4E8C2B3F}']
      function setTitle(title: JCharSequence): JBiometricPrompt_Builder; cdecl;
      function setSubtitle(subtitle: JCharSequence): JBiometricPrompt_Builder; cdecl;
      function setDescription(description: JCharSequence): JBiometricPrompt_Builder; cdecl;
      function setNegativeButton(text: JCharSequence; executor: JExecutor; listener: JDialogInterface_OnClickListener): JBiometricPrompt_Builder; cdecl;
      function build: JBiometricPrompt; cdecl;
   end;
   TJBiometricPrompt_Builder = class(TJavaGenericImport<JBiometricPrompt_BuilderClass, JBiometricPrompt_Builder>) end;

   { BiometricPrompt }
   JBiometricPromptClass = interface(JObjectClass)
      ['{A1E2A1C3-1F4A-4B6A-B7D8-3F1B4E8C2B3F}']
   end;
   [JavaSignature('android/hardware/biometrics/BiometricPrompt')]
   JBiometricPrompt = interface(JObject)
      ['{A2E2A1C3-1F4A-4B6A-B7D8-3F1B4E8C2B3F}']
      procedure authenticate(cancel: JCancellationSignal; executor: JExecutor; callback: JBiometricPrompt_AuthenticationCallback); cdecl;
   end;
   TJBiometricPrompt = class(TJavaGenericImport<JBiometricPromptClass, JBiometricPrompt>) end;

{$ENDIF}

Implementation

End.
