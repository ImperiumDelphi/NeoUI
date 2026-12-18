Unit NeoUI.DataCard;

Interface

Uses
   System.Types, System.UITypes, System.Classes, System.Variants, System.SysUtils,
   System.Math, System.Generics.Collections, System.Skia, FMX.Skia, FMX.Types, FMX.Graphics,
   NeoUI.Core,
   NeoUI.Ani,
   NeoUI.VSync,
   NeoUI.Buttons,
   NeoUI.CoreShape,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.CoreImage,
   NeoUI.CoreControl,
   NeoUI.Interfaces,
   NeoUI.WidgetBase,
   NeoUI.TouchManager,
   NeoUI.Image,
   NeoUI.Theme,
   NeoUI.Rating;

{$M+}

Type
   TNeoDataCard              = Class;
   TNeoDataCardField         = Class;
   TNeoDataCardFieldTheme    = Class;
   TNeoDataCardFieldGroup    = Class;
   TNeoDataCardFieldIcon     = Class;
   TNeoDataCardFieldButton   = Class;
   TNeoDataCardFieldButtonRoleBuilder = Class;
   TNeoDataCardFieldThemeRolePicker   = Class;
   TNeoDataCardFieldText     = Class;
   TNeoDataCardFieldWeight   = Class;

   TNeoDataCardField = Class(TNeoCoreControl)
   Private
      [Weak]
      FCard            : TNeoDataCard;
      [Weak]
      FOwnerGroup      : TNeoDataCardFieldGroup;
      FOnSetValue      : TProc<TNeoDataCard, TNeoDataCardField>;
      FOnClick         : TProc<TNeoDataItemRecord>;
      FClickOpenFrame  : String;
      FClickOpenClass  : TNeoFrameClass;
      FClickCloseFrame : String;
      FClickCloseClass : TNeoFrameClass;
      FHasConst        : Boolean;
      FTextRole        : TNeoRole;
      FIconRole        : TNeoRole;
      FBackgroundRole  : TNeoRole;
      FShapeBuilder    : ISkPathBuilder;
      FRoundRect       : ISkRoundRect;
      FClipPath        : ISkPath;
      FDrawPath        : ISkPath;
      FClipKey         : String;
      FDrawKey         : String;
      FChromeColor     : TAlphaColor;
      FBorderColor     : TAlphaColor;
      FBorderWidth     : Single;
      FChromePaint     : ISkPaint;
      FBorderPaint     : ISkPaint;
      Function HasClickAction : Boolean;
      Procedure NotifyCardLayoutChanged;
   Protected
      FFieldValue : String;
      Procedure CleanCaches; Virtual;
      Procedure ApplyConstValue(Const aValue : String); Virtual;
      Function  ConstRenderValue : String; Virtual;
      Function  HasFieldCornerRadius : Boolean;
      Function  HasUniformFieldCornerRadius : Boolean;
      Procedure SetFieldRadius(Const aTL, aTR, aBR, aBL : Single);
      Function  HasChrome : Boolean;
      Procedure NotifyChrome;
      Procedure PaintChrome(Const aCanvas : ISkCanvas; Const aRect : TRectF);
      Procedure SetFieldBgColor(Const aValue : TAlphaColor);
      Procedure SetFieldBorderWidth(Const aValue : Single);
      Procedure SetFieldBorderColor(Const aValue : TAlphaColor);
      Procedure ApplyFieldClip(Const aCanvas : ISkCanvas);
      Procedure DrawFieldRoundRect(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aPaint : ISkPaint; Const aDefaultRadius : Single);
      Procedure SetFieldAlign(Const aValue : TNeoAlign);
   Public
      Constructor Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup = Nil); Reintroduce; Virtual;
      Destructor Destroy; Override;
      Function IsDataField : Boolean; Virtual;
      Function GetHeightForWidth(Const aWidth : Single) : Single; Virtual;
      Function ClickAt(Const aX, aY : Single) : Boolean; Virtual;
      Procedure Click; Virtual;
      Function GetValue: String; Virtual; Abstract;
      Procedure SetValue(Const aValue: String); Virtual;

      Procedure RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean); Virtual;

      Function OnSetValue(aProc : TProc<TNeoDataCard, TNeoDataCardField>) : TNeoDataCardField;
      Function OnClick   (aProc : TProc<TNeoDataItemRecord>) : TNeoDataCardField;
      Function ClickOpen (Const aName : String)           : TNeoDataCardField; Overload;
      Function ClickOpen (aFrame      : INeoFrame)         : TNeoDataCardField; Overload;
      Function ClickOpen (aClass      : TNeoFrameClass)    : TNeoDataCardField; Overload;
      Function ClickClose(Const aName : String)           : TNeoDataCardField; Overload;
      Function ClickClose(aFrame      : INeoFrame)         : TNeoDataCardField; Overload;
      Function ClickClose(aClass      : TNeoFrameClass)    : TNeoDataCardField; Overload;

      { Fluent API Base }
      Function Done      : TNeoDataCard;
      Function DoneGroup : TNeoDataCardFieldGroup;
      Function Constant                                                 : TNeoDataCardField; Overload;
      Function Constant  (Const aValue : String)                        : TNeoDataCardField; Overload;
      Function Name   (Const aValue : String)                       : TNeoDataCardField; Reintroduce;
      Function Align                                                : TNeoAlignPicker<TNeoDataCardField>; Reintroduce;
      Function Width  (Const aValue : Single)                       : TNeoDataCardField; Reintroduce;
      Function Height (Const aValue : Single)                       : TNeoDataCardField; Reintroduce;
      Function Pos    (Const aX, aY : Single)                       : TNeoDataCardField; Reintroduce;
      Function Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardField; Reintroduce;
      Function Visible(Const aValue : Boolean)                      : TNeoDataCardField; Reintroduce;
      Function Theme : TNeoDataCardFieldTheme; Overload;
      Function Theme(Const aName : String) : TNeoDataCardField; Overload;
      Function Radius(Const aValue : Single)                  : TNeoDataCardField; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single)     : TNeoDataCardField; Overload;

      Property PropCard       : TNeoDataCard           Read FCard;
   End;

   { TNeoDataCardFieldBackground<T> / TNeoDataCardFieldBorder<T> - Zero-allocation builders }

   TNeoDataCardFieldBackground<T : TNeoDataCardField> = Record
   Private
      FOwner : T;
   Public
      Class Function Create(aOwner : T) : TNeoDataCardFieldBackground<T>; Static;
      Function Color (Const aValue : TAlphaColor)        : TNeoDataCardFieldBackground<T>;
      Function Radius(Const aValue : Single)             : TNeoDataCardFieldBackground<T>; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoDataCardFieldBackground<T>; Overload;
      Function None                                      : TNeoDataCardFieldBackground<T>;
      Function Done                                      : T;
   End;

   TNeoDataCardFieldBorder<T : TNeoDataCardField> = Record
   Private
      FOwner : T;
   Public
      Class Function Create(aOwner : T) : TNeoDataCardFieldBorder<T>; Static;
      Function Width(Const aValue : Single)      : TNeoDataCardFieldBorder<T>;
      Function Color(Const aValue : TAlphaColor) : TNeoDataCardFieldBorder<T>;
      Function None                              : TNeoDataCardFieldBorder<T>;
      Function Done                              : T;
   End;

   { TNeoDataCardFieldText - Vers�o Otimizada }

   TNeoDataCardFieldText = Class(TNeoDataCardField)
   Private
      FMask            : String;
      FFontFamily      : String;
      FFontSize        : Single;
      FFontColor       : TAlphaColor;
      FThemeColorLocked: Boolean;
      FFontWeight      : TSkFontWeight;
      FFontSlant       : TSkFontSlant;
      FHorzAlign       : TTextAlign;
      FVertAlign       : TTextAlign;
      FAutoHeight      : Boolean;
      FAutoWidth       : Boolean;
      FWordWrap        : Boolean;
      FMeasureKey      : String;
      FMeasureHeight   : Single;
      FLineBoxKey      : String;
      FLineBoxHeight   : Single;
      FFittedKey       : String;
      FFittedText      : String;
      FFittedWidth     : Single;

      { Objetos reutilizados - criados uma �nica vez }
      FTextPaint  : ISkPaint;
      FTextFont   : ISkFont;
      FFontDirty  : Boolean;  { Sinaliza que TypeFace deve ser recriado }

      Procedure EnsureFontAndPaint; Virtual;

      Procedure SetPropMask       (Const aValue : String);
      Procedure SetPropFontFamily (Const aValue : String);
      Procedure SetPropFontSize   (Const aValue : Single);
      Procedure SetPropFontColor  (Const aValue : TAlphaColor);
      Procedure SetPropFontWeight (Const aValue : TSkFontWeight);
      Procedure SetPropFontSlant  (Const aValue : TSkFontSlant);
      Procedure SetPropHorzAlign  (Const aValue : TTextAlign);
      Procedure SetPropVertAlign  (Const aValue : TTextAlign);
      Procedure SetPropWordWrap   (Const aValue : Boolean);
      Procedure SetPropAutoHeight (Const aValue : Boolean);
      Procedure SetPropAutoWidth  (Const aValue : Boolean);
      Procedure UpdateAutoHeight(Const aWidth : Single = 0);
      Procedure UpdateAutoWidth;
      Function  MeasureTextWidth : Single; Virtual;
      Function  BuildMeasureKey    (Const aWidth : Single; Const aText : String) : String;
      Procedure InvalidateMeasureCache;
      Function  MeasureTextHeight (Const aWidth : Single; Const aText : String = '') : Single;
      Function  MeasureLineBox : Single;
      Function  GetEffectiveFontFamily : String;
      Function  FitLine(Const aText : String) : String;

   Protected
      Procedure CleanCaches; Override;
      Function  UsesContentWidth : Boolean; Override;

   Public
      Constructor Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup = Nil); Override;
      Destructor  Destroy; Override;
      Procedure RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean); Override;
      Function GetValue: String; Override;
      Procedure SetValue(Const aValue: String); Override;
      Function GetHeightForWidth(Const aWidth : Single) : Single; Reintroduce;

      { Fluent API }
      Function Background                                              : TNeoDataCardFieldBackground<TNeoDataCardFieldText>;
      Function Border                                                  : TNeoDataCardFieldBorder<TNeoDataCardFieldText>;
      Function Bg            (Const aValue : TAlphaColor)              : TNeoDataCardFieldText;
      Function Radius  (Const aValue : Single)                   : TNeoDataCardFieldText; Overload;
      Function Radius (Const aTL, aTR, aBR, aBL : Single)       : TNeoDataCardFieldText; Overload;
      Function Done       : TNeoDataCard;
      Function Constant                                                 : TNeoDataCardFieldText; Overload;
      Function Constant      (Const aValue : String)                    : TNeoDataCardFieldText; Overload;
      Function Caption    (Const aValue : String)                       : TNeoDataCardFieldText;
      Function AutoHeight (Const aValue : Boolean = True)               : TNeoDataCardFieldText;
      Function AutoWidth  (Const aValue : Boolean = True)               : TNeoDataCardFieldText;
      Function WordWrap   (Const aValue : Boolean = True)               : TNeoDataCardFieldText;
      Function Mask       (Const aValue : String)                       : TNeoDataCardFieldText;
      Function FontFamily (Const aValue : String)                       : TNeoDataCardFieldText;
      Function FontSize   (Const aValue : Single)                       : TNeoDataCardFieldText;
      Function FontColor  (Const aValue : TAlphaColor)                  : TNeoDataCardFieldText;
      Function Weight                                                   : TNeoDataCardFieldWeight;
      Function Italic                                                   : TNeoDataCardFieldText;
      Function Upright                                                  : TNeoDataCardFieldText;
      Function HorzAlign                                                : TNeoTextAlignValuePicker<TNeoDataCardFieldText>;
      Function VertAlign                                                : TNeoTextAlignValuePicker<TNeoDataCardFieldText>;
      Function HorzAlignLeading                                         : TNeoDataCardFieldText;
      Function HorzAlignCenter                                          : TNeoDataCardFieldText;
      Function HorzAlignTrailing                                        : TNeoDataCardFieldText;
      Function VertAlignLeading                                         : TNeoDataCardFieldText;
      Function VertAlignCenter                                          : TNeoDataCardFieldText;
      Function VertAlignTrailing                                        : TNeoDataCardFieldText;
      Function Name       (Const aValue : String)                       : TNeoDataCardFieldText;
      Function Align                                                 : TNeoAlignPicker<TNeoDataCardFieldText>;
      Function Width      (Const aValue : Single)                       : TNeoDataCardFieldText;
      Function Height     (Const aValue : Single)                       : TNeoDataCardFieldText;
      Function Margins    (Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldText;
      Function Padding    (Const aValue : Single)                       : TNeoDataCardFieldText; Reintroduce; Overload;
      Function Padding    (Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldText; Reintroduce; Overload;
      Function Pos        (Const aX, aY : Single)                       : TNeoDataCardFieldText;
      Property PropMask       : String          Read FMask        Write SetPropMask;
      Property PropFontFamily : String          Read FFontFamily  Write SetPropFontFamily;
      Property PropFontSize   : Single          Read FFontSize    Write SetPropFontSize;
      Property PropFontColor  : TAlphaColor     Read FFontColor   Write SetPropFontColor;
      Property PropFontWeight : TSkFontWeight   Read FFontWeight  Write SetPropFontWeight;
      Property PropFontSlant  : TSkFontSlant    Read FFontSlant   Write SetPropFontSlant;
      Property PropHorzAlign  : TTextAlign      Read FHorzAlign   Write SetPropHorzAlign;
      Property PropVertAlign  : TTextAlign      Read FVertAlign   Write SetPropVertAlign;
      Property PropAutoHeight : Boolean         Read FAutoHeight  Write SetPropAutoHeight;
      Property PropAutoWidth  : Boolean         Read FAutoWidth   Write SetPropAutoWidth;
      Property PropWordWrap   : Boolean         Read FWordWrap    Write SetPropWordWrap Default False;
   End;

   TNeoDataCardFieldWeight = Class
   Private
      FField : TNeoDataCardFieldText;
      Function Pick(Const aWeight : TSkFontWeight) : TNeoDataCardFieldText;
   Public
      Constructor Create(aField : TNeoDataCardFieldText);
      Function Thin      : TNeoDataCardFieldText;
      Function Light     : TNeoDataCardFieldText;
      Function Normal    : TNeoDataCardFieldText;
      Function Medium    : TNeoDataCardFieldText;
      Function SemiBold  : TNeoDataCardFieldText;
      Function Bold      : TNeoDataCardFieldText;
      Function ExtraBold : TNeoDataCardFieldText;
      Function Black     : TNeoDataCardFieldText;
   End;

   TNeoDataCardFieldPrice = Class(TNeoDataCardFieldText)
   Private
      FCurrency       : String;
      FFontMoeda      : ISkFont;
      FFontInteiro    : ISkFont;
      FFontFracao     : ISkFont;
      FMetricsMoeda   : TSkFontMetrics;
      FMetricsInteiro : TSkFontMetrics;
      FMetricsFracao  : TSkFontMetrics;
      FMoedaWidth     : Single;
      Procedure SetPropCurrency(Const aValue : String);
   Protected
      Procedure CleanCaches; Override;
      Procedure EnsureFontAndPaint; Override;
      Function  MeasureTextWidth : Single; Override;
   Public
      Constructor Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup = Nil); Override;
      Destructor  Destroy; Override;
      Function Currency(Const aValue : String) : TNeoDataCardFieldPrice;
      Procedure RenderField(Const aCanvas : ISkCanvas; Const aDataValue : String; Const aItemIndex : Integer; Const aIsSelected : Boolean; Const aIsPressed : Boolean); Override;
      Function GetValue: String; Override;

      { Reintroduzidos }
      Function Background    : TNeoDataCardFieldBackground<TNeoDataCardFieldPrice>;
      Function Border        : TNeoDataCardFieldBorder<TNeoDataCardFieldPrice>;
      Function Bg            (Const aValue : TAlphaColor)              : TNeoDataCardFieldPrice;
      Function Radius  (Const aValue : Single)                   : TNeoDataCardFieldPrice; Overload;
      Function Radius (Const aTL, aTR, aBR, aBL : Single)       : TNeoDataCardFieldPrice; Overload;
      Function Done   : TNeoDataCard;
      Function Constant   : TNeoDataCardFieldPrice; Overload;
      Function Constant   (Const aValue : String) : TNeoDataCardFieldPrice; Overload;
      Function Caption    (Const aValue : String) : TNeoDataCardFieldPrice;
      Function AutoWidth  (Const aValue : Boolean = True) : TNeoDataCardFieldPrice;
      Function Name    (Const aValue : String)                       : TNeoDataCardFieldPrice;
      Function Margins (Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldPrice;
      Function Align                                                 : TNeoAlignPicker<TNeoDataCardFieldPrice>;
      Property PropCurrency : String Read FCurrency Write SetPropCurrency;
   End;

   TNeoDataCardFieldIcon = Class(TNeoDataCardField)
   Private
      FIconDef      : TNeoIconDefinitions;
      FAssetPath    : ISkPath;
      FAssetKey     : String;   { nome + WxH � invalida o cache quando muda }
   Protected
      Procedure ApplyConstValue(Const aValue : String); Override;
      Function  ConstRenderValue : String; Override;
   Public
      Constructor Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup = Nil); Override;
      Destructor Destroy; Override;
      Procedure RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean); Override;
      Function GetValue: String; Override;

      { Fluent API Especifica }
      Function Background : TNeoDataCardFieldBackground<TNeoDataCardFieldIcon>;
      Function Border     : TNeoDataCardFieldBorder<TNeoDataCardFieldIcon>;
      Function Icon      : TNeoIconDefBuilder<TNeoDataCardFieldIcon>;
      Function Done      : TNeoDataCard;
      Function Constant     : TNeoDataCardFieldIcon; Overload;
      Function Constant     (Const aValue : String) : TNeoDataCardFieldIcon; Overload;
      Function Name      (Const aValue : String)                       : TNeoDataCardFieldIcon;
      Function Margins   (Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldIcon; Overload;
      Function Margins   (Const aValue : Single)                       : TNeoDataCardFieldIcon; Overload;
      Function Align                                                    : TNeoAlignPicker<TNeoDataCardFieldIcon>;
      Function Width     (Const aValue : Single)                       : TNeoDataCardFieldIcon;
      Function Height    (Const aValue : Single)                       : TNeoDataCardFieldIcon;
      Function ClickOpen (Const aName : String)                        : TNeoDataCardFieldIcon; Overload;
      Function ClickOpen (aFrame      : INeoFrame)                     : TNeoDataCardFieldIcon; Overload;
      Function ClickOpen (aClass      : TNeoFrameClass)                : TNeoDataCardFieldIcon; Overload;
      Function ClickClose(Const aName : String)                        : TNeoDataCardFieldIcon; Overload;
      Function ClickClose(aFrame      : INeoFrame)                     : TNeoDataCardFieldIcon; Overload;
      Function ClickClose(aClass      : TNeoFrameClass)                : TNeoDataCardFieldIcon; Overload;
   End;

   TNeoDataCardFieldImage = Class(TNeoDataCardField)
   Private
      FImageCache : TDictionary<String, ISkImage>;
      FScaleMode  : TNeoImageScaleMode;
      Function  DisplayMaxDim : Integer;
      Procedure ClipImage(Const aCanvas : ISkCanvas);
      Function  MakeDisplayCacheKey(Const aSourceKey : String) : String;
      Function  MakeDisplayImage(Const aSource : ISkImage) : ISkImage;
      Procedure CacheDisplayImage(Const aKey : String; Const aSource : ISkImage);
   Protected
      Procedure CleanCaches; Override;
   Public
      Constructor Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup = Nil); Override;
      Destructor Destroy; Override;
      Procedure RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean); Override;
      Function GetValue: String; Override;

      { Fluent API Especifica }
      Function Done      : TNeoDataCard;
      Function Constant     : TNeoDataCardFieldImage; Overload;
      Function Constant     (Const aValue : String) : TNeoDataCardFieldImage; Overload;
      Function ScaleMode                                              : TNeoImageScaleModePicker<TNeoDataCardFieldImage>;
      Function ScaleStretch                                           : TNeoDataCardFieldImage;
      Function ScaleFit                                               : TNeoDataCardFieldImage;
      Function ScaleFill                                              : TNeoDataCardFieldImage;
      Function ScaleFillLeading                                       : TNeoDataCardFieldImage;
      Function ScaleFillTrailing                                      : TNeoDataCardFieldImage;
      Function Radius(Const aValue : Single)                    : TNeoDataCardFieldImage; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single)       : TNeoDataCardFieldImage; Overload;
      Function Margins  (Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldImage; Overload;
      Function Margins  (Const aValue : Single)                       : TNeoDataCardFieldImage; Overload;
      Function Name     (Const aValue : String)                       : TNeoDataCardFieldImage;
      Function Align                                                    : TNeoAlignPicker<TNeoDataCardFieldImage>;
      Procedure PrefetchPath(Const aPath : String);
   End;

   TNeoDataCardFieldValue = Class(TNeoDataCardField)
   Private
   Protected
   Public
      Constructor Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup = Nil); Override;
      Procedure RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean); Override;
      Function GetValue: String; Override;
      { Fluent API }
      Function Done      : TNeoDataCard;
      Function Constant : TNeoDataCardFieldValue; Overload;
      Function Constant (Const aValue : String) : TNeoDataCardFieldValue; Overload;
      Function Name (Const aValue : String) : TNeoDataCardFieldValue;
   End;

   TNeoDataCardFieldButton = Class(TNeoDataCardField)
   Private
      FIconDef         : TNeoIconDefinitions;
      FTextDef         : TNeoTextDefinitions;
      FIconPath        : ISkPath;
      FTextAlign       : TNeoButtonAlignText;
      FSpacing         : Single;
      FButtonRole      : TNeoRole;
      FBgColor         : TAlphaColor;
      FRippleAlpha     : Single;
      FRippleRad       : Single;
      FRippleX         : Single;
      FRippleY         : Single;
      FRippleItemIndex : Integer;
      FRippleAniID     : Integer;
      FBgPaint         : ISkPaint;
      FTextPaint       : ISkPaint;
      FTextFont        : ISkFont;
      FRipplePaint     : ISkPaint;
      FLastKey         : String;   { Último nome de ícone resolvido }
      FLastFontWeight  : TSkFontWeight;
      FHasFontTypeface : Boolean;
      Procedure IconChanged(Sender : TObject);
      Procedure TextChanged(Sender : TObject);
      Procedure DoRipple   (Const aX, aY : Single);
   Protected
      Procedure ApplyConstValue(Const aValue : String); Override;
   Public
      Constructor Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup = Nil); Override;
      Destructor  Destroy; Override;
      Procedure RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean); Override;
      Function GetValue: String; Override;
      Function ClickAt(Const aX, aY : Single) : Boolean; Override;

      { Fluent API }
      Function Icon     : TNeoIconDefBuilder<TNeoDataCardFieldButton>;
      Function Text     : TNeoTextDefBuilder<TNeoDataCardFieldButton>;
      Function IconName (Const aValue : String)                       : TNeoDataCardFieldButton;
      Function Caption  (Const aValue : String)                       : TNeoDataCardFieldButton;
      Function Spacing  (Const aValue : Single)                       : TNeoDataCardFieldButton;
      Function TextAlign                                              : TNeoBtnTextAlignPicker<TNeoDataCardFieldButton>;
      Function Role                                                   : TNeoDataCardFieldButtonRoleBuilder;
      Function ThemeRole                                              : TNeoRolePicker<TNeoDataCardFieldButton>;
      Function Bg       (Const aValue : TAlphaColor)                  : TNeoDataCardFieldButton;
      Function Radius(Const aValue : Single)                    : TNeoDataCardFieldButton; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single)     : TNeoDataCardFieldButton; Overload;
      Function Done     : TNeoDataCard;
      Function Constant    : TNeoDataCardFieldButton; Overload;
      Function Constant    (Const aValue : String) : TNeoDataCardFieldButton; Overload;
      Function Align                                                    : TNeoAlignPicker<TNeoDataCardFieldButton>;
      Function Name     (Const aValue : String)                       : TNeoDataCardFieldButton;
      Function Width    (Const aValue : Single)                       : TNeoDataCardFieldButton;
      Function Height   (Const aValue : Single)                       : TNeoDataCardFieldButton;
      Function Pos      (Const aX, aY : Single)                       : TNeoDataCardFieldButton;
      Function Margins  (Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldButton;
      Function ClickOpen (Const aName : String)                       : TNeoDataCardFieldButton; Overload;
      Function ClickOpen (aFrame      : INeoFrame)                    : TNeoDataCardFieldButton; Overload;
      Function ClickOpen (aClass      : TNeoFrameClass)               : TNeoDataCardFieldButton; Overload;
      Function ClickClose(Const aName : String)                       : TNeoDataCardFieldButton; Overload;
      Function ClickClose(aFrame      : INeoFrame)                    : TNeoDataCardFieldButton; Overload;
      Function ClickClose(aClass      : TNeoFrameClass)               : TNeoDataCardFieldButton; Overload;
      Property PropIcon       : TNeoIconDefinitions Read FIconDef;
      Property PropText       : TNeoTextDefinitions Read FTextDef;
      Property PropBgColor    : TAlphaColor         Read FBgColor   Write FBgColor;
   End;

   TNeoDataCardFieldRating = Class(TNeoDataCardField)
   Private
      FStars : TNeoRating;
   Public
      Constructor Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup = Nil); Override;
      Destructor Destroy; Override;
      Procedure RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean); Override;
      Function GetValue: String; Override;
      Function Rating : TNeoRatingStyleBuilder<TNeoDataCardFieldRating>;
   End;

   TNeoDataCardFieldGroup = Class(TNeoDataCardField)
   Protected
      Function AddField(Const aType : TNeoFieldType; Const aName : String) : TNeoDataCardField;
   Public
      Constructor Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup = Nil); Reintroduce; Override;
      Function IsDataField : Boolean; Override;
      Function GetValue : String; Override;
      Function GetHeightForWidth(Const aWidth : Single) : Single; Override;
      Function ClickAt(Const aX, aY : Single) : Boolean; Override;
      Procedure RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean); Override;

      Function Done : TNeoDataCard; Reintroduce;
      Function DoneGroup : TNeoDataCardFieldGroup; Reintroduce;
      Function Name   (Const aValue : String)                       : TNeoDataCardFieldGroup; Reintroduce;
      Function Align                                                : TNeoAlignPicker<TNeoDataCardFieldGroup>; Reintroduce;
      Function Width  (Const aValue : Single)                       : TNeoDataCardFieldGroup; Reintroduce;
      Function Height (Const aValue : Single)                       : TNeoDataCardFieldGroup; Reintroduce;
      Function Pos    (Const aX, aY : Single)                       : TNeoDataCardFieldGroup; Reintroduce;
      Function Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldGroup; Reintroduce;
      Function Visible(Const aValue : Boolean)                      : TNeoDataCardFieldGroup; Reintroduce;

      Function AddFieldGroup (Const aName : String) : TNeoDataCardFieldGroup;
      Function AddFieldText  (Const aName : String) : TNeoDataCardFieldText;
      Function AddFieldPrice (Const aName : String) : TNeoDataCardFieldPrice;
      Function AddFieldIcon  (Const aName : String) : TNeoDataCardFieldIcon;
      Function AddFieldImage (Const aName : String) : TNeoDataCardFieldImage;
      Function AddFieldValue (Const aName : String) : TNeoDataCardFieldValue;
      Function AddFieldButton(Const aName : String) : TNeoDataCardFieldButton;
      Function AddRatingField(Const aName : String) : TNeoDataCardFieldRating;
   End;

   INeoDSLDataCard = interface
      ['{C0E10043-5A10-4E21-9B01-000000000043}']
      Function Columns(Const aValue : Integer) : TNeoDataCard;
      Function Lines(Const aValue : Integer) : TNeoDataCard;
      Function CardType : TNeoDataCardTypePicker<TNeoDataCard>;
      Function Selected(Const aValue : Boolean) : TNeoDataCard;
      Function AutoHeight(Const aValue : Boolean) : TNeoDataCard;
      Function Height(Const aValue : Single) : TNeoDataCard;
      Function Margins(Const aValue : Single) : TNeoDataCard; Overload;
      Function Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCard; Overload;
      Function Placeholder(Const aValue : Boolean) : TNeoDataCard;
      Function SelectColor(Const aValue : TAlphaColor) : TNeoDataCard;
      Function CardLeft(Const aValue : TNeoCoreControl) : TNeoDataCard;
      Function CardRight(Const aValue : TNeoCoreControl) : TNeoDataCard;
      Function Selectable(Const aValue : Boolean = True) : TNeoDataCard;
      Function Bg(aColor : TAlphaColor) : TNeoDataCard;
   End;

   TNeoCardImageLoadedEvent = Procedure(Const aImagePath : String) Of Object;

   TNeoDataCard = Class(TNeoWidget, INeoDSLDataCard)
   Private
      FColumns          : Integer;
      FLines            : Integer;
      FSelected         : Boolean;
      FPlaceholder      : Boolean;
      FPlaceholderAni   : TNeoAnimation;
      FShimmerProg      : Single;
      FCardType         : TNeoDataCardType;
      FSelectColor      : TAlphaColor;
      FOnCalculate      : TProc<TNeoDataCard>;
      FPressedFieldName : String;
      FItemIndex        : Integer;
      FItemContext      : TNeoDataItemRecord;
      FCardLeft         : TNeoDataCard;
      FCardRight        : TNeoDataCard;
      FOnInvalidate     : TNotifyEvent;
      FOnImageLoaded    : TNeoCardImageLoadedEvent;
      FSelectable       : Boolean;
      FBgPaint          : ISkPaint;      { Reutilizado em PaintBackground � criado uma �nica vez }
      FShimmerPaint     : ISkPaint;      { Reutilizado no shimmer/placeholder }
      FItemLayoutIndex  : Integer;
      FCardShadowBuffer : ISkImage;
      FCardShadowKey    : UInt64;
      FHasDynamicHeight : ShortInt;
      FFieldNameMap     : TDictionary<String, TNeoDataCardField>;
      FItemLayoutWidth  : Single;
      FItemLayoutHeight : Single;
      FStampLayoutWidth : Single;
      FItemValuesKey    : String;
      FLayoutContentH   : Single;
      FDesignHeight     : Single;

      Function  ResolveSelectionFill(Const aBase : TAlphaColor) : TAlphaColor;
      Procedure SetSelected      (Const aValue : Boolean);
      Procedure SetPlaceholder   (Const aValue : Boolean);
      Procedure MarkLayoutDirty;
      Function  BuildValuesKey   (Const aValues : TArray<String>) : String;
      Function  NeedsItemLayout  (Const aValues : TArray<String>; Const aWidth, aHeight : Single; Const aItemIndex : Integer) : Boolean;
      Function  ResolveItemHeight  : Single;
      Procedure ForEachDataField (Const aContainer : TNeoCoreControl; Const aProc : TProc<TNeoDataCardField>);
      Procedure RenderContainerFields(Const aContainer : TNeoCoreControl; Const aCanvas : ISkCanvas; Var aFieldIdx : Integer; Const aValues : TArray<String>; Const aItemIndex : Integer; Const aIsSelected, aIsPressed : Boolean);
      Function  FieldExtentBottom(Const aField : TNeoDataCardField; Const aWidth : Single) : Single;
      Function  MeasureContentHeight(Const aWidth : Single) : Single;
      Procedure SyncAutoHeightFields(Const aContainer : TNeoCoreControl; Var aChanged : Boolean);
      Function  BuildCardShadowKey(Const aW, aH : Integer) : UInt64;
   Protected
      Function  RequiresBuffer : Boolean; Override;
      Procedure RebuildBuffer  (Const aCanvas : ISkCanvas); Override;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Function  PaintsOwnChildren : Boolean; Override;
      Procedure ForceAlign; Override;
      Procedure Resize; Override;
      Function AddField(Const aType : TNeoFieldType; Const aName : String) : TNeoDataCardField;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
      Procedure Invalidate(Const aSender : TObject); Override;
      Procedure NotifyImageLoaded(Const aImagePath : String);

      Procedure ClearFields;
      Procedure LoadValues(Const aValues: TArray<String>);
      Procedure PrefetchItemImages(Const aValues : TArray<String>);
      Procedure RenderCard(Const aCanvas : ISkCanvas; Const aItemIndex: Integer; Const aValues: TArray<String>; Const aIsSelected, aIsPressed: Boolean);
      Procedure PaintCardBackground(Const aCanvas : ISkCanvas; aIsSelected : Boolean); Virtual;

      { Fluent API Card }
      Function Columns     (Const aValue : Integer)         : TNeoDataCard;
      Function Lines       (Const aValue : Integer)         : TNeoDataCard;
      Function CardType                                      : TNeoDataCardTypePicker<TNeoDataCard>;
      Function Selected    (Const aValue : Boolean)         : TNeoDataCard;
      Function AutoHeight  (Const aValue : Boolean)         : TNeoDataCard; Reintroduce;
      Function Height      (Const aValue : Single)          : TNeoDataCard; Reintroduce;
      Function Margins     (Const aValue : Single)          : TNeoDataCard; Reintroduce; Overload;
      Function Margins     (Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCard; Reintroduce; Overload;
      Function Placeholder (Const aValue : Boolean)         : TNeoDataCard;
      Function SelectColor (Const aValue : TAlphaColor)     : TNeoDataCard;
      Function OnCalculate (aProc : TProc<TNeoDataCard>)     : TNeoDataCard;
      Function CardLeft    (Const aValue : TNeoCoreControl)  : TNeoDataCard;
      Function CardRight   (Const aValue : TNeoCoreControl)  : TNeoDataCard;
      Function Selectable  (Const aValue : Boolean = True)  : TNeoDataCard;
      Property PropCardLeft  : TNeoDataCard Read FCardLeft;
      Property PropCardRight : TNeoDataCard Read FCardRight;
      Property OnInvalidate  : TNotifyEvent             Read FOnInvalidate  Write FOnInvalidate;
      Property OnImageLoaded : TNeoCardImageLoadedEvent Read FOnImageLoaded Write FOnImageLoaded;

      Procedure Click;
      Function ClickAt(Const aX, aY : Single) : Boolean;
      Procedure ApplyCalculate;
      Procedure SetItemContext(Const aItem : TNeoDataItemRecord);
      Procedure PrepareClickContext(Const aItem : TNeoDataItemRecord; Const aWidth, aHeight : Single);
      Procedure ApplyItemValues  (Const aValues : TArray<String>);
      Function  EnsureItemLayout(Const aValues : TArray<String>; Const aWidth, aHeight : Single; Const aItemIndex : Integer) : Boolean;
      Procedure EnsureStampGeometry(Const aWidth : Single);
      Function  GetLayoutContentHeight : Single;
      Function GetHeightForWidth(Const aWidth : Single) : Single;
      Function OuterShadowPad : Single;
      Function HasDynamicHeightFields : Boolean;
      Function ResolveHeightForWidth(Const aValues : TArray<String>; Const aWidth : Single) : Single;

      { Reintroduções dos Builders para TNeoDataCard }
      Function Background : TNeoBackgroundBuilder<TNeoDataCard>; Reintroduce;
      Function Shadow     : TNeoShadowBuilder<TNeoDataCard>;     Reintroduce;
      Function Transform  : TNeoTransformBuilder<TNeoDataCard>;  Reintroduce;
      Function Bg(aColor  : TAlphaColor) : TNeoDataCard;        Reintroduce;
      Function RadialGradient(Const aC1, aC2 : TAlphaColor; Const aCX : Single = 0.5; Const aCY : Single = 0.5) : TNeoDataCard;
      Function Theme      : TNeoThemeDefBuilder<TNeoDataCard>;   Reintroduce; Overload;
      Function Theme(Const aName : String) : TNeoDataCard; Overload;
      Function Role       : TNeoRoleBuilder<TNeoDataCard>; Overload;

      Function AddFieldText  (Const aName  : String)  : TNeoDataCardFieldText;
      Function AddFieldPrice (Const aName  : String)  : TNeoDataCardFieldPrice;
      Function AddFieldIcon  (Const aName  : String)  : TNeoDataCardFieldIcon;
      Function AddFieldImage (Const aName  : String)  : TNeoDataCardFieldImage;
      Function AddFieldValue (Const aName  : String)  : TNeoDataCardFieldValue;
      Function AddFieldButton(Const aName  : String)  : TNeoDataCardFieldButton;
      Function AddRatingField(Const aName  : String)  : TNeoDataCardFieldRating;
      Function AddFieldGroup (Const aName  : String)  : TNeoDataCardFieldGroup;
      Function Field         (Const aIndex : Integer) : TNeoDataCardField; Overload;
      Function Field         (Const aName  : String)  : TNeoDataCardField; Overload;
      Property PropSelected    : Boolean             Read FSelected    Write SetSelected;
      Property PropColumns     : Integer             Read FColumns     Write FColumns;
      Property PropLines       : Integer             Read FLines       Write FLines;
      Property PropCardType    : TNeoDataCardType    Read FCardType    Write FCardType;
      Property PropPlaceholder : Boolean             Read FPlaceholder Write SetPlaceholder;
      Property PropSelectable  : Boolean             Read FSelectable Default True;
      Property PropItemIndex   : Integer             Read FItemIndex   Write FItemIndex;
      Property PropItemContext : TNeoDataItemRecord  Read FItemContext;
      Property IsSelected      : Boolean             Read FSelected;
   End;

   TNeoDataCardFieldTheme = Class
   Private
      FField : TNeoDataCardField;
   Public
      Constructor Create(aField : TNeoDataCardField);
      Function Background : TNeoDataCardFieldThemeRolePicker;
      Function Text       : TNeoDataCardFieldThemeRolePicker;
      Function Icon       : TNeoDataCardFieldThemeRolePicker;
      Function Done       : TNeoDataCardField;
   End;

   TNeoDataCardFieldThemeRolePicker = Class
   Private
      FField  : TNeoDataCardField;
      FKind   : Integer;
      FParent : TNeoDataCardFieldTheme;
      Function Pick(Const aRole : TNeoRole) : TNeoDataCardFieldTheme;
   Public
      Constructor Create(aField : TNeoDataCardField; aKind : Integer; aParent : TNeoDataCardFieldTheme);
      Function Main      : TNeoDataCardFieldTheme;
      Function Primary   : TNeoDataCardFieldTheme;
      Function Secondary : TNeoDataCardFieldTheme;
      Function Accent    : TNeoDataCardFieldTheme;
   End;

   TNeoDataCardFieldButtonRoleBuilder = Class
   Private
      FOwner : TNeoDataCardFieldButton;
      Function Pick(Const aRole : TNeoRole) : TNeoDataCardFieldButton;
   Public
      Constructor Create(aOwner : TNeoDataCardFieldButton);
      Function Main      : TNeoDataCardFieldButton;
      Function Primary   : TNeoDataCardFieldButton;
      Function Secondary : TNeoDataCardFieldButton;
      Function Accent    : TNeoDataCardFieldButton;
   End;

Implementation

Uses
   System.Hash,
   NeoUI.FrameBase,
   NeoUI.FrameManager,
   NeoUI.PubSub,
   NeoUI.Style.Neumorphism;

Const
   CARD_RENDER_CACHE_MAX = 256;

Type
   TNeoCardRenderCache = Class
   Private
      Class Var
         FParagraphs    : TDictionary<String, ISkParagraph>;
         FParagraphLRU  : TList<String>;
         FIconPaths     : TDictionary<String, ISkPath>;
         FIconLRU       : TList<String>;
         FInitialized   : Boolean;
      Class Procedure EnsureInit;
      Class Procedure TouchLRU(aLRU : TList<String>; Const aKey : String);
      Class Procedure TrimLRU(aCache : TDictionary<String, ISkParagraph>; aLRU : TList<String>); Overload;
      Class Procedure TrimLRU(aCache : TDictionary<String, ISkPath>; aLRU : TList<String>); Overload;
   Public
      Class Function GetParagraph(Const aKey : String; aWidth : Single; Const aBuild : TFunc<ISkParagraph>) : ISkParagraph;
      Class Function GetIconPath(Const aKey : String; Const aBuild : TFunc<ISkPath>) : ISkPath;
      Class Procedure FinalizeCache;
   End;

{ TNeoCardRenderCache }

Class Procedure TNeoCardRenderCache.EnsureInit;
Begin
If FInitialized Then Exit;
FParagraphs   := TDictionary<String, ISkParagraph>.Create;
FParagraphLRU := TList<String>.Create;
FIconPaths    := TDictionary<String, ISkPath>.Create;
FIconLRU      := TList<String>.Create;
FInitialized  := True;
End;

Class Procedure TNeoCardRenderCache.TouchLRU(aLRU : TList<String>; Const aKey : String);
Var
   LIdx : Integer;
Begin
LIdx := aLRU.IndexOf(aKey);
If LIdx >= 0 Then
   aLRU.Delete(LIdx);
aLRU.Add(aKey);
End;

Class Procedure TNeoCardRenderCache.TrimLRU(aCache : TDictionary<String, ISkParagraph>; aLRU : TList<String>);
Var
   LKey : String;
Begin
While aLRU.Count > CARD_RENDER_CACHE_MAX Do
   Begin
   LKey := aLRU[0];
   aLRU.Delete(0);
   aCache.Remove(LKey);
   End;
End;

Class Procedure TNeoCardRenderCache.TrimLRU(aCache : TDictionary<String, ISkPath>; aLRU : TList<String>);
Var
   LKey : String;
Begin
While aLRU.Count > CARD_RENDER_CACHE_MAX Do
   Begin
   LKey := aLRU[0];
   aLRU.Delete(0);
   aCache.Remove(LKey);
   End;
End;

Class Function TNeoCardRenderCache.GetParagraph(Const aKey : String; aWidth : Single; Const aBuild : TFunc<ISkParagraph>) : ISkParagraph;
Begin
EnsureInit;
If Not FParagraphs.TryGetValue(aKey, Result) Then
   Begin
   Result := aBuild();
   If Result = Nil Then Exit(Nil);
   FParagraphs.Add(aKey, Result);
   FParagraphLRU.Add(aKey);
   TrimLRU(FParagraphs, FParagraphLRU);
   End
Else
   TouchLRU(FParagraphLRU, aKey);
If Result <> Nil Then
   Result.Layout(aWidth);
End;

Class Function TNeoCardRenderCache.GetIconPath(Const aKey : String; Const aBuild : TFunc<ISkPath>) : ISkPath;
Begin
EnsureInit;
If Not FIconPaths.TryGetValue(aKey, Result) Then
   Begin
   Result := aBuild();
   If Result = Nil Then Exit(Nil);
   FIconPaths.Add(aKey, Result);
   FIconLRU.Add(aKey);
   TrimLRU(FIconPaths, FIconLRU);
   End
Else
   TouchLRU(FIconLRU, aKey);
End;

Class Procedure TNeoCardRenderCache.FinalizeCache;
Begin
If Not FInitialized Then Exit;
FreeAndNil(FParagraphs);
FreeAndNil(FParagraphLRU);
FreeAndNil(FIconPaths);
FreeAndNil(FIconLRU);
FInitialized := False;
End;

{ TNeoDataCardField }

Constructor TNeoDataCardField.Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup);
Begin
Inherited Create;
FCard       := aCard;
FOwnerGroup := aOwnerGroup;
FTextRole := TNeoRole.nrPrimary;
FIconRole := TNeoRole.nrPrimary;
FBackgroundRole := TNeoRole.nrPrimary;
FChromeColor    := TAlphaColors.Null;
FBorderColor    := TAlphaColors.Black;
FBorderWidth    := 0;
FShapeBuilder   := TSkPathBuilder.Create;
FRoundRect      := TSkRoundRect.Create;
If FOwnerGroup <> Nil Then
   FOwnerGroup.AddChild(Self)
Else If FCard <> Nil Then
   FCard.AddChild(Self);
TNeoMessageBus.Current.Subscribe('THEME_CHANGED', Self,
   Procedure(aMessage : INeoMessage)
   Begin
   If FCard <> Nil Then
      FCard.MarkDirty;
   End);
End;

Destructor TNeoDataCardField.Destroy;
Begin
TNeoMessageBus.Current.Unsubscribe(Self);
FShapeBuilder := Nil;
FClipPath     := Nil;
FDrawPath     := Nil;
FChromePaint  := Nil;
FBorderPaint  := Nil;
Inherited;
End;

Function TNeoDataCardField.Theme : TNeoDataCardFieldTheme;
Begin
Result := TNeoDataCardFieldTheme.Create(Self);
End;

Function TNeoDataCardField.Theme(Const aName : String) : TNeoDataCardField;
Var
   LSource : TNeoCoreControl;
Begin
LSource := TNeoCoreControl.LookupNamed(aName);
If Not (LSource Is TNeoDataCardField) Then
   Raise Exception.Create('O controle "' + aName + '" não é um campo de DataCard.');
FBackgroundRole := TNeoDataCardField(LSource).FBackgroundRole;
FTextRole       := TNeoDataCardField(LSource).FTextRole;
FIconRole       := TNeoDataCardField(LSource).FIconRole;
If FCard <> Nil Then
   FCard.MarkDirty;
Result := Self;
End;

Constructor TNeoDataCardFieldTheme.Create(aField : TNeoDataCardField);
Begin
Inherited Create;
FField := aField;
End;

Function TNeoDataCardFieldTheme.Background : TNeoDataCardFieldThemeRolePicker;
Begin
Result := TNeoDataCardFieldThemeRolePicker.Create(FField, 0, Self);
End;

Function TNeoDataCardFieldTheme.Text : TNeoDataCardFieldThemeRolePicker;
Begin
Result := TNeoDataCardFieldThemeRolePicker.Create(FField, 1, Self);
End;

Function TNeoDataCardFieldTheme.Icon : TNeoDataCardFieldThemeRolePicker;
Begin
Result := TNeoDataCardFieldThemeRolePicker.Create(FField, 2, Self);
End;

Function TNeoDataCardFieldTheme.Done : TNeoDataCardField;
Begin
Result := FField;
Free;
End;

{ TNeoDataCardFieldThemeRolePicker }

Constructor TNeoDataCardFieldThemeRolePicker.Create(aField : TNeoDataCardField; aKind : Integer; aParent : TNeoDataCardFieldTheme);
Begin
Inherited Create;
FField := aField;
FKind := aKind;
FParent := aParent;
End;

Function TNeoDataCardFieldThemeRolePicker.Pick(Const aRole : TNeoRole) : TNeoDataCardFieldTheme;
Begin
Case FKind Of
   0 : FField.FBackgroundRole := aRole;
   1 : FField.FTextRole := aRole;
   2 : FField.FIconRole := aRole;
   End;
Result := FParent;
Free;
End;

Function TNeoDataCardFieldThemeRolePicker.Main : TNeoDataCardFieldTheme;
Begin
Result := Pick(TNeoRole.nrMain);
End;

Function TNeoDataCardFieldThemeRolePicker.Primary : TNeoDataCardFieldTheme;
Begin
Result := Pick(TNeoRole.nrPrimary);
End;

Function TNeoDataCardFieldThemeRolePicker.Secondary : TNeoDataCardFieldTheme;
Begin
Result := Pick(TNeoRole.nrSecondary);
End;

Function TNeoDataCardFieldThemeRolePicker.Accent : TNeoDataCardFieldTheme;
Begin
Result := Pick(TNeoRole.nrAccent);
End;

Function TNeoDataCardField.IsDataField : Boolean;
Begin
Result := Not FHasConst;
End;

Function TNeoDataCardField.ConstRenderValue : String;
Begin
Result := GetValue;
End;

Procedure TNeoDataCardField.ApplyConstValue(Const aValue : String);
Begin
SetValue(aValue);
End;

Function TNeoDataCardField.Constant : TNeoDataCardField;
Begin
FHasConst := True;
Result := Self;
End;

Function TNeoDataCardField.Constant(Const aValue : String) : TNeoDataCardField;
Begin
ApplyConstValue(aValue);
FHasConst := True;
Result := Self;
End;

Function TNeoDataCardField.DoneGroup : TNeoDataCardFieldGroup;
Begin
Result := FOwnerGroup;
End;

Procedure TNeoDataCardField.NotifyCardLayoutChanged;
Begin
If FCard <> Nil Then
   FCard.MarkLayoutDirty;
End;

Function TNeoDataCardField.GetHeightForWidth(Const aWidth : Single) : Single;
Begin
Result := PropHeight;
End;

Procedure TNeoDataCardField.CleanCaches;
Begin
End;

Function TNeoDataCardField.HasFieldCornerRadius : Boolean;
Begin
Result := (FBgRadiusTL <> 0) Or (FBgRadiusTR <> 0) Or (FBgRadiusBR <> 0) Or (FBgRadiusBL <> 0);
End;

Function TNeoDataCardField.HasUniformFieldCornerRadius : Boolean;
Begin
Result := SameValue(FBgRadiusTL, FBgRadiusTR) And SameValue(FBgRadiusTL, FBgRadiusBR) And SameValue(FBgRadiusTL, FBgRadiusBL);
End;

Procedure TNeoDataCardField.SetFieldRadius(Const aTL, aTR, aBR, aBL : Single);
Begin
If SameValue(FBgRadiusTL, aTL) And SameValue(FBgRadiusTR, aTR) And
   SameValue(FBgRadiusBR, aBR) And SameValue(FBgRadiusBL, aBL) Then Exit;
FBgRadiusTL := aTL;
FBgRadiusTR := aTR;
FBgRadiusBR := aBR;
FBgRadiusBL := aBL;
InvalidateClipChildrenPath;
If (FCard <> Nil) And (Not InStamp) Then FCard.InvalidateControl;
End;

Function TNeoDataCardField.HasChrome : Boolean;
Begin
Result := (FChromeColor <> TAlphaColors.Null) Or (FBorderWidth > 0);
End;

Procedure TNeoDataCardField.NotifyChrome;
Begin
If (FCard <> Nil) And (Not InStamp) Then
   FCard.Invalidate(Self);
End;

Procedure TNeoDataCardField.SetFieldBgColor(Const aValue : TAlphaColor);
Begin
If FChromeColor = aValue Then Exit;
FChromeColor := aValue;
NotifyChrome;
End;

Procedure TNeoDataCardField.SetFieldBorderWidth(Const aValue : Single);
Var
   LW : Single;
Begin
LW := Max(0, aValue);
If SameValue(FBorderWidth, LW) Then Exit;
FBorderWidth := LW;
NotifyChrome;
End;

Procedure TNeoDataCardField.SetFieldBorderColor(Const aValue : TAlphaColor);
Begin
If FBorderColor = aValue Then Exit;
FBorderColor := aValue;
NotifyChrome;
End;

Procedure TNeoDataCardField.PaintChrome(Const aCanvas : ISkCanvas; Const aRect : TRectF);
Var
   LInset             : Single;
   LBox               : TRectF;
   LTL, LTR, LBR, LBL : Single;
Begin
If Not HasChrome Then Exit;

If FChromeColor <> TAlphaColors.Null Then
   Begin
   If FChromePaint = Nil Then
      Begin
      FChromePaint := TSkPaint.Create;
      FChromePaint.AntiAlias := True;
      FChromePaint.Style     := TSkPaintStyle.Fill;
      End;
   FChromePaint.Color := FChromeColor;
   DrawFieldRoundRect(aCanvas, aRect, FChromePaint, 0);
   End;

If FBorderWidth <= 0 Then Exit;

LInset := FBorderWidth * 0.5;
LBox   := aRect;
LBox.Inflate(-LInset, -LInset);
If (LBox.Width <= 0) Or (LBox.Height <= 0) Then Exit;

If FBorderPaint = Nil Then
   Begin
   FBorderPaint := TSkPaint.Create;
   FBorderPaint.AntiAlias := True;
   FBorderPaint.Style     := TSkPaintStyle.Stroke;
   End;
FBorderPaint.StrokeWidth := FBorderWidth;
FBorderPaint.Color       := FBorderColor;

LTL := FBgRadiusTL;
LTR := FBgRadiusTR;
LBR := FBgRadiusBR;
LBL := FBgRadiusBL;
FBgRadiusTL := Max(0, LTL - LInset);
FBgRadiusTR := Max(0, LTR - LInset);
FBgRadiusBR := Max(0, LBR - LInset);
FBgRadiusBL := Max(0, LBL - LInset);
Try
   DrawFieldRoundRect(aCanvas, LBox, FBorderPaint, 0);
Finally
   FBgRadiusTL := LTL;
   FBgRadiusTR := LTR;
   FBgRadiusBR := LBR;
   FBgRadiusBL := LBL;
   End;
End;

{ TNeoDataCardFieldBackground<T> }

Class Function TNeoDataCardFieldBackground<T>.Create(aOwner : T) : TNeoDataCardFieldBackground<T>;
Begin
Result.FOwner := aOwner;
End;

Function TNeoDataCardFieldBackground<T>.Color(Const aValue : TAlphaColor) : TNeoDataCardFieldBackground<T>;
Begin
FOwner.SetFieldBgColor(aValue);
Result := Self;
End;

Function TNeoDataCardFieldBackground<T>.Radius(Const aValue : Single) : TNeoDataCardFieldBackground<T>;
Begin
FOwner.SetFieldRadius(aValue, aValue, aValue, aValue);
FOwner.NotifyChrome;
Result := Self;
End;

Function TNeoDataCardFieldBackground<T>.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoDataCardFieldBackground<T>;
Begin
FOwner.SetFieldRadius(aTL, aTR, aBR, aBL);
FOwner.NotifyChrome;
Result := Self;
End;

Function TNeoDataCardFieldBackground<T>.None : TNeoDataCardFieldBackground<T>;
Begin
FOwner.SetFieldBgColor(TAlphaColors.Null);
Result := Self;
End;

Function TNeoDataCardFieldBackground<T>.Done : T;
Begin
Result := FOwner;
End;

{ TNeoDataCardFieldBorder<T> }

Class Function TNeoDataCardFieldBorder<T>.Create(aOwner : T) : TNeoDataCardFieldBorder<T>;
Begin
Result.FOwner := aOwner;
End;

Function TNeoDataCardFieldBorder<T>.Width(Const aValue : Single) : TNeoDataCardFieldBorder<T>;
Begin
FOwner.SetFieldBorderWidth(aValue);
Result := Self;
End;

Function TNeoDataCardFieldBorder<T>.Color(Const aValue : TAlphaColor) : TNeoDataCardFieldBorder<T>;
Begin
FOwner.SetFieldBorderColor(aValue);
Result := Self;
End;

Function TNeoDataCardFieldBorder<T>.None : TNeoDataCardFieldBorder<T>;
Begin
FOwner.SetFieldBorderWidth(0);
Result := Self;
End;

Function TNeoDataCardFieldBorder<T>.Done : T;
Begin
Result := FOwner;
End;

Procedure TNeoDataCardField.ApplyFieldClip(Const aCanvas : ISkCanvas);
Var
   LBounds    : TRectF;
   LRadii     : TSkRoundRectRadii;
   LRoundRect : ISkRoundRect;
   LKey       : String;
Begin
LBounds := GetLocalRect;
If Not HasFieldCornerRadius Then
   Begin
   aCanvas.ClipRect(LBounds, TSkClipOp.Intersect, True);
   Exit;
   End;

LKey := LBounds.Left.ToString + '|' + LBounds.Top.ToString + '|' +
   LBounds.Right.ToString + '|' + LBounds.Bottom.ToString + '|' +
   FBgRadiusTL.ToString + '|' + FBgRadiusTR.ToString + '|' +
   FBgRadiusBR.ToString + '|' + FBgRadiusBL.ToString;
If (FClipPath = Nil) Or (LKey <> FClipKey) Then
   Begin
   FClipKey := LKey;
   LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(FBgRadiusTL, FBgRadiusTL);
   LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(FBgRadiusTR, FBgRadiusTR);
   LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(FBgRadiusBR, FBgRadiusBR);
   LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(FBgRadiusBL, FBgRadiusBL);
   FRoundRect.SetRect(LBounds, LRadii);
   LRoundRect := FRoundRect;
   FShapeBuilder.AddRoundRect(LRoundRect);
   FClipPath := FShapeBuilder.Detach;
   End;
aCanvas.ClipPath(FClipPath, TSkClipOp.Intersect, True);
End;

Procedure TNeoDataCardField.DrawFieldRoundRect(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aPaint : ISkPaint; Const aDefaultRadius : Single);
Var
   LRadii     : TSkRoundRectRadii;
   LRoundRect : ISkRoundRect;
   LKey       : String;
Begin
If HasFieldCornerRadius Then
   Begin
   If HasUniformFieldCornerRadius Then
      Begin
      aCanvas.DrawRoundRect(aRect, FBgRadiusTL, FBgRadiusTL, aPaint);
      Exit;
      End;
   LKey := aRect.Left.ToString + '|' + aRect.Top.ToString + '|' +
      aRect.Right.ToString + '|' + aRect.Bottom.ToString + '|' +
      FBgRadiusTL.ToString + '|' + FBgRadiusTR.ToString + '|' +
      FBgRadiusBR.ToString + '|' + FBgRadiusBL.ToString;
   If (FDrawPath = Nil) Or (LKey <> FDrawKey) Then
      Begin
      FDrawKey := LKey;
      LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(FBgRadiusTL, FBgRadiusTL);
      LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(FBgRadiusTR, FBgRadiusTR);
      LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(FBgRadiusBR, FBgRadiusBR);
      LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(FBgRadiusBL, FBgRadiusBL);
      FRoundRect.SetRect(aRect, LRadii);
      LRoundRect := FRoundRect;
      FShapeBuilder.AddRoundRect(LRoundRect);
      FDrawPath := FShapeBuilder.Detach;
      End;
   aCanvas.DrawPath(FDrawPath, aPaint);
   End
Else If aDefaultRadius > 0 Then
   aCanvas.DrawRoundRect(aRect, aDefaultRadius, aDefaultRadius, aPaint)
Else
   aCanvas.DrawRect(aRect, aPaint);
End;

Function TNeoDataCardField.Radius(Const aValue : Single) : TNeoDataCardField;
Begin
SetFieldRadius(aValue, aValue, aValue, aValue);
Result := Self;
End;

Function TNeoDataCardField.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoDataCardField;
Begin
SetFieldRadius(aTL, aTR, aBR, aBL);
Result := Self;
End;

Procedure TNeoDataCardField.RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean);
Begin
{ Implementado nas descendentes }
FFieldValue := aDataValue;
End;

Procedure TNeoDataCardField.SetValue(Const aValue: String);
Begin
If FFieldValue = aValue Then Exit;
FFieldValue := aValue;
End;

Function TNeoDataCardField.OnSetValue(aProc : TProc<TNeoDataCard, TNeoDataCardField>) : TNeoDataCardField;
Begin
FOnSetValue := aProc;
Result      := Self;
End;

Function TNeoDataCardField.OnClick(aProc : TProc<TNeoDataItemRecord>) : TNeoDataCardField;
Begin
FOnClick := aProc;
Result   := Self;
End;

Function TNeoDataCardField.HasClickAction : Boolean;
Begin
Result := Assigned(FOnClick) Or
          (FClickOpenFrame <> '') Or (FClickOpenClass <> Nil) Or
          (FClickCloseFrame <> '') Or (FClickCloseClass <> Nil);
End;

Function TNeoDataCardField.ClickOpen(Const aName : String) : TNeoDataCardField;
Begin
FClickOpenFrame := aName;
FClickOpenClass := Nil;
Result          := Self;
End;

Function TNeoDataCardField.ClickOpen(aFrame : INeoFrame) : TNeoDataCardField;
Begin
If Assigned(aFrame) Then
   Begin
   FClickOpenClass := TNeoFrameClass(aFrame.GetClassType);
   FClickOpenFrame := '';
   End;
Result := Self;
End;

Function TNeoDataCardField.ClickOpen(aClass : TNeoFrameClass) : TNeoDataCardField;
Begin
If Assigned(aClass) Then
   Begin
   FClickOpenClass := aClass;
   FClickOpenFrame := '';
   End;
Result := Self;
End;

Function TNeoDataCardField.ClickClose(Const aName : String) : TNeoDataCardField;
Begin
FClickCloseFrame := aName;
FClickCloseClass := Nil;
Result           := Self;
End;

Function TNeoDataCardField.ClickClose(aFrame : INeoFrame) : TNeoDataCardField;
Begin
If Assigned(aFrame) Then
   Begin
   FClickCloseClass := TNeoFrameClass(aFrame.GetClassType);
   FClickCloseFrame := '';
   End;
Result := Self;
End;

Function TNeoDataCardField.ClickClose(aClass : TNeoFrameClass) : TNeoDataCardField;
Begin
If Assigned(aClass) Then
   Begin
   FClickCloseClass := aClass;
   FClickCloseFrame := '';
   End;
Result := Self;
End;

Function TNeoDataCardField.ClickAt(Const aX, aY : Single) : Boolean;
Begin
Result := False;
If Not IsVisible Then Exit;
If Not HasClickAction Then Exit;

{ Hit Test Simples baseado no Rect do campo }
If (aX >= PropX) And (aX <= PropX + PropWidth) And
   (aY >= PropY) And (aY <= PropY + PropHeight) Then
   Begin
   Click;
   Result := True;
   End;
End;

Procedure TNeoDataCardField.Click;
Begin
If FClickOpenFrame <> '' Then TNeoFrameManager.Current.Show(FClickOpenFrame)
Else If FClickOpenClass <> Nil Then TNeoFrameManager.Current.Show(TNeoFrameBaseClass(FClickOpenClass));

If FClickCloseFrame <> '' Then TNeoFrameManager.Current.Hide(FClickCloseFrame)
Else If FClickCloseClass <> Nil Then TNeoFrameManager.Current.Hide(TNeoFrameBaseClass(FClickCloseClass));

If Assigned(FOnClick) Then FOnClick(PropCard.PropItemContext);
End;

Function TNeoDataCardField.Done : TNeoDataCard;
Begin
Result := FCard;
End;

Function TNeoDataCardField.Name(Const aValue : String) : TNeoDataCardField;
Begin
TNeoCoreControl(Self).Name(aValue);
Result := Self;
End;

Procedure TNeoDataCardField.SetFieldAlign(Const aValue : TNeoAlign);
Begin
PropAlign := aValue;
NotifyCardLayoutChanged;
End;

Function TNeoDataCardField.Align : TNeoAlignPicker<TNeoDataCardField>;
Begin
Result := TNeoAlignPicker<TNeoDataCardField>.Create(
   Procedure(aValue : TNeoAlign)
   Begin
   Self.SetFieldAlign(aValue);
   End, Self);
End;

Function TNeoDataCardField.Width(Const aValue : Single) : TNeoDataCardField;
Begin
Result    := Self;
PropWidth := aValue;
NotifyCardLayoutChanged;
End;

Function TNeoDataCardField.Height(Const aValue : Single) : TNeoDataCardField;
Begin
Result     := Self;
PropHeight := aValue;
NotifyCardLayoutChanged;
End;

Function TNeoDataCardField.Pos(Const aX, aY : Single) : TNeoDataCardField;
Begin
Result   := Self;
PropX    := aX;
PropY    := aY;
End;

Function TNeoDataCardField.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardField;
Begin
Result := Self;
Inherited Margins(aLeft, aTop, aRight, aBottom);
NotifyCardLayoutChanged;
End;

Function TNeoDataCardField.Visible(Const aValue : Boolean) : TNeoDataCardField;
Begin
Result := Self;
If PropVisible = aValue Then Exit;
PropVisible := aValue;
NotifyCardLayoutChanged;
End;

{ TNeoDataCardFieldText }

{ ====================== IMPLEMENTATION ====================== }

Constructor TNeoDataCardFieldText.Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup);
Begin
Inherited Create(aCard, aOwnerGroup);
FFontFamily          := 'Inter';
FFontSize            := 14;
FFontColor           := NeoTheme.ActiveRole(TNeoRole.nrPrimary).Typography.Body.Color;
FFontWeight          := TSkFontWeight.Normal;
FFontSlant           := TSkFontSlant.Upright;
FHorzAlign           := TTextAlign.Leading;
FVertAlign           := TTextAlign.Center;
FFontDirty           := True;
FWordWrap            := False;
FTextPaint           := TSkPaint.Create;
FTextPaint.AntiAlias := True;
FTextPaint.Style     := TSkPaintStyle.Fill;
FTextFont            := TSkFont.Create;
End;

Destructor TNeoDataCardFieldText.Destroy;
Begin
   FTextPaint := Nil;
   FTextFont  := Nil;
   Inherited Destroy;
End;

Function TNeoDataCardFieldText.GetValue: String;
Begin
Result := FFieldValue;
End;

Procedure TNeoDataCardFieldText.SetValue(Const aValue: String);
Begin
If FFieldValue = aValue Then Exit;
Inherited SetValue(aValue);
InvalidateMeasureCache;
UpdateAutoHeight;
UpdateAutoWidth;
NotifyCardLayoutChanged;
End;

Procedure TNeoDataCardFieldText.CleanCaches;
Begin
InvalidateMeasureCache;
End;

Function TNeoDataCardFieldText.BuildMeasureKey(Const aWidth : Single; Const aText : String) : String;
Begin
Result := Round(aWidth).ToString + '|' + aText + '|' + GetEffectiveFontFamily + '|' +
   FFontSize.ToString + '|' + Ord(FFontWeight).ToString + '|' +
   Ord(FFontSlant).ToString + '|' +
   Ord(FHorzAlign).ToString + '|' + BoolToStr(FWordWrap, True);
End;

Procedure TNeoDataCardFieldText.InvalidateMeasureCache;
Begin
FMeasureKey    := '';
FMeasureHeight := 0;
FLineBoxKey    := '';
FLineBoxHeight := 0;
FFittedKey     := '';
FFittedText    := '';
FFittedWidth   := 0;
End;

Function TNeoDataCardFieldText.MeasureLineBox : Single;
Var
   LKey : String;
   LDef : TNeoTextDefinitions;
   LOne : ISkParagraph;
Begin
LKey := GetEffectiveFontFamily + '|' + FFontSize.ToString + '|' +
   Ord(FFontWeight).ToString + '|' + Ord(FFontSlant).ToString;
If LKey = FLineBoxKey Then
   Exit(FLineBoxHeight);
Result := 0;
LDef := TNeoTextDefinitions.Create(Nil);
Try
   LDef.PropText       := 'Ag';
   LDef.PropFontFamily := GetEffectiveFontFamily;
   LDef.PropFontSize   := FFontSize;
   LDef.PropFontWeight := FFontWeight;
   LDef.PropFontSlant  := FFontSlant;
   LDef.PropWordWrap   := False;
   LDef.PropMaxLines   := 1;
   LDef.PropTrimming   := TTextTrimming.None;
   LOne := TNeoCoreText.CreateParagraph(LDef, Max(FFontSize * 4, 32));
   If LOne <> Nil Then
      Result := LOne.Height;
Finally
   LDef.Free;
   End;
FLineBoxKey    := LKey;
FLineBoxHeight := Result;
End;

Function TNeoDataCardFieldText.GetEffectiveFontFamily : String;
Begin
Result := FFontFamily;
If (Result = 'Inter') And (NeoTheme.Typography.FontFamily <> '') Then
   Result := NeoTheme.Typography.FontFamily;
End;

Procedure TNeoDataCardFieldText.EnsureFontAndPaint;
Var
   LTypeface : ISkTypeface;
Begin
FTextPaint.Color := FFontColor;
FTextFont.Size   := FFontSize;

If FFontDirty Then
   Begin
   LTypeface := TNeoCoreControl.CachedTypeface(
      GetEffectiveFontFamily,
      TSkFontStyle.Create(FFontWeight, TSkFontWidth.Normal, FFontSlant));
   FTextFont.Typeface := LTypeface;
   FFontDirty := False;
   End;
End;

Function TNeoDataCardFieldText.FitLine(Const aText : String) : String;
Var
   LKey       : String;
   LWidth     : Single;
   LLow       : Integer;
   LHigh      : Integer;
   LMid       : Integer;
   LEllipsisW : Single;
   LFullW     : Single;

   Function SnapCut(aCount : Integer) : Integer;
   Var
      LCode : Integer;
   Begin
   Result := aCount;
   If Result > Length(aText) Then
      Result := Length(aText);
   While Result > 0 Do
      Begin
      LCode := Ord(aText[Result]);
      { Controle (quebra de linha) desenha o quadrado. }
      If LCode < 32 Then
         Dec(Result)
      { U+FFFD e metade de par substituto também desenham o quadrado. }
      Else If (LCode = $FFFD) Or ((LCode >= $D800) And (LCode <= $DBFF)) Then
         Dec(Result)
      Else If (LCode >= $DC00) And (LCode <= $DFFF) And
              ((Result = 1) Or (Ord(aText[Result - 1]) < $D800) Or (Ord(aText[Result - 1]) > $DBFF)) Then
         Dec(Result)
      Else
         Break;
      End;
   End;

Begin
LWidth := Max(0, PropWidth - PropPadding.Left - PropPadding.Right);
LKey := aText + '|' + Round(LWidth).ToString + '|' + GetEffectiveFontFamily + '|' +
   FFontSize.ToString + '|' + Ord(FFontWeight).ToString + '|' + Ord(FFontSlant).ToString;
If LKey = FFittedKey Then
   Exit(FFittedText);

LFullW := FTextFont.MeasureText(aText);
If (LWidth <= 0) Or (LFullW <= LWidth) Then
   Begin
   FFittedText  := aText;
   FFittedWidth := LFullW;
   End
Else
   Begin
   LEllipsisW := FTextFont.MeasureText('...');
   If LEllipsisW >= LWidth Then
      Begin
      FFittedText  := '...';
      FFittedWidth := LEllipsisW;
      End
   Else
      Begin
      LLow  := 0;
      LHigh := Length(aText);
      While LLow < LHigh Do
         Begin
         LMid := SnapCut((LLow + LHigh + 1) Div 2);
         If (LMid > LLow) And (FTextFont.MeasureText(Copy(aText, 1, LMid) + '...') <= LWidth) Then
            LLow := LMid
         Else
            LHigh := (LLow + LHigh + 1) Div 2 - 1;
         If LHigh < LLow Then
            LHigh := LLow;
         End;
      LLow := SnapCut(LLow);
      FFittedText  := Copy(aText, 1, LLow) + '...';
      FFittedWidth := FTextFont.MeasureText(FFittedText);
      End;
   End;
FFittedKey := LKey;
Result := FFittedText;
End;

Procedure TNeoDataCardFieldText.RenderField(Const aCanvas : ISkCanvas; Const aDataValue : String; Const aItemIndex : Integer; Const aIsSelected : Boolean; Const aIsPressed : Boolean);
Var
   LText      : String;
   LX, LY     : Single;
   LTextWidth : Single;
   LMetrics   : TSkFontMetrics;
   LGlyphH    : Single;
   LLineH     : Single;
   LPara      : ISkParagraph;
   LPaintY    : Single;
   LColor     : TAlphaColor;
   LCacheKey  : String;
   LMaxLines  : Integer;
   LPadL      : Single;
   LPadT      : Single;
   LPadR      : Single;
   LPadB      : Single;
   LInnerW    : Single;
   LInnerH    : Single;
Begin
LX := 0;
LY := 0;
If aDataValue <> FFieldValue Then
   Begin
   FFieldValue := aDataValue;
   If FAutoHeight Then
      Begin
      InvalidateMeasureCache;
      UpdateAutoHeight;
      End;
   If FAutoWidth Then
      UpdateAutoWidth;
   End;
If Not PropVisible Or PropCard.PropPlaceholder Or (aDataValue = '') Then Exit;
If HasChrome Then
   PaintChrome(aCanvas, GetLocalRect);
LText := aDataValue;
LPadL := PropPadding.Left;
LPadT := PropPadding.Top;
LPadR := PropPadding.Right;
LPadB := PropPadding.Bottom;
LInnerW := Max(1, PropWidth - LPadL - LPadR);
LInnerH := Max(0, PropHeight - LPadT - LPadB);

LColor := FFontColor;

If FWordWrap Then
   Begin
   { AutoHeight já tem a altura do parágrafo inteiro. Limitar pela métrica
     da fonte cortava em uma linha: ascent+descent é maior que a linha. }
   If FAutoHeight Then
      LMaxLines := 0
   Else
      Begin
      LLineH := MeasureLineBox;
      If LLineH < 1 Then
         LMaxLines := 1
      Else
         LMaxLines := Max(1, Trunc(LInnerH / LLineH));
      End;

   LCacheKey := PropName + '|' + LText + '|' + Round(LInnerW).ToString + '|' +
      GetEffectiveFontFamily + '|' + FFontSize.ToString + '|' + Ord(FFontWeight).ToString + '|' +
      Ord(FFontSlant).ToString + '|' +
      Ord(FHorzAlign).ToString + '|' + IntToStr(LColor) + '|' + LMaxLines.ToString;

   LPara := TNeoCardRenderCache.GetParagraph(LCacheKey, LInnerW,
      Function : ISkParagraph
      Var
         LDef : TNeoTextDefinitions;
      Begin
      LDef := TNeoTextDefinitions.Create(Nil);
      Try
         LDef.PropText        := LText;
         LDef.PropFontFamily  := GetEffectiveFontFamily;
         LDef.PropFontSize    := FFontSize;
         LDef.PropFontColor   := LColor;
         LDef.PropFontWeight  := FFontWeight;
         LDef.PropFontSlant   := FFontSlant;
         LDef.PropWordWrap    := True;
         LDef.PropHorzAlign   := FHorzAlign;
         If FAutoHeight Then
            LDef.PropTrimming := TTextTrimming.None
         Else
            LDef.PropTrimming := TTextTrimming.Character;
         LDef.PropMaxLines    := LMaxLines;
         Result := TNeoCoreText.CreateParagraph(LDef, LInnerW);
      Finally
         LDef.Free;
         End;
      End);

   If LPara = Nil Then Exit;

   Case FVertAlign Of
      TTextAlign.Leading  : LPaintY := LPadT;
      TTextAlign.Center   : LPaintY := LPadT + (LInnerH - LPara.Height) / 2;
      TTextAlign.Trailing : LPaintY := PropHeight - LPadB - LPara.Height;
      Else                  LPaintY := LPadT;
      End;

   LPara.Paint(aCanvas, LPadL, LPaintY);
   End
Else
   Begin
   EnsureFontAndPaint;
   FTextPaint.Color := LColor;
   LText := FitLine(LText);
   LTextWidth := FFittedWidth;
   { Métricas reais da fonte — necessário para posicionamento vertical preciso }
   FTextFont.GetMetrics(LMetrics);
   LGlyphH := -LMetrics.Ascent + LMetrics.Descent;
   { Alinhamento Vertical (Y é a baseline do Skia, não o topo) }
   Case FVertAlign Of
      TTextAlign.Leading  : LY := LPadT - LMetrics.Ascent;
      TTextAlign.Center   : LY := LPadT + (LInnerH + LGlyphH) / 2 - LMetrics.Descent;
      TTextAlign.Trailing : LY := PropHeight - LPadB - LMetrics.Descent;
      End;
   { Alinhamento Horizontal — a largura já está na string medida }
   Case FHorzAlign Of
      TTextAlign.Leading  : LX := LPadL;
      TTextAlign.Center   : LX := LPadL + (LInnerW - LTextWidth) / 2;
      TTextAlign.Trailing : LX := PropWidth - LPadR - LTextWidth;
      End;
   aCanvas.Save;
   aCanvas.ClipRect(RectF(LPadL, LPadT, Max(LPadL, PropWidth - LPadR), Max(LPadT, PropHeight - LPadB)), TSkClipOp.Intersect, True);
   aCanvas.DrawSimpleText(LText, LX, LY, FTextFont, FTextPaint);
   aCanvas.Restore;
   End;
End;

Function TNeoDataCardFieldText.Background : TNeoDataCardFieldBackground<TNeoDataCardFieldText>;
Begin
Result := TNeoDataCardFieldBackground<TNeoDataCardFieldText>.Create(Self);
End;

Function TNeoDataCardFieldText.Border : TNeoDataCardFieldBorder<TNeoDataCardFieldText>;
Begin
Result := TNeoDataCardFieldBorder<TNeoDataCardFieldText>.Create(Self);
End;

Function TNeoDataCardFieldText.Bg(Const aValue : TAlphaColor) : TNeoDataCardFieldText;
Begin
SetFieldBgColor(aValue);
Result := Self;
End;

Function TNeoDataCardFieldText.Radius(Const aValue : Single) : TNeoDataCardFieldText;
Begin
SetFieldRadius(aValue, aValue, aValue, aValue);
NotifyChrome;
Result := Self;
End;

Function TNeoDataCardFieldText.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoDataCardFieldText;
Begin
SetFieldRadius(aTL, aTR, aBR, aBL);
NotifyChrome;
Result := Self;
End;

Function TNeoDataCardFieldText.Done : TNeoDataCard;
Begin
Result := PropCard;
End;

Function TNeoDataCardFieldText.Constant : TNeoDataCardFieldText;
Begin
Result := TNeoDataCardFieldText(Inherited Constant);
End;

Function TNeoDataCardFieldText.Constant(Const aValue : String) : TNeoDataCardFieldText;
Begin
Result := TNeoDataCardFieldText(Inherited Constant(aValue));
End;

Function TNeoDataCardFieldText.Caption(Const aValue : String) : TNeoDataCardFieldText;
Begin
SetValue(aValue);
Result := Self;
End;

Function TNeoDataCardFieldText.AutoHeight(Const aValue : Boolean) : TNeoDataCardFieldText;
Begin
Result := Self;
SetPropAutoHeight(aValue);
End;

Function TNeoDataCardFieldText.AutoWidth(Const aValue : Boolean) : TNeoDataCardFieldText;
Begin
Result := Self;
SetPropAutoWidth(aValue);
End;

Function TNeoDataCardFieldText.WordWrap(Const aValue : Boolean) : TNeoDataCardFieldText;
Begin
Result := Self;
SetPropWordWrap(aValue);
End;

Function TNeoDataCardFieldText.Mask(Const aValue : String) : TNeoDataCardFieldText;
Begin
Result   := Self;
PropMask := aValue;
End;

Function TNeoDataCardFieldText.FontFamily(Const aValue : String) : TNeoDataCardFieldText;
Begin
Result         := Self;
PropFontFamily := aValue;
End;

Function TNeoDataCardFieldText.FontSize(Const aValue : Single) : TNeoDataCardFieldText;
Begin
Result       := Self;
PropFontSize := aValue;
End;

Function TNeoDataCardFieldText.FontColor(Const aValue : TAlphaColor) : TNeoDataCardFieldText;
Begin
Result            := Self;
FThemeColorLocked := True;
PropFontColor     := aValue;
End;

Function TNeoDataCardFieldText.Weight : TNeoDataCardFieldWeight;
Begin
Result := TNeoDataCardFieldWeight.Create(Self);
End;

Constructor TNeoDataCardFieldWeight.Create(aField : TNeoDataCardFieldText);
Begin
Inherited Create;
FField := aField;
End;

Function TNeoDataCardFieldWeight.Pick(Const aWeight : TSkFontWeight) : TNeoDataCardFieldText;
Begin
FField.PropFontWeight := aWeight;
Result := FField;
Free;
End;

Function TNeoDataCardFieldWeight.Thin      : TNeoDataCardFieldText; Begin Result := Pick(TSkFontWeight.Thin);      End;
Function TNeoDataCardFieldWeight.Light     : TNeoDataCardFieldText; Begin Result := Pick(TSkFontWeight.Light);     End;
Function TNeoDataCardFieldWeight.Normal    : TNeoDataCardFieldText; Begin Result := Pick(TSkFontWeight.Normal);    End;
Function TNeoDataCardFieldWeight.Medium    : TNeoDataCardFieldText; Begin Result := Pick(TSkFontWeight.Medium);    End;
Function TNeoDataCardFieldWeight.SemiBold  : TNeoDataCardFieldText; Begin Result := Pick(TSkFontWeight.SemiBold);  End;
Function TNeoDataCardFieldWeight.Bold      : TNeoDataCardFieldText; Begin Result := Pick(TSkFontWeight.Bold);      End;
Function TNeoDataCardFieldWeight.ExtraBold : TNeoDataCardFieldText; Begin Result := Pick(TSkFontWeight.ExtraBold); End;
Function TNeoDataCardFieldWeight.Black     : TNeoDataCardFieldText; Begin Result := Pick(TSkFontWeight.Black);     End;

Function TNeoDataCardFieldText.Italic    : TNeoDataCardFieldText; Begin Result := Self; PropFontSlant  := TSkFontSlant.Italic;     End;
Function TNeoDataCardFieldText.Upright   : TNeoDataCardFieldText; Begin Result := Self; PropFontSlant  := TSkFontSlant.Upright;    End;

Function TNeoDataCardFieldText.HorzAlign : TNeoTextAlignValuePicker<TNeoDataCardFieldText>;
Begin
Result := TNeoTextAlignValuePicker<TNeoDataCardFieldText>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   PropHorzAlign := aValue;
   End, Self);
End;

Function TNeoDataCardFieldText.VertAlign : TNeoTextAlignValuePicker<TNeoDataCardFieldText>;
Begin
Result := TNeoTextAlignValuePicker<TNeoDataCardFieldText>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   PropVertAlign := aValue;
   End, Self);
End;

Function TNeoDataCardFieldText.HorzAlignLeading : TNeoDataCardFieldText;
Begin
Result := Self;
SetPropHorzAlign(TTextAlign.Leading);
End;

Function TNeoDataCardFieldText.HorzAlignCenter : TNeoDataCardFieldText;
Begin
Result := Self;
SetPropHorzAlign(TTextAlign.Center);
End;

Function TNeoDataCardFieldText.HorzAlignTrailing : TNeoDataCardFieldText;
Begin
Result := Self;
SetPropHorzAlign(TTextAlign.Trailing);
End;

Function TNeoDataCardFieldText.VertAlignLeading : TNeoDataCardFieldText;
Begin
Result := Self;
SetPropVertAlign(TTextAlign.Leading);
End;

Function TNeoDataCardFieldText.VertAlignCenter : TNeoDataCardFieldText;
Begin
Result := Self;
SetPropVertAlign(TTextAlign.Center);
End;

Function TNeoDataCardFieldText.VertAlignTrailing : TNeoDataCardFieldText;
Begin
Result := Self;
SetPropVertAlign(TTextAlign.Trailing);
End;

Function TNeoDataCardFieldText.Name   (Const aValue : String)                       : TNeoDataCardFieldText; Begin Result := TNeoDataCardFieldText(Inherited Name(aValue)); End;
Function TNeoDataCardFieldText.Align : TNeoAlignPicker<TNeoDataCardFieldText>;
Begin
Result := TNeoAlignPicker<TNeoDataCardFieldText>.Create(
   Procedure(aValue : TNeoAlign)
   Begin
   Self.SetFieldAlign(aValue);
   End, Self);
End;
Function TNeoDataCardFieldText.Width  (Const aValue : Single)                       : TNeoDataCardFieldText; Begin Result := TNeoDataCardFieldText(Inherited Width(aValue)); End;
Function TNeoDataCardFieldText.Height (Const aValue : Single)                       : TNeoDataCardFieldText; Begin Result := TNeoDataCardFieldText(Inherited Height(aValue)); End;
Function TNeoDataCardFieldText.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldText; Begin Result := TNeoDataCardFieldText(Inherited Margins(aLeft, aTop, aRight, aBottom)); End;

Function TNeoDataCardFieldText.Padding(Const aValue : Single) : TNeoDataCardFieldText;
Begin
Result := Padding(aValue, aValue, aValue, aValue);
End;

Function TNeoDataCardFieldText.Padding(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldText;
Begin
Inherited Padding(aLeft, aTop, aRight, aBottom);
CleanCaches;
UpdateAutoHeight;
UpdateAutoWidth;
NotifyCardLayoutChanged;
NotifyChrome;
Result := Self;
End;

Function TNeoDataCardFieldText.Pos    (Const aX, aY : Single)                       : TNeoDataCardFieldText; Begin Result := TNeoDataCardFieldText(Inherited Pos(aX, aY)); End;

Function TNeoDataCardFieldText.GetHeightForWidth(Const aWidth : Single) : Single;
Var
   LW : Single;
Begin
If Not FAutoHeight Then
   Exit(PropHeight);
LW := aWidth;
If PropWidth > 0 Then
   LW := Min(aWidth, PropWidth);
LW := Max(1, LW - PropPadding.Left - PropPadding.Right);
Result := MeasureTextHeight(LW);
If Result > 0 Then
   Result := Result + PropPadding.Top + PropPadding.Bottom
Else
   Result := PropHeight;
End;

Function TNeoDataCardFieldText.MeasureTextHeight(Const aWidth : Single; Const aText : String) : Single;
Var
   LDef     : TNeoTextDefinitions;
   LPara    : ISkParagraph;
   LMetrics : TSkFontMetrics;
   LValue   : String;
   LKey     : String;
Begin
LValue := aText;
If LValue = '' Then
   LValue := FFieldValue;
If LValue = '' Then Exit(0);
If aWidth <= 0 Then Exit(0);
LKey := BuildMeasureKey(aWidth, LValue);
If LKey = FMeasureKey Then
   Exit(FMeasureHeight);
If FWordWrap Then
   Begin
   LDef := TNeoTextDefinitions.Create(Nil);
   Try
      LDef.PropText       := LValue;
      LDef.PropFontFamily := GetEffectiveFontFamily;
      LDef.PropFontSize   := FFontSize;
      LDef.PropFontColor  := FFontColor;
      LDef.PropFontWeight := FFontWeight;
      LDef.PropFontSlant  := FFontSlant;
      LDef.PropWordWrap   := True;
      LDef.PropHorzAlign  := FHorzAlign;
      LPara := TNeoCoreText.CreateParagraph(LDef, aWidth);
      If LPara <> Nil Then
         Result := LPara.Height;
   Finally
      LDef.Free;
      End;
   End
Else
   Begin
   EnsureFontAndPaint;
   FTextFont.GetMetrics(LMetrics);
   Result := -LMetrics.Ascent + LMetrics.Descent;
   End;
FMeasureKey    := LKey;
FMeasureHeight := Result;
End;

Procedure TNeoDataCardFieldText.UpdateAutoHeight(Const aWidth : Single);
Var
   LH : Single;
   LW : Single;
Begin
If Not FAutoHeight Then Exit;
LW := aWidth;
If LW <= 0 Then
   LW := PropWidth;
If LW <= 0 Then Exit;
LW := Max(1, LW - PropPadding.Left - PropPadding.Right);
LH := MeasureTextHeight(LW);
If LH > 0 Then
   PropHeight := LH + PropPadding.Top + PropPadding.Bottom;
End;

Procedure TNeoDataCardFieldText.SetPropMask(Const aValue : String);
Begin
If FMask <> aValue Then
   Begin
   FMask := aValue;
   CleanCaches;
   End;
End;

Procedure TNeoDataCardFieldText.SetPropFontFamily(Const aValue : String);
Begin
If FFontFamily <> aValue Then
   Begin
   FFontFamily := aValue;
   FFontDirty  := True;
   CleanCaches;
   UpdateAutoHeight;
   UpdateAutoWidth;
   End;
End;

Procedure TNeoDataCardFieldText.SetPropFontSize(Const aValue : Single);
Begin
If FFontSize <> aValue Then
   Begin
   FFontSize  := aValue;
   CleanCaches;
   UpdateAutoHeight;
   UpdateAutoWidth;
   End;
End;

Procedure TNeoDataCardFieldText.SetPropFontColor(Const aValue : TAlphaColor);
Begin
If FFontColor <> aValue Then
   Begin
   FFontColor := aValue;
   CleanCaches;
   End;
End;

Procedure TNeoDataCardFieldText.SetPropFontWeight(Const aValue : TSkFontWeight);
Begin
If FFontWeight <> aValue Then
   Begin
   FFontWeight := aValue;
   FFontDirty  := True;
   CleanCaches;
   UpdateAutoHeight;
   UpdateAutoWidth;
   End;
End;

Procedure TNeoDataCardFieldText.SetPropFontSlant(Const aValue : TSkFontSlant);
Begin
If FFontSlant <> aValue Then
   Begin
   FFontSlant := aValue;
   FFontDirty := True;
   CleanCaches;
   UpdateAutoHeight;
   UpdateAutoWidth;
   End;
End;

Procedure TNeoDataCardFieldText.SetPropHorzAlign(Const aValue : TTextAlign);
Begin
If FHorzAlign <> aValue Then
   Begin
   FHorzAlign := aValue;
   CleanCaches;
   End;
End;

Procedure TNeoDataCardFieldText.SetPropVertAlign(Const aValue : TTextAlign);
Begin
If FVertAlign <> aValue Then
   Begin
   FVertAlign := aValue;
   CleanCaches;
   End;
End;

Procedure TNeoDataCardFieldText.SetPropWordWrap(Const aValue : Boolean);
Begin
If FWordWrap <> aValue Then
   Begin
   FWordWrap := aValue;
   CleanCaches;
   UpdateAutoHeight;
   End;
End;

Function TNeoDataCardFieldText.UsesContentWidth : Boolean;
Begin
Result := FAutoWidth;
End;

Function TNeoDataCardFieldText.MeasureTextWidth : Single;
Begin
If FFieldValue = '' Then Exit(0);
EnsureFontAndPaint;
Result := FTextFont.MeasureText(FFieldValue);
If Result > 0 Then
   Result := Result + PropPadding.Left + PropPadding.Right;
End;

Procedure TNeoDataCardFieldText.UpdateAutoWidth;
Var
   LW : Single;
Begin
If Not FAutoWidth Then Exit;
LW := Ceil(MeasureTextWidth);
If LW < 0 Then LW := 0;
If Not SameValue(PropWidth, LW) Then
   PropWidth := LW;
End;

Procedure TNeoDataCardFieldText.SetPropAutoWidth(Const aValue : Boolean);
Begin
If FAutoWidth = aValue Then Exit;
FAutoWidth := aValue;
UpdateAutoWidth;
If PropCard <> Nil Then
   Begin
   PropCard.FHasDynamicHeight := -1;
   PropCard.MarkLayoutDirty;
   PropCard.Invalidate(PropCard);
   End;
End;

Procedure TNeoDataCardFieldText.SetPropAutoHeight(Const aValue : Boolean);
Begin
If FAutoHeight = aValue Then Exit;
FAutoHeight := aValue;
If FAutoHeight Then
   SetPropWordWrap(True);
InvalidateMeasureCache;
UpdateAutoHeight;
If PropCard <> Nil Then
   Begin
   PropCard.FHasDynamicHeight := -1;
   PropCard.MarkLayoutDirty;
   PropCard.Invalidate(PropCard);
   End;
End;

Constructor TNeoDataCardFieldPrice.Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup);
Begin
Inherited Create(aCard, aOwnerGroup);
FCurrency    := 'R$';
FFontMoeda   := TSkFont.Create;
FFontInteiro := TSkFont.Create;
FFontFracao  := TSkFont.Create;
End;

Destructor TNeoDataCardFieldPrice.Destroy;
Begin
FFontMoeda   := Nil;
FFontInteiro := Nil;
FFontFracao  := Nil;
Inherited Destroy;
End;

Procedure TNeoDataCardFieldPrice.CleanCaches;
Begin
Inherited CleanCaches;
End;

Function TNeoDataCardFieldPrice.GetValue: String;
Begin
Result := FFieldValue;
End;

Function TNeoDataCardFieldPrice.MeasureTextWidth : Single;
Var
   LInteiro, LFracao : String;
   LPodIdx           : Integer;
Begin
If FFieldValue = '' Then Exit(0);
LPodIdx := FFieldValue.IndexOfAny([',', '.']);
If LPodIdx > -1 Then
   Begin
   LInteiro := FFieldValue.Substring(0, LPodIdx);
   LFracao  := ',' + FFieldValue.Substring(LPodIdx + 1).PadRight(2, '0');
   End
Else
   Begin
   LInteiro := FFieldValue;
   LFracao  := ',00';
   End;
EnsureFontAndPaint;
Result := FMoedaWidth + FFontInteiro.MeasureText(LInteiro) + FFontFracao.MeasureText(LFracao);
End;

Procedure TNeoDataCardFieldPrice.EnsureFontAndPaint;
Var
   LTypeface   : ISkTypeface;
   LNeedUpdate : Boolean;
Begin
LNeedUpdate := FFontDirty;
Inherited EnsureFontAndPaint;

If LNeedUpdate Then
   Begin
   LTypeface := TNeoCoreControl.CachedTypeface(
      FFontFamily,
      TSkFontStyle.Create(FFontWeight, TSkFontWidth.Normal, FFontSlant));

   FFontMoeda  .Typeface := LTypeface;
   FFontInteiro.Typeface := LTypeface;
   FFontFracao .Typeface := LTypeface;
   
   FFontMoeda  .Size := FFontSize * 0.8;
   FFontInteiro.Size := FFontSize;
   FFontFracao .Size := FFontSize * 0.55;

   { Otimiza��o: Cache de M�tricas e Larguras }
   FFontMoeda  .GetMetrics(FMetricsMoeda);
   FFontInteiro.GetMetrics(FMetricsInteiro);
   FFontFracao .GetMetrics(FMetricsFracao);
   FMoedaWidth := FFontMoeda.MeasureText(FCurrency + ' ');
   End;
End;

Procedure TNeoDataCardFieldPrice.RenderField(Const aCanvas    : ISkCanvas;
                                            Const aDataValue : String;
                                            Const aItemIndex : Integer;
                                            Const aIsSelected: Boolean;
                                            Const aIsPressed : Boolean);
Var
   LInteiro, LFracao   : String;
   LPodIdx             : Integer;
   LW1, LW2, LW3       : Single;
   LX, LY1, LY2, LY3   : Single;
   LTotalW             : Single;
   LGlyphH             : Single;
Begin
LX  := 0;
LY2 := 0;
FFieldValue := aDataValue;
If Not PropVisible Or PropCard.PropPlaceholder Or (aDataValue = '') Then Exit;
If HasChrome Then
   PaintChrome(aCanvas, GetLocalRect);

// Separa��o de inteiros e decimais do valor
LPodIdx := aDataValue.IndexOfAny([',', '.']);
If LPodIdx > -1 Then
   Begin
   LInteiro := aDataValue.Substring(0, LPodIdx);
   LFracao  := ',' + aDataValue.Substring(LPodIdx + 1).PadRight(2, '0');
   End
Else
   Begin
   LInteiro := aDataValue;
   LFracao  := ',00';
   End;

EnsureFontAndPaint;

{ 1. Medi��o das larguras para alinhamento horizontal }
LW1     := FMoedaWidth;
LW2     := FFontInteiro.MeasureText(LInteiro);
LW3     := FFontFracao .MeasureText(LFracao);
LTotalW := LW1 + LW2 + LW3;

{ 2. C�lculo do X inicial baseado no Alinhamento }
Case FHorzAlign Of
   TTextAlign.Leading : LX := 0;
   TTextAlign.Center  : LX := (PropWidth - LTotalW) / 2;
   TTextAlign.Trailing: LX := PropWidth - LTotalW;
   End;

{ 3. Uso das M�tricas Cacheadas para Alinhamento Vertical }
LGlyphH := -FMetricsInteiro.Ascent + FMetricsInteiro.Descent;
Case FVertAlign Of
   TTextAlign.Leading : LY2 := -FMetricsInteiro.Ascent;
   TTextAlign.Center  : LY2 := (PropHeight + LGlyphH) / 2 - FMetricsInteiro.Descent;
   TTextAlign.Trailing: LY2 := PropHeight - FMetricsInteiro.Descent;
   End;

{ 4. Baselines Combinadas: Moeda na base, centavos no topo }
LY1 := LY2;
LY3 := LY2 + FMetricsInteiro.Ascent - FMetricsFracao.Ascent * 1.22;
{ 4. Renderiza��o Multi-Draw }
{ a) Moeda }
aCanvas.DrawSimpleText(FCurrency + ' ', LX, LY1, FFontMoeda, FTextPaint);
LX := LX + LW1;

{ b) Inteiro }
aCanvas.DrawSimpleText(LInteiro, LX, LY2, FFontInteiro, FTextPaint);
LX := LX + LW2;

{ c) Fra��o + Sublinhado }
aCanvas.DrawSimpleText(LFracao, LX, LY3, FFontFracao, FTextPaint);

{ Desenho manual do sublinhado na fra��o (2 pixels abaixo da baseline da fra��o) }
FTextPaint.StrokeWidth := 1;
aCanvas.DrawLine(LX + 2, LY3 + 2, LX + LW3, LY3 + 2, FTextPaint);
End;
//
Function TNeoDataCardFieldPrice.Currency(Const aValue : String) : TNeoDataCardFieldPrice;
Begin
Result       := Self;
PropCurrency := aValue;
End;

Function TNeoDataCardFieldPrice.Background : TNeoDataCardFieldBackground<TNeoDataCardFieldPrice>;
Begin
Result := TNeoDataCardFieldBackground<TNeoDataCardFieldPrice>.Create(Self);
End;

Function TNeoDataCardFieldPrice.Border : TNeoDataCardFieldBorder<TNeoDataCardFieldPrice>;
Begin
Result := TNeoDataCardFieldBorder<TNeoDataCardFieldPrice>.Create(Self);
End;

Function TNeoDataCardFieldPrice.Bg(Const aValue : TAlphaColor) : TNeoDataCardFieldPrice;
Begin
SetFieldBgColor(aValue);
Result := Self;
End;

Function TNeoDataCardFieldPrice.Radius(Const aValue : Single) : TNeoDataCardFieldPrice;
Begin
SetFieldRadius(aValue, aValue, aValue, aValue);
NotifyChrome;
Result := Self;
End;

Function TNeoDataCardFieldPrice.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoDataCardFieldPrice;
Begin
SetFieldRadius(aTL, aTR, aBR, aBL);
NotifyChrome;
Result := Self;
End;

Function TNeoDataCardFieldPrice.Done                                                 : TNeoDataCard;           Begin Result := PropCard; End;
Function TNeoDataCardFieldPrice.Constant                                                 : TNeoDataCardFieldPrice; Begin Result := TNeoDataCardFieldPrice(Inherited Constant); End;
Function TNeoDataCardFieldPrice.Constant(Const aValue : String)                          : TNeoDataCardFieldPrice; Begin Result := TNeoDataCardFieldPrice(Inherited Constant(aValue)); End;
Function TNeoDataCardFieldPrice.Caption(Const aValue : String)                           : TNeoDataCardFieldPrice; Begin Result := TNeoDataCardFieldPrice(Inherited Caption(aValue)); End;
Function TNeoDataCardFieldPrice.AutoWidth(Const aValue : Boolean)                         : TNeoDataCardFieldPrice; Begin Result := TNeoDataCardFieldPrice(Inherited AutoWidth(aValue)); End;
Function TNeoDataCardFieldPrice.Name(Const aValue : String)                          : TNeoDataCardFieldPrice; Begin Result := TNeoDataCardFieldPrice(Inherited Name(aValue)); End;
Function TNeoDataCardFieldPrice.Align : TNeoAlignPicker<TNeoDataCardFieldPrice>;
Begin
Result := TNeoAlignPicker<TNeoDataCardFieldPrice>.Create(
   Procedure(aValue : TNeoAlign)
   Begin
   Self.SetFieldAlign(aValue);
   End, Self);
End;
Function TNeoDataCardFieldPrice.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldPrice; Begin Result := TNeoDataCardFieldPrice(Inherited Margins(aLeft, aTop, aRight, aBottom)); End;
Procedure TNeoDataCardFieldPrice.SetPropCurrency(Const aValue : String);
Begin
If FCurrency <> aValue Then
   Begin
   FCurrency := aValue;
   CleanCaches;
   End;
End;

{ TNeoDataCardFieldIcon }

Constructor TNeoDataCardFieldIcon.Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup);
Begin
Inherited Create(aCard, aOwnerGroup);
FIconDef           := TNeoIconDefinitions.Create(Nil);
FIconDef.PropColor := NeoTheme.ActiveRole(TNeoRole.nrPrimary).Icons.Standard.Fill;
End;

Destructor TNeoDataCardFieldIcon.Destroy;
Begin
FIconDef.Free;
Inherited Destroy;
End;

Function TNeoDataCardFieldIcon.Done : TNeoDataCard;
Begin
Result := PropCard;
End;

Function TNeoDataCardFieldIcon.Background : TNeoDataCardFieldBackground<TNeoDataCardFieldIcon>;
Begin
Result := TNeoDataCardFieldBackground<TNeoDataCardFieldIcon>.Create(Self);
End;

Function TNeoDataCardFieldIcon.Border : TNeoDataCardFieldBorder<TNeoDataCardFieldIcon>;
Begin
Result := TNeoDataCardFieldBorder<TNeoDataCardFieldIcon>.Create(Self);
End;

Function TNeoDataCardFieldIcon.Icon : TNeoIconDefBuilder<TNeoDataCardFieldIcon>;
Begin
Result := TNeoIconDefBuilder<TNeoDataCardFieldIcon>.Create(Self, FIconDef);
End;

Function TNeoDataCardFieldIcon.Name   (Const aValue                       : String)       : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited Name(aValue)); End;
Function TNeoDataCardFieldIcon.Margins(Const aLeft, aTop, aRight, aBottom : Single)       : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited Margins(aLeft, aTop, aRight, aBottom)); End;
Function TNeoDataCardFieldIcon.Margins(Const aValue                       : Single)       : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited Margins(aValue, aValue, aValue, aValue)); End;
Function TNeoDataCardFieldIcon.Align : TNeoAlignPicker<TNeoDataCardFieldIcon>;
Begin
Result := TNeoAlignPicker<TNeoDataCardFieldIcon>.Create(
   Procedure(aValue : TNeoAlign)
   Begin
   Self.SetFieldAlign(aValue);
   End, Self);
End;
Function TNeoDataCardFieldIcon.Width  (Const aValue                       : Single)                       : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited Width(aValue));  End;
Function TNeoDataCardFieldIcon.Height (Const aValue                       : Single)                       : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited Height(aValue)); End;

Function TNeoDataCardFieldIcon.ClickOpen (Const aName : String)        : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited ClickOpen(aName));  End;
Function TNeoDataCardFieldIcon.ClickOpen (aFrame : INeoFrame)          : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited ClickOpen(aFrame)); End;
Function TNeoDataCardFieldIcon.ClickOpen (aClass : TNeoFrameClass)     : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited ClickOpen(aClass)); End;
Function TNeoDataCardFieldIcon.ClickClose(Const aName : String)        : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited ClickClose(aName)); End;
Function TNeoDataCardFieldIcon.ClickClose(aFrame : INeoFrame)          : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited ClickClose(aFrame)); End;
Function TNeoDataCardFieldIcon.ClickClose(aClass : TNeoFrameClass)     : TNeoDataCardFieldIcon; Begin Result := TNeoDataCardFieldIcon(Inherited ClickClose(aClass)); End;

Procedure TNeoDataCardFieldIcon.ApplyConstValue(Const aValue : String);
Begin
FIconDef.PropName := aValue;
End;

Function TNeoDataCardFieldIcon.ConstRenderValue : String;
Begin
Result := FIconDef.PropName;
End;

Function TNeoDataCardFieldIcon.Constant : TNeoDataCardFieldIcon;
Begin
Result := TNeoDataCardFieldIcon(Inherited Constant);
End;

Function TNeoDataCardFieldIcon.Constant(Const aValue : String) : TNeoDataCardFieldIcon;
Begin
Result := TNeoDataCardFieldIcon(Inherited Constant(aValue));
End;

Function TNeoDataCardFieldIcon.GetValue: String;
Begin
Result := FFieldValue;
End;

Procedure TNeoDataCardFieldIcon.RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean);
Var
   LRect : TRectF;
   LName : String;
   LKey  : String;
   LPath : ISkPath;
Begin
If Not PropVisible Then Exit;

If FHasConst Then
   LName := FIconDef.PropName
Else
   Begin
   FFieldValue := aDataValue;
   If aDataValue <> '' Then
      LName := aDataValue
   Else
      LName := FIconDef.PropName;
   End;
If LName = '' Then Exit;

LRect := GetLocalRect;
PaintChrome(aCanvas, LRect);

{ Cache global: hash do SVG + dimens�es + transforma��es do �cone }
LKey := IntToStr(THashBobJenkins.GetHashValue(LName)) + '|' +
   Round(LRect.Width).ToString + 'x' + Round(LRect.Height).ToString + '|' +
   FIconDef.PropName + '|' + Trunc(FIconDef.PropSize * 1000).ToString + '|' +
   Round(FIconDef.PropAngle).ToString + '|' + Ord(FIconDef.PropFlip).ToString;

LPath := TNeoCardRenderCache.GetIconPath(LKey,
   Function : ISkPath
   Var
      LOldName : String;
   Begin
   LOldName := FIconDef.PropName;
   Try
      FIconDef.PropName := LName;
      Result := TNeoCoreIcon.GetAsset(FIconDef, LRect, Nil);
   Finally
      FIconDef.PropName := LOldName;
      End;
   End);

If LPath = Nil Then Exit;

TNeoCoreIcon.DrawIconPath(aCanvas, LPath, FIconDef.PropColor, 1, FIconDef.PropThickness, FIconDef.PropStrokeColor);
End;

{ TNeoDataCardFieldImage }

Constructor TNeoDataCardFieldImage.Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup);
Begin
Inherited Create(aCard, aOwnerGroup);
FImageCache := TDictionary<String, ISkImage>.Create;
FScaleMode  := TNeoImageScaleMode.Fit;
End;

Destructor TNeoDataCardFieldImage.Destroy;
Begin
FImageCache.Free;
Inherited Destroy;
End;

Procedure TNeoDataCardFieldImage.CleanCaches;
Begin
If Assigned(FImageCache) Then FImageCache.Clear;
End;

Function TNeoDataCardFieldImage.Done : TNeoDataCard;
Begin
Result := PropCard;
End;

Function TNeoDataCardFieldImage.Constant : TNeoDataCardFieldImage;
Begin
Result := TNeoDataCardFieldImage(Inherited Constant);
End;

Function TNeoDataCardFieldImage.Constant(Const aValue : String) : TNeoDataCardFieldImage;
Begin
Result := TNeoDataCardFieldImage(Inherited Constant(aValue));
End;

Function TNeoDataCardFieldImage.ScaleMode : TNeoImageScaleModePicker<TNeoDataCardFieldImage>;
Begin
Result := TNeoImageScaleModePicker<TNeoDataCardFieldImage>.Create(
   Procedure(aValue : TNeoImageScaleMode)
   Begin
   FScaleMode := aValue;
   End, Self);
End;

Function TNeoDataCardFieldImage.ScaleStretch : TNeoDataCardFieldImage;
Begin
Result := ScaleMode.Stretch;
End;

Function TNeoDataCardFieldImage.ScaleFit : TNeoDataCardFieldImage;
Begin
Result := ScaleMode.Fit;
End;

Function TNeoDataCardFieldImage.ScaleFill : TNeoDataCardFieldImage;
Begin
Result := ScaleMode.Fill;
End;

Function TNeoDataCardFieldImage.ScaleFillLeading : TNeoDataCardFieldImage;
Begin
Result := ScaleMode.FillLeading;
End;

Function TNeoDataCardFieldImage.ScaleFillTrailing : TNeoDataCardFieldImage;
Begin
Result := ScaleMode.FillTrailing;
End;

Function TNeoDataCardFieldImage.Radius(Const aValue : Single) : TNeoDataCardFieldImage;
Begin
Result := TNeoDataCardFieldImage(Inherited Radius(aValue));
End;

Function TNeoDataCardFieldImage.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoDataCardFieldImage;
Begin
Result := TNeoDataCardFieldImage(Inherited Radius(aTL, aTR, aBR, aBL));
End;

Function TNeoDataCardFieldImage.Name   (Const aValue : String)                       : TNeoDataCardFieldImage; Begin Result := TNeoDataCardFieldImage(Inherited Name(aValue)); End;
Function TNeoDataCardFieldImage.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldImage; Begin Result := TNeoDataCardFieldImage(Inherited Margins(aLeft, aTop, aRight, aBottom)); End;
Function TNeoDataCardFieldImage.Margins(Const aValue : Single)                       : TNeoDataCardFieldImage; Begin Result := TNeoDataCardFieldImage(Inherited Margins(aValue, aValue, aValue, aValue)); End;
Function TNeoDataCardFieldImage.Align : TNeoAlignPicker<TNeoDataCardFieldImage>;
Begin
Result := TNeoAlignPicker<TNeoDataCardFieldImage>.Create(
   Procedure(aValue : TNeoAlign)
   Begin
   Self.SetFieldAlign(aValue);
   End, Self);
End;

Function TNeoDataCardFieldImage.GetValue: String;
Begin
Result := FFieldValue;
End;

Procedure TNeoDataCardFieldImage.ClipImage(Const aCanvas : ISkCanvas);
Var
   LPathBuilder : ISkPathBuilder;
   LPath        : ISkPath;
   LRound       : ISkRoundRect;
   LRadii       : TSkRoundRectRadii;
   LBounds      : TRectF;
   LOval        : TRectF;
   LMaxR, RTL, RTR, RBR, RBL : Single;
Begin
LBounds := GetLocalRect;
If (LBounds.Width <= 0) Or (LBounds.Height <= 0) Then Exit;
If Not HasFieldCornerRadius Then
   Begin
   aCanvas.ClipRect(LBounds, TSkClipOp.Intersect, True);
   Exit;
   End;

LMaxR := Min(LBounds.Width, LBounds.Height) * 0.5;
RTL := Min(FBgRadiusTL, LMaxR);
RTR := Min(FBgRadiusTR, LMaxR);
RBR := Min(FBgRadiusBR, LMaxR);
RBL := Min(FBgRadiusBL, LMaxR);

LPathBuilder := TSkPathBuilder.Create;
{ Mesma elipse do TNeoImage. Round-rect com raio = metade achata a base da foto. }
If (Abs(LBounds.Width - LBounds.Height) <= 1) And
   (RTL >= LMaxR - 0.05) And (RTR >= LMaxR - 0.05) And
   (RBR >= LMaxR - 0.05) And (RBL >= LMaxR - 0.05) Then
   Begin
   LOval := LBounds;
   If Min(LOval.Width, LOval.Height) >= 8 Then
      LOval.Inflate(-0.5, -0.5);
   LPathBuilder.AddOval(LOval);
   End
Else
   Begin
   LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(RTL, RTL);
   LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(RTR, RTR);
   LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(RBR, RBR);
   LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(RBL, RBL);
   LRound := TSkRoundRect.Create(LBounds, LRadii);
   LPathBuilder.AddRoundRect(LRound);
   End;
LPath := LPathBuilder.Detach;
aCanvas.ClipPath(LPath, TSkClipOp.Intersect, True);
End;

Function TNeoDataCardFieldImage.DisplayMaxDim : Integer;
Var
   LScale : Single;
Begin
LScale := 1.0;
If (PropCard <> Nil) And (PropCard.PropScene <> Nil) Then
   LScale := PropCard.PropScene.GetSceneScale;
If LScale < 1.0 Then
   LScale := 1.0;
{ O carimbo rasteriza o campo em escala de tela. A miniatura tem de cobrir
  esses pixels; o teto antigo de 1024 era ampliado no card alto e borrava. }
Result := Ceil(Max(PropWidth, PropHeight) * LScale * 1.25);
If Result < 48 Then
   Result := 48;
If Result > 4096 Then
   Result := 4096;
End;

Function TNeoDataCardFieldImage.MakeDisplayCacheKey(Const aSourceKey : String) : String;
Var
   LScale : Single;
Begin
LScale := 1.0;
If (PropCard <> Nil) And (PropCard.PropScene <> Nil) Then
   LScale := PropCard.PropScene.GetSceneScale;
If LScale < 1.0 Then
   LScale := 1.0;
Result := aSourceKey + '|' + IntToStr(Round(LScale * 100)) + '|' + IntToStr(DisplayMaxDim);
End;

Function TNeoDataCardFieldImage.MakeDisplayImage(Const aSource : ISkImage) : ISkImage;
Var
   LMaxDim  : Integer;
   LW       : Integer;
   LH       : Integer;
   LInfo    : TSkImageInfo;
   LSurface : ISkSurface;
   LDst     : TRectF;
Begin
Result := aSource;
If aSource = Nil Then Exit;

LMaxDim := DisplayMaxDim;

If (aSource.Width <= LMaxDim) And (aSource.Height <= LMaxDim) Then Exit;

If aSource.Width >= aSource.Height Then
   Begin
   LW := LMaxDim;
   LH := Max(1, Round(aSource.Height * (LMaxDim / aSource.Width)));
   End
Else
   Begin
   LH := LMaxDim;
   LW := Max(1, Round(aSource.Width * (LMaxDim / aSource.Height)));
   End;

LInfo := TSkImageInfo.Create(LW, LH, TSkColorType.BGRA8888, TSkAlphaType.Premul);
LSurface := TSkSurface.MakeRaster(LInfo);
If LSurface = Nil Then Exit;

LDst := RectF(0, 0, LW, LH);
LSurface.Canvas.Clear(TAlphaColors.Null);
LSurface.Canvas.DrawImageRect(aSource, RectF(0, 0, aSource.Width, aSource.Height), LDst, TSkSamplingOptions.Medium);
Result := LSurface.MakeImageSnapshot;
End;

Procedure TNeoDataCardFieldImage.CacheDisplayImage(Const aKey : String; Const aSource : ISkImage);
Var
   LDisplay : ISkImage;
   LCacheKey : String;
Begin
If (FImageCache = Nil) Or aKey.IsEmpty Or (aSource = Nil) Then Exit;
LCacheKey := MakeDisplayCacheKey(aKey);
LDisplay := MakeDisplayImage(aSource);
If LDisplay <> Nil Then
   FImageCache.AddOrSetValue(LCacheKey, LDisplay);
End;

Procedure TNeoDataCardFieldImage.PrefetchPath(Const aPath : String);
Var
   LCacheKey : String;
   LMaxDim   : Integer;
   LReady    : ISkImage;
Begin
If aPath.IsEmpty Then Exit;
LMaxDim   := DisplayMaxDim;
LCacheKey := MakeDisplayCacheKey(aPath);
If (FImageCache <> Nil) And FImageCache.ContainsKey(LCacheKey) Then Exit;
LReady := NeoImages.GetImageScaled(aPath, LMaxDim,
   Procedure(aImg : ISkImage)
   Begin
   If (FImageCache <> Nil) And (aImg <> Nil) Then
      Begin
      FImageCache.AddOrSetValue(LCacheKey, aImg);
      PropCard.NotifyImageLoaded(aPath);
      End;
   End);
If (LReady <> Nil) And (FImageCache <> Nil) Then
   FImageCache.AddOrSetValue(LCacheKey, LReady);
End;

Procedure TNeoDataCardFieldImage.RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean);
Var
   LImage    : ISkImage;
   LCacheKey : String;
   LMaxDim   : Integer;
   LBounds   : TRectF;
   LSrcRect  : TRectF;
   LDstRect  : TRectF;
   LRatioS   : Single;
   LRatioD   : Single;
   LSize     : TSizeF;
Begin
If FFieldValue <> aDataValue Then
   FFieldValue := aDataValue;
If Not PropVisible Or (aDataValue = '') Then Exit;

LCacheKey := MakeDisplayCacheKey(aDataValue);
If Not FImageCache.TryGetValue(LCacheKey, LImage) Then
   Begin
   LMaxDim := DisplayMaxDim;
   LImage := NeoImages.GetImageScaled(aDataValue, LMaxDim,
      Procedure(aImg: ISkImage)
      Begin
      If (FImageCache <> Nil) And (aImg <> Nil) Then
         Begin
         FImageCache.AddOrSetValue(LCacheKey, aImg);
         PropCard.NotifyImageLoaded(aDataValue);
         End;
      End);
   If Assigned(LImage) Then
      FImageCache.AddOrSetValue(LCacheKey, LImage);
   End;

If Not Assigned(LImage) Then Exit;

LBounds  := GetLocalRect;
LSrcRect := RectF(0, 0, LImage.Width, LImage.Height);
LDstRect := LBounds;

Case FScaleMode Of
   TNeoImageScaleMode.Stretch: ;

   TNeoImageScaleMode.Fit:
      Begin
      LRatioS := LImage.Width / LImage.Height;
      LRatioD := LBounds.Width / LBounds.Height;
      If LRatioS > LRatioD Then
         Begin
         LSize.cx := LBounds.Width;
         LSize.cy := LBounds.Width / LRatioS;
         End
      Else
         Begin
         LSize.cy := LBounds.Height;
         LSize.cx := LBounds.Height * LRatioS;
         End;
      LDstRect := RectF(0, 0, LSize.cx, LSize.cy).CenterAt(LBounds);
      End;

   TNeoImageScaleMode.Fill, TNeoImageScaleMode.FillLeading, TNeoImageScaleMode.FillTrailing:
      Begin
      LRatioS := LImage.Width / LImage.Height;
      LRatioD := LBounds.Width / LBounds.Height;
      If LRatioS > LRatioD Then
         Begin
         LSize.cy := LBounds.Height;
         LSize.cx := LBounds.Height * LRatioS;
         End
      Else
         Begin
         LSize.cx := LBounds.Width;
         LSize.cy := LBounds.Width / LRatioS;
         End;

      If FScaleMode = TNeoImageScaleMode.FillLeading Then
         LDstRect := RectF(LBounds.Left, LBounds.Top, LBounds.Left + LSize.cx, LBounds.Top + LSize.cy)
      Else If FScaleMode = TNeoImageScaleMode.FillTrailing Then
         LDstRect := RectF(LBounds.Right - LSize.cx, LBounds.Bottom - LSize.cy, LBounds.Right, LBounds.Bottom)
      Else
         LDstRect := RectF(0, 0, LSize.cx, LSize.cy).CenterAt(LBounds);
      End;
   End;

aCanvas.Save;
Try
   ClipImage(aCanvas);
   aCanvas.DrawImageRect(LImage, LSrcRect, LDstRect, TSkSamplingOptions.Low);
Finally
   aCanvas.Restore;
   End;
End;

{ TNeoDataCardFieldValue }

Constructor TNeoDataCardFieldValue.Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup);
Begin
Inherited Create(aCard, aOwnerGroup);
End;

Function TNeoDataCardFieldValue.GetValue: String;
Begin
Result := FFieldValue;
End;

Procedure TNeoDataCardFieldValue.RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean);
Begin
FFieldValue := aDataValue;
{ Non-visual Field - O valor fica disponivel no record do item ou ele propaga se for OnSetValue. 
  Como se trata de um campo cego, o Render passar� por ele sem nada fazer, mas podemos disparar o OnSetValue se ele estivesse assinado pra notificar algo externo, se o List usar pra calculo. }
End;

Function TNeoDataCardFieldValue.Done : TNeoDataCard;
Begin
Result := PropCard;
End;

Function TNeoDataCardFieldValue.Constant : TNeoDataCardFieldValue;
Begin
Result := TNeoDataCardFieldValue(Inherited Constant);
End;

Function TNeoDataCardFieldValue.Constant(Const aValue : String) : TNeoDataCardFieldValue;
Begin
Result := TNeoDataCardFieldValue(Inherited Constant(aValue));
End;

Function TNeoDataCardFieldValue.Name(Const aValue : String) : TNeoDataCardFieldValue;
Begin
Result := TNeoDataCardFieldValue(Inherited Name(aValue));
End;

{ TNeoDataCardFieldButton }

Constructor TNeoDataCardFieldButton.Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup);
Begin
Inherited Create(aCard, aOwnerGroup);
FRippleRad             := 0;
FRippleAlpha           := 0;
FRippleItemIndex       := -1;
FRippleAniID           := -1;
FLastKey               := '';
FIconDef               := TNeoIconDefinitions.Create(Nil);
FIconDef.OnChanged     := IconChanged;
FIconDef.PropColor     := TAlphaColors.Null;
FTextDef               := TNeoTextDefinitions.Create(Nil);
FTextDef.OnChanged     := TextChanged;
FTextDef.PropFontColor := TAlphaColors.Null;
FTextAlign             := TNeoButtonAlignText.Right;
FSpacing               := 8;
FButtonRole            := TNeoRole.nrPrimary;
FBackgroundRole        := TNeoRole.nrPrimary;
FTextRole              := TNeoRole.nrPrimary;
FBgColor               := TAlphaColors.Null;
FBgPaint               := TSkPaint.Create;
FBgPaint.AntiAlias     := True;
FTextPaint             := TSkPaint.Create;
FTextPaint.AntiAlias   := True;
FTextFont              := TSkFont.Create;
FRipplePaint           := TSkPaint.Create;
FRipplePaint.AntiAlias := True;
End;

Destructor TNeoDataCardFieldButton.Destroy;
Begin
If FRippleAniID <> 0 Then TNeoAnimator.CancelAnimation(FRippleAniID);
FIconDef.Free;
FTextDef.Free;
FBgPaint     := Nil;
FTextPaint   := Nil;
FTextFont    := Nil;
FRipplePaint := Nil;
Inherited Destroy;
End;

Function TNeoDataCardFieldButton.GetValue: String;
Begin
Result := FFieldValue;
End;

Procedure TNeoDataCardFieldButton.IconChanged(Sender : TObject);
Begin
FIconPath := TNeoCoreIcon.GetIconPath(FIconDef.PropName);
FLastKey  := '';   { For�a redesenho na pr�xima pintura }
End;

Procedure TNeoDataCardFieldButton.TextChanged(Sender : TObject);
Begin
FLastKey := '';
End;

Procedure TNeoDataCardFieldButton.RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean);
Var
   LRect      : TRectF;
   LBgCol     : TAlphaColor;
   LTxtCol    : TAlphaColor;
   LIcoCol    : TAlphaColor;
   LColor     : TAlphaColor;
   LIconRect  : TRectF;
   LIconSize  : Single;
   LCenterX   : Single;
   LCenterY   : Single;
   LMargin    : Single;
   LKey       : String;
   LIsPressed : Boolean;
   LText      : String;
   LTextWidth : Single;
   LX, LY     : Single;
   LMetrics   : TSkFontMetrics;
   LGlyphH    : Single;
Begin
LX := 0;
LY := 0;
FFieldValue := aDataValue;
If Not PropVisible Then Exit;

LRect      := GetLocalRect;
LIsPressed := (PropCard.FPressedFieldName = PropName);

{ Verifica somente se o nome do ícone mudou — sem SysUtils.Format a cada render }
If FIconDef.PropName <> FLastKey Then
   Begin
   FLastKey := FIconDef.PropName;
   If FLastKey = '' Then
      FIconPath := Nil
   Else
      FIconPath := TNeoCoreIcon.GetIconPath(FLastKey);
   End;

{ 1. Cores baseadas no tema }
LBgCol  := FBgColor;
LTxtCol := NeoTheme.ActiveRole(FTextRole).Typography.Body.Color;
If LBgCol = TAlphaColors.Null Then
   LBgCol := NeoTheme.ActiveRole(FBackgroundRole).Panels.Primary.Background.Color;

If FTextDef.PropFontColor <> TAlphaColors.Null Then LTxtCol := FTextDef.PropFontColor;
LIcoCol := FIconDef.PropColor; If LIcoCol = TAlphaColors.Null Then LIcoCol := LTxtCol;

{ 2. Fundo do bot�o }
aCanvas.Save;
Try
   ApplyFieldClip(aCanvas);

   If LIsPressed Then FBgPaint.Color := TNeoColors.WithAlpha(LBgCol, 200) Else FBgPaint.Color := LBgCol;
   DrawFieldRoundRect(aCanvas, LRect, FBgPaint, NeoTheme.Shapes.RadiusSmall);

{ 3. Posicionamento do �cone e texto }
LIconSize := Min(PropWidth, PropHeight) * 0.5;
LCenterX  := PropWidth  / 2;
LCenterY  := PropHeight / 2;
LMargin   := 12;

If FTextDef.PropText = '' Then
   Begin
   LIconRect := RectF(LCenterX - (LIconSize / 2), LCenterY - (LIconSize / 2), LCenterX + (LIconSize / 2), LCenterY + (LIconSize / 2));
   End
Else If FIconPath = Nil Then
   Begin
   LIconRect := TRectF.Empty;
   End
Else
   Begin
   Case FTextAlign Of
      TNeoButtonAlignText.Right:
         Begin
         LIconRect := RectF(LMargin, LCenterY - (LIconSize / 2), LMargin + LIconSize, LCenterY + (LIconSize / 2));
         End;
      TNeoButtonAlignText.Left:
         Begin
         LIconRect := RectF(PropWidth - LMargin - LIconSize, LCenterY - (LIconSize / 2), PropWidth - LMargin, LCenterY + (LIconSize / 2));
         End;
      TNeoButtonAlignText.Bottom:
         Begin
         LIconRect := RectF(LCenterX - (LIconSize / 2), LMargin, LCenterX + (LIconSize / 2), LMargin + LIconSize);
         End;
      TNeoButtonAlignText.Top:
         Begin
         LIconRect := RectF(LCenterX - (LIconSize / 2), PropHeight - LMargin - LIconSize, LCenterX + (LIconSize / 2), PropHeight - LMargin);
         End;
      End;
   End;

{ 4. Desenha �cone }
If FIconPath <> Nil Then
   Begin
   FIconDef.PropColor := LIcoCol;
   TNeoCoreIcon.DrawIcon(aCanvas, FIconDef, LIconRect, FIconPath, 1.0);
   End;

{ 5. Desenha texto com drawSimpleText }
LText := FTextDef.PropText;
If LText <> '' Then
   Begin
   FTextPaint.Color := LTxtCol;
   If FTextDef.PropFontSize > 0 Then
      FTextFont.Size := FTextDef.PropFontSize
   Else
      FTextFont.Size := 14;
   If (Not FHasFontTypeface) Or (FLastFontWeight <> FTextDef.PropFontWeight) Then
      Begin
      FLastFontWeight    := FTextDef.PropFontWeight;
      FHasFontTypeface   := True;
      FTextFont.Typeface := TNeoCoreControl.CachedTypeface('Inter', TSkFontStyle.Create(FLastFontWeight, TSkFontWidth.Normal, TSkFontSlant.Upright));
      End;
   
   { Calcula m�tricas para centralizar no espa�o restante }
   FTextFont.GetMetrics(LMetrics);
   LGlyphH    := -LMetrics.Ascent + LMetrics.Descent;
   LTextWidth := FTextFont.MeasureText(LText);
   
   { Centraliza��o b�sica dentro do bot�o (ajustada pelo alinhamento do �cone) }
   If FIconPath = Nil Then
      Begin
      LX := (PropWidth  - LTextWidth) / 2;
      LY := (PropHeight + LGlyphH)    / 2 - LMetrics.Descent;
      End
   Else
      Begin
      Case FTextAlign Of
         TNeoButtonAlignText.Right:
            Begin
            LX := LIconRect.Right + FSpacing + (PropWidth - LIconRect.Right - FSpacing - LMargin - LTextWidth) / 2;
            LY := (PropHeight + LGlyphH) / 2 - LMetrics.Descent;
            End;
         TNeoButtonAlignText.Left:
            Begin
            LX := LMargin + (LIconRect.Left - FSpacing - LMargin - LTextWidth) / 2;
            LY := (PropHeight + LGlyphH) / 2 - LMetrics.Descent;
            End;
         TNeoButtonAlignText.Bottom:
            Begin
            LX := (PropWidth - LTextWidth) / 2;
            LY := LIconRect.Bottom + FSpacing + (PropHeight - LIconRect.Bottom - FSpacing - LMargin + LGlyphH) / 2 - LMetrics.Descent;
            End;
         TNeoButtonAlignText.Top:
            Begin
            LX := (PropWidth - LTextWidth) / 2;
            LY := LMargin + (LIconRect.Top - FSpacing - LMargin + LGlyphH) / 2 - LMetrics.Descent;
            End;
         End;
      End;
      
   aCanvas.DrawSimpleText(LText, LX, LY, FTextFont, FTextPaint);
   End;

   { 6. Ripple � Padr�o do Framework }
   If (FRippleItemIndex = aItemIndex) And (FRippleAlpha > 0) And (FRippleRad > 0) Then
      Begin
      If NeoTheme.Mode = TNeoThemeMode.tmDark Then
         LColor := TAlphaColors.White
      Else
         LColor := TAlphaColors.Black;

      LColor             := (LColor And $00FFFFFF) Or (Round(FRippleAlpha * 255) Shl 24);
      FRipplePaint.Color := LColor;
      aCanvas.DrawCircle(FRippleX, FRippleY, FRippleRad, FRipplePaint);
      End;
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoDataCardFieldButton.ClickAt(Const aX, aY : Single) : Boolean;
Begin
Result := False;
If (aX >= PropX) And (aX <= PropX + PropWidth) And (aY >= PropY) And (aY <= PropY + PropHeight) Then
   Begin
   DoRipple(aX - PropX, aY - PropY);
   Click;
   Result := True;
   End;
End;

Procedure TNeoDataCardFieldButton.DoRipple(Const aX, aY : Single);
Var
   LMaxRad : Single;
Begin
If FRippleAniID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FRippleAniID);
   FRippleAniID := 0;
   End;

FRippleX         := aX;
FRippleY         := aY;
FRippleAlpha     := 0.4;
LMaxRad          := Sqrt(Sqr(PropWidth) + Sqr(PropHeight));
FRippleRad       := 0;
FRippleItemIndex := PropCard.PropItemIndex;

FRippleAniID := TNeoAnimator.Setup
   .StartFrom  (Single(0))
   .FinishAt   (LMaxRad)
   .Duration   (0.4)
   .AnimateFloat(
      Procedure(aIt : Integer; aVal : Single)
      Begin
      FRippleRad   := aVal;
      FRippleAlpha := 0.4 * (1 - (aVal / LMaxRad));
      PropCard.InvalidateControl;
      End)
   .OnFinish(
      Procedure
      Begin
      FRippleAlpha := 0;
      FRippleAniID := 0;
      PropCard.InvalidateControl;
      End)
   .Start;
End;

Function TNeoDataCardFieldButton.Icon : TNeoIconDefBuilder<TNeoDataCardFieldButton>;
Begin
Result := TNeoIconDefBuilder<TNeoDataCardFieldButton>.Create(Self, FIconDef);
End;

Function TNeoDataCardFieldButton.Text : TNeoTextDefBuilder<TNeoDataCardFieldButton>;
Begin
Result := TNeoTextDefBuilder<TNeoDataCardFieldButton>.Create(Self, FTextDef);
End;

Function TNeoDataCardFieldButton.IconName (Const aValue : String)              : TNeoDataCardFieldButton; Begin FIconDef.PropName := aValue; FLastKey := ''; Result := Self; End;
Function TNeoDataCardFieldButton.Caption  (Const aValue : String)              : TNeoDataCardFieldButton; Begin If FTextDef.PropText <> aValue Then Begin FTextDef.PropText := aValue; FLastKey := ''; End; Result := Self; End;
Procedure TNeoDataCardFieldButton.ApplyConstValue(Const aValue : String);
Begin
FTextDef.PropText := aValue;
FLastKey := '';
End;
Function TNeoDataCardFieldButton.Spacing  (Const aValue : Single)              : TNeoDataCardFieldButton; Begin If FSpacing           <> aValue Then Begin FSpacing           := aValue; FLastKey := ''; End; Result := Self; End;
Function TNeoDataCardFieldButton.TextAlign : TNeoBtnTextAlignPicker<TNeoDataCardFieldButton>;
Begin
Result := TNeoBtnTextAlignPicker<TNeoDataCardFieldButton>.Create(
   Procedure(aValue : TNeoButtonAlignText)
   Begin
   If FTextAlign <> aValue Then
      Begin
      FTextAlign := aValue;
      FLastKey   := '';
      End;
   End, Self);
End;

Function TNeoDataCardFieldButton.ThemeRole : TNeoRolePicker<TNeoDataCardFieldButton>;
Begin
Result := TNeoRolePicker<TNeoDataCardFieldButton>.Create(
   Procedure(aValue : TNeoRole)
   Begin
   If FButtonRole <> aValue Then
      Begin
      FButtonRole     := aValue;
      FBackgroundRole := aValue;
      FTextRole       := aValue;
      FLastKey        := '';
      End;
   End, Self);
End;

Function TNeoDataCardFieldButton.Role : TNeoDataCardFieldButtonRoleBuilder;
Begin
Result := TNeoDataCardFieldButtonRoleBuilder.Create(Self);
End;

{ TNeoDataCardFieldButtonRoleBuilder }

Constructor TNeoDataCardFieldButtonRoleBuilder.Create(aOwner : TNeoDataCardFieldButton);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoDataCardFieldButtonRoleBuilder.Pick(Const aRole : TNeoRole) : TNeoDataCardFieldButton;
Begin
If FOwner.FButtonRole <> aRole Then
   Begin
   FOwner.FButtonRole     := aRole;
   FOwner.FBackgroundRole := aRole;
   FOwner.FTextRole       := aRole;
   FOwner.FLastKey        := '';
   End;
Result := FOwner;
Free;
End;

Function TNeoDataCardFieldButtonRoleBuilder.Main : TNeoDataCardFieldButton;
Begin
Result := Pick(TNeoRole.nrMain);
End;

Function TNeoDataCardFieldButtonRoleBuilder.Primary : TNeoDataCardFieldButton;
Begin
Result := Pick(TNeoRole.nrPrimary);
End;

Function TNeoDataCardFieldButtonRoleBuilder.Secondary : TNeoDataCardFieldButton;
Begin
Result := Pick(TNeoRole.nrSecondary);
End;

Function TNeoDataCardFieldButtonRoleBuilder.Accent : TNeoDataCardFieldButton;
Begin
Result := Pick(TNeoRole.nrAccent);
End;
Function TNeoDataCardFieldButton.Bg(Const aValue : TAlphaColor)                : TNeoDataCardFieldButton; Begin If FBgColor <> aValue Then Begin FBgColor := aValue; FLastKey := ''; End; Result := Self; End;
Function TNeoDataCardFieldButton.Radius(Const aValue : Single)           : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited Radius(aValue)); End;
Function TNeoDataCardFieldButton.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited Radius(aTL, aTR, aBR, aBL)); End;
Function TNeoDataCardFieldButton.Done                                          : TNeoDataCard;            Begin Result := PropCard; End;
Function TNeoDataCardFieldButton.Constant                                         : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited Constant); End;
Function TNeoDataCardFieldButton.Constant(Const aValue : String)                  : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited Constant(aValue)); End;

Function TNeoDataCardFieldButton.Align : TNeoAlignPicker<TNeoDataCardFieldButton>;
Begin
Result := TNeoAlignPicker<TNeoDataCardFieldButton>.Create(
   Procedure(aValue : TNeoAlign)
   Begin
   Self.SetFieldAlign(aValue);
   End, Self);
End;
Function TNeoDataCardFieldButton.Name   (Const aValue : String)                       : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited Name(aValue));   End;
Function TNeoDataCardFieldButton.Width  (Const aValue : Single)                       : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited Width(aValue));  End;
Function TNeoDataCardFieldButton.Height (Const aValue : Single)                       : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited Height(aValue)); End;
Function TNeoDataCardFieldButton.Pos    (Const aX, aY : Single)                       : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited Pos(aX, aY));    End;
Function TNeoDataCardFieldButton.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited Margins(aLeft, aTop, aRight, aBottom)); End;

Function TNeoDataCardFieldButton.ClickOpen (Const aName : String)        : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited ClickOpen(aName));  End;
Function TNeoDataCardFieldButton.ClickOpen (aFrame : INeoFrame)          : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited ClickOpen(aFrame)); End;
Function TNeoDataCardFieldButton.ClickOpen (aClass : TNeoFrameClass)     : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited ClickOpen(aClass)); End;
Function TNeoDataCardFieldButton.ClickClose(Const aName : String)        : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited ClickClose(aName)); End;
Function TNeoDataCardFieldButton.ClickClose(aFrame : INeoFrame)          : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited ClickClose(aFrame)); End;
Function TNeoDataCardFieldButton.ClickClose(aClass : TNeoFrameClass)     : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(Inherited ClickClose(aClass)); End;

{ TNeoDataCardFieldGroup }

Constructor TNeoDataCardFieldGroup.Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup);
Begin
Inherited Create(aCard, aOwnerGroup);
ClipChildren(True);
HitTest(False);
End;

Function TNeoDataCardFieldGroup.IsDataField : Boolean;
Begin
Result := False;
End;

Function TNeoDataCardFieldGroup.GetValue : String;
Begin
Result := '';
End;

Function TNeoDataCardFieldGroup.GetHeightForWidth(Const aWidth : Single) : Single;
Var
   LC     : TNeoCoreControl;
   LMaxY  : Single;
   LW     : Single;
Begin
If PropHeight > 0 Then
   Exit(PropHeight);
LW    := aWidth;
If PropWidth > 0 Then
   LW := PropWidth;
LMaxY := 0;
ForceAlign;
For LC In GetChildren Do
   Begin
   If Not LC.PropVisible Then Continue;
   If LC Is TNeoDataCardField Then
      LMaxY := Max(LMaxY, LC.PropY + TNeoDataCardField(LC).GetHeightForWidth(LW))
   Else
      LMaxY := Max(LMaxY, LC.PropY + LC.PropHeight);
   End;
Result := LMaxY + PropMargins.Bottom;
End;

Function TNeoDataCardFieldGroup.ClickAt(Const aX, aY : Single) : Boolean;
Var
   Li      : Integer;
   LC      : TNeoCoreControl;
   LLocalX : Single;
   LLocalY : Single;
Begin
Result := False;
If (aX < PropX) Or (aY < PropY) Or (aX > PropX + PropWidth) Or (aY > PropY + PropHeight) Then
   Exit;
LLocalX := aX - PropX;
LLocalY := aY - PropY;
For Li := GetChildren.Count - 1 Downto 0 Do
   Begin
   LC := GetChildren[Li];
   If LC Is TNeoDataCardFieldGroup Then
      Begin
      If TNeoDataCardFieldGroup(LC).ClickAt(LLocalX, LLocalY) Then
         Exit(True);
      End
   Else If LC Is TNeoDataCardField Then
      If TNeoDataCardField(LC).ClickAt(LLocalX, LLocalY) Then
         Exit(True);
   End;
End;

Procedure TNeoDataCardFieldGroup.RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean);
Begin
{ Conteúdo renderizado por TNeoDataCard.RenderContainerFields }
End;

Function TNeoDataCardFieldGroup.Done : TNeoDataCard;
Begin
Result := FCard;
End;

Function TNeoDataCardFieldGroup.DoneGroup : TNeoDataCardFieldGroup;
Begin
Result := FOwnerGroup;
End;

Function TNeoDataCardFieldGroup.Name(Const aValue : String) : TNeoDataCardFieldGroup;
Begin
Result := TNeoDataCardFieldGroup(Inherited Name(aValue));
End;

Function TNeoDataCardFieldGroup.Align : TNeoAlignPicker<TNeoDataCardFieldGroup>;
Begin
Result := TNeoAlignPicker<TNeoDataCardFieldGroup>.Create(
   Procedure(aValue : TNeoAlign)
   Begin
   Self.SetFieldAlign(aValue);
   End, Self);
End;

Function TNeoDataCardFieldGroup.Width(Const aValue : Single) : TNeoDataCardFieldGroup;
Begin
Result := TNeoDataCardFieldGroup(Inherited Width(aValue));
End;

Function TNeoDataCardFieldGroup.Height(Const aValue : Single) : TNeoDataCardFieldGroup;
Begin
Result := TNeoDataCardFieldGroup(Inherited Height(aValue));
End;

Function TNeoDataCardFieldGroup.Pos(Const aX, aY : Single) : TNeoDataCardFieldGroup;
Begin
Result := TNeoDataCardFieldGroup(Inherited Pos(aX, aY));
End;

Function TNeoDataCardFieldGroup.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardFieldGroup;
Begin
Result := TNeoDataCardFieldGroup(Inherited Margins(aLeft, aTop, aRight, aBottom));
End;

Function TNeoDataCardFieldGroup.Visible(Const aValue : Boolean) : TNeoDataCardFieldGroup;
Begin
Result := TNeoDataCardFieldGroup(Inherited Visible(aValue));
End;

Function TNeoDataCardFieldGroup.AddField(Const aType : TNeoFieldType; Const aName : String) : TNeoDataCardField;
Begin
Case aType Of
   TNeoFieldType.ftNumeric, TNeoFieldType.ftString: Result := TNeoDataCardFieldText  .Create(FCard, Self).Name(aName);
   TNeoFieldType.ftPrice:             Result := TNeoDataCardFieldPrice .Create(FCard, Self).Name(aName);
   TNeoFieldType.ftIcon:              Result := TNeoDataCardFieldIcon  .Create(FCard, Self).Name(aName);
   TNeoFieldType.ftImage:             Result := TNeoDataCardFieldImage .Create(FCard, Self).Name(aName);
   TNeoFieldType.ftValue:             Result := TNeoDataCardFieldValue .Create(FCard, Self).Name(aName);
   TNeoFieldType.ftButton:            Result := TNeoDataCardFieldButton.Create(FCard, Self).Name(aName);
   TNeoFieldType.ftRating:            Result := TNeoDataCardFieldRating.Create(FCard, Self).Name(aName);
   Else Result := Nil;
   End;
If FCard <> Nil Then
   Begin
   FCard.MarkLayoutDirty;
   FCard.Invalidate(FCard);
   End;
End;

Function TNeoDataCardFieldGroup.AddFieldGroup(Const aName : String) : TNeoDataCardFieldGroup;
Begin
Result := TNeoDataCardFieldGroup.Create(FCard, Self).Name(aName);
If FCard <> Nil Then
   Begin
   FCard.MarkLayoutDirty;
   FCard.Invalidate(FCard);
   End;
End;

Function TNeoDataCardFieldGroup.AddFieldText(Const aName : String) : TNeoDataCardFieldText;
Begin
Result := TNeoDataCardFieldText(AddField(TNeoFieldType.ftString, aName));
End;

Function TNeoDataCardFieldGroup.AddFieldPrice(Const aName : String) : TNeoDataCardFieldPrice;
Begin
Result := TNeoDataCardFieldPrice(AddField(TNeoFieldType.ftPrice, aName));
End;

Function TNeoDataCardFieldGroup.AddFieldIcon(Const aName : String) : TNeoDataCardFieldIcon;
Begin
Result := TNeoDataCardFieldIcon(AddField(TNeoFieldType.ftIcon, aName));
End;

Function TNeoDataCardFieldGroup.AddFieldImage(Const aName : String) : TNeoDataCardFieldImage;
Begin
Result := TNeoDataCardFieldImage(AddField(TNeoFieldType.ftImage, aName));
End;

Function TNeoDataCardFieldGroup.AddFieldValue(Const aName : String) : TNeoDataCardFieldValue;
Begin
Result := TNeoDataCardFieldValue(AddField(TNeoFieldType.ftValue, aName));
End;

Function TNeoDataCardFieldGroup.AddRatingField(Const aName : String) : TNeoDataCardFieldRating;
Begin
Result := TNeoDataCardFieldRating(AddField(TNeoFieldType.ftRating, aName));
End;

Function ParseRatingValue(Const aValue : String) : Single;
Var
   LText : String;
   LVal  : Double;
   LFmt  : TFormatSettings;
Begin
LText := Trim(aValue);
LText := StringReplace(LText, ',', '.', [rfReplaceAll]);
LFmt := TFormatSettings.Invariant;
If TryStrToFloat(LText, LVal, LFmt) Then
   Result := LVal
Else
   Result := 0;
End;

Constructor TNeoDataCardFieldRating.Create(aCard : TNeoDataCard; aOwnerGroup : TNeoDataCardFieldGroup);
Begin
Inherited Create(aCard, aOwnerGroup);
FStars := TNeoRating.Create;
FStars.OnChanged :=
   Procedure
   Begin
   If FCard <> Nil Then
      FCard.Invalidate(FCard);
   End;
End;

Destructor TNeoDataCardFieldRating.Destroy;
Begin
FStars.Free;
Inherited;
End;

Function TNeoDataCardFieldRating.GetValue: String;
Begin
Result := FFieldValue;
End;

Function TNeoDataCardFieldRating.Rating: TNeoRatingStyleBuilder<TNeoDataCardFieldRating>;
Begin
Result := TNeoRatingStyleBuilder<TNeoDataCardFieldRating>.Create(FStars, Self);
End;

Procedure TNeoDataCardFieldRating.RenderField(Const aCanvas : ISkCanvas; Const aDataValue: String; Const aItemIndex: Integer; Const aIsSelected, aIsPressed: Boolean);
Begin
If Not PropVisible Then Exit;
FFieldValue := aDataValue;
FStars.PutRate(ParseRatingValue(aDataValue));
FStars.DrawStars(aCanvas, GetLocalRect);
End;

Function TNeoDataCardFieldGroup.AddFieldButton(Const aName : String) : TNeoDataCardFieldButton;
Begin
Result := TNeoDataCardFieldButton(AddField(TNeoFieldType.ftButton, aName));
End;

{ TNeoDataCard }

Constructor TNeoDataCard.Create;
Begin
Inherited Create;
FColumns         := 1;
FLines           := 1;
FCardType        := TNeoDataCardType.ctData;
FSelected         := False;
FSelectable       := True;
FItemLayoutIndex  := -1;
FHasDynamicHeight := -1;
FDesignHeight     := 100;

ApplyTheme;

{ Configura��o Padr�o do Card }
PropBgColor   := $FFFFFFFF;
SetRole(TNeoRole.nrPrimary);
ApplyState(TNeoElevation.evFloating);
PropWidth     := 300;
PropHeight    := 100;
FSelectColor  := TAlphaColors.Null;
FItemIndex    := -1;
FItemContext  := TNeoDataItemRecord.NilItem;
FPressedFieldName  := '';
FCardLeft     := Nil;
FCardRight    := Nil;

{ Configura��o de Sombra Padr�o (Desativada para dar controle total ao Painter) }
SetLength(FShadows, 0);
FBgPaint := TSkPaint.Create;
FBgPaint.AntiAlias := True;
FShimmerPaint := TSkPaint.Create;
FShimmerPaint.AntiAlias := True;
End;

Destructor TNeoDataCard.Destroy;
Begin
If FPlaceholderAni <> Nil Then
   Begin
   TNeoAnimator.FreeAnimation(FPlaceholderAni.PropID);
   FPlaceholderAni := Nil;
   End;
If Assigned(FCardLeft)  Then Begin FCardLeft.Free;  FCardLeft  := Nil; End;
If Assigned(FCardRight) Then Begin FCardRight.Free; FCardRight := Nil; End;
FreeAndNil(FFieldNameMap);
Inherited Destroy;
End;

Procedure TNeoDataCard.ApplyDefaultColors;
Var
   I : Integer;
Begin
Inherited ApplyDefaultColors;
FBgColor := $FFFFFFFF;
{ Reset dos campos }
For I := 0 To GetChildren.Count - 1 Do
   Begin
   If (GetChildren[I] Is TNeoDataCardFieldText) And
      (Not TNeoDataCardFieldText(GetChildren[I]).FThemeColorLocked) Then
      TNeoDataCardFieldText(GetChildren[I]).PropFontColor :=
         NeoTheme.ActiveRole(TNeoDataCardField(GetChildren[I]).FTextRole).Typography.Body.Color;
   End;
End;

Procedure TNeoDataCard.ApplyThemeColors;
Var
   I : Integer;
Begin
Inherited ApplyThemeColors;
If PropUseThemeBackground And (Not FLockFill) Then
   Begin
   Case FCardType Of
      TNeoDataCardType.ctHeader :
         FBgColor := TNeoColors.Blend(PanelSurface.Background.Color, TAlphaColors.Black, 0.05);
      TNeoDataCardType.ctData :
         Begin
         If FSelected Then
            FBgColor := ResolveSelectionFill(PanelSurface.Background.Color)
         Else
            FBgColor := PanelSurface.Background.Color;
         End;
      End;

   { Cores de texto dos campos: mantem a definida no template (nao muda na selecao) }
   For I := 0 To GetChildren.Count - 1 Do
      Begin
      If GetChildren[I] Is TNeoDataCardFieldText Then
         Begin
         If Not TNeoDataCardFieldText(GetChildren[I]).FThemeColorLocked Then
            TNeoDataCardFieldText(GetChildren[I]).PropFontColor :=
               NeoTheme.ActiveRole(TNeoDataCardField(GetChildren[I]).FTextRole).Typography.Body.Color;
         End
      Else If GetChildren[I] Is TNeoDataCardFieldIcon Then
         Begin
         If Not TNeoDataCardFieldIcon(GetChildren[I]).FIconDef.PropThemeColorLocked Then
            TNeoDataCardFieldIcon(GetChildren[I]).FIconDef.PropColor :=
               NeoTheme.ActiveRole(TNeoDataCardField(GetChildren[I]).FIconRole).Icons.Standard.Fill;
         End;
      End;
   End;
InvalidateControl;
End;

Function TNeoDataCard.Role : TNeoRoleBuilder<TNeoDataCard>;
Begin
Result := TNeoRoleBuilder<TNeoDataCard>.Create(Self);
End;

Procedure TNeoDataCard.ClearFields;
Begin
DeleteChildren;
FHasDynamicHeight := -1;
If FFieldNameMap <> Nil Then
   FFieldNameMap.Clear;
MarkLayoutDirty;
MarkDirty;
End;

Function TNeoDataCard.Columns(Const aValue : Integer) : TNeoDataCard;
Begin
Result      := Self;
PropColumns := aValue;
End;

Function TNeoDataCard.Lines(Const aValue : Integer) : TNeoDataCard;
Begin
Result    := Self;
PropLines := Max(1, aValue);
End;

Function TNeoDataCard.CardType : TNeoDataCardTypePicker<TNeoDataCard>;
Begin
Result := TNeoDataCardTypePicker<TNeoDataCard>.Create(
   Procedure(aValue : TNeoDataCardType)
   Begin
   PropCardType := aValue;
   End, Self);
End;

Function TNeoDataCard.Selected(Const aValue : Boolean) : TNeoDataCard;
Begin
Result       := Self;
PropSelected := aValue;
End;

Function TNeoDataCard.AutoHeight(Const aValue : Boolean) : TNeoDataCard;
Begin
Result := Self;
Inherited AutoHeight(aValue);
End;

Function TNeoDataCard.Height(Const aValue : Single) : TNeoDataCard;
Begin
Result          := Self;
FDesignHeight   := aValue;
PropHeight      := aValue;
MarkLayoutDirty;
End;

Function TNeoDataCard.Margins(Const aValue : Single) : TNeoDataCard;
Begin
Inherited Margins(aValue);
Result := Self;
End;

Function TNeoDataCard.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCard;
Begin
Inherited Margins(aLeft, aTop, aRight, aBottom);
Result := Self;
End;

Function TNeoDataCard.Placeholder(Const aValue : Boolean) : TNeoDataCard;
Begin
Result          := Self;
PropPlaceholder := aValue;
End;

Function TNeoDataCard.SelectColor(Const aValue : TAlphaColor) : TNeoDataCard;
Begin
Result       := Self;
FSelectColor := aValue;
ApplyTheme;
End;

Function TNeoDataCard.Selectable(Const aValue : Boolean) : TNeoDataCard;
Begin
Result      := Self;
FSelectable := aValue;
End;

Function TNeoDataCard.OnCalculate(aProc : TProc<TNeoDataCard>) : TNeoDataCard;
Begin
Result       := Self;
FOnCalculate := aProc;
End;

Function TNeoDataCard.CardLeft(Const aValue : TNeoCoreControl) : TNeoDataCard;
Begin
If Not(aValue Is TNeoDatacard) Then
   raise Exception.Create('Value must be as a TSDataCard');
If FCardLeft <> aValue Then
   Begin
   If Assigned(FCardLeft) Then FCardLeft.Free;
   FCardLeft := aValue As TNeoDataCard;
   If Assigned(FCardLeft) Then FCardLeft.PropVisible := False; { Gerenciado pela lista }
   End;
Result := Self;
End;

Function TNeoDataCard.CardRight(Const aValue : TNeoCoreControl) : TNeoDataCard;
Begin
If Not(aValue Is TNeoDatacard) Then
   raise Exception.Create('Value must be as a TSDataCard');
If FCardRight <> aValue Then
   Begin
   If Assigned(FCardRight) Then FCardRight.Free;
   FCardRight := aValue As TNeoDataCard;
   If Assigned(FCardRight) Then FCardRight.PropVisible := False;
   End;
Result := Self;
End;

Procedure TNeoDataCard.Click;
Begin
//If Selected(Not FSelected) Then ;
End;

Procedure TNeoDataCard.Invalidate(Const aSender : TObject);
Begin
If InStamp Then Exit;
Inherited;
If Assigned(FOnInvalidate) Then FOnInvalidate(aSender);
End;

Procedure TNeoDataCard.NotifyImageLoaded(Const aImagePath : String);
Begin
If Assigned(FOnImageLoaded) Then
   FOnImageLoaded(aImagePath)
Else
   Invalidate(Self);
End;

Function TNeoDataCard.ClickAt(Const aX, aY : Single) : Boolean;
Var
   Li : Integer;
   LC : TNeoCoreControl;
Begin
Result := False;
For Li := GetChildren.Count - 1 Downto 0 Do
   Begin
   LC := GetChildren[Li];
   If LC Is TNeoDataCardField Then
      If TNeoDataCardField(LC).ClickAt(aX, aY) Then
         Exit(True);
   End;
End;

Procedure TNeoDataCard.ForEachDataField(Const aContainer : TNeoCoreControl; Const aProc : TProc<TNeoDataCardField>);
Var
   Li    : Integer;
   LChild : TNeoCoreControl;
Begin
If Not Assigned(aProc) Then Exit;
For Li := 0 To aContainer.GetChildren.Count - 1 Do
   Begin
   LChild := aContainer.GetChildren[Li];
   If LChild Is TNeoDataCardFieldGroup Then
      ForEachDataField(TNeoDataCardFieldGroup(LChild), aProc)
   Else If (LChild Is TNeoDataCardField) And TNeoDataCardField(LChild).IsDataField Then
      aProc(TNeoDataCardField(LChild));
   End;
End;

Function TNeoDataCard.FieldExtentBottom(Const aField : TNeoDataCardField; Const aWidth : Single) : Single;
Var
   LW      : Single;
   LHeight : Single;
Begin
{ Client, Bottom e Contents ocupam o card. A posição deles já é o resultado
  da altura atual; somá-la de novo cresce o item a cada quadro do arraste. }
If aField.PropAlign In [TNeoAlign.Client, TNeoAlign.Bottom, TNeoAlign.MostBottom, TNeoAlign.Contents] Then
   Exit(0);
If aField Is TNeoDataCardFieldGroup Then
   Begin
   LW := aWidth;
   If aField.PropWidth > 0 Then
      LW := aField.PropWidth;
   If aField.PropHeight > 0 Then
      LHeight := aField.PropHeight
   Else
      LHeight := TNeoDataCardFieldGroup(aField).GetHeightForWidth(LW);
   Result := aField.PropY + LHeight + aField.PropMargins.Bottom;
   End
Else
   Begin
   LW := aWidth;
   If aField.PropWidth > 0 Then
      LW := Min(aWidth, aField.PropWidth);
   If (aField Is TNeoDataCardFieldText) And TNeoDataCardFieldText(aField).PropAutoHeight Then
      LHeight := TNeoDataCardFieldText(aField).GetHeightForWidth(LW)
   Else
      LHeight := aField.GetHeightForWidth(LW);
   { AutoHeight usa altura medida do conteúdo, não PropHeight esticado por Client }
   Result := aField.PropY + LHeight + aField.PropMargins.Bottom;
   End;
End;

Function TNeoDataCard.MeasureContentHeight(Const aWidth : Single) : Single;
Var
   LC    : TNeoCoreControl;
   LMaxY : Single;
Begin
LMaxY := 0;
For LC In GetChildren Do
   Begin
   If Not LC.PropVisible Then Continue;
   If LC Is TNeoDataCardField Then
      LMaxY := Max(LMaxY, FieldExtentBottom(TNeoDataCardField(LC), aWidth))
   Else
      LMaxY := Max(LMaxY, LC.PropY + LC.PropHeight + LC.PropMargins.Bottom);
   End;
Result := LMaxY + PropMargins.Bottom;
End;

Procedure TNeoDataCard.SyncAutoHeightFields(Const aContainer : TNeoCoreControl; Var aChanged : Boolean);
Var
   Li     : Integer;
   LChild : TNeoCoreControl;
   LOldH  : Single;
   LText  : TNeoDataCardFieldText;
Begin
For Li := 0 To aContainer.GetChildren.Count - 1 Do
   Begin
   LChild := aContainer.GetChildren[Li];
   If Not LChild.PropVisible Then Continue;
   If LChild Is TNeoDataCardFieldGroup Then
      Begin
      TNeoDataCardFieldGroup(LChild).ForceAlign;
      SyncAutoHeightFields(LChild, aChanged);
      End
   Else If LChild Is TNeoDataCardFieldText Then
      Begin
      LText := TNeoDataCardFieldText(LChild);
      If LText.PropAutoHeight Then
         Begin
         LOldH := LText.PropHeight;
         LText.UpdateAutoHeight;
         If Not SameValue(LOldH, LText.PropHeight) Then
            aChanged := True;
         End;
      End;
   End;
End;

Procedure TNeoDataCard.ForceAlign;
Var
   LChanged  : Boolean;
   LOldH     : Single;
   LContentH : Single;
Begin
LOldH     := PropHeight;
LContentH := 0;
FNeedAlign := True;
Inherited DoAlign;
SyncAutoHeightFields(Self, LChanged);
If HasDynamicHeightFields Or PropAutoHeight Then
   Begin
   LContentH := MeasureContentHeight(PropWidth);
   If PropAutoHeight And (LContentH > 0) Then
      PropHeight := LContentH;
   End;
If LChanged Or (PropAutoHeight And (LContentH > 0) And Not SameValue(LOldH, PropHeight)) Then
   Begin
   FNeedAlign := True;
   Inherited DoAlign;
   End;
If HasDynamicHeightFields And Not InStamp And (LChanged Or Not SameValue(LOldH, PropHeight)) Then
   Invalidate(Self);
If HasDynamicHeightFields Or PropAutoHeight Then
   FLayoutContentH := MeasureContentHeight(PropWidth);
End;

Function TNeoDataCard.HasDynamicHeightFields : Boolean;
Var
   LFound : Boolean;
Begin
If PropAutoHeight Then
   Exit(True);
If FHasDynamicHeight >= 0 Then
   Exit(FHasDynamicHeight = 1);
LFound := False;
ForEachDataField(Self,
   Procedure(aField : TNeoDataCardField)
   Begin
   If (aField Is TNeoDataCardFieldText) And TNeoDataCardFieldText(aField).PropAutoHeight Then
      LFound := True;
   End);
If LFound Then
   FHasDynamicHeight := 1
Else
   FHasDynamicHeight := 0;
Result := LFound;
End;

Procedure TNeoDataCard.MarkLayoutDirty;
Begin
FItemLayoutIndex  := -1;
FItemValuesKey    := '';
FStampLayoutWidth := 0;
FLayoutContentH   := 0;
End;

Function TNeoDataCard.BuildValuesKey(Const aValues : TArray<String>) : String;
Var
   Li : Integer;
Begin
Result := '';
For Li := 0 To High(aValues) Do
   Begin
   If Li > 0 Then
      Result := Result + #1;
   Result := Result + aValues[Li];
   End;
End;

Function TNeoDataCard.NeedsItemLayout(Const aValues : TArray<String>; Const aWidth, aHeight : Single; Const aItemIndex : Integer) : Boolean;
Begin
Result := True;
If FItemLayoutIndex < 0 Then Exit;
If NeedsLayout Then Exit;
If Not SameValue(FItemLayoutWidth, aWidth, 0.5) Then Exit;
If Not (HasDynamicHeightFields Or PropAutoHeight) Then
   Begin
   If (aHeight > 0) And Not SameValue(FItemLayoutHeight, aHeight, 0.5) Then Exit;
   End
Else
   If FItemValuesKey <> BuildValuesKey(aValues) Then Exit;
Result := False;
End;

Procedure TNeoDataCard.EnsureStampGeometry(Const aWidth : Single);
Begin
{ Sempre realinha ao mudar a largura do slot: Contents/Client/Center dependem de
  PropWidth. Antes so ForceAlign quando NeedsLayout — bounds antigos (ex.: apos
  um irmao Right) faziam Contents parecer Client no carimbo da lista. }
If SameValue(FStampLayoutWidth, aWidth, 0.5) And (FItemLayoutIndex >= 0) And Not NeedsLayout Then
   Exit;
If aWidth > 0 Then
   PropWidth := aWidth;
ForceAlign;
If HasDynamicHeightFields Or PropAutoHeight Then
   Begin
   If FLayoutContentH <= 0 Then
      FLayoutContentH := MeasureContentHeight(aWidth);
   PropHeight := ResolveItemHeight;
   End
Else If FLayoutContentH <= 0 Then
   Begin
   If FDesignHeight > 0 Then
      FLayoutContentH := FDesignHeight
   Else
      FLayoutContentH := PropHeight;
   End;
FStampLayoutWidth := aWidth;
FItemLayoutWidth  := aWidth;
If FItemLayoutIndex < 0 Then
   FItemLayoutIndex := 0;
End;

Function TNeoDataCard.ResolveItemHeight : Single;
Begin
If FLayoutContentH > 0 Then
   Result := Max(FDesignHeight, FLayoutContentH)
Else
   Result := FDesignHeight;
If Result <= 0 Then
   Result := PropHeight;
End;

Function TNeoDataCard.EnsureItemLayout(Const aValues : TArray<String>; Const aWidth, aHeight : Single; Const aItemIndex : Integer) : Boolean;
Begin
Result := False;
If Not NeedsItemLayout(aValues, aWidth, aHeight, aItemIndex) Then
   Begin
   If (Not InStamp) Or HasDynamicHeightFields Or PropAutoHeight Then
      ApplyItemValues(aValues);
   If HasDynamicHeightFields Or PropAutoHeight Then
      PropHeight := ResolveItemHeight;
   Exit;
   End;
If (aWidth > 0) And Not SameValue(PropWidth, aWidth, 0.5) Then
   PropWidth := aWidth;
If HasDynamicHeightFields Or PropAutoHeight Then
   PropHeight := FDesignHeight
Else If aHeight > 0 Then
   PropHeight := aHeight;
If (Not InStamp) Or HasDynamicHeightFields Or PropAutoHeight Then
   ApplyItemValues(aValues);
If HasDynamicHeightFields Or NeedsLayout Then
   ForceAlign
Else If FLayoutContentH <= 0 Then
   FLayoutContentH := MeasureContentHeight(aWidth);
FItemLayoutIndex := aItemIndex;
FItemLayoutWidth := aWidth;
If HasDynamicHeightFields Or PropAutoHeight Then
   FItemLayoutHeight := 0
Else
   FItemLayoutHeight := aHeight;
FItemValuesKey := BuildValuesKey(aValues);
If (FLayoutContentH <= 0) And (HasDynamicHeightFields Or PropAutoHeight) Then
   FLayoutContentH := MeasureContentHeight(aWidth);
If HasDynamicHeightFields Or PropAutoHeight Then
   PropHeight := ResolveItemHeight;
Result := True;
End;

Function TNeoDataCard.GetLayoutContentHeight : Single;
Begin
If HasDynamicHeightFields Or PropAutoHeight Then
   Result := ResolveItemHeight
Else
   Begin
   Result := FLayoutContentH;
   If Result <= 0 Then
      Result := PropHeight;
   End;
End;

Function TNeoDataCard.ResolveHeightForWidth(Const aValues : TArray<String>; Const aWidth : Single) : Single;
Begin
EnsureItemLayout(aValues, aWidth, 0, -2);
Result := GetLayoutContentHeight;
If Result <= 0 Then
   Result := FDesignHeight;
End;

Function TNeoDataCard.GetHeightForWidth(Const aWidth : Single) : Single;
Begin
If (FLayoutContentH > 0) And SameValue(FItemLayoutWidth, aWidth, 0.5) And Not NeedsLayout Then
   Exit(FLayoutContentH);
If aWidth > 0 Then
   PropWidth := aWidth;
ForceAlign;
FLayoutContentH := MeasureContentHeight(aWidth);
Result := FLayoutContentH;
If Result <= 0 Then
   Result := PropHeight;
End;

Function TNeoDataCard.Background : TNeoBackgroundBuilder<TNeoDataCard>; Begin Result := TNeoBackgroundBuilder<TNeoDataCard>.Create(Self); End;
Function TNeoDataCard.Shadow     : TNeoShadowBuilder<TNeoDataCard>;     Begin Result := TNeoShadowBuilder<TNeoDataCard>.Create(Self);     End;
Function TNeoDataCard.Transform  : TNeoTransformBuilder<TNeoDataCard>;  Begin Result := TNeoTransformBuilder<TNeoDataCard>.Create(Self);  End;

Type
   TNeoCoreControlCracker = class(TNeoCoreControl);

Function TNeoDataCard.Bg(aColor : TAlphaColor) : TNeoDataCard;
Begin
Inherited Bg(aColor);
Result := Self;
End;

Function TNeoDataCard.Theme : TNeoThemeDefBuilder<TNeoDataCard>;
Begin
Result := TNeoThemeDefBuilder<TNeoDataCard>.Create(Self);
End;

Function TNeoDataCard.Theme(Const aName : String) : TNeoDataCard;
Begin
Result := TNeoDataCard(Inherited Theme(aName));
End;

Procedure TNeoDataCard.LoadValues(Const aValues: TArray<String>);
Var
   LFieldIdx : Integer;
   LValue    : String;
Begin
LFieldIdx := 0;
ForEachDataField(Self,
   Procedure(aField : TNeoDataCardField)
   Begin
   If LFieldIdx < Length(aValues) Then
      Begin
      LValue := aValues[LFieldIdx];
      If aField.GetValue <> LValue Then
         aField.SetValue(LValue);
      End;
   Inc(LFieldIdx);
   End);
End;

Procedure TNeoDataCard.ApplyItemValues(Const aValues : TArray<String>);
Var
   LKey : String;
Begin
LKey := BuildValuesKey(aValues);
If FItemValuesKey = LKey Then Exit;
LoadValues(aValues);
FItemValuesKey := LKey;
End;

Procedure TNeoDataCard.PrefetchItemImages(Const aValues : TArray<String>);
Var
   LFieldIdx : Integer;
Begin
LFieldIdx := 0;
ForEachDataField(Self,
   Procedure(aField : TNeoDataCardField)
   Begin
   If aField.IsDataField Then
      Begin
      If (aField Is TNeoDataCardFieldImage) And (LFieldIdx < Length(aValues)) Then
         TNeoDataCardFieldImage(aField).PrefetchPath(aValues[LFieldIdx]);
      Inc(LFieldIdx);
      End;
   End);
End;

Procedure TNeoDataCard.SetItemContext(Const aItem : TNeoDataItemRecord);
Begin
FItemContext := aItem;
FItemIndex   := aItem.ItemIndex;
End;

Procedure TNeoDataCard.PrepareClickContext(Const aItem : TNeoDataItemRecord; Const aWidth, aHeight : Single);
Begin
SetItemContext(aItem);
EnsureItemLayout(aItem.Values, aWidth, 0, aItem.ItemIndex);
If Assigned(FOnCalculate) Then FOnCalculate(Self);
End;

Procedure TNeoDataCard.RenderContainerFields(Const aContainer : TNeoCoreControl; Const aCanvas : ISkCanvas; Var aFieldIdx : Integer; Const aValues : TArray<String>; Const aItemIndex : Integer; Const aIsSelected, aIsPressed : Boolean);
Var
   Li     : Integer;
   LSkip  : Integer;
   LChild : TNeoCoreControl;
   LField : TNeoDataCardField;
   LGroup : TNeoDataCardFieldGroup;
   LValue : String;
Begin
For Li := 0 To aContainer.GetChildren.Count - 1 Do
   Begin
   LChild := aContainer.GetChildren[Li];
   If Not LChild.PropVisible Then
      Begin
      If LChild Is TNeoDataCardFieldGroup Then
         Begin
         LSkip := 0;
         ForEachDataField(LChild, Procedure(aFld : TNeoDataCardField) Begin Inc(LSkip); End);
         Inc(aFieldIdx, LSkip);
         End
      Else If (LChild Is TNeoDataCardField) And TNeoDataCardField(LChild).IsDataField Then
         Inc(aFieldIdx);
      Continue;
      End;

   aCanvas.Save;
   aCanvas.Translate(LChild.PropX, LChild.PropY);
   Try
      If LChild Is TNeoDataCardFieldGroup Then
         Begin
         LGroup := TNeoDataCardFieldGroup(LChild);
         If LGroup.NeedsLayout Then
            LGroup.ForceAlign;
         RenderContainerFields(LGroup, aCanvas, aFieldIdx, aValues, aItemIndex, aIsSelected, aIsPressed);
         End
      Else If LChild Is TNeoDataCardField Then
         Begin
         LField := TNeoDataCardField(LChild);
         If LField.IsDataField Then
            Begin
            If aFieldIdx < Length(aValues) Then
               LValue := aValues[aFieldIdx]
            Else
               LValue := '';
            Inc(aFieldIdx);
            End
         Else
            LValue := LField.ConstRenderValue;
         FItemIndex := aItemIndex;
         LField.RenderField(aCanvas, LValue, aItemIndex, aIsSelected, aIsPressed);
         End
      Else
         TNeoCoreControlCracker(LChild).Paint(aCanvas);
   Finally
      aCanvas.Restore;
      End;
   End;
End;

Procedure TNeoDataCard.ApplyCalculate;
Begin
If Assigned(FOnCalculate) Then
   FOnCalculate(Self);
End;

Procedure TNeoDataCard.RenderCard(Const aCanvas : ISkCanvas; Const aItemIndex: Integer; Const aValues: TArray<String>; Const aIsSelected, aIsPressed: Boolean);
Var
   LFieldIdx : Integer;
Begin
FItemIndex := aItemIndex;
If Not InStamp Then
   Begin
   If Assigned(FOnCalculate) Then
      FOnCalculate(Self);
   EnsureItemLayout(aValues, PropWidth, 0, aItemIndex);
   End
Else If NeedsLayout Then
   { Stamp: RenderCard nao chama EnsureItemLayout; garante Contents/Center atualizados. }
   ForceAlign;
LFieldIdx := 0;
RenderContainerFields(Self, aCanvas, LFieldIdx, aValues, aItemIndex, aIsSelected, aIsPressed);
End;

Function TNeoDataCard.AddField(Const aType : TNeoFieldType; Const aName : String) : TNeoDataCardField;
Begin
Case aType of
   TNeoFieldType.ftNumeric, TNeoFieldType.ftString: Result := TNeoDataCardFieldText  .Create(Self).Name(aName);
   TNeoFieldType.ftPrice:             Result := TNeoDataCardFieldPrice .Create(Self).Name(aName);
   TNeoFieldType.ftIcon:              Result := TNeoDataCardFieldIcon  .Create(Self).Name(aName);
   TNeoFieldType.ftImage:             Result := TNeoDataCardFieldImage .Create(Self).Name(aName);
   TNeoFieldType.ftValue:             Result := TNeoDataCardFieldValue .Create(Self).Name(aName);
   TNeoFieldType.ftButton:            Result := TNeoDataCardFieldButton.Create(Self).Name(aName);
   TNeoFieldType.ftRating:            Result := TNeoDataCardFieldRating.Create(Self).Name(aName);
   Else Result := Nil;
   End;
FHasDynamicHeight := -1;
If FFieldNameMap <> Nil Then
   FFieldNameMap.Clear;
MarkLayoutDirty;
MarkDirty;
End;

Function TNeoDataCard.AddFieldText  (Const aName : String) : TNeoDataCardFieldText;   Begin Result := TNeoDataCardFieldText  (AddField(TNeoFieldType.ftString, aName)); End;
Function TNeoDataCard.AddFieldPrice (Const aName : String) : TNeoDataCardFieldPrice;  Begin Result := TNeoDataCardFieldPrice (AddField(TNeoFieldType.ftPrice,  aName)); End;
Function TNeoDataCard.AddFieldIcon  (Const aName : String) : TNeoDataCardFieldIcon;   Begin Result := TNeoDataCardFieldIcon  (AddField(TNeoFieldType.ftIcon,   aName)); End;
Function TNeoDataCard.AddFieldButton(Const aName : String) : TNeoDataCardFieldButton; Begin Result := TNeoDataCardFieldButton(AddField(TNeoFieldType.ftButton, aName)); End;
Function TNeoDataCard.AddRatingField(Const aName : String) : TNeoDataCardFieldRating; Begin Result := TNeoDataCardFieldRating(AddField(TNeoFieldType.ftRating, aName)); End;
Function TNeoDataCard.AddFieldImage (Const aName : String) : TNeoDataCardFieldImage;  Begin Result := TNeoDataCardFieldImage (AddField(TNeoFieldType.ftImage,  aName)); End;
Function TNeoDataCard.AddFieldValue (Const aName : String) : TNeoDataCardFieldValue;  Begin Result := TNeoDataCardFieldValue (AddField(TNeoFieldType.ftValue,  aName)); End;
Function TNeoDataCard.AddFieldGroup (Const aName : String) : TNeoDataCardFieldGroup;
Begin
Result := TNeoDataCardFieldGroup.Create(Self).Name(aName);
FHasDynamicHeight := -1;
If FFieldNameMap <> Nil Then
   FFieldNameMap.Clear;
MarkLayoutDirty;
MarkDirty;
End;

Function TNeoDataCard.Field(Const aIndex : Integer) : TNeoDataCardField;
Var
   LId    : Integer;
   LFound : TNeoDataCardField;
Begin
Result := Nil;
LId    := 0;
LFound := Nil;
ForEachDataField(Self,
   Procedure(aField : TNeoDataCardField)
   Begin
   If (LFound = Nil) And (LId = aIndex) Then
      LFound := aField;
   Inc(LId);
   End);
Result := LFound;
End;

Function TNeoDataCard.Field(Const aName : String) : TNeoDataCardField;
Var
   LKey  : String;
   LCtrl : TNeoCoreControl;
Begin
If aName = '' Then Exit(Nil);
LKey := aName.ToLower;
If (FFieldNameMap <> Nil) And FFieldNameMap.TryGetValue(LKey, Result) Then
   Exit;
LCtrl := FindByName(aName);
If LCtrl Is TNeoDataCardField Then
   Begin
   Result := TNeoDataCardField(LCtrl);
   If FFieldNameMap = Nil Then
      FFieldNameMap := TDictionary<String, TNeoDataCardField>.Create;
   FFieldNameMap.AddOrSetValue(LKey, Result);
   End
Else
   Result := Nil;
End;

Function TNeoDataCard.RequiresBuffer : Boolean;
Begin
Result := Length(FShadows) > 0;
End;

Function TNeoDataCard.OuterShadowPad : Single;
Var
   Li    : Integer;
   LNeed : Single;
Begin
{ O desfoque gaussiano do Skia se espalha cerca de 3× o sigma, mais o deslocamento. }
Result := 0;
For Li := 0 To High(FShadows) Do
   If Not FShadows[Li].Inner Then
      Begin
      LNeed := Max(Abs(FShadows[Li].OffsetX), Abs(FShadows[Li].OffsetY)) + (FShadows[Li].Blur * 3);
      If LNeed > Result Then
         Result := LNeed;
      End;
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Result := Max(Result, 14.0);
End;

Function TNeoDataCard.RadialGradient(Const aC1, aC2 : TAlphaColor; Const aCX, aCY : Single) : TNeoDataCard;
Begin
SetRadialGradient(aC1, aC2, aCX, aCY);
Result := Self;
End;

Function TNeoDataCard.BuildCardShadowKey(Const aW, aH : Integer) : UInt64;
Var
   Li   : Integer;
   H    : UInt64;
   LTok : TNeoNeuTokens;
Begin
H := (UInt64(UInt32(aW)) Shl 32) Xor UInt64(UInt32(aH)) Xor
     (UInt64(UInt32(Ord(NeoTheme.Style))) Shl 24) Xor
     (UInt64(UInt32(Round(FBgRadiusTL * 10))) Shl 16) Xor
     (UInt64(UInt32(Round(FBgRadiusTR * 10))) Shl 8) Xor
     UInt64(UInt32(Round(FBgRadiusBR * 10)));
H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(Round(FBgRadiusBL * 10)));
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   LTok := TNeoNeu.ActiveTokens;
   H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(LTok.LightShadow));
   H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(LTok.DarkShadow));
   End
Else
   For Li := 0 To High(FShadows) Do
      If Not FShadows[Li].Inner Then
         Begin
         H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(FShadows[Li].Color));
         H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(Round(FShadows[Li].Blur * 10)));
         H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(Round(FShadows[Li].OffsetX * 10)));
         H := ((H Shl 5) Or (H Shr 59)) Xor UInt64(UInt32(Round(FShadows[Li].OffsetY * 10)));
         End;
Result := H;
End;

Procedure TNeoDataCard.RebuildBuffer(Const aCanvas : ISkCanvas);
Var
   LSurface : ISkSurface;
   LCanvas  : ISkCanvas;
   LMargin  : Single;
   Li       : Integer;
   LW, LH   : Integer;
   LShadow  : TNeoShadow;
   LInfo    : TSkImageInfo;
Begin
LMargin := OuterShadowPad;
LW      := Max(1, Ceil(PropWidth + LMargin * 2));
LH      := Max(1, Ceil(PropHeight + LMargin * 2));

{ Usa TSkImageInfo.Create(LW, LH) para ColorType nativo da plataforma (RGBA8888 no Android, BGRA8888 no Windows) }
LInfo    := TSkImageInfo.Create(LW, LH);
LSurface := TSkSurface.MakeRaster(LInfo);
If LSurface = Nil Then Exit;
LCanvas  := LSurface.Canvas;
LCanvas.Clear(TAlphaColors.Null);

{ Desenha Sombras no Buffer isolado FCardShadowBuffer (tanto Flat quanto Neumorphism) }
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   TNeoNeu.DrawRaisedShadowsOnly(LCanvas, RectF(LMargin, LMargin, LMargin + PropWidth, LMargin + PropHeight),
      FBgRadiusTL, FBgRadiusTR, FBgRadiusBR, FBgRadiusBL, TNeoNeuDepth.ndNormal)
Else
   Begin
   For Li := 0 To High(FShadows) Do
      Begin
      LShadow := FShadows[Li];
      If LShadow.Inner Then Continue;

      FBgPaint.Color       := LShadow.Color;
      FBgPaint.ImageFilter := TSkImageFilter.MakeBlur(LShadow.Blur, LShadow.Blur);
      LCanvas.DrawRoundRect(RectF(LMargin + LShadow.OffsetX, LMargin + LShadow.OffsetY, LMargin + LShadow.OffsetX + PropWidth, LMargin + LShadow.OffsetY + PropHeight),
                            FBgRadiusTL, FBgRadiusTL, FBgPaint);
      End;
   FBgPaint.ImageFilter := Nil;
   End;

FCardShadowBuffer := LSurface.MakeImageSnapshot;
FCardShadowKey    := BuildCardShadowKey(LW, LH);
FBuffer           := FCardShadowBuffer;
End;

Procedure TNeoDataCard.PaintBackground(Const aCanvas : ISkCanvas);
Begin
PaintCardBackground(aCanvas, FSelected);
End;

Function TNeoDataCard.ResolveSelectionFill(Const aBase : TAlphaColor) : TAlphaColor;
Var
   LAccent : TAlphaColor;
   LBase   : TAlphaColor;
Begin
If FSelectColor <> TAlphaColors.Null Then
   Exit(FSelectColor);
LBase := aBase;
If LBase = TAlphaColors.Null Then
   LBase := TAlphaColors.White;
LAccent := NeoTheme.ActiveRole(TNeoRole.nrAccent).Panels.Accent.Background.Color;
If (LAccent = TAlphaColors.Null) Or (LAccent = LBase) Then
   LAccent := $FF0066FF;
Result := TNeoColors.Blend(LAccent, LBase, 0.22);
End;

Procedure TNeoDataCard.PaintCardBackground(Const aCanvas : ISkCanvas; aIsSelected : Boolean);
Var
   LMargin        : Single;
   Li             : Integer;
   LChild         : TNeoCoreControl;
   LShimmerColors : TArray<TAlphaColor>;
   LBgColor       : TAlphaColor;
   LIsNeu         : Boolean;
   LHasGrad       : Boolean;
   LTok           : TNeoNeuTokens;
Begin
LIsNeu   := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
LHasGrad := (FBgGradient <> Nil);

{ 1. Sombra externa via buffer compartilhado (Flat e Neumorphism — 1 blur por tamanho/tema) }
If LIsNeu Then
   LTok := TNeoNeu.ActiveTokens;
LMargin := OuterShadowPad;
If LMargin > 0 Then
   Begin
   If (FCardShadowBuffer = Nil) Or
      (FCardShadowKey <> BuildCardShadowKey(Max(1, Ceil(PropWidth + LMargin * 2)), Max(1, Ceil(PropHeight + LMargin * 2)))) Then
      RebuildBuffer(aCanvas);
   If FCardShadowBuffer <> Nil Then
      aCanvas.DrawImage(FCardShadowBuffer, -LMargin, -LMargin);
   End;

{ 2. Background — Gradiente (Linear/Radial/Sweep) ou Cor Solida }
FBgPaint.Style       := TSkPaintStyle.Fill;
FBgPaint.ImageFilter := Nil;
If LHasGrad Then
   Begin
   FBgPaint.Color  := TAlphaColors.White;
   FBgPaint.Shader := FBgGradient.MakeShader(GetLocalRect);
   aCanvas.DrawRoundRect(GetLocalRect, FBgRadiusTL, FBgRadiusTL, FBgPaint);
   FBgPaint.Shader := Nil;
   If aIsSelected And FSelectable Then
      Begin
      FBgPaint.Color := TNeoColors.WithAlpha(ResolveSelectionFill(TAlphaColors.White), 70);
      aCanvas.DrawRoundRect(GetLocalRect, FBgRadiusTL, FBgRadiusTL, FBgPaint);
      End;
   End
Else
   Begin
   If PropUseThemeBackground And (Not FLockFill) Then
      Begin
      If LIsNeu Then
         LBgColor := LTok.Surface
      Else
         Case FCardType Of
            TNeoDataCardType.ctHeader:
               LBgColor := TNeoColors.Blend(PanelSurface.Background.Color, TAlphaColors.Black, 0.05);
            TNeoDataCardType.ctData:
               LBgColor := PanelSurface.Background.Color;
         Else
            LBgColor := FBgColor;
            End;
      End
   Else
      LBgColor := FBgColor;

   If aIsSelected And FSelectable Then
      LBgColor := ResolveSelectionFill(LBgColor);

   FBgPaint.Shader := Nil;
   FBgPaint.Color  := LBgColor;
   aCanvas.DrawRoundRect(GetLocalRect, FBgRadiusTL, FBgRadiusTL, FBgPaint);
   End;

{ 3. Desenha Efeito Placeholder / Shimmer }
If FPlaceholder Then
   Begin
   For Li := 0 To GetChildren.Count - 1 Do
      Begin
      LChild := GetChildren[Li];
      If Not LChild.PropVisible Then Continue;

      SetLength(LShimmerColors, 3);
      LShimmerColors[0] := $20000000;
      LShimmerColors[1] := $40000000;
      LShimmerColors[2] := $20000000;

      FShimmerPaint.Shader := TSkShader.MakeGradientLinear(
         TPointF.Create(LChild.PropX + (LChild.PropWidth * (FShimmerProg - 0.5)), LChild.PropY),
         TPointF.Create(LChild.PropX + (LChild.PropWidth * (FShimmerProg + 0.5)), LChild.PropY),
         LShimmerColors,
         Nil,
         TSkTileMode.Clamp
      );

      aCanvas.DrawRoundRect(RectF(LChild.PropX, LChild.PropY, LChild.PropX + LChild.PropWidth, LChild.PropY + LChild.PropHeight),
                            4, 4, FShimmerPaint);
      End;
   End;

{ 4. Borda padrao ou filete especular Neumorphism }
If FBdStyle <> TBrushKind.None Then
   Begin
   FBgPaint.Style       := TSkPaintStyle.Stroke;
   FBgPaint.Color       := FBdColor;
   FBgPaint.StrokeWidth := FBdWidth;
   aCanvas.DrawRoundRect(GetLocalRect, FBgRadiusTL, FBgRadiusTL, FBgPaint);
   End
Else If LIsNeu Then
   Begin
   FBgPaint.Style       := TSkPaintStyle.Stroke;
   FBgPaint.Color       := TNeoColors.WithAlpha(LTok.LightShadow, 120);
   FBgPaint.StrokeWidth := 1.0;
   aCanvas.DrawRoundRect(GetLocalRect, FBgRadiusTL, FBgRadiusTL, FBgPaint);
   End;
End;

Function TNeoDataCard.PaintsOwnChildren : Boolean;
Begin
Result := True;
End;

Procedure TNeoDataCard.Resize;
Begin
Inherited;
MarkLayoutDirty;
If Not InStamp Then
   MarkDirty;
End;

Procedure TNeoDataCard.SetSelected(Const aValue : Boolean);
Begin
If FSelected <> aValue Then
   Begin
   FSelected := aValue;
   ApplyTheme;
   End;
End;

Procedure TNeoDataCard.SetPlaceholder(Const aValue : Boolean);
Begin
If FPlaceholder <> aValue Then
   Begin
   FPlaceholder := aValue;
   If FPlaceholder Then
      Begin
      If FPlaceholderAni = Nil Then
         FPlaceholderAni := TNeoAnimator.Setup
            .Duration(1.5)
            .Loop(True)
            .AnimateFloat(
               Procedure (aIndex: Integer; aValue : Single)
               Begin
               FShimmerProg := aValue;
               InvalidateControl;
               End)
            .Build;
      FPlaceholderAni.Start;
      End
   Else
      Begin
      If FPlaceholderAni <> Nil Then
         FPlaceholderAni.Stop;
      End;
   MarkDirty;
   End;
End;

Initialization

finalization
TNeoCardRenderCache.FinalizeCache;

End.

