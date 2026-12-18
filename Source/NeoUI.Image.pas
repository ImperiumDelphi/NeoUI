Unit NeoUI.Image;

Interface

Uses
   System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math,
   System.Skia, FMX.Types, FMX.Skia, FMX.Graphics,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Interfaces,
   NeoUI.CoreImage,
   NeoUI.Theme;

Type

   TNeoImage = Class;

   INeoDSLImage = interface
      ['{C0E10028-5A10-4E21-9B01-000000000028}']
      Function ScaleMode : TNeoImageScaleModePicker<TNeoImage>;
      Function ScaleStretch : TNeoImage;
      Function ScaleFit : TNeoImage;
      Function ScaleFill : TNeoImage;
      Function ScaleFillLeading : TNeoImage;
      Function ScaleFillTrailing : TNeoImage;
      Function Image(Const aValue : ISkImage) : TNeoImage;
      Function ImageName(Const aValue : String) : TNeoImage;
      Function RotationAngle(Const aValue : Single) : TNeoImage;
      Function FillOffset(Const aX, aY : Single) : TNeoImage;
      Function FillMargin(Const aValue : Single) : TNeoImage;
   End;

   { TNeoImage — widget com Background + imagem clipada ao shape }
   TNeoImage = Class(TNeoClickableWidget, INeoDSLImage)
   Private
      FScaleMode     : TNeoImageScaleMode;
      FImageName     : String;
      FRotationAngle : Single;
      FFillOffsetX   : Single;
      FFillOffsetY   : Single;
      FFillMargin    : Single;
      FImagePaint    : ISkPaint;
      FPathBuilder   : ISkPathBuilder;
      Procedure SetPropImage         (Const aValue : ISkImage);
      Procedure SetPropScaleMode     (Const aValue : TNeoImageScaleMode);
      Procedure SetPropImageName     (Const aValue : String);
      Procedure SetPropRotationAngle (Const aValue : Single);
      Procedure SetPropFillOffsetX   (Const aValue : Single);
      Procedure SetPropFillOffsetY   (Const aValue : Single);
      Procedure SetPropFillMargin    (Const aValue : Single);
      Procedure SetPropBitmap        (Const aValue : TBitmap);
      Function  GetBitmap            : TBitmap;
      Procedure OnImageLoaded        (Const aImage : ISkImage);
   Protected
      FImage : ISkImage;
      Procedure BuildPath; Override;
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
      { Destino base (ScaleMode) sem zoom/pan — descendentes podem reutilizar }
      Function  ComputeBaseDestRect : TRectF; Virtual;
      Function  GetImageDestRect : TRectF; Virtual;
      Procedure ClipToImageDest(Const aCanvas : ISkCanvas; Const aDest : TRectF);
      Procedure DrawImageContent(Const aCanvas : ISkCanvas); Virtual;
      Procedure AfterImageChanged; Virtual;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function LoadFromRegistry(Const aName   : String) : TNeoImage;
      Function LoadFromFile    (Const aPath   : String) : TNeoImage;
      Function LoadFromURL     (Const aURL    : String) : TNeoImage;
      Function LoadFromBitmap  (Const aBitmap : TBitmap) : TNeoImage;
      Function LoadFromSkImage (Const aImage  : ISkImage) : TNeoImage;

      { Fluent API }
      Function Background : TNeoBackgroundBuilder<TNeoImage>; Reintroduce;
      Function ScaleMode : TNeoImageScaleModePicker<TNeoImage>;
      Function ScaleStretch : TNeoImage;
      Function ScaleFit     : TNeoImage;
      Function ScaleFill    : TNeoImage;
      Function ScaleFillLeading  : TNeoImage;
      Function ScaleFillTrailing : TNeoImage;
      Function Image    (Const aValue : ISkImage)          : TNeoImage;
      Function ImageName(Const aValue : String)           : TNeoImage;
      Function RotationAngle(Const aValue : Single)       : TNeoImage;
      Function FillOffset(Const aX, aY : Single)          : TNeoImage;
      Function FillMargin(Const aValue : Single)          : TNeoImage;

      Property PropSkImage   : ISkImage           Read FImage     Write SetPropImage;
      Property PropRotationAngle : Single             Read FRotationAngle Write SetPropRotationAngle;
      Property PropScaleMode     : TNeoImageScaleMode Read FScaleMode     Write SetPropScaleMode;
   End;

Implementation

{ TNeoImage }

Constructor TNeoImage.Create;
Begin
Inherited Create;
TouchMode.Click;
FScaleMode     := TNeoImageScaleMode.Fit;
FRotationAngle := 0;
FFillOffsetX   := 0;
FFillOffsetY   := 0;
FFillMargin    := 0;
UseThemeBackground(True);
ClipToShape(True);
FImagePaint := TSkPaint.Create;
FImagePaint.AntiAlias := True;
FPathBuilder := TSkPathBuilder.Create;
End;

Destructor TNeoImage.Destroy;
Begin
FImage := Nil;
FImagePaint := Nil;
FPathBuilder := Nil;
Inherited;
End;

Procedure TNeoImage.BuildPath;
Var
   LRect    : TRectF;
   LOval    : TRectF;
   LHalf    : Single;
   LBuilder : ISkPathBuilder;
Begin
LRect := RectF(0, 0, PropWidth, PropHeight);
If FBdStyle <> TBrushKind.None Then
   LRect.Inflate(-(FBdWidth / 2), -(FBdWidth / 2));
LHalf := Min(LRect.Width, LRect.Height) * 0.5;

{ Só a Image. O round-rect com raio = metade achata a base e a ponta some no branco. }
If (LHalf > 0) And (Abs(LRect.Width - LRect.Height) <= 1) And
   (FBgRadiusTL >= LHalf - 0.05) And (FBgRadiusTR >= LHalf - 0.05) And
   (FBgRadiusBR >= LHalf - 0.05) And (FBgRadiusBL >= LHalf - 0.05) Then
   Begin
   LOval := LRect;
   If Min(LOval.Width, LOval.Height) >= 8 Then
      LOval.Inflate(-0.5, -0.5);
   LBuilder := FPathBuilder;
   LBuilder.AddOval(LOval);
   FPathData   := LBuilder.Detach;
   FNeedUpdate := False;
   End
Else
   Inherited;
End;

Procedure TNeoImage.AfterImageChanged;
Begin
InvalidateControl;
End;

Procedure TNeoImage.SetPropImage(Const aValue : ISkImage);
Begin
FImage := aValue;
AfterImageChanged;
End;

Procedure TNeoImage.SetPropScaleMode(Const aValue : TNeoImageScaleMode);
Begin
If FScaleMode <> aValue Then
   Begin
   FScaleMode := aValue;
   AfterImageChanged;
   End;
End;

Procedure TNeoImage.SetPropImageName(Const aValue : String);
Begin
If FImageName <> aValue Then
   Begin
   FImageName := aValue;
   LoadFromRegistry(FImageName);
   End;
End;

Procedure TNeoImage.SetPropRotationAngle(Const aValue : Single);
Begin
If FRotationAngle <> aValue Then
   Begin
   FRotationAngle := aValue;
   InvalidateControl;
   End;
End;

Procedure TNeoImage.SetPropFillOffsetX(Const aValue : Single);
Begin
If FFillOffsetX <> aValue Then
   Begin
   FFillOffsetX := aValue;
   InvalidateControl;
   End;
End;

Procedure TNeoImage.SetPropFillOffsetY(Const aValue : Single);
Begin
If FFillOffsetY <> aValue Then
   Begin
   FFillOffsetY := aValue;
   InvalidateControl;
   End;
End;

Procedure TNeoImage.SetPropFillMargin(Const aValue : Single);
Begin
If FFillMargin <> aValue Then
   Begin
   FFillMargin := aValue;
   InvalidateControl;
   End;
End;

Procedure TNeoImage.SetPropBitmap(Const aValue : TBitmap);
Begin
LoadFromBitmap(aValue);
End;

Function TNeoImage.GetBitmap : TBitmap;
Begin
Result := Nil;
End;

Procedure TNeoImage.OnImageLoaded(Const aImage : ISkImage);
Begin
FImage := aImage;
AfterImageChanged;
End;

Function TNeoImage.LoadFromRegistry(Const aName : String) : TNeoImage;
Begin
FImageName := aName;
FImage     := NeoImages.GetImage(aName, Procedure (aImg : ISkImage) Begin OnImageLoaded(aImg); End);
AfterImageChanged;
Result     := Self;
End;

Function TNeoImage.LoadFromFile(Const aPath : String) : TNeoImage;
Begin
FImageName := aPath;
FImage     := NeoImages.GetImage(aPath, Procedure (aImg : ISkImage) Begin OnImageLoaded(aImg); End);
AfterImageChanged;
Result     := Self;
End;

Function TNeoImage.LoadFromURL(Const aURL : String) : TNeoImage;
Begin
FImageName := aURL;
FImage     := NeoImages.GetImage(aURL, Procedure (aImg : ISkImage) Begin OnImageLoaded(aImg); End);
AfterImageChanged;
Result     := Self;
End;

Function TNeoImage.LoadFromBitmap(Const aBitmap : TBitmap) : TNeoImage;
Begin
If (aBitmap <> Nil) And Not aBitmap.IsEmpty Then
   Begin
   FImage := aBitmap.ToSkImage;
   If FImage = Nil Then
      Log.d('[TNeoImage] WARNING: ToSkImage returned Nil for bitmap ' + IntToStr(aBitmap.Width) + 'x' + IntToStr(aBitmap.Height));
   End
Else
   Begin
   FImage := Nil;
   Log.d('[TNeoImage] LoadFromBitmap: Bitmap is Nil or Empty');
   End;
AfterImageChanged;
Result := Self;
End;

Function TNeoImage.LoadFromSkImage(Const aImage : ISkImage) : TNeoImage;
Begin
FImage := aImage;
AfterImageChanged;
Result := Self;
End;

Function TNeoImage.Background : TNeoBackgroundBuilder<TNeoImage>;
Begin
Result := TNeoBackgroundBuilder<TNeoImage>.Create(Self);
End;

Function TNeoImage.ScaleMode : TNeoImageScaleModePicker<TNeoImage>;
Begin
Result := TNeoImageScaleModePicker<TNeoImage>.Create(
   Procedure(aValue : TNeoImageScaleMode)
   Begin
   SetPropScaleMode(aValue);
   End, Self);
End;

Function TNeoImage.ScaleStretch : TNeoImage;
Begin
Result := ScaleMode.Stretch;
End;

Function TNeoImage.ScaleFit : TNeoImage;
Begin
Result := ScaleMode.Fit;
End;

Function TNeoImage.ScaleFill : TNeoImage;
Begin
Result := ScaleMode.Fill;
End;

Function TNeoImage.ScaleFillLeading : TNeoImage;
Begin
Result := ScaleMode.FillLeading;
End;

Function TNeoImage.ScaleFillTrailing : TNeoImage;
Begin
Result := ScaleMode.FillTrailing;
End;

Function TNeoImage.Image(Const aValue : ISkImage) : TNeoImage;
Begin
SetPropImage(aValue);
Result := Self;
End;

Function TNeoImage.ImageName(Const aValue : String) : TNeoImage;
Begin
SetPropImageName(aValue);
Result := Self;
End;

Function TNeoImage.RotationAngle(Const aValue : Single) : TNeoImage;
Begin
SetPropRotationAngle(aValue);
Result := Self;
End;

Function TNeoImage.FillOffset(Const aX, aY : Single) : TNeoImage;
Begin
SetPropFillOffsetX(aX);
SetPropFillOffsetY(aY);
Result := Self;
End;

Function TNeoImage.FillMargin(Const aValue : Single) : TNeoImage;
Begin
SetPropFillMargin(aValue);
Result := Self;
End;

Function TNeoImage.ComputeBaseDestRect : TRectF;
Var
   LRatioS, LRatioD : Single;
   LSize            : TSizeF;
   LDstRect         : TRectF;
Begin
LDstRect := RectF(0, 0, PropWidth, PropHeight);
If FImage = Nil Then
   Exit(LDstRect);

Case FScaleMode Of
   TNeoImageScaleMode.Stretch:
      Result := LDstRect;

   TNeoImageScaleMode.Fit:
      Begin
      LRatioS := FImage.Width / Max(1, FImage.Height);
      LRatioD := PropWidth / Max(1, PropHeight);
      If LRatioS > LRatioD Then
         Begin
         LSize.cx := PropWidth;
         LSize.cy := PropWidth / LRatioS;
         End
      Else
         Begin
         LSize.cy := PropHeight;
         LSize.cx := PropHeight * LRatioS;
         End;
      Result := RectF(0, 0, LSize.cx, LSize.cy).CenterAt(LDstRect);
      End;

   TNeoImageScaleMode.Fill, TNeoImageScaleMode.FillLeading, TNeoImageScaleMode.FillTrailing:
      Begin
      LRatioS := FImage.Width / Max(1, FImage.Height);
      LRatioD := (PropWidth + (2 * FFillMargin)) / Max(1, PropHeight + (2 * FFillMargin));
      If LRatioS > LRatioD Then
         Begin
         LSize.cy := PropHeight + (2 * FFillMargin);
         LSize.cx := (PropHeight + (2 * FFillMargin)) * LRatioS;
         End
      Else
         Begin
         LSize.cx := PropWidth + (2 * FFillMargin);
         LSize.cy := (PropWidth + (2 * FFillMargin)) / LRatioS;
         End;

      If FScaleMode = TNeoImageScaleMode.FillLeading Then
         Result := RectF(-FFillMargin, -FFillMargin, LSize.cx - FFillMargin, LSize.cy - FFillMargin)
      Else If FScaleMode = TNeoImageScaleMode.FillTrailing Then
         Result := RectF(PropWidth + FFillMargin - LSize.cx, PropHeight + FFillMargin - LSize.cy,
            PropWidth + FFillMargin, PropHeight + FFillMargin)
      Else
         Result := RectF(0, 0, LSize.cx, LSize.cy).CenterAt(RectF(0, 0, PropWidth, PropHeight));

      If (FFillOffsetX <> 0) Or (FFillOffsetY <> 0) Then
         Result.Offset(FFillOffsetX, FFillOffsetY);
      End;
Else
   Result := LDstRect;
   End;
End;

Function TNeoImage.GetImageDestRect : TRectF;
Begin
Result := ComputeBaseDestRect;
End;

Procedure TNeoImage.ClipToImageDest(Const aCanvas : ISkCanvas; Const aDest : TRectF);
Var
   LPathBuilder : ISkPathBuilder;
   LPath        : ISkPath;
   LRound       : ISkRoundRect;
   LRadii       : TSkRoundRectRadii;
   LOval        : TRectF;
   LMaxR, RTL, RTR, RBR, RBL : Single;
Begin
If (FBgRadiusTL = 0) And (FBgRadiusTR = 0) And (FBgRadiusBR = 0) And (FBgRadiusBL = 0) Then
   Exit;
If (aDest.Width <= 0) Or (aDest.Height <= 0) Then Exit;

LMaxR := Min(aDest.Width, aDest.Height) * 0.5;
RTL := Min(FBgRadiusTL, LMaxR);
RTR := Min(FBgRadiusTR, LMaxR);
RBR := Min(FBgRadiusBR, LMaxR);
RBL := Min(FBgRadiusBL, LMaxR);

LPathBuilder := FPathBuilder;
{ Mesma elipse do fundo. Round-rect com raio = metade achata a base da foto. }
If (Abs(aDest.Width - aDest.Height) <= 1) And
   (RTL >= LMaxR - 0.05) And (RTR >= LMaxR - 0.05) And
   (RBR >= LMaxR - 0.05) And (RBL >= LMaxR - 0.05) Then
   Begin
   LOval := aDest;
   If Min(LOval.Width, LOval.Height) >= 8 Then
      LOval.Inflate(-0.5, -0.5);
   LPathBuilder.AddOval(LOval);
   End
Else
   Begin
   LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(RTL, RTL);
   LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(RTR, RTR);
   LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(RBR, RBR);
   LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(RBL, RBL);
   LRound := TSkRoundRect.Create(aDest, LRadii);
   LPathBuilder.AddRoundRect(LRound);
   End;
LPath := LPathBuilder.Detach;
aCanvas.ClipPath(LPath, TSkClipOp.Intersect, True);
End;

Procedure TNeoImage.DrawImageContent(Const aCanvas : ISkCanvas);
Var
   LSrcRect, LDstRect : TRectF;
Begin
If FImage = Nil Then Exit;

LSrcRect := RectF(0, 0, FImage.Width, FImage.Height);
LDstRect := GetImageDestRect;

FImagePaint.AlphaF := PropOpacity;

aCanvas.Save;
Try
   If FRotationAngle <> 0 Then
      aCanvas.Rotate(FRotationAngle, PropWidth / 2, PropHeight / 2);
   { Cantos da foto acompanham o dest (Fit/Fill/zoom), não só o bounds do controle }
   ClipToImageDest(aCanvas, LDstRect);
   aCanvas.DrawImageRect(FImage, LSrcRect, LDstRect, TSkSamplingOptions.Medium, FImagePaint);
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoImage.PaintMidground(Const aCanvas : ISkCanvas);
Var
   LDest : TRectF;
Begin
Inherited;
If FImage = Nil Then Exit;

LDest := GetImageDestRect;
aCanvas.Save;
Try
   If (LDest.Left <= 0.5) And (LDest.Top <= 0.5) And
      (LDest.Right >= PropWidth - 0.5) And (LDest.Bottom >= PropHeight - 0.5) Then
      { Imagem cobre o controle (Fill / zoom): radius no bounds do viewer }
      ClipToImageDest(aCanvas, RectF(0, 0, PropWidth, PropHeight))
   Else
      { Fit / parcial: só contém overflow; radius fica nas bordas da foto }
      aCanvas.ClipRect(RectF(0, 0, PropWidth, PropHeight), TSkClipOp.Intersect, True);
   DrawImageContent(aCanvas);
Finally
   aCanvas.Restore;
   End;
End;

End.
