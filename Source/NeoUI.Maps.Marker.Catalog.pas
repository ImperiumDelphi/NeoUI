unit NeoUI.Maps.Marker.Catalog;

interface

uses
   System.SysUtils,
   System.Generics.Collections,
   NeoUI.Maps.Marker;

type
   TNeoMapMarkerCatalog = class
   public
      class function AllTypes : TArray<TNeoMapMarkerType>;
      class function DisplayName(const aType : TNeoMapMarkerType) : String;
      class function IconName(const aType : TNeoMapMarkerType) : String;
      class function StorageName(const aType : TNeoMapMarkerType) : String;
      class function TypeFromDisplayName(const aName : String) : TNeoMapMarkerType;
      class function TypeFromStorageName(const aName : String) : TNeoMapMarkerType;
      class procedure RegisterIcons;
      class procedure ApplyWidgetStyle(aWidget : TNeoMapMarkerWidget; const aType : TNeoMapMarkerType); overload;
      class procedure ApplyWidgetStyle(aWidget : TNeoMapMarkerWidget; const aStorageName : String); overload;
   end;

implementation

uses
   NeoUI.Messages,
   NeoUI.CoreIcon;

class function TNeoMapMarkerCatalog.DisplayName(const aType : TNeoMapMarkerType) : String;
begin
Result := TNeoUIMessages.PropMapMarkerDisplayName(aType);
end;

class function TNeoMapMarkerCatalog.IconName(const aType : TNeoMapMarkerType) : String;
begin
case aType of
   TNeoMapMarkerType.Simple       : Result := 'Map';
   TNeoMapMarkerType.Accident     : Result := 'MapMarkerAccident';
   TNeoMapMarkerType.Fauna        : Result := 'MapMarkerFauna';
   TNeoMapMarkerType.Maintenance  : Result := 'MapMarkerMaintenance';
   TNeoMapMarkerType.Landslide    : Result := 'MapMarkerLandslide';
   TNeoMapMarkerType.Flood        : Result := 'MapMarkerFlood';
   TNeoMapMarkerType.Pothole      : Result := 'MapMarkerPothole';
   TNeoMapMarkerType.RoadDefect   : Result := 'MapMarkerRoadDefect';
   TNeoMapMarkerType.ObjectOnRoad : Result := 'MapMarkerObjectOnRoad';
   TNeoMapMarkerType.RoadClosed   : Result := 'MapMarkerRoadClosed';
   TNeoMapMarkerType.Home         : Result := 'MapMarkerHome';
   TNeoMapMarkerType.Audio        : Result := 'MapMarkerAudio';
   TNeoMapMarkerType.Photo        : Result := 'MapMarkerPhoto';
   TNeoMapMarkerType.Video        : Result := 'MapMarkerVideo';
   TNeoMapMarkerType.Custom       : Result := 'MapOutline';
else
   Result := 'Map';
end;
end;

class procedure TNeoMapMarkerCatalog.RegisterIcons;
begin
NeoIcons.RegisterIcon('MapMarkerAccident',     ICO_PATH_ACCIDENT,  isFramework);
NeoIcons.RegisterIcon('MapMarkerFauna',        ICO_PATH_FAUNA,     isFramework);
NeoIcons.RegisterIcon('MapMarkerMaintenance',  ICO_PATH_MAINT,     isFramework);
NeoIcons.RegisterIcon('MapMarkerLandslide',    ICO_PATH_LANDSLIDE, isFramework);
NeoIcons.RegisterIcon('MapMarkerFlood',        ICO_PATH_FLOOD,     isFramework);
NeoIcons.RegisterIcon('MapMarkerPothole',      ICO_PATH_POTHOLE,   isFramework);
NeoIcons.RegisterIcon('MapMarkerRoadDefect',   ICO_PATH_DEFECT,    isFramework);
NeoIcons.RegisterIcon('MapMarkerObjectOnRoad', ICO_PATH_OBJECT,    isFramework);
NeoIcons.RegisterIcon('MapMarkerRoadClosed',   ICO_PATH_CLOSED,    isFramework);
NeoIcons.RegisterIcon('MapMarkerHome',         ICO_PATH_HOME,      isFramework);
NeoIcons.RegisterIcon('MapMarkerAudio',        ICO_PATH_AUDIO,     isFramework);
NeoIcons.RegisterIcon('MapMarkerPhoto',        ICO_PATH_PHOTO,     isFramework);
NeoIcons.RegisterIcon('MapMarkerVideo',        ICO_PATH_VIDEO,     isFramework);
end;

class function TNeoMapMarkerCatalog.StorageName(const aType : TNeoMapMarkerType) : String;
begin
case aType of
   TNeoMapMarkerType.Simple        : Result := 'simples';
   TNeoMapMarkerType.Accident      : Result := 'acidente';
   TNeoMapMarkerType.Fauna         : Result := 'fauna';
   TNeoMapMarkerType.Maintenance   : Result := 'manutencao';
   TNeoMapMarkerType.Landslide     : Result := 'deslizamento';
   TNeoMapMarkerType.Flood         : Result := 'inundacao';
   TNeoMapMarkerType.Pothole       : Result := 'buraco';
   TNeoMapMarkerType.RoadDefect    : Result := 'defeito';
   TNeoMapMarkerType.ObjectOnRoad  : Result := 'objeto';
   TNeoMapMarkerType.RoadClosed    : Result := 'interditada';
   TNeoMapMarkerType.Home          : Result := 'residencia';
   TNeoMapMarkerType.Audio         : Result := 'audio';
   TNeoMapMarkerType.Photo         : Result := 'foto';
   TNeoMapMarkerType.Video         : Result := 'video';
   TNeoMapMarkerType.Custom        : Result := 'custom';
else
   Result := 'simples';
end;
end;

class function TNeoMapMarkerCatalog.AllTypes : TArray<TNeoMapMarkerType>;
var
   LType : TNeoMapMarkerType;
   LList : TList<TNeoMapMarkerType>;
begin
LList := TList<TNeoMapMarkerType>.Create;
try
   for LType := Low(TNeoMapMarkerType) to High(TNeoMapMarkerType) do
      LList.Add(LType);
   Result := LList.ToArray;
finally
   LList.Free;
   end;
end;

class function TNeoMapMarkerCatalog.TypeFromDisplayName(const aName : String) : TNeoMapMarkerType;
var
   LType : TNeoMapMarkerType;
   LNorm : String;
begin
LNorm := aName.Trim.ToLower;
for LType in AllTypes do
   if DisplayName(LType).ToLower = LNorm then
      Exit(LType);
Result := TNeoMapMarkerType.Simple;
end;

class function TNeoMapMarkerCatalog.TypeFromStorageName(const aName : String) : TNeoMapMarkerType;
var
   LType : TNeoMapMarkerType;
   LNorm : String;
begin
LNorm := aName.Trim.ToLower;
for LType in AllTypes do
   if StorageName(LType) = LNorm then
      Exit(LType);
Result := TNeoMapMarkerType.Simple;
end;

class procedure TNeoMapMarkerCatalog.ApplyWidgetStyle(aWidget : TNeoMapMarkerWidget; const aType : TNeoMapMarkerType);
begin
case aType of
   TNeoMapMarkerType.Accident     : aWidget.MarkerAccident;
   TNeoMapMarkerType.Fauna        : aWidget.MarkerFauna;
   TNeoMapMarkerType.Maintenance  : aWidget.MarkerMaintenance;
   TNeoMapMarkerType.Landslide    : aWidget.MarkerLandslide;
   TNeoMapMarkerType.Flood        : aWidget.MarkerFlood;
   TNeoMapMarkerType.Pothole      : aWidget.MarkerPothole;
   TNeoMapMarkerType.RoadDefect   : aWidget.MarkerRoadDefect;
   TNeoMapMarkerType.ObjectOnRoad : aWidget.MarkerObjectOnRoad;
   TNeoMapMarkerType.RoadClosed   : aWidget.MarkerRoadClosed;
   TNeoMapMarkerType.Home         : aWidget.MarkerHome;
   TNeoMapMarkerType.Audio        : aWidget.MarkerAudio;
   TNeoMapMarkerType.Photo        : aWidget.MarkerPhoto;
   TNeoMapMarkerType.Video        : aWidget.MarkerVideo;
   TNeoMapMarkerType.Custom       : aWidget.MarkerCustom;
else
   aWidget.MarkerSimple;
end;
end;

class procedure TNeoMapMarkerCatalog.ApplyWidgetStyle(aWidget : TNeoMapMarkerWidget; const aStorageName : String);
begin
ApplyWidgetStyle(aWidget, TypeFromStorageName(aStorageName));
end;

initialization
TNeoMapMarkerCatalog.RegisterIcons;

end.
