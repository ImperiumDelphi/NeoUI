# Layout e Navegação

O NeoUI não usa `TLayout`/anchors do FMX. O posicionamento é feito por **alinhamento** (`.Align.Top`, `.Align.Client`, `.Align.Left`…) + **margens** (`.Margins`) e por **containers de layout** acessados em `Widget.Layout.*`. A hierarquia é montada por `.Child` / `.Children`.

`.Align` abre o picker e o lado devolve quem abriu, no mesmo passo de `.Role.Primary`. Não há `.Done`. Os lados são `None`, `Top`, `Bottom`, `Left`, `Right`, `MostTop`, `MostBottom`, `MostLeft`, `MostRight`, `Client`, `Contents`, `Center`, `VertCenter` e `HorzCenter`. No `TNeoCoreControl`, `.Align.Top` devolve `TNeoCoreControl`. Campo de DataCard e `Wait` reintroduzem e devolvem o próprio tipo. `.Align.Top` continua válido. `.Align.Top` entrega a largura do pai, deixa o filho medir (`.AutoHeight`) e só então reserva essa altura no empilhamento. Num pai com `AutoHeight`, `.Align.Left`, `.Align.Right` e `.Align.Client` esticam de novo depois que a altura do pai foi medida.

> Fonte de verdade: `NeoUI.Layouts.pas`, `NeoUI.NaviBar.pas`, `NeoUI.Carousel.pas`, `NeoUI.Widget.pas` + uso real em `uMainFrame.pas`.

## 0. Todo widget é container (preferir ao `Layout.Simple` “só para agrupar”)

No NeoUI **qualquer** widget pode ser pai de outros via `.Child` / `.Children`. Não é obrigatório (nem desejável) criar um `Widget.Layout.Simple` só para colocar um rótulo e um controle na mesma linha.

**Padrão preferido — Text (ou outro widget) como host:**
```pascal
Widget.Text
   .Text.Font.Size(13).Weight.Medium.Color($FF333333).Done.Align.HorizontalLeading.Align.VerticalCenter.Done
   .Caption('Cor de fundo')
   .UseTheme(False)
   .Background.None.Done
   .Align.Top
   .Margins(16, 2, 16, 2)
   .Child(
      Widget.ColorBox('LegColorFill')
         .Color($A0000000)
         .ShowOpacity(True)
         .Align.Right
         .Width(100)
         .Height(40)
         .Margins(0, 1, 4, 1)
   );
```

`Widget.Layout.Simple` / `Stack` / etc. ficam para quando há **comportamento de layout** (vários itens, scroll, grid, stack com spacing) — não como casca vazia de dois controles.

Exemplo no app: `Camera/uSelecionarLegendas.pas` (`MakeColorRow`, espessura com `Text` + `PillSelect`).

### Truque: filho no mesmo lado do texto, visualmente “fora” (margem negativa)

Se o ícone/controle deve ficar **à esquerda do caption** (mesmo Align do fluxo do texto), reserve espaço no host e “puxe” o filho com margem negativa:

```pascal
Widget.Text
   .Text.Font.Size(14).Weight.Medium.Done.Done
   .Caption('Sentido')
   .UseTheme(False)
   .Align.Top
   .Margins(32, 8, 8, 8)   { vão à esquerda para o ícone }
   .Child(
      Widget.Icon
         .Icon.Name('road-variant').Color($FF808080).Size(0.80).Done
         .Align.Left
         .Width(24)
         .Margins(-32, 0, 0, 0)  { encaixa no vão — visualmente fora do texto }
   );
```

- Host: margem positiva no lado desejado (ex.: 32 à esquerda).
- Filho: mesmo Align (`Left` / `Right`) + margem negativa do mesmo valor nesse lado.
- Espelhe à direita: `.Margins(…, …, 32, …)` no Text + `.Align.Right.Margins(0, 0, -32, 0)` no filho.

Assim o controle continua filho do Text (um só container), sem `Layout.Simple` extra.

## 1. Containers de layout (`Widget.Layout.*`)
Todos têm overload anônimo e nomeado (`Widget.Layout.Simple` ou `Widget.Layout.Simple('nome')`):

| Fábrica | Classe | Uso |
|---|---|---|
| `Widget.Layout.Simple` | `TNeoLayout` | Container genérico (alinhamento manual dos filhos) |
| `Widget.Layout.Scroll` | `TNeoScroll` | Rolagem com inércia física |
| `Widget.Layout.Stack` | `TNeoStackLayout` | Empilha em linha/coluna com espaçamento |
| `Widget.Layout.Elastic` | `TNeoElasticLayout` | Base elástica para os grids abaixo |
| `Widget.Layout.FlexFlow` | `TNeoFlexFlowLayout` | Flui itens e quebra linha (wrap) |
| `Widget.Layout.UniformGrid` | `TNeoUniformGridLayout` | Grade de N colunas iguais |
| `Widget.Layout.Masonry` | `TNeoMasonryLayout` | Grade estilo Pinterest |
| `Widget.Layout.AdaptiveSpanning` | `TNeoAdaptiveSpanningLayout` | Colunas adaptativas por largura máxima |
| `Widget.Layout.Staggered` | `TNeoStaggeredLayout` | Grade escalonada |
| `Widget.Layout.Aspect` | `TNeoAspectLayout` | Mantém proporção (aspect ratio) |

Todo `Widget.Layout.*` nasce com fundo transparente e fora do tema. `.Background.Color(...)` pinta um preenchimento quando o layout precisa de cor. `.Role.Primary` (ou `Main`, `Secondary`, `Accent`) coloca o layout no tema.

### Container simples (do app real)
```pascal
Widget.Layout.Simple('MapButtons')
   .Background.None.Done
   .Height(40)
   .Align.Top
   .Margins(24, 24, 24, 0)
   .Children([
      Widget.IconButton('MapMenu') /* ... */,
      Widget.CheckBox('MapGPS') /* ... */
   ]);
```

### Stack (linha/coluna)

`.Orientation` e `.Alignment` são pickers. O item escolhido devolve o `TNeoStackLayout` no mesmo passo, sem `.Done`.

- `.Orientation` — `Horizontal` (padrão), `Vertical`
- `.Alignment` — `Start` (padrão), `Center`, `Trailing`, `SpaceBetween`. Com tamanho fixo nos itens, `SpaceBetween` encosta o primeiro no início e o último no fim; o vão entre eles cresce com a altura (ou a largura) do stack.

```pascal
Widget.Layout.Stack('Toolbar')
   .Orientation.Horizontal
   .Alignment.Center
   .Spacing(8)
   .Align.Top
   .Height(56)
   .Children([ /* botões */ ]);
```

### Scroll (rolagem com inércia)
```pascal
Widget.Layout.Scroll('Conteudo')
   .ScrollVertical          // .ScrollHorizontal | .ScrollBoth
   .Friction(0.92)
   .ScrollBar.Side.Overlay.AutoHide(False).Done
   .Align.Client
   .Children([ /* itens longos */ ]);

Sem `.ScrollBar` o scroll não desenha indicador. `.Side` é a cápsula na borda; `.Classic` é o trilho. `.AutoHide` (padrão) some depois do gesto; `.AutoHide(False)` deixa visível. `.Done` volta ao scroll. O indicador vem antes de `.Align`. Arrastar a cápsula, ou o trilho no `.Classic`, rola o conteúdo. O toque nela não chega no controle que está atrás.
```

### Grids

`UniformGrid` — grade de N colunas iguais. Por padrão a célula é **quadrada** (altura = largura calculada).

- `.Columns(N)` — número de colunas (mín. 1).
- `.Spacing(S)` — vão entre células.
- `.ItemWidth(W)` — largura fixa da célula; `0` (padrão) calcula `(PropWidth - Spacing*(Columns-1)) / Columns`.
- `.ItemHeight(H)` — altura fixa da célula; `0` (padrão) usa a largura da célula (quadrado).

Métodos do layout (Columns / Spacing / ItemWidth / ItemHeight) vêm antes de `.Align` / `.Name`.

```pascal
{ Tiles quadrados (padrão) }
Widget.Layout.UniformGrid('Grade')
   .Columns(3)
   .Spacing(12)
   .Align.Client
   .Children([ /* cards */ ]);

{ Linha de botões: largura igual calculada, altura fixa }
Widget.Layout.UniformGrid('GridCategorias')
   .Columns(3)
   .Spacing(8)
   .ItemHeight(30)
   .Align.Top
   .Margins(12, 4, 12, 6)
   .Children([ /* IconTextButtons */ ]);

Widget.Layout.FlexFlow('Tags')
   .ItemSpacing(8).LineSpacing(8).AutoArrange(True)
   .Children([ /* chips */ ]);

Widget.Layout.Masonry('Galeria').Columns(2).Spacing(8).Children([ /* ... */ ]);
Widget.Layout.AdaptiveSpanning('Lista').MaxColumnWidth(320).Spacing(12).ItemAutoHeight(True);
```

## 2. Hierarquia: `Child` vs `Children`
- `.Child(widget)` — adiciona um filho (pode encadear vários `.Child`).
- `.Children([w1, w2, ...])` — adiciona um array de filhos.
- O **frame** também aceita `Children([...])` direto no `Create` (é um `TNeoWidget`):

```pascal
// No Create do frame:
Children([
   Widget.Map('MainMap'),
   Widget.Control('MapButtons'),
   Widget.Control('MapBottomBar')
]);
```

> ❗ Nunca use `.Parent(...)`. Sempre adicione o filho ao pai com `Child`/`Children`.

## 3. Barra de Navegação Inferior (`Widget.NaviBar`)
`Widget.NaviBar` (anônimo) retorna um **builder** (`TNeoNaviBarBuilder`). Cada botão pode rotear direto para um frame com `.Frame('NomeDoFrame')`.

```pascal
Widget.NaviBar
   .Height(64)
   .Radius(24)
   .Background.Color($FFFFFFFF).Done
   .Index.Background.Color($1A2196F3).Radius(16).Done.Done   // indicador do item ativo
   .AddButton
      .Icon.Name('home').Color($FF2196F3).Done
      .Text.Value('Início').FontSize(11).FontWeight.Medium.Done
      .Frame('HomeFrame')
      .Done
   .AddButton
      .Icon.Name('map').Color($FF2196F3).Done
      .Text.Value('Mapa').Done
      .Frame('MapFrame')
      .Done
   .StartIndex(0)
   .OnChange(
      procedure(aIndex: Integer)
      begin
         // reagir à troca de aba
      end)
   .Done;                  // .Done retorna o TNeoNaviBar
```

`.Icon.SelectColor` e `.Text.SelectColor` definem a cor só do botão ativo. `Null` usa `PropSelectIconColor` / `PropSelectTextColor` da barra e, se esses também forem `Null`, a cor de seleção do tema. Essa cor sai de `AppTheme.Data` no papel Primary, grupo `NaviBar` (`Items`, `SelectedItem`, `IndexSettings`, `Background`), do claro ou do escuro conforme `AppTheme.Mode`. `.Text.FontWeight` usa a mini-DSL `.Thin` / `.Light` / `.Normal` / `.Medium` / `.SemiBold` / `.Bold` / `.ExtraBold` / `.Black` e vale para o título daquele botão. `.Icon.Thickness` e `.Icon.StrokeColor` traçam o glifo: espessura 0 não desenha contorno; sem `.StrokeColor`, a cor do traço acompanha o preenchimento. `.Icon.Size` (`0..1`) escala o glifo. `.Icon.Margins` da NaviBar continua existindo e vira `1 - Size`.

`.Badge` desenha o selo que o botão já tem. Sem essa chamada o botão fica sem selo visível.

```pascal
.AddButton
   .Icon.Name('inbox').Done
   .Text.Value('Caixa').Done
   .Badge
      .Value(3)
      .Align.TopRight
      .MidOnBorder(False)
      .Color($FFE11D2E)
      .TextColor(TAlphaColors.White)
      .Size(18)
      .Done
   .Done
```

`Value('')` e `Value` inteiro `<= 0` ocultam. `.Align` usa a mini-DSL de cantos (`.TopLeft`, `.TopRight`, `.BottomLeft`, `.BottomRight`, etc.); o padrão do selo é canto superior direito. `MidOnBorder` (`True` por padrão) deixa metade do selo para fora do canto; `False` encosta o selo inteiro na borda de dentro. `Color` `Null` não trava o fundo: entra a cor do selo do item em `RolePrimary.NaviBar` e, se essa também for `Null`, `Badges` do papel do botão. `TextColor` `Null` segue o mesmo caminho. `Size` `0` deixa a altura de 24; a largura acompanha o texto e o raio vira metade da altura. O `.Badge` de `IconButton`, `TextButton` e `IconTextButton` repete essa mesma sequência.

`SetBadge` troca só o valor, no índice do `AddButton` (o mesmo de `SelectIndex`). Vale na barra e no `TNeoNaviBarFrame`. Índice fora da faixa não altera nada. Se o selo ainda não existir, a chamada cria.

```pascal
LBar.SetBadge(0, 4);
LBar.SetBadge(0, '');
```

> Para a versão nomeada/find-or-create, use `Widget.NaviBar('MinhaNav')` (retorna o `TNeoNaviBar`, não o builder).

### Navegação interativa por swipe horizontal (`TNeoNaviBarFrame`)
Quando os frames estão hospedados em um `TNeoNaviBarFrame` (ou `TNeoIDENaviBarFrame`), o usuário pode **arrastar horizontalmente o conteúdo para alternar entre as abas** (Windows, Android e iOS):

- **Habilitado por padrão:** use `.SwipeTabs(True)` / `.SwipeTabs(False)` para ativar ou desativar o gesto.
- **Arrasto inercial + limiar de 55%:** durante o arrasto, o frame atual e o vizinho deslizam acompanhando o dedo; ao soltar, a projeção de velocidade (inércia) decide se a troca conclui (>= 55% da largura do viewport) ou retorna suavemente à aba atual.
- **Indicador e cores sincronizados em tempo real:** à medida que o frame é arrastado, `TNeoNaviBar.SetIndicatorProgress(aProgress)` move a cápsula/indicador de forma contínua e interpola as cores de **ícone e texto** entre o item de origem (cor selecionada → cor normal) e o item de destino (cor normal → cor selecionada).
- **Convivência com scroll vertical e carrosséis (`INeoTouchAxis`):** o `TNeoTouchManager` negocia o eixo do gesto — arrastos verticais vão para `TNeoScroll` / `TNeoDataCardList`; arrastos horizontais dentro de `TNeoDataCardHorizontalList` ou `TNeoCarousel` pertencem ao filho, enquanto fora deles são assumidos pelo `TNeoNaviBarFrame`.
- **Culling automático:** durante o arrasto e a animação de acomodação, apenas os frames visíveis no viewport ficam com `Visible = True` para manter 60/120 fps constantes.

### Outras navegações Material 3
- `Widget.NavigationBar` (builder via `BeginConfig`) — navigation bar M3.
- `Widget.NavigationRail` — trilho lateral (tablets/desktop).
- `Widget.NavigationDrawer` — gaveta lateral.
- `Widget.FloatingToolbar`, `Widget.FabMenu` — toolbar flutuante / menu FAB.

## 4. Carrossel (`Widget.Carousel`)

Galeria horizontal Material 3 (keylines). Itens podem ser **imagem**, **vídeo** ou **áudio**.

```pascal
TNeoMediaType  = (mtImage, mtVideo, mtAudio);
TNeoMediaKinds = set of TNeoMediaType;
```

### API de mídia

| Método | Comportamento |
|---|---|
| `AddImage` / `AddVideo` / `AddAudio` | Adiciona item tipado |
| `Image` / `Image(i)` | Preview visual: foto, `*_thumb.jpg` do vídeo, ou placeholder de áudio gerado pelo carousel |
| `ImageSource(i)` | Path em disco da preview (foto ou thumb); `''` no áudio |
| `Video` / `Audio` (+ overload índice) | Path do arquivo; `''` se o tipo não bater |
| `SelectionIsImage/Video/Audio` / `SelectionType` | Tipo do índice focal — **não** use `Assigned(Image)` |
| `LoadFolder(path).Images.Videos.Done` | Carrega extensões pedidas (`.Images`, `.Videos`, `.Audios`, `.All`, `.StartWith(...)`); vídeo usa companion `arquivo_thumb.jpg` |
| `LoadImagesFromFolder` | Wrapper → só `[mtImage]` |

Eventos (`OnIndexChange`, `OnItemClick`, …) permanecem iguais. Play de vídeo/áudio fica no **palco** (`VideoPlayer`/`AudioPlayer` + `MediaControl`), não no strip.

### VideoPlayer — aspect, zoom e rotação do aparelho

```pascal
Widget.VideoPlayer('StageVideo')
   .ScaleFit                    // letterbox; também ScaleFill / ScaleStretch (todas as plataformas)
   .FollowDeviceRotation        // Android/iOS: conteúdo segue Hardware.ScreenRotation (UI locked)
   .MinZoom(1).MaxZoom(8)       // Android/iOS: pinça/pan; Windows: ignorado por enquanto
   .Align.Client
   .Visible(False);

{ Override manual (desliga FollowDeviceRotation) — Android/iOS: }
Widget.VideoPlayer('StageVideo').ContentRotation.Deg90;

{ Reset zoom/pan ao trocar mídia: }
Widget.VideoPlayer('StageVideo').Reset.Source(LPath);
```

`FollowDeviceRotation` usa o mesmo `Hardware.ScreenRotation` da Camera (Android/iOS). No Windows, por enquanto só **ScaleFit/ScaleFill** — zoom e rotação por sensor são no-op. No hide do frame, chame `.FollowDeviceRotation(False)`.

### Thumb de vídeo (câmera)

Ao gravar, a câmera gera companion `video_thumb.jpg` ao lado do `.mp4`/`.avi` (`TNeoMediaPaths.VideoThumbPath`).

### Exemplo (galeria)

```pascal
Widget.Carousel('CarouselMedia')
   .BeginConfig
      .CenterBrowse
      .OnIndexChange(
         procedure(aIndex: Integer)
         begin
         if Widget.Carousel('CarouselMedia').Video(aIndex) <> '' then
            { palco VideoPlayer + MediaControl }
         else if Widget.Carousel('CarouselMedia').Audio(aIndex) <> '' then
            { palco placeholder + AudioPlayer }
         else
            Widget.ImageViewer('Stage').LoadFromSkImage(
               Widget.Carousel('CarouselMedia').Image(aIndex));
         end)
      .Done;
```

## 5. Listas de alta performance e Title Bar
- **Listas longas com dados**: use `TNeoDataCardList` (`Widget.DataCardList`). Veja `08_datacards_and_lists.md`.
- **Barra de título do frame**: veja `01_forms_and_routing.md` (builder `TitleBar`).

## Resumo
- Posicione com `Align` + `Margins`.
- Agrupe com `Widget.Layout.*` e monte hierarquia com `Child`/`Children`.
- Navegação inferior com `Widget.NaviBar` (roteia por `.Frame('...')`).


## Unified Back Navigation (`TNeoTitleBar` / `TNeoMainForm` / `TNeoNaviBarFrame` / `TNeoStepIndicator`)
- **Priority chain** (`TNeoMainForm.HandleAppBack`):
  1. Top `INeoDialogFrame` (if `AppTitle.Back.CancelWait = True`) -> hides dialog.
  2. Active frame `INeoBackHandler.HandleBack` (`TNeoFrameBase.OnBack`, visible child `TNeoStepIndicator`, or `TNeoNaviBarFrame` active tab + own `BackBehavior`).
  3. `TNeoFrameManager.PopFrame` (never pops `RootFrameName` / `AppFrames.Main`).
  4. Root exit (`AppTitle.Back.ExitMode`: `beNone`, `beImmediate`, `beDoubleTap`, `beConfirm`).
- **`TNeoMainForm` `AppTitle.Back` settings**: `HandleAndroidBack` (`vkHardwareBack`, default `True`), `HandleWindowsEsc` (`vkEscape`, default `True`), `AutoHideOnRoot` (default `True`), `ExitMode` (default `beNone`), `ExitConfirmMessage`, `ExitDoubleTapMessage`, `CancelWait`.
- **Per-component `BackBehavior` mini-DSL**:
  - `TNeoNaviBarFrame` / `TNeoNaviBarFrameBuilder`: `.BackBehavior.PopFrame` (default) / `.StepPrevious` / `.BackToFirst`.
  - `TNeoStepIndicator`: `.BackBehavior.StepPrevious` (default) / `.BackToFirst` / `.PopFrame`.
- **Custom frame interception**: `TNeoFrameBase.OnBack(TFunc<Boolean>)` (return `True` to consume).
