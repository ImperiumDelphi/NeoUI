unit NeoUI.Maps.Android;

interface

{$IFDEF ANDROID}

uses
  System.SysUtils, System.Types, System.Classes, System.UITypes, System.Math,
  System.Generics.Collections,
  Androidapi.JNIBridge,
  Androidapi.JNI.Location,
  Androidapi.JNI.Os,
  Androidapi.JNI.App,
  Androidapi.JNI.Widget,
  Androidapi.JNI.PlayServices,
  Androidapi.JNI.PlayServices.Maps,
  Androidapi.JNI.Embarcadero,
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.View,
  Androidapi.JNI.JavaTypes,
  Androidapi.Helpers,
  FMX.Helpers.Android,
  FMX.Types,
  FMX.Forms,
  FMX.Graphics,
  FMX.Surfaces,
  FMX.Platform.Android,
  NeoUI.TouchManager,
  NeoUI.NativeLayer,
  NeoUI.Interfaces,
  NeoUI.CoreControl,
  NeoUI.Maps.Provider;

type

  TNeoAndroidMapProvider = class(TNeoMapProvider, INeoNativeLifecycle, INeoNativeZOrderControl)
  private
    FMapView              : JMapViewWithGestures;
    FGoogleMap            : JGoogleMap;
    FLifecycleResumed     : Boolean;
    FContainer            : JFrameLayout;
    FJBundle              : JBundle;
    FMapReadyCallback     : JOnMapReadyCallback;
    FIsReady              : Boolean;
    FControl              : TNeoCoreControl;
    FOutlineProvider      : JViewOutlineProvider;
    { Cache } 
    FLastRect             : TRectF;
    FLastLocation         : TNeoMapCoordinate;
    FLastZoom             : Single;
    FLastTilt             : Single;
    FLastBearing          : Single;
    FLastControlOptions   : TNeoMapControlOptions;
    FLastLayerOptions     : TNeoMapLayerOptions;
    FLastMapType          : TNeoMapType;
    FNativePolylines      : TList<JPolyline>;
    FNativeStatelessPolylines : TList<JPolyline>;
    FLastPolylines        : TArray<TNeoMapPolyline>;
    FNativePolygons       : TList<JPolygon>;
    FLastPolygons         : TArray<TNeoMapPolygon>;
    FNativeCircles        : TList<JCircle>;
    FLastCircles          : TArray<TNeoMapCircle>;
    FNativeGroundOverlays : TList<JGroundOverlay>;
    FLastGroundOverlays   : TArray<TNeoMapGroundOverlay>;
    FLastPadding          : TRectF;
    FCameraMoveListener        : JGoogleMap_OnCameraMoveListener;
    FCameraIdleListener        : JGoogleMap_OnCameraIdleListener;
    FCameraMoveStartedListener : JGoogleMap_OnCameraMoveStartedListener;
    FMapClickListener          : JGoogleMap_OnMapClickListener;
    FMarkerClickListener       : JGoogleMap_OnMarkerClickListener;
    FPolylineClickListener     : JGoogleMap_OnPolylineClickListener;
    FPolygonClickListener      : JGoogleMap_OnPolygonClickListener;
    FCircleClickListener       : JGoogleMap_OnCircleClickListener;
    FGroundClickListener       : JGoogleMap_OnGroundOverlayClickListener;
    FMirrorMarkers             : TList<JMarker>;
    FMirrorBitmaps             : TList<JBitmap>;

    function CalculateAdaptiveWidth(const aThickness: Single; const aZoom: Single): Single;
    function AlphaColorToAndroidColor(const aColor: TAlphaColor): Integer;
  public
    constructor Create; override;
    destructor Destroy; override;

    procedure Setup       (const aControl: TNeoCoreControl); override;
    procedure UpdateBounds(const aRect: TRectF; const aStatusBarHeight: Single); override;
    procedure SyncState   (const aState: TNeoMapState); override;
    procedure SetVisible  (const aValue: Boolean); override;
    procedure UpdatePolylineStyle(const aIndex: Integer; const aColor: TAlphaColor; const aStroke: Single); override;
    procedure UpdatePolygonStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single); override;
    procedure UpdateCircleStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single; const aRadius: Double); override;
    procedure UpdateGroundOverlayStyle(const aIndex: Integer; const aOpacity, aBearing: Single); override;
    procedure SetPadding(const aL, aT, aR, aB: Single); override;
    procedure CancelAnimations; override;
    function LatLngToPoint(const aCoord: TNeoMapCoordinate): TPointF; override;
    function PointToLatLng(const aPoint: TPointF): TNeoMapCoordinate; override;
    function GetMinZoomLevel: Single; override;
    function GetMaxZoomLevel: Single; override;
    function GetCurrentCoordinate: TNeoMapCoordinate; override;
    function GetCurrentZoom: Single; override;
    function GetCurrentTilt: Single; override;
    function GetCurrentBearing: Single; override;
    procedure CreateMirrorMarkers(const aMarkers: TArray<TNeoMapMirrorRecord>); override;
    procedure DestroyMirrorMarkers; override;
    { Overlay individual }
    procedure AddNativePolyline(const aLine: TNeoMapPolyline); override;
    procedure AddNativeStatelessPolyline(const aLine: TNeoMapPolyline); override;
    procedure RemoveNativePolyline(const aIndex: Integer); override;
    procedure ClearNativePolylines; override;
    procedure ClearNativeStatelessPolylines; override;
    procedure AddNativePolygon(const aPoly: TNeoMapPolygon); override;
    procedure RemoveNativePolygon(const aIndex: Integer); override;
    procedure ClearNativePolygons; override;
    procedure AddNativeCircle(const aCircle: TNeoMapCircle); override;
    procedure RemoveNativeCircle(const aIndex: Integer); override;
    procedure ClearNativeCircles; override;
    { Sync granular }
    procedure SyncCamera(const aLocation: TNeoMapCoordinate; const aZoom, aTilt, aBearing: Single; const aAnimate: Boolean; const aDuration: Integer); override;
    procedure SyncCameraLocation(const aLocation: TNeoMapCoordinate); override;
    procedure SyncCameraAttitude(const aAnchor: TNeoMapCoordinate; const aZoom, aTilt, aBearing: Single; const aAnimate: Boolean; const aDuration: Integer); override;
    procedure SyncSettings(const aMapType: TNeoMapType; const aControl: TNeoMapControlOptions; const aGesture: TNeoMapGestureOptions; const aLayer: TNeoMapLayerOptions; const aPadding: TRectF); override;
    Procedure SyncCorners(const aTL, aTR, aBR, aBL : Single); Override;

    procedure OnMapReady(googleMap: JGoogleMap);

    { INeoNativeZOrderControl }
    Procedure BringNativeToFront;
    Procedure SendNativeToBack;

    procedure LowMemory;
    procedure Pause;
    procedure Resume;
    procedure RunInUIThread(const aProc: TThreadProcedure);
  end;

  TMapReadyCallback = class(TJavaLocal, JOnMapReadyCallback)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    procedure onMapReady(googleMap: JGoogleMap); cdecl;
  end;

  TCameraMoveListener = class(TJavaLocal, JGoogleMap_OnCameraMoveListener)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    procedure onCameraMove; cdecl;
  end;

  TCameraIdleListener = class(TJavaLocal, JGoogleMap_OnCameraIdleListener)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    procedure onCameraIdle; cdecl;
  end;

  TMapClickListener = class(TJavaLocal, JGoogleMap_OnMapClickListener)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    procedure onMapClick(point: JLatLng); cdecl;
  end;

  TMarkerClickListener = class(TJavaLocal, JGoogleMap_OnMarkerClickListener)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    function onMarkerClick(marker: JMarker): Boolean; cdecl;
  end;

  TPolylineClickListener = class(TJavaLocal, JGoogleMap_OnPolylineClickListener)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    procedure onPolylineClick(polyline: JPolyline); cdecl;
  end;

  TPolygonClickListener = class(TJavaLocal, JGoogleMap_OnPolygonClickListener)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    procedure onPolygonClick(polygon: JPolygon); cdecl;
  end;

  TCircleClickListener = class(TJavaLocal, JGoogleMap_OnCircleClickListener)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    procedure onCircleClick(circle: JCircle); cdecl;
  end;

  TGroundOverlayClickListener = class(TJavaLocal, JGoogleMap_OnGroundOverlayClickListener)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    procedure onGroundOverlayClick(groundOverlay: JGroundOverlay); cdecl;
  end;

  TCameraMoveStartedListener = class(TJavaLocal, JGoogleMap_OnCameraMoveStartedListener)
  private
    FProvider: TNeoAndroidMapProvider;
  public
    constructor Create(aProvider: TNeoAndroidMapProvider);
    procedure onCameraMoveStarted(reason: Integer); cdecl;
  end;

{$ENDIF}

implementation

Uses
   NeoUI.Form,
   NeoUI.Map;

{$IFDEF ANDROID}

type
  THackMap = class(TNeoMapView);

{ TMapReadyCallback }

constructor TMapReadyCallback.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TMapReadyCallback.onMapReady(googleMap: JGoogleMap);
begin
if Assigned(FProvider) then
   FProvider.OnMapReady(googleMap);
end;

{ TCameraMoveListener }

constructor TCameraMoveListener.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TCameraMoveListener.onCameraMove;
var
   i     : Integer;
   LZoom : Single;
   LWidth: Single;
   LCP   : JCameraPosition;
   LMap  : THackMap;
begin
if not Assigned(FProvider) or not FProvider.FIsReady then Exit;

LCP  := FProvider.FGoogleMap.getCameraPosition;
LMap := THackMap(FProvider.FControl);

LMap.FLocation := TNeoMapCoordinate.Create(LCP.target.latitude, LCP.target.longitude);
LMap.FZoom     := LCP.zoom;
LMap.FTilt     := LCP.tilt;
LMap.FBearing  := LCP.bearing;

LZoom := LCP.zoom;
for i := 0 to High(FProvider.FLastPolylines) do
   begin
   if (i < FProvider.FNativePolylines.Count) and FProvider.FLastPolylines[i].AdaptiveStroke then
      begin
      LWidth := FProvider.CalculateAdaptiveWidth(FProvider.FLastPolylines[i].Thickness, LZoom);
      FProvider.FNativePolylines[i].setWidth(LWidth);
      end;
   end;

if Assigned(FProvider.FControl) then
   LMap.DoCameraChanged(FProvider.FControl, True);
end;

{ TCameraIdleListener }

constructor TCameraIdleListener.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TCameraIdleListener.onCameraIdle;
var
   LCP   : JCameraPosition;
   LMap  : THackMap;
begin
if not Assigned(FProvider) or not Assigned(FProvider.FControl) or not FProvider.FIsReady then Exit;

LCP  := FProvider.FGoogleMap.getCameraPosition;
LMap := THackMap(FProvider.FControl);

LMap.FLocation := TNeoMapCoordinate.Create(LCP.target.latitude, LCP.target.longitude);
LMap.FZoom     := LCP.zoom;
LMap.FTilt     := LCP.tilt;
LMap.FBearing  := LCP.bearing;

LMap.DoCameraChanged(FProvider.FControl, False);
LMap.DoCameraIdle;
end;

{ TMapClickListener }

constructor TMapClickListener.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TMapClickListener.onMapClick(point: JLatLng);
begin
if Assigned(FProvider) and Assigned(FProvider.FControl) then
   THackMap(FProvider.FControl).DoMapClick(TNeoMapCoordinate.Create(point.latitude, point.longitude));
end;

{ TMarkerClickListener }

constructor TMarkerClickListener.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

function TMarkerClickListener.onMarkerClick(marker: JMarker): Boolean;
begin
Result := False; 
end;

{ TPolylineClickListener }

constructor TPolylineClickListener.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TPolylineClickListener.onPolylineClick(polyline: JPolyline);
var
   I : Integer;
begin
if Assigned(FProvider) and Assigned(FProvider.FControl) then
   begin
   I := FProvider.FNativePolylines.IndexOf(polyline);
   if (I >= 0) and (I < Length(FProvider.FLastPolylines)) then
      THackMap(FProvider.FControl).DoPolylineClick(FProvider.FLastPolylines[I].Name);
   end;
end;

{ TPolygonClickListener }

constructor TPolygonClickListener.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TPolygonClickListener.onPolygonClick(polygon: JPolygon);
var
   I : Integer;
begin
if Assigned(FProvider) and Assigned(FProvider.FControl) then
   begin
   I := FProvider.FNativePolygons.IndexOf(polygon);
   if (I >= 0) and (I < Length(FProvider.FLastPolygons)) then
      THackMap(FProvider.FControl).DoPolygonClick(FProvider.FLastPolygons[I].Name);
   end;
end;

{ TCircleClickListener }

constructor TCircleClickListener.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TCircleClickListener.onCircleClick(circle: JCircle);
var
   I : Integer;
begin
if Assigned(FProvider) and Assigned(FProvider.FControl) then
   begin
   I := FProvider.FNativeCircles.IndexOf(circle);
   if (I >= 0) and (I < Length(FProvider.FLastCircles)) then
      THackMap(FProvider.FControl).DoCircleClick(FProvider.FLastCircles[I].Name);
   end;
end;

{ TGroundOverlayClickListener }

constructor TGroundOverlayClickListener.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TGroundOverlayClickListener.onGroundOverlayClick(groundOverlay: JGroundOverlay);
var
   I : Integer;
begin
if Assigned(FProvider) and Assigned(FProvider.FControl) then
   begin
   I := FProvider.FNativeGroundOverlays.IndexOf(groundOverlay);
   if (I >= 0) and (I < Length(FProvider.FLastGroundOverlays)) then
      THackMap(FProvider.FControl).DoGroundClick(FProvider.FLastGroundOverlays[I].Name);
   end;
end;

{ TCameraMoveStartedListener }

constructor TCameraMoveStartedListener.Create(aProvider: TNeoAndroidMapProvider);
begin
inherited Create;
FProvider := aProvider;
end;

procedure TCameraMoveStartedListener.onCameraMoveStarted(reason: Integer);
begin
if Assigned(FProvider) and Assigned(FProvider.FControl) then
   THackMap(FProvider.FControl).DoCameraMoveStarted(reason);
end;

{ TNeoAndroidMapProvider }

constructor TNeoAndroidMapProvider.Create;
begin
inherited;
FIsReady         := False;
FLifecycleResumed := False;
FJBundle         := TJBundle.JavaClass.init;
FNativePolylines     := TList<JPolyline>.Create;
FNativeStatelessPolylines := TList<JPolyline>.Create;
FNativePolygons      := TList<JPolygon>.Create;
FNativeCircles       := TList<JCircle>.Create;
FNativeGroundOverlays:= TList<JGroundOverlay>.Create;
FMirrorMarkers       := TList<JMarker>.Create;
FMirrorBitmaps       := TList<JBitmap>.Create;
end;

destructor TNeoAndroidMapProvider.Destroy;
var
   LP: JPolyline;
   LM: JMarker;
   LPoly: JPolygon;
   LCircle: JCircle;
   LGround: JGroundOverlay;
begin
if Assigned(FNativePolylines) then
   begin
   for LP in FNativePolylines do LP.remove;
   FNativePolylines.Free;
   end;
if Assigned(FNativeStatelessPolylines) then
   begin
   for LP in FNativeStatelessPolylines do LP.remove;
   FNativeStatelessPolylines.Free;
   end;
if Assigned(FNativePolygons) then
   begin
   for LPoly in FNativePolygons do LPoly.remove;
   FNativePolygons.Free;
   end;
if Assigned(FNativeCircles) then
   begin
   for LCircle in FNativeCircles do LCircle.remove;
   FNativeCircles.Free;
   end;
if Assigned(FNativeGroundOverlays) then
   begin
   for LGround in FNativeGroundOverlays do LGround.remove;
   FNativeGroundOverlays.Free;
   end;
if Assigned(FMirrorMarkers) then
   begin
   RunInUIThread(
     procedure
     Begin
     for Var LM in FMirrorMarkers do LM.remove;
     end);
   FMirrorMarkers.Free;
   if Assigned(FMirrorBitmaps) then FMirrorBitmaps.Free;
   end;

if Assigned(FMapView) then
   begin
   TouchManager.UnregisterNativeTarget(FMapView as IInterface);
   FMapView.onDestroy;
   end;
inherited;
end;

procedure TNeoAndroidMapProvider.RunInUIThread(const aProc: TThreadProcedure);
begin
  if TThread.CurrentThread.ThreadID = MainThreadID then
    aProc()
  else
    TThread.Queue(nil, aProc);
end;

procedure TNeoAndroidMapProvider.Setup(const aControl: TNeoCoreControl);
begin
FControl := aControl;
RunInUIThread(procedure
   var
      Activity: JActivity;
      Options: JGoogleMapOptions;
   begin
   try
      Activity := TAndroidHelper.Activity;
      TJMapsInitializer.JavaClass.initialize(Activity);
      Options := TJGoogleMapOptions.JavaClass.init;
      FMapView := TJMapViewWithGestures.JavaClass.init(Activity, Options);
      FMapView.setBackgroundColor(TJColor.JavaClass.TRANSPARENT);
      FMapView.setVisibility(TJView.JavaClass.GONE);
      FMapView.onCreate(FJBundle);
      FMapReadyCallback := TMapReadyCallback.Create(Self);
      FMapView.getMapAsync(FMapReadyCallback);
      TNeoNativeLayerManager.AttachBackgroundView(Pointer(FMapView));
      FMapView.setClickable(True);
      FMapView.setFocusable(True);
      FMapView.setFocusableInTouchMode(True);
      { onStart/onResume só no SetVisible(True): Create no splash/login
        deixava o Fused Location ativo atrás do parallax. }
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no Setup: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.OnMapReady(googleMap: JGoogleMap);
var
  LMap: THackMap;
  LState: TNeoMapState;
begin
FGoogleMap := googleMap;
FIsReady   := True;

TouchManager.RegisterNativeTarget(FMapView as IInterface, FControl, Self);

LMap := THackMap(FControl);
LState.Location       := LMap.FLocation;
LState.Zoom           := LMap.FZoom;
LState.Tilt           := LMap.FTilt;
LState.Bearing        := LMap.FBearing;
LState.MapType        := LMap.FMapType;
LState.ControlOptions := LMap.FControlOptions;
LState.GestureOptions := LMap.FGestureOptions;
LState.LayerOptions   := LMap.FLayerOptions;
LState.Visible        := True;
LState.Animate        := False;
LState.Duration       := 0;
LState.Polylines      := LMap.PropPolylines.ToArray;
LState.Polygons       := LMap.PropPolygons .ToArray;
LState.Circles        := LMap.PropCircles  .ToArray;
LState.Padding        := LMap.PropMapPadding;
LState.Corners        := LMap.PropCorners;
SyncState(LState);

FCameraMoveListener        := TCameraMoveListener        .Create(Self); FGoogleMap.setOnCameraMoveListener        (FCameraMoveListener);
FCameraIdleListener        := TCameraIdleListener        .Create(Self); FGoogleMap.setOnCameraIdleListener        (FCameraIdleListener);
FCameraMoveStartedListener := TCameraMoveStartedListener .Create(Self); FGoogleMap.setOnCameraMoveStartedListener (FCameraMoveStartedListener);
FMapClickListener          := TMapClickListener          .Create(Self); FGoogleMap.setOnMapClickListener          (FMapClickListener);
FMarkerClickListener       := TMarkerClickListener       .Create(Self); FGoogleMap.setOnMarkerClickListener       (FMarkerClickListener);
FPolylineClickListener     := TPolylineClickListener     .Create(Self); FGoogleMap.setOnPolylineClickListener     (FPolylineClickListener);
FPolygonClickListener      := TPolygonClickListener      .Create(Self); FGoogleMap.setOnPolygonClickListener      (FPolygonClickListener);
FCircleClickListener       := TCircleClickListener       .Create(Self); FGoogleMap.setOnCircleClickListener       (FCircleClickListener);
FGroundClickListener       := TGroundOverlayClickListener.Create(Self); FGoogleMap.setOnGroundOverlayClickListener(FGroundClickListener);

LMap.DoMapReady;
end;

procedure TNeoAndroidMapProvider.UpdateBounds(const aRect: TRectF; const aStatusBarHeight: Single);
begin
if not Assigned(FMapView) then Exit;
if aRect.EqualsTo(FLastRect) then Exit;
FLastRect := aRect;
RunInUIThread(procedure
   var
      Params: JViewGroup_LayoutParams;
      LScale: Single;
   begin
   try
      LScale := Fcontrol.PropScene.GetSceneScale;
      FMapView.setX(aRect.Left * LScale);
      FMapView.setY(aRect.Top  * LScale);
      Params := FMapView.getLayoutParams;
      if Assigned(Params) then
         begin
         Params.width  := Round(aRect.Width * LScale);
         Params.height := Round(aRect.Height * LScale);
         FMapView.setLayoutParams(Params);
         end;
      FMapView.invalidate;
   except
      on E: Exception do
        Log.d('TNeoAndroidMapProvider: ERRO no UpdateBounds: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.SyncState(const aState: TNeoMapState);
var
   I: Integer;
begin
if not FIsReady then Exit;
SyncCamera  (aState.Location, aState.Zoom, aState.Tilt, aState.Bearing, aState.Animate, aState.Duration);
SyncSettings(aState.MapType, aState.ControlOptions, aState.GestureOptions, aState.LayerOptions, aState.Padding);
SyncCorners (aState.Corners.TL, aState.Corners.TR, aState.Corners.BR, aState.Corners.BL);

{ Re-add initial overlays if any (SyncState is used for first initialization) }
ClearNativePolylines;
for I := 0 to High(aState.Polylines) do AddNativePolyline(aState.Polylines[I]);

ClearNativePolygons;
for I := 0 to High(aState.Polygons) do AddNativePolygon(aState.Polygons[I]);

ClearNativeCircles;
for I := 0 to High(aState.Circles) do AddNativeCircle(aState.Circles[I]);
end;

procedure TNeoAndroidMapProvider.SyncCamera(const aLocation: TNeoMapCoordinate; const aZoom, aTilt, aBearing: Single; const aAnimate: Boolean; const aDuration: Integer);
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   var
      LatLng   : JLatLng;
      LBuilder : JCameraPosition_Builder;
      LPos     : JCameraPosition;
      LUpdate  : JCameraUpdate;
   begin
   try
      LatLng   := TJLatLng.JavaClass.init(aLocation.Latitude, aLocation.Longitude);
      LBuilder := TJCameraPosition.JavaClass.builder;
      LBuilder.target(LatLng);
      LBuilder.zoom(aZoom);
      LBuilder.tilt(aTilt);
      LBuilder.bearing(aBearing);
      LPos     := LBuilder.build;
      
      LUpdate  := TJCameraUpdateFactory.JavaClass.newCameraPosition(LPos);
      
      if aAnimate then
         FGoogleMap.animateCamera(LUpdate, aDuration, Nil)
      else
         FGoogleMap.moveCamera(LUpdate);
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no SyncCamera: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.SyncCameraLocation(const aLocation: TNeoMapCoordinate);
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   var
      LatLng  : JLatLng;
      LUpdate : JCameraUpdate;
   begin
   try
      LatLng  := TJLatLng.JavaClass.init(aLocation.Latitude, aLocation.Longitude);
      LUpdate := TJCameraUpdateFactory.JavaClass.newLatLng(LatLng);
      FGoogleMap.moveCamera(LUpdate);
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no SyncCameraLocation: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.SyncCameraAttitude(const aAnchor: TNeoMapCoordinate; const aZoom, aTilt, aBearing: Single; const aAnimate: Boolean; const aDuration: Integer);
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   var
      LatLng   : JLatLng;
      LBuilder : JCameraPosition_Builder;
      LPos     : JCameraPosition;
      LUpdate  : JCameraUpdate;
   begin
   try
      LatLng   := TJLatLng.JavaClass.init(aAnchor.Latitude, aAnchor.Longitude);
      LBuilder := TJCameraPosition.JavaClass.builder;
      LBuilder.target(LatLng);
      LBuilder.zoom(aZoom);
      LBuilder.tilt(aTilt);
      LBuilder.bearing(aBearing);
      LPos     := LBuilder.build;
      LUpdate  := TJCameraUpdateFactory.JavaClass.newCameraPosition(LPos);
      if aAnimate then
         FGoogleMap.animateCamera(LUpdate, aDuration, Nil)
      else
         FGoogleMap.moveCamera(LUpdate);
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no SyncCameraAttitude: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.SyncSettings(const aMapType: TNeoMapType; const aControl: TNeoMapControlOptions; const aGesture: TNeoMapGestureOptions; const aLayer: TNeoMapLayerOptions; const aPadding: TRectF);
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   var
      UiSettings : JUiSettings;
      LScale     : Single;
   begin
   try
      LScale := FControl.PropScene.GetSceneScale;
      FGoogleMap.setMapType(Integer(aMapType));

      UiSettings := FGoogleMap.getUiSettings;
      UiSettings.setZoomControlsEnabled    (False);
      UiSettings.setCompassEnabled         (TNeoMapControlOption.coCompass    in aControl);
      UiSettings.setMyLocationButtonEnabled(TNeoMapControlOption.coMyLocation in aControl);

      UiSettings.setZoomGesturesEnabled  (TNeoMapGestureOption.goZoom   in aGesture);
      UiSettings.setScrollGesturesEnabled(TNeoMapGestureOption.goScroll in aGesture);
      UiSettings.setRotateGesturesEnabled(TNeoMapGestureOption.goRotate in aGesture);
      UiSettings.setTiltGesturesEnabled  (TNeoMapGestureOption.goTilt   in aGesture);

      FGoogleMap.setTrafficEnabled  (TNeoMapLayerOption.loTraffic   in aLayer);
      FGoogleMap.setBuildingsEnabled(TNeoMapLayerOption.loBuildings in aLayer);

      if TNeoMapLayerOption.loUserLocation in aLayer then
         begin
         if (TAndroidHelper.Context.checkCallingOrSelfPermission(TJManifest_permission.JavaClass.ACCESS_FINE_LOCATION) = TJPackageManager.JavaClass.PERMISSION_GRANTED) or
            (TAndroidHelper.Context.checkCallingOrSelfPermission(TJManifest_permission.JavaClass.ACCESS_COARSE_LOCATION) = TJPackageManager.JavaClass.PERMISSION_GRANTED) then
            FGoogleMap.setMyLocationEnabled(True)
         else
            FGoogleMap.setMyLocationEnabled(False);
         end
      else
         FGoogleMap.setMyLocationEnabled(False);

      FGoogleMap.setPadding(
         Round(aPadding.Left   * LScale),
         Round(aPadding.Top    * LScale),
         Round(aPadding.Right  * LScale),
         Round(aPadding.Bottom * LScale));
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no SyncSettings: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.SyncCorners(const aTL, aTR, aBR, aBL: Single);
var
   LTL, LTR, LBR, LBL: Single;
begin
if not FIsReady then Exit;
LTL := aTL; LTR := aTR; LBR := aBR; LBL := aBL;
RunInUIThread(procedure
   var
      LScale     : Single;
      LRoundedBg : JGradientDrawable;
      LRadii     : TJavaArray<Single>;
   begin
   try
      LScale := FControl.PropScene.GetSceneScale;
      if (LTL > 0) or (LTR > 0) or (LBR > 0) or (LBL > 0) then
         begin
         LRoundedBg := TJGradientDrawable.JavaClass.init;
         LRoundedBg.setShape(TJGradientDrawable.JavaClass.RECTANGLE);
         LRoundedBg.setColor(TJColor.JavaClass.TRANSPARENT);

         LRadii := TJavaArray<Single>.Create(8);
         Try
            LRadii.Items[0] := LTL * LScale;
            LRadii.Items[1] := LTL * LScale;
            LRadii.Items[2] := LTR * LScale;
            LRadii.Items[3] := LTR * LScale;
            LRadii.Items[4] := LBR * LScale;
            LRadii.Items[5] := LBR * LScale;
            LRadii.Items[6] := LBL * LScale;
            LRadii.Items[7] := LBL * LScale;
            LRoundedBg.setCornerRadii(LRadii);
         Finally
            LRadii.Free;
            End;

         FMapView.setBackground(LRoundedBg);
         FOutlineProvider := TJViewOutlineProvider.JavaClass.BACKGROUND;
         FMapView.setOutlineProvider(FOutlineProvider);
         FMapView.setClipToOutline(True);
         end
      else
         begin
         FMapView.setClipToOutline(False);
         FMapView.setOutlineProvider(nil);
         FMapView.setBackground(nil);
         end;
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no SyncCorners: ' + E.Message);
      end;
   end);
end;

{ Individual overlay methods }

procedure TNeoAndroidMapProvider.AddNativePolyline(const aLine: TNeoMapPolyline);
var
   LProc: TThreadProcedure;
   LStrokeColor: TAlphaColor;
   LClickable: Boolean;
   LAdaptiveStroke: Boolean;
   LThickness: Single;
   LPoints: TArray<TNeoMapCoordinate>;
begin
if not FIsReady then Exit;
FLastPolylines := FLastPolylines + [aLine];
LStrokeColor := aLine.StrokeColor;
LClickable := aLine.Clickable;
LAdaptiveStroke := aLine.AdaptiveStroke;
LThickness := aLine.Thickness;
LPoints := aLine.Points;

LProc := procedure
   var
      LOptions : JPolylineOptions;
      LCoord   : TNeoMapCoordinate;
      LScale   : Single;
   begin
   try
      LScale   := FControl.PropScene.GetSceneScale;
      LOptions := TJPolylineOptions.JavaClass.init;
      LOptions.color(AlphaColorToAndroidColor(LStrokeColor));
      LOptions.clickable(LClickable);
      if LAdaptiveStroke then
         LOptions.width(CalculateAdaptiveWidth(LThickness, FLastZoom))
      else
         LOptions.width(LThickness * LScale);
      for LCoord in LPoints do
         LOptions.add(TJLatLng.JavaClass.init(LCoord.Latitude, LCoord.Longitude));
      FNativePolylines.Add(FGoogleMap.addPolyline(LOptions));
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no AddNativePolyline: ' + E.Message);
      end;
   end;
RunInUIThread(LProc);
end;

procedure TNeoAndroidMapProvider.AddNativeStatelessPolyline(const aLine: TNeoMapPolyline);
var
   LProc: TThreadProcedure;
   LStrokeColor: TAlphaColor;
   LAdaptiveStroke: Boolean;
   LThickness: Single;
   LPoints: TArray<TNeoMapCoordinate>;
begin
if not FIsReady then Exit;
LStrokeColor := aLine.StrokeColor;
LAdaptiveStroke := aLine.AdaptiveStroke;
LThickness := aLine.Thickness;
LPoints := aLine.Points;

LProc := procedure
   var
      LOptions : JPolylineOptions;
      LCoord   : TNeoMapCoordinate;
      LScale   : Single;
   begin
   try
      LScale   := FControl.PropScene.GetSceneScale;
      LOptions := TJPolylineOptions.JavaClass.init;
      LOptions.color(AlphaColorToAndroidColor(LStrokeColor));
      LOptions.clickable(False); // Stateless is always not clickable
      if LAdaptiveStroke then
         LOptions.width(CalculateAdaptiveWidth(LThickness, FLastZoom))
      else
         LOptions.width(LThickness * LScale);
      for LCoord in LPoints do
         LOptions.add(TJLatLng.JavaClass.init(LCoord.Latitude, LCoord.Longitude));
      FNativeStatelessPolylines.Add(FGoogleMap.addPolyline(LOptions));
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no AddNativeStatelessPolyline: ' + E.Message);
      end;
   end;
RunInUIThread(LProc);
end;

procedure TNeoAndroidMapProvider.RemoveNativePolyline(const aIndex: Integer);
var
   LProc: TThreadProcedure;
begin
if not FIsReady then Exit;
if (aIndex < 0) or (aIndex >= FNativePolylines.Count) then Exit;
LProc := procedure
   begin
   try
      if (aIndex >= 0) and (aIndex < FNativePolylines.Count) then
         begin
         FNativePolylines[aIndex].remove;
         FNativePolylines.Delete(aIndex);
         end;
      if (aIndex >= 0) and (aIndex < Length(FLastPolylines)) then
         Delete(FLastPolylines, aIndex, 1);
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no RemoveNativePolyline: ' + E.Message);
      end;
   end;
RunInUIThread(LProc);
end;

procedure TNeoAndroidMapProvider.ClearNativeStatelessPolylines;
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   var LNP : JPolyline;
   begin
   try
      for LNP in FNativeStatelessPolylines do LNP.remove;
      FNativeStatelessPolylines.Clear;
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no ClearNativeStatelessPolylines: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.ClearNativePolylines;
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   var LNP : JPolyline;
   begin
   try
      for LNP in FNativePolylines do LNP.remove;
      FNativePolylines.Clear;
      FLastPolylines := nil;

      for LNP in FNativeStatelessPolylines do LNP.remove;
      FNativeStatelessPolylines.Clear;
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no ClearNativePolylines: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.AddNativePolygon(const aPoly: TNeoMapPolygon);
var
   LProc: TThreadProcedure;
   LFillColor, LStrokeColor: TAlphaColor;
   LThickness, LZIndex: Single;
   LVisible, LClickable: Boolean;
   LPoints: TArray<TNeoMapCoordinate>;
   LHoles: TArray<TArray<TNeoMapCoordinate>>;
begin
if not FIsReady then Exit;
FLastPolygons := FLastPolygons + [aPoly];
LFillColor := aPoly.FillColor;
LStrokeColor := aPoly.StrokeColor;
LThickness := aPoly.Thickness;
LZIndex := aPoly.ZIndex;
LVisible := aPoly.Visible;
LClickable := aPoly.Clickable;
LPoints := aPoly.Points;
LHoles := aPoly.Holes;

LProc := procedure
   var
      LOptions  : JPolygonOptions;
      LCoord    : TNeoMapCoordinate;
      LPoint    : TNeoMapCoordinate;
      LHole     : TArray<TNeoMapCoordinate>;
      LHoleList : JArrayList;
      LScale    : Single;
   begin
   try
      LScale   := FControl.PropScene.GetSceneScale;
      LOptions := TJPolygonOptions.JavaClass.init;
      LOptions.fillColor(AlphaColorToAndroidColor(LFillColor));
      LOptions.strokeColor(AlphaColorToAndroidColor(LStrokeColor));
      LOptions.strokeWidth(LThickness * LScale);
      LOptions.zIndex(LZIndex);
      LOptions.visible(LVisible);
      LOptions.clickable(LClickable);
      for LCoord in LPoints do
         LOptions.add(TJLatLng.JavaClass.init(LCoord.Latitude, LCoord.Longitude));
      for LHole in LHoles do
         begin
         LHoleList := TJArrayList.JavaClass.init;
         for LPoint in LHole do
            LHoleList.add(TJLatLng.JavaClass.init(LPoint.Latitude, LPoint.Longitude));
         LOptions.addHole(JIterable(LHoleList));
         end;
      FNativePolygons.Add(FGoogleMap.addPolygon(LOptions));
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no AddNativePolygon: ' + E.Message);
      end;
   end;

RunInUIThread(LProc);
end;

procedure TNeoAndroidMapProvider.RemoveNativePolygon(const aIndex: Integer);
var
   LProc: TThreadProcedure;
   LIndex: Integer;
begin
if not FIsReady then Exit;
if (aIndex < 0) or (aIndex >= FNativePolygons.Count) then Exit;
LIndex := aIndex;
LProc := procedure
   begin
   try
      if (LIndex >= 0) and (LIndex < FNativePolygons.Count) then
         begin
         FNativePolygons[LIndex].remove;
         FNativePolygons.Delete(LIndex);
         end;
      if (LIndex >= 0) and (LIndex < Length(FLastPolygons)) then
         Delete(FLastPolygons, LIndex, 1);
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no RemoveNativePolygon: ' + E.Message);
      end;
   end;

if TThread.CurrentThread.ThreadID = MainThreadID then
   LProc()
else
   RunInUIThread(LProc);
end;

procedure TNeoAndroidMapProvider.ClearNativePolygons;
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   var LNPg : JPolygon;
   begin
   try
      for LNPg in FNativePolygons do LNPg.remove;
      FNativePolygons.Clear;
      FLastPolygons := nil;
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no ClearNativePolygons: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.AddNativeCircle(const aCircle: TNeoMapCircle);
var
   LProc: TThreadProcedure;
   LCenter: TNeoMapCoordinate;
   LRadius: Double;
   LFillColor, LStrokeColor: TAlphaColor;
   LThickness, LZIndex: Single;
   LVisible, LClickable: Boolean;
begin
if not FIsReady then Exit;
FLastCircles := FLastCircles + [aCircle];
LCenter := aCircle.Center;
LRadius := aCircle.Radius;
LFillColor := aCircle.FillColor;
LStrokeColor := aCircle.StrokeColor;
LThickness := aCircle.Thickness;
LZIndex := aCircle.ZIndex;
LVisible := aCircle.Visible;
LClickable := aCircle.Clickable;

LProc := procedure
   var
      LOptions : JCircleOptions;
      LScale   : Single;
   begin
   try
      LScale   := FControl.PropScene.GetSceneScale;
      LOptions := TJCircleOptions.JavaClass.init;
      LOptions.center(TJLatLng.JavaClass.init(LCenter.Latitude, LCenter.Longitude));
      LOptions.radius(LRadius);
      LOptions.fillColor(AlphaColorToAndroidColor(LFillColor));
      LOptions.strokeColor(AlphaColorToAndroidColor(LStrokeColor));
      LOptions.strokeWidth(LThickness * LScale);
      LOptions.zIndex(LZIndex);
      LOptions.visible(LVisible);
      LOptions.clickable(LClickable);
      FNativeCircles.Add(FGoogleMap.addCircle(LOptions));
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no AddNativeCircle: ' + E.Message);
      end;
   end;

if TThread.CurrentThread.ThreadID = MainThreadID then
   LProc()
else
   RunInUIThread(LProc);
end;

procedure TNeoAndroidMapProvider.RemoveNativeCircle(const aIndex: Integer);
var
   LProc: TThreadProcedure;
begin
if not FIsReady then Exit;
if (aIndex < 0) or (aIndex >= FNativeCircles.Count) then Exit;
LProc := procedure
   begin
   try
      if (aIndex >= 0) and (aIndex < FNativeCircles.Count) then
         begin
         FNativeCircles[aIndex].remove;
         FNativeCircles.Delete(aIndex);
         end;
      if (aIndex >= 0) and (aIndex < Length(FLastCircles)) then
         Delete(FLastCircles, aIndex, 1);
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no RemoveNativeCircle: ' + E.Message);
      end;
   end;

if TThread.CurrentThread.ThreadID = MainThreadID then
   LProc()
else
   RunInUIThread(LProc);
end;

procedure TNeoAndroidMapProvider.ClearNativeCircles;
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   var LNC : JCircle;
   begin
   try
      for LNC in FNativeCircles do LNC.remove;
      FNativeCircles.Clear;
      FLastCircles := nil;
   except
      on E: Exception do
         Log.d('TNeoAndroidMapProvider: ERRO no ClearNativeCircles: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.UpdatePolylineStyle(const aIndex: Integer; const aColor: TAlphaColor; const aStroke: Single);
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   begin
   try
      if (aIndex >= 0) and (aIndex < FNativePolylines.Count) then
         begin
         FNativePolylines[aIndex].setColor(AlphaColorToAndroidColor(aColor));
         FNativePolylines[aIndex].setWidth(aStroke * FControl.PropScene.GetSceneScale);
         end;
   except
      on E: Exception do
        Log.d('TNeoAndroidMapProvider: ERRO no UpdatePolylineStyle: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.UpdatePolygonStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single);
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   begin
   try
      if (aIndex >= 0) and (aIndex < FNativePolygons.Count) then
         begin
         FNativePolygons[aIndex].setFillColor(AlphaColorToAndroidColor(aFill));
         FNativePolygons[aIndex].setStrokeColor(AlphaColorToAndroidColor(aStroke));
         FNativePolygons[aIndex].setStrokeWidth(aThickness * FControl.PropScene.GetSceneScale);
         end;
   except
      on E: Exception do
        Log.d('TNeoAndroidMapProvider: ERRO no UpdatePolygonStyle: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.UpdateCircleStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single; const aRadius: Double);
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   begin
   try
      if (aIndex >= 0) and (aIndex < FNativeCircles.Count) then
         begin
         FNativeCircles[aIndex].setFillColor(AlphaColorToAndroidColor(aFill));
         FNativeCircles[aIndex].setStrokeColor(AlphaColorToAndroidColor(aStroke));
         FNativeCircles[aIndex].setStrokeWidth(aThickness * FControl.PropScene.GetSceneScale);
         FNativeCircles[aIndex].setRadius(aRadius);
         end;
   except
      on E: Exception do
        Log.d('TNeoAndroidMapProvider: ERRO no UpdateCircleStyle: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.UpdateGroundOverlayStyle(const aIndex: Integer; const aOpacity, aBearing: Single);
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   begin
   try
      if (aIndex >= 0) and (aIndex < FNativeGroundOverlays.Count) then
         begin
         FNativeGroundOverlays[aIndex].setTransparency(1.0 - aOpacity);
         FNativeGroundOverlays[aIndex].setBearing(aBearing);
         end;
   except
      on E: Exception do
        Log.d('TNeoAndroidMapProvider: ERRO no UpdateGroundOverlayStyle: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.SetPadding(const aL, aT, aR, aB: Single);
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   var LScale: Single;
   begin
   try
      LScale := FControl.PropScene.GetSceneScale;
      FGoogleMap.setPadding(Round(aL * LScale), Round(aT * LScale), Round(aR * LScale), Round(aB * LScale));
   except
      on E: Exception do
        Log.d('TNeoAndroidMapProvider: ERRO no SetPadding: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.CancelAnimations;
begin
if not FIsReady then Exit;
RunInUIThread(procedure
   begin
   try
      FGoogleMap.stopAnimation;
   except
      on E: Exception do
        Log.d('TNeoAndroidMapProvider: ERRO no CancelAnimations: ' + E.Message);
      end;
   end);
end;

procedure TNeoAndroidMapProvider.SetVisible(const aValue: Boolean);
begin
if not Assigned(FMapView) then Exit;
{ O MapView continua na hierarquia (GONE) para a próxima abertura. O alvo de
  toque não: dispatchTouchEvent num view clickable consome o gesto mesmo GONE,
  no retângulo da última vez em que a ficha esteve na tela. }
if aValue then
   TouchManager.RegisterNativeTarget(FMapView as IInterface, FControl, Self)
else
   TouchManager.UnregisterNativeTarget(FMapView as IInterface);
RunInUIThread(procedure
   begin
   if aValue then
      begin
      FMapView.setVisibility(TJView.JavaClass.VISIBLE);
      if not FLifecycleResumed then
         begin
         FMapView.onStart;
         FMapView.onResume;
         FLifecycleResumed := True;
         end;
      end
   else
      begin
      FMapView.setVisibility(TJView.JavaClass.GONE);
      if FLifecycleResumed then
         begin
         FMapView.onPause;
         FLifecycleResumed := False;
         end;
      end;
   end);
end;


function TNeoAndroidMapProvider.CalculateAdaptiveWidth(const aThickness: Single; const aZoom: Single): Single;
begin
if aZoom >= 15.0 then
   Result := aThickness * FControl.PropScene.GetSceneScale
else
  if aZoom <= 2.0 then
     Result := FControl.PropScene.GetSceneScale
  else
     Result := FControl.PropScene.GetSceneScale * (1 + (aThickness - 1) * (aZoom - 2) / 13);
end;

function TNeoAndroidMapProvider.LatLngToPoint(const aCoord: TNeoMapCoordinate): TPointF;
var
   LLatLng : JLatLng;
   LJPoint : JPoint;
   LScale  : Single;
begin
Result := TPointF.Zero;
if not FIsReady then Exit;
try
   LScale := FControl.PropScene.GetSceneScale;
   LLatLng := TJLatLng.JavaClass.init(aCoord.Latitude, aCoord.Longitude);
   LJPoint := FGoogleMap.getProjection.toScreenLocation(LLatLng);
   Result.X := LJPoint.x / LScale;
   Result.Y := LJPoint.y / LScale;
except
   on E: Exception do
      Log.d('TNeoAndroidMapProvider: Erro no LatLngToPoint: ' + E.Message);
   end;
end;

function TNeoAndroidMapProvider.PointToLatLng(const aPoint: TPointF): TNeoMapCoordinate;
var
   LJPoint : JPoint;
   LLatLng : JLatLng;
   LScale  : Single;
begin
 Result := TNeoMapCoordinate.Zero;
 if not FIsReady then Exit;
try
   LScale := FControl.PropScene.GetSceneScale;
   LJPoint := TJPoint.JavaClass.init(Round(aPoint.X * LScale), Round(aPoint.Y * LScale));
   LLatLng := FGoogleMap.getProjection.fromScreenLocation(LJPoint);
   Result := TNeoMapCoordinate.Create(LLatLng.latitude, LLatLng.longitude);
except
   on E: Exception do
      Log.d('TNeoAndroidMapProvider: Erro no PointToLatLng: ' + E.Message);
   end;
end;

{ INeoNativeZOrderControl }

Procedure TNeoAndroidMapProvider.BringNativeToFront;
Begin
If Not Assigned(FMapView) Then Exit;
RunInUIThread(procedure
   Begin
   Try
      TNeoNativeLayerManager.BringBackgroundToFront(Pointer(FMapView));
   Except
      End;
   End);
End;

Procedure TNeoAndroidMapProvider.SendNativeToBack;
Begin
If Not Assigned(FMapView) Then Exit;
RunInUIThread(procedure
   Begin
   Try
      TNeoNativeLayerManager.SendBackgroundToBack(Pointer(FMapView));
   Except
      End;
   End);
End;
procedure TNeoAndroidMapProvider.LowMemory;
begin
if Assigned(FMapView) then
   FMapView.onLowMemory;
end;

procedure TNeoAndroidMapProvider.Pause;
begin
if Assigned(FMapView) then
   FMapView.onPause;
end;

procedure TNeoAndroidMapProvider.Resume;
begin
if Assigned(FMapView) then
   FMapView.onResume;
end;

function TNeoAndroidMapProvider.AlphaColorToAndroidColor(const aColor: TAlphaColor): Integer;
begin
Result := Integer(aColor);
end;

function TNeoAndroidMapProvider.GetMinZoomLevel: Single;
begin
  Result := 2.0;
  if FIsReady then
     Result := FGoogleMap.getMinZoomLevel;
end;

function TNeoAndroidMapProvider.GetMaxZoomLevel: Single;
begin
  Result := 21.0;
  if FIsReady then
     Result := FGoogleMap.getMaxZoomLevel;
end;

function TNeoAndroidMapProvider.GetCurrentCoordinate: TNeoMapCoordinate;
var
   LCP: JCameraPosition;
begin
if Assigned(FGoogleMap) then
   begin
   LCP := FGoogleMap.getCameraPosition;
   if Assigned(LCP) then
      Result := TNeoMapCoordinate.Create(LCP.target.latitude, LCP.target.longitude)
   else
      Result := TNeoMapCoordinate.Zero;
   end
else
   Result := TNeoMapCoordinate.Zero;
end;

function TNeoAndroidMapProvider.GetCurrentZoom: Single;
var
   LCP: JCameraPosition;
begin
if Assigned(FGoogleMap) then
   begin
   LCP := FGoogleMap.getCameraPosition;
   if Assigned(LCP) then
      Result := LCP.zoom
   else
      Result := FLastZoom;
   end
else
   Result := FLastZoom;
end;

function TNeoAndroidMapProvider.GetCurrentTilt: Single;
var
   LCP: JCameraPosition;
begin
if Assigned(FGoogleMap) then
   begin
   LCP := FGoogleMap.getCameraPosition;
   if Assigned(LCP) then
      Result := LCP.tilt
   else
      Result := 0;
   end
else
   Result := 0;
end;

function TNeoAndroidMapProvider.GetCurrentBearing: Single;
var
   LCP: JCameraPosition;
begin
if Assigned(FGoogleMap) then
   begin
   LCP := FGoogleMap.getCameraPosition;
   if Assigned(LCP) then
      Result := LCP.bearing
   else
      Result := 0;
   end
else
   Result := 0;
end;

procedure TNeoAndroidMapProvider.CreateMirrorMarkers(const aMarkers: TArray<TNeoMapMirrorRecord>);
var
  I           : Integer;
  LSurface    : TBitmapSurface;
  LJavaBitmap : JBitmap;
  LDescriptor : JBitmapDescriptor;
  LLatLng     : JLatLng;
  LOptions    : JMarkerOptions;
  LMarker     : JMarker;
begin
if not FIsReady then Exit;
if TThread.CurrentThread.ThreadID <> MainThreadID then Exit;
try
   for I := 0 to FMirrorMarkers.Count - 1 do
      FMirrorMarkers[I].remove;
   FMirrorMarkers.Clear;
   FMirrorBitmaps.Clear;
   for I := 0 to High(aMarkers) do
      begin
      if not Assigned(aMarkers[I].Bitmap) then Continue;
      if (aMarkers[I].Bitmap.Width <= 0) or (aMarkers[I].Bitmap.Height <= 0) then Continue;
      try
         LSurface := TBitmapSurface.Create;
         try
            LSurface.Assign(aMarkers[I].Bitmap);
            LJavaBitmap := TJBitmap.JavaClass.createBitmap(LSurface.Width, LSurface.Height, TJBitmap_Config.JavaClass.ARGB_8888);
            if SurfaceToJBitmap(LSurface, LJavaBitmap) then
               LDescriptor := TJBitmapDescriptorFactory.JavaClass.fromBitmap(LJavaBitmap)
            else
               LDescriptor := Nil;
         finally
            LSurface.Free;
            end;
         if LDescriptor <> Nil then
            begin
            LLatLng  := TJLatLng.JavaClass.init(aMarkers[I].Latitude, aMarkers[I].Longitude);
            LOptions := TJMarkerOptions.JavaClass.init;
            LOptions.position(LLatLng);
            LOptions.icon(LDescriptor);
            LOptions.anchor(aMarkers[I].AnchorX, aMarkers[I].AnchorY);
            LOptions.zIndex(i);
            LMarker := FGoogleMap.addMarker(LOptions);
            if LMarker <> Nil then
               begin
               FMirrorMarkers.Add(LMarker);
               FMirrorBitmaps.Add(LJavaBitmap);
               end;
            end;
      except
         end;
      end;
except
   end;
end;

procedure TNeoAndroidMapProvider.DestroyMirrorMarkers;
begin
if not FIsReady then Exit;
if TThread.CurrentThread.ThreadID = MainThreadID then
   begin
   for var LM in FMirrorMarkers do LM.remove;
   FMirrorMarkers.Clear;
   end
else
   begin
   RunInUIThread(procedure
      begin
      try
         for var LM in FMirrorMarkers do LM.remove;
         FMirrorMarkers.Clear;
      except
         end;
      end);
   end;
end;

{$ENDIF}

end.
