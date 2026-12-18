Unit NeoUI.Auth.iOS;

Interface

{$IFDEF IOS}
Uses
   System.SysUtils, System.Classes,
   Macapi.ObjectiveC, Macapi.ObjCRuntime, Macapi.Helpers, iOSapi.Foundation,
   iOSapi.AuthenticationServices,
   NeoUI.Messages,
   NeoUI.Auth;

Type
   TNeoNativeAuthIOS = Class;

   TNeoAuthorizationDelegate = Class(TOCLocal, ASAuthorizationControllerDelegate)
   Private
      [Weak] FAuthService: TNeoNativeAuthIOS;
   Public
      Constructor Create(aAuthService: TNeoNativeAuthIOS);
      Procedure authorizationController(controller: ASAuthorizationController; didCompleteWithAuthorization: ASAuthorization); CDecl; overload;
      Procedure authorizationController(controller: ASAuthorizationController; didCompleteWithError: NSError); CDecl; overload;
   End;

   TNeoNativeAuthIOS = Class(TNeoNativeAuthBase)
   Protected
      FDelegate   : TNeoAuthorizationDelegate;
      FController : ASAuthorizationController;
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Login; Override;
      Procedure RenewToken(const aOnSuccess: TNeoAuthResultProc; const aOnError: TNeoAuthErrorProc); Override;
   End;

{$ENDIF}

Implementation

{$IFDEF IOS}

{ TNeoAuthorizationDelegate }

Constructor TNeoAuthorizationDelegate.Create(aAuthService: TNeoNativeAuthIOS);
Begin
Inherited Create;
FAuthService := aAuthService;
End;

Procedure TNeoAuthorizationDelegate.authorizationController(controller: ASAuthorizationController; didCompleteWithAuthorization: ASAuthorization);
Var
   LCredential   : ASAuthorizationCredential;
   LAppleCred    : ASAuthorizationAppleIDCredential;
   LUser         : String;
   LEmail        : String;
   LDisplayName  : String;
   LTokenData    : NSData;
   LTokenStr     : String;
   LNameObj      : NSObject;
   LGiven, LFamily: String;

   Function KeyStr(Const aObj: NSObject; Const aKey: String): String;
   Var
      LPtr: Pointer;
   Begin
   Result := '';
   If not Assigned(aObj) Then Exit;
   LPtr := aObj.valueForKey(StrToNSStr(aKey));
   If LPtr <> Nil Then
      Result := NSStrToStr(TNSString.Wrap(LPtr)).Trim;
   End;

Begin
LCredential := didCompleteWithAuthorization.credential;
If LCredential.isKindOfClass(objc_getClass('ASAuthorizationAppleIDCredential')) Then
   Begin
   LAppleCred := TASAuthorizationAppleIDCredential.Wrap((LCredential as ILocalObject).GetObjectID);
   LUser      := NSStrToStr(LAppleCred.user);
   LEmail     := NSStrToStr(LAppleCred.email);

   LDisplayName := '';
   If LAppleCred.fullName <> Nil Then
      Begin
      LNameObj := TNSObject.Wrap(LAppleCred.fullName);
      LGiven   := KeyStr(LNameObj, 'givenName');
      LFamily  := KeyStr(LNameObj, 'familyName');
      LDisplayName := Trim(LGiven + ' ' + LFamily);
      End;

   LTokenData := LAppleCred.identityToken;
   LTokenStr  := '';
   If LTokenData <> Nil Then
      Begin
      LTokenStr := TEncoding.UTF8.GetString(LTokenData.bytes, 0, LTokenData.length);
      End;

   If Assigned(FAuthService) Then
      FAuthService.DoSuccess(LTokenStr, LEmail, LUser, LDisplayName, '');
   End
Else
   Begin
   If Assigned(FAuthService) Then
      FAuthService.DoError('Credencial inválida.');
   End;
End;

Procedure TNeoAuthorizationDelegate.authorizationController(controller: ASAuthorizationController; didCompleteWithError: NSError);
Begin
If Assigned(FAuthService) Then
   FAuthService.DoError(TNeoUIMessages.PropAuthAppleFailed + NSStrToStr(didCompleteWithError.localizedDescription));
End;

{ TNeoNativeAuthIOS }

Constructor TNeoNativeAuthIOS.Create;
Begin
Inherited Create;
FDelegate := TNeoAuthorizationDelegate.Create(Self);
End;

Destructor TNeoNativeAuthIOS.Destroy;
Begin
FDelegate.Free;
Inherited Destroy;
End;

Procedure TNeoNativeAuthIOS.Login;
Var
   LProvider : ASAuthorizationAppleIDProvider;
   LRequest  : ASAuthorizationAppleIDRequest;
   LScopes   : NSMutableArray;
   LRequests : NSMutableArray;
Begin
LProvider := TASAuthorizationAppleIDProvider.Create;
LRequest  := LProvider.createRequest;

LScopes := TNSMutableArray.Create;
LScopes.addObject((ASAuthorizationScopeEmail as ILocalObject).GetObjectID);
LScopes.addObject((ASAuthorizationScopeFullName as ILocalObject).GetObjectID);
LRequest.setRequestedScopes(LScopes);

LRequests := TNSMutableArray.Create;
LRequests.addObject((LRequest as ILocalObject).GetObjectID);

FController := TASAuthorizationController.Wrap(TASAuthorizationController.Alloc.initWithAuthorizationRequests(LRequests));
FController.setDelegate(FDelegate.GetObjectID);
FController.performRequests;
End;

Procedure TNeoNativeAuthIOS.RenewToken(const aOnSuccess: TNeoAuthResultProc; const aOnError: TNeoAuthErrorProc);
Begin
If Assigned(aOnSuccess) Then OnSuccess(aOnSuccess);
If Assigned(aOnError)   Then OnError(aOnError);
{ Apple Sign-In não tem silent renew equivalente — cai no fluxo interativo. }
DoError(TNeoUIMessages.PropAuthTokenRenewFailed);
End;

{$ENDIF}

End.
