Unit NeoUI.TimeSlotGrid;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.WidgetBase,
   NeoUI.Theme;

Type
   TNeoTimeSlotItem = Record
      Id        : String;
      LabelText : String;
      State     : TNeoTimeSlotState;
      Tag       : String;
   End;

   TNeoTimeSlotGrid = Class;

   TNeoTimeSlotModePicker<T> = Record
   Private
      FApply : TProc<TNeoTimeSlotMode>;
      FBack  : T;
      Function Pick(Const aValue : TNeoTimeSlotMode) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoTimeSlotMode>; Const aBack : T) : TNeoTimeSlotModePicker<T>; Static;
      Function Single : T;
      Function Multi  : T;
   End;

   TNeoTimeSlotBuilder = Class
   Private
      FOwner : TNeoTimeSlotGrid;
      FItem  : TNeoTimeSlotItem;
   Public
      Constructor Create(aOwner : TNeoTimeSlotGrid);
      Function Id       (Const aValue : String) : TNeoTimeSlotBuilder;
      Function Caption  (Const aValue : String) : TNeoTimeSlotBuilder;
      Function Tag      (Const aValue : String) : TNeoTimeSlotBuilder;
      Function Available : TNeoTimeSlotBuilder;
      Function Selected  : TNeoTimeSlotBuilder;
      Function Busy      : TNeoTimeSlotBuilder;
      Function Blocked   : TNeoTimeSlotBuilder;
      Function Done      : TNeoTimeSlotGrid;
   End;

   TNeoTimeSlotGrid = Class(TNeoClickableWidget)
   Private
      FSlots            : TList<TNeoTimeSlotItem>;
      FColumns          : Integer;
      FChipHeight       : Single;
      FSpacing          : Single;
      FMode             : TNeoTimeSlotMode;
      FAccentColor      : TAlphaColor;
      FAutoHeight       : Boolean;
      FHoverIndex       : Integer;
      FDownIndex        : Integer;
      FFontNormal       : ISkFont;
      FDrawPaint        : ISkPaint;
      FFontBold         : ISkFont;
      FOnSelectionChange: TProc<TArray<String>>;
      Procedure EnsureFonts;
      Procedure RecalcAutoHeight;
      Function  SlotRectAt(aIndex : Integer) : TRectF;
      Function  HitIndexAt(aX, aY : Single) : Integer;
      Procedure NotifySelection;
   Protected
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseMove(Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseLeave(Const aX, aY : Single); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function Columns           (Const aCols   : Integer)                  : TNeoTimeSlotGrid;
      Function ChipHeight        (Const aHeight : Single)                   : TNeoTimeSlotGrid;
      Function Spacing           (Const aGap    : Single)                   : TNeoTimeSlotGrid;
      Function Mode                                                         : TNeoTimeSlotModePicker<TNeoTimeSlotGrid>;
      Function AccentColor       (Const aColor  : TAlphaColor)              : TNeoTimeSlotGrid;
      Function AutoSizeHeight    (Const aEnable : Boolean = True)           : TNeoTimeSlotGrid;
      Function ClearSlots                                                   : TNeoTimeSlotGrid;
      Function AddSlot           (Const aId, aLabel : String;
                                  Const aTag   : String = '')               : TNeoTimeSlotGrid;
      Function Slot                                                         : TNeoTimeSlotBuilder;
      Function SetSlots          (Const aItems : TArray<TNeoTimeSlotItem>)  : TNeoTimeSlotGrid;
      Function OnSelectionChange (Const aProc  : TProc<TArray<String>>)     : TNeoTimeSlotGrid;

      Function SelectedIds   : TArray<String>;
      Function SelectedSlots : TArray<TNeoTimeSlotItem>;
   End;

Implementation

{ TNeoTimeSlotGrid }

Constructor TNeoTimeSlotGrid.Create;
Begin
Inherited Create;
FSlots       := TList<TNeoTimeSlotItem>.Create;
FColumns     := 4;
FChipHeight  := 36;
FSpacing     := 8;
FMode        := tsmMulti;
FAccentColor := $FF1E3A5F;
FAutoHeight  := True;
FHoverIndex  := -1;
FDownIndex   := -1;
PropHeight   := 88;
PropHitTest  := True;
FDrawPaint   := TSkPaint.Create;
FDrawPaint.AntiAlias := True;
End;

Destructor TNeoTimeSlotGrid.Destroy;
Begin
FSlots.Free;
FDrawPaint := Nil;
Inherited Destroy;
End;

Procedure TNeoTimeSlotGrid.EnsureFonts;
Var
   LTypeNorm : ISkTypeface;
   LTypeBold : ISkTypeface;
Begin
If FFontNormal <> Nil Then
   Exit;
LTypeNorm   := TSkTypeface.MakeFromName('Roboto', TSkFontStyle.Normal);
LTypeBold   := TSkTypeface.MakeFromName('Roboto', TSkFontStyle.Bold);
FFontNormal := TSkFont.Create(LTypeNorm, 12.5);
FFontBold   := TSkFont.Create(LTypeBold, 12.5);
End;

Procedure TNeoTimeSlotGrid.RecalcAutoHeight;
Var
   LRows : Integer;
   LNewH : Single;
Begin
If Not FAutoHeight Then
   Exit;
If FSlots.Count = 0 Then
   LNewH := FChipHeight + 8
Else
   Begin
   LRows := Ceil(FSlots.Count / Max(1, FColumns));
   LNewH := (LRows * FChipHeight) + (Max(0, LRows - 1) * FSpacing) + 4;
   End;
If Abs(PropHeight - LNewH) > 0.5 Then
   Height(LNewH);
End;

Function TNeoTimeSlotGrid.SlotRectAt(aIndex : Integer) : TRectF;
Var
   LCols  : Integer;
   LCol   : Integer;
   LRow   : Integer;
   LCellW : Single;
   LX     : Single;
   LY     : Single;
Begin
LCols  := Max(1, FColumns);
LCol   := aIndex Mod LCols;
LRow   := aIndex Div LCols;
LCellW := Max(36, (PropWidth - (FSpacing * (LCols - 1))) / LCols);
LX     := LCol * (LCellW + FSpacing);
LY     := 2 + LRow * (FChipHeight + FSpacing);
Result := RectF(LX, LY, LX + LCellW, LY + FChipHeight);
End;

Function TNeoTimeSlotGrid.HitIndexAt(aX, aY : Single) : Integer;
Var
   I : Integer;
   R : TRectF;
Begin
Result := -1;
For I := 0 To FSlots.Count - 1 Do
   Begin
   R := SlotRectAt(I);
   If R.Contains(PointF(aX, aY)) Then
      Exit(I);
   End;
End;

Procedure TNeoTimeSlotGrid.NotifySelection;
Begin
If Assigned(FOnSelectionChange) Then
   FOnSelectionChange(SelectedIds);
End;

Function TNeoTimeSlotGrid.Columns(Const aCols : Integer) : TNeoTimeSlotGrid;
Begin
Result   := Self;
FColumns := Max(1, aCols);
RecalcAutoHeight;
InvalidateControl;
End;

Function TNeoTimeSlotGrid.ChipHeight(Const aHeight : Single) : TNeoTimeSlotGrid;
Begin
Result      := Self;
FChipHeight := Max(24, aHeight);
RecalcAutoHeight;
InvalidateControl;
End;

Function TNeoTimeSlotGrid.Spacing(Const aGap : Single) : TNeoTimeSlotGrid;
Begin
Result   := Self;
FSpacing := Max(2, aGap);
RecalcAutoHeight;
InvalidateControl;
End;

{ TNeoTimeSlotModePicker<T> }

Class Function TNeoTimeSlotModePicker<T>.Create(Const aApply : TProc<TNeoTimeSlotMode>; Const aBack : T) : TNeoTimeSlotModePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoTimeSlotModePicker<T>.Pick(Const aValue : TNeoTimeSlotMode) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoTimeSlotModePicker<T>.Single : T; Begin Result := Pick(TNeoTimeSlotMode.tsmSingle); End;
Function TNeoTimeSlotModePicker<T>.Multi  : T; Begin Result := Pick(TNeoTimeSlotMode.tsmMulti);  End;

{ TNeoTimeSlotBuilder }

Constructor TNeoTimeSlotBuilder.Create(aOwner : TNeoTimeSlotGrid);
Begin
Inherited Create;
FOwner      := aOwner;
FItem.State := TNeoTimeSlotState.tssAvailable;
End;

Function TNeoTimeSlotBuilder.Id(Const aValue : String) : TNeoTimeSlotBuilder;
Begin
FItem.Id := aValue;
Result   := Self;
End;

Function TNeoTimeSlotBuilder.Caption(Const aValue : String) : TNeoTimeSlotBuilder;
Begin
FItem.LabelText := aValue;
Result          := Self;
End;

Function TNeoTimeSlotBuilder.Tag(Const aValue : String) : TNeoTimeSlotBuilder;
Begin
FItem.Tag := aValue;
Result    := Self;
End;

Function TNeoTimeSlotBuilder.Available : TNeoTimeSlotBuilder; Begin FItem.State := TNeoTimeSlotState.tssAvailable; Result := Self; End;
Function TNeoTimeSlotBuilder.Selected  : TNeoTimeSlotBuilder; Begin FItem.State := TNeoTimeSlotState.tssSelected;  Result := Self; End;
Function TNeoTimeSlotBuilder.Busy      : TNeoTimeSlotBuilder; Begin FItem.State := TNeoTimeSlotState.tssBusy;      Result := Self; End;
Function TNeoTimeSlotBuilder.Blocked   : TNeoTimeSlotBuilder; Begin FItem.State := TNeoTimeSlotState.tssBlocked;   Result := Self; End;

Function TNeoTimeSlotBuilder.Done : TNeoTimeSlotGrid;
Begin
Result := FOwner;
FOwner.FSlots.Add(FItem);
FOwner.RecalcAutoHeight;
FOwner.InvalidateControl;
Free;
End;

Function TNeoTimeSlotGrid.Mode : TNeoTimeSlotModePicker<TNeoTimeSlotGrid>;
Begin
Result := TNeoTimeSlotModePicker<TNeoTimeSlotGrid>.Create(
   Procedure(aMode : TNeoTimeSlotMode)
   Begin
   FMode := aMode;
   End, Self);
End;

Function TNeoTimeSlotGrid.AccentColor(Const aColor : TAlphaColor) : TNeoTimeSlotGrid;
Begin
Result       := Self;
FAccentColor := aColor;
InvalidateControl;
End;

Function TNeoTimeSlotGrid.AutoSizeHeight(Const aEnable : Boolean) : TNeoTimeSlotGrid;
Begin
Result      := Self;
FAutoHeight := aEnable;
If FAutoHeight Then
   RecalcAutoHeight;
End;

Function TNeoTimeSlotGrid.ClearSlots : TNeoTimeSlotGrid;
Begin
Result := Self;
FSlots.Clear;
FHoverIndex := -1;
FDownIndex  := -1;
RecalcAutoHeight;
InvalidateControl;
End;

Function TNeoTimeSlotGrid.AddSlot(Const aId, aLabel, aTag : String) : TNeoTimeSlotGrid;
Var
   LItem : TNeoTimeSlotItem;
Begin
Result          := Self;
LItem.Id        := aId;
LItem.LabelText := aLabel;
LItem.State     := TNeoTimeSlotState.tssAvailable;
LItem.Tag       := aTag;
FSlots.Add(LItem);
RecalcAutoHeight;
InvalidateControl;
End;

Function TNeoTimeSlotGrid.Slot : TNeoTimeSlotBuilder;
Begin
Result := TNeoTimeSlotBuilder.Create(Self);
End;

Function TNeoTimeSlotGrid.SetSlots(Const aItems : TArray<TNeoTimeSlotItem>) : TNeoTimeSlotGrid;
Var
   LItem : TNeoTimeSlotItem;
Begin
Result := Self;
FSlots.Clear;
For LItem In aItems Do
   FSlots.Add(LItem);
FHoverIndex := -1;
FDownIndex  := -1;
RecalcAutoHeight;
InvalidateControl;
End;

Function TNeoTimeSlotGrid.OnSelectionChange(Const aProc : TProc<TArray<String>>) : TNeoTimeSlotGrid;
Begin
Result             := Self;
FOnSelectionChange := aProc;
End;

Function TNeoTimeSlotGrid.SelectedIds : TArray<String>;
Var
   LList : TList<String>;
   LItem : TNeoTimeSlotItem;
Begin
LList := TList<String>.Create;
Try
   For LItem In FSlots Do
      If LItem.State = tssSelected Then
         LList.Add(LItem.Id);
   Result := LList.ToArray;
Finally
   LList.Free;
   End;
End;

Function TNeoTimeSlotGrid.SelectedSlots : TArray<TNeoTimeSlotItem>;
Var
   LList : TList<TNeoTimeSlotItem>;
   LItem : TNeoTimeSlotItem;
Begin
LList := TList<TNeoTimeSlotItem>.Create;
Try
   For LItem In FSlots Do
      If LItem.State = tssSelected Then
         LList.Add(LItem);
   Result := LList.ToArray;
Finally
   LList.Free;
   End;
End;

Procedure TNeoTimeSlotGrid.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
Inherited MouseDown(aButton, aShift, aX, aY);
FDownIndex := HitIndexAt(aX, aY);
InvalidateControl;
End;

Procedure TNeoTimeSlotGrid.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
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

Procedure TNeoTimeSlotGrid.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Var
   LIdx  : Integer;
   LItem : TNeoTimeSlotItem;
   I     : Integer;
   LOther: TNeoTimeSlotItem;
Begin
Inherited MouseUp(aButton, aShift, aX, aY);
LIdx := HitIndexAt(aX, aY);
If (LIdx >= 0) And (LIdx = FDownIndex) And (LIdx < FSlots.Count) Then
   Begin
   LItem := FSlots[LIdx];
   If LItem.State In [tssAvailable, tssSelected] Then
      Begin
      If FMode = tsmSingle Then
         Begin
         For I := 0 To FSlots.Count - 1 Do
            If FSlots[I].State = tssSelected Then
               Begin
               LOther       := FSlots[I];
               LOther.State := tssAvailable;
               FSlots[I]    := LOther;
               End;
         LItem.State  := tssSelected;
         FSlots[LIdx] := LItem;
         End
      Else
         Begin
         If LItem.State = tssSelected Then
            LItem.State := tssAvailable
         Else
            LItem.State := tssSelected;
         FSlots[LIdx] := LItem;
         End;
      InvalidateControl;
      NotifySelection;
      End;
   End;
FDownIndex := -1;
InvalidateControl;
End;

Procedure TNeoTimeSlotGrid.MouseLeave(Const aX, aY : Single);
Begin
Inherited MouseLeave(aX, aY);
If (FHoverIndex <> -1) Or (FDownIndex <> -1) Then
   Begin
   FHoverIndex := -1;
   FDownIndex  := -1;
   InvalidateControl;
   End;
End;

Procedure TNeoTimeSlotGrid.PaintForeground(Const aCanvas : ISkCanvas);
Var
   I        : Integer;
   LRect    : TRectF;
   LItem    : TNeoTimeSlotItem;
   LBg      : TAlphaColor;
   LBdr     : TAlphaColor;
   LTxt     : TAlphaColor;
   LFont    : ISkFont;
   LTw      : Single;
   LTx      : Single;
   LTy      : Single;
Begin
Inherited PaintForeground(aCanvas);
EnsureFonts;

FDrawPaint.AntiAlias := True;

For I := 0 To FSlots.Count - 1 Do
   Begin
   LItem := FSlots[I];
   LRect := SlotRectAt(I);
   LFont := FFontBold;

   Case LItem.State Of
      tssSelected:
         Begin
         LBg  := FAccentColor;
         LBdr := FAccentColor;
         LTxt := TAlphaColors.White;
         End;
      tssBusy:
         Begin
         LBg   := $FFF1F5F9;
         LBdr  := $FFE2E8F0;
         LTxt  := $FF94A3B8;
         LFont := FFontNormal;
         End;
      tssBlocked:
         Begin
         LBg   := $FFFFF1F2;
         LBdr  := $FFFECDD3;
         LTxt  := $FFBE123C;
         LFont := FFontNormal;
         End;
   Else
      Begin
      If I = FDownIndex Then
         LBg := $FFE2E8F0
      Else If I = FHoverIndex Then
         LBg := $FFF8FAFC
      Else
         LBg := TAlphaColors.White;
      LBdr := $FFE2E8F0;
      LTxt := $FF0F172A;
      End;
      End;

   FDrawPaint.Style := TSkPaintStyle.Fill;
   FDrawPaint.Color := LBg;
   aCanvas.DrawRoundRect(LRect, 10, 10, FDrawPaint);

   FDrawPaint.Style       := TSkPaintStyle.Stroke;
   FDrawPaint.StrokeWidth := 1;
   FDrawPaint.Color       := LBdr;
   aCanvas.DrawRoundRect(LRect, 10, 10, FDrawPaint);

   FDrawPaint.Style := TSkPaintStyle.Fill;
   FDrawPaint.Color := LTxt;
   LTw          := LFont.MeasureText(LItem.LabelText);
   LTx          := LRect.Left + (LRect.Width - LTw) * 0.5;
   LTy          := LRect.Top + (LRect.Height + LFont.Size) * 0.5 - 2;
   aCanvas.DrawSimpleText(LItem.LabelText, LTx, LTy, LFont, FDrawPaint);

   If LItem.State = tssBusy Then
      Begin
      FDrawPaint.Style       := TSkPaintStyle.Stroke;
      FDrawPaint.StrokeWidth := 1;
      FDrawPaint.Color       := $FF94A3B8;
      aCanvas.DrawLine(LTx - 2, LRect.Top + LRect.Height * 0.5, LTx + LTw + 2, LRect.Top + LRect.Height * 0.5, FDrawPaint);
      End;
   End;
End;

End.
