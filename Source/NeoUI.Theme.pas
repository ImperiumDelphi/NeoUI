Unit NeoUI.Theme;

Interface

Uses
   System.Types,
   System.UITypes,
   System.Skia,
   System.SysUtils,
   System.Classes,
   System.Generics.Collections,
   FMX.Graphics,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.MotionScheme,
   NeoUI.Form;

{ ============================================================================ }
{ Enumeradores                                                                  }
{ ============================================================================ }

Type

   TNeoColorTokens = Record
      Divider    : TAlphaColor;
      Overlay    : TAlphaColor;

      { NaviBar }
      NavibarBackground      : TAlphaColor;
      NavibarIconColor       : TAlphaColor;
      NavibarTextColor       : TAlphaColor;
      NavibarSelectIconColor : TAlphaColor;
      NaviBarSelectTextColor : TAlphaColor;
      NavibarIndicatorColor  : TAlphaColor;
      NavibarIndicatorRadius : Single;
      NavibarIndicatorPadding: Single;
      NavibarHeight          : Single;
      NavibarRadius          : Single;

      { Animações }
      WaitColor          : TAlphaColor;
      LoadingBg          : TAlphaColor;
      LoadingOuter       : TAlphaColor;
      LoadingInner       : TAlphaColor;
      ColorList          : TArray<TAlphaColor>;
   End;

{ ============================================================================ }
{ Tokens de Tipografia                                                          }
{ ============================================================================ }

   TNeoTypographyTokens = Record
      FontFamily   : String;
      SizeDisplay  : Single;   // 32 — títulos grandes
      SizeHeading  : Single;   // 24
      SizeTitle    : Single;   // 18
      SizeBody     : Single;   // 14 — texto padrão
      SizeCaption  : Single;   // 11 — labels pequenos
      WeightBold   : Integer;  // 700
      WeightMedium : Integer;  // 500
      WeightNormal : Integer;  // 400
   End;

{ ============================================================================ }
{ ============================================================================ }
{ Tokens de Geometria                                                           }
{ ============================================================================ }

   TNeoShapeTokens = Record
      RadiusSmall  : Single;   // Chips, badges
      RadiusMedium : Single;   // Botões, inputs
      RadiusLarge  : Single;   // Cards, panels
      RadiusFull   : Single;   // FABs, avatares
      SpacingXS    : Single;   // 4
      SpacingS     : Single;   // 8
      SpacingM     : Single;   // 16
      SpacingL     : Single;   // 24
      SpacingXL    : Single;   // 32
   End;

   { ============================================================================ }
   { Classes TPersistent para Suporte ao IDE (Custom Theme)                        }
   { ============================================================================ }

   TNeoColorsList = Class(TPersistent)
   Private
      FOnChanged : TNotifyEvent;
      FColor00   : TAlphaColor;
      FColor01   : TAlphaColor;
      FColor02   : TAlphaColor;
      FColor03   : TAlphaColor;
      FColor04   : TAlphaColor;
      FColor05   : TAlphaColor;
      FColor06   : TAlphaColor;
      FColor07   : TAlphaColor;
      FColor08   : TAlphaColor;
      FColor09   : TAlphaColor;
      FColor10   : TAlphaColor;
      FColor11   : TAlphaColor;
      FColor12   : TAlphaColor;
      FColor13   : TAlphaColor;
      FColor14   : TAlphaColor;
      FColor15   : TAlphaColor;
      Procedure   Changed;
      Procedure   SetColor00 (Const aValue : TAlphaColor);
      Procedure   SetColor01 (Const aValue : TAlphaColor);
      Procedure   SetColor02 (Const aValue : TAlphaColor);
      Procedure   SetColor03 (Const aValue : TAlphaColor);
      Procedure   SetColor04 (Const aValue : TAlphaColor);
      Procedure   SetColor05 (Const aValue : TAlphaColor);
      Procedure   SetColor06 (Const aValue : TAlphaColor);
      Procedure   SetColor07 (Const aValue : TAlphaColor);
      Procedure   SetColor08 (Const aValue : TAlphaColor);
      Procedure   SetColor09 (Const aValue : TAlphaColor);
      Procedure   SetColor10 (Const aValue : TAlphaColor);
      Procedure   SetColor11 (Const aValue : TAlphaColor);
      Procedure   SetColor12 (Const aValue : TAlphaColor);
      Procedure   SetColor13 (Const aValue : TAlphaColor);
      Procedure   SetColor14 (Const aValue : TAlphaColor);
      Procedure   SetColor15 (Const aValue : TAlphaColor);
   Public
      Constructor Create;
      Procedure   SetLightDefaults;
      Procedure   SetDarkDefaults;
      Procedure   Assign(Source : TPersistent); Override;
      Property    OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Color00 : TAlphaColor Read FColor00 Write SetColor00;
      Property Color01 : TAlphaColor Read FColor01 Write SetColor01;
      Property Color02 : TAlphaColor Read FColor02 Write SetColor02;
      Property Color03 : TAlphaColor Read FColor03 Write SetColor03;
      Property Color04 : TAlphaColor Read FColor04 Write SetColor04;
      Property Color05 : TAlphaColor Read FColor05 Write SetColor05;
      Property Color06 : TAlphaColor Read FColor06 Write SetColor06;
      Property Color07 : TAlphaColor Read FColor07 Write SetColor07;
      Property Color08 : TAlphaColor Read FColor08 Write SetColor08;
      Property Color09 : TAlphaColor Read FColor09 Write SetColor09;
      Property Color10 : TAlphaColor Read FColor10 Write SetColor10;
      Property Color11 : TAlphaColor Read FColor11 Write SetColor11;
      Property Color12 : TAlphaColor Read FColor12 Write SetColor12;
      Property Color13 : TAlphaColor Read FColor13 Write SetColor13;
      Property Color14 : TAlphaColor Read FColor14 Write SetColor14;
      Property Color15 : TAlphaColor Read FColor15 Write SetColor15;
   End;

   { ======================================================================== }
   { Classes TPersistent para os 4 Papéis Globais no Delphi Object Inspector  }
   { ======================================================================== }

   TNeoIDERadius = Class(TPersistent)
   Private
      FData      : TNeoRadius;
      FOnChanged : TNotifyEvent;
      Procedure SetTopLeft    (Const aValue : Single);
      Procedure SetTopRight   (Const aValue : Single);
      Procedure SetBottomRight(Const aValue : Single);
      Procedure SetBottomLeft (Const aValue : Single);
      Procedure Changed;
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Property  Data : TNeoRadius Read FData Write FData;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property TopLeft     : Single Read FData.TopLeft     Write SetTopLeft;
      Property TopRight    : Single Read FData.TopRight    Write SetTopRight;
      Property BottomRight : Single Read FData.BottomRight Write SetBottomRight;
      Property BottomLeft  : Single Read FData.BottomLeft  Write SetBottomLeft;
   End;

   TNeoBackgroundSettings = Class(TPersistent)
   Private
      FOnChanged   : TNotifyEvent;
      FColor       : TAlphaColor;
      FBorderColor : TAlphaColor;
      FThickness   : Single;
      FRadius      : Single;
      FRadiusMulti : TNeoIDERadius;
      FElevation   : Single;
      Procedure Changed;
      Procedure SubChanged(aSender : TObject);
      Procedure SetColor(Const aValue : TAlphaColor);
      Procedure SetBorderColor(Const aValue : TAlphaColor);
      Procedure SetThickness(Const aValue : Single);
      Procedure SetRadius(Const aValue : Single);
      Procedure SetRadiusMulti(Const aValue : TNeoIDERadius);
      Procedure SetElevation(Const aValue : Single);
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoBackgroundSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Color       : TAlphaColor  Read FColor       Write SetColor;
      Property BorderColor : TAlphaColor  Read FBorderColor Write SetBorderColor;
      Property Thickness   : Single       Read FThickness   Write SetThickness;
      Property Radius      : Single       Read FRadius      Write SetRadius;
      Property RadiusMulti : TNeoIDERadius Read FRadiusMulti Write SetRadiusMulti;
      Property Elevation   : Single       Read FElevation   Write SetElevation;
   End;

   TNeoShadowSettings = Class(TPersistent)
   Private
      FOnChanged : TNotifyEvent;
      FColor     : TAlphaColor;
      FBlur      : Single;
      FOffsetX   : Single;
      FOffsetY   : Single;
      FSpread    : Single;
      FInner     : Boolean;
      Procedure Changed;
      Procedure SetColor(Const aValue : TAlphaColor);
      Procedure SetBlur(Const aValue : Single);
      Procedure SetOffsetX(Const aValue : Single);
      Procedure SetOffsetY(Const aValue : Single);
      Procedure SetSpread(Const aValue : Single);
      Procedure SetInner(Const aValue : Boolean);
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoShadowSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Color   : TAlphaColor Read FColor   Write SetColor;
      Property Blur    : Single      Read FBlur    Write SetBlur;
      Property OffsetX : Single      Read FOffsetX Write SetOffsetX;
      Property OffsetY : Single      Read FOffsetY Write SetOffsetY;
      Property Spread  : Single      Read FSpread  Write SetSpread;
      Property Inner   : Boolean     Read FInner   Write SetInner Default False;
   End;

   TNeoPanelSettings = Class(TPersistent)
   Private
      FOnChanged  : TNotifyEvent;
      FBackground : TNeoBackgroundSettings;
      FShadow     : TNeoShadowSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetBackground(Const aValue : TNeoBackgroundSettings);
      Procedure SetShadow(Const aValue : TNeoShadowSettings);
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoPanelSurfaceSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Background : TNeoBackgroundSettings Read FBackground Write SetBackground;
      Property Shadow     : TNeoShadowSettings     Read FShadow     Write SetShadow;
   End;

   TNeoFontSettings = Class(TPersistent)
   Private
      FOnChanged  : TNotifyEvent;
      FFontFamily : String;
      FSize       : Single;
      FColor      : TAlphaColor;
      FWeight     : TNeoTextFontWeight;
      FSlant      : TSkFontSlant;
      Procedure Changed;
      Procedure SetFontFamily(Const aValue : String);
      Procedure SetSize(Const aValue : Single);
      Procedure SetColor(Const aValue : TAlphaColor);
      Procedure SetWeight(Const aValue : TNeoTextFontWeight);
      Procedure SetSlant(Const aValue : TSkFontSlant);
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoFontSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property FontFamily : String            Read FFontFamily Write SetFontFamily;
      Property Size       : Single            Read FSize       Write SetSize;
      Property Color      : TAlphaColor       Read FColor      Write SetColor;
      Property Weight     : TNeoTextFontWeight Read FWeight    Write SetWeight Default TNeoTextFontWeight.Normal;
      Property Slant      : TSkFontSlant      Read FSlant      Write SetSlant  Default TSkFontSlant.Upright;
   End;

   TNeoIconSettings = Class(TPersistent)
   Private
      FOnChanged   : TNotifyEvent;
      FFill        : TAlphaColor;
      FStroke      : TAlphaColor;
      FThickness   : Single;
      FSize        : Single;
      Procedure Changed;
      Procedure SetFill(Const aValue : TAlphaColor);
      Procedure SetStroke(Const aValue : TAlphaColor);
      Procedure SetThickness(Const aValue : Single);
      Procedure SetSize(Const aValue : Single);
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoIconSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Fill        : TAlphaColor Read FFill        Write SetFill;
      Property Stroke      : TAlphaColor Read FStroke      Write SetStroke;
      Property Thickness   : Single      Read FThickness   Write SetThickness;
      Property Size        : Single      Read FSize        Write SetSize;
   End;

   TNeoIconsSettings = Class(TPersistent)
   Private
      FOnChanged : TNotifyEvent;
      FStandard  : TNeoIconSettings;
      FText      : TNeoIconSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetStandard(Const aValue : TNeoIconSettings);
      Procedure SetText(Const aValue : TNeoIconSettings);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Catalog : TNeoIconsCatalog;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Standard : TNeoIconSettings Read FStandard Write SetStandard;
      Property Text     : TNeoIconSettings Read FText     Write SetText;
   End;

   TNeoPanelsSettings = Class(TPersistent)
   Private
      FOnChanged : TNotifyEvent;
      FMain      : TNeoPanelSettings;
      FPrimary   : TNeoPanelSettings;
      FSecondary : TNeoPanelSettings;
      FAccent    : TNeoPanelSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetMain(Const aValue : TNeoPanelSettings);
      Procedure SetPrimary(Const aValue : TNeoPanelSettings);
      Procedure SetSecondary(Const aValue : TNeoPanelSettings);
      Procedure SetAccent(Const aValue : TNeoPanelSettings);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Catalog : TNeoPanelsCatalog;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Main      : TNeoPanelSettings Read FMain      Write SetMain;
      Property Primary   : TNeoPanelSettings Read FPrimary   Write SetPrimary;
      Property Secondary : TNeoPanelSettings Read FSecondary Write SetSecondary;
      Property Accent    : TNeoPanelSettings Read FAccent    Write SetAccent;
   End;

   TNeoBadgeSettings = Class(TPersistent)
   Private
      FOnChanged   : TNotifyEvent;
      FColor       : TAlphaColor;
      FTextColor   : TAlphaColor;
      FBorderColor : TAlphaColor;
      FThickness   : Single;
      FSize        : Single;
      FFontSize    : Single;
      Procedure Changed;
      Procedure SetColor(Const aValue : TAlphaColor);
      Procedure SetTextColor(Const aValue : TAlphaColor);
      Procedure SetBorderColor(Const aValue : TAlphaColor);
      Procedure SetThickness(Const aValue : Single);
      Procedure SetSize(Const aValue : Single);
      Procedure SetFontSize(Const aValue : Single);
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoBadgeSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Color       : TAlphaColor Read FColor       Write SetColor;
      Property TextColor   : TAlphaColor Read FTextColor   Write SetTextColor;
      Property BorderColor : TAlphaColor Read FBorderColor Write SetBorderColor;
      Property Thickness   : Single      Read FThickness   Write SetThickness;
      Property Size        : Single      Read FSize        Write SetSize;
      Property FontSize    : Single      Read FFontSize    Write SetFontSize;
   End;

   TNeoButtonVisualStateSettings = Class(TPersistent)
   Private
      FOnChanged  : TNotifyEvent;
      FBackground : TNeoBackgroundSettings;
      FShadow     : TNeoShadowSettings;
      FText       : TNeoFontSettings;
      FIcon       : TNeoIconSettings;
      FBadge      : TNeoBadgeSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetBackground(Const aValue : TNeoBackgroundSettings);
      Procedure SetShadow(Const aValue : TNeoShadowSettings);
      Procedure SetText(Const aValue : TNeoFontSettings);
      Procedure SetIcon(Const aValue : TNeoIconSettings);
      Procedure SetBadge(Const aValue : TNeoBadgeSettings);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  State : TNeoButtonVisualState;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Background : TNeoBackgroundSettings Read FBackground Write SetBackground;
      Property Shadow     : TNeoShadowSettings     Read FShadow     Write SetShadow;
      Property Text       : TNeoFontSettings       Read FText       Write SetText;
      Property Icon       : TNeoIconSettings       Read FIcon       Write SetIcon;
      Property Badge      : TNeoBadgeSettings      Read FBadge      Write SetBadge;
   End;

   TNeoButtonThemeSpecSettings = Class(TPersistent)
   Private
      FOnChanged : TNotifyEvent;
      FNormal    : TNeoButtonVisualStateSettings;
      FHover     : TNeoButtonVisualStateSettings;
      FPressed   : TNeoButtonVisualStateSettings;
      FFocused   : TNeoButtonVisualStateSettings;
      FDisabled  : TNeoButtonVisualStateSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetNormal(Const aValue : TNeoButtonVisualStateSettings);
      Procedure SetHover(Const aValue : TNeoButtonVisualStateSettings);
      Procedure SetPressed(Const aValue : TNeoButtonVisualStateSettings);
      Procedure SetFocused(Const aValue : TNeoButtonVisualStateSettings);
      Procedure SetDisabled(Const aValue : TNeoButtonVisualStateSettings);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoButtonThemeSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Normal   : TNeoButtonVisualStateSettings Read FNormal   Write SetNormal;
      Property Hover    : TNeoButtonVisualStateSettings Read FHover    Write SetHover;
      Property Pressed  : TNeoButtonVisualStateSettings Read FPressed  Write SetPressed;
      Property Focused  : TNeoButtonVisualStateSettings Read FFocused  Write SetFocused;
      Property Disabled : TNeoButtonVisualStateSettings Read FDisabled Write SetDisabled;
   End;

   TNeoButtonsSettings = Class(TNeoButtonThemeSpecSettings)
   Public
      Function Catalog : TNeoButtonThemeSpec;
   End;

   TNeoTypographySettings = Class(TPersistent)
   Private
      FOnChanged     : TNotifyEvent;
      FTitle         : TNeoFontSettings;
      FSubtitle      : TNeoFontSettings;
      FBody          : TNeoFontSettings;
      FCaption       : TNeoFontSettings;
      FFontFamily    : String;
      FBgTransparent : TNeoBackgroundSettings;
      FBgFilled      : TNeoBackgroundSettings;
      FBgOutlined    : TNeoBackgroundSettings;
      FBgAccent      : TNeoBackgroundSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetTitle(Const aValue : TNeoFontSettings);
      Procedure SetSubtitle(Const aValue : TNeoFontSettings);
      Procedure SetBody(Const aValue : TNeoFontSettings);
      Procedure SetCaption(Const aValue : TNeoFontSettings);
      Procedure SetFontFamily(Const aValue : String);
      Procedure SetBgTransparent(Const aValue : TNeoBackgroundSettings);
      Procedure SetBgFilled(Const aValue : TNeoBackgroundSettings);
      Procedure SetBgOutlined(Const aValue : TNeoBackgroundSettings);
      Procedure SetBgAccent(Const aValue : TNeoBackgroundSettings);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Catalog : TNeoTypographyCatalog;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Title         : TNeoFontSettings  Read FTitle         Write SetTitle;
      Property Subtitle      : TNeoFontSettings  Read FSubtitle      Write SetSubtitle;
      Property Body          : TNeoFontSettings  Read FBody          Write SetBody;
      Property Caption       : TNeoFontSettings  Read FCaption       Write SetCaption;
      Property FontFamily    : String            Read FFontFamily    Write SetFontFamily;
      Property BgTransparent : TNeoBackgroundSettings Read FBgTransparent Write SetBgTransparent;
      Property BgFilled      : TNeoBackgroundSettings Read FBgFilled      Write SetBgFilled;
      Property BgOutlined    : TNeoBackgroundSettings Read FBgOutlined    Write SetBgOutlined;
      Property BgAccent      : TNeoBackgroundSettings Read FBgAccent      Write SetBgAccent;
   End;

   TNeoEditVisualStateSettings = Class(TPersistent)
   Private
      FOnChanged   : TNotifyEvent;
      FBackground  : TNeoBackgroundSettings;
      FTextColor   : TAlphaColor;
      FPromptColor : TAlphaColor;
      FHintColor   : TAlphaColor;
      FIcon        : TNeoIconSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetBackground(Const aValue : TNeoBackgroundSettings);
      Procedure SetTextColor(Const aValue : TAlphaColor);
      Procedure SetPromptColor(Const aValue : TAlphaColor);
      Procedure SetHintColor(Const aValue : TAlphaColor);
      Procedure SetIcon(Const aValue : TNeoIconSettings);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  State : TNeoEditVisualState;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Background  : TNeoBackgroundSettings Read FBackground  Write SetBackground;
      Property TextColor   : TAlphaColor            Read FTextColor   Write SetTextColor;
      Property PromptColor : TAlphaColor            Read FPromptColor Write SetPromptColor;
      Property HintColor   : TAlphaColor            Read FHintColor   Write SetHintColor;
      Property Icon        : TNeoIconSettings       Read FIcon        Write SetIcon;
   End;

   TNeoEditsSettings = Class(TPersistent)
   Private
      FOnChanged : TNotifyEvent;
      FUnfocused : TNeoEditVisualStateSettings;
      FFocused   : TNeoEditVisualStateSettings;
      FWarning   : TNeoEditVisualStateSettings;
      FError     : TNeoEditVisualStateSettings;
      FDisabled  : TNeoEditVisualStateSettings;
      FFont      : TNeoFontSettings;
      FRadius    : Single;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetUnfocused(Const aValue : TNeoEditVisualStateSettings);
      Procedure SetFocused(Const aValue : TNeoEditVisualStateSettings);
      Procedure SetWarning(Const aValue : TNeoEditVisualStateSettings);
      Procedure SetError(Const aValue : TNeoEditVisualStateSettings);
      Procedure SetDisabled(Const aValue : TNeoEditVisualStateSettings);
      Procedure SetFont(Const aValue : TNeoFontSettings);
      Procedure SetRadius(Const aValue : Single);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Catalog : TNeoEditsCatalog;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Unfocused : TNeoEditVisualStateSettings Read FUnfocused Write SetUnfocused;
      Property Focused   : TNeoEditVisualStateSettings Read FFocused   Write SetFocused;
      Property Warning   : TNeoEditVisualStateSettings Read FWarning   Write SetWarning;
      Property Error     : TNeoEditVisualStateSettings Read FError     Write SetError;
      Property Disabled  : TNeoEditVisualStateSettings Read FDisabled  Write SetDisabled;
      Property Font      : TNeoFontSettings            Read FFont      Write SetFont;
      Property Radius    : Single                      Read FRadius    Write SetRadius;
   End;

   TNeoTrackVisualSpecSettings = Class(TPersistent)
   Private
      FOnChanged        : TNotifyEvent;
      FTrackColor       : TAlphaColor;
      FActiveTrackColor : TAlphaColor;
      FThumbColor       : TAlphaColor;
      FThumbSize        : Single;
      FTrackThickness   : Single;
      Procedure Changed;
      Procedure SetTrackColor(Const aValue : TAlphaColor);
      Procedure SetActiveTrackColor(Const aValue : TAlphaColor);
      Procedure SetThumbColor(Const aValue : TAlphaColor);
      Procedure SetThumbSize(Const aValue : Single);
      Procedure SetTrackThickness(Const aValue : Single);
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoTrackVisualSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property TrackColor       : TAlphaColor Read FTrackColor       Write SetTrackColor;
      Property ActiveTrackColor : TAlphaColor Read FActiveTrackColor Write SetActiveTrackColor;
      Property ThumbColor       : TAlphaColor Read FThumbColor       Write SetThumbColor;
      Property ThumbSize        : Single      Read FThumbSize        Write SetThumbSize;
      Property TrackThickness   : Single      Read FTrackThickness   Write SetTrackThickness;
   End;

   TNeoToggleVisualSpecSettings = Class(TPersistent)
   Private
      FOnChanged         : TNotifyEvent;
      FBoxColorUnchecked : TAlphaColor;
      FBoxColorChecked   : TAlphaColor;
      FCheckMarkColor    : TAlphaColor;
      FRadius            : Single;
      Procedure Changed;
      Procedure SetBoxColorUnchecked(Const aValue : TAlphaColor);
      Procedure SetBoxColorChecked(Const aValue : TAlphaColor);
      Procedure SetCheckMarkColor(Const aValue : TAlphaColor);
      Procedure SetRadius(Const aValue : Single);
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoToggleVisualSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property BoxColorUnchecked : TAlphaColor Read FBoxColorUnchecked Write SetBoxColorUnchecked;
      Property BoxColorChecked   : TAlphaColor Read FBoxColorChecked   Write SetBoxColorChecked;
      Property CheckMarkColor    : TAlphaColor Read FCheckMarkColor    Write SetCheckMarkColor;
      Property Radius            : Single      Read FRadius            Write SetRadius;
   End;

   TNeoBarsSettings = Class(TPersistent)
   Private
      FOnChanged  : TNotifyEvent;
      FTrackBar   : TNeoTrackVisualSpecSettings;
      FProgress   : TNeoTrackVisualSpecSettings;
      FToggle     : TNeoToggleVisualSpecSettings;
      FPillSelect : TNeoTrackVisualSpecSettings;
      FIcons      : TNeoIconSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetTrackBar(Const aValue : TNeoTrackVisualSpecSettings);
      Procedure SetProgress(Const aValue : TNeoTrackVisualSpecSettings);
      Procedure SetToggle(Const aValue : TNeoToggleVisualSpecSettings);
      Procedure SetPillSelect(Const aValue : TNeoTrackVisualSpecSettings);
      Procedure SetIcons(Const aValue : TNeoIconSettings);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Catalog : TNeoBarsCatalog;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property TrackBar   : TNeoTrackVisualSpecSettings  Read FTrackBar   Write SetTrackBar;
      Property Progress   : TNeoTrackVisualSpecSettings  Read FProgress   Write SetProgress;
      Property Toggle     : TNeoToggleVisualSpecSettings Read FToggle     Write SetToggle;
      Property PillSelect : TNeoTrackVisualSpecSettings  Read FPillSelect Write SetPillSelect;
      Property Icons      : TNeoIconSettings             Read FIcons      Write SetIcons;
   End;

   TNeoIDENaviBarBadgeSettings = Class(TPersistent)
   Private
      FOnChanged   : TNotifyEvent;
      FHorzAlign   : TNeoBadgeAlignment;
      FVertAlign   : TNeoBadgeAlignment;
      FMidOnBorder : Boolean;
      FSize        : Single;
      FColor       : TAlphaColor;
      FTextColor   : TAlphaColor;
      FBorderColor : TAlphaColor;
      FThickness   : Single;
      FElevation   : Single;
      Procedure Changed;
      Procedure SetHorzAlign  (Const aValue : TNeoBadgeAlignment);
      Procedure SetVertAlign  (Const aValue : TNeoBadgeAlignment);
      Procedure SetMidOnBorder(Const aValue : Boolean);
      Procedure SetSize       (Const aValue : Single);
      Procedure SetColor      (Const aValue : TAlphaColor);
      Procedure SetTextColor  (Const aValue : TAlphaColor);
      Procedure SetBorderColor(Const aValue : TAlphaColor);
      Procedure SetThickness  (Const aValue : Single);
      Procedure SetElevation  (Const aValue : Single);
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoNaviBarBadgeSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property HorzAlign   : TNeoBadgeAlignment Read FHorzAlign   Write SetHorzAlign   Default TNeoBadgeAlignment.TrailingEdge;
      Property VertAlign   : TNeoBadgeAlignment Read FVertAlign   Write SetVertAlign   Default TNeoBadgeAlignment.LeadingEdge;
      Property MidOnBorder : Boolean            Read FMidOnBorder Write SetMidOnBorder Default True;
      Property Size        : Single             Read FSize        Write SetSize;
      Property Color       : TAlphaColor        Read FColor       Write SetColor;
      Property TextColor   : TAlphaColor        Read FTextColor   Write SetTextColor;
      Property BorderColor : TAlphaColor        Read FBorderColor Write SetBorderColor;
      Property Thickness   : Single             Read FThickness   Write SetThickness;
      Property Elevation   : Single             Read FElevation   Write SetElevation;
   End;

   TNeoIDENaviBarIndexSettings = Class(TPersistent)
   Private
      FOnChanged       : TNotifyEvent;
      FMargins         : TBounds;
      FColor           : TAlphaColor;
      FBorderColor     : TAlphaColor;
      FBorderThickness : Single;
      FRadius          : TNeoIDERadius;
      Procedure SubChanged        (aSender : TObject);
      Procedure Changed;
      Procedure SetMargins        (Const aValue : TBounds);
      Procedure SetColor          (Const aValue : TAlphaColor);
      Procedure SetBorderColor    (Const aValue : TAlphaColor);
      Procedure SetBorderThickness(Const aValue : Single);
      Procedure SetRadius         (Const aValue : TNeoIDERadius);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoNaviBarIndexSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Margins         : TBounds        Read FMargins         Write SetMargins;
      Property Color           : TAlphaColor    Read FColor           Write SetColor;
      Property BorderColor     : TAlphaColor    Read FBorderColor     Write SetBorderColor;
      Property BorderThickness : Single         Read FBorderThickness Write SetBorderThickness;
      Property Radius          : TNeoIDERadius  Read FRadius          Write SetRadius;
   End;

   TNeoNaviBarItemSettings = Class(TPersistent)
   Private
      FOnChanged : TNotifyEvent;
      FIcon      : TNeoIconSettings;
      FText      : TNeoFontSettings;
      FBadge     : TNeoIDENaviBarBadgeSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetIcon (Const aValue : TNeoIconSettings);
      Procedure SetText (Const aValue : TNeoFontSettings);
      Procedure SetBadge(Const aValue : TNeoIDENaviBarBadgeSettings);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoNaviBarItemSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Icon  : TNeoIconSettings            Read FIcon  Write SetIcon;
      Property Text  : TNeoFontSettings            Read FText  Write SetText;
      Property Badge : TNeoIDENaviBarBadgeSettings Read FBadge Write SetBadge;
   End;

   TNeoNaviBarColors = Class(TPersistent)
   Private
      FOnChanged    : TNotifyEvent;
      FBackground   : TNeoBackgroundSettings;
      FItems        : TNeoNaviBarItemSettings;
      FSelectedItem : TNeoNaviBarItemSettings;
      FIndexSettings: TNeoIDENaviBarIndexSettings;
      FMargins      : TBounds;
      FBarHeight    : Single;
      Procedure SubChanged      (aSender : TObject);
      Procedure Changed;
      Procedure SetBackground   (Const aValue : TNeoBackgroundSettings);
      Procedure SetItems        (Const aValue : TNeoNaviBarItemSettings);
      Procedure SetSelectedItem (Const aValue : TNeoNaviBarItemSettings);
      Procedure SetIndexSettings(Const aValue : TNeoIDENaviBarIndexSettings);
      Procedure SetMargins      (Const aValue : TBounds);
      Procedure SetBarHeight    (Const aValue : Single);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoNaviBarSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Background    : TNeoBackgroundSettings     Read FBackground    Write SetBackground;
      Property Items         : TNeoNaviBarItemSettings    Read FItems         Write SetItems;
      Property SelectedItem  : TNeoNaviBarItemSettings    Read FSelectedItem  Write SetSelectedItem;
      Property IndexSettings : TNeoIDENaviBarIndexSettings Read FIndexSettings Write SetIndexSettings;
      Property Margins       : TBounds                    Read FMargins       Write SetMargins;
      Property BarHeight     : Single                     Read FBarHeight     Write SetBarHeight;
   End;

   TNeoTitleBarColors = Class(TPersistent)
   Private
      FOnChanged   : TNotifyEvent;
      FBackground  : TNeoBackgroundSettings;
      FButtons     : TNeoButtonVisualStateSettings;
      FTitle       : TNeoFontSettings;
      FBadges      : TNeoBadgeSettings;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetBackground(Const aValue : TNeoBackgroundSettings);
      Procedure SetButtons(Const aValue : TNeoButtonVisualStateSettings);
      Procedure SetTitle(Const aValue : TNeoFontSettings);
      Procedure SetBadges(Const aValue : TNeoBadgeSettings);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoTitleBarSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Background : TNeoBackgroundSettings       Read FBackground Write SetBackground;
      Property Buttons    : TNeoButtonVisualStateSettings Read FButtons    Write SetButtons;
      Property Title      : TNeoFontSettings             Read FTitle      Write SetTitle;
      Property Badges     : TNeoBadgeSettings            Read FBadges     Write SetBadges;
   End;

   TNeoWaitsSettings = Class(TPersistent)
   Private
      FOnChanged       : TNotifyEvent;
      FPrimaryColor    : TAlphaColor;
      FSecondaryColor  : TAlphaColor;
      FOverlayColor    : TAlphaColor;
      FThickness       : Single;
      Procedure Changed;
      Procedure SetPrimaryColor(Const aValue : TAlphaColor);
      Procedure SetSecondaryColor(Const aValue : TAlphaColor);
      Procedure SetOverlayColor(Const aValue : TAlphaColor);
      Procedure SetThickness(Const aValue : Single);
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoWaitsCatalog;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property PrimaryColor   : TAlphaColor Read FPrimaryColor   Write SetPrimaryColor;
      Property SecondaryColor : TAlphaColor Read FSecondaryColor Write SetSecondaryColor;
      Property OverlayColor   : TAlphaColor Read FOverlayColor   Write SetOverlayColor;
      Property Thickness      : Single      Read FThickness      Write SetThickness;
   End;

   TNeoRoleSettings = Class(TPersistent)
   Private
      FOnChanged   : TNotifyEvent;
      FModified    : Boolean;
      FPanels      : TNeoPanelsSettings;
      FButtons     : TNeoButtonsSettings;
      FTypography  : TNeoTypographySettings;
      FEdits       : TNeoEditsSettings;
      FBars        : TNeoBarsSettings;
      FIcons       : TNeoIconsSettings;
      FBadges      : TNeoBadgeSettings;
      FWaits       : TNeoWaitsSettings;
      FNaviBar     : TNeoNaviBarColors;
      FTitleBar    : TNeoTitleBarColors;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetPanels(Const aValue : TNeoPanelsSettings);
      Procedure SetButtons(Const aValue : TNeoButtonsSettings);
      Procedure SetTypography(Const aValue : TNeoTypographySettings);
      Procedure SetEdits(Const aValue : TNeoEditsSettings);
      Procedure SetBars(Const aValue : TNeoBarsSettings);
      Procedure SetIcons(Const aValue : TNeoIconsSettings);
      Procedure SetBadges(Const aValue : TNeoBadgeSettings);
      Procedure SetWaits(Const aValue : TNeoWaitsSettings);
      Procedure SetNaviBar(Const aValue : TNeoNaviBarColors);
      Procedure SetTitleBar(Const aValue : TNeoTitleBarColors);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;
      Procedure LoadFromDefinition(Const aDef : TNeoRoleDefinition);
      Procedure ApplyToDefinition(Var aDef : TNeoRoleDefinition; Const aAccent : Boolean = False);
      Property  Modified  : Boolean      Read FModified  Write FModified;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Panels     : TNeoPanelsSettings     Read FPanels     Write SetPanels;
      Property Buttons    : TNeoButtonsSettings    Read FButtons    Write SetButtons;
      Property Typography : TNeoTypographySettings Read FTypography Write SetTypography;
      Property Edits      : TNeoEditsSettings      Read FEdits      Write SetEdits;
      Property Bars       : TNeoBarsSettings       Read FBars       Write SetBars;
      Property Icons      : TNeoIconsSettings      Read FIcons      Write SetIcons;
      Property Badges     : TNeoBadgeSettings      Read FBadges     Write SetBadges;
      Property Waits      : TNeoWaitsSettings      Read FWaits      Write SetWaits;
      Property NaviBar    : TNeoNaviBarColors      Read FNaviBar    Write SetNaviBar;
      Property TitleBar   : TNeoTitleBarColors    Read FTitleBar   Write SetTitleBar;
   End;

   TNeoThemeCustomColors = Class(TPersistent)
   Private
      FOnChanged     : TNotifyEvent;
      FRoleMain      : TNeoRoleSettings;
      FRolePrimary   : TNeoRoleSettings;
      FRoleSecondary : TNeoRoleSettings;
      FRoleAccent    : TNeoRoleSettings;
      FDivider       : TAlphaColor;
      FOverlay       : TAlphaColor;
      FColorList     : TNeoColorsList;
      Procedure SubChanged(aSender : TObject);
      Procedure Changed;
      Procedure SetRoleMain(Const aValue : TNeoRoleSettings);
      Procedure SetRolePrimary(Const aValue : TNeoRoleSettings);
      Procedure SetRoleSecondary(Const aValue : TNeoRoleSettings);
      Procedure SetRoleAccent(Const aValue : TNeoRoleSettings);
      Procedure SetDivider(Const aValue : TAlphaColor);
      Procedure SetOverlay(Const aValue : TAlphaColor);
      Procedure SetColorList(Const aValue : TNeoColorsList);
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Procedure   Assign(Source : TPersistent); Override;
      Procedure   PopulateDefaults(Const aIsDark : Boolean);
      Property    OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property RoleMain      : TNeoRoleSettings     Read FRoleMain      Write SetRoleMain;
      Property RolePrimary   : TNeoRoleSettings     Read FRolePrimary   Write SetRolePrimary;
      Property RoleSecondary : TNeoRoleSettings     Read FRoleSecondary Write SetRoleSecondary;
      Property RoleAccent    : TNeoRoleSettings     Read FRoleAccent    Write SetRoleAccent;

      Property Divider       : TAlphaColor           Read FDivider       Write SetDivider;
      Property Overlay       : TAlphaColor           Read FOverlay       Write SetOverlay;
      Property ColorList     : TNeoColorsList        Read FColorList     Write SetColorList;
   End;

   TNeoNeumorphismSpec = Record
      Palette    : TNeoNeuPalette;
      Depth      : TNeoNeuDepth;
      IconStyle  : TNeoNeuIconStyle;
      AccentFill : Boolean;
   End;

   TNeoNeumorphismSettings = Class(TPersistent)
   Private
      FOnChanged : TNotifyEvent;
      FPalette   : TNeoNeuPalette;
      FDepth     : TNeoNeuDepth;
      FIconStyle : TNeoNeuIconStyle;
      FAccentFill: Boolean;
      Procedure Changed;
      Procedure SetPalette   (Const aValue : TNeoNeuPalette);
      Procedure SetDepth     (Const aValue : TNeoNeuDepth);
      Procedure SetIconStyle (Const aValue : TNeoNeuIconStyle);
      Procedure SetAccentFill(Const aValue : Boolean);
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Function  Spec : TNeoNeumorphismSpec;
      Property  OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Palette    : TNeoNeuPalette   Read FPalette    Write SetPalette    Default TNeoNeuPalette.npSoftGray;
      Property Depth      : TNeoNeuDepth     Read FDepth      Write SetDepth      Default TNeoNeuDepth.ndNormal;
      Property IconStyle  : TNeoNeuIconStyle Read FIconStyle  Write SetIconStyle  Default TNeoNeuIconStyle.nisEngraved;
      Property AccentFill : Boolean          Read FAccentFill Write SetAccentFill Default False;
   End;

   TNeoThemeData = Class(TPersistent)
   Private
      FOnChanged    : TNotifyEvent;
      FColorsLight  : TNeoThemeCustomColors;
      FColorsDark   : TNeoThemeCustomColors;
      FNeumorphism  : TNeoNeumorphismSettings;
      Procedure   Changed(aSender : TObject);
      Procedure   SetColorsLight (const aValue : TNeoThemeCustomColors);
      Procedure   SetColorsDark  (const aValue : TNeoThemeCustomColors);
      Procedure   SetNeumorphism (const aValue : TNeoNeumorphismSettings);
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Procedure   Assign(Source : TPersistent); Override;
      Procedure   ResetToDefaults;
      Property    OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property ColorsLight : TNeoThemeCustomColors   Read FColorsLight Write SetColorsLight;
      Property ColorsDark  : TNeoThemeCustomColors   Read FColorsDark  Write SetColorsDark;
      Property Neumorphism : TNeoNeumorphismSettings Read FNeumorphism Write SetNeumorphism;
   End;

   TNeoAppThemeSettings = Class(TPersistent)
   Private
      [Weak] FOwner : TPersistent;
      FStyle        : TNeoThemeStyle;
      FMode         : TNeoThemeMode;
      FData         : TNeoThemeData;
      FOnChanged    : TNotifyEvent;
      Procedure DoChangedByData(aSender : TObject);
      Procedure SetStyle(const aValue : TNeoThemeStyle);
      Procedure SetMode (const aValue : TNeoThemeMode);
      Procedure SetData (const aValue : TNeoThemeData);
   Protected
      Procedure DoChanged; Virtual;
   Public
      Constructor Create(aOwner : TPersistent);
      Destructor  Destroy; Override;
      Procedure   Assign(Source : TPersistent); Override;
      Property    OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Published
      Property Style : TNeoThemeStyle Read FStyle Write SetStyle;
      Property Mode  : TNeoThemeMode  Read FMode  Write SetMode;
      Property Data  : TNeoThemeData  Read FData  Write SetData;
   End;

{ ============================================================================ }
{ TNeoTheme                                                                      }
{ ============================================================================ }

   TNeoTheme = Class(TObject)
   Private
      FStyle      : TNeoThemeStyle;
      FMode       : TNeoThemeMode;
      FColors     : TNeoColorTokens;
      FTypography : TNeoTypographyTokens;
      FShadows    : TNeoShadowTokens;
      FShapes      : TNeoShapeTokens;
      FMotion      : TNeoMotionScheme;
      FNeumorphism : TNeoNeumorphismSpec;
      FRoles       : Array[TNeoRole] Of TNeoRoleDefinition;

      Class Procedure BuildDefaultRolesForMode(Const aIsDark : Boolean;
         Out aRoles : TArray<TNeoRoleDefinition>; Out aDivider, aOverlay : TAlphaColor); Static;
      Procedure BuildFlat;
      Procedure BuildNeumorphism;
      Procedure BuildClaymorphism;
      Procedure BuildRoles;
      Procedure ApplyColors  (aData : TNeoThemeData);
      Procedure ApplyGeometry(aData : TNeoThemeData);
      Function  ResolveShadowPresetByElevation(aElevation : TNeoElevation) : TNeoShadowPreset;

      Function  GetPanels     : TNeoPanelsCatalog;
      Function  GetButtons    : TNeoButtonThemeSpec;
      Function  GetTypography : TNeoTypographyCatalog;
      Function  GetEdits      : TNeoEditsCatalog;
      Function  GetBars       : TNeoBarsCatalog;
      Function  GetDialogs    : TNeoDialogsCatalog;
      Function  GetWaits      : TNeoWaitsCatalog;
      Function  GetBadges     : TNeoBadgeSpec;
   Protected
      Procedure ApplyShadowPreset(aControl : TNeoCoreControl; aPreset : TNeoShadowPreset);
   Public
      Constructor Create(aStyle : TNeoThemeStyle; aMode : TNeoThemeMode; aData : TNeoThemeData = Nil);
      Destructor Destroy; Override;

      { Aplicação nos controles }
      Procedure ApplyTo      (aControl : TNeoCoreControl);
      Procedure ApplyToForm  (aForm    : TNeoCustomForm);

      Function PressedFill(aFill : TAlphaColor) : TAlphaColor;

      { Acesso aos 4 Papéis Globais }
      Function ActiveRole(Const aRole : TNeoRole) : TNeoRoleDefinition;
      Function Role      (Const aRole : TNeoRole) : TNeoRoleDefinition;
      Procedure ToggleMode;

      Property Roles[Const aRole : TNeoRole] : TNeoRoleDefinition Read ActiveRole;
      Property Panels     : TNeoPanelsCatalog     Read GetPanels;
      Property Buttons    : TNeoButtonThemeSpec   Read GetButtons;
      Property Typography : TNeoTypographyCatalog Read GetTypography;
      Property Edits      : TNeoEditsCatalog      Read GetEdits;
      Property Bars       : TNeoBarsCatalog       Read GetBars;
      Property Dialogs    : TNeoDialogsCatalog    Read GetDialogs;
      Property Waits      : TNeoWaitsCatalog      Read GetWaits;
      Property Badges     : TNeoBadgeSpec         Read GetBadges;

      { Acesso aos tokens }
      Property Colors     : TNeoColorTokens       Read FColors;
      Property TypographyTokens : TNeoTypographyTokens Read FTypography;
      Property Shadows    : TNeoShadowTokens      Read FShadows;
      Property ShadowPresetByElevation[aElevation : TNeoElevation] : TNeoShadowPreset Read ResolveShadowPresetByElevation;
      Property Shapes     : TNeoShapeTokens       Read FShapes;
      Property Motion     : TNeoMotionScheme      Read FMotion;
      Property Style       : TNeoThemeStyle      Read FStyle;
      Property Mode        : TNeoThemeMode       Read FMode;
      Property Neumorphism : TNeoNeumorphismSpec Read FNeumorphism;
   End;

{ ============================================================================ }
{ TNeoThemeManager — Singleton                                                   }
{ ============================================================================ }

   TNeoThemeManager = Class(TObject)
   Private
      FTheme          : TNeoTheme;
      FData           : TNeoThemeData;

      FOnThemeChanged : TNotifyEvent;

      Class Var FInstance : TNeoThemeManager;

      Constructor CreatePrivate;
   Public
      Destructor Destroy; Override;

      Class Function  Instance        : TNeoThemeManager;
      Class Procedure FreeInstance; Reintroduce;

      Procedure SetTheme      (aStyle : TNeoThemeStyle; aMode : TNeoThemeMode; aData : TNeoThemeData = Nil);
      Procedure SetNeuPalette (Const aPalette : TNeoNeuPalette);
      Procedure ToggleMode;

      Property Theme          : TNeoTheme     Read FTheme;
      Property OnThemeChanged : TNotifyEvent Read FOnThemeChanged Write FOnThemeChanged;
   End;

{ Acesso global oficial }
Function NeoTheme : TNeoTheme;

Implementation

Uses
   System.Math,
   NeoUI.PubSub,
   NeoUI.CoreShape,
   NeoUI.Style.Neumorphism;

{ ============================================================================ }
{ Helpers internos                                                              }
{ ============================================================================ }

Function MakeShadow(aColor   : TAlphaColor;
                    aBlur    : Single;
                    aOffsetX : Single;
                    aOffsetY : Single;
                    aInner   : Boolean) : TNeoShadow;
Begin
Result.Color   := aColor;
Result.Blur    := aBlur;
Result.OffsetX := aOffsetX;
Result.OffsetY := aOffsetY;
Result.Spread  := 0;
Result.Inner   := aInner;
End;

{ ============================================================================ }
{ Sub-classes de Cores                                                          }
{ ============================================================================ }

Constructor TNeoTitleBarColors.Create;
Begin
Inherited Create;
FBackground := TNeoBackgroundSettings.Create;
FButtons    := TNeoButtonVisualStateSettings.Create;
FTitle      := TNeoFontSettings.Create;
FBadges     := TNeoBadgeSettings.Create;
FBackground.OnChanged := SubChanged;
FButtons.OnChanged    := SubChanged;
FTitle.OnChanged      := SubChanged;
FBadges.OnChanged     := SubChanged;
End;

Destructor TNeoTitleBarColors.Destroy;
Begin
FBackground.Free;
FButtons.Free;
FTitle.Free;
FBadges.Free;
Inherited;
End;

Procedure TNeoTitleBarColors.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoTitleBarColors.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoTitleBarColors.Assign(Source : TPersistent);
Var
   LSrc : TNeoTitleBarColors;
Begin
If Source Is TNeoTitleBarColors Then
   Begin
   LSrc := TNeoTitleBarColors(Source);
   FBackground.Assign(LSrc.FBackground);
   FButtons.Assign(LSrc.FButtons);
   FTitle.Assign(LSrc.FTitle);
   FBadges.Assign(LSrc.FBadges);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoTitleBarColors.SetBackground(Const aValue : TNeoBackgroundSettings);
Begin If aValue <> Nil Then FBackground.Assign(aValue); End;

Procedure TNeoTitleBarColors.SetButtons(Const aValue : TNeoButtonVisualStateSettings);
Begin If aValue <> Nil Then FButtons.Assign(aValue); End;

Procedure TNeoTitleBarColors.SetTitle(Const aValue : TNeoFontSettings);
Begin If aValue <> Nil Then FTitle.Assign(aValue); End;

Procedure TNeoTitleBarColors.SetBadges(Const aValue : TNeoBadgeSettings);
Begin If aValue <> Nil Then FBadges.Assign(aValue); End;

Function TNeoTitleBarColors.Spec : TNeoTitleBarSpec;
Begin
Result.Background := FBackground.Spec;
Result.Buttons    := FButtons.State;
Result.Title      := FTitle.Spec;
Result.Badges     := FBadges.Spec;
End;

Constructor TNeoColorsList.Create;
Begin
Inherited Create;
SetLightDefaults;
End;

Procedure TNeoColorsList.SetLightDefaults;
Begin
{ Paleta categórica moderna (Slate & Deep Navy + semânticos harmonizados) }
FColor00 := $FF1E3A5F; FColor01 := $FF2563EB; FColor02 := $FF10B981; FColor03 := $FFF59E0B;
FColor04 := $FFEF4444; FColor05 := $FF8B5CF6; FColor06 := $FF06B6D4; FColor07 := $FFEC4899;
FColor08 := $FF14B8A6; FColor09 := $FFF97316; FColor10 := $FF6366F1; FColor11 := $FF84CC16;
FColor12 := $FF0EA5E9; FColor13 := $FFA855F7; FColor14 := $FF22C55E; FColor15 := $FF64748B;
Changed;
End;

Procedure TNeoColorsList.SetDarkDefaults;
Begin
{ Paleta categórica luminosa com alto contraste para Dark Mode (Slate 900/950) }
FColor00 := $FF60A5FA; FColor01 := $FF34D399; FColor02 := $FFFBBF24; FColor03 := $FFF87171;
FColor04 := $FFA78BFA; FColor05 := $FF22D3EE; FColor06 := $FFF472B6; FColor07 := $FF2DD4BF;
FColor08 := $FFFB923C; FColor09 := $FF818CF8; FColor10 := $FFA3E635; FColor11 := $FF38BDF8;
FColor12 := $FFC084FC; FColor13 := $FF4ADE80; FColor14 := $FF94A3B8; FColor15 := $FF3B82F6;
Changed;
End;

 Procedure TNeoColorsList.Changed;
 Begin
 If Assigned(FOnChanged) Then FOnChanged(Self);
 End;

 Procedure TNeoColorsList.SetColor00 (Const aValue : TAlphaColor); Begin If FColor00 <> aValue Then Begin FColor00 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor01 (Const aValue : TAlphaColor); Begin If FColor01 <> aValue Then Begin FColor01 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor02 (Const aValue : TAlphaColor); Begin If FColor02 <> aValue Then Begin FColor02 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor03 (Const aValue : TAlphaColor); Begin If FColor03 <> aValue Then Begin FColor03 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor04 (Const aValue : TAlphaColor); Begin If FColor04 <> aValue Then Begin FColor04 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor05 (Const aValue : TAlphaColor); Begin If FColor05 <> aValue Then Begin FColor05 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor06 (Const aValue : TAlphaColor); Begin If FColor06 <> aValue Then Begin FColor06 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor07 (Const aValue : TAlphaColor); Begin If FColor07 <> aValue Then Begin FColor07 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor08 (Const aValue : TAlphaColor); Begin If FColor08 <> aValue Then Begin FColor08 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor09 (Const aValue : TAlphaColor); Begin If FColor09 <> aValue Then Begin FColor09 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor10 (Const aValue : TAlphaColor); Begin If FColor10 <> aValue Then Begin FColor10 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor11 (Const aValue : TAlphaColor); Begin If FColor11 <> aValue Then Begin FColor11 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor12 (Const aValue : TAlphaColor); Begin If FColor12 <> aValue Then Begin FColor12 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor13 (Const aValue : TAlphaColor); Begin If FColor13 <> aValue Then Begin FColor13 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor14 (Const aValue : TAlphaColor); Begin If FColor14 <> aValue Then Begin FColor14 := aValue; Changed; End; End;
 Procedure TNeoColorsList.SetColor15 (Const aValue : TAlphaColor); Begin If FColor15 <> aValue Then Begin FColor15 := aValue; Changed; End; End;

 Procedure TNeoColorsList.Assign(Source : TPersistent);
 Var
    LSrc : TNeoColorsList;
 Begin
 If (Source <> Nil) And (Source Is TNeoColorsList) Then
    Begin
    LSrc := TNeoColorsList (Source);
    FColor00 := LSrc.FColor00; FColor01 := LSrc.FColor01; FColor02 := LSrc.FColor02; FColor03 := LSrc.FColor03;
    FColor04 := LSrc.FColor04; FColor05 := LSrc.FColor05; FColor06 := LSrc.FColor06; FColor07 := LSrc.FColor07;
    FColor08 := LSrc.FColor08; FColor09 := LSrc.FColor09; FColor10 := LSrc.FColor10; FColor11 := LSrc.FColor11;
    FColor12 := LSrc.FColor12; FColor13 := LSrc.FColor13; FColor14 := LSrc.FColor14; FColor15 := LSrc.FColor15;
    Changed;
    End
 Else If Source <> Nil Then
    Inherited Assign(Source);
 End;

{ TNeoIDERadius }

Constructor TNeoIDERadius.Create;
Begin
Inherited Create;
FData := TNeoRadius.Create(0);
End;

Procedure TNeoIDERadius.Changed;
Begin
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Procedure TNeoIDERadius.Assign(Source : TPersistent);
Var
   LSrc : TNeoIDERadius;
Begin
If Source Is TNeoIDERadius Then
   Begin
   LSrc  := TNeoIDERadius(Source);
   FData := LSrc.FData;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoIDERadius.SetTopLeft(Const aValue : Single);
Begin
If FData.TopLeft <> aValue Then
   Begin
   FData.TopLeft := aValue;
   Changed;
   End;
End;

Procedure TNeoIDERadius.SetTopRight(Const aValue : Single);
Begin
If FData.TopRight <> aValue Then
   Begin
   FData.TopRight := aValue;
   Changed;
   End;
End;

Procedure TNeoIDERadius.SetBottomRight(Const aValue : Single);
Begin
If FData.BottomRight <> aValue Then
   Begin
   FData.BottomRight := aValue;
   Changed;
   End;
End;

Procedure TNeoIDERadius.SetBottomLeft(Const aValue : Single);
Begin
If FData.BottomLeft <> aValue Then
   Begin
   FData.BottomLeft := aValue;
   Changed;
   End;
End;

{ TNeoBackgroundSettings }

Constructor TNeoBackgroundSettings.Create;
Begin
Inherited Create;
FColor       := TAlphaColors.Null;
FBorderColor := TAlphaColors.Lightgray;
FThickness   := 0;
FRadius      := 0;
FRadiusMulti := TNeoIDERadius.Create;
FRadiusMulti.OnChanged := SubChanged;
FElevation   := 0;
End;

Destructor TNeoBackgroundSettings.Destroy;
Begin
FRadiusMulti.Free;
Inherited Destroy;
End;

Procedure TNeoBackgroundSettings.SubChanged(aSender : TObject);
Begin
If FRadiusMulti.Data.IsUniform Then
   FRadius := FRadiusMulti.Data.TopLeft
Else
   FRadius := 0;
Changed;
End;

Procedure TNeoBackgroundSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoBackgroundSettings;
Begin
If Source Is TNeoBackgroundSettings Then
   Begin
   LSrc         := TNeoBackgroundSettings(Source);
   FColor       := LSrc.FColor;
   FBorderColor := LSrc.FBorderColor;
   FThickness   := LSrc.FThickness;
   FRadius      := LSrc.FRadius;
   If (LSrc.FRadiusMulti <> Nil) And (Not LSrc.FRadiusMulti.Data.IsEmpty) Then
      FRadiusMulti.Assign(LSrc.FRadiusMulti)
   Else If FRadiusMulti <> Nil Then
      Begin
      FRadiusMulti.FData.TopLeft     := FRadius;
      FRadiusMulti.FData.TopRight    := FRadius;
      FRadiusMulti.FData.BottomRight := FRadius;
      FRadiusMulti.FData.BottomLeft  := FRadius;
      End;
   FElevation   := LSrc.FElevation;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoBackgroundSettings.Changed;
Begin
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Procedure TNeoBackgroundSettings.SetColor(Const aValue : TAlphaColor);
Begin
If FColor <> aValue Then
   Begin
   FColor := aValue;
   Changed;
   End;
End;

Procedure TNeoBackgroundSettings.SetBorderColor(Const aValue : TAlphaColor);
Begin
If FBorderColor <> aValue Then
   Begin
   FBorderColor := aValue;
   Changed;
   End;
End;

Procedure TNeoBackgroundSettings.SetThickness(Const aValue : Single);
Begin
If FThickness <> aValue Then
   Begin
   FThickness := aValue;
   Changed;
   End;
End;

Procedure TNeoBackgroundSettings.SetRadius(Const aValue : Single);
Begin
If FRadius <> aValue Then
   Begin
   FRadius := aValue;
   If FRadiusMulti <> Nil Then
      Begin
      FRadiusMulti.FData.TopLeft     := aValue;
      FRadiusMulti.FData.TopRight    := aValue;
      FRadiusMulti.FData.BottomRight := aValue;
      FRadiusMulti.FData.BottomLeft  := aValue;
      End;
   Changed;
   End;
End;

Procedure TNeoBackgroundSettings.SetRadiusMulti(Const aValue : TNeoIDERadius);
Begin
If aValue <> Nil Then
   FRadiusMulti.Assign(aValue);
End;

Procedure TNeoBackgroundSettings.SetElevation(Const aValue : Single);
Begin
If FElevation <> aValue Then
   Begin
   FElevation := aValue;
   Changed;
   End;
End;

Function TNeoBackgroundSettings.Spec : TNeoBackgroundSpec;
Begin
Result.Color       := FColor;
Result.BorderColor := FBorderColor;
Result.Thickness   := FThickness;
Result.Radius      := FRadius;
Result.Corners     := FRadiusMulti.Data;
Result.Elevation   := FElevation;
End;

{ TNeoShadowSettings }

Constructor TNeoShadowSettings.Create;
Begin
Inherited Create;
FColor   := $55000000;
FBlur    := 4;
FOffsetX := 0;
FOffsetY := 2;
FSpread  := 0;
FInner   := False;
End;

Procedure TNeoShadowSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoShadowSettings;
Begin
If Source Is TNeoShadowSettings Then
   Begin
   LSrc := TNeoShadowSettings(Source);
   FColor   := LSrc.FColor;
   FBlur    := LSrc.FBlur;
   FOffsetX := LSrc.FOffsetX;
   FOffsetY := LSrc.FOffsetY;
   FSpread  := LSrc.FSpread;
   FInner   := LSrc.FInner;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoShadowSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoShadowSettings.SetColor(Const aValue : TAlphaColor);
Begin
If FColor <> aValue Then Begin FColor := aValue; Changed; End;
End;

Procedure TNeoShadowSettings.SetBlur(Const aValue : Single);
Begin
If FBlur <> aValue Then Begin FBlur := aValue; Changed; End;
End;

Procedure TNeoShadowSettings.SetOffsetX(Const aValue : Single);
Begin
If FOffsetX <> aValue Then Begin FOffsetX := aValue; Changed; End;
End;

Procedure TNeoShadowSettings.SetOffsetY(Const aValue : Single);
Begin
If FOffsetY <> aValue Then Begin FOffsetY := aValue; Changed; End;
End;

Procedure TNeoShadowSettings.SetSpread(Const aValue : Single);
Begin
If FSpread <> aValue Then Begin FSpread := aValue; Changed; End;
End;

Procedure TNeoShadowSettings.SetInner(Const aValue : Boolean);
Begin
If FInner <> aValue Then Begin FInner := aValue; Changed; End;
End;

Function TNeoShadowSettings.Spec : TNeoShadowSpec;
Begin
Result.Color   := FColor;
Result.Blur    := FBlur;
Result.OffsetX := FOffsetX;
Result.OffsetY := FOffsetY;
Result.Spread  := FSpread;
Result.Inner   := FInner;
End;

{ TNeoPanelSettings }

Constructor TNeoPanelSettings.Create;
Begin
Inherited Create;
FBackground := TNeoBackgroundSettings.Create;
FShadow     := TNeoShadowSettings.Create;
FShadow.Color   := $80D3D3D3;
FShadow.Blur    := 12;
FShadow.OffsetX := 0;
FShadow.OffsetY := 4;
FShadow.Spread  := 0;
FShadow.Inner   := False;
FBackground.OnChanged := SubChanged;
FShadow.OnChanged     := SubChanged;
End;

Destructor TNeoPanelSettings.Destroy;
Begin
FBackground.Free;
FShadow.Free;
Inherited Destroy;
End;

Procedure TNeoPanelSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoPanelSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoPanelSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoPanelSettings;
Begin
If Source Is TNeoPanelSettings Then
   Begin
   LSrc := TNeoPanelSettings(Source);
   FBackground.Assign(LSrc.FBackground);
   FShadow.Assign(LSrc.FShadow);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoPanelSettings.SetBackground(Const aValue : TNeoBackgroundSettings);
Begin
If aValue <> Nil Then FBackground.Assign(aValue);
End;

Procedure TNeoPanelSettings.SetShadow(Const aValue : TNeoShadowSettings);
Begin
If aValue <> Nil Then FShadow.Assign(aValue);
End;

Function TNeoPanelSettings.Spec : TNeoPanelSurfaceSpec;
Begin
Result.Background := FBackground.Spec;
Result.Shadow     := FShadow.Spec;
End;

{ TNeoFontSettings }

Constructor TNeoFontSettings.Create;
Begin
Inherited Create;
FFontFamily := 'Inter';
FSize       := 14;
FColor      := TAlphaColors.Black;
FWeight     := TNeoTextFontWeight.Normal;
FSlant      := TSkFontSlant.Upright;
End;

Procedure TNeoFontSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoFontSettings;
Begin
If Source Is TNeoFontSettings Then
   Begin
   LSrc := TNeoFontSettings(Source);
   FFontFamily := LSrc.FFontFamily;
   FSize       := LSrc.FSize;
   FColor      := LSrc.FColor;
   FWeight     := LSrc.FWeight;
   FSlant      := LSrc.FSlant;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoFontSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoFontSettings.SetFontFamily(Const aValue : String);
Begin
If FFontFamily <> aValue Then Begin FFontFamily := aValue; Changed; End;
End;

Procedure TNeoFontSettings.SetSize(Const aValue : Single);
Begin
If FSize <> aValue Then Begin FSize := aValue; Changed; End;
End;

Procedure TNeoFontSettings.SetColor(Const aValue : TAlphaColor);
Begin
If FColor <> aValue Then Begin FColor := aValue; Changed; End;
End;

Procedure TNeoFontSettings.SetWeight(Const aValue : TNeoTextFontWeight);
Begin
If FWeight <> aValue Then Begin FWeight := aValue; Changed; End;
End;

Procedure TNeoFontSettings.SetSlant(Const aValue : TSkFontSlant);
Begin
If FSlant <> aValue Then Begin FSlant := aValue; Changed; End;
End;

Function TNeoFontSettings.Spec : TNeoFontSpec;
Begin
Result.FontFamily := FFontFamily;
Result.Size       := FSize;
Result.Color      := FColor;
Result.Weight     := FWeight;
Result.Slant      := FSlant;
End;

{ TNeoIconSettings }

Constructor TNeoIconSettings.Create;
Begin
Inherited Create;
FFill        := TAlphaColors.Gray;
FStroke      := TAlphaColors.Null;
FThickness   := 0;
FSize        := 0.6;
End;

Procedure TNeoIconSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoIconSettings;
Begin
If Source Is TNeoIconSettings Then
   Begin
   LSrc := TNeoIconSettings(Source);
   FFill        := LSrc.FFill;
   FStroke      := LSrc.FStroke;
   FThickness   := LSrc.FThickness;
   FSize        := LSrc.FSize;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoIconSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoIconSettings.SetFill(Const aValue : TAlphaColor);
Begin
If FFill <> aValue Then Begin FFill := aValue; Changed; End;
End;

Procedure TNeoIconSettings.SetStroke(Const aValue : TAlphaColor);
Begin
If FStroke <> aValue Then Begin FStroke := aValue; Changed; End;
End;

Procedure TNeoIconSettings.SetThickness(Const aValue : Single);
Begin
If FThickness <> aValue Then Begin FThickness := aValue; Changed; End;
End;

Procedure TNeoIconSettings.SetSize(Const aValue : Single);
Var
   LVal : Single;
Begin
LVal := aValue;
If LVal > 1.0 Then
   LVal := LVal / 100.0;
LVal := EnsureRange(LVal, 0.0, 1.0);
If FSize <> LVal Then
   Begin
   FSize    := LVal;
   Changed;
   End;
End;

Function TNeoIconSettings.Spec : TNeoIconSpec;
Begin
Result.Fill        := FFill;
Result.Stroke      := FStroke;
Result.Thickness := FThickness;
Result.Size        := FSize;
End;

{ ============================================================================ }
{ TNeoIconsSettings                                                            }
{ ============================================================================ }

Constructor TNeoIconsSettings.Create;
Begin
Inherited Create;
FStandard := TNeoIconSettings.Create;
FText     := TNeoIconSettings.Create;

FStandard.OnChanged := SubChanged;
FText.OnChanged     := SubChanged;
End;

Destructor TNeoIconsSettings.Destroy;
Begin
FStandard.Free;
FText.Free;
Inherited Destroy;
End;

Procedure TNeoIconsSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoIconsSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoIconsSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoIconsSettings;
Begin
If Source Is TNeoIconsSettings Then
   Begin
   LSrc := TNeoIconsSettings(Source);
   FStandard.Assign(LSrc.FStandard);
   FText.Assign(LSrc.FText);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Function TNeoIconsSettings.Catalog : TNeoIconsCatalog;
Begin
Result.Standard := FStandard.Spec;
Result.Text     := FText.Spec;
End;

Procedure TNeoIconsSettings.SetStandard(Const aValue : TNeoIconSettings);
Begin
If aValue <> Nil Then FStandard.Assign(aValue);
End;

Procedure TNeoIconsSettings.SetText(Const aValue : TNeoIconSettings);
Begin
If aValue <> Nil Then FText.Assign(aValue);
End;

{ TNeoPanelsSettings }

Constructor TNeoPanelsSettings.Create;
Begin
Inherited Create;
FMain       := TNeoPanelSettings.Create;
FPrimary    := TNeoPanelSettings.Create;
FSecondary  := TNeoPanelSettings.Create;
FAccent     := TNeoPanelSettings.Create;
FMain.OnChanged      := SubChanged;
FPrimary.OnChanged   := SubChanged;
FSecondary.OnChanged := SubChanged;
FAccent.OnChanged    := SubChanged;
End;

Destructor TNeoPanelsSettings.Destroy;
Begin
FMain.Free;
FPrimary.Free;
FSecondary.Free;
FAccent.Free;
Inherited Destroy;
End;

Procedure TNeoPanelsSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoPanelsSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoPanelsSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoPanelsSettings;
Begin
If Source Is TNeoPanelsSettings Then
   Begin
   LSrc := TNeoPanelsSettings(Source);
   FMain.Assign(LSrc.FMain);
   FPrimary.Assign(LSrc.FPrimary);
   FSecondary.Assign(LSrc.FSecondary);
   FAccent.Assign(LSrc.FAccent);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoPanelsSettings.SetMain(Const aValue : TNeoPanelSettings);
Begin
If aValue <> Nil Then FMain.Assign(aValue);
End;

Procedure TNeoPanelsSettings.SetPrimary(Const aValue : TNeoPanelSettings);
Begin
If aValue <> Nil Then FPrimary.Assign(aValue);
End;

Procedure TNeoPanelsSettings.SetSecondary(Const aValue : TNeoPanelSettings);
Begin
If aValue <> Nil Then FSecondary.Assign(aValue);
End;

Procedure TNeoPanelsSettings.SetAccent(Const aValue : TNeoPanelSettings);
Begin
If aValue <> Nil Then FAccent.Assign(aValue);
End;

Function TNeoPanelsSettings.Catalog : TNeoPanelsCatalog;
Begin
Result.Main      := FMain.Spec;
Result.Primary   := FPrimary.Spec;
Result.Secondary := FSecondary.Spec;
Result.Accent    := FAccent.Spec;
End;

{ TNeoBadgeSettings }

Constructor TNeoBadgeSettings.Create;
Begin
Inherited Create;
FColor       := TAlphaColors.Red;
FTextColor   := TAlphaColors.White;
FBorderColor := TAlphaColors.Null;
FThickness   := 0;
FSize        := 20;
FFontSize    := 12;
End;

Procedure TNeoBadgeSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoBadgeSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoBadgeSettings;
Begin
If Source Is TNeoBadgeSettings Then
   Begin
   LSrc := TNeoBadgeSettings(Source);
   FColor       := LSrc.FColor;
   FTextColor   := LSrc.FTextColor;
   FBorderColor := LSrc.FBorderColor;
   FThickness   := LSrc.FThickness;
   FSize        := LSrc.FSize;
   FFontSize    := LSrc.FFontSize;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoBadgeSettings.SetColor(Const aValue : TAlphaColor);
Begin
If FColor <> aValue Then
   Begin
   FColor := aValue;
   Changed;
   End;
End;

Procedure TNeoBadgeSettings.SetTextColor(Const aValue : TAlphaColor);
Begin
If FTextColor <> aValue Then
   Begin
   FTextColor := aValue;
   Changed;
   End;
End;

Procedure TNeoBadgeSettings.SetBorderColor(Const aValue : TAlphaColor);
Begin
If FBorderColor <> aValue Then
   Begin
   FBorderColor := aValue;
   Changed;
   End;
End;

Procedure TNeoBadgeSettings.SetThickness(Const aValue : Single);
Begin
If FThickness <> aValue Then
   Begin
   FThickness := aValue;
   Changed;
   End;
End;

Procedure TNeoBadgeSettings.SetSize(Const aValue : Single);
Begin
If FSize <> aValue Then
   Begin
   FSize := aValue;
   Changed;
   End;
End;

Procedure TNeoBadgeSettings.SetFontSize(Const aValue : Single);
Begin
If FFontSize <> aValue Then
   Begin
   FFontSize := aValue;
   Changed;
   End;
End;

Function TNeoBadgeSettings.Spec : TNeoBadgeSpec;
Begin
Result.Color       := FColor;
Result.TextColor   := FTextColor;
Result.BorderColor := FBorderColor;
Result.Thickness   := FThickness;
Result.Size        := FSize;
Result.FontSize    := FFontSize;
End;

{ TNeoWaitsSettings }

Constructor TNeoWaitsSettings.Create;
Begin
Inherited Create;
FPrimaryColor   := TAlphaColors.Null;
FSecondaryColor := TAlphaColors.Null;
FOverlayColor   := TAlphaColors.Null;
FThickness      := 0;
End;

Procedure TNeoWaitsSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoWaitsSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoWaitsSettings;
Begin
If Source Is TNeoWaitsSettings Then
   Begin
   LSrc := TNeoWaitsSettings(Source);
   FPrimaryColor   := LSrc.FPrimaryColor;
   FSecondaryColor := LSrc.FSecondaryColor;
   FOverlayColor   := LSrc.FOverlayColor;
   FThickness      := LSrc.FThickness;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoWaitsSettings.SetPrimaryColor(Const aValue : TAlphaColor);
Begin
If FPrimaryColor <> aValue Then
   Begin
   FPrimaryColor := aValue;
   Changed;
   End;
End;

Procedure TNeoWaitsSettings.SetSecondaryColor(Const aValue : TAlphaColor);
Begin
If FSecondaryColor <> aValue Then
   Begin
   FSecondaryColor := aValue;
   Changed;
   End;
End;

Procedure TNeoWaitsSettings.SetOverlayColor(Const aValue : TAlphaColor);
Begin
If FOverlayColor <> aValue Then
   Begin
   FOverlayColor := aValue;
   Changed;
   End;
End;

Procedure TNeoWaitsSettings.SetThickness(Const aValue : Single);
Begin
If FThickness <> aValue Then
   Begin
   FThickness := aValue;
   Changed;
   End;
End;

Function TNeoWaitsSettings.Spec : TNeoWaitsCatalog;
Begin
Result.PrimaryColor   := FPrimaryColor;
Result.SecondaryColor := FSecondaryColor;
Result.OverlayColor   := FOverlayColor;
Result.Thickness      := FThickness;
End;

{ TNeoButtonVisualStateSettings }

Constructor TNeoButtonVisualStateSettings.Create;
Begin
Inherited Create;
FBackground := TNeoBackgroundSettings.Create;
FShadow     := TNeoShadowSettings.Create;
FText       := TNeoFontSettings.Create;
FIcon       := TNeoIconSettings.Create;
FBadge      := TNeoBadgeSettings.Create;
FBackground.OnChanged := SubChanged;
FShadow.OnChanged     := SubChanged;
FText.OnChanged       := SubChanged;
FIcon.OnChanged       := SubChanged;
FBadge.OnChanged      := SubChanged;
End;

Destructor TNeoButtonVisualStateSettings.Destroy;
Begin
FBackground.Free;
FShadow.Free;
FText.Free;
FIcon.Free;
FBadge.Free;
Inherited Destroy;
End;

Procedure TNeoButtonVisualStateSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoButtonVisualStateSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoButtonVisualStateSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoButtonVisualStateSettings;
Begin
If Source Is TNeoButtonVisualStateSettings Then
   Begin
   LSrc := TNeoButtonVisualStateSettings(Source);
   FBackground.Assign(LSrc.FBackground);
   FShadow.Assign(LSrc.FShadow);
   FText.Assign(LSrc.FText);
   FIcon.Assign(LSrc.FIcon);
   If LSrc.FBadge <> Nil Then
      FBadge.Assign(LSrc.FBadge);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoButtonVisualStateSettings.SetBackground(Const aValue : TNeoBackgroundSettings);
Begin
If aValue <> Nil Then FBackground.Assign(aValue);
End;

Procedure TNeoButtonVisualStateSettings.SetShadow(Const aValue : TNeoShadowSettings);
Begin
If aValue <> Nil Then FShadow.Assign(aValue);
End;

Procedure TNeoButtonVisualStateSettings.SetText(Const aValue : TNeoFontSettings);
Begin
If aValue <> Nil Then FText.Assign(aValue);
End;

Procedure TNeoButtonVisualStateSettings.SetIcon(Const aValue : TNeoIconSettings);
Begin
If aValue <> Nil Then FIcon.Assign(aValue);
End;

Procedure TNeoButtonVisualStateSettings.SetBadge(Const aValue : TNeoBadgeSettings);
Begin
If aValue <> Nil Then FBadge.Assign(aValue);
End;

Function TNeoButtonVisualStateSettings.State : TNeoButtonVisualState;
Begin
Result.Background := FBackground.Spec;
Result.Shadow     := FShadow.Spec;
Result.Text       := FText.Spec;
Result.Icon       := FIcon.Spec;
Result.Badge      := FBadge.Spec;
End;

{ TNeoButtonThemeSpecSettings }

Constructor TNeoButtonThemeSpecSettings.Create;
Begin
Inherited Create;
FNormal   := TNeoButtonVisualStateSettings.Create;
FHover    := TNeoButtonVisualStateSettings.Create;
FPressed  := TNeoButtonVisualStateSettings.Create;
FFocused  := TNeoButtonVisualStateSettings.Create;
FDisabled := TNeoButtonVisualStateSettings.Create;
FNormal.OnChanged   := SubChanged;
FHover.OnChanged    := SubChanged;
FPressed.OnChanged  := SubChanged;
FFocused.OnChanged  := SubChanged;
FDisabled.OnChanged := SubChanged;
End;

Destructor TNeoButtonThemeSpecSettings.Destroy;
Begin
FNormal.Free;
FHover.Free;
FPressed.Free;
FFocused.Free;
FDisabled.Free;
Inherited Destroy;
End;

Procedure TNeoButtonThemeSpecSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoButtonThemeSpecSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoButtonThemeSpecSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoButtonThemeSpecSettings;
Begin
If Source Is TNeoButtonThemeSpecSettings Then
   Begin
   LSrc := TNeoButtonThemeSpecSettings(Source);
   FNormal.Assign(LSrc.FNormal);
   FHover.Assign(LSrc.FHover);
   FPressed.Assign(LSrc.FPressed);
   FFocused.Assign(LSrc.FFocused);
   FDisabled.Assign(LSrc.FDisabled);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoButtonThemeSpecSettings.SetNormal(Const aValue : TNeoButtonVisualStateSettings);
Begin
If aValue <> Nil Then FNormal.Assign(aValue);
End;

Procedure TNeoButtonThemeSpecSettings.SetHover(Const aValue : TNeoButtonVisualStateSettings);
Begin
If aValue <> Nil Then FHover.Assign(aValue);
End;

Procedure TNeoButtonThemeSpecSettings.SetPressed(Const aValue : TNeoButtonVisualStateSettings);
Begin
If aValue <> Nil Then FPressed.Assign(aValue);
End;

Procedure TNeoButtonThemeSpecSettings.SetFocused(Const aValue : TNeoButtonVisualStateSettings);
Begin
If aValue <> Nil Then FFocused.Assign(aValue);
End;

Procedure TNeoButtonThemeSpecSettings.SetDisabled(Const aValue : TNeoButtonVisualStateSettings);
Begin
If aValue <> Nil Then FDisabled.Assign(aValue);
End;

Function TNeoButtonThemeSpecSettings.Spec : TNeoButtonThemeSpec;
Begin
Result.Normal   := FNormal.State;
Result.Hover    := FHover.State;
Result.Pressed  := FPressed.State;
Result.Focused  := FFocused.State;
Result.Disabled := FDisabled.State;
End;

{ TNeoButtonsSettings }

Function TNeoButtonsSettings.Catalog : TNeoButtonThemeSpec;
Begin
Result := Spec;
End;

{ TNeoTypographySettings }

Constructor TNeoTypographySettings.Create;
Begin
Inherited Create;
FTitle         := TNeoFontSettings.Create;
FSubtitle      := TNeoFontSettings.Create;
FBody          := TNeoFontSettings.Create;
FCaption       := TNeoFontSettings.Create;
FBgTransparent := TNeoBackgroundSettings.Create;
FBgFilled      := TNeoBackgroundSettings.Create;
FBgOutlined    := TNeoBackgroundSettings.Create;
FBgAccent      := TNeoBackgroundSettings.Create;

FTitle.OnChanged         := SubChanged;
FSubtitle.OnChanged      := SubChanged;
FBody.OnChanged          := SubChanged;
FCaption.OnChanged       := SubChanged;
FBgTransparent.OnChanged := SubChanged;
FBgFilled.OnChanged      := SubChanged;
FBgOutlined.OnChanged    := SubChanged;
FBgAccent.OnChanged      := SubChanged;

FBgTransparent.Color := TAlphaColors.Null;
   FBgTransparent.Thickness := 0;
FBgTransparent.Elevation := 0;
FBgTransparent.Radius := 0;

FBgFilled.Color := $FFF2F4F7;
   FBgFilled.Thickness := 0;
FBgFilled.Elevation := 0;
FBgFilled.Radius := 6;

FBgOutlined.Color := TAlphaColors.Null;
   FBgOutlined.BorderColor := TAlphaColors.Lightgray;
   FBgOutlined.Thickness := 1;
FBgOutlined.Elevation := 0;
FBgOutlined.Radius := 6;

FBgAccent.Color := $FF0066FF;
   FBgAccent.Thickness := 0;
FBgAccent.Elevation := 0;
FBgAccent.Radius := 6;

FFontFamily := 'Inter';
End;

Destructor TNeoTypographySettings.Destroy;
Begin
FTitle.Free;
FSubtitle.Free;
FBody.Free;
FCaption.Free;
FBgTransparent.Free;
FBgFilled.Free;
FBgOutlined.Free;
FBgAccent.Free;
Inherited Destroy;
End;

Procedure TNeoTypographySettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoTypographySettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoTypographySettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoTypographySettings;
Begin
If Source Is TNeoTypographySettings Then
   Begin
   LSrc := TNeoTypographySettings(Source);
   FTitle.Assign(LSrc.FTitle);
   FSubtitle.Assign(LSrc.FSubtitle);
   FBody.Assign(LSrc.FBody);
   FCaption.Assign(LSrc.FCaption);
   FBgTransparent.Assign(LSrc.FBgTransparent);
   FBgFilled.Assign(LSrc.FBgFilled);
   FBgOutlined.Assign(LSrc.FBgOutlined);
   FBgAccent.Assign(LSrc.FBgAccent);
   FFontFamily := LSrc.FFontFamily;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoTypographySettings.SetTitle(Const aValue : TNeoFontSettings);
Begin
If aValue <> Nil Then FTitle.Assign(aValue);
End;

Procedure TNeoTypographySettings.SetSubtitle(Const aValue : TNeoFontSettings);
Begin
If aValue <> Nil Then FSubtitle.Assign(aValue);
End;

Procedure TNeoTypographySettings.SetBody(Const aValue : TNeoFontSettings);
Begin
If aValue <> Nil Then FBody.Assign(aValue);
End;

Procedure TNeoTypographySettings.SetCaption(Const aValue : TNeoFontSettings);
Begin
If aValue <> Nil Then FCaption.Assign(aValue);
End;

Procedure TNeoTypographySettings.SetFontFamily(Const aValue : String);
Begin
If FFontFamily <> aValue Then Begin FFontFamily := aValue; Changed; End;
End;

Procedure TNeoTypographySettings.SetBgTransparent(Const aValue : TNeoBackgroundSettings);
Begin
If aValue <> Nil Then FBgTransparent.Assign(aValue);
End;

Procedure TNeoTypographySettings.SetBgFilled(Const aValue : TNeoBackgroundSettings);
Begin
If aValue <> Nil Then FBgFilled.Assign(aValue);
End;

Procedure TNeoTypographySettings.SetBgOutlined(Const aValue : TNeoBackgroundSettings);
Begin
If aValue <> Nil Then FBgOutlined.Assign(aValue);
End;

Procedure TNeoTypographySettings.SetBgAccent(Const aValue : TNeoBackgroundSettings);
Begin
If aValue <> Nil Then FBgAccent.Assign(aValue);
End;

Function TNeoTypographySettings.Catalog : TNeoTypographyCatalog;
Begin
Result.Title         := FTitle.Spec;
Result.Subtitle      := FSubtitle.Spec;
Result.Body          := FBody.Spec;
Result.Caption       := FCaption.Spec;
Result.FontFamily    := FFontFamily;
Result.BgTransparent := FBgTransparent.Spec;
Result.BgFilled      := FBgFilled.Spec;
Result.BgOutlined    := FBgOutlined.Spec;
Result.BgAccent      := FBgAccent.Spec;
Result.SizeDisplay   := 32;
Result.SizeHeading   := 24;
Result.SizeTitle     := 18;
Result.SizeBody      := 14;
Result.SizeCaption   := 11;
End;

{ TNeoEditVisualStateSettings }

Constructor TNeoEditVisualStateSettings.Create;
Begin
Inherited Create;
FBackground := TNeoBackgroundSettings.Create;
FBackground.OnChanged := SubChanged;
FTextColor   := TAlphaColors.Black;
FPromptColor := $FF98A2B3;
FHintColor   := $FF888888;
FIcon        := TNeoIconSettings.Create;
FIcon.OnChanged := SubChanged;
End;

Destructor TNeoEditVisualStateSettings.Destroy;
Begin
FBackground.Free;
FIcon.Free;
Inherited Destroy;
End;

Procedure TNeoEditVisualStateSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoEditVisualStateSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoEditVisualStateSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoEditVisualStateSettings;
Begin
If Source Is TNeoEditVisualStateSettings Then
   Begin
   LSrc := TNeoEditVisualStateSettings(Source);
   FBackground.Assign(LSrc.FBackground);
   FTextColor   := LSrc.FTextColor;
   FPromptColor := LSrc.FPromptColor;
   FHintColor   := LSrc.FHintColor;
   FIcon.Assign(LSrc.FIcon);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoEditVisualStateSettings.SetBackground(Const aValue : TNeoBackgroundSettings);
Begin
If aValue <> Nil Then FBackground.Assign(aValue);
End;

Procedure TNeoEditVisualStateSettings.SetTextColor(Const aValue : TAlphaColor);
Begin
If FTextColor <> aValue Then Begin FTextColor := aValue; Changed; End;
End;

Procedure TNeoEditVisualStateSettings.SetPromptColor(Const aValue : TAlphaColor);
Begin
If FPromptColor <> aValue Then Begin FPromptColor := aValue; Changed; End;
End;

Procedure TNeoEditVisualStateSettings.SetHintColor(Const aValue : TAlphaColor);
Begin
If FHintColor <> aValue Then Begin FHintColor := aValue; Changed; End;
End;

Procedure TNeoEditVisualStateSettings.SetIcon(Const aValue : TNeoIconSettings);
Begin
If aValue <> Nil Then FIcon.Assign(aValue);
End;

Function TNeoEditVisualStateSettings.State : TNeoEditVisualState;
Begin
Result.Background  := FBackground.Spec;
Result.TextColor   := FTextColor;
Result.PromptColor := FPromptColor;
Result.HintColor   := FHintColor;
Result.Icon        := FIcon.Spec;
End;

{ TNeoEditsSettings }

Constructor TNeoEditsSettings.Create;
Begin
Inherited Create;
FUnfocused := TNeoEditVisualStateSettings.Create;
FFocused   := TNeoEditVisualStateSettings.Create;
FWarning   := TNeoEditVisualStateSettings.Create;
FError     := TNeoEditVisualStateSettings.Create;
FDisabled  := TNeoEditVisualStateSettings.Create;
FFont      := TNeoFontSettings.Create;
FUnfocused.Background.Thickness := 1;
FFocused.Background.Thickness   := 2;
FWarning.Background.Thickness   := 1.5;
FError.Background.Thickness     := 1.5;
FDisabled.Background.Thickness  := 1;
FUnfocused.OnChanged := SubChanged;
FFocused.OnChanged   := SubChanged;
FWarning.OnChanged   := SubChanged;
FError.OnChanged     := SubChanged;
FDisabled.OnChanged  := SubChanged;
FFont.OnChanged      := SubChanged;
FRadius := 8;
End;

Destructor TNeoEditsSettings.Destroy;
Begin
FUnfocused.Free;
FFocused.Free;
FWarning.Free;
FError.Free;
FDisabled.Free;
FFont.Free;
Inherited Destroy;
End;

Procedure TNeoEditsSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoEditsSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoEditsSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoEditsSettings;
Begin
If Source Is TNeoEditsSettings Then
   Begin
   LSrc := TNeoEditsSettings(Source);
   FUnfocused.Assign(LSrc.FUnfocused);
   FFocused.Assign(LSrc.FFocused);
   FWarning.Assign(LSrc.FWarning);
   FError.Assign(LSrc.FError);
   FDisabled.Assign(LSrc.FDisabled);
   FFont.Assign(LSrc.FFont);
   FRadius := LSrc.FRadius;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoEditsSettings.SetUnfocused(Const aValue : TNeoEditVisualStateSettings);
Begin
If aValue <> Nil Then FUnfocused.Assign(aValue);
End;

Procedure TNeoEditsSettings.SetFocused(Const aValue : TNeoEditVisualStateSettings);
Begin
If aValue <> Nil Then FFocused.Assign(aValue);
End;

Procedure TNeoEditsSettings.SetWarning(Const aValue : TNeoEditVisualStateSettings);
Begin
If aValue <> Nil Then FWarning.Assign(aValue);
End;

Procedure TNeoEditsSettings.SetError(Const aValue : TNeoEditVisualStateSettings);
Begin
If aValue <> Nil Then FError.Assign(aValue);
End;

Procedure TNeoEditsSettings.SetDisabled(Const aValue : TNeoEditVisualStateSettings);
Begin
If aValue <> Nil Then FDisabled.Assign(aValue);
End;

Procedure TNeoEditsSettings.SetFont(Const aValue : TNeoFontSettings);
Begin
If aValue <> Nil Then FFont.Assign(aValue);
End;

Procedure TNeoEditsSettings.SetRadius(Const aValue : Single);
Begin
If FRadius <> aValue Then Begin FRadius := aValue; Changed; End;
End;

Function TNeoEditsSettings.Catalog : TNeoEditsCatalog;
Begin
Result.Unfocused := FUnfocused.State;
Result.Focused   := FFocused.State;
Result.Warning   := FWarning.State;
Result.Error     := FError.State;
Result.Disabled  := FDisabled.State;
Result.Font      := FFont.Spec;
Result.Radius    := FRadius;

If (Result.Unfocused.Background.BorderColor <> TAlphaColors.Null) And (Result.Unfocused.Background.Thickness <= 0) Then
   Result.Unfocused.Background.Thickness := 1;
If (Result.Focused.Background.BorderColor <> TAlphaColors.Null) And (Result.Focused.Background.Thickness <= 0) Then
   Result.Focused.Background.Thickness := 2;
If (Result.Warning.Background.BorderColor <> TAlphaColors.Null) And (Result.Warning.Background.Thickness <= 0) Then
   Result.Warning.Background.Thickness := 1.5;
If (Result.Error.Background.BorderColor <> TAlphaColors.Null) And (Result.Error.Background.Thickness <= 0) Then
   Result.Error.Background.Thickness := 1.5;
If (Result.Disabled.Background.BorderColor <> TAlphaColors.Null) And (Result.Disabled.Background.Thickness <= 0) Then
   Result.Disabled.Background.Thickness := 1;
End;

{ TNeoTrackVisualSpecSettings }

Constructor TNeoTrackVisualSpecSettings.Create;
Begin
Inherited Create;
FTrackColor       := $FFEAECF0;
FActiveTrackColor := $FF007AFF;
FThumbColor       := TAlphaColors.White;
FThumbSize        := 18;
FTrackThickness   := 4;
End;

Procedure TNeoTrackVisualSpecSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoTrackVisualSpecSettings;
Begin
If Source Is TNeoTrackVisualSpecSettings Then
   Begin
   LSrc := TNeoTrackVisualSpecSettings(Source);
   FTrackColor       := LSrc.FTrackColor;
   FActiveTrackColor := LSrc.FActiveTrackColor;
   FThumbColor       := LSrc.FThumbColor;
   FThumbSize        := LSrc.FThumbSize;
   FTrackThickness   := LSrc.FTrackThickness;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoTrackVisualSpecSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoTrackVisualSpecSettings.SetTrackColor(Const aValue : TAlphaColor);
Begin
If FTrackColor <> aValue Then Begin FTrackColor := aValue; Changed; End;
End;

Procedure TNeoTrackVisualSpecSettings.SetActiveTrackColor(Const aValue : TAlphaColor);
Begin
If FActiveTrackColor <> aValue Then Begin FActiveTrackColor := aValue; Changed; End;
End;

Procedure TNeoTrackVisualSpecSettings.SetThumbColor(Const aValue : TAlphaColor);
Begin
If FThumbColor <> aValue Then Begin FThumbColor := aValue; Changed; End;
End;

Procedure TNeoTrackVisualSpecSettings.SetThumbSize(Const aValue : Single);
Begin
If FThumbSize <> aValue Then Begin FThumbSize := aValue; Changed; End;
End;

Procedure TNeoTrackVisualSpecSettings.SetTrackThickness(Const aValue : Single);
Begin
If FTrackThickness <> aValue Then Begin FTrackThickness := aValue; Changed; End;
End;

Function TNeoTrackVisualSpecSettings.Spec : TNeoTrackVisualSpec;
Begin
Result.TrackColor       := FTrackColor;
Result.ActiveTrackColor := FActiveTrackColor;
Result.ThumbColor       := FThumbColor;
Result.ThumbBorder.BorderColor := FActiveTrackColor;
Result.ThumbBorder.Thickness := 1.5;
Result.ThumbSize        := FThumbSize;
Result.TrackThickness   := FTrackThickness;
End;

{ TNeoToggleVisualSpecSettings }

Constructor TNeoToggleVisualSpecSettings.Create;
Begin
Inherited Create;
FBoxColorUnchecked := $FFEAECF0;
FBoxColorChecked   := $FF007AFF;
FCheckMarkColor    := TAlphaColors.White;
FRadius            := 12;
End;

Procedure TNeoToggleVisualSpecSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoToggleVisualSpecSettings;
Begin
If Source Is TNeoToggleVisualSpecSettings Then
   Begin
   LSrc := TNeoToggleVisualSpecSettings(Source);
   FBoxColorUnchecked := LSrc.FBoxColorUnchecked;
   FBoxColorChecked   := LSrc.FBoxColorChecked;
   FCheckMarkColor    := LSrc.FCheckMarkColor;
   FRadius            := LSrc.FRadius;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoToggleVisualSpecSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoToggleVisualSpecSettings.SetBoxColorUnchecked(Const aValue : TAlphaColor);
Begin
If FBoxColorUnchecked <> aValue Then Begin FBoxColorUnchecked := aValue; Changed; End;
End;

Procedure TNeoToggleVisualSpecSettings.SetBoxColorChecked(Const aValue : TAlphaColor);
Begin
If FBoxColorChecked <> aValue Then Begin FBoxColorChecked := aValue; Changed; End;
End;

Procedure TNeoToggleVisualSpecSettings.SetCheckMarkColor(Const aValue : TAlphaColor);
Begin
If FCheckMarkColor <> aValue Then Begin FCheckMarkColor := aValue; Changed; End;
End;

Procedure TNeoToggleVisualSpecSettings.SetRadius(Const aValue : Single);
Begin
If FRadius <> aValue Then Begin FRadius := aValue; Changed; End;
End;

Function TNeoToggleVisualSpecSettings.Spec : TNeoToggleVisualSpec;
Begin
Result.BoxColorUnchecked := FBoxColorUnchecked;
Result.BoxColorChecked   := FBoxColorChecked;
Result.CheckMarkColor    := FCheckMarkColor;
Result.BorderUnchecked.BorderColor := $FFE5E5EA;
Result.BorderUnchecked.Thickness := 1;
Result.BorderChecked.BorderColor := FBoxColorChecked;
Result.BorderChecked.Thickness := 1;
Result.Radius            := FRadius;
End;

{ TNeoBarsSettings }

Constructor TNeoBarsSettings.Create;
Begin
Inherited Create;
FTrackBar   := TNeoTrackVisualSpecSettings.Create;
FProgress   := TNeoTrackVisualSpecSettings.Create;
FToggle     := TNeoToggleVisualSpecSettings.Create;
FPillSelect := TNeoTrackVisualSpecSettings.Create;
FIcons      := TNeoIconSettings.Create;
FTrackBar.OnChanged   := SubChanged;
FProgress.OnChanged   := SubChanged;
FToggle.OnChanged     := SubChanged;
FPillSelect.OnChanged := SubChanged;
FIcons.OnChanged      := SubChanged;
End;

Destructor TNeoBarsSettings.Destroy;
Begin
FIcons.Free;
FPillSelect.Free;
FTrackBar.Free;
FProgress.Free;
FToggle.Free;
Inherited Destroy;
End;

Procedure TNeoBarsSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoBarsSettings.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoBarsSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoBarsSettings;
Begin
If Source Is TNeoBarsSettings Then
   Begin
   LSrc := TNeoBarsSettings(Source);
   FTrackBar.Assign(LSrc.FTrackBar);
   FProgress.Assign(LSrc.FProgress);
   FToggle.Assign(LSrc.FToggle);
   FPillSelect.Assign(LSrc.FPillSelect);
   FIcons.Assign(LSrc.FIcons);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoBarsSettings.SetTrackBar(Const aValue : TNeoTrackVisualSpecSettings);
Begin
If aValue <> Nil Then FTrackBar.Assign(aValue);
End;

Procedure TNeoBarsSettings.SetProgress(Const aValue : TNeoTrackVisualSpecSettings);
Begin
If aValue <> Nil Then FProgress.Assign(aValue);
End;

Procedure TNeoBarsSettings.SetToggle(Const aValue : TNeoToggleVisualSpecSettings);
Begin
If aValue <> Nil Then FToggle.Assign(aValue);
End;

Procedure TNeoBarsSettings.SetPillSelect(Const aValue : TNeoTrackVisualSpecSettings);
Begin
If aValue <> Nil Then FPillSelect.Assign(aValue);
End;

Procedure TNeoBarsSettings.SetIcons(Const aValue : TNeoIconSettings);
Begin
If aValue <> Nil Then FIcons.Assign(aValue);
End;

Function TNeoBarsSettings.Catalog : TNeoBarsCatalog;
Begin
Result.TrackBar   := FTrackBar.Spec;
Result.Progress   := FProgress.Spec;
Result.Toggle     := FToggle.Spec;
Result.PillSelect := FPillSelect.Spec;
Result.Icons      := FIcons.Spec;
End;

{ TNeoIDENaviBarBadgeSettings }

Constructor TNeoIDENaviBarBadgeSettings.Create;
Begin
Inherited Create;
FHorzAlign   := TNeoBadgeAlignment.TrailingEdge;
FVertAlign   := TNeoBadgeAlignment.LeadingEdge;
FMidOnBorder := True;
FSize        := 0;
FColor       := TAlphaColorRec.Null;
FTextColor   := TAlphaColorRec.Null;
FBorderColor := TAlphaColorRec.Null;
FThickness   := 0;
FElevation   := 0;
End;

Procedure TNeoIDENaviBarBadgeSettings.Changed;
Begin
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Procedure TNeoIDENaviBarBadgeSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoIDENaviBarBadgeSettings;
Begin
If Source Is TNeoIDENaviBarBadgeSettings Then
   Begin
   LSrc := TNeoIDENaviBarBadgeSettings(Source);
   FHorzAlign   := LSrc.FHorzAlign;
   FVertAlign   := LSrc.FVertAlign;
   FMidOnBorder := LSrc.FMidOnBorder;
   FSize        := LSrc.FSize;
   FColor       := LSrc.FColor;
   FTextColor   := LSrc.FTextColor;
   FBorderColor := LSrc.FBorderColor;
   FThickness   := LSrc.FThickness;
   FElevation   := LSrc.FElevation;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Function TNeoIDENaviBarBadgeSettings.Spec : TNeoNaviBarBadgeSpec;
Begin
Result.HorzAlign   := FHorzAlign;
Result.VertAlign   := FVertAlign;
Result.MidOnBorder := FMidOnBorder;
Result.Size        := FSize;
Result.Color       := FColor;
Result.TextColor   := FTextColor;
Result.BorderColor := FBorderColor;
Result.Thickness   := FThickness;
Result.Elevation   := FElevation;
End;

Procedure TNeoIDENaviBarBadgeSettings.SetHorzAlign(Const aValue : TNeoBadgeAlignment);
Begin
If FHorzAlign <> aValue Then
   Begin
   FHorzAlign := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarBadgeSettings.SetVertAlign(Const aValue : TNeoBadgeAlignment);
Begin
If FVertAlign <> aValue Then
   Begin
   FVertAlign := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarBadgeSettings.SetMidOnBorder(Const aValue : Boolean);
Begin
If FMidOnBorder <> aValue Then
   Begin
   FMidOnBorder := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarBadgeSettings.SetSize(Const aValue : Single);
Begin
If FSize <> aValue Then
   Begin
   FSize := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarBadgeSettings.SetColor(Const aValue : TAlphaColor);
Begin
If FColor <> aValue Then
   Begin
   FColor := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarBadgeSettings.SetTextColor(Const aValue : TAlphaColor);
Begin
If FTextColor <> aValue Then
   Begin
   FTextColor := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarBadgeSettings.SetBorderColor(Const aValue : TAlphaColor);
Begin
If FBorderColor <> aValue Then
   Begin
   FBorderColor := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarBadgeSettings.SetThickness(Const aValue : Single);
Begin
If FThickness <> aValue Then
   Begin
   FThickness := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarBadgeSettings.SetElevation(Const aValue : Single);
Begin
If FElevation <> aValue Then
   Begin
   FElevation := aValue;
   Changed;
   End;
End;

{ TNeoIDENaviBarIndexSettings }

Constructor TNeoIDENaviBarIndexSettings.Create;
Begin
Inherited Create;
FMargins := TBounds.Create(TRectF.Create(0, 0, 0, 0));
FMargins.OnChange := SubChanged;
FRadius  := TNeoIDERadius.Create;
FRadius.OnChanged := SubChanged;
FColor           := TAlphaColorRec.Null;
FBorderColor     := TAlphaColorRec.Null;
FBorderThickness := 0;
End;

Destructor TNeoIDENaviBarIndexSettings.Destroy;
Begin
FRadius.Free;
FMargins.Free;
Inherited Destroy;
End;

Procedure TNeoIDENaviBarIndexSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoIDENaviBarIndexSettings.Changed;
Begin
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Procedure TNeoIDENaviBarIndexSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoIDENaviBarIndexSettings;
Begin
If Source Is TNeoIDENaviBarIndexSettings Then
   Begin
   LSrc := TNeoIDENaviBarIndexSettings(Source);
   FMargins.Assign(LSrc.FMargins);
   FRadius.Assign(LSrc.FRadius);
   FColor           := LSrc.FColor;
   FBorderColor     := LSrc.FBorderColor;
   FBorderThickness := LSrc.FBorderThickness;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Function TNeoIDENaviBarIndexSettings.Spec : TNeoNaviBarIndexSpec;
Begin
Result.Color           := FColor;
Result.BorderColor     := FBorderColor;
Result.BorderThickness := FBorderThickness;
Result.Margins         := TRectF.Create(FMargins.Left, FMargins.Top, FMargins.Right, FMargins.Bottom);
Result.Radius          := FRadius.Data;
End;

Procedure TNeoIDENaviBarIndexSettings.SetMargins(Const aValue : TBounds);
Begin
If aValue <> Nil Then
   FMargins.Assign(aValue);
End;

Procedure TNeoIDENaviBarIndexSettings.SetRadius(Const aValue : TNeoIDERadius);
Begin
If aValue <> Nil Then
   FRadius.Assign(aValue);
End;

Procedure TNeoIDENaviBarIndexSettings.SetColor(Const aValue : TAlphaColor);
Begin
If FColor <> aValue Then
   Begin
   FColor := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarIndexSettings.SetBorderColor(Const aValue : TAlphaColor);
Begin
If FBorderColor <> aValue Then
   Begin
   FBorderColor := aValue;
   Changed;
   End;
End;

Procedure TNeoIDENaviBarIndexSettings.SetBorderThickness(Const aValue : Single);
Begin
If FBorderThickness <> aValue Then
   Begin
   FBorderThickness := aValue;
   Changed;
   End;
End;

{ TNeoNaviBarItemSettings }

Constructor TNeoNaviBarItemSettings.Create;
Begin
Inherited Create;
FIcon := TNeoIconSettings.Create;
FIcon.OnChanged := SubChanged;
FText := TNeoFontSettings.Create;
FText.OnChanged := SubChanged;
FBadge := TNeoIDENaviBarBadgeSettings.Create;
FBadge.OnChanged := SubChanged;
End;

Destructor TNeoNaviBarItemSettings.Destroy;
Begin
FBadge.Free;
FText.Free;
FIcon.Free;
Inherited Destroy;
End;

Procedure TNeoNaviBarItemSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoNaviBarItemSettings.Changed;
Begin
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Procedure TNeoNaviBarItemSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoNaviBarItemSettings;
Begin
If Source Is TNeoNaviBarItemSettings Then
   Begin
   LSrc := TNeoNaviBarItemSettings(Source);
   FIcon.Assign(LSrc.FIcon);
   FText.Assign(LSrc.FText);
   FBadge.Assign(LSrc.FBadge);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Function TNeoNaviBarItemSettings.Spec : TNeoNaviBarItemSpec;
Begin
Result.Icon  := FIcon.Spec;
Result.Text  := FText.Spec;
Result.Badge := FBadge.Spec;
End;

Procedure TNeoNaviBarItemSettings.SetIcon(Const aValue : TNeoIconSettings);
Begin
If aValue <> Nil Then
   FIcon.Assign(aValue);
End;

Procedure TNeoNaviBarItemSettings.SetText(Const aValue : TNeoFontSettings);
Begin
If aValue <> Nil Then
   FText.Assign(aValue);
End;

Procedure TNeoNaviBarItemSettings.SetBadge(Const aValue : TNeoIDENaviBarBadgeSettings);
Begin
If aValue <> Nil Then
   FBadge.Assign(aValue);
End;

{ TNeoNaviBarColors }

Constructor TNeoNaviBarColors.Create;
Begin
Inherited Create;
FBackground := TNeoBackgroundSettings.Create;
FBackground.OnChanged := SubChanged;
FItems := TNeoNaviBarItemSettings.Create;
FItems.OnChanged := SubChanged;
FSelectedItem := TNeoNaviBarItemSettings.Create;
FSelectedItem.OnChanged := SubChanged;
FIndexSettings := TNeoIDENaviBarIndexSettings.Create;
FIndexSettings.OnChanged := SubChanged;
FMargins := TBounds.Create(TRectF.Create(0, 0, 0, 0));
FMargins.OnChange := SubChanged;
FBarHeight := 0;
End;

Destructor TNeoNaviBarColors.Destroy;
Begin
FMargins.Free;
FIndexSettings.Free;
FSelectedItem.Free;
FItems.Free;
FBackground.Free;
Inherited Destroy;
End;

Procedure TNeoNaviBarColors.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoNaviBarColors.Changed;
Begin
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Procedure TNeoNaviBarColors.Assign(Source : TPersistent);
Var
   LSrc : TNeoNaviBarColors;
Begin
If Source Is TNeoNaviBarColors Then
   Begin
   LSrc := TNeoNaviBarColors(Source);
   FBackground.Assign(LSrc.FBackground);
   FItems.Assign(LSrc.FItems);
   FSelectedItem.Assign(LSrc.FSelectedItem);
   FIndexSettings.Assign(LSrc.FIndexSettings);
   FMargins.Assign(LSrc.FMargins);
   FBarHeight := LSrc.FBarHeight;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Function TNeoNaviBarColors.Spec : TNeoNaviBarSpec;
Begin
Result.Background    := FBackground.Spec;
Result.Items         := FItems.Spec;
Result.SelectedItem  := FSelectedItem.Spec;
Result.IndexSettings := FIndexSettings.Spec;
Result.Margins       := TRectF.Create(FMargins.Left, FMargins.Top, FMargins.Right, FMargins.Bottom);
Result.BarHeight     := FBarHeight;
End;

Procedure TNeoNaviBarColors.SetBackground(Const aValue : TNeoBackgroundSettings);
Begin
If aValue <> Nil Then
   FBackground.Assign(aValue);
End;

Procedure TNeoNaviBarColors.SetItems(Const aValue : TNeoNaviBarItemSettings);
Begin
If aValue <> Nil Then
   FItems.Assign(aValue);
End;

Procedure TNeoNaviBarColors.SetSelectedItem(Const aValue : TNeoNaviBarItemSettings);
Begin
If aValue <> Nil Then
   FSelectedItem.Assign(aValue);
End;

Procedure TNeoNaviBarColors.SetIndexSettings(Const aValue : TNeoIDENaviBarIndexSettings);
Begin
If aValue <> Nil Then
   FIndexSettings.Assign(aValue);
End;

Procedure TNeoNaviBarColors.SetMargins(Const aValue : TBounds);
Begin
If aValue <> Nil Then
   FMargins.Assign(aValue);
End;

Procedure TNeoNaviBarColors.SetBarHeight(Const aValue : Single);
Begin
If FBarHeight <> aValue Then
   Begin
   FBarHeight := aValue;
   Changed;
   End;
End;

{ TNeoRoleSettings }

Constructor TNeoRoleSettings.Create;
Begin
Inherited Create;
FModified   := False;
FPanels     := TNeoPanelsSettings.Create;
FButtons    := TNeoButtonsSettings.Create;
FTypography := TNeoTypographySettings.Create;
FEdits      := TNeoEditsSettings.Create;
FBars       := TNeoBarsSettings.Create;
FIcons      := TNeoIconsSettings.Create;
FBadges     := TNeoBadgeSettings.Create;
FWaits      := TNeoWaitsSettings.Create;
FPanels.OnChanged     := SubChanged;
FButtons.OnChanged    := SubChanged;
FTypography.OnChanged := SubChanged;
FEdits.OnChanged      := SubChanged;
FBars.OnChanged       := SubChanged;
FIcons.OnChanged      := SubChanged;
FBadges.OnChanged     := SubChanged;
FWaits.OnChanged      := SubChanged;
FNaviBar              := TNeoNaviBarColors.Create;
FNaviBar.OnChanged    := SubChanged;
FTitleBar             := TNeoTitleBarColors.Create;
FTitleBar.OnChanged   := SubChanged;
End;

Destructor TNeoRoleSettings.Destroy;
Begin
FPanels.Free;
FButtons.Free;
FTypography.Free;
FEdits.Free;
FBars.Free;
FIcons.Free;
FBadges.Free;
FWaits.Free;
FNaviBar.Free;
FTitleBar.Free;
Inherited Destroy;
End;

Procedure TNeoRoleSettings.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoRoleSettings.Changed;
Begin
FModified := True;
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoRoleSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoRoleSettings;
Begin
If Source Is TNeoRoleSettings Then
   Begin
   LSrc := TNeoRoleSettings(Source);
   FPanels.Assign(LSrc.FPanels);
   FButtons.Assign(LSrc.FButtons);
   FTypography.Assign(LSrc.FTypography);
   FEdits.Assign(LSrc.FEdits);
   FBars.Assign(LSrc.FBars);
   FIcons.Assign(LSrc.FIcons);
   If LSrc.FBadges <> Nil Then
      FBadges.Assign(LSrc.FBadges);
   If LSrc.FWaits <> Nil Then
      FWaits.Assign(LSrc.FWaits);
   If LSrc.FNaviBar <> Nil Then
      FNaviBar.Assign(LSrc.FNaviBar);
   If LSrc.FTitleBar <> Nil Then
      FTitleBar.Assign(LSrc.FTitleBar);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoRoleSettings.LoadFromDefinition(Const aDef : TNeoRoleDefinition);

   Procedure LoadBg(aDst : TNeoBackgroundSettings; Const aSrc : TNeoBackgroundSpec);
   Begin
   aDst.Color            := aSrc.Color;
   aDst.BorderColor      := aSrc.BorderColor;
   aDst.Thickness        := aSrc.Thickness;
   aDst.Radius           := aSrc.Radius;
   If Not aSrc.Corners.IsEmpty Then
      aDst.RadiusMulti.Data := aSrc.Corners;
   aDst.Elevation        := aSrc.Elevation;
   End;

   Procedure LoadShadow(aDst : TNeoShadowSettings; Const aSrc : TNeoShadowSpec);
   Begin
   aDst.Color   := aSrc.Color;
   aDst.Blur    := aSrc.Blur;
   aDst.OffsetX := aSrc.OffsetX;
   aDst.OffsetY := aSrc.OffsetY;
   aDst.Spread  := aSrc.Spread;
   aDst.Inner   := aSrc.Inner;
   End;

   Procedure LoadFont(aDst : TNeoFontSettings; Const aSrc : TNeoFontSpec);
   Begin
   aDst.FontFamily := aSrc.FontFamily;
   aDst.Size       := aSrc.Size;
   aDst.Color      := aSrc.Color;
   aDst.Weight     := aSrc.Weight;
   aDst.Slant      := aSrc.Slant;
   End;

   Procedure LoadIcon(aDst : TNeoIconSettings; Const aSrc : TNeoIconSpec);
   Begin
   aDst.Fill      := aSrc.Fill;
   aDst.Stroke    := aSrc.Stroke;
   aDst.Thickness := aSrc.Thickness;
   aDst.Size      := aSrc.Size;
   End;

   Procedure LoadBadge(aDst : TNeoBadgeSettings; Const aSrc : TNeoBadgeSpec);
   Begin
   aDst.Color       := aSrc.Color;
   aDst.TextColor   := aSrc.TextColor;
   aDst.BorderColor := aSrc.BorderColor;
   aDst.Thickness   := aSrc.Thickness;
   aDst.Size        := aSrc.Size;
   aDst.FontSize    := aSrc.FontSize;
   End;

   Procedure LoadBtnState(aDst : TNeoButtonVisualStateSettings; Const aSrc : TNeoButtonVisualState);
   Begin
   LoadBg(aDst.Background, aSrc.Background);
   LoadShadow(aDst.Shadow, aSrc.Shadow);
   LoadFont(aDst.Text, aSrc.Text);
   LoadIcon(aDst.Icon, aSrc.Icon);
   LoadBadge(aDst.Badge, aSrc.Badge);
   End;

   Procedure LoadEditState(aDst : TNeoEditVisualStateSettings; Const aSrc : TNeoEditVisualState);
   Begin
   LoadBg(aDst.Background, aSrc.Background);
   aDst.TextColor   := aSrc.TextColor;
   aDst.PromptColor := aSrc.PromptColor;
   aDst.HintColor   := aSrc.HintColor;
   LoadIcon(aDst.Icon, aSrc.Icon);
   End;

   Procedure LoadTrack(aDst : TNeoTrackVisualSpecSettings; Const aSrc : TNeoTrackVisualSpec);
   Begin
   aDst.TrackColor       := aSrc.TrackColor;
   aDst.ActiveTrackColor := aSrc.ActiveTrackColor;
   aDst.ThumbColor       := aSrc.ThumbColor;
   aDst.ThumbSize        := aSrc.ThumbSize;
   aDst.TrackThickness   := aSrc.TrackThickness;
   End;

   Procedure LoadNaviBadge(aDst : TNeoIDENaviBarBadgeSettings; Const aSrc : TNeoNaviBarBadgeSpec);
   Begin
   aDst.HorzAlign   := aSrc.HorzAlign;
   aDst.VertAlign   := aSrc.VertAlign;
   aDst.MidOnBorder := aSrc.MidOnBorder;
   aDst.Size        := aSrc.Size;
   aDst.Color       := aSrc.Color;
   aDst.TextColor   := aSrc.TextColor;
   aDst.BorderColor := aSrc.BorderColor;
   aDst.Thickness   := aSrc.Thickness;
   aDst.Elevation   := aSrc.Elevation;
   End;

Var
   LPrev : TNotifyEvent;
Begin
LPrev := FOnChanged;
FOnChanged := Nil;
Try
   { Panels }
   LoadBg(FPanels.Main.Background, aDef.Panels.Main.Background);
   LoadShadow(FPanels.Main.Shadow, aDef.Panels.Main.Shadow);
   LoadBg(FPanels.Primary.Background, aDef.Panels.Primary.Background);
   LoadShadow(FPanels.Primary.Shadow, aDef.Panels.Primary.Shadow);
   LoadBg(FPanels.Secondary.Background, aDef.Panels.Secondary.Background);
   LoadShadow(FPanels.Secondary.Shadow, aDef.Panels.Secondary.Shadow);
   LoadBg(FPanels.Accent.Background, aDef.Panels.Accent.Background);
   LoadShadow(FPanels.Accent.Shadow, aDef.Panels.Accent.Shadow);

   { Buttons }
   LoadBtnState(FButtons.Normal,   aDef.Buttons.Normal);
   LoadBtnState(FButtons.Hover,    aDef.Buttons.Hover);
   LoadBtnState(FButtons.Pressed,  aDef.Buttons.Pressed);
   LoadBtnState(FButtons.Focused,  aDef.Buttons.Focused);
   LoadBtnState(FButtons.Disabled, aDef.Buttons.Disabled);

   { Typography }
   FTypography.FontFamily := aDef.Typography.FontFamily;
   LoadFont(FTypography.Title,    aDef.Typography.Title);
   LoadFont(FTypography.Subtitle, aDef.Typography.Subtitle);
   LoadFont(FTypography.Body,     aDef.Typography.Body);
   LoadFont(FTypography.Caption,  aDef.Typography.Caption);
   LoadBg(FTypography.BgTransparent, aDef.Typography.BgTransparent);
   LoadBg(FTypography.BgFilled,      aDef.Typography.BgFilled);
   LoadBg(FTypography.BgOutlined,    aDef.Typography.BgOutlined);
   LoadBg(FTypography.BgAccent,      aDef.Typography.BgAccent);

   { Edits }
   LoadEditState(FEdits.Unfocused, aDef.Edits.Unfocused);
   LoadEditState(FEdits.Focused,   aDef.Edits.Focused);
   LoadEditState(FEdits.Warning,   aDef.Edits.Warning);
   LoadEditState(FEdits.Error,     aDef.Edits.Error);
   LoadEditState(FEdits.Disabled,  aDef.Edits.Disabled);
   LoadFont(FEdits.Font, aDef.Edits.Font);
   FEdits.Radius := aDef.Edits.Radius;

   { Bars }
   LoadTrack(FBars.TrackBar,   aDef.Bars.TrackBar);
   LoadTrack(FBars.Progress,   aDef.Bars.Progress);
   LoadTrack(FBars.PillSelect, aDef.Bars.PillSelect);
   FBars.Toggle.BoxColorUnchecked := aDef.Bars.Toggle.BoxColorUnchecked;
   FBars.Toggle.BoxColorChecked   := aDef.Bars.Toggle.BoxColorChecked;
   FBars.Toggle.CheckMarkColor    := aDef.Bars.Toggle.CheckMarkColor;
   FBars.Toggle.Radius            := aDef.Bars.Toggle.Radius;
   LoadIcon(FBars.Icons, aDef.Bars.Icons);

   { Icons }
   LoadIcon(FIcons.Standard, aDef.Icons.Standard);
   LoadIcon(FIcons.Text,     aDef.Icons.Text);

   { Badges & Waits }
   LoadBadge(FBadges, aDef.Badges);
   FWaits.PrimaryColor   := aDef.Waits.PrimaryColor;
   FWaits.SecondaryColor := aDef.Waits.SecondaryColor;
   FWaits.OverlayColor   := aDef.Waits.OverlayColor;
   FWaits.Thickness      := aDef.Waits.Thickness;

   { TitleBar }
   LoadBg(FTitleBar.Background, aDef.TitleBar.Background);
   LoadBtnState(FTitleBar.Buttons, aDef.TitleBar.Buttons);
   LoadFont(FTitleBar.Title, aDef.TitleBar.Title);
   LoadBadge(FTitleBar.Badges, aDef.TitleBar.Badges);

   { NaviBar }
   LoadBg(FNaviBar.Background, aDef.NaviBar.Background);
   FNaviBar.BarHeight      := aDef.NaviBar.BarHeight;
   FNaviBar.Margins.DefaultValue := aDef.NaviBar.Margins;
   FNaviBar.Margins.Rect         := aDef.NaviBar.Margins;
   FNaviBar.IndexSettings.Color           := aDef.NaviBar.IndexSettings.Color;
   FNaviBar.IndexSettings.BorderColor     := aDef.NaviBar.IndexSettings.BorderColor;
   FNaviBar.IndexSettings.BorderThickness := aDef.NaviBar.IndexSettings.BorderThickness;
   FNaviBar.IndexSettings.Radius.Data     := aDef.NaviBar.IndexSettings.Radius;
   FNaviBar.IndexSettings.Margins.DefaultValue := aDef.NaviBar.IndexSettings.Margins;
   FNaviBar.IndexSettings.Margins.Rect         := aDef.NaviBar.IndexSettings.Margins;
   LoadIcon(FNaviBar.Items.Icon, aDef.NaviBar.Items.Icon);
   LoadFont(FNaviBar.Items.Text, aDef.NaviBar.Items.Text);
   LoadNaviBadge(FNaviBar.Items.Badge, aDef.NaviBar.Items.Badge);
   LoadIcon(FNaviBar.SelectedItem.Icon, aDef.NaviBar.SelectedItem.Icon);
   LoadFont(FNaviBar.SelectedItem.Text, aDef.NaviBar.SelectedItem.Text);
   LoadNaviBadge(FNaviBar.SelectedItem.Badge, aDef.NaviBar.SelectedItem.Badge);

   FModified := False;
Finally
   FOnChanged := LPrev;
   End;
End;

Procedure TNeoRoleSettings.ApplyToDefinition(Var aDef : TNeoRoleDefinition; Const aAccent : Boolean);
Begin
{ Tema 100% soberano: o que está configurado no AppTheme (inclusive Null) é a verdade final. }
aDef.Panels     := FPanels.Catalog;
aDef.Buttons    := FButtons.Catalog;
aDef.Typography := FTypography.Catalog;
aDef.Edits      := FEdits.Catalog;
aDef.Bars       := FBars.Catalog;
aDef.Icons      := FIcons.Catalog;
aDef.Badges     := FBadges.Spec;
aDef.Waits      := FWaits.Spec;
aDef.TitleBar   := FTitleBar.Spec;
aDef.NaviBar    := FNaviBar.Spec;
End;

Procedure TNeoRoleSettings.SetPanels(Const aValue : TNeoPanelsSettings);
Begin
If aValue <> Nil Then FPanels.Assign(aValue);
End;

Procedure TNeoRoleSettings.SetButtons(Const aValue : TNeoButtonsSettings);
Begin
If aValue <> Nil Then FButtons.Assign(aValue);
End;

Procedure TNeoRoleSettings.SetTypography(Const aValue : TNeoTypographySettings);
Begin
If aValue <> Nil Then FTypography.Assign(aValue);
End;

Procedure TNeoRoleSettings.SetEdits(Const aValue : TNeoEditsSettings);
Begin
If aValue <> Nil Then FEdits.Assign(aValue);
End;

Procedure TNeoRoleSettings.SetBars(Const aValue : TNeoBarsSettings);
Begin
If aValue <> Nil Then FBars.Assign(aValue);
End;

Procedure TNeoRoleSettings.SetIcons(Const aValue : TNeoIconsSettings);
Begin
If aValue <> Nil Then FIcons.Assign(aValue);
End;

Procedure TNeoRoleSettings.SetBadges(Const aValue : TNeoBadgeSettings);
Begin
If aValue <> Nil Then FBadges.Assign(aValue);
End;

Procedure TNeoRoleSettings.SetWaits(Const aValue : TNeoWaitsSettings);
Begin
If aValue <> Nil Then FWaits.Assign(aValue);
End;

Procedure TNeoRoleSettings.SetNaviBar(Const aValue : TNeoNaviBarColors);
Begin
If aValue <> Nil Then FNaviBar.Assign(aValue);
End;

Procedure TNeoRoleSettings.SetTitleBar(Const aValue : TNeoTitleBarColors);
Begin
If aValue <> Nil Then FTitleBar.Assign(aValue);
End;

{ TNeoThemeCustomColors }

Constructor TNeoThemeCustomColors.Create;
Begin
Inherited Create;
FRoleMain      := TNeoRoleSettings.Create;
FRolePrimary   := TNeoRoleSettings.Create;
FRoleSecondary := TNeoRoleSettings.Create;
FRoleAccent    := TNeoRoleSettings.Create;
FRoleMain.OnChanged      := SubChanged;
FRolePrimary.OnChanged   := SubChanged;
FRoleSecondary.OnChanged := SubChanged;
FRoleAccent.OnChanged    := SubChanged;

FColorList  := TNeoColorsList.Create;
FColorList.OnChanged  := SubChanged;
End;

Destructor TNeoThemeCustomColors.Destroy;
Begin
FRoleMain.Free;
FRolePrimary.Free;
FRoleSecondary.Free;
FRoleAccent.Free;
FColorList.Free;
Inherited;
End;

Procedure TNeoThemeCustomColors.Assign(Source : TPersistent);
Var
   LSrc : TNeoThemeCustomColors;
Begin
If Source Is TNeoThemeCustomColors Then
   Begin
   LSrc := TNeoThemeCustomColors(Source);
   FRoleMain.Assign(LSrc.FRoleMain);
   FRolePrimary.Assign(LSrc.FRolePrimary);
   FRoleSecondary.Assign(LSrc.FRoleSecondary);
   FRoleAccent.Assign(LSrc.FRoleAccent);
   FDivider := LSrc.FDivider;
   FOverlay := LSrc.FOverlay;
   If LSrc.FColorList <> Nil Then FColorList.Assign(LSrc.FColorList);
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Procedure TNeoThemeCustomColors.SubChanged(aSender : TObject);
Begin
Changed;
End;

Procedure TNeoThemeCustomColors.Changed;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoThemeCustomColors.SetRoleMain(Const aValue : TNeoRoleSettings);
Begin If aValue <> Nil Then FRoleMain.Assign(aValue); End;
Procedure TNeoThemeCustomColors.SetRolePrimary(Const aValue : TNeoRoleSettings);
Begin If aValue <> Nil Then FRolePrimary.Assign(aValue); End;
Procedure TNeoThemeCustomColors.SetRoleSecondary(Const aValue : TNeoRoleSettings);
Begin If aValue <> Nil Then FRoleSecondary.Assign(aValue); End;
Procedure TNeoThemeCustomColors.SetRoleAccent(Const aValue : TNeoRoleSettings);
Begin If aValue <> Nil Then FRoleAccent.Assign(aValue); End;

Procedure TNeoThemeCustomColors.SetDivider(Const aValue : TAlphaColor);
Begin
If FDivider <> aValue Then Begin FDivider := aValue; Changed; End;
End;

Procedure TNeoThemeCustomColors.SetOverlay(Const aValue : TAlphaColor);
Begin
If FOverlay <> aValue Then Begin FOverlay := aValue; Changed; End;
End;

Procedure TNeoThemeCustomColors.SetColorList(Const aValue : TNeoColorsList);
Begin If aValue <> Nil Then FColorList.Assign(aValue); End;
Procedure TNeoThemeCustomColors.PopulateDefaults(Const aIsDark : Boolean);
Var
   LRoles : TArray<TNeoRoleDefinition>;
   LDiv   : TAlphaColor;
   LOvl   : TAlphaColor;
   LPrev  : TNotifyEvent;
Begin
LPrev := FOnChanged;
FOnChanged := Nil;
Try
   TNeoTheme.BuildDefaultRolesForMode(aIsDark, LRoles, LDiv, LOvl);
   FRoleMain.LoadFromDefinition(LRoles[Ord(TNeoRole.nrMain)]);
   FRolePrimary.LoadFromDefinition(LRoles[Ord(TNeoRole.nrPrimary)]);
   FRoleSecondary.LoadFromDefinition(LRoles[Ord(TNeoRole.nrSecondary)]);
   FRoleAccent.LoadFromDefinition(LRoles[Ord(TNeoRole.nrAccent)]);
   FDivider := LDiv;
   FOverlay := LOvl;
   If aIsDark Then
      FColorList.SetDarkDefaults
   Else
      FColorList.SetLightDefaults;
Finally
   FOnChanged := LPrev;
   End;
End;

{ TNeoNeumorphismSettings }

Constructor TNeoNeumorphismSettings.Create;
Begin
Inherited Create;
FPalette    := TNeoNeuPalette.npSoftGray;
FDepth      := TNeoNeuDepth.ndNormal;
FIconStyle  := TNeoNeuIconStyle.nisEngraved;
FAccentFill := False;
End;

Procedure TNeoNeumorphismSettings.Changed;
Begin
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Procedure TNeoNeumorphismSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoNeumorphismSettings;
Begin
If Source Is TNeoNeumorphismSettings Then
   Begin
   LSrc        := TNeoNeumorphismSettings(Source);
   FPalette    := LSrc.FPalette;
   FDepth      := LSrc.FDepth;
   FIconStyle  := LSrc.FIconStyle;
   FAccentFill := LSrc.FAccentFill;
   Changed;
   End
Else If Source <> Nil Then
   Inherited Assign(Source);
End;

Function TNeoNeumorphismSettings.Spec : TNeoNeumorphismSpec;
Begin
Result.Palette    := FPalette;
Result.Depth      := FDepth;
Result.IconStyle  := FIconStyle;
Result.AccentFill := FAccentFill;
End;

Procedure TNeoNeumorphismSettings.SetPalette(Const aValue : TNeoNeuPalette);
Begin
If FPalette <> aValue Then Begin FPalette := aValue; Changed; End;
End;

Procedure TNeoNeumorphismSettings.SetDepth(Const aValue : TNeoNeuDepth);
Begin
If FDepth <> aValue Then Begin FDepth := aValue; Changed; End;
End;

Procedure TNeoNeumorphismSettings.SetIconStyle(Const aValue : TNeoNeuIconStyle);
Begin
If FIconStyle <> aValue Then Begin FIconStyle := aValue; Changed; End;
End;

Procedure TNeoNeumorphismSettings.SetAccentFill(Const aValue : Boolean);
Begin
If FAccentFill <> aValue Then Begin FAccentFill := aValue; Changed; End;
End;

{ TNeoThemeData }

Constructor TNeoThemeData.Create;
Begin
Inherited Create;
FColorsLight := TNeoThemeCustomColors.Create;
FColorsDark  := TNeoThemeCustomColors.Create;
FNeumorphism := TNeoNeumorphismSettings.Create;
ResetToDefaults;
FColorsLight.OnChanged := Changed;
FColorsDark .OnChanged := Changed;
FNeumorphism.OnChanged := Changed;
End;

Procedure TNeoThemeData.ResetToDefaults;
Begin
FColorsLight.PopulateDefaults(False);
FColorsDark .PopulateDefaults(True);
Changed(Self);
End;

Destructor TNeoThemeData.Destroy;
Begin
FNeumorphism.Free;
FColorsLight.Free;
FColorsDark.Free;
Inherited;
End;

Procedure TNeoThemeData.Assign(Source : TPersistent);
Var
   LSrc : TNeoThemeData;
Begin
If Source Is TNeoThemeData Then
   Begin
   LSrc := TNeoThemeData(Source);
   FColorsLight.Assign(LSrc.FColorsLight);
   FColorsDark .Assign(LSrc.FColorsDark);
   If LSrc.FNeumorphism <> Nil Then
      FNeumorphism.Assign(LSrc.FNeumorphism);
   Changed(Self);
   End
Else
   Inherited Assign(Source);
End;

Procedure TNeoThemeData.Changed(aSender : TObject);
Begin
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Procedure TNeoThemeData.SetColorsLight(const aValue : TNeoThemeCustomColors);
Begin
FColorsLight.Assign(aValue);
Changed(Self);
End;

Procedure TNeoThemeData.SetColorsDark(const aValue : TNeoThemeCustomColors);
Begin
FColorsDark.Assign(aValue);
Changed(Self);
End;

Procedure TNeoThemeData.SetNeumorphism(const aValue : TNeoNeumorphismSettings);
Begin
If aValue <> Nil Then
   FNeumorphism.Assign(aValue);
Changed(Self);
End;

{ TNeoAppThemeSettings }

Constructor TNeoAppThemeSettings.Create(aOwner : TPersistent);
Begin
Inherited Create;
FOwner := aOwner;
FStyle := TNeoThemeStyle.tsFlat;
FMode  := TNeoThemeMode.tmLight;
FData  := TNeoThemeData.Create;
FData.OnChanged := DoChangedByData;
End;

Destructor TNeoAppThemeSettings.Destroy;
Begin
FData.Free;
Inherited;
End;

Procedure TNeoAppThemeSettings.Assign(Source : TPersistent);
Var
   LSrc : TNeoAppThemeSettings;
Begin
If Source Is TNeoAppThemeSettings Then
   Begin
   LSrc := TNeoAppThemeSettings(Source);
   FStyle := LSrc.FStyle;
   FMode  := LSrc.FMode;
   FData.Assign(LSrc.FData);
   DoChanged;
   End
Else
   Inherited Assign(Source);
End;

Procedure TNeoAppThemeSettings.DoChanged;
Begin
TNeoThemeManager.Instance.SetTheme(FStyle, FMode, FData);
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Procedure TNeoAppThemeSettings.DoChangedByData(aSender : TObject);
Begin
DoChanged;
End;

Procedure TNeoAppThemeSettings.SetStyle(const aValue : TNeoThemeStyle);
Begin
If FStyle <> aValue Then
   Begin
   FStyle := aValue;
   DoChanged;
   End;
End;

Procedure TNeoAppThemeSettings.SetMode(const aValue : TNeoThemeMode);
Begin
If FMode <> aValue Then
   Begin
   FMode := aValue;
   DoChanged;
   End;
End;

Procedure TNeoAppThemeSettings.SetData(const aValue : TNeoThemeData);
Begin
FData.Assign(aValue);
DoChanged;
End;

Function MakePreset(aShadow1 : TNeoShadow;
                    aShadow2 : TNeoShadow;
                    aHasTwo  : Boolean) : TNeoShadowPreset;
Begin
Result.Shadow1 := aShadow1;
Result.Shadow2 := aShadow2;
Result.HasTwo  := aHasTwo;
End;

Function EmptyPreset : TNeoShadowPreset;
Var
   LEmpty : TNeoShadow;
Begin
LEmpty.Color   := TAlphaColors.Null;
LEmpty.Blur    := 0;
LEmpty.OffsetX := 0;
LEmpty.OffsetY := 0;
LEmpty.Spread  := 0;
LEmpty.Inner   := False;
Result := MakePreset(LEmpty, LEmpty, False);
End;

{ ============================================================================ }
{ TNeoTheme — Build                                                              }
{ ============================================================================ }

Constructor TNeoTheme.Create(aStyle : TNeoThemeStyle; aMode : TNeoThemeMode; aData : TNeoThemeData);
Begin
Inherited Create;
FMotion := TNeoMotionScheme.Create;
FStyle  := aStyle;
FMode   := aMode;
FNeumorphism.Palette    := TNeoNeuPalette.npSoftGray;
FNeumorphism.Depth      := TNeoNeuDepth.ndNormal;
FNeumorphism.IconStyle  := TNeoNeuIconStyle.nisEngraved;
FNeumorphism.AccentFill := False;
If (aData <> Nil) And (aData.Neumorphism <> Nil) Then
   FNeumorphism := aData.Neumorphism.Spec;
BuildRoles;
ApplyColors(aData);
ApplyGeometry(aData);
Case aStyle of
   TNeoThemeStyle.tsFlat:         BuildFlat;
   TNeoThemeStyle.tsNeumorphism:  BuildNeumorphism;
   TNeoThemeStyle.tsClaymorphism: BuildClaymorphism;
   End;
End;

Destructor TNeoTheme.Destroy;
Begin
FMotion.Free;
Inherited Destroy;
End;

{ ApplyColors — Preenche FColors a partir da paleta do usuário }

Procedure TNeoTheme.ApplyColors(aData : TNeoThemeData);
Var
   LPal  : TNeoThemeCustomColors;
Begin
If aData = Nil Then Exit;
If FMode = TNeoThemeMode.tmDark Then LPal := aData.ColorsDark Else LPal := aData.ColorsLight;

{ Aplica personalizações dos 4 papéis semânticos }
LPal.RoleMain.ApplyToDefinition(FRoles[TNeoRole.nrMain]);
LPal.RolePrimary.ApplyToDefinition(FRoles[TNeoRole.nrPrimary]);
LPal.RoleSecondary.ApplyToDefinition(FRoles[TNeoRole.nrSecondary]);
LPal.RoleAccent.ApplyToDefinition(FRoles[TNeoRole.nrAccent], True);

FColors.Divider := LPal.Divider;
FColors.Overlay := LPal.Overlay;

{ NaviBar tokens - alimentados pelo papel Primary }
FColors.NavibarBackground      := FRoles[TNeoRole.nrPrimary].NaviBar.Background.Color;
FColors.NavibarIconColor       := FRoles[TNeoRole.nrPrimary].NaviBar.Items.Icon.Fill;
FColors.NavibarTextColor       := FRoles[TNeoRole.nrPrimary].NaviBar.Items.Text.Color;
FColors.NavibarSelectIconColor := FRoles[TNeoRole.nrPrimary].NaviBar.SelectedItem.Icon.Fill;
FColors.NaviBarSelectTextColor := FRoles[TNeoRole.nrPrimary].NaviBar.SelectedItem.Text.Color;
FColors.NavibarIndicatorColor  := FRoles[TNeoRole.nrPrimary].NaviBar.IndexSettings.Color;
FColors.NavibarIndicatorRadius := FRoles[TNeoRole.nrPrimary].NaviBar.IndexSettings.Radius.TopLeft;
FColors.NavibarIndicatorPadding:= FRoles[TNeoRole.nrPrimary].NaviBar.IndexSettings.Margins.Top;
FColors.NavibarHeight          := FRoles[TNeoRole.nrPrimary].NaviBar.BarHeight;
FColors.NavibarRadius          := FRoles[TNeoRole.nrPrimary].NaviBar.Background.Radius;

{ Animações/Waits - fornecido pelo papel Accent }
FColors.WaitColor := FRoles[TNeoRole.nrAccent].Waits.PrimaryColor;

{ ColorList }
SetLength(FColors.ColorList, 16);
FColors.ColorList[0]  := LPal.ColorList.Color00; FColors.ColorList[1]  := LPal.ColorList.Color01;
FColors.ColorList[2]  := LPal.ColorList.Color02; FColors.ColorList[3]  := LPal.ColorList.Color03;
FColors.ColorList[4]  := LPal.ColorList.Color04; FColors.ColorList[5]  := LPal.ColorList.Color05;
FColors.ColorList[6]  := LPal.ColorList.Color06; FColors.ColorList[7]  := LPal.ColorList.Color07;
FColors.ColorList[8]  := LPal.ColorList.Color08; FColors.ColorList[9]  := LPal.ColorList.Color09;
FColors.ColorList[10] := LPal.ColorList.Color10; FColors.ColorList[11] := LPal.ColorList.Color11;
FColors.ColorList[12] := LPal.ColorList.Color12; FColors.ColorList[13] := LPal.ColorList.Color13;
FColors.ColorList[14] := LPal.ColorList.Color14; FColors.ColorList[15] := LPal.ColorList.Color15;
End;

{ ApplyGeometry — Tipografia e formas base vindas do TNeoThemeData }

Procedure TNeoTheme.ApplyGeometry(aData : TNeoThemeData);
Begin
If aData = Nil Then Exit;
FTypography.FontFamily   := FRoles[TNeoRole.nrPrimary].Typography.FontFamily;
FTypography.SizeTitle    := 18;
FTypography.SizeBody     := 14;
FTypography.SizeCaption  := 11;
FTypography.SizeDisplay  := 32;
FTypography.SizeHeading  := 24;
FTypography.WeightBold   := 700;
FTypography.WeightMedium := 500;
FTypography.WeightNormal := 400;
FShapes.RadiusSmall      := 4;
FShapes.RadiusMedium     := 8;
FShapes.RadiusLarge      := 12;
FShapes.RadiusFull       := 50;
FShapes.SpacingXS        := 4;
FShapes.SpacingS         := 8;
FShapes.SpacingM         := 16;
FShapes.SpacingL         := 24;
FShapes.SpacingXL        := 32;
End;

{ Flat — apenas define sombras (cores já foram aplicadas em ApplyColors) }

Procedure TNeoTheme.BuildFlat;
Begin
FShadows.None    := EmptyPreset;
FShadows.Raised  := MakePreset(MakeShadow($20000000, 4, 0, 2, False), MakeShadow(TAlphaColors.Null, 0, 0, 0, False), False);
FShadows.Pressed := MakePreset(MakeShadow($15000000, 2, 0, 1, False), MakeShadow(TAlphaColors.Null, 0, 0, 0, False), False);
FShadows.Card    := MakePreset(MakeShadow($18000000, 8, 0, 4, False), MakeShadow(TAlphaColors.Null, 0, 0, 0, False), False);
End;

{ Neumorphism — apenas define sombras e raios característicos }

Procedure TNeoTheme.BuildNeumorphism;
Var
   LDark  : TAlphaColor;
   LLight : TAlphaColor;
Begin
FShadows.None := EmptyPreset;
{ A pintura troca a cor pela do controle e escala o par pelo lado menor. }
If FMode = TNeoThemeMode.tmDark Then
   Begin
   LDark  := $80000000;
   LLight := $0DFFFFFF;
   End
Else
   Begin
   LDark  := $99A3B1C6;
   LLight := $D9FFFFFF;
   End;
FShadows.Raised  := MakePreset(MakeShadow(LDark, 16,  8,  8, False), MakeShadow(LLight, 16, -8, -8, False), True);
FShadows.Pressed := MakePreset(MakeShadow(LDark, 12,  6,  6, True),  MakeShadow(LLight, 12, -6, -6, True),  True);
FShadows.Card    := MakePreset(MakeShadow(LDark, 20, 10, 10, False), MakeShadow(LLight, 20, -10, -10, False), True);
End;

{ Claymorphism — o volume pintado são as três sombras em ResolveShadows.
  Este registro só guarda duas e não chega ao canvas. }

Procedure TNeoTheme.BuildClaymorphism;
Begin
FShadows.None    := EmptyPreset;
FShadows.Raised  := MakePreset(MakeShadow($50000000, 14,  6,  8, False), MakeShadow($60FFFFFF,  8, -4, -4, True), True);
FShadows.Pressed := MakePreset(MakeShadow($50000000,  6,  2,  4, False), MakeShadow($70FFFFFF, 12, -4, -4, True), True);
FShadows.Card    := MakePreset(MakeShadow($40000000, 20,  8, 12, False), MakeShadow($50FFFFFF, 10, -6, -6, True), True);
End;

Function TNeoTheme.ResolveShadowPresetByElevation(aElevation : TNeoElevation) : TNeoShadowPreset;
Begin
{ No Neumorphism, crCard usava o preset Raised, o mesmo de crRaised. }
Case aElevation Of
   TNeoElevation.evPressed:
      Result := FShadows.Pressed;
   TNeoElevation.evRaised, TNeoElevation.evFloating:
      Result := FShadows.Raised;
   Else
      Result := FShadows.None;
   End;
End;

{ ============================================================================ }
{ TNeoTheme — Aplicação                                                          }
{ ============================================================================ }

Procedure TNeoTheme.ApplyShadowPreset(aControl : TNeoCoreControl;
                                     aPreset : TNeoShadowPreset);
Var
   LBuilder : TNeoShadowBuilder<TNeoCoreShape>;
   aShape   : TNeoCoreShape;
Begin
If Not (aControl Is TNeoCoreShape) Then Exit;
aShape := TNeoCoreShape(aControl);

If (aPreset.Shadow1.Color = TAlphaColors.Null) And (Not aPreset.HasTwo) Then
   Begin
   // Sem sombra — limpa via builder
   aShape.Shadow.Clear.Done;
   Exit;
   End;
LBuilder := aShape.Shadow;
LBuilder
   .Clear
   .Color  (aPreset.Shadow1.Color)
   .Blur   (aPreset.Shadow1.Blur)
   .Offset (aPreset.Shadow1.OffsetX, aPreset.Shadow1.OffsetY);
If aPreset.Shadow1.Inner Then LBuilder.Inner;
If aPreset.HasTwo Then
   Begin
   LBuilder
      .Next
      .Color  (aPreset.Shadow2.Color)
      .Blur   (aPreset.Shadow2.Blur)
      .Offset (aPreset.Shadow2.OffsetX, aPreset.Shadow2.OffsetY);
   If aPreset.Shadow2.Inner Then LBuilder.Inner;
   End;
LBuilder.Done;
End;

Procedure TNeoTheme.ApplyTo(aControl : TNeoCoreControl);
Begin
If aControl = Nil Then Exit;
If aControl Is TNeoCoreShape Then
   TNeoCoreShape(aControl).ApplyTheme;
End;

Function TNeoTheme.PressedFill(aFill : TAlphaColor) : TAlphaColor;
Begin
If aFill = TAlphaColors.Null Then
   Result := aFill
Else
   Result := TNeoColors.Blend(aFill, TAlphaColors.Black, 0.2);
End;

Procedure TNeoTheme.ApplyToForm(aForm : TNeoCustomForm);
Var
   LFill : TAlphaColor;
Begin
If aForm = Nil Then Exit;
If FStyle = TNeoThemeStyle.tsNeumorphism Then
   LFill := TNeoNeu.Tokens(FNeumorphism.Palette, FMode = TNeoThemeMode.tmDark).Surface
Else
   LFill := ActiveRole(TNeoRole.nrMain).Panels.Main.Background.Color;
If LFill <> TAlphaColors.Null Then
   aForm.Fill.Color := LFill;
End;

{ ============================================================================ }
{ TNeoThemeManager                                                               }
{ ============================================================================ }

Constructor TNeoThemeManager.CreatePrivate;
Begin
FInstance    := Self;
Inherited Create;
FData        := TNeoThemeData.Create;
FTheme       := TNeoTheme.Create(TNeoThemeStyle.tsFlat, TNeoThemeMode.tmLight, FData);
End;

Destructor TNeoThemeManager.Destroy;
Begin

FreeAndNil(FTheme);
FreeAndNil(FData);
Inherited;
End;

Class Function TNeoThemeManager.Instance : TNeoThemeManager;
Begin
If FInstance = Nil Then
   FInstance := TNeoThemeManager.CreatePrivate;
Result := FInstance;
End;

Class Procedure TNeoThemeManager.FreeInstance;
Begin
FreeAndNil(FInstance);
End;

Class Procedure TNeoTheme.BuildDefaultRolesForMode(Const aIsDark : Boolean;
   Out aRoles : TArray<TNeoRoleDefinition>; Out aDivider, aOverlay : TAlphaColor);
Var
   LMainBg     : TAlphaColor;
   LPrimaryBg  : TAlphaColor;
   LSecondBg   : TAlphaColor;
   LAccentBg   : TAlphaColor;
   LAccentHov  : TAlphaColor;
   LAccentPrs  : TAlphaColor;
   LMainBorder : TAlphaColor;
   LBorder     : TAlphaColor;
   LTextMain   : TAlphaColor;
   LTextSub    : TAlphaColor;
   LTextBody   : TAlphaColor;
   LTextCap    : TAlphaColor;
   LIconDef    : TAlphaColor;
   LBadgeErr   : TAlphaColor;
   LShadowClr  : TAlphaColor;
   LRole       : TNeoRole;
   LR          : Integer;

   Procedure ApplyPanelShadow(Var aSurface : TNeoPanelSurfaceSpec);
   Begin
   aSurface.Shadow.Color   := LShadowClr;
   aSurface.Shadow.Blur    := 12;
   aSurface.Shadow.OffsetX := 0;
   aSurface.Shadow.OffsetY := 4;
   aSurface.Shadow.Spread  := 0;
   aSurface.Shadow.Inner   := False;
   End;

Begin
SetLength(aRoles, Ord(High(TNeoRole)) + 1);
If aIsDark Then
   Begin
   { Paleta Dark moderna — Deep Slate + Blue 500 (Padrão Serviço Urbano Dark) }
   LMainBg     := $FF0B1120;
   LPrimaryBg  := $FF111827;
   LSecondBg   := $FF1E293B;
   LAccentBg   := $FF3B82F6;
   LAccentHov  := $FF2563EB;
   LAccentPrs  := $FF1D4ED8;
   LMainBorder := $FF1E293B;
   LBorder     := $FF334155;
   LTextMain   := $FFF8FAFC;
   LTextSub    := $FFE2E8F0;
   LTextBody   := $FF94A3B8;
   LTextCap    := $FF64748B;
   LIconDef    := $FFCBD5E1;
   LBadgeErr   := $FFF87171;
   LShadowClr  := $55000000;
   aDivider    := $FF1E293B;
   aOverlay    := $A6000000;
   End
Else
   Begin
   { Paleta Light moderna — Slate 50 / White / Slate 100 + Deep Navy (#1E3A5F) (Padrão Serviço Urbano) }
   LMainBg     := $FFF8FAFC;
   LPrimaryBg  := $FFFFFFFF;
   LSecondBg   := $FFF1F5F9;
   LAccentBg   := $FF1E3A5F;
   LAccentHov  := $FF162D4C;
   LAccentPrs  := $FF0F2038;
   LMainBorder := $FFE2E8F0;
   LBorder     := $FFCBD5E1;
   LTextMain   := $FF0F172A;
   LTextSub    := $FF334155;
   LTextBody   := $FF475569;
   LTextCap    := $FF64748B;
   LIconDef    := $FF475569;
   LBadgeErr   := $FFEF4444;
   LShadowClr  := $140F172A;
   aDivider    := $FFE2E8F0;
   aOverlay    := $800F172A;
   End;

For LRole := Low(TNeoRole) To High(TNeoRole) Do
   Begin
   LR := Ord(LRole);
   aRoles[LR] := Default(TNeoRoleDefinition);

   { 1. Painéis — cada papel define sua própria hierarquia com Panels.Primary sendo o slot default do papel }
   aRoles[LR].Panels.Main.Background.Color := LMainBg;
   aRoles[LR].Panels.Main.Background.BorderColor := LMainBorder;
   aRoles[LR].Panels.Main.Background.Thickness := 1;
   aRoles[LR].Panels.Main.Background.Elevation := 0;
   aRoles[LR].Panels.Main.Background.Radius := 0;
   ApplyPanelShadow(aRoles[LR].Panels.Main);

   aRoles[LR].Panels.Primary.Background.Color := LPrimaryBg;
   aRoles[LR].Panels.Primary.Background.BorderColor := LMainBorder;
   aRoles[LR].Panels.Primary.Background.Thickness := 1;
   aRoles[LR].Panels.Primary.Background.Elevation := 2;
   aRoles[LR].Panels.Primary.Background.Radius := 14;
   ApplyPanelShadow(aRoles[LR].Panels.Primary);

   aRoles[LR].Panels.Secondary.Background.Color := LSecondBg;
   aRoles[LR].Panels.Secondary.Background.BorderColor := LMainBorder;
   aRoles[LR].Panels.Secondary.Background.Thickness := 1;
   aRoles[LR].Panels.Secondary.Background.Elevation := 0;
   aRoles[LR].Panels.Secondary.Background.Radius := 10;
   ApplyPanelShadow(aRoles[LR].Panels.Secondary);

   aRoles[LR].Panels.Accent.Background.Color := LAccentBg;
   aRoles[LR].Panels.Accent.Background.BorderColor := TAlphaColors.Null;
   aRoles[LR].Panels.Accent.Background.Thickness := 0;
   aRoles[LR].Panels.Accent.Background.Elevation := 4;
   aRoles[LR].Panels.Accent.Background.Radius := 14;
   ApplyPanelShadow(aRoles[LR].Panels.Accent);

   Case LRole Of
      TNeoRole.nrMain:
         Begin
         aRoles[LR].Panels.Primary.Background.Color := LMainBg;
         aRoles[LR].Panels.Primary.Background.BorderColor := LMainBorder;
         aRoles[LR].Panels.Primary.Background.Thickness := 0;
         aRoles[LR].Panels.Primary.Background.Elevation := 0;
         aRoles[LR].Panels.Primary.Background.Radius := 0;
         End;

      TNeoRole.nrSecondary:
         Begin
         aRoles[LR].Panels.Main.Background.Color := LSecondBg;
         aRoles[LR].Panels.Primary.Background.Color := LSecondBg;
         aRoles[LR].Panels.Primary.Background.BorderColor := LBorder;
         aRoles[LR].Panels.Primary.Background.Thickness := 1;
         aRoles[LR].Panels.Primary.Background.Elevation := 0;
         aRoles[LR].Panels.Primary.Background.Radius := 12;
         If aIsDark Then
            aRoles[LR].Panels.Secondary.Background.Color := $FF334155
         Else
            aRoles[LR].Panels.Secondary.Background.Color := $FFE2E8F0;
         aRoles[LR].Panels.Secondary.Background.BorderColor := LBorder;
         End;

      TNeoRole.nrAccent:
         Begin
         aRoles[LR].Panels.Main.Background.Color := LAccentPrs;
         aRoles[LR].Panels.Main.Background.BorderColor := TAlphaColors.Null;
         aRoles[LR].Panels.Main.Background.Thickness := 0;
         aRoles[LR].Panels.Primary.Background.Color := LAccentBg;
         aRoles[LR].Panels.Primary.Background.BorderColor := TAlphaColors.Null;
         aRoles[LR].Panels.Primary.Background.Thickness := 0;
         aRoles[LR].Panels.Primary.Background.Elevation := 4;
         aRoles[LR].Panels.Primary.Background.Radius := 14;
         aRoles[LR].Panels.Secondary.Background.Color := LAccentHov;
         If aIsDark Then
            aRoles[LR].Panels.Secondary.Background.BorderColor := $FF60A5FA
         Else
            aRoles[LR].Panels.Secondary.Background.BorderColor := $FF2A4D7A;
         If aIsDark Then
            aRoles[LR].Panels.Accent.Background.Color := $FF60A5FA
         Else
            aRoles[LR].Panels.Accent.Background.Color := $FF2563EB;
         End;
      End;

   { 2. Ícones }
   If LRole = TNeoRole.nrAccent Then
      aRoles[LR].Icons.Standard.Fill := TAlphaColors.White
   Else
      aRoles[LR].Icons.Standard.Fill := LIconDef;
   aRoles[LR].Icons.Standard.Stroke := TAlphaColors.Null;
   aRoles[LR].Icons.Standard.Thickness := 0;
   aRoles[LR].Icons.Standard.Size := 0.6;

   aRoles[LR].Icons.Text.Fill := aRoles[LR].Icons.Standard.Fill;
   aRoles[LR].Icons.Text.Stroke := TAlphaColors.Null;
   aRoles[LR].Icons.Text.Thickness := 0;
   aRoles[LR].Icons.Text.Size := 0.6;

   aRoles[LR].Bars.Icons.Fill := aRoles[LR].Icons.Standard.Fill;
   aRoles[LR].Bars.Icons.Stroke := TAlphaColors.Null;
   aRoles[LR].Bars.Icons.Thickness := 0;
   aRoles[LR].Bars.Icons.Size := 0.6;

   { 3. Botões — identidade própria para cada um dos 4 papéis semânticos }
   Case LRole Of
      TNeoRole.nrAccent:
         Begin
         aRoles[LR].Buttons.Normal.Background.Color := LAccentBg;
         aRoles[LR].Buttons.Normal.Background.BorderColor := TAlphaColors.Null;
         aRoles[LR].Buttons.Normal.Background.Thickness := 0;
         aRoles[LR].Buttons.Normal.Text.FontFamily := 'Inter';
         aRoles[LR].Buttons.Normal.Text.Size := 14;
         aRoles[LR].Buttons.Normal.Text.Weight := TNeoTextFontWeight.SemiBold;
         aRoles[LR].Buttons.Normal.Text.Slant := TSkFontSlant.Upright;
         aRoles[LR].Buttons.Normal.Text.Color := TAlphaColors.White;
         aRoles[LR].Buttons.Normal.Icon.Fill := TAlphaColors.White;
         aRoles[LR].Buttons.Normal.Icon.Stroke := TAlphaColors.Null;
         aRoles[LR].Buttons.Normal.Icon.Thickness := 0;
         aRoles[LR].Buttons.Normal.Icon.Size := 0.6;
         aRoles[LR].Buttons.Normal.Background.Elevation := 2;
         aRoles[LR].Buttons.Normal.Background.Radius := 10;

         aRoles[LR].Buttons.Hover := aRoles[LR].Buttons.Normal;
         aRoles[LR].Buttons.Hover.Background.Color := LAccentHov;

         aRoles[LR].Buttons.Pressed := aRoles[LR].Buttons.Normal;
         aRoles[LR].Buttons.Pressed.Background.Color := LAccentPrs;
         aRoles[LR].Buttons.Pressed.Background.Elevation := 0;

         aRoles[LR].Buttons.Focused := aRoles[LR].Buttons.Normal;
         aRoles[LR].Buttons.Focused.Background.BorderColor := $FF93C5FD;
         aRoles[LR].Buttons.Focused.Background.Thickness := 2;

         aRoles[LR].Buttons.Disabled := aRoles[LR].Buttons.Normal;
         If aIsDark Then
            aRoles[LR].Buttons.Disabled.Background.Color := $FF1E293B
         Else
            aRoles[LR].Buttons.Disabled.Background.Color := $FFE2E8F0;
         aRoles[LR].Buttons.Disabled.Background.BorderColor := TAlphaColors.Null;
         aRoles[LR].Buttons.Disabled.Background.Thickness := 0;
         aRoles[LR].Buttons.Disabled.Text.Color := $FF94A3B8;
         aRoles[LR].Buttons.Disabled.Icon.Fill := $FF94A3B8;
         aRoles[LR].Buttons.Disabled.Background.Elevation := 0;
         End;

      TNeoRole.nrSecondary:
         Begin
         aRoles[LR].Buttons.Normal.Background.Color := LSecondBg;
         aRoles[LR].Buttons.Normal.Background.BorderColor := LMainBorder;
         aRoles[LR].Buttons.Normal.Background.Thickness := 1;
         aRoles[LR].Buttons.Normal.Text.FontFamily := 'Inter';
         aRoles[LR].Buttons.Normal.Text.Size := 14;
         aRoles[LR].Buttons.Normal.Text.Weight := TNeoTextFontWeight.Medium;
         aRoles[LR].Buttons.Normal.Text.Slant := TSkFontSlant.Upright;
         aRoles[LR].Buttons.Normal.Text.Color := LTextSub;
         aRoles[LR].Buttons.Normal.Icon.Fill := LIconDef;
         aRoles[LR].Buttons.Normal.Icon.Stroke := TAlphaColors.Null;
         aRoles[LR].Buttons.Normal.Icon.Thickness := 0;
         aRoles[LR].Buttons.Normal.Icon.Size := 0.6;
         aRoles[LR].Buttons.Normal.Background.Elevation := 0;
         aRoles[LR].Buttons.Normal.Background.Radius := 10;

         aRoles[LR].Buttons.Hover := aRoles[LR].Buttons.Normal;
         If aIsDark Then
            aRoles[LR].Buttons.Hover.Background.Color := $FF334155
         Else
            aRoles[LR].Buttons.Hover.Background.Color := $FFE2E8F0;

         aRoles[LR].Buttons.Pressed := aRoles[LR].Buttons.Normal;
         If aIsDark Then
            aRoles[LR].Buttons.Pressed.Background.Color := $FF475569
         Else
            aRoles[LR].Buttons.Pressed.Background.Color := $FFCBD5E1;
         aRoles[LR].Buttons.Pressed.Background.Elevation := 0;

         aRoles[LR].Buttons.Focused := aRoles[LR].Buttons.Normal;
         aRoles[LR].Buttons.Focused.Background.BorderColor := LAccentBg;
         aRoles[LR].Buttons.Focused.Background.Thickness := 2;

         aRoles[LR].Buttons.Disabled := aRoles[LR].Buttons.Normal;
         aRoles[LR].Buttons.Disabled.Background.Color := LMainBg;
         aRoles[LR].Buttons.Disabled.Background.BorderColor := TAlphaColors.Null;
         aRoles[LR].Buttons.Disabled.Background.Thickness := 0;
         aRoles[LR].Buttons.Disabled.Text.Color := $FF94A3B8;
         aRoles[LR].Buttons.Disabled.Icon.Fill := $FF94A3B8;
         aRoles[LR].Buttons.Disabled.Background.Elevation := 0;
         End;

      TNeoRole.nrMain:
         Begin
         aRoles[LR].Buttons.Normal.Background.Color := LMainBg;
         aRoles[LR].Buttons.Normal.Background.BorderColor := LMainBorder;
         aRoles[LR].Buttons.Normal.Background.Thickness := 1;
         aRoles[LR].Buttons.Normal.Text.FontFamily := 'Inter';
         aRoles[LR].Buttons.Normal.Text.Size := 14;
         aRoles[LR].Buttons.Normal.Text.Weight := TNeoTextFontWeight.Medium;
         aRoles[LR].Buttons.Normal.Text.Slant := TSkFontSlant.Upright;
         aRoles[LR].Buttons.Normal.Text.Color := LTextMain;
         aRoles[LR].Buttons.Normal.Icon.Fill := LIconDef;
         aRoles[LR].Buttons.Normal.Icon.Stroke := TAlphaColors.Null;
         aRoles[LR].Buttons.Normal.Icon.Thickness := 0;
         aRoles[LR].Buttons.Normal.Icon.Size := 0.6;
         aRoles[LR].Buttons.Normal.Background.Elevation := 0;
         aRoles[LR].Buttons.Normal.Background.Radius := 10;

         aRoles[LR].Buttons.Hover := aRoles[LR].Buttons.Normal;
         aRoles[LR].Buttons.Hover.Background.Color := LSecondBg;

         aRoles[LR].Buttons.Pressed := aRoles[LR].Buttons.Normal;
         If aIsDark Then
            aRoles[LR].Buttons.Pressed.Background.Color := $FF334155
         Else
            aRoles[LR].Buttons.Pressed.Background.Color := $FFE2E8F0;
         aRoles[LR].Buttons.Pressed.Background.Elevation := 0;

         aRoles[LR].Buttons.Focused := aRoles[LR].Buttons.Normal;
         aRoles[LR].Buttons.Focused.Background.BorderColor := LAccentBg;
         aRoles[LR].Buttons.Focused.Background.Thickness := 2;

         aRoles[LR].Buttons.Disabled := aRoles[LR].Buttons.Normal;
         aRoles[LR].Buttons.Disabled.Background.Color := LSecondBg;
         aRoles[LR].Buttons.Disabled.Background.BorderColor := TAlphaColors.Null;
         aRoles[LR].Buttons.Disabled.Background.Thickness := 0;
         aRoles[LR].Buttons.Disabled.Text.Color := $FF94A3B8;
         aRoles[LR].Buttons.Disabled.Icon.Fill := $FF94A3B8;
         aRoles[LR].Buttons.Disabled.Background.Elevation := 0;
         End;
   Else { nrPrimary }
      Begin
      aRoles[LR].Buttons.Normal.Background.Color := LPrimaryBg;
      aRoles[LR].Buttons.Normal.Background.BorderColor := LBorder;
      aRoles[LR].Buttons.Normal.Background.Thickness := 1;
      aRoles[LR].Buttons.Normal.Text.FontFamily := 'Inter';
      aRoles[LR].Buttons.Normal.Text.Size := 14;
      aRoles[LR].Buttons.Normal.Text.Weight := TNeoTextFontWeight.Medium;
      aRoles[LR].Buttons.Normal.Text.Slant := TSkFontSlant.Upright;
      aRoles[LR].Buttons.Normal.Text.Color := LTextMain;
      aRoles[LR].Buttons.Normal.Icon.Fill := LIconDef;
      aRoles[LR].Buttons.Normal.Icon.Stroke := TAlphaColors.Null;
      aRoles[LR].Buttons.Normal.Icon.Thickness := 0;
      aRoles[LR].Buttons.Normal.Icon.Size := 0.6;
      aRoles[LR].Buttons.Normal.Background.Elevation := 1;
      aRoles[LR].Buttons.Normal.Background.Radius := 10;

      aRoles[LR].Buttons.Hover := aRoles[LR].Buttons.Normal;
      If aIsDark Then
         aRoles[LR].Buttons.Hover.Background.Color := $FF1E293B
      Else
         aRoles[LR].Buttons.Hover.Background.Color := $FFF8FAFC;

      aRoles[LR].Buttons.Pressed := aRoles[LR].Buttons.Normal;
      If aIsDark Then
         aRoles[LR].Buttons.Pressed.Background.Color := $FF334155
      Else
         aRoles[LR].Buttons.Pressed.Background.Color := $FFF1F5F9;
      aRoles[LR].Buttons.Pressed.Background.Elevation := 0;

      aRoles[LR].Buttons.Focused := aRoles[LR].Buttons.Normal;
      aRoles[LR].Buttons.Focused.Background.BorderColor := LAccentBg;
      aRoles[LR].Buttons.Focused.Background.Thickness := 2;

      aRoles[LR].Buttons.Disabled := aRoles[LR].Buttons.Normal;
      If aIsDark Then
         aRoles[LR].Buttons.Disabled.Background.Color := $FF1E293B
      Else
         aRoles[LR].Buttons.Disabled.Background.Color := $FFF1F5F9;
      aRoles[LR].Buttons.Disabled.Background.BorderColor := TAlphaColors.Null;
      aRoles[LR].Buttons.Disabled.Background.Thickness := 0;
      aRoles[LR].Buttons.Disabled.Text.Color := $FF94A3B8;
      aRoles[LR].Buttons.Disabled.Icon.Fill := $FF94A3B8;
      aRoles[LR].Buttons.Disabled.Background.Elevation := 0;
      End;
      End;

   { Badges nos botões (definidos no Normal e replicados nos estados) }
   aRoles[LR].Buttons.Normal.Badge.Color       := LBadgeErr;
   aRoles[LR].Buttons.Normal.Badge.TextColor   := TAlphaColors.White;
   aRoles[LR].Buttons.Normal.Badge.BorderColor := TAlphaColors.Null;
   aRoles[LR].Buttons.Normal.Badge.Thickness   := 0;
   aRoles[LR].Buttons.Normal.Badge.Size        := 20;
   aRoles[LR].Buttons.Normal.Badge.FontSize    := 12;

   aRoles[LR].Buttons.Hover.Badge    := aRoles[LR].Buttons.Normal.Badge;
   aRoles[LR].Buttons.Pressed.Badge  := aRoles[LR].Buttons.Normal.Badge;
   aRoles[LR].Buttons.Focused.Badge  := aRoles[LR].Buttons.Normal.Badge;
   aRoles[LR].Buttons.Disabled.Badge := aRoles[LR].Buttons.Normal.Badge;

   { TitleBar }
   Case LRole Of
      TNeoRole.nrMain:
         aRoles[LR].TitleBar.Background.Color := LMainBg;
      TNeoRole.nrSecondary:
         aRoles[LR].TitleBar.Background.Color := LSecondBg;
      TNeoRole.nrAccent:
         aRoles[LR].TitleBar.Background.Color := LAccentBg;
   Else
      aRoles[LR].TitleBar.Background.Color := LPrimaryBg;
      End;
   aRoles[LR].TitleBar.Background.BorderColor := LMainBorder;
   aRoles[LR].TitleBar.Background.Thickness := 0;
   aRoles[LR].TitleBar.Background.Radius := 0;
   aRoles[LR].TitleBar.Buttons.Background.Color := TAlphaColors.Null;
   aRoles[LR].TitleBar.Buttons.Background.BorderColor := TAlphaColors.Null;
   aRoles[LR].TitleBar.Buttons.Background.Thickness := 0;
   aRoles[LR].TitleBar.Buttons.Background.Radius := 10;
   aRoles[LR].TitleBar.Buttons.Background.Elevation := 0;
   aRoles[LR].TitleBar.Title.FontFamily := 'Inter';
   aRoles[LR].TitleBar.Title.Size := 18;
   aRoles[LR].TitleBar.Title.Weight := TNeoTextFontWeight.SemiBold;
   aRoles[LR].TitleBar.Title.Slant := TSkFontSlant.Upright;
   If LRole = TNeoRole.nrAccent Then
      Begin
      aRoles[LR].TitleBar.Title.Color := TAlphaColors.White;
      aRoles[LR].TitleBar.Buttons.Icon.Fill := $FFE2E8F0;
      End
   Else
      Begin
      aRoles[LR].TitleBar.Title.Color := LTextMain;
      aRoles[LR].TitleBar.Buttons.Icon.Fill := LTextSub;
      End;
   aRoles[LR].TitleBar.Badges.Color := LBadgeErr;
   aRoles[LR].TitleBar.Badges.TextColor := TAlphaColors.White;
   aRoles[LR].TitleBar.Buttons.Icon.Stroke := TAlphaColors.Null;
   aRoles[LR].TitleBar.Buttons.Icon.Thickness := 0;
   aRoles[LR].TitleBar.Buttons.Icon.Size := 0.6;
   aRoles[LR].TitleBar.Badges.BorderColor := TAlphaColors.Null;
   aRoles[LR].TitleBar.Badges.Thickness := 0;

   { 4. Tipografia }
   aRoles[LR].Typography.Title.FontFamily := 'Inter';
   aRoles[LR].Typography.Title.Size := 20;
   aRoles[LR].Typography.Title.Weight := TNeoTextFontWeight.Bold;
   aRoles[LR].Typography.Title.Slant := TSkFontSlant.Upright;
   If LRole = TNeoRole.nrAccent Then
      aRoles[LR].Typography.Title.Color := TAlphaColors.White
   Else
      aRoles[LR].Typography.Title.Color := LTextMain;

   aRoles[LR].Typography.Subtitle.FontFamily := 'Inter';
   aRoles[LR].Typography.Subtitle.Size := 16;
   aRoles[LR].Typography.Subtitle.Weight := TNeoTextFontWeight.Medium;
   aRoles[LR].Typography.Subtitle.Slant := TSkFontSlant.Upright;
   If LRole = TNeoRole.nrAccent Then
      aRoles[LR].Typography.Subtitle.Color := $FFE2E8F0
   Else
      aRoles[LR].Typography.Subtitle.Color := LTextSub;

   aRoles[LR].Typography.Body.FontFamily := 'Inter';
   aRoles[LR].Typography.Body.Size := 14;
   aRoles[LR].Typography.Body.Weight := TNeoTextFontWeight.Normal;
   aRoles[LR].Typography.Body.Slant := TSkFontSlant.Upright;
   If LRole = TNeoRole.nrAccent Then
      aRoles[LR].Typography.Body.Color := $FFCBD5E1
   Else
      aRoles[LR].Typography.Body.Color := LTextBody;

   aRoles[LR].Typography.Caption.FontFamily := 'Inter';
   aRoles[LR].Typography.Caption.Size := 11;
   aRoles[LR].Typography.Caption.Weight := TNeoTextFontWeight.Normal;
   aRoles[LR].Typography.Caption.Slant := TSkFontSlant.Upright;
   If LRole = TNeoRole.nrAccent Then
      aRoles[LR].Typography.Caption.Color := $FF94A3B8
   Else
      aRoles[LR].Typography.Caption.Color := LTextCap;
   aRoles[LR].Typography.FontFamily := 'Inter';
   aRoles[LR].Typography.SizeDisplay := 32;
   aRoles[LR].Typography.SizeHeading := 24;
   aRoles[LR].Typography.SizeTitle := 18;
   aRoles[LR].Typography.SizeCaption := 11;

   { Presets de Background para Widgets de Texto }
   aRoles[LR].Typography.BgTransparent.Color := TAlphaColors.Null;
   aRoles[LR].Typography.BgTransparent.BorderColor := TAlphaColors.Null;
   aRoles[LR].Typography.BgTransparent.Thickness := 0;
   aRoles[LR].Typography.BgTransparent.Elevation := 0;
   aRoles[LR].Typography.BgTransparent.Radius := 0;

   aRoles[LR].Typography.BgFilled.Color := LSecondBg;
   aRoles[LR].Typography.BgFilled.BorderColor := TAlphaColors.Null;
   aRoles[LR].Typography.BgFilled.Thickness := 0;
   aRoles[LR].Typography.BgFilled.Elevation := 0;
   aRoles[LR].Typography.BgFilled.Radius := 8;

   aRoles[LR].Typography.BgOutlined.Color := TAlphaColors.Null;
   aRoles[LR].Typography.BgOutlined.BorderColor := LBorder;
   aRoles[LR].Typography.BgOutlined.Thickness := 1;
   aRoles[LR].Typography.BgOutlined.Elevation := 0;
   aRoles[LR].Typography.BgOutlined.Radius := 8;

   aRoles[LR].Typography.BgAccent.Color := LAccentBg;
   aRoles[LR].Typography.BgAccent.BorderColor := TAlphaColors.Null;
   aRoles[LR].Typography.BgAccent.Thickness := 0;
   aRoles[LR].Typography.BgAccent.Elevation := 0;
   aRoles[LR].Typography.BgAccent.Radius := 8;

   { 4. Edits }
   If LRole = TNeoRole.nrAccent Then
      Begin
      aRoles[LR].Edits.Unfocused.Background.Color := LAccentHov;
      If aIsDark Then
         aRoles[LR].Edits.Unfocused.Background.BorderColor := $FF60A5FA
      Else
         aRoles[LR].Edits.Unfocused.Background.BorderColor := $FF335C8F;
      aRoles[LR].Edits.Unfocused.Background.Thickness := 1;
      aRoles[LR].Edits.Unfocused.TextColor := TAlphaColors.White;
      aRoles[LR].Edits.Unfocused.PromptColor := $FFCBD5E1;
      aRoles[LR].Edits.Unfocused.HintColor := $FF94A3B8;
      aRoles[LR].Edits.Unfocused.Icon.Fill := $FFE2E8F0;
      End
   Else
      Begin
      aRoles[LR].Edits.Unfocused.Background.Color := LPrimaryBg;
      aRoles[LR].Edits.Unfocused.Background.BorderColor := LBorder;
      aRoles[LR].Edits.Unfocused.Background.Thickness := 1;
      aRoles[LR].Edits.Unfocused.TextColor := LTextMain;
      aRoles[LR].Edits.Unfocused.PromptColor := $FF94A3B8;
      aRoles[LR].Edits.Unfocused.HintColor := LTextCap;
      aRoles[LR].Edits.Unfocused.Icon.Fill := LTextCap;
      End;
   aRoles[LR].Edits.Unfocused.Icon.Stroke := TAlphaColors.Null;
   aRoles[LR].Edits.Unfocused.Icon.Thickness := 0;
   aRoles[LR].Edits.Unfocused.Icon.Size := 0.6;

   aRoles[LR].Edits.Focused := aRoles[LR].Edits.Unfocused;
   If LRole = TNeoRole.nrAccent Then
      Begin
      aRoles[LR].Edits.Focused.Background.BorderColor := TAlphaColors.White;
      aRoles[LR].Edits.Focused.PromptColor := TAlphaColors.White;
      aRoles[LR].Edits.Focused.Icon.Fill := TAlphaColors.White;
      End
   Else
      Begin
      aRoles[LR].Edits.Focused.Background.BorderColor := LAccentBg;
      aRoles[LR].Edits.Focused.PromptColor := LAccentBg;
      aRoles[LR].Edits.Focused.Icon.Fill := LAccentBg;
      End;
   aRoles[LR].Edits.Focused.Background.Thickness := 2;

   aRoles[LR].Edits.Warning := aRoles[LR].Edits.Unfocused;
   If aIsDark Then
      aRoles[LR].Edits.Warning.Background.Color := $FF451A03
   Else
      aRoles[LR].Edits.Warning.Background.Color := $FFFEF3C7;
   aRoles[LR].Edits.Warning.Background.BorderColor := $FFF59E0B;
   aRoles[LR].Edits.Warning.Background.Thickness := 1.5;

   aRoles[LR].Edits.Error := aRoles[LR].Edits.Unfocused;
   If aIsDark Then
      aRoles[LR].Edits.Error.Background.Color := $FF450A0A
   Else
      aRoles[LR].Edits.Error.Background.Color := $FFFEF2F2;
   aRoles[LR].Edits.Error.Background.BorderColor := $FFEF4444;
   aRoles[LR].Edits.Error.Background.Thickness := 1.5;

   aRoles[LR].Edits.Disabled := aRoles[LR].Edits.Unfocused;
   aRoles[LR].Edits.Disabled.Background.Color := LSecondBg;
   aRoles[LR].Edits.Disabled.TextColor := $FF94A3B8;
   aRoles[LR].Edits.Font := aRoles[LR].Typography.Body;
   aRoles[LR].Edits.Radius := 10;

   { 5. Barras e Toggles }
   aRoles[LR].Bars.TrackBar.TrackColor := $FFE2E8F0;
   If aIsDark Then aRoles[LR].Bars.TrackBar.TrackColor := $FF334155;
   aRoles[LR].Bars.TrackBar.ActiveTrackColor := LAccentBg;
   aRoles[LR].Bars.TrackBar.ThumbColor := TAlphaColors.White;
   aRoles[LR].Bars.TrackBar.ThumbBorder.BorderColor := LAccentBg;
   aRoles[LR].Bars.TrackBar.ThumbBorder.Thickness := 2.0;
   aRoles[LR].Bars.TrackBar.ThumbSize := 18;
   aRoles[LR].Bars.TrackBar.TrackThickness := 4;

   aRoles[LR].Bars.Progress.TrackColor := aRoles[LR].Bars.TrackBar.TrackColor;
   aRoles[LR].Bars.Progress.ActiveTrackColor := LAccentBg;
   aRoles[LR].Bars.Progress.TrackThickness := 4;

   aRoles[LR].Bars.Toggle.BoxColorUnchecked := aRoles[LR].Bars.TrackBar.TrackColor;
   aRoles[LR].Bars.Toggle.BoxColorChecked := LAccentBg;
   aRoles[LR].Bars.Toggle.CheckMarkColor := TAlphaColors.White;
   aRoles[LR].Bars.Toggle.BorderUnchecked.BorderColor := LBorder;
   aRoles[LR].Bars.Toggle.BorderUnchecked.Thickness := 1;
   aRoles[LR].Bars.Toggle.BorderChecked.BorderColor := LAccentBg;
   aRoles[LR].Bars.Toggle.BorderChecked.Thickness := 1;
   aRoles[LR].Bars.Toggle.Radius := 12;

   aRoles[LR].Bars.PillSelect.ActiveTrackColor := $FFF1F5F9;
   If aIsDark Then aRoles[LR].Bars.PillSelect.ActiveTrackColor := $FF1E293B;
   aRoles[LR].Bars.PillSelect.TrackColor := $FF94A3B8;
   If aIsDark Then aRoles[LR].Bars.PillSelect.TrackColor := $FF64748B;
   aRoles[LR].Bars.PillSelect.ThumbColor := LAccentBg;
   aRoles[LR].Bars.PillSelect.ThumbSize := 20;
   aRoles[LR].Bars.PillSelect.TrackThickness := 28;

   { 7. Diálogos }
   If aIsDark Then
      aRoles[LR].Dialogs.OverlayBackdrop := $B3000000
   Else
      aRoles[LR].Dialogs.OverlayBackdrop := $7A0F172A;
   aRoles[LR].Dialogs.CardSurface := aRoles[LR].Panels.Primary.Background;
   aRoles[LR].Dialogs.CardSurface.Elevation := 8;
   aRoles[LR].Dialogs.CardSurface.Radius := 18;
   aRoles[LR].Dialogs.TitleFont := aRoles[LR].Typography.Title;
   aRoles[LR].Dialogs.MessageFont := aRoles[LR].Typography.Body;
   aRoles[LR].Dialogs.IconInfo.Fill := $FF2563EB;
   aRoles[LR].Dialogs.IconSuccess.Fill := $FF10B981;
   aRoles[LR].Dialogs.IconWarning.Fill := $FFF59E0B;
   aRoles[LR].Dialogs.IconError.Fill := $FFEF4444;
   aRoles[LR].Dialogs.CancelButton := aRoles[LR].Buttons;

   { 7. Waits }
   aRoles[LR].Waits.PrimaryColor := LAccentBg;
   aRoles[LR].Waits.SecondaryColor := aRoles[LR].Bars.TrackBar.TrackColor;
   aRoles[LR].Waits.OverlayColor := $660F172A;
   aRoles[LR].Waits.Thickness := 3;

   { 8. Badges fora dos botões }
   aRoles[LR].Badges.Color       := LBadgeErr;
   aRoles[LR].Badges.TextColor   := TAlphaColors.White;
   aRoles[LR].Badges.BorderColor := TAlphaColors.Null;
   aRoles[LR].Badges.Thickness   := 0;
   aRoles[LR].Badges.Size        := 20;
   aRoles[LR].Badges.FontSize    := 12;

   { 9. NaviBar }
   aRoles[LR].NaviBar.Background.Color       := LPrimaryBg;
   aRoles[LR].NaviBar.Background.BorderColor := LMainBorder;
   aRoles[LR].NaviBar.Background.Thickness   := 0;
   aRoles[LR].NaviBar.Background.Radius      := 0;
   aRoles[LR].NaviBar.Background.Corners     := TNeoRadius.Create(0);
   aRoles[LR].NaviBar.Background.Elevation   := 0;
   aRoles[LR].NaviBar.BarHeight              := 56;
   aRoles[LR].NaviBar.Margins                := TRectF.Create(0, 0, 0, 0);

   aRoles[LR].NaviBar.IndexSettings.Color           := LAccentBg;
   aRoles[LR].NaviBar.IndexSettings.BorderColor     := TAlphaColors.Null;
   aRoles[LR].NaviBar.IndexSettings.BorderThickness := 0;
   aRoles[LR].NaviBar.IndexSettings.Radius          := TNeoRadius.Create(0);
   aRoles[LR].NaviBar.IndexSettings.Margins         := TRectF.Create(0, 0, 0, 0);

   { Items: Normal }
   aRoles[LR].NaviBar.Items.Icon.Fill        := LTextCap;
   aRoles[LR].NaviBar.Items.Icon.Stroke      := TAlphaColors.Null;
   aRoles[LR].NaviBar.Items.Icon.Thickness   := 0;
   aRoles[LR].NaviBar.Items.Icon.Size        := 0.6;
   aRoles[LR].NaviBar.Items.Text             := aRoles[LR].Typography.Caption;
   aRoles[LR].NaviBar.Items.Text.Color       := LTextCap;
   aRoles[LR].NaviBar.Items.Badge.HorzAlign   := TNeoBadgeAlignment.TrailingEdge;
   aRoles[LR].NaviBar.Items.Badge.VertAlign   := TNeoBadgeAlignment.LeadingEdge;
   aRoles[LR].NaviBar.Items.Badge.MidOnBorder := True;
   aRoles[LR].NaviBar.Items.Badge.Color       := LBadgeErr;
   aRoles[LR].NaviBar.Items.Badge.TextColor   := TAlphaColors.White;
   aRoles[LR].NaviBar.Items.Badge.BorderColor := TAlphaColors.Null;
   aRoles[LR].NaviBar.Items.Badge.Thickness   := 0;
   aRoles[LR].NaviBar.Items.Badge.Size        := 18;
   aRoles[LR].NaviBar.Items.Badge.Elevation   := 0;

   { SelectedItem }
   aRoles[LR].NaviBar.SelectedItem.Icon.Fill        := TAlphaColors.White;
   aRoles[LR].NaviBar.SelectedItem.Icon.Stroke      := TAlphaColors.Null;
   aRoles[LR].NaviBar.SelectedItem.Icon.Thickness   := 0;
   aRoles[LR].NaviBar.SelectedItem.Icon.Size        := 0.6;
   aRoles[LR].NaviBar.SelectedItem.Text             := aRoles[LR].Typography.Caption;
   aRoles[LR].NaviBar.SelectedItem.Text.Color       := LAccentBg;
   aRoles[LR].NaviBar.SelectedItem.Badge            := aRoles[LR].NaviBar.Items.Badge;
   End;

For LRole := Low(TNeoRole) To High(TNeoRole) Do
   aRoles[Ord(LRole)].Dialogs.ConfirmButton := aRoles[Ord(TNeoRole.nrAccent)].Buttons;
End;

Procedure TNeoTheme.BuildRoles;
Var
   LRoles : TArray<TNeoRoleDefinition>;
   LDiv   : TAlphaColor;
   LOvl   : TAlphaColor;
   LRole  : TNeoRole;
Begin
BuildDefaultRolesForMode(FMode = TNeoThemeMode.tmDark, LRoles, LDiv, LOvl);
For LRole := Low(TNeoRole) To High(TNeoRole) Do
   FRoles[LRole] := LRoles[Ord(LRole)];
FColors.Divider := LDiv;
FColors.Overlay := LOvl;
End;

Function TNeoTheme.ActiveRole(Const aRole : TNeoRole) : TNeoRoleDefinition;
Begin
Result := FRoles[aRole];
End;

Function TNeoTheme.Role(Const aRole : TNeoRole) : TNeoRoleDefinition;
Begin
Result := FRoles[aRole];
End;

Procedure TNeoTheme.ToggleMode;
Begin
TNeoThemeManager.Instance.ToggleMode;
End;

Function TNeoTheme.GetPanels : TNeoPanelsCatalog;
Begin
Result := FRoles[TNeoRole.nrPrimary].Panels;
End;

Function TNeoTheme.GetButtons : TNeoButtonThemeSpec;
Begin
Result := FRoles[TNeoRole.nrPrimary].Buttons;
End;

Function TNeoTheme.GetTypography : TNeoTypographyCatalog;
Begin
Result := FRoles[TNeoRole.nrPrimary].Typography;
End;

Function TNeoTheme.GetEdits : TNeoEditsCatalog;
Begin
Result := FRoles[TNeoRole.nrPrimary].Edits;
End;

Function TNeoTheme.GetBars : TNeoBarsCatalog;
Begin
Result := FRoles[TNeoRole.nrPrimary].Bars;
End;

Function TNeoTheme.GetDialogs : TNeoDialogsCatalog;
Begin
Result := FRoles[TNeoRole.nrPrimary].Dialogs;
End;

Function TNeoTheme.GetWaits : TNeoWaitsCatalog;
Begin
Result := FRoles[TNeoRole.nrPrimary].Waits;
End;

Function TNeoTheme.GetBadges : TNeoBadgeSpec;
Begin
Result := FRoles[TNeoRole.nrPrimary].Badges;
End;

Procedure TNeoThemeManager.ToggleMode;
Begin
If FTheme <> Nil Then
   Begin
   If FTheme.Mode = TNeoThemeMode.tmDark Then
      SetTheme(FTheme.Style, TNeoThemeMode.tmLight, FData)
   Else
      SetTheme(FTheme.Style, TNeoThemeMode.tmDark, FData);
   End;
End;

Procedure TNeoThemeManager.SetNeuPalette(Const aPalette : TNeoNeuPalette);
Var
   LMode : TNeoThemeMode;
Begin
FData.Neumorphism.Palette := aPalette;
If FTheme <> Nil Then
   LMode := FTheme.Mode
Else
   LMode := TNeoThemeMode.tmLight;
FreeAndNil(FTheme);
FTheme := TNeoTheme.Create(TNeoThemeStyle.tsNeumorphism, LMode, FData);
TNeoMessageBus.Current.Publish('THEME_CHANGED', Nil);
If Assigned(FOnThemeChanged) Then FOnThemeChanged(Self);
End;

Procedure TNeoThemeManager.SetTheme(aStyle : TNeoThemeStyle; aMode : TNeoThemeMode; aData : TNeoThemeData);
Begin
If (FTheme <> Nil) And (FTheme.Style = aStyle) And (FTheme.Mode = aMode) And (aData = Nil) Then Exit;
If aData <> Nil Then FData.Assign(aData);
FreeAndNil(FTheme);
FTheme := TNeoTheme.Create(aStyle, aMode, FData);
TNeoMessageBus.Current.Publish('THEME_CHANGED', Nil);
If Assigned(FOnThemeChanged) Then FOnThemeChanged(Self);
End;

{ ============================================================================ }
{ Atalhos Globais                                                              }
{ ============================================================================ }

Function NeoTheme : TNeoTheme;
Begin
Result := TNeoThemeManager.Instance.Theme;
If Result = Nil Then
   Result := TNeoThemeManager.Instance.Theme;
End;

Initialization
   TNeoThemeManager.FInstance := Nil;

Finalization
   TNeoThemeManager.FreeInstance;

End.
