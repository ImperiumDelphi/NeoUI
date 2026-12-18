Unit NeoUI.WeekStrip;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.DateUtils,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.I18n,
   NeoUI.CoreControl,
   NeoUI.WidgetBase,
   NeoUI.Theme,
   NeoUI.Ani,
   NeoUI.Style.Neumorphism;

Type
   TNeoWeekStrip = Class(TNeoClickableWidget)
   Private
      FWeekStart       : TDateTime;
      FSelectedDate    : TDateTime;
      FAccentColor     : TAlphaColor;
      FMarkers         : TDictionary<Integer, TArray<TAlphaColor>>;
      FHoverIndex        : Integer;
      FDownIndex         : Integer;
      FIndicatorPos      : Single;
      FIndicatorAniID    : Integer;
      FPrevWeekStart     : TDateTime;
      FPrevSelectedDate  : TDateTime;
      FWeekSlideProgress : Single;
      FWeekSlideDir      : Integer; // +1 = próxima semana (entra da direita), -1 = anterior (entra da esquerda)
      FWeekSlideAniID    : Integer;
      FFontDow           : ISkFont;
      FDrawPaint         : ISkPaint;
      FFontDay           : ISkFont;
      FFontDayBold       : ISkFont;
      FOnDateChange      : TProc<TDateTime>;
      FOnWeekChange      : TProc<TDateTime, TDateTime>;
      Function  CellRectAt(aIndex : Integer) : TRectF;
      Function  CellRectAtFloat(Const aPos : Single) : TRectF;
      Function  SelectedIndex : Integer;
      Procedure AnimateIndicatorTo(Const aTargetIdx : Integer; Const aAnimate : Boolean);
      Procedure StartWeekSlide(Const aOldWeekStart, aOldSelDate : TDateTime; Const aDir : Integer);
      Procedure PaintWeekPage(Const aCanvas : ISkCanvas; Const aWeekStart, aSelDate : TDateTime;
         Const aIndicatorPos : Single; Const aAllowHoverDown : Boolean);
      Function  HitIndexAt(aX, aY : Single) : Integer;
      Procedure EnsureFonts;
      Procedure NotifyWeekChange;
   Protected
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseMove(Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseLeave(Const aX, aY : Single); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function SelectedDate    (Const aDate   : TDateTime)                                    : TNeoWeekStrip;
      Function WeekStart       (Const aDate   : TDateTime)                                    : TNeoWeekStrip;
      Function NextWeek                                                                       : TNeoWeekStrip;
      Function PrevWeek                                                                       : TNeoWeekStrip;
      Function GoToday                                                                        : TNeoWeekStrip;
      Function AccentColor     (Const aColor  : TAlphaColor)                                  : TNeoWeekStrip;
      Function SetDayMarkers   (Const aDate   : TDateTime; Const aColors : TArray<TAlphaColor>) : TNeoWeekStrip;
      Function ClearDayMarkers                                                                : TNeoWeekStrip;
      Function OnDateChange    (Const aProc   : TProc<TDateTime>)                             : TNeoWeekStrip;
      Function OnWeekChange    (Const aProc   : TProc<TDateTime, TDateTime>)                  : TNeoWeekStrip;

   End;

Implementation

Const
   DOW_PT : Array[1..7] Of String = ('Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb');

Function StartOfWeekSunday(Const aDate : TDateTime) : TDateTime;
Var
   LDow : Integer;
Begin
LDow   := DayOfWeek(DateOf(aDate)); // 1=Dom .. 7=Sab
Result := DateOf(aDate) - (LDow - 1);
End;

{ TNeoWeekStrip }

Constructor TNeoWeekStrip.Create;
Begin
Inherited Create;
FSelectedDate      := Date;
FWeekStart         := StartOfWeekSunday(FSelectedDate);
FIndicatorPos      := SelectedIndex;
FIndicatorAniID    := 0;
FPrevWeekStart     := FWeekStart;
FPrevSelectedDate  := FSelectedDate;
FWeekSlideProgress := 1.0;
FWeekSlideDir      := 0;
FWeekSlideAniID    := 0;
FAccentColor       := $FF1E3A5F;
FMarkers      := TDictionary<Integer, TArray<TAlphaColor>>.Create;
FHoverIndex   := -1;
FDownIndex    := -1;
PropHeight    := 68;
PropHitTest   := True;
FDrawPaint    := TSkPaint.Create;
FDrawPaint.AntiAlias := True;
End;

Destructor TNeoWeekStrip.Destroy;
Begin
If FIndicatorAniID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FIndicatorAniID);
   FIndicatorAniID := 0;
   End;
If FWeekSlideAniID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FWeekSlideAniID);
   FWeekSlideAniID := 0;
   End;
FMarkers.Free;
FDrawPaint := Nil;
Inherited Destroy;
End;

Procedure TNeoWeekStrip.EnsureFonts;
Var
   LTypeNorm : ISkTypeface;
   LTypeBold : ISkTypeface;
Begin
If FFontDow <> Nil Then
   Exit;
LTypeNorm    := TSkTypeface.MakeFromName('Roboto', TSkFontStyle.Normal);
LTypeBold    := TSkTypeface.MakeFromName('Roboto', TSkFontStyle.Bold);
FFontDow     := TSkFont.Create(LTypeNorm, 11);
FFontDay     := TSkFont.Create(LTypeNorm, 15);
FFontDayBold := TSkFont.Create(LTypeBold, 15);
End;

Function TNeoWeekStrip.CellRectAt(aIndex : Integer) : TRectF;
Begin
Result := CellRectAtFloat(aIndex);
End;

Function TNeoWeekStrip.CellRectAtFloat(Const aPos : Single) : TRectF;
Var
   LGap   : Single;
   LCellW : Single;
   LX     : Single;
Begin
LGap   := 4;
LCellW := Max(24, (PropWidth - (LGap * 6)) / 7);
LX     := aPos * (LCellW + LGap);
Result := RectF(LX, 2, LX + LCellW, PropHeight - 2);
End;

Function TNeoWeekStrip.SelectedIndex : Integer;
Var
   LDiff : Integer;
Begin
LDiff := Trunc(FSelectedDate) - Trunc(FWeekStart);
If (LDiff >= 0) And (LDiff <= 6) Then
   Result := LDiff
Else
   Result := -1;
End;

Procedure TNeoWeekStrip.AnimateIndicatorTo(Const aTargetIdx : Integer; Const aAnimate : Boolean);
Begin
If FIndicatorAniID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FIndicatorAniID);
   FIndicatorAniID := 0;
   End;

If (aTargetIdx < 0) Or (Not aAnimate) Or (FIndicatorPos < 0) Or SameValue(FIndicatorPos, aTargetIdx, 0.001) Then
   Begin
   FIndicatorPos := aTargetIdx;
   InvalidateControl;
   Exit;
   End;

FIndicatorAniID := TNeoAnimator.Setup
   .StartFrom(FIndicatorPos)
   .FinishAt(Single(aTargetIdx))
   .Duration(0.65)
   .AniType.EaseOut
   .Interpolation.Cubic
   .AnimateFloat(
      Procedure(aId : Integer; aVal : Single)
      Begin
      FIndicatorPos := aVal;
      InvalidateControl;
      End)
   .OnFinish(
      Procedure
      Begin
      FIndicatorAniID := 0;
      FIndicatorPos   := aTargetIdx;
      InvalidateControl;
      End)
   .Start;
End;

Procedure TNeoWeekStrip.StartWeekSlide(Const aOldWeekStart, aOldSelDate : TDateTime; Const aDir : Integer);
Begin
If FWeekSlideAniID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FWeekSlideAniID);
   FWeekSlideAniID := 0;
   End;

If (aDir = 0) Or (PropWidth <= 1) Then
   Begin
   FWeekSlideProgress := 1.0;
   FWeekSlideDir      := 0;
   InvalidateControl;
   Exit;
   End;

FPrevWeekStart     := aOldWeekStart;
FPrevSelectedDate  := aOldSelDate;
FWeekSlideDir      := aDir;
FWeekSlideProgress := 0.0;

FWeekSlideAniID := TNeoAnimator.Setup
   .StartFrom(Single(0.0))
   .FinishAt(Single(1.0))
   .Duration(0.70)
   .AniType.EaseOut
   .Interpolation.Cubic
   .AnimateFloat(
      Procedure(aId : Integer; aVal : Single)
      Begin
      FWeekSlideProgress := aVal;
      InvalidateControl;
      End)
   .OnFinish(
      Procedure
      Begin
      FWeekSlideAniID    := 0;
      FWeekSlideProgress := 1.0;
      FWeekSlideDir      := 0;
      InvalidateControl;
      End)
   .Start;
End;

Function TNeoWeekStrip.HitIndexAt(aX, aY : Single) : Integer;
Var
   I : Integer;
   R : TRectF;
Begin
Result := -1;
For I := 0 To 6 Do
   Begin
   R := CellRectAt(I);
   If R.Contains(PointF(aX, aY)) Then
      Exit(I);
   End;
End;

Procedure TNeoWeekStrip.NotifyWeekChange;
Begin
If Assigned(FOnWeekChange) Then
   FOnWeekChange(FWeekStart, FWeekStart + 6);
End;

Function TNeoWeekStrip.SelectedDate(Const aDate : TDateTime) : TNeoWeekStrip;
Var
   LNewDate   : TDateTime;
   LNewStart  : TDateTime;
   LOldWeek   : TDateTime;
   LOldSel    : TDateTime;
   LWeekChg   : Boolean;
   LSlideDir  : Integer;
Begin
Result    := Self;
LNewDate  := DateOf(aDate);
LNewStart := StartOfWeekSunday(LNewDate);
LOldWeek  := FWeekStart;
LOldSel   := FSelectedDate;
LWeekChg  := Trunc(LNewStart) <> Trunc(FWeekStart);
FSelectedDate := LNewDate;
FWeekStart    := LNewStart;
AnimateIndicatorTo(SelectedIndex, True);
If LWeekChg Then
   Begin
   If Trunc(LNewStart) > Trunc(LOldWeek) Then
      LSlideDir := 1
   Else
      LSlideDir := -1;
   StartWeekSlide(LOldWeek, LOldSel, LSlideDir);
   NotifyWeekChange;
   End;
End;

Function TNeoWeekStrip.WeekStart(Const aDate : TDateTime) : TNeoWeekStrip;
Var
   LOldWeek  : TDateTime;
   LOldSel   : TDateTime;
   LNewStart : TDateTime;
   LSlideDir : Integer;
Begin
Result    := Self;
LOldWeek  := FWeekStart;
LOldSel   := FSelectedDate;
LNewStart := DateOf(aDate);
FWeekStart := LNewStart;
AnimateIndicatorTo(SelectedIndex, False);
If Trunc(LNewStart) <> Trunc(LOldWeek) Then
   Begin
   If Trunc(LNewStart) > Trunc(LOldWeek) Then
      LSlideDir := 1
   Else
      LSlideDir := -1;
   StartWeekSlide(LOldWeek, LOldSel, LSlideDir);
   End;
NotifyWeekChange;
End;

Function TNeoWeekStrip.NextWeek : TNeoWeekStrip;
Var
   LOldWeek : TDateTime;
   LOldSel  : TDateTime;
Begin
Result        := Self;
LOldWeek      := FWeekStart;
LOldSel       := FSelectedDate;
FWeekStart    := FWeekStart + 7;
FSelectedDate := FSelectedDate + 7;
AnimateIndicatorTo(SelectedIndex, False);
StartWeekSlide(LOldWeek, LOldSel, 1);
NotifyWeekChange;
If Assigned(FOnDateChange) Then
   FOnDateChange(FSelectedDate);
End;

Function TNeoWeekStrip.PrevWeek : TNeoWeekStrip;
Var
   LOldWeek : TDateTime;
   LOldSel  : TDateTime;
Begin
Result        := Self;
LOldWeek      := FWeekStart;
LOldSel       := FSelectedDate;
FWeekStart    := FWeekStart - 7;
FSelectedDate := FSelectedDate - 7;
AnimateIndicatorTo(SelectedIndex, False);
StartWeekSlide(LOldWeek, LOldSel, -1);
NotifyWeekChange;
If Assigned(FOnDateChange) Then
   FOnDateChange(FSelectedDate);
End;

Function TNeoWeekStrip.GoToday : TNeoWeekStrip;
Var
   LOldWeek  : TDateTime;
   LOldSel   : TDateTime;
   LSameWk   : Boolean;
   LSlideDir : Integer;
Begin
Result        := Self;
LOldWeek      := FWeekStart;
LOldSel       := FSelectedDate;
FSelectedDate := Date;
FWeekStart    := StartOfWeekSunday(FSelectedDate);
LSameWk       := Trunc(FWeekStart) = Trunc(LOldWeek);
AnimateIndicatorTo(SelectedIndex, True);
If Not LSameWk Then
   Begin
   If Trunc(FWeekStart) > Trunc(LOldWeek) Then
      LSlideDir := 1
   Else
      LSlideDir := -1;
   StartWeekSlide(LOldWeek, LOldSel, LSlideDir);
   NotifyWeekChange;
   End;
If Assigned(FOnDateChange) Then
   FOnDateChange(FSelectedDate);
End;

Function TNeoWeekStrip.AccentColor(Const aColor : TAlphaColor) : TNeoWeekStrip;
Begin
Result       := Self;
FAccentColor := aColor;
InvalidateControl;
End;

Function TNeoWeekStrip.SetDayMarkers(Const aDate : TDateTime; Const aColors : TArray<TAlphaColor>) : TNeoWeekStrip;
Begin
Result := Self;
FMarkers.AddOrSetValue(Trunc(aDate), Copy(aColors));
InvalidateControl;
End;

Function TNeoWeekStrip.ClearDayMarkers : TNeoWeekStrip;
Begin
Result := Self;
FMarkers.Clear;
InvalidateControl;
End;

Function TNeoWeekStrip.OnDateChange(Const aProc : TProc<TDateTime>) : TNeoWeekStrip;
Begin
Result        := Self;
FOnDateChange := aProc;
End;

Function TNeoWeekStrip.OnWeekChange(Const aProc : TProc<TDateTime, TDateTime>) : TNeoWeekStrip;
Begin
Result        := Self;
FOnWeekChange := aProc;
End;

Procedure TNeoWeekStrip.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
Inherited MouseDown(aButton, aShift, aX, aY);
FDownIndex := HitIndexAt(aX, aY);
InvalidateControl;
End;

Procedure TNeoWeekStrip.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
Var
   LIdx : Integer;
Begin
Inherited MouseMove(aShift, aX, aY);
LIdx := HitIndexAt(aX, aY);
If LIdx <> FHoverIndex Then
   Begin
   FHoverIndex := LIdx;
   InvalidateControl;
   End;
End;

Procedure TNeoWeekStrip.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Var
   LIdx : Integer;
Begin
Inherited MouseUp(aButton, aShift, aX, aY);
LIdx := HitIndexAt(aX, aY);
If (LIdx >= 0) And (LIdx = FDownIndex) Then
   Begin
   FSelectedDate := DateOf(FWeekStart + LIdx);
   AnimateIndicatorTo(LIdx, True);
   If Assigned(FOnDateChange) Then
      FOnDateChange(FSelectedDate);
   End;
FDownIndex := -1;
InvalidateControl;
End;

Procedure TNeoWeekStrip.MouseLeave(Const aX, aY : Single);
Begin
Inherited MouseLeave(aX, aY);
If (FHoverIndex <> -1) Or (FDownIndex <> -1) Then
   Begin
   FHoverIndex := -1;
   FDownIndex  := -1;
   InvalidateControl;
   End;
End;

Procedure TNeoWeekStrip.PaintWeekPage(Const aCanvas : ISkCanvas; Const aWeekStart, aSelDate : TDateTime;
   Const aIndicatorPos : Single; Const aAllowHoverDown : Boolean);
Var
   I         : Integer;
   LCell     : TRectF;
   LDate     : TDateTime;
   LToday    : Integer;
   LSel      : Integer;
   LIsSel    : Boolean;
   LIsToday  : Boolean;
   LDowTxt   : String;
   LDayTxt   : String;
   LTw       : Single;
   LDots     : TArray<TAlphaColor>;
   LDotCount : Integer;
   LDotStart : Single;
   J         : Integer;
   LUseFont  : ISkFont;
   LFrame    : TRectF;
   LIsNeu    : Boolean;
Begin
LIsNeu := (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism);
LToday := Trunc(Date);
LSel   := Trunc(aSelDate);

{ Indicador deslizante de fundo no modo Flat/Claymorphism (antes dos textos) }
If (Not LIsNeu) And (aIndicatorPos >= 0) Then
   Begin
   LFrame           := CellRectAtFloat(aIndicatorPos);
   FDrawPaint.Style := TSkPaintStyle.Fill;
   FDrawPaint.Color := FAccentColor;
   aCanvas.DrawRoundRect(LFrame, 12, 12, FDrawPaint);
   End;

For I := 0 To 6 Do
   Begin
   LDate    := DateOf(aWeekStart + I);
   LCell    := CellRectAt(I);
   LIsSel   := Trunc(LDate) = LSel;
   LIsToday := Trunc(LDate) = LToday;

   If Not LIsSel Then
      Begin
      If Not LIsNeu Then
         Begin
         If aAllowHoverDown And (I = FDownIndex) Then
            Begin
            FDrawPaint.Style := TSkPaintStyle.Fill;
            FDrawPaint.Color := $1F1E3A5F;
            aCanvas.DrawRoundRect(LCell, 12, 12, FDrawPaint);
            End
         Else If aAllowHoverDown And (I = FHoverIndex) Then
            Begin
            FDrawPaint.Style := TSkPaintStyle.Fill;
            FDrawPaint.Color := $FFF1F5F9;
            aCanvas.DrawRoundRect(LCell, 12, 12, FDrawPaint);
            End
         Else If LIsToday Then
            Begin
            FDrawPaint.Style := TSkPaintStyle.Fill;
            FDrawPaint.Color := $FFEFF6FF;
            aCanvas.DrawRoundRect(LCell, 12, 12, FDrawPaint);
            End;

         If LIsToday Then
            Begin
            FDrawPaint.Style       := TSkPaintStyle.Stroke;
            FDrawPaint.StrokeWidth := 1.2;
            FDrawPaint.Color       := FAccentColor;
            aCanvas.DrawRoundRect(LCell, 12, 12, FDrawPaint);
            End;
         End
      Else If LIsToday Then
         Begin
         LFrame := LCell;
         LFrame.Inflate(-3.0, -4.0);
         TNeoNeu.DrawRaisedOutline(aCanvas, LFrame, 10.0, 1.4, TNeoNeuDepth.ndSubtle);
         End;
      End;

   { Dia da semana }
   LDowTxt := NeoLang.T('dow.' + IntToStr(DayOfWeek(LDate)));
   If LDowTxt = 'dow.' + IntToStr(DayOfWeek(LDate)) Then
      LDowTxt := DOW_PT[DayOfWeek(LDate)];
   FDrawPaint.Style := TSkPaintStyle.Fill;
   If LIsNeu Then
      Begin
      If LIsSel Then
         FDrawPaint.Color := TNeoNeu.ActiveAccentColor
      Else
         FDrawPaint.Color := TNeoNeu.ActiveTokens.TextMuted;
      End
   Else
      Begin
      If LIsSel Then
         FDrawPaint.Color := $FFE2E8F0
      Else
         FDrawPaint.Color := $FF64748B;
      End;
   LTw := FFontDow.MeasureText(LDowTxt);
   aCanvas.DrawSimpleText(LDowTxt, LCell.Left + (LCell.Width - LTw) * 0.5, LCell.Top + 17, FFontDow, FDrawPaint);

   { Numero do dia }
   LDayTxt := IntToStr(DayOf(LDate));
   If LIsSel Then
      Begin
      If LIsNeu Then
         FDrawPaint.Color := TNeoNeu.ActiveAccentColor
      Else
         FDrawPaint.Color := TAlphaColors.White;
      LUseFont := FFontDayBold;
      End
   Else If LIsToday Then
      Begin
      If LIsNeu Then
         FDrawPaint.Color := TNeoNeu.ActiveAccentColor
      Else
         FDrawPaint.Color := FAccentColor;
      LUseFont := FFontDayBold;
      End
   Else
      Begin
      If LIsNeu Then
         FDrawPaint.Color := TNeoNeu.ActiveTokens.TextPrimary
      Else
         FDrawPaint.Color := $FF0F172A;
      LUseFont := FFontDay;
      End;
   LTw := LUseFont.MeasureText(LDayTxt);
   aCanvas.DrawSimpleText(LDayTxt, LCell.Left + (LCell.Width - LTw) * 0.5, LCell.Top + 39, LUseFont, FDrawPaint);

   { Marcadores (dots) }
   If FMarkers.TryGetValue(Trunc(LDate), LDots) And (Length(LDots) > 0) Then
      Begin
      LDotCount := Min(3, Length(LDots));
      LDotStart := LCell.Left + (LCell.Width - ((LDotCount - 1) * 7)) * 0.5;
      FDrawPaint.Style := TSkPaintStyle.Fill;
      For J := 0 To LDotCount - 1 Do
         Begin
         FDrawPaint.Color := LDots[J];
         aCanvas.DrawCircle(LDotStart + J * 7, LCell.Bottom - 9, 2.5, FDrawPaint);
         End;
      End;
   End;

{ Moldura deslizante em alto-relevo no modo Neumorphism (desliza sobre a régua) }
If LIsNeu And (aIndicatorPos >= 0) Then
   Begin
   LFrame := CellRectAtFloat(aIndicatorPos);
   LFrame.Inflate(-2.0, -3.0);
   TNeoNeu.DrawRaisedOutline(aCanvas, LFrame, 11.0, 2.8, TNeoNeuDepth.ndNormal, FAccentColor);
   End;
End;

Procedure TNeoWeekStrip.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LOldOffsetX : Single;
   LNewOffsetX : Single;
   LFrame      : TRectF;
   LIsNeu      : Boolean;
Begin
Inherited PaintForeground(aCanvas);
EnsureFonts;

If (FWeekSlideDir <> 0) And (FWeekSlideProgress < 0.999) Then
   Begin
   LIsNeu      := (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism);
   LOldOffsetX := -FWeekSlideDir * FWeekSlideProgress * PropWidth;
   LNewOffsetX :=  FWeekSlideDir * (1.0 - FWeekSlideProgress) * PropWidth;

   { No modo Flat/Claymorphism o marcador fica fixo atrás enquanto os dias deslizam por cima }
   If (Not LIsNeu) And (FIndicatorPos >= 0) Then
      Begin
      LFrame           := CellRectAtFloat(FIndicatorPos);
      FDrawPaint.Style := TSkPaintStyle.Fill;
      FDrawPaint.Color := FAccentColor;
      aCanvas.DrawRoundRect(LFrame, 12, 12, FDrawPaint);
      End;

   aCanvas.Save;
   Try
      aCanvas.ClipRect(RectF(0, 0, PropWidth, PropHeight), TSkClipOp.Intersect, True);

      { Semana anterior deslizando para fora (sem marcador próprio) }
      aCanvas.Save;
      Try
         aCanvas.Translate(LOldOffsetX, 0);
         PaintWeekPage(aCanvas, FPrevWeekStart, FPrevSelectedDate, -1, False);
      Finally
         aCanvas.Restore;
         End;

      { Nova semana entrando (sem marcador próprio) }
      aCanvas.Save;
      Try
         aCanvas.Translate(LNewOffsetX, 0);
         PaintWeekPage(aCanvas, FWeekStart, FSelectedDate, -1, False);
      Finally
         aCanvas.Restore;
         End;
   Finally
      aCanvas.Restore;
      End;

   { No modo Neumorphism a moldura da régua fica parada por cima enquanto os dias deslizam por baixo }
   If LIsNeu And (FIndicatorPos >= 0) Then
      Begin
      LFrame := CellRectAtFloat(FIndicatorPos);
      LFrame.Inflate(-2.0, -3.0);
      TNeoNeu.DrawRaisedOutline(aCanvas, LFrame, 11.0, 2.8, TNeoNeuDepth.ndNormal, FAccentColor);
      End;
   End
Else
   PaintWeekPage(aCanvas, FWeekStart, FSelectedDate, FIndicatorPos, True);
End;

End.
