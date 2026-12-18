# Armazenamento Seguro (`Hardware.SecureStorage` / `NeoUI.SecureStorage`)

Cofre chave-valor nativo para tokens JWT, refresh tokens, credenciais e chaves sensíveis — sem bibliotecas externas e sem chaves *hardcoded* no código Delphi.

> Fonte de verdade: `NeoUI.SecureStorage.pas`, `NeoUI.SecureStorage.Windows.pas`, `NeoUI.SecureStorage.Android.pas`, `NeoUI.SecureStorage.iOS.pas`, `NeoUI.Hardware.pas`, `NeoUI.Interfaces.pas`.
> Manual completo: `C:\Delphi\NeoUI\Manuais\NeoUI.SecureStorage.md`.

## Backends nativos
- **Android:** `AndroidKeyStore` (AES-256-GCM com IV aleatório por gravação) + `SharedPreferences` (`MODE_PRIVATE`). Estritamente isolado ao PackageName/UID do app pelo SO/hardware (*TEE / StrongBox*).
- **iOS:** Keychain Services (`Security.framework`, `kSecClassGenericPassword`, `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`). Estritamente isolado ao `<TeamID>.<BundleID>` do app.
- **Windows:** `DPAPI` (`CryptProtectData` / `CryptUnprotectData`, `crypt32.dll`) com entropia derivada do app e namespace, gravado em `%LOCALAPPDATA%\<App>\NeoSecure\`.

## Acesso
- Via **`NeoUI.Hardware`**: `Hardware.SecureStorage.*`
- Ou direto via **`NeoUI.SecureStorage`**: `SecureStorage.*`

## API Fluente
```pascal
Uses NeoUI.Hardware; // ou NeoUI.SecureStorage

// Namespace padrão ('default'):
Hardware.SecureStorage
   .SetString('jwt_token', LToken)
   .SetInteger('user_id', LUserId)
   .SetBoolean('biometrics_enabled', True);

LToken  := Hardware.SecureStorage.GetString('jwt_token', '');
LUserId := Hardware.SecureStorage.GetInteger('user_id', 0);
LBio    := Hardware.SecureStorage.GetBoolean('biometrics_enabled', False);

// Bytes crus:
Hardware.SecureStorage.SetBytes('enc_key', LKeyBytes);
LKeyBytes := Hardware.SecureStorage.GetBytes('enc_key');

// Namespaces isolados (ideal para limpar só a sessão no logout):
Hardware.SecureStorage.Namespace('auth')
   .SetString('jwt', LToken)
   .SetString('refresh', LRefresh);

LRefresh := Hardware.SecureStorage.Namespace('auth').GetString('refresh', '');

// Verificação e limpeza:
If Hardware.SecureStorage.Contains('jwt_token') Then
   Hardware.SecureStorage.Remove('jwt_token');

Hardware.SecureStorage.Namespace('auth').Clear; // limpa só 'auth'
Hardware.SecureStorage.Clear;                   // limpa 'default'
```
