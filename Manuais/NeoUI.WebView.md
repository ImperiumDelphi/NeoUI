# NeoUI.WebView — WebView Nativo Multiplataforma Fluente

O `TNeoWebView` (`Widget.WebView`) incorpora o motor de navegador **nativo do sistema operacional** diretamente na árvore de widgets fluentes do NeoUI — sem depender de `FMX.TWebBrowser`.

## Motores Nativos por Plataforma

| Plataforma | Unit do Provedor | Motor Nativo | Composição com Skia |
|---|---|---|---|
| **Windows** | `NeoUI.WebView.Windows` | Microsoft Edge WebView2 (`Winapi.WebView2` / `ICoreWebView2`) | **Airspace Freeze-Snapshot** automático (captura PNG em `ISkImage` e oculta o `HWND` quando um PopUp/Dialog/Frame abre por cima via `FRAME_ACTIVATED`). |
| **Android** | `NeoUI.WebView.Android` | `android.webkit.WebView` (JNI direto) | `TNeoNativeLayerManager` (`UsesNativeHole = True` com `NeoPunchNativeHole`). |
| **iOS** | `NeoUI.WebView.iOS` | `WKWebView` (`iOSapi.WebKit`) | `TNeoNativeLayerManager` (`UsesNativeHole = True` com `NeoPunchNativeHole`). |
| **macOS** | `NeoUI.WebView.macOS` | `WKWebView` (`Macapi.WebKit`) | Subview AppKit com sistema de coordenadas invertido automaticamente. |
| **Headless / Testes** | `NeoUI.WebView.Fake` | Provedor simulado em memória | Registro com prioridade `-100` (fallback) ou `RegisterNeoWebViewProvider(TNeoWebViewFakeProvider, 999)` em testes unitários. |

> **Nota Windows:** `NeoUI.WebView.Windows` carrega `WebView2Loader.dll` dinamicamente (`LoadLibrary`) — o aplicativo nunca falha ao iniciar caso a DLL não esteja presente.

---

## Uso Básico Fluente

```pascal
Uses
   NeoUI.Widget,
   NeoUI.WebView,
   NeoUI.Dialogs;

Var
   LWeb : TNeoWebView;
Begin
LWeb := Widget.WebView('MeuNavegador')
   .ShowProgressBar(True)
   .ColorScheme.Auto
   .Settings
      .JavaScript(True)
      .DomStorage(True)
      .DevTools(True)
      .NativeDialogs(True)
      .Done
   .OnTitleChanged(Procedure(Const aTitle : String)
      Begin
      // Atualiza cabeçalho
      End)
   .OnJsMessage(Procedure(Const aChannel, aPayload : String)
      Begin
      Dialogs.ShowMessage
         .Title('Mensagem JS')
         .Text(aChannel + ': ' + aPayload)
         .Show;
      End)
   .Url('https://example.com')
   .Align.Client;
End;
```

---

## Mini-DSLs Fluentes (Regra 13)

Nunca é necessário importar enumerados para configurar modos do `TNeoWebView`:

- **`.Settings ... .Done`**:
  - `.JavaScript(Boolean)` (default `True`)
  - `.DomStorage(Boolean)` (default `True`)
  - `.MediaAutoplay(Boolean)` (default `False`)
  - `.ZoomControls(Boolean)` (default `True`)
  - `.Zoom(Single)` (`0.25` .. `5.0`)
  - `.UserAgent(String)`
  - `.TransparentBackground(Boolean)`
  - `.PrivateMode(Boolean)` (perfil isolado / InPrivate)
  - `.DevTools(Boolean)`
  - `.ScrollEnabled(Boolean)` / `.BounceEnabled(Boolean)`
  - `.NativeDialogs(Boolean)` (default `True` — intercepta `alert`, `confirm` e `prompt` com diálogos nativos do NeoUI respeitando tema Light/Dark)
- **`.Cache`**: `.Default` | `.NoCache` | `.CacheOnly` | `.CacheElseNetwork`
- **`.ColorScheme`**: `.Auto` (segue `NeoTheme.Mode` Light/Dark automaticamente) | `.Light` | `.Dark`
- **`.Role`**: `.Main` | `.Primary` | `.Secondary` | `.Accent`

---

## Navegação, Segurança e Histórico

```pascal
LWeb.LoadUrl('https://minha-api.com/painel');
LWeb.LoadHtml('<html><body><h1>Olá NeoUI</h1></body></html>', 'https://neoui.local/');
LWeb.LoadFile('C:\Docs\manual.html');
LWeb.GoBack;
LWeb.GoForward;
LWeb.Reload;
LWeb.Stop;

// Integração com botão Voltar do Android / Frame:
If LWeb.TryHandleBack Then
   Exit;

// Políticas de segurança:
LWeb.AllowedDomains(['meudominio.com', 'auth.parceiro.com']);
LWeb.BlockedSchemes(['tel', 'sms', 'javascript']);
```

---

## Bridge Bidirecional JavaScript ↔ Delphi

O `TNeoWebView` injeta automaticamente o shim universal `window.NeoUI.postMessage(channel, payload)` em todas as plataformas:

**No JavaScript da página:**
```javascript
window.NeoUI.postMessage('checkout', JSON.stringify({ pedidoId: 42 }));
```

**No Delphi:**
```pascal
LWeb.OnJsMessage(Procedure(Const aChannel, aPayload : String)
   Begin
   // Recebe aChannel = 'checkout', aPayload = '{"pedidoId":42}'
   End);

// Executar JavaScript e ler retorno:
LWeb.EvalJS('document.title', Procedure(aResult : String)
   Begin
   // aResult contém o valor desserializado
   End);

// Injetar script executado em todo carregamento de documento:
LWeb.InjectScriptOnStart('window.__appVersion = "2.0";');
```

---

## Cookies, Cache, Captura e PDF

```pascal
LWeb.SetCookie('https://meudominio.com/', LCookie);
LWeb.GetCookies('https://meudominio.com/', Procedure(aCookies : TNeoWebCookies) Begin ... End);
LWeb.ClearCookies;
LWeb.ClearCache;
LWeb.ClearStorage;

LWeb.CaptureScreenshot(Procedure(aImage : ISkImage) Begin ... End);
LWeb.PrintToPdf('C:\Temp\relatorio.pdf', Procedure(aOk : Boolean) Begin ... End);
LWeb.OpenDevTools;
```

---

## Eventos Disponíveis

| Evento | Assinatura |
|---|---|
| `.OnNavigationStart` | `Procedure(Const aReq : TNeoWebNavRequest; Var aAction : TNeoWebNavAction)` |
| `.OnLoadStart` / `.OnLoadFinish` | `Procedure(Const aUrl : String)` |
| `.OnProgress` | `Procedure(Const aProgress : Single)` (`0.0` .. `1.0`) |
| `.OnTitleChanged` | `Procedure(Const aTitle : String)` |
| `.OnUrlChanged` | `Procedure(Const aUrl : String)` |
| `.OnNewWindow` | `Procedure(Const aUrl : String)` |
| `.OnJsMessage` | `Procedure(Const aChannel, aPayload : String)` |
| `.OnLoadError` | `Procedure(Const aError : TNeoWebErrorInfo)` |
| `.OnDownload` | `Procedure(Const aInfo : TNeoWebDownloadInfo)` |
| `.OnConsoleMessage` | `Procedure(Const aLevel : TNeoWebConsoleLevel; Const aMessage, aSource : String; Const aLine : Integer)` |
| `.OnPermission` | `Procedure(Const aKind : TNeoWebPermissionKind; Const aOrigin : String; Var aAllow : Boolean)` |
| `.OnSslError` | `Procedure(Const aUrl, aReason : String; Var aProceed : Boolean)` |
| `.OnJsDialog` | `Procedure(Const aKind : TNeoWebDialogKind; Const aMessage, aDefaultPrompt : String; Const aRespond : TProc<Boolean, String>)` |
| `.OnFileChooser` | `Procedure(Const aAcceptTypes : TArray<String>; Const aMultiple : Boolean; Const aRespond : TProc<TArray<String>>)` |
