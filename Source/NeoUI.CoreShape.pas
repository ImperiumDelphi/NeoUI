Unit NeoUI.CoreShape;

Interface

Uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   System.Math.Vectors, System.Skia, System.Diagnostics,
   FMX.Types, FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.NativeHole,
   NeoUI.Theme,
   NeoUI.PubSub;

{$M+}

Type

   TNeoCoreShape = Class; // Forward

   { ======================================================================== }
   { TNeoRoleBuilder<T> — DSL fluente para seleção do papel de tema          }
   { ======================================================================== }
   TNeoRoleBuilder<T : TNeoCoreShape> = Class
   Private
      FOwner : T;
      Function Pick(Const aRole : TNeoRole) : T;
   Public
      Constructor Create(aOwner : T);
      Function Main        : T;
      Function Primary     : T;
      Function Secondary   : T;
      Function Accent      : T;
      Function Done        : T;
   End;

   TNeoPanelKindBuilder<T : TNeoCoreShape> = Class
   Private
      FOwner : T;
      Function Pick(Const aKind : TNeoPanelKind) : T;
   Public
      Constructor Create(aOwner : T);
      Function Main      : T;
      Function Primary   : T;
      Function Secondary : T;
      Function Accent    : T;
   End;

   { ======================================================================== }
   { TNeoThemeDefBuilder<T> }
   { ======================================================================== }
   TNeoThemeDefBuilder<T : TNeoCoreShape> = Class
   Protected
      FOwner : T;
   Public
      Constructor Create(aOwner : T);
      Function Use        (const aValue : Boolean = True) : TNeoThemeDefBuilder<T>;
      Function Ignore                                     : TNeoThemeDefBuilder<T>;
      Function Colors     (const aValue : Boolean)        : TNeoThemeDefBuilder<T>;
      Function Background (const aValue : Boolean)        : TNeoThemeDefBuilder<T>;
      Function Border     (const aValue : Boolean)        : TNeoThemeDefBuilder<T>;
      Function Shadows    (const aValue : Boolean)        : TNeoThemeDefBuilder<T>;
      Function StateNone               : TNeoThemeDefBuilder<T>;
      Function StateRaised             : TNeoThemeDefBuilder<T>;
      Function StateFloating           : TNeoThemeDefBuilder<T>;
      Function StatePressed            : TNeoThemeDefBuilder<T>;
      Function Custom                  : TNeoThemeDefBuilder<T>;
      Function Elevation(Const aValue : Single) : TNeoThemeDefBuilder<T>;
      Function Done                                       : T;
   End;

{ Forward declarations }
   TNeoBackgroundBuilder<T : TNeoCoreShape> = Class;

   { ======================================================================== }
   { TNeoStrokeCapBuilder<T> }
   { ======================================================================== }
   TNeoStrokeCapBuilder<T : TNeoCoreShape> = Class
   Private
      FBuilder : TNeoBackgroundBuilder<T>;
   Public
      Constructor Create(aBuilder : TNeoBackgroundBuilder<T>);
      Function Flat   : TNeoBackgroundBuilder<T>;
      Function Round  : TNeoBackgroundBuilder<T>;
      Function Square : TNeoBackgroundBuilder<T>;
   End;

   { ======================================================================== }
   { TNeoStrokeJoinBuilder<T> }
   { ======================================================================== }
   TNeoStrokeJoinBuilder<T : TNeoCoreShape> = Class
   Private
      FBuilder : TNeoBackgroundBuilder<T>;
   Public
      Constructor Create(aBuilder : TNeoBackgroundBuilder<T>);
      Function Miter : TNeoBackgroundBuilder<T>;
      Function Round : TNeoBackgroundBuilder<T>;
      Function Bevel : TNeoBackgroundBuilder<T>;
   End;

   { ======================================================================== }
   { TNeoBackgroundBuilder<T> }
   { ======================================================================== }
   TNeoBackgroundBuilder<T : TNeoCoreShape> = Class
   Private
      FOwner       : T;
      FCapBuilder  : TNeoStrokeCapBuilder<T>;
      FJoinBuilder : TNeoStrokeJoinBuilder<T>;
   Public
      Constructor Create(aOwner : T);
      Destructor  Destroy; Override;

      { Preenchimento }
      Function Color          (aV      : TAlphaColor)                     : TNeoBackgroundBuilder<T>;
      Function Opacity        (aV      : Single)                          : TNeoBackgroundBuilder<T>;
      Function GradientLinear (aC1, aC2 : TAlphaColor; aAngle   : Single) : TNeoBackgroundBuilder<T>;
      Function GradientRadial (aC1, aC2 : TAlphaColor; aCX, aCY : Single) : TNeoBackgroundBuilder<T>;

      { Arredondamento }
      Function Radius         (aV      : Single)                          : TNeoBackgroundBuilder<T>; Overload;
      Function Radius         (aTL, aTR, aBR, aBL : Single)               : TNeoBackgroundBuilder<T>; Overload;
      Function Radius         (Const aRadius      : TNeoRadius)           : TNeoBackgroundBuilder<T>; Overload;
      Function Rounded        (aValue  : Boolean = True)                  : TNeoBackgroundBuilder<T>;

      { Contorno / Borda (Unificado de Border) }
      Function BorderColor    (aV      : TAlphaColor)                     : TNeoBackgroundBuilder<T>;
      Function Thickness      (aV      : Single)                          : TNeoBackgroundBuilder<T>;
      Function BorderSize     (aV      : Single)                          : TNeoBackgroundBuilder<T>;
      Function Dashed         (aGap    : Single = 4)                      : TNeoBackgroundBuilder<T>; Overload;
      Function Dashed         (Const aIntervals : TArray<Single>; aOffset : Single = 0) : TNeoBackgroundBuilder<T>; Overload;
      Function Dotted                                                     : TNeoBackgroundBuilder<T>;
      Function Solid                                                      : TNeoBackgroundBuilder<T>;
      Function BorderNone                                                 : TNeoBackgroundBuilder<T>;

      { Terminações e Junções fluentes }
      Function Cap                                                        : TNeoStrokeCapBuilder<T>;
      Function Join                                                       : TNeoStrokeJoinBuilder<T>;

      { Elevação / Sombra }
      Function Elevation      (aV      : Single)                          : TNeoBackgroundBuilder<T>;

      { Limpeza / Conclusão }
      Function None                                                       : TNeoBackgroundBuilder<T>;
      Function Done                                                       : T;
   End;

   { ======================================================================== }
   { TNeoShadowBuilder<T> }
   { ======================================================================== }
   TNeoShadowBuilder<T : TNeoCoreShape> = Class
   Private
      FOwner       : T;
      FCurrentIdx  : Integer;   // Índice da sombra atual em edição
      Function CurrentShadow : TNeoShadow;
      Procedure SaveCurrent(Const aShadow : TNeoShadow);
   Public
      Constructor Create(aOwner : T);
      Function Color  (aV    : TAlphaColor) : TNeoShadowBuilder<T>;
      Function Opacity(aV    : Single)      : TNeoShadowBuilder<T>;
      Function Blur   (aV    : Single)      : TNeoShadowBuilder<T>;
      Function OffsetX(aV    : Single)      : TNeoShadowBuilder<T>;
      Function OffsetY(aV    : Single)      : TNeoShadowBuilder<T>;
      Function Offset (aX, aY : Single)     : TNeoShadowBuilder<T>;
      Function Spread (aV    : Single)      : TNeoShadowBuilder<T>;
      Function Inner                        : TNeoShadowBuilder<T>;
      Function Next                         : TNeoShadowBuilder<T>;
      Function Clear                        : TNeoShadowBuilder<T>;
      Function Done                         : T;
   End;

   { ======================================================================== }
   { TNeoTransformBuilder<T> }
   { ======================================================================== }
   TNeoTransformBuilder<T : TNeoCoreShape> = Class
   Private
      FOwner   : T;
      FMatrix  : TMatrix;
      FPivotX  : Single;  // 0..1 relativo à largura  (padrão 0.5)
      FPivotY  : Single;  // 0..1 relativo à altura   (padrão 0.5)
   Public
      Constructor Create(aOwner : T);
      Function RotateZ   (aAngle : Single) : TNeoTransformBuilder<T>;
      Function Pivot     (aX, aY : Single) : TNeoTransformBuilder<T>;
      Function ScaleX    (aV     : Single) : TNeoTransformBuilder<T>;
      Function ScaleY    (aV     : Single) : TNeoTransformBuilder<T>;
      Function Scale     (aV     : Single) : TNeoTransformBuilder<T>;
      Function TranslateX(aV     : Single) : TNeoTransformBuilder<T>;
      Function TranslateY(aV     : Single) : TNeoTransformBuilder<T>;
      Function OffsetX   (aV     : Single) : TNeoTransformBuilder<T>;
      Function OffsetY   (aV     : Single) : TNeoTransformBuilder<T>;
      Function Offset    (aX, aY : Single) : TNeoTransformBuilder<T>;
      Function Reset                       : TNeoTransformBuilder<T>;
      Function Done                        : T;
   End;

   { DSLs de forma. O método fluente da classe é a implementação. }
   INeoDSLBackground = interface
      ['{C0E10002-5A10-4E21-9B01-000000000002}']
      Function Background : TNeoBackgroundBuilder<TNeoCoreShape>;
   End;

   INeoDSLShadow = interface
      ['{C0E10003-5A10-4E21-9B01-000000000003}']
      Function Shadow : TNeoShadowBuilder<TNeoCoreShape>;
   End;

   INeoDSLTransform = interface
      ['{C0E10004-5A10-4E21-9B01-000000000004}']
      Function Transform : TNeoTransformBuilder<TNeoCoreShape>;
   End;

   INeoDSLTheme = interface
      ['{C0E10005-5A10-4E21-9B01-000000000005}']
      Function Theme : TNeoThemeDefBuilder<TNeoCoreShape>; Overload;
      Function Theme(Const aName : String) : TNeoCoreShape; Overload;
   End;

   INeoDSLRole = interface
      ['{C0E10006-5A10-4E21-9B01-000000000006}']
      Function Role : TNeoRoleBuilder<TNeoCoreShape>;
   End;

   { ======================================================================== }
   { TNeoCoreShape }
   { ======================================================================== }
   TNeoCoreShape = Class(TNeoCoreControl, INeoDSLBackground, INeoDSLShadow, INeoDSLTransform, INeoDSLTheme, INeoDSLRole)
   Private
      FIsApplyingTheme: Boolean;
      FIsRounded      : Boolean;
      { Setters de compatibilidade – propriedades diretas }
      Procedure SetPropIsRounded         (Const aValue : Boolean);
      Procedure SetPropBgColor           (Const aValue : TAlphaColor);
      Procedure SetPropBdColor           (Const aValue : TAlphaColor);
      Procedure SetPropBdWidth           (Const aValue : Single);
      Procedure SetPropBdStyle           (Const aValue : TBrushKind);
      Procedure SetPropShadowEnabled     (Const aValue : Boolean);
      Procedure SetPropShadowColor       (Const aValue : TAlphaColor);
      Procedure SetPropShadowBlur        (Const aValue : Single);
      Procedure SetPropShadowOffsetX     (Const aValue : Single);
      Procedure SetPropShadowOffsetY     (Const aValue : Single);
      Procedure SetPropClipToShape       (Const aValue : Boolean);
      Procedure SetPropUseThemeColors    (Const aValue : Boolean);
      Procedure SetPropUseThemeBorder    (Const aValue : Boolean);
      Procedure SetPropUseThemeShadows   (Const aValue : Boolean);
      procedure SetPropUseThemeBackground(const aValue : Boolean);
   Protected
      { Buffer e região suja — compartilhados com descendentes }
      FUseBuffer                : Boolean;
      FBuffer                   : ISkImage;
      FShadowBuffer             : ISkImage;
      FShadowBufferMargin       : Single;
      FBufferWithoutOuterShadow : Boolean;

      { Background }
      FBgColor       : TAlphaColor;
      FBgOpacity     : Single;
      FBgGradient    : TNeoCoreGradient;
      FBgShader      : ISkShader;
      FBgShaderDirty : Boolean;

      { Border }
      FBdColor       : TAlphaColor;
      FBdWidth       : Single;
      FBdStyle       : TBrushKind;
      FBdStroke      : TNeoCoreStroke;

      { Sombras }
      FShadows       : TArray<TNeoShadow>;

      { Transform }
      FTransform : TMatrix;

      { Clipping }
      FClipToShape : Boolean;

      FRole               : TNeoRole;
      FPanelSlot          : TNeoPanelKind;
      FLockFill           : Boolean;
      FLockBorderColor    : Boolean;
      FLockBorderWidth    : Boolean;
      FLockShadow         : Boolean;
      FLockRadius         : Boolean;
      FElevation          : TNeoElevation;
      FCustomElevation    : Single;
      FUseTheme           : Boolean;
      FUseThemeColors     : Boolean;
      FUseThemeBackground : Boolean;
      FUseThemeBorder     : Boolean;
      FUseThemeShadows    : Boolean;
      FAllowPressed       : Boolean;
      FStylePressed       : Boolean;
      FPressTarget        : TNeoCoreControl;
      FOnRenderStart      : TProc;
      FOnRenderStop       : TProc;
      { Métodos internos }
      Procedure SetStylePressed(Const aValue : Boolean);
      Procedure MarkDirty; Virtual;
      Procedure GradientChanged (aSender : TObject);
      Procedure StrokeChanged   (aSender : TObject);
      Function  GetFillGradient : TNeoCoreGradient;
      Function  GetBorderStroke : TNeoCoreStroke;
      Function  HasTransform    : Boolean;

      { Ciclo de Paint }
      Function  RequiresBuffer : Boolean; Virtual;
      Procedure SetPropCornerRadius(Const aValue : Single); Override;
      Procedure OnRadiusChanged; Virtual;
      Procedure RebuildBuffer  (Const aCanvas : ISkCanvas); Virtual;
      Procedure PaintOuterShadow(Const aCanvas : ISkCanvas); Virtual;
      Procedure PaintShadow    (Const aCanvas : ISkCanvas); Override;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintMidground (Const aCanvas : ISkCanvas); Override;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Function  NeedsNativeBackgroundHole : Boolean; Virtual;
      Function  GetNativeHoleCorners : TNeoNativeHoleCorners; Virtual;
      Procedure PunchNativeBackgroundHole(Const aCanvas : ISkCanvas); Virtual;
      Procedure SetPropOpacity (const aValue  : Single);    Override;
      Procedure Resize;                                     Override;
      Procedure DoEnabledChanged;                           Override;
      Function  IsTransparentContent  : Boolean;             Override;
      Function  IsOpaquePaintOccluder : Boolean;             Override;
      Procedure RenderViewChanged(const aInView : Boolean); Override;

      { Temas }
      Procedure ApplyState(Const aValue : TNeoElevation);
      Procedure ApplyCustomElevation(Const aValue : Single);
      Procedure CopyThemeFrom(aSource : TNeoCoreShape); Virtual;
      Procedure ApplyDefaultColors;     Virtual;
      Procedure ApplyThemeColors;       Virtual;
      Procedure ApplyShadowSpec(Const aShadow : TNeoShadowSpec; Const aElevation : Single); Virtual;
      Function  ThemedFill : TAlphaColor; Virtual;
      Function  ThemedText : TAlphaColor;
      Function  ThemedRoleContent : TAlphaColor;
      Function  ThemedRoleIcon    : TAlphaColor;
      Function  PanelSurface    : TNeoPanelSurfaceSpec;
      Procedure ApplyPanelShadow(Const aSurface : TNeoPanelSurfaceSpec);
      Procedure DropThemeShadow;
   Public
      Constructor Create;  Override;
      Destructor  Destroy; Override;
      Procedure PaintImage     (Const aCanvas : ISkCanvas); Override;
      Procedure Paint          (Const aCanvas : ISkCanvas); Override;

      { Acesso lazy aos objetos de gradiente/stroke avançado }
      Function FillGradient : TNeoCoreGradient;
      Function BorderStroke : TNeoCoreStroke;

      { Builders com tipo TNeoCoreShape }
      Function Bg           (aColor : TAlphaColor)       : TNeoCoreShape;
      Function ClipToShape  (aV     : Boolean)           : TNeoCoreShape;
      Function Radius       (Const aV: Single)           : TNeoCoreShape; Overload;
      Function Radius       (aTL, aTR, aBR, aBL: Single) : TNeoCoreShape; Overload;
      Function Radius       (Const aRadius : TNeoRadius) : TNeoCoreShape; Overload;
      Function BorderSize   (Const aV: Single)           : TNeoCoreShape;
      Function BorderColor  (Const aV: TAlphaColor)      : TNeoCoreShape;
      Function Thickness    (Const aV: Single)           : TNeoCoreShape;
      Function Elevation    (Const aV: Single)           : TNeoCoreShape;

      { Builders auxiliares }
      Function Background : TNeoBackgroundBuilder<TNeoCoreShape>;
      Function Shadow     : TNeoShadowBuilder    <TNeoCoreShape>;
      Function Transform  : TNeoTransformBuilder <TNeoCoreShape>;

      { Métodos fluentes — Estilo Flutter — retornam TNeoCoreShape }
      Function Theme : TNeoThemeDefBuilder<TNeoCoreShape>; Overload;
      Function Theme(Const aName : String) : TNeoCoreShape; Overload;
      Procedure ApplyTheme;
      Procedure SetRole(Const aRole : TNeoRole); Virtual;
      Procedure SetPanelKind(Const aKind : TNeoPanelKind);
      Procedure SetRadialGradient(Const aC1, aC2 : TAlphaColor; Const aCX : Single = 0.5; Const aCY : Single = 0.5);
      Function Role                              : TNeoRoleBuilder<TNeoCoreShape>;
      Function Panel                             : TNeoPanelKindBuilder<TNeoCoreShape>;
      Function RoleMain      : TNeoCoreShape;
      Function RolePrimary   : TNeoCoreShape;
      Function RoleDefault   : TNeoCoreShape;
      Function RoleSecondary : TNeoCoreShape;
      Function RoleAccent    : TNeoCoreShape;
      Function UseTheme          (aV : Boolean)        : TNeoCoreShape;
      Function UseThemeColors    (aV : Boolean)        : TNeoCoreShape;
      Function UseThemeBackground(aV : Boolean)        : TNeoCoreShape;
      Function UseThemeBorder    (aV : Boolean)        : TNeoCoreShape;
      Function UseThemeShadows   (aV : Boolean)        : TNeoCoreShape;
      Function AllowPressed      (Const aValue : Boolean = True) : TNeoCoreShape;

      Property OnRenderStart : TProc Read FOnRenderStart Write FOnRenderStart;
      Property OnRenderStop  : TProc Read FOnRenderStop  Write FOnRenderStop;
      { Propriedades diretas com nomes curtos — sem conflito com builders }
      Property PropRole               : TNeoRole        Read FRole                   Default TNeoRole.nrPrimary;
      Property PropBgColor            : TAlphaColor     Read FBgColor            Write SetPropBgColor            Default TAlphaColors.White;
      Property PropBdWidth            : Single          Read FBdWidth;
      Property PropBdStyle            : TBrushKind      Read FBdStyle            Default TBrushKind.None;
      Property PropShadowEnabled      : Boolean                                  Write SetPropShadowEnabled;
      Property PropCornerRadius       : Single          Read FBgRadiusTL         Write SetPropCornerRadius;

      Property PropUseTheme           : Boolean         Read FUseTheme           Write FUseTheme                  Default True;
      Property PropUseThemeColors     : Boolean         Read FUseThemeColors      Default True;
      Property PropUseThemeBackground : Boolean         Read FUseThemeBackground Write SetPropUseThemeBackground  Default True;
      Property PropUseThemeBorder     : Boolean         Read FUseThemeBorder     Write SetPropUseThemeBorder      Default True;
   End;

{$M-}

Implementation

Type
   { Filho sem pintura. Recebe o ponteiro só quando AllowPressed está ligado. }
   TNeoShapePressTarget = Class(TNeoCoreControl, INeoTouch)
   Private
      FShape : TNeoCoreShape;
      Function  TouchControl : TNeoTouchControl;
      Procedure MouseEvent(aType : TNeoTouchType; aX, aY : Single);
   Protected
      Function IsTransparentContent : Boolean; Override;
   Public
      Constructor Create(aShape : TNeoCoreShape);
   End;

{ ============================================================================ }
{ TNeoThemeDefBuilder<T> }
{ ============================================================================ }

Constructor TNeoThemeDefBuilder<T>.Create(aOwner : T);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoThemeDefBuilder<T>.Use(const aValue : Boolean) : TNeoThemeDefBuilder<T>;
Begin
FOwner.UseTheme          (aValue);
FOwner.UseThemeColors    (aValue);
FOwner.UseThemeBackground(aValue);
FOwner.UseThemeBorder    (aValue);
FOwner.UseThemeShadows   (aValue);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.Ignore : TNeoThemeDefBuilder<T>;
Begin
Result := Use(False);
End;

Function TNeoThemeDefBuilder<T>.Colors(const aValue : Boolean) : TNeoThemeDefBuilder<T>;
Begin
FOwner.UseThemeColors(aValue);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.Background(const aValue : Boolean) : TNeoThemeDefBuilder<T>;
Begin
FOwner.UseThemeBackground(aValue);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.Border(const aValue : Boolean) : TNeoThemeDefBuilder<T>;
Begin
FOwner.UseThemeBorder(aValue);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.Shadows(const aValue : Boolean) : TNeoThemeDefBuilder<T>;
Begin
FOwner.UseThemeShadows(aValue);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.StateNone : TNeoThemeDefBuilder<T>;
Begin
FOwner.ApplyState(TNeoElevation.evNone);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.StateRaised : TNeoThemeDefBuilder<T>;
Begin
FOwner.ApplyState(TNeoElevation.evRaised);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.StateFloating : TNeoThemeDefBuilder<T>;
Begin
FOwner.ApplyState(TNeoElevation.evFloating);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.StatePressed : TNeoThemeDefBuilder<T>;
Begin
FOwner.ApplyState(TNeoElevation.evPressed);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.Custom : TNeoThemeDefBuilder<T>;
Begin
FOwner.ApplyState(TNeoElevation.evCustom);
Result := Self;
End;

Function TNeoThemeDefBuilder<T>.Elevation(Const aValue : Single) : TNeoThemeDefBuilder<T>;
Begin
FOwner.ApplyCustomElevation(aValue);
Result := Self;
End;

{ ============================================================================ }
{ TNeoRoleBuilder<T> }
{ ============================================================================ }

Constructor TNeoRoleBuilder<T>.Create(aOwner : T);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoRoleBuilder<T>.Pick(Const aRole : TNeoRole) : T;
Begin
FOwner.SetRole(aRole);
Result := FOwner;
Free;
End;

Function TNeoRoleBuilder<T>.Main : T;
Begin
Result := Pick(TNeoRole.nrMain);
End;

Function TNeoRoleBuilder<T>.Primary : T;
Begin
Result := Pick(TNeoRole.nrPrimary);
End;

Function TNeoRoleBuilder<T>.Secondary : T;
Begin
Result := Pick(TNeoRole.nrSecondary);
End;

Function TNeoRoleBuilder<T>.Accent : T;
Begin
Result := Pick(TNeoRole.nrAccent);
End;

Function TNeoRoleBuilder<T>.Done : T;
Begin
Result := FOwner;
Free;
End;

{ TNeoPanelKindBuilder<T> }

Constructor TNeoPanelKindBuilder<T>.Create(aOwner : T);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoPanelKindBuilder<T>.Pick(Const aKind : TNeoPanelKind) : T;
Begin
FOwner.SetPanelKind(aKind);
Result := FOwner;
Free;
End;

Function TNeoPanelKindBuilder<T>.Main : T;
Begin
Result := Pick(TNeoPanelKind.Main);
End;

Function TNeoPanelKindBuilder<T>.Primary : T;
Begin
Result := Pick(TNeoPanelKind.Primary);
End;

Function TNeoPanelKindBuilder<T>.Secondary : T;
Begin
Result := Pick(TNeoPanelKind.Secondary);
End;

Function TNeoPanelKindBuilder<T>.Accent : T;
Begin
Result := Pick(TNeoPanelKind.Accent);
End;

Function TNeoThemeDefBuilder<T>.Done : T;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoStrokeCapBuilder<T> }
{ ============================================================================ }

Constructor TNeoStrokeCapBuilder<T>.Create(aBuilder : TNeoBackgroundBuilder<T>);
Begin
Inherited Create;
FBuilder := aBuilder;
End;

Function TNeoStrokeCapBuilder<T>.Flat : TNeoBackgroundBuilder<T>;
Begin
FBuilder.FOwner.GetBorderStroke.Cap := TNeoStrokeCap.scFlat;
FBuilder.FOwner.FBdStyle := TBrushKind.Solid;
FBuilder.FOwner.MarkDirty;
Result := FBuilder;
End;

Function TNeoStrokeCapBuilder<T>.Round : TNeoBackgroundBuilder<T>;
Begin
FBuilder.FOwner.GetBorderStroke.Cap := TNeoStrokeCap.scRound;
FBuilder.FOwner.FBdStyle := TBrushKind.Solid;
FBuilder.FOwner.MarkDirty;
Result := FBuilder;
End;

Function TNeoStrokeCapBuilder<T>.Square : TNeoBackgroundBuilder<T>;
Begin
FBuilder.FOwner.GetBorderStroke.Cap := TNeoStrokeCap.scSquare;
FBuilder.FOwner.FBdStyle := TBrushKind.Solid;
FBuilder.FOwner.MarkDirty;
Result := FBuilder;
End;

{ ============================================================================ }
{ TNeoStrokeJoinBuilder<T> }
{ ============================================================================ }

Constructor TNeoStrokeJoinBuilder<T>.Create(aBuilder : TNeoBackgroundBuilder<T>);
Begin
Inherited Create;
FBuilder := aBuilder;
End;

Function TNeoStrokeJoinBuilder<T>.Miter : TNeoBackgroundBuilder<T>;
Begin
FBuilder.FOwner.GetBorderStroke.Join := TNeoStrokeJoin.sjMiter;
FBuilder.FOwner.FBdStyle := TBrushKind.Solid;
FBuilder.FOwner.MarkDirty;
Result := FBuilder;
End;

Function TNeoStrokeJoinBuilder<T>.Round : TNeoBackgroundBuilder<T>;
Begin
FBuilder.FOwner.GetBorderStroke.Join := TNeoStrokeJoin.sjRound;
FBuilder.FOwner.FBdStyle := TBrushKind.Solid;
FBuilder.FOwner.MarkDirty;
Result := FBuilder;
End;

Function TNeoStrokeJoinBuilder<T>.Bevel : TNeoBackgroundBuilder<T>;
Begin
FBuilder.FOwner.GetBorderStroke.Join := TNeoStrokeJoin.sjBevel;
FBuilder.FOwner.FBdStyle := TBrushKind.Solid;
FBuilder.FOwner.MarkDirty;
Result := FBuilder;
End;

{ ============================================================================ }
{ TNeoBackgroundBuilder<T> }
{ ============================================================================ }

Constructor TNeoBackgroundBuilder<T>.Create(aOwner : T);
Begin
Inherited Create;
FOwner       := aOwner;
FCapBuilder  := TNeoStrokeCapBuilder<T>.Create(Self);
FJoinBuilder := TNeoStrokeJoinBuilder<T>.Create(Self);
End;

Destructor TNeoBackgroundBuilder<T>.Destroy;
Begin
FCapBuilder.Free;
FJoinBuilder.Free;
Inherited Destroy;
End;

Function TNeoBackgroundBuilder<T>.Color(aV : TAlphaColor) : TNeoBackgroundBuilder<T>;
Begin
FOwner.FBgColor        := aV;
FOwner.FLockFill       := True;
FOwner.FBgShaderDirty  := True;
FOwner.FBuffer         := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.Opacity(aV : Single) : TNeoBackgroundBuilder<T>;
Begin
FOwner.PropOpacity := aV;
FOwner.FBuffer     := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.Radius(aV : Single) : TNeoBackgroundBuilder<T>;
Begin
FOwner.FBgRadiusTL := aV;
FOwner.FBgRadiusTR := aV;
FOwner.FBgRadiusBR := aV;
FOwner.FBgRadiusBL := aV;
FOwner.FLockRadius := True;
FOwner.OnRadiusChanged;
FOwner.FBuffer     := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.Radius(aTL, aTR, aBR, aBL : Single) : TNeoBackgroundBuilder<T>;
Begin
FOwner.FBgRadiusTL := aTL;
FOwner.FBgRadiusTR := aTR;
FOwner.FBgRadiusBR := aBR;
FOwner.FBgRadiusBL := aBL;
FOwner.FLockRadius := True;
FOwner.OnRadiusChanged;
FOwner.FBuffer     := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.Radius(Const aRadius : TNeoRadius) : TNeoBackgroundBuilder<T>;
Begin
Result := Radius(aRadius.TopLeft, aRadius.TopRight, aRadius.BottomRight, aRadius.BottomLeft);
End;

Function TNeoBackgroundBuilder<T>.Rounded(aValue : Boolean = True) : TNeoBackgroundBuilder<T>;
Begin
FOwner.FIsRounded := aValue;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.GradientLinear(aC1, aC2 : TAlphaColor; aAngle : Single) : TNeoBackgroundBuilder<T>;
Var
   LGrad : TNeoCoreGradient;
   LRad  : Single;
Begin
LGrad      := FOwner.GetFillGradient;
LGrad.Kind := TNeoGradientKind.gkLinear;
LGrad.ClearStops;
LGrad.AddStop(0.0, aC1);
LGrad.AddStop(1.0, aC2);
LRad := DegToRad(aAngle);
LGrad.StartPoint := PointF(0.5 - 0.5 * Cos(LRad), 0.5 - 0.5 * Sin(LRad));
LGrad.EndPoint   := PointF(0.5 + 0.5 * Cos(LRad), 0.5 + 0.5 * Sin(LRad));
FOwner.FLockFill      := True;
FOwner.FBgShaderDirty := True;
If Not FOwner.InStamp Then
   FOwner.FBuffer := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.GradientRadial(aC1, aC2 : TAlphaColor; aCX, aCY : Single) : TNeoBackgroundBuilder<T>;
Begin
FOwner.SetRadialGradient(aC1, aC2, aCX, aCY);
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.BorderColor(aV : TAlphaColor) : TNeoBackgroundBuilder<T>;
Begin
FOwner.FBdColor := aV;
FOwner.FLockBorderColor := True;
If FOwner.FBdStyle = TBrushKind.None Then
   FOwner.FBdStyle := TBrushKind.Solid;
FOwner.FBuffer     := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.Thickness(aV : Single) : TNeoBackgroundBuilder<T>;
Begin
FOwner.FBdWidth := aV;
FOwner.FLockBorderWidth := True;
If aV <= 0 Then
   FOwner.FBdStyle := TBrushKind.None
Else If FOwner.FBdStyle = TBrushKind.None Then
   FOwner.FBdStyle := TBrushKind.Solid;
FOwner.FBuffer     := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.BorderSize(aV : Single) : TNeoBackgroundBuilder<T>;
Begin
Result := Thickness(aV);
End;

Function TNeoBackgroundBuilder<T>.Dashed(aGap : Single) : TNeoBackgroundBuilder<T>;
Var
   LStroke : TNeoCoreStroke;
Begin
LStroke := FOwner.GetBorderStroke;
LStroke.SetDash([aGap, aGap], 0);
FOwner.FBdStyle := TBrushKind.Solid;
FOwner.FBuffer  := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.Dashed(Const aIntervals : TArray<Single>; aOffset : Single) : TNeoBackgroundBuilder<T>;
Var
   LStroke : TNeoCoreStroke;
Begin
LStroke := FOwner.GetBorderStroke;
LStroke.SetDash(aIntervals, aOffset);
FOwner.FBdStyle := TBrushKind.Solid;
FOwner.FBuffer  := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.Dotted : TNeoBackgroundBuilder<T>;
Begin
Result := Dashed(2);
End;

Function TNeoBackgroundBuilder<T>.Solid : TNeoBackgroundBuilder<T>;
Var
   LStroke : TNeoCoreStroke;
Begin
LStroke := FOwner.GetBorderStroke;
LStroke.ClearDash;
FOwner.FBuffer := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.BorderNone : TNeoBackgroundBuilder<T>;
Begin
FOwner.FBdStyle          := TBrushKind.None;
FOwner.FBdWidth          := 0;
FOwner.FLockBorderColor  := True;
FOwner.FLockBorderWidth  := True;
FOwner.FBuffer           := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.Cap : TNeoStrokeCapBuilder<T>;
Begin
Result := FCapBuilder;
End;

Function TNeoBackgroundBuilder<T>.Join : TNeoStrokeJoinBuilder<T>;
Begin
Result := FJoinBuilder;
End;

Function TNeoBackgroundBuilder<T>.Elevation(aV : Single) : TNeoBackgroundBuilder<T>;
Begin
FOwner.ApplyCustomElevation(aV);
FOwner.FLockShadow := True;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.None : TNeoBackgroundBuilder<T>;
Begin
FOwner.FBgColor            := TAlphaColors.Null;
FOwner.FBdStyle            := TBrushKind.None;
FOwner.FBdWidth            := 0;
FOwner.FLockFill           := True;
FOwner.FLockBorderColor    := True;
FOwner.FLockBorderWidth    := True;
FOwner.FBgShaderDirty      := True;
FOwner.FBuffer             := Nil;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoBackgroundBuilder<T>.Done : T;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoShadowBuilder<T> }
{ ============================================================================ }

Constructor TNeoShadowBuilder<T>.Create(aOwner : T);
Begin
Inherited Create;
FOwner      := aOwner;
FCurrentIdx := 0;
If Length(FOwner.FShadows) = 0 Then
   Begin
   SetLength(FOwner.FShadows, 1);
   FOwner.FShadows[0].Color   := $55000000;
   FOwner.FShadows[0].Blur    := 8;
   FOwner.FShadows[0].OffsetX := 0;
   FOwner.FShadows[0].OffsetY := 4;
   FOwner.FShadows[0].Spread  := 0;
   FOwner.FShadows[0].Inner   := False;
   End;
End;

Function TNeoShadowBuilder<T>.CurrentShadow : TNeoShadow;
Begin
Result := FOwner.FShadows[FCurrentIdx];
End;

Procedure TNeoShadowBuilder<T>.SaveCurrent(Const aShadow : TNeoShadow);
Begin
FOwner.FShadows[FCurrentIdx] := aShadow;
FOwner.FLockShadow           := True;
FOwner.FBuffer               := Nil;
FOwner.MarkDirty;
End;

Function TNeoShadowBuilder<T>.Color(aV : TAlphaColor) : TNeoShadowBuilder<T>;
Var LS : TNeoShadow;
Begin
LS       := CurrentShadow;
LS.Color := aV;
SaveCurrent(LS);
Result := Self;
End;

Function TNeoShadowBuilder<T>.Opacity(aV : Single) : TNeoShadowBuilder<T>;
Var LS : TNeoShadow;
Begin
LS       := CurrentShadow;
TAlphaColorRec(LS.Color).A := Round(aV * 255);
SaveCurrent(LS);
Result := Self;
End;

Function TNeoShadowBuilder<T>.Blur(aV : Single) : TNeoShadowBuilder<T>;
Var LS : TNeoShadow;
Begin
LS      := CurrentShadow;
LS.Blur := aV;
SaveCurrent(LS);
Result := Self;
End;

Function TNeoShadowBuilder<T>.OffsetX(aV : Single) : TNeoShadowBuilder<T>;
Var LS : TNeoShadow;
Begin
LS         := CurrentShadow;
LS.OffsetX := aV;
SaveCurrent(LS);
Result := Self;
End;

Function TNeoShadowBuilder<T>.OffsetY(aV : Single) : TNeoShadowBuilder<T>;
Var LS : TNeoShadow;
Begin
LS         := CurrentShadow;
LS.OffsetY := aV;
SaveCurrent(LS);
Result := Self;
End;

Function TNeoShadowBuilder<T>.Offset(aX, aY : Single) : TNeoShadowBuilder<T>;
Var LS : TNeoShadow;
Begin
LS         := CurrentShadow;
LS.OffsetX := aX;
LS.OffsetY := aY;
SaveCurrent(LS);
Result := Self;
End;

Function TNeoShadowBuilder<T>.Spread(aV : Single) : TNeoShadowBuilder<T>;
Var LS : TNeoShadow;
Begin
LS        := CurrentShadow;
LS.Spread := aV;
SaveCurrent(LS);
Result := Self;
End;

Function TNeoShadowBuilder<T>.Inner : TNeoShadowBuilder<T>;
Var LS : TNeoShadow;
Begin
LS       := CurrentShadow;
LS.Inner := True;
SaveCurrent(LS);
Result := Self;
End;

Function TNeoShadowBuilder<T>.Next : TNeoShadowBuilder<T>;
Var
   LNew : TNeoShadow;
Begin
SetLength(FOwner.FShadows, Length(FOwner.FShadows) + 1);
LNew.Color   := $55000000;
LNew.Blur    := 8;
LNew.OffsetX := 0;
LNew.OffsetY := 4;
LNew.Spread  := 0;
LNew.Inner   := False;
FCurrentIdx  := High(FOwner.FShadows);
FOwner.FShadows[FCurrentIdx] := LNew;
Result := Self;
End;

Function TNeoShadowBuilder<T>.Clear : TNeoShadowBuilder<T>;
Var
   LEmpty : TNeoShadow;
Begin
// Reinicia com 1 slot zerado — métodos subsequentes (Color, Blur etc.) podem escrever direto
LEmpty.Color   := TAlphaColors.Null;
LEmpty.Blur    := 0;
LEmpty.OffsetX := 0;
LEmpty.OffsetY := 0;
LEmpty.Spread  := 0;
LEmpty.Inner   := False;
SetLength(FOwner.FShadows, 1);
FOwner.FShadows[0] := LEmpty;
FOwner.FLockShadow := True;
FCurrentIdx        := 0;
FOwner.MarkDirty;
Result := Self;
End;

Function TNeoShadowBuilder<T>.Done : T;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoTransformBuilder<T> }
{ ============================================================================ }

Constructor TNeoTransformBuilder<T>.Create(aOwner : T);
Begin
Inherited Create;
FOwner  := aOwner;
FMatrix := FOwner.FTransform;
FPivotX := 0.5;
FPivotY := 0.5;
End;

Function TNeoTransformBuilder<T>.RotateZ(aAngle : Single) : TNeoTransformBuilder<T>;
Var
   LPivotX : Single;
   LPivotY : Single;
Begin
LPivotX := FOwner.PropWidth  * FPivotX;
LPivotY := FOwner.PropHeight * FPivotY;
FMatrix := FMatrix
   * TMatrix.CreateTranslation(-LPivotX, -LPivotY)
   * TMatrix.CreateRotation(DegToRad(aAngle))
   * TMatrix.CreateTranslation( LPivotX,  LPivotY);
Result := Self;
End;

Function TNeoTransformBuilder<T>.Pivot(aX, aY : Single) : TNeoTransformBuilder<T>;
Begin
FPivotX := aX;
FPivotY := aY;
Result  := Self;
End;

Function TNeoTransformBuilder<T>.ScaleX(aV : Single) : TNeoTransformBuilder<T>;
Var
   LPivotX : Single;
   LPivotY : Single;
Begin
LPivotX := FOwner.PropWidth  * FPivotX;
LPivotY := FOwner.PropHeight * FPivotY;
FMatrix := FMatrix
   * TMatrix.CreateTranslation(-LPivotX, -LPivotY)
   * TMatrix.CreateScaling(aV, 1)
   * TMatrix.CreateTranslation( LPivotX,  LPivotY);
Result := Self;
End;

Function TNeoTransformBuilder<T>.ScaleY(aV : Single) : TNeoTransformBuilder<T>;
Var
   LPivotX : Single;
   LPivotY : Single;
Begin
LPivotX := FOwner.PropWidth  * FPivotX;
LPivotY := FOwner.PropHeight * FPivotY;
FMatrix := FMatrix
   * TMatrix.CreateTranslation(-LPivotX, -LPivotY)
   * TMatrix.CreateScaling(1, aV)
   * TMatrix.CreateTranslation( LPivotX,  LPivotY);
Result := Self;
End;

Function TNeoTransformBuilder<T>.Scale(aV : Single) : TNeoTransformBuilder<T>;
Var
   LPivotX : Single;
   LPivotY : Single;
Begin
LPivotX := FOwner.PropWidth  * FPivotX;
LPivotY := FOwner.PropHeight * FPivotY;
FMatrix := FMatrix
   * TMatrix.CreateTranslation(-LPivotX, -LPivotY)
   * TMatrix.CreateScaling(aV, aV)
   * TMatrix.CreateTranslation( LPivotX,  LPivotY);
Result := Self;
End;

Function TNeoTransformBuilder<T>.TranslateX(aV : Single) : TNeoTransformBuilder<T>;
Begin
FMatrix := FMatrix * TMatrix.CreateTranslation(aV, 0);
Result  := Self;
End;

Function TNeoTransformBuilder<T>.TranslateY(aV : Single) : TNeoTransformBuilder<T>;
Begin
FMatrix := FMatrix * TMatrix.CreateTranslation(0, aV);
Result  := Self;
End;

Function TNeoTransformBuilder<T>.OffsetX(aV : Single) : TNeoTransformBuilder<T>;
Begin
Result := TranslateX(aV);
End;

Function TNeoTransformBuilder<T>.OffsetY(aV : Single) : TNeoTransformBuilder<T>;
Begin
Result := TranslateY(aV);
End;

Function TNeoTransformBuilder<T>.Offset(aX, aY : Single) : TNeoTransformBuilder<T>;
Begin
FMatrix := FMatrix * TMatrix.CreateTranslation(aX, aY);
Result  := Self;
End;

Function TNeoTransformBuilder<T>.Reset : TNeoTransformBuilder<T>;
Begin
FMatrix := TMatrix.Identity;
Result  := Self;
End;

Function TNeoCoreShape.Bg(aColor : TAlphaColor) : TNeoCoreShape;
Begin
SetPropBgColor(aColor);
Result := Self;
End;

Function TNeoTransformBuilder<T>.Done : T;
Begin
FOwner.FTransform := FMatrix;
Result := FOwner;
Free;
End;

Function TNeoCoreShape.BorderSize(Const aV : Single) : TNeoCoreShape;
Begin
FBdWidth := aV;
If aV > 0 Then
   FBdStyle := TBrushKind.Solid
Else
   FBdStyle := TBrushKind.None;
FLockBorderWidth := True;
ApplyTheme;
Result := Self;
End;

Function TNeoCoreShape.Radius(Const aV : Single) : TNeoCoreShape;
Begin
Background.Radius(aV).Done;
Result := Self;
End;

Function TNeoCoreShape.Radius(aTL, aTR, aBR, aBL: Single): TNeoCoreShape;
Begin
Background.Radius(aTL, aTR, aBR, aBL).Done;
Result := Self;
End;

Function TNeoCoreShape.Radius(Const aRadius : TNeoRadius) : TNeoCoreShape;
Begin
Background.Radius(aRadius.TopLeft, aRadius.TopRight, aRadius.BottomRight, aRadius.BottomLeft).Done;
Result := Self;
End;

Function TNeoCoreShape.UseTheme(aV : Boolean) : TNeoCoreShape;
Begin
FUseTheme           := aV;
FUseThemeColors     := aV;
FUseThemeBackground := aV;
FUseThemeBorder     := aV;
FUseThemeShadows    := aV;
If (Not aV) And (Not FLockShadow) Then
   Begin
   SetLength(FShadows, 0);
   FElevation       := TNeoElevation.evNone;
   FCustomElevation := 0;
   End;
ApplyTheme;
Result := Self;
End;

Function TNeoCoreShape.UseThemeColors(aV : Boolean) : TNeoCoreShape;
Begin
SetPropUseThemeColors(aV);
Result := Self;
End;

function TNeoCoreShape.UseThemeBackground(aV: Boolean): TNeoCoreShape;
begin
SetPropUseThemeBackground(aV);
Result := Self;
end;

Function TNeoCoreShape.UseThemeBorder(aV : Boolean) : TNeoCoreShape;
Begin
SetPropUseThemeBorder(aV);
Result := Self;
End;

Function TNeoCoreShape.UseThemeShadows(aV : Boolean) : TNeoCoreShape;
Begin
SetPropUseThemeShadows(aV);
Result := Self;
End;

Procedure TNeoCoreShape.SetPropUseThemeColors(Const aValue : Boolean);
Begin
If FUseThemeColors <> aValue Then
   Begin
   FUseThemeColors := aValue;
   ApplyTheme;
   End;
End;

procedure TNeoCoreShape.SetPropUseThemeBackground(const aValue: Boolean);
begin
If FUseThemeBackground <> aValue Then
   Begin
   FUseThemeBackground := aValue;
   If aValue Then
      FLockFill := False;
   ApplyTheme;
   End;
end;

Procedure TNeoCoreShape.SetPropUseThemeBorder(Const aValue : Boolean);
Begin
If FUseThemeBorder <> aValue Then
   Begin
   FUseThemeBorder := aValue;
   If aValue Then
      Begin
      FLockBorderColor := False;
      FLockBorderWidth := False;
      End;
   ApplyTheme;
   End;
End;

Procedure TNeoCoreShape.SetPropUseThemeShadows(Const aValue : Boolean);
Begin
If FUseThemeShadows <> aValue Then
   Begin
   FUseThemeShadows := aValue;
   If (Not aValue) And (Not FLockShadow) Then
      Begin
      SetLength(FShadows, 0);
      FElevation       := TNeoElevation.evNone;
      FCustomElevation := 0;
      End;
   FBuffer          := Nil;
   ApplyTheme;
   End;
End;

{ ============================================================================ }
{ TNeoCoreShape }
{ ============================================================================ }

Procedure TNeoCoreShape.RenderViewChanged(const aInView : Boolean);
Begin
If aInView Then
   Begin
   If Assigned(FOnRenderStart) Then FOnRenderStart();
   End
Else If Assigned(FOnRenderStop) Then
   FOnRenderStop();
End;

Constructor TNeoCoreShape.Create;
Begin
Inherited Create;
FRole            := TNeoRole.nrPrimary;
FPanelSlot       := TNeoPanelKind.Primary;
FBgColor         := TAlphaColors.Null;
FLockFill        := False;
FLockBorderColor := False;
FLockBorderWidth := False;
FLockShadow      := False;
FBgOpacity       := 1.0;
FBgGradient      := Nil;
FBgShader        := Nil;
FBgShaderDirty   := False;
FElevation       := TNeoElevation.evNone;
FCustomElevation := 0;
FBdColor         := TAlphaColors.Black;
FBdWidth         := 1.0;
FBdStyle         := TBrushKind.None;
FBdStroke        := Nil;
FShadows         := Nil;
FTransform       := TMatrix.Identity;
FClipToShape     := False;
FBuffer          := Nil;
FUseTheme        := True;
FUseThemeColors  := True;
FUseThemeBackground := True;
FUseThemeBorder  := True;
FUseThemeShadows := True;
FAllowPressed    := False;
FStylePressed    := False;
FPressTarget     := Nil;
TNeoMessageBus.Current.Subscribe('THEME_CHANGED', Self,
   Procedure(aMessage : INeoMessage)
   Begin
   If (Not FIsApplyingTheme) And FUseTheme Then ApplyTheme;
   End);
End;

Destructor TNeoCoreShape.Destroy;
Begin
FreeAndNil(FPressTarget);
TNeoMessageBus.Current.Unsubscribe(Self);
FreeAndNil(FBgGradient);
FreeAndNil(FBdStroke);
FBgShader := Nil;
FBuffer       := Nil;
FShadowBuffer := Nil;
Inherited;
End;

Procedure TNeoCoreShape.SetRadialGradient(Const aC1, aC2 : TAlphaColor; Const aCX, aCY : Single);
Var
   LGrad : TNeoCoreGradient;
Begin
LGrad        := GetFillGradient;
LGrad.Kind   := TNeoGradientKind.gkRadial;
LGrad.Center := PointF(aCX, aCY);
LGrad.ClearStops;
LGrad.AddStop(0.0, aC1);
LGrad.AddStop(1.0, aC2);
FLockFill      := True;
FBgShaderDirty := True;
If Not InStamp Then
   FBuffer := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.MarkDirty;
Begin
FIsDirty := True;
If Not InStamp Then
   Begin
   FBuffer       := Nil;
   FShadowBuffer := Nil;
   InvalidateControl;
   End;
End;

Procedure TNeoCoreShape.SetPropOpacity(Const aValue : Single);
Begin
If PropOpacity <> aValue Then
   Begin
   Inherited SetPropOpacity(aValue);
   End;
End;

Procedure TNeoCoreShape.GradientChanged(aSender : TObject);
Begin
FBgShaderDirty := True;
FBgShader      := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.StrokeChanged(aSender : TObject);
Begin
MarkDirty;
End;

Function TNeoCoreShape.GetFillGradient : TNeoCoreGradient;
Begin
If FBgGradient = Nil Then
   Begin
   FBgGradient           := TNeoCoreGradient.Create;
   FBgGradient.OnChanged := GradientChanged;
   FBgShaderDirty        := True;
   End;
Result := FBgGradient;
End;

Function TNeoCoreShape.GetBorderStroke : TNeoCoreStroke;
Begin
If FBdStroke = Nil Then
   Begin
   FBdStroke           := TNeoCoreStroke.Create;
   FBdStroke.OnChanged := StrokeChanged;
   End;
Result := FBdStroke;
End;

Function TNeoCoreShape.FillGradient : TNeoCoreGradient;
Begin
Result := GetFillGradient;
End;

Function TNeoCoreShape.BorderStroke : TNeoCoreStroke;
Begin
Result := GetBorderStroke;
End;

Function TNeoCoreShape.HasTransform : Boolean;
Begin
Result := (FTransform.M11 <> 1) Or (FTransform.M22 <> 1) Or
          (FTransform.M12 <> 0) Or (FTransform.M21 <> 0) Or
          (FTransform.M31 <> 0) Or (FTransform.M32 <> 0);
End;

Procedure TNeoCoreShape.Resize;
Begin
Inherited;
If FIsRounded Then
   SetPropCornerRadius(PropHeight * 0.5);
FBuffer        := Nil;
FShadowBuffer  := Nil;
FBgShader      := Nil;
FBgShaderDirty := (FBgGradient <> Nil);
End;

Procedure TNeoCoreShape.DoEnabledChanged;
Begin
Inherited DoEnabledChanged;
If Not PropEnabled Then
   SetStylePressed(False);
If FUseTheme Then
   ApplyTheme;
End;

Procedure TNeoCoreShape.SetStylePressed(Const aValue : Boolean);
Begin
If FStylePressed = aValue Then Exit;
FStylePressed := aValue;
FBuffer       := Nil;
MarkDirty;
End;

Constructor TNeoShapePressTarget.Create(aShape : TNeoCoreShape);
Begin
Inherited Create;
FShape := aShape;
End;

Function TNeoShapePressTarget.IsTransparentContent : Boolean;
Begin
Result := True;
End;

Function TNeoShapePressTarget.TouchControl : TNeoTouchControl;
Begin
Result := TNeoTouchControl.tcManual;
End;

Procedure TNeoShapePressTarget.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
Begin
If (FShape = Nil) Or FShape.IsDestroying Or (Not FShape.PropEnabled) Then
   Begin
   If FShape <> Nil Then
      FShape.SetStylePressed(False);
   Exit;
   End;
Case aType Of
   TNeoTouchType.ttDown:
      FShape.SetStylePressed(True);
   TNeoTouchType.ttMove:
      FShape.SetStylePressed((aX >= 0) And (aY >= 0) And (aX <= PropWidth) And (aY <= PropHeight));
   TNeoTouchType.ttUp, TNeoTouchType.ttLeave, TNeoTouchType.ttCancel:
      FShape.SetStylePressed(False);
   End;
End;

Function TNeoCoreShape.AllowPressed(Const aValue : Boolean) : TNeoCoreShape;
Begin
FAllowPressed := aValue;
If aValue Then
   Begin
   If FPressTarget = Nil Then
      Begin
      FPressTarget           := TNeoShapePressTarget.Create(Self);
      FPressTarget.PropAlign := TNeoAlign.Contents;
      AddChild(FPressTarget);
      PlaceChildBehind(FPressTarget);
      End;
   End
Else
   Begin
   SetStylePressed(False);
   FreeAndNil(FPressTarget);
   End;
Result := Self;
End;

Function TNeoCoreShape.RequiresBuffer : Boolean;
Begin
Result := False;
End;

Procedure TNeoCoreShape.RebuildBuffer(Const aCanvas : ISkCanvas);
Begin
{ Sobrescrever nos descendentes para construir o conteúdo do buffer }
End;

Procedure TNeoCoreShape.PaintOuterShadow(Const aCanvas : ISkCanvas);
Begin
{ Sobrescrever nos descendentes para pintar somente sombras externas (Passe 1) }
End;

Procedure TNeoCoreShape.PaintShadow(Const aCanvas : ISkCanvas);
Var
   LBounds : TRectF;
Begin
If Not PropVisible Then Exit;
If Not FShouldPaint Then Exit;
If (PropWidth <= 0) Or (PropHeight <= 0) Or (PropOpacity <= 0) Then Exit;
If (GetRenderContext <> Nil) And (PropLayer <> GetRenderContext.CurrentLayerFilter) Then Exit;

aCanvas.Save;
Try
   ApplyVisualTransform(aCanvas);
   If HasTransform Then
      aCanvas.Concat(FTransform);
   If PropOpacity < 0.999 Then
      Begin
      FOpacityPaint.AlphaF := PropOpacity;
      LBounds := TRectF.Create(-100, -100, PropWidth + 100, PropHeight + 100);
      aCanvas.SaveLayer(LBounds, FOpacityPaint);
      Try
         PaintOuterShadow(aCanvas);
      Finally
         aCanvas.Restore;
         End;
      End
   Else
      PaintOuterShadow(aCanvas);
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoCoreShape.PaintBackGround(Const aCanvas : ISkCanvas);
Begin
{ Sobrescrever nos descendentes para pintar a camada do fundo }
End;

Procedure TNeoCoreShape.PaintMidground(Const aCanvas : ISkCanvas);
Begin
{ Sobrescrever nos descendentes para pintar a camada intermediária }
End;

Procedure TNeoCoreShape.PaintForeground(Const aCanvas : ISkCanvas);
Begin
{ Sobrescrever nos descendentes para pintar a camada do topo }
End;

Function TNeoCoreShape.NeedsNativeBackgroundHole : Boolean;
Begin
Result := False;
End;

Function TNeoCoreShape.GetNativeHoleCorners : TNeoNativeHoleCorners;
Begin
Result.TopLeft     := FBgRadiusTL;
Result.TopRight    := FBgRadiusTR;
Result.BottomRight := FBgRadiusBR;
Result.BottomLeft  := FBgRadiusBL;
End;

Procedure TNeoCoreShape.PunchNativeBackgroundHole(Const aCanvas : ISkCanvas);
Begin
{ Windows incluso: HWND nativo (vídeo/edit) precisa do Clear no overlay Skia. }
If NeedsNativeBackgroundHole and (PropWidth > 0) and (PropHeight > 0) then
   NeoPunchNativeHole(aCanvas, TRectF.Create(0, 0, PropWidth, PropHeight), GetNativeHoleCorners);
End;

Procedure TNeoCoreShape.Paint(Const aCanvas : ISkCanvas);
Var
   LNeedsDraw     : Boolean;
   LHasOpacity    : Boolean;
   LHasHole       : Boolean;
   LBounds        : TRectF;
Begin
If Not PropVisible Then Exit;
If Not FShouldPaint Then Exit;

TNeoCoreControl.NotePaintCall;

If (GetRenderContext <> Nil) And (PropLayer <> GetRenderContext.CurrentLayerFilter) Then
   Begin
   If Not PaintsOwnChildren Then
      PaintChildren(aCanvas);
   Exit;
   End;

LNeedsDraw := (PropWidth > 0) And (PropHeight > 0) And (PropOpacity > 0);

If LNeedsDraw Then
   Begin
   FUseBuffer := RequiresBuffer;

   If (Not FUseBuffer) And (FBuffer <> Nil) Then
      FBuffer := Nil;

   If (FBuffer <> Nil) And (FBufferWithoutOuterShadow <> FExternalShadowHandled) Then
      FBuffer := Nil;

   { Buffer de sombra/gradiente so invalida via MarkDirty (FBuffer:=Nil).
     Nao amarrar a FIsDirty — dirty de filho (scroll interno) nao deve
     RebuildBuffer com DropShadow a cada frame. }
   If FUseBuffer And (FBuffer = Nil) Then
      RebuildBuffer(aCanvas);

   LHasOpacity := PropOpacity < 0.999;
   LHasHole    := NeedsNativeBackgroundHole;

   aCanvas.Save;
   Try
      ApplyVisualTransform(aCanvas);
      If HasTransform Then
         aCanvas.Concat(FTransform);

      If LHasOpacity And (Not LHasHole) Then
         Begin
         { Sem furo nativo: 1 único SaveLayer para todo o controle (evita 3 FBOs em GPU mobile) }
         FOpacityPaint.AlphaF := PropOpacity;
         If HasVisualTransform Then
            LBounds := TRectF.Create(-PropWidth, -PropHeight, PropWidth * 2, PropHeight * 2)
         Else
            LBounds := TRectF.Create(-100, -100, PropWidth + 100, PropHeight + 100);
         aCanvas.SaveLayer(LBounds, FOpacityPaint);
         Try
            PaintBackground(aCanvas);
            PaintMidground (aCanvas);
            PaintForeground(aCanvas);

            If FClipToShape Then
               Begin
               EnsureClipChildrenPath;
               aCanvas.Save;
               aCanvas.ClipPath(FClipChildrenPath, TSkClipOp.Intersect, True);
               End;
            Try
               If Not PaintsOwnChildren Then
                  PaintChildren(aCanvas);
            Finally
               If FClipToShape Then
                  aCanvas.Restore;
               End;
         Finally
            aCanvas.Restore;
            End;
         End
      Else
         Begin
         If LHasOpacity Then
            Begin
            FOpacityPaint.AlphaF := PropOpacity;
            If HasVisualTransform Then
               LBounds := TRectF.Create(-PropWidth, -PropHeight, PropWidth * 2, PropHeight * 2)
            Else
               LBounds := TRectF.Create(-100, -100, PropWidth + 100, PropHeight + 100);
            aCanvas.SaveLayer(LBounds, FOpacityPaint);
            End;

         Try
            PaintBackground(aCanvas);
            PaintMidground (aCanvas);
         Finally
            If LHasOpacity Then
               aCanvas.Restore;
            End;

         { Clear fora do SaveLayer (opaco) — SkBlendMode.Clear não atravessa layer alpha.
           IMPORTANTE: depois do Background/Midground e ANTES do Foreground/Children. }
         If LHasHole Then
            PunchNativeBackgroundHole(aCanvas);

         If LHasOpacity Then
            Begin
            FOpacityPaint.AlphaF := PropOpacity;
            LBounds       := TRectF.Create(-100, -100, PropWidth + 100, PropHeight + 100);
            aCanvas.SaveLayer(LBounds, FOpacityPaint);
            End;
         Try
            PaintForeground(aCanvas);
         Finally
            If LHasOpacity Then
               aCanvas.Restore;
            End;

         { Gerenciamento de Clipping de Forma para os Filhos (usa cache FClipChildrenPath) }
         If FClipToShape Then
            Begin
            EnsureClipChildrenPath;
            aCanvas.Save;
            aCanvas.ClipPath(FClipChildrenPath, TSkClipOp.Intersect, True);
            End;

         { Filhos numa layer própria, depois do Punch. }
         If LHasOpacity Then
            Begin
            FOpacityPaint.AlphaF := PropOpacity;
            LBounds       := TRectF.Create(-100, -100, PropWidth + 100, PropHeight + 100);
            aCanvas.SaveLayer(LBounds, FOpacityPaint);
            End;
         Try
            If Not PaintsOwnChildren Then
               PaintChildren(aCanvas);
         Finally
            If LHasOpacity Then
               aCanvas.Restore;
            If FClipToShape Then
               aCanvas.Restore;
            End;
         End;
   Finally
      aCanvas.Restore;
      End;
   End;

FIsDirty := False;
End;
 
Procedure TNeoCoreShape.PaintImage(Const aCanvas : ISkCanvas);
Var
   LBounds : TRectF;
Begin
If FNeedAlign      Then DoAlign;

If PropOpacity < 0.999 Then
   Begin
   FOpacityPaint.AlphaF := PropOpacity;
   If HasVisualTransform Then
      LBounds := TRectF.Create(-PropWidth, -PropHeight, PropWidth * 2, PropHeight * 2)
   Else
      LBounds := TRectF.Create(-100, -100, PropWidth + 100, PropHeight + 100);
   aCanvas.SaveLayer(LBounds, FOpacityPaint);
   End
Else
   aCanvas.Save;
 
Try
   ApplyVisualTransform(aCanvas);
   If HasTransform Then
      aCanvas.Concat(FTransform);
 
   PaintBackground(aCanvas);
   PaintMidground (aCanvas);
   PaintForeground(aCanvas);
 
   { Gerenciamento de Clipping de Forma para os Filhos }
   If FClipToShape Then
      Begin
      EnsureClipChildrenPath;
      aCanvas.Save;
      aCanvas.ClipPath(FClipChildrenPath, TSkClipOp.Intersect, True);
      End;
 
   Try
      PaintImageChildren(aCanvas);
   Finally
      If FClipToShape Then
         aCanvas.Restore;
      End;
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoCoreShape.IsTransparentContent : Boolean;
Begin
{ Fundo alpha 0 = não bloqueia toque nos controles atrás (oclusão) }
Result := TAlphaColorRec(FBgColor).A = 0;
End;

Function TNeoCoreShape.IsOpaquePaintOccluder : Boolean;
Var
   LColor : TAlphaColor;
Begin
LColor := ThemedFill;
Result := (PropOpacity >= 0.999)
          And (FBgOpacity >= 0.999)
          And (TAlphaColorRec(LColor).A = 255)
          And (FBgRadiusTL <= 0) And (FBgRadiusTR <= 0)
          And (FBgRadiusBR <= 0) And (FBgRadiusBL <= 0)
          And (Not HasVisualTransform)
          And (Not HasTransform)
          And (Not NeedsNativeBackgroundHole);
End;

{ ============================================================================ }
{ TNeoCoreShape - Builders e Setters de Compatibilidade }
{ ============================================================================ }

Procedure TNeoCoreShape.SetPropBdColor(Const aValue : TAlphaColor);
Begin
FBdColor := aValue;
FLockBorderColor := True;
FBuffer  := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.SetPropBdWidth(Const aValue : Single);
Begin
FBdWidth := aValue;
FLockBorderWidth := True;
If aValue <= 0 Then
   FBdStyle := TBrushKind.None
Else If FBdStyle = TBrushKind.None Then
   FBdStyle := TBrushKind.Solid;
FBuffer  := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.SetPropBdStyle(Const aValue : TBrushKind);
Begin
FBdStyle := aValue;
FBuffer  := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.SetPropShadowEnabled(Const aValue : Boolean);
Begin
If aValue Then
   Begin
   If Length(FShadows) = 0 Then
      Begin
      SetLength(FShadows, 1);
      FShadows[0].Color   := $55000000;
      FShadows[0].Blur    := 5;
      FShadows[0].OffsetX := 0;
      FShadows[0].OffsetY := 3;
      FShadows[0].Spread  := 0;
      FShadows[0].Inner   := False;
      End;
   End
Else
   SetLength(FShadows, 0);
FLockShadow := True;
FBuffer := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.SetPropShadowColor(Const aValue : TAlphaColor);
Begin
If Length(FShadows) = 0 Then SetPropShadowEnabled(True);
FShadows[0].Color := aValue;
FLockShadow       := True;
FBuffer := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.SetPropShadowBlur(Const aValue : Single);
Begin
If Length(FShadows) = 0 Then SetPropShadowEnabled(True);
FShadows[0].Blur := aValue;
FLockShadow      := True;
FBuffer := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.SetPropShadowOffsetX(Const aValue : Single);
Begin
If Length(FShadows) = 0 Then SetPropShadowEnabled(True);
FShadows[0].OffsetX := aValue;
FLockShadow         := True;
FBuffer := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.SetPropShadowOffsetY(Const aValue : Single);
Begin
If Length(FShadows) = 0 Then SetPropShadowEnabled(True);
FShadows[0].OffsetY := aValue;
FLockShadow         := True;
FBuffer := Nil;
MarkDirty;
End;

{ ============================================================================ }
{ TNeoCoreShape — Reintroduções dos métodos fluentes (retornam TNeoCoreShape) }
{ ============================================================================ }

Function TNeoCoreShape.Background : TNeoBackgroundBuilder<TNeoCoreShape>;
Begin
Result := TNeoBackgroundBuilder<TNeoCoreShape>.Create(Self);
End;

Function TNeoCoreShape.BorderColor(Const aV : TAlphaColor) : TNeoCoreShape;
Begin
FBdColor := aV;
FLockBorderColor := True;
If FBdStyle = TBrushKind.None Then
   FBdStyle := TBrushKind.Solid;
FBuffer := Nil;
MarkDirty;
Result := Self;
End;

Function TNeoCoreShape.Thickness(Const aV : Single) : TNeoCoreShape;
Begin
FBdWidth := aV;
FLockBorderWidth := True;
If aV <= 0 Then
   FBdStyle := TBrushKind.None
Else If FBdStyle = TBrushKind.None Then
   FBdStyle := TBrushKind.Solid;
FBuffer := Nil;
MarkDirty;
Result := Self;
End;

Function TNeoCoreShape.Elevation(Const aV : Single) : TNeoCoreShape;
Begin
ApplyCustomElevation(aV);
FLockShadow := True;
MarkDirty;
Result := Self;
End;

Function TNeoCoreShape.Shadow : TNeoShadowBuilder<TNeoCoreShape>;
Begin
Result := TNeoShadowBuilder<TNeoCoreShape>.Create(Self);
End;

Function TNeoCoreShape.Transform : TNeoTransformBuilder<TNeoCoreShape>;
Begin
Result := TNeoTransformBuilder<TNeoCoreShape>.Create(Self);
End;

Procedure TNeoCoreShape.SetPropBgColor(Const aValue : TAlphaColor);
Begin
FBgColor       := aValue;
FBgGradient    := Nil;
FBgShader      := Nil;
FBgShaderDirty := False;
FUseThemeBackground := False;
FLockFill           := True;
FBuffer        := Nil;
MarkDirty;
ApplyTheme;
End;

Procedure TNeoCoreShape.ApplyTheme;
Var
   LLockFill        : Boolean;
   LLockBorderColor : Boolean;
   LLockBorderWidth : Boolean;
   LLockShadow      : Boolean;
   LLockRadius      : Boolean;
   LBgColor         : TAlphaColor;
   LUseThemeBg      : Boolean;
   LBdColor         : TAlphaColor;
   LBdWidth         : Single;
   LBdStyle         : TBrushKind;
   LRadiusTL        : Single;
   LRadiusTR        : Single;
   LRadiusBR        : Single;
   LRadiusBL        : Single;
   LShadows         : TArray<TNeoShadow>;
Begin
If FIsApplyingTheme Then Exit;
FIsApplyingTheme := True;
Try
   If FUseThemeColors Then
      Begin
      { O que o programador travou volta depois das duas passadas.
        Trava ligada no meio não sobrescreve a escolha manual. }
      LLockFill        := FLockFill;
      LLockBorderColor := FLockBorderColor;
      LLockBorderWidth := FLockBorderWidth;
      LLockShadow      := FLockShadow;
      LLockRadius      := FLockRadius;
      LBgColor         := FBgColor;
      LUseThemeBg      := FUseThemeBackground;
      LBdColor         := FBdColor;
      LBdWidth         := FBdWidth;
      LBdStyle         := FBdStyle;
      LRadiusTL        := FBgRadiusTL;
      LRadiusTR        := FBgRadiusTR;
      LRadiusBR        := FBgRadiusBR;
      LRadiusBL        := FBgRadiusBL;
      LShadows         := Copy(FShadows);

      ApplyDefaultColors;

      If FUseTheme Then
         ApplyThemeColors;

      If LLockFill Then
         Begin
         FBgColor            := LBgColor;
         FUseThemeBackground := LUseThemeBg;
         End;
      FLockFill := LLockFill;

      If LLockBorderColor Then
         FBdColor := LBdColor;
      FLockBorderColor := LLockBorderColor;

      If LLockBorderWidth Then
         Begin
         FBdWidth := LBdWidth;
         FBdStyle := LBdStyle;
         End;
      FLockBorderWidth := LLockBorderWidth;

      If LLockShadow Then
         FShadows := LShadows;
      FLockShadow := LLockShadow;

      If LLockRadius Then
         Begin
         FBgRadiusTL := LRadiusTL;
         FBgRadiusTR := LRadiusTR;
         FBgRadiusBR := LRadiusBR;
         FBgRadiusBL := LRadiusBL;
         End;
      FLockRadius := LLockRadius;
      End;
Finally
   FIsApplyingTheme := False;
   FBuffer          := Nil;
   MarkDirty;
   End;
End;

Procedure TNeoCoreShape.ApplyDefaultColors;
Begin
{ Espaço para descendentes aplicarem padrões de cores de conteúdo }
End;

Procedure TNeoCoreShape.ApplyShadowSpec(Const aShadow : TNeoShadowSpec; Const aElevation : Single);
Var
   LPoints : Integer;

   Procedure StorePoints;
   Begin
   FCustomElevation := LPoints;
   If LPoints = 0 Then
      FElevation := TNeoElevation.evNone
   Else If Abs(LPoints) = 1 Then
      FElevation := TNeoElevation.evRaised
   Else If Abs(LPoints) = 2 Then
      FElevation := TNeoElevation.evFloating
   Else
      FElevation := TNeoElevation.evCustom;
   End;

Begin
LPoints := Round(aElevation);
SetLength(FShadows, 0);

{ Neu e Clay ignoram a receita. A altura fica no número e a geometria é fixa. }
If NeoTheme.Style In [TNeoThemeStyle.tsNeumorphism, TNeoThemeStyle.tsClaymorphism] Then
   StorePoints
Else If LPoints = 0 Then
   Begin
   FElevation       := TNeoElevation.evNone;
   FCustomElevation := 0;
   End
Else If (aShadow.Color <> TAlphaColors.Null) And (aShadow.Blur > 0) Then
   Begin
   { No Flat a receita é a sombra. O número multiplica o deslocamento e o negativo o inverte. }
   SetLength(FShadows, 1);
   FShadows[0].Color   := aShadow.Color;
   FShadows[0].Blur    := aShadow.Blur;
   FShadows[0].OffsetX := aShadow.OffsetX * LPoints;
   FShadows[0].OffsetY := aShadow.OffsetY * LPoints;
   FShadows[0].Spread  := aShadow.Spread;
   FShadows[0].Inner   := aShadow.Inner;
   FElevation          := TNeoElevation.evNone;
   FCustomElevation    := LPoints;
   End
Else
   StorePoints;
FBuffer := Nil;
End;

Function TNeoCoreShape.PanelSurface : TNeoPanelSurfaceSpec;
Begin
Case FPanelSlot Of
   TNeoPanelKind.Main      : Result := NeoTheme.ActiveRole(FRole).Panels.Main;
   TNeoPanelKind.Secondary : Result := NeoTheme.ActiveRole(FRole).Panels.Secondary;
   TNeoPanelKind.Accent    : Result := NeoTheme.ActiveRole(FRole).Panels.Accent;
Else
   Result := NeoTheme.ActiveRole(FRole).Panels.Primary;
   End;
End;

Procedure TNeoCoreShape.ApplyPanelShadow(Const aSurface : TNeoPanelSurfaceSpec);
Begin
{ A elevação 0 apaga a receita. Nos outros valores o Flat multiplica o deslocamento. }
ApplyShadowSpec(aSurface.Shadow, aSurface.Background.Elevation);
End;

Procedure TNeoCoreShape.DropThemeShadow;
Begin
{ Tira a receita do painel. A elevação escolhida no controle permanece. }
If FLockShadow Or (Not FUseThemeShadows) Then Exit;
SetLength(FShadows, 0);
End;

Procedure TNeoCoreShape.ApplyThemeColors;
Var
   LPanel : TNeoPanelSurfaceSpec;
Begin
If Not FUseTheme Then Exit;

LPanel := PanelSurface;

If FUseThemeBackground And (Not FLockFill) Then
   FBgColor := LPanel.Background.Color;

If FUseThemeBorder Then
   Begin
   If Not FLockBorderColor Then
      FBdColor := LPanel.Background.BorderColor;
   If Not FLockBorderWidth Then
      Begin
      FBdWidth := LPanel.Background.Thickness;
      If FBdWidth <= 0 Then
         FBdStyle := TBrushKind.None
      Else
         FBdStyle := TBrushKind.Solid;
      End;
   End;

If FUseThemeShadows And (Not FLockShadow) Then
   ApplyPanelShadow(LPanel)
Else If (Not FUseThemeShadows) And (Not FLockShadow) Then
   Begin
   SetLength(FShadows, 0);
   FElevation       := TNeoElevation.evNone;
   FCustomElevation := 0;
   End;

If (Not FLockRadius) Then
   Begin
   If Not LPanel.Background.Corners.IsEmpty Then
      Begin
      FBgRadiusTL := LPanel.Background.Corners.TopLeft;
      FBgRadiusTR := LPanel.Background.Corners.TopRight;
      FBgRadiusBR := LPanel.Background.Corners.BottomRight;
      FBgRadiusBL := LPanel.Background.Corners.BottomLeft;
      OnRadiusChanged;
      End
   Else If LPanel.Background.Radius > 0 Then
      Begin
      FBgRadiusTL := LPanel.Background.Radius;
      FBgRadiusTR := LPanel.Background.Radius;
      FBgRadiusBR := LPanel.Background.Radius;
      FBgRadiusBL := LPanel.Background.Radius;
      OnRadiusChanged;
      End;
   End;
End;

Function TNeoCoreShape.ThemedFill : TAlphaColor;
Begin
If (Not FUseThemeBackground) Or FLockFill Then
   Exit(FBgColor);
Result := PanelSurface.Background.Color;
End;

Function TNeoCoreShape.ThemedText : TAlphaColor;
Begin
Result := NeoTheme.ActiveRole(FRole).Typography.Body.Color;
End;

Function TNeoCoreShape.ThemedRoleContent : TAlphaColor;
Begin
Result := ThemedText;
End;

Function TNeoCoreShape.ThemedRoleIcon : TAlphaColor;
Begin
Result := NeoTheme.ActiveRole(FRole).Buttons.Normal.Icon.Fill;
End;

Procedure TNeoCoreShape.SetRole(Const aRole : TNeoRole);
Var
   LChanged : Boolean;
Begin
LChanged := (FRole <> aRole) Or (FPanelSlot <> TNeoPanelKind.Primary);
FRole := aRole;
FPanelSlot := TNeoPanelKind.Primary;
If LChanged Then
   ApplyTheme;
End;

Procedure TNeoCoreShape.SetPanelKind(Const aKind : TNeoPanelKind);
Begin
If FPanelSlot = aKind Then Exit;
FPanelSlot := aKind;
ApplyTheme;
End;

Function TNeoCoreShape.Panel : TNeoPanelKindBuilder<TNeoCoreShape>;
Begin
Result := TNeoPanelKindBuilder<TNeoCoreShape>.Create(Self);
End;

Function TNeoCoreShape.Role : TNeoRoleBuilder<TNeoCoreShape>;
Begin
Result := TNeoRoleBuilder<TNeoCoreShape>.Create(Self);
End;

Function TNeoCoreShape.RoleMain : TNeoCoreShape;
Begin
Result := Role.Main;
End;

Function TNeoCoreShape.RolePrimary : TNeoCoreShape;
Begin
Result := Role.Primary;
End;

Function TNeoCoreShape.RoleDefault : TNeoCoreShape;
Begin
Result := RolePrimary;
End;

Function TNeoCoreShape.RoleSecondary : TNeoCoreShape;
Begin
Result := Role.Secondary;
End;

Function TNeoCoreShape.RoleAccent : TNeoCoreShape;
Begin
Result := Role.Accent;
End;

Function TNeoCoreShape.Theme : TNeoThemeDefBuilder<TNeoCoreShape>;
Begin
Result := TNeoThemeDefBuilder<TNeoCoreShape>.Create(Self);
End;

Function TNeoCoreShape.Theme(Const aName : String) : TNeoCoreShape;
Var
   LSource : TNeoCoreControl;
Begin
LSource := TNeoCoreControl.LookupNamed(aName);
If Not (LSource Is TNeoCoreShape) Then
   Raise Exception.Create('O controle "' + aName + '" não tem tema.');
CopyThemeFrom(TNeoCoreShape(LSource));
Result := Self;
End;

Procedure TNeoCoreShape.CopyThemeFrom(aSource : TNeoCoreShape);
Begin
If (aSource = Nil) Or (aSource = Self) Then Exit;
FRole               := aSource.FRole;
FPanelSlot          := aSource.FPanelSlot;
FElevation          := aSource.FElevation;
FCustomElevation    := aSource.FCustomElevation;
FLockFill           := aSource.FLockFill;
If FLockFill Then
   FBgColor := aSource.FBgColor;
FLockBorderColor    := aSource.FLockBorderColor;
If FLockBorderColor Then
   FBdColor := aSource.FBdColor;
FLockBorderWidth    := aSource.FLockBorderWidth;
If FLockBorderWidth Then
   FBdWidth := aSource.FBdWidth;
If FLockBorderColor Or FLockBorderWidth Then
   FBdStyle := aSource.FBdStyle;
FLockShadow         := aSource.FLockShadow;
If FLockShadow Then
   FShadows := Copy(aSource.FShadows);
FUseTheme           := aSource.FUseTheme;
FUseThemeColors     := aSource.FUseThemeColors;
FUseThemeBackground := aSource.FUseThemeBackground;
FUseThemeBorder     := aSource.FUseThemeBorder;
FUseThemeShadows    := aSource.FUseThemeShadows;
ApplyTheme;
End;

Procedure TNeoCoreShape.ApplyState(Const aValue : TNeoElevation);
Begin
If FElevation = aValue Then Exit;
FElevation := aValue;
FBuffer := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.ApplyCustomElevation(Const aValue : Single);
Begin
FCustomElevation := Round(aValue);
FElevation := TNeoElevation.evCustom;
FBuffer := Nil;
MarkDirty;
End;

Procedure TNeoCoreShape.SetPropCornerRadius(Const aValue : Single);
Begin
If FBgRadiusTL <> aValue Then
   Begin
   FBgRadiusTL := aValue;
   FBgRadiusTR := aValue;
   FBgRadiusBR := aValue;
   FBgRadiusBL := aValue;
   FBuffer     := Nil;
   OnRadiusChanged;
   MarkDirty;
   End;
End;

Procedure TNeoCoreShape.OnRadiusChanged;
Begin
{ Default Empty }
End;

Procedure TNeoCoreShape.SetPropClipToShape(const aValue: Boolean);
Begin
If FClipToShape <> aValue Then
   Begin
   FClipToShape := aValue;
   FBuffer      := Nil;
   MarkDirty;
   End;
End;

Procedure TNeoCoreShape.SetPropIsRounded(const aValue: Boolean);
Begin
If FIsRounded <> aValue Then
   Begin
   FIsRounded := aValue;
   If FIsRounded Then
      SetPropCornerRadius(PropHeight * 0.5);
   FBuffer := Nil;
   MarkDirty;
   End;
End;

Function TNeoCoreShape.ClipToShape(aV : Boolean) : TNeoCoreShape;
Begin
SetPropClipToShape(aV);
Result := Self;
End;

End.

