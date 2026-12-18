Unit Androidapi.JNI.Auth;

Interface

{$IFDEF ANDROID}
Uses
   Androidapi.JNIBridge, Androidapi.JNI.JavaTypes, Androidapi.JNI.GraphicsContentViewText, Androidapi.JNI.App,
   Androidapi.JNI.Net;

Type
   JTask = interface;
   JGoogleSignInAccount = interface;
   JGoogleSignInOptions = interface;
   JGoogleSignInOptions_Builder = interface;
   JGoogleSignInClient = interface;
   JGoogleSignIn = interface;

   // com.google.android.gms.tasks.Task
   JTaskClass = Interface(JObjectClass)
      ['{1B9D5B5A-C4CD-48AC-843A-C4EF3A4B8F07}']
   End;
   [JavaSignature('com/google/android/gms/tasks/Task')]
   JTask = Interface(JObject)
      ['{178709C2-C023-45B0-8025-0F0606B491EE}']
      Function isComplete: Boolean; CDecl;
      Function isSuccessful: Boolean; CDecl;
      Function getResult: JObject; CDecl;
      Function getException: JException; CDecl;
   End;
   TJTask = Class(TJavaGenericImport<JTaskClass, JTask>) End;

   // com.google.android.gms.auth.api.signin.GoogleSignInAccount
   JGoogleSignInAccountClass = Interface(JObjectClass)
      ['{1CCB5BB1-5246-44EE-A20D-1B2FDFDF63AC}']
   End;
   [JavaSignature('com/google/android/gms/auth/api/signin/GoogleSignInAccount')]
   JGoogleSignInAccount = Interface(JObject)
      ['{5A6BD6A9-E201-49CE-AA84-0BC0F4756306}']
      Function getEmail: JString; CDecl;
      Function getIdToken: JString; CDecl;
      Function getId: JString; CDecl;
      Function getDisplayName: JString; CDecl;
      Function getPhotoUrl: Jnet_Uri; CDecl;
   End;
   TJGoogleSignInAccount = Class(TJavaGenericImport<JGoogleSignInAccountClass, JGoogleSignInAccount>) End;

   // com.google.android.gms.auth.api.signin.GoogleSignInOptions
   JGoogleSignInOptionsClass = Interface(JObjectClass)
      ['{E1A29D44-77A2-4467-BDEE-779836B316D4}']
      Function _GetDEFAULT_SIGN_IN: JGoogleSignInOptions; CDecl;
      Property DEFAULT_SIGN_IN: JGoogleSignInOptions Read _GetDEFAULT_SIGN_IN;
   End;
   [JavaSignature('com/google/android/gms/auth/api/signin/GoogleSignInOptions')]
   JGoogleSignInOptions = Interface(JObject)
      ['{6DEB3944-59E4-4DDE-A3C3-FBB3F2A48C9A}']
   End;
   TJGoogleSignInOptions = Class(TJavaGenericImport<JGoogleSignInOptionsClass, JGoogleSignInOptions>) End;

   // com.google.android.gms.auth.api.signin.GoogleSignInOptions$Builder
   JGoogleSignInOptions_BuilderClass = Interface(JObjectClass)
      ['{2D852C06-4444-4286-B91F-77DFF86CE974}']
      Function init(options: JGoogleSignInOptions): JGoogleSignInOptions_Builder; CDecl;
   End;
   [JavaSignature('com/google/android/gms/auth/api/signin/GoogleSignInOptions$Builder')]
   JGoogleSignInOptions_Builder = Interface(JObject)
      ['{CFCC91D4-1B1D-47AE-BD99-A0AFB2BEBDDF}']
      Function requestEmail: JGoogleSignInOptions_Builder; CDecl;
      Function requestIdToken(serverClientId: JString): JGoogleSignInOptions_Builder; CDecl;
      Function requestProfile: JGoogleSignInOptions_Builder; CDecl;
      Function build: JGoogleSignInOptions; CDecl;
   End;
   TJGoogleSignInOptions_Builder = Class(TJavaGenericImport<JGoogleSignInOptions_BuilderClass, JGoogleSignInOptions_Builder>) End;

   // com.google.android.gms.auth.api.signin.GoogleSignInClient
   JGoogleSignInClientClass = Interface(JObjectClass)
      ['{386A2E80-ABDB-4FA9-9EED-02CEEAE4A0E0}']
   End;
   [JavaSignature('com/google/android/gms/auth/api/signin/GoogleSignInClient')]
   JGoogleSignInClient = Interface(JObject)
      ['{BF6FCA91-B89B-4D19-9BDE-D71DCBBDA7E9}']
      Function getSignInIntent: JIntent; CDecl;
      Function signOut: JTask; CDecl;
      Function silentSignIn: JTask; CDecl;
   End;
   TJGoogleSignInClient = Class(TJavaGenericImport<JGoogleSignInClientClass, JGoogleSignInClient>) End;

   // com.google.android.gms.auth.api.signin.GoogleSignIn
   JGoogleSignInClass = Interface(JObjectClass)
      ['{7B4EBE0E-8041-4566-B1FF-12FBA2743825}']
      Function getClient(context: JContext; options: JGoogleSignInOptions): JGoogleSignInClient; CDecl; overload;
      Function getClient(activity: JActivity; options: JGoogleSignInOptions): JGoogleSignInClient; CDecl; overload;
      Function getSignedInAccountFromIntent(data: JIntent): JTask; CDecl;
   End;
   [JavaSignature('com/google/android/gms/auth/api/signin/GoogleSignIn')]
   JGoogleSignIn = Interface(JObject)
      ['{2696C3D8-7255-4DAB-8051-5BA47DC54F11}']
   End;
   TJGoogleSignIn = Class(TJavaGenericImport<JGoogleSignInClass, JGoogleSignIn>) End;

{$ENDIF}

Implementation

End.
