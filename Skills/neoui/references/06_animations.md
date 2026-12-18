# Animações no NeoUI

O NeoUI traz um motor de animação próprio (`TNeoAnimator`) focado em altíssimo desempenho através de VSync nativo e tipagem forte via funções anônimas (Callbacks). Ele elimina totalmente a necessidade do componente `TFloatAnimation` nativo do Delphi, que é poluído e difícil de instanciar via código.

> Fonte de verdade: `NeoUI.Ani.pas`. `TNeoAnimator.Setup` retorna um `TNeoAnimation`; o callback de `AnimateFloat` é `procedure(aIteration: Integer; aValue: Single)`.

## 1. Animações Pré-Prontas (Atalhos Globais)
Existem atalhos estáticos para as animações de UI mais comuns. Eles são injetados diretamente em componentes `TNeoCoreControl`.

```pascal
uses NeoUI.Ani;

// Faz um componente aparecer com Fade (opacidade)
TNeoAnimator.FadeIn(Widget.Text('lblTitulo'));

// Faz o componente piscar (aumentar e diminuir)
TNeoAnimator.Pulse(Widget.TextButton('btnAlerta'), 1.2, 1.2, 0.2, 3); // Aumenta 20% e pulsa 3 vezes

// Move o componente para uma posição na tela
TNeoAnimator.MoveTo(Widget.Image('imgCarro'), 100, 200);
```

## 2. Animações Customizadas (Fluent Setup)
Para animar propriedades específicas (como a cor de um texto, o raio de um círculo, ou a coordenada de um mapa), você usa o `TNeoAnimator.Setup` que retorna um `TNeoAnimation` construído fluidamente.

### Animando Números (Float ou Integer)
```pascal
TNeoAnimator.Setup
  .StartFrom(0.0)
  .FinishAt(100.0)
  .Duration(0.5) // 500ms
  .Interpolation.Bounce
  .AnimateFloat(
    procedure(aIteration: Integer; aValue: Single)
    begin
      // Aplique o valor atualizado na sua UI
      Widget.Text('lblContador').Text(FormatFloat('0', aValue) + '%');
    end)
  .OnFinish(
    procedure
    begin
      Dialogs.ShowMessage.Text('Contagem finalizada!').Show;  // Toast precisa de widget; ShowMessage aceita texto
    end)
  .Start;
```

### Tipos de Interpolação Disponíveis
O `.Interpolation(...)` pode receber:
`Linear, Quadratic, Cubic, Quartic, Quintic, Sinusoidal, Exponential, Circular, Elastic, Back, Bounce`.

## 3. Animando Cores
```pascal
TNeoAnimator.Setup
  .StartFrom($FFFFFFFF) // Branco
  .FinishAt($FFFF0000)  // Vermelho
  .Duration(1.0)
  .AnimateColor(
    procedure(aIteration: Integer; aColor: TAlphaColor)
    begin
      Widget.Rectangle('bgAlert').FillColor(aColor);
    end)
  .Start;
```

## 4. Loop e Ping-Pong (AutoReverse)
Você pode criar animações infinitas ou que vão e voltam definindo as propriedades `.Loop` e `.Reverse`.

```pascal
TNeoAnimator.Setup
  .StartFrom(1.0)
  .FinishAt(0.5)
  .Duration(0.3)
  .Reverse(True) // Vai até 0.5 e volta para 1.0
  .Loop(True)    // Fica repetindo infinitamente
  .AnimateFloat(
    procedure(aIteration: Integer; aValue: Single)
    begin
      Widget.Image('imgAlvo').Scale(aValue, aValue);
    end)
  .Start;
```

## 5. Animações de Rota (GPS / Maps)
Útil para simular a navegação de um veículo no mapa.
```pascal
TNeoAnimator.Setup
  .StartFrom(CoordOrigem)
  .FinishAt(CoordDestino)
  .Duration(2.0)
  .AnimateCoordinate(
    procedure(aIteration: Integer; aProgress: Single; aCoord: TNeoMapCoordinate)
    begin
      Widget.Map('MainMap').Location(aCoord, False);
    end)
  .Start;
```

## 6. Fora da área visível
`TNeoCoreShape` dispara `OnRenderStart` quando o controle entra na área do formulário e `OnRenderStop` quando sai, fica invisível ou um ancestral fica invisível. A troca acontece no passe de render, só na mudança.

`Widget.Wait` (pelo SVG), `WavyProgressIndicator` e `WavyTracker` só mantêm o relógio contínuo dentro dessa área. `Start` fora da tela fica pendente e começa no `OnRenderStart`. Sair da tela tira a inscrição no VSync e guarda o pedido. `Stop` cancela o pedido. A animação curta de progresso do tracker segue até o fim. O pulso do formulário continua enquanto a janela está aberta.

## 7. Animações Sequenciais e Paralelas
O motor permite encadear múltiplas animações complexas em uma única linha de raciocínio, sem `OnFinish` aninhado. Para um tick repetido (relógio, polling leve), use `Timer.Create` em `NeoUI.Timer` — ver `20_timer.md`. Não use `TTimer` do FMX.

### Animação Sequencial (`.NextAnim`)
Inicia a próxima animação exatamente após o fim da atual.

```pascal
TNeoAnimator.Setup
  .StartFrom(0.0).FinishAt(1.0).Duration(0.3)
  .AnimateFloat(
    procedure(i: Integer; v: Single)
    begin
      Widget.Text('lblIntro').Opacity(v); // Fade In
    end)
  .NextAnim // <--- Cria um novo bloco que só rodará após o Fade In
    .StartFrom(100.0).FinishAt(0.0).Duration(0.5)
    .AnimateFloat(
      procedure(i: Integer; v: Single)
      begin
        Widget.Text('lblIntro').Position(0, v); // Desliza para cima
      end)
  .Start;
```

### Animação Paralela (`.Parallel` ou `.Together`)
Permite executar animações distintas (ex: cor e tamanho) simultaneamente, com durações ou delays independentes, mas disparadas juntas.

```pascal
TNeoAnimator.Setup
  // Braço 1: Animação de Cor (Vermelho para Azul em 1 segundo)
  .StartFrom($FFFF0000).FinishAt($FF0000FF).Duration(1.0)
  .AnimateColor(
    procedure(i: Integer; v: TAlphaColor)
    begin
      Widget.Rectangle('bgCaixa').FillColor(v);
    end)
  .Parallel // <--- Abre um novo braço paralelo
    // Braço 2: Animação de Tamanho (Ocorre ao mesmo tempo, mas em 0.5s)
    .StartFrom(10.0).FinishAt(200.0).Duration(0.5)
    .AnimateFloat(
      procedure(i: Integer; v: Single)
      begin
        Widget.Rectangle('bgCaixa').Width(v);
      end)
  .Start; // Dispara as duas ao mesmo tempo!
```
