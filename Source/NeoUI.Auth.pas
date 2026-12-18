Unit NeoUI.Auth;

Interface

Uses
   System.SysUtils, System.Classes, System.DateUtils, System.NetEncoding, System.JSON,
   System.Skia;

Type
   TNeoAuthResultProc = Reference To Procedure;
   TNeoAuthErrorProc  = Reference To Procedure(const aMessage: String);

   INeoNativeAuth = Interface
      ['{A3C8E1F2-9B47-4D6A-8E15-2F0C7D91B4A0}']
      Function OnSuccess(const aProc: TNeoAuthResultProc): INeoNativeAuth;
      Function OnError(const aProc: TNeoAuthErrorProc): INeoNativeAuth;
      Function OnPhotoLoaded(const aProc: TNeoAuthResultProc): INeoNativeAuth;
      Function WithWebClientId(const aClientId: String): INeoNativeAuth;
      Function RequireBiometrics(const aReason: String): INeoNativeAuth;
      Procedure Login;
      Procedure RenewToken(const aOnSuccess: TNeoAuthResultProc; const aOnError: TNeoAuthErrorProc);
      Procedure SignOut;

      Function Token: String;
      Function Email: String;
      Function UserId: String;
      Function DisplayName: String;
      Function PhotoUrl: String;
      Function Photo: ISkImage;
      Function TokenExpirationDate: TDateTime;
      Function IsTokenExpired: Boolean;
   End;

   TNeoNativeAuthBase = Class(TInterfacedObject, INeoNativeAuth)
   Protected
      FOnSuccess   : TNeoAuthResultProc;
      FOnError     : TNeoAuthErrorProc;
      FOnPhoto     : TNeoAuthResultProc;
      FWebClientId : String;
      FRequireBiometrics: Boolean;
      FBiometricReason  : String;
      
      FToken       : String;
      FEmail       : String;
      FUserId      : String;
      FDisplayName : String;
      FPhotoUrl    : String;
      FPhoto       : ISkImage;
      FExpiration  : TDateTime;
      
      Procedure ParseJWTClaims;
      Procedure EnsureUserPhoto(Const aPhoto : ISkImage = Nil);
      Procedure DoSuccess(const aToken, aEmail, aUserId, aDisplayName, aPhotoUrl: String);
      Procedure DoPhotoLoaded(const aPhoto: ISkImage);
      Procedure DoError(const aMessage: String);

      Function Token: String;
      Function Email: String;
      Function UserId: String;
      Function DisplayName: String;
      Function PhotoUrl: String;
      Function Photo: ISkImage;
      Function TokenExpirationDate: TDateTime;
      Function IsTokenExpired: Boolean;
   Public
      Function OnSuccess(const aProc: TNeoAuthResultProc): INeoNativeAuth;
      Function OnError(const aProc: TNeoAuthErrorProc): INeoNativeAuth;
      Function OnPhotoLoaded(const aProc: TNeoAuthResultProc): INeoNativeAuth;
      Function WithWebClientId(const aClientId: String): INeoNativeAuth;
      Function RequireBiometrics(const aReason: String): INeoNativeAuth;
      Procedure Login; Virtual; Abstract;
      Procedure RenewToken(const aOnSuccess: TNeoAuthResultProc; const aOnError: TNeoAuthErrorProc); Virtual; Abstract;
      Procedure SignOut; Virtual;
   End;

   TNeoAuthFactory = Class
   Public
      Class Function CreateAuth: INeoNativeAuth;
   End;

Var
   GActiveAuth: INeoNativeAuth;

Implementation

Uses
{$IFDEF ANDROID}
   NeoUI.Auth.Android,
{$ENDIF}
{$IFDEF IOS}
   NeoUI.Auth.iOS,
{$ENDIF}
{$IFDEF MSWINDOWS}
   NeoUI.Auth.Windows,
{$ENDIF}
   NeoUI.Biometrics,
   NeoUI.CoreImage;

{ TNeoNativeAuthBase }

Function TNeoNativeAuthBase.OnSuccess(const aProc: TNeoAuthResultProc): INeoNativeAuth;
Begin
FOnSuccess := aProc;
Result     := Self;
End;

Function TNeoNativeAuthBase.OnError(const aProc: TNeoAuthErrorProc): INeoNativeAuth;
Begin
FOnError := aProc;
Result   := Self;
End;

Function TNeoNativeAuthBase.OnPhotoLoaded(const aProc: TNeoAuthResultProc): INeoNativeAuth;
Begin
FOnPhoto := aProc;
Result   := Self;
End;

Function TNeoNativeAuthBase.WithWebClientId(const aClientId: String): INeoNativeAuth;
Begin
FWebClientId := aClientId;
Result := Self;
End;

Function TNeoNativeAuthBase.RequireBiometrics(const aReason: String): INeoNativeAuth;
Begin
FRequireBiometrics := True;
FBiometricReason   := aReason;
Result := Self;
End;

Procedure TNeoNativeAuthBase.SignOut;
Begin
FToken       := '';
FEmail       := '';
FUserId      := '';
FDisplayName := '';
FPhotoUrl    := '';
FPhoto       := Nil;
FExpiration  := 0;
FRequireBiometrics := False;
FBiometricReason   := '';
End;

Procedure TNeoNativeAuthBase.ParseJWTClaims;
Var
   LParts: TArray<String>;
   LPayload, LDecoded: String;
   LJSON: TJSONObject;
   LValue: TJSONValue;
   LUnixTime: Int64;
Begin
FExpiration := 0;
If FToken = '' Then Exit;

LParts := FToken.Split(['.']);
If Length(LParts) < 2 Then Exit;

LPayload := LParts[1];
// JWT usa Base64Url (ajusta padding e caracteres)
LPayload := LPayload.Replace('-', '+').Replace('_', '/');
While (Length(LPayload) Mod 4) <> 0 Do
   LPayload := LPayload + '=';

try
   LDecoded := TNetEncoding.Base64.Decode(LPayload);
   LJSON := TJSONObject.ParseJSONValue(LDecoded) As TJSONObject;
   If Assigned(LJSON) Then
      Begin
      try
         If LJSON.TryGetValue('exp', LValue) Then
            Begin
            LUnixTime := (LValue As TJSONNumber).AsInt64;
            FExpiration := UnixToDateTime(LUnixTime);
            End;
         { Fallback: claim "name" quando o provedor não passou DisplayName }
         If FDisplayName = '' Then
            Begin
            LValue := LJSON.GetValue('name');
            If Assigned(LValue) And not (LValue Is TJSONNull) Then
               FDisplayName := LValue.Value.Trim;
            End;
      finally
         LJSON.Free;
      end;
      End;
except
   // Se falhar no parse, ignora claims
end;
End;

Procedure TNeoNativeAuthBase.DoSuccess(const aToken, aEmail, aUserId, aDisplayName, aPhotoUrl: String);
Var
   LBio : INeoNativeBiometrics;
Begin
If not Assigned(GActiveAuth) Then Exit;

FToken       := aToken;
FEmail       := aEmail;
FUserId      := aUserId;
FDisplayName := aDisplayName.Trim;
FPhotoUrl    := aPhotoUrl;

ParseJWTClaims;

{ Sem URL de foto: gera avatar de iniciais e registra como UserImage já no sucesso.
  Com URL: o download nativo chama DoPhotoLoaded depois (ou fallback se falhar). }
If FPhotoUrl.Trim = '' Then
   EnsureUserPhoto(Nil);

If FRequireBiometrics Then
   Begin
   Try
      LBio := TNeoBiometricsFactory.CreateBiometrics;
      If LBio = Nil Then
         Begin
         If Assigned(FOnSuccess) Then
            FOnSuccess();
         GActiveAuth := Nil;
         Exit;
         End;
      LBio
         .Reason(FBiometricReason)
         .OnSuccess(
            Procedure
            Begin
            If Assigned(FOnSuccess) Then FOnSuccess();
            GActiveAuth := Nil; // Libera a memória da autenticação
            End)
         .OnError(
            Procedure(Const aMsg: String)
            Begin
            DoError(aMsg);
            // DoError já vai limpar o GActiveAuth no seu corpo
            End)
         .Execute;
   Except
      On E: Exception Do
         DoError('Falha na biometria após o login: ' + E.Message);
      End;
   End
Else
   Begin
   Try
      If Assigned(FOnSuccess) Then
         FOnSuccess();
   Except
      On E: Exception Do
         Begin
         DoError('Falha ao concluir o login: ' + E.Message);
         Exit;
         End;
      End;
   GActiveAuth := Nil; // Libera a memória
   End;
End;

Procedure TNeoNativeAuthBase.EnsureUserPhoto(Const aPhoto : ISkImage);
Var
   LPhoto : ISkImage;
Begin
LPhoto := aPhoto;
If not Assigned(LPhoto) Then
   Try
      LPhoto := TNeoImages.MakeInitialsAvatar(FDisplayName, 256, FEmail);
   Except
      LPhoto := Nil;
   End;
DoPhotoLoaded(LPhoto);
End;

Procedure TNeoNativeAuthBase.DoPhotoLoaded(const aPhoto: ISkImage);
Var
   LProc       : TNeoAuthResultProc;
   LPhoto      : ISkImage;
   LHadSource  : Boolean;
Begin
{ Foto costuma chegar após DoSuccess (que já zera GActiveAuth). O objeto
  permanece vivo via INeoNativeAuth (ex.: FAuth no Login) — não abortar.
  Nil / falha de download → avatar com iniciais. Sempre registra UserImage. }
LHadSource := Assigned(aPhoto);
LPhoto := aPhoto;
If not Assigned(LPhoto) Then
   Try
      LPhoto := TNeoImages.MakeInitialsAvatar(FDisplayName, 256, FEmail);
   Except
      LPhoto := Nil;
   End;

FPhoto := LPhoto;
If Assigned(FPhoto) Then
   NeoImages.AddImage('UserImage', FPhoto);

{ OnPhoto só quando há imagem real (download/nativo) ou não havia URL
  (iniciais deliberadas). Falha de download com URL NÃO dispara — evita
  sobrescrever cache em disco com avatar de iniciais. }
LProc := FOnPhoto;
If Assigned(LProc) And (LHadSource Or (FPhotoUrl.Trim = '')) Then
   LProc();
End;

Procedure TNeoNativeAuthBase.DoError(const aMessage: String);
Var
   LProc: TNeoAuthErrorProc;
Begin
If not Assigned(GActiveAuth) Then Exit;

LProc := FOnError;
If Assigned(LProc) Then
   LProc(aMessage);
   
GActiveAuth := Nil; // Libera a memória
End;

Function TNeoNativeAuthBase.Token               : String;    Begin Result := FToken;       End;
Function TNeoNativeAuthBase.Email               : String;    Begin Result := FEmail;       End;
Function TNeoNativeAuthBase.UserId              : String;    Begin Result := FUserId;      End;
Function TNeoNativeAuthBase.DisplayName         : String;    Begin Result := FDisplayName; End;
Function TNeoNativeAuthBase.PhotoUrl            : String;    Begin Result := FPhotoUrl;    End;
Function TNeoNativeAuthBase.Photo               : ISkImage;  Begin Result := FPhoto;       End;
Function TNeoNativeAuthBase.TokenExpirationDate : TDateTime; Begin Result := FExpiration;  End;
Function TNeoNativeAuthBase.IsTokenExpired      : Boolean;   Begin Result := (FExpiration = 0) Or (Now > FExpiration); End;

{ TNeoAuthFactory }

Class Function TNeoAuthFactory.CreateAuth: INeoNativeAuth;
Begin
{$IFDEF ANDROID}
Result := TNeoNativeAuthAndroid.Create;
{$ENDIF}
{$IFDEF IOS}
Result := TNeoNativeAuthIOS.Create;
{$ENDIF}
{$IFDEF MSWINDOWS}
Result := TNeoNativeAuthWindows.Create;
{$ENDIF}
{$IFNDEF ANDROID}{$IFNDEF IOS}{$IFNDEF MSWINDOWS}
Result := Nil;
{$ENDIF}{$ENDIF}{$ENDIF}

GActiveAuth := Result;
End;

End.
