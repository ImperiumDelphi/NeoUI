# Sensores e Hardware

O NeoUI exp�e sensores e hardware por meio da **facade est�tica `Services`** (`uses NeoUI.Services`). A c�mera � um **widget** (`Widget.Camera`). Mapas t�m documento pr�prio: veja `13_maps.md`.

> Fonte de verdade: `NeoUI.Hardware.pas`, `NeoUI.Interfaces.pas`, `NeoUI.SpeechRecognizer*.pas`, `NeoUI.TextToSpeech*.pas`, sensores (`Location`, `Accelerometer`, …) + uso real em `uMainFrame.pas`.

## A facade `Services`
Acessores singleton (criados sob demanda):

```pascal
Services.Location          : TNeoLocation;
Services.LocationSimulator : TNeoLocationSimulator;
Services.Accelerometer     : INeoAccelerometer;
Services.Gyroscope         : INeoGyroscope;
Services.Magnetometer      : INeoMagnetometer;
Services.Kinetic           : INeoKineticProvider;
```

> ? N�o existe `TNeoLocation.Current` nem `TNeoAccelerometer.Current`. Sempre use `Services.X`.

## 1. Localiza��o / GPS (`Services.Location`)
Configura��o fluente + `OnLocationChanged` (note o **"d"** final) + `Start` (procedure, n�o fluente).

Configura��o: `HighAccuracy` / `Balanced` / `PowerSave` / `NoPower`, `Interval(ms)`, `DistanceFilter(metros)`, `Context(TNeoLocationContext)`, `RequestPermissions`.

Eventos: `OnLocationChanged(TProc<TNeoLocationData>)`, `OnHeadingChanged(TProc<Double>)`.

Execu��o: `Start`, `Stop`, `InjectLocation(data)`. Propriedade: `LastPosition: TNeoLocationData`.

### `TNeoLocationData` (payload do callback)
```pascal
TNeoLocationData = record
   Coordinate : TNeoMapCoordinate;  // .Latitude, .Longitude
   Altitude   : Double;
   Speed      : Double;             // m/s (multiplique por 3.6 p/ km/h)
   Bearing    : Double;             // graus
   Accuracy   : Double;             // metros
   Timestamp  : TDateTime;
end;
```

### Exemplo real (do `uMainFrame.pas`)
```pascal
uses NeoUI.Services, NeoUI.Interfaces;

Services.Location
   .RequestPermissions
   .HighAccuracy
   .Interval(1000)        // ms
   .DistanceFilter(5)     // metros
   .OnLocationChanged(
      procedure(aData: TNeoLocationData)
      begin
         FLocal := aData;
         // aData.Coordinate.Latitude / .Longitude / aData.Speed*3.6 ...
      end)
   .Start;

// Posi��o atual sob demanda:
// FLocal := Services.Location.LastPosition;
```

## 2. Simulador de Rota (`Services.LocationSimulator`)
Injeta posi��es simuladas (�til para testar navega��o). Requer `Services.Location.OnLocationChanged` registrado antes.

```pascal
Services.LocationSimulator
   .Route(LArrayDeCoordenadas)   // TArray<TNeoMapCoordinate>
   .Speed(40)                    // km/h
   .Start;

// .Pause / .Resume / .Stop ; propriedades IsRunning / IsPaused
```

## 3. C�mera (`Widget.Camera`)
A c�mera � um widget que renderiza o preview e captura foto/v�deo, com overlay opcional "queimado" no frame.

Qualidade: `PhotoLow/PhotoMedium/PhotoHigh/Photo4K/PhotoMax`, `VideoSD/VideoHD/VideoFullHD/Video4K/VideoMax`, `RecordAudio(bool)`.
Controle: `Start`/`Stop` (preview), `FrontCamera`/`BackCamera`, `FlashAuto/FlashOn/FlashOff`, `Torch(bool)`, `Zoom(n)`, `TapToFocus(bool)`.
Orienta��o da captura: `TargetRotation(TNeoCaptureRotation)` ? for�a a orienta��o da **foto** mesmo com a Activity travada em portrait (`crRotation0/90/180/270`). N�o altera o preview.
Captura: `TakePhoto(TProc<TBitmap>)`, `StartVideoRecording(caminho)`, `StopVideoRecording`, `IsRecording`.
Eventos: `OnVideoSaved(TProc<String, Boolean>)`, `OnFrame(...)`, `OnError(...)`.
Overlay: `Subtitle` ? builder (`Child`/`Children`/`Update`/`Clear`/`Done`).

```pascal
uses NeoUI.Widget, NeoUI.Hardware, NeoUI.Interfaces;

{ Com tela locked: ScreenRotation (acelerometro) ? TargetRotation ? TakePhoto }
Hardware.ScreenRotation
   .OnChanged(
      procedure(aRot: TNeoCaptureRotation)
      begin
         Widget.Camera('CamAuditoria').TargetRotation(aRot);
      end)
   .Start;

Widget.Camera('CamAuditoria')
   .Align.Client
   .PhotoHigh
   .TargetRotation(Hardware.ScreenRotation.Current)
   .TapToFocus;
```

```pascal
uses NeoUI.Widget;

Widget.Camera('CamAuditoria')
   .Align.Client
   .PhotoHigh
   .VideoFullHD
   .RecordAudio(True)
   .Subtitle
      .Child(
         Widget.Layout.Stack('LayerDados')
            .Children([
               Widget.Text('lblData').Caption(DateTimeToStr(Now)).Text.Font.Color(TAlphaColors.White).Done.Done,
               Widget.Text('lblGPS').Caption('Lat: -23.5, Lng: -46.6').Text.Font.Color(TAlphaColors.White).Done.Done
            ]))
   .Done
   .OnVideoSaved(
      procedure(const aFilePath: String; const aSuccess: Boolean)
      begin
         if aSuccess then
            Dialogs.ShowMessage.Title('V�deo').Text('Salvo em: ' + aFilePath).Show;
      end);

// Tirar foto (a imagem j� vem com o overlay embutido):
Widget.Camera('CamAuditoria').TakePhoto(
   procedure(aImage: TBitmap)
   begin
      // processar/salvar aImage
   end);

// V�deo:
// Widget.Camera('CamAuditoria').StartVideoRecording(LCaminho);
// Widget.Camera('CamAuditoria').StopVideoRecording;
```

> ? � `.TakePhoto(proc)`, n�o `.OnPictureTaken`/`.Capture`.
> ? `TargetRotation` afeta s� a captura (JPEG + burn-in). Preview permanece alinhado � rota��o da tela/Activity.
> ? **Windows:** `TNeoFakeCameraProvider` simula preview, foto e **grava��o de v�deo fake** (MJPEG AVI + overlay quadro a quadro) para testar a UI do app sem device. Android/iOS usam a c�mera nativa.

## 4. Orienta��o f�sica (`Hardware.ScreenRotation`)
Abstrai aceler�metro ? `TNeoCaptureRotation` (0/90/180/270), com:
- ignore quando o aparelho est� plano (mesa / face down);
- hysterese (default 35�);
- callback na main thread (`TThread.Queue`).

N�o altera preview nem Activity ? s� reporta orienta��o f�sica. Ideal com UI locked em portrait.

```pascal
uses NeoUI.Hardware, NeoUI.Interfaces, NeoUI.ScreenRotation;

Hardware.ScreenRotation
   .Hysteresis(35) // opcional
   .OnChanged(
      procedure(aRot: TNeoCaptureRotation)
      begin
         Widget.Camera('Cam').TargetRotation(aRot);
         // icones UI locked:
         // Widget.IconButton('Btn').Icon.Angle(
         //    BaseAngle + TNeoScreenRotation.CompensationAngle(aRot)).Done;
      end)
   .Start;

// Snapshot sob demanda:
LRot := Hardware.ScreenRotation.Current; // ou .Degrees ? 0/90/180/270

Hardware.ScreenRotation.Stop;
```

> ? Singleton: �ltimo `OnChanged` vence (mesmo padr�o do Accelerometer).
> ? `Start` reinicia em `crRotation0` e dispara o callback imediatamente.

## 5. Azimute da lente (`Hardware.CameraHeading`)
Fachada sobre `Magnetometer` + `ScreenRotation` + `Facing` (back/front).  
Retorna o **azimute da lente** em graus: **0 = Norte**, sentido hor�rio (0..360).

N�o calcula eixo de rodovia / sentido crescente ? isso � dom�nio do app.

```pascal
uses NeoUI.Hardware, NeoUI.Interfaces;

Hardware.CameraHeading
   .Facing.Back // default
   .OnChanged(
      procedure(aData: TNeoCameraHeadingData)
      begin
         // aData.Heading     ? lente vs Norte magn�tico
         // aData.TrueHeading ? Norte verdadeiro (se houver)
         // aData.Accuracy    ? incerteza em graus; < 0 = n�o confi�vel
         // aData.Rotation    ? posture (0/90/180/270)
         // aData.Facing      ? back/front
      end)
   .Start;

LAim := Hardware.CameraHeading.Current.Heading;
Hardware.CameraHeading.Stop;
```

`TNeoCameraHeadingData = record Heading, TrueHeading, Accuracy: Double; Rotation: TNeoCaptureRotation; Facing: TNeoCameraFacing; Timestamp: TDateTime; end;`

**`Accuracy` (graus de incerteza):**
- **iOS:** `CLHeading.headingAccuracy` (nativo)
- **Android:** mapeia `SENSOR_STATUS_*` ? ~10� (HIGH) / ~25� (MEDIUM) / ~45� (LOW) / `-1` (UNRELIABLE)

> ? MVP: `Start`/`Stop` assume uso exclusivo do Magnetometer/ScreenRotation (�ltimo `OnChanged` vence).
> ? Offsets de landscape/front podem precisar calibra��o fina no device (`NeoUI.CameraHeading.pas`).

## 6. Aceler�metro (`Hardware.Accelerometer` / `Services.Accelerometer`)
```pascal
Hardware.Accelerometer
   .OnChanged(
      procedure(aData: TNeoAccelerometerData)
      begin
         // aData.X / aData.Y / aData.Z (m/s�); aData.Pitch; aData.Roll
      end)
   .Start;   // .Stop para parar
```
`TNeoAccelerometerData = record X, Y, Z, Pitch, Roll: Double; Timestamp: TDateTime; end;`

> ? � `.OnChanged(TProc<TNeoAccelerometerData>)`, n�o `.OnChange(x,y,z)`.
> Prefira `Hardware.ScreenRotation` quando s� precisa de 0/90/180/270.
> No NeoRoute use `Hardware.Accelerometer`; na facade antiga da docs, `Services.Accelerometer` � o equivalente.

## 7. Girosc�pio (`Services.Gyroscope`)
```pascal
Services.Gyroscope
   .OnChanged(
      procedure(const aData: TNeoGyroscopeData)
      begin
         // aData.X / aData.Y / aData.Z (rad/s)
      end)
   .Start;
```
`TNeoGyroscopeData = record X, Y, Z: Double; Timestamp: TDateTime; end;`

## 8. Magnet�metro / B�ssola (`Services.Magnetometer`)
```pascal
Services.Magnetometer
   .OnChanged(
      procedure(const aData: TNeoMagnetometerData)
      begin
         // aData.Heading (norte magn�tico 0..359); aData.TrueHeading
      end)
   .Start;
```
`TNeoMagnetometerData = record X, Y, Z, Heading, TrueHeading, Accuracy: Double; Timestamp: TDateTime; end;`

`Accuracy`: incerteza em graus; **&lt; 0** = n�o confi�vel. No Android vem do `SENSOR_STATUS_*` (HIGH?10� / MEDIUM?25� / LOW?45� / UNRELIABLE=?1).

> Para um indicador visual de b�ssola, h� tamb�m `Widget.Compass`.
> Prefira `Hardware.CameraHeading` quando o alvo � a **lente da c�mera** (com corre��o portrait/landscape/front).

## 9. Conectividade (`Hardware.Internet`)

Monitora online/offline e o tipo de conex�o. Callbacks na main thread. Em `Start`, emite o estado atual uma vez.

```pascal
uses NeoUI.Hardware, NeoUI.Interfaces;

Hardware.Internet
   .OnOnline (procedure begin { rede dispon�vel } end)
   .OnOffline(procedure begin { sem rede } end)
   .Start;

if Hardware.Internet.IsOnline then ...
case Hardware.Internet.ConnectionKind of  // ckNone, ckWifi, ckCellular, ckEthernet
   ckWifi: ...
end;
if Hardware.Internet.IsWifi then ...
if Hardware.Internet.IsCellular then ...
if Hardware.Internet.IsCable then ...   // alias de IsEthernet
```

Android: declare `ACCESS_NETWORK_STATE` no manifesto do app.

## 10. Tempo confi�vel (`Hardware.TrustedTime`)

Sincroniza UTC via cat�logo embutido (SNTP: Google, Cloudflare, NIST, pool.ntp.org, ntp.br; HTTP WorldTimeAPI como fallback). Depois do sync, a hora avan�a com rel�gio **monot�nico** (continua em background); s� l� a internet de novo se houver interrup��o (offline?online, processo reiniciado, sync falhou).

```pascal
Hardware.TrustedTime
   .Prefer.Brasil              // opcional — tenta este primeiro
   .AutoFailover(True)         // default True ? percorre a lista se um falhar
   .OnSynced(procedure begin ... end)
   .OnFailed(procedure begin ... end)
   .Start;                     // escuta Hardware.Internet.OnOnline

{ Now/UtcNow NUNCA caem no rel�gio do SO: se not IsSynced, retornam 0. }
if Hardware.TrustedTime.IsSynced then
   LWhen := Hardware.TrustedTime.Now
else
   { tempo ainda n�o verificado ? pol�tica do app };

{ Ou de forma expl�cita: }
if Hardware.TrustedTime.TryNow(LWhen) then
   ...
```

`SyncNow` for�a nova leitura. `OnTick` (opcional) notifica ~1 Hz com `Now` verificado ? n�o usa a rede; s� dispara se `IsSynced`.

## 11. Bateria (`Hardware.Power`)

```pascal
Hardware.Power
   .OnChanged(
      procedure(const aInfo: TNeoPowerInfo)
      begin
         // aInfo.Level 0..1; aInfo.State; aInfo.IsCharging
      end)
   .Start;

if Hardware.Power.IsCharging then ...
LLevel := Hardware.Power.Level;
```

`TNeoBatteryState = (bsUnknown, bsUnplugged, bsCharging, bsFull)`.

## 11b. Bluetooth Classic / SPP (`Hardware.Bluetooth`)

Serial Bluetooth (RFCOMM) para dispositivos emparelhados — base do Garmin GLO no AuditVia. **Android** implementado; iOS/Windows são stubs.

```pascal
uses NeoUI.Hardware, NeoUI.Interfaces;

Hardware.Bluetooth
   .RequestPermissions
   .OnStateChanged(
      procedure(aState: TNeoBluetoothState)
      begin
         // btsDisconnected / btsConnecting / btsConnected / btsError
      end)
   .OnLine(
      procedure(const aLine: String)
      begin
         // linhas NMEA etc.
      end)
   .OnBondedChanged(
      procedure
      begin
         // Android: pareamento novo ou ACL conectado (GLO ligado com o app aberto)
      end)
   .Start;

LDevs := Hardware.Bluetooth.GetBondedDevices; // Name, Address, Bonded
Hardware.Bluetooth.Connect(LDevs[0].Address);
Hardware.Bluetooth.Disconnect;
```

Emparelhamento continua nas Configurações do SO; o app só lista bonded e conecta.

## 12. Tela (`Hardware.Display`)

```pascal
Hardware.Display
   .OnScreenOff(procedure begin { pausar preview c�mera } end)
   .OnScreenOn (procedure begin { retomar } end)
   .Start;

if Hardware.Display.IsScreenOn then ...
```

No **iOS/Windows**, `IsScreenOn` reflete app **Active** vs background/inactive (n�o h� API est�vel de ?tela apagada? pura no iOS). No **Android**, usa `PowerManager.isInteractive`.

## 13. T�rmico (`Hardware.Thermal`)

```pascal
Hardware.Thermal
   .OnChanged(
      procedure(const aState: TNeoThermalState)
      begin
         if aState >= tsSerious then
            { reduzir qualidade foto/v�deo };
      end)
   .Start;
```

`TNeoThermalState = (tsNominal, tsFair, tsSerious, tsCritical)`.  
**Windows:** sempre `tsNominal` (stub ? sem API t�rmica m�vel equivalente).

## 14. Media players (`Widget.VideoPlayer` / `Widget.AudioPlayer` / `Hardware.MediaPlayer`)

Stacks nativas: **Android** `MediaPlayer` + SurfaceView, **iOS** `AVPlayer` + AVPlayerLayer, **Windows** MCI (arquivo local; HTTP best-effort).

### Contrato fluente

```pascal
Widget.VideoPlayer
   .AutoPlay(True)          // flag; Play ao ficar Ready/Prepared
   .Source(LPathOrUrl)      // path local, file://, http(s); Android tambem content:
   .Loop(True)
   .Volume(0.8)             // 0..1
   .OnStateChanged(...)
   .OnProgress(procedure(Pos, Dur: Int64) begin end)  // ms
   .OnEnded(...)
   .OnError(...);

// Controle: .Play / .Pause / .Stop / .Seek(ms)
```

`Widget.AudioPlayer`: mesmo contrato; permanece invisivel (engine). Use `Widget.MediaControl.Bind(player)` para UI Play/Pause/Stop.

### MediaControl (barra de transporte)

Herda `TNeoWidget` (Background / Border / Shadow / Theme). Botões circulares por padrão; Play em accent.

**Play/Pause** é um único botão: o ícone alterna (`play` ↔ `pause`) no clique e com `Bind` via `OnStateChanged`. `ShowPause` é alias de `ShowPlay`.

```pascal
Widget.MediaControl
   .ShowPlay
   .ShowStop
   .Background.Color($E6FFFFFF).CornerRadius(28).Done
   .ButtonsStyle
      .Circle
      .Size(44)
      .Gap(10)
      .Icon.Color($FF4A5568).Done
      .Background.Color($FFFFFFFF).Done
      .Done
   .ButtonStyle.Play
      .Size(52)
      .Background.Color($FF2B6CB0).Done
      .Icon.Color($FFFFFFFF).Done
      .Done
   .Bind(Widget.VideoPlayer('StageVideo'));
```

Também: `.Buttons.Play.Stop.SkipBack.SkipForward.Done` (lote; `.Pause` vira o toggle Play), `.Orientation.Horizontal` / `.Vertical`, `ButtonGap`, `ContentPadding`, `WaveArea` / `WaveActive`.

`Hardware.MediaPlayer`: facade `INeoMediaPlayer` (audio, sem surface).

### AudioWaveform (`Widget.AudioWaveform`)

Barras de amplitude + scrub. Fonte: `NeoUI.AudioWaveform.pas`.

```pascal
Widget.AudioWaveform
   .Source(LPath)                 // WAV (PCM) analisa amostras; outros: visual aproximado
   .ProgressPercent(0.35)         // 0..1
   // ou .Progress(CurrentMs, TotalMs)
   .ActiveColor($FF1E90FF)
   .InactiveColor($FFCCCCCC)
   .ShowScrubber(True)
   .OnSeek(procedure(aPct: Single) begin end)
   .Align.Client;
```

Também: `.WaveformData([...])`, `.BarWidth` / `.BarGap` / `.BarRadius` / `.MinBarHeight`, `.ScrubberColor`, `.OnProgressChanged`.

### VoiceNotePlayer (`Widget.VoiceNotePlayer`)

Composto: botão play/pause + `AudioWaveform` + pill de velocidade (0.5x…2x via `Widget.Hint`). Fonte: `NeoUI.VoiceNotePlayer.pas`.

```pascal
Widget.VoiceNotePlayer
   .Source(LAudioPath)
   .EnableSpeedControl(True)
   .PlaybackSpeed(1.0)
   .ActiveColor($FF1E90FF)
   .OnPlay(procedure begin end)
   .OnPause(procedure begin end)
   .OnEnded(procedure begin end)
   .Align.Top
   .Height(56);
```

API: `.Play` / `.Pause` / `.Stop` / `.Seek(ms)` / `.SelectSpeed(rate)`.  
Propriedades: `.Waveform`, `.Player`, `.State`, `.CurrentSpeed`.

### Lifecycle / Z-order

- Hide / `SetNativeVisible(False)` ? Pause (resume no show se pausado pelo lifecycle).
- Video mobile: hole nativo + `BringNativeToFront` / `SendNativeToBack`.
- Windows: child HWND; `BringNativeToFront` via `SetWindowPos`.

### Limites

| Plataforma | Local | HTTP(S) | Notas |
|---|---|---|---|
| Android / iOS | Sim | Sim (rede ok) | Surface/layer; audio focus (Android) / AVAudioSession Playback (iOS) |
| Windows (MCI) | Sim | Best-effort | Sem Media Foundation nesta fase; volume `setaudio` soft-fail em alguns codecs |

Fake camera Windows grava **MJPEG `.avi`** + companion **`*_thumb.jpg`** (1º frame). Device Android/iOS: após gravar, `TNeoMediaPaths.ExtractVideoThumbnail` gera o mesmo companion. Helper: `TNeoMediaPaths.VideoThumbPath(video) → …_thumb.jpg`.

Draft/NeoRoute copia o thumb junto com o vídeo; `ShowMedia` usa o carousel multimídia (foto/vídeo/áudio) com play no palco via `MediaControl`.

### Matriz de aceite (campo)

**Audio** (`.m4a` / `.mp3` / `.wav` local) — Android / iOS / Windows: Source → AutoPlay → Pause → Seek → Play → Ended / Loop.

**Video** (H.264 `.mp4` de device) — Android / iOS: surface visivel, hole ok, AutoPlay, Ended, hide pausa. Windows: MCI abre e toca; AutoPlay; Ended.

**Video fake Windows** (`.avi` MJPEG) — Record no AppCamera → card com thumb → ShowMedia toca.

**Erros** — URI invalida → OnError; sem crash no Destroy durante Play.

**Convivencia** — Preview com mapa/camera no app; Z-order sem tela preta permanente.

## 15. SpeechRecognizer (`Hardware.SpeechRecognizer`) — STT

Voz → texto **headless** (sem UI do SO). Não usa `Hardware.AudioRecorder` (arquivo MediaRecorder).

Stacks: **Android** `android.speech.SpeechRecognizer` + `RecognitionListener`; **iOS** `SFSpeechRecognizer` + `AVAudioEngine`; **Windows** mock (texto simulado).

```pascal
uses NeoUI.Hardware, NeoUI.Interfaces;

Hardware.SpeechRecognizer
   .Language('pt-BR')
   .Continuous(False)   // True = reinicia sessão após final/timeout
   .OnTranscription(
      procedure(const aText: string; aIsFinal: Boolean)
      begin
         // parcial (False) ou final (True)
      end)
   .OnError(procedure(const aMsg: string) begin end)
   .OnRMS(procedure(const aRms: Single) begin end)  // opcional (nível do mic)
   .Start;

// .Stop / .Cancel / .Pause / .Resume ; .IsListening
```

### Permissões / entitlements (app consumidor, ex. NeoRoute)

| Plataforma | Requisito |
|---|---|
| Android | `RECORD_AUDIO` (já comum no app) |
| iOS | Entitlement **Speech Recognition**; Info.plist: `NSSpeechRecognitionUsageDescription`, `NSMicrophoneUsageDescription` |
| Windows | Mock — sem mic real |

## 16. TextToSpeech (`Hardware.TextToSpeech`) — TTS

Texto → voz. Facade fluent + providers nativos.

Stacks: **Android** `android.speech.tts.TextToSpeech`; **iOS** `AVSpeechSynthesizer`; **Windows** stub (`OnStart` → `OnDone` imediato).

```pascal
Hardware.TextToSpeech
   .Language('pt-BR')
   .Rate(1.0)    // 1.0 = normal
   .Pitch(1.0)
   .OnStart(procedure begin end)
   .OnDone(procedure begin end)
   .OnError(procedure(const aMsg: string) begin end)
   .Speak('Olá, NeoRoute');

// .Stop ; .IsSpeaking
```

iOS TTS não exige entitlement extra (usa vozes do sistema). Android usa o engine TTS instalado no device.
