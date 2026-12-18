unit NeoUI.Camera;

interface

{$SCOPEDENUMS ON}

uses
   System.SysUtils,
   System.Types,
   System.Classes,
   System.UITypes,
   System.Skia,
   FMX.Skia,
   System.Math,
   {$IF DEFINED(ANDROID) OR DEFINED(IOS)}
   System.Permissions,
   {$ENDIF}
   FMX.Types,
   FMX.Graphics,
   {$IFDEF ANDROID}
   NeoUI.Camera.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.Camera.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.Camera.Fake,
   {$ENDIF}
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CoreImage,
   NeoUI.CoreText,
   NeoUI.CoreIcon,
   NeoUI.Image,
   NeoUI.Objects,
   NeoUI.Text,
   NeoUI.SvgWidget,
   NeoUI.Camera.Provider,
   NeoUI.Camera.Vision,
   NeoUI.TouchManager,
   NeoUI.Interfaces;

Type

   TNeoCamera = class;

   TNeoCameraOverlayKind = (cokWidget, cokImage);

   TNeoCameraOverlaySlot = record
      Name          : String;
      Kind          : TNeoCameraOverlayKind;
      Widget        : TNeoCoreControl;
      HorzAlign     : TTextAlign;
      VertAlign     : TTextAlign;
      Scale         : Single; { só no burn-in: fração do menor lado do frame }
      Opacity       : Single;
      ShowInPreview : Boolean; { False = só burn-in (foto/vídeo), oculto no preview }
      MarginL       : Single; { pixels lógicos do widget/camera no Add }
      MarginT       : Single;
      MarginR       : Single;
      MarginB       : Single;
      SkImage       : ISkImage;
      SrcW          : Single;
      SrcH          : Single;
   end;

   INeoSubtitleBuilder = Interface
      ['{6B8A26A2-8F55-476E-853F-912A5E4F84F1}']
      Function Child    (Const aWidget: TNeoCoreControl): INeoSubtitleBuilder;
      Function Children (Const aWidgets: Array Of TNeoCoreControl): INeoSubtitleBuilder;
      Function Clear    : INeoSubtitleBuilder;
      Function Done     : TNeoCamera;
      Function Update   : TNeoCamera;
   End;

   TNeoCameraFacingPicker<T> = Record
   Private
      FApply : TProc<TNeoCameraFacing>;
      FBack  : T;
      Function Pick(Const aValue : TNeoCameraFacing) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoCameraFacing>; Const aBack : T) : TNeoCameraFacingPicker<T>; Static;
      Function Back     : T;
      Function Front    : T;
      Function External : T;
   End;

   TNeoCameraAspectPicker<T> = Record
   Private
      FApply : TProc<TNeoCameraAspect>;
      FBack  : T;
      Function Pick(Const aValue : TNeoCameraAspect) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoCameraAspect>; Const aBack : T) : TNeoCameraAspectPicker<T>; Static;
      Function Ratio16x9 : T;
      Function Ratio9x16 : T;
      Function Ratio4x3  : T;
      Function Ratio3x4  : T;
   End;

   TNeoFlashModePicker<T> = Record
   Private
      FApply : TProc<TNeoFlashMode>;
      FBack  : T;
      Function Pick(Const aValue : TNeoFlashMode) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoFlashMode>; Const aBack : T) : TNeoFlashModePicker<T>; Static;
      Function Auto     : T;
      Function FlashOn  : T;
      Function FlashOff : T;
   End;

   TNeoPhotoResPicker<T> = Record
   Private
      FApply : TProc<TNeoPhotoResolution>;
      FBack  : T;
      Function Pick(Const aValue : TNeoPhotoResolution) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoPhotoResolution>; Const aBack : T) : TNeoPhotoResPicker<T>; Static;
      Function Low480p   : T;
      Function Medium720p : T;
      Function High1080p : T;
      Function Ultra4K   : T;
      Function Max       : T;
   End;

   TNeoVideoResPicker<T> = Record
   Private
      FApply : TProc<TNeoVideoResolution>;
      FBack  : T;
      Function Pick(Const aValue : TNeoVideoResolution) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoVideoResolution>; Const aBack : T) : TNeoVideoResPicker<T>; Static;
      Function SD480p      : T;
      Function HD720p      : T;
      Function FullHD1080p : T;
      Function UHD4K       : T;
      Function Max         : T;
   End;

   TNeoCameraOverlayBuilder = Class
   Private
      FOwner         : TNeoCamera;
      FName          : String;
      FWidget        : TNeoCoreControl;
      FImage         : ISkImage;
      FMargins       : TRectF;
      FHorzAlign     : TTextAlign;
      FVertAlign     : TTextAlign;
      FScale         : Single;
      FOpacity       : Single;
      FShowInPreview : Boolean;
   Public
      Constructor Create(aOwner : TNeoCamera; Const aName : String);
      Function Widget       (Const aValue : TNeoCoreControl) : TNeoCameraOverlayBuilder;
      Function Image        (Const aValue : ISkImage)        : TNeoCameraOverlayBuilder;
      Function Margins      (Const aRect : TRectF)           : TNeoCameraOverlayBuilder; Overload;
      Function Margins      (Const aL, aT, aR, aB : Single)  : TNeoCameraOverlayBuilder; Overload;
      Function HorzAlign                                     : TNeoTextAlignValuePicker<TNeoCameraOverlayBuilder>;
      Function VertAlign                                     : TNeoTextAlignValuePicker<TNeoCameraOverlayBuilder>;
      Function Scale        (Const aValue : Single)          : TNeoCameraOverlayBuilder;
      Function Opacity      (Const aValue : Single)          : TNeoCameraOverlayBuilder;
      Function ShowInPreview(Const aValue : Boolean = True)  : TNeoCameraOverlayBuilder;
      Function Done                                          : TNeoCamera;
   End;

   INeoDSLCamera = interface
      ['{C0E1002D-5A10-4E21-9B01-00000000002D}']
      function Zoom(const aValue : Single) : TNeoCamera;
      function Torch(const aValue : Boolean = true) : TNeoCamera;
      function ShowFocusIndicator(const aValue : Boolean = True) : TNeoCamera;
      function TapToFocus(const aValue : Boolean = True) : TNeoCamera;
      Function Facing : TNeoCameraFacingPicker<TNeoCamera>;
      Function TargetRotation : TNeoCaptureRotationPicker<TNeoCamera>;
      Function OverlayBurnRotation : TNeoCaptureRotationPicker<TNeoCamera>;
      Function Aspect : TNeoCameraAspectPicker<TNeoCamera>;
      function Aspect16x9 : TNeoCamera;
      function Aspect9x16 : TNeoCamera;
      function Aspect4x3 : TNeoCamera;
      function Aspect3x4 : TNeoCamera;
      Function FlashMode : TNeoFlashModePicker<TNeoCamera>;
      function FocusIndicatorColor(const aValue : TAlphaColor) : TNeoCamera;
      function RecordAudio(const aValue : Boolean = True) : TNeoCamera;
      Function PhotoResolution : TNeoPhotoResPicker<TNeoCamera>;
      Function VideoResolution : TNeoVideoResPicker<TNeoCamera>;
      function FrontCamera : TNeoCamera;
      function BackCamera : TNeoCamera;
      function FlashAuto : TNeoCamera;
      function FlashOn : TNeoCamera;
      function FlashOff : TNeoCamera;
      function PhotoLow : TNeoCamera;
      function PhotoMedium : TNeoCamera;
      function PhotoHigh : TNeoCamera;
      function Photo4K : TNeoCamera;
      function PhotoMax : TNeoCamera;
      function VideoSD : TNeoCamera;
      function VideoHD : TNeoCamera;
      function VideoFullHD : TNeoCamera;
      function Video4K : TNeoCamera;
      function VideoMax : TNeoCamera;
   End;

   TNeoCamera = class(TNeoCoreShape, INeoTouch, INeoDSLCamera)
   private
      FProvider            : TNeoCameraProvider;
      FOnFrame             : TNeoOnCameraFrame;
      FOnFrameProc         : TProc<TNeoCameraFrame>;
      FRecordAudio         : Boolean;
      FOnVideoSaved        : TProc<String, Boolean>;
      FFocusIndicatorColor : TAlphaColor;
      FFocusPoint          : TPointF;
      FFocusPaint          : ISkPaint;
      FExposurePaint       : ISkPaint;
      FHoleRound           : ISkRoundRect;
      FCurrentZoom         : Single;
      FStartZoomDist       : Single;
      FStartZoomRatio      : Single;
      FFocusAnimStep       : Single;
      FNeedUpdatePath      : Boolean;
      FTapToFocus          : Boolean;
      FShowFocusIndicator  : Boolean;
      FPlayShutterSound    : Boolean;
      FFocusAnimID         : Cardinal;
      FMouseDownPos        : TPointF;
      FIsPossibleTap       : Boolean;
      { Controle de Exposição }
      FExposureMode        : Boolean;
      FExposureVal         : Single;
      FExposureRange       : TNeoExposureRange;
      FExposureUIAlpha     : Single;
      FLongPressTimerID    : Cardinal;
      FExposureBaseVal     : Single;
      FPhotoResolution     : TNeoPhotoResolution;
      FVideoResolution     : TNeoVideoResolution;
      FOnFocusResult       : TProc<Boolean>;
      FSubtitlePaint       : ISkPaint;
      FOnError             : TProc<String>;
      FSubtitleElements    : TNeoSubtitleElements;
      FBurnComposed        : ISkImage; { pré-composição full-frame (mantém ref no swap) }
      FSubtitleGroup       : TNeoCoreControl;
      FOverlays            : TArray<TNeoCameraOverlaySlot>;
      FOverlayBurnRotation : TNeoCaptureRotation;
      FAspect              : TNeoCameraAspect;
      { Buraco visual (animável) vs aspect lógico FAspect }
      FHoleRect            : TRectF;
      FHoleAnimID          : Integer;
      FHoleAnimating       : Boolean;
      FHoleAnimProgress    : Single;
      FHoleAnimFromN       : TRectF; { frações do PropWidth/PropHeight }
      FHoleAnimToN         : TRectF;
      FHoleApplyNativeOnFinish : Boolean;
      FScanner             : TNeoCameraScanner;

      {$If Defined(Android) Or Defined(iOS)}
      procedure InternalOnFrame(Sender: TObject; const aFrame: TNeoCameraFrame);
      {$EndIF}
      procedure SetActive          (const aValue  : Boolean);
      procedure SetTorch           (const aValue  : Boolean);
      procedure SetFlashMode       (const aValue  : TNeoFlashMode);
      procedure SetFacing          (const aValue  : TNeoCameraFacing);
      procedure SetTargetRotation  (const aValue  : TNeoCaptureRotation);
      procedure SetZoomRatio       (const aValue  : Single);
      procedure SetRecordAudio     (const aValue  : Boolean);
      procedure SetPhotoResolution (const aValue  : TNeoPhotoResolution);
      procedure SetVideoResolution (const aValue  : TNeoVideoResolution);
      procedure UpdateExposure     (const aDeltaY : Single);
      procedure DrawExposureUI     (const aCanvas : ISkCanvas);
      function  GetFacing      : TNeoCameraFacing;
      function  GetTargetRotation : TNeoCaptureRotation;
      function  GetZoomRatio   : Single;
      function  GetFlashMode   : TNeoFlashMode;
      function  GetTorch       : Boolean;
      function  GetActive      : Boolean;
      procedure AnimateFocus;
      procedure StartExposureMode;
      function  PreviewRectLocal : TRectF;
      function  FitPreviewRectFor(const aAspect : TNeoCameraAspect) : TRectF;
      function  HoleRectLocal : TRectF;
      procedure ApplyNativeAspect(const aValue : TNeoCameraAspect);
      procedure ApplyHoleRect(const aRect : TRectF);
      function  NormalizeHoleRect(const aRect : TRectF) : TRectF;
      function  DenormalizeHoleRect(const aNorm : TRectF) : TRectF;
      procedure RefreshHoleRectFromProgress;
      procedure StartHoleAspectAnimation(const aFrom, aTo : TRectF; const aApplyNativeOnFinish : Boolean);
      procedure CancelHoleAspectAnimation;
      procedure SyncOverlayPreviewHost;
      function  FindOverlayIndex(const aName : String) : Integer;
      procedure SnapshotOverlaySlot(var aSlot : TNeoCameraOverlaySlot);
      procedure LayoutOverlayPreview(const aSlot : TNeoCameraOverlaySlot);
      procedure PushBurnOverlays;
      function  UpsertOverlaySlot(const aSlot : TNeoCameraOverlaySlot) : Integer;
   protected
      function  TouchControl : TNeoTouchControl;
      procedure MouseEvent(aType : TNeoTouchType; aX, aY : Single);
      procedure Resize; override;
      procedure DoAbsoluteChanged; override;
      function  NeedsNativeBackgroundHole : Boolean; override;
      procedure PaintBackground    (const aCanvas : ISkCanvas); override;
      procedure PaintForeground    (const aCanvas : ISkCanvas); override;
      procedure PunchNativeBackgroundHole(const aCanvas : ISkCanvas); override;
      Procedure ApplyAspect(const aValue : TNeoCameraAspect);
      Procedure AddOverlayInternal(const aName : String; const aWidget : TNeoCoreControl;
         const aMargins : TRectF; const aHorzAlign, aVertAlign : TTextAlign;
         const aScale, aOpacity : Single; const aShowInPreview : Boolean);
      Procedure AddOverlayImageInternal(const aName : String; const aImage : ISkImage;
         const aMargins : TRectF; const aHorzAlign, aVertAlign : TTextAlign;
         const aScale, aOpacity : Single; const aShowInPreview : Boolean);
   public
      constructor Create; override;
      destructor  Destroy; override;
      class procedure ToggleFlashlight(const aActive: Boolean);
      procedure StartVideoRecording(const aFilePath : String);
      procedure StopVideoRecording;
      procedure TakePhoto          (const aOnResult : TProc<TBitmap>);
      function  Zoom               (const aValue : Single)                 : TNeoCamera;
      function  Torch              (const aValue : Boolean = true)         : TNeoCamera;
      function  ShowFocusIndicator (const aValue : Boolean = True)         : TNeoCamera;
      function  TapToFocus         (const aValue : Boolean = True)         : TNeoCamera;
      function  PlayShutterSound   (const aValue : Boolean = True)         : TNeoCamera;
      Function  Facing                                                     : TNeoCameraFacingPicker<TNeoCamera>;
      Function  TargetRotation                                             : TNeoCaptureRotationPicker<TNeoCamera>;
      { Rotação do burn-in (foto/vídeo) quando a UI está locked em retrato. }
      Function  OverlayBurnRotation                                        : TNeoCaptureRotationPicker<TNeoCamera>;
      Function  Aspect                                                     : TNeoCameraAspectPicker<TNeoCamera>;
      function  Aspect16x9                                                 : TNeoCamera; { deitado }
      function  Aspect9x16                                                 : TNeoCamera; { 16:9 em pé }
      function  Aspect4x3                                                  : TNeoCamera; { deitado }
      function  Aspect3x4                                                  : TNeoCamera; { 4:3 em pé }
      Function  FlashMode                                                  : TNeoFlashModePicker<TNeoCamera>;
      function  FocusIndicatorColor(const aValue : TAlphaColor)            : TNeoCamera;
      function  OnFrame            (const aValue : TNeoOnCameraFrame)       : TNeoCamera; overload;
      function  OnFrame            (const aValue : TProc<TNeoCameraFrame>)  : TNeoCamera; overload;
      function  Scanner                                                     : TNeoCameraScanner;
      function  RecordAudio        (const aValue : Boolean = True)         : TNeoCamera;
      function  OnVideoSaved       (const aEvent : TProc<String, Boolean>) : TNeoCamera;
      function  OnFocusResult      (const aEvent : TProc<Boolean>)         : TNeoCamera;
      function  OnError            (const aEvent : TProc<String>)          : TNeoCamera;
      Function  PhotoResolution                                            : TNeoPhotoResPicker<TNeoCamera>;
      Function  VideoResolution                                            : TNeoVideoResPicker<TNeoCamera>;
      function  Start                                                      : TNeoCamera;
      function  Stop                                                       : TNeoCamera;
      function  FrontCamera                                                : TNeoCamera;
      function  BackCamera                                                 : TNeoCamera;
      function  FlashAuto                                                  : TNeoCamera;
      function  FlashOn                                                    : TNeoCamera;
      function  FlashOff                                                   : TNeoCamera;
      function  PhotoLow                                                   : TNeoCamera;
      function  PhotoMedium                                                : TNeoCamera;
      function  PhotoHigh                                                  : TNeoCamera;
      function  Photo4K                                                    : TNeoCamera;
      function  PhotoMax                                                   : TNeoCamera;
      function  VideoSD                                                    : TNeoCamera;
      function  VideoHD                                                    : TNeoCamera;
      function  VideoFullHD                                                : TNeoCamera;
      function  Video4K                                                    : TNeoCamera;
      function  VideoMax                                                   : TNeoCamera;
      { Overlays de burn-in (foto/vídeo). Scale = fração do menor lado do frame no blit;
        não altera o tamanho do widget no preview. UpdateOverlay = app já atualizou o conteúdo.
        ShowInPreview=False: gera snapshot/burn-in, mas não desenha no preview da câmera. }
      function  ClearOverlays                                              : TNeoCamera;
      Function  Overlay(const aName : String)                              : TNeoCameraOverlayBuilder;
      function  AddOverlay(const aName : String; const aWidget : TNeoCoreControl;
         const aScale : Single = 1.0; const aOpacity : Single = 1.0;
         const aShowInPreview : Boolean = True) : TNeoCamera;
      function  AddOverlayImage(const aName : String; const aImage : ISkImage;
         const aScale : Single = 1.0; const aOpacity : Single = 1.0;
         const aShowInPreview : Boolean = True) : TNeoCamera;
      function  SetOverlayImage(const aName : String; const aImage : ISkImage) : TNeoCamera;
      function  UpdateOverlay(const aName : String) : TNeoCamera;
      function  UpdateOverlays : TNeoCamera;
      { Legado: monta um overlay único a partir dos children do SubtitleGroup }
      function  Subtitle                                                   : INeoSubtitleBuilder;
      function  IsRecording                                                : Boolean;

      function  BringNativeToFront                                         : TNeoCamera;
      function  SendNativeToBack                                           : TNeoCamera;

      property PropActive          : Boolean            read GetActive;
   end;

   { TNeoSubtitleBuilder }
   TNeoSubtitleBuilder = Class(TInterfacedObject, INeoSubtitleBuilder)
   Private
      FCamera : TNeoCamera;
   Public
      Constructor Create(aCamera : TNeoCamera);
      Destructor  Destroy; Override;
      Function Child   (Const aWidget: TNeoCoreControl): INeoSubtitleBuilder;
      Function Children(Const aWidgets: Array Of TNeoCoreControl): INeoSubtitleBuilder;
      Function Clear   : INeoSubtitleBuilder;
      Function Done    : TNeoCamera;
      Function Update  : TNeoCamera;
   End;

implementation

Uses
   NeoUI.Core,
   {$IF DEFINED(ANDROID)}
   Androidapi.Helpers,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Hardware.Camera2,
   {$ENDIF}
   NeoUI.Ani,
   NeoUI.FrameManager,
   NeoUI.NativeHole,
   NeoUI.ScreenRotation;

{ TNeoCamera }

class procedure TNeoCamera.ToggleFlashlight(const aActive: Boolean);
{$IF DEFINED(ANDROID)}
var
   LObj           : JObject;
   LCameraManager : JCameraManager;
   LCameraIdList  : TJavaObjectArray<JString>;
   LCameraId      : JString;
{$ENDIF}
begin
{$IF DEFINED(ANDROID)}
try
   LObj := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.CAMERA_SERVICE);
   if Assigned(LObj) then
      begin
      LCameraManager := TJCameraManager.Wrap(LObj);
      LCameraIdList  := LCameraManager.getCameraIdList;
      if (LCameraIdList <> nil) and (LCameraIdList.Length > 0) then
         begin
         LCameraId := LCameraIdList.Items[0]; // Normalmente 0 é a câmera traseira
         LCameraManager.setTorchMode(LCameraId, aActive);
         end;
      end;
except
   // Ignora silenciosamente se o dispositivo não tiver lanterna
end;
{$ENDIF}
end;

constructor TNeoCamera.Create;
begin
Inherited Create;
UseTheme(False);
Background.None.Done;
WarpY(False).WarpX(False).ClipChildren(True);

FSubtitleGroup := TNeoCoreControl.Create;
{ Camada NeoUI exatamente sobre o furo do preview (aspect), não o widget inteiro.
  ClipChildren=False: permite preview da legenda rotacionada (CompensationAngle)
  sem cortar nos cantos ao inclinar o aparelho. }
FSubtitleGroup.Align.None.HitTest(False).ClipChildren(False);
AddChild(FSubtitleGroup);

FNeedUpdatePath         := True;
FCurrentZoom            := 1.0;
FTapToFocus             := True;
FShowFocusIndicator     := True;
FPlayShutterSound       := True;
FFocusIndicatorColor    := TAlphaColors.Yellow;
FRecordAudio            := True;
FPhotoResolution        := TNeoPhotoResolution.prHigh_1080p;
FVideoResolution        := TNeoVideoResolution.vrFullHD_1080p;
FOverlayBurnRotation    := TNeoCaptureRotation.crRotation0;
FAspect                 := TNeoCameraAspect.ca16x9;
FHoleRect               := TRectF.Empty;
FHoleAnimID             := 0;
FHoleAnimating          := False;
FHoleAnimProgress       := 1.0;
FHoleAnimFromN          := TRectF.Empty;
FHoleAnimToN            := TRectF.Empty;
FHoleApplyNativeOnFinish := False;
FExposurePaint          := TSkPaint.Create;
FExposurePaint.AntiAlias := True;
FHoleRound              := TSkRoundRect.Create;
FFocusPaint             := TSkPaint.Create;
FFocusPaint.AntiAlias   := True;
FFocusPaint.Style       := TSkPaintStyle.Stroke;
FFocusPaint.StrokeWidth := 1.5;
FSubtitlePaint := TSkPaint.Create;
FSubtitlePaint.AntiAlias := True;
{$IF DEFINED(ANDROID)}
FProvider               := TNeoAndroidCameraProvider.Create;
FProvider.OnFrame       := InternalOnFrame;
FProvider.Setup(Self);
{$ELSEIF DEFINED(IOS)}
FProvider               := TNeoiOSCameraProvider.Create;
FProvider.OnFrame       := InternalOnFrame;
FProvider.Setup(Self);
{$ELSEIF DEFINED(MSWINDOWS)}
{ Fake: preview Skia + foto/vídeo com burn-in (MJPEG AVI) para testar UI no Windows. }
FProvider               := TNeoFakeCameraProvider.Create;
FProvider.Setup(Self);
{$ELSE}
FProvider := Nil;
{$ENDIF}
If Assigned(FProvider) Then
   FProvider.SetAspect(FAspect);
TouchManager.Subscribe(Self);
end;

destructor TNeoCamera.Destroy;
begin
FreeAndNil(FScanner);
CancelHoleAspectAnimation;
ClearOverlays;
If Assigned(FProvider) Then
   Begin
   FProvider.Free;
   End;
TouchManager.Unsubscribe(Self);
Inherited;
end;

procedure TNeoCamera.Resize;
begin
Inherited;
   FNeedUpdatePath := True;
   If Assigned(FProvider) And (PropScene <> Nil) Then
      Begin
      FProvider.UpdateBounds(AbsoluteRect, PropScene.GetSceneScale);
      End;

   if FHoleAnimating then
      RefreshHoleRectFromProgress
   else
      ApplyHoleRect(PreviewRectLocal);

   { Força redesenho dos overlays no novo tamanho (não a cada frame da animação de aspect) }
   if Length(FOverlays) > 0 then
      UpdateOverlays
   else if FSubtitleGroup <> nil then
      Subtitle.Done;
end;

procedure TNeoCamera.DoAbsoluteChanged;
begin
Inherited;
If Assigned(FProvider) And (PropScene <> Nil) Then
   Begin
   FProvider.UpdateBounds(AbsoluteRect, PropScene.GetSceneScale);
   End;
if FHoleAnimating then
   RefreshHoleRectFromProgress
else if (FHoleRect.Width <= 0) or (FHoleRect.Height <= 0) then
   ApplyHoleRect(PreviewRectLocal)
else
   SyncOverlayPreviewHost;
end;

function TNeoCamera.TouchControl : TNeoTouchControl;
begin
Result := TNeoTouchControl.tcZoom;
end;

procedure TNeoCamera.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
var
   LFit : TRectF;
begin
If Assigned(FProvider) And PropActive Then
   Begin
   Case aType Of
      TNeoTouchType.ttDown:
         Begin
         FMouseDownPos := PointF(aX, aY);
         FIsPossibleTap := True;
         TNeoAnimator.CancelAnimation(FLongPressTimerID);
         FLongPressTimerID := TNeoAnimator.Setup
            .Duration(0.3)
            .OnFinish(procedure Begin StartExposureMode; End)
            .Start;
         End;
      TNeoTouchType.ttMove:
         Begin
         If FExposureMode Then
            Begin
            UpdateExposure(FMouseDownPos.Y - aY);
            End
         Else If FIsPossibleTap And (FMouseDownPos.Distance(PointF(aX, aY)) > 5) Then
            Begin
            FIsPossibleTap := False;
            TNeoAnimator.CancelAnimation(FLongPressTimerID);
            End;
         End;
      TNeoTouchType.ttStartZoom:
         Begin
         FIsPossibleTap := False; { Gestos multi-touch invalidam o tap de foco }
         TNeoAnimator.CancelAnimation(FLongPressTimerID);
         FExposureMode := False;
         FStartZoomDist := TouchManager.GetGlobalMousePos.X;
         FStartZoomRatio := FCurrentZoom;
         End;
      TNeoTouchType.ttZoom:
         Begin
         { O zoom é proporcional à variação da distância dos dedos desde o início }
         if FStartZoomDist > 0 then
            begin
            FCurrentZoom := FStartZoomRatio * (TouchManager.GetGlobalMousePos.X / FStartZoomDist);
            { Limites de zoom }
            If FCurrentZoom < 1.0 Then FCurrentZoom := 1.0;
            If FCurrentZoom > 10.0 Then FCurrentZoom := 10.0;
            SetZoomRatio(FCurrentZoom);
            end;
         End;
      TNeoTouchType.ttUp:
         Begin
         TNeoAnimator.CancelAnimation(FLongPressTimerID);
         { Clique disparado no MouseUp apenas se não houve movimento significativo }
         If FIsPossibleTap And (Not FExposureMode) And (FScanner <> Nil) And
            FScanner.HandleTap(PointF(aX, aY), HoleRectLocal) Then
            Begin
            FIsPossibleTap := False;
            Exit;
            End;
         If FTapToFocus And FIsPossibleTap And (Not FExposureMode) Then
            Begin
            LFit := HoleRectLocal;
            If LFit.Contains(PointF(aX, aY)) Then
               Begin
               FProvider.FocusAt(aX - LFit.Left, aY - LFit.Top);
               If FShowFocusIndicator Then
                  Begin
                  FFocusPoint := PointF(aX, aY);
                  AnimateFocus;
                  End;
               End;
            End;
         FIsPossibleTap := False;
         { Inicia fade out da UI de exposição se estiver ativa }
         If FExposureMode Then
            Begin
            TNeoAnimator.Setup
               .StartFrom(1.0)
               .FinishAt(0.0)
               .Duration(0.8)
               .StartDelay(0.5)
               .AnimateFloat(procedure(i:Integer; v:Single)
                  Begin
                  FExposureUIAlpha := v;
                  End)
               .OnFinish(procedure 
                  Begin 
                  FExposureMode := False; 
                  FExposureUIAlpha := 0;
                  End)
               .Start;
            End;
         End;
      End;
   End;
end;

function TNeoCamera.GetActive: Boolean;
begin
Result := False;
If Assigned(FProvider) Then
   Result := FProvider.GetActive;
end;

function TNeoCamera.GetTorch: Boolean;
begin
Result := False;
If Assigned(FProvider) Then
   Result := FProvider.GetTorch;
end;

function TNeoCamera.GetFlashMode: TNeoFlashMode;
begin
Result := TNeoFlashMode.fmAuto;
If Assigned(FProvider) Then
   Result := FProvider.GetFlashMode;
end;

procedure TNeoCamera.SetFacing(const aValue : TNeoCameraFacing);
begin
If Assigned(FProvider) Then
   FProvider.SetFacing(aValue);
end;

function TNeoCamera.GetFacing: TNeoCameraFacing;
begin
Result := TNeoCameraFacing.cfBack;
If Assigned(FProvider) Then
   Result := FProvider.GetFacing;
end;

procedure TNeoCamera.SetTargetRotation(const aValue : TNeoCaptureRotation);
begin
If Assigned(FProvider) Then
   FProvider.SetTargetRotation(aValue);
end;

function TNeoCamera.GetTargetRotation : TNeoCaptureRotation;
begin
Result := TNeoCaptureRotation.crRotation0;
If Assigned(FProvider) Then
   Result := FProvider.GetTargetRotation;
end;

procedure TNeoCamera.SetActive(const aValue : Boolean);
var
   LProvider : TNeoCameraProvider;
begin
LProvider := FProvider;
If aValue Then
   Begin
   {$IF DEFINED(ANDROID)}
   PermissionsService.RequestPermissions(
      ['android.permission.CAMERA', 'android.permission.RECORD_AUDIO'],
      procedure(const aPermissions : TClassicStringDynArray; const aGrantResults : TClassicPermissionStatusDynArray)
      begin
      { Ativa a câmera se a permissão de câmera foi concedida (áudio é opcional) }
         If (Length(aGrantResults) > 0) And (aGrantResults[0] = TPermissionStatus.Granted) Then
         Begin
         If Assigned(LProvider) Then
            LProvider.SetActive(True);
         BringNativeToFront;
         TNeoFrameManager.SyncNativeLayers;
         End;
      end);
   {$ELSE}
   If Assigned(LProvider) Then
      LProvider.SetActive(True);
   BringNativeToFront;
   {$ENDIF}
   End
Else
   Begin
   If Assigned(LProvider) Then
      LProvider.SetActive(False);
   End;
end;

procedure TNeoCamera.TakePhoto(const aOnResult : TProc<TBitmap>);
begin
If Assigned(FProvider) Then
   Begin
   If FPlayShutterSound Then
      FProvider.PlayShutterSound;
   FProvider.TakePhoto(aOnResult);
   End;
end;

procedure TNeoCamera.SetTorch(const aValue : Boolean);
begin
If Assigned(FProvider) Then
   FProvider.SetTorch(aValue);
end;

procedure TNeoCamera.SetFlashMode(const aValue : TNeoFlashMode);
begin
If Assigned(FProvider) Then
   FProvider.SetFlashMode(aValue);
end;

procedure TNeoCamera.SetZoomRatio(const aValue : Single);
begin
FCurrentZoom := Max(1.0, aValue);
If Assigned(FProvider) Then
   FProvider.SetZoomRatio(FCurrentZoom);
end;

procedure TNeoCamera.SetPhotoResolution(const aValue: TNeoPhotoResolution);
begin
FPhotoResolution := aValue;
if Assigned(FProvider) then
   FProvider.SetPhotoResolution(aValue);
end;

procedure TNeoCamera.SetVideoResolution(const aValue: TNeoVideoResolution);
begin
FVideoResolution := aValue;
if Assigned(FProvider) then
   FProvider.SetVideoResolution(aValue);
end;

function TNeoCamera.GetZoomRatio : Single;
begin
Result := 1.0;
If Assigned(FProvider) Then
   Result := FProvider.GetZoomRatio;
end;

function TNeoCamera.Zoom(const aValue : Single) : TNeoCamera;
begin
SetZoomRatio(aValue);
Result := Self;
end;

function TNeoCamera.Start: TNeoCamera;
begin
SetActive(True);
Result := Self;
end;

function TNeoCamera.Stop: TNeoCamera;
begin
SetActive(False);
Result := Self;
end;

{ TNeoCameraFacingPicker<T> }

Class Function TNeoCameraFacingPicker<T>.Create(Const aApply : TProc<TNeoCameraFacing>; Const aBack : T) : TNeoCameraFacingPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoCameraFacingPicker<T>.Pick(Const aValue : TNeoCameraFacing) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoCameraFacingPicker<T>.Back     : T; Begin Result := Pick(TNeoCameraFacing.cfBack);     End;
Function TNeoCameraFacingPicker<T>.Front    : T; Begin Result := Pick(TNeoCameraFacing.cfFront);    End;
Function TNeoCameraFacingPicker<T>.External : T; Begin Result := Pick(TNeoCameraFacing.cfExternal); End;

{ TNeoCameraAspectPicker<T> }

Class Function TNeoCameraAspectPicker<T>.Create(Const aApply : TProc<TNeoCameraAspect>; Const aBack : T) : TNeoCameraAspectPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoCameraAspectPicker<T>.Pick(Const aValue : TNeoCameraAspect) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoCameraAspectPicker<T>.Ratio16x9 : T; Begin Result := Pick(TNeoCameraAspect.ca16x9); End;
Function TNeoCameraAspectPicker<T>.Ratio9x16 : T; Begin Result := Pick(TNeoCameraAspect.ca9x16); End;
Function TNeoCameraAspectPicker<T>.Ratio4x3  : T; Begin Result := Pick(TNeoCameraAspect.ca4x3);  End;
Function TNeoCameraAspectPicker<T>.Ratio3x4  : T; Begin Result := Pick(TNeoCameraAspect.ca3x4);  End;

{ TNeoFlashModePicker<T> }

Class Function TNeoFlashModePicker<T>.Create(Const aApply : TProc<TNeoFlashMode>; Const aBack : T) : TNeoFlashModePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoFlashModePicker<T>.Pick(Const aValue : TNeoFlashMode) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoFlashModePicker<T>.Auto     : T; Begin Result := Pick(TNeoFlashMode.fmAuto); End;
Function TNeoFlashModePicker<T>.FlashOn  : T; Begin Result := Pick(TNeoFlashMode.fmOn);   End;
Function TNeoFlashModePicker<T>.FlashOff : T; Begin Result := Pick(TNeoFlashMode.fmOff);  End;

{ TNeoPhotoResPicker<T> }

Class Function TNeoPhotoResPicker<T>.Create(Const aApply : TProc<TNeoPhotoResolution>; Const aBack : T) : TNeoPhotoResPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoPhotoResPicker<T>.Pick(Const aValue : TNeoPhotoResolution) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoPhotoResPicker<T>.Low480p    : T; Begin Result := Pick(TNeoPhotoResolution.prLow_480p);    End;
Function TNeoPhotoResPicker<T>.Medium720p : T; Begin Result := Pick(TNeoPhotoResolution.prMedium_720p); End;
Function TNeoPhotoResPicker<T>.High1080p  : T; Begin Result := Pick(TNeoPhotoResolution.prHigh_1080p);  End;
Function TNeoPhotoResPicker<T>.Ultra4K    : T; Begin Result := Pick(TNeoPhotoResolution.prUltra_4K);    End;
Function TNeoPhotoResPicker<T>.Max        : T; Begin Result := Pick(TNeoPhotoResolution.prMax);         End;

{ TNeoVideoResPicker<T> }

Class Function TNeoVideoResPicker<T>.Create(Const aApply : TProc<TNeoVideoResolution>; Const aBack : T) : TNeoVideoResPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoVideoResPicker<T>.Pick(Const aValue : TNeoVideoResolution) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoVideoResPicker<T>.SD480p      : T; Begin Result := Pick(TNeoVideoResolution.vrSD_480p);     End;
Function TNeoVideoResPicker<T>.HD720p      : T; Begin Result := Pick(TNeoVideoResolution.vrHD_720p);     End;
Function TNeoVideoResPicker<T>.FullHD1080p : T; Begin Result := Pick(TNeoVideoResolution.vrFullHD_1080p); End;
Function TNeoVideoResPicker<T>.UHD4K       : T; Begin Result := Pick(TNeoVideoResolution.vrUHD_4K);      End;
Function TNeoVideoResPicker<T>.Max         : T; Begin Result := Pick(TNeoVideoResolution.vrMax);         End;

{ TNeoCameraOverlayBuilder }

Constructor TNeoCameraOverlayBuilder.Create(aOwner : TNeoCamera; Const aName : String);
Begin
Inherited Create;
FOwner         := aOwner;
FName          := aName;
FMargins       := TRectF.Empty;
FHorzAlign     := TTextAlign.Leading;
FVertAlign     := TTextAlign.Leading;
FScale         := 1.0;
FOpacity       := 1.0;
FShowInPreview := True;
End;

Function TNeoCameraOverlayBuilder.Widget(Const aValue : TNeoCoreControl) : TNeoCameraOverlayBuilder;
Begin
FWidget := aValue;
Result  := Self;
End;

Function TNeoCameraOverlayBuilder.Image(Const aValue : ISkImage) : TNeoCameraOverlayBuilder;
Begin
FImage := aValue;
Result := Self;
End;

Function TNeoCameraOverlayBuilder.Margins(Const aRect : TRectF) : TNeoCameraOverlayBuilder;
Begin
FMargins := aRect;
Result   := Self;
End;

Function TNeoCameraOverlayBuilder.Margins(Const aL, aT, aR, aB : Single) : TNeoCameraOverlayBuilder;
Begin
FMargins := RectF(aL, aT, aR, aB);
Result   := Self;
End;

Function TNeoCameraOverlayBuilder.HorzAlign : TNeoTextAlignValuePicker<TNeoCameraOverlayBuilder>;
Begin
Result := TNeoTextAlignValuePicker<TNeoCameraOverlayBuilder>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   FHorzAlign := aValue;
   End, Self);
End;

Function TNeoCameraOverlayBuilder.VertAlign : TNeoTextAlignValuePicker<TNeoCameraOverlayBuilder>;
Begin
Result := TNeoTextAlignValuePicker<TNeoCameraOverlayBuilder>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   FVertAlign := aValue;
   End, Self);
End;

Function TNeoCameraOverlayBuilder.Scale(Const aValue : Single) : TNeoCameraOverlayBuilder;
Begin
FScale := aValue;
Result := Self;
End;

Function TNeoCameraOverlayBuilder.Opacity(Const aValue : Single) : TNeoCameraOverlayBuilder;
Begin
FOpacity := aValue;
Result   := Self;
End;

Function TNeoCameraOverlayBuilder.ShowInPreview(Const aValue : Boolean) : TNeoCameraOverlayBuilder;
Begin
FShowInPreview := aValue;
Result         := Self;
End;

Function TNeoCameraOverlayBuilder.Done : TNeoCamera;
Begin
Result := FOwner;
If FWidget <> Nil Then
   FOwner.AddOverlayInternal(FName, FWidget, FMargins, FHorzAlign, FVertAlign, FScale, FOpacity, FShowInPreview)
Else If FImage <> Nil Then
   FOwner.AddOverlayImageInternal(FName, FImage, FMargins, FHorzAlign, FVertAlign, FScale, FOpacity, FShowInPreview);
Free;
End;

Function TNeoCamera.Facing : TNeoCameraFacingPicker<TNeoCamera>;
Begin
Result := TNeoCameraFacingPicker<TNeoCamera>.Create(
   Procedure(aValue : TNeoCameraFacing)
   Begin
   SetFacing(aValue);
   End, Self);
End;

Function TNeoCamera.TargetRotation : TNeoCaptureRotationPicker<TNeoCamera>;
Begin
Result := TNeoCaptureRotationPicker<TNeoCamera>.Create(
   Procedure(aValue : TNeoCaptureRotation)
   Begin
   SetTargetRotation(aValue);
   End, Self);
End;

Function TNeoCamera.OverlayBurnRotation : TNeoCaptureRotationPicker<TNeoCamera>;
Begin
Result := TNeoCaptureRotationPicker<TNeoCamera>.Create(
   Procedure(aValue : TNeoCaptureRotation)
   Var
      I : Integer;
   Begin
   If FOverlayBurnRotation <> aValue Then
      Begin
      FOverlayBurnRotation := aValue;
      For I := 0 To High(FOverlays) Do
         LayoutOverlayPreview(FOverlays[I]);
      InvalidateControl;
      End
   Else
      FOverlayBurnRotation := aValue;
   End, Self);
End;

function TNeoCamera.PreviewRectLocal : TRectF;
begin
Result := FitPreviewRectFor(FAspect);
end;

function TNeoCamera.FitPreviewRectFor(const aAspect : TNeoCameraAspect) : TRectF;
var
   LScale  : Single;
   LAbs    : TRectF;
   LAbsFit : TRectF;
begin
{ Fit em coords locais }
Result := TNeoCameraProvider.FitPreviewRect(RectF(0, 0, PropWidth, PropHeight), aAspect);
{ Snap no mesmo espaço absoluto usado pelo UpdateBounds nativo — senão o buraco
  e a TextureView/UIView divergem ~1px (linha branca na costura). }
if (PropScene = nil) then
   Exit;
LScale := PropScene.GetSceneScale;
if LScale <= 0 then
   Exit;
LAbs := AbsoluteRect;
LAbsFit := Result;
LAbsFit.Offset(LAbs.Left, LAbs.Top);
LAbsFit := TNeoCameraProvider.SnapRectToDevicePixels(LAbsFit, LScale);
Result := RectF(
   LAbsFit.Left   - LAbs.Left,
   LAbsFit.Top    - LAbs.Top,
   LAbsFit.Right  - LAbs.Left,
   LAbsFit.Bottom - LAbs.Top);
end;

function TNeoCamera.HoleRectLocal : TRectF;
begin
if (FHoleRect.Width > 0) and (FHoleRect.Height > 0) then
   Result := FHoleRect
else
   Result := PreviewRectLocal;
end;

procedure TNeoCamera.ApplyNativeAspect(const aValue : TNeoCameraAspect);
begin
if Assigned(FProvider) then
   begin
   FProvider.SetAspect(aValue);
   if PropScene <> nil then
      FProvider.UpdateBounds(AbsoluteRect, PropScene.GetSceneScale);
   end;
end;

procedure TNeoCamera.ApplyHoleRect(const aRect : TRectF);
var
   I : Integer;
begin
FHoleRect := aRect;
SyncOverlayPreviewHost;
{ Reposiciona overlays no host sem regenerar snapshot (barato). }
for I := 0 to High(FOverlays) do
   LayoutOverlayPreview(FOverlays[I]);
InvalidateControl;
end;

function TNeoCamera.NormalizeHoleRect(const aRect : TRectF) : TRectF;
var
   LW, LH : Single;
begin
LW := Max(1, PropWidth);
LH := Max(1, PropHeight);
Result := RectF(aRect.Left / LW, aRect.Top / LH, aRect.Right / LW, aRect.Bottom / LH);
end;

function TNeoCamera.DenormalizeHoleRect(const aNorm : TRectF) : TRectF;
var
   LW, LH : Single;
begin
LW := Max(1, PropWidth);
LH := Max(1, PropHeight);
Result := RectF(aNorm.Left * LW, aNorm.Top * LH, aNorm.Right * LW, aNorm.Bottom * LH);
end;

procedure TNeoCamera.RefreshHoleRectFromProgress;
var
   LFrom, LTo, LRect : TRectF;
   T : Single;
begin
LFrom := DenormalizeHoleRect(FHoleAnimFromN);
LTo   := DenormalizeHoleRect(FHoleAnimToN);
T := EnsureRange(FHoleAnimProgress, 0, 1);
LRect.Left   := LFrom.Left   + (LTo.Left   - LFrom.Left)   * T;
LRect.Top    := LFrom.Top    + (LTo.Top    - LFrom.Top)    * T;
LRect.Right  := LFrom.Right  + (LTo.Right  - LFrom.Right)  * T;
LRect.Bottom := LFrom.Bottom + (LTo.Bottom - LFrom.Bottom) * T;
ApplyHoleRect(LRect);
end;

procedure TNeoCamera.CancelHoleAspectAnimation;
begin
if FHoleAnimID <> 0 then
   begin
   TNeoAnimator.CancelAnimation(FHoleAnimID);
   FHoleAnimID := 0;
   end;
FHoleAnimating := False;
FHoleApplyNativeOnFinish := False;
end;

procedure TNeoCamera.StartHoleAspectAnimation(const aFrom, aTo : TRectF;
   const aApplyNativeOnFinish : Boolean);
begin
CancelHoleAspectAnimation;
FHoleAnimFromN := NormalizeHoleRect(aFrom);
FHoleAnimToN := NormalizeHoleRect(aTo);
FHoleApplyNativeOnFinish := aApplyNativeOnFinish;
FHoleAnimating := True;
FHoleAnimProgress := 0;
ApplyHoleRect(aFrom);

FHoleAnimID := TNeoAnimator.Setup
   .StartFrom(0.0)
   .FinishAt(1.0)
   .Duration(0.3)
   .AniType.InOut
   .Interpolation.Cubic
   .AnimateFloat(
      procedure(aIteration : Integer; aValue : Single)
      begin
      FHoleAnimProgress := aValue;
      RefreshHoleRectFromProgress;
      end)
   .OnFinish(
      procedure
      begin
      FHoleAnimID := 0;
      FHoleAnimating := False;
      FHoleAnimProgress := 1.0;
      if FHoleApplyNativeOnFinish then
         begin
         FHoleApplyNativeOnFinish := False;
         ApplyNativeAspect(FAspect);
         end;
      ApplyHoleRect(FitPreviewRectFor(FAspect));
      if Length(FOverlays) > 0 then
         UpdateOverlays;
      end)
   .Start;
end;

procedure TNeoCamera.SyncOverlayPreviewHost;
var
   LFit : TRectF;
begin
if FSubtitleGroup = nil then
   Exit;
{ Mesmo retângulo visual do furo (animado) — não o bounds do TNeoCamera. }
LFit := HoleRectLocal;
if (LFit.Width <= 0) or (LFit.Height <= 0) then
   LFit := RectF(0, 0, Max(1, PropWidth), Max(1, PropHeight));
FSubtitleGroup.Align.None;
FSubtitleGroup.SetBounds(LFit);
end;

Function TNeoCamera.Aspect : TNeoCameraAspectPicker<TNeoCamera>;
Begin
Result := TNeoCameraAspectPicker<TNeoCamera>.Create(
   Procedure(aValue : TNeoCameraAspect)
   Begin
   ApplyAspect(aValue);
   End, Self);
End;

Procedure TNeoCamera.ApplyAspect(const aValue : TNeoCameraAspect);
var
   LFrom, LTo : TRectF;
   LExpand : Boolean;
const
   cEps = 0.5;
begin
if (FAspect = aValue) and (not FHoleAnimating) then
   begin
   if (FHoleRect.Width <= 0) or (FHoleRect.Height <= 0) then
      ApplyHoleRect(PreviewRectLocal);
   Exit;
   end;

if (FHoleRect.Width > 0) and (FHoleRect.Height > 0) then
   LFrom := FHoleRect
else
   LFrom := FitPreviewRectFor(FAspect);

CancelHoleAspectAnimation;

FAspect := aValue;
LTo := FitPreviewRectFor(aValue);
LExpand := (LTo.Width > LFrom.Width + cEps) or (LTo.Height > LFrom.Height + cEps);

if LExpand then
   begin
   { Nativo já no alvo; buraco revela o preview. }
   ApplyNativeAspect(aValue);
   StartHoleAspectAnimation(LFrom, LTo, False);
   end
else
   begin
   { Mantém nativo no aspect antigo até o buraco terminar de fechar. }
   StartHoleAspectAnimation(LFrom, LTo, True);
   end;
end;

function TNeoCamera.Aspect16x9 : TNeoCamera;
begin
Result := Aspect.Ratio16x9;
end;

function TNeoCamera.Aspect9x16 : TNeoCamera;
begin
Result := Aspect.Ratio9x16;
end;

function TNeoCamera.Aspect4x3 : TNeoCamera;
begin
Result := Aspect.Ratio4x3;
end;

function TNeoCamera.Aspect3x4 : TNeoCamera;
begin
Result := Aspect.Ratio3x4;
end;

function TNeoCamera.FrontCamera: TNeoCamera;
begin
SetFacing(TNeoCameraFacing.cfFront);
Result := Self;
end;

function TNeoCamera.BackCamera: TNeoCamera;
begin
SetFacing(TNeoCameraFacing.cfBack);
Result := Self;
end;

function TNeoCamera.Torch(const aValue : Boolean) : TNeoCamera;
begin
SetTorch(aValue);
Result := Self;
end;

function TNeoCamera.FlashAuto: TNeoCamera;
begin
SetFlashMode(TNeoFlashMode.fmAuto);
Result := Self;
end;

function TNeoCamera.FlashOn: TNeoCamera;
begin
SetFlashMode(TNeoFlashMode.fmOn);
Result := Self;
end;

function TNeoCamera.FlashOff: TNeoCamera;
begin
SetFlashMode(TNeoFlashMode.fmOff);
Result := Self;
end;

Function TNeoCamera.FlashMode : TNeoFlashModePicker<TNeoCamera>;
Begin
Result := TNeoFlashModePicker<TNeoCamera>.Create(
   Procedure(aValue : TNeoFlashMode)
   Begin
   SetFlashMode(aValue);
   End, Self);
End;

function TNeoCamera.PlayShutterSound(const aValue : Boolean) : TNeoCamera;
begin
FPlayShutterSound := aValue;
Result := Self;
end;

procedure TNeoCamera.SetRecordAudio(const aValue: Boolean);
begin
FRecordAudio := aValue;
if Assigned(FProvider) Then
   FProvider.SetRecordAudio(aValue);
end;

procedure TNeoCamera.StartVideoRecording(const aFilePath: String);
begin
if Assigned(FProvider) Then
   FProvider.StartVideoRecording(aFilePath, FOnVideoSaved);
end;

procedure TNeoCamera.StopVideoRecording;
begin
if Assigned(FProvider) Then
   FProvider.StopVideoRecording;
end;

function TNeoCamera.RecordAudio(const aValue: Boolean): TNeoCamera;
begin
Result := Self;
SetRecordAudio(aValue);
end;

function TNeoCamera.OnVideoSaved(const aEvent: TProc<String, Boolean>): TNeoCamera;
begin
Result := Self;
FOnVideoSaved := aEvent;
end;

Function TNeoCamera.PhotoResolution : TNeoPhotoResPicker<TNeoCamera>;
Begin
Result := TNeoPhotoResPicker<TNeoCamera>.Create(
   Procedure(aValue : TNeoPhotoResolution)
   Begin
   SetPhotoResolution(aValue);
   End, Self);
End;

Function TNeoCamera.VideoResolution : TNeoVideoResPicker<TNeoCamera>;
Begin
Result := TNeoVideoResPicker<TNeoCamera>.Create(
   Procedure(aValue : TNeoVideoResolution)
   Begin
   SetVideoResolution(aValue);
   End, Self);
End;

function TNeoCamera.PhotoLow: TNeoCamera;
begin
Result := PhotoResolution.Low480p;
end;

function TNeoCamera.PhotoMedium: TNeoCamera;
begin
Result := PhotoResolution.Medium720p;
end;

function TNeoCamera.PhotoHigh: TNeoCamera;
begin
Result := PhotoResolution.High1080p;
end;

function TNeoCamera.Photo4K: TNeoCamera;
begin
Result := PhotoResolution.Ultra4K;
end;

function TNeoCamera.PhotoMax: TNeoCamera;
begin
Result := PhotoResolution.Max;
end;

function TNeoCamera.VideoSD: TNeoCamera;
begin
Result := VideoResolution.SD480p;
end;

function TNeoCamera.VideoHD: TNeoCamera;
begin
Result := VideoResolution.HD720p;
end;

function TNeoCamera.VideoFullHD: TNeoCamera;
begin
Result := VideoResolution.FullHD1080p;
end;

function TNeoCamera.Video4K: TNeoCamera;
begin
Result := VideoResolution.UHD4K;
end;

function TNeoCamera.VideoMax: TNeoCamera;
begin
Result := VideoResolution.Max;
end;

function TNeoCamera.Subtitle: INeoSubtitleBuilder;
begin
Result := TNeoSubtitleBuilder.Create(Self);
end;

function TNeoCamera.FindOverlayIndex(const aName : String) : Integer;
begin
for Result := 0 to High(FOverlays) do
   if SameText(FOverlays[Result].Name, aName) then
      Exit;
Result := -1;
end;

function TNeoCamera.UpsertOverlaySlot(const aSlot : TNeoCameraOverlaySlot) : Integer;
var
   LOld : TNeoCameraOverlaySlot;
begin
Result := FindOverlayIndex(aSlot.Name);
if Result >= 0 then
   begin
   LOld := FOverlays[Result];
   if (LOld.Widget <> nil) and (LOld.Widget <> aSlot.Widget) then
      begin
      if FSubtitleGroup <> nil then
         FSubtitleGroup.RemoveChild(LOld.Widget);
      { Imagens de marca d'água são criadas pela câmera; widgets do app não. }
      if LOld.Kind = TNeoCameraOverlayKind.cokImage then
         LOld.Widget.Free;
      end;
   FOverlays[Result] := aSlot;
   end
else
   begin
   Result := Length(FOverlays);
   SetLength(FOverlays, Result + 1);
   FOverlays[Result] := aSlot;
   end;
end;

procedure TNeoCamera.LayoutOverlayPreview(const aSlot : TNeoCameraOverlaySlot);
var
   LHost, LDest : TRectF;
   LDestW, LDestH, LPadL, LPadT, LPadR, LPadB, LAvailW, LAvailH, LX, LY : Single;
   LVisW, LVisH, LLogicX, LLogicY : Single;
   LAngle : Single;
   LHorz, LVert : TTextAlign;
   LRot90 : Boolean;
begin
if (aSlot.Widget = nil) or (FSubtitleGroup = nil) then
   Exit;
if aSlot.Widget = FSubtitleGroup then
   Exit;

{ Burn-only: fora do preview; snapshot já foi feito com Visible=True. }
aSlot.Widget.Visible(aSlot.ShowInPreview);
if not aSlot.ShowInPreview then
   begin
   aSlot.Widget.RotationAngle(0);
   Exit;
   end;

SyncOverlayPreviewHost;
{ Host = furo do preview. }
LHost := RectF(0, 0, Max(1, FSubtitleGroup.PropWidth), Max(1, FSubtitleGroup.PropHeight));

{ cokImage: Scale = fração do menor lado (igual ao burn-in). Demais: tamanho natural do widget. }
if (aSlot.Kind = TNeoCameraOverlayKind.cokImage) and (aSlot.SrcW > 0) and (aSlot.SrcH > 0) then
   begin
   LDestW := EnsureRange(aSlot.Scale, 0.01, 1.0) * Min(LHost.Width, LHost.Height);
   LDestH := LDestW * (aSlot.SrcH / aSlot.SrcW);
   aSlot.Widget.Size(LDestW, LDestH);
   end
else
   begin
   LDestW := Max(1, aSlot.Widget.PropWidth);
   LDestH := Max(1, aSlot.Widget.PropHeight);
   end;

LHorz := aSlot.HorzAlign;
LVert := aSlot.VertAlign;
LPadL := Max(0, aSlot.MarginL);
LPadT := Max(0, aSlot.MarginT);
LPadR := Max(0, aSlot.MarginR);
LPadB := Max(0, aSlot.MarginB);
{ Preview: remapeia âncoras retrato → gravidade (90/270). Slot do burn intacto. }
TNeoCameraProvider.RemapOverlayLayoutForBurn(FOverlayBurnRotation,
   LHorz, LVert, LPadL, LPadT, LPadR, LPadB);

LAngle := TNeoScreenRotation.CompensationAngle(FOverlayBurnRotation);
LRot90 := (Abs(LAngle - 90) < 0.1) or (Abs(LAngle - 270) < 0.1);
{ Footprint visual após rotação no centro: 90/270 troca W↔H. }
if LRot90 then
   begin
   LVisW := LDestH;
   LVisH := LDestW;
   end
else
   begin
   LVisW := LDestW;
   LVisH := LDestH;
   end;

LAvailW := Max(0, LHost.Width - LPadL - LPadR);
LAvailH := Max(0, LHost.Height - LPadT - LPadB);

case LHorz of
   TTextAlign.Trailing: LX := LHost.Right - LPadR - LVisW;
   TTextAlign.Center:   LX := LHost.Left + LPadL + (LAvailW - LVisW) * 0.5;
else
   LX := LHost.Left + LPadL;
end;
case LVert of
   TTextAlign.Trailing: LY := LHost.Bottom - LPadB - LVisH;
   TTextAlign.Center:   LY := LHost.Top + LPadT + (LAvailH - LVisH) * 0.5;
else
   LY := LHost.Top + LPadT;
end;

{ Rotação no centro: o AABB visual (LVisW×LVisH) em (LX,LY) exige offset
  (Vis-Logic)/2 no SetBounds lógico (DestW×DestH). }
if LRot90 then
   begin
   LLogicX := LX + (LVisW - LDestW) * 0.5; { = LX + (H-W)/2 }
   LLogicY := LY + (LVisH - LDestH) * 0.5; { = LY + (W-H)/2 }
   end
else
   begin
   LLogicX := LX;
   LLogicY := LY;
   end;

LDest := RectF(LLogicX, LLogicY, LLogicX + LDestW, LLogicY + LDestH);
aSlot.Widget.Align.None;
aSlot.Widget.SetBounds(LDest);
aSlot.Widget.RotationAngle(LAngle);
end;

procedure TNeoCamera.SnapshotOverlaySlot(var aSlot : TNeoCameraOverlaySlot);
var
   LW, LH, LMul : Integer;
begin
case aSlot.Kind of
   TNeoCameraOverlayKind.cokWidget:
      begin
      if aSlot.Widget = nil then
         Exit;
      { Snapshot precisa Visible=True e SEM rotação de preview (burn usa texto
        horizontal no bitmap). LayoutOverlayPreview reaplica o ângulo depois. }
      aSlot.Widget.Visible(True);
      aSlot.Widget.RotationAngle(0);
      aSlot.Widget.Realign;
      LW := Max(1, Round(aSlot.Widget.PropWidth));
      LH := Max(1, Round(aSlot.Widget.PropHeight));
      { 1–2× (não HiRes×4): suficiente p/ Full HD sem custo no RenderFrame. }
      LMul := 1;
      if Assigned(PropScene) and (PropScene.GetSceneScale > 1.0) then
         LMul := 2;
      aSlot.SkImage := aSlot.Widget.MakeSnapshotSkiaHiRes(LMul);
      aSlot.SrcW := LW;
      aSlot.SrcH := LH;
      LayoutOverlayPreview(aSlot);
      end;
   TNeoCameraOverlayKind.cokImage:
      begin
      if (aSlot.SkImage = nil) and (aSlot.Widget is TNeoImage) then
         aSlot.SkImage := TNeoImage(aSlot.Widget).PropSkImage;
      if aSlot.SkImage <> nil then
         begin
         aSlot.SrcW := aSlot.SkImage.Width;
         aSlot.SrcH := aSlot.SkImage.Height;
         end;
      if aSlot.Widget <> nil then
         LayoutOverlayPreview(aSlot);
      end;
end;
end;

procedure TNeoCamera.PushBurnOverlays;
var
   LElements  : TNeoSubtitleElements;
   LElem      : TNeoSubtitleElement;
   LHostW, LHostH : Single;
   I          : Integer;
   LFrameW, LFrameH, LSwap : Integer;
   LComposed  : ISkImage;
   LRot       : TNeoCaptureRotation;
begin
SyncOverlayPreviewHost;
if FSubtitleGroup <> nil then
   begin
   LHostW := Max(1, FSubtitleGroup.PropWidth);
   LHostH := Max(1, FSubtitleGroup.PropHeight);
   end
else
   begin
   LHostW := Max(1, HoleRectLocal.Width);
   LHostH := Max(1, HoleRectLocal.Height);
   end;
SetLength(LElements, 0);

{ OverlayBurnRotation escolhe só a orientação do frame final (retrato/paisagem).
  O snapshot da legenda já tem texto horizontal/ereto no bitmap — NÃO rotacionar
  o composto (isso deixava a legenda “de pé” na foto paisagem).
  Resultado desejado: texto sempre horizontal na parte de baixo do JPEG/MP4. }
LRot := FOverlayBurnRotation;

for I := 0 to High(FOverlays) do
   begin
   if FOverlays[I].SkImage = nil then
      Continue;
   LElem               := Default(TNeoSubtitleElement);
   LElem.ElementType   := TNeoSubtitleElementType.setGroupBitmap;
   LElem.SkImage       := FOverlays[I].SkImage;
   LElem.W             := Max(1, FOverlays[I].SrcW);
   LElem.H             := Max(1, FOverlays[I].SrcH);
   LElem.Opacity       := EnsureRange(FOverlays[I].Opacity, 0, 1);
   LElem.UseFrameLayout := True;
   LElem.FrameScale    := EnsureRange(FOverlays[I].Scale, 0.01, 1.0);
   LElem.HorzAlign     := FOverlays[I].HorzAlign;
   LElem.VertAlign     := FOverlays[I].VertAlign;
   { Margins em fração do preview/frame (mesmo espaço do aspect), não do widget câmera. }
   LElem.MarginL       := EnsureRange(FOverlays[I].MarginL / LHostW, 0, 1);
   LElem.MarginT       := EnsureRange(FOverlays[I].MarginT / LHostH, 0, 1);
   LElem.MarginR       := EnsureRange(FOverlays[I].MarginR / LHostW, 0, 1);
   LElem.MarginB       := EnsureRange(FOverlays[I].MarginB / LHostH, 0, 1);

   { 180°: espelha âncoras para a legenda continuar no “bottom” visual. }
   if LRot = TNeoCaptureRotation.crRotation180 then
      TNeoCameraProvider.RemapOverlayLayoutForBurn(LRot,
         LElem.HorzAlign, LElem.VertAlign,
         LElem.MarginL, LElem.MarginT, LElem.MarginR, LElem.MarginB);

   SetLength(LElements, Length(LElements) + 1);
   LElements[High(LElements)] := LElem;
   end;

if Length(LElements) = 0 then
   begin
   FBurnComposed := nil;
   FSubtitleElements := LElements;
   if Assigned(FProvider) then
      FProvider.SetSubtitleElements(LElements);
   Exit;
   end;

{ Dimensões alinhadas ao MediaRecorder (Full HD etc.). }
case FVideoResolution of
   TNeoVideoResolution.vrSD_480p: begin LFrameW :=  854; LFrameH :=  480; end;
   TNeoVideoResolution.vrHD_720p: begin LFrameW := 1280; LFrameH :=  720; end;
   TNeoVideoResolution.vrUHD_4K:  begin LFrameW := 3840; LFrameH := 2160; end;
else
   begin LFrameW := 1920; LFrameH := 1080; end;
end;
{ 90/270 → frame paisagem (W>H), igual à foto normalizada; 0/180 → retrato. }
if not (LRot in [TNeoCaptureRotation.crRotation90, TNeoCaptureRotation.crRotation270]) then
   begin
   LSwap := LFrameW;
   LFrameW := LFrameH;
   LFrameH := LSwap;
   end;

LComposed := TNeoCameraProvider.ComposeBurnOverlay(LElements, LFrameW, LFrameH);
if LComposed = nil then
   begin
   FBurnComposed := nil;
   FSubtitleElements := LElements;
   if Assigned(FProvider) then
      FProvider.SetSubtitleElements(LElements);
   Exit;
   end;

{ Troca atômica da ref: GL thread mantém o ISkImage anterior até soltar. }
FBurnComposed := LComposed;
SetLength(LElements, 1);
LElements[0] := Default(TNeoSubtitleElement);
LElements[0].ElementType    := TNeoSubtitleElementType.setGroupBitmap;
LElements[0].SkImage        := LComposed;
LElements[0].Opacity        := 1;
LElements[0].StretchToFrame := True;
FSubtitleElements := LElements;
if Assigned(FProvider) then
   FProvider.SetSubtitleElements(LElements);
end;

function TNeoCamera.ClearOverlays : TNeoCamera;
var
   I     : Integer;
   LSlot : TNeoCameraOverlaySlot;
begin
Result := Self;
for I := 0 to High(FOverlays) do
   begin
   LSlot := FOverlays[I];
   if LSlot.Widget = nil then
      Continue;
   if FSubtitleGroup <> nil then
      FSubtitleGroup.RemoveChild(LSlot.Widget);
   if LSlot.Kind = TNeoCameraOverlayKind.cokImage then
      LSlot.Widget.Free;
   end;
SetLength(FOverlays, 0);
{ Não PushBurnOverlays aqui: Clear+Add no RefreshOverlay gerava empty→non-empty
  e rebindia a câmera Android, resetando o zoom antes da foto. }
end;

Function TNeoCamera.Overlay(const aName : String) : TNeoCameraOverlayBuilder;
Begin
Result := TNeoCameraOverlayBuilder.Create(Self, aName);
End;

Procedure TNeoCamera.AddOverlayInternal(const aName : String; const aWidget : TNeoCoreControl;
   const aMargins : TRectF; const aHorzAlign, aVertAlign : TTextAlign;
   const aScale, aOpacity : Single; const aShowInPreview : Boolean);
var
   LSlot : TNeoCameraOverlaySlot;
   LIdx  : Integer;
begin
if (aName = '') or (aWidget = nil) then
   Exit;

LSlot               := Default(TNeoCameraOverlaySlot);
LSlot.Name          := aName;
LSlot.Kind          := TNeoCameraOverlayKind.cokWidget;
LSlot.Widget        := aWidget;
LSlot.HorzAlign     := aHorzAlign;
LSlot.VertAlign     := aVertAlign;
LSlot.Scale         := EnsureRange(aScale, 0.01, 1.0);
LSlot.Opacity       := EnsureRange(aOpacity, 0, 1);
LSlot.ShowInPreview := aShowInPreview;
LSlot.MarginL       := Max(0, aMargins.Left);
LSlot.MarginT       := Max(0, aMargins.Top);
LSlot.MarginR       := Max(0, aMargins.Right);
LSlot.MarginB       := Max(0, aMargins.Bottom);
LSlot.SrcW          := Max(1, aWidget.PropWidth);
LSlot.SrcH          := Max(1, aWidget.PropHeight);

aWidget.Align.None.HitTest(False).Opacity(LSlot.Opacity);
if FSubtitleGroup <> nil then
   FSubtitleGroup.Child(aWidget);

LIdx := UpsertOverlaySlot(LSlot);
SnapshotOverlaySlot(FOverlays[LIdx]);
PushBurnOverlays;
end;

function TNeoCamera.AddOverlay(const aName : String; const aWidget : TNeoCoreControl;
   const aScale : Single; const aOpacity : Single;
   const aShowInPreview : Boolean) : TNeoCamera;
begin
AddOverlayInternal(aName, aWidget, TRectF.Empty, TTextAlign.Leading, TTextAlign.Leading, aScale, aOpacity, aShowInPreview);
Result := Self;
end;

Procedure TNeoCamera.AddOverlayImageInternal(const aName : String; const aImage : ISkImage;
   const aMargins : TRectF; const aHorzAlign, aVertAlign : TTextAlign;
   const aScale, aOpacity : Single; const aShowInPreview : Boolean);
var
   LSlot  : TNeoCameraOverlaySlot;
   LImg   : TNeoImage;
   LIdx   : Integer;
   LOldIdx: Integer;
begin
if (aName = '') or (aImage = nil) then
   Exit;

LOldIdx := FindOverlayIndex(aName);
LImg := nil;
if (LOldIdx >= 0) and (FOverlays[LOldIdx].Kind = TNeoCameraOverlayKind.cokImage)
   and (FOverlays[LOldIdx].Widget is TNeoImage) then
   LImg := TNeoImage(FOverlays[LOldIdx].Widget);

if LImg = nil then
   begin
   LImg := TNeoImage.Create;
   LImg.ScaleFit;
   LImg.HitTest(False).Align.None;
   if FSubtitleGroup <> nil then
      FSubtitleGroup.Child(LImg);
   end;

{ PNG com alpha: sem fundo de tema (branco). }
LImg.UseThemeBackground(False);
LImg.Background.None.Done;
LImg.LoadFromSkImage(aImage);
LImg.Opacity(EnsureRange(aOpacity, 0, 1));

LSlot               := Default(TNeoCameraOverlaySlot);
LSlot.Name          := aName;
LSlot.Kind          := TNeoCameraOverlayKind.cokImage;
LSlot.Widget        := LImg;
LSlot.HorzAlign     := aHorzAlign;
LSlot.VertAlign     := aVertAlign;
LSlot.Scale         := EnsureRange(aScale, 0.01, 1.0);
LSlot.Opacity       := EnsureRange(aOpacity, 0, 1);
LSlot.ShowInPreview := aShowInPreview;
LSlot.MarginL       := Max(0, aMargins.Left);
LSlot.MarginT       := Max(0, aMargins.Top);
LSlot.MarginR       := Max(0, aMargins.Right);
LSlot.MarginB       := Max(0, aMargins.Bottom);
LSlot.SkImage       := aImage;
LSlot.SrcW          := aImage.Width;
LSlot.SrcH          := aImage.Height;

LIdx := UpsertOverlaySlot(LSlot);
LayoutOverlayPreview(FOverlays[LIdx]);
PushBurnOverlays;
end;

function TNeoCamera.AddOverlayImage(const aName : String; const aImage : ISkImage;
   const aScale : Single; const aOpacity : Single;
   const aShowInPreview : Boolean) : TNeoCamera;
begin
AddOverlayImageInternal(aName, aImage, TRectF.Empty, TTextAlign.Leading, TTextAlign.Leading, aScale, aOpacity, aShowInPreview);
Result := Self;
end;

function TNeoCamera.SetOverlayImage(const aName : String; const aImage : ISkImage) : TNeoCamera;
var
   LIdx : Integer;
begin
Result := Self;
LIdx := FindOverlayIndex(aName);
if (LIdx < 0) or (aImage = nil) then
   Exit;

FOverlays[LIdx].SkImage := aImage;
FOverlays[LIdx].SrcW := aImage.Width;
FOverlays[LIdx].SrcH := aImage.Height;
if FOverlays[LIdx].Widget is TNeoImage then
   TNeoImage(FOverlays[LIdx].Widget).LoadFromSkImage(aImage);
LayoutOverlayPreview(FOverlays[LIdx]);
PushBurnOverlays;
end;

function TNeoCamera.UpdateOverlay(const aName : String) : TNeoCamera;
var
   LIdx : Integer;
begin
Result := Self;
LIdx := FindOverlayIndex(aName);
if LIdx < 0 then
   Exit;
SnapshotOverlaySlot(FOverlays[LIdx]);
PushBurnOverlays;
end;

function TNeoCamera.UpdateOverlays : TNeoCamera;
var
   I : Integer;
begin
Result := Self;
for I := 0 to High(FOverlays) do
   SnapshotOverlaySlot(FOverlays[I]);
PushBurnOverlays;
end;

function TNeoCamera.OnFocusResult(const aEvent : TProc<Boolean>) : TNeoCamera;
begin
Result          := Self;
FOnFocusResult  := aEvent;
If Assigned(FProvider) Then
   FProvider.SetOnFocusResult(aEvent);
end;

function TNeoCamera.OnError(const aEvent : TProc<String>) : TNeoCamera;
begin
Result   := Self;
FOnError := aEvent;
If Assigned(FProvider) Then
   FProvider.SetOnError(aEvent);
end;

function TNeoCamera.IsRecording : Boolean;
begin
Result := False;
If Assigned(FProvider) Then
   Result := FProvider.GetIsRecording;
end;

procedure TNeoCamera.AnimateFocus;
begin
if FFocusAnimID <> 0 then
   TNeoAnimator.CancelAnimation(FFocusAnimID);

{ Animação de Fade In (0.1s) -> Fade Out (0.7s) }
FFocusAnimID := TNeoAnimator.Setup
   .StartFrom(0.0)
   .FinishAt(1.0)
   .Duration(0.1)
   .AnimateFloat(procedure(aIteration: Integer; aValue: Single)
      begin
      FFocusAnimStep := aValue;
      end)
   .OnFinish(procedure
      begin
      TNeoAnimator.Setup.StartFrom(1.0).FinishAt(0.0).Duration(0.7)
         .AnimateFloat(procedure(i:Integer; v:Single)
            begin
            FFocusAnimStep := v;
            end)
         .OnFinish(procedure
            begin
            FFocusAnimID := 0;
            FFocusAnimStep := 0;
            end).Start;
      end)
   .Start;
end;

procedure TNeoCamera.StartExposureMode;
begin
FExposureMode    := True;
FExposureUIAlpha := 1.0;
FFocusPoint      := FMouseDownPos;
FExposureRange   := FProvider.GetExposureRange;
FExposureVal     := FExposureRange.Current;
FExposureBaseVal := FExposureVal;
FIsPossibleTap   := False;
AnimateFocus;
end;

procedure TNeoCamera.UpdateExposure(const aDeltaY: Single);
var
   LRange : Single;
begin
LRange := FExposureRange.Max - FExposureRange.Min;
if LRange <= 0 then Exit;
{ Sensibilidade do slider: 100 pixels para o range total }
FExposureVal := FExposureBaseVal + (aDeltaY / 100) * LRange;
if FExposureVal < FExposureRange.Min then FExposureVal := FExposureRange.Min;
if FExposureVal > FExposureRange.Max then FExposureVal := FExposureRange.Max;
FProvider.SetExposureCompensation(FExposureVal);
end;

procedure TNeoCamera.DrawExposureUI(const aCanvas: ISkCanvas);
var
   LPos       : TPointF;
   LSunR      : Single;
   i          : Integer;
   LAlpha     : Byte;
   LPaint     : ISkPaint;
   LSliderVal : Single;
   LRange     : Single;
   LSunY      : Single;
   LOffsetX   : Single;
begin
LAlpha := Round(255 * FExposureUIAlpha);
LPaint := FExposurePaint;
LPaint.AntiAlias := True;

{ Padrão ergonômico: Esquerda para não cobrir com o polegar. Se não houver espaço, joga para a direita }
LOffsetX := -60;
if (FFocusPoint.X < 90) then
   LOffsetX := 60;

{ Posição calculada }
LPos := PointF(FFocusPoint.X + LOffsetX, FFocusPoint.Y);

{ Calcula a posição do Sol no slider }
LRange := FExposureRange.Max - FExposureRange.Min;
if LRange <= 0 then LRange := 12; // Range fake se estiver zerado no hardware

LSliderVal := (FExposureVal - FExposureRange.Min) / LRange;
LSliderVal := (LSliderVal * 130) - 65; // Mapeia para os 130px da barra (-65 a +65)
LSunY := LPos.Y - LSliderVal;

{ 1. Desenha a Barra Vertical de fundo (linha fina que não cruza o sol) }
LPaint.Style := TSkPaintStyle.Stroke;
LPaint.StrokeWidth := 1.0;
LPaint.Color := TNeoColors.WithAlpha(TAlphaColors.Yellow, Round(LAlpha * 0.7));

if (LSunY - 15) > (LPos.Y - 65) then
   aCanvas.DrawLine(LPos.X, LPos.Y - 65, LPos.X, LSunY - 15, LPaint);
   
if (LSunY + 15) < (LPos.Y + 65) then
   aCanvas.DrawLine(LPos.X, LSunY + 15, LPos.X, LPos.Y + 65, LPaint);

{ 2. Desenha o Sol (como handle do slider) }
LPaint.Color := TNeoColors.WithAlpha(TAlphaColors.Yellow, LAlpha);
LSunR := 4.5;
LPaint.Style := TSkPaintStyle.Fill;
aCanvas.DrawCircle(LPos.X, LSunY, LSunR, LPaint); 

LPaint.Style := TSkPaintStyle.Stroke;
LPaint.StrokeWidth := 1.5;
for i := 0 to 7 do
   begin
   aCanvas.Save;
   aCanvas.Rotate(i * 45, LPos.X, LSunY);
   aCanvas.DrawLine(LPos.X, LSunY - LSunR - 2.5, LPos.X, LSunY - LSunR - 6.5, LPaint);
   aCanvas.Restore;
   end;
end;

procedure TNeoCamera.PaintBackground(const aCanvas: ISkCanvas);
var
   LFit         : TRectF;
   LCorners     : TNeoNativeHoleCorners;
   LRadii       : TSkRoundRectRadii;
   LRoundRect   : ISkRoundRect;
   LMaxR        : Single;
begin
{$IF Defined(ANDROID) or Defined(IOS)}
if Assigned(FProvider) and not FProvider.SupportsSkiaPreview then
   Exit;
{$ENDIF}
if Assigned(FProvider) and FProvider.SupportsSkiaPreview and PropActive then
   begin
   LFit := HoleRectLocal;
   aCanvas.Save;
   try
      { Fake/Windows: clipar preview ao CornerRadius (nativo já aplica na view). }
      LCorners := GetNativeHoleCorners;
      if LCorners.IsRect or (LFit.Width <= 0) or (LFit.Height <= 0) then
         aCanvas.ClipRect(LFit, TSkClipOp.Intersect, True)
      else
         begin
         LMaxR := Min(LFit.Width, LFit.Height) * 0.5;
         LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(Min(Max(0, LCorners.TopLeft),     LMaxR), Min(Max(0, LCorners.TopLeft),     LMaxR));
         LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(Min(Max(0, LCorners.TopRight),    LMaxR), Min(Max(0, LCorners.TopRight),    LMaxR));
         LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(Min(Max(0, LCorners.BottomRight), LMaxR), Min(Max(0, LCorners.BottomRight), LMaxR));
         LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(Min(Max(0, LCorners.BottomLeft),  LMaxR), Min(Max(0, LCorners.BottomLeft),  LMaxR));
         FHoleRound.SetRect(LFit, LRadii);
         LRoundRect                            := FHoleRound;
         aCanvas.ClipRoundRect(LRoundRect, TSkClipOp.Intersect, True);
         end;
      aCanvas.Translate(LFit.Left, LFit.Top);
      FProvider.PaintSkiaPreview(aCanvas, LFit.Width, LFit.Height);
   finally
      aCanvas.Restore;
   end;
   end;
Inherited;
end;

procedure TNeoCamera.PunchNativeBackgroundHole(const aCanvas: ISkCanvas);
{$IF Defined(ANDROID) or Defined(IOS)}
var
   LFit : TRectF;
{$ENDIF}
begin
{$IF Defined(ANDROID) or Defined(IOS)}
if NeedsNativeBackgroundHole and (PropWidth > 0) and (PropHeight > 0) then
   begin
   LFit := HoleRectLocal;
   if (LFit.Width > 0) and (LFit.Height > 0) then
      NeoPunchNativeHole(aCanvas, LFit, GetNativeHoleCorners);
   end;
{$ENDIF}
end;

function TNeoCamera.NeedsNativeBackgroundHole : Boolean;
begin
{$IF Defined(ANDROID) or Defined(IOS)}
{ PropActive: após Stop o frame ainda pode estar em fade-out (PropVisible=True);
  sem isso o buraco continua furando o Skia e o preview nativo “vaza”. }
Result := PropVisible and PropActive and Assigned(FProvider) and not FProvider.SupportsSkiaPreview;
{$ELSE}
Result := False;
{$ENDIF}
end;

procedure TNeoCamera.PaintForeground(const aCanvas: ISkCanvas);
var
   LFocusRect : TRectF;
   LFocusSize : Single;
   LFocusGap  : Single;
begin
if not PropActive then Exit;

if FScanner <> Nil then
   FScanner.PaintOverlay(aCanvas, HoleRectLocal);

if FExposureMode or (FExposureUIAlpha > 0) then
   DrawExposureUI(aCanvas);

{ 2. Desenha Indicador de Foco }
if (FFocusAnimStep > 0) and FShowFocusIndicator then
   begin
   LFocusSize := 40;
   LFocusRect := RectF(FFocusPoint.X - LFocusSize, FFocusPoint.Y - LFocusSize, FFocusPoint.X + LFocusSize, FFocusPoint.Y + LFocusSize);
   LFocusGap  := LFocusSize * 0.6;
   FFocusPaint.Color := TNeoColors.WithAlpha(FFocusIndicatorColor, Round(255 * FFocusAnimStep));

   { Cantos em "L" }
   aCanvas.DrawLine(LFocusRect.Left, LFocusRect.Top + LFocusGap, LFocusRect.Left, LFocusRect.Top, FFocusPaint);
   aCanvas.DrawLine(LFocusRect.Left, LFocusRect.Top, LFocusRect.Left + LFocusGap, LFocusRect.Top, FFocusPaint);
   aCanvas.DrawLine(LFocusRect.Right - LFocusGap, LFocusRect.Top, LFocusRect.Right, LFocusRect.Top, FFocusPaint);
   aCanvas.DrawLine(LFocusRect.Right, LFocusRect.Top, LFocusRect.Right, LFocusRect.Top + LFocusGap, FFocusPaint);
   aCanvas.DrawLine(LFocusRect.Left, LFocusRect.Bottom - LFocusGap, LFocusRect.Left, LFocusRect.Bottom, FFocusPaint);
   aCanvas.DrawLine(LFocusRect.Left, LFocusRect.Bottom, LFocusRect.Left + LFocusGap, LFocusRect.Bottom, FFocusPaint);
   aCanvas.DrawLine(LFocusRect.Right - LFocusGap, LFocusRect.Bottom, LFocusRect.Right, LFocusRect.Bottom, FFocusPaint);
   aCanvas.DrawLine(LFocusRect.Right, LFocusRect.Bottom, LFocusRect.Right, LFocusRect.Bottom - LFocusGap, FFocusPaint);
   { Centro }
   aCanvas.DrawCircle(FFocusPoint.X, FFocusPoint.Y, LFocusSize * 0.5, FFocusPaint);
   aCanvas.DrawLine(FFocusPoint.X - 5, FFocusPoint.Y, FFocusPoint.X + 5, FFocusPoint.Y, FFocusPaint);
   aCanvas.DrawLine(FFocusPoint.X, FFocusPoint.Y - 5, FFocusPoint.X, FFocusPoint.Y + 5, FFocusPaint);
   end;
end;

function TNeoCamera.TapToFocus(const aValue: Boolean): TNeoCamera;
begin
FTapToFocus := aValue;
Result := Self;
end;

function TNeoCamera.ShowFocusIndicator(const aValue: Boolean): TNeoCamera;
begin
FShowFocusIndicator := aValue;
Result := Self;
end;

function TNeoCamera.FocusIndicatorColor(const aValue: TAlphaColor): TNeoCamera;
begin
FFocusIndicatorColor := aValue;
Result := Self;
end;

function TNeoCamera.OnFrame(const aValue : TNeoOnCameraFrame): TNeoCamera;
begin
FOnFrame := aValue;
Result := Self;
end;

function TNeoCamera.OnFrame(const aValue : TProc<TNeoCameraFrame>): TNeoCamera;
begin
FOnFrameProc := aValue;
Result := Self;
end;

function TNeoCamera.Scanner : TNeoCameraScanner;
begin
if FScanner = Nil then
   FScanner := TNeoCameraScanner.Create(Self);
Result := FScanner;
end;

{$If Defined(Android) Or Defined(iOS)}
procedure TNeoCamera.InternalOnFrame(Sender: TObject; const aFrame: TNeoCameraFrame);
begin
if FScanner <> Nil then
   FScanner.ProcessCameraFrame(aFrame);
if Assigned(FOnFrame) then
   FOnFrame(Self, aFrame);
if Assigned(FOnFrameProc) then
   FOnFrameProc(aFrame);
end;
{$EndIf}

function TNeoCamera.BringNativeToFront: TNeoCamera;
var
   LNative : INeoNativeZOrderControl;
begin
if Supports(FProvider, INeoNativeZOrderControl, LNative) then
   LNative.BringNativeToFront;
Result := Self;
end;

function TNeoCamera.SendNativeToBack: TNeoCamera;
var
   LNative : INeoNativeZOrderControl;
begin
if Supports(FProvider, INeoNativeZOrderControl, LNative) then
   LNative.SendNativeToBack;
Result := Self;
end;

{ TNeoSubtitleBuilder }

Constructor TNeoSubtitleBuilder.Create(aCamera: TNeoCamera);
Begin
Inherited Create;
FCamera := aCamera;
End;

Destructor TNeoSubtitleBuilder.Destroy;
Begin
Inherited;
End;

Function TNeoSubtitleBuilder.Child(Const aWidget: TNeoCoreControl): INeoSubtitleBuilder;
Begin
If FCamera.FSubtitleGroup <> Nil Then
   FCamera.FSubtitleGroup.Child(aWidget);
Result := Self;
End;

Function TNeoSubtitleBuilder.Children(Const aWidgets: Array Of TNeoCoreControl): INeoSubtitleBuilder;
Var
   LWidget : TNeoCoreControl;
Begin
If FCamera.FSubtitleGroup <> Nil Then
   Begin
   For LWidget In aWidgets Do
      FCamera.FSubtitleGroup.Child(LWidget);
   End;
Result := Self;
End;

Function TNeoSubtitleBuilder.Clear: INeoSubtitleBuilder;
Begin
FCamera.ClearOverlays;
If FCamera.FSubtitleGroup <> Nil Then
   { ClearChildren: só desanexa. DeleteChildren liberava widgets do app (UAF no Panel nomeado). }
   FCamera.FSubtitleGroup.ClearChildren;
FCamera.UpdateOverlays; { push burn vazio — ClearOverlays sozinho não rebinda/não pusha }
Result := Self;
End;

Function TNeoSubtitleBuilder.Done: TNeoCamera;
Var
   LElements : TNeoSubtitleElements;
   LElem     : TNeoSubtitleElement;
   LSkImg    : ISkImage;
Begin
{ Nova API: overlays nomeados já estão no provider via UpdateOverlay(s). }
If Length(FCamera.FOverlays) > 0 Then
   Exit(FCamera.UpdateOverlays);

SetLength(LElements, 0);

If FCamera.FSubtitleGroup <> Nil Then
   Begin
   FCamera.FSubtitleGroup.Realign;

   { Legado: snapshot do grupo inteiro (espaço virtual / IsTopGroup). }
   LSkImg := FCamera.FSubtitleGroup.MakeSnapshotSkia(Max(1, Round(FCamera.FSubtitleGroup.PropWidth)), Max(1, Round(FCamera.FSubtitleGroup.PropHeight)));

   If LSkImg <> Nil Then
      Begin
      LElem               := Default(TNeoSubtitleElement);
      LElem.ElementType   := TNeoSubtitleElementType.setGroupBitmap;
      LElem.IsTopGroup    := True;
      LElem.IsBottomGroup := False;
      LElem.W             := FCamera.FSubtitleGroup.PropWidth;
      LElem.H             := FCamera.FSubtitleGroup.PropHeight;
      LElem.Opacity       := 1.0;
      LElem.SkImage       := LSkImg;
      LElem.Proportional  := False;
      LElem.X             := 0;
      LElem.Y             := 0;
      LElem.UseFrameLayout := False;

      SetLength(LElements, 1);
      LElements[0] := LElem;
      End;
   End;

FCamera.FSubtitleElements := LElements;

If Assigned(FCamera.FProvider) Then
   FCamera.FProvider.SetSubtitleElements(LElements);

Result := FCamera;
End;

Function TNeoSubtitleBuilder.Update: TNeoCamera;
Begin
If Length(FCamera.FOverlays) > 0 Then
   Result := FCamera.UpdateOverlays
Else
   Result := Done;
End;

end.
