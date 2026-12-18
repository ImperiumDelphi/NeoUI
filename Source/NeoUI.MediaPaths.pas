unit NeoUI.MediaPaths;

{ Paths e extração de thumbnail de vídeo (companion *_thumb.jpg). }

interface

uses
   System.SysUtils,
   System.Classes,
   System.IOUtils,
   System.Types,
   System.Math,
   System.UITypes,
   FMX.Graphics,
   System.Skia;

const
   CNeoVideoThumbMaxSide = 720;
   CNeoVideoThumbJpegQuality = 80;
   CNeoAudioWavePlaceholderSize = 512;

type
   TNeoMediaPaths = class
   public
      class function VideoThumbPath(const aVideoPath : String) : String; static;
      { Extrai frame ~100–300ms e grava JPEG em aThumbPath. False se falhar. }
      class function ExtractVideoThumbnail(const aVideoPath, aThumbPath : String) : Boolean; static;
      { Retorna path do thumb existente, ou extrai sob demanda. '' se falhar. }
      class function EnsureVideoThumbnail(const aVideoPath : String) : String; static;
      { Copia companion *_thumb.jpg do vídeo origem, ou extrai no destino. }
      class procedure EnsureVideoThumbnailForCopy(const aSourceVideo, aDestVideo : String); static;
      class function SaveSkImageAsJpeg(const aImage : ISkImage; const aPath : String;
         const aMaxSide : Integer = CNeoVideoThumbMaxSide;
         const aQuality : Integer = CNeoVideoThumbJpegQuality) : Boolean; static;
      class function SaveJpegBytes(const aJpeg : TBytes; const aPath : String) : Boolean; static;
      { Placeholder de ondas (mesmo visual do carousel de áudio). }
      class function EnsureAudioWaveImage : ISkImage; static;
      class function AudioWavePlaceholderPath : String; static;
   end;

implementation

{$IFDEF ANDROID}
uses
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Media,
   Androidapi.Helpers;
{$ENDIF}
{$IFDEF IOS}
uses
   Macapi.ObjectiveC,
   Macapi.Helpers,
   Macapi.ObjCRuntime,
   iOSapi.Foundation,
   iOSapi.UIKit,
   iOSapi.CoreGraphics,
   iOSapi.CoreMedia,
   iOSapi.AVFoundation;
{$ENDIF}

class function TNeoMediaPaths.VideoThumbPath(const aVideoPath : String) : String;
begin
If aVideoPath = '' Then
   Exit('');
Result := ChangeFileExt(aVideoPath, '') + '_thumb.jpg';
end;

class function TNeoMediaPaths.EnsureVideoThumbnail(const aVideoPath : String) : String;
begin
Result := '';
If (aVideoPath = '') Or (not TFile.Exists(aVideoPath)) Then
   Exit;
Result := VideoThumbPath(aVideoPath);
If TFile.Exists(Result) Then
   Exit;
If ExtractVideoThumbnail(aVideoPath, Result) And TFile.Exists(Result) Then
   Exit;
Result := '';
end;

class procedure TNeoMediaPaths.EnsureVideoThumbnailForCopy(
   const aSourceVideo, aDestVideo : String);
var
   LSrcThumb : String;
   LDstThumb : String;
begin
If (aDestVideo = '') Or (not TFile.Exists(aDestVideo)) Then
   Exit;
LDstThumb := VideoThumbPath(aDestVideo);
If TFile.Exists(LDstThumb) Then
   Exit;
LSrcThumb := VideoThumbPath(aSourceVideo);
If (LSrcThumb <> '') And TFile.Exists(LSrcThumb) Then
   begin
   Try
      TDirectory.CreateDirectory(ExtractFilePath(LDstThumb));
      TFile.Copy(LSrcThumb, LDstThumb, True);
   Except
   End;
   If TFile.Exists(LDstThumb) Then
      Exit;
   end;
ExtractVideoThumbnail(aDestVideo, LDstThumb);
end;

class function TNeoMediaPaths.EnsureAudioWaveImage : ISkImage;
var
   LSurf   : ISkSurface;
   LInfo   : TSkImageInfo;
   LCanvas : ISkCanvas;
   LPaint  : ISkPaint;
   I       : Integer;
   LN      : Integer;
   LW      : Single;
   LGap    : Single;
   LX      : Single;
   LHgt    : Single;
   LMaxH   : Single;
   LCy     : Single;
   LHeights: TArray<Single>;
begin
Result := nil;
LInfo := TSkImageInfo.Create(CNeoAudioWavePlaceholderSize, CNeoAudioWavePlaceholderSize,
   TSkColorType.BGRA8888, TSkAlphaType.Premul);
LSurf := TSkSurface.MakeRaster(LInfo);
If LSurf = nil Then Exit;
LCanvas := LSurf.Canvas;
LCanvas.Clear(TAlphaColors.White);
LPaint := TSkPaint.Create;
LPaint.AntiAlias := True;
LPaint.Color := $FFE65100;
LN := 24;
SetLength(LHeights, LN);
{ Perfil estilo podcast (barras suaves) — mesmo do carousel. }
For I := 0 To LN - 1 Do
   LHeights[I] := 0.25 + 0.55 * Abs(Sin(I * 0.55)) + 0.2 * Abs(Sin(I * 1.3));
LGap := 6;
LW := (CNeoAudioWavePlaceholderSize - (LN + 1) * LGap) / LN;
LMaxH := CNeoAudioWavePlaceholderSize * 0.55;
LCy := CNeoAudioWavePlaceholderSize * 0.5;
For I := 0 To LN - 1 Do
   begin
   LHgt := LMaxH * LHeights[I];
   LX := LGap + I * (LW + LGap);
   LCanvas.DrawRoundRect(
      RectF(LX, LCy - LHgt * 0.5, LX + LW, LCy + LHgt * 0.5),
      LW * 0.45, LW * 0.45, LPaint);
   end;
Result := LSurf.MakeImageSnapshot;
end;

class function TNeoMediaPaths.AudioWavePlaceholderPath : String;
var
   LImg : ISkImage;
begin
Result := TPath.Combine(TPath.GetTempPath, 'NeoRoute', 'neo_audio_wave.jpg');
If TFile.Exists(Result) Then Exit;
LImg := EnsureAudioWaveImage;
If LImg = nil Then
   begin
   Result := '';
   Exit;
   end;
If not SaveSkImageAsJpeg(LImg, Result, CNeoAudioWavePlaceholderSize, CNeoVideoThumbJpegQuality) Then
   Result := '';
end;

class function TNeoMediaPaths.SaveJpegBytes(const aJpeg : TBytes; const aPath : String) : Boolean;
begin
Result := False;
If (aPath = '') Or (Length(aJpeg) = 0) Then Exit;
Try
   TDirectory.CreateDirectory(ExtractFilePath(aPath));
   TFile.WriteAllBytes(aPath, aJpeg);
   Result := TFile.Exists(aPath);
Except
   Result := False;
End;
end;

class function TNeoMediaPaths.SaveSkImageAsJpeg(const aImage : ISkImage; const aPath : String;
   const aMaxSide : Integer; const aQuality : Integer) : Boolean;
var
   LBmp    : TBitmap;
   LParams : TBitmapCodecSaveParams;
   LScale  : Single;
   LW, LH  : Integer;
   LData   : TBitmapData;
   LInfo   : TSkImageInfo;
   LSurf   : ISkSurface;
   LScaled : ISkImage;
begin
Result := False;
If (aImage = nil) Or (aPath = '') Then Exit;
LW := aImage.Width;
LH := aImage.Height;
If (LW <= 0) Or (LH <= 0) Then Exit;

LScaled := aImage;
If (aMaxSide > 0) And ((LW > aMaxSide) Or (LH > aMaxSide)) Then
   begin
   LScale := Min(aMaxSide / LW, aMaxSide / LH);
   LW := Max(1, Round(LW * LScale));
   LH := Max(1, Round(LH * LScale));
   LInfo := TSkImageInfo.Create(LW, LH, TSkColorType.BGRA8888, TSkAlphaType.Premul);
   LSurf := TSkSurface.MakeRaster(LInfo);
   If LSurf = nil Then Exit;
   LSurf.Canvas.Clear(TAlphaColors.Null);
   LSurf.Canvas.DrawImageRect(aImage,
      RectF(0, 0, aImage.Width, aImage.Height),
      RectF(0, 0, LW, LH),
      TSkSamplingOptions.Medium);
   LScaled := LSurf.MakeImageSnapshot;
   If LScaled = nil Then Exit;
   end;

LBmp := TBitmap.Create(LW, LH);
Try
   If LBmp.Map(TMapAccess.Write, LData) Then
   Try
      LScaled.ReadPixels(TSkImageInfo.Create(LW, LH, TSkColorType.BGRA8888, TSkAlphaType.Premul),
         LData.Data, LData.Pitch);
   Finally
      LBmp.Unmap(LData);
   End;
   LParams.Quality := aQuality;
   TDirectory.CreateDirectory(ExtractFilePath(aPath));
   LBmp.SaveToFile(aPath, @LParams);
   Result := TFile.Exists(aPath);
Finally
   LBmp.Free;
End;
end;

{$IFDEF ANDROID}
class function TNeoMediaPaths.ExtractVideoThumbnail(const aVideoPath, aThumbPath : String) : Boolean;
var
   LRet    : JMediaMetadataRetriever;
   LBmp    : JBitmap;
   LScaled : JBitmap;
   LStream : JFileOutputStream;
   LW, LH  : Integer;
   LScale  : Single;
   LRotStr : JString;
   LRot    : Integer;
   LMatrix : JMatrix;
begin
Result := False;
If (aVideoPath = '') Or (aThumbPath = '') Or (not TFile.Exists(aVideoPath)) Then Exit;
LRet := TJMediaMetadataRetriever.JavaClass.init;
Try
   LRet.setDataSource(StringToJString(aVideoPath));
   LBmp := LRet.getFrameAtTime(Int64(200) * 1000, TJMediaMetadataRetriever.JavaClass.OPTION_CLOSEST_SYNC);
   If LBmp = nil Then
      LBmp := LRet.getFrameAtTime(0, TJMediaMetadataRetriever.JavaClass.OPTION_CLOSEST_SYNC);
   If LBmp = nil Then Exit;

   LRot := 0;
   Try
      LRotStr := LRet.extractMetadata(TJMediaMetadataRetriever.JavaClass.METADATA_KEY_VIDEO_ROTATION);
      If LRotStr <> nil Then
         LRot := StrToIntDef(JStringToString(LRotStr), 0);
   Except
   End;

   If LRot <> 0 Then
      begin
      LMatrix := TJMatrix.JavaClass.init;
      LMatrix.postRotate(LRot);
      LScaled := TJBitmap.JavaClass.createBitmap(LBmp, 0, 0, LBmp.getWidth, LBmp.getHeight, LMatrix, True);
      If LScaled <> nil Then
         begin
         LBmp.recycle;
         LBmp := LScaled;
         end;
      end;

   LW := LBmp.getWidth;
   LH := LBmp.getHeight;
   If (LW > CNeoVideoThumbMaxSide) Or (LH > CNeoVideoThumbMaxSide) Then
      begin
      LScale := Min(CNeoVideoThumbMaxSide / LW, CNeoVideoThumbMaxSide / LH);
      LW := Max(1, Round(LW * LScale));
      LH := Max(1, Round(LH * LScale));
      LScaled := TJBitmap.JavaClass.createScaledBitmap(LBmp, LW, LH, True);
      If LScaled <> nil Then
         begin
         LBmp.recycle;
         LBmp := LScaled;
         end;
      end;

   TDirectory.CreateDirectory(ExtractFilePath(aThumbPath));
   LStream := TJFileOutputStream.JavaClass.init(StringToJString(aThumbPath));
   Try
      Result := LBmp.compress(TJBitmap_CompressFormat.JavaClass.JPEG, CNeoVideoThumbJpegQuality, LStream);
   Finally
      LStream.close;
      LBmp.recycle;
   End;
Finally
   LRet.release;
End;
Result := Result And TFile.Exists(aThumbPath);
end;
{$ELSEIF DEFINED(IOS)}
class function TNeoMediaPaths.ExtractVideoThumbnail(const aVideoPath, aThumbPath : String) : Boolean;
var
   LURL   : NSURL;
   LAsset : AVURLAsset;
   LGen   : AVAssetImageGenerator;
   LCG    : CGImageRef;
   LTime  : CMTime;
   LAct   : CMTime;
   LErr   : Pointer;
   LUIImg : UIImage;
   LData  : NSData;
begin
Result := False;
If (aVideoPath = '') Or (aThumbPath = '') Or (not TFile.Exists(aVideoPath)) Then Exit;
LURL := TNSURL.OCClass.fileURLWithPath(StrToNSStr(aVideoPath));
If LURL = nil Then Exit;
LAsset := TAVURLAsset.OCClass.URLAssetWithURL(LURL, nil);
If LAsset = nil Then Exit;
LGen := TAVAssetImageGenerator.Wrap(TAVAssetImageGenerator.OCClass.assetImageGeneratorWithAsset(LAsset));
If LGen = nil Then Exit;
LGen.setAppliesPreferredTrackTransform(True);
LTime := CMTimeMake(1, 5);
LErr := nil;
LCG := LGen.copyCGImageAtTime(LTime, @LAct, @LErr);
If LCG = nil Then
   LCG := LGen.copyCGImageAtTime(kCMTimeZero, @LAct, @LErr);
If LCG = nil Then Exit;
Try
   LUIImg := TUIImage.OCClass.imageWithCGImage(LCG);
   If LUIImg = nil Then Exit;
   LData := TNSData.Wrap(UIImageJPEGRepresentation((LUIImg as ILocalObject).GetObjectID,
      CNeoVideoThumbJpegQuality / 100.0));
   If LData = nil Then Exit;
   TDirectory.CreateDirectory(ExtractFilePath(aThumbPath));
   Result := LData.writeToFile(StrToNSStr(aThumbPath), True);
Finally
   CGImageRelease(LCG);
End;
Result := Result And TFile.Exists(aThumbPath);
end;
{$ELSE}
class function TNeoMediaPaths.ExtractVideoThumbnail(const aVideoPath, aThumbPath : String) : Boolean;
begin
Result := False;
end;
{$ENDIF}

end.
