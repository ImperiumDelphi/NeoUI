unit NeoUI.TrackBar;

interface

uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   System.Skia, FMX.Skia,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.TouchManager,
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

type
   TNeoTrackBar = class;

   INeoDSLTrackBar = interface
      ['{C0E10032-5A10-4E21-9B01-000000000032}']
      function MinValue(const aValue : Single) : TNeoTrackBar;
      function MaxValue(const aValue : Single) : TNeoTrackBar;
      function Value(const aValue : Single) : TNeoTrackBar;
      function SnapToTicks(const aValue : Boolean = True) : TNeoTrackBar;
      function Frequency(const aValue : Single) : TNeoTrackBar;
      function OrientationHorizontal : TNeoTrackBar;
      function OrientationVertical : TNeoTrackBar;
      function TrackThickness(const aValue : Single) : TNeoTrackBar;
      function ThumbSize(const aValue : Single) : TNeoTrackBar;
      function TrackColor(const aValue : TAlphaColor) : TNeoTrackBar;
      function ActiveColor(const aValue : TAlphaColor) : TNeoTrackBar;
      function ThumbColor(const aValue : TAlphaColor) : TNeoTrackBar;
      function Colors(const aTrack, aActive, aThumb : TAlphaColor) : TNeoTrackBar;
      function AsProgressBar(const aValue : Boolean = True) : TNeoTrackBar;
   End;

   TNeoTrackBar = class(TNeoClickableWidget, INeoDSLTrackBar)
   strict private
      FMin            : Single;
      FMax            : Single;
      FValue          : Single;
      FSnapToTicks    : Boolean;
      FFrequency      : Single;
      FHorizontal     : Boolean;
      FTrackThickness : Single;
      FThumbSize      : Single;
      FTrackColor     : TAlphaColor;
      FActiveColor    : TAlphaColor;
      FThumbColor     : TAlphaColor;
      FThumbBorderClr : TAlphaColor;
      FThumbBorderW   : Single;
      FLockTrack      : Boolean;
      FLockActive     : Boolean;
      FLockThumb      : Boolean;
      FOnChange       : TProc<Single>;
      FOnTracking     : TProc<Single>;
      FDragging       : Boolean;
      FIsProgressBar  : Boolean;
      FPaint          : ISkPaint;
      FThumbRect      : TRectF;

      procedure SetMin(const aValue : Single);
      procedure SetMax(const aValue : Single);
      procedure SetValueInternal(const aValue : Single; const aTracking : Boolean; const aCommit : Boolean);
      function  NormalizeValue(const aValue : Single) : Single;
      function  ValueToPoint(const aValue : Single) : TPointF;
      function  PointToValue(const aX, aY : Single) : Single;
      procedure UpdateThumbRect;
      function  GetTrackHitRect : TRectF;
      function  IsOnTrack(const aX, aY : Single) : Boolean;
      procedure StartDrag(const aX, aY : Single);
      procedure UpdateDrag(const aX, aY : Single);
      procedure EndDrag(const aX, aY : Single; const aCommit : Boolean);
      procedure PaintNeumorphism(const aCanvas : ISkCanvas; const aThumbCenter : TPointF);
   protected
      procedure PaintMidground(const aCanvas : ISkCanvas); override;
      procedure Resize; override;
      procedure ApplyThemeColors; override;
      procedure MouseEvent(aType : TNeoTouchType; aX, aY : Single); override;
      procedure MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); override;
      procedure MouseMove(const aShift : TShiftState; const aX, aY : Single); override;
      procedure MouseUp(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); override;
   public
      constructor Create; override;
      destructor Destroy; override;

      function MinValue(const aValue : Single) : TNeoTrackBar;
      function MaxValue(const aValue : Single) : TNeoTrackBar;
      function Value(const aValue : Single) : TNeoTrackBar;
      function SnapToTicks(const aValue : Boolean = True) : TNeoTrackBar;
      function Frequency(const aValue : Single) : TNeoTrackBar;
      function OrientationHorizontal : TNeoTrackBar;
      function OrientationVertical   : TNeoTrackBar;
      function TrackThickness(const aValue : Single) : TNeoTrackBar;
      function ThumbSize(const aValue : Single) : TNeoTrackBar;
      function TrackColor(const aValue : TAlphaColor) : TNeoTrackBar;
      function ActiveColor(const aValue : TAlphaColor) : TNeoTrackBar;
      function ThumbColor(const aValue : TAlphaColor) : TNeoTrackBar;
      function Colors(const aTrack, aActive, aThumb : TAlphaColor) : TNeoTrackBar;
      function OnChange(const aValue : TProc<Single>) : TNeoTrackBar;
      function OnTracking(const aValue : TProc<Single>) : TNeoTrackBar;
      function AsProgressBar(const aValue : Boolean = True) : TNeoTrackBar;
      function Role : TNeoRoleBuilder<TNeoTrackBar>; overload;
      function Done : TNeoTrackBar;

      property PropValue       : Single       read FValue;
   end;

implementation

constructor TNeoTrackBar.Create;
begin
inherited Create;
FMin            := 0;
FMax            := 100;
FValue          := 25;
FSnapToTicks    := False;
FFrequency      := 1;
FHorizontal     := True;
FTrackThickness := 6;
FThumbSize      := 18;
FDragging       := False;
FIsProgressBar  := False;
PropWidth       := 220;
PropHeight      := 40;
TouchMode.Manual;
UseThemeBackground(False);
UseThemeBorder(False);
UseThemeShadows(False);
Background.None.BorderNone.Done;
SetRole(TNeoRole.nrPrimary);
FPaint := TSkPaint.Create;
FPaint.AntiAlias := True;
ApplyThemeColors;
UpdateThumbRect;
end;

destructor TNeoTrackBar.Destroy;
begin
if FDragging then
   TouchManager.ReleaseTouchCapture(Self);
inherited;
end;

procedure TNeoTrackBar.SetMin(const aValue : Single);
begin
if SameValue(FMin, aValue) then Exit;
FMin := aValue;
if FMax < FMin then
   FMax := FMin;
SetValueInternal(FValue, False, False);
end;

procedure TNeoTrackBar.SetMax(const aValue : Single);
begin
if SameValue(FMax, aValue) then Exit;
FMax := aValue;
if FMax < FMin then
   FMin := FMax;
SetValueInternal(FValue, False, False);
end;

function TNeoTrackBar.NormalizeValue(const aValue : Single) : Single;
var
   LRange : Single;
begin
Result := EnsureRange(aValue, FMin, FMax);
if FSnapToTicks and (FFrequency > 0) then
   begin
   LRange := Result - FMin;
   Result := FMin + Round(LRange / FFrequency) * FFrequency;
   Result := EnsureRange(Result, FMin, FMax);
   end;
end;

procedure TNeoTrackBar.SetValueInternal(const aValue : Single; const aTracking : Boolean; const aCommit : Boolean);
var
   LValue : Single;
begin
LValue := NormalizeValue(aValue);
if SameValue(FValue, LValue, 0.0001) then Exit;
FValue := LValue;
UpdateThumbRect;
if aTracking and Assigned(FOnTracking) then
   FOnTracking(FValue);
if aCommit and Assigned(FOnChange) then
   FOnChange(FValue);
InvalidateControl;
end;

function TNeoTrackBar.ValueToPoint(const aValue : Single) : TPointF;
var
   LTrackStart : Single;
   LTrackEnd   : Single;
   LRatio      : Single;
begin
if SameValue(FMax, FMin) then
   LRatio := 0
else
   LRatio := (NormalizeValue(aValue) - FMin) / (FMax - FMin);

if FHorizontal then
   begin
   LTrackStart := FThumbSize * 0.5;
   LTrackEnd   := PropWidth - (FThumbSize * 0.5);
   Result := PointF(LTrackStart + ((LTrackEnd - LTrackStart) * LRatio), PropHeight * 0.5);
   end
else
   begin
   LTrackStart := FThumbSize * 0.5;
   LTrackEnd   := PropHeight - (FThumbSize * 0.5);
   Result := PointF(PropWidth * 0.5, LTrackEnd - ((LTrackEnd - LTrackStart) * LRatio));
   end;
end;

function TNeoTrackBar.PointToValue(const aX, aY : Single) : Single;
var
   LTrackStart : Single;
   LTrackEnd   : Single;
   LRatio      : Single;
begin
if FHorizontal then
   begin
   LTrackStart := FThumbSize * 0.5;
   LTrackEnd   := PropWidth - (FThumbSize * 0.5);
   if SameValue(LTrackEnd, LTrackStart) then
      LRatio := 0
   else
      LRatio := EnsureRange((aX - LTrackStart) / (LTrackEnd - LTrackStart), 0, 1);
   end
else
   begin
   LTrackStart := FThumbSize * 0.5;
   LTrackEnd   := PropHeight - (FThumbSize * 0.5);
   if SameValue(LTrackEnd, LTrackStart) then
      LRatio := 0
   else
      LRatio := EnsureRange((LTrackEnd - aY) / (LTrackEnd - LTrackStart), 0, 1);
   end;
Result := FMin + ((FMax - FMin) * LRatio);
end;

procedure TNeoTrackBar.UpdateThumbRect;
var
   P : TPointF;
   R : Single;
begin
P := ValueToPoint(FValue);
R := FThumbSize * 0.5;
FThumbRect := RectF(P.X - R, P.Y - R, P.X + R, P.Y + R);
end;

function TNeoTrackBar.GetTrackHitRect : TRectF;
var
   LTrackStart : TPointF;
   LTrackEnd   : TPointF;
begin
if FHorizontal then
   begin
   LTrackStart := PointF(FThumbSize * 0.5, PropHeight * 0.5);
   LTrackEnd   := PointF(PropWidth - (FThumbSize * 0.5), PropHeight * 0.5);
   Result := RectF(LTrackStart.X, 0, LTrackEnd.X, PropHeight);
   end
else
   begin
   LTrackStart := PointF(PropWidth * 0.5, PropHeight - (FThumbSize * 0.5));
   LTrackEnd   := PointF(PropWidth * 0.5, FThumbSize * 0.5);
   Result := RectF(0, LTrackEnd.Y, PropWidth, LTrackStart.Y);
   end;
Result.Inflate(8, 8);
end;

function TNeoTrackBar.IsOnTrack(const aX, aY : Single) : Boolean;
begin
Result := GetTrackHitRect.Contains(PointF(aX, aY));
end;

procedure TNeoTrackBar.StartDrag(const aX, aY : Single);
begin
FDragging := True;
TouchManager.SetTouchCapture(Self);
UpdateDrag(aX, aY);
end;

procedure TNeoTrackBar.UpdateDrag(const aX, aY : Single);
begin
SetValueInternal(PointToValue(aX, aY), True, False);
end;

procedure TNeoTrackBar.EndDrag(const aX, aY : Single; const aCommit : Boolean);
begin
if not FDragging then
   Exit;
SetValueInternal(PointToValue(aX, aY), True, False);
if aCommit and Assigned(FOnChange) then
   FOnChange(FValue);
FDragging := False;
TouchManager.ReleaseTouchCapture(Self);
InvalidateControl;
end;

procedure TNeoTrackBar.Resize;
begin
inherited;
UpdateThumbRect;
InvalidateControl;
end;

procedure TNeoTrackBar.ApplyThemeColors;
var
   LTrack : TNeoTrackVisualSpec;
begin
inherited ApplyThemeColors;
FUseThemeBackground := False;
FBgColor := TAlphaColors.Null;

LTrack := NeoTheme.ActiveRole(FRole).Bars.TrackBar;

if not FLockTrack then
   begin
   if LTrack.TrackColor <> TAlphaColors.Null then
      FTrackColor := LTrack.TrackColor
   else
      FTrackColor := NeoTheme.ActiveRole(FRole).Panels.Secondary.Background.BorderColor;
   end;

if not FLockActive then
   begin
   if LTrack.ActiveTrackColor <> TAlphaColors.Null then
      FActiveColor := LTrack.ActiveTrackColor
   else
      FActiveColor := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
   end;

if not FLockThumb then
   FThumbColor := LTrack.ThumbColor;

FThumbBorderClr := LTrack.ThumbBorder.BorderColor;
FThumbBorderW   := LTrack.ThumbBorder.Thickness;

InvalidateControl;
end;

procedure TNeoTrackBar.PaintNeumorphism(const aCanvas : ISkCanvas; const aThumbCenter : TPointF);
var
   LGrooveH    : Single;
   LGrooveRect : TRectF;
   LFillRect   : TRectF;
   LActiveClr  : TAlphaColor;
begin
LGrooveH := Max(8.0, FTrackThickness + 2.0);
if FLockActive then
   LActiveClr := FActiveColor
else
   LActiveClr := TNeoNeu.ActiveAccentColor;

if FHorizontal then
   begin
   LGrooveRect := RectF(FThumbSize * 0.5, (PropHeight - LGrooveH) * 0.5,
                        PropWidth - FThumbSize * 0.5, (PropHeight + LGrooveH) * 0.5);
   TNeoNeu.DrawInsetRect(aCanvas, LGrooveRect, LGrooveH * 0.5, TNeoNeuDepth.ndDeep);
   if FIsProgressBar and (aThumbCenter.X > LGrooveRect.Left + 2.0) then
      begin
      LFillRect := RectF(LGrooveRect.Left + 1.5, LGrooveRect.Top + 1.5,
                         Min(LGrooveRect.Right - 1.5, aThumbCenter.X), LGrooveRect.Bottom - 1.5);
      if LFillRect.Width > 1.0 then
         begin
         FPaint.Reset;
         FPaint.AntiAlias := True;
         FPaint.Style     := TSkPaintStyle.Fill;
         FPaint.Color     := LActiveClr;
         FPaint.AlphaF    := 0.85;
         aCanvas.DrawRoundRect(LFillRect, LFillRect.Height * 0.5, LFillRect.Height * 0.5, FPaint);
         end;
      end;
   end
else
   begin
   LGrooveRect := RectF((PropWidth - LGrooveH) * 0.5, FThumbSize * 0.5,
                        (PropWidth + LGrooveH) * 0.5, PropHeight - FThumbSize * 0.5);
   TNeoNeu.DrawInsetRect(aCanvas, LGrooveRect, LGrooveH * 0.5, TNeoNeuDepth.ndDeep);
   if FIsProgressBar and (aThumbCenter.Y < LGrooveRect.Bottom - 2.0) then
      begin
      LFillRect := RectF(LGrooveRect.Left + 1.5, Max(LGrooveRect.Top + 1.5, aThumbCenter.Y),
                         LGrooveRect.Right - 1.5, LGrooveRect.Bottom - 1.5);
      if LFillRect.Height > 1.0 then
         begin
         FPaint.Reset;
         FPaint.AntiAlias := True;
         FPaint.Style     := TSkPaintStyle.Fill;
         FPaint.Color     := LActiveClr;
         FPaint.AlphaF    := 0.85;
         aCanvas.DrawRoundRect(LFillRect, LFillRect.Width * 0.5, LFillRect.Width * 0.5, FPaint);
         end;
      end;
   end;

if not FIsProgressBar then
   TNeoNeu.DrawRaisedSphere(aCanvas, aThumbCenter, FThumbSize * 0.5, LActiveClr, False);
end;

procedure TNeoTrackBar.PaintMidground(const aCanvas : ISkCanvas);
var
   LThumbCenter : TPointF;
   LTrackStart  : TPointF;
   LTrackEnd    : TPointF;
begin
inherited;
UpdateThumbRect;
LThumbCenter := ValueToPoint(FValue);
if NeoTheme.Style = TNeoThemeStyle.tsNeumorphism then
   begin
   PaintNeumorphism(aCanvas, LThumbCenter);
   Exit;
   end;
  if FHorizontal then
     begin
     LTrackStart := PointF(FThumbSize * 0.5 + (FTrackThickness * 0.5), PropHeight * 0.5);
     LTrackEnd   := PointF(PropWidth - (FThumbSize * 0.5) - (FTrackThickness * 0.5), PropHeight * 0.5);
     end
  else
     begin
     LTrackStart := PointF(PropWidth * 0.5, PropHeight - (FThumbSize * 0.5) - (FTrackThickness * 0.5));
     LTrackEnd   := PointF(PropWidth * 0.5, FThumbSize * 0.5 + (FTrackThickness * 0.5));
     end;

FPaint.Style := TSkPaintStyle.Stroke;
FPaint.StrokeCap := TSkStrokeCap.Round;
FPaint.StrokeWidth := FTrackThickness;

FPaint.Color := FTrackColor;
aCanvas.DrawLine(LTrackStart, LTrackEnd, FPaint);

FPaint.Color := FActiveColor;
if FHorizontal then
   begin
   if LThumbCenter.X > LTrackStart.X then
      aCanvas.DrawLine(LTrackStart, PointF(LThumbCenter.X, LThumbCenter.Y), FPaint);
   end
else
   begin
   if LThumbCenter.Y < LTrackStart.Y then
      aCanvas.DrawLine(LTrackStart, PointF(LThumbCenter.X, LThumbCenter.Y), FPaint);
   end;

if not FIsProgressBar then
   begin
   FPaint.Style := TSkPaintStyle.Fill;
   FPaint.Color := FThumbColor;
   aCanvas.DrawCircle(LThumbCenter.X, LThumbCenter.Y, FThumbSize * 0.5, FPaint);
   if (FThumbBorderClr <> TAlphaColors.Null) and (FThumbBorderW > 0) then
      begin
      FPaint.Style       := TSkPaintStyle.Stroke;
      FPaint.StrokeWidth := FThumbBorderW;
      FPaint.Color       := FThumbBorderClr;
      aCanvas.DrawCircle(LThumbCenter.X, LThumbCenter.Y, Max(1.0, FThumbSize * 0.5 - FThumbBorderW * 0.5), FPaint);
      end;
   end;
end;

procedure TNeoTrackBar.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
begin
if FIsProgressBar then Exit;
if FDragging then
   begin
   case aType of
      TNeoTouchType.ttUp:
         begin
         EndDrag(aX, aY, True);
         inherited MouseEvent(aType, aX, aY);
         Exit;
         end;
      TNeoTouchType.ttCancel:
         begin
         EndDrag(aX, aY, False);
         Exit;
         end;
      TNeoTouchType.ttLeave:
         Exit;
      end;
   end;
inherited MouseEvent(aType, aX, aY);
end;

procedure TNeoTrackBar.MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
begin
inherited;
if FIsProgressBar then Exit;
if aButton <> TMouseButton.mbLeft then Exit;
if not IsOnTrack(aX, aY) then Exit;
StartDrag(aX, aY);
end;

procedure TNeoTrackBar.MouseMove(const aShift : TShiftState; const aX, aY : Single);
begin
inherited;
if FIsProgressBar then Exit;
if FDragging then
   UpdateDrag(aX, aY);
end;

procedure TNeoTrackBar.MouseUp(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
begin
inherited;
if FIsProgressBar then Exit;
end;

function TNeoTrackBar.MinValue(const aValue : Single) : TNeoTrackBar;
begin
SetMin(aValue);
Result := Self;
end;

function TNeoTrackBar.MaxValue(const aValue : Single) : TNeoTrackBar;
begin
SetMax(aValue);
Result := Self;
end;

function TNeoTrackBar.Value(const aValue : Single) : TNeoTrackBar;
begin
SetValueInternal(aValue, False, True);
Result := Self;
end;

function TNeoTrackBar.SnapToTicks(const aValue : Boolean) : TNeoTrackBar;
begin
FSnapToTicks := aValue;
SetValueInternal(FValue, False, False);
Result := Self;
end;

function TNeoTrackBar.Frequency(const aValue : Single) : TNeoTrackBar;
begin
FFrequency := Max(0, aValue);
SetValueInternal(FValue, False, False);
Result := Self;
end;

function TNeoTrackBar.OrientationHorizontal : TNeoTrackBar;
begin
FHorizontal := True;
UpdateThumbRect;
InvalidateControl;
Result := Self;
end;

function TNeoTrackBar.OrientationVertical : TNeoTrackBar;
begin
FHorizontal := False;
UpdateThumbRect;
InvalidateControl;
Result := Self;
end;

function TNeoTrackBar.TrackThickness(const aValue : Single) : TNeoTrackBar;
begin
FTrackThickness := Max(1, aValue);
InvalidateControl;
Result := Self;
end;

function TNeoTrackBar.ThumbSize(const aValue : Single) : TNeoTrackBar;
begin
FThumbSize := Max(8, aValue);
UpdateThumbRect;
InvalidateControl;
Result := Self;
end;

function TNeoTrackBar.TrackColor(const aValue : TAlphaColor) : TNeoTrackBar;
begin
FLockTrack := True;
FTrackColor := aValue;
InvalidateControl;
Result := Self;
end;

function TNeoTrackBar.ActiveColor(const aValue : TAlphaColor) : TNeoTrackBar;
begin
FLockActive := True;
FActiveColor := aValue;
InvalidateControl;
Result := Self;
end;

function TNeoTrackBar.ThumbColor(const aValue : TAlphaColor) : TNeoTrackBar;
begin
FLockThumb := True;
FThumbColor := aValue;
InvalidateControl;
Result := Self;
end;

function TNeoTrackBar.Colors(const aTrack, aActive, aThumb : TAlphaColor) : TNeoTrackBar;
begin
Result := Self
   .TrackColor(aTrack)
   .ActiveColor(aActive)
   .ThumbColor(aThumb);
end;

function TNeoTrackBar.OnChange(const aValue : TProc<Single>) : TNeoTrackBar;
begin
FOnChange := aValue;
Result := Self;
end;

function TNeoTrackBar.OnTracking(const aValue : TProc<Single>) : TNeoTrackBar;
begin
FOnTracking := aValue;
Result := Self;
end;

function TNeoTrackBar.AsProgressBar(const aValue : Boolean) : TNeoTrackBar;
begin
FIsProgressBar := aValue;
if aValue then
   begin
   FThumbSize  := 0;
   HitTest(False);
   end
else
   begin
   FThumbSize  := 18;
   HitTest(True);
   end;
UpdateThumbRect;
InvalidateControl;
Result := Self;
end;

function TNeoTrackBar.Role : TNeoRoleBuilder<TNeoTrackBar>;
begin
Result := TNeoRoleBuilder<TNeoTrackBar>.Create(Self);
end;

function TNeoTrackBar.Done : TNeoTrackBar;
begin
Result := Self;
end;

end.
