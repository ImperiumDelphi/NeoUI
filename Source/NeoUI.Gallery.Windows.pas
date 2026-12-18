{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.Gallery.Windows;

interface

{$IFDEF MSWINDOWS}
uses
   System.SysUtils,
   System.Classes,
   System.Generics.Collections,
   NeoUI.Gallery;

type
   TNeoWindowsGalleryPicker = class(TInterfacedObject, INeoGalleryPicker)
   public
      procedure Pick(
         const aKind : TNeoGalleryMediaKind;
         const aMultiSelect : Boolean;
         const aMaxCount : Integer;
         const aOnResult : TNeoGalleryResultProc;
         const aOnCancel : TNeoGalleryCancelProc);
      procedure Cancel;
   end;
{$ENDIF}

implementation

{$IFDEF MSWINDOWS}
uses
   System.IOUtils,
   System.UITypes,
   FMX.Dialogs;

{ TNeoWindowsGalleryPicker }

procedure TNeoWindowsGalleryPicker.Cancel;
begin
{ Modal dialog — nada a cancelar assincronamente. }
end;

procedure TNeoWindowsGalleryPicker.Pick(
   const aKind : TNeoGalleryMediaKind;
   const aMultiSelect : Boolean;
   const aMaxCount : Integer;
   const aOnResult : TNeoGalleryResultProc;
   const aOnCancel : TNeoGalleryCancelProc);
var
   LDlg   : TOpenDialog;
   LPaths : TList<String>;
   LI     : Integer;
   LMax   : Integer;
begin
LMax := aMaxCount;
if LMax <= 0 then
   LMax := 20;

LDlg := TOpenDialog.Create(nil);
try
   case aKind of
      gmkVideos:
         begin
         LDlg.Filter     := 'Videos|*.mp4;*.mov;*.avi;*.mkv|All|*.*';
         LDlg.DefaultExt := 'mp4';
         end;
      gmkAny:
         LDlg.Filter := 'Media|*.png;*.jpg;*.jpeg;*.webp;*.gif;*.mp4;*.mov|All|*.*';
   else
      begin
      LDlg.Filter     := 'Images|*.png;*.jpg;*.jpeg;*.webp;*.gif;*.bmp|All|*.*';
      LDlg.DefaultExt := 'png';
      end;
      end;

   LDlg.Options := LDlg.Options + [TOpenOption.ofPathMustExist, TOpenOption.ofFileMustExist];
   if aMultiSelect then
      LDlg.Options := LDlg.Options + [TOpenOption.ofAllowMultiSelect];

   if not LDlg.Execute then
      begin
      if Assigned(aOnCancel) then
         aOnCancel();
      Exit;
      end;

   LPaths := TList<String>.Create;
   try
      if aMultiSelect and (LDlg.Files.Count > 0) then
         begin
         for LI := 0 to LDlg.Files.Count - 1 do
            begin
            if LPaths.Count >= LMax then
               Break;
            if TFile.Exists(LDlg.Files[LI]) then
               LPaths.Add(LDlg.Files[LI]);
            end;
         end
      else if TFile.Exists(LDlg.FileName) then
         LPaths.Add(LDlg.FileName);

      if LPaths.Count = 0 then
         begin
         if Assigned(aOnCancel) then
            aOnCancel();
         end
      else if Assigned(aOnResult) then
         aOnResult(LPaths.ToArray);
   finally
      LPaths.Free;
      end;
finally
   LDlg.Free;
   end;
end;

{$ENDIF}

end.
