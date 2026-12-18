unit NeoUI.Maps.Provider;

{$SCOPEDENUMS ON}

interface

uses
   System.Types,
   System.Classes,
   System.UITypes,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.CoreControl;

type
   TNeoMapMirrorRecord = record
      Latitude  : Double;
      Longitude : Double;
      Bitmap    : TBitmap;
      AnchorX   : Single;
      AnchorY   : Single;
   end;

   TNeoMapCorners = Record
      TL : Single;
      TR : Single;
      BR : Single;
      BL : Single;
      Procedure SetAll(const aValue : Single);
      Function  HasCorners          : Boolean;
   End;

   { Record que encapsula todo o estado do mapa para envio em lote ao JNI/OS }
   TNeoMapState = Record
      Location       : TNeoMapCoordinate;
      Zoom           : Single;
      Tilt           : Single;
      Bearing        : Single;
      MapType        : TNeoMapType;
      ControlOptions : TNeoMapControlOptions;
      GestureOptions : TNeoMapGestureOptions;
      LayerOptions   : TNeoMapLayerOptions;
      Visible        : Boolean;
      Animate        : Boolean;
      Duration       : Integer;
      Polylines      : TArray<TNeoMapPolyline>;
      Polygons       : TArray<TNeoMapPolygon>;
      Circles        : TArray<TNeoMapCircle>;
      GroundOverlays : TArray<TNeoMapGroundOverlay>;
      Padding        : TRectF;
      Corners        : TNeoMapCorners;
   End;

   { Classe base abstrata para os provedores nativos (Android/iOS) }
   TNeoMapProvider = class abstract(TObject, IInterface)
   protected
      { IInterface }
      function QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
      function _AddRef: Integer; stdcall;
      function _Release: Integer; stdcall;
   public
      constructor Create; virtual;
      destructor  Destroy; override;
      { Inicialização física do componente na plataforma }
      procedure Setup(const aControl: TNeoCoreControl); virtual; abstract;
      { Sincronização de coordenadas e dimensões }
      procedure UpdateBounds(const aRect: TRectF; const aStatusBarHeight: Single); virtual; abstract;
      { Aplicação de todo o estado configurado no componente }
      procedure SyncState(const aState: TNeoMapState); virtual; abstract;
      { Controle de visibilidade nativa }
      procedure SetVisible(const aValue: Boolean); virtual; abstract;
      procedure UpdatePolylineStyle(const aIndex: Integer; const aColor: TAlphaColor; const aStroke: Single); virtual; abstract;
      procedure UpdatePolygonStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single); virtual; abstract;
      procedure UpdateCircleStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single; const aRadius: Double); virtual; abstract;
      procedure UpdateGroundOverlayStyle(const aIndex: Integer; const aOpacity, aBearing: Single); virtual; abstract;
      procedure SetPadding(const aL, aT, aR, aB: Single); virtual; abstract;
      { Interrupção brusca de animações em curso }
      procedure CancelAnimations; virtual; abstract;
      { Projeção de coordenadas }
      function LatLngToPoint(const aCoord: TNeoMapCoordinate): TPointF; virtual; abstract;
      function PointToLatLng(const aPoint: TPointF): TNeoMapCoordinate; virtual; abstract;
      function GetMinZoomLevel: Single; virtual; abstract;
      function GetMaxZoomLevel: Single; virtual; abstract;
      { Leitura ao vivo da posição da câmera nativa (responde durante drag) }
      function GetCurrentCoordinate: TNeoMapCoordinate; virtual;
      function GetCurrentZoom: Single; virtual;
      function GetCurrentTilt: Single; virtual;
      function GetCurrentBearing: Single; virtual;
      { Mirror Markers }
      procedure CreateMirrorMarkers(const aMarkers: TArray<TNeoMapMirrorRecord>); virtual; abstract;
      procedure DestroyMirrorMarkers; virtual; abstract;
      { Overlay individual — Polylines }
      procedure AddNativePolyline(const aLine: TNeoMapPolyline); virtual; abstract;
      procedure AddNativeStatelessPolyline(const aLine: TNeoMapPolyline); virtual; abstract;
      procedure RemoveNativePolyline(const aIndex: Integer); virtual; abstract;
      procedure ClearNativePolylines; virtual; abstract;
      procedure ClearNativeStatelessPolylines; virtual; abstract;
      { Overlay individual — Polygons }
      procedure AddNativePolygon(const aPoly: TNeoMapPolygon); virtual; abstract;
      procedure RemoveNativePolygon(const aIndex: Integer); virtual; abstract;
      procedure ClearNativePolygons; virtual; abstract;
      { Overlay individual — Circles }
      procedure AddNativeCircle(const aCircle: TNeoMapCircle); virtual; abstract;
      procedure RemoveNativeCircle(const aIndex: Integer); virtual; abstract;
      procedure ClearNativeCircles; virtual; abstract;
      { Sync granular }
      procedure SyncCamera(const aLocation: TNeoMapCoordinate;
         const aZoom, aTilt, aBearing: Single;
         const aAnimate: Boolean; const aDuration: Integer); virtual; abstract;
      procedure SyncCameraLocation(const aLocation: TNeoMapCoordinate); virtual; abstract;
      procedure SyncCameraAttitude(const aAnchor: TNeoMapCoordinate;
         const aZoom, aTilt, aBearing: Single;
         const aAnimate: Boolean; const aDuration: Integer); virtual; abstract;
      procedure SyncSettings(const aMapType: TNeoMapType;
         const aControl: TNeoMapControlOptions;
         const aGesture: TNeoMapGestureOptions;
         const aLayer: TNeoMapLayerOptions;
         const aPadding: TRectF); virtual; abstract;
      Procedure SyncCorners(const aTL, aTR, aBR, aBL : Single); Virtual; Abstract;
   end;

implementation

{ TNeoMapProvider }

constructor TNeoMapProvider.Create;
begin
inherited;
end;

destructor TNeoMapProvider.Destroy;
begin
inherited;
end;

Function TNeoMapProvider.QueryInterface(const IID: TGUID; out Obj): HResult;
Begin
If GetInterface(IID, Obj) Then
   Result := 0
Else
   Result := HResult($80004002); // E_NOINTERFACE
End;

function TNeoMapProvider._AddRef: Integer;
begin
Result := -1;
end;

function TNeoMapProvider._Release: Integer;
begin
Result := -1;
end;

function TNeoMapProvider.GetCurrentCoordinate: TNeoMapCoordinate;
begin
Result := TNeoMapCoordinate.Zero; { Override no provider espec\u00edfico }
end;

function TNeoMapProvider.GetCurrentZoom: Single;
begin
Result := 1.0;
end;

function TNeoMapProvider.GetCurrentTilt: Single;
begin
Result := 0;
end;

function TNeoMapProvider.GetCurrentBearing: Single;
begin
Result := 0;
end;

{ TNeoMapCorners }

Procedure TNeoMapCorners.SetAll(const aValue : Single);
Begin
TL := aValue;
TR := aValue;
BR := aValue;
BL := aValue;
End;

Function TNeoMapCorners.HasCorners : Boolean;
Begin
Result := (TL > 0) Or (TR > 0) Or (BR > 0) Or (BL > 0);
End;

end.
