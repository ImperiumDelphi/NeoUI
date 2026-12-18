unit NeoUI.IDE.DialogExpert;

{ Ctrl+Shift+I em Dialogs.ShowMessage, Confirm, Warning, Success ou Error
  abre o wizard. Fora dessa cadeia devolve krUnhandled. }

interface

procedure RegisterDialogExpert;
procedure UnregisterDialogExpert;

implementation

uses
  System.SysUtils,
  System.Classes,
  Vcl.Menus,
  ToolsAPI,
  NeoUI.IDE.Span,
  NeoUI.Dialog.Wizard;

type
  TNeoUIDialogKeyBinding = class(TNotifierObject, IOTAKeyboardBinding)
  public
    procedure BindKeyboard(const BindingServices: IOTAKeyBindingServices);
    procedure ExecuteDialog(const Context: IOTAKeyContext; KeyCode: TShortcut;
      var BindingResult: TKeyBindingResult);
    function GetBindingType: TBindingType;
    function GetDisplayName: string;
    function GetName: string;
  end;

var
  GDialogBinding: TNeoUIDialogKeyBinding;
  GDialogIndex: Integer = -1;

const
  cKinds: array[0..4] of string = ('showmessage', 'confirm', 'warning', 'success', 'error');

function IsPascalSource(const AFileName: string): Boolean;
var
  LExt: string;
begin
  LExt := LowerCase(ExtractFileExt(AFileName));
  Result := (LExt = '.pas') or (LExt = '.dpr');
end;

function KindAfter(const ALine: string; AIndex: Integer; out AKindEnd: Integer): Boolean;
var
  J, K: Integer;
begin
  Result := False;
  AKindEnd := 0;
  J := AIndex + Length('dialogs');
  while (J <= Length(ALine)) and (ALine[J] <= ' ') do
    Inc(J);
  if (J > Length(ALine)) or (ALine[J] <> '.') then
    Exit;
  Inc(J);
  while (J <= Length(ALine)) and (ALine[J] <= ' ') do
    Inc(J);
  for K := 0 to High(cKinds) do
    if NeoUIMatchToken(ALine, J, cKinds[K]) then
    begin
      AKindEnd := J + Length(cKinds[K]) - 1;
      Exit(True);
    end;
end;

function FindShowEnd(const APos: IOTAEditPosition; ARow, ACol: Integer;
  out AEndRow, AEndCol: Integer): Boolean;
var
  LRow, I, LFrom, LActual, LDepth: Integer;
  LRaw, LLine: string;
  LInStr: Boolean;
begin
  Result := False;
  AEndRow := ARow;
  AEndCol := ACol;
  LInStr := False;
  LDepth := 0;
  for LRow := ARow to ARow + 40 do
  begin
    NeoUIReadRawLine(APos, LRow, LRaw, LActual);
    LLine := NeoUILineContent(LRaw);
    LFrom := 1;
    if LRow = ARow then
      LFrom := ACol + 1;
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
      else if LLine[I] = '(' then
        Inc(LDepth)
      else if LLine[I] = ')' then
      begin
        if LDepth > 0 then
          Dec(LDepth);
      end
      else if (LDepth = 0) and NeoUIMatchToken(LLine, I, '.show') then
      begin
        AEndRow := LRow;
        AEndCol := I + Length('.show') - 1;
        Exit(True);
      end;
      Inc(I);
    end;
  end;
end;

function FindDialog(const APos: IOTAEditPosition; ARow, ACol: Integer;
  out AStartRow, AStartCol, AEndRow, AEndCol: Integer; out ABlock: string): Boolean;
var
  LMin, LScan, I, LMax, LActual, LKindEnd: Integer;
  LRaw, LLine: string;
begin
  Result := False;
  AStartRow := 0;
  AStartCol := 0;
  AEndRow := 0;
  AEndCol := 0;
  ABlock := '';
  if APos = nil then
    Exit;
  LMin := ARow - 40;
  if LMin < 1 then
    LMin := 1;
  for LScan := ARow downto LMin do
  begin
    NeoUIReadRawLine(APos, LScan, LRaw, LActual);
    LLine := NeoUILineContent(LRaw);
    LMax := Length(LLine);
    if (LScan = ARow) and (ACol < LMax) then
      LMax := ACol;
    for I := LMax downto 1 do
      if NeoUIMatchToken(LLine, I, 'dialogs') and KindAfter(LLine, I, LKindEnd) then
      begin
        if not FindShowEnd(APos, LScan, LKindEnd, AEndRow, AEndCol) then
        begin
          AEndRow := LScan;
          AEndCol := LKindEnd;
        end;
        if not NeoUICaretInside(ARow, ACol, LScan, I, AEndRow, AEndCol) then
          Continue;
        AStartRow := LScan;
        AStartCol := I;
        NeoUIExtractSpan(APos, AStartRow, AStartCol, AEndRow, AEndCol, ABlock);
        Exit(True);
      end;
  end;
end;

procedure TNeoUIDialogKeyBinding.BindKeyboard(const BindingServices: IOTAKeyBindingServices);
begin
  BindingServices.AddKeyBinding([ShortCut(Ord('I'), [ssCtrl, ssShift])], ExecuteDialog, nil);
end;

procedure TNeoUIDialogKeyBinding.ExecuteDialog(const Context: IOTAKeyContext; KeyCode: TShortcut;
  var BindingResult: TKeyBindingResult);
var
  LBuffer: IOTAEditBuffer;
  LPos: IOTAEditPosition;
  LWizard: TNeoDialogWizard;
  LBlock, LIndent: string;
  LRow, LCol, LEndRow, LEndCol: Integer;
begin
  BindingResult := krUnhandled;
  if (Context = nil) or (Context.EditBuffer = nil) then
    Exit;
  LBuffer := Context.EditBuffer;
  if not IsPascalSource(LBuffer.FileName) then
    Exit;
  LPos := LBuffer.EditPosition;
  if LPos = nil then
    Exit;
  if not FindDialog(LPos, LPos.Row, LPos.Column, LRow, LCol, LEndRow, LEndCol, LBlock) then
    Exit;

  BindingResult := krHandled;
  LIndent := NeoUIBlockIndent(LPos, LRow, LEndRow);
  LWizard := TNeoDialogWizard.CreateNew(nil);
  try
    LWizard.LoadBlock(LBlock);
    LWizard.UseLayout(LEndRow > LRow, LIndent);
    LWizard.BuildUI;
    LWizard.ShowModal;
    if LWizard.Ok and (LWizard.Chain <> '') then
      NeoUIReplaceSpan(LPos, LRow, LCol, LEndRow, LEndCol, LWizard.Chain);
  finally
    LWizard.Free;
  end;
end;

function TNeoUIDialogKeyBinding.GetBindingType: TBindingType;
begin
  Result := btPartial;
end;

function TNeoUIDialogKeyBinding.GetDisplayName: string;
begin
  Result := 'NeoUI Dialog Wizard';
end;

function TNeoUIDialogKeyBinding.GetName: string;
begin
  Result := 'NeoUI.DialogWizard';
end;

procedure RegisterDialogExpert;
var
  LKeyboard: IOTAKeyboardServices;
begin
  if GDialogIndex >= 0 then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if GDialogBinding = nil then
    GDialogBinding := TNeoUIDialogKeyBinding.Create;
  if Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    GDialogIndex := LKeyboard.AddKeyboardBinding(GDialogBinding);
end;

procedure UnregisterDialogExpert;
var
  LKeyboard: IOTAKeyboardServices;
begin
  if (GDialogIndex >= 0) and (BorlandIDEServices <> nil) and
     Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    LKeyboard.RemoveKeyboardBinding(GDialogIndex);
  GDialogIndex := -1;
  GDialogBinding := nil;
end;

end.
