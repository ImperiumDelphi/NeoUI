Unit iOSapi.AuthenticationServices;

Interface

{$IFDEF IOS}
Uses
   Macapi.ObjectiveC, Macapi.ObjCRuntime, iOSapi.Foundation, iOSapi.CocoaTypes;

Type
   ASAuthorizationProviderClass = Interface(NSObjectClass)
      ['{DA3ED5E8-F51D-4589-9404-B4B528BAA311}']
   End;
   ASAuthorizationProvider = Interface(NSObject)
      ['{6DE5FCA5-7B07-4C7C-BAA2-6D33257CC17E}']
   End;
   TASAuthorizationProvider = Class(TOCGenericImport<ASAuthorizationProviderClass, ASAuthorizationProvider>) End;

   ASAuthorizationRequestClass = Interface(NSObjectClass)
      ['{D5EDAE11-F0B2-4A7B-BD27-FDEE6C6D8BE3}']
   End;
   ASAuthorizationRequest = Interface(NSObject)
      ['{4D090AF6-8E3D-4A2D-A444-F9BC5F6B9229}']
   End;
   TASAuthorizationRequest = Class(TOCGenericImport<ASAuthorizationRequestClass, ASAuthorizationRequest>) End;

   ASAuthorizationAppleIDRequestClass = Interface(ASAuthorizationRequestClass)
      ['{2DDB04E6-FA33-40A5-BD9D-84B224422E1A}']
   End;
   ASAuthorizationAppleIDRequest = Interface(ASAuthorizationRequest)
      ['{9C3B9173-8C64-46CE-A6EF-0A405BD0DEDC}']
      Procedure setRequestedScopes(requestedScopes: NSArray); CDecl;
   End;
   TASAuthorizationAppleIDRequest = Class(TOCGenericImport<ASAuthorizationAppleIDRequestClass, ASAuthorizationAppleIDRequest>) End;

   ASAuthorizationAppleIDProviderClass = Interface(ASAuthorizationProviderClass)
      ['{B910AEEF-6893-4BCE-A5AC-DAEF4DB2E8A3}']
   End;
   ASAuthorizationAppleIDProvider = Interface(ASAuthorizationProvider)
      ['{8E12E552-DE18-4731-BCF5-DF37ECA118B8}']
      Function createRequest: ASAuthorizationAppleIDRequest; CDecl;
   End;
   TASAuthorizationAppleIDProvider = Class(TOCGenericImport<ASAuthorizationAppleIDProviderClass, ASAuthorizationAppleIDProvider>) End;

   ASAuthorizationCredentialClass = Interface(NSObjectClass)
      ['{20B2AE57-F1D7-4B9E-B3A9-7A8E72D712C2}']
   End;
   ASAuthorizationCredential = Interface(NSObject)
      ['{17DEE3BA-D273-4D90-BFF4-71F9BDC209A0}']
   End;
   TASAuthorizationCredential = Class(TOCGenericImport<ASAuthorizationCredentialClass, ASAuthorizationCredential>) End;

   ASAuthorizationAppleIDCredentialClass = Interface(ASAuthorizationCredentialClass)
      ['{F9A5D6E1-450C-4A2B-822C-4A446BC98F40}']
   End;
   ASAuthorizationAppleIDCredential = Interface(ASAuthorizationCredential)
      ['{4D6C3A7E-D18A-4217-AE8A-E8504B6D2088}']
      Function user: NSString; CDecl;
      Function identityToken: NSData; CDecl;
      Function email: NSString; CDecl;
      Function fullName: Pointer; CDecl; { NSPersonNameComponents }
   End;
   TASAuthorizationAppleIDCredential = Class(TOCGenericImport<ASAuthorizationAppleIDCredentialClass, ASAuthorizationAppleIDCredential>) End;

   ASAuthorizationClass = Interface(NSObjectClass)
      ['{C8343D21-F94A-4A00-B212-3B45DB2B5C1B}']
   End;
   ASAuthorization = Interface(NSObject)
      ['{1D8DE0BA-8E5A-4B2D-A2A9-497B514D6D63}']
      Function credential: ASAuthorizationCredential; CDecl;
   End;
   TASAuthorization = Class(TOCGenericImport<ASAuthorizationClass, ASAuthorization>) End;

   ASAuthorizationControllerClass = Interface(NSObjectClass)
      ['{A5FDF780-E3B2-4A73-A3B9-247963A0F491}']
   End;
   ASAuthorizationController = Interface(NSObject)
      ['{7B483BDB-F305-4B85-A5BB-8F68F4C698E3}']
      Function initWithAuthorizationRequests(authorizationRequests: NSArray): Pointer; CDecl;
      Procedure setDelegate(delegate: Pointer); CDecl;
      Procedure performRequests; CDecl;
   End;
   TASAuthorizationController = Class(TOCGenericImport<ASAuthorizationControllerClass, ASAuthorizationController>) End;

   ASAuthorizationControllerDelegate = Interface(IObjectiveC)
      ['{3C6FBD5E-B24E-4361-9875-DB23FBD8DBF3}']
      Procedure authorizationController(controller: ASAuthorizationController; didCompleteWithAuthorization: ASAuthorization); CDecl; overload;
      Procedure authorizationController(controller: ASAuthorizationController; didCompleteWithError: NSError); CDecl; overload;
   End;

Function ASAuthorizationScopeEmail: NSString;
Function ASAuthorizationScopeFullName: NSString;

{$ENDIF}

Implementation

{$IFDEF IOS}
Function ASAuthorizationScopeEmail: NSString;
Begin
Result := StrToNSStr('email');
End;

Function ASAuthorizationScopeFullName: NSString;
Begin
Result := StrToNSStr('fullName');
End;
{$ENDIF}

End.
