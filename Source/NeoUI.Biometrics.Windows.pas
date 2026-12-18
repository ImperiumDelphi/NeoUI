Unit NeoUI.Biometrics.Windows;

Interface

{$IFDEF MSWINDOWS}
Uses
   System.SysUtils,
   System.Classes,
   System.Win.WinRT,
   WinAPI.Security.Credentials,
   Winapi.WinRT,
   Winapi.CommonTypes,
   NeoUI.Messages,
   NeoUI.Biometrics;


Type
   TNeoWindowsBiometrics = Class;

   TUserConsentCompletedHandler = Class(TInterfacedObject, AsyncOperationCompletedHandler_1__UI_UserConsentVerificationResult)
   Private
      [Weak] FBiometrics: TNeoWindowsBiometrics;
   Public
      Constructor Create(ABiometrics: TNeoWindowsBiometrics);
      Procedure Invoke(aasyncInfo: IAsyncOperation_1__UI_UserConsentVerificationResult; aasyncStatus: AsyncStatus); Safecall;
   End;

   TNeoWindowsBiometrics = Class(TNeoNativeBiometricsBase)
   Private
      FHandler: AsyncOperationCompletedHandler_1__UI_UserConsentVerificationResult;
   Public
      Procedure Execute; Override;
   End;
{$ENDIF}

Implementation

{$IFDEF MSWINDOWS}
{ TUserConsentCompletedHandler }

Constructor TUserConsentCompletedHandler.Create(ABiometrics: TNeoWindowsBiometrics);
Begin
Inherited Create;
FBiometrics := ABiometrics;
End;

Procedure TUserConsentCompletedHandler.Invoke(aasyncInfo: IAsyncOperation_1__UI_UserConsentVerificationResult; aasyncStatus: AsyncStatus);
Var
   LResult: UI_UserConsentVerificationResult;
Begin
If not Assigned(FBiometrics) Then Exit;

If aasyncStatus = AsyncStatus.Completed Then
   Begin
   LResult := aasyncInfo.GetResults;
   Case LResult Of
      UI_UserConsentVerificationResult.Verified:
         TThread.Queue(Nil, Procedure Begin FBiometrics.DoSuccess; End);
      UI_UserConsentVerificationResult.Canceled:
         TThread.Queue(Nil, Procedure Begin FBiometrics.DoError('Biometria cancelada pelo usuário.'); End);
      UI_UserConsentVerificationResult.DeviceNotPresent,
      UI_UserConsentVerificationResult.NotConfiguredForUser:
         TThread.Queue(Nil, Procedure Begin FBiometrics.DoError(TNeoUIMessages.PropBioNoDeviceWindows); End);
   Else
      TThread.Queue(Nil, Procedure Begin FBiometrics.DoError(TNeoUIMessages.PropBioAuthFailedWindows); End);
   End;
   End
Else
   Begin
   TThread.Queue(Nil, Procedure Begin FBiometrics.DoError(TNeoUIMessages.PropBioInvokeErrorWindows); End);
   End;
End;

{ TNeoWindowsBiometrics }

Procedure TNeoWindowsBiometrics.Execute;
Var
   LMsg: String;
   LWinString: TWindowsString;
   LOp: IAsyncOperation_1__UI_UserConsentVerificationResult;
Begin
LMsg := FReason;
if LMsg = '' then LMsg := TNeoUIMessages.PropBioAuthRequired;

try
   LWinString := TWindowsString.Create(LMsg);
   LOp := TUI_UserConsentVerifier.RequestVerificationAsync(LWinString);
   
   FHandler := TUserConsentCompletedHandler.Create(Self);
   LOp.Completed := FHandler;

except
   on E: Exception do
      DoError(TNeoUIMessages.PropBioInitErrorWindows + E.Message);
   end;
End;
{$ENDIF}

End.
