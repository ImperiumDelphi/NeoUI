unit NeoUI.IDE.TextExpert;

{ Ctrl+Shift+I dentro de .Text abre o wizard do bloco de texto.
  Dentro de .Font o expert de fonte, registrado antes, fica com a tecla.
  Fora dos dois o binding devolve krUnhandled. }

interface

procedure RegisterTextExpert;
procedure UnregisterTextExpert;

implementation

uses
  System.SysUtils,
  System.Classes,
  Vcl.Menus,
  ToolsAPI,
  NeoUI.Text.Wizard;

type
  TNeoUITextKeyBinding = class(TNotifierObject, IOTAKeyboardBinding)
  public
    procedure BindKeyboard(const BindingServices: IOTAKeyBindingServices);
    procedure ExecuteText(const Context: IOTAKeyContext; KeyCode: TShortcut;
      var BindingResult: TKeyBindingResult);
    function GetBindingType: TBindingType;
    function GetDisplayName: string;
    function GetName: string;
  end;

var
  GTextKeyBinding: TNeoUITextKeyBinding;
  GTextKeyBindingIndex: Integer = -1;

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

function NextMeaning(const APos: IOTAEditPosition; ARow, ACol: Integer): string;
var
  LScan, LActual, LFrom: Integer;
  LRaw, LLine: string;
begin
  Result := '';
  LFrom := ACol;
  for LScan := ARow to ARow + 2 do
  begin
    ReadRawLine(APos, LScan, LRaw, LActual);
    LLine := LineContent(LRaw);
    if LScan = ARow then
    begin
      if LFrom <= Length(LLine) then
        Result := Result + Copy(LLine, LFrom, MaxInt)
    end
    else
      Result := Result + ' ' + LLine;
    if Length(Result) > 80 then
      Break;
  end;
  Result := TrimLeft(Result);
end;

function IsTextOpener(const APos: IOTAEditPosition; ARow, ACol: Integer): Boolean;
var
  LNext: string;
begin
  LNext := NextMeaning(APos, ARow, ACol + Length('.text'));
  if LNext = '' then
    Exit(True);
  if LNext[1] = '(' then
    Exit(False);
  Result := MatchToken(LNext, 1, '.font') or MatchToken(LNext, 1, '.align') or
    MatchToken(LNext, 1, '.trimming') or MatchToken(LNext, 1, '.wordwrap') or
    MatchToken(LNext, 1, '.maxlines') or MatchToken(LNext, 1, '.text') or
    MatchToken(LNext, 1, '.textlength') or MatchToken(LNext, 1, '.lengthadjust') or
    MatchToken(LNext, 1, '.done');
end;

function FindTextEnd(const APos: IOTAEditPosition; ARow, ACol: Integer;
  out AEndRow, AEndCol: Integer): Boolean;
var
  LScan, I, LFrom, LActual, LDepth: Integer;
  LRaw, LLine: string;
begin
  Result := False;
  AEndRow := 0;
  AEndCol := 0;
  LDepth := 1;
  for LScan := ARow to ARow + 16 do
  begin
    ReadRawLine(APos, LScan, LRaw, LActual);
    LLine := LineContent(LRaw);
    LFrom := 1;
    if LScan = ARow then
      LFrom := ACol + Length('.text');
    I := LFrom;
    while I <= Length(LLine) do
    begin
      if (LDepth = 1) and MatchToken(LLine, I, '.font') then
        Inc(LDepth)
      else if MatchToken(LLine, I, '.done') then
      begin
        Dec(LDepth);
        if LDepth = 0 then
        begin
          AEndRow := LScan;
          AEndCol := I + 4;
          Exit(True);
        end;
      end;
      Inc(I);
    end;
  end;
end;

function FindTextBlock(const APos: IOTAEditPosition; ARow, ACol: Integer;
  out ATextRow, ATextCol, AEndRow, AEndCol: Integer; out ABlock: string): Boolean;
var
  LMin, LScan, I, LMaxCol, LFrom, LActual: Integer;
  LRaw, LLine: string;
  LHasDone: Boolean;
begin
  Result := False;
  ATextRow := 0;
  ATextCol := 0;
  AEndRow := 0;
  AEndCol := 0;
  ABlock := '';
  if APos = nil then
    Exit;

  LMin := ARow - 16;
  if LMin < 1 then
    LMin := 1;

  for LScan := ARow downto LMin do
  begin
    ReadRawLine(APos, LScan, LRaw, LActual);
    LLine := LineContent(LRaw);
    LMaxCol := Length(LLine);
    if (LScan = ARow) and (ACol < LMaxCol) then
      LMaxCol := ACol;
    for I := LMaxCol downto 1 do
      if MatchToken(LLine, I, '.text') and IsTextOpener(APos, LScan, I) then
      begin
        ATextRow := LScan;
        ATextCol := I;
        Break;
      end;
    if ATextRow > 0 then
      Break;
  end;
  if ATextRow = 0 then
    Exit;

  LHasDone := FindTextEnd(APos, ATextRow, ATextCol, AEndRow, AEndCol);
  if LHasDone then
  begin
    if not NotAfter(ARow, ACol, AEndRow, AEndCol) then
      Exit;
  end
  else
  begin
    if ARow > ATextRow + 16 then
      Exit;
    AEndRow := ARow;
    AEndCol := ACol - 1;
    if (AEndRow = ATextRow) and (AEndCol < ATextCol + 4) then
      AEndCol := ATextCol + 4;
    if AEndCol < 1 then
    begin
      Dec(AEndRow);
      if AEndRow < ATextRow then
        Exit;
      ReadRawLine(APos, AEndRow, LRaw, LActual);
      AEndCol := LActual;
    end;
  end;

  if (AEndRow < ATextRow) or ((AEndRow = ATextRow) and (AEndCol < ATextCol)) then
    Exit;

  for LScan := ATextRow to AEndRow do
  begin
    ReadRawLine(APos, LScan, LRaw, LActual);
    LLine := LineContent(LRaw);
    LFrom := 1;
    LMaxCol := Length(LLine);
    if LScan = ATextRow then
      LFrom := ATextCol;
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

function BlockIndent(const APos: IOTAEditPosition; AStartRow, AEndRow: Integer): string;
var
  LRaw, LLine: string;
  LActual: Integer;
begin
  Result := '';
  if AEndRow <= AStartRow then
    Exit;
  ReadRawLine(APos, AStartRow + 1, LRaw, LActual);
  Result := LeadingWhitespace(LineContent(LRaw));
  if Result <> '' then
    Exit;
  ReadRawLine(APos, AStartRow, LRaw, LActual);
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

procedure TNeoUITextKeyBinding.BindKeyboard(const BindingServices: IOTAKeyBindingServices);
begin
  BindingServices.AddKeyBinding([ShortCut(Ord('I'), [ssCtrl, ssShift])], ExecuteText, nil);
end;

procedure TNeoUITextKeyBinding.ExecuteText(const Context: IOTAKeyContext; KeyCode: TShortcut;
  var BindingResult: TKeyBindingResult);
var
  LBuffer: IOTAEditBuffer;
  LPos: IOTAEditPosition;
  LWizard: TNeoTextWizard;
  LBlock, LIndent: string;
  LRow, LCol, LEndRow, LEndCol: Integer;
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
  if not FindTextBlock(LPos, LPos.Row, LPos.Column, LRow, LCol, LEndRow, LEndCol, LBlock) then
    Exit;

  BindingResult := krHandled;
  LIndent := BlockIndent(LPos, LRow, LEndRow);
  LWizard := TNeoTextWizard.CreateNew(nil);
  try
    LWizard.LoadBlock(LBlock);
    LWizard.UseLayout(LEndRow > LRow, LIndent);
    LWizard.BuildUI;
    LWizard.ShowModal;
    if LWizard.Ok and (LWizard.Chain <> '') then
      ReplaceSpan(LPos, LRow, LCol, LEndRow, LEndCol, LWizard.Chain);
  finally
    LWizard.Free;
  end;
end;

function TNeoUITextKeyBinding.GetBindingType: TBindingType;
begin
  Result := btPartial;
end;

function TNeoUITextKeyBinding.GetDisplayName: string;
begin
  Result := 'NeoUI Text Wizard';
end;

function TNeoUITextKeyBinding.GetName: string;
begin
  Result := 'NeoUI.TextWizard';
end;

procedure RegisterTextExpert;
var
  LKeyboard: IOTAKeyboardServices;
begin
  if GTextKeyBindingIndex >= 0 then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if GTextKeyBinding = nil then
    GTextKeyBinding := TNeoUITextKeyBinding.Create;
  if Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    GTextKeyBindingIndex := LKeyboard.AddKeyboardBinding(GTextKeyBinding);
end;

procedure UnregisterTextExpert;
var
  LKeyboard: IOTAKeyboardServices;
begin
  if (GTextKeyBindingIndex >= 0) and (BorlandIDEServices <> nil) and
     Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    LKeyboard.RemoveKeyboardBinding(GTextKeyBindingIndex);
  GTextKeyBindingIndex := -1;
  GTextKeyBinding := nil;
end;

end.
