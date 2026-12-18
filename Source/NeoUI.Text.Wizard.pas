unit NeoUI.Text.Wizard;

{ Wizard de .Text: idiomas, alinhamento, quebra, corte, TextLength e a fonte.
  Grava .Text('...'), .Text(L(...)) ou .Text([L(...), ...]) e o canal que saiu do padrao. }

interface

uses
  System.Classes,
  System.UITypes,
  System.Skia,
  NeoUI.Form,
  NeoUI.LangSnippet,
  NeoUI.LangRows;

type
  TNeoTextWizard = class(TNeoCustomForm)
  private
    FOk: Boolean;
    FChain: string;
    FMultiline: Boolean;
    FIndent: string;
    FApplying: Boolean;
    FRoot: TObject;
    FPreview: TObject;
    FPreviewBar: TObject;
    FLangs: TNeoLangRowEditor;
    FWrapCheck: TObject;
    FMaxEdit: TObject;
    FLengthEdit: TObject;
    FFamilyEdit: TObject;
    FSizeEdit: TObject;
    FColorPick: TObject;
    FHorzChoices: array[0..2] of TObject;
    FVertChoices: array[0..2] of TObject;
    FTrimChoices: array[0..2] of TObject;
    FStyleChoices: array[0..2] of TObject;
    FWeightChoices: array[0..9] of TObject;
    FRows: TArray<TNeoLangSnippet>;
    FPreviewIndex: Integer;
    FWordWrap: Boolean;
    FMaxLines: Integer;
    FHorz: Integer;
    FVert: Integer;
    FTrim: Integer;
    FLength: Single;
    FFamily: string;
    FSize: Single;
    FColor: TAlphaColor;
    FWeight: TSkFontWeight;
    FSlant: TSkFontSlant;
    FContentSet: Boolean;
    FWordWrapSet: Boolean;
    FMaxSet: Boolean;
    FHorzSet: Boolean;
    FVertSet: Boolean;
    FTrimSet: Boolean;
    FLengthSet: Boolean;
    FFamilySet: Boolean;
    FSizeSet: Boolean;
    FColorSet: Boolean;
    FWeightSet: Boolean;
    FStyleSet: Boolean;
    FContentDirty: Boolean;
    FWordWrapDirty: Boolean;
    FMaxDirty: Boolean;
    FHorzDirty: Boolean;
    FVertDirty: Boolean;
    FTrimDirty: Boolean;
    FLengthDirty: Boolean;
    FFamilyDirty: Boolean;
    FSizeDirty: Boolean;
    FColorDirty: Boolean;
    FWeightDirty: Boolean;
    FStyleDirty: Boolean;
    procedure ResetValues;
    procedure ReadContent(const AText: string; AIndex: Integer);
    procedure ReadWordWrap(const AText: string; AIndex: Integer);
    procedure ReadMaxLines(const AText: string; AIndex: Integer);
    procedure ReadAlign(const AText: string; AIndex: Integer);
    procedure ReadTrimming(const AText: string; AIndex: Integer);
    procedure ReadLengthAdjust(const AText: string; AIndex: Integer);
    procedure ReadTextLength(const AText: string; AIndex: Integer);
    procedure ReadFamily(const AText: string; AIndex: Integer);
    procedure ReadSize(const AText: string; AIndex: Integer);
    procedure ReadColor(const AText: string; AIndex: Integer);
    procedure ReadWeight(const AText: string; AIndex: Integer);
    procedure ReadStyle(const AText: string; AIndex: Integer);
    function WeightIndex: Integer;
    function StyleIndex: Integer;
    procedure ApplyControls;
    procedure ApplyPreview;
    procedure MarkRow(const AItems: array of TObject; ASelected: Integer);
    procedure ContentChanged(Sender: TObject);
    procedure PickPreview(Sender: TObject);
    procedure RebuildPreview;
    procedure WrapChanged(Sender: TObject);
    procedure MaxChanged(Sender: TObject);
    procedure LengthChanged(Sender: TObject);
    procedure FamilyChanged(Sender: TObject);
    procedure SizeChanged(Sender: TObject);
    procedure PickHorz(Sender: TObject);
    procedure PickVert(Sender: TObject);
    procedure PickTrim(Sender: TObject);
    procedure PickWeight(Sender: TObject);
    procedure PickStyle(Sender: TObject);
    procedure DoOk(Sender: TObject);
    procedure DoCancel(Sender: TObject);
    function ShouldEmit(ADiffers, ASet, ADirty: Boolean): Boolean;
    function BuildChain: string;
  public
    destructor Destroy; override;
    procedure LoadBlock(const ABlock: string);
    procedure UseLayout(AMultiline: Boolean; const AIndent: string);
    procedure BuildUI;
    property Ok: Boolean read FOk;
    property Chain: string read FChain;
  end;

implementation

uses
  System.SysUtils,
  System.Generics.Collections,
  FMX.Types,
  FMX.Forms,
  NeoUI.Objects,
  NeoUI.Widget,
  NeoUI.Edit,
  NeoUI.Buttons,
  NeoUI.CheckBox,
  NeoUI.ColorSelect,
  NeoUI.Text,
  NeoUI.Layouts,
  NeoUI.CoreControl,
  NeoUI.CoreText,
  NeoUI.IDE.ColorDSL;

const
  cSample =
    'NeoUI spreads this sentence across the box width. With wrap on, the text continues on the next line. TextLength spaces the line out to that measure.';
  cWeightNames: array[0..9] of string = (
    'Thin', 'ExtraLight (200)', 'Light', 'Normal', 'Medium',
    'SemiBold', 'Bold', 'ExtraBold', 'Black', 'ExtraBlack (1000)');
  cHorzNames: array[0..2] of string = ('Leading', 'Center', 'Trailing');
  cVertNames: array[0..2] of string = ('Leading', 'Center', 'Trailing');
  cTrimNames: array[0..2] of string = ('None', 'Character', 'Word');
  cStyleNames: array[0..2] of string = ('Upright', 'Italic', 'Oblique');

procedure ApplyWeightFace(AButton: TNeoTextButton; AIndex: Integer); forward;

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

function ReadArg(const AText: string; var AIndex: Integer): string;
var
  LDepth: Integer;
  LInStr: Boolean;
begin
  Result := '';
  if (AIndex > Length(AText)) or (AText[AIndex] <> '(') then
    Exit;
  Inc(AIndex);
  LDepth := 1;
  LInStr := False;
  while AIndex <= Length(AText) do
  begin
    if LInStr then
    begin
      Result := Result + AText[AIndex];
      if AText[AIndex] = '''' then
      begin
        if (AIndex < Length(AText)) and (AText[AIndex + 1] = '''') then
        begin
          Inc(AIndex);
          Result := Result + '''';
        end
        else
          LInStr := False;
      end;
      Inc(AIndex);
      Continue;
    end;
    if AText[AIndex] = '''' then
    begin
      LInStr := True;
      Result := Result + '''';
      Inc(AIndex);
    end
    else if AText[AIndex] = '(' then
    begin
      Inc(LDepth);
      Result := Result + '(';
      Inc(AIndex);
    end
    else if AText[AIndex] = ')' then
    begin
      Dec(LDepth);
      if LDepth = 0 then
      begin
        Inc(AIndex);
        Exit;
      end;
      Result := Result + ')';
      Inc(AIndex);
    end
    else
    begin
      Result := Result + AText[AIndex];
      Inc(AIndex);
    end;
  end;
end;

function UnquotePascal(const AText: string): string;
begin
  Result := Trim(AText);
  if (Result = '') or (Result[1] <> '''') then
    Exit;
  Delete(Result, 1, 1);
  if (Result <> '') and (Result[Length(Result)] = '''') then
    Delete(Result, Length(Result), 1);
  Result := StringReplace(Result, '''''', '''', [rfReplaceAll]);
end;

function SkipSpace(const AText: string; AIndex: Integer): Integer;
begin
  Result := AIndex;
  while (Result <= Length(AText)) and (AText[Result] <= ' ') do
    Inc(Result);
end;

function SnapWeight(AValue: Integer): TSkFontWeight;
var
  LStep: Integer;
begin
  LStep := AValue;
  if LStep < 100 then
    LStep := 100;
  if LStep > 1000 then
    LStep := 1000;
  LStep := ((LStep + 50) div 100) * 100;
  case LStep of
    100: Result := TSkFontWeight.Thin;
    200: Result := TSkFontWeight.ExtraLight;
    300: Result := TSkFontWeight.Light;
    400: Result := TSkFontWeight.Normal;
    500: Result := TSkFontWeight.Medium;
    600: Result := TSkFontWeight.SemiBold;
    700: Result := TSkFontWeight.Bold;
    800: Result := TSkFontWeight.ExtraBold;
    900: Result := TSkFontWeight.Black;
  else
    Result := TSkFontWeight.ExtraBlack;
  end;
end;

function SizeText(AValue: Single): string;
begin
  if Abs(AValue - Round(AValue)) < 0.001 then
    Result := IntToStr(Round(AValue))
  else
    Result := FormatFloat('0.##', AValue, TFormatSettings.Invariant);
end;

function PascalString(const AText: string): string;
begin
  Result := '''' + StringReplace(AText, '''', '''''', [rfReplaceAll]) + '''';
end;

function TryParseSize(const AText: string; out AValue: Single): Boolean;
var
  LText: string;
begin
  LText := Trim(AText).Replace(',', '.');
  Result := (LText <> '') and TryStrToFloat(LText, AValue, TFormatSettings.Invariant);
end;

function FirstNumber(const AText: string; out AValue: Single): Boolean;
var
  I, LStart: Integer;
  LToken: string;
begin
  Result := False;
  AValue := 0;
  I := 1;
  while I <= Length(AText) do
  begin
    if CharInSet(AText[I], ['0'..'9']) or ((AText[I] = '-') and (I < Length(AText)) and CharInSet(AText[I + 1], ['0'..'9'])) then
    begin
      LStart := I;
      Inc(I);
      while (I <= Length(AText)) and (CharInSet(AText[I], ['0'..'9', '.'])) do
        Inc(I);
      LToken := Copy(AText, LStart, I - LStart);
      Result := TryParseSize(LToken, AValue);
      Exit;
    end;
    Inc(I);
  end;
end;

destructor TNeoTextWizard.Destroy;
begin
  FreeAndNil(FRoot);
  FLangs.Free;
  FLangs := nil;
  FPreview := nil;
  FPreviewBar := nil;
  FWrapCheck := nil;
  FMaxEdit := nil;
  FLengthEdit := nil;
  FFamilyEdit := nil;
  FSizeEdit := nil;
  FColorPick := nil;
  inherited;
end;

procedure TNeoTextWizard.ResetValues;
begin
  FRows := nil;
  FPreviewIndex := 0;
  FWordWrap := False;
  FMaxLines := 0;
  FHorz := 0;
  FVert := 0;
  FTrim := 0;
  FLength := 0;
  FFamily := 'Inter';
  FSize := 14;
  FColor := TAlphaColors.Black;
  FWeight := TSkFontWeight.Normal;
  FSlant := TSkFontSlant.Upright;
  FContentSet := False;
  FWordWrapSet := False;
  FMaxSet := False;
  FHorzSet := False;
  FVertSet := False;
  FTrimSet := False;
  FLengthSet := False;
  FFamilySet := False;
  FSizeSet := False;
  FColorSet := False;
  FWeightSet := False;
  FStyleSet := False;
  FContentDirty := False;
  FWordWrapDirty := False;
  FMaxDirty := False;
  FHorzDirty := False;
  FVertDirty := False;
  FTrimDirty := False;
  FLengthDirty := False;
  FFamilyDirty := False;
  FSizeDirty := False;
  FColorDirty := False;
  FWeightDirty := False;
  FStyleDirty := False;
end;

procedure TNeoTextWizard.ReadContent(const AText: string; AIndex: Integer);
var
  J: Integer;
begin
  J := SkipSpace(AText, AIndex + Length('.text'));
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  FRows := NeoParseLangArgument(ReadArg(AText, J));
  FContentSet := True;
end;

procedure TNeoTextWizard.ReadWordWrap(const AText: string; AIndex: Integer);
var
  J: Integer;
  LArg: string;
begin
  J := SkipSpace(AText, AIndex + Length('.wordwrap'));
  FWordWrap := True;
  if (J <= Length(AText)) and (AText[J] = '(') then
  begin
    LArg := Trim(ReadArg(AText, J));
    FWordWrap := not (SameText(LArg, 'False') or (LArg = '0'));
  end;
  FWordWrapSet := True;
end;

procedure TNeoTextWizard.ReadMaxLines(const AText: string; AIndex: Integer);
var
  J: Integer;
begin
  J := SkipSpace(AText, AIndex + Length('.maxlines'));
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  FMaxLines := StrToIntDef(Trim(ReadArg(AText, J)), 0);
  if FMaxLines < 0 then
    FMaxLines := 0;
  FMaxSet := True;
end;

procedure TNeoTextWizard.ReadAlign(const AText: string; AIndex: Integer);
var
  J: Integer;
begin
  J := SkipSpace(AText, AIndex + Length('.align'));
  if (J > Length(AText)) or (AText[J] <> '.') then
    Exit;
  if MatchToken(AText, J, '.horizontalcenter') then
  begin
    FHorz := 1;
    FHorzSet := True;
  end
  else if MatchToken(AText, J, '.horizontaltrailing') then
  begin
    FHorz := 2;
    FHorzSet := True;
  end
  else if MatchToken(AText, J, '.horizontalleading') then
  begin
    FHorz := 0;
    FHorzSet := True;
  end
  else if MatchToken(AText, J, '.verticalcenter') then
  begin
    FVert := 1;
    FVertSet := True;
  end
  else if MatchToken(AText, J, '.verticaltrailing') then
  begin
    FVert := 2;
    FVertSet := True;
  end
  else if MatchToken(AText, J, '.verticalleading') then
  begin
    FVert := 0;
    FVertSet := True;
  end;
end;

procedure TNeoTextWizard.ReadTrimming(const AText: string; AIndex: Integer);
var
  J: Integer;
begin
  J := SkipSpace(AText, AIndex + Length('.trimming'));
  if (J > Length(AText)) or (AText[J] <> '.') then
    Exit;
  if MatchToken(AText, J, '.character') then
  begin
    FTrim := 1;
    FTrimSet := True;
  end
  else if MatchToken(AText, J, '.word') then
  begin
    FTrim := 2;
    FTrimSet := True;
  end
  else if MatchToken(AText, J, '.none') then
  begin
    FTrim := 0;
    FTrimSet := True;
  end;
end;

procedure TNeoTextWizard.ReadLengthAdjust(const AText: string; AIndex: Integer);
var
  J: Integer;
  LArg: string;
  LValue: Single;
begin
  J := SkipSpace(AText, AIndex + Length('.lengthadjust'));
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  LArg := ReadArg(AText, J);
  FLength := 0;
  if FirstNumber(LArg, LValue) and (LValue > 0) then
    FLength := LValue;
  FLengthSet := True;
end;

procedure TNeoTextWizard.ReadTextLength(const AText: string; AIndex: Integer);
var
  J: Integer;
  LValue: Single;
begin
  J := SkipSpace(AText, AIndex + Length('.textlength'));
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  if not TryParseSize(ReadArg(AText, J), LValue) then
    Exit;
  if LValue < 0 then
    LValue := 0;
  FLength := LValue;
  FLengthSet := True;
end;

procedure TNeoTextWizard.ReadFamily(const AText: string; AIndex: Integer);
var
  J: Integer;
begin
  J := SkipSpace(AText, AIndex + Length('.family'));
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  FFamily := Trim(UnquotePascal(ReadArg(AText, J)));
  if FFamily = '' then
    FFamily := 'Inter';
  FFamilySet := True;
end;

procedure TNeoTextWizard.ReadSize(const AText: string; AIndex: Integer);
var
  J: Integer;
  LValue: Single;
begin
  J := SkipSpace(AText, AIndex + Length('.size'));
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  if TryParseSize(ReadArg(AText, J), LValue) then
  begin
    FSize := LValue;
    FSizeSet := True;
  end;
end;

procedure TNeoTextWizard.ReadColor(const AText: string; AIndex: Integer);
var
  J: Integer;
  LColor: TAlphaColor;
begin
  J := SkipSpace(AText, AIndex + Length('.color'));
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  if NeoUITryColorFromText(ReadArg(AText, J), LColor) then
  begin
    FColor := LColor;
    FColorSet := True;
  end;
end;

procedure TNeoTextWizard.ReadWeight(const AText: string; AIndex: Integer);
const
  cNames: array[0..7] of string = (
    '.extrabold', '.semibold', '.medium', '.normal', '.light', '.black', '.bold', '.thin');
  cWeights: array[0..7] of TSkFontWeight = (
    TSkFontWeight.ExtraBold, TSkFontWeight.SemiBold, TSkFontWeight.Medium, TSkFontWeight.Normal,
    TSkFontWeight.Light, TSkFontWeight.Black, TSkFontWeight.Bold, TSkFontWeight.Thin);
var
  J, N: Integer;
  LValue: Integer;
begin
  J := SkipSpace(AText, AIndex + Length('.weight'));
  if J > Length(AText) then
    Exit;
  if AText[J] = '(' then
  begin
    LValue := StrToIntDef(Trim(ReadArg(AText, J)), 400);
    FWeight := SnapWeight(LValue);
    FWeightSet := True;
    Exit;
  end;
  if AText[J] <> '.' then
    Exit;
  for N := 0 to High(cNames) do
    if MatchToken(AText, J, cNames[N]) then
    begin
      FWeight := cWeights[N];
      FWeightSet := True;
      Exit;
    end;
end;

procedure TNeoTextWizard.ReadStyle(const AText: string; AIndex: Integer);
var
  J: Integer;
begin
  J := SkipSpace(AText, AIndex + Length('.style'));
  if (J > Length(AText)) or (AText[J] <> '.') then
    Exit;
  if MatchToken(AText, J, '.oblique') then
  begin
    FSlant := TSkFontSlant.Oblique;
    FStyleSet := True;
  end
  else if MatchToken(AText, J, '.upright') then
  begin
    FSlant := TSkFontSlant.Upright;
    FStyleSet := True;
  end
  else if MatchToken(AText, J, '.italic') then
  begin
    FSlant := TSkFontSlant.Italic;
    FStyleSet := True;
  end;
end;

procedure TNeoTextWizard.LoadBlock(const ABlock: string);
var
  I: Integer;
begin
  ResetValues;
  I := 1;
  while I <= Length(ABlock) do
  begin
    if ABlock[I] = '''' then
    begin
      Inc(I);
      while I <= Length(ABlock) do
      begin
        if ABlock[I] = '''' then
        begin
          if (I < Length(ABlock)) and (ABlock[I + 1] = '''') then
            Inc(I, 2)
          else
          begin
            Inc(I);
            Break;
          end;
        end
        else
          Inc(I);
      end;
      Continue;
    end;
    if MatchToken(ABlock, I, '.textlength') then
      ReadTextLength(ABlock, I)
    else if MatchToken(ABlock, I, '.lengthadjust') then
      ReadLengthAdjust(ABlock, I)
    else if MatchToken(ABlock, I, '.wordwrap') then
      ReadWordWrap(ABlock, I)
    else if MatchToken(ABlock, I, '.maxlines') then
      ReadMaxLines(ABlock, I)
    else if MatchToken(ABlock, I, '.align') then
      ReadAlign(ABlock, I)
    else if MatchToken(ABlock, I, '.trimming') then
      ReadTrimming(ABlock, I)
    else if MatchToken(ABlock, I, '.family') then
      ReadFamily(ABlock, I)
    else if MatchToken(ABlock, I, '.size') then
      ReadSize(ABlock, I)
    else if MatchToken(ABlock, I, '.color') then
      ReadColor(ABlock, I)
    else if MatchToken(ABlock, I, '.weight') then
      ReadWeight(ABlock, I)
    else if MatchToken(ABlock, I, '.style') then
      ReadStyle(ABlock, I)
    else if MatchToken(ABlock, I, '.text') then
      ReadContent(ABlock, I);
    Inc(I);
  end;
end;

procedure TNeoTextWizard.UseLayout(AMultiline: Boolean; const AIndent: string);
begin
  FMultiline := AMultiline;
  FIndent := AIndent;
  if FMultiline and (FIndent = '') then
    FIndent := '   ';
end;

function TNeoTextWizard.WeightIndex: Integer;
begin
  case FWeight of
    TSkFontWeight.Thin: Result := 0;
    TSkFontWeight.ExtraLight: Result := 1;
    TSkFontWeight.Light: Result := 2;
    TSkFontWeight.Medium: Result := 4;
    TSkFontWeight.SemiBold: Result := 5;
    TSkFontWeight.Bold: Result := 6;
    TSkFontWeight.ExtraBold: Result := 7;
    TSkFontWeight.Black: Result := 8;
    TSkFontWeight.ExtraBlack: Result := 9;
  else
    Result := 3;
  end;
end;

function TNeoTextWizard.StyleIndex: Integer;
begin
  case FSlant of
    TSkFontSlant.Italic: Result := 1;
    TSkFontSlant.Oblique: Result := 2;
  else
    Result := 0;
  end;
end;

function TNeoTextWizard.ShouldEmit(ADiffers, ASet, ADirty: Boolean): Boolean;
begin
  Result := ADiffers or (ASet and not ADirty);
end;

procedure TNeoTextWizard.ApplyPreview;
var
  LFont: TNeoFontBuilder<TNeoText>;
  LText: TNeoTextDefBuilder<TNeoText>;
  LView: TNeoText;
begin
  LView := TNeoText(FPreview);
  if LView = nil then
    Exit;
  LFont := LView.Text.Font.Family(FFamily).Size(FSize).Color(FColor);
  case FWeight of
    TSkFontWeight.Thin: LFont := LFont.Weight.Thin;
    TSkFontWeight.ExtraLight: LFont := LFont.Weight(200);
    TSkFontWeight.Light: LFont := LFont.Weight.Light;
    TSkFontWeight.Medium: LFont := LFont.Weight.Medium;
    TSkFontWeight.SemiBold: LFont := LFont.Weight.SemiBold;
    TSkFontWeight.Bold: LFont := LFont.Weight.Bold;
    TSkFontWeight.ExtraBold: LFont := LFont.Weight.ExtraBold;
    TSkFontWeight.Black: LFont := LFont.Weight.Black;
    TSkFontWeight.ExtraBlack: LFont := LFont.Weight(1000);
  else
    LFont := LFont.Weight.Normal;
  end;
  case FSlant of
    TSkFontSlant.Italic: LText := LFont.Style.Italic.Done;
    TSkFontSlant.Oblique: LText := LFont.Style.Oblique.Done;
  else
    LText := LFont.Style.Upright.Done;
  end;
  LText := LText.WordWrap(FWordWrap);
  case FHorz of
    1: LText := LText.Align.HorizontalCenter;
    2: LText := LText.Align.HorizontalTrailing;
  else
    LText := LText.Align.HorizontalLeading;
  end;
  case FVert of
    1: LText := LText.Align.VerticalCenter;
    2: LText := LText.Align.VerticalTrailing;
  else
    LText := LText.Align.VerticalLeading;
  end;
  case FTrim of
    1: LText := LText.Trimming.Character;
    2: LText := LText.Trimming.Word;
  else
    LText := LText.Trimming.None;
  end;
  LText := LText.MaxLines(FMaxLines).TextLength(FLength);
  if (FLangs <> nil) and (NeoLangTextAt(FLangs.Items, FPreviewIndex) <> '') then
    LText.Text(NeoLangTextAt(FLangs.Items, FPreviewIndex)).Done
  else if NeoLangTextAt(FRows, FPreviewIndex) <> '' then
    LText.Text(NeoLangTextAt(FRows, FPreviewIndex)).Done
  else
    LText.Text(cSample).Done;
end;

procedure TNeoTextWizard.MarkRow(const AItems: array of TObject; ASelected: Integer);
var
  I: Integer;
  LBtn: TNeoTextButton;
begin
  for I := 0 to High(AItems) do
  begin
    if AItems[I] = nil then
      Continue;
    LBtn := TNeoTextButton(AItems[I]);
    if I = ASelected then
      LBtn.Background.Color($FFDBEAFE).Radius(8).BorderColor($FF93C5FD).Thickness(1).Elevation(0).Done
    else
      LBtn.Background.Color(TAlphaColors.White).Radius(8).BorderColor($FFE2E8F0).Thickness(1).Elevation(0).Done;
  end;
end;

procedure TNeoTextWizard.ApplyControls;
var
  I: Integer;
begin
  FApplying := True;
  try
    if FLangs <> nil then
      FLangs.SetItems(FRows);
    TNeoCheckBox(FWrapCheck).Checked(FWordWrap);
    TNeoEdit(FMaxEdit).Text(IntToStr(FMaxLines));
    TNeoEdit(FLengthEdit).Text(SizeText(FLength));
    TNeoEdit(FFamilyEdit).Text(FFamily);
    TNeoEdit(FSizeEdit).Text(SizeText(FSize));
    TNeoColorSelect(FColorPick).Color(FColor);
    MarkRow(FHorzChoices, FHorz);
    MarkRow(FVertChoices, FVert);
    MarkRow(FTrimChoices, FTrim);
    MarkRow(FStyleChoices, StyleIndex);
    MarkRow(FWeightChoices, WeightIndex);
    for I := 0 to High(FWeightChoices) do
      if FWeightChoices[I] <> nil then
    ApplyWeightFace(TNeoTextButton(FWeightChoices[I]), I);
    RebuildPreview;
    ApplyPreview;
  finally
    FApplying := False;
  end;
end;

procedure TNeoTextWizard.ContentChanged(Sender: TObject);
begin
  if FApplying then
    Exit;
  FContentDirty := True;
  RebuildPreview;
  ApplyPreview;
end;

procedure TNeoTextWizard.PickPreview(Sender: TObject);
var
  I: Integer;
  LBar: TNeoRectangle;
  LBtn: TNeoTextButton;
begin
  if (Sender = nil) or (FPreviewBar = nil) then
    Exit;
  FPreviewIndex := TNeoTextButton(Sender).Tag;
  if FPreviewIndex < 0 then
    FPreviewIndex := 0;
  LBar := TNeoRectangle(FPreviewBar);
  for I := 0 to LBar.ChildrenList.Count - 1 do
  begin
    LBtn := TNeoTextButton(LBar.ChildrenList[I]);
    if LBtn.Tag = FPreviewIndex then
      LBtn.Background.Color($FFDBEAFE).Radius(8).BorderColor($FF93C5FD).Thickness(1).Elevation(0).Done
    else
      LBtn.Background.Color(TAlphaColors.White).Radius(8).BorderColor($FFE2E8F0).Thickness(1).Elevation(0).Done;
  end;
  ApplyPreview;
end;

procedure TNeoTextWizard.RebuildPreview;
var
  LItems: TArray<TNeoLangSnippet>;
  I: Integer;
  LBar: TNeoRectangle;
  LBtn: TNeoTextButton;
  LCaption: string;
begin
  if FPreviewBar = nil then
    Exit;
  if FLangs <> nil then
    LItems := FLangs.Items
  else
    LItems := FRows;
  if FPreviewIndex > High(LItems) then
    FPreviewIndex := 0;
  LBar := TNeoRectangle(FPreviewBar);
  LBar.DeleteChildren;
  for I := 0 to High(LItems) do
  begin
    LBtn := Widget.TextButton;
    LBar.Child(LBtn);
    if LItems[I].Custom <> '' then
      LCaption := LItems[I].Custom
    else if LItems[I].Ident <> '' then
      LCaption := LItems[I].Ident
    else
      LCaption := 'text';
    LBtn.Caption(LCaption);
    LBtn.Tag(I);
    LBtn.OnClick(PickPreview);
    LBtn.Align.Left;
    LBtn.Width(68);
    LBtn.Margins(2, 2, 2, 2);
    if I = FPreviewIndex then
      LBtn.Background.Color($FFDBEAFE).Radius(8).BorderColor($FF93C5FD).Thickness(1).Elevation(0).Done
    else
      LBtn.Background.Color(TAlphaColors.White).Radius(8).BorderColor($FFE2E8F0).Thickness(1).Elevation(0).Done;
  end;
end;

procedure TNeoTextWizard.WrapChanged(Sender: TObject);
begin
  if FApplying then
    Exit;
  FWordWrap := TNeoCheckBox(FWrapCheck).IsChecked;
  FWordWrapDirty := True;
  ApplyPreview;
end;

procedure TNeoTextWizard.MaxChanged(Sender: TObject);
var
  LValue: Integer;
begin
  if FApplying then
    Exit;
  LValue := StrToIntDef(Trim(TNeoEdit(FMaxEdit).Text), 0);
  if LValue < 0 then
    LValue := 0;
  FMaxLines := LValue;
  FMaxDirty := True;
  ApplyPreview;
end;

procedure TNeoTextWizard.LengthChanged(Sender: TObject);
var
  LValue: Single;
begin
  if FApplying then
    Exit;
  if TryParseSize(TNeoEdit(FLengthEdit).Text, LValue) and (LValue >= 0) then
    FLength := LValue
  else
    FLength := 0;
  FLengthDirty := True;
  ApplyPreview;
end;

procedure TNeoTextWizard.FamilyChanged(Sender: TObject);
begin
  if FApplying then
    Exit;
  FFamily := Trim(TNeoEdit(FFamilyEdit).Text);
  if FFamily = '' then
    FFamily := 'Inter';
  FFamilyDirty := True;
  ApplyPreview;
end;

procedure TNeoTextWizard.SizeChanged(Sender: TObject);
var
  LValue: Single;
begin
  if FApplying then
    Exit;
  if TryParseSize(TNeoEdit(FSizeEdit).Text, LValue) and (LValue > 0) then
  begin
    FSize := LValue;
    FSizeDirty := True;
    ApplyPreview;
  end;
end;

procedure TNeoTextWizard.PickHorz(Sender: TObject);
begin
  if FApplying or (Sender = nil) then
    Exit;
  FHorz := TNeoTextButton(Sender).Tag;
  if (FHorz < 0) or (FHorz > 2) then
    FHorz := 0;
  FHorzDirty := True;
  MarkRow(FHorzChoices, FHorz);
  ApplyPreview;
end;

procedure TNeoTextWizard.PickVert(Sender: TObject);
begin
  if FApplying or (Sender = nil) then
    Exit;
  FVert := TNeoTextButton(Sender).Tag;
  if (FVert < 0) or (FVert > 2) then
    FVert := 0;
  FVertDirty := True;
  MarkRow(FVertChoices, FVert);
  ApplyPreview;
end;

procedure TNeoTextWizard.PickTrim(Sender: TObject);
begin
  if FApplying or (Sender = nil) then
    Exit;
  FTrim := TNeoTextButton(Sender).Tag;
  if (FTrim < 0) or (FTrim > 2) then
    FTrim := 0;
  FTrimDirty := True;
  MarkRow(FTrimChoices, FTrim);
  ApplyPreview;
end;

procedure TNeoTextWizard.PickWeight(Sender: TObject);
begin
  if FApplying or (Sender = nil) then
    Exit;
  case TNeoTextButton(Sender).Tag of
    0: FWeight := TSkFontWeight.Thin;
    1: FWeight := TSkFontWeight.ExtraLight;
    2: FWeight := TSkFontWeight.Light;
    4: FWeight := TSkFontWeight.Medium;
    5: FWeight := TSkFontWeight.SemiBold;
    6: FWeight := TSkFontWeight.Bold;
    7: FWeight := TSkFontWeight.ExtraBold;
    8: FWeight := TSkFontWeight.Black;
    9: FWeight := TSkFontWeight.ExtraBlack;
  else
    FWeight := TSkFontWeight.Normal;
  end;
  FWeightDirty := True;
  MarkRow(FWeightChoices, WeightIndex);
  ApplyWeightFace(TNeoTextButton(FWeightChoices[WeightIndex]), WeightIndex);
  ApplyPreview;
end;

procedure TNeoTextWizard.PickStyle(Sender: TObject);
begin
  if FApplying or (Sender = nil) then
    Exit;
  case TNeoTextButton(Sender).Tag of
    1: FSlant := TSkFontSlant.Italic;
    2: FSlant := TSkFontSlant.Oblique;
  else
    FSlant := TSkFontSlant.Upright;
  end;
  FStyleDirty := True;
  MarkRow(FStyleChoices, StyleIndex);
  ApplyPreview;
end;

procedure TNeoTextWizard.DoCancel(Sender: TObject);
begin
  FOk := False;
  Close;
end;

procedure TNeoTextWizard.DoOk(Sender: TObject);
begin
  FChain := BuildChain;
  FOk := FChain <> '';
  Close;
end;

function TNeoTextWizard.BuildChain: string;
var
  LCalls: TArray<string>;

  procedure Add(const ACall: string);
  begin
    LCalls := LCalls + [ACall];
  end;

  procedure AddFont;
  var
    LFont: TArray<string>;
    LCall: string;
  begin
    if ShouldEmit(not SameText(FFamily, 'Inter'), FFamilySet, FFamilyDirty) then
      LFont := LFont + ['.Family(' + PascalString(FFamily) + ')'];
    if ShouldEmit(Abs(FSize - 14) > 0.01, FSizeSet, FSizeDirty) then
      LFont := LFont + ['.Size(' + SizeText(FSize) + ')'];
    if ShouldEmit(FColor <> TAlphaColors.Black, FColorSet, FColorDirty) then
      LFont := LFont + ['.Color(' + NeoUIAlphaColorLiteral(FColor) + ')'];
    if ShouldEmit(FWeight <> TSkFontWeight.Normal, FWeightSet, FWeightDirty) then
      case FWeight of
        TSkFontWeight.Thin: LFont := LFont + ['.Weight.Thin'];
        TSkFontWeight.ExtraLight: LFont := LFont + ['.Weight(200)'];
        TSkFontWeight.Light: LFont := LFont + ['.Weight.Light'];
        TSkFontWeight.Medium: LFont := LFont + ['.Weight.Medium'];
        TSkFontWeight.SemiBold: LFont := LFont + ['.Weight.SemiBold'];
        TSkFontWeight.Bold: LFont := LFont + ['.Weight.Bold'];
        TSkFontWeight.ExtraBold: LFont := LFont + ['.Weight.ExtraBold'];
        TSkFontWeight.Black: LFont := LFont + ['.Weight.Black'];
        TSkFontWeight.ExtraBlack: LFont := LFont + ['.Weight(1000)'];
      else
        LFont := LFont + ['.Weight.Normal'];
      end;
    if ShouldEmit(FSlant <> TSkFontSlant.Upright, FStyleSet, FStyleDirty) then
      case FSlant of
        TSkFontSlant.Italic: LFont := LFont + ['.Style.Italic'];
        TSkFontSlant.Oblique: LFont := LFont + ['.Style.Oblique'];
      else
        LFont := LFont + ['.Style.Upright'];
      end;
    if Length(LFont) = 0 then
      Exit;
    if not FMultiline then
    begin
      Result := '.Font';
      for LCall in LFont do
        Result := Result + LCall;
      Add(Result + '.Done');
      Exit;
    end;
    Result := '.Font';
    for LCall in LFont do
      Result := Result + sLineBreak + FIndent + '   ' + LCall;
    Add(Result + sLineBreak + FIndent + '.Done');
  end;

var
  LCall, LLang: string;
  LItems: TArray<TNeoLangSnippet>;
begin
  LCalls := nil;
  if FLangs <> nil then
    LItems := FLangs.Items
  else
    LItems := FRows;
  if ShouldEmit(NeoLangHasText(LItems), FContentSet, FContentDirty) then
  begin
    LLang := NeoEmitLangCall('Text', LItems);
    if LLang <> '' then
      Add(LLang);
  end;
  AddFont;
  if ShouldEmit(FHorz <> 0, FHorzSet, FHorzDirty) then
    case FHorz of
      1: Add('.Align.HorizontalCenter');
      2: Add('.Align.HorizontalTrailing');
    else
      Add('.Align.HorizontalLeading');
    end;
  if ShouldEmit(FVert <> 0, FVertSet, FVertDirty) then
    case FVert of
      1: Add('.Align.VerticalCenter');
      2: Add('.Align.VerticalTrailing');
    else
      Add('.Align.VerticalLeading');
    end;
  if ShouldEmit(FWordWrap, FWordWrapSet, FWordWrapDirty) then
  begin
    if FWordWrap then
      Add('.WordWrap')
    else
      Add('.WordWrap(False)');
  end;
  if ShouldEmit(FMaxLines <> 0, FMaxSet, FMaxDirty) then
    Add('.MaxLines(' + IntToStr(FMaxLines) + ')');
  if ShouldEmit(FTrim <> 0, FTrimSet, FTrimDirty) then
    case FTrim of
      1: Add('.Trimming.Character');
      2: Add('.Trimming.Word');
    else
      Add('.Trimming.None');
    end;
  if ShouldEmit(FLength <> 0, FLengthSet, FLengthDirty) then
    Add('.TextLength(' + SizeText(FLength) + ')');

  if not FMultiline then
  begin
    Result := '.Text';
    for LCall in LCalls do
      Result := Result + LCall;
    Result := Result + '.Done';
    Exit;
  end;

  Result := '.Text';
  for LCall in LCalls do
    Result := Result + sLineBreak + FIndent + LCall;
  Result := Result + sLineBreak + FIndent + '.Done';
end;

procedure ApplyWeightFace(AButton: TNeoTextButton; AIndex: Integer);
var
  LFont: TNeoFontBuilder<TNeoTextButton>;
begin
  if AButton = nil then
    Exit;
  LFont := AButton.Text.Font;
  case AIndex of
    0: LFont := LFont.Weight.Thin;
    1: LFont := LFont.Weight(200);
    2: LFont := LFont.Weight.Light;
    4: LFont := LFont.Weight.Medium;
    5: LFont := LFont.Weight.SemiBold;
    6: LFont := LFont.Weight.Bold;
    7: LFont := LFont.Weight.ExtraBold;
    8: LFont := LFont.Weight.Black;
    9: LFont := LFont.Weight(1000);
  else
    LFont := LFont.Weight.Normal;
  end;
  LFont.Size(13).Done.Done;
end;

procedure TNeoTextWizard.BuildUI;
var
  LRoot, LBox, LHost, LLeft, LRight, LChips, LBand, LCol: TNeoRectangle;
  LScroll: TNeoScroll;
  LPreview: TNeoText;
  LEdit: TNeoEdit;
  LWrap: TNeoCheckBox;
  LColor: TNeoColorSelect;
  LBtn, LOk, LCancel: TNeoTextButton;
  LBar: TNeoRectangle;
  I: Integer;

  function AddLabel(AParent: TNeoCoreControl; const ACaption: string): TNeoText;
  begin
    Result := Widget.Text;
    AParent.Child(Result);
    Result.Caption(ACaption);
    Result.Text.Font.Size(12).Color($FF334155).Weight.Medium.Done.Done;
    Result.Align.Top;
    Result.Height(18);
    Result.Margins(4, 0, 4, 0);
  end;

  procedure AddChoices(AParent: TNeoRectangle; const ACaption: string; const ANames: array of string;
    AClick: TNotifyEvent; var AStore: array of TObject; AButtonWidth: Single);
  var
    N: Integer;
    LRow: TNeoRectangle;
    LItem: TNeoTextButton;
  begin
    AddLabel(AParent, ACaption);
    LRow := Widget.Rectangle;
    AParent.Child(LRow);
    LRow.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
    LRow.Align.Top;
    LRow.Height(40);
    LRow.Margins(0, 2, 0, 0);
    for N := 0 to High(ANames) do
    begin
      LItem := Widget.TextButton;
      LRow.Child(LItem);
      LItem.Caption(ANames[N]);
      LItem.Tag(N);
      LItem.OnClick(AClick);
      LItem.Align.Left;
      LItem.Width(AButtonWidth);
      LItem.Margins(2, 0, 2, 0);
      AStore[N] := LItem;
    end;
  end;

  function AddBand: TNeoRectangle;
  begin
    Result := Widget.Rectangle;
    LScroll.Child(Result);
    Result.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
    Result.Align.Top;
    Result.Height(64);
    Result.Margins(0, 8, 0, 0);
  end;

  function AddColumn(ABand: TNeoRectangle; AWidth: Single): TNeoRectangle;
  begin
    Result := Widget.Rectangle;
    ABand.Child(Result);
    Result.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
    if AWidth > 0 then
    begin
      Result.Align.Left;
      Result.Width(AWidth);
    end
    else
      Result.Align.Client;
  end;

begin
  FOk := False;
  FChain := '';
  Caption := 'Text';
  BorderStyle := TFmxFormBorderStyle.Sizeable;
  Width := 760;
  Height := 640;
  Left := Round((Screen.Width - Width) / 2);
  Top := Round((Screen.Height - Height) / 2);

  LRoot := Widget.Rectangle;
  AddChild(LRoot);
  FRoot := LRoot;
  LRoot.Align.Client;
  LRoot.Background.Color(TAlphaColors.White).Thickness(0).Elevation(0).Done;

  LRoot.Child(
    Widget.Text
      .Caption('Text')
      .Text.Font.Size(22).Color(TAlphaColors.Black).Weight.SemiBold.Done.Done
      .Align.Top
      .Height(36)
      .Margins(16, 12, 16, 0));

  LBox := Widget.Rectangle;
  LRoot.Child(LBox);
  LBox.Background.Color($FFF8FAFC).Radius(12).BorderColor($FFD1D5DB).Thickness(1).Elevation(0).Done;
  LBox.ClipChildren(True);
  LBox.Align.Top;
  LBox.Height(132);
  LBox.Margins(16, 8, 16, 4);

  LChips := Widget.Rectangle;
  LBox.Child(LChips);
  FPreviewBar := LChips;
  LChips.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
  LChips.Align.Top;
  LChips.Height(30);
  LChips.Margins(8, 6, 8, 0);

  LPreview := Widget.Text;
  LBox.Child(LPreview);
  FPreview := LPreview;
  LPreview.Align.Client;
  LPreview.Margins(12, 10, 12, 10);

  LScroll := Widget.Layout.Scroll;
  LRoot.Child(LScroll);
  LScroll.ScrollVertical;
  LScroll.ScrollBar.Side.Overlay.AutoHide(False).Done;
  LScroll.Align.Client;
  LScroll.Margins(12, 4, 12, 4);

  AddLabel(LScroll, 'Content (.Text)');
  FLangs := TNeoLangRowEditor.Create;
  FLangs.OnChanged := ContentChanged;
  FLangs.Attach(LScroll);

  LBand := AddBand;
  LBand.Height(68);
  LCol := AddColumn(LBand, 220);
  LWrap := Widget.CheckBox;
  LCol.Child(LWrap);
  FWrapCheck := LWrap;
  LWrap.Text('Word wrap');
  LWrap.OnChange(WrapChanged);
  LWrap.Align.Bottom;
  LWrap.Height(40);
  LWrap.Margins(4, 0, 4, 2);

  LCol := AddColumn(LBand, 240);
  AddLabel(LCol, 'Max lines');
  LEdit := Widget.Edit;
  LCol.Child(LEdit);
  FMaxEdit := LEdit;
  LEdit.Prompt.Inner;
  LEdit.Decoration.Prompt.Caption('0 = no limit').Done.Done;
  LEdit.OnChange(MaxChanged);
  LEdit.Theme.Ignore.Done;
  LEdit.Align.Top;
  LEdit.Height(40);
  LEdit.Margins(4, 2, 4, 0);

  LCol := AddColumn(LBand, 0);
  AddLabel(LCol, 'TextLength');
  LEdit := Widget.Edit;
  LCol.Child(LEdit);
  FLengthEdit := LEdit;
  LEdit.Prompt.Inner;
  LEdit.Decoration.Prompt.Caption('0 turns it off').Done.Done;
  LEdit.OnChange(LengthChanged);
  LEdit.Theme.Ignore.Done;
  LEdit.Align.Top;
  LEdit.Height(40);
  LEdit.Margins(4, 2, 4, 0);

  LBand := AddBand;
  LCol := AddColumn(LBand, 370);
  AddChoices(LCol, 'Horizontal', cHorzNames, PickHorz, FHorzChoices, 114);
  LCol := AddColumn(LBand, 0);
  AddChoices(LCol, 'Vertical', cVertNames, PickVert, FVertChoices, 114);

  LBand := AddBand;
  LCol := AddColumn(LBand, 370);
  AddChoices(LCol, 'Trimming', cTrimNames, PickTrim, FTrimChoices, 114);
  LCol := AddColumn(LBand, 0);
  AddChoices(LCol, 'Style', cStyleNames, PickStyle, FStyleChoices, 114);

  LBand := AddBand;
  LBand.Height(68);
  LCol := AddColumn(LBand, 280);
  AddLabel(LCol, 'Family');
  LEdit := Widget.Edit;
  LCol.Child(LEdit);
  FFamilyEdit := LEdit;
  LEdit.OnChange(FamilyChanged);
  LEdit.Theme.Ignore.Done;
  LEdit.Align.Top;
  LEdit.Height(40);
  LEdit.Margins(4, 2, 4, 0);

  LCol := AddColumn(LBand, 140);
  AddLabel(LCol, 'Size');
  LEdit := Widget.Edit;
  LCol.Child(LEdit);
  FSizeEdit := LEdit;
  LEdit.OnChange(SizeChanged);
  LEdit.Theme.Ignore.Done;
  LEdit.Align.Top;
  LEdit.Height(40);
  LEdit.Margins(4, 2, 4, 0);

  LCol := AddColumn(LBand, 0);
  AddLabel(LCol, 'Color');
  LColor := Widget.ColorSelect;
  LCol.Child(LColor);
  FColorPick := LColor;
  LColor.ShowOpacity(True);
  LColor.OnChange(procedure(AColor: TAlphaColor)
    begin
      if FApplying then
        Exit;
      FColor := AColor;
      FColorDirty := True;
      ApplyPreview;
    end);
  LColor.Theme.Ignore.Done;
  LColor.Background.Thickness(0).Elevation(0).Done;
  LColor.Align.Top;
  LColor.Height(36);
  LColor.Margins(4, 4, 4, 0);

  AddLabel(LScroll, 'Weight');
  LHost := Widget.Rectangle;
  LScroll.Child(LHost);
  LHost.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
  LHost.Align.Top;
  LHost.Height(72);
  LHost.Margins(0, 2, 0, 0);
  LLeft := Widget.Rectangle;
  LRight := Widget.Rectangle;
  LHost.Child(LLeft);
  LHost.Child(LRight);
  LLeft.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
  LLeft.Align.Top;
  LLeft.Height(36);
  LRight.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
  LRight.Align.Top;
  LRight.Height(36);
  for I := 0 to 9 do
  begin
    LBtn := Widget.TextButton;
    if I < 5 then
      LLeft.Child(LBtn)
    else
      LRight.Child(LBtn);
    LBtn.Caption(cWeightNames[I]);
    LBtn.Tag(I);
    ApplyWeightFace(LBtn, I);
    LBtn.OnClick(PickWeight);
    LBtn.Align.Left;
    LBtn.Width(132);
    LBtn.Height(32);
    LBtn.Margins(2, 2, 2, 2);
    FWeightChoices[I] := LBtn;
  end;

  LBar := Widget.Rectangle;
  LRoot.Child(LBar);
  LBar.Background.Color(TAlphaColors.White).Thickness(0).Elevation(0).Done;
  LBar.Align.Bottom;
  LBar.Height(64);
  LBar.Margins(16, 0, 16, 8);

  LCancel := Widget.TextButton;
  LBar.Child(LCancel);
  LCancel.Caption('Cancel');
  LCancel.OnClick(DoCancel);
  LCancel.Align.Left;
  LCancel.Width(140);
  LCancel.Margins(0, 8, 8, 8);

  LOk := Widget.TextButton;
  LBar.Child(LOk);
  LOk.Caption('OK');
  LOk.OnClick(DoOk);
  LOk.Align.Right;
  LOk.Width(140);
  LOk.Margins(8, 8, 0, 8);

  ApplyControls;
end;

end.
