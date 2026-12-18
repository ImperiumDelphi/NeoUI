unit NeoUI.WavyTracker;

interface

uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   System.Math.Vectors, System.Skia, FMX.Skia, FMX.Types,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.TouchManager,
   NeoUI.Theme,
   NeoUI.Ani,
   NeoUI.Style.Neumorphism;

type

   TNeoWavyTracker = class;

   TNeoWavyThumbStylePicker<T> = class
   private
      FApply : TProc<TNeoWavyThumbStyle>;
      FBack  : T;
      function Pick(aValue : TNeoWavyThumbStyle) : T;
   public
      constructor Create(aApply : TProc<TNeoWavyThumbStyle>; aBack : T);
      function Circle : T;
      function Diamond : T;
      function Barb : T;
   end;

   TNeoWavyAmplitudeStylePicker<T> = class
   private
      FApply : TProc<TNeoWavyAmplitudeStyle>;
      FBack  : T;
      function Pick(aValue : TNeoWavyAmplitudeStyle) : T;
   public
      constructor Create(aApply : TProc<TNeoWavyAmplitudeStyle>; aBack : T);
      function Fixed : T;
      function Incremental : T;
   end;

   INeoDSLWavyTracker = interface
      ['{C0E10036-5A10-4E21-9B01-000000000036}']
      function Progress(const aValue: Single): TNeoWavyTracker;
      function Amplitude(const aValue: Single): TNeoWavyTracker;
      function Wavelength(const aValue: Single): TNeoWavyTracker;
      function WaveSpeed(const aValue: Single): TNeoWavyTracker;
      function WaveStroke(const aValue: Single): TNeoWavyTracker;
      function TrackStroke(const aValue: Single): TNeoWavyTracker;
      function ThumbStyle : TNeoWavyThumbStylePicker<TNeoWavyTracker>;
      function ThumbGap(const aValue: Single): TNeoWavyTracker;
      function AmplitudeStyle : TNeoWavyAmplitudeStylePicker<TNeoWavyTracker>;
      function TerminalDot(const aValue: Boolean): TNeoWavyTracker;
      function TerminalDotSize(const aValue: Single): TNeoWavyTracker;
      function TerminalDotGap(const aValue: Single): TNeoWavyTracker;
      function WaveColor(const aValue: TAlphaColor): TNeoWavyTracker;
      function TrackColor(const aValue: TAlphaColor): TNeoWavyTracker;
      function ThumbColor(const aValue: TAlphaColor): TNeoWavyTracker;
   End;

   TNeoWavyTracker = class(TNeoClickableWidget, INeoDSLWavyTracker)
   strict private
      FProgress        : Single;
      FAmplitude       : Single;
      FWavelength      : Single;
      FWaveSpeed       : Single;
      FWaveStroke      : Single;
      FTrackStroke     : Single;
      FThumbStyle      : TNeoWavyThumbStyle;
      FThumbGap        : Single;
      FAmpStyle        : TNeoWavyAmplitudeStyle;
      FTerminalDot     : Boolean;
      FTerminalDotSize : Single;
      FTerminalDotGap  : Single;
      FTrackColor      : TAlphaColor;
      FWaveColor       : TAlphaColor;
      FThumbColor      : TAlphaColor;
      FLockTrack       : Boolean;
      FLockWave        : Boolean;
      FLockThumb       : Boolean;
      FWaveOffset      : Single;
      FMoveAniID       : Integer;
      FProgressAniID   : Integer;
      FRunRequested    : Boolean;
      FWavePath        : ISkPath;
      FPaint           : ISkPaint;
      FWaveBuilder     : ISkPathBuilder;
      FThumbBuilder    : ISkPathBuilder;
      FPathDirty       : Boolean;
      FChange          : TProc<Single>;
      FChangeTrack     : TProc<Single>;

      Procedure ApplyThumbStyle(aValue : TNeoWavyThumbStyle);
      Procedure ApplyAmplitudeStyle(aValue : TNeoWavyAmplitudeStyle);
      Procedure RebuildPath;
      Procedure DrawTracker(const aCanvas : ISkCanvas);
      Function  CalculateProgress(const aX : Single) : Single;
   protected
      Procedure PaintMidground(const aCanvas : ISkCanvas); Override;
      Procedure Resize; Override;
      Procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseMove(Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure ApplyThemeColors; Override;
      Procedure RenderViewChanged(const aInView : Boolean); Override;
   public
      Constructor Create; Override;
      Destructor Destroy; Override;
      Function Start : TNeoWavyTracker;
      Function Stop  : TNeoWavyTracker;

      Function Role : TNeoRoleBuilder<TNeoWavyTracker>; Overload;
      Function Panel : TNeoPanelKindBuilder<TNeoWavyTracker>;

      Function Progress         (const aValue : Single)                : TNeoWavyTracker;
      Function Amplitude        (const aValue : Single)                : TNeoWavyTracker;
      Function Wavelength       (const aValue : Single)                : TNeoWavyTracker;
      Function WaveSpeed        (const aValue : Single)                : TNeoWavyTracker;
      Function WaveStroke       (const aValue : Single)                : TNeoWavyTracker;
      Function TrackStroke      (const aValue : Single)                : TNeoWavyTracker;
      Function ThumbStyle                                              : TNeoWavyThumbStylePicker<TNeoWavyTracker>;
      Function ThumbGap         (const aValue : Single)                : TNeoWavyTracker;
      Function AmplitudeStyle                                          : TNeoWavyAmplitudeStylePicker<TNeoWavyTracker>;
      Function TerminalDot      (const aValue : Boolean)               : TNeoWavyTracker;
      Function TerminalDotSize  (const aValue : Single)                : TNeoWavyTracker;
      Function TerminalDotGap   (const aValue : Single)                : TNeoWavyTracker;
      Function WaveColor        (const aValue : TAlphaColor)           : TNeoWavyTracker;
      Function TrackColor       (const aValue : TAlphaColor)           : TNeoWavyTracker;
      Function ThumbColor       (const aValue : TAlphaColor)           : TNeoWavyTracker;
      Function OnChange         (const aValue : TProc<Single>)         : TNeoWavyTracker;
      Function OnChangeTracking (const aValue : TProc<Single>)         : TNeoWavyTracker;
   end;

implementation

{ TNeoWavyTracker }

constructor TNeoWavyTracker.Create;
begin
inherited Create;
FMoveAniID       := -1;
FProgressAniID   := -1;
FProgress        := 0.5;
FAmplitude       := 4.0;
FWavelength      := 16.0;
FWaveSpeed       := 40.0;
FWaveStroke      := 4.0;
FTrackStroke     := 4.0;
FThumbStyle      := TNeoWavyThumbStyle.Circle;
FThumbGap        := 8.0;
FAmpStyle        := TNeoWavyAmplitudeStyle.Fixed;
FTerminalDot     := True;
FTerminalDotSize := 8.0;
FTerminalDotGap  := 6.0;
FLockTrack       := False;
FLockWave        := False;
FLockThumb       := False;
FTrackColor      := $FFEADDFF;
FWaveColor       := $FF6750A4;
FThumbColor      := $FF6750A4;
FChange          := Nil;
FChangeTrack     := Nil;
PropWidth        := 200;
PropHeight       := 40;
FPathDirty       := True;
FPaint           := TSkPaint.Create;
FPaint.AntiAlias := True;
FWaveBuilder     := TSkPathBuilder.Create;
FThumbBuilder    := TSkPathBuilder.Create;

TouchMode.Scroll; // Desativa deadzone de clique para resposta imediata
UseThemeBackground(False);
UseThemeBorder(False);
UseThemeShadows(False);
Background.None.BorderNone.Done;
ApplyThemeColors;
end;

Function TNeoWavyTracker.Role : TNeoRoleBuilder<TNeoWavyTracker>;
Begin
Result := TNeoRoleBuilder<TNeoWavyTracker>.Create(Self);
End;

Function TNeoWavyTracker.Panel : TNeoPanelKindBuilder<TNeoWavyTracker>;
Begin
Result := TNeoPanelKindBuilder<TNeoWavyTracker>.Create(Self);
End;

Procedure TNeoWavyTracker.ApplyThemeColors;
Var
   LRoleDef : TNeoRoleDefinition;
Begin
Inherited ApplyThemeColors;
LRoleDef := NeoTheme.ActiveRole(FRole);
If Not FLockTrack Then
   FTrackColor := LRoleDef.Bars.TrackBar.TrackColor;
If Not FLockWave Then
   FWaveColor := LRoleDef.Bars.TrackBar.ActiveTrackColor;
If Not FLockThumb Then
   FThumbColor := LRoleDef.Bars.TrackBar.ThumbColor;
InvalidateControl;
End;

procedure TNeoWavyTracker.Resize;
begin
inherited;
FPathDirty := True;
end;

destructor TNeoWavyTracker.Destroy;
begin
Stop;
TNeoAnimator.CancelAnimation(FProgressAniID);
FPaint := Nil;
FWaveBuilder := Nil;
FThumbBuilder := Nil;
FWavePath := Nil;
inherited;
end;

function TNeoWavyTracker.Start: TNeoWavyTracker;
Var
   LDuration : Single;
begin
Result := Self;
FRunRequested := True;
If Not FInRenderView Then Exit;
If FMoveAniID <> -1 Then Exit;
LDuration := Max(0.1, 40 / Max(1.0, FWaveSpeed));
FMoveAniID := TNeoAnimator.Setup
   .StartFrom(0.0)
   .FinishAt (1.0)
   .Duration (LDuration)
   .Loop     (True)
   .AnimateFloat(
      procedure (aIndex : Integer; aValue : Single)
      Begin
      FWaveOffset := aValue;
      FPathDirty  := True;
      InvalidateControl;
      End)
   .Start;
end;

function TNeoWavyTracker.Stop: TNeoWavyTracker;
begin
Result := Self;
FRunRequested := False;
If FMoveAniID <> -1 Then
   Begin
   TNeoAnimator.CancelAnimation(FMoveAniID);
   FMoveAniID := -1;
   End;
end;

procedure TNeoWavyTracker.RenderViewChanged(const aInView : Boolean);
begin
inherited;
If aInView Then
   Begin
   If FRunRequested Then Start;
   End
Else If FMoveAniID <> -1 Then
   Begin
   TNeoAnimator.CancelAnimation(FMoveAniID);
   FMoveAniID := -1;
   End;
end;

procedure TNeoWavyTracker.PaintMidground(const aCanvas : ISkCanvas);
begin
inherited;
DrawTracker(aCanvas);
end;

procedure TNeoWavyTracker.MouseDown(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
Var
   LStartProgress : Single;
   LStartTouchX   : Single;
   LThumbX        : Single;
begin
inherited;
LThumbX := PropWidth * FProgress;

If FProgressAniID <> -1 Then TNeoAnimator.CancelAnimation(FProgressAniID);

{ 1. Se clicou fora do marcador (thumb), apenas anima a posição até o clique }
If Abs(aX - LThumbX) > 20 Then
   Begin
   FProgressAniID := TNeoAnimator.Setup
      .StartFrom    (FProgress)
      .FinishAt     (CalculateProgress(aX))
      .Duration     (0.3)
      .AniType.EaseOut
      .Interpolation.Cubic
      .AnimateFloat (Procedure(aIndex : Integer; aValue : Single)
         Begin
         FProgress := aValue;
         FPathDirty := True;
         If Assigned(FChangeTrack) Then FChangeTrack(FProgress);
         InvalidateControl;
         End)
      .OnFinish(
         Procedure
         Begin
         If Assigned(FChange) Then FChange(FProgress);
         End)
      .Start;
   Exit;
   End;

{ 2. Se clicou no marcador, inicia o rastreio global via Thread Polling }
LStartProgress := FProgress;
LStartTouchX   := TouchManager.GetGlobalMousePos.X;

TThread.CreateAnonymousThread(
   Procedure
   Var
      LCurrentTouchX : Single;
      LDeltaX        : Single;
   Begin
   While TouchManager.IsLButtonDown Do
      Begin
      If Not TouchManager.IsLButtonDown Then
         Begin
         FIsDown := False;
         Break;
         End;

      LCurrentTouchX := TouchManager.GetGlobalMousePos.X;
      LDeltaX        := LCurrentTouchX - LStartTouchX;

      TThread.Queue(Nil,
         Procedure
         Begin
         FProgress  := CalculateProgress( (LStartProgress * PropWidth) + LDeltaX );
         FPathDirty := True;
         If Assigned(FChangeTrack) Then FChangeTrack(FProgress);
         InvalidateControl;
         End);
      Sleep(10);
      End;
   TThread.Queue(Nil,
      Procedure
      Begin
      If Assigned(FChange) Then FChange(FProgress);
      End);
   End).Start;
end;

procedure TNeoWavyTracker.MouseMove(const aShift: TShiftState; const aX, aY: Single);
begin
inherited;
{ O rastreio agora é feito via thread no MouseDown }
end;

Function TNeoWavyTracker.CalculateProgress(const aX: Single): Single;
begin
Result := EnsureRange(aX / PropWidth, 0.0, 1.0);
end;

procedure TNeoWavyTracker.DrawTracker(const aCanvas : ISkCanvas);
Var
   LThumbX    : Single;
   LTrackStart : Single;
   LTrackEnd   : Single;
   LDotRadius  : Single;
   LRect       : TRectF;
   LBuilder    : ISkPathBuilder;
   LGrooveH    : Single;
   LWaveClr    : TAlphaColor;
begin
If FPathDirty Then RebuildPath;

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   If FLockWave Then
      LWaveClr := FWaveColor
   Else
      LWaveClr := TNeoNeu.ActiveAccentColor;

   LThumbX     := PropWidth * FProgress;
   LTrackStart := LThumbX + FThumbGap;
   LTrackEnd   := PropWidth - (FTrackStroke * 0.5);
   LDotRadius  := 0;
   If FTerminalDot Then
      Begin
      LDotRadius := FTerminalDotSize / 2;
      If FTerminalDotSize > FTrackStroke Then
         LTrackEnd := PropWidth - (FTerminalDotSize + FTerminalDotGap)
      Else
         LTrackEnd := PropWidth - LDotRadius;
      End;

   { 1. Trilha inativa em sulco escavado (puro relevo) }
   If LTrackEnd > LTrackStart Then
      Begin
      LGrooveH := Max(7.0, FTrackStroke + 1.5);
      TNeoNeu.DrawInsetRect(aCanvas,
         RectF(LTrackStart, (PropHeight - LGrooveH) * 0.5, LTrackEnd, (PropHeight + LGrooveH) * 0.5),
         LGrooveH * 0.5, TNeoNeuDepth.ndDeep);
      End;

   { 2. Ponto terminal em relevo no sulco }
   If FTerminalDot And (LDotRadius > 0) Then
      TNeoNeu.DrawGrooveBead(aCanvas, PointF(PropWidth - LDotRadius, PropHeight * 0.5), Max(2.5, LDotRadius));

   { 3. Onda ativa em cordão 3D com gradiente Accent }
   If Assigned(FWavePath) And ((PropWidth * FProgress - FThumbGap) > (FWaveStroke * 0.5)) Then
      TNeoNeu.DrawRaisedAccentPath(aCanvas, FWavePath, FWaveStroke, LWaveClr);

   { 4. Thumb tátil em relevo 3D }
   Case FThumbStyle Of
      TNeoWavyThumbStyle.Circle:
         TNeoNeu.DrawRaisedSphere(aCanvas, PointF(LThumbX, PropHeight * 0.5), 11.0, LWaveClr, False);

      TNeoWavyThumbStyle.Diamond:
         Begin
         LRect := RectF(LThumbX - 10, PropHeight * 0.5 - 10, LThumbX + 10, PropHeight * 0.5 + 10);
         aCanvas.Save;
         Try
            aCanvas.Translate(LThumbX, PropHeight * 0.5);
            aCanvas.Rotate(45);
            aCanvas.Translate(-LThumbX, -PropHeight * 0.5);
            TNeoNeu.DrawRaisedRect(aCanvas, LRect, 3.0, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsConvex);
         Finally
            aCanvas.Restore;
            End;
         FPaint.Reset;
         FPaint.AntiAlias := True;
         FPaint.Style     := TSkPaintStyle.Fill;
         FPaint.Color     := LWaveClr;
         aCanvas.DrawCircle(LThumbX, PropHeight * 0.5, 3.2, FPaint);
         End;

      TNeoWavyThumbStyle.Barb:
         Begin
         LRect := RectF(LThumbX - 5.0, PropHeight * 0.5 - 14.0, LThumbX + 5.0, PropHeight * 0.5 + 14.0);
         TNeoNeu.DrawRaisedRect(aCanvas, LRect, 4.5, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsConvex);
         FPaint.Reset;
         FPaint.AntiAlias := True;
         FPaint.Style     := TSkPaintStyle.Fill;
         FPaint.Color     := LWaveClr;
         aCanvas.DrawRoundRect(RectF(LThumbX - 1.2, PropHeight * 0.5 - 7.0, LThumbX + 1.2, PropHeight * 0.5 + 7.0), 1.2, 1.2, FPaint);
         End;
      End;
   Exit;
   End;

{ 1. Desenhar a Onda (Progresso) }
FPaint.Style       := TSkPaintStyle.Stroke;
FPaint.Color       := FWaveColor;
FPaint.StrokeWidth := FWaveStroke;
FPaint.StrokeCap   := TSkStrokeCap.Round;
FPaint.StrokeJoin  := TSkStrokeJoin.Round;

If Assigned(FWavePath) And ((PropWidth * FProgress - FThumbGap) > (FWaveStroke * 0.5)) Then
   aCanvas.DrawPath(FWavePath, FPaint);

{ 2. Calcular Posição do Thumb }
LThumbX := PropWidth * FProgress;

{ 3. Desenhar o Track (Linha de fundo) }
FPaint.Color       := FTrackColor;
FPaint.StrokeWidth := FTrackStroke;
LTrackStart        := LThumbX + FThumbGap;
LTrackEnd          := PropWidth - (FTrackStroke * 0.5);
LDotRadius         := 0;

{ Lógica do Terminal Dot }
If FTerminalDot Then
   Begin
   LDotRadius := FTerminalDotSize / 2;
   If FTerminalDotSize > FTrackStroke Then
      LTrackEnd := PropWidth - (FTerminalDotSize + FTerminalDotGap)
   Else
      LTrackEnd := PropWidth - LDotRadius;
   End;

If LTrackEnd > LTrackStart Then aCanvas.DrawLine(LTrackStart, PropHeight / 2, LTrackEnd, PropHeight / 2, FPaint);

{ 4. Desenhar o Ponto Terminal }
If FTerminalDot Then
   Begin
   FPaint.Style := TSkPaintStyle.Fill;
   aCanvas.DrawCircle(PropWidth - LDotRadius, PropHeight / 2, LDotRadius, FPaint);
   End;

{ 5. Desenhar o Thumb (com borda na cor da onda para contraste em qualquer fundo) }
FPaint.Color := FThumbColor;
FPaint.Style := TSkPaintStyle.Fill;
Case FThumbStyle of
   TNeoWavyThumbStyle.Circle:
      Begin
      aCanvas.DrawCircle(LThumbX, PropHeight / 2, 10, FPaint);
      FPaint.Style       := TSkPaintStyle.Stroke;
      FPaint.StrokeWidth := 2.4;
      FPaint.Color       := FWaveColor;
      aCanvas.DrawCircle(LThumbX, PropHeight / 2, 10, FPaint);
      End;

   TNeoWavyThumbStyle.Diamond:
      Begin
      LBuilder := FThumbBuilder;
      LBuilder.MoveTo(LThumbX,      PropHeight / 2 - 11);
      LBuilder.LineTo(LThumbX + 9,  PropHeight / 2);
      LBuilder.LineTo(LThumbX,      PropHeight / 2 + 11);
      LBuilder.LineTo(LThumbX - 9,  PropHeight / 2);
      LBuilder.Close;
      Var LThumbPath : ISkPath := LBuilder.Detach;
      aCanvas.DrawPath(LThumbPath, FPaint);
      FPaint.Style       := TSkPaintStyle.Stroke;
      FPaint.StrokeWidth := 2.2;
      FPaint.Color       := FWaveColor;
      aCanvas.DrawPath(LThumbPath, FPaint);
      End;

   TNeoWavyThumbStyle.Barb:
      Begin
      LRect := RectF(LThumbX - 2.5, PropHeight / 2 - 14, LThumbX + 2.5, PropHeight / 2 + 14);
      FPaint.Color := FWaveColor;
      aCanvas.DrawRoundRect(LRect, 2.5, 2.5, FPaint);
      End;
   End;
end;

procedure TNeoWavyTracker.RebuildPath;
Var
   LTotalLen    : Single;
   LIsFirst     : Boolean;
   LStepCount   : Integer;
   LStepSize    : Single;
   I            : Integer;
   LX, LY       : Single;
   LRadFactor   : Single;
   LInvTotalLen : Single;
   LBuilder     : ISkPathBuilder;
   LCurrentAmp  : Single;
   LStartX      : Single;
   LCurrentPos  : Single;
begin
LBuilder    := FWaveBuilder;
LIsFirst    := True;
LStartX     := FWaveStroke * 0.5;
LTotalLen   := Max(0.0, (PropWidth * FProgress - FThumbGap) - LStartX);

LStepSize    := 2.0;
LStepCount   := Ceil(LTotalLen / LStepSize);
LRadFactor   := (2 * Pi) / Max(1.0, FWavelength);
LInvTotalLen := 1.0 / Max(1.0, LTotalLen);

If LTotalLen > 0 Then
For I := 0 To LStepCount Do
   Begin
   LCurrentPos := I * LStepSize;
   If LCurrentPos > LTotalLen Then LCurrentPos := LTotalLen;
   LX := LStartX + LCurrentPos;

   { Amplitude Incremental: Linear durante todo o percurso da onda }
   If FAmpStyle = TNeoWavyAmplitudeStyle.Incremental Then
      LCurrentAmp := FAmplitude * (LCurrentPos * LInvTotalLen)
   Else
      LCurrentAmp := FAmplitude;

   { A fase entra no seno. As duas pontas são o fim do traço e ficam arredondadas dentro dos limites. }
   LY := PropHeight / 2 + LCurrentAmp * Sin(LCurrentPos * LRadFactor + 2 * Pi * FWaveOffset);

   If LIsFirst Then
      Begin
      LBuilder.MoveTo(LX, LY);
      LIsFirst := False;
      End
   Else
      LBuilder.LineTo(LX, LY);
   End;

FWavePath  := LBuilder.Detach;
FPathDirty := False;
end;

function TNeoWavyTracker.OnChange(const aValue: TProc<Single>): TNeoWavyTracker;
begin
Result  := Self;
FChange := aValue;
end;

function TNeoWavyTracker.OnChangeTracking(const aValue: TProc<Single>): TNeoWavyTracker;
begin
Result       := Self;
FChangeTrack := aValue;
end;

function TNeoWavyTracker.Progress(const aValue: Single): TNeoWavyTracker;
begin
FProgress := EnsureRange(aValue, 0.0, 1.0);
FPathDirty := True;
If Assigned(FChange) Then FChange(FProgress);
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.Amplitude(const aValue: Single): TNeoWavyTracker;
begin
FAmplitude := aValue;
FPathDirty := True;
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.Wavelength(const aValue: Single): TNeoWavyTracker;
begin
FWavelength := aValue;
FPathDirty := True;
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.WaveSpeed(const aValue: Single): TNeoWavyTracker;
begin
FWaveSpeed := aValue;
If FMoveAniID <> -1 Then
   Begin
   Stop;
   Start;
   End;
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.WaveStroke(const aValue: Single): TNeoWavyTracker;
begin
FWaveStroke := aValue;
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.TrackStroke(const aValue: Single): TNeoWavyTracker;
begin
FTrackStroke := aValue;
InvalidateControl;
Result := Self;
end;

procedure TNeoWavyTracker.ApplyThumbStyle(aValue : TNeoWavyThumbStyle);
begin
FThumbStyle := aValue;
InvalidateControl;
end;

function TNeoWavyTracker.ThumbStyle : TNeoWavyThumbStylePicker<TNeoWavyTracker>;
begin
Result := TNeoWavyThumbStylePicker<TNeoWavyTracker>.Create(
   procedure(aValue : TNeoWavyThumbStyle)
   begin
   Self.ApplyThumbStyle(aValue);
   end, Self);
end;

constructor TNeoWavyThumbStylePicker<T>.Create(aApply : TProc<TNeoWavyThumbStyle>; aBack : T);
begin
inherited Create;
FApply := aApply;
FBack  := aBack;
end;

function TNeoWavyThumbStylePicker<T>.Pick(aValue : TNeoWavyThumbStyle) : T;
begin
if Assigned(FApply) then
   FApply(aValue);
Result := FBack;
Free;
end;

function TNeoWavyThumbStylePicker<T>.Circle : T;
begin
Result := Pick(TNeoWavyThumbStyle.Circle);
end;

function TNeoWavyThumbStylePicker<T>.Diamond : T;
begin
Result := Pick(TNeoWavyThumbStyle.Diamond);
end;

function TNeoWavyThumbStylePicker<T>.Barb : T;
begin
Result := Pick(TNeoWavyThumbStyle.Barb);
end;

function TNeoWavyTracker.ThumbGap(const aValue: Single): TNeoWavyTracker;
begin
FThumbGap := aValue;
FPathDirty := True;
InvalidateControl;
Result := Self;
end;

procedure TNeoWavyTracker.ApplyAmplitudeStyle(aValue : TNeoWavyAmplitudeStyle);
begin
FAmpStyle := aValue;
FPathDirty := True;
InvalidateControl;
end;

function TNeoWavyTracker.AmplitudeStyle : TNeoWavyAmplitudeStylePicker<TNeoWavyTracker>;
begin
Result := TNeoWavyAmplitudeStylePicker<TNeoWavyTracker>.Create(
   procedure(aValue : TNeoWavyAmplitudeStyle)
   begin
   Self.ApplyAmplitudeStyle(aValue);
   end, Self);
end;

constructor TNeoWavyAmplitudeStylePicker<T>.Create(aApply : TProc<TNeoWavyAmplitudeStyle>; aBack : T);
begin
inherited Create;
FApply := aApply;
FBack  := aBack;
end;

function TNeoWavyAmplitudeStylePicker<T>.Pick(aValue : TNeoWavyAmplitudeStyle) : T;
begin
if Assigned(FApply) then
   FApply(aValue);
Result := FBack;
Free;
end;

function TNeoWavyAmplitudeStylePicker<T>.Fixed : T;
begin
Result := Pick(TNeoWavyAmplitudeStyle.Fixed);
end;

function TNeoWavyAmplitudeStylePicker<T>.Incremental : T;
begin
Result := Pick(TNeoWavyAmplitudeStyle.Incremental);
end;

function TNeoWavyTracker.TerminalDot(const aValue: Boolean): TNeoWavyTracker;
begin
FTerminalDot := aValue;
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.TerminalDotSize(const aValue: Single): TNeoWavyTracker;
begin
FTerminalDotSize := aValue;
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.TerminalDotGap(const aValue: Single): TNeoWavyTracker;
begin
FTerminalDotGap := aValue;
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.WaveColor(const aValue: TAlphaColor): TNeoWavyTracker;
begin
FWaveColor := aValue;
FLockWave  := True;
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.TrackColor(const aValue: TAlphaColor): TNeoWavyTracker;
begin
FTrackColor := aValue;
FLockTrack  := True;
InvalidateControl;
Result := Self;
end;

function TNeoWavyTracker.ThumbColor(const aValue: TAlphaColor): TNeoWavyTracker;
begin
FThumbColor := aValue;
FLockThumb  := True;
InvalidateControl;
Result := Self;
end;

end.
