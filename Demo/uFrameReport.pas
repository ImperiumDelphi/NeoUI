Unit uFrameReport;

{ Sub-frame do Gerador de Relatórios PDF Vetorial (NeoUI.Report + Widget.ReportPreview):
  - Preset 1: Orçamento / Ordem de Serviço (padrão Serviço Urbano com QR Pix e Assinatura)
  - Preset 2: Relatório Gerencial Multi-Página (Tabela longa + Gráfico vetorial Skia)
  - Preset 3: Cupom Térmico 80mm (Altura contínua + Code128 + QRCode)
  - Ações: Zoom, Paginação e Share nativo do PDF! }

Interface

Uses
   NeoUI.FrameBase;

Type
   TFrameReport = Class(TNeoFrameBase)
   Private
      FActiveTitle : String;
      Procedure LoadQuoteReport;
      Procedure LoadExecutiveReport;
      Procedure LoadThermalReceipt;
      Procedure ShareCurrentPdf;
      Procedure ZoomIn;
      Procedure ZoomOut;
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Layouts,
   NeoUI.Buttons,
   NeoUI.Widget,
   NeoUI.Report,
   NeoUI.Report.Fonts,
   NeoUI.Report.Data,
   NeoUI.Report.Elements,
   NeoUI.Report.Engine,
   NeoUI.FrameManager;

Constructor TFrameReport.Create;
Begin
Inherited Create;
UseTheme(True);
Role.Main;
Panel.Main;
TitleBar.Visible(False).Done;

Children([
   Widget.Layout.Simple
      .Role.Primary
      .Align.Top
      .Height(52)
      .Children([
         Widget.IconButton
            .Icon.Name('ArrowLeft').Size(0.55).Done
            .ClickClose('Report')
            .Align.Left
            .Width(46)
            .Margins(6, 4, 2, 4),
         Widget.Text
            .Text.Font.Size(15).Weight.Bold.Done.Done
            .Caption('NeoUI Report (PDF Vetorial)')
            .Align.Client
            .Margins(6, 14, 6, 8),
         Widget.IconTextButton
            .Icon.Name('Share').Size(0.50).Done
            .Caption('Share PDF')
            .OnClick(ShareCurrentPdf)
            .Role.Accent
            .Align.Right
            .Width(112)
            .Margins(4, 7, 8, 7)
      ]),
   Widget.Layout.Simple
      .Role.Secondary
      .Align.Top
      .Height(44)
      .Children([
         Widget.TextButton
            .Caption('Orçamento/OS')
            .OnClick(LoadQuoteReport)
            .Role.Primary
            .Align.Left
            .Width(116)
            .Margins(8, 5, 4, 5),
         Widget.TextButton
            .Caption('Gerencial')
            .OnClick(LoadExecutiveReport)
            .Role.Primary
            .Align.Left
            .Width(96)
            .Margins(2, 5, 4, 5),
         Widget.TextButton
            .Caption('Térmico 80mm')
            .OnClick(LoadThermalReceipt)
            .Role.Primary
            .Align.Left
            .Width(116)
            .Margins(2, 5, 4, 5)
      ]),
   Widget.Layout.Simple
      .Role.Primary
      .Align.Bottom
      .Height(46)
      .Children([
         Widget.TextButton
            .Caption('< Ant')
            .OnClick(Procedure Begin Widget.ReportPreview('DemoReportPreview').PrevPage; End)
            .Role.Secondary
            .Align.Left
            .Width(72)
            .Margins(8, 6, 4, 6),
         Widget.TextButton
            .Caption('Próx >')
            .OnClick(Procedure Begin Widget.ReportPreview('DemoReportPreview').NextPage; End)
            .Role.Secondary
            .Align.Left
            .Width(72)
            .Margins(2, 6, 8, 6),
         Widget.Text('ReportPageLabel')
            .Text.Font.Size(12).Weight.SemiBold.Done.Done
            .Caption('Página 1 / 1')
            .Align.Client
            .Margins(8, 14, 8, 8),
         Widget.TextButton
            .Caption('+')
            .OnClick(ZoomIn)
            .Role.Secondary
            .Align.Right
            .Width(42)
            .Margins(2, 6, 8, 6),
         Widget.TextButton
            .Caption('-')
            .OnClick(ZoomOut)
            .Role.Secondary
            .Align.Right
            .Width(42)
            .Margins(2, 6, 2, 6)
      ]),
   Widget.ReportPreview('DemoReportPreview')
      .FitWidth(True)
      .PanEnabled(True)
      .PinchZoom(True)
      .ZoomRange(0.5, 4.0)
      .OnPageChanged(Procedure(aCur, aTotal : Integer)
         Begin
         Widget.Text('ReportPageLabel').Caption(Format('Página %d / %d', [aCur, aTotal]));
         End)
      .Align.Client
]);

LoadQuoteReport;
End;

Procedure TFrameReport.LoadQuoteReport;
Var
   LRep : TNeoReport;
Begin
FActiveTitle := 'Orcamento_OS_1042.pdf';
LRep := Report.Create;
Try
   LRep
      .Page.A4.Portrait.UnitMm.Margins(12).Done
      .Meta.Title('Orçamento / OS #1042').Author('NeoUI Framework').Done
      .Watermark('APROVADO', $141E3A5F, -36, 62)
      .PageHeader(Procedure(Const aBand : TNeoReportBand)
         Var
            LRow  : TNeoReportContainer;
            LInfo : TNeoReportContainer;
         Begin
         LRow := aBand.AddRow(10);
         LRow.AddImage.FallbackInitials('SU', $FF1E3A5F).Circle(True).Size(42, 42);
         LInfo := LRow.AddColumn(2);
         LInfo.AddText('Serviço Urbano — Soluções Técnicas').Font.Size(14).Bold.Color($FF0F172A).Done;
         LInfo.AddText('CNPJ 12.345.678/0001-99 · contato@servicourbano.com.br').Font.Size(8.5).Color($FF64748B).Done;
         LRow.AddBadge('APROVADO', $FFDCFCE7, $FF166534);
         aBand.AddSpacer(4);
         aBand.AddDivider($FFCBD5E1, 0.75).DividerLabel('ORDEM DE SERVIÇO Nº 1042');
         End)
      .Detail(Procedure(Const aBand : TNeoReportBand)
         Var
            LCard : TNeoReportContainer;
            LRowC : TNeoReportContainer;
            LRowB : TNeoReportContainer;
            LColP : TNeoReportContainer;
         Begin
         LCard := aBand.AddBox(10).Fill($FFF8FAFC).Border($FFE2E8F0, 0.75).Radius(6) As TNeoReportContainer;
         LRowC := LCard.AddRow(12);
         LRowC.AddKeyValue('CLIENTE', 'Ana Carolina Silva').Font.Bold.Done;
         LRowC.AddKeyValue('AGENDAMENTO', '10/12/2026 · 09:00 às 12:00');
         LRowC.AddKeyValue('TELEFONE', '(11) 98765-4321');
         aBand.AddSpacer(8);

         aBand.AddTable
            .TableBorder.Horizontal
            .HeaderColors($FF1E3A5F, TAlphaColors.White)
            .AddColumn('Item / Serviço', 'desc', 3.4)
            .Column('Qtd', 'qtd').Weight(0.7).Align.Center.Done
            .Column('Unitário', 'unit').Weight(1.2).Align.Right.Done
            .Column('Total', 'tot').Weight(1.2).Align.Right.Done
            .AddRow(['Instalação de Quadro Elétrico Bifásico', '1', 'R$ 850,00', 'R$ 850,00'])
            .AddRow(['Disjuntores DIN 20A + DPS + Barramento', '4', 'R$ 65,00', 'R$ 260,00'])
            .AddRow(['Visita Técnica e Laudo de Aterramento', '1', 'R$ 180,00', 'R$ 180,00'])
            .FooterRow(['TOTAL DO ORÇAMENTO', '', '', 'R$ 1.290,00']);

         aBand.AddSpacer(10);
         aBand.AddText('Checklist de Execução').Font.Size(10.5).Bold.Color($FF0F172A).Done;
         aBand.AddCheckBox('Teste de tensão e continuidade aprovado', True);
         aBand.AddCheckBox('Identificação de todos os circuitos no quadro', True);
         aBand.AddCheckBox('Limpeza da área de trabalho concluída', True);
         aBand.AddSpacer(6);
         aBand.AddProgressBar(100, 10).Colors($FF16A34A, $FFE2E8F0);

         aBand.AddSpacer(12);
         LRowB := aBand.AddRow(12);
         LRowB.AddQRCode('00020126330014br.gov.bcb.pix0111123456789015204000053039865802BR', 76);
         LColP := LRowB.AddColumn(3);
         LColP.AddRichText
            .Span('Pagamento via Pix: ').Bold.Done
            .Span('aponte a câmera do app do seu banco para o QR Code ao lado.').Color($FF475569).Done;
         LColP.AddSpacer(4);
         LColP.AddBarcode('104220261290', 170, 36).Kind.Code128;

         aBand.AddSpacer(16);
         LRowB := aBand.AddRow(24);
         LRowB.AddSignature('Ana Carolina Silva', 'Cliente · CPF 123.456.789-01').DateText('{{Date}}');
         LRowB.AddSignature('Carlos Mendes', 'Técnico Responsável · CREA-SP').DateText('{{Date}}');
         End)
      .PageFooter(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddDivider($FFE2E8F0, 0.5);
         aBand.AddText('Gerado por NeoUI.Report (Skia PDF) · Página {{Page}} de {{TotalPages}} · {{DateTime}}')
            .AlignText.Right.Font.Size(8).Color($FF64748B).Done;
         End);

   Widget.ReportPreview('DemoReportPreview').LoadReport(LRep);
Finally
   LRep.Free;
   End;
End;

Procedure TFrameReport.LoadExecutiveReport;
Var
   LRep : TNeoReport;
Begin
FActiveTitle := 'Relatorio_Gerencial_NeoUI.pdf';
LRep := Report.Create;
Try
   LRep
      .Page.A4.Portrait.UnitMm.Margins(12).Done
      .Meta.Title('Relatório Gerencial — Desempenho Mensal').Done
      .PageHeader(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddText('Relatório Gerencial de Faturamento').Font.Size(15).Bold.Color($FF0F172A).Done;
         aBand.AddText('Demonstração de gráficos vetoriais Skia + tabela multi-página com cabeçalho repetido')
            .Font.Size(8.5).Color($FF64748B).Done;
         aBand.AddDivider($FFCBD5E1, 0.75);
         End)
      .ReportHeader(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddText('Evolução Semestral (Desenho Vetorial Direto no ISkCanvas)').Font.Size(10).Bold.Done;
         aBand.AddCustomDraw(105, Procedure(Const aCanvas : ISkCanvas; Const aRect : TRectF;
            Const aCtx : TNeoReportEvalContext)
            Const
               C_VALS : Array[0..5] Of Single = (0.55, 0.72, 0.64, 0.88, 0.82, 1.00);
               C_MES  : Array[0..5] Of String = ('Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez');
            Var
               LPaint : ISkPaint;
               LFont  : ISkFont;
               LColW  : Single;
               LBarH  : Single;
               I      : Integer;
               LX     : Single;
            Begin
            LPaint := TSkPaint.Create;
            LPaint.AntiAlias := True;
            LFont := TNeoReportFontManager.Current.MakeSkFont(TNeoReportFontManager.DefaultFontSpec);
            LColW := aRect.Width / 6.0;
            For I := 0 To 5 Do
               Begin
               LBarH := (aRect.Height - 24.0) * C_VALS[I];
               LX    := aRect.Left + I * LColW + LColW * 0.22;
               LPaint.Color := $FF1E3A5F;
               aCanvas.DrawRoundRect(TRectF.Create(LX, aRect.Bottom - 18.0 - LBarH,
                  LX + LColW * 0.56, aRect.Bottom - 18.0), 4, 4, LPaint);
               LPaint.Color := $FF475569;
               aCanvas.DrawSimpleText(C_MES[I], LX + 6, aRect.Bottom - 4, LFont, LPaint);
               End;
            End).Fill($FFF8FAFC).Border($FFE2E8F0, 0.75).Radius(6).Padding(8);
         aBand.AddSpacer(8);
         End)
      .Detail(Procedure(Const aBand : TNeoReportBand)
         Var
            LTbl : TNeoReportTableElement;
            K    : Integer;
         Begin
         LTbl := aBand.AddTable
            .TableBorder.Horizontal
            .RepeatHeader(True)
            .Column('Contrato', 'id').Weight(0.9).Align.Center.Done
            .AddColumn('Cliente / Serviço', 'nome', 3.0)
            .Column('Status', 'status').Weight(1.1).Align.Center.Done
            .Column('Valor', 'valor').Weight(1.2).Align.Right.Done;
         For K := 1 To 42 Do
            LTbl.AddRow([
               '#' + IntToStr(9400 + K),
               'Contrato Corporativo de Manutenção #' + IntToStr(K),
               'Ativo',
               'R$ ' + FormatFloat('#,##0.00', 450 + K * 75.5)
            ]);
         LTbl.FooterRow(['TOTAL', '42 contratos listados', '', 'R$ 86.992,50']);
         End)
      .PageFooter(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddDivider($FFE2E8F0, 0.5);
         aBand.AddText('Página {{Page}} de {{TotalPages}}').AlignText.Right.Font.Size(8).Color($FF64748B).Done;
         End);

   Widget.ReportPreview('DemoReportPreview').LoadReport(LRep);
Finally
   LRep.Free;
   End;
End;

Procedure TFrameReport.LoadThermalReceipt;
Var
   LRep : TNeoReport;
Begin
FActiveTitle := 'Cupom_Termico_80mm.pdf';
LRep := Report.Create;
Try
   LRep
      .Page.Thermal80mm.ContinuousHeight(True).UnitMm.Margins(4).Done
      .Detail(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddText('NEOUI EXPRESS').AlignText.Center.Font.Size(12).Bold.Done;
         aBand.AddText('CUPOM NÃO FISCAL · 80mm CONTÍNUO').AlignText.Center.Font.Size(7.5).Color($FF64748B).Done;
         aBand.AddDivider($FF0F172A, 0.6).Style.Dashed;
         aBand.AddTable
            .TableBorder.Horizontal
            .HeaderColors($FFF1F5F9, $FF0F172A)
            .Zebra(TAlphaColors.White, TAlphaColors.White)
            .GridColor($FFCBD5E1)
            .HeaderHeight(18)
            .RowHeight(17)
            .FontSize(8.0)
            .Column('#', 'item').Weight(0.45).Align.Center.Done
            .AddColumn('Descrição', 'desc', 2.45)
            .Column('Valor', 'valor').Weight(1.10).Align.Right.Done
            .AddRow(['01', 'Instalação Ponto Wi-Fi', 'R$ 150,00'])
            .AddRow(['02', 'Cabo Cat6 15m', 'R$ 60,00'])
            .AddRow(['03', 'Configuração Roteador', 'R$ 90,00'])
            .FooterRow(['', 'TOTAL PAGO', 'R$ 300,00']);
         aBand.AddDivider($FF0F172A, 0.6).Style.Dashed;
         aBand.AddSpacer(6);
         aBand.AddBarcode('802026000300', 190, 34).Kind.Code128;
         aBand.AddSpacer(6);
         aBand.AddQRCode('https://neoui.dev/recibo/802026', 72);
         aBand.AddSpacer(4);
         aBand.AddText('Obrigado pela preferência! · {{DateTime}}').AlignText.Center.Font.Size(7.5).Done;
         End);
   Widget.ReportPreview('DemoReportPreview').LoadReport(LRep);
Finally
   LRep.Free;
   End;
End;

Procedure TFrameReport.ShareCurrentPdf;
Begin
Widget.ReportPreview('DemoReportPreview').Share('Compartilhar Relatório PDF', FActiveTitle);
End;

Procedure TFrameReport.ZoomIn;
Begin
Widget.ReportPreview('DemoReportPreview').Zoom(Widget.ReportPreview('DemoReportPreview').PropZoom + 0.15);
End;

Procedure TFrameReport.ZoomOut;
Begin
Widget.ReportPreview('DemoReportPreview').Zoom(Widget.ReportPreview('DemoReportPreview').PropZoom - 0.15);
End;

Initialization
TNeoFrameManager.Register('Report', TFrameReport);

End.
