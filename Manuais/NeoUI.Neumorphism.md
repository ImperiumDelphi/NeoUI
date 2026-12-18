# NeoUI.Style.Neumorphism — Motor Tátil de Neumorphism

O módulo `NeoUI.Style.Neumorphism` implementa o estilo visual **Neumorphism** do NeoUI com arquitetura **Zero-`SaveLayer` / Zero-Alocação por Frame** (60–120 FPS em Android, iOS e Windows), totalmente isolado dos estilos `tsFlat` e `tsClaymorphism`.

---

## 1. Filosofia & 6 Paletas Calibradas

No Neumorphism verdadeiro, luz e sombra só funcionam corretamente quando a superfície tem luminância intermediária (nunca branco puro `#FFFFFF` nem preto puro `#000000`). Por isso o NeoUI oferece **6 paletas calibradas** (3 Light + 3 Dark), derivadas automaticamente de `AppTheme.Mode` + `AppTheme.Data.Neumorphism.Palette`:

| Paleta (`TNeoNeuPalette`) | Light (`tmLight`) | Dark (`tmDark`) | Caráter Visual |
|---|---|---|---|
| `npSoftGray` *(padrão)* | `#E2E4E8` | `#242528` | Cinza neutro puro de estúdio |
| `npOffWhite` | `#ECEAE4` | `#262421` | Off-white / pedra quente acolhedora |
| `npSlateBlue` | `#D2DFEE` | `#162235` | Azul-ardósia frio de precisão instrumental |

Cada paleta define automaticamente `Surface`, `SurfaceLight`, `SurfaceDark`, `GrooveFloor`, `LightShadow`, `DarkShadow`, `IconGradStart`, `IconGradEnd`, `TextPrimary` e `TextMuted`.

---

## 2. Configuração no `AppTheme` e Troca ao Vivo

No Object Inspector (`TNeoMainForm.AppTheme.Data.Neumorphism`) ou via código:

```pascal
Uses
   NeoUI.Interfaces,
   NeoUI.Theme;

// Ativar Neumorphism com paleta calibrada ao vivo:
TNeoThemeManager.Instance.SetNeuPalette(TNeoNeuPalette.npSoftGray);
TNeoThemeManager.Instance.SetNeuPalette(TNeoNeuPalette.npOffWhite);
TNeoThemeManager.Instance.SetNeuPalette(TNeoNeuPalette.npSlateBlue);

// Alternar Light / Dark mantendo o estilo e a paleta:
TNeoThemeManager.Instance.ToggleMode;

// Voltar para Flat a qualquer momento (sem regressões):
TNeoThemeManager.Instance.SetTheme(TNeoThemeStyle.tsFlat, NeoTheme.Mode);
```

### Propriedades de `TNeoNeumorphismSettings` (`AppTheme.Data.Neumorphism`)

- **`Palette`** (`TNeoNeuPalette`): `npSoftGray`, `npOffWhite`, `npSlateBlue`.
- **`Depth`** (`TNeoNeuDepth`): `ndSubtle`, `ndNormal`, `ndDeep` (controla deslocamento e desfoque globais).
- **`IconStyle`** (`TNeoNeuIconStyle`):
  - `nisEngraved` *(padrão)*: aplica gradiente diagonal (`MakeEngravedIconShader`) que simula ícone gravado/entalhado na superfície; acende na cor `Accent` quando pressionado.
  - `nisFlat`: ícone plano com cor sólida calibrada.
- **`AccentFill`** (`Boolean`, default `False`): quando `True`, botões com `.Role.Accent` preenchem o fundo com a cor de destaque em vez de monocromático.

---

## 3. Comportamento por Widget

### Cards e Painéis (`NeoUI.CorePath`)
- `Panel.Main`: fundo plano contínuo (`Surface`), sem sombra — o "tecido" único da tela.
- `Panel.Primary`: platô suave elevado (`ndSubtle`) para cards de agrupamento.
- `Panel.Secondary`: bandeja escavada em sulco (`DrawInsetRect`, `ndSubtle`).
- `Panel.Accent`: destaque elevado nítido (`ndNormal`).

### Botões (`TNeoTextButton`, `TNeoIconButton`, `TNeoIconTextButton`, `TNeoElasticButtonGroup`)
- Estado normal: superfície elevada (`DrawRaisedRect`).
- Pressionado ou `.StayPressed(True)` ativo: superfície afundada em cavidade (`DrawInsetRect` com `Surface`), texto e ícone acendem em `Accent`.
- Ícones respeitam `IconStyle` (`nisEngraved` com gradiente diagonal ou `nisFlat`).
- `TNeoElasticButtonGroup` aplica automaticamente o relevo monocromático ou colorido por botão.

### CheckBox — 10 Estilos Táteis (`NeoUI.CheckBox`)
- **`ctSwitch` / `ctPill`**: sulco pílula profundo (`ndDeep`) monocromático com esfera 3D rolando **dentro** do sulco e micro-LED `Accent` no centro da bolinha.
- **`ctSwitchSquare`**: sulco retangular profundo com bloco quadrado elevado e traço `Accent` interno.
- **`ctCheckBox` / `ctCheckCircle`**: caixa ou círculo elevado com marca ✓ gravada em gradiente animado.
- **`ctRadioButton`**: anel elevado (`DrawRaisedRing`) + cavidade côncava + núcleo `Accent` com gradiente vertical.
- **`ctDot`**: cavidade profunda preenchida com gradiente vertical `Accent` + esfera branca elevada.
- **`ctTrack` / `ctTrackSquare`**: trilha em sulco profundo com dial circular ou quadrado elevado **acima** do sulco.
- **`ctCheck`**: apenas a marca ✓ gravada diretamente na superfície.

### TrackBar, PillSelect e Wavy (`NeoUI.TrackBar`, `NeoUI.PillSelect`, `NeoUI.WavyProgressIndicator`, `NeoUI.WavyTracker`)
- **TrackBar**: sulco profundo (`ndDeep`) monocromático + esfera 3D elevada com ponto `Accent` (preenchimento colorido apenas em `AsProgressBar`).
- **PillSelect**: cápsula em sulco profundo (`ndDeep`) + marcadores flutuantes (`DrawGrooveBead`) + esfera 3D rolando dentro do sulco.
- **WavyProgress / WavyTracker**: trilha inativa em sulco (`DrawInsetRect` / `DrawInsetArc`), onda ativa em cordão 3D `Accent` (`DrawRaisedAccentPath`) e thumb 3D elevado (`Circle`/`Diamond`/`Barb`).

### Inputs, Seletores e PopUps (`NeoUI.Edit`, `NeoUI.ComboBox`, `NeoUI.ColorSelect`, `NeoUI.SplitButton`, `NeoUI.Dialogs.PopUp`)
- **Edit / ComboBox / ColorSelect**: contorno retangular em alto-relevo (`DrawRaisedOutline`) sem caixa opaca; quando o `Prompt` sobe (`ptAbove`), o contorno abre com terminações arredondadas suaves (`TSkStrokeCap.Round`). Ícones prefixo/sufixo renderizam em relevo/gravados.
- **PopUps (`TNeoPopUp`, listas de `ComboBox` e `SplitButton`)**: painel elevado em `Surface`, itens neutros sem caixa e item selecionado em tecla afundada (`StayPressed`).

### Rating (`NeoUI.Rating`)
- Estrelas vazias em molde entalhado inflado (`DrawEngravedShape`); estrelas preenchidas e meias-estrelas renderizadas com gradiente luminoso (`DrawGradientShape`) encaixado dentro do molde.

### Navegação e Cabeçalhos (`NeoUI.TitleBar`, `NeoUI.NaviBar`, `NeoUI.StepIndicator`)
- **TitleBar**: superfície contínua (`Surface`), título `TextPrimary` e botões circulares/arredondados em alto-relevo com ícones gravados.
- **NaviBar**: dock elevado em `Surface` com abas em teclas individuais elevadas e aba ativa afundada respeitando as cores de `SelectedItem` do tema.
- **StepIndicator**:
  - `Circles`: conectores contínuos em sulco profundo com tubo cilíndrico 3D `Accent` correndo centralizado no sulco e discos elevados/encaixados.
  - `Dots`: bandeja contínua em sulco com contas flutuantes (`DrawGrooveBead`) e cápsula 3D ativa.
  - `Segmented` / `Pills`: margens laterais de 12pt; segmentos de 12pt em tubo 3D no sulco e pílula ativa afundada.

### Calendário e Agenda (`NeoUI.WeekStrip`, `NeoUI.DatePickers`)
- **WeekStrip**: cursor de régua de calendário em contorno 3D elevado (`DrawRaisedOutline` com matiz `Accent`) ao redor do dia selecionado.
- **DatePicker / DateRangePicker / DatePickerDialog**:
  - Fundo contínuo em `Surface` sem caixa branca interna.
  - Botões de navegação (`<`, `>`, alternar mês/ano) em botões circulares elevados com ícones gravados.
  - Cabeçalho de dias da semana (`D S T Q Q S S`) em teclas quadradas sutis elevadas, com **domingos** destacados em vermelho suave (`#E03E3E` Light / `#F87171` Dark).
  - Dia selecionado em disco circular convexo elevado (`nsConvex`) com texto `Accent` (preservando os marcadores de eventos); dia atual (quando não selecionado) em encaixe circular sutil (`DrawInsetRect`).
  - Grade de meses com mês selecionado em pílula afundada (`DrawInsetRect`) e texto `Accent`.

### Gráficos (`NeoUI.Chart.*`)
- **ProgressGrid / DonutGrid (`NeoUI.Chart.ProgressGrid`, `NeoUI.Chart.DonutGrid`)**: trilhas lineares e anéis circulares em sulco profundo (`ndDeep`) com tubo cilíndrico 3D colorido (`DrawRaisedAccentPath`) correndo dentro da canaleta e mostrador circular central elevado no DonutGrid.
- **Funil (`NeoUI.Chart.ProcessFlow`)**: trapézios curvos em 2 passes (`DrawRaisedShapeShadowsOnly` → `DrawRaisedShapeSurfaceOnly` com gradiente convexo 3D em 3 paradas + chanfro especular de `1px`).
- **Radar (`NeoUI.Chart.Radar`)**: ordenação automática por volume (maior embaixo em `ndNormal` → menor por cima em `ndDeep`, projetando sombra 3D sobre a série externa) + vértices em esferas 3D elevadas (`DrawRaisedSphere`).
- **Gauge (`NeoUI.Chart.Gauge`)**: arco escavado (`DrawEngravedShape`) com zonas semânticas sutis + tubo 3D colorido (`DrawRaisedAccentPath`) + ponteiro instrumental e halo integrado à superfície.
- **Pizza / Donut (`NeoUI.Chart.PieDonut`)**: bacia circular escavada (`ndDeep`), fatias 3D em 2 passes e mostrador central elevado acompanhando o morphing **Donut ↔ Pizza**.
- **Cartesiano (`NeoUI.Chart.Cartesian`)**: linhas de grade em micro-sulco gravado (2 traços `DarkShadow` + `LightShadow`), barras verticais/horizontais 3D em 2 passes, curvas em cordão 3D (`DrawRaisedAccentPath`), marcadores em esferas 3D (`DrawRaisedSphere`) e pílulas de referência elevadas.
- **Resumo Executivo / MetricStrip (`NeoUI.Chart.MetricStrip`)**: mini-cards elevados em `Surface` em 2 passes (`ndSubtle`), barra vertical esquerda em sulco profundo (`ndDeep`) com tubo 3D colorido por dentro, pílula de delta em sulco sutil com matiz claro legível e mini-sparkline em cordão 3D.

### Instrumentos de Sensores (`NeoUI.Compass`, `NeoUI.Sensors.Widgets`)
- **Bússola (`Widget.Compass`)**: bezel circular elevado + bacia interna escavada (`ndDeep`), agulha bicolor 3D em 2 passes (`DrawRaisedShapeShadowsOnly` / `DrawRaisedShapeSurfaceOnly`), pivô em esfera 3D (`DrawRaisedSphere`) e pílula de graus/µT em sulco sutil.
- **Inclinômetro (`Widget.Inclinometer`)**: Nível Bolha com bezel elevado + bacia côncava (`ndDeep`) + bolha em esfera 3D (`DrawRaisedSphere`); Horizonte Artificial encaixado em bezel elevado; leitura em pílula escavada.
- **Acelerômetro 3D (`Widget.AccelerometerMeter`)**: radar G-Force em bacia circular escavada (`ndDeep`), vetor G em cordão 3D (`DrawRaisedAccentPath`), ponto G em esfera 3D (`DrawRaisedSphere`) e barras bidirecionais X/Y/Z em sulco profundo com tubo 3D.
- **Giroscópio 3D (`Widget.GyroscopeMeter`)**: base circular elevada, 3 anéis orbitais em canaletas escavadas (`DrawInsetArc`) com arcos em tubo 3D (`DrawRaisedAccentPath`), mostrador central convexo elevado e barras bidirecionais X/Y/Z em sulco profundo.

---

## 4. Passe Unificado de Sombras (`UnifiedShadows` / `PaintShadow`)

Qualquer container (`TNeoCoreControl` e subclasses — layouts, painéis, `SplitButton`, `ElasticButtonGroup`, etc.) pode ativar o passe de sombras em 2 camadas para irmãos contíguos:

```pascal
MeuContainer.UnifiedShadows(True); // ou PropSiblingShadowPass := True
```

Quando ativo:
1. **Passe 1 (`PaintShadow`)**: projeta as sombras externas (`Inner = False`) de todos os irmãos visíveis atrás dos corpos (em `tsNeumorphism` direto via `DrawRaisedShadowsOnly`; em `tsFlat` e `tsClaymorphism` via cache GPU `FShadowBuffer`).
2. **Passe 2 (`Paint`)**: pinta corpo, borda e **sombras internas** (`Inner = True` / `DrawInsetRect`) + conteúdo de cada irmão, impedindo que a sombra externa de um botão/card invada o vizinho.

`TNeoSplitButton` e `TNeoElasticButtonGroup` já habilitam `UnifiedShadows(True)` automaticamente.

---

## 5. Primitivas Skia Reutilizáveis (`TNeoNeu`)

Desenvolvedores de widgets customizados podem reutilizar diretamente as primitivas de `NeoUI.Style.Neumorphism`:

```pascal
TNeoNeu.DrawRaisedRect(aCanvas, LRect, LRadius, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsConvex);
TNeoNeu.DrawInsetRect(aCanvas, LRect, LRadius, TNeoNeuDepth.ndNormal, LTok.Surface, 1.0);
TNeoNeu.DrawRaisedSphere(aCanvas, LCenter, LRadius, LAccentDot, True);
TNeoNeu.DrawGrooveBead(aCanvas, LCenter, 3.0);
TNeoNeu.DrawRaisedRing(aCanvas, LCenter, LOuterR, LStrokeW);
TNeoNeu.DrawRaisedAccentPath(aCanvas, LPath, LStrokeW, LAccent);
TNeoNeu.DrawInsetArc(aCanvas, LRect, LStartDeg, LSweepDeg, LThickness);
TNeoNeu.DrawRaisedOutline(aCanvas, LRect, LRadius, 2.0, TNeoNeuDepth.ndNormal, LAccent, LGapL, LGapR);
TNeoNeu.DrawEngravedShape(aCanvas, LPath);
TNeoNeu.DrawRaisedShape(aCanvas, LPath, LColor);
TNeoNeu.DrawGradientShape(aCanvas, LPath, LColor);
LShader := TNeoNeu.MakeEngravedIconShader(LBounds, LIsPressed);
```
