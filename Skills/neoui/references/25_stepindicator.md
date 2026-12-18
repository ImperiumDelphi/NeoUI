# StepIndicator (Stepper / Wizard / Timeline)

O `Widget.StepIndicator` (`TNeoStepIndicator`, unit `NeoUI.StepIndicator`) renderiza fluxos multi-etapas em Skia nativo com suporte a Light/Dark automático, animações Trim Path no check/conector e **troca automática de Frames com transição direcional** (semelhante à `NaviBar`).

> Fonte de verdade: `NeoUI.StepIndicator.pas` e `Manuais\NeoUI.StepIndicator.md`.

## Mini-DSLs
- `.Variant`: `.Circles` (padrão) | `.Dots` | `.Segmented` | `.Pills`
- `.Orientation`: `.Horizontal` (padrão) | `.Vertical`
- `.Connector`: `.Solid` (padrão) | `.Dashed`
- `.LabelPos`: `.Bottom` (padrão) | `.Right` | `.None`
- `.Navigation`: `.Free` (padrão) | `.CompletedOnly` | `.Disabled`

## Integração Automática com Frames
Vincule o frame na etapa via mini-DSL `.Step.Title(...).Subtitle(...).Icon(...).Frame('NomeDoFrame').Done` (com `Ctrl+Espaço` na IDE em `.Icon('` e `.Frame('`) ou `.StepFrame(aIdx, aFrameName)`:
- **Horizontal:** avançar → `SlideFromRight` · voltar → `SlideFromLeft` (`FollowIncoming`).
- **Vertical:** avançar → `SlideFromBottom` (sobe) · voltar → `SlideFromTop` (desce) (`FollowIncoming`).

## Fluxo e Estados
- `.Next`, `.Previous`, `.CurrentIndex(idx)`, `.CompleteAll`, `.Reset`, `.ClearSteps`
- `.StepError(idx, msg)`, `.StepWarning(idx, msg)`, `.StepDisabled(idx, bool)`, `.StepOptional(idx, bool)`, `.StepProgress(idx, 0..1)`, `.StepClearStatus(idx)`
- `.OnBeforeChange(Function(Const aFrom, aTo : Integer) : Boolean)`, `.OnChange(TProc<Integer>)`, `.OnSelect(Procedure(Const aIdx : Integer; Const aFrame : String))`

## Exemplo
```pascal
Widget.StepIndicator('Wizard')
   .Variant.Circles.Orientation.Vertical.Navigation.CompletedOnly
   .Step.Title('Dados')    .Subtitle('Pessoais')  .Icon('User')      .Frame('FrameDados')    .Done
   .Step.Title('Endereço') .Subtitle('Entrega')   .Icon('MapPin')    .Frame('FrameEndereco') .Done
   .Step.Title('Pagamento').Subtitle('Pix/Cartão').Icon('CreditCard').Frame('FramePagamento').Done
   .Height(210);
```


## Back Navigation (`.BackBehavior`)
`TNeoStepIndicator` implements `INeoBackHandler` (default: `StepPrevious`):
- `.BackBehavior.StepPrevious` — calls `Previous` step-by-step down to `0`, then pops frame.
- `.BackBehavior.BackToFirst` — jumps back to index `0`, then pops frame.
- `.BackBehavior.PopFrame` — ignores steps and pops frame immediately.
