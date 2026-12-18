# Manual de Utilização — `NeoUI.SecureStorage` (`Hardware.SecureStorage`)

> **Cofre chave-valor criptografado pelo próprio sistema operacional (AndroidKeyStore, iOS Keychain e Windows DPAPI) — sem dependências externas**

---

## 1. Visão Geral

O **`NeoUI.SecureStorage`** armazena dados sensíveis — como tokens JWT, *refresh tokens*, credenciais de API, chaves locais ou identificadores de sessão — delegando a proteção da chave criptográfica diretamente ao sistema operacional e ao hardware do dispositivo.

### Como funciona em cada plataforma

| Plataforma | Mecanismo nativo | Isolamento |
| :--- | :--- | :--- |
| **Android** | **`AndroidKeyStore` (AES-256-GCM)** + `SharedPreferences` (`MODE_PRIVATE`) | 100% restrito ao **PackageName / UID** do app (chave isolada no *TEE / StrongBox*; nenhum outro app consegue ler). |
| **iOS** | **Keychain Services** (`kSecClassGenericPassword`, `AfterFirstUnlockThisDeviceOnly`) | 100% restrito ao **`<TeamID>.<BundleID>`** do app (protegido pelo *Secure Enclave*; não migra em backup para outro aparelho). |
| **Windows** | **DPAPI** (`CryptProtectData` / `CryptUnprotectData` em `crypt32.dll`) | Protegido pelas credenciais do usuário logado na máquina + entropia por aplicativo/namespace em `%LOCALAPPDATA%\<App>\NeoSecure\`. |

> Não exige permissões extras no `AndroidManifest.template.xml` nem frameworks adicionais no iOS/Windows.

---

## 2. Como Acessar

Você pode usar pela fachada **`Hardware.SecureStorage`** (`uses NeoUI.Hardware`) ou diretamente pela fachada **`SecureStorage`** (`uses NeoUI.SecureStorage`):

```pascal
Uses
   NeoUI.Hardware; // ou NeoUI.SecureStorage

Hardware.SecureStorage.SetString('jwt_token', LToken);
// equivalente a:
SecureStorage.SetString('jwt_token', LToken);
```

---

## 3. Referência da API Fluente

### Operações no namespace padrão (`'default'`)

| Método | Retorno | Descrição |
| :--- | :--- | :--- |
| `.SetString(aKey, aValue)` | `TNeoSecureStorage` | Criptografa e grava uma string UTF-8. Encadeável. |
| `.GetString(aKey, aDefault = '')` | `String` | Lê e descriptografa a string, ou retorna `aDefault` se não existir. |
| `.SetInteger(aKey, aValue)` | `TNeoSecureStorage` | Grava um inteiro criptografado. Encadeável. |
| `.GetInteger(aKey, aDefault = 0)` | `Integer` | Lê o inteiro, ou retorna `aDefault`. |
| `.SetBoolean(aKey, aValue)` | `TNeoSecureStorage` | Grava um booleano criptografado. Encadeável. |
| `.GetBoolean(aKey, aDefault = False)` | `Boolean` | Lê o booleano, ou retorna `aDefault`. |
| `.SetBytes(aKey, aValue)` | `TNeoSecureStorage` | Criptografa e grava um array `TBytes`. Encadeável. |
| `.GetBytes(aKey)` | `TBytes` | Lê o `TBytes` descriptografado (ou array vazio se não existir). |
| `.Contains(aKey)` | `Boolean` | Retorna `True` se a chave existir no cofre. |
| `.Remove(aKey)` | `Boolean` | Remove a chave específica. |
| `.Clear` | `Boolean` | Remove todas as chaves do namespace. |

### Namespaces isolados (`.Namespace('nome')`)

Use `.Namespace(...)` para separar grupos de dados (por exemplo, `'auth'` para sessão do usuário e `'prefs'` para configurações protegidas). Chamar `.Clear` em um namespace apaga **apenas** aquele grupo:

```pascal
// Salvar sessão isolada no namespace 'auth':
Hardware.SecureStorage.Namespace('auth')
   .SetString('jwt', LToken)
   .SetString('refresh', LRefresh)
   .SetString('email', LEmail);

// Ler sessão ao abrir o app:
LToken := Hardware.SecureStorage.Namespace('auth').GetString('jwt', '');

// Logout limpo — apaga só 'auth', mantendo outros namespaces intactos:
Hardware.SecureStorage.Namespace('auth').Clear;
```

---

## 4. Boas Práticas

1. **Guarde apenas dados sensíveis e compactos:** tokens, chaves, segredos de sessão e flags críticas. Para grandes volumes de dados (listas, catálogos, cache de imagens), continue usando SQLite ou arquivos locais.
2. **Use `.Namespace('auth')` para sessão:** facilita o logout com uma única linha (`.Clear`) sem risco de apagar outras chaves protegidas.
3. **Thread-safe:** todos os providers utilizam `TCriticalSection` interno — pode ler/gravar com segurança tanto na main thread quanto em threads de rede (`TNeoThreads`).
4. **Reinstalação no iOS:** lembre que no iOS o Keychain pode persistir entre desinstalação e reinstalação do app. Se quiser forçar sessão limpa na primeira execução após instalar, combine com uma flag de "primeiro boot" no arquivo local do app e chame `Hardware.SecureStorage.Namespace('auth').Clear` na primeira inicialização.
