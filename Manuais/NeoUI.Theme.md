# NeoUI.Theme — Sistema de Temas Soberano

O módulo `NeoUI.Theme` centraliza a identidade visual dos aplicativos NeoUI através do singleton `TNeoThemeManager.Instance` (atalho `NeoTheme`) e da propriedade publicada `AppTheme` no `TNeoMainForm`.

---

## 1. Filosofia: Tema 100% Soberano

1. **Identidade Visual Pronta de Fábrica**: ao criar um `TNeoMainForm` (ou `TNeoThemeData.Create`), todos os 4 papéis semânticos (`RoleMain`, `RolePrimary`, `RoleSecondary`, `RoleAccent`) já nascem populados com a paleta oficial do NeoUI em **Light** (`Slate & Deep Navy`) e **Dark** (`Deep Slate & Blue`).
2. **Sem Fallbacks Ocultos (`Null` = Transparente)**: se o desenvolvedor definir qualquer cor como `TAlphaColors.Null` (`Background.Color`, `BorderColor`, `Text.Color`, `Icon.Fill`, etc.), o widget renderiza literalmente transparente/sem pintura naquele canal. O framework nunca "inventa" uma cor diferente da configurada no `AppTheme`.
3. **Estados Fiéis ao Tema**: transições de estado em botões (`Normal`, `Hover`, `Pressed`, `Focused`, `Disabled`) e campos de texto (`Unfocused`, `Focused`, `Warning`, `Error`, `Disabled`) aplicam exatamente o que está definido no papel correspondente do `AppTheme`.

---

## 2. Paleta Oficial Default

### Light Mode (`ColorsLight` — Slate & Deep Navy)

| Papel | Superfície / Fundo | Borda | Texto Principal | Botão Normal / Hover / Pressed |
|---|---|---|---|---|
| `RoleMain` | `#F8FAFC` | `#E2E8F0` | `#0F172A` | `#FFFFFF` / `#F1F5F9` / `#E2E8F0` |
| `RolePrimary` | `#FFFFFF` | `#E2E8F0` | `#0F172A` | `#F1F5F9` / `#E2E8F0` / `#CBD5E1` |
| `RoleSecondary` | `#F1F5F9` | `#CBD5E1` | `#334155` | `#E2E8F0` / `#CBD5E1` / `#94A3B8` |
| `RoleAccent` | `#1E3A5F` | `#1E3A5F` | `#FFFFFF` | `#1E3A5F` / `#162D4C` / `#0F2038` |

### Dark Mode (`ColorsDark` — Deep Slate & Blue)

| Papel | Superfície / Fundo | Borda | Texto Principal | Botão Normal / Hover / Pressed |
|---|---|---|---|---|
| `RoleMain` | `#0B1120` | `#1E293B` | `#F8FAFC` | `#1E293B` / `#334155` / `#0F172A` |
| `RolePrimary` | `#111827` | `#1F2937` | `#F8FAFC` | `#1E293B` / `#334155` / `#475569` |
| `RoleSecondary` | `#1E293B` | `#334155` | `#CBD5E1` | `#334155` / `#475569` / `#1E293B` |
| `RoleAccent` | `#3B82F6` | `#3B82F6` | `#FFFFFF` | `#3B82F6` / `#2563EB` / `#1D4ED8` |

---

## 3. API Principal

```pascal
Uses
   NeoUI.Theme;

// Alternar Light / Dark em tempo de execução (dispara THEME_CHANGED)
NeoTheme.ToggleMode;

// Restaurar a paleta oficial default em tempo de execução
MainForm.AppTheme.Data.ResetToDefaults;

// Leitura de definições do papel ativo
Var
   LAccentBg : TAlphaColor;
Begin
LAccentBg := NeoTheme.Role(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
End;
```

---

## 4. Uso Fluente nos Widgets

```pascal
// Botão CTA usando Role.Accent (Deep Navy no Light, Blue no Dark)
Widget.IconTextButton
   .Icon.Name('Add').Size(0.50).Done
   .Caption('Novo Registro')
   .Role.Accent
   .OnClick(OnAddClick)
   .Align.Right
   .Width(140);

// Card principal usando Role.Primary (padrão) e painel de apoio Role.Secondary
Widget.Rectangle
   .Role.Primary
   .Child(
      Widget.Rectangle
         .Role.Secondary
         .Align.Top
         .Height(48));

// Ignorar tema ou travar canais individuais
Widget.Text
   .Caption('Fixo')
   .Text.Font.Color($FFDC2626).Done.Done // trava apenas a cor do texto
   .Theme.Ignore.Done;                   // ignora o tema por completo
```

---

## 5. Estrutura de `AppTheme.Data` no Object Inspector

- `AppTheme.Style`: `tsFlat` (padrão), `tsNeumorphism`, `tsClaymorphism`
- `AppTheme.Mode`: `tmLight` (padrão), `tmDark`
- `AppTheme.Data.ColorsLight` / `AppTheme.Data.ColorsDark`:
  - `RoleMain`, `RolePrimary`, `RoleSecondary`, `RoleAccent`
    - `Panels` (`Main`, `Primary`, `Secondary`, `Accent`)
    - `Buttons` (`Normal`, `Hover`, `Pressed`, `Focused`, `Disabled`)
    - `Typography` (`FontFamily`, `Title`, `Subtitle`, `Body`, `Caption`, `BgTransparent`, `BgFilled`, `BgOutlined`, `BgAccent`)
    - `Edits` (`Unfocused`, `Focused`, `Warning`, `Error`, `Disabled`, `Font`, `Radius`)
    - `Bars` (`TrackBar`, `Progress`, `PillSelect`, `Toggle`)
    - `Icons` (`Standard`, `Button`, `Text`, `Bar`)
    - `Badges` (`Color`, `TextColor`, `BorderColor`, `Thickness`, `Size`, `FontSize`)
    - `Waits` (`PrimaryColor`, `SecondaryColor`, `OverlayColor`, `Thickness`)
    - `TitleBar` (`Background`, `Buttons`, `Title`, `Badges`)
    - `NaviBar` (`Background`, `BarHeight`, `Margins`, `IndexSettings`, `Items`, `SelectedItem`)
  - `Divider`, `Overlay`, `ColorList` (`Color00`..`Color15`)
