unit NeoUI.WavyProgressIndicator;

interface

uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   System.Math.Vectors, System.Skia, FMX.Skia,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Theme,
   NeoUI.Ani,
   NeoUI.Style.Neumorphism;

type
   TNeoWavyProgressIndicator = class;

   TNeoWavyProgressStylePicker<T> = class
   private
      FApply : TProc<TNeoWavyProgressStyle>;
      FBack  : T;
      function Pick(aValue : TNeoWavyProgressStyle) : T;
   public
      constructor Create(aApply : TProc<TNeoWavyProgressStyle>; aBack : T);
      function Linear : T;
      function Circular : T;
   end;

   INeoDSLWavyProgressIndicator = interface
      ['{C0E10035-5A10-4E21-9B01-000000000035}']
      function Style : TNeoWavyProgressStylePicker<TNeoWavyProgressIndicator>;
      function Progress(const aValue: Single): TNeoWavyProgressIndicator;
      function Amplitude(const aValue: Single): TNeoWavyProgressIndicator;
      function Wavelength(const aValue: Single): TNeoWavyProgressIndicator;
      function WaveSpeed(const aValue: Single): TNeoWavyProgressIndicator;
      function Thickness(const aValue: Single): TNeoWavyProgressIndicator;
      function StrokeWidth(const aValue: Single): TNeoWavyProgressIndicator;
      function Colors(const aWave, aTrack: TAlphaColor): TNeoWavyProgressIndicator;
   End;

   TNeoWavyProgressIndicator = class(TNeoWidget, INeoDSLWavyProgressIndicator)
   strict private
      FStyle        : TNeoWavyProgressStyle;
      FProgress     : Single;
      FAmplitude    : Single;
      FWavelength   : Single;
      FWaveSpeed    : Single;
      FThickness  : Single;
      FTrackColor   : TAlphaColor;
      FWaveColor    : TAlphaColor;
      FLockWave     : Boolean;
      FLockTrack    : Boolean;
      FWaveOffset   : Single;
      FMoveAniID    : Integer;
      FRunRequested : Boolean;
      FWavePath     : ISkPath;
      FPaint        : ISkPaint;
      FPathBuilder  : ISkPathBuilder;
      FPathDirty    : Boolean;

      Procedure ApplyStyle(aValue : TNeoWavyProgressStyle);
      Procedure DoMoveAnimation(aIndex : Integer; aValue : Single);
      Procedure RebuildPath;
      Procedure DrawWave(const aCanvas : ISkCanvas);
   Protected
      procedure Resize;   Override;
      Procedure PaintMidground(const aCanvas : ISkCanvas); Override;
      Procedure ApplyThemeColors; Override;
      Procedure RenderViewChanged(const aInView : Boolean); Override;
   public
      Constructor Create; Override;
      Destructor Destroy; Override;
      Function Start : TNeoWavyProgressIndicator;
      Function Stop  : TNeoWavyProgressIndicator;

      Function Role : TNeoRoleBuilder<TNeoWavyProgressIndicator>; Overload;
      Function Panel : TNeoPanelKindBuilder<TNeoWavyProgressIndicator>;

      Function Style : TNeoWavyProgressStylePicker<TNeoWavyProgressIndicator>;
      Function Progress   (const aValue : Single)               : TNeoWavyProgressIndicator;
      Function Amplitude  (const aValue : Single)               : TNeoWavyProgressIndicator;
      Function Wavelength (const aValue : Single)               : TNeoWavyProgressIndicator;
      Function WaveSpeed  (const aValue : Single)               : TNeoWavyProgressIndicator;
      Function Thickness  (const aValue : Single)               : TNeoWavyProgressIndicator;
      Function StrokeWidth(const aValue : Single)               : TNeoWavyProgressIndicator; Inline;
      Function Colors     (const aWave, aTrack : TAlphaColor)   : TNeoWavyProgressIndicator;
   end;

implementation

{ TNeoWavyProgressIndicator }

constructor TNeoWavyProgressIndicator.Create;
begin
inherited Create;
FMoveAniID   := -1;
FStyle       := TNeoWavyProgressStyle.Linear;
FProgress    := 0.5;
FAmplitude   := 2.0;
FWavelength  := 16.0;
FWaveSpeed   := 40.0;
FThickness := 6.0;
FLockWave    := False;
FLockTrack   := False;
PropWidth    := 240;
PropHeight   := 100;
FPathDirty   := True;
UseThemeBackground(False);
UseThemeBorder(False);
UseThemeShadows(False);
Background.None.BorderNone.Done;
FPaint             := TSkPaint.Create;
FPaint.AntiAlias   := True;
FPaint.Style       := TSkPaintStyle.Stroke;
FPaint.StrokeCap   := TSkStrokeCap.Round;
FPaint.StrokeJoin  := TSkStrokeJoin.Round;
FPaint.StrokeWidth := FThickness;
FPathBuilder       := TSkPathBuilder.Create;

ApplyThemeColors;
end;

Function TNeoWavyProgressIndicator.Role : TNeoRoleBuilder<TNeoWavyProgressIndicator>;
Begin
Result := TNeoRoleBuilder<TNeoWavyProgressIndicator>.Create(Self);
End;

Function TNeoWavyProgressIndicator.Panel : TNeoPanelKindBuilder<TNeoWavyProgressIndicator>;
Begin
Result := TNeoPanelKindBuilder<TNeoWavyProgressIndicator>.Create(Self);
End;

Procedure TNeoWavyProgressIndicator.ApplyThemeColors;
Var
   LRoleDef : TNeoRoleDefinition;
Begin
Inherited ApplyThemeColors;
LRoleDef := NeoTheme.ActiveRole(FRole);
If Not FLockWave Then
   FWaveColor := LRoleDef.Bars.Progress.ActiveTrackColor;
If Not FLockTrack Then
   FTrackColor := LRoleDef.Bars.Progress.TrackColor;
If FThickness <= 0 Then
   FThickness := LRoleDef.Bars.Progress.TrackThickness;
InvalidateControl;
End;

procedure TNeoWavyProgressIndicator.Resize;
begin
inherited;
FPathDirty := True;
end;

destructor TNeoWavyProgressIndicator.Destroy;
begin
Stop;
FPaint := Nil;
FPathBuilder := Nil;
FWavePath := Nil;
inherited;
end;

function TNeoWavyProgressIndicator.Start: TNeoWavyProgressIndicator;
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
   .AnimateFloat(DoMoveAnimation)
   .Start;
end;

function TNeoWavyProgressIndicator.Stop: TNeoWavyProgressIndicator;
begin
Result := Self;
FRunRequested := False;
If FMoveAniID <> -1 Then
   Begin
   TNeoAnimator.CancelAnimation(FMoveAniID);
   FMoveAniID := -1;
   End;
end;

procedure TNeoWavyProgressIndicator.RenderViewChanged(const aInView : Boolean);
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

procedure TNeoWavyProgressIndicator.DoMoveAnimation(aIndex : Integer; aValue : Single);
begin
FWaveOffset := aValue;
FPathDirty  := True;
InvalidateControl;
end;

procedure TNeoWavyProgressIndicator.PaintMidground(const aCanvas : ISkCanvas);
begin
inherited;
DrawWave(aCanvas);
end;

procedure TNeoWavyProgressIndicator.DrawWave(const aCanvas : ISkCanvas);
Var
   LGap        : Single;
   LAngG       : Single;
   LR          : Single;
   LMaxR       : Single;
   LAmp        : Single;
   LInset      : Single;
   LUsableW    : Single;
   LSplitX     : Single;
   LTrackStart : Single;
   LTrackEnd   : Single;
   LGrooveH    : Single;
   LWaveClr    : TAlphaColor;
   LTokens     : TNeoNeuTokens;
   LArcRect    : TRectF;
begin
If FPathDirty Then RebuildPath;
LGap := 6.0;

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   If FLockWave Then
      LWaveClr := FWaveColor
   Else
      LWaveClr := TNeoNeu.ActiveAccentColor;

   If FStyle = TNeoWavyProgressStyle.Linear Then
      Begin
      LInset      := FThickness * 0.5;
      LUsableW    := Max(0.0, PropWidth - FThickness);
      LSplitX     := LInset + (LUsableW * FProgress);
      LTrackStart := LSplitX + LGap;
      LTrackEnd   := PropWidth - LInset;
      If (FProgress < 0.999) And (LTrackStart < LTrackEnd) Then
         Begin
         LGrooveH := Max(7.0, FThickness + 1.0);
         TNeoNeu.DrawInsetRect(aCanvas,
            RectF(LTrackStart, (PropHeight - LGrooveH) * 0.5, LTrackEnd, (PropHeight + LGrooveH) * 0.5),
            LGrooveH * 0.5, TNeoNeuDepth.ndDeep);
         End;
      If Assigned(FWavePath) And ((LSplitX - LGap) > LInset) Then
         TNeoNeu.DrawRaisedAccentPath(aCanvas, FWavePath, FThickness, LWaveClr);
      End
   Else
      Begin
      LMaxR := (Min(PropWidth, PropHeight) - FThickness) / 2;
      LAmp  := Min(FAmplitude, LMaxR / 2 - 2);
      LR    := LMaxR - LAmp;
      If LR < 1 Then Exit;
      LAngG    := (LGap / LR) * (180 / Pi);
      LTokens  := TNeoNeu.ActiveTokens;
      LArcRect := RectF(PropWidth / 2 - LR, PropHeight / 2 - LR, PropWidth / 2 + LR, PropHeight / 2 + LR);

      { Apenas o arco inativo em sulco escavado, igual ao trecho reto do Linear }
      If FProgress < 0.99 Then
         TNeoNeu.DrawInsetArc(aCanvas, LArcRect,
            -90 + (FProgress * 360) + (LAngG * 0.5),
            (1 - FProgress) * 360 - (LAngG * 2.5),
            Max(7.0, FThickness + 1.0));

      If Assigned(FWavePath) And ((FProgress * 360 - LAngG) > 1) Then
         TNeoNeu.DrawRaisedAccentPath(aCanvas, FWavePath, FThickness, LWaveClr);
      End;
   Exit;
   End;

FPaint.StrokeWidth := FThickness;
FPaint.Color := FTrackColor;
If FStyle = TNeoWavyProgressStyle.Linear Then
   Begin
   LInset      := FThickness * 0.5;
   LUsableW    := Max(0.0, PropWidth - FThickness);
   LSplitX     := LInset + (LUsableW * FProgress);
   LTrackStart := LSplitX + LGap;
   LTrackEnd   := PropWidth - LInset;
   If (FProgress < 0.999) And (LTrackStart < LTrackEnd) Then
      aCanvas.DrawLine(LTrackStart, PropHeight / 2, LTrackEnd, PropHeight / 2, FPaint);
   If Assigned(FWavePath) And ((LSplitX - LGap) > LInset) Then
      Begin
      FPaint.Color := FWaveColor;
      aCanvas.DrawPath(FWavePath, FPaint);
      End;
   End
Else
   Begin
   LMaxR := (Min(PropWidth, PropHeight) - FThickness) / 2;
   LAmp  := Min(FAmplitude, LMaxR / 2 - 2);
   LR    := LMaxR - LAmp;
   If LR < 1 Then Exit;
   LAngG := (LGap / LR) * (180 / Pi);
   If FProgress < 0.99 Then
      aCanvas.DrawArc(RectF(PropWidth / 2 - LR, PropHeight / 2 - LR, PropWidth / 2 + LR, PropHeight / 2 + LR),
                      -90 + (FProgress * 360) + (LAngG * 0.5),
                      (1 - FProgress) * 360 - (LAngG * 2.5),
                      False,
                      FPaint);
   If Assigned(FWavePath) And ((FProgress * 360 - LAngG) > 1) Then
      Begin
      FPaint.Color := FWaveColor;
      aCanvas.DrawPath(FWavePath, FPaint);
      End;
   End;
end;

procedure TNeoWavyProgressIndicator.RebuildPath;
Var
   LWidth, LHeight : Single;
   LBaseR         : Single;
   LBuilder       : ISkPathBuilder;
   LTotalLen      : Single;
   LCurrentPos    : Single;
   LIsFirst       : Boolean;
   LGap           : Single;
   LAmp           : Single;
   LMaxR          : Single;
   LStepCount     : Integer;
   LStepSize      : Single;
   I              : Integer;
   LX, LY         : Single;
   LTheta         : Single;
   LRad           : Single;
   LCurrentR      : Single;
   LInset         : Single;
   LUsableW       : Single;
begin
LWidth   := PropWidth;
LHeight  := PropHeight;
LBuilder := FPathBuilder;
LIsFirst := True;
LGap     := 6.0;
Case FStyle of
   TNeoWavyProgressStyle.Linear:
      Begin
      LInset     := FThickness * 0.5;
      LUsableW   := Max(0.0, LWidth - FThickness);
      LAmp       := Min(FAmplitude, (LHeight - FThickness) / 2);
      If FProgress >= 0.999 Then
         LTotalLen := LUsableW
      Else
         LTotalLen := Max(0.0, LUsableW * FProgress - LGap);
      LStepSize  := 2.0;
      LStepCount := Ceil(LTotalLen / LStepSize);
      If LTotalLen > 0 Then
      For I := 0 To LStepCount Do
         Begin
         LCurrentPos := I * LStepSize;
         If LCurrentPos > LTotalLen Then LCurrentPos := LTotalLen;
         { A fase entra no seno. As duas pontas são o fim do traço e ficam arredondadas dentro dos limites. }
         LRad := 2 * Pi * (LCurrentPos / Max(1.0, FWavelength) + FWaveOffset);
         LY   := LHeight / 2 + LAmp * Sin(LRad);
         LX   := LInset + LCurrentPos;
         If LIsFirst Then
            Begin
            LBuilder.MoveTo(LX, LY);
            LIsFirst := False;
            End
         Else
            LBuilder.LineTo(LX, LY);
         End;
      End;

   TNeoWavyProgressStyle.Circular:
      Begin
      LMaxR     := (Min(LWidth, LHeight) - FThickness) / 2;
      LAmp      := Min(FAmplitude, LMaxR / 2 - 2);
      LBaseR    := LMaxR - LAmp;
      If LBaseR >= 1 Then
         Begin
         { Começa no topo. A fase entra no seno para as pontas do arco ficarem arredondadas. }
         LTotalLen := (2 * Pi * LBaseR) * FProgress - LGap;
         If LTotalLen < 0 Then LTotalLen := 0;
         LStepSize  := 2.0;
         LStepCount := Ceil(LTotalLen / LStepSize);
         If LTotalLen > 0 Then
         For I := 0 To LStepCount Do
            Begin
            LCurrentPos := I * LStepSize;
            If LCurrentPos > LTotalLen Then LCurrentPos := LTotalLen;
            LRad      := 2 * Pi * (LCurrentPos / Max(1.0, FWavelength) + FWaveOffset);
            LCurrentR := LBaseR + LAmp * Sin(LRad);
            LTheta    := -Pi / 2 + LCurrentPos / LBaseR;
            LX        := LWidth  / 2 + LCurrentR * Cos(LTheta);
            LY        := LHeight / 2 + LCurrentR * Sin(LTheta);
            If LIsFirst Then
               Begin
               LBuilder.MoveTo(LX, LY);
               LIsFirst := False;
               End
            Else
               LBuilder.LineTo(LX, LY);
            End;
         End;
      End;
   End;
FWavePath  := LBuilder.Detach;
FPathDirty := False;
end;

procedure TNeoWavyProgressIndicator.ApplyStyle(aValue : TNeoWavyProgressStyle);
begin
FStyle := aValue;
FPathDirty := True;
InvalidateControl;
end;

function TNeoWavyProgressIndicator.Style : TNeoWavyProgressStylePicker<TNeoWavyProgressIndicator>;
begin
Result := TNeoWavyProgressStylePicker<TNeoWavyProgressIndicator>.Create(
   procedure(aValue : TNeoWavyProgressStyle)
   begin
   Self.ApplyStyle(aValue);
   end, Self);
end;

constructor TNeoWavyProgressStylePicker<T>.Create(aApply : TProc<TNeoWavyProgressStyle>; aBack : T);
begin
inherited Create;
FApply := aApply;
FBack  := aBack;
end;

function TNeoWavyProgressStylePicker<T>.Pick(aValue : TNeoWavyProgressStyle) : T;
begin
if Assigned(FApply) then
   FApply(aValue);
Result := FBack;
Free;
end;

function TNeoWavyProgressStylePicker<T>.Linear : T;
begin
Result := Pick(TNeoWavyProgressStyle.Linear);
end;

function TNeoWavyProgressStylePicker<T>.Circular : T;
begin
Result := Pick(TNeoWavyProgressStyle.Circular);
end;

function TNeoWavyProgressIndicator.Progress(const aValue: Single): TNeoWavyProgressIndicator;
begin
Result    := Self;
FProgress := aValue;
FPathDirty := True;
InvalidateControl;
end;

function TNeoWavyProgressIndicator.Amplitude(const aValue: Single): TNeoWavyProgressIndicator;
begin
Result     := Self;
FAmplitude := aValue;
FPathDirty := True;
InvalidateControl;
end;

function TNeoWavyProgressIndicator.Wavelength(const aValue: Single): TNeoWavyProgressIndicator;
begin
Result      := Self;
FWavelength := aValue;
FPathDirty := True;
InvalidateControl;
end;

function TNeoWavyProgressIndicator.WaveSpeed(const aValue: Single): TNeoWavyProgressIndicator;
begin
Result     := Self;
FWaveSpeed := aValue;
If FMoveAniID <> -1 Then
   Begin
   Stop;
   Start;
   End;
InvalidateControl;
end;

function TNeoWavyProgressIndicator.Thickness(const aValue: Single): TNeoWavyProgressIndicator;
begin
Result     := Self;
FThickness := aValue;
FPathDirty := True;
InvalidateControl;
end;

function TNeoWavyProgressIndicator.StrokeWidth(const aValue: Single): TNeoWavyProgressIndicator;
begin
Result := Thickness(aValue);
end;

function TNeoWavyProgressIndicator.Colors(const aWave, aTrack: TAlphaColor): TNeoWavyProgressIndicator;
begin
Result      := Self;
FWaveColor  := aWave;
FTrackColor := aTrack;
FLockWave   := True;
FLockTrack  := True;
InvalidateControl;
end;

end.
