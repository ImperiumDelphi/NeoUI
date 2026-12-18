unit NeoUI.IDE.FontExpert;

{ Ctrl+Shift+I dentro de .Font abre o wizard de fonte.
  Fora desse bloco o binding devolve krUnhandled e o wizard de ícone segue. }

interface

procedure RegisterFontExpert;
procedure UnregisterFontExpert;

implementation

uses
  System.SysUtils,
  System.UITypes,
  System.Classes,
  Vcl.Menus,
  ToolsAPI,
  NeoUI.Font.Wizard;

type
  TNeoUIFontKeyBinding = class(TNotifierObject, IOTAKeyboardBinding)
  public
    procedure BindKeyboard(const BindingServices: IOTAKeyBindingServices);
    procedure ExecuteFont(const Context: IOTAKeyContext; KeyCode: TShortcut;
      var BindingResult: TKeyBindingResult);
    function GetBindingType: TBindingType;
    function GetDisplayName: string;
    function GetName: string;
  end;

var
  GFontKeyBinding: TNeoUIFontKeyBinding;
  GFontKeyBindingIndex: Integer = -1;

function IsPascalSource(const AFileName: string): Boolean;
var
  LExt: string;
begin
  LExt := LowerCase(ExtractFileExt(AFileName));
  Result := (LExt = '.pas') or (LExt = '.dpr');
end;

function MatchToken(const AText: string; AIndex: Integer; const AToken: string): Boolean;
var
  LNext: Integer;
begin
  Result := (AIndex >= 1) and (AIndex + Length(AToken) - 1 <= Length(AText)) and
    SameText(Copy(AText, AIndex, Length(AToken)), AToken);
  if not Result then
    Exit;
  LNext := AIndex + Length(AToken);
  if (LNext <= Length(AText)) and CharInSet(AText[LNext], ['A'..'Z', 'a'..'z', '0'..'9', '_']) then
    Result := False;
end;

procedure ReadRawLine(const APos: IOTAEditPosition; ARow: Integer; out ARaw: string;
  out AActual: Integer);
var
  LBreak: Integer;
begin
  ARaw := '';
  AActual := 0;
  if APos = nil then
    Exit;
  APos.Save;
  try
    if not APos.Move(ARow, 1) then
      Exit;
    ARaw := APos.Read(2000);
  finally
    APos.Restore;
  end;
  LBreak := Pos(#13, ARaw);
  if LBreak = 0 then
    LBreak := Pos(#10, ARaw);
  if LBreak > 0 then
    AActual := LBreak
  else
    AActual := Length(ARaw);
end;

function LineContent(const ARaw: string): string;
var
  LBreak: Integer;
begin
  Result := ARaw;
  LBreak := Pos(#13, Result);
  if LBreak = 0 then
    LBreak := Pos(#10, Result);
  if LBreak > 0 then
    Result := Copy(Result, 1, LBreak - 1);
end;

function LeadingWhitespace(const AText: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(AText) do
    if CharInSet(AText[I], [' ', #9]) then
      Result := Result + AText[I]
    else
      Break;
end;

function NotAfter(ARow, ACol, AEndRow, AEndCol: Integer): Boolean;
begin
  Result := (ARow < AEndRow) or ((ARow = AEndRow) and (ACol <= AEndCol));
end;

function FindFontBlock(const APos: IOTAEditPosition; ARow, ACol: Integer;
  out AFontRow, AFontCol, AEndRow, AEndCol: Integer; out ABlock: string): Boolean;
var
  LMin, LScan, I, LMaxCol, LFrom, LDoneRow, LDoneCol, LActual: Integer;
  LRaw, LLine: string;
  LHasDone: Boolean;
begin
  Result := False;
  AFontRow := 0;
  AFontCol := 0;
  AEndRow := 0;
  AEndCol := 0;
  ABlock := '';
  if APos = nil then
    Exit;

  LMin := ARow - 12;
  if LMin < 1 then
    LMin := 1;

  for LScan := ARow downto LMin do
  begin
    ReadRawLine(APos, LScan, LRaw, LActual);
    LLine := LineContent(LRaw);
    LMaxCol := Length(LLine);
    if LScan = ARow then
    begin
      if ACol < LMaxCol then
        LMaxCol := ACol;
    end;
    for I := LMaxCol downto 1 do
      if MatchToken(LLine, I, '.font') then
      begin
        AFontRow := LScan;
        AFontCol := I;
        Break;
      end;
    if AFontRow > 0 then
      Break;
  end;
  if AFontRow = 0 then
    Exit;

  LHasDone := False;
  LDoneRow := 0;
  LDoneCol := 0;
  for LScan := AFontRow to AFontRow + 12 do
  begin
    ReadRawLine(APos, LScan, LRaw, LActual);
    LLine := LineContent(LRaw);
    LFrom := 1;
    if LScan = AFontRow then
      LFrom := AFontCol + Length('.font');
    I := LFrom;
    while I <= Length(LLine) do
    begin
      if MatchToken(LLine, I, '.done') then
      begin
        LHasDone := True;
        LDoneRow := LScan;
        LDoneCol := I;
        Break;
      end;
      Inc(I);
    end;
    if LHasDone then
      Break;
  end;

  if LHasDone then
  begin
    if not NotAfter(ARow, ACol, LDoneRow, LDoneCol + 4) then
      Exit;
    AEndRow := LDoneRow;
    AEndCol := LDoneCol + 4;
  end
  else
  begin
    if ARow > AFontRow + 12 then
      Exit;
    AEndRow := ARow;
    AEndCol := ACol - 1;
    if (AEndRow = AFontRow) and (AEndCol < AFontCol + 4) then
      AEndCol := AFontCol + 4;
    if AEndCol < 1 then
    begin
      Dec(AEndRow);
      if AEndRow < AFontRow then
        Exit;
      ReadRawLine(APos, AEndRow, LRaw, LActual);
      AEndCol := LActual;
    end;
  end;

  if (AEndRow < AFontRow) or ((AEndRow = AFontRow) and (AEndCol < AFontCol)) then
    Exit;

  for LScan := AFontRow to AEndRow do
  begin
    ReadRawLine(APos, LScan, LRaw, LActual);
    LLine := LineContent(LRaw);
    LFrom := 1;
    LMaxCol := Length(LLine);
    if LScan = AFontRow then
      LFrom := AFontCol;
    if LScan = AEndRow then
    begin
      LMaxCol := AEndCol;
      if LMaxCol > Length(LLine) then
        LMaxCol := Length(LLine);
    end;
    if LFrom <= LMaxCol then
      ABlock := ABlock + Copy(LLine, LFrom, LMaxCol - LFrom + 1);
    if LScan < AEndRow then
      ABlock := ABlock + ' ';
  end;
  Result := True;
end;

function BlockIndent(const APos: IOTAEditPosition; AFontRow, AEndRow: Integer): string;
var
  LRaw, LLine: string;
  LActual: Integer;
begin
  Result := '';
  if AEndRow <= AFontRow then
    Exit;
  ReadRawLine(APos, AFontRow + 1, LRaw, LActual);
  Result := LeadingWhitespace(LineContent(LRaw));
  if Result <> '' then
    Exit;
  ReadRawLine(APos, AFontRow, LRaw, LActual);
  Result := LeadingWhitespace(LineContent(LRaw)) + '   ';
end;

procedure ReplaceSpan(const APos: IOTAEditPosition; ARow1, ACol1, ARow2, ACol2: Integer;
  const ANew: string);
var
  LCount, LRow, LStart, LEnd, LActual: Integer;
  LRaw: string;
begin
  if (ARow2 < ARow1) or ((ARow2 = ARow1) and (ACol2 < ACol1)) then
    Exit;
  LCount := 0;
  for LRow := ARow1 to ARow2 do
  begin
    ReadRawLine(APos, LRow, LRaw, LActual);
    LStart := 1;
    if LRow = ARow1 then
      LStart := ACol1;
    LEnd := LActual;
    if LRow = ARow2 then
      LEnd := ACol2;
    if (LActual > 0) and (LEnd > LActual) then
      LEnd := LActual;
    if LEnd >= LStart then
      Inc(LCount, LEnd - LStart + 1);
  end;
  APos.Save;
  try
    if not APos.Move(ARow1, ACol1) then
      Exit;
    if LCount > 0 then
      APos.Delete(LCount);
    APos.InsertText(ANew);
  finally
    APos.Restore;
  end;
end;

procedure TNeoUIFontKeyBinding.BindKeyboard(const BindingServices: IOTAKeyBindingServices);
begin
  BindingServices.AddKeyBinding([ShortCut(Ord('I'), [ssCtrl, ssShift])], ExecuteFont, nil);
end;

procedure TNeoUIFontKeyBinding.ExecuteFont(const Context: IOTAKeyContext; KeyCode: TShortcut;
  var BindingResult: TKeyBindingResult);
var
  LBuffer: IOTAEditBuffer;
  LPos: IOTAEditPosition;
  LWizard: TNeoFontWizard;
  LBlock, LIndent: string;
  LFontRow, LFontCol, LEndRow, LEndCol: Integer;
begin
  BindingResult := krUnhandled;
  if (Context = nil) or (Context.EditBuffer = nil) then
    Exit;
  LBuffer := Context.EditBuffer;
  if not IsPascalSource(LBuffer.FileName) then
    Exit;
  LPos := LBuffer.EditPosition;
  if LPos = nil then
    Exit;
  if not FindFontBlock(LPos, LPos.Row, LPos.Column, LFontRow, LFontCol, LEndRow, LEndCol, LBlock) then
    Exit;

  BindingResult := krHandled;
  LIndent := BlockIndent(LPos, LFontRow, LEndRow);
  LWizard := TNeoFontWizard.CreateNew(nil);
  try
    LWizard.LoadBlock(LBlock);
    LWizard.UseLayout(LEndRow > LFontRow, LIndent);
    LWizard.BuildUI;
    LWizard.ShowModal;
    if LWizard.Ok and (LWizard.Chain <> '') then
      ReplaceSpan(LPos, LFontRow, LFontCol, LEndRow, LEndCol, LWizard.Chain);
  finally
    LWizard.Free;
  end;
end;

function TNeoUIFontKeyBinding.GetBindingType: TBindingType;
begin
  Result := btPartial;
end;

function TNeoUIFontKeyBinding.GetDisplayName: string;
begin
  Result := 'NeoUI Font Wizard';
end;

function TNeoUIFontKeyBinding.GetName: string;
begin
  Result := 'NeoUI.FontWizard';
end;

procedure RegisterFontExpert;
var
  LKeyboard: IOTAKeyboardServices;
begin
  if GFontKeyBindingIndex >= 0 then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if GFontKeyBinding = nil then
    GFontKeyBinding := TNeoUIFontKeyBinding.Create;
  if Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    GFontKeyBindingIndex := LKeyboard.AddKeyboardBinding(GFontKeyBinding);
end;

procedure UnregisterFontExpert;
var
  LKeyboard: IOTAKeyboardServices;
begin
  if (GFontKeyBindingIndex >= 0) and (BorlandIDEServices <> nil) and
     Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    LKeyboard.RemoveKeyboardBinding(GFontKeyBindingIndex);
  GFontKeyBindingIndex := -1;
  GFontKeyBinding := nil;
end;

end.
