Unit uFrameComponentes;

{ Galeria Interativa Mobile-First de Widgets do NeoUI em Cards temáticos. }

Interface

Uses
   NeoUI.FrameBase;

Type
   TFrameComponentes = Class(TNeoFrameBase)
   Private
      Procedure UpdateTrackLabel(Const aVal : Single);
      Procedure UpdateDateLabel(Const aDate : TDateTime);
      Procedure OpenCustomPopup;
      Procedure OpenCalendarPopup;
   Protected
      Procedure DoActivate;   Override;
      Procedure DoDeactivate; Override;
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.UITypes,
   System.DateUtils,
   NeoUI.Interfaces,
   NeoUI.Theme,
   NeoUI.I18n,
   NeoUI.CoreControl,
   NeoUI.Layouts,
   NeoUI.Card,
   NeoUI.Buttons,
   NeoUI.ButtonGroup,
   NeoUI.SplitButton,
   NeoUI.CheckBox,
   NeoUI.Edit,
   NeoUI.ComboBox,
   NeoUI.TrackBar,
   NeoUI.PillSelect,
   NeoUI.ColorSelect,
   NeoUI.SpinButton,
   NeoUI.WeekStrip,
   NeoUI.DatePickers,
   NeoUI.Text,
   NeoUI.QRCode,
   NeoUI.LoadingIndicator,
   NeoUI.WavyProgressIndicator,
   NeoUI.WavyTracker,
   NeoUI.MorphWidget,
   NeoUI.Rating,
   NeoUI.Shapes.Material,
   NeoUI.Dialogs,
   NeoUI.Dialogs.Default,
   NeoUI.Dialogs.PopUp,
   NeoUI.Widget,
   NeoUI.FrameManager,
   uDemoHelpers;

Procedure TFrameComponentes.UpdateTrackLabel(Const aVal : Single);
Var
   LPct : String;
Begin
LPct := Format('%.0f%%', [aVal]);
Widget.Text('CompTrackVal').Caption([
   L(pt_br, 'Valor do TrackBar: ' + LPct),
   L(pt_pt, 'Valor do TrackBar: ' + LPct),
   L(en_,   'TrackBar value: ' + LPct),
   L(es_,   'Valor del TrackBar: ' + LPct),
   L(fr_,   'Valeur du TrackBar : ' + LPct),
   L(it_,   'Valore TrackBar: ' + LPct)]);
End;

Procedure TFrameComponentes.UpdateDateLabel(Const aDate : TDateTime);
Var
   LDateStr : String;
Begin
LDateStr := FormatDateTime('dd/mm/yyyy', aDate);
Widget.Text('CompDateVal').Caption([
   L(pt_br, 'Data selecionada: ' + LDateStr),
   L(pt_pt, 'Data selecionada: ' + LDateStr),
   L(en_,   'Selected date: ' + LDateStr),
   L(es_,   'Fecha seleccionada: ' + LDateStr),
   L(fr_,   'Date sélectionnée : ' + LDateStr),
   L(it_,   'Data selezionata: ' + LDateStr)]);
End;

Constructor TFrameComponentes.Create;
Var
   MakeChkRow : TFunc<TNeoCheckBox, TNeoCheckBox, TNeoCoreControl>;
Begin
Inherited Create;
Role.Main;

MakeChkRow := Function(aLeft, aRight : TNeoCheckBox) : TNeoCoreControl
   Begin
   aLeft.Appearance.CheckSize(22).Done.Align.Left.Width(160).Margins(0, 2, 8, 2);
   aRight.Appearance.CheckSize(22).Done.Align.Client.Margins(0, 2, 0, 2);
   Result := Widget.Layout.Simple
      .Align.Top
      .Height(36)
      .Children([aLeft, aRight]);
   End;

Child(
   Widget.Layout.Scroll
      .ScrollVertical
      .Align.Client
      .Children([
         MakeDemoHeader(
            [L(pt_br, 'Galeria de Widgets'),
             L(pt_pt, 'Galeria de Widgets'),
             L(en_,   'Widget Gallery'),
             L(es_,   'Galería de Widgets'),
             L(fr_,   'Galerie de Widgets'),
             L(it_,   'Galleria di Widget')],
            [L(pt_br, 'Material 3 · Fluente · Light & Dark'),
             L(pt_pt, 'Material 3 · Fluente · Claro & Escuro'),
             L(en_,   'Material 3 · Fluent · Light & Dark'),
             L(es_,   'Material 3 · Fluido · Claro y Oscuro'),
             L(fr_,   'Material 3 · Fluide · Clair & Sombre'),
             L(it_,   'Material 3 · Fluente · Chiaro & Scuro')]),

         { 0. Card Idiomas ao Vivo (i18n Hot-Reload) }
         MakeDemoCard(
   [L(pt_br, 'Idiomas ao Vivo (i18n)'),
    L(pt_pt, 'Idiomas em Direto (i18n)'),
    L(en_,   'Live Languages (i18n)'),
    L(es_,   'Idiomas en Vivo (i18n)'),
    L(fr_,   'Langues en Direct (i18n)'),
    L(it_,   'Lingue dal Vivo (i18n)')],
   [L(pt_br, 'Troque o idioma e veja toda a tela atualizar no próximo frame'),
    L(pt_pt, 'Mude o idioma e veja todo o ecrã atualizar no próximo frame'),
    L(en_,   'Switch language and watch the whole screen update on next frame'),
    L(es_,   'Cambia el idioma y mira toda la pantalla actualizarse al instante'),
    L(fr_,   'Changez la langue et voyez tout l''écran se mettre à jour'),
    L(it_,   'Cambia lingua e guarda l''intero schermo aggiornarsi subito')],
   [Widget.PillSelect
       .AddValue('pt-BR', 'PT-BR')
       .AddValue('pt-PT', 'PT-PT')
       .AddValue('en-US', 'EN')
       .AddValue('es-ES', 'ES')
       .AddValue('fr-FR', 'FR')
       .AddValue('it-IT', 'IT')
       .Index(0)
       .OnChange(Procedure(aSender : TObject)
          Begin
          NeoLang.SetLanguage(TNeoPillSelect(aSender).PropValue);
          End)
       .Align.Top.Height(58).Margins(14, 4, 14, 10),
    Widget.Text
       .Caption([
          L(pt_br, 'Fila de Atendimento (pt-BR)'),
          L(pt_pt, 'Bicha de Atendimento (pt-PT)'),
          L(en_,   'Service Queue (en)'),
          L(es_,   'Cola de Atención (es)'),
          L(fr_,   'File d''Attente (fr)'),
          L(it_,   'Coda di Servizio (it)')])
       .Text.Font.Size(14).Weight.Bold.Done.Done
       .Align.Top.Height(24).Margins(14, 0, 14, 4),
    Widget.Text
       .Caption(pt_br, 'Fallback automático: pt-PT herda pt-BR quando não traduzido')
       .Caption(en_,   'Auto fallback: en-US / en-GB inherit generic en_')
       .Caption(es_,   'Fallback automático: es-ES / es-MX heredan es_')
       .Caption(fr_,   'Repli automatique : fr-FR / fr-CA héritent de fr_')
       .Caption(it_,   'Fallback automatico: it-IT eredita it_')
       .Text.Font.Size(12).Done.Done
       .Align.Top.Height(22).Margins(14, 3, 14, 8),
    Widget.TextButton
       .Caption([
          L(pt_br, 'Testar Diálogo no Idioma Atual'),
          L(pt_pt, 'Testar Diálogo no Idioma Atual'),
          L(en_,   'Test Dialog in Current Language'),
          L(es_,   'Probar Diálogo en el Idioma Actual'),
          L(fr_,   'Tester le Dialogue dans la Langue'),
          L(it_,   'Testa Dialogo nella Lingua Attuale')])
       .OnClick(Procedure
          Begin
          Dialogs.Confirm
             .Text([
                L(pt_br, 'Deseja confirmar esta operação na fila?'),
                L(pt_pt, 'Deseja confirmar esta operação na bicha?'),
                L(en_,   'Do you want to confirm this queue operation?'),
                L(es_,   '¿Desea confirmar esta operación en la cola?'),
                L(fr_,   'Voulez-vous confirmer cette opération ?'),
                L(it_,   'Vuoi confermare questa operazione?')])
             .Show;
          End)
       .Role.Accent
       .Align.Top.Height(42).Margins(14, 0, 14, 12)],
   236),

{ 0.5 Card Paletas Neumorphism (Troca ao vivo + Comparação com Flat) }
MakeDemoCard(
   [L(pt_br, 'Estilos & Paletas Neumorphism'),
    L(pt_pt, 'Estilos & Paletas Neumorphism'),
    L(en_,   'Neumorphism Palettes & Styles'),
    L(es_,   'Estilos y Paletas Neumorphism'),
    L(fr_,   'Styles & Palettes Neumorphism'),
    L(it_,   'Stili e Palette Neumorphism')],
   [L(pt_br, '6 paletas calibradas (3 Light + 3 Dark) — compare ao vivo com Flat'),
    L(pt_pt, '6 paletas calibradas (3 Light + 3 Dark) — compare ao vivo com Flat'),
    L(en_,   '6 calibrated palettes (3 Light + 3 Dark) — compare live with Flat'),
    L(es_,   '6 paletas calibradas (3 Light + 3 Dark) — compara en vivo con Flat'),
    L(fr_,   '6 palettes calibrées (3 Clair + 3 Sombre) — comparez avec Flat'),
    L(it_,   '6 palette calibrate (3 Light + 3 Dark) — confronta dal vivo con Flat')],
   [Widget.Layout.Simple.Align.Top.Height(44).Margins(14, 4, 14, 10).Children([
       Widget.TextButton
          .Caption('SoftGray')
          .OnClick(Procedure Begin TNeoThemeManager.Instance.SetNeuPalette(TNeoNeuPalette.npSoftGray); End)
          .Align.Left.Width(82).Margins(0, 2, 6, 2),
       Widget.TextButton
          .Caption('OffWhite')
          .OnClick(Procedure Begin TNeoThemeManager.Instance.SetNeuPalette(TNeoNeuPalette.npOffWhite); End)
          .Align.Left.Width(82).Margins(0, 2, 6, 2),
       Widget.TextButton
          .Caption('SlateBlue')
          .OnClick(Procedure Begin TNeoThemeManager.Instance.SetNeuPalette(TNeoNeuPalette.npSlateBlue); End)
          .Align.Left.Width(86).Margins(0, 2, 6, 2),
       Widget.TextButton
          .Caption('Flat')
          .OnClick(Procedure Begin TNeoThemeManager.Instance.SetTheme(TNeoThemeStyle.tsFlat, NeoTheme.Mode); End)
          .Align.Client.Margins(0, 2, 0, 2)])],
   118),

{ 1. Card Botões & Ações }
MakeDemoCard(
   [L(pt_br, 'Botões & Ações'),
    L(pt_pt, 'Botões & Ações'),
    L(en_,   'Buttons & Actions'),
    L(es_,   'Botones y Acciones'),
    L(fr_,   'Boutons & Actions'),
    L(it_,   'Pulsanti e Azioni')],
   [L(pt_br, 'Papéis semânticos Accent, Primary, Secondary e SplitButton'),
    L(pt_pt, 'Papéis semânticos Accent, Primary, Secondary e SplitButton'),
    L(en_,   'Semantic roles Accent, Primary, Secondary and SplitButton'),
    L(es_,   'Roles semánticos Accent, Primary, Secondary y SplitButton'),
    L(fr_,   'Rôles sémantiques Accent, Primary, Secondary et SplitButton'),
    L(it_,   'Ruoli semantici Accent, Primary, Secondary e SplitButton')],
   [Widget.Layout.Simple.Align.Top.Height(46).Margins(14, 4, 14, 8).Children([
       Widget.TextButton
          .Caption([
             L(pt_br, 'Primário'),
             L(pt_pt, 'Primário'),
             L(en_,   'Primary'),
             L(es_,   'Primario'),
             L(fr_,   'Primaire'),
             L(it_,   'Primario')])
          .OnClick(Procedure
             Begin
             Dialogs.ShowMessage
                .Text([
                   L(pt_br, 'Botão Accent clicado!'),
                   L(pt_pt, 'Botão Accent clicado!'),
                   L(en_,   'Accent button clicked!'),
                   L(es_,   '¡Botón Accent pulsado!'),
                   L(fr_,   'Bouton Accent cliqué !'),
                   L(it_,   'Pulsante Accent cliccato!')])
                .Show;
             End)
          .Role.Accent
          .Align.Left.Width(104).Margins(0, 2, 6, 2),
       Widget.IconTextButton
          .Icon.Name('Check').Size(0.50).Done
          .Caption([
             L(pt_br, 'Ação'),
             L(pt_pt, 'Ação'),
             L(en_,   'Action'),
             L(es_,   'Acción'),
             L(fr_,   'Action'),
             L(it_,   'Azione')])
          .OnClick(Procedure
             Begin
             Dialogs.ShowMessage
                .Text([
                   L(pt_br, 'IconTextButton clicado!'),
                   L(pt_pt, 'IconTextButton clicado!'),
                   L(en_,   'IconTextButton clicked!'),
                   L(es_,   '¡IconTextButton pulsado!'),
                   L(fr_,   'IconTextButton cliqué !'),
                   L(it_,   'IconTextButton cliccato!')])
                .Show;
             End)
          .Role.Primary
          .Align.Client.Margins(0, 2, 6, 2),
       Widget.IconButton
          .Icon.Name('Star').Size(0.55).Done
          .OnClick(Procedure
             Begin
             Dialogs.ShowMessage
                .Text([
                   L(pt_br, 'Favoritado!'),
                   L(pt_pt, 'Adicionado aos favoritos!'),
                   L(en_,   'Added to favorites!'),
                   L(es_,   '¡Añadido a favoritos!'),
                   L(fr_,   'Ajouté aux favoris !'),
                   L(it_,   'Aggiunto ai preferiti!')])
                .Show;
             End)
          .Role.Secondary
          .Align.Right.Width(46).Margins(0, 2, 0, 2)]),
    Widget.SplitButton
       .MainText([
          L(pt_br, 'Exportar Relatório'),
          L(pt_pt, 'Exportar Relatório'),
          L(en_,   'Export Report'),
          L(es_,   'Exportar Informe'),
          L(fr_,   'Exporter le Rapport'),
          L(it_,   'Esporta Report')])
       .AddAction
          .Caption([
             L(pt_br, 'PDF (DANFSe)'),
             L(pt_pt, 'PDF (Documento)'),
             L(en_,   'PDF Document'),
             L(es_,   'Documento PDF'),
             L(fr_,   'Document PDF'),
             L(it_,   'Documento PDF')])
          .IconName('Check')
          .OnClick(Procedure
             Begin
             Dialogs.ShowMessage
                .Text([
                   L(pt_br, 'PDF gerado!'),
                   L(pt_pt, 'PDF gerado!'),
                   L(en_,   'PDF generated!'),
                   L(es_,   '¡PDF generado!'),
                   L(fr_,   'PDF généré !'),
                   L(it_,   'PDF generato!')])
                .Show;
             End)
          .Done
       .AddAction
          .Caption([
             L(pt_br, 'Planilha CSV'),
             L(pt_pt, 'Folha CSV'),
             L(en_,   'CSV Spreadsheet'),
             L(es_,   'Hoja CSV'),
             L(fr_,   'Feuille CSV'),
             L(it_,   'Foglio CSV')])
          .IconName('Grid')
          .OnClick(Procedure
             Begin
             Dialogs.ShowMessage
                .Text([
                   L(pt_br, 'CSV gerado!'),
                   L(pt_pt, 'CSV gerado!'),
                   L(en_,   'CSV generated!'),
                   L(es_,   '¡CSV generado!'),
                   L(fr_,   'CSV généré !'),
                   L(it_,   'CSV generato!')])
                .Show;
             End)
          .Done
       .AddAction
          .Caption([
             L(pt_br, 'Compartilhar'),
             L(pt_pt, 'Partilhar'),
             L(en_,   'Share'),
             L(es_,   'Compartir'),
             L(fr_,   'Partager'),
             L(it_,   'Condividi')])
          .IconName('Star')
          .OnClick(Procedure
             Begin
             Dialogs.ShowMessage
                .Text([
                   L(pt_br, 'Compartilhado!'),
                   L(pt_pt, 'Partilhado!'),
                   L(en_,   'Shared!'),
                   L(es_,   '¡Compartido!'),
                   L(fr_,   'Partagé !'),
                   L(it_,   'Condiviso!')])
                .Show;
             End)
          .Done
       .OnClick(Procedure
          Begin
          Dialogs.ShowMessage
             .Text([
                L(pt_br, 'Exportação principal disparada!'),
                L(pt_pt, 'Exportação principal iniciada!'),
                L(en_,   'Main export triggered!'),
                L(es_,   '¡Exportación principal iniciada!'),
                L(fr_,   'Exportation principale lancée !'),
                L(it_,   'Esportazione principale avviata!')])
             .Show;
          End)
       .Align.Top.Height(44).Margins(14, 0, 14, 8),
    Widget.IconTextButton
       .Icon.Name('Lock').Size(0.50).Done
       .Caption([
          L(pt_br, 'Alternar (StayPressed)'),
          L(pt_pt, 'Alternar (StayPressed)'),
          L(en_,   'Toggle (StayPressed)'),
          L(es_,   'Alternar (StayPressed)'),
          L(fr_,   'Basculer (StayPressed)'),
          L(it_,   'Alterna (StayPressed)')])
       .StayPressed(True)
       .Align.Top.Height(42).Margins(14, 0, 14, 12)],
   222),

{ 2. Card Entradas de Dados }
MakeDemoCard(
   [L(pt_br, 'Entradas & Seletores'),
    L(pt_pt, 'Entradas & Seletores'),
    L(en_,   'Inputs & Selectors'),
    L(es_,   'Entradas y Selectores'),
    L(fr_,   'Saisies & Sélecteurs'),
    L(it_,   'Input e Selettori')],
   [L(pt_br, 'Edits animados, ComboBox, PillSelect, TrackBar e ColorSelect'),
    L(pt_pt, 'Edits animados, ComboBox, PillSelect, TrackBar e ColorSelect'),
    L(en_,   'Animated Edits, ComboBox, PillSelect, TrackBar and ColorSelect'),
    L(es_,   'Edits animados, ComboBox, PillSelect, TrackBar y ColorSelect'),
    L(fr_,   'Champs animés, ComboBox, PillSelect, TrackBar et ColorSelect'),
    L(it_,   'Campi animati, ComboBox, PillSelect, TrackBar e ColorSelect')],
   [Widget.Edit
       .TextPrompt([
          L(pt_br, 'Nome completo (Inner)'),
          L(pt_pt, 'Nome completo (Inner)'),
          L(en_,   'Full name (Inner)'),
          L(es_,   'Nombre completo (Inner)'),
          L(fr_,   'Nom complet (Inner)'),
          L(it_,   'Nome completo (Inner)')])
       .TextHint([
          L(pt_br, 'Ex.: Ana Carolina'),
          L(pt_pt, 'Ex.: Ana Carolina'),
          L(en_,   'e.g. Jane Doe'),
          L(es_,   'Ej.: Ana Carolina'),
          L(fr_,   'Ex. : Camille Laurent'),
          L(it_,   'Es.: Giulia Rossi')])
       .Prompt.Inner.Align.Top.Height(50).Margins(14, 4, 14, 6),
    Widget.Edit
       .TextPrompt([
          L(pt_br, 'E-mail corporativo (Above)'),
          L(pt_pt, 'E-mail profissional (Above)'),
          L(en_,   'Work email (Above)'),
          L(es_,   'Correo corporativo (Above)'),
          L(fr_,   'E-mail professionnel (Above)'),
          L(it_,   'Email aziendale (Above)')])
       .TextHint([
          L(pt_br, 'nome@empresa.com'),
          L(pt_pt, 'nome@empresa.pt'),
          L(en_,   'name@company.com'),
          L(es_,   'nombre@empresa.com'),
          L(fr_,   'nom@entreprise.fr'),
          L(it_,   'nome@azienda.it')])
       .Prompt.Above.Align.Top.Height(56).Margins(14, 2, 14, 6),
    Widget.ComboBox.AddItems(['Delphi 12 / 13', 'Skia GPU', 'Android ARM64', 'iOS Metal']).Align.Top.Height(48).Margins(14, 4, 14, 8),
    Widget.PillSelect
       .AddValue('d', [
          L(pt_br, 'Diário'),
          L(pt_pt, 'Diário'),
          L(en_,   'Daily'),
          L(es_,   'Diario'),
          L(fr_,   'Quotidien'),
          L(it_,   'Giornaliero')])
       .AddValue('s', [
          L(pt_br, 'Semanal'),
          L(pt_pt, 'Semanal'),
          L(en_,   'Weekly'),
          L(es_,   'Semanal'),
          L(fr_,   'Hebdomadaire'),
          L(it_,   'Settimanale')])
       .AddValue('m', [
          L(pt_br, 'Mensal'),
          L(pt_pt, 'Mensal'),
          L(en_,   'Monthly'),
          L(es_,   'Mensual'),
          L(fr_,   'Mensuel'),
          L(it_,   'Mensile')])
       .Index(1).Align.Top.Height(58).Margins(14, 2, 14, 8),
    Widget.Text('CompTrackVal')
       .Text.Font.Size(12).Weight.SemiBold.Done.Done
       .Align.Top.Height(20).Margins(14, 4, 14, 0),
    Widget.TrackBar.MinValue(0).MaxValue(100).Value(65)
       .OnTracking(Procedure(aVal : Single)
          Begin
          UpdateTrackLabel(aVal);
          End)
       .OnChange(Procedure(aVal : Single)
          Begin
          UpdateTrackLabel(aVal);
          End)
       .Align.Top.Height(34).Margins(14, 0, 14, 6),
    Widget.ColorSelect
       .Align.Top.Height(46).Margins(14, 2, 14, 14)],
   440),

{ 3. Card CheckBoxes & Switches (todas as 10 variantes em 5 linhas de 2 colunas) }
MakeDemoCard(
   [L(pt_br, 'CheckBoxes & Switches'),
    L(pt_pt, 'Caixas & Interruptores'),
    L(en_,   'CheckBoxes & Switches'),
    L(es_,   'Casillas e Interruptores'),
    L(fr_,   'Cases & Interrupteurs'),
    L(it_,   'Caselle e Interruttori')],
   [L(pt_br, '10 estilos nativos em Skia com animação fluida'),
    L(pt_pt, '10 estilos nativos em Skia com animação fluida'),
    L(en_,   '10 native Skia styles with smooth animation'),
    L(es_,   '10 estilos nativos en Skia con animación fluida'),
    L(fr_,   '10 styles Skia natifs avec animation fluide'),
    L(it_,   '10 stili nativi Skia con animazione fluida')],
   [Widget.Layout.Simple.Align.Client.Margins(14, 4, 14, 10).Children([
       MakeChkRow(
          Widget.CheckBox.AsSwitch      .Text([L(pt_br, 'Interruptor'), L(pt_pt, 'Interruptor'), L(en_, 'Switch'),       L(es_, 'Interruptor'), L(fr_, 'Interrupteur'), L(it_, 'Interruttore')]).Checked(True),
          Widget.CheckBox.AsSwitchSquare.Text([L(pt_br, 'Quadrado'),    L(pt_pt, 'Quadrado'),    L(en_, 'Square Sw'),    L(es_, 'Cuadrado'),    L(fr_, 'Carré'),        L(it_, 'Quadrato')]).Checked(True)),
       MakeChkRow(
          Widget.CheckBox.AsCheckBox    .Text([L(pt_br, 'Caixa'),       L(pt_pt, 'Caixa'),       L(en_, 'CheckBox'),     L(es_, 'Casilla'),     L(fr_, 'Case'),         L(it_, 'Casella')]).Checked(True),
          Widget.CheckBox.AsCheckCircle .Text([L(pt_br, 'Círculo'),     L(pt_pt, 'Círculo'),     L(en_, 'Circle'),       L(es_, 'Círculo'),     L(fr_, 'Cercle'),       L(it_, 'Cerchio')]).Checked(True)),
       MakeChkRow(
          Widget.CheckBox.AsRadioButton .Text([L(pt_br, 'Rádio'),       L(pt_pt, 'Rádio'),       L(en_, 'Radio'),        L(es_, 'Radio'),       L(fr_, 'Radio'),        L(it_, 'Radio')]).Checked(True),
          Widget.CheckBox.AsPill        .Text([L(pt_br, 'Pílula'),      L(pt_pt, 'Pílula'),      L(en_, 'Pill'),         L(es_, 'Píldora'),     L(fr_, 'Pilule'),       L(it_, 'Pillola')]).Checked(True)),
       MakeChkRow(
          Widget.CheckBox.AsTrack       .Text([L(pt_br, 'Trilha'),      L(pt_pt, 'Trilho'),      L(en_, 'Track'),        L(es_, 'Pista'),       L(fr_, 'Piste'),        L(it_, 'Binario')]).Checked(True),
          Widget.CheckBox.AsTrackSquare .Text([L(pt_br, 'Trilha Q.'),   L(pt_pt, 'Trilho Q.'),   L(en_, 'Track Sq'),     L(es_, 'Pista C.'),    L(fr_, 'Piste C.'),     L(it_, 'Binario Q.')]).Checked(True)),
       MakeChkRow(
          Widget.CheckBox.AsCheck       .Text([L(pt_br, 'Marca'),       L(pt_pt, 'Marca'),       L(en_, 'Check'),        L(es_, 'Marca'),       L(fr_, 'Coche'),        L(it_, 'Spunta')]).Checked(True),
          Widget.CheckBox.AsDot         .Text([L(pt_br, 'Ponto'),       L(pt_pt, 'Ponto'),       L(en_, 'Dot'),          L(es_, 'Punto'),       L(fr_, 'Point'),        L(it_, 'Punto')]).Checked(True))])],
   262),

{ 4. Card Progresso & Indicadores }
MakeDemoCard(
   [L(pt_br, 'Progresso & Motion M3'),
    L(pt_pt, 'Progresso & Movimento M3'),
    L(en_,   'Progress & M3 Motion'),
    L(es_,   'Progreso y Motion M3'),
    L(fr_,   'Progression & Motion M3'),
    L(it_,   'Progresso e Motion M3')],
   [L(pt_br, 'LoadingIndicator, Wavy Circular/Linear e WavyTracker (Fixa e Incremental)'),
    L(pt_pt, 'LoadingIndicator, Wavy Circular/Linear e WavyTracker (Fixa e Incremental)'),
    L(en_,   'LoadingIndicator, Circular/Linear Wavy and WavyTracker (Fixed & Incremental)'),
    L(es_,   'LoadingIndicator, Wavy Circular/Lineal y WavyTracker (Fija e Incremental)'),
    L(fr_,   'LoadingIndicator, Wavy Circulaire/Linéaire et WavyTracker (Fixe & Incrémental)'),
    L(it_,   'LoadingIndicator, Wavy Circolare/Lineare e WavyTracker (Fissa e Incrementale)')],
   [Widget.Layout.Simple.Align.Top.Height(56).Margins(14, 4, 14, 8).Children([
       Widget.LoadingIndicator('CompLoading')
          .Align.Left.Width(48).Margins(0, 4, 8, 4),
       Widget.WavyProgressIndicator('CompWavyCirc')
          .Style.Circular
          .Progress(0.72)
          .Align.Left.Width(48).Margins(0, 4, 10, 4),
       Widget.WavyProgressIndicator('CompWavyLin')
          .Style.Linear
          .Progress(0.65)
          .Align.Client.Margins(4, 14, 0, 14)]),
    Widget.WavyTracker('CompWavyTrackFixed')
       .AmplitudeStyle.Fixed
       .Progress(0.55)
       .Align.Top.Height(36).Margins(14, 0, 14, 8),
    Widget.WavyTracker('CompWavyTrackInc')
       .AmplitudeStyle.Incremental
       .Progress(0.68)
       .Align.Top.Height(36).Margins(14, 0, 14, 14)],
   218),

{ 5. Card Diálogos & PopUps }
MakeDemoCard(
   [L(pt_br, 'Diálogos & PopUps'),
    L(pt_pt, 'Diálogos & PopUps'),
    L(en_,   'Dialogs & PopUps'),
    L(es_,   'Diálogos y PopUps'),
    L(fr_,   'Dialogues & PopUps'),
    L(it_,   'Finestre & PopUp')],
   [L(pt_br, 'Overlays leves com FreeOnHide(True) e animações suaves'),
    L(pt_pt, 'Overlays leves com FreeOnHide(True) e animações suaves'),
    L(en_,   'Lightweight overlays with FreeOnHide(True) and smooth motion'),
    L(es_,   'Overlays ligeros con FreeOnHide(True) y animaciones suaves'),
    L(fr_,   'Overlays légers avec FreeOnHide(True) et animations fluides'),
    L(it_,   'Overlay leggeri con FreeOnHide(True) e animazioni fluide')],
   [Widget.Layout.Simple.Align.Top.Height(44).Margins(14, 4, 14, 6).Children([
       Widget.TextButton
          .Caption([
             L(pt_br, 'Mensagem'),
             L(pt_pt, 'Mensagem'),
             L(en_,   'Message'),
             L(es_,   'Mensaje'),
             L(fr_,   'Message'),
             L(it_,   'Messaggio')])
          .OnClick(Procedure
             Begin
             Dialogs.ShowMessage
                .Text([
                   L(pt_br, 'Olá! Este é o Dialogs.ShowMessage nativo do NeoUI.'),
                   L(pt_pt, 'Olá! Este é o Dialogs.ShowMessage nativo do NeoUI.'),
                   L(en_,   'Hello! This is NeoUI''s native Dialogs.ShowMessage.'),
                   L(es_,   '¡Hola! Este es el Dialogs.ShowMessage nativo de NeoUI.'),
                   L(fr_,   'Bonjour ! Voici le Dialogs.ShowMessage natif de NeoUI.'),
                   L(it_,   'Ciao! Questo è il Dialogs.ShowMessage nativo di NeoUI.')])
                .Show;
             End)
          .Role.Primary
          .Align.Left.Width(104).Margins(0, 2, 6, 2),
       Widget.TextButton
          .Caption([
             L(pt_br, 'Confirmar'),
             L(pt_pt, 'Confirmar'),
             L(en_,   'Confirm'),
             L(es_,   'Confirmar'),
             L(fr_,   'Confirmer'),
             L(it_,   'Conferma')])
          .OnClick(Procedure
             Begin
             Dialogs.Confirm
                .Title([
                   L(pt_br, 'Confirmar ação'),
                   L(pt_pt, 'Confirmar ação'),
                   L(en_,   'Confirm action'),
                   L(es_,   'Confirmar acción'),
                   L(fr_,   'Confirmer l''action'),
                   L(it_,   'Conferma azione')])
                .Text([
                   L(pt_br, 'Deseja testar o diálogo de confirmação Material 3?'),
                   L(pt_pt, 'Deseja testar o diálogo de confirmação Material 3?'),
                   L(en_,   'Would you like to test the Material 3 confirmation dialog?'),
                   L(es_,   '¿Desea probar el diálogo de confirmación Material 3?'),
                   L(fr_,   'Voulez-vous tester le dialogue de confirmation Material 3 ?'),
                   L(it_,   'Vuoi testare la finestra di conferma Material 3?')])
                .OnOk(Procedure
                   Begin
                   Dialogs.ShowMessage
                      .Text([
                         L(pt_br, 'Confirmado!'),
                         L(pt_pt, 'Confirmado!'),
                         L(en_,   'Confirmed!'),
                         L(es_,   '¡Confirmado!'),
                         L(fr_,   'Confirmé !'),
                         L(it_,   'Confermato!')])
                      .Show;
                   End)
                .Show;
             End)
          .Role.Primary
          .Align.Client.Margins(0, 2, 6, 2),
       Widget.TextButton.Caption('PopUp')
          .OnClick(OpenCustomPopup)
          .Role.Accent
          .Align.Right.Width(86).Margins(0, 2, 0, 2)]),
    Widget.Layout.Simple.Align.Top.Height(40).Margins(14, 2, 14, 14).Children([
       Widget.TextButton
          .Caption([
             L(pt_br, 'Sucesso'),
             L(pt_pt, 'Sucesso'),
             L(en_,   'Success'),
             L(es_,   'Éxito'),
             L(fr_,   'Succès'),
             L(it_,   'Successo')])
          .OnClick(Procedure
             Begin
             Dialogs.Success
                .Text([
                   L(pt_br, 'Operação concluída com sucesso!'),
                   L(pt_pt, 'Operação concluída com sucesso!'),
                   L(en_,   'Operation completed successfully!'),
                   L(es_,   '¡Operación completada con éxito!'),
                   L(fr_,   'Opération terminée avec succès !'),
                   L(it_,   'Operazione completata con successo!')])
                .Show;
             End)
          .Role.Secondary
          .Align.Left.Width(104).Margins(0, 2, 6, 2),
       Widget.TextButton
          .Caption([
             L(pt_br, 'Alerta'),
             L(pt_pt, 'Aviso'),
             L(en_,   'Warning'),
             L(es_,   'Alerta'),
             L(fr_,   'Alerte'),
             L(it_,   'Avviso')])
          .OnClick(Procedure
             Begin
             Dialogs.Warning
                .Text([
                   L(pt_br, 'Atenção: verifique os campos destacados.'),
                   L(pt_pt, 'Atenção: verifique os campos destacados.'),
                   L(en_,   'Warning: please check the highlighted fields.'),
                   L(es_,   'Atención: revise los campos resaltados.'),
                   L(fr_,   'Attention : vérifiez les champs mis en évidence.'),
                   L(it_,   'Attenzione: controlla i campi evidenziati.')])
                .Show;
             End)
          .Role.Secondary
          .Align.Client.Margins(0, 2, 6, 2),
       Widget.TextButton
          .Caption([
             L(pt_br, 'Erro'),
             L(pt_pt, 'Erro'),
             L(en_,   'Error'),
             L(es_,   'Error'),
             L(fr_,   'Erreur'),
             L(it_,   'Errore')])
          .OnClick(Procedure
             Begin
             Dialogs.Error
                .Text([
                   L(pt_br, 'Exemplo de alerta de erro semântico.'),
                   L(pt_pt, 'Exemplo de aviso de erro semântico.'),
                   L(en_,   'Semantic error alert example.'),
                   L(es_,   'Ejemplo de alerta de error semántico.'),
                   L(fr_,   'Exemple d''alerte d''erreur sémantique.'),
                   L(it_,   'Esempio di avviso di errore semantico.')])
                .Show;
             End)
          .Role.Secondary
          .Align.Right.Width(86).Margins(0, 2, 0, 2)])],
   166),

{ 6. Card Grupo de Botões Elástico (Cores e cantos individuais + propagação física) }
MakeDemoCard(
   [L(pt_br, 'Grupo de Botões Elástico'),
    L(pt_pt, 'Grupo de Botões Elástico'),
    L(en_,   'Elastic Button Group'),
    L(es_,   'Grupo de Botones Elástico'),
    L(fr_,   'Groupe de Boutons Élastique'),
    L(it_,   'Gruppo di Pulsanti Elastico')],
   [L(pt_br, 'Cores e cantos individuais (até circular) com física propagada'),
    L(pt_pt, 'Cores e cantos individuais (até circular) com física propagada'),
    L(en_,   'Custom colors & corners (up to circular) with spring physics'),
    L(es_,   'Colores y esquinas individuales con física propagada'),
    L(fr_,   'Couleurs et coins personnalisés avec physique élastique'),
    L(it_,   'Colori e angoli personalizzati con fisica elastica')],
   [Widget.ElasticButtonGroup
       .UseColorsList(False)
       .Button
          .Icon.Name('Home').Color($FFF0F8FF).Size(0.5).Done.Bg($FF1E3A5F).Radius(24, 0, 0, 24).Width(60)
          .Done
       .Button
          .Icon.Name('Star').Color($FFFFFF00).Size(0.5).Done
          .Caption([
             L(pt_br, 'Favoritos'),
             L(pt_pt, 'Favoritos'),
             L(en_,   'Favorites'),
             L(es_,   'Favoritos'),
             L(fr_,   'Favoris'),
             L(it_,   'Preferiti')])
          .Bg($FF2563EB).Radius(0, 0, 20, 0)
          .Done
       .Button
          .Icon.Name('Tune').Color($FFF5F5DC).Size(0.5).Done
          .Caption([
             L(pt_br, 'Filtros'),
             L(pt_pt, 'Filtros'),
             L(en_,   'Filters'),
             L(es_,   'Filtros'),
             L(fr_,   'Filtres'),
             L(it_,   'Filtri')])
          .Bg($FF10B981).Radius(18, 0, 18, 0)
          .Done
       .Button
          .Icon.Name('Check').Color($FFFFFFFF).Size(0.5).Done.Bg($FFF59E0B).Radius(24).Width(48)
          .Done
       .Build
       .Align.Top.Height(48).Margins(14, 6, 14, 14)],
   136),

{ 7. Card Agenda Semanal (WeekStrip com marcadores) }
MakeDemoCard(
   [L(pt_br, 'WeekStrip (Agenda Semanal)'),
    L(pt_pt, 'WeekStrip (Agenda Semanal)'),
    L(en_,   'WeekStrip (Weekly Agenda)'),
    L(es_,   'WeekStrip (Agenda Semanal)'),
    L(fr_,   'WeekStrip (Agenda Hebdo)'),
    L(it_,   'WeekStrip (Agenda Settimanale)')],
   [L(pt_br, 'Faixa de datas com marcadores de eventos e navegação por semana'),
    L(pt_pt, 'Faixa de datas com marcadores de eventos e navegação semanal'),
    L(en_,   'Date strip with event markers and weekly navigation'),
    L(es_,   'Barra de fechas con marcadores y navegación semanal'),
    L(fr_,   'Bandeau de dates avec marqueurs et navigation hebdomadaire'),
    L(it_,   'Barra date con indicatori eventi e navigazione settimanale')],
   [Widget.Text('CompDateVal')
       .Text.Font.Size(12).Weight.SemiBold.Done.Done
       .Align.Top.Height(22).Margins(14, 2, 14, 4),
    Widget.WeekStrip('CompWeekStrip')
       .SelectedDate(Date)
       .SetDayMarkers(Date,     [$FF10B981, $FF2563EB])
       .SetDayMarkers(Date + 1, [$FFF59E0B])
       .SetDayMarkers(Date + 2, [$FFEF4444, $FF8B5CF6])
       .OnDateChange(Procedure(aDate : TDateTime)
          Begin
          UpdateDateLabel(aDate);
          End)
       .Align.Top.Height(68).Margins(10, 2, 10, 6),
    Widget.Layout.Simple.Align.Top.Height(36).Margins(14, 0, 14, 12).Children([
       Widget.TextButton
          .Caption([
             L(pt_br, '< Anterior'),
             L(pt_pt, '< Anterior'),
             L(en_,   '< Previous'),
             L(es_,   '< Anterior'),
             L(fr_,   '< Précédent'),
             L(it_,   '< Precedente')])
          .OnClick(Procedure Begin Widget.WeekStrip('CompWeekStrip').PrevWeek; End)
          .Role.Secondary.Align.Left.Width(96).Margins(0, 2, 6, 2),
       Widget.TextButton
          .Caption([
             L(pt_br, 'Hoje'),
             L(pt_pt, 'Hoje'),
             L(en_,   'Today'),
             L(es_,   'Hoy'),
             L(fr_,   'Aujourd''hui'),
             L(it_,   'Oggi')])
          .OnClick(Procedure Begin Widget.WeekStrip('CompWeekStrip').GoToday; End)
          .Role.Primary.Align.Client.Margins(0, 2, 6, 2),
       Widget.TextButton
          .Caption([
             L(pt_br, 'Próxima >'),
             L(pt_pt, 'Seguinte >'),
             L(en_,   'Next >'),
             L(es_,   'Siguiente >'),
             L(fr_,   'Suivante >'),
             L(it_,   'Prossima >')])
          .OnClick(Procedure Begin Widget.WeekStrip('CompWeekStrip').NextWeek; End)
          .Role.Secondary.Align.Right.Width(86).Margins(0, 2, 0, 2),
       Widget.IconButton
          .Icon.Name('Calendar').Size(0.55).Done
          .OnClick(OpenCalendarPopup)
          .Role.Accent.Align.Right.Width(40).Margins(0, 2, 6, 2)])],
   206),

{ 8. Card Avaliação (Rating) + SpinButton Numérico sincronizados }
MakeDemoCard(
   [L(pt_br, 'Rating & SpinButton'),
    L(pt_pt, 'Avaliação & SpinButton'),
    L(en_,   'Rating & SpinButton'),
    L(es_,   'Valoración y SpinButton'),
    L(fr_,   'Évaluation & SpinButton'),
    L(it_,   'Valutazione e SpinButton')],
   [L(pt_br, 'Altere no SpinButton (0,5 em 0,5) para atualizar o Rating ao vivo'),
    L(pt_pt, 'Altere no SpinButton (0,5 em 0,5) para atualizar a avaliação'),
    L(en_,   'Adjust the SpinButton (0.5 steps) to update the Rating live'),
    L(es_,   'Ajusta el SpinButton (de 0,5 en 0,5) para actualizar el Rating'),
    L(fr_,   'Ajustez le SpinButton (pas de 0,5) pour mettre à jour la note'),
    L(it_,   'Regola lo SpinButton (a passi di 0,5) per aggiornare le stelle')],
   [Widget.Layout.Simple.Align.Top.Height(46).Margins(14, 4, 14, 12).Children([
       Widget.Rating('CompRating')
          .Rate(4.5)
          .Rating.StarSize(0.76).Done
          .Align.Left.Width(160).Margins(0, 6, 8, 6),
       Widget.SpinButton
          .AsFloat
          .Step(0.5)
          .Range(0, 5)
          .Value(4.5)
          .OnChange(Procedure(aVal : Double)
             Begin
             Widget.Rating('CompRating').Rate(aVal);
             End)
          .Align.Client.Margins(12, 4, 0, 4)])],
   130),

{ 9. Card Morphing Vetorial Material 3 (5 sequências multi-formas lado a lado) }
MakeDemoCard(
   [L(pt_br, 'Morphing Vetorial M3'),
    L(pt_pt, 'Morphing Vetorial M3'),
    L(en_,   'M3 Vector Morphing'),
    L(es_,   'Morphing Vectorial M3'),
    L(fr_,   'Morphing Vectoriel M3'),
    L(it_,   'Morphing Vettoriale M3')],
   [L(pt_br, '5 sequências multi-formas (4 polígonos cada) em Skia GPU'),
    L(pt_pt, '5 sequências multi-formas (4 polígonos cada) em Skia GPU'),
    L(en_,   '5 multi-shape sequences (4 polygons each) on Skia GPU'),
    L(es_,   '5 secuencias multiforma (4 polígonos cada una) en Skia GPU'),
    L(fr_,   '5 séquences multi-formes (4 polygones chacune) sur Skia GPU'),
    L(it_,   '5 sequenze multi-forma (4 poligoni ciascuna) su Skia GPU')],
   [Widget.Layout.Simple.Align.Top.Height(72).Margins(14, 4, 14, 12).Children([
       Widget.Morph('CompMorph0').Morph
          .From(TNeoMaterialShapes.Circle)
          .AddShape(TNeoMaterialShapes.Flower)
          .AddShape(TNeoMaterialShapes.Cookie6)
          .AddShape(TNeoMaterialShapes.Burst)
          .Duration(1.1).Loop(True).AutoRotate(True).Start
          .Bg($FF2563EB).Align.Left.Width(56).Margins(4, 6, 6, 6),
       Widget.Morph('CompMorph1').Morph
          .From(TNeoMaterialShapes.SoftBurst)
          .AddShape(TNeoMaterialShapes.Puffy)
          .AddShape(TNeoMaterialShapes.Clover8)
          .AddShape(TNeoMaterialShapes.Gem)
          .Duration(1.2).Loop(True).AutoRotate(True).Start
          .Bg($FF10B981).Align.Left.Width(56).Margins(4, 6, 6, 6),
       Widget.Morph('CompMorph2').Morph
          .From(TNeoMaterialShapes.Heart)
          .AddShape(TNeoMaterialShapes.Clover4)
          .AddShape(TNeoMaterialShapes.Pill)
          .AddShape(TNeoMaterialShapes.Ghostish)
          .Duration(1.15).Loop(True).AutoRotate(False).Start
          .Bg($FFF43F5E).Align.Left.Width(56).Margins(4, 6, 6, 6),
       Widget.Morph('CompMorph3').Morph
          .From(TNeoMaterialShapes.Diamond)
          .AddShape(TNeoMaterialShapes.Cookie9)
          .AddShape(TNeoMaterialShapes.Sunny)
          .AddShape(TNeoMaterialShapes.Arch)
          .Duration(1.25).Loop(True).AutoRotate(True).Start
          .Bg($FFF59E0B).Align.Left.Width(56).Margins(4, 6, 6, 6),
       Widget.Morph('CompMorph4').Morph
          .From(TNeoMaterialShapes.Pentagon)
          .AddShape(TNeoMaterialShapes.VerySunny)
          .AddShape(TNeoMaterialShapes.Triangle)
          .AddShape(TNeoMaterialShapes.SoftBoom)
          .Duration(1.3).Loop(True).AutoRotate(True).Start
          .Bg($FF8B5CF6).Align.Left.Width(56).Margins(4, 6, 4, 6)])],
   154),

{ 10. Card QR Code ISO/IEC 18004 ao Vivo }
MakeDemoCard(
   [L(pt_br, 'QR Code ISO/IEC 18004 ao Vivo'),
    L(pt_pt, 'QR Code ISO/IEC 18004 em Direto'),
    L(en_,   'Live ISO/IEC 18004 QR Code'),
    L(es_,   'Código QR ISO/IEC 18004 en Vivo'),
    L(fr_,   'QR Code ISO/IEC 18004 en Direct'),
    L(it_,   'QR Code ISO/IEC 18004 dal Vivo')],
   [L(pt_br, 'Digite qualquer texto ou URL para gerar em tempo real'),
    L(pt_pt, 'Escreva qualquer texto ou URL para gerar em tempo real'),
    L(en_,   'Type any text or URL to generate in real time'),
    L(es_,   'Escribe cualquier texto o URL para generar en tiempo real'),
    L(fr_,   'Saisissez un texte ou une URL pour générer en temps réel'),
    L(it_,   'Digita un testo o un URL per generarlo in tempo reale')],
   [Widget.Edit
       .OnChange(Procedure(aSender : TObject)
          Begin
          If Trim(TNeoEdit(aSender).PropText) <> '' Then
             Widget.QRCode('CompQrPreview').Data(TNeoEdit(aSender).PropText);
          End)
       .TextPrompt([
          L(pt_br, 'Conteúdo do QR Code'),
          L(pt_pt, 'Conteúdo do QR Code'),
          L(en_,   'QR Code content'),
          L(es_,   'Contenido del código QR'),
          L(fr_,   'Contenu du QR Code'),
          L(it_,   'Contenuto del QR Code')])
       .Text('https://imperiumdelphi.com/neoui')
       .Prompt.Inner
       .Align.Top.Height(48).Margins(14, 4, 14, 6),
    Widget.QRCode('CompQrPreview')
       .Data('https://imperiumdelphi.com/neoui')
       .Align.Top.Height(170).Margins(70, 8, 70, 14)],
   310),

{ Espaço inferior }
Widget.Layout.Simple.Align.Top.Height(16)]));

UpdateTrackLabel(65);
UpdateDateLabel(Date);
End;

Procedure TFrameComponentes.OpenCustomPopup;
Begin
Dialogs.PopUp('DemoCustomPopup')
   .Width(310)
   .Height(210)
   .Child(
      Widget.Text
         .Text.Font.Size(16).Weight.Bold.Done.Done
         .Caption([
            L(pt_br, 'PopUp Fluente NeoUI'),
            L(pt_pt, 'PopUp Fluente NeoUI'),
            L(en_,   'NeoUI Fluent PopUp'),
            L(es_,   'PopUp Fluido NeoUI'),
            L(fr_,   'PopUp Fluide NeoUI'),
            L(it_,   'PopUp Fluente NeoUI')])
         .Align.Top
         .Height(36)
         .Margins(16, 14, 16, 4)
         .Child(
            Widget.IconButton
               .Icon.Name('Cancel').Size(0.50).Done
               .ClickClose('DemoCustomPopup')
               .Role.Secondary
               .Align.Right
               .Width(34)))
   .Child(
      Widget.Text
         .Text.Font.Size(13).Done.WordWrap.Done
         .Caption([
            L(pt_br, 'Este popup nasce leve (herda de TObject) e é destruído automaticamente ao fechar com FreeOnHide(True).'),
            L(pt_pt, 'Este popup nasce leve (herda de TObject) e é destruído automaticamente ao fechar com FreeOnHide(True).'),
            L(en_,   'This popup is lightweight (inherits from TObject) and is automatically freed on close with FreeOnHide(True).'),
            L(es_,   'Este popup es ligero (hereda de TObject) y se destruye automáticamente al cerrar con FreeOnHide(True).'),
            L(fr_,   'Ce popup est léger (hérite de TObject) et détruit automatiquement à la fermeture avec FreeOnHide(True).'),
            L(it_,   'Questo popup è leggero (eredita da TObject) e viene distrutto automaticamente alla chiusura con FreeOnHide(True).')])
         .Align.Client
         .Margins(16, 4, 16, 8))
   .Child(
      Widget.TextButton
         .Caption([
            L(pt_br, 'Entendi!'),
            L(pt_pt, 'Entendi!'),
            L(en_,   'Got it!'),
            L(es_,   '¡Entendido!'),
            L(fr_,   'Compris !'),
            L(it_,   'Capito!')])
         .ClickClose('DemoCustomPopup')
         .Role.Accent
         .Align.Bottom
         .Height(42)
         .Margins(16, 4, 16, 14))
   .Show;
End;

Procedure TFrameComponentes.OpenCalendarPopup;
Begin
Dialogs.PopUp('DemoCalendarPopup')
   .Width(332)
   .Height(390)
   .Child(
      Widget.Text
         .Text.Font.Size(15).Weight.Bold.Done.Done
         .Caption([
            L(pt_br, 'Escolher Data'),
            L(pt_pt, 'Escolher Data'),
            L(en_,   'Pick a Date'),
            L(es_,   'Elegir Fecha'),
            L(fr_,   'Choisir une Date'),
            L(it_,   'Scegli una Data')])
         .Align.Top
         .Height(36)
         .Margins(14, 10, 14, 4)
         .Child(
            Widget.IconButton
               .Icon.Name('Cancel').Size(0.50).Done
               .ClickClose('DemoCalendarPopup')
               .Role.Secondary
               .Align.Right
               .Width(32)))
   .Child(
      Widget.DatePicker
         .SelectedDate(Date)
         .DisplayedMonth(Date)
         .SetDayMarkers(Date,     [$FF10B981, $FF2563EB])
         .SetDayMarkers(Date + 1, [$FFF59E0B])
         .SetDayMarkers(Date + 2, [$FFEF4444, $FF8B5CF6])
         .OnDateChange(Procedure(aDate : TDateTime)
            Begin
            Widget.WeekStrip('CompWeekStrip').SelectedDate(aDate);
            UpdateDateLabel(aDate);
            TNeoFrameManager.Current.Hide('DemoCalendarPopup');
            End)
         .Align.Client
         .Margins(8, 2, 8, 10))
   .Show;
End;

Procedure TFrameComponentes.DoActivate;
Var
   Li : Integer;
Begin
Inherited;
Widget.LoadingIndicator('CompLoading').Start;
Widget.WavyProgressIndicator('CompWavyCirc').Start;
Widget.WavyProgressIndicator('CompWavyLin').Start;
Widget.WavyTracker('CompWavyTrackFixed').Start;
Widget.WavyTracker('CompWavyTrackInc').Start;
For Li := 0 To 4 Do
   Widget.Morph('CompMorph' + Li.ToString).StartAnimation;
End;

Procedure TFrameComponentes.DoDeactivate;
Var
   Li : Integer;
Begin
Widget.LoadingIndicator('CompLoading').Stop;
Widget.WavyProgressIndicator('CompWavyCirc').Stop;
Widget.WavyProgressIndicator('CompWavyLin').Stop;
Widget.WavyTracker('CompWavyTrackFixed').Stop;
Widget.WavyTracker('CompWavyTrackInc').Stop;
For Li := 0 To 4 Do
   Widget.Morph('CompMorph' + Li.ToString).StopAnimation;
Inherited;
End;

Initialization
TNeoFrameManager.Register('Componentes', TFrameComponentes);

End.
