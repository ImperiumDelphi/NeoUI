Unit uFrameDataTable;

{ Vitrine Mobile-First do TNeoDataTable (Material 3):
  Banded Headers, Pinned Left, TreeGrid expansível, Sticky-Push com mudança
  radical de Schema no scroll, Personalizar Colunas, Edição Inline e +1.000 linhas. }

Interface

Uses
   NeoUI.FrameBase;

Type
   TFrameDataTable = Class(TNeoFrameBase)
   Private
      FExtraCount : Integer;
      Procedure PopulateInitialData;
      Procedure AddStressRows;
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.UITypes,
   System.Variants,
   NeoUI.Interfaces,
   NeoUI.Theme,
   NeoUI.CoreControl,
   NeoUI.Layouts,
   NeoUI.Edit,
   NeoUI.Buttons,
   NeoUI.PillSelect,
   NeoUI.DataTable,
   NeoUI.DataTable.Types,
   NeoUI.Widget,
   NeoUI.Dialogs,
   NeoUI.FrameManager,
   uDemoHelpers;

Constructor TFrameDataTable.Create;
Begin
Inherited Create;
Role.Main;
FExtraCount := 0;

Children([
   { 1. Header }
   MakeDemoHeader('DataTable Material 3', 'TreeGrid · Banded · Sticky-Push · 60fps'),

   { 2. Toolbar linha 1: Busca + Botão Personalizar Colunas }
   Widget.Layout.Simple
      .Align.Top
      .Height(46)
      .Margins(12, 2, 12, 4)
      .Children([
         Widget.Edit
            .TextPrompt('Filtrar contratos ou vistorias...')
            .Prompt.Inner
            .OnChange(Procedure(aSender : TObject)
               Begin
               Widget.DataTable('DemoDataTable').Filter(TNeoEdit(aSender).PropText);
               End)
            .Align.Client
            .Margins(0, 2, 8, 2),
         Widget.IconButton
            .Icon.Name('Tune').Size(0.55).Done
            .OnClick(Procedure(aSender : TObject)
               Begin
               Widget.DataTable('DemoDataTable').OpenColumnChooser;
               End)
            .Role.Primary
            .Align.Right
            .Width(44)
            .Margins(0, 2, 0, 2)]),

   { 3. Toolbar linha 2: Densidade + Stress Test +1.000 linhas }
   Widget.Layout.Simple
      .Align.Top
      .Height(62)
      .Margins(12, 2, 12, 6)
      .Children([
         Widget.PillSelect
            .AddValue('c', 'Compact')
            .AddValue('s', 'Standard')
            .AddValue('f', 'Comfort')
            .Index(1)
            .OnChange(Procedure(aSender : TObject)
               Var
                  LV : String;
               Begin
               LV := TNeoPillSelect(aSender).PropValue;
               If LV = 'c' Then Widget.DataTable('DemoDataTable').Density.Compact
               Else If LV = 'f' Then Widget.DataTable('DemoDataTable').Density.Comfortable
               Else Widget.DataTable('DemoDataTable').Density.Standard;
               End)
            .Align.Client
            .Margins(0, 2, 8, 2),
         Widget.IconTextButton
            .Icon.Name('Add').Size(0.50).Done
            .Caption('+1.000')
            .OnClick(AddStressRows)
            .Role.Accent
            .Align.Right
            .Width(96)
            .Margins(0, 10, 0, 10)]),

   { 4. DataTable com 2 Schemas completamente diferentes (Sticky-Push!) }
   Widget.DataTable('DemoDataTable')
      .Density.Standard
      .Selection.Single
      .ShowFooter(True)
      .Schema('Contratos')
         .Group('Principal')
            .Pin.Left
            .Column('codigo', 'Contrato').Width(86).Summary.Count.Sortable(True)
            .Column('cliente', 'Cliente').Width(132).Sortable(True)
            .DoneSchema
         .Group('Financeiro')
            .Column('status', 'Status').Width(100).Kind.Badge
            .Column('valor', 'Valor (Edit)').Width(115).Kind.Currency.Align.Right.Editable(True).Summary.Sum.Sortable(True)
            .Column('progresso', 'Execução').Width(104).Kind.Progress
            .Column('nota', 'Nota').Width(92).Kind.Rating
            .Done
      .Schema('Vistorias')
         .Column('tecnico', 'Técnico').Width(130).Pin.Left.Summary.Count
         .Column('regiao', 'Região').Width(105)
         .Column('avanco', 'Progresso').Width(110).Kind.Progress
         .Column('situacao', 'Situação').Width(105).Kind.Badge
         .Column('estrelas', 'Avaliação').Width(95).Kind.Rating
         .Done
      .OnCellStyle(Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Var aStyle : TNeoTableCellStyle)
         Var
            LS      : String;
            LIsDark : Boolean;
         Begin
         If SameText(aCol.Field, 'status') Or SameText(aCol.Field, 'situacao') Then
            Begin
            LIsDark := NeoTheme.Mode = TNeoThemeMode.tmDark;
            If SameText(aCol.Field, 'status') Then LS := aRow.GetStr(2) Else LS := aRow.GetStr(3);
            If SameText(LS, 'Ativo') Or SameText(LS, 'Concluído') Or SameText(LS, 'Concluída') Or SameText(LS, 'Pago') Then
               Begin
               If LIsDark Then aStyle.SetBadge($FF064E3B, $FF6EE7B7, $FF065F46)
               Else            aStyle.SetBadge($FFD1FAE5, $FF065F46, $FFA7F3D0);
               End
            Else If SameText(LS, 'Atrasado') Then
               Begin
               If LIsDark Then aStyle.SetBadge($FF7F1D1D, $FFFCA5A5, $FF991B1B)
               Else            aStyle.SetBadge($FFFEE2E2, $FF991B1B, $FFFECACA);
               End
            Else
               Begin
               If LIsDark Then aStyle.SetBadge($FF78350F, $FFFDE68A, $FF92400E)
               Else            aStyle.SetBadge($FFFEF3C7, $FF92400E, $FFFDE68A);
               End;
            End;
         End)
      .OnCellEdit(Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn;
         Const aOldValue, aNewValue : Variant; Var aAccept : Boolean)
         Begin
         aAccept := True;
         Dialogs.ShowMessage
            .Text(Format('Célula [%s.%s] atualizada para %s', [aRow.Id, aCol.Field, VarToStr(aNewValue)]))
            .Show;
         End)
      .Align.Client.Margins(12, 0, 12, 8)]);

PopulateInitialData;
End;

Procedure TFrameDataTable.PopulateInitialData;
Begin
Widget.DataTable('DemoDataTable').Clear
   .BeginUpdate
      .BeginSection('Contratos', 'Contratos Ativos (toque no > para abrir aditivos)')
         .AddRow('c1', ['9.452', 'Ana Carolina', 'Ativo', 2450.0, 0.85, 5])
            .AddChild('c1_1', ['Aditivo 1', 'Instalação Extra', 'Concluído', 450.0, 1.0, 5]).EndChild
            .AddChild('c1_2', ['Aditivo 2', 'Revisão Preventiva', 'Pendente', 320.0, 0.4, 4]).EndChild
         .Done
         .AddRow('c2', ['9.455', 'Carlos Eduardo', 'Pendente', 1890.0, 0.45, 4])
            .AddChild('c2_1', ['Parcela 1/2', 'Entrada Pix', 'Pago', 945.0, 1.0, 5]).EndChild
         .Done
         .AddRow('c3', ['9.460', 'Mariana Souza', 'Ativo', 3200.0, 0.92, 5]).Done
         .AddRow('c4', ['9.468', 'Roberto Lima', 'Atrasado', 980.0, 0.25, 3]).Done
         .AddRow('c5', ['9.471', 'Juliana Alves', 'Ativo', 4150.0, 0.78, 5]).Done
         .AddRow('c6', ['9.480', 'Fernando Costa', 'Pendente', 1620.0, 0.50, 4]).Done
         .AddRow('c7', ['9.489', 'Patrícia Gomes', 'Ativo', 2840.0, 0.88, 5]).Done
      .EndSection
      .BeginSection('Vistorias', 'Vistorias em Campo (Sticky-Push — Novo Schema!)')
         .AddRow('v1', ['Rafael Santos',  'Curitiba Sul',  0.90, 'Concluída', 5]).Done
         .AddRow('v2', ['Lucas Ferreira', 'Batel / Água',  0.65, 'Em campo',  4]).Done
         .AddRow('v3', ['Diego Martins',  'Centro Cívico', 0.30, 'Agendada',  5]).Done
         .AddRow('v4', ['Bruno Oliveira', 'Portão',        1.00, 'Concluída', 5]).Done
         .AddRow('v5', ['Thiago Rocha',   'Santa Felic.',  0.55, 'Em campo',  4]).Done
      .EndSection
   .EndUpdate;
End;

Procedure TFrameDataTable.AddStressRows;
Var
   LNames   : Array[0..5] Of String;
   LStatus  : Array[0..2] Of String;
   LBaseIdx : Integer;
   Li       : Integer;
Begin
LNames[0]  := 'João Pedro';   LNames[1] := 'Maria Clara';
LNames[2]  := 'Lucas Silva';  LNames[3] := 'Beatriz Dias';
LNames[4]  := 'Gabriel Melo'; LNames[5] := 'Sofia Rocha';
LStatus[0] := 'Ativo'; LStatus[1] := 'Pendente'; LStatus[2] := 'Concluído';

LBaseIdx := FExtraCount;
Inc(FExtraCount, 1000);

Widget.DataTable('DemoDataTable').BeginUpdate
   .BeginSection('Contratos', Format('Lote Virtualizado +%d linhas (60fps)', [FExtraCount]));
For Li := 1 To 1000 Do
   Widget.DataTable('DemoDataTable').AddRow(
      Format('s_%d', [LBaseIdx + Li]),
      [Format('10.%0.3d', [(LBaseIdx + Li) Mod 1000]),
       LNames[Li Mod 6],
       LStatus[Li Mod 3],
       500.0 + ((Li * 37) Mod 4500),
       ((Li * 13) Mod 100) / 100.0,
       3 + (Li Mod 3)]).Done;
Widget.DataTable('DemoDataTable').EndSection.EndUpdate;

Dialogs.ShowMessage
   .Text(Format('1.000 linhas adicionadas instantaneamente! (Total extra: %d)', [FExtraCount]))
   .Show;
End;

Initialization
TNeoFrameManager.Register('DataTable', TFrameDataTable);

End.
