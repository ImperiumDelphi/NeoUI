# 29 — Gerador de Relatórios PDF Vetorial (`Report.*` & `Widget.ReportPreview`)

Motor de relatórios vetoriais **100% Pascal + Skia** (`TSkDocument.MakePDF` / `ISkCanvas`), multiplataforma, com paginação Two-Pass, `Report.Batch` em streaming, `Widget.ReportPreview` e exportação direta de `TNeoDataTable`.

## Units Principais
- `NeoUI.Report` (fachada `Report.Create`, `Report.Fonts`, `Report.Batch`)
- `NeoUI.Report.Elements` (formas geométricas, `Text`, `RichText`, `Field`, `Badge`, `KeyValue`, `Image`, `Icon`, `Svg`, `QRCode`, `Barcode`, `CheckBox`, `ProgressBar`, `Signature`, `CustomDraw`, `Row`, `Column`, `Box`, `Table`)
- `NeoUI.Report.Engine` (`TNeoReportBand`, `TNeoReportBuild`, `TNeoReportBatch`, `SharePdfFile`)
- `NeoUI.Report.Preview` (`Widget.ReportPreview`)

## Exemplo Canônico

```pascal
Uses
   NeoUI.Report,
   NeoUI.Report.Elements,
   NeoUI.Report.Engine;

LRep := Report.Create;
Try
   LRep
      .Page.A4.Portrait.UnitMm.Margins(12).Done
      .Meta.Title('Orçamento #1042').Done
      .Watermark('APROVADO')
      .PageHeader(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddText('Minha Empresa').Font.Size(14).Bold.Done;
         aBand.AddDivider($FFCBD5E1, 0.75);
         End)
      .Detail(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddTable
            .TableBorder.Horizontal
            .AddColumn('Item', 'desc', 3.0)
            .Column('Total', 'tot').Weight(1.2).Align.Right.Done
            .AddRow(['Serviço Técnico', 'R$ 850,00'])
            .FooterRow(['TOTAL', 'R$ 850,00']);
         aBand.AddQRCode('00020126330014br.gov.bcb.pix...', 72);
         aBand.AddSignature('Cliente', 'CPF 000.000.000-00').DateText('{{Date}}');
         End)
      .PageFooter(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddText('Página {{Page}} de {{TotalPages}}').AlignText.Right.Font.Size(8).Done;
         End);
   LRep.Share('Orçamento', 'Orcamento_1042.pdf');
Finally
   LRep.Free;
   End;
```

## Recursos-Chave
- **Batch em streaming:** `Report.Batch.BeginFile(path)` → `.AddBuild(LRep.Build, True)` → `.Finish` (emite milhares de documentos sem acumular RAM).
- **Bobina térmica:** `.Page.Thermal80mm.ContinuousHeight(True)` / `.Thermal58mm`.
- **Preview em tela:** `Widget.ReportPreview.LoadReport(LRep)` + `.NextPage`/`.PrevPage`/`.Zoom`/`.Share`.
- **Atalho DataTable:** `LDataTable.ExportToPdf(path, title, landscape)` / `LDataTable.SharePdf(title)`.
- **Manual completo:** `C:\Delphi\NeoUI\Manuais\NeoUI.Report.md`.
