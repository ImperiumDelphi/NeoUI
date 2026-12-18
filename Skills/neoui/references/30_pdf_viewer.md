# 30 — Visualizador de PDF Multiplataforma (`Widget.PdfViewer`)

`TNeoPdfViewer` (`NeoUI.PdfViewer`, fábrica `Widget.PdfViewer`) exibe qualquer PDF (`LoadFile`, `LoadStream`, `LoadBytes`, `LoadBase64`, `LoadUrl`) no canvas Skia a 60fps (zero airspace) com cache LRU de páginas e decodificadores nativos:
- **Android:** `android.graphics.pdf.PdfRenderer` via JNI (nativo API 21+, zero dependência)
- **iOS / macOS:** `CoreGraphics` `CGPDFDocument` (nativo Apple, com suporte a senha)
- **Windows:** `pdfium.dll` dinâmico quando presente + fallback seguro
- **Testes:** `TNeoPdfFakeProvider`

## Exemplo Canônico

```pascal
Uses
   NeoUI.Widget,
   NeoUI.PdfViewer;

FPdf := Widget.PdfViewer('LeitorPdf')
   .ViewMode.ContinuousVertical
   .FitMode.FitWidth
   .ReadingMode.Normal
   .ShowToolbar(False) // padrão limpo; passe True para exibir pílula de página/zoom
   .OnPageChanged(Procedure(aCur, aTotal : Integer) Begin ... End)
   .LoadBytes(LBytes)
   .Align.Client;
```

## Recursos
- **Mini-DSLs:** `.ViewMode` (`.ContinuousVertical`/`.ContinuousHorizontal`/`.SinglePage`/`.TwoPages`), `.FitMode` (`.FitWidth`/`.FitPage`/`.ActualSize`), `.ReadingMode` (`.Normal`/`.Night`/`.Sepia`).
- **Controle:** `.GoToPage`, `.NextPage`, `.PrevPage`, `.Zoom`, `.ZoomIn`, `.ZoomOut`, `.RotateClockwise`, `.RotateCounterClockwise`, `.Unlock`, `.SaveToFile`, `.Share`.
- **Manual completo:** `C:\Delphi\NeoUI\Manuais\NeoUI.PdfViewer.md`.
