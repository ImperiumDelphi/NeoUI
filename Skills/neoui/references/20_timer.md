# Timer (`TNeoTimer`)

Relógio da UI para repetir um tick na thread principal. Não é um `Widget`: a fábrica é a classe `Timer` e a unit é `NeoUI.Timer`. O `TTimer` do FMX fica escondido aqui dentro.

> Fonte de verdade: `NeoUI.Timer.pas`. Para animar um valor ao longo do tempo, use `TNeoAnimator` (`06_animations.md`). O timer serve para “daqui a X ms, faça de novo”.

## 1. Criar e disparar

```pascal
uses NeoUI.Timer;

var LTimer: TNeoTimer;
LTimer := Timer.Create
   .Interval(1000)   // período entre ticks, em ms. Padrão: 1000
   .OnTick(procedure
      begin
         AtualizarRelogio;
      end)
   .Start;
```

O tick já chega na thread principal. Não envolva o callback em `TThread.Synchronize`.

Há duas sobrecargas de `OnTick`. Se as duas estiverem definidas, as duas rodam em todo tick, nesta ordem: primeiro `TProc`, depois `TProc<TNeoTimer>`.

```pascal
Timer.Create
   .Interval(500)
   .OnTick(procedure begin Inc(LTotal); end)
   .OnTick(procedure(aTimer: TNeoTimer)
      begin
         if aTimer.TickCount >= 10 then aTimer.Stop;
      end)
   .Start;
```

`TickCount` é quantos ticks já dispararam desde o último `Start` ou `Restart`.

## 2. Delay, pausa e recomeço

| Método | O que faz |
|---|---|
| `Delay(ms)` | Espera antes do período. Só vale no `Start` (e num `Start` depois de `Pause`). |
| `Start` | Zera a contagem e arma o timer. Se `Delay > 0`, a primeira espera é o delay; o tick em si segue o `Interval`. Não cria outro `TNeoTimer`. |
| `Pause` | Para o relógio e mantém o objeto. |
| `Resume` | Continua só com o `Interval`. Ignora o `Delay` e não zera `TickCount`. |
| `Restart` | Zera a contagem e segue só com o `Interval`. Ignora o `Delay`. Não destrói o objeto. |
| `Tick` | Dispara o callback na hora e, em seguida, passa a repetir no `Interval`. |
| `Stop` | Mata o timer. O objeto é liberado. Não chame mais nada nele. Por isso existe `Restart`. |

`Start` depois de `Pause` obedece o `Delay` de novo e reaproveita o mesmo timer. `Resume` e `Restart` não contam o delay.

```pascal
LTimer := Timer.Create
   .Delay(2000)
   .Interval(500)
   .OnTick(procedure begin Pulso; end)
   .Start;          // espera 2s, depois pulsa a cada 500ms

LTimer.Pause;
LTimer.Start;       // de novo: 2s de delay, mesmo objeto

LTimer.Restart;     // zera e pulsa a cada 500ms, sem os 2s
LTimer.Tick;        // um pulso agora, e o intervalo continua
LTimer.Stop;        // fim. LTimer não existe mais
```

## 3. Repetir N vezes

`Repeats(n)` chama `Stop` (e portanto libera o objeto) quando `TickCount` chega em `n`. `Repeats(0)` não limita.

```pascal
Timer.Create
   .Interval(300)
   .Repeats(5)
   .OnTick(procedure begin Piscar; end)
   .Start;
```
