unit NeoUI.Camera.Provider;

interface

uses
   System.Types, System.Classes, System.UITypes, System.SysUtils, System.Math,
   FMX.Types, FMX.Graphics, System.Skia, FMX.Skia,
   NeoUI.Interfaces,
   NeoUI.CoreControl;

type

   TNeoExposureRange = record
      Min     : Single;
      Max     : Single;
      Current : Single;
   end;

   TNeoSubtitleElementType = (setEmpty, setText, setImage, setSVG, setRect, setQRCode, setGroupBitmap);

   { Elemento queimado em foto/vídeo. Com UseFrameLayout=True: Scale/Align/Margins
     relativos ao frame real; senão, legado X/Y/W/H em espaço 1080x1920. }
   TNeoSubtitleElement = record
      ElementType     : TNeoSubtitleElementType;
      X, Y, W, H      : Single;
      FontSize        : Single;
      Content         : String;
      SkImage         : ISkImage;
      FillColor       : TAlphaColor;
      StrokeColor     : TAlphaColor;
      Thickness       : Single;
      Opacity         : Single;
      Radius          : Single;
      IsTopGroup      : Boolean;
      IsBottomGroup   : Boolean;
      Proportional    : Boolean;
      UseFrameLayout  : Boolean;
      FrameScale      : Single; { fração do menor lado do frame }
      HorzAlign       : TTextAlign;
      VertAlign       : TTextAlign;
      MarginL         : Single; { frações 0..1 do frame }
      MarginT         : Single;
      MarginR         : Single;
      MarginB         : Single;
      StretchToFrame  : Boolean; { 1 blit full-frame (pré-composição) }
   end;

   TNeoSubtitleElements = TArray<TNeoSubtitleElement>;

   { Base abstrata para os provedores de câmera nativos }
   TNeoCameraProvider = class abstract(TObject, IInterface, INeoNativeLifecycle)
      protected
         FOnFrame         : TNeoOnCameraFrame;
         FOnFocusResult   : TProc<Boolean>;
         FOnError         : TProc<String>;
         FAspect          : TNeoCameraAspect;
         FTargetRotation  : TNeoCaptureRotation;
         { IInterface }
         function QueryInterface(const IID : TGUID; out Obj) : HResult; stdcall;
         function _AddRef  : Integer; stdcall;
         function _Release : Integer; stdcall;
         procedure AspectChanged; virtual;
      public
         constructor Create; virtual;
         destructor  Destroy; override;

         class function AspectRatioValue(const aAspect : TNeoCameraAspect) : Single;
         class function FitPreviewRect(const aBounds : TRectF; const aAspect : TNeoCameraAspect) : TRectF;
         { Alinha o fit a pixels de dispositivo (Round L/T/R/B) — mesmo grid do buraco Skia
           e da TextureView/UIView (evita linha de 1px na costura). }
         class function SnapRectToDevicePixels(const aRect : TRectF; const aScale : Single) : TRectF;
         class function IsFourThreeFamily(const aAspect : TNeoCameraAspect) : Boolean;
         class function IsPortraitAspect(const aAspect : TNeoCameraAspect) : Boolean;
         class procedure PhotoTargetSize(const aAspect : TNeoCameraAspect;
            const aRes : TNeoPhotoResolution; out aW, aH : Integer);
         { Destino do overlay no frame (foto/vídeo) a partir de Scale/Align/Margins. }
         class function LayoutBurnOverlayRect(const aFrameW, aFrameH : Single;
            const aElem : TNeoSubtitleElement) : TRectF;
         { Junta N elementos em 1 bitmap transparente (1 blit no RenderFrame). }
         class function ComposeBurnOverlay(const aElements : TNeoSubtitleElements;
            const aWidth, aHeight : Integer) : ISkImage;
         { Retrato-UI → eixos do frame após normalize paisagem (foto W>H). }
         class procedure RemapOverlayLayoutForBurn(const aRot : TNeoCaptureRotation;
            var aHorz, aVert : TTextAlign; var aML, aMT, aMR, aMB : Single);
         { Rotaciona SkImage (CW) — 90/270 inverte W/H. }
         class function RotateSkImageForBurn(const aSrc : ISkImage;
            const aDegrees : Integer) : ISkImage;

         { Inicializa��o f�sica }
         procedure Setup(const aControl : TNeoCoreControl); virtual; abstract;

         { Sincroniza��o de bounds }
         procedure UpdateBounds(const aRect : TRectF; const aScale : Single); virtual; abstract;

         procedure SetAspect(const aValue : TNeoCameraAspect); virtual;
         function  GetAspect : TNeoCameraAspect; virtual;

         { Controle de estado }
         procedure SetActive(const aValue : Boolean); virtual; abstract;
         function  GetActive : Boolean; virtual; abstract;

         { Configura��es }
         procedure SetTorch(const aValue : Boolean); virtual; abstract;
         function  GetTorch : Boolean; virtual; abstract;
         procedure SetFlashMode(const aValue : TNeoFlashMode); virtual; abstract;
         function  GetFlashMode : TNeoFlashMode; virtual; abstract;
         procedure SetFacing(const aValue : TNeoCameraFacing); virtual; abstract;
         function  GetFacing : TNeoCameraFacing; virtual; abstract;
         { Orientação da captura (foto). Não altera o preview quando a Activity está locked. }
         procedure SetTargetRotation(const aValue : TNeoCaptureRotation); virtual;
         function  GetTargetRotation : TNeoCaptureRotation; virtual;
         procedure SetZoomRatio(const aValue : Single); virtual; abstract;
         function  GetZoomRatio : Single; virtual; abstract;
         function  GetNativeView : IInterface; virtual; abstract;
         procedure FocusAt     (const aX, aY : Single); virtual; abstract;
         procedure TakePhoto   (const aOnResult : TProc<TBitmap>); virtual; abstract;
         procedure PlayShutterSound; virtual; abstract;

         { Controles Adicionais }
         procedure SetWhiteBalance(const aValue : TNeoWhiteBalance); virtual; abstract;
         function  GetWhiteBalance : TNeoWhiteBalance; virtual; abstract;
         procedure SetExposureCompensation(const aValue : Single); virtual; abstract;
         function  GetExposureRange : TNeoExposureRange; virtual; abstract;

         { V�deo }
         procedure StartVideoRecording(const aFilePath : String; aOnResult : TProc<String, Boolean>); virtual; abstract;
         procedure StopVideoRecording; virtual; abstract;
         procedure SetRecordAudio(const aValue : Boolean); virtual; abstract;
         procedure SetPhotoResolution(const aValue : TNeoPhotoResolution); virtual; abstract;
         procedure SetVideoResolution(const aValue : TNeoVideoResolution); virtual; abstract;
         function  GetIsRecording                                     : Boolean;           virtual; abstract;
         procedure SetOnFocusResult (const aEvent : TProc<Boolean>);  virtual; abstract;
         procedure SetOnError       (const aEvent : TProc<String>);   virtual; abstract;
         procedure SetSubtitleElements(const aElements : TNeoSubtitleElements); virtual; abstract;

         { Preview renderizado via Skia (desktop fake camera) }
         function  SupportsSkiaPreview : Boolean; virtual;
         procedure PaintSkiaPreview(const aCanvas : ISkCanvas; aW, aH : Single); virtual;

         property  OnFrame : TNeoOnCameraFrame read FOnFrame write FOnFrame;

         { INeoNativeLifecycle }
         procedure LowMemory; virtual;
         procedure Pause; virtual;
         procedure Resume; virtual;
      end;

implementation

{ TNeoCameraProvider }

constructor TNeoCameraProvider.Create;
begin
Inherited;
FAspect         := TNeoCameraAspect.ca16x9;
FTargetRotation := TNeoCaptureRotation.crRotation0;
end;

destructor TNeoCameraProvider.Destroy;
begin
Inherited;
end;

procedure TNeoCameraProvider.SetTargetRotation(const aValue : TNeoCaptureRotation);
begin
FTargetRotation := aValue;
end;

function TNeoCameraProvider.GetTargetRotation : TNeoCaptureRotation;
begin
Result := FTargetRotation;
end;

class function TNeoCameraProvider.AspectRatioValue(const aAspect : TNeoCameraAspect) : Single;
begin
case aAspect of
   TNeoCameraAspect.ca9x16: Result := 9 / 16;
   TNeoCameraAspect.ca4x3:  Result := 4 / 3;
   TNeoCameraAspect.ca3x4:  Result := 3 / 4;
else
   Result := 16 / 9; { TNeoCameraAspect.ca16x9 }
end;
end;

class function TNeoCameraProvider.IsFourThreeFamily(const aAspect : TNeoCameraAspect) : Boolean;
begin
Result := aAspect in [TNeoCameraAspect.ca4x3, TNeoCameraAspect.ca3x4];
end;

class function TNeoCameraProvider.IsPortraitAspect(const aAspect : TNeoCameraAspect) : Boolean;
begin
Result := aAspect in [TNeoCameraAspect.ca9x16, TNeoCameraAspect.ca3x4];
end;

class procedure TNeoCameraProvider.PhotoTargetSize(const aAspect : TNeoCameraAspect;
   const aRes : TNeoPhotoResolution; out aW, aH : Integer);
var
   LTmp : Integer;
begin
if IsFourThreeFamily(aAspect) then
   case aRes of
      TNeoPhotoResolution.prLow_480p:    begin aW :=  640; aH :=  480; end;
      TNeoPhotoResolution.prMedium_720p: begin aW :=  960; aH :=  720; end;
      TNeoPhotoResolution.prUltra_4K,
      TNeoPhotoResolution.prMax:         begin aW := 2880; aH := 2160; end;
   else
      begin aW := 1440; aH := 1080; end; { TNeoPhotoResolution.prHigh_1080p }
   end
else
   case aRes of
      TNeoPhotoResolution.prLow_480p:    begin aW :=  854; aH :=  480; end;
      TNeoPhotoResolution.prMedium_720p: begin aW := 1280; aH :=  720; end;
      TNeoPhotoResolution.prUltra_4K,
      TNeoPhotoResolution.prMax:         begin aW := 3840; aH := 2160; end;
   else
      begin aW := 1920; aH := 1080; end; { TNeoPhotoResolution.prHigh_1080p / TNeoCameraAspect.ca16x9 }
   end;
if IsPortraitAspect(aAspect) then
   begin
   LTmp := aW;
   aW   := aH;
   aH   := LTmp;
   end;
end;

class function TNeoCameraProvider.FitPreviewRect(const aBounds : TRectF; const aAspect : TNeoCameraAspect) : TRectF;
var
   LBoundW, LBoundH, LRatio, LW, LH, LX, LY : Single;
begin
LBoundW := aBounds.Width;
LBoundH := aBounds.Height;
LRatio  := AspectRatioValue(aAspect);
if (LBoundW <= 0) or (LBoundH <= 0) or (LRatio <= 0) then
   Exit(aBounds);
if (LBoundW / LBoundH) > LRatio then
   begin
   LH := LBoundH;
   LW := LH * LRatio;
   end
else
   begin
   LW := LBoundW;
   LH := LW / LRatio;
   end;
LX := aBounds.Left + (LBoundW - LW) * 0.5;
LY := aBounds.Top  + (LBoundH - LH) * 0.5;
Result := RectF(LX, LY, LX + LW, LY + LH);
end;

class function TNeoCameraProvider.SnapRectToDevicePixels(const aRect : TRectF; const aScale : Single) : TRectF;
var
   LLeftPx, LTopPx, LRightPx, LBottomPx : Integer;
begin
{ Arredonda origem e canto oposto no mesmo grid de pixels — sem expandir
  assimetricamente (Floor/Ceil) que desalinha buraco vs view nativa. }
if (aScale <= 0) or aRect.IsEmpty then
   Exit(aRect);
LLeftPx   := Round(aRect.Left   * aScale);
LTopPx    := Round(aRect.Top    * aScale);
LRightPx  := Round(aRect.Right  * aScale);
LBottomPx := Round(aRect.Bottom * aScale);
if LRightPx <= LLeftPx then
   LRightPx := LLeftPx + 1;
if LBottomPx <= LTopPx then
   LBottomPx := LTopPx + 1;
Result := RectF(
   LLeftPx   / aScale,
   LTopPx    / aScale,
   LRightPx  / aScale,
   LBottomPx / aScale);
end;

class function TNeoCameraProvider.LayoutBurnOverlayRect(const aFrameW, aFrameH : Single;
   const aElem : TNeoSubtitleElement) : TRectF;
var
   LDestW, LDestH, LAspect, LPadL, LPadT, LPadR, LPadB, LAvailW, LAvailH, LX, LY, LRef : Single;
begin
if (aFrameW <= 0) or (aFrameH <= 0) then
   Exit(TRectF.Empty);

if aElem.StretchToFrame then
   Exit(RectF(0, 0, aFrameW, aFrameH));

if aElem.UseFrameLayout then
   begin
   if (aElem.W > 0) and (aElem.H > 0) then
      LAspect := aElem.H / aElem.W
   else if Assigned(aElem.SkImage) and (aElem.SkImage.Width > 0) then
      LAspect := aElem.SkImage.Height / aElem.SkImage.Width
   else
      LAspect := 1;

   { FrameScale = fração do menor lado do frame (orientação-agnóstico).
     Em retrato ≈ fração da largura; em paisagem evita overlay gigante
     (senão Scale*Width usaria o antigo Height do retrato). }
   LRef   := Min(aFrameW, aFrameH);
   LDestW := EnsureRange(aElem.FrameScale, 0.01, 1.0) * LRef;
   LDestH := LDestW * LAspect;
   LPadL  := EnsureRange(aElem.MarginL, 0, 1) * aFrameW;
   LPadT  := EnsureRange(aElem.MarginT, 0, 1) * aFrameH;
   LPadR  := EnsureRange(aElem.MarginR, 0, 1) * aFrameW;
   LPadB  := EnsureRange(aElem.MarginB, 0, 1) * aFrameH;
   LAvailW := Max(0, aFrameW - LPadL - LPadR);
   LAvailH := Max(0, aFrameH - LPadT - LPadB);
   if LDestW > LAvailW then
      begin
      LDestW := LAvailW;
      LDestH := LDestW * LAspect;
      end;
   if LDestH > LAvailH then
      begin
      LDestH := LAvailH;
      if LAspect > 0 then
         LDestW := LDestH / LAspect;
      end;

   case aElem.HorzAlign of
      TTextAlign.Trailing: LX := aFrameW - LPadR - LDestW;
      TTextAlign.Center:   LX := LPadL + (LAvailW - LDestW) * 0.5;
   else
      LX := LPadL;
   end;
   case aElem.VertAlign of
      TTextAlign.Trailing: LY := aFrameH - LPadB - LDestH;
      TTextAlign.Center:   LY := LPadT + (LAvailH - LDestH) * 0.5;
   else
      LY := LPadT;
   end;
   Result := RectF(LX, LY, LX + LDestW, LY + LDestH);
   Exit;
   end;

{ Legado: coordenadas em espaço virtual 1080x1920 }
LAspect := Max(aFrameW, aFrameH) / 1920;
LY := aElem.Y * LAspect;
if aElem.IsBottomGroup and (aFrameW > aFrameH) then
   LY := aFrameH - (aElem.H * LAspect) - ((1920 - aElem.Y - aElem.H) * LAspect);
Result := RectF(
   aElem.X * LAspect,
   LY,
   (aElem.X + aElem.W) * LAspect,
   LY + (aElem.H * LAspect));
end;

class function TNeoCameraProvider.ComposeBurnOverlay(
   const aElements : TNeoSubtitleElements;
   const aWidth, aHeight : Integer) : ISkImage;
var
   LSurface : ISkSurface;
   LCanvas  : ISkCanvas;
   LPaint   : ISkPaint;
   i        : Integer;
   LDest    : TRectF;
   LElem    : TNeoSubtitleElement;
begin
Result := nil;
if (aWidth <= 0) or (aHeight <= 0) or (Length(aElements) = 0) then
   Exit;
LSurface := TSkSurface.MakeRaster(aWidth, aHeight);
if LSurface = nil then
   Exit;
LCanvas := LSurface.Canvas;
LCanvas.Clear(TAlphaColors.Null);
LPaint := TSkPaint.Create;
LPaint.AntiAlias := True;
for i := 0 to High(aElements) do
   begin
   LElem := aElements[i];
   if LElem.ElementType <> TNeoSubtitleElementType.setGroupBitmap then
      Continue;
   if LElem.SkImage = nil then
      Continue;
   LDest := LayoutBurnOverlayRect(aWidth, aHeight, LElem);
   if (LDest.Width <= 0) or (LDest.Height <= 0) then
      Continue;
   LPaint.AlphaF := EnsureRange(LElem.Opacity, 0, 1);
   LCanvas.DrawImageRect(LElem.SkImage, LDest,
      TSkSamplingOptions.Create(TSkFilterMode.Linear, TSkMipmapMode.None), LPaint);
   end;
Result := LSurface.MakeImageSnapshot;
end;

class procedure TNeoCameraProvider.RemapOverlayLayoutForBurn(
   const aRot : TNeoCaptureRotation;
   var aHorz, aVert : TTextAlign; var aML, aMT, aMR, aMB : Single);
var
   LHorz, LVert : TTextAlign;
   LML, LMT, LMR, LMB : Single;

   function FlipAlign(const aAlign : TTextAlign) : TTextAlign;
   begin
   case aAlign of
      TTextAlign.Leading:  Result := TTextAlign.Trailing;
      TTextAlign.Trailing: Result := TTextAlign.Leading;
   else
      Result := TTextAlign.Center;
   end;
   end;

begin
LHorz := aHorz;
LVert := aVert;
LML := aML;
LMT := aMT;
LMR := aMR;
LMB := aMB;
case aRot of
   TNeoCaptureRotation.crRotation90:
      begin
      { CW 90: left→top, top→right, right→bottom, bottom→left }
      aHorz := FlipAlign(LVert); { top→right, bottom→left }
      aVert := LHorz;            { left→top, right→bottom }
      aML := LMB;
      aMT := LML;
      aMR := LMT;
      aMB := LMR;
      end;
   TNeoCaptureRotation.crRotation270:
      begin
      { CW 270 (= CCW 90): top→left, left→bottom, bottom→right, right→top }
      aHorz := LVert;            { top→left, bottom→right }
      aVert := FlipAlign(LHorz); { left→bottom, right→top }
      aML := LMT;
      aMT := LMR;
      aMR := LMB;
      aMB := LML;
      end;
   TNeoCaptureRotation.crRotation180:
      begin
      aHorz := FlipAlign(LHorz);
      aVert := FlipAlign(LVert);
      aML := LMR;
      aMT := LMB;
      aMR := LML;
      aMB := LMT;
      end;
else
   { TNeoCaptureRotation.crRotation0: inalterado }
end;
end;

class function TNeoCameraProvider.RotateSkImageForBurn(const aSrc : ISkImage;
   const aDegrees : Integer) : ISkImage;
var
   LDeg, LW, LH, LOutW, LOutH : Integer;
   LSurf   : ISkSurface;
   LCanvas : ISkCanvas;
begin
Result := aSrc;
if aSrc = nil then
   Exit;
LDeg := aDegrees mod 360;
if LDeg < 0 then
   Inc(LDeg, 360);
if LDeg = 0 then
   Exit;
LW := aSrc.Width;
LH := aSrc.Height;
if (LW <= 0) or (LH <= 0) then
   Exit;
if (LDeg = 90) or (LDeg = 270) then
   begin
   LOutW := LH;
   LOutH := LW;
   end
else
   begin
   LOutW := LW;
   LOutH := LH;
   end;
LSurf := TSkSurface.MakeRaster(LOutW, LOutH);
if LSurf = nil then
   Exit;
LCanvas := LSurf.Canvas;
LCanvas.Clear(TAlphaColors.Null);
case LDeg of
   90:
      begin
      LCanvas.Translate(LOutW, 0);
      LCanvas.Rotate(90);
      end;
   180:
      begin
      LCanvas.Translate(LOutW, LOutH);
      LCanvas.Rotate(180);
      end;
   270:
      begin
      LCanvas.Translate(0, LOutH);
      LCanvas.Rotate(270);
      end;
else
   begin
   Result := aSrc;
   Exit;
   end;
end;
LCanvas.DrawImage(aSrc, 0, 0,
   TSkSamplingOptions.Create(TSkFilterMode.Linear, TSkMipmapMode.None));
Result := LSurf.MakeImageSnapshot;
end;

procedure TNeoCameraProvider.AspectChanged;
begin
end;

procedure TNeoCameraProvider.SetAspect(const aValue : TNeoCameraAspect);
begin
if FAspect = aValue then Exit;
FAspect := aValue;
AspectChanged;
end;

function TNeoCameraProvider.GetAspect : TNeoCameraAspect;
begin
Result := FAspect;
end;

function TNeoCameraProvider.QueryInterface(const IID : TGUID; out Obj) : HResult;
begin
If GetInterface(IID, Obj) Then Result := 0 Else Result := HResult($80004002);
end;

procedure TNeoCameraProvider.LowMemory; begin End;
procedure TNeoCameraProvider.Pause;     begin End;
procedure TNeoCameraProvider.Resume;    begin End;

function TNeoCameraProvider._AddRef : Integer;
begin
Result := -1;
end;

function TNeoCameraProvider._Release : Integer;
begin
Result := -1;
end;

function TNeoCameraProvider.SupportsSkiaPreview : Boolean;
begin
Result := False;
end;

procedure TNeoCameraProvider.PaintSkiaPreview(const aCanvas : ISkCanvas; aW, aH : Single);
begin
end;

end.
