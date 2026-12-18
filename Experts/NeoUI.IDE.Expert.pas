unit NeoUI.IDE.Expert;

{ NeoUI — Inserção de ícones no editor (Ctrl+Shift+I) via NeoUI.CoreIcon.Wizard }

interface

uses
  System.SysUtils,
  System.Classes,
  vcl.Controls,
  vcl.Menus,
  NeoUI.IDE.FrameCodeInsight,
  NeoUI.IDE.FrameCompletionPopup,
  NeoUI.IDE.WidgetCodeInsight,
  ToolsAPI;

type
   TNeoUIKeyboardBinding = class(TNotifierObject, IOTAKeyboardBinding)
   public
     { IOTAKeyboardBinding }
     function GetBindingType: TBindingType;
     function GetDisplayName: string;
     function GetName: string;
     procedure BindKeyboard(const BindingServices: IOTAKeyBindingServices);

     procedure ExecuteIconInsert(const Context: IOTAKeyContext; KeyCode: TShortcut; var BindingResult: TKeyBindingResult);
   end;

procedure Register;
procedure UnregisterNeoUIExpert;

implementation

uses
  FMX.Forms,
  System.UITypes,
  System.UIConsts,
  System.Math,
  NeoUI.CoreIcon.Wizard,
  NeoUI.IDE.ProjectIcons,
  NeoUI.IDE.UninstallLog,
  NeoUI.IDE.IconCodeInsight,
  NeoUI.IDE.ColorCodeInsight,
  NeoUI.IDE.FontExpert,
  NeoUI.IDE.TextExpert,
  NeoUI.IDE.MetricsExpert,
  NeoUI.IDE.DialogExpert;

var
  GNeoUIExpertKeyBinding: TNeoUIKeyboardBinding;
  GNeoUIExpertKeyBindingIndex: Integer = -1;

procedure Register;
var
  LKeyboard: IOTAKeyboardServices;
begin
  if GNeoUIExpertKeyBindingIndex >= 0 then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if GNeoUIExpertKeyBinding = nil then
    GNeoUIExpertKeyBinding := TNeoUIKeyboardBinding.Create;
  RegisterFontExpert;
  RegisterTextExpert;
  RegisterMarginsExpert;
  RegisterRadiusExpert;
  RegisterDialogExpert;
  if Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    GNeoUIExpertKeyBindingIndex := LKeyboard.AddKeyboardBinding(GNeoUIExpertKeyBinding);
  RegisterFrameCodeInsight;
  RegisterWidgetCodeInsight;
  RegisterFrameCompletionNotifier;
  RegisterColorCodeInsight;
end;

procedure UnregisterNeoUIExpert;
var
  LKeyboard: IOTAKeyboardServices;
begin
  NeoUIUninstallEnter('UnregisterNeoUIExpert');
  try
    NeoUIUninstallLog('Ctrl+Shift+I index=' + IntToStr(GNeoUIExpertKeyBindingIndex));
    NeoUIUninstallEnter('RemoveKeyboardBinding Ctrl+Shift+I');
    if (GNeoUIExpertKeyBindingIndex >= 0) and (BorlandIDEServices <> nil) and
       Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
      LKeyboard.RemoveKeyboardBinding(GNeoUIExpertKeyBindingIndex)
    else
      NeoUIUninstallLog('RemoveKeyboardBinding Ctrl+Shift+I: skipped');
    NeoUIUninstallLeave('RemoveKeyboardBinding Ctrl+Shift+I');
    GNeoUIExpertKeyBindingIndex := -1;
    GNeoUIExpertKeyBinding := nil;
    UnregisterDialogExpert;
    UnregisterRadiusExpert;
    UnregisterMarginsExpert;
    UnregisterTextExpert;
    UnregisterFontExpert;
    UnregisterFrameCodeInsight;
    UnregisterWidgetCodeInsight;
    UnregisterColorCodeInsight;
    NeoUIShutdownFrameExperts;
  finally
    NeoUIUninstallLeave('UnregisterNeoUIExpert');
  end;
end;

{ TNeoUIKeyboardBinding }

procedure TNeoUIKeyboardBinding.BindKeyboard(const BindingServices: IOTAKeyBindingServices);
begin
BindingServices.AddKeyBinding([ShortCut(Ord('I'), [ssCtrl, ssShift])], ExecuteIconInsert, nil);
end;

procedure TNeoUIKeyboardBinding.ExecuteIconInsert(const Context : IOTAKeyContext; KeyCode : TShortcut; var BindingResult : TKeyBindingResult);
Var
   LEditBuffer        : IOTAEditBuffer;
   LWizard            : TNeoIconWizard;
   LPos               : IOTAEditPosition;
   LOriginalRow       : Integer;
   LOriginalCol       : Integer;
   LText              : string;
   LIconRow           : Integer;
   LIconCol           : Integer;
   LDoneRow           : Integer;
   LDoneCol           : Integer;
   LScanRow           : Integer;
   LStartSearchCol    : Integer;
   LEndCol            : Integer;
   LStartCol          : Integer;
   LActualLineLength  : Integer;
   LBreakPos          : Integer;
   I                  : Integer;
   LBlockDSL          : string;
   LQuote1            : Integer;
   LQuote2            : Integer;
   LColorIdx          : Integer;
   LColorEnd          : Integer;
   LColorStr          : string;
   LMarginIdx         : Integer;
   LMarginEnd         : Integer;
   LMarginStr         : string;
   LAngleIdx          : Integer;
   LAngleEnd          : Integer;
   LAngleStr          : string;
   LStrokeIdx         : Integer;
   LStrokeEnd         : Integer;
   LStrokeStr         : string;
   LStrokeColorIdx    : Integer;
   LStrokeColorEnd    : Integer;
   LStrokeColorStr    : string;
   LLowerDSL          : string;
   LColorVal          : TAlphaColor;
   LSubDSL            : string;
   LSubQuote          : Integer;
   LSubClose          : Integer;
   LLineText          : string;
   LMaxRow            : Integer;
   LMinRow            : Integer;
   LDeleteCount          : Integer;
   LMethodIndent         : string;
   LFormattedDSL         : string;
   LIconStartIdx         : Integer;
   LPrefixIconBlock      : Boolean;
   LOpenerLen            : Integer;
   LCaretInside          : Boolean;
   LHostKind             : TNeoIconThemeKind;
   LHostText             : string;
   LTokenLen             : Integer;
   LCall                 : string;
Begin
   BindingResult := krHandled;
   LPrefixIconBlock := False;
   LEditBuffer   := Context.EditBuffer;
   If LEditBuffer = Nil Then
      Begin
      BindingResult := krUnhandled;
      Exit;
      End;

   LPos := LEditBuffer.EditPosition;
   LOriginalRow := LPos.Row;
   LOriginalCol := LPos.Column;

   LIconRow    := 0;
   LIconCol    := 0;

   // Let's scan backwards up to 10 lines to find the start (.Icon)
   LMinRow := LOriginalRow - 10;
   If LMinRow < 1 Then
      LMinRow := 1;

   For LScanRow := LOriginalRow DownTo LMinRow Do
      Begin
      LPos.Save;
      Try
         LPos.Move(LScanRow, 1);
         LText := LPos.Read(1000);
      Finally
         LPos.Restore;
         End;

      LLineText := LowerCase(LText);
      LBreakPos := Pos(#13, LLineText);
      If LBreakPos > 0 Then
         LLineText := Copy(LLineText, 1, LBreakPos - 1)
      Else
         Begin
         LBreakPos := Pos(#10, LLineText);
         If LBreakPos > 0 Then
            LLineText := Copy(LLineText, 1, LBreakPos - 1);
         End;

      LStartSearchCol := Length(LLineText);
      If LScanRow = LOriginalRow Then
         LStartSearchCol := System.Math.Min(LStartSearchCol, LOriginalCol);

      For I := LStartSearchCol DownTo 1 Do
         Begin
         If (I + 10 <= Length(LLineText)) And (Copy(LLineText, I, 11) = '.prefixicon') And
            ((I + 11 > Length(LLineText)) Or Not (LLineText[I + 11] In ['a'..'z', '0'..'9', '_'])) Then
            Begin
            LIconRow := LScanRow;
            LIconCol := I;
            LPrefixIconBlock := True;
            Break;
            End;
         If Copy(LLineText, I, 5) = '.icon' Then
            Begin
            LIconRow := LScanRow;
            LIconCol := I;
            LPrefixIconBlock := False;
            Break;
            End;
         End;

      If LIconRow > 0 Then
         Break;
      End;

   LDoneRow := 0;
   LDoneCol := 0;
   LOpenerLen := 5;
   If LPrefixIconBlock Then
      LOpenerLen := 11;

   If LIconRow > 0 Then
      Begin
      // O .Done que fecha este bloco, a partir do fim do opener.
      // O cursor pode estar em cima de .Done; por isso a busca não começa no cursor.
      LMaxRow := LIconRow + 10;
      For LScanRow := LIconRow To LMaxRow Do
         Begin
         LPos.Save;
         Try
            LPos.Move(LScanRow, 1);
            LText := LPos.Read(1000);
         Finally
            LPos.Restore;
            End;

         LLineText := LowerCase(LText);
         LBreakPos := Pos(#13, LLineText);
         If LBreakPos > 0 Then
            LLineText := Copy(LLineText, 1, LBreakPos - 1)
         Else
            Begin
            LBreakPos := Pos(#10, LLineText);
            If LBreakPos > 0 Then
               LLineText := Copy(LLineText, 1, LBreakPos - 1);
            End;

         LStartCol := 1;
         If LScanRow = LIconRow Then
            LStartCol := LIconCol + LOpenerLen;

         For I := LStartCol To Length(LLineText) - 4 Do
            Begin
            If (Copy(LLineText, I, 5) = '.done') And
               ((I + 5 > Length(LLineText)) Or Not (LLineText[I + 5] In ['a'..'z', '0'..'9', '_'])) Then
               Begin
               LDoneRow := LScanRow;
               LDoneCol := I;
               Break;
               End;
            End;

         If LDoneRow > 0 Then
            Break;
         End;

      // .Done anterior ao cursor só encerra o bloco se houver código entre os dois.
      // Cursor em .PrefixIcon.Done (ou logo após) ainda pertence a este bloco.
      If LDoneRow > 0 Then
         Begin
         LCaretInside := (LOriginalRow < LDoneRow) Or
            ((LOriginalRow = LDoneRow) And (LOriginalCol <= LDoneCol + 5));
         If Not LCaretInside Then
            Begin
            LCaretInside := True;
            For LScanRow := LDoneRow To LOriginalRow Do
               Begin
               LPos.Save;
               Try
                  LPos.Move(LScanRow, 1);
                  LText := LPos.Read(1000);
               Finally
                  LPos.Restore;
                  End;

               LLineText := LowerCase(LText);
               LBreakPos := Pos(#13, LLineText);
               If LBreakPos > 0 Then
                  LLineText := Copy(LLineText, 1, LBreakPos - 1)
               Else
                  Begin
                  LBreakPos := Pos(#10, LLineText);
                  If LBreakPos > 0 Then
                     LLineText := Copy(LLineText, 1, LBreakPos - 1);
                  End;

               LStartCol := 1;
               If LScanRow = LDoneRow Then
                  LStartCol := LDoneCol + 5;
               LEndCol := Length(LLineText);
               If LScanRow = LOriginalRow Then
                  LEndCol := LOriginalCol - 1;

               For I := LStartCol To LEndCol Do
                  If Not (LLineText[I] In [' ', #9]) Then
                     Begin
                     LCaretInside := False;
                     Break;
                     End;

               If Not LCaretInside Then
                  Break;
               End;
            End;

         If Not LCaretInside Then
            Begin
            LIconRow := 0;
            LDoneRow := 0;
            LPrefixIconBlock := False;
            End;
         End;
      End;

   NeoUIIDESyncProjectAppIcons;
   LWizard := TNeoIconWizard.Create(Nil);
   Try
      LWizard.SetPrefixBlock(LPrefixIconBlock);
      LHostKind := itkStandard;
      If LPrefixIconBlock Then
         LHostKind := itkPrefix
      Else If LIconRow > 0 Then
         Begin
         LHostText := '';
         For LScanRow := Max(1, LIconRow - 12) To LIconRow Do
            Begin
            LPos.Save;
            Try
               LPos.Move(LScanRow, 1);
               LText := LPos.Read(1000);
            Finally
               LPos.Restore;
               End;
            LHostText := LHostText + LowerCase(LText);
            End;
         If (Pos('icontextbutton', LHostText) > 0) Or (Pos('iconbutton', LHostText) > 0) Then
            LHostKind := itkButton
         Else If Pos('navibar', LHostText) > 0 Then
            LHostKind := itkBar;
         End;
      LWizard.CaptureThemeBaseline(LHostKind);

      If (LIconRow > 0) And (LDoneRow > 0) Then
         Begin
         LBlockDSL := '';
         For LScanRow := LIconRow To LDoneRow Do
            Begin
            LPos.Save;
            Try
               LPos.Move(LScanRow, 1);
               LText := LPos.Read(1000);
            Finally
               LPos.Restore;
               End;

            LLineText := LText;
            LBreakPos := Pos(#13, LLineText);
            If LBreakPos > 0 Then
               LLineText := Copy(LLineText, 1, LBreakPos - 1)
            Else
               Begin
               LBreakPos := Pos(#10, LLineText);
               If LBreakPos > 0 Then
                  LLineText := Copy(LLineText, 1, LBreakPos - 1);
               End;

            LStartCol := 1;
            If LScanRow = LIconRow Then
               LStartCol := LIconCol;

            LEndCol := Length(LLineText);
            If LScanRow = LDoneRow Then
               LEndCol := LDoneCol + 4;

            LBlockDSL := LBlockDSL + Copy(LLineText, LStartCol, LEndCol - LStartCol + 1);
            If LScanRow < LDoneRow Then
               LBlockDSL := LBlockDSL + ' ';
            End;

         LLowerDSL := LowerCase(LBlockDSL);

         // 1. Extract Name — o argumento de .Name('...')
         LColorIdx := Pos('.name(', LLowerDSL);
         If LColorIdx > 0 Then
            Begin
            LQuote1 := Pos('''', Copy(LBlockDSL, LColorIdx, MaxInt));
            If LQuote1 > 0 Then
               Begin
               LQuote1 := LColorIdx + LQuote1 - 1;
               LSubDSL := Copy(LBlockDSL, LQuote1 + 1, MaxInt);
               LSubQuote := Pos('''', LSubDSL);
               If LSubQuote > 0 Then
                  LWizard.FSelectedIconName := Copy(LBlockDSL, LQuote1 + 1, LSubQuote - 1);
               End;
            End;

         // 2. Extract Color
         LColorIdx := Pos('.color(', LLowerDSL);
         If LColorIdx > 0 Then
            Begin
            LSubDSL := Copy(LLowerDSL, LColorIdx + 7, MaxInt);
            LSubClose := Pos(')', LSubDSL);
            If LSubClose > 0 Then
               Begin
               LColorEnd := LColorIdx + 7 + LSubClose - 1;
               LColorStr := Trim(Copy(LBlockDSL, LColorIdx + 7, LColorEnd - LColorIdx - 7));
               LColorVal := TAlphaColors.Gray;
               Try
                  If LColorStr.StartsWith('$') Or LColorStr.StartsWith('0x') Then
                     LColorVal := TAlphaColor(StrToInt64Def(LColorStr, Int64(TAlphaColors.Gray)))
                  Else If LColorStr.StartsWith('talphacolors.', True) Then
                     LColorVal := StringToAlphaColor(LColorStr)
                  Else
                     LColorVal := StringToAlphaColor('talphacolors.' + LColorStr);
               Except
                  LColorVal := TAlphaColors.Gray;
                  End;
               LWizard.FIconColor := LColorVal;
               End;
            End;

         // 3. Extract Size
         LMarginIdx := Pos('.size(', LLowerDSL);
         If LMarginIdx > 0 Then
            Begin
            LSubDSL := Copy(LLowerDSL, LMarginIdx + 6, MaxInt);
            LSubClose := Pos(')', LSubDSL);
            If LSubClose > 0 Then
               Begin
               LMarginEnd := LMarginIdx + 6 + LSubClose - 1;
               LMarginStr := Trim(Copy(LBlockDSL, LMarginIdx + 6, LMarginEnd - LMarginIdx - 6));
               If LMarginStr.Contains(',') Then
                  LMarginStr := Copy(LMarginStr, 1, Pos(',', LMarginStr) - 1);
               LWizard.FIconSize := StrToFloatDef(LMarginStr.Replace(',', '.'), LWizard.FIconSize);
               End;
            End;

         // 4. Extract Angle
         LAngleIdx := Pos('.angle(', LLowerDSL);
         If LAngleIdx > 0 Then
            Begin
            LSubDSL := Copy(LLowerDSL, LAngleIdx + 7, MaxInt);
            LSubClose := Pos(')', LSubDSL);
            If LSubClose > 0 Then
               Begin
               LAngleEnd := LAngleIdx + 7 + LSubClose - 1;
               LAngleStr := Trim(Copy(LBlockDSL, LAngleIdx + 7, LAngleEnd - LAngleIdx - 7));
               LWizard.FIconAngle := StrToFloatDef(LAngleStr, 0);
               End;
            End;

         // 5. Extract Flips
         LWizard.FFlipHor := Pos('.fliphorizontal', LLowerDSL) > 0;
         LWizard.FFlipVert := Pos('.flipvertical', LLowerDSL) > 0;
         If (Pos('ifhorizontal', LLowerDSL) > 0) Or (Pos('ifboth', LLowerDSL) > 0) Then
            LWizard.FFlipHor := True;
         If (Pos('ifvertical', LLowerDSL) > 0) Or (Pos('ifboth', LLowerDSL) > 0) Then
            LWizard.FFlipVert := True;

         LStrokeIdx := Pos('.thickness(', LLowerDSL);
         LTokenLen := Length('.thickness(');
         If LStrokeIdx = 0 Then
            Begin
            LStrokeIdx := Pos('.strokewidth(', LLowerDSL);
            LTokenLen := Length('.strokewidth(');
            End;
         If LStrokeIdx > 0 Then
            Begin
            LSubDSL := Copy(LLowerDSL, LStrokeIdx + LTokenLen, MaxInt);
            LSubClose := Pos(')', LSubDSL);
            If LSubClose > 0 Then
               Begin
               LStrokeEnd := LStrokeIdx + LTokenLen + LSubClose - 1;
               LStrokeStr := Trim(Copy(LBlockDSL, LStrokeIdx + LTokenLen, LStrokeEnd - LStrokeIdx - LTokenLen));
               LWizard.FThickness := StrToFloatDef(LStrokeStr, LWizard.FThickness);
               End;
            End;

         LStrokeColorIdx := Pos('.strokecolor(', LLowerDSL);
         If LStrokeColorIdx > 0 Then
            Begin
            LSubDSL := Copy(LLowerDSL, LStrokeColorIdx + 13, MaxInt);
            LSubClose := Pos(')', LSubDSL);
            If LSubClose > 0 Then
               Begin
               LStrokeColorEnd := LStrokeColorIdx + 13 + LSubClose - 1;
               LStrokeColorStr := Trim(Copy(LBlockDSL, LStrokeColorIdx + 13, LStrokeColorEnd - LStrokeColorIdx - 13));
               LColorVal := TAlphaColors.Null;
               Try
                  If LStrokeColorStr.StartsWith('$') Or LStrokeColorStr.StartsWith('0x') Then
                     LColorVal := TAlphaColor(StrToInt64Def(LStrokeColorStr, Int64(TAlphaColors.Null)))
                  Else If LStrokeColorStr.StartsWith('talphacolors.', True) Then
                     LColorVal := StringToAlphaColor(LStrokeColorStr)
                  Else
                     LColorVal := StringToAlphaColor('talphacolors.' + LStrokeColorStr);
               Except
                  LColorVal := TAlphaColors.Null;
                  End;
               LWizard.FStrokeColor := LColorVal;
               LWizard.FStrokeColorSet := LColorVal <> TAlphaColors.Null;
               End;
            End;
         End;

      LWizard.ShowModal;
      If LWizard.Ok And (Not LWizard.DSLString.IsEmpty) Then
         Begin
         If (LIconRow > 0) And (LDoneRow > 0) Then
            Begin
            LDeleteCount := 0;
            LIconStartIdx := 0;
            For LScanRow := LIconRow To LDoneRow Do
               Begin
               LPos.Save;
               Try
                  LPos.Move(LScanRow, 1);
                  LText := LPos.Read(1000);
               Finally
                  LPos.Restore;
                  End;

               LBreakPos := Pos(#13, LText);
               If LBreakPos > 0 Then
                  LActualLineLength := LBreakPos
               Else
                  Begin
                  LBreakPos := Pos(#10, LText);
                  If LBreakPos > 0 Then
                     LActualLineLength := LBreakPos
                  Else
                     LActualLineLength := Length(LText);
                  End;

               LStartCol := 1;
               If LScanRow = LIconRow Then
                  Begin
                  LStartCol := LIconCol;
                  LIconStartIdx := LStartCol;
                  End;

               LEndCol := LActualLineLength;
               If LScanRow = LDoneRow Then
                  Begin
                  LEndCol := LDoneCol + 4;
                  End;

               LDeleteCount := LDeleteCount + (LEndCol - LStartCol + 1);
               End;

            If LIconRow < LDoneRow Then
               Begin
               LPos.Save;
               Try
                  LPos.Move(LIconRow + 1, 1);
                  LText := LPos.Read(1000);
               Finally
                  LPos.Restore;
                  End;

               LMethodIndent := '';
               For I := 1 To Length(LText) Do
                  Begin
                  If LText[I] In [' ', #9] Then
                     LMethodIndent := LMethodIndent + LText[I]
                  Else
                     Break;
                  End;

               If LMethodIndent.IsEmpty Then
                  Begin
                  LPos.Save;
                  Try
                     LPos.Move(LIconRow, 1);
                     LText := LPos.Read(1000);
                  Finally
                     LPos.Restore;
                     End;
                  LMethodIndent := Copy(LText, 1, LIconStartIdx - 1) + '   ';
                  End;
               
               If LPrefixIconBlock Then
                  LFormattedDSL := '.PrefixIcon' + sLineBreak
               Else
                  LFormattedDSL := '.Icon' + sLineBreak;

               For LCall In LWizard.IconMethodCalls Do
                  LFormattedDSL := LFormattedDSL + LMethodIndent + LCall + sLineBreak;

               LFormattedDSL := LFormattedDSL + LMethodIndent + '.Done';
               End
            Else
               LFormattedDSL := LWizard.DSLString;

            LPos.Save;
            Try
               LPos.Move(LIconRow, LIconStartIdx);
               LPos.Delete(LDeleteCount);
               LPos.InsertText(LFormattedDSL);
            Finally
               LPos.Restore;
               End;
            End
         Else
            LEditBuffer.EditPosition.InsertText(LWizard.DSLString);
         End;
   Finally
      LWizard.Free;
      End;
End;

function TNeoUIKeyboardBinding.GetBindingType: TBindingType;
begin
Result := btPartial;
end;

function TNeoUIKeyboardBinding.GetDisplayName: string;
begin
Result := 'NeoUI Insert Icon Snippet';
end;

function TNeoUIKeyboardBinding.GetName: string;
begin
  Result := 'NeoUI.IconInsert';
end;

end.
