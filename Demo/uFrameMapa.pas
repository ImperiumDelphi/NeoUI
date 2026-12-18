Unit uFrameMapa;

{ Sub-frame do Mapa NeoUI:
  - Sem TitleBar do form (TitleBar.Visible(False))
  - Pan (AllowScroll), Zoom por gesto e botões de Zoom customizados (ZoomButtons)
  - Localização real via GPS (Hardware.Location) com fallback imediato
  - Pins customizados NeoUI (Widget.MapMarker) espalhados aleatoriamente em raio de 10 km
    a cada exibição do frame (limpando e recriando no DoShow). }

Interface

Uses
   NeoUI.Interfaces,
   NeoUI.FrameBase;

Type
   TFrameMapa = Class(TNeoFrameBase)
   Private
      FUserLat    : Double;
      FUserLon    : Double;
      FGpsApplied : Boolean;
      Procedure PopulateRandomPins(Const aCenterLat, aCenterLon : Double; Const aAnimate : Boolean);
      Procedure ReshufflePins;
      Procedure HandleGpsLocation(aData : TNeoLocationData);
   Protected
      Procedure DoShow; Override;
      Procedure DoHide; Override;
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Math,
   FMX.Types,
   NeoUI.CoreControl,
   NeoUI.Layouts,
   NeoUI.Buttons,
   NeoUI.Dialogs,
   NeoUI.Hardware,
   NeoUI.Location,
   NeoUI.Maps.Marker,
   NeoUI.Widget,
   NeoUI.FrameManager;

Const
   C_FALLBACK_LAT = -23.5505;
   C_FALLBACK_LON = -46.6333;
   C_RADIUS_KM    = 10.0;

Constructor TFrameMapa.Create;
Begin
Inherited Create;
UseTheme(True);
Role.Main;
Panel.Main;
TitleBar.Visible(False).Done;

FUserLat    := C_FALLBACK_LAT;
FUserLon    := C_FALLBACK_LON;
FGpsApplied := False;

Children([
   Widget.Layout.Simple
      .Role.Primary
      .Align.Top
      .Height(56)
      .Children([
         Widget.IconButton
            .Icon.Name('ArrowLeft').Size(0.55).Done
            .ClickClose('Mapa')
            .Align.Left
            .Width(48)
            .Margins(6, 4, 4, 4),
         Widget.Text('MapTitleTxt')
            .Text.Font.Size(14.5).Weight.Bold.Done.Done
            .Caption('Mapa GPS · Buscando localização...')
            .Align.Client
            .Margins(6, 17, 6, 8),
         Widget.IconButton
            .Icon.Name('Refresh').Size(0.50).Done
            .OnClick(ReshufflePins)
            .Role.Accent
            .Align.Right
            .Width(46)
            .Margins(4, 6, 8, 6)
      ]),
   Widget.Map('DemoMap')
      .MapTypeNormal
      .AllowScroll(True)
      .AllowZoom(True)
      .AllowRotate(True)
      .AllowTilt(True)
      .ShowUserLocation(True)
      .ShowMyLocation(True)
      .ShowCompass(True)
      .ZoomButtons
         .Vertical(True)
         .HAlign.Trailing
         .VAlign.Trailing
         .Margins(0, 0, 14, 22)
         .Size(46)
         .Done
      .OnMarkerClick(Procedure(aName : String)
         Begin
         Dialogs.ShowMessage
            .Title('Pin NeoUI')
            .Text(aName)
            .Show;
         End)
      .Align.Client
]);
End;

Procedure TFrameMapa.PopulateRandomPins(Const aCenterLat, aCenterLon : Double; Const aAnimate : Boolean);
Type
   TPinSpec = Record
      Title : String;
      Kind  : TNeoMapMarkerType;
      Color : TAlphaColor;
      Badge : String;
   End;
Const
   C_PINS : Array[0..7] Of TPinSpec = (
      (Title: 'Equipe de Manutenção';  Kind: TNeoMapMarkerType.Maintenance; Color: $FF1E3A5F; Badge: '2'),
      (Title: 'Ocorrência Viária';     Kind: TNeoMapMarkerType.Accident;    Color: $FFEF4444; Badge: '!'),
      (Title: 'Ponto de Alagamento';   Kind: TNeoMapMarkerType.Flood;       Color: $FF0EA5E9; Badge: ''),
      (Title: 'Buraco na Via';         Kind: TNeoMapMarkerType.Pothole;     Color: $FFF59E0B; Badge: ''),
      (Title: 'Fauna na Pista';        Kind: TNeoMapMarkerType.Fauna;       Color: $FF10B981; Badge: ''),
      (Title: 'Via Interditada';       Kind: TNeoMapMarkerType.RoadClosed;  Color: $FFF97316; Badge: 'X'),
      (Title: 'Registro Fotográfico';  Kind: TNeoMapMarkerType.Photo;       Color: $FF8B5CF6; Badge: '3'),
      (Title: 'Risco de Deslizamento'; Kind: TNeoMapMarkerType.Landslide;   Color: $FFB45309; Badge: '')
   );
Var
   Li      : Integer;
   LDistKm : Double;
   LAngle  : Double;
   LCosLat : Double;
   LLat    : Double;
   LLon    : Double;
   LMarker : TNeoMapMarkerWidget;
   LLabel  : String;
Begin
Widget.Map('DemoMap').ClearMarkers.ClearCircles;

{ Círculo sutil indicando o raio de 10 km ao redor do usuário }
Widget.Map('DemoMap').CreateCircle
   .Name('Raio10Km')
   .Center(aCenterLat, aCenterLon)
   .Radius(C_RADIUS_KM * 1000.0)
   .FillColor($121E3A5F)
   .StrokeColor($661E3A5F)
   .Thickness(1.5)
   .Done;

{ Pin central do usuário }
Widget.Map('DemoMap').AddMarker(
   aCenterLat, aCenterLon,
   Widget.MapMarker
      .MarkerHome
      .MarkerColor($FF2563EB)
      .IconColor(TAlphaColors.White)
      .Pulsate(True),
   Format('Sua localização (%.4f, %.4f)', [aCenterLat, aCenterLon]));

{ Pins customizados espalhados aleatoriamente em um raio de até 10 km }
LCosLat := Max(0.05, Cos(DegToRad(aCenterLat)));
For Li := 0 To High(C_PINS) Do
   Begin
   LDistKm := 0.8 + (C_RADIUS_KM - 0.8) * Sqrt(Random);
   LAngle  := Random * 2.0 * Pi;
   LLat    := aCenterLat + (LDistKm * Cos(LAngle)) / 111.32;
   LLon    := aCenterLon + (LDistKm * Sin(LAngle)) / (111.32 * LCosLat);

   LMarker := Widget.MapMarker
      .MarkerColor(C_PINS[Li].Color)
      .IconColor(TAlphaColors.White);

   Case C_PINS[Li].Kind Of
      TNeoMapMarkerType.Maintenance: LMarker.MarkerMaintenance;
      TNeoMapMarkerType.Accident:    LMarker.MarkerAccident;
      TNeoMapMarkerType.Flood:       LMarker.MarkerFlood;
      TNeoMapMarkerType.Pothole:     LMarker.MarkerPothole;
      TNeoMapMarkerType.Fauna:       LMarker.MarkerFauna;
      TNeoMapMarkerType.RoadClosed:  LMarker.MarkerRoadClosed;
      TNeoMapMarkerType.Photo:       LMarker.MarkerPhoto;
      TNeoMapMarkerType.Landslide:   LMarker.MarkerLandslide;
   Else
      LMarker.MarkerSimple;
      End;

   If C_PINS[Li].Badge <> '' Then
      LMarker.Badge.Value(C_PINS[Li].Badge).Color($FF0F172A).Done;

   LLabel := Format('%s · %.1f km de você', [C_PINS[Li].Title, LDistKm]);
   Widget.Map('DemoMap').AddMarker(LLat, LLon, LMarker, LLabel);
   End;

Widget.Map('DemoMap').Location(aCenterLat, aCenterLon, aAnimate, 450).Zoom(11.3, aAnimate, 450);
End;

Procedure TFrameMapa.ReshufflePins;
Begin
Randomize;
PopulateRandomPins(FUserLat, FUserLon, True);
End;

Procedure TFrameMapa.HandleGpsLocation(aData : TNeoLocationData);
Var
   LLat : Double;
   LLon : Double;
Begin
LLat := aData.Coordinate.Latitude;
LLon := aData.Coordinate.Longitude;
If (Abs(LLat) < 0.0001) And (Abs(LLon) < 0.0001) Then
   Exit;

FUserLat := LLat;
FUserLon := LLon;

Widget.Text('MapTitleTxt').Caption(Format('Mapa GPS (%.4f, %.4f)', [FUserLat, FUserLon]));

If Not FGpsApplied Then
   Begin
   FGpsApplied := True;
   PopulateRandomPins(FUserLat, FUserLon, True);
   End;
End;

Procedure TFrameMapa.DoShow;
Var
   LLast : TNeoLocationData;
Begin
Inherited;
Randomize;
FGpsApplied := False;

LLast := Hardware.Location.LastPosition;
If (Abs(LLast.Coordinate.Latitude) > 0.0001) Or (Abs(LLast.Coordinate.Longitude) > 0.0001) Then
   Begin
   FUserLat    := LLast.Coordinate.Latitude;
   FUserLon    := LLast.Coordinate.Longitude;
   FGpsApplied := True;
   Widget.Text('MapTitleTxt').Caption(Format('Mapa GPS (%.4f, %.4f)', [FUserLat, FUserLon]));
   End
Else
   Begin
   FUserLat := C_FALLBACK_LAT;
   FUserLon := C_FALLBACK_LON;
   Widget.Text('MapTitleTxt').Caption('Mapa GPS · Aguardando sinal...');
   End;

PopulateRandomPins(FUserLat, FUserLon, False);

Hardware.Location
   .HighAccuracy
   .Interval(2000)
   .DistanceFilter(10)
   .OnLocationChanged(
      Procedure(aData : TNeoLocationData)
      Begin
      HandleGpsLocation(aData);
      End)
   .RequestPermissions
   .Start;
End;

Procedure TFrameMapa.DoHide;
Begin
Hardware.Location.Stop;
Inherited;
End;

Initialization
TNeoFrameManager.Register('Mapa', TFrameMapa);

End.
