Unit NeoUI.Carousel;

{==============================================================================}
{ TNeoCarousel - Galeria horizontal (MultiBrowse/Center/List/Full) + selecao    }
{ Evidencia MultiBrowse sempre a esquerda; Circular opcional; Columns opcional }
{==============================================================================}

Interface

Uses
   System.SysUtils,
   System.StrUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.IOUtils,
   System.Generics.Collections,
   System.Generics.Defaults,
   System.Skia,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreImage,
   NeoUI.WidgetBase,
   NeoUI.Ani,
   NeoUI.PhysicalInertia,
   NeoUI.Theme,
   NeoUI.CoreShape,
   NeoUI.MediaPaths;

Const
   CAudioPlaceholderKey = '__neoui_audio_wave__';

Type

   TNeoCarouselFolderLoader<T> = Class;

   TNeoCarouselItem = Record
      MediaType : TNeoMediaType;
      MediaPath : String; { vídeo/áudio; vazio se TNeoMediaType.mtImage }
      Image     : String; { foto ou path do *_thumb.jpg; vazio se TNeoMediaType.mtAudio }
      Title     : String;
      Subtitle  : String;
      Selected  : Boolean;
      Class Function Create(Const aImage, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselItem; Static;
      Class Function CreateImage(Const aImage, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselItem; Static;
      Class Function CreateVideo(Const aVideo, aThumb, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselItem; Static;
      Class Function CreateAudio(Const aAudio, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselItem; Static;
   End;

   TNeoCarousel            = Class;
   TNeoCarouselBuilder     = Class;
   TNeoCarouselTextBuilder = Class;

   { Keyline M3 — centro do item no eixo de scroll }
   TNeoCarouselKeyline = Record
      Size              : Single;
      Offset            : Single;
      UnadjustedOffset  : Single;
   End;

   { Estilo de texto Title / Subtitle }
   TNeoCarouselTextStyle = Class
   Private
      FFontFamily : String;
      FFontSize   : Single;
      FFontColor  : TAlphaColor;
      FFontWeight : TSkFontWeight;
      FHorzAlign  : TTextAlign;
      FVertAlign  : TTextAlign;
      FMargins    : TRectF;
      FVisible    : Boolean;
   Public
      Constructor Create;
      Property PropFontFamily : String          Read FFontFamily Write FFontFamily;
      Property PropFontSize   : Single          Read FFontSize   Write FFontSize;
      Property PropFontColor  : TAlphaColor     Read FFontColor  Write FFontColor;
      Property PropFontWeight : TSkFontWeight   Read FFontWeight Write FFontWeight;
      Property PropHorzAlign  : TTextAlign      Read FHorzAlign  Write FHorzAlign;
      Property PropVertAlign  : TTextAlign      Read FVertAlign  Write FVertAlign;
      Property PropMargins    : TRectF          Read FMargins    Write FMargins;
      Property PropVisible    : Boolean         Read FVisible    Write FVisible;
   End;

   INeoDSLCarousel = interface
      ['{C0E10025-5A10-4E21-9B01-000000000025}']
      Function Config : TNeoCarouselBuilder;
      Function SelectionNone : TNeoCarousel;
      Function SelectionUnic : TNeoCarousel;
      Function SelectionMulti : TNeoCarousel;
      Function Columns(Const aValue : Integer) : TNeoCarousel;
      Function Circular(Const aValue : Boolean = True) : TNeoCarousel;
   End;

   TNeoCarousel = Class(TNeoClickableWidget, INeoPhysicalInertiaListener, INeoTouchAxis, INeoDSLCarousel)
   Private
      FInertia          : TNeoPhysicalInertia;
      FItems            : TList<TNeoCarouselItem>;
      FImageCache       : TDictionary<String, ISkImage>;
      FImagePending     : TDictionary<String, Byte>;
      FImageRetryAfter  : TDictionary<String, UInt64>;
      FVariant          : TNeoCarouselVariant;
      FFlingMode        : TNeoCarouselFlingMode;
      FGap              : Single;
      FPreferredWidth   : Single;
      FMinSmallWidth    : Single;
      FMaxSmallWidth    : Single;
      FContentPadL      : Single;
      FContentPadR      : Single;
      FCornerRadius     : Single;
      FDrawPaint        : ISkPaint;
      FPathBuilder      : ISkPathBuilder;
      FRoundRect        : ISkRoundRect;
      FScaleMode        : TNeoImageScaleMode;
      FColumns          : Integer; { 0 = auto }
      FCircular         : Boolean;
      FScrollX          : Single;
      FSnapAnimID       : Integer;
      FSelectedIndex    : Integer; // indice focal (snap); -1 parado / sem evidência
      FInitialIndex     : Integer; // índice desejado no Start (LoadImages / SelectIndex)
      FStarted          : Boolean;
      FSelectionMode    : TNeoSelectionMode;
      FUpdateCount      : Integer;
      FLastInertiaX     : Single;
      FDownX            : Single;
      FDownY            : Single;
      FDragging         : Boolean;
      FMoved            : Boolean;
      { -1 = indeciso; 0 = gesto vertical (cede ao scroll pai); 1 = horizontal }
      FAxisLock         : Integer;
      FFlingHintX       : Single;
      FOnChange         : TProc<Integer>;
      FOnItemClick      : TProc<Integer>;
      FOnSelectionChange: TProc;
      FLastNotifiedIndex: Integer;
      FTitleStyle       : TNeoCarouselTextStyle;
      FSubtitleStyle    : TNeoCarouselTextStyle;

      { Strategy cache }
      FLargeSize  : Single;
      FMediumSize : Single;
      FSmallSize  : Single;
      FLargeCount : Integer;
      FMediumCount: Integer;
      FSmallCount : Integer;
      FKeylineCount : Integer;
      FViewportWidth : Single;
      FStartKeylines : TArray<TNeoCarouselKeyline>;
      FCenterKeylines: TArray<TNeoCarouselKeyline>;
      FEndShiftDist  : Single;
      FSnapLocked    : Boolean;
      FStrategyOk : Boolean;
      { Debug scroll / flick }
      FBoundsScrollX     : Single;
      FBoundsGen         : Integer;
      FScrollingPaint    : Boolean;
      FStrategyHeight    : Single;
      FStrategyVariant   : TNeoCarouselVariant;
      FStrategyColumns   : Integer;

      { Layout cache (rebuilt a cada paint / hit-test) }
      FItemBounds : TArray<TRectF>;

      Procedure SetOnChange(Const aValue : TProc<Integer>);
      Procedure RebuildStrategy;
      Procedure ApplyItemsChanged;
      Procedure LayoutAndInvalidate;
      Procedure SnapToNearest;
      Procedure SnapToIndex(Const aIndex : Integer; Const aAnimate : Boolean);
      Function  PageStride : Single;
      Function  ScrollForIndex(Const aIndex : Integer) : Single;
      Function  MinScroll  : Single;
      Function  MaxScroll  : Single;
      Function  ScrollCycle : Single;
      Function  IsCircularActive : Boolean;
      Function  ModIndex(Const aIndex : Integer) : Integer;
      Function  ClampOrRenormScroll(Const aScroll : Single) : Single;
      Function  NearestIndex : Integer;
      Function  SnapTargetIndex(Const aDirectionHint : Single) : Integer;
      Function  SnapTargetIndexThreshold(Const aDirectionHint : Single) : Integer;
      Function  ResolveFlingTarget(Const aVelocityX : Single) : Integer;
      Function  FlingAdvanceThreshold : Single;
      Function  SnapAnimationDuration(Const aStartScroll, aTargetScroll : Single) : Single;
      Procedure EnsureImage(Const aKey : String);
      Procedure EnsureAudioPlaceholder;
      Function  ImageCacheKey(Const aKey : String) : String;
      Procedure DrawItem(Const aCanvas : ISkCanvas; Const aIndex : Integer; Const aBounds : TRectF);
      Procedure DrawVideoPlayOverlay(Const aCanvas : ISkCanvas; Const aBounds : TRectF);
      Procedure DrawTextLine(Const aCanvas : ISkCanvas; Const aText : String; Const aStyle : TNeoCarouselTextStyle; Const aBounds : TRectF);
      Procedure DrawSelectionDot(Const aCanvas : ISkCanvas; Const aBounds : TRectF; Const aSelected : Boolean);
      Function  HitItemIndex(Const aX, aY : Single) : Integer;
      Procedure ToggleSelection(Const aIndex : Integer);
      Procedure NotifySelectionChange;
      Procedure NotifyIndexChange;
      Procedure SolveMultiBrowseArrangement;
      Procedure SolveCenterBrowseArrangement;
      Procedure EnsureArrangementFitsItemCount;
      Procedure EnsureCenterArrangementFitsItemCount;
      Procedure BuildMultiBrowseKeylines;
      Procedure BuildCenterBrowseKeylines;
      Function  CenterSizeForDistance(Const aDist : Integer) : Single;
      Procedure BuildCenterLayoutSizes(out aCenter, aStart, aEnd : TArray<Single>);
      Function  UsesKeylineLayout : Boolean;
      Function  GetActiveKeylines : TArray<TNeoCarouselKeyline>;
      Function  LerpKeyline(Const aA, aB : TNeoCarouselKeyline; Const aT : Single) : TNeoCarouselKeyline;
      Procedure InterpolateItemAtUnadjusted(Const aUnadj : Single; Const aKeylines : TArray<TNeoCarouselKeyline>; out aSize, aOffset : Single);
      Procedure RebuildItemBounds;
      Function  ItemDrawBounds(Const aIndex : Integer) : TRectF;
   Protected
      Procedure OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
      Procedure OnPhysicalInertiaStopped;
      Procedure Resize; Override;
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
      Procedure LoadMediasFromFolderInternal(Const aPath : String; Const aKinds : TNeoMediaKinds; Const aStartImageName : String = '');
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseMove(Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseUp  (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;

      Function BeginConfig : TNeoCarouselBuilder;
      Function Config      : TNeoCarouselBuilder;

      Function BeginUpdate : TNeoCarousel;
      Function EndUpdate   : TNeoCarousel;
      Function Clear       : TNeoCarousel;
      Function AddImage(Const aImage : String; Const aTitle : String = ''; Const aSubtitle : String = ''; Const aSelected : Boolean = False) : TNeoCarousel;
      Function AddVideo(Const aVideo : String; Const aThumb : String = ''; Const aTitle : String = ''; Const aSubtitle : String = ''; Const aSelected : Boolean = False) : TNeoCarousel;
      Function AddAudio(Const aAudio : String; Const aTitle : String = ''; Const aSubtitle : String = ''; Const aSelected : Boolean = False) : TNeoCarousel;
      Function LoadFolder(Const aPath : String) : TNeoCarouselFolderLoader<TNeoCarousel>;
      Function LoadImagesFromFolder(Const aPath : String; Const aStartImageName : String = '') : TNeoCarousel;

      Function SelectionNone  : TNeoCarousel;
      Function SelectionUnic  : TNeoCarousel;
      Function SelectionMulti : TNeoCarousel;
      Function SelectAll      : TNeoCarousel;
      Function DeselectAll    : TNeoCarousel;
      Function Select         (Const aIndex : Integer) : TNeoCarousel;
      Function Deselect       (Const aIndex : Integer) : TNeoCarousel;
      Function IsSelected     (Const aIndex : Integer) : Boolean;
      Function SelectedCount : Integer;

      Function SelectIndex(Const aIndex : Integer) : TNeoCarousel;
      Function Columns(Const aValue : Integer) : TNeoCarousel;
      Function Circular(Const aValue : Boolean = True) : TNeoCarousel;

      Function Start : TNeoCarousel;
      Function Stop  : TNeoCarousel;
      Function Role  : TNeoRoleBuilder<TNeoCarousel>; Overload;

      Function ItemCount : Integer;
      Function Image : ISkImage; Overload;
      Function Image(Const aIndex : Integer) : ISkImage; Overload;
      Function ImageSource(Const aIndex : Integer) : String;
      Function Video : String; Overload;
      Function Video(Const aIndex : Integer) : String; Overload;
      Function Audio : String; Overload;
      Function Audio(Const aIndex : Integer) : String; Overload;
      Function SelectionIsImage : Boolean;
      Function SelectionIsVideo : Boolean;
      Function SelectionIsAudio : Boolean;
      Function SelectionType : TNeoMediaType;
      Function CanHandleDrag(Const aDx, aDy : Single) : Boolean;

      Property OnChange          : TProc<Integer>      Read FOnChange          Write SetOnChange;
      Property OnIndexChange     : TProc<Integer>      Read FOnChange          Write SetOnChange;
      Property OnSelectionChange : TProc               Read FOnSelectionChange Write FOnSelectionChange;
   End;

   TNeoCarouselVariantPicker<T> = Record
   Private
      FApply : TProc<TNeoCarouselVariant>;
      FBack  : T;
      Function Pick(Const aValue : TNeoCarouselVariant) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoCarouselVariant>; Const aBack : T) : TNeoCarouselVariantPicker<T>; Static;
      Function MultiBrowse  : T;
      Function CenterBrowse : T;
      Function List         : T;
      Function Uncontained  : T;
      Function FullScreen   : T;
   End;

   TNeoCarouselFlingPicker<T> = Record
   Private
      FApply : TProc<TNeoCarouselFlingMode>;
      FBack  : T;
      Function Pick(Const aValue : TNeoCarouselFlingMode) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoCarouselFlingMode>; Const aBack : T) : TNeoCarouselFlingPicker<T>; Static;
      Function SingleAdvance    : T;
      Function MultiBrowseFling : T;
   End;

   TNeoCarouselFolderLoader<T> = Class
   Private
      FCarousel  : TNeoCarousel;
      FBack      : T;
      FPath      : String;
      FKinds     : TNeoMediaKinds;
      FStartName : String;
   Public
      Constructor Create(aCarousel : TNeoCarousel; Const aBack : T; Const aPath : String);
      Function Images    : TNeoCarouselFolderLoader<T>;
      Function Videos    : TNeoCarouselFolderLoader<T>;
      Function Audios    : TNeoCarouselFolderLoader<T>;
      Function All       : TNeoCarouselFolderLoader<T>;
      Function StartWith(Const aImageName : String) : TNeoCarouselFolderLoader<T>;
      Function Done      : T;
   End;

   TNeoCarouselBuilder = Class
   Private
      FOwner : TNeoCarousel;
   Public
      Constructor Create(aOwner : TNeoCarousel);
      Function Variant                                                   : TNeoCarouselVariantPicker<TNeoCarouselBuilder>;
      Function MultiBrowse                                               : TNeoCarouselBuilder;
      Function CenterBrowse                                              : TNeoCarouselBuilder;
      Function List                                                      : TNeoCarouselBuilder;
      Function Uncontained                                               : TNeoCarouselBuilder; { alias de List }
      Function FullScreen                                                : TNeoCarouselBuilder;
      Function M3                                                        : TNeoCarouselBuilder; { alias MultiBrowse }
      Function Full                                                      : TNeoCarouselBuilder; { alias FullScreen }
      Function PreferredItemWidth (Const aValue : Single)                : TNeoCarouselBuilder;
      Function ItemWidth          (Const aValue : Single)                : TNeoCarouselBuilder;
      Function Columns            (Const aValue : Integer)               : TNeoCarouselBuilder;
      Function Circular           (Const aValue : Boolean = True)        : TNeoCarouselBuilder;
      Function Gap                (Const aValue : Single)                : TNeoCarouselBuilder;
      Function MinSmallItemWidth  (Const aValue : Single)                : TNeoCarouselBuilder;
      Function MaxSmallItemWidth  (Const aValue : Single)                : TNeoCarouselBuilder;
      Function ContentPadding     (Const aLeft, aRight : Single)         : TNeoCarouselBuilder;
      Function Radius       (Const aValue : Single)                : TNeoCarouselBuilder;
      Function ScaleMode                                                 : TNeoImageScaleModePicker<TNeoCarouselBuilder>;
      Function ScaleFill                                                 : TNeoCarouselBuilder;
      Function ScaleFit                                                  : TNeoCarouselBuilder;
      Function Fling                                                     : TNeoCarouselFlingPicker<TNeoCarouselBuilder>;
      Function SelectionNone                                             : TNeoCarouselBuilder;
      Function SelectionUnic                                             : TNeoCarouselBuilder;
      Function SelectionMulti                                            : TNeoCarouselBuilder;
      Function Title                                                     : TNeoCarouselTextBuilder;
      Function Subtitle                                                  : TNeoCarouselTextBuilder;
      Function OnChange           (Const aProc : TProc<Integer>)         : TNeoCarouselBuilder;
      Function OnIndexChange      (Const aProc : TProc<Integer>)         : TNeoCarouselBuilder;
      Function OnItemClick        (Const aProc : TProc<Integer>)         : TNeoCarouselBuilder;
      Function OnSelectionChange  (Const aProc : TProc)                  : TNeoCarouselBuilder;
      Function SelectedIndex      (Const aValue : Integer)               : TNeoCarouselBuilder;
      Function BeginUpdate                                               : TNeoCarouselBuilder;
      Function EndUpdate                                                 : TNeoCarouselBuilder;
      Function Clear                                                     : TNeoCarouselBuilder;
      Function AddImage(Const aImage : String; Const aTitle : String = ''; Const aSubtitle : String = ''; Const aSelected : Boolean = False) : TNeoCarouselBuilder;
      Function AddVideo(Const aVideo : String; Const aThumb : String = ''; Const aTitle : String = ''; Const aSubtitle : String = ''; Const aSelected : Boolean = False) : TNeoCarouselBuilder;
      Function AddAudio(Const aAudio : String; Const aTitle : String = ''; Const aSubtitle : String = ''; Const aSelected : Boolean = False) : TNeoCarouselBuilder;
      Function LoadFolder         (Const aPath : String)                 : TNeoCarouselFolderLoader<TNeoCarouselBuilder>;
      Function LoadImagesFromFolder(Const aPath : String; Const aStartImageName : String = '') : TNeoCarouselBuilder;
      Function Start                                                     : TNeoCarouselBuilder;
      Function Stop                                                      : TNeoCarouselBuilder;
      Function Done : TNeoCarousel;
   End;

   TNeoCarouselTextBuilder = Class
   Private
      FBuilder : TNeoCarouselBuilder;
      FStyle   : TNeoCarouselTextStyle;
   Public
      Constructor Create(aBuilder : TNeoCarouselBuilder; aStyle     : TNeoCarouselTextStyle);
      Function FontFamily (Const aValue : String)                   : TNeoCarouselTextBuilder;
      Function FontSize   (Const aValue : Single)                   : TNeoCarouselTextBuilder;
      Function FontColor  (Const aValue : TAlphaColor)              : TNeoCarouselTextBuilder;
      Function FontWeight                                           : TNeoFontWeightValuePicker<TNeoCarouselTextBuilder>;
      Function Thin                                                 : TNeoCarouselTextBuilder;
      Function Light                                                : TNeoCarouselTextBuilder;
      Function Normal                                               : TNeoCarouselTextBuilder;
      Function Medium                                               : TNeoCarouselTextBuilder;
      Function SemiBold                                             : TNeoCarouselTextBuilder;
      Function Bold                                                 : TNeoCarouselTextBuilder;
      Function ExtraBold                                            : TNeoCarouselTextBuilder;
      Function Black                                                : TNeoCarouselTextBuilder;
      Function HorzAlign                                            : TNeoTextAlignValuePicker<TNeoCarouselTextBuilder>;
      Function VertAlign                                            : TNeoTextAlignValuePicker<TNeoCarouselTextBuilder>;
      Function HorzAlignLeading                                     : TNeoCarouselTextBuilder;
      Function HorzAlignCenter                                      : TNeoCarouselTextBuilder;
      Function HorzAlignTrailing                                    : TNeoCarouselTextBuilder;
      Function VertAlignLeading                                     : TNeoCarouselTextBuilder;
      Function VertAlignCenter                                      : TNeoCarouselTextBuilder;
      Function VertAlignTrailing                                    : TNeoCarouselTextBuilder;
      Function Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoCarouselTextBuilder;
      Function Visible(Const aValue : Boolean = True)               : TNeoCarouselTextBuilder;
      Function Done                                                 : TNeoCarouselBuilder;
   End;

Implementation

Const
   CMinSmallDefault  = 40.0;
   CMaxSmallDefault  = 56.0;
   CAnchorDefault    = 10.0;
   CSelectDotSize    = 18.0;
   CSelectDotMargin  = 10.0;
   CDragThreshold    = 6.0;
   CFlingAdvancePct  = 0.38;  { % do passo para confirmar avanco em gesto curto/lento }
   CFlingAdvanceMin  = 48.0;  { px minimos para confirmar direcao do gesto }
   CSnapCommitPct    = 0.25;  { passou do ponto de parada: so volta se overshoot <= 25% do passo }
   CSnapDurationMin  = 0.22;
   CSnapDurationMax  = 0.38;
   CMediumFlexPct    = 0.10;
   CMaxLargeAspect   = 1.35; { largura alvo vs altura do host }

Type
   TNeoCarouselArrangement = Record
      Priority    : Integer;
      SmallSize   : Single;
      SmallCount  : Integer;
      MediumSize  : Single;
      MediumCount : Integer;
      LargeSize   : Single;
      LargeCount  : Integer;
      Cost        : Single;
   End;

Function ArrangementItemCount(Const aA : TNeoCarouselArrangement) : Integer;
Begin
Result := aA.SmallCount + aA.MediumCount + aA.LargeCount;
End;

Function ArrangementSpace(Const aA : TNeoCarouselArrangement) : Single;
Begin
Result := aA.LargeSize * aA.LargeCount + aA.MediumSize * aA.MediumCount + aA.SmallSize * aA.SmallCount;
End;

Function ArrangementCalculateLargeSize(Const aAvail : Single; Const aA : TNeoCarouselArrangement) : Single;
Var
   LSmall : Single;
Begin
LSmall := aA.SmallSize;
If aA.SmallCount = 0 Then LSmall := 0;
Result := (aAvail - (aA.SmallCount + aA.MediumCount * 0.5) * LSmall) /
   (aA.LargeCount + aA.MediumCount * 0.5);
End;

Function ArrangementIsValid(Const aA : TNeoCarouselArrangement) : Boolean;
Begin
Result := True;
If (aA.LargeCount > 0) And (aA.SmallCount > 0) And (aA.MediumCount > 0) Then
   Result := (aA.LargeSize > aA.MediumSize) And (aA.MediumSize > aA.SmallSize)
Else If (aA.LargeCount > 0) And (aA.SmallCount > 0) Then
   Result := aA.LargeSize > aA.SmallSize;
End;

Function ArrangementCost(Const aA : TNeoCarouselArrangement; Const aTargetLarge : Single) : Single;
Begin
If Not ArrangementIsValid(aA) Then
   Exit(MaxSingle);
Result := Abs(aTargetLarge - aA.LargeSize) * aA.Priority;
End;

Procedure FitArrangement(Var aA : TNeoCarouselArrangement; Const aAvail, aMinSmall, aMaxSmall, aTargetLarge : Single);
Var
   LDelta, LAdjust, LFlex, LDistribute : Single;
Begin
LDelta := aAvail - ArrangementSpace(aA);
If (aA.SmallCount > 0) And (LDelta > 0) Then
   aA.SmallSize := aA.SmallSize + Min(LDelta / aA.SmallCount, aMaxSmall - aA.SmallSize)
Else If (aA.SmallCount > 0) And (LDelta < 0) Then
   aA.SmallSize := aA.SmallSize + Max(LDelta / aA.SmallCount, aMinSmall - aA.SmallSize);

If aA.SmallCount = 0 Then aA.SmallSize := 0;
aA.LargeSize  := ArrangementCalculateLargeSize(aAvail, aA);
aA.MediumSize := (aA.LargeSize + aA.SmallSize) / 2;

If (aA.MediumCount > 0) And (Not SameValue(aA.LargeSize, aTargetLarge, 0.01)) Then
   Begin
   LAdjust    := (aTargetLarge - aA.LargeSize) * aA.LargeCount;
   LFlex      := (aA.MediumSize * CMediumFlexPct) * aA.MediumCount;
   LDistribute := Min(Abs(LAdjust), LFlex);
   If LAdjust > 0 Then
      Begin
      aA.MediumSize := aA.MediumSize - LDistribute / aA.MediumCount;
      aA.LargeSize  := aA.LargeSize + LDistribute / aA.LargeCount;
      End
   Else
      Begin
      aA.MediumSize := aA.MediumSize + LDistribute / aA.MediumCount;
      aA.LargeSize  := aA.LargeSize - LDistribute / aA.LargeCount;
      End;
   End;
End;

Function MakeArrangement(Const aPriority, aSmallCount, aMediumCount, aLargeCount : Integer;
   Const aTargetSmall, aMinSmall, aMaxSmall, aTargetMedium, aTargetLarge, aAvail : Single) : TNeoCarouselArrangement;
Begin
Result.Priority    := aPriority;
Result.SmallCount    := aSmallCount;
Result.MediumCount   := aMediumCount;
Result.LargeCount    := aLargeCount;
Result.SmallSize     := EnsureRange(aTargetSmall, aMinSmall, aMaxSmall);
Result.MediumSize    := aTargetMedium;
Result.LargeSize     := aTargetLarge;
FitArrangement(Result, aAvail, aMinSmall, aMaxSmall, aTargetLarge);
Result.Cost := ArrangementCost(Result, aTargetLarge);
End;

Function FindLowestCostArrangement(Const aViewport, aTargetSmall, aMinSmall, aMaxSmall,
   aTargetMedium, aTargetLarge, aGap : Single;
   Const aAllowSmall, aAllowMedium : Boolean) : TNeoCarouselArrangement;
Var
   LLargeMin, LLargeMax, LLargeCount, LMedCount, LSmallCount, LPriority, LItemCount : Integer;
   LAvailSizes, LBestCost : Single;
   LBestOk : Boolean;
   LCand   : TNeoCarouselArrangement;
   LSmallCounts : array[0..1] of Integer;
   LMedCounts   : array[0..1] of Integer;
   LIS, LIM       : Integer;
Begin
FillChar(Result, SizeOf(Result), 0);
LBestOk  := False;
LBestCost := MaxSingle;
LLargeMax := Max(1, Ceil(aViewport / Max(1, aTargetLarge)));
LLargeMin := Max(1, Floor((aViewport - aTargetMedium - aMaxSmall) / Max(1, aTargetLarge)));

If aAllowSmall Then
   Begin LSmallCounts[0] := 1; LSmallCounts[1] := 0; End
Else
   Begin LSmallCounts[0] := 0; LSmallCounts[1] := 0; End;

If aAllowMedium Then
   Begin LMedCounts[0] := 1; LMedCounts[1] := 0; End
Else
   Begin LMedCounts[0] := 0; LMedCounts[1] := 0; End;

LPriority := 1;
For LLargeCount := LLargeMax DownTo LLargeMin Do
   For LIM := 0 To 1 Do
      For LIS := 0 To 1 Do
         Begin
         LMedCount   := LMedCounts[LIM];
         LSmallCount := LSmallCounts[LIS];
         LItemCount  := LLargeCount + LMedCount + LSmallCount;
         If LItemCount < 1 Then Continue;
         LAvailSizes := aViewport - (LItemCount - 1) * aGap;
         If LAvailSizes < 1 Then Continue;
         LCand := MakeArrangement(LPriority, LSmallCount, LMedCount, LLargeCount,
            aTargetSmall, aMinSmall, aMaxSmall, aTargetMedium, aTargetLarge, LAvailSizes);
         If (Not LBestOk) Or (LCand.Cost < LBestCost) Then
            Begin
            Result   := LCand;
            LBestCost := LCand.Cost;
            LBestOk  := True;
            If SameValue(LBestCost, 0, 0.001) Then Exit;
            End;
         Inc(LPriority);
         End;
End;

Function FindCenterBrowseArrangement(Const aViewport, aTargetSmall, aMinSmall, aMaxSmall,
   aTargetMedium, aTargetLarge, aGap : Single; out aN, aSmallCount, aMediumCount : Integer) : TNeoCarouselArrangement;
Var
   N, LHalf, LSC, LMC, LMaxN, LTry : Integer;
   LAvail, LBestCost : Single;
   LBestOk : Boolean;
   LCand   : TNeoCarouselArrangement;
Begin
FillChar(Result, SizeOf(Result), 0);
LBestOk   := False;
LBestCost := MaxSingle;
LMaxN     := Max(3, Trunc(aViewport / aMinSmall));
If (LMaxN Mod 2) = 0 Then
   Dec(LMaxN);

For N := LMaxN DownTo 3 Do
   Begin
   If (N Mod 2) = 0 Then
      Continue;
   LHalf := (N - 1) Div 2;
   For LTry := 0 To 1 Do
      Begin
      If LHalf = 1 Then
         Begin
         If LTry = 0 Then
            Begin LSC := 2; LMC := 0; End
         Else
            Begin LSC := 0; LMC := 2; End;
         End
      Else
         Begin
         If LTry > 0 Then
            Break;
         LMC := 2;
         LSC := (LHalf - 1) * 2;
         End;
      LAvail := aViewport - (N - 1) * aGap;
      If LAvail < 1 Then
         Continue;
      LCand := MakeArrangement(1, LSC, LMC, 1, aTargetSmall, aMinSmall, aMaxSmall,
         aTargetMedium, aTargetLarge, LAvail);
      If (Not LBestOk) Or (LCand.Cost < LBestCost) Then
         Begin
         Result       := LCand;
         LBestCost    := LCand.Cost;
         LBestOk      := True;
         aN           := N;
         aSmallCount  := LSC;
         aMediumCount := LMC;
         If SameValue(LBestCost, 0, 0.001) Then
            Exit;
         End;
      End;
   End;

If Not LBestOk Then
   Begin
   aN := 3;
   aSmallCount := 2;
   aMediumCount := 0;
   LAvail := Max(1, aViewport - 2 * aGap);
   Result := MakeArrangement(1, aSmallCount, aMediumCount, 1, aTargetSmall, aMinSmall, aMaxSmall,
      aTargetMedium, aTargetLarge, LAvail);
   End;
End;

{ TNeoCarouselItem }

Class Function TNeoCarouselItem.Create(Const aImage, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselItem;
Begin
Result := CreateImage(aImage, aTitle, aSubtitle, aSelected);
End;

Class Function TNeoCarouselItem.CreateImage(Const aImage, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselItem;
Begin
Result.MediaType := TNeoMediaType.mtImage;
Result.MediaPath := '';
Result.Image     := aImage;
Result.Title     := aTitle;
Result.Subtitle  := aSubtitle;
Result.Selected  := aSelected;
End;

Class Function TNeoCarouselItem.CreateVideo(Const aVideo, aThumb, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselItem;
Begin
Result.MediaType := TNeoMediaType.mtVideo;
Result.MediaPath := aVideo;
Result.Image     := aThumb;
Result.Title     := aTitle;
Result.Subtitle  := aSubtitle;
Result.Selected  := aSelected;
End;

Class Function TNeoCarouselItem.CreateAudio(Const aAudio, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselItem;
Begin
Result.MediaType := TNeoMediaType.mtAudio;
Result.MediaPath := aAudio;
Result.Image     := '';
Result.Title     := aTitle;
Result.Subtitle  := aSubtitle;
Result.Selected  := aSelected;
End;

{ TNeoCarouselTextStyle }

Constructor TNeoCarouselTextStyle.Create;
Begin
Inherited Create;
FFontFamily := 'Segoe UI';
FFontSize   := 14;
FFontColor  := TAlphaColors.White;
FFontWeight := TSkFontWeight.Medium;
FHorzAlign  := TTextAlign.Leading;
FVertAlign  := TTextAlign.Trailing;
FMargins    := RectF(12, 8, 12, 10);
FVisible    := True;
End;

{ TNeoCarousel }

Constructor TNeoCarousel.Create;
Begin
Inherited Create;
TouchMode.Scroll;
ClipChildren(True);
ClipToShape(True);
FInertia           := TNeoPhysicalInertia.Create(Self).Friction(2.0);
FItems             := TList<TNeoCarouselItem>.Create;
FImageCache        := TDictionary<String, ISkImage>.Create;
FImagePending      := TDictionary<String, Byte>.Create;
FImageRetryAfter   := TDictionary<String, UInt64>.Create;
FVariant           := TNeoCarouselVariant.MultiBrowse;
FFlingMode         := TNeoCarouselFlingMode.SingleAdvance;
FGap               := 8;
FPreferredWidth    := 186;
FMinSmallWidth     := CMinSmallDefault;
FMaxSmallWidth     := CMaxSmallDefault;
FContentPadL       := 0;
FContentPadR       := 0;
FCornerRadius      := 16;
FDrawPaint         := TSkPaint.Create;
FDrawPaint.AntiAlias := True;
FPathBuilder       := TSkPathBuilder.Create;
FRoundRect         := TSkRoundRect.Create;
FScaleMode         := TNeoImageScaleMode.Fill;
FScrollX           := 0;
FSnapAnimID        := 0;
FSelectedIndex     := -1;
FInitialIndex      := -1;
FStarted           := False;
FSelectionMode     := TNeoSelectionMode.smNone;
FUpdateCount       := 0;
FTitleStyle        := TNeoCarouselTextStyle.Create;
FSubtitleStyle     := TNeoCarouselTextStyle.Create;
FSubtitleStyle.PropFontSize   := 12;
FSubtitleStyle.PropFontWeight := TSkFontWeight.Normal;
FSubtitleStyle.PropFontColor  := $CCFFFFFF;
FStrategyOk        := False;
FStrategyHeight    := -1;
FStrategyColumns   := -1;
FColumns           := 0;
FCircular          := False;
FSnapLocked        := False;
FLastNotifiedIndex := Low(Integer);
FBoundsScrollX     := -1;
FBoundsGen         := 0;
FScrollingPaint    := False;
FAxisLock          := -1;
End;

Destructor TNeoCarousel.Destroy;
Begin
If FSnapAnimID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FSnapAnimID);
   FSnapAnimID := 0;
   End;
FreeAndNil(FInertia);
FreeAndNil(FItems);
FreeAndNil(FImageCache);
FreeAndNil(FImagePending);
FreeAndNil(FImageRetryAfter);
FreeAndNil(FTitleStyle);
FreeAndNil(FSubtitleStyle);
Inherited;
End;

Function TNeoCarousel.ItemCount : Integer;
Begin
If Assigned(FItems) Then
   Result := FItems.Count
Else
   Result := 0;
End;

Function TNeoCarousel.Image : ISkImage;
Begin
Result := Image(FSelectedIndex);
End;

Function TNeoCarousel.Image(Const aIndex : Integer) : ISkImage;
Var
   LItem : TNeoCarouselItem;
   LKey  : String;
Begin
Result := Nil;
If (aIndex < 0) Or (aIndex >= FItems.Count) Then Exit;
LItem := FItems[aIndex];
Case LItem.MediaType Of
   TNeoMediaType.mtAudio:
      Begin
      EnsureAudioPlaceholder;
      If Not FImageCache.TryGetValue(CAudioPlaceholderKey, Result) Then
         Result := Nil;
      End;
   TNeoMediaType.mtVideo, TNeoMediaType.mtImage:
      Begin
      LKey := LItem.Image;
      If LKey.IsEmpty Then Exit;
      EnsureImage(LKey);
      If Not FImageCache.TryGetValue(ImageCacheKey(LKey), Result) Then
         Result := NeoImages.GetImage(LKey);
      End;
End;
End;

Function TNeoCarousel.ImageSource(Const aIndex : Integer) : String;
Var
   LItem : TNeoCarouselItem;
Begin
Result := '';
If (aIndex < 0) Or (aIndex >= FItems.Count) Then Exit;
LItem := FItems[aIndex];
Case LItem.MediaType Of
   TNeoMediaType.mtImage:
      Result := LItem.Image;
   TNeoMediaType.mtVideo:
      If (LItem.Image <> '') And TFile.Exists(LItem.Image) Then
         Result := LItem.Image;
   TNeoMediaType.mtAudio:
      Result := '';
End;
End;

Function TNeoCarousel.Video : String;
Begin
Result := Video(FSelectedIndex);
End;

Function TNeoCarousel.Video(Const aIndex : Integer) : String;
Begin
Result := '';
If (aIndex < 0) Or (aIndex >= FItems.Count) Then Exit;
If FItems[aIndex].MediaType = TNeoMediaType.mtVideo Then
   Result := FItems[aIndex].MediaPath;
End;

Function TNeoCarousel.Audio : String;
Begin
Result := Audio(FSelectedIndex);
End;

Function TNeoCarousel.Audio(Const aIndex : Integer) : String;
Begin
Result := '';
If (aIndex < 0) Or (aIndex >= FItems.Count) Then Exit;
If FItems[aIndex].MediaType = TNeoMediaType.mtAudio Then
   Result := FItems[aIndex].MediaPath;
End;

Function TNeoCarousel.CanHandleDrag(Const aDx, aDy : Single) : Boolean;
Begin
Result := Abs(aDx) >= (Abs(aDy) * 0.8);
End;

Function TNeoCarousel.SelectionType : TNeoMediaType;
Begin
If (FSelectedIndex < 0) Or (FSelectedIndex >= FItems.Count) Then
   Result := TNeoMediaType.mtImage
Else
   Result := FItems[FSelectedIndex].MediaType;
End;

Function TNeoCarousel.SelectionIsImage : Boolean;
Begin
Result := (FSelectedIndex >= 0) And (FSelectedIndex < FItems.Count) And
   (FItems[FSelectedIndex].MediaType = TNeoMediaType.mtImage);
End;

Function TNeoCarousel.SelectionIsVideo : Boolean;
Begin
Result := (FSelectedIndex >= 0) And (FSelectedIndex < FItems.Count) And
   (FItems[FSelectedIndex].MediaType = TNeoMediaType.mtVideo);
End;

Function TNeoCarousel.SelectionIsAudio : Boolean;
Begin
Result := (FSelectedIndex >= 0) And (FSelectedIndex < FItems.Count) And
   (FItems[FSelectedIndex].MediaType = TNeoMediaType.mtAudio);
End;

Function TNeoCarousel.BeginConfig : TNeoCarouselBuilder;
Begin
Result := TNeoCarouselBuilder.Create(Self);
End;

Function TNeoCarousel.Config : TNeoCarouselBuilder;
Begin
Result := BeginConfig;
End;

Procedure TNeoCarousel.RebuildStrategy;
Var
   LAvail, LNewVP : Single;
   LPrevLarge, LPrevKeylines : Single;
   LPrevKeyCount : Integer;
Begin
LAvail := PropWidth;
If (LAvail <= 1) Or (PropHeight <= 1) Then
   Begin
   FStrategyOk := False;
   Exit;
   End;

LNewVP := Max(1, LAvail - FContentPadL - FContentPadR);
{ Evita re-solver em micro-variacoes de largura (ex.: scrollbar do pai) }
If FStrategyOk And SameValue(LNewVP, FViewportWidth, 1.0) And
   SameValue(FStrategyHeight, PropHeight, 1.0) And
   (FStrategyVariant = FVariant) And (FStrategyColumns = FColumns) Then
   Exit;

LPrevLarge    := FLargeSize;
LPrevKeyCount := FKeylineCount;

FStrategyOk := False;

Case FVariant Of
   TNeoCarouselVariant.FullScreen:
      Begin
      FViewportWidth := LNewVP;
      FLargeSize  := FViewportWidth;
      FMediumSize := FLargeSize;
      FSmallSize  := FLargeSize;
      FLargeCount := 1;
      FMediumCount := 0;
      FSmallCount := 0;
      FKeylineCount := 1;
      End;

   TNeoCarouselVariant.List:
      Begin
      FViewportWidth := LNewVP;
      If FColumns > 0 Then
         FLargeSize := Max(1, (FViewportWidth - Max(0, FColumns - 1) * FGap) / FColumns)
      Else
         FLargeSize := Min(Max(1, FPreferredWidth), FViewportWidth);
      FMediumSize := FLargeSize;
      FSmallSize  := FLargeSize;
      FLargeCount := 1;
      FMediumCount := 0;
      FSmallCount := 0;
      FKeylineCount := 1;
      End;

Else { MultiBrowse, CenterBrowse }
   Begin
   FViewportWidth := LNewVP;
   If FVariant = TNeoCarouselVariant.CenterBrowse Then
      SolveCenterBrowseArrangement
   Else
      SolveMultiBrowseArrangement;
   End;
End;

FStrategyOk       := FLargeSize > 0;
FStrategyHeight   := PropHeight;
FStrategyVariant  := FVariant;
FStrategyColumns  := FColumns;
{ So invalida cache de bounds se o layout de fato mudou }
If (Not SameValue(LPrevLarge, FLargeSize, 0.5)) Or (LPrevKeyCount <> FKeylineCount) Then
   FBoundsScrollX := -1;
End;

Procedure TNeoCarousel.SolveMultiBrowseArrangement;
Var
   LTargetLarge, LTargetSmall, LTargetMedium, LAvailSizes : Single;
   LAllowSmall, LAllowMedium : Boolean;
   LA : TNeoCarouselArrangement;
   LN, LLarge, LMed, LSmall : Integer;
Begin
LTargetLarge := Min(Max(1, FPreferredWidth), FViewportWidth);
If PropHeight > 1 Then
   LTargetLarge := Min(LTargetLarge, PropHeight * CMaxLargeAspect);
LTargetSmall  := EnsureRange(LTargetLarge / 3, FMinSmallWidth, FMaxSmallWidth);
LTargetMedium := (LTargetLarge + LTargetSmall) / 2;

If FColumns > 0 Then
   Begin
   LN := Max(1, FColumns);
   If LN = 1 Then
      Begin
      LLarge := 1; LMed := 0; LSmall := 0;
      End
   Else If LN = 2 Then
      Begin
      LLarge := 1; LMed := 1; LSmall := 0;
      End
   Else
      Begin
      LLarge := Max(1, LN - 2);
      LMed   := 1;
      LSmall := 1;
      End;
   LAvailSizes := FViewportWidth - (LN - 1) * FGap;
   LA := MakeArrangement(1, LSmall, LMed, LLarge,
      LTargetSmall, FMinSmallWidth, FMaxSmallWidth, LTargetMedium, LTargetLarge, Max(1, LAvailSizes));
   End
Else
   Begin
   LAllowSmall  := FViewportWidth > FMinSmallWidth * 2;
   LAllowMedium := True;

   LA := FindLowestCostArrangement(FViewportWidth, LTargetSmall, FMinSmallWidth, FMaxSmallWidth,
      LTargetMedium, LTargetLarge, FGap, LAllowSmall, LAllowMedium);

   If (LA.MediumCount = 0) And (LA.SmallCount = 0) And (FViewportWidth > 2 * FMinSmallWidth) Then
      Begin
      LA := MakeArrangement(1, 1, 0, Max(1, LA.LargeCount),
         LTargetSmall, FMinSmallWidth, FMaxSmallWidth, LTargetMedium, LTargetLarge,
         FViewportWidth - (Max(1, LA.LargeCount) + 1 - 1) * FGap);
      End;
   End;

FLargeCount  := LA.LargeCount;
FMediumCount := LA.MediumCount;
FSmallCount  := LA.SmallCount;
FLargeSize   := LA.LargeSize;
FMediumSize  := LA.MediumSize;
FSmallSize   := LA.SmallSize;
FKeylineCount := FLargeCount + FMediumCount + FSmallCount;

If FItems.Count > 0 Then
   EnsureArrangementFitsItemCount;

BuildMultiBrowseKeylines;
End;

Procedure TNeoCarousel.SolveCenterBrowseArrangement;
Var
   LTargetLarge, LTargetSmall, LTargetMedium : Single;
   LA : TNeoCarouselArrangement;
   LN, LCols : Integer;
Begin
LTargetLarge := Min(Max(1, FPreferredWidth), FViewportWidth);
If PropHeight > 1 Then
   LTargetLarge := Min(LTargetLarge, PropHeight * CMaxLargeAspect);
LTargetSmall  := EnsureRange(LTargetLarge / 3, FMinSmallWidth, FMaxSmallWidth);
LTargetMedium := (LTargetLarge + LTargetSmall) / 2;

If FColumns > 0 Then
   Begin
   LCols := Max(1, FColumns);
   If (LCols > 1) And ((LCols Mod 2) = 0) Then
      Inc(LCols); { preferir impar para simetria }
   LN := LCols;
   FSmallCount  := Max(0, (LN - 1) Div 2);
   FMediumCount := 0;
   If FSmallCount > 0 Then
      Begin
      { metade media + metade small quando couber }
      If LN >= 5 Then
         Begin
         FMediumCount := 2;
         FSmallCount  := Max(0, LN - 1 - FMediumCount);
         If (FSmallCount Mod 2) <> 0 Then
            Dec(FSmallCount);
         End;
      End;
   LA := MakeArrangement(1, FSmallCount, FMediumCount, 1,
      LTargetSmall, FMinSmallWidth, FMaxSmallWidth, LTargetMedium, LTargetLarge,
      Max(1, FViewportWidth - (LN - 1) * FGap));
   FLargeCount   := 1;
   FLargeSize    := LA.LargeSize;
   FMediumSize   := LA.MediumSize;
   FSmallSize    := LA.SmallSize;
   FSmallCount   := LA.SmallCount;
   FMediumCount  := LA.MediumCount;
   FKeylineCount := 1 + FMediumCount + FSmallCount;
   End
Else
   Begin
   LA := FindCenterBrowseArrangement(FViewportWidth, LTargetSmall, FMinSmallWidth, FMaxSmallWidth,
      LTargetMedium, LTargetLarge, FGap, LN, FSmallCount, FMediumCount);

   FLargeCount   := 1;
   FLargeSize    := LA.LargeSize;
   FMediumSize   := LA.MediumSize;
   FSmallSize    := LA.SmallSize;
   FKeylineCount := LN;
   End;

If FItems.Count > 0 Then
   EnsureCenterArrangementFitsItemCount;

BuildCenterBrowseKeylines;
End;

Procedure TNeoCarousel.EnsureCenterArrangementFitsItemCount;
Var
   LSurplus, LTargetLarge, LTargetSmall, LTargetMedium, LAvail : Single;
   LA : TNeoCarouselArrangement;
   LSC, LMC : Integer;
Begin
If FKeylineCount <= FItems.Count Then Exit;
LSurplus := FKeylineCount - FItems.Count;
LSC := FSmallCount;
LMC := FMediumCount;

While LSurplus > 0 Do
   Begin
   If LSC >= 2 Then
      LSC := LSC - 2
   Else If LMC >= 2 Then
      LMC := LMC - 2
   Else If LSC > 0 Then
      Dec(LSC)
   Else If LMC > 0 Then
      Dec(LMC)
   Else
      Break;
   LSurplus := LSurplus - 1;
   End;

If (LSC = FSmallCount) And (LMC = FMediumCount) Then Exit;

LTargetLarge  := FLargeSize;
LTargetSmall  := FSmallSize;
LTargetMedium := FMediumSize;
LAvail := FViewportWidth - ((1 + LMC + LSC) - 1) * FGap;
LA := MakeArrangement(1, LSC, LMC, 1, LTargetSmall, FMinSmallWidth, FMaxSmallWidth,
   LTargetMedium, LTargetLarge, Max(1, LAvail));

FSmallCount   := LA.SmallCount;
FMediumCount  := LA.MediumCount;
FLargeSize    := LA.LargeSize;
FMediumSize   := LA.MediumSize;
FSmallSize    := LA.SmallSize;
FKeylineCount := 1 + FSmallCount + FMediumCount;

While (FKeylineCount > 1) And ((FKeylineCount Mod 2) = 0) Do
   Begin
   If FSmallCount >= 2 Then
      FSmallCount := FSmallCount - 2
   Else If FMediumCount >= 2 Then
      FMediumCount := FMediumCount - 2
   Else
      Break;
   FKeylineCount := 1 + FSmallCount + FMediumCount;
   End;
End;

Procedure TNeoCarousel.EnsureArrangementFitsItemCount;
Var
   LSurplus, LTargetLarge, LTargetSmall, LTargetMedium, LAvail : Single;
   LA : TNeoCarouselArrangement;
   LSC, LMC, LLC : Integer;
Begin
If FKeylineCount <= FItems.Count Then Exit;
LSurplus := FKeylineCount - FItems.Count;
LSC := FSmallCount;
LMC := FMediumCount;
LLC := FLargeCount;

While LSurplus > 0 Do
   Begin
   If LSC > 0 Then
      Dec(LSC)
   Else If LMC > 1 Then
      Dec(LMC)
   Else If LLC > 1 Then
      Dec(LLC)
   Else
      Break;
   LSurplus := LSurplus - 1;
   End;

If (LSC = FSmallCount) And (LMC = FMediumCount) And (LLC = FLargeCount) Then Exit;

LTargetLarge  := FLargeSize;
LTargetSmall  := FSmallSize;
LTargetMedium := FMediumSize;
LAvail := FViewportWidth - ((LLC + LMC + LSC) - 1) * FGap;
LA := MakeArrangement(1, LSC, LMC, LLC, LTargetSmall, FMinSmallWidth, FMaxSmallWidth,
   LTargetMedium, LTargetLarge, Max(1, LAvail));

FLargeCount   := LA.LargeCount;
FMediumCount  := LA.MediumCount;
FSmallCount   := LA.SmallCount;
FLargeSize    := LA.LargeSize;
FMediumSize   := LA.MediumSize;
FSmallSize    := LA.SmallSize;
FKeylineCount := FLargeCount + FMediumCount + FSmallCount;
End;

Function TNeoCarousel.PageStride : Single;
Begin
If FVariant = TNeoCarouselVariant.List Then
   Result := FLargeSize + FGap
Else
   Result := FLargeSize;
If Result < 1 Then Result := 1;
End;

Function TNeoCarousel.UsesKeylineLayout : Boolean;
Begin
Result := (FVariant = TNeoCarouselVariant.MultiBrowse) Or
   (FVariant = TNeoCarouselVariant.CenterBrowse);
End;

Function TNeoCarousel.IsCircularActive : Boolean;
Begin
Result := FCircular And (FItems.Count >= 2);
End;

Function TNeoCarousel.ModIndex(Const aIndex : Integer) : Integer;
Var
   N : Integer;
Begin
N := FItems.Count;
If N <= 0 Then
   Exit(0);
Result := aIndex Mod N;
If Result < 0 Then
   Result := Result + N;
End;

Function TNeoCarousel.ScrollCycle : Single;
Begin
Result := Max(1, FItems.Count) * PageStride;
End;

Function TNeoCarousel.MinScroll : Single;
Begin
If IsCircularActive Then
   Result := 0
Else If FVariant = TNeoCarouselVariant.CenterBrowse Then
   Result := -(FViewportWidth - FLargeSize) * 0.5
Else
   Result := 0;
End;

Function TNeoCarousel.MaxScroll : Single;
Begin
If FItems.Count <= 1 Then
   Result := 0
Else If IsCircularActive Then
   Result := ScrollCycle { so para referencia; clamp usa renorm }
Else If FVariant = TNeoCarouselVariant.MultiBrowse Then
   { Blank trailing: ultimo item na keyline large a esquerda }
   Result := Max(0, (FItems.Count - 1) * FLargeSize)
Else If FVariant = TNeoCarouselVariant.CenterBrowse Then
   Result := Max(0, (FItems.Count - 1) * FLargeSize - (FViewportWidth - FLargeSize) * 0.5)
Else
   Result := (FItems.Count - 1) * PageStride;
End;

Function TNeoCarousel.ClampOrRenormScroll(Const aScroll : Single) : Single;
Var
   LCycle, LMin : Single;
Begin
If IsCircularActive Then
   Begin
   LCycle := ScrollCycle;
   If FVariant = TNeoCarouselVariant.CenterBrowse Then
      LMin := -(FViewportWidth - FLargeSize) * 0.5
   Else
      LMin := 0;
   Result := aScroll;
   If LCycle > 0 Then
      Begin
      While Result >= (LMin + LCycle) Do
         Result := Result - LCycle;
      While Result < LMin Do
         Result := Result + LCycle;
      End;
   End
Else
   Result := EnsureRange(aScroll, MinScroll, MaxScroll);
End;

Function TNeoCarousel.ScrollForIndex(Const aIndex : Integer) : Single;
Var
   LIdx : Integer;
Begin
If FItems.Count <= 1 Then
   Exit(0);
If IsCircularActive Then
   LIdx := ModIndex(aIndex)
Else
   LIdx := EnsureRange(aIndex, 0, FItems.Count - 1);

If FVariant = TNeoCarouselVariant.CenterBrowse Then
   { Item focal centralizado; extremos geram blank quando nao circular }
   Result := LIdx * FLargeSize - (FViewportWidth - FLargeSize) * 0.5
Else
   { MultiBrowse / List / Full: evidencia / item alinhado a esquerda }
   Result := LIdx * PageStride;

If Not IsCircularActive Then
   Result := EnsureRange(Result, MinScroll, MaxScroll);
End;

Procedure TNeoCarousel.ApplyItemsChanged;
Begin
If FUpdateCount > 0 Then Exit;
If Not FStarted Then Exit;
RebuildStrategy;
If FItems.Count = 0 Then
   Begin
   FSelectedIndex := -1;
   FScrollX := 0;
   End
Else
   Begin
   If FSelectedIndex < 0 Then
      Begin
      If FInitialIndex >= 0 Then
         FSelectedIndex := EnsureRange(FInitialIndex, 0, FItems.Count - 1)
      Else
         FSelectedIndex := 0;
      End
   Else If FSelectedIndex >= FItems.Count Then
      FSelectedIndex := FItems.Count - 1;
   FScrollX := ClampOrRenormScroll(ScrollForIndex(FSelectedIndex));
   End;
LayoutAndInvalidate;
NotifyIndexChange;
End;

Procedure TNeoCarousel.LayoutAndInvalidate;
Begin
{ RebuildStrategy agora e barato se viewport nao mudou }
RebuildStrategy;
InvalidateControl;
End;

Function TNeoCarousel.NearestIndex : Integer;
Begin
If FItems.Count = 0 Then Exit(0);

If FVariant = TNeoCarouselVariant.CenterBrowse Then
   Result := Round((FScrollX + (FViewportWidth - FLargeSize) * 0.5) / Max(1, FLargeSize))
Else
   Result := Round(FScrollX / Max(1, PageStride));

If IsCircularActive Then
   Result := ModIndex(Result)
Else
   Result := EnsureRange(Result, 0, FItems.Count - 1);
End;

Function TNeoCarousel.FlingAdvanceThreshold : Single;
Begin
If UsesKeylineLayout Then
   Result := Max(CFlingAdvanceMin, FLargeSize * CFlingAdvancePct)
Else
   Result := Max(CFlingAdvanceMin, PageStride * CFlingAdvancePct);
End;

Function TNeoCarousel.SnapTargetIndexThreshold(Const aDirectionHint : Single) : Integer;
Var
   I, LBest, LCount : Integer;
   LDist, LD, LStop, LDelta, LCommitDist : Single;
   LForward : Boolean;
Begin
LCount := FItems.Count;
If LCount = 0 Then
   Exit(0);

LCommitDist := Max(1, PageStride) * CSnapCommitPct;
If aDirectionHint <= -FlingAdvanceThreshold Then
   LForward := True
Else If aDirectionHint >= FlingAdvanceThreshold Then
   LForward := False
Else
   LForward := FScrollX >= ScrollForIndex(FSelectedIndex);

LBest := NearestIndex;
LDist := MaxSingle;
For I := 0 To LCount - 1 Do
   Begin
   LStop := ScrollForIndex(I);
   If IsCircularActive Then
      Begin
      { Distancia no ciclo }
      LD := Abs(FScrollX - LStop);
      LD := Min(LD, Abs(LD - ScrollCycle));
      End
   Else
      LD := Abs(FScrollX - LStop);
   If LD < LDist Then
      Begin
      LDist := LD;
      LBest := I;
      End;
   End;

LStop := ScrollForIndex(LBest);
If LForward Then
   Begin
   LDelta := FScrollX - LStop;
   If IsCircularActive And (LDelta < -ScrollCycle * 0.5) Then
      LDelta := LDelta + ScrollCycle;
   If (LDelta > LCommitDist) Then
      Begin
      If IsCircularActive Then
         LBest := ModIndex(LBest + 1)
      Else If LBest < LCount - 1 Then
         Inc(LBest);
      End;
   End
Else
   Begin
   LDelta := LStop - FScrollX;
   If IsCircularActive And (LDelta < -ScrollCycle * 0.5) Then
      LDelta := LDelta + ScrollCycle;
   If (LDelta > LCommitDist) Then
      Begin
      If IsCircularActive Then
         LBest := ModIndex(LBest - 1)
      Else If LBest > 0 Then
         Dec(LBest);
      End;
   End;

Result := LBest;
End;

Function TNeoCarousel.SnapTargetIndex(Const aDirectionHint : Single) : Integer;
Var
   I, LBest : Integer;
   LDist, LD : Single;
Begin
If FItems.Count = 0 Then
   Exit(0);

If FFlingMode = TNeoCarouselFlingMode.SingleAdvance Then
   Exit(SnapTargetIndexThreshold(aDirectionHint));

If UsesKeylineLayout Or (FVariant = TNeoCarouselVariant.List) Or
   (FVariant = TNeoCarouselVariant.FullScreen) Then
   Begin
   LBest := 0;
   LDist := MaxSingle;
   For I := 0 To FItems.Count - 1 Do
      Begin
      LD := Abs(FScrollX - ScrollForIndex(I));
      If IsCircularActive Then
         LD := Min(LD, Abs(LD - ScrollCycle));
      If LD < LDist Then
         Begin
         LDist := LD;
         LBest := I;
         End;
      End;
   Result := LBest;
   End
Else
   Result := NearestIndex;
End;

Function TNeoCarousel.ResolveFlingTarget(Const aVelocityX : Single) : Integer;
Var
   LSteps : Integer;
Begin
If FFlingMode = TNeoCarouselFlingMode.SingleAdvance Then
   Result := SnapTargetIndex(aVelocityX)
Else
   Begin
   LSteps := Round(aVelocityX / Max(1, PageStride));
   If IsCircularActive Then
      Result := ModIndex(FSelectedIndex - LSteps)
   Else
      Result := EnsureRange(FSelectedIndex - LSteps, 0, FItems.Count - 1);
   End;
End;

Function TNeoCarousel.SnapAnimationDuration(Const aStartScroll, aTargetScroll : Single) : Single;
Var
   LStride, LDist : Single;
Begin
LStride := Max(1, FLargeSize);
LDist := Abs(aTargetScroll - aStartScroll);
If IsCircularActive Then
   LDist := Min(LDist, Abs(LDist - ScrollCycle));
Result := EnsureRange(LDist / LStride * 0.22, CSnapDurationMin, CSnapDurationMax);
End;

Procedure TNeoCarousel.SnapToIndex(Const aIndex : Integer; Const aAnimate : Boolean);
Var
   LTarget, LStart, LDur, LCycle : Single;
   LIdx : Integer;
Begin
If Not FStarted Then Exit;
If FItems.Count = 0 Then Exit;
If IsCircularActive Then
   LIdx := ModIndex(aIndex)
Else
   LIdx := EnsureRange(aIndex, 0, FItems.Count - 1);

LTarget := ScrollForIndex(LIdx);
LStart  := FScrollX;

{ Circular: escolher o caminho mais curto no ciclo }
If IsCircularActive Then
   Begin
   LCycle := ScrollCycle;
   If Abs((LTarget + LCycle) - LStart) < Abs(LTarget - LStart) Then
      LTarget := LTarget + LCycle
   Else If Abs((LTarget - LCycle) - LStart) < Abs(LTarget - LStart) Then
      LTarget := LTarget - LCycle;
   End;

FSelectedIndex := LIdx;

If FSnapAnimID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FSnapAnimID);
   FSnapAnimID := 0;
   End;

If (Not aAnimate) Or SameValue(LTarget, LStart, 0.5) Then
   Begin
   FSnapLocked     := False;
   FScrollingPaint := False;
   FScrollX        := ClampOrRenormScroll(LTarget);
   LayoutAndInvalidate;
   NotifyIndexChange;
   Exit;
   End;

LDur := SnapAnimationDuration(LStart, LTarget);
FSnapLocked := True;
FScrollingPaint := True;

FSnapAnimID := TNeoAnimator.Setup
   .StartFrom(LStart)
   .FinishAt(LTarget)
   .Duration(LDur)
   .Interpolation.Quintic
   .AniType.EaseOut
   .AnimateFloat(
      Procedure(aId : Integer; aValue : Single)
      Begin
      FScrollX := aValue;
      InvalidateControl;
      End)
   .OnFinish(
      Procedure
      Begin
      FSnapAnimID     := 0;
      FSnapLocked     := False;
      FScrollingPaint := False;
      FScrollX        := ClampOrRenormScroll(LTarget);
      NotifyIndexChange;
      InvalidateControl;
      End)
   .Start;
End;

Procedure TNeoCarousel.SnapToNearest;
Begin
SnapToIndex(SnapTargetIndex(0), True);
End;

Procedure TNeoCarousel.BuildMultiBrowseKeylines;
Var
   I, N : Integer;
   LX   : Single;
   LSizes : TArray<Single>;
Begin
N := FKeylineCount;
If N < 1 Then Exit;

SetLength(LSizes, N);
SetLength(FStartKeylines, N);

I := 0;
While I < FLargeCount Do
   Begin
   LSizes[I] := FLargeSize;
   Inc(I);
   End;
While I < (FLargeCount + FMediumCount) Do
   Begin
   LSizes[I] := FMediumSize;
   Inc(I);
   End;
While I < N Do
   Begin
   LSizes[I] := FSmallSize;
   Inc(I);
   End;

{ Sempre [L..L | M | S] encostado à esquerda — evidencia nunca inverte }
LX := 0;
For I := 0 To N - 1 Do
   Begin
   FStartKeylines[I].Size             := LSizes[I];
   FStartKeylines[I].Offset           := LX + LSizes[I] / 2;
   FStartKeylines[I].UnadjustedOffset := FLargeSize / 2 + I * FLargeSize;
   LX := LX + LSizes[I] + FGap;
   End;

FEndShiftDist := Max(FLargeSize, FMediumSize + FGap);
End;

Function TNeoCarousel.CenterSizeForDistance(Const aDist : Integer) : Single;
Begin
If aDist <= 0 Then
   Result := FLargeSize
Else If aDist = 1 Then
   Begin
   If FMediumCount > 0 Then
      Result := FMediumSize
   Else
      Result := FSmallSize;
   End
Else
   Result := FSmallSize;
End;

Procedure TNeoCarousel.BuildCenterLayoutSizes(out aCenter, aStart, aEnd : TArray<Single>);
Var
   N, C, Dist, IdxL, IdxR, I, LM, LS : Integer;
   LSize : Single;
Begin
N := FKeylineCount;
SetLength(aCenter, N);
SetLength(aStart, N);
SetLength(aEnd, N);
If N < 1 Then Exit;

C := N Div 2;
For Dist := 0 To C Do
   Begin
   LSize := CenterSizeForDistance(Dist);
   If Dist = 0 Then
      aCenter[C] := LSize
   Else
      Begin
      IdxL := C - Dist;
      IdxR := C + Dist;
      aCenter[IdxL] := LSize;
      aCenter[IdxR] := LSize;
      End;
   End;

I := 0;
aStart[I] := FLargeSize;
Inc(I);
For LM := 1 To FMediumCount Do
   Begin
   aStart[I] := FMediumSize;
   Inc(I);
   End;
For LS := 1 To FSmallCount Do
   Begin
   aStart[I] := FSmallSize;
   Inc(I);
   End;

For I := 0 To N - 1 Do
   aEnd[I] := aStart[N - 1 - I];
End;

Procedure TNeoCarousel.BuildCenterBrowseKeylines;
Var
   I, N, C, LDist : Integer;
   LX, LTotal, LStartX : Single;
   LCenter, LStart, LEnd : TArray<Single>;
Begin
N := FKeylineCount;
If N < 1 Then Exit;

BuildCenterLayoutSizes(LCenter, LStart, LEnd);
C := N Div 2;

SetLength(FStartKeylines, N);
SetLength(FCenterKeylines, N);

{ Mantem start so por compat, mas ativo e sempre o centro (blank nos extremos via scroll) }
LX := 0;
For I := 0 To N - 1 Do
   Begin
   FStartKeylines[I].Size             := LStart[I];
   FStartKeylines[I].Offset           := LX + LStart[I] / 2;
   FStartKeylines[I].UnadjustedOffset := FLargeSize / 2 + I * FLargeSize;
   LX := LX + LStart[I] + FGap;
   End;

{ Center: simetrico — [S.. | M | L | M | S..] com focal no centro do viewport }
LTotal := -FGap;
For I := 0 To N - 1 Do
   LTotal := LTotal + LCenter[I] + FGap;
LStartX := (FViewportWidth - LTotal) / 2;
LX := LStartX;
For I := 0 To N - 1 Do
   Begin
   LDist := I - C;
   FCenterKeylines[I].Size             := LCenter[I];
   FCenterKeylines[I].Offset           := LX + LCenter[I] / 2;
   FCenterKeylines[I].UnadjustedOffset := (FViewportWidth / 2) + LDist * FLargeSize;
   LX := LX + LCenter[I] + FGap;
   End;

FEndShiftDist := Max(FLargeSize, FMediumSize + FGap) * Max(1, (N - 1) Div 2);
End;

Function TNeoCarousel.LerpKeyline(Const aA, aB : TNeoCarouselKeyline; Const aT : Single) : TNeoCarouselKeyline;
Begin
Result.Size             := aA.Size + (aB.Size - aA.Size) * aT;
Result.Offset           := aA.Offset + (aB.Offset - aA.Offset) * aT;
Result.UnadjustedOffset := aA.UnadjustedOffset + (aB.UnadjustedOffset - aA.UnadjustedOffset) * aT;
End;

Function TNeoCarousel.GetActiveKeylines : TArray<TNeoCarouselKeyline>;
Begin
If FVariant = TNeoCarouselVariant.CenterBrowse Then
   Begin
   If Length(FCenterKeylines) = 0 Then
      BuildCenterBrowseKeylines;
   { Sem Copy — compartilha o array (nao mutar no caller) }
   Exit(FCenterKeylines);
   End;

If Length(FStartKeylines) = 0 Then
   BuildMultiBrowseKeylines;
Result := FStartKeylines;
End;

Procedure TNeoCarousel.InterpolateItemAtUnadjusted(Const aUnadj : Single;
   Const aKeylines : TArray<TNeoCarouselKeyline>; out aSize, aOffset : Single);
Var
   I   : Integer;
   LT  : Single;
   LK0 : TNeoCarouselKeyline;
   LK1 : TNeoCarouselKeyline;
Begin
aSize   := FSmallSize;
aOffset := -FSmallSize;

If Length(aKeylines) = 0 Then Exit;

If aUnadj <= aKeylines[0].UnadjustedOffset Then
   Begin
   aSize   := aKeylines[0].Size;
   aOffset := aKeylines[0].Offset + (aUnadj - aKeylines[0].UnadjustedOffset);
   Exit;
   End;

If aUnadj >= aKeylines[High(aKeylines)].UnadjustedOffset Then
   Begin
   aSize   := aKeylines[High(aKeylines)].Size;
   aOffset := aKeylines[High(aKeylines)].Offset + (aUnadj - aKeylines[High(aKeylines)].UnadjustedOffset);
   Exit;
   End;

For I := 0 To High(aKeylines) - 1 Do
   Begin
   LK0 := aKeylines[I];
   LK1 := aKeylines[I + 1];
   If (aUnadj >= LK0.UnadjustedOffset) And (aUnadj <= LK1.UnadjustedOffset) Then
      Begin
      LT := (aUnadj - LK0.UnadjustedOffset) / Max(0.001, LK1.UnadjustedOffset - LK0.UnadjustedOffset);
      aSize   := LK0.Size + (LK1.Size - LK0.Size) * LT;
      aOffset := LK0.Offset + (LK1.Offset - LK0.Offset) * LT;
      Exit;
      End;
   End;
End;

Procedure TNeoCarousel.RebuildItemBounds;
Var
   I, K, LLogical, LSlots : Integer;
   LUnadj     : Single;
   LSize      : Single;
   LOffset    : Single;
   LX, LY, LH : Single;
   LKL        : TArray<TNeoCarouselKeyline>;
   LFocalIdx  : Integer;
   LSizes     : TArray<Single>;
   LCenters   : TArray<Single>;
   LLeft      : Single;
   LPlaced    : TArray<Boolean>;
   LPrev      : Integer;
   LFrac      : Single;
   LCycle     : Single;
Begin
If FItems.Count = 0 Then
   Begin
   SetLength(FItemBounds, 0);
   Exit;
   End;

If (Length(FItemBounds) = FItems.Count) And
   SameValue(FBoundsScrollX, FScrollX, 0.01) And
   (FBoundsGen = FKeylineCount) And
   FStrategyOk Then
   Exit;

SetLength(FItemBounds, FItems.Count);
If (Not FStrategyOk) Then
   Begin
   RebuildStrategy;
   If FItems.Count = 0 Then Exit;
   End;

LH := PropHeight;
LY := 0;
LKL := GetActiveKeylines;

If FVariant = TNeoCarouselVariant.FullScreen Then
   Begin
   For I := 0 To FItems.Count - 1 Do
      Begin
      LSize := FLargeSize;
      LX    := FContentPadL + I * PageStride - FScrollX;
      If IsCircularActive Then
         Begin
         While LX > FViewportWidth + LSize Do
            LX := LX - ScrollCycle;
         While LX + LSize < -LSize Do
            LX := LX + ScrollCycle;
         End;
      FItemBounds[I] := RectF(LX, LY, LX + LSize, LY + LH);
      End;
   FBoundsScrollX := FScrollX;
   FBoundsGen     := FKeylineCount;
   Exit;
   End;

If FVariant = TNeoCarouselVariant.List Then
   Begin
   For I := 0 To FItems.Count - 1 Do
      Begin
      LSize := FLargeSize;
      LX := FContentPadL + I * (FLargeSize + FGap) - FScrollX;
      If IsCircularActive Then
         Begin
         While LX > FViewportWidth + FLargeSize Do
            LX := LX - FItems.Count * (FLargeSize + FGap);
         While LX + FLargeSize < -FLargeSize Do
            LX := LX + FItems.Count * (FLargeSize + FGap);
         End;
      FItemBounds[I] := RectF(LX, LY, LX + LSize, LY + LH);
      End;
   FBoundsScrollX := FScrollX;
   FBoundsGen     := FKeylineCount;
   Exit;
   End;

{ MultiBrowse / CenterBrowse }
LFocalIdx := NearestIndex;

SetLength(LSizes, FItems.Count);
SetLength(LCenters, FItems.Count);

If IsCircularActive Then
   Begin
   { Offset fracionario do scroll — sem isso os frames ficam fixos nas keylines
     e so a foto "troca" quando NearestIndex muda. }
   LFrac := FScrollX - ScrollForIndex(LFocalIdx);
   LCycle := ScrollCycle;
   If LCycle > 0 Then
      Begin
      While LFrac > LCycle * 0.5 Do
         LFrac := LFrac - LCycle;
      While LFrac < -LCycle * 0.5 Do
         LFrac := LFrac + LCycle;
      End;

   SetLength(LPlaced, FItems.Count);
   For I := 0 To FItems.Count - 1 Do
      Begin
      LPlaced[I] := False;
      LSizes[I] := FSmallSize;
      LCenters[I] := -FSmallSize;
      FItemBounds[I] := RectF(-10000, LY, -10000, LY + LH);
      End;

   LSlots := Max(FKeylineCount + 2, FItems.Count);
   { K=0 primeiro, depois +/-1... — primeiro contato vence (copia mais proxima do focal) }
   LUnadj := (FLargeSize / 2) - LFrac;
   InterpolateItemAtUnadjusted(LUnadj, LKL, LSize, LOffset);
   LSizes[LFocalIdx]   := LSize;
   LCenters[LFocalIdx] := LOffset;
   LPlaced[LFocalIdx]  := True;

   For K := 1 To LSlots Do
      Begin
      LLogical := ModIndex(LFocalIdx + K);
      If Not LPlaced[LLogical] Then
         Begin
         LUnadj := (FLargeSize / 2) + K * FLargeSize - LFrac;
         InterpolateItemAtUnadjusted(LUnadj, LKL, LSize, LOffset);
         LSizes[LLogical]   := LSize;
         LCenters[LLogical] := LOffset;
         LPlaced[LLogical]  := True;
         End;

      LLogical := ModIndex(LFocalIdx - K);
      If Not LPlaced[LLogical] Then
         Begin
         LUnadj := (FLargeSize / 2) - K * FLargeSize - LFrac;
         InterpolateItemAtUnadjusted(LUnadj, LKL, LSize, LOffset);
         LSizes[LLogical]   := LSize;
         LCenters[LLogical] := LOffset;
         LPlaced[LLogical]  := True;
         End;
      End;

   LLeft := FContentPadL + LCenters[LFocalIdx] - LSizes[LFocalIdx] / 2;
   FItemBounds[LFocalIdx] := RectF(LLeft, LY, LLeft + LSizes[LFocalIdx], LY + LH);

   For I := 0 To FItems.Count - 1 Do
      LPlaced[I] := False;
   LPlaced[LFocalIdx] := True;

   For K := 1 To FItems.Count - 1 Do
      Begin
      LLogical := ModIndex(LFocalIdx + K);
      If Not LPlaced[LLogical] Then
         Begin
         LPrev := ModIndex(LFocalIdx + K - 1);
         LLeft := FItemBounds[LPrev].Right + FGap;
         FItemBounds[LLogical] := RectF(LLeft, LY, LLeft + LSizes[LLogical], LY + LH);
         LPlaced[LLogical] := True;
         End;

      LLogical := ModIndex(LFocalIdx - K);
      If Not LPlaced[LLogical] Then
         Begin
         LPrev := ModIndex(LFocalIdx - K + 1);
         LLeft := FItemBounds[LPrev].Left - FGap - LSizes[LLogical];
         FItemBounds[LLogical] := RectF(LLeft, LY, LLeft + LSizes[LLogical], LY + LH);
         LPlaced[LLogical] := True;
         End;
      End;
   End
Else
   Begin
   For I := 0 To FItems.Count - 1 Do
      Begin
      LUnadj := (FLargeSize / 2) + I * FLargeSize - FScrollX;
      InterpolateItemAtUnadjusted(LUnadj, LKL, LSize, LOffset);
      LSizes[I]   := LSize;
      LCenters[I] := LOffset;
      End;

   LLeft := FContentPadL + LCenters[LFocalIdx] - LSizes[LFocalIdx] / 2;
   FItemBounds[LFocalIdx] := RectF(LLeft, LY, LLeft + LSizes[LFocalIdx], LY + LH);

   For I := LFocalIdx - 1 DownTo 0 Do
      Begin
      LLeft := FItemBounds[I + 1].Left - FGap - LSizes[I];
      FItemBounds[I] := RectF(LLeft, LY, LLeft + LSizes[I], LY + LH);
      End;

   For I := LFocalIdx + 1 To FItems.Count - 1 Do
      Begin
      LLeft := FItemBounds[I - 1].Right + FGap;
      FItemBounds[I] := RectF(LLeft, LY, LLeft + LSizes[I], LY + LH);
      End;
   End;

FBoundsScrollX := FScrollX;
FBoundsGen     := FKeylineCount;
End;
Function TNeoCarousel.ItemDrawBounds(Const aIndex : Integer) : TRectF;
Begin
If (Length(FItemBounds) <> FItems.Count) Then
   RebuildItemBounds;
If (aIndex < 0) Or (aIndex >= Length(FItemBounds)) Then
   Exit(TRectF.Empty);
Result := FItemBounds[aIndex];
End;

Function TNeoCarousel.ImageCacheKey(Const aKey : String) : String;
Begin
If aKey.StartsWith('http', True) Then
   Result := aKey.ToLower
Else
   Result := aKey;
End;

Procedure TNeoCarousel.EnsureImage(Const aKey : String);
Var
   LKey : String;
   LImg : ISkImage;
   LRetryAfter : UInt64;
Begin
If aKey.IsEmpty Then Exit;
LKey := ImageCacheKey(aKey);
If FImageCache.ContainsKey(LKey) Then Exit;
If FImagePending.ContainsKey(LKey) Then Exit;
If FImageRetryAfter.TryGetValue(LKey, LRetryAfter) And (TThread.GetTickCount64 < LRetryAfter) Then
   Exit;

FImagePending.Add(LKey, 0);
LImg := NeoImages.GetImage(aKey,
   Procedure(aImg : ISkImage)
   Begin
   If Not Assigned(FImagePending) Then Exit;
   FImagePending.Remove(LKey);
   If (aImg <> Nil) And Assigned(FImageCache) Then
      Begin
      FImageRetryAfter.Remove(LKey);
      FImageCache.AddOrSetValue(LKey, aImg);
      InvalidateControl;
      End
   Else If Assigned(FImageRetryAfter) Then
      Begin
      { Falha de download: libera retry apos breve intervalo }
      FImageRetryAfter.AddOrSetValue(LKey, TThread.GetTickCount64 + 3000);
      InvalidateControl;
      End;
   End);
If LImg <> Nil Then
   Begin
   FImagePending.Remove(LKey);
   FImageRetryAfter.Remove(LKey);
   FImageCache.AddOrSetValue(LKey, LImg);
   End;
End;

Procedure TNeoCarousel.EnsureAudioPlaceholder;
Var
   LImg : ISkImage;
Begin
If FImageCache.ContainsKey(CAudioPlaceholderKey) Then Exit;
LImg := TNeoMediaPaths.EnsureAudioWaveImage;
If LImg <> Nil Then
   FImageCache.AddOrSetValue(CAudioPlaceholderKey, LImg);
End;

Procedure TNeoCarousel.DrawVideoPlayOverlay(Const aCanvas : ISkCanvas; Const aBounds : TRectF);
Var
   LPaint : ISkPaint;
   LCX, LCY, LR : Single;
   LPath : ISkPathBuilder;
   LTri  : ISkPath;
Begin
LCX := aBounds.CenterPoint.X;
LCY := aBounds.CenterPoint.Y;
LR  := Min(aBounds.Width, aBounds.Height) * 0.18;
LPaint := FDrawPaint;
LPaint.Shader := Nil;
LPaint.AntiAlias := True;
LPaint.Color := $99000000;
aCanvas.DrawCircle(LCX, LCY, LR, LPaint);
LPaint.Color := TAlphaColors.White;
LPath := FPathBuilder;
LPath.MoveTo(LCX - LR * 0.25, LCY - LR * 0.4);
LPath.LineTo(LCX - LR * 0.25, LCY + LR * 0.4);
LPath.LineTo(LCX + LR * 0.45, LCY);
LPath.Close;
LTri := LPath.Detach;
aCanvas.DrawPath(LTri, LPaint);
End;

Procedure TNeoCarousel.DrawTextLine(Const aCanvas : ISkCanvas; Const aText : String; Const aStyle : TNeoCarouselTextStyle; Const aBounds : TRectF);
Var
   LFont     : ISkFont;
   LPaint    : ISkPaint;
   LTypeface : ISkTypeface;
   LX, LY    : Single;
   LWidth    : Single;
   LMetrics  : TSkFontMetrics;
Begin
If (Not aStyle.PropVisible) Or aText.IsEmpty Then Exit;
LFont := TNeoCoreControl.CachedFont(aStyle.PropFontFamily, aStyle.PropFontSize,
   TSkFontStyle.Create(aStyle.PropFontWeight, TSkFontWidth.Normal, TSkFontSlant.Upright));
LPaint := FDrawPaint;
LPaint.Shader := Nil;
LPaint.Style := TSkPaintStyle.Fill;
LPaint.Color := aStyle.PropFontColor;
LPaint.AntiAlias := True;
LWidth := LFont.MeasureText(aText);
LFont.GetMetrics(LMetrics);
Case aStyle.PropHorzAlign Of
   TTextAlign.Center:   LX := aBounds.Left + (aBounds.Width - LWidth) / 2;
   TTextAlign.Trailing: LX := aBounds.Right - LWidth - aStyle.PropMargins.Right;
Else
   LX := aBounds.Left + aStyle.PropMargins.Left;
End;
Case aStyle.PropVertAlign Of
   TTextAlign.Center:   LY := aBounds.Top + (aBounds.Height + (-LMetrics.Ascent)) / 2;
   TTextAlign.Leading:  LY := aBounds.Top + aStyle.PropMargins.Top - LMetrics.Ascent;
Else
   LY := aBounds.Bottom - aStyle.PropMargins.Bottom - LMetrics.Descent;
End;
aCanvas.DrawSimpleText(aText, LX, LY, LFont, LPaint);
End;

Procedure TNeoCarousel.DrawSelectionDot(Const aCanvas : ISkCanvas; Const aBounds : TRectF; Const aSelected : Boolean);
Var
   LPaint : ISkPaint;
   LCX, LCY, LR : Single;
   LFill, LStroke : TAlphaColor;
Begin
If FSelectionMode = TNeoSelectionMode.smNone Then Exit;
LR  := CSelectDotSize / 2;
LCX := aBounds.Right - CSelectDotMargin - LR;
LCY := aBounds.Top + CSelectDotMargin + LR;
LFill := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
If LFill = TAlphaColors.Null Then
   LFill := NeoTheme.ActiveRole(TNeoRole.nrAccent).Panels.Primary.Background.Color;
LStroke := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Text.Color;
If LStroke = TAlphaColors.Null Then
   LStroke := NeoTheme.ActiveRole(FRole).Typography.Body.Color;

LPaint := FDrawPaint;
LPaint.Shader := Nil;
LPaint.AntiAlias := True;
If aSelected Then
   Begin
   LPaint.Style := TSkPaintStyle.Fill;
   LPaint.Color := LFill;
   aCanvas.DrawCircle(LCX, LCY, LR, LPaint);
   { check simples }
   LPaint.Style := TSkPaintStyle.Stroke;
   LPaint.StrokeWidth := 2;
   LPaint.Color := LStroke;
   aCanvas.DrawLine(LCX - 4, LCY, LCX - 1, LCY + 3.5, LPaint);
   aCanvas.DrawLine(LCX - 1, LCY + 3.5, LCX + 5, LCY - 3.5, LPaint);
   End
Else
   Begin
   LPaint.Style := TSkPaintStyle.Stroke;
   LPaint.StrokeWidth := 2;
   LPaint.Color := TAlphaColors.White;
   aCanvas.DrawCircle(LCX, LCY, LR, LPaint);
   LPaint.Style := TSkPaintStyle.Fill;
   LPaint.Color := $66000000;
   aCanvas.DrawCircle(LCX, LCY, LR - 1, LPaint);
   End;
End;

Procedure TNeoCarousel.DrawItem(Const aCanvas : ISkCanvas; Const aIndex : Integer; Const aBounds : TRectF);
Var
   LItem : TNeoCarouselItem;
   LImg  : ISkImage;
   LSrc, LDst, LTextBounds : TRectF;
   LRatioS, LRatioD : Single;
   LSize : TSizeF;
   LPaint : ISkPaint;
   LPathBuilder : ISkPathBuilder;
   LPath : ISkPath;
   LRound : ISkRoundRect;
   LRadii : TSkRoundRectRadii;
   LColors : TArray<TAlphaColor>;
   LPositions : TArray<Single>;
Begin
If (aIndex < 0) Or (aIndex >= FItems.Count) Then Exit;
If (aBounds.Right < 0) Or (aBounds.Left > PropWidth) Then Exit;

LItem := FItems[aIndex];
If LItem.MediaType = TNeoMediaType.mtAudio Then
   EnsureAudioPlaceholder
Else If Not LItem.Image.IsEmpty Then
   EnsureImage(LItem.Image);

aCanvas.Save;
Try
   LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(FCornerRadius, FCornerRadius);
   LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(FCornerRadius, FCornerRadius);
   LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(FCornerRadius, FCornerRadius);
   LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(FCornerRadius, FCornerRadius);
   FRoundRect.SetRect(aBounds, LRadii);
   LRound                                := FRoundRect;
   LPathBuilder                          := FPathBuilder;
   LPathBuilder.AddRoundRect(LRound);
   LPath := LPathBuilder.Detach;
   aCanvas.ClipPath(LPath, TSkClipOp.Intersect, True);

   LPaint           := FDrawPaint;
   LPaint.Shader    := Nil;
   LPaint.Style     := TSkPaintStyle.Fill;
   LPaint.AntiAlias := True;
   LPaint.Color     := $FF2B2B2B;
   aCanvas.DrawPath(LPath, LPaint);

   LImg := Nil;
   If LItem.MediaType = TNeoMediaType.mtAudio Then
      FImageCache.TryGetValue(CAudioPlaceholderKey, LImg)
   Else If Not LItem.Image.IsEmpty Then
      FImageCache.TryGetValue(ImageCacheKey(LItem.Image), LImg);

   If (LImg <> Nil) Then
      Begin
      LSrc := RectF(0, 0, LImg.Width, LImg.Height);
      LDst := aBounds;
      Case FScaleMode Of
         TNeoImageScaleMode.Stretch: ;
         TNeoImageScaleMode.Fit:
            Begin
            LRatioS := LImg.Width / Max(1, LImg.Height);
            LRatioD := aBounds.Width / Max(1, aBounds.Height);
            If LRatioS > LRatioD Then
               Begin
               LSize.cx := aBounds.Width;
               LSize.cy := aBounds.Width / LRatioS;
               End
            Else
               Begin
               LSize.cy := aBounds.Height;
               LSize.cx := aBounds.Height * LRatioS;
               End;
            LDst := RectF(0, 0, LSize.cx, LSize.cy).CenterAt(aBounds);
            End;
      Else
         Begin
         LRatioS := LImg.Width / Max(1, LImg.Height);
         LRatioD := aBounds.Width / Max(1, aBounds.Height);
         If LRatioS > LRatioD Then
            Begin
            LSize.cy := aBounds.Height;
            LSize.cx := aBounds.Height * LRatioS;
            End
         Else
            Begin
            LSize.cx := aBounds.Width;
            LSize.cy := aBounds.Width / LRatioS;
            End;
         LDst := RectF(0, 0, LSize.cx, LSize.cy).CenterAt(aBounds);
         End;
      End;
      aCanvas.DrawImageRect(LImg, LSrc, LDst, TSkSamplingOptions.Low, LPaint);
      End;

   If LItem.MediaType = TNeoMediaType.mtVideo Then
      DrawVideoPlayOverlay(aCanvas, aBounds);

   If (Not LItem.Title.IsEmpty) Or (Not LItem.Subtitle.IsEmpty) Then
      Begin
      SetLength(LColors, 2);
      SetLength(LPositions, 2);
      LColors[0] := $00000000;
      LColors[1] := $99000000;
      LPositions[0] := 0;
      LPositions[1] := 1;
      LPaint := FDrawPaint;
      LPaint.Style := TSkPaintStyle.Fill;
      LPaint.Shader := TSkShader.MakeGradientLinear(
         PointF(aBounds.Left, aBounds.Bottom - 72),
         PointF(aBounds.Left, aBounds.Bottom),
         LColors, LPositions, TSkTileMode.Clamp);
      aCanvas.DrawRect(RectF(aBounds.Left, aBounds.Bottom - 72, aBounds.Right, aBounds.Bottom), LPaint);
      End;

   LTextBounds := RectF(aBounds.Left, aBounds.Bottom - 64, aBounds.Right, aBounds.Bottom - 28);
   DrawTextLine(aCanvas, LItem.Title, FTitleStyle, LTextBounds);

   LTextBounds := RectF(aBounds.Left, aBounds.Bottom - 30, aBounds.Right, aBounds.Bottom);
   DrawTextLine(aCanvas, LItem.Subtitle, FSubtitleStyle, LTextBounds);

   DrawSelectionDot(aCanvas, aBounds, LItem.Selected);
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoCarousel.PaintMidground(Const aCanvas : ISkCanvas);
Var
   I : Integer;
Begin
Inherited;
If Not FStarted Then Exit;
If (Not FStrategyOk) Or (FItems.Count = 0) Then
   Begin
   RebuildStrategy;
   If FItems.Count = 0 Then Exit;
   End;

RebuildItemBounds;

{ Cards sao desenhados no midground (nao sao children) — clipa ao bounds do controle }
aCanvas.Save;
Try
   aCanvas.ClipRect(RectF(0, 0, PropWidth, PropHeight), TSkClipOp.Intersect, True);
   For I := 0 To FItems.Count - 1 Do
      DrawItem(aCanvas, I, FItemBounds[I]);
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoCarousel.Resize;
Var
   LNewVP : Single;
Begin
Inherited;
{ SetBounds ja marca dirty. So re-solver se a largura util mudou de verdade —
  evita custo do arrangement + Invalidate a cada micro-relayout do scroll pai. }
LNewVP := Max(1, PropWidth - FContentPadL - FContentPadR);
If FStrategyOk And SameValue(LNewVP, FViewportWidth, 1.0) And
   SameValue(FStrategyHeight, PropHeight, 1.0) Then
   Exit;
RebuildStrategy;
FScrollX := ClampOrRenormScroll(FScrollX);
End;

Procedure TNeoCarousel.OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
Var
   LDeltaX  : Single;
   LOld     : Single;
   LClamped : Boolean;
   LKilled  : Boolean;
   LWanted  : Single;
Begin
If Not FStarted Then Exit;
{ So processa apos lock horizontal — evita Invalidate a cada frame do scroll vertical do pai }
If FAxisLock <> 1 Then Exit;

LDeltaX := aNewPosition.X - FLastInertiaX;
FLastInertiaX := aNewPosition.X;
LKilled := Abs(LDeltaX) > 500;
If LKilled Then LDeltaX := 0;
If (FItems.Count = 0) Or SameValue(LDeltaX, 0, 0.01) Then
   Exit;

LOld    := FScrollX;
LWanted := FScrollX - LDeltaX;
FScrollX := ClampOrRenormScroll(LWanted);
LClamped := (Not IsCircularActive) And (Not SameValue(FScrollX, LWanted, 0.01));

{ Sem mudanca visual: nao suja a arvore (critico dentro de Layout.Scroll) }
If SameValue(FScrollX, LOld, 0.01) Then
   Begin
   If LClamped And (Not FDragging) And FInertia.Running Then
      Begin
      FInertia.Stop;
      OnPhysicalInertiaStopped;
      End;
   Exit;
   End;

FScrollingPaint := True;
InvalidateControl;

{ Inercia no 1o/ultimo card (nao circular): scroll visual ja parou }
If LClamped And (Not FDragging) And FInertia.Running Then
   Begin
   FInertia.Stop;
   OnPhysicalInertiaStopped;
   End;
End;

Procedure TNeoCarousel.OnPhysicalInertiaStopped;
Var
   LTargetIdx : Integer;
Begin
If Not FStarted Then Exit;
If FAxisLock <> 1 Then Exit;
LTargetIdx := SnapTargetIndex(FFlingHintX);
SnapToIndex(LTargetIdx, True);
FFlingHintX := 0;
End;

Procedure TNeoCarousel.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
If Not FStarted Then Exit;
If FSnapAnimID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FSnapAnimID);
   FSnapAnimID := 0;
   FSnapLocked := False;
   End;
FDownX             := aX;
FDownY             := aY;
FDragging          := True;
FMoved             := False;
FAxisLock          := -1;
FFlingHintX        := 0;
FLastInertiaX      := aX;
{ Nao engaja FInertia ainda — espera decidir eixo (horizontal vs scroll vertical do pai) }
Inherited;
End;

Procedure TNeoCarousel.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
Var
   LDx, LDy : Single;
Begin
If Not FStarted Then Exit;
Inherited;
If Not FDragging Then Exit;
If FAxisLock = 0 Then Exit; { ja cedeu ao pai }

LDx := aX - FDownX;
LDy := aY - FDownY;

If FAxisLock < 0 Then
   Begin
   If (Abs(LDx) <= CDragThreshold) And (Abs(LDy) <= CDragThreshold) Then
      Exit;
   FMoved := True;
   If Abs(LDy) > Abs(LDx) Then
      Begin
      { Gesto vertical dominante: nao compete com Layout.Scroll }
      FAxisLock := 0;
      FDragging := False;
      FInertia.Stop;
      Exit;
      End;
   FAxisLock := 1;
   FLastInertiaX := FDownX;
   FInertia.Reset(PointF(FDownX, FDownY)).MouseDown(PointF(FDownX, FDownY));
   FInertia.MouseMove(PointF(aX, aY));
   Exit;
   End;

{ FAxisLock = 1 }
If (Abs(LDx) > CDragThreshold) Or (Abs(LDy) > CDragThreshold) Then
   FMoved := True;
FInertia.MouseMove(PointF(aX, aY));
End;

Procedure TNeoCarousel.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Var
   LIdx : Integer;
Begin
If Not FStarted Then Exit;
Inherited;

If FAxisLock = 0 Then
   Begin
   FDragging    := False;
   FFlingHintX  := 0;
   Exit;
   End;

FFlingHintX := aX - FDownX;
If FDragging And (Not FMoved) Then
   Begin
   FInertia.Stop;
   LIdx := HitItemIndex(aX, aY);
   If LIdx >= 0 Then
      Begin
      { MultiBrowse + selecao: so marca/desmarca — nao move a evidencia }
      If (FVariant = TNeoCarouselVariant.MultiBrowse) And
         (FSelectionMode <> TNeoSelectionMode.smNone) Then
         ToggleSelection(LIdx)
      Else
         Begin
         SnapToIndex(LIdx, True);
         If FSelectionMode <> TNeoSelectionMode.smNone Then
            ToggleSelection(LIdx)
         Else If Assigned(FOnItemClick) Then
            FOnItemClick(LIdx);
         End;
      End;
   End
Else If FAxisLock = 1 Then
   FInertia.MouseUp(PointF(aX, aY))
Else
   FInertia.Stop;
FDragging := False;
End;

Function TNeoCarousel.HitItemIndex(Const aX, aY : Single) : Integer;
Var
   I : Integer;
   R : TRectF;
Begin
Result := -1;
RebuildItemBounds;
For I := 0 To FItems.Count - 1 Do
   Begin
   R := FItemBounds[I];
   If R.Contains(PointF(aX, aY)) Then
      Exit(I);
   End;
End;

Procedure TNeoCarousel.NotifySelectionChange;
Begin
If Assigned(FOnSelectionChange) Then
   FOnSelectionChange();
InvalidateControl;
End;

Procedure TNeoCarousel.NotifyIndexChange;
Begin
If Not FStarted Then Exit;
If FSelectedIndex = FLastNotifiedIndex Then Exit;
FLastNotifiedIndex := FSelectedIndex;
If Assigned(FOnChange) Then
   FOnChange(FSelectedIndex);
End;

Procedure TNeoCarousel.SetOnChange(Const aValue : TProc<Integer>);
Begin
FOnChange := aValue;
{ Só sincroniza o handler quando a apresentação já estiver ativa }
If FStarted And Assigned(FOnChange) Then
   Begin
   FLastNotifiedIndex := Low(Integer);
   NotifyIndexChange;
   End;
End;

Function TNeoCarousel.Start : TNeoCarousel;
Begin
Result := Self;
If FStarted Then Exit;
FStarted := True;
FLastNotifiedIndex := Low(Integer);
ApplyItemsChanged;
End;

Function TNeoCarousel.Stop : TNeoCarousel;
Begin
Result := Self;
If Not FStarted Then Exit;
If FSnapAnimID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FSnapAnimID);
   FSnapAnimID := 0;
   FSnapLocked := False;
   End;
FInertia.Stop;
FStarted := False;
FSelectedIndex := -1;
FScrollX := 0;
FDragging := False;
FAxisLock := -1;
If Assigned(FOnChange) And (FLastNotifiedIndex <> -1) Then
   Begin
   FLastNotifiedIndex := -1;
   FOnChange(-1);
   End
Else
   FLastNotifiedIndex := Low(Integer);
InvalidateControl;
End;

Function TNeoCarousel.Role : TNeoRoleBuilder<TNeoCarousel>;
Begin
Result := TNeoRoleBuilder<TNeoCarousel>.Create(Self);
End;

Procedure TNeoCarousel.ToggleSelection(Const aIndex : Integer);
Var
   LItem     : TNeoCarouselItem;
   LWasOn    : Boolean;
   I         : Integer;
Begin
If (aIndex < 0) Or (aIndex >= FItems.Count) Then Exit;
If FSelectionMode = TNeoSelectionMode.smNone Then Exit;

LWasOn := FItems[aIndex].Selected;
If FSelectionMode = TNeoSelectionMode.smSingle Then
   Begin
   For I := 0 To FItems.Count - 1 Do
      Begin
      LItem := FItems[I];
      If I = aIndex Then
         LItem.Selected := Not LWasOn
      Else
         LItem.Selected := False;
      FItems[I] := LItem;
      End;
   End
Else
   Begin
   LItem := FItems[aIndex];
   LItem.Selected := Not LItem.Selected;
   FItems[aIndex] := LItem;
   End;
NotifySelectionChange;
End;

Function TNeoCarousel.BeginUpdate : TNeoCarousel;
Begin
Result := Self;
Inc(FUpdateCount);
End;

Function TNeoCarousel.EndUpdate : TNeoCarousel;
Begin
Result := Self;
If FUpdateCount > 0 Then Dec(FUpdateCount);
If FUpdateCount = 0 Then ApplyItemsChanged;
End;

Function TNeoCarousel.Clear : TNeoCarousel;
Begin
Result := Self;
FItems.Clear;
FImageCache.Clear;
FImagePending.Clear;
FImageRetryAfter.Clear;
FSelectedIndex := -1;
FInitialIndex := -1;
FScrollX := 0;
If FUpdateCount = 0 Then ApplyItemsChanged;
End;

Function TNeoCarousel.AddImage(Const aImage, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarousel;
Begin
Result := Self;
FItems.Add(TNeoCarouselItem.CreateImage(aImage, aTitle, aSubtitle, aSelected));
EnsureImage(aImage);
If FUpdateCount = 0 Then ApplyItemsChanged;
End;

Function TNeoCarousel.AddVideo(Const aVideo, aThumb, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarousel;
Var
   LThumb : String;
Begin
Result := Self;
LThumb := aThumb;
If LThumb = '' Then
   Begin
   LThumb := TNeoMediaPaths.VideoThumbPath(aVideo);
   If Not TFile.Exists(LThumb) Then
      LThumb := '';
   End;
FItems.Add(TNeoCarouselItem.CreateVideo(aVideo, LThumb, aTitle, aSubtitle, aSelected));
If LThumb <> '' Then
   EnsureImage(LThumb);
If FUpdateCount = 0 Then ApplyItemsChanged;
End;

Function TNeoCarousel.AddAudio(Const aAudio, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarousel;
Begin
Result := Self;
FItems.Add(TNeoCarouselItem.CreateAudio(aAudio, aTitle, aSubtitle, aSelected));
EnsureAudioPlaceholder;
If FUpdateCount = 0 Then ApplyItemsChanged;
End;

Procedure TNeoCarousel.LoadMediasFromFolderInternal(Const aPath : String; Const aKinds : TNeoMediaKinds; Const aStartImageName : String);
Var
   LPath      : String;
   LExts      : TArray<String>;
   LExt       : String;
   LSR        : TSearchRec;
   LFiles     : TList<String>;
   LName      : String;
   LBaseName  : String;
   LStartIdx  : Integer;
   I          : Integer;
   LItemIdx   : Integer;
   LKind      : TNeoMediaType;
   LThumb     : String;
   LLower     : String;

   Function MatchesStartName(Const aFilePath : String) : Boolean;
   Begin
   Result := False;
   If aStartImageName.IsEmpty Then Exit;
   LBaseName := ChangeFileExt(ExtractFileName(aFilePath), '');
   Result := SameText(LBaseName, aStartImageName)
      Or SameText(ExtractFileName(aFilePath), aStartImageName);
   End;

   Function DetectKind(Const aFilePath : String; out aKind : TNeoMediaType) : Boolean;
   Begin
   Result := False;
   LLower := LowerCase(ExtractFileExt(aFilePath));
   If (LLower = '.png') Or (LLower = '.jpg') Or (LLower = '.jpeg') Or (LLower = '.webp') Then
      Begin
      { Ignora companions *_thumb.jpg na pasta — entram via vídeo. }
      If LLower = '.jpg' Then
         Begin
         LBaseName := ChangeFileExt(ExtractFileName(aFilePath), '');
         If LBaseName.EndsWith('_thumb', True) Then
            Exit(False);
         End;
      aKind := TNeoMediaType.mtImage;
      Result := TNeoMediaType.mtImage In aKinds;
      End
   Else If (LLower = '.mp4') Or (LLower = '.avi') Or (LLower = '.mov') Or (LLower = '.m4v') Then
      Begin
      aKind := TNeoMediaType.mtVideo;
      Result := TNeoMediaType.mtVideo In aKinds;
      End
   Else If (LLower = '.m4a') Or (LLower = '.mp3') Or (LLower = '.wav') Or (LLower = '.aac') Then
      Begin
      aKind := TNeoMediaType.mtAudio;
      Result := TNeoMediaType.mtAudio In aKinds;
      End;
   End;

Begin
LPath := IncludeTrailingPathDelimiter(aPath);
If Not TDirectory.Exists(LPath) Then Exit;

LStartIdx := -1;
LFiles := TList<String>.Create;
Try
   LExts := TArray<String>.Create(
      '*.png', '*.jpg', '*.jpeg', '*.webp',
      '*.mp4', '*.avi', '*.mov', '*.m4v',
      '*.m4a', '*.mp3', '*.wav', '*.aac');
   For LExt In LExts Do
      Begin
      If FindFirst(LPath + LExt, faAnyFile, LSR) = 0 Then
         Try
            Repeat
               If (LSR.Attr And faDirectory) = 0 Then
                  LFiles.Add(LPath + LSR.Name);
            Until FindNext(LSR) <> 0;
         Finally
            FindClose(LSR);
         End;
      End;
   LFiles.Sort(TComparer<String>.Construct(
      Function(Const Left, Right : String) : Integer
      Begin
      Result := CompareText(Left, Right);
      End));
   For I := 0 To LFiles.Count - 1 Do
      Begin
      LName := LFiles[I];
      If Not DetectKind(LName, LKind) Then Continue;
      LItemIdx := FItems.Count;
      Case LKind Of
         TNeoMediaType.mtImage:
            Begin
            FItems.Add(TNeoCarouselItem.CreateImage(LName, '', '', False));
            EnsureImage(LName);
            End;
         TNeoMediaType.mtVideo:
            Begin
            LThumb := TNeoMediaPaths.VideoThumbPath(LName);
            If Not TFile.Exists(LThumb) Then
               LThumb := '';
            FItems.Add(TNeoCarouselItem.CreateVideo(LName, LThumb, '', '', False));
            If LThumb <> '' Then
               EnsureImage(LThumb);
            End;
         TNeoMediaType.mtAudio:
            Begin
            FItems.Add(TNeoCarouselItem.CreateAudio(LName, '', '', False));
            EnsureAudioPlaceholder;
            End;
      End;
      If (LStartIdx < 0) And MatchesStartName(LName) Then
         LStartIdx := LItemIdx;
      End;
Finally
   LFiles.Free;
End;

If LStartIdx >= 0 Then
   FInitialIndex := LStartIdx
Else If FInitialIndex < 0 Then
   FInitialIndex := 0;

If FStarted Then
   FSelectedIndex := FInitialIndex;

If FUpdateCount = 0 Then ApplyItemsChanged;
End;

Function TNeoCarousel.LoadFolder(Const aPath : String) : TNeoCarouselFolderLoader<TNeoCarousel>;
Begin
Result := TNeoCarouselFolderLoader<TNeoCarousel>.Create(Self, Self, aPath);
End;

Function TNeoCarousel.LoadImagesFromFolder(Const aPath, aStartImageName : String) : TNeoCarousel;
Begin
LoadMediasFromFolderInternal(aPath, [TNeoMediaType.mtImage], aStartImageName);
Result := Self;
End;

Function TNeoCarousel.SelectionNone : TNeoCarousel;
Var
   I : Integer;
   LItem : TNeoCarouselItem;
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
NotifySelectionChange;
End;

Function TNeoCarousel.SelectionUnic : TNeoCarousel;
Begin
Result := Self;
FSelectionMode := TNeoSelectionMode.smSingle;
End;

Function TNeoCarousel.SelectionMulti : TNeoCarousel;
Begin
Result := Self;
FSelectionMode := TNeoSelectionMode.smMulti;
End;

Function TNeoCarousel.SelectAll : TNeoCarousel;
Var
   I : Integer;
   LItem : TNeoCarouselItem;
Begin
Result := Self;
If FSelectionMode <> TNeoSelectionMode.smMulti Then Exit;
For I := 0 To FItems.Count - 1 Do
   Begin
   LItem := FItems[I];
   LItem.Selected := True;
   FItems[I] := LItem;
   End;
NotifySelectionChange;
End;

Function TNeoCarousel.DeselectAll : TNeoCarousel;
Var
   I : Integer;
   LItem : TNeoCarouselItem;
Begin
Result := Self;
For I := 0 To FItems.Count - 1 Do
   Begin
   LItem := FItems[I];
   LItem.Selected := False;
   FItems[I] := LItem;
   End;
NotifySelectionChange;
End;

Function TNeoCarousel.Select(Const aIndex : Integer) : TNeoCarousel;
Var
   LItem : TNeoCarouselItem;
   I : Integer;
Begin
Result := Self;
If (aIndex < 0) Or (aIndex >= FItems.Count) Then Exit;
If FSelectionMode = TNeoSelectionMode.smNone Then Exit;
If FSelectionMode = TNeoSelectionMode.smSingle Then
   Begin
   For I := 0 To FItems.Count - 1 Do
      Begin
      LItem := FItems[I];
      LItem.Selected := (I = aIndex);
      FItems[I] := LItem;
      End;
   End
Else
   Begin
   LItem := FItems[aIndex];
   LItem.Selected := True;
   FItems[aIndex] := LItem;
   End;
NotifySelectionChange;
End;

Function TNeoCarousel.Deselect(Const aIndex : Integer) : TNeoCarousel;
Var
   LItem : TNeoCarouselItem;
Begin
Result := Self;
If (aIndex < 0) Or (aIndex >= FItems.Count) Then Exit;
LItem := FItems[aIndex];
LItem.Selected := False;
FItems[aIndex] := LItem;
NotifySelectionChange;
End;

Function TNeoCarousel.IsSelected(Const aIndex : Integer) : Boolean;
Begin
Result := (aIndex >= 0) And (aIndex < FItems.Count) And FItems[aIndex].Selected;
End;

Function TNeoCarousel.SelectedCount : Integer;
Var
   I : Integer;
Begin
Result := 0;
For I := 0 To FItems.Count - 1 Do
   If FItems[I].Selected Then Inc(Result);
End;

Function TNeoCarousel.SelectIndex(Const aIndex : Integer) : TNeoCarousel;
Begin
Result := Self;
FInitialIndex := aIndex;
If Not FStarted Then Exit;
SnapToIndex(aIndex, True);
End;

Function TNeoCarousel.Columns(Const aValue : Integer) : TNeoCarousel;
Begin
Result := Self;
FColumns := Max(0, aValue);
RebuildStrategy;
LayoutAndInvalidate;
End;

Function TNeoCarousel.Circular(Const aValue : Boolean) : TNeoCarousel;
Begin
Result := Self;
FCircular := aValue;
FScrollX := ClampOrRenormScroll(FScrollX);
LayoutAndInvalidate;
End;

{ TNeoCarouselTextBuilder }

Constructor TNeoCarouselTextBuilder.Create(aBuilder : TNeoCarouselBuilder; aStyle : TNeoCarouselTextStyle);
Begin
Inherited Create;
FBuilder := aBuilder;
FStyle   := aStyle;
End;

Function TNeoCarouselTextBuilder.FontFamily(Const aValue : String) : TNeoCarouselTextBuilder;
Begin
FStyle.PropFontFamily := aValue; Result := Self;
End;

Function TNeoCarouselTextBuilder.FontSize(Const aValue : Single) : TNeoCarouselTextBuilder;
Begin
FStyle.PropFontSize := aValue; Result := Self;
End;

Function TNeoCarouselTextBuilder.FontColor(Const aValue : TAlphaColor) : TNeoCarouselTextBuilder;
Begin
FStyle.PropFontColor := aValue; Result := Self;
End;

{ TNeoCarouselVariantPicker<T> }

Class Function TNeoCarouselVariantPicker<T>.Create(Const aApply : TProc<TNeoCarouselVariant>; Const aBack : T) : TNeoCarouselVariantPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoCarouselVariantPicker<T>.Pick(Const aValue : TNeoCarouselVariant) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoCarouselVariantPicker<T>.MultiBrowse  : T; Begin Result := Pick(TNeoCarouselVariant.MultiBrowse);  End;
Function TNeoCarouselVariantPicker<T>.CenterBrowse : T; Begin Result := Pick(TNeoCarouselVariant.CenterBrowse); End;
Function TNeoCarouselVariantPicker<T>.List         : T; Begin Result := Pick(TNeoCarouselVariant.List);         End;
Function TNeoCarouselVariantPicker<T>.Uncontained  : T; Begin Result := Pick(TNeoCarouselVariant.List);         End;
Function TNeoCarouselVariantPicker<T>.FullScreen   : T; Begin Result := Pick(TNeoCarouselVariant.FullScreen);   End;

{ TNeoCarouselFlingPicker<T> }

Class Function TNeoCarouselFlingPicker<T>.Create(Const aApply : TProc<TNeoCarouselFlingMode>; Const aBack : T) : TNeoCarouselFlingPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoCarouselFlingPicker<T>.Pick(Const aValue : TNeoCarouselFlingMode) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoCarouselFlingPicker<T>.SingleAdvance    : T; Begin Result := Pick(TNeoCarouselFlingMode.SingleAdvance);    End;
Function TNeoCarouselFlingPicker<T>.MultiBrowseFling : T; Begin Result := Pick(TNeoCarouselFlingMode.MultiBrowseFling); End;

{ TNeoCarouselFolderLoader<T> }

Constructor TNeoCarouselFolderLoader<T>.Create(aCarousel : TNeoCarousel; Const aBack : T; Const aPath : String);
Begin
Inherited Create;
FCarousel := aCarousel;
FBack     := aBack;
FPath     := aPath;
FKinds    := [];
End;

Function TNeoCarouselFolderLoader<T>.Images : TNeoCarouselFolderLoader<T>;
Begin
Include(FKinds, TNeoMediaType.mtImage);
Result := Self;
End;

Function TNeoCarouselFolderLoader<T>.Videos : TNeoCarouselFolderLoader<T>;
Begin
Include(FKinds, TNeoMediaType.mtVideo);
Result := Self;
End;

Function TNeoCarouselFolderLoader<T>.Audios : TNeoCarouselFolderLoader<T>;
Begin
Include(FKinds, TNeoMediaType.mtAudio);
Result := Self;
End;

Function TNeoCarouselFolderLoader<T>.All : TNeoCarouselFolderLoader<T>;
Begin
FKinds := [TNeoMediaType.mtImage, TNeoMediaType.mtVideo, TNeoMediaType.mtAudio];
Result := Self;
End;

Function TNeoCarouselFolderLoader<T>.StartWith(Const aImageName : String) : TNeoCarouselFolderLoader<T>;
Begin
FStartName := aImageName;
Result     := Self;
End;

Function TNeoCarouselFolderLoader<T>.Done : T;
Begin
If FKinds = [] Then
   FKinds := [TNeoMediaType.mtImage, TNeoMediaType.mtVideo, TNeoMediaType.mtAudio];
FCarousel.LoadMediasFromFolderInternal(FPath, FKinds, FStartName);
Result := FBack;
Free;
End;

Function TNeoCarouselTextBuilder.FontWeight : TNeoFontWeightValuePicker<TNeoCarouselTextBuilder>;
Begin
Result := TNeoFontWeightValuePicker<TNeoCarouselTextBuilder>.Create(
   Procedure(aValue : TSkFontWeight)
   Begin
   FStyle.PropFontWeight := aValue;
   End, Self);
End;

Function TNeoCarouselTextBuilder.Thin      : TNeoCarouselTextBuilder; Begin Result := FontWeight.Thin;      End;
Function TNeoCarouselTextBuilder.Light     : TNeoCarouselTextBuilder; Begin Result := FontWeight.Light;     End;
Function TNeoCarouselTextBuilder.Normal    : TNeoCarouselTextBuilder; Begin Result := FontWeight.Normal;    End;
Function TNeoCarouselTextBuilder.Medium    : TNeoCarouselTextBuilder; Begin Result := FontWeight.Medium;    End;
Function TNeoCarouselTextBuilder.SemiBold  : TNeoCarouselTextBuilder; Begin Result := FontWeight.SemiBold;  End;
Function TNeoCarouselTextBuilder.Bold      : TNeoCarouselTextBuilder; Begin Result := FontWeight.Bold;      End;
Function TNeoCarouselTextBuilder.ExtraBold : TNeoCarouselTextBuilder; Begin Result := FontWeight.ExtraBold; End;
Function TNeoCarouselTextBuilder.Black     : TNeoCarouselTextBuilder; Begin Result := FontWeight.Black;     End;

Function TNeoCarouselTextBuilder.HorzAlign : TNeoTextAlignValuePicker<TNeoCarouselTextBuilder>;
Begin
Result := TNeoTextAlignValuePicker<TNeoCarouselTextBuilder>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   FStyle.PropHorzAlign := aValue;
   End, Self);
End;

Function TNeoCarouselTextBuilder.VertAlign : TNeoTextAlignValuePicker<TNeoCarouselTextBuilder>;
Begin
Result := TNeoTextAlignValuePicker<TNeoCarouselTextBuilder>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   FStyle.PropVertAlign := aValue;
   End, Self);
End;

Function TNeoCarouselTextBuilder.HorzAlignLeading  : TNeoCarouselTextBuilder; Begin Result := HorzAlign.Leading;  End;
Function TNeoCarouselTextBuilder.HorzAlignCenter   : TNeoCarouselTextBuilder; Begin Result := HorzAlign.Center;   End;
Function TNeoCarouselTextBuilder.HorzAlignTrailing : TNeoCarouselTextBuilder; Begin Result := HorzAlign.Trailing; End;
Function TNeoCarouselTextBuilder.VertAlignLeading  : TNeoCarouselTextBuilder; Begin Result := VertAlign.Leading;  End;
Function TNeoCarouselTextBuilder.VertAlignCenter   : TNeoCarouselTextBuilder; Begin Result := VertAlign.Center;   End;
Function TNeoCarouselTextBuilder.VertAlignTrailing : TNeoCarouselTextBuilder; Begin Result := VertAlign.Trailing; End;

Function TNeoCarouselTextBuilder.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoCarouselTextBuilder;
Begin
FStyle.PropMargins := RectF(aLeft, aTop, aRight, aBottom); Result := Self;
End;

Function TNeoCarouselTextBuilder.Visible(Const aValue : Boolean) : TNeoCarouselTextBuilder;
Begin
FStyle.PropVisible := aValue; Result := Self;
End;

Function TNeoCarouselTextBuilder.Done : TNeoCarouselBuilder;
Begin
Result := FBuilder;
Free;
End;

{ TNeoCarouselBuilder }

Constructor TNeoCarouselBuilder.Create(aOwner : TNeoCarousel);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoCarouselBuilder.Variant : TNeoCarouselVariantPicker<TNeoCarouselBuilder>;
Begin
Result := TNeoCarouselVariantPicker<TNeoCarouselBuilder>.Create(
   Procedure(aValue : TNeoCarouselVariant)
   Begin
   FOwner.FVariant := aValue;
   FOwner.RebuildStrategy;
   End, Self);
End;

Function TNeoCarouselBuilder.MultiBrowse : TNeoCarouselBuilder;
Begin
Result := Variant.MultiBrowse;
End;

Function TNeoCarouselBuilder.M3 : TNeoCarouselBuilder;
Begin
Result := MultiBrowse;
End;

Function TNeoCarouselBuilder.CenterBrowse : TNeoCarouselBuilder;
Begin
Result := Variant.CenterBrowse;
End;

Function TNeoCarouselBuilder.List : TNeoCarouselBuilder;
Begin
Result := Variant.List;
End;

Function TNeoCarouselBuilder.Uncontained : TNeoCarouselBuilder;
Begin
Result := List; { alias }
End;

Function TNeoCarouselBuilder.FullScreen : TNeoCarouselBuilder;
Begin
Result := Variant.FullScreen;
End;

Function TNeoCarouselBuilder.Full : TNeoCarouselBuilder;
Begin
Result := FullScreen;
End;

Function TNeoCarouselBuilder.PreferredItemWidth(Const aValue : Single) : TNeoCarouselBuilder;
Begin
FOwner.FPreferredWidth := aValue; FOwner.RebuildStrategy; Result := Self;
End;

Function TNeoCarouselBuilder.ItemWidth(Const aValue : Single) : TNeoCarouselBuilder;
Begin
Result := PreferredItemWidth(aValue);
End;

Function TNeoCarouselBuilder.Columns(Const aValue : Integer) : TNeoCarouselBuilder;
Begin
FOwner.FColumns := Max(0, aValue);
FOwner.RebuildStrategy;
Result := Self;
End;

Function TNeoCarouselBuilder.Circular(Const aValue : Boolean) : TNeoCarouselBuilder;
Begin
FOwner.FCircular := aValue;
FOwner.RebuildStrategy;
Result := Self;
End;

Function TNeoCarouselBuilder.Gap(Const aValue : Single) : TNeoCarouselBuilder;
Begin
FOwner.FGap := aValue; Result := Self;
End;

Function TNeoCarouselBuilder.MinSmallItemWidth(Const aValue : Single) : TNeoCarouselBuilder;
Begin
FOwner.FMinSmallWidth := aValue; Result := Self;
End;

Function TNeoCarouselBuilder.MaxSmallItemWidth(Const aValue : Single) : TNeoCarouselBuilder;
Begin
FOwner.FMaxSmallWidth := aValue; Result := Self;
End;

Function TNeoCarouselBuilder.ContentPadding(Const aLeft, aRight : Single) : TNeoCarouselBuilder;
Begin
FOwner.FContentPadL := aLeft; FOwner.FContentPadR := aRight; Result := Self;
End;

Function TNeoCarouselBuilder.Radius(Const aValue : Single) : TNeoCarouselBuilder;
Begin
FOwner.FCornerRadius := aValue; Result := Self;
End;

Function TNeoCarouselBuilder.ScaleMode : TNeoImageScaleModePicker<TNeoCarouselBuilder>;
Begin
Result := TNeoImageScaleModePicker<TNeoCarouselBuilder>.Create(
   Procedure(aValue : TNeoImageScaleMode)
   Begin
   FOwner.FScaleMode := aValue;
   End, Self);
End;

Function TNeoCarouselBuilder.ScaleFill : TNeoCarouselBuilder;
Begin
Result := ScaleMode.Fill;
End;

Function TNeoCarouselBuilder.ScaleFit : TNeoCarouselBuilder;
Begin
Result := ScaleMode.Fit;
End;

Function TNeoCarouselBuilder.Fling : TNeoCarouselFlingPicker<TNeoCarouselBuilder>;
Begin
Result := TNeoCarouselFlingPicker<TNeoCarouselBuilder>.Create(
   Procedure(aValue : TNeoCarouselFlingMode)
   Begin
   FOwner.FFlingMode := aValue;
   End, Self);
End;

Function TNeoCarouselBuilder.SelectionNone : TNeoCarouselBuilder;
Begin
FOwner.SelectionNone; Result := Self;
End;

Function TNeoCarouselBuilder.SelectionUnic : TNeoCarouselBuilder;
Begin
FOwner.SelectionUnic; Result := Self;
End;

Function TNeoCarouselBuilder.SelectionMulti : TNeoCarouselBuilder;
Begin
FOwner.SelectionMulti; Result := Self;
End;

Function TNeoCarouselBuilder.Title : TNeoCarouselTextBuilder;
Begin
Result := TNeoCarouselTextBuilder.Create(Self, FOwner.FTitleStyle);
End;

Function TNeoCarouselBuilder.Subtitle : TNeoCarouselTextBuilder;
Begin
Result := TNeoCarouselTextBuilder.Create(Self, FOwner.FSubtitleStyle);
End;

Function TNeoCarouselBuilder.OnChange(Const aProc : TProc<Integer>) : TNeoCarouselBuilder;
Begin
FOwner.OnChange := aProc; Result := Self;
End;

Function TNeoCarouselBuilder.OnIndexChange(Const aProc : TProc<Integer>) : TNeoCarouselBuilder;
Begin
Result := OnChange(aProc);
End;

Function TNeoCarouselBuilder.OnItemClick(Const aProc : TProc<Integer>) : TNeoCarouselBuilder;
Begin
FOwner.FOnItemClick := aProc;
Result := Self;
End;

Function TNeoCarouselBuilder.OnSelectionChange(Const aProc : TProc) : TNeoCarouselBuilder;
Begin
FOwner.OnSelectionChange := aProc; Result := Self;
End;

Function TNeoCarouselBuilder.SelectedIndex(Const aValue : Integer) : TNeoCarouselBuilder;
Begin
FOwner.SelectIndex(aValue); Result := Self;
End;

Function TNeoCarouselBuilder.BeginUpdate : TNeoCarouselBuilder;
Begin
FOwner.BeginUpdate; Result := Self;
End;

Function TNeoCarouselBuilder.EndUpdate : TNeoCarouselBuilder;
Begin
FOwner.EndUpdate; Result := Self;
End;

Function TNeoCarouselBuilder.Clear : TNeoCarouselBuilder;
Begin
FOwner.Clear; Result := Self;
End;

Function TNeoCarouselBuilder.AddImage(Const aImage, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselBuilder;
Begin
FOwner.AddImage(aImage, aTitle, aSubtitle, aSelected); Result := Self;
End;

Function TNeoCarouselBuilder.AddVideo(Const aVideo, aThumb, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselBuilder;
Begin
FOwner.AddVideo(aVideo, aThumb, aTitle, aSubtitle, aSelected); Result := Self;
End;

Function TNeoCarouselBuilder.AddAudio(Const aAudio, aTitle, aSubtitle : String; Const aSelected : Boolean) : TNeoCarouselBuilder;
Begin
FOwner.AddAudio(aAudio, aTitle, aSubtitle, aSelected); Result := Self;
End;

Function TNeoCarouselBuilder.LoadFolder(Const aPath : String) : TNeoCarouselFolderLoader<TNeoCarouselBuilder>;
Begin
Result := TNeoCarouselFolderLoader<TNeoCarouselBuilder>.Create(FOwner, Self, aPath);
End;

Function TNeoCarouselBuilder.LoadImagesFromFolder(Const aPath, aStartImageName : String) : TNeoCarouselBuilder;
Begin
FOwner.LoadImagesFromFolder(aPath, aStartImageName); Result := Self;
End;

Function TNeoCarouselBuilder.Start : TNeoCarouselBuilder;
Begin
FOwner.Start; Result := Self;
End;

Function TNeoCarouselBuilder.Stop : TNeoCarouselBuilder;
Begin
FOwner.Stop; Result := Self;
End;

Function TNeoCarouselBuilder.Done : TNeoCarousel;
Begin
FOwner.RebuildStrategy;
FOwner.InvalidateControl;
Result := FOwner;
Free;
End;

End.
