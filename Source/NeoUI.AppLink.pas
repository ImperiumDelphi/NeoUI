{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.AppLink;

{ Abre uma URL no app que o sistema escolher. http, https e esquemas como
  tel:, mailto: e geo:. A rota do Google Maps é só a URL de destino. }

interface

type
   TNeoAppLink = class
   public
      class function Open(const aUrl: String): Boolean;
      class function MapsRoute(const aLatitude, aLongitude: Double): Boolean;
   end;

implementation

uses
   System.SysUtils
{$IFDEF ANDROID}
   , Androidapi.JNI.GraphicsContentViewText
   , Androidapi.JNI.Net
   , Androidapi.Helpers
   , Androidapi.JNIBridge
{$ENDIF}
{$IFDEF IOS}
   , iOSapi.Foundation
   , iOSapi.UIKit
   , Macapi.Helpers
{$ENDIF}
{$IFDEF MSWINDOWS}
   , Winapi.Windows
   , Winapi.ShellAPI
{$ENDIF}
   ;

class function TNeoAppLink.Open(const aUrl: String): Boolean;
{$IFDEF ANDROID}
begin
Result := False;
if Trim(aUrl) = '' then
   Exit;
if TAndroidHelper.Activity = nil then
   Exit;
try
   TAndroidHelper.Activity.startActivity(
      TJIntent.JavaClass.init(
         TJIntent.JavaClass.ACTION_VIEW,
         TJnet_Uri.JavaClass.parse(StringToJString(aUrl))));
   Result := True;
except
   Result := False;
end;
end;
{$ELSE}
{$IFDEF IOS}
var
   LUrl: NSURL;
begin
Result := False;
if Trim(aUrl) = '' then
   Exit;
LUrl := TNSUrl.Wrap(TNSUrl.OCClass.URLWithString(StrToNSStr(aUrl)));
if LUrl = nil then
   Exit;
Result := TUIApplication.Wrap(TUIApplication.OCClass.sharedApplication).openURL(LUrl);
end;
{$ELSE}
{$IFDEF MSWINDOWS}
begin
Result := False;
if Trim(aUrl) = '' then
   Exit;
Result := ShellExecute(0, 'open', PChar(aUrl), nil, nil, SW_SHOWNORMAL) > 32;
end;
{$ELSE}
begin
Result := False;
end;
{$ENDIF}
{$ENDIF}
{$ENDIF}

class function TNeoAppLink.MapsRoute(const aLatitude, aLongitude: Double): Boolean;
var
   LFmt: TFormatSettings;
   LUrl: String;
begin
LFmt := TFormatSettings.Invariant;
LUrl := 'https://www.google.com/maps/dir/?api=1&destination='
   + FormatFloat('0.000000', aLatitude, LFmt) + ','
   + FormatFloat('0.000000', aLongitude, LFmt);
Result := Open(LUrl);
end;

end.
