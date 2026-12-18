{*******************************************************************************
  NeoUI FMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit FMX.NeoUIRegister;

interface

{$DEFINE INSTALL}

Uses
   System.Classes,
   System.Types,
   DesignIntF,
   DesignEditors,
   VCLEditors,
   NeoUI.Form,
   NeoUI.MainForm,
   NeoUI.CoreIcon,
   NeoUI.CoreImage,
   NeoUI.IDE.ProjectFrames,
   NeoUI.MainFormIconEditor;

Procedure Register;

function GetVersion(aMinor: Boolean = True; aRelease: Boolean = True; aBuild: Boolean = True): string;
procedure RegisterSplashScreen;
procedure RegisterAboutBox;

implementation

Uses
   ToolsAPI,
   Winapi.Windows,
   System.SysUtils,
   System.IOUtils,
   System.Generics.Collections,
   FMX.Graphics,
   FMX.Dialogs,
   Vcl.Graphics,
   NeoUI.Logs,
   NeoUI.IDE.ProjectIcons,
   NeoUI.IDE.IconCompletionPopup,
   NeoUI.NaviBarFrame.IDE,
   NeoUI.TitleBar;

type
   TNeoNaviBarFrameSelection = class(TSelectionEditor, ISelectionPropertyFilter)
   public
      procedure FilterProperties(const ASelection: IDesignerSelections; const ASelectionProperties: IInterfaceList);
   end;

   TNeoIconNamesProperty = class(TStringProperty, ICustomPropertyListDrawing,
      ICustomPropertyDrawing, ICustomPropertyDrawing80)
   public
      function GetAttributes: TPropertyAttributes; override;
      procedure GetValues(Proc: TGetStrProc); override;
      procedure ListMeasureHeight(const Value: string; ACanvas: TCanvas; var AHeight: Integer);
      procedure ListMeasureWidth(const Value: string; ACanvas: TCanvas; var AWidth: Integer);
      procedure ListDrawValue(const Value: string; ACanvas: TCanvas; const ARect: TRect; ASelected: Boolean);
      procedure PropDrawName(ACanvas: TCanvas; const ARect: TRect; ASelected: Boolean);
      procedure PropDrawValue(ACanvas: TCanvas; const ARect: TRect; ASelected: Boolean);
      function PropDrawNameRect(const ARect: TRect): TRect;
      function PropDrawValueRect(const ARect: TRect): TRect;
   end;

procedure TNeoNaviBarFrameSelection.FilterProperties(const ASelection: IDesignerSelections; const ASelectionProperties: IInterfaceList);
var
   I     : Integer;
   LProp : IProperty;
begin
for I := ASelectionProperties.Count - 1 downto 0 do
   if Supports(ASelectionProperties[I], IProperty, LProp) and SameText(LProp.GetName, 'NaviBarColor') then
      ASelectionProperties.Delete(I);
end;

function TNeoIconNamesProperty.GetAttributes: TPropertyAttributes;
begin
Result := [paValueList, paSortList];
end;

procedure TNeoIconNamesProperty.GetValues(Proc: TGetStrProc);
var
   LNames : TList<string>;
   LName  : string;
begin
NeoUIIDESyncProjectAppIcons;
LNames := NeoIcons.GetIconNamesBySource(TNeoIconSource.isAll);
try
   if LNames <> nil then
      for LName in LNames do
         Proc(LName);
finally
   LNames.Free;
   end;
end;

procedure TNeoIconNamesProperty.ListMeasureHeight(const Value: string; ACanvas: TCanvas; var AHeight: Integer);
begin
if AHeight < 40 then
   AHeight := 40;
end;

procedure TNeoIconNamesProperty.ListMeasureWidth(const Value: string; ACanvas: TCanvas; var AWidth: Integer);
begin
if not NeoIcons.GetInternalIcon(Value).IsEmpty then
   AWidth := AWidth + 28 + 6;
end;

procedure TNeoIconNamesProperty.ListDrawValue(const Value: string; ACanvas: TCanvas; const ARect: TRect; ASelected: Boolean);
const
   cGlyph = 28;
var
   LText : TRect;
   LY    : Integer;
begin
ACanvas.FillRect(ARect);
LText := ARect;
if not NeoIcons.GetInternalIcon(Value).IsEmpty then
   begin
   LY := ARect.Top + (ARect.Height - cGlyph) div 2;
   DrawIconPreview(ACanvas, ARect.Left + 2, LY, Value, ACanvas.Brush.Color, ACanvas.Font.Color, cGlyph);
   LText.Left := ARect.Left + 2 + cGlyph + 4;
   end;
DefaultPropertyListDrawValue(Value, ACanvas, LText, ASelected);
end;

procedure TNeoIconNamesProperty.PropDrawName(ACanvas: TCanvas; const ARect: TRect; ASelected: Boolean);
begin
DefaultPropertyDrawName(Self, ACanvas, ARect);
end;

procedure TNeoIconNamesProperty.PropDrawValue(ACanvas: TCanvas; const ARect: TRect; ASelected: Boolean);
var
   LSize : Integer;
   LY    : Integer;
begin
ACanvas.FillRect(ARect);
if NeoIcons.GetInternalIcon(GetValue).IsEmpty then
   Exit;
LSize := ARect.Height;
if LSize > 28 then
   LSize := 28;
LY := ARect.Top + (ARect.Height - LSize) div 2;
DrawIconPreview(ACanvas, ARect.Left, LY, GetValue, ACanvas.Brush.Color, ACanvas.Font.Color, LSize);
end;

function TNeoIconNamesProperty.PropDrawNameRect(const ARect: TRect): TRect;
begin
Result := ARect;
end;

function TNeoIconNamesProperty.PropDrawValueRect(const ARect: TRect): TRect;
var
   LSize : Integer;
begin
if NeoIcons.GetInternalIcon(GetValue).IsEmpty then
   Exit(TRect.Empty);
LSize := ARect.Height;
if LSize > 28 then
   LSize := 28;
Result := Rect(ARect.Left, ARect.Top, ARect.Left + LSize, ARect.Bottom);
end;

function GetVersion(aMinor: Boolean = True; aRelease: Boolean = True; aBuild: Boolean = True): string;
Var
   VerInfoSize  : DWORD;
   VerInfo      : Pointer;
   VerValueSize : DWORD;
   VerValue     : PVSFixedFileInfo;
   Dummy        : DWORD;
   strBuffer    : Array [0 .. MAX_PATH] Of Char;
Begin
Result := '1.0.0.0';
If GetModuleFileName(hInstance, strBuffer, MAX_PATH) = 0 Then Exit;

VerInfoSize := GetFileVersionInfoSize(strBuffer, Dummy);
If VerInfoSize <> 0 Then
   Begin
   GetMem(VerInfo, VerInfoSize);
   Try
      If GetFileVersionInfo(strBuffer, 0, VerInfoSize, VerInfo) Then
         Begin
         If VerQueryValue(VerInfo, '\', Pointer(VerValue), VerValueSize) And (VerValue <> Nil) Then
            Begin
            Result := IntToStr(VerValue^.dwFileVersionMS Shr 16);
            If aMinor   Then Result := Result + '.' + IntToStr(VerValue^.dwFileVersionMS And $FFFF);
            If aRelease Then Result := Result + '.' + IntToStr(VerValue^.dwFileVersionLS Shr 16);
            If aBuild   Then Result := Result + '.' + IntToStr(VerValue^.dwFileVersionLS And $FFFF);
            End;
         End;
   Finally
      FreeMem(VerInfo, VerInfoSize);
      End;
   End;
End;

const
   ICON_SPLASH = 'NEOUI_SPLASH';
   ICON_ABOUT  = 'NEOUI_SPLASH';

var
   AboutBoxServices : IOTAAboutBoxServices = nil;
   AboutBoxIndex    : Integer = -1;

resourcestring
   resPackageName      = 'NeoUI FMX';
   resLicence          = 'Full Edition for RAD Studio';
   resAboutCopyright   = 'Copyright © 2020-2026 Imperium Solutions Brasil';
   resAboutDescription = 'NeoUI for FMX';

procedure RegisterSplashScreen;
var
   SplashScreenHandle : HBITMAP;
begin
SplashScreenHandle := LoadBitmap(FindHInstance(@RegisterSplashScreen), ICON_SPLASH);
if SplashScreenHandle = 0 then
   Exit;
try
   SplashScreenServices.AddPluginBitmap(resPackageName + ' ' + GetVersion, SplashScreenHandle, False, resLicence);
finally
   DeleteObject(SplashScreenHandle);
   end;
end;

procedure RegisterAboutBox;
var
   LBitmap   : HBITMAP;
   LServices : IOTAAboutBoxServices;
begin
if AboutBoxIndex >= 0 then
   Exit;
if not Assigned(BorlandIDEServices) then
   Exit;
if not Supports(BorlandIDEServices, IOTAAboutBoxServices, LServices) then
   Exit;
LBitmap := LoadBitmap(FindHInstance(@RegisterAboutBox), ICON_ABOUT);
if LBitmap = 0 then
   Exit;
try
   AboutBoxIndex := LServices.AddPluginInfo(resPackageName, resAboutDescription, LBitmap, False, resLicence);
   AboutBoxServices := LServices;
finally
   DeleteObject(LBitmap);
   end;
end;

Procedure Register;
Begin
//RegisterComponents('NeoUI',[TNeoMainForm]);
RegisterCustomModule(TNeoMainForm, TCustomModule);
RegisterComponentEditor(TNeoMainForm, TNeoMainFormIconEditor);
RegisterPropertyEditor(TypeInfo(TNeoCollectionIcons), TNeoMainForm, 'AppIcons', TNeoMainMenuIconsProperty);
RegisterPropertyEditor(TypeInfo(TNeoCollectionImages), TNeoMainForm, 'AppImages', TNeoMainFormImagesProperty);
RegisterPropertyEditor(TypeInfo(String), TNeoMainFormFrames, 'Splash', TNeoProjectFramesProperty);
RegisterPropertyEditor(TypeInfo(String), TNeoMainFormFrames, 'Login', TNeoProjectFramesProperty);
RegisterPropertyEditor(TypeInfo(String), TNeoMainFormFrames, 'Main', TNeoProjectFramesProperty);
RegisterPropertyEditor(TypeInfo(String), TNeoIDENaviBarButtonItem, 'FrameName', TNeoProjectFramesProperty);
RegisterPropertyEditor(TypeInfo(String), TNeoIDENaviBarButtonItem, 'IconName', TNeoIconNamesProperty);
RegisterPropertyEditor(TypeInfo(String), TNeoTitleBarBackSettings, 'IconName', TNeoIconNamesProperty);
RegisterPropertyEditor(TypeInfo(String), TNeoTitleBarActionSettings, 'IconName', TNeoIconNamesProperty);
RegisterPropertyEditor(TypeInfo(String), TNeoTitleBarItem, 'IconName', TNeoIconNamesProperty);
RegisterSelectionEditor(TNeoIDENaviBarFrame, TNeoNaviBarFrameSelection);
RegisterAboutBox;
End;

initialization
RegisterSplashScreen;

finalization
if (AboutBoxIndex >= 0) and Assigned(AboutBoxServices) then
   AboutBoxServices.RemovePluginInfo(AboutBoxIndex);
end.
