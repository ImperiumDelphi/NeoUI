# Autenticação Nativa (Google / Apple)

O NeoUI possui um módulo de abstração cross-platform (`NeoUI.Auth.pas`) que envelopa o Google Sign-In no Android e a autenticação com a Apple no iOS. Isso permite fazer login com um toque, usando a conta principal do aparelho, sem precisar abrir WebView ou pedir senhas.

> Fonte de verdade: `NeoUI.Auth.pas`. A interface `INeoNativeAuth` expõe `OnSuccess`, `OnError`, `OnPhotoLoaded`, `Login` e getters: `Token`, `Email`, `UserId`, `DisplayName`, `PhotoUrl`, `Photo`, `TokenExpirationDate`, `IsTokenExpired`.

## 1. Padrão de Uso (Fluent Factory)
Toda a complexidade de Intents, Callbacks de Activity e Delegações do iOS estão escondidas dentro da `TNeoAuthFactory`.

```pascal
uses NeoUI.Auth, NeoUI.CoreImage;

procedure FazerLoginNativo;
begin
  TNeoAuthFactory.CreateAuth
    .WithWebClientId('SEU_WEB_CLIENT_ID.apps.googleusercontent.com')
    .OnSuccess(
      procedure
      begin
        // Após o sucesso, leia os getters:
        // FAuth.Token / Email / UserId / DisplayName / PhotoUrl
        Dialogs.ShowMessage.Text('Bem-vindo, ' + FAuth.DisplayName).Show;
      end)
    .OnPhotoLoaded(
      procedure
      begin
        If Assigned(FAuth.Photo) Then
           ISImages.AddImage('UserImage', FAuth.Photo);
      end)
    .OnError(
      procedure(const aMessage: String)
      begin
        Dialogs.Error.Title('Falha no Login').Text(aMessage).Show;
      end)
    .Login; // Dispara a interface nativa do SO
end;
```

### DisplayName por plataforma
| Plataforma | Fonte |
|---|---|
| Android (Google) | `GoogleSignInAccount.getDisplayName` (+ fallback claim `name` no JWT) |
| iOS (Apple) | `fullName` (given + family; só no 1º login) + fallback JWT |
| Windows | `UserInformation.GetDisplayNameAsync` |

### Foto do usuário (`UserImage`)
- Com URL/foto nativa: download → `DoPhotoLoaded` → registra `NeoImages.AddImage('UserImage', ...)`.
- Sem foto (Windows, Google/Apple sem avatar, ou falha no download): gera avatar circular com as **2 primeiras iniciais** do `DisplayName` (ou do e-mail) via `TNeoImages.MakeInitialsAvatar` e registra no mesmo nome `UserImage`.
- O app usa `.ImageName('UserImage')` / `NeoImages` como se fosse a foto real.

## 2. Configurações Necessárias por Plataforma
Embora o código Delphi seja único, cada SO exige configurações nos arquivos do projeto.

- **Android:** Exige o arquivo `google-services.json` incluído no Deployment do projeto e a configuração do ClientID na API do Google Cloud.
- **iOS:** Exige que a Capability "Sign In with Apple" esteja habilitada no painel de desenvolvedor da Apple e no Entitlements do App.
