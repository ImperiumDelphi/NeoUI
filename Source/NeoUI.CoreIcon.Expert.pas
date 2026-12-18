{*******************************************************************************
  NeoUI FMX - Inser��o de snippet de �cone no editor (Ctrl+Alt+I)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
*******************************************************************************}
unit NeoUI.CoreIcon.Expert;

interface

uses
  System.SysUtils,
  System.Classes,
  Vcl.Controls,
  Vcl.Menus,
  ToolsAPI;

const
  cIconInsertSnippet = '.Icon.Done';

type
  TNeoCoreIconKeyboardBinding = class(TNotifierObject, IOTAKeyboardBinding)
  public
    function GetBindingType: TBindingType;
    function GetDisplayName: string;
    function GetName: string;
    procedure BindKeyboard(const BindingServices: IOTAKeyBindingServices);

    procedure ExecuteIconInsert(const Context: IOTAKeyContext; KeyCode: TShortcut;
      var BindingResult: TKeyBindingResult);
  end;

procedure Register;

implementation

uses
  FMX.Forms,
  NeoUI.CoreIcon.Wizard;

procedure Register;
begin
if BorlandIDEServices <> nil then
   (BorlandIDEServices as IOTAKeyboardServices).AddKeyboardBinding(TNeoCoreIconKeyboardBinding.Create);
end;

{ TNeoCoreIconKeyboardBinding }

procedure TNeoCoreIconKeyboardBinding.BindKeyboard(const BindingServices: IOTAKeyBindingServices);
begin
BindingServices.AddKeyBinding([ShortCut(Ord('I'), [ssCtrl, ssShift])], ExecuteIconInsert, nil);
end;

procedure TNeoCoreIconKeyboardBinding.ExecuteIconInsert(const Context: IOTAKeyContext; KeyCode: TShortcut; var BindingResult: TKeyBindingResult);
var
   LEditBuffer: IOTAEditBuffer;
   LWizard    : TNeoIconWizard;
begin
BindingResult := krHandled;
LEditBuffer   := Context.EditBuffer;
if LEditBuffer = nil then
   begin
   BindingResult := krUnhandled;
   Exit;
   end;

LWizard := TNeoIconWizard.Create(nil);
try
   LWizard.ShowModal;
   if LWizard.Ok and (not LWizard.DSLString.IsEmpty) then
      LEditBuffer.EditPosition.InsertText(LWizard.DSLString);
finally
   LWizard.Free;
   end;
end;

function TNeoCoreIconKeyboardBinding.GetBindingType: TBindingType;
begin
Result := btPartial;
end;

function TNeoCoreIconKeyboardBinding.GetDisplayName: string;
begin
Result := 'NeoUI Insert Icon';
end;

function TNeoCoreIconKeyboardBinding.GetName: string;
begin
Result := 'NeoUI.ISCoreIcon.Insert';
end;

end.
