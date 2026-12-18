unit NeoUI.IDE.Span;

{ Leitura e troca de um trecho do editor. Usado pelos wizards de margem, raio e dialogo. }

interface

uses
  ToolsAPI;

function NeoUIMatchToken(const AText: string; AIndex: Integer; const AToken: string): Boolean;
procedure NeoUIReadRawLine(const APos: IOTAEditPosition; ARow: Integer; out ARaw: string;
  out AActual: Integer);
function NeoUILineContent(const ARaw: string): string;
function NeoUILeadingWhitespace(const AText: string): string;
function NeoUIBlockIndent(const APos: IOTAEditPosition; AStartRow, AEndRow: Integer): string;
function NeoUICaretInside(ARow, ACol, ARow1, ACol1, ARow2, ACol2: Integer): Boolean;
function NeoUIFindCallEnd(const APos: IOTAEditPosition; ATokenRow, ATokenCol, ATokenLen: Integer;
  out AEndRow, AEndCol: Integer): Boolean;
procedure NeoUIExtractSpan(const APos: IOTAEditPosition; ARow1, ACol1, ARow2, ACol2: Integer;
  out ABlock: string);
procedure NeoUIReplaceSpan(const APos: IOTAEditPosition; ARow1, ACol1, ARow2, ACol2: Integer;
  const ANew: string);

implementation

uses
  System.SysUtils;

function NeoUIMatchToken(const AText: string; AIndex: Integer; const AToken: string): Boolean;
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

procedure NeoUIReadRawLine(const APos: IOTAEditPosition; ARow: Integer; out ARaw: string;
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
    ARaw := APos.Read(4000);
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

function NeoUILineContent(const ARaw: string): string;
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

function NeoUILeadingWhitespace(const AText: string): string;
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

function NeoUIBlockIndent(const APos: IOTAEditPosition; AStartRow, AEndRow: Integer): string;
var
  LRaw: string;
  LActual: Integer;
begin
  Result := '';
  if AEndRow <= AStartRow then
    Exit;
  NeoUIReadRawLine(APos, AStartRow + 1, LRaw, LActual);
  Result := NeoUILeadingWhitespace(NeoUILineContent(LRaw));
  if Result <> '' then
    Exit;
  NeoUIReadRawLine(APos, AStartRow, LRaw, LActual);
  Result := NeoUILeadingWhitespace(NeoUILineContent(LRaw)) + '   ';
end;

function NeoUICaretInside(ARow, ACol, ARow1, ACol1, ARow2, ACol2: Integer): Boolean;
begin
  Result := ((ARow > ARow1) or ((ARow = ARow1) and (ACol >= ACol1))) and
    ((ARow < ARow2) or ((ARow = ARow2) and (ACol <= ACol2 + 1)));
end;

function NeoUIFindCallEnd(const APos: IOTAEditPosition; ATokenRow, ATokenCol, ATokenLen: Integer;
  out AEndRow, AEndCol: Integer): Boolean;
var
  LRow, I, LFrom, LActual, LDepth: Integer;
  LRaw, LLine: string;
  LSeenParen, LInStr: Boolean;
begin
  AEndRow := ATokenRow;
  AEndCol := ATokenCol + ATokenLen - 1;
  Result := True;
  LSeenParen := False;
  LInStr := False;
  LDepth := 0;
  for LRow := ATokenRow to ATokenRow + 12 do
  begin
    NeoUIReadRawLine(APos, LRow, LRaw, LActual);
    LLine := NeoUILineContent(LRaw);
    LFrom := 1;
    if LRow = ATokenRow then
      LFrom := ATokenCol + ATokenLen;
    I := LFrom;
    while I <= Length(LLine) do
    begin
      if LInStr then
      begin
        if LLine[I] = '''' then
        begin
          if (I < Length(LLine)) and (LLine[I + 1] = '''') then
            Inc(I)
          else
            LInStr := False;
        end;
      end
      else if LLine[I] = '''' then
        LInStr := True
      else if not LSeenParen then
      begin
        if LLine[I] > ' ' then
        begin
          if LLine[I] <> '(' then
            Exit;
          LSeenParen := True;
          LDepth := 1;
        end;
      end
      else if LLine[I] = '(' then
        Inc(LDepth)
      else if LLine[I] = ')' then
      begin
        Dec(LDepth);
        if LDepth = 0 then
        begin
          AEndRow := LRow;
          AEndCol := I;
          Exit;
        end;
      end;
      Inc(I);
    end;
    if not LSeenParen then
      Exit;
  end;
end;

procedure NeoUIExtractSpan(const APos: IOTAEditPosition; ARow1, ACol1, ARow2, ACol2: Integer;
  out ABlock: string);
var
  LRow, LFrom, LMax, LActual: Integer;
  LRaw, LLine: string;
begin
  ABlock := '';
  for LRow := ARow1 to ARow2 do
  begin
    NeoUIReadRawLine(APos, LRow, LRaw, LActual);
    LLine := NeoUILineContent(LRaw);
    LFrom := 1;
    LMax := Length(LLine);
    if LRow = ARow1 then
      LFrom := ACol1;
    if LRow = ARow2 then
    begin
      LMax := ACol2;
      if LMax > Length(LLine) then
        LMax := Length(LLine);
    end;
    if LFrom <= LMax then
      ABlock := ABlock + Copy(LLine, LFrom, LMax - LFrom + 1);
    if LRow < ARow2 then
      ABlock := ABlock + ' ';
  end;
end;

procedure NeoUIReplaceSpan(const APos: IOTAEditPosition; ARow1, ACol1, ARow2, ACol2: Integer;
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
    NeoUIReadRawLine(APos, LRow, LRaw, LActual);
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

end.
