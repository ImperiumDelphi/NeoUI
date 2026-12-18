unit NeoUI.IDE.IconPicker;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, 
  System.Generics.Collections, NeoUI.CoreIcon;

type
  TNeoIconPickerForm = class(TForm)
    pnlBottom: TPanel;
    btnSelect: TButton;
    btnCancel: TButton;
    edtSearch: TEdit;
    lstIcons: TListBox;
    procedure edtSearchChange(Sender: TObject);
    procedure lstIconsDblClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FAllIcons: TList<string>;
    procedure RefreshList;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function SelectedIcon: string;
  end;

implementation

{$R *.dfm}

{ TNeoIconPickerForm }

constructor TNeoIconPickerForm.Create(AOwner: TComponent);
var
  LNames: TList<string>;
  LName: string;
begin
  inherited Create(AOwner);
  FAllIcons := TList<string>.Create;
  
  { Puxa os �cones do Singleton Global do Framework }
  LNames := NeoIcons.GetIconNames;
  if LNames <> nil then
  begin
    for LName in LNames do
      FAllIcons.Add(LName);
  end;
  
  RefreshList;
end;

destructor TNeoIconPickerForm.Destroy;
begin
  FAllIcons.Free;
  inherited;
end;

procedure TNeoIconPickerForm.edtSearchChange(Sender: TObject);
begin
  RefreshList;
end;

procedure TNeoIconPickerForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then ModalResult := mrOk
  else if Key = VK_ESCAPE then ModalResult := mrCancel;
end;

procedure TNeoIconPickerForm.lstIconsDblClick(Sender: TObject);
begin
  if lstIcons.ItemIndex <> -1 then
    ModalResult := mrOk;
end;

procedure TNeoIconPickerForm.RefreshList;
var
  LSearch: string;
  LIcon: string;
begin
  lstIcons.Items.BeginUpdate;
  try
    lstIcons.Items.Clear;
    LSearch := edtSearch.Text;
    LSearch := LSearch.ToLower;
    for LIcon in FAllIcons do
    begin
      if LSearch.IsEmpty or LIcon.ToLower.Contains(LSearch) then
        lstIcons.Items.Add(LIcon);
    end;
    if lstIcons.Items.Count > 0 then
      lstIcons.ItemIndex := 0;
  finally
    lstIcons.Items.EndUpdate;
  end;
end;

function TNeoIconPickerForm.SelectedIcon: string;
begin
  Result := '';
  if lstIcons.ItemIndex <> -1 then
    Result := lstIcons.Items[lstIcons.ItemIndex];
end;

end.
