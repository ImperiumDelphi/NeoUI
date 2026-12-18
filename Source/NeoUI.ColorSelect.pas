unit NeoUI.ColorSelect;

interface

uses
   System.Types,
   System.UITypes,
   System.Classes,
   System.SysUtils,
   System.Math,
   System.Skia,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.Theme,
   NeoUI.WidgetBase,
   NeoUI.Edit,
   NeoUI.Buttons,
   NeoUI.ColorUtils,
   NeoUI.ColorSwatchPanel,
   NeoUI.ColorPickerPanel;

type
   TNeoColorSelectBase = class;

   INeoDSLColorSelectBase = interface
      ['{C0E1003E-5A10-4E21-9B01-00000000003E}']
      Function ShowOpacity(Const aValue : Boolean = True) : TNeoColorSelectBase;
      Function IconColor(Const aValue : TAlphaColor) : TNeoColorSelectBase;
      Function IconRole : TNeoRolePicker<TNeoColorSelectBase>;
   End;

   TNeoColorSelectBase = class(TNeoWidget, INeoDSLColorSelectBase)
   private
      FBtnSwatches   : TNeoIconButton;
      FBtnPicker     : TNeoIconButton;
      FSwatchPanel   : TNeoColorSwatchPanel;
      FPickerPanel   : TNeoColorPickerPanel;
      FSelectedColor : TAlphaColor;
      FOnChange      : TProc<TAlphaColor>;
      FShowOpacity     : Boolean;
      FIconColorLocked : Boolean;
      FChromeKey       : Integer;
      FIsDestroying    : Boolean;

      function  PopupOpen : Boolean;
      function  ChromeKey : Integer;
      function  EditVisualState : TNeoEditVisualState;
      function  FieldFocused : Boolean; virtual;
      procedure ApplyStateIcon(aBtn : TNeoIconButton; const aIcon : TNeoIconSpec);
      procedure ApplyEditChrome;
      procedure SyncChrome;
      procedure ClosePopups;
      procedure EnsureSwatchPanel;
      procedure EnsurePickerPanel;
      procedure ToggleSwatches(Sender : TObject);
      procedure TogglePicker(Sender : TObject);
      procedure OnSwatchSelected(const aColor : TAlphaColor);
      procedure OnPickerChanged(const aColor : TAlphaColor);
      function  GetColorHex : String;
   protected
      procedure CreateChrome; virtual; abstract;
      procedure CreateSharedPanels; virtual;
      procedure SetColorInternal(const aColor : TAlphaColor; const aEmitEvents : Boolean;
         const aSyncPicker : Boolean = True); virtual;
      procedure ApplyColorToChrome(const aColor : TAlphaColor); virtual; abstract;
      procedure EmitChangeEvents(const aColor : TAlphaColor); virtual;
      procedure Resize; override;
      function  RequiresBuffer : Boolean; override;
      function  PaintNeumorphismBackground(const aCanvas : ISkCanvas) : Boolean; override;
      procedure PaintForeground(const aCanvas : ISkCanvas); override;
      procedure ApplyThemeColors; override;
      property BtnSwatches : TNeoIconButton read FBtnSwatches;
      property BtnPicker   : TNeoIconButton read FBtnPicker;
      property PickerPanel : TNeoColorPickerPanel read FPickerPanel;
   public
      constructor Create; override;
      destructor  Destroy; override;

      Function Role       : TNeoRoleBuilder<TNeoColorSelectBase>; Overload;
      Function ShowOpacity(Const aValue : Boolean = True) : TNeoColorSelectBase; Virtual;
      Function IconColor  (Const aValue : TAlphaColor) : TNeoColorSelectBase; Virtual;
      Function IconRole                                : TNeoRolePicker<TNeoColorSelectBase>; Virtual;

      property PropColor       : TAlphaColor read FSelectedColor;
   end;

   TNeoColorSelect = class;

   INeoDSLColorSelect = interface
      ['{C0E1003F-5A10-4E21-9B01-00000000003F}']
      function Color(const aValue : TAlphaColor) : TNeoColorSelect;
      function Hex(const aValue : String) : TNeoColorSelect;
      Function ShowOpacity(Const aValue : Boolean = True) : TNeoColorSelect;
      Function IconColor(Const aValue : TAlphaColor) : TNeoColorSelect;
      Function IconRole : TNeoRolePicker<TNeoColorSelect>;
   End;

   TNeoColorSelect = class(TNeoColorSelectBase, INeoDSLColorSelect)
   private
      FEdit         : TNeoEdit;
      FColorPanel   : TNeoWidget;
      FOnChangeHex  : TProc<String>;
      FUpdatingText : Boolean;
      procedure EditChanged(Sender : TObject);
   protected
      function FieldFocused : Boolean; override;
      procedure CreateChrome; override;
      procedure CreateSharedPanels; override;
      procedure ApplyColorToChrome(const aColor : TAlphaColor); override;
      procedure EmitChangeEvents(const aColor : TAlphaColor); override;
      procedure Resize; override;
   public
      constructor Create; override;

      Function Role       : TNeoRoleBuilder<TNeoColorSelect>; Overload;
      function Color(const aValue : TAlphaColor) : TNeoColorSelect;
      function Hex(const aValue : String) : TNeoColorSelect;
      Function ShowOpacity(Const aValue : Boolean = True) : TNeoColorSelect; Reintroduce;
      Function IconColor  (Const aValue : TAlphaColor) : TNeoColorSelect; Reintroduce;
      Function IconRole                                : TNeoRolePicker<TNeoColorSelect>; Reintroduce;
      Function OnChange   (Const aValue : TProc<TAlphaColor>) : TNeoColorSelect;
      function OnChangeHex(const aValue : TProc<String>) : TNeoColorSelect;
      function Done : TNeoColorSelect;
   end;

   TNeoColorBox = class;

   INeoDSLColorBox = interface
      ['{C0E10040-5A10-4E21-9B01-000000000040}']
      function Color(const aValue : TAlphaColor) : TNeoColorBox;
      Function ShowOpacity(Const aValue : Boolean = True) : TNeoColorBox;
      Function IconColor(Const aValue : TAlphaColor) : TNeoColorBox;
      Function IconRole : TNeoRolePicker<TNeoColorBox>;
   End;

   TNeoColorBox = class(TNeoColorSelectBase, INeoDSLColorBox)
   private
      FSwatch : TNeoWidget;
   protected
      procedure CreateChrome; override;
      procedure CreateSharedPanels; override;
      procedure ApplyColorToChrome(const aColor : TAlphaColor); override;
      procedure PaintMidground(const aCanvas : ISkCanvas); override;
      procedure Resize; override;
   public
      constructor Create; override;

      Function Role       : TNeoRoleBuilder<TNeoColorBox>; Overload;
      function Color(const aValue : TAlphaColor) : TNeoColorBox;
      Function ShowOpacity(Const aValue : Boolean = True) : TNeoColorBox; Reintroduce;
      Function IconColor  (Const aValue : TAlphaColor) : TNeoColorBox; Reintroduce;
      Function IconRole                                : TNeoRolePicker<TNeoColorBox>; Reintroduce;
      Function OnChange   (Const aValue : TProc<TAlphaColor>) : TNeoColorBox;
      function Done : TNeoColorBox;
   end;

implementation

uses
   NeoUI.ColorPopup,
   NeoUI.CoreIcon,
   NeoUI.TouchManager,
   NeoUI.Style.Neumorphism;

{ TNeoColorSelectBase }

constructor TNeoColorSelectBase.Create;
begin
inherited Create;
SetRole(TNeoRole.nrPrimary);
FChromeKey := -1;
{ O retângulo nasce elevado. O seletor de cor fica com o fundo do tema e sem sombra. }
Theme.StateNone.Done;
PropWidth        := 272;
PropHeight       := 44;
FSelectedColor   := $FFFFFFFF;
FShowOpacity     := True;
CreateChrome;
CreateSharedPanels;
end;

Function TNeoColorSelectBase.Role : TNeoRoleBuilder<TNeoColorSelectBase>;
Begin
Result := TNeoRoleBuilder<TNeoColorSelectBase>.Create(Self);
End;

destructor TNeoColorSelectBase.Destroy;
begin
FIsDestroying := True;
TNeoColorPopup.NotifyClosed(Self);
if Assigned(FPickerPanel) then
   begin
   FPickerPanel.OnDestroyed(Nil);
   TNeoColorPopup.DetachToAnchor(FPickerPanel, Self);
   FPickerPanel := Nil;
   end;
if Assigned(FSwatchPanel) then
   begin
   FSwatchPanel.OnDestroyed(Nil);
   TNeoColorPopup.DetachToAnchor(FSwatchPanel, Self);
   FSwatchPanel := Nil;
   end;
inherited;
end;

Procedure TNeoColorSelectBase.CreateSharedPanels;
Begin
FBtnPicker := TNeoIconButton.Create;
FBtnPicker
   .IconName('Color')
   .Background.None.Done
   .Theme
      .Use
      .Colors(True)
      .Background(False)
      .Border(False)
      .Shadows(False)
      .Done
   .OnClick(TogglePicker)
   .Align.Right
   .Width(32)
   .Margins(0, 2, 0, 2);

FBtnSwatches := TNeoIconButton.Create;
FBtnSwatches
   .IconName('Palette')
   .Background.None.Done
   .Theme
      .Use
      .Colors(True)
      .Background(False)
      .Border(False)
      .Shadows(False)
      .Done
   .OnClick(ToggleSwatches)
   .Align.Right
   .Width(32)
   .Margins(0, 2, 0, 2);

{ Picker/swatch criados sob demanda no primeiro toggle — evita N painéis pesados no scroll. }
FSwatchPanel := Nil;
FPickerPanel := Nil;
ApplyThemeColors;
End;

procedure TNeoColorSelectBase.EnsureSwatchPanel;
begin
if Assigned(FSwatchPanel) then
   Exit;
FSwatchPanel := TNeoColorSwatchPanel.Create;
FSwatchPanel.OnSelect(OnSwatchSelected);
FSwatchPanel.OnDestroyed(Procedure Begin FSwatchPanel := Nil; End);
FSwatchPanel.Palette(NeoThemeColorPalette);
Child(FSwatchPanel);
end;

procedure TNeoColorSelectBase.EnsurePickerPanel;
begin
if Assigned(FPickerPanel) then
   Exit;
FPickerPanel := TNeoColorPickerPanel.Create;
FPickerPanel.OnDestroyed(Procedure Begin FPickerPanel := Nil; End);
FPickerPanel.ShowOpacity(FShowOpacity).Color(FSelectedColor).OnChange(OnPickerChanged);
Child(FPickerPanel);
end;

function TNeoColorSelectBase.PopupOpen : Boolean;
begin
Result := (Assigned(FSwatchPanel) and FSwatchPanel.IsPopupVisible)
       or (Assigned(FPickerPanel) and FPickerPanel.IsPopupVisible);
end;

function TNeoColorSelectBase.FieldFocused : Boolean;
begin
Result := False;
end;

function TNeoColorSelectBase.EditVisualState : TNeoEditVisualState;
var
   LEdits : TNeoEditsCatalog;
begin
LEdits := NeoTheme.ActiveRole(FRole).Edits;
if not PropEnabled then
   Result := LEdits.Disabled
else if PopupOpen or FieldFocused then
   Result := LEdits.Focused
else
   Result := LEdits.Unfocused;
end;

procedure TNeoColorSelectBase.ApplyStateIcon(aBtn : TNeoIconButton; const aIcon : TNeoIconSpec);
var
   LIcon : TNeoIconDefBuilder<TNeoIconButton>;
begin
if not Assigned(aBtn) then
   Exit;
aBtn.UseThemeBackground(False);
aBtn.UseThemeBorder(False);
aBtn.UseThemeShadows(False);
if FIconColorLocked then
   Exit;
if NeoTheme.Style = TNeoThemeStyle.tsNeumorphism then
   begin
   if (aIcon.Size > 0) and (aIcon.Size <= 1) then
      aBtn.Icon.Size(aIcon.Size).Done;
   Exit;
   end;
if aIcon.Fill <> TAlphaColors.Null then
   aBtn.PropIcon.PropColor := aIcon.Fill;
LIcon := aBtn.Icon;
if aIcon.Stroke <> TAlphaColors.Null then
   LIcon := LIcon.StrokeColor(aIcon.Stroke);
if aIcon.Thickness > 0 then
   LIcon := LIcon.Thickness(aIcon.Thickness);
if (aIcon.Size > 0) and (aIcon.Size <= 1) then
   LIcon := LIcon.Size(aIcon.Size);
LIcon.Done;
end;

procedure TNeoColorSelectBase.ApplyEditChrome;
var
   LState : TNeoEditVisualState;
begin
LState := EditVisualState;
FUseThemeBackground := False;
if (not FLockFill) and (LState.Background.Color <> TAlphaColors.Null) then
   FBgColor := LState.Background.Color;
if not FLockBorderColor then
   FBdColor := LState.Background.BorderColor;
if not FLockBorderWidth then
   begin
   if LState.Background.Thickness > 0 then
      FBdWidth := LState.Background.Thickness
   else if LState.Background.BorderColor <> TAlphaColors.Null then
      FBdWidth := 1
   else
      FBdWidth := 0;
   end;
if FBdWidth > 0 then
   FBdStyle := TBrushKind.Solid
else
   FBdStyle := TBrushKind.None;
if (not FLockRadius) and (NeoTheme.ActiveRole(FRole).Edits.Radius > 0) then
   begin
   FBgRadiusTL := NeoTheme.ActiveRole(FRole).Edits.Radius;
   FBgRadiusTR := FBgRadiusTL;
   FBgRadiusBR := FBgRadiusTL;
   FBgRadiusBL := FBgRadiusTL;
   end;
FBuffer := nil;
MarkDirty;
end;

function TNeoColorSelectBase.ChromeKey : Integer;
begin
if not PropEnabled then
   Result := 1
else if PopupOpen or FieldFocused then
   Result := 2
else
   Result := 0;
end;

procedure TNeoColorSelectBase.SyncChrome;
var
   LKey  : Integer;
   LIcon : TNeoIconSpec;
begin
LKey := ChromeKey;
if LKey = FChromeKey then
   Exit;
FChromeKey := LKey;
LIcon := EditVisualState.Icon;
ApplyStateIcon(FBtnPicker, LIcon);
ApplyStateIcon(FBtnSwatches, LIcon);
if NeoTheme.Style = TNeoThemeStyle.tsNeumorphism then
   begin
   if Assigned(FBtnSwatches) then
      FBtnSwatches.Pressed(Assigned(FSwatchPanel) and FSwatchPanel.IsPopupVisible);
   if Assigned(FBtnPicker) then
      FBtnPicker.Pressed(Assigned(FPickerPanel) and FPickerPanel.IsPopupVisible);
   end;
ApplyEditChrome;
end;

function TNeoColorSelectBase.RequiresBuffer : Boolean;
begin
if NeoTheme.Style = TNeoThemeStyle.tsNeumorphism then
   Exit(False);
Result := inherited RequiresBuffer;
end;

function TNeoColorSelectBase.PaintNeumorphismBackground(const aCanvas : ISkCanvas) : Boolean;
var
   LRect    : TRectF;
   LRad     : Single;
   LStrokeW : Single;
begin
Result := False;
if not FUseTheme then Exit;
if (PropWidth <= 2) or (PropHeight <= 2) then Exit(True);

LRect := RectF(0, 0, PropWidth, PropHeight);
LRad  := Max(Max(FBgRadiusTL, FBgRadiusTR), Max(FBgRadiusBR, FBgRadiusBL));
if LRad <= 0 then
   LRad := 10.0;

if PopupOpen or FieldFocused then
   LStrokeW := 3.0
else
   LStrokeW := 2.4;

TNeoNeu.DrawRaisedOutline(aCanvas, LRect, LRad, LStrokeW, TNeoNeuDepth.ndNormal);
Result := True;
end;

procedure TNeoColorSelectBase.PaintForeground(const aCanvas : ISkCanvas);
begin
inherited;
SyncChrome;
end;

procedure TNeoColorSelectBase.ClosePopups;
begin
if FIsDestroying then
   Exit;
if Assigned(FSwatchPanel) then
   FSwatchPanel.HidePopup;
if Assigned(FPickerPanel) then
   FPickerPanel.HidePopup;
ApplyThemeColors;
end;

procedure TNeoColorSelectBase.ToggleSwatches(Sender : TObject);
begin
TouchManager.SetFocus(Nil);
EnsureSwatchPanel;
if FSwatchPanel.IsPopupVisible then
   FSwatchPanel.HidePopup
else
   begin
   ClosePopups;
   FSwatchPanel.TogglePopup(Self);
   TNeoColorPopup.NotifyOpening(Self, FSwatchPanel,
      procedure
      begin
      ClosePopups;
      end);
   end;
ApplyThemeColors;
end;

procedure TNeoColorSelectBase.TogglePicker(Sender : TObject);
begin
TouchManager.SetFocus(Nil);
EnsurePickerPanel;
if FPickerPanel.IsPopupVisible then
   FPickerPanel.HidePopup
else
   begin
   ClosePopups;
   FPickerPanel.ShowOpacity(FShowOpacity).Color(FSelectedColor);
   FPickerPanel.TogglePopup(Self);
   TNeoColorPopup.NotifyOpening(Self, FPickerPanel,
      procedure
      begin
      ClosePopups;
      end);
   end;
ApplyThemeColors;
end;

procedure TNeoColorSelectBase.OnSwatchSelected(const aColor : TAlphaColor);
begin
SetColorInternal(aColor, True);
end;

procedure TNeoColorSelectBase.OnPickerChanged(const aColor : TAlphaColor);
begin
SetColorInternal(aColor, True, False);
end;

function TNeoColorSelectBase.GetColorHex : String;
begin
Result := ISColorToHex(FSelectedColor);
end;

procedure TNeoColorSelectBase.SetColorInternal(const aColor : TAlphaColor; const aEmitEvents : Boolean;
   const aSyncPicker : Boolean);
begin
FSelectedColor := aColor;
ApplyColorToChrome(aColor);
if aSyncPicker and Assigned(FPickerPanel) and FPickerPanel.PropVisible then
   FPickerPanel.Color(aColor);
if aEmitEvents then
   EmitChangeEvents(aColor);
end;

procedure TNeoColorSelectBase.EmitChangeEvents(const aColor : TAlphaColor);
begin
if Assigned(FOnChange) then
   FOnChange(aColor);
end;

function TNeoColorSelectBase.ShowOpacity(const aValue : Boolean) : TNeoColorSelectBase;
begin
FShowOpacity := aValue;
if Assigned(FPickerPanel) then
   FPickerPanel.ShowOpacity(aValue);
Result := Self;
end;

procedure TNeoColorSelectBase.Resize;
begin
inherited;
if Assigned(FBtnSwatches) then
   begin
   FBtnSwatches.Width(PropHeight - 4);
   FBtnPicker.Width(PropHeight - 4);
   end;
end;

Procedure TNeoColorSelectBase.ApplyThemeColors;
Var
   LIcon : TNeoIconSpec;
Begin
If FIsDestroying Then
   Exit;
Inherited;
If Assigned(FSwatchPanel) Then
   FSwatchPanel.Palette(NeoThemeColorPalette);

LIcon := EditVisualState.Icon;
ApplyStateIcon(FBtnPicker, LIcon);
ApplyStateIcon(FBtnSwatches, LIcon);
if NeoTheme.Style = TNeoThemeStyle.tsNeumorphism then
   begin
   if Assigned(FBtnSwatches) then
      FBtnSwatches.Pressed(Assigned(FSwatchPanel) and FSwatchPanel.IsPopupVisible);
   if Assigned(FBtnPicker) then
      FBtnPicker.Pressed(Assigned(FPickerPanel) and FPickerPanel.IsPopupVisible);
   end;
ApplyEditChrome;
FChromeKey := ChromeKey;
End;

Function TNeoColorSelectBase.IconColor(Const aValue : TAlphaColor) : TNeoColorSelectBase;
Begin
FIconColorLocked := True;
If Assigned(FBtnPicker) Then
   FBtnPicker.Icon.Color(aValue).Done;
If Assigned(FBtnSwatches) Then
   FBtnSwatches.Icon.Color(aValue).Done;
Result := Self;
End;

Function TNeoColorSelectBase.IconRole : TNeoRolePicker<TNeoColorSelectBase>;
Begin
Result := TNeoRolePicker<TNeoColorSelectBase>.Create(
   Procedure(aRole : TNeoRole)
   Begin
   SetRole(aRole);
   ApplyThemeColors;
   End, Self);
End;

{ TNeoColorSelect }

constructor TNeoColorSelect.Create;
begin
FUpdatingText := False;
inherited Create;
end;

procedure TNeoColorSelect.CreateChrome;
begin
FColorPanel := TNeoWidget.Create;
FColorPanel
   .UseTheme(False)
   .Theme.StateNone.Done
   .Background.Color(FSelectedColor).Radius(4).Done
   .Align.Left
   .Margins(6, 6, 4, 6)
   .Width(32);

FEdit := TNeoEdit.Create;
FEdit.Prompt.Inner;
FEdit.Background.Color(TAlphaColors.Null).BorderNone.Done;
FEdit
   .Text(ISColorToHex(FSelectedColor))
   .OnChange(EditChanged)
   .Align.Client
   .Margins(2, 3, 2, 3);

{ Botões são criados em CreateSharedPanels — anexados como irmãos do Edit. }
end;

function TNeoColorSelect.FieldFocused : Boolean;
begin
Result := Assigned(FEdit) and FEdit.PropFocused;
end;

procedure TNeoColorSelect.CreateSharedPanels;
begin
inherited CreateSharedPanels;
Children([FColorPanel, FBtnSwatches, FBtnPicker, FEdit]);
end;

procedure TNeoColorSelect.ApplyColorToChrome(const aColor : TAlphaColor);
var
   LHex : String;
begin
LHex := ISColorToHex(aColor);
FUpdatingText := True;
try
   if Assigned(FEdit) then
      FEdit.PropText := LHex;
   if Assigned(FColorPanel) then
      FColorPanel.Bg(aColor);
finally
   FUpdatingText := False;
   end;
end;

procedure TNeoColorSelect.EmitChangeEvents(const aColor : TAlphaColor);
begin
inherited EmitChangeEvents(aColor);
if Assigned(FOnChangeHex) then
   FOnChangeHex(ISColorToHex(aColor));
end;

procedure TNeoColorSelect.EditChanged(Sender : TObject);
var
   LColor : TAlphaColor;
begin
if FUpdatingText then Exit;
if Assigned(FPickerPanel) and FPickerPanel.IsInteracting then Exit;
if ISTryParseHexColor(FEdit.PropText, LColor) then
   SetColorInternal(LColor, True);
end;

procedure TNeoColorSelect.Resize;
begin
inherited;
if Assigned(FColorPanel) then
   FColorPanel.Width(PropHeight - 8);
end;

function TNeoColorSelect.Color(const aValue : TAlphaColor) : TNeoColorSelect;
begin
SetColorInternal(aValue, False);
Result := Self;
end;

function TNeoColorSelect.Hex(const aValue : String) : TNeoColorSelect;
var
   LColor : TAlphaColor;
begin
if ISTryParseHexColor(aValue, LColor) then
   SetColorInternal(LColor, False);
Result := Self;
end;

function TNeoColorSelect.ShowOpacity(const aValue : Boolean) : TNeoColorSelect;
begin
inherited ShowOpacity(aValue);
Result := Self;
end;

Function TNeoColorSelect.Role : TNeoRoleBuilder<TNeoColorSelect>;
Begin
Result := TNeoRoleBuilder<TNeoColorSelect>.Create(Self);
End;

Function TNeoColorSelect.IconColor(Const aValue : TAlphaColor) : TNeoColorSelect;
Begin
Inherited IconColor(aValue);
Result := Self;
End;

Function TNeoColorSelect.IconRole : TNeoRolePicker<TNeoColorSelect>;
Begin
Result := TNeoRolePicker<TNeoColorSelect>.Create(
   Procedure(aRole : TNeoRole)
   Begin
   SetRole(aRole);
   ApplyThemeColors;
   End, Self);
End;

function TNeoColorSelect.OnChange(const aValue : TProc<TAlphaColor>) : TNeoColorSelect;
begin
FOnChange := aValue;
Result := Self;
end;

function TNeoColorSelect.OnChangeHex(const aValue : TProc<String>) : TNeoColorSelect;
begin
FOnChangeHex := aValue;
Result := Self;
end;

function TNeoColorSelect.Done : TNeoColorSelect;
begin
Result := Self;
end;

{ TNeoColorBox }

constructor TNeoColorBox.Create;
begin
inherited Create;
{ Tracker ligado por default (FShowOpacity = True na base). }
end;

procedure TNeoColorBox.CreateChrome;
begin
FSwatch := TNeoWidget.Create;
FSwatch
   .UseTheme(False)
   .Background.Color(FSelectedColor).Radius(6).Done
   .Align.Client
   .Margins(4, 4, 4, 4);
end;

procedure TNeoColorBox.CreateSharedPanels;
begin
inherited CreateSharedPanels;
Child(FSwatch);
Child(FBtnSwatches);
Child(FBtnPicker);
end;

procedure TNeoColorBox.ApplyColorToChrome(const aColor : TAlphaColor);
begin
if Assigned(FSwatch) then
   FSwatch.Bg(aColor);
end;

procedure TNeoColorBox.PaintMidground(const aCanvas : ISkCanvas);
var
   LRect : TRectF;
begin
inherited;
if (FSwatch = nil) or (TAlphaColorRec(FSelectedColor).A >= 255) then
   Exit;

{ Checkerboard tiled (1 DrawRect) atrás do quadro quando há transparência. }
LRect := RectF(FSwatch.PropX, FSwatch.PropY,
   FSwatch.PropX + FSwatch.PropWidth, FSwatch.PropY + FSwatch.PropHeight);
ISDrawCheckerboard(aCanvas, LRect, 6);
end;

procedure TNeoColorBox.Resize;
begin
inherited;
end;

function TNeoColorBox.Color(const aValue : TAlphaColor) : TNeoColorBox;
begin
SetColorInternal(aValue, False);
Result := Self;
end;

function TNeoColorBox.ShowOpacity(const aValue : Boolean) : TNeoColorBox;
begin
inherited ShowOpacity(aValue);
Result := Self;
end;

Function TNeoColorBox.Role : TNeoRoleBuilder<TNeoColorBox>;
Begin
Result := TNeoRoleBuilder<TNeoColorBox>.Create(Self);
End;

Function TNeoColorBox.IconColor(Const aValue : TAlphaColor) : TNeoColorBox;
Begin
Inherited IconColor(aValue);
Result := Self;
End;

Function TNeoColorBox.IconRole : TNeoRolePicker<TNeoColorBox>;
Begin
Result := TNeoRolePicker<TNeoColorBox>.Create(
   Procedure(aRole : TNeoRole)
   Begin
   SetRole(aRole);
   ApplyThemeColors;
   End, Self);
End;

function TNeoColorBox.OnChange(const aValue : TProc<TAlphaColor>) : TNeoColorBox;
begin
FOnChange := aValue;
Result := Self;
end;

function TNeoColorBox.Done : TNeoColorBox;
begin
Result := Self;
end;

end.
