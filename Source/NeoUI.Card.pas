unit NeoUI.Card;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Skia,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.CoreShape,
   NeoUI.CoreControl,
   NeoUI.WidgetBase,
   NeoUI.Theme;

type
   INeoCardHost = interface
      ['{A8F9E25C-5AE1-4D3F-B7C4-487D413A476C}']
      procedure NotifyCardClick(aCard: TObject);
      procedure NotifyCardLayout(aCard: TObject);
   end;

   TNeoCard = class(TNeoClickableWidget)
   private
      FColumns         : Integer;
      FLines           : Integer;
      FSelected        : Boolean;
      FSelectPaint     : ISkPaint;
      FCardType        : TNeoDataCardType;
      FSelectColor     : TAlphaColor;
      FSelectable      : Boolean;
      FSearchText      : String;
      FItemIndex       : Integer;
      FItemContext     : TNeoDataItemRecord;
      FOnSelected      : TProc<TNeoCard, Boolean>;
      FOnScreenEnter   : TProc<TNeoCard>;
      FOnScreenExit    : TProc<TNeoCard>;
      FLastSyncRect    : TRectF;
      FLastItemIndex   : Integer;
      FLastSelected    : Boolean;
      FIsOnScreen      : Boolean;
      FNeedsListUpdate : Boolean;
      procedure SetSelected(const aValue: Boolean);
      procedure RelayToParent(const aType: TNeoTouchType; const aX, aY: Single);
   protected
      FDownPos         : TPointF;
      FDidScroll       : Boolean;
      { Tree com scroll interno: não repassa gesto à DataCardList. }
      function  CanRelayToParent : Boolean; virtual;
      procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); override;
      procedure MouseMove(Const aShift  : TShiftState;  Const aX, aY : Single); override;
      procedure MouseUp  (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); override;
      procedure DoClick(const aX, aY: Single); override;
      procedure PaintForeground(const aCanvas : ISkCanvas); override;
      procedure Resize; override;
   public
      constructor Create; override;

      function Columns(const aValue: Integer): TNeoCard;
      function Lines(const aValue: Integer): TNeoCard;
      function CardType : TNeoDataCardTypePicker<TNeoCard>;
      function Selected(const aValue: Boolean): TNeoCard;
      function Height(const aValue: Single): TNeoCard; reintroduce;
      function Margins(const aValue: Single): TNeoCard; reintroduce; overload;
      function Margins(const aLeft, aTop, aRight, aBottom: Single): TNeoCard; reintroduce; overload;
      function SelectColor(const aValue: TAlphaColor): TNeoCard;
      function Selectable(const aValue: Boolean = True): TNeoCard;
      function SearchText(const aValue: String): TNeoCard;
      function OnSelected(const aProc: TProc<TNeoCard, Boolean>): TNeoCard;
      function OnScreenEnter(const aProc: TProc<TNeoCard>): TNeoCard;
      function OnScreenExit(const aProc: TProc<TNeoCard>): TNeoCard;

      procedure SetItemContext(const aItem: TNeoDataItemRecord);
      procedure MarkListDirty;
      procedure FireScreenEnter;
      procedure FireScreenExit;

      function Background : TNeoBackgroundBuilder<TNeoCard>; reintroduce;
      function Shadow     : TNeoShadowBuilder<TNeoCard>; reintroduce;
      function Transform  : TNeoTransformBuilder<TNeoCard>; reintroduce;
      function Bg(aColor  : TAlphaColor) : TNeoCard; reintroduce;
      function Theme      : TNeoThemeDefBuilder<TNeoCard>; reintroduce; overload;
      function Theme(const aName : String) : TNeoCard; overload;
      function Role       : TNeoRoleBuilder<TNeoCard>; overload;

      property PropLastSyncRect    : TRectF              read FLastSyncRect    write FLastSyncRect;
      property PropLastItemIndex   : Integer             read FLastItemIndex   write FLastItemIndex;
      property PropLastSelected    : Boolean             read FLastSelected    write FLastSelected;
      property PropNeedsListUpdate : Boolean             read FNeedsListUpdate write FNeedsListUpdate;
      property PropItemContext     : TNeoDataItemRecord  read FItemContext;
      property PropSelected    : Boolean           read FSelected    write SetSelected;
      property PropColumns     : Integer           read FColumns     write FColumns;
      property PropLines       : Integer           read FLines       write FLines;
      property PropCardType    : TNeoDataCardType  read FCardType    write FCardType;
      property PropSelectable  : Boolean           read FSelectable default True;
      property PropSearchText  : String            read FSearchText;
      property PropItemIndex   : Integer           read FItemIndex   write FItemIndex;
   end;

implementation

uses
   System.Math;

constructor TNeoCard.Create;
begin
   inherited;
   FColumns       := 1;
   FLines         := 1;
   FCardType      := TNeoDataCardType.ctData;
   FSelectColor   := TAlphaColors.Null;
   FSelectable    := True;
   FSelectPaint   := TSkPaint.Create;
   FSelectPaint.AntiAlias := True;
   FSelectPaint.Style := TSkPaintStyle.Stroke;
   FItemIndex     := -1;
   FLastItemIndex := -1;
   FLastSelected  := False;
   FLastSyncRect  := TRectF.Empty;
   FNeedsListUpdate := True;
   FItemContext   := TNeoDataItemRecord.NilItem;
   PropHeight     := 100;
   TouchMode.Scroll;
end;

function TNeoCard.Columns(const aValue: Integer): TNeoCard;
begin
   Result := Self;
   PropColumns := Max(1, aValue);
   MarkListDirty;
end;

function TNeoCard.Lines(const aValue: Integer): TNeoCard;
begin
   Result := Self;
   PropLines := Max(1, aValue);
   MarkListDirty;
end;

Function TNeoCard.CardType : TNeoDataCardTypePicker<TNeoCard>;
Begin
Result := TNeoDataCardTypePicker<TNeoCard>.Create(
   Procedure(aValue : TNeoDataCardType)
   Begin
   PropCardType := aValue;
   MarkListDirty;
   End, Self);
End;

function TNeoCard.Selected(const aValue: Boolean): TNeoCard;
begin
   Result := Self;
   PropSelected := aValue;
end;

function TNeoCard.Height(const aValue: Single): TNeoCard;
begin
   Result := Self;
   PropHeight := aValue;
   MarkListDirty;
end;

function TNeoCard.Margins(const aValue: Single): TNeoCard;
begin
   inherited Margins(aValue);
   Result := Self;
   MarkListDirty;
end;

function TNeoCard.Margins(const aLeft, aTop, aRight, aBottom: Single): TNeoCard;
begin
   inherited Margins(aLeft, aTop, aRight, aBottom);
   Result := Self;
   MarkListDirty;
end;

function TNeoCard.SelectColor(const aValue: TAlphaColor): TNeoCard;
begin
   Result := Self;
   FSelectColor := aValue;
   InvalidateControl;
end;

function TNeoCard.Selectable(const aValue: Boolean): TNeoCard;
begin
   Result := Self;
   FSelectable := aValue;
end;

function TNeoCard.SearchText(const aValue: String): TNeoCard;
begin
   Result := Self;
   FSearchText := aValue;
end;

function TNeoCard.OnSelected(const aProc: TProc<TNeoCard, Boolean>): TNeoCard;
begin
   Result := Self;
   FOnSelected := aProc;
end;

function TNeoCard.OnScreenEnter(const aProc: TProc<TNeoCard>): TNeoCard;
begin
   Result := Self;
   FOnScreenEnter := aProc;
end;

function TNeoCard.OnScreenExit(const aProc: TProc<TNeoCard>): TNeoCard;
begin
   Result := Self;
   FOnScreenExit := aProc;
end;

procedure TNeoCard.SetItemContext(const aItem: TNeoDataItemRecord);
begin
   FItemContext := aItem;
   FItemIndex := aItem.ItemIndex;
end;

procedure TNeoCard.MarkListDirty;
var
   LHost : INeoCardHost;
begin
   FNeedsListUpdate := True;
   if Supports(Parent, INeoCardHost, LHost) then
      LHost.NotifyCardLayout(Self);
end;

procedure TNeoCard.FireScreenEnter;
begin
   if FIsOnScreen then
      Exit;
   FIsOnScreen := True;
   if Assigned(FOnScreenEnter) then
      FOnScreenEnter(Self);
end;

procedure TNeoCard.FireScreenExit;
begin
   if not FIsOnScreen then
      Exit;
   FIsOnScreen := False;
   if Assigned(FOnScreenExit) then
      FOnScreenExit(Self);
end;

procedure TNeoCard.SetSelected(const aValue: Boolean);
begin
   if FSelected = aValue then
      Exit;
   FSelected := aValue;
   if Assigned(FOnSelected) then
      FOnSelected(Self, FSelected);
   InvalidateControl;
end;

function TNeoCard.CanRelayToParent : Boolean;
begin
   Result := True;
end;

procedure TNeoCard.RelayToParent(const aType: TNeoTouchType; const aX, aY: Single);
var
   LTouch : INeoTouch;
begin
   if not CanRelayToParent then
      Exit;
   if Supports(Parent, INeoTouch, LTouch) then
      LTouch.MouseEvent(aType, PropX + aX, PropY + aY);
end;

procedure TNeoCard.MouseDown(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
begin
   FDownPos := PointF(aX, aY);
   FDidScroll := False;
   inherited MouseDown(aButton, aShift, aX, aY);
   RelayToParent(TNeoTouchType.ttDown, aX, aY);
end;

procedure TNeoCard.MouseMove(const aShift: TShiftState; const aX, aY: Single);
begin
   if not FDidScroll then
      FDidScroll := FDownPos.Distance(PointF(aX, aY)) > 10;
   inherited MouseMove(aShift, aX, aY);
   RelayToParent(TNeoTouchType.ttMove, aX, aY);
end;

procedure TNeoCard.MouseUp(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
begin
   RelayToParent(TNeoTouchType.ttUp, aX, aY);
   if FDidScroll then
      FIsDown := False
   else
      inherited MouseUp(aButton, aShift, aX, aY);
end;

procedure TNeoCard.DoClick(const aX, aY: Single);
var
   LHost : INeoCardHost;
begin
   inherited;
   if Supports(Parent, INeoCardHost, LHost) then
      LHost.NotifyCardClick(Self);
end;

procedure TNeoCard.PaintForeground(const aCanvas: ISkCanvas);
var
   LPaint : ISkPaint;
begin
   inherited PaintForeground(aCanvas);
   if not (FSelected and FSelectable) then
      Exit;

   LPaint := FSelectPaint;
   LPaint.AntiAlias := True;
   LPaint.Style := TSkPaintStyle.Stroke;
   LPaint.StrokeWidth := 2;

   if FSelectColor <> TAlphaColors.Null then
      LPaint.Color := FSelectColor
   else
      LPaint.Color := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;

   aCanvas.DrawRoundRect(GetLocalRect, PropCornerRadius, PropCornerRadius, LPaint);
end;

function TNeoCard.Role : TNeoRoleBuilder<TNeoCard>;
begin
   Result := TNeoRoleBuilder<TNeoCard>.Create(Self);
end;

procedure TNeoCard.Resize;
begin
   inherited;
   MarkListDirty;
end;

function TNeoCard.Background: TNeoBackgroundBuilder<TNeoCard>;
begin
   Result := TNeoBackgroundBuilder<TNeoCard>.Create(Self);
end;

function TNeoCard.Shadow: TNeoShadowBuilder<TNeoCard>;
begin
   Result := TNeoShadowBuilder<TNeoCard>.Create(Self);
end;

function TNeoCard.Transform: TNeoTransformBuilder<TNeoCard>;
begin
   Result := TNeoTransformBuilder<TNeoCard>.Create(Self);
end;

function TNeoCard.Bg(aColor: TAlphaColor): TNeoCard;
begin
   inherited Bg(aColor);
   Result := Self;
end;

function TNeoCard.Theme: TNeoThemeDefBuilder<TNeoCard>;
begin
   Result := TNeoThemeDefBuilder<TNeoCard>.Create(Self);
end;

function TNeoCard.Theme(const aName : String) : TNeoCard;
begin
Result := TNeoCard(Inherited Theme(aName));
end;

end.
