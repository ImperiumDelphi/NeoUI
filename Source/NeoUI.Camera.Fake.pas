unit NeoUI.Camera.Fake;

{ Câmera simulada para desenvolvimento/testes em Windows.
  Preview Skia + foto com burn-in + gravação fake (MJPEG AVI) com overlay
  quadro a quadro — para exercitar a UI do app antes de Android/iOS. }

interface

uses
   System.SysUtils,
   System.Types,
   System.Classes,
   System.UITypes,
   System.Math,
   System.IOUtils,
   System.Generics.Collections,
   System.Skia,
   FMX.Skia,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Camera.Provider,
   NeoUI.MediaPaths;

type
   TNeoFakeCameraProvider = class(TNeoCameraProvider)
   private
      FControl           : TNeoCoreControl;
      FActive            : Boolean;
      FIsRecording       : Boolean;
      FRecordAudio       : Boolean;
      FFacing            : TNeoCameraFacing;
      FFlashMode         : TNeoFlashMode;
      FTorch             : Boolean;
      FZoomRatio         : Single;
      FPhotoResolution   : TNeoPhotoResolution;
      FVideoResolution   : TNeoVideoResolution;
      FSubtitleElements  : TNeoSubtitleElements;
      FSubtitlePaint     : ISkPaint;
      FOnVideoSaved      : TProc<String, Boolean>;
      FVideoPath         : String;
      FAnimTimer         : TTimer;
      FRecordTimer       : TTimer;
      FPhase             : Single;
      FVideoFrames       : TList<TBytes>;
      FVideoW            : Integer;
      FVideoH            : Integer;
      procedure OnAnimTimer(Sender : TObject);
      procedure OnRecordTimer(Sender : TObject);
      procedure RequestRepaint;
      procedure ResolvePhotoSize(out aW, aH : Integer);
      procedure ResolveVideoSize(out aW, aH : Integer);
      procedure RenderScene(const aCanvas : ISkCanvas; aW, aH : Single);
      procedure DrawSubtitleOverlay(const aCanvas : ISkCanvas; aW, aH : Single);
      function  SkiaToBitmap(aSurface : ISkSurface; aW, aH : Integer) : FMX.Graphics.TBitmap;
      function  CaptureFrameJpeg : TBytes;
      procedure ClearVideoFrames;
      function  WriteFakeVideoFile(const aPath : String) : Boolean;
   public
      constructor Create; override;
      destructor  Destroy; override;

      procedure Setup(const aControl : TNeoCoreControl); override;
      procedure UpdateBounds(const aRect : TRectF; const aScale : Single); override;

      procedure SetActive(const aValue : Boolean); override;
      function  GetActive : Boolean; override;

      procedure SetTorch(const aValue : Boolean); override;
      function  GetTorch : Boolean; override;
      procedure SetFlashMode(const aValue : TNeoFlashMode); override;
      function  GetFlashMode : TNeoFlashMode; override;
      procedure SetFacing(const aValue : TNeoCameraFacing); override;
      function  GetFacing : TNeoCameraFacing; override;
      procedure SetZoomRatio(const aValue : Single); override;
      function  GetZoomRatio : Single; override;
      function  GetNativeView : IInterface; override;
      procedure FocusAt(const aX, aY : Single); override;
      procedure TakePhoto(const aOnResult : TProc<FMX.Graphics.TBitmap>); override;
      procedure PlayShutterSound; override;

      procedure SetWhiteBalance(const aValue : TNeoWhiteBalance); override;
      function  GetWhiteBalance : TNeoWhiteBalance; override;
      procedure SetExposureCompensation(const aValue : Single); override;
      function  GetExposureRange : TNeoExposureRange; override;

      procedure StartVideoRecording(const aFilePath : String; aOnResult : TProc<String, Boolean>); override;
      procedure StopVideoRecording; override;
      procedure SetRecordAudio(const aValue : Boolean); override;
      procedure SetPhotoResolution(const aValue : TNeoPhotoResolution); override;
      procedure SetVideoResolution(const aValue : TNeoVideoResolution); override;
      function  GetIsRecording : Boolean; override;
      procedure SetOnFocusResult(const aEvent : TProc<Boolean>); override;
      procedure SetOnError(const aEvent : TProc<String>); override;
      procedure SetSubtitleElements(const aElements : TNeoSubtitleElements); override;
      procedure AspectChanged; override;

      function  SupportsSkiaPreview : Boolean; override;
      procedure PaintSkiaPreview(const aCanvas : ISkCanvas; aW, aH : Single); override;
   end;

implementation

const
   FAKE_VIDEO_FPS        = 5;
   FAKE_VIDEO_MAX_FRAMES = 150; { ~30 s }

{ TNeoFakeCameraProvider }

constructor TNeoFakeCameraProvider.Create;
begin
inherited;
FFacing          := TNeoCameraFacing.cfBack;
FFlashMode       := TNeoFlashMode.fmAuto;
FZoomRatio       := 1.0;
FPhotoResolution := TNeoPhotoResolution.prHigh_1080p;
FVideoResolution := TNeoVideoResolution.vrFullHD_1080p;
FSubtitlePaint   := TSkPaint.Create;
FSubtitlePaint.AntiAlias := True;
FVideoFrames     := TList<TBytes>.Create;
FAnimTimer       := TTimer.Create(nil);
FAnimTimer.Interval := 33;
FAnimTimer.OnTimer  := OnAnimTimer;
FRecordTimer     := TTimer.Create(nil);
FRecordTimer.Interval := 1000 div FAKE_VIDEO_FPS;
FRecordTimer.OnTimer  := OnRecordTimer;
FRecordTimer.Enabled  := False;
end;

destructor TNeoFakeCameraProvider.Destroy;
begin
FRecordTimer.Enabled := False;
FRecordTimer.Free;
FAnimTimer.Free;
ClearVideoFrames;
FVideoFrames.Free;
inherited;
end;

procedure TNeoFakeCameraProvider.ClearVideoFrames;
begin
if FVideoFrames <> nil then
   FVideoFrames.Clear;
end;

procedure TNeoFakeCameraProvider.RequestRepaint;
begin
if Assigned(FControl) then
   FControl.InvalidateControl;
end;

procedure TNeoFakeCameraProvider.OnAnimTimer(Sender : TObject);
begin
FPhase := FPhase + 0.02;
if FPhase > 1000 then
   FPhase := 0;
RequestRepaint;
end;

procedure TNeoFakeCameraProvider.OnRecordTimer(Sender : TObject);
var
   LJpeg : TBytes;
begin
if not FIsRecording then
   Exit;
if FVideoFrames.Count >= FAKE_VIDEO_MAX_FRAMES then
   Exit;
LJpeg := CaptureFrameJpeg;
if Length(LJpeg) > 0 then
   FVideoFrames.Add(LJpeg);
end;

procedure TNeoFakeCameraProvider.Setup(const aControl : TNeoCoreControl);
begin
FControl := aControl;
end;

procedure TNeoFakeCameraProvider.UpdateBounds(const aRect : TRectF; const aScale : Single);
begin
RequestRepaint;
end;

procedure TNeoFakeCameraProvider.SetActive(const aValue : Boolean);
begin
if FActive = aValue then Exit;
FActive := aValue;
FAnimTimer.Enabled := aValue;
if not aValue then
   begin
   FRecordTimer.Enabled := False;
   if FIsRecording then
      begin
      FIsRecording := False;
      ClearVideoFrames;
      end;
   end;
RequestRepaint;
end;

function TNeoFakeCameraProvider.GetActive : Boolean;
begin
Result := FActive;
end;

procedure TNeoFakeCameraProvider.SetTorch(const aValue : Boolean);
begin
FTorch := aValue;
end;

function TNeoFakeCameraProvider.GetTorch : Boolean;
begin
Result := FTorch;
end;

procedure TNeoFakeCameraProvider.SetFlashMode(const aValue : TNeoFlashMode);
begin
FFlashMode := aValue;
end;

function TNeoFakeCameraProvider.GetFlashMode : TNeoFlashMode;
begin
Result := FFlashMode;
end;

procedure TNeoFakeCameraProvider.SetFacing(const aValue : TNeoCameraFacing);
begin
FFacing := aValue;
RequestRepaint;
end;

function TNeoFakeCameraProvider.GetFacing : TNeoCameraFacing;
begin
Result := FFacing;
end;

procedure TNeoFakeCameraProvider.SetZoomRatio(const aValue : Single);
begin
FZoomRatio := Max(1.0, aValue);
RequestRepaint;
end;

function TNeoFakeCameraProvider.GetZoomRatio : Single;
begin
Result := FZoomRatio;
end;

function TNeoFakeCameraProvider.GetNativeView : IInterface;
begin
Result := nil;
end;

procedure TNeoFakeCameraProvider.FocusAt(const aX, aY : Single);
begin
if Assigned(FOnFocusResult) then
   TThread.Queue(nil, procedure begin FOnFocusResult(True); end);
end;

procedure TNeoFakeCameraProvider.PlayShutterSound;
begin
end;

procedure TNeoFakeCameraProvider.SetWhiteBalance(const aValue : TNeoWhiteBalance);
begin
end;

function TNeoFakeCameraProvider.GetWhiteBalance : TNeoWhiteBalance;
begin
Result := TNeoWhiteBalance.wbAuto;
end;

procedure TNeoFakeCameraProvider.SetExposureCompensation(const aValue : Single);
begin
end;

function TNeoFakeCameraProvider.GetExposureRange : TNeoExposureRange;
begin
Result.Min     := -2;
Result.Max     :=  2;
Result.Current :=  0;
end;

procedure TNeoFakeCameraProvider.SetRecordAudio(const aValue : Boolean);
begin
FRecordAudio := aValue;
end;

procedure TNeoFakeCameraProvider.SetPhotoResolution(const aValue : TNeoPhotoResolution);
begin
FPhotoResolution := aValue;
end;

procedure TNeoFakeCameraProvider.SetVideoResolution(const aValue : TNeoVideoResolution);
begin
FVideoResolution := aValue;
end;

procedure TNeoFakeCameraProvider.SetOnFocusResult(const aEvent : TProc<Boolean>);
begin
FOnFocusResult := aEvent;
end;

procedure TNeoFakeCameraProvider.SetOnError(const aEvent : TProc<String>);
begin
FOnError := aEvent;
end;

procedure TNeoFakeCameraProvider.SetSubtitleElements(const aElements : TNeoSubtitleElements);
begin
FSubtitleElements := Copy(aElements);
RequestRepaint;
end;

procedure TNeoFakeCameraProvider.AspectChanged;
begin
inherited;
RequestRepaint;
end;

function TNeoFakeCameraProvider.GetIsRecording : Boolean;
begin
Result := FIsRecording;
end;

procedure TNeoFakeCameraProvider.ResolveVideoSize(out aW, aH : Integer);
begin
{ Resolução moderada para o fake (UI/burn-in), independente do preset real. }
case FVideoResolution of
   TNeoVideoResolution.vrSD_480p:   begin aW := 854;  aH := 480; end;
   TNeoVideoResolution.vrHD_720p:   begin aW := 1280; aH := 720; end;
   TNeoVideoResolution.vrUHD_4K,
   TNeoVideoResolution.vrMax:       begin aW := 1280; aH := 720; end; { limita no fake }
else
   begin aW := 1280; aH := 720; end;
end;
{ Portrait do app (NeoRoute locked). }
if aW > aH then
   begin
   aW := 720;
   aH := 1280;
   end;
FVideoW := aW;
FVideoH := aH;
end;

procedure TNeoFakeCameraProvider.StartVideoRecording(const aFilePath : String; aOnResult : TProc<String, Boolean>);
var
   LFirst : TBytes;
begin
if FIsRecording then
   Exit;

FOnVideoSaved := aOnResult;
FVideoPath    := aFilePath;
ClearVideoFrames;
ResolveVideoSize(FVideoW, FVideoH);

{ Primeiro frame imediato (com burn-in atual). }
LFirst := CaptureFrameJpeg;
if Length(LFirst) > 0 then
   FVideoFrames.Add(LFirst);

FIsRecording := True;
FRecordTimer.Enabled := True;
RequestRepaint;
end;

procedure TNeoFakeCameraProvider.StopVideoRecording;
var
   LPath    : String;
   LOk      : Boolean;
   LOnSaved : TProc<String, Boolean>;
   LJpeg    : TBytes;
begin
if not FIsRecording then
   Exit;

FRecordTimer.Enabled := False;
FIsRecording := False;
RequestRepaint;

if FVideoFrames.Count = 0 then
   begin
   LJpeg := CaptureFrameJpeg;
   if Length(LJpeg) > 0 then
      FVideoFrames.Add(LJpeg);
   end;

LPath := FVideoPath;
if LPath = '' then
   LPath := TPath.Combine(TPath.GetTempPath, 'NeoUI_fake_' + FormatDateTime('hhnnsszzz', Now) + '.avi');

LOk := WriteFakeVideoFile(LPath);
If LOk And (FVideoFrames.Count > 0) Then
   TNeoMediaPaths.SaveJpegBytes(FVideoFrames[0], TNeoMediaPaths.VideoThumbPath(LPath));
LOnSaved := FOnVideoSaved;
ClearVideoFrames;

if Assigned(LOnSaved) then
   TThread.Queue(nil,
      procedure
      begin
      LOnSaved(LPath, LOk and TFile.Exists(LPath));
      end);
end;

function TNeoFakeCameraProvider.CaptureFrameJpeg : TBytes;
var
   LSurf   : ISkSurface;
   LInfo   : TSkImageInfo;
   LBmp    : FMX.Graphics.TBitmap;
   LStream : TMemoryStream;
   LParams : TBitmapCodecSaveParams;
   LTemp   : String;
   W, H    : Integer;
begin
SetLength(Result, 0);
W := FVideoW;
H := FVideoH;
if (W <= 0) or (H <= 0) then
   ResolveVideoSize(W, H);

LInfo := TSkImageInfo.Create(W, H, TSkColorType.BGRA8888, TSkAlphaType.Premul);
LSurf := TSkSurface.MakeRaster(LInfo);
if LSurf = nil then
   Exit;

RenderScene(LSurf.Canvas, W, H);
DrawSubtitleOverlay(LSurf.Canvas, W, H);
LSurf.Flush;
LBmp := SkiaToBitmap(LSurf, W, H);
if LBmp = nil then
   Exit;
try
   case FTargetRotation of
      TNeoCaptureRotation.crRotation90,
      TNeoCaptureRotation.crRotation270:
         LBmp.Rotate(90);
      TNeoCaptureRotation.crRotation180:
         LBmp.Rotate(180);
   end;

   { SaveToStream(TStream) só — JPEG via SaveToFile + leitura. }
   LTemp := TPath.Combine(TPath.GetTempPath, 'neoui_fake_' + TGUID.NewGuid.ToString + '.jpg');
   try
      LParams.Quality := 70;
      LBmp.SaveToFile(LTemp, @LParams);
      LStream := TMemoryStream.Create;
      try
         LStream.LoadFromFile(LTemp);
         SetLength(Result, LStream.Size);
         if LStream.Size > 0 then
            begin
            LStream.Position := 0;
            LStream.ReadBuffer(Result[0], LStream.Size);
            end;
      finally
         LStream.Free;
      end;
   finally
      if TFile.Exists(LTemp) then
         TFile.Delete(LTemp);
   end;
finally
   LBmp.Free;
end;
end;

function TNeoFakeCameraProvider.WriteFakeVideoFile(const aPath : String) : Boolean;
var
   LStream      : TFileStream;
   I            : Integer;
   LMovSize     : UInt32;
   LFileSize    : UInt32;
   LHdrlSize    : UInt32;
   LStrlSize    : UInt32;
   LIdxSize     : UInt32;
   LMicroSec    : UInt32;
   LMaxBytes    : UInt32;
   LTotalFrames : UInt32;
   LOffsets     : TArray<UInt32>;
   LMoviFccPos  : Int64;
   LPad         : Byte;
   LDir         : String;

   procedure WFourCC(const aCode : AnsiString);
   var
      B : TBytes;
   begin
   SetLength(B, 4);
   B[0] := Byte(aCode[1]);
   B[1] := Byte(aCode[2]);
   B[2] := Byte(aCode[3]);
   B[3] := Byte(aCode[4]);
   LStream.WriteBuffer(B[0], 4);
   end;

   procedure WU32(const aValue : UInt32);
   begin
   LStream.WriteBuffer(aValue, SizeOf(aValue));
   end;

   procedure WU16(const aValue : UInt16);
   begin
   LStream.WriteBuffer(aValue, SizeOf(aValue));
   end;

begin
Result := False;
if FVideoFrames.Count = 0 then
   Exit;

LDir := TPath.GetDirectoryName(aPath);
if LDir <> '' then
   ForceDirectories(LDir);

LTotalFrames := UInt32(FVideoFrames.Count);
LMicroSec    := UInt32(Round(1000000 / FAKE_VIDEO_FPS));
LMaxBytes    := 0;
for I := 0 to FVideoFrames.Count - 1 do
   if UInt32(Length(FVideoFrames[I])) > LMaxBytes then
      LMaxBytes := UInt32(Length(FVideoFrames[I]));

LMovSize := 4;
for I := 0 to FVideoFrames.Count - 1 do
   begin
   LMovSize := LMovSize + 8 + UInt32(Length(FVideoFrames[I]));
   if (Length(FVideoFrames[I]) and 1) <> 0 then
      Inc(LMovSize);
   end;

LStrlSize := 4 + 8 + 56 + 8 + 40;
LHdrlSize := 4 + 8 + 56 + 8 + LStrlSize;
LIdxSize  := LTotalFrames * 16;
LFileSize := 4 + 8 + LHdrlSize + 8 + LMovSize + 8 + LIdxSize;

try
   LStream := TFileStream.Create(aPath, fmCreate);
except
   Exit;
end;

try
   WFourCC('RIFF'); WU32(LFileSize); WFourCC('AVI ');
   WFourCC('LIST'); WU32(LHdrlSize); WFourCC('hdrl');
   WFourCC('avih'); WU32(56);
   WU32(LMicroSec);
   WU32(LMaxBytes * FAKE_VIDEO_FPS);
   WU32(0);
   WU32($110);
   WU32(LTotalFrames);
   WU32(0);
   WU32(1);
   WU32(LMaxBytes);
   WU32(UInt32(FVideoW));
   WU32(UInt32(FVideoH));
   WU32(0); WU32(0); WU32(0); WU32(0);

   WFourCC('LIST'); WU32(LStrlSize); WFourCC('strl');
   WFourCC('strh'); WU32(56);
   WFourCC('vids'); WFourCC('MJPG');
   WU32(0); WU16(0); WU16(0);
   WU32(0); WU32(1); WU32(FAKE_VIDEO_FPS);
   WU32(0); WU32(LTotalFrames); WU32(LMaxBytes); WU32(10000); WU32(0);
   WU16(0); WU16(0); WU16(UInt16(FVideoW)); WU16(UInt16(FVideoH));

   WFourCC('strf'); WU32(40);
   WU32(40);
   WU32(UInt32(FVideoW));
   WU32(UInt32(FVideoH));
   WU16(1); WU16(24);
   WFourCC('MJPG');
   WU32(UInt32(FVideoW * FVideoH * 3));
   WU32(0); WU32(0); WU32(0); WU32(0);

   WFourCC('LIST'); WU32(LMovSize);
   LMoviFccPos := LStream.Position;
   WFourCC('movi');

   SetLength(LOffsets, FVideoFrames.Count);
   for I := 0 to FVideoFrames.Count - 1 do
      begin
      LOffsets[I] := UInt32(LStream.Position - LMoviFccPos);
      WFourCC('00dc');
      WU32(UInt32(Length(FVideoFrames[I])));
      if Length(FVideoFrames[I]) > 0 then
         LStream.WriteBuffer(FVideoFrames[I][0], Length(FVideoFrames[I]));
      if (Length(FVideoFrames[I]) and 1) <> 0 then
         begin
         LPad := 0;
         LStream.WriteBuffer(LPad, 1);
         end;
      end;

   WFourCC('idx1');
   WU32(LIdxSize);
   for I := 0 to FVideoFrames.Count - 1 do
      begin
      WFourCC('00dc');
      WU32($10);
      WU32(LOffsets[I]);
      WU32(UInt32(Length(FVideoFrames[I])));
      end;

   Result := True;
finally
   LStream.Free;
end;
end;

procedure TNeoFakeCameraProvider.ResolvePhotoSize(out aW, aH : Integer);
begin
TNeoCameraProvider.PhotoTargetSize(FAspect, FPhotoResolution, aW, aH);
end;

procedure TNeoFakeCameraProvider.RenderScene(const aCanvas : ISkCanvas; aW, aH : Single);
var
   LPaint   : ISkPaint;
   LText    : ISkPaint;
   LFont    : ISkFont;
   LSkyRect : TRectF;
   LRoadRect: TRectF;
   LLineY   : Single;
   I        : Integer;
   LLabel   : String;
begin
aCanvas.Clear($FF1A2634);

{ Céu }
LPaint := TSkPaint.Create;
LPaint.Color := $FF2E4A62;
LSkyRect := RectF(0, 0, aW, aH * 0.55);
aCanvas.DrawRect(LSkyRect, LPaint);

{ Faixa central animada (simula movimento na rodovia) }
LPaint.Color := $FF3D5C45;
LRoadRect := RectF(0, aH * 0.55, aW, aH);
aCanvas.DrawRect(LRoadRect, LPaint);

LPaint.Color := $FF6A6A6A;
LPaint.StrokeWidth := aH * 0.08;
LPaint.Style := TSkPaintStyle.Stroke;
aCanvas.DrawLine(aW * 0.35, aH * 0.55, aW * 0.2, aH, LPaint);
aCanvas.DrawLine(aW * 0.65, aH * 0.55, aW * 0.8, aH, LPaint);

LPaint.Style := TSkPaintStyle.Fill;
LPaint.Color := $FFFFEB3B;
for I := 0 to 5 do
   begin
   LLineY := aH * 0.58 + Frac(I * 0.18 + FPhase) * (aH * 0.38);
   aCanvas.DrawRect(RectF(
      aW * (0.5 - 0.02 - 0.02 * ((LLineY - aH * 0.55) / (aH * 0.45))),
      LLineY,
      aW * (0.5 + 0.02 + 0.02 * ((LLineY - aH * 0.55) / (aH * 0.45))),
      LLineY + aH * (0.015 + 0.03 * ((LLineY - aH * 0.55) / (aH * 0.45)))), LPaint);
   end;

LPaint.Color := $55FFFFFF;
aCanvas.DrawCircle(aW * 0.5, aH * 0.42, Min(aW, aH) * 0.08, LPaint);

LText := TSkPaint.Create;
LText.AntiAlias := True;
LText.Color := $AAFFFFFF;
LFont := TSkFont.Create(TSkTypeface.MakeDefault, Max(12, aH * 0.028));
LLabel := 'FAKE CAMERA';
if FFacing = TNeoCameraFacing.cfFront then
   LLabel := LLabel + ' (FRONT)';
if FIsRecording then
   LLabel := LLabel + '  REC';
aCanvas.DrawSimpleText(LLabel, aW * 0.04, aH * 0.06, LFont, LText);

LFont.Size := Max(10, aH * 0.022);
aCanvas.DrawSimpleText(FormatDateTime('hh:nn:ss', Now), aW * 0.04, aH * 0.10, LFont, LText);
end;

procedure TNeoFakeCameraProvider.DrawSubtitleOverlay(const aCanvas : ISkCanvas; aW, aH : Single);
var
   I        : Integer;
   LElement : TNeoSubtitleElement;
   LRect    : TRectF;
begin
if Length(FSubtitleElements) = 0 then Exit;

for I := 0 to High(FSubtitleElements) do
   begin
   LElement := FSubtitleElements[I];
   if (LElement.ElementType <> TNeoSubtitleElementType.setGroupBitmap) or (LElement.SkImage = nil) then
      Continue;
   LRect := TNeoCameraProvider.LayoutBurnOverlayRect(aW, aH, LElement);
   if (LRect.Width <= 0) or (LRect.Height <= 0) then
      Continue;
   FSubtitlePaint.Reset;
   FSubtitlePaint.AntiAlias := True;
   FSubtitlePaint.AlphaF := EnsureRange(LElement.Opacity, 0, 1);
   aCanvas.DrawImageRect(LElement.SkImage, LRect, TSkSamplingOptions.Medium, FSubtitlePaint);
   end;
end;

function TNeoFakeCameraProvider.SkiaToBitmap(aSurface : ISkSurface; aW, aH : Integer) : FMX.Graphics.TBitmap;
var
   LImg : ISkImage;
begin
Result := FMX.Graphics.TBitmap.Create(aW, aH);
LImg := aSurface.MakeImageSnapshot;
if LImg = nil then
   Exit;
Result.SkiaDraw(
   procedure(const aCanvas : ISkCanvas)
   begin
   aCanvas.DrawImage(LImg, 0, 0, TSkSamplingOptions.Create(TSkFilterMode.Linear, TSkMipmapMode.None));
   end,
   True);
end;

function TNeoFakeCameraProvider.SupportsSkiaPreview : Boolean;
begin
Result := True;
end;

procedure TNeoFakeCameraProvider.PaintSkiaPreview(const aCanvas : ISkCanvas; aW, aH : Single);
begin
if not FActive then Exit;
RenderScene(aCanvas, aW, aH);
end;

procedure TNeoFakeCameraProvider.TakePhoto(const aOnResult : TProc<FMX.Graphics.TBitmap>);
var
   LW, LH : Integer;
   LSurf  : ISkSurface;
   LInfo  : TSkImageInfo;
   LBmp   : FMX.Graphics.TBitmap;
begin
ResolvePhotoSize(LW, LH);
LInfo := TSkImageInfo.Create(LW, LH, TSkColorType.BGRA8888, TSkAlphaType.Premul);
LSurf := TSkSurface.MakeRaster(LInfo);
if LSurf = nil then
   begin
   if Assigned(aOnResult) then
      TThread.Queue(nil, procedure begin aOnResult(nil); end);
   Exit;
   end;

RenderScene(LSurf.Canvas, LW, LH);
DrawSubtitleOverlay(LSurf.Canvas, LW, LH);
LSurf.Flush;
LBmp := SkiaToBitmap(LSurf, LW, LH);
if LBmp <> nil then
   case FTargetRotation of
      TNeoCaptureRotation.crRotation90,
      TNeoCaptureRotation.crRotation270:
         LBmp.Rotate(90);
      TNeoCaptureRotation.crRotation180:
         LBmp.Rotate(180);
   end;

if Assigned(aOnResult) then
   TThread.Queue(nil, procedure begin aOnResult(LBmp); end);
end;

end.
