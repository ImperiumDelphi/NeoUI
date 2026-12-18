Unit NeoUI.ImageViewer;

Interface

Uses
   System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math,
   System.Skia, FMX.Types, FMX.Skia, FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.CoreShape,
   NeoUI.Image,
   NeoUI.TouchManager;

Type

   TNeoImageViewer = Class;

   INeoDSLImageViewer = interface
      ['{C0E10029-5A10-4E21-9B01-000000000029}']
      Function ScaleMode : TNeoImageScaleModePicker<TNeoImageViewer>;
      Function ScaleStretch : TNeoImageViewer;
      Function ScaleFit : TNeoImageViewer;
      Function ScaleFill : TNeoImageViewer;
      Function ScaleFillLeading : TNeoImageViewer;
      Function ScaleFillTrailing : TNeoImageViewer;
      Function Image(Const aValue : ISkImage) : TNeoImageViewer;
      Function ImageName(Const aValue : String) : TNeoImageViewer;
      Function Zoom(Const aValue : Single) : TNeoImageViewer; Overload;
      Function MinZoom(Const aValue : Single) : TNeoImageViewer;
      Function MaxZoom(Const aValue : Single) : TNeoImageViewer;
      Function Pan(Const aX, aY : Single) : TNeoImageViewer;
      Function Reset : TNeoImageViewer;
   End;

   { TNeoImageViewer — TNeoImage com zoom (pinça) e pan }
   TNeoImageViewer = Class(TNeoImage, INeoDSLImageViewer)
   Private
      FZoom          : Single;
      FMinZoom       : Single;
      FMaxZoom       : Single;
      FPanX          : Single;
      FPanY          : Single;
      FStartZoom     : Single;
      FStartZoomDist : Single;
      FStartPanX     : Single;
      FStartPanY     : Single;
      FGestureDown   : Boolean;
      FPanLastX      : Single;
      FPanLastY      : Single;
      Procedure SetPropZoom    (Const aValue : Single);
      Procedure SetPropMinZoom (Const aValue : Single);
      Procedure SetPropMaxZoom (Const aValue : Single);
      Procedure SetPropPanX    (Const aValue : Single);
      Procedure SetPropPanY    (Const aValue : Single);
      Function  ScaledDestRect : TRectF;
      Procedure ClampPan;
      Procedure ApplyZoomAt(Const aNewZoom : Single; Const aAnchor : TPointF);
   Protected
      Function  TouchControl : TNeoTouchControl; Overload; Override;
      Procedure MouseEvent(aType : TNeoTouchType; aX, aY : Single); Override;
      Procedure MouseDown (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseMove (Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseUp   (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure Resize; Override;
      Function  GetImageDestRect : TRectF; Override;
      Procedure AfterImageChanged; Override;
   Public
      Constructor Create; Override;

      Procedure ResetView;

      { Fluent API }
      Function Background : TNeoBackgroundBuilder<TNeoImageViewer>; Reintroduce;
      Function LoadFromRegistry(Const aName   : String) : TNeoImageViewer; Reintroduce;
      Function LoadFromFile    (Const aPath   : String) : TNeoImageViewer; Reintroduce;
      Function LoadFromURL     (Const aURL    : String) : TNeoImageViewer; Reintroduce;
      Function LoadFromBitmap  (Const aBitmap : TBitmap) : TNeoImageViewer; Reintroduce;
      Function LoadFromSkImage (Const aImage  : ISkImage) : TNeoImageViewer; Reintroduce;
      Function ScaleMode : TNeoImageScaleModePicker<TNeoImageViewer>; Reintroduce;
      Function ScaleStretch : TNeoImageViewer; Reintroduce;
      Function ScaleFit     : TNeoImageViewer; Reintroduce;
      Function ScaleFill    : TNeoImageViewer; Reintroduce;
      Function ScaleFillLeading  : TNeoImageViewer; Reintroduce;
      Function ScaleFillTrailing : TNeoImageViewer; Reintroduce;
      Function Image    (Const aValue : ISkImage) : TNeoImageViewer; Reintroduce;
      Function ImageName(Const aValue : String)  : TNeoImageViewer; Reintroduce;
      Function Zoom   (Const aValue : Single) : TNeoImageViewer; Overload;
      Function MinZoom(Const aValue : Single) : TNeoImageViewer;
      Function MaxZoom(Const aValue : Single) : TNeoImageViewer;
      Function Pan    (Const aX, aY : Single) : TNeoImageViewer;
      Function Reset  : TNeoImageViewer;

   End;

Implementation

{ TNeoImageViewer }

Constructor TNeoImageViewer.Create;
Begin
Inherited Create;
TouchMode.ScrollZoom;
ScaleMode.Fill;
FZoom          := 1;
FMinZoom       := 1;
FMaxZoom       := 8;
FPanX          := 0;
FPanY          := 0;
FStartZoomDist := 0;
FGestureDown   := False;
End;

Procedure TNeoImageViewer.ResetView;
Begin
FZoom := EnsureRange(1, FMinZoom, FMaxZoom);
FPanX := 0;
FPanY := 0;
InvalidateControl;
End;

Procedure TNeoImageViewer.AfterImageChanged;
Begin
ResetView;
Inherited;
End;

Procedure TNeoImageViewer.Resize;
Begin
Inherited;
{ Fill/Fit dependem do viewport — recalcula pan e força redraw }
If FZoom <= FMinZoom + 0.001 Then
   Begin
   FPanX := 0;
   FPanY := 0;
   End;
ClampPan;
InvalidateControl;
End;

Procedure TNeoImageViewer.SetPropZoom(Const aValue : Single);
Var
   LZoom : Single;
Begin
LZoom := EnsureRange(aValue, FMinZoom, FMaxZoom);
If FZoom <> LZoom Then
   Begin
   ApplyZoomAt(LZoom, PointF(PropWidth / 2, PropHeight / 2));
   InvalidateControl;
   End;
End;

Procedure TNeoImageViewer.SetPropMinZoom(Const aValue : Single);
Begin
If (aValue > 0) And (FMinZoom <> aValue) Then
   Begin
   FMinZoom := aValue;
   If FMaxZoom < FMinZoom Then FMaxZoom := FMinZoom;
   FZoom := EnsureRange(FZoom, FMinZoom, FMaxZoom);
   ClampPan;
   InvalidateControl;
   End;
End;

Procedure TNeoImageViewer.SetPropMaxZoom(Const aValue : Single);
Begin
If (aValue > 0) And (FMaxZoom <> aValue) Then
   Begin
   FMaxZoom := Max(aValue, FMinZoom);
   FZoom := EnsureRange(FZoom, FMinZoom, FMaxZoom);
   ClampPan;
   InvalidateControl;
   End;
End;

Procedure TNeoImageViewer.SetPropPanX(Const aValue : Single);
Begin
If FPanX <> aValue Then
   Begin
   FPanX := aValue;
   ClampPan;
   InvalidateControl;
   End;
End;

Procedure TNeoImageViewer.SetPropPanY(Const aValue : Single);
Begin
If FPanY <> aValue Then
   Begin
   FPanY := aValue;
   ClampPan;
   InvalidateControl;
   End;
End;

Function TNeoImageViewer.TouchControl : TNeoTouchControl;
Begin
Result := TNeoTouchControl.tcScrollZoom;
End;

Function TNeoImageViewer.ScaledDestRect : TRectF;
Var
   LBase : TRectF;
   LW, LH, LX, LY : Single;
Begin
LBase := ComputeBaseDestRect;
LW := LBase.Width  * FZoom;
LH := LBase.Height * FZoom;
LX := LBase.CenterPoint.X - (LW / 2) + FPanX;
LY := LBase.CenterPoint.Y - (LH / 2) + FPanY;
Result := RectF(LX, LY, LX + LW, LY + LH);
End;

Procedure TNeoImageViewer.ClampPan;
Var
   LBase : TRectF;
   LW, LH, LCx, LCy, LMin, LMax : Single;
Begin
If FImage = Nil Then
   Begin
   FPanX := 0;
   FPanY := 0;
   Exit;
   End;

LBase := ComputeBaseDestRect;
LW  := LBase.Width  * FZoom;
LH  := LBase.Height * FZoom;
LCx := LBase.CenterPoint.X;
LCy := LBase.CenterPoint.Y;

If LW <= PropWidth Then
   FPanX := (PropWidth / 2) - LCx
Else
   Begin
   LMin := PropWidth - LCx - (LW / 2);
   LMax := -LCx + (LW / 2);
   FPanX := EnsureRange(FPanX, LMin, LMax);
   End;

If LH <= PropHeight Then
   FPanY := (PropHeight / 2) - LCy
Else
   Begin
   LMin := PropHeight - LCy - (LH / 2);
   LMax := -LCy + (LH / 2);
   FPanY := EnsureRange(FPanY, LMin, LMax);
   End;
End;

Procedure TNeoImageViewer.ApplyZoomAt(Const aNewZoom : Single; Const aAnchor : TPointF);
Var
   LBase : TRectF;
   LOldW, LOldH, LNewW, LNewH : Single;
   LOldX, LOldY, LU, LV : Single;
   LZoom : Single;
Begin
LZoom := EnsureRange(aNewZoom, FMinZoom, FMaxZoom);
If SameValue(LZoom, FZoom, 0.0001) Then Exit;

LBase := ComputeBaseDestRect;
LOldW := LBase.Width  * FZoom;
LOldH := LBase.Height * FZoom;
If (LOldW <= 0) Or (LOldH <= 0) Then
   Begin
   FZoom := LZoom;
   ClampPan;
   Exit;
   End;

LOldX := LBase.CenterPoint.X - (LOldW / 2) + FPanX;
LOldY := LBase.CenterPoint.Y - (LOldH / 2) + FPanY;
LU := (aAnchor.X - LOldX) / LOldW;
LV := (aAnchor.Y - LOldY) / LOldH;

FZoom := LZoom;
LNewW := LBase.Width  * FZoom;
LNewH := LBase.Height * FZoom;
FPanX := aAnchor.X - (LU * LNewW) - (LBase.CenterPoint.X - (LNewW / 2));
FPanY := aAnchor.Y - (LV * LNewH) - (LBase.CenterPoint.Y - (LNewH / 2));
ClampPan;
End;

Function TNeoImageViewer.GetImageDestRect : TRectF;
Begin
Result := ScaledDestRect;
End;

Procedure TNeoImageViewer.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
Var
   LDist : Single;
Begin
Case aType Of
   TNeoTouchType.ttStartZoom:
      Begin
      FIsDown        := False;
      FGestureDown   := False;
      TouchManager.ReleaseTouchCapture(Self);
      FStartZoomDist := TouchManager.GetGlobalMousePos.X;
      FStartZoom     := FZoom;
      FStartPanX     := FPanX;
      FStartPanY     := FPanY;
      End;

   TNeoTouchType.ttZoom:
      Begin
      If FStartZoomDist > 0 Then
         Begin
         LDist := TouchManager.GetGlobalMousePos.X;
         If LDist > 0 Then
            Begin
            { Recalcula a partir do estado no início da pinça + âncora atual }
            FZoom := FStartZoom;
            FPanX := FStartPanX;
            FPanY := FStartPanY;
            ApplyZoomAt(FStartZoom * (LDist / FStartZoomDist), PointF(aX, aY));
            InvalidateControl;
            End;
         End;
      End;

   TNeoTouchType.ttEndZoom:
      Begin
      FStartZoomDist := 0;
      ClampPan;
      InvalidateControl;
      End;

   TNeoTouchType.ttCancel:
      Begin
      FGestureDown   := False;
      FStartZoomDist := 0;
      TouchManager.ReleaseTouchCapture(Self);
      Inherited MouseEvent(aType, aX, aY);
      End;
Else
   Inherited MouseEvent(aType, aX, aY);
   End;
End;

Procedure TNeoImageViewer.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
FGestureDown := True;
FPanLastX    := aX;
FPanLastY    := aY;
{ Captura garante pan contínuo no Windows quando o cursor sai do controle }
TouchManager.SetTouchCapture(Self);
Inherited;
End;

Procedure TNeoImageViewer.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
Var
   LDx, LDy, LPrevPanX, LPrevPanY : Single;
Begin
If FGestureDown Then
   Begin
   LDx := aX - FPanLastX;
   LDy := aY - FPanLastY;
   If (Abs(LDx) > 0.5) Or (Abs(LDy) > 0.5) Then
      Begin
      LPrevPanX := FPanX;
      LPrevPanY := FPanY;
      FPanX := FPanX + LDx;
      FPanY := FPanY + LDy;
      ClampPan;
      FPanLastX := aX;
      FPanLastY := aY;
      { Cancela click/long-click ao iniciar pan }
      If Hypot(LDx, LDy) > 3 Then
         FIsDown := False;
      If (FPanX <> LPrevPanX) Or (FPanY <> LPrevPanY) Then
         InvalidateControl;
      End;
   End
Else
   Begin
   FPanLastX := aX;
   FPanLastY := aY;
   End;
Inherited;
End;

Procedure TNeoImageViewer.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
FGestureDown := False;
TouchManager.ReleaseTouchCapture(Self);
Inherited;
End;

Function TNeoImageViewer.Background : TNeoBackgroundBuilder<TNeoImageViewer>;
Begin
Result := TNeoBackgroundBuilder<TNeoImageViewer>.Create(Self);
End;

Function TNeoImageViewer.LoadFromRegistry(Const aName : String) : TNeoImageViewer;
Begin
Inherited LoadFromRegistry(aName);
Result := Self;
End;

Function TNeoImageViewer.LoadFromFile(Const aPath : String) : TNeoImageViewer;
Begin
Inherited LoadFromFile(aPath);
Result := Self;
End;

Function TNeoImageViewer.LoadFromURL(Const aURL : String) : TNeoImageViewer;
Begin
Inherited LoadFromURL(aURL);
Result := Self;
End;

Function TNeoImageViewer.LoadFromBitmap(Const aBitmap : TBitmap) : TNeoImageViewer;
Begin
Inherited LoadFromBitmap(aBitmap);
Result := Self;
End;

Function TNeoImageViewer.LoadFromSkImage(Const aImage : ISkImage) : TNeoImageViewer;
Begin
Inherited LoadFromSkImage(aImage);
Result := Self;
End;

Function TNeoImageViewer.ScaleMode : TNeoImageScaleModePicker<TNeoImageViewer>;
Begin
Result := TNeoImageScaleModePicker<TNeoImageViewer>.Create(
   Procedure(aValue : TNeoImageScaleMode)
   Begin
   PropScaleMode := aValue;
   End, Self);
End;

Function TNeoImageViewer.ScaleStretch : TNeoImageViewer;
Begin
Result := ScaleMode.Stretch;
End;

Function TNeoImageViewer.ScaleFit : TNeoImageViewer;
Begin
Result := ScaleMode.Fit;
End;

Function TNeoImageViewer.ScaleFill : TNeoImageViewer;
Begin
Result := ScaleMode.Fill;
End;

Function TNeoImageViewer.ScaleFillLeading : TNeoImageViewer;
Begin
Result := ScaleMode.FillLeading;
End;

Function TNeoImageViewer.ScaleFillTrailing : TNeoImageViewer;
Begin
Result := ScaleMode.FillTrailing;
End;

Function TNeoImageViewer.Image(Const aValue : ISkImage) : TNeoImageViewer;
Begin
Inherited Image(aValue);
Result := Self;
End;

Function TNeoImageViewer.ImageName(Const aValue : String) : TNeoImageViewer;
Begin
Inherited ImageName(aValue);
Result := Self;
End;

Function TNeoImageViewer.Zoom(Const aValue : Single) : TNeoImageViewer;
Begin
SetPropZoom(aValue);
Result := Self;
End;

Function TNeoImageViewer.MinZoom(Const aValue : Single) : TNeoImageViewer;
Begin
SetPropMinZoom(aValue);
Result := Self;
End;

Function TNeoImageViewer.MaxZoom(Const aValue : Single) : TNeoImageViewer;
Begin
SetPropMaxZoom(aValue);
Result := Self;
End;

Function TNeoImageViewer.Pan(Const aX, aY : Single) : TNeoImageViewer;
Begin
FPanX := aX;
FPanY := aY;
ClampPan;
InvalidateControl;
Result := Self;
End;

Function TNeoImageViewer.Reset : TNeoImageViewer;
Begin
ResetView;
Result := Self;
End;

End.
