# Experts NeoUI — Produtividade na IDE Delphi

Todos os Experts, Wizards, Classes "Egg" e módulos de Code Insight do NeoUI estão concentrados no pacote único **[NeoUIFMX.dpk](../Install/NeoUIFMX.dpk)**.

## Recursos incluídos

| Recurso | Como acionar | O que faz |
|---|---|---|
| **Enable NeoUI** | Botão direito em um projeto FMX em branco no Project Manager | Ativa o Skia no projeto e no `.dpr`, converte o form principal de `TForm` para `TNeoMainForm` em memória e recarrega o Form Designer automaticamente. |
| **Submenu NeoUI (Eggs)** | Botão direito no projeto após habilitar o NeoUI | Cria cascas visuais `.pas` + `.fmx` com Object Inspector: `New Frame`, `New Widget`, `New Clickable Widget`, `New DataCard`, `New NaviBarFrame`, `New SplashFrame`, `New LoginFrame`. |
| **Icon Wizard** | `Ctrl+Shift+I` fora dos outros contextos | Abre `TNeoIconWizard` com galeria visual de ícones SVG e gera o snippet fluente completo. |
| **Icon Code Insight** | `Ctrl+Espaço` em `IconName`, `.Icon(`, `PrefixIcon`, `SuffixIcon`, `MainIcon`, `SideIcon`, `FabIcon`, `AddIcon`, `Icons` (as duas aspas), `OpenIcon` e `CloseIcon` | Popup flutuante com busca e preview dos ícones de `ISIcons` e `AppIcons`. |
| **Text Wizard** | `Ctrl+Shift+I` no bloco `.Text` | Conteúdo em vários idiomas, alinhamento, quebra, corte e fonte. Grava `.Text('...')`, `.Text(L(...))` ou `.Text([L(...), ...])`. |
| **Font Wizard** | `Ctrl+Shift+I` dentro de `.Font` | Família, tamanho, peso e estilo da fonte. |
| **Margins / Radius** | `Ctrl+Shift+I` em `.Margins`, `.Radius` ou `.MenuCornerRadius` | Quatro valores, ou um só quando são iguais, com o controle desenhado dentro de um container. `.MenuCornerRadius` grava um único valor. |
| **Dialog Wizard** | `Ctrl+Shift+I` em `Dialogs.ShowMessage`, `Confirm`, `Warning`, `Success` ou `Error` | Tipo, título, mensagem e botões, com um idioma por linha. `OnOk` e `OnCancel` já escritos permanecem. |
| **Color Code Insight** | `Ctrl+Espaço` em parâmetros de cor | Autocompletar com amostras visuais de cores inline no editor. |
| **Frame & Widget Code Insight** | `Ctrl+Espaço` em `.ClickOpen('` / `Widget.<Tipo>('` | Autocompletar com nomes de frames registrados e widgets nomeados no projeto. |
| **Image Code Insight** | `Ctrl+Espaço` em referências de imagem | Autocompletar com imagens registradas em `AppImages`. |

## Instalação

1. Adicione a pasta **`Source`** (`...\NeoUI\Source`) no **Library Path** do Delphi (*Tools → Options → Language → Delphi → Library*).
2. Abra [Install/NeoUIFMX.dpk](../Install/NeoUIFMX.dpk) no RAD Studio.
3. Selecione a plataforma de design-time da IDE (**Win32**, ou **Win64** no RAD Studio IDE 64-bit).
4. Clique com o botão direito em `NeoUIFMX.bpl` → **Build** → **Install**.

## Classes "Egg" (Cascas de Design-Time)

Cada Egg cria um par `.pas` + `.fmx` configurável pelo Object Inspector e expõe o evento `OnCreate(aFrame / aWidget / aCard)` para montar a árvore fluente do NeoUI. Você pode combinar livremente Eggs visuais e classes 100% em código (`TNeoFrameBase`, `TNeoDataCard`, `TNeoWidget`) no mesmo projeto.
