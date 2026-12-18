# Quickstart — Do problema ao código NeoUI

Leia este doc PRIMEIRO. Ele dá o esqueleto que você deve clonar e o passo a passo para transformar um pedido em código NeoUI que compila.

> Fonte de verdade: estrutura real de `NeoRoute.dpr`, `uMainForm.pas`, `uMainFrame.pas`. APIs detalhadas nos docs `01`–`16`.

## Fluxo de trabalho (siga nesta ordem)
0. **Escolha a abordagem da tela.** Antes de codar, **pergunte ao usuário** (ou prefira a IDE se o projeto já tem `.fmx`/designer): usar uma **classe "Egg" da IDE** (`TNeoIDEFrame` etc., design visual + UI no `OnCreate`) ou **herdar direto de `TNeoFrameBase`** (100% código, UI no `Create`). As duas usam a mesma API por baixo. Ver `18_ide_eggs.md`. O esqueleto abaixo é a abordagem por código.
1. **Identifique as telas.** Cada tela = uma unit com uma classe (herda de `TNeoFrameBase`, ou de `TNeoIDEFrame` na abordagem Egg). Nunca use `TForm`/`TFrame` FMX puros.
2. **Esboce a árvore de UI** com `Widget.Layout.*` + `.Children([...])`. Posicione por `Align` + `Margins`, nunca por coordenadas fixas/âncoras.
3. **Escolha os componentes** consultando `15_widget_catalog.md` (lista oficial). Se não está lá, não existe — não invente.
4. **Ligue ações**: clique → `OnClick`, ou `PublishMessage`/`SubscribeMessage` para comunicação entre telas (`01`).
5. **Trabalho pesado em background** com `TNeoThreads` e volte à UI com `TThread.Synchronize` (`07`).
6. **Feedback** sempre via `Dialogs.*` (`04`). Nunca `TNeoToast.Show`/`TNeoMessage.Create`.
7. **Registre o frame** no `initialization` e navegue com `GFrameManager.Show('Nome')`.

## Projeto novo

No Delphi: **File → New → Other → NeoUI → NeoUI Application** (`NeoUI Multi-Device Application`). O assistente pede o nome e a pasta e abre um app FMX com `TMainForm` (`TNeoMainForm`) e `TMainFrame` (`TNeoIDEFrame`). `AppFrames.Main` já aponta para `MainFrame`. A tela se monta em `TMainFrame.FrameCreate`.

## Como o app é montado (entry point — geralmente já existe)
```pascal
// NeoRoute.dpr
program MeuApp;
uses
  System.StartUpCopy, FMX.Forms,
  uMainForm in 'uMainForm.pas' {MainForm},
  App.HomeFrame in 'App.HomeFrame.pas';   // cada frame entra aqui
begin
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);   // ÚNICO form do app
  Application.Run;
end.
```
```pascal
// uMainForm.pas — herda de TNeoMainForm (não mexa muito aqui)
type
  TMainForm = class(TNeoMainForm)
    procedure ISMainFormCreate(Sender: TObject);   // inicialização global (paths, config)
  end;
```
O `TNeoMainForm` é o único formulário. Tudo são frames trocados dentro dele.

## ESQUELETO CANÔNICO DE UMA TELA (clone isto)
```pascal
unit App.HomeFrame;

interface

uses
  System.SysUtils, System.Classes, System.UITypes,
  NeoUI.Interfaces,      // enums: TNeoAlign, TNeoInputType, TNeoTitleBarButtonType...
  NeoUI.FrameBase,       // TNeoFrameBase
  NeoUI.FrameManager,    // GFrameManager / Register
  NeoUI.Widget,          // fábrica Widget.*
  NeoUI.Dialogs,         // Dialogs.*
  NeoUI.Theme;           // NeoTheme (cores)

type
  THomeFrame = class(TNeoFrameBase)
  private
    procedure DoLogin;
  protected
    procedure DoActivate; override;   // chamado quando a tela vira a ativa
    procedure NotifyTitleBarButtonClick(const aButtonType: TNeoTitleBarButtonType;
      const aIndex: Integer; const aItem: TNeoTitleBarItem); override;
  public
    constructor Create; override;     // monte a UI AQUI
  end;

implementation

constructor THomeFrame.Create;
begin
  inherited;   // SEMPRE primeiro

  TitleBar
    .Title.Caption('Bem-vindo').Done
    .Back(False)
    .Done;

  // Árvore declarativa: Stack vertical (tem Spacing/Orientation) preenchendo o frame.
  // Obs.: num Stack o próprio container empilha os filhos — não defina Align por filho.
  Widget.Layout.Stack('root')
    .Orientation(TNeoStackOrientation.Vertical)
    .Spacing(14)
    .Padding(20)
    .Align.Contents
    .Children([
      Widget.Text('lblTitulo').Caption('Entrar'),   // TNeoText usa .Caption
                                                    // (TNeoTitleText usa .TitleCaption/.SubtitleCaption)

      Widget.Edit('edtEmail')
        .LabelText('E-mail')
        .InputType.Email,

      Widget.Edit('edtSenha')
        .LabelText('Senha')
        .Password(True),

      Widget.TextButton('btnEntrar')
        .Caption('Entrar')
        .OnClick(procedure (Sender: TObject)
                 begin
                   DoLogin;
                 end)
    ]);
end;

procedure THomeFrame.DoLogin;
begin
  if Widget.Edit('edtEmail').Text = '' then
  begin
    Dialogs.Warning.Title('Atenção').Text('Informe o e-mail.').Show;
    Exit;
  end;
  GFrameManager.Show('DashboardFrame');
end;

procedure THomeFrame.DoActivate;
begin
  inherited;
  // recarregar dados toda vez que a tela aparece, se necessário
end;

procedure THomeFrame.NotifyTitleBarButtonClick(const aButtonType: TNeoTitleBarButtonType;
  const aIndex: Integer; const aItem: TNeoTitleBarItem);
begin
  inherited;
  case aButtonType of
    tbBack: Self.HideFrame;
  end;
end;

initialization
  TNeoFrameManager.Register('HomeFrame', THomeFrame);
end.
```

## Regras que evitam erro de compilação
- `inherited;` é a **primeira** linha de `Create`, `DoActivate`, etc.
- Crie widgets **sempre** pela fábrica `Widget.X` / `Widget.X('nome')` — nunca `var L: TNeoX; L := TNeoX.Create`.
- **Nome só se for referenciar depois.** Prefira anônimo (`Widget.TextButton`). Nome global polui o App inteiro (não é escopo do pai como no FMX). Eggs: `ClassePai.NomeFilho`. Ver regra 2.1 do `SKILL.md` e `15_widget_catalog.md`.
- Encerre sub-builders com `.Done` (`.Text...Done`, `.Title...Done`, `.Icon...Done`, `.Theme...Done`).
- Em `Widget.Text`: `.Caption` / `.AutoWidth` **logo após** `.Text....Done`, **antes** de `.UseTheme(...)`. Depois de `UseTheme` o tipo não expõe `Caption` (`E2003`).
- Se usar `TAlphaColor` / `TAlphaColors`, declare `System.UITypes` no `uses`.
- Hierarquia com `.Child(...)` / `.Children([...])` — nunca `.Parent(...)`.
- Posição com `Align`/`Margins`/`Padding` (`TNeoAlign`), nunca `TAlignLayout` FMX.
- Para pegar de novo um widget **nomeado de propósito**: `Widget.Edit('edtEmail')` ou `Widget.Text('MeuFrame.lblTitulo')`.
- `uses` mínimo: `NeoUI.FrameBase, NeoUI.FrameManager, NeoUI.Widget, NeoUI.Interfaces` + (`NeoUI.Dialogs`, `NeoUI.Services`, `NeoUI.Charts`, `NeoUI.Theme`, `NeoUI.PubSub`) conforme o que usar.

Para padrões prontos de telas inteiras (lista, formulário, abas, dados em background, mapa), veja `17_recipes.md`.
