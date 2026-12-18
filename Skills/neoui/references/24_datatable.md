# `Widget.DataTable` — Tabela Material 3, TreeGrid e Cabeçalhos Dinâmicos

**Units:** `NeoUI.Widget` (fábrica `Widget.DataTable`), `NeoUI.DataTable`, `NeoUI.DataTable.Types` (para tipos de eventos `TNeoTableRow`, `TNeoTableColumn`, `TNeoTableCellStyle`, `TNeoTableTooltipData`).

## Quando usar
- Tabelas corporativas densas (ERP, financeiro, contratos, cadastros) com centenas ou dezenas de milhares de linhas (virtualização 2D em Skia a 60 FPS).
- Cabeçalhos em 2 níveis (**Banded Headers** com `.Group('...')`), colunas fixas (**Pinned** `.Pin.Left` / `.Pin.Right`), rodapé totalizador fixo (**Sticky Summary Footer**), hierarquia **TreeGrid** (`.AddChild`) e seções com **mudança radical de cabeçalho/colunas no scroll** (*Dynamic Schema Sections / Sticky-Push*).

## Mini-DSLs (Nunca passe enums diretamente!)
- **Densidade M3:** `.Density.Compact` (32dp) | `.Density.Standard` (42dp) | `.Density.Comfortable` (52dp)
- **Seleção:** `.Selection.None` | `.Selection.Single` | `.Selection.Multi`
- **Tipos de célula (`.Kind.*`):** `.Text`, `.Number`, `.Currency`, `.Percent`, `.Date`, `.DateTime`, `.Badge`, `.Checkbox`, `.Switch`, `.Progress`, `.Avatar`, `.Icon`, `.Actions`, `.Rating`, `.Link`, `.Sparkline`
- **Alinhamento (`.Align.*`):** `.Leading` / `.Left`, `.Center`, `.Trailing` / `.Right`
- **Fixação (`.Pin.*`):** `.None`, `.Left`, `.Right` (em coluna ou no `.Group(...)` inteiro)
- **Totalizador (`.Summary.*`):** `.None`, `.Sum`, `.Count`, `.Avg`, `.Min`, `.Max`, `.Custom`

## Padrão Canônico — Banded Headers + TreeGrid + Tooltip + Totalizador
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
      .Column('valor', 'Valor').Width(130).Kind.Currency.Editable(True).Summary.Sum
      .Done
   .OnCellStyle(
      Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Var aStyle : TNeoTableCellStyle)
      Begin
      If SameText(aCol.Field, 'status') Then
         aStyle.SetBadge($FFFEF3C7, $FF92400E, $FFFDE68A);
      End)
   .OnCellTooltip(
      Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Var aTooltip : TNeoTableTooltipData)
      Begin
      aTooltip.Title := 'Detalhes';
      aTooltip.AddLine('Contrato:', aRow.GetStr(0));
      End)
   .BeginUpdate
      .AddRow('c1', ['9.452', '14 Silva', 'Pré Matrícula', 2000.00])
         .AddChild('c1_1', ['Aditivo', 'Material', 'OK', 350.00]).EndChild
      .Done
   .EndUpdate
   .Align.Client;
```

## Mudança Radical de Cabeçalho no Scroll (*Dynamic Schema Sections*)
```pascal
Widget.DataTable('TblTimeline')
   .ShowFooter(True)
   .Schema('Contratos')
      .Column('num', 'Contrato').Width(90)
      .Column('valor', 'Valor').Width(120).Kind.Currency.Summary.Sum
      .Done
   .Schema('Vistorias')
      .Column('tecnico', 'Técnico').Width(180).Kind.Avatar
      .Column('progresso', 'Checklist').Width(150).Kind.Progress
      .Done
   .BeginUpdate
      .BeginSection('Contratos', 'Contratos Ativos')
         .AddRow('c1', ['9.452', 2000.00]).Done
      .EndSection
      .BeginSection('Vistorias', 'Vistorias em Campo')
         .AddRow('v1', ['Rafael Santos', 0.85]).Done
      .EndSection
   .EndUpdate;
```

## Personalizar Colunas, Edição Inline e DataBind
- `.OpenColumnChooser` — abre popup M3 (`FreeOnHide(True)`) para mostrar/ocultar e reordenar colunas do Schema ativo.
- `.SetColumnVisible('campo', False)` / `.MoveColumn('campo', 1)` — controle programático.
- `.Editable(True)` + `.OnCellEdit(...)` / `.BeginEditCell(aRow, aCol)` — edição inline validada com recálculo automático dos totalizadores.
- `.FromJson(aJsonStr, 'id')` — carrega JSON array (ou `{"items":[...]}`) incluindo sub-árvore `"children"`.
- `.FromDataSet(aDataSet, 'id')` — carrega qualquer `TDataSet` mapeando campos pelas colunas do Schema.

## Tema (Light / Dark automático)
- Segue automaticamente o `AppTheme` (reage a `NeoTheme.ToggleMode` e `.Role.*`) via `TNeoTablePalette.FromTheme(FRole)`, consumindo `Panels`, `Typography`, `Bars.Progress`, `Colors.Divider` e `Colors.Overlay` (incluindo os popups internos `OpenColumnChooser` e `BeginEditCell`).
- `.Palette(aPalette)` e `.DarkMode(True/False)` funcionam como overrides pontuais quando necessário travar uma tabela específica.
