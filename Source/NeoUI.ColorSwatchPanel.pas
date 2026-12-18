unit NeoUI.ColorSwatchPanel;

interface

uses
   System.Types,
   System.UITypes,
   System.Classes,
   System.SysUtils,
   System.Math,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Buttons,
   NeoUI.Layouts,
   NeoUI.ColorUtils;

type
   TNeoColorSwatchPanel = class;

   INeoDSLColorSwatchPanel = interface
      ['{C0E10042-5A10-4E21-9B01-000000000042}']
      function Columns(const aValue : Integer) : TNeoColorSwatchPanel;
      function Palette(const aColors : TArray<TAlphaColor>) : TNeoColorSwatchPanel;
   End;

   TNeoColorSwatchPanel = class(TNeoWidget, INeoDSLColorSwatchPanel)
   private
      FGrid         : TNeoUniformGridLayout;
      FAnchor       : TNeoCoreControl;
      FOnSelect     : TNeoColorChangeEvent;
      FOnDestroyed  : TProc;
      FIsDestroying : Boolean;
      FColumns      : Integer;

      procedure BuildGrid;
      procedure OnSwatchClick(Sender : TObject);
   protected
      procedure ApplyThemeColors; override;
   public
      constructor Create; override;
      destructor  Destroy; override;
      Function    Role : TNeoRoleBuilder<TNeoColorSwatchPanel>; Overload;

      function Columns(const aValue : Integer) : TNeoColorSwatchPanel;
      function Palette(const aColors : TArray<TAlphaColor>) : TNeoColorSwatchPanel;
      function OnSelect(const aValue : TNeoColorChangeEvent) : TNeoColorSwatchPanel;
      function OnDestroyed(const aValue : TProc) : TNeoColorSwatchPanel;
      function Done : TNeoColorSwatchPanel;

      procedure HidePopup;
      procedure TogglePopup(aAnchor : TNeoCoreControl);
      function  IsPopupVisible : Boolean;

   end;

implementation

uses
   NeoUI.ColorPopup;

const
   PANEL_SIZE = 200;
   GRID_COLS  = 4;

constructor TNeoColorSwatchPanel.Create;
begin
inherited Create;
SetRole(TNeoRole.nrPrimary);
PropWidth  := PANEL_SIZE;
PropHeight := PANEL_SIZE;
FColumns   := GRID_COLS;
UseTheme(False);
Background.Color(TAlphaColors.White).Radius(8).BorderColor($FF374151).Thickness(2).Done;
Align.None;
Visible(False);
BuildGrid;
end;

destructor TNeoColorSwatchPanel.Destroy;
var
   LOnDest : TProc;
begin
FIsDestroying := True;
FAnchor      := Nil;
FGrid        := Nil;
LOnDest      := FOnDestroyed;
FOnDestroyed := Nil;
if Assigned(LOnDest) then
   LOnDest();
inherited Destroy;
end;

Function TNeoColorSwatchPanel.Role : TNeoRoleBuilder<TNeoColorSwatchPanel>;
Begin
Result := TNeoRoleBuilder<TNeoColorSwatchPanel>.Create(Self);
End;

function TNeoColorSwatchPanel.Columns(const aValue : Integer) : TNeoColorSwatchPanel;
begin
FColumns := Max(1, aValue);
BuildGrid;
Result := Self;
end;

function TNeoColorSwatchPanel.Palette(const aColors : TArray<TAlphaColor>) : TNeoColorSwatchPanel;
var
   I    : Integer;
   LBtn : TNeoIconButton;
begin
if Assigned(FGrid) then
   begin
   FGrid.Free;
   FGrid := Nil;
   end;

FGrid := TNeoUniformGridLayout.Create;
FGrid
   .Columns(FColumns)
   .Spacing(8)
   .Align.Contents
   .Margins(8, 8, 8, 8);
Child(FGrid);

for I := 0 to High(aColors) do
   begin
   LBtn := TNeoIconButton.Create;
   LBtn
      .IconName('')
      .Background.Color(aColors[I]).Radius(4).BorderColor($FF111827).Thickness(1).Done
      .OnClick(OnSwatchClick)
      .UseTheme(False)
      .Align.None
      .Width(32)
      .Height(32)
      .Tag(NativeInt(aColors[I]));
   FGrid.Child(LBtn);
   end;
FGrid.ForceAlign;
Result := Self;
end;

procedure TNeoColorSwatchPanel.BuildGrid;
begin
Palette(NeoThemeColorPalette);
end;

procedure TNeoColorSwatchPanel.OnSwatchClick(Sender : TObject);
var
   LCtrl : TNeoCoreControl;
begin
if not (Sender is TNeoCoreControl) then Exit;
LCtrl := TNeoCoreControl(Sender);
if Assigned(FOnSelect) then
   FOnSelect(TAlphaColor(Cardinal(LCtrl.Tag)));
HidePopup;
end;

procedure TNeoColorSwatchPanel.ApplyThemeColors;
begin
if FIsDestroying then
   Exit;
inherited;
BuildGrid;
end;

function TNeoColorSwatchPanel.OnSelect(const aValue : TNeoColorChangeEvent) : TNeoColorSwatchPanel;
begin
FOnSelect := aValue;
Result := Self;
end;

function TNeoColorSwatchPanel.OnDestroyed(const aValue : TProc) : TNeoColorSwatchPanel;
begin
FOnDestroyed := aValue;
Result := Self;
end;

function TNeoColorSwatchPanel.Done : TNeoColorSwatchPanel;
begin
Result := Self;
end;

procedure TNeoColorSwatchPanel.HidePopup;
begin
Visible(False);
if Assigned(FAnchor) then
   begin
   TNeoColorPopup.NotifyClosed(FAnchor);
   TNeoColorPopup.DetachToAnchor(Self, FAnchor);
   end;
FAnchor := Nil;
end;

procedure TNeoColorSwatchPanel.TogglePopup(aAnchor : TNeoCoreControl);
begin
FAnchor := aAnchor;
if PropVisible then
   HidePopup
else
   begin
   TNeoColorPopup.AttachToFormContainer(Self);
   TNeoColorPopup.PositionRelativeToAnchor(Self, aAnchor);
   Visible(True);
   ForceAlign;
   BringToFront;
   InvalidateControl;
   end;
end;

function TNeoColorSwatchPanel.IsPopupVisible : Boolean;
begin
Result := PropVisible;
end;

end.
