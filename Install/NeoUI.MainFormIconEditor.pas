{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.MainFormIconEditor;

Interface

{$IFDEF MSWINDOWS}

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.DateUtils,
   System.Generics.Collections,
   System.Rtti,
   FMX.Utils,
   FMX.Types,
   FMX.Controls,
   FMX.Objects,
   FMX.StdCtrls,
   FMX.Graphics,
   FMX.MultiResBitmap,
   FMX.Effects,
   System.Actions,
   FMX.ActnList,
   FMX.Layouts,
   FMX.Filter.Effects,
   DesignEditors,
   DesignIntf,
   DesignMenus,
   NeoUI.CoreIcon,
   NeoUI.CoreImage,
   NeoUI.MainForm,
   NeoUI.MainFormIcons,
   NeoUI.MainFormImages;

Type
   TNeoMainFormIconEditor = Class(TComponentEditor)
   Private
      Procedure EditIcons;
      Procedure EditImages;
   Public
      Function  GetVerbCount            : Integer; Override;
      Function  GetVerb(aIndex : Integer) : String;  Override;
      Procedure ExecuteVerb(aIndex : Integer);       Override;
      Procedure PrepareItem(aIndex : Integer; Const aItem : IMenuItem); Override;
   End;

   TNeoMainMenuIconsProperty = Class(TClassProperty)
   Public
      Function  GetAttributes : TPropertyAttributes; Override;
      Procedure GetProperties(aProc : TGetPropProc); Override;
      Procedure Edit;                                Override;
      Function  GetValue : String;                   Override;
      Function  GetIsDefault : Boolean;              Override;
   End;

   TNeoMainFormImagesProperty = Class(TClassProperty)
   Public
      Function  GetAttributes : TPropertyAttributes; Override;
      Procedure GetProperties(aProc : TGetPropProc); Override;
      Procedure Edit;                                Override;
      Function  GetValue : String;                   Override;
      Function  GetIsDefault : Boolean;              Override;
   End;

{$ENDIF}

Implementation

Uses
   FMX.Dialogs,
   NeoUI.IDE.ProjectIcons;

{$IFDEF MSWINDOWS}

{ TNeoMainFormIconEditor }

Procedure TNeoMainFormIconEditor.EditIcons;
Var
   LForm : TNeoMainForm;
   LDlg  : TNeoProjectIcons;
Begin
LDlg  := TNeoProjectIcons.Create(Nil);
LForm := GetComponent As TNeoMainForm;
LDlg.IconsList := LForm.AppIcons;
LDlg.ShowModal;
If LDlg.Ok Then
   Begin
   LForm.AppIcons.Assign(LDlg.IconsList);
   Designer.Modified;
   NeoUIIDEResetProjectAppIconsSync;
   NeoUIIDESyncProjectAppIcons;
   End;
FreeAndNil(LDlg);
End;

Procedure TNeoMainFormIconEditor.EditImages;
Var
   LForm : TNeoMainForm;
   LDlg  : TNeoProjectImages;
Begin
LDlg  := TNeoProjectImages.Create(Nil);
LForm := GetComponent As TNeoMainForm;
LDlg.ImagesList := LForm.AppImages;
LDlg.ShowModal;
If LDlg.Ok Then
   Begin
   LForm.AppImages.Assign(LDlg.ImagesList);
   Designer.Modified;
   End;
FreeAndNil(LDlg);
End;

Procedure TNeoMainFormIconEditor.ExecuteVerb(aIndex : Integer);
Begin
Inherited;
Case aIndex Of
   0 : EditIcons;
   1 : EditImages;
   End;
End;

Function TNeoMainFormIconEditor.GetVerb(aIndex : Integer) : String;
Begin
Case aIndex Of
   0 : Result := 'App Icons editor';
   1 : Result := 'App Images editor';
   End;
End;

Function TNeoMainFormIconEditor.GetVerbCount : Integer;
Begin
Result := 2;
End;

Procedure TNeoMainFormIconEditor.PrepareItem(aIndex : Integer; Const aItem : IMenuItem);
Begin
Inherited;
End;

{ TNeoMainMenuIconsProperty }

Procedure TNeoMainMenuIconsProperty.Edit;
Var
   LIcons : TNeoCollectionIcons;
   LDlg   : TNeoProjectIcons;
Begin
LDlg           := TNeoProjectIcons.Create(Nil);
LIcons         := TNeoCollectionIcons(GetOrdValue);
LDlg.IconsList := LIcons;
LDlg.ShowModal;
If LDlg.Ok Then
   Begin
   LIcons.Assign(LDlg.IconsList);
   Modified;
   NeoUIIDEResetProjectAppIconsSync;
   NeoUIIDESyncProjectAppIcons;
   End;
FreeAndNil(LDlg);
End;

Function TNeoMainMenuIconsProperty.GetAttributes : TPropertyAttributes;
Begin
Result := [paDialog];
End;

Procedure TNeoMainMenuIconsProperty.GetProperties(aProc : TGetPropProc);
Begin
Inherited;
End;

Function TNeoMainMenuIconsProperty.GetValue : String;
Var
   LCount : Integer;
Begin
LCount := TNeoCollectionIcons(GetOrdValue).CountProject;
If LCount = 0 Then
   Result := 'No Icons'
Else
   Result := LCount.ToString + ' Icons';
End;

Function TNeoMainMenuIconsProperty.GetIsDefault : Boolean;
Begin
Result := TNeoCollectionIcons(GetOrdValue).CountProject = 0;
End;

{ TNeoMainFormImagesProperty }

Procedure TNeoMainFormImagesProperty.Edit;
Var
   LImages : TNeoCollectionImages;
   LDlg    : TNeoProjectImages;
Begin
LDlg            := TNeoProjectImages.Create(Nil);
LImages         := TNeoCollectionImages(GetOrdValue);
LDlg.ImagesList := LImages;
LDlg.ShowModal;
If LDlg.Ok Then
   Begin
   LImages.Assign(LDlg.ImagesList);
   Modified;
   End;
FreeAndNil(LDlg);
End;

Function TNeoMainFormImagesProperty.GetAttributes : TPropertyAttributes;
Begin
Result := [paDialog];
End;

Procedure TNeoMainFormImagesProperty.GetProperties(aProc : TGetPropProc);
Begin
Inherited;
End;

Function TNeoMainFormImagesProperty.GetValue : String;
Var
   LCount : Integer;
Begin
LCount := TNeoCollectionImages(GetOrdValue).Count;
If LCount = 0 Then
   Result := 'No Images'
Else
   Result := LCount.ToString + ' Images';
End;

Function TNeoMainFormImagesProperty.GetIsDefault : Boolean;
Begin
Result := TNeoCollectionImages(GetOrdValue).Count = 0;
End;

{$ENDIF}

End.
