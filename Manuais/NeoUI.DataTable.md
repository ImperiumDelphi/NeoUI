# NeoUI.DataTable — Tabela de Dados Material 3, TreeGrid e Cabeçalhos Dinâmicos

O **`TNeoDataTable`** (`Widget.DataTable`) é o componente corporativo de apresentação tabular do **NeoUI**, construído 100% sobre **Skia** com virtualização 2D, design **Material Design 3 (Light/Dark)**, **Banded Headers** (cabeçalhos em 2 níveis), **Colunas Fixas (Pinned Left/Right)**, **TreeGrid multi-nível**, **Rodapé Totalizador fixo**, **Hover Card / Tooltip rico** e **Seções com Mudança Radical de Cabeçalho no Scroll (*Sticky-Push*)**.

---

## 1. Arquitetura de Units

| Unit | Papel |
| :--- | :--- |
| `NeoUI.Interfaces.pas` | Enumerados centralizados (`TNeoTableDensity`, `TNeoTableCellKind`, `TNeoTableAlign`, `TNeoTablePinSide`, `TNeoTableSelectionMode`, `TNeoTableSummaryKind`, `TNeoTableSortDir`). |
| `NeoUI.DataTable.Types.pas` | `TNeoTableColumn`, `TNeoTableSchema`, `TNeoTableRow`, `TNeoTableSection`, `TNeoTableCellStyle`, `TNeoTableTooltipData`. |
| `NeoUI.DataTable.Engine.pas` | Flatten da árvore, filtragem, ordenação por schema, totalizadores (`Sum`, `Count`, `Avg`, `Min`, `Max`, `Custom`) e busca binária $O(\log N)$ + cálculo de *Sticky-Push*. |
| `NeoUI.DataTable.Renderer.pas` | Renderização vetorial Skia de todos os 16 tipos de célula, Banded Headers, Pinned Shadows, Tree Lines, Footer e Tooltip Card. |
| `NeoUI.DataTable.pas` | Componente `TNeoDataTable`, física inercial (`TNeoPhysicalInertia`), hit-testing, resize de colunas e DSL fluente. |

---

## 2. Exemplo Rápido — Tabela Corporativa com Banded Headers, Badges, Tooltip e Totalizadores

```pascal
Widget.DataTable('TblContratos')
   .Density.Compact
   .Selection.Single
   .Striped(True)
   .ShowFooter(True)
   .ColumnResize(True)
   .Group('Principal')
      .Pin.Left
      .Column('contrato', 'Contrato').Width(84).Align.Right.Sortable(True).Summary.Count
      .Column('aluno', 'Aluno').Width(180).Sortable(True)
      .Column('status', 'Status').Width(120).Kind.Badge
      .Done
   .Group('Financeiro')
      .Column('prox_venc', 'Próximo Vencimento').Width(130).Kind.Badge
      .Column('valor_vencido', 'Valor Vencido').Width(130).Kind.Currency.Summary.Sum
      .Column('valor_pago', 'Valor Pago').Width(130).Kind.Currency.Summary.Sum
      .Done
   .OnCellStyle(
      Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Var aStyle : TNeoTableCellStyle)
      Begin
      If SameText(aCol.Field, 'status') Then
         aStyle.SetBadge($FFFEF3C7, $FF92400E, $FFFDE68A)
      Else If SameText(aCol.Field, 'prox_venc') Then
         aStyle.SetBadge($FFFEE2E2, $FF991B1B, $FFFECACA);
      End)
   .OnCellTooltip(
      Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Var aTooltip : TNeoTableTooltipData)
      Begin
      If SameText(aCol.Field, 'aluno') Then
         Begin
         aTooltip.Title := 'Tarefa: Ligação Confirmação de Dados';
         aTooltip.AddLine('Tipo:', 'Aviso de Início de Turma');
         aTooltip.AddLine('Status:', 'Iniciada', $FF0F766E);
         End;
      End)
   .BeginUpdate
      .AddRow('c1', ['9.452', '14 Silva', 'Pré Matrícula', '22/05/2025', 2000.00, 0.00])
         .AddChild('c1_1', ['Aditivo', 'Material didático', 'Confirmado', '30/05/2025', 350.00, 350.00]).EndChild
      .AddRow('c2', ['9.455', '255 Silva', 'Pré Matrícula', '26/05/2025', 550.00, 120.00])
      .Done
   .EndUpdate
   .Align.Client;
```

---

## 3. Mudança Radical de Cabeçalho no Scroll (*Dynamic Schema Sections*)

Você pode declarar quantos **Schemas** quiser com colunas completamente diferentes. Ao rolar entre seções, o cabeçalho da próxima seção empurra suavemente (*sticky-push*) o anterior e o rodapé totalizador se adapta automaticamente:

```pascal
Widget.DataTable('TblTimeline')
   .Density.Standard
   .ShowFooter(True)
   .Schema('Contratos')
      .Column('num', 'Contrato').Width(90)
      .Column('cliente', 'Cliente').Width(200)
      .Column('valor', 'Valor').Width(120).Kind.Currency.Summary.Sum
      .Done
   .Schema('Vistorias')
      .Column('data', 'Data').Width(100).Kind.Date
      .Column('tecnico', 'Técnico').Width(180).Kind.Avatar
      .Column('progresso', 'Checklist').Width(150).Kind.Progress
      .Column('acoes', 'Ações').Width(84)
         .AddAction('ver', 'EyeOutline', $FF1E3A5F, 'Visualizar')
         .AddAction('ok', 'CheckCircle', $FF0F766E, 'Concluir')
      .Done
   .BeginUpdate
      .BeginSection('Contratos', 'Contratos Ativos', 'Novembro / 2026')
         .AddRow('c1', ['9.452', '14 Silva', 2000.00]).Done
      .EndSection
      .BeginSection('Vistorias', 'Vistorias em Campo', 'Dezembro / 2026')
         .AddRow('v1', [EncodeDate(2026, 12, 5), 'Rafael Santos', 0.85, '']).Done
      .EndSection
   .EndUpdate
   .Align.Client;
```

---

## 4. Tipos de Célula Suportados (`.Kind.*`)

- `.Text`, `.Number`, `.Currency`, `.Percent`, `.Date`, `.DateTime`
- `.Badge` (pílula M3 com cores configuráveis via `OnCellStyle`)
- `.Checkbox` e `.Switch` (interativos em 1 toque, disparam `OnToggle`)
- `.Progress` (barra de progresso M3 + percentual)
- `.Avatar` (círculo com iniciais + nome)
- `.Icon` (ícone vetorial do `TNeoIconRegistry`)
- `.Actions` (ícones inline clicáveis via `.AddAction(...)` + `OnActionClick`)
- `.Rating` (indicador visual 0..5), `.Link` e `.Sparkline` (mini gráfico de linha a partir de números separados por vírgula).

---

## 5. Métodos Utilitários

- `.Filter('texto')` — filtra instantaneamente todas as seções (preservando pais de filhos que casam com o filtro).
- `.ExpandAll` / `.CollapseAll` — expande ou recolhe toda a árvore.
- `.Role.Primary` (ou `.Main` / `.Secondary` / `.Accent`) — o `TNeoDataTable` segue automaticamente o `AppTheme` (Light e Dark em tempo real via `NeoTheme.ToggleMode`), derivando sua paleta (`TNeoTablePalette.FromTheme`) de `Panels`, `Typography`, `Bars`, `Divider` e `Overlay`, incluindo os popups internos (`OpenColumnChooser` e `BeginEditCell`).
- `.Palette(aPalette)` / `.DarkMode(True/False)` — overrides pontuais caso queira travar uma paleta específica fora do tema global.
- `.Clear` (limpa dados preservando schemas) / `.ClearAll` (limpa schemas e dados).
