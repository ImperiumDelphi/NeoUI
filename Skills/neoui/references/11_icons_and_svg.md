# Ícones e SVG

O NeoUI renderiza ícones como **paths vetoriais Skia** a partir de um registro central (`TNeoIconRegistry`). Qualquer widget com ícone usa o mesmo builder `TNeoIconDefBuilder` (`.Icon.Name(...).Color(...).Done`). Para SVGs completos/animados há o widget `Widget.Svg` (`TNeoSvgWidget`).

> Fonte de verdade: `NeoUI.CoreIcon.pas`, `NeoUI.SvgWidget.pas` + uso real em `uMainFrame.pas`.

## 1. Usando ícones (builder `.Icon`)
Todos os widgets com ícone (`IconButton`, `IconTextButton`, `Widget.Icon`, TitleBar, NaviBar, etc.) expõem o builder `Icon` (`TNeoIconDefBuilder`):

| Método | Descrição |
|---|---|
| `.Name(s)` | Nome do ícone registrado |
| `.Color(TAlphaColor)` | Cor de preenchimento. **Trava o tema** nesse campo. Sem ela, o ícone segue o estado do widget (no botão Accent, `Null` no estado deixa o ícone branco) |
| `.Thickness(single)` | Espessura do traço. `0` não traça. Acima de 0, se `.StrokeColor` não foi chamado, a cor do traço acompanha o preenchimento. Trava o tema |
| `.StrokeColor(TAlphaColor)` | Cor do traço. Trava o tema. `Null` não desenha contorno |
| `.Size(single)` | Escala do glifo, de `0` a `1`, em relação ao menor lado do container. `1` encosta nesse lado. Valor acima de `1` é percentual (`80` vira `0.80`). Trava o tema. Sem `.Size`, o tamanho segue o tema (e, se o tema não trouxer size em `(0, 1]`, fica `1`) |
| `.Angle(single)` | Rotação em graus |
| `.Flip(TNeoFlip)` / `.FlipHorizontal` / `.FlipVertical` / `.FlipNone` | Espelhamento |
| `.Done` | Volta ao widget pai |

Não existe `.Margins` nem `.StrokeWidth` neste builder. `.Margins` de layout do widget (`.Align`, diálogo, card, Edit) é outro método e continua valendo.

No editor do Delphi, Ctrl+Espaço lista os nomes registrados dentro de `.Name('`, `.IconName('`, `.PrefixIconName('`, `.PrefixIcon('`, `.OpenIcon('` e `.CloseIcon('`. O mesmo atalho, dentro dos `()` de `.Color`, `.StrokeColor` ou `.SelectColor`, abre a lista de cores e grava `$AARRGGBB`. Ctrl+Shift+I abre o assistente no bloco `.Icon` … `.Done` ou `.PrefixIcon` … `.Done`. Os controles nascem com o que está na sequência; o que faltar vem do tema. Ao confirmar, a cadeia volta só com `.Name` e com cor, `.Thickness`, `.StrokeColor`, `.Size`, ângulo e flip que forem diferentes do tema.

### Exemplos reais (`uMainFrame.pas`)
```pascal
// Ícone dentro de um botão
Widget.IconButton('MapMenu')
   .Icon.Name('Menu').Color(TAlphaColors.Gray).Size(0.80).Done
   .OnClick(ShowMenu);

// Ícone solto, rotacionado
Widget.Icon.Icon.Name('ArrowLeft').Angle(90).Color($FF64748B).Done.Align.Right;

Widget.Icon.Icon
   .Name('check')
   .Color(TAlphaColors.White)
   .Thickness(1.5)
   .StrokeColor($FF134E48)
   .Done;

// Trocar o ícone em tempo de execução
Widget.IconButton('3DMode').Icon.Name('video-2d').Done;
```

### Lendo / comparando o ícone atual
```pascal
if Widget.IconButton('TipoNavi').PropIcon.PropName = 'compass-off-outline' then
   // ...
```

## 2. Registrando ícones customizados (`TNeoIconRegistry`)
Para adicionar SVGs próprios ao registro e usá-los por nome em qualquer widget:

```pascal
uses NeoUI.CoreIcon;

TNeoIconRegistry.Instance.RegisterIcon(
   'meu-logo',
   '<svg viewBox="0 0 24 24"><path d="M12 2 L2 22 L22 22 Z"/></svg>',
   isProject);   // TNeoIconSource: isProject | isFramework

// Depois, em qualquer lugar:
Widget.Icon.Icon.Name('meu-logo').Color($FF2196F3).Done;
```

Outros métodos úteis do registro: `UnregisterIcon(nome)`, `GetIconNames: TList<String>`, `GetIconNamesBySource(aSource)`.

> ℹ️ No app, ícones de projeto geralmente são definidos na coleção `AppIcons` do MainForm e sincronizados (`SyncProjectIcons`) — também ficam acessíveis pelo nome.

## 3. Helpers de baixo nível (`TNeoCoreIcon`)
Para pintura manual em `PaintForeground`/canvas Skia:
- `TNeoCoreIcon.GetIconPath(nome): ISkPath`
- `TNeoCoreIcon.DrawIcon(aCanvas, aDef, aRect, aPath, aOpacity)`
- `TNeoCoreIcon.GetIconImage(aDef, aSize, aScale): TBitmap`

## 4. SVG completo / animado (`Widget.Svg` → `TNeoSvgWidget`)
Para exibir um SVG arbitrário (ilustrações, logos, SMIL animado):

```pascal
uses NeoUI.Widget;

// De arquivo
Widget.Svg('Logo')
   .LoadFromFile(Globais.PathData + PathDelim + 'logo.svg')
   .Align.Center
   .Size(200, 200);

// De string XML. Só o viewBox basta: o widget encaixa essa proporção no controle.
Widget.Svg('Badge')
   .LoadFromString('<svg viewBox="0 0 100 100"><circle cx="50" cy="50" r="40" fill="#4285F4"/></svg>')
   .AutoPlay(True)   // toca animações SMIL automaticamente
   .Loop(True);

// Controle de animação
Widget.Svg('Badge').Play;
Widget.Svg('Badge').Stop;
```

Um SVG só com `viewBox` é desenhado. A proporção usada é a do `viewBox`, e o desenho entra centralizado no controle, do mesmo modo que um arquivo que já declara `width` e `height`. Sem `viewBox` e sem esses atributos, o viewport é o próprio widget. Não é preciso acrescentar `width` e `height` no XML.

### Fim da animação (`.OnAnimationEnd`)

O evento corre quando a linha do tempo do SVG chega ao fim. Com `.Loop(True)` o evento corre de novo, uma vez por ciclo. Animação com `repeatCount="indefinite"` segue no próprio período e o relógio do documento não volta ao zero, para o ciclo não saltar. Animação com repetição finita volta ao início junto com a linha. Sem loop, corre uma vez e a animação para. Nesse callback, `.Play` começa outra execução.

Há dois overloads. Os dois podem ficar ligados juntos: o `TProc` corre primeiro, depois o `TProc<Integer>`.

| Overload | O que recebe |
|---|---|
| `.OnAnimationEnd(TProc)` | só o aviso de término |
| `.OnAnimationEnd(TProc<Integer>)` | o ciclo que acabou de terminar |

O contador começa em `0` na primeira chamada e soma 1 a cada término seguinte. `.Play` com a animação parada, e qualquer `LoadFromFile` / `LoadFromString` / `LoadFromStream`, zeram esse contador. `.Play` com a animação já rodando não zera.

O parâmetro do anônimo é `Integer` sem `const`. `.OnAnimationEnd` fica antes de `.Align` e `.Name`.

```pascal
Widget.Svg
   .LoadFromFile('badge.svg')
   .Loop(True)
   .OnAnimationEnd(procedure
      begin
      end)
   .OnAnimationEnd(procedure(aLoop : Integer)
      begin
         // primeira vez: aLoop = 0
      end)
   .Align.Center
   .Size(200, 200);
```

Métodos: `LoadFromFile(arquivo)`, `LoadFromString(xml)`, `LoadFromStream(stream)`, `Play`, `Stop`, `Loop(bool)`, `AutoPlay(bool)`, `OnAnimationEnd` — todos fluentes (retornam `TNeoSvgWidget`).

> ❗ Use `LoadFromString(xml)` / `LoadFromFile(arquivo)` — não existe `.Source(...)`.
