---
name: neoui-expert
description: Especialista no framework NeoUI. Utilize esta habilidade para obter documentação detalhada, referências de classes e padrões de arquitetura (como Fluent Interfaces e Roteamento) obrigatórios no projeto.
---

# 🧠 NeoUI Expert Skill

Você está desenvolvendo um aplicativo baseado no framework **NeoUI**.
O NeoUI possui uma arquitetura altamente customizada, focada em produtividade através de **Fluent Interfaces** e forte desacoplamento com **Event-based Routing** (PubSub).

## ⚠️ Regras de Ouro e Anti-Patterns (LEIA COM ATENÇÃO)
Para garantir que o código gerado seja 100% no padrão NeoUI, **Siga rigorosamente estas regras:**

1. **NUNCA utilize componentes FMX nativos** (como `TButton`, `TLabel`, `TEdit`, `TForm`).
   - *Padrão NeoUI:* Sempre use `Widget.TextButton`, `Widget.Text`, `Widget.Edit`, e herde de `TNeoFrameBase`.

2. **NUNCA instancie componentes com `.Create` ou variáveis locais** (`var LBtn: TNeoTextButton;`).
   - *Padrão NeoUI:* Use SEMPRE a fábrica estática `Widget.*`. Prefira a sobrecarga **anônima** (`Widget.TextButton`) e só passe nome quando precisar referenciar depois.

2.1. **Nomes de controles visuais: só quando forem referenciados depois.**
   - No NeoUI o nome **não é escopo do pai** (diferente de FMX/VCL): um controle nomeado entra no registro **global do App** e pode ser obtido de qualquer lugar via `Widget.X('nome')` / `FindControl`.
   - **Nomeie** apenas se houver necessidade real de lookup posterior (ex.: ícones da câmera em `uCamera` que rotacionam com a inclinação do aparelho — `Widget.IconButton('TakePhoto')`).
   - **Não nomeie** labels, botões, layouts e demais controles “só para organizar” — isso polui o namespace global e gera colisões/`find-or-create` acidental entre telas (caso real NeoRoute: vários frames com `.Name('BtnCancel')` — o segundo reutilizava o botão do primeiro).
   - **Eggs (cascas IDE):** nomes iguais podem coexistir em pais diferentes; referencie com notação pontuada `ClassePai.NomeFilho` (ex.: `Widget.Text('GerenciadorSNV.lblTitulo')`). Detalhes em `15_widget_catalog.md` e `18_ide_eggs.md`.

2.2. **Ao criar um FRAME, CARD ou WIDGET, PERGUNTE ao usuário a abordagem** (ou prefira a IDE quando houver `.fmx`/designer):
   - **Classes "Egg" da IDE** (`TNeoIDEFrame`, `TNeoIDELoginFrame`, `TNeoIDESplashFrame`, `TNeoIDENaviBarFrame`, `TNeoIDEDataCard`, `TNeoIDEWidget`) — design visual no Object Inspector; a UI é montada no evento `OnCreate(aFrame/aWidget/aCard)`. **OU**
   - **Herança direta** das classes base (`TNeoFrameBase`, `TNeoDataCard`, `TNeoWidget`) — 100% código, UI no `Create`.
   - Ambas usam a MESMA API NeoUI por baixo. Detalhes em `references/18_ide_eggs.md`.

3. **NUNCA construa layouts chamando `.Parent(...)` repetidamente.**
   - *Padrão NeoUI:* Use árvores declarativas com arrays: `Widget.Layout.Simple.Children([ Widget.Text, Widget.Image ]);` — nomeie o layout só se for referenciá-lo depois.

3.1. **Todo widget é container — não invente `Layout.Simple` só para agrupar label + controle.**
   - Qualquer `Widget.Text`, botão, painel, etc. aceita `.Child` / `.Children` com alinhamento próprio.
   - Para “texto à esquerda + controle à direita na mesma linha”, o **próprio Text** é o container; o seletor/controle vai como filho `.Align.Right` (ou `Left`).
   - Use `Widget.Layout.*` quando o container precisar de comportamento de layout (scroll, stack, grid, flex), **não** como wrapper vazio de 2 controles.
   - ✅ `Widget.Text.Caption('Cor').Align.Top.Child(Widget.ColorBox.Align.Right...)`
   - ❌ `Widget.Layout.Simple.Children([ Widget.Text, Widget.ColorBox ])` só para alinhar os dois.

3.2. **Ícone/controle “fora” do texto, mas filho do Text (margem negativa).**
   - Quando o filho precisa ficar **do mesmo lado** do texto (ex.: ícone à esquerda do caption), use margem positiva no Text e margem **negativa** igual no filho.
   - O filho continua dentro da árvore do Text (mesmo Align), mas visualmente fica fora da área do caption.
   - Ex.: texto com `.Margins(32, …)` (esquerda) + ícone `.Align.Left.Margins(-32, 0, 0, 0)` → ícone encaixa no “vão” da margem e parece externo ao texto.
   - Espelhe à direita: margem direita no Text + margem negativa direita no filho `.Align.Right`.

4. **SEMPRE declare as units corretas no `uses`.**
   - Para UI: `NeoUI.Widget`
   - Para popups/toasts: `NeoUI.Dialogs`
   - No `Dialogs.PopUp` (`TNeoPopUpBuilder`), o conteúdo entra diretamente com `.Child(...)` / `.Children([...])` (que roteiam automaticamente para o painel interno). Mantenha o padrão `FreeOnHide(True)` — os widgets do NeoUI herdam de `TObject` e são reconstruídos de forma instantânea a cada abertura.
   - Para GPS/Camera/sensores/Internet/TrustedTime/Power/Display/Thermal: `NeoUI.Hardware` (e `NeoUI.Interfaces`)
   - Para gráficos: `NeoUI.Charts`
   - Para roteamento/eventos: `NeoUI.PubSub` (ou `SubscribeMessage`/`PublishMessage` no próprio frame)
   - Para tema/cores: `NeoUI.Theme` (`NeoTheme`)
   - Para logs: `NeoUI.Logs` (`ISLog`)
   - Para timer de UI: `NeoUI.Timer` (`Timer.Create` — ver `20_timer.md`)
   - Para áudio procedural (MML / FM / PSG / sons de UI): `NeoUI.Sound` (`Sound.Play`, `Sound.FM`, `Sound.PSG`, `Sound.UI.*` — ver `21_sound.md`)
   - Para vibração e feedback tátil: `NeoUI.Haptics` ou `NeoUI.Hardware` (`Hardware.Haptics` / `Haptics` — ver `22_haptics.md`)
   - Para armazenamento seguro de tokens/credenciais: `NeoUI.SecureStorage` ou `NeoUI.Hardware` (`Hardware.SecureStorage` / `SecureStorage` — ver `23_secure_storage.md`)
   - Para tabelas corporativas Material 3 / TreeGrid / Cabeçalhos Dinâmicos: `NeoUI.Widget` (`Widget.DataTable`) e `NeoUI.DataTable.Types` (ver `24_datatable.md`)
   - Para múltiplas linguagens (i18n) e hot-reload de idiomas: `NeoUI.I18n` (`NeoLang`, `pt_br`, `pt_pt`, `en_`, `L(...)` — ver `27_i18n.md`)
   - Para navegador web nativo embarcado (Edge WebView2 / Android WebView / WKWebView): `NeoUI.Widget` (`Widget.WebView`) e `NeoUI.WebView` (ver `28_webview.md`)
   - Para gerador de relatórios vetoriais em PDF (Skia), Batch em streaming e Preview: `NeoUI.Report` (`Report.Create`, `Report.Batch`, `Report.Fonts`) e `Widget.ReportPreview` (ver `29_report.md`)
   - Para visualizar qualquer arquivo PDF externo (File/Stream/Bytes/Base64/URL): `NeoUI.Widget` (`Widget.PdfViewer`) e `NeoUI.PdfViewer` (ver `30_pdf_viewer.md`)

5. **Lembre-se do `.Done` nos sub-builders — e da ordem da cadeia.**
   - Builders aninhados (`.Text`, `.Font`, `.Background`, `.Icon`, `.Theme`, `.AddFieldText()`, `.Title`) retornam um sub-builder. Sempre encerre com `.Done` para voltar ao builder de cima. Ex.: `Widget.Text('lbl').Text.Font.Size(18).Weight.Bold.Done.Done.Caption('Olá');`.
   - **Ordem obrigatória em `Widget.Text`:** após `.Text....Done`, chame `.Caption(...)` (e `.AutoWidth` se precisar) **antes** de `.UseTheme(...)`. `UseTheme` devolve tipo base **sem** `Caption` → `E2003 Undeclared identifier: 'Caption'`.
   - ✅ `Widget.Text('x').Text.Font.Size(14).Weight.Bold.Done.Done.Caption('0 km/h').AutoWidth.UseTheme(False).Align.Top;`
   - ❌ `Widget.Text('x').Text.Font.Size(14).Weight.Bold.Done.Done.UseTheme(False).Caption('...');` — não compila.
   - **API do derivado ANTES do chrome ancestral:** `.Theme` / `.Background` / `.Border` / `.Name` devolvem o ancestral. Chame `OnSelectionChanged`, `OnChange`, `Placeholder`, etc. **antes** desses — senão `E2003` (ex.: ComboBox). Ver regra `neoui-fluent-name-order.mdc`.
   - **`TAlphaColor` / `TAlphaColors`:** inclua `System.UITypes` no `uses` (não vem só com `FMX.Types`).

6. **Feedback ao usuário é via `Dialogs`, não classes soltas.**
   - Use `Dialogs.ShowMessage.Text('...').Show;`, `Dialogs.Confirm`, `Dialogs.Error`, `Dialogs.Success`, etc. NÃO existem `TNeoToast.Show(string)`, `TNeoMessage.Create`, nem `TNeoWait.Hide`. Para espera, use `Widget.LoadingIndicator(...)` / `Widget.Wait`.

7. **Cores: o tema pinta o widget. Não grave hex para o texto aparecer.**
   - Fundo, borda, texto e ícone saem do papel do widget (`.Role.Primary`, `.Role.Main`, `.Role.Secondary`, `.Role.Accent`). A sombra é `.Theme.StateFloating` / `StateRaised` / `StatePressed` / `StateNone`, ou `.Theme.Custom.Elevation(n)`. O raio pode vir do papel em `AppTheme`. Trocar `AppTheme.Mode` atualiza claro/escuro no quadro seguinte. A cor definida no canal fica fixa. A árvore do inspetor está em `12_theme.md`.
   - `.Text.Font.Color` e `.Icon.Color` **travam** a cor: o modo deixa de atualizar aquele canal. Use só quando a cor é fixa de propósito.
   - Para ignorar o tema por completo: `.Theme.Ignore.Done`.

8. **Atualize a UI a partir de threads com `TThread.Synchronize`.**
   - Tarefas em `TNeoThreads` rodam em background; toda mutação de widget deve voltar à main thread.

## 🚀 Por onde começar
Antes de escrever qualquer código, leia **`references/00_quickstart.md`**: ele traz o fluxo de trabalho, o esqueleto canônico de uma tela (de `unit` a `end.`) e as regras que evitam erro de compilação. Para padrões de tela inteiros (abas, lista, dados em background, mapa, formulário), use **`references/17_recipes.md`**. Em dúvida sobre se um componente existe, consulte **`references/15_widget_catalog.md`** (lista oficial — se não está lá, não invente).

## 📚 Índice de Referência (Consulte antes de codificar)
Para aprender como instanciar os componentes ou entender o roteamento, leia os arquivos abaixo localizados no diretório `references/` desta skill:

- `00_quickstart.md`: **COMECE AQUI** — fluxo de trabalho, item **NeoUI Application** da galeria, esqueleto completo de tela e regras anti-erro (incl. quando nomear controles).
- `01_forms_and_routing.md`: Estrutura de Telas (MainForm, Splash, Login) e Roteamento (MessageBus).
- `02_standard_controls.md`: Componentes básicos visuais e interativos (Botões, Textos, Edits, WidgetShow). `SetFocus` tira o foco do Edit anterior. `FocusNext` / `FocusPrior` percorrem os `TNeoFocusedWidget` que aceitam foco, pela posição na tela. No Windows, Tab e Shift+Tab disparam essa navegação. `Widget.Text` tem `FontWeight(100–1000)` e `TextLength` (largura da linha, independente do `Width`). `WidgetShow.ProgressBar` mostra um segmento por widget. No resize, o widget visível mantém a fatia do `WidgetShow`. `.OnResize(TProc)` avisa mudança de tamanho. `.OnChild` / `.OnChildren` avisam inclusão de filho.
- `03_layout_and_navigation.md`: Organização visual e navegação (TitleBar, NaviBar, DataCards, Carousel).
- `04_dialogs_and_feedback.md`: Mensageria com o usuário (Toasts, Popups, Carregamento).
- `05_sensors_and_hardware.md`: Interação com Sensores (Câmera, GPS, Acelerômetro).
- `06_animations.md`: Motor de Animação VSync e Interpolações (TNeoAnimator).
- `07_threads.md`: Gerenciamento de Concorrência, Filas e Background Tasks (TNeoThreads).
- `08_datacards.md`: Listas e árvore (`TNeoDataCardList`, `Widget.DataCardHorizontalList` com `.Lines`, `Widget.DataCardTree`, `.TopMargin` / `.BottomMargin`).
- `09_charts.md`: Fábrica de Gráficos e Dashboards Vetoriais (Charts.xyz).
- `10_device_auth.md`: Autenticação Nativa (Google Sign-In / Apple Sign-In).
- `11_icons_and_svg.md`: Ícones Globais (ISIcons), SVGs Dinâmicos e Cores. `Widget.Svg.OnAnimationEnd` avisa o fim de cada ciclo (contador a partir de 0).
- `12_theme.md`: Tema no `AppTheme` do `TNeoMainForm` (quatro papéis `Main`/`Primary`/`Secondary`/`Accent`, claro e escuro), papel do widget (`.Role.Primary`) e motor Neumorphism (`NeoUI.Style.Neumorphism` com 6 paletas calibradas e widgets táteis).
- `13_maps.md`: Componente de Mapa (`Widget.Map`), marcadores, polylines, câmera e eventos.
- `14_advanced_motion.md`: Física de mola (Spring), tokens de movimento e morphing de formas.
- `15_widget_catalog.md`: Catálogo COMPLETO da fábrica `Widget` (lista oficial de todos os componentes).
- `16_logs.md`: Logging fluente (`ISLog` → arquivo / console / HTTP).
- `17_recipes.md`: Receitas/cookbook — padrões de tela inteiros (abas, lista, dados em background, mapa, formulário, PubSub).
- `18_ide_eggs.md`: Classes "Egg" da IDE (`TNeoIDEFrame`, `TNeoIDEDataCard`, `TNeoIDEWidget`...) — design visual no Delphi e quando preferir cada abordagem.
- `19_store_billing.md`: Billing nativo (Google Play / App Store) — consumíveis, assinaturas, factory `TNeoBillingFactory`.
- `20_timer.md`: Timer de UI (`Timer.Create`, `Delay` / `Interval`, `Start` / `Pause` / `Resume` / `Restart` / `Tick` / `Stop`).
- `21_sound.md`: Áudio procedural 100% Pascal (`NeoUI.Sound`: MML compatível com `PLAY` + FM, motores `Sound.FM` e `Sound.PSG`, canais ilimitados, estéreo por canal `.Left`/`.Right`/`.Both`/`.Pan`, `.Loop`/`.Tag`/`.FadeOut`/`.OnFinished`, `Sound.Instrument.*`, `Sound.Voice(...)` e `Sound.UI.*`).
- `22_haptics.md`: Vibração e feedback tátil (`Hardware.Haptics` / `Haptics`: presets `Tick`/`Click`/`Light`/`Medium`/`Heavy`/`Success`/`Warning`/`Error`, pulsos com `Intensity`/`Sharpness`/`Frequency`, `Pause`, `Ramp`, `Loop`, `RepeatCount` e `Stop`).
- `23_secure_storage.md`: Armazenamento seguro nativo (`Hardware.SecureStorage` / `SecureStorage`: AndroidKeyStore AES-256-GCM, iOS Keychain, Windows DPAPI, namespaces isolados, `SetString`/`GetString`/`SetInteger`/`SetBoolean`/`SetBytes`/`Contains`/`Remove`/`Clear`).
- `24_datatable.md`: Tabela Material 3 virtualizada em Skia (`Widget.DataTable`: Banded Headers 2 níveis, Pinned Left/Right, 16 tipos de célula, TreeGrid multi-nível, Sticky-Push com mudança radical de Schema no scroll, Sticky Summary Footer, Hover Card/Tooltip rico, edição inline, Personalizar Colunas, `.FromJson` e `.FromDataSet`).
- `25_stepindicator.md`: Stepper / Wizard / Timeline Material 3 (`Widget.StepIndicator`: variantes `Circles`/`Dots`/`Segmented`/`Pills`, `Horizontal`/`Vertical`, ícones via `TNeoIconRegistry`, estados `Warning`/`Error`/`Disabled`/`Optional`, navegação controlada + troca automática de Frames com transição direcional Horizontal Left/Right e Vertical Top/Bottom).
- `26_camera_vision.md`: Leitor de QRCode, Código de Barras e OCR acoplado à `TNeoCamera` (`FCamera.Scanner`: multi-detecção com lista completa de `Bounds`/`Corners`/`Format`/`Kind`/`RawValue`, Overlay Skia 60fps com Mira/Laser/Caixas clicáveis, Smart Parsers BR para Pix EMV, Boleto, NF-e, CPF, CNPJ, Placa Mercosul e `R$`, backends Android ML Kit via `NeoUIVision.jar`, iOS Vision e Windows Fake).
- `27_i18n.md`: Suporte nativo a múltiplas linguagens (`NeoUI.I18n` + `NeoUI.Interfaces`: constantes `pt_br`/`pt_pt`/`en_`/`es_`/`fr_`/`it_`, helper `L(...)`, fallback automático em 5 níveis, hot-reload ao vivo O(1) via `NeoLang.SetLanguage`, `LoadFromJson` / `LoadFromJsonFile`, `TNeoMainForm.AppLanguage`, overloads fluentes em todos os widgets e 6 idiomas embutidos para diálogos, WeekStrip e DataTable).
- `28_webview.md`: WebView nativo multiplataforma (`Widget.WebView` / `TNeoWebView`: Edge WebView2 no Windows com Airspace Freeze-Snapshot automático, `android.webkit.WebView` via JNI no Android com `UsesNativeHole`, `WKWebView` no iOS/macOS, Bridge JS↔Delphi `window.NeoUI.postMessage`, mini-DSLs `.Settings`/`.Cache`/`.ColorScheme`, `NativeDialogs`, cookies, screenshot e PDF).
- `29_report.md`: Gerador de relatórios vetoriais em PDF via Skia (`Report.Create`, `Report.Batch`, `Report.Fonts` e `Widget.ReportPreview`: motor Two-Pass, formas geométricas, `Text`/`RichText`/`Field`/`Badge`/`KeyValue`, fontes `.ttf`/`.otf`, 8 bandas com grupos/agregadores/marca d'água, bobina térmica `ContinuousHeight`, `Image`/`Icon`/`Svg`/`QRCode`/`Barcode`/`Signature`/`Table`, Share multiplataforma e `TNeoDataTable.ExportToPdf`).
- `31_sensor_widgets.md`: Instrumentos visuais Skia para sensores (`Widget.Compass` modernizado, `Widget.Inclinometer` SpiritLevel/Horizon, `Widget.AccelerometerMeter` Radar Força-G 3D e `Widget.GyroscopeMeter` Orbital 3-anéis).
- `30_pdf_viewer.md`: Visualizador de PDF multiplataforma em Skia (`Widget.PdfViewer` / `TNeoPdfViewer`: Android `PdfRenderer` JNI, iOS/macOS `CGPDFDocument`, Windows `pdfium.dll` dinâmico, `LoadFile`/`Stream`/`Bytes`/`Base64`/`Url`, cache LRU, `ViewMode`/`FitMode`/`ReadingMode` Normal/Night/Sepia, zoom/pan, rotação, senha via PopUp nativo e `Share`).
