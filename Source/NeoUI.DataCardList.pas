unit NeoUI.DataCardList;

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

   TNeoDataCardList = Class;

   INeoDSLDataCardList = interface
      ['{C0E10016-5A10-4E21-9B01-000000000016}']
      Function ItemHeight(Const aValue : Single) : TNeoDataCardList;
      Function Spacing(Const aValue : Single) : TNeoDataCardList;
      Function TopMargin(Const aValue : Single) : TNeoDataCardList;
      Function BottomMargin(Const aValue : Single) : TNeoDataCardList;
      Function StickyHeaders(Const aValue : Boolean) : TNeoDataCardList;
      Function Loading(Const aValue : Boolean) : TNeoDataCardList;
      Function LoadingColor(Const aValue : TAlphaColor) : TNeoDataCardList;
      Function PullTop(Const aValue : Boolean = True) : TNeoDataCardList;
      Function PullBottom(Const aValue : Boolean = True) : TNeoDataCardList;
      Function PullTopInertial(Const aValue : Boolean = True) : TNeoDataCardList;
      Function PullBottomInertial(Const aValue : Boolean = True) : TNeoDataCardList;
      Function InertialFriction(Const aValue : Single) : TNeoDataCardList;
      Function SelectionNone : TNeoDataCardList;
      Function SelectionUnic : TNeoDataCardList;
      Function SelectionMulti : TNeoDataCardList;
   End;

   TNeoDataCardList = Class(TNeoWidget, INeoPhysicalInertiaListener, INeoTouch, INeoTouchAxis, INeoCardHost, INeoScrollHost, INeoScrollBarConfigurable, INeoScrollChain, INeoDSLDataCardList)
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
      FTopMargin      : Single;
      FBottomMargin   : Single;
      FItemHeight     : Single;
      FScrollPosY     : Single;
      FContentHeight  : Single;
      FSlideOffset    : Single;
      FStickyOffset   : Single;
      FFriction       : Single;
      FIsLoading      : Boolean;
      FStickyHeaders  : Boolean;
      FIsSliding      : Boolean;
      FIsScrolling    : Boolean;
      FPullTop            : Boolean;
      FPullBottom         : Boolean;
      FPullTopInertial    : Boolean;
      FPullBottomInertial : Boolean;
      FInPullTop          : Boolean;
      FInPullBottom       : Boolean;
      FLayoutDirty    : Boolean;
      FLayoutQueued   : Boolean;
      FInLayoutUpdate : Boolean;
      FLoader         : TNeoLoadingIndicator;
      FOnCardClick    : TProc<TNeoDataItemRecord>;
      FOnCardTemplate : TProc<TNeoDataCard>;
      FOnCalculateCard: TProc<TNeoCard>;
      FOnPullTop      : TProc<TNeoDataCardList>;
      FOnPullBottom   : TProc<TNeoDataCardList>;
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
      FScrollBarBuilder    : TNeoScrollBarBuilder<TNeoDataCardList>;
      FStampCaches         : TArray<TNeoItemStampCache>;
      FStampContentWidth   : Single;
      FForceBreakNext      : Boolean;
      FMaxItemHeight       : Single;
      Procedure ClearStampCaches;
      Procedure SyncTemplateTheme;
      Procedure EnsureStampCacheCapacity(Const aRealIdx : Integer);
      Function  StampRasterScale : Single;
      Function  BuildStampKey(Const aItem : TNeoDataItemRecord; Const aWidth : Single) : UInt64;
      Function  TryDrawStampCache(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aRealIdx : Integer; Const aKey : UInt64) : Boolean;
      Procedure PaintDataItemStamp(Const aCanvas : ISkCanvas; aCard : TNeoDataCard; Var aItem : TNeoDataItemRecord; Const aRealIdx : Integer; Const aRect : TRectF; Const aItemWidth : Single; Const aAllowCache : Boolean);
      Procedure SetScrollPosY(Const aValue : Single);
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
      Procedure PaintPullIndicator(Const aCanvas : ISkCanvas);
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
      Function  GetContentWidth : Single;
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
      procedure TestListPull(Const aFromInertia : Boolean = False);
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
      Function Role : TNeoRoleBuilder<TNeoDataCardList>; Overload;
      Function Panel : TNeoPanelKindBuilder<TNeoDataCardList>;

      Function RegisterTemplate(Const aName : String; Const aCard : TNeoDataCard)              : TNeoDataCardList;
      Function BeginUpdate                                              : TNeoDataCardList;
      Function EndUpdate                                                : TNeoDataCardList;
      Function AddData         (Const aData : TArray<String>)                                 : TNeoDataCardList; Overload;
      Function AddData         (Const aTemplateName : String; Const aValues : TArray<String>) : TNeoDataCardList; Overload;
      Function AddCard         (Const aCard : TNeoCard)                                       : TNeoDataCardList; Overload;
      Function AddCard         (Const aCardName : String)                                     : TNeoDataCardList; Overload;
      Function BreakLine                                                                      : TNeoDataCardList;
      Function TagInteger      (Const aValue : Integer)                                       : TNeoDataCardList;
      Function TagFloat        (Const aValue : Single)                                        : TNeoDataCardList;
      Function TagObject       (Const aValue : TObject)                                       : TNeoDataCardList;
      Function TagString       (Const aValue : String)                                        : TNeoDataCardList;
      Function Clear                                                                          : TNeoDataCardList;
      Function Template        (Const aName : String = '')                                    : TNeoDataCard;
      Function ItemHeight      (Const aValue : Single)                                        : TNeoDataCardList;
      Function Spacing         (Const aValue : Single)                                        : TNeoDataCardList;
      Function TopMargin       (Const aValue : Single)                                        : TNeoDataCardList;
      Function BottomMargin    (Const aValue : Single)                                        : TNeoDataCardList;
      Function StickyHeaders   (Const aValue : Boolean)                                       : TNeoDataCardList;
      Function Loading         (Const aValue : Boolean)                                       : TNeoDataCardList;
      Function LoadingColor    (Const aValue : TAlphaColor)                                   : TNeoDataCardList;
      Function PullTop            (Const aValue : Boolean = True)                                : TNeoDataCardList;
      Function PullBottom         (Const aValue : Boolean = True)                                : TNeoDataCardList;
      Function PullTopInertial    (Const aValue : Boolean = True)                                : TNeoDataCardList;
      Function PullBottomInertial (Const aValue : Boolean = True)                                : TNeoDataCardList;
      Function StartPull       (Const aTop   : Boolean = True)                                : TNeoDataCardList;
      Function StopPull                                                                       : TNeoDataCardList;
      Function OnPullTop       (Const aProc  : TProc<TNeoDataCardList>)                       : TNeoDataCardList;
      Function OnPullBottom    (Const aProc  : TProc<TNeoDataCardList>)                       : TNeoDataCardList;
      Function OnCardClick     (Const aProc  : TProc<TNeoDataItemRecord>)                     : TNeoDataCardList;
      Function OnCardTemplate  (Const aProc  : TProc<TNeoDataCard>)                           : TNeoDataCardList;
      Function OnCalculateCard (Const aProc  : TProc<TNeoCard>)                               : TNeoDataCardList;
      Function InertialFriction(Const aValue : Single)                                        : TNeoDataCardList;
      Function ScrollBar                                                                      : TNeoScrollBarBuilder<TNeoDataCardList>;
      Function ScrollToTop   (Const aAnimate : Boolean = False)                               : TNeoDataCardList;
      Function ScrollToEnd   (Const aAnimate : Boolean = False)                               : TNeoDataCardList;
      Function ScrollTo      (Const aPos : Single; Const aAnimate : Boolean = False)          : TNeoDataCardList;
      Function SelectionNone                                                                  : TNeoDataCardList;
      Function SelectionUnic                                                                  : TNeoDataCardList;
      Function SelectionMulti                                                                 : TNeoDataCardList;
      Function SelectAll                                                                      : TNeoDataCardList;
      Function ClearSelections                                                                : TNeoDataCardList;
      Function SetSelected(Const aIndex : Integer; Const aSelected : Boolean)                 : TNeoDataCardList;
      Function GetSelected(Const aIndex : Integer)                                            : Boolean;
      Function Search(Const aQuery : String)                                                  : TNeoDataCardList;
      Procedure ApplySearch;
      Function Count         : Integer;
      Function SelectedCount : Integer;
      Function FirstSelection                                                                 : TNeoDataItemRecord;
      Function NextSelection                                                                  : TNeoDataItemRecord;
      Function ItemAt(Const aIndex : Integer) : TNeoDataItemRecord;
      Function GetItem(Const aIndex : Integer) : TNeoDataItemRecord;
      Function RemoveItem(Const aIndex : Integer)                                             : TNeoDataCardList;
      Procedure RestorePosition;
      Procedure RequestLayoutUpdate;

      Function OnSelected(Const aEvent : TNotifyEvent)                                        : TNeoDataCardList; Overload;
      Function OnSelected(Const aEvent : TProc<TObject>)                                      : TNeoDataCardList; Overload;

      Property PropItems    : TList<TNeoDataItemRecord> Read FItems;
      Property PropOnSelect : TNotifyEvent              Read FOnSelected Write FOnSelected;
   End;

   TNeoDataCardAccessor = Class(TNeoDataCard);


implementation


uses
   NeoUI.Ani,
   NeoUI.Style.Neumorphism,
   NeoUI.Widget;

function TNeoDataCardList.ItemAt(const aIndex: Integer): TNeoDataItemRecord;
begin
if (aIndex >= 0) and (aIndex < FItems.Count) then
   begin
   Result := FItems[aIndex];
   Result.ItemIndex := aIndex;
   end
else
   Result := TNeoDataItemRecord.NilItem;
end;

{ TNeoDataCardList }

Constructor TNeoDataCardList.Create;
Begin
FTemplates     := TObjectDictionary<String, TNeoDataCard>.Create([doOwnsValues]);
FItems         := TList<TNeoDataItemRecord>.Create;
FItemsShow     := TList<Integer>.Create;
FCardWidgets   := TList<TNeoCard>.Create;
FVisibleCards  := TList<TNeoCard>.Create;
FSearchQuery   := '';
FSelectionMode := TNeoSelectionMode.smNone;
FSpacing       := 8;
FTopMargin     := 0;
FBottomMargin  := 0;
FItemHeight    := 80;
FFriction      := 2.0;
FScrollPosY    := 0;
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
FMaxItemHeight        := 0;
FIsLoading     := False;
FPullTop            := False;
FPullBottom         := False;
FPullTopInertial    := False;
FPullBottomInertial := False;
FStickyHeaders      := False;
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

Destructor TNeoDataCardList.Destroy;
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

Procedure TNeoDataCardList.CancelPullAnimations;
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

Procedure TNeoDataCardList.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
FBgColor := TAlphaColors.White;
End;

Procedure TNeoDataCardList.SyncTemplateTheme;
Var
   LCard : TNeoDataCard;
Begin
For LCard In FTemplates.Values Do
   Begin
   LCard.SetRole(FRole);
   LCard.SetPanelKind(FPanelSlot);
   End;
End;

Procedure TNeoDataCardList.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
If PropUseThemeBackground And (Not FLockFill) Then
   FBgColor := PanelSurface.Background.Color;
SyncTemplateTheme;
ClearStampCaches;
InvalidateControl;
End;

Function TNeoDataCardList.Role : TNeoRoleBuilder<TNeoDataCardList>;
Begin
Result := TNeoRoleBuilder<TNeoDataCardList>.Create(Self);
End;

Function TNeoDataCardList.Panel : TNeoPanelKindBuilder<TNeoDataCardList>;
Begin
Result := TNeoPanelKindBuilder<TNeoDataCardList>.Create(Self);
End;

Procedure TNeoDataCardList.OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
Var
   LDeltaY      : Single;
   LMaxScroll   : Single;
   LResistance  : Single;
Begin
If FScrollAniID > -1 Then Exit; { Prote��o: descarta eventos atrasados se o Animator j� assumiu o eixo. }

LDeltaY := aNewPosition.Y - FLastPos.Y;
If Abs(LDeltaY) > 0 Then
   Begin
   LMaxScroll  := Max(0, FContentHeight - PropHeight);
   LResistance := 1.0;

   { Se estiver em overscroll, aplica resist�ncia el�stica }
   If (FScrollPosY < 0) Or (FScrollPosY > LMaxScroll) Then
      Begin
      LResistance := 0.5;
      { Se estiver em in�rcia e fora dos limites, aumenta a fric��o para parar r�pido e deixar a mola atuar }
      If Not FIsScrolling Then FInertia.Friction(10.0);
      End
   Else
      Begin
      If Not FIsScrolling Then FInertia.Friction(FFriction);
      End;

   SetScrollPosY(FScrollPosY - (LDeltaY * LResistance));
   
   { Durante a in�rcia (Not FIsScrolling), se atingirmos um limite cr�tico, 
     paramos a in�rcia e iniciamos o retorno imediatamente para evitar o lag. }
   If Not FIsScrolling Then
      Begin
      If (FScrollPosY < -100) Or (FScrollPosY > LMaxScroll + 100) Then
         Begin
         SetScrollPosY(Max(-100, Min(LMaxScroll + 100, FScrollPosY)));
         FInertia.Stop;
         TestListPull(True);
         CheckOverscroll;
         End;
      End
   Else
      Begin
      { Limite m�ximo de arraste manual }
      If FScrollPosY < -150 Then SetScrollPosY(-150);
      If FScrollPosY > LMaxScroll + 150 Then SetScrollPosY(LMaxScroll + 150);
      End;
       
   FLastPos := aNewPosition;
   InvalidateControl;
   End;
End;

Procedure TNeoDataCardList.OnPhysicalInertiaStopped;
Begin
TestListPull(True);
CheckOverscroll;
End;

Procedure TNeoDataCardList.OnTemplateInvalidate(Sender : TObject);
Begin
ClearStampCaches;
InvalidateControl;
End;

Procedure TNeoDataCardList.OnTemplateImageLoaded(Const aImagePath : String);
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

Procedure TNeoDataCardList.CheckOverscroll;
Var
   LMaxScroll : Single;
   LTarget    : Single;
Begin
LMaxScroll := Max(0, FContentHeight - PropHeight);
LTarget    := FScrollPosY;
If FScrollPosY < 0 Then 
   LTarget := 0
Else 
   If FScrollPosY > LMaxScroll Then 
      LTarget := LMaxScroll;
If LTarget <> FScrollPosY Then
   Begin
   If FScrollAniID > -1 Then Exit; { Evita reiniciar a anima��o se j� estiver retornando }
   FInertia.Stop; { Interrompe qualquer movimento f�sico antes de animar o retorno }
   FScrollAniID := TNeoAnimator.Setup
      .Duration(0.3)
      .Interpolation.Quintic
      .AniType.EaseOut
      .StartFrom(FScrollPosY)
      .FinishAt(LTarget)
      .AnimateFloat(
         Procedure(aID : Integer; aValue : Single)
         Begin
         SetScrollPosY(aValue);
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

Function TNeoDataCardList.TouchControl : TNeoTouchControl;
Begin
Result := TNeoTouchControl.tcScroll;
End;

Function TNeoDataCardList.CanHandleDrag(Const aDx, aDy : Single) : Boolean;
Begin
Result := Abs(aDy) >= (Abs(aDx) * 0.8);
End;

Function TNeoDataCardList.RegisterTemplate(Const aName : String; Const aCard : TNeoDataCard) : TNeoDataCardList;
Begin
Result := Self;
If Assigned(aCard) Then
   Begin
   aCard.PropName      := aName;
   aCard.OnInvalidate  := OnTemplateInvalidate;
   aCard.OnImageLoaded := OnTemplateImageLoaded;
   aCard.SetRole(FRole);
   aCard.SetPanelKind(FPanelSlot);
   FTemplates.AddOrSetValue(aName, aCard);
   End;
End;

Function TNeoDataCardList.AddData(Const aData : TArray<String>) : TNeoDataCardList;
Begin
Result := AddData('', aData);
End;

Function TNeoDataCardList.AddData(Const aTemplateName : String; Const aValues : TArray<String>) : TNeoDataCardList;
Var
   LItem : TNeoDataItemRecord;
Begin
Result             := Self;
LItem              := TNeoDataItemRecord.NilItem;
LItem.TemplateName := aTemplateName;
LItem.Values       := aValues;
LItem.ForceBreak   := FForceBreakNext;
FForceBreakNext    := False;
FItems.Add(LItem);

If FUpdateCount = 0 Then
   ApplySearch;
End;

Function TNeoDataCardList.AddCard(Const aCard : TNeoCard) : TNeoDataCardList;
Var
   LItem : TNeoDataItemRecord;
Begin
Result := Self;
If Not Assigned(aCard) Then Exit;

LItem            := TNeoDataItemRecord.NilItem;
LItem.Kind       := TNeoListItemKind.likCard;
LItem.CardWidget := aCard;
LItem.ItemIndex  := FItems.Count;
LItem.ForceBreak := FForceBreakNext;
FForceBreakNext  := False;
FItems.Add(LItem);
aCard.PropItemIndex := LItem.ItemIndex;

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

Function TNeoDataCardList.AddCard(Const aCardName : String) : TNeoDataCardList;
Begin
Result := AddCard(Widget.Card(aCardName));
End;

Function TNeoDataCardList.BreakLine : TNeoDataCardList;
Begin
Result := Self;
FForceBreakNext := True;
End;

Function TNeoDataCardList.ResolveSlotColumns(Const aItem : TNeoDataItemRecord) : Integer;
Begin
Case aItem.Kind Of
   TNeoListItemKind.likCard:
      If aItem.CardWidget Is TNeoCard Then
         Exit(Max(1, TNeoCard(aItem.CardWidget).PropColumns));
Else
   If Assigned(Template(aItem.TemplateName)) Then
      Exit(Max(1, Template(aItem.TemplateName).PropColumns));
End;
Result := 1;
End;

Function TNeoDataCardList.ResolveSlotHeight(Const aItem : TNeoDataItemRecord) : Single;
Var
   LCard : TNeoDataCard;
   LCols : Integer;
   LColW : Single;
Begin
Case aItem.Kind Of
   TNeoListItemKind.likCard:
      If aItem.CardWidget Is TNeoCard Then
         Exit(TNeoCard(aItem.CardWidget).PropHeight);
Else
   If Assigned(Template(aItem.TemplateName)) Then
      Begin
      LCard := Template(aItem.TemplateName);
      If LCard.HasDynamicHeightFields Then
         Begin
         LCols := ResolveSlotColumns(aItem);
         LColW := (GetContentWidth - (FSpacing * (LCols + 1))) / LCols;
         Exit(LCard.ResolveHeightForWidth(aItem.Values, LColW));
         End;
      Exit(LCard.PropHeight);
      End;
End;
Result := FItemHeight;
End;

Function TNeoDataCardList.ResolveSlotType(Const aItem : TNeoDataItemRecord) : TNeoDataCardType;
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

Function TNeoDataCardList.ResolveSlotSelectable(Const aItem : TNeoDataItemRecord) : Boolean;
Begin
Case aItem.Kind Of
   TNeoListItemKind.likCard:
      Result := (aItem.CardWidget Is TNeoCard) And TNeoCard(aItem.CardWidget).PropSelectable;
Else
   Result := Template(aItem.TemplateName).PropSelectable;
End;
End;

Procedure TNeoDataCardList.ApplyItemSelection(Const aRealIdx : Integer; Const aSelectable : Boolean);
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

Function TNeoDataCardList.TagInteger(Const aValue : Integer) : TNeoDataCardList;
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

Function TNeoDataCardList.TagFloat(Const aValue : Single) : TNeoDataCardList;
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

Function TNeoDataCardList.TagObject(Const aValue : TObject) : TNeoDataCardList;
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

Function TNeoDataCardList.TagString(Const aValue : String) : TNeoDataCardList;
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

Function TNeoDataCardList.BeginUpdate : TNeoDataCardList;
Begin
Result := Self;
Inc(FUpdateCount);
End;

Function TNeoDataCardList.EndUpdate : TNeoDataCardList;
Begin
Result := Self;
If FUpdateCount > 0 Then Dec(FUpdateCount);
If FUpdateCount = 0 Then ApplySearch;
End;

Function TNeoDataCardList.Clear : TNeoDataCardList;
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
FScrollPosY := 0;
ClearStampCaches;
UpdateLayout;
InvalidateControl;
End;

Procedure TNeoDataCardList.DetachCardIfUnused(aCard : TNeoCard);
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

Function TNeoDataCardList.Template(Const aName : String = '') : TNeoDataCard;
Begin
If Not FTemplates.TryGetValue(aName, Result) Then
   Result := FTemplates[''];
End;

Function TNeoDataCardList.ItemHeight(Const aValue : Single) : TNeoDataCardList;
Begin
Result := Self;
If FItemHeight <> aValue Then
   Begin
   FItemHeight := aValue;
   UpdateLayout;
   InvalidateControl;
   End;
End;

Function TNeoDataCardList.Spacing(Const aValue : Single) : TNeoDataCardList;
Begin
Result := Self;
If FSpacing <> aValue Then
   Begin
   FSpacing := aValue;
   UpdateLayout;
   InvalidateControl;
   End;
End;

Function TNeoDataCardList.TopMargin(Const aValue : Single) : TNeoDataCardList;
Var
   LValue : Single;
Begin
Result := Self;
LValue := Max(0, aValue);
If FTopMargin <> LValue Then
   Begin
   FTopMargin := LValue;
   UpdateLayout;
   InvalidateControl;
   End;
End;

Function TNeoDataCardList.BottomMargin(Const aValue : Single) : TNeoDataCardList;
Var
   LValue : Single;
Begin
Result := Self;
LValue := Max(0, aValue);
If FBottomMargin <> LValue Then
   Begin
   FBottomMargin := LValue;
   UpdateLayout;
   InvalidateControl;
   End;
End;

Function TNeoDataCardList.StickyHeaders(Const aValue : Boolean) : TNeoDataCardList;
Begin
Result := Self;
FStickyHeaders := aValue;
InvalidateControl;
End;

function TNeoDataCardList.Loading(const aValue : Boolean) : TNeoDataCardList;
begin
Result := Self;
If aValue Then StartPull(True) Else StopPull;
end;

Function TNeoDataCardList.LoadingColor(Const aValue: TAlphaColor): TNeoDataCardList;
Begin
Result := Self;
FLoader.IndicatorColor(aValue);
End;

Function TNeoDataCardList.PullTop(Const aValue : Boolean) : TNeoDataCardList;
Begin
Result   := Self;
FPullTop := aValue;
End;

Function TNeoDataCardList.PullBottom(Const aValue : Boolean) : TNeoDataCardList;
Begin
Result      := Self;
FPullBottom := aValue;
End;

Function TNeoDataCardList.PullTopInertial(Const aValue : Boolean) : TNeoDataCardList;
Begin
Result           := Self;
FPullTopInertial := aValue;
End;

Function TNeoDataCardList.PullBottomInertial(Const aValue : Boolean) : TNeoDataCardList;
Begin
Result              := Self;
FPullBottomInertial := aValue;
End;

Function TNeoDataCardList.StartPull(Const aTop : Boolean) : TNeoDataCardList;
Begin
Result := Self;
FIsLoading := True;
FInPullTop := aTop;
FInPullBottom := Not aTop;
FLoader.PropParent := Self;
If aTop Then
   FLoader.Pos((PropWidth - FLoader.PropWidth) / 2, -FLoader.PropHeight)
Else
   FLoader.Pos((PropWidth - FLoader.PropWidth) / 2, PropHeight);
FLoader.Visible(True);
FLoader.Start;
End;

Function TNeoDataCardList.StopPull : TNeoDataCardList;
Begin
Result := Self;
FLoader.Stop;
FLoader.Visible(False);
FIsLoading := False;
FInPullTop := False;
FInPullBottom := False;
End;

Function TNeoDataCardList.OnPullTop(Const aProc : TProc<TNeoDataCardList>) : TNeoDataCardList;
Begin
Result     := Self;
FOnPullTop := aProc;
End;

Function TNeoDataCardList.OnPullBottom(Const aProc : TProc<TNeoDataCardList>) : TNeoDataCardList;
Begin
Result        := Self;
FOnPullBottom := aProc;
End;

Procedure TNeoDataCardList.SetScrollPosY(Const aValue : Single);
Var
   LMaxScroll : Single;
Begin
If FScrollPosY = aValue Then Exit;
FScrollPosY := aValue;

LMaxScroll := Max(0, FContentHeight - PropHeight);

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
               .Pos((PropWidth-Floader.PropWidth)/2, -Floader.PropHeight)
               .Visible(True);
            End;
         end
      Else
         Begin
         FLoader.Y(Abs(aValue) - FLoader.PropWidth);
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
               .Pos((PropWidth-Floader.PropWidth)/2, PropHeight)
               .Visible(True);
            End;
         end
      Else
         Begin
         FLoader.Y(PropHeight - (aValue - LMaxScroll));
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

Function TNeoDataCardList.GetContentWidth : Single;
Begin
Result := PropWidth;
If FScrollBarInset And Assigned(FScrollBar) And FScrollBar.NeedsScrollBar Then
   Result := Result - FScrollBar.ReservedWidth;
End;

Function TNeoDataCardList.GetScrollPos : Single;
Begin
Result := FScrollPosY;
End;

Function TNeoDataCardList.GetContentHeight : Single;
Begin
Result := FContentHeight;
End;

Function TNeoDataCardList.GetViewportHeight : Single;
Begin
Result := PropHeight;
End;

Procedure TNeoDataCardList.SetScrollPos(const aValue : Single);
Begin
SetScrollPosY(aValue);
End;

Procedure TNeoDataCardList.InvalidateHost;
Begin
InvalidateControl;
End;

Function TNeoDataCardList.CanAcceptChainedScroll : Boolean;
Begin
Result := FContentHeight > PropHeight + 0.5;
End;

Procedure TNeoDataCardList.ApplyChainedScrollDelta(Const aDeltaY : Single);
Var
   LMax : Single;
   LNew : Single;
Begin
If Abs(aDeltaY) < 0.01 Then Exit;
{ Para fling anterior da List — o pan passa a ser dirigido pelo filho. }
FInertia.Stop;
LMax := GetMaxScrollPos;
LNew := Max(0, Min(LMax, FScrollPosY - aDeltaY));
If SameValue(LNew, FScrollPosY, 0.01) Then Exit;
{ Clamp duro — sem overscroll/pull neste caminho. }
SetScrollPosY(LNew);
End;

Procedure TNeoDataCardList.ApplyChainedFling(Const aVelocityY : Single);
Var
   LStart : TPointF;
Begin
If Abs(aVelocityY) < 10 Then Exit;
If Not CanAcceptChainedScroll Then Exit;
FIsScrolling := False;
FIsSliding := False;
LStart := PointF(0, 0);
FLastPos := LStart;
FInertia.Friction(FFriction).StartFling(PointF(0, aVelocityY), LStart);
End;

Procedure TNeoDataCardList.StopChainedScroll;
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

Function TNeoDataCardList.GetMaxScrollPos : Single;
Begin
Result := Max(0, FContentHeight - PropHeight);
End;

Procedure TNeoDataCardList.ScrollToPos(Const aTarget : Single; Const aAnimate : Boolean);
Var
   LTarget : Single;
Begin
LTarget := Max(0, Min(GetMaxScrollPos, aTarget));
If SameValue(FScrollPosY, LTarget, 0.5) Then Exit;

FInertia.Stop;
If FScrollAniID > -1 Then
   Begin
   TNeoAnimator.FreeAnimation(FScrollAniID);
   FScrollAniID := -1;
   End;

If Not aAnimate Then
   Begin
   SetScrollPosY(LTarget);
   InvalidateControl;
   Exit;
   End;

FScrollAniID := TNeoAnimator.Setup
   .Duration(0.3)
   .Interpolation.Quintic
   .AniType.EaseOut
   .StartFrom(FScrollPosY)
   .FinishAt(LTarget)
   .AnimateFloat(
      Procedure(aID : Integer; aValue : Single)
      Begin
      SetScrollPosY(aValue);
      InvalidateControl;
      End)
   .OnFinish(
      Procedure
      Begin
      FScrollAniID := -1;
      End)
   .Start;
End;

Function TNeoDataCardList.ScrollToTop(Const aAnimate : Boolean) : TNeoDataCardList;
Begin
ScrollToPos(0, aAnimate);
Result := Self;
End;

Function TNeoDataCardList.ScrollToEnd(Const aAnimate : Boolean) : TNeoDataCardList;
Begin
ScrollToPos(GetMaxScrollPos, aAnimate);
Result := Self;
End;

Function TNeoDataCardList.ScrollTo(Const aPos : Single; Const aAnimate : Boolean) : TNeoDataCardList;
Begin
ScrollToPos(aPos, aAnimate);
Result := Self;
End;

Procedure TNeoDataCardList.DestroyScrollBar;
Begin
If FScrollBar = Nil Then Exit;
RemoveChild(FScrollBar);
FScrollBar.Free;
FScrollBar := Nil;
End;

Procedure TNeoDataCardList.EnsureScrollBar;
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
      .Inset(FScrollBarInset)
      .AutoHide(FScrollBarAutoHide)
      .PresentTime(FScrollBarPresentTime)
      .HitTest(False);
   Child(FScrollBar);
   FScrollBar.BringToFront;
   End;
End;

Procedure TNeoDataCardList.SyncScrollBar;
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

Function TNeoDataCardList.ScrollBar : TNeoScrollBarBuilder<TNeoDataCardList>;
Begin
FScrollBarBuilder.Free;
FScrollBarBuilder := TNeoScrollBarBuilder<TNeoDataCardList>.Create(Self);
Result := FScrollBarBuilder;
End;

Procedure TNeoDataCardList.ApplyScrollBar(Const aKind : TNeoScrollBarKind;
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

function TNeoDataCardList.OnCardClick(const aProc : TProc<TNeoDataItemRecord>) : TNeoDataCardList;
begin
Result       := Self;
FOnCardClick := aProc;
end;

Procedure TNeoDataCardList.ScheduleLayout;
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

Procedure TNeoDataCardList.NotifyCardLayout(aCard: TObject);
Begin
If aCard = Nil Then Exit;
ScheduleLayout;
End;

Procedure TNeoDataCardList.NotifyCardClick(aCard: TObject);
Var
   LCard : TNeoCard;
   LItem : TNeoDataItemRecord;
   LIdx  : Integer;
   I     : Integer;
Begin
If Not (aCard Is TNeoCard) Then Exit;
LCard := TNeoCard(aCard);
LIdx  := LCard.PropItemIndex;
If (LIdx < 0) Or (LIdx >= FItems.Count) Or (FItems[LIdx].CardWidget <> LCard) Then
   Begin
   LIdx := -1;
   For I := 0 To FItems.Count - 1 Do
      If FItems[I].CardWidget = LCard Then
         Begin
         LIdx := I;
         Break;
         End;
   End;
If (LIdx < 0) Or (LIdx >= FItems.Count) Then Exit;
LCard.PropItemIndex := LIdx;
If Assigned(FOnCardClick) Then
   Begin
   LItem           := FItems[LIdx];
   LItem.ItemIndex := LIdx;
   FOnCardClick(LItem);
   End;
End;

Function TNeoDataCardList.OnCardTemplate(Const aProc : TProc<TNeoDataCard>) : TNeoDataCardList;
Begin
Result          := Self;
FOnCardTemplate := aProc;
If Assigned(FOnCardTemplate) Then FOnCardTemplate(Template(''));
End;

Function TNeoDataCardList.OnCalculateCard(Const aProc : TProc<TNeoCard>) : TNeoDataCardList;
Begin
Result := Self;
FOnCalculateCard := aProc;
End;

Function TNeoDataCardList.InertialFriction(Const aValue : Single) : TNeoDataCardList;
Begin
FFriction := aValue;
Result    := Self;
End;

Function TNeoDataCardList.SelectionNone : TNeoDataCardList;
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

Function TNeoDataCardList.SelectionUnic : TNeoDataCardList;
Begin
Result := Self;
FSelectionMode := TNeoSelectionMode.smSingle;
End;

Function TNeoDataCardList.SelectionMulti : TNeoDataCardList;
Begin
Result := Self;
FSelectionMode := TNeoSelectionMode.smMulti;
End;

Function TNeoDataCardList.SelectAll : TNeoDataCardList;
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

Function TNeoDataCardList.ClearSelections : TNeoDataCardList;
Var
   I : Integer;
Begin
Result := Self;
BeginUpdate;
For I := 0 To FItemsShow.Count - 1 Do
   SetSelected(I, False);
EndUpdate;
End;

Function TNeoDataCardList.SetSelected(Const aIndex : Integer; Const aSelected : Boolean) : TNeoDataCardList;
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

Function TNeoDataCardList.SelectedCount : Integer;
Var
   I : Integer;
Begin
Result := 0;
For I := 0 To FItems.Count - 1 Do
   If FItems[I].Selected Then Inc(Result);
End;

Function TNeoDataCardList.FirstSelection : TNeoDataItemRecord;
Begin
FSelectionEnumIndex := -1;
Result := NextSelection;
End;

Function TNeoDataCardList.NextSelection : TNeoDataItemRecord;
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

Function TNeoDataCardList.OnSelected(Const aEvent : TNotifyEvent) : TNeoDataCardList;
Begin
Result      := Self;
FOnSelected := aEvent;
End;

Function TNeoDataCardList.OnSelected(Const aEvent : TProc<TObject>) : TNeoDataCardList;
Begin
Result          := Self;
FOnSelectedAnon := aEvent;
End;

Function TNeoDataCardList.GetSelected(Const aIndex : Integer) : Boolean;
Begin
If (aIndex >= 0) And (aIndex < FItemsShow.Count) Then
   Result := FItems[FItemsShow[aIndex]].Selected
Else
   Result := False;
End;

Procedure TNeoDataCardList.Resize;
Begin
Inherited;
UpdateLayout;
End;

Procedure TNeoDataCardList.RequestLayoutUpdate;
Begin
UpdateLayout;
InvalidateControl;
End;

Procedure TNeoDataCardList.UpdateLayout;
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
FMaxItemHeight := 0;
SetLength(LColEnds, 1);
LColEnds[0] := FTopMargin;

For I := 0 To FItemsShow.Count - 1 Do
   Begin
   LRealIdx  := FItemsShow[I];
   LItem     := FItems[LRealIdx];
   LCols     := ResolveSlotColumns(LItem);
   LIsHeader := ResolveSlotType(LItem) = TNeoDataCardType.ctHeader;

   { Nova faixa: BreakLine, header, ou mudou Columns.
     Mesmo Columns → masonry na coluna com menor Y final (legado). }
   If LPrevCols = 0 Then
      Begin
      SetLength(LColEnds, LCols);
      For C := 0 To High(LColEnds) Do
         LColEnds[C] := FTopMargin;
      End
   Else If LItem.ForceBreak Or LIsHeader Or (LCols <> LPrevCols) Then
      StartBand(LCols);

   If LIsHeader Or (LCols <= 1) Then
      LCol := 0
   Else
      LCol := LowerCol;

   LItem.PosY     := LColEnds[LCol];
   LItem.Height   := ResolveSlotHeight(LItem);
   LItem.ColIndex := LCol;
   LNextY         := LItem.PosY + LItem.Height + FSpacing;
   If LItem.Height > FMaxItemHeight Then
      FMaxItemHeight := LItem.Height;

   If LIsHeader Then
      For C := 0 To High(LColEnds) Do
         LColEnds[C] := LNextY
   Else
      LColEnds[LCol] := LNextY;

   FItems[LRealIdx] := LItem;
   LPrevCols := LCols;
   End;

FContentHeight := HighestNext + FBottomMargin;

{ Previne que o scroll fique pendurado em um vazio aps filtragem ou redimensionamento }
If FScrollPosY > Max(0, FContentHeight - PropHeight) Then
   FScrollPosY := Max(0, FContentHeight - PropHeight);

{ Reposiciona o loader }
If FLoader.PropVisible Then
   Begin
   FLoader.PropX := (PropWidth  - FLoader.PropWidth)  / 2;
   If FItemsShow.Count = 0 Then FLoader.PropY := (PropHeight - FLoader.PropHeight) / 2;
   End;
SyncLiveCards;
SyncScrollBar;
If FScrollBarInset And Assigned(FScrollBar) And (LNeedsBefore <> FScrollBar.NeedsScrollBar) Then
   FLayoutDirty := True;
Finally
FInLayoutUpdate := False;
End;
End;

Function TNeoDataCardList.TrySyncItemHeight(Const aRealIdx : Integer; Var aItem : TNeoDataItemRecord; aCard : TNeoDataCard; Const aWidth : Single) : Boolean;
Var
   LNewH : Single;
Begin
Result := False;
If Not aCard.HasDynamicHeightFields Then Exit;
LNewH := aCard.GetLayoutContentHeight;
If LNewH <= 0 Then Exit;
If SameValue(LNewH, aItem.Height, 0.5) Then Exit;
aItem.Height := LNewH;
FItems[aRealIdx] := aItem;
Result := True;
End;

Function TNeoDataCardList.GetItemIndexAt(Const aX, aY : Single) : Integer;
Var
   I        : Integer;
   LRelY    : Single;
   LItem    : TNeoDataItemRecord;
   LW       : Single;
   LColW    : Single;
   LRealIdx : Integer;
   LHitX    : Single;
   LCols    : Integer;
Begin
Result := -1;
LRelY  := aY + FScrollPosY;

For I := 0 To FItemsShow.Count - 1 Do
   Begin
   LRealIdx := FItemsShow[I];
   LItem    := FItems[LRealIdx];
   If (LRelY >= LItem.PosY) And (LRelY <= LItem.PosY + LItem.Height) Then
      Begin
      LCols := ResolveSlotColumns(LItem);
      LColW := (GetContentWidth - (FSpacing * (LCols + 1))) / LCols;
      
      { Detecta se o X est� dentro da coluna do item }
      LW := LItem.ColIndex * (LColW + FSpacing) + FSpacing;
      LHitX := aX;
      If (I = FStickyIndex) And (Abs(FStickyOffset) > 0.1) Then
         LHitX := aX - FStickyOffset;
      If (LHitX >= LW) And (LHitX <= LW + LColW) Then
         Begin
         Result := I;
         Break;
         End;
      End;
   End;
End;

Function TNeoDataCardList.CalcItemRect(Const aVisibleIndex : Integer; Const aItem : TNeoDataItemRecord; Const aApplySticky : Boolean = True) : TRectF;
Var
   LCols          : Integer;
   LColWidth      : Single;
   LMaxScroll     : Single;
   LSpacingFactor : Single;
   LRenderPosY    : Single;
   LLocalY        : Single;
   LItemX         : Single;
Begin
LCols := ResolveSlotColumns(aItem);
LColWidth := (GetContentWidth - (FSpacing * (LCols + 1))) / LCols;
LMaxScroll := Max(0, FContentHeight - PropHeight);
LSpacingFactor := 1.0;

If FScrollPosY < 0 Then
   LSpacingFactor := 1.0 + (Abs(FScrollPosY) / 1500)
Else If FScrollPosY > LMaxScroll Then
   LSpacingFactor := 1.0 + ((FScrollPosY - LMaxScroll) / 1500);

If FScrollPosY < 0 Then
   LRenderPosY := aItem.PosY * LSpacingFactor
Else If FScrollPosY > LMaxScroll Then
   LRenderPosY := FContentHeight - ((FContentHeight - aItem.PosY) * LSpacingFactor)
Else
   LRenderPosY := aItem.PosY;

LLocalY := LRenderPosY - FScrollPosY;
LItemX := FSpacing + aItem.ColIndex * (LColWidth + FSpacing);

Result := RectF(LItemX, LLocalY, LItemX + LColWidth, LLocalY + aItem.Height);
If aApplySticky and (((aVisibleIndex = FSlideIndex) Or (aVisibleIndex = FStickyIndex)) And (Abs(FSlideOffset) > 0.1)) Then
   Result.Offset(FSlideOffset, 0);
End;

Function TNeoDataCardList.MatchSearchWords(Const aText : String; Const aWords : TArray<String>) : Boolean;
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

Procedure TNeoDataCardList.SyncLiveCards;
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
   LVisibleY := Max(0, Min(Max(0, FContentHeight - PropHeight), FScrollPosY));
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
      If LRect.Bottom <= 0 Then Continue;
      If LRect.Top >= PropHeight Then Break;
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

Procedure TNeoDataCardList.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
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

Procedure TNeoDataCardList.TestListPull(Const aFromInertia : Boolean);
Var
   LMaxScroll : Single;
   LThreshold : Single;
   LCanTop    : Boolean;
   LCanBottom : Boolean;
Begin
If FIsLoading Then
   Exit;

LMaxScroll := Max(0, FContentHeight - PropHeight);
LThreshold := Max(48.0, FLoader.PropHeight);
LCanTop    := FPullTop And ((Not aFromInertia) Or FPullTopInertial);
LCanBottom := FPullBottom And ((Not aFromInertia) Or FPullBottomInertial);

If LCanTop And ((FInPullTop And (FLoader.PropY > 0)) Or (FScrollPosY <= -LThreshold)) Then
   Begin
   StartPull(True);
   If Assigned(FOnPullTop) Then FOnPullTop(Self);
   Exit;
   End;

If LCanBottom And ((FInPullBottom And (FLoader.PropY < PropHeight - FLoader.PropHeight)) Or (FScrollPosY >= LMaxScroll + LThreshold)) Then
   Begin
   StartPull(False);
   If Assigned(FOnPullBottom) Then FOnPullBottom(Self);
   End;
End;

procedure TNeoDataCardList.MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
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

procedure TNeoDataCardList.MouseMove(const aShift : TShiftState; const aX, aY : Single);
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
   If Abs(LDelta.X) > 15 Then
      Begin
      FIsSliding := True;
      If (FSlideIndex = FStickyIndex) Then FDownPos.X := FDownPos.X - FStickyOffset;
      End
   Else If Abs(LDelta.Y) > 15 Then FIsScrolling := True;
   End;
If Not FIsSliding Then FInertia.MouseMove(PointF(aX, aY));
If FIsSliding Then
   Begin
   FSlideOffset := LDelta.X;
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

Procedure TNeoDataCardList.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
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
         LColW := (GetContentWidth - (FSpacing * (LCard.PropColumns + 1))) / LCard.PropColumns;
         LLX   := aX - (FSpacing + LItem.ColIndex * (LColW + FSpacing));
         LLY   := (aY + FScrollPosY) - LItem.PosY;
         If (LIdx = FStickyIndex) Then LLX := LLX - FStickyOffset;
         LCard.PrepareClickContext(LItem, LColW, LItem.Height);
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

procedure TNeoDataCardList.Paint(const aCanvas : ISkCanvas);
begin
inherited Paint(aCanvas);
end;

Procedure TNeoDataCardList.PaintMidground(const aCanvas : ISkCanvas);
Begin
Inherited PaintMidground(aCanvas);
If FCardWidgets.Count > 0 Then
   SyncLiveCards;
aCanvas.Save;
Try
   aCanvas.ClipRect(GetLocalRect, TSkClipOp.Intersect, True);
   RenderList(aCanvas);
   PaintPullIndicator(aCanvas);
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoDataCardList.PaintPullIndicator(Const aCanvas : ISkCanvas);
Var
   LMaxScroll : Single;
   LPullDist  : Single;
   LThreshold : Single;
   LProg      : Single;
   LReady     : Boolean;
   LIsTop     : Boolean;
   LCX, LCY   : Single;
   LRadius    : Single;
   LIconR     : Single;
   LAlpha     : Byte;
   LAngleDeg  : Single;
   LSweepDeg  : Single;
   LBadgeRect : TRectF;
   LArcRect   : TRectF;
   LBgPaint   : ISkPaint;
   LStrokeP   : ISkPaint;
   LFillP     : ISkPaint;
   LPathBld   : ISkPathBuilder;
   LRolePrim  : TNeoRoleDefinition;
   LPanelSpec : TNeoPanelSurfaceSpec;
   LShPreset  : TNeoShadowPreset;
   LShColor   : TAlphaColor;
   LShBlur    : Single;
   LShOffX    : Single;
   LShOffY    : Single;
   LShAlpha   : Byte;
   LBorderClr : TAlphaColor;
   LAccent    : TAlphaColor;
   LIconColor : TAlphaColor;
   LEndRad    : Single;
   LTipX      : Single;
   LTipY      : Single;
   LHeadLen   : Single;
Begin
If (Not FPullTop) And (Not FPullBottom) Then
   Exit;

LMaxScroll := Max(0, FContentHeight - PropHeight);

If FPullTop And (FScrollPosY < -2.0) Then
   Begin
   LIsTop    := True;
   LPullDist := Abs(FScrollPosY);
   End
Else If FPullBottom And (FScrollPosY > LMaxScroll + 2.0) Then
   Begin
   LIsTop    := False;
   LPullDist := FScrollPosY - LMaxScroll;
   End
Else
   Exit;

LThreshold := Max(48.0, FLoader.PropHeight);
LProg      := EnsureRange(LPullDist / LThreshold, 0.0, 1.0);
LReady     := LPullDist >= LThreshold;

LCX := GetContentWidth * 0.5;
If LIsTop Then
   LCY := Min(LPullDist * 0.50, LThreshold * 0.68)
Else
   LCY := PropHeight - Min(LPullDist * 0.50, LThreshold * 0.68);

LRadius := 14.0 + 6.0 * LProg;
LIconR  := LRadius * 0.48;
LAlpha  := Round(EnsureRange(LProg * 1.35, 0.15, 1.0) * 255);

LRolePrim  := NeoTheme.ActiveRole(TNeoRole.nrPrimary);
LPanelSpec := LRolePrim.Panels.Primary;

LAccent := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
If LAccent = TAlphaColors.Null Then
   LAccent := $FF2563EB;

If LReady Then
   LIconColor := LAccent
Else If LRolePrim.Typography.Body.Color <> TAlphaColors.Null Then
   LIconColor := TNeoColors.WithAlpha(LRolePrim.Typography.Body.Color, LAlpha)
Else
   LIconColor := TNeoColors.WithAlpha($FF334155, LAlpha);

LBadgeRect := RectF(LCX - LRadius, LCY - LRadius, LCX + LRadius, LCY + LRadius);

aCanvas.Save;
Try
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      Begin
      TNeoNeu.DrawRaisedRect(aCanvas, LBadgeRect, LRadius, TNeoNeuDepth.ndNormal);
      End
   Else
      Begin
      LBgPaint := TSkPaint.Create;
      LBgPaint.AntiAlias := True;
      LBgPaint.Style     := TSkPaintStyle.Fill;

      { Sombra suave retirada do painel do tema (fallback: ShadowPreset evLow) }
      LShColor := LPanelSpec.Shadow.Color;
      LShBlur  := LPanelSpec.Shadow.Blur;
      LShOffX  := LPanelSpec.Shadow.OffsetX;
      LShOffY  := LPanelSpec.Shadow.OffsetY;
      If (LShColor = TAlphaColors.Null) Or (LShBlur <= 0.1) Then
         Begin
         LShPreset := NeoTheme.ShadowPresetByElevation[TNeoElevation.evRaised];
         LShColor  := LShPreset.Shadow1.Color;
         LShBlur   := LShPreset.Shadow1.Blur;
         LShOffX   := LShPreset.Shadow1.OffsetX;
         LShOffY   := LShPreset.Shadow1.OffsetY;
         End;
      If (LShColor <> TAlphaColors.Null) And (LShBlur > 0.1) Then
         Begin
         LShAlpha := Round(TAlphaColorRec(LShColor).A * LProg);
         If LShAlpha > 0 Then
            Begin
            LBgPaint.Color       := TNeoColors.WithAlpha(LShColor, LShAlpha);
            LBgPaint.ImageFilter := TSkImageFilter.MakeBlur(LShBlur * 0.5, LShBlur * 0.5);
            aCanvas.DrawCircle(LCX + LShOffX, LCY + LShOffY, LRadius, LBgPaint);
            End;
         End;

      { Fundo e borda do painel Primary do tema }
      LBgPaint.ImageFilter := Nil;
      LBgPaint.Color       := TNeoColors.WithAlpha(LPanelSpec.Background.Color, LAlpha);
      aCanvas.DrawCircle(LCX, LCY, LRadius, LBgPaint);

      LBorderClr := LPanelSpec.Background.BorderColor;
      If LBorderClr = TAlphaColors.Null Then
         LBorderClr := TNeoColors.WithAlpha(LIconColor, Round(40 * LProg))
      Else
         LBorderClr := TNeoColors.WithAlpha(LBorderClr, Round(TAlphaColorRec(LBorderClr).A * LProg));

      LStrokeP := TSkPaint.Create;
      LStrokeP.AntiAlias   := True;
      LStrokeP.Style       := TSkPaintStyle.Stroke;
      LStrokeP.StrokeWidth := 1.0;
      LStrokeP.Color       := LBorderClr;
      aCanvas.DrawCircle(LCX, LCY, LRadius - 0.5, LStrokeP);
      End;

   { Ícone vetorial de Reload girando proporcionalmente ao arrasto }
   LAngleDeg := -90.0 + LProg * 300.0;
   LSweepDeg := 80.0 + LProg * 205.0;

   LStrokeP := TSkPaint.Create;
   LStrokeP.AntiAlias   := True;
   LStrokeP.Style       := TSkPaintStyle.Stroke;
   LStrokeP.StrokeCap   := TSkStrokeCap.Round;
   LStrokeP.StrokeWidth := 2.4;
   LStrokeP.Color       := LIconColor;

   LArcRect := RectF(LCX - LIconR, LCY - LIconR, LCX + LIconR, LCY + LIconR);
   LPathBld := TSkPathBuilder.Create;
   LPathBld.AddArc(LArcRect, LAngleDeg, LSweepDeg);
   aCanvas.DrawPath(LPathBld.Detach, LStrokeP);

   { Ponta da seta na extremidade do arco de reload }
   LEndRad  := DegToRad(LAngleDeg + LSweepDeg);
   LTipX    := LCX + Cos(LEndRad) * LIconR;
   LTipY    := LCY + Sin(LEndRad) * LIconR;
   LHeadLen := 4.4 * (0.65 + 0.35 * LProg);

   LFillP := TSkPaint.Create;
   LFillP.AntiAlias := True;
   LFillP.Style     := TSkPaintStyle.Fill;
   LFillP.Color     := LIconColor;

   aCanvas.Save;
   aCanvas.Translate(LTipX, LTipY);
   aCanvas.Rotate(LAngleDeg + LSweepDeg + 90.0);
   LPathBld := TSkPathBuilder.Create;
   LPathBld.MoveTo(LHeadLen * 0.75, 0);
   LPathBld.LineTo(-LHeadLen * 0.55, -LHeadLen * 0.65);
   LPathBld.LineTo(-LHeadLen * 0.55,  LHeadLen * 0.65);
   LPathBld.Close;
   aCanvas.DrawPath(LPathBld.Detach, LFillP);
   aCanvas.Restore;
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoDataCardList.RenderList(Const aCanvas : ISkCanvas);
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

LContentW := GetContentWidth;
If Not SameValue(LContentW, FStampContentWidth, 0.5) Then
   Begin
   FStampContentWidth := LContentW;
   ClearStampCaches;
   End;

LStickyHeader  := -1;
LNextHeader    := -1;
LStickyOffset  := FTopMargin;
LMaxScroll     := Max(0, FContentHeight - PropHeight);
LSpacingFactor := 1.0;

{ 1. C�lculo do Fator de Espa�amento (Efeito Sanfona) }
If FScrollPosY < 0          Then LSpacingFactor := 1.0 + (Abs(FScrollPosY) / 1500) Else
If FScrollPosY > LMaxScroll Then LSpacingFactor := 1.0 + ((FScrollPosY - LMaxScroll) / 1500);

If FStickyHeaders Then
   Begin
   LVisibleY := Max(0, Min(LMaxScroll, FScrollPosY));
   LLow  := 0;
   LHigh := FItemsShow.Count - 1;
   While LLow <= LHigh Do
      Begin
      LMid := (LLow + LHigh) Div 2;
      LRealIdx := FItemsShow[LMid];
      If FItems[LRealIdx].PosY <= LVisibleY Then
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
   LVisibleY := Max(0, Min(LMaxScroll, FScrollPosY));

LStartIdx := FindFirstVisibleItem(LVisibleY);

If FStickyHeaders And (LStickyHeader > -1) Then
   Begin
   LStickyRealIdx := FItemsShow[LStickyHeader];
   If (FItems[LStickyRealIdx].PosY > FScrollPosY) Then
      LStickyHeader := -1;
   End;

If FStickyHeaders And (LStickyHeader > -1) And (LNextHeader > -1) Then
   Begin
   LNextRealIdx := FItemsShow[LNextHeader];
   LStickyRealIdx := FItemsShow[LStickyHeader];
   LItem := FItems[LNextRealIdx];
   { Para o efeito de Push ser suave no overscroll, precisamos usar a posi��o renderizada do pr�ximo header }
   If FScrollPosY < 0 Then
      LRenderPosY := LItem.PosY * LSpacingFactor
   Else If FScrollPosY > LMaxScroll Then
      LRenderPosY := FContentHeight - ((FContentHeight - LItem.PosY) * LSpacingFactor)
   Else
      LRenderPosY := LItem.PosY;

   If LRenderPosY < FScrollPosY + FTopMargin + FItems[LStickyRealIdx].Height Then
      LStickyOffset := Floor(LRenderPosY - FScrollPosY - FItems[LStickyRealIdx].Height) + 1;
   End;

{ 4. Renderiza��o dos itens normais (Iniciando do StartIdx via busca bin�ria O(1) loop) }
If LStartIdx > LStickyHeader Then LStartIdx := Max(0, LStartIdx - 1); { Margin de Seguran�a Visual }

For I := LStartIdx To FItemsShow.Count - 1 Do
   Begin
   LRealIdx := FItemsShow[I];
   LItem := FItems[LRealIdx];
   If LItem.Kind <> TNeoListItemKind.likData Then Continue;
   LCard := Template(LItem.TemplateName);

   { Calcula posi��o com efeito sanfona }
   If FScrollPosY < 0 Then
      LRenderPosY := LItem.PosY * LSpacingFactor
   Else If FScrollPosY > LMaxScroll Then
      LRenderPosY := FContentHeight - ((FContentHeight - LItem.PosY) * LSpacingFactor)
   Else
      LRenderPosY := LItem.PosY;

   { Otimiza��o: Renderiza apenas o que est� vis�vel }
   If (LRenderPosY + (LItem.Height * LSpacingFactor) < FScrollPosY - 50) Then Continue;
   If (LRenderPosY > FScrollPosY + PropHeight + 50) Then Break;

   If (I = LStickyHeader) Then Continue;

   LColWidth := (GetContentWidth - (FSpacing * (LCard.PropColumns + 1))) / LCard.PropColumns;
   LLocalY   := LRenderPosY - FScrollPosY;

   { Transi��o Progressiva de Largura para Headers com Prote��o de PropCornerRadius }
   LTargetY := 0;
   If LStickyHeader > -1 Then
      LTargetY := FItems[FItemsShow[LStickyHeader]].Height;

   LTransition := 150;
   If (LCard.PropCardType = TNeoDataCardType.ctHeader) And (LLocalY <= LTargetY + LTransition) Then
      Begin
      If LLocalY <= LTargetY Then
         LProgress := 1.0
      Else
         LProgress := 1.0 - ((LLocalY - LTargetY) / LTransition);

      LItemWidth := LColWidth + (GetContentWidth - LColWidth) * LProgress;
      LItemX     := FSpacing * (1.0 - LProgress);

      LNewRadius := 12 * (1.0 - LProgress);
      If Abs(LCard.PropCornerRadius - LNewRadius) > 0.01 Then
         LCard.PropCornerRadius := LNewRadius;
      End
   Else
      Begin
      LItemWidth := LColWidth;
      LItemX     := FSpacing + LItem.ColIndex * (LColWidth + FSpacing);

      If LCard.PropCardType = TNeoDataCardType.ctHeader Then
         Begin
         LNewRadius := 12;
         If Abs(LCard.PropCornerRadius - LNewRadius) > 0.01 Then
            LCard.PropCornerRadius := LNewRadius;
         End;
      End;

   LRect := RectF(LItemX, LLocalY, LItemX + LItemWidth, LLocalY + LItem.Height);

   If ((I = FSlideIndex) Or (I = FStickyIndex)) And (Abs(FSlideOffset) > 0.1) Then
      Begin
      { 4.1 Render Swipe Actions (Background Card) }
      If (FSlideOffset > 0) And Assigned(LCard.PropCardLeft)  Then LActionCard := LCard.PropCardLeft  Else
      If (FSlideOffset < 0) And Assigned(LCard.PropCardRight) Then LActionCard := LCard.PropCardRight Else
      LActionCard := Nil;

      If Assigned(LActionCard) Then
         Begin
         aCanvas.Save;
         Try
            { O tamanho nominal � fixado em 120, mas cresce elasticamente }
            LActionWidth := Max(120.0, Abs(FSlideOffset));
            
            { Usamos o FSpacing para definir a dist�ncia entre o card de slide e o card da lista }
            If FSlideOffset > 0 Then 
               Begin
               { Arraste p/ Direita: A��o alinhada na margem esquerda do item }
               aCanvas.Translate(LRect.Left, LRect.Top);
               LActionCard.PropWidth := LActionWidth - FSpacing;
               End
            Else 
               Begin
               { Arraste p/ Esquerda: A��o alinhada na margem direita do item }
               aCanvas.Translate(LRect.Right - LActionWidth + FSpacing, LRect.Top);
               LActionCard.PropWidth := LActionWidth - FSpacing;
               End;
            LActionCard.PropHeight := LItem.Height;
            TNeoDataCardAccessor(LActionCard).PaintBackground(aCanvas);
            LActionCard.RenderCard(aCanvas, LRealIdx, LItem.Values, False, False);
         Finally
            aCanvas.Restore;
            End;
         End;

      LRect.Offset(FSlideOffset, 0);
      End;

   LAllowCache := Not LCard.PropPlaceholder;
   PaintDataItemStamp(aCanvas, LCard, LItem, LRealIdx, LRect, LItemWidth, LAllowCache);
   End;

{ 5. Renderiza��o do Sticky Header (Sempre no topo) }
If FStickyHeaders And (LStickyHeader > -1) Then
   Begin
   LStickyRealIdx := FItemsShow[LStickyHeader];
   LItem := FItems[LStickyRealIdx];
   If LItem.Kind <> TNeoListItemKind.likData Then Exit;
   LCard := Template(LItem.TemplateName);
   LColWidth := GetContentWidth - (FSpacing * 2);

   { O Sticky Header permanece em estado de faixa total (LProgress=1) enquanto � empurrado para fora }
   LProgress := 1.0;

   LItemWidth := LColWidth + (GetContentWidth - LColWidth) * LProgress;
   LItemX     := FSpacing * (1.0 - LProgress);
   LCard.PropCornerRadius := 12 * (1.0 - LProgress);

   PaintDataItemStamp(aCanvas, LCard, LItem, LStickyRealIdx,
      RectF(LItemX, LStickyOffset, LItemX + LItemWidth, LStickyOffset + LItem.Height),
      LItemWidth, Not LCard.PropPlaceholder);
   End;

If FLayoutDirty Then
   ScheduleLayout;
End;

Procedure TNeoDataCardList.AnimateOffset(Const aTarget : Single);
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

Procedure TNeoDataCardList.RestorePosition;
Begin
AnimateOffset(0);
End;

Function TNeoDataCardList.FindFirstVisibleItem(Const aVisibleY : Single) : Integer;
Var
   LLow, LHigh, LMid : Integer;
   LRealIdx          : Integer;
   LStartY           : Single;
Begin
Result := 0;
If FItemsShow.Count = 0 Then Exit;

{ Masonry: um card alto anterior pode ainda intersectar o viewport.
  Busca a partir de PosY >= visibleY - maxHeight e recua até o primeiro visível. }
LStartY := aVisibleY - FMaxItemHeight;
If LStartY < 0 Then LStartY := 0;

LLow  := 0;
LHigh := FItemsShow.Count - 1;
While LLow <= LHigh Do
   Begin
   LMid := (LLow + LHigh) Div 2;
   LRealIdx := FItemsShow[LMid];
   If FItems[LRealIdx].PosY < LStartY Then
      LLow := LMid + 1
   Else
      LHigh := LMid - 1;
   End;

Result := Max(0, LLow);
While (Result > 0) And
      (FItems[FItemsShow[Result - 1]].PosY + FItems[FItemsShow[Result - 1]].Height >= aVisibleY) Do
   Dec(Result);

While (Result < FItemsShow.Count - 1) And
      (FItems[FItemsShow[Result]].PosY + FItems[FItemsShow[Result]].Height < aVisibleY) Do
   Inc(Result);
End;

Function TNeoDataCardList.Search(Const aQuery : String) : TNeoDataCardList;
Begin
Result := Self;
If FSearchQuery <> aQuery Then
   Begin
   FSearchQuery := aQuery;
   FScrollPosY  := 0;
   ApplySearch;
   End;
End;

Procedure TNeoDataCardList.ApplySearch;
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
            If LValue.StartsWith('svg:', True) Or LValue.StartsWith('b64:', True) Then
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

Procedure TNeoDataCardList.ClearStampCaches;
Begin
SetLength(FStampCaches, 0);
End;

Procedure TNeoDataCardList.EnsureStampCacheCapacity(Const aRealIdx : Integer);
Begin
If Length(FStampCaches) <= aRealIdx Then
   SetLength(FStampCaches, aRealIdx + 1);
End;

Function TNeoDataCardList.StampRasterScale : Single;
Begin
Result := 1;
If PropScene <> Nil Then
   Result := PropScene.GetSceneScale;
If Result < 1 Then
   Result := 1;
End;

Function TNeoDataCardList.BuildStampKey(Const aItem : TNeoDataItemRecord; Const aWidth : Single) : UInt64;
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

Function TNeoDataCardList.TryDrawStampCache(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aRealIdx : Integer; Const aKey : UInt64) : Boolean;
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

Procedure TNeoDataCardList.PaintDataItemStamp(Const aCanvas : ISkCanvas; aCard : TNeoDataCard; Var aItem : TNeoDataItemRecord; Const aRealIdx : Integer; Const aRect : TRectF; Const aItemWidth : Single; Const aAllowCache : Boolean);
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
  (sem rasterizacao em CPU, sem alocacao de bitmaps 3x e sem upload de textura por card).
  Na reproducao a GPU executa tudo diretamente com a sombra compartilhada FCardShadowBuffer. }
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

Procedure TNeoDataCardList.PrefetchListImages;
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

Function TNeoDataCardList.Count : Integer;
Begin
Result := FItemsShow.Count;
End;

Function TNeoDataCardList.GetItem(Const aIndex : Integer) : TNeoDataItemRecord;
Begin
If (aIndex >= 0) And (aIndex < FItemsShow.Count) Then
   Result := ItemAt(FItemsShow[aIndex])
Else
   Raise Exception.Create('Index out of bounds in TNeoDataCardList.GetItem');
End;

Function TNeoDataCardList.RemoveItem(Const aIndex : Integer) : TNeoDataCardList;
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
