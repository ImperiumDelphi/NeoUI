unit NeoUI.Metrics.Wizard;

{ Wizard visual de .Margins e .Radius. O preview e um retangulo dentro de um container. }

interface

uses
  System.Classes,
  NeoUI.Form;

type
  TNeoMetricKind = (mkMargins, mkRadius);

  TNeoMetricWizard = class(TNeoCustomForm)
  private
    FOk: Boolean;
    FChain: string;
    FKind: TNeoMetricKind;
    FMethod: string;
    FApplying: Boolean;
    FRoot: TObject;
    FChild: TObject;
    FAllEdit: TObject;
    FEdits: array[0..3] of TObject;
    FV: array[0..3] of Single;
    procedure ApplyPreview;
    procedure AllChanged(Sender: TObject);
    procedure SideChanged(Sender: TObject);
    procedure DoOk(Sender: TObject);
    procedure DoCancel(Sender: TObject);
    function ValueText(AValue: Single): string;
    procedure ReadValues(const ABlock: string);
  public
    procedure UseKind(AKind: TNeoMetricKind);
    procedure UseMethod(const AName: string);
    procedure LoadBlock(const ABlock: string);
    procedure BuildUI;
    property Ok: Boolean read FOk;
    property Chain: string read FChain;
  end;

  TNeoMarginsWizard = class(TNeoMetricWizard)
  end;

  TNeoRadiusWizard = class(TNeoMetricWizard)
  end;

implementation

uses
  System.SysUtils,
  System.Math,
  System.UITypes,
  FMX.Types,
  FMX.Forms,
  NeoUI.Objects,
  NeoUI.Widget,
  NeoUI.Edit,
  NeoUI.Buttons,
  NeoUI.Text;

const
  cMarginNames: array[0..3] of string = ('Left', 'Top', 'Right', 'Bottom');
  cRadiusNames: array[0..3] of string = ('Top left', 'Top right', 'Bottom right', 'Bottom left');

function TNeoMetricWizard.ValueText(AValue: Single): string;
begin
  if Abs(AValue - Round(AValue)) < 0.001 then
    Result := IntToStr(Round(AValue))
  else
    Result := FormatFloat('0.##', AValue, TFormatSettings.Invariant);
end;

function TryNum(const AText: string; out AValue: Single): Boolean;
var
  LText: string;
begin
  LText := Trim(AText).Replace(',', '.');
  Result := (LText <> '') and TryStrToFloat(LText, AValue, TFormatSettings.Invariant);
end;

procedure TNeoMetricWizard.ReadValues(const ABlock: string);
var
  I, LStart, LDepth: Integer;
  LInner, LToken: string;
  LInStr: Boolean;
  LNums: array[0..3] of Single;
  LCount: Integer;
begin
  for I := 0 to 3 do
    FV[I] := 0;
  I := Pos('(', ABlock);
  if I = 0 then
    Exit;
  Inc(I);
  LStart := I;
  LDepth := 1;
  LInStr := False;
  while I <= Length(ABlock) do
  begin
    if LInStr then
    begin
      if ABlock[I] = '''' then
        LInStr := False;
    end
    else if ABlock[I] = '''' then
      LInStr := True
    else if ABlock[I] = '(' then
      Inc(LDepth)
    else if ABlock[I] = ')' then
    begin
      Dec(LDepth);
      if LDepth = 0 then
        Break;
    end;
    Inc(I);
  end;
  LInner := Copy(ABlock, LStart, I - LStart);
  LCount := 0;
  LToken := '';
  LDepth := 0;
  LInStr := False;
  for I := 1 to Length(LInner) + 1 do
  begin
    if (I <= Length(LInner)) and (LDepth = 0) and (not LInStr) and (LInner[I] = ',') then
    begin
      if (LCount <= 3) and TryNum(LToken, LNums[LCount]) then
        Inc(LCount);
      LToken := '';
    end
    else if I <= Length(LInner) then
    begin
      if LInStr then
      begin
        if LInner[I] = '''' then
          LInStr := False;
      end
      else if LInner[I] = '''' then
        LInStr := True
      else if LInner[I] = '(' then
        Inc(LDepth)
      else if LInner[I] = ')' then
        Dec(LDepth);
      LToken := LToken + LInner[I];
    end
    else if (LCount <= 3) and TryNum(LToken, LNums[LCount]) then
      Inc(LCount);
  end;
  if LCount = 1 then
  begin
    for I := 0 to 3 do
      FV[I] := LNums[0];
  end
  else
    for I := 0 to LCount - 1 do
      if I <= 3 then
        FV[I] := LNums[I];
end;

procedure TNeoMetricWizard.UseKind(AKind: TNeoMetricKind);
begin
  FKind := AKind;
  FMethod := '';
end;

procedure TNeoMetricWizard.UseMethod(const AName: string);
begin
  FMethod := AName;
end;

procedure TNeoMetricWizard.LoadBlock(const ABlock: string);
begin
  ReadValues(ABlock);
end;

procedure TNeoMetricWizard.ApplyPreview;
var
  LChild: TNeoRectangle;
begin
  LChild := TNeoRectangle(FChild);
  if LChild = nil then
    Exit;
  if FKind = mkMargins then
  begin
    LChild.Margins(FV[0], FV[1], FV[2], FV[3]);
    LChild.Background.Color($FF2563EB).Radius(10).Done;
  end
  else
  begin
    LChild.Margins(28, 28, 28, 28);
    LChild.Background.Color($FF2563EB).Radius(FV[0], FV[1], FV[2], FV[3]).Done;
  end;
end;

procedure TNeoMetricWizard.AllChanged(Sender: TObject);
var
  LValue: Single;
  I: Integer;
begin
  if FApplying then
    Exit;
  if not TryNum(TNeoEdit(FAllEdit).Text, LValue) then
    Exit;
  FApplying := True;
  try
    for I := 0 to 3 do
    begin
      FV[I] := LValue;
      TNeoEdit(FEdits[I]).Text(ValueText(LValue));
    end;
    ApplyPreview;
  finally
    FApplying := False;
  end;
end;

procedure TNeoMetricWizard.SideChanged(Sender: TObject);
var
  I, LIndex: Integer;
  LValue: Single;
  LSame: Boolean;
begin
  if FApplying or (Sender = nil) then
    Exit;
  LIndex := TNeoEdit(Sender).Tag;
  if (LIndex < 0) or (LIndex > 3) then
    Exit;
  if not TryNum(TNeoEdit(Sender).Text, LValue) then
    Exit;
  if SameText(FMethod, 'MenuCornerRadius') then
  begin
    FApplying := True;
    try
      for I := 0 to 3 do
      begin
        FV[I] := LValue;
        if FEdits[I] <> Sender then
          TNeoEdit(FEdits[I]).Text(ValueText(LValue));
      end;
      TNeoEdit(FAllEdit).Text(ValueText(LValue));
      ApplyPreview;
    finally
      FApplying := False;
    end;
    Exit;
  end;
  FV[LIndex] := LValue;
  LSame := True;
  for I := 1 to 3 do
    if not SameValue(FV[I], FV[0], 0.01) then
      LSame := False;
  FApplying := True;
  try
    if LSame then
      TNeoEdit(FAllEdit).Text(ValueText(FV[0]))
    else
      TNeoEdit(FAllEdit).Text('');
    ApplyPreview;
  finally
    FApplying := False;
  end;
end;

procedure TNeoMetricWizard.DoCancel(Sender: TObject);
begin
  FOk := False;
  Close;
end;

procedure TNeoMetricWizard.DoOk(Sender: TObject);
var
  LName: string;
  LSame: Boolean;
  I: Integer;
begin
  if FKind = mkMargins then
    LName := 'Margins'
  else if FMethod <> '' then
    LName := FMethod
  else
    LName := 'Radius';
  LSame := True;
  for I := 1 to 3 do
    if not SameValue(FV[I], FV[0], 0.01) then
      LSame := False;
  if LSame or SameText(LName, 'MenuCornerRadius') then
    FChain := '.' + LName + '(' + ValueText(FV[0]) + ')'
  else
    FChain := '.' + LName + '(' + ValueText(FV[0]) + ', ' + ValueText(FV[1]) + ', ' +
      ValueText(FV[2]) + ', ' + ValueText(FV[3]) + ')';
  FOk := True;
  Close;
end;

procedure TNeoMetricWizard.BuildUI;
const
  cMarginTitle = 'Margins';
  cRadiusTitle = 'Radius';
var
  LRoot, LBox, LChild, LRow, LCol: TNeoRectangle;
  LEdit: TNeoEdit;
  LOk, LCancel: TNeoTextButton;
  LBar: TNeoRectangle;
  LTitle: string;
  I: Integer;
  LSame: Boolean;

  function SideName(AIndex: Integer): string;
  begin
    if FKind = mkMargins then
      Result := cMarginNames[AIndex]
    else
      Result := cRadiusNames[AIndex];
  end;

begin
  FOk := False;
  FChain := '';
  if FKind = mkMargins then
    LTitle := cMarginTitle
  else if FMethod <> '' then
    LTitle := FMethod
  else
    LTitle := cRadiusTitle;
  Caption := LTitle;
  BorderStyle := TFmxFormBorderStyle.Sizeable;
  Width := 560;
  Height := 468;
  Left := Round((Screen.Width - Width) / 2);
  Top := Round((Screen.Height - Height) / 2);

  LRoot := Widget.Rectangle;
  AddChild(LRoot);
  FRoot := LRoot;
  LRoot.Align.Client;
  LRoot.Background.Color(TAlphaColors.White).Thickness(0).Elevation(0).Done;

  LRoot.Child(
    Widget.Text
      .Caption(LTitle)
      .Text.Font.Size(22).Color(TAlphaColors.Black).Weight.SemiBold.Done.Done
      .Align.Top
      .Height(36)
      .Margins(16, 12, 16, 0));

  LBox := Widget.Rectangle;
  LRoot.Child(LBox);
  LBox.Background.Color($FFE2E8F0).Radius(12).BorderColor($FFCBD5E1).Thickness(1).Elevation(0).Done;
  LBox.ClipChildren(True);
  LBox.Align.Top;
  LBox.Height(148);
  LBox.Margins(16, 8, 16, 4);

  LChild := Widget.Rectangle;
  LBox.Child(LChild);
  FChild := LChild;
  LChild.Align.Client;
  LChild.Background.Color($FF2563EB).Radius(10).Done;

  LRoot.Child(
    Widget.Text
      .Caption('All equal')
      .Text.Font.Size(13).Color($FF334155).Weight.Medium.Done.Done
      .Align.Top
      .Height(20)
      .Margins(16, 8, 16, 0));

  LEdit := Widget.Edit;
  LRoot.Child(LEdit);
  FAllEdit := LEdit;
  LEdit.OnChange(AllChanged);
  LEdit.Theme.Ignore.Done;
  LEdit.Align.Top;
  LEdit.Height(44);
  LEdit.Margins(16, 2, 16, 0);

  LRow := Widget.Rectangle;
  LRoot.Child(LRow);
  LRow.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
  LRow.Align.Top;
  LRow.Height(72);
  LRow.Margins(12, 8, 12, 0);

  for I := 0 to 3 do
  begin
    LCol := Widget.Rectangle;
    LRow.Child(LCol);
    LCol.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
    LCol.Align.Left;
    LCol.Width(124);
    LCol.Margins(4, 0, 4, 0);

    LCol.Child(
      Widget.Text
        .Caption(SideName(I))
        .Text.Font.Size(12).Color($FF334155).Weight.Medium.Done.Done
        .Align.Top
        .Height(18));

    LEdit := Widget.Edit;
    LCol.Child(LEdit);
    FEdits[I] := LEdit;
    LEdit.Tag(I);
    LEdit.OnChange(SideChanged);
    LEdit.Theme.Ignore.Done;
    LEdit.Align.Top;
    LEdit.Height(44);
    LEdit.Margins(0, 2, 0, 0);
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

  FApplying := True;
  try
    LSame := True;
    for I := 1 to 3 do
      if not SameValue(FV[I], FV[0], 0.01) then
        LSame := False;
    for I := 0 to 3 do
      TNeoEdit(FEdits[I]).Text(ValueText(FV[I]));
    if LSame then
      TNeoEdit(FAllEdit).Text(ValueText(FV[0]))
    else
      TNeoEdit(FAllEdit).Text('');
  finally
    FApplying := False;
  end;
  ApplyPreview;
end;

end.
