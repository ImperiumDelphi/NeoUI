# NeoUI Camera Vision (QRCode, Barcode & OCR)

Units: `NeoUI.Camera.Vision.pas`, `NeoUI.Camera.Vision.Types.pas`, `NeoUI.Camera.Vision.Fake.pas`, `NeoUI.Camera.Vision.Android.pas`, `NeoUI.Camera.Vision.iOS.pas`.
Enums in `NeoUI.Interfaces.pas`: `TNeoVisionMode`, `TNeoBarcodeFormat`, `TNeoBarcodeKind`, `TNeoVisionOverlayStyle`.

## Fluent API on `TNeoCamera.Scanner`
- `.Mode.Off` | `.QRCode` | `.Barcode` | `.BarcodeAndQR` | `.OCR` | `.All`
- `.Overlay.None` | `.Reticle` | `.ReticleLaser` | `.BoxesOnly`
- `.HighlightDetected(True)` — draws polygons/boxes + badges over all detected barcodes and OCR blocks on Skia overlay.
- `.RestrictToROI(True/False)`, `.ROIRect(RectF(...))`, `.ThrottleMs(180)`, `.CooldownMs(1500)`
- `.BeepOnDetect(True)` (`Sound.UI.Success`), `.VibrateOnDetect(True)` (`Hardware.Haptics.Success`)
- Callbacks (all pass `Const` parameter):
  - `.OnBarcodes(Procedure(Const aItems : TNeoBarcodeArray) ...)` — full list of all detected items with normalized `0..1` `Bounds`, `Corners`, `Format`, `Kind`, `RawValue`.
  - `.OnBarcode(Procedure(Const aItem : TNeoBarcodeItem) ...)` — primary item with cooldown anti-duplicate.
  - `.OnBarcodeTap(Procedure(Const aItem : TNeoBarcodeItem) ...)` — tap directly on a detected barcode box.
  - `.OnOCR(Procedure(Const aRes : TNeoOCRResult) ...)` — `FullText`, `Blocks[]` (`Bounds`/`Lines[]`), plus `ExtractCPFs`, `ExtractCNPJs`, `ExtractPlates`, `ExtractEmails`, `ExtractPhones`, `ExtractMoney`, `ExtractCEPs`.
  - `.OnOCRBlockTap(Procedure(Const aBlock : TNeoOCRBlock) ...)` — tap directly on an OCR text block.
- Static image scan: `FCamera.Scanner.ScanBitmap(aBitmap)`.
- Windows test scenes: `FCamera.Scanner.NextSimulatedScene`.
- Smart BR parsers on `TNeoBarcodeItem`: `IsPix`/`ParsePix`, `IsBoleto`/`ParseBoleto`, `IsNFe`.
- Android bridge: `Jars\NeoUIVision.jar` (`Java\NeoUIVisionBridge.java`) invokes Google ML Kit Barcode Scanning & Text Recognition v2.
