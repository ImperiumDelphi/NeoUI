<div align="center">

# NeoUI para Delphi

**Framework de UI Fluente, Declarativo e 100% Renderizado em Skia GPU para Delphi FMX**

[![Delphi](https://img.shields.io/badge/Delphi-FMX%2011%2B%20%7C%2012%20%7C%2013-E02020?style=for-the-badge&logo=delphi&logoColor=white)](https://www.embarcadero.com/products/delphi)
[![Skia](https://img.shields.io/badge/Renderiza%C3%A7%C3%A3o-Skia%20GPU%20120Hz-0EA5E9?style=for-the-badge)](https://skia.org/)
[![Plataformas](https://img.shields.io/badge/Plataformas-Windows%20%7C%20Android%20%7C%20iOS%20%7C%20macOS-10B981?style=for-the-badge)](#plataformas-e-requisitos)
[![Estilos](https://img.shields.io/badge/Design-Material%203%20%2B%20Neumorphism-6366F1?style=for-the-badge)](#motor-de-temas-e-neumorphism)
[![Licença](https://img.shields.io/badge/Licen%C3%A7a-Apache%202.0-F59E0B?style=for-the-badge)](LICENSE)

[🇺🇸 English](README.md) · 🇧🇷 **Português (Brasil)**

</div>

---

O **NeoUI** é um framework moderno e ultraleve de interface e recursos de aplicação construído do zero em Object Pascal para **Delphi FireMonkey (FMX)** sobre **Skia4Delphi**.

Em vez de herdar de controles FMX pesados, todos os widgets do NeoUI herdam diretamente de `TObject`, são renderizados **100% via Skia GPU nativo (`ISkCanvas`)**, possuem motor de animação VSync a **120Hz** e são compostos por uma **Mini-DSL fluente e declarativa sem enumerados expostos**.

---

## Vitrine Visual

> Todas as imagens abaixo são capturas reais geradas diretamente pelo aplicativo Demo incluído no repositório ([Demo/Teste.dpr](Demo/Teste.dpr)).

<table>
  <tr>
    <td align="center" width="25%">
      <img src="Images/readme/demo_charts_neu.png" alt="NeoUI Charts 2.0 em Neumorphism" width="210" /><br />
      <b>Charts 2.0 (Neumorphism)</b><br />
      <sub>KPI Strip, Sparklines, Barras &amp; Linhas Combo</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_widgets_neu.png" alt="Widgets NeoUI em Neumorphism" width="210" /><br />
      <b>Widgets &amp; i18n ao Vivo</b><br />
      <sub>6 Paletas Neumorphism, SplitButton e Botões</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_datatable.png" alt="DataTable Material 3" width="210" /><br />
      <b>DataTable Material 3</b><br />
      <sub>TreeGrid, Banded Headers, Sticky-Push, 60fps</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_pokedex.png" alt="Demo Pokédex com DataCardList" width="210" /><br />
      <b>DataCardList (2 Colunas GPU)</b><br />
      <sub>Carimbo ISkPicture, Gradiente Radial, PNG Assíncrono</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="Images/readme/demo_wizard_neu.png" alt="StepIndicator 2.0" width="210" /><br />
      <b>StepIndicator 2.0</b><br />
      <sub>4 Variantes, Sulcos Cavados e Validação</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_charts_flat.png" alt="NeoUI Charts Flat" width="210" /><br />
      <b>Charts 2.0 (Flat Material 3)</b><br />
      <sub>Alternância Instantânea Flat ↔ Neumorphism</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_widgets_flat.png" alt="Widgets NeoUI Flat" width="210" /><br />
      <b>Widgets (Flat Material 3)</b><br />
      <sub>Papéis Semânticos de Tema &amp; Light/Dark</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_lab.png" alt="Lab e Hardware NeoUI" width="210" /><br />
      <b>Lab, Sensores &amp; Hardware</b><br />
      <sub>Câmera Vision, Mapas, Áudio, Haptics e Relatórios</sub>
    </td>
  </tr>
</table>

---

## Por que usar o NeoUI?

| Pilar | Benefício Prático |
|---|---|
| **Árvore Ultraleve (`TObject`)** | Os widgets não carregam o peso de `TControl` do FMX. Criar telas ricas, cards e popups leva microssegundos. |
| **100% Skia GPU Nativo** | Vetores nítidos, sombras, gradientes, recortes arredondados e tipografia consistente em Windows, Android, iOS e macOS. |
| **VSync 120Hz &amp; Física de Mola** | `TNeoAnimator` embutido com interpolações, física *Spring* e morphing de formas/SVG — sem `TFloatAnimation`. |
| **Mini-DSL Fluente sem Enums** | Composição declarativa top-down com `.Children([...])` e seletores legíveis (`.Align.Top`, `.Weight.Bold`, `.Mode.Select`, `.Role.Accent`). |
| **Desacoplamento Total** | Sem campos `FLabel1: TNeoText` poluindo o form. Nomeie um widget apenas quando precisar alterá-lo depois (`Widget.Text('Titulo').Caption('Novo')`). |
| **Motor Flat + Neumorphism** | Troca ao vivo entre Material 3 Flat e 6 paletas Neumorphism calibradas (3 Light + 3 Dark), com `PaintShadow` em múltiplos passes para evitar sobreposição de sombras. |
| **Produtividade na IDE Delphi** | Experts integrados: **Enable NeoUI** em 1 clique em qualquer projeto FMX em branco, Code Insight para Ícones, Cores, Widgets e Frames, além das classes visuais "Egg". |

---

## Início Rápido

Monte uma tela completa, responsiva e adaptada ao tema em Pascal declarativo — sem `.Create`, sem variáveis locais de controles e sem enumerados:

```pascal
Uses
   NeoUI.FrameBase,
   NeoUI.Widget,
   NeoUI.Charts,
   NeoUI.Dialogs;

Constructor TFrameDashboard.Create;
Begin
Inherited Create;
Children([
   Widget.TitleText
      .Title.Font.Size(22).Weight.Bold.Done.Done
      .TitleCaption('Resumo Executivo')
      .SubtitleCaption('100% Skia GPU · API Fluente Declarativa')
      .Align.Top
      .Height(56)
      .Margins(16, 12, 16, 8),

   Charts.MetricStrip('KpiStrip')
      .Card('Faturamento', 128450, Procedure(aCard : TNeoMetricCard)
         Begin
         aCard.Format.Currency.Delta(+14.2).Sparkline([82, 91, 88, 105, 118, 128]);
         End)
      .Card('Conversão', 68.4, Procedure(aCard : TNeoMetricCard)
         Begin
         aCard.Format.Percent.Delta(+5.8);
         End)
      .Align.Top
      .Height(140)
      .Margins(16, 0, 16, 12),

   Widget.IconTextButton
      .Role.Accent
      .Icon.Name('Check').Size(0.55).Done
      .Caption('Executar Ação')
      .OnClick(Procedure
         Begin
         Dialogs.Success.Text('Tudo rodando liso a 120Hz!').Show;
         End)
      .Align.Top
      .Height(48)
      .Margins(16, 0, 16, 16)
]);
End;
```

---

## Instalação e Integração com a IDE Delphi

### 1. Instalar o Pacote
1. Clone este repositório (ex.: `C:\Delphi\NeoUI`).
2. Adicione a pasta **`Source`** (`...\NeoUI\Source`) no **Library Path** do Delphi para cada plataforma alvo que for compilar (*Tools → Options → Language → Delphi → Library* — Windows, Android, iOS, macOS).
3. Abra [Install/NeoUIFMX.dpk](Install/NeoUIFMX.dpk) no Delphi RAD Studio.
4. Selecione a plataforma de design-time da IDE (**Windows 32-bit**, ou **Windows 64-bit** caso utilize o RAD Studio IDE 64-bit).
5. Clique com o botão direito em `NeoUIFMX.bpl` → **Build** → **Install**.

### 2. Habilitar o NeoUI em Qualquer Projeto FMX Novo (1 Clique)
1. Crie uma **Multi-Device Application (FMX)** em branco normalmente pelo Delphi.
2. No **Project Manager**, clique com o botão direito no projeto → **Enable NeoUI** *(fica habilitado automaticamente apenas em projetos FMX em branco com um único `TForm` vazio; em projetos já existentes com código, permanece desabilitado para evitar alterações acidentais)*.
   - Ativa automaticamente o **Skia** nas configurações do projeto e no `.dpr`.
   - Converte o form principal de `TForm` para `TNeoMainForm` e recarrega o Form Designer em memória automaticamente.
   - Depois basta salvar o projeto normalmente pela IDE.
3. No Object Inspector do `TNeoMainForm`, você pode configurar visualmente:
   - **`AppTheme`**: modo Claro/Escuro, estilo Flat/Neumorphism e papéis de cores.
   - **`AppIcons` e `AppImages`**: registros globais de ícones SVG e imagens.
   - **`MainFrame`**: frame inicial exibido ao abrir o aplicativo.
   - **`AppLanguage`**: idioma ativo de i18n (`pt-BR`, `en`, `es`, `fr`, `it`, `pt-PT`).

### 3. Classes "Egg" da IDE vs. Herança Direta em Código
Assim que o NeoUI é habilitado, o menu de contexto do projeto passa a exibir o submenu **NeoUI** para criar classes visuais **"Egg"** (cascas de design-time `.pas` + `.fmx`):

| Item do Menu | Classe Egg | Equivalente em Código |
|---|---|---|
| `New Frame` | `TNeoIDEFrame` | `TNeoFrameBase` |
| `New Widget` / `New Clickable Widget` | `TNeoIDEWidget` / `TNeoIDEClickableWidget` | `TNeoWidget` / `TNeoClickableWidget` |
| `New DataCard` | `TNeoIDEDataCard` | `TNeoDataCard` |
| `New NaviBarFrame` | `TNeoIDENaviBarFrame` | `TNeoNaviBarFrame` |
| `New SplashFrame` / `New LoginFrame` | `TNeoIDESplashFrame` / `TNeoIDELoginFrame` | `TNeoSplashFrame` / `TNeoLoginFrame` |

**Como funcionam os Eggs:** o Egg oferece configuração visual no Object Inspector (nome do frame, tema, propriedades) e um evento `OnCreate(aFrame / aWidget / aCard)` onde você monta exatamente a mesma árvore fluente declarativa do NeoUI:

```pascal
Procedure TFrameHome.NeoIDEFrameCreate(aFrame : TNeoFrameBase);
Begin
aFrame.Children([
   Widget.TitleText
      .TitleCaption('Bem-vindo ao NeoUI')
      .SubtitleCaption('Criado com o Egg TNeoIDEFrame')
      .Align.Top.Height(56).Margins(16, 16, 16, 8)
]);
End;
```

> Você pode misturar livremente **Eggs da IDE** e **classes 100% em código** (`TNeoFrameBase`, `TNeoDataCard`, `TNeoWidget`) no mesmo projeto — ambas executam sobre o mesmo motor NeoUI.

### 4. Experts e Code Insight na IDE Delphi
O NeoUI inclui ferramentas de produtividade integradas ao editor ([Experts/README.md](Experts/README.md)):
- **Icon Expert &amp; Code Completion (`Ctrl+Espaço`):** galeria visual de ícones SVG + autocompletar inline em `.Icon.Name('...')`.
- **Color Completion (`Ctrl+Espaço`):** amostras visuais de cores direto no editor de código.
- **Text / Typography Expert:** pré-visualização visual de fontes, pesos e alinhamentos.
- **Code Insight de Frames e Widgets:** autocompletar para frames registrados (`.ClickOpen('...')`) e widgets nomeados.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="Images/IconExpert.png" alt="NeoUI Icon Expert" width="420" /><br />
      <b>Icon Expert Visual</b>
    </td>
    <td align="center" width="50%">
      <img src="Images/IconCompletation.png" alt="NeoUI Icon Code Completion" width="420" /><br />
      <b>Code Insight de Ícones Inline</b>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="Images/ColorCompletation.png" alt="NeoUI Color Completion" width="420" /><br />
      <b>Code Completion de Cores</b>
    </td>
    <td align="center" width="50%">
      <img src="Images/TextExpert.png" alt="NeoUI Text Expert" width="420" /><br />
      <b>Text &amp; Typography Expert</b>
    </td>
  </tr>
</table>

---

## Catálogo Completo de Recursos

### Motor de Temas e Neumorphism
- **4 Papéis Semânticos:** `Main`, `Primary`, `Secondary`, `Accent` com troca automática entre modo Claro e Escuro via `AppTheme` / `NeoTheme`.
- **Motor Neumorphism (`NeoUI.Style.Neumorphism`):** 6 paletas calibradas (`SoftGray`, `OffWhite`, `SlateBlue` no modo Claro; `Graphite`, `Obsidian`, `MidnightBlue` no modo Escuro), sulcos cavados, profundidade elevada/pressionada e renderização multi-passe `PaintShadow`.
- **Zero cores fixas:** os widgets herdam automaticamente fundo, borda, tipografia e ícones do papel escolhido.
- Veja [Manuais/NeoUI.Theme.md](Manuais/NeoUI.Theme.md) e [Manuais/NeoUI.Neumorphism.md](Manuais/NeoUI.Neumorphism.md).

### Widgets de UI e Layouts (`NeoUI.Widget`)
- **10 Motores de Layout (`Widget.Layout.*`):** `Simple`, `Scroll`, `Stack`, `Elastic`, `FlexFlow`, `UniformGrid`, `Masonry`, `AdaptiveSpanning`, `Staggered`, `Aspect`.
- **Todo Widget é Container:** aninhe `.Child(...)` / `.Children([...])` diretamente dentro de qualquer widget sem painéis extras.
- **Tipografia:** `Text`, `TitleText`, `IconTitleText`, `IconText`, `BaseText`, `Badge`.
- **Botões e Ações:** `TextButton`, `IconButton`, `IconTextButton`, `SplitButton`, `ButtonGroup`, `ElasticButtonGroup`, `FabMenu`, `FloatingToolbar`. Todos os widgets clicáveis suportam `.ClickOpen('Frame')` / `.ClickClose('Frame')`.
- **Entradas e Seletores:** `Edit` (proxy nativo + visual Skia), `CheckBox` / Switch, `ComboBox`, `TrackBar`, `PillSelect`, `SpinButton`, `DatePicker`, `DateRangePicker`, `DatePickerDialog`, `WeekStrip`, `TimeSlotGrid`, `ColorSelect`, `ColorBox`, `ColorSwatchPanel`, `ColorPickerPanel`.
- **Navegação:** `NaviBar`, `NavigationBar`, `NavigationRail`, `NavigationDrawer`, `TitleBar`, `Carousel`, `StepIndicator` (4 variantes: `Circles`, `Dots`, `Segmented`, `Pills`, horizontal/vertical, validação e transição automática de frames).
- **Progresso e Feedback:** `LoadingIndicator`, `WavyProgressIndicator`, `WavyTracker`, `Wait`, `Hint` e `Dialogs.*` (`ShowMessage`, `Confirm`, `Success`, `Warning`, `Error`, `Toast`, `PopUp` com `FreeOnHide(True)`).

### Listas de Alta Performance e DataTable Material 3
- **`Widget.DataCardList` e `Widget.DataCardHorizontalList`:**
  - Listas virtualizadas por template com múltiplas colunas/linhas (`Columns` / `Lines`), sticky headers, ações de swipe e Pull-to-Refresh inercial (topo e rodapé).
  - **Carimbos Vetoriais `ISkPicture` em GPU:** grava os comandos Skia uma única vez por item (~2 KB em vez de megabytes de bitmaps) compartilhando um único buffer de sombra para rolagem fluida no mobile.
  - Campos ricos: `AddFieldText` (com `.Background`, `.Border`, `.Padding`, `.AutoWidth`, `.AutoHeight`), `AddFieldPrice`, `AddFieldIcon`, `AddFieldImage` (decodificação escalada assíncrona via `TNeoThreads`), `AddFieldButton`, `AddFieldValue`, `AddRatingField` e `AddFieldGroup`.
- **`Widget.DataCardTree`:** visualização em árvore usando os mesmos templates de `DataCard`.
- **`Widget.DataTable`:** grade 2D virtualizada Material 3 em Skia com Banded Headers em 2 níveis, colunas fixas à esquerda/direita, 16 tipos de célula, TreeGrid multinível, Sticky-Push com mudança dinâmica de schema, Sticky Summary Footer, Hover Cards ricos, edição inline, personalização de colunas, `.FromJson`, `.FromDataSet` e `.ExportToPdf`. Veja [Manuais/NeoUI.DataTable.md](Manuais/NeoUI.DataTable.md).

### Gráficos 2.0 (`NeoUI.Charts`)
Gráficos vetoriais 100% Skia GPU com adaptação automática a Light/Dark/Neumorphism, animações 60fps, legendas interativas, tooltips Material 3 e binding `.FromJson` / `.FromDataSet` ([Manuais/NeoUI.Charts.md](Manuais/NeoUI.Charts.md)):
- **Cartesianos:** `Charts.Cartesian`, `Charts.Bars` (Vertical/Horizontal, Clustered/Stacked/Stacked100), `Charts.Line` (Straight/Smooth spline Fritsch-Carlson/Step/Dashed), `Charts.Area`, Scatter, Combo multi-série, eixo Y secundário, `ReferenceLine` e Crosshair.
- **Radiais e Metas:** `Charts.Pie`, `Charts.Donut` (centro anelar transparente, KPI central, callouts, explode), `Charts.Gauge` (180°/270° com faixas semânticas e ponteiro), `Charts.Radar` (grade poligonal ou circular).
- **Fluxo e KPIs:** `Charts.Funnel`, `Charts.ProcessFlow` (Funil e Chevron), `Charts.MetricStrip` (cards KPI + variação + mini sparkline), `Charts.ProgressGrid`, `Charts.DonutGrid`, `Charts.Sparkline`.

### Hardware, Sensores, Câmera Vision e Mapas
- **Câmera e Visão (`Widget.Camera` + `Scanner`):** preview ao vivo com multi-detecção de QRCode, Código de Barras e OCR (Android ML Kit via `NeoUIVision.jar`, iOS Vision, Windows Fake), overlay Skia 60fps e Smart Parsers BR (Pix EMV, Boleto, NF-e, CPF/CNPJ, Placa Mercosul). Veja [Manuais/NeoUI.Camera.Vision.md](Manuais/NeoUI.Camera.Vision.md).
- **Widgets Vetoriais de Sensores 120fps:** `Widget.Compass` (Bússola), `Widget.Inclinometer` (Nível Bolha e Horizonte Artificial), `Widget.AccelerometerMeter` (Radar 2D Força-G), `Widget.GyroscopeMeter` (Anéis Orbitais 3 eixos). Veja [Manuais/NeoUI.Sensors.Widgets.md](Manuais/NeoUI.Sensors.Widgets.md).
- **Mapas (`Widget.Map`):** mapa interativo com marcadores, polylines, controle de câmera e gestos.
- **Mídia e Áudio Procedural:** `AudioPlayer`, `VideoPlayer`, `MediaControl`, `AudioWaveform`, `VoiceNotePlayer`, além do **`NeoUI.Sound`** — sintetizador procedural 100% Pascal com MML, FM, PSG, estéreo por canal e presets de UI ([Manuais/NeoUI.Sound.md](Manuais/NeoUI.Sound.md)).
- **Serviços de Plataforma (`NeoUI.Hardware`):** GPS/Localização, Acelerômetro, Giroscópio, Magnetômetro, Biometria, **Haptics** ([Manuais/NeoUI.Haptics.md](Manuais/NeoUI.Haptics.md)), **SecureStorage** (AndroidKeyStore AES-256-GCM / iOS Keychain / Windows DPAPI — [Manuais/NeoUI.SecureStorage.md](Manuais/NeoUI.SecureStorage.md)), Autenticação Nativa (Google/Apple Sign-In), Store Billing (Google Play / App Store), Bluetooth, Monitor de Internet, TrustedTime, Bateria/Térmica/Display.

### Relatórios PDF, Visualizador de PDF e WebView Nativo
- **Motor de Relatórios PDF Vetorial (`NeoUI.Report` + `Widget.ReportPreview`):** gerador PDF Two-Pass em Skia com 8 bandas, grupos/agregadores, marca d'água, bobina térmica contínua (`ContinuousHeight`), `Table`, `QRCode`, `Barcode`, `Svg`, `Signature`, streaming em lote e preview interativo ([Manuais/NeoUI.Report.md](Manuais/NeoUI.Report.md)).
- **Visualizador de PDF (`Widget.PdfViewer`):** visualização 60fps em Skia para qualquer PDF externo (Arquivo/Stream/Bytes/Base64/URL) via Android `PdfRenderer`, iOS/macOS `CGPDFDocument` e Windows `pdfium.dll` ([Manuais/NeoUI.PdfViewer.md](Manuais/NeoUI.PdfViewer.md)).
- **WebView Nativo (`Widget.WebView`):** Edge WebView2 no Windows (com Freeze-Snapshot automático), `android.webkit.WebView` no Android, `WKWebView` no iOS/macOS, ponte bidirecional JS↔Delphi (`window.NeoUI.postMessage`), cookies, screenshot e exportação em PDF ([Manuais/NeoUI.WebView.md](Manuais/NeoUI.WebView.md)).

### Infraestrutura Core
- **Animações e Movimento (`NeoUI.Ani`, `NeoUI.Morph`):** motor `TNeoAnimator` VSync, física de mola (*Spring*) e morphing de formas.
- **Concorrência (`NeoUI.Threads`):** pool de threads nomeado pré-aquecido (`TNeoThreads`) para tarefas em background e decodificação de imagens.
- **Cache de Imagens (`NeoUI.CoreImage`):** carregamento assíncrono HTTP/local/Base64 (`NeoImages`) com decodificação raster e redimensionamento fora da UI thread.
- **Internacionalização ao Vivo (`NeoUI.I18n`):** hot-reload O(1) de idiomas (`pt-BR`, `pt-PT`, `en`, `es`, `fr`, `it`), fallback em 5 níveis, carga via JSON e traduções embutidas ([Manuais/NeoUI.I18n.md](Manuais/NeoUI.I18n.md)).
- **Roteamento de Eventos (`NeoUI.PubSub`):** `TNeoMessageBus` desacoplado (`SubscribeMessage` / `PublishMessage` / `SendMessage`).
- **Utilitários:** `Timer.Create` (`NeoUI.Timer`), `ISLog` (`NeoUI.Logs` — arquivo/console/HTTP), `Widget.Svg` (SVG DOM animado), `Widget.QRCode` / `SmartQRCode`.

---

## Documentação e Manuais

A documentação detalhada de cada módulo está na pasta [Manuais/](Manuais/):

| Manual | Assunto |
|---|---|
| [NeoUI.Theme.md](Manuais/NeoUI.Theme.md) | Sistema de temas, papéis semânticos e modo Claro/Escuro |
| [NeoUI.Neumorphism.md](Manuais/NeoUI.Neumorphism.md) | Motor Neumorphism, 6 paletas, sombras e profundidade tátil |
| [NeoUI.Charts.md](Manuais/NeoUI.Charts.md) | Fábrica Charts 2.0, tipos de gráficos e DataBind |
| [NeoUI.DataTable.md](Manuais/NeoUI.DataTable.md) | DataTable Material 3, TreeGrid, Banded Headers e exportação PDF |
| [NeoUI.StepIndicator.md](Manuais/NeoUI.StepIndicator.md) | Stepper / Wizard / Timeline e transições de frames |
| [NeoUI.TitleBar.md](Manuais/NeoUI.TitleBar.md) | TitleBar e navegação Voltar (Android/Windows) |
| [NeoUI.Sensors.Widgets.md](Manuais/NeoUI.Sensors.Widgets.md) | Widgets de sensores 120fps (Bússola, Inclinômetro, Acelerômetro, Giroscópio) |
| [NeoUI.Camera.Vision.md](Manuais/NeoUI.Camera.Vision.md) | Câmera, QRCode, Código de Barras, OCR e Smart Parsers BR |
| [NeoUI.Report.md](Manuais/NeoUI.Report.md) | Motor de Relatórios PDF em Skia, Bobina Térmica e Preview |
| [NeoUI.PdfViewer.md](Manuais/NeoUI.PdfViewer.md) | Visualizador de PDF multiplataforma 60fps |
| [NeoUI.WebView.md](Manuais/NeoUI.WebView.md) | WebView Nativo e Ponte JS↔Delphi |
| [NeoUI.Sound.md](Manuais/NeoUI.Sound.md) | Motor de Áudio Procedural MML / FM / PSG |
| [NeoUI.Haptics.md](Manuais/NeoUI.Haptics.md) | Feedback Tátil e Vibração |
| [NeoUI.SecureStorage.md](Manuais/NeoUI.SecureStorage.md) | Armazenamento Criptografado Nativo (KeyStore / Keychain / DPAPI) |
| [NeoUI.I18n.md](Manuais/NeoUI.I18n.md) | Múltiplos Idiomas e Hot-Reload ao Vivo |
| [Experts/README.md](Experts/README.md) | Experts da IDE Delphi, Enable NeoUI e Code Insight |

---

## AI Agent Skills (`Skills/neoui/`)

O NeoUI já vem com a **Skill oficial para Agentes de IA** em [Skills/neoui/SKILL.md](Skills/neoui/SKILL.md) (acompanhada de 32 guias de referência em [Skills/neoui/references/](Skills/neoui/references/)).

Aponte seu assistente de IA (**Antigravity**, **Cursor**, **Claude Code**, **Codex** ou **GitHub Copilot**) para `Skills/neoui/` para que ele já conheça:
- Os catálogos completos `Widget.*`, `Charts.*`, `Dialogs.*`, `Hardware.*`, `Report.*` e `Sound.*`;
- A Mini-DSL fluente sem enumerados e a composição declarativa com `.Children([...])`;
- As classes Egg da IDE (`TNeoIDEFrame`, `TNeoIDEDataCard`, etc.), roteamento PubSub e boas práticas do framework.

---

## App Showcase (Demo)

Abra [Demo/Teste.dpr](Demo/Teste.dpr) no Delphi RAD Studio para explorar o NeoUI ao vivo no Windows ou Android:
- **Aba Charts:** KPI Strip, Combo Barras+Linha, Donut/Pizza com morphing, Gauge, Radar, Funil, ProgressGrid e DonutGrid (com troca ao vivo Flat ↔ Neumorphism).
- **Aba Tabela:** DataTable Material 3 com TreeGrid, Banded Headers, filtro de busca, controle de densidade e teste com +1.000 linhas.
- **Aba Widgets:** Troca de idioma ao vivo (i18n), 6 paletas Neumorphism, Botões, SplitButton, ElasticButtonGroup, Entradas, WeekStrip + Calendário e Color Pickers.
- **Aba Wizard:** StepIndicator 2.0 nas 4 variantes, orientação horizontal/vertical e validação de etapa.
- **Aba Lab:** Pokédex em `DataCardList` 2 colunas (consumindo PokéAPI com PNGs assíncronos e popup de detalhes), Câmera, Mapa, Sensores, Áudio e Relatórios.

---

## Plataformas e Requisitos

- **Delphi:** RAD Studio 11 Alexandria, 12 Athens ou 13 Florence (FMX).
- **Skia:** Skia4Delphi nativo habilitado (`GlobalUseSkia := True`).
- **Plataformas:**
  - **Windows** (32-bit / 64-bit)
  - **Android** (32-bit / 64-bit — JARs auxiliares pré-compilados em [Jars/](Jars/) e fontes Java em [Java/](Java/))
  - **iOS** (64-bit)
  - **macOS** (ARM64 / x64)

---

## Licença

O NeoUI é distribuído sob a licença **Apache License 2.0** — gratuito para uso pessoal, open-source e comercial/corporativo. Consulte [LICENSE](LICENSE) para os termos completos.

---

<div align="center">
Feito com paixão em Object Pascal &amp; Skia · <b>NeoUI Framework</b>
</div>
