unit NeoUI.WidgetShow;

interface

uses
   System.Classes, System.SysUtils, System.Types, System.UITypes, System.Math,
   FMX.Types,
   System.Skia,
   FMX.Skia,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.WidgetBase,
   NeoUI.Ani;

type
   TNeoWidgetShowState = (nsNormal);

   TNeoWidgetShowTransition = (wtFade, wtScrollToLeft, wtScrollToRight, wtScrollToTop, wtScrollToBottom);

   TNeoWidgetShow = class;

   TNeoWidgetShowProgress = class
   private
      FOwner : TNeoWidgetShow;
   public
      constructor Create(aOwner : TNeoWidgetShow);
      function Top : TNeoWidgetShowProgress;
      function Bottom : TNeoWidgetShowProgress;
      function Margins(aValue : Single) : TNeoWidgetShowProgress;
      function BackgroundColor(aValue : TAlphaColor) : TNeoWidgetShowProgress;
      function ForegroundColor(aValue : TAlphaColor) : TNeoWidgetShowProgress;
      function AllowClick : TNeoWidgetShowProgress;
      function Done : TNeoWidgetShow;
   end;

   INeoDSLWidgetShow = interface
      ['{C0E1003C-5A10-4E21-9B01-00000000003C}']
      function Fade : TNeoWidgetShow;
      function ScrollToLeft : TNeoWidgetShow;
      function ScrollToRight : TNeoWidgetShow;
      function ScrollToTop : TNeoWidgetShow;
      function ScrollToBottom : TNeoWidgetShow;
      function Interval(aMSec : Integer) : TNeoWidgetShow;
      function AutoStart(aV : Boolean = True) : TNeoWidgetShow;
      function Columns(aCount : Integer) : TNeoWidgetShow;
      function ProgressBar : TNeoWidgetShowProgress;
   End;

   TNeoWidgetShow = class(TNeoWidget, INeoDSLWidgetShow)
   public
      function  DeleteChildren : TNeoCoreControl; override;
      procedure AddChild(const aChild : TObject); override;
      procedure RemoveChild(const aChild : TObject); override;
   protected
      procedure DoChildrenAdded; override;
      procedure Resize; override;
   private
      FState            : TNeoWidgetShowState;
      FTransitionType   : TNeoWidgetShowTransition;
      FInterval         : Integer;
      FColumns          : Integer;
      FActiveChildIndex : Integer;
      FWindowStart      : Integer;
      FActivePageIndex  : Integer;
      FAutoStart        : Boolean;
      FRunning          : Boolean;
      FCurrentAnimation : Integer;
      FLayoutFrame      : TProc<Single>;
      FLayoutValue      : Single;
      FProgressEnabled  : Boolean;
      FDrawPaint        : ISkPaint;
      FProgressTop      : Boolean;
      FProgressAllowClick : Boolean;
      FProgressMargin   : Single;
      FProgressBg       : TAlphaColor;
      FProgressFg       : TAlphaColor;
      FProgressValue    : Single;
      FDwellIndex       : Integer;
      FDwellIsPage      : Boolean;
      FProgressAni      : Integer;
      FBarHit           : TNeoClickableWidget;

      function  IsHorizontalSlide : Boolean;
      function  ShowCount : Integer;
      function  ShowChild(const aIndex : Integer) : TNeoCoreControl;
      procedure BeginDwell(const aIndex : Integer; const aIsPage : Boolean);
      procedure CancelProgress;
      procedure RestoreBarHit;
      procedure SyncBarHit;
      procedure LayoutBarHit;
      function  SegmentAmount(const aIndex : Integer) : Single;
      function  SegmentAt(const aX : Single) : Integer;
      procedure GoToSegment(const aIndex : Integer);
      procedure PaintProgressBar(const aCanvas : ISkCanvas);
      function  IsPagedMode : Boolean;
      function  UseClassicMode : Boolean;
      function  PageCount : Integer;
      function  SlotCountFor(const aChildCount : Integer) : Integer;
      function  CanAdvance : Boolean;
      procedure CancelCurrentAnimation;
      procedure NormalizeIndices;
      procedure PrepareFullLayout(aChild : TNeoCoreControl);
      procedure LayoutSlot(aChild : TNeoCoreControl; const aSlotIndex, aSlotCount : Integer);
      procedure GetWindowIndices(const aStart : Integer; out aIndices : TArray<Integer>);
      procedure GetPageIndices(const aPage : Integer; out aIndices : TArray<Integer>);
      function  SlotOfIndex(const aChildIndex : Integer; const aIndices : TArray<Integer>) : Integer;
      procedure HideChildOutside(aChild : TNeoCoreControl);
      procedure SetAllChildrenHiddenAndOutside;
      procedure ShowCurrentImmediate;
      procedure ApplyCurrentLayoutIdle;
      procedure ApplyLayoutValue(const aValue : Single);
      procedure ScheduleAdvance;
      procedure ShowNextClassic;
      procedure ShowNextWindow;
      procedure ShowNextPage;
      procedure OnAnimationFinish;
   public
      constructor Create; override;
      destructor  Destroy; override;

      function Fade           : TNeoWidgetShow;
      function ScrollToLeft   : TNeoWidgetShow;
      function ScrollToRight  : TNeoWidgetShow;
      function ScrollToTop    : TNeoWidgetShow;
      function ScrollToBottom : TNeoWidgetShow;
      function Interval(aMSec : Integer) : TNeoWidgetShow;
      function AutoStart(aV : Boolean = True) : TNeoWidgetShow;
      function Columns(aCount : Integer) : TNeoWidgetShow;
      function ProgressBar : TNeoWidgetShowProgress;

      procedure Paint(const aCanvas : ISkCanvas); override;

      procedure Start;
      procedure Stop;
   end;

implementation

uses
   System.Generics.Collections,
   NeoUI.Card;

const
   cNeoShowBarH   = 3;
   cNeoShowBarGap = 4;
   cNeoShowHitPad = 12;

type
   TNeoWidgetShowBarHit = class(TNeoClickableWidget)
   private
      FHost      : TNeoWidgetShow;
      FDownPos   : TPointF;
      FDidScroll : Boolean;
      procedure RelayToCard(const aType : TNeoTouchType; const aX, aY : Single);
   protected
      procedure MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); override;
      procedure MouseMove(const aShift  : TShiftState;  const aX, aY : Single); override;
      procedure MouseUp  (const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); override;
      procedure DoClick  (const aX, aY : Single); override;
      procedure Paint    (const aCanvas : ISkCanvas); override;
   public
      procedure Bind(aHost : TNeoWidgetShow);
   end;

procedure TNeoWidgetShowBarHit.Bind(aHost : TNeoWidgetShow);
begin
FHost := aHost;
Background.None.Done;
PropHitTest := True;
PropVisible := True;
end;

procedure TNeoWidgetShowBarHit.Paint(const aCanvas : ISkCanvas);
begin
end;

procedure TNeoWidgetShowBarHit.RelayToCard(const aType : TNeoTouchType; const aX, aY : Single);
var
   LNode  : TObject;
   LCard  : TNeoCard;
   LTouch : INeoTouch;
begin
if FHost = Nil then Exit;
LNode := FHost.Parent;
while (LNode <> Nil) and (LNode is TNeoCoreControl) do
   begin
   if LNode is TNeoCard then
      begin
      LCard := TNeoCard(LNode);
      if Supports(LCard, INeoTouch, LTouch) then
         LTouch.MouseEvent(aType, FHost.PropX + PropX + aX, FHost.PropY + PropY + aY);
      Exit;
      end;
   LNode := TNeoCoreControl(LNode).Parent;
   end;
end;

procedure TNeoWidgetShowBarHit.MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
begin
FDownPos   := PointF(aX, aY);
FDidScroll := False;
inherited MouseDown(aButton, aShift, aX, aY);
RelayToCard(TNeoTouchType.ttDown, aX, aY);
end;

procedure TNeoWidgetShowBarHit.MouseMove(const aShift : TShiftState; const aX, aY : Single);
begin
if not FDidScroll then
   FDidScroll := FDownPos.Distance(PointF(aX, aY)) > 10;
inherited MouseMove(aShift, aX, aY);
RelayToCard(TNeoTouchType.ttMove, aX, aY);
end;

procedure TNeoWidgetShowBarHit.MouseUp(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
begin
RelayToCard(TNeoTouchType.ttUp, aX, aY);
if FDidScroll then
   FIsDown := False
else
   inherited MouseUp(aButton, aShift, aX, aY);
end;

procedure TNeoWidgetShowBarHit.DoClick(const aX, aY : Single);
var
   LIndex    : Integer;
   LCard     : TNeoCard;
   LCardHost : INeoCardHost;
   LNode     : TObject;
begin
if FDidScroll then Exit;
if FHost = Nil then Exit;

LIndex := FHost.SegmentAt(aX);
if LIndex >= 0 then
   FHost.GoToSegment(LIndex);

{ Notifica e seleciona o TNeoCard ancestral quando o componente estiver em um Card }
LNode := FHost.Parent;
while (LNode <> Nil) and (LNode is TNeoCoreControl) do
   begin
   if LNode is TNeoCard then
      begin
      LCard := TNeoCard(LNode);
      LCard.PropSelected := True;
      if Supports(LCard.Parent, INeoCardHost, LCardHost) then
         LCardHost.NotifyCardClick(LCard);
      if Assigned(LCard.PropOnClick) then
         LCard.PropOnClick(LCard);
      if Assigned(LCard.PropOnClickProc) then
         LCard.PropOnClickProc(LCard);
      Break;
      end;
   LNode := TNeoCoreControl(LNode).Parent;
   end;
end;

{ TNeoWidgetShow }

constructor TNeoWidgetShow.Create;
begin
inherited Create;
ClipChildren;
FState            := nsNormal;
FTransitionType   := wtFade;
FInterval         := 1000;
FColumns          := 1;
FAutoStart        := False;
FActiveChildIndex := -1;
FWindowStart      := 0;
FActivePageIndex  := 0;
FRunning          := False;
FCurrentAnimation := 0;
FLayoutFrame      := Nil;
FLayoutValue      := 0;
FProgressEnabled  := False;
FDrawPaint        := TSkPaint.Create;
FDrawPaint.AntiAlias := True;
FProgressTop      := False;
FProgressAllowClick := False;
FProgressMargin   := 8;
FProgressBg       := TAlphaColors.Black;
FProgressFg       := TAlphaColors.White;
FProgressValue    := 0;
FDwellIndex       := -1;
FDwellIsPage      := False;
FProgressAni      := 0;
FBarHit           := Nil;
end;

destructor TNeoWidgetShow.Destroy;
var
   LKids : TList<TNeoCoreControl>;
begin
Stop;
LKids := GetChildren;
if (FBarHit <> Nil) and ((LKids = Nil) or not LKids.Contains(FBarHit)) then
   begin
   FBarHit.Free;
   FBarHit := Nil;
   end;
inherited Destroy;
end;

function TNeoWidgetShow.IsHorizontalSlide : Boolean;
begin
Result := FTransitionType In [wtScrollToLeft, wtScrollToRight];
end;

function TNeoWidgetShow.IsPagedMode : Boolean;
begin
Result := FTransitionType In [wtFade, wtScrollToTop, wtScrollToBottom];
end;

function TNeoWidgetShow.UseClassicMode : Boolean;
begin
Result := (FColumns <= 1) Or (ShowCount <= 1);
end;

function TNeoWidgetShow.PageCount : Integer;
var
   LCount : Integer;
begin
LCount := ShowCount;
if (LCount = 0) Or (FColumns <= 0) then
   Exit(0);
Result := (LCount + FColumns - 1) Div FColumns;
end;

function TNeoWidgetShow.SlotCountFor(const aChildCount : Integer) : Integer;
begin
Result := Max(1, Min(FColumns, aChildCount));
end;

function TNeoWidgetShow.CanAdvance : Boolean;
begin
if ShowCount <= 1 then
   Exit(False);
if UseClassicMode then
   Exit(True);
if IsHorizontalSlide then
   Exit(ShowCount > 1);
Result := PageCount > 1;
end;

procedure TNeoWidgetShow.CancelCurrentAnimation;
begin
CancelProgress;
FLayoutFrame := Nil;
if FCurrentAnimation > 0 then
   begin
   TNeoAnimator.CancelAnimation(FCurrentAnimation);
   FCurrentAnimation := 0;
   end;
end;

procedure TNeoWidgetShow.NormalizeIndices;
var
   LCount : Integer;
begin
LCount := ShowCount;
if LCount = 0 then
   begin
   FActiveChildIndex := -1;
   FWindowStart      := 0;
   FActivePageIndex  := 0;
   Exit;
   end;
if FActiveChildIndex < 0 then
   FActiveChildIndex := 0;
FActiveChildIndex := FActiveChildIndex Mod LCount;
FWindowStart      := FWindowStart Mod LCount;
if PageCount > 0 then
   FActivePageIndex := FActivePageIndex Mod PageCount
else
   FActivePageIndex := 0;
end;

procedure TNeoWidgetShow.PrepareFullLayout(aChild : TNeoCoreControl);
begin
aChild.PropAlign  := TNeoAlign.None;
aChild.PropWidth  := PropWidth - aChild.PropMargins.Left - aChild.PropMargins.Right;
aChild.PropHeight := PropHeight - aChild.PropMargins.Top - aChild.PropMargins.Bottom;
end;

procedure TNeoWidgetShow.LayoutSlot(aChild : TNeoCoreControl; const aSlotIndex, aSlotCount : Integer);
var
   LSlotW : Single;
begin
aChild.PropAlign := TNeoAlign.None;
if aSlotCount <= 1 then
   begin
   PrepareFullLayout(aChild);
   aChild.PropX := aChild.PropMargins.Left;
   aChild.PropY := aChild.PropMargins.Top;
   Exit;
   end;
LSlotW := PropWidth / aSlotCount;
aChild.PropWidth  := LSlotW - aChild.PropMargins.Left - aChild.PropMargins.Right;
aChild.PropHeight := PropHeight - aChild.PropMargins.Top - aChild.PropMargins.Bottom;
aChild.PropX := aSlotIndex * LSlotW + aChild.PropMargins.Left;
aChild.PropY := aChild.PropMargins.Top;
end;

procedure TNeoWidgetShow.GetWindowIndices(const aStart : Integer; out aIndices : TArray<Integer>);
var
   LCount, LSlots, I : Integer;
begin
LCount := ShowCount;
if LCount = 0 then
   begin
   SetLength(aIndices, 0);
   Exit;
   end;
LSlots := SlotCountFor(LCount);
SetLength(aIndices, LSlots);
for I := 0 to LSlots - 1 do
   aIndices[I] := (aStart + I) Mod LCount;
end;

procedure TNeoWidgetShow.GetPageIndices(const aPage : Integer; out aIndices : TArray<Integer>);
var
   LCount, LStart, LSlots, I : Integer;
begin
LCount := ShowCount;
if LCount = 0 then
   begin
   SetLength(aIndices, 0);
   Exit;
   end;
LStart := aPage * FColumns;
if LStart >= LCount then
   begin
   SetLength(aIndices, 0);
   Exit;
   end;
LSlots := Min(FColumns, LCount - LStart);
SetLength(aIndices, LSlots);
for I := 0 to LSlots - 1 do
   aIndices[I] := LStart + I;
end;

function TNeoWidgetShow.SlotOfIndex(const aChildIndex : Integer; const aIndices : TArray<Integer>) : Integer;
var
   I : Integer;
begin
for I := 0 to High(aIndices) do
   if aIndices[I] = aChildIndex then
      Exit(I);
Result := -1;
end;

procedure TNeoWidgetShow.HideChildOutside(aChild : TNeoCoreControl);
begin
aChild.PropVisible := False;
aChild.PropOpacity := 0;
aChild.PropX       := PropWidth + 100;
aChild.PropY       := PropHeight + 100;
end;

procedure TNeoWidgetShow.SetAllChildrenHiddenAndOutside;
var
   LChild : TNeoCoreControl;
begin
for LChild in GetChildren do
   begin
   if LChild is TNeoWidgetShowBarHit then Continue;
   PrepareFullLayout(LChild);
   HideChildOutside(LChild);
   end;
end;

procedure TNeoWidgetShow.ShowCurrentImmediate;
var
   LIndices : TArray<Integer>;
   I, LSlots : Integer;
   LChild : TNeoCoreControl;
begin
NormalizeIndices;
SetAllChildrenHiddenAndOutside;

if ShowCount = 0 then
   Exit;

if UseClassicMode then
   begin
   if FActiveChildIndex < 0 then
      FActiveChildIndex := 0;
   LChild := ShowChild(FActiveChildIndex);
   PrepareFullLayout(LChild);
   LChild.PropX       := LChild.PropMargins.Left;
   LChild.PropY       := LChild.PropMargins.Top;
   LChild.PropVisible := True;
   LChild.PropOpacity := 1;
   Exit;
   end;

if IsHorizontalSlide then
   GetWindowIndices(FWindowStart, LIndices)
else
   GetPageIndices(FActivePageIndex, LIndices);

LSlots := Length(LIndices);
for I := 0 to High(LIndices) do
   begin
   LChild := ShowChild(LIndices[I]);
   LayoutSlot(LChild, I, LSlots);
   LChild.PropVisible := True;
   LChild.PropOpacity := 1;
   end;
end;

procedure TNeoWidgetShow.ApplyCurrentLayoutIdle;
begin
if FCurrentAnimation <> 0 then
   Exit;
ShowCurrentImmediate;
end;

procedure TNeoWidgetShow.ApplyLayoutValue(const aValue : Single);
begin
FLayoutValue := aValue;
if Assigned(FLayoutFrame) then
   FLayoutFrame(aValue);
end;

procedure TNeoWidgetShow.Resize;
begin
inherited Resize;
LayoutBarHit;
if ShowCount = 0 then
   Exit;
{ Durante o Interval a animação já está marcada, mas o frame ainda não corre.
  Reaplica o encaixe atual para o widget visível seguir o tamanho do show. }
if Assigned(FLayoutFrame) then
   FLayoutFrame(FLayoutValue)
else
   ApplyCurrentLayoutIdle;
end;

function TNeoWidgetShow.DeleteChildren : TNeoCoreControl;
var
   I     : Integer;
   LCtrl : TNeoCoreControl;
   LKids : TList<TNeoCoreControl>;
begin
CancelCurrentAnimation;

{ 1. Antes do DeleteChildren o FBarHit e retirado dos filhos para nao ser destruido }
if FBarHit <> Nil then
   RemoveChild(FBarHit);

{ 2. Libera apenas os filhos de conteudo restantes }
LKids := GetChildren;
if LKids <> Nil then
   begin
   for I := LKids.Count - 1 downto 0 do
      begin
      LCtrl := LKids[I];
      if LCtrl <> FBarHit then
         LCtrl.Free;
      end;
   LKids.Clear;
   end;

NormalizeIndices;
Result := Self;
end;

procedure TNeoWidgetShow.RestoreBarHit;
var
   LKids : TList<TNeoCoreControl>;
begin
if not (FProgressEnabled and FProgressAllowClick) then
   Exit;

if FBarHit = Nil then
   SyncBarHit
else
   begin
   LKids := GetChildren;
   if (LKids = Nil) or not LKids.Contains(FBarHit) then
      AddChild(FBarHit);
   LayoutBarHit;
   FBarHit.BringToFront;
   end;
end;

procedure TNeoWidgetShow.DoChildrenAdded;
begin
inherited DoChildrenAdded;
RestoreBarHit;
NormalizeIndices;
if FAutoStart and not FRunning and (ShowCount > 0) then
   Start
else if FRunning then
   begin
   ShowCurrentImmediate;
   if CanAdvance then
      ScheduleAdvance;
   end;
end;

procedure TNeoWidgetShow.AddChild(const aChild : TObject);
begin
inherited AddChild(aChild);
if aChild is TNeoWidgetShowBarHit then
   begin
   LayoutBarHit;
   Exit;
   End;
if aChild is TNeoCoreControl then
   begin
   TNeoCoreControl(aChild).PropAlign   := TNeoAlign.None;
   TNeoCoreControl(aChild).PropX       := PropWidth + 100;
   TNeoCoreControl(aChild).PropY       := PropHeight + 100;
   TNeoCoreControl(aChild).PropOpacity := 0;
   TNeoCoreControl(aChild).PropVisible := False;
   if (aChild is TNeoClickableWidget) and not Assigned(TNeoClickableWidget(aChild).PropOnClick) and not Assigned(TNeoClickableWidget(aChild).PropOnClickProc) then
      TNeoCoreControl(aChild).PropHitTest := False;
   end;

if FBarHit <> Nil then
   begin
   if not GetChildren.Contains(FBarHit) then
      AddChild(FBarHit);
   FBarHit.BringToFront;
   end;

if FAutoStart and not FRunning and (ShowCount > 0) then
   Start
else if FRunning then
   begin
   CancelCurrentAnimation;
   NormalizeIndices;
   ShowCurrentImmediate;
   if CanAdvance and (FCurrentAnimation = 0) then
      ScheduleAdvance;
   end;
end;

procedure TNeoWidgetShow.RemoveChild(const aChild : TObject);
begin
if aChild is TNeoWidgetShowBarHit then
   begin
   inherited RemoveChild(aChild);
   if aChild = FBarHit then
      FBarHit := Nil;
   Exit;
   end;

if FRunning and (aChild is TNeoCoreControl) then
   CancelCurrentAnimation;

inherited RemoveChild(aChild);

if ShowCount = 0 then
   begin
   Stop;
   Exit;
   end;

if not FRunning then
   Exit;

NormalizeIndices;
ShowCurrentImmediate;
if CanAdvance then
   ScheduleAdvance;
end;

function TNeoWidgetShow.Fade : TNeoWidgetShow;
begin
FTransitionType := wtFade;
Result := Self;
end;

function TNeoWidgetShow.ScrollToLeft : TNeoWidgetShow;
begin
FTransitionType := wtScrollToLeft;
Result := Self;
end;

function TNeoWidgetShow.ScrollToRight : TNeoWidgetShow;
begin
FTransitionType := wtScrollToRight;
Result := Self;
end;

function TNeoWidgetShow.ScrollToTop : TNeoWidgetShow;
begin
FTransitionType := wtScrollToTop;
Result := Self;
end;

function TNeoWidgetShow.ScrollToBottom : TNeoWidgetShow;
begin
FTransitionType := wtScrollToBottom;
Result := Self;
end;

function TNeoWidgetShow.Interval(aMSec : Integer) : TNeoWidgetShow;
begin
FInterval := aMSec;
Result := Self;
end;

function TNeoWidgetShow.AutoStart(aV : Boolean) : TNeoWidgetShow;
begin
FAutoStart := aV;
if FAutoStart and not FRunning and (ShowCount > 0) then
   Start;
Result := Self;
end;

function TNeoWidgetShow.Columns(aCount : Integer) : TNeoWidgetShow;
begin
FColumns := Max(1, aCount);
if FRunning then
   begin
   CancelCurrentAnimation;
   NormalizeIndices;
   ShowCurrentImmediate;
   if CanAdvance then
      ScheduleAdvance;
   end;
Result := Self;
end;

procedure TNeoWidgetShow.Start;
begin
if FRunning then
   Exit;
if ShowCount = 0 then
   Exit;

RestoreBarHit;

FRunning := True;
FActiveChildIndex := 0;
FWindowStart      := 0;
FActivePageIndex  := 0;
ShowCurrentImmediate;
ScheduleAdvance;
end;

procedure TNeoWidgetShow.Stop;
begin
FRunning := False;
CancelCurrentAnimation;
end;

procedure TNeoWidgetShow.OnAnimationFinish;
begin
FLayoutFrame := Nil;
if not FRunning then
   Exit;
FCurrentAnimation := 0;
ShowCurrentImmediate;
ScheduleAdvance;
end;

procedure TNeoWidgetShow.ScheduleAdvance;
begin
if not FRunning then
   Exit;
if not CanAdvance then
   Exit;
if FCurrentAnimation <> 0 then
   Exit;

if UseClassicMode then
   ShowNextClassic
else if IsHorizontalSlide then
   ShowNextWindow
else if IsPagedMode then
   ShowNextPage;
end;

procedure TNeoWidgetShow.ShowNextClassic;
var
   LCurrentChild : TNeoCoreControl;
   LNextChild    : TNeoCoreControl;
   LNextIndex    : Integer;
   LDelay        : Single;
   LDuration     : Single;
   LType         : TNeoWidgetShowTransition;
   LUpdateFrame  : TProc<Single>;
begin
if not FRunning then
   Exit;
if ShowCount <= 1 then
   Exit;

BeginDwell(FActiveChildIndex, False);

LDelay    := FInterval / 1000.0;
LDuration := 0.5;

LCurrentChild := ShowChild(FActiveChildIndex);
LNextIndex    := (FActiveChildIndex + 1) Mod ShowCount;
LNextChild    := ShowChild(LNextIndex);

FActiveChildIndex := LNextIndex;
LNextChild.PropVisible := True;
LType := FTransitionType;

LUpdateFrame :=
   procedure(aV : Single)
   var
      LCurrStartX, LCurrStartY : Single;
      LNextEndX, LNextEndY     : Single;
      LCurrEndX, LCurrEndY     : Single;
      LNextStartX, LNextStartY : Single;
   begin
   PrepareFullLayout(LCurrentChild);
   PrepareFullLayout(LNextChild);

   LCurrStartX := LCurrentChild.PropMargins.Left;
   LCurrStartY := LCurrentChild.PropMargins.Top;
   LNextEndX   := LNextChild.PropMargins.Left;
   LNextEndY   := LNextChild.PropMargins.Top;

   if LType = wtFade then
      begin
      LCurrentChild.PropOpacity := 1 - aV;
      LNextChild.PropOpacity    := aV;
      LCurrentChild.PropX := LCurrStartX;
      LCurrentChild.PropY := LCurrStartY;
      LNextChild.PropX    := LNextEndX;
      LNextChild.PropY    := LNextEndY;
      end
   else
      begin
      case LType of
         wtScrollToLeft:
            begin
            LCurrEndX   := -LCurrentChild.PropWidth - LCurrentChild.PropMargins.Right;
            LCurrEndY   := LCurrStartY;
            LNextStartX := PropWidth;
            LNextStartY := LNextEndY;
            end;
         wtScrollToRight:
            begin
            LCurrEndX   := PropWidth;
            LCurrEndY   := LCurrStartY;
            LNextStartX := -LNextChild.PropWidth - LNextChild.PropMargins.Left;
            LNextStartY := LNextEndY;
            end;
         wtScrollToTop:
            begin
            LCurrEndX   := LCurrStartX;
            LCurrEndY   := -LCurrentChild.PropHeight - LCurrentChild.PropMargins.Bottom;
            LNextStartX := LNextEndX;
            LNextStartY := PropHeight;
            end;
         wtScrollToBottom:
            begin
            LCurrEndX   := LCurrStartX;
            LCurrEndY   := PropHeight;
            LNextStartX := LNextEndX;
            LNextStartY := -LNextChild.PropHeight - LNextChild.PropMargins.Top;
            end;
      else
         begin
         LCurrEndX   := LCurrStartX;
         LCurrEndY   := LCurrStartY;
         LNextStartX := LNextEndX;
         LNextStartY := LNextEndY;
         end;
      end;
      LCurrentChild.PropX := LCurrStartX + ((LCurrEndX - LCurrStartX) * aV);
      LCurrentChild.PropY := LCurrStartY + ((LCurrEndY - LCurrStartY) * aV);
      LNextChild.PropX    := LNextStartX + ((LNextEndX - LNextStartX) * aV);
      LNextChild.PropY    := LNextStartY + ((LNextEndY - LNextStartY) * aV);
      LNextChild.PropOpacity := 1;
      end;
   end;

LUpdateFrame(0.0);
FLayoutFrame := LUpdateFrame;
FLayoutValue := 0;

FCurrentAnimation := TNeoAnimator.Setup
   .StartDelay(LDelay)
   .Duration(LDuration)
   .StartFrom(0.0)
   .FinishAt(1.0)
   .AnimateFloat(
      procedure(aIt : Integer; aV : Single)
      begin
      ApplyLayoutValue(aV);
      end)
   .OnFinish(
      procedure
      begin
      HideChildOutside(LCurrentChild);
      OnAnimationFinish;
      end)
   .Start;
end;

procedure TNeoWidgetShow.ShowNextWindow;
var
   LOldStart, LNewStart, LCount, I : Integer;
   LOldIndices, LNewIndices, LUnion : TArray<Integer>;
   LOldSlots, LNewSlots : Integer;
   LDelay, LDuration : Single;
   LType : TNeoWidgetShowTransition;
   LUpdateFrame : TProc<Single>;
   LSeen : TArray<Boolean>;
begin
if not FRunning then
   Exit;
LCount := ShowCount;
if LCount <= 1 then
   Exit;

LOldStart := FWindowStart;
BeginDwell(LOldStart, False);
if FTransitionType = wtScrollToLeft then
   LNewStart := (LOldStart + 1) Mod LCount
else
   LNewStart := (LOldStart - 1 + LCount) Mod LCount;

GetWindowIndices(LOldStart, LOldIndices);
GetWindowIndices(LNewStart, LNewIndices);
LOldSlots := Length(LOldIndices);
LNewSlots := Length(LNewIndices);

SetLength(LSeen, LCount);
SetLength(LUnion, 0);
for I := 0 to High(LOldIndices) do
   if not LSeen[LOldIndices[I]] then
      begin
      LSeen[LOldIndices[I]] := True;
      LUnion := LUnion + [LOldIndices[I]];
      end;
for I := 0 to High(LNewIndices) do
   if not LSeen[LNewIndices[I]] then
      begin
      LSeen[LNewIndices[I]] := True;
      LUnion := LUnion + [LNewIndices[I]];
      end;

FWindowStart := LNewStart;
LType        := FTransitionType;
LDelay       := FInterval / 1000.0;
LDuration    := 0.5;

for I := 0 to High(LUnion) do
   begin
   ShowChild(LUnion[I]).PropVisible := True;
   ShowChild(LUnion[I]).PropOpacity := 1;
   end;

LUpdateFrame :=
   procedure(aV : Single)
   var
      J, LChildIdx, LOldSlot, LNewSlot : Integer;
      LChild : TNeoCoreControl;
      LSlotW, LStartX, LEndX, LYpos : Single;
   begin
   for J := 0 to High(LUnion) do
      begin
      LChildIdx := LUnion[J];
      LChild    := ShowChild(LChildIdx);
      LOldSlot  := SlotOfIndex(LChildIdx, LOldIndices);
      LNewSlot  := SlotOfIndex(LChildIdx, LNewIndices);

      if LNewSlot >= 0 then
         LayoutSlot(LChild, LNewSlot, LNewSlots)
      else if LOldSlot >= 0 then
         LayoutSlot(LChild, LOldSlot, LOldSlots)
      else
         PrepareFullLayout(LChild);

      LYpos := LChild.PropMargins.Top;

      if (LOldSlot >= 0) and (LNewSlot >= 0) then
         begin
         LStartX := LOldSlot * (PropWidth / Max(LOldSlots, 1)) + LChild.PropMargins.Left;
         LEndX   := LNewSlot * (PropWidth / Max(LNewSlots, 1)) + LChild.PropMargins.Left;
         LChild.PropWidth := (PropWidth / Max(LNewSlots, 1)) - LChild.PropMargins.Left - LChild.PropMargins.Right;
         LChild.PropX := LStartX + (LEndX - LStartX) * aV;
         LChild.PropY := LYpos;
         LChild.PropOpacity := 1;
         end
      else if (LOldSlot >= 0) and (LNewSlot < 0) then
         begin
         LSlotW  := PropWidth / Max(LOldSlots, 1);
         LStartX := LOldSlot * LSlotW + LChild.PropMargins.Left;
         if LType = wtScrollToLeft then
            LEndX := -LChild.PropWidth - LChild.PropMargins.Right
         else
            LEndX := PropWidth;
         LChild.PropX := LStartX + (LEndX - LStartX) * aV;
         LChild.PropY := LYpos;
         end
      else if (LOldSlot < 0) and (LNewSlot >= 0) then
         begin
         LSlotW := PropWidth / Max(LNewSlots, 1);
         LEndX  := LNewSlot * LSlotW + LChild.PropMargins.Left;
         if LType = wtScrollToLeft then
            LStartX := PropWidth
         else
            LStartX := -LChild.PropWidth - LChild.PropMargins.Left;
         LChild.PropWidth := LSlotW - LChild.PropMargins.Left - LChild.PropMargins.Right;
         LChild.PropX := LStartX + (LEndX - LStartX) * aV;
         LChild.PropY := LYpos;
         LChild.PropOpacity := 1;
         end;
      end;
   end;

LUpdateFrame(0.0);
FLayoutFrame := LUpdateFrame;
FLayoutValue := 0;

FCurrentAnimation := TNeoAnimator.Setup
   .StartDelay(LDelay)
   .Duration(LDuration)
   .StartFrom(0.0)
   .FinishAt(1.0)
   .AnimateFloat(
      procedure(aIt : Integer; aV : Single)
      begin
      ApplyLayoutValue(aV);
      end)
   .OnFinish(
      procedure
      var
         J : Integer;
      begin
      for J := 0 to High(LOldIndices) do
         if SlotOfIndex(LOldIndices[J], LNewIndices) < 0 then
            HideChildOutside(ShowChild(LOldIndices[J]));
      OnAnimationFinish;
      end)
   .Start;
end;

procedure TNeoWidgetShow.ShowNextPage;
var
   LOldPage, LNewPage, I : Integer;
   LOldIndices, LNewIndices, LUnion : TArray<Integer>;
   LOldSlots, LNewSlots : Integer;
   LDelay, LDuration : Single;
   LType : TNeoWidgetShowTransition;
   LUpdateFrame : TProc<Single>;
   LSeen : TArray<Boolean>;
   LCount : Integer;
begin
if not FRunning then
   Exit;
if PageCount <= 1 then
   Exit;

LCount    := ShowCount;
LOldPage  := FActivePageIndex;
BeginDwell(LOldPage, True);
LNewPage  := (LOldPage + 1) Mod PageCount;
GetPageIndices(LOldPage, LOldIndices);
GetPageIndices(LNewPage, LNewIndices);
LOldSlots := Length(LOldIndices);
LNewSlots := Length(LNewIndices);

SetLength(LSeen, LCount);
SetLength(LUnion, 0);
for I := 0 to High(LOldIndices) do
   if not LSeen[LOldIndices[I]] then
      begin
      LSeen[LOldIndices[I]] := True;
      LUnion := LUnion + [LOldIndices[I]];
      end;
for I := 0 to High(LNewIndices) do
   if not LSeen[LNewIndices[I]] then
      begin
      LSeen[LNewIndices[I]] := True;
      LUnion := LUnion + [LNewIndices[I]];
      end;

FActivePageIndex := LNewPage;
LType            := FTransitionType;
LDelay           := FInterval / 1000.0;
LDuration        := 0.5;

for I := 0 to High(LUnion) do
   begin
   ShowChild(LUnion[I]).PropVisible := True;
   ShowChild(LUnion[I]).PropOpacity := 1;
   end;

LUpdateFrame :=
   procedure(aV : Single)
   var
      J, LChildIdx, LOldSlot, LNewSlot : Integer;
      LChild : TNeoCoreControl;
      LStartY, LEndY : Single;
   begin
   for J := 0 to High(LUnion) do
      begin
      LChildIdx := LUnion[J];
      LChild    := ShowChild(LChildIdx);
      LOldSlot  := SlotOfIndex(LChildIdx, LOldIndices);
      LNewSlot  := SlotOfIndex(LChildIdx, LNewIndices);

      if LNewSlot >= 0 then
         LayoutSlot(LChild, LNewSlot, LNewSlots)
      else if LOldSlot >= 0 then
         LayoutSlot(LChild, LOldSlot, LOldSlots);

      if LType = wtFade then
         begin
         if (LOldSlot >= 0) and (LNewSlot < 0) then
            begin
            LayoutSlot(LChild, LOldSlot, LOldSlots);
            LChild.PropOpacity := 1 - aV;
            end
         else if (LOldSlot < 0) and (LNewSlot >= 0) then
            begin
            LayoutSlot(LChild, LNewSlot, LNewSlots);
            LChild.PropOpacity := aV;
            end
         else
            LChild.PropOpacity := 1;
         end
      else
         begin
         if (LOldSlot >= 0) and (LNewSlot < 0) then
            begin
            LayoutSlot(LChild, LOldSlot, LOldSlots);
            LStartY := LChild.PropY;
            if LType = wtScrollToTop then
               LEndY := -LChild.PropHeight - LChild.PropMargins.Bottom
            else
               LEndY := PropHeight;
            LChild.PropY := LStartY + (LEndY - LStartY) * aV;
            LChild.PropOpacity := 1;
            end
         else if (LOldSlot < 0) and (LNewSlot >= 0) then
            begin
            LayoutSlot(LChild, LNewSlot, LNewSlots);
            LEndY := LChild.PropY;
            if LType = wtScrollToTop then
               LStartY := PropHeight
            else
               LStartY := -LChild.PropHeight - LChild.PropMargins.Top;
            LChild.PropY := LStartY + (LEndY - LStartY) * aV;
            LChild.PropOpacity := 1;
            end;
         end;
      end;
   end;

LUpdateFrame(0.0);
FLayoutFrame := LUpdateFrame;
FLayoutValue := 0;

FCurrentAnimation := TNeoAnimator.Setup
   .StartDelay(LDelay)
   .Duration(LDuration)
   .StartFrom(0.0)
   .FinishAt(1.0)
   .AnimateFloat(
      procedure(aIt : Integer; aV : Single)
      begin
      ApplyLayoutValue(aV);
      end)
   .OnFinish(
      procedure
      var
         J : Integer;
      begin
      for J := 0 to High(LOldIndices) do
         if SlotOfIndex(LOldIndices[J], LNewIndices) < 0 then
            HideChildOutside(ShowChild(LOldIndices[J]));
      OnAnimationFinish;
      end)
   .Start;
end;

function TNeoWidgetShow.ShowCount : Integer;
var
   LChild : TNeoCoreControl;
begin
Result := 0;
for LChild in GetChildren do
   if not (LChild is TNeoWidgetShowBarHit) then
      Inc(Result);
end;

function TNeoWidgetShow.ShowChild(const aIndex : Integer) : TNeoCoreControl;
var
   LChild : TNeoCoreControl;
   LIndex : Integer;
begin
Result := Nil;
LIndex := 0;
for LChild in GetChildren do
   begin
   if LChild is TNeoWidgetShowBarHit then Continue;
   if LIndex = aIndex then
      Exit(LChild);
   Inc(LIndex);
   end;
end;

procedure TNeoWidgetShow.CancelProgress;
begin
if FProgressAni > 0 then
   begin
   TNeoAnimator.CancelAnimation(FProgressAni);
   FProgressAni := 0;
   end;
end;

procedure TNeoWidgetShow.BeginDwell(const aIndex : Integer; const aIsPage : Boolean);
var
   LDuration : Single;
begin
CancelProgress;
FDwellIndex  := aIndex;
FDwellIsPage := aIsPage;
FProgressValue := 0;
if not FProgressEnabled then Exit;
InvalidateControl;
if FInterval <= 0 then
   begin
   FProgressValue := 1;
   Exit;
   end;
LDuration := FInterval / 1000;
FProgressAni := TNeoAnimator.Setup
   .Duration(LDuration)
   .StartFrom(0)
   .FinishAt(1)
   .AnimateFloat(
      procedure(aIt : Integer; aV : Single)
      begin
      if IsDestroying then Exit;
      FProgressValue := aV;
      InvalidateControl;
      end)
   .Start;
end;

function TNeoWidgetShow.SegmentAmount(const aIndex : Integer) : Single;
var
   LPage : Integer;
begin
Result := 0;
if (not FProgressEnabled) or (FDwellIndex < 0) then Exit;
if FDwellIsPage then
   begin
   LPage := aIndex div Max(1, FColumns);
   if LPage < FDwellIndex then Exit(1);
   if LPage = FDwellIndex then Exit(FProgressValue);
   Exit;
   end;
if FTransitionType = wtScrollToRight then
   begin
   if aIndex > FDwellIndex then Exit(1);
   if aIndex = FDwellIndex then Exit(FProgressValue);
   Exit;
   end;
if aIndex < FDwellIndex then Exit(1);
if aIndex = FDwellIndex then Exit(FProgressValue);
end;

function TNeoWidgetShow.SegmentAt(const aX : Single) : Integer;
var
   LCount     : Integer;
   LInner     : Single;
   LSegW      : Single;
   LRelativeX : Single;
begin
Result := -1;
if not FProgressEnabled then Exit;
LCount := ShowCount;
if LCount <= 0 then Exit;
LInner := PropWidth - (FProgressMargin * 2);
if LInner <= 0 then Exit;

if aX <= FProgressMargin then
   Exit(0);
if aX >= PropWidth - FProgressMargin then
   Exit(LCount - 1);

LRelativeX := aX - FProgressMargin;
LSegW      := LInner / LCount;
Result     := Min(LCount - 1, Max(0, Trunc(LRelativeX / LSegW)));
end;

procedure TNeoWidgetShow.GoToSegment(const aIndex : Integer);
begin
if (aIndex < 0) or (aIndex >= ShowCount) then Exit;
CancelCurrentAnimation;
if UseClassicMode then
   FActiveChildIndex := aIndex
else if IsHorizontalSlide then
   FWindowStart := aIndex
else
   FActivePageIndex := aIndex div Max(1, FColumns);
NormalizeIndices;
ShowCurrentImmediate;
if FRunning and CanAdvance then
   ScheduleAdvance
else
   begin
   FProgressValue := 0;
   FDwellIsPage := (not UseClassicMode) and IsPagedMode;
   if FDwellIsPage then
      FDwellIndex := FActivePageIndex
   else if IsHorizontalSlide then
      FDwellIndex := FWindowStart
   else
      FDwellIndex := FActiveChildIndex;
   InvalidateControl;
   end;
end;

procedure TNeoWidgetShow.SyncBarHit;
var
   LHit : TNeoClickableWidget;
begin
if FProgressEnabled and FProgressAllowClick then
   begin
   if FBarHit = Nil then
      begin
      FBarHit := TNeoWidgetShowBarHit.Create;
      TNeoWidgetShowBarHit(FBarHit).Bind(Self);
      AddChild(FBarHit);
      end
   else
      LayoutBarHit;
   end
else if FBarHit <> Nil then
   begin
   LHit := FBarHit;
   FBarHit := Nil;
   RemoveChild(LHit);
   LHit.Free;
   end;
end;

procedure TNeoWidgetShow.LayoutBarHit;
var
   LTop, LHeight : Single;
begin
if FBarHit = Nil then Exit;
if FProgressTop then
   LTop := FProgressMargin - cNeoShowHitPad
else
   LTop := PropHeight - FProgressMargin - cNeoShowBarH - cNeoShowHitPad;
if LTop < 0 then
   LTop := 0;
LHeight := cNeoShowBarH + (cNeoShowHitPad * 2);
if LTop + LHeight > PropHeight then
   LHeight := Max(1, PropHeight - LTop);
FBarHit.PropAlign := TNeoAlign.None;
FBarHit.SetBounds(RectF(0, LTop, PropWidth, LTop + LHeight));
FBarHit.PropVisible := True;
FBarHit.PropHitTest := True;
FBarHit.BringToFront;
end;

procedure TNeoWidgetShow.PaintProgressBar(const aCanvas : ISkCanvas);
var
   LCount, I : Integer;
   LInner, LSegW, LX, LY, LFill : Single;
   LPaint : ISkPaint;
   LRect  : TRectF;
begin
if not FProgressEnabled then Exit;
LCount := ShowCount;
if LCount <= 0 then Exit;
LInner := PropWidth - (FProgressMargin * 2) - (cNeoShowBarGap * Max(0, LCount - 1));
if LInner <= 0 then Exit;
LSegW := LInner / LCount;
if FProgressTop then
   LY := FProgressMargin
else
   LY := PropHeight - FProgressMargin - cNeoShowBarH;
LPaint := FDrawPaint;
LPaint.AntiAlias := True;
for I := 0 to LCount - 1 do
   begin
   LX := FProgressMargin + (I * (LSegW + cNeoShowBarGap));
   LRect := RectF(LX, LY, LX + LSegW, LY + cNeoShowBarH);
   LPaint.Color := FProgressBg;
   aCanvas.DrawRoundRect(LRect, cNeoShowBarH / 2, cNeoShowBarH / 2, LPaint);
   LFill := SegmentAmount(I);
   if LFill > 0 then
      begin
      LRect.Right := LRect.Left + (LSegW * LFill);
      if LRect.Width > 0.5 then
         begin
         LPaint.Color := FProgressFg;
         aCanvas.DrawRoundRect(LRect, cNeoShowBarH / 2, cNeoShowBarH / 2, LPaint);
         end;
      end;
   end;
end;

procedure TNeoWidgetShow.Paint(const aCanvas : ISkCanvas);
begin
inherited Paint(aCanvas);
PaintProgressBar(aCanvas);
end;

function TNeoWidgetShow.ProgressBar : TNeoWidgetShowProgress;
begin
FProgressEnabled := True;
Result := TNeoWidgetShowProgress.Create(Self);
end;

constructor TNeoWidgetShowProgress.Create(aOwner : TNeoWidgetShow);
begin
inherited Create;
FOwner := aOwner;
end;

function TNeoWidgetShowProgress.Top : TNeoWidgetShowProgress;
begin
FOwner.FProgressTop := True;
FOwner.LayoutBarHit;
FOwner.InvalidateControl;
Result := Self;
end;

function TNeoWidgetShowProgress.Bottom : TNeoWidgetShowProgress;
begin
FOwner.FProgressTop := False;
FOwner.LayoutBarHit;
FOwner.InvalidateControl;
Result := Self;
end;

function TNeoWidgetShowProgress.Margins(aValue : Single) : TNeoWidgetShowProgress;
begin
FOwner.FProgressMargin := Max(0, aValue);
FOwner.LayoutBarHit;
FOwner.InvalidateControl;
Result := Self;
end;

function TNeoWidgetShowProgress.BackgroundColor(aValue : TAlphaColor) : TNeoWidgetShowProgress;
begin
FOwner.FProgressBg := aValue;
FOwner.InvalidateControl;
Result := Self;
end;

function TNeoWidgetShowProgress.ForegroundColor(aValue : TAlphaColor) : TNeoWidgetShowProgress;
begin
FOwner.FProgressFg := aValue;
FOwner.InvalidateControl;
Result := Self;
end;

function TNeoWidgetShowProgress.AllowClick : TNeoWidgetShowProgress;
begin
FOwner.FProgressAllowClick := True;
FOwner.SyncBarHit;
Result := Self;
end;

function TNeoWidgetShowProgress.Done : TNeoWidgetShow;
begin
FOwner.SyncBarHit;
FOwner.LayoutBarHit;
FOwner.InvalidateControl;
Result := FOwner;
Free;
end;

end.
