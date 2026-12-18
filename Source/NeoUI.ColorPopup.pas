unit NeoUI.ColorPopup;

interface

uses
   System.Types,
   System.SysUtils,
   System.Classes,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.CoreControl;

type
   TNeoColorPopup = class
   private
      class var FActiveAnchor : TNeoCoreControl;
      class var FActivePanel  : TNeoCoreControl;
      class var FCloseProc    : TProc;
      class function IsSelfOrChild(aControl, aRoot : TNeoCoreControl) : Boolean; static;
   public
      class procedure AttachToFormContainer(aPanel : TNeoCoreControl);
      class procedure DetachToAnchor(aPanel, aAnchor : TNeoCoreControl);
      class procedure PositionRelativeToAnchor(aPanel, aAnchor : TNeoCoreControl);
      class procedure NotifyOpening(aAnchor, aPanel : TNeoCoreControl; aClose : TProc);
      class procedure NotifyClosed(aAnchor : TNeoCoreControl);
      class procedure CloseActive;
      class procedure DismissIfOutside(aHit : TNeoCoreControl);
   end;

implementation

uses
   System.Math,
   NeoUI.Form;

const
   POPUP_GAP = 6;

class procedure TNeoColorPopup.AttachToFormContainer(aPanel : TNeoCoreControl);
var
   LFormObj   : TObject;
   LForm      : TNeoCustomForm;
   LContainer : TNeoCoreControl;
begin
if aPanel = nil then Exit;
if TNeoCoreControl.AppScene = nil then Exit;

LFormObj := TNeoCoreControl.AppScene.GetObject;
if not (LFormObj is TNeoCustomForm) then Exit;
LForm := TNeoCustomForm(LFormObj);

if (aPanel.Parent is TNeoCoreControl) then
   TNeoCoreControl(aPanel.Parent).RemoveChild(aPanel);

LContainer := LForm.FindByName('FormContainer');
if LContainer = nil then
   LForm.AddChild(aPanel)
else
   LContainer.AddChild(aPanel);
end;

class procedure TNeoColorPopup.DetachToAnchor(aPanel, aAnchor : TNeoCoreControl);
begin
if (aPanel = nil) or (aAnchor = nil) then Exit;
if aPanel.Parent is TNeoCoreControl then
   TNeoCoreControl(aPanel.Parent).RemoveChild(aPanel);
aAnchor.Child(aPanel);
aPanel.Visible(False);
end;

class procedure TNeoColorPopup.PositionRelativeToAnchor(aPanel, aAnchor : TNeoCoreControl);
var
   LParent      : TNeoCoreControl;
   LSelfAbs     : TRectF;
   LParentAbs   : TRectF;
   LSelfInParent: TRectF;
   LX           : Single;
   LY           : Single;
   LBelowY      : Single;
   LAboveY      : Single;
   LPanelW      : Single;
   LPanelH      : Single;
   LBoundsW     : Single;
   LBoundsH     : Single;
begin
if (aPanel = nil) or (aAnchor = nil) then Exit;
if not (aPanel.Parent is TNeoCoreControl) then Exit;

LParent  := TNeoCoreControl(aPanel.Parent);
LPanelW  := aPanel.PropWidth;
LPanelH  := aPanel.PropHeight;
LBoundsW := LParent.PropWidth;
LBoundsH := LParent.PropHeight;

if LParent = aAnchor then
   LSelfInParent := RectF(aAnchor.PropX, aAnchor.PropY,
      aAnchor.PropX + aAnchor.PropWidth, aAnchor.PropY + aAnchor.PropHeight)
else
   begin
   LSelfAbs      := aAnchor.GetAbsoluteRect;
   LParentAbs    := LParent.GetAbsoluteRect;
   LSelfInParent := RectF(
      LSelfAbs.Left   - LParentAbs.Left,
      LSelfAbs.Top    - LParentAbs.Top,
      LSelfAbs.Right  - LParentAbs.Left,
      LSelfAbs.Bottom - LParentAbs.Top);
   end;

LX      := LSelfInParent.Left;
LBelowY := LSelfInParent.Bottom + POPUP_GAP;
LAboveY := LSelfInParent.Top - LPanelH - POPUP_GAP;

if (LBelowY + LPanelH <= LBoundsH) then
   LY := LBelowY
else if (LAboveY >= 0) then
   LY := LAboveY
else if (LBoundsH - LSelfInParent.Bottom) >= LSelfInParent.Top then
   LY := Min(LBelowY, LBoundsH - LPanelH)
else
   LY := Max(LAboveY, 0);

if LX + LPanelW > LBoundsW then
   LX := LBoundsW - LPanelW;
if LX < 0 then
   LX := 0;
if LY + LPanelH > LBoundsH then
   LY := LBoundsH - LPanelH;
if LY < 0 then
   LY := 0;

aPanel.Align.None;
aPanel.Pos(LX, LY);
end;

class function TNeoColorPopup.IsSelfOrChild(aControl, aRoot : TNeoCoreControl) : Boolean;
var
   LObj : TObject;
begin
Result := False;
if (aControl = nil) or (aRoot = nil) then
   Exit;
LObj := aControl;
while LObj is TNeoCoreControl do
   begin
   if LObj = aRoot then
      Exit(True);
   LObj := TNeoCoreControl(LObj).PropParent;
   end;
end;

class procedure TNeoColorPopup.NotifyOpening(aAnchor, aPanel : TNeoCoreControl; aClose : TProc);
var
   LPrev : TProc;
begin
if (FActiveAnchor <> nil) and (FActiveAnchor <> aAnchor) and Assigned(FCloseProc) then
   begin
   LPrev := FCloseProc;
   FCloseProc    := nil;
   FActiveAnchor := nil;
   FActivePanel  := nil;
   LPrev();
   end;
FActiveAnchor := aAnchor;
FActivePanel  := aPanel;
FCloseProc    := aClose;
end;

class procedure TNeoColorPopup.NotifyClosed(aAnchor : TNeoCoreControl);
begin
if FActiveAnchor <> aAnchor then
   Exit;
FActiveAnchor := nil;
FActivePanel  := nil;
FCloseProc    := nil;
end;

class procedure TNeoColorPopup.CloseActive;
var
   LPrev : TProc;
begin
if not Assigned(FCloseProc) then
   Exit;
LPrev := FCloseProc;
FCloseProc    := nil;
FActiveAnchor := nil;
FActivePanel  := nil;
LPrev();
end;

class procedure TNeoColorPopup.DismissIfOutside(aHit : TNeoCoreControl);
begin
if FActiveAnchor = nil then
   Exit;
if IsSelfOrChild(aHit, FActiveAnchor) or IsSelfOrChild(aHit, FActivePanel) then
   Exit;
CloseActive;
end;

end.
