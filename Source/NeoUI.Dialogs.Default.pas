{*******************************************************************************
  NeoUI - Diálogos Padrão (Implementação)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
*******************************************************************************}
unit NeoUI.Dialogs.Default;

interface

uses
   System.SysUtils,
   System.UITypes,
   NeoUI.Dialogs.Message,
   NeoUI.Messages,
   NeoUI.I18n,
   NeoUI.Interfaces;

type
   { Forward Declarations }
   TNeoShowMessageBuilder    = class;
   TNeoConfirmMessageBuilder = class;
   TNeoWarningMessageBuilder = class;
   TNeoSuccessMessageBuilder = class;
   TNeoErrorMessageBuilder   = class;

   { Builder para Diálogos de Informação }
   TNeoShowMessageBuilder = class
   private
      FBuilder    : TNeoDialogMessageBuilder;
      FBtnTextLoc : TNeoLocalizedText;
      FHasCustomBtn : Boolean;
   public
      constructor Create;
      destructor  Destroy; override;
      function Title     (const aValue : String) : TNeoShowMessageBuilder; overload;
      function Title     (const aLang : TNeoLang; const aValue : String) : TNeoShowMessageBuilder; overload;
      function Title     (const aItems : array of TNeoLangText) : TNeoShowMessageBuilder; overload;
      function Text      (const aValue : String) : TNeoShowMessageBuilder; overload;
      function Text      (const aLang : TNeoLang; const aValue : String) : TNeoShowMessageBuilder; overload;
      function Text      (const aItems : array of TNeoLangText) : TNeoShowMessageBuilder; overload;
      function TextButton(const aValue : String) : TNeoShowMessageBuilder; overload;
      function TextButton(const aLang : TNeoLang; const aValue : String) : TNeoShowMessageBuilder; overload;
      function TextButton(const aItems : array of TNeoLangText) : TNeoShowMessageBuilder; overload;
      procedure Show;
   end;

   { Builder para Diálogos de Confirmação }
   TNeoConfirmMessageBuilder = class
   private
      FBuilder       : TNeoDialogMessageBuilder;
      FOkTextLoc     : TNeoLocalizedText;
      FCancelTextLoc : TNeoLocalizedText;
      FHasCustomOk   : Boolean;
      FHasCustomCancel : Boolean;
      FOnOk          : TProc;
      FOnCancel      : TProc;
   public
      constructor Create;
      destructor  Destroy; override;
      function Title       (const aValue : String)  : TNeoConfirmMessageBuilder; overload;
      function Title       (const aLang : TNeoLang; const aValue : String) : TNeoConfirmMessageBuilder; overload;
      function Title       (const aItems : array of TNeoLangText) : TNeoConfirmMessageBuilder; overload;
      function Text        (const aValue : String)  : TNeoConfirmMessageBuilder; overload;
      function Text        (const aLang : TNeoLang; const aValue : String) : TNeoConfirmMessageBuilder; overload;
      function Text        (const aItems : array of TNeoLangText) : TNeoConfirmMessageBuilder; overload;
      function OkButton    (const aValue : String)  : TNeoConfirmMessageBuilder; overload;
      function OkButton    (const aLang : TNeoLang; const aValue : String) : TNeoConfirmMessageBuilder; overload;
      function OkButton    (const aItems : array of TNeoLangText) : TNeoConfirmMessageBuilder; overload;
      function CancelButton(const aValue : String)  : TNeoConfirmMessageBuilder; overload;
      function CancelButton(const aLang : TNeoLang; const aValue : String) : TNeoConfirmMessageBuilder; overload;
      function CancelButton(const aItems : array of TNeoLangText) : TNeoConfirmMessageBuilder; overload;
      function OnOk        (aProc : TProc)          : TNeoConfirmMessageBuilder;
      function OnCancel    (aProc : TProc)          : TNeoConfirmMessageBuilder;
      procedure Show;
   end;

   { Builder para Diálogos de Alerta }
   TNeoWarningMessageBuilder = class
   private
      FBuilder      : TNeoDialogMessageBuilder;
      FBtnTextLoc   : TNeoLocalizedText;
      FHasCustomBtn : Boolean;
      FOnClick      : TProc;
   public
      constructor Create;
      destructor  Destroy; override;
      function Title     (const aValue : String) : TNeoWarningMessageBuilder; overload;
      function Title     (const aLang : TNeoLang; const aValue : String) : TNeoWarningMessageBuilder; overload;
      function Title     (const aItems : array of TNeoLangText) : TNeoWarningMessageBuilder; overload;
      function Text      (const aValue : String) : TNeoWarningMessageBuilder; overload;
      function Text      (const aLang : TNeoLang; const aValue : String) : TNeoWarningMessageBuilder; overload;
      function Text      (const aItems : array of TNeoLangText) : TNeoWarningMessageBuilder; overload;
      function TextButton(const aValue : String) : TNeoWarningMessageBuilder; overload;
      function TextButton(const aLang : TNeoLang; const aValue : String) : TNeoWarningMessageBuilder; overload;
      function TextButton(const aItems : array of TNeoLangText) : TNeoWarningMessageBuilder; overload;
      function OnClick   (aProc : TProc)         : TNeoWarningMessageBuilder;
      procedure Show;
   end;

   { Builder para Diálogos de Sucesso }
   TNeoSuccessMessageBuilder = class
   private
      FBuilder      : TNeoDialogMessageBuilder;
      FBtnTextLoc   : TNeoLocalizedText;
      FHasCustomBtn : Boolean;
      FOnClick      : TProc;
   public
      constructor Create;
      destructor  Destroy; override;
      function Title     (const aValue : String) : TNeoSuccessMessageBuilder; overload;
      function Title     (const aLang : TNeoLang; const aValue : String) : TNeoSuccessMessageBuilder; overload;
      function Title     (const aItems : array of TNeoLangText) : TNeoSuccessMessageBuilder; overload;
      function Text      (const aValue : String) : TNeoSuccessMessageBuilder; overload;
      function Text      (const aLang : TNeoLang; const aValue : String) : TNeoSuccessMessageBuilder; overload;
      function Text      (const aItems : array of TNeoLangText) : TNeoSuccessMessageBuilder; overload;
      function TextButton(const aValue : String) : TNeoSuccessMessageBuilder; overload;
      function TextButton(const aLang : TNeoLang; const aValue : String) : TNeoSuccessMessageBuilder; overload;
      function TextButton(const aItems : array of TNeoLangText) : TNeoSuccessMessageBuilder; overload;
      function OnClick   (aProc : TProc)         : TNeoSuccessMessageBuilder;
      procedure Show;
   end;

   { Builder para Diálogos de Erro }
   TNeoErrorMessageBuilder = class
   private
      FBuilder      : TNeoDialogMessageBuilder;
      FBtnTextLoc   : TNeoLocalizedText;
      FHasCustomBtn : Boolean;
      FOnClick      : TProc;
   public
      constructor Create;
      destructor  Destroy; override;
      function Title     (const aValue : String) : TNeoErrorMessageBuilder; overload;
      function Title     (const aLang : TNeoLang; const aValue : String) : TNeoErrorMessageBuilder; overload;
      function Title     (const aItems : array of TNeoLangText) : TNeoErrorMessageBuilder; overload;
      function Text      (const aValue : String) : TNeoErrorMessageBuilder; overload;
      function Text      (const aLang : TNeoLang; const aValue : String) : TNeoErrorMessageBuilder; overload;
      function Text      (const aItems : array of TNeoLangText) : TNeoErrorMessageBuilder; overload;
      function TextButton(const aValue : String) : TNeoErrorMessageBuilder; overload;
      function TextButton(const aLang : TNeoLang; const aValue : String) : TNeoErrorMessageBuilder; overload;
      function TextButton(const aItems : array of TNeoLangText) : TNeoErrorMessageBuilder; overload;
      function OnClick   (aProc : TProc)         : TNeoErrorMessageBuilder;
      procedure Show;
   end;

implementation

{ TNeoShowMessageBuilder }

Constructor TNeoShowMessageBuilder.Create;
Begin
Inherited Create;
FBuilder := TNeoDialogMessageBuilder.Create;
FHasCustomBtn := False;
FBuilder.Title.Text(NeoLang.T('dlg.info')).Done;
FBuilder.Icon.Name('Info').Color($FF007AFF).Done;
End;

Destructor TNeoShowMessageBuilder.Destroy;
Begin
FBuilder.Free;
Inherited;
End;

Function TNeoShowMessageBuilder.Title(Const aValue : String) : TNeoShowMessageBuilder;
Begin
FBuilder.Title.Text(aValue).Done;
Result := Self;
End;

Function TNeoShowMessageBuilder.Title(Const aLang : TNeoLang; Const aValue : String) : TNeoShowMessageBuilder;
Begin
FBuilder.Title.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoShowMessageBuilder.Title(Const aItems : Array Of TNeoLangText) : TNeoShowMessageBuilder;
Begin
FBuilder.Title.Text(aItems).Done;
Result := Self;
End;

Function TNeoShowMessageBuilder.Text(Const aValue : String) : TNeoShowMessageBuilder;
Begin
FBuilder.Message.Text(aValue).Done;
Result := Self;
End;

Function TNeoShowMessageBuilder.Text(Const aLang : TNeoLang; Const aValue : String) : TNeoShowMessageBuilder;
Begin
FBuilder.Message.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoShowMessageBuilder.Text(Const aItems : Array Of TNeoLangText) : TNeoShowMessageBuilder;
Begin
FBuilder.Message.Text(aItems).Done;
Result := Self;
End;

Function TNeoShowMessageBuilder.TextButton(Const aValue : String) : TNeoShowMessageBuilder;
Begin
FBtnTextLoc.SetNeutral(aValue);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoShowMessageBuilder.TextButton(Const aLang : TNeoLang; Const aValue : String) : TNeoShowMessageBuilder;
Begin
FBtnTextLoc.SetLang(aLang, aValue);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoShowMessageBuilder.TextButton(Const aItems : Array Of TNeoLangText) : TNeoShowMessageBuilder;
Begin
FBtnTextLoc.SetMany(aItems);
FHasCustomBtn := True;
Result := Self;
End;

Procedure TNeoShowMessageBuilder.Show;
Var
   LBtnText    : String;
   LBtnBuilder : TNeoDialogMessageButtonBuilder;
Begin
If FHasCustomBtn Then
   LBtnText := FBtnTextLoc.Resolve
Else
   LBtnText := NeoLang.T('dlg.ok');
LBtnBuilder := FBuilder.AddButton;
LBtnBuilder.Caption(LBtnText);
LBtnBuilder.Button.Role.Accent;
LBtnBuilder.Done.Show;
Free;
End;

{ TNeoConfirmMessageBuilder }

Constructor TNeoConfirmMessageBuilder.Create;
Begin
Inherited Create;
FBuilder := TNeoDialogMessageBuilder.Create;
FHasCustomOk := False;
FHasCustomCancel := False;
FBuilder.Title.Text(NeoLang.T('dlg.confirm')).Done;
FBuilder.Icon.Name('CircleHelp').Color($FF007AFF).Done;
End;

Destructor TNeoConfirmMessageBuilder.Destroy;
Begin
FBuilder.Free;
Inherited;
End;

Function TNeoConfirmMessageBuilder.Title(Const aValue : String) : TNeoConfirmMessageBuilder;
Begin
FBuilder.Title.Text(aValue).Done;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.Title(Const aLang : TNeoLang; Const aValue : String) : TNeoConfirmMessageBuilder;
Begin
FBuilder.Title.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.Title(Const aItems : Array Of TNeoLangText) : TNeoConfirmMessageBuilder;
Begin
FBuilder.Title.Text(aItems).Done;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.Text(Const aValue : String) : TNeoConfirmMessageBuilder;
Begin
FBuilder.Message.Text(aValue).Done;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.Text(Const aLang : TNeoLang; Const aValue : String) : TNeoConfirmMessageBuilder;
Begin
FBuilder.Message.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.Text(Const aItems : Array Of TNeoLangText) : TNeoConfirmMessageBuilder;
Begin
FBuilder.Message.Text(aItems).Done;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.OkButton(Const aValue : String) : TNeoConfirmMessageBuilder;
Begin
FOkTextLoc.SetNeutral(aValue);
FHasCustomOk := True;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.OkButton(Const aLang : TNeoLang; Const aValue : String) : TNeoConfirmMessageBuilder;
Begin
FOkTextLoc.SetLang(aLang, aValue);
FHasCustomOk := True;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.OkButton(Const aItems : Array Of TNeoLangText) : TNeoConfirmMessageBuilder;
Begin
FOkTextLoc.SetMany(aItems);
FHasCustomOk := True;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.CancelButton(Const aValue : String) : TNeoConfirmMessageBuilder;
Begin
FCancelTextLoc.SetNeutral(aValue);
FHasCustomCancel := True;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.CancelButton(Const aLang : TNeoLang; Const aValue : String) : TNeoConfirmMessageBuilder;
Begin
FCancelTextLoc.SetLang(aLang, aValue);
FHasCustomCancel := True;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.CancelButton(Const aItems : Array Of TNeoLangText) : TNeoConfirmMessageBuilder;
Begin
FCancelTextLoc.SetMany(aItems);
FHasCustomCancel := True;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.OnOk(aProc : TProc) : TNeoConfirmMessageBuilder;
Begin
FOnOk := aProc;
Result := Self;
End;

Function TNeoConfirmMessageBuilder.OnCancel(aProc : TProc) : TNeoConfirmMessageBuilder;
Begin
FOnCancel := aProc;
Result := Self;
End;

Procedure TNeoConfirmMessageBuilder.Show;
Var
   LOnOk, LOnCancel   : TProc;
   LBtnBuilder        : TNeoDialogMessageButtonBuilder;
   LOkText, LCancelTxt: String;
Begin
LOnOk     := FOnOk;
LOnCancel := FOnCancel;
If FHasCustomOk Then
   LOkText := FOkTextLoc.Resolve
Else
   LOkText := NeoLang.T('dlg.ok');
If FHasCustomCancel Then
   LCancelTxt := FCancelTextLoc.Resolve
Else
   LCancelTxt := NeoLang.T('dlg.cancel');

{ Botão Cancelar }
LBtnBuilder := FBuilder.AddButton;
LBtnBuilder
   .Caption(LCancelTxt)
   .OnClick(Procedure(Sender : TObject) Begin If Assigned(LOnCancel) Then LOnCancel; End);
LBtnBuilder.Button.Role.Secondary;

{ Botão Ok }
LBtnBuilder := FBuilder.AddButton;
LBtnBuilder
   .Caption(LOkText)
   .OnClick(Procedure(Sender : TObject) Begin If Assigned(LOnOk) Then LOnOk; End);
LBtnBuilder.Button.Role.Accent;

FBuilder.Show;
Free;
End;

{ TNeoWarningMessageBuilder }

Constructor TNeoWarningMessageBuilder.Create;
Begin
Inherited Create;
FBuilder := TNeoDialogMessageBuilder.Create;
FHasCustomBtn := False;
FBuilder.Title.Text(NeoLang.T('dlg.warning')).Done;
FBuilder.Icon.Name('Alert').Color($FFFFA500).Done;
End;

Destructor TNeoWarningMessageBuilder.Destroy;
Begin
FBuilder.Free;
Inherited;
End;

Function TNeoWarningMessageBuilder.Title(Const aValue : String) : TNeoWarningMessageBuilder;
Begin
FBuilder.Title.Text(aValue).Done;
Result := Self;
End;

Function TNeoWarningMessageBuilder.Title(Const aLang : TNeoLang; Const aValue : String) : TNeoWarningMessageBuilder;
Begin
FBuilder.Title.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoWarningMessageBuilder.Title(Const aItems : Array Of TNeoLangText) : TNeoWarningMessageBuilder;
Begin
FBuilder.Title.Text(aItems).Done;
Result := Self;
End;

Function TNeoWarningMessageBuilder.Text(Const aValue : String) : TNeoWarningMessageBuilder;
Begin
FBuilder.Message.Text(aValue).Done;
Result := Self;
End;

Function TNeoWarningMessageBuilder.Text(Const aLang : TNeoLang; Const aValue : String) : TNeoWarningMessageBuilder;
Begin
FBuilder.Message.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoWarningMessageBuilder.Text(Const aItems : Array Of TNeoLangText) : TNeoWarningMessageBuilder;
Begin
FBuilder.Message.Text(aItems).Done;
Result := Self;
End;

Function TNeoWarningMessageBuilder.TextButton(Const aValue : String) : TNeoWarningMessageBuilder;
Begin
FBtnTextLoc.SetNeutral(aValue);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoWarningMessageBuilder.TextButton(Const aLang : TNeoLang; Const aValue : String) : TNeoWarningMessageBuilder;
Begin
FBtnTextLoc.SetLang(aLang, aValue);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoWarningMessageBuilder.TextButton(Const aItems : Array Of TNeoLangText) : TNeoWarningMessageBuilder;
Begin
FBtnTextLoc.SetMany(aItems);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoWarningMessageBuilder.OnClick(aProc : TProc) : TNeoWarningMessageBuilder;
Begin
FOnClick := aProc;
Result   := Self;
End;

Procedure TNeoWarningMessageBuilder.Show;
Var
   LBtnBuilder : TNeoDialogMessageButtonBuilder;
   LOnClick    : TProc;
   LBtnText    : String;
Begin
LOnClick := FOnClick;
If FHasCustomBtn Then
   LBtnText := FBtnTextLoc.Resolve
Else
   LBtnText := NeoLang.T('dlg.ok');
LBtnBuilder := FBuilder.AddButton;
LBtnBuilder
   .Caption(LBtnText)
   .OnClick(Procedure(Sender : TObject) Begin If Assigned(LOnClick) Then LOnClick(); End);
LBtnBuilder.Button.Role.Secondary;

FBuilder.Show;
Free;
End;

{ TNeoSuccessMessageBuilder }

Constructor TNeoSuccessMessageBuilder.Create;
Begin
Inherited Create;
FBuilder := TNeoDialogMessageBuilder.Create;
FHasCustomBtn := False;
FBuilder.Title.Text(NeoLang.T('dlg.success')).Done;
FBuilder.Icon.Name('CircleCheck').Color($FF28A745).Done;
End;

Destructor TNeoSuccessMessageBuilder.Destroy;
Begin
FBuilder.Free;
Inherited;
End;

Function TNeoSuccessMessageBuilder.Title(Const aValue : String) : TNeoSuccessMessageBuilder;
Begin
FBuilder.Title.Text(aValue).Done;
Result := Self;
End;

Function TNeoSuccessMessageBuilder.Title(Const aLang : TNeoLang; Const aValue : String) : TNeoSuccessMessageBuilder;
Begin
FBuilder.Title.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoSuccessMessageBuilder.Title(Const aItems : Array Of TNeoLangText) : TNeoSuccessMessageBuilder;
Begin
FBuilder.Title.Text(aItems).Done;
Result := Self;
End;

Function TNeoSuccessMessageBuilder.Text(Const aValue : String) : TNeoSuccessMessageBuilder;
Begin
FBuilder.Message.Text(aValue).Done;
Result := Self;
End;

Function TNeoSuccessMessageBuilder.Text(Const aLang : TNeoLang; Const aValue : String) : TNeoSuccessMessageBuilder;
Begin
FBuilder.Message.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoSuccessMessageBuilder.Text(Const aItems : Array Of TNeoLangText) : TNeoSuccessMessageBuilder;
Begin
FBuilder.Message.Text(aItems).Done;
Result := Self;
End;

Function TNeoSuccessMessageBuilder.TextButton(Const aValue : String) : TNeoSuccessMessageBuilder;
Begin
FBtnTextLoc.SetNeutral(aValue);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoSuccessMessageBuilder.TextButton(Const aLang : TNeoLang; Const aValue : String) : TNeoSuccessMessageBuilder;
Begin
FBtnTextLoc.SetLang(aLang, aValue);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoSuccessMessageBuilder.TextButton(Const aItems : Array Of TNeoLangText) : TNeoSuccessMessageBuilder;
Begin
FBtnTextLoc.SetMany(aItems);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoSuccessMessageBuilder.OnClick(aProc : TProc) : TNeoSuccessMessageBuilder;
Begin
FOnClick := aProc;
Result   := Self;
End;

Procedure TNeoSuccessMessageBuilder.Show;
Var
   LBtnBuilder : TNeoDialogMessageButtonBuilder;
   LOnClick    : TProc;
   LBtnText    : String;
Begin
LOnClick := FOnClick;
If FHasCustomBtn Then
   LBtnText := FBtnTextLoc.Resolve
Else
   LBtnText := NeoLang.T('dlg.ok');
LBtnBuilder := FBuilder.AddButton;
LBtnBuilder
   .Caption(LBtnText)
   .Bg($FF28A745)
   .OnClick(Procedure(Sender : TObject) Begin If Assigned(LOnClick) Then LOnClick(); End);
LBtnBuilder.Button.Text.Font.Color(TAlphaColors.White).Done.Done;

FBuilder.Show;
Free;
End;

{ TNeoErrorMessageBuilder }

Constructor TNeoErrorMessageBuilder.Create;
Begin
Inherited Create;
FBuilder := TNeoDialogMessageBuilder.Create;
FHasCustomBtn := False;
FBuilder.Title.Text(NeoLang.T('dlg.error')).Done;
FBuilder.Icon.Name('CircleCancel').Color($FFDC3545).Done;
End;

Destructor TNeoErrorMessageBuilder.Destroy;
Begin
FBuilder.Free;
Inherited;
End;

Function TNeoErrorMessageBuilder.Title(Const aValue : String) : TNeoErrorMessageBuilder;
Begin
FBuilder.Title.Text(aValue).Done;
Result := Self;
End;

Function TNeoErrorMessageBuilder.Title(Const aLang : TNeoLang; Const aValue : String) : TNeoErrorMessageBuilder;
Begin
FBuilder.Title.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoErrorMessageBuilder.Title(Const aItems : Array Of TNeoLangText) : TNeoErrorMessageBuilder;
Begin
FBuilder.Title.Text(aItems).Done;
Result := Self;
End;

Function TNeoErrorMessageBuilder.Text(Const aValue : String) : TNeoErrorMessageBuilder;
Begin
FBuilder.Message.Text(aValue).Done;
Result := Self;
End;

Function TNeoErrorMessageBuilder.Text(Const aLang : TNeoLang; Const aValue : String) : TNeoErrorMessageBuilder;
Begin
FBuilder.Message.Text(aLang, aValue).Done;
Result := Self;
End;

Function TNeoErrorMessageBuilder.Text(Const aItems : Array Of TNeoLangText) : TNeoErrorMessageBuilder;
Begin
FBuilder.Message.Text(aItems).Done;
Result := Self;
End;

Function TNeoErrorMessageBuilder.TextButton(Const aValue : String) : TNeoErrorMessageBuilder;
Begin
FBtnTextLoc.SetNeutral(aValue);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoErrorMessageBuilder.TextButton(Const aLang : TNeoLang; Const aValue : String) : TNeoErrorMessageBuilder;
Begin
FBtnTextLoc.SetLang(aLang, aValue);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoErrorMessageBuilder.TextButton(Const aItems : Array Of TNeoLangText) : TNeoErrorMessageBuilder;
Begin
FBtnTextLoc.SetMany(aItems);
FHasCustomBtn := True;
Result := Self;
End;

Function TNeoErrorMessageBuilder.OnClick(aProc : TProc) : TNeoErrorMessageBuilder;
Begin
FOnClick := aProc;
Result   := Self;
End;

Procedure TNeoErrorMessageBuilder.Show;
Var
   LBtnBuilder : TNeoDialogMessageButtonBuilder;
   LOnClick    : TProc;
   LBtnText    : String;
Begin
LOnClick := FOnClick;
If FHasCustomBtn Then
   LBtnText := FBtnTextLoc.Resolve
Else
   LBtnText := NeoLang.T('dlg.ok');
LBtnBuilder := FBuilder.AddButton;
LBtnBuilder
   .Caption(LBtnText)
   .Bg($FFDC3545)
   .OnClick(Procedure(Sender : TObject) Begin If Assigned(LOnClick) Then LOnClick(); End);
LBtnBuilder.Button.Text.Font.Color(TAlphaColors.White).Done.Done;

FBuilder.Show;
Free;
End;

end.
