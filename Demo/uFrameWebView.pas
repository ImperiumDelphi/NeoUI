Unit uFrameWebView;

{ Sub-frame do WebView Nativo Multiplataforma com barra de navegação,
  HTML interativo de boas-vindas, Bridge JS <-> Delphi e diálogos nativos NeoUI. }

Interface

Uses
   NeoUI.FrameBase;

Type
   TFrameWebView = Class(TNeoFrameBase)
   Private
      Procedure NavigateToEditUrl;
      Procedure LoadWelcomeHtml;
      Procedure RunJsPing;
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   System.SysUtils,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Layouts,
   NeoUI.Buttons,
   NeoUI.Widget,
   NeoUI.Dialogs,
   NeoUI.FrameManager;

Const
   CWelcomeHtml =
      '<!DOCTYPE html>' +
      '<html lang="pt-BR"><head><meta charset="utf-8">' +
      '<meta name="viewport" content="width=device-width,initial-scale=1">' +
      '<title>NeoUI WebView</title>' +
      '<style>' +
      ':root { color-scheme: light dark; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }' +
      'body { margin: 0; padding: 24px; background: #f8fafc; color: #0f172a; }' +
      '@media (prefers-color-scheme: dark) { body { background: #0f172a; color: #f1f5f9; } .card { background: #1e293b; border-color: #334155; } }' +
      '.card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 14px; padding: 20px; max-width: 640px; margin: 0 auto; }' +
      'h1 { margin: 0 0 8px 0; font-size: 20px; }' +
      'p { margin: 0 0 16px 0; opacity: 0.85; line-height: 1.5; }' +
      '.row { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 12px; }' +
      'button { padding: 10px 14px; border: 0; border-radius: 8px; background: #1e3a5f; color: #fff; font-weight: 600; cursor: pointer; }' +
      'button.sec { background: #475569; }' +
      '#log { font-family: monospace; font-size: 13px; padding: 10px; border-radius: 8px; background: rgba(100,116,139,0.15); min-height: 22px; }' +
      '</style></head><body>' +
      '<div class="card">' +
      '<h1>NeoUI WebView Nativo</h1>' +
      '<p>Motor nativo do SO (Edge WebView2 · Android WebView · WKWebView) integrado ao tema Light/Dark, Bridge JS↔Delphi e diálogos nativos NeoUI.</p>' +
      '<div class="row">' +
      '<button onclick="window.NeoUI.postMessage(''demo'', JSON.stringify({acao:''clique'', ts: Date.now()}))">Enviar para Delphi</button>' +
      '<button class="sec" onclick="alert(''Alert interceptado pelo NeoUI!'')">Testar alert()</button>' +
      '<button class="sec" onclick="document.getElementById(''log'').innerText = ''confirm: '' + confirm(''Confirmar ação?'')">Testar confirm()</button>' +
      '<button class="sec" onclick="document.getElementById(''log'').innerText = ''prompt: '' + prompt(''Seu nome:'', ''NeoUI'')">Testar prompt()</button>' +
      '</div>' +
      '<div id="log">Aguardando interação...</div>' +
      '</div>' +
      '<script>window.addEventListener(''NeoUI:message'', function(e){ document.getElementById(''log'').innerText = ''Recebido do Delphi ['' + e.detail.channel + '']: '' + e.detail.payload; });</script>' +
      '</body></html>';

Constructor TFrameWebView.Create;
Begin
Inherited Create;
UseTheme(True);
Role.Main;
Panel.Main;
TitleBar.Visible(False).Done;

Children([
   Widget.Layout.Simple
      .Role.Primary
      .Align.Top
      .Height(52)
      .Children([
         Widget.IconButton
            .Icon.Name('ArrowLeft').Size(0.55).Done
            .ClickClose('WebView')
            .Align.Left
            .Width(46)
            .Margins(6, 4, 2, 4),
         Widget.Text('WebTitleText')
            .Text.Font.Size(15).Weight.Bold.Done.Done
            .Caption('NeoUI WebView')
            .Align.Client
            .Margins(6, 14, 6, 8),
         Widget.TextButton
            .Caption('JS Ping')
            .OnClick(RunJsPing)
            .Role.Accent
            .Align.Right
            .Width(76)
            .Margins(4, 8, 6, 8),
         Widget.TextButton
            .Caption('HTML')
            .OnClick(LoadWelcomeHtml)
            .Role.Secondary
            .Align.Right
            .Width(64)
            .Margins(4, 8, 2, 8)
      ]),
   Widget.Layout.Simple
      .Role.Secondary
      .Align.Top
      .Height(48)
      .Children([
         Widget.IconButton
            .Icon.Name('ArrowLeft').Size(0.48).Done
            .OnClick(Procedure Begin Widget.WebView('DemoWebView').GoBack; End)
            .Align.Left
            .Width(38)
            .Margins(6, 4, 2, 4),
         Widget.IconButton
            .Icon.Name('ArrowRight').Size(0.48).Done
            .OnClick(Procedure Begin Widget.WebView('DemoWebView').GoForward; End)
            .Align.Left
            .Width(38)
            .Margins(2, 4, 2, 4),
         Widget.IconButton
            .Icon.Name('Refresh').Size(0.48).Done
            .OnClick(Procedure Begin Widget.WebView('DemoWebView').Reload; End)
            .Align.Left
            .Width(38)
            .Margins(2, 4, 4, 4),
         Widget.Edit('WebUrlEdit')
            .TextPrompt('Digite uma URL (ex: https://example.com)')
            .Text('https://example.com')
            .Prompt.Inner
            .Align.Client
            .Margins(2, 4, 4, 4),
         Widget.TextButton
            .Caption('Ir')
            .OnClick(NavigateToEditUrl)
            .Role.Accent
            .Align.Right
            .Width(52)
            .Margins(2, 6, 6, 6)
      ]),
   Widget.WebView('DemoWebView')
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
         If aTitle <> '' Then
            Widget.Text('WebTitleText').Caption(aTitle);
         End)
      .OnUrlChanged(Procedure(Const aUrl : String)
         Begin
         If (aUrl <> '') And (Not aUrl.StartsWith('about:')) Then
            Widget.Edit('WebUrlEdit').Text(aUrl);
         End)
      .OnJsMessage(Procedure(Const aChannel, aPayload : String)
         Begin
         Dialogs.ShowMessage
            .Title('Bridge JS → Delphi')
            .Text('Canal: ' + aChannel + sLineBreak + 'Payload: ' + aPayload)
            .Show;
         End)
      .Align.Client
]);

LoadWelcomeHtml;
End;

Procedure TFrameWebView.NavigateToEditUrl;
Var
   LUrl : String;
Begin
LUrl := Trim(Widget.Edit('WebUrlEdit').PropText);
If LUrl = '' Then
   Exit;
If (Not LUrl.StartsWith('http://', True)) And (Not LUrl.StartsWith('https://', True)) And
   (Not LUrl.StartsWith('file://', True)) Then
   LUrl := 'https://' + LUrl;
Widget.WebView('DemoWebView').LoadUrl(LUrl);
End;

Procedure TFrameWebView.LoadWelcomeHtml;
Begin
Widget.WebView('DemoWebView').LoadHtml(CWelcomeHtml, 'https://neoui.local/');
End;

Procedure TFrameWebView.RunJsPing;
Begin
Widget.WebView('DemoWebView').EvalJS(
   'window.dispatchEvent(new CustomEvent("NeoUI:message", {detail:{channel:"delphi", payload:"Pong do Delphi!"}})); "ok";');
End;

Initialization
TNeoFrameManager.Register('WebView', TFrameWebView);

End.
