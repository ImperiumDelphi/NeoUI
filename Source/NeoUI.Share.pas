{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.Share;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Generics.Collections;

type
   TNeoShareDoneProc = reference to procedure(const aOk : Boolean);

   { Facade sobre IFMXShareSheetActionsService (Android/iOS).
     Windows: fallback abre o arquivo / pasta no Explorer.
     Android: exige Secure File Sharing no .dproj (FileProvider). }
   TNeoShare = class
   private
      FFiles   : TList<String>;
      FText    : String;
      FOnDone  : TNeoShareDoneProc;
      constructor CreateInternal;
      function TryShareNative : Boolean;
      function TryShareWindowsFallback : Boolean;
   public
      destructor Destroy; override;
      class function Files(const aPaths : TArray<String>) : TNeoShare; overload;
      class function Files(const aPaths : TList<String>) : TNeoShare; overload;
      function Text(const aValue : String) : TNeoShare;
      function OnDone(const aProc : TNeoShareDoneProc) : TNeoShare;
      procedure Show;
   end;

implementation

uses
   System.IOUtils,
   FMX.Types,
   FMX.Forms,
   FMX.Controls,
   FMX.Platform,
   FMX.MediaLibrary
{$IFDEF MSWINDOWS}
   , Winapi.Windows
   , Winapi.ShellAPI
{$ENDIF}
   ;

{ TNeoShare }

constructor TNeoShare.CreateInternal;
begin
inherited Create;
FFiles := TList<String>.Create;
FText  := '';
end;

destructor TNeoShare.Destroy;
begin
FFiles.Free;
inherited;
end;

class function TNeoShare.Files(const aPaths : TArray<String>) : TNeoShare;
var
   LPath : String;
begin
Result := TNeoShare.CreateInternal;
for LPath in aPaths do
   if (LPath <> '') and TFile.Exists(LPath) then
      Result.FFiles.Add(LPath);
end;

class function TNeoShare.Files(const aPaths : TList<String>) : TNeoShare;
var
   LPath : String;
begin
Result := TNeoShare.CreateInternal;
if aPaths = nil then
   Exit;
for LPath in aPaths do
   if (LPath <> '') and TFile.Exists(LPath) then
      Result.FFiles.Add(LPath);
end;

function TNeoShare.Text(const aValue : String) : TNeoShare;
begin
FText := aValue;
Result := Self;
end;

function TNeoShare.OnDone(const aProc : TNeoShareDoneProc) : TNeoShare;
begin
FOnDone := aProc;
Result := Self;
end;

function TNeoShare.TryShareNative : Boolean;
var
   LShare : IFMXShareSheetActionsService;
   LCtrl  : TControl;
   LArr   : TArray<String>;
begin
Result := False;
if FFiles.Count = 0 then
   Exit;
if not TPlatformServices.Current.SupportsPlatformService(
      IFMXShareSheetActionsService, LShare) then
   Exit;

LArr := FFiles.ToArray;
LCtrl := nil;
if (Screen <> nil) and (Screen.ActiveForm <> nil) and (Screen.ActiveForm.ChildrenCount > 0) then
   if Screen.ActiveForm.Children[0] is TControl then
      LCtrl := TControl(Screen.ActiveForm.Children[0]);

LShare.Share(LCtrl, FText, LArr);
Result := True;
end;

function TNeoShare.TryShareWindowsFallback : Boolean;
{$IFDEF MSWINDOWS}
var
   LPath : String;
begin
Result := False;
if FFiles.Count = 0 then
   Exit;
LPath := FFiles[0];
if FFiles.Count = 1 then
   Result := ShellExecute(0, 'open', PChar(LPath), nil, nil, SW_SHOWNORMAL) > 32
else
   Result := ShellExecute(0, 'explore', PChar(ExtractFilePath(LPath)), nil, nil, SW_SHOWNORMAL) > 32;
end;
{$ELSE}
begin
Result := False;
end;
{$ENDIF}

procedure TNeoShare.Show;
var
   LOk   : Boolean;
   LDone : TNeoShareDoneProc;
begin
LOk := False;
LDone := FOnDone;
FOnDone := nil;
try
   if FFiles.Count = 0 then
      Exit;
   try
      LOk := TryShareNative;
      if not LOk then
         LOk := TryShareWindowsFallback;
   except
      LOk := False;
   end;
finally
   if Assigned(LDone) then
      try
         LDone(LOk);
      except
      end;
   Destroy;
end;
end;

end.
