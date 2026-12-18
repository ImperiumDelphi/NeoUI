unit NeoUI.Map;

{$SCOPEDENUMS ON}

interface

uses
   System.SysUtils, System.Types, System.UITypes, System.Classes, System.Skia,
   System.Generics.Collections, System.Math,
   FMX.Types, FMX.Graphics,
   FMX.Skia,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.Text,
   NeoUI.CoreText,
   NeoUI.Ani,
   NeoUI.Interfaces, NeoUI.WidgetBase,
   NeoUI.Layouts,
   NeoUI.ButtonGroup,
   NeoUI.Buttons,
   NeoUI.CoreIcon,
   NeoUI.Maps.Provider,
   NeoUI.Maps.Marker;

type
   TNeoMapView = class;

   INeoMapWeakRef = Interface
      ['{B0E232FE-12DE-4D4E-9104-D72D24AC7FB4}']
      Function GetTarget : TNeoMapView;
      Procedure Clear;
   End;

   { Model para Marcadores }
   TNeoMapMarker = class
      private
         FSnapshot  : TBitmap;
         FName      : String;
         FLatitude  : Double;
         FLongitude : Double;
         FWidget    : TNeoMapMarkerWidget;
      public
         constructor Create(const aLat, aLon: Double; const aWidget: TNeoMapMarkerWidget);
         destructor  Destroy; override;
         function GetSnapshot(const aScale: Single): TBitmap;
         property Widget    : TNeoMapMarkerWidget Read FWidget;
         property Name      : String             Read FName       write FName;
         property Latitude  : Double             Read FLatitude;
         property Longitude : Double             Read FLongitude;
      end;

   TNeoMapPolylineBuilder = class
      private
         [Weak] FMap : TNeoMapView;
         FPolyline   : TNeoMapPolyline;
      public
         constructor Create(const aMap: TNeoMapView);
         destructor  Destroy; override;
         function Color         (const aColor: TAlphaColor)               : TNeoMapPolylineBuilder;
         function Stroke        (const aWidth: Single)                    : TNeoMapPolylineBuilder;
         function AddPoint      (const aLat, aLng: Double)                : TNeoMapPolylineBuilder; overload;
         function AddPoint      (const aCoord: TNeoMapCoordinate)          : TNeoMapPolylineBuilder; overload;
         function AddPointArray (const aCoords: TArray<TNeoMapCoordinate>) : TNeoMapPolylineBuilder; overload;
         function AddPointArray (const aCoords: TArray<TArray<Double>>)   : TNeoMapPolylineBuilder; overload;
         function AdaptiveStroke(const aValue: Boolean = True)            : TNeoMapPolylineBuilder;
         function Name          (const aValue: String)                    : TNeoMapPolylineBuilder;
         function Clickable     (const aValue: Boolean = True)            : TNeoMapPolylineBuilder;
         function Done                                                    : TNeoMapView;
         function StatelessDone                                           : TNeoMapView;
   end;

   TNeoMapCenterIndicatorBuilder = class
      private
         [Weak] FMap : TNeoMapView;
      public
         constructor Create(const aMap: TNeoMapView);
         destructor  Destroy; override;
         function ImageName(const aValue: String)               : TNeoMapCenterIndicatorBuilder;
         function ImageSize(const aWidth, aHeight: Single)      : TNeoMapCenterIndicatorBuilder; overload;
         function ImageSize(const aSize: Single)                : TNeoMapCenterIndicatorBuilder; overload;
         function RotationAngle(const aValue: Single)           : TNeoMapCenterIndicatorBuilder;
         function Text                                          : TNeoTextDefBuilder<TNeoMapCenterIndicatorBuilder>;
         function Done                                          : TNeoMapView;
   end;

   TNeoMapPolygonBuilder = class
      private
         [Weak] FMap : TNeoMapView;
         FPolygon    : TNeoMapPolygon;
      public
         constructor Create(const aMap: TNeoMapView);
         destructor  Destroy; override;
         function Name          (const aValue: String)                    : TNeoMapPolygonBuilder;
         function FillColor     (const aColor: TAlphaColor)               : TNeoMapPolygonBuilder;
         function StrokeColor   (const aColor: TAlphaColor)               : TNeoMapPolygonBuilder;
         function Thickness     (const aWidth: Single)                    : TNeoMapPolygonBuilder;
          function StrokeWidth   (const aWidth: Single)                    : TNeoMapPolygonBuilder; Inline;
         function AddPoint      (const aLat, aLng: Double)                : TNeoMapPolygonBuilder; overload;
         function AddPoint      (const aCoord: TNeoMapCoordinate)          : TNeoMapPolygonBuilder; overload;
         function AddPointArray (const aCoords: TArray<TNeoMapCoordinate>) : TNeoMapPolygonBuilder; overload;
         function AddHole       (const aPoints: TArray<TNeoMapCoordinate>) : TNeoMapPolygonBuilder;
         function ZIndex        (const aValue: Single)                    : TNeoMapPolygonBuilder;
         function Visible       (const aValue: Boolean)                   : TNeoMapPolygonBuilder;
         function Clickable     (const aValue: Boolean = True)           : TNeoMapPolygonBuilder;
         function Done                                                    : TNeoMapView;
   end;

   TNeoMapCircleBuilder = class
      private
         [Weak] FMap : TNeoMapView;
         FCircle     : TNeoMapCircle;
      public
         constructor Create(const aMap: TNeoMapView);
         destructor  Destroy; override;
         function Name          (const aValue: String)                    : TNeoMapCircleBuilder;
         function Center        (const aLat, aLng: Double)                : TNeoMapCircleBuilder; overload;
         function Center        (const aCoord: TNeoMapCoordinate)          : TNeoMapCircleBuilder; overload;
         function Radius        (const aMeters: Double)                   : TNeoMapCircleBuilder;
         function FillColor     (const aColor: TAlphaColor)               : TNeoMapCircleBuilder;
         function StrokeColor   (const aColor: TAlphaColor)               : TNeoMapCircleBuilder;
         function Thickness     (const aWidth: Single)                    : TNeoMapCircleBuilder;
          function StrokeWidth   (const aWidth: Single)                    : TNeoMapCircleBuilder; Inline;
         function ZIndex        (const aValue: Single)                    : TNeoMapCircleBuilder;
         function Visible       (const aValue: Boolean)                   : TNeoMapCircleBuilder;
         function Clickable     (const aValue: Boolean = True)           : TNeoMapCircleBuilder;
         function Done                                                    : TNeoMapView;
   end;

   TNeoMapZoomButtonOptions = record
      Visible       : Boolean;
      BgColor       : TAlphaColor;
      IconColor     : TAlphaColor;
      CornerRadius  : Single;
      HAlign        : TTextAlign;
      VAlign        : TTextAlign;
      Vertical      : Boolean;
      Margins       : TRectF;
      ButtonSize    : Single;
      PlusIcon      : TNeoIconDefinitions;
      MinusIcon     : TNeoIconDefinitions;
      procedure SetDefault(aOwner: TNeoCoreControl);
      procedure FreeIcons;
   end;

   TNeoMapZoomButtonBuilder = class
      private
         FOptions: ^TNeoMapZoomButtonOptions;
         FMapView: TNeoMapView;
      public
         constructor Create(aMapView: TNeoMapView; var aOptions: TNeoMapZoomButtonOptions);
         function Bg        (const aColor: TAlphaColor)    : TNeoMapZoomButtonBuilder;
         function IconColor (const aColor: TAlphaColor)    : TNeoMapZoomButtonBuilder;
         function Radius    (const aValue: Single)         : TNeoMapZoomButtonBuilder;
         function VAlign                                   : TNeoTextAlignValuePicker<TNeoMapZoomButtonBuilder>;
         function HAlign                                   : TNeoTextAlignValuePicker<TNeoMapZoomButtonBuilder>;
         function Vertical  (const aValue: Boolean=True)   : TNeoMapZoomButtonBuilder;
         function Horizontal(const aValue: Boolean=True)   : TNeoMapZoomButtonBuilder;
         function Margins   (const aL, aT, aR, aB: Single) : TNeoMapZoomButtonBuilder;
         function Size      (const aValue: Single)         : TNeoMapZoomButtonBuilder;
         function PlusIcon  : TNeoIconDefBuilder<TNeoMapZoomButtonBuilder>;
         function MinusIcon : TNeoIconDefBuilder<TNeoMapZoomButtonBuilder>;
         function Done : TNeoMapView;
      end;

   INeoDSLMapView = interface
      ['{C0E10045-5A10-4E21-9B01-000000000045}']
      function Tilt(const aValue: Single) : TNeoMapView;
      function Bearing(const aValue: Single) : TNeoMapView;
      function MapTypeNormal : TNeoMapView;
      function MapTypeSatellite : TNeoMapView;
      function MapTypeHybrid : TNeoMapView;
      function MapTypeTerrain : TNeoMapView;
      function MapTypeNone : TNeoMapView;
      function ShowZoom(const aValue: Boolean = True) : TNeoMapView;
      function ShowCompass(const aValue: Boolean = True) : TNeoMapView;
      function ShowMyLocation(const aValue: Boolean = True) : TNeoMapView;
      function AllowZoom(const aValue: Boolean = True) : TNeoMapView;
      function AllowTilt(const aValue: Boolean = True) : TNeoMapView;
      function AllowScroll(const aValue: Boolean = True) : TNeoMapView;
      function AllowRotate(const aValue: Boolean = True) : TNeoMapView;
      function ShowTraffic(const aValue: Boolean = True) : TNeoMapView;
      function ShowBuildings(const aValue: Boolean = True) : TNeoMapView;
      function ShowPOI(const aValue: Boolean = True) : TNeoMapView;
      function ShowUserLocation(const aValue: Boolean = True) : TNeoMapView;
      function FollowWithHeading(const aValue: Boolean = True) : TNeoMapView;
      function CenterIndicator : TNeoMapCenterIndicatorBuilder;
      function MapPadding(const aL, aT, aR, aB: Single) : TNeoMapView;
      function CreatePolyline : TNeoMapPolylineBuilder;
      function CreatePolygon : TNeoMapPolygonBuilder;
      function CreateCircle : TNeoMapCircleBuilder;
      function ZoomButtons : TNeoMapZoomButtonBuilder;
      Function Radius(const aValue : Single) : TNeoMapView; Overload;
      Function Radius(const aTL, aTR, aBR, aBL : Single) : TNeoMapView; Overload;
   End;

    TNeoMapView = class(TNeoCoreShape, INeoTouch, INeoNativeInteractionListener, INeoNativeVisibility, INeoDSLMapView)
      private
         { Provider }
         FProvider            : TNeoMapProvider;
         FManagerVisible      : Boolean;
         FScale               : Single;
         { State Fields }
         FIsReady             : Boolean;
         FMapVisible          : Boolean;
         FMirrorActive        : Boolean;
         FMarkers             : TObjectList<TNeoMapMarker>;
         FPolylines           : TObjectList<TNeoMapPolyline>;
         FPolygons            : TObjectList<TNeoMapPolygon>;
         FCircles             : TObjectList<TNeoMapCircle>;
         FPadding             : TRectF;
         FCenterIndicator     : TNeoCoreControl;
         FCenterIndicatorText : TNeoText;
         FCenterIndicatorImage: String;
         { Event Procs }
         FOnMapClickProc      : TProc<TNeoMapCoordinate>;
         FOnMarkerClickProc   : TProc<String>;
         FOnPolylineClickProc : TProc<String>;
         FOnPolygonClickProc  : TProc<String>;
         FOnCircleClickProc   : TProc<String>;
         FOnCameraIdleProc    : TProc<TObject>;
         FOnCameraMoveProc    : TProc<TObject>;
         FOnUserGestureStartProc : TProc;
         FOnUserGestureEndProc   : TProc;
         FUserGestureActive   : Boolean;
         FOnGroundClickProc   : TProc<String>;
         FOnMapReadyProc      : TProc;
         FOnLinearAnimateFinishProc: TProc;
         { Zoom Buttons Custom }
         FZoomButtonsOptions  : TNeoMapZoomButtonOptions;
         FBtnPlus             : TNeoIconButton;
         FBtnMinus            : TNeoIconButton;
         FShowZoomButtons     : Boolean;
         FOnCameraChangedProc : TProc<TObject>;
         FMarkersVisible      : Boolean;
         FCorners             : TNeoMapCorners;
         FWeakRef             : INeoMapWeakRef;
         FCameraSyncPending   : Boolean;
         Procedure RequestCameraSync;
         procedure RenderCustomZoomButtons;
      Protected
         FLocation            : TNeoMapCoordinate;
         FZoom                : Single;
         FTilt                : Single;
         FBearing             : Single;
         FMapType             : TNeoMapType;
         FControlOptions      : TNeoMapControlOptions;
         FGestureOptions      : TNeoMapGestureOptions;
         FLayerOptions        : TNeoMapLayerOptions;
         FAnimationType       : TNeoMapAnimationType;
         FLinearAnimID        : Integer;
         FCenterRotationAnimID: Integer;
         FLinearAnimCoord     : TNeoMapCoordinate;
         FLinearAnimActive    : Boolean;
         FAppliedZoom         : Single;
         FAppliedTilt         : Single;
         FAppliedBearing      : Single;
         procedure DoMapClick     (const aPosition: TNeoMapCoordinate);
         procedure DoMarkerClick  (aMarker: TNeoMapMarker);
         procedure DoPolylineClick(const aName: String);
         procedure DoPolygonClick (const aName: String);
         procedure DoCircleClick  (const aName: String);
         procedure DoGroundClick  (const aName: String);
         procedure DoMapReady;
         procedure DoCameraChanged(aSender: TObject; const aSnap: Boolean = False);
         procedure DoCameraIdle;
         procedure DoCameraMove;
         procedure DoCameraMoveStarted(const aReason: Integer);
         procedure BeginUserGesture;
         procedure EndUserGesture;
         procedure DoChanged; override;
         procedure DoAbsoluteChanged; override;
         procedure SetPropVisible(const aValue: Boolean); override;
         procedure Resize; override;
         function  NeedsNativeBackgroundHole : Boolean; override;
         { INeoTouch }
         function  TouchControl : TNeoTouchControl;
         procedure MouseEvent   (aType : TNeoTouchType; aX, aY : Single);
         { INeoNativeInteractionListener }
         procedure OnNativeInteractionStart;
         procedure OnNativeInteractionEnd;
         procedure SetNativeVisible(const aVisible: Boolean);
      public
         constructor Create; override;
         destructor  Destroy; override;
         procedure AddChild(const aChild: TObject); override;
         procedure EnsureIndicatorZOrder;
         procedure SetBounds(const aValue: TRectF); override;
         { State Sync }
         function IsReady: Boolean;
         function RefreshMap(const aAnimate: Boolean = False; const aDuration: Integer = 0) : TNeoMapView;
         function CancelCameraAnimation: TNeoMapView;
         function ReleaseUserGesture: TNeoMapView;
         function PullNativeCamera: TNeoMapView;
         { Animation Type }
         function AnimationNative : TNeoMapView;
         function AnimationLinear : TNeoMapView;
         { Fluent API - Camera & Location }
         function Location       (const aValue: TNeoMapCoordinate; const aAnimate: Boolean = False; const aDuration: Integer = 600) : TNeoMapView; overload;
         function Location       (const aLat, aLng: Double; const aAnimate: Boolean = False; const aDuration: Integer = 600) : TNeoMapView; overload;
         function Zoom           (const aValue: Single; const aAnimate: Boolean = False; const aDuration: Integer = 600) : TNeoMapView;
         function Tilt           (const aValue: Single)                : TNeoMapView;
         function Bearing        (const aValue: Single)                : TNeoMapView;
         { Fluent API - Map Types }
         function MapTypeNormal    : TNeoMapView;
         function MapTypeSatellite : TNeoMapView;
         function MapTypeHybrid    : TNeoMapView;
         function MapTypeTerrain   : TNeoMapView;
         function MapTypeNone      : TNeoMapView;
         { Fluent API - Controls }
         function ShowZoom         (const aValue: Boolean = True) : TNeoMapView;
         function ShowCompass      (const aValue: Boolean = True) : TNeoMapView;
         function ShowMyLocation   (const aValue: Boolean = True) : TNeoMapView;
         { Fluent API - Gestures }
         function AllowZoom        (const aValue: Boolean = True) : TNeoMapView;
         function AllowTilt        (const aValue: Boolean = True) : TNeoMapView;
         function AllowScroll      (const aValue: Boolean = True) : TNeoMapView;
         function AllowRotate      (const aValue: Boolean = True) : TNeoMapView;
         { Fluent API - Layers }
         function ShowTraffic      (const aValue: Boolean = True) : TNeoMapView;
         function ShowBuildings    (const aValue: Boolean = True) : TNeoMapView;
         function ShowPOI          (const aValue: Boolean = True) : TNeoMapView;
         function ShowUserLocation (const aValue: Boolean = True) : TNeoMapView;
         function FollowWithHeading(const aValue: Boolean = True) : TNeoMapView;
         { Fluent API - Overlays }
         function AddMarker            (const aLat, aLon: Double; const aWidget: TNeoCoreControl; const aName: String = '')   : TNeoMapView;
         function DefinePolyline       (const aIndex: Integer; const aColor: TAlphaColor; const aStroke: Single)              : TNeoMapView;
         function DefinePolygon        (const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single) : TNeoMapView;
         function AddPolyline          (const aLine: TNeoMapPolyline)           : TNeoMapView;
         function AddStatelessPolyline (const aLine: TNeoMapPolyline)           : TNeoMapView;
         function AddPolygon           (const aPolygon: TNeoMapPolygon)         : TNeoMapView;
         function AddCircle            (const aCircle: TNeoMapCircle)           : TNeoMapView;
         function GetMarkerByName      (const aName: String)                    : TNeoMapMarker;
         function GetPolylineByName    (const aName: String)                    : TNeoMapPolyline;
         function GetPolygonByName     (const aName: String)                    : TNeoMapPolygon;
         function GetCircleByName      (const aName: String)                    : TNeoMapCircle;
         function RemoveMarkerByName   (const aName: String)                    : TNeoMapView;
         function RemovePolylineByName (const aName: String)                    : TNeoMapView;
         function RemovePolygonByName  (const aName: String)                    : TNeoMapView;
         function RemoveCircleByName   (const aName: String)                    : TNeoMapView;
         function CenterIndicator                                               : TNeoMapCenterIndicatorBuilder;
         function MapPadding           (const aL, aT, aR, aB: Single)           : TNeoMapView;
         { Fluent API - Events }
         function OnMapClick           (const aValue: TProc<TNeoMapCoordinate>) : TNeoMapView;
         function OnMarkerClick        (const aValue: TProc<String>)            : TNeoMapView;
         function OnPolylineClick      (const aValue: TProc<String>)            : TNeoMapView;
         function OnPolygonClick       (const aValue: TProc<String>)            : TNeoMapView;
         function OnCircleClick        (const aValue: TProc<String>)            : TNeoMapView;
         function OnCameraChanged      (const aValue: TProc<TObject>)           : TNeoMapView; overload;
         function OnCameraChanged      (const aValue: TProc)                    : TNeoMapView; overload;
         function OnCameraIdle         (const aValue: TProc<TObject>)           : TNeoMapView; overload;
         function OnCameraIdle         (const aValue: TProc)                    : TNeoMapView; overload;
         function OnCameraMove         (const aValue: TProc<TObject>)           : TNeoMapView; overload;
         function OnCameraMove         (const aValue: TProc)                    : TNeoMapView; overload;
         function OnUserGestureStart   (const aValue: TProc)                    : TNeoMapView;
         function OnUserGestureEnd     (const aValue: TProc)                    : TNeoMapView;
         function OnMapReady           (const aValue: TProc)                    : TNeoMapView;
         function OnLinearAnimateFinish(const aValue: TProc)                    : TNeoMapView;
         function CreatePolyline                                                : TNeoMapPolylineBuilder;
         function CreatePolygon                                                 : TNeoMapPolygonBuilder;
         function CreateCircle                                                  : TNeoMapCircleBuilder;
         function ZoomButtons                                                   : TNeoMapZoomButtonBuilder;
         function ClearMarkers                                                  : TNeoMapView;
         function ClearPolylines                                                : TNeoMapView;
         function ClearStatelessPolylines                                       : TNeoMapView;
         function ClearPolygons                                                 : TNeoMapView;
         function ClearCircles                                                  : TNeoMapView;
         function GetMinZoomLevel: Single;
         function GetMaxZoomLevel: Single;
         Function Radius(const aValue : Single) : TNeoMapView; Overload;
         Function Radius(const aTL, aTR, aBR, aBL : Single) : TNeoMapView; Overload;

         function BringNativeToFront: TNeoMapView;
         function SendNativeToBack: TNeoMapView;
         function GetCurrentCoordinate: TNeoMapCoordinate;
         
         Property PropPolylines            : TObjectList<TNeoMapPolyline>      Read FPolylines;
         Property PropPolygons             : TObjectList<TNeoMapPolygon>       Read FPolygons;
         Property PropCircles              : TObjectList<TNeoMapCircle>        Read FCircles;
         property PropMapPadding           : TRectF                            Read FPadding;
         Property PropCorners              : TNeoMapCorners                    Read FCorners;
      end;

implementation

uses
  FMX.Forms,
  {$IFDEF ANDROID}
  NeoUI.Maps.Android,
  {$ENDIF}
  {$IFDEF IOS}
  NeoUI.Maps.iOS,
  {$ENDIF}
  NeoUI.Widget,
  NeoUI.Image,
  NeoUI.Form,
  NeoUI.TouchManager,
  NeoUI.VSync;

Type
   TNeoMapWeakRef = Class(TInterfacedObject, INeoMapWeakRef)
   Private
      FTarget : TNeoMapView;
   Public
      Constructor Create(aTarget : TNeoMapView);
      Function GetTarget : TNeoMapView;
      Procedure Clear;
   End;

{ TNeoMapWeakRef }

Constructor TNeoMapWeakRef.Create(aTarget : TNeoMapView);
Begin
Inherited Create;
FTarget := aTarget;
End;

Function TNeoMapWeakRef.GetTarget : TNeoMapView;
Begin
Result := FTarget;
End;

Procedure TNeoMapWeakRef.Clear;
Begin
FTarget := Nil;
End;

{ TNeoMapZoomButtonOptions }

procedure TNeoMapZoomButtonOptions.SetDefault(aOwner: TNeoCoreControl);
begin
Visible      := False;
BgColor      := $CCFFFFFF;
IconColor    := $FF4285F4;
CornerRadius := 12;
HAlign       := TTextAlign.Trailing;
VAlign       := TTextAlign.Trailing;
Vertical     := True;
Margins      := RectF(0, 0, 0, 0);
ButtonSize   := 48;
PlusIcon     := TNeoIconDefinitions.Create(aOwner); PlusIcon .Color(IconColor).Name('add');
MinusIcon    := TNeoIconDefinitions.Create(aOwner); MinusIcon.Color(IconColor).Name('minus');
end;

procedure TNeoMapZoomButtonOptions.FreeIcons;
begin
if Assigned(PlusIcon)  then FreeAndNil(PlusIcon);
if Assigned(MinusIcon) then FreeAndNil(MinusIcon);
end;

{ TNeoMapZoomButtonBuilder }

constructor TNeoMapZoomButtonBuilder.Create(aMapView: TNeoMapView; var aOptions: TNeoMapZoomButtonOptions);
begin
FMapView := aMapView;
FOptions := @aOptions;
end;

function TNeoMapZoomButtonBuilder.Bg(const aColor: TAlphaColor): TNeoMapZoomButtonBuilder;
begin
FOptions^.BgColor := aColor;
Result := Self;
end;

function TNeoMapZoomButtonBuilder.IconColor(const aColor: TAlphaColor): TNeoMapZoomButtonBuilder;
begin
FOptions^.IconColor := aColor;
FOptions^.PlusIcon .Color(aColor);
FOptions^.MinusIcon.Color(aColor);
Result := Self;
end;

function TNeoMapZoomButtonBuilder.Radius(const aValue: Single): TNeoMapZoomButtonBuilder;
begin
FOptions^.CornerRadius := aValue;
Result := Self;
end;

Function TNeoMapZoomButtonBuilder.VAlign : TNeoTextAlignValuePicker<TNeoMapZoomButtonBuilder>;
Begin
Result := TNeoTextAlignValuePicker<TNeoMapZoomButtonBuilder>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   FOptions^.VAlign := aValue;
   End, Self);
End;

Function TNeoMapZoomButtonBuilder.HAlign : TNeoTextAlignValuePicker<TNeoMapZoomButtonBuilder>;
Begin
Result := TNeoTextAlignValuePicker<TNeoMapZoomButtonBuilder>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   FOptions^.HAlign := aValue;
   End, Self);
End;

function TNeoMapZoomButtonBuilder.Vertical(const aValue: Boolean): TNeoMapZoomButtonBuilder;
begin
FOptions^.Vertical := aValue;
Result := Self;
end;

function TNeoMapZoomButtonBuilder.Horizontal(const aValue: Boolean): TNeoMapZoomButtonBuilder;
begin
FOptions^.Vertical := not aValue;
Result := Self;
end;

function TNeoMapZoomButtonBuilder.Margins(const aL, aT, aR, aB: Single): TNeoMapZoomButtonBuilder;
begin
FOptions^.Margins := RectF(aL, aT, aR, aB);
Result := Self;
end;

function TNeoMapZoomButtonBuilder.PlusIcon: TNeoIconDefBuilder<TNeoMapZoomButtonBuilder>;
begin
Result := TNeoIconDefBuilder<TNeoMapZoomButtonBuilder>.Create(Self, FOptions^.PlusIcon);
end;

function TNeoMapZoomButtonBuilder.MinusIcon: TNeoIconDefBuilder<TNeoMapZoomButtonBuilder>;
begin
Result := TNeoIconDefBuilder<TNeoMapZoomButtonBuilder>.Create(Self, FOptions^.MinusIcon);
end;

function TNeoMapZoomButtonBuilder.Size(const aValue: Single): TNeoMapZoomButtonBuilder;
begin
FOptions^.ButtonSize := aValue;
Result := Self;
end;

function TNeoMapZoomButtonBuilder.Done: TNeoMapView;
begin
FOptions^.Visible := True;
Result := FMapView;
FMapView.RefreshMap;
FMapView.RenderCustomZoomButtons;
Free;
end;

Procedure TNeoMapView.RequestCameraSync;
Var
   LWeakRef : INeoMapWeakRef;
Begin
If FUserGestureActive Then Exit;
If FCameraSyncPending Then Exit;
FCameraSyncPending := True;

LWeakRef := FWeakRef;
VSyncManager.PostTask(
   Procedure
   Var
      LMap : TNeoMapView;
   Begin
   LMap := LWeakRef.GetTarget;
   If LMap = Nil Then Exit;
   
   LMap.FCameraSyncPending := False;

   If LMap.FUserGestureActive Then Exit;
   If LMap.FLinearAnimActive Or (LMap.FLinearAnimID <> 0) Then Exit;
   
   If Assigned(LMap.FProvider) Then
      Begin
      LMap.FProvider.SyncCamera(LMap.FLocation, LMap.FZoom, LMap.FTilt, LMap.FBearing, False, 0);
      LMap.DoCameraChanged(LMap, False);
      End;
   End, 1);
End;

{ TNeoMapView }

procedure TNeoMapView.EnsureIndicatorZOrder;
begin
if Assigned(FCenterIndicator) then
   FCenterIndicator.BringToFront;
if Assigned(FCenterIndicatorText) then
   FCenterIndicatorText.BringToFront;
if Assigned(FBtnPlus) then
   FBtnPlus.BringToFront;
if Assigned(FBtnMinus) then
   FBtnMinus.BringToFront;
end;

procedure TNeoMapView.AddChild(const aChild: TObject);
begin
inherited AddChild(aChild);
if (aChild <> FCenterIndicator) and (aChild <> FCenterIndicatorText) and
   (aChild <> FBtnPlus) and (aChild <> FBtnMinus) then
   EnsureIndicatorZOrder;
end;

constructor TNeoMapView.Create;
{$IFDEF MSWINDOWS}
Var
   LWeakRef : INeoMapWeakRef;
{$ENDIF}
begin
inherited;
UseTheme(False);
Background.None.Done;
FAnimationType := TNeoMapAnimationType.atLinear;
{$IFDEF ANDROID}
FScale    := PropScene.GetSceneScale;
FProvider := TNeoAndroidMapProvider.Create;
FProvider.Setup(Self);
{$ENDIF}
{$IFDEF IOS}
FScale    := PropScene.GetSceneScale;
FProvider := TNeoiOSMapProvider.Create;
FProvider.Setup(Self);
{$ENDIF}
ClipChildren(True);
PropHitTest      := False;
FIsReady         := False;
FUserGestureActive := False;
FLocation        := TNeoMapCoordinate.Create(0, 0);
FLinearAnimCoord := TNeoMapCoordinate.Create(0, 0);
FCenterRotationAnimID := 0;
FLinearAnimActive := False;
FAppliedZoom      := -1;
FAppliedTilt      := -1;
FAppliedBearing   := -1;
FZoom            := 1;
FTilt            := 0;
FBearing         := 0;
FMapType         := TNeoMapType.Normal;
FControlOptions  := [];
FGestureOptions  := [];
FLayerOptions    := [];
FMarkers         := TObjectList<TNeoMapMarker>.Create(True);
FPolylines       := TObjectList<TNeoMapPolyline>.Create(True);
FPolygons        := TObjectList<TNeoMapPolygon>.Create(True);
FCircles         := TObjectList<TNeoMapCircle>.Create(True);
FPadding         := RectF(0, 0, 0, 0);
FShowZoomButtons := False;
FMarkersVisible  := True;
{ Off até o FrameManager anexar o frame visível — senão o mapa nativo
  resume (e pede GPS) no Create, ainda no splash/login. }
FManagerVisible  := False;
{ O controle já nasce visível. SetPropVisible é o único escritor deste flag;
  sem o valor inicial o furo do OpenGL nunca abre. }
FMapVisible      := True;
FMirrorActive    := False;
PropCornerRadius := 0;
FZoomButtonsOptions.SetDefault(Self);
FCorners.SetAll(0);
Size(300, 300);
TouchManager.Subscribe(Self);
FWeakRef           := TNeoMapWeakRef.Create(Self);
FCameraSyncPending := False;
{$IFDEF MSWINDOWS}
{ Windows/desktop nao tem Google/Apple Maps — sem provider nativo.
  Dispara MapReady na proxima volta da UI para o app iniciar GPS/nav. }
LWeakRef := FWeakRef;
VSyncManager.PostTask(
   Procedure
   Var
      LMap : TNeoMapView;
   Begin
   LMap := LWeakRef.GetTarget;
   If (LMap <> Nil) And (Not LMap.FIsReady) And (LMap.FProvider = Nil) Then
      LMap.DoMapReady;
   End, 1);
{$ENDIF}
end;

destructor TNeoMapView.Destroy;
begin
If Assigned(FWeakRef) Then
   FWeakRef.Clear;
if FCenterRotationAnimID <> 0 then
   TNeoAnimator.CancelAnimation(FCenterRotationAnimID);
if Assigned(FProvider) then
   FProvider.Free;
FMarkers.Free;
FPolylines.Free;
FPolygons.Free;
FCircles.Free;
FZoomButtonsOptions.FreeIcons;
TouchManager.Unsubscribe(Self);
inherited;
end;

function GetStatusBarOffset: Single;
begin
Result := 0;
if (TNeoCoreControl.AppScene <> nil) and (TObject(TNeoCoreControl.AppScene) is TNeoCustomForm) then
   Result := TNeoCustomForm(TNeoCoreControl.AppScene).GetStatusBarHeight;
end;

procedure TNeoMapView.DoChanged;
begin
inherited;
if Assigned(FProvider) then
   FProvider.UpdateBounds(AbsoluteRect, GetStatusBarOffset);
end;

procedure TNeoMapView.DoAbsoluteChanged;
begin
inherited;
if Assigned(FProvider) then
   FProvider.UpdateBounds(AbsoluteRect, GetStatusBarOffset);
end;

procedure TNeoMapView.SetBounds(const aValue: TRectF);
begin
inherited;
if Assigned(FProvider) then
   FProvider.UpdateBounds(AbsoluteRect, GetStatusBarOffset);
RenderCustomZoomButtons;
end;

procedure TNeoMapView.SetPropVisible(const aValue: Boolean);
begin
inherited;
FMapVisible := aValue;
if Assigned(FProvider) then
   FProvider.SetVisible(aValue and FManagerVisible);
end;

procedure TNeoMapView.SetNativeVisible(const aVisible: Boolean);
begin
  FManagerVisible := aVisible;
  if Assigned(FProvider) then
     FProvider.SetVisible(aVisible and PropVisible);
end;

function TNeoMapView.NeedsNativeBackgroundHole : Boolean;
begin
{$IF Defined(ANDROID) or Defined(IOS)}
{ PropVisible, como o vídeo. FMapVisible só muda em SetPropVisible e nascia
  falso: o MapView pedia os tiles e o overlay Skia cobria o mapa. }
Result := Assigned(FProvider) and PropVisible and FMapVisible and FManagerVisible;
{$ELSE}
Result := False;
{$ENDIF}
end;

procedure TNeoMapView.Resize;
begin
inherited;
RenderCustomZoomButtons;
If Not Assigned(FProvider) Then
   DoCameraChanged(Self);
end;

{ --- Bridge Methods --- }

procedure TNeoMapView.DoMapClick(const aPosition: TNeoMapCoordinate);
begin
if Assigned(FOnMapClickProc) then FOnMapClickProc(aPosition);
end;

procedure TNeoMapView.DoMarkerClick(aMarker: TNeoMapMarker);
begin
if aMarker <> nil then
   begin
   aMarker.Widget.ExecuteClick;
   if Assigned(FOnMarkerClickProc) then
      FOnMarkerClickProc(aMarker.Name);
   end;
end;

procedure TNeoMapView.DoPolylineClick(const aName: String);
begin
if Assigned(FOnPolylineClickProc) then FOnPolylineClickProc(aName);
end;

procedure TNeoMapView.DoPolygonClick(const aName: String);
begin
if Assigned(FOnPolygonClickProc) then FOnPolygonClickProc(aName);
end;

procedure TNeoMapView.DoCircleClick(const aName: String);
begin
if Assigned(FOnCircleClickProc) then FOnCircleClickProc(aName);
end;

procedure TNeoMapView.DoGroundClick(const aName: String);
begin
if Assigned(FOnGroundClickProc) then FOnGroundClickProc(aName);
end;

procedure TNeoMapView.DoMapReady;
begin
FIsReady := True;
if Assigned(FOnMapReadyProc) then FOnMapReadyProc;
end;

procedure TNeoMapView.DoCameraIdle;
begin
if Assigned(FOnCameraIdleProc) then FOnCameraIdleProc(Self);
end;

procedure TNeoMapView.DoCameraMove;
begin
if Assigned(FOnCameraMoveProc) then FOnCameraMoveProc(Self);
end;

procedure TNeoMapView.DoCameraMoveStarted(const aReason: Integer);
const
   { GoogleMap.OnCameraMoveStartedListener.REASON_GESTURE }
   CReasonGesture = 1;
begin
{ Backup: se o TouchManager atrasar, o reason do Maps ainda marca gesto. }
if aReason = CReasonGesture then
   BeginUserGesture;
DoCameraMove;
end;

procedure TNeoMapView.BeginUserGesture;
begin
if FUserGestureActive then Exit;
FUserGestureActive := True;
{ Para o animador Linear do GPS (RefreshMap 1100ms) — senão ele sobrescreve
  zoom/bearing a cada ~50ms e a pinça/rotate só tremem. }
CancelCameraAnimation;
if Assigned(FOnUserGestureStartProc) then
   FOnUserGestureStartProc();
end;

procedure TNeoMapView.EndUserGesture;
begin
if not FUserGestureActive then Exit;
FUserGestureActive := False;
if Assigned(FOnUserGestureEndProc) then
   FOnUserGestureEndProc();
end;

function TNeoMapView.ReleaseUserGesture: TNeoMapView;
begin
{ Diálogos FMX semi-transparentes deixam o MapView nativo receber toque;
  o gesto fica preso e Location/RefreshMap viram no-op até reiniciar o app. }
Result := Self;
EndUserGesture;
CancelCameraAnimation;
end;

function TNeoMapView.CancelCameraAnimation: TNeoMapView;
begin
Result := Self;
if FLinearAnimID <> 0 then
   begin
   TNeoAnimator.CancelAnimation(FLinearAnimID);
   FLinearAnimID := 0;
   FLinearAnimActive := False;
   end;
if FCenterRotationAnimID <> 0 then
   begin
   TNeoAnimator.CancelAnimation(FCenterRotationAnimID);
   FCenterRotationAnimID := 0;
   end;
if Assigned(FProvider) then
   FProvider.CancelAnimations;
end;

function TNeoMapView.PullNativeCamera: TNeoMapView;
begin
Result := Self;
if not Assigned(FProvider) then Exit;
FLocation := FProvider.GetCurrentCoordinate;
FZoom     := FProvider.GetCurrentZoom;
FTilt     := FProvider.GetCurrentTilt;
FBearing  := FProvider.GetCurrentBearing;
FAppliedZoom    := FZoom;
FAppliedTilt    := FTilt;
FAppliedBearing := FBearing;
end;

procedure TNeoMapView.OnNativeInteractionStart;
var
  LRecords : TArray<TNeoMapMirrorRecord>;
  I        : Integer;
begin
BeginUserGesture;
if (FMarkers.Count = 0) or FMirrorActive then Exit;
SetLength(LRecords, FMarkers.Count);
for I := 0 to FMarkers.Count - 1 do
   begin
   LRecords[I].Latitude  := FMarkers[I].Latitude;
   LRecords[I].Longitude := FMarkers[I].Longitude;
   LRecords[I].Bitmap    := FMarkers[I].GetSnapshot(FScale);
   LRecords[I].AnchorX   := 0.5;
   LRecords[I].AnchorY   := 1.0;
   end;
FMirrorActive   := True;
if Assigned(FProvider) then FProvider.CreateMirrorMarkers(LRecords);
VSyncManager.PostTask(
   procedure
   begin
   { Se o usuário já soltou o mapa nesse meio tempo, não esconde }
   if FMirrorActive then
      begin
      FMarkersVisible := False;
      DoCameraChanged(Self, True);
      end;
   end, 12);
end;

procedure TNeoMapView.OnNativeInteractionEnd;
begin
{ Dedo saiu da tela → libera follow GPS; zoom/bearing já estão no FZoom/FBearing nativos. }
EndUserGesture;
if not FMirrorActive then Exit;
VSyncManager.PostTask(
   procedure
   begin
   FMirrorActive   := False;
   FMarkersVisible := True;
   DoCameraChanged(Self, False);
   if not FMirrorActive then
      begin
      if Assigned(FProvider) then FProvider.DestroyMirrorMarkers;
      end;
   end, 12);
end;

Procedure TNeoMapView.DoCameraChanged(aSender: TObject; const aSnap: Boolean = False);
Var
   LMarker      : TNeoMapMarker;
   LPoint       : TPointF;
   LOffX, LOffY : Single;
Begin
If Assigned(FProvider) Then
   Begin
   If Assigned(FMarkers) Then
      Begin
      For LMarker In FMarkers Do
         Begin
         LPoint := FProvider.LatLngToPoint(TNeoMapCoordinate.Create(LMarker.Latitude, LMarker.Longitude));
         If (LPoint.X = 0) and (LPoint.Y = 0) Then Continue;
         LOffX := LMarker.Widget.PropWidth / 2;
         LOffY := LMarker.Widget.PropHeight;
         If aSnap Then
            LMarker.Widget.SnapTo(LPoint.X - LOffX, LPoint.Y - LOffY)
         Else
            LMarker.Widget.Pos(LPoint.X - LOffX, LPoint.Y - LOffY);
         End;
      For LMarker In FMarkers Do
         LMarker.Widget.Visible(FMarkersVisible);
      End;

   If Assigned(FCenterIndicator) Then
      Begin
      { Usa FLocation (alvo comandado / snap) — não o nativo atrasado. }
      LPoint := FProvider.LatLngToPoint(FLocation);
      If (LPoint.X <> 0) or (LPoint.Y <> 0) Then
         Begin
         If FCenterIndicator is TNeoImage Then
            Begin
            LOffX := FCenterIndicator.PropWidth / 2;
            LOffY := FCenterIndicator.PropHeight / 2;

            If aSnap Then
               FCenterIndicator.Pos(LPoint.X - LOffX, LPoint.Y - LOffY)
            Else
               FCenterIndicator.Pos(LPoint.X - LOffX, LPoint.Y - LOffY);

            { Reposiciona o Texto do Center Indicator (acima da imagem) }
            If Assigned(FCenterIndicatorText) Then
               Begin
               If FCenterIndicatorText.PropTextSettings.PropText <> '' Then
                  Begin
                  FCenterIndicatorText.Visible(True);
                  LOffX := FCenterIndicatorText.PropWidth / 2;
                  FCenterIndicatorText.Pos(LPoint.X - LOffX, (LPoint.Y - LOffY) - FCenterIndicatorText.PropHeight - 4);
                  End
               Else
                  Begin
                  FCenterIndicatorText.Visible(False);
                  End;
               End;
            End;
         End;
      End;
   End
Else
   Begin
   { Sem backend nativo (Windows/desktop): overlays FMX não têm projeção LatLng }
   If Assigned(FMarkers) Then
      For LMarker In FMarkers Do
         LMarker.Widget.Visible(False);
   If Assigned(FCenterIndicator) Then
      FCenterIndicator.Visible(False);
   If Assigned(FCenterIndicatorText) Then
      FCenterIndicatorText.Visible(False);
   End;

If not FMarkersVisible Then Exit;
If Assigned(FOnCameraChangedProc) Then FOnCameraChangedProc(aSender);
End;

function TNeoMapView.TouchControl: TNeoTouchControl;
begin
Result := TNeoTouchControl.tcClick; { Mapa não intercepta gestos; apenas filhos (botões, marcadores) }
end;

procedure TNeoMapView.MouseEvent(aType: TNeoTouchType; aX, aY: Single);
begin
end;

function TNeoMapView.IsReady: Boolean;
begin
Result := FIsReady;
end;

function TNeoMapView.AnimationNative: TNeoMapView;
begin
FAnimationType := TNeoMapAnimationType.atNative;
Result := Self;
end;

function TNeoMapView.AnimationLinear: TNeoMapView;
begin
FAnimationType := TNeoMapAnimationType.atLinear;
Result := Self;
end;

function TNeoMapView.RefreshMap(const aAnimate: Boolean = False; const aDuration: Integer = 0): TNeoMapView;

   // Removidas as funções antigas de Attitude instantâneo

var
   LTargetZoom    : Single;
   LTargetTilt    : Single;
   LTargetBearing : Single;
   LStartZoom     : Single;
   LDiffZoom      : Single;
   LStartTilt     : Single;
   LDiffTilt      : Single;
   LStartBearing  : Single;
   LDiffBearing   : Single;
   LLastSyncedProgress : Single;
   LProgressStep       : Single;
   LSyncIntervalMs     : Integer;
begin
Result := Self;
if not Assigned(FProvider) then Exit;
{ Dedo no mapa: nenhum código (GPS incluso) mexe na câmera. }
if FUserGestureActive then Exit;

if aAnimate and (FAnimationType = TNeoMapAnimationType.atLinear) then
   begin
   if FLinearAnimID <> 0 then
      begin
      TNeoAnimator.CancelAnimation(FLinearAnimID);
      FLinearAnimID := 0;
      FLinearAnimActive := False;
      end;

   if not FLinearAnimActive then
      FLinearAnimCoord := FProvider.GetCurrentCoordinate;

   FLinearAnimActive := True;

   LTargetZoom         := FZoom;
   LTargetTilt         := FTilt;
   LTargetBearing      := FBearing;
   LSyncIntervalMs     := 50; // 15 Hz para reduzir jitter/custo sem perder fluidez visual
   LProgressStep       := EnsureRange(LSyncIntervalMs / Max(aDuration, 1), 0.01, 1.0);
   LLastSyncedProgress := -LProgressStep;

   LStartZoom := FAppliedZoom;
   if LStartZoom < 0 then LStartZoom := LTargetZoom; // Fallback se nunca foi sincronizado
   LDiffZoom  := LTargetZoom - LStartZoom;
   
   LStartTilt := FAppliedTilt;
   if LStartTilt < 0 then LStartTilt := LTargetTilt;
   LDiffTilt  := LTargetTilt - LStartTilt;
   
   LStartBearing := FAppliedBearing;
   if LStartBearing < 0 then LStartBearing := LTargetBearing;
   LDiffBearing  := LTargetBearing - LStartBearing;
   if LDiffBearing > 180.0 then LDiffBearing := LDiffBearing - 360.0
   else if LDiffBearing < -180.0 then LDiffBearing := LDiffBearing + 360.0;

   FLinearAnimID := TNeoAnimator.Setup
      .Interpolation.Linear
      .Duration(aDuration / 1000.0) // Duration do Animator é em segundos
      .StartFrom(FLinearAnimCoord)
      .FinishAt(FLocation)
      .AnimateCoordinate(
         procedure(aIter: Integer; aProgress: Single; aCoord: TNeoMapCoordinate)
         var
            LNowZoom, LNowTilt, LNowBearing: Single;
         begin
         FLinearAnimCoord := aCoord;
         if ((aProgress - LLastSyncedProgress) >= LProgressStep) or (aProgress >= 1.0) then
            begin
            LLastSyncedProgress := aProgress;
            
            LNowZoom := LStartZoom + (LDiffZoom * aProgress);
            LNowTilt := LStartTilt + (LDiffTilt * aProgress);
            
            LNowBearing := LStartBearing + (LDiffBearing * aProgress);
            if LNowBearing >= 360.0 then LNowBearing := LNowBearing - 360.0
            else if LNowBearing < 0.0 then LNowBearing := LNowBearing + 360.0;
            
            FProvider.SyncCameraAttitude(aCoord, LNowZoom, LNowTilt, LNowBearing, False, 0);
            FAppliedZoom    := LNowZoom;
            FAppliedTilt    := LNowTilt;
            FAppliedBearing := LNowBearing;
            
            DoCameraChanged(Self, False);
            end;
         end)
      .OnFinish(
         procedure
         begin
         FLinearAnimID := 0;
         FLinearAnimActive := False;
         FLinearAnimCoord := FLocation;
         FProvider.SyncCameraAttitude(FLocation, LTargetZoom, LTargetTilt, LTargetBearing, False, 0);
         FAppliedZoom    := LTargetZoom;
         FAppliedTilt    := LTargetTilt;
         FAppliedBearing := LTargetBearing;
         DoCameraChanged(Self, False);
         if Assigned(FOnLinearAnimateFinishProc) then
            FOnLinearAnimateFinishProc();
         end)
      .Start;
   end
else
   begin
   if FLinearAnimID <> 0 then
      begin
      TNeoAnimator.CancelAnimation(FLinearAnimID);
      FLinearAnimID := 0;
      FLinearAnimActive := False;
      end;
   FProvider.SyncCamera(FLocation, FZoom, FTilt, FBearing, aAnimate, aDuration);
   if not aAnimate then
      DoCameraChanged(Self, False);
   end;

FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
FProvider.SyncCorners(FCorners.TL, FCorners.TR, FCorners.BR, FCorners.BL);
end;

function TNeoMapView.Location(const aValue: TNeoMapCoordinate; const aAnimate: Boolean; const aDuration: Integer): TNeoMapView;
begin
FLocation := aValue;
if Assigned(FProvider) then
   begin
   if (FAnimationType = TNeoMapAnimationType.atNative) or aAnimate then
      FProvider.SyncCamera(FLocation, FZoom, FTilt, FBearing, aAnimate, aDuration)
   else
      RequestCameraSync;
   end;
if not aAnimate then
   DoCameraChanged(Self, False);
Result := Self;
end;
function TNeoMapView.Location(const aLat, aLng: Double; const aAnimate: Boolean; const aDuration: Integer): TNeoMapView;
begin
Result := Location(TNeoMapCoordinate.Create(aLat, aLng), aAnimate, aDuration);
end;

function TNeoMapView.Zoom(const aValue: Single; const aAnimate: Boolean; const aDuration: Integer): TNeoMapView;
begin
FZoom := aValue;
if Assigned(FProvider) then
   begin
   if (FAnimationType = TNeoMapAnimationType.atNative) or aAnimate then
      FProvider.SyncCamera(FLocation, FZoom, FTilt, FBearing, aAnimate, aDuration)
   else
      RequestCameraSync;
   end;
if not aAnimate then
   DoCameraChanged(Self, False);
Result := Self;
end;

Function TNeoMapView.Radius(const aValue : Single) : TNeoMapView;
Begin
FCorners.SetAll(aValue);
PropCornerRadius := aValue;
If Assigned(FProvider) Then
   FProvider.SyncCorners(FCorners.TL, FCorners.TR, FCorners.BR, FCorners.BL);
Result := Self;
End;

Function TNeoMapView.Radius(const aTL, aTR, aBR, aBL : Single) : TNeoMapView;
Begin
FCorners.TL := aTL;
FCorners.TR := aTR;
FCorners.BR := aBR;
FCorners.BL := aBL;
PropCornerRadius := aTL;
If Assigned(FProvider) Then
   FProvider.SyncCorners(FCorners.TL, FCorners.TR, FCorners.BR, FCorners.BL);
Result := Self;
End;

function TNeoMapView.Tilt(const aValue: Single): TNeoMapView;
begin
FTilt := aValue;
if Assigned(FProvider) then
   begin
   if FAnimationType = TNeoMapAnimationType.atNative then
      FProvider.SyncCamera(FLocation, FZoom, FTilt, FBearing, False, 0)
   else
      RequestCameraSync;
   end;
Result := Self;
end;

function TNeoMapView.Bearing(const aValue: Single): TNeoMapView;
begin
FBearing := aValue;
if Assigned(FProvider) then
   begin
   if FAnimationType = TNeoMapAnimationType.atNative then
      FProvider.SyncCamera(FLocation, FZoom, FTilt, FBearing, False, 0)
   else
      RequestCameraSync;
   end;
Result := Self;
end;

function TNeoMapView.GetCurrentCoordinate: TNeoMapCoordinate;
begin
if Assigned(FProvider) then
   Result := FProvider.GetCurrentCoordinate
else
   Result := FLocation;
end;

{ --- Fluent Map Type Methods --- }

function TNeoMapView.MapTypeNormal: TNeoMapView;
begin
FMapType := TNeoMapType.Normal;
if Assigned(FProvider) then
   FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.MapTypeSatellite: TNeoMapView;
begin
FMapType := TNeoMapType.Satellite;
if Assigned(FProvider) then
   FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.MapTypeHybrid: TNeoMapView;
begin
FMapType := TNeoMapType.Hybrid;
if Assigned(FProvider) then
   FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.MapTypeTerrain: TNeoMapView;
begin
FMapType := TNeoMapType.Terrain;
if Assigned(FProvider) then
   FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.MapTypeNone: TNeoMapView;
begin
FMapType := TNeoMapType.None;
if Assigned(FProvider) then
   FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

{ --- Fluent Control Methods --- }

function TNeoMapView.ShowZoom(const aValue: Boolean): TNeoMapView;
begin
FShowZoomButtons := aValue;
if aValue then
   FControlOptions := FControlOptions + [TNeoMapControlOption.coZoom]
else
   FControlOptions := FControlOptions - [TNeoMapControlOption.coZoom];

RenderCustomZoomButtons;
if Assigned(FProvider) then
   FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.ShowCompass(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FControlOptions := FControlOptions + [TNeoMapControlOption.coCompass]
else
   FControlOptions := FControlOptions - [TNeoMapControlOption.coCompass];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.ShowMyLocation(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FControlOptions := FControlOptions + [TNeoMapControlOption.coMyLocation]
else
   FControlOptions := FControlOptions - [TNeoMapControlOption.coMyLocation];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

{ --- Fluent Gesture Methods --- }

function TNeoMapView.AllowZoom(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FGestureOptions := FGestureOptions + [TNeoMapGestureOption.goZoom]
else
   FGestureOptions := FGestureOptions - [TNeoMapGestureOption.goZoom];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.AllowTilt(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FGestureOptions := FGestureOptions + [TNeoMapGestureOption.goTilt]
else
   FGestureOptions := FGestureOptions - [TNeoMapGestureOption.goTilt];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.AllowScroll(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FGestureOptions := FGestureOptions + [TNeoMapGestureOption.goScroll]
else
   FGestureOptions := FGestureOptions - [TNeoMapGestureOption.goScroll];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.AllowRotate(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FGestureOptions := FGestureOptions + [TNeoMapGestureOption.goRotate]
else
   FGestureOptions := FGestureOptions - [TNeoMapGestureOption.goRotate];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

{ --- Fluent Layer Methods --- }

function TNeoMapView.ShowTraffic(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FLayerOptions := FLayerOptions + [TNeoMapLayerOption.loTraffic]
else
   FLayerOptions := FLayerOptions - [TNeoMapLayerOption.loTraffic];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.ShowBuildings(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FLayerOptions := FLayerOptions + [TNeoMapLayerOption.loBuildings]
else
   FLayerOptions := FLayerOptions - [TNeoMapLayerOption.loBuildings];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.ShowPOI(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FLayerOptions := FLayerOptions + [TNeoMapLayerOption.loPointsOfInterest]
else
   FLayerOptions := FLayerOptions - [TNeoMapLayerOption.loPointsOfInterest];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.ShowUserLocation(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FLayerOptions := FLayerOptions + [TNeoMapLayerOption.loUserLocation]
else
   FLayerOptions := FLayerOptions - [TNeoMapLayerOption.loUserLocation];
if Assigned(FProvider) then FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.FollowWithHeading(const aValue: Boolean): TNeoMapView;
begin
if aValue then
   FLayerOptions := FLayerOptions + [TNeoMapLayerOption.loFollowWithHeading]
else
   FLayerOptions := FLayerOptions - [TNeoMapLayerOption.loFollowWithHeading];
if Assigned(FProvider) then
   FProvider.SyncSettings(FMapType, FControlOptions, FGestureOptions, FLayerOptions, FPadding);
Result := Self;
end;

function TNeoMapView.AddMarker(const aLat, aLon: Double; const aWidget: TNeoCoreControl; const aName: String = ''): TNeoMapView;
var
  LMarker : TNeoMapMarker;
begin
LMarker := TNeoMapMarker.Create(aLat, aLon, TNeoMapMarkerWidget(aWidget));
LMarker.Name := aName;
FMarkers.Add(LMarker);
Self.Child(aWidget);
EnsureIndicatorZOrder;

TNeoMapMarkerWidget(aWidget).PropOnClickProc := procedure(aObj: TObject)
   begin
   DoMarkerClick(LMarker);
   end;

Result := Self;
DoCameraChanged(Self);
end;

function TNeoMapView.AddPolyline(const aLine: TNeoMapPolyline): TNeoMapView;
begin
FPolylines.Add(aLine);
if Assigned(FProvider) then
   FProvider.AddNativePolyline(aLine);
Result := Self;
end;

function TNeoMapView.AddStatelessPolyline(const aLine: TNeoMapPolyline): TNeoMapView;
begin
if Assigned(FProvider) then
   FProvider.AddNativeStatelessPolyline(aLine);
Result := Self;
end;

function TNeoMapView.CreatePolyline: TNeoMapPolylineBuilder;
begin
Result := TNeoMapPolylineBuilder.Create(Self);
end;

function TNeoMapView.AddPolygon(const aPolygon: TNeoMapPolygon): TNeoMapView;
begin
FPolygons.Add(aPolygon);
if Assigned(FProvider) then
   FProvider.AddNativePolygon(aPolygon);
Result := Self;
end;

function TNeoMapView.CreatePolygon: TNeoMapPolygonBuilder;
begin
Result := TNeoMapPolygonBuilder.Create(Self);
end;

function TNeoMapView.AddCircle(const aCircle: TNeoMapCircle): TNeoMapView;
begin
FCircles.Add(aCircle);
if Assigned(FProvider) then
   FProvider.AddNativeCircle(aCircle);
Result := Self;
end;

function TNeoMapView.CreateCircle: TNeoMapCircleBuilder;
begin
Result := TNeoMapCircleBuilder.Create(Self);
end;

function TNeoMapView.ClearMarkers: TNeoMapView;
var
   I : Integer;
begin
for I := 0 to FMarkers.Count - 1 do
   RemoveChild(FMarkers[I].Widget);
FMarkers.Clear;
Result := Self;
end;

function TNeoMapView.ClearPolylines: TNeoMapView;
begin
if Assigned(FProvider) then
   FProvider.ClearNativePolylines;
FPolylines.Clear;
Result := Self;
end;

function TNeoMapView.ClearStatelessPolylines: TNeoMapView;
begin
{ Remove apenas polylines SNV/stateless; mantém nomeadas (áudio/vídeo/trajetos). }
if Assigned(FProvider) then
   FProvider.ClearNativeStatelessPolylines;
Result := Self;
end;

function TNeoMapView.ClearPolygons: TNeoMapView;
begin
if Assigned(FProvider) then
   FProvider.ClearNativePolygons;
FPolygons.Clear;
Result := Self;
end;

function TNeoMapView.ClearCircles: TNeoMapView;
begin
if Assigned(FProvider) then
   FProvider.ClearNativeCircles;
FCircles.Clear;
Result := Self;
end;

function TNeoMapView.GetMarkerByName(const aName: String): TNeoMapMarker;
var
   LItem : TNeoMapMarker;
begin
Result := nil;
for LItem in FMarkers do
   if SameText(LItem.Name, aName) then
      Exit(LItem);
end;

function TNeoMapView.GetPolylineByName(const aName: String): TNeoMapPolyline;
var
   LItem : TNeoMapPolyline;
begin
Result := nil;
for LItem in FPolylines do
   if SameText(LItem.Name, aName) then
      Exit(LItem);
end;

function TNeoMapView.GetPolygonByName(const aName: String): TNeoMapPolygon;
var
   LItem : TNeoMapPolygon;
begin
Result := nil;
for LItem in FPolygons do
   if SameText(LItem.Name, aName) then
      Exit(LItem);
end;

function TNeoMapView.GetCircleByName(const aName: String): TNeoMapCircle;
var
   LItem : TNeoMapCircle;
begin
Result := nil;
for LItem in FCircles do
   if SameText(LItem.Name, aName) then
      Exit(LItem);
end;

function TNeoMapView.RemoveMarkerByName(const aName: String): TNeoMapView;
var
   I : Integer;
begin
Result := Self;
for I := FMarkers.Count - 1 downto 0 do
   begin
   if SameText(FMarkers[I].Name, aName) then
      begin
      RemoveChild(FMarkers[I].Widget);
      FMarkers.Delete(I);
      Break;
      end;
   end;
end;

function TNeoMapView.RemovePolylineByName(const aName: String): TNeoMapView;
var
   I : Integer;
begin
Result := Self;
for I := FPolylines.Count - 1 downto 0 do
   begin
   if SameText(FPolylines[I].Name, aName) then
      begin
      if Assigned(FProvider) then
         FProvider.RemoveNativePolyline(I);
      FPolylines.Delete(I);
      Break;
      end;
   end;
end;

function TNeoMapView.RemovePolygonByName(const aName: String): TNeoMapView;
var
   I : Integer;
begin
Result := Self;
for I := FPolygons.Count - 1 downto 0 do
   begin
   if SameText(FPolygons[I].Name, aName) then
      begin
      if Assigned(FProvider) then
         FProvider.RemoveNativePolygon(I);
      FPolygons.Delete(I);
      Break;
      end;
   end;
end;

function TNeoMapView.RemoveCircleByName(const aName: String): TNeoMapView;
var
   I : Integer;
begin
Result := Self;
for I := FCircles.Count - 1 downto 0 do
   begin
   if SameText(FCircles[I].Name, aName) then
      begin
      if Assigned(FProvider) then
         FProvider.RemoveNativeCircle(I);
      FCircles.Delete(I);
      Break;
      end;
   end;
end;

function TNeoMapView.CenterIndicator: TNeoMapCenterIndicatorBuilder;
begin
Result := TNeoMapCenterIndicatorBuilder.Create(Self);
end;

{ TNeoMapCenterIndicatorBuilder }

constructor TNeoMapCenterIndicatorBuilder.Create(const aMap: TNeoMapView);
begin
inherited Create;
FMap := aMap;
end;

destructor TNeoMapCenterIndicatorBuilder.Destroy;
begin
inherited;
end;

function TNeoMapCenterIndicatorBuilder.ImageName(const aValue: String): TNeoMapCenterIndicatorBuilder;
var
   LImage : TNeoImage;
begin
FMap.FCenterIndicatorImage := aValue;
if not Assigned(FMap.FCenterIndicator) then
   begin
   { TNeoImage nasce com UseThemeBackground=True — no mapa isso vira quadro branco
     atrás de PNGs com alpha (carro/alvo). Indicador deve ser só a imagem. }
   LImage := Widget.Image;
   LImage.UseThemeBackground(False);
   LImage.Background.None.Done;
   LImage.ImageName(aValue);
   LImage.Size(48, 48); // default
   LImage.HitTest(False); { nao interceptar clique do mapa }
   FMap.FCenterIndicator := LImage;
   FMap.Child(FMap.FCenterIndicator);
   FMap.EnsureIndicatorZOrder;
   end
else if FMap.FCenterIndicator is TNeoImage then
   begin
   LImage := TNeoImage(FMap.FCenterIndicator);
   LImage.UseThemeBackground(False);
   LImage.Background.None.Done;
   LImage.ImageName(aValue);
   LImage.HitTest(False);
   end;
Result := Self;
end;

function TNeoMapCenterIndicatorBuilder.ImageSize(const aWidth, aHeight: Single): TNeoMapCenterIndicatorBuilder;
begin
if Assigned(FMap.FCenterIndicator) and (FMap.FCenterIndicator is TNeoImage) then
   TNeoImage(FMap.FCenterIndicator).Size(aWidth, aHeight);
Result := Self;
end;

function TNeoMapCenterIndicatorBuilder.ImageSize(const aSize: Single): TNeoMapCenterIndicatorBuilder;
begin
Result := ImageSize(aSize, aSize);
end;

function TNeoMapCenterIndicatorBuilder.RotationAngle(const aValue: Single): TNeoMapCenterIndicatorBuilder;
var
   LMap        : TNeoMapView;
   LImage      : TNeoImage;
   LFromAngle  : Single;
   LDeltaAngle : Single;
   LToAngle    : Single;
   LTarget     : Single;
   LAnimID     : Integer;
begin
{ Nao capturar FMap/Self nos closures: .Done libera o builder enquanto a
  animacao (0.3s) ainda pode disparar OnFinish no VSync. }
LMap    := FMap;
LTarget := aValue;
Result  := Self;
if (LMap = Nil) or (Not Assigned(LMap.FCenterIndicator)) then
   Exit;
if not (LMap.FCenterIndicator is TNeoImage) then
   Exit;

LImage := TNeoImage(LMap.FCenterIndicator);
LFromAngle := LImage.PropRotationAngle;
LDeltaAngle := LTarget - LFromAngle;
if LDeltaAngle > 180 then LDeltaAngle := LDeltaAngle - 360
else if LDeltaAngle < -180 then LDeltaAngle := LDeltaAngle + 360;

if Abs(LDeltaAngle) <= 0.01 then
   begin
   LImage.RotationAngle(LTarget);
   Exit;
   end;

if LMap.FCenterRotationAnimID <> 0 then
   begin
   TNeoAnimator.CancelAnimation(LMap.FCenterRotationAnimID);
   LMap.FCenterRotationAnimID := 0;
   end;

LToAngle := LFromAngle + LDeltaAngle;
LAnimID := TNeoAnimator.Setup
   .Interpolation.Sinusoidal
   .Duration(0.3)
   .StartFrom(LFromAngle)
   .FinishAt(LToAngle)
   .AnimateFloat(
      procedure(aIter: Integer; aCurrentAngle: Single)
      begin
      if LImage <> Nil then
         LImage.RotationAngle(aCurrentAngle);
      end)
   .OnFinish(
      procedure
      begin
      if LImage <> Nil then
         LImage.RotationAngle(LTarget);
      { So zera se ainda for esta animacao (cancel/nova rotacao no meio). }
      if (LMap <> Nil) and (LMap.FCenterRotationAnimID = LAnimID) then
         LMap.FCenterRotationAnimID := 0;
      end)
   .Start;
LMap.FCenterRotationAnimID := LAnimID;
end;

function TNeoMapCenterIndicatorBuilder.Text: TNeoTextDefBuilder<TNeoMapCenterIndicatorBuilder>;
begin
if not Assigned(FMap.FCenterIndicatorText) then
   begin
   FMap.FCenterIndicatorText := Widget.Text;
   FMap.FCenterIndicatorText
      .AutoWidth(True)
      .AutoHeight(True);
   FMap.FCenterIndicatorText.Text
      .Align.HorizontalCenter
      .Align.VerticalCenter
      .Done;
   // Fundo padro em estilo Pill para dar contraste no mapa
   FMap.FCenterIndicatorText.Background.Color($99000000).Done;
   FMap.FCenterIndicatorText.Text.Font.Color(TAlphaColors.White).Done.Done;
   FMap.FCenterIndicatorText.Padding(8, 4, 8, 4);
   FMap.FCenterIndicatorText.PropCornerRadius := 10;

   FMap.Child(FMap.FCenterIndicatorText);
   FMap.EnsureIndicatorZOrder;
   end;
FMap.FCenterIndicatorText.HitTest(False); { distancia ao eixo — nao bloquear clique do mapa }
Result := TNeoTextDefBuilder<TNeoMapCenterIndicatorBuilder>.Create(Self, FMap.FCenterIndicatorText.PropTextSettings);
end;

function TNeoMapCenterIndicatorBuilder.Done: TNeoMapView;
begin
FMap.EnsureIndicatorZOrder;
FMap.DoCameraChanged(FMap, True);
Result := FMap;
Free;
end;

function TNeoMapView.MapPadding(const aL, aT, aR, aB: Single): TNeoMapView;
begin
FPadding := RectF(aL, aT, aR, aB);
if Assigned(FProvider) then
   FProvider.SetPadding(aL, aT, aR, aB);
Result := Self;
end;

function TNeoMapView.DefinePolyline(const aIndex: Integer; const aColor: TAlphaColor; const aStroke: Single): TNeoMapView;
begin
Result := Self;
if (aIndex >= 0) and (aIndex < FPolylines.Count) then
   begin
   FPolylines[aIndex].StrokeColor := aColor;
   FPolylines[aIndex].Thickness := aStroke;
   if Assigned(FProvider) then
      FProvider.UpdatePolylineStyle(aIndex, aColor, aStroke);
   end;
end;

function TNeoMapView.DefinePolygon(const aIndex: Integer; const aFill, aStroke: TAlphaColor; const aThickness: Single): TNeoMapView;
begin
Result := Self;
if (aIndex >= 0) and (aIndex < FPolygons.Count) then
   begin
   FPolygons[aIndex].FillColor   := aFill;
   FPolygons[aIndex].StrokeColor := aStroke;
   FPolygons[aIndex].Thickness := aThickness;
   if Assigned(FProvider) then
      FProvider.UpdatePolygonStyle(aIndex, aFill, aStroke, aThickness);
   end;
end;

function TNeoMapView.ZoomButtons: TNeoMapZoomButtonBuilder;
begin
Result := TNeoMapZoomButtonBuilder.Create(Self, FZoomButtonsOptions);
end;

procedure TNeoMapView.RenderCustomZoomButtons;
var
   LPosX, LPosY   : Single;
   LTotalW, LTotalH: Single;
begin
if not FShowZoomButtons then
   begin
   if Assigned(FBtnPlus)  then FBtnPlus .Visible(False);
   if Assigned(FBtnMinus) then FBtnMinus.Visible(False);
   Exit;
   end;

if not Assigned(FBtnPlus) then
   begin
   FBtnPlus := Widget.IconButton;
   FBtnPlus
      .Theme
         .Colors(False)
         .Background(False)
         .Done
      .OnClick(procedure
         begin
         if FZoom >= GetMaxZoomLevel then Exit;
         FZoom := FZoom + 1;
         Zoom(FZoom, True, 300);
         end);
   Child(FBtnPlus);
   end;

if not Assigned(FBtnMinus) then
   begin
   FBtnMinus := Widget.IconButton;
   FBtnMinus
      .Theme
         .Colors(False)
         .Background(False)
         .Done
      .OnClick(procedure
         begin
         if FZoom <= GetMinZoomLevel then Exit;
         FZoom := FZoom - 1;
         Zoom(FZoom, True, 300);
         end);
   Child(FBtnMinus);
   end;

{ 2. Aplica��o de Estilos e Dimens�es }
FBtnPlus
   .IconName(FZoomButtonsOptions.PlusIcon.PropName)
   .Background.Color(FZoomButtonsOptions.BgColor).Radius(FZoomButtonsOptions.CornerRadius).Done
   .Icon.Color(FZoomButtonsOptions.IconColor).Done
   .Size(FZoomButtonsOptions.ButtonSize, FZoomButtonsOptions.ButtonSize)
   .Visible(True);

FBtnMinus
   .IconName(FZoomButtonsOptions.MinusIcon.PropName)
   .Background.Color(FZoomButtonsOptions.BgColor).Radius(FZoomButtonsOptions.CornerRadius).Done
   .Icon.Color(FZoomButtonsOptions.IconColor).Done
   .Size(FZoomButtonsOptions.ButtonSize, FZoomButtonsOptions.ButtonSize)
   .Visible(True);

{ 3. C�lculo de Tamanho Total do Conjunto }
if FZoomButtonsOptions.Vertical then
   begin
   LTotalW := FZoomButtonsOptions.ButtonSize;
   LTotalH := (FZoomButtonsOptions.ButtonSize * 2) + 2;
   end
else
   begin
   LTotalW := (FZoomButtonsOptions.ButtonSize * 2) + 2;
   LTotalH := FZoomButtonsOptions.ButtonSize;
   end;

{ 4. C�lculo da Posi��o Base (Ancoragem) }
case FZoomButtonsOptions.HAlign of
   TTextAlign.Leading : LPosX := FZoomButtonsOptions.Margins.Left;
   TTextAlign.Center  : LPosX := (PropWidth - LTotalW) / 2 + FZoomButtonsOptions.Margins.Left - FZoomButtonsOptions.Margins.Right;
   TTextAlign.Trailing: LPosX := PropWidth - LTotalW - FZoomButtonsOptions.Margins.Right;
else
   LPosX := PropWidth - LTotalW - FZoomButtonsOptions.Margins.Right;
   end;

case FZoomButtonsOptions.VAlign of
   TTextAlign.Leading : LPosY := FZoomButtonsOptions.Margins.Top;
   TTextAlign.Center  : LPosY := (PropHeight - LTotalH) / 2 + FZoomButtonsOptions.Margins.Top - FZoomButtonsOptions.Margins.Bottom;
   TTextAlign.Trailing: LPosY := PropHeight - LTotalH - FZoomButtonsOptions.Margins.Bottom;
else
   LPosY := PropHeight - LTotalH - FZoomButtonsOptions.Margins.Bottom;
   end;

{ 5. Posicionamento Individual }
FBtnPlus.Align.None.Pos(LPosX, LPosY);

if FZoomButtonsOptions.Vertical then
   FBtnMinus.Align.None.Pos(LPosX, LPosY + FZoomButtonsOptions.ButtonSize + 2)
else
   FBtnMinus.Align.None.Pos(LPosX + FZoomButtonsOptions.ButtonSize + 2, LPosY);
end;

function TNeoMapView.GetMinZoomLevel: Single;
begin
Result := 2;
if Assigned(FProvider) then
   Result := FProvider.GetMinZoomLevel;
end;

function TNeoMapView.GetMaxZoomLevel: Single;
begin
Result := 21;
if Assigned(FProvider) then
   Result := FProvider.GetMaxZoomLevel;
end;

{ --- Fluent Event Overloads --- }

function TNeoMapView.OnMapClick(const aValue: TProc<TNeoMapCoordinate>): TNeoMapView;
begin
FOnMapClickProc := aValue;
Result := Self;
end;

function TNeoMapView.OnMarkerClick(const aValue: TProc<String>): TNeoMapView;
begin
FOnMarkerClickProc := aValue;
Result := Self;
end;

function TNeoMapView.OnPolylineClick(const aValue: TProc<String>): TNeoMapView;
begin
FOnPolylineClickProc := aValue;
Result := Self;
end;

function TNeoMapView.OnPolygonClick(const aValue: TProc<String>): TNeoMapView;
begin
FOnPolygonClickProc := aValue;
Result := Self;
end;

function TNeoMapView.OnCircleClick(const aValue: TProc<String>): TNeoMapView;
begin
FOnCircleClickProc := aValue;
Result := Self;
end;

function TNeoMapView.OnMapReady(const aValue: TProc): TNeoMapView;
{$IFDEF MSWINDOWS}
Var
   LWeakRef : INeoMapWeakRef;
{$ENDIF}
begin
FOnMapReadyProc := aValue;
Result := Self;
{$IFDEF MSWINDOWS}
{ Garante ready mesmo se o callback foi registrado apos o PostTask do Create. }
If (FProvider = Nil) And (Not FIsReady) And Assigned(FOnMapReadyProc) Then
   Begin
   LWeakRef := FWeakRef;
   VSyncManager.PostTask(
      Procedure
      Var
         LMap : TNeoMapView;
      Begin
      LMap := LWeakRef.GetTarget;
      If (LMap <> Nil) And (Not LMap.FIsReady) And (LMap.FProvider = Nil) Then
         LMap.DoMapReady;
      End, 1);
   End;
{$ENDIF}
end;

function TNeoMapView.OnCameraChanged(const aValue: TProc<TObject>): TNeoMapView;
begin
FOnCameraChangedProc := aValue;
Result := Self;
end;

function TNeoMapView.OnCameraChanged(const aValue: TProc): TNeoMapView;
begin
FOnCameraChangedProc := procedure(Sender: TObject)
   begin
   if Assigned(aValue) then aValue();
   end;
Result := Self;
end;

function TNeoMapView.OnCameraIdle(const aValue: TProc<TObject>): TNeoMapView;
begin
FOnCameraIdleProc := aValue;
Result := Self;
end;

function TNeoMapView.OnCameraIdle(const aValue: TProc): TNeoMapView;
begin
FOnCameraIdleProc := procedure(Sender: TObject)
   begin
   if Assigned(aValue) then aValue();
   end;
Result := Self;
end;

function TNeoMapView.OnCameraMove(const aValue: TProc<TObject>): TNeoMapView;
begin
FOnCameraMoveProc := aValue;
Result := Self;
end;

function TNeoMapView.OnCameraMove(const aValue: TProc): TNeoMapView;
begin
FOnCameraMoveProc := procedure(Sender: TObject)
   begin
   if Assigned(aValue) then aValue();
   end;
Result := Self;
end;

function TNeoMapView.OnUserGestureStart(const aValue: TProc): TNeoMapView;
begin
FOnUserGestureStartProc := aValue;
Result := Self;
end;

function TNeoMapView.OnUserGestureEnd(const aValue: TProc): TNeoMapView;
begin
FOnUserGestureEndProc := aValue;
Result := Self;
end;

function TNeoMapView.OnLinearAnimateFinish(const aValue: TProc): TNeoMapView;
begin
FOnLinearAnimateFinishProc := aValue;
Result := Self;
end;

{ TNeoMapPolylineBuilder }

constructor TNeoMapPolylineBuilder.Create(const aMap: TNeoMapView);
begin
inherited Create;
FMap      := aMap;
FPolyline := TNeoMapPolyline.Create;
end;

destructor TNeoMapPolylineBuilder.Destroy;
begin
if Assigned(FPolyline) then FPolyline.Free;
inherited;
end;

function TNeoMapPolylineBuilder.AddPoint(const aLat, aLng: Double): TNeoMapPolylineBuilder;
begin
SetLength(FPolyline.Points, Length(FPolyline.Points) + 1);
FPolyline.Points[High(FPolyline.Points)] := TNeoMapCoordinate.Create(aLat, aLng);
Result := Self;
end;

function TNeoMapPolylineBuilder.AddPoint(const aCoord: TNeoMapCoordinate): TNeoMapPolylineBuilder;
begin
SetLength(FPolyline.Points, Length(FPolyline.Points) + 1);
FPolyline.Points[High(FPolyline.Points)] := aCoord;
Result := Self;
end;

function TNeoMapPolylineBuilder.AddPointArray(const aCoords: TArray<TNeoMapCoordinate>): TNeoMapPolylineBuilder;
var
   LCurrentLen, LNewLen, I: Integer;
begin
LCurrentLen := Length(FPolyline.Points);
LNewLen     := Length(aCoords);
SetLength(FPolyline.Points, LCurrentLen + LNewLen);
for I := 0 to LNewLen - 1 do
    FPolyline.Points[LCurrentLen + I] := aCoords[I];
Result := Self;
end;

function TNeoMapPolylineBuilder.AddPointArray(const aCoords: TArray<TArray<Double>>): TNeoMapPolylineBuilder;
var
   LCurrentLen, LNewLen, I: Integer;
begin
LCurrentLen := Length(FPolyline.Points);
LNewLen     := Length(aCoords);
SetLength(FPolyline.Points, LCurrentLen + LNewLen);
for I := 0 to LNewLen - 1 do
    begin
    if Length(aCoords[I]) >= 2 then
       FPolyline.Points[LCurrentLen + I] := TNeoMapCoordinate.Create(aCoords[I][0], aCoords[I][1]);
    end;
Result := Self;
end;

function TNeoMapPolylineBuilder.Color(const aColor: TAlphaColor): TNeoMapPolylineBuilder;
begin
FPolyline.StrokeColor := aColor;
Result := Self;
end;

function TNeoMapPolylineBuilder.Stroke(const aWidth: Single): TNeoMapPolylineBuilder;
begin
FPolyline.Thickness := aWidth;
Result := Self;
end;

function TNeoMapPolylineBuilder.AdaptiveStroke(const aValue: Boolean): TNeoMapPolylineBuilder;
begin
FPolyline.AdaptiveStroke := aValue;
Result := Self;
end;

function TNeoMapPolylineBuilder.Name(const aValue: String): TNeoMapPolylineBuilder;
begin
FPolyline.Name := aValue;
Result := Self;
end;

function TNeoMapPolylineBuilder.Clickable(const aValue: Boolean): TNeoMapPolylineBuilder;
begin
FPolyline.Clickable := aValue;
Result := Self;
end;

function TNeoMapPolylineBuilder.Done: TNeoMapView;
begin
FMap.AddPolyline(FPolyline);
FPolyline := nil;
Result := FMap;
Free;
end;

function TNeoMapPolylineBuilder.StatelessDone: TNeoMapView;
begin
FMap.AddStatelessPolyline(FPolyline);
FPolyline.Free;
FPolyline := nil;
Result := FMap;
Free;
end;

{ TNeoMapPolygonBuilder }

constructor TNeoMapPolygonBuilder.Create(const aMap: TNeoMapView);
begin
inherited Create;
FMap     := aMap;
FPolygon := TNeoMapPolygon.Create;
end;

destructor TNeoMapPolygonBuilder.Destroy;
begin
if Assigned(FPolygon) then FPolygon.Free;
inherited;
end;

function TNeoMapPolygonBuilder.Name(const aValue: String): TNeoMapPolygonBuilder;
begin
FPolygon.Name := aValue;
Result := Self;
end;

function TNeoMapPolygonBuilder.FillColor(const aColor: TAlphaColor): TNeoMapPolygonBuilder;
begin
FPolygon.FillColor := aColor;
Result := Self;
end;

function TNeoMapPolygonBuilder.StrokeColor(const aColor: TAlphaColor): TNeoMapPolygonBuilder;
begin
FPolygon.StrokeColor := aColor;
Result := Self;
end;

function TNeoMapPolygonBuilder.Thickness(const aWidth: Single): TNeoMapPolygonBuilder;
begin
FPolygon.Thickness := aWidth;
Result := Self;
end;

function TNeoMapPolygonBuilder.StrokeWidth(const aWidth: Single): TNeoMapPolygonBuilder;
begin
Result := Thickness(aWidth);
end;

function TNeoMapPolygonBuilder.AddPoint(const aLat, aLng: Double): TNeoMapPolygonBuilder;
begin
SetLength(FPolygon.Points, Length(FPolygon.Points) + 1);
FPolygon.Points[High(FPolygon.Points)] := TNeoMapCoordinate.Create(aLat, aLng);
Result := Self;
end;

function TNeoMapPolygonBuilder.AddPoint(const aCoord: TNeoMapCoordinate): TNeoMapPolygonBuilder;
begin
SetLength(FPolygon.Points, Length(FPolygon.Points) + 1);
FPolygon.Points[High(FPolygon.Points)] := aCoord;
Result := Self;
end;

function TNeoMapPolygonBuilder.AddPointArray(const aCoords: TArray<TNeoMapCoordinate>): TNeoMapPolygonBuilder;
var
   LCurrentLen, LNewLen, I: Integer;
begin
LCurrentLen := Length(FPolygon.Points);
LNewLen     := Length(aCoords);
SetLength(FPolygon.Points, LCurrentLen + LNewLen);
for I := 0 to LNewLen - 1 do
    FPolygon.Points[LCurrentLen + I] := aCoords[I];
Result := Self;
end;

function TNeoMapPolygonBuilder.AddHole(const aPoints: TArray<TNeoMapCoordinate>): TNeoMapPolygonBuilder;
begin
SetLength(FPolygon.Holes, Length(FPolygon.Holes) + 1);
FPolygon.Holes[High(FPolygon.Holes)] := aPoints;
Result := Self;
end;

function TNeoMapPolygonBuilder.ZIndex(const aValue: Single): TNeoMapPolygonBuilder;
begin
FPolygon.ZIndex := aValue;
Result := Self;
end;

function TNeoMapPolygonBuilder.Visible(const aValue: Boolean): TNeoMapPolygonBuilder;
begin
FPolygon.Visible := aValue;
Result := Self;
end;

function TNeoMapPolygonBuilder.Clickable(const aValue: Boolean): TNeoMapPolygonBuilder;
begin
FPolygon.Clickable := aValue;
Result := Self;
end;

function TNeoMapPolygonBuilder.Done: TNeoMapView;
begin
FMap.AddPolygon(FPolygon);
FPolygon := nil;
Result := FMap;
Free;
end;

{ TNeoMapCircleBuilder }

constructor TNeoMapCircleBuilder.Create(const aMap: TNeoMapView);
begin
inherited Create;
FMap    := aMap;
FCircle := TNeoMapCircle.Create;
end;

destructor TNeoMapCircleBuilder.Destroy;
begin
if Assigned(FCircle) then FCircle.Free;
inherited;
end;

function TNeoMapCircleBuilder.Name(const aValue: String): TNeoMapCircleBuilder;
begin
FCircle.Name := aValue;
Result := Self;
end;

function TNeoMapCircleBuilder.Center(const aLat, aLng: Double): TNeoMapCircleBuilder;
begin
FCircle.Center := TNeoMapCoordinate.Create(aLat, aLng);
Result := Self;
end;

function TNeoMapCircleBuilder.Center(const aCoord: TNeoMapCoordinate): TNeoMapCircleBuilder;
begin
FCircle.Center := aCoord;
Result := Self;
end;

function TNeoMapCircleBuilder.Radius(const aMeters: Double): TNeoMapCircleBuilder;
begin
FCircle.Radius := aMeters;
Result := Self;
end;

function TNeoMapCircleBuilder.FillColor(const aColor: TAlphaColor): TNeoMapCircleBuilder;
begin
FCircle.FillColor := aColor;
Result := Self;
end;

function TNeoMapCircleBuilder.StrokeColor(const aColor: TAlphaColor): TNeoMapCircleBuilder;
begin
FCircle.StrokeColor := aColor;
Result := Self;
end;

function TNeoMapCircleBuilder.Thickness(const aWidth: Single): TNeoMapCircleBuilder;
begin
FCircle.Thickness := aWidth;
Result := Self;
end;

function TNeoMapCircleBuilder.StrokeWidth(const aWidth: Single): TNeoMapCircleBuilder;
begin
Result := Thickness(aWidth);
end;

function TNeoMapCircleBuilder.ZIndex(const aValue: Single): TNeoMapCircleBuilder;
begin
FCircle.ZIndex := aValue;
Result := Self;
end;

function TNeoMapCircleBuilder.Visible(const aValue: Boolean): TNeoMapCircleBuilder;
begin
FCircle.Visible := aValue;
Result := Self;
end;

function TNeoMapCircleBuilder.Clickable(const aValue: Boolean): TNeoMapCircleBuilder;
begin
FCircle.Clickable := aValue;
Result := Self;
end;

function TNeoMapCircleBuilder.Done: TNeoMapView;
begin
FMap.AddCircle(FCircle);
FCircle := nil;
Result := FMap;
Free;
end;

{ TNeoMapMarker }

constructor TNeoMapMarker.Create(const aLat, aLon: Double; const aWidget: TNeoMapMarkerWidget);
begin
inherited Create;
FLatitude  := aLat;
FLongitude := aLon;
FWidget    := aWidget;
end;

destructor TNeoMapMarker.Destroy;
begin
if Assigned(FSnapshot) then FSnapshot.Free;
inherited;
end;

function TNeoMapMarker.GetSnapshot(const aScale: Single): TBitmap;
begin
if not Assigned(FSnapshot) then
   begin
   FSnapshot := TBitmap.Create(Round(Widget.PropWidth * aScale), Round(Widget.PropHeight * aScale));
   FSnapshot.SkiaDraw(
      procedure(const aCanvas: ISkCanvas)
      begin
      aCanvas.Scale(aScale, aScale);
      Widget.PaintImage(aCanvas);
      end);
   end;
Result := FSnapshot;
end;

function TNeoMapView.BringNativeToFront: TNeoMapView;
var
   LNative : INeoNativeZOrderControl;
begin
if Supports(FProvider, INeoNativeZOrderControl, LNative) then
   LNative.BringNativeToFront;
Result := Self;
end;

function TNeoMapView.SendNativeToBack: TNeoMapView;
var
   LNative : INeoNativeZOrderControl;
begin
if Supports(FProvider, INeoNativeZOrderControl, LNative) then
   LNative.SendNativeToBack;
Result := Self;
end;

end.
