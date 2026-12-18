# NeoUI.PdfViewer — Visualizador de PDF Multiplataforma (Skia 60fps)

O **`TNeoPdfViewer`** (`Widget.PdfViewer`) abre e renderiza **qualquer arquivo PDF externo** (arquivo local, `TStream`, `TBytes`, Base64 ou URL) diretamente no canvas Skia do NeoUI usando decodificadores nativos do SO — com **zero problema de airspace** (PopUps, Dialogs, Menus e NaviBar passam por cima normalmente em todas as plataformas).

---

## 1. Provedores Nativos por Plataforma

| Plataforma | Unit | Motor de Decodificação | Dependência Externa |
|---|---|---|---|
| **Windows** | `NeoUI.PdfViewer.Windows` | `pdfium.dll` (carregamento dinâmico quando presente ao lado do `.exe` ou no `PATH`) + fallback seguro | Opcional (`pdfium.dll`) |
| **Android** | `NeoUI.PdfViewer.Android` | `android.graphics.pdf.PdfRenderer` via JNI (nativo API 21+) | Zero (embutido no Android OS) |
| **iOS / macOS** | `NeoUI.PdfViewer.Apple` | `CoreGraphics` (`CGPDFDocument` / `CGPDFPage`, com suporte a senha) | Zero (embutido no iOS/macOS) |
| **Testes / Fallback** | `NeoUI.PdfViewer.Provider` | `TNeoPdfFakeProvider` (headless, prioridade `-100`) | Zero |

---

## 2. Uso Básico Fluente

```pascal
Uses
   NeoUI.Widget,
   NeoUI.PdfViewer;

Var
   LPdf : TNeoPdfViewer;
Begin
LPdf := Widget.PdfViewer('LeitorNF')
   .ViewMode.ContinuousVertical
   .FitMode.FitWidth
   .ReadingMode.Normal
   .ShowToolbar(True)
   .OnLoaded(Procedure(aPages : Integer)
      Begin
      // PDF pronto com aPages páginas
      End)
   .OnPageChanged(Procedure(aCur, aTotal : Integer)
      Begin
      // Atualiza indicador de página (1-based)
      End)
   .OnError(Procedure(aMsg : String)
      Begin
      // Tratar erro de abertura/download
      End)
   .LoadUrl('https://api.empresa.com/notas/1042.pdf')
   .Align.Client;
End;
```

---

## 3. Origens de Carregamento

| Método | Descrição |
|---|---|
| `.LoadFile(aFilePath, aPassword = '')` | Abre um arquivo `.pdf` local do disco |
| `.LoadStream(aStream, aPassword = '')` | Abre a partir de qualquer `TStream` em memória |
| `.LoadBytes(aBytes, aPassword = '')` | Abre direto de `TBytes` (ex.: vindo de `Report.Create...ToBytes` ou de uma API REST) |
| `.LoadBase64(aBase64, aPassword = '')` | Decodifica string Base64 (aceita prefixo `data:application/pdf;base64,`) |
| `.LoadUrl(aUrl, aPassword = '')` | Faz download assíncrono em background thread e abre na main thread |
| `.Unlock(aPassword)` | Reabre o documento atual informando a senha |
| `.CloseDocument` | Fecha o documento e libera o cache LRU |

---

## 4. Mini-DSLs Fluentes (Regra 13)

- **`.ViewMode`**:
  - `.ContinuousVertical` — scroll contínuo vertical (padrão)
  - `.ContinuousHorizontal` — folheamento contínuo horizontal
  - `.SinglePage` — uma página por vez
  - `.TwoPages` — duas páginas lado a lado (tablets/desktop)
- **`.FitMode`**:
  - `.FitWidth` — ajusta à largura disponível (padrão)
  - `.FitPage` — encaixa a página inteira na tela
  - `.ActualSize` — tamanho real em pontos (100%)
- **`.ReadingMode`** (filtros de cor em GPU via `TSkColorFilter`, custo zero):
  - `.Normal` — papel branco original
  - `.Night` — inversão suave de luminância para leitura noturna confortável
  - `.Sepia` — tom amarelado quente para leitura prolongada

---

## 5. Controle Programático, Cache LRU, Senha e Share

```pascal
// Navegação
LPdf.GoToPage(0);          // 0-based
LPdf.NextPage;
LPdf.PrevPage;

// Zoom e Rotação
LPdf.Zoom(1.5);            // 0.25 .. 5.0
LPdf.ZoomIn(0.25);
LPdf.ZoomOut(0.25);
LPdf.RotateClockwise;
LPdf.RotateCounterClockwise;
LPdf.Rotation(90);

// Interface e Performance
LPdf.ShowToolbar(False);   // default False (limpo); True exibe pílula página/zoom
LPdf.MaxCachePages(8);     // limite de páginas no cache LRU
LPdf.PageGap(14);          // espaçamento entre páginas

// Exportação e Compartilhamento
LPdf.SaveToFile('C:\Temp\copia.pdf');
LPdf.Share('Compartilhar PDF', 'Documento.pdf');
```

### PDF Protegido por Senha
Quando o documento exige senha (`LoadState = plsPasswordRequired`), o `TNeoPdfViewer`:
- Abre automaticamente um `Dialogs.PopUp` nativo do NeoUI (respeitando Light/Dark) solicitando a senha e chamando `Unlock(...)`; ou
- Executa o callback customizado registrado em `.OnPasswordRequired(Procedure(aSubmit : TProc<String>) Begin aSubmit('senha'); End)`.

---

## 6. Eventos e Propriedades Somente Leitura

- **Eventos:** `.OnLoaded(TProc<Integer>)`, `.OnPageChanged(TProc<Integer, Integer>)`, `.OnZoomChanged(TProc<Single>)`, `.OnError(TProc<String>)`, `.OnPasswordRequired(TProc<TProc<String>>)`.
- **Estado:** `PageCount`, `CurrentPage` (0-based), `LoadState` (`plsIdle`, `plsLoading`, `plsReady`, `plsPasswordRequired`, `plsError`), `PropZoom`, `PropRotation`, `LastError`, `Provider`.
