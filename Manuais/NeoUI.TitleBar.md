# NeoUI.TitleBar & Navegação Voltar (Back)

Documentação oficial do sistema unificado de navegação **Voltar (Back)** do NeoUI, integrando `TNeoTitleBar`, `TNeoMainForm`, `TNeoFrameManager`, `TNeoFrameBase`, `TNeoNaviBarFrame` e `TNeoStepIndicator`.

---

## 1. Cadeia de Prioridade do Voltar

Sempre que o Voltar é acionado — pelo botão na `TNeoTitleBar`, pelo botão físico **Back no Android** (`vkHardwareBack`), pela tecla **ESC no Windows** (`vkEscape`) ou pela mensagem `'App:Back'` — o `TNeoMainForm.HandleAppBack` executa esta ordem determinística:

1. **PopUp / Dialog aberto no topo** (`INeoDialogFrame`): se `AppTitle.Back.CancelWait = True`, fecha o diálogo/popup e encerra.
2. **Interceptação pelo Frame ativo** (`INeoBackHandler`):
   - `TNeoFrameBase.OnBack(TFunc<Boolean>)` (se retornar `True`, consome o evento);
   - Componentes filhos visíveis que implementam `INeoBackHandler` (ex.: `TNeoStepIndicator`);
   - `TNeoNaviBarFrame` (primeiro delega ao frame da aba ativa; depois aplica seu próprio `.BackBehavior`).
3. **Desempilhar Frame** (`TNeoFrameManager.PopFrame`): se o frame ativo **não** for o `MainFrame` (raiz), desempilha com sua animação reversa.
4. **Proteção do `MainFrame` (Raiz)**: o `MainFrame` (`AppFrames.Main`) **nunca** é desempilhado. Quando o usuário aciona Voltar na raiz, o `TNeoMainForm` executa `AppTitle.Back.ExitMode`.

---

## 2. Configuração na `AppTitle.Back` (`TNeoMainForm`)

Disponível tanto no **Object Inspector** quanto via código em `TNeoMainForm.DoCreate`:

| Propriedade | Tipo | Default | Descrição |
| --- | --- | --- | --- |
| `Visible` | `Boolean` | `True` | Exibe/oculta o botão Voltar na TitleBar. |
| `Enabled` | `Boolean` | `True` | Habilita/desabilita o clique no botão Voltar. |
| `IconName` | `String` | `'Prev'` | Ícone do botão Voltar no `TNeoIconRegistry`. |
| `HandleAndroidBack` | `Boolean` | `True` | Liga o botão físico Back do Android (`vkHardwareBack`) ao `HandleAppBack`. |
| `HandleWindowsEsc` | `Boolean` | `True` | Liga a tecla `ESC` no Windows (`vkEscape`) ao `HandleAppBack`. |
| `AutoHideOnRoot` | `Boolean` | `True` | Oculta automaticamente o ícone Voltar quando está no `MainFrame` sem histórico interno; reexibe ao empilhar um frame ou avançar de passo/aba. |
| `CancelWait` | `Boolean` | `True` | Permite fechar PopUps/Dialogs abertos ao acionar Voltar. |
| `ExitMode` | `TNeoBackExitMode` | `beNone` | Ação ao acionar Voltar no `MainFrame`: `beNone`, `beImmediate`, `beDoubleTap`, `beConfirm`. |
| `ExitConfirmMessage` | `String` | `'Deseja sair do aplicativo?'` | Texto exibido quando `ExitMode = beConfirm`. |
| `ExitDoubleTapMessage` | `String` | `'Pressione voltar novamente para sair'` | Toast exibido no primeiro toque quando `ExitMode = beDoubleTap` (janela de 2s). |

### Exemplo no `TNeoMainForm.DoCreate`
```pascal
AppTitle.Back.HandleAndroidBack := True;
AppTitle.Back.HandleWindowsEsc  := True;
AppTitle.Back.AutoHideOnRoot    := True;
AppTitle.Back.ExitMode          := TNeoBackExitMode.beConfirm;
```

### Exemplo via API Fluente (`TitleBar.Edit`)
```pascal
TitleBar
   .Back
      .Visible(True)
      .AutoHideOnRoot(True)
      .HandleAndroidBack(True)
      .HandleWindowsEsc(True)
      .ExitMode.DoubleTap
      .Done
   .Done;
```

---

## 3. Configuração Individual em `TNeoNaviBarFrame` e `TNeoStepIndicator`

Cada instância de `TNeoNaviBarFrame` ou `TNeoStepIndicator` define seu próprio comportamento via mini-DSL `.BackBehavior`:

- `.BackBehavior.PopFrame` — ignora abas/passos internos e desempilha o frame direto (default em `TNeoNaviBarFrame`).
- `.BackBehavior.StepPrevious` — volta passo a passo (`index - 1`) até o índice `0`; já no `0`, desempilha (default em `TNeoStepIndicator`).
- `.BackBehavior.BackToFirst` — volta direto para o índice inicial (`StartIndex` ou `0`); já nele, desempilha.

```pascal
{ NaviBar principal: volta para a aba inicial antes de acionar ExitMode }
BeginConfig
   .Bottom
   .StartIndex(0)
   .BackBehavior.BackToFirst
   .NaviBar
      ...
   .Done;

{ StepIndicator dentro de um Wizard: volta etapa por etapa }
FStep := Widget.StepIndicator
   .BackBehavior.StepPrevious
   ...;
```

---

## 4. Interceptação Customizada por Frame (`OnBack`)

Qualquer `TNeoFrameBase` pode interceptar o Voltar (ex.: confirmar descarte de formulário):

```pascal
OnBack(Function : Boolean
   Begin
   If FHasUnsavedChanges Then
      Begin
      Dialogs.Confirm
         .Title('Descartar alterações?')
         .Text('Existem dados não salvos nesta tela.')
         .OnOk(Procedure Begin TNeoFrameManager.Current.PopFrame; End)
         .Show;
      Exit(True); { Consumiu o Voltar }
      End;
   Result := False; { Segue o desempilhamento normal }
   End);
```
