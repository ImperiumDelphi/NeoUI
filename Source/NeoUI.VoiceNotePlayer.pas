unit NeoUI.VoiceNotePlayer;

interface

{$SCOPEDENUMS ON}

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   FMX.Skia,
   NeoUI.Interfaces,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Core,
   NeoUI.Theme,
   NeoUI.TouchManager,
   NeoUI.AudioWaveform,
   NeoUI.AudioPlayer,
   NeoUI.Hint;

type
   TNeoVoiceNotePlayerState = (vnsIdle, vnsPlaying, vnsPaused, vnsDisabled);

   TNeoVoiceNotePlayer = class;

   INeoDSLVoiceNotePlayer = interface
      ['{C0E10031-5A10-4E21-9B01-000000000031}']
      function Source(const aFilePath : string) : TNeoVoiceNotePlayer;
      function AutoPlay(const aValue : Boolean = True) : TNeoVoiceNotePlayer;
      function ActiveColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function InactiveColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function ButtonColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function ButtonIconColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function EnableSpeedControl(const aValue : Boolean = True) : TNeoVoiceNotePlayer;
      function SpeedBgColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function SpeedTextColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
   End;

   TNeoVoiceNotePlayer = class(TNeoClickableWidget, INeoDSLVoiceNotePlayer)
   private
      FState               : TNeoVoiceNotePlayerState;
      FWaveform            : TNeoAudioWaveform;
      FAudioPlayer         : TNeoAudioPlayer;
      FFilePath            : string;
      FCurrentMs           : Int64;
      FTotalMs             : Int64;
      FButtonColor         : TAlphaColor;
      FLockButtonColor     : Boolean;
      FButtonIconColor     : TAlphaColor;
      FLockButtonIcon      : Boolean;
      FSpeed               : Single;
      FSpeedControlEnabled : Boolean;
      FSpeedBgColor        : TAlphaColor;
      FSpeedTextColor      : TAlphaColor;
      [Weak] FSpeedHint    : TNeoHint;
      FSpeedHintWasOpen    : Boolean;
      FOnPlay              : TProc;
      FOnPause             : TProc;
      FOnEnded            : TProc;
      FOnSeek              : TProc<Single>;
      FPaint               : ISkPaint;
      FPlayBuilder         : ISkPathBuilder;
      FSpeedFont           : ISkFont;

      function  GetButtonRect : TRectF;
      function  GetSpeedPillRect : TRectF;
      function  GetWaveformRect : TRectF;
      function  GetSpeedText : string;
      procedure SetupAudioPlayerEvents;
      procedure UpdateLayout;
      procedure DrawPlayButton(const aCanvas : ISkCanvas; const aRect : TRectF);
      procedure DrawSpeedPill(const aCanvas : ISkCanvas; const aRect : TRectF);
      procedure HandleSpeedPillClick;
      procedure EnsureSpeedHint;
      function  MakeSpeedClick(const aRate : Single) : TProc;
   protected
      procedure PaintMidground(const aCanvas : ISkCanvas); override;
      procedure Resize; override;
      procedure ApplyCurrentState; virtual;
      procedure ApplyThemeColors; override;
      procedure OnThemeChanged(aSender : TObject);
      procedure MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); override;
      Procedure DoClick(Const aX, aY : Single); Override;
   public
      constructor Create; override;
      destructor  Destroy; override;

      { Métodos Fluentes }
      function Source(const aFilePath : string) : TNeoVoiceNotePlayer;
      function AutoPlay(const aValue : Boolean = True) : TNeoVoiceNotePlayer;
      function ActiveColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function InactiveColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function ButtonColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function ButtonIconColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function EnableSpeedControl(const aValue : Boolean = True) : TNeoVoiceNotePlayer;
      function Role : TNeoRoleBuilder<TNeoVoiceNotePlayer>; Overload;
      function SpeedBgColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function SpeedTextColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
      function PlaybackSpeed(const aRate : Single) : TNeoVoiceNotePlayer;
      function OnPlay(const aProc : TProc) : TNeoVoiceNotePlayer;
      function OnPause(const aProc : TProc) : TNeoVoiceNotePlayer;
      function OnEnded(const aProc : TProc) : TNeoVoiceNotePlayer;
      function OnSeek(const aProc : TProc<Single>) : TNeoVoiceNotePlayer;

      procedure Play;
      procedure Pause;
      procedure Stop;
      procedure Seek(const aPositionMs : Int64);
      procedure SelectSpeed(const aRate : Single);

      property Waveform            : TNeoAudioWaveform Read FWaveform;
      property Player              : TNeoAudioPlayer   Read FAudioPlayer;
      property State               : TNeoVoiceNotePlayerState Read FState;
      property CurrentSpeed        : Single            Read FSpeed;
      property SpeedControlEnabled : Boolean           Read FSpeedControlEnabled;
   end;

implementation

uses
   NeoUI.Widget,
   NeoUI.Text,
   NeoUI.Layouts;

{ TNeoVoiceNotePlayer }

constructor TNeoVoiceNotePlayer.Create;
Begin
inherited Create;
SetRole(TNeoRole.nrPrimary);
FState               := TNeoVoiceNotePlayerState.vnsIdle;
FButtonColor         := TAlphaColors.Dodgerblue;
FButtonIconColor     := TAlphaColors.White;
FSpeed               := 1.0;
FSpeedControlEnabled := True;
FSpeedBgColor        := TAlphaColors.Darkslategray;
FSpeedTextColor      := TAlphaColors.White;
FPaint               := TSkPaint.Create;
FPlayBuilder         := TSkPathBuilder.Create;
FSpeedFont           := TSkFont.Create(TSkTypeface.MakeDefault, 12);

FAudioPlayer := TNeoAudioPlayer.Create;
AddChild(FAudioPlayer);

FWaveform := TNeoAudioWaveform.Create;
FWaveform.Theme.StateNone.Shadows(False).Done;
FWaveform.UseThemeShadows(False);
FWaveform.UseThemeBackground(False);
FWaveform.UseThemeBorder(False);
FWaveform.Background.None.Done;
FWaveform.Background.BorderNone.Done;
FWaveform.Shadow.Clear.Done;
AddChild(FWaveform);

SetupAudioPlayerEvents;
ApplyCurrentState;
UpdateLayout;
End;

Function TNeoVoiceNotePlayer.Role : TNeoRoleBuilder<TNeoVoiceNotePlayer>;
Begin
Result := TNeoRoleBuilder<TNeoVoiceNotePlayer>.Create(Self);
End;

destructor TNeoVoiceNotePlayer.Destroy;
Begin
If FSpeedHint <> nil Then
   FSpeedHint.Hide;
inherited Destroy;
End;

procedure TNeoVoiceNotePlayer.SetupAudioPlayerEvents;
Begin
FAudioPlayer.OnProgress(
   procedure(aCurrentMs, aTotalMs : Int64)
   Begin
   FCurrentMs := aCurrentMs;
   FTotalMs   := aTotalMs;
   If aTotalMs > 0 Then
      FWaveform.Progress(aCurrentMs, aTotalMs);
   End);

FAudioPlayer.OnEnded(
   procedure
   Begin
   FState := TNeoVoiceNotePlayerState.vnsIdle;
   FWaveform.ProgressPercent(0.0);
   ApplyCurrentState;
   InvalidateControl;
   If Assigned(FOnEnded) Then
      FOnEnded();
   End);

FWaveform.OnSeek(
   procedure(aPercent : Single)
   Var
      LTargetMs : Int64;
   Begin
   If FTotalMs > 0 Then
      Begin
      LTargetMs := Round(aPercent * FTotalMs);
      FAudioPlayer.Seek(LTargetMs);
      End;
   If Assigned(FOnSeek) Then
      FOnSeek(aPercent);
   End);
End;

procedure TNeoVoiceNotePlayer.ApplyCurrentState;
Var
   LBaseIconColor : TAlphaColor;
Begin
If Not FLockButtonColor Then
   Begin
   If FState = TNeoVoiceNotePlayerState.vnsDisabled Then
      FButtonColor := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Disabled.Background.Color
   Else
      FButtonColor := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
   End;
If Not FLockButtonIcon Then
   Begin
   LBaseIconColor := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Text.Color;
   If TNeoColors.Luminance(FButtonColor) > 0.65 Then
      Begin
      If TNeoColors.Luminance(LBaseIconColor) > 0.65 Then
         FButtonIconColor := NeoTheme.ActiveRole(FRole).Typography.Body.Color
      Else
         FButtonIconColor := LBaseIconColor;
      End
   Else
      Begin
      If TNeoColors.Luminance(LBaseIconColor) < 0.35 Then
         FButtonIconColor := TAlphaColors.White
      Else
         FButtonIconColor := LBaseIconColor;
      End;

   If Abs(TNeoColors.Luminance(FButtonColor) - TNeoColors.Luminance(FButtonIconColor)) < 0.3 Then
      FButtonIconColor := TNeoColors.ContrastColor(FButtonColor);
   End;
End;

procedure TNeoVoiceNotePlayer.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
If Assigned(FWaveform) Then
   Begin
   FWaveform.Theme.StateNone.Shadows(False).Done;
   FWaveform.UseThemeShadows(False);
   FWaveform.UseThemeBackground(False);
   FWaveform.UseThemeBorder(False);
   FWaveform.Background.None.Done;
   FWaveform.Background.BorderNone.Done;
   FWaveform.Shadow.Clear.Done;
   End;
ApplyCurrentState;
End;

procedure TNeoVoiceNotePlayer.OnThemeChanged(aSender : TObject);
Begin
ApplyCurrentState;
InvalidateControl;
End;

function TNeoVoiceNotePlayer.GetButtonRect : TRectF;
Var
   LRect : TRectF;
   LBtnSize : Single;
Begin
LRect := GetLocalRect;
LBtnSize := Min(36.0, LRect.Height * 0.85);
Result := RectF(LRect.Left + 4.0, LRect.Top + (LRect.Height - LBtnSize) / 2.0,
                LRect.Left + 4.0 + LBtnSize, LRect.Top + (LRect.Height + LBtnSize) / 2.0);
Result.Offset(8, 0);
End;

function TNeoVoiceNotePlayer.GetSpeedPillRect : TRectF;
Var
   LRect : TRectF;
   LPillW, LPillH : Single;
Begin
If not FSpeedControlEnabled Then
   Exit(RectF(0, 0, 0, 0));

LRect := GetLocalRect;
LPillW := 42.0;
LPillH := Min(26.0, LRect.Height * 0.7);
Result := RectF(LRect.Right - LPillW - 4.0, LRect.Top + (LRect.Height - LPillH) / 2.0,
                LRect.Right - 4.0, LRect.Top + (LRect.Height + LPillH) / 2.0);
Result.Offset(-8, 0);
End;

function TNeoVoiceNotePlayer.GetWaveformRect : TRectF;
Var
   LRect, LBtnRect, LPillRect : TRectF;
   LRightBound : Single;
Begin
LRect    := GetLocalRect;
LBtnRect := GetButtonRect;

If FSpeedControlEnabled Then
   Begin
   LPillRect   := GetSpeedPillRect;
   LRightBound := LPillRect.Left - 8.0;
   End
Else
   LRightBound := LRect.Right - 4.0;

Result := RectF(LBtnRect.Right + 10.0, LRect.Top + 2.0, LRightBound, LRect.Bottom - 2.0);
End;

function TNeoVoiceNotePlayer.GetSpeedText : string;
Begin
If Abs(FSpeed - Round(FSpeed)) < 0.05 Then
   Result := Format('%.0fx', [FSpeed])
Else
   Result := Format('%.1fx', [FSpeed]);
End;

procedure TNeoVoiceNotePlayer.UpdateLayout;
Var
   LWaveRect : TRectF;
Begin
LWaveRect := GetWaveformRect;
If Assigned(FWaveform) Then
   Begin
   FWaveform.SetBounds(LWaveRect);
   End;
End;

procedure TNeoVoiceNotePlayer.Resize;
Begin
inherited Resize;
UpdateLayout;
End;

function TNeoVoiceNotePlayer.Source(const aFilePath : string) : TNeoVoiceNotePlayer;
Begin
FFilePath := aFilePath;
If Assigned(FAudioPlayer) Then
   FAudioPlayer.Source(aFilePath);
If Assigned(FWaveform) Then
   FWaveform.Source(aFilePath);
Result := Self;
End;

function TNeoVoiceNotePlayer.AutoPlay(const aValue : Boolean) : TNeoVoiceNotePlayer;
Begin
If Assigned(FAudioPlayer) Then
   FAudioPlayer.AutoPlay(aValue);
If aValue Then
   Begin
   FState := TNeoVoiceNotePlayerState.vnsPlaying;
   ApplyCurrentState;
   InvalidateControl;
   End;
Result := Self;
End;

function TNeoVoiceNotePlayer.ActiveColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
Begin
If Assigned(FWaveform) Then
   FWaveform.ActiveColor(aColor);
Result := Self;
End;

function TNeoVoiceNotePlayer.InactiveColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
Begin
If Assigned(FWaveform) Then
   FWaveform.InactiveColor(aColor);
Result := Self;
End;

function TNeoVoiceNotePlayer.ButtonColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
Begin
FLockButtonColor := True;
FButtonColor := aColor;
InvalidateControl;
Result := Self;
End;

function TNeoVoiceNotePlayer.ButtonIconColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
Begin
FLockButtonIcon := True;
FButtonIconColor := aColor;
InvalidateControl;
Result := Self;
End;

function TNeoVoiceNotePlayer.EnableSpeedControl(const aValue : Boolean) : TNeoVoiceNotePlayer;
Begin
FSpeedControlEnabled := aValue;
UpdateLayout;
InvalidateControl;
Result := Self;
End;

function TNeoVoiceNotePlayer.SpeedBgColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
Begin
FSpeedBgColor := aColor;
InvalidateControl;
Result := Self;
End;

function TNeoVoiceNotePlayer.SpeedTextColor(const aColor : TAlphaColor) : TNeoVoiceNotePlayer;
Begin
FSpeedTextColor := aColor;
InvalidateControl;
Result := Self;
End;

function TNeoVoiceNotePlayer.PlaybackSpeed(const aRate : Single) : TNeoVoiceNotePlayer;
Begin
SelectSpeed(aRate);
Result := Self;
End;

function TNeoVoiceNotePlayer.OnPlay(const aProc : TProc) : TNeoVoiceNotePlayer;
Begin
FOnPlay := aProc;
Result  := Self;
End;

function TNeoVoiceNotePlayer.OnPause(const aProc : TProc) : TNeoVoiceNotePlayer;
Begin
FOnPause := aProc;
Result   := Self;
End;

function TNeoVoiceNotePlayer.OnEnded(const aProc : TProc) : TNeoVoiceNotePlayer;
Begin
FOnEnded := aProc;
Result   := Self;
End;

function TNeoVoiceNotePlayer.OnSeek(const aProc : TProc<Single>) : TNeoVoiceNotePlayer;
Begin
FOnSeek := aProc;
Result  := Self;
End;

procedure TNeoVoiceNotePlayer.SelectSpeed(const aRate : Single);
Begin
FSpeed := aRate;
If Assigned(FAudioPlayer) Then
   FAudioPlayer.PlaybackSpeed(FSpeed);
InvalidateControl;
If FSpeedHint <> nil Then
   FSpeedHint.Hide;
End;

procedure TNeoVoiceNotePlayer.Play;
Begin
If Assigned(FAudioPlayer) Then
   Begin
   FAudioPlayer.PlaybackSpeed(FSpeed);
   FAudioPlayer.Play;
   FState := TNeoVoiceNotePlayerState.vnsPlaying;
   ApplyCurrentState;
   InvalidateControl;
   If Assigned(FOnPlay) Then
      FOnPlay();
   End;
End;

procedure TNeoVoiceNotePlayer.Pause;
Begin
If Assigned(FAudioPlayer) Then
   Begin
   FAudioPlayer.Pause;
   FState := TNeoVoiceNotePlayerState.vnsPaused;
   ApplyCurrentState;
   InvalidateControl;
   If Assigned(FOnPause) Then
      FOnPause();
   End;
End;

procedure TNeoVoiceNotePlayer.Stop;
Begin
If Assigned(FAudioPlayer) Then
   Begin
   FAudioPlayer.Stop;
   FState := TNeoVoiceNotePlayerState.vnsIdle;
   If Assigned(FWaveform) Then
      FWaveform.ProgressPercent(0.0);
   ApplyCurrentState;
   InvalidateControl;
   End;
End;

procedure TNeoVoiceNotePlayer.Seek(const aPositionMs : Int64);
Begin
If Assigned(FAudioPlayer) Then
   FAudioPlayer.Seek(aPositionMs);
End;

procedure TNeoVoiceNotePlayer.EnsureSpeedHint;
Var
   LBar : TNeoLayout;
   LSpeeds : TArray<Single>;
   I : Integer;
   LTxt : TNeoText;
Begin
If FSpeedHint = nil Then
   Begin
   FSpeedHint := Widget.Hint;
   FSpeedHint.PropWidth := 190.0;
   FSpeedHint.PropHeight := 38.0;

   LBar := Widget.Layout.Simple;
   LBar.SetBounds(RectF(0, 0, 190, 38));
   FSpeedHint.AddChild(LBar);

   LSpeeds := [0.5, 1.0, 1.5, 2.0];
   For I := 0 to High(LSpeeds) Do
      Begin
      LTxt := Widget.Text;
      LTxt.Caption(Format('%.1fx', [LSpeeds[I]]));
      LTxt.SetBounds(RectF(I * 46 + 4, 4, I * 46 + 4 + 42, 4 + 30));
      LTxt.OnClick(MakeSpeedClick(LSpeeds[I]));
      LBar.AddChild(LTxt);
      End;
   End;
End;

function TNeoVoiceNotePlayer.MakeSpeedClick(const aRate : Single) : TProc;
Begin
{ Captura por valor — não usar variável de loop no closure. }
Result :=
   procedure
   Begin
   SelectSpeed(aRate);
   End;
End;

Procedure TNeoVoiceNotePlayer.HandleSpeedPillClick;
Begin
If (FSpeedHint <> Nil) And (FSpeedHint.HintState = TNeoHintState.hsVisible) Then
   Begin
   FSpeedHint.Hide;
   Exit;
   End;
EnsureSpeedHint;
If FSpeedHint <> Nil Then
   Begin
   FSpeedHint
      .Top
      .Center
      .Offset(6.0)
      .Show(Self);
   End;
End;

procedure TNeoVoiceNotePlayer.MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
Var
   LBtnRect : TRectF;
   LPt      : TPointF;
Begin
FSpeedHintWasOpen := (FSpeedHint <> Nil) And (FSpeedHint.HintState = TNeoHintState.hsVisible);
inherited MouseDown(aButton, aShift, aX, aY);
If aButton <> TMouseButton.mbLeft Then
   Exit;

LPt      := PointF(aX, aY);
LBtnRect := GetButtonRect;

If LBtnRect.Contains(LPt) Then
   Begin
   If FState = TNeoVoiceNotePlayerState.vnsPlaying Then
      Pause
   Else
      Play;
   Exit;
   End;
End;

Procedure TNeoVoiceNotePlayer.DoClick(Const aX, aY : Single);
Var
   LPillRect : TRectF;
Begin
Inherited DoClick(aX, aY);
If FSpeedControlEnabled Then
   Begin
   LPillRect := GetSpeedPillRect;
   If LPillRect.Contains(PointF(aX, aY)) Then
      Begin
      If Not FSpeedHintWasOpen Then
         HandleSpeedPillClick;
      FSpeedHintWasOpen := False;
      Exit;
      End;
   End;
FSpeedHintWasOpen := False;
End;

procedure TNeoVoiceNotePlayer.DrawPlayButton(const aCanvas : ISkCanvas; const aRect : TRectF);
Var
   LCenterX, LCenterY, LRadius : Single;
   LIconSize, LLeft, LTop      : Single;
   LBuilder                    : ISkPathBuilder;
   LPath                       : ISkPath;
Begin
LCenterX := aRect.Left + aRect.Width / 2.0;
LCenterY := aRect.Top + aRect.Height / 2.0;
LRadius  := Min(aRect.Width, aRect.Height) / 2.0;

{ Desenhar círculo de fundo do botão }
FPaint.Reset;
FPaint.Style := TSkPaintStyle.Fill;
FPaint.AntiAlias := True;
FPaint.Color := FButtonColor;
aCanvas.DrawCircle(LCenterX, LCenterY, LRadius, FPaint);

{ Se o botão for muito claro (ex: branco), desenha uma borda sutil para contraste com o fundo }
If TNeoColors.Luminance(FButtonColor) > 0.82 Then
   Begin
   FPaint.Reset;
   FPaint.Style := TSkPaintStyle.Stroke;
   FPaint.StrokeWidth := 1.0;
   FPaint.AntiAlias := True;
   FPaint.Color := TNeoColors.WithAlpha(TAlphaColors.Black, 0.15);
   aCanvas.DrawCircle(LCenterX, LCenterY, LRadius - 0.5, FPaint);
   End;

{ Desenhar Ícone Play / Pause em Skia }
FPaint.Reset;
FPaint.Style := TSkPaintStyle.Fill;
FPaint.AntiAlias := True;
FPaint.Color := FButtonIconColor;
LIconSize    := LRadius * 0.55;

If FState = TNeoVoiceNotePlayerState.vnsPlaying Then
   Begin
   { Ícone de Pause: Duas barras verticais }
   LLeft := LCenterX - LIconSize * 0.45;
   LTop  := LCenterY - LIconSize * 0.5;
   aCanvas.DrawRect(RectF(LLeft, LTop, LLeft + LIconSize * 0.3, LTop + LIconSize), FPaint);

   LLeft := LCenterX + LIconSize * 0.15;
   aCanvas.DrawRect(RectF(LLeft, LTop, LLeft + LIconSize * 0.3, LTop + LIconSize), FPaint);
   End
Else
   Begin
   { Ícone de Play: Triângulo apontando para a direita }
   LBuilder := FPlayBuilder;
   LLeft    := LCenterX - LIconSize * 0.35;
   LTop     := LCenterY - LIconSize * 0.5;
   LBuilder.MoveTo(LLeft, LTop);
   LBuilder.LineTo(LLeft + LIconSize * 0.9, LCenterY);
   LBuilder.LineTo(LLeft, LTop + LIconSize);
   LBuilder.Close;
   LPath := LBuilder.Detach;
   aCanvas.DrawPath(LPath, FPaint);
   End;
End;

procedure TNeoVoiceNotePlayer.DrawSpeedPill(const aCanvas : ISkCanvas; const aRect : TRectF);
Var
   LRadius : Single;
   LText   : string;
   LFont   : ISkFont;
   LBounds : TRectF;
   LX, LY  : Single;
Begin
If not FSpeedControlEnabled Then
   Exit;

{ Desenhar Pill de Fundo }
FPaint.Reset;
FPaint.Style := TSkPaintStyle.Fill;
FPaint.AntiAlias := True;
FPaint.Color := FSpeedBgColor;
LRadius := aRect.Height / 2.0;

aCanvas.DrawRoundRect(aRect, LRadius, LRadius, FPaint);

{ Desenhar Texto de Velocidade em Skia }
LText := GetSpeedText;
FPaint.Color := FSpeedTextColor;

FSpeedFont.Size := Max(10.0, aRect.Height * 0.5);
LFont := FSpeedFont;
LFont.MeasureText(LText, LBounds, FPaint);

LX := aRect.Left + (aRect.Width - LBounds.Width) / 2.0 - LBounds.Left;
LY := aRect.Top + (aRect.Height - LBounds.Height) / 2.0 - LBounds.Top;

aCanvas.DrawSimpleText(LText, LX, LY, LFont, FPaint);
End;

procedure TNeoVoiceNotePlayer.PaintMidground(const aCanvas : ISkCanvas);
Var
   LBtnRect, LPillRect : TRectF;
Begin
inherited PaintMidground(aCanvas);

LBtnRect := GetButtonRect;
DrawPlayButton(aCanvas, LBtnRect);

If FSpeedControlEnabled Then
   Begin
   LPillRect := GetSpeedPillRect;
   DrawSpeedPill(aCanvas, LPillRect);
   End;
End;

end.
