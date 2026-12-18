unit NeoUI.IDE.ColorDSL;

{ Contexto Ctrl+Espaço: cursor dentro dos () de um método que recebe TAlphaColor.
  O texto gravado no editor é sempre $AARRGGBB. }

interface

uses
  System.UITypes;

type
  TNeoNamedColor = record
    Name: string;
    Color: TAlphaColor;
  end;

function NeoUITryParseColorContext(const ATextBefore: string; out AMethod: string;
  out AArgIndex, ACharsBefore: Integer): Boolean;
function NeoUIColorArgTailLength(const ATextAfter: string): Integer;
function NeoUIAlphaColorLiteral(AColor: TAlphaColor): string;
function NeoUITryColorFromText(const AText: string; out AColor: TAlphaColor): Boolean;
function NeoUINamedColors: TArray<TNeoNamedColor>;

implementation

uses
  System.SysUtils,
  System.UIConsts;

var
  GNamedColors: TArray<TNeoNamedColor>;

function IdentBefore(const AText: string; AParen: Integer): string;
var
  J, K: Integer;
begin
  J := AParen - 1;
  while (J >= 1) and (AText[J] <= ' ') do
    Dec(J);
  K := J;
  while (K >= 1) and CharInSet(AText[K], ['A'..'Z', 'a'..'z', '0'..'9', '_']) do
    Dec(K);
  Result := Copy(AText, K + 1, J - K);
end;

function Listed(const AName: string; const AItems: array of string): Boolean;
var
  I: Integer;
begin
  for I := Low(AItems) to High(AItems) do
    if SameText(AName, AItems[I]) then
      Exit(True);
  Result := False;
end;

function ColorArgAllowed(const AMethod: string; AArgIndex: Integer): Boolean;
const
  cFirst: array[0..25] of string = (
    'color', 'bordercolor', 'strokecolor', 'selectcolor', 'fontcolor', 'textcolor',
    'colorfocus', 'colorunfocus', 'colorerror',
    'colorchecked', 'colorunchecked', 'colorthumb', 'sliderfillcolor',
    'bg', 'loadingcolor',
    'iconcolor', 'iconcolorselected', 'colorselected', 'dimmercolor',
    'waitcolor', 'primarycolor', 'indicatorcolor', 'trackcolor', 'thumbcolor',
    'activecolor', 'inactivecolor');
  cTwo: array[0..1] of string = ('gradientlinear', 'gradientradial');
begin
  if Listed(AMethod, cTwo) then
    Result := AArgIndex <= 1
  else if Listed(AMethod, cFirst) then
    Result := AArgIndex = 0
  else
    Result := False;
end;

function NeoUITryParseColorContext(const ATextBefore: string; out AMethod: string;
  out AArgIndex, ACharsBefore: Integer): Boolean;
var
  I, LDepth, LArg, LArgStart: Integer;
  LInStr: Boolean;
  LMethod: string;
  C: Char;
begin
  Result := False;
  AMethod := '';
  AArgIndex := 0;
  ACharsBefore := 0;
  LDepth := 0;
  LArg := 0;
  LArgStart := 1;
  LMethod := '';
  LInStr := False;
  I := 1;
  while I <= Length(ATextBefore) do
  begin
    C := ATextBefore[I];
    if LInStr then
    begin
      if C = '''' then
      begin
        if (I < Length(ATextBefore)) and (ATextBefore[I + 1] = '''') then
          Inc(I)
        else
          LInStr := False;
      end;
      Inc(I);
      Continue;
    end;
    if C = '''' then
      LInStr := True
    else if C = '(' then
    begin
      if LDepth = 0 then
      begin
        LMethod := IdentBefore(ATextBefore, I);
        LArg := 0;
        LArgStart := I + 1;
      end;
      Inc(LDepth);
    end
    else if C = ')' then
    begin
      if LDepth > 0 then
        Dec(LDepth);
    end
    else if (C = ',') and (LDepth = 1) then
    begin
      Inc(LArg);
      LArgStart := I + 1;
    end;
    Inc(I);
  end;
  if LDepth <> 1 then
    Exit;
  if not ColorArgAllowed(LMethod, LArg) then
    Exit;
  AMethod := LMethod;
  AArgIndex := LArg;
  ACharsBefore := Length(ATextBefore) - LArgStart + 1;
  if ACharsBefore < 0 then
    ACharsBefore := 0;
  Result := True;
end;

function NeoUIColorArgTailLength(const ATextAfter: string): Integer;
var
  I, LDepth: Integer;
  LInStr: Boolean;
  C: Char;
begin
  Result := 0;
  LDepth := 0;
  LInStr := False;
  I := 1;
  while I <= Length(ATextAfter) do
  begin
    C := ATextAfter[I];
    if LInStr then
    begin
      if C = '''' then
      begin
        if (I < Length(ATextAfter)) and (ATextAfter[I + 1] = '''') then
          Inc(I)
        else
          LInStr := False;
      end;
      Inc(I);
      Continue;
    end;
    if C = '''' then
      LInStr := True
    else if C = '(' then
      Inc(LDepth)
    else if (LDepth = 0) and ((C = ',') or (C = ')')) then
      Exit(I - 1)
    else if C = ')' then
    begin
      if LDepth = 0 then
        Exit(I - 1);
      Dec(LDepth);
    end;
    Inc(I);
  end;
end;

function NeoUIAlphaColorLiteral(AColor: TAlphaColor): string;
begin
  Result := '$' + UpperCase(IntToHex(AColor, 8));
end;

function NeoUINamedColors: TArray<TNeoNamedColor>;

  procedure Add(const AName: string; AColor: TAlphaColor);
  begin
    SetLength(GNamedColors, Length(GNamedColors) + 1);
    GNamedColors[High(GNamedColors)].Name := AName;
    GNamedColors[High(GNamedColors)].Color := AColor;
  end;

begin
  if Length(GNamedColors) = 0 then
  begin
    Add('Null', TAlphaColors.Null);
    Add('Black', TAlphaColors.Black);
    Add('White', TAlphaColors.White);
    Add('Red', TAlphaColors.Red);
    Add('Green', TAlphaColors.Green);
    Add('Blue', TAlphaColors.Blue);
    Add('Yellow', TAlphaColors.Yellow);
    Add('Orange', TAlphaColors.Orange);
    Add('Gray', TAlphaColors.Gray);
    Add('Aliceblue', TAlphaColors.Aliceblue);
    Add('Antiquewhite', TAlphaColors.Antiquewhite);
    Add('Aqua', TAlphaColors.Aqua);
    Add('Aquamarine', TAlphaColors.Aquamarine);
    Add('Azure', TAlphaColors.Azure);
    Add('Beige', TAlphaColors.Beige);
    Add('Bisque', TAlphaColors.Bisque);
    Add('Blanchedalmond', TAlphaColors.Blanchedalmond);
    Add('Blueviolet', TAlphaColors.Blueviolet);
    Add('Brown', TAlphaColors.Brown);
    Add('Burlywood', TAlphaColors.Burlywood);
    Add('Cadetblue', TAlphaColors.Cadetblue);
    Add('Chartreuse', TAlphaColors.Chartreuse);
    Add('Chocolate', TAlphaColors.Chocolate);
    Add('Coral', TAlphaColors.Coral);
    Add('Cornflowerblue', TAlphaColors.Cornflowerblue);
    Add('Cornsilk', TAlphaColors.Cornsilk);
    Add('Crimson', TAlphaColors.Crimson);
    Add('Cyan', TAlphaColors.Cyan);
    Add('Darkblue', TAlphaColors.Darkblue);
    Add('Darkcyan', TAlphaColors.Darkcyan);
    Add('Darkgoldenrod', TAlphaColors.Darkgoldenrod);
    Add('Darkgray', TAlphaColors.Darkgray);
    Add('Darkgreen', TAlphaColors.Darkgreen);
    Add('Darkgrey', TAlphaColors.Darkgrey);
    Add('Darkkhaki', TAlphaColors.Darkkhaki);
    Add('Darkmagenta', TAlphaColors.Darkmagenta);
    Add('Darkolivegreen', TAlphaColors.Darkolivegreen);
    Add('Darkorange', TAlphaColors.Darkorange);
    Add('Darkorchid', TAlphaColors.Darkorchid);
    Add('Darkred', TAlphaColors.Darkred);
    Add('Darksalmon', TAlphaColors.Darksalmon);
    Add('Darkseagreen', TAlphaColors.Darkseagreen);
    Add('Darkslateblue', TAlphaColors.Darkslateblue);
    Add('Darkslategray', TAlphaColors.Darkslategray);
    Add('Darkslategrey', TAlphaColors.Darkslategrey);
    Add('Darkturquoise', TAlphaColors.Darkturquoise);
    Add('Darkviolet', TAlphaColors.Darkviolet);
    Add('Deeppink', TAlphaColors.Deeppink);
    Add('Deepskyblue', TAlphaColors.Deepskyblue);
    Add('Dimgray', TAlphaColors.Dimgray);
    Add('Dimgrey', TAlphaColors.Dimgrey);
    Add('Dodgerblue', TAlphaColors.Dodgerblue);
    Add('Firebrick', TAlphaColors.Firebrick);
    Add('Floralwhite', TAlphaColors.Floralwhite);
    Add('Forestgreen', TAlphaColors.Forestgreen);
    Add('Fuchsia', TAlphaColors.Fuchsia);
    Add('Gainsboro', TAlphaColors.Gainsboro);
    Add('Ghostwhite', TAlphaColors.Ghostwhite);
    Add('Gold', TAlphaColors.Gold);
    Add('Goldenrod', TAlphaColors.Goldenrod);
    Add('Greenyellow', TAlphaColors.Greenyellow);
    Add('Grey', TAlphaColors.Grey);
    Add('Honeydew', TAlphaColors.Honeydew);
    Add('Hotpink', TAlphaColors.Hotpink);
    Add('Indianred', TAlphaColors.Indianred);
    Add('Indigo', TAlphaColors.Indigo);
    Add('Ivory', TAlphaColors.Ivory);
    Add('Khaki', TAlphaColors.Khaki);
    Add('Lavender', TAlphaColors.Lavender);
    Add('Lavenderblush', TAlphaColors.Lavenderblush);
    Add('Lawngreen', TAlphaColors.Lawngreen);
    Add('Lemonchiffon', TAlphaColors.Lemonchiffon);
    Add('Lightblue', TAlphaColors.Lightblue);
    Add('Lightcoral', TAlphaColors.Lightcoral);
    Add('Lightcyan', TAlphaColors.Lightcyan);
    Add('Lightgoldenrodyellow', TAlphaColors.Lightgoldenrodyellow);
    Add('Lightgray', TAlphaColors.Lightgray);
    Add('Lightgreen', TAlphaColors.Lightgreen);
    Add('Lightgrey', TAlphaColors.Lightgrey);
    Add('Lightpink', TAlphaColors.Lightpink);
    Add('Lightsalmon', TAlphaColors.Lightsalmon);
    Add('Lightseagreen', TAlphaColors.Lightseagreen);
    Add('Lightskyblue', TAlphaColors.Lightskyblue);
    Add('Lightslategray', TAlphaColors.Lightslategray);
    Add('Lightslategrey', TAlphaColors.Lightslategrey);
    Add('Lightsteelblue', TAlphaColors.Lightsteelblue);
    Add('Lightyellow', TAlphaColors.Lightyellow);
    Add('Lime', TAlphaColors.Lime);
    Add('Limegreen', TAlphaColors.Limegreen);
    Add('Linen', TAlphaColors.Linen);
    Add('Magenta', TAlphaColors.Magenta);
    Add('Maroon', TAlphaColors.Maroon);
    Add('Mediumaquamarine', TAlphaColors.Mediumaquamarine);
    Add('Mediumblue', TAlphaColors.Mediumblue);
    Add('Mediumorchid', TAlphaColors.Mediumorchid);
    Add('Mediumpurple', TAlphaColors.Mediumpurple);
    Add('Mediumseagreen', TAlphaColors.Mediumseagreen);
    Add('Mediumslateblue', TAlphaColors.Mediumslateblue);
    Add('Mediumspringgreen', TAlphaColors.Mediumspringgreen);
    Add('Mediumturquoise', TAlphaColors.Mediumturquoise);
    Add('Mediumvioletred', TAlphaColors.Mediumvioletred);
    Add('Midnightblue', TAlphaColors.Midnightblue);
    Add('Mintcream', TAlphaColors.Mintcream);
    Add('Mistyrose', TAlphaColors.Mistyrose);
    Add('Moccasin', TAlphaColors.Moccasin);
    Add('Navajowhite', TAlphaColors.Navajowhite);
    Add('Navy', TAlphaColors.Navy);
    Add('Oldlace', TAlphaColors.Oldlace);
    Add('Olive', TAlphaColors.Olive);
    Add('Olivedrab', TAlphaColors.Olivedrab);
    Add('Orangered', TAlphaColors.Orangered);
    Add('Orchid', TAlphaColors.Orchid);
    Add('Palegoldenrod', TAlphaColors.Palegoldenrod);
    Add('Palegreen', TAlphaColors.Palegreen);
    Add('Paleturquoise', TAlphaColors.Paleturquoise);
    Add('Palevioletred', TAlphaColors.Palevioletred);
    Add('Papayawhip', TAlphaColors.Papayawhip);
    Add('Peachpuff', TAlphaColors.Peachpuff);
    Add('Peru', TAlphaColors.Peru);
    Add('Pink', TAlphaColors.Pink);
    Add('Plum', TAlphaColors.Plum);
    Add('Powderblue', TAlphaColors.Powderblue);
    Add('Purple', TAlphaColors.Purple);
    Add('Rosybrown', TAlphaColors.Rosybrown);
    Add('Royalblue', TAlphaColors.Royalblue);
    Add('Saddlebrown', TAlphaColors.Saddlebrown);
    Add('Salmon', TAlphaColors.Salmon);
    Add('Sandybrown', TAlphaColors.Sandybrown);
    Add('Seagreen', TAlphaColors.Seagreen);
    Add('Seashell', TAlphaColors.Seashell);
    Add('Sienna', TAlphaColors.Sienna);
    Add('Silver', TAlphaColors.Silver);
    Add('Skyblue', TAlphaColors.Skyblue);
    Add('Slateblue', TAlphaColors.Slateblue);
    Add('Slategray', TAlphaColors.Slategray);
    Add('Slategrey', TAlphaColors.Slategrey);
    Add('Snow', TAlphaColors.Snow);
    Add('Springgreen', TAlphaColors.Springgreen);
    Add('Steelblue', TAlphaColors.Steelblue);
    Add('Tan', TAlphaColors.Tan);
    Add('Teal', TAlphaColors.Teal);
    Add('Thistle', TAlphaColors.Thistle);
    Add('Tomato', TAlphaColors.Tomato);
    Add('Turquoise', TAlphaColors.Turquoise);
    Add('Violet', TAlphaColors.Violet);
    Add('Wheat', TAlphaColors.Wheat);
    Add('Whitesmoke', TAlphaColors.Whitesmoke);
    Add('Yellowgreen', TAlphaColors.Yellowgreen);
  end;
  Result := GNamedColors;
end;

function TryHexDigits(const AHex: string; out AColor: TAlphaColor): Boolean;
var
  LHex: string;
  LValue: UInt64;
begin
  Result := False;
  LHex := AHex;
  if Length(LHex) = 6 then
    LHex := 'FF' + LHex;
  if (Length(LHex) = 8) and TryStrToUInt64('$' + LHex, LValue) then
  begin
    AColor := TAlphaColor(LValue);
    Result := True;
  end;
end;

function TryNamedColor(const AName: string; out AColor: TAlphaColor): Boolean;
var
  LItem: TNeoNamedColor;
begin
  Result := False;
  if AName = '' then
    Exit;
  for LItem in NeoUINamedColors do
    if SameText(LItem.Name, AName) then
    begin
      AColor := LItem.Color;
      Exit(True);
    end;
  try
    AColor := StringToAlphaColor(AName);
    Result := True;
  except
    Result := False;
  end;
end;

function NeoUITryColorFromText(const AText: string; out AColor: TAlphaColor): Boolean;
var
  LText, LName, LHex: string;
  LDot, I, LStart: Integer;
  C: Char;
begin
  Result := False;
  AColor := TAlphaColors.Null;
  LText := Trim(AText);
  if LText = '' then
    Exit;

  { $AARRGGBB, #AARRGGBB ou 0xAARRGGBB em qualquer ponto do argumento.
    Cobre TAlphaColor($FF112233) e o literal solto. }
  I := 1;
  while I <= Length(LText) do
  begin
    C := LText[I];
    LStart := 0;
    if (C = '$') or (C = '#') then
      LStart := I + 1
    else if (C = '0') and (I < Length(LText)) and (UpCase(LText[I + 1]) = 'X') then
      LStart := I + 2;
    if LStart > 0 then
    begin
      LHex := '';
      while (LStart <= Length(LText)) and CharInSet(LText[LStart], ['0'..'9', 'A'..'F', 'a'..'f']) do
      begin
        LHex := LHex + LText[LStart];
        Inc(LStart);
      end;
      if TryHexDigits(LHex, AColor) then
        Exit(True);
      I := LStart;
      Continue;
    end;
    Inc(I);
  end;

  LName := LText;
  LDot := LastDelimiter('.', LName);
  if LDot > 0 then
    LName := Copy(LName, LDot + 1, MaxInt);
  LName := Trim(LName);
  { Tira lixo de chamada fluente que tenha vazado para o argumento. }
  I := 1;
  while (I <= Length(LName)) and CharInSet(LName[I], ['A'..'Z', 'a'..'z', '0'..'9', '_']) do
    Inc(I);
  LName := Copy(LName, 1, I - 1);
  Result := TryNamedColor(LName, AColor);
end;

end.
