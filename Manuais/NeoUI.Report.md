# NeoUI.Report — Gerador de Relatórios Vetoriais em PDF (Skia)

O módulo **`NeoUI.Report`** é o motor de relatórios corporativos **100% Pascal + Skia** (`TSkDocument.MakePDF` / `ISkCanvas`) do Framework NeoUI. Ele gera PDFs vetoriais multiplataforma (Windows, Android, iOS, macOS e Linux), imagens PNG/JPEG por página, lotes em streaming (`Report.Batch`) e pré-visualização interativa em tela (`Widget.ReportPreview`).

---

## 1. Arquitetura Two-Pass (2 Passagens)

1. **Passagem 1 (Layout & Paginação):** mede textos (`WordWrap` / `ISkParagraph`), alturas dinâmicas, tabelas que cruzam páginas com cabeçalho repetido, grupos com `StartNewPage` / `ResetPageNumber`, altura contínua (`ContinuousHeight`) para bobinas térmicas e agregadores (`Sum`, `Avg`, `Min`, `Max`, `Count`). Calcula o número real de páginas (`{{TotalPages}}` e `{{DocTotalPages}}`) antes de desenhar a primeira página.
2. **Passagem 2 (Renderização Vetorial):** desenha cada página sobre um `ISkCanvas`, servindo tanto para `TSkDocument.MakePDF`, quanto para `RenderPageToImage` e `Widget.ReportPreview`.

---

## 2. Exemplo Fluente Completo (Orçamento / OS)

```pascal
Uses
   NeoUI.Report,
   NeoUI.Report.Elements,
   NeoUI.Report.Engine;

Var
   LRep : TNeoReport;
Begin
LRep := Report.Create;
Try
   LRep
      .Page.A4.Portrait.UnitMm.Margins(12).Done
      .Meta.Title('Orçamento #1042').Author('Minha Empresa').Done
      .Watermark('APROVADO', $141E3A5F, -36, 62)
      .PageHeader(Procedure(Const aBand : TNeoReportBand)
         Var
            LRow : TNeoReportContainer;
         Begin
         LRow := aBand.AddRow(10);
         LRow.AddImage.FallbackInitials('SU', $FF1E3A5F).Circle(True).Size(40, 40);
         LRow.AddColumn(2).AddText('Minha Empresa Ltda').Font.Size(14).Bold.Done;
         LRow.AddBadge('APROVADO', $FFDCFCE7, $FF166534);
         aBand.AddDivider($FFCBD5E1, 0.75).DividerLabel('ORÇAMENTO Nº 1042');
         End)
      .Detail(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddTable
            .TableBorder.Horizontal
            .AddColumn('Descrição', 'desc', 3.0)
            .Column('Qtd', 'qtd').Weight(0.8).Align.Center.Done
            .Column('Total', 'total').Weight(1.2).Align.Right.Done
            .AddRow(['Instalação Elétrica', '1', 'R$ 850,00'])
            .FooterRow(['TOTAL', '', 'R$ 850,00']);
         aBand.AddSpacer(10);
         aBand.AddQRCode('00020126330014br.gov.bcb.pix...', 72);
         aBand.AddSignature('Ana Carolina', 'Cliente').DateText('{{Date}}');
         End)
      .PageFooter(Procedure(Const aBand : TNeoReportBand)
         Begin
         aBand.AddDivider($FFE2E8F0, 0.5);
         aBand.AddText('Página {{Page}} de {{TotalPages}} · {{Date}}').AlignText.Right.Font.Size(8).Done;
         End);

   LRep.Share('Orçamento #1042', 'Orcamento_1042.pdf');
Finally
   LRep.Free;
   End;
End;
```

---

## 3. Catálogo de Elementos Vetoriais

- **Formas Geométricas:** `AddLine` (com `.Style.Solid/Dashed/Dotted/DashDot/Double`, `.ArrowStart`, `.ArrowEnd`), `AddDivider` (com `.DividerLabel`), `AddRect`, `AddRoundRect`, `AddCircle`, `AddOval`, `AddArc`, `AddPieSlice`, `AddPolygon`, `AddStar`, `AddPath` (SVG path string), todas com `.Fill`, `.GradientLinear`, `.GradientRadial`, `.Border`, `.Radius`, `.Corners`, `.Shadow`, `.Opacity`, `.Rotation` e `.Link(url)`.
- **Textos & Dados:** `AddText`, `AddField` (com `.Format.Currency/Number/Percent/Date/DateTime/CpfCnpj/Phone/Custom`), `AddRichText` (múltiplos `.Span(...).Bold.Italic.Underline.Color.Background.Done`), `AddBadge`, `AddKeyValue`.
- **Mídia & Vetores:** `AddImage` (`FromFile`, `FromStream`, `FromBytes`, `FromSkImage`, `FromBase64`, `FromUrl`, `Fit.*`, `Circle`, `FallbackInitials`), `AddIcon` (qualquer ícone do `TNeoIconRegistry`/`ISIcons`), `AddSvg` (`ISkSVGDOM`), `AddQRCode` (vetorial), `AddBarcode` (`Code128`, `ITF25`, `EAN13`, `EAN8`, `Code39`), `AddCheckBox`, `AddProgressBar`, `AddSignature`, `AddCustomDraw` (desenho livre ou `NeoUI.Charts`).
- **Layouts:** `AddRow`, `AddColumn`, `AddBox`, `AddSpacer`, `AddTable` (quebra automática multi-página com `.RepeatHeader(True)`, `.Zebra`, `.FooterRow`), além de posicionamento absoluto `.At(X, Y).Size(W, H)`.

---

## 4. Bandas, Grupos, Bobina Térmica e Batch em Streaming

- **Bandas:** `.Background`, `.Watermark(...)`, `.PageHeader`, `.ReportHeader`, `.GroupHeader(field, ...)`, `.Detail`, `.GroupFooter`, `.ReportSummary`, `.PageFooter`.
- **Opções de Banda:** `.ParityAll` / `.ParityOddOnly` / `.ParityEvenOnly`, `.SuppressOnFirstPage`, `.SuppressOnLastPage`, `.StartNewPage`, `.StartNewPageAfter`, `.ResetPageNumber`, `.PrintAtBottom`, `.Columns(N, Gap)` (etiquetas/catálogos), `.Zebra(even, odd)`.
- **Bobina Térmica:** `.Page.Thermal80mm.ContinuousHeight(True).UnitMm.Margins(4).Done` (ou `.Thermal58mm`).
- **Batch em Streaming (`Report.Batch`):** emite milhares de documentos em 1 único PDF sem acumular RAM:
  ```pascal
  LBatch := Report.Batch.BeginFile('C:\Lote\Notas.pdf', 'Lote Notas Fiscais');
  Try
     For LNota In LNotas Do
        LBatch.AddBuild(MontarNota(LNota).Build, True);
  Finally
     LBatch.Finish;
     LBatch.Free;
     End;
  ```
- **Tokens suportados:** `{{Page}}`, `{{TotalPages}}`, `{{DocPage}}`, `{{DocTotalPages}}`, `{{Date}}`, `{{Time}}`, `{{DateTime}}`, `{{Row}}`, `{{Group}}`, `{{GroupIndex}}`, `{{Field:nome}}`, `{{Sum:campo}}`, `{{gsum:campo}}`, `{{count}}`, `{{gcount}}`, além de variáveis customizadas via `.Variable('chave', 'valor')`.

---

## 5. Fontes Customizadas, Preview e DataTable

- **Fontes `.ttf`/`.otf`:** `Report.Fonts.RegisterFile('Inter', 'Inter-Regular.ttf', rfwRegular)` / `RegisterStream` / `RegisterResource`.
- **Visualizador em Tela:** `Widget.ReportPreview.LoadReport(LRep)` com `.NextPage`, `.PrevPage`, `.GoToPage`, `.Zoom`, `.FitWidth`, `.SaveToFile`, `.Share`.
- **Exportação direta de `TNeoDataTable`:** `LTable.ExportToPdf('relatorio.pdf', 'Contratos', False)` ou `LTable.SharePdf('Contratos')`.
