unit NeoUI.DataCardHorizontalList;

interface

uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   System.Generics.Collections, System.Hash, System.Math.Vectors,
   System.Skia,
   FMX.Skia,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.Widgetbase,
   NeoUI.Layouts,
   NeoUI.DataCard,
   NeoUI.Card,
   NeoUI.Interfaces,
   NeoUI.TouchManager,
   NeoUI.PhysicalInertia,
   NeoUI.LoadingIndicator,
   NeoUI.ScrollBar,
   NeoUI.Theme,
   NeoUI.CoreShape;

type
   TNeoItemStampCache = Record
      Picture : ISkPicture;
      Key     : UInt64;
   End;

   TNeoDataCardHorizontalList = Class;

   INeoDSLDataCardHorizontalList = interface
      ['{C0E10024-5A10-4E21-9B01-000000000024}']
      Function ItemHeight(Const aValue : Single) : TNeoDataCardHorizontalList;
      Function Spacing(Const aValue : Single) : TNeoDataCardHorizontalList;
      Function LeftMargin(Const aValue : Single) : TNeoDataCardHorizontalList;
      Function RightMargin(Const aValue : Single) : TNeoDataCardHorizontalList;
      Function StickyHeaders(Const aValue : Boolean) : TNeoDataCardHorizontalList;
      Function Loading(Const aValue : Boolean) : TNeoDataCardHorizontalList;
      Function LoadingColor(Const aValue : TAlphaColor) : TNeoDataCardHorizontalList;
      Function PullTop(Const aValue : Boolean = True) : TNeoDataCardHorizontalList;
      Function PullBottom(Const aValue : Boolean = True) : TNeoDataCardHorizontalList;
      Function InertialFriction(Const aValue : Single) : TNeoDataCardHorizontalList;
      Function SelectionNone : TNeoDataCardHorizontalList;
      Function SelectionUnic : TNeoDataCardHorizontalList;
      Function SelectionMulti : TNeoDataCardHorizontalList;
   End;

   TNeoDataCardHorizontalList = Class(TNeoWidget, INeoPhysicalInertiaListener, INeoTouch, INeoTouchAxis, INeoCardHost, INeoScrollHost, INeoScrollBarConfigurable, INeoScrollChain, INeoDSLDataCardHorizontalList)
   Strict Private
      FTemplates      : TObjectDictionary<String, TNeoDataCard>;
      FItems          : TList<TNeoDataItemRecord>;
      FItemsShow      : TList<Integer>;
      FCardWidgets    : TList<TNeoCard>;
      FVisibleCards   : TList<TNeoCard>;
      FSearchQuery    : String;
      FUpdateCount    : Integer;
      FSelectionMode  : TNeoSelectionMode;
      FSlideIndex     : Integer;
      FStickyIndex    : Integer;
      FSnapAniID      : Integer;
      FScrollAniID    : Integer;
      FSpacing        : Single;
      FLeftMargin      : Single;
      FRightMargin   : Single;
      FItemHeight     : Single;
      FScrollPosX     : Single;
      FContentExtent  : Single;
      FSlideOffset    : Single;
      FStickyOffset   : Single;
      FFriction       : Single;
      FIsLoading      : Boolean;
      FStickyHeaders  : Boolean;
      FIsSliding      : Boolean;
      FIsScrolling    : Boolean;
      FPullTop        : Boolean;
      FPullBottom     : Boolean;
      FInPullTop      : Boolean;
      FInPullBottom   : Boolean;
      FLayoutDirty    : Boolean;
      FLayoutQueued   : Boolean;
      FInLayoutUpdate : Boolean;
      FLoader         : TNeoLoadingIndicator;
      FOnCardClick    : TProc<TNeoDataItemRecord>;
      FOnCardTemplate : TProc<TNeoDataCard>;
      FOnCalculateCard: TProc<TNeoCard>;
      FOnPullTop      : TProc<TNeoDataCardHorizontalList>;
      FOnPullBottom   : TProc<TNeoDataCardHorizontalList>;
      FOnSelected     : TNotifyEvent;
      FOnSelectedAnon : TProc<TObject>;
      FSelectionEnumIndex : Integer;
      FInertia        : TNeoPhysicalInertia;
      FDownPos        : TPointF;
      FLastPos        : TPointF;
      FScrollBarKind       : TNeoScrollBarKind;
      FScrollBar           : TNeoScrollBar;
      FScrollBarInset      : Boolean;
      FScrollBarAutoHide   : Boolean;
      FScrollBarPresentTime: Single;
      FScrollBarCaptured   : Boolean;
      FScrollBarPending    : Boolean;
      FScrollBarBuilder    : TNeoScrollBarBuilder<TNeoDataCardHorizontalList>;
      FStampCaches         : TArray<TNeoItemStampCache>;
      FStampContentWidth   : Single;
      FForceBreakNext      : Boolean;
      FMaxItemWidth       : Single;
      Procedure ClearStampCaches;
      Procedure EnsureStampCacheCapacity(Const aRealIdx : Integer);
      Function  StampRasterScale : Single;
      Function  BuildStampKey(Const aItem : TNeoDataItemRecord; Const aWidth : Single) : UInt64;
      Function  TryDrawStampCache(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aRealIdx : Integer; Const aKey : UInt64) : Boolean;
      Procedure PaintDataItemStamp(Const aCanvas : ISkCanvas; aCard : TNeoDataCard; Var aItem : TNeoDataItemRecord; Const aRealIdx : Integer; Const aRect : TRectF; Const aItemWidth : Single; Const aAllowCache : Boolean);
      Procedure SetScrollPosX(Const aValue : Single);
      Procedure AnimateOffset(Const aTarget : Single);
      Procedure OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
      Procedure OnPhysicalInertiaStopped;
      Procedure OnTemplateInvalidate(Sender : TObject);
      Procedure OnTemplateImageLoaded(Const aImagePath : String);
      Function  FindFirstVisibleItem(Const aVisibleY : Single) : Integer;
      Procedure CheckOverscroll;
      Function  TouchControl : TNeoTouchControl; Overload;
      Function  CanHandleDrag(Const aDx, aDy : Single) : Boolean;
      Procedure MouseEvent   (aType : TNeoTouchType; aX, aY : Single);
      Procedure RenderList(Const aCanvas : ISkCanvas);
      Function  GetItemIndexAt(Const aX, aY : Single) : Integer;
      Procedure UpdateLayout;
      Procedure ScheduleLayout;
      Function  TrySyncItemHeight(Const aRealIdx : Integer; Var aItem : TNeoDataItemRecord; aCard : TNeoDataCard; Const aWidth : Single) : Boolean;
      Procedure CancelPullAnimations;
      Function  ResolveSlotColumns(Const aItem : TNeoDataItemRecord) : Integer;
      Function  ResolveSlotHeight (Const aItem : TNeoDataItemRecord) : Single;
      Function  ResolveSlotType   (Const aItem : TNeoDataItemRecord) : TNeoDataCardType;
      Function  ResolveSlotSelectable(Const aItem : TNeoDataItemRecord) : Boolean;
      Function  CalcItemRect(Const aVisibleIndex : Integer; Const aItem : TNeoDataItemRecord; Const aApplySticky : Boolean = True) : TRectF;
      Function  MatchSearchWords(Const aText : String; Const aWords : TArray<String>) : Boolean;
      Procedure SyncLiveCards;
      Procedure NotifyCardClick(aCard: TObject);
      Procedure NotifyCardLayout(aCard: TObject);
      Procedure ApplyItemSelection(Const aRealIdx : Integer; Const aSelectable : Boolean);
      Procedure PrefetchListImages;
      Procedure DetachCardIfUnused(aCard : TNeoCard);
      Procedure EnsureScrollBar;
      Procedure DestroyScrollBar;
      Procedure SyncScrollBar;
      Procedure ApplyScrollBar(Const aKind : TNeoScrollBarKind;
         Const aInset, aAutoHide : Boolean; Const aPresentTime : Single);
      Function  GetBandHeight : Single;
      Function  GetScrollPos : Single;
      Function  GetContentHeight : Single;
      Function  GetViewportHeight : Single;
      Procedure SetScrollPos(const aValue : Single);
      Procedure InvalidateHost;
      Function  GetMaxScrollPos : Single;
      Procedure ScrollToPos(Const aTarget : Single; Const aAnimate : Boolean = False);
      { INeoScrollChain }
      Function  CanAcceptChainedScroll : Boolean;
      Procedure ApplyChainedScrollDelta(Const aDeltaY : Single);
      Procedure ApplyChainedFling(Const aVelocityY : Single);
      Procedure StopChainedScroll;
   private
      procedure TestListPull;
   Protected
      Procedure Resize; Override;
      Procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
      Procedure MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
      Procedure MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
      Procedure PaintMidground (Const aCanvas : ISkCanvas); Override;
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure Paint(Const aCanvas : ISkCanvas); Override;
      Function Role : TNeoRoleBuilder<TNeoDataCardHorizontalList>; Overload;
      Function Panel : TNeoPanelKindBuilder<TNeoDataCardHorizontalList>;

      Function RegisterTemplate(Const aName : String; Const aCard : TNeoDataCard)              : TNeoDataCardHorizontalList;
      Function BeginUpdate                                              : TNeoDataCardHorizontalList;
      Function EndUpdate                                                : TNeoDataCardHorizontalList;
      Function AddData         (Const aData : TArray<String>)                                 : TNeoDataCardHorizontalList; Overload;
      Function AddData         (Const aTemplateName : String; Const aValues : TArray<String>) : TNeoDataCardHorizontalList; Overload;
      Function AddCard         (Const aCard : TNeoCard)                                       : TNeoDataCardHorizontalList; Overload;
      Function AddCard         (Const aCardName : String)                                     : TNeoDataCardHorizontalList; Overload;
      Function BreakLine                                                                      : TNeoDataCardHorizontalList;
      Function TagInteger      (Const aValue : Integer)                                       : TNeoDataCardHorizontalList;
      Function TagFloat        (Const aValue : Single)                                        : TNeoDataCardHorizontalList;
      Function TagObject       (Const aValue : TObject)                                       : TNeoDataCardHorizontalList;
      Function TagString       (Const aValue : String)                                        : TNeoDataCardHorizontalList;
      Function Clear                                                                          : TNeoDataCardHorizontalList;
      Function Template        (Const aName : String = '')                                    : TNeoDataCard;
      Function ItemHeight      (Const aValue : Single)                                        : TNeoDataCardHorizontalList;
      Function Spacing         (Const aValue : Single)                                        : TNeoDataCardHorizontalList;
      Function LeftMargin       (Const aValue : Single)                                        : TNeoDataCardHorizontalList;
      Function RightMargin    (Const aValue : Single)                                        : TNeoDataCardHorizontalList;
      Function StickyHeaders   (Const aValue : Boolean)                                       : TNeoDataCardHorizontalList;
      Function Loading         (Const aValue : Boolean)                                       : TNeoDataCardHorizontalList;
      Function LoadingColor    (Const aValue : TAlphaColor)                                   : TNeoDataCardHorizontalList;
      Function PullTop         (Const aValue : Boolean = True)                                : TNeoDataCardHorizontalList;
      Function PullBottom      (Const aValue : Boolean = True)                                : TNeoDataCardHorizontalList;
      Function StartPull       (Const aTop   : Boolean = True)                                : TNeoDataCardHorizontalList;
      Function StopPull                                                                       : TNeoDataCardHorizontalList;
      Function OnPullTop       (Const aProc  : TProc<TNeoDataCardHorizontalList>)                       : TNeoDataCardHorizontalList;
      Function OnPullBottom    (Const aProc  : TProc<TNeoDataCardHorizontalList>)                       : TNeoDataCardHorizontalList;
      Function OnCardClick     (Const aProc  : TProc<TNeoDataItemRecord>)                     : TNeoDataCardHorizontalList;
      Function OnCardTemplate  (Const aProc  : TProc<TNeoDataCard>)                           : TNeoDataCardHorizontalList;
      Function OnCalculateCard (Const aProc  : TProc<TNeoCard>)                               : TNeoDataCardHorizontalList;
      Function InertialFriction(Const aValue : Single)                                        : TNeoDataCardHorizontalList;
      Function ScrollBar                                                                      : TNeoScrollBarBuilder<TNeoDataCardHorizontalList>;
      Function ScrollToTop   (Const aAnimate : Boolean = False)                               : TNeoDataCardHorizontalList;
      Function ScrollToEnd   (Const aAnimate : Boolean = False)                               : TNeoDataCardHorizontalList;
      Function ScrollTo      (Const aPos : Single; Const aAnimate : Boolean = False)          : TNeoDataCardHorizontalList;
      Function SelectionNone                                                                  : TNeoDataCardHorizontalList;
      Function SelectionUnic                                                                  : TNeoDataCardHorizontalList;
      Function SelectionMulti                                                                 : TNeoDataCardHorizontalList;
      Function SelectAll                                                                      : TNeoDataCardHorizontalList;
      Function ClearSelections                                                                : TNeoDataCardHorizontalList;
      Function SetSelected(Const aIndex : Integer; Const aSelected : Boolean)                 : TNeoDataCardHorizontalList;
      Function GetSelected(Const aIndex : Integer)                                            : Boolean;
      Function Search(Const aQuery : String)                                                  : TNeoDataCardHorizontalList;
      Procedure ApplySearch;
      Function Count         : Integer;
      Function SelectedCount : Integer;
      Function FirstSelection                                                                 : TNeoDataItemRecord;
      Function NextSelection                                                                  : TNeoDataItemRecord;
      Function ItemAt(Const aIndex : Integer) : TNeoDataItemRecord;
      Function GetItem(Const aIndex : Integer) : TNeoDataItemRecord;
      Function RemoveItem(Const aIndex : Integer)                                             : TNeoDataCardHorizontalList;
      Procedure RestorePosition;
      Procedure RequestLayoutUpdate;

      Function OnSelected(Const aEvent : TNotifyEvent)                                        : TNeoDataCardHorizontalList; Overload;
      Function OnSelected(Const aEvent : TProc<TObject>)                                      : TNeoDataCardHorizontalList; Overload;

      Property PropItems    : TList<TNeoDataItemRecord> Read FItems;
      Property PropOnSelect : TNotifyEvent              Read FOnSelected Write FOnSelected;
   End;

   TNeoDataCardAccessor = Class(TNeoDataCard);


implementation


uses
   NeoUI.Ani,
   NeoUI.Widget;

function TNeoDataCardHorizontalList.ItemAt(const aIndex: Integer): TNeoDataItemRecord;
begin
if (aIndex >= 0) and (aIndex < FItems.Count) then
   begin
   Result := FItems[aIndex];
   Result.ItemIndex := aIndex;
   end
else
   Result := TNeoDataItemRecord.NilItem;
end;

{ TNeoDataCardHorizontalList }

Constructor TNeoDataCardHorizontalList.Create;
Begin
FTemplates     := TObjectDictionary<String, TNeoDataCard>.Create([doOwnsValues]);
FItems         := TList<TNeoDataItemRecord>.Create;
FItemsShow     := TList<Integer>.Create;
FCardWidgets   := TList<TNeoCard>.Create;
FVisibleCards  := TList<TNeoCard>.Create;
FSearchQuery   := '';
FSelectionMode := TNeoSelectionMode.smNone;
FSpacing       := 8;
FLeftMargin     := 0;
FRightMargin  := 0;
FItemHeight    := 80;
FFriction      := 2.0;
FScrollPosX    := 0;
FScrollBarKind        := TNeoScrollBarKind.sbNone;
FScrollBar            := Nil;
FScrollBarInset       := False;
FScrollBarAutoHide    := True;
FScrollBarPresentTime := 1.5;
FScrollBarCaptured    := False;
FScrollBarPending     := False;
FScrollBarBuilder     := Nil;
FStampContentWidth    := 0;
FForceBreakNext       := False;
FMaxItemWidth        := 0;
FIsLoading     := False;
FPullTop       := False;
FPullBottom    := False;
FStickyHeaders := False;
FInPullTop     := False;
FInPullBottom  := False;
Inherited;
ClipChildren(True);
ApplyTheme;
FInertia      := TNeoPhysicalInertia.Create(Self);
TouchManager.Subscribe(Self);
RegisterTemplate('', TNeoDataCard.Create);
FSnapAniID    := -1;
FScrollAniID  := -1;
FSlideIndex   := -1;
FStickyIndex          := -1;
FStickyOffset         := 0;
FSelectionEnumIndex   := -1;
FLoader       := TNeoLoadingIndicator.Create;
Child(FLoader);
FLoader
   .IndicatorColor($FF4285F4)
   .Size(80, 80)
   .Visible(False)
   .bringToFront;
End;

Destructor TNeoDataCardHorizontalList.Destroy;
Var
   LCard : TNeoCard;
Begin
CancelPullAnimations;
StopPull;
TouchManager.Unsubscribe(Self);
For LCard In FCardWidgets Do
   LCard.FireScreenExit;
FScrollBarBuilder.Free;
FScrollBarBuilder := Nil;
FScrollBar := Nil;
FLoader   .Free;
FInertia  .Free;
FVisibleCards.Free;
FCardWidgets.Free;
FItemsShow.Free;
FItems    .Free;
FTemplates.Free;
Inherited;
End;

Procedure TNeoDataCardHorizontalList.CancelPullAnimations;
Begin
If FSnapAniID > -1 Then
   Begin
   TNeoAnimator.FreeAnimation(FSnapAniID);
   FSnapAniID := -1;
   End;
If FScrollAniID > -1 Then
   Begin
   TNeoAnimator.FreeAnimation(FScrollAniID);
   FScrollAniID := -1;
   End;
End;

Procedure TNeoDataCardHorizontalList.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
FBgColor := TAlphaColors.White;
End;

Procedure TNeoDataCardHorizontalList.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
If PropUseThemeBackground And (Not FLockFill) Then
   FBgColor := NeoTheme.ActiveRole(FRole).Panels.Primary.Background.Color;
ClearStampCaches;
InvalidateControl;
End;

Function TNeoDataCardHorizontalList.Role : TNeoRoleBuilder<TNeoDataCardHorizontalList>;
Begin
Result := TNeoRoleBuilder<TNeoDataCardHorizontalList>.Create(Self);
End;

Function TNeoDataCardHorizontalList.Panel : TNeoPanelKindBuilder<TNeoDataCardHorizontalList>;
Begin
Result := TNeoPanelKindBuilder<TNeoDataCardHorizontalList>.Create(Self);
End;

Procedure TNeoDataCardHorizontalList.OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
Var
   LDeltaY      : Single;
   LMaxScroll   : Single;
   LResistance  : Single;
Begin
If FScrollAniID > -1 Then Exit; { Prote��o: descarta eventos atrasados se o Animator j� assumiu o eixo. }

LDeltaY := aNewPosition.X - FLastPos.X;
If Abs(LDeltaY) > 0 Then
   Begin
   LMaxScroll  := Max(0, FContentExtent - PropWidth);
   LResistance := 1.0;

   { Se estiver em overscroll, aplica resist�ncia el�stica }
   If (FScrollPosX < 0) Or (FScrollPosX > LMaxScroll) Then
      Begin
      LResistance := 0.5;
      { Se estiver em in�rcia e fora dos limites, aumenta a fric��o para parar r�pido e deixar a mola atuar }
      If Not FIsScrolling Then FInertia.Friction(10.0);
      End
   Else
      Begin
      If Not FIsScrolling Then FInertia.Friction(FFriction);
      End;

   SetScrollPosX(FScrollPosX - (LDeltaY * LResistance));
   
   { Durante a in�rcia (Not FIsScrolling), se atingirmos um limite cr�tico, 
     paramos a in�rcia e iniciamos o retorno imediatamente para evitar o lag. }
   If Not FIsScrolling Then
      Begin
      If (FScrollPosX < -100) Or (FScrollPosX > LMaxScroll + 100) Then
         Begin
         SetScrollPosX(Max(-100, Min(LMaxScroll + 100, FScrollPosX)));
         FInertia.Stop;
         CheckOverscroll;
         End;
      End
   Else
      Begin
      { Limite m�ximo de arraste manual }
      If FScrollPosX < -150 Then SetScrollPosX(-150);
      If FScrollPosX > LMaxScroll + 150 Then SetScrollPosX(LMaxScroll + 150);
      End;
       
   FLastPos := aNewPosition;
   InvalidateControl;
   End;
End;

Procedure TNeoDataCardHorizontalList.OnPhysicalInertiaStopped;
Begin
CheckOverscroll;
End;

Procedure TNeoDataCardHorizontalList.OnTemplateInvalidate(Sender : TObject);
Begin
ClearStampCaches;
InvalidateControl;
End;

Procedure TNeoDataCardHorizontalList.OnTemplateImageLoaded(Const aImagePath : String);
Var
   I         : Integer;
   J         : Integer;
   LItem     : TNeoDataItemRecord;
   LAffected : Boolean;
Begin
If aImagePath.IsEmpty Then Exit;
LAffected := False;
For I := 0 To High(FStampCaches) Do
   Begin
   If FStampCaches[I].Picture = Nil Then Continue;
   If (I < 0) Or (I >= FItems.Count) Then Continue;
   LItem := FItems[I];
   For J := 0 To High(LItem.Values) Do
      If SameText(LItem.Values[J], aImagePath) Then
         Begin
         FStampCaches[I].Picture := Nil;
         FStampCaches[I].Key     := 0;
         LAffected               := True;
         Break;
         End;
   End;
If LAffected Then
   InvalidateControl;
End;

Procedure TNeoDataCardHorizontalList.CheckOverscroll;
Var
   LMaxScroll : Single;
   LTarget    : Single;
Begin
LMaxScroll := Max(0, FContentExtent - PropWidth);
LTarget    := FScrollPosX;
If FScrollPosX < 0 Then 
   LTarget := 0
Else 
   If FScrollPosX > LMaxScroll Then 
      LTarget := LMaxScroll;
If LTarget <> FScrollPosX Then
   Begin
   If FScrollAniID > -1 Then Exit; { Evita reiniciar a anima��o se j� estiver retornando }
   FInertia.Stop; { Interrompe qualquer movimento f�sico antes de animar o retorno }
   FScrollAniID := TNeoAnimator.Setup
      .Duration(0.3)
      .Interpolation.Quintic
      .AniType.EaseOut
      .StartFrom(FScrollPosX)
      .FinishAt(LTarget)
      .AnimateFloat(
         Procedure(aID : Integer; aValue : Single)
         Begin
         SetScrollPosX(aValue);
         InvalidateControl;
         End)
      .OnFinish(
         Procedure
         Begin
         FScrollAniID := -1;
         End)
      .Start;
   End;
End;

Function TNeoDataCardHorizontalList.TouchControl : TNeoTouchControl;
Begin
Result := TNeoTouchControl.tcScroll;
End;

Function TNeoDataCardHorizontalList.CanHandleDrag(Const aDx, aDy : Single) : Boolean;
Begin
Result := Abs(aDx) >= (Abs(aDy) * 0.8);
End;

Function TNeoDataCardHorizontalList.RegisterTemplate(Const aName : String; Const aCard : TNeoDataCard) : TNeoDataCardHorizontalList;
Begin
Result := Self;
If Assigned(aCard) Then
   Begin
   aCard.PropName      := aName;
   aCard.OnInvalidate  := OnTemplateInvalidate;
   aCard.OnImageLoaded := OnTemplateImageLoaded;
   FTemplates.AddOrSetValue(aName, aCard);
   End;
End;

Function TNeoDataCardHorizontalList.AddData(Const aData : TArray<String>) : TNeoDataCardHorizontalList;
Begin
Result := AddData('', aData);
End;

Function TNeoDataCardHorizontalList.AddData(Const aTemplateName : String; Const aValues : TArray<String>) : TNeoDataCardHorizontalList;
Var
   LItem : TNeoDataItemRecord;
Begin
Result := Self;
LItem := TNeoDataItemRecord.NilItem;
LItem.TemplateName := aTemplateName;
LItem.Values       := aValues;
LItem.ForceBreak   := FForceBreakNext;
FForceBreakNext    := False;
FItems.Add(LItem);

If FUpdateCount = 0 Then
   ApplySearch;
End;

Function TNeoDataCardHorizontalList.AddCard(Const aCard : TNeoCard) : TNeoDataCardHorizontalList;
Var
   LItem : TNeoDataItemRecord;
Begin
Result := Self;
If Not Assigned(aCard) Then Exit;

LItem := TNeoDataItemRecord.NilItem;
LItem.Kind       := TNeoListItemKind.likCard;
LItem.CardWidget := aCard;
LItem.ForceBreak := FForceBreakNext;
FForceBreakNext  := False;
FItems.Add(LItem);

If Not FCardWidgets.Contains(aCard) Then
   Begin
   FCardWidgets.Add(aCard);
   Child(aCard);
   aCard.Visible(False);
   aCard.BringToFront;
   { Overlay da Side bar deve ficar acima dos cards vivos (Tree, etc). }
   If Assigned(FScrollBar) Then
      FScrollBar.BringToFront;
   End;

If FUpdateCount = 0 Then
   ApplySearch;
End;

Function TNeoDataCardHorizontalList.AddCard(Const aCardName : String) : TNeoDataCardHorizontalList;
Begin
Result := AddCard(Widget.Card(aCardName));
End;

Function TNeoDataCardHorizontalList.BreakLine : TNeoDataCardHorizontalList;
Begin
Result := Self;
FForceBreakNext := True;
End;

Function TNeoDataCardHorizontalList.ResolveSlotColumns(Const aItem : TNeoDataItemRecord) : Integer;
Begin
Case aItem.Kind Of
   TNeoListItemKind.likCard:
      If aItem.CardWidget Is TNeoCard Then
         Exit(Max(1, TNeoCard(aItem.CardWidget).PropLines));
Else
   If Assigned(Template(aItem.TemplateName)) Then
      Exit(Max(1, Template(aItem.TemplateName).PropLines));
End;
Result := 1;
End;

Function TNeoDataCardHorizontalList.ResolveSlotHeight(Const aItem : TNeoDataItemRecord) : Single;
Begin
{ No eixo horizontal o tamanho principal é a largura do template. }
Case aItem.Kind Of
   TNeoListItemKind.likCard:
      If aItem.CardWidget Is TNeoCard Then
         Exit(Max(1, TNeoCard(aItem.CardWidget).PropWidth));
Else
   If Assigned(Template(aItem.TemplateName)) Then
      Exit(Max(1, Template(aItem.TemplateName).PropWidth));
End;
Result := Max(1, FItemHeight);
End;

Function TNeoDataCardHorizontalList.ResolveSlotType(Const aItem : TNeoDataItemRecord) : TNeoDataCardType;
Begin
Case aItem.Kind Of
   TNeoListItemKind.likCard:
      If aItem.CardWidget Is TNeoCard Then
         Exit(TNeoCard(aItem.CardWidget).PropCardType);
Else
   If Assigned(Template(aItem.TemplateName)) Then
      Exit(Template(aItem.TemplateName).PropCardType);
End;
Result := TNeoDataCardType.ctData;
End;

Function TNeoDataCardHorizontalList.ResolveSlotSelectable(Const aItem : TNeoDataItemRecord) : Boolean;
Begin
Case aItem.Kind Of
   TNeoListItemKind.likCard:
      Result := (aItem.CardWidget Is TNeoCard) And TNeoCard(aItem.CardWidget).PropSelectable;
Else
   Result := Template(aItem.TemplateName).PropSelectable;
End;
End;

Procedure TNeoDataCardHorizontalList.ApplyItemSelection(Const aRealIdx : Integer; Const aSelectable : Boolean);
Var
   I         : Integer;
   LItem     : TNeoDataItemRecord;
   LTempItem : TNeoDataItemRecord;
   LSelect   : Boolean;
Begin
If (FSelectionMode = TNeoSelectionMode.smNone) Or (Not aSelectable) Then Exit;

LItem := FItems[aRealIdx];
If FSelectionMode = TNeoSelectionMode.smSingle Then
   Begin
   LSelect := Not LItem.Selected;
   For I := 0 To FItems.Count - 1 Do
      If FItems[I].Selected Then
         Begin
         LTempItem          := FItems[I];
         LTempItem.Selected := False;
         FItems[I]          := LTempItem;
         End;
   If LSelect Then
      Begin
      LItem.Selected := True;
      FItems[aRealIdx] := LItem;
      End;
   End
Else If FSelectionMode = TNeoSelectionMode.smMulti Then
   Begin
   LItem.Selected := Not LItem.Selected;
   FItems[aRealIdx] := LItem;
   End;

If Assigned(FOnSelected)     Then FOnSelected(Self);
If Assigned(FOnSelectedAnon) Then FOnSelectedAnon(Self);
End;

Function TNeoDataCardHorizontalList.TagInteger(Const aValue : Integer) : TNeoDataCardHorizontalList;
Var
   LIdx  : Integer;
   LItem : TNeoDataItemRecord;
Begin
Result := Self;
LIdx   := FItems.Count - 1;
If LIdx < 0 Then Exit;
LItem              := FItems[LIdx];
LItem.TagInteger   := aValue;
FItems[LIdx]       := LItem;
End;

Function TNeoDataCardHorizontalList.TagFloat(Const aValue : Single) : TNeoDataCardHorizontalList;
Var
   LIdx  : Integer;
   LItem : TNeoDataItemRecord;
Begin
Result := Self;
LIdx   := FItems.Count - 1;
If LIdx < 0 Then Exit;
LItem            := FItems[LIdx];
LItem.TagFloat   := aValue;
FItems[LIdx]     := LItem;
End;

Function TNeoDataCardHorizontalList.TagObject(Const aValue : TObject) : TNeoDataCardHorizontalList;
Var
   LIdx  : Integer;
   LItem : TNeoDataItemRecord;
Begin
Result := Self;
LIdx   := FItems.Count - 1;
If LIdx < 0 Then Exit;
LItem             := FItems[LIdx];
LItem.TagObject   := aValue;
FItems[LIdx]      := LItem;
End;

Function TNeoDataCardHorizontalList.TagString(Const aValue : String) : TNeoDataCardHorizontalList;
Var
   LIdx  : Integer;
   LItem : TNeoDataItemRecord;
Begin
Result := Self;
LIdx   := FItems.Count - 1;
If LIdx < 0 Then Exit;
LItem := FItems[LIdx];
If Length(aValue) > 16 Then
   LItem.TagString := Copy(aValue, 1, 16)
Else
   LItem.TagString := aValue;
FItems[LIdx] := LItem;
End;

Function TNeoDataCardHorizontalList.BeginUpdate : TNeoDataCardHorizontalList;
Begin
Result := Self;
Inc(FUpdateCount);
End;

Function TNeoDataCardHorizontalList.EndUpdate : TNeoDataCardHorizontalList;
Begin
Result := Self;
If FUpdateCount > 0 Then Dec(FUpdateCount);
If FUpdateCount = 0 Then ApplySearch;
End;

Function TNeoDataCardHorizontalList.Clear : TNeoDataCardHorizontalList;
Var
   LCard : TNeoCard;
Begin
Result := Self;
For LCard In FCardWidgets Do
   Begin
   LCard.FireScreenExit;
   LCard.Visible(False);
   If LCard.Parent = Self Then
      RemoveChild(LCard);
   End;
FCardWidgets.Clear;
FVisibleCards.Clear;
FItems.Clear;
FItemsShow.Clear;
FForceBreakNext := False;
FScrollPosX := 0;
ClearStampCaches;
UpdateLayout;
InvalidateControl;
End;

Procedure TNeoDataCardHorizontalList.DetachCardIfUnused(aCard : TNeoCard);
Var
   LItem : TNeoDataItemRecord;
Begin
If Not Assigned(aCard) Then Exit;
For LItem In FItems Do
   If (LItem.Kind = TNeoListItemKind.likCard) And (LItem.CardWidget = aCard) Then
      Exit;

aCard.FireScreenExit;
aCard.Visible(False);
If aCard.Parent = Self Then
   RemoveChild(aCard);
FCardWidgets.Remove(aCard);
FVisibleCards.Remove(aCard);
End;

Function TNeoDataCardHorizontalList.Template(Const aName : String = '') : TNeoDataCard;
Begin
If Not FTemplates.TryGetValue(aName, Result) Then
   Result := FTemplates[''];
End;

Function TNeoDataCardHorizontalList.ItemHeight(Const aValue : Single) : TNeoDataCardHorizontalList;
Begin
Result := Self;
If FItemHeight <> aValue Then
   Begin
   FItemHeight := aValue;
   UpdateLayout;
   InvalidateControl;
   End;
End;

Function TNeoDataCardHorizontalList.Spacing(Const aValue : Single) : TNeoDataCardHorizontalList;
Begin
Result := Self;
If FSpacing <> aValue Then
   Begin
   FSpacing := aValue;
   UpdateLayout;
   InvalidateControl;
   End;
End;

Function TNeoDataCardHorizontalList.LeftMargin(Const aValue : Single) : TNeoDataCardHorizontalList;
Var
   LValue : Single;
Begin
Result := Self;
LValue := Max(0, aValue);
If FLeftMargin <> LValue Then
   Begin
   FLeftMargin := LValue;
   UpdateLayout;
   InvalidateControl;
   End;
End;

Function TNeoDataCardHorizontalList.RightMargin(Const aValue : Single) : TNeoDataCardHorizontalList;
Var
   LValue : Single;
Begin
Result := Self;
LValue := Max(0, aValue);
If FRightMargin <> LValue Then
   Begin
   FRightMargin := LValue;
   UpdateLayout;
   InvalidateControl;
   End;
End;

Function TNeoDataCardHorizontalList.StickyHeaders(Const aValue : Boolean) : TNeoDataCardHorizontalList;
Begin
Result := Self;
FStickyHeaders := aValue;
InvalidateControl;
End;

function TNeoDataCardHorizontalList.Loading(const aValue : Boolean) : TNeoDataCardHorizontalList;
begin
Result := Self;
If aValue Then StartPull(True) Else StopPull;
end;

Function TNeoDataCardHorizontalList.LoadingColor(Const aValue: TAlphaColor): TNeoDataCardHorizontalList;
Begin
Result := Self;
FLoader.IndicatorColor(aValue);
End;

Function TNeoDataCardHorizontalList.PullTop(Const aValue : Boolean) : TNeoDataCardHorizontalList;
Begin
Result   := Self;
FPullTop := aValue;
End;

Function TNeoDataCardHorizontalList.PullBottom(Const aValue : Boolean) : TNeoDataCardHorizontalList;
Begin
Result      := Self;
FPullBottom := aValue;
End;

Function TNeoDataCardHorizontalList.StartPull(Const aTop : Boolean) : TNeoDataCardHorizontalList;
Begin
Result := Self;
FIsLoading := True;
FInPullTop := aTop;
FInPullBottom := Not aTop;
FLoader.PropParent := Self;
If aTop Then
   FLoader.Pos(-FLoader.PropWidth, (PropHeight - FLoader.PropHeight) / 2)
Else
   FLoader.Pos(PropWidth, (PropHeight - FLoader.PropHeight) / 2);
FLoader.Visible(True);
FLoader.Start;
End;

Function TNeoDataCardHorizontalList.StopPull : TNeoDataCardHorizontalList;
Begin
Result := Self;
FLoader.Stop;
FLoader.Visible(False);
FIsLoading := False;
FInPullTop := False;
FInPullBottom := False;
End;

Function TNeoDataCardHorizontalList.OnPullTop(Const aProc : TProc<TNeoDataCardHorizontalList>) : TNeoDataCardHorizontalList;
Begin
Result     := Self;
FOnPullTop := aProc;
End;

Function TNeoDataCardHorizontalList.OnPullBottom(Const aProc : TProc<TNeoDataCardHorizontalList>) : TNeoDataCardHorizontalList;
Begin
Result        := Self;
FOnPullBottom := aProc;
End;

Procedure TNeoDataCardHorizontalList.SetScrollPosX(Const aValue : Single);
Var
   LMaxScroll : Single;
Begin
If FScrollPosX = aValue Then Exit;
FScrollPosX := aValue;

LMaxScroll := Max(0, FContentExtent - PropWidth);

If FIsScrolling And (FPullTop Or FPullBottom) Then
   begin
   If (aValue < 0) And FPullTop Then
      Begin
      If Not FInPullTop Then
         begin
         If aValue < -10 Then
            Begin
            FInPullTop         := True;
            FLoader.PropParent := Self;
            Floader
               .Pos(-Floader.PropWidth, (PropHeight - Floader.PropHeight) / 2)
               .Visible(True);
            End;
         end
      Else
         Begin
         FLoader.X(Abs(aValue) - FLoader.PropWidth);
         End;
      End;

   If (aValue > LMaxScroll) And FPullBottom Then
      Begin
      If Not FInPullBottom Then
         begin
         If aValue > LMaxScroll + 10 Then
            Begin
            FInPullBottom      := True;
            FLoader.PropParent := Self;
            FLoader
               .Pos(PropWidth, (PropHeight - FLoader.PropHeight) / 2)
               .Visible(True);
            End;
         end
      Else
         Begin
         FLoader.X(PropWidth - (aValue - LMaxScroll));
         End;
      End;
   end;
SyncLiveCards;
If Assigned(FScrollBar) Then
   Begin
   FScrollBar.SyncFromHost;
   FScrollBar.NotifyScrollActivity;
   End;
InvalidateControl;
End;

Function TNeoDataCardHorizontalList.GetBandHeight : Single;
Begin
Result := PropHeight;
If FScrollBarInset And Assigned(FScrollBar) And FScrollBar.NeedsScrollBar Then
   Result := Result - FScrollBar.ReservedWidth;
If Result < 1 Then
   Result := 1;
End;

Function TNeoDataCardHorizontalList.GetScrollPos : Single;
Begin
Result := FScrollPosX;
End;

Function TNeoDataCardHorizontalList.GetContentHeight : Single;
Begin
Result := FContentExtent;
End;

Function TNeoDataCardHorizontalList.GetViewportHeight : Single;
Begin
{ O host da barra mede o eixo do scroll. Aqui esse eixo é a largura. }
Result := PropWidth;
End;

Procedure TNeoDataCardHorizontalList.SetScrollPos(const aValue : Single);
Begin
SetScrollPosX(aValue);
End;

Procedure TNeoDataCardHorizontalList.InvalidateHost;
Begin
InvalidateControl;
End;

Function TNeoDataCardHorizontalList.CanAcceptChainedScroll : Boolean;
Begin
{ A cadeia existente entrega delta vertical. Esta lista rola na horizontal. }
Result := False;
End;

Procedure TNeoDataCardHorizontalList.ApplyChainedScrollDelta(Const aDeltaY : Single);
Begin
End;

Procedure TNeoDataCardHorizontalList.ApplyChainedFling(Const aVelocityY : Single);
Begin
End;

Procedure TNeoDataCardHorizontalList.StopChainedScroll;
Begin
FInertia.Stop;
FIsScrolling := False;
If FScrollAniID > -1 Then
   Begin
   TNeoAnimator.FreeAnimation(FScrollAniID);
   FScrollAniID := -1;
   End;
CheckOverscroll;
End;

Function TNeoDataCardHorizontalList.GetMaxScrollPos : Single;
Begin
Result := Max(0, FContentExtent - PropWidth);
End;

Procedure TNeoDataCardHorizontalList.ScrollToPos(Const aTarget : Single; Const aAnimate : Boolean);
Var
   LTarget : Single;
Begin
LTarget := Max(0, Min(GetMaxScrollPos, aTarget));
If SameValue(FScrollPosX, LTarget, 0.5) Then Exit;

FInertia.Stop;
If FScrollAniID > -1 Then
   Begin
   TNeoAnimator.FreeAnimation(FScrollAniID);
   FScrollAniID := -1;
   End;

If Not aAnimate Then
   Begin
   SetScrollPosX(LTarget);
   InvalidateControl;
   Exit;
   End;

FScrollAniID := TNeoAnimator.Setup
   .Duration(0.3)
   .Interpolation.Quintic
   .AniType.EaseOut
   .StartFrom(FScrollPosX)
   .FinishAt(LTarget)
   .AnimateFloat(
      Procedure(aID : Integer; aValue : Single)
      Begin
      SetScrollPosX(aValue);
      InvalidateControl;
      End)
   .OnFinish(
      Procedure
      Begin
      FScrollAniID := -1;
      End)
   .Start;
End;

Function TNeoDataCardHorizontalList.ScrollToTop(Const aAnimate : Boolean) : TNeoDataCardHorizontalList;
Begin
ScrollToPos(0, aAnimate);
Result := Self;
End;

Function TNeoDataCardHorizontalList.ScrollToEnd(Const aAnimate : Boolean) : TNeoDataCardHorizontalList;
Begin
ScrollToPos(GetMaxScrollPos, aAnimate);
Result := Self;
End;

Function TNeoDataCardHorizontalList.ScrollTo(Const aPos : Single; Const aAnimate : Boolean) : TNeoDataCardHorizontalList;
Begin
ScrollToPos(aPos, aAnimate);
Result := Self;
End;

Procedure TNeoDataCardHorizontalList.DestroyScrollBar;
Begin
If FScrollBar = Nil Then Exit;
RemoveChild(FScrollBar);
FScrollBar.Free;
FScrollBar := Nil;
End;

Procedure TNeoDataCardHorizontalList.EnsureScrollBar;
Begin
If FScrollBarKind = TNeoScrollBarKind.sbNone Then
   Begin
   DestroyScrollBar;
   Exit;
   End;
If (FScrollBar = Nil) Or (FScrollBar.PropKind <> FScrollBarKind) Then
   Begin
   DestroyScrollBar;
   FScrollBar := TNeoScrollBar.CreateForKind(FScrollBarKind);
   FScrollBar.AttachHost(Self);
   FScrollBar
      .AlongBottom
      .Inset(FScrollBarInset)
      .AutoHide(FScrollBarAutoHide)
      .PresentTime(FScrollBarPresentTime)
      .HitTest(False);
   Child(FScrollBar);
   FScrollBar.BringToFront;
   End;
End;

Procedure TNeoDataCardHorizontalList.SyncScrollBar;
Begin
If FScrollBarKind = TNeoScrollBarKind.sbNone Then
   Begin
   DestroyScrollBar;
   Exit;
   End;
EnsureScrollBar;
If Assigned(FScrollBar) Then
   Begin
   FScrollBar.LayoutInHost(PropWidth, PropHeight);
   FScrollBar.SyncFromHost;
   End;
End;

Function TNeoDataCardHorizontalList.ScrollBar : TNeoScrollBarBuilder<TNeoDataCardHorizontalList>;
Begin
FScrollBarBuilder.Free;
FScrollBarBuilder := TNeoScrollBarBuilder<TNeoDataCardHorizontalList>.Create(Self);
Result := FScrollBarBuilder;
End;

Procedure TNeoDataCardHorizontalList.ApplyScrollBar(Const aKind : TNeoScrollBarKind;
   Const aInset, aAutoHide : Boolean; Const aPresentTime : Single);
Begin
FScrollBarKind := aKind;
FScrollBarInset := aInset;
FScrollBarAutoHide := aAutoHide;
FScrollBarPresentTime := aPresentTime;
If Assigned(FScrollBar) Then
   FScrollBar
      .Inset(FScrollBarInset)
      .AutoHide(FScrollBarAutoHide)
      .PresentTime(FScrollBarPresentTime);
SyncScrollBar;
If FScrollBarInset Then FLayoutDirty := True;
End;

function TNeoDataCardHorizontalList.OnCardClick(const aProc : TProc<TNeoDataItemRecord>) : TNeoDataCardHorizontalList;
begin
Result       := Self;
FOnCardClick := aProc;
end;

Procedure TNeoDataCardHorizontalList.ScheduleLayout;
Begin
If FLayoutQueued Then Exit;
If FInLayoutUpdate Then
   Begin
   FLayoutDirty := True;
   Exit;
   End;
FLayoutDirty  := False;
FLayoutQueued := True;
TThread.Queue(Nil,
   Procedure
   Begin
   FLayoutQueued := False;
   If Not IsDestroying Then
      UpdateLayout;
   End);
End;

Procedure TNeoDataCardHorizontalList.NotifyCardLayout(aCard: TObject);
Begin
If aCard = Nil Then Exit;
ScheduleLayout;
End;

Procedure TNeoDataCardHorizontalList.NotifyCardClick(aCard: TObject);
Var
   LCard : TNeoCard;
Begin
If Not (aCard Is TNeoCard) Then Exit;
LCard := TNeoCard(aCard);
If (LCard.PropItemIndex < 0) Or (LCard.PropItemIndex >= FItems.Count) Then Exit;
If Assigned(FOnCardClick) Then
   FOnCardClick(FItems[LCard.PropItemIndex]);
End;

Function TNeoDataCardHorizontalList.OnCardTemplate(Const aProc : TProc<TNeoDataCard>) : TNeoDataCardHorizontalList;
Begin
Result          := Self;
FOnCardTemplate := aProc;
If Assigned(FOnCardTemplate) Then FOnCardTemplate(Template(''));
End;

Function TNeoDataCardHorizontalList.OnCalculateCard(Const aProc : TProc<TNeoCard>) : TNeoDataCardHorizontalList;
Begin
Result := Self;
FOnCalculateCard := aProc;
End;

Function TNeoDataCardHorizontalList.InertialFriction(Const aValue : Single) : TNeoDataCardHorizontalList;
Begin
FFriction := aValue;
Result    := Self;
End;

Function TNeoDataCardHorizontalList.SelectionNone : TNeoDataCardHorizontalList;
Var
   I     : Integer;
   LItem : TNeoDataItemRecord;
Begin
Result := Self;
FSelectionMode := TNeoSelectionMode.smNone;
For I := 0 To FItems.Count - 1 Do
   Begin
   LItem := FItems[I];
   If LItem.Selected Then
      Begin
      LItem.Selected := False;
      FItems[I] := LItem;
      End;
   End;
InvalidateControl;
End;

Function TNeoDataCardHorizontalList.SelectionUnic : TNeoDataCardHorizontalList;
Begin
Result := Self;
FSelectionMode := TNeoSelectionMode.smSingle;
End;

Function TNeoDataCardHorizontalList.SelectionMulti : TNeoDataCardHorizontalList;
Begin
Result := Self;
FSelectionMode := TNeoSelectionMode.smMulti;
End;

Function TNeoDataCardHorizontalList.SelectAll : TNeoDataCardHorizontalList;
Var
   I : Integer;
Begin
Result := Self;
If FSelectionMode <> TNeoSelectionMode.smMulti Then Exit;
BeginUpdate;
For I := 0 To FItemsShow.Count - 1 Do
   SetSelected(I, True);
EndUpdate;
End;

Function TNeoDataCardHorizontalList.ClearSelections : TNeoDataCardHorizontalList;
Var
   I : Integer;
Begin
Result := Self;
BeginUpdate;
For I := 0 To FItemsShow.Count - 1 Do
   SetSelected(I, False);
EndUpdate;
End;

Function TNeoDataCardHorizontalList.SetSelected(Const aIndex : Integer; Const aSelected : Boolean) : TNeoDataCardHorizontalList;
Var
   LItem : TNeoDataItemRecord;
Begin
Result := Self;
If (aIndex >= 0) And (aIndex < FItemsShow.Count) Then
   Begin
   LItem := FItems[FItemsShow[aIndex]];
   If LItem.Selected <> aSelected Then
      Begin
      LItem.Selected := aSelected;
      FItems[FItemsShow[aIndex]] := LItem;
      EnsureStampCacheCapacity(FItemsShow[aIndex]);
      FStampCaches[FItemsShow[aIndex]].Picture := Nil;
      If Assigned(FOnSelected)     Then FOnSelected(Self);
      If Assigned(FOnSelectedAnon) Then FOnSelectedAnon(Self);
      InvalidateControl;
      End;
   End;
End;

Function TNeoDataCardHorizontalList.SelectedCount : Integer;
Var
   I : Integer;
Begin
Result := 0;
For I := 0 To FItems.Count - 1 Do
   If FItems[I].Selected Then Inc(Result);
End;

Function TNeoDataCardHorizontalList.FirstSelection : TNeoDataItemRecord;
Begin
FSelectionEnumIndex := -1;
Result := NextSelection;
End;

Function TNeoDataCardHorizontalList.NextSelection : TNeoDataItemRecord;
Var
   I        : Integer;
   LRealIdx : Integer;
Begin
Result := TNeoDataItemRecord.NilItem;
For I := FSelectionEnumIndex + 1 To FItemsShow.Count - 1 Do
   Begin
   LRealIdx := FItemsShow[I];
   If FItems[LRealIdx].Selected Then
      Begin
      FSelectionEnumIndex := I;
      Result              := FItems[LRealIdx];
      Result.ItemIndex    := LRealIdx;
      Exit;
      End;
   End;
End;

Function TNeoDataCardHorizontalList.OnSelected(Const aEvent : TNotifyEvent) : TNeoDataCardHorizontalList;
Begin
Result      := Self;
FOnSelected := aEvent;
End;

Function TNeoDataCardHorizontalList.OnSelected(Const aEvent : TProc<TObject>) : TNeoDataCardHorizontalList;
Begin
Result          := Self;
FOnSelectedAnon := aEvent;
End;

Function TNeoDataCardHorizontalList.GetSelected(Const aIndex : Integer) : Boolean;
Begin
If (aIndex >= 0) And (aIndex < FItemsShow.Count) Then
   Result := FItems[FItemsShow[aIndex]].Selected
Else
   Result := False;
End;

Procedure TNeoDataCardHorizontalList.Resize;
Begin
Inherited;
UpdateLayout;
End;

Procedure TNeoDataCardHorizontalList.RequestLayoutUpdate;
Begin
UpdateLayout;
InvalidateControl;
End;

Procedure TNeoDataCardHorizontalList.UpdateLayout;
Var
   I              : Integer;
   C              : Integer;
   LItem          : TNeoDataItemRecord;
   LCols          : Integer;
   LPrevCols      : Integer;
   LCol           : Integer;
   LRealIdx       : Integer;
   LNeedsBefore   : Boolean;
   LIsHeader      : Boolean;
   LColEnds       : TArray<Single>;
   LMaxEnd        : Single;
   LNextY         : Single;

   Function HighestNext : Single;
   Var
      H : Integer;
   Begin
   Result := 0;
   For H := 0 To High(LColEnds) Do
      If LColEnds[H] > Result Then
         Result := LColEnds[H];
   End;

   Function LowerCol : Integer;
   Var
      H : Integer;
      V : Single;
   Begin
   Result := 0;
   V      := LColEnds[0];
   For H := 1 To High(LColEnds) Do
      If LColEnds[H] < V Then
         Begin
         V      := LColEnds[H];
         Result := H;
         End;
   End;

   Procedure StartBand(Const aCols : Integer);
   Var
      H : Integer;
   Begin
   LMaxEnd := HighestNext;
   SetLength(LColEnds, Max(1, aCols));
   For H := 0 To High(LColEnds) Do
      LColEnds[H] := LMaxEnd;
   End;

Begin
If FUpdateCount > 0 Then Exit;
If FInLayoutUpdate Then Exit;
If (FItemsShow = Nil) Or (FItemsShow.Count = 0) Then
   Exit;

LNeedsBefore := Assigned(FScrollBar) And FScrollBar.NeedsScrollBar;

FInLayoutUpdate := True;
Try
LPrevCols := 0;
FMaxItemWidth := 0;
SetLength(LColEnds, 1);
LColEnds[0] := FLeftMargin;

For I := 0 To FItemsShow.Count - 1 Do
   Begin
   LRealIdx  := FItemsShow[I];
   LItem     := FItems[LRealIdx];
   LCols     := ResolveSlotColumns(LItem);
   LIsHeader := ResolveSlotType(LItem) = TNeoDataCardType.ctHeader;

   { Nova faixa: BreakLine, header, ou mudou Lines.
     Mesmo Lines → masonry na linha com menor X. Empate fica na de cima. }
   If LPrevCols = 0 Then
      Begin
      SetLength(LColEnds, LCols);
      For C := 0 To High(LColEnds) Do
         LColEnds[C] := FLeftMargin;
      End
   Else If LItem.ForceBreak Or LIsHeader Or (LCols <> LPrevCols) Then
      StartBand(LCols);

   If LIsHeader Or (LCols <= 1) Then
      LCol := 0
   Else
      LCol := LowerCol;

   LItem.PosX      := LColEnds[LCol];
   LItem.Width     := ResolveSlotHeight(LItem);
   LItem.LineIndex := LCol;
   LNextY          := LItem.PosX + LItem.Width + FSpacing;
   If LItem.Width > FMaxItemWidth Then
      FMaxItemWidth := LItem.Width;

   If LIsHeader Then
      For C := 0 To High(LColEnds) Do
         LColEnds[C] := LNextY
   Else
      LColEnds[LCol] := LNextY;

   FItems[LRealIdx] := LItem;
   LPrevCols := LCols;
   End;

FContentExtent := HighestNext + FRightMargin;

{ Previne que o scroll fique pendurado em um vazio aps filtragem ou redimensionamento }
If FScrollPosX > Max(0, FContentExtent - PropWidth) Then
   FScrollPosX := Max(0, FContentExtent - PropWidth);

{ Reposiciona o loader }
If FLoader.PropVisible Then
   Begin
   FLoader.PropY := (PropHeight - FLoader.PropHeight) / 2;
   If FItemsShow.Count = 0 Then FLoader.PropX := (PropWidth - FLoader.PropWidth) / 2;
   End;
SyncLiveCards;
SyncScrollBar;
If FScrollBarInset And Assigned(FScrollBar) And (LNeedsBefore <> FScrollBar.NeedsScrollBar) Then
   FLayoutDirty := True;
Finally
FInLayoutUpdate := False;
End;
End;

Function TNeoDataCardHorizontalList.TrySyncItemHeight(Const aRealIdx : Integer; Var aItem : TNeoDataItemRecord; aCard : TNeoDataCard; Const aWidth : Single) : Boolean;
Begin
{ A altura da linha vem da faixa. A largura é a do template. }
Result := False;
End;

Function TNeoDataCardHorizontalList.GetItemIndexAt(Const aX, aY : Single) : Integer;
Var
   I        : Integer;
   LRelX    : Single;
   LItem    : TNeoDataItemRecord;
   LTop     : Single;
   LLineH   : Single;
   LLines   : Integer;
   LRealIdx : Integer;
   LHitY    : Single;
Begin
Result := -1;
LRelX  := aX + FScrollPosX;

For I := 0 To FItemsShow.Count - 1 Do
   Begin
   LRealIdx := FItemsShow[I];
   LItem    := FItems[LRealIdx];
   If (LRelX < LItem.PosX) Or (LRelX > LItem.PosX + LItem.Width) Then
      Continue;
   LLines := ResolveSlotColumns(LItem);
   LLineH := (GetBandHeight - (FSpacing * (LLines + 1))) / LLines;
   If LLineH < 1 Then LLineH := 1;
   LTop := FSpacing + LItem.LineIndex * (LLineH + FSpacing);
   LHitY := aY;
   If (I = FStickyIndex) And (Abs(FStickyOffset) > 0.1) Then
      LHitY := aY - FStickyOffset;
   If (LHitY >= LTop) And (LHitY <= LTop + LLineH) Then
      Exit(I);
   End;
End;

Function TNeoDataCardHorizontalList.CalcItemRect(Const aVisibleIndex : Integer; Const aItem : TNeoDataItemRecord; Const aApplySticky : Boolean = True) : TRectF;
Var
   LLines         : Integer;
   LLineH         : Single;
   LMaxScroll     : Single;
   LSpacingFactor : Single;
   LRenderPosX    : Single;
   LLocalX        : Single;
   LTop           : Single;
Begin
LLines := ResolveSlotColumns(aItem);
LLineH := (GetBandHeight - (FSpacing * (LLines + 1))) / Max(1, LLines);
If LLineH < 1 Then LLineH := 1;
LMaxScroll := Max(0, FContentExtent - PropWidth);
LSpacingFactor := 1.0;

If FScrollPosX < 0 Then
   LSpacingFactor := 1.0 + (Abs(FScrollPosX) / 1500)
Else If FScrollPosX > LMaxScroll Then
   LSpacingFactor := 1.0 + ((FScrollPosX - LMaxScroll) / 1500);

If FScrollPosX < 0 Then
   LRenderPosX := aItem.PosX * LSpacingFactor
Else If FScrollPosX > LMaxScroll Then
   LRenderPosX := FContentExtent - ((FContentExtent - aItem.PosX) * LSpacingFactor)
Else
   LRenderPosX := aItem.PosX;

LLocalX := LRenderPosX - FScrollPosX;
LTop := FSpacing + aItem.LineIndex * (LLineH + FSpacing);

Result := RectF(LLocalX, LTop, LLocalX + aItem.Width, LTop + LLineH);
If aApplySticky and (((aVisibleIndex = FSlideIndex) Or (aVisibleIndex = FStickyIndex)) And (Abs(FSlideOffset) > 0.1)) Then
   Result.Offset(0, FSlideOffset);
End;

Function TNeoDataCardHorizontalList.MatchSearchWords(Const aText : String; Const aWords : TArray<String>) : Boolean;
Var
   LWord : String;
   LText : String;
Begin
LText := aText.Trim.ToLower;
Result := True;
For LWord In aWords Do
   If Not LText.Contains(LWord) Then
      Exit(False);
End;

Procedure TNeoDataCardHorizontalList.SyncLiveCards;
Var
   I          : Integer;
   LStartIdx  : Integer;
   LVisibleY  : Single;
   LItem      : TNeoDataItemRecord;
   LRealIdx   : Integer;
   LRect      : TRectF;
   LCard      : TNeoCard;
   LItemDirty : Boolean;
   LSizeDirty : Boolean;
   LBoundsDirty : Boolean;
Begin
If (FCardWidgets.Count = 0) Then Exit;

FVisibleCards.Clear;
If FItemsShow.Count > 0 Then
   Begin
   LVisibleY := Max(0, Min(Max(0, FContentExtent - PropWidth), FScrollPosX));
   LStartIdx := Max(0, FindFirstVisibleItem(LVisibleY) - 1);
   For I := LStartIdx To FItemsShow.Count - 1 Do
      Begin
      LRealIdx := FItemsShow[I];
      LItem := FItems[LRealIdx];
      If LItem.Kind <> TNeoListItemKind.likCard then
         Continue;
      If Not (LItem.CardWidget Is TNeoCard) Then
         Continue;
      LCard := TNeoCard(LItem.CardWidget);
      If Not Assigned(LCard) Then
         Continue;

      LRect := CalcItemRect(I, LItem, False);
      If LRect.Right <= 0 Then Continue;
      If LRect.Left >= PropWidth Then Continue;
      If FVisibleCards.Contains(LCard) Then
         Continue;

      FVisibleCards.Add(LCard);
      LItem.ItemIndex := LRealIdx;
      LItemDirty := (LCard.PropLastItemIndex <> LRealIdx) Or (LCard.PropLastSelected <> LItem.Selected);
      LSizeDirty := Not SameValue(LCard.PropWidth, LRect.Width) Or Not SameValue(LCard.PropHeight, LRect.Height);
      LBoundsDirty := Not (
         SameValue(LCard.PropLastSyncRect.Left,   LRect.Left) and
         SameValue(LCard.PropLastSyncRect.Top,    LRect.Top) and
         SameValue(LCard.PropLastSyncRect.Right,  LRect.Right) and
         SameValue(LCard.PropLastSyncRect.Bottom, LRect.Bottom)
      );

      LCard.SetItemContext(LItem);
      LCard.PropSelected := LItem.Selected;

      If LSizeDirty Then
         Begin
         LCard.PropWidth := LRect.Width;
         LCard.PropHeight := LRect.Height;
         End;

      If Assigned(FOnCalculateCard) And (LItemDirty Or LSizeDirty Or LCard.PropNeedsListUpdate) Then
         FOnCalculateCard(LCard);

      If LSizeDirty Or LItemDirty Or LCard.PropNeedsListUpdate Then
         LCard.ForceAlign;

      If LBoundsDirty Then
         LCard.SetBounds(LRect);

      LCard.PropLastSyncRect := LRect;
      LCard.PropLastItemIndex := LRealIdx;
      LCard.PropLastSelected := LItem.Selected;
      LCard.PropNeedsListUpdate := False;
      LCard.Visible(True);
      LCard.FireScreenEnter;
      End;
   End;

For I := 0 To FCardWidgets.Count - 1 Do
   Begin
   LCard := FCardWidgets[I];
   If FVisibleCards.Contains(LCard) Then Continue;
   LCard.FireScreenExit;
   LCard.Visible(False);
   End;

If Assigned(FScrollBar) Then
   FScrollBar.BringToFront;
End;

Procedure TNeoDataCardHorizontalList.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
Begin
Case aType of
   TNeoTouchType.ttDown  : MouseDown(TMouseButton.mbLeft, [], aX, aY);
   TNeoTouchType.ttMove  : MouseMove([], aX, aY);
   TNeoTouchType.ttUp    : MouseUp(TMouseButton.mbLeft, [], aX, aY);
   TNeoTouchType.ttLeave,
   TNeoTouchType.ttCancel :
      Begin
      TestListPull;
      If FIsSliding Or FIsScrolling Then
         Begin
         FIsSliding   := False;
         FIsScrolling := False;
         FSlideOffset := 0;
         FInertia.Stop;
         CheckOverscroll;
         InvalidateControl;
         End;
      End;
   End;
End;

Procedure TNeoDataCardHorizontalList.TestListPull;
Begin
If FInPullTop Then
   Begin
   If FLoader.PropX > 0 Then
      Begin
      StartPull(True);
      If Assigned(FOnPullTop) Then FOnPullTop(Self);
      End;
   End;

If FInPullBottom Then
   Begin
   If FLoader.PropX < PropWidth - FLoader.PropWidth Then
      Begin
      StartPull(False);
      If Assigned(FOnPullBottom) Then FOnPullBottom(Self);
      End;
   End;
End;

procedure TNeoDataCardHorizontalList.MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
Var
   LIdx : Integer;
Begin
CancelPullAnimations;
FScrollBarCaptured := False;
FScrollBarPending := Assigned(FScrollBar) And FScrollBar.PropVisible And
   (not FScrollBarInset) And FScrollBar.HitsInteractive(aX, aY);
{ Inset/Classic: captura imediata. Overlay: pending (tap passa, pan na barra). }
If Assigned(FScrollBar) And FScrollBar.PropVisible And FScrollBarInset And
   FScrollBar.HandleMouseDown(aX, aY) Then
   Begin
   FScrollBarCaptured := True;
   Exit;
   End;
FInertia.Friction(FFriction).MouseDown(PointF(aX, aY));
FDownPos     := PointF(aX, aY);
FLastPos     := FDownPos;
FIsSliding   := False;
FIsScrolling := False;
LIdx         := GetItemIndexAt(aX, aY);
If (FStickyIndex > -1) And (LIdx <> FStickyIndex) Then RestorePosition;
FSlideIndex := LIdx;
End;

procedure TNeoDataCardHorizontalList.MouseMove(const aShift : TShiftState; const aX, aY : Single);
Var
   LDelta : TPointF;
   LCard  : TNeoDataCard;
   LLimit : Single;
   LItem  : TNeoDataItemRecord;
Const
   cBarDragSlop = 10;
begin
If FScrollBarCaptured Then
   Begin
   If Assigned(FScrollBar) Then FScrollBar.HandleMouseMove(aX, aY);
   Exit;
   End;
If FScrollBarPending And Assigned(FScrollBar) And
   (FDownPos.Distance(PointF(aX, aY)) >= cBarDragSlop) Then
   Begin
   FScrollBarPending := False;
   If FScrollBar.HandleMouseDown(FDownPos.X, FDownPos.Y) Then
      Begin
      FScrollBarCaptured := True;
      FInertia.MouseUp(FDownPos);
      FScrollBar.HandleMouseMove(aX, aY);
      FIsScrolling := True;
      Exit;
      End;
   End;
LDelta := PointF(aX, aY) - FDownPos;
If Not FIsSliding And Not FIsScrolling Then
   Begin
   If Abs(LDelta.X) > 15 Then FIsScrolling := True
   Else If Abs(LDelta.Y) > 15 Then
      Begin
      FIsSliding := True;
      If (FSlideIndex = FStickyIndex) Then FDownPos.Y := FDownPos.Y - FStickyOffset;
      End;
   End;
If Not FIsSliding Then FInertia.MouseMove(PointF(aX, aY));
If FIsSliding Then
   Begin
   FSlideOffset := LDelta.Y;
   LLimit := 20;
   If (FSlideIndex > -1) Then
      Begin
      LItem := FItems[FItemsShow[FSlideIndex]];
      If LItem.Kind = TNeoListItemKind.likData Then
         Begin
         LCard := Template(LItem.TemplateName);
         If (FSlideOffset > 0) And (Not Assigned(LCard.PropCardLeft))  Then FSlideOffset := Min(FSlideOffset, LLimit) Else
         If (FSlideOffset < 0) And (Not Assigned(LCard.PropCardRight)) Then FSlideOffset := Max(FSlideOffset, -LLimit);
         End
      Else
         Begin
         FIsSliding := False;
         FSlideOffset := 0;
         End;
      End;
   InvalidateControl;
   End
Else
   Begin
   End;
end;

Procedure TNeoDataCardHorizontalList.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Var
   LIdx         : Integer;
   LRealIdx     : Integer;
   LItem        : TNeoDataItemRecord;
   LCard        : TNeoDataCard;
   LWidgetCard  : TNeoCard;
   LColW        : Single;
   LLX          : Single;
   LLY          : Single;
   LActionWidth : Single;
Begin
If FScrollBarCaptured Then
   Begin
   If Assigned(FScrollBar) Then FScrollBar.HandleMouseUp(aX, aY);
   FScrollBarCaptured := False;
   FScrollBarPending  := False;
   If FScrollBarInset Or (FDownPos.Distance(PointF(aX, aY)) > 14) Then
      Begin
      FIsSliding   := False;
      FIsScrolling := False;
      FSlideOffset := 0;
      InvalidateControl;
      Exit;
      End;
   { Overlay + gesto curto → click no item embaixo }
   FIsScrolling := False;
   FIsSliding   := False;
   End;
FScrollBarPending := False;
FInertia.MouseUp(PointF(aX, aY));
If Not FInertia.Running Then CheckOverscroll;
TestListPull;
If FIsSliding Then
   Begin
   If (FSlideIndex > -1) Then
      Begin
      LItem := FItems[FItemsShow[FSlideIndex]];
      If LItem.Kind = TNeoListItemKind.likData Then
         Begin
         LCard := Template(LItem.TemplateName);
         LActionWidth := 120;
         If (Abs(FSlideOffset) > LActionWidth / 2) Then
            Begin
            If (FSlideOffset > 0) And Assigned(LCard.PropCardLeft)  Then
               Begin
               FStickyIndex := FSlideIndex;
               FStickyOffset := LActionWidth;
               End
            Else If (FSlideOffset < 0) And Assigned(LCard.PropCardRight) Then
               Begin
               FStickyIndex := FSlideIndex;
               FStickyOffset := -LActionWidth;
               End
            Else
               Begin
               FStickyIndex := -1;
               FStickyOffset := 0;
               End;
            End
         Else
            Begin
            FStickyIndex  := -1;
            FStickyOffset := 0;
            End;
         AnimateOffset(FStickyOffset);
         End;
      End;
   End
Else If Not FIsScrolling Then
   Begin
   LIdx := GetItemIndexAt(aX, aY);
   If (LIdx > -1) Then
      Begin
      LRealIdx := FItemsShow[LIdx];
      LItem := FItems[LRealIdx];
      If LItem.Kind = TNeoListItemKind.likCard Then
         Begin
         ApplyItemSelection(LRealIdx, ResolveSlotSelectable(LItem));
         If LItem.CardWidget Is TNeoCard Then
            LWidgetCard := TNeoCard(LItem.CardWidget)
         Else
            LWidgetCard := Nil;
         If Assigned(LWidgetCard) Then
            Begin
            LWidgetCard.PropSelected := FItems[LRealIdx].Selected;
            LWidgetCard.SetItemContext(FItems[LRealIdx]);
            End;
         End
      Else
         Begin
         LCard := Template(LItem.TemplateName);
         ApplyItemSelection(LRealIdx, LCard.PropSelectable);

         LItem := FItems[LRealIdx];
         LItem.ItemIndex := LRealIdx;
         LColW := ResolveSlotColumns(LItem);
         LColW := (GetBandHeight - (FSpacing * (LColW + 1))) / Max(1, LColW);
         If LColW < 1 Then LColW := 1;
         LLX   := (aX + FScrollPosX) - LItem.PosX;
         LLY   := aY - (FSpacing + LItem.LineIndex * (LColW + FSpacing));
         If (LIdx = FStickyIndex) Then LLY := LLY - FStickyOffset;
         LCard.PrepareClickContext(LItem, LItem.Width, LColW);
         If Not LCard.ClickAt(LLX, LLY) Then
            Begin
            If Assigned(FOnCardClick) Then FOnCardClick(LItem);
            End;
         End;
      End;
   End;
FIsSliding   := False;
FIsScrolling := False;
FSlideOffset := 0;
InvalidateControl;
End;

procedure TNeoDataCardHorizontalList.Paint(const aCanvas : ISkCanvas);
begin
inherited Paint(aCanvas);
end;

Procedure TNeoDataCardHorizontalList.PaintMidground(const aCanvas : ISkCanvas);
Begin
Inherited PaintMidground(aCanvas);
If FCardWidgets.Count > 0 Then
   SyncLiveCards;
aCanvas.Save;
Try
   aCanvas.ClipRect(GetLocalRect, TSkClipOp.Intersect, True);
   RenderList(aCanvas);
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoDataCardHorizontalList.RenderList(Const aCanvas : ISkCanvas);
Var
   I              : Integer;
   LRect          : TRectF;
   LItem          : TNeoDataItemRecord;
   LCard          : TNeoDataCard;
   LColWidth      : Single;
   LVisibleY      : Single;
   LStickyHeader  : Integer;
   LNextHeader    : Integer;
   LStickyOffset  : Single;
   LMaxScroll     : Single;
   LSpacingFactor : Single;
   LRenderPosY    : Single;
   LTransition    : Single;
   LLocalY        : Single;
   LProgress      : Single;
   LItemX         : Single;
   LItemWidth     : Single;
   LStartIdx      : Integer;
   LActionCard    : TNeoDataCard;
   LActionWidth   : Single;
   LNewRadius     : Single;
   LTargetY       : Single;
   LLow           : Integer;
   LHigh          : Integer;
   LMid           : Integer;
   LHeaderBaseIdx : Integer;
   LRealIdx       : Integer;
   LNextRealIdx   : Integer;
   LStickyRealIdx : Integer;
   LContentW      : Single;
   LAllowCache    : Boolean;
Begin
If FItemsShow.Count = 0 Then Exit;

LContentW := GetBandHeight;
If Not SameValue(LContentW, FStampContentWidth, 0.5) Then
   Begin
   FStampContentWidth := LContentW;
   ClearStampCaches;
   End;

LStickyHeader  := -1;
LNextHeader    := -1;
LStickyOffset  := FLeftMargin;
LMaxScroll     := Max(0, FContentExtent - PropWidth);
LSpacingFactor := 1.0;

{ 1. C�lculo do Fator de Espa�amento (Efeito Sanfona) }
If FScrollPosX < 0          Then LSpacingFactor := 1.0 + (Abs(FScrollPosX) / 1500) Else
If FScrollPosX > LMaxScroll Then LSpacingFactor := 1.0 + ((FScrollPosX - LMaxScroll) / 1500);

If FStickyHeaders Then
   Begin
   LVisibleY := Max(0, Min(LMaxScroll, FScrollPosX));
   LLow  := 0;
   LHigh := FItemsShow.Count - 1;
   While LLow <= LHigh Do
      Begin
      LMid := (LLow + LHigh) Div 2;
      LRealIdx := FItemsShow[LMid];
      If FItems[LRealIdx].PosX <= LVisibleY Then
         LLow := LMid + 1
      Else
         LHigh := LMid - 1;
      End;
   LHeaderBaseIdx := Max(0, LLow - 1);
   For I := Min(LHeaderBaseIdx, FItemsShow.Count - 1) DownTo 0 Do
      Begin
      LRealIdx := FItemsShow[I];
      If (FItems[LRealIdx].Kind = TNeoListItemKind.likData) And (ResolveSlotType(FItems[LRealIdx]) = TNeoDataCardType.ctHeader) Then
         Begin
         LStickyHeader := I;
         Break;
         End;
      End;
   For I := Min(LHeaderBaseIdx + 1, FItemsShow.Count) To FItemsShow.Count - 1 Do
      Begin
      LRealIdx := FItemsShow[I];
      If (FItems[LRealIdx].Kind = TNeoListItemKind.likData) And (ResolveSlotType(FItems[LRealIdx]) = TNeoDataCardType.ctHeader) Then
         Begin
         LNextHeader := I;
         Break;
         End;
      End;
   End
Else
   LVisibleY := Max(0, Min(LMaxScroll, FScrollPosX));

LStartIdx := FindFirstVisibleItem(LVisibleY);

If FStickyHeaders And (LStickyHeader > -1) Then
   Begin
   LStickyRealIdx := FItemsShow[LStickyHeader];
   If (FItems[LStickyRealIdx].PosX > FScrollPosX) Then
      LStickyHeader := -1;
   End;

If FStickyHeaders And (LStickyHeader > -1) And (LNextHeader > -1) Then
   Begin
   LNextRealIdx := FItemsShow[LNextHeader];
   LStickyRealIdx := FItemsShow[LStickyHeader];
   LItem := FItems[LNextRealIdx];
   { Para o efeito de Push ser suave no overscroll, precisamos usar a posi��o renderizada do pr�ximo header }
   If FScrollPosX < 0 Then
      LRenderPosY := LItem.PosX * LSpacingFactor
   Else If FScrollPosX > LMaxScroll Then
      LRenderPosY := FContentExtent - ((FContentExtent - LItem.PosX) * LSpacingFactor)
   Else
      LRenderPosY := LItem.PosX;

   If LRenderPosY < FScrollPosX + FLeftMargin + FItems[LStickyRealIdx].Width Then
      LStickyOffset := Floor(LRenderPosY - FScrollPosX - FItems[LStickyRealIdx].Width) + 1;
   End;

{ 4. Renderiza��o dos itens normais (Iniciando do StartIdx via busca bin�ria O(1) loop) }
If LStartIdx > LStickyHeader Then LStartIdx := Max(0, LStartIdx - 1); { Margin de Seguran�a Visual }

For I := LStartIdx To FItemsShow.Count - 1 Do
   Begin
   LRealIdx := FItemsShow[I];
   LItem := FItems[LRealIdx];
   If LItem.Kind <> TNeoListItemKind.likData Then Continue;
   LCard := Template(LItem.TemplateName);

   LRect := CalcItemRect(I, LItem, False);
   If LRect.Right < -50 Then Continue;
   If LRect.Left > PropWidth + 50 Then Continue;
   If (I = LStickyHeader) Then Continue;

   If ((I = FSlideIndex) Or (I = FStickyIndex)) And (Abs(FSlideOffset) > 0.1) Then
      Begin
      If (FSlideOffset > 0) And Assigned(LCard.PropCardLeft)  Then LActionCard := LCard.PropCardLeft  Else
      If (FSlideOffset < 0) And Assigned(LCard.PropCardRight) Then LActionCard := LCard.PropCardRight Else
      LActionCard := Nil;

      If Assigned(LActionCard) Then
         Begin
         aCanvas.Save;
         Try
            LActionWidth := Max(120.0, Abs(FSlideOffset));
            LActionCard.PropWidth := LRect.Width;
            LActionCard.PropHeight := LActionWidth - FSpacing;
            If FSlideOffset > 0 Then
               aCanvas.Translate(LRect.Left, LRect.Top - LActionWidth + FSpacing)
            Else
               aCanvas.Translate(LRect.Left, LRect.Bottom - FSpacing);
            TNeoDataCardAccessor(LActionCard).PaintBackground(aCanvas);
            LActionCard.RenderCard(aCanvas, LRealIdx, LItem.Values, False, False);
         Finally
            aCanvas.Restore;
            End;
         End;

      LRect.Offset(0, FSlideOffset);
      End;

   LAllowCache := SameValue(LSpacingFactor, 1.0, 0.0001) And
      Not (((I = FSlideIndex) Or (I = FStickyIndex)) And (Abs(FSlideOffset) > 0.1));
   PaintDataItemStamp(aCanvas, LCard, LItem, LRealIdx, LRect, LRect.Width, LAllowCache);
   End;

{ Sticky header preso na borda esquerda, na altura da faixa. }
If FStickyHeaders And (LStickyHeader > -1) Then
   Begin
   LStickyRealIdx := FItemsShow[LStickyHeader];
   LItem := FItems[LStickyRealIdx];
   If LItem.Kind <> TNeoListItemKind.likData Then Exit;
   LCard := Template(LItem.TemplateName);
   LCard.PropCornerRadius := 0;
   PaintDataItemStamp(aCanvas, LCard, LItem, LStickyRealIdx,
      RectF(LStickyOffset, FSpacing, LStickyOffset + LItem.Width, GetBandHeight - FSpacing),
      LItem.Width, SameValue(LSpacingFactor, 1.0, 0.0001));
   End;

If FLayoutDirty Then
   ScheduleLayout;
End;

Procedure TNeoDataCardHorizontalList.AnimateOffset(Const aTarget : Single);
Begin
TNeoAnimator.CancelAnimation(FSnapAniID);
FSnapAniID := TNeoAnimator.Setup
   .Duration(0.5)
   .Interpolation.Elastic
   .AniType.EaseOut
   .StartFrom(FSlideOffset)
   .FinishAt(aTarget)
   .AnimateFloat(
      Procedure(aID : Integer; aValue : Single)
      Begin
      FSlideOffset := aValue;
      FStickyOffset := aValue;
      InvalidateControl;
      End)
   .OnFinish(
      Procedure
      Begin
      FSnapAniID := -1;
      { Se voltou para o zero, limpa os �ndices }
      If Abs(FSlideOffset) < 0.1 Then
         Begin
         FSlideOffset  := 0;
         FStickyOffset := 0;
         FSlideIndex   := -1;
         FStickyIndex  := -1;
         End;
      End)
   .Start;
End;

Procedure TNeoDataCardHorizontalList.RestorePosition;
Begin
AnimateOffset(0);
End;

Function TNeoDataCardHorizontalList.FindFirstVisibleItem(Const aVisibleY : Single) : Integer;
Var
   LLow, LHigh, LMid : Integer;
   LRealIdx          : Integer;
   LStartY           : Single;
Begin
Result := 0;
If FItemsShow.Count = 0 Then Exit;

{ Masonry: um card largo anterior pode ainda intersectar o viewport. }
LStartY := aVisibleY - FMaxItemWidth;
If LStartY < 0 Then LStartY := 0;

LLow  := 0;
LHigh := FItemsShow.Count - 1;
While LLow <= LHigh Do
   Begin
   LMid := (LLow + LHigh) Div 2;
   LRealIdx := FItemsShow[LMid];
   If FItems[LRealIdx].PosX < LStartY Then
      LLow := LMid + 1
   Else
      LHigh := LMid - 1;
   End;

Result := Max(0, LLow);
While (Result > 0) And
      (FItems[FItemsShow[Result - 1]].PosX + FItems[FItemsShow[Result - 1]].Width >= aVisibleY) Do
   Dec(Result);

While (Result < FItemsShow.Count - 1) And
      (FItems[FItemsShow[Result]].PosX + FItems[FItemsShow[Result]].Width < aVisibleY) Do
   Inc(Result);
End;

Function TNeoDataCardHorizontalList.Search(Const aQuery : String) : TNeoDataCardHorizontalList;
Begin
Result := Self;
If FSearchQuery <> aQuery Then
   Begin
   FSearchQuery := aQuery;
   FScrollPosX  := 0;
   ApplySearch;
   End;
End;

Procedure TNeoDataCardHorizontalList.ApplySearch;
Var
   I         : Integer;
   LItem     : TNeoDataItemRecord;
   LMatch    : Boolean;
   LQuery    : String;
   LValue    : String;
   LCombined : String;
   LWords    : TArray<String>;
Begin
FItemsShow.Clear;
LQuery := FSearchQuery.Trim.ToLower;
If Not LQuery.IsEmpty Then
   LWords := LQuery.ToLower.Split([' ', '-', '_'], TStringSplitOptions.ExcludeEmpty);
For I := 0 To FItems.Count - 1 Do
   Begin
   LItem := FItems[I];
   If LQuery.IsEmpty Then
      LMatch := True
   Else
      Begin
      Case LItem.Kind Of
         TNeoListItemKind.likCard:
            If Not (LItem.CardWidget Is TNeoCard) Then
               LMatch := False
            Else If TNeoCard(LItem.CardWidget).PropSearchText.Trim.IsEmpty Then
               LMatch := True
            Else
               LMatch := MatchSearchWords(TNeoCard(LItem.CardWidget).PropSearchText, LWords);
      Else
         Begin
         LCombined := '';
         For LValue In LItem.Values Do
            Begin
            If LValue.ToLower.StartsWith('svg:') Then
               Continue;
            LCombined := LCombined + LValue.ToLower + ' ';
            End;
         LMatch := MatchSearchWords(LCombined, LWords);
         End;
      End;
      End;
   If LMatch Then
      FItemsShow.Add(I)
   Else
   If LItem.Selected Then
      Begin
      LItem.Selected := False;
      FItems[I]      := LItem;
      If (LItem.Kind = TNeoListItemKind.likCard) And (LItem.CardWidget Is TNeoCard) Then
         TNeoCard(LItem.CardWidget).PropSelected := False;
      End;
   End;
UpdateLayout;
SyncLiveCards;
PrefetchListImages;
ClearStampCaches;
InvalidateControl;
End;

Procedure TNeoDataCardHorizontalList.ClearStampCaches;
Begin
SetLength(FStampCaches, 0);
End;

Procedure TNeoDataCardHorizontalList.EnsureStampCacheCapacity(Const aRealIdx : Integer);
Begin
If Length(FStampCaches) <= aRealIdx Then
   SetLength(FStampCaches, aRealIdx + 1);
End;

Function TNeoDataCardHorizontalList.StampRasterScale : Single;
Begin
Result := 1;
If PropScene <> Nil Then
   Result := PropScene.GetSceneScale;
If Result < 1 Then
   Result := 1;
End;

Function TNeoDataCardHorizontalList.BuildStampKey(Const aItem : TNeoDataItemRecord; Const aWidth : Single) : UInt64;
Var
   I      : Integer;
   H      : UInt64;
   LScale : Single;
Begin
H := UInt64(UInt32(THashBobJenkins.GetHashValue(aItem.TemplateName)));
If aItem.Selected Then
   H := H Xor UInt64($A5A5A5A5);
H := H Xor UInt64(Round(aWidth * 4));
LScale := StampRasterScale;
H := H Xor UInt64(Round(LScale * 100));
For I := 0 To Length(aItem.Values) - 1 Do
   H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(THashBobJenkins.GetHashValue(aItem.Values[I])));
H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(aItem.TagInteger));
If aItem.TagString <> '' Then
   H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(THashBobJenkins.GetHashValue(aItem.TagString)));
Result := H;
End;

Function TNeoDataCardHorizontalList.TryDrawStampCache(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aRealIdx : Integer; Const aKey : UInt64) : Boolean;
Var
   LCache : TNeoItemStampCache;
Begin
Result := False;
If (aRealIdx < 0) Or (aRealIdx >= Length(FStampCaches)) Then Exit;
LCache := FStampCaches[aRealIdx];
If (LCache.Picture = Nil) Or (LCache.Key <> aKey) Then Exit;
aCanvas.Save;
Try
   aCanvas.Translate(aRect.Left, aRect.Top);
   aCanvas.DrawPicture(LCache.Picture);
Finally
   aCanvas.Restore;
   End;
Result := True;
End;

Procedure TNeoDataCardHorizontalList.PaintDataItemStamp(Const aCanvas : ISkCanvas; aCard : TNeoDataCard; Var aItem : TNeoDataItemRecord; Const aRealIdx : Integer; Const aRect : TRectF; Const aItemWidth : Single; Const aAllowCache : Boolean);
Var
   LKey      : UInt64;
   LScale    : Single;
   LPad      : Single;
   LStroke   : Single;
   LBodyW    : Single;
   LBodyH    : Single;
   LRecorder : ISkPictureRecorder;
   LPicture  : ISkPicture;
   LTarget   : ISkCanvas;
   LUseCache : Boolean;
Begin
{ Carimbo vetorial via ISkPicture: grava os comandos Skia uma unica vez por item
  (sem rasterizacao em CPU, sem alocacao de bitmaps 3x e sem upload de textura por card). }
LScale := StampRasterScale;
LStroke := 0;
If (aCard.PropBdStyle <> TBrushKind.None) And (aCard.PropBdWidth > 0) Then
   LStroke := (aCard.PropBdWidth * 0.5) + (1 / LScale);
LPad   := Max(aCard.OuterShadowPad, LStroke);
LBodyW := Max(1, aRect.Width);
LBodyH := Max(1, aRect.Height);

LKey := BuildStampKey(aItem, aItemWidth);
LKey := LKey Xor UInt64(Round(LBodyH * 4));
LKey := LKey Xor UInt64(Round(LPad * 4));
LUseCache := aAllowCache And (Not aCard.PropPlaceholder);
If LUseCache And TryDrawStampCache(aCanvas, aRect, aRealIdx, LKey) Then
   Exit;

LRecorder := Nil;
If LUseCache Then
   Begin
   LRecorder := TSkPictureRecorder.Create;
   LTarget   := LRecorder.BeginRecording(RectF(-LPad, -LPad, LBodyW + LPad, LBodyH + LPad));
   If LTarget = Nil Then
      Begin
      LUseCache := False;
      LTarget   := aCanvas;
      End;
   End
Else
   LTarget := aCanvas;

aCard.BeginStamp;
Try
   aItem.ItemIndex := aRealIdx;
   aCard.SetItemContext(aItem);
   aCard.PropSelected := aItem.Selected;
   aCard.ApplyItemValues(aItem.Values);
   aCard.ApplyCalculate;
   If aCard.HasDynamicHeightFields Or aCard.PropAutoHeight Then
      aCard.EnsureItemLayout(aItem.Values, LBodyW, 0, aRealIdx)
   Else
      aCard.EnsureStampGeometry(LBodyW);
   If (Not SameValue(aCard.PropWidth, LBodyW, 0.05)) Or
      (Not SameValue(aCard.PropHeight, LBodyH, 0.05)) Or
      aCard.NeedsLayout Then
      Begin
      aCard.PropWidth  := LBodyW;
      aCard.PropHeight := LBodyH;
      aCard.ForceAlign;
      End;
   If TrySyncItemHeight(aRealIdx, aItem, aCard, LBodyW) Then
      FLayoutDirty := True;

   LTarget.Save;
   Try
      If Not LUseCache Then
         LTarget.Translate(aRect.Left, aRect.Top);
      aCard.PaintCardBackground(LTarget, aItem.Selected);
      aCard.RenderCard(LTarget, aRealIdx, aItem.Values, aItem.Selected, False);
   Finally
      LTarget.Restore;
      End;
Finally
   aCard.EndStamp;
   End;

If LUseCache And (LRecorder <> Nil) Then
   Begin
   LPicture := LRecorder.FinishRecording;
   EnsureStampCacheCapacity(aRealIdx);
   FStampCaches[aRealIdx].Picture := LPicture;
   FStampCaches[aRealIdx].Key     := LKey;
   If LPicture <> Nil Then
      Begin
      aCanvas.Save;
      Try
         aCanvas.Translate(aRect.Left, aRect.Top);
         aCanvas.DrawPicture(LPicture);
      Finally
         aCanvas.Restore;
         End;
      End;
   End;
End;

Procedure TNeoDataCardHorizontalList.PrefetchListImages;
Var
   I         : Integer;
   LRealIdx  : Integer;
   LItem     : TNeoDataItemRecord;
   LCard     : TNeoDataCard;
   LLimit    : Integer;
Begin
LLimit := FItemsShow.Count;
If LLimit > 48 Then LLimit := 48;
For I := 0 To LLimit - 1 Do
   Begin
   LRealIdx := FItemsShow[I];
   LItem    := FItems[LRealIdx];
   If LItem.Kind <> TNeoListItemKind.likData Then Continue;
   LCard := Template(LItem.TemplateName);
   If Assigned(LCard) Then
      LCard.PrefetchItemImages(LItem.Values);
   End;
End;

Function TNeoDataCardHorizontalList.Count : Integer;
Begin
Result := FItemsShow.Count;
End;

Function TNeoDataCardHorizontalList.GetItem(Const aIndex : Integer) : TNeoDataItemRecord;
Begin
If (aIndex >= 0) And (aIndex < FItemsShow.Count) Then
   Result := ItemAt(FItemsShow[aIndex])
Else
   Raise Exception.Create('Index out of bounds in TNeoDataCardHorizontalList.GetItem');
End;

Function TNeoDataCardHorizontalList.RemoveItem(Const aIndex : Integer) : TNeoDataCardHorizontalList;
Var
   LRealIdx : Integer;
   LCard    : TNeoCard;
Begin
Result := Self;
If (aIndex >= 0) And (aIndex < FItemsShow.Count) Then
   Begin
   LRealIdx := FItemsShow[aIndex];
   If FItems[LRealIdx].CardWidget Is TNeoCard Then
      LCard := TNeoCard(FItems[LRealIdx].CardWidget)
   Else
      LCard := Nil;
   FItems.Delete(LRealIdx);
   DetachCardIfUnused(LCard);
   If FUpdateCount = 0 Then ApplySearch; 
   End;
End;

end.
