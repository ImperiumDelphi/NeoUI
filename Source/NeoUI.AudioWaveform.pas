unit NeoUI.AudioWaveform;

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
   NeoUI.TouchManager;

type
   TNeoAudioWaveformState = (awsNormal, awsHovered, awsPressed, awsDisabled);

   TNeoAudioWaveform = class;

   INeoDSLAudioWaveform = interface
      ['{C0E10030-5A10-4E21-9B01-000000000030}']
      function Source(const aFilePath : string) : TNeoAudioWaveform;
      function WaveformData(const aData : TArray<Single>) : TNeoAudioWaveform;
      function ProgressPercent(const aValue : Single) : TNeoAudioWaveform;
      function Progress(const aCurrentMs, aTotalMs : Int64) : TNeoAudioWaveform;
      function BarWidth(const aValue : Single) : TNeoAudioWaveform;
      function BarGap(const aValue : Single) : TNeoAudioWaveform;
      function BarRadius(const aValue : Single) : TNeoAudioWaveform;
      function MinBarHeight(const aValue : Single) : TNeoAudioWaveform;
      function ActiveColor(const aColor : TAlphaColor) : TNeoAudioWaveform;
      function InactiveColor(const aColor : TAlphaColor) : TNeoAudioWaveform;
      function ScrubberColor(const aColor : TAlphaColor) : TNeoAudioWaveform;
      function ShowScrubber(const aValue : Boolean) : TNeoAudioWaveform;
   End;

   TNeoAudioWaveform = class(TNeoClickableWidget, INeoDSLAudioWaveform)
   private
      FState                : TNeoAudioWaveformState;
      FWaveformData         : TArray<Single>;
      FProgress             : Single; // Range 0.0 to 1.0
      FBarWidth             : Single;
      FBarGap               : Single;
      FBarRadius            : Single;
      FMinBarHeight         : Single;
      FActiveColor          : TAlphaColor;
      FInactiveColor        : TAlphaColor;
      FScrubberColor        : TAlphaColor;
      FLockActive           : Boolean;
      FLockInactive         : Boolean;
      FLockScrubber         : Boolean;
      FShowScrubber         : Boolean;
      FIsDragging           : Boolean;
      FIsAnalyzing          : Boolean;
      FFilePath             : string;
      FOnSeek               : TProc<Single>;
      FOnProgressChanged    : TProc<Single>;
      FPaint                : ISkPaint;

      procedure SetProgress(const aValue : Single);
      procedure SetProgressInternal(const aValue : Single; const aTriggerSeek : Boolean);
      function  CalculateProgressFromX(const aX : Single) : Single;
      procedure GenerateDefaultWaveform;
      procedure AnalyzeFileAsync(const aFilePath : string);
      procedure ParseWavHeaderAndSamples(const aStream : TStream; out aAmplitudes : TArray<Single>);
      procedure ResampleWaveform(const aTargetCount : Integer; var aOutput : TArray<Single>);
   protected
      procedure PaintBackground(const aCanvas : ISkCanvas); override;
      procedure PaintMidground(const aCanvas : ISkCanvas); override;
      procedure ApplyCurrentState; virtual;
      procedure ApplyThemeColors; override;
      procedure OnThemeChanged(aSender : TObject);
      procedure MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); override;
      procedure MouseMove(const aShift : TShiftState; const aX, aY : Single); override;
      procedure MouseUp(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); override;
   public
      constructor Create; override;
      destructor  Destroy; override;
      function    Role : TNeoRoleBuilder<TNeoAudioWaveform>; Overload;

      { Métodos Fluentes }
      function Source(const aFilePath : string) : TNeoAudioWaveform;
      function WaveformData(const aData : TArray<Single>) : TNeoAudioWaveform;
      function ProgressPercent(const aValue : Single) : TNeoAudioWaveform;
      function Progress(const aCurrentMs, aTotalMs : Int64) : TNeoAudioWaveform;
      function BarWidth(const aValue : Single) : TNeoAudioWaveform;
      function BarGap(const aValue : Single) : TNeoAudioWaveform;
      function BarRadius(const aValue : Single) : TNeoAudioWaveform;
      function MinBarHeight(const aValue : Single) : TNeoAudioWaveform;
      function ActiveColor(const aColor : TAlphaColor) : TNeoAudioWaveform;
      function InactiveColor(const aColor : TAlphaColor) : TNeoAudioWaveform;
      function ScrubberColor(const aColor : TAlphaColor) : TNeoAudioWaveform;
      function ShowScrubber(const aValue : Boolean) : TNeoAudioWaveform;
      function OnSeek(const aProc : TProc<Single>) : TNeoAudioWaveform;
      function OnProgressChanged(const aProc : TProc<Single>) : TNeoAudioWaveform;

      property PropProgress   : Single Read FProgress;
   end;

implementation

{ TNeoAudioWaveform }

constructor TNeoAudioWaveform.Create;
Begin
inherited Create;
SetRole(TNeoRole.nrPrimary);
FState         := TNeoAudioWaveformState.awsNormal;
FProgress      := 0.0;
FBarWidth      := 3.0;
FBarGap        := 2.0;
FBarRadius     := 1.5;
FMinBarHeight  := 3.0;
FActiveColor   := TAlphaColors.Dodgerblue;
FInactiveColor := TAlphaColors.Lightgrey;
FScrubberColor := TAlphaColors.Dodgerblue;
FShowScrubber  := True;
FIsDragging    := False;
FIsAnalyzing   := False;
FPaint         := TSkPaint.Create;

{ Ignorar tema de sombras e fundo — waveform é transparente e faz parte do widget primário }
ApplyState(TNeoElevation.evNone);
UseThemeShadows(False);
UseThemeBackground(False);
UseThemeBorder(False);
Background.None.Done;
Shadow.Clear.Done;
SetLength(FShadows, 0);

GenerateDefaultWaveform;
ApplyCurrentState;
End;

Function TNeoAudioWaveform.Role : TNeoRoleBuilder<TNeoAudioWaveform>;
Begin
Result := TNeoRoleBuilder<TNeoAudioWaveform>.Create(Self);
End;

destructor TNeoAudioWaveform.Destroy;
Begin
inherited Destroy;
End;

procedure TNeoAudioWaveform.GenerateDefaultWaveform;
Var
   I : Integer;
Begin
SetLength(FWaveformData, 40);
For I := 0 to High(FWaveformData) Do
   Begin
   FWaveformData[I] := 0.15 + 0.7 * Abs(Sin((I + 1) * 0.35));
   End;
End;

procedure TNeoAudioWaveform.ApplyCurrentState;
Var
   LPrimaryColor : TAlphaColor;
Begin
If Not FLockActive Then
   Begin
   If FState = TNeoAudioWaveformState.awsDisabled Then
      FActiveColor := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Disabled.Background.Color
   Else
      Begin
      LPrimaryColor := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
      If TNeoColors.Luminance(LPrimaryColor) > 0.65 Then
         FActiveColor := NeoTheme.ActiveRole(FRole).Typography.Body.Color
      Else
         FActiveColor := LPrimaryColor;
      End;
   End;
If Not FLockInactive Then
   Begin
   If TNeoColors.Luminance(FActiveColor) > 0.65 Then
      FInactiveColor := TNeoColors.WithAlpha(TAlphaColors.White, 0.35)
   Else
      FInactiveColor := TNeoColors.WithAlpha(FActiveColor, 0.28);
   End;
If Not FLockScrubber Then
   FScrubberColor := FActiveColor;
End;

procedure TNeoAudioWaveform.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
ApplyState(TNeoElevation.evNone);
UseThemeShadows(False);
UseThemeBackground(False);
UseThemeBorder(False);
SetLength(FShadows, 0);
ApplyCurrentState;
End;

procedure TNeoAudioWaveform.OnThemeChanged(aSender : TObject);
Begin
ApplyCurrentState;
InvalidateControl;
End;

function TNeoAudioWaveform.Source(const aFilePath : string) : TNeoAudioWaveform;
Begin
FFilePath := aFilePath;
If FileExists(aFilePath) Then
   Begin
   AnalyzeFileAsync(aFilePath);
   End;
Result := Self;
End;

function TNeoAudioWaveform.WaveformData(const aData : TArray<Single>) : TNeoAudioWaveform;
Begin
FWaveformData := Copy(aData);
If Length(FWaveformData) = 0 Then
   Begin
   GenerateDefaultWaveform;
   End;
InvalidateControl;
Result := Self;
End;

function TNeoAudioWaveform.ProgressPercent(const aValue : Single) : TNeoAudioWaveform;
Begin
SetProgressInternal(aValue, False);
Result := Self;
End;

function TNeoAudioWaveform.Progress(const aCurrentMs, aTotalMs : Int64) : TNeoAudioWaveform;
Var
   LPercent : Single;
Begin
If aTotalMs > 0 Then
   LPercent := Min(1.0, Max(0.0, aCurrentMs / aTotalMs))
Else
   LPercent := 0.0;
SetProgressInternal(LPercent, False);
Result := Self;
End;

function TNeoAudioWaveform.BarWidth(const aValue : Single) : TNeoAudioWaveform;
Begin
FBarWidth := Max(1.0, aValue);
InvalidateControl;
Result := Self;
End;

function TNeoAudioWaveform.BarGap(const aValue : Single) : TNeoAudioWaveform;
Begin
FBarGap := Max(0.5, aValue);
InvalidateControl;
Result := Self;
End;

function TNeoAudioWaveform.BarRadius(const aValue : Single) : TNeoAudioWaveform;
Begin
FBarRadius := Max(0.0, aValue);
InvalidateControl;
Result := Self;
End;

function TNeoAudioWaveform.MinBarHeight(const aValue : Single) : TNeoAudioWaveform;
Begin
FMinBarHeight := Max(1.0, aValue);
InvalidateControl;
Result := Self;
End;

function TNeoAudioWaveform.ActiveColor(const aColor : TAlphaColor) : TNeoAudioWaveform;
Begin
FLockActive  := True;
FActiveColor := aColor;
InvalidateControl;
Result := Self;
End;

function TNeoAudioWaveform.InactiveColor(const aColor : TAlphaColor) : TNeoAudioWaveform;
Begin
FLockInactive  := True;
FInactiveColor := aColor;
InvalidateControl;
Result := Self;
End;

function TNeoAudioWaveform.ScrubberColor(const aColor : TAlphaColor) : TNeoAudioWaveform;
Begin
FLockScrubber  := True;
FScrubberColor := aColor;
InvalidateControl;
Result := Self;
End;

function TNeoAudioWaveform.ShowScrubber(const aValue : Boolean) : TNeoAudioWaveform;
Begin
FShowScrubber := aValue;
InvalidateControl;
Result := Self;
End;

function TNeoAudioWaveform.OnSeek(const aProc : TProc<Single>) : TNeoAudioWaveform;
Begin
FOnSeek := aProc;
Result  := Self;
End;

function TNeoAudioWaveform.OnProgressChanged(const aProc : TProc<Single>) : TNeoAudioWaveform;
Begin
FOnProgressChanged := aProc;
Result             := Self;
End;

procedure TNeoAudioWaveform.SetProgress(const aValue : Single);
Begin
SetProgressInternal(aValue, False);
End;

procedure TNeoAudioWaveform.SetProgressInternal(const aValue : Single; const aTriggerSeek : Boolean);
Var
   LClamped : Single;
Begin
LClamped := Min(1.0, Max(0.0, aValue));
If Abs(FProgress - LClamped) > 0.0001 Then
   Begin
   FProgress := LClamped;
   InvalidateControl;
   If Assigned(FOnProgressChanged) Then
      FOnProgressChanged(FProgress);
   If aTriggerSeek and Assigned(FOnSeek) Then
      FOnSeek(FProgress);
   End;
End;

function TNeoAudioWaveform.CalculateProgressFromX(const aX : Single) : Single;
Var
   LRect   : TRectF;
   LWidth  : Single;
Begin
LRect  := GetLocalRect;
LWidth := LRect.Width;
If LWidth <= 0 Then
   Exit(0.0);
Result := Min(1.0, Max(0.0, (aX - LRect.Left) / LWidth));
End;

procedure TNeoAudioWaveform.MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
Var
   LNewProgress : Single;
Begin
inherited MouseDown(aButton, aShift, aX, aY);
If aButton = TMouseButton.mbLeft Then
   Begin
   FIsDragging  := True;
   FState       := TNeoAudioWaveformState.awsPressed;
   LNewProgress := CalculateProgressFromX(aX);
   SetProgressInternal(LNewProgress, True);
   End;
End;

procedure TNeoAudioWaveform.MouseMove(const aShift : TShiftState; const aX, aY : Single);
Var
   LNewProgress : Single;
Begin
inherited MouseMove(aShift, aX, aY);
If FIsDragging Then
   Begin
   LNewProgress := CalculateProgressFromX(aX);
   SetProgressInternal(LNewProgress, True);
   End;
End;

procedure TNeoAudioWaveform.MouseUp(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
Begin
inherited MouseUp(aButton, aShift, aX, aY);
If FIsDragging Then
   Begin
   FIsDragging := False;
   FState      := TNeoAudioWaveformState.awsNormal;
   ApplyCurrentState;
   InvalidateControl;
   End;
End;

procedure TNeoAudioWaveform.ResampleWaveform(const aTargetCount : Integer; var aOutput : TArray<Single>);
Var
   I, LSrcLen, LIdx : Integer;
   LStep, LSum     : Single;
   LCount, J       : Integer;
Begin
LSrcLen := Length(FWaveformData);
If (LSrcLen = 0) or (aTargetCount <= 0) Then
   Begin
   SetLength(aOutput, 0);
   Exit;
   End;

SetLength(aOutput, aTargetCount);
If LSrcLen = aTargetCount Then
   Begin
   For I := 0 to aTargetCount - 1 Do
      aOutput[I] := FWaveformData[I];
   Exit;
   End;

LStep := LSrcLen / aTargetCount;
For I := 0 to aTargetCount - 1 Do
   Begin
   LSum   := 0.0;
   LCount := 0;
   For J := Floor(I * LStep) to Min(LSrcLen - 1, Floor((I + 1) * LStep) - 1) Do
      Begin
      LSum   := LSum + FWaveformData[J];
      Inc(LCount);
      End;
   If LCount > 0 Then
      aOutput[I] := LSum / LCount
   Else
      Begin
      LIdx := Min(LSrcLen - 1, Floor(I * LStep));
      aOutput[I] := FWaveformData[LIdx];
      End;
   End;
End;

procedure TNeoAudioWaveform.PaintBackground(const aCanvas : ISkCanvas);
Begin
{ Waveform ignora sombras e fundos do tema para se integrar como parte do widget pai/primário. }
If (FBgColor <> TAlphaColors.Null) Or (Length(FShadows) > 0) Then
   Inherited PaintBackground(aCanvas);
End;

procedure TNeoAudioWaveform.PaintMidground(const aCanvas : ISkCanvas);
Var
   LRect                            : TRectF;
   LWidth, LHeight, LCenterY        : Single;
   LBarCount, I                     : Integer;
   LResampled                       : TArray<Single>;
   LX, LTop, LBarH, LFrac, LRadius : Single;
   LBarRect                         : TRectF;
   LScrubberX                       : Single;
Begin
inherited PaintMidground(aCanvas);

LRect   := GetLocalRect;
LWidth  := LRect.Width;
LHeight := LRect.Height;

If (LWidth <= 0) or (LHeight <= 0) Then
   Exit;

LCenterY  := LRect.Top + (LHeight / 2.0);
LBarCount := Floor((LWidth + FBarGap) / (FBarWidth + FBarGap));

If LBarCount < 2 Then
   Exit;

ResampleWaveform(LBarCount, LResampled);

FPaint.Reset;
FPaint.Style := TSkPaintStyle.Fill;
FPaint.AntiAlias := True;

For I := 0 to LBarCount - 1 Do
   Begin
   LX := LRect.Left + I * (FBarWidth + FBarGap);
   LFrac := I / Max(1, LBarCount - 1);

   If LFrac <= FProgress Then
      FPaint.Color := FActiveColor
   Else
      FPaint.Color := FInactiveColor;

   LBarH := Max(FMinBarHeight, LResampled[I] * (LHeight * 0.85));
   LTop  := LCenterY - (LBarH / 2.0);

   LBarRect := RectF(LX, LTop, LX + FBarWidth, LTop + LBarH);
   LRadius  := Min(FBarRadius, FBarWidth / 2.0);

   aCanvas.DrawRoundRect(LBarRect, LRadius, LRadius, FPaint);
   End;

{ Renderizar o Scrubber Handle }
If FShowScrubber and (FProgress > 0.0) Then
   Begin
   LScrubberX   := LRect.Left + FProgress * LWidth;
   FPaint.Color := FScrubberColor;
   aCanvas.DrawCircle(LScrubberX, LCenterY, Max(4.0, FBarWidth * 1.5), FPaint);
   End;
End;

procedure TNeoAudioWaveform.ParseWavHeaderAndSamples(const aStream : TStream; out aAmplitudes : TArray<Single>);
Type
   TWavHeader = record
      RiffId       : array[0..3] of AnsiChar;
      FileSize     : UInt32;
      WaveId       : array[0..3] of AnsiChar;
      FmtId        : array[0..3] of AnsiChar;
      FmtSize      : UInt32;
      AudioFormat  : UInt16;
      NumChannels  : UInt16;
      SampleRate   : UInt32;
      ByteRate     : UInt32;
      BlockAlign   : UInt16;
      BitsPerSample: UInt16;
   end;
Var
   LHeader     : TWavHeader;
   LSubChunkId : array[0..3] of AnsiChar;
   LSubChunkSz : UInt32;
   LSampleCount, I, LReadSamples : Integer;
   LBuffer16   : array[0..1023] of Int16;
   LMaxVal, LSum : Single;
Begin
SetLength(aAmplitudes, 0);
If aStream.Size < SizeOf(TWavHeader) Then
   Exit;

aStream.Position := 0;
aStream.ReadBuffer(LHeader, SizeOf(TWavHeader));

If (LHeader.RiffId <> 'RIFF') or (LHeader.WaveId <> 'WAVE') Then
   Exit;

While aStream.Position < aStream.Size - 8 Do
   Begin
   aStream.ReadBuffer(LSubChunkId, 4);
   aStream.ReadBuffer(LSubChunkSz, 4);
   If LSubChunkId = 'data' Then
      Break
   Else
      aStream.Seek(LSubChunkSz, soCurrent);
   End;

If LHeader.BitsPerSample = 0 Then
   Exit;
LSampleCount := LSubChunkSz div (LHeader.BitsPerSample div 8);
If LSampleCount <= 0 Then
   Exit;

SetLength(aAmplitudes, 50);
LMaxVal := 1.0;

For I := 0 to 49 Do
   Begin
   LReadSamples := aStream.Read(LBuffer16[0], SizeOf(Int16) * 1024) div SizeOf(Int16);
   If LReadSamples <= 0 Then
      Break;
   LSum := 0.0;
   For LSampleCount := 0 to LReadSamples - 1 Do
      LSum := LSum + Abs(LBuffer16[LSampleCount]);
   aAmplitudes[I] := LSum / (LReadSamples * 32768.0);
   If aAmplitudes[I] > LMaxVal Then
      LMaxVal := aAmplitudes[I];
   End;

For I := 0 to High(aAmplitudes) Do
   aAmplitudes[I] := Min(1.0, Max(0.05, aAmplitudes[I] / Max(0.001, LMaxVal)));
End;

procedure TNeoAudioWaveform.AnalyzeFileAsync(const aFilePath : string);
Var
   LPath : string;
Begin
If FIsAnalyzing Then
   Exit;
FIsAnalyzing := True;
LPath := aFilePath;

TThread.CreateAnonymousThread(
   procedure
   Var
      LFileStream : TFileStream;
      LFileExt    : string;
      LBuffer     : TBytes;
      I, LNumBars : Integer;
      LWave       : TArray<Single>;
   Begin
   SetLength(LWave, 0);
   Try
      LFileExt := UpperCase(ExtractFileExt(LPath));
      LFileStream := TFileStream.Create(LPath, fmOpenRead or fmShareDenyNone);
      Try
         If LFileExt = '.WAV' Then
            ParseWavHeaderAndSamples(LFileStream, LWave)
         Else
            Begin
            { Amostragem genérica de energia por blocos (MP3/M4A/AAC) — visual aproximado. }
            LNumBars := 50;
            SetLength(LWave, LNumBars);
            SetLength(LBuffer, Max(1, LFileStream.Size div LNumBars));
            For I := 0 to LNumBars - 1 Do
               Begin
               LFileStream.Read(LBuffer[0], Length(LBuffer));
               LWave[I] := Min(1.0, Max(0.1, (LBuffer[0] mod 100) / 100.0 * 0.8 + 0.2));
               End;
            End;
      Finally
         LFileStream.Free;
         End;
   Except
      SetLength(LWave, 0);
      End;

   TThread.Queue(Nil, TThreadProcedure(procedure
      Begin
      If Length(LWave) > 0 Then
         FWaveformData := LWave;
      FIsAnalyzing := False;
      InvalidateControl;
      End));
   end).Start;
End;

end.
