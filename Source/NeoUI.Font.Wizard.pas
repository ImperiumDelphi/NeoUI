unit NeoUI.Font.Wizard;

{ Wizard de .Font: Family, Size, Color, Weight e Style.
  Grava só o canal que já estava escrito ou que saiu do padrão. }

interface

uses
  System.Classes,
  System.UITypes,
  System.Skia,
  NeoUI.Form;

type
  TNeoFontWizard = class(TNeoCustomForm)
  private
    FOk: Boolean;
    FChain: string;
    FMultiline: Boolean;
    FIndent: string;
    FApplying: Boolean;
    FRoot: TObject;
    FFamilyEdit: TObject;
    FSizeEdit: TObject;
    FColorPick: TObject;
    FWeightButton: TObject;
    FStyleButton: TObject;
    FWeightList: TObject;
    FStyleList: TObject;
    FWeightChoices: array[0..9] of TObject;
    FStyleChoices: array[0..2] of TObject;
    FPreview: TObject;
    FFamily: string;
    FSize: Single;
    FColor: TAlphaColor;
    FWeight: TSkFontWeight;
    FSlant: TSkFontSlant;
    FFamilySet: Boolean;
    FSizeSet: Boolean;
    FColorSet: Boolean;
    FWeightSet: Boolean;
    FStyleSet: Boolean;
    FFamilyDirty: Boolean;
    FSizeDirty: Boolean;
    FColorDirty: Boolean;
    FWeightDirty: Boolean;
    FStyleDirty: Boolean;
    procedure ResetValues;
    procedure ReadFamily(const AText: string; AIndex: Integer);
    procedure ReadSize(const AText: string; AIndex: Integer);
    procedure ReadColor(const AText: string; AIndex: Integer);
    procedure ReadWeight(const AText: string; AIndex: Integer);
    procedure ReadStyle(const AText: string; AIndex: Integer);
    function WeightIndex: Integer;
    function StyleIndex: Integer;
    procedure ApplyControls;
    procedure ReadControls;
    procedure ApplyPreview;
    procedure FamilyChanged(Sender: TObject);
    procedure SizeChanged(Sender: TObject);
    procedure ToggleWeight(Sender: TObject);
    procedure ToggleStyle(Sender: TObject);
    procedure PickWeight(Sender: TObject);
    procedure PickStyle(Sender: TObject);
    procedure ShowChoiceList(AButton, AList: TObject; ASelected: Integer; const AChoices: array of TObject);
    procedure HideChoiceLists;
    function MakeChoiceList(const ANames: array of string; APick: TNotifyEvent; AWeight: Boolean): TObject;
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
  FMX.Types,
  FMX.Forms,
  NeoUI.Objects,
  NeoUI.Widget,
  NeoUI.Edit,
  NeoUI.Buttons,
  NeoUI.ColorSelect,
  NeoUI.Text,
  NeoUI.Layouts,
  NeoUI.CoreText,
  NeoUI.IDE.ColorDSL;

const
  cWeightNames: array[0..9] of string = (
    'Thin', 'ExtraLight (200)', 'Light', 'Normal', 'Medium',
    'SemiBold', 'Bold', 'ExtraBold', 'Black', 'ExtraBlack (1000)');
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

destructor TNeoFontWizard.Destroy;
begin
  FreeAndNil(FRoot);
  FFamilyEdit := nil;
  FSizeEdit := nil;
  FColorPick := nil;
  FWeightButton := nil;
  FStyleButton := nil;
  FWeightList := nil;
  FStyleList := nil;
  FPreview := nil;
  inherited;
end;

procedure TNeoFontWizard.ResetValues;
begin
  FFamily := 'Inter';
  FSize := 14;
  FColor := TAlphaColors.Black;
  FWeight := TSkFontWeight.Normal;
  FSlant := TSkFontSlant.Upright;
  FFamilySet := False;
  FSizeSet := False;
  FColorSet := False;
  FWeightSet := False;
  FStyleSet := False;
  FFamilyDirty := False;
  FSizeDirty := False;
  FColorDirty := False;
  FWeightDirty := False;
  FStyleDirty := False;
end;

procedure TNeoFontWizard.ReadFamily(const AText: string; AIndex: Integer);
var
  J: Integer;
begin
  J := AIndex + Length('.family');
  while (J <= Length(AText)) and (AText[J] <= ' ') do
    Inc(J);
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  FFamily := Trim(UnquotePascal(ReadArg(AText, J)));
  if FFamily = '' then
    FFamily := 'Inter';
  FFamilySet := True;
end;

procedure TNeoFontWizard.ReadSize(const AText: string; AIndex: Integer);
var
  J: Integer;
  LValue: Single;
begin
  J := AIndex + Length('.size');
  while (J <= Length(AText)) and (AText[J] <= ' ') do
    Inc(J);
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  if TryParseSize(ReadArg(AText, J), LValue) then
  begin
    FSize := LValue;
    FSizeSet := True;
  end;
end;

procedure TNeoFontWizard.ReadColor(const AText: string; AIndex: Integer);
var
  J: Integer;
  LColor: TAlphaColor;
begin
  J := AIndex + Length('.color');
  while (J <= Length(AText)) and (AText[J] <= ' ') do
    Inc(J);
  if (J > Length(AText)) or (AText[J] <> '(') then
    Exit;
  if NeoUITryColorFromText(ReadArg(AText, J), LColor) then
  begin
    FColor := LColor;
    FColorSet := True;
  end;
end;

procedure TNeoFontWizard.ReadWeight(const AText: string; AIndex: Integer);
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
  J := AIndex + Length('.weight');
  while (J <= Length(AText)) and (AText[J] <= ' ') do
    Inc(J);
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

procedure TNeoFontWizard.ReadStyle(const AText: string; AIndex: Integer);
var
  J: Integer;
begin
  J := AIndex + Length('.style');
  while (J <= Length(AText)) and (AText[J] <= ' ') do
    Inc(J);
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

procedure TNeoFontWizard.LoadBlock(const ABlock: string);
var
  I: Integer;
begin
  ResetValues;
  I := 1;
  while I <= Length(ABlock) do
  begin
    if MatchToken(ABlock, I, '.family') then
      ReadFamily(ABlock, I)
    else if MatchToken(ABlock, I, '.size') then
      ReadSize(ABlock, I)
    else if MatchToken(ABlock, I, '.color') then
      ReadColor(ABlock, I)
    else if MatchToken(ABlock, I, '.weight') then
      ReadWeight(ABlock, I)
    else if MatchToken(ABlock, I, '.style') then
      ReadStyle(ABlock, I);
    Inc(I);
  end;
end;

procedure TNeoFontWizard.UseLayout(AMultiline: Boolean; const AIndent: string);
begin
  FMultiline := AMultiline;
  FIndent := AIndent;
  if FMultiline and (FIndent = '') then
    FIndent := '   ';
end;

function TNeoFontWizard.WeightIndex: Integer;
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

function TNeoFontWizard.StyleIndex: Integer;
begin
  case FSlant of
    TSkFontSlant.Italic: Result := 1;
    TSkFontSlant.Oblique: Result := 2;
  else
    Result := 0;
  end;
end;

procedure TNeoFontWizard.ApplyPreview;
var
  LFont: TNeoFontBuilder<TNeoText>;
  LText: TNeoText;
begin
  LText := TNeoText(FPreview);
  if LText = nil then
    Exit;
  LFont := LText.Text.Font.Family(FFamily).Size(FSize).Color(FColor);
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
    TSkFontSlant.Italic: LFont.Style.Italic.Done.Align.HorizontalCenter.Align.VerticalCenter.Done;
    TSkFontSlant.Oblique: LFont.Style.Oblique.Done.Align.HorizontalCenter.Align.VerticalCenter.Done;
  else
    LFont.Style.Upright.Done.Align.HorizontalCenter.Align.VerticalCenter.Done;
  end;
end;

procedure TNeoFontWizard.ApplyControls;
begin
  FApplying := True;
  try
    TNeoEdit(FFamilyEdit).Text(FFamily);
    TNeoEdit(FSizeEdit).Text(SizeText(FSize));
    TNeoColorSelect(FColorPick).Color(FColor);
    if FWeightButton <> nil then
    begin
      TNeoTextButton(FWeightButton).Caption(cWeightNames[WeightIndex]);
      ApplyWeightFace(TNeoTextButton(FWeightButton), WeightIndex);
    end;
    if FStyleButton <> nil then
      TNeoTextButton(FStyleButton).Caption(cStyleNames[StyleIndex]);
    HideChoiceLists;
    ApplyPreview;
  finally
    FApplying := False;
  end;
end;

procedure TNeoFontWizard.ReadControls;
var
  LSize: Single;
begin
  FFamily := Trim(TNeoEdit(FFamilyEdit).Text);
  if FFamily = '' then
    FFamily := 'Inter';
  if TryParseSize(TNeoEdit(FSizeEdit).Text, LSize) then
    FSize := LSize;
  FColor := TNeoColorSelect(FColorPick).PropColor;
end;

procedure TNeoFontWizard.FamilyChanged(Sender: TObject);
begin
  if FApplying then
    Exit;
  FFamilyDirty := True;
  ReadControls;
  ApplyPreview;
end;

procedure TNeoFontWizard.SizeChanged(Sender: TObject);
begin
  if FApplying then
    Exit;
  FSizeDirty := True;
  ReadControls;
  ApplyPreview;
end;

procedure TNeoFontWizard.HideChoiceLists;
begin
  if FWeightList <> nil then
    TNeoRectangle(FWeightList).Visible(False);
  if FStyleList <> nil then
    TNeoRectangle(FStyleList).Visible(False);
end;

procedure TNeoFontWizard.ShowChoiceList(AButton, AList: TObject; ASelected: Integer;
  const AChoices: array of TObject);
var
  LButton: TNeoTextButton;
  LList: TNeoRectangle;
  LRoot: TNeoRectangle;
  LY: Single;
  I: Integer;
begin
  HideChoiceLists;
  LButton := TNeoTextButton(AButton);
  LList := TNeoRectangle(AList);
  LRoot := TNeoRectangle(FRoot);
  LList.Width(LButton.PropWidth);
  LY := LButton.PropY + LButton.PropHeight + 4;
  if LY + LList.PropHeight > LRoot.PropHeight - 8 then
    LY := LButton.PropY - LList.PropHeight - 4;
  if LY < 8 then
    LY := 8;
  LList.Pos(LButton.PropX, LY);
  for I := 0 to High(AChoices) do
    if I = ASelected then
      TNeoTextButton(AChoices[I]).Background.Color($FFDBEAFE).Radius(8).Thickness(0).Elevation(0).Done
    else
      TNeoTextButton(AChoices[I]).Background.Color(TAlphaColors.White).Radius(8).Thickness(0).Elevation(0).Done;
  LList.Visible(True);
  LList.BringToFront;
end;

procedure TNeoFontWizard.ToggleWeight(Sender: TObject);
begin
  if (FWeightList <> nil) and TNeoRectangle(FWeightList).PropVisible then
  begin
    TNeoRectangle(FWeightList).Visible(False);
    Exit;
  end;
  ShowChoiceList(FWeightButton, FWeightList, WeightIndex, FWeightChoices);
end;

procedure TNeoFontWizard.ToggleStyle(Sender: TObject);
begin
  if (FStyleList <> nil) and TNeoRectangle(FStyleList).PropVisible then
  begin
    TNeoRectangle(FStyleList).Visible(False);
    Exit;
  end;
  ShowChoiceList(FStyleButton, FStyleList, StyleIndex, FStyleChoices);
end;

procedure TNeoFontWizard.PickWeight(Sender: TObject);
begin
  if FApplying then
    Exit;
  FWeightDirty := True;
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
  TNeoTextButton(FWeightButton).Caption(cWeightNames[WeightIndex]);
  ApplyWeightFace(TNeoTextButton(FWeightButton), WeightIndex);
  HideChoiceLists;
  ApplyPreview;
end;

procedure TNeoFontWizard.PickStyle(Sender: TObject);
begin
  if FApplying then
    Exit;
  FStyleDirty := True;
  case TNeoTextButton(Sender).Tag of
    1: FSlant := TSkFontSlant.Italic;
    2: FSlant := TSkFontSlant.Oblique;
  else
    FSlant := TSkFontSlant.Upright;
  end;
  TNeoTextButton(FStyleButton).Caption(cStyleNames[StyleIndex]);
  HideChoiceLists;
  ApplyPreview;
end;

procedure TNeoFontWizard.DoOk(Sender: TObject);
begin
  ReadControls;
  FChain := BuildChain;
  FOk := True;
  Close;
end;

procedure TNeoFontWizard.DoCancel(Sender: TObject);
begin
  FOk := False;
  FChain := '';
  Close;
end;

function TNeoFontWizard.ShouldEmit(ADiffers, ASet, ADirty: Boolean): Boolean;
begin
  if ADiffers then
    Result := True
  else
    Result := ASet and not ADirty;
end;

function TNeoFontWizard.BuildChain: string;
var
  LCalls: TArray<string>;
  LCall: string;

  procedure Add(const ACall: string);
  begin
    SetLength(LCalls, Length(LCalls) + 1);
    LCalls[High(LCalls)] := ACall;
  end;

begin
  if ShouldEmit(not SameText(FFamily, 'Inter'), FFamilySet, FFamilyDirty) then
    Add('.Family(' + PascalString(FFamily) + ')');
  if ShouldEmit(Abs(FSize - 14) > 0.01, FSizeSet, FSizeDirty) then
    Add('.Size(' + SizeText(FSize) + ')');
  if ShouldEmit(FColor <> TAlphaColors.Black, FColorSet, FColorDirty) then
    Add('.Color(' + NeoUIAlphaColorLiteral(FColor) + ')');
  if ShouldEmit(FWeight <> TSkFontWeight.Normal, FWeightSet, FWeightDirty) then
    case FWeight of
      TSkFontWeight.Thin: Add('.Weight.Thin');
      TSkFontWeight.ExtraLight: Add('.Weight(200)');
      TSkFontWeight.Light: Add('.Weight.Light');
      TSkFontWeight.Medium: Add('.Weight.Medium');
      TSkFontWeight.SemiBold: Add('.Weight.SemiBold');
      TSkFontWeight.Bold: Add('.Weight.Bold');
      TSkFontWeight.ExtraBold: Add('.Weight.ExtraBold');
      TSkFontWeight.Black: Add('.Weight.Black');
      TSkFontWeight.ExtraBlack: Add('.Weight(1000)');
    else
      Add('.Weight.Normal');
    end;
  if ShouldEmit(FSlant <> TSkFontSlant.Upright, FStyleSet, FStyleDirty) then
    case FSlant of
      TSkFontSlant.Italic: Add('.Style.Italic');
      TSkFontSlant.Oblique: Add('.Style.Oblique');
    else
      Add('.Style.Upright');
    end;

  if not FMultiline then
  begin
    Result := '.Font';
    for LCall in LCalls do
      Result := Result + LCall;
    Result := Result + '.Done';
    Exit;
  end;

  Result := '.Font';
  for LCall in LCalls do
    Result := Result + sLineBreak + FIndent + LCall;
  Result := Result + sLineBreak + FIndent + '.Done';
end;

procedure ApplyWeightFace(AButton: TNeoTextButton; AIndex: Integer);
var
  LFont: TNeoFontBuilder<TNeoTextButton>;
begin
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
  LFont.Size(14).Done.Done;
end;

function TNeoFontWizard.MakeChoiceList(const ANames: array of string; APick: TNotifyEvent;
  AWeight: Boolean): TObject;
var
  LList, LLeft, LRight: TNeoRectangle;
  LScroll: TNeoScroll;
  LBtn: TNeoTextButton;
  I, LCount: Integer;
begin
  LList := Widget.Rectangle;
  TNeoRectangle(FRoot).Child(LList);
  LList.Align.None;
  LList.Visible(False);
  LList.HitTest(True);
  LCount := Length(ANames);
  LList.Width(440);
  if AWeight then
    LList.Height(5 * 40 + 12)
  else
    LList.Height(LCount * 40 + 8);
  LList.Background.Color(TAlphaColors.White).Radius(10).BorderColor($FFD1D5DB).Thickness(1).Elevation(2).Done;

  if AWeight then
  begin
    LLeft := Widget.Rectangle;
    LRight := Widget.Rectangle;
    LList.Child(LLeft);
    LList.Child(LRight);
    LLeft.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
    LLeft.Align.Left;
    LLeft.Width(220);
    LRight.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
    LRight.Align.Client;
  end
  else
  begin
    LLeft := nil;
    LRight := nil;
    LScroll := Widget.Layout.Scroll;
    LList.Child(LScroll);
    LScroll.ScrollVertical.Align.Client;
  end;

  for I := 0 to LCount - 1 do
  begin
    LBtn := Widget.TextButton;
    if AWeight then
    begin
      if I < 5 then
        LLeft.Child(LBtn)
      else
        LRight.Child(LBtn);
    end
    else
      LScroll.Child(LBtn);
    LBtn.Caption(ANames[I]);
    LBtn.Tag(I);
    if AWeight then
      ApplyWeightFace(LBtn, I);
    LBtn.OnClick(APick);
    LBtn.Theme.Ignore.Done;
    LBtn.Background.Color(TAlphaColors.White).Radius(8).Thickness(0).Elevation(0).Done;
    LBtn.Align.Top;
    LBtn.Height(36);
    LBtn.Margins(6, 2, 6, 0);
    if AWeight then
      FWeightChoices[I] := LBtn
    else
      FStyleChoices[I] := LBtn;
  end;
  Result := LList;
end;

procedure TNeoFontWizard.BuildUI;
var
  LRoot: TNeoRectangle;
  LPreview: TNeoText;
  LFamily: TNeoEdit;
  LSize: TNeoEdit;
  LColor: TNeoColorSelect;
  LWeight: TNeoTextButton;
  LStyle: TNeoTextButton;
  LOk: TNeoTextButton;
  LCancel: TNeoTextButton;
  LBar: TNeoRectangle;
begin
  FOk := False;
  FChain := '';
  Caption := 'Font';
  BorderStyle := TFmxFormBorderStyle.Sizeable;
  Width := 480;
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
      .Caption('Font')
      .Text.Font.Size(22).Color(TAlphaColors.Black).Weight.SemiBold.Done.Done
      .Align.Top
      .Height(36)
      .Margins(16, 16, 16, 0));

  LPreview := Widget.Text;
  LRoot.Child(
    Widget.Rectangle
      .Background.Color($FFF8FAFC).Radius(12).BorderColor($FFD1D5DB).Thickness(1).Elevation(0).Done
      .Align.Top
      .Height(100)
      .Margins(16, 12, 16, 4)
      .Child(LPreview));
  FPreview := LPreview;
  LPreview.Caption('Aa Bb 123');
  LPreview.Align.Client;

  LRoot.Child(
    Widget.Text
      .Caption('Color')
      .Text.Font.Size(13).Color($FF334155).Done.Done
      .Align.Top
      .Height(22)
      .Margins(16, 10, 16, 0));

  LColor := Widget.ColorSelect;
  LRoot.Child(LColor);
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
  LColor.Height(32);
  LColor.Margins(16, 4, 16, 0);

  LFamily := Widget.Edit;
  LRoot.Child(LFamily);
  FFamilyEdit := LFamily;
  LFamily.Prompt.Inside;
  LFamily.Decoration.Prompt.Caption('Family').Done.Done;
  LFamily.OnChange(FamilyChanged);
  LFamily.Theme.Ignore.Done;
  LFamily.Align.Top;
  LFamily.Height(46);
  LFamily.Margins(16, 8, 16, 0);

  LSize := Widget.Edit;
  LRoot.Child(LSize);
  FSizeEdit := LSize;
  LSize.Prompt.Inside;
  LSize.Decoration.Prompt.Caption('Size').Done.Done;
  LSize.OnChange(SizeChanged);
  LSize.Theme.Ignore.Done;
  LSize.Align.Top;
  LSize.Height(46);
  LSize.Margins(16, 8, 16, 0);

  LRoot.Child(
    Widget.Text
      .Caption('Weight')
      .Text.Font.Size(13).Color($FF334155).Done.Done
      .Align.Top
      .Height(22)
      .Margins(16, 10, 16, 0));

  LWeight := Widget.TextButton;
  LRoot.Child(LWeight);
  FWeightButton := LWeight;
  LWeight.Caption(cWeightNames[WeightIndex]);
  LWeight.OnClick(ToggleWeight);
  LWeight.Theme.Ignore.Done;
  LWeight.Background.Color(TAlphaColors.White).Radius(10).BorderColor($FFD1D5DB).Thickness(1).Elevation(0).Done;
  LWeight.Align.Top;
  LWeight.Height(40);
  LWeight.Margins(16, 4, 16, 0);
  FWeightList := MakeChoiceList(cWeightNames, PickWeight, True);

  LRoot.Child(
    Widget.Text
      .Caption('Style')
      .Text.Font.Size(13).Color($FF334155).Done.Done
      .Align.Top
      .Height(22)
      .Margins(16, 10, 16, 0));

  LStyle := Widget.TextButton;
  LRoot.Child(LStyle);
  FStyleButton := LStyle;
  LStyle.Caption(cStyleNames[StyleIndex]);
  LStyle.OnClick(ToggleStyle);
  LStyle.Theme.Ignore.Done;
  LStyle.Background.Color(TAlphaColors.White).Radius(10).BorderColor($FFD1D5DB).Thickness(1).Elevation(0).Done;
  LStyle.Align.Top;
  LStyle.Height(40);
  LStyle.Margins(16, 4, 16, 0);
  FStyleList := MakeChoiceList(cStyleNames, PickStyle, False);

  LBar := Widget.Rectangle;
  LRoot.Child(LBar);
  LBar.Background.Color(TAlphaColors.White).Thickness(0).Elevation(0).Done;
  LBar.Align.Bottom;
  LBar.Height(64);

  LCancel := Widget.TextButton;
  LBar.Child(LCancel);
  LCancel.Caption('Cancel');
  LCancel.OnClick(DoCancel);
  LCancel.Theme.Ignore.Done;
  LCancel.Background.Color($FFE2E8F0).Radius(10).Thickness(0).Elevation(0).Done;
  LCancel.Align.Left;
  LCancel.Width(140);
  LCancel.Height(40);
  LCancel.Margins(16, 12, 0, 12);

  LOk := Widget.TextButton;
  LBar.Child(LOk);
  LOk.Caption('OK');
  LOk.Text.Font.Color(TAlphaColors.White).Done.Done;
  LOk.OnClick(DoOk);
  LOk.Theme.Ignore.Done;
  LOk.Background.Color($FF6495ED).Radius(10).Thickness(0).Elevation(0).Done;
  LOk.Align.Right;
  LOk.Width(140);
  LOk.Height(40);
  LOk.Margins(0, 12, 16, 12);

  ApplyControls;
end;

end.
