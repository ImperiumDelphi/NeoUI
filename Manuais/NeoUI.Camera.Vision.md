# NeoUI.Camera.Vision — Leitor de QRCode, Código de Barras & OCR

Módulo unificado de visão computacional acoplado diretamente à `TNeoCamera`, com **multi-detecção completa por frame** (`Bounds` normalizados `0..1`, `Corners` de 4 vértices, `Format`, `Kind` e `RawValue`), **Overlay Skia 60fps**, **Smart Parsers BR** (Pix EMV, Boleto ITF-44, NF-e/NFC-e, CPF, CNPJ, Placa Mercosul, `R$`, CEP) e backends por plataforma.

---

## 1. API Fluente acoplada à `TNeoCamera`

```pascal
Uses
   NeoUI.Camera,
   NeoUI.Camera.Vision,
   NeoUI.Camera.Vision.Types;

FCamera := Widget.Camera;
FCamera.Align.Client;
FCamera.Scanner
   .Mode.All                  // Off | QRCode | Barcode | BarcodeAndQR | OCR | All
   .Overlay.ReticleLaser      // None | Reticle | ReticleLaser | BoxesOnly
   .HighlightDetected(True)   // Desenha polígonos/caixas em todos os itens detectados
   .RestrictToROI(False)      // True = filtra apenas itens dentro da mira
   .ThrottleMs(180)
   .CooldownMs(1500)
   .BeepOnDetect(True)        // NeoUI.Sound.UI.Success
   .VibrateOnDetect(True)     // Hardware.Haptics.Success
   .OnBarcodes(Procedure(Const aItems : TNeoBarcodeArray)
      Begin
      // Lista completa de TODOS os códigos encontrados no frame
      End)
   .OnBarcode(Procedure(Const aItem : TNeoBarcodeItem)
      Begin
      // Item principal (respeitando CooldownMs e ROI)
      End)
   .OnBarcodeTap(Procedure(Const aItem : TNeoBarcodeItem)
      Begin
      // Disparado ao tocar diretamente sobre a caixa do código na câmera
      End)
   .OnOCR(Procedure(Const aRes : TNeoOCRResult)
      Begin
      // aRes.FullText, aRes.Blocks[], ExtractCPFs, ExtractCNPJs, ExtractPlates, ExtractMoney...
      End)
   .OnOCRBlockTap(Procedure(Const aBlock : TNeoOCRBlock)
      Begin
      // Disparado ao tocar diretamente sobre um bloco de texto OCR na tela
      End);
```

### Análise de imagem estática
```pascal
FCamera.Scanner.ScanBitmap(LBitmap);
```

---

## 2. Smart Parsers & Extratores BR (`NeoUI.Camera.Vision.Types`)

- **`TNeoBarcodeItem`**:
  - `RawValue`, `DisplayValue`, `Format` (`TNeoBarcodeFormat`), `Kind` (`TNeoBarcodeKind`), `Bounds` (`TRectF` `0..1`), `Corners` (`TArray<TPointF>` `0..1`).
  - `BoundsInRect(aViewRect)` / `CornersInRect(aViewRect)`: converte para coordenadas em pixels do controle.
  - `IsPix` / `ParsePix : TNeoPixInfo` (`PixKey`, `MerchantName`, `MerchantCity`, `Amount`, `TxId`).
  - `IsBoleto` / `ParseBoleto : TNeoBoletoInfo` (`BankCode`, `Amount`, `Barcode44`, `DigitableLine`).
  - `IsNFe`: identifica QR Codes de NF-e / NFC-e da SEFAZ.
- **`TNeoOCRResult`**:
  - `FullText`, `Blocks[]` (cada bloco contém `Text`, `Bounds`, `Corners` e `Lines[]`).
  - `ExtractCPFs`, `ExtractCNPJs`, `ExtractPlates`, `ExtractEmails`, `ExtractPhones`, `ExtractMoney`, `ExtractCEPs`.

---

## 3. Backends por Plataforma

| Plataforma | Unit | Engine | Observações |
| --- | --- | --- | --- |
| **Android** | `NeoUI.Camera.Vision.Android.pas` | **Google ML Kit** via `Jars\NeoUIVision.jar` | Inclua `NeoUIVision.jar` + dependências ML Kit Barcode/Text no projeto Android. |
| **iOS** | `NeoUI.Camera.Vision.iOS.pas` | **Apple Vision Framework** | Hook preparado para `VNDetectBarcodesRequest` + `VNRecognizeTextRequest`. |
| **Windows** | `NeoUI.Camera.Vision.Fake.pas` | **Simulador Multi-Detecção** | Gera cenas BR reais (Pix EMV, EAN-13, Boleto ITF-44, NFC-e, blocos OCR). Chame `Scanner.NextSimulatedScene` para alternar cenas. |
