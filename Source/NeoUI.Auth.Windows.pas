Unit NeoUI.Auth.Windows;

Interface

{$IFDEF MSWINDOWS}
Uses
   System.SysUtils,
   System.Classes,
   WinAPI.CommonTypes,
   NeoUI.Auth,
   NeoUI.Biometrics;

Type
   TNeoNativeAuthWindows = Class(TNeoNativeAuthBase)
   Private
      Procedure ProceedToFakeLogin;
   Public
      Procedure Login; Override;
      Procedure RenewToken(const aOnSuccess: TNeoAuthResultProc; const aOnError: TNeoAuthErrorProc); Override;
   End;
{$ENDIF}

Implementation

{$IFDEF MSWINDOWS}

Uses
   System.Threading, System.Skia,
   Winapi.WinRT, System.Win.WinRT, WinAPI.Foundation, WinAPI.SystemRT, 
   WinAPI.Storage, WinAPI.Storage.Streams;

{ TNeoNativeAuthWindows }

Procedure TNeoNativeAuthWindows.ProceedToFakeLogin;
Begin
TTask.Run(
   Procedure
   Var
      LUser, LEmail, LName: String;
      LPhoto: ISkImage;
      LFile: IStorageFile;
      
      Function AwaitString(AOp: IAsyncOperation_1__HSTRING): String;
      Begin
      Result := '';
      If not Assigned(AOp) Then Exit;
      While (AOp as IAsyncInfo).Status = AsyncStatus.Started Do Sleep(20);
      If (AOp as IAsyncInfo).Status = AsyncStatus.Completed Then
         Result := AOp.GetResults.ToString;
      End;

      Function FetchPhoto(AFile: IStorageFile): ISkImage;
      Var
         LOpRead: IAsyncOperation_1__IRandomAccessStreamWithContentType;
         LStream: IRandomAccessStreamWithContentType;
         LReader: IDataReader;
         LOpLoad: IAsyncOperation_1__Cardinal;
         LCount: Cardinal;
         LBytes: TArray<Byte>;
         LMem: TBytesStream;
      Begin
      Result := Nil;
      If not Assigned(AFile) Then Exit;

      LOpRead := (AFile as IRandomAccessStreamReference).OpenReadAsync;
      While (LOpRead as IAsyncInfo).Status = AsyncStatus.Started Do Sleep(20);
      
      If (LOpRead as IAsyncInfo).Status = AsyncStatus.Completed Then
         Begin
         LStream := LOpRead.GetResults;
         LReader := TDataReader.CreateDataReader(LStream As IInputStream);
         LOpLoad := LReader.LoadAsync((LStream as IRandomAccessStream).Size);
         
         While (LOpLoad as IAsyncInfo).Status = AsyncStatus.Started Do Sleep(20);
         
         If (LOpLoad as IAsyncInfo).Status = AsyncStatus.Completed Then
            Begin
            LCount := LOpLoad.GetResults;
            If LCount > 0 Then
               Begin
               SetLength(LBytes, LCount);
               LReader.ReadBytes(LCount, @LBytes[0]);
               LMem := TBytesStream.Create(LBytes);
               Try
                  Result := TSkImage.MakeFromEncodedStream(LMem);
               Finally
                  LMem.Free;
               End;
               End;
            End;
         End;
      End;

   Begin
   LUser := GetEnvironmentVariable('USERNAME');
   If LUser = '' Then LUser := 'developer';
   
   LEmail := LUser + '@windows.local';
   LName  := LUser;
   LPhoto := Nil;

   Try
      If TUserProfile_UserInformation.get_NameAccessAllowed Then
         Begin
         LName  := AwaitString(TUserProfile_UserInformation.GetDisplayNameAsync);
         LEmail := AwaitString(TUserProfile_UserInformation.GetPrincipalNameAsync);
         
         If LName = '' Then LName := LUser;
         If LEmail = '' Then LEmail := LUser + '@windows.local';

         LFile := TUserProfile_UserInformation.GetAccountPicture(UserProfile_AccountPictureKind.LargeImage);
         If Assigned(LFile) Then
            LPhoto := FetchPhoto(LFile);
         End;
   Except
      // Se falhar (ex: sem permissão ou API não suportada), cai no fallback
   End;

   TThread.Queue(Nil, 
      Procedure
      Begin
      DoSuccess('fake_windows_token_123', LEmail, LUser, LName, '');
      If Assigned(LPhoto) Then
         EnsureUserPhoto(LPhoto);
      End);
   End);
End;

Procedure TNeoNativeAuthWindows.Login;
Begin
// A classe base TNeoNativeAuthBase.DoSuccess JÁ FAZ a checagem de biometria!
// Então basta chamarmos o Fake Login aqui, e a classe base se encarregará 
// de subir a tela do Windows Hello automaticamente caso tenha sido exigida.
ProceedToFakeLogin;
End;

Procedure TNeoNativeAuthWindows.RenewToken(const aOnSuccess: TNeoAuthResultProc; const aOnError: TNeoAuthErrorProc);
Begin
{ Mesmo caminho do Login fake — permite AutoLogin no Windows. }
If Assigned(aOnSuccess) Then OnSuccess(aOnSuccess);
If Assigned(aOnError)   Then OnError(aOnError);
ProceedToFakeLogin;
End;

{$ENDIF}

End.
