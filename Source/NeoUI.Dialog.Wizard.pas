unit NeoUI.Dialog.Wizard;

{ Wizard de Dialogs.ShowMessage, Confirm, Warning, Success e Error.
  Titulo, texto e botoes aceitam varios idiomas. OnOk e OnCancel ja escritos ficam. }

interface

uses
  System.Classes,
  NeoUI.Form,
  NeoUI.LangSnippet,
  NeoUI.LangRows;

type
  TNeoDialogWizard = class(TNeoCustomForm)
  private
    FOk: Boolean;
    FChain: string;
    FMultiline: Boolean;
    FIndent: string;
    FApplying: Boolean;
    FKind: Integer;
    FOnOk: string;
    FOnCancel: string;
    FPreviewCode: string;
    FRoot: TObject;
    FChipBar: TObject;
    FCardTitle: TObject;
    FCardBody: TObject;
    FCardOk: TObject;
    FCardCancel: TObject;
    FKindButtons: array[0..4] of TObject;
    FTitle: TNeoLangRowEditor;
    FText: TNeoLangRowEditor;
    FButton: TNeoLangRowEditor;
    FCancel: TNeoLangRowEditor;
    FCancelLabel: TObject;
    FTitleItems: TArray<TNeoLangSnippet>;
    FTextItems: TArray<TNeoLangSnippet>;
    FButtonItems: TArray<TNeoLangSnippet>;
    FCancelItems: TArray<TNeoLangSnippet>;
    procedure MarkKind;
    procedure RebuildChips;
    procedure PaintCard;
    procedure ApplyPreview;
    procedure LangChanged(Sender: TObject);
    procedure PickKind(Sender: TObject);
    procedure PickChip(Sender: TObject);
    procedure DoOk(Sender: TObject);
    procedure DoCancel(Sender: TObject);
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
  System.UITypes,
  FMX.Types,
  FMX.Forms,
  NeoUI.Objects,
  NeoUI.Widget,
  NeoUI.Buttons,
  NeoUI.Text,
  NeoUI.Layouts;

const
  cKinds: array[0..4] of string = ('ShowMessage', 'Confirm', 'Warning', 'Success', 'Error');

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

procedure SkipString(const AText: string; var AIndex: Integer);
begin
  if (AIndex > Length(AText)) or (AText[AIndex] <> '''') then
    Exit;
  Inc(AIndex);
  while AIndex <= Length(AText) do
  begin
    if AText[AIndex] = '''' then
    begin
      if (AIndex < Length(AText)) and (AText[AIndex + 1] = '''') then
        Inc(AIndex, 2)
      else
      begin
        Inc(AIndex);
        Break;
      end;
    end
    else
      Inc(AIndex);
  end;
end;

function ExtractCall(const ABlock, AName: string): string;
var
  I, J, LDepth: Integer;
  LInStr: Boolean;
begin
  Result := '';
  I := 1;
  while I <= Length(ABlock) do
  begin
    if ABlock[I] = '''' then
    begin
      SkipString(ABlock, I);
      Continue;
    end;
    if MatchToken(ABlock, I, AName) then
    begin
      J := I + Length(AName);
      while (J <= Length(ABlock)) and (ABlock[J] <= ' ') do
        Inc(J);
      if (J <= Length(ABlock)) and (ABlock[J] = '(') then
      begin
        LDepth := 0;
        LInStr := False;
        while J <= Length(ABlock) do
        begin
          if LInStr then
          begin
            if ABlock[J] = '''' then
            begin
              if (J < Length(ABlock)) and (ABlock[J + 1] = '''') then
                Inc(J)
              else
                LInStr := False;
            end;
          end
          else if ABlock[J] = '''' then
            LInStr := True
          else if ABlock[J] = '(' then
            Inc(LDepth)
          else if ABlock[J] = ')' then
          begin
            Dec(LDepth);
            if LDepth = 0 then
            begin
              Result := Copy(ABlock, I, J - I + 1);
              Exit;
            end;
          end;
          Inc(J);
        end;
      end;
    end;
    Inc(I);
  end;
end;

function CallInner(const ABlock, AName: string): string;
var
  LCall: string;
  I: Integer;
begin
  Result := '';
  LCall := ExtractCall(ABlock, AName);
  I := Pos('(', LCall);
  if I = 0 then
    Exit;
  Result := Copy(LCall, I + 1, Length(LCall) - I - 1);
end;

function KindOf(const ABlock: string): Integer;
var
  I, J, K: Integer;
begin
  Result := 0;
  I := 1;
  while I <= Length(ABlock) do
  begin
    if ABlock[I] = '''' then
    begin
      SkipString(ABlock, I);
      Continue;
    end;
    if MatchToken(ABlock, I, 'dialogs') then
    begin
      J := I + Length('dialogs');
      while (J <= Length(ABlock)) and (ABlock[J] <= ' ') do
        Inc(J);
      if (J <= Length(ABlock)) and (ABlock[J] = '.') then
      begin
        Inc(J);
        while (J <= Length(ABlock)) and (ABlock[J] <= ' ') do
          Inc(J);
        for K := 0 to High(cKinds) do
          if MatchToken(ABlock, J, cKinds[K]) then
            Exit(K);
      end;
    end;
    Inc(I);
  end;
end;

destructor TNeoDialogWizard.Destroy;
begin
  FTitle.Free;
  FText.Free;
  FButton.Free;
  FCancel.Free;
  inherited;
end;

procedure TNeoDialogWizard.LoadBlock(const ABlock: string);
begin
  FKind := KindOf(ABlock);
  FOnOk := ExtractCall(ABlock, '.onok');
  FOnCancel := ExtractCall(ABlock, '.oncancel');
  FTitleItems := NeoParseLangArgument(CallInner(ABlock, '.title'));
  FTextItems := NeoParseLangArgument(CallInner(ABlock, '.text'));
  if FKind = 1 then
  begin
    FButtonItems := NeoParseLangArgument(CallInner(ABlock, '.okbutton'));
    FCancelItems := NeoParseLangArgument(CallInner(ABlock, '.cancelbutton'));
  end
  else
  begin
    FButtonItems := NeoParseLangArgument(CallInner(ABlock, '.textbutton'));
    FCancelItems := nil;
  end;
end;

procedure TNeoDialogWizard.UseLayout(AMultiline: Boolean; const AIndent: string);
begin
  FMultiline := AMultiline;
  FIndent := AIndent;
  if FMultiline and (FIndent = '') then
    FIndent := '   ';
end;

procedure TNeoDialogWizard.MarkKind;
var
  I: Integer;
  LBtn: TNeoTextButton;
begin
  for I := 0 to 4 do
  begin
    if FKindButtons[I] = nil then
      Continue;
    LBtn := TNeoTextButton(FKindButtons[I]);
    if I = FKind then
      LBtn.Background.Color($FFDBEAFE).Radius(8).BorderColor($FF93C5FD).Thickness(1).Elevation(0).Done
    else
      LBtn.Background.Color(TAlphaColors.White).Radius(8).BorderColor($FFE2E8F0).Thickness(1).Elevation(0).Done;
  end;
  if FCancel <> nil then
    FCancel.SetShown(FKind = 1);
  if FCancelLabel <> nil then
  begin
    if FKind = 1 then
    begin
      TNeoText(FCancelLabel).Visible(True);
      TNeoText(FCancelLabel).Height(22);
      TNeoText(FCancelLabel).Margins(4, 12, 4, 0);
    end
    else
    begin
      TNeoText(FCancelLabel).Visible(False);
      TNeoText(FCancelLabel).Height(0);
      TNeoText(FCancelLabel).Margins(0, 0, 0, 0);
    end;
  end;
end;

function CodeOf(const AItem: TNeoLangSnippet): string;
begin
  if AItem.Custom <> '' then
    Result := AItem.Custom
  else if AItem.Ident <> '' then
    Result := AItem.Ident
  else
    Result := '';
end;

function TextFor(const AItems: TArray<TNeoLangSnippet>; const ACode: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to High(AItems) do
    if SameText(CodeOf(AItems[I]), ACode) and (AItems[I].Text <> '') then
      Exit(AItems[I].Text);
  for I := 0 to High(AItems) do
    if AItems[I].Text <> '' then
      Exit(AItems[I].Text);
end;

procedure TNeoDialogWizard.RebuildChips;
var
  LCodes: TArray<string>;

  procedure Consider(const AItems: TArray<TNeoLangSnippet>);
  var
    I, J: Integer;
    LCode: string;
    LFound: Boolean;
  begin
    for I := 0 to High(AItems) do
    begin
      if AItems[I].Text = '' then
        Continue;
      LCode := CodeOf(AItems[I]);
      LFound := False;
      for J := 0 to High(LCodes) do
        if SameText(LCodes[J], LCode) then
          LFound := True;
      if not LFound then
        LCodes := LCodes + [LCode];
    end;
  end;

var
  I: Integer;
  LBar: TNeoRectangle;
  LBtn: TNeoTextButton;
  LCaption: string;
begin
  if FChipBar = nil then
    Exit;
  LBar := TNeoRectangle(FChipBar);
  LBar.DeleteChildren;
  LCodes := nil;
  if FTitle <> nil then
    Consider(FTitle.Items);
  if FText <> nil then
    Consider(FText.Items);
  if FButton <> nil then
    Consider(FButton.Items);
  if (FCancel <> nil) and (FKind = 1) then
    Consider(FCancel.Items);
  if Length(LCodes) = 0 then
    LCodes := LCodes + [''];
  if FPreviewCode = '' then
    FPreviewCode := LCodes[0];
  for I := 0 to High(LCodes) do
  begin
    LBtn := Widget.TextButton;
    LBar.Child(LBtn);
    if LCodes[I] = '' then
      LCaption := 'text'
    else
      LCaption := LCodes[I];
    LBtn.Caption(LCaption);
    LBtn.TagString(LCodes[I]);
    LBtn.OnClick(PickChip);
    LBtn.Align.Left;
    LBtn.Width(72);
    LBtn.Margins(2, 2, 2, 2);
    if SameText(LCodes[I], FPreviewCode) then
      LBtn.Background.Color($FFDBEAFE).Radius(8).BorderColor($FF93C5FD).Thickness(1).Elevation(0).Done
    else
      LBtn.Background.Color(TAlphaColors.White).Radius(8).BorderColor($FFE2E8F0).Thickness(1).Elevation(0).Done;
  end;
end;

procedure TNeoDialogWizard.PaintCard;
var
  LTitle, LBody, LOk, LCancel: string;
begin
  if FCardTitle = nil then
    Exit;
  LTitle := '';
  LBody := '';
  LOk := '';
  LCancel := '';
  if FTitle <> nil then
    LTitle := TextFor(FTitle.Items, FPreviewCode);
  if FText <> nil then
    LBody := TextFor(FText.Items, FPreviewCode);
  if FButton <> nil then
    LOk := TextFor(FButton.Items, FPreviewCode);
  if (FKind = 1) and (FCancel <> nil) then
    LCancel := TextFor(FCancel.Items, FPreviewCode);
  if LTitle = '' then
    LTitle := 'Title';
  if LBody = '' then
    LBody := 'Message';
  if LOk = '' then
    LOk := 'OK';
  if LCancel = '' then
    LCancel := 'Cancel';
  TNeoText(FCardTitle).Caption(LTitle);
  TNeoText(FCardBody).Caption(LBody);
  TNeoTextButton(FCardOk).Caption(LOk);
  TNeoTextButton(FCardCancel).Caption(LCancel);
  TNeoTextButton(FCardCancel).Visible(FKind = 1);
end;

procedure TNeoDialogWizard.ApplyPreview;
begin
  RebuildChips;
  PaintCard;
end;

procedure TNeoDialogWizard.LangChanged(Sender: TObject);
begin
  if FApplying then
    Exit;
  ApplyPreview;
end;

procedure TNeoDialogWizard.PickKind(Sender: TObject);
begin
  if FApplying or (Sender = nil) then
    Exit;
  FKind := TNeoTextButton(Sender).Tag;
  if (FKind < 0) or (FKind > 4) then
    FKind := 0;
  MarkKind;
  ApplyPreview;
end;

procedure TNeoDialogWizard.PickChip(Sender: TObject);
var
  I: Integer;
  LBar: TNeoRectangle;
  LBtn: TNeoTextButton;
begin
  if (Sender = nil) or (FChipBar = nil) then
    Exit;
  FPreviewCode := TNeoTextButton(Sender).TagString;
  LBar := TNeoRectangle(FChipBar);
  for I := 0 to LBar.ChildrenList.Count - 1 do
  begin
    LBtn := TNeoTextButton(LBar.ChildrenList[I]);
    if SameText(LBtn.TagString, FPreviewCode) then
      LBtn.Background.Color($FFDBEAFE).Radius(8).BorderColor($FF93C5FD).Thickness(1).Elevation(0).Done
    else
      LBtn.Background.Color(TAlphaColors.White).Radius(8).BorderColor($FFE2E8F0).Thickness(1).Elevation(0).Done;
  end;
  PaintCard;
end;

procedure TNeoDialogWizard.DoCancel(Sender: TObject);
begin
  FOk := False;
  Close;
end;

function TNeoDialogWizard.BuildChain: string;
var
  LCalls: TArray<string>;
  I: Integer;

  procedure Add(const ACall: string);
  begin
    if ACall <> '' then
      LCalls := LCalls + [ACall];
  end;

begin
  LCalls := nil;
  Add('Dialogs.' + cKinds[FKind]);
  if FTitle <> nil then
    Add(NeoEmitLangCall('Title', FTitle.Items));
  if FText <> nil then
    Add(NeoEmitLangCall('Text', FText.Items));
  if FKind = 1 then
  begin
    if FButton <> nil then
      Add(NeoEmitLangCall('OkButton', FButton.Items));
    if FCancel <> nil then
      Add(NeoEmitLangCall('CancelButton', FCancel.Items));
  end
  else if FButton <> nil then
    Add(NeoEmitLangCall('TextButton', FButton.Items));
  Add(FOnOk);
  Add(FOnCancel);
  Add('.Show');
  if not FMultiline then
  begin
    Result := '';
    for I := 0 to High(LCalls) do
      Result := Result + LCalls[I];
    Exit;
  end;
  Result := LCalls[0];
  for I := 1 to High(LCalls) do
    Result := Result + sLineBreak + FIndent + LCalls[I];
end;

procedure TNeoDialogWizard.DoOk(Sender: TObject);
begin
  FChain := BuildChain;
  FOk := FChain <> '';
  Close;
end;

procedure TNeoDialogWizard.BuildUI;
var
  LRoot, LStage, LCard, LKindRow, LBar, LBtnRow: TNeoRectangle;
  LScroll: TNeoScroll;
  LChips: TNeoRectangle;
  LTitle, LBody, LLabel: TNeoText;
  LOk, LCancel, LKind: TNeoTextButton;
  I: Integer;
  LStoredKind: Integer;

  function AddLabel(const ACaption: string): TNeoText;
  begin
    Result := Widget.Text;
    LScroll.Child(Result);
    Result.Caption(ACaption);
    Result.Text.Font.Size(13).Color($FF334155).Weight.Medium.Done.Done;
    Result.Align.Top;
    Result.Height(18);
    Result.Margins(4, 6, 4, 0);
  end;

begin
  LStoredKind := FKind;
  FOk := False;
  FChain := '';
  Caption := 'Dialog';
  BorderStyle := TFmxFormBorderStyle.Sizeable;
  Width := 720;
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
      .Caption('Dialog')
      .Text.Font.Size(22).Color(TAlphaColors.Black).Weight.SemiBold.Done.Done
      .Align.Top
      .Height(36)
      .Margins(16, 12, 16, 0));

  LStage := Widget.Rectangle;
  LRoot.Child(LStage);
  LStage.Background.Color($FF0F172A).Radius(12).Done;
  LStage.ClipChildren(True);
  LStage.Align.Top;
  LStage.Height(136);
  LStage.Margins(16, 8, 16, 4);

  LChips := Widget.Rectangle;
  LStage.Child(LChips);
  FChipBar := LChips;
  LChips.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
  LChips.Align.Top;
  LChips.Height(30);
  LChips.Margins(8, 6, 8, 0);

  LCard := Widget.Rectangle;
  LStage.Child(LCard);
  LCard.Background.Color(TAlphaColors.White).Radius(12).Elevation(2).Done;
  LCard.Align.Client;
  LCard.Margins(28, 4, 28, 8);

  LTitle := Widget.Text;
  LCard.Child(LTitle);
  FCardTitle := LTitle;
  LTitle.Caption('Title');
  LTitle.Text.Font.Size(16).Color(TAlphaColors.Black).Weight.SemiBold.Done.Done;
  LTitle.Align.Top;
  LTitle.Height(28);
  LTitle.Margins(12, 10, 12, 0);

  LBody := Widget.Text;
  LCard.Child(LBody);
  FCardBody := LBody;
  LBody.Caption('Message');
  LBody.Text.Font.Size(13).Color($FF334155).Done.Done;
  LBody.Align.Client;
  LBody.Margins(12, 4, 12, 4);

  LBtnRow := Widget.Rectangle;
  LCard.Child(LBtnRow);
  LBtnRow.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
  LBtnRow.Align.Bottom;
  LBtnRow.Height(36);

  LCancel := Widget.TextButton;
  LBtnRow.Child(LCancel);
  FCardCancel := LCancel;
  LCancel.Caption('Cancel');
  LCancel.Align.Right;
  LCancel.Width(100);
  LCancel.Margins(4, 4, 4, 4);

  LOk := Widget.TextButton;
  LBtnRow.Child(LOk);
  FCardOk := LOk;
  LOk.Caption('OK');
  LOk.Align.Right;
  LOk.Width(100);
  LOk.Margins(4, 4, 8, 4);

  LKindRow := Widget.Rectangle;
  LRoot.Child(LKindRow);
  LKindRow.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
  LKindRow.Align.Top;
  LKindRow.Height(40);
  LKindRow.Margins(12, 4, 12, 0);
  for I := 0 to 4 do
  begin
    LKind := Widget.TextButton;
    LKindRow.Child(LKind);
    LKind.Caption(cKinds[I]);
    LKind.Tag(I);
    LKind.OnClick(PickKind);
    LKind.Align.Left;
    if I = 0 then
      LKind.Width(132)
    else
      LKind.Width(108);
    LKind.Margins(2, 2, 2, 2);
    FKindButtons[I] := LKind;
  end;

  LScroll := Widget.Layout.Scroll;
  LRoot.Child(LScroll);
  LScroll.ScrollVertical;
  LScroll.ScrollBar.Side.Overlay.AutoHide(False).Done;
  LScroll.Align.Client;
  LScroll.Margins(12, 2, 12, 4);

  AddLabel('Title');
  FTitle := TNeoLangRowEditor.Create;
  FTitle.OnChanged := LangChanged;
  FTitle.Attach(LScroll);

  AddLabel('Message');
  FText := TNeoLangRowEditor.Create;
  FText.OnChanged := LangChanged;
  FText.Attach(LScroll);

  AddLabel('Button');
  FButton := TNeoLangRowEditor.Create;
  FButton.OnChanged := LangChanged;
  FButton.Attach(LScroll);

  LLabel := AddLabel('Cancel button');
  FCancelLabel := LLabel;
  FCancel := TNeoLangRowEditor.Create;
  FCancel.OnChanged := LangChanged;
  FCancel.Attach(LScroll);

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

  FKind := LStoredKind;
  if FTitle <> nil then
    FTitle.SetItems(FTitleItems);
  if FText <> nil then
    FText.SetItems(FTextItems);
  if FButton <> nil then
    FButton.SetItems(FButtonItems);
  if FCancel <> nil then
    FCancel.SetItems(FCancelItems);
  MarkKind;
  ApplyPreview;
end;

end.
