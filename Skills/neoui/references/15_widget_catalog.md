# Catálogo Completo de Widgets (fábrica `Widget`)

Tudo na UI é criado pela fábrica estática **`Widget`** (`uses NeoUI.Widget`). Cada método tem duas sobrecargas:
- **Anônima** (preferida): `Widget.Text` — cria sem nome.
- **Nomeada** (só se precisar referenciar depois): `Widget.Text('meuLabel')` — registra no namespace **global do App**.

```pascal
Widget.FindControl<TNeoText>('meuLabel').Caption('novo');
// Eggs / hierarquia: ClassePai.NomeFilho
Widget.Text('GerenciadorSNV.lblTitulo').Caption('novo');
```

## ⚠️ Quando dar nome (e quando não)
O nome NeoUI **não** é como FMX/VCL (escopo do pai). Controles nomeados ficam no registro global (`NamedControls` do form) e podem ser usados de **qualquer parte do App**.

| Situação | Ação |
|---|---|
| Controle só monta a UI (label, botão one-shot, layout decorativo) | **Anônimo** — `Widget.Text`, `Widget.IconButton` |
| Precisa atualizar depois (ângulo, caption, estado) | **Nomeie** — ex. `Widget.IconButton('TakePhoto')` em `uCamera` para rotacionar ícones com a inclinação |
| Mesmo nome em Eggs / filhos de pais diferentes | Referencie `ClassePai.NomeFilho` (ver `18_ide_eggs.md`) |

> ❌ Evite nomear “por organização” (`lbl1`, `BtnOk`, `BtnCancel` em toda tela) — colide entre frames e o `find-or-create` / registro global devolve a instância errada.
> ✅ Nomeie só o que o código vai buscar de novo.
>
> **Caso real (NeoRoute):** frames de marcador usavam `.Name('BtnCancel')` (e `BtnOk` / `BtnRecord`). O primeiro frame registrava o nome; o segundo reutilizava a mesma referência global — clique/visual no frame errado. Solução: controles anônimos (o `OnClick` já estava na criação) ou nomes únicos / `ClassePai.NomeFilho`.

> Fonte de verdade: `NeoUI.Widget.pas` (`FindControl` com split por `.`). Esta é a lista oficial — se um método não está aqui, ele não existe na fábrica.

## Layouts (`Widget.Layout.*`)
Detalhes em `03_layout_and_navigation.md`.
`Simple` · `Scroll` · `Stack` · `Elastic` · `FlexFlow` · `UniformGrid` · `Masonry` · `AdaptiveSpanning` · `Staggered` · `Aspect`

## Texto
| Método | Tipo | Uso |
|---|---|---|
| `Text` | `TNeoText` | Texto comum |
| `TitleText` | `TNeoTitleText` | Título e subtítulo empilhados. `.Title.WordWrap` e `.Subtitle.WordWrap` quebram cada texto. `.AutoHeight` soma as duas alturas. |
| `IconText` | `TNeoIconText` | Ícone + texto |
| `BaseText` | `TNeoCoreText` | Texto de baixo nível |
| `Badge` | `TNeoBadge` | Selo/contador |

## Botões e ações
| Método | Tipo |
|---|---|
| `TextButton` | `TNeoTextButton` |
| `IconButton` | `TNeoIconButton` |
| `IconTextButton` | `TNeoIconTextButton` |
| `ButtonBase` | `TNeoButtonBase` |
| `ButtonGroup` | `TNeoButtonGroupBuilder` |
| `ElasticButtonGroup` | `TNeoElasticButtonGroupBuilder` |
| `SplitButton` | `TNeoSplitButton` |
| `FabMenu` | `TNeoFabMenuBuilder` (botão flutuante com menu) |
| `FloatingToolbar` | `TNeoFloatingToolbarBuilder` |

## Entrada de dados
| Método | Tipo |
|---|---|
| `Edit` | `TNeoEdit` (campo de texto, ver `02_standard_controls.md`) |
| `CheckBox` | `TNeoCheckBox` (checkbox / switch) |
| `ComboBox` | `TNeoComboBox` |
| `TrackBar` | `TNeoTrackBar` (slider) |
| `PillSelect` | `TNeoPillSelect` (seletor multi-opção em pill) |
| `DatePicker` | `TNeoDatePicker` |
| `DateRangePicker` | `TNeoDateRangePicker` |
| `DatePickerDialog` | `TNeoDatePickerDialog` |
| `ColorSelect` | `TNeoColorSelect` (hex + palette/picker; o conta-gotas abre o picker com alfa; fundo sem sombra) |
| `ColorBox` | `TNeoColorBox` (quadro de cor + palette/picker; opacidade on por default) |
| `ColorSwatchPanel` | `TNeoColorSwatchPanel` |
| `ColorPickerPanel` | `TNeoColorPickerPanel` (HSV; `.ShowOpacity` liga faixa de alpha) |

## Navegação
| Método | Tipo |
|---|---|
| `NaviBar` | `TNeoNaviBarBuilder` (barra inferior — ver `03`) |
| `NavigationBar` | `TNeoNavigationBarBuilder` |
| `NavigationRail` | `TNeoNavigationRailBuilder` |
| `NavigationDrawer` | `TNeoNavigationDrawerBuilder` |
| `Carousel` | `TNeoCarouselBuilder` |
| `StepIndicator` | `TNeoStepIndicator` |

## Listas e cartões
| Método | Tipo |
|---|---|
| `DataCardList` | `TNeoDataCardList` (lista vertical; `.Columns` no card; `.TopMargin` / `.BottomMargin`; sombra e metade da borda vazam no carimbo — ver `08_datacards.md`) |
| `DataCardHorizontalList` | `TNeoDataCardHorizontalList` (lista horizontal; `.Lines` no lugar de `.Columns`; `.LeftMargin` / `.RightMargin` — ver `08_datacards.md`) |
| `DataCardTree` | `TNeoDataCardTree` (árvore com os mesmos templates — ver `08_datacards.md`) |
| `DataTable` | `TNeoDataTable` (tabela Material 3 Skia 2D, Banded Headers, Pinned, TreeGrid, Sticky-Push dinâmico, Personalizar Colunas, Edição Inline, `.FromJson`/`.FromDataSet` — ver `24_datatable.md`) |
| `DataCard` | `TNeoDataCard` |

## Progresso e espera
| Método | Tipo |
|---|---|
| `LoadingIndicator` | `TNeoLoadingIndicator` |
| `WavyProgressIndicator` | `TNeoWavyProgressIndicator` |
| `WavyTracker` | `TNeoWavyTracker` |
| `Wait` | `TNeoWaitWidget` |

## Mídia e gráficos vetoriais
| Método | Tipo |
|---|---|
| `Image` | `TNeoImage` |
| `Svg` | `TNeoSvgWidget` (ver `11_icons_and_svg.md`) |
| `Icon` | `TNeoCoreIcon` |
| `QRCode` / `SmartQRCode` | `TNeoQRCode` / `TNeoSmartQRCode` |
| `Camera` | `TNeoCamera` (preview de câmera como widget) |
| `Morph` | `TNeoMorphBuilder` (ver `14_advanced_motion.md`) |
| `Compass` | `TNeoCompass` (bússola vetorial 120fps com mola menor-arco, `.Mode.RotatingDial`/`.RotatingNeedle`, µT; ver `31_sensor_widgets.md`) |
| `Inclinometer` | `TNeoInclinometer` (nível bolha 2D `.Style.SpiritLevel` e horizonte artificial `.Style.Horizon`; ver `31_sensor_widgets.md`) |
| `AccelerometerMeter` | `TNeoAccelerometerMeter` (radar 2D Força-G + vetor + pico + barras X/Y/Z; ver `31_sensor_widgets.md`) |
| `GyroscopeMeter` | `TNeoGyroscopeMeter` (anéis orbitais 3 eixos Pitch/Roll/Yaw + `.UnitMode.RadPerSec`/`.DegPerSec`; ver `31_sensor_widgets.md`) |
| `AudioPlayer` | `TNeoAudioPlayer` (engine; ver `05`) |
| `VideoPlayer` | `TNeoVideoPlayer` (ver `05`) |
| `MediaControl` | `TNeoMediaControl` (barra Play/Pause; `.Bind`) |
| `AudioWaveform` | `TNeoAudioWaveform` (barras + scrub; ver `05`) |
| `VoiceNotePlayer` | `TNeoVoiceNotePlayer` (play + waveform + velocidade; ver `05`) |
| `Hint` | `TNeoHint` (balão ancorado a um alvo; ver `04`) |
| `WebView` | `TNeoWebView` (navegador nativo multiplataforma: Edge WebView2 / Android WebView / WKWebView; ver `28_webview.md`) |
| `ReportPreview` | `TNeoReportPreview` (visualizador vetorial interativo para relatórios `NeoUI.Report` com zoom, paginação e Share PDF; ver `29_report.md`) |
| `PdfViewer` | `TNeoPdfViewer` (visualizador multiplataforma para qualquer PDF externo em Skia 60fps: Android `PdfRenderer`, iOS/macOS `CGPDFDocument`, Windows `pdfium.dll`; ver `30_pdf_viewer.md`) |

## Mapa
| Método | Tipo |
|---|---|
| `Map` | `TNeoMapView` (ver `13_maps.md`) |
| `MapCoordenate` | `TNeoMapCoordenate` |
| `MapMarker` | `TNeoMapMarkerWidget` |

## Formas vetoriais (primitivas)
Versões `Core*` são de baixo nível; as sem prefixo já vêm com tema aplicado.
`Rectangle` · `Circle` · `Ellipse` · `Arc` · `Pie` · `Line` · `HorizontalLine` · `VerticalLine` · `Path` · `Control` (controle genérico base)

## Utilitários
| Método | Tipo |
|---|---|
| `WidgetShow` | `TNeoWidgetShow` (rotação; `.Columns(n)` páginas verticais / janela horizontal; `.ProgressBar` um segmento por filho) |
| `CreateNew(className, newName)` | cria por nome de classe dinamicamente |
| `FindControl<T>(name)` | localiza um widget nomeado |

> Para gráficos/dashboards (barras, pizza, KPIs, tabelas) use a fábrica separada `Charts.*` — ver `09_charts.md`.
