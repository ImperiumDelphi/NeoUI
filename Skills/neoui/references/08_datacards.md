# Listas e DataCards (`TNeoDataCardList`)

`TNeoDataCardList` substitui `TListView`/`TListBox`. Foi feito para grandes volumes com reciclagem visual e render Skia (GPU), com inércia física nativa.

> Fonte de verdade: `NeoUI.DataCardList.pas`, `NeoUI.DataCard.pas`, `NeoUI.Interfaces.pas` (`TNeoDataItemRecord`) + fábrica `Widget.DataCardList`/`Widget.DataCard`.

## 1. Conceito: Template + Dados
Você registra **um** DataCard como template (`RegisterTemplate`) e injeta arrays de strings (`AddData`). A lista carimba o template para cada item, distribuindo as strings nos **campos** (fields) na ordem em que foram declarados.

```pascal
uses NeoUI.Widget, NeoUI.Interfaces;

Widget.DataCardList('minhaLista')
   .Align.Client                 // ❗ TNeoAlign, não TAlignLayout
   .ItemHeight(64)
   .Spacing(8)

   // 1. Registra um template nomeado (TNeoDataCard com campos)
   .RegisterTemplate('Padrao',
      Widget.DataCard
         .Height(64)
         .AddFieldText('txtNome').FontSize(16).FontColor($FF000000).Done   // campo 0
         .AddFieldText('txtCargo').FontSize(12).FontColor($FF808080).Done  // campo 1
   )

   // 2. Injeta dados (na ordem dos campos)
   .AddData('Padrao', ['Jaques Nascimento', 'Fundador'])
   .AddData('Padrao', ['NeoRoute', 'App de Auditoria']);
```

> ❗ Os campos são `AddField...` (não `AddElement`). E o container é alinhado com `TNeoAlign`. Para inserir a lista na tela, adicione-a com `Children([...])`/`Child` no frame — **nunca** `.Parent(...)`.

`.Shadow` no template aparece na lista. O halo é pintado para fora do corpo, no vão entre os cards e por cima do fundo da lista. A borda também: o traço é centrado na quina, e o carimbo reserva a metade que cai fora do card, senão a lista parada mostra a borda mais fina que no overscroll. O bitmap do carimbo é rasterizado na escala da tela (`GetSceneScale`). Em escala 1 o destino encosta no pixel e o blit é 1:1, sem filtro linear — senão o texto embaça quando o card estaciona. No overscroll o card é desenhado direto, sem carimbo. Vale para a lista vertical e a horizontal. `.Margins` do `DataCard` continua margem de layout (entra na altura medida); não é faixa de sombra e não encolhe o card.

`.TopMargin` e `.BottomMargin` são folga **dentro** da lista. Padrão `0`. `.TopMargin(12)` desenha o primeiro card em Y=12, para borda e sombra que vazam acima do card não nascerem cortadas em Y=0. `.BottomMargin(88)` alonga o scroll além do último card, para o fim da lista subir acima de um NaviBar flutuante. O header grudado descansa na mesma margem de cima.

```pascal
Widget.DataCardList
   .TopMargin(12)
   .BottomMargin(88)
   .Spacing(8)
   .Name('Lista');
```

## 2. Tipos de campo (no `TNeoDataCard`)
| Método | Campo |
|---|---|
| `AddFieldText(nome)` | `TNeoDataCardFieldText` (texto; `.Background` / `.Border` / `.Padding` para pílulas/badges) |
| `AddFieldPrice(nome)` | `TNeoDataCardFieldPrice` (`.Currency('R$ ')`, `.Background` / `.Border`) |
| `AddFieldIcon(nome)` | `TNeoDataCardFieldIcon` (`.Background` / `.Border` no retângulo do ícone) |
| `AddFieldImage(nome)` | `TNeoDataCardFieldImage` (`.ScaleMode.Fit`) |
| `AddFieldValue(nome)` | `TNeoDataCardFieldValue` (numérico) |
| `AddFieldButton(nome)` | `TNeoDataCardFieldButton` |

Cada `AddField...` retorna o builder do campo; feche com `.Done` para voltar ao `TNeoDataCard`.

### Fundo, borda e padding (`AddFieldText`, `AddFieldPrice` e `AddFieldIcon`)

`.Background` e `.Border` (builders `Record` sem alocação) pintam o retângulo do campo por baixo do texto/preço/glifo (ou nada quando o valor do campo está vazio). `.Color` no fundo preenche (ou use o atalho `.Bg(aCor)` em textos/preços); `.Width` maior que 0 no contorno traça a borda por dentro do retângulo. `.Done` devolve o próprio campo. Campos sem fundo/borda continuam com custo zero de pintura. No `AddFieldText`, `.Padding(v)` ou `.Padding(L, T, R, B)` cria respiro interno para o texto dentro da pílula/badge (inclusive somado automaticamente ao `.AutoWidth` e `.AutoHeight`).

```pascal
.AddFieldText('tag')
   .Background.Color($FF0F766E).Radius(11).Done
   .Border.Width(1).Color($FF134E48).Done
   .Padding(10, 3, 10, 3)
   .AutoWidth
   .FontSize(11).Weight.Bold.FontColor(TAlphaColors.White)
   .HorzAlign.Center.VertAlign.Center
   .Done

.AddFieldIcon('Badge')
   .Background.Color($FF0F766E).Radius(12).Done
   .Border.Width(1).Color($FF134E48).Done
   .Icon.Name('check').Color(TAlphaColors.White).Done
   .Constant
   .Done
```

Sem `.Constant`, o ícone ocupa uma coluna do `AddData` e a string dessa posição é o nome do glifo. Coluna vazia mantém o `.Icon.Name` do template. Nome desconhecido não desenha glifo.

`.Constant` tira qualquer field de dado do `AddData`. O valor já definido nele permanece e é o que todos os cards mostram: o nome do glifo, o texto, o caminho da imagem ou o caption do botão. O código ainda pode alterar esse valor depois; a alteração vale para todos os cards, porque o item não sobrescreve o campo. `.Constant('Pencil')` grava a string no armazenamento do próprio campo e também não trava a propriedade. `.Caption` define o texto do `AddFieldText` e do preço. Com `.Constant`, esse texto permanece até o código definir outro.

`.Radius` aceita um valor ou quatro cantos (`aTL, aTR, aBR, aBL`). `.CornerRadius` é o mesmo atalho. `.None` no fundo deixa o preenchimento transparente; no contorno zera a espessura.

`AddFieldText` escolhe o peso como o `Widget.Text`: `.Weight.Thin`, `.Weight.Light`, `.Weight.Normal`, `.Weight.Medium`, `.Weight.SemiBold`, `.Weight.Bold`, `.Weight.ExtraBold` e `.Weight.Black`. O padrão é `Normal`. `.Italic` e `.Upright` continuam no campo. `AddFieldPrice` herda os mesmos métodos. `.AutoWidth` deixa a largura do campo igual à largura do texto. Texto maior que o quadro é cortado com `...`: numa linha no caminho padrão, ou na última linha visível quando há `.WordWrap`.

```pascal
Widget.DataCard
   .Height(100)
   .AddFieldText('txtNome').FontSize(16).Weight.SemiBold.Done
   .AddFieldPrice('txtPreco').Currency('R$ ').FontColor($FF009900).Done
   .AddFieldImage('imgPerfil').ScaleMode.Fit.Done
```

### Nome dos campos e lookup (`Field` / `FindByName`)
O nome passado em `AddFieldIcon('Remove')` etc. é gravado no **`PropName` de `TNeoCoreControl`** (não em um `FName` paralelo no field). Isso permite:

```pascal
aCard.Field('Remove')                              // por nome
aCard.FindByName<TNeoDataCardFieldIcon>('Remove')  // tipado
aCard.Field(0)                                     // por índice (ordem de criação)
```

> ❗ Registre `.OnCalculate` **depois** de todos os `AddField...` do template — o callback pode precisar de `Field('...')` já existente.

### `AddFieldImage` resolve strings em imagens
A string enviada no `AddData` na posição da imagem pode ser:
- URL HTTP/HTTPS (baixa e cacheia),
- Base64 puro, `b64:` seguido do payload, ou `data:image/...;base64,...`,
- caminho local,
- nome já registrado em `NeoImages`.

A miniatura guardada cobre o campo na escala da tela (até 4096 px no lado maior). Abaixo disso o carimbo amplia a foto e o card alto fica borrado.

```pascal
// [0] texto, [1] preço, [2] imagem
Widget.DataCardList('minhaLista').AddData('Padrao',
   ['Produto A', '150.00', 'https://servidor.com/fotos/prodA.jpg']);
```

## 3. `TNeoDataItemRecord` (dados de cada linha)

Definido em `NeoUI.Interfaces.pas`. Use `uses NeoUI.Interfaces` quando precisar do tipo.

| Campo | Uso |
|---|---|
| `TemplateName` | Nome do template (`RegisterTemplate`) |
| `Values` | `TArray<String>` — uma string por campo de dado, na ordem de criação. `.Constant` tira o field dessa lista; o grupo também não entra |
| `ItemIndex` | Índice em `FItems` (preenchido em eventos/render) |
| `Selected` | Estado de seleção (modo `SelectionUnic` / `SelectionMulti`) |
| `TagInteger` | Metadado inteiro por item (ex.: flag 0/1) |
| `TagFloat` | Metadado float |
| `TagObject` | Referência opcional |
| `TagString` | String curta (`String[16]`, truncada automaticamente) |
| `IsNil` | `True` quando o record é inválido / fora de faixa |

`NilItem` inicializa `Selected := False`, `ItemIndex := -1` e tags zeradas.

### Tags fluentes após `AddData`
Encadeie logo após cada `AddData` — os setters alteram o **último** item inserido:

```pascal
Widget.DataCardList('lstFiles')
   .AddData('CardDownload', ['municipios_2026', 'Baixado', '', 'Check'])
      .TagInteger(1)
   .AddData('CardDownload', ['rodovias_2025', 'Nuvem', '', 'CloudOutline'])
      .TagInteger(0)
      .TagString('pending');
```

API: `.TagInteger(n)`, `.TagFloat(x)`, `.TagObject(obj)`, `.TagString(s)`.

### Lista vertical

`Widget.DataCardList` rola na vertical. A faixa é `.Columns(N)` no `DataCard`: `1` empilha um card por linha, na largura da lista. O padrão de altura da linha é `.ItemHeight` da lista; o template também declara `.Height`. Itens com o mesmo `.Columns` dividem a linha. Alturas diferentes usam masonry: o próximo card vai para a coluna cujo Y final é menor.

`.Spacing` é o vão entre cards. `.TopMargin` e `.BottomMargin` são folga dentro da lista, não margem do card. `.BreakLine` corta a faixa no próximo `AddData`.

```pascal
Widget.DataCardList
   .ItemHeight(88)
   .Spacing(8)
   .TopMargin(12)
   .BottomMargin(88)
   .RegisterTemplate('Linha',
      Widget.DataCard
         .Columns(1)
         .Height(88)
         .AddFieldText('txtNome').Done)
   .AddData('Linha', ['João Silva']);
```

### Lista horizontal

`Widget.DataCardHorizontalList` (`TNeoDataCardHorizontalList`) rola na horizontal. Vários templates na mesma lista. `.Lines(N)` no DataCard (e no Card) define quantas linhas a faixa tem. O padrão é 1. A lista vertical continua usando só `.Columns`. O fundo da faixa nasce em `Panels.Primary` do papel da lista (padrão Primary). `.Role` troca esse papel. `.Background` e `.Border` escritos na lista ficam por cima.

Itens com o mesmo `Lines` e larguras diferentes entram na linha que termina antes. Empate fica na linha de cima. A altura da linha é a altura visível dividida por `Lines`. A largura do item é o `Width` do template.

Trocar `Lines`, ou um `ctHeader`, fecha a faixa no X da linha mais longa e deixa vazio o resto das linhas curtas. `Lines(1)` ocupa a altura inteira da faixa nova. `.BreakLine` faz o mesmo corte quando o próximo card continua com o mesmo `Lines`.

`.LeftMargin` (padrão 0) afasta o primeiro card de X=0. `.RightMargin` (padrão 0) deixa o scroll passar do último card. Arraste horizontal rola. Arraste vertical revela `CardLeft` acima e `CardRight` abaixo. A barra, com `.ScrollBar....Done`, fica na borda inferior.

```pascal
Widget.DataCardHorizontalList
   .Spacing(8)
   .LeftMargin(8)
   .RightMargin(72)
   .RegisterTemplate('Foto', Widget.DataCard.Lines(2).Width(160).AddFieldText('t').Done)
   .RegisterTemplate('Largo', Widget.DataCard.Lines(2).Width(240).AddFieldText('t').Done)
   .RegisterTemplate('Faixa', Widget.DataCard.Lines(1).Width(200).AddFieldText('t').Done)
   .AddData('Foto', ['1'])
   .AddData('Largo', ['2'])
   .AddData('Largo', ['3'])
   .AddData('Faixa', ['nova faixa']);
```

### Colunas, masonry e `BreakLine`
Itens com o **mesmo** `.Columns(N)` compartilham a grade — template/`Kind` diferentes não forçam nova linha. Heights diferentes usam **masonry**: o próximo card vai para a coluna com menor Y final (como no legado).

Nova faixa automática só quando muda `Columns`, o item é `ctHeader`, ou o programador chama `.BreakLine` (vale para o **próximo** `AddData`/`AddCard`):

```pascal
Widget.DataCardList('lstMedia')
   .AddData('CardVideo', [...])
   .AddData('CardFoto', [...])
   .AddData('CardFoto', [...])
   .BreakLine                    // força nova linha a partir do próximo item
   .AddData('CardFoto', [...]);
```

### Acesso por índice
| Método | Índice em |
|---|---|
| `ItemAt(i)` | `FItems` (lista completa, estável após `BeginUpdate`/`EndUpdate`) |
| `GetItem(i)` | `FItemsShow` (posição **visível** após filtro/busca) |

Prefira `ItemAt` quando souber o índice retornado em eventos (`ItemIndex` no record).

## 4. Seleção
```pascal
Widget.DataCardList('minhaLista')
   .SelectionUnic                  // SelectionMulti | SelectionNone
   .OnSelected(
      procedure(Sender: TObject)
      var
         LItem: TNeoDataItemRecord;
      begin
         LItem := Widget.DataCardList('minhaLista').FirstSelection;
         if not LItem.IsNil then
            Dialogs.ShowMessage.Text('Selecionado: ' + LItem.Values[0]).Show;
      end);
```

Outros: `SelectAll`, `ClearSelections`, `SetSelected(i,bool)`, `SelectedCount`, `NextSelection`.

> ❗ Não use `TNeoToast.Show(texto)` (o Toast exige um widget). Use `Dialogs.ShowMessage.Text(...).Show` para texto simples.

### Card só com clique (sem modo seleção)
Se o clique abre ação via `OnCardClick` e **não** usa `SelectionUnic`/`SelectionMulti`, desative seleção visual no template:

```pascal
Widget.DataCard
   .Theme.Ignore.Done
   .Border.None.Done
   .Selectable(False)   // evita borda/highlight de “item selecionado”
```

A borda de seleção **não** usa `SelectColor` — essa cor pinta o **background** do card quando selecionado (com `Selectable(True)`), mesmo que o fundo do card esteja travado. Sem `SelectColor`, o fill mistura 22% de `Panels.Accent` do papel Accent na cor do card. Se esse painel estiver vazio, a mistura usa azul.

## 5. Clique no card e em campos

### Clique no card inteiro — `OnCardClick`
Recebe **`TNeoDataItemRecord`** (não mais só o índice):

```pascal
Widget.DataCardList('minhaLista')
   .OnCardClick(
      procedure(aItem: TNeoDataItemRecord)
      begin
         if aItem.IsNil then Exit;
         Dialogs.ShowMessage.Text('Clicou: ' + aItem.Values[0]).Show;
      end);
```

### Clique em um field — `.OnClick` no campo
Também recebe **`TNeoDataItemRecord`** (`PropItemContext` do template na hora do clique):

```pascal
.AddFieldIcon('Remove')
   .Icon.Name('DeleteOutline').Done
   .Constant
   .OnClick(
      procedure(aItem: TNeoDataItemRecord)
      begin
         if aItem.IsNil or (aItem.TagInteger = 0) then Exit;
         ExcluirArquivo(aItem.Values[0]);
      end)
   .Done
```

O hit-test percorre os fields de cima para baixo; só consome o clique se `OnClick` estiver atribuído (ou override do field, ex. botão).

Qualquer filho do card só recebe toque na parte ainda visível no viewport da lista. A parte que saiu do recorte não captura o gesto do controle que está por cima.

## 6. `OnCalculate` (estado por item no render)

Callback no **template** `TNeoDataCard`, chamado a cada `RenderCard` com o contexto do item atual:

```pascal
.RegisterTemplate('CardDownload',
   Widget.DataCard
      .Theme.Ignore.Done
      .Background.Color(Colors.Azure).Radius(12).Done
      .Border.None.Done
      .Selectable(False)
      .AddFieldText('txtName') ... .Done
      .AddFieldIcon('Remove') ... .Done
      // ❗ OnCalculate DEPOIS dos fields
      .OnCalculate(
         procedure(aCard: TNeoDataCard)
         var
            LItem: TNeoDataItemRecord;
            LIcon: TNeoDataCardFieldIcon;
         begin
            LItem := aCard.PropItemContext;
            if LItem.IsNil then Exit;
            LIcon := aCard.FindByName<TNeoDataCardFieldIcon>('Remove');
            if LIcon = nil then Exit;
            if LItem.TagInteger <> 0 then
               LIcon.Icon.Color($FF4285F4).Done
            else
               LIcon.Icon.Color($FFB0B0B0).Done;
         end)
      .AddFieldIcon('imgCheck') ... .Done
)
```

- **`aCard.PropItemContext`** — record do item sendo pintado (inclui `Values`, tags, `ItemIndex`, `Selected`).
- **`aCard.PropItemIndex`** — alias numérico do índice.
- A lista chama `OnCalculate` também no carimbo (`RenderCard`). O template é reusado no scroll; cor e ícone por item saem daí, lendo `PropItemContext`.
- Use para cor/ícone dinâmico sem `FileExists` a cada frame — prefira `TagInteger` setado no `AddData`.
- Sempre faça **nil-check** em `FindByName` / `Field`.

## 7. Pull-to-Refresh e Load More
```pascal
Widget.DataCardList('minhaLista')
   .PullTop(True)          // puxar do topo para atualizar
   .PullBottom(True)       // puxar do fundo para carregar mais
   .PullTopInertial        // opcional (default False na classe, param default True): permite disparar PullTop por flick inercial
   .PullBottomInertial     // opcional (default False na classe, param default True): permite disparar PullBottom por flick inercial
   .OnPullTop(
      procedure(aList: TNeoDataCardList)
      begin
         BuscarDados(
            procedure
            begin
               aList.StopPull;   // encerra a animação de loading
            end);
      end)
   .OnPullBottom(
      procedure(aList: TNeoDataCardList)
      begin
         CarregarMaisPaginas;
      end);
```
Também: `StartPull(aTop)`, `Loading(bool)`, `LoadingColor(c)`, `InertialFriction(v)`.

## 8. Busca, contagem e atualização em lote
```pascal
Widget.DataCardList('minhaLista').Search('Jaques');   // filtra
Widget.DataCardList('minhaLista').Count;              // total visível (FItemsShow)

// Inserções em massa sem repaint a cada item:
Widget.DataCardList('minhaLista')
   .BeginUpdate
   .Clear
   .AddData('Padrao', [...]).TagInteger(1)
   .AddData('Padrao', [...]).TagInteger(0)
   .EndUpdate;

Widget.DataCardList('minhaLista').Clear;  // limpa itens (não remove templates)
```

## 9. Sticky Headers
Configure o template como header (`CardType(ctHeader)`) e habilite a fixação:
```pascal
Widget.DataCardList('minhaLista')
   .RegisterTemplate('Cabecalho', Widget.DataCard.CardType(ctHeader).Height(32).AddFieldText('txt').Done)
   .StickyHeaders(True);
```

## 10. Receita completa (padrão NeoRoute / downloads)

```pascal
uses
   NeoUI.Interfaces,
   NeoUI.DataCard,
   NeoUI.DataCardList,
   NeoUI.Widget;

Widget.DataCardList('lstFiles')
   .Spacing(12)
   .RegisterTemplate('CardDownload',
      Widget.DataCard
         .Theme.Ignore.Done
         .Background.Color(Colors.Azure).Radius(12).Done
         .Border.None.Done
         .Selectable(False)
         .Height(60)
         .Margins(0, 2, 0, 2)
         .AddFieldText('txtName')
            .FontSize(15).Weight.Bold.Done
         .AddFieldText('txtStatus')
            .FontSize(12).Done
         .AddFieldIcon('Remove')
            .Icon.Name('DeleteOutline').Color($FF4285F4).Done
            .Constant
            .Align.MostRight
            .OnClick(
               procedure(aItem: TNeoDataItemRecord)
               begin
                  if aItem.IsNil or (aItem.TagInteger = 0) then Exit;
                  Remover(aItem.Values[0]);
               end)
            .Done
         .OnCalculate(
            procedure(aCard: TNeoDataCard)
            var
               LItem: TNeoDataItemRecord;
               LIcon: TNeoDataCardFieldIcon;
            begin
               LItem := aCard.PropItemContext;
               if LItem.IsNil then Exit;
               LIcon := aCard.FindByName<TNeoDataCardFieldIcon>('Remove');
               if LIcon = nil then Exit;
               if LItem.TagInteger <> 0 then
                  LIcon.Icon.Color($FF4285F4).Done
               else
                  LIcon.Icon.Color($FFB0B0B0).Done;
            end)
         .AddFieldIcon('imgCheck')
            .Icon.Name('').Done
            .Align.MostRight
            .Done
   )
   .OnCardClick(
      procedure(aItem: TNeoDataItemRecord)
      begin
         if aItem.IsNil then Exit;
         BaixarOuAbrir(aItem.Values[0]);
      end)
   .Align.Client;
```

Ao popular em loop:

```pascal
LList.BeginUpdate;
for LFile in LFiles do
   LList
      .AddData('CardDownload', [LNome, LStatus, '', LIconName])
      .TagInteger(Ord(LLocalExiste));
LList.EndUpdate;
```

## 11. Barra de rolagem (`.ScrollBar`)

A `DataCardList` rola com inércia e **não desenha barra** até `.ScrollBar....Done`. O builder está em `NeoUI.ScrollBar.pas`. O mesmo encadeamento vale para `DataCardTree`.

`.Done` devolve a lista. O último estilo e o último encaixe é que valem.

| Chamada | Efeito |
|---|---|
| `.Side` | Indicador redondo na borda, com sombra. O toque atravessa: o gesto continua sendo o da lista. |
| `.Classic` | Trilho e polegar. O arrasto na barra consome o gesto. |
| `.None` | Tira a barra. |
| `.Overlay` | Flutua por cima do conteúdo. É o padrão. |
| `.Inset` | Reserva a largura da barra; os cards não ficam embaixo dela. |
| `.AutoHide` | Some depois da rolagem. É o padrão. `.AutoHide(False)` deixa visível. |
| `.PresentTime(segundos)` | Quanto tempo a barra fica na tela depois do gesto. Padrão: `1.5`. O mínimo aceito é `0.1`. |

Sem `.Side` ou `.Classic`, o `.Done` não mostra barra.

```pascal
Widget.DataCardList
   .Align.Client
   .ScrollBar.Side.Overlay.AutoHide.PresentTime(1.5).Done;

Widget.DataCardList
   .ScrollBar.Classic.Inset.AutoHide(False).Done;
```

## 12. Árvore (`Widget.DataCardTree`)

`TNeoDataCardTree` é uma lista hierárquica. O template é o mesmo `TNeoDataCard` da lista plana (`RegisterTemplate` + campos `AddFieldText` / `AddFieldIcon` / …). Cada nó guarda o nome do template e o array de strings na ordem dos campos. Nós fechados não desenham os filhos.

> Fonte de verdade: `NeoUI.DataCardTree.pas`. Fábrica: `Widget.DataCardTree` (`uses NeoUI.Widget`).

A montagem é uma pilha:

- `AddNode(template, valores)` abre uma **raiz** e descarta a pilha anterior.
- `AddChild(template, valores)` entra embaixo do nó que está no topo da pilha. Devolve o filho.
- `EndNode` sobe um nível e devolve a árvore.

```pascal
uses NeoUI.Widget;

Widget.DataCardTree
   .Align.Client
   .TreeIndent(24)          // recuo por nível. Padrão: 20
   .Spacing(4)              // vão entre linhas. Padrão: 4
   .DefaultExpanded(False)  // filho nasce fechado
   .Expander.Left.Chevron.Size(28).Done
   .Lines.Thickness(1).Done
   .RegisterTemplate('Pasta',
      Widget.DataCard.Height(48)
         .AddFieldText('txt').FontSize(16).Done)
   .RegisterTemplate('Item',
      Widget.DataCard.Height(40)
         .AddFieldText('txt').FontSize(14).Done)
   .BeginUpdate
   .AddNode('Pasta', ['Documentos'])
      .AddChild('Item', ['Contrato.pdf']).EndNode
   .EndNode
   .AddNode('Pasta', ['Fotos'])
      .Expanded(True)
      .AddChild('Item', ['Capa.jpg']).EndNode
   .EndNode
   .EndUpdate
   .OnNodeClick(procedure(aNode: TNeoDataCardTreeNode)
      begin
         Abrir(aNode.Values[0]);
      end)
   .OnExpandedChange(procedure(aNode: TNeoDataCardTreeNode; aExpanded: Boolean)
      begin
         if aExpanded then CarregarFilhos(aNode);
      end);
```

`BeginUpdate` / `EndUpdate` seguram o redesenho enquanto a árvore é preenchida, como na lista. `Clear` apaga as raízes.

### Expander e linhas

O expander nasce à direita, estilo chevron (`Next` fechado, `Down` aberto), 40×40. `.Expander` (ou o atalho `.Chevron`) troca lado, par de ícones, cor e tamanho. Feche com `.Done`.

| Chamada | Ícone fechado / aberto |
|---|---|
| `.Chevron` | `Next` / `Down` |
| `.PlusMinus` | `Add` / `Minus` |
| `.PlusMinusBox` | `PlusBox` / `MinusBox` |
| `.Circle` | `CircleAdd` / `CircleRemove` |
| `.OpenIcon('nome').CloseIcon('nome')` | par livre do registro de ícones |

`.Left` / `.Right` escolhem o lado. `.Size`, `.Width`, `.Margins` (folga interna do ícone) e `.Padding` (folga da borda do card) ajustam a caixa. `.Color` pinta o ícone.

`.Lines.Thickness(1).Color(...).Done` liga as guias verticais da árvore. Sem `.Lines`, as guias não aparecem.

Um nó sem filhos não mostra expander, a menos que `.CanExpand(True)` marque que os filhos ainda vão chegar (carga preguiçosa no `OnExpandedChange`).

### Rolagem

A árvore rola com inércia. `ScrollChain` nasce ligado: o que o dedo ainda arrasta na borda passa para um pai que aceite a corrente. `.ScrollChain(False)` deixa o gesto só na árvore.

`.ScrollBar` é a mesma DSL da seção 11. Sem `.Side` ou `.Classic` antes do `.Done`, a barra não aparece.
