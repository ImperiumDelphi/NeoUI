# Manual de Utilização — `NeoUI.Sound`

> **Áudio procedural, síntese FM/PSG e MML 100% em Pascal puro para Windows, Android e iOS**

---

## 1. Visão Geral

O **`NeoUI.Sound`** permite adicionar efeitos sonoros de interface, notificações, vinhetas e trilhas musicais completas aos seus aplicativos **sem incluir nenhum arquivo `.mp3`, `.wav` ou `.ogg`** no projeto e sem depender de bibliotecas externas.

Todo o som é sintetizado em tempo real em memória (PCM estéreo 16-bit / 44,1 kHz) a partir de strings **MML (*Music Macro Language*)** ou da **API fluente `Sound`**, com suporte a:

- **Síntese FM de 2 operadores (`Sound.FM`)** — 15 instrumentos clássicos embutidos (`@1..@15`), slots customizáveis (`@0` e `@16..@255`) e percussão sintetizada de 5 peças (`B`, `S`, `H`, `C`, `M`).
- **Gerador de Som Programável (`Sound.PSG`)** — onda quadrada com curva logarítmica de 16 níveis e envelope de hardware completo (`S0..15` / `M1..65535`).
- **Canais simultâneos ilimitados** — misture FM, PSG e percussão na mesma composição e dispare múltiplas sequências ao mesmo tempo (ex.: trilha em loop + sons de UI por cima).
- **Roteamento estéreo independente por canal** — `.Left`, `.Right`, `.Both` ou `.Pan(-1.0 .. 1.0)` direto na DSL fluente, mantendo a string MML pura.
- **Compatibilidade total com MML clássica** — strings escritas para o comando `PLAY` do MSX BASIC (e extensões FM) tocam diretamente nos dispositivos atuais.
- **Zero impacto nas animações** — síntese e streaming em thread dedicada de áudio; em silêncio a thread dorme consumindo **0% de CPU**.

### Requisitos e `Uses`

Basta adicionar `NeoUI.Sound` na cláusula `Uses` da sua unit:

```pascal
Uses
   NeoUI.Sound;
```

**Saídas nativas utilizadas automaticamente por plataforma:**
- **Windows:** `Winapi.MMSystem` (`waveOut`, pool de 3 buffers)
- **Android:** `Androidapi.JNI.Media` (`JAudioTrack`, `MODE_STREAM`)
- **iOS:** `AudioToolbox` (`AudioQueue`, pool de 3 buffers)

---

## 2. Guia Completo da DSL Fluente (`Sound`)

A fachada estática **`Sound`** segue a filosofia do NeoUI (`Widget`, `Dialogs`, `Hardware`, `Timer`): não é necessário instanciar nem liberar objetos manualmente.

### 2.1. Reprodução Rápida (1 linha)

```pascal
// Toca uma melodia curta no motor FM (Piano @3, centro/Both por padrão):
Sound.Play('@3 T150 O5 L16 C E G > C4');

// Toca um array de canais FM simultâneos:
Sound.Play([
   '@3  T140 V12 O4 L8 C E G > C4',
   '@13 T140 V10 O2 L4 C G C2'
]);

// Toca no motor PSG (onda quadrada + envelope de hardware):
Sound.PSG.Play('S0 M6000 V16 T160 O5 L16 C E G > C');
```

---

### 2.2. Seleção de Motor e Construção Multi-Canal

Use **`Sound.FM`** ou **`Sound.PSG`** para abrir um builder (`TNeoSoundBuilder`) e encadear quantos canais quiser:

| Método | Descrição |
| :--- | :--- |
| `.Tempo(aBPM)` | Define o andamento inicial padrão (`32..255`, default `120`) para os canais que não especificarem `T` na MML. |
| `.Channel(aMML)` | Adiciona um canal melódico usando o motor ativo (`FM` ou `PSG`). |
| `.Rhythm(aMML)` | Adiciona um canal dedicado de percussão FM (`B`, `S`, `H`, `C`, `M`). |
| `.FM` / `.PSG` | Alterna o motor do builder (e do último canal adicionado, se já houver um), permitindo misturar FM e PSG na mesma música. |
| `.RhythmMode(True)` | No overload `.Play([ch0, ch1, ..., ch6])`, trata o 7º canal (índice `6`) automaticamente como percussão (compatível com o modo 6+5 clássico). |
| `.Play` | Dispara a reprodução de todos os canais configurados. |
| `.Play(aMML)` | Atalho para adicionar um único canal e tocar imediatamente. |
| `.Play(aChannels)` | Toca um `TArray<String>` de canais simultâneos (estilo `PLAY ch1, ch2, ch3`). |

---

### 2.3. Roteamento Estéreo por Canal (`.Left`, `.Right`, `.Both`, `.Pan`)

A string MML permanece **100% pura e independente** — o posicionamento estéreo é escolhido na DSL logo após cada `.Channel(...)` ou `.Rhythm(...)`:

| Método | Canal Esquerdo | Canal Direito | Uso típico |
| :--- | :---: | :---: | :--- |
| **`.Left`** | 100% | 0% | Efeito hard-left (`Pan = -1.0`) |
| **`.Right`** | 0% | 100% | Efeito hard-right (`Pan = +1.0`) |
| **`.Both`** *(padrão)* | 100% | 100% | Centro exato — ideal para baixo e bateria (`Pan = 0.0`) |
| **`.Pan(aValor)`** | Proporcional | Proporcional | Posição intermediária de `-1.0` (esq.) a `+1.0` (dir.) — ex.: `-0.45` e `+0.45` para palco estéreo natural em fones |

```pascal
Sound.FM
   .Tempo(132)
   .Channel('@3  V12 Q7 O4 L8 C E G B > C4').Left       // 100% esquerda
   .Channel('@15 V11 Q7 O4 L8 E G B > D E4').Right      // 100% direita
   .Channel('@12 V10 Q7 O5 L8 G E C2').Pan(-0.4)        // levemente à esquerda
   .Channel('@13 V11 O2 L4 C G C2').Both                // centro
   .Rhythm('L8 B H S H B B S H').Both                   // bateria no centro
   .Play;
```

> Também é possível misturar **FM + PSG** na mesma execução:
> ```pascal
> Sound.FM
>    .Channel('@3 V12 O4 L8 C E G > C').Pan(-0.35)
>    .Channel('V10 O5 L16 E G > C E').PSG.Pan(0.35)
>    .Play;
> ```

---

### 2.4. Fila Sequencial com Preservação de Estado (`.Queue`)

Em programas antigos em BASIC era comum dividir uma música longa em vários `PLAY` seguidos, mantendo a oitava (`O`), duração (`L`), andamento (`T`), volume (`V`) e timbre (`@`) de uma frase para a próxima. O método **`.Queue([...])`** reproduz exatamente esse comportamento:

```pascal
Sound.FM
   .Queue([
      '@3 T140 V12 O4 L8 C D E F',
      '@13 T140 V11 O2 L4 C G'
   ])
   .Queue([
      'G A B > C2',    // continua em @3, T140, V12, O4, L8
      'C2'             // continua em @13, T140, V11, O2, L4
   ])
   .Play;
```

---

### 2.5. Loop, Repetições, Tags, Fade-Out e Callback (`.OnFinished`)

Ideais para música de fundo (*BGM*), telas de espera ou jogos, sem interferir nos sons curtos de UI que toquem por cima:

| Método | Onde chamar | Descrição |
| :--- | :--- | :--- |
| `.Tag('id')` | Builder | Dá um nome à sequência (ex.: `'bgm'`, `'alerta'`). |
| `.Loop(True)` | Builder | Repete a sequência continuamente até parar ou dar fade-out. |
| `.RepeatCount(N)` | Builder | Toca a sequência exatamente `N` vezes. |
| `.OnFinished(TProc)` | Builder | Callback disparado **na thread principal (UI)** quando a sequência terminar (ou concluir um fade-out). |
| `Sound.FadeOut(ms)` | `Sound` | Abaixa suavemente o volume de todas as sequências ativas em `ms` milissegundos (default `600`). |
| `Sound.FadeOut('id', ms)` | `Sound` | Faz fade-out apenas da(s) sequência(s) com a tag `'id'`. |
| `Sound.Stop('id')` | `Sound` | Interrompe imediatamente apenas a tag `'id'`. |
| `Sound.StopAll` | `Sound` | Silencia todas as sequências e presets imediatamente. |
| `Sound.IsPlaying` | `Sound` | Retorna `True` se houver qualquer áudio ativo. |
| `Sound.IsPlaying('id')` | `Sound` | Retorna `True` se a tag `'id'` estiver tocando. |
| `Sound.MasterVolume(0..1)` | `Sound` | Ajusta o volume mestre global (`0.0` a `1.0`, default `0.90`). |

```pascal
// Iniciar trilha em loop com tag 'bgm':
Sound.FM
   .Tag('bgm')
   .Loop(True)
   .Tempo(144)
   .Channel('@11 V12 O5 E4 < B8 > C8 D4 C8 < B8').Pan(-0.45)
   .Channel('@13 V11 O2 E8 > E8 < E8 > E8 < E8 > E8 < E8 > E8').Both
   .OnFinished(
      Procedure
      Begin
      // Executado na main thread ao encerrar
      End)
   .Play;

// Disparar efeito de UI por cima sem interromper a trilha:
Sound.UI.Success.Play;

// Encerrar apenas a trilha com fade suave de 800 ms:
If Sound.IsPlaying('bgm') Then
   Sound.FadeOut('bgm', 800);
```

---

### 2.6. Mini-DSL de Instrumentos (`Sound.Instrument.*`)

Quando não quiser escrever `@n` dentro da string MML, selecione o instrumento direto pelo nome:

```pascal
Sound.Instrument.Vibraphone.Play('T180 O5 L16 E G > C4');
Sound.Instrument.Piano.Pan(-0.3).Play('T120 O4 L4 C E G > C');
```

**Instrumentos disponíveis em `Sound.Instrument`:**
`.Custom` (`@0`), `.Violin` (`@1`), `.Guitar` (`@2`), `.Piano` (`@3`), `.Flute` (`@4`), `.Clarinet` (`@5`), `.Oboe` (`@6`), `.Trumpet` (`@7`), `.Organ` (`@8`), `.Horn` (`@9`), `.Synth` (`@10`), `.Harpsichord` (`@11`), `.Vibraphone` (`@12`), `.SynthBass` (`@13`), `.AcousticBass` (`@14`), `.ElectricGuitar` (`@15`).

---

### 2.7. Criação de Timbres FM Customizados (`Sound.Voice`)

O sintetizador FM possui **256 slots (`@0`..`@255`)**:
- `@1`..`@15` vêm preenchidos com os 15 timbres clássicos.
- `@0` é o slot customizável clássico (também editável via `Y0..7,<val>` dentro da MML).
- `@16`..`@255` são slots livres extras para criar sua própria biblioteca de timbres!

#### Criando via DSL legível:
```pascal
Sound.Voice(16)
   .Carrier
      .Mult(1)          // multiplicador de frequência (0=0.5x, 1..15)
      .Attack(13)       // velocidade de ataque (0..15, maior = mais rápido)
      .Decay(4)         // velocidade de decaimento (0..15)
      .Sustain(3)       // nível de sustentação (0=mais alto .. 15=silêncio)
      .Release(6)       // velocidade de liberação (0..15)
      .Sustained(True)  // mantém o som enquanto a nota estiver ativa
      .Vibrato(False)   // modulação suave de pitch
      .Tremolo(False)   // modulação suave de amplitude
      .HalfSine(False)  // False = senoide completa, True = meia-senoide
      .Done
   .Modulator
      .Mult(2)
      .Level(22)        // atenuação da modulação (0=máxima .. 63=mínima)
      .Feedback(3)      // realimentação do modulador (0..7)
      .Attack(14)
      .Decay(6)
      .Sustain(5)
      .Release(5)
      .Done
   .Save;

// Usando o timbre recém-criado:
Sound.Play('@16 T130 O4 L8 C E G B > C4');
```

#### Criando via 8 bytes crus (compatível com patches FM clássicos):
```pascal
Sound.Voice(0).Raw([$21, $01, $1C, $07, $F4, $C4, $25, $25]).Save;
```

---

### 2.8. Presets de Feedback de UI (`Sound.UI.*`)

Sons curtos prontos para UX de aplicativos. São sintetizados na primeira chamada e mantidos em cache PCM na memória — nas chamadas seguintes tocam com latência mínima e ~0% de CPU:

```pascal
Sound.UI.Tap.Play;                 // toque suave em botão
Sound.UI.Success.Play;             // confirmação / operação concluída
Sound.UI.Error.Play;               // erro / ação bloqueada
Sound.UI.Warning.Play;             // alerta / atenção
Sound.UI.Notification.Play;        // chegada de mensagem/push
Sound.UI.CashIn.Play;              // pagamento recebido / venda confirmada

// Também aceitam posicionamento estéreo:
Sound.UI.Notification.Right.Play;
Sound.UI.Tap.Pan(-0.2).Play;
```

---

## 3. Referência Completa da Linguagem MML

A linguagem MML do `NeoUI.Sound` é *case-insensitive* (`c` = `C`) e ignora espaços, tabulações, quebras de linha, `;`, `|` e `:`, permitindo formatar partituras longas de forma legível.

### 3.1. Notas Musicais, Alterações e Duração

| Sintaxe | Descrição | Exemplo |
| :--- | :--- | :--- |
| `C D E F G A B` | Notas da escala na oitava atual (`O`). | `C D E F G A B` |
| `#` ou `+` | Sustenido (+1 semitom). Pode ser repetido. | `F#`, `C+` |
| `-` | Bemol (-1 semitom). Pode ser repetido. | `B-`, `E-` |
| `<nota><1..64>` | Duração explícita da nota (`1`=semibreve, `2`=mínima, `4`=semínima, `8`=colcheia, `16`=semicolcheia, `32`, `64`). | `C4`, `F#8`, `G16` |
| `.`, `..`, `...` | Ponto(s) de aumento: `.` = 1,5×, `..` = 1,75×, `...` = 1,875× da duração. | `C4.`, `E8..` |
| `R` ou `P` | Pausa (silêncio), com duração e pontos opcionais. | `R4`, `R8.`, `P2` |
| `N<0..96>` | Nota por número absoluto (`N0` = pausa, `N1` = `O1 C`, `N46` = `O4 A` 440 Hz, `N96` = `O8 B`). | `N46`, `N50.` |
| `&` ou `_` | Ligadura (*tie/slur*): une duas notas sem reatacar o envelope. | `C4&C8`, `E4&G4` |

### 3.2. Oitava, Andamento, Duração Padrão e Articulação

| Comando | Faixa | Padrão | Descrição |
| :--- | :--- | :---: | :--- |
| `O<n>` | `1..8` | `4` | Define a oitava atual (`O4` contém o Dó central e o Lá 440 Hz). |
| `>` | — | — | Sobe 1 oitava (até `O8`). |
| `<` | — | — | Desce 1 oitava (até `O1`). |
| `L<n>` | `1..64` | `4` | Define a duração padrão das notas que não tiverem número explícito. |
| `T<n>` | `32..255` | `120` | Define o andamento em batidas por minuto (BPM — semínimas por minuto). |
| `Q<n>` | `1..8` | `8` | *Gate time* / articulação: `Q1` = bem staccato (curto), `Q8` = legato (~96% da duração). |

### 3.3. Volume e Envelope de Hardware PSG (`V`, `S`, `M`)

| Comando | Faixa | Padrão | Descrição |
| :--- | :--- | :---: | :--- |
| `V<n>` | `0..15` | `12` | Volume fixo do canal (curva logarítmica). |
| `V16` | `16` | — | **(Somente PSG)** Ativa o **envelope de hardware**, controlado por `S` e `M`. |
| `S<n>` | `0..15` | `0` | **(Somente PSG)** Seleciona o formato da curva do envelope de hardware (ver tabela abaixo). |
| `M<n>` | `1..65535` | `2000` | **(Somente PSG)** Período do envelope de hardware. Valores menores = ciclo mais rápido (efeito metálico/vibrante); valores maiores = decaimento lento. |

#### Formatos do Envelope PSG (`S0..S15`)

| Valor `S` | Curva | Comportamento |
| :--- | :--- | :--- |
| `S0..S3`, `S9` | `\`____ | Cai uma vez do máximo ao silêncio e permanece mudo (efeito piano/percussivo). |
| `S4..S7`, `S15` | `/`____ | Sobe uma vez do silêncio ao máximo e corta para silêncio. |
| `S8` | `\\\\` | Dente de serra descendente contínuo (repetitivo). |
| `S10` | `\/\/` | Onda triangular contínua começando no máximo (efeito trêmolo/vibrato). |
| `S11` | `\`‾‾‾‾ | Cai uma vez ao mínimo e trava no volume máximo. |
| `S12` | `////` | Dente de serra ascendente contínuo. |
| `S13` | `/`‾‾‾‾ | Sobe uma vez até o máximo e sustenta (efeito *fade-in*). |
| `S14` | `/\/\` | Onda triangular contínua começando do silêncio. |

### 3.4. Comandos FM (`@`, `@V`, `Y`)

| Comando | Faixa | Padrão | Descrição |
| :--- | :--- | :---: | :--- |
| `@<n>` | `0..255` | `3` | Seleciona o instrumento FM (`@1..@15` clássicos, `@0` e `@16..@255` customizados). |
| `@V<n>` | `0..127` | `127` | Ajuste fino de expressão/volume do canal (multiplicador fino sobre `V`). |
| `Y<reg>,<val>` | `reg: 0..7`, `val: 0..255` | — | Altera em tempo real um dos 8 bytes do patch customizado `@0`. |

#### Tabela dos 15 Instrumentos FM Embutidos

| Código | Mini-DSL | Timbre |
| :---: | :--- | :--- |
| `@0` | `.Custom` | Timbre customizável do usuário (padrão: Electric Bell/Piano) |
| `@1` | `.Violin` | Violino |
| `@2` | `.Guitar` | Violão |
| `@3` | `.Piano` | Piano *(padrão)* |
| `@4` | `.Flute` | Flauta |
| `@5` | `.Clarinet` | Clarinete |
| `@6` | `.Oboe` | Oboé |
| `@7` | `.Trumpet` | Trompete |
| `@8` | `.Organ` | Órgão |
| `@9` | `.Horn` | Trompa |
| `@10` | `.Synth` | Sintetizador |
| `@11` | `.Harpsichord` | Cravo |
| `@12` | `.Vibraphone` | Vibrafone |
| `@13` | `.SynthBass` | Baixo Sintetizado |
| `@14` | `.AcousticBass` | Baixo Acústico |
| `@15` | `.ElectricGuitar` | Guitarra Elétrica |

### 3.5. Canal de Ritmo / Percussão FM (`.Rhythm` ou `.RhythmMode(True)`)

No canal de ritmo, as letras representam as 5 peças de bateria sintetizadas. Letras adjacentes sem espaço disparam **simultaneamente** no mesmo passo de tempo:

| Letra | Peça | Exemplo |
| :---: | :--- | :--- |
| `B` | Bumbo (*Bass Drum*) | `B4` |
| `S` | Caixa (*Snare Drum*) | `S8` |
| `H` | Chimbal (*Hi-Hat*) | `H8` |
| `C` | Prato (*Top Cymbal*) | `C4` |
| `M` | Tom (*Tom-Tom*) | `M16` |
| `BC`, `BS`, `BH`, `CH`... | Batidas simultâneas | `L8 BC H S H B H S H` |
| `R`, `L`, `T`, `V`, `.` | Pausa, duração padrão, tempo, volume e pontos | `V12 L8 B H S H B4 R4` |

---

## 4. Receitas Práticas

### 4.1. Sons de feedback em botões e eventos do App
```pascal
Widget.TextButton
   .Caption('Confirmar pedido')
   .OnClick(
      Procedure
      Begin
      Sound.UI.Success.Play;
      End);
```

### 4.2. Tema FM estéreo completo com 4 canais (domínio público — *Korobeiniki*)
```pascal
Sound.FM
   .Tag('tema')
   .Tempo(144)
   .Channel(
      '@11 V13 Q7 O5 ' +
      'E4 < B8 > C8 D4 C8 < B8 ' +
      'A4 A8 > C8 E4 D8 C8 ' +
      '< B4. > C8 D4 E4 ' +
      'C4 < A4 A4 R4'
   ).Pan(-0.45)
   .Channel(
      '@12 V10 Q7 O4 ' +
      'B4 G#8 A8 B4 A8 G#8 ' +
      'E4 E8 A8 > C4 < B8 A8 ' +
      'G#4. A8 B4 G#4 ' +
      'A4 E4 E4 R4'
   ).Pan(0.45)
   .Channel(
      '@13 V11 Q6 O2 ' +
      'E8 > E8 < E8 > E8 < E8 > E8 < E8 > E8 < ' +
      'A8 > A8 < A8 > A8 < A8 > A8 < A8 > A8 < ' +
      'G#8 > E8 < G#8 > E8 < E8 > E8 < E8 > E8 < ' +
      'A8 > A8 < A8 > A8 < A4 R4'
   ).Both
   .Rhythm(
      'V12 L8 ' +
      'BC H S H B H S H ' +
      'B H S H B H S H ' +
      'B H S H B H S H ' +
      'B H S H BC4 R4'
   ).Both
   .Play;
```

### 4.3. Efeito retrô de moeda / pontuação (PSG com envelope `S`/`M`)
```pascal
Sound.PSG.Play('T220 V16 S0 M3000 O5 L16 B > E8.');
```

---

## 5. Boas Práticas

1. **Não precisa usar `TThread.Synchronize` para chamar `Sound.*`:** a API é *thread-safe* e já encaminha o trabalho para a thread dedicada de áudio.
2. **Use `.Tag(...)` em trilhas longas:** assim você pode chamar `Sound.FadeOut('bgm', 600)` ao fechar um frame sem cortar efeitos de UI que estejam tocando.
3. **Para fones de ouvido, prefira `.Pan(-0.45)` / `.Pan(0.45)`** em vez de `.Left`/`.Right` puros em músicas — mantém a separação estéreo confortável sem cansar o ouvido.
4. **Prefira `Sound.UI.*` para sons repetitivos de clique/alerta:** além de padronizar a identidade sonora do app, aproveita o cache PCM interno em memória.
