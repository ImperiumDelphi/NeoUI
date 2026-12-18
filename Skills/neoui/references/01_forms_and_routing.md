# Forms e Routing no NeoUI

O NeoUI substitui a navegação tradicional do Delphi (`TForm.Show`) por uma arquitetura de **Frames** (`TNeoFrameBase`) gerenciados por um **FrameManager** e desacoplados por um **Message Bus** (`TNeoMessageBus`). Existe **um único formulário** no app (`TNeoMainForm`); tudo acontece trocando frames dentro dele.

> Fonte de verdade: `NeoUI.FrameBase.pas`, `NeoUI.TitleBar.pas`, `NeoUI.PubSub.pas`, `NeoUI.WidgetBase.pas`, `NeoUI.MainForm.pas`, `NeoUI.FrameManager.pas` + uso real em `uMainFrame.pas`.

## 1. O MainForm (`TNeoMainForm`)
Alicerce do app. Possui `AppFrames` (`Splash`, `Login`, `Main`), `AppTitle`, `AppTheme`, `AppIcons` e `AppImages`. **Nunca crie outros `TForm`.**

`AppTheme` é o tema do aplicativo no Object Inspector. `Style` e `Mode` escolhem o estilo e o claro/escuro. `Data.ColorsLight` e `Data.ColorsDark` guardam a paleta de cada modo. O detalhe da árvore está em `12_theme.md`.

## 2. Telas = Frames (`TNeoFrameBase`)
Toda tela herda de `TNeoFrameBase` (ou `TNeoSplashFrame`, `TNeoLoginFrame`, `TNeoNaviBarFrame`).

> 🥚 **Duas formas de criar a tela:** por código (herdando `TNeoFrameBase`, como abaixo) **ou** pela IDE com as classes "Egg" (`TNeoIDEFrame`, `TNeoIDELoginFrame`, `TNeoIDESplashFrame`, `TNeoIDENaviBarFrame`), que permitem desenho visual no Delphi e montam a UI no evento `OnCreate`. **Pergunte ao usuário qual abordagem ele prefere.** Detalhes completos em `18_ide_eggs.md`.

### Ciclo de vida (override dos métodos protegidos)
- `DoShow` — frame entra em exibição (antes da animação de entrada).
- `DoHide` — frame começa a sair.
- `DoActivate` — frame se torna o ativo/focado.
- `DoDeactivate` — frame perde o foco (outro frame foi aberto por cima).

### Registro e navegação
Registre a classe do frame no `initialization` da unit:

```pascal
initialization
   TNeoFrameManager.Register('MainFrame', TMainFrame);
```

Para exibir/ocultar:
- `GFrameManager.Show('NomeDoFrame')` — exibe o frame (instancia se necessário). `GFrameManager` é a instância global (= `TNeoFrameManager.Current`).
- `Self.HideFrame` — oculta o frame atual; o framework reexibe automaticamente o frame anterior na pilha.

### Exemplo completo de Frame
```pascal
unit App.HomeFrame;
interface
uses
  NeoUI.FrameBase, NeoUI.Widget, NeoUI.Interfaces, NeoUI.FrameManager;

type
  THomeFrame = class(TNeoFrameBase)
  protected
    procedure DoShow; override;
    procedure DoActivate; override;
    procedure NotifyTitleBarButtonClick(const aButtonType: TNeoTitleBarButtonType;
                                        const aIndex: Integer;
                                        const aItem: TNeoTitleBarItem); override;
  public
    constructor Create; override;
  end;

implementation

constructor THomeFrame.Create;
begin
  inherited;

  // Transição animada de entrada/saída (builder Animation)
  Animation
    .EnterSlideFromRight
    .ExitSlideFromRight
    .InterpolationBack
    .Duration(0.35)
    .Done;

  // Barra de título nativa (builder TitleBar)
  TitleBar
    .Title.Caption('Início').Done   // título: Caption(...).Done
    .Back(True)                      // botão voltar visível (overload booleano)
    .Action.IconName('settings').Done  // botão de ação à direita com ícone
    .Done;
end;

procedure THomeFrame.DoShow;
begin
  inherited;
end;

procedure THomeFrame.DoActivate;
begin
  inherited;
end;

procedure THomeFrame.NotifyTitleBarButtonClick(const aButtonType: TNeoTitleBarButtonType;
  const aIndex: Integer; const aItem: TNeoTitleBarItem);
begin
  inherited;
  case aButtonType of
    tbBack:   Self.HideFrame;                 // voltar
    tbAction: GFrameManager.Show('SettingsFrame');
  end;
end;

initialization
  TNeoFrameManager.Register('HomeFrame', THomeFrame);
end.
```

> ❗ O `TNeoTitleBarButtonType` tem apenas `tbBack`, `tbAction`, `tbCustom` (não existe `Add`). O título é `TitleBar.Title.Caption('...').Done` — **não** `TitleBar.Title('...')`. O nome do ícone é `IconName('nome')`. Cor, tamanho e fonte saem do tema. Botões são `Back`/`Action`/`AddButton`, não `LeftButton`/`RightButton`.

### Builder do TitleBar (`TitleBar` no frame → `TNeoTitleBarBuilder`)
- `.Title` → `Caption(s)`. Fonte, cor e alinhamento saem do tema.
- `.Back` → `Visible(bool)`, `IconName('nome')` | atalho `.Back(True)`
- `.Action` → `Visible(bool)`, `IconName('nome')`
- `.AddButton` → `IconName('nome')`, `ClickFrameShow('Frame')`, `ClickFrameHide('Frame')` (botões customizados)
- `.Order` → reordena elementos (`Back/Title/Buttons/Customs/Action`)
- `.Color(c)`, `.Height(n)`, `.Visible(bool)`, e fecha com `.Done`. A barra lê `Role*.TitleBar` do próprio papel: `Background` pinta a barra, `Buttons` pinta o corpo e o glifo, `Title` a fonte do título e `Badges` o selo. O campo escrito no controle fica nele; o vazio continua vindo do papel.
- Atalhos do frame: `AppBarTitle('texto')` grava `TitleDef.Text`. `AppBarVisible`, `AppBarBackButton` e `AppBarActionButton` mudam a visibilidade. No inspetor do frame, `AppTitleBar` só tem `Visible`, `BackButtonVisible`, `ActionButtonVisible` e `BackButtonEnabled`.

## 3. Roteamento por Eventos (PubSub)
Para comunicação **desacoplada** entre telas use o `TNeoMessageBus`.

### Publicar e assinar
```pascal
uses NeoUI.PubSub;

// Publicar (de qualquer lugar):
TNeoMessageBus.Current.Publish('ADD_AO_CARRINHO', 'Produto_123');
```

Em widgets e frames (herdado de `TNeoWidget`) há atalhos:
- `SubscribeMessage(const aCommand: String; aHandler: TNeoMessageHandler): TNeoWidget`
- `PublishMessage(const aCommand: String; const aPayload: TValue)`

O handler recebe um `INeoMessage` (com `Command: String` e `Payload: TValue`):

```pascal
// Quem recebe (ex.: no Create do frame de carrinho):
SubscribeMessage('ADD_AO_CARRINHO',
  procedure(aMessage: INeoMessage)
  begin
    Dialogs.ShowMessage.Text('Produto ' + aMessage.Payload.AsString + ' adicionado!').Show;
  end);
```

### Atalho em botões (sem escrever procedure)
```pascal
Widget.TextButton('btnComprar')
  .Caption('Comprar')
  .PublishMessageOnClick('ADD_AO_CARRINHO', 'Produto_123');
```

> ℹ️ O `TNeoMainForm` também escuta o comando `'App:ShowFrame'` (e `'App:Back'`). Você pode trocar de tela publicando `TNeoMessageBus.Current.Publish('App:ShowFrame', 'HomeFrame')`. Na prática, `GFrameManager.Show('HomeFrame')` é o caminho direto e mais usado.

## 4. Fluxo de Splash e Login
O `TNeoMainForm` mostra `AppFrames.Splash`, cria os frames numa thread (a UI continua livre) e só então esconde o splash e abre Login ou Main. Se o frame mostrado **não** for um `TNeoSplashFrame`, não há espera.

`TNeoSplashFrame` (e a egg `TNeoIDESplashFrame`) tem dois portões. Os dois nascem ligados, então um splash sem animação não segura o boot:

| Flag | Padrão | O que segura |
|---|---|---|
| `AutoStart` | `True` | `False`: a criação dos frames espera `StartFrames` (animação de entrada). |
| `CloseOnFinish` | `True` | `False`: esconder o splash e abrir Login/Main espera `CloseSplash` (animação de saída). |

Eventos, na ordem: `OnCreateStart` → `OnLoadProgress(Sender, aTotal, aCurrent)` a cada frame → `OnCreateEnd`.

```pascal
procedure TMeuSplash.SplashCreate(Sender: TObject; aFrame: TNeoSplashFrame);
begin
  aFrame.AutoStart := False;
  aFrame.CloseOnFinish := False;
  TNeoAnimator.Setup
    .StartFrom(0).FinishAt(1).Duration(0.8)
    .AnimateFloat(procedure(aIteration: Integer; aValue: Single)
      begin
        aFrame.Opacity(aValue);
      end)
    .OnFinish(procedure
      begin
        aFrame.StartFrames;
      end)
    .Start;
end;

procedure TMeuSplash.SplashCreateEnd(Sender: TObject; aFrame: TNeoSplashFrame);
begin
  TNeoAnimator.Setup
    .StartFrom(1).FinishAt(0).Duration(0.4)
    .AnimateFloat(procedure(aIteration: Integer; aValue: Single)
      begin
        aFrame.Opacity(aValue);
      end)
    .OnFinish(procedure
      begin
        aFrame.CloseSplash;
      end)
    .Start;
end;
```

Defina `AutoStart` / `CloseOnFinish` na criação do splash (Object Inspector ou `OnCreate`), antes do boot. `StartFrames` e `CloseSplash` são chamados no fim da animação.

- **Login** (`TNeoLoginFrame`): ao autenticar, chame `HideFrame`. O `DoHide` base publica `'APP_LOGIN_SUCCESS'` e o MainForm exibe a tela principal.
