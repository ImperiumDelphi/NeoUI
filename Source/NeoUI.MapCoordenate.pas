{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.MapCoordenate;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Math,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.Text;

Type
   TNeoMapCoordenateFormat = (mcfDD, mcfDMS, mcfDDM);

   TNeoMapCoordenate = Class;

   INeoDSLMapCoordenate = interface
      ['{C0E10027-5A10-4E21-9B01-000000000027}']
      Function Latitude(Const aValue : Double) : TNeoMapCoordenate;
      Function Longitude(Const aValue : Double) : TNeoMapCoordenate;
      Function Coordinate(Const aValue : TNeoMapCoordinate) : TNeoMapCoordenate;
      Function DecimalDegrees : TNeoMapCoordenate;
      Function DegreesMinutesSeconds : TNeoMapCoordenate;
      Function DegreesDecimalMinutes : TNeoMapCoordenate;
   End;

   [ComponentPlatformsAttribute(pidAllPlatforms)]
   TNeoMapCoordenate = Class(TNeoText, INeoDSLMapCoordenate)
   Private
      FLatitude  : Double;
      FLongitude : Double;
      FFormat    : TNeoMapCoordenateFormat;
      Procedure UpdateText;
      Function GetFormattedText : String;
      Function FormatDD : String;
      Function FormatDMS : String;
      Function FormatDDM : String;
   Public
      Constructor Create; Override;
      // Fluent API
      Function Latitude  (Const aValue : Double) : TNeoMapCoordenate;
      Function Longitude (Const aValue : Double) : TNeoMapCoordenate;
      Function Coordinate(Const aValue : TNeoMapCoordinate) : TNeoMapCoordenate;
      Function DecimalDegrees : TNeoMapCoordenate;
      Function DegreesMinutesSeconds : TNeoMapCoordenate;
      Function DegreesDecimalMinutes : TNeoMapCoordenate;
   End;

Implementation

Uses
   NeoUI.I18n;

{ TNeoMapCoordenate }

Constructor TNeoMapCoordenate.Create;
Begin
Inherited Create;
FLatitude  := 0;
FLongitude := 0;
FFormat    := mcfDD;
AutoWidth(True);
UpdateText;
End;

Procedure TNeoMapCoordenate.UpdateText;
Begin
Caption(GetFormattedText);
End;

Function TNeoMapCoordenate.GetFormattedText : String;
Begin
Case FFormat Of
   mcfDD:  Result := FormatDD;
   mcfDMS: Result := FormatDMS;
   mcfDDM: Result := FormatDDM;
Else
      Result := '';
   End;
End;

Function TNeoMapCoordenate.FormatDD : String;
Var
   LSettings : TFormatSettings;
Begin
LSettings := NeoLang.FormatSettings;
LSettings.DecimalSeparator := '.';
Result := Format('%.5f,%.5f', [FLatitude, FLongitude], LSettings);
End;

Function TNeoMapCoordenate.FormatDMS : String;
Var
   LSettings  : TFormatSettings;
   LVal       : Double;
   LDirLat    : Char;
   LDirLng    : Char;
   LDegLat    : Integer;
   LMinLat    : Integer;
   LSecLat    : Double;
   LDegLng    : Integer;
   LMinLng    : Integer;
   LSecLng    : Double;
   LRemaining : Double;
   LSecLatStr : String;
   LSecLngStr : String;
   LStrLat    : String;
   LStrLng    : String;
Begin
LSettings := NeoLang.FormatSettings;
LSettings.DecimalSeparator := '.';

// Latitude
If FLatitude < 0 Then
   Begin
   LVal    := Abs(FLatitude);
   LDirLat := 'S';
   End
Else
   Begin
   LVal    := FLatitude;
   LDirLat := 'N';
   End;

LDegLat    := Trunc(LVal);
LRemaining := (LVal - LDegLat) * 60;
LMinLat    := Trunc(LRemaining);
LSecLat    := (LRemaining - LMinLat) * 60;
LSecLat    := Round(LSecLat * 10.0) / 10.0;
If LSecLat >= 60.0 Then
   Begin
   LSecLat := 0.0;
   LMinLat := LMinLat + 1;
   If LMinLat >= 60 Then
      Begin
      LMinLat := 0;
      LDegLat := LDegLat + 1;
      End;
   End;
LSecLatStr := Format('%.1f', [LSecLat], LSettings);
If LSecLat < 10.0 Then
   LSecLatStr := '0' + LSecLatStr;
LStrLat := Format('%d' + #176 + '%.2d''%s"%s', [LDegLat, LMinLat, LSecLatStr, LDirLat], LSettings);

// Longitude
If FLongitude < 0 Then
   Begin
   LVal    := Abs(FLongitude);
   LDirLng := 'W';
   End
Else
   Begin
   LVal    := FLongitude;
   LDirLng := 'E';
   End;

LDegLng    := Trunc(LVal);
LRemaining := (LVal - LDegLng) * 60;
LMinLng    := Trunc(LRemaining);
LSecLng    := (LRemaining - LMinLng) * 60;
LSecLng    := Round(LSecLng * 10.0) / 10.0;
If LSecLng >= 60.0 Then
   Begin
   LSecLng := 0.0;
   LMinLng := LMinLng + 1;
   If LMinLng >= 60 Then
      Begin
      LMinLng := 0;
      LDegLng := LDegLng + 1;
      End;
   End;
LSecLngStr := Format('%.1f', [LSecLng], LSettings);
If LSecLng < 10.0 Then
   LSecLngStr := '0' + LSecLngStr;
LStrLng := Format('%d' + #176 + '%.2d''%s"%s', [LDegLng, LMinLng, LSecLngStr, LDirLng], LSettings);

Result := LStrLat + '  ' + LStrLng;
End;

Function TNeoMapCoordenate.FormatDDM : String;
Var
   LSettings  : TFormatSettings;
   LVal       : Double;
   LDirLat    : Char;
   LDirLng    : Char;
   LDegLat    : Integer;
   LMinDecLat : Double;
   LDegLng    : Integer;
   LMinDecLng : Double;
   LMinLatStr : String;
   LMinLngStr : String;
   LStrLat    : String;
   LStrLng    : String;
Begin
LSettings := NeoLang.FormatSettings;
LSettings.DecimalSeparator := '.';

// Latitude
If FLatitude < 0 Then
   Begin
   LVal    := Abs(FLatitude);
   LDirLat := 'S';
   End
Else
   Begin
   LVal    := FLatitude;
   LDirLat := 'N';
   End;

LDegLat    := Trunc(LVal);
LMinDecLat := (LVal - LDegLat) * 60.0;
LMinDecLat := Round(LMinDecLat * 1000.0) / 1000.0;
If LMinDecLat >= 60.0 Then
   Begin
   LMinDecLat := 0.0;
   LDegLat    := LDegLat + 1;
   End;
LMinLatStr := Format('%.3f', [LMinDecLat], LSettings);
If LMinDecLat < 10.0 Then
   LMinLatStr := '0' + LMinLatStr;
LStrLat := Format('%d' + #176 + '%s''%s', [LDegLat, LMinLatStr, LDirLat], LSettings);

// Longitude
If FLongitude < 0 Then
   Begin
   LVal    := Abs(FLongitude);
   LDirLng := 'W';
   End
Else
   Begin
   LVal    := FLongitude;
   LDirLng := 'E';
   End;

LDegLng    := Trunc(LVal);
LMinDecLng := (LVal - LDegLng) * 60.0;
LMinDecLng := Round(LMinDecLng * 1000.0) / 1000.0;
If LMinDecLng >= 60.0 Then
   Begin
   LMinDecLng := 0.0;
   LDegLng    := LDegLng + 1;
   End;
LMinLngStr := Format('%.3f', [LMinDecLng], LSettings);
If LMinDecLng < 10.0 Then
   LMinLngStr := '0' + LMinLngStr;
LStrLng := Format('%d' + #176 + '%s''%s', [LDegLng, LMinLngStr, LDirLng], LSettings);

Result := LStrLat + '  ' + LStrLng;
End;

Function TNeoMapCoordenate.Latitude(Const aValue : Double) : TNeoMapCoordenate;
Begin
FLatitude := aValue;
UpdateText;
Result := Self;
End;

Function TNeoMapCoordenate.Longitude(Const aValue : Double) : TNeoMapCoordenate;
Begin
FLongitude := aValue;
UpdateText;
Result := Self;
End;

Function TNeoMapCoordenate.Coordinate(Const aValue : TNeoMapCoordinate) : TNeoMapCoordenate;
Begin
FLatitude  := aValue.Latitude;
FLongitude := aValue.Longitude;
UpdateText;
Result := Self;
End;

Function TNeoMapCoordenate.DecimalDegrees : TNeoMapCoordenate;
Begin
FFormat := mcfDD;
UpdateText;
Result := Self;
End;

Function TNeoMapCoordenate.DegreesMinutesSeconds : TNeoMapCoordenate;
Begin
FFormat := mcfDMS;
UpdateText;
Result := Self;
End;

Function TNeoMapCoordenate.DegreesDecimalMinutes : TNeoMapCoordenate;
Begin
FFormat := mcfDDM;
UpdateText;
Result := Self;
End;

End.
