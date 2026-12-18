# Manual de Utilização — `NeoUI.Haptics` (`Hardware.Haptics`)

> **DSL fluente para vibração, intensidade, textura/frequência, rampas e padrões táteis no NeoUI (Android, iOS e Windows)**

---

## 1. Visão Geral

O **`NeoUI.Haptics`** oferece controle completo sobre o motor tátil do aparelho com uma API 100% fluente e multiplataforma:

- **Presets táteis prontos** (`Tick`, `Click`, `Light`, `Medium`, `Heavy`, `Success`, `Warning`, `Error`) usando os efeitos nativos de hardware de cada sistema.
- **Pulsos customizados** com controle de **duração (ms)**, **intensidade (`0.0..1.0`)** e **nitidez/frequência (`Sharpness 0.0..1.0` ou `Frequency(20..250 Hz)`)**.
- **Sequências, pausas e rampas** (`.Pulse`, `.Pause`, `.Ramp`) com suporte a **`.RepeatCount(N)`** e **`.Loop(True)`**.
- **Seguro no Windows:** chamadas funcionam sem erro (*no-op* silencioso), mantendo o mesmo código entre desktop e mobile.

### Como acessar

Você pode usar pela fachada **`Hardware.Haptics`** (`uses NeoUI.Hardware`) ou diretamente pela fachada **`Haptics`** (`uses NeoUI.Haptics`):

```pascal
Uses
   NeoUI.Hardware; // ou NeoUI.Haptics

Hardware.Haptics.Click;
// equivalente a:
Haptics.Click;
```

### Permissão necessária no Android

Adicione no `AndroidManifest.template.xml` do seu projeto (é uma permissão normal — **não** abre janela de solicitação ao usuário):

```xml
<uses-permission android:name="android.permission.VIBRATE" />
```

---

## 2. Presets Táteis Prontos (1 Linha)

| Método | Sensação | Uso recomendado |
| :--- | :--- | :--- |
| `.Tick` | Micro-pulso curtíssimo | Rolagem de seletor, troca de aba, ajuste fino de slider |
| `.Click` | Clique tátil nítido | Toque em botão principal, toggle/switch |
| `.Light` | Impacto leve e macio | Seleção secundária, expansão de card |
| `.Medium` | Impacto intermediário | Confirmação de gesto, snap de carrossel/swipe |
| `.Heavy` | Impacto forte | Ação destrutiva, fim de arrasto pesado |
| `.Success` | Padrão duplo ascendente | Operação concluída, pagamento aprovado |
| `.Warning` | Padrão duplo de alerta | Validação pendente, aviso ao usuário |
| `.Error` | Padrão triplo firme | Erro de formulário, falha de autenticação |

```pascal
// Combinação clássica de feedback multimodal (som + toque):
Sound.UI.Success.Play;
Hardware.Haptics.Success;
```

---

## 3. Pulsos Customizados, Intensidade e Frequência/Nitidez

Use `.Pulse(...)` para iniciar um `TNeoHapticsBuilder` e encadear os parâmetros desejados:

| Método | Faixa / Padrão | Descrição |
| :--- | :--- | :--- |
| `.Pulse(aDurationMs)` | `>= 1 ms` | Adiciona um pulso com a intensidade/sharpness padrão (`0.80` / `0.50`). |
| `.Pulse(aDurationMs, aIntensity, aSharpness)` | `0..1`, `0..1` | Adiciona um pulso informando duração, intensidade e nitidez de uma vez. |
| `.Intensity(aValue)` | `0.0 .. 1.0` | Ajusta a força/amplitude do último pulso (ou o padrão dos próximos). |
| `.Sharpness(aValue)` | `0.0 .. 1.0` | Ajusta a textura/frequência percebida: `0.0` = grave/macio, `1.0` = agudo/seco. |
| `.Frequency(aHz)` | `20 .. 250 Hz` | Atalho intuitivo que mapeia Hz para `Sharpness` (`20 Hz` → `0.0`, `250 Hz` → `1.0`). |
| `.Pause(aDurationMs)` | `>= 1 ms` | Insere um intervalo de silêncio tátil entre pulsos. |
| `.Ramp(aDurationMs, aFrom, aTo, aSteps)` | `steps = 12` | Gera uma transição suave de intensidade e nitidez (ex.: aceleração ou desaceleração). |
| `.RepeatCount(N)` | `>= 1` | Repete a sequência exatamente `N` vezes. |
| `.Loop(True)` | `Boolean` | Repete a sequência continuamente até chamar `.Stop`. |
| `.Play` | — | Executa o padrão no hardware do dispositivo. |

### Como `Sharpness` / `Frequency` funciona em cada sistema
- **Android (API 26+):** usa `VibrationEffect.createWaveform(timings, amplitudes)` com controle real de amplitude (`1..255`). Em pulsos com `Sharpness > 0.55` e duração `>= 36 ms`, modula automaticamente em micro-pulsos táteis (*PWM tátil*) para entregar a sensação física de frequência mais alta e textura nítida. No modo `.Loop(True)`, delega o loop diretamente ao hardware do Android (`repeat = 0`, sem acordar CPU).
- **iOS:** mapeia `Intensity` e `Sharpness` para os perfis reais do Taptic Engine (`Soft`, `Light`, `Medium`, `Heavy`, `Rigid`) com `impactOccurredWithIntensity`.
- **Windows:** *no-op* seguro (`IsSupported = False`).

---

## 4. Exemplos Práticos

### 4.1. Pulso único com força e frequência
```pascal
Hardware.Haptics
   .Pulse(80)
   .Intensity(0.85)
   .Frequency(190)
   .Play;
```

### 4.2. Batimento cardíaco (*"tum-tum ... tum-tum"*)
```pascal
Hardware.Haptics
   .Pulse(55, 0.90, 0.30)
   .Pause(90)
   .Pulse(40, 0.60, 0.25)
   .Pause(500)
   .RepeatCount(3)
   .Play;
```

### 4.3. Rampa de aceleração (ex.: segurar botão para confirmar)
```pascal
Hardware.Haptics
   .Ramp(600, 0.15, 1.0)
   .Play;
```

### 4.4. Alerta contínuo em loop com parada manual
```pascal
// Inicia alerta contínuo:
Hardware.Haptics
   .Pulse(120, 0.95, 0.70)
   .Pause(180)
   .Loop(True)
   .Play;

// Ao usuário tocar em "Atender" ou fechar a tela:
Hardware.Haptics.Stop;
```

### 4.5. Verificar suporte antes de exibir opção de configuração
```pascal
If Hardware.Haptics.IsSupported Then
   // habilitar switch "Vibração tátil" nas preferências
```

---

## 5. Boas Práticas

1. **Prefira presets (`Tick`, `Click`, `Success`, `Error`) na UI do dia a dia:** eles usam os efeitos calibrados de fábrica pelo fabricante do aparelho e passam sensação nativa.
2. **Use `.Stop` ao sair de telas com `.Loop(True)`** (ex.: no `DeactivateFrame` / `HideFrame`).
3. **Combine com `NeoUI.Sound` com moderação:** um `Sound.UI.Success.Play` + `Hardware.Haptics.Success` em confirmações importantes (como envio de pedido ou pagamento) eleva muito a percepção de qualidade do app.
