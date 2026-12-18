unit NeoUI.VideoPlayer;

{ Aceite (campo) — Android / iOS / Windows:
  Audio local: Source → AutoPlay → Pause → Seek → Play → Ended/Loop
  Video H.264 .mp4: surface/HWND, AutoPlay, Ended, hide pausa
  ScaleFit/Fill em todas as plataformas
  Zoom/Pan + FollowDeviceRotation: Android/iOS (Windows: só Fit/Fill por enquanto)
  Windows fake .avi MJPEG: AppCamera record → Preview }

interface

{$SCOPEDENUMS ON}

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   FMX.Types,
   NeoUI.CoreShape,
   NeoUI.MediaPlayer.Provider,
   NeoUI.Interfaces,
   NeoUI.NativeHole,
   NeoUI.TouchManager,
   NeoUI.Hardware,
   NeoUI.ScreenRotation;

type
   TNeoVideoPlayer = class;

   INeoDSLVideoPlayer = interface
      ['{C0E1002E-5A10-4E21-9B01-00000000002E}']
      function Source(const aURI : String) : TNeoVideoPlayer;
      function AutoPlay(const aValue : Boolean = True) : TNeoVideoPlayer;
      function Loop(const aValue : Boolean = True) : TNeoVideoPlayer;
      function Volume(const aValue : Single) : TNeoVideoPlayer;
      function ScaleMode : TNeoImageScaleModePicker<TNeoVideoPlayer>;
      function ScaleStretch : TNeoVideoPlayer;
      function ScaleFit : TNeoVideoPlayer;
      function ScaleFill : TNeoVideoPlayer;
      function Zoom(const aValue : Single) : TNeoVideoPlayer;
      function MinZoom(const aValue : Single) : TNeoVideoPlayer;
      function MaxZoom(const aValue : Single) : TNeoVideoPlayer;
      function Pan(const aX, aY : Single) : TNeoVideoPlayer;
      function Reset : TNeoVideoPlayer;
      function FollowDeviceRotation(const aValue : Boolean = True) : TNeoVideoPlayer;
      function ContentRotation : TNeoCaptureRotationPicker<TNeoVideoPlayer>;
   End;

   TNeoVideoPlayer = class(TNeoCoreShape, INeoNativeVisibility, INeoTouch, INeoDSLVideoPlayer)
   private
      FProvider              : TNeoMediaPlayerProvider;
      FManagerVisible        : Boolean;
      FScaleMode             : TNeoImageScaleMode;
      FZoom                  : Single;
      FMinZoom               : Single;
      FMaxZoom               : Single;
      FPanX                  : Single;
      FPanY                  : Single;
      FStartZoom             : Single;
      FStartZoomDist         : Single;
      FStartPanX             : Single;
      FStartPanY             : Single;
      FGestureDown           : Boolean;
      FPanLastX              : Single;
      FPanLastY              : Single;
      FIsDown                : Boolean;
      FContentRotation       : TNeoCaptureRotation;
      FFollowDeviceRotation  : Boolean;
      FScreenRotationStarted : Boolean;
      procedure EnsureProvider;
      procedure ApplyNativeVisibility;
      procedure ApplyNativeLayout;
      procedure OnProviderVideoSizeChanged;
      procedure OnDeviceRotationChanged(aRot : TNeoCaptureRotation);
      procedure StartDeviceRotationWatch;
      procedure StopDeviceRotationWatch;
      function  EffectiveVideoSize : TSizeF;
      function  ComputeBaseDestRect : TRectF;
      function  ScaledDestRect : TRectF;
      procedure ClampPan;
      procedure ApplyZoomAt(const aNewZoom : Single; const aAnchor : TPointF);
      procedure SetPropZoom(const aValue : Single);
      procedure SetPropMinZoom(const aValue : Single);
      procedure SetPropMaxZoom(const aValue : Single);
   protected
      procedure Resize; override;
      procedure DoAbsoluteChanged; override;
      procedure SetPropVisible(const aValue : Boolean); override;
      function  NeedsNativeBackgroundHole : Boolean; override;
      procedure PunchNativeBackgroundHole(const aCanvas : ISkCanvas); override;
      procedure OnRadiusChanged; override;
      function  TouchControl : TNeoTouchControl;
      procedure MouseEvent(aType : TNeoTouchType; aX, aY : Single);
      procedure MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); virtual;
      procedure MouseMove(const aShift : TShiftState; const aX, aY : Single); virtual;
      procedure MouseUp(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); virtual;
   public
      constructor Create; override;
      destructor  Destroy; override;
      procedure SetNativeVisible(const aVisible : Boolean);
      procedure ResetView;
      function  Source(const aURI : String) : TNeoVideoPlayer;
      function  AutoPlay(const aValue : Boolean = True) : TNeoVideoPlayer;
      function  Loop(const aValue : Boolean = True) : TNeoVideoPlayer;
      function  Volume(const aValue : Single) : TNeoVideoPlayer;
      function  OnStateChanged(const aProc : TProc<TNeoPlaybackState>) : TNeoVideoPlayer;
      function  OnProgress(const aProc : TProc<Int64, Int64>) : TNeoVideoPlayer;
      function  OnError(const aProc : TProc<String>) : TNeoVideoPlayer;
      function  OnEnded(const aProc : TProc) : TNeoVideoPlayer;
      function  ScaleMode : TNeoImageScaleModePicker<TNeoVideoPlayer>;
      function  ScaleStretch : TNeoVideoPlayer;
      function  ScaleFit : TNeoVideoPlayer;
      function  ScaleFill : TNeoVideoPlayer;
      function  Zoom(const aValue : Single) : TNeoVideoPlayer;
      function  MinZoom(const aValue : Single) : TNeoVideoPlayer;
      function  MaxZoom(const aValue : Single) : TNeoVideoPlayer;
      function  Pan(const aX, aY : Single) : TNeoVideoPlayer;
      function  Reset : TNeoVideoPlayer;
      function  FollowDeviceRotation(const aValue : Boolean = True) : TNeoVideoPlayer;
      function  ContentRotation : TNeoCaptureRotationPicker<TNeoVideoPlayer>;
      procedure Play;
      procedure Pause;
      procedure Stop;
      procedure Seek(const aPositionMs : Int64);
      function  GetDuration : Int64;
      function  GetPosition : Int64;
      function  GetState : TNeoPlaybackState;
      function  BringNativeToFront : TNeoVideoPlayer;
      function  SendNativeToBack : TNeoVideoPlayer;
   end;

implementation

{ TNeoVideoPlayer }

constructor TNeoVideoPlayer.Create;
begin
inherited Create;
FManagerVisible        := True;
FScaleMode             := TNeoImageScaleMode.Fit;
FZoom                  := 1;
FMinZoom               := 1;
FMaxZoom               := 8;
FPanX                  := 0;
FPanY                  := 0;
FStartZoomDist         := 0;
FGestureDown           := False;
FIsDown                := False;
FContentRotation       := TNeoCaptureRotation.crRotation0;
FFollowDeviceRotation  := False;
FScreenRotationStarted := False;
ClipChildren(True);
TouchManager.Subscribe(Self);
EnsureProvider;
end;

destructor TNeoVideoPlayer.Destroy;
begin
StopDeviceRotationWatch;
TouchManager.Unsubscribe(Self);
If Assigned(FProvider) Then
   begin
   FProvider.OnVideoSizeChanged := nil;
   FProvider.Free;
   FProvider := nil;
   end;
inherited Destroy;
end;

procedure TNeoVideoPlayer.EnsureProvider;
begin
If FProvider = nil Then
   begin
   FProvider := CreateNeoMediaPlayerProvider(True);
   FProvider.Setup(Self);
   FProvider.OnVideoSizeChanged := OnProviderVideoSizeChanged;
   ApplyNativeVisibility;
   ApplyNativeLayout;
   end;
end;

procedure TNeoVideoPlayer.OnProviderVideoSizeChanged;
begin
ClampPan;
ApplyNativeLayout;
InvalidateControl;
end;

procedure TNeoVideoPlayer.ApplyNativeVisibility;
begin
If Assigned(FProvider) Then
   FProvider.SetNativeVisible(FManagerVisible And PropVisible);
end;

function TNeoVideoPlayer.EffectiveVideoSize : TSizeF;
var
   LW, LH : Single;
begin
If Assigned(FProvider) And FProvider.HasVideoSize Then
   begin
   LW := FProvider.GetVideoWidth;
   LH := FProvider.GetVideoHeight;
   end
Else
   begin
   { Sem metadata: usa o próprio controle (evita “Fill” falso em 16:9 → Fit depois). }
   LW := Max(1, PropWidth);
   LH := Max(1, PropHeight);
   end;
If FContentRotation In [TNeoCaptureRotation.crRotation90, TNeoCaptureRotation.crRotation270] Then
   begin
   Result.cx := LH;
   Result.cy := LW;
   end
Else
   begin
   Result.cx := LW;
   Result.cy := LH;
   end;
end;

function TNeoVideoPlayer.ComputeBaseDestRect : TRectF;
var
   LRatioS, LRatioD : Single;
   LSize : TSizeF;
   LDstRect : TRectF;
   LVid : TSizeF;
begin
LDstRect := RectF(0, 0, PropWidth, PropHeight);
LVid := EffectiveVideoSize;
If (LVid.cx <= 0) Or (LVid.cy <= 0) Then
   Exit(LDstRect);

Case FScaleMode Of
   TNeoImageScaleMode.Stretch:
      Result := LDstRect;

   TNeoImageScaleMode.Fit:
      Begin
      LRatioS := LVid.cx / Max(1, LVid.cy);
      LRatioD := PropWidth / Max(1, PropHeight);
      If LRatioS > LRatioD Then
         begin
         LSize.cx := PropWidth;
         LSize.cy := PropWidth / LRatioS;
         end
      Else
         begin
         LSize.cy := PropHeight;
         LSize.cx := PropHeight * LRatioS;
         end;
      Result := RectF(0, 0, LSize.cx, LSize.cy).CenterAt(LDstRect);
      End;

   TNeoImageScaleMode.Fill, TNeoImageScaleMode.FillLeading, TNeoImageScaleMode.FillTrailing:
      Begin
      LRatioS := LVid.cx / Max(1, LVid.cy);
      LRatioD := PropWidth / Max(1, PropHeight);
      If LRatioS > LRatioD Then
         begin
         LSize.cy := PropHeight;
         LSize.cx := PropHeight * LRatioS;
         end
      Else
         begin
         LSize.cx := PropWidth;
         LSize.cy := PropWidth / LRatioS;
         end;
      Result := RectF(0, 0, LSize.cx, LSize.cy).CenterAt(LDstRect);
      End;
Else
   Result := LDstRect;
End;
end;

function TNeoVideoPlayer.ScaledDestRect : TRectF;
var
   LBase : TRectF;
   LW, LH, LX, LY : Single;
begin
LBase := ComputeBaseDestRect;
LW := LBase.Width  * FZoom;
LH := LBase.Height * FZoom;
LX := LBase.CenterPoint.X - (LW / 2) + FPanX;
LY := LBase.CenterPoint.Y - (LH / 2) + FPanY;
Result := RectF(LX, LY, LX + LW, LY + LH);
end;

procedure TNeoVideoPlayer.ClampPan;
var
   LBase : TRectF;
   LW, LH, LCx, LCy, LMin, LMax : Single;
begin
LBase := ComputeBaseDestRect;
LW  := LBase.Width  * FZoom;
LH  := LBase.Height * FZoom;
LCx := LBase.CenterPoint.X;
LCy := LBase.CenterPoint.Y;

If LW <= PropWidth Then
   FPanX := (PropWidth / 2) - LCx
Else
   begin
   LMin := PropWidth - LCx - (LW / 2);
   LMax := -LCx + (LW / 2);
   FPanX := EnsureRange(FPanX, LMin, LMax);
   end;

If LH <= PropHeight Then
   FPanY := (PropHeight / 2) - LCy
Else
   begin
   LMin := PropHeight - LCy - (LH / 2);
   LMax := -LCy + (LH / 2);
   FPanY := EnsureRange(FPanY, LMin, LMax);
   end;
end;

procedure TNeoVideoPlayer.ApplyZoomAt(const aNewZoom : Single; const aAnchor : TPointF);
var
   LBase : TRectF;
   LOldW, LOldH, LNewW, LNewH : Single;
   LOldX, LOldY, LU, LV : Single;
   LZoom : Single;
begin
LZoom := EnsureRange(aNewZoom, FMinZoom, FMaxZoom);
If SameValue(LZoom, FZoom, 0.0001) Then Exit;

LBase := ComputeBaseDestRect;
LOldW := LBase.Width  * FZoom;
LOldH := LBase.Height * FZoom;
If (LOldW <= 0) Or (LOldH <= 0) Then
   begin
   FZoom := LZoom;
   ClampPan;
   Exit;
   end;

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
end;

procedure TNeoVideoPlayer.ApplyNativeLayout;
var
   LClip, LContent : TRectF;
   LAbs : TRectF;
   LScale : Single;
   LDeg : Integer;
begin
If not Assigned(FProvider) Then Exit;
If PropScene = nil Then Exit;
If not PropVisible Then Exit;

LAbs := AbsoluteRect;
LClip := LAbs;
LContent := ScaledDestRect;
LContent.Offset(LAbs.Left, LAbs.Top);
LScale := PropScene.GetSceneScale;
LDeg := TNeoScreenRotation.ToDegrees(FContentRotation);
FProvider.UpdateContentBounds(LClip, LContent, LScale, LDeg);
end;

procedure TNeoVideoPlayer.SetPropVisible(const aValue : Boolean);
begin
inherited SetPropVisible(aValue);
ApplyNativeVisibility;
If PropVisible Then
   ApplyNativeLayout;
end;

procedure TNeoVideoPlayer.Resize;
begin
inherited Resize;
If FZoom <= FMinZoom + 0.001 Then
   begin
   FPanX := 0;
   FPanY := 0;
   end;
ClampPan;
ApplyNativeLayout;
end;

procedure TNeoVideoPlayer.DoAbsoluteChanged;
begin
inherited DoAbsoluteChanged;
ApplyNativeLayout;
end;

function TNeoVideoPlayer.NeedsNativeBackgroundHole : Boolean;
begin
{ Windows também: sem buraco o Skia cobre o HWND MCI a cada paint → pisca no Play. }
Result := PropVisible And FManagerVisible And Assigned(FProvider);
end;

procedure TNeoVideoPlayer.PunchNativeBackgroundHole(const aCanvas : ISkCanvas);
var
   LHole : TRectF;
   LBounds : TRectF;
begin
If not NeedsNativeBackgroundHole Then Exit;
If (PropWidth <= 0) Or (PropHeight <= 0) Then Exit;
{ Fit/Fill: furo só na área do vídeo (letterbox continua no Skia). }
LHole := ScaledDestRect;
LBounds := TRectF.Create(0, 0, PropWidth, PropHeight);
LHole := TRectF.Intersect(LHole, LBounds);
If (LHole.Width <= 0) Or (LHole.Height <= 0) Then Exit;
NeoPunchNativeHole(aCanvas, LHole, GetNativeHoleCorners);
end;

procedure TNeoVideoPlayer.OnRadiusChanged;
begin
inherited OnRadiusChanged;
ApplyNativeLayout;
InvalidateControl;
end;

procedure TNeoVideoPlayer.SetNativeVisible(const aVisible : Boolean);
begin
FManagerVisible := aVisible;
ApplyNativeVisibility;
If aVisible And PropVisible Then
   ApplyNativeLayout;
end;

procedure TNeoVideoPlayer.ResetView;
begin
FZoom := EnsureRange(1, FMinZoom, FMaxZoom);
FPanX := 0;
FPanY := 0;
ClampPan;
ApplyNativeLayout;
InvalidateControl;
end;

procedure TNeoVideoPlayer.SetPropZoom(const aValue : Single);
begin
ApplyZoomAt(aValue, PointF(PropWidth / 2, PropHeight / 2));
ApplyNativeLayout;
InvalidateControl;
end;

procedure TNeoVideoPlayer.SetPropMinZoom(const aValue : Single);
begin
FMinZoom := Max(0.1, aValue);
If FZoom < FMinZoom Then
   SetPropZoom(FMinZoom);
end;

procedure TNeoVideoPlayer.SetPropMaxZoom(const aValue : Single);
begin
FMaxZoom := Max(FMinZoom, aValue);
If FZoom > FMaxZoom Then
   SetPropZoom(FMaxZoom);
end;

function TNeoVideoPlayer.TouchControl : TNeoTouchControl;
begin
{$IF Defined(MSWINDOWS)}
Result := TNeoTouchControl.tcClick; { Zoom/pan ainda não no Windows }
{$ELSE}
Result := TNeoTouchControl.tcScrollZoom;
{$ENDIF}
end;

procedure TNeoVideoPlayer.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
var
   LDist : Single;
begin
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
         begin
         LDist := TouchManager.GetGlobalMousePos.X;
         If LDist > 0 Then
            begin
            FZoom := FStartZoom;
            FPanX := FStartPanX;
            FPanY := FStartPanY;
            ApplyZoomAt(FStartZoom * (LDist / FStartZoomDist), PointF(aX, aY));
            ApplyNativeLayout;
            InvalidateControl;
            end;
         end;
      End;

   TNeoTouchType.ttEndZoom:
      Begin
      FStartZoomDist := 0;
      ClampPan;
      ApplyNativeLayout;
      InvalidateControl;
      End;

   TNeoTouchType.ttDown  : MouseDown(TMouseButton.mbLeft, [], aX, aY);
   TNeoTouchType.ttMove  : MouseMove([], aX, aY);
   TNeoTouchType.ttUp    : MouseUp(TMouseButton.mbLeft, [], aX, aY);
   TNeoTouchType.ttCancel:
      Begin
      FGestureDown   := False;
      FStartZoomDist := 0;
      TouchManager.ReleaseTouchCapture(Self);
      End;
End;
end;

procedure TNeoVideoPlayer.MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
begin
FGestureDown := True;
FIsDown      := True;
FPanLastX    := aX;
FPanLastY    := aY;
TouchManager.SetTouchCapture(Self);
end;

procedure TNeoVideoPlayer.MouseMove(const aShift : TShiftState; const aX, aY : Single);
var
   LDx, LDy, LPrevPanX, LPrevPanY : Single;
begin
If FGestureDown Then
   begin
   LDx := aX - FPanLastX;
   LDy := aY - FPanLastY;
   If (Abs(LDx) > 0.5) Or (Abs(LDy) > 0.5) Then
      begin
      LPrevPanX := FPanX;
      LPrevPanY := FPanY;
      FPanX := FPanX + LDx;
      FPanY := FPanY + LDy;
      ClampPan;
      FPanLastX := aX;
      FPanLastY := aY;
      If Hypot(LDx, LDy) > 3 Then
         FIsDown := False;
      If (FPanX <> LPrevPanX) Or (FPanY <> LPrevPanY) Then
         begin
         ApplyNativeLayout;
         InvalidateControl;
         end;
      end;
   end
Else
   begin
   FPanLastX := aX;
   FPanLastY := aY;
   end;
end;

procedure TNeoVideoPlayer.MouseUp(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
begin
FGestureDown := False;
FIsDown      := False;
TouchManager.ReleaseTouchCapture(Self);
end;

procedure TNeoVideoPlayer.OnDeviceRotationChanged(aRot : TNeoCaptureRotation);
begin
If not FFollowDeviceRotation Then Exit;
If FContentRotation = aRot Then Exit;
FContentRotation := aRot;
ClampPan;
ApplyNativeLayout;
InvalidateControl;
end;

procedure TNeoVideoPlayer.StartDeviceRotationWatch;
begin
If FScreenRotationStarted Then Exit;
Hardware.ScreenRotation
   .OnChanged(OnDeviceRotationChanged)
   .Start;
FScreenRotationStarted := True;
FContentRotation := Hardware.ScreenRotation.Current;
end;

procedure TNeoVideoPlayer.StopDeviceRotationWatch;
begin
If not FScreenRotationStarted Then Exit;
Hardware.ScreenRotation.Stop;
FScreenRotationStarted := False;
end;

function TNeoVideoPlayer.Source(const aURI : String) : TNeoVideoPlayer;
begin
EnsureProvider;
ResetView;
FProvider.SetSource(TNeoMediaSource.FromPath(aURI));
{ Tamanho já resolvido no SetSource — aplica Fit/Fill já com aspect correto. }
ApplyNativeLayout;
InvalidateControl;
Result := Self;
end;

function TNeoVideoPlayer.AutoPlay(const aValue : Boolean) : TNeoVideoPlayer;
begin
EnsureProvider;
FProvider.SetAutoPlay(aValue);
Result := Self;
end;

function TNeoVideoPlayer.Loop(const aValue : Boolean) : TNeoVideoPlayer;
begin
EnsureProvider;
FProvider.SetLoop(aValue);
Result := Self;
end;

function TNeoVideoPlayer.Volume(const aValue : Single) : TNeoVideoPlayer;
begin
EnsureProvider;
FProvider.SetVolume(aValue);
Result := Self;
end;

function TNeoVideoPlayer.OnStateChanged(const aProc : TProc<TNeoPlaybackState>) : TNeoVideoPlayer;
begin
EnsureProvider;
FProvider.OnStateChanged := aProc;
Result := Self;
end;

function TNeoVideoPlayer.OnProgress(const aProc : TProc<Int64, Int64>) : TNeoVideoPlayer;
begin
EnsureProvider;
FProvider.OnProgress := aProc;
Result := Self;
end;

function TNeoVideoPlayer.OnError(const aProc : TProc<String>) : TNeoVideoPlayer;
begin
EnsureProvider;
FProvider.OnError := aProc;
Result := Self;
end;

function TNeoVideoPlayer.OnEnded(const aProc : TProc) : TNeoVideoPlayer;
begin
EnsureProvider;
FProvider.OnEnded := aProc;
Result := Self;
end;

Function TNeoVideoPlayer.ScaleMode : TNeoImageScaleModePicker<TNeoVideoPlayer>;
Begin
Result := TNeoImageScaleModePicker<TNeoVideoPlayer>.Create(
   Procedure(aValue : TNeoImageScaleMode)
   Begin
   FScaleMode := aValue;
   ClampPan;
   ApplyNativeLayout;
   InvalidateControl;
   End, Self);
End;

function TNeoVideoPlayer.ScaleStretch : TNeoVideoPlayer;
begin
Result := ScaleMode.Stretch;
end;

function TNeoVideoPlayer.ScaleFit : TNeoVideoPlayer;
begin
Result := ScaleMode.Fit;
end;

function TNeoVideoPlayer.ScaleFill : TNeoVideoPlayer;
begin
Result := ScaleMode.Fill;
end;

function TNeoVideoPlayer.Zoom(const aValue : Single) : TNeoVideoPlayer;
begin
SetPropZoom(aValue);
Result := Self;
end;

function TNeoVideoPlayer.MinZoom(const aValue : Single) : TNeoVideoPlayer;
begin
SetPropMinZoom(aValue);
Result := Self;
end;

function TNeoVideoPlayer.MaxZoom(const aValue : Single) : TNeoVideoPlayer;
begin
SetPropMaxZoom(aValue);
Result := Self;
end;

function TNeoVideoPlayer.Pan(const aX, aY : Single) : TNeoVideoPlayer;
begin
FPanX := aX;
FPanY := aY;
ClampPan;
ApplyNativeLayout;
InvalidateControl;
Result := Self;
end;

function TNeoVideoPlayer.Reset : TNeoVideoPlayer;
begin
ResetView;
Result := Self;
end;

function TNeoVideoPlayer.FollowDeviceRotation(const aValue : Boolean) : TNeoVideoPlayer;
begin
Result := Self;
{$IF Defined(MSWINDOWS)}
{ Windows: só ScaleFit/Fill por enquanto — ignora rotação por sensor. }
FFollowDeviceRotation := False;
FContentRotation := TNeoCaptureRotation.crRotation0;
Exit;
{$ENDIF}
If FFollowDeviceRotation = aValue Then Exit;
FFollowDeviceRotation := aValue;
If aValue Then
   begin
   StartDeviceRotationWatch;
   OnDeviceRotationChanged(Hardware.ScreenRotation.Current);
   end
Else
   begin
   StopDeviceRotationWatch;
   FContentRotation := TNeoCaptureRotation.crRotation0;
   ClampPan;
   ApplyNativeLayout;
   end;
end;

Function TNeoVideoPlayer.ContentRotation : TNeoCaptureRotationPicker<TNeoVideoPlayer>;
Begin
Result := TNeoCaptureRotationPicker<TNeoVideoPlayer>.Create(
   Procedure(aValue : TNeoCaptureRotation)
   Begin
   {$IF Defined(MSWINDOWS)}
   FFollowDeviceRotation := False;
   FContentRotation      := TNeoCaptureRotation.crRotation0;
   ClampPan;
   ApplyNativeLayout;
   Exit;
   {$ENDIF}
   FFollowDeviceRotation := False;
   StopDeviceRotationWatch;
   FContentRotation := aValue;
   ClampPan;
   ApplyNativeLayout;
   InvalidateControl;
   End, Self);
End;

procedure TNeoVideoPlayer.Play;
begin
EnsureProvider;
FProvider.Play;
end;

procedure TNeoVideoPlayer.Pause;
begin
EnsureProvider;
FProvider.Pause;
end;

procedure TNeoVideoPlayer.Stop;
begin
EnsureProvider;
FProvider.Stop;
end;

procedure TNeoVideoPlayer.Seek(const aPositionMs : Int64);
begin
EnsureProvider;
FProvider.Seek(aPositionMs);
end;

function TNeoVideoPlayer.GetDuration : Int64;
begin
EnsureProvider;
Result := FProvider.GetDuration;
end;

function TNeoVideoPlayer.GetPosition : Int64;
begin
EnsureProvider;
Result := FProvider.GetPosition;
end;

function TNeoVideoPlayer.GetState : TNeoPlaybackState;
begin
EnsureProvider;
Result := FProvider.GetState;
end;

function TNeoVideoPlayer.BringNativeToFront : TNeoVideoPlayer;
var
   LNative : INeoNativeZOrderControl;
begin
If PropVisible And FManagerVisible And Supports(FProvider, INeoNativeZOrderControl, LNative) Then
   LNative.BringNativeToFront;
Result := Self;
end;

function TNeoVideoPlayer.SendNativeToBack : TNeoVideoPlayer;
var
   LNative : INeoNativeZOrderControl;
begin
If Supports(FProvider, INeoNativeZOrderControl, LNative) Then
   LNative.SendNativeToBack;
Result := Self;
end;

end.
