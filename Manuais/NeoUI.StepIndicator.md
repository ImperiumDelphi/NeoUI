# NeoUI.StepIndicator — Stepper / Indicador de Etapas 2.0 (Material 3)

O **`TNeoStepIndicator`** (`Widget.StepIndicator`) é um componente vetorial Skia nativo para fluxos multi-etapas (wizards, checkouts, onboarding, cadastros e timelines de rastreamento), totalmente integrado ao **`NeoTheme`** (Light & Dark), ao **`TNeoIconRegistry`** e ao **`TNeoFrameManager`** com transições direcionais automáticas.

---

## 1. Mini-DSLs Fluentes

| Mini-DSL | Opções | Padrão |
|---|---|---|
| `.Variant` | `.Circles`, `.Dots`, `.Segmented`, `.Pills` | `.Circles` |
| `.Orientation` | `.Horizontal`, `.Vertical` | `.Horizontal` |
| `.Connector` | `.Solid`, `.Dashed` | `.Solid` |
| `.LabelPos` | `.Bottom`, `.Right`, `.None` | `.Bottom` |
| `.Navigation` | `.Free`, `.CompletedOnly`, `.Disabled` | `.Free` |

---

## 2. Integração com Frames (Igual à `NaviBar`, com Transição Direcional)

Cada etapa pode ser vinculada a um frame via `.Step.Title(...).Frame('NomeDoFrame').Done` ou por `.StepFrame(aIndex, aFrameName)`. Com `.AutoSwitchFrames(True)` (padrão), ao mudar de passo o `TNeoStepIndicator` aplica automaticamente a transição direcional com `FollowIncoming`:

- **Em `Orientation.Horizontal`:**
  - Avançar (`aTo > aFrom`): novo frame entra pela direita (`SlideFromRight`) e o anterior sai pela esquerda.
  - Voltar (`aTo < aFrom`): novo frame entra pela esquerda (`SlideFromLeft`) e o anterior sai pela direita.
- **Em `Orientation.Vertical`:**
  - Avançar (`aTo > aFrom`): novo frame sobe de baixo para cima (`SlideFromBottom`) e o anterior sai pelo topo.
  - Voltar (`aTo < aFrom`): novo frame desce de cima para baixo (`SlideFromTop`) e o anterior sai por baixo.

---

## 3. Controle de Fluxo e Estados por Etapa

- **Construção (Mini-DSL `.Step`):** `.Step.Title(aTitle).Subtitle(aSubtitle).Icon(aIconName).Frame(aFrameName).Optional.Disabled.Done` *(com suporte a `Ctrl+Espaço` na IDE em `.Icon('` e `.Frame('`)*, `.AddStep(aText)`, `.ClearSteps`
- **Navegação:** `.CurrentIndex(aIdx)`, `.Next`, `.Previous`, `.CompleteAll`, `.Reset`
- **Estados semânticos:** `.StepError(aIdx, aMsg)`, `.StepWarning(aIdx, aMsg)`, `.StepDisabled(aIdx, aBool)`, `.StepOptional(aIdx, aBool)`, `.StepProgress(aIdx, 0..1)`, `.StepClearStatus(aIdx)`
- **Eventos:**
  - `.OnBeforeChange(Function(Const aFrom, aTo : Integer) : Boolean)` — validação antes de trocar de etapa
  - `.OnChange(Procedure(aIndex : Integer))`
  - `.OnSelect(Procedure(Const aIndex : Integer; Const aFrameName : String))`

---

## 4. Exemplos

### Wizard Horizontal com Frames e Validação
```pascal
Widget.StepIndicator('WizardCadastro')
   .Variant.Circles
   .Orientation.Horizontal
   .Navigation.CompletedOnly
   .Step.Title('Dados')    .Subtitle('Pessoais')  .Icon('User')      .Frame('FrameDados')    .Done
   .Step.Title('Endereço') .Subtitle('Entrega')   .Icon('MapPin')    .Frame('FrameEndereco') .Done
   .Step.Title('Pagamento').Subtitle('Pix/Cartão').Icon('CreditCard').Frame('FramePagamento').Done
   .Step.Title('Revisão')  .Subtitle('Confirmar') .Icon('Check')     .Frame('FrameRevisao')  .Done
   .OnBeforeChange(Function(Const aFrom, aTo : Integer) : Boolean
      Begin
      Result := ValidarEtapa(aFrom);
      End)
   .Height(86)
   .Align.Top
```

### Timeline Vertical (Rastreamento de OS / Pedido)
```pascal
Widget.StepIndicator('StatusOS')
   .Variant.Circles
   .Orientation.Vertical
   .Navigation.Disabled
   .Step.Title('Solicitação recebida').Subtitle('Hoje, 09:15')   .Done
   .Step.Title('Orçamento aprovado')  .Subtitle('Hoje, 09:42')   .Done
   .Step.Title('Técnico em rota')     .Subtitle('Previsão 14:00').Done
   .Step.Title('Serviço concluído')   .Subtitle('Aguardando')    .Done
   .CurrentIndex(2)
   .Height(240)
```


## Navegação Voltar (`.BackBehavior`)

`TNeoStepIndicator` implementa `INeoBackHandler` e se integra automaticamente ao botão Voltar da `TNeoTitleBar`, `vkHardwareBack` (Android) e `ESC` (Windows):

- `.BackBehavior.StepPrevious` *(default)* — volta passo a passo (`Previous`) até o índice `0`; quando já está no `0`, libera o Voltar para desempilhar o frame.
- `.BackBehavior.BackToFirst` — volta direto para o índice `0`; já no `0`, libera para desempilhar.
- `.BackBehavior.PopFrame` — ignora os passos e desempilha o frame imediatamente.
