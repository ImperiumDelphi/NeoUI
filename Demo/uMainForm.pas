Unit uMainForm;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Variants,
   FMX.Types,
   FMX.Controls,
   FMX.Forms,
   FMX.Graphics,
   FMX.Dialogs,
   NeoUI.MainForm;

Type
   TMainForm = Class(TNeoMainForm)
   Private
   Protected
      Procedure DoCreate; Override;
   Public
   End;

Var
   MainForm : TMainForm;

Implementation

Uses
   NeoUI.Interfaces;

{$R *.fmx}

Procedure TMainForm.DoCreate;
Begin
Inherited DoCreate;
Caption := 'NeoUI Showcase — Mobile';
{$IF Defined(MSWINDOWS) Or Defined(MACOS)}
ClientWidth  := 390;
ClientHeight := 780;
{$ENDIF}
{ AppTheme já nasce populado com a paleta default soberana Slate & Deep Navy (Light & Dark) }

{ Configura navegação Voltar (Android Back + Windows ESC + confirmação na raiz) }
AppTitle.Back.HandleAndroidBack := True;
AppTitle.Back.HandleWindowsEsc  := True;
AppTitle.Back.AutoHideOnRoot    := True;
AppTitle.Back.ExitMode          := TNeoBackExitMode.beConfirm;
End;

End.
