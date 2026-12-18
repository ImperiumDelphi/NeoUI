object NeoIconPickerForm: TNeoIconPickerForm
  Left = 0
  Top = 0
  BorderStyle = bsSizeToolWin
  Caption = 'NeoUI Icon Picker'
  ClientHeight = 350
  ClientWidth = 280
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  KeyPreview = True
  Position = poScreenCenter
  OnKeyDown = FormKeyDown
  TextHeight = 15
  object edtSearch: TEdit
    AlignWithMargins = True
    Left = 3
    Top = 3
    Width = 274
    Height = 23
    Align = alTop
    TabOrder = 0
    TextHint = 'Filter icons...'
    OnChange = edtSearchChange
  end
  object lstIcons: TListBox
    AlignWithMargins = True
    Left = 3
    Top = 32
    Width = 274
    Height = 274
    Align = alClient
    ItemHeight = 15
    TabOrder = 1
    OnDblClick = lstIconsDblClick
  end
  object pnlBottom: TPanel
    Left = 0
    Top = 309
    Width = 280
    Height = 41
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object btnSelect: TButton
      Left = 114
      Top = 8
      Width = 75
      Height = 25
      Caption = 'Select'
      Default = True
      ModalResult = 1
      TabOrder = 0
    end
    object btnCancel: TButton
      Left = 195
      Top = 8
      Width = 75
      Height = 25
      Cancel = True
      Caption = 'Cancel'
      ModalResult = 2
      TabOrder = 1
    end
  end
end
