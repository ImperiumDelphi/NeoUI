# Diálogos e Feedback

Em vez de `ShowMessage`/`TDialogService`, o NeoUI usa a **facade estática `Dialogs`** (`uses NeoUI.Dialogs`). Ela é a porta de entrada para Mensagens, PopUps, Toasts e diálogos prontos.

> Fonte de verdade: `NeoUI.Dialogs.pas`, `NeoUI.Dialogs.Message.pas`, `NeoUI.Dialogs.Speech.pas`, `NeoUI.Dialogs.PopUp.pas`, `NeoUI.Dialogs.Toast.pas`, `NeoUI.Dialogs.Default.pas` + uso real em `uMainFrame.pas`.

## A facade `Dialogs`
```pascal
Dialogs.Message     : TNeoDialogMessageBuilder;   // diálogo customizável
Dialogs.Message(nome): TNeoDialogMessageBuilder;
Dialogs.PopUp       : TNeoPopUpBuilder;           // painel modal (slide/fade/centro)
Dialogs.PopUp(nome) : TNeoPopUpBuilder;           // find-or-create por nome
Dialogs.Toast       : TNeoToast;                  // notificação flutuante
Dialogs.Gallery     : TNeoGalleryDialogBuilder;   // picker nativo de mídia
Dialogs.Speech      : TNeoDialogSpeechBuilder;    // ditado / STT com mic

// Diálogos prontos (atalhos):
Dialogs.ShowMessage : TNeoShowMessageBuilder;     // informação
Dialogs.Confirm     : TNeoConfirmMessageBuilder;  // confirmar/cancelar
Dialogs.Warning     : TNeoWarningMessageBuilder;
Dialogs.Success     : TNeoSuccessMessageBuilder;
Dialogs.Error       : TNeoErrorMessageBuilder;
```

## 1. Diálogos prontos (o caminho mais rápido)
Estes builders têm sempre `.Title(s)`, `.Text(s)` e `.Show`:

```pascal
uses NeoUI.Dialogs;

Dialogs.ShowMessage
   .Title('Aviso')
   .Text('Mídia salva com sucesso!')
   .TextButton('Ok')
   .Show;

Dialogs.Error
   .Title('Falha')
   .Text('Não foi possível conectar à internet.')
   .Show;

Dialogs.Confirm
   .Title('Atenção')
   .Text('Deseja realmente apagar esta auditoria?')
   .OkButton('Apagar')
   .CancelButton('Cancelar')
   .OnOk(
      procedure(Sender: TObject)
      begin
         // apagar...
      end)
   .OnCancel(
      procedure(Sender: TObject)
      begin
         // nada
      end)
   .Show;
```

## 2. Diálogo customizável (`Dialogs.Message`)
Para controle total. **Atenção:** `Icon`, `Title` e `Message` são **builders** (não recebem string direto) — encadeie e feche com `.Done`. Botões são adicionados com `AddButton` (builder).

```pascal
Dialogs.Message('dlgApagar')
   .Icon.Name('warning').Color($FFFFA000).Done
   .Title.Text('Atenção').Bold.Done
   .Message.Text('Deseja realmente apagar esta auditoria?').Done
   .AddButton
      .Caption('Cancelar')
      .CloseDialogOnClick(True)
      .Done
   .AddButton
      .Caption('Apagar')
      .Bg($FFD32F2F)
      .OnClick(
         procedure(Sender: TObject)
         begin
            // lógica de apagar
         end)
      .CloseDialogOnClick(True)
      .Done
   .Show;
```

Outros recursos do `TNeoDialogMessageBuilder`: `.Cancelable(bool)`, `.Persistent(bool)`, `.FreeOnHide(bool)`, `.Background...`, `.Wait` (spinner), `.WavyProgress` (barra ondulada), `.Edit` (campo de input no diálogo), `.Hide`.

> ❗ Não existe `TNeoMessage.Create(...).Title('x')`. Use `Dialogs.Message` e os builders `Title.Text(...).Done` / `Message.Text(...).Done` / `AddButton.Caption(...).Done`.

O cartão, o ícone, o título, a mensagem e os botões desse diálogo **ignoram o tema** (`Theme.Ignore` / `UseTheme(False)`). Cor, tamanho e fundo ficam os definidos no diálogo. O texto não recebe fundo nem sombra do tema. A sombra do cartão branco é a do próprio diálogo.

## 3. PopUp (`Dialogs.PopUp`)
`Dialogs.PopUp` e `Dialogs.PopUp('Nome')` retornam **`TNeoPopUpBuilder` (`Record`)**, padronizando a API fluente do popup com o restante do NeoUI. Configura-se a entrada por `.Presentation...Done`, adiciona-se conteúdo diretamente por **`.Child(...)` / `.Children([...])`**, e exibe-se com `.Show` (ou `.ShowAt(x,y)` para posição contextual). Esconde com `.Hide`.

- `.Child(widget)` e `.Children([w1, w2, ...])` no `TNeoPopUpBuilder` roteiam automaticamente para o painel interno (`FPanel`) e mantêm o encadeamento no builder. *(Não existe mais `.Content` / `.Contents` na API pública.)*
- **Filosofia `FreeOnHide(True)` (padrão):** como os componentes do NeoUI herdam de `TObject` e são extremamente leves, reconstrua o popup a cada abertura e deixe-o ser liberado ao fechar — sem guardar flags `FPopupBuilt` nem gerenciar destruição manual.
- **Composição direta no cabeçalho:** evite criar `Widget.Layout.Simple` apenas para agrupar título + botão `X` — adicione o `IconButton` diretamente como `.Child(...)` do `Widget.Text`.

Métodos de `.Presentation`: `Fade` (centro + fade do painel e dos filhos, inclusive Edit), `Context` (idem, menus contextuais/ShowAt), `SlideTop`, `SlideBottom`, `SlideLeft`, `SlideRight`, `Center`, `Sticky`, `Width(n)`, `ScreenMargins(n)`, `StartPos(x,y)`, `CornerRadius(...)`, `AppBar(bool)`, `BgColor(c)` (fundo do **painel**, permanece no builder), `DimmerColor(c, opacity)`, `DimmerFade(bool)`, `.Done`.

> ❗ Não use `.Background` no PopUp/painel dentro de `.Presentation` — use `.BgColor($FFF0FFFF)`.

Sem `.BgColor`, o painel interno usa o slot do popup (`.Role` + `.Panel`): fundo, borda e sombra desse slot. Cada `.Show` relê esse slot. `.DimmerColor(cor, opacidade)` pinta o frame do popup (o dimmer), não o painel.

### Exemplo — centro com fade
```pascal
Dialogs.PopUp('MapHitPopUp')
   .Presentation
      .Fade
      .DimmerFade
      .BgColor($FFF0FFFF)
      .Width(360)
      .AppBar(False)
      .CornerRadius(24)
      .Done
   .Children([ ... ])
   .Show;
```

### Exemplo real (menu lateral)
```pascal
Dialogs.PopUp('MapPopUp')
   .Presentation
      .SlideLeft
      .Sticky
      .Width(230)
      .AppBar(False)
      .CornerRadius(0, 24, 24, 0)
      .ScreenMargins(24)
      .StartPos(0, 72)
      .Done
   .Children([
      Widget.IconTextButton
         .Icon.Name('video').Color(TAlphaColors.Gray).Size(0.80).Done
         .Text.Font.Weight.Medium.Done.Done
         .Caption('Gravar vídeo')
         .Background.Color(TAlphaColors.White).CornerRadius(6).Done
         .Align.Top
         .Margins(24, 8, 8, 0)
   ])
   .Show;

// Para fechar (de qualquer lugar, pelo nome):
Dialogs.PopUp('MapPopUp').Hide;
```

### Exemplo real (folha inferior — bottom sheet)
```pascal
Dialogs.PopUp('Coord')
   .Margins(32)
   .Presentation.SlideBottom.Sticky.CornerRadius(24, 24, 0, 0).Done
   .Child(Widget.Text.Caption('Graus decimais').Text.Align.HorizontalCenter.Done
            .OnClick(procedure begin DefinirFormato(1); end).Margins(8, 16, 8, 0))
   .Child(Widget.Text.Caption('Graus, Minutos e Segundos').Text.Align.HorizontalCenter.Done
            .OnClick(procedure begin DefinirFormato(2); end).Margins(8, 8, 8, 16))
   .Show;
```

### Hint ancorado (`Widget.Hint`)

Balão posicionado relativo a um controle alvo (não é Dialogs — é widget). Fonte: `NeoUI.Hint.pas`. Enums em `NeoUI.Interfaces`: `TNeoHintPosition` / `TNeoHintAlignment` / `TNeoHintState`.

```pascal
Widget.Hint
   .Top            // ou Bottom / Left / Right
   .Center         // alinhamento: Leading / Center / Trailing (aliases Show*)
   .Offset(6)
   .ShowArrow(True)
   .Show(Widget.IconButton('BtnHelp'));  // ou .Show('BtnHelp')

Widget.Hint('SpeedHint').Hide;
Widget.Hint('SpeedHint').Toggle;
```

No primeiro `.Show`, se estiver sem parent, anexa-se ao form (`AppScene`). Conteúdo = filhos do Hint (ex. `Widget.Text` / layout).  
`AutoDismiss` existe na API mas ainda **não** fecha sozinho ao toque fora — use `.Hide` / `.Toggle`.

## 4. Toasts (`Dialogs.Toast`)
O Toast exibe um **widget** flutuante (não uma string). Monte o conteúdo, passe em `.Dialog(...)` e chame `.Show`.

```pascal
Dialogs.Toast
   .Dialog(
      Widget.Layout.Simple
         .Background.Color($EE323232).CornerRadius(12).Done
         .Height(48)
         .Child(
            Widget.Text.Caption('Mídia salva com sucesso!')
               .Text.Font.Color(TAlphaColors.White).Done.Align.HorizontalCenter.Align.VerticalCenter.Done
               .Margins(16, 0, 16, 0)))
   .Show;
```

Configuração global (duração/posição) — `TNeoToastPosition = (Top, Bottom)`:
```pascal
uses NeoUI.Dialogs.Toast;
TNeoToast.Config.Duration(2.5).Top.Done; // padrão: 3.0s, Bottom
```

> ❗ Não existe `TNeoToast.Show('texto', TToastDuration.Short)`. O Toast sempre recebe um widget via `.Dialog(...)`.

## 5. Galeria nativa (`Dialogs.Gallery`)
Abre o picker do SO (Android `GET_CONTENT` / Photo Picker, iOS `PHPicker`, Windows `TOpenDialog`). **Não** entra na stack de frames. O resultado é sempre `TArray<String>` com **caminhos locais** (URIs são copiadas para cache temp do NeoUI).

```pascal
uses NeoUI.Dialogs;

Dialogs.Gallery
   .Images
   .MultiSelect(True)      // default False = uma imagem
   .MaxCount(20)           // só aplica com MultiSelect
   .OnResult(
      procedure(const aPaths: TArray<String>)
      begin
         // aPaths = arquivos locais legíveis
      end)
   .OnCancel(
      procedure
      begin
         // usuário cancelou
      end)
   .Show;
```

- Uma sessão ativa por vez (segundo `.Show` é ignorado enquanto busy).
- Callbacks na main thread.
- Units: `NeoUI.Dialogs.Gallery`, `NeoUI.Gallery` (+ `.Android` / `.iOS` / `.Windows`).

## 6. Indicadores de progresso embutidos (Widgets)
Para mostrar progresso *dentro* do layout (não como overlay):

### Loading circular
```pascal
Widget.LoadingIndicator('LoadingCards')
   .Align.Center
   .IndicatorColor(TAlphaColors.Teal)   // ❗ IndicatorColor, não Color
   .Size(40, 40)
   .Start;
```

### Barra de progresso ondulada (Skia)
```pascal
Widget.WavyProgressIndicator('Progresso')
   .Style.Circular                        // ou .Style.Linear; devolve o widget, sem Done
   .Align.Top
   .Height(20)
   .Colors(TAlphaColors.Red, $33FF0000)  // ❗ Colors(wave, track)
   .Progress(0.75)                        // 75%
   .Start;
```

`WavyTracker` escolhe o polegar com `.ThumbStyle.Circle`, `.ThumbStyle.Diamond` ou `.ThumbStyle.Barb`, e a amplitude com `.AmplitudeStyle.Fixed` ou `.AmplitudeStyle.Incremental`. Os dois devolvem o tracker, sem `Done`.

### Indicador de passos (onboarding)
```pascal
Widget.StepIndicator('Passos')
   .Align.Bottom
   .AddStep('Início')      // ❗ um AddStep por passo
   .AddStep('Dados')
   .AddStep('Concluir')
   .CurrentIndex(0)        // ❗ CurrentIndex (não CurrentStep)
   .ActiveColor(TAlphaColors.White)
   .InactiveColor($64FFFFFF);
```

### Player de animação Wait (`Widget.Wait` → `TNeoWaitWidget`)
Animações SVG embutidas; **não** é Lottie/JSON. O tipo entra por `.WaitType` e devolve o widget, sem `Done`: `.CircleSpin`, `.ThreeDotsBounce`, `.WindowsRing`, `.Pulse`, `.Wave`, `.DualRing`, `.Clock`, `.Gear`, `.FadingGrid`, `.InfinityLoop`, `.Custom`. A tinta sai de `Waits.PrimaryColor` do papel do widget. `.WaitColor` trava essa cor. O fundo do widget continua transparente.
```pascal
Widget.Wait('Sincronia')
   .WaitType.Gear
   .Align.Center
   .Size(150, 150)
   .WaitColor(TAlphaColors.Teal)
   .Start;
```

> ❗ Não existe `TNeoWait.Show/Hide` global. Para bloquear a tela com spinner, use `Dialogs.Message.Wait...Show` (overlay modal) ou um `Widget.Wait` dentro de um overlay.

## 7. Reconhecimento de voz (`Dialogs.Speech`)

Overlay com fundo `$01FFFFFF` (quase transparente) + card central (`TNeoWidget`) com mic circular, ondas (`Widget.Wait` / Wave) enquanto escuta, e preview do texto reconhecido.

Usa `Hardware.SpeechRecognizer` por baixo (STT headless). Toque no microfone liga/desliga; toque fora fecha se `Cancelable`.

```pascal
uses NeoUI.Dialogs;

Dialogs.Speech
   .Title('Fale agora')
   .Language('pt-BR')
   .Continuous(False)
   .ShowPreview(True)
   .ShowWave(True)
   .Cancelable(True)
   .CloseOnFinal(False)
   .AutoListen(False)          // True = inicia ao abrir
   .Background.Color($FFFFFFFF).CornerRadius(24).Done
   .Border.Width(1).Color($FFE0E0E0).Done
   .Mic
      .Size(80)
      .IconName('microphone')
      .IconColor($FFFFFFFF)
      .Background($FFE65100)
      .Done
   .Wait.Wave.WaitColor($FFE65100).Done
   .Preview.Text.Font.Size(14).Done.Done.Done
   .OnPartial(procedure(const aText: string) begin end)
   .OnFinal(procedure(const aText: string) begin end)
   .OnError(procedure(const aMsg: string) begin end)
   .OnTranscription(procedure(const aText: string; aIsFinal: Boolean) begin end)
   .Show;
```

`Dialogs.Speech('nome')` faz find-or-create. iOS: entitlement Speech + `NSSpeechRecognitionUsageDescription` / `NSMicrophoneUsageDescription`. Android: `RECORD_AUDIO`.
