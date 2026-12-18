Unit NeoUI.Biometrics.Android;

Interface

{$IFDEF ANDROID}
Uses
   System.SysUtils, System.Classes,
   Androidapi.JNIBridge, Androidapi.JNI.JavaTypes, Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.App, Androidapi.Helpers, FMX.Platform.Android,
   Androidapi.JNI.Os, Androidapi.JNI.Biometrics,
   NeoUI.Messages,
   NeoUI.Biometrics;

Type
   { TNeoBiometricCallbackProxy }
   TNeoBiometricCallbackProxy = class(TJavaLocal, JNeoUIBiometricsCallback_Listener)
   private
      FAuth: TNeoNativeBiometricsBase;
   public
      constructor Create(aAuth: TNeoNativeBiometricsBase);
      procedure onAuthenticationError(errorCode: Integer; errString: JCharSequence); cdecl;
      procedure onAuthenticationFailed; cdecl;
      procedure onAuthenticationHelp(helpCode: Integer; helpString: JCharSequence); cdecl;
      procedure onAuthenticationSucceeded(result: JBiometricPrompt_AuthenticationResult); cdecl;
   end;

   { TNeoBiometricCancelProxy }
   TNeoBiometricCancelProxy = class(TJavaLocal, JDialogInterface_OnClickListener)
   private
      FAuth: TNeoNativeBiometricsBase;
   public
      constructor Create(aAuth: TNeoNativeBiometricsBase);
      procedure onClick(dialog: JDialogInterface; which: Integer); cdecl;
   end;

   TNeoNativeBiometricsAndroid = class(TNeoNativeBiometricsBase)
   private
      FCallback   : TNeoBiometricCallbackProxy;
      FCancelProxy: TNeoBiometricCancelProxy;
   public
      constructor Create;
      destructor Destroy; override;
      procedure Execute; override;
   end;

{$ENDIF}

Implementation

{$IFDEF ANDROID}

{ TNeoBiometricCallbackProxy }

constructor TNeoBiometricCallbackProxy.Create(aAuth: TNeoNativeBiometricsBase);
begin
inherited Create;
FAuth := aAuth;
end;

procedure TNeoBiometricCallbackProxy.onAuthenticationError(errorCode: Integer; errString: JCharSequence);
var
   LMsg: String;
begin
if Assigned(FAuth) then
   begin
   if errString <> nil then
      LMsg := JStringToString(errString.toString)
   else
      LMsg := 'Biometria cancelada.';
      
   FAuth.DoError(LMsg);
   end;
end;

procedure TNeoBiometricCallbackProxy.onAuthenticationFailed;
begin
// NÃO disparamos erro aqui!
// O Android apenas treme o cadeado na tela e diz "Não reconhecido".
// O usuário ainda pode tentar de novo ou clicar em Cancelar.
// Se chamarmos FAuth.DoError aqui, a variável global seria zerada e o evento de sucesso futuro seria ignorado.
end;

procedure TNeoBiometricCallbackProxy.onAuthenticationHelp(helpCode: Integer; helpString: JCharSequence);
begin
// Ignora o help
end;

procedure TNeoBiometricCallbackProxy.onAuthenticationSucceeded(result: JBiometricPrompt_AuthenticationResult);
begin
if Assigned(FAuth) then
   FAuth.DoSuccess;
end;

{ TNeoBiometricCancelProxy }

constructor TNeoBiometricCancelProxy.Create(aAuth: TNeoNativeBiometricsBase);
begin
inherited Create;
FAuth := aAuth;
end;

procedure TNeoBiometricCancelProxy.onClick(dialog: JDialogInterface; which: Integer);
begin
// O usuário clicou no botão "Cancelar" da biometria
if Assigned(FAuth) then
   FAuth.DoError('Biometria cancelada pelo usuário.');
end;

{ TNeoNativeBiometricsAndroid }

constructor TNeoNativeBiometricsAndroid.Create;
begin
inherited Create;
FCallback    := TNeoBiometricCallbackProxy.Create(Self);
FCancelProxy := TNeoBiometricCancelProxy.Create(Self);
end;

destructor TNeoNativeBiometricsAndroid.Destroy;
begin
FCallback.Free;
FCancelProxy.Free;
inherited;
end;

procedure TNeoNativeBiometricsAndroid.Execute;
begin
// Mantém a interface viva na memória para não ser destruída pelo Garbage Collector do Delphi
GActiveBiometrics := Self;

// Regra de Ouro do Android: Qualquer manipulação de UI (como a tela de Biometria) 
// DEVE ser chamada na Thread Principal, caso contrário os callbacks podem falhar silenciosamente!
TThread.Queue(nil, procedure
   var
      LBuilder: JBiometricPrompt_Builder;
      LPrompt: JBiometricPrompt;
      LExecutor: JExecutor;
      LCancel: JCancellationSignal;
      LNegativeText: JCharSequence;
      LJavaCallback: JBiometricPrompt_AuthenticationCallback;
   begin
   // Em API >= 28, chamamos a biometria
   LBuilder := TJBiometricPrompt_Builder.JavaClass.init(TAndroidHelper.Context);
   LBuilder.setTitle(StrToJCharSequence(TNeoUIMessages.PropBioAuthTitle));
   LBuilder.setDescription(StrToJCharSequence(FReason));

   // Placeholder para o botão negativo (ex: Cancelar)
   LNegativeText := StrToJCharSequence(TNeoUIMessages.PropCancelar);
   LExecutor := TAndroidHelper.Context.getMainExecutor;

   // A API da biometria exige que o listener não seja nulo, então passamos a nossa própria classe Proxy!
   LBuilder.setNegativeButton(LNegativeText, LExecutor, FCancelProxy);

   LPrompt := LBuilder.build;
   LCancel := TJCancellationSignal.JavaClass.init;

   // Instancia a nossa classe Java (do JAR) passando a interface Delphi como Listener
   LJavaCallback := TJNeoUIBiometricsCallback.JavaClass.init(FCallback);

   LPrompt.authenticate(LCancel, LExecutor, LJavaCallback);
   end);
end;

{$ENDIF}

End.
