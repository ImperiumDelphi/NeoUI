# Tema e Aparência (`NeoTheme` / `TNeoMainForm.AppTheme`)

O tema do aplicativo fica no Object Inspector do `TNeoMainForm`, na propriedade `AppTheme`. **O `AppTheme` é 100% soberano**: todos os 4 papéis (`RoleMain`, `RolePrimary`, `RoleSecondary`, `RoleAccent`) já nascem populados com a identidade visual oficial do NeoUI (**Slate & Deep Navy** em `ColorsLight`, **Deep Slate & Blue** em `ColorsDark`), e qualquer valor editado no inspetor — inclusive `TAlphaColors.Null` — é respeitado literalmente pelos widgets, sem fallbacks ocultos. O widget escolhe um dos quatro papéis e pinta com ele.

A leitura em tempo de execução é a função **`NeoTheme`** (`uses NeoUI.Theme`). `Style` e `Mode` nela são somente leitura.

> Fonte de verdade: `NeoUI.Theme.pas`, `NeoUI.MainForm.pas`, `NeoUI.CoreShape.pas`.

## 1. Estilo e modo

```pascal
TNeoThemeStyle = (tsFlat, tsNeumorphism, tsClaymorphism);
TNeoThemeMode  = (tmLight, tmDark);
```

No inspetor: `AppTheme.Style` (padrão `tsFlat`) e `AppTheme.Mode` (padrão `tmLight`). Um controle sai do tema com `UseTheme(False)`. O campo que ele escreve fica nele; o que fica vazio continua vindo do papel.

```pascal
uses NeoUI.Theme;

NeoTheme.Style;   // leitura
NeoTheme.Mode;

TNeoThemeManager.Instance.ToggleMode;   // troca claro/escuro e republica THEME_CHANGED
```

Qualquer alteração publicada em `AppTheme` chama `SetTheme` e republica `THEME_CHANGED`. O widget relê o papel no quadro seguinte. Com `{$SCOPEDENUMS ON}`, escreva `TNeoThemeStyle.tsFlat` e `TNeoThemeMode.tmLight`.

## 2. Árvore do inspetor

`AppTheme.Data.ColorsLight` e `AppTheme.Data.ColorsDark` são independentes. Cada um tem quatro papéis e três grupos soltos.

| Caminho | O que guarda |
|---|---|
| `RoleMain` | Janela, canvas, fundo do form |
| `RolePrimary` | Superfície padrão dos widgets. A NaviBar do app lê este papel |
| `RoleSecondary` | Painel de apoio |
| `RoleAccent` | Destaque e ação |
| `Divider`, `Overlay` | Cores soltas, gravadas como estão |
| `ColorList` | `Color00` … `Color15` |

Cada papel (`TNeoRoleSettings`) tem os mesmos grupos:

| Grupo | Conteúdo |
|---|---|
| `Panels` | `Main`, `Primary`, `Secondary`, `Accent`. Cada um tem `Background` (`Color`, `BorderColor`, `Thickness`, `Radius`, `RadiusMulti`, `Elevation`) e `Shadow` (`Color`, `Blur`, `OffsetX`, `OffsetY`, `Spread`, `Inner`) |
| `Buttons` | Estados `Normal`, `Hover`, `Pressed`, `Focused` e `Disabled`. O raio fica em `Background.Radius` de cada estado |
| `Typography` | `FontFamily`, `Title`, `Subtitle`, `Body`, `Caption`, e fundos `BgTransparent`, `BgFilled`, `BgOutlined`, `BgAccent` |
| `Edits` | `Unfocused`, `Focused`, `Warning`, `Error`, `Disabled`, mais `Font` e `Radius` |
| `Bars` | `TrackBar`, `Progress`, `PillSelect`, `Toggle` |
| `Icons` | `Standard`, `Button`, `Text`, `Bar` |
| `Badges` | `Color`, `TextColor`, `BorderColor`, `Thickness`, `Size`, `FontSize` |
| `Waits` | `PrimaryColor`, `SecondaryColor`, `OverlayColor`, `Thickness`. Valor soberano: `Null` não pinta o canal correspondente |
| `NaviBar` | Fundo, `BarHeight`, `Margins`, `IndexSettings`, `Items`, `SelectedItem`. `Items.Badge` e `SelectedItem.Badge` têm `Elevation`. A barra pinta a sombra do selo visível com a elevação do estado atual: `0` não pinta no Flat; no Neumorphism e no Claymorphism, `0` e `1` mantêm o par base |
| `TitleBar` | `Background` da barra, `Buttons` (corpo e ícone do botão), `Title` e `Badges` |

Um estado de botão traz fundo, texto, ícone, sombra e selo. A fonte do inspetor usa `TNeoTextFontWeight` (`Invisible` até `ExtraBlack`; vazio efetivo é `Normal`) e `TSkFontSlant`. O ícone traz `Fill`, `Stroke`, `Thickness` e `Size`. A `Shadow` do estado só entra no Flat: elevação `0` não pinta, e o deslocamento pintado é `OffsetX` e `OffsetY` multiplicados pela elevação. Elevação negativa inverte esse deslocamento. O ripple do botão também só existe no Flat.

A TitleBar do form lê `TitleBar` do próprio papel. O fundo da barra sai de `Background`. O corpo e o glifo do botão saem de `Buttons`. No Neumorphism e no Claymorphism a `Shadow` do botão não é desenhada; a elevação só desloca a geometria fixa do estilo, e `0` ou `1` mantêm o padrão. No Flat, essa elevação liga a `Shadow` do botão. O selo sai de `Badges`. O título sai de `Title`.

**Soberania total do tema:** todos os 4 papéis já nascem populados com cores distintas e prontas para uso (`TNeoThemeData.ResetToDefaults` chamado no `Create`):

| Papel | Light (`ColorsLight`) | Dark (`ColorsDark`) |
|---|---|---|
| `RoleMain` | Canvas `#F8FAFC`, texto `#0F172A`, botões claros `#FFFFFF` | Canvas `#0B1120`, texto `#F8FAFC`, botões `#1E293B` |
| `RolePrimary` | Superfície/cards `#FFFFFF`, texto `#0F172A`, botões neutros `#F1F5F9` | Superfície/cards `#111827`, texto `#F8FAFC`, botões `#1E293B` |
| `RoleSecondary` | Painel de apoio `#F1F5F9`, texto `#334155`, botões `#E2E8F0` | Painel de apoio `#1E293B`, texto `#CBD5E1`, botões `#334155` |
| `RoleAccent` | Destaque/CTA **Deep Navy** `#1E3A5F` (Hover `#162D4C`, Pressed `#0F2038`), texto/ícone `#FFFFFF` | Destaque/CTA **Blue** `#3B82F6` (Hover `#2563EB`, Pressed `#1D4ED8`), texto/ícone `#FFFFFF` |

- **`TAlphaColors.Null` é literal**: definir `Background.Color`, `BorderColor`, `Text.Color` ou `Icon.Fill` como `Null` significa transparente/sem pintura — o framework não substitui por nenhuma cor oculta.
- **Estados de botão e edit**: `Normal`, `Hover`, `Pressed`, `Focused`, `Disabled` (botões) e `Unfocused`, `Focused`, `Warning`, `Error`, `Disabled` (edits) refletem exatamente o que está configurado no tema.
- **Restaurar defaults**: chame `AppTheme.Data.ResetToDefaults` para repopular `ColorsLight` e `ColorsDark` com a paleta oficial do NeoUI.

A barra inferior usa `RolePrimary.NaviBar`. O indicador, o item e o item selecionado saem daí. `Widget.Wait` lê `Waits.PrimaryColor` do próprio papel (`AppTheme.Data.ColorsLight.RolePrimary.Waits` / `ColorsDark`).

```pascal
NeoTheme.Role.Primary.Panels.Primary.Background.Color
NeoTheme.Role.Main.Typography.Body.Color
NeoTheme.ActiveRole(TNeoRole.nrPrimary).Edits.Focused.TextColor
NeoTheme.Colors.Divider
NeoTheme.Colors.Overlay
NeoTheme.Colors.NavibarBackground
NeoTheme.Colors.ColorList[0]
```

O atalho `NeoTheme.Panels` (e `Buttons`, `Typography`, `Edits`, `Bars`, `Badges`) lê só o papel Primary.

## 2.1 Papel do widget

O papel padrão é `Primary` (`TNeoRole.nrPrimary`). O slot do painel também nasce em `Primary`. Qualquer `.Role` grava o papel e volta o slot para `Panels.Primary` desse papel. `.Panel.Main`, `.Panel.Primary`, `.Panel.Secondary` e `.Panel.Accent` escolhem outro slot do papel que já está no controle, devolvem o widget e não têm `.Done`. `.Panel` só permanece se vier depois do `.Role`. No Flat, elevação `0` apaga a sombra do slot. Com elevação diferente de zero, o deslocamento da `Shadow` é multiplicado por esse número. No Neumorphism e no Claymorphism a receita é ignorada e a sombra continua a da elevação. O Edit lê `Edits` do mesmo papel (`Unfocused`, `Focused`, `Warning`, `Error`, `Disabled`). `.Warning(True)` no Edit usa o estado `Warning`.

`.Role` devolve o builder e o valor devolve o widget. Não há `.Done` no papel. Os métodos do widget vêm antes; `.Theme` e o layout vêm depois.

```pascal
Widget.Rectangle
   .Role.Primary
   .Panel.Accent
```

```pascal
Widget.TextButton
   .Caption('Salvar')
   .Role.Accent
   .Theme.StateRaised.Done
   .Align.Top
   .Name('Salvar');

Widget.Rectangle('painel')
   .Role.Secondary
   .Theme.StateFloating.Done
   .Align.Client
   .Name('Painel');
```

Atalhos no próprio widget: `.RoleMain`, `.RolePrimary`, `.RoleSecondary`, `.RoleAccent`, `.RoleDefault`. `.RoleDefault` é Primary.

`.Theme` só liga e desliga o tema e escolhe a elevação. `.Theme.Background(False)`, `.Border(False)`, `.Colors(False)` e `.Shadows(False)` desligam um canal. `.Theme.Ignore` desliga todos. `.Theme('Nome')` copia papel, elevação, travas e interruptores de outro controle e devolve o widget. Nome vazio ou de um controle sem forma levanta exceção. Tamanho e texto não entram nessa cópia.

Estados, no tema Flat:

- `.Theme.StateNone` — sem sombra de tema
- `.Theme.StateRaised` — blur 4, 2 px para baixo
- `.Theme.StateFloating` — blur 8, 4 px para baixo
- `.Theme.StatePressed` — blur 2, 1 px para baixo
- `.Theme.Custom.Elevation(n)` — altura definida pelo programador. No Flat, `n = 0` não desenha sombra. `n > 0` desenha a sombra para baixo e o controle sobe `n` pontos (blur = `2n`). `n < 0` desenha a mesma sombra para cima, por fora, com deslocamento `-n`. `.Elevation(n)` sozinho já entra em `Custom`. O valor é arredondado para inteiro.

No Neumorphism o relevo é o par externo: sombra escura embaixo à direita e brilho claro em cima à esquerda. A altura não segue o tamanho do controle. Elevação `0` e `1` usam o par de um IconButton de 36 px: deslocamento `1,44` e desfoque `2,88`, que são `8` e `16` multiplicados por `36/200`. Cada inteiro acima de `1` soma um ponto real ao deslocamento. O desfoque acompanha esse deslocamento e permanece o dobro dele, para as quinas laterais continuarem cobertas. Na elevação `0` e `1` o desfoque continua `2,88`. Elevação negativa desenha o mesmo par para dentro, e `-1` tem o mesmo deslocamento de `1`. A escura é o preenchimento a 45%, com alfa `0.5` por fora e `0.6` por dentro. A clara anda 65% até o branco. A `Shadow` do tema não entra. `AllowPressed`, na forma, liga esse afundado no ponteiro. O clique do botão usa a elevação do estado normal com o sinal invertido (`0` vira `-1`) e não troca a cor do fundo.

No Claymorphism são três sombras, também fixas no tamanho de 36 px. A externa fica em `6,3` com desfoque `12,24` (`35` e `68` vezes `36/200`). A interna escura fica em `-1,44` com desfoque `2,88`, e a interna clara em `0, 1,98` com desfoque `5,04`. As duas coloridas usam o preenchimento escurecido a 45%, com alfa `0.5` e `0.6`. A clara clareia o preenchimento 65% em direção ao branco. Elevação `0` e `1` mantêm a externa. Cada inteiro acima de `1` soma um ponto real ao deslocamento dela; abaixo de `0` ele vai para o canto oposto, e `-1` tem o mesmo tamanho de `1`. As internas não mudam e o desfoque não acompanha a elevação. A `Shadow` do tema não entra. O clique só encolhe o botão para `0,92` e não inverte a sombra.

Sombra desenhada à mão (`.Shadow...Done`) vale com `StateNone`.

`Thickness` 0 no painel do papel não desenha borda. O raio do papel entra no widget quando o widget não travou o próprio raio. `RadiusMulti` preenchido prevalece sobre `Radius`.

A cor que o programador define no widget trava só aquele campo. O resto relê o papel. `ApplyTheme` devolve o campo travado depois de reaplicar o tema.

- `.Background.Color`, gradiente e `.None` travam o fundo
- `.Border.Color` trava a cor do contorno
- `.Border.Width` trava a espessura. `.Border.Width(0)` tira o contorno
- `.Text.Font.Color`, `.Text.Font.Size`, o peso e `Style.Italic` / `Style.Upright` travam só o que foi escrito
- `.Icon.Color` trava o preenchimento
- `.Theme.Ignore` tira o controle do tema

Trocar claro/escuro ou um campo do `AppTheme` republica `THEME_CHANGED`. O widget guarda o papel, relê a definição e pinta no quadro seguinte. O campo travado fica.

## 3. Optar por NÃO usar o tema (estilo manual)
Quando você quer cor/aparência fixas, ignore o tema no widget:

```pascal
Widget.Text
   .Text.Font.Size(18).Color($FF000000).Done.Done
   .Caption('BR-116')
   .Theme.Ignore.Done;

// Granular:
Widget.Rectangle('bar')
   .UseThemeBackground(False)               // mantém a cor que você definir
   .Background.Color($E0F0FFFF).Done;
```
Builders relacionados (herdados): `.UseTheme(bool)`, `.UseThemeColors(bool)`, `.UseThemeBackground(bool)`, `.UseThemeShadows(bool)`. O papel é `.Role.Primary` (ou `.RoleMain` / `.RoleSecondary` / `.RoleAccent`). A sombra de tema é `.Theme.State…`.

## 4. Utilitário de cores (`TNeoColors`)
`uses NeoUI.Core` para manipular cores:
```pascal
TNeoColors.Blend(c1, c2, 0.5);        // mistura
TNeoColors.WithAlpha($FF2196F3, 0.3); // aplica opacidade
TNeoColors.IsDark(c);                 // luminância
TNeoColors.ContrastColor(c);          // preto ou branco com bom contraste
```

## 5. Aplicar tema a um controle manualmente
```pascal
NeoTheme.ApplyTo(aControl);
NeoTheme.ApplyToForm(aForm);
```

> O widget guarda o papel. `ApplyTo` pede para reler esse papel. `ApplyToForm` pinta o fundo do form com `RoleMain.Panels.Main.Background.Color`. Use `.Theme.Ignore.Done` ou a cor de um campo quando esse campo precisa ficar fixo.

## 6. Estilo Neumorphism (`NeoUI.Style.Neumorphism`)
Quando `AppTheme.Style = TNeoThemeStyle.tsNeumorphism`, o NeoUI utiliza um motor Skia dedicado **Zero-`SaveLayer`** com **6 paletas calibradas** (3 Light + 3 Dark: `npSoftGray`, `npOffWhite`, `npSlateBlue`), 100% isolado de `tsFlat` e `tsClaymorphism`:

```pascal
// Ativar Neumorphism e escolher paleta ao vivo:
TNeoThemeManager.Instance.SetNeuPalette(TNeoNeuPalette.npSoftGray);
TNeoThemeManager.Instance.SetNeuPalette(TNeoNeuPalette.npOffWhite);
TNeoThemeManager.Instance.SetNeuPalette(TNeoNeuPalette.npSlateBlue);
```

- **Configuração (`AppTheme.Data.Neumorphism`)**: `Palette` (`npSoftGray`/`npOffWhite`/`npSlateBlue`), `Depth` (`ndSubtle`/`ndNormal`/`ndDeep`), `IconStyle` (`nisEngraved`/`nisFlat`), `AccentFill` (`Boolean`).
- **Widgets táteis dedicados**: Cards (`Panel.Main`/`Primary`/`Secondary`/`Accent`), Botões (elevado normal / cavidade inset quando pressionado ou `StayPressed`, ícones gravados), `CheckBox` (todos os 10 estilos: sulcos com esfera interna, faders com dial sobre a trilha, rádio com anel elevado, ponto em sulco), `TrackBar` (sulco + esfera sobre a trilha) e `PillSelect` (sulco profundo + marcadores flutuantes + esfera rolando dentro do sulco).
- Manual completo: `C:\Delphi\NeoUI\Manuais\NeoUI.Neumorphism.md`.
