# Receitas (padrões de tela prontos)

Combinações testadas das APIs verificadas. Cada receita é um padrão que você adapta. Veja o esqueleto base em `00_quickstart.md`.

> Todas as chamadas aqui usam APIs confirmadas no código (`NeoUI.*.pas`). Não troque por equivalentes FMX.

## Receita 1 — App de abas (NaviBar + vários frames)
Cada aba é um frame registrado; a `NaviBar` roteia por `.Frame('Nome')`.

```pascal
// Em um frame "shell" (ou direto no fluxo principal), monte a barra inferior:
Children([
  Widget.Layout.Simple('content').Align.Client,   // onde os frames aparecem
  Widget.NaviBar
    .Height(64)
    .AddButton.Icon.Name('home').Done.Text.Value('Início').Done.Frame('HomeFrame').Done
    .AddButton.Icon.Name('map').Done.Text.Value('Mapa').Done.Frame('MapFrame').Done
    .AddButton.Icon.Name('person').Done.Text.Value('Perfil').Done.Frame('ProfileFrame').Done
    .StartIndex(0)
    .Done
]);
```
Cada `HomeFrame`/`MapFrame`/`ProfileFrame` é uma unit separada herdando `TNeoFrameBase`, registrada no `initialization`. Ver `03_layout_and_navigation.md` §3.

## Receita 2 — Carregar dados de API em background e atualizar a UI
Trabalho pesado fora da main thread (`TNeoThreads`), feedback com `LoadingIndicator`, e volta à UI com `TThread.Synchronize`.

```pascal
uses NeoUI.Threads, NeoUI.Widget, NeoUI.Dialogs, NeoUI.Interfaces, System.Classes;

procedure TDashboardFrame.CarregarDados;
begin
  Widget.LoadingIndicator('load').Align.Center.Start;

  TNeoThreads.AddTask('carregarDashboard',
    procedure                          // aAction: roda em background
    var
      LJson: string;
    begin
      LJson := MinhaApi.GetDashboard;  // chamada lenta (HTTP, banco...)

      TThread.Synchronize(nil,         // TODA mutação de UI volta para a main thread
        procedure
        begin
          Widget.Text('lblTotal').Caption('Total: ' + LJson);
          Widget.LoadingIndicator('load').Stop;
        end);
    end,
    procedure(E: Exception)            // aException: tratamento de erro
    begin
      TThread.Synchronize(nil,
        procedure
        begin
          Widget.LoadingIndicator('load').Stop;
          Dialogs.Error.Title('Erro').Text(E.Message).Show;
        end);
    end);
end;
```
Overloads úteis: `AddTask(id, acao)`, `AddTask(id, acao, finally)`, `AddTask(id, acao, finally, onException)`, e versões com `groupID` para limitar concorrência (`RegisterGroup(grupo, maxThreads)`). Ver `07_threads.md`.

## Receita 3 — Formulário com validação
Stack vertical de `Edit` + botão; valide lendo `Widget.Edit('x').Text` e dê feedback com `Dialogs`. Ver o exemplo completo em `00_quickstart.md`.

```pascal
if Widget.Edit('edtEmail').Text.Trim = '' then
begin
  Dialogs.Warning.Title('Atenção').Text('Informe o e-mail.').Show;
  Exit;
end;
Dialogs.Success.Title('Pronto').Text('Cadastro salvo!').Show;
```

## Receita 4 — Lista performática (DataCardList)
Para listas longas use `Widget.DataCardList` (reciclagem visual). Modelo = template + dados.

```pascal
// 1) Registrar o template (uma vez). 2) Alimentar com AddData.
// API completa e métodos AddFieldText/AddFieldPrice/AddFieldImage em 08_datacards.md.
Widget.DataCardList('lista')
  .Align.Client
  // ... RegisterTemplate / AddData conforme 08_datacards.md
  ;
```
> Não use `Widget.Layout.Scroll` + N widgets para listas grandes — use `DataCardList`. Ver `08_datacards.md`.

## Receita 5 — Tela de mapa com marcadores
```pascal
Widget.Map('mapa')
  .ShowUserLocation
  .Zoom(15)
  .Align.Contents
  .OnMapReady(procedure begin AdicionarMarcadores; end);
```
Marcadores, polylines, câmera e eventos completos em `13_maps.md`. GPS em `05_sensors_and_hardware.md`.

## Receita 6 — Comunicação desacoplada entre telas (PubSub)
Tela A publica, tela B reage — sem referência direta entre elas.
```pascal
// Tela A:
Widget.TextButton('btnSalvar').Caption('Salvar')
  .PublishMessageOnClick('DADOS_ATUALIZADOS', '');

// Tela B (no Create):
SubscribeMessage('DADOS_ATUALIZADOS',
  procedure(aMessage: INeoMessage)
  begin
    CarregarDados;
  end);
```
Ver `01_forms_and_routing.md` §3.

## Mapa mental de "qual componente usar"
| Preciso de... | Use |
|---|---|
| Tela nova | unit com `TNeoFrameBase` (`00_quickstart.md`) |
| Empilhar widgets com espaçamento | `Widget.Layout.Stack` |
| Rolagem | `Widget.Layout.Scroll` (1 filho de conteúdo) |
| Grade de cards | `Widget.Layout.UniformGrid` / `Masonry` |
| Lista longa com dados | `Widget.DataCardList` (`08`) |
| Abas | `Widget.NaviBar` (`03`) |
| Entrada de texto | `Widget.Edit` (`02`) |
| Botão | `Widget.TextButton` / `IconButton` (`02`) |
| Aviso/erro/confirmação | `Dialogs.*` (`04`) |
| Espera/progresso | `Widget.LoadingIndicator` (`04`) |
| Gráfico/KPI | `Charts.*` (`09`) |
| Mapa/GPS | `Widget.Map` (`13`) + `Services.Location` (`05`) |
| Trabalho pesado | `TNeoThreads.AddTask` (`07`) |
| Cores/tema | `NeoTheme.Role(...)` / `NeoTheme.Colors.*` (`12`) |
| Catálogo completo | `15_widget_catalog.md` |
