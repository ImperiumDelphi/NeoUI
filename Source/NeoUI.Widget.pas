unit NeoUI.Widget;

{ ============================================================================ }
{ Widget — Fábrica Universal para Componentes do ISFramework                     }
{                                                                              }
{ Propósito: Prover uma sintaxe declarativa limpa (Top-Down UI).               }
{ Apenas esta Unit precisa ser declarada na Uses do Formulário.                }
{ ============================================================================ }

interface

uses
   NeoUI.WidgetBase,
   NeoUI.Camera,
   NeoUI.VideoPlayer,
   NeoUI.WebView,
   NeoUI.Report.Preview,
   NeoUI.PdfViewer,
   NeoUI.AudioPlayer,
   NeoUI.AudioWaveform,
   NeoUI.VoiceNotePlayer,
   NeoUI.Hint,
   NeoUI.MediaControl,
   NeoUI.DataCard.IDE,
   NeoUI.Maps.Marker.Catalog,
   NeoUI.Map,
   NeoUI.MapCoordenate,
   NeoUI.Form,
   NeoUI.CoreControl,
   NeoUI.CorePath,
   NeoUI.Compass,
   NeoUI.Sensors.Widgets,
   NeoUI.Objects,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Buttons,
   NeoUI.Layouts,
   NeoUI.Text,
   NeoUI.ComboBox,
   NeoUI.FabMenu,
   NeoUI.MorphWidget,
   NeoUI.CheckBox,
   NeoUI.ButtonGroup,
   NeoUI.DatePickers,
   NeoUI.FloatingToolbar,
   NeoUI.Navigation,
   NeoUI.DataCard,
   NeoUI.DataCardList,
   NeoUI.DataCardHorizontalList,
   NeoUI.DataCardTree,
   NeoUI.DataTable,
   NeoUI.Card,
   NeoUI.Carousel,
   NeoUI.LoadingIndicator,
   NeoUI.ScrollBar,
   NeoUI.WavyProgressIndicator,
   NeoUI.WavyTracker,
   NeoUI.TrackBar,
   NeoUI.PillSelect,
   NeoUI.StepIndicator,
   NeoUI.SplitButton,
   NeoUI.SvgWidget,
   NeoUI.WaitWidget,
   NeoUI.ColorSelect,
   NeoUI.ColorSwatchPanel,
   NeoUI.ColorPickerPanel,
   NeoUI.ColorUtils,
   NeoUI.NaviBar,
   NeoUI.Edit,
   NeoUI.Image,
   NeoUI.ImageViewer,
   NeoUI.Maps.Marker,
   NeoUI.QRCode,
   NeoUI.SmartQRCode,
   NeoUI.WidgetShow,
   NeoUI.Rating,
   NeoUI.SpinButton,
   NeoUI.WeekStrip,
   NeoUI.TimeSlotGrid,
   NeoUI.KpiCard,
   NeoUI.ActivityBar;

type
   { Factory Global para Instanciação Declarativa de Componentes (Top-Down UI) }
   Widget = class
      Private
         Class Function FindControl<T: TNeoCoreControl, constructor>(Const AName: String): T; Overload;
         type
            TNeoWidgetLayoutFactory = class
               public
                  class function Scroll                              : TNeoScroll;                 Overload;
                  class function Simple                              : TNeoLayout;                 Overload;
                  class function Elastic                             : TNeoElasticLayout;          Overload;
                  class function FlexFlow                            : TNeoFlexFlowLayout;         Overload;
                  class function UniformGrid                         : TNeoUniformGridLayout;      Overload;
                  class function Masonry                             : TNeoMasonryLayout;          Overload;
                  class function AdaptiveSpanning                    : TNeoAdaptiveSpanningLayout; Overload;
                  class function Staggered                           : TNeoStaggeredLayout;        Overload;
                  class function Stack                               : TNeoStackLayout;            Overload;
                  class function Aspect                              : TNeoAspectLayout;           Overload;

                  class function Scroll          (Const aN : String) : TNeoScroll;                 Overload;
                  class function Simple          (Const aN : String) : TNeoLayout;                 Overload;
                  class function Elastic         (Const aN : String) : TNeoElasticLayout;          Overload;
                  class function FlexFlow        (Const aN : String) : TNeoFlexFlowLayout;         Overload;
                  class function UniformGrid     (Const aN : String) : TNeoUniformGridLayout;      Overload;
                  class function Masonry         (Const aN : String) : TNeoMasonryLayout;          Overload;
                  class function AdaptiveSpanning(Const aN : String) : TNeoAdaptiveSpanningLayout; Overload;
                  class function Staggered       (Const aN : String) : TNeoStaggeredLayout;        Overload;
                  class function Stack           (Const aN : String) : TNeoStackLayout;            Overload;
                  class function Aspect          (Const aN : String) : TNeoAspectLayout;           Overload;
               end;
            TNeoWidgetAppFactory = class
               public
                  function Open(const aUrl: String): Boolean;
                  function MapsRoute(const aLatitude, aLongitude: Double): Boolean;
               end;
      public
         class var
            Layout : TNeoWidgetLayoutFactory;
            App    : TNeoWidgetAppFactory;
      public
         class function CreateNew(Const aClassName, aNewName : String) : TNeoWidget;
         class function Control                : TNeoCoreControl;               Overload;
         class function CoreRectangle          : TNeoRectangle;                 Overload;
         class function CoreCircle             : TNeoCircle;                    Overload;
         class function CoreEllipse            : TNeoEllipse;                   Overload;
         class function CoreArc                : TNeoArc;                       Overload;
         class function CorePie                : TNeoPie;                       Overload;
         class function CoreLine               : TNeoLine;                      Overload;
         class function CorePath               : TNeoCorePath;                  Overload;
         class function Rectangle              : TNeoRectangle;                 Overload;
         class function Panel                  : TNeoWidget;                    Overload;
         class function ClickPanel             : TNeoClickableWidget;           Overload;
         class function Circle                 : TNeoCircle;                    Overload;
         class function Ellipse                : TNeoEllipse;                   Overload;
         class function Arc                    : TNeoArc;                       Overload;
         class function Pie                    : TNeoPie;                       Overload;
         class function Line                   : TNeoLine;                      Overload;
         class function HorizontalLine         : TNeoHorizontalLine;            Overload;
         class function VerticalLine           : TNeoVerticalLine;              Overload;
         class function Path                   : TNeoPath;                      Overload;
         class function Icon                   : TNeoCoreIcon;                  Overload;
         class function BaseText               : TNeoCoreText;                  Overload;
         class function Text                   : TNeoText;                      Overload;
         class function TitleText              : TNeoTitleText;                 Overload;
         class function IconTitleText          : TNeoIconTitleText;             Overload;
         class function IconText               : TNeoIconText;                  Overload;
         class function Badge                  : TNeoBadge;                     Overload;
         class function ComboBox               : TNeoComboBox;                  Overload;
         class function ButtonBase             : TNeoButtonBase;                Overload;
         class function IconButton             : TNeoIconButton;                Overload;
         class function TextButton             : TNeoTextButton;                Overload;
         class function IconTextButton         : TNeoIconTextButton;            Overload;
         class function ButtonGroup            : TNeoButtonGroupBuilder;        Overload;
         class function ElasticButtonGroup     : TNeoElasticButtonGroupBuilder; Overload;
         class function FabMenu                : TNeoFabMenuBuilder;            Overload;
         class function Morph                  : TNeoMorphBuilder;              Overload;
         class function CheckBox               : TNeoCheckBox;                  Overload;
         class function DatePicker             : TNeoDatePicker;                Overload;
         class function DateRangePicker        : TNeoDateRangePicker;           Overload;
         class function DatePickerDialog       : TNeoDatePickerDialog;          Overload;
         class function FloatingToolbar        : TNeoFloatingToolbarBuilder;    Overload;
         class function NavigationBar          : TNeoNavigationBarBuilder;      Overload;
         class function NavigationRail         : TNeoNavigationRailBuilder;     Overload;
         class function NavigationDrawer       : TNeoNavigationDrawerBuilder;   Overload;
         class function Carousel               : TNeoCarousel;                  Overload;
         class function DataCard               : TNeoDataCard;                  Overload;
         class function DataCardList           : TNeoDataCardList;              Overload;
         class function DataCardHorizontalList : TNeoDataCardHorizontalList;    Overload;
         class function DataCardTree           : TNeoDataCardTree;              Overload;
         class function DataTable              : TNeoDataTable;                 Overload;
         class function Card                   : TNeoCard;                      Overload;
         class function LoadingIndicator       : TNeoLoadingIndicator;          Overload;
         class function ClassicScrollBar       : TNeoClassicScrollBar;          Overload;
         class function SideScrollBar          : TNeoSideScrollBar;             Overload;
         class function WavyProgressIndicator  : TNeoWavyProgressIndicator;     Overload;
         class function WavyTracker            : TNeoWavyTracker;               Overload;
         class function TrackBar               : TNeoTrackBar;                  Overload;
         class function PillSelect             : TNeoPillSelect;                Overload;
         class function StepIndicator          : TNeoStepIndicator;             Overload;
         class function SplitButton            : TNeoSplitButton;               Overload;
         class function Svg                    : TNeoSvgWidget;                 Overload;
         class function Wait                   : TNeoWaitWidget;                Overload;
         class function ColorSelect            : TNeoColorSelect;               Overload;
         class function ColorBox               : TNeoColorBox;                  Overload;
         class function ColorSwatchPanel       : TNeoColorSwatchPanel;          Overload;
         class function ColorPickerPanel       : TNeoColorPickerPanel;          Overload;
         class function NaviBar                : TNeoNaviBarBuilder;            Overload;
         class function Edit                   : TNeoEdit;                      Overload;
         class function Map                    : TNeoMapView;                   Overload;
         class function MapCoordenate          : TNeoMapCoordenate;             Overload;
         class function MapMarker              : TNeoMapMarkerWidget;           Overload;
         class function Compass                : TNeoCompass;                   Overload;
         class function Inclinometer           : TNeoInclinometer;              Overload;
         class function AccelerometerMeter     : TNeoAccelerometerMeter;        Overload;
         class function GyroscopeMeter         : TNeoGyroscopeMeter;            Overload;
         class function Camera                 : TNeoCamera;                    Overload;
         class function VideoPlayer            : TNeoVideoPlayer;               Overload;
         class function WebView                : TNeoWebView;                   Overload;
         class function ReportPreview          : TNeoReportPreview;             Overload;
         class function PdfViewer              : TNeoPdfViewer;                 Overload;
         class function AudioPlayer            : TNeoAudioPlayer;               Overload;
         class function AudioWaveform          : TNeoAudioWaveform;             Overload;
         class function VoiceNotePlayer        : TNeoVoiceNotePlayer;           Overload;
         class function Hint                   : TNeoHint;                      Overload;
         class function MediaControl           : TNeoMediaControl;              Overload;
         class function Image                  : TNeoImage;                     Overload;
         class function ImageViewer            : TNeoImageViewer;               Overload;
         class function QRCode                 : TNeoQRCode;                    Overload;
         class function SmartQRCode            : TNeoSmartQRCode;               Overload;
         class function WidgetShow             : TNeoWidgetShow;                Overload;
         class function Rating                 : TNeoRating;                    Overload;
         class function SpinButton             : TNeoSpinButton;                Overload;
         class function WeekStrip              : TNeoWeekStrip;                 Overload;
         class function TimeSlotGrid           : TNeoTimeSlotGrid;              Overload;
         class function KpiCard                : TNeoKpiCard;                   Overload;
         class function ActivityBar            : TNeoActivityBar;               Overload;

         class function Control               (Const aName : String) : TNeoCoreControl;            Overload;
         class function CoreRectangle         (Const aName : String) : TNeoRectangle;              Overload;
         class function CoreCircle            (Const aName : String) : TNeoCircle;                 Overload;
         class function CoreEllipse           (Const aName : String) : TNeoEllipse;                Overload;
         class function CoreArc               (Const aName : String) : TNeoArc;                    Overload;
         class function CorePie               (Const aName : String) : TNeoPie;                    Overload;
         class function CoreLine              (Const aName : String) : TNeoLine;                   Overload;
         class function CorePath              (Const aName : String) : TNeoCorePath;               Overload;
         class function Rectangle             (Const aName : String) : TNeoRectangle;              Overload;
         class function Panel                 (Const aName : String) : TNeoWidget;                 Overload;
         class function ClickPanel            (Const aName : String) : TNeoClickableWidget;        Overload;
         class function Circle                (Const aName : String) : TNeoCircle;                 Overload;
         class function Ellipse               (Const aName : String) : TNeoEllipse;                Overload;
         class function Arc                   (Const aName : String) : TNeoArc;                    Overload;
         class function Pie                   (Const aName : String) : TNeoPie;                    Overload;
         class function Line                  (Const aName : String) : TNeoLine;                   Overload;
         class function HorizontalLine        (Const aName : String) : TNeoHorizontalLine;         Overload;
         class function VerticalLine          (Const aName : String) : TNeoVerticalLine;           Overload;
         class function Path                  (Const aName : String) : TNeoPath;                   Overload;
         class function Icon                  (Const aName : String) : TNeoCoreIcon;               Overload;
         class function BaseText              (Const aName : String) : TNeoCoreText;               Overload;
         class function Text                  (Const aName : String) : TNeoText;                   Overload;
         class function TitleText             (Const aName : String) : TNeoTitleText;              Overload;
         class function IconTitleText         (Const aName : String) : TNeoIconTitleText;          Overload;
         class function IconText              (Const aName : String) : TNeoIconText;               Overload;
         class function Badge                 (Const aName : String) : TNeoBadge;                  Overload;
         class function ComboBox              (Const aName : String) : TNeoComboBox;               Overload;
         class function ButtonBase            (Const aName : String) : TNeoButtonBase;             Overload;
         class function IconButton            (Const aName : String) : TNeoIconButton;             Overload;
         class function TextButton            (Const aName : String) : TNeoTextButton;             Overload;
         class function IconTextButton        (Const aName : String) : TNeoIconTextButton;         Overload;
         class function ButtonGroup           (Const aName : String) : TNeoButtonGroup;            Overload;
         class function ElasticButtonGroup    (Const aName : String) : TNeoElasticButtonGroup;     Overload;
         class function FabMenu               (Const aName : String) : TNeoFabMenu;                Overload;
         class function Morph                 (Const aName : String) : TNeoMorphWidget;            Overload;
         class function CheckBox              (Const aName : String) : TNeoCheckBox;               Overload;
         class function DatePicker            (Const aName : String) : TNeoDatePicker;             Overload;
         class function DateRangePicker       (Const aName : String) : TNeoDateRangePicker;        Overload;
         class function DatePickerDialog      (Const aName : String) : TNeoDatePickerDialog;       Overload;
         class function FloatingToolbar       (Const aName : String) : TNeoFloatingToolbar;        Overload;
         class function NavigationBar         (Const aName : String) : TNeoNavigationBar;          Overload;
         class function NavigationRail        (Const aName : String) : TNeoNavigationRail;         Overload;
         class function NavigationDrawer      (Const aName : String) : TNeoNavigationDrawer;       Overload;
         class function Carousel              (Const aName : String) : TNeoCarousel;               Overload;
         class function DataCard              (Const aName : String) : TNeoDataCard;               Overload;
         class function DataCardList          (Const aName : String) : TNeoDataCardList;           Overload;
         class function DataCardHorizontalList(Const aName : String) : TNeoDataCardHorizontalList; Overload;
         class function DataCardTree          (Const aName : String) : TNeoDataCardTree;           Overload;
         class function DataTable             (Const aName : String) : TNeoDataTable;              Overload;
         class function Card                  (Const aName : String) : TNeoCard;                   Overload;
         class function LoadingIndicator      (Const aName : String) : TNeoLoadingIndicator;       Overload;
         class function ClassicScrollBar      (Const aName : String) : TNeoClassicScrollBar;       Overload;
         class function SideScrollBar         (Const aName : String) : TNeoSideScrollBar;          Overload;
         class function WavyProgressIndicator (Const aName : String) : TNeoWavyProgressIndicator;  Overload;
         class function WavyTracker           (Const aName : String) : TNeoWavyTracker;            Overload;
         class function TrackBar              (Const aName : String) : TNeoTrackBar;               Overload;
         class function PillSelect            (Const aName : String) : TNeoPillSelect;             Overload;
         class function StepIndicator         (Const aName : String) : TNeoStepIndicator;          Overload;
         class function SplitButton           (Const aName : String) : TNeoSplitButton;            Overload;
         class function Svg                   (Const aName : String) : TNeoSvgWidget;              Overload;
         class function Wait                  (Const aName : String) : TNeoWaitWidget;             Overload;
         class function ColorSelect           (Const aName : String) : TNeoColorSelect;            Overload;
         class function ColorBox              (Const aName : String) : TNeoColorBox;               Overload;
         class function ColorSwatchPanel      (Const aName : String) : TNeoColorSwatchPanel;       Overload;
         class function ColorPickerPanel      (Const aName : String) : TNeoColorPickerPanel;       Overload;
         class function NaviBar               (Const aName : String) : TNeoNaviBar;                Overload;
         class function Edit                  (Const aName : String) : TNeoEdit;                   Overload;
         class function Map                   (Const aName : String) : TNeoMapView;                Overload;
         class function MapCoordenate         (Const aName : String) : TNeoMapCoordenate;          Overload;
         class function MapMarker             (Const aName : String) : TNeoMapMarkerWidget;        Overload;
         class function Compass               (Const aName : String) : TNeoCompass;                Overload;
         class function Inclinometer          (Const aName : String) : TNeoInclinometer;           Overload;
         class function AccelerometerMeter    (Const aName : String) : TNeoAccelerometerMeter;     Overload;
         class function GyroscopeMeter        (Const aName : String) : TNeoGyroscopeMeter;         Overload;
         class function Camera                (Const aName : String) : TNeoCamera;                 Overload;
         class function VideoPlayer           (Const aName : String) : TNeoVideoPlayer;            Overload;
         class function WebView               (Const aName : String) : TNeoWebView;                Overload;
         class function ReportPreview         (Const aName : String) : TNeoReportPreview;          Overload;
         class function PdfViewer             (Const aName : String) : TNeoPdfViewer;              Overload;
         class function AudioPlayer           (Const aName : String) : TNeoAudioPlayer;            Overload;
         class function AudioWaveform         (Const aName : String) : TNeoAudioWaveform;          Overload;
         class function VoiceNotePlayer       (Const aName : String) : TNeoVoiceNotePlayer;        Overload;
         class function Hint                  (Const aName : String) : TNeoHint;                   Overload;
         class function MediaControl          (Const aName : String) : TNeoMediaControl;           Overload;
         class function Image                 (Const aName : String) : TNeoImage;                  Overload;
         class function ImageViewer           (Const aName : String) : TNeoImageViewer;            Overload;
         class function QRCode                (Const aName : String) : TNeoQRCode;                 Overload;
         class function SmartQRCode           (Const aName : String) : TNeoSmartQRCode;            Overload;
         class function WidgetShow            (Const aName : String) : TNeoWidgetShow;             Overload;
         class function Rating                (Const aName : String) : TNeoRating;                 Overload;
         class function SpinButton            (Const aName : String) : TNeoSpinButton;             Overload;
         class function WeekStrip             (Const aName : String) : TNeoWeekStrip;              Overload;
         class function TimeSlotGrid          (Const aName : String) : TNeoTimeSlotGrid;           Overload;
         class function KpiCard               (Const aName : String) : TNeoKpiCard;                Overload;
         class function ActivityBar           (Const aName : String) : TNeoActivityBar;            Overload;
      end;

implementation

uses
   System.Classes,
   System.SysUtils,
   FMX.Controls,
   NeoUI.Frame.IDE,
   NeoUI.Widget.IDE,
   NeoUI.AppLink;

Class Function Widget.CreateNew(Const aClassName, aNewName : String) : TNeoWidget;
Var
   LClass : TPersistentClass;
   LComp  : TComponent;
Begin
Result := Nil;
LClass := GetClass(aClassName);
If Not Assigned(LClass) Then
   LClass := GetClass('T' + aClassName);

If Assigned(LClass) And LClass.InheritsFrom(TComponent) Then
   Begin
   LComp := TComponentClass(LClass).Create(Nil);
   If LComp.InheritsFrom(TControl) Then
      TControl(LComp).Name := aNewName;
   If LComp Is TNeoIDEFrame Then
      Begin
      Result := TNeoWidget(TNeoIDEFrame(LComp).FrameBase);
      LComp.Free;
      End
   Else If LComp Is TNeoIDEWidget Then
      Begin
      Result := TNeoIDEWidget(LComp).WidgetBase;
      Result.Name(aNewName);
      LComp.Free;
      End
   Else If LComp Is TNeoIDEDataCard Then
      Begin
      TNeoIDEDataCard(LComp).ConfigureRuntime;
      Result := TNeoIDEDataCard(LComp).CardBase;
      Result.Name(aNewName);
      LComp.Free;
      End;
   End
Else
   Raise Exception.CreateFmt('Widget.CreateNew: Classe %s não encontrada. Verifique se o RegisterClass foi chamado.', [aClassName]);
End;

Class Function Widget.FindControl<T>(Const AName: String) : T;
Var
   LCtrl       : TNeoCoreControl;
   LRender     : TNeoCoreRender;
   LForm       : TNeoCustomForm;
   LNames      : TArray<String>;
   LParentName : String;
   I           : Integer;
Begin
   Result := Nil;

   If AName.Contains('.') Then
      LNames := AName.Split(['.'])
   Else
      LNames := [AName];

   LParentName := LNames[0];

   { 1. Busca no registro de nomes do render do form ativo (AppScene) }
   If (TNeoCoreControl.AppScene <> Nil) And (TNeoCoreControl.AppScene.GetObject Is TNeoCustomForm) Then
      Begin
      LForm   := TNeoCustomForm(TNeoCoreControl.AppScene.GetObject);
      LRender := LForm.CoreRender;
      If (LRender <> Nil) Then
         Begin
         System.TMonitor.Enter(LRender.NamedControls);
         Try
            If LRender.NamedControls.TryGetValue(LParentName, LCtrl) Then
               Begin
               { 2. Navega na hierarquia de filhos para notacao de ponto }
               For I := 1 To High(LNames) Do
                  Begin
                  LCtrl := LCtrl.FindByName(LNames[I]);
                  If LCtrl = Nil Then Break;
                  End;

               If (LCtrl <> Nil) And (LCtrl Is T) Then
                  Result := T(LCtrl);
               End;
         Finally
            System.TMonitor.Exit(LRender.NamedControls);
            End;
         End;
      End;

   { 3. Se não achou, cria um novo }
   If Result = Nil Then
      Begin
      Result := T.Create;
      Result.Name(LNames[High(LNames)]);
      End;
End;

class function Widget.Control                : TNeoCoreControl;               begin Result := TNeoCoreControl.Create; end;
class function Widget.CoreRectangle          : TNeoRectangle;                 begin Result := TNeoRectangle.Create; end;
class function Widget.CoreCircle             : TNeoCircle;                    begin Result := TNeoCircle.Create; end;
class function Widget.CoreEllipse            : TNeoEllipse;                   begin Result := TNeoEllipse.Create; end;
class function Widget.CoreArc                : TNeoArc;                       begin Result := TNeoArc.Create; end;
class function Widget.CorePie                : TNeoPie;                       begin Result := TNeoPie.Create; end;
class function Widget.CoreLine               : TNeoLine;                      begin Result := TNeoLine.Create; end;
class function Widget.CorePath               : TNeoCorePath;                  begin Result := TNeoCorePath.Create; end;
class function Widget.Rectangle              : TNeoRectangle;                 begin Result := TNeoRectangle.Create; end;
class function Widget.Panel                  : TNeoWidget;                    begin Result := TNeoWidget.Create; end;
class function Widget.ClickPanel             : TNeoClickableWidget;           begin Result := TNeoClickableWidget.Create; end;
class function Widget.Circle                 : TNeoCircle;                    begin Result := TNeoCircle.Create; end;
class function Widget.Ellipse                : TNeoEllipse;                   begin Result := TNeoEllipse.Create; end;
class function Widget.Arc                    : TNeoArc;                       begin Result := TNeoArc.Create; end;
class function Widget.Pie                    : TNeoPie;                       begin Result := TNeoPie.Create; end;
class function Widget.Line                   : TNeoLine;                      begin Result := TNeoLine.Create; end;
class function Widget.HorizontalLine         : TNeoHorizontalLine;            begin Result := TNeoHorizontalLine.Create; end;
class function Widget.VerticalLine           : TNeoVerticalLine;              begin Result := TNeoVerticalLine.Create; end;
class function Widget.Path                   : TNeoPath;                      begin Result := TNeoPath.Create; end;
class function Widget.Icon                   : TNeoCoreIcon;                  begin Result := TNeoCoreIcon.Create; end;
class function Widget.BaseText               : TNeoCoreText;                  begin Result := TNeoCoreText.Create; end;
class function Widget.Text                   : TNeoText;                      begin Result := TNeoText.Create; end;
class function Widget.TitleText              : TNeoTitleText;                 begin Result := TNeoTitleText.Create; end;
class function Widget.IconTitleText          : TNeoIconTitleText;             begin Result := TNeoIconTitleText.Create; end;
class function Widget.IconText               : TNeoIconText;                  begin Result := TNeoIconText.Create; end;
class function Widget.Badge                  : TNeoBadge;                     begin Result := TNeoBadge.Create; end;
class function Widget.ComboBox               : TNeoComboBox;                  begin Result := TNeoComboBox.Create; end;
class function Widget.ButtonBase             : TNeoButtonBase;                begin Result := TNeoButtonBase.Create; end;
class function Widget.IconButton             : TNeoIconButton;                begin Result := TNeoIconButton.Create; end;
class function Widget.TextButton             : TNeoTextButton;                begin Result := TNeoTextButton.Create; end;
class function Widget.IconTextButton         : TNeoIconTextButton;            begin Result := TNeoIconTextButton.Create; end;
class function Widget.ButtonGroup            : TNeoButtonGroupBuilder;        begin Result := TNeoButtonGroupBuilder.Create(TNeoButtonGroup.Create); end;
class function Widget.ElasticButtonGroup     : TNeoElasticButtonGroupBuilder; begin Result := TNeoElasticButtonGroupBuilder.Create(TNeoElasticButtonGroup.Create); end;
class function Widget.FabMenu                : TNeoFabMenuBuilder;            begin Result := TNeoFabMenuBuilder.Create; end;
class function Widget.Morph                  : TNeoMorphBuilder;              begin Result := TNeoMorphWidget.Create.Morph; end;
class function Widget.CheckBox               : TNeoCheckBox;                  begin Result := TNeoCheckBox.Create; end;
class function Widget.DatePicker             : TNeoDatePicker;                begin Result := TNeoDatePicker.Create; end;
class function Widget.DateRangePicker        : TNeoDateRangePicker;           begin Result := TNeoDateRangePicker.Create; end;
class function Widget.DatePickerDialog       : TNeoDatePickerDialog;          begin Result := TNeoDatePickerDialog.Create; end;
class function Widget.FloatingToolbar        : TNeoFloatingToolbarBuilder;    begin Result := TNeoFloatingToolbar.Create.BeginToolbar; end;
class function Widget.NavigationBar          : TNeoNavigationBarBuilder;      begin Result := TNeoNavigationBar.Create.BeginConfig; end;
class function Widget.NavigationRail         : TNeoNavigationRailBuilder;     begin Result := TNeoNavigationRail.Create.BeginConfig; end;
class function Widget.NavigationDrawer       : TNeoNavigationDrawerBuilder;   begin Result := TNeoNavigationDrawer.Create.BeginConfig; end;
class function Widget.Carousel               : TNeoCarousel;                  begin Result := TNeoCarousel.Create; end;
class function Widget.DataCard               : TNeoDataCard;                  begin Result := TNeoDataCard.Create; end;
class function Widget.DataCardList           : TNeoDataCardList;              begin Result := TNeoDataCardList.Create; end;
class function Widget.DataCardHorizontalList : TNeoDataCardHorizontalList;    begin Result := TNeoDataCardHorizontalList.Create; end;
class function Widget.DataCardTree           : TNeoDataCardTree;              begin Result := TNeoDataCardTree.Create; end;
class function Widget.DataTable              : TNeoDataTable;                 begin Result := TNeoDataTable.Create; end;
class function Widget.Card                   : TNeoCard;                      begin Result := TNeoCard.Create; end;
class function Widget.LoadingIndicator       : TNeoLoadingIndicator;          begin Result := TNeoLoadingIndicator.Create; end;
class function Widget.ClassicScrollBar       : TNeoClassicScrollBar;          begin Result := TNeoClassicScrollBar.Create; end;
class function Widget.SideScrollBar          : TNeoSideScrollBar;             begin Result := TNeoSideScrollBar.Create; end;
class function Widget.WavyProgressIndicator  : TNeoWavyProgressIndicator;     begin Result := TNeoWavyProgressIndicator.Create; end;
class function Widget.WavyTracker            : TNeoWavyTracker;               begin Result := TNeoWavyTracker.Create; end;
class function Widget.TrackBar               : TNeoTrackBar;                  begin Result := TNeoTrackBar.Create; end;
class function Widget.PillSelect             : TNeoPillSelect;                begin Result := TNeoPillSelect.Create; end;
class function Widget.StepIndicator          : TNeoStepIndicator;             begin Result := TNeoStepIndicator.Create; end;
class function Widget.SplitButton            : TNeoSplitButton;               begin Result := TNeoSplitButton.Create; end;
class function Widget.Svg                    : TNeoSvgWidget;                 begin Result := TNeoSvgWidget.Create; end;
class function Widget.Wait                   : TNeoWaitWidget;                begin Result := TNeoWaitWidget.Create; end;
class function Widget.ColorSelect            : TNeoColorSelect;               begin Result := TNeoColorSelect.Create; end;
class function Widget.ColorBox               : TNeoColorBox;                  begin Result := TNeoColorBox.Create; end;
class function Widget.ColorSwatchPanel       : TNeoColorSwatchPanel;          begin Result := TNeoColorSwatchPanel.Create; end;
class function Widget.ColorPickerPanel       : TNeoColorPickerPanel;          begin Result := TNeoColorPickerPanel.Create; end;
class function Widget.NaviBar                : TNeoNaviBarBuilder;            begin Result := TNeoNaviBar.Create.BeginConfig; end;
class function Widget.Edit                   : TNeoEdit;                      begin Result := TNeoEdit.Create; end;
class function Widget.Map                    : TNeoMapView;                   begin Result := TNeoMapView.Create; end;
class function Widget.MapCoordenate          : TNeoMapCoordenate;             begin Result := TNeoMapCoordenate.Create; end;
class function Widget.MapMarker              : TNeoMapMarkerWidget;           begin Result := TNeoMapMarkerWidget.Create; end;
class function Widget.Compass                : TNeoCompass;                   begin Result := TNeoCompass.Create; end;
class function Widget.Inclinometer           : TNeoInclinometer;              begin Result := TNeoInclinometer.Create; end;
class function Widget.AccelerometerMeter     : TNeoAccelerometerMeter;        begin Result := TNeoAccelerometerMeter.Create; end;
class function Widget.GyroscopeMeter         : TNeoGyroscopeMeter;            begin Result := TNeoGyroscopeMeter.Create; end;
class function Widget.Camera                 : TNeoCamera;                    begin Result := TNeoCamera.Create; end;
class function Widget.VideoPlayer            : TNeoVideoPlayer;               begin Result := TNeoVideoPlayer.Create; end;
class function Widget.WebView                : TNeoWebView;                   begin Result := TNeoWebView.Create; end;
class function Widget.ReportPreview          : TNeoReportPreview;             begin Result := TNeoReportPreview.Create; end;
class function Widget.PdfViewer              : TNeoPdfViewer;                 begin Result := TNeoPdfViewer.Create; end;
class function Widget.AudioPlayer            : TNeoAudioPlayer;               begin Result := TNeoAudioPlayer.Create; end;
class function Widget.AudioWaveform          : TNeoAudioWaveform;             begin Result := TNeoAudioWaveform.Create; end;
class function Widget.VoiceNotePlayer        : TNeoVoiceNotePlayer;           begin Result := TNeoVoiceNotePlayer.Create; end;
class function Widget.Hint                   : TNeoHint;                      begin Result := TNeoHint.Create; end;
class function Widget.MediaControl           : TNeoMediaControl;              begin Result := TNeoMediaControl.Create; end;
class function Widget.Image                  : TNeoImage;                     begin Result := TNeoImage.Create; end;
class function Widget.ImageViewer            : TNeoImageViewer;               begin Result := TNeoImageViewer.Create; end;
class function Widget.QRCode                 : TNeoQRCode;                    begin Result := TNeoQRCode.Create; end;
class function Widget.SmartQRCode            : TNeoSmartQRCode;               begin Result := TNeoSmartQRCode.Create; end;
class function Widget.WidgetShow             : TNeoWidgetShow;                begin Result := TNeoWidgetShow.Create; end;
class function Widget.Rating                 : TNeoRating;                    begin Result := TNeoRating.Create; end;
class function Widget.SpinButton             : TNeoSpinButton;                begin Result := TNeoSpinButton.Create; end;
class function Widget.WeekStrip              : TNeoWeekStrip;                 begin Result := TNeoWeekStrip.Create; end;
class function Widget.TimeSlotGrid           : TNeoTimeSlotGrid;              begin Result := TNeoTimeSlotGrid.Create; end;
class function Widget.KpiCard                : TNeoKpiCard;                   begin Result := TNeoKpiCard.Create; end;
class function Widget.ActivityBar            : TNeoActivityBar;               begin Result := TNeoActivityBar.Create; end;

class function Widget.Control                (const aName : String) : TNeoCoreControl;            begin Result := FindControl<TNeoCoreControl>(aName); end;
class function Widget.CoreRectangle          (const aName : String) : TNeoRectangle;              begin Result := FindControl<TNeoRectangle>(aName); end;
class function Widget.CoreCircle             (const aName : String) : TNeoCircle;                 begin Result := FindControl<TNeoCircle>(aName); end;
class function Widget.CoreEllipse            (const aName : String) : TNeoEllipse;                begin Result := FindControl<TNeoEllipse>(aName); end;
class function Widget.CoreArc                (const aName : String) : TNeoArc;                    begin Result := FindControl<TNeoArc>(aName); end;
class function Widget.CorePie                (const aName : String) : TNeoPie;                    begin Result := FindControl<TNeoPie>(aName); end;
class function Widget.CoreLine               (const aName : String) : TNeoLine;                   begin Result := FindControl<TNeoLine>(aName); end;
class function Widget.CorePath               (const aName : String) : TNeoCorePath;               begin Result := FindControl<TNeoCorePath>(aName); end;
class function Widget.Rectangle              (const aName : String) : TNeoRectangle;              begin Result := FindControl<TNeoRectangle>(aName); end;
class function Widget.Panel                  (const aName : String) : TNeoWidget;                 begin Result := FindControl<TNeoWidget>(aName); end;
class function Widget.ClickPanel             (const aName : String) : TNeoClickableWidget;        begin Result := FindControl<TNeoClickableWidget>(aName); end;
class function Widget.Circle                 (const aName : String) : TNeoCircle;                 begin Result := FindControl<TNeoCircle>(aName); end;
class function Widget.Ellipse                (const aName : String) : TNeoEllipse;                begin Result := FindControl<TNeoEllipse>(aName); end;
class function Widget.Arc                    (const aName : String) : TNeoArc;                    begin Result := FindControl<TNeoArc>(aName); end;
class function Widget.Pie                    (const aName : String) : TNeoPie;                    begin Result := FindControl<TNeoPie>(aName); end;
class function Widget.Line                   (const aName : String) : TNeoLine;                   begin Result := FindControl<TNeoLine>(aName); end;
class function Widget.HorizontalLine         (const aName : String) : TNeoHorizontalLine;         begin Result := FindControl<TNeoHorizontalLine>(aName); end;
class function Widget.VerticalLine           (const aName : String) : TNeoVerticalLine;           begin Result := FindControl<TNeoVerticalLine>(aName); end;
class function Widget.Path                   (const aName : String) : TNeoPath;                   begin Result := FindControl<TNeoPath>(aName); end;
class function Widget.Icon                   (const aName : String) : TNeoCoreIcon;               begin Result := FindControl<TNeoCoreIcon>(aName); end;
class function Widget.BaseText               (const aName : String) : TNeoCoreText;               begin Result := FindControl<TNeoCoreText>(aName); end;
class function Widget.Text                   (const aName : String) : TNeoText;                   begin Result := FindControl<TNeoText>(aName); end;
class function Widget.TitleText              (const aName : String) : TNeoTitleText;              begin Result := FindControl<TNeoTitleText>(aName); end;
class function Widget.IconTitleText          (const aName : String) : TNeoIconTitleText;          begin Result := FindControl<TNeoIconTitleText>(aName); end;
class function Widget.IconText               (const aName : String) : TNeoIconText;               begin Result := FindControl<TNeoIconText>(aName); end;
class function Widget.Badge                  (const aName : String) : TNeoBadge;                  begin Result := FindControl<TNeoBadge>(aName); end;
class function Widget.ComboBox               (const aName : String) : TNeoComboBox;               begin Result := FindControl<TNeoComboBox>(aName); end;
class function Widget.ButtonBase             (const aName : String) : TNeoButtonBase;             begin Result := FindControl<TNeoButtonBase>(aName); end;
class function Widget.IconButton             (const aName : String) : TNeoIconButton;             begin Result := FindControl<TNeoIconButton>(aName); end;
class function Widget.TextButton             (const aName : String) : TNeoTextButton;             begin Result := FindControl<TNeoTextButton>(aName); end;
class function Widget.IconTextButton         (const aName : String) : TNeoIconTextButton;         begin Result := FindControl<TNeoIconTextButton>(aName); end;
class function Widget.ButtonGroup            (const aName : String) : TNeoButtonGroup;            begin Result := FindControl<TNeoButtonGroup>(aName); end;
class function Widget.ElasticButtonGroup     (const aName : String) : TNeoElasticButtonGroup;     begin Result := FindControl<TNeoElasticButtonGroup>(aName); end;
class function Widget.FabMenu                (const aName : String) : TNeoFabMenu;                begin Result := FindControl<TNeoFabMenu>(aName); end;
class function Widget.Morph                  (const aName : String) : TNeoMorphWidget;            begin Result := FindControl<TNeoMorphWidget>(aName); end;
class function Widget.CheckBox               (const aName : String) : TNeoCheckBox;               begin Result := FindControl<TNeoCheckBox>(aName); end;
class function Widget.DatePicker             (const aName : String) : TNeoDatePicker;             begin Result := FindControl<TNeoDatePicker>(aName); end;
class function Widget.DateRangePicker        (const aName : String) : TNeoDateRangePicker;        begin Result := FindControl<TNeoDateRangePicker>(aName); end;
class function Widget.DatePickerDialog       (const aName : String) : TNeoDatePickerDialog;       begin Result := FindControl<TNeoDatePickerDialog>(aName); end;
class function Widget.FloatingToolbar        (const aName : String) : TNeoFloatingToolbar;        begin Result := FindControl<TNeoFloatingToolbar>(aName); end;
class function Widget.NavigationBar          (const aName : String) : TNeoNavigationBar;          begin Result := FindControl<TNeoNavigationBar>(aName); end;
class function Widget.NavigationRail         (const aName : String) : TNeoNavigationRail;         begin Result := FindControl<TNeoNavigationRail>(aName); end;
class function Widget.NavigationDrawer       (const aName : String) : TNeoNavigationDrawer;       begin Result := FindControl<TNeoNavigationDrawer>(aName); end;
class function Widget.Carousel               (const aName : String) : TNeoCarousel;               begin Result := FindControl<TNeoCarousel>(aName); end;
class function Widget.DataCard               (const aName : String) : TNeoDataCard;               begin Result := FindControl<TNeoDataCard>(aName); end;
class function Widget.DataCardList           (const aName : String) : TNeoDataCardList;           begin Result := FindControl<TNeoDataCardList>(aName); end;
class function Widget.DataCardHorizontalList (const aName : String) : TNeoDataCardHorizontalList; begin Result := FindControl<TNeoDataCardHorizontalList>(aName); end;
class function Widget.DataCardTree           (const aName : String) : TNeoDataCardTree;           begin Result := FindControl<TNeoDataCardTree>(aName); end;
class function Widget.DataTable              (const aName : String) : TNeoDataTable;              begin Result := FindControl<TNeoDataTable>(aName); end;
class function Widget.Card                   (const aName : String) : TNeoCard;                   begin Result := FindControl<TNeoCard>(aName); end;
class function Widget.LoadingIndicator       (const aName : String) : TNeoLoadingIndicator;       begin Result := FindControl<TNeoLoadingIndicator>(aName); end;
class function Widget.ClassicScrollBar       (const aName : String) : TNeoClassicScrollBar;       begin Result := FindControl<TNeoClassicScrollBar>(aName); end;
class function Widget.SideScrollBar          (const aName : String) : TNeoSideScrollBar;          begin Result := FindControl<TNeoSideScrollBar>(aName); end;
class function Widget.WavyProgressIndicator  (const aName : String) : TNeoWavyProgressIndicator;  begin Result := FindControl<TNeoWavyProgressIndicator>(aName); end;
class function Widget.WavyTracker            (const aName : String) : TNeoWavyTracker;            begin Result := FindControl<TNeoWavyTracker>(aName); end;
class function Widget.TrackBar               (const aName : String) : TNeoTrackBar;               begin Result := FindControl<TNeoTrackBar>(aName); end;
class function Widget.PillSelect             (const aName : String) : TNeoPillSelect;             begin Result := FindControl<TNeoPillSelect>(aName); end;
class function Widget.StepIndicator          (const aName : String) : TNeoStepIndicator;          begin Result := FindControl<TNeoStepIndicator>(aName); end;
class function Widget.SplitButton            (const aName : String) : TNeoSplitButton;            begin Result := FindControl<TNeoSplitButton>(aName); end;
class function Widget.Svg                    (const aName : String) : TNeoSvgWidget;              begin Result := FindControl<TNeoSvgWidget>(aName); end;
class function Widget.Wait                   (const aName : String) : TNeoWaitWidget;             begin Result := FindControl<TNeoWaitWidget>(aName); end;
class function Widget.ColorSelect            (const aName : String) : TNeoColorSelect;            begin Result := FindControl<TNeoColorSelect>(aName); end;
class function Widget.ColorBox               (const aName : String) : TNeoColorBox;               begin Result := FindControl<TNeoColorBox>(aName); end;
class function Widget.ColorSwatchPanel       (const aName : String) : TNeoColorSwatchPanel;       begin Result := FindControl<TNeoColorSwatchPanel>(aName); end;
class function Widget.ColorPickerPanel       (const aName : String) : TNeoColorPickerPanel;       begin Result := FindControl<TNeoColorPickerPanel>(aName); end;
class function Widget.NaviBar                (const aName : String) : TNeoNaviBar;                begin Result := FindControl<TNeoNaviBar>(aName); end;
class function Widget.Edit                   (const aName : String) : TNeoEdit;                   begin Result := FindControl<TNeoEdit>(aName); end;
class function Widget.Map                    (const aName : String) : TNeoMapView;                begin Result := FindControl<TNeoMapView>(aName); end;
class function Widget.MapCoordenate          (const aName : String) : TNeoMapCoordenate;          begin Result := FindControl<TNeoMapCoordenate>(aName); end;
class function Widget.MapMarker              (const aName : String) : TNeoMapMarkerWidget;        begin Result := FindControl<TNeoMapMarkerWidget>(aName); end;
class function Widget.Compass                (const aName : String) : TNeoCompass;                begin Result := FindControl<TNeoCompass>(aName); end;
class function Widget.Inclinometer           (const aName : String) : TNeoInclinometer;           begin Result := FindControl<TNeoInclinometer>(aName); end;
class function Widget.AccelerometerMeter     (const aName : String) : TNeoAccelerometerMeter;     begin Result := FindControl<TNeoAccelerometerMeter>(aName); end;
class function Widget.GyroscopeMeter         (const aName : String) : TNeoGyroscopeMeter;         begin Result := FindControl<TNeoGyroscopeMeter>(aName); end;
class function Widget.Camera                 (const aName : String) : TNeoCamera;                 begin Result := FindControl<TNeoCamera>(aName); end;
class function Widget.VideoPlayer            (const aName : String) : TNeoVideoPlayer;            begin Result := FindControl<TNeoVideoPlayer>(aName); end;
class function Widget.WebView                (const aName : String) : TNeoWebView;                begin Result := FindControl<TNeoWebView>(aName); end;
class function Widget.ReportPreview          (const aName : String) : TNeoReportPreview;          begin Result := FindControl<TNeoReportPreview>(aName); end;
class function Widget.PdfViewer              (const aName : String) : TNeoPdfViewer;              begin Result := FindControl<TNeoPdfViewer>(aName); end;
class function Widget.AudioPlayer            (const aName : String) : TNeoAudioPlayer;            begin Result := FindControl<TNeoAudioPlayer>(aName); end;
class function Widget.AudioWaveform          (const aName : String) : TNeoAudioWaveform;          begin Result := FindControl<TNeoAudioWaveform>(aName); end;
class function Widget.VoiceNotePlayer        (const aName : String) : TNeoVoiceNotePlayer;        begin Result := FindControl<TNeoVoiceNotePlayer>(aName); end;
class function Widget.Hint                   (const aName : String) : TNeoHint;                   begin Result := FindControl<TNeoHint>(aName); end;
class function Widget.MediaControl           (const aName : String) : TNeoMediaControl;           begin Result := FindControl<TNeoMediaControl>(aName); end;
class function Widget.Image                  (const aName : String) : TNeoImage;                  begin Result := FindControl<TNeoImage>(aName); end;
class function Widget.ImageViewer            (const aName : String) : TNeoImageViewer;            begin Result := FindControl<TNeoImageViewer>(aName); end;
class function Widget.QRCode                 (const aName : String) : TNeoQRCode;                 begin Result := FindControl<TNeoQRCode>(aName); end;
class function Widget.SmartQRCode            (const aName : String) : TNeoSmartQRCode;            begin Result := FindControl<TNeoSmartQRCode>(aName); end;
class function Widget.WidgetShow             (const aName : String) : TNeoWidgetShow;             begin Result := FindControl<TNeoWidgetShow>(aName); end;
class function Widget.Rating                 (const aName : String) : TNeoRating;                 begin Result := FindControl<TNeoRating>(aName); end;
class function Widget.SpinButton             (const aName : String) : TNeoSpinButton;             begin Result := FindControl<TNeoSpinButton>(aName); end;
class function Widget.WeekStrip              (const aName : String) : TNeoWeekStrip;              begin Result := FindControl<TNeoWeekStrip>(aName); end;
class function Widget.TimeSlotGrid           (const aName : String) : TNeoTimeSlotGrid;           begin Result := FindControl<TNeoTimeSlotGrid>(aName); end;
class function Widget.KpiCard                (const aName : String) : TNeoKpiCard;                begin Result := FindControl<TNeoKpiCard>(aName); end;
class function Widget.ActivityBar            (const aName : String) : TNeoActivityBar;            begin Result := FindControl<TNeoActivityBar>(aName); end;

{ Widget.Layout }

class function Widget.TNeoWidgetLayoutFactory.Scroll           : TNeoScroll;                 begin Result := TNeoScroll.Create; end;
class function Widget.TNeoWidgetLayoutFactory.Simple           : TNeoLayout;                 begin Result := TNeoLayout.Create; end;
class function Widget.TNeoWidgetLayoutFactory.Elastic          : TNeoElasticLayout;          begin Result := TNeoElasticLayout.Create; end;
class function Widget.TNeoWidgetLayoutFactory.FlexFlow         : TNeoFlexFlowLayout;         begin Result := TNeoFlexFlowLayout.Create; end;
class function Widget.TNeoWidgetLayoutFactory.UniformGrid      : TNeoUniformGridLayout;      begin Result := TNeoUniformGridLayout.Create; end;
class function Widget.TNeoWidgetLayoutFactory.Masonry          : TNeoMasonryLayout;          begin Result := TNeoMasonryLayout.Create; end;
class function Widget.TNeoWidgetLayoutFactory.AdaptiveSpanning : TNeoAdaptiveSpanningLayout; begin Result := TNeoAdaptiveSpanningLayout.Create; end;
class function Widget.TNeoWidgetLayoutFactory.Staggered        : TNeoStaggeredLayout;        begin Result := TNeoStaggeredLayout.Create; end;
class function Widget.TNeoWidgetLayoutFactory.Stack            : TNeoStackLayout;            begin Result := TNeoStackLayout.Create; end;
class function Widget.TNeoWidgetLayoutFactory.Aspect           : TNeoAspectLayout;           begin Result := TNeoAspectLayout.Create; end;

class function Widget.TNeoWidgetLayoutFactory.Scroll           (Const aN: String) : TNeoScroll;                 begin Result := Widget.FindControl<TNeoScroll>(aN); end;
class function Widget.TNeoWidgetLayoutFactory.Simple           (Const aN: String) : TNeoLayout;                 begin Result := Widget.FindControl<TNeoLayout>(aN); end;
class function Widget.TNeoWidgetLayoutFactory.Elastic          (Const aN: String) : TNeoElasticLayout;          begin Result := Widget.FindControl<TNeoElasticLayout>(aN); end;
class function Widget.TNeoWidgetLayoutFactory.FlexFlow         (Const aN: String) : TNeoFlexFlowLayout;         begin Result := Widget.FindControl<TNeoFlexFlowLayout>(aN); end;
class function Widget.TNeoWidgetLayoutFactory.UniformGrid      (Const aN: String) : TNeoUniformGridLayout;      begin Result := Widget.FindControl<TNeoUniformGridLayout>(aN); end;
class function Widget.TNeoWidgetLayoutFactory.Masonry          (Const aN: String) : TNeoMasonryLayout;          begin Result := Widget.FindControl<TNeoMasonryLayout>(aN); end;
class function Widget.TNeoWidgetLayoutFactory.AdaptiveSpanning (Const aN: String) : TNeoAdaptiveSpanningLayout; begin Result := Widget.FindControl<TNeoAdaptiveSpanningLayout>(aN); end;
class function Widget.TNeoWidgetLayoutFactory.Staggered        (Const aN: String) : TNeoStaggeredLayout;        begin Result := Widget.FindControl<TNeoStaggeredLayout>(aN); end;
class function Widget.TNeoWidgetLayoutFactory.Stack            (Const aN: String) : TNeoStackLayout;            begin Result := Widget.FindControl<TNeoStackLayout>(aN); end;
class function Widget.TNeoWidgetLayoutFactory.Aspect           (Const aN: String) : TNeoAspectLayout;           begin Result := Widget.FindControl<TNeoAspectLayout>(aN); end;

{ Widget.App }

function Widget.TNeoWidgetAppFactory.Open(const aUrl: String): Boolean;
begin
Result := TNeoAppLink.Open(aUrl);
end;

function Widget.TNeoWidgetAppFactory.MapsRoute(const aLatitude, aLongitude: Double): Boolean;
begin
Result := TNeoAppLink.MapsRoute(aLatitude, aLongitude);
end;

initialization
Widget.Layout := Widget.TNeoWidgetLayoutFactory.Create;
Widget.App    := Widget.TNeoWidgetAppFactory.Create;

finalization
Widget.App.Free;
Widget.Layout.Free;

end.
