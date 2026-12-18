# Mapas (`Widget.Map` → `TNeoMapView`)

O NeoUI integra mapas nativos (Google Maps no Android, MapKit no iOS) por meio de um widget único e fluente. Markers, polylines, polígonos e círculos são criados por builders; a câmera e os gestos têm API própria.

> Fonte de verdade: `NeoUI.Map.pas`, `NeoUI.Maps.Marker.pas`, `NeoUI.MapCoordenate.pas` + uso real extenso em `uMainFrame.pas`.

## 1. Criando e configurando o mapa
```pascal
uses NeoUI.Widget, NeoUI.Interfaces;

Widget.Map('MainMap')
   .ShowCompass
   .ShowUserLocation
   .AnimationLinear                 // AnimationNative | AnimationLinear
   .Zoom(15)
   .AllowScroll
   .AllowZoom
   .AllowTilt
   .AllowRotate
   .CornerRadius(24)
   .Margins(12)
   .Align.Client
   .OnMapReady(IniciarApp)
   .OnCameraMove(CameraMove)
   .OnCameraIdle(
      procedure(aSender: TObject)
      begin
         AtualizaDadosMapa;
      end);
```

### Tipo de mapa
`MapTypeNormal` | `MapTypeSatellite` | `MapTypeHybrid` | `MapTypeTerrain` | `MapTypeNone`.

```pascal
Widget.Map('MainMap').MapTypeSatellite;
```

> ❗ É `MapTypeNormal` etc. (não `LayerType`). O enum `TNeoMapType = (None=0, Normal=1, Satellite=2, Hybrid=3, Terrain=4)` existe para mapeamento por índice.

## 2. Câmera e posição
- `Location(coord, aAnimate=False, aDuration=600)` ou `Location(lat, lng, aAnimate, aDuration)`
- `Zoom(valor, aAnimate=False, aDuration=600)`, `Tilt(graus)`, `Bearing(graus)`
- Leitura: `PropLocation: TNeoMapCoordinate`, `PropZoom: Single`, `GetCurrentCoordinate`, `GetMinZoomLevel`/`GetMaxZoomLevel`, `IsReady`.

```pascal
Widget.Map('MainMap').Location(FLocal.Coordinate, True);   // anima até a coordenada
var LZoom := Widget.Map('MainMap').PropZoom;
```

## 3. Gestos e camadas
Gestos (aceitam Boolean opcional): `AllowZoom`, `AllowTilt`, `AllowScroll`, `AllowRotate`.
Camadas/UI: `ShowZoom`, `ShowCompass`, `ShowMyLocation`, `ShowTraffic`, `ShowBuildings`, `ShowPOI`, `ShowUserLocation`, `FollowWithHeading`.

```pascal
Widget.Map('MainMap').AllowScroll(False).AllowZoom(False);  // trava durante navegação
```

## 4. Indicador central (marcador fixo no centro)
Ideal para apps de navegação (o "carrinho" no centro).
```pascal
Widget.Map('MainMap')
   .CenterIndicator
      .ImageName('car.png')
      .ImageSize(48, 48)
      .RotationAngle(0)
      .Text.Font.Size(12).Color($FF000000).Done.Done   // texto opcional sob o indicador
      .Done;

// Ler/atualizar:
Widget.Map('MainMap').CenterIndicator.ImageName('mark.png').ImageSize(32, 32).Done;
var LImg := Widget.Map('MainMap').PropCenterIndicatorImage;
```

## 5. Polylines (linhas)
Use o builder `CreatePolyline` e feche com `.Done`.
```pascal
Widget.Map('MainMap').CreatePolyline
   .Name('Rota')
   .Color($FF2196F3)
   .Stroke(6)
   .AddPoint(-23.55, -46.63)              // lat, lng
   .AddPoint(LResult.SnapCoordinate)      // ou um TNeoMapCoordinate
   .AddPointArray(LArrayDeCoordenadas)    // ou um array inteiro
   .AdaptiveStroke(True)
   .Done;

Widget.Map('MainMap').RemovePolylineByName('Rota');
Widget.Map('MainMap').ClearPolylines;
```

## 6. Círculos
```pascal
Widget.Map('MainMap').CreateCircle
   .Name('Raio')
   .Center(LResult.SnapCoordinate)
   .Radius(50)               // metros
   .FillColor($332196F3)
   .StrokeColor($FF2196F3)
   .StrokeWidth(2)
   .Done;

Widget.Map('MainMap').RemoveCircleByName('Raio');
```

## 7. Polígonos
```pascal
Widget.Map('MainMap').CreatePolygon
   .Name('Area')
   .FillColor($3300FF00)
   .StrokeColor($FF00AA00)
   .StrokeWidth(2)
   .AddPointArray(LArrayDeCoordenadas)
   .AddHole(LBuraco)        // opcional
   .Done;
```

## 8. Marcadores com widget customizado
`AddMarker(lat, lon, aWidget, aName)` carimba qualquer widget NeoUI como marcador (pin custom).
```pascal
Widget.Map('MainMap').AddMarker(-23.55, -46.63,
   Widget.IconButton.Icon.Name('map-marker').Color($FFE53935).Done,
   'Pin1');

Widget.Map('MainMap').RemoveMarkerByName('Pin1');
Widget.Map('MainMap').ClearMarkers;
```

## 9. Eventos
- `OnMapReady(TProc)` — mapa pronto (crie overlays aqui).
- `OnMapClick(TProc<TNeoMapCoordinate>)`
- `OnMarkerClick` / `OnPolylineClick` / `OnPolygonClick` / `OnCircleClick` (todos `TProc<String>` com o nome).
- `OnCameraMove` / `OnCameraIdle` / `OnCameraChanged` (overloads `TProc` e `TProc<TObject>`).
- `OnLinearAnimateFinish(TProc)` — fim da animação linear de câmera.

## 10. Botões de zoom customizados
```pascal
Widget.Map('MainMap').ZoomButtons
   .Bg($CCFFFFFF).IconColor($FF4285F4).Radius(12)
   .Vertical(True).Size(48)
   .VAlign.Trailing.HAlign.Trailing
   .Done;
```

## 11. Exibir coordenadas formatadas (`Widget.MapCoordenate`)
Widget de texto que exibe uma coordenada em formatos geográficos.
```pascal
Widget.MapCoordenate('GPSCoordenadas')
   .Coordinate(FLocal.Coordinate)
   .DecimalDegrees                    // DegreesMinutesSeconds | DegreesDecimalMinutes
   .Text.Font.Size(12).Color($FF1E293B).Weight.SemiBold.Done.Done
   .Align.Right;
```

## Observação sobre threads
Cálculos pesados (rotas, snapping) devem rodar em `TNeoThreads.AddTask`, e toda atualização do mapa/overlays deve ser feita dentro de `TThread.Synchronize`. Veja `07_threads.md` e o `uMainFrame.pas`.
