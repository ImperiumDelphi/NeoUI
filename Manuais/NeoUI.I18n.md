# NeoUI.I18n — Suporte a Múltiplas Linguagens (i18n)

O sistema de internacionalização (`NeoUI.I18n`) do framework **NeoUI** oferece tradução fluente, resolução automática em **5 níveis de fallback**, **hot-reload ao vivo no próximo frame** com custo `O(1)`, carregamento de dicionários **JSON** e **6 idiomas embutidos** prontos para diálogos e componentes padrão.

---

## 1. Constantes de Idioma e Região (`NeoUI.Interfaces`)

Todas as constantes usam o record fortemente tipado `TNeoLang` (padrão BCP-47):

| Tipo | Constantes |
|---|---|
| **Idioma genérico (sem região)** | `pt_`, `en_`, `es_`, `fr_`, `it_`, `de_`, `ja_`, `zh_` |
| **Português** | `pt_br`, `pt_pt` |
| **Inglês** | `en_us`, `en_gb`, `en_ca`, `en_au` |
| **Espanhol** | `es_es`, `es_mx`, `es_ar`, `es_co` |
| **Francês** | `fr_fr`, `fr_ca` |
| **Italiano / Alemão** | `it_it`, `de_de` |
| **Customizado** | `NeoLangCustom('nl-NL')` |

Helper de par idioma/texto para arrays inline:
```pascal
Function L(Const aLang : TNeoLang; Const aText : String) : TNeoLangText;
```

---

## 2. Configuração Global (`NeoLang` e `TNeoMainForm.AppLanguage`)

### Via código (`NeoUI.I18n`)
```pascal
Uses NeoUI.Interfaces, NeoUI.I18n;

// Definir idioma padrão do App (hot-reload imediato em todos os widgets!)
NeoLang.SetLanguage(pt_br);
NeoLang.SetLanguage(pt_pt);
NeoLang.SetLanguage('en-US');

// Definir idioma de fallback global (padrão: en_)
NeoLang.SetFallback(en_);

// Detectar automaticamente o idioma do dispositivo (Windows / Android / iOS)
NeoLang.UseDeviceLanguage;
```

### Via Object Inspector (`TNeoMainForm.AppLanguage`)
- `AppLanguage.DefaultCode`: ex. `'pt-BR'`, `'en-US'`, `'pt-PT'`
- `AppLanguage.FallbackCode`: ex. `'en'`
- `AppLanguage.UseDeviceLanguage`: `True` para usar o locale do SO na inicialização

---

## 3. Regra de Resolução (5 Níveis de Fallback)

Ao renderizar qualquer texto localizado, o NeoUI busca na seguinte ordem:

1. **Idioma + Região exatos** (ex.: `pt_pt` → `"Bicha"`)
2. **Idioma genérico** (ex.: `pt_`)
3. **Outro regional do mesmo idioma** (ex.: se o app está em `pt_pt` e só existe `pt_br = "Fila"`, usa `"Fila"` automaticamente!)
4. **Idioma de Fallback global** (`NeoLang.Fallback`, padrão `en_`)
5. **String neutra** (definida sem idioma) ou primeira tradução disponível

---

## 4. API Fluente nos Widgets (3 Formatos)

Todos os widgets com texto suportam 3 formas equivalentes e interoperáveis:

### 4.1 String fixa (neutra — 100% compatível com código existente)
```pascal
Widget.Text.Caption('NeoUI 2.0');
```

### 4.2 Chamadas fluentes encadeadas por idioma
```pascal
Widget.Text
   .Caption(pt_br, 'Fila de Atendimento')
   .Caption(pt_pt, 'Bicha de Atendimento')
   .Caption(en_,   'Service Queue')
   .Caption(es_,   'Cola de Atención');
```

### 4.3 Array inline com `L(...)`
```pascal
Widget.TextButton
   .Caption([
      L(pt_br, 'Confirmar'),
      L(en_,   'Confirm'),
      L(es_,   'Confirmar'),
      L(fr_,   'Confirmer'),
      L(it_,   'Conferma')])
   .Role.Accent;
```

### Widgets com Overloads Nativos
- `TNeoTextDefinitions` / `TNeoTextDefBuilder<T>`: `.Text(...)`
- `TNeoText`, `TNeoIconText`, `TNeoBadge`: `.Caption(...)`
- `TNeoTitleText`, `TNeoIconTitleText`: `.TitleCaption(...)`, `.SubtitleCaption(...)`, `.Description(...)`, `.MessageText(...)`
- `TNeoTextButton`, `TNeoIconTextButton`, `TNeoButtonGroupBtnBuilder`, `TNeoElasticButtonGroupBtnBuilder`: `.Caption(...)`, `.Text(...)`
- `TNeoEdit` / `TNeoEditTextBuilder`: `.TextPrompt(...)`, `.TextHint(...)`, `.Decoration.Prompt/Hint/Help/Error.Caption(...)`
- `TNeoCheckBox`: `.Text(...)`
- `TNeoComboBox`: `.Placeholder(...)`
- `TNeoTitleBarTitleBuilder`: `.Title.Caption(...)`
- `TNeoSplitButton` / `TNeoSplitButtonActionBuilder`: `.MainText(...)`, `.AddAction.Caption(...)`
- `TNeoNaviBar` / `TNeoNaviBarFrame`: `.Text.Value(...)`
- `TNeoChartBase` / `TNeoGaugeChart`: `.Title(...)`, `.Subtitle(...)`, `.Caption(...)`
- `Dialogs.ShowMessage` / `Confirm` / `Warning` / `Success` / `Error`: `.Title(...)`, `.Text(...)`, `.TextButton(...)`, `.OkButton(...)`, `.CancelButton(...)`
- `TNeoDialogMessageButtonBuilder`: `.Caption(...)`

---

## 5. Traduções Embutidas (6 Idiomas)

Já incluídas em `NeoUI.I18n` para **`pt_br`**, **`pt_pt`**, **`en_`**, **`es_`**, **`fr_`** e **`it_`**:
- **Diálogos** (`dlg.ok`, `dlg.cancel`, `dlg.yes`, `dlg.no`, `dlg.confirm`, `dlg.warning`, `dlg.success`, `dlg.error`, `dlg.info`, `dlg.close`)
- **Saída do App (`TNeoMainForm`)** (`app.exit.title`, `app.exit.confirm`, `app.exit.confirm_btn`, `app.exit.doubletap`)
- **WeekStrip** (`dow.1`..`dow.7`: `Dom..Sáb` / `Sun..Sat` / `Lun..Dom` / `Dim..Sam` / `Dom..Sab`)
- **DataTable** (`datatable.columns`, `datatable.apply`)

---

## 6. Dicionário Global e Carregamento via JSON

```pascal
// Registro em código
NeoLang.Register('checkout.pay', [
   L(pt_br, 'Pagar agora'),
   L(en_,   'Pay now'),
   L(es_,   'Pagar ahora')]);

// Uso em qualquer lugar
LTexto := NeoLang.T('checkout.pay');

// Carregamento via JSON — Formato 1 (agrupado por idioma)
NeoLang.LoadFromJson('{"pt-BR":{"order.title":"Pedido"},"en":{"order.title":"Order"}}');

// Carregamento via JSON — Formato 2 (agrupado por chave)
NeoLang.LoadFromJson('{"btn.pay":{"pt-BR":"Pagar","pt-PT":"Liquidar","en":"Pay"}}');

// Carregamento direto de arquivo
NeoLang.LoadFromJsonFile('assets/i18n/strings.json');
```

---

## 7. Performance & Hot-Reload

- Ao chamar `NeoLang.SetLanguage(...)` ou `NeoLang.LoadFromJson(...)`, `NeoLang.Version` é incrementado e o evento `'LANGUAGE_CHANGED'` é publicado no `TNeoMessageBus`.
- `TNeoMainForm` escuta `'LANGUAGE_CHANGED'` e invalida a cena automaticamente.
- No próximo frame de renderização, `TNeoTextDefinitions.ConsumeLanguageChange` faz apenas **1 comparação de inteiro (`FBuiltLangVer <> NeoLang.Version`)** — custo **O(1)** e zero overhead quando o idioma não muda.
