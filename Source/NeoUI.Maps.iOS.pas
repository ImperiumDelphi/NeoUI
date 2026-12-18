Unit NeoUI.Maps.iOS;

Interface

{$IFDEF IOS}
Uses
   System.SysUtils, System.Types, System.Classes, System.UITypes,
   System.Generics.Collections, System.Math,
   Macapi.ObjectiveC,
   Macapi.Helpers,
   iOSapi.CocoaTypes,
   iOSapi.Foundation,
   iOSapi.UIKit,
   iOSapi.CoreLocation,
   iOSapi.MapKit,
   iOSapi.CoreGraphics,
   FMX.Types,
   FMX.Forms,
   FMX.Graphics,
   FMX.Platform.iOS,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Maps.Provider;

Type
   TNeoiOSMapProvider = Class;

   MKMapViewDelegate = Interface(IObjectiveC)
      ['{E43C8A06-5D59-4591-B789-5FE316C4F3DF}']
      [MethodName('mapView:regionDidChangeAnimated:')]
      Procedure mapViewRegionDidChangeAnimated(mapView: MKMapView; regionDidChangeAnimated: Boolean); cdecl;
      
      [MethodName('mapViewDidChangeVisibleRegion:')]
      Procedure mapViewDidChangeVisibleRegion(mapView: MKMapView); cdecl;
      
      [MethodName('mapViewDidFinishLoadingMap:')]
      Procedure mapViewDidFinishLoadingMap(mapView: MKMapView); cdecl;
      
      [MethodName('mapViewDidFinishRenderingMap:fullyRendered:')]
      Procedure mapViewDidFinishRenderingMap(mapView: MKMapView; fullyRendered: Boolean); cdecl;
      
      [MethodName('mapView:rendererForOverlay:')]
      Function  mapViewRendererForOverlay(mapView: MKMapView; rendererForOverlay: Pointer): MKOverlayRenderer; cdecl;
      
      [MethodName('mapView:didSelectOverlay:')]
      Procedure mapViewDidSelectOverlay(mapView: MKMapView; didSelectOverlay: Pointer); cdecl;

      [MethodName('handleMapTap:')]
      Procedure handleMapTap(gestureRecognizer: Pointer); cdecl;
   End;

   TNeoMapDelegate = Class(TOCLocal, MKMapViewDelegate)
   Private
      [Weak] FProvider : TNeoiOSMapProvider;
   Public
      Constructor Create(aProvider: TNeoiOSMapProvider);

      [MethodName('mapView:regionDidChangeAnimated:')]
      Procedure mapViewRegionDidChangeAnimated(mapView: MKMapView; regionDidChangeAnimated: Boolean); cdecl;
      
      [MethodName('mapViewDidChangeVisibleRegion:')]
      Procedure mapViewDidChangeVisibleRegion(mapView: MKMapView); cdecl;
      
      [MethodName('mapViewDidFinishLoadingMap:')]
      Procedure mapViewDidFinishLoadingMap(mapView: MKMapView); cdecl;
      
      [MethodName('mapViewDidFinishRenderingMap:fullyRendered:')]
      Procedure mapViewDidFinishRenderingMap(mapView: MKMapView; fullyRendered: Boolean); cdecl;
      
      [MethodName('mapView:rendererForOverlay:')]
      Function  mapViewRendererForOverlay(mapView: MKMapView; rendererForOverlay: Pointer): MKOverlayRenderer; cdecl;
      
      [MethodName('mapView:didSelectOverlay:')]
      Procedure mapViewDidSelectOverlay(mapView: MKMapView; didSelectOverlay: Pointer); cdecl;

      [MethodName('handleMapTap:')]
      Procedure handleMapTap(gestureRecognizer: Pointer); cdecl;
   End;

   TNeoiOSMapProvider = Class(TNeoMapProvider, INeoNativeZOrderControl)
   Private
      FMapView            : MKMapView;
      FContainer          : UIView;
      FDelegate           : TNeoMapDelegate;
      FControl            : TNeoCoreControl;
      FIsReady            : Boolean;
      FInitialSyncDone    : Boolean;
      FLastRect           : TRectF;
      FLastLocation       : TNeoMapCoordinate;
      FLastZoom           : Single;
      FLastTilt           : Single;
      FLastBearing        : Single;
      FLastControlOptions : TNeoMapControlOptions;
      FLastLayerOptions   : TNeoMapLayerOptions;
      FLastMapType        : TNeoMapType;
      FLastPolylines      : TArray<TNeoMapPolyline>;
      FLastPolygons       : TArray<TNeoMapPolygon>;
      FLastCircles        : TArray<TNeoMapCircle>;
      FLastPadding        : TRectF;
      FNativePolylines      : TDictionary<Pointer, Integer>;
      FNativeStatelessPolylines : TList<Pointer>;
      FNativePolygons       : TDictionary<Pointer, Integer>;
      FNativeCircles      : TDictionary<Pointer, Integer>;
      FRenderers          : TDictionary<Pointer, Pointer>;
      Function  AlphaColorToUIColor(const aColor: TAlphaColor): UIColor;
      Function  CoordinateToCLLocation(const aCoord: TNeoMapCoordinate): CLLocationCoordinate2D;
      Function  CalculateAdaptiveWidth(const aLine: TNeoMapPolyline; const aZoom: Single): Single;
      Function  FindPolylinePtr(const aIndex: Integer): Pointer;
      Function  FindPolygonPtr(const aIndex: Integer): Pointer;
      Function  FindCirclePtr(const aIndex: Integer): Pointer;
   Protected
      Const ZOOM_BASE_DISTANCE = 20000000.0;
      Procedure SetNativeZoom   (const aZoom: Single;    const aAnimate: Boolean; const aDuration: Integer);
      Procedure SetNativeTilt   (const aTilt: Single;    const aAnimate: Boolean; const aDuration: Integer);
      Procedure SetNativeBearing(const aBearing: Single; const aAnimate: Boolean; const aDuration: Integer);
   Public
      Constructor Create; override;
      Destructor  Destroy; override;
      Procedure Setup(const aControl: TNeoCoreControl); override;
      Procedure UpdateBounds(const aRect: TRectF; const aStatusBarHeight: Single); override;
      Procedure SyncState(const aState: TNeoMapState); override;
      Procedure SetVisible(const aValue: Boolean); override;
      Procedure UpdatePolylineStyle(const aIndex: Integer; const aColor: TAlphaColor; const aStroke: Single); override;
      Procedure UpdatePolygonStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single); override;
      Procedure UpdateCircleStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single; const aRadius: Double); override;
      Procedure UpdateGroundOverlayStyle(const aIndex: Integer; const aOpacity, aBearing: Single); override;
      Procedure SetPadding(const aL, aT, aR, aB: Single); override;
      Procedure CancelAnimations; override;
      Function  LatLngToPoint(const aCoord: TNeoMapCoordinate): TPointF; override;
      Function  PointToLatLng(const aPoint: TPointF): TNeoMapCoordinate; override;
      Function  GetMinZoomLevel: Single; override;
      Function  GetMaxZoomLevel: Single; override;
      Function  GetCurrentCoordinate: TNeoMapCoordinate; override;
      Function  GetCurrentZoom: Single; override;
      Function  GetCurrentTilt: Single; override;
      Function  GetCurrentBearing: Single; override;
      Procedure CreateMirrorMarkers(const aMarkers: TArray<TNeoMapMirrorRecord>); override;
      Procedure DestroyMirrorMarkers; override;
      { Overlay individual }
      Procedure AddNativePolyline(const aLine: TNeoMapPolyline); override;
      Procedure AddNativeStatelessPolyline(const aLine: TNeoMapPolyline); override;
      Procedure RemoveNativePolyline(const aIndex: Integer); override;
      Procedure ClearNativePolylines; override;
      Procedure ClearNativeStatelessPolylines; override;
      Procedure AddNativePolygon(const aPoly: TNeoMapPolygon); override;
      Procedure RemoveNativePolygon(const aIndex: Integer); override;
      Procedure ClearNativePolygons; override;
      Procedure AddNativeCircle(const aCircle: TNeoMapCircle); override;
      Procedure RemoveNativeCircle(const aIndex: Integer); override;
      Procedure ClearNativeCircles; override;

      { INeoNativeZOrderControl }
      Procedure BringNativeToFront;
      Procedure SendNativeToBack;

      { Sync granular }
      Procedure SyncCamera(const aLocation: TNeoMapCoordinate; const aZoom, aTilt, aBearing: Single; const aAnimate: Boolean; const aDuration: Integer); override;
      Procedure SyncCameraLocation(const aLocation: TNeoMapCoordinate); override;
      Procedure SyncCameraAttitude(const aAnchor: TNeoMapCoordinate; const aZoom, aTilt, aBearing: Single; const aAnimate: Boolean; const aDuration: Integer); override;
      Procedure SyncSettings(const aMapType: TNeoMapType; const aControl: TNeoMapControlOptions; const aGesture: TNeoMapGestureOptions; const aLayer: TNeoMapLayerOptions; const aPadding: TRectF); override;
      Procedure SyncCorners(const aTL, aTR, aBR, aBL: Single); Override;
      Procedure OnRegionChanged;
      Procedure OnRegionMoving;
   End;

{$ENDIF}

Implementation

{$IFDEF IOS}
Uses
   Macapi.ObjCRuntime,
   NeoUI.Ani,
   NeoUI.Map,
   NeoUI.NativeLayer;

Type
   THackMap = Class(TNeoMapView);

{ TNeoMapDelegate }

Constructor TNeoMapDelegate.Create(aProvider: TNeoiOSMapProvider);
Begin
Inherited Create;
FProvider := aProvider;
End;

Procedure TNeoMapDelegate.mapViewRegionDidChangeAnimated(mapView: MKMapView; regionDidChangeAnimated: Boolean);
Begin
If Assigned(FProvider) Then
   FProvider.OnRegionChanged;
End;

Procedure TNeoMapDelegate.mapViewDidChangeVisibleRegion(mapView: MKMapView);
Begin
If Assigned(FProvider) Then
   FProvider.OnRegionMoving;
End;

Procedure TNeoMapDelegate.mapViewDidFinishLoadingMap(mapView: MKMapView);
Begin
If Assigned(FProvider) Then
   FProvider.OnRegionChanged;
End;

Procedure TNeoMapDelegate.mapViewDidFinishRenderingMap(mapView: MKMapView; fullyRendered: Boolean);
Begin
If Assigned(FProvider) Then
   FProvider.OnRegionChanged;
End;

Function TNeoMapDelegate.mapViewRendererForOverlay(mapView: MKMapView; rendererForOverlay: Pointer): MKOverlayRenderer;
Var
   LOverlay         : Pointer;
   LPolyline        : MKPolyline;
   LPolyRenderer    : MKPolylineRenderer;
   LPolygon         : MKPolygon;
   LPolygonRenderer : MKPolygonRenderer;
   LCircle          : MKCircle;
   LCircleRenderer  : MKCircleRenderer;
   LIndex           : Integer;
   LCached          : Pointer;
Begin
Result := Nil;
If Not Assigned(FProvider) Then Exit;
LOverlay := rendererForOverlay;

If FProvider.FRenderers.TryGetValue(LOverlay, LCached) Then
   Exit(MKOverlayRenderer(LCached));

If TNSObject.Wrap(LOverlay).isKindOfClass(objc_getClass('MKPolyline')) Then
   Begin
   LPolyline     := TMKPolyline.Wrap(LOverlay);
   LPolyRenderer := TMKPolylineRenderer.Alloc;
   LPolyRenderer.initWithPolyline(LPolyline);
   
   If FProvider.FNativePolylines.TryGetValue(LOverlay, LIndex) Then
      Begin
      If (LIndex >= 0) And (LIndex < Length(FProvider.FLastPolylines)) Then
         Begin
         LPolyRenderer.setStrokeColor(FProvider.AlphaColorToUIColor(FProvider.FLastPolylines[LIndex].StrokeColor));
         LPolyRenderer.setLineWidth(FProvider.FLastPolylines[LIndex].Thickness);
         End;
      End;
   FProvider.FRenderers.Add(LOverlay, NSObjectToID(LPolyRenderer));
   Result := MKOverlayRenderer(LPolyRenderer);
   End
Else If TNSObject.Wrap(LOverlay).isKindOfClass(objc_getClass('MKPolygon')) Then
   Begin
   LPolygon         := TMKPolygon.Wrap(LOverlay);
   LPolygonRenderer := TMKPolygonRenderer.Alloc;
   LPolygonRenderer.initWithPolygon(LPolygon);
   
   If FProvider.FNativePolygons.TryGetValue(LOverlay, LIndex) Then
      Begin
      If (LIndex >= 0) And (LIndex < Length(FProvider.FLastPolygons)) Then
         Begin
         LPolygonRenderer.setFillColor(FProvider.AlphaColorToUIColor(FProvider.FLastPolygons[LIndex].FillColor));
         LPolygonRenderer.setStrokeColor(FProvider.AlphaColorToUIColor(FProvider.FLastPolygons[LIndex].StrokeColor));
         LPolygonRenderer.setLineWidth(FProvider.FLastPolygons[LIndex].Thickness);
         End;
      End;
   FProvider.FRenderers.Add(LOverlay, NSObjectToID(LPolygonRenderer));
   Result := MKOverlayRenderer(LPolygonRenderer);
   End
Else If TNSObject.Wrap(LOverlay).isKindOfClass(objc_getClass('MKCircle')) Then
   Begin
   LCircle         := TMKCircle.Wrap(LOverlay);
   LCircleRenderer := TMKCircleRenderer.Alloc;
   LCircleRenderer.initWithCircle(LCircle);

   If FProvider.FNativeCircles.TryGetValue(LOverlay, LIndex) Then
      Begin
      If (LIndex >= 0) And (LIndex < Length(FProvider.FLastCircles)) Then
         Begin
         LCircleRenderer.setFillColor(FProvider.AlphaColorToUIColor(FProvider.FLastCircles[LIndex].FillColor));
         LCircleRenderer.setStrokeColor(FProvider.AlphaColorToUIColor(FProvider.FLastCircles[LIndex].StrokeColor));
         LCircleRenderer.setLineWidth(FProvider.FLastCircles[LIndex].Thickness);
         End;
      End;
   FProvider.FRenderers.Add(LOverlay, NSObjectToID(LCircleRenderer));
   Result := MKOverlayRenderer(LCircleRenderer);
   End;
End;

Procedure TNeoMapDelegate.mapViewDidSelectOverlay(mapView: MKMapView; didSelectOverlay: Pointer);
Var
   LOverlay : Pointer;
   LIndex   : Integer;
Begin
If Not Assigned(FProvider) Or Not Assigned(FProvider.FControl) Then Exit;
LOverlay := didSelectOverlay;

If TNSObject.Wrap(LOverlay).isKindOfClass(objc_getClass('MKPolyline')) Then
   Begin
   If FProvider.FNativePolylines.TryGetValue(LOverlay, LIndex) Then
      If (LIndex >= 0) And (LIndex < Length(FProvider.FLastPolylines)) Then
         THackMap(FProvider.FControl).DoPolylineClick(FProvider.FLastPolylines[LIndex].Name);
   End
Else 
If TNSObject.Wrap(LOverlay).isKindOfClass(objc_getClass('MKPolygon')) Then
   Begin
   If FProvider.FNativePolygons.TryGetValue(LOverlay, LIndex) Then
      If (LIndex >= 0) And (LIndex < Length(FProvider.FLastPolygons)) Then
         THackMap(FProvider.FControl).DoPolygonClick(FProvider.FLastPolygons[LIndex].Name);
   End
Else 
If TNSObject.Wrap(LOverlay).isKindOfClass(objc_getClass('MKCircle')) Then
   Begin
   If FProvider.FNativeCircles.TryGetValue(LOverlay, LIndex) Then
      If (LIndex >= 0) And (LIndex < Length(FProvider.FLastCircles)) Then
         THackMap(FProvider.FControl).DoCircleClick(FProvider.FLastCircles[LIndex].Name);
   End;
End;

{ Distancia de um ponto a um segmento de reta (em coordenadas de tela) }
Function SegmentDistance(const P, A, B: CGPoint): Single;
Var
   L2, Tx, Ty, T : Single;
Begin
L2 := Sqr(B.x - A.x) + Sqr(B.y - A.y);
If L2 < 0.0001 Then
   Begin Result := Sqrt(Sqr(P.x-A.x) + Sqr(P.y-A.y)); Exit; End;
T  := ((P.x - A.x) * (B.x - A.x) + (P.y - A.y) * (B.y - A.y)) / L2;
T  := Max(0.0, Min(1.0, T));
Tx := A.x + T * (B.x - A.x);
Ty := A.y + T * (B.y - A.y);
Result := Sqrt(Sqr(P.x - Tx) + Sqr(P.y - Ty));
End;

Procedure TNeoMapDelegate.handleMapTap(gestureRecognizer: Pointer); cdecl;
Var
   LGesture   : UITapGestureRecognizer;
   LTapPt     : CGPoint;
   LCoord     : TNeoMapCoordinate;
   LHit       : Boolean;
   LHitDist   : Single;
   LDist      : Single;
   I, J       : Integer;
   LIdx       : Integer;
   LSP1, LSP2 : CGPoint;
   LRadiusDeg : Double;
   LCenterN   : CLLocationCoordinate2D;
Begin
If Not Assigned(FProvider) Or Not Assigned(FProvider.FControl) Then Exit;
If Not Assigned(FProvider.FMapView) Then Exit;
If gestureRecognizer = Nil Then Exit;

Try
   LGesture := TUITapGestureRecognizer.Wrap(gestureRecognizer);
   LTapPt   := LGesture.locationInView(FProvider.FMapView);
   
   { Usar o helper do provider para converter ponto em coordenada }
   LCoord   := FProvider.PointToLatLng(TPointF.Create(LTapPt.x, LTapPt.y));

{ 1. Testar Poligonos - hit test via screen distance ao bounding box }
For I := 0 To High(FProvider.FLastPolygons) Do
   Begin
   If Not FProvider.FLastPolygons[I].Clickable Then Continue;
   If Length(FProvider.FLastPolygons[I].Points) < 3 Then Continue;
   { Testar se o ponto esta dentro do poligono usando ray casting em tela }
   LHit := False;
   J := Length(FProvider.FLastPolygons[I].Points) - 1;
   For LIdx := 0 To Length(FProvider.FLastPolygons[I].Points) - 1 Do
      Begin
      LSP1 := FProvider.FMapView.convertCoordinate(FProvider.CoordinateToCLLocation(FProvider.FLastPolygons[I].Points[LIdx]), FProvider.FMapView);
      LSP2 := FProvider.FMapView.convertCoordinate(FProvider.CoordinateToCLLocation(FProvider.FLastPolygons[I].Points[J]), FProvider.FMapView);
      If ((LSP1.y > LTapPt.y) <> (LSP2.y > LTapPt.y)) And
         (LTapPt.x < (LSP2.x - LSP1.x) * (LTapPt.y - LSP1.y) / (LSP2.y - LSP1.y) + LSP1.x) Then
         LHit := Not LHit;
      J := LIdx;
      End;
   If LHit Then
      Begin
      THackMap(FProvider.FControl).DoPolygonClick(FProvider.FLastPolygons[I].Name);
      Exit;
      End;
   End;

{ 2. Testar Circulos via distancia ao centro }
For I := 0 To High(FProvider.FLastCircles) Do
   Begin
   If Not FProvider.FLastCircles[I].Clickable Then Continue;
   LSP1   := FProvider.FMapView.convertCoordinate(FProvider.CoordinateToCLLocation(FProvider.FLastCircles[I].Center), FProvider.FMapView);
   { Raio em metros -> pixels: usar um ponto a norte do centro para calcular escala }
   LDist  := Sqrt(Sqr(LTapPt.x - LSP1.x) + Sqr(LTapPt.y - LSP1.y));
   { Estimativa: 1 grau lat ~ 111320m; FLastCircles[I].Radius em metros }
   LRadiusDeg         := FProvider.FLastCircles[I].Radius / 111320.0;
   LCenterN.latitude  := FProvider.FLastCircles[I].Center.Latitude + LRadiusDeg;
   LCenterN.longitude := FProvider.FLastCircles[I].Center.Longitude;
   LSP2 := FProvider.FMapView.convertCoordinate(LCenterN, FProvider.FMapView);
   LHitDist := Sqrt(Sqr(LSP2.x - LSP1.x) + Sqr(LSP2.y - LSP1.y));
   If LDist <= LHitDist Then
      Begin
      THackMap(FProvider.FControl).DoCircleClick(FProvider.FLastCircles[I].Name);
      Exit;
      End;
   End;

{ 3. Testar Polylines via CGPathCreateCopyByStrokingPath }
For I := 0 To High(FProvider.FLastPolylines) Do
   Begin
   If Not FProvider.FLastPolylines[I].Clickable Then Continue;
   LHitDist := FProvider.FLastPolylines[I].Thickness / 2.0 + 8.0;
   If Length(FProvider.FLastPolylines[I].Points) < 2 Then Continue;
   For J := 0 To Length(FProvider.FLastPolylines[I].Points) - 2 Do
      Begin
      LSP1 := FProvider.FMapView.convertCoordinate(FProvider.CoordinateToCLLocation(FProvider.FLastPolylines[I].Points[J]), FProvider.FMapView);
      LSP2 := FProvider.FMapView.convertCoordinate(FProvider.CoordinateToCLLocation(FProvider.FLastPolylines[I].Points[J+1]), FProvider.FMapView);
      LDist := SegmentDistance(LTapPt, LSP1, LSP2);
      If LDist <= LHitDist Then
         Begin
         THackMap(FProvider.FControl).DoPolylineClick(FProvider.FLastPolylines[I].Name);
         Exit;
         End;
      End;
   End;

{ 4. Clique no mapa vazio }
THackMap(FProvider.FControl).DoMapClick(LCoord);
Except
   { Silent fail to avoid aborting the app on native callback }
End;
End;

{ TNeoiOSMapProvider }

Constructor TNeoiOSMapProvider.Create;
Begin
Inherited;
FIsReady         := False;
FInitialSyncDone := False;
FNativePolylines := TDictionary<Pointer, Integer>.Create;
FNativeStatelessPolylines := TList<Pointer>.Create;
FNativePolygons  := TDictionary<Pointer, Integer>.Create;
FNativeCircles   := TDictionary<Pointer, Integer>.Create;
FRenderers        := TDictionary<Pointer, Pointer>.Create;
End;

Destructor TNeoiOSMapProvider.Destroy;
Begin
If Assigned(FMapView) Then
   Begin
   FMapView.setDelegate(Nil);
   FMapView.removeFromSuperview;
   FMapView := Nil;
   End;
If Assigned(FDelegate) Then
   FDelegate.Free;
FNativePolylines.Free;
FNativeStatelessPolylines.Free;
FNativePolygons.Free;
FNativeCircles.Free;
FRenderers.Free;
Inherited;
End;

Function TNeoiOSMapProvider.AlphaColorToUIColor(const aColor: TAlphaColor): UIColor;
Var
   R, G, B, A : Single;
Begin
R := TAlphaColorRec(aColor).R / 255.0;
G := TAlphaColorRec(aColor).G / 255.0;
B := TAlphaColorRec(aColor).B / 255.0;
A := TAlphaColorRec(aColor).A / 255.0;
Result := TUIColor.Wrap(TUIColor.OCClass.colorWithRed(R, G, B, A));
End;

Function TNeoiOSMapProvider.CoordinateToCLLocation(const aCoord: TNeoMapCoordinate): CLLocationCoordinate2D;
Begin
Result.latitude  := aCoord.Latitude;
Result.longitude := aCoord.Longitude;
End;

Procedure TNeoiOSMapProvider.Setup(const aControl: TNeoCoreControl);
Var
   LForm       : TCommonCustomForm;
   LRootView   : UIView;
   LWindow     : UIWindow;
   LTapGesture : UITapGestureRecognizer;
Begin
FControl := aControl;
If (FControl.PropScene = Nil) Then Exit;
LForm := TCommonCustomForm(FControl.PropScene.GetObject);
If Assigned(LForm) Then
   Begin
   LRootView := WindowHandleToPlatform(LForm.Handle).View;
   LWindow   := WindowHandleToPlatform(LForm.Handle).Wnd;
   
   FMapView  := TMKMapView.Wrap(TMKMapView.Alloc.initWithFrame(CGRectMake(0, 0, 100, 100)));
   FDelegate := TNeoMapDelegate.Create(Self);
   FMapView.setDelegate(FDelegate.GetObjectID);
   FMapView.setShowsUserLocation(False);
   LTapGesture := TUITapGestureRecognizer.Wrap(
      TUITapGestureRecognizer.Alloc.initWithTarget(FDelegate.GetObjectID, sel_getUid('handleMapTap:')));
   FMapView.addGestureRecognizer(LTapGesture);
   
   If Assigned(LWindow) Then
      LWindow.addSubview(FMapView)
   Else If Assigned(LRootView) Then
      LRootView.addSubview(FMapView);

   TNeoNativeLayerManager.AttachBackgroundView(Pointer(FMapView));
      
   FIsReady := True;
   End;
End;

Procedure TNeoiOSMapProvider.UpdateBounds(const aRect: TRectF; const aStatusBarHeight: Single);
Var
   LMap   : THackMap;
   LState : TNeoMapState;
Begin
If Not Assigned(FMapView) Then 
   Begin
   Setup(FControl);
   If Not Assigned(FMapView) Then Exit;
   End;
   
If aRect.EqualsTo(FLastRect) Then Exit;
FLastRect := aRect;
FMapView.setFrame(CGRectMake(aRect.Left, aRect.Top, aRect.Width, aRect.Height));
//FMapView.layoutIfNeeded;

If FControl Is TNeoMapView Then
   SyncCorners(TNeoMapView(FControl).PropCorners.TL, TNeoMapView(FControl).PropCorners.TR, TNeoMapView(FControl).PropCorners.BR, TNeoMapView(FControl).PropCorners.BL);

If (Not FInitialSyncDone) And (FControl Is TNeoMapView) Then
   Begin
   FInitialSyncDone := True;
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
   LState.Polygons       := LMap.PropPolygons.ToArray;
   LState.Circles        := LMap.PropCircles.ToArray;
   LState.Padding        := LMap.PropMapPadding;
   LState.CornerWidth    := LMap.PropCornerRadius;
   SyncState(LState);
   LMap.DoMapReady;
   End;
End;

Procedure TNeoiOSMapProvider.SyncState(const aState: TNeoMapState);
Var
   I: Integer;
Begin
If Not FIsReady Then Exit;
SyncCamera  (TNeoMapCoordinate.Create(aState.Location.Latitude, aState.Location.Longitude), aState.Zoom, aState.Tilt, aState.Bearing, aState.Animate, aState.Duration);
SyncSettings(aState.MapType, aState.ControlOptions, aState.GestureOptions, aState.LayerOptions, aState.Padding);
SyncCorners (aState.Corners.TL, aState.Corners.TR, aState.Corners.BR, aState.Corners.BL);

{ Re-add initial overlays if any }
ClearNativePolylines;
For I := 0 To High(aState.Polylines) Do AddNativePolyline(aState.Polylines[I]);

ClearNativePolygons;
For I := 0 To High(aState.Polygons) Do AddNativePolygon(aState.Polygons[I]);

ClearNativeCircles;
For I := 0 To High(aState.Circles) Do AddNativeCircle(aState.Circles[I]);
End;

Procedure TNeoiOSMapProvider.SetVisible(const aValue: Boolean);
Begin
If Assigned(FMapView) Then
   FMapView.setHidden(Not aValue);
End;

{ Helpers para buscar ponteiro nativo pelo indice no dicionario }
Function TNeoiOSMapProvider.FindPolylinePtr(const aIndex: Integer): Pointer;
Var LPair : TPair<Pointer, Integer>;
Begin
Result := Nil;
For LPair In FNativePolylines Do
   If LPair.Value = aIndex Then Begin Result := LPair.Key; Break; End;
End;

Function TNeoiOSMapProvider.FindPolygonPtr(const aIndex: Integer): Pointer;
Var LPair : TPair<Pointer, Integer>;
Begin
Result := Nil;
For LPair In FNativePolygons Do
   If LPair.Value = aIndex Then Begin Result := LPair.Key; Break; End;
End;

Function TNeoiOSMapProvider.FindCirclePtr(const aIndex: Integer): Pointer;
Var LPair : TPair<Pointer, Integer>;
Begin
Result := Nil;
For LPair In FNativeCircles Do
   If LPair.Value = aIndex Then Begin Result := LPair.Key; Break; End;
End;

Procedure TNeoiOSMapProvider.UpdatePolylineStyle(const aIndex: Integer; const aColor: TAlphaColor; const aStroke: Single);
Var
   LPtr      : Pointer;
   LRenderer : MKPolylineRenderer;
Begin
If Not FIsReady Then Exit;
LPtr := FindPolylinePtr(aIndex);
If LPtr = Nil Then Exit;
LRenderer := TMKPolylineRenderer.Wrap(FMapView.rendererForOverlay(LPtr));
If Assigned(LRenderer) Then
   Begin
   LRenderer.setStrokeColor(AlphaColorToUIColor(aColor));
   LRenderer.setLineWidth(aStroke);
   LRenderer.setNeedsDisplay;
   End;
End;

Procedure TNeoiOSMapProvider.AddNativeStatelessPolyline(const aLine: TNeoMapPolyline);
Var
   LPointList : array of CLLocationCoordinate2D;
   LPoly      : MKPolyline;
   J          : Integer;
   LPolyRenderer: MKPolylineRenderer;
Begin
If Not FIsReady Then Exit;
If Length(aLine.Points) = 0 Then Exit;

SetLength(LPointList, Length(aLine.Points));
For J := 0 To High(aLine.Points) Do
   LPointList[J] := CoordinateToCLLocation(aLine.Points[J]);

LPoly := TMKPolyline.Wrap(
   TMKPolyline.OCClass.polylineWithCoordinates(@LPointList[0], Length(LPointList)));

LPolyRenderer := TMKPolylineRenderer.Alloc;
LPolyRenderer.initWithPolyline(LPoly);
LPolyRenderer.setStrokeColor(AlphaColorToUIColor(aLine.StrokeColor));
LPolyRenderer.setLineWidth(aLine.Thickness);

FNativeStatelessPolylines.Add((LPoly As ILocalObject).GetObjectID);
FRenderers.Add((LPoly As ILocalObject).GetObjectID, NSObjectToID(LPolyRenderer));

FMapView.addOverlay(NSObjectToID(LPoly));
End;

Procedure TNeoiOSMapProvider.UpdatePolygonStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single);
Var
   LPtr      : Pointer;
   LRenderer : MKPolygonRenderer;
Begin
If Not FIsReady Then Exit;
LPtr := FindPolygonPtr(aIndex);
If LPtr = Nil Then Exit;
LRenderer := TMKPolygonRenderer.Wrap(FMapView.rendererForOverlay(LPtr));
If Assigned(LRenderer) Then
   Begin
   LRenderer.setFillColor(AlphaColorToUIColor(aFill));
   LRenderer.setStrokeColor(AlphaColorToUIColor(aStroke));
   LRenderer.setLineWidth(aThickness);
   LRenderer.setNeedsDisplay;
   End;
End;

Procedure TNeoiOSMapProvider.UpdateCircleStyle(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single; const aRadius: Double);
Var
   LPtr      : Pointer;
   LCircle   : MKCircle;
   LRenderer : MKCircleRenderer;
Begin
If Not FIsReady Then Exit;
LPtr := FindCirclePtr(aIndex);
If LPtr = Nil Then Exit;
{ MKCircle tem raio imutavel - se raio mudou, recria o overlay }
If (aIndex >= 0) And (aIndex < Length(FLastCircles)) And
   Not SameValue(FLastCircles[aIndex].Radius, aRadius, 0.1) Then
   Begin
   FMapView.removeOverlay(LPtr);
   FNativeCircles.Remove(LPtr);
   LCircle := TMKCircle.Wrap(TMKCircle.OCClass.circleWithCenterCoordinate(
      CoordinateToCLLocation(FLastCircles[aIndex].Center), aRadius));
   FNativeCircles.Add((LCircle As ILocalObject).GetObjectID, aIndex);
   FMapView.addOverlay(NSObjectToID(LCircle));
   FLastCircles[aIndex].Radius := aRadius;
   Exit;
   End;
LRenderer := TMKCircleRenderer.Wrap(FMapView.rendererForOverlay(LPtr));
If Assigned(LRenderer) Then
   Begin
   LRenderer.setFillColor(AlphaColorToUIColor(aFill));
   LRenderer.setStrokeColor(AlphaColorToUIColor(aStroke));
   LRenderer.setLineWidth(aThickness);
   LRenderer.setNeedsDisplay;
   End;
End;

Procedure TNeoiOSMapProvider.UpdateGroundOverlayStyle(const aIndex: Integer; const aOpacity, aBearing: Single);
Begin
End;

Procedure TNeoiOSMapProvider.SetPadding(const aL, aT, aR, aB: Single);
Var
   LInsets : UIEdgeInsets;
Begin
FLastPadding := RectF(aL, aT, aR, aB);
If Assigned(FMapView) Then
   Begin
   LInsets.top    := aT;
   LInsets.left   := aL;
   LInsets.bottom := aB;
   LInsets.right  := aR;
   FMapView.setLayoutMargins(LInsets);
   End;
End;

Procedure TNeoiOSMapProvider.CancelAnimations;
Begin
If Assigned(FMapView) Then
   FMapView.setRegion(FMapView.region, False);
End;

Function TNeoiOSMapProvider.LatLngToPoint(const aCoord: TNeoMapCoordinate): TPointF;
Var
   LPoint : CGPoint;
Begin
If Assigned(FMapView) Then
   Begin
   LPoint := FMapView.convertCoordinate(CoordinateToCLLocation(aCoord), FMapView);
   Result := TPointF.Create(LPoint.x, LPoint.y);
   End
Else
   Result := TPointF.Zero;
End;

Function TNeoiOSMapProvider.PointToLatLng(const aPoint: TPointF): TNeoMapCoordinate;
Var
   LCoord : CLLocationCoordinate2D;
Begin
If Assigned(FMapView) Then
   Begin
   LCoord := FMapView.convertPoint(CGPointMake(aPoint.X, aPoint.Y), FMapView);
   Result := TNeoMapCoordinate.Create(LCoord.latitude, LCoord.longitude);
   End
Else
   Result := TNeoMapCoordinate.Zero;
End;

Function TNeoiOSMapProvider.GetMinZoomLevel: Single;
Begin
Result := 0;
End;

Function TNeoiOSMapProvider.GetMaxZoomLevel: Single;
Begin
Result := 20;
End;

Function TNeoiOSMapProvider.GetCurrentCoordinate: TNeoMapCoordinate;
Begin
If Assigned(FMapView) Then
   Result := TNeoMapCoordinate.Create(FMapView.centerCoordinate.latitude, FMapView.centerCoordinate.longitude)
Else
   Result := TNeoMapCoordinate.Zero;
End;

Function TNeoiOSMapProvider.GetCurrentZoom: Single;
Begin
If Assigned(FMapView) And (FMapView.camera.altitude > 0) Then
   Result := Log2(ZOOM_BASE_DISTANCE / FMapView.camera.altitude) + 1.0
Else
   Result := 1.0;
End;

Function TNeoiOSMapProvider.GetCurrentTilt: Single;
Begin
If Assigned(FMapView) Then
   Result := FMapView.camera.pitch
Else
   Result := 0;
End;

Function TNeoiOSMapProvider.GetCurrentBearing: Single;
Begin
If Assigned(FMapView) Then
   Result := FMapView.camera.heading
Else
   Result := 0;
End;

Function TNeoiOSMapProvider.CalculateAdaptiveWidth(const aLine: TNeoMapPolyline; const aZoom: Single): Single;
Begin
{ Mesma formula do Android - espessura proporcional ao zoom }
If aZoom >= 15.0 Then
   Result := aLine.Thickness
Else If aZoom <= 2.0 Then
   Result := 1.0
Else
   Result := 1.0 + (aLine.Thickness - 1.0) * (aZoom - 2.0) / 13.0;
End;

Procedure TNeoiOSMapProvider.CreateMirrorMarkers(const aMarkers: TArray<TNeoMapMirrorRecord>);
Begin
End;

Procedure TNeoiOSMapProvider.DestroyMirrorMarkers;
Begin
End;

Procedure TNeoiOSMapProvider.OnRegionMoving;
Var
   LMap      : THackMap;
   LZoom     : Single;
   LWidth    : Single;
   I         : Integer;
   LPtr      : Pointer;
   LRenderer : MKPolylineRenderer;
Begin
If Not Assigned(FControl) Then Exit;
LMap           := THackMap(FControl);
FLastLocation  := GetCurrentCoordinate;
FLastZoom      := GetCurrentZoom;
FLastTilt      := GetCurrentTilt;
FLastBearing   := GetCurrentBearing;
LZoom          := FLastZoom;
LMap.FLocation := FLastLocation;
LMap.FZoom     := FLastZoom;
LMap.FTilt     := FLastTilt;
LMap.FBearing  := FLastBearing;

{ Atualiza espessura das polilinhas durante o movimento para feedback visual fluido }
For I := 0 To High(FLastPolylines) Do
   Begin
   If Not FLastPolylines[I].AdaptiveStroke Then Continue;
   LPtr := FindPolylinePtr(I);
   If LPtr <> Nil Then
      Begin
      LRenderer := TMKPolylineRenderer.Wrap(FMapView.rendererForOverlay(LPtr));
      If Assigned(LRenderer) Then
         Begin
         LWidth := CalculateAdaptiveWidth(FLastPolylines[I], LZoom);
         LRenderer.setLineWidth(LWidth);
         LRenderer.setNeedsDisplay;
         End;
      End;
   End;

LMap.DoCameraChanged(FControl, False);
LMap.DoCameraMove;
End;

Procedure TNeoiOSMapProvider.OnRegionChanged;
Var
   LMap : THackMap;
Begin
If Not Assigned(FControl) Then Exit;
LMap           := THackMap(FControl);
FLastLocation  := GetCurrentCoordinate;
FLastZoom      := GetCurrentZoom;
FLastTilt      := GetCurrentTilt;
FLastBearing   := GetCurrentBearing;
LMap.FLocation := FLastLocation;
LMap.FZoom     := FLastZoom;
LMap.FTilt     := FLastTilt;
LMap.FBearing  := FLastBearing;

LMap.DoCameraChanged(FControl, False);
LMap.DoCameraIdle;
End;

Procedure TNeoiOSMapProvider.SetNativeZoom(const aZoom: Single; const aAnimate: Boolean; const aDuration: Integer);
Var
   LStop : Double;
Begin
LStop := ZOOM_BASE_DISTANCE / Power(2, aZoom - 1.0);
If aAnimate Then
   Begin
   TNeoAnimator.AnimateFloat(FMapView.camera.altitude, LStop, aDuration / 1000.0,
      Procedure(aID : Integer; aValue : Single)
      Begin
      FMapView.camera.setAltitude(aValue);
      End);
   End
Else
   FMapView.camera.setAltitude(LStop);
End;

Procedure TNeoiOSMapProvider.SetNativeTilt(const aTilt: Single; const aAnimate: Boolean; const aDuration: Integer);
Begin
If aAnimate Then
   Begin
   TNeoAnimator.AnimateFloat(FMapView.camera.pitch, aTilt, aDuration / 1000.0,
      Procedure(aID : Integer; aValue : Single)
      Begin
      FMapView.camera.setPitch(aValue);
      End);
   End
Else
   FMapView.camera.setPitch(aTilt);
End;

Procedure TNeoiOSMapProvider.SetNativeBearing(const aBearing: Single; const aAnimate: Boolean; const aDuration: Integer);
Begin
If aAnimate Then
   Begin
   TNeoAnimator.AnimateFloat(FMapView.camera.heading, aBearing, aDuration / 1000.0,
      Procedure(aID : Integer; aValue : Single)
      Begin
      FMapView.camera.setHeading(aValue);
      End);
   End
Else
   FMapView.camera.setHeading(aBearing);
End;

Procedure TNeoiOSMapProvider.SyncCamera(const aLocation: TNeoMapCoordinate; const aZoom, aTilt, aBearing: Single; const aAnimate: Boolean; const aDuration: Integer);
Var
   LCoord        : CLLocationCoordinate2D;
   LStart        : TPointF;
   LStop         : TPointF;
   LOffsetCoord  : TNeoMapCoordinate;
   LVisualCenter : TPointF;
Begin
If Not FIsReady Then Exit;
If (aLocation.Latitude = 0) And (aLocation.Longitude = 0) Then Exit;
If Not ((aLocation.Latitude = FMapView.camera.centerCoordinate.latitude) And
         (aLocation.Longitude = FMapView.camera.centerCoordinate.longitude)) Then
   Begin
   If aAnimate Then
   Begin
   LStart := TPointF.Create(FMapView.camera.centerCoordinate.latitude, FMapView.camera.centerCoordinate.longitude);
   LStop  := TPointF.Create(aLocation.Latitude, aLocation.Longitude);
   TNeoAnimator.AnimatePoint(LStart, LStop, aDuration / 1000.0,
      Procedure(aID : Integer; aPoint : TPointF)
      Var
         LPos : CLLocationCoordinate2D;
      Begin
      LPos.latitude  := aPoint.X;
      LPos.longitude := aPoint.Y;
      FMapView.camera.setCenterCoordinate(LPos);
      End);
   End
Else
   Begin
   LCoord.latitude  := aLocation.Latitude;
   LCoord.longitude := aLocation.Longitude;
   FMapView.camera.setCenterCoordinate(LCoord);
   If Not FLastPadding.IsEmpty Then
      Begin
      LVisualCenter.X  := (FMapView.bounds.size.width / 2)  - (FLastPadding.Left - FLastPadding.Right) / 2;
      LVisualCenter.Y  := (FMapView.bounds.size.height / 2) - (FLastPadding.Top - FLastPadding.Bottom) / 2;
      LOffsetCoord     := PointToLatLng(LVisualCenter);
      LCoord.latitude  := LOffsetCoord.Latitude;
      LCoord.longitude := LOffsetCoord.Longitude;
      FMapView.camera.setCenterCoordinate(LCoord);
      End;
   End;
   End;
SetNativeZoom   (aZoom,    aAnimate, aDuration);
SetNativeTilt   (aTilt,    aAnimate, aDuration);
SetNativeBearing(aBearing, aAnimate, aDuration);
End;

Procedure TNeoiOSMapProvider.SyncCameraLocation(const aLocation: TNeoMapCoordinate);
Var
   LCoord        : CLLocationCoordinate2D;
   LOffsetCoord  : TNeoMapCoordinate;
   LVisualCenter : TPointF;
Begin
If Not FIsReady Then Exit;
If (aLocation.Latitude = 0) And (aLocation.Longitude = 0) Then Exit;
LCoord.latitude  := aLocation.Latitude;
LCoord.longitude := aLocation.Longitude;
FMapView.camera.setCenterCoordinate(LCoord);
If Not FLastPadding.IsEmpty Then
   Begin
   LVisualCenter.X  := (FMapView.bounds.size.width / 2)  - (FLastPadding.Left - FLastPadding.Right) / 2;
   LVisualCenter.Y  := (FMapView.bounds.size.height / 2) - (FLastPadding.Top - FLastPadding.Bottom) / 2;
   LOffsetCoord     := PointToLatLng(LVisualCenter);
   LCoord.latitude  := LOffsetCoord.Latitude;
   LCoord.longitude := LOffsetCoord.Longitude;
   FMapView.camera.setCenterCoordinate(LCoord);
   End;
End;

Procedure TNeoiOSMapProvider.SyncCameraAttitude(const aAnchor: TNeoMapCoordinate; const aZoom, aTilt, aBearing: Single; const aAnimate: Boolean; const aDuration: Integer);
Begin
If Not FIsReady Then Exit;
SyncCameraLocation(aAnchor);
SetNativeZoom   (aZoom,    aAnimate, aDuration);
SetNativeTilt   (aTilt,    aAnimate, aDuration);
SetNativeBearing(aBearing, False, 0);
End;

Procedure TNeoiOSMapProvider.SyncSettings(const aMapType: TNeoMapType; const aControl: TNeoMapControlOptions; const aGesture: TNeoMapGestureOptions; const aLayer: TNeoMapLayerOptions; const aPadding: TRectF);
Var
   LMapType : MKMapType;
Begin
If Not FIsReady Then Exit;
Case aMapType Of
   TNeoMapType.Normal    : LMapType := MKMapTypeStandard;
   TNeoMapType.Satellite : LMapType := MKMapTypeSatellite;
   TNeoMapType.Hybrid    : LMapType := MKMapTypeHybrid;
   TNeoMapType.Terrain   : LMapType := MKMapTypeStandard;
   Else LMapType := MKMapTypeStandard;
   End;
If FMapView.mapType <> LMapType Then
   FMapView.setMapType(LMapType);
FMapView.setZoomEnabled(TNeoMapGestureOption.goZoom in aGesture);
FMapView.setScrollEnabled(TNeoMapGestureOption.goScroll in aGesture);
FMapView.setRotateEnabled(TNeoMapGestureOption.goRotate in aGesture);
FMapView.setPitchEnabled(TNeoMapGestureOption.goTilt in aGesture);
FMapView.setShowsTraffic(TNeoMapLayerOption.loTraffic in aLayer);
FMapView.setShowsBuildings(TNeoMapLayerOption.loBuildings in aLayer);
FMapView.setShowsUserLocation(TNeoMapLayerOption.loUserLocation in aLayer);
If TNeoMapLayerOption.loFollowWithHeading in aLayer Then
   FMapView.setUserTrackingMode(MKUserTrackingModeFollowWithHeading, True)
Else If TNeoMapLayerOption.loUserLocation in aLayer Then
   FMapView.setUserTrackingMode(MKUserTrackingModeFollow, True)
Else
   FMapView.setUserTrackingMode(MKUserTrackingModeNone, False);
FMapView.setShowsPointsOfInterest(TNeoMapLayerOption.loPointsOfInterest in aLayer);
FMapView.setShowsCompass(TNeoMapControlOption.coCompass in aControl);
SetPadding(aPadding.Left, aPadding.Top, aPadding.Right, aPadding.Bottom);
End;

Procedure TNeoiOSMapProvider.SyncCorners(const aTL, aTR, aBR, aBL: Single);
Var
   LMax : Single;
Begin
If Not Assigned(FMapView) Then Exit;
LMax := Max(aTL, Max(aTR, Max(aBR, aBL)));
If LMax > 0 Then
   Begin
   FMapView.layer.setCornerRadius(LMax);
   FMapView.layer.setMasksToBounds(True);
   End
Else
   Begin
   FMapView.layer.setCornerRadius(0);
   FMapView.layer.setMasksToBounds(False);
   End;
End;

Procedure TNeoiOSMapProvider.AddNativePolyline(const aLine: TNeoMapPolyline);
Var
   LPointList : array of CLLocationCoordinate2D;
   LPoly      : MKPolyline;
   J          : Integer;
Begin
If Not FIsReady Then Exit;
If Length(aLine.Points) = 0 Then Exit;
FLastPolylines := FLastPolylines + [aLine];
SetLength(LPointList, Length(aLine.Points));
For J := 0 To High(aLine.Points) Do
   LPointList[J] := CoordinateToCLLocation(aLine.Points[J]);
LPoly := TMKPolyline.Wrap(
   TMKPolyline.OCClass.polylineWithCoordinates(@LPointList[0], Length(LPointList)));
FNativePolylines.Add((LPoly as ILocalObject).GetObjectID, Length(FLastPolylines) - 1);
FMapView.addOverlay(NSObjectToID(LPoly));
End;

Procedure TNeoiOSMapProvider.RemoveNativePolyline(const aIndex: Integer);
Var
   LPtr : Pointer;
Begin
If Not FIsReady Then Exit;
LPtr := FindPolylinePtr(aIndex);
If LPtr <> Nil Then
   Begin
   FMapView.removeOverlay(LPtr);
   FNativePolylines.Remove(LPtr);
   FRenderers.Remove(LPtr);
   End;
If (aIndex >= 0) And (aIndex < Length(FLastPolylines)) Then
   Delete(FLastPolylines, aIndex, 1);
End;

Procedure TNeoiOSMapProvider.ClearNativeStatelessPolylines;
Var
   LPtr : Pointer;
Begin
If Not FIsReady Then Exit;

For LPtr In FNativeStatelessPolylines Do
   Begin
   FMapView.removeOverlay(LPtr);
   FRenderers.Remove(LPtr);
   End;

FNativeStatelessPolylines.Clear;
End;

Procedure TNeoiOSMapProvider.ClearNativePolylines;
Var
   LPair : TPair<Pointer, Integer>;
   LPtr  : Pointer;
Begin
If Not FIsReady Then Exit;

For LPair In FNativePolylines Do
   FMapView.removeOverlay(LPair.Key);

For LPtr In FNativeStatelessPolylines Do
   Begin
   FMapView.removeOverlay(LPtr);
   FRenderers.Remove(LPtr);
   End;

FNativePolylines.Clear;
FNativeStatelessPolylines.Clear;
FRenderers.Clear;
FLastPolylines := Nil;
End;

Procedure TNeoiOSMapProvider.AddNativePolygon(const aPoly: TNeoMapPolygon);
Var
   LPointList : array of CLLocationCoordinate2D;
   LPolygon   : MKPolygon;
   J          : Integer;
Begin
If Not FIsReady Then Exit;
If Length(aPoly.Points) = 0 Then Exit;
FLastPolygons := FLastPolygons + [aPoly];
SetLength(LPointList, Length(aPoly.Points));
For J := 0 To High(aPoly.Points) Do
   LPointList[J] := CoordinateToCLLocation(aPoly.Points[J]);
LPolygon := TMKPolygon.Wrap(
   TMKPolygon.OCClass.polygonWithCoordinates(@LPointList[0], Length(LPointList)));
FNativePolygons.Add((LPolygon as ILocalObject).GetObjectID, Length(FLastPolygons) - 1);
FMapView.addOverlay(NSObjectToID(LPolygon));
End;

Procedure TNeoiOSMapProvider.RemoveNativePolygon(const aIndex: Integer);
Var
   LPtr : Pointer;
Begin
If Not FIsReady Then Exit;
LPtr := FindPolygonPtr(aIndex);
If LPtr <> Nil Then
   Begin
   FMapView.removeOverlay(LPtr);
   FNativePolygons.Remove(LPtr);
   End;
If (aIndex >= 0) And (aIndex < Length(FLastPolygons)) Then
   Delete(FLastPolygons, aIndex, 1);
End;

Procedure TNeoiOSMapProvider.ClearNativePolygons;
Var
   LPair : TPair<Pointer, Integer>;
Begin
If Not FIsReady Then Exit;
For LPair In FNativePolygons Do
   FMapView.removeOverlay(LPair.Key);
FNativePolygons.Clear;
FRenderers.Clear;
FLastPolygons := Nil;
End;

Procedure TNeoiOSMapProvider.AddNativeCircle(const aCircle: TNeoMapCircle);
Var
   LCircle : MKCircle;
Begin
If Not FIsReady Then Exit;
FLastCircles := FLastCircles + [aCircle];
LCircle := TMKCircle.Wrap(
   TMKCircle.OCClass.circleWithCenterCoordinate(CoordinateToCLLocation(aCircle.Center), aCircle.Radius));
FNativeCircles.Add((LCircle as ILocalObject).GetObjectID, Length(FLastCircles) - 1);
FMapView.addOverlay(NSObjectToID(LCircle));
End;

Procedure TNeoiOSMapProvider.RemoveNativeCircle(const aIndex: Integer);
Var
   LPtr : Pointer;
Begin
If Not FIsReady Then Exit;
LPtr := FindCirclePtr(aIndex);
If LPtr <> Nil Then
   Begin
   FMapView.removeOverlay(LPtr);
   FNativeCircles.Remove(LPtr);
   End;
If (aIndex >= 0) And (aIndex < Length(FLastCircles)) Then
   Delete(FLastCircles, aIndex, 1);
End;

Procedure TNeoiOSMapProvider.ClearNativeCircles;
Var
   LPair : TPair<Pointer, Integer>;
Begin
If Not FIsReady Then Exit;
For LPair In FNativeCircles Do
   FMapView.removeOverlay(LPair.Key);
FNativeCircles.Clear;
FRenderers.Clear;
FLastCircles := Nil;
End;

Procedure TNeoiOSMapProvider.BringNativeToFront;
Begin
If Not Assigned(FMapView) Then Exit;
TNeoNativeLayerManager.BringBackgroundToFront(Pointer(FMapView));
End;

Procedure TNeoiOSMapProvider.SendNativeToBack;
Begin
If Not Assigned(FMapView) Then Exit;
TNeoNativeLayerManager.SendBackgroundToBack(Pointer(FMapView));
End;


{$ENDIF}

End.
