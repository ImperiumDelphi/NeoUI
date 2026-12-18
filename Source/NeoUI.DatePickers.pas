unit NeoUI.DatePickers;

interface

uses
   System.SysUtils, System.Classes, System.Types, System.UITypes, System.DateUtils,
   System.Math, System.Skia, System.StrUtils, System.Generics.Collections,
   FMX.Types, FMX.Graphics, FMX.Controls, FMX.Layouts,
   NeoUI.WidgetBase,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CoreText,
   NeoUI.Text,
   NeoUI.Buttons,
   NeoUI.Layouts,
   NeoUI.Objects,
   NeoUI.Messages,
   NeoUI.Theme,
   NeoUI.DatePickerState,
   NeoUI.Core;

type
   TNeoDatePicker = class;
   TNeoDateRangePicker = class;

   { Componente Matriz de Desenho do M�s no Skia Canvas }
   TNeoDatePickerCalendarGrid = class(TNeoClickableWidget)
   private
      FOwnerPicker  : TNeoDatePicker;
      FOwnerRange   : TNeoDateRangePicker;
      FHoverIndex   : Integer; // -1 = None; 0..41 = Cell
      FDownIndex    : Integer; // -1 = None; 0..41 = Cell
      FColWidth     : Single;
      FRowHeight    : Single;
      FPaint        : ISkPaint;
      FFontNormal14 : ISkFont;
      FFontMedium14 : ISkFont;
      FFontNormal16 : ISkFont;
      FFontMedium16 : ISkFont;

      Function  GetGridCellBounds(const aIndex: Integer; out aPoint: TRectF): Boolean;
      Function  GetDateFromIndex(const aIndex: Integer; out aDate: TDateTime): Boolean;
      Function  GetIndexFromPoint(const aX, aY: Single): Integer;
      Procedure TryHitTestCell(const aX, aY: Single; var aStoredIndex: Integer);

   protected
      Function  GetViewMode: TNeoDatePickerViewMode;
      Procedure PaintForeground(const aCanvas: ISkCanvas); Override;
      Procedure MouseDown(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single); Override;
      Procedure MouseMove(const aShift: TShiftState; const aX, aY: Single); Override;
      Procedure MouseUp(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single); Override;
      Procedure MouseLeave(Const aX, aY  : Single); Override;
      Procedure ApplyThemeColors; Override;

   public
      Constructor Create(aOwnerPicker: TNeoDatePicker; aOwnerRange: TNeoDateRangePicker); Reintroduce;
      Destructor  Destroy; Override;
   end;

   { Header com M�s e Ano atuais + Setas de Navega��o }
   TNeoDatePickerHeader = class(TNeoWidget)
   private
      FOwnerPicker: TNeoDatePicker;
      FOwnerRange : TNeoDateRangePicker;
      fLblMonth   : TNeoText;
      fBtnPrev    : TNeoIconButton;
      fBtnNext    : TNeoIconButton;
      fBtnToggle  : TNeoIconButton; // Picker <-> Input Mode

      Procedure DoPrevMonthClick(Sender: TObject);
      Procedure DoNextMonthClick(Sender: TObject);
      Procedure DoToggleClick(Sender: TObject);
   public
      Constructor Create(aOwnerPicker: TNeoDatePicker; aOwnerRange: TNeoDateRangePicker); Reintroduce;
      Procedure UpdateState;
      Procedure ApplyThemeColors; Override;
   end;

   { Controlador Pai (View Principal M3) }
   TNeoDatePicker = class(TNeoWidget)
   private
      FState          : TNeoDatePickerState;
      FHeader         : TNeoDatePickerHeader;
      FCalendarGrid   : TNeoDatePickerCalendarGrid;
      FOwnsState      : Boolean;
      FDayMarkers     : TDictionary<Integer, TArray<TAlphaColor>>;
      FLastNotified   : Integer;
      FOnDateChange   : TProc<TDateTime>;

      Procedure RebuildCalendar;
      Procedure StateChanged(Sender: TObject);
      Procedure SetState(const aState: TNeoDatePickerState);
   protected
      Procedure Resize; Override;
      Procedure ApplyThemeColors; Override;
   public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function    Role           : TNeoRoleBuilder<TNeoDatePicker>; Overload;
      Function    SelectedDate   (Const aDate : TDateTime) : TNeoDatePicker;
      Function    DisplayedMonth (Const aDate : TDateTime) : TNeoDatePicker;
      Function    OnDateChange   (Const aProc : TProc<TDateTime>) : TNeoDatePicker;
      Function    SetDayMarkers  (Const aDate : TDateTime; Const aColors : TArray<TAlphaColor>) : TNeoDatePicker;
      Function    ClearDayMarkers : TNeoDatePicker;
      Function    GetDayMarkers  (Const aDate : TDateTime) : TArray<TAlphaColor>;

      Property State: TNeoDatePickerState Read FState Write SetState;
   end;

   { O Controlador Principal de Períodos M3 }
   TNeoDateRangePicker = class(TNeoWidget)
   private
      FState        : TNeoDateRangePickerState;
      FHeader       : TNeoDatePickerHeader;
      FCalendarGrid : TNeoDatePickerCalendarGrid;
      FOwnsState    : Boolean;

      Procedure RebuildCalendar;
      Procedure StateChanged(Sender: TObject);
      Procedure SetState(const aState: TNeoDateRangePickerState);
   protected
      Procedure Resize; Override;
      Procedure ApplyThemeColors; Override;
   public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function    Role : TNeoRoleBuilder<TNeoDateRangePicker>; Overload;

      Property State: TNeoDateRangePickerState Read FState Write SetState;
   end;

   { Dialog Overlay M3 para abrigar um Pickers }
   TNeoDatePickerDialog = class(TNeoWidget)
   private
      FContainer   : TNeoRectangle;
      FContent     : TNeoWidget;
      Procedure SetContent(const aValue: TNeoWidget);
   protected
      Procedure ApplyThemeColors; Override;
   public
      Constructor Create; Override;
      Function    Role : TNeoRoleBuilder<TNeoDatePickerDialog>; Overload;
      Function  WithContent(const aWidget: TNeoWidget): TNeoDatePickerDialog;
      Property Content : TNeoWidget    Read FContent Write SetContent;
   end;

implementation

Uses
   NeoUI.Widget,
   NeoUI.CoreIcon,
   NeoUI.I18n,
   NeoUI.Style.Neumorphism;

Type
   TNeoShapeAccess = Class(TNeoCoreShape);

Procedure WriteThemeFill(aShape : TNeoCoreShape; aColor : TAlphaColor);
Begin
If TNeoShapeAccess(aShape).FLockFill Then Exit;
TNeoShapeAccess(aShape).FUseThemeBackground := False;
TNeoShapeAccess(aShape).FBgColor            := aColor;
TNeoShapeAccess(aShape).FBgGradient         := Nil;
TNeoShapeAccess(aShape).FBgShader           := Nil;
TNeoShapeAccess(aShape).FBgShaderDirty      := False;
TNeoShapeAccess(aShape).FBuffer             := Nil;
TNeoShapeAccess(aShape).MarkDirty;
End;

Function PickerEditState(aCtrl : TNeoCoreControl) : TNeoEditVisualState;
Var
   LHost  : TNeoShapeAccess;
   LEdits : TNeoEditsCatalog;
Begin
LHost  := TNeoShapeAccess(aCtrl);
LEdits := NeoTheme.ActiveRole(LHost.FRole).Edits;
If Not LHost.PropEnabled Then
   Result := LEdits.Disabled
Else
   Result := LEdits.Unfocused;
End;

Procedure ApplyEditChrome(aCtrl : TNeoCoreControl);
Var
   LHost  : TNeoShapeAccess;
   LEdits : TNeoEditsCatalog;
   LState : TNeoEditVisualState;
Begin
LHost := TNeoShapeAccess(aCtrl);
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   LHost.FLockFill := False;
   WriteThemeFill(LHost, TNeoNeu.ActiveTokens.Surface);
   LHost.FBdStyle  := TBrushKind.None;
   LHost.FBdWidth  := 0;
   LHost.FBuffer   := Nil;
   LHost.MarkDirty;
   Exit;
   End;

LEdits := NeoTheme.ActiveRole(LHost.FRole).Edits;
LState := PickerEditState(aCtrl);

If (Not LHost.FLockFill) And (LState.Background.Color <> TAlphaColors.Null) Then
   WriteThemeFill(LHost, LState.Background.Color);

If (Not LHost.FLockBorderColor) And (LState.Background.BorderColor <> TAlphaColors.Null) Then
   LHost.FBdColor := LState.Background.BorderColor;

If Not LHost.FLockBorderWidth Then
   Begin
   If LState.Background.Thickness > 0 Then
      LHost.FBdWidth := LState.Background.Thickness
   Else If LHost.FBdColor <> TAlphaColors.Null Then
      LHost.FBdWidth := 1;

   If (LHost.FBdWidth > 0) And (LHost.FBdColor <> TAlphaColors.Null) Then
      LHost.FBdStyle := TBrushKind.Solid
   Else
      LHost.FBdStyle := TBrushKind.None;
   End;

If (Not LHost.FLockRadius) And (LEdits.Radius > 0) Then
   LHost.Radius(LEdits.Radius);

LHost.FBuffer := Nil;
LHost.MarkDirty;
End;

Procedure ApplyEditIcon(aBtn : TNeoIconButton; Const aIcon : TNeoIconSpec);
Var
   LIcon : TNeoIconDefBuilder<TNeoIconButton>;
Begin
If aBtn = Nil Then Exit;
LIcon := aBtn.Icon.StrokeColor(aIcon.Stroke).Thickness(aIcon.Thickness);
If aIcon.Fill <> TAlphaColors.Null Then
   LIcon := LIcon.Color(aIcon.Fill);
If (aIcon.Size > 0) And (aIcon.Size <= 1) Then
   LIcon := LIcon.Size(aIcon.Size);
LIcon.Done;
aBtn.ApplyTheme;
End;


{ TNeoDatePickerCalendarGrid }

Constructor TNeoDatePickerCalendarGrid.Create(aOwnerPicker: TNeoDatePicker; aOwnerRange: TNeoDateRangePicker);
Begin
Inherited Create;
PropUseTheme  := False;
Background.Color(TAlphaColors.Null).Elevation(0).Done;
Shadow.Clear.Done;
FOwnerPicker  := aOwnerPicker;
FOwnerRange   := aOwnerRange;
FHoverIndex   := -1;
FDownIndex    :=-1;
PropHitTest   := True;
PropClipChildren := False;
FPaint        := TSkPaint.Create;

FFontNormal14 := TSkFont.Create(TSkTypeface.MakeFromName('Inter', TSkFontStyle.Normal), 14, 1);
FFontMedium14 := TSkFont.Create(TSkTypeface.MakeFromName('Inter', TSkFontStyle.Create(TSkFontWeight.Medium, TSkFontWidth.Normal, TSkFontSlant.Upright)), 14, 1);
FFontNormal16 := TSkFont.Create(TSkTypeface.MakeFromName('Inter', TSkFontStyle.Normal), 16, 1);
FFontMedium16 := TSkFont.Create(TSkTypeface.MakeFromName('Inter', TSkFontStyle.Create(TSkFontWeight.Medium, TSkFontWidth.Normal, TSkFontSlant.Upright)), 16, 1);

Name('TNeoDatePickerCalendarGrid');
End;

Destructor TNeoDatePickerCalendarGrid.Destroy;
Begin
Inherited Destroy;
End;

Function TNeoDatePickerCalendarGrid.GetViewMode: TNeoDatePickerViewMode;
Begin
If Assigned(FOwnerPicker) And Assigned(FOwnerPicker.State) Then
   Result := FOwnerPicker.State.ViewMode
Else If Assigned(FOwnerRange) And Assigned(FOwnerRange.State) Then
   Result := FOwnerRange.State.ViewMode
Else
   Result := vmDays;
End;

Function TNeoDatePickerCalendarGrid.GetIndexFromPoint(const aX, aY: Single): Integer;
Var
   LCol, LRow : Integer;
Begin
If (FColWidth <= 0) Or (FRowHeight <= 0) Then Exit(-1);
LCol := Trunc(aX / FColWidth);
LRow := Trunc(aY / FRowHeight);

If GetViewMode = vmMonths Then
   Begin
   If (LRow < 0) Or (LRow > 3) Or (LCol < 0) Or (LCol > 2) Then Exit(-1);
   Result := (LRow * 3) + LCol;
   End
Else
   Begin
   If (LRow < 1) Or (LRow > 6) Or (LCol < 0) Or (LCol > 6) Then Exit(-1);
   Result := ((LRow - 1) * 7) + LCol;
   End;
End;

Function TNeoDatePickerCalendarGrid.GetGridCellBounds(const aIndex: Integer; out aPoint: TRectF): Boolean;
Var
   LCol, LRow : Integer;
Begin
If GetViewMode = vmMonths Then
   Begin
   If (aIndex < 0) Or (aIndex > 11) Then Exit(False);
   LCol := aIndex Mod 3;
   LRow := aIndex Div 3;
   aPoint := RectF(LCol * FColWidth, LRow * FRowHeight, (LCol + 1) * FColWidth, (LRow + 1) * FRowHeight);
   Result := True;
   End
Else
   Begin
   If (aIndex < 0) Or (aIndex > 41) Then Exit(False);
   LCol := aIndex Mod 7;
   LRow := (aIndex Div 7) + 1; // +1 porque a linha 0 � o Header dos dias da semana
   aPoint := RectF(LCol * FColWidth, LRow * FRowHeight, (LCol + 1) * FColWidth, (LRow + 1) * FRowHeight);
   Result := True;
   End;
End;

Function TNeoDatePickerCalendarGrid.GetDateFromIndex(const aIndex: Integer; out aDate: TDateTime): Boolean;
Var
   LFirstDay: TDateTime;
   LDaysInMonth, LStartOffset, LDay: Integer;
Begin
Result := False;
If Assigned(FOwnerPicker) And Assigned(FOwnerPicker.State) Then
   LFirstDay := FOwnerPicker.State.DisplayedMonth
Else If Assigned(FOwnerRange) And Assigned(FOwnerRange.State) Then
   LFirstDay := FOwnerRange.State.DisplayedMonth
Else
   Exit;

If GetViewMode = vmMonths Then
   Begin
   If (aIndex < 0) Or (aIndex > 11) Then Exit(False);
   aDate := EncodeDate(YearOf(LFirstDay), aIndex + 1, 1);
   Result := True;
   End
Else
   Begin
   LDaysInMonth := DaysInAMonth(YearOf(LFirstDay), MonthOf(LFirstDay));
   LStartOffset := DayOfWeek(LFirstDay) - 1; 

   If (aIndex < LStartOffset) Or (aIndex >= LStartOffset + LDaysInMonth) Then Exit;

   LDay  := (aIndex - LStartOffset) + 1;
   aDate := EncodeDate(YearOf(LFirstDay), MonthOf(LFirstDay), LDay);
   Result := True;
   End;
End;

Procedure TNeoDatePickerCalendarGrid.TryHitTestCell(const aX, aY: Single; var aStoredIndex: Integer);
Var
   LIndex : Integer;
   LDate  : TDateTime;
   LOldIndex : Integer;
Begin
LIndex    := GetIndexFromPoint(aX, aY);
LOldIndex := aStoredIndex;

If LIndex <> LOldIndex Then
   Begin
   If GetDateFromIndex(LIndex, LDate) Then
      aStoredIndex := LIndex
   Else
      aStoredIndex := -1;

   If LOldIndex <> aStoredIndex Then Invalidate(Self);
   End;
End;

Procedure TNeoDatePickerCalendarGrid.MouseDown(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
Begin
TryHitTestCell(aX, aY, FDownIndex);
End;

Procedure TNeoDatePickerCalendarGrid.MouseMove(const aShift: TShiftState; const aX, aY: Single);
Begin
TryHitTestCell(aX, aY, FHoverIndex);
End;

Procedure TNeoDatePickerCalendarGrid.MouseLeave(Const aX, aY  : Single);
Begin
If (FHoverIndex <> -1) Or (FDownIndex <> -1) Then
   Begin
   FHoverIndex := -1;
   FDownIndex  := -1;
   Invalidate(Self);
   End;
End;

Procedure TNeoDatePickerCalendarGrid.MouseUp(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
Var
   LTargetIndex : Integer;
   LDate        : TDateTime;
Begin
TryHitTestCell(aX, aY, LTargetIndex);
If (LTargetIndex <> -1) And (LTargetIndex = FDownIndex) Then
   Begin
   If GetDateFromIndex(LTargetIndex, LDate) Then
      Begin
      If GetViewMode = vmMonths Then
         Begin
         If Assigned(FOwnerPicker) Then
            Begin
            FOwnerPicker.State.DisplayedMonth := EncodeDate(YearOf(FOwnerPicker.State.DisplayedMonth), MonthOf(LDate), 1);
            FOwnerPicker.State.ViewMode := vmDays;
            End
         Else If Assigned(FOwnerRange) Then
            Begin
            FOwnerRange.State.DisplayedMonth := EncodeDate(YearOf(FOwnerRange.State.DisplayedMonth), MonthOf(LDate), 1);
            FOwnerRange.State.ViewMode := vmDays;
            End;
         End
      Else
         Begin
         If Assigned(FOwnerPicker) And Assigned(FOwnerPicker.State) Then
            Begin
            If FOwnerPicker.State.IsDateSelectable(LDate) Then FOwnerPicker.State.SelectedDate := LDate;
            End
         Else If Assigned(FOwnerRange) And Assigned(FOwnerRange.State) Then
            Begin
            // Para RangePicker definimos l�gica inicial provis�ria...
            If FOwnerRange.State.IsDateSelectable(LDate) Then
               FOwnerRange.State.SelectedStartDate := LDate;
            End;
         End;
      End;
   End;
FDownIndex := -1;
Invalidate(Self);
End;

Procedure TNeoDatePickerCalendarGrid.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
Invalidate(Self);
End;

Procedure TNeoDatePickerCalendarGrid.PaintForeground(const aCanvas: ISkCanvas);
Var
   LFirstDay: TDateTime;
   LDaysInMonth, LStartOffset: Integer;
   i, LCol, LRow: Integer;
   LCellRect: TRectF;
   LDateSelected, LDateCurrent, LToday: TDateTime;
   IsToday, IsSelected, IsSelectable: Boolean;
   IsHovered, IsDown: Boolean;
   LBaseColor, LPrimaryColor, LOnPrimaryColor: TAlphaColor;
   LState : TNeoEditVisualState;
   LText : string;
   LTextWidth: Single;
   LUseFont: ISkFont;
   LIsNeu : Boolean;
   LTok : TNeoNeuTokens;
   LNeuAccent : TAlphaColor;
   LSundayColor : TAlphaColor;
   LPillRect : TRectF;
   LPillRadius : Single;
   LTileSize : Single;
   LTileRect : TRectF;
   LDiscSize : Single;
   LDiscRect : TRectF;
   LDiscRadius : Single;
Begin
If Assigned(FOwnerPicker) And Assigned(FOwnerPicker.State) Then
   Begin
   LFirstDay     := FOwnerPicker.State.DisplayedMonth;
   LDateSelected := FOwnerPicker.State.SelectedDate;
   End
Else If Assigned(FOwnerRange) And Assigned(FOwnerRange.State) Then
   Begin
   LFirstDay     := FOwnerRange.State.DisplayedMonth;
   LDateSelected := FOwnerRange.State.SelectedStartDate; // Provisorio
   End
Else
   Exit;

LIsNeu := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
If LIsNeu Then
   Begin
   LTok       := TNeoNeu.ActiveTokens;
   LNeuAccent := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
   If LNeuAccent = TAlphaColors.Null Then
      LNeuAccent := LTok.TextPrimary;
   If LTok.IsDark Then
      LSundayColor := $FFF87171
   Else
      LSundayColor := $FFE03E3E;
   End
Else
   Begin
   LNeuAccent   := TAlphaColors.Null;
   LSundayColor := TAlphaColors.Null;
   End;

If GetViewMode = vmMonths Then
   Begin
   FColWidth  := PropWidth / 3;
   FRowHeight := PropHeight / 4;
   End
Else
   Begin
   FColWidth  := PropWidth / 7;
   FRowHeight := PropHeight / 7; // 1 linha para Header + 6 para dias
   End;

LDaysInMonth := DaysInAMonth(YearOf(LFirstDay), MonthOf(LFirstDay));
LStartOffset := DayOfWeek(LFirstDay) - 1; 
LToday       := Date; // Retorna data do sistema sem hora

If FOwnerPicker <> Nil Then
   LState := PickerEditState(FOwnerPicker)
Else If FOwnerRange <> Nil Then
   LState := PickerEditState(FOwnerRange)
Else
   LState := PickerEditState(Self);
LPrimaryColor   := LState.Background.BorderColor;
If LPrimaryColor = TAlphaColors.Null Then
   LPrimaryColor := LState.TextColor;
LOnPrimaryColor := LState.TextColor;
LBaseColor      := LState.TextColor;

FPaint.AntiAlias := True;

If GetViewMode = vmMonths Then
   Begin
   For i := 0 To 11 Do
      Begin
      If Not GetGridCellBounds(i, LCellRect) Then Continue;

      LDateCurrent := EncodeDate(YearOf(LFirstDay), i + 1, 1);
      IsSelected   := (MonthOf(LDateSelected) = MonthOf(LDateCurrent)) And (YearOf(LDateSelected) = YearOf(LDateCurrent));
      IsToday      := (MonthOf(LToday) = MonthOf(LDateCurrent)) And (YearOf(LToday) = YearOf(LDateCurrent));

      IsHovered := FHoverIndex = i;
      IsDown    := FDownIndex  = i;

      LText := Copy(NeoLang.FormatSettings.ShortMonthNames[i + 1], 1, 3);
      LUseFont := FFontNormal16;

      If LIsNeu Then
         Begin
         LPillRect   := RectF(LCellRect.Left + 8, LCellRect.Top + 12, LCellRect.Right - 8, LCellRect.Bottom - 12);
         LPillRadius := LPillRect.Height * 0.5;
         If IsSelected Then
            Begin
            TNeoNeu.DrawInsetRect(aCanvas, LPillRect, LPillRadius, TNeoNeuDepth.ndNormal, LTok.Surface, 1.0);
            FPaint.Color := LNeuAccent;
            LUseFont     := FFontMedium16;
            End
         Else
            Begin
            If IsDown Then
               TNeoNeu.DrawInsetRect(aCanvas, LPillRect, LPillRadius, TNeoNeuDepth.ndSubtle, LTok.Surface, 1.0)
            Else If IsHovered Or IsToday Then
               TNeoNeu.DrawRaisedRect(aCanvas, LPillRect, LPillRadius, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsFlat);

            If IsToday Then
               Begin
               FPaint.Color := LNeuAccent;
               LUseFont     := FFontMedium16;
               End
            Else
               Begin
               FPaint.Color := LTok.TextPrimary;
               LUseFont     := FFontNormal16;
               End;
            End;
         End
      Else If IsSelected Then
         Begin
         FPaint.Color := LPrimaryColor;
         FPaint.Style := TSkPaintStyle.Fill;
         // P�lula redonda com formato horizontal (Capsule) ou Circulo
         aCanvas.DrawRoundRect(RectF(LCellRect.Left + 8, LCellRect.Top + 12, LCellRect.Right - 8, LCellRect.Bottom - 12), 20, 20, FPaint);
         FPaint.Color := LOnPrimaryColor;
         LUseFont := FFontMedium16;
         End
      Else
         Begin
         If IsDown Then
            Begin
            FPaint.Color := TNeoColors.WithAlpha(LPrimaryColor, 0.24);
            FPaint.Style := TSkPaintStyle.Fill;
            aCanvas.DrawRoundRect(RectF(LCellRect.Left + 8, LCellRect.Top + 12, LCellRect.Right - 8, LCellRect.Bottom - 12), 20, 20, FPaint);
            End
         Else If IsHovered Then
            Begin
            FPaint.Color := TNeoColors.WithAlpha(LPrimaryColor, 0.12);
            FPaint.Style := TSkPaintStyle.Fill;
            aCanvas.DrawRoundRect(RectF(LCellRect.Left + 8, LCellRect.Top + 12, LCellRect.Right - 8, LCellRect.Bottom - 12), 20, 20, FPaint);
            End;

         If IsToday Then
            Begin
            FPaint.Color := LPrimaryColor;
            FPaint.Style := TSkPaintStyle.Stroke;
            FPaint.StrokeWidth := 1;
            aCanvas.DrawRoundRect(RectF(LCellRect.Left + 8, LCellRect.Top + 12, LCellRect.Right - 8, LCellRect.Bottom - 12), 20, 20, FPaint);
            FPaint.Color := LPrimaryColor;
            LUseFont := FFontMedium16;
            End
         Else
            Begin
            FPaint.Color := LBaseColor;
            LUseFont := FFontNormal16;
            End;
         End;

      LTextWidth := LUseFont.MeasureText(LText);
      FPaint.Style := TSkPaintStyle.Fill;
      aCanvas.DrawSimpleText(LText, LCellRect.Left + ((LCellRect.Width - LTextWidth) / 2), LCellRect.Top + ((LCellRect.Height + LUseFont.Size) / 2) - 3, LUseFont, FPaint);
      End;
   End
Else
   Begin
   // 1. HEADER - Dias da semana
   For i := 1 To 7 Do
      Begin
      LCol := i - 1;
      LRow := 0;
      LCellRect := RectF(LCol * FColWidth, LRow * FRowHeight, (LCol + 1) * FColWidth, (LRow + 1) * FRowHeight);
      LUseFont := FFontMedium14;
      If LIsNeu Then
         Begin
         LText     := AnsiUpperCase(Copy(NeoLang.FormatSettings.ShortDayNames[i], 1, 1));
         LTileSize := Min(32.0, Min(FColWidth - 10.0, FRowHeight - 8.0));
         LTileRect := RectF(
            LCellRect.CenterPoint.X - LTileSize * 0.5,
            LCellRect.CenterPoint.Y - LTileSize * 0.5,
            LCellRect.CenterPoint.X + LTileSize * 0.5,
            LCellRect.CenterPoint.Y + LTileSize * 0.5);
         TNeoNeu.DrawRaisedRect(aCanvas, LTileRect, 7.0, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsFlat);
         If i = 1 Then
            FPaint.Color := LSundayColor
         Else
            FPaint.Color := LTok.TextPrimary;
         End
      Else
         Begin
         LText := Copy(NeoLang.FormatSettings.ShortDayNames[i], 1, 1);
         FPaint.Color := LBaseColor;
         End;

      LTextWidth := LUseFont.MeasureText(LText);
      FPaint.Style := TSkPaintStyle.Fill;
      aCanvas.DrawSimpleText(LText, LCellRect.Left + ((LCellRect.Width - LTextWidth) / 2), LCellRect.Top + ((LCellRect.Height + LUseFont.Size) / 2) - 3, LUseFont, FPaint);
      End;

   // 2. CORPO - Dias do M�s

   For i := 1 To LDaysInMonth Do
      Begin
      LDateCurrent := EncodeDate(YearOf(LFirstDay), MonthOf(LFirstDay), i);

      If Not GetGridCellBounds((i - 1) + LStartOffset, LCellRect) Then Continue;

      IsSelected   := Double(LDateSelected) = Double(LDateCurrent);
      IsToday      := Double(LDateCurrent)  = Double(LToday);
      IsSelectable := True;

      If Assigned(FOwnerPicker) And Assigned(FOwnerPicker.State) Then
         IsSelectable := FOwnerPicker.State.IsDateSelectable(LDateCurrent)
      Else If Assigned(FOwnerRange) And Assigned(FOwnerRange.State) Then
         IsSelectable := FOwnerRange.State.IsDateSelectable(LDateCurrent);

      IsHovered := FHoverIndex = ((i - 1) + LStartOffset);
      IsDown    := FDownIndex  = ((i - 1) + LStartOffset);

      LText := IntToStr(i);
      LUseFont := FFontNormal14;
      Var LDayRect := RectF(LCellRect.Left + 4, LCellRect.Top + 2, LCellRect.Right - 4, LCellRect.Bottom - 2);
      Var LDots : TArray<TAlphaColor> := Nil;
      If Assigned(FOwnerPicker) Then
         LDots := FOwnerPicker.GetDayMarkers(LDateCurrent);

      If LIsNeu Then
         Begin
         LCol        := ((i - 1) + LStartOffset) Mod 7;
         LDiscSize   := Min(LCellRect.Width - 6.0, LCellRect.Height - 4.0);
         LDiscRect   := RectF(
            LCellRect.CenterPoint.X - LDiscSize * 0.5,
            LCellRect.CenterPoint.Y - LDiscSize * 0.5,
            LCellRect.CenterPoint.X + LDiscSize * 0.5,
            LCellRect.CenterPoint.Y + LDiscSize * 0.5);
         LDiscRadius := LDiscSize * 0.5;

         If Not IsSelectable Then
            Begin
            FPaint.Color := TNeoColors.WithAlpha(LTok.TextPrimary, 0.35);
            LUseFont     := FFontNormal14;
            End
         Else If IsSelected Then
            Begin
            TNeoNeu.DrawRaisedRect(aCanvas, LDiscRect, LDiscRadius, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsConvex);
            If LCol = 0 Then
               FPaint.Color := LSundayColor
            Else
               FPaint.Color := LNeuAccent;
            LUseFont := FFontMedium14;
            End
         Else
            Begin
            If IsDown Or IsToday Then
               TNeoNeu.DrawInsetRect(aCanvas, LDiscRect, LDiscRadius, TNeoNeuDepth.ndSubtle, LTok.Surface, 1.0)
            Else If IsHovered Then
               TNeoNeu.DrawRaisedRect(aCanvas, LDiscRect, LDiscRadius, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsFlat);

            If IsToday Then
               Begin
               If LCol = 0 Then
                  FPaint.Color := LSundayColor
               Else
                  FPaint.Color := LNeuAccent;
               LUseFont := FFontMedium14;
               End
            Else
               Begin
               If LCol = 0 Then
                  FPaint.Color := LSundayColor
               Else
                  FPaint.Color := LTok.TextPrimary;
               LUseFont := FFontNormal14;
               End;
            End;
         End
      Else If Not IsSelectable Then
         Begin
         FPaint.Color := TNeoColors.WithAlpha(LBaseColor, 0.38);
         LUseFont := FFontNormal14;
         End
      Else If IsSelected Then
         Begin
         FPaint.Color := LPrimaryColor;
         FPaint.Style := TSkPaintStyle.Fill;
         aCanvas.DrawRoundRect(LDayRect, 10, 10, FPaint);

         FPaint.Color := LOnPrimaryColor;
         LUseFont := FFontMedium14;
         End
      Else
         Begin
         If IsDown Then
            Begin
            FPaint.Color := TNeoColors.WithAlpha(LPrimaryColor, 0.24);
            FPaint.Style := TSkPaintStyle.Fill;
            aCanvas.DrawRoundRect(LDayRect, 10, 10, FPaint);
            End
         Else If IsHovered Then
            Begin
            FPaint.Color := TNeoColors.WithAlpha(LPrimaryColor, 0.12);
            FPaint.Style := TSkPaintStyle.Fill;
            aCanvas.DrawRoundRect(LDayRect, 10, 10, FPaint);
            End;

         If IsToday Then
            Begin
            FPaint.Color := LPrimaryColor;
            FPaint.Style := TSkPaintStyle.Stroke;
            FPaint.StrokeWidth := 1.5;
            aCanvas.DrawRoundRect(LDayRect, 10, 10, FPaint);

            FPaint.Color := LPrimaryColor;
            LUseFont := FFontMedium14;
            End
         Else
            Begin
            FPaint.Color := LBaseColor;
            LUseFont := FFontNormal14;
            End;
         End;

      LTextWidth := LUseFont.MeasureText(LText);
      FPaint.Style := TSkPaintStyle.Fill;
      Var LTextOffsetY : Single := 3;
      If Length(LDots) > 0 Then
         LTextOffsetY := 5.5;
      aCanvas.DrawSimpleText(LText, LCellRect.Left + ((LCellRect.Width - LTextWidth) / 2), LCellRect.Top + ((LCellRect.Height + LUseFont.Size) / 2) - LTextOffsetY, LUseFont, FPaint);

      If Length(LDots) > 0 Then
         Begin
         Var LDotCount := Min(3, Length(LDots));
         Var LDotStart := LCellRect.Left + (LCellRect.Width - ((LDotCount - 1) * 6)) * 0.5;
         FPaint.Style := TSkPaintStyle.Fill;
         For Var J := 0 To LDotCount - 1 Do
            Begin
            FPaint.Color := LDots[J];
            aCanvas.DrawCircle(LDotStart + J * 6, LDayRect.Bottom - 6, 2.2, FPaint);
            End;
         End;
      End;
   End;
End;

{ TNeoDatePickerHeader }

Constructor TNeoDatePickerHeader.Create(aOwnerPicker: TNeoDatePicker; aOwnerRange: TNeoDateRangePicker);
Begin
Inherited Create;
PropUseTheme := False;
Background.Color(TAlphaColors.Null).Elevation(0).Done;
Shadow.Clear.Done;

Name('TNeoDatePickerHeader');


FOwnerPicker := aOwnerPicker;
FOwnerRange  := aOwnerRange;
PropHeight   := 56;
Align.Top;

fLblMonth := TNeoText.Create;
fLblMonth.Align.Client;
fLblMonth.PropMargins.Left := 16;
fLblMonth.PropHitTest := False;
fLblMonth.Text.Font.Size(14).Weight.Medium.Done.Align.HorizontalLeading.Done;
flblMonth.Name('flblMonth');


fBtnToggle := TNeoIconButton.Create;
FBtnToggle
   .Icon.Name('Edit').Done
   .Background.Color(TAlphaColors.Null).Radius(8).Done
   .Align.Right
   .Width(48)
   .Margins(4, 12, 4, 12)
   .HitTest(True)
   .Name('fbtntogle');

fBtnNext := TNeoIconButton.Create;
fBtnNext.Align.Right;
fBtnNext.PropWidth := 48;
fBtnNext.Margins(4, 12, 4, 12);
fBtnNext.Background.Color(TAlphaColors.Null).Radius(8).Done;
fBtnNext.PropHitTest := True;
fBtnNext.name('fBtnNext');
fBtnNext.Icon.Name('Next').Done;

fBtnPrev := TNeoIconButton.Create;
fBtnPrev.Align.Right;
fBtnPrev.PropWidth := 48;
fBtnPrev.Margins(4, 12, 4, 12);
fBtnPrev.Background.Color(TAlphaColors.Null).Radius(8).Done;
fBtnPrev.PropHitTest := True;
fBtnPrev.Name('fBtnPrev');
fBtnPrev.Icon.Name('Prev').Done;

fBtnToggle.PropOnClick := DoToggleClick;
fBtnNext  .PropOnClick := DoNextMonthClick;
fBtnPrev  .PropOnClick := DoPrevMonthClick;

// Ordem dos filhos: Bot�es s�o Right-alinhados, ent�o devem entrar na ordem certa
Child(fBtnToggle);
Child(fBtnNext);
Child(fBtnPrev);
Child(fLblMonth);   // Client entra por �ltimo para preencher o restante
ApplyThemeColors;
End;

Procedure TNeoDatePickerHeader.DoPrevMonthClick(Sender: TObject);
Var
   LStep : Integer;
Begin

Log.d('DoprevClick');

LStep := -1;
If Assigned(FOwnerPicker) And Assigned(FOwnerPicker.State) Then
   Begin
   If FOwnerPicker.State.ViewMode = vmMonths Then LStep := -12;
   FOwnerPicker.State.NavigateToMonth(IncMonth(FOwnerPicker.State.DisplayedMonth, LStep));
   End
Else If Assigned(FOwnerRange) And Assigned(FOwnerRange.State) Then
   Begin
   If FOwnerRange.State.ViewMode = vmMonths Then LStep := -12;
   FOwnerRange.State.NavigateToMonth(IncMonth(FOwnerRange.State.DisplayedMonth, LStep));
   End;
End;

Procedure TNeoDatePickerHeader.DoNextMonthClick(Sender: TObject);
Var
   LStep : Integer;
Begin

Log.d('DoneextClick');

LStep := 1;
If Assigned(FOwnerPicker) And Assigned(FOwnerPicker.State) Then
   Begin
   If FOwnerPicker.State.ViewMode = vmMonths Then LStep := 12;
   FOwnerPicker.State.NavigateToMonth(IncMonth(FOwnerPicker.State.DisplayedMonth, LStep));
   End
Else If Assigned(FOwnerRange) And Assigned(FOwnerRange.State) Then
   Begin
   If FOwnerRange.State.ViewMode = vmMonths Then LStep := 12;
   FOwnerRange.State.NavigateToMonth(IncMonth(FOwnerRange.State.DisplayedMonth, LStep));
   End;
End;

Procedure TNeoDatePickerHeader.DoToggleClick(Sender: TObject);
Begin

Log.d('DoToggleClick');

If Assigned(FOwnerPicker) And Assigned(FOwnerPicker.State) Then
   Begin
   If FOwnerPicker.State.ViewMode = vmDays Then FOwnerPicker.State.ViewMode := vmMonths
   Else FOwnerPicker.State.ViewMode := vmDays;
   End
Else If Assigned(FOwnerRange) And Assigned(FOwnerRange.State) Then
   Begin
   If FOwnerRange.State.ViewMode = vmDays Then FOwnerRange.State.ViewMode := vmMonths
   Else FOwnerRange.State.ViewMode := vmDays;
   End;
End;

Procedure TNeoDatePickerHeader.UpdateState;
var
   LFormatSettings: TFormatSettings;
   LViewMode: TNeoDatePickerViewMode;
   LMonth: TDateTime;
Begin

Log.d('Update State');

LFormatSettings := NeoLang.FormatSettings;

If Assigned(FOwnerPicker) And Assigned(FOwnerPicker.State) Then
   Begin
   LViewMode := FOwnerPicker.State.ViewMode;
   LMonth    := FOwnerPicker.State.DisplayedMonth;
   End
Else If Assigned(FOwnerRange) And Assigned(FOwnerRange.State) Then
   Begin
   LViewMode := FOwnerRange.State.ViewMode;
   LMonth    := FOwnerRange.State.DisplayedMonth;
   End
Else
   Exit;

Case LViewMode Of
   vmDays: 
      Begin
      fLblMonth.Caption(FormatDateTime('MMMM yyyy', LMonth, LFormatSettings));
      fBtnToggle.Icon.Name('Edit').Done;
      fBtnNext.PropVisible := True;
      fBtnPrev.PropVisible := True;
      End;
   vmMonths: 
      Begin
      fLblMonth.Caption(FormatDateTime('yyyy', LMonth, LFormatSettings));
      fBtnToggle.Icon.Name('Down').Done; // Volta para calendario
      fBtnNext.PropVisible := True;
      fBtnPrev.PropVisible := True;
      End;
   End;
End;

Procedure TNeoDatePickerHeader.ApplyThemeColors;
Var
   LState : TNeoEditVisualState;
   LOwner : TNeoCoreControl;
   LTok   : TNeoNeuTokens;

   Procedure ApplyNeuBtn(aBtn : TNeoIconButton);
   Begin
   If aBtn = Nil Then Exit;
   aBtn.PropWidth    := 34;
   aBtn.Margins(4, 11, 4, 11);
   aBtn.PropUseTheme := True;
   TNeoShapeAccess(aBtn).FLockFill   := False;
   TNeoShapeAccess(aBtn).FLockRadius := False;
   aBtn.Radius(17);
   aBtn.PropIcon.ClearThemeLocks;
   aBtn.Icon.Size(0.50).Done;
   TNeoShapeAccess(aBtn).FBuffer := Nil;
   aBtn.ApplyTheme;
   End;

   Procedure RestoreFlatBtn(aBtn : TNeoIconButton);
   Begin
   If aBtn = Nil Then Exit;
   aBtn.PropWidth    := 48;
   aBtn.Margins(4, 12, 4, 12);
   aBtn.PropUseTheme := False;
   aBtn.Background.Color(TAlphaColors.Null).Radius(8).Done;
   ApplyEditIcon(aBtn, LState.Icon);
   End;
Begin
Inherited ApplyThemeColors;
If fLblMonth = Nil Then Exit;

If FOwnerPicker <> Nil Then
   LOwner := FOwnerPicker
Else
   LOwner := FOwnerRange;
If LOwner = Nil Then Exit;

If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   LTok := TNeoNeu.ActiveTokens;
   fLblMonth.Text.Font.Color(LTok.TextPrimary).Size(15).Weight.Medium.Done.Done;
   ApplyNeuBtn(fBtnPrev);
   ApplyNeuBtn(fBtnNext);
   ApplyNeuBtn(fBtnToggle);
   Exit;
   End;

LState := PickerEditState(LOwner);
fLblMonth.Text.Font.Color(LState.TextColor).Size(14).Weight.Medium.Done.Done;
RestoreFlatBtn(fBtnPrev);
RestoreFlatBtn(fBtnNext);
RestoreFlatBtn(fBtnToggle);
End;

{ TNeoDatePicker }

Constructor TNeoDatePicker.Create;
Begin
Inherited Create;
PropWidth  := 328;
PropHeight := 340; // Approx fixo para caber ate 6 semanas
SetRole(TNeoRole.nrPrimary);
Background.Elevation(0).Done;
Shadow.Clear.Done;
PropHitTest := True;

FState := TNeoDatePickerState.Create;
FOwnsState := True;
FDayMarkers := TDictionary<Integer, TArray<TAlphaColor>>.Create;
FLastNotified := 0;
FState.OnStateChange := StateChanged;

FHeader := TNeoDatePickerHeader.Create(Self, Nil);
Child(FHeader);

FCalendarGrid := TNeoDatePickerCalendarGrid.Create(Self, Nil);
FCalendarGrid.Align.Client;
Child(FCalendarGrid);

RebuildCalendar;
ApplyThemeColors;
End;

Function TNeoDatePicker.Role : TNeoRoleBuilder<TNeoDatePicker>;
Begin
Result := TNeoRoleBuilder<TNeoDatePicker>.Create(Self);
End;

Destructor TNeoDatePicker.Destroy;
Begin
FDayMarkers.Free;
If FOwnsState Then FState.Free;
Inherited;
End;

Function TNeoDatePicker.SelectedDate(Const aDate : TDateTime) : TNeoDatePicker;
Begin
Result := Self;
If Assigned(FState) Then
   Begin
   FLastNotified         := Trunc(aDate);
   FState.DisplayedMonth := StartOfTheMonth(aDate);
   FState.SelectedDate   := DateOf(aDate);
   End;
End;

Function TNeoDatePicker.DisplayedMonth(Const aDate : TDateTime) : TNeoDatePicker;
Begin
Result := Self;
If Assigned(FState) Then
   FState.NavigateToMonth(aDate);
End;

Function TNeoDatePicker.OnDateChange(Const aProc : TProc<TDateTime>) : TNeoDatePicker;
Begin
Result        := Self;
FOnDateChange := aProc;
End;

Function TNeoDatePicker.SetDayMarkers(Const aDate : TDateTime; Const aColors : TArray<TAlphaColor>) : TNeoDatePicker;
Begin
Result := Self;
FDayMarkers.AddOrSetValue(Trunc(aDate), Copy(aColors));
If Assigned(FCalendarGrid) Then
   FCalendarGrid.Invalidate(Self);
End;

Function TNeoDatePicker.ClearDayMarkers : TNeoDatePicker;
Begin
Result := Self;
FDayMarkers.Clear;
If Assigned(FCalendarGrid) Then
   FCalendarGrid.Invalidate(Self);
End;

Function TNeoDatePicker.GetDayMarkers(Const aDate : TDateTime) : TArray<TAlphaColor>;
Begin
If Not FDayMarkers.TryGetValue(Trunc(aDate), Result) Then
   Result := Nil;
End;

Procedure TNeoDatePicker.SetState(const aState: TNeoDatePickerState);
Begin
If FState <> aState Then
   Begin
   If FOwnsState And Assigned(FState) Then FState.Free;
   FState := aState;
   FOwnsState := False;
   If Assigned(FState) Then FState.OnStateChange := StateChanged;
   RebuildCalendar;
   End;
End;

Procedure TNeoDatePicker.StateChanged(Sender: TObject);
Var
   LSelDay : Integer;
Begin
RebuildCalendar;
If Assigned(FState) Then
   Begin
   LSelDay := Trunc(FState.SelectedDate);
   If (LSelDay > 0) And (LSelDay <> FLastNotified) Then
      Begin
      FLastNotified := LSelDay;
      If Assigned(FOnDateChange) Then
         FOnDateChange(FState.SelectedDate);
      End;
   End;
End;

Procedure TNeoDatePicker.RebuildCalendar;
Begin
If Not Assigned(FState) Then Exit;
If Assigned(FHeader) Then
   FHeader.UpdateState;
If Assigned(FCalendarGrid) Then
   FCalendarGrid.Invalidate(Self);
End;

Procedure TNeoDatePicker.Resize;
Begin
Inherited;
End;

Procedure TNeoDatePicker.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
ApplyEditChrome(Self);
If Assigned(FHeader) Then
   FHeader.ApplyThemeColors;
If Assigned(FCalendarGrid) Then
   FCalendarGrid.ApplyThemeColors;
End;

{ TNeoDateRangePicker }

Constructor TNeoDateRangePicker.Create;
Begin
Inherited Create;
PropWidth  := 328;
PropHeight := 340; 
SetRole(TNeoRole.nrPrimary);
Background.Elevation(0).Done;
Shadow.Clear.Done;
PropHitTest := True;

FState := TNeoDateRangePickerState.Create;
FOwnsState := True;
FState.OnStateChange := StateChanged;

FHeader := TNeoDatePickerHeader.Create(Nil, Self);
Child(FHeader);

FCalendarGrid := TNeoDatePickerCalendarGrid.Create(Nil, Self);
FCalendarGrid.Align.Client;
Child(FCalendarGrid);

RebuildCalendar;
ApplyThemeColors;
End;

Function TNeoDateRangePicker.Role : TNeoRoleBuilder<TNeoDateRangePicker>;
Begin
Result := TNeoRoleBuilder<TNeoDateRangePicker>.Create(Self);
End;

Destructor TNeoDateRangePicker.Destroy;
Begin
If FOwnsState Then FState.Free;
Inherited;
End;

Procedure TNeoDateRangePicker.SetState(const aState: TNeoDateRangePickerState);
Begin
If FState <> aState Then
   Begin
   If FOwnsState And Assigned(FState) Then FState.Free;
   FState := aState;
   FOwnsState := False;
   If Assigned(FState) Then FState.OnStateChange := StateChanged;
   RebuildCalendar;
   End;
End;

Procedure TNeoDateRangePicker.StateChanged(Sender: TObject);
Begin
RebuildCalendar; 
End;

Procedure TNeoDateRangePicker.RebuildCalendar;
Begin
If Not Assigned(FState) Then Exit;
If Assigned(FHeader) Then
   FHeader.UpdateState;
If Assigned(FCalendarGrid) Then
   FCalendarGrid.Invalidate(Self);
End;

Procedure TNeoDateRangePicker.Resize;
Begin
Inherited;
End;

Procedure TNeoDateRangePicker.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
ApplyEditChrome(Self);
If Assigned(FHeader) Then
   FHeader.ApplyThemeColors;
If Assigned(FCalendarGrid) Then
   FCalendarGrid.ApplyThemeColors;
End;

{ TNeoDatePickerDialog }

Constructor TNeoDatePickerDialog.Create;
Begin
Inherited Create;
SetRole(TNeoRole.nrPrimary);
ApplyState(TNeoElevation.evFloating);
Self
   .Radius(28)
   .HitTest(True)
   .Size(360, 500)
   .name('Background')
   .Children([
      Widget.Text
         .Caption('Select Date')
         .Text
            .Font.Color(NeoTheme.ActiveRole(FRole).Typography.Body.Color).Done
            .Align.HorizontalLeading
            .Align.VerticalCenter
            .Done
         .Name('Texto Select')
         .Margins(24, 16, 24, 0)
         .Height(48)
         .Align.Top,
      Widget.Layout.Simple
         .bg(TAlphaColors.Null)
         .Name('Container')
         .Align.Client
         .Margins(8, 0, 8, 8),
      Widget.Layout.Simple
         .Align.Bottom
         .Height(44)
         .Margins(12, 0, 12, 8)
         .name('Container Botes')
         .Children([
            Widget.TextButton
               .Caption(TNeoUIMessages.PropOk)
               .Text
                  .Font.Color(NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color)
                  .Done
                  .Done
               .Radius(8)
               .name('Boto Ok')
               .Align.Right,
            Widget.TextButton
               .Caption(TNeoUIMessages.PropCancelar)
               .Text
                  .Font.Color(NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color)
                  .Done
                  .Done
               .Radius(8)
               .name('Boto Cancel')
               .Align.Right])

      ]);
FContainer := FindByName('Container') As TNeoRectangle;
End;

Function TNeoDatePickerDialog.Role : TNeoRoleBuilder<TNeoDatePickerDialog>;
Begin
Result := TNeoRoleBuilder<TNeoDatePickerDialog>.Create(Self);
End;

Procedure TNeoDatePickerDialog.SetContent(const aValue: TNeoWidget);
Begin
FContent := aValue;
If Assigned(FContent) then
   Begin
   FContent.Align.Client;
   FContainer.Child(FContent);
   End;
End;

Function TNeoDatePickerDialog.WithContent(const aWidget: TNeoWidget): TNeoDatePickerDialog;
Begin
Content := aWidget;
Result  := Self;
End;

Procedure TNeoDatePickerDialog.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
If FContainer <> Nil Then
   Begin
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      WriteThemeFill(FContainer, TNeoNeu.ActiveTokens.Surface)
   Else
      WriteThemeFill(FContainer, NeoTheme.ActiveRole(FRole).Panels.Primary.Background.Color);
   End;
End;

End.
