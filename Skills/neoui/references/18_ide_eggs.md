# Classes "Egg" da IDE (`TNeoIDE*`) — design visual no Delphi

O NeoUI oferece duas formas de criar telas e componentes:

1. **Por código** — herdando direto de `TNeoFrameBase` / `TNeoDataCard` / `TNeoWidget` e montando tudo com a fábrica `Widget` (ver `00_quickstart.md`).
2. **Pela IDE (classes "Egg")** — herdando de `TNeoIDEFrame` / `TNeoIDEDataCard` / `TNeoIDEWidget`, que são **cascas FMX nativas** colocáveis no designer visual do Delphi.

> **"Egg" (ovo):** a classe `TNeoIDE*` é um `TControl` FMX desenhável na IDE. Em runtime ela **choca** o objeto NeoUI real lá dentro (`CreateFrameBase`/`CreateWidgetBase`) e repassa todas as configurações feitas no Object Inspector para o objeto criado.

> ⚠️ **Regra de fluxo:** sempre que precisar criar um frame/card/widget, **pergunte ao usuário** se ele quer usar a classe da IDE (Egg, com design visual) ou herdar direto da classe base (100% código). Se ele não responder, **prefira a Egg** quando houver um `.fmx`/projeto com designer; prefira código quando for geração programática/dinâmica.

> Fonte de verdade: `NeoUI.Frame.IDE.pas`, `NeoUI.LoginFrame.IDE.pas`, `NeoUI.SplashFrame.IDE.pas`, `NeoUI.NaviBarFrame.IDE.pas`, `NeoUI.DataCard.IDE.pas`, `NeoUI.Widget.IDE.pas`, `Experts\NeoUI.IDE.Frame.pas`.

## 0. Como habilitar o NeoUI em um projeto FMX novo (Menu do Projeto)
Não existe mais Wizard de criação de projeto (evitando dependência de versão do Delphi):
1. Crie normalmente um **Multi-Device Application → Blank Application** no Delphi.
2. Clique com o botão direito no nome do projeto no **Project Manager** e clique em **Enable NeoUI** *(habilitado apenas para projetos FMX em branco com 1 único form sem código/componentes; em projetos FMX com código aparece desabilitado)*.
3. O expert habilita o **Skia** no projeto e no `.dpr`, altera o form principal de `TForm` para `TNeoMainForm` (tudo em memória; você salva quando quiser) e passa a exibir o submenu **NeoUI** (New Frame, New Widget, New DataCard, New NaviBarFrame, New SplashFrame, New LoginFrame).

## 1. Como funciona o "Egg"
- A unit do projeto declara um descendente da Egg, com `{$R *.fmx}` (tem um arquivo de design visual):
```pascal
unit uGerenciadorSNV;
interface
uses
  System.SysUtils, System.Classes, FMX.Types, FMX.Controls, FMX.Forms,
  NeoUI.Frame.IDE, NeoUI.FrameBase;
type
  TGerenciadorSNV = class(TNeoIDEFrame)   // herda da Egg
  end;
var
  GerenciadorSNV: TGerenciadorSNV;
implementation
{$R *.fmx}                                 // superfície de design
end.
```
- No `.dpr`, é criado como um "form" normal:
```pascal
Application.CreateForm(TGerenciadorSNV, GerenciadorSNV);
```
- Em **design time** você arrasta o componente na tela e configura propriedades no Object Inspector (cor, cantos, título, animação, botões...).
- Em **runtime** (`Loaded`), a Egg:
  1. cria o frame NeoUI real (`TNeoFrameBase`),
  2. aplica nele todas as propriedades configuradas,
  3. registra automaticamente no `TNeoFrameManager` pelo `Name` → você navega com `GFrameManager.Show('GerenciadorSNV')`.

## 2. Eggs de Frame disponíveis
| Egg (IDE) | Unit | Frame interno criado | Acesso tipado |
|---|---|---|---|
| `TNeoIDEFrame` | `NeoUI.Frame.IDE` | `TNeoFrameBase` | `FrameBase` |
| `TNeoIDELoginFrame` | `NeoUI.LoginFrame.IDE` | `TNeoLoginFrame` | `LoginFrame` |
| `TNeoIDESplashFrame` | `NeoUI.SplashFrame.IDE` | `TNeoSplashFrame` | `SplashFrame` |
| `TNeoIDENaviBarFrame` | `NeoUI.NaviBarFrame.IDE` | `TNeoNaviBarFrame` | (via `BeginConfig` interno) |

### Propriedades publicadas de `TNeoIDEFrame` (Object Inspector)
- **Layout:** `Align`, `Anchors`, `Position`, `Size`, `Width`, `Height`, `Visible`, `Margins`, `Padding`.
- **Aparência:** `BackgroundColor`, `CornerRadius`.
- **`AppAnimation`** (grupo): `ShowTransition`, `HideTransition`, `Duration`, `Interpolation`.
- **`AppTitleBar`** (grupo): `Visible`, `BackButtonVisible`, `ActionButtonVisible`, `BackButtonEnabled`. Texto, ícone e cor ficam no código (`TitleBar.Title.Caption`, `IconName`) e no tema.

### Eventos de `TNeoIDEFrame`
Todos entregam o frame real como parâmetro:
```pascal
TNeoIDEFrameEvent = procedure(Sender: TObject; aFrame: TNeoFrameBase) of object;
```
- `OnCreate`, `OnDestroy`, `OnShow`, `OnHide`, `OnActivate`, `OnDeactivate`
- `OnTitleBarButtonClick`, `OnTitleBarButtonLongClick`
- `OnReceiveMessage(Sender; const aMessage: INeoMessage)`

### Onde colocar a UI da tela
No handler **`OnCreate`** você recebe o frame real e monta a árvore com a fábrica `Widget` (mesma API do doc `00`/`03`).  
Prefira controles **anônimos**; nomeie só o que for atualizar depois (namespace global — ver `15_widget_catalog.md`):
```pascal
procedure TGerenciadorSNV.FrameOnCreate(Sender: TObject; aFrame: TNeoFrameBase);
begin
  aFrame.Children([
    Widget.Text.Caption('Conteúdo do frame'),           // anônimo
    Widget.TextButton.Caption('OK')                     // anônimo
      .OnClick(procedure (S: TObject) begin aFrame.HideFrame; end)
  ]);
end;
```
Ou arraste `TNeoIDEWidget`/`TNeoIDEDataCard` como filhos no próprio designer.

### Nomes iguais nas Eggs — referência `ClassePai.NomeFilho`
Nas cascas IDE, filhos de pais diferentes podem ter o **mesmo** `Name` local. Para achar o certo no registro NeoUI, use a notação pontuada (implementada em `Widget.FindControl`):

```pascal
// Pai (Egg / frame / widget nomeado) . Filho
Widget.Text('GerenciadorSNV.lblStatus').Caption('Ok');
Widget.IconButton('CameraFrame.TakePhoto').Icon.Angle(90).Done;
```

Sem o prefixo do pai, `Widget.Text('lblStatus')` resolve no namespace **global** e pode pegar (ou recriar) o controle errado.

### Splash com progresso e portão de boot
`TNeoIDESplashFrame` repassa o `TNeoSplashFrame` interno. No Object Inspector:

- `AutoStart` (padrão `True`). `False` segura a criação dos frames até `SplashFrame.StartFrames` — use na animação de entrada.
- `CloseOnFinish` (padrão `True`). `False` segura o fechamento do splash (e a abertura de Login/Main) até `SplashFrame.CloseSplash` — use na animação de saída.
- `OnCreateStart` / `OnCreateEnd` `(Sender; aFrame: TNeoSplashFrame)`.
- `OnLoadProgress(Sender; aFrame: TNeoSplashFrame; const aTotal, aCurrent: Integer)`.

Com os dois flags em `True`, o boot não espera. O exemplo de animação está em `01_forms_and_routing.md` (seção "Fluxo de Splash e Login"). No `OnCreate` da egg, `aFrame` é o `TNeoSplashFrame`: dê `aFrame.AutoStart := False` ali, e chame `aFrame.StartFrames` no fim da animação.

### NaviBar montada na IDE
`TNeoIDENaviBarFrame` expõe:
- `FloatingButtons`, `StartIndex`, `OnChange`. `NaviBarColor` não aparece neste egg.
- `NaviBarSettings` (grupo): `Height`, margens, `Position` (`Top`/`Bottom`), `Color` (fundo da barra; `Null` deixa a cor do tema), `IconColor` (ícone quando o `IconColor` do botão é `Null`; `Null` usa a cor do tema), `SelectIconColor` (ícone do botão ativo; `Null` usa a cor de seleção do tema), `TextColor` (texto quando o `TextColor` do botão é `Null`; `Null` usa a cor de texto do tema), `SelectTextColor` (texto do botão ativo; `Null` usa a cor de texto selecionado do tema), `FontSize` (tamanho do título de todos os ícones; `0` deixa o tamanho do tema), `FontWeight` (`TSkFontWeight`, padrão `Normal`), `BorderColor`, `BorderThickness`, cantos, `IndexSettings` e `Badge`. O fallback do tema é `AppTheme.Data.ColorsLight` ou `ColorsDark`, papel `RolePrimary`, grupo `NaviBar`.
- `IndexSettings`: `Color` (`Null` deixa o indicador do tema), `BorderColor`, `BorderThickness`, margens e raios.
- `Badge` (grupo em `NaviBarSettings`, vale para todos os botões): `HorzAlign` / `VertAlign` (`TNeoBadgeAlignment`, padrão canto superior direito), `MidOnBorder` (`True` deixa metade do selo para fora do canto; `False` encosta o selo inteiro na borda de dentro), `Size` (`0` deixa a altura de 24), `Color` e `TextColor` (`Null` deixa a cor do tema).
- `NaviBarButtons` (**coleção** editável no Object Inspector): cada item tem `IconName`, `IconColor`, `SelectIconColor`, `TextValue`, `TextColor`, `SelectTextColor`, `FrameName` (roteia para o frame), `Margin`, `Corners`, `Badge` (texto do selo; vazio oculta), `BadgeColor` e `BadgeTextColor`. Nessas duas cores, `Null` usa `NaviBarSettings.Badge`; se essa também for `Null`, fica a cor do tema. `SelectIconColor` e `SelectTextColor` valem só no botão ativo; `Null` usa a cor de seleção da barra e, se essa também for `Null`, a do tema. Em runtime, `SetBadge(índice, valor)` no frame troca só o texto do selo daquele botão.
- `IconName` e `FrameName` abrem lista no inspetor (seta `>`). Duplo clique ou a seta mostram os nomes. `IconName` lista os ícones do registro (embutidos e do projeto). `FrameName` lista os frames do projeto, a mesma lista de `Splash` / `Login` / `Main`.

## 3. Eggs de Widget / Card
### `TNeoIDEWidget` (→ `TNeoWidget`) e `TNeoIDEClickableWidget`
Unit `NeoUI.Widget.IDE`. Propriedades:
- `Background` (grupo), `Shadow` (grupo), `ThemeSettings` (`UseTheme`, `UseThemeBackground`).
- `ListenToMessages: TStrings` — comandos PubSub que o widget escuta (preenche na IDE).
- Eventos: `OnCreate`/`OnDestroy` `(Sender; aWidget: TNeoWidget)`, `OnMessageReceive(Sender; const aCommand: String; const aPayload: TValue)`.

`TNeoIDEClickableWidget` adiciona **roteamento declarativo** (sem código):
- `OnClick`, `OnLongClick`.
- `ClickOpenFrame` / `ClickCloseFrame` (e versões `Long*`) — abre/fecha frame ao clicar.
- `MsgToFrame` / `MsgCommand` / `MsgPayload` (e `MsgLong*`) — publica mensagem PubSub ao clicar.

Exemplo real (`uDownloadSNV.pas`):
```pascal
type
  TDownloadSNV = class(TNeoIDEWidget)
    procedure ISIDEWidgetCreate(Sender: TObject; aWidget: TNeoWidget);
    procedure ISIDEWidgetMessageReceive(Sender: TObject; const aCommand: string; const aPayload: TValue);
  end;
```

### `TNeoIDEDataCard` (→ `TNeoDataCard`)
Unit `NeoUI.DataCard.IDE`. Propriedades:
- `BackgroundColor`, `BorderColor`, `BorderThickness`, `CornerRadius`, `ShadowColor`, `ShadowBlur`, `Margins`, `Padding`.
- `ThemeSettings`, `ListenToMessages: TStrings`.
- Eventos: `OnCreate`/`OnDestroy` `(Sender; aCard: TNeoDataCard)`, `OnMessageReceive`.

## 4. Egg vs. classe base — quando usar cada uma
| Critério | Egg (`TNeoIDE*`) | Classe base (`TNeoFrameBase`...) |
|---|---|---|
| Fluxo | Design visual no Object Inspector + eventos | 100% código (fluent) |
| Arquivo | tem `.fmx` (`{$R *.fmx}`) | só `.pas` |
| Criação | `Application.CreateForm(...)` | `TNeoFrameManager.Register(...)` + `Show` |
| Registro p/ navegação | automático pelo `Name` (em `Loaded`) | manual no `initialization` |
| Montagem da UI | no `OnCreate(aFrame)` ou filhos no designer | no `Create` override |
| Melhor para | quem prefere arrastar/configurar visualmente | geração por IA, telas dinâmicas, controle total |

**Acesso ao objeto real:** sempre disponível — `FrameBase` (ou `LoginFrame`/`SplashFrame`), `WidgetBase`, e o parâmetro `aFrame`/`aWidget`/`aCard` dos eventos. Toda a API fluente dos docs `01`–`16` se aplica a esse objeto interno.

> Resumo para a IA: ao criar um frame/card/widget, **pergunte ao usuário** se prefere Egg (IDE) ou herança direta. Com Egg, monte a UI no `OnCreate` usando a mesma fábrica `Widget`; sem Egg, monte no `Create` do frame. As duas formas usam exatamente a mesma API NeoUI por baixo.
