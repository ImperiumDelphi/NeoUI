unit NeoUI.ColorPickerPanel;

interface

uses
   System.Types,
   System.UITypes,
   System.Classes,
   System.SysUtils,
   System.Math,
   System.Skia,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.WidgetBase,
   NeoUI.CoreControl,
   NeoUI.Buttons,
   NeoUI.ColorUtils,
   NeoUI.TouchManager;

type
   TNeoColorPickerPanel = class;

   INeoDSLColorPickerPanel = interface
      ['{C0E10041-5A10-4E21-9B01-000000000041}']
      function Color(const aValue : TAlphaColor) : TNeoColorPickerPanel;
      function ShowOpacity(const aValue : Boolean = True) : TNeoColorPickerPanel;
   End;

   TNeoColorPickerPanel = class(TNeoClickableWidget, INeoDSLColorPickerPanel)
   private
      FAnchor        : TNeoCoreControl;
      FHSV           : TNeoHSVColor;
      FColor         : TAlphaColor;
      FDrawPaint     : ISkPaint;
      FAlpha         : Single;
      FShowOpacity   : Boolean;
      FOnChange      : TNeoColorChangeEvent;
      FDraggingSV    : Boolean;
      FDraggingHue   : Boolean;
      FDraggingAlpha : Boolean;
      FPendingEmit   : Boolean;
      FPad           : Single;
      FSVSize        : Single;
      FHueWidth      : Single;
      FPreviewSize   : Single;
      FOpacityH      : Single;
      FSVRect        : TRectF;
      FHueRect       : TRectF;
      FOpacityRect   : TRectF;
      FPreviewRect   : TRectF;
      FBtnDone       : TNeoTextButton;
      FHueDegrees    : Single;
      FOnDestroyed   : TProc;
      FIsDestroying  : Boolean;

      procedure SetColorInternal(const aColor : TAlphaColor; const aEmitChange : Boolean);
      procedure ApplyHSV(const aEmitChange : Boolean);
      procedure EmitColorChange;
      function  CurrentColor : TAlphaColor;
      function  OpaqueRGB : TAlphaColor;
      function  ApplyAlpha(const aRGB : TAlphaColor) : TAlphaColor;
      procedure OnDoneClick(Sender : TObject);
      procedure UpdateFromSVPoint(const aX, aY : Single);
      procedure UpdateFromHuePoint(const aY : Single);
      procedure UpdateFromOpacityPoint(const aX : Single);
      procedure LayoutMetrics;
      procedure ApplyPanelHeight;
      function  HitSV(const aX, aY : Single) : Boolean;
      function  HitHue(const aX, aY : Single) : Boolean;
      function  HitOpacity(const aX, aY : Single) : Boolean;
      procedure DrawCheckerboard(const aCanvas : ISkCanvas; const aRect : TRectF; const aCell : Single = 6);
      procedure DrawSVField(const aCanvas : ISkCanvas);
      procedure DrawHueStrip(const aCanvas : ISkCanvas);
      procedure DrawOpacityTrack(const aCanvas : ISkCanvas);
      procedure DrawMarkers(const aCanvas : ISkCanvas);
   protected
      procedure Resize; override;
      procedure PaintMidground(const aCanvas : ISkCanvas); override;
      procedure MouseDown(const aButton : TMouseButton; const aShift : TShiftState;
         const aX, aY : Single); override;
      procedure MouseMove(const aShift : TShiftState; const aX, aY : Single); override;
      procedure MouseUp(const aButton : TMouseButton; const aShift : TShiftState;
         const aX, aY : Single); override;
   public
      constructor Create; override;
      destructor  Destroy; override;

      function Color(const aValue : TAlphaColor) : TNeoColorPickerPanel;
      function ShowOpacity(const aValue : Boolean = True) : TNeoColorPickerPanel;
      function OnChange(const aValue : TNeoColorChangeEvent) : TNeoColorPickerPanel;
      function OnDestroyed(const aValue : TProc) : TNeoColorPickerPanel;
      function Done : TNeoColorPickerPanel;

      procedure HidePopup;
      procedure TogglePopup(aAnchor : TNeoCoreControl);
      function  IsPopupVisible : Boolean;
      function  IsInteracting : Boolean;

      property PropColor       : TAlphaColor read CurrentColor;
   end;

implementation

uses
   NeoUI.ColorPopup;

const
   PANEL_W         = 280;
   PANEL_H_BASE    = 268;
   PANEL_H_OPACITY = 298;
   PAD             = 10;
   SV_SIZE         = 200;
   HUE_W           = 22;
   GAP             = 8;
   OPACITY_H       = 22;
   PREVIEW_SIZE    = 36;
   DONE_BTN_W      = 72;
   DONE_BTN_H      = 32;

constructor TNeoColorPickerPanel.Create;
begin
inherited Create;
FPad         := PAD;
FSVSize      := SV_SIZE;
FHueWidth    := HUE_W;
FPreviewSize := PREVIEW_SIZE;
FOpacityH    := OPACITY_H;
FShowOpacity := True;
FAlpha       := 1.0;
FColor       := TAlphaColors.White;
FHSV         := ISRGBToHSV(FColor);
FHueDegrees  := FHSV.H;
FDraggingSV    := False;
FDraggingHue   := False;
FDraggingAlpha := False;
FPendingEmit   := False;
PropWidth    := PANEL_W;
ApplyPanelHeight;
UseTheme(False);
FDrawPaint := TSkPaint.Create;
FDrawPaint.AntiAlias := True;
Background.Color($FFF9FAFB).Radius(8).BorderColor($FF374151).Thickness(2).Done;
Align.None;
Visible(False);
HitTest(True);
TouchMode.Manual;

FBtnDone := TNeoTextButton.Create;
FBtnDone
   .Caption('Done')
   .Text
      .Font.Color($FF2563EB).Size(14).Done
      .Align.HorizontalCenter
      .Done
   .OnClick(OnDoneClick)
   .UseTheme(False)
   .Background.Color($FFEFF6FF).Radius(6).BorderColor($FF93C5FD).Thickness(1).Done
   .Align.None;
Child(FBtnDone);

LayoutMetrics;
end;

procedure TNeoColorPickerPanel.ApplyPanelHeight;
begin
if FShowOpacity then
   PropHeight := PANEL_H_OPACITY
else
   PropHeight := PANEL_H_BASE;
end;

procedure TNeoColorPickerPanel.LayoutMetrics;
var
   LRightColLeft : Single;
   LRightColW    : Single;
   LBottomTop    : Single;
   LBottomH      : Single;
begin
FSVRect := RectF(FPad, FPad, FPad + FSVSize, FPad + FSVSize);

LRightColLeft := FSVRect.Right;
LRightColW    := PropWidth - FPad - LRightColLeft;
FHueRect := RectF(
   LRightColLeft + (LRightColW - FHueWidth) / 2,
   FPad,
   LRightColLeft + (LRightColW + FHueWidth) / 2,
   FPad + FSVSize);

if FShowOpacity then
   begin
   FOpacityRect := RectF(FPad, FSVRect.Bottom + GAP, FPad + FSVSize, FSVRect.Bottom + GAP + FOpacityH);
   LBottomTop   := FOpacityRect.Bottom + GAP;
   end
else
   begin
   FOpacityRect := TRectF.Empty;
   LBottomTop   := FSVRect.Bottom + GAP;
   end;

LBottomH := PropHeight - FPad - LBottomTop;
FPreviewRect := RectF(FPad, LBottomTop, FPad + FPreviewSize, LBottomTop + FPreviewSize);

if Assigned(FBtnDone) then
   begin
   FBtnDone
      .Width(DONE_BTN_W)
      .Height(DONE_BTN_H)
      .Pos(PropWidth - FPad - DONE_BTN_W, LBottomTop + (LBottomH - DONE_BTN_H) / 2);
   FBtnDone.ForceAlign;
   end;
end;

procedure TNeoColorPickerPanel.OnDoneClick(Sender : TObject);
begin
if FPendingEmit then
   EmitColorChange;
FPendingEmit := False;
HidePopup;
end;

procedure TNeoColorPickerPanel.Resize;
begin
inherited;
LayoutMetrics;
end;

function TNeoColorPickerPanel.Color(const aValue : TAlphaColor) : TNeoColorPickerPanel;
begin
SetColorInternal(aValue, False);
Result := Self;
end;

function TNeoColorPickerPanel.ShowOpacity(const aValue : Boolean) : TNeoColorPickerPanel;
begin
if FShowOpacity <> aValue then
   begin
   FShowOpacity := aValue;
   ApplyPanelHeight;
   LayoutMetrics;
   InvalidateControl;
   end;
Result := Self;
end;

function TNeoColorPickerPanel.OnChange(const aValue : TNeoColorChangeEvent) : TNeoColorPickerPanel;
begin
FOnChange := aValue;
Result := Self;
end;

function TNeoColorPickerPanel.OnDestroyed(const aValue : TProc) : TNeoColorPickerPanel;
begin
FOnDestroyed := aValue;
Result := Self;
end;

destructor TNeoColorPickerPanel.Destroy;
var
   LOnDest : TProc;
begin
FIsDestroying := True;
FAnchor      := Nil;
LOnDest      := FOnDestroyed;
FOnDestroyed := Nil;
if Assigned(LOnDest) then
   LOnDest();
inherited Destroy;
end;

function TNeoColorPickerPanel.Done : TNeoColorPickerPanel;
begin
Result := Self;
end;

function TNeoColorPickerPanel.OpaqueRGB : TAlphaColor;
var
   LRec : TAlphaColorRec;
begin
LRec   := TAlphaColorRec(ISHSVToRGB(FHSV));
LRec.A := 255;
Result := LRec.Color;
end;

function TNeoColorPickerPanel.ApplyAlpha(const aRGB : TAlphaColor) : TAlphaColor;
var
   LRec : TAlphaColorRec;
begin
LRec   := TAlphaColorRec(aRGB);
LRec.A := Round(ISClampF(FAlpha, 0, 1) * 255);
Result := LRec.Color;
end;

function TNeoColorPickerPanel.CurrentColor : TAlphaColor;
begin
Result := ApplyAlpha(OpaqueRGB);
end;

procedure TNeoColorPickerPanel.SetColorInternal(const aColor : TAlphaColor; const aEmitChange : Boolean);
begin
FHSV   := ISRGBToHSV(aColor, FHSV.H);
FAlpha := TAlphaColorRec(aColor).A / 255.0;
FColor := CurrentColor;
InvalidateControl;
if aEmitChange then
   EmitColorChange;
end;

procedure TNeoColorPickerPanel.EmitColorChange;
begin
FColor := CurrentColor;
if Assigned(FOnChange) then
   FOnChange(FColor);
end;

procedure TNeoColorPickerPanel.ApplyHSV(const aEmitChange : Boolean);
begin
FHueDegrees := FHSV.H;
FColor      := CurrentColor;
MarkDirty;
InvalidateControl;
if aEmitChange then
   EmitColorChange
else
   FPendingEmit := True;
end;

procedure TNeoColorPickerPanel.UpdateFromSVPoint(const aX, aY : Single);
var
   LLocal : TPointF;
begin
LLocal.X := (aX - FSVRect.Left) / FSVRect.Width;
LLocal.Y := (aY - FSVRect.Top)  / FSVRect.Height;
FHSV.S := ISClampF(LLocal.X, 0, 1);
FHSV.V := 1 - ISClampF(LLocal.Y, 0, 1);
ApplyHSV(False);
end;

procedure TNeoColorPickerPanel.UpdateFromHuePoint(const aY : Single);
var
   LT : Single;
begin
LT         := (aY - FHueRect.Top) / FHueRect.Height;
FHueDegrees := ISHueBarPositionToHue(LT);
FHSV.H     := FHueDegrees;
ApplyHSV(False);
end;

procedure TNeoColorPickerPanel.UpdateFromOpacityPoint(const aX : Single);
var
   LT : Single;
begin
if FOpacityRect.Width <= 0 then
   Exit;
LT     := (aX - FOpacityRect.Left) / FOpacityRect.Width;
FAlpha := ISClampF(LT, 0, 1);
ApplyHSV(False);
end;

function TNeoColorPickerPanel.HitSV(const aX, aY : Single) : Boolean;
begin
Result := FSVRect.Contains(PointF(aX, aY));
end;

function TNeoColorPickerPanel.HitHue(const aX, aY : Single) : Boolean;
var
   LHit : TRectF;
begin
LHit := FHueRect;
LHit.Inflate(6, 0);
Result := LHit.Contains(PointF(aX, aY));
end;

function TNeoColorPickerPanel.HitOpacity(const aX, aY : Single) : Boolean;
var
   LHit : TRectF;
begin
if not FShowOpacity then
   Exit(False);
LHit := FOpacityRect;
LHit.Inflate(0, 4);
Result := LHit.Contains(PointF(aX, aY));
end;

procedure TNeoColorPickerPanel.DrawCheckerboard(const aCanvas : ISkCanvas; const aRect : TRectF;
   const aCell : Single);
begin
ISDrawCheckerboard(aCanvas, aRect, aCell);
end;

procedure TNeoColorPickerPanel.DrawSVField(const aCanvas : ISkCanvas);
var
   LPaint   : ISkPaint;
   LColors  : TArray<TAlphaColor>;
   LPositions : TArray<Single>;
   LPure    : TAlphaColor;
begin
LPure := ISHueStripColor(FHueDegrees);

SetLength(LColors, 2);
SetLength(LPositions, 2);
LColors[0]     := TAlphaColors.White;
LColors[1]     := LPure;
LPositions[0]  := 0;
LPositions[1]  := 1;

LPaint := FDrawPaint;
LPaint.Style := TSkPaintStyle.Fill;
LPaint.Shader := TSkShader.MakeGradientLinear(
   PointF(FSVRect.Left, FSVRect.Top),
   PointF(FSVRect.Right, FSVRect.Top),
   LColors, LPositions, TSkTileMode.Clamp);
aCanvas.DrawRect(FSVRect, LPaint);
LPaint.Shader  := nil;
LPaint.Blender := nil;

LColors[0]     := TAlphaColors.Null;
LColors[1]     := TAlphaColors.Black;
LPaint.Shader  := TSkShader.MakeGradientLinear(
   PointF(FSVRect.Left, FSVRect.Top),
   PointF(FSVRect.Left, FSVRect.Bottom),
   LColors, LPositions, TSkTileMode.Clamp);
LPaint.Blender := TSkBlender.MakeMode(TSkBlendMode.Multiply);
aCanvas.DrawRect(FSVRect, LPaint);
end;

procedure TNeoColorPickerPanel.DrawHueStrip(const aCanvas : ISkCanvas);
const
   HUE_STEPS = 37;
var
   LPaint : ISkPaint;
   I      : Integer;
   LColors: TArray<TAlphaColor>;
   LPos   : TArray<Single>;
   LT     : Single;
begin
SetLength(LColors, HUE_STEPS);
SetLength(LPos, HUE_STEPS);
for I := 0 to HUE_STEPS - 1 do
   begin
   LT         := I / (HUE_STEPS - 1);
   LPos[I]    := LT;
   LColors[I] := ISHueStripColor(ISHueBarPositionToHue(LT));
   end;

LPaint := FDrawPaint;
LPaint.Style := TSkPaintStyle.Fill;
LPaint.Shader := TSkShader.MakeGradientLinear(
   PointF(FHueRect.Left, FHueRect.Top),
   PointF(FHueRect.Left, FHueRect.Bottom),
   LColors, LPos, TSkTileMode.Clamp);
aCanvas.DrawRect(FHueRect, LPaint);
end;

procedure TNeoColorPickerPanel.DrawOpacityTrack(const aCanvas : ISkCanvas);
var
   LPaint : ISkPaint;
   LColors: TArray<TAlphaColor>;
   LPos   : TArray<Single>;
   LRGB   : TAlphaColor;
   LClear : TAlphaColor;
   LRec   : TAlphaColorRec;
begin
if (FOpacityRect.Width <= 0) or (FOpacityRect.Height <= 0) then
   Exit;

DrawCheckerboard(aCanvas, FOpacityRect, 5);

LRGB := OpaqueRGB;
LRec := TAlphaColorRec(LRGB);
LRec.A := 0;
LClear := LRec.Color;
LRec.A := 255;
LRGB := LRec.Color;

SetLength(LColors, 2);
SetLength(LPos, 2);
LColors[0] := LClear;
LColors[1] := LRGB;
LPos[0]    := 0;
LPos[1]    := 1;

LPaint := FDrawPaint;
LPaint.Style := TSkPaintStyle.Fill;
LPaint.Shader := TSkShader.MakeGradientLinear(
   PointF(FOpacityRect.Left, FOpacityRect.Top),
   PointF(FOpacityRect.Right, FOpacityRect.Top),
   LColors, LPos, TSkTileMode.Clamp);
aCanvas.DrawRoundRect(FOpacityRect, 4, 4, LPaint);

LPaint.Shader := nil;
LPaint.Style := TSkPaintStyle.Stroke;
LPaint.Color := $FF9CA3AF;
LPaint.StrokeWidth := 1;
aCanvas.DrawRoundRect(FOpacityRect, 4, 4, LPaint);
end;

procedure TNeoColorPickerPanel.DrawMarkers(const aCanvas : ISkCanvas);
var
   LPaint : ISkPaint;
   LX     : Single;
   LY     : Single;
   LHy    : Single;
   LAx    : Single;
   LColor : TAlphaColor;
begin
LPaint := FDrawPaint;
LPaint.Style       := TSkPaintStyle.Stroke;
LPaint.StrokeWidth := 2;
LPaint.Color       := TAlphaColors.White;
LPaint.AntiAlias   := True;

LX := FSVRect.Left + FHSV.S * FSVRect.Width;
LY := FSVRect.Top  + (1 - FHSV.V) * FSVRect.Height;
aCanvas.DrawCircle(LX, LY, 6, LPaint);
LPaint.Color := $FF111827;
LPaint.StrokeWidth := 1;
aCanvas.DrawCircle(LX, LY, 6, LPaint);

LHy := FHueRect.Top + (FHSV.H / 360) * FHueRect.Height;
aCanvas.DrawLine(FHueRect.Left - 2, LHy, FHueRect.Right + 2, LHy, LPaint);

if FShowOpacity and (FOpacityRect.Width > 0) then
   begin
   LAx := FOpacityRect.Left + ISClampF(FAlpha, 0, 1) * FOpacityRect.Width;
   LPaint.StrokeWidth := 2;
   LPaint.Color := TAlphaColors.White;
   aCanvas.DrawLine(LAx, FOpacityRect.Top - 2, LAx, FOpacityRect.Bottom + 2, LPaint);
   LPaint.StrokeWidth := 1;
   LPaint.Color := $FF111827;
   aCanvas.DrawLine(LAx, FOpacityRect.Top - 2, LAx, FOpacityRect.Bottom + 2, LPaint);
   end;

LColor := CurrentColor;
if FShowOpacity or (TAlphaColorRec(LColor).A < 255) then
   DrawCheckerboard(aCanvas, FPreviewRect, 4);

LPaint := FDrawPaint;
LPaint.Style := TSkPaintStyle.Fill;
LPaint.Color := LColor;
aCanvas.DrawRoundRect(FPreviewRect, 4, 4, LPaint);
LPaint.Style       := TSkPaintStyle.Stroke;
LPaint.Color       := $FF9CA3AF;
LPaint.StrokeWidth := 1;
aCanvas.DrawRoundRect(FPreviewRect, 4, 4, LPaint);
end;

procedure TNeoColorPickerPanel.PaintMidground(const aCanvas : ISkCanvas);
begin
inherited;
DrawSVField(aCanvas);
DrawHueStrip(aCanvas);
if FShowOpacity then
   DrawOpacityTrack(aCanvas);
DrawMarkers(aCanvas);
end;

procedure TNeoColorPickerPanel.MouseDown(const aButton : TMouseButton; const aShift : TShiftState;
   const aX, aY : Single);
begin
inherited;
if HitSV(aX, aY) then
   begin
   FDraggingSV := True;
   TouchManager.SetTouchCapture(Self);
   UpdateFromSVPoint(aX, aY);
   end
else if HitHue(aX, aY) then
   begin
   FDraggingHue := True;
   TouchManager.SetTouchCapture(Self);
   UpdateFromHuePoint(aY);
   end
else if HitOpacity(aX, aY) then
   begin
   FDraggingAlpha := True;
   TouchManager.SetTouchCapture(Self);
   UpdateFromOpacityPoint(aX);
   end;
end;

procedure TNeoColorPickerPanel.MouseMove(const aShift : TShiftState; const aX, aY : Single);
begin
inherited;
if FDraggingSV then
   UpdateFromSVPoint(aX, aY)
else if FDraggingHue then
   UpdateFromHuePoint(aY)
else if FDraggingAlpha then
   UpdateFromOpacityPoint(aX);
end;

procedure TNeoColorPickerPanel.MouseUp(const aButton : TMouseButton; const aShift : TShiftState;
   const aX, aY : Single);
begin
if FDraggingSV or FDraggingHue or FDraggingAlpha then
   begin
   if FPendingEmit then
      EmitColorChange;
   FPendingEmit := False;
   TouchManager.ReleaseTouchCapture(Self);
   end;
FDraggingSV    := False;
FDraggingHue   := False;
FDraggingAlpha := False;
inherited MouseUp(aButton, aShift, aX, aY);
end;

procedure TNeoColorPickerPanel.HidePopup;
begin
Visible(False);
if Assigned(FAnchor) then
   begin
   TNeoColorPopup.NotifyClosed(FAnchor);
   TNeoColorPopup.DetachToAnchor(Self, FAnchor);
   end;
FAnchor := Nil;
FDraggingSV    := False;
FDraggingHue   := False;
FDraggingAlpha := False;
FPendingEmit   := False;
end;

procedure TNeoColorPickerPanel.TogglePopup(aAnchor : TNeoCoreControl);
begin
FAnchor := aAnchor;
if PropVisible then
   HidePopup
else
   begin
   TNeoColorPopup.AttachToFormContainer(Self);
   TNeoColorPopup.PositionRelativeToAnchor(Self, aAnchor);
   Visible(True);
   BringToFront;
   InvalidateControl;
   end;
end;

function TNeoColorPickerPanel.IsPopupVisible : Boolean;
begin
Result := PropVisible;
end;

function TNeoColorPickerPanel.IsInteracting : Boolean;
begin
Result := FDraggingSV or FDraggingHue or FDraggingAlpha;
end;

end.
