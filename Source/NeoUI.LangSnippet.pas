unit NeoUI.LangSnippet;

{ Leitura e gravacao de .Text('...'), .Text(L(...)) e .Text([L(...), L(...)]).
  O mesmo formato vale para Title, TextButton, OkButton e CancelButton. }

interface

type
  TNeoLangSnippet = record
    Ident: string;
    Custom: string;
    Text: string;
    Plain: Boolean;
  end;

function NeoLangIdentCount: Integer;
function NeoLangIdent(AIndex: Integer): string;
function NeoLangCanonical(const ACode: string): string;
function NeoParseLangArgument(const AArg: string): TArray<TNeoLangSnippet>;
function NeoEmitLangCall(const AMethod: string; const AItems: TArray<TNeoLangSnippet>): string;
function NeoLangHasText(const AItems: TArray<TNeoLangSnippet>): Boolean;
function NeoLangTextAt(const AItems: TArray<TNeoLangSnippet>; AIndex: Integer): string;

implementation

uses
  System.SysUtils;

const
  cLangIdents: array[0..21] of string = (
    'pt_', 'en_', 'es_', 'fr_', 'it_', 'de_', 'ja_', 'zh_',
    'pt_br', 'pt_pt', 'en_us', 'en_gb', 'en_ca', 'en_au',
    'es_es', 'es_mx', 'es_ar', 'es_co', 'fr_fr', 'fr_ca', 'it_it', 'de_de');

function NeoLangIdentCount: Integer;
begin
  Result := Length(cLangIdents);
end;

function NeoLangIdent(AIndex: Integer): string;
begin
  Result := '';
  if (AIndex >= 0) and (AIndex <= High(cLangIdents)) then
    Result := cLangIdents[AIndex];
end;

function NeoLangCanonical(const ACode: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(cLangIdents) do
    if SameText(ACode, cLangIdents[I]) then
      Exit(cLangIdents[I]);
end;

function SkipSpace(const AText: string; AIndex: Integer): Integer;
begin
  Result := AIndex;
  while (Result <= Length(AText)) and (AText[Result] <= ' ') do
    Inc(Result);
end;

function ReadIdent(const AText: string; var AIndex: Integer): string;
begin
  AIndex := SkipSpace(AText, AIndex);
  Result := '';
  while (AIndex <= Length(AText)) and CharInSet(AText[AIndex], ['A'..'Z', 'a'..'z', '0'..'9', '_']) do
  begin
    Result := Result + AText[AIndex];
    Inc(AIndex);
  end;
end;

function ReadPascalString(const AText: string; var AIndex: Integer): string;
begin
  Result := '';
  if (AIndex > Length(AText)) or (AText[AIndex] <> '''') then
    Exit;
  Inc(AIndex);
  while AIndex <= Length(AText) do
  begin
    if AText[AIndex] = '''' then
    begin
      if (AIndex < Length(AText)) and (AText[AIndex + 1] = '''') then
      begin
        Result := Result + '''';
        Inc(AIndex, 2);
      end
      else
      begin
        Inc(AIndex);
        Break;
      end;
    end
    else
    begin
      Result := Result + AText[AIndex];
      Inc(AIndex);
    end;
  end;
end;

function PascalString(const AText: string): string;
begin
  Result := '''' + StringReplace(AText, '''', '''''', [rfReplaceAll]) + '''';
end;

function ReadLCall(const AText: string; var AIndex: Integer; out AItem: TNeoLangSnippet): Boolean;
var
  LName: string;
begin
  Result := False;
  AItem := Default(TNeoLangSnippet);
  LName := ReadIdent(AText, AIndex);
  if not SameText(LName, 'L') then
    Exit;
  AIndex := SkipSpace(AText, AIndex);
  if (AIndex > Length(AText)) or (AText[AIndex] <> '(') then
    Exit;
  Inc(AIndex);
  LName := ReadIdent(AText, AIndex);
  if SameText(LName, 'NeoLangCustom') then
  begin
    AIndex := SkipSpace(AText, AIndex);
    if (AIndex > Length(AText)) or (AText[AIndex] <> '(') then
      Exit;
    Inc(AIndex);
    AIndex := SkipSpace(AText, AIndex);
    AItem.Custom := ReadPascalString(AText, AIndex);
    AIndex := SkipSpace(AText, AIndex);
    if (AIndex <= Length(AText)) and (AText[AIndex] = ')') then
      Inc(AIndex);
  end
  else
    AItem.Ident := NeoLangCanonical(LName);
  if AItem.Ident = '' then
    AItem.Ident := LName;
  if AItem.Custom <> '' then
    AItem.Ident := '';
  AIndex := SkipSpace(AText, AIndex);
  if (AIndex > Length(AText)) or (AText[AIndex] <> ',') then
    Exit;
  Inc(AIndex);
  AIndex := SkipSpace(AText, AIndex);
  AItem.Text := ReadPascalString(AText, AIndex);
  AIndex := SkipSpace(AText, AIndex);
  if (AIndex <= Length(AText)) and (AText[AIndex] = ')') then
    Inc(AIndex);
  AItem.Plain := False;
  Result := True;
end;

procedure Push(var AItems: TArray<TNeoLangSnippet>; const AItem: TNeoLangSnippet);
begin
  AItems := AItems + [AItem];
end;

function NeoParseLangArgument(const AArg: string): TArray<TNeoLangSnippet>;
var
  I: Integer;
  LItem: TNeoLangSnippet;
begin
  Result := nil;
  I := SkipSpace(AArg, 1);
  if I > Length(AArg) then
    Exit;
  if AArg[I] = '''' then
  begin
    LItem := Default(TNeoLangSnippet);
    LItem.Plain := True;
    LItem.Text := ReadPascalString(AArg, I);
    Push(Result, LItem);
    Exit;
  end;
  if AArg[I] = '[' then
  begin
    Inc(I);
    while I <= Length(AArg) do
    begin
      I := SkipSpace(AArg, I);
      if (I <= Length(AArg)) and (AArg[I] = ']') then
        Break;
      if not ReadLCall(AArg, I, LItem) then
        Break;
      Push(Result, LItem);
      I := SkipSpace(AArg, I);
      if (I <= Length(AArg)) and (AArg[I] = ',') then
        Inc(I);
    end;
    Exit;
  end;
  if ReadLCall(AArg, I, LItem) then
    Push(Result, LItem);
end;

function LangExpr(const AItem: TNeoLangSnippet): string;
var
  LIdent: string;
begin
  if AItem.Custom <> '' then
    Exit('L(NeoLangCustom(' + PascalString(AItem.Custom) + '), ' + PascalString(AItem.Text) + ')');
  LIdent := NeoLangCanonical(AItem.Ident);
  if LIdent = '' then
    LIdent := AItem.Ident;
  if LIdent = '' then
    LIdent := 'pt_';
  Result := 'L(' + LIdent + ', ' + PascalString(AItem.Text) + ')';
end;

function NeoEmitLangCall(const AMethod: string; const AItems: TArray<TNeoLangSnippet>): string;
var
  LLive: TArray<TNeoLangSnippet>;
  I: Integer;
  LBody: string;
  LAnyLang: Boolean;
begin
  Result := '';
  LLive := nil;
  for I := 0 to High(AItems) do
    if AItems[I].Text <> '' then
      LLive := LLive + [AItems[I]];
  if Length(LLive) = 0 then
    Exit;
  if Length(LLive) = 1 then
  begin
    if LLive[0].Plain or ((LLive[0].Ident = '') and (LLive[0].Custom = '')) then
      Result := '.' + AMethod + '(' + PascalString(LLive[0].Text) + ')'
    else
      Result := '.' + AMethod + '(' + LangExpr(LLive[0]) + ')';
    Exit;
  end;
  LAnyLang := False;
  for I := 0 to High(LLive) do
    if not LLive[I].Plain and ((LLive[I].Ident <> '') or (LLive[I].Custom <> '')) then
      LAnyLang := True;
  if not LAnyLang then
  begin
    Result := '.' + AMethod + '(' + PascalString(LLive[0].Text) + ')';
    Exit;
  end;
  LBody := '';
  for I := 0 to High(LLive) do
  begin
    if LBody <> '' then
      LBody := LBody + ', ';
    if LLive[I].Plain or ((LLive[I].Ident = '') and (LLive[I].Custom = '')) then
      LBody := LBody + 'L(pt_, ' + PascalString(LLive[I].Text) + ')'
    else
      LBody := LBody + LangExpr(LLive[I]);
  end;
  Result := '.' + AMethod + '([' + LBody + '])';
end;

function NeoLangHasText(const AItems: TArray<TNeoLangSnippet>): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(AItems) do
    if AItems[I].Text <> '' then
      Exit(True);
end;

function NeoLangTextAt(const AItems: TArray<TNeoLangSnippet>; AIndex: Integer): string;
begin
  Result := '';
  if (AIndex >= 0) and (AIndex <= High(AItems)) then
    Result := AItems[AIndex].Text;
end;

end.
