# Controles Padrão (Standard Controls)

O NeoUI substitui todos os controles nativos do Delphi FMX. Em vez de instanciar componentes e configurar propriedades pelo Object Inspector, a filosofia do NeoUI é criar e configurar **por código** usando **Fluent Interfaces** e a fábrica universal `Widget`. O widget visual suporta a interface da DSL que ele já expõe (`INeoDSL` + a família ou a classe sem `TNeo`), e isso não acrescenta método fluente.

> Fonte de verdade deste documento: `NeoUI.Buttons.pas`, `NeoUI.Text.pas`, `NeoUI.CoreText.pas`, `NeoUI.Edit.pas`, `NeoUI.CheckBox.pas` (em `c:\delphi\NeoUI`) e o app real `uMainFrame.pas`.

## A Fábrica Universal (`Widget`) e o Poder do Nome
Adicione apenas **`NeoUI.Widget`** ao `uses`. A classe estática `Widget` cria todos os componentes.

- `Widget.Componente` → cria uma nova instância (**anônima** — preferida).
- `Widget.Componente('Nome')` → **find-or-create** no registro **global do App**: se já existir esse nome, retorna a instância existente; senão cria e nomeia.

> ⚠️ **Nomeie só o que for referenciado depois.** Diferente de FMX/VCL, o nome não fica preso ao pai — é global. Nomear labels/botões “só para organizar” causa colisão entre telas.  
> Exemplo legítimo: ícones da câmera (`TakePhoto`, `BtnCameraSwitch`) que precisam rotacionar com a inclinação do aparelho.  
> Nas **Eggs (IDE)**, nomes iguais em pais diferentes: use `ClassePai.NomeFilho` (ex.: `Widget.IconButton('CameraFrame.TakePhoto')`). Ver `15_widget_catalog.md` e `18_ide_eggs.md`.

Para atualizar um controle **já nomeado** de propósito:

```pascal
Widget.Text('lblTitulo').Caption('Novo Valor');
```

## ⚠️ Convenções de fluência (válidas para TODOS os widgets)
Estes métodos vêm de `TNeoCoreControl` / `TNeoClickableWidget` e existem em quase todos os widgets:

- Posição/tamanho: `.Align.Top` / `.Align.Client` / `.Align.Left` (o lado devolve quem abriu o `.Align`), `.Margins(all)` ou `.Margins(left, top, right, bottom)`, `.Width(n)`, `.Height(n)`, `.Size(w,h)`, `.Visible(bool)`, `.CornerRadius(n)`. `.Align.Top` continua válido.
- Hierarquia: `.Child(widget)`, `.Children([w1, w2, ...])`. **Não existe `.Parent(...)` fluente** — use `Child`/`Children` no pai.
- Fundo/borda/sombra (builders, sempre fechados com `.Done`): `.Background.Color(c).CornerRadius(n).Done`, `.Background.None.Done`, `.Border.Width(n).Color(c).Done`, `.Shadow...Done`. `.Background.GradientRadial(c1, c2, cx, cy)` usa `cx` e `cy` de 0 a 1; o degradê vai desse centro até o canto mais distante do controle. `.Background.GradientLinear(c1, c2, angulo)` percorre o controle no ângulo informado.
- Tema: `.Theme.Ignore.Done` (ignora o tema e deixa você pintar manualmente), `.UseThemeBackground(False)`.
- Clique: `.OnClick(...)` (ver abaixo).
- Tamanho: `.OnResize(procedure begin ... end)`. `TProc` sem parâmetros. Dispara quando a largura ou a altura mudam mais de 1 unidade (`SetBounds`). Mudar a altura de um `TNeoCard` dentro da lista reagenda o slot uma vez, para a lista não devolver a altura antiga no frame seguinte. O retorno é `TNeoCoreControl`: métodos do widget (`.Caption`, `.OnClick`, `.Placeholder`) vêm **antes**; `.Align` / `.Name` podem vir depois.
- Filhos: `.OnChild(procedure begin ... end)` dispara depois de cada `.Child` que realmente entrou na árvore. `.OnChildren(procedure begin ... end)` dispara uma vez depois de `.Children([...])`, sem chamar `OnChild` por item. Registre o callback **antes** de `.Child` / `.Children`. O retorno é `TNeoCoreControl`.

```pascal
Widget.Text
   .Caption('Status')
   .OnResize(procedure begin
      end)
   .Align.Client;

Widget.Layout.Simple
   .OnChild(procedure begin
      end)
   .OnChildren(procedure begin
      end)
   .Child(Widget.Text.Caption('Um'))
   .Children([
      Widget.Text.Caption('Dois'),
      Widget.Text.Caption('Três')
   ]);
```

### Enum `TNeoAlign` (escopo obrigatório)
`TNeoAlign = (None, Top, Bottom, Left, Right, MostTop, MostBottom, MostLeft, MostRight, Client, Contents, Center, VertCenter, HorzCenter)`.

> ❗ Use **`TNeoAlign.Top`**, e **não** `TAlignLayout.Top` (FMX). São coisas diferentes.

### TitleText e IconTitleText
`Widget.TitleText` empilha título e subtítulo. `Widget.IconTitleText` faz o mesmo com um ícone à esquerda. O texto usa `.TitleCaption` e `.SubtitleCaption`. `.Description` e `.MessageText` são o subtítulo. O estilo vem de `Typography.Title` e `Typography.Subtitle`.

O ícone do IconTitleText é `.Icon.Name('Home').Size(0.80).Done` e devolve o controle. Sem cor travada, o glifo lê `Icons.Text` (fill, stroke, espessura e tamanho).

```pascal
Widget.IconTitleText
   .Icon.Name('Home').Done
   .TitleCaption('Título')
   .SubtitleCaption('Subtítulo');
```

## 1. Botões
O NeoUI tem três classes de botão na fábrica:

| Fábrica | Classe | Para quê |
|---|---|---|
| `Widget.IconButton` | `TNeoIconButton` | Apenas ícone |
| `Widget.TextButton` | `TNeoTextButton` | Apenas texto |
| `Widget.IconTextButton` | `TNeoIconTextButton` | Ícone + texto |

Arrastar o dedo para fora do botão solta o pressionado e o clique não dispara. O mesmo vale se o gesto passar a ser rolagem.

O papel padrão é Primary e o visual é `Buttons` desse papel (`Normal`, `Hover`, `Pressed`, `Focused` e `Disabled`). O raio fica em `Background.Radius` de cada estado. `.Accent` só troca o papel para Accent; `.Accent(False)` devolve o papel para Primary. `.Role.Main`, `.Role.Secondary` e `.Role.Accent` trocam o papel do mesmo jeito. Sem `.Icon.Color`, o ícone sai do estado visível (`Buttons.Normal`, `Hover`, `Pressed`, `Focused` ou `Disabled`). No papel Accent, se o preenchimento desse estado estiver `Null`, o ícone fica branco.

### Superpoderes do `OnClick`
`.OnClick(...)` aceita três formatos:
- `TProc` — `procedure begin ... end`
- `TProc<TObject>` — `procedure(Sender: TObject) begin ... end`
- `TNotifyEvent` — método `procedure(Sender: TObject) of object`

Atalhos diretos (sem escrever procedure):
- `.PublishMessageOnClick('COMANDO', Payload)` — publica no PubSub ao clicar.
- `.ClickOpen('NomeDoFrame')` — abre um frame ao clicar.

### Ícone e texto: builders aninhados
- `TNeoIconButton`/`TNeoIconTextButton`: o ícone é configurado por `.Icon.Name('nome').Color(c).Size(0.80).Done` **ou** pelo atalho `.IconName('nome')`. `.Size` é a escala de `0` a `1` do glifo dentro do botão. `.Margins` do botão continua sendo a margem de layout.
- `TNeoTextButton`/`TNeoIconTextButton`: o texto é `.Caption('texto')` (atalho) **ou** `.Text.Font.Size(...).Weight.Bold.Done.Done` (builder de estilo).
- `TNeoIconTextButton`: posição do texto em relação ao ícone — `.TextAlign.Left` / `.Right` / `.Top` / `.Bottom` (sem enumerado; devolve o botão, como `.Align.Top`).

> ❗ `TNeoTextButton` **não tem** `.Text('string')` nem `.Icon('nome')`. Use `.Caption(...)` para o texto. Ícones só em `IconButton`/`IconTextButton`.

### Badge do botão

`.Badge` em `IconButton`, `TextButton` e `IconTextButton` usa a mesma sequência da NaviBar: `.Value`, `.Align`, `.MidOnBorder`, `.Color`, `.TextColor`, `.Size`, `.Done`. O `.Done` devolve `TNeoButtonBase`, então `.Icon`, `.Caption` e `.Spacing` vêm antes.

```pascal
Widget.IconTextButton
   .Icon.Name('inbox').Done
   .Caption('Caixa')
   .Badge
      .Value(3)
      .Align.TopRight
      .MidOnBorder(False)
      .Color($FFE11D2E)
      .TextColor(TAlphaColors.White)
      .Size(18)
      .Done
   .Align.Left;
```

`Value('')` e `Value` inteiro `<= 0` ocultam. `.Align` oferece a mini-DSL de cantos (`.TopLeft`, `.TopCenter`, `.TopRight`, `.CenterLeft`, `.Center`, `.CenterRight`, `.BottomLeft`, `.BottomCenter`, `.BottomRight`); o padrão é canto superior direito. `MidOnBorder` (`True` por padrão) deixa metade do selo para fora do canto; `False` encosta o selo inteiro na borda de dentro. `Color` `Null` usa o selo do estado do botão e, se esse também for `Null`, `Badges` do papel do botão. `TextColor` `Null` segue o mesmo caminho para a cor do texto. `Size` `0` deixa a altura de 24; a largura acompanha o texto e o raio vira metade da altura. `.Background` e `.Text` continuam disponíveis para fundo e estilo além desses atalhos.

### Exemplo real (do `uMainFrame.pas`)
```pascal
uses NeoUI.Widget;

// IconButton com fundo arredondado e clique
// .Icon.Color trava a cor; sem isso o ícone segue o estado do botão
Widget.IconButton('MapMenu')
   .Icon.Name('Menu').Color(TAlphaColors.Gray).Size(0.80).Done
   .OnClick(ShowMenu)                                     // método de objeto (TNotifyEvent)
   .Background.Color(TAlphaColors.White).CornerRadius(20).Done
   .Align.Left
   .Width(40)
   .Margins(0, 0, 12, 0);

// IconTextButton com texto + atalho de PubSub no clique
Widget.IconTextButton
   .Icon.Name('microphone-off').Color(TAlphaColors.Gray).Size(0.80).Done
   .Text.Font.Weight.Medium.Done.Done
   .Caption('Gravar Audio')
   .TextAlign.Right
   .Background.Color(TAlphaColors.White).CornerRadius(6).Done
   .OnClick(
      procedure
      begin
         // TProc simples
      end)
   .PublishMessageOnClick('CMD_DOWNLOAD', 'arquivo.db')
   .Align.Top;
```

### Lendo o estado de um botão de ícone
```pascal
if Widget.IconButton('TipoNavi').PropIcon.PropName = 'compass-off-outline' then
   Widget.IconButton('TipoNavi').Icon.Name('compass-outline').Done;
```

## 2. Textos e Labels (`TNeoText`)
Substitui o `TLabel`. O estilo do texto fica num **builder** acessado por `.Text` (`TNeoTextDefBuilder`), e o conteúdo por `.Caption('...')`.

> ⚠️ **Ordem da cadeia (erro comum):** `.Text....Done` → `.Caption(...)` → `.AutoWidth` (opcional) → só então `.UseTheme(...)` / `.Align.Top`.  
> Errado: `.Done.UseTheme(False).Caption(...)` → `E2003 Undeclared identifier: 'Caption'`.  
> `TAlphaColor` exige `System.UITypes` no `uses`.

### Métodos reais do builder de texto (`TNeoTextDefBuilder`)
No builder de texto: `Text(s)`, `TextLength(single)`, `WordWrap(bool)`, `MaxLines(int)`, `Font`, `Align`, `Trimming` e `Done`. `LengthAdjust` não faz parte da DSL.

`.Font` abre a fonte e volta com `.Done`: `Family(s)`, `Size(single)`, `Color(TAlphaColor)`, `Weight(inteiro)` e os pickers `Weight` e `Style`. `Weight.Thin` / `Light` / `Normal` / `Medium` / `SemiBold` / `Bold` / `ExtraBold` / `Black` voltam à fonte. `Style.Upright` / `Italic` / `Oblique` também. Ctrl+Shift+I com o cursor dentro de `.Font` … `.Done` abre o expert de fonte e regrava só esse bloco. Ctrl+Shift+I dentro de `.Text` … `.Done`, fora do `.Font` interno, abre o expert de texto (alinhamento, quebra, corte, máximo de linhas, TextLength e a fonte) e regrava o bloco. `.Align.HorizontalLeading` / `HorizontalCenter` / `HorizontalTrailing` / `VerticalLeading` / `VerticalCenter` / `VerticalTrailing` voltam ao texto; os dois eixos são duas chamadas. `.Trimming.None` / `Character` / `Word` voltam ao texto.

`Font.Weight(800)` usa a escala do SVG/CSS e escolhe o peso mais próximo:

| Valor | Peso |
|---|---|
| 100 | Thin |
| 200 | ExtraLight |
| 300 | Light |
| 400 | Normal |
| 500 | Medium |
| 600 | SemiBold |
| 700 | Bold |
| 800 | ExtraBold |
| 900 | Black |
| 1000 | ExtraBlack |

`TextLength(228)` abre ou fecha o espaço entre as letras até a linha ocupar essa largura, sem esticar o desenho da letra. `TextLength(0)` desliga o ajuste. O que não cabe na caixa é cortado com `.Trimming.None` / `.Character` / `.Word`.

O `TextLength` não altera o `Width` do widget. Ele só define a largura da linha. O `Width` é a caixa: `Align.HorizontalLeading` encosta a linha na esquerda, centro e direita alinham essa linha dentro da caixa. Se a caixa for mais estreita que o `TextLength` e não houver `WordWrap`, a linha continua medida nessa largura, mas o desenho é recortado no retângulo do `TNeoText`. Com `WordWrap`, a linha já ajustada pode quebrar no `Width`. `AutoWidth` faz o widget acompanhar a largura do texto.

`.AutoFontSize(True)` ou `.AutoFontSize(min, max)` — reduz o `FontSize` até o texto caber na área do controle. Com `.WordWrap(True)` (e/ou quebras `#10` no caption), a medição usa largura + altura do parágrafo (texto pode empilhar em 2+ linhas antes de encolher a fonte).

### Exemplo real
```pascal
Widget.Text('Rodovia')
   .Theme.Ignore.Done
   .Text.Font.Size(18).Color($FF000000).Weight.SemiBold.Done.Align.VerticalCenter.Align.HorizontalLeading.Done
   .Caption('BR-116')
   .Align.Top
   .Height(40)
   .Margins(24, 0, 24, 0);

Widget.Text('Servico')
   .Text.Text('SERVIÇO').Font.Family('Montserrat').Weight(800).Size(42).Color($FF000000).Done
      .Align.HorizontalLeading.TextLength(228).Done
   .Width(228)
   .Height(48);
```

> Para cores, use literais hex (`$FF000000`), `TAlphaColors.Black`, ou `NeoTheme.Role.Primary.Panels.Primary.Background.Color` (`uses NeoUI.Theme`).

## 3. Ícone solto (`Widget.Icon` → `TNeoCoreIcon`)
```pascal
Widget.Icon.Icon.Name('speedometer').Color($FF64748B).Size(0.80).Done.Align.Right;
Widget.Icon.Icon.Name('ArrowLeft').Angle(90).Color($FF64748B).Done; // ícone rotacionado
```

## 4. Campos de Entrada (`TNeoEdit`)
`Widget.Edit` cria um `TNeoEdit`. Os métodos fluentes **diretos** (confirmados em `NeoUI.Edit.pas`):

| Método | Descrição |
|---|---|
| `.Text(s)` | Define/lê o valor |
| `.TextPrompt(s)` | Título do prompt. Devolve o Edit. O lugar continua em `.Prompt.Inner`, `.Prompt.Inside` ou `.Prompt.Above` |
| `.TextHint(s)` | Dica da linha do cursor, só com o campo vazio. Devolve o Edit |
| `.Prompt.Inner` | Lugar do título, na raiz do Edit. Some em fade quando há valor. O lado devolve o Edit, sem `.Done` |
| `.Prompt.Inside` | Lugar do título, na raiz do Edit. Sobe para baixo da borda quando há valor. O lado devolve o Edit, sem `.Done` |
| `.Prompt.Above` | Lugar do título, na raiz do Edit. Sobe sobre a borda quando há valor. O traço abre um vão na cor do fundo, na largura do título, para o texto não ser cortado. O lado devolve o Edit, sem `.Done` |
| `.PrefixIcon(nome)` | Atalho: só o nome do ícone à esquerda |
| `.PrefixIcon.Name(n).Size(s).Color(c).Done` | DSL completa do ícone à esquerda (também em `.Decoration.PrefixIcon`). `.Size` é `0..1` |
| `.SuffixIcon(nome)` | Ícone à direita (só o nome) |
| `.InputType.Phone` | Tipo de teclado. O lado devolve o Edit, sem `.Done` |
| `.Mask(s)` | Máscara de dígitos. `#` é um dígito; o resto entra sozinho. Vazio desliga |
| `.Currency` | Monetário com `#,##0.00`, digitação de calculadora e texto à direita |
| `.Currency(mascara)` | O mesmo, com outra máscara americana (`##,###,##0.00`) |
| `.MaskedText` | Texto como aparece no campo |
| `.Password(bool)` | Mascara o texto |
| `.UpperCase` | Força maiúsculas na digitação, na colagem e em `.Text`. Sem argumento liga. `.UpperCase(False)` desliga. O padrão é desligado. Não é um lado de `.InputType`. Chame antes de `.Theme`, `.Background`, `.Border`, `.Align` e `.Name` |
| `.MaxLength(n)`, `.ReadOnly(bool)` | |
| `.Multiline(bool)`, `.MinLines(n)`, `.MaxLines(n)`, `.AutoHeight(bool)` | Multilinha. `.WordWrap` só quebra na pintura. O valor só recebe quebra de linha no Enter ou quando o texto atribuído já traz essa quebra |
| `.OnChange(TNotifyEvent)` **ou** `.OnChange(TProc<TObject>)` | Mudança de texto |
| `.Decoration` | Builder avançado (label, ícone, cores do contorno) |
| `.Decoration.ColorFocus(c)` / `.ColorUnfocus(c)` | Cor do contorno com e sem foco. Só existem na decoração; sem elas o contorno segue o tema |

Os textos do campo ficam em `.Decoration`, cada um com `.Caption`, `.Text` (fonte) e `.Theme` (papel daquele texto). `.TextPrompt(s)` e `.TextHint(s)` gravam só o texto e devolvem o Edit. O papel devolve o texto. O `.Done` do texto devolve a decoração. O `.Done` da decoração devolve o Edit.

O `.Theme` do Edit liga o tema e a elevação. O papel do campo é `.Role`. Fundo, contorno, fonte, prompt, hint e ícones saem de `Edits` desse papel (`Unfocused`, `Focused`, `Warning`, `Error`, `Disabled`). `.Theme('Nome')` copia o tema de outro controle já nomeado e devolve o Edit. `.Decoration('Nome')` copia a decoração de outro Edit e devolve o Edit; o `.Decoration` seguinte troca só o `Caption` e o que for escrito de novo. Nome inexistente levanta exceção.

```pascal
Widget.Edit
   .Role.Primary
   .Decoration
      .Prompt.Caption('Nome').Theme.Secondary.Done
      .Hint.Caption('Digite o nome').Done
      .Done
   .Theme.Done
```

`.Warning(True)` usa o estado `Edits.Warning` do papel. Sem `.Role`, o papel é Primary.

- `.Decoration.Prompt` (ou `.TextPrompt`) é o texto do título. `.Decoration.Hint` é o texto da linha do cursor, só com o campo vazio.
- O lugar desse título não fica na decoração. É `.Prompt.Inner`, `.Prompt.Inside` ou `.Prompt.Above` na raiz do Edit. Não existe `.PromptType(TNeoPromptType.ptInner)` nem `.Decoration.PromptType(...)`. Os valores do enumerado, só na leitura, são `ptInner`, `ptInside` e `ptAbove`.
- Só o título: vazio, ele fica na linha do cursor, com a fonte e a cor do Prompt. Ao digitar, anima para o lugar escolhido. `Inner` some em fade, `Inside` fica abaixo da borda, `Above` fica sobre a borda e abre um vão no traço na cor do fundo. Se o Edit já nasce com texto, o título já está nesse estado final, sem animar.
- Só o Hint: não há título. O Hint aparece na linha do cursor só com o campo vazio e some em fade ao digitar. Não sobe.
- Os dois: o título fica sempre no lugar final, sem animar, mesmo com o campo vazio. O Hint segue a regra de cima. Em `.Prompt.Inner`, o lugar final com texto é o título invisível, então só o Hint aparece no vazio.
- `.Help` é uma linha abaixo da borda, fora da área de digitação.
- `.Error` ocupa o lugar do Help e liga o estado `Edits.Error`.

`.Decoration.Prompt.Theme.Primary` (também `Main`, `Secondary`, `Accent`) escolhe o papel daquele texto e continua atualizando no claro/escuro. A cor vem de `Typography.Body` do papel escolhido. `.Decoration.Text.Font.Size`, o peso, `Style.Italic` / `Style.Upright` e `.Font.Color` travam só o que foi escrito. Sem tom no fragmento, prompt, hint, ajuda e erro usam as cores de `Edits` do papel do Edit.

No Windows, com o campo vazio, o editor usa a fonte, o peso e a cor do texto da linha do cursor (Hint, ou Prompt quando não há Hint). Com valor, usa a fonte de `Edits.Font` do papel, ou `Typography.Body` quando a família do edit está vazia, salvo o campo travado em `.Decoration.Text`. No Android e no iOS a fonte nativa não muda: Hint e Prompt continuam no Skia. O furo é o mesmo retângulo do editor nativo (`GetNativeEditorRect`), com cantos retos. O raio do Edit não entra nesse furo, senão o overlay cobre as letras. O texto da linha do cursor é pintado por cima do furo enquanto o campo está vazio. O Prompt já na posição final fica fora do furo.

> Não existem `.PlaceHolder`, `.Icon`, `.KeyboardType` nem `.PromptType(TNeoPromptType.ptInner)`. O texto do título é `.Decoration.Prompt` ou `.TextPrompt`. O lugar é `.Prompt.Inner`, `.Prompt.Inside` ou `.Prompt.Above` na raiz do Edit. O texto vazio da linha do cursor é `.Decoration.Hint`. O ícone é `.PrefixIcon`. O teclado é `.InputType`.

`.PrefixIcon` sem argumento abre a mesma DSL de `.Icon`: `.Name`, `.Color`, `.Thickness`, `.StrokeColor`, `.Size`, `.Angle`, `.Flip` / `.FlipHorizontal` / `.FlipVertical`. `.Done` devolve o `TNeoEdit`. `.Size` (`0..1`) escala o glifo dentro do espaço de 24 px à esquerda do texto. Não há `.Margins` nem `.StrokeWidth` nesse builder. Prefixo e sufixo usam o `Icon` do estado visível de `Edits` (desabilitado, erro, aviso, focado, repouso): preenchimento, traço, espessura e tamanho. No prefixo, `.Color`, `.StrokeColor`, `.Thickness` e `.Size` travam o que foi escrito. O sufixo só tem o nome, então o tema cobre o resto. `.PrefixIcon('person')` continua só com o nome. A mesma DSL existe em `.Decoration.PrefixIcon`; nesse caso o `.Done` volta à decoração, e um segundo `.Done` volta ao Edit. Chame `.PrefixIcon` antes de `.Align` / `.Name`.

No editor, Ctrl+Espaço lista os ícones dentro de `.PrefixIconName('`, `.PrefixIcon('` e `.PrefixIcon.Name('`. Ctrl+Shift+I no bloco `.PrefixIcon` … `.Done` abre o mesmo assistente de `.Icon` e regrava o bloco como `.PrefixIcon`.

`.InputType` abre o picker e o lado devolve o Edit. Os lados são `Text`, `Number`, `Phone`, `Email`, `Url`, `Password`, `NumberDecimal`, `NumberSigned`, `MultiLine`, `Date`, `Time` e `DateTime`, sem o prefixo `it`. Não há `.Done`. A leitura continua em `.PropInputType`. `.UpperCase` não entra nessa lista: convive com qualquer teclado e a leitura é `.PropUpperCase`. Date, Time e DateTime continuam sem digitação.

`.Prompt`, na raiz do Edit, abre o picker do lugar do título e o lado devolve o Edit. Os lados são `Inner`, `Inside` e `Above`, sem o prefixo `pt` e sem `.Done`. Não fica em `.Decoration`. A leitura continua em `.PropPromptType`.

`.Mask('###.###.###-##')` formata enquanto a pessoa digita. `#` reserva um dígito. Qualquer outro caractere da máscara entra sozinho, inclusive os que vêm antes do primeiro `#`: `.Mask('(##)#####-####')` mostra `(48)99699-908`. Com o campo vazio, esses literais não aparecem. Dígito além da quantidade de `#` é descartado. Letra no lugar de `#` também. Máscara vazia desliga o recurso. Em `.Multiline` a máscara não se aplica.

`.Text` e `PropText` ficam só com os dígitos (`12345678901`). `.MaskedText` devolve o que está na tela (`123.456.789-01`). `.Text('123.456.789-01')` e `.Text('12345678901')` gravam o mesmo valor cru. `OnChange` continua avisando o Edit; quem lê `.Text` recebe os dígitos. Com o editor ainda aberto, `.Text` lê esses dígitos do que está na tela. O cursor fica no fim do texto exibido. Apagar no meio reformata e o cursor volta ao fim. Sem foco, o campo pinta `.MaskedText`. A faixa de help e o vazio continuam olhando o valor cru.

`.MaxLength`, se for menor que a quantidade de `#`, limita os dígitos. O limite enviado ao editor nativo é o tamanho da exibição, para a forma mascarada caber.

`.Currency` liga a digitação de calculadora, alinha à direita e usa a máscara `#,##0.00`. `.Currency('##,###,##0.00')` troca o modelo. A máscara é americana: `,` é milhar, `.` é decimal, `#` é dígito opcional e `0` aparece mesmo zerado. As casas decimais são a quantidade de `#` e `0` depois do ponto. A tela troca esses sinais pelos do computador. No Brasil, `1.234,56`. Nos Estados Unidos, `1,234.56`.

A digitação entra pela direita e as casas decimais permanecem. Vazio mostra `0,00` e `.Text` é `''`. Digitar `1` mostra `0,01` e `.Text` é `1`. Digitar `5` mostra `0,15` e `.Text` é `15`. Digitar `0` mostra `1,50` e `.Text` é `150`. O valor em moeda é esse inteiro dividido por 10 elevado às casas. Apagar tira o último dígito. Dígito além dos `#` e `0` da parte inteira é descartado. Sem `.Currency`, o texto continua à esquerda.

`SetFocus` passa pelo `TouchManager`. O Edit que estava focado recebe `KillFocus`, solta o teclado e deixa de aceitar as teclas. Chamar `SetFocus` de novo no mesmo Edit não repete esse ciclo.

`FocusNext` e `FocusPrior` estão em `TNeoFocusedWidget`, então o Edit herda os dois. Eles leem a tela inteira e montam a lista de quem herda `TNeoFocusedWidget`, está visível, habilitado, com `CanFocus` ligado, `TabStop` ligado e ancestrais visíveis. O `HitTest` desligado enquanto o editor interno está aberto não tira o campo da lista. A ordem é a posição na tela: faixas de 32 px a partir do topo e, na mesma faixa, da esquerda para a direita. O próximo do último é o primeiro. O anterior do primeiro é o último. No Windows, Tab chama `FocusNext` e Shift+Tab chama `FocusPrior`, também no multiline; a tecla não entra no texto. `.TabStop(False)` tira o widget da lista.

Chame `.Mask`, `.Currency` e `.InputType` antes de `.Theme`, `.Background`, `.Border` e `.Name`.

```pascal
Widget.Edit('CPF')
   .Mask('###.###.###-##')
   .InputType.Number

Widget.Edit('Valor')
   .Currency
   .InputType.Number
```

`.InputType.Date`, `.InputType.Time` e `.InputType.DateTime`: sem digitação — o Edit fica read-only, mostra ícone (calendário/relógio) e abre o picker nativo do SO (`IFMXPickerService`). Use `.DateTimeValue(...)` / `.PropDateTime` para ler/gravar o valor.

### Exemplo
```pascal
Widget.Edit('edtNome')
   .Prompt.Above
   .InputType.Text
   .Decoration
      .PrefixIcon.Name('person').Size(0.80).Done
      .Prompt
         .Caption('Nome completo')
         .Text.Font.Size(12).Weight.SemiBold.Done.Done
         .Theme.Focused
         .Done
      .Hint
         .Caption('Digite seu nome...')
         .Done
      .Done
   .Align.Top
   .Margins(16, 8, 16, 0)
   .OnChange(
      procedure(Sender: TObject)
      begin
         // Widget.Edit('edtNome').Text retorna o valor atual
      end);
```

## 5. CheckBox / Switch / Radio (`TNeoCheckBox`)
`Widget.CheckBox` cria um `TNeoCheckBox`. Nasce sem borda de tema. Um único componente assume vários formatos via métodos `As...`:

`AsCheck`, `AsCheckBox`, `AsCheckCircle`, `AsRadioButton`, `AsSwitch`, `AsSwitchSquare`, `AsTrack`, `AsTrackSquare`, `AsDot`, `AsIcon`, `AsPill`.

Estado e eventos (reais):
- `.Checked(aValue: Boolean = True)` — método fluente para marcar (default `True`, então `.Checked` marca).
- `IsChecked` — **propriedade** de leitura/escrita (`Widget.CheckBox('x').IsChecked`).
- `.OnChange(TNotifyEvent)` **ou** `.OnChange(TProc<TObject>)` — **sem** parâmetro `Checked`; leia `IsChecked` dentro do callback.
- `.Text(s)` e estilo de texto via `.TextSettings...Done`.
- Cores via `.Appearance.ColorChecked(c).ColorThumb(c).Done`. Sem cor travada, caixa, marca e trilho saem de `Bars.Toggle` do papel. Se essa cor estiver `Null`, usam o fundo de `Buttons` do papel Accent. `.Error(True)` pinta a caixa com `Edits.Error`. O texto segue `Typography.Body`.

### Exemplo real (Switch — do `uMainFrame.pas`)
```pascal
Widget.CheckBox('MapGPS')
   .AsSwitch
   .OnChange(
      procedure(aValue: TObject)
      begin
         FUpdateGPSLocation := Widget.CheckBox('MapGPS').IsChecked;
      end)
   .Checked                                  // inicia marcado
   .Text('GPS')
   .TextSettings.Font.Color($FF000000).Done.Done
   .Background.Color(TAlphaColors.White).CornerRadius(16).Done
   .Width(90)
   .Align.Left
   .Margins(4);
```

## 6. PillSelect (`TNeoPillSelect`)
Seletor multi-opção em cápsula (pill) com bolinha animada por spring — visual no espírito do `CheckBox.AsPill`, com N valores. A bolinha tem a altura da cápsula e o círculo fica 2 px para dentro, como no checkbox pill.

Gestos:
- **Cápsula (track):** tap à direita da bolinha → +1; à esquerda → −1 (clamp). Arraste pula de índice em índice (não gruda no dedo).
- **Legenda:** tap → +1 com **wrap** (último volta ao índice 0). Arraste na legenda não altera o valor.

API fluente (métodos retornam `TNeoPillSelect` — use **antes** de `Height`/`Width`/`Align`):
- `.AddValue(value, title, color=0)` — cor `0` = token do tema
- `.ClearValues`, `.Index(n)`, `.Value('E')`
- `.Legend.Top` / `.Legend.Bottom` / `.Legend.Left` / `.Legend.Right` / `.Legend.None` — o seletor devolve o controle, sem `Done`. `None` não desenha o título, não reserva faixa e centraliza a cápsula. O padrão é `Bottom`. Em `Left`/`Right`, com `TrackWidth` automático, a faixa reserva a largura do título mais longo e a cápsula fica com o resto. Em `Top`/`Bottom` a cápsula encolhe o bastante para caber uma linha. `TrackWidth`/`TrackHeight` explícitos continuam fixando a cápsula.
- `.Text.Font.Size(...).Weight.Medium.Done.Done` — estilo da **legenda** (`TNeoTextDefBuilder`, igual `IconTextButton.Text`; default Inter/14/Black)
- `.Theme.Ignore.Done` — igual `IconTextButton` (mantém cor default da legenda)
- `.IndicatorColor(c)` / `.ColorThumb(c)` — cor da bolinha deslizante (indicador, mapeia `Bars.PillSelect.ThumbColor`)
- `.ActiveTrackColor(c)` / `.ColorActiveTrack(c)` — cor de fundo da cápsula (mapeia `Bars.PillSelect.ActiveTrackColor`)
- `.ColorTrack(c)` — cor das bolinhas menores que marcam os pontos de parada (mapeia `Bars.PillSelect.TrackColor`)
- `.TrackWidth(n)` / `.TrackHeight(n)` — tamanho da **cápsula** (0 = preencher área útil); retornam `TNeoPillSelect`
- `.OnChange(TNotifyEvent | TProc | TProc<TObject>)`

Leitura: `PropIndex`, `PropValue`, `PropTitle`.  
Layout do widget (`Width`/`Height`/`Align`) continua na base `TNeoCoreControl`.

```pascal
Widget.PillSelect('LadoRodovia')
   .AddValue('E', 'Lado Esquerdo', TAlphaColors.Red)
   .AddValue('C', 'Sem definição')
   .AddValue('D', 'Lado Direito', TAlphaColors.Blue)
   .Legend.Left
   .Text.Font.Size(13).Weight.Medium.Done.Done
   .Index(1)
   .TrackWidth(160)
   .TrackHeight(28)
   .OnChange(
      procedure(Sender: TObject)
      begin
         // Widget.PillSelect('LadoRodovia').PropValue
      end)
   .Align.Top;
```

> ❗ `OnChange` / `TrackWidth` / `TrackHeight` antes de `Align`/`Margins` (que estreitam para `TNeoCoreControl`).

## 7. Outros controles de entrada (na mesma fábrica)
Disponíveis e seguindo o mesmo padrão fluente:
- `Widget.ComboBox` → `TNeoComboBox`. O papel é `.Role` (padrão Primary) e o visual sai de `Edits` desse papel, como no Edit: Desabilitado, Focado enquanto pressionado, senão Sem foco. O texto nasce com 16 de margem à esquerda e o raio do contorno é `Edits.Radius`. `.Theme` liga o tema e a elevação. O painel abre em fade, colado embaixo do campo. `.PopUp.Role` e `.PopUp.Panel` escolhem o papel e o slot do painel da lista; `.Panel` vem depois de `.Role`. O frame do popup continua transparente.
- `Widget.DatePicker` / `Widget.DateRangePicker` / `Widget.DatePickerDialog`
- `Widget.TrackBar` → `TNeoTrackBar` (slider; nasce sem borda de tema; `.MinValue/.MaxValue/.Value/.OnChange(TProc<Single>)/.Colors(track,active,thumb)`)
- `Widget.ColorSelect` / `Widget.ColorPickerPanel` / `Widget.ColorSwatchPanel` — o seletor nasce com o fundo do tema e sem sombra (`Theme.StateNone`)

## 7.1 WidgetShow (rotação / colunas)

`Widget.WidgetShow` → `TNeoWidgetShow`: fila de widgets com rotação animada.

```pascal
Widget.WidgetShow('InfoArea')
   .AutoStart
   .Columns(2)           // default 1 = um widget por vez (comportamento clássico)
   .ScrollToBottom       // ou ScrollToLeft / ScrollToRight / ScrollToTop / Fade
   .Interval(5000)
   .Align.Top
   .Height(56);
```

- `.Columns(N)`: até N widgets lado a lado; o restante fica na fila.
- **Vertical** (`ScrollToTop` / `ScrollToBottom`) e **Fade**: páginas sem overlap — `(A B) → (C D)`. Página incompleta ocupa a largura toda.
- **Horizontal** (`ScrollToLeft` / `ScrollToRight`): janela deslizante — esquerda `(A B) → (B C) → (C D) → (D A)`; direita o inverso `(A B) → (D A) → …`.
- Com 1 widget (ou `Columns(1)`): ocupa a tela inteira e rotaciona 1 a 1.
- Ao mudar o tamanho do `WidgetShow`, o widget visível (e os da mesma página ou janela) é reencaixado na mesma proporção: tela cheia, ou a fatia da coluna. Isso vale parado e durante o `Interval`, antes da troca.
- Um arraste de mais de 10 px sobre o `WidgetShow` (ou outro filho de clique) passa para o ancestral que rola, como o card na lista. Um toque curto continua sendo clique.

### Barra de progresso

`.ProgressBar` desenha um segmento por widget filho, na parte de baixo (padrão) ou de cima. A trilha nasce preta e o preenchimento branco. A linha tem 3 de altura e o vão entre segmentos é 4. `.Margins` afasta a faixa da borda do controle (padrão 8). Sem `.ProgressBar`, a rotação continua igual.

O segmento do widget que está na tela enche durante `.Interval`. Quando enche, a troca de 0,5 s roda e o segmento fica cheio. Os seguintes continuam vazios. Ao voltar ao primeiro widget do ciclo, a barra zera. Com `Columns` maior que 1, cada widget ainda tem o seu segmento. Em `ScrollToLeft`, enche o início da janela e os anteriores ficam cheios. Em `ScrollToRight`, é o inverso: os posteriores ficam cheios e enche o fim da janela. Na página (`Fade`, `ScrollToTop`, `ScrollToBottom`), os widgets da página enchem juntos.

`.AllowClick` (desligado por padrão) faz o toque no segmento mostrar aquele widget e recomeçar o `Interval` nele. Os segmentos anteriores ficam cheios.

```pascal
Widget.WidgetShow
   .AutoStart
   .Interval(5000)
   .ProgressBar
      .Bottom
      .Margins(8)
      .BackgroundColor(TAlphaColors.Black)
      .ForegroundColor(TAlphaColors.White)
      .AllowClick
      .Done
   .Align.Top
   .Height(56);
```

> Para o catálogo completo de tudo que `Widget` oferece, veja `15_widget_catalog.md`.

## Regras de Posicionamento
- Prefira `.Align.Top` a posições absolutas.
- Use `.Margins(...)` para espaçamento.
- Monte hierarquia com `.Child`/`.Children`, nunca com `.Parent`.

## Cor no editor

Ctrl+Espaço com o cursor dentro dos `()` de um método que recebe cor (`.Color`, `.BorderColor`, `.Font.Color`, `.StrokeColor`, `.TextColor`, `.GradientLinear`, `.GradientRadial` e os demais canais de cor) abre a lista de `TAlphaColors` / `Colors` e o `ColorSelect` com transparência. Se o argumento já for cor (`$AARRGGBB`, `TAlphaColors.Nome` ou `Colors.Nome`), o `ColorSelect` e a linha da lista abrem nesse valor. O argumento sob o cursor é gravado sempre como `$AARRGGBB`. `.Colors(Boolean)` do tema não entra.
