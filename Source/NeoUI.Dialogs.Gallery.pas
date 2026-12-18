{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.Dialogs.Gallery;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Gallery;

type
   TNeoGalleryDialogBuilder = class
   private
      FKind        : TNeoGalleryMediaKind;
      FMultiSelect : Boolean;
      FMaxCount    : Integer;
      FOnResult    : TNeoGalleryResultProc;
      FOnCancel    : TNeoGalleryCancelProc;
   public
      constructor Create;
      function Images : TNeoGalleryDialogBuilder;
      function Videos : TNeoGalleryDialogBuilder;
      function Any : TNeoGalleryDialogBuilder;
      function MultiSelect(const aValue : Boolean = True) : TNeoGalleryDialogBuilder;
      function MaxCount(const aValue : Integer) : TNeoGalleryDialogBuilder;
      function OnResult(const aProc : TNeoGalleryResultProc) : TNeoGalleryDialogBuilder;
      function OnCancel(const aProc : TNeoGalleryCancelProc) : TNeoGalleryDialogBuilder;
      procedure Show;
   end;

implementation

{ TNeoGalleryDialogBuilder }

constructor TNeoGalleryDialogBuilder.Create;
begin
inherited Create;
FKind        := gmkImages;
FMultiSelect := False;
FMaxCount    := 20;
FOnResult    := nil;
FOnCancel    := nil;
end;

function TNeoGalleryDialogBuilder.Images : TNeoGalleryDialogBuilder;
begin
FKind  := gmkImages;
Result := Self;
end;

function TNeoGalleryDialogBuilder.Videos : TNeoGalleryDialogBuilder;
begin
FKind  := gmkVideos;
Result := Self;
end;

function TNeoGalleryDialogBuilder.Any : TNeoGalleryDialogBuilder;
begin
FKind  := gmkAny;
Result := Self;
end;

function TNeoGalleryDialogBuilder.MultiSelect(const aValue : Boolean) : TNeoGalleryDialogBuilder;
begin
FMultiSelect := aValue;
Result       := Self;
end;

function TNeoGalleryDialogBuilder.MaxCount(const aValue : Integer) : TNeoGalleryDialogBuilder;
begin
if aValue > 0 then
   FMaxCount := aValue;
Result := Self;
end;

function TNeoGalleryDialogBuilder.OnResult(const aProc : TNeoGalleryResultProc) : TNeoGalleryDialogBuilder;
begin
FOnResult := aProc;
Result    := Self;
end;

function TNeoGalleryDialogBuilder.OnCancel(const aProc : TNeoGalleryCancelProc) : TNeoGalleryDialogBuilder;
begin
FOnCancel := aProc;
Result    := Self;
end;

procedure TNeoGalleryDialogBuilder.Show;
var
   LKind        : TNeoGalleryMediaKind;
   LMulti       : Boolean;
   LMax         : Integer;
   LOnResult    : TNeoGalleryResultProc;
   LOnCancel    : TNeoGalleryCancelProc;
begin
LKind     := FKind;
LMulti    := FMultiSelect;
LMax      := FMaxCount;
LOnResult := FOnResult;
LOnCancel := FOnCancel;
{ Builder e descartavel; captura valores locais. }
TNeoGallery.Pick(LKind, LMulti, LMax, LOnResult, LOnCancel);
Free;
end;

end.
