# 28 — WebView Nativo Multiplataforma (`Widget.WebView`)

`TNeoWebView` (`NeoUI.WebView`, fábrica `Widget.WebView`) incorpora o navegador **nativo do SO** sem `FMX.TWebBrowser`:
- **Windows:** Edge WebView2 (`Winapi.WebView2`, carregamento dinâmico de `WebView2Loader.dll` + **Airspace Freeze-Snapshot** automático quando PopUps/Dialogs abrem por cima).
- **Android:** `android.webkit.WebView` via JNI + `TNeoNativeLayerManager` (`UsesNativeHole = True`).
- **iOS / macOS:** `WKWebView` nativo (`iOSapi.WebKit` / `Macapi.WebKit`).
- **Testes:** `TNeoWebViewFakeProvider` (`NeoUI.WebView.Fake`).

## Exemplo Canônico

```pascal
Uses
   NeoUI.Widget,
   NeoUI.WebView,
   NeoUI.Dialogs;

FWebView := Widget.WebView('MeuWebView')
   .ShowProgressBar(True)
   .ColorScheme.Auto
   .Settings
      .JavaScript(True)
      .DomStorage(True)
      .DevTools(True)
      .NativeDialogs(True)
      .Done
   .AllowedDomains(['meudominio.com'])
   .BlockedSchemes(['tel', 'javascript'])
   .OnTitleChanged(Procedure(Const aTitle : String) Begin ... End)
   .OnUrlChanged(Procedure(Const aUrl : String) Begin ... End)
   .OnJsMessage(Procedure(Const aChannel, aPayload : String)
      Begin
      Dialogs.ShowMessage.Title(aChannel).Text(aPayload).Show;
      End)
   .Url('https://meudominio.com')
   .Align.Client;
```

## API Rápida

- **Mini-DSLs:** `.Settings ... .Done` (`JavaScript`, `DomStorage`, `MediaAutoplay`, `ZoomControls`, `Zoom`, `UserAgent`, `TransparentBackground`, `PrivateMode`, `DevTools`, `ScrollEnabled`, `BounceEnabled`, `NativeDialogs`), `.Cache` (`.Default`/`.NoCache`/`.CacheOnly`/`.CacheElseNetwork`), `.ColorScheme` (`.Auto`/`.Light`/`.Dark`), `.Role`.
- **Navegação:** `.Url(...)`, `.LoadUrl(url, headers)`, `.LoadHtml(html, baseUrl)`, `.LoadFile(path)`, `.GoBack`, `.GoForward`, `.Reload`, `.Stop`, `.HandleBackNavigation(True)`, `.TryHandleBack`.
- **JS & Bridge:** `window.NeoUI.postMessage(channel, payload)` → `.OnJsMessage(channel, payload)`; `.EvalJS(script, callback)`; `.InjectScriptOnStart(script)`.
- **Cookies/Storage:** `.SetCookie`, `.GetCookies`, `.ClearCookies`, `.ClearCache`, `.ClearStorage`.
- **Captura/PDF/DevTools:** `.CaptureScreenshot(cb)`, `.PrintToPdf(path, cb)`, `.OpenDevTools`.
- **Diálogos JS:** Com `.NativeDialogs(True)` (padrão), `alert()`, `confirm()` e `prompt()` são renderizados usando `Dialogs.ShowMessage`, `Dialogs.Confirm` e `Dialogs.PopUp` respeitando Light/Dark.
- **Manual completo:** `C:\Delphi\NeoUI\Manuais\NeoUI.WebView.md`.
