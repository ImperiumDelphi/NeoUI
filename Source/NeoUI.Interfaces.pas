Unit NeoUI.Interfaces;

Interface

Uses
   System.Types,
   System.Math,
   System.UITypes,
   System.Classes,
   System.SysUtils,
   System.Rtti,
   FMX.Types,
   FMX.Graphics,
   FMX.Controls,
   System.Skia;

Type
   Colors                      = TAlphaColors;
   {$SCOPEDENUMS ON}
   TNeoAlign                   = (None, Top, Bottom, Left, Right, MostTop, MostBottom, MostLeft, MostRight, Client, Contents, Center, VertCenter, HorzCenter);
   TNeoPlaybackState           = (psStopped, psBuffering, psPlaying, psPaused, psEnded, psError);
   TNeoMediaSourceKind         = (mkFile, mkHttp, mkHls, mkDash, mkRtsp);
   TNeoMediaType               = (mtImage, mtVideo, mtAudio);
   TNeoMediaKinds              = set of TNeoMediaType;
   TNeoMediaButton             = (mbPlay, mbPause, mbStop, mbRecord, mbSkipBack, mbSkipForward);
   TNeoMediaControlOrientation = (mcHorizontal, mcVertical);
   TNeoLengthAdjust            = (laNone, laSpacing, laSpacingAndGlyphs);
   TNeoTouchControl        = (tcClick, tcScroll, tcZoom, tcScrollZoom, tcManual);
   TNeoTouchType           = (ttDown, ttMove, ttUp, ttEnter, ttLeave, ttStartZoom, ttZoom, ttEndZoom, ttCancel);
   TNeoCheckButtonType     = (ctCheck, ctCheckBox, ctRadioButton, ctSwitch, ctSwitchSquare, ctTrack, ctTrackSquare, ctCheckCircle, ctDot, ctIcon, ctPill);
   TNeoFlip                = (ifNone, ifVertical, ifHorizontal, ifBoth);
   TNeoStackOrientation    = (Horizontal, Vertical);
   TNeoStackAlignment      = (Start, Center, Trailing, SpaceBetween);
   TNeoWavyProgressStyle   = (Linear, Circular);
   TNeoWavyThumbStyle      = (Circle, Diamond, Barb);
   TNeoWavyAmplitudeStyle  = (Fixed, Incremental);
   TNeoFabPosition         = (fbStart, fbTrailing);
   TNeoGradientKind        = (gkLinear, gkRadial, gkSweep);
   TNeoTextAnchor          = (taStart, taMiddle, taEnd);
   TNeoDominantBaseline    = (dbAuto, dbCentral, dbMiddle, dbHanging, dbAlphabetic, dbIdeographic, dbMathematical);
   TNeoFontWeight          = (fwNormal, fwBold, fwBolder, fwLighter);
   TNeoTextRendering       = (trAuto, trOptimizeSpeed, trOptimizeLegibility, trGeometricPrecision);
   TNeoShapeRendering      = (srAuto, srOptimizeSpeed, srCrispEdges, srGeometricPrecision);
   TNeoWaitType            = (CircleSpin, ThreeDotsBounce, WindowsRing, Pulse, Wave, DualRing, Clock, Gear, FadingGrid, InfinityLoop, Custom);
   TNeoBadgeAlignment      = (LeadingEdge, Center, TrailingEdge);
   TNeoButtonAlignText     = (Top, Bottom, Left, Right);
   TNeoSplitButtonMode     = (sbmExecute, sbmSelect);
   TNeoPushPlatform        = (ppUnknown, ppAndroid, ppIOS, ppWindows);
   TNeoPushState           = (psIdle, psStarting, psRegistered, psPermissionDenied, psError);

   TNeoPushPair = Record
      Key   : String;
      Value : String;
   End;

   TNeoPushMessage = Record
      Id              : String;
      Title           : String;
      Body            : String;
      PayloadJson     : String;
      Data            : TArray<TNeoPushPair>;
      WasInForeground : Boolean;
      FromClick       : Boolean;
      ReceivedAt      : TDateTime;
      Function GetValue(Const aKey : String) : String;
   End;

   TNeoPushTokenEvent   = Procedure(Sender : TObject; Const aToken : String; Const aPlatform : TNeoPushPlatform) Of Object;
   TNeoPushMessageEvent = Procedure(Sender : TObject; Const aMessage : TNeoPushMessage) Of Object;
   TNeoPushErrorEvent   = Procedure(Sender : TObject; Const aError : String) Of Object;
   TNeoTitleBarElement     = (teBack, teTitle, teButtons, teAction);
   TNeoTitleBarButtonType  = (tbBack, tbAction, tbCustom);
   TNeoInputType           = (itText, itNumber, itPhone, itEmail, itUrl, itPassword, itNumberDecimal, itNumberSigned, itMultiLine, itDate, itTime, itDateTime);
   TNeoImeAction           = (iaDone, iaNext, iaSearch, iaGo, iaSend, iaNone);
   TNeoCapitalization      = (capNone, capSentences, capWords, capAllCharacters);
   TNeoPromptType          = (ptInner, ptInside, ptAbove);
   TNeoEditType            = (etFloat, etFloatNoPoint, etNumeric, etAlpha, etDate, etTime, etDateTime);
   TNeoCursorType          = (ctInsert, ctReplace);
   TNeoMapType             = (None = 0, Normal = 1, Satellite = 2, Hybrid = 3, Terrain = 4);
   TNeoMapGestureOption    = (goZoom, goTilt, goScroll, goRotate);
   TNeoMapControlOption    = (coZoom, coCompass, coMyLocation);
   TNeoMapLayerOption      = (loPointsOfInterest, loBuildings, loUserLocation, loTraffic, loFollowWithHeading);
   TNeoMapAnimationType    = (atNative, atLinear);

   TNeoMapGestureOptions   = set of TNeoMapGestureOption;
   TNeoMapControlOptions   = set of TNeoMapControlOption;
   TNeoMapLayerOptions     = set of TNeoMapLayerOption;

   TNeoFlashMode           = (fmAuto, fmOn, fmOff);
   TNeoCameraFacing        = (cfBack, cfFront, cfExternal);
   { Orientação alvo da captura (foto), independente da rotação da Activity.
     Espelha Surface.ROTATION_0/90/180/270 e AVCaptureVideoOrientation. }
   TNeoCaptureRotation     = (
      crRotation0,    { portrait natural }
      crRotation90,   { landscape — topo à esquerda }
      crRotation180,  { portrait invertido }
      crRotation270); { landscape — topo à direita }
   TNeoCameraAspect        = (
      ca16x9,  { 16:9 deitado (paisagem) — default }
      ca9x16,  { 16:9 em pé (retrato) }
      ca4x3,   { 4:3 deitado }
      ca3x4);  { 4:3 em pé }
   TNeoWhiteBalance        = (wbAuto, wbSunny, wbCloudy, wbIncandescent, wbFluorescent);
   TNeoPhotoResolution     = (prLow_480p, prMedium_720p, prHigh_1080p, prUltra_4K, prMax);
   TNeoVideoResolution     = (vrSD_480p, vrHD_720p, vrFullHD_1080p, vrUHD_4K, vrMax);

   TNeoFrameFormat         = (ffNV21, ffYUV420, ffBGRA);
   
   TNeoImageScaleMode      = (Stretch, Fit, Fill, FillLeading, FillTrailing);
   TNeoSelectionMode       = (smNone, smSingle, smMulti);
   TNeoScrollBarKind       = (sbNone, sbClassic, sbSide);
   TNeoDataCardType        = (ctData, ctHeader);
   TNeoListItemKind        = (likData, likCard);
   TNeoFieldType           = (ftNumeric, ftString, ftIcon, ftImage, ftPrice, ftValue, ftButton, ftRating);

   TNeoCarouselVariant     = (MultiBrowse, CenterBrowse, List, FullScreen);
   TNeoCarouselFlingMode   = (SingleAdvance, MultiBrowseFling);

   TNeoHintPosition        = (hpTop, hpBottom, hpLeft, hpRight);
   TNeoHintAlignment       = (haLeading, haCenter, haTrailing);

   { Sensor Instrument Widgets }
   TNeoCompassMode         = (cmRotatingNeedle, cmRotatingDial);
   TNeoInclinometerStyle   = (isSpiritLevel, isHorizon);
   TNeoGyroUnitMode        = (guRadPerSec, guDegPerSec);

   { Neumorphism Style Presets & Primitives }
   TNeoNeuPalette          = (npSoftGray, npOffWhite, npSlateBlue);
   TNeoNeuDepth            = (ndSubtle, ndNormal, ndDeep);
   TNeoNeuIconStyle        = (nisEngraved, nisFlat);
   TNeoNeuSurface          = (nsFlat, nsConvex, nsConcave);
   TNeoHintState           = (hsHidden, hsVisible);

   TNeoRadiusType          = (rtNone, rtSmall, rtMedium, rtLarge, rtCustom);
   TNeoThemeStyle          = (tsFlat, tsNeumorphism, tsClaymorphism);
   TNeoThemeMode           = (tmLight, tmDark);

   { Sombra do tema. O programador escolhe pelos métodos .Theme.State… }
   TNeoElevation           = (evNone, evRaised, evFloating, evPressed, evCustom);

   {$SCOPEDENUMS ON}
   TNeoTextFontWeight = (
      Invisible, Thin, ExtraLight, Light, Normal, Medium,
      SemiBold, Bold, ExtraBold, Black, ExtraBlack
   );
   {$SCOPEDENUMS OFF}

   { ======================================================================== }
   { Novo Sistema de 4 Papéis Globais do NeoUI                                }
   { ======================================================================== }

   TNeoRole = (
      nrMain,      // 1. Principal (Canvas / Window / Form)
      nrPrimary,   // 2. Primário (Surface / Standard Panel / Cards / Padrão de todos os widgets)
      nrSecondary, // 3. Secundário (Muted / Inset / Painéis de apoio)
      nrAccent     // 4. Destaque (Accent / Hero / Elevated / Ações)
   );

Const
   nrDefault = TNeoRole.nrPrimary;

Type
   TNeoShadowSpec = Record
      Color   : TAlphaColor;
      Blur    : Single;
      OffsetX : Single;
      OffsetY : Single;
      Spread  : Single;
      Inner   : Boolean;
   End;

   TNeoRadius = Record
      TopLeft     : Single;
      TopRight    : Single;
      BottomRight : Single;
      BottomLeft  : Single;
      Constructor Create(Const aAll : Single); Overload;
      Constructor Create(Const aTL, aTR, aBR, aBL : Single); Overload;
      Function IsUniform : Boolean;
      Function IsEmpty   : Boolean;
   End;

   TNeoBackgroundSpec = Record
      Color       : TAlphaColor;
      BorderColor : TAlphaColor;
      Thickness   : Single;
      Radius      : Single;
      Corners     : TNeoRadius;
      Elevation   : Single;
   End;

   TNeoPanelSpec = TNeoBackgroundSpec;

   {$SCOPEDENUMS ON}
   TNeoPanelKind = (Primary, Main, Secondary, Accent);
   {$SCOPEDENUMS OFF}

   TNeoPanelSurfaceSpec = Record
      Background : TNeoBackgroundSpec;
      Shadow     : TNeoShadowSpec;
   End;

   TNeoFontSpec = Record
      FontFamily : String;
      Size       : Single;
      Color      : TAlphaColor;
      Weight     : TNeoTextFontWeight;
      Slant      : TSkFontSlant;
   End;

   TNeoIconSpec = Record
      Fill        : TAlphaColor;
      Stroke      : TAlphaColor;
      Thickness   : Single;
      Size        : Single;
   End;

   TNeoIconsCatalog = Record
      Standard : TNeoIconSpec; // Ícone geral / padrão do papel
      Text     : TNeoIconSpec; // Ícones para Textos (IconText, Badges, Chips)
   End;



   TNeoPanelsCatalog = Record
      Main      : TNeoPanelSurfaceSpec; // Janela / Form / Fundo
      Primary   : TNeoPanelSurfaceSpec; // Painel / Card de trabalho
      Secondary : TNeoPanelSurfaceSpec; // Painel secundário / Inset
      Accent    : TNeoPanelSurfaceSpec; // Painel destaque / Hero
   End;

   TNeoBadgeSpec = Record
      Color       : TAlphaColor;
      TextColor   : TAlphaColor;
      BorderColor : TAlphaColor;
      Thickness   : Single;
      Size        : Single;
      FontSize    : Single;
   End;

   TNeoButtonVisualState = Record
      Background : TNeoBackgroundSpec;
      Shadow     : TNeoShadowSpec;
      Text       : TNeoFontSpec;
      Icon       : TNeoIconSpec;
      Badge      : TNeoBadgeSpec;
   End;

   TNeoButtonThemeSpec = Record
      Normal   : TNeoButtonVisualState;
      Hover    : TNeoButtonVisualState;
      Pressed  : TNeoButtonVisualState;
      Focused  : TNeoButtonVisualState;
      Disabled : TNeoButtonVisualState;
   End;

   TNeoTitleBarSpec = Record
      Background : TNeoBackgroundSpec;
      Buttons    : TNeoButtonVisualState;
      Title      : TNeoFontSpec;
      Badges     : TNeoBadgeSpec;
   End;

   {$SCOPEDENUMS ON}
   TNeoTextBgStyle = (Transparent, Filled, Outlined, Accent);
   {$SCOPEDENUMS OFF}

   TNeoSpinValueKind = (svkInteger, svkFloat);
   TNeoTimeSlotMode  = (tsmSingle, tsmMulti);
   TNeoTimeSlotState = (tssAvailable, tssSelected, tssBusy, tssBlocked);

   TNeoTypographyCatalog = Record
      Title         : TNeoFontSpec; // Título (Display / Header 18-24px, Bold)
      Subtitle      : TNeoFontSpec; // Subtítulo (Heading 15-17px, Medium)
      Body          : TNeoFontSpec; // Descritivo / Leitura (13-14px, Normal)
      Caption       : TNeoFontSpec; // Auxiliar / Labels pequenos (11-12px)
      FontFamily    : String;       // Família de fonte global do catálogo
      BgTransparent : TNeoPanelSpec; // Fundo transparente (padrão para textos)
      BgFilled      : TNeoPanelSpec; // Fundo suave de superfície (tags, chips)
      BgOutlined    : TNeoPanelSpec; // Fundo contornado (1px de borda)
      BgAccent      : TNeoPanelSpec; // Fundo de destaque (badges, contadores)
      SizeDisplay   : Single;       // Compatibilidade Display
      SizeHeading   : Single;       // Compatibilidade Heading
      SizeTitle     : Single;       // Compatibilidade Title
      SizeBody      : Single;       // Compatibilidade Body
      SizeCaption   : Single;       // Compatibilidade Caption
   End;

   TNeoEditVisualState = Record
      Background  : TNeoBackgroundSpec;
      TextColor   : TAlphaColor;
      PromptColor : TAlphaColor;
      HintColor   : TAlphaColor;
      Icon        : TNeoIconSpec;
   End;

   TNeoEditsCatalog = Record
      Unfocused : TNeoEditVisualState; // Repouso
      Focused   : TNeoEditVisualState; // Em Foco (anel de foco ativo)
      Warning   : TNeoEditVisualState; // Em Atenção
      Error     : TNeoEditVisualState; // Em Erro
      Disabled  : TNeoEditVisualState; // Desabilitado
      Font      : TNeoFontSpec;
      Radius    : Single;
   End;

   TNeoTrackVisualSpec = Record
      TrackColor       : TAlphaColor;
      ActiveTrackColor : TAlphaColor;
      ThumbColor       : TAlphaColor;
      ThumbBorder      : TNeoBackgroundSpec;
      ThumbShadow      : TNeoShadowSpec;
      ThumbSize        : Single;
      TrackThickness   : Single;
   End;

   TNeoToggleVisualSpec = Record
      BoxColorUnchecked : TAlphaColor;
      BoxColorChecked   : TAlphaColor;
      CheckMarkColor    : TAlphaColor;
      BorderUnchecked   : TNeoBackgroundSpec;
      BorderChecked     : TNeoBackgroundSpec;
      Radius            : Single;
   End;

   TNeoBarsCatalog = Record
      TrackBar   : TNeoTrackVisualSpec;  // Sliders e Trackbars
      Progress   : TNeoTrackVisualSpec;  // Barras de progresso lineares e onduladas
      Toggle     : TNeoToggleVisualSpec; // Checkboxes e Switches
      PillSelect : TNeoTrackVisualSpec;  // Seletores em pilula
      Icons      : TNeoIconSpec;         // Ícones das barras do papel
   End;

   TNeoDialogsCatalog = Record
      OverlayBackdrop : TAlphaColor;
      CardSurface     : TNeoPanelSpec;
      TitleFont       : TNeoFontSpec;
      MessageFont     : TNeoFontSpec;
      IconInfo        : TNeoIconSpec;
      IconSuccess     : TNeoIconSpec;
      IconWarning     : TNeoIconSpec;
      IconError       : TNeoIconSpec;
      ConfirmButton   : TNeoButtonThemeSpec;
      CancelButton    : TNeoButtonThemeSpec;
   End;

   TNeoWaitsCatalog = Record
      PrimaryColor   : TAlphaColor;
      SecondaryColor : TAlphaColor;
      OverlayColor   : TAlphaColor;
      Thickness      : Single;
   End;

   TNeoNaviBarBadgeSpec = Record
      HorzAlign   : TNeoBadgeAlignment;
      VertAlign   : TNeoBadgeAlignment;
      MidOnBorder : Boolean;
      Size        : Single;
      Color       : TAlphaColor;
      TextColor   : TAlphaColor;
      BorderColor : TAlphaColor;
      Thickness   : Single;
      Elevation   : Single;
   End;

   TNeoNaviBarItemSpec = Record
      Icon  : TNeoIconSpec;
      Text  : TNeoFontSpec;
      Badge : TNeoNaviBarBadgeSpec;
   End;

   TNeoNaviBarIndexSpec = Record
      Color           : TAlphaColor;
      BorderColor     : TAlphaColor;
      BorderThickness : Single;
      Margins         : TRectF;
      Radius          : TNeoRadius;
   End;

   TNeoNaviBarSpec = Record
      Background    : TNeoBackgroundSpec;
      Items         : TNeoNaviBarItemSpec;
      SelectedItem  : TNeoNaviBarItemSpec;
      IndexSettings : TNeoNaviBarIndexSpec;
      Margins       : TRectF;
      BarHeight     : Single;
   End;

   TNeoRoleDefinition = Record
      Panels     : TNeoPanelsCatalog;
      Buttons    : TNeoButtonThemeSpec;
      Typography : TNeoTypographyCatalog;
      Edits      : TNeoEditsCatalog;
      Bars       : TNeoBarsCatalog;
      Icons      : TNeoIconsCatalog;
      Dialogs    : TNeoDialogsCatalog;
      Waits      : TNeoWaitsCatalog;
      Badges     : TNeoBadgeSpec;
      NaviBar    : TNeoNaviBarSpec;
      TitleBar   : TNeoTitleBarSpec;
   End;

   TNeoThemeModePalette = Record
      Roles : Array[TNeoRole] Of TNeoRoleDefinition;
   End;

   TNeoDataItemRecord = Record
      Kind         : TNeoListItemKind;
      TemplateName : String;
      Values       : TArray<String>;
      CardWidget   : TObject;
      PosY         : Single;
      Height       : Single;
      ColIndex     : Integer;
      PosX         : Single;
      Width        : Single;
      LineIndex    : Integer;
      ForceBreak   : Boolean;
      Selected     : Boolean;
      ItemIndex    : Integer;
      TagInteger   : Integer;
      TagFloat     : Single;
      TagObject    : TObject;
      TagString    : String[16];
      Class Function NilItem : TNeoDataItemRecord; Static;
      Function IsNil : Boolean;
   End;

   TNeoLocationPriority    = (HighAccuracy, Balanced, PowerSave, NoPower);
   TNeoLocationContext     = (Other, Automotive, Fitness, Navigation);

   TNeoCameraFrame = record
      Width       : Integer;
      Height      : Integer;
      Data        : Pointer;
      DataSize    : Integer;
      Format      : TNeoFrameFormat;
      Rotation    : Integer;
      NativeObject: Pointer;
      end;

   TNeoOnCameraFrame = procedure(Sender : TObject; const aFrame : TNeoCameraFrame) of object;

   TNeoMapCoordinate = record
      Latitude: Double;
      Longitude: Double;
      class function Create(const Latitude: Double; const Longitude: Double): TNeoMapCoordinate; static; inline;
      class function Zero: TNeoMapCoordinate; static; inline;
      class operator Equal(const ACoordinate1, ACoordinate2: TNeoMapCoordinate): Boolean;
      class operator NotEqual(const ACoordinate1, ACoordinate2: TNeoMapCoordinate): Boolean;
      end;

   TNeoMapBounds = record
      SouthWest: TNeoMapCoordinate;
      NorthEast: TNeoMapCoordinate;
      class function Create(const SouthWest, NorthEast: TNeoMapCoordinate): TNeoMapBounds; static; inline;
      end;

   TNeoLocationData = record
      Coordinate : TNeoMapCoordinate;
      Altitude   : Double;
      Speed      : Double;
      Bearing    : Double;
      Accuracy   : Double;
      Timestamp  : TDateTime;
   end;

   TNeoMagnetometerData = record
      X, Y, Z      : Double; // Microteslas (uT)
      Heading      : Double; // Magnetic North (0-359)
      TrueHeading  : Double; // True North (requires GPS)
      Accuracy     : Double; // incerteza em graus; < 0 = não confiável (iOS nativo / Android mapeado)
      Timestamp    : TDateTime;
   end;

   INeoMagnetometer = interface
      ['{6115982C-8686-45E5-9D72-BC0B326C3615}']
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  OnChanged(const aProc: TProc<TNeoMagnetometerData>): INeoMagnetometer;
   end;

   TNeoSensorRate = (srNormal, srUI, srGame, srFastest);

   TNeoAccelerometerData = record
      X, Y, Z   : Double; // m/s^2
      Pitch     : Double; // Inclinação frontal/traseira (graus)
      Roll      : Double; // Inclinação lateral (graus)
      Timestamp : TDateTime;
   end;

   INeoAccelerometer = interface
      ['{A6694C9F-0284-4F11-A5E8-E790D220AD65}']
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  OnChanged(const aProc: TProc<TNeoAccelerometerData>): INeoAccelerometer;
      function  RateNormal : INeoAccelerometer;
      function  RateUI : INeoAccelerometer;
      function  RateGame : INeoAccelerometer;
      function  RateFastest : INeoAccelerometer;
   end;

   { Orientação física do aparelho (acelerômetro), independente da rotação da Activity.
     Útil com UI locked em portrait — ex.: TargetRotation da câmera / ângulo de ícones.
     Singleton via Hardware.ScreenRotation: último OnChanged vence. }
   INeoScreenRotation = interface
      ['{B7E4C1A0-9D2F-4E8B-A6C3-1F0E5D8A9B2C}']
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  Current   : TNeoCaptureRotation;
      function  Degrees   : Integer; { 0 / 90 / 180 / 270 }
      function  OnChanged(const aProc: TProc<TNeoCaptureRotation>): INeoScreenRotation;
      function  Hysteresis(const aDegrees: Integer): INeoScreenRotation; { default 35 }
   end;

   { Azimute da lente da câmera (0..360°, 0 = Norte magnético, sentido horário).
     Fachada: Magnetometer + ScreenRotation + Facing. Singleton via Hardware.CameraHeading. }
   TNeoCameraHeadingData = record
      Heading     : Double;              { lente → Norte magnético, 0..360 }
      TrueHeading : Double;              { Norte verdadeiro se disponível; senão = Heading }
      Accuracy    : Double;              { incerteza em graus; < 0 = não confiável }
      Rotation    : TNeoCaptureRotation; { postura física no instante }
      Facing      : TNeoCameraFacing;    { back / front / external }
      Timestamp   : TDateTime;
   end;

   TNeoCameraFacingValuePicker<T> = Record
   Private
      FApply : TProc<TNeoCameraFacing>;
      FBack  : T;
      Function Pick(Const aValue : TNeoCameraFacing) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoCameraFacing>; Const aBack : T) : TNeoCameraFacingValuePicker<T>; Static;
      Function Back     : T;
      Function Front    : T;
      Function External : T;
   End;

   INeoCameraHeading = interface
      ['{C8F2A91D-4E6B-4A3C-9D1F-7B5E0A2C8D44}']
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  Current   : TNeoCameraHeadingData;
      Function  Facing    : TNeoCameraFacingValuePicker<INeoCameraHeading>;
      function  OnChanged(const aProc: TProc<TNeoCameraHeadingData>): INeoCameraHeading;
   end;

   { Tipo da conexão de rede ativa (Hardware.Internet). }
   TNeoConnectionKind = (
      ckNone,      { offline / desconhecido }
      ckWifi,      { Wi-Fi }
      ckCellular,  { rede móvel }
      ckEthernet   { cabo / Ethernet }
   );

   { Monitor de conectividade — Hardware.Internet }
   INeoInternet = interface
      ['{C8D1E2F3-A4B5-4C6D-8E9F-0A1B2C3D4E5F}']
      procedure Start;
      procedure Stop;
      function  IsRunning       : Boolean;
      function  IsOnline        : Boolean;
      function  ConnectionKind  : TNeoConnectionKind;
      function  IsWifi          : Boolean;
      function  IsCellular      : Boolean;
      function  IsEthernet      : Boolean;
      function  IsCable         : Boolean;
      function  OnOnline (const aProc: TProc): INeoInternet;
      function  OnOffline(const aProc: TProc): INeoInternet;
   end;

   { Provedores embutidos de hora confiável (Hardware.TrustedTime). }
   TNeoTimeProviderId = (
      ttpGoogle,
      ttpCloudflare,
      ttpNist,
      ttpPool,
      ttpBrasil,
      ttpHttpWorldTime
   );

   TNeoTimeProviderPicker<T> = Record
   Private
      FApply : TProc<TNeoTimeProviderId>;
      FBack  : T;
      Function Pick(Const aValue : TNeoTimeProviderId) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoTimeProviderId>; Const aBack : T) : TNeoTimeProviderPicker<T>; Static;
      Function Google        : T;
      Function Cloudflare    : T;
      Function Nist          : T;
      Function Pool          : T;
      Function Brasil        : T;
      Function HttpWorldTime : T;
   End;

   { Tempo confiável via NTP/HTTP + relógio monotônico local — Hardware.TrustedTime.
     Now/UtcNow só devolvem hora verificada; se not IsSynced retornam 0 (nunca o relógio do SO).
     Use TryNow/TryUtcNow quando quiser o Boolean explícito. }
   INeoTrustedTime = interface
      ['{D9E2F3A4-B5C6-4D7E-8F9A-0B1C2D3E4F5A}']
      procedure Start;
      procedure Stop;
      function  IsRunning       : Boolean;
      function  IsSynced        : Boolean;
      function  Now             : TDateTime;  { local verificado; 0 se not IsSynced }
      function  UtcNow          : TDateTime;  { UTC verificado; 0 se not IsSynced }
      function  TryNow(out aLocal: TDateTime): Boolean;
      function  TryUtcNow(out aUtc: TDateTime): Boolean;
      function  LastSyncAt      : TDateTime;
      function  ActiveProvider  : TNeoTimeProviderId;
      Function  Prefer          : TNeoTimeProviderPicker<INeoTrustedTime>;
      function  AutoFailover(const aEnabled: Boolean): INeoTrustedTime;
      function  SyncNow: INeoTrustedTime;
      function  OnSynced(const aProc: TProc): INeoTrustedTime;
      function  OnFailed(const aProc: TProc): INeoTrustedTime;
      function  OnTick(const aProc: TProc<TDateTime>): INeoTrustedTime;
   end;

   { Bluetooth Classic / SPP — Hardware.Bluetooth }
   TNeoBluetoothState = (
      btsDisconnected,
      btsConnecting,
      btsConnected,
      btsError
   );

   TNeoBluetoothDevice = record
      Name    : String;
      Address : String; { MAC }
      Bonded  : Boolean;
   end;

   INeoBluetooth = interface
      ['{B7E4C2A1-9D58-4F0B-8E3A-1C6D5F9A2B70}']
      function  RequestPermissions: INeoBluetooth;
      function  IsAvailable: Boolean;
      function  IsEnabled: Boolean;
      function  GetBondedDevices: TArray<TNeoBluetoothDevice>;
      procedure Connect(const aAddress: String);
      procedure Disconnect;
      function  State: TNeoBluetoothState;
      function  ConnectedDevice: TNeoBluetoothDevice;
      function  LastError: String;
      function  OnStateChanged(const aProc: TProc<TNeoBluetoothState>): INeoBluetooth;
      function  OnData(const aProc: TProc<TBytes>): INeoBluetooth;
      function  OnLine(const aProc: TProc<String>): INeoBluetooth;
      function  OnBondedChanged(const aProc: TProc): INeoBluetooth;
      procedure Write(const aData: TBytes);
      procedure WriteText(const aText: String);
      procedure Start;
      procedure Stop;
      function  IsRunning: Boolean;
   end;

   { Bateria / carregamento — Hardware.Power }
   TNeoBatteryState = (bsUnknown, bsUnplugged, bsCharging, bsFull);

   TNeoPowerInfo = record
      Level      : Single;           { 0.0 .. 1.0 }
      State      : TNeoBatteryState;
      IsCharging : Boolean;
   end;

   INeoPower = interface
      ['{E0F1A2B3-C4D5-4E6F-8A9B-0C1D2E3F4A5B}']
      procedure Start;
      procedure Stop;
      function  IsRunning  : Boolean;
      function  Current    : TNeoPowerInfo;
      function  Level      : Single;
      function  IsCharging : Boolean;
      function  OnChanged(const aProc: TProc<TNeoPowerInfo>): INeoPower;
   end;

   { Tela ligada/desligada (ou app active/background no iOS) — Hardware.Display }
   INeoDisplay = interface
      ['{F1A2B3C4-D5E6-4F7A-8B9C-0D1E2F3A4B5C}']
      procedure Start;
      procedure Stop;
      function  IsRunning  : Boolean;
      function  IsScreenOn : Boolean;
      function  OnScreenOn (const aProc: TProc): INeoDisplay;
      function  OnScreenOff(const aProc: TProc): INeoDisplay;
   end;

   { Estado térmico do aparelho — Hardware.Thermal }
   TNeoThermalState = (
      tsNominal,
      tsFair,
      tsSerious,
      tsCritical
   );

   INeoThermal = interface
      ['{A2B3C4D5-E6F7-4A8B-9C0D-1E2F3A4B5C6D}']
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  Current   : TNeoThermalState;
      function  OnChanged(const aProc: TProc<TNeoThermalState>): INeoThermal;
   end;

   TNeoGyroscopeData = record
      X, Y, Z   : Double; // rad/s
      Timestamp : TDateTime;
   end;

   INeoGyroscope = interface
      ['{A1B2C3D4-E5F6-4A5B-8C9D-0E1F2A3B4C5D}']
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
      function  OnChanged(const aProc: TProc<TNeoGyroscopeData>): INeoGyroscope;
   end;

   INeoAudioRecorder = interface
      ['{6B82A540-3DC9-42E1-BAFF-934DE8A2FFC4}']
      function OutputFile(const aFileName: string): INeoAudioRecorder;
      procedure Start;
      procedure Stop;
      procedure Pause;
      procedure Resume;
      function IsRecording: Boolean;
      function IsPaused: Boolean;
      function OnProgress(const aProc: TProc<Integer>): INeoAudioRecorder;
      function OnError(const aProc: TProc<string>): INeoAudioRecorder;
   end;

   INeoSpeechRecognizer = interface
      ['{9F3C1A7E-5B2D-4E8A-A1C6-0D4F7B9E2A35}']
      function Language(const aLocale: string): INeoSpeechRecognizer;
      function Continuous(const aValue: Boolean = True): INeoSpeechRecognizer;
      function OnTranscription(const aProc: TProc<string, Boolean>): INeoSpeechRecognizer;
      function OnError(const aProc: TProc<string>): INeoSpeechRecognizer;
      function OnRMS(const aProc: TProc<Single>): INeoSpeechRecognizer;
      procedure Start;
      procedure Stop;
      procedure Cancel;
      procedure Pause;
      procedure Resume;
      function IsListening: Boolean;
   end;

   INeoTextToSpeech = interface
      ['{D1A8E4F2-6C3B-4F9D-8E2A-7B5C0D1F4A68}']
      function Language(const aLocale: string): INeoTextToSpeech;
      function Rate(const aValue: Single): INeoTextToSpeech;
      function Pitch(const aValue: Single): INeoTextToSpeech;
      function OnStart(const aProc: TProc): INeoTextToSpeech;
      function OnDone(const aProc: TProc): INeoTextToSpeech;
      function OnError(const aProc: TProc<string>): INeoTextToSpeech;
      procedure Speak(const aText: string);
      procedure Stop;
      function IsSpeaking: Boolean;
   end;

   TNeoMediaSource = Record
      URI : String;
      Class Function FromPath(const aPath : String) : TNeoMediaSource; Static;
      Class Function FromURL (const aURL  : String) : TNeoMediaSource; Static;
   End;

   INeoMediaPlayer = Interface
      ['{A8F4E2B1-3C5D-4E9A-8F7B-1D2E3F4A5B6C}']
      Function Source        (const aURI : String) : INeoMediaPlayer;
      Function AutoPlay      (const aValue : Boolean) : INeoMediaPlayer;
      Function Loop          (const aValue : Boolean) : INeoMediaPlayer;
      Function Volume        (const aValue : Single) : INeoMediaPlayer;
      Function PlaybackSpeed (const aValue : Single) : INeoMediaPlayer;
      Function GetPlaybackSpeed : Single;
      Function OnStateChanged(const aProc : TProc<TNeoPlaybackState>) : INeoMediaPlayer;
      Function OnProgress    (const aProc : TProc<Int64, Int64>) : INeoMediaPlayer;
      Function OnError       (const aProc : TProc<String>) : INeoMediaPlayer;
      Function OnEnded       (const aProc : TProc) : INeoMediaPlayer;
      Procedure Play;
      Procedure Pause;
      Procedure Stop;
      Procedure Seek(const aPositionMs : Int64);
      Function  GetDuration : Int64;
      Function  GetPosition : Int64;
      Function  GetState : TNeoPlaybackState;
   End;

   INeoKineticProvider = interface
      ['{C3B35BFE-E101-491C-9397-82F9A9ED4CF5}']
      function Initial(const aCoord: TNeoMapCoordinate): INeoKineticProvider;
      function Interval(const aMS: Integer): INeoKineticProvider;
      function OnPosition(const aProc: TProc<TNeoMapCoordinate>): INeoKineticProvider;
      procedure Start;
      procedure Stop;
      function  IsRunning : Boolean;
   end;

   { Model para Polilinhas }
   TNeoMapPolyline = class
      public
         Name           : String;
         Points         : TArray<TNeoMapCoordinate>;
         StrokeColor    : TAlphaColor;
         Thickness      : Single;
         AdaptiveStroke : Boolean;
         Clickable      : Boolean;
         constructor Create;
      end;

   { Model para Polígonos }
   TNeoMapPolygon = class
      public
         Name           : String;
         Points         : TArray<TNeoMapCoordinate>;
         Holes          : TArray<TArray<TNeoMapCoordinate>>;
         FillColor      : TAlphaColor;
         StrokeColor    : TAlphaColor;
         Thickness      : Single;
         ZIndex         : Single;
         Visible        : Boolean;
         Clickable      : Boolean;
         constructor Create;
      end;

   { Model para Círculos }
   TNeoMapCircle = class
      public
         Name           : String;
         Center         : TNeoMapCoordinate;
         Radius         : Double;
         FillColor      : TAlphaColor;
         StrokeColor    : TAlphaColor;
         Thickness      : Single;
         ZIndex         : Single;
         Visible        : Boolean;
         Clickable      : Boolean;
         constructor Create;
      end;

   { Model para Ground Overlays }
   TNeoMapGroundOverlay = class
      public
         Name           : String;
         Image          : TBitmap;
         Bounds         : TNeoMapBounds;
         Bearing        : Single;
         Opacity        : Single;
         ZIndex         : Single;
         Visible        : Boolean;
         Clickable      : Boolean;
         constructor Create;
         destructor Destroy; override;
      end;

   INeoTextInputFormatter = Interface
      ['{B2C3D4E5-F6A7-4B8C-9D0E-1F2A3B4C5D6E}']
      Function FormatEditUpdate(Const aOldValue, aNewValue : String) : String;
      End;

   INeoMessage = Interface
      ['{1A2B3C4D-5E6F-7A8B-9C0D-1E2F3A4B5C6D}']
      Function  GetCommand : String;
      Function  GetPayload : TValue;
      Property  Command    : String Read GetCommand;
      Property  Payload    : TValue Read GetPayload;
      End;


   INeoPhysicalInertiaListener = interface
      ['{6F8B2D5A-1A4C-4D2E-B3A9-4F5C0D1E2A3B}']
      Procedure OnPhysicalInertiaChanged(const aNewPosition : TPointF);
      Procedure OnPhysicalInertiaStopped;
      end;

   { Chamada pelo TNeoTouchManager a cada toque repassado ao nativo.
     Passa o action e posição para o componente poder calcular o delta de mapa
     sem depender de getCameraPosition() (que retorna valor do frame anterior). }
   INeoNativeScrollListener = interface
      ['{3A7F2C1D-8B4E-4F9A-B06D-2E5A1C3D7F8B}']
      Procedure OnNativeScrollEvent(const aAction, aPointerCount: Integer; const aX, aY: Single);
      end;

   { Notifica quando o usuário inicia ou termina uma interação direta com um
     componente nativo (ex: arrastando o mapa). Útil para sincronização de layers. }
   INeoNativeInteractionListener = interface
      ['{7B2E4A1C-9D3F-4B8B-A1C2-D3E4F5A6B7C8}']
      procedure OnNativeInteractionStart;
      procedure OnNativeInteractionEnd;
   end;

   { Camadas fixas de views nativas no mobile (ver NeoUI.NativeLayer). }
   TNeoNativeLayerTier = (nlBackgroundNative, nlNeoUIOverlay, nlFocusedEdit);

   { Controle de Z-Order entre views nativas do SO (Camera, Map, Edit).
     Permite reordenar views que usam addContentView/addSubview. }
   INeoNativeZOrderControl = Interface
      ['{A3B4C5D6-E7F8-4A9B-0C1D-2E3F4A5B6C7D}']
      Procedure BringNativeToFront;
      Procedure SendNativeToBack;
      End;

   INeoNativeVisibility = Interface
      ['{1A2B3C4D-5E6F-7A8B-9C0D-E1F2A3B4C5D6}']
      Procedure SetNativeVisible(const aVisible: Boolean);
      End;

   INeoPhysicalMotionListener = interface
      ['{A1B2C3D4-E5F6-7890-1234-567890ABCDEF}']
      Procedure OnSpringPhysicsChanged(const aValue: Single);
      Procedure OnSpringPhysicsStopped;
   end;

   INeoPhysicalMotion = interface
      ['{C5D6E7F8-9012-3456-7890-ABCDEF123456}']
      Procedure Setup(const aStiffness, aDamping: Single; const aMass: Single = 1.0);
      Procedure Reset(const aValue: Single);
      Procedure AnimateTo(const aTarget: Single);
      Procedure Stop;
      Function  GetPosition: Single;
      Function  GetVelocity: Single;
      Procedure SetVelocity(const aValue: Single);
      Function  GetGoal: Single;
      
      Property Position: Single Read GetPosition;
      Property Velocity: Single Read GetVelocity Write SetVelocity;
      Property Goal: Single Read GetGoal;
   end;

   INeoTouch = Interface
      ['{6AB39D37-B306-4A00-84E3-911E3F4056BE}']
      Function  TouchControl : TNeoTouchControl;
      Procedure MouseEvent   (aType : TNeoTouchType; aX, aY : Single);
      End;

   { Controle scrollável que declara quais eixos de arrasto aceita }
   INeoTouchAxis = Interface
      ['{9D4E2B1A-5F3C-48E0-B7A2-1C6D8E9F0A31}']
      Function CanHandleDrag(Const aDx, aDy : Single) : Boolean;
      End;

   INeoScrollHost = Interface
      ['{B4E8F2A1-7C3D-4E91-9F56-2A8D1C0E5B73}']
      Function  GetScrollPos      : Single;
      Function  GetContentHeight  : Single;
      Function  GetViewportHeight : Single;
      Procedure SetScrollPos      (Const aValue : Single);
      Procedure InvalidateHost;
      End;

   { Ancestral scrollável que aceita overflow de pan de um filho (ex.: Tree → List). }
   INeoScrollChain = Interface
      ['{A3C9E1F4-6B2D-4F80-9C15-8E7A0D4B3F62}']
      Function  CanAcceptChainedScroll : Boolean;
      Procedure ApplyChainedScrollDelta(Const aDeltaY : Single);
      { Transfere flick residual do filho após o pan ter encadeado no pai. }
      Procedure ApplyChainedFling(Const aVelocityY : Single);
      { Clique/toque no filho interrompe inércia do pai. }
      Procedure StopChainedScroll;
      End;

   { Scroll cujo indicador cobre o conteúdo: o toque na cápsula fica nele. }
   INeoScrollBarOverlay = Interface
      ['{C8E4A1D7-5B32-4F90-9A16-7D2E0C4B8F51}']
      Function OverlayClaims(Const AGlobal : TPointF) : Boolean;
      End;

   { Hosts (DataCardList / DataCardTree) que aplicam a DSL .ScrollBar…Done }
   INeoScrollBarConfigurable = Interface
      ['{D1A7C4E2-9F3B-4A68-8E05-6C2B1D9F7A40}']
      Procedure ApplyScrollBar(Const aKind : TNeoScrollBarKind;
         Const aInset, aAutoHide : Boolean; Const aPresentTime : Single);
      End;

   TNeoFrameClass = class of TObject;

   INeoFrame = Interface
      ['{C9F8A8D5-3E7F-4B9A-8C1D-2E3F4A5B6C7D}']
      Procedure Show;
      Procedure Hide;
      Procedure ShowFrame;
      Procedure HideFrame;
      Procedure ActivateFrame;
      Procedure DeactivateFrame;
      Function  GetParent : TObject;
      Procedure SetParent(Const aValue : TObject);
      Function  GetAlign  : TNeoAlign;
      Procedure SetAlign (Const aValue : TNeoAlign);
      Function  GetVisible : Boolean;
      Procedure SetVisible(Const aValue : Boolean);
      Procedure SetBounds(Const aX, aY, aW, aH : Single);
      Procedure FreeObject;
      Function  GetClassType : TClass;
      Function  GetName      : String;
      Function  GetFreeOnHide : Boolean;
      Procedure SetFreeOnHide(const aValue : Boolean);
      Procedure SendMessage(const aToFrame, aCommand : String; const aPayload : TValue);
      Property  Parent     : TObject      Read GetParent     Write SetParent;
      Property  Align      : TNeoAlign Read GetAlign      Write SetAlign;
      Property  Visible    : Boolean      Read GetVisible    Write SetVisible;
      Property  FreeOnHide : Boolean      Read GetFreeOnHide Write SetFreeOnHide;
      Property  PropName   : String       Read GetName;
      End;

   { Overlay modal (PopUp, Message, etc.). Identifica frames que nao fazem
     handoff de Activate/Deactivate no frame coberto — so overlays na stack. }
   INeoDialogFrame = Interface
      ['{7E4C2A91-6B3D-4F8E-9A1C-5D0E8F2B6C4A}']
      End;

   INeoNativeLifecycle = interface
      ['{E7A5D193-4B8C-4F9A-B03D-9E2F1A7C5D6E}']
      Procedure LowMemory;
      Procedure Pause;
      Procedure Resume;
   end;

   INeoFocusable = Interface
      ['{C69B3A2C-5A2C-4A2C-9A2C-B69B3A2C5A2C}']
      Procedure SetFocus;
      Procedure KillFocus;
      Function  CanFocus   : Boolean;
      Function  GetFocused : Boolean;
      Property  Focused    : Boolean Read GetFocused;
      End;

   INeoEditProxy = Interface
      ['{D7E8F9A0-B1C2-4D3E-A4F5-C6D7E8F9A0B1}']
      Procedure Detach;
      Function  GetText          : String;
      Function  GetContentHeight : Single;
      Procedure OpenKeyboard;
      Procedure CloseKeyboard;
      Procedure SetFocus;
      Procedure KillFocus;
      Procedure SetSelection       (aStart, aLength : Integer);
      Procedure GetSelection       (Out aStart, aLength : Integer);
      Procedure Attach             (Const aParentHandle : TWindowHandle; Const aBounds : TRectF);
      Procedure SetBounds          (Const aBounds : TRectF);
      Procedure SetText            (Const aText : String);
      Procedure SetHint            (Const aHint : String);
      Procedure SetHintColor       (Const aColor : TAlphaColor);
      Procedure SetBackgroundColor (Const aColor : TAlphaColor);
      Procedure SetInputType       (Const aType : Integer);
      Procedure SetPassword        (Const aVisible : Boolean);
      Procedure SetReadOnly        (Const aValue : Boolean);
      Procedure SetMaxLength       (Const aValue : Integer);
      Procedure SetMultiline       (Const aValue : Boolean);
      Procedure SetMinLines        (Const aValue : Integer);
      Procedure SetMaxLines        (Const aValue : Integer);
      Procedure SetAutoHeight      (Const aValue : Boolean);
      Procedure SetDecorationOffset(Const aValue : Single);
      Procedure SetOnChange        (Const aEvent : TProc<String>);
      Procedure SetVisible         (Const aValue : Boolean);
      Procedure SetVAlign          (Const aValue : TTextAlign);
      Procedure SetHorzAlign       (Const aValue : TTextAlign);
      Procedure SetFont            (const aFontName : String; const aFontSize : Single; const aScale : Single; const aFontWeight : TSkFontWeight);
      Procedure SyncScrollViewport;
      End;

   INeoEditSupport = Interface
      ['{F1E2D3C4-B5A6-4987-8C7D-6E5F4A3B2C1D}']
      Procedure SetStayOpen(Const aValue : Boolean);
      End;

   { Repasse de toque para o JEditText/UITextField na região do buraco do overlay. }
   INeoNativeEditTouch = Interface
      ['{E8F7A6B5-C4D3-4E2F-A1B0-9C8D7E6F5A4B}']
      Function  IsNativeEditorActive : Boolean;
      Function  GetNativeEditorTouchRect : TRectF;
      Function  GetNativeEditorView : IInterface;
      End;

   INeoKeyBoard = Interface
      ['{85C3A5A1-9F2B-48F1-A89E-7F89C0D32E7E}']
      Procedure KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
      Procedure KeyUp(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
      End;

   INeoFormContainer = Interface
      ['{511B3A3C-5F93-471B-8DB8-BBF5C5ACAC58}']
      End;

   INeoFrameChildren = Interface
      ['{E2F3A4B5-C6D7-4E8F-90A1-B2C3D4E5F6A7}']
      Function GetTitleBar : TObject;
      End;

   INeoForm = interface
      ['{4D7D4BC6-4E01-4CD5-88A2-AD27C9AE5D43}']
      Function GetRender : TObject;
      end;

   INeoControlParent = Interface
      ['{B2C3D4E5-F6A7-4B8C-9D0E-1F2A3B4C5D6E}']
      Procedure AddChild     (Const aChild  : TObject);
      Procedure RemoveChild  (Const aChild  : TObject);
      Procedure InvalidateControl;
      Procedure Invalidate   (Const aSender : TObject);
      End;

   INeoPaintedControl = Interface
      ['{62E64DDA-C21C-4DE0-AE43-A9678EA232F1}']
      End;



   TNeoStrokeDashPicker<T> = Record
   Private
      FApply : TProc<TStrokeDash>;
      FBack  : T;
      Function Pick(Const aValue : TStrokeDash) : T;
   Public
      Class Function Create(Const aApply : TProc<TStrokeDash>; Const aBack : T) : TNeoStrokeDashPicker<T>; Static;
      Function Solid      : T;
      Function Dash       : T;
      Function Dot        : T;
      Function DashDot    : T;
      Function DashDotDot : T;
      Function Custom     : T;
   End;

   TNeoTextAnchorPicker<T> = Record
   Private
      FApply : TProc<TNeoTextAnchor>;
      FBack  : T;
      Function Pick(Const aValue : TNeoTextAnchor) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoTextAnchor>; Const aBack : T) : TNeoTextAnchorPicker<T>; Static;
      Function Start     : T;
      Function Middle    : T;
      Function EndAnchor : T;
   End;

   TNeoDominantBaselinePicker<T> = Record
   Private
      FApply : TProc<TNeoDominantBaseline>;
      FBack  : T;
      Function Pick(Const aValue : TNeoDominantBaseline) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoDominantBaseline>; Const aBack : T) : TNeoDominantBaselinePicker<T>; Static;
      Function Auto         : T;
      Function Central      : T;
      Function Middle       : T;
      Function Hanging      : T;
      Function Alphabetic   : T;
      Function Ideographic  : T;
      Function Mathematical : T;
   End;

   TNeoSVGFontWeightPicker<T> = Record
   Private
      FApply : TProc<TNeoFontWeight>;
      FBack  : T;
      Function Pick(Const aValue : TNeoFontWeight) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoFontWeight>; Const aBack : T) : TNeoSVGFontWeightPicker<T>; Static;
      Function Normal  : T;
      Function Bold    : T;
      Function Bolder  : T;
      Function Lighter : T;
   End;

   TNeoTextRenderingPicker<T> = Record
   Private
      FApply : TProc<TNeoTextRendering>;
      FBack  : T;
      Function Pick(Const aValue : TNeoTextRendering) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoTextRendering>; Const aBack : T) : TNeoTextRenderingPicker<T>; Static;
      Function Auto               : T;
      Function OptimizeSpeed      : T;
      Function OptimizeLegibility : T;
      Function GeometricPrecision : T;
   End;

   TNeoShapeRenderingPicker<T> = Record
   Private
      FApply : TProc<TNeoShapeRendering>;
      FBack  : T;
      Function Pick(Const aValue : TNeoShapeRendering) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoShapeRendering>; Const aBack : T) : TNeoShapeRenderingPicker<T>; Static;
      Function Auto               : T;
      Function OptimizeSpeed      : T;
      Function CrispEdges         : T;
      Function GeometricPrecision : T;
   End;

   INeoSVG = Interface
      ['{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}']

      // File I/O
      Function  LoadFromFile  (Const aFileName : String) : INeoSVG;
      Function  LoadFromStream(Const aStream : TStream)  : INeoSVG;
      Function  LoadFromString(Const aXML : String)      : INeoSVG;
      Function  SaveToFile    (Const aFileName : String) : INeoSVG;
      Function  SaveToStream  (Const aStream : TStream)  : INeoSVG;
      Function  SaveToString : String;
      Procedure Clear;
      // Context Management
      Function  ForElement(Const aID : String) : INeoSVG;

      Function  EndElement : INeoSVG;
      Function  Root : INeoSVG;
      // Modify Methods (UPSERT)
      Function  ModifyFill(Const aColor : TAlphaColor) : INeoSVG; Overload;
      Function  ModifyFill(Const aColorHex : String) : INeoSVG; Overload;
      Function  ModifyStroke(Const aColor : TAlphaColor) : INeoSVG; Overload;
      Function  ModifyStroke(Const aColorHex : String) : INeoSVG; Overload;
      Function  ModifyThickness(aWidth : Single) : INeoSVG;
      Function  ModifyStrokeWidth(aWidth : Single) : INeoSVG;
      Function  ModifyOpacity(aOpacity : Single) : INeoSVG;
      Function  ModifyVisibility(aVisible : Boolean) : INeoSVG;
      Function  ModifyAttribute(Const aName, aValue : String) : INeoSVG;
      Function  SetAttr(Const aName, aValue : String) : INeoSVG;
      // Shape Creation
      Function  AddRect(aX, aY, aWidth, aHeight : Single; Const aID : String = '') : INeoSVG;
      Function  AddCircle(aCx, aCy, aRadius : Single; Const aID : String = '') : INeoSVG;
      Function  AddEllipse(aCx, aCy, aRx, aRy : Single; Const aID : String = '') : INeoSVG;
      Function  AddLine(aX1, aY1, aX2, aY2 : Single; Const aID : String = '') : INeoSVG;
      Function  AddPath(Const aPathData : String; Const aID : String = '') : INeoSVG;
      Function  AddText(aX, aY : Single; Const aText : String; Const aID : String = '') : INeoSVG;
      Function  AddGroup(Const aID : String = '') : INeoSVG;
      Function  EndGroup : INeoSVG;
      // Fill & Stroke
      Function  SetFill(Const aColor : TAlphaColor) : INeoSVG; Overload;
      Function  SetFill(Const aColorHex : String) : INeoSVG; Overload;
      Function  SetFillNone : INeoSVG;
      Function  SetFillGradient(Const aGradientID : String) : INeoSVG;
      Function  SetStroke(Const aColor : TAlphaColor) : INeoSVG; Overload;
      Function  SetStroke(Const aColorHex : String) : INeoSVG; Overload;
      Function  SetStroke(Const aColor : TAlphaColor; aWidth : Single) : INeoSVG; Overload;
      Function  SetStrokeNone : INeoSVG;
      Function  SetThickness(aWidth : Single) : INeoSVG;
      Function  SetStrokeWidth(aWidth : Single) : INeoSVG;
      Function  SetStrokeDashArray(Const aDashes : TArray<Single>) : INeoSVG;
      Function  SetStrokeLineCap(Const aValue : String) : INeoSVG;
      Function  StrokeDash : TNeoStrokeDashPicker<INeoSVG>;
      Function  SetStrokeLineJoin(Const aValue : String) : INeoSVG;
      // Type-Safe Attributes
      Function  TextAnchor : TNeoTextAnchorPicker<INeoSVG>;
      Function  DominantBaseline : TNeoDominantBaselinePicker<INeoSVG>;
      Function  SetFontFamily(Const aFont : String) : INeoSVG;
      Function  FontWeight : TNeoSVGFontWeightPicker<INeoSVG>;
      Function  SetFontWeight(Const aWeight : String) : INeoSVG;
      Function  SetFontSize(Const aSize : Single) : INeoSVG; Overload;
      Function  SetFillOpacity(Const aOpacity : Single) : INeoSVG;
      Function  SetTransform(Const aTransform : String) : INeoSVG;
      Function  TextRendering : TNeoTextRenderingPicker<INeoSVG>;
      Function  ShapeRendering : TNeoShapeRenderingPicker<INeoSVG>;
      // Gradients
      Function  BeginLinearGradient(Const aID : String; aX1, aY1, aX2, aY2 : Single) : INeoSVG; Overload;
      Function  BeginLinearGradient(Const aID : String; aAngleDegrees : Single) : INeoSVG; Overload;
      Function  BeginRadialGradient(Const aID : String; aCx, aCy, aRadius : Single) : INeoSVG; Overload;
      Function  BeginRadialGradient(Const aID : String; aCx, aCy, aRadius, aFx, aFy : Single) : INeoSVG; Overload;
      Function  AddGradientStop(aOffset : Single; Const aColor : TAlphaColor; aOpacity : Single = 1.0) : INeoSVG; Overload;
      Function  AddGradientStop(aOffset : Single; Const aColorHex : String; aOpacity : Single = 1.0) : INeoSVG; Overload;
      Function  EndGradient : INeoSVG;
      // Filters
      Function  BeginFilter(Const aID : String) : INeoSVG;
      Function  AddFeGaussianBlur(aStdDeviation : Single; Const aIn : String = ''; Const aResult : String = '') : INeoSVG;
      Function  AddFeDropShadow(aDx, aDy, aBlur : Single; Const aColor : TAlphaColor) : INeoSVG;
      Function  AddFeOffset(aDx, aDy : Single; Const aIn : String = ''; Const aResult : String = '') : INeoSVG;
      Function  AddFeBlend(Const aMode : String; Const aIn1, aIn2 : String; Const aResult : String = '') : INeoSVG;
      Function  AddFeColorMatrix(Const aType : String; Const aValues : String = ''; Const aIn : String = '') : INeoSVG;
      Function  EndFilter : INeoSVG;
      // Animations
      Function  BeginAnimate(Const aAttributeName : String) : INeoSVG;
      Function  SetAnimateValues(Const aValues : String) : INeoSVG;
      Function  SetAnimateFromTo(Const aFrom, aTo : String) : INeoSVG;
      Function  SetAnimateDuration(Const aDuration : String) : INeoSVG;
      Function  SetAnimateRepeatCount(Const aCount : String) : INeoSVG;
      Function  EndAnimate : INeoSVG;
      Function  BeginAnimateTransform(Const aType : String) : INeoSVG;
      Function  EndAnimateTransform : INeoSVG;
      Function  SetAnimateBegin(Const aBegin : String) : INeoSVG;
      Function  SetAnimateCalcMode(Const aMode : String) : INeoSVG;
      Function  SetAnimateKeyTimes(Const aTimes : String) : INeoSVG;
      Function  SetAnimateKeySplines(Const aSplines : String) : INeoSVG;
      Function  SetAnimateFill(Const aFill : String) : INeoSVG;
      // Helpers
      Function  SetViewBox(X, Y, W, H : Single) : INeoSVG;
      Function  SetWidth(Const AValue : Single) : INeoSVG; Overload;
      Function  SetWidth(Const AValue : String) : INeoSVG; Overload;
      Function  SetHeight(Const AValue : Single) : INeoSVG; Overload;
      Function  SetHeight(Const AValue : String) : INeoSVG; Overload;
      Function  SetSize(Const W, H : Single) : INeoSVG;
      Function  SetPreserveAspectRatio(Const AValue : String) : INeoSVG;

      // Internal methods needed by TNeoSVGElement
      Procedure RegisterID(Const AID : String; AElement : TObject);
      Procedure UnregisterID(Const AID : String);
      Function  FindByID(Const AID : String) : TObject;
      Function  GetRoot : TObject;

      // Event properties
      Function  GetOnChanged : TNotifyEvent;
      Procedure SetOnChanged(Const Value : TNotifyEvent);


      Property OnChanged : TNotifyEvent Read GetOnChanged Write SetOnChanged;

   End;

   { Sistema de áudio procedural — NeoUI.Sound }
   TNeoSoundEngine = (
      seFM,
      sePSG
   );

   TNeoSoundChannelOut = (
      scoBoth,
      scoLeft,
      scoRight,
      scoCustom
   );

   TNeoSoundInstrument = (
      siCustom,
      siViolin,
      siGuitar,
      siPiano,
      siFlute,
      siClarinet,
      siOboe,
      siTrumpet,
      siOrgan,
      siHorn,
      siSynth,
      siHarpsichord,
      siVibraphone,
      siSynthBass,
      siAcousticBass,
      siElectricGuitar
   );

   TNeoSoundUIPreset = (
      supTap,
      supSuccess,
      supError,
      supWarning,
      supNotification,
      supCashIn
   );

   TNeoSoundEventKind = (
      sekNote,
      sekRest,
      sekVoice,
      sekVolume,
      sekFineVolume,
      sekEnvelopeShape,
      sekEnvelopePeriod,
      sekRegisterWrite,
      sekRhythm
   );

   TNeoSoundRhythmPiece = (
      srpBassDrum,
      srpSnare,
      srpHiHat,
      srpCymbal,
      srpTom
   );

   TNeoSoundRhythmPieces = Set Of TNeoSoundRhythmPiece;

   INeoSoundOutput = Interface
      ['{8E4B2F91-6C3A-4D7E-9A15-3B7C0D4E8F21}']
      Function  Open(Const aSampleRate, aChannels, aBufferFrames : Integer) : Boolean;
      Procedure WritePCM(Const aData : PSmallInt; Const aFrameCount : Integer);
      Procedure Flush;
      Procedure Close;
      Function  IsOpen : Boolean;
   End;

   { Sistema de vibração e feedback tátil — Hardware.Haptics / NeoUI.Haptics }
   TNeoHapticPreset = (
      hpTick,
      hpClick,
      hpLight,
      hpMedium,
      hpHeavy,
      hpSuccess,
      hpWarning,
      hpError
   );

   TNeoHapticStep = Record
      DurationMs : Integer;
      Intensity  : Single; // 0.0 .. 1.0
      Sharpness  : Single; // 0.0 (grave/suave) .. 1.0 (agudo/seco)
      IsPause    : Boolean;
   End;

   INeoHapticsProvider = Interface
      ['{5C8A1D3E-4F2B-49A0-8E71-2D6F9B0C3E4A}']
      Function  IsSupported : Boolean;
      Procedure PlayPreset(Const aPreset : TNeoHapticPreset);
      Procedure PlayPattern(Const aSteps : TArray<TNeoHapticStep>; Const aLoop : Boolean; Const aRepeatCount : Integer);
      Procedure Stop;
   End;

   { Armazenamento seguro de credenciais — Hardware.SecureStorage / NeoUI.SecureStorage }
   INeoSecureStorageProvider = Interface
      ['{9A3E7B1C-2D4F-48A6-B5E0-1C8D3F7A9E2B}']
      Function  WriteBytes(Const aNamespace, aKey : String; Const aData : TBytes) : Boolean;
      Function  ReadBytes(Const aNamespace, aKey : String; Out aData : TBytes) : Boolean;
      Function  Contains(Const aNamespace, aKey : String) : Boolean;
      Function  Remove(Const aNamespace, aKey : String) : Boolean;
      Function  Clear(Const aNamespace : String) : Boolean;
   End;

   { DataTable Material 3 — NeoUI.DataTable }
   {$SCOPEDENUMS ON}
   TNeoTableDensity       = (Compact, Standard, Comfortable);
   TNeoTableCellKind      = (Text, Number, Currency, Percent, Date, DateTime,
                             Badge, Checkbox, Switch, Progress, Avatar, Icon,
                             Actions, Rating, Link, Sparkline);
   TNeoTableAlign         = (Leading, Center, Trailing);
   TNeoTablePinSide       = (None, Left, Right);
   TNeoTableSelectionMode = (None, Single, Multi);
   TNeoTableSummaryKind   = (None, Sum, Count, Avg, Min, Max, Custom);
   TNeoTableSortDir       = (None, Asc, Desc);

   { Charts 2.0 Material 3 — NeoUI.Charts }
   TNeoChartLegendPos     = (None, Top, Bottom, Left, Right);
   TNeoChartValueFormat   = (Auto, Number, Currency, Percent, Compact);
   TNeoChartSeriesKind    = (Bar, Line, Area, Scatter);
   TNeoChartBarMode       = (Clustered, Stacked, Stacked100);
   TNeoChartOrientation   = (Vertical, Horizontal);
   TNeoChartLineMode      = (Straight, Smooth, Step, Dashed);
   TNeoChartMarkerKind    = (None, Circle, Square, Diamond, Triangle, Ring);
   TNeoChartTooltipMode   = (None, Point, Crosshair);
   TNeoChartRadialMode    = (Pie, Donut);
   TNeoChartLabelMode     = (None, InsidePercent, InsideValue, OutsidePercent, OutsideValue);
   TNeoChartGaugeSweep    = (Half180, ThreeQuarter270);
   TNeoChartSparklineKind = (Line, Area, Bar);
   TNeoChartFunnelMode    = (Funnel, Chevron);
   TNeoChartRadarGrid     = (Polygon, Circle);

   { StepIndicator 2.0 — NeoUI.StepIndicator }
   TNeoStepState          = (Pending, Active, Completed, Warning, Error, Disabled);
   TNeoStepOrientation    = (Horizontal, Vertical);
   TNeoStepVariant        = (Circles, Dots, Segmented, Pills);
   TNeoStepConnector      = (Solid, Dashed);
   TNeoStepLabelPos       = (Bottom, Right, None);
   TNeoStepNavMode        = (Free, CompletedOnly, Disabled);
   {$SCOPEDENUMS OFF}

   { Navegação Voltar (Back) — TitleBar / MainForm / NaviBarFrame / StepIndicator }
   TNeoBackStepBehavior   = (bsPopFrame, bsStepPrevious, bsBackToFirst);
   TNeoBackExitMode       = (beNone, beImmediate, beDoubleTap, beConfirm);

   INeoBackHandler = Interface
      ['{E7A4B1C2-9F3D-4A8E-B210-5C9D8E7F6A01}']
      Function HandleBack : Boolean;
      Function CanGoBack  : Boolean;
   End;

   { Camera Vision (QRCode, Barcode & OCR) — NeoUI.Camera.Vision }
   TNeoVisionMode = (vmOff, vmQRCode, vmBarcode, vmBarcodeAndQR, vmOCR, vmAll);

   TNeoBarcodeFormat = (
      bfUnknown, bfQRCode, bfEAN13, bfEAN8, bfUPCA, bfUPCE,
      bfCode128, bfCode39, bfCode93, bfCodabar, bfITF,
      bfPDF417, bfDataMatrix, bfAztec
   );

   TNeoBarcodeKind = (
      bkText, bkURL, bkPix, bkBoleto, bkNFe,
      bkWiFi, bkEmail, bkPhone, bkSMS, bkContact, bkGeo
   );

   TNeoVisionOverlayStyle = (voNone, voReticle, voReticleLaser, voBoxesOnly);

   { Internacionalização (i18n) — NeoUI.I18n }
   TNeoLang = Record
      Code : String;
      Class Operator Equal   (Const aA, aB : TNeoLang) : Boolean;
      Class Operator NotEqual(Const aA, aB : TNeoLang) : Boolean;
      Function LanguageCode : String;
      Function RegionCode   : String;
      Function IsGeneric    : Boolean;
      Function IsEmpty      : Boolean;
   End;

   TNeoLangText = Record
      Lang : TNeoLang;
      Text : String;
   End;

   TNeoLangTextArray = TArray<TNeoLangText>;

   { WebView Multiplataforma — NeoUI.WebView }
   TNeoWebNavAction = (
      wnaAllow,
      wnaCancel,
      wnaOpenExternal
   );

   TNeoWebCacheMode = (
      wcmDefault,
      wcmNoCache,
      wcmCacheElseNetwork,
      wcmCacheOnly
   );

   TNeoWebColorScheme = (
      wcsAuto,
      wcsLight,
      wcsDark
   );

   TNeoWebConsoleLevel = (
      wclLog,
      wclInfo,
      wclWarn,
      wclError,
      wclDebug
   );

   TNeoWebPermissionKind = (
      wpkUnknown,
      wpkCamera,
      wpkMicrophone,
      wpkGeolocation,
      wpkNotifications,
      wpkClipboard
   );

   TNeoWebErrorKind = (
      wekUnknown,
      wekNetwork,
      wekTimeout,
      wekSsl,
      wekHttp,
      wekCancelled,
      wekHostNotFound
   );

   TNeoWebDialogKind = (
      wdkAlert,
      wdkConfirm,
      wdkPrompt
   );

   TNeoWebHeader = Record
      Name  : String;
      Value : String;
   End;
   TNeoWebHeaders = TArray<TNeoWebHeader>;

   TNeoWebCookie = Record
      Name        : String;
      Value       : String;
      Domain      : String;
      Path        : String;
      Secure      : Boolean;
      HttpOnly    : Boolean;
      ExpiresUnix : Int64;
   End;
   TNeoWebCookies = TArray<TNeoWebCookie>;

   TNeoWebNavRequest = Record
      Url           : String;
      IsMainFrame   : Boolean;
      IsRedirect    : Boolean;
      IsUserGesture : Boolean;
   End;

   TNeoWebErrorInfo = Record
      Kind        : TNeoWebErrorKind;
      Code        : Integer;
      HttpStatus  : Integer;
      Url         : String;
      Description : String;
   End;

   TNeoWebDownloadInfo = Record
      Url           : String;
      FileName      : String;
      MimeType      : String;
      ContentLength : Int64;
   End;

   TNeoWebSettings = Record
      JavaScriptEnabled     : Boolean;
      DomStorageEnabled     : Boolean;
      MediaAutoplay         : Boolean;
      ZoomControls          : Boolean;
      ZoomFactor            : Single;
      UserAgent             : String;
      TransparentBackground : Boolean;
      PrivateMode           : Boolean;
      DevToolsEnabled       : Boolean;
      ScrollEnabled         : Boolean;
      BounceEnabled         : Boolean;
      CacheMode             : TNeoWebCacheMode;
      ColorScheme           : TNeoWebColorScheme;
      NativeDialogs         : Boolean;
   End;

   { ===== NeoUI.Report (Gerador de Relatórios Vetoriais em PDF via Skia) ===== }
   TNeoReportPageSize     = (rpsA4, rpsA5, rpsA3, rpsLetter, rpsLegal, rpsThermal80mm, rpsThermal58mm, rpsCustom);
   TNeoReportOrientation  = (rpoPortrait, rpoLandscape);
   TNeoReportUnit         = (rpuPt, rpuMm, rpuCm, rpuInch);
   TNeoReportBandKind     = (rbkBackground, rbkPageHeader, rbkReportHeader, rbkGroupHeader, rbkDetail,
                             rbkGroupFooter, rbkReportSummary, rbkPageFooter);
   TNeoReportTextAlign    = (rtaLeft, rtaCenter, rtaRight, rtaJustify);
   TNeoReportVAlign       = (rvaTop, rvaCenter, rvaBottom);
   TNeoReportFontWeight   = (rfwThin, rfwExtraLight, rfwLight, rfwRegular, rfwMedium, rfwSemiBold, rfwBold,
                             rfwExtraBold, rfwBlack);
   TNeoReportStrokeStyle  = (rssSolid, rssDashed, rssDotted, rssDashDot, rssDouble);
   TNeoReportStrokeCap    = (rscButt, rscRound, rscSquare);
   TNeoReportGradientKind = (rgkNone, rgkLinear, rgkRadial, rgkSweep);
   TNeoReportImageFit     = (rifContain, rifCover, rifStretch, rifCenter);
   TNeoReportBarcodeKind  = (rbcCode128, rbcEAN13, rbcEAN8, rbcITF25, rbcCode39);
   TNeoReportFormatKind   = (rfmNone, rfmCurrency, rfmNumber, rfmPercent, rfmDate, rfmDateTime, rfmCpfCnpj,
                             rfmPhone, rfmCustom);
   TNeoReportAggKind      = (rakSum, rakAvg, rakMin, rakMax, rakCount);
   TNeoReportTableBorder  = (rtbNone, rtbHorizontal, rtbGrid, rtbOutline);
   TNeoReportPageParity   = (rppAll, rppOddOnly, rppEvenOnly);

   TNeoReportMargins = Record
      Left   : Single;
      Top    : Single;
      Right  : Single;
      Bottom : Single;
   End;

   TNeoReportMetadata = Record
      Title     : String;
      Author    : String;
      Subject   : String;
      Keywords  : String;
      Creator   : String;
      Producer  : String;
      PdfA      : Boolean;
      RasterDPI : Single;
   End;

   TNeoReportFontSpec = Record
      Family          : String;
      Size            : Single;
      Weight          : TNeoReportFontWeight;
      Italic          : Boolean;
      Underline       : Boolean;
      StrikeThrough   : Boolean;
      Color           : TAlphaColor;
      BackgroundColor : TAlphaColor;
      LetterSpacing   : Single;
      LineHeight      : Single;
   End;

   { ===== NeoUI.PdfViewer (Visualizador de PDF Multiplataforma) ===== }
   TNeoPdfViewMode    = (pvmContinuousVertical, pvmContinuousHorizontal, pvmSinglePage, pvmTwoPages);
   TNeoPdfFitMode     = (pfmFitWidth, pfmFitPage, pfmActualSize);
   TNeoPdfReadingMode = (prmNormal, prmNight, prmSepia);
   TNeoPdfLoadState   = (plsIdle, plsLoading, plsReady, plsPasswordRequired, plsError);

   TNeoPdfPageInfo = Record
      WidthPt  : Single;
      HeightPt : Single;
      Rotation : Integer;
   End;

   { ===== Pickers Genéricos Reutilizáveis da Mini-DSL Fluente ===== }
   TNeoRolePicker<T> = Record
   Private
      FApply : TProc<TNeoRole>;
      FBack  : T;
      Function Pick(Const aValue : TNeoRole) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoRole>; Const aBack : T) : TNeoRolePicker<T>; Static;
      Function Main      : T;
      Function Primary   : T;
      Function Secondary : T;
      Function Accent    : T;
   End;

   TNeoTextAlignValuePicker<T> = Record
   Private
      FApply : TProc<TTextAlign>;
      FBack  : T;
      Function Pick(Const aValue : TTextAlign) : T;
   Public
      Class Function Create(Const aApply : TProc<TTextAlign>; Const aBack : T) : TNeoTextAlignValuePicker<T>; Static;
      Function Leading  : T;
      Function Left     : T;
      Function Top      : T;
      Function Center   : T;
      Function Trailing : T;
      Function Right    : T;
      Function Bottom   : T;
   End;

   TNeoTextTrimmingValuePicker<T> = Record
   Private
      FApply : TProc<TTextTrimming>;
      FBack  : T;
      Function Pick(Const aValue : TTextTrimming) : T;
   Public
      Class Function Create(Const aApply : TProc<TTextTrimming>; Const aBack : T) : TNeoTextTrimmingValuePicker<T>; Static;
      Function None      : T;
      Function Character : T;
      Function Word      : T;
   End;

   TNeoFontWeightValuePicker<T> = Record
   Private
      FApply : TProc<TSkFontWeight>;
      FBack  : T;
      Function Pick(Const aValue : TSkFontWeight) : T;
   Public
      Class Function Create(Const aApply : TProc<TSkFontWeight>; Const aBack : T) : TNeoFontWeightValuePicker<T>; Static;
      Function Thin       : T;
      Function ExtraLight : T;
      Function Light      : T;
      Function Normal     : T;
      Function Regular    : T;
      Function Medium     : T;
      Function SemiBold   : T;
      Function Bold       : T;
      Function ExtraBold  : T;
      Function Black      : T;
   End;

   TNeoImageScaleModePicker<T> = Record
   Private
      FApply : TProc<TNeoImageScaleMode>;
      FBack  : T;
      Function Pick(Const aValue : TNeoImageScaleMode) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoImageScaleMode>; Const aBack : T) : TNeoImageScaleModePicker<T>; Static;
      Function Stretch      : T;
      Function Fit          : T;
      Function Fill         : T;
      Function FillLeading  : T;
      Function FillTrailing : T;
   End;

   TNeoBadgeAlignPicker<T> = Record
   Private
      FApply : TProc<TNeoBadgeAlignment>;
      FBack  : T;
      Function Pick(Const aValue : TNeoBadgeAlignment) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoBadgeAlignment>; Const aBack : T) : TNeoBadgeAlignPicker<T>; Static;
      Function LeadingEdge  : T;
      Function Leading      : T;
      Function Left         : T;
      Function Top          : T;
      Function Center       : T;
      Function TrailingEdge : T;
      Function Trailing     : T;
      Function Right        : T;
      Function Bottom       : T;
   End;

   TNeoBadgeCornerPicker<T> = Record
   Private
      FApply : TProc<TNeoBadgeAlignment, TNeoBadgeAlignment>;
      FBack  : T;
      Function Pick(Const aHorz, aVert : TNeoBadgeAlignment) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoBadgeAlignment, TNeoBadgeAlignment>; Const aBack : T) : TNeoBadgeCornerPicker<T>; Static;
      Function TopLeft      : T;
      Function TopCenter    : T;
      Function TopRight     : T;
      Function CenterLeft   : T;
      Function Center       : T;
      Function CenterRight  : T;
      Function BottomLeft   : T;
      Function BottomCenter : T;
      Function BottomRight  : T;
   End;

   TNeoCaptureRotationPicker<T> = Record
   Private
      FApply : TProc<TNeoCaptureRotation>;
      FBack  : T;
      Function Pick(Const aValue : TNeoCaptureRotation) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoCaptureRotation>; Const aBack : T) : TNeoCaptureRotationPicker<T>; Static;
      Function Auto   : T;
      Function Deg0   : T;
      Function Deg90  : T;
      Function Deg180 : T;
      Function Deg270 : T;
   End;

   TNeoFlipPicker<T> = Record
   Private
      FApply : TProc<TNeoFlip>;
      FBack  : T;
      Function Pick(Const aValue : TNeoFlip) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoFlip>; Const aBack : T) : TNeoFlipPicker<T>; Static;
      Function None       : T;
      Function Vertical   : T;
      Function Horizontal : T;
      Function Both       : T;
   End;

   TNeoBtnTextAlignPicker<T> = Record
   Private
      FApply : TProc<TNeoButtonAlignText>;
      FBack  : T;
      Function Pick(Const aValue : TNeoButtonAlignText) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoButtonAlignText>; Const aBack : T) : TNeoBtnTextAlignPicker<T>; Static;
      Function Top    : T;
      Function Bottom : T;
      Function Left   : T;
      Function Right  : T;
   End;

   TNeoStackAlignPicker<T> = Record
   Private
      FApply : TProc<TNeoStackAlignment>;
      FBack  : T;
      Function Pick(Const aValue : TNeoStackAlignment) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoStackAlignment>; Const aBack : T) : TNeoStackAlignPicker<T>; Static;
      Function Start        : T;
      Function Center       : T;
      Function Trailing     : T;
      Function SpaceBetween : T;
   End;

   TNeoDataCardTypePicker<T> = Record
   Private
      FApply : TProc<TNeoDataCardType>;
      FBack  : T;
      Function Pick(Const aValue : TNeoDataCardType) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoDataCardType>; Const aBack : T) : TNeoDataCardTypePicker<T>; Static;
      Function Data   : T;
      Function Header : T;
   End;

   TNeoWaitTypePicker<T> = Record
   Private
      FApply : TProc<TNeoWaitType>;
      FBack  : T;
      Function Pick(Const aValue : TNeoWaitType) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoWaitType>; Const aBack : T) : TNeoWaitTypePicker<T>; Static;
      Function CircleSpin      : T;
      Function ThreeDotsBounce : T;
      Function WindowsRing     : T;
      Function Pulse           : T;
      Function Wave            : T;
      Function DualRing        : T;
      Function Clock           : T;
      Function Gear            : T;
      Function FadingGrid      : T;
      Function InfinityLoop    : T;
      Function Custom          : T;
   End;

Const
   { Idiomas genéricos (sem região) }
   pt_   : TNeoLang = (Code: 'pt');
   en_   : TNeoLang = (Code: 'en');
   es_   : TNeoLang = (Code: 'es');
   fr_   : TNeoLang = (Code: 'fr');
   it_   : TNeoLang = (Code: 'it');
   de_   : TNeoLang = (Code: 'de');
   ja_   : TNeoLang = (Code: 'ja');
   zh_   : TNeoLang = (Code: 'zh');

   { Idioma + Região }
   pt_br : TNeoLang = (Code: 'pt-BR');
   pt_pt : TNeoLang = (Code: 'pt-PT');
   en_us : TNeoLang = (Code: 'en-US');
   en_gb : TNeoLang = (Code: 'en-GB');
   en_ca : TNeoLang = (Code: 'en-CA');
   en_au : TNeoLang = (Code: 'en-AU');
   es_es : TNeoLang = (Code: 'es-ES');
   es_mx : TNeoLang = (Code: 'es-MX');
   es_ar : TNeoLang = (Code: 'es-AR');
   es_co : TNeoLang = (Code: 'es-CO');
   fr_fr : TNeoLang = (Code: 'fr-FR');
   fr_ca : TNeoLang = (Code: 'fr-CA');
   it_it : TNeoLang = (Code: 'it-IT');
   de_de : TNeoLang = (Code: 'de-DE');

Function L(Const aLang : TNeoLang; Const aText : String) : TNeoLangText; Inline;
Function NeoLangCustom(Const aCode : String) : TNeoLang;

Function ImageName(const aName: String): String;
Function IConName (const aName: String): String;
Function NeoFontWeightToSkia(aWeight : TNeoTextFontWeight) : TSkFontWeight;

Implementation

Function ImageName(const aName: String): String;
Begin
Result := aName;
End;

Function IConName(const aName: String): String;
Begin
Result := aName;
End;

Function NeoFontWeightToSkia(aWeight : TNeoTextFontWeight) : TSkFontWeight;
Begin
Case aWeight Of
   TNeoTextFontWeight.Invisible  : Result := TSkFontWeight.Invisible;
   TNeoTextFontWeight.Thin       : Result := TSkFontWeight.Thin;
   TNeoTextFontWeight.ExtraLight : Result := TSkFontWeight.ExtraLight;
   TNeoTextFontWeight.Light      : Result := TSkFontWeight.Light;
   TNeoTextFontWeight.Normal     : Result := TSkFontWeight.Normal;
   TNeoTextFontWeight.Medium     : Result := TSkFontWeight.Medium;
   TNeoTextFontWeight.SemiBold   : Result := TSkFontWeight.SemiBold;
   TNeoTextFontWeight.Bold       : Result := TSkFontWeight.Bold;
   TNeoTextFontWeight.ExtraBold  : Result := TSkFontWeight.ExtraBold;
   TNeoTextFontWeight.Black      : Result := TSkFontWeight.Black;
   TNeoTextFontWeight.ExtraBlack : Result := TSkFontWeight.ExtraBlack;
Else
   Result := TSkFontWeight.Normal;
   End;
End;

{ TNeoMapCoordinate }

class function TNeoMapCoordinate.Create(const Latitude, Longitude: Double): TNeoMapCoordinate;
begin
Result.Latitude := Latitude;
Result.Longitude := Longitude;
end;

class function TNeoMapCoordinate.Zero: TNeoMapCoordinate;
begin
Result.Latitude := 0;
Result.Longitude := 0;
end;

class operator TNeoMapCoordinate.Equal(const ACoordinate1, ACoordinate2: TNeoMapCoordinate): Boolean;
begin
Result := (Abs(ACoordinate1.Latitude - ACoordinate2.Latitude) < 0.000001) and
          (Abs(ACoordinate1.Longitude - ACoordinate2.Longitude) < 0.000001);
end;

class operator TNeoMapCoordinate.NotEqual(const ACoordinate1, ACoordinate2: TNeoMapCoordinate): Boolean;
begin
Result := not (ACoordinate1 = ACoordinate2);
end;

{ TNeoMapBounds }

class function TNeoMapBounds.Create(const SouthWest, NorthEast: TNeoMapCoordinate): TNeoMapBounds;
begin
Result.SouthWest := SouthWest;
Result.NorthEast := NorthEast;
end;

{ TNeoMapPolyline }

constructor TNeoMapPolyline.Create;
begin
inherited;
StrokeColor    := $FF4285F4;
Thickness      := 3;
AdaptiveStroke := False;
Clickable      := True;
end;

{ TNeoMapPolygon }

constructor TNeoMapPolygon.Create;
begin
inherited;
Visible     := True;
ZIndex      := 0;
Thickness   := 2;
FillColor   := $444285F4; { Default transparent blue }
StrokeColor := $FF4285F4; { Default solid blue }
Clickable   := True;
end;

{ TNeoMapCircle }

constructor TNeoMapCircle.Create;
begin
inherited;
Visible     := True;
ZIndex      := 0;
Thickness   := 2;
Radius      := 100;
FillColor   := $444285F4;
StrokeColor := $FF4285F4;
Clickable   := True;
end;

{ TNeoMapGroundOverlay }

constructor TNeoMapGroundOverlay.Create;
begin
inherited;
Visible   := True;
ZIndex    := 0;
Opacity   := 1.0;
Bearing   := 0;
Clickable := True;
end;

destructor TNeoMapGroundOverlay.Destroy;
begin
if Assigned(Image) then Image.Free;
inherited;
end;

{ TNeoDataItemRecord }

class function TNeoDataItemRecord.NilItem: TNeoDataItemRecord;
begin
Result.Kind       := TNeoListItemKind.likData;
Result.CardWidget := Nil;
Result.ItemIndex  := -1;
Result.PosX       := 0;
Result.Width      := 0;
Result.LineIndex  := 0;
Result.ForceBreak := False;
Result.Selected   := False;
Result.TagInteger := 0;
Result.TagFloat   := 0;
Result.TagObject  := Nil;
Result.TagString  := '';
end;

function TNeoDataItemRecord.IsNil: Boolean;
begin
Result := ItemIndex < 0;
end;

{ TNeoMediaSource }

class function TNeoMediaSource.FromPath(const aPath : String) : TNeoMediaSource;
begin
Result.URI := aPath;
end;

class function TNeoMediaSource.FromURL(const aURL : String) : TNeoMediaSource;
begin
Result.URI := aURL;
end;

{ TNeoRadius }

Constructor TNeoRadius.Create(Const aAll : Single);
Begin
TopLeft     := aAll;
TopRight    := aAll;
BottomRight := aAll;
BottomLeft  := aAll;
End;

Constructor TNeoRadius.Create(Const aTL, aTR, aBR, aBL : Single);
Begin
TopLeft     := aTL;
TopRight    := aTR;
BottomRight := aBR;
BottomLeft  := aBL;
End;

Function TNeoRadius.IsUniform : Boolean;
Begin
Result := SameValue(TopLeft, TopRight, 0.01) And
          SameValue(TopRight, BottomRight, 0.01) And
          SameValue(BottomRight, BottomLeft, 0.01);
End;

Function TNeoRadius.IsEmpty : Boolean;
Begin
Result := (TopLeft <= 0) And (TopRight <= 0) And
          (BottomRight <= 0) And (BottomLeft <= 0);
End;

Function TNeoPushMessage.GetValue(Const aKey : String) : String;
Var
   LPair : TNeoPushPair;
Begin
Result := '';
For LPair In Data Do
   If SameText(LPair.Key, aKey) Then
      Exit(LPair.Value);
End;

{ TNeoLang }

Class Operator TNeoLang.Equal(Const aA, aB : TNeoLang) : Boolean;
Begin
Result := SameText(Trim(aA.Code), Trim(aB.Code));
End;

Class Operator TNeoLang.NotEqual(Const aA, aB : TNeoLang) : Boolean;
Begin
Result := Not SameText(Trim(aA.Code), Trim(aB.Code));
End;

Function TNeoLang.LanguageCode : String;
Var
   LPos : Integer;
   LS   : String;
Begin
LS   := LowerCase(StringReplace(Trim(Code), '_', '-', [rfReplaceAll]));
LPos := Pos('-', LS);
If LPos > 0 Then
   Result := Copy(LS, 1, LPos - 1)
Else
   Result := LS;
End;

Function TNeoLang.RegionCode : String;
Var
   LPos : Integer;
   LS   : String;
Begin
LS   := UpperCase(StringReplace(Trim(Code), '_', '-', [rfReplaceAll]));
LPos := Pos('-', LS);
If LPos > 0 Then
   Result := Copy(LS, LPos + 1, MaxInt)
Else
   Result := '';
End;

Function TNeoLang.IsGeneric : Boolean;
Begin
Result := (Trim(Code) <> '') And (RegionCode = '');
End;

Function TNeoLang.IsEmpty : Boolean;
Begin
Result := Trim(Code) = '';
End;

Function L(Const aLang : TNeoLang; Const aText : String) : TNeoLangText;
Begin
Result.Lang := aLang;
Result.Text := aText;
End;

Function NeoLangCustom(Const aCode : String) : TNeoLang;
Begin
Result.Code := StringReplace(Trim(aCode), '_', '-', [rfReplaceAll]);
End;

{ TNeoRolePicker<T> }

Class Function TNeoRolePicker<T>.Create(Const aApply : TProc<TNeoRole>; Const aBack : T) : TNeoRolePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoRolePicker<T>.Pick(Const aValue : TNeoRole) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoRolePicker<T>.Main      : T; Begin Result := Pick(TNeoRole.nrMain);      End;
Function TNeoRolePicker<T>.Primary   : T; Begin Result := Pick(TNeoRole.nrPrimary);   End;
Function TNeoRolePicker<T>.Secondary : T; Begin Result := Pick(TNeoRole.nrSecondary); End;
Function TNeoRolePicker<T>.Accent    : T; Begin Result := Pick(TNeoRole.nrAccent);    End;

{ TNeoTextAlignValuePicker<T> }

Class Function TNeoTextAlignValuePicker<T>.Create(Const aApply : TProc<TTextAlign>; Const aBack : T) : TNeoTextAlignValuePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoTextAlignValuePicker<T>.Pick(Const aValue : TTextAlign) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoTextAlignValuePicker<T>.Leading  : T; Begin Result := Pick(TTextAlign.Leading);  End;
Function TNeoTextAlignValuePicker<T>.Left     : T; Begin Result := Pick(TTextAlign.Leading);  End;
Function TNeoTextAlignValuePicker<T>.Top      : T; Begin Result := Pick(TTextAlign.Leading);  End;
Function TNeoTextAlignValuePicker<T>.Center   : T; Begin Result := Pick(TTextAlign.Center);   End;
Function TNeoTextAlignValuePicker<T>.Trailing : T; Begin Result := Pick(TTextAlign.Trailing); End;
Function TNeoTextAlignValuePicker<T>.Right    : T; Begin Result := Pick(TTextAlign.Trailing); End;
Function TNeoTextAlignValuePicker<T>.Bottom   : T; Begin Result := Pick(TTextAlign.Trailing); End;

{ TNeoTextTrimmingValuePicker<T> }

Class Function TNeoTextTrimmingValuePicker<T>.Create(Const aApply : TProc<TTextTrimming>; Const aBack : T) : TNeoTextTrimmingValuePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoTextTrimmingValuePicker<T>.Pick(Const aValue : TTextTrimming) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoTextTrimmingValuePicker<T>.None      : T; Begin Result := Pick(TTextTrimming.None);      End;
Function TNeoTextTrimmingValuePicker<T>.Character : T; Begin Result := Pick(TTextTrimming.Character); End;
Function TNeoTextTrimmingValuePicker<T>.Word      : T; Begin Result := Pick(TTextTrimming.Word);      End;

{ TNeoFontWeightValuePicker<T> }

Class Function TNeoFontWeightValuePicker<T>.Create(Const aApply : TProc<TSkFontWeight>; Const aBack : T) : TNeoFontWeightValuePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoFontWeightValuePicker<T>.Pick(Const aValue : TSkFontWeight) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoFontWeightValuePicker<T>.Thin       : T; Begin Result := Pick(TSkFontWeight.Thin);       End;
Function TNeoFontWeightValuePicker<T>.ExtraLight : T; Begin Result := Pick(TSkFontWeight.ExtraLight); End;
Function TNeoFontWeightValuePicker<T>.Light      : T; Begin Result := Pick(TSkFontWeight.Light);      End;
Function TNeoFontWeightValuePicker<T>.Normal     : T; Begin Result := Pick(TSkFontWeight.Normal);     End;
Function TNeoFontWeightValuePicker<T>.Regular    : T; Begin Result := Pick(TSkFontWeight.Normal);     End;
Function TNeoFontWeightValuePicker<T>.Medium     : T; Begin Result := Pick(TSkFontWeight.Medium);     End;
Function TNeoFontWeightValuePicker<T>.SemiBold   : T; Begin Result := Pick(TSkFontWeight.SemiBold);   End;
Function TNeoFontWeightValuePicker<T>.Bold       : T; Begin Result := Pick(TSkFontWeight.Bold);       End;
Function TNeoFontWeightValuePicker<T>.ExtraBold  : T; Begin Result := Pick(TSkFontWeight.ExtraBold);  End;
Function TNeoFontWeightValuePicker<T>.Black      : T; Begin Result := Pick(TSkFontWeight.Black);      End;

{ TNeoImageScaleModePicker<T> }

Class Function TNeoImageScaleModePicker<T>.Create(Const aApply : TProc<TNeoImageScaleMode>; Const aBack : T) : TNeoImageScaleModePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoImageScaleModePicker<T>.Pick(Const aValue : TNeoImageScaleMode) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoImageScaleModePicker<T>.Stretch      : T; Begin Result := Pick(TNeoImageScaleMode.Stretch);      End;
Function TNeoImageScaleModePicker<T>.Fit          : T; Begin Result := Pick(TNeoImageScaleMode.Fit);          End;
Function TNeoImageScaleModePicker<T>.Fill         : T; Begin Result := Pick(TNeoImageScaleMode.Fill);         End;
Function TNeoImageScaleModePicker<T>.FillLeading  : T; Begin Result := Pick(TNeoImageScaleMode.FillLeading);  End;
Function TNeoImageScaleModePicker<T>.FillTrailing : T; Begin Result := Pick(TNeoImageScaleMode.FillTrailing); End;

{ TNeoBadgeAlignPicker<T> }

Class Function TNeoBadgeAlignPicker<T>.Create(Const aApply : TProc<TNeoBadgeAlignment>; Const aBack : T) : TNeoBadgeAlignPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoBadgeAlignPicker<T>.Pick(Const aValue : TNeoBadgeAlignment) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoBadgeAlignPicker<T>.LeadingEdge  : T; Begin Result := Pick(TNeoBadgeAlignment.LeadingEdge);  End;
Function TNeoBadgeAlignPicker<T>.Leading      : T; Begin Result := Pick(TNeoBadgeAlignment.LeadingEdge);  End;
Function TNeoBadgeAlignPicker<T>.Left         : T; Begin Result := Pick(TNeoBadgeAlignment.LeadingEdge);  End;
Function TNeoBadgeAlignPicker<T>.Top          : T; Begin Result := Pick(TNeoBadgeAlignment.LeadingEdge);  End;
Function TNeoBadgeAlignPicker<T>.Center       : T; Begin Result := Pick(TNeoBadgeAlignment.Center);       End;
Function TNeoBadgeAlignPicker<T>.TrailingEdge : T; Begin Result := Pick(TNeoBadgeAlignment.TrailingEdge); End;
Function TNeoBadgeAlignPicker<T>.Trailing     : T; Begin Result := Pick(TNeoBadgeAlignment.TrailingEdge); End;
Function TNeoBadgeAlignPicker<T>.Right        : T; Begin Result := Pick(TNeoBadgeAlignment.TrailingEdge); End;
Function TNeoBadgeAlignPicker<T>.Bottom       : T; Begin Result := Pick(TNeoBadgeAlignment.TrailingEdge); End;

{ TNeoBadgeCornerPicker<T> }

Class Function TNeoBadgeCornerPicker<T>.Create(Const aApply : TProc<TNeoBadgeAlignment, TNeoBadgeAlignment>; Const aBack : T) : TNeoBadgeCornerPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoBadgeCornerPicker<T>.Pick(Const aHorz, aVert : TNeoBadgeAlignment) : T;
Begin
If Assigned(FApply) Then
   FApply(aHorz, aVert);
Result := FBack;
End;

Function TNeoBadgeCornerPicker<T>.TopLeft      : T; Begin Result := Pick(TNeoBadgeAlignment.LeadingEdge,  TNeoBadgeAlignment.LeadingEdge);  End;
Function TNeoBadgeCornerPicker<T>.TopCenter    : T; Begin Result := Pick(TNeoBadgeAlignment.Center,       TNeoBadgeAlignment.LeadingEdge);  End;
Function TNeoBadgeCornerPicker<T>.TopRight     : T; Begin Result := Pick(TNeoBadgeAlignment.TrailingEdge, TNeoBadgeAlignment.LeadingEdge);  End;
Function TNeoBadgeCornerPicker<T>.CenterLeft   : T; Begin Result := Pick(TNeoBadgeAlignment.LeadingEdge,  TNeoBadgeAlignment.Center);       End;
Function TNeoBadgeCornerPicker<T>.Center       : T; Begin Result := Pick(TNeoBadgeAlignment.Center,       TNeoBadgeAlignment.Center);       End;
Function TNeoBadgeCornerPicker<T>.CenterRight  : T; Begin Result := Pick(TNeoBadgeAlignment.TrailingEdge, TNeoBadgeAlignment.Center);       End;
Function TNeoBadgeCornerPicker<T>.BottomLeft   : T; Begin Result := Pick(TNeoBadgeAlignment.LeadingEdge,  TNeoBadgeAlignment.TrailingEdge); End;
Function TNeoBadgeCornerPicker<T>.BottomCenter : T; Begin Result := Pick(TNeoBadgeAlignment.Center,       TNeoBadgeAlignment.TrailingEdge); End;
Function TNeoBadgeCornerPicker<T>.BottomRight  : T; Begin Result := Pick(TNeoBadgeAlignment.TrailingEdge, TNeoBadgeAlignment.TrailingEdge); End;

{ TNeoCaptureRotationPicker<T> }

Class Function TNeoCaptureRotationPicker<T>.Create(Const aApply : TProc<TNeoCaptureRotation>; Const aBack : T) : TNeoCaptureRotationPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoCaptureRotationPicker<T>.Pick(Const aValue : TNeoCaptureRotation) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoCaptureRotationPicker<T>.Auto   : T; Begin Result := Pick(TNeoCaptureRotation.crRotation0);   End;
Function TNeoCaptureRotationPicker<T>.Deg0   : T; Begin Result := Pick(TNeoCaptureRotation.crRotation0);   End;
Function TNeoCaptureRotationPicker<T>.Deg90  : T; Begin Result := Pick(TNeoCaptureRotation.crRotation90);  End;
Function TNeoCaptureRotationPicker<T>.Deg180 : T; Begin Result := Pick(TNeoCaptureRotation.crRotation180); End;
Function TNeoCaptureRotationPicker<T>.Deg270 : T; Begin Result := Pick(TNeoCaptureRotation.crRotation270); End;

{ TNeoFlipPicker<T> }

Class Function TNeoFlipPicker<T>.Create(Const aApply : TProc<TNeoFlip>; Const aBack : T) : TNeoFlipPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoFlipPicker<T>.Pick(Const aValue : TNeoFlip) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoFlipPicker<T>.None       : T; Begin Result := Pick(TNeoFlip.ifNone);       End;
Function TNeoFlipPicker<T>.Vertical   : T; Begin Result := Pick(TNeoFlip.ifVertical);   End;
Function TNeoFlipPicker<T>.Horizontal : T; Begin Result := Pick(TNeoFlip.ifHorizontal); End;
Function TNeoFlipPicker<T>.Both       : T; Begin Result := Pick(TNeoFlip.ifBoth);       End;

{ TNeoBtnTextAlignPicker<T> }

Class Function TNeoBtnTextAlignPicker<T>.Create(Const aApply : TProc<TNeoButtonAlignText>; Const aBack : T) : TNeoBtnTextAlignPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoBtnTextAlignPicker<T>.Pick(Const aValue : TNeoButtonAlignText) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoBtnTextAlignPicker<T>.Top    : T; Begin Result := Pick(TNeoButtonAlignText.Top);    End;
Function TNeoBtnTextAlignPicker<T>.Bottom : T; Begin Result := Pick(TNeoButtonAlignText.Bottom); End;
Function TNeoBtnTextAlignPicker<T>.Left   : T; Begin Result := Pick(TNeoButtonAlignText.Left);   End;
Function TNeoBtnTextAlignPicker<T>.Right  : T; Begin Result := Pick(TNeoButtonAlignText.Right);  End;

{ TNeoStackAlignPicker<T> }

Class Function TNeoStackAlignPicker<T>.Create(Const aApply : TProc<TNeoStackAlignment>; Const aBack : T) : TNeoStackAlignPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoStackAlignPicker<T>.Pick(Const aValue : TNeoStackAlignment) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoStackAlignPicker<T>.Start        : T; Begin Result := Pick(TNeoStackAlignment.Start);        End;
Function TNeoStackAlignPicker<T>.Center       : T; Begin Result := Pick(TNeoStackAlignment.Center);       End;
Function TNeoStackAlignPicker<T>.Trailing     : T; Begin Result := Pick(TNeoStackAlignment.Trailing);     End;
Function TNeoStackAlignPicker<T>.SpaceBetween : T; Begin Result := Pick(TNeoStackAlignment.SpaceBetween); End;

{ TNeoDataCardTypePicker<T> }

Class Function TNeoDataCardTypePicker<T>.Create(Const aApply : TProc<TNeoDataCardType>; Const aBack : T) : TNeoDataCardTypePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoDataCardTypePicker<T>.Pick(Const aValue : TNeoDataCardType) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoDataCardTypePicker<T>.Data   : T; Begin Result := Pick(TNeoDataCardType.ctData);   End;
Function TNeoDataCardTypePicker<T>.Header : T; Begin Result := Pick(TNeoDataCardType.ctHeader); End;

{ TNeoWaitTypePicker<T> }

Class Function TNeoWaitTypePicker<T>.Create(Const aApply : TProc<TNeoWaitType>; Const aBack : T) : TNeoWaitTypePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoWaitTypePicker<T>.Pick(Const aValue : TNeoWaitType) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoWaitTypePicker<T>.CircleSpin      : T; Begin Result := Pick(TNeoWaitType.CircleSpin);      End;
Function TNeoWaitTypePicker<T>.ThreeDotsBounce : T; Begin Result := Pick(TNeoWaitType.ThreeDotsBounce); End;
Function TNeoWaitTypePicker<T>.WindowsRing     : T; Begin Result := Pick(TNeoWaitType.WindowsRing);     End;
Function TNeoWaitTypePicker<T>.Pulse           : T; Begin Result := Pick(TNeoWaitType.Pulse);           End;
Function TNeoWaitTypePicker<T>.Wave            : T; Begin Result := Pick(TNeoWaitType.Wave);            End;
Function TNeoWaitTypePicker<T>.DualRing        : T; Begin Result := Pick(TNeoWaitType.DualRing);        End;
Function TNeoWaitTypePicker<T>.Clock           : T; Begin Result := Pick(TNeoWaitType.Clock);           End;
Function TNeoWaitTypePicker<T>.Gear            : T; Begin Result := Pick(TNeoWaitType.Gear);            End;
Function TNeoWaitTypePicker<T>.FadingGrid      : T; Begin Result := Pick(TNeoWaitType.FadingGrid);      End;
Function TNeoWaitTypePicker<T>.InfinityLoop    : T; Begin Result := Pick(TNeoWaitType.InfinityLoop);    End;
Function TNeoWaitTypePicker<T>.Custom          : T; Begin Result := Pick(TNeoWaitType.Custom);          End;

{ TNeoStrokeDashPicker<T> }

Class Function TNeoStrokeDashPicker<T>.Create(Const aApply : TProc<TStrokeDash>; Const aBack : T) : TNeoStrokeDashPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoStrokeDashPicker<T>.Pick(Const aValue : TStrokeDash) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoStrokeDashPicker<T>.Solid      : T; Begin Result := Pick(TStrokeDash.Solid);      End;
Function TNeoStrokeDashPicker<T>.Dash       : T; Begin Result := Pick(TStrokeDash.Dash);       End;
Function TNeoStrokeDashPicker<T>.Dot        : T; Begin Result := Pick(TStrokeDash.Dot);        End;
Function TNeoStrokeDashPicker<T>.DashDot    : T; Begin Result := Pick(TStrokeDash.DashDot);    End;
Function TNeoStrokeDashPicker<T>.DashDotDot : T; Begin Result := Pick(TStrokeDash.DashDotDot); End;
Function TNeoStrokeDashPicker<T>.Custom     : T; Begin Result := Pick(TStrokeDash.Custom);     End;

{ TNeoTextAnchorPicker<T> }

Class Function TNeoTextAnchorPicker<T>.Create(Const aApply : TProc<TNeoTextAnchor>; Const aBack : T) : TNeoTextAnchorPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoTextAnchorPicker<T>.Pick(Const aValue : TNeoTextAnchor) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoTextAnchorPicker<T>.Start     : T; Begin Result := Pick(TNeoTextAnchor.taStart);  End;
Function TNeoTextAnchorPicker<T>.Middle    : T; Begin Result := Pick(TNeoTextAnchor.taMiddle); End;
Function TNeoTextAnchorPicker<T>.EndAnchor : T; Begin Result := Pick(TNeoTextAnchor.taEnd);    End;

{ TNeoDominantBaselinePicker<T> }

Class Function TNeoDominantBaselinePicker<T>.Create(Const aApply : TProc<TNeoDominantBaseline>; Const aBack : T) : TNeoDominantBaselinePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoDominantBaselinePicker<T>.Pick(Const aValue : TNeoDominantBaseline) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoDominantBaselinePicker<T>.Auto         : T; Begin Result := Pick(TNeoDominantBaseline.dbAuto);         End;
Function TNeoDominantBaselinePicker<T>.Central      : T; Begin Result := Pick(TNeoDominantBaseline.dbCentral);      End;
Function TNeoDominantBaselinePicker<T>.Middle       : T; Begin Result := Pick(TNeoDominantBaseline.dbMiddle);       End;
Function TNeoDominantBaselinePicker<T>.Hanging      : T; Begin Result := Pick(TNeoDominantBaseline.dbHanging);      End;
Function TNeoDominantBaselinePicker<T>.Alphabetic   : T; Begin Result := Pick(TNeoDominantBaseline.dbAlphabetic);   End;
Function TNeoDominantBaselinePicker<T>.Ideographic  : T; Begin Result := Pick(TNeoDominantBaseline.dbIdeographic);  End;
Function TNeoDominantBaselinePicker<T>.Mathematical : T; Begin Result := Pick(TNeoDominantBaseline.dbMathematical); End;

{ TNeoSVGFontWeightPicker<T> }

Class Function TNeoSVGFontWeightPicker<T>.Create(Const aApply : TProc<TNeoFontWeight>; Const aBack : T) : TNeoSVGFontWeightPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoSVGFontWeightPicker<T>.Pick(Const aValue : TNeoFontWeight) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoSVGFontWeightPicker<T>.Normal  : T; Begin Result := Pick(TNeoFontWeight.fwNormal);  End;
Function TNeoSVGFontWeightPicker<T>.Bold    : T; Begin Result := Pick(TNeoFontWeight.fwBold);    End;
Function TNeoSVGFontWeightPicker<T>.Bolder  : T; Begin Result := Pick(TNeoFontWeight.fwBolder);  End;
Function TNeoSVGFontWeightPicker<T>.Lighter : T; Begin Result := Pick(TNeoFontWeight.fwLighter); End;

{ TNeoTextRenderingPicker<T> }

Class Function TNeoTextRenderingPicker<T>.Create(Const aApply : TProc<TNeoTextRendering>; Const aBack : T) : TNeoTextRenderingPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoTextRenderingPicker<T>.Pick(Const aValue : TNeoTextRendering) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoTextRenderingPicker<T>.Auto               : T; Begin Result := Pick(TNeoTextRendering.trAuto);               End;
Function TNeoTextRenderingPicker<T>.OptimizeSpeed      : T; Begin Result := Pick(TNeoTextRendering.trOptimizeSpeed);      End;
Function TNeoTextRenderingPicker<T>.OptimizeLegibility : T; Begin Result := Pick(TNeoTextRendering.trOptimizeLegibility); End;
Function TNeoTextRenderingPicker<T>.GeometricPrecision : T; Begin Result := Pick(TNeoTextRendering.trGeometricPrecision); End;

{ TNeoShapeRenderingPicker<T> }

Class Function TNeoShapeRenderingPicker<T>.Create(Const aApply : TProc<TNeoShapeRendering>; Const aBack : T) : TNeoShapeRenderingPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoShapeRenderingPicker<T>.Pick(Const aValue : TNeoShapeRendering) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoShapeRenderingPicker<T>.Auto               : T; Begin Result := Pick(TNeoShapeRendering.srAuto);               End;
Function TNeoShapeRenderingPicker<T>.OptimizeSpeed      : T; Begin Result := Pick(TNeoShapeRendering.srOptimizeSpeed);      End;
Function TNeoShapeRenderingPicker<T>.CrispEdges         : T; Begin Result := Pick(TNeoShapeRendering.srCrispEdges);         End;
Function TNeoShapeRenderingPicker<T>.GeometricPrecision : T; Begin Result := Pick(TNeoShapeRendering.srGeometricPrecision); End;

{ TNeoCameraFacingValuePicker<T> }

Class Function TNeoCameraFacingValuePicker<T>.Create(Const aApply : TProc<TNeoCameraFacing>; Const aBack : T) : TNeoCameraFacingValuePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoCameraFacingValuePicker<T>.Pick(Const aValue : TNeoCameraFacing) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoCameraFacingValuePicker<T>.Back     : T; Begin Result := Pick(TNeoCameraFacing.cfBack);     End;
Function TNeoCameraFacingValuePicker<T>.Front    : T; Begin Result := Pick(TNeoCameraFacing.cfFront);    End;
Function TNeoCameraFacingValuePicker<T>.External : T; Begin Result := Pick(TNeoCameraFacing.cfExternal); End;

{ TNeoTimeProviderPicker<T> }

Class Function TNeoTimeProviderPicker<T>.Create(Const aApply : TProc<TNeoTimeProviderId>; Const aBack : T) : TNeoTimeProviderPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoTimeProviderPicker<T>.Pick(Const aValue : TNeoTimeProviderId) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoTimeProviderPicker<T>.Google        : T; Begin Result := Pick(TNeoTimeProviderId.ttpGoogle);        End;
Function TNeoTimeProviderPicker<T>.Cloudflare    : T; Begin Result := Pick(TNeoTimeProviderId.ttpCloudflare);    End;
Function TNeoTimeProviderPicker<T>.Nist          : T; Begin Result := Pick(TNeoTimeProviderId.ttpNist);          End;
Function TNeoTimeProviderPicker<T>.Pool          : T; Begin Result := Pick(TNeoTimeProviderId.ttpPool);          End;
Function TNeoTimeProviderPicker<T>.Brasil        : T; Begin Result := Pick(TNeoTimeProviderId.ttpBrasil);        End;
Function TNeoTimeProviderPicker<T>.HttpWorldTime : T; Begin Result := Pick(TNeoTimeProviderId.ttpHttpWorldTime); End;

End.
