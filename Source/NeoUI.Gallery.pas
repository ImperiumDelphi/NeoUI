{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.Gallery;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Generics.Collections,
   System.IOUtils;

type
   TNeoGalleryMediaKind = (gmkImages, gmkVideos, gmkAny);

   TNeoGalleryResultProc = reference to procedure(const aPaths : TArray<String>);
   TNeoGalleryCancelProc = reference to procedure;

   INeoGalleryPicker = interface
      ['{B8C1D2E3-4F5A-6789-ABCD-EF0123456789}']
      procedure Pick(
         const aKind : TNeoGalleryMediaKind;
         const aMultiSelect : Boolean;
         const aMaxCount : Integer;
         const aOnResult : TNeoGalleryResultProc;
         const aOnCancel : TNeoGalleryCancelProc);
      procedure Cancel;
   end;

   TNeoGallery = class
   private
      class var FPicker : INeoGalleryPicker;
      class var FBusy   : Boolean;
      class function EnsurePicker : INeoGalleryPicker;
   public
      class function CacheDir : String;
      class function NewTempFile(const aExt : String) : String;
      class procedure Pick(
         const aKind : TNeoGalleryMediaKind;
         const aMultiSelect : Boolean;
         const aMaxCount : Integer;
         const aOnResult : TNeoGalleryResultProc;
         const aOnCancel : TNeoGalleryCancelProc);
      class procedure CancelActive;
      class function IsBusy : Boolean;
   end;

implementation

{$IF DEFINED(ANDROID)}
uses NeoUI.Gallery.Android;
{$ELSEIF DEFINED(IOS)}
uses NeoUI.Gallery.iOS;
{$ELSEIF DEFINED(MSWINDOWS)}
uses NeoUI.Gallery.Windows;
{$ENDIF}

{ TNeoGallery }

class function TNeoGallery.CacheDir : String;
begin
Result := TPath.Combine(TPath.GetCachePath, TPath.Combine('NeoUI', 'Gallery'));
ForceDirectories(Result);
end;

class function TNeoGallery.NewTempFile(const aExt : String) : String;
var
   LExt : String;
begin
LExt := aExt.Trim;
if (LExt <> '') and (LExt[1] <> '.') then
   LExt := '.' + LExt;
if LExt = '' then
   LExt := '.jpg';
Result := TPath.Combine(CacheDir,
   FormatDateTime('yyyymmddhhnnsszzz', Now) + '_' + IntToHex(Random(MaxInt), 8) + LExt);
end;

class function TNeoGallery.EnsurePicker : INeoGalleryPicker;
begin
if FPicker = nil then
   begin
   {$IF DEFINED(ANDROID)}
   FPicker := TNeoAndroidGalleryPicker.Create;
   {$ELSEIF DEFINED(IOS)}
   FPicker := TNeoIOSGalleryPicker.Create;
   {$ELSEIF DEFINED(MSWINDOWS)}
   FPicker := TNeoWindowsGalleryPicker.Create;
   {$ELSE}
   FPicker := nil;
   {$ENDIF}
   end;
Result := FPicker;
end;

class function TNeoGallery.IsBusy : Boolean;
begin
Result := FBusy;
end;

class procedure TNeoGallery.CancelActive;
begin
if (FPicker <> nil) and FBusy then
   FPicker.Cancel;
FBusy := False;
end;

class procedure TNeoGallery.Pick(
   const aKind : TNeoGalleryMediaKind;
   const aMultiSelect : Boolean;
   const aMaxCount : Integer;
   const aOnResult : TNeoGalleryResultProc;
   const aOnCancel : TNeoGalleryCancelProc);
var
   LPicker : INeoGalleryPicker;
begin
if FBusy then
   Exit;
LPicker := EnsurePicker;
if LPicker = nil then
   begin
   if Assigned(aOnCancel) then
      TThread.ForceQueue(nil,
         procedure
         begin
         aOnCancel();
         end);
   Exit;
   end;

FBusy := True;
LPicker.Pick(aKind, aMultiSelect, aMaxCount,
   procedure(const aPaths : TArray<String>)
   var
      LCopy : TArray<String>;
   begin
   FBusy := False;
   LCopy := Copy(aPaths);
   if Assigned(aOnResult) then
      TThread.ForceQueue(nil,
         procedure
         begin
         aOnResult(LCopy);
         end);
   end,
   procedure
   begin
   FBusy := False;
   if Assigned(aOnCancel) then
      TThread.ForceQueue(nil,
         procedure
         begin
         aOnCancel();
         end);
   end);
end;

initialization
Randomize;

end.
