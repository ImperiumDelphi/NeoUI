unit NeoUI.ScrollBar;

interface

uses
   System.Types,
   System.UITypes,
   System.Classes,
   System.SysUtils,
   System.Math,
   System.Skia,
   FMX.Skia,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Theme,
   NeoUI.PubSub;

type
   TNeoScrollBar = class;

   { .ScrollBar.Side.Overlay.AutoHide.PresentTime().Done — hosts INeoScrollBarConfigurable }
   TNeoScrollBarBuilder<T : class, INeoScrollBarConfigurable> = class
   private
      FOwner       : T;
      FKind        : TNeoScrollBarKind;
      FInset       : Boolean;
      FAutoHide    : Boolean;
      FPresentTime : Single;
   public
      constructor Create(const aOwner : T);
      function Side : TNeoScrollBarBuilder<T>;
      function Classic : TNeoScrollBarBuilder<T>;
      function None : TNeoScrollBarBuilder<T>;
      function Overlay : TNeoScrollBarBuilder<T>;
      function Inset : TNeoScrollBarBuilder<T>; overload;
      function Inset(const aValue : Boolean) : TNeoScrollBarBuilder<T>; overload;
      function AutoHide : TNeoScrollBarBuilder<T>; overload;
      function AutoHide(const aValue : Boolean) : TNeoScrollBarBuilder<T>; overload;
      function PresentTime(const aSeconds : Single) : TNeoScrollBarBuilder<T>;
      function Done : T;
   end;

   INeoDSLScrollBar = interface
      ['{C0E10039-5A10-4E21-9B01-000000000039}']
      Function AlongBottom : TNeoScrollBar;
      Function Inset(Const aValue : Boolean) : TNeoScrollBar;
      Function Overlay : TNeoScrollBar;
      Function AutoHide(Const aValue : Boolean) : TNeoScrollBar;
      Function PresentTime(Const aSeconds : Single) : TNeoScrollBar;
      Function BarWidth(Const aValue : Single) : TNeoScrollBar;
      Function BarMargin(Const aValue : Single) : TNeoScrollBar;
      Function BgColor(Const aValue : TAlphaColor) : TNeoScrollBar;
      Function StrokeColor(Const aValue : TAlphaColor) : TNeoScrollBar;
      Function ThumbColor(Const aValue : TAlphaColor) : TNeoScrollBar;
      Function Radius(Const aValue : Single) : TNeoScrollBar;
      Function Role : TNeoRole;
      Function RoleMain : TNeoScrollBar;
      Function RolePrimary : TNeoScrollBar;
      Function RoleSecondary : TNeoScrollBar;
      Function RoleAccent : TNeoScrollBar;
   End;

   TNeoScrollBar = Class(TNeoCoreControl, INeoDSLScrollBar)
   Private
      [Weak]
      FHost           : INeoScrollHost;
      FKind           : TNeoScrollBarKind;
      FInset          : Boolean;
      FAutoHide       : Boolean;
      FAutoHideDelay  : Single;
      FBarWidth       : Single;
      FBarMargin      : Single;
      FCornerRadius   : Single;
      FTrackRect      : TRectF;
      FThumbRect      : TRectF;
      FBarOpacity       : Single;
      FHideAniID        : Integer;
      FFadingIn         : Boolean;
      FLastHideSchedule : UInt64;
      FNeedsScroll      : Boolean;
      FDragging       : Boolean;
      FDragOffsetY    : Single;
      { Faixa na borda inferior. Falso mantém o trilho vertical. }
      FAlongBottom    : Boolean;
      { Tap na overlay: click-through; pan promove a drag. }
      FGesturePending : Boolean;
      FDidDrag        : Boolean;
      FDownHostX      : Single;
      FDownHostY      : Single;
      Procedure CancelAutoHide;
      Procedure FadeBarTo(Const aTarget, aDuration : Single; Const aDelay : Single = 0);
      Procedure SetBarOpacity(Const aValue : Single);
      Function  LocalY(Const aHostY : Single) : Single;
      Function  LocalX(Const aHostX : Single) : Single;
      Function  MaxScrollPos : Single;
      Procedure ScrollFromThumbTop(Const aThumbTop : Single);
   Protected
      FRole           : TNeoRole;
      FBgColor        : TAlphaColor;
      FStrokeColor    : TAlphaColor;
      FThumbColor     : TAlphaColor;
      FFillPaint      : ISkPaint;
      FStrokePaint    : ISkPaint;
      FThumbPaint     : ISkPaint;
      Procedure EnsurePaints;
      Procedure ApplyThemeColors; Virtual;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintBar(Const aCanvas : ISkCanvas); Virtual; Abstract;
      Procedure UpdateThumbRect; Virtual;
      Procedure ScheduleAutoHide; Virtual;
      Function  HitTestLocal(Const aX, aY : Single) : Boolean; Virtual;
      Procedure OnHostScrollActivity; Virtual;
      { True se o gesto pendente ultrapassou o limiar e o drag começou. }
      Function  PromoteDragIfNeeded(Const aHostX, aHostY : Single) : Boolean;
      Procedure BeginDragAt(Const aHostX, aHostY : Single); Virtual;
      Procedure ResetGesture;
      Function  IsTransparentContent : Boolean; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Class Function CreateForKind(Const aKind : TNeoScrollBarKind) : TNeoScrollBar;

      Procedure AttachHost(Const aHost : INeoScrollHost);
      Procedure UpdateMetrics; Virtual;
      Procedure LayoutInHost(Const aHostWidth, aHostHeight : Single); Virtual;
      Procedure SyncFromHost; Virtual;
      Procedure NotifyScrollActivity;

      { Sempre False — o host (List/Tree) recebe o toque e despacha tap/pan. }
      Function  HitTest(aV : Boolean) : TNeoCoreControl; Override;

      Function  HostHitTest(Const aHostX, aHostY : Single) : Boolean;
      { Hit no thumb/indicador sem iniciar gesto (para o host decidir tap vs pan). }
      Function  HitsInteractive(Const aHostX, aHostY : Single) : Boolean;
      Function  HandleMouseDown(Const aHostX, aHostY : Single) : Boolean; Virtual;
      Function  HandleMouseMove(Const aHostX, aHostY : Single) : Boolean; Virtual;
      Function  HandleMouseUp  (Const aHostX, aHostY : Single) : Boolean; Virtual;

      Function  AlongBottom : TNeoScrollBar;
      Function  Inset(Const aValue : Boolean) : TNeoScrollBar;
      Function  Overlay : TNeoScrollBar;
      Function  AutoHide(Const aValue : Boolean) : TNeoScrollBar;
      Function  PresentTime(Const aSeconds : Single) : TNeoScrollBar;
      Function  BarWidth(Const aValue : Single) : TNeoScrollBar;
      Function  BarMargin(Const aValue : Single) : TNeoScrollBar;
      Function  BgColor(Const aValue : TAlphaColor) : TNeoScrollBar;
      Function  StrokeColor(Const aValue : TAlphaColor) : TNeoScrollBar;
      Function  ThumbColor(Const aValue : TAlphaColor) : TNeoScrollBar;
      Function  Radius(Const aValue : Single) : TNeoScrollBar;
      Procedure SetRole(Const aValue : TNeoRole);
      Function  Role : TNeoRole;
      Function  RoleMain : TNeoScrollBar;
      Function  RolePrimary : TNeoScrollBar;
      Function  RoleSecondary : TNeoScrollBar;
      Function  RoleAccent : TNeoScrollBar;

      Function  ReservedWidth : Single; Virtual;
      Function  NeedsScrollBar : Boolean;

      Property PropKind : TNeoScrollBarKind Read FKind;
      Property PropRole : TNeoRole          Read FRole;
   End;

   TNeoClassicScrollBar = Class(TNeoScrollBar)
   Protected
      Procedure PaintBar(Const aCanvas : ISkCanvas); Override;
      Function  HitTestLocal(Const aX, aY : Single) : Boolean; Override;
   Public
      Constructor Create; Override;
      Function  HandleMouseDown(Const aHostX, aHostY : Single) : Boolean; Override;
      Function  HandleMouseMove(Const aHostX, aHostY : Single) : Boolean; Override;
      Function  HandleMouseUp  (Const aHostX, aHostY : Single) : Boolean; Override;
   End;

   TNeoSideScrollBar = Class;

   INeoDSLSideScrollBar = interface
      ['{C0E1003A-5A10-4E21-9B01-00000000003A}']
      Function IndicatorSize(Const aValue : Single) : TNeoSideScrollBar;
      Function MinOpacity(Const aValue : Single) : TNeoSideScrollBar;
      Function ShowShadow(Const aValue : Boolean) : TNeoSideScrollBar;
      Function ShadowColor(Const aValue : TAlphaColor) : TNeoSideScrollBar;
      Function RoleMain : TNeoSideScrollBar;
      Function RolePrimary : TNeoSideScrollBar;
      Function RoleSecondary : TNeoSideScrollBar;
      Function RoleAccent : TNeoSideScrollBar;
   End;

   TNeoSideScrollBar = Class(TNeoScrollBar, INeoDSLSideScrollBar)
   Private
      FIndicatorSize   : Single;
      FIndicatorY      : Single;
      FIndicatorX      : Single;
      FChevronMargin   : Single;
      FMinOpacity      : Single;
      FShowShadow      : Boolean;
      FShadowColor     : TAlphaColor;
      FShadowPaint     : ISkPaint;
      FChevronBuilder  : ISkPathBuilder;
      FMarginAniID     : Integer;
      FDragStartY      : Single;
      Procedure AnimateChevronMargin(Const aValue : Single);
      Procedure DrawChevron(Const aCanvas : ISkCanvas; Const aCenter : TPointF; Const aSize : Single; Const aUp : Boolean);
      Function  IndicatorCenter : TPointF;
      Function  IndicatorRect : TRectF;
      Procedure UpdateIndicatorFromHost;
      Procedure ScrollFromIndicatorY(Const aY : Single);
   Protected
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure SyncFromHost; Override;
      Procedure PaintBar(Const aCanvas : ISkCanvas); Override;
      Procedure UpdateThumbRect; Override;
      Procedure OnHostScrollActivity; Override;
      Procedure ScheduleAutoHide; Override;
      Function  HitTestLocal(Const aX, aY : Single) : Boolean; Override;
      Procedure BeginDragAt(Const aHostX, aHostY : Single); Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure LayoutInHost(Const aHostWidth, aHostHeight : Single); Override;
      Procedure UpdateMetrics; Override;
      Function  HandleMouseDown(Const aHostX, aHostY : Single) : Boolean; Override;
      Function  HandleMouseMove(Const aHostX, aHostY : Single) : Boolean; Override;
      Function  HandleMouseUp  (Const aHostX, aHostY : Single) : Boolean; Override;
      Function  ReservedWidth : Single; Override;
      Function  IndicatorSize(Const aValue : Single) : TNeoSideScrollBar;
      Function  MinOpacity(Const aValue : Single) : TNeoSideScrollBar;
      Function  ShowShadow(Const aValue : Boolean) : TNeoSideScrollBar;
      Function  ShadowColor(Const aValue : TAlphaColor) : TNeoSideScrollBar;
      Function  RoleMain : TNeoSideScrollBar; Reintroduce;
      Function  RolePrimary : TNeoSideScrollBar; Reintroduce;
      Function  RoleSecondary : TNeoSideScrollBar; Reintroduce;
      Function  RoleAccent : TNeoSideScrollBar; Reintroduce;
   End;

implementation

uses
   NeoUI.Ani;

const
   cSideScrollShadowPad = 6;
   cScrollBarDragSlop   = 8;

{ TNeoScrollBarBuilder<T> }

constructor TNeoScrollBarBuilder<T>.Create(const aOwner : T);
begin
inherited Create;
FOwner := aOwner;
FKind := TNeoScrollBarKind.sbNone;
FInset := False;
FAutoHide := True;
FPresentTime := 1.5;
end;

function TNeoScrollBarBuilder<T>.Side : TNeoScrollBarBuilder<T>;
begin
Result := Self;
FKind := TNeoScrollBarKind.sbSide;
end;

function TNeoScrollBarBuilder<T>.Classic : TNeoScrollBarBuilder<T>;
begin
Result := Self;
FKind := TNeoScrollBarKind.sbClassic;
end;

function TNeoScrollBarBuilder<T>.None : TNeoScrollBarBuilder<T>;
begin
Result := Self;
FKind := TNeoScrollBarKind.sbNone;
end;

function TNeoScrollBarBuilder<T>.Overlay : TNeoScrollBarBuilder<T>;
begin
Result := Inset(False);
end;

function TNeoScrollBarBuilder<T>.Inset : TNeoScrollBarBuilder<T>;
begin
Result := Inset(True);
end;

function TNeoScrollBarBuilder<T>.Inset(const aValue : Boolean) : TNeoScrollBarBuilder<T>;
begin
Result := Self;
FInset := aValue;
end;

function TNeoScrollBarBuilder<T>.AutoHide : TNeoScrollBarBuilder<T>;
begin
Result := AutoHide(True);
end;

function TNeoScrollBarBuilder<T>.AutoHide(const aValue : Boolean) : TNeoScrollBarBuilder<T>;
begin
Result := Self;
FAutoHide := aValue;
end;

function TNeoScrollBarBuilder<T>.PresentTime(const aSeconds : Single) : TNeoScrollBarBuilder<T>;
begin
Result := Self;
FPresentTime := Max(0.1, aSeconds);
end;

function TNeoScrollBarBuilder<T>.Done : T;
var
   LCfg : INeoScrollBarConfigurable;
begin
{ Cast via TObject: hard-cast INeo…(FOwner) em genérico não aplica o thunk da
  interface e despacha o VMT do objeto (ex.: SetPropMargins com Kind=TNeoScrollBarKind.sbSide=$2). }
if not Supports(TObject(FOwner), INeoScrollBarConfigurable, LCfg) then
   raise EInvalidCast.CreateFmt('%s does not implement INeoScrollBarConfigurable',
      [TObject(FOwner).ClassName]);
LCfg.ApplyScrollBar(FKind, FInset, FAutoHide, FPresentTime);
Result := FOwner;
end;

{ TNeoScrollBar }

constructor TNeoScrollBar.Create;
begin
inherited Create;
FRole          := TNeoRole.nrPrimary;
FKind          := TNeoScrollBarKind.sbClassic;
FInset         := False;
FAutoHide      := True;
FAutoHideDelay := 1.5;
FBarWidth      := 14;
FBarMargin     := 4;
FCornerRadius  := 6;
FBgColor       := TAlphaColors.Null;
FStrokeColor   := TAlphaColors.Null;
FThumbColor    := TAlphaColors.Null;
ApplyThemeColors;
TNeoMessageBus.Current.Subscribe('THEME_CHANGED', Self,
   procedure(aMessage : INeoMessage)
   begin
   ApplyThemeColors;
   end);
FAlongBottom  := False;
FBarOpacity   := 1;
FHideAniID    := -1;
PropHitTest   := False;
CanTouchTest  := False;
if FAutoHide then
   SetBarOpacity(0)
else
   SetBarOpacity(1);
end;

function TNeoScrollBar.HitTest(aV : Boolean) : TNeoCoreControl;
begin
{ Indicador é overlay: nunca participa do hit-test — o pai/host trata o gesto. }
inherited HitTest(False);
Result := Self;
end;

function TNeoScrollBar.IsTransparentContent : Boolean;
begin
Result := True;
end;

destructor TNeoScrollBar.Destroy;
begin
TNeoMessageBus.Current.Unsubscribe(Self);
CancelAutoHide;
inherited;
end;

procedure TNeoScrollBar.ApplyThemeColors;
var
   LRoleDef : TNeoRoleDefinition;
   LIsDark  : Boolean;
begin
LRoleDef := NeoTheme.ActiveRole(FRole);
LIsDark  := (NeoTheme.Mode = TNeoThemeMode.tmDark);

{ Trilho clássico: fundo neutro, thumb com TrackColor do papel }
FBgColor     := TAlphaColors.Null;
FStrokeColor := TAlphaColors.Null;

if LRoleDef.Bars.TrackBar.TrackColor <> TAlphaColors.Null then
   FThumbColor := LRoleDef.Bars.TrackBar.TrackColor
else if LIsDark then
   FThumbColor := $FF344054
else
   FThumbColor := $FFD0D5DD;

InvalidateControl;
end;

class function TNeoScrollBar.CreateForKind(const aKind : TNeoScrollBarKind) : TNeoScrollBar;
begin
case aKind of
   TNeoScrollBarKind.sbClassic:       Result := TNeoClassicScrollBar.Create;
   TNeoScrollBarKind.sbSide:          Result := TNeoSideScrollBar.Create;
else
   Result := TNeoClassicScrollBar.Create;
   end;
Result.FKind := aKind;
end;

procedure TNeoScrollBar.AttachHost(const aHost : INeoScrollHost);
begin
FHost := aHost;
UpdateMetrics;
end;

function TNeoScrollBar.MaxScrollPos : Single;
begin
if FHost = nil then Exit(0);
Result := Max(0, FHost.GetContentHeight - FHost.GetViewportHeight);
end;

function TNeoScrollBar.LocalX(const aHostX : Single) : Single;
begin
Result := aHostX - PropX;
end;

function TNeoScrollBar.LocalY(const aHostY : Single) : Single;
begin
Result := aHostY - PropY;
end;

procedure TNeoScrollBar.EnsurePaints;
begin
if FFillPaint = nil then
   begin
   FFillPaint           := TSkPaint.Create;
   FFillPaint.AntiAlias := True;
   FFillPaint.Style     := TSkPaintStyle.Fill;
   end;
if FStrokePaint = nil then
   begin
   FStrokePaint           := TSkPaint.Create;
   FStrokePaint.AntiAlias := True;
   FStrokePaint.Style     := TSkPaintStyle.Stroke;
   end;
if FThumbPaint = nil then
   begin
   FThumbPaint           := TSkPaint.Create;
   FThumbPaint.AntiAlias := True;
   FThumbPaint.Style     := TSkPaintStyle.Fill;
   end;
end;

procedure TNeoScrollBar.SetBarOpacity(const aValue : Single);
begin
if SameValue(FBarOpacity, aValue, 0.001) then Exit;
FBarOpacity := aValue;
PropOpacity := FBarOpacity;
end;

procedure TNeoScrollBar.FadeBarTo(const aTarget, aDuration : Single; const aDelay : Single);
begin
CancelAutoHide;
FHideAniID := TNeoAnimator.Setup
   .StartDelay(aDelay)
   .StartFrom(FBarOpacity)
   .FinishAt(aTarget)
   .Duration(aDuration)
   .AnimateFloat(
      procedure(aIt : Integer; aVal : Single)
      begin
      SetBarOpacity(aVal);
      end)
   .OnFinish(
      procedure
      begin
      FHideAniID := -1;
      end)
   .Start;
end;

Procedure TNeoScrollBar.CancelAutoHide;
Begin
FFadingIn := False;
If FHideAniID > -1 Then
   Begin
   TNeoAnimator.FreeAnimation(FHideAniID);
   FHideAniID := -1;
   End;
End;

Procedure TNeoScrollBar.ScheduleAutoHide;
Begin
If Not FAutoHide Or FDragging Then Exit;
FLastHideSchedule := TThread.GetTickCount64;
FadeBarTo(0, 0.35, FAutoHideDelay);
End;

Procedure TNeoScrollBar.NotifyScrollActivity;
Var
   LNow : UInt64;
Begin
If FAutoHide Then
   Begin
   If FBarOpacity < 0.99 Then
      Begin
      If Not FFadingIn Then
         Begin
         CancelAutoHide;
         FFadingIn  := True;
         FHideAniID := TNeoAnimator.Setup
            .StartFrom(FBarOpacity)
            .FinishAt(1)
            .Duration(0.2)
            .AnimateFloat(
               Procedure(aIt : Integer; aVal : Single)
               Begin
               SetBarOpacity(aVal);
               End)
            .OnFinish(
               Procedure
               Begin
               FFadingIn  := False;
               FHideAniID := -1;
               ScheduleAutoHide;
               End)
            .Start;
         End;
      End
   Else
      Begin
      LNow := TThread.GetTickCount64;
      If (FHideAniID = -1) Or (LNow - FLastHideSchedule >= 200) Then
         Begin
         CancelAutoHide;
         SetBarOpacity(1);
         ScheduleAutoHide;
         End;
      End;
   End;
OnHostScrollActivity;
InvalidateControl;
End;

procedure TNeoScrollBar.OnHostScrollActivity;
begin
end;

procedure TNeoScrollBar.UpdateThumbRect;
var
   LTrack : Single;
   LThumb : Single;
   LRatio : Single;
   LMax   : Single;
begin
FThumbRect := TRectF.Empty;
if not FNeedsScroll then Exit;

if FAlongBottom then
   LTrack := FTrackRect.Width
else
   LTrack := FTrackRect.Height;
if LTrack <= 0 then Exit;

LMax := MaxScrollPos;
if LMax <= 0 then
   begin
   FThumbRect := FTrackRect;
   Exit;
   end;

LThumb := Max(24, (FHost.GetViewportHeight / FHost.GetContentHeight) * LTrack);
LRatio := FHost.GetScrollPos / LMax;
LRatio := Max(0, Min(1, LRatio));
if FAlongBottom then
   FThumbRect := RectF(
      FTrackRect.Left + (LTrack - LThumb) * LRatio,
      FTrackRect.Top,
      FTrackRect.Left + (LTrack - LThumb) * LRatio + LThumb,
      FTrackRect.Bottom)
else
   FThumbRect := RectF(
      FTrackRect.Left,
      FTrackRect.Top + (LTrack - LThumb) * LRatio,
      FTrackRect.Right,
      FTrackRect.Top + (LTrack - LThumb) * LRatio + LThumb);
end;

procedure TNeoScrollBar.ScrollFromThumbTop(const aThumbTop : Single);
var
   LTrackH : Single;
   LThumbH : Single;
   LRatio  : Single;
   LMax    : Single;
begin
if FHost = nil then Exit;
LMax := MaxScrollPos;
if LMax <= 0 then Exit;

if FAlongBottom then
   begin
   LTrackH := FTrackRect.Width;
   LThumbH := FThumbRect.Width;
   end
else
   begin
   LTrackH := FTrackRect.Height;
   LThumbH := FThumbRect.Height;
   end;
if LTrackH <= LThumbH then Exit;

if FAlongBottom then
   LRatio := (aThumbTop - FTrackRect.Left) / (LTrackH - LThumbH)
else
   LRatio := (aThumbTop - FTrackRect.Top) / (LTrackH - LThumbH);
LRatio := Max(0, Min(1, LRatio));
FHost.SetScrollPos(LRatio * LMax);
end;

procedure TNeoScrollBar.UpdateMetrics;
var
   LPad : Single;
begin
if FHost = nil then
   begin
   FNeedsScroll := False;
   Visible(False);
   Exit;
   end;

FNeedsScroll := FHost.GetContentHeight > FHost.GetViewportHeight + 0.5;
Visible(FNeedsScroll);

if not FNeedsScroll then Exit;

LPad := 2;
FTrackRect := RectF(LPad, LPad, PropWidth - LPad, PropHeight - LPad);
UpdateThumbRect;
end;

procedure TNeoScrollBar.LayoutInHost(const aHostWidth, aHostHeight : Single);
var
   LX : Single;
begin
if FHost = nil then Exit;

if FAlongBottom then
   begin
   Pos(FBarMargin, Max(0, aHostHeight - FBarMargin - FBarWidth));
   Size(Max(0, aHostWidth - (FBarMargin * 2)), FBarWidth);
   UpdateMetrics;
   Exit;
   end;

LX := aHostWidth - FBarMargin - FBarWidth;
if LX < 0 then LX := 0;

Pos(LX, FBarMargin);
Size(FBarWidth, Max(0, aHostHeight - (FBarMargin * 2)));
UpdateMetrics;
end;

procedure TNeoScrollBar.SyncFromHost;
begin
UpdateMetrics;
InvalidateControl;
end;

function TNeoScrollBar.ReservedWidth : Single;
begin
if not FInset or not FNeedsScroll then
   Result := 0
else
   Result := FBarWidth + (FBarMargin * 2);
end;

function TNeoScrollBar.NeedsScrollBar : Boolean;
begin
Result := FNeedsScroll;
end;

function TNeoScrollBar.HostHitTest(const aHostX, aHostY : Single) : Boolean;
begin
Result := PropVisible and
   (aHostX >= PropX) and (aHostX <= PropX + PropWidth) and
   (aHostY >= PropY) and (aHostY <= PropY + PropHeight);
end;

function TNeoScrollBar.HitsInteractive(const aHostX, aHostY : Single) : Boolean;
begin
Result := HostHitTest(aHostX, aHostY) and
   HitTestLocal(LocalX(aHostX), LocalY(aHostY));
end;

function TNeoScrollBar.HitTestLocal(const aX, aY : Single) : Boolean;
begin
Result := (aX >= 0) and (aX <= PropWidth) and (aY >= 0) and (aY <= PropHeight);
end;

procedure TNeoScrollBar.ResetGesture;
begin
FGesturePending := False;
FDidDrag        := False;
FDragging       := False;
FDownHostX      := 0;
FDownHostY      := 0;
end;

procedure TNeoScrollBar.BeginDragAt(const aHostX, aHostY : Single);
begin
FDragging := True;
FDidDrag  := True;
NotifyScrollActivity;
end;

function TNeoScrollBar.PromoteDragIfNeeded(const aHostX, aHostY : Single) : Boolean;
begin
Result := False;
if not FGesturePending then Exit;
if Hypot(aHostX - FDownHostX, aHostY - FDownHostY) < cScrollBarDragSlop then Exit;
FGesturePending := False;
BeginDragAt(FDownHostX, FDownHostY);
Result := True;
end;

function TNeoScrollBar.HandleMouseDown(const aHostX, aHostY : Single) : Boolean;
var
   LX, LY : Single;
begin
Result := False;
ResetGesture;
if not HostHitTest(aHostX, aHostY) then Exit;

LX := LocalX(aHostX);
LY := LocalY(aHostY);
Result := HitTestLocal(LX, LY);
if Result then
   begin
   { Pendente: tap vira click-through; pan promove drag em Move. }
   FGesturePending := True;
   FDownHostX      := aHostX;
   FDownHostY      := aHostY;
   end;
end;

function TNeoScrollBar.HandleMouseMove(const aHostX, aHostY : Single) : Boolean;
begin
PromoteDragIfNeeded(aHostX, aHostY);
Result := FGesturePending or FDragging;
if FDragging then
   NotifyScrollActivity;
end;

function TNeoScrollBar.HandleMouseUp(const aHostX, aHostY : Single) : Boolean;
begin
{ True = gesto consumido (houve drag). False = click-through para o host. }
Result := FDidDrag;
if FDidDrag and FAutoHide then
   ScheduleAutoHide;
ResetGesture;
end;

procedure TNeoScrollBar.PaintForeground(const aCanvas : ISkCanvas);
begin
if not PropVisible then Exit;
EnsurePaints;
aCanvas.Save;
try
   aCanvas.ClipRect(RectF(0, 0, PropWidth, PropHeight), TSkClipOp.Intersect, True);
   PaintBar(aCanvas);
finally
   aCanvas.Restore;
   end;
end;

function TNeoScrollBar.AlongBottom : TNeoScrollBar;
begin
FAlongBottom := True;
Result := Self;
end;

function TNeoScrollBar.Inset(const aValue : Boolean) : TNeoScrollBar;
begin
FInset := aValue;
Result := Self;
end;

function TNeoScrollBar.Overlay : TNeoScrollBar;
begin
FInset := False;
Result := Self;
end;

function TNeoScrollBar.AutoHide(const aValue : Boolean) : TNeoScrollBar;
begin
FAutoHide := aValue;
if aValue then
   begin
   CancelAutoHide;
   if not FDragging then
      SetBarOpacity(0);
   end
else
   begin
   CancelAutoHide;
   SetBarOpacity(1);
   end;
Result := Self;
end;

function TNeoScrollBar.PresentTime(const aSeconds : Single) : TNeoScrollBar;
begin
FAutoHideDelay := Max(0, aSeconds);
Result := Self;
end;

function TNeoScrollBar.BarWidth(const aValue : Single) : TNeoScrollBar;
begin
FBarWidth := aValue;
Result    := Self;
end;

function TNeoScrollBar.BarMargin(const aValue : Single) : TNeoScrollBar;
begin
FBarMargin := aValue;
Result     := Self;
end;

function TNeoScrollBar.BgColor(const aValue : TAlphaColor) : TNeoScrollBar;
begin
FBgColor := aValue;
Result   := Self;
end;

function TNeoScrollBar.StrokeColor(const aValue : TAlphaColor) : TNeoScrollBar;
begin
FStrokeColor := aValue;
Result       := Self;
end;

function TNeoScrollBar.ThumbColor(const aValue : TAlphaColor) : TNeoScrollBar;
begin
FThumbColor := aValue;
Result      := Self;
end;

function TNeoScrollBar.Radius(const aValue : Single) : TNeoScrollBar;
begin
FCornerRadius := aValue;
Result        := Self;
end;

Procedure TNeoScrollBar.SetRole(Const aValue : TNeoRole);
Begin
If FRole <> aValue Then
   Begin
   FRole := aValue;
   ApplyThemeColors;
   End;
End;

function TNeoScrollBar.Role : TNeoRole;
begin
Result := FRole;
end;

function TNeoScrollBar.RoleMain : TNeoScrollBar;
begin
SetRole(TNeoRole.nrMain);
Result := Self;
end;

function TNeoScrollBar.RolePrimary : TNeoScrollBar;
begin
SetRole(TNeoRole.nrPrimary);
Result := Self;
end;

function TNeoScrollBar.RoleSecondary : TNeoScrollBar;
begin
SetRole(TNeoRole.nrSecondary);
Result := Self;
end;

function TNeoScrollBar.RoleAccent : TNeoScrollBar;
begin
SetRole(TNeoRole.nrAccent);
Result := Self;
end;

{ TNeoClassicScrollBar }

constructor TNeoClassicScrollBar.Create;
begin
inherited Create;
FKind     := TNeoScrollBarKind.sbClassic;
FBarWidth := 14;
end;

procedure TNeoClassicScrollBar.PaintBar(const aCanvas : ISkCanvas);
begin
FFillPaint.Color       := FBgColor;
FStrokePaint.Color     := FStrokeColor;
FStrokePaint.StrokeWidth := 1;
aCanvas.DrawRoundRect(RectF(0, 0, PropWidth, PropHeight), FCornerRadius, FCornerRadius, FFillPaint);
aCanvas.DrawRoundRect(RectF(0.5, 0.5, PropWidth - 0.5, PropHeight - 0.5), FCornerRadius, FCornerRadius, FStrokePaint);

if not FThumbRect.IsEmpty then
   begin
   aCanvas.Save;
   try
      aCanvas.ClipRect(FTrackRect, TSkClipOp.Intersect, True);
      FThumbPaint.Color := FThumbColor;
      aCanvas.DrawRoundRect(FThumbRect, FCornerRadius * 0.75, FCornerRadius * 0.75, FThumbPaint);
   finally
      aCanvas.Restore;
      end;
   end;
end;

function TNeoClassicScrollBar.HitTestLocal(const aX, aY : Single) : Boolean;
begin
Result := inherited HitTestLocal(aX, aY);
end;

function TNeoClassicScrollBar.HandleMouseDown(const aHostX, aHostY : Single) : Boolean;
var
   LX, LY : Single;
   LPage  : Single;
begin
if not HostHitTest(aHostX, aHostY) then Exit(False);

LX := LocalX(aHostX);
LY := LocalY(aHostY);

{ Classic não é overlay: qualquer interação consome o gesto (sem click-through). }
FGesturePending := False;
FDidDrag        := True;

if FThumbRect.Contains(PointF(LX, LY)) then
   begin
   FDragging := True;
   if FAlongBottom then
      FDragOffsetY := LX - FThumbRect.Left
   else
      FDragOffsetY := LY - FThumbRect.Top;
   NotifyScrollActivity;
   Exit(True);
   end;

FDragging := True;
NotifyScrollActivity;

if FAlongBottom then
   begin
   if LX < FThumbRect.Left then
      begin
      LPage := FHost.GetViewportHeight * 0.8;
      FHost.SetScrollPos(Max(0, FHost.GetScrollPos - LPage));
      end
   else if LX > FThumbRect.Right then
      begin
      LPage := FHost.GetViewportHeight * 0.8;
      FHost.SetScrollPos(Min(MaxScrollPos, FHost.GetScrollPos + LPage));
      end;
   end
else if LY < FThumbRect.Top then
   begin
   LPage := FHost.GetViewportHeight * 0.8;
   FHost.SetScrollPos(Max(0, FHost.GetScrollPos - LPage));
   end
else if LY > FThumbRect.Bottom then
   begin
   LPage := FHost.GetViewportHeight * 0.8;
   FHost.SetScrollPos(Min(MaxScrollPos, FHost.GetScrollPos + LPage));
   end;

UpdateMetrics;
if Assigned(FHost) then FHost.InvalidateHost;
Exit(True);
end;

function TNeoClassicScrollBar.HandleMouseMove(const aHostX, aHostY : Single) : Boolean;
var
   LAlong : Single;
begin
if not FDragging then Exit(False);
if FAlongBottom then
   LAlong := LocalX(aHostX)
else
   LAlong := LocalY(aHostY);
ScrollFromThumbTop(LAlong - FDragOffsetY);
UpdateMetrics;
if Assigned(FHost) then FHost.InvalidateHost;
NotifyScrollActivity;
Result := True;
end;

function TNeoClassicScrollBar.HandleMouseUp(const aHostX, aHostY : Single) : Boolean;
begin
Result := inherited HandleMouseUp(aHostX, aHostY);
end;

{ TNeoSideScrollBar }

constructor TNeoSideScrollBar.Create;
begin
inherited Create;
FKind          := TNeoScrollBarKind.sbSide;
FIndicatorSize := 40;
FIndicatorY    := 0;
FChevronMargin := 8;
FMinOpacity    := 0.3;
FShowShadow    := True;
FShadowColor   := $28000000;
FShadowPaint   := TSkPaint.Create;
FShadowPaint.AntiAlias := True;
FShadowPaint.ImageFilter := TSkImageFilter.MakeBlur(4, 4);
FChevronBuilder := TSkPathBuilder.Create;
FMarginAniID   := -1;
FBarWidth      := FIndicatorSize + (2 * cSideScrollShadowPad);
FBarMargin     := 4;
ApplyThemeColors;
FAutoHideDelay := 2.0;
end;

procedure TNeoSideScrollBar.ApplyThemeColors;
var
   LRoleDef : TNeoRoleDefinition;
   LIsDark  : Boolean;
begin
LRoleDef := NeoTheme.ActiveRole(FRole);
LIsDark  := (NeoTheme.Mode = TNeoThemeMode.tmDark);

case FRole of
   TNeoRole.nrMain:
      begin
      if LRoleDef.Panels.Main.Background.Color <> TAlphaColors.Null then
         FBgColor := LRoleDef.Panels.Main.Background.Color
      else if LIsDark then
         FBgColor := $FF121214
      else
         FBgColor := $FFF2F4F7;
      FStrokeColor := LRoleDef.Panels.Main.Background.BorderColor;
      FThumbColor  := LRoleDef.Buttons.Normal.Icon.Fill;
      end;
   TNeoRole.nrPrimary:
      begin
      if LRoleDef.Panels.Primary.Background.Color <> TAlphaColors.Null then
         FBgColor := LRoleDef.Panels.Primary.Background.Color
      else if LIsDark then
         FBgColor := $FF1E1E24
      else
         FBgColor := TAlphaColors.White;
      FStrokeColor := LRoleDef.Panels.Primary.Background.BorderColor;
      FThumbColor  := LRoleDef.Buttons.Normal.Icon.Fill;
      end;
   TNeoRole.nrSecondary:
      begin
      if LRoleDef.Panels.Secondary.Background.Color <> TAlphaColors.Null then
         FBgColor := LRoleDef.Panels.Secondary.Background.Color
      else if LIsDark then
         FBgColor := $FF282830
      else
         FBgColor := $FFF8F9FA;
      FStrokeColor := LRoleDef.Panels.Secondary.Background.BorderColor;
      FThumbColor  := LRoleDef.Buttons.Normal.Icon.Fill;
      end;
   TNeoRole.nrAccent:
      begin
      if LRoleDef.Panels.Accent.Background.Color <> TAlphaColors.Null then
         FBgColor := LRoleDef.Panels.Accent.Background.Color
      else if LIsDark then
         FBgColor := $FF3385FF
      else
         FBgColor := $FF0066FF;
      FStrokeColor := TAlphaColors.Null;
      FThumbColor  := TAlphaColors.White;
      end;
   end;

if FThumbColor = TAlphaColors.Null then
   begin
   if FRole = TNeoRole.nrAccent then
      FThumbColor := TAlphaColors.White
   else if LRoleDef.Buttons.Normal.Text.Color <> TAlphaColors.Null then
      FThumbColor := LRoleDef.Buttons.Normal.Text.Color
   else if LRoleDef.Typography.Body.Color <> TAlphaColors.Null then
      FThumbColor := LRoleDef.Typography.Body.Color
   else if LIsDark then
      FThumbColor := $FFD0D5DD
   else
      FThumbColor := $FF344054;
   end;

if (FStrokeColor = TAlphaColors.Null) and (FRole <> TNeoRole.nrAccent) then
   begin
   if LIsDark then
      FStrokeColor := $FF344054
   else
      FStrokeColor := $FFD0D5DD;
   end;

if LIsDark then
   FShadowColor := $60000000
else
   FShadowColor := $28000000;

if FShadowPaint <> nil then
   FShadowPaint.Color := FShadowColor;

InvalidateControl;
end;

destructor TNeoSideScrollBar.Destroy;
begin
if FMarginAniID > -1 then
   TNeoAnimator.FreeAnimation(FMarginAniID);
FShadowPaint := nil;
FChevronBuilder := nil;
inherited;
end;

function TNeoSideScrollBar.IndicatorCenter : TPointF;
begin
if FAlongBottom then
   Result := PointF(FIndicatorX + (FIndicatorSize / 2), cSideScrollShadowPad + (FIndicatorSize / 2))
else
   Result := PointF(cSideScrollShadowPad + (FIndicatorSize / 2), FIndicatorY + (FIndicatorSize / 2));
end;

function TNeoSideScrollBar.IndicatorRect : TRectF;
var
   LCenter : TPointF;
   LRadius : Single;
begin
LCenter := IndicatorCenter;
LRadius := FIndicatorSize / 2;
Result  := RectF(LCenter.X - LRadius, LCenter.Y - LRadius, LCenter.X + LRadius, LCenter.Y + LRadius);
end;

procedure TNeoSideScrollBar.UpdateThumbRect;
begin
end;

procedure TNeoSideScrollBar.UpdateIndicatorFromHost;
var
   LMax   : Single;
   LTrack : Single;
   LRatio : Single;
begin
if FDragging or (FHost = nil) then Exit;

LMax := MaxScrollPos;
if FAlongBottom then
   LTrack := PropWidth - FIndicatorSize
else
   LTrack := PropHeight - FIndicatorSize;
if LTrack <= 0 then
   begin
   FIndicatorY := 0;
   FIndicatorX := 0;
   Exit;
   end;

if LMax <= 0 then
   LRatio := 0
else
   LRatio := Max(0, Min(1, FHost.GetScrollPos / LMax));

if FAlongBottom then
   FIndicatorX := LTrack * LRatio
else
   FIndicatorY := LTrack * LRatio;
end;

procedure TNeoSideScrollBar.ScrollFromIndicatorY(const aY : Single);
var
   LTrack : Single;
   LMax   : Single;
   LRatio : Single;
begin
if FHost = nil then Exit;

if FAlongBottom then
   LTrack := PropWidth - FIndicatorSize
else
   LTrack := PropHeight - FIndicatorSize;
if LTrack <= 0 then Exit;

LMax := MaxScrollPos;
LRatio := Max(0, Min(1, aY / LTrack));
FHost.SetScrollPos(LRatio * LMax);
end;

procedure TNeoSideScrollBar.UpdateMetrics;
begin
if FHost = nil then
   begin
   FNeedsScroll := False;
   Visible(False);
   Exit;
   end;

FNeedsScroll := FHost.GetContentHeight > FHost.GetViewportHeight + 0.5;
Visible(FNeedsScroll);

if not FNeedsScroll then Exit;

FBarWidth := FIndicatorSize + (2 * cSideScrollShadowPad);
UpdateIndicatorFromHost;
end;

procedure TNeoSideScrollBar.LayoutInHost(const aHostWidth, aHostHeight : Single);
var
   LX     : Single;
   LPaintW: Single;
begin
if FHost = nil then Exit;

LPaintW := FIndicatorSize + (2 * cSideScrollShadowPad);
if FAlongBottom then
   begin
   Pos(FBarMargin, Max(0, aHostHeight - FBarMargin - FIndicatorSize - cSideScrollShadowPad));
   Size(Max(0, aHostWidth - (FBarMargin * 2)), LPaintW);
   UpdateMetrics;
   Exit;
   end;

LX := aHostWidth - FBarMargin - FIndicatorSize - cSideScrollShadowPad;
if LX < 0 then LX := 0;

Pos(LX, FBarMargin);
Size(LPaintW, Max(0, aHostHeight - (FBarMargin * 2)));
UpdateMetrics;
end;

function TNeoSideScrollBar.ReservedWidth : Single;
begin
if not FInset or not FNeedsScroll then
   Result := 0
else
   Result := (FIndicatorSize / 2) + (FBarMargin * 2);
end;

procedure TNeoSideScrollBar.ScheduleAutoHide;
begin
if not FAutoHide or FDragging then Exit;
FadeBarTo(FMinOpacity, 1.5, FAutoHideDelay);
end;

procedure TNeoSideScrollBar.OnHostScrollActivity;
begin
SyncFromHost;
end;

procedure TNeoSideScrollBar.SyncFromHost;
begin
if FDragging then Exit;
if FHost = nil then Exit;
UpdateIndicatorFromHost;
InvalidateControl;
if Assigned(FHost) then
   FHost.InvalidateHost;
end;

procedure TNeoSideScrollBar.AnimateChevronMargin(const aValue : Single);
begin
if FMarginAniID > -1 then
   begin
   TNeoAnimator.FreeAnimation(FMarginAniID);
   FMarginAniID := -1;
   end;

if SameValue(FChevronMargin, aValue, 0.1) then Exit;

FMarginAniID := TNeoAnimator.Setup
   .StartFrom(FChevronMargin)
   .FinishAt(aValue)
   .Duration(0.3)
   .AnimateFloat(
      procedure(aIt : Integer; aVal : Single)
      begin
      FChevronMargin := aVal;
      InvalidateControl;
      end)
   .OnFinish(
      procedure
      begin
      FMarginAniID := -1;
      end)
   .Start;
end;

procedure TNeoSideScrollBar.DrawChevron(const aCanvas : ISkCanvas; const aCenter : TPointF; const aSize : Single; const aUp : Boolean);
var
   LBuilder : ISkPathBuilder;
   LPath    : ISkPath;
   LW       : Single;
begin
LW := aSize * 0.45;
LBuilder := FChevronBuilder;
if FAlongBottom then
   begin
   if aUp then
      begin
      LBuilder.MoveTo(aCenter.X + LW * 0.35, aCenter.Y - LW);
      LBuilder.LineTo(aCenter.X - LW * 0.35, aCenter.Y);
      LBuilder.LineTo(aCenter.X + LW * 0.35, aCenter.Y + LW);
      end
   else
      begin
      LBuilder.MoveTo(aCenter.X - LW * 0.35, aCenter.Y - LW);
      LBuilder.LineTo(aCenter.X + LW * 0.35, aCenter.Y);
      LBuilder.LineTo(aCenter.X - LW * 0.35, aCenter.Y + LW);
      end;
   end
else if aUp then
   begin
   LBuilder.MoveTo(aCenter.X - LW, aCenter.Y + LW * 0.35);
   LBuilder.LineTo(aCenter.X, aCenter.Y - LW * 0.35);
   LBuilder.LineTo(aCenter.X + LW, aCenter.Y + LW * 0.35);
   end
else
   begin
   LBuilder.MoveTo(aCenter.X - LW, aCenter.Y - LW * 0.35);
   LBuilder.LineTo(aCenter.X, aCenter.Y + LW * 0.35);
   LBuilder.LineTo(aCenter.X + LW, aCenter.Y - LW * 0.35);
   end;
LPath := LBuilder.Detach;
FStrokePaint.Color       := FThumbColor;
FStrokePaint.StrokeWidth := Max(2, aSize * 0.12);
FStrokePaint.Style       := TSkPaintStyle.Stroke;
FStrokePaint.StrokeCap   := TSkStrokeCap.Round;
FStrokePaint.StrokeJoin  := TSkStrokeJoin.Round;
aCanvas.DrawPath(LPath, FStrokePaint);
end;

procedure TNeoSideScrollBar.PaintForeground(const aCanvas : ISkCanvas);
begin
if not PropVisible then Exit;
EnsurePaints;
PaintBar(aCanvas);
end;

procedure TNeoSideScrollBar.PaintBar(const aCanvas : ISkCanvas);
var
   LCenter     : TPointF;
   LRadius     : Single;
   LIconSize   : Single;
   LUpCenter   : TPointF;
   LDownCenter : TPointF;
begin
LCenter := IndicatorCenter;
LRadius := FIndicatorSize / 2;

if FShowShadow then
   begin
   if FShadowColor <> TAlphaColors.Null then
      FShadowPaint.Color := FShadowColor
   else if NeoTheme.Mode = TNeoThemeMode.tmDark then
      FShadowPaint.Color := $60000000
   else
      FShadowPaint.Color := $28000000;
   aCanvas.DrawCircle(LCenter.X + 1, LCenter.Y + 2, LRadius, FShadowPaint);
   end;

FFillPaint.Color := FBgColor;
aCanvas.DrawCircle(LCenter.X, LCenter.Y, LRadius, FFillPaint);

if FStrokeColor <> TAlphaColors.Null then
   begin
   FStrokePaint.Color       := FStrokeColor;
   FStrokePaint.StrokeWidth := 1;
   FStrokePaint.Style       := TSkPaintStyle.Stroke;
   aCanvas.DrawCircle(LCenter.X, LCenter.Y, LRadius, FStrokePaint);
   end;

LIconSize   := FIndicatorSize * 0.35;
if FAlongBottom then
   begin
   LUpCenter   := PointF(LCenter.X - (FIndicatorSize / 4) + (8 - FChevronMargin), LCenter.Y);
   LDownCenter := PointF(LCenter.X + (FIndicatorSize / 4) - (8 - FChevronMargin), LCenter.Y);
   DrawChevron(aCanvas, LUpCenter, LIconSize, True);
   DrawChevron(aCanvas, LDownCenter, LIconSize, False);
   end
else
   begin
   LUpCenter   := PointF(LCenter.X, LCenter.Y - (FIndicatorSize / 4) + (8 - FChevronMargin));
   LDownCenter := PointF(LCenter.X, LCenter.Y + (FIndicatorSize / 4) - (8 - FChevronMargin));
   DrawChevron(aCanvas, LUpCenter, LIconSize, True);
   DrawChevron(aCanvas, LDownCenter, LIconSize, False);
   end;
end;

function TNeoSideScrollBar.HitTestLocal(const aX, aY : Single) : Boolean;
var
   LCenter : TPointF;
   LDist   : Single;
begin
LCenter := IndicatorCenter;
LDist   := Sqrt(Sqr(aX - LCenter.X) + Sqr(aY - LCenter.Y));
Result  := LDist <= (FIndicatorSize / 2) + 6;
end;

procedure TNeoSideScrollBar.BeginDragAt(const aHostX, aHostY : Single);
var
   LAlong : Single;
begin
inherited BeginDragAt(aHostX, aHostY);
if FAlongBottom then
   begin
   LAlong := LocalX(aHostX);
   FDragStartY := LAlong - FIndicatorX;
   end
else
   begin
   LAlong := LocalY(aHostY);
   FDragStartY := LAlong - FIndicatorY;
   end;
SetBarOpacity(1);
AnimateChevronMargin(4);
end;

function TNeoSideScrollBar.HandleMouseDown(const aHostX, aHostY : Single) : Boolean;
begin
{ Pending no ancestral: hit no indicador sem consumir o click ainda. }
Result := inherited HandleMouseDown(aHostX, aHostY);
end;

function TNeoSideScrollBar.HandleMouseMove(const aHostX, aHostY : Single) : Boolean;
var
   LY    : Single;
   LNewY : Single;
begin
PromoteDragIfNeeded(aHostX, aHostY);
if not FDragging then
   Exit(FGesturePending);

if FAlongBottom then
   LY := LocalX(aHostX)
else
   LY := LocalY(aHostY);
LNewY := LY - FDragStartY;
if FAlongBottom then
   LNewY := Max(0, Min(PropWidth - FIndicatorSize, LNewY))
else
   LNewY := Max(0, Min(PropHeight - FIndicatorSize, LNewY));
if FAlongBottom then
   FIndicatorX := LNewY
else
   FIndicatorY := LNewY;
ScrollFromIndicatorY(LNewY);
if Assigned(FHost) then FHost.InvalidateHost;
NotifyScrollActivity;
InvalidateControl;
Result := True;
end;

function TNeoSideScrollBar.HandleMouseUp(const aHostX, aHostY : Single) : Boolean;
begin
if FDidDrag then
   AnimateChevronMargin(8);
Result := inherited HandleMouseUp(aHostX, aHostY);
end;

function TNeoSideScrollBar.IndicatorSize(const aValue : Single) : TNeoSideScrollBar;
begin
FIndicatorSize := Max(32, aValue);
FBarWidth      := FIndicatorSize + (2 * cSideScrollShadowPad);
Result         := Self;
end;

function TNeoSideScrollBar.MinOpacity(const aValue : Single) : TNeoSideScrollBar;
begin
FMinOpacity := Max(0, Min(1, aValue));
Result      := Self;
end;

function TNeoSideScrollBar.ShowShadow(const aValue : Boolean) : TNeoSideScrollBar;
begin
FShowShadow := aValue;
Result      := Self;
end;

function TNeoSideScrollBar.ShadowColor(const aValue : TAlphaColor) : TNeoSideScrollBar;
begin
FShadowColor := aValue;
if FShadowPaint <> nil then
   FShadowPaint.Color := FShadowColor;
InvalidateControl;
Result := Self;
end;

function TNeoSideScrollBar.RoleMain : TNeoSideScrollBar;
begin
inherited RoleMain;
Result := Self;
end;

function TNeoSideScrollBar.RolePrimary : TNeoSideScrollBar;
begin
inherited RolePrimary;
Result := Self;
end;

function TNeoSideScrollBar.RoleSecondary : TNeoSideScrollBar;
begin
inherited RoleSecondary;
Result := Self;
end;

function TNeoSideScrollBar.RoleAccent : TNeoSideScrollBar;
begin
inherited RoleAccent;
Result := Self;
end;

end.


