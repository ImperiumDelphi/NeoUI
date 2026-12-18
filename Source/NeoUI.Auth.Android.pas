Unit NeoUI.Auth.Android;

Interface

{$IFDEF ANDROID}
Uses
   System.SysUtils, System.Classes, System.Messaging, System.Threading,
   System.Skia, NeoUI.CoreImage,
   Androidapi.JNIBridge, Androidapi.JNI.JavaTypes, Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.App, Androidapi.Helpers, FMX.Platform.Android,
   Androidapi.JNI.Net, Androidapi.JNI.Auth, NeoUI.Auth, NeoUI.Messages;

Type
   TNeoNativeAuthAndroid = Class(TNeoNativeAuthBase)
   Private
      FMessageSubscriptionID: Integer;
      Procedure HandleActivityResult(const Sender: TObject; const M: TMessage);
      Function EnsureClient: JGoogleSignInClient;
   Protected
      FClient : JGoogleSignInClient;
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Login; Override;
      Procedure RenewToken(const aOnSuccess: TNeoAuthResultProc; const aOnError: TNeoAuthErrorProc); Override;
      Procedure SignOut; Override;
   End;
{$ENDIF}

Implementation

{$IFDEF ANDROID}

{ TNeoNativeAuthAndroid }

Constructor TNeoNativeAuthAndroid.Create;
Begin
Inherited Create;
FMessageSubscriptionID := TMessageManager.DefaultManager.SubscribeToMessage(
   TMessageResultNotification, HandleActivityResult);
End;

Destructor TNeoNativeAuthAndroid.Destroy;
Begin
TMessageManager.DefaultManager.Unsubscribe(TMessageResultNotification, FMessageSubscriptionID);
Inherited Destroy;
End;

Function TNeoNativeAuthAndroid.EnsureClient: JGoogleSignInClient;
Var
   LBuilder : JGoogleSignInOptions_Builder;
   LOptions : JGoogleSignInOptions;
Begin
Result := Nil;
If FClient = Nil Then
   Begin
   LBuilder := TJGoogleSignInOptions_Builder.JavaClass.init(TJGoogleSignInOptions.JavaClass.DEFAULT_SIGN_IN);
   LBuilder := LBuilder.requestEmail;
   If FWebClientId <> '' Then
      LBuilder := LBuilder.requestIdToken(StringToJString(FWebClientId));
   LOptions := LBuilder.build;
   FClient  := TJGoogleSignIn.JavaClass.getClient(TAndroidHelper.Context, LOptions);
   End;
Result := FClient;
End;

Procedure TNeoNativeAuthAndroid.Login;
Var
   LIntent : JIntent;
   LClient : JGoogleSignInClient;
Begin
GActiveAuth := Self; // Impede que o objeto seja destruído pelo Garbage Collector
Try
   LClient := EnsureClient;
   If LClient = Nil Then
      Begin
      DoError('Não foi possível iniciar o Google Sign-In neste aparelho.');
      Exit;
      End;
   LIntent := LClient.getSignInIntent;
   If LIntent = Nil Then
      Begin
      DoError('Google Sign-In indisponível. Verifique se há conta Google e o Play Services.');
      Exit;
      End;
   TAndroidHelper.Activity.startActivityForResult(LIntent, 9001);
Except
   On E: Exception Do
      DoError('Falha ao abrir o login Google: ' + E.Message);
   End;
End;

Procedure TNeoNativeAuthAndroid.RenewToken(const aOnSuccess: TNeoAuthResultProc; const aOnError: TNeoAuthErrorProc);
Var
   LTask   : JTask;
   LClient : JGoogleSignInClient;
Begin
If Assigned(aOnSuccess) Then OnSuccess(aOnSuccess);
If Assigned(aOnError)   Then OnError(aOnError);

GActiveAuth := Self; // Impede que o objeto seja destruído

Try
   LClient := EnsureClient;
   If LClient = Nil Then
      Begin
      DoError(TNeoUIMessages.PropAuthTokenRenewFailed);
      Exit;
      End;
   LTask := LClient.silentSignIn;
Except
   On E: Exception Do
      Begin
      DoError(TNeoUIMessages.PropAuthTokenRenewFailed);
      Exit;
      End;
   End;

TTask.Run(
   Procedure
   Var
      LAccount   : JGoogleSignInAccount;
      LPhotoUri  : Jnet_Uri;
      LPhotoStr  : String;
      LDispName  : String;
      LDispJ     : JString;
   Begin
   // Aguarda a conclusão da tarefa do Google (executando em background)
   While not LTask.isComplete Do
      Sleep(50);

   If LTask.isSuccessful Then
      Begin
      LAccount := TJGoogleSignInAccount.Wrap((LTask.getResult as ILocalObject).GetObjectID);
      
      LPhotoUri := LAccount.getPhotoUrl;
      If LPhotoUri <> Nil Then
         LPhotoStr := JStringToString(LPhotoUri.toString)
      Else
         LPhotoStr := '';

      LDispJ := LAccount.getDisplayName;
      If LDispJ <> Nil Then
         LDispName := JStringToString(LDispJ)
      Else
         LDispName := '';

      // Trazemos o resultado para a Thread Principal
      TThread.Queue(Nil,
         Procedure
         Begin
         DoSuccess(
            JStringToString(LAccount.getIdToken),
            JStringToString(LAccount.getEmail),
            JStringToString(LAccount.getId),
            LDispName,
            LPhotoStr
         );

         If LPhotoStr <> '' Then
            Begin
            TNeoImageRegistry.Instance.GetImage(LPhotoStr,
               Procedure(aImage: ISkImage)
               Begin
                  TThread.Queue(Nil,
                     Procedure
                     Begin
                     EnsureUserPhoto(aImage);
                     End);
               End);
            End;
         End);
      End
   Else
      Begin
      TThread.Queue(Nil,
         Procedure
         Begin
         DoError(TNeoUIMessages.PropAuthTokenRenewFailed);
         End);
      End;
   End);
End;

Procedure TNeoNativeAuthAndroid.HandleActivityResult(const Sender: TObject; const M: TMessage);
Var
   LResultMsg : TMessageResultNotification;
   LTask      : JTask;
   LEx        : JException;
   LExMsg     : String;
   LAccount   : JGoogleSignInAccount;
   LPhotoUri  : Jnet_Uri;
   LPhotoStr  : String;
   LDispName  : String;
   LDispJ     : JString;
Begin
If Not (M Is TMessageResultNotification) Then
   Exit;
Try
   LResultMsg := TMessageResultNotification(M);
   If LResultMsg.RequestCode <> 9001 Then
      Exit;

   { O Google Sign-In retorna RESULT_CANCELED tanto quando o usuário cancela (12501)
     quanto em erros como DEVELOPER_ERROR (10: SHA-1 / Package / WebClientId).
     Sempre inspecionamos getSignedInAccountFromIntent antes de assumir cancelamento. }
   If LResultMsg.Value = Nil Then
      Begin
      If LResultMsg.ResultCode <> TJActivity.JavaClass.RESULT_OK Then
         DoError('Login cancelado pelo usuário.')
      Else
         DoError(TNeoUIMessages.PropAuthGoogleFailed);
      Exit;
      End;

   LTask := TJGoogleSignIn.JavaClass.getSignedInAccountFromIntent(LResultMsg.Value);
   If (LTask = Nil) Or (Not LTask.isSuccessful) Then
      Begin
      LExMsg := '';
      If LTask <> Nil Then
         Begin
         LEx := LTask.getException;
         If (LEx <> Nil) And (LEx.getMessage <> Nil) Then
            LExMsg := JStringToString(LEx.getMessage);
         End;
      If (Pos('12501', LExMsg) > 0) Or ((LExMsg = '') And (LResultMsg.ResultCode <> TJActivity.JavaClass.RESULT_OK)) Then
         DoError('Login cancelado pelo usuário.')
      Else If Pos('10:', LExMsg) > 0 Then
         DoError('Erro Google Sign-In (10 - DEVELOPER_ERROR): verifique SHA-1, Package Name ou WebClientId.')
      Else If Pos('7:', LExMsg) > 0 Then
         DoError('Erro de rede no login Google (7). Verifique sua conexão.')
      Else If LExMsg <> '' Then
         DoError('Falha no login Google: ' + LExMsg)
      Else
         DoError(TNeoUIMessages.PropAuthGoogleFailed);
      Exit;
      End;

   LAccount := TJGoogleSignInAccount.Wrap((LTask.getResult as ILocalObject).GetObjectID);
   If LAccount = Nil Then
      Begin
      DoError(TNeoUIMessages.PropAuthGoogleFailed);
      Exit;
      End;

   LPhotoUri := LAccount.getPhotoUrl;
   If LPhotoUri <> Nil Then
      LPhotoStr := JStringToString(LPhotoUri.toString)
   Else
      LPhotoStr := '';

   LDispJ := LAccount.getDisplayName;
   If LDispJ <> Nil Then
      LDispName := JStringToString(LDispJ)
   Else
      LDispName := '';

   DoSuccess(
      JStringToString(LAccount.getIdToken),
      JStringToString(LAccount.getEmail),
      JStringToString(LAccount.getId),
      LDispName,
      LPhotoStr
   );

   If LPhotoStr <> '' Then
      Begin
      TNeoImageRegistry.Instance.GetImage(LPhotoStr,
         Procedure(aImage: ISkImage)
         Begin
         TThread.Queue(Nil,
            Procedure
            Begin
            Try
               EnsureUserPhoto(aImage);
            Except
               End;
            End);
         End);
      End;
Except
   On E: Exception Do
      DoError('Falha ao processar o login Google: ' + E.Message);
   End;
End;

Procedure TNeoNativeAuthAndroid.SignOut;
Var
   LEnsure : JGoogleSignInClient;
Begin
Try
   LEnsure := EnsureClient;
   If System.Assigned(LEnsure) Then
      EnsureClient.signOut;
Except
   End;
Inherited SignOut;
End;

{$ENDIF}

End.
