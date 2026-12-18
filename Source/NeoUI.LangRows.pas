unit NeoUI.LangRows;

{ Lista visual de idiomas: combo das constantes, codigo livre e o texto. }

interface

uses
  System.Classes,
  NeoUI.CoreControl,
  NeoUI.LangSnippet;

type
  TNeoLangRowEditor = class
  private
    FRoot: TObject;
    FRows: TObject;
    FAdd: TObject;
    FCount: Integer;
    FApplying: Boolean;
    FOnChanged: TNotifyEvent;
    procedure Reflow;
    procedure EnsureCount(ACount: Integer);
    function Row(AIndex: Integer): TObject;
    procedure FillRow(AIndex: Integer; const AItem: TNeoLangSnippet);
    procedure SyncCombo(AIndex: Integer);
    procedure PickChanged(Sender: TObject);
    procedure CodeChanged(Sender: TObject);
    procedure TextChanged(Sender: TObject);
    procedure AddRow(Sender: TObject);
    procedure RemoveRow(Sender: TObject);
    procedure Changed;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Attach(AParent: TNeoCoreControl);
    procedure SetItems(const AItems: TArray<TNeoLangSnippet>);
    function Items: TArray<TNeoLangSnippet>;
    procedure SetShown(AShown: Boolean);
    property OnChanged: TNotifyEvent read FOnChanged write FOnChanged;
  end;

implementation

uses
  System.SysUtils,
  System.Generics.Collections,
  System.UITypes,
  NeoUI.Objects,
  NeoUI.Widget,
  NeoUI.Edit,
  NeoUI.Buttons,
  NeoUI.ComboBox;

type
  TNeoLangRow = class
  public
    Panel: TNeoRectangle;
    Combo: TNeoComboBox;
    Code: TNeoEdit;
    Text: TNeoEdit;
    Remove: TNeoTextButton;
  end;

function PickTexts: TArray<string>;
var
  I: Integer;
begin
  SetLength(Result, NeoLangIdentCount + 2);
  Result[0] := '(plain)';
  for I := 0 to NeoLangIdentCount - 1 do
    Result[I + 1] := NeoLangIdent(I);
  Result[High(Result)] := 'custom';
end;

constructor TNeoLangRowEditor.Create;
begin
  inherited Create;
  FRows := TObjectList<TNeoLangRow>.Create(True);
end;

destructor TNeoLangRowEditor.Destroy;
begin
  TObjectList<TNeoLangRow>(FRows).Free;
  FRows := nil;
  inherited;
end;

function TNeoLangRowEditor.Row(AIndex: Integer): TObject;
begin
  Result := TObjectList<TNeoLangRow>(FRows)[AIndex];
end;

procedure TNeoLangRowEditor.Changed;
begin
  if FApplying then
    Exit;
  if Assigned(FOnChanged) then
    FOnChanged(Self);
end;

procedure TNeoLangRowEditor.Reflow;
var
  I: Integer;
  LRow: TNeoLangRow;
  LHeight: Single;
begin
  if FRoot = nil then
    Exit;
  LHeight := 0;
  for I := 0 to TObjectList<TNeoLangRow>(FRows).Count - 1 do
  begin
    LRow := TNeoLangRow(Row(I));
    if I < FCount then
    begin
      LRow.Panel.Visible(True);
      LRow.Panel.Height(40);
      LRow.Panel.Margins(0, 1, 0, 1);
      LHeight := LHeight + 42;
    end
    else
    begin
      LRow.Panel.Visible(False);
      LRow.Panel.Height(0);
      LRow.Panel.Margins(0, 0, 0, 0);
    end;
  end;
    if FAdd <> nil then
    LHeight := LHeight + 32;
  TNeoRectangle(FRoot).Height(LHeight);
end;

procedure TNeoLangRowEditor.EnsureCount(ACount: Integer);
var
  LRow: TNeoLangRow;
  LRoot: TNeoRectangle;
begin
  LRoot := TNeoRectangle(FRoot);
  while TObjectList<TNeoLangRow>(FRows).Count < ACount do
  begin
    LRow := TNeoLangRow.Create;
    TObjectList<TNeoLangRow>(FRows).Add(LRow);
    LRow.Panel := Widget.Rectangle;
    LRoot.Child(LRow.Panel);
    LRow.Panel.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
    LRow.Panel.Align.Top;
    LRow.Panel.Height(40);

    LRow.Combo := Widget.ComboBox;
    LRow.Panel.Child(LRow.Combo);
    LRow.Combo.AddItems(PickTexts);
    LRow.Combo.Tag(TObjectList<TNeoLangRow>(FRows).Count - 1);
    LRow.Combo.OnSelectionChanged(PickChanged);
    LRow.Combo.Theme.Ignore.Done;
    LRow.Combo.Align.Left;
    LRow.Combo.Width(132);
    LRow.Combo.Margins(0, 2, 4, 2);

    LRow.Code := Widget.Edit;
    LRow.Panel.Child(LRow.Code);
    LRow.Code.Tag(TObjectList<TNeoLangRow>(FRows).Count - 1);
    LRow.Code.Prompt.Inner;
    LRow.Code.Decoration.Prompt.Caption('pt_br').Done.Done;
    LRow.Code.OnChange(CodeChanged);
    LRow.Code.Theme.Ignore.Done;
    LRow.Code.Align.Left;
    LRow.Code.Width(96);
    LRow.Code.Margins(0, 2, 4, 2);

    LRow.Remove := Widget.TextButton;
    LRow.Panel.Child(LRow.Remove);
    LRow.Remove.Caption('X');
    LRow.Remove.Tag(TObjectList<TNeoLangRow>(FRows).Count - 1);
    LRow.Remove.OnClick(RemoveRow);
    LRow.Remove.Align.Right;
    LRow.Remove.Width(36);
    LRow.Remove.Margins(4, 2, 0, 2);

    LRow.Text := Widget.Edit;
    LRow.Panel.Child(LRow.Text);
    LRow.Text.Tag(TObjectList<TNeoLangRow>(FRows).Count - 1);
    LRow.Text.Prompt.Inner;
    LRow.Text.Decoration.Prompt.Caption('Text').Done.Done;
    LRow.Text.OnChange(TextChanged);
    LRow.Text.Theme.Ignore.Done;
    LRow.Text.Align.Client;
    LRow.Text.Margins(0, 2, 0, 2);
  end;
end;

procedure TNeoLangRowEditor.SyncCombo(AIndex: Integer);
var
  LRow: TNeoLangRow;
  LCode, LCanon: string;
  I, LIndex: Integer;
begin
  LRow := TNeoLangRow(Row(AIndex));
  LCode := Trim(LRow.Code.Text);
  if LCode = '' then
    LIndex := 0
  else
  begin
    LCanon := NeoLangCanonical(LCode);
    LIndex := NeoLangIdentCount + 1;
    if LCanon <> '' then
      for I := 0 to NeoLangIdentCount - 1 do
        if SameText(LCanon, NeoLangIdent(I)) then
          LIndex := I + 1;
  end;
  LRow.Combo.ItemIndex(LIndex);
end;

procedure TNeoLangRowEditor.FillRow(AIndex: Integer; const AItem: TNeoLangSnippet);
var
  LRow: TNeoLangRow;
  LCode: string;
begin
  LRow := TNeoLangRow(Row(AIndex));
  if AItem.Custom <> '' then
    LCode := AItem.Custom
  else if not AItem.Plain then
    LCode := AItem.Ident
  else
    LCode := '';
  LRow.Code.Text(LCode);
  LRow.Text.Text(AItem.Text);
  SyncCombo(AIndex);
end;

procedure TNeoLangRowEditor.Attach(AParent: TNeoCoreControl);
var
  LRoot: TNeoRectangle;
  LAdd: TNeoTextButton;
begin
  LRoot := Widget.Rectangle;
  AParent.Child(LRoot);
  FRoot := LRoot;
  LRoot.Background.Color(TAlphaColors.Null).Thickness(0).Elevation(0).Done;
  LRoot.Align.Top;
  LRoot.Height(90);

  LAdd := Widget.TextButton;
  LRoot.Child(LAdd);
  FAdd := LAdd;
  LAdd.Caption('Add language');
  LAdd.OnClick(AddRow);
  LAdd.Align.Bottom;
  LAdd.Height(28);
  LAdd.Margins(0, 2, 0, 0);

  EnsureCount(1);
  FCount := 1;
  FApplying := True;
  try
    FillRow(0, Default(TNeoLangSnippet));
  finally
    FApplying := False;
  end;
  Reflow;
end;

procedure TNeoLangRowEditor.SetItems(const AItems: TArray<TNeoLangSnippet>);
var
  I, LCount: Integer;
begin
  if FRoot = nil then
    Exit;
  LCount := Length(AItems);
  if LCount < 1 then
    LCount := 1;
  EnsureCount(LCount);
  FApplying := True;
  try
    FCount := LCount;
    for I := 0 to LCount - 1 do
      if I <= High(AItems) then
        FillRow(I, AItems[I])
      else
        FillRow(I, Default(TNeoLangSnippet));
    Reflow;
  finally
    FApplying := False;
  end;
end;

function TNeoLangRowEditor.Items: TArray<TNeoLangSnippet>;
var
  I: Integer;
  LRow: TNeoLangRow;
  LItem: TNeoLangSnippet;
  LCode, LCanon: string;
begin
  Result := nil;
  for I := 0 to FCount - 1 do
  begin
    LRow := TNeoLangRow(Row(I));
    LItem := Default(TNeoLangSnippet);
    LItem.Text := LRow.Text.Text;
    LCode := Trim(LRow.Code.Text);
    LCanon := NeoLangCanonical(LCode);
    if LCode = '' then
      LItem.Plain := True
    else if LCanon <> '' then
    begin
      LItem.Ident := LCanon;
      LItem.Plain := False;
    end
    else
    begin
      LItem.Custom := LCode;
      LItem.Plain := False;
    end;
    Result := Result + [LItem];
  end;
end;

procedure TNeoLangRowEditor.SetShown(AShown: Boolean);
begin
  if FRoot = nil then
    Exit;
  TNeoRectangle(FRoot).Visible(AShown);
  if AShown then
    Reflow
  else
    TNeoRectangle(FRoot).Height(0);
end;

procedure TNeoLangRowEditor.PickChanged(Sender: TObject);
var
  LIndex, LPick: Integer;
  LRow: TNeoLangRow;
begin
  if FApplying or (Sender = nil) then
    Exit;
  LIndex := TNeoComboBox(Sender).Tag;
  if (LIndex < 0) or (LIndex >= FCount) then
    Exit;
  LRow := TNeoLangRow(Row(LIndex));
  LPick := LRow.Combo.GetItemIndex;
  FApplying := True;
  try
    if LPick <= 0 then
      LRow.Code.Text('')
    else if LPick <= NeoLangIdentCount then
      LRow.Code.Text(NeoLangIdent(LPick - 1))
    else if NeoLangCanonical(LRow.Code.Text) <> '' then
      LRow.Code.Text('');
  finally
    FApplying := False;
  end;
  Changed;
end;

procedure TNeoLangRowEditor.CodeChanged(Sender: TObject);
var
  LIndex: Integer;
begin
  if FApplying or (Sender = nil) then
    Exit;
  LIndex := TNeoEdit(Sender).Tag;
  if (LIndex < 0) or (LIndex >= TObjectList<TNeoLangRow>(FRows).Count) then
    Exit;
  FApplying := True;
  try
    SyncCombo(LIndex);
  finally
    FApplying := False;
  end;
  Changed;
end;

procedure TNeoLangRowEditor.TextChanged(Sender: TObject);
begin
  if FApplying then
    Exit;
  Changed;
end;

procedure TNeoLangRowEditor.AddRow(Sender: TObject);
begin
  if FApplying then
    Exit;
  EnsureCount(FCount + 1);
  FApplying := True;
  try
    FillRow(FCount, Default(TNeoLangSnippet));
    Inc(FCount);
    Reflow;
  finally
    FApplying := False;
  end;
  Changed;
end;

procedure TNeoLangRowEditor.RemoveRow(Sender: TObject);
var
  LIndex, I: Integer;
  LKept: TArray<TNeoLangSnippet>;
begin
  if FApplying or (Sender = nil) or (FCount <= 1) then
    Exit;
  LIndex := TNeoTextButton(Sender).Tag;
  if (LIndex < 0) or (LIndex >= FCount) then
    Exit;
  LKept := Items;
  Delete(LKept, LIndex, 1);
  FApplying := True;
  try
    Dec(FCount);
    for I := 0 to FCount - 1 do
      FillRow(I, LKept[I]);
    Reflow;
  finally
    FApplying := False;
  end;
  Changed;
end;

end.
