<div align="center">

# NeoUI for Delphi

**High-performance, 100% Skia GPU-rendered, Fluent & Declarative UI Framework for Delphi FMX**

[![Delphi](https://img.shields.io/badge/Delphi-FMX%2011%2B%20%7C%2012%20%7C%2013-E02020?style=for-the-badge&logo=delphi&logoColor=white)](https://www.embarcadero.com/products/delphi)
[![Skia](https://img.shields.io/badge/Rendering-Skia%20GPU%20120Hz-0EA5E9?style=for-the-badge)](https://skia.org/)
[![Platforms](https://img.shields.io/badge/Platforms-Windows%20%7C%20Android%20%7C%20iOS%20%7C%20macOS-10B981?style=for-the-badge)](#platform-support)
[![Styles](https://img.shields.io/badge/Design-Material%203%20%2B%20Neumorphism-6366F1?style=for-the-badge)](#theme--neumorphism-engine)
[![License](https://img.shields.io/badge/License-Apache%202.0-F59E0B?style=for-the-badge)](LICENSE)

🇺🇸 **English** · [🇧🇷 Português (Brasil)](README.pt-BR.md)

</div>

---

**NeoUI** is a modern, lightweight UI & application framework built from scratch in Object Pascal for **Delphi FireMonkey (FMX)** on top of **Skia4Delphi**.

Instead of inheriting from heavy FMX controls, every NeoUI widget inherits directly from `TObject`, renders 100% via native Skia GPU (`ISkCanvas`), animates on a 120Hz VSync engine, and is composed through a **declarative, zero-enum Fluent Mini-DSL**.

---

## Visual Showcase

> All screenshots below are real captures rendered directly by the included Showcase Demo ([Demo/Teste.dpr](Demo/Teste.dpr)).

<table>
  <tr>
    <td align="center" width="25%">
      <img src="Images/readme/demo_charts_neu.png" alt="NeoUI Charts 2.0 in Neumorphism" width="210" /><br />
      <b>Charts 2.0 (Neumorphism)</b><br />
      <sub>KPI Strip, Sparklines, Combo Bars &amp; Lines</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_widgets_neu.png" alt="NeoUI Widgets in Neumorphism" width="210" /><br />
      <b>Widgets &amp; Live i18n</b><br />
      <sub>6 Neumorphism Palettes, SplitButton, Buttons</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_datatable.png" alt="Material 3 DataTable" width="210" /><br />
      <b>Material 3 DataTable</b><br />
      <sub>TreeGrid, Banded Headers, Sticky-Push, 60fps</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_pokedex.png" alt="DataCardList Pokédex Demo" width="210" /><br />
      <b>DataCardList (2-Col GPU)</b><br />
      <sub>ISkPicture Stamps, Radial Gradients, Async PNG</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="Images/readme/demo_wizard_neu.png" alt="StepIndicator 2.0" width="210" /><br />
      <b>StepIndicator 2.0</b><br />
      <sub>4 Variants, Grooved Connectors, Validation</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_charts_flat.png" alt="NeoUI Charts Flat" width="210" /><br />
      <b>Charts 2.0 (Flat Material 3)</b><br />
      <sub>Instant Live Switch Between Flat &amp; Neumorphism</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_widgets_flat.png" alt="NeoUI Widgets Flat" width="210" /><br />
      <b>Widgets (Flat Material 3)</b><br />
      <sub>Semantic Theme Roles &amp; Light/Dark Mode</sub>
    </td>
    <td align="center" width="25%">
      <img src="Images/readme/demo_lab.png" alt="NeoUI Lab & Hardware" width="210" /><br />
      <b>Lab, Sensors &amp; Hardware</b><br />
      <sub>Camera Vision, Maps, Audio, Haptics, Reports</sub>
    </td>
  </tr>
</table>

---

## Why NeoUI?

| Pillar | What It Means for Your App |
|---|---|
| **Ultra-Lightweight `TObject` Tree** | Widgets do not carry FMX `TControl` overhead. Creating complex screens, cards, and popups takes microseconds. |
| **100% Skia GPU Rendering** | Crisp vectors, shadows, gradients, rounded clips, and custom typography across Windows, Android, iOS, and macOS. |
| **120Hz VSync & Spring Physics** | Built-in `TNeoAnimator` with easing, spring physics, and SVG/shape morphing — zero `TFloatAnimation` bloat. |
| **Declarative Fluent Mini-DSL** | Top-down `.Children([...])` trees with zero enum parameters exposed in public fluent APIs (`.Align.Top`, `.Weight.Bold`, `.Mode.Select`, `.Role.Accent`). |
| **Total Decoupling** | No `FLabel1: TNeoText` fields required. Name a widget only when you need to mutate it later (`Widget.Text('Title').Caption('New')`). |
| **Flat + Neumorphism Engine** | Live theme switching between Material 3 Flat and 6 calibrated Neumorphism palettes (3 Light + 3 Dark), with multi-pass `PaintShadow` so adjacent shadows never overlap. |
| **Delphi IDE Productivity** | Built-in IDE Experts: 1-click **"Enable NeoUI"** on any blank FMX project, Code Insight for Icons, Colors, Widgets & Frames, plus visual "Egg" designer classes. |

---

## Quick Start

Build a complete, theme-aware, responsive screen in pure declarative Object Pascal — no manual `.Create`, no local widget variables, no enums:

```pascal
Uses
   NeoUI.FrameBase,
   NeoUI.Widget,
   NeoUI.Charts,
   NeoUI.Dialogs;

Constructor TFrameDashboard.Create;
Begin
Inherited Create;
Children([
   Widget.TitleText
      .Title.Font.Size(22).Weight.Bold.Done.Done
      .TitleCaption('Executive Summary')
      .SubtitleCaption('100% Skia GPU · Declarative Fluent API')
      .Align.Top
      .Height(56)
      .Margins(16, 12, 16, 8),

   Charts.MetricStrip('KpiStrip')
      .Card('Revenue', 128450, Procedure(aCard : TNeoMetricCard)
         Begin
         aCard.Format.Currency.Delta(+14.2).Sparkline([82, 91, 88, 105, 118, 128]);
         End)
      .Card('Conversion', 68.4, Procedure(aCard : TNeoMetricCard)
         Begin
         aCard.Format.Percent.Delta(+5.8);
         End)
      .Align.Top
      .Height(140)
      .Margins(16, 0, 16, 12),

   Widget.IconTextButton
      .Role.Accent
      .Icon.Name('Check').Size(0.55).Done
      .Caption('Run Action')
      .OnClick(Procedure
         Begin
         Dialogs.Success.Text('Everything running at 120Hz!').Show;
         End)
      .Align.Top
      .Height(48)
      .Margins(16, 0, 16, 16)
]);
End;
```

---

## Installation & Delphi IDE Integration

### 1. Install the Package
1. Clone this repository (e.g. `C:\Delphi\NeoUI`).
2. Add the **`Source`** folder (`...\NeoUI\Source`) to your **Delphi Library Path** for each target platform you plan to compile (*Tools → Options → Language → Delphi → Library* — Windows, Android, iOS, macOS).
3. Open [Install/NeoUIFMX.dpk](Install/NeoUIFMX.dpk) in Delphi RAD Studio.
4. Select the IDE design-time platform (**Windows 32-bit**, or **Windows 64-bit** if using the 64-bit RAD Studio IDE).
5. Right-click `NeoUIFMX.bpl` → **Build** → **Install**.

### 2. Enable NeoUI on Any New FMX Project (1-Click)
1. Create a standard blank **Multi-Device Application (FMX)** in Delphi.
2. In the **Project Manager**, right-click your project → **Enable NeoUI** *(enabled automatically for blank FMX projects with a single empty `TForm`; disabled on existing non-blank projects to prevent accidental edits)*.
   - Automatically enables **Skia** in the project configuration and `.dpr`.
   - Converts the main form from `TForm` to `TNeoMainForm` and reloads the Form Designer live in memory.
   - Save the project normally in the IDE when ready.
3. In the Object Inspector of `TNeoMainForm`, you can visually configure:
   - **`AppTheme`**: Light/Dark mode, Flat/Neumorphism style, and semantic color roles.
   - **`AppIcons` & `AppImages`**: global SVG icon and image registries.
   - **`MainFrame`**: the initial frame displayed on startup.
   - **`AppLanguage`**: active i18n language (`pt-BR`, `en`, `es`, `fr`, `it`, `pt-PT`).

### 3. IDE "Egg" Classes vs. Pure Code Inheritance
Once NeoUI is enabled, right-clicking the project reveals the **NeoUI** submenu to create visual **"Egg"** classes (`.pas` + `.fmx` design-time shells):

| Menu Item | Egg Class | Runtime Equivalent |
|---|---|---|
| `New Frame` | `TNeoIDEFrame` | `TNeoFrameBase` |
| `New Widget` / `New Clickable Widget` | `TNeoIDEWidget` / `TNeoIDEClickableWidget` | `TNeoWidget` / `TNeoClickableWidget` |
| `New DataCard` | `TNeoIDEDataCard` | `TNeoDataCard` |
| `New NaviBarFrame` | `TNeoIDENaviBarFrame` | `TNeoNaviBarFrame` |
| `New SplashFrame` / `New LoginFrame` | `TNeoIDESplashFrame` / `TNeoIDELoginFrame` | `TNeoSplashFrame` / `TNeoLoginFrame` |

**How Eggs work:** an Egg gives you Object Inspector configuration (frame name, theme, properties) and an `OnCreate(aFrame / aWidget / aCard)` event where you build the exact same declarative NeoUI fluent tree:

```pascal
Procedure TFrameHome.NeoIDEFrameCreate(aFrame : TNeoFrameBase);
Begin
aFrame.Children([
   Widget.TitleText
      .TitleCaption('Welcome to NeoUI')
      .SubtitleCaption('Created with TNeoIDEFrame Egg')
      .Align.Top.Height(56).Margins(16, 16, 16, 8)
]);
End;
```

> You can freely mix **IDE Eggs** and **100% pure-code classes** (`TNeoFrameBase`, `TNeoDataCard`, `TNeoWidget`) in the same project — both run on the exact same NeoUI engine.

### 4. Built-in Delphi IDE Experts & Code Insight
NeoUI ships with IDE productivity tools ([Experts/README.md](Experts/README.md)):
- **Icon Expert & Completion (`Ctrl+Space`):** visual SVG icon browser + inline autocomplete in `.Icon.Name('...')`.
- **Color Completion (`Ctrl+Space`):** live color swatches directly in the code editor.
- **Text / Typography Expert:** visual preview for font weights, sizes, and alignment.
- **Frame & Widget Code Insight:** autocomplete for registered frames (`.ClickOpen('...')`) and named widgets.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="Images/IconExpert.png" alt="NeoUI Icon Expert" width="420" /><br />
      <b>Visual Icon Expert</b>
    </td>
    <td align="center" width="50%">
      <img src="Images/IconCompletation.png" alt="NeoUI Icon Code Completion" width="420" /><br />
      <b>Inline Icon Code Insight</b>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="Images/ColorCompletation.png" alt="NeoUI Color Completion" width="420" /><br />
      <b>Live Color Code Completion</b>
    </td>
    <td align="center" width="50%">
      <img src="Images/TextExpert.png" alt="NeoUI Text Expert" width="420" /><br />
      <b>Typography &amp; Text Expert</b>
    </td>
  </tr>
</table>

---

## Complete Feature Catalog

### Theme & Neumorphism Engine
- **4 Semantic Roles:** `Main`, `Primary`, `Secondary`, `Accent` with automatic Light & Dark mode switching via `AppTheme` / `NeoTheme`.
- **Neumorphism Engine (`NeoUI.Style.Neumorphism`):** 6 calibrated palettes (`SoftGray`, `OffWhite`, `SlateBlue` for Light; `Graphite`, `Obsidian`, `MidnightBlue` for Dark), grooved recessed tracks, raised/pressed tactile depth, and multi-pass `PaintShadow` rendering.
- **Zero-Hex Styling:** widgets inherit surface, border, typography, and icon colors automatically from their assigned role.
- See [Manuais/NeoUI.Theme.md](Manuais/NeoUI.Theme.md) and [Manuais/NeoUI.Neumorphism.md](Manuais/NeoUI.Neumorphism.md).

### UI Widgets & Layouts (`NeoUI.Widget`)
- **10 Layout Engines (`Widget.Layout.*`):** `Simple`, `Scroll`, `Stack`, `Elastic`, `FlexFlow`, `UniformGrid`, `Masonry`, `AdaptiveSpanning`, `Staggered`, `Aspect`.
- **Every Widget Is a Container:** nest `.Child(...)` / `.Children([...])` directly inside any widget without extra wrapper panels.
- **Typography:** `Text`, `TitleText`, `IconTitleText`, `IconText`, `BaseText`, `Badge`.
- **Buttons & Actions:** `TextButton`, `IconButton`, `IconTextButton`, `SplitButton`, `ButtonGroup`, `ElasticButtonGroup`, `FabMenu`, `FloatingToolbar`. All clickable widgets support `.ClickOpen('Frame')` / `.ClickClose('Frame')`.
- **Inputs & Pickers:** `Edit` (native proxy + custom Skia chrome), `CheckBox` / Switch, `ComboBox`, `TrackBar`, `PillSelect`, `SpinButton`, `DatePicker`, `DateRangePicker`, `DatePickerDialog`, `WeekStrip`, `TimeSlotGrid`, `ColorSelect`, `ColorBox`, `ColorSwatchPanel`, `ColorPickerPanel`.
- **Navigation:** `NaviBar`, `NavigationBar`, `NavigationRail`, `NavigationDrawer`, `TitleBar`, `Carousel`, `StepIndicator` (4 variants: `Circles`, `Dots`, `Segmented`, `Pills`, horizontal/vertical, validation states, automatic frame transitions).
- **Progress & Feedback:** `LoadingIndicator`, `WavyProgressIndicator`, `WavyTracker`, `Wait`, `Hint`, and `Dialogs.*` (`ShowMessage`, `Confirm`, `Success`, `Warning`, `Error`, `Toast`, `PopUp` with `FreeOnHide(True)`).

### High-Performance Lists & Material 3 DataTable
- **`Widget.DataCardList` & `Widget.DataCardHorizontalList`:**
  - Template-based virtualized lists with multi-column masonry (`Columns` / `Lines`), sticky headers, swipe actions, and inertial Pull-to-Refresh (top & bottom).
  - **GPU-Native `ISkPicture` Card Stamps:** records card draw commands once per item (~2 KB vs. megabytes of bitmaps), sharing a single pre-blurred shadow buffer across all items for butter-smooth mobile scrolling.
  - Rich fields: `AddFieldText` (with `.Background`, `.Border`, `.Padding`, `.AutoWidth`, `.AutoHeight`), `AddFieldPrice`, `AddFieldIcon`, `AddFieldImage` (async scaled decode via `TNeoThreads`), `AddFieldButton`, `AddFieldValue`, `AddRatingField`, and `AddFieldGroup`.
- **`Widget.DataCardTree`:** hierarchical tree view sharing the same `DataCard` templates.
- **`Widget.DataTable`:** virtualized 2D Skia Material 3 grid with 2-level Banded Headers, Pinned Left/Right columns, 16 cell types, multi-level TreeGrid, Sticky-Push dynamic schema switching, Sticky Summary Footer, rich Hover Cards, inline editing, column customization, `.FromJson`, `.FromDataSet`, and `.ExportToPdf`. See [Manuais/NeoUI.DataTable.md](Manuais/NeoUI.DataTable.md).

### Charts 2.0 (`NeoUI.Charts`)
100% Skia GPU vector charts with automatic Light/Dark/Neumorphism adaptation, 60fps animations, interactive legends, floating Material 3 tooltips, and `.FromJson` / `.FromDataSet` binding ([Manuais/NeoUI.Charts.md](Manuais/NeoUI.Charts.md)):
- **Cartesian:** `Charts.Cartesian`, `Charts.Bars` (Vertical/Horizontal, Clustered/Stacked/Stacked100), `Charts.Line` (Straight/Smooth Fritsch-Carlson spline/Step/Dashed), `Charts.Area`, Scatter, multi-series Combo, secondary Y axis, `ReferenceLine`, and Crosshair.
- **Radial & Goals:** `Charts.Pie`, `Charts.Donut` (annular transparent center, center KPI, callouts, explode), `Charts.Gauge` (180°/270° with semantic zones & needle), `Charts.Radar` (Polygon/Circle grid).
- **Flow & KPIs:** `Charts.Funnel`, `Charts.ProcessFlow` (Funnel & Chevron), `Charts.MetricStrip` (KPI cards + trend delta + embedded sparkline), `Charts.ProgressGrid`, `Charts.DonutGrid`, `Charts.Sparkline`.

### Hardware, Sensors, Camera Vision & Maps
- **Camera & Vision (`Widget.Camera` + `Scanner`):** live camera preview with real-time multi-detection QRCode, Barcode & OCR (Android ML Kit via `NeoUIVision.jar`, iOS Vision, Windows Fake), 60fps Skia overlay, and built-in Smart Parsers (Pix EMV, Boleto, NF-e, CPF/CNPJ, Mercosur License Plate). See [Manuais/NeoUI.Camera.Vision.md](Manuais/NeoUI.Camera.Vision.md).
- **120fps Vector Sensor Widgets:** `Widget.Compass`, `Widget.Inclinometer` (Spirit Level & Artificial Horizon), `Widget.AccelerometerMeter` (2D G-Force radar), `Widget.GyroscopeMeter` (3-axis orbital rings). See [Manuais/NeoUI.Sensors.Widgets.md](Manuais/NeoUI.Sensors.Widgets.md).
- **Maps (`Widget.Map`):** interactive vector/tile map with markers, polylines, camera control, and touch events.
- **Media & Procedural Audio:** `AudioPlayer`, `VideoPlayer`, `MediaControl`, `AudioWaveform`, `VoiceNotePlayer`, plus **`NeoUI.Sound`** — a 100% Pascal procedural audio engine supporting MML, FM & PSG synthesis, stereo panning, and UI sound effects ([Manuais/NeoUI.Sound.md](Manuais/NeoUI.Sound.md)).
- **Platform Services (`NeoUI.Hardware`):** GPS/Location, Accelerometer, Gyroscope, Magnetometer, Biometrics, **Haptics** ([Manuais/NeoUI.Haptics.md](Manuais/NeoUI.Haptics.md)), **SecureStorage** (AndroidKeyStore AES-256-GCM / iOS Keychain / Windows DPAPI — [Manuais/NeoUI.SecureStorage.md](Manuais/NeoUI.SecureStorage.md)), Native Auth (Google/Apple Sign-In), Store Billing (Google Play / App Store), Bluetooth, Network/Internet monitor, TrustedTime, Power/Thermal/Display.

### Reports, PDF Viewer & Native WebView
- **Vector PDF Report Engine (`NeoUI.Report` + `Widget.ReportPreview`):** Two-Pass Skia PDF generator with 8 bands, groups/aggregators, watermark, continuous thermal roll support, `Table`, `QRCode`, `Barcode`, `Svg`, `Signature`, batch streaming, and interactive preview ([Manuais/NeoUI.Report.md](Manuais/NeoUI.Report.md)).
- **PDF Viewer (`Widget.PdfViewer`):** 60fps Skia viewer for any external PDF (File/Stream/Bytes/Base64/URL) backed by Android `PdfRenderer`, iOS/macOS `CGPDFDocument`, and Windows `pdfium.dll` ([Manuais/NeoUI.PdfViewer.md](Manuais/NeoUI.PdfViewer.md)).
- **Native WebView (`Widget.WebView`):** Edge WebView2 on Windows (with automatic Airspace Freeze-Snapshot), `android.webkit.WebView` on Android, `WKWebView` on iOS/macOS, bidirectional `window.NeoUI.postMessage` JS↔Delphi bridge, cookies, screenshot, and PDF export ([Manuais/NeoUI.WebView.md](Manuais/NeoUI.WebView.md)).

### Core Infrastructure
- **Animations & Motion (`NeoUI.Ani`, `NeoUI.Morph`):** `TNeoAnimator` VSync engine, Spring physics, and shape morphing.
- **Concurrency (`NeoUI.Threads`):** pre-warmed named thread pool (`TNeoThreads`) for background tasks & image decoding.
- **Image Registry (`NeoUI.CoreImage`):** async HTTP/local/Base64 image cache (`NeoImages`) with background raster decoding and scaled downsampling.
- **Live i18n (`NeoUI.I18n`):** O(1) live language hot-reload (`pt-BR`, `pt-PT`, `en`, `es`, `fr`, `it`), 5-level fallback, JSON loading, and built-in translations ([Manuais/NeoUI.I18n.md](Manuais/NeoUI.I18n.md)).
- **Event Routing (`NeoUI.PubSub`):** decoupled `TNeoMessageBus` (`SubscribeMessage` / `PublishMessage` / `SendMessage`).
- **Utilities:** `Timer.Create` (`NeoUI.Timer`), `ISLog` (`NeoUI.Logs` — file/console/HTTP), `Widget.Svg` (animated SVG DOM), `Widget.QRCode` / `SmartQRCode`.

---

## Documentation & Manuals

Detailed documentation for every major subsystem lives in [Manuais/](Manuais/):

| Manual | Topic |
|---|---|
| [NeoUI.Theme.md](Manuais/NeoUI.Theme.md) | Theme system, semantic roles, Light & Dark mode |
| [NeoUI.Neumorphism.md](Manuais/NeoUI.Neumorphism.md) | Neumorphism engine, 6 palettes, shadows & tactile depth |
| [NeoUI.Charts.md](Manuais/NeoUI.Charts.md) | Charts 2.0 factory, all chart types & DataBind |
| [NeoUI.DataTable.md](Manuais/NeoUI.DataTable.md) | Material 3 DataTable, TreeGrid, Banded Headers & PDF export |
| [NeoUI.StepIndicator.md](Manuais/NeoUI.StepIndicator.md) | Stepper / Wizard / Timeline & frame transitions |
| [NeoUI.TitleBar.md](Manuais/NeoUI.TitleBar.md) | TitleBar & Android/Windows Back navigation |
| [NeoUI.Sensors.Widgets.md](Manuais/NeoUI.Sensors.Widgets.md) | 120fps Compass, Inclinometer, Accelerometer & Gyroscope widgets |
| [NeoUI.Camera.Vision.md](Manuais/NeoUI.Camera.Vision.md) | Camera, QRCode, Barcode, OCR & Smart Parsers |
| [NeoUI.Report.md](Manuais/NeoUI.Report.md) | Skia PDF Report Engine, Thermal Rolls & Preview |
| [NeoUI.PdfViewer.md](Manuais/NeoUI.PdfViewer.md) | Cross-platform 60fps PDF Viewer |
| [NeoUI.WebView.md](Manuais/NeoUI.WebView.md) | Native WebView & JS↔Delphi Bridge |
| [NeoUI.Sound.md](Manuais/NeoUI.Sound.md) | Procedural MML / FM / PSG Audio Engine |
| [NeoUI.Haptics.md](Manuais/NeoUI.Haptics.md) | Tactile Feedback & Haptics |
| [NeoUI.SecureStorage.md](Manuais/NeoUI.SecureStorage.md) | Native Encrypted Storage (KeyStore / Keychain / DPAPI) |
| [NeoUI.I18n.md](Manuais/NeoUI.I18n.md) | Multi-language & Live Hot-Reload i18n |
| [Experts/README.md](Experts/README.md) | Delphi IDE Experts, Enable NeoUI & Code Insight |

---

## AI Agent Skills (`Skills/neoui/`)

NeoUI ships with an official **AI Agent Skill** in [Skills/neoui/SKILL.md](Skills/neoui/SKILL.md) (plus 32 topic reference guides in [Skills/neoui/references/](Skills/neoui/references/)).

Point your AI coding assistant (**Antigravity**, **Cursor**, **Claude Code**, **Codex**, or **GitHub Copilot**) to `Skills/neoui/` so it immediately knows:
- The complete `Widget.*`, `Charts.*`, `Dialogs.*`, `Hardware.*`, `Report.*`, and `Sound.*` catalogs;
- NeoUI's zero-enum Fluent Mini-DSL and declarative `.Children([...])` patterns;
- IDE Eggs (`TNeoIDEFrame`, `TNeoIDEDataCard`, etc.), PubSub routing, and anti-patterns to avoid.

---

## Showcase Demo App

Open [Demo/Teste.dpr](Demo/Teste.dpr) in Delphi RAD Studio to explore NeoUI live on Windows or Android:
- **Charts Tab:** KPI Strip, Combo Bar+Line, Donut/Pie morphing, Gauge, Radar, Funnel, ProgressGrid & DonutGrid (with live Flat ↔ Neumorphism toggle).
- **DataTable Tab:** Material 3 TreeGrid, Banded Headers, search filter, density slider, and +1,000 rows stress test.
- **Widgets Tab:** Live i18n switcher, 6 Neumorphism palettes, Buttons, SplitButton, ElasticButtonGroup, Inputs, WeekStrip + Calendar, and Color Pickers.
- **Wizard Tab:** StepIndicator 2.0 with all 4 variants, horizontal/vertical orientation, and live step validation.
- **Lab Tab:** Pokédex 2-column `DataCardList` (consuming PokéAPI with async PNGs & detail popup), Camera, Map, Sensors, Audio, and Reports.

---

## Platform Support & Requirements

- **Delphi:** RAD Studio 11 Alexandria, 12 Athens, or 13 Florence (FMX).
- **Skia:** Built-in Skia4Delphi enabled (`GlobalUseSkia := True`).
- **Platforms:**
  - **Windows** (32-bit / 64-bit)
  - **Android** (32-bit / 64-bit — precompiled helper JARs included in [Jars/](Jars/) and Java sources in [Java/](Java/))
  - **iOS** (64-bit)
  - **macOS** (ARM64 / x64)

---

## License

NeoUI is licensed under the **Apache License 2.0** — free for personal, open-source, and commercial/enterprise applications. See [LICENSE](LICENSE) for full terms.

---

<div align="center">
Made with passion in Object Pascal &amp; Skia · <b>NeoUI Framework</b>
</div>
