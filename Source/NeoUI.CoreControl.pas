unit NeoUI.CoreControl;

interface

uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   FMX.Types, FMX.Graphics, System.Skia, FMX.Skia, NeoUI.PhysicalInertia,
   System.Generics.Collections, FMX.Forms,
   FMX.Controls,
   NeoUI.Interfaces;

type
   TNeoLayer = (Back, Top);

   { Record de sombra — paridade total com CSS box-shadow }
   TNeoShadow = Record
      Color   : TAlphaColor;
      Blur    : Single;
      OffsetX : Single;
      OffsetY : Single;
      Spread  : Single;   // Expande/contrai antes do blur (padrão 0)
      Inner   : Boolean;  // True = inner shadow (Flutter não tem nativamente)
      End;

   TNeoShadowPreset = Record
      Shadow1  : TNeoShadow;
      Shadow2  : TNeoShadow;
      HasTwo   : Boolean;   // Se True, aplica também Shadow2
      End;

   TNeoShadowTokens = Record
      Raised  : TNeoShadowPreset;   // Controle elevado
      Pressed : TNeoShadowPreset;   // Controle pressionado
      Card    : TNeoShadowPreset;   // Cards / frames
      None    : TNeoShadowPreset;   // Flat — sem sombra
      End;

   TNeoCoreControl = Class;

   { .Align.Top devolve quem abriu o picker, no mesmo passo de .Role.Primary. }
   TNeoAlignPicker<T> = Class
   Private
      FApply : TProc<TNeoAlign>;
      FBack  : T;
      Function Pick(aValue : TNeoAlign) : T;
   Public
      Constructor Create(aApply : TProc<TNeoAlign>; aBack : T);
      Function None        : T;
      Function Top         : T;
      Function Bottom      : T;
      Function Left        : T;
      Function Right       : T;
      Function MostTop     : T;
      Function MostBottom  : T;
      Function MostLeft    : T;
      Function MostRight   : T;
      Function Client      : T;
      Function Contents    : T;
      Function Center      : T;
      Function VertCenter  : T;
      Function HorzCenter  : T;
   End;

   { DSL de caixa herdada por todo controle visual. Os métodos já existem na classe. }
   INeoDSLCoreControl = interface
      ['{C0E10001-5A10-4E21-9B01-000000000001}']
      Function Width   (aV : Single)             : TNeoCoreControl;
      Function Height  (aV : Single)             : TNeoCoreControl;
      Function Align                             : TNeoAlignPicker<TNeoCoreControl>;
      Function Opacity (aV : Single)             : TNeoCoreControl;
      Function Padding (aV : Single)             : TNeoCoreControl; Overload;
      Function Padding (aL, aT, aR, aB : Single) : TNeoCoreControl; Overload;
      Function Margins (aV : Single)             : TNeoCoreControl; Overload;
      Function Margins (aL, aT, aR, aB : Single) : TNeoCoreControl; Overload;
      Function Name    (aV : String)             : TNeoCoreControl;
   End;

   TNeoCoreRender = Class
      Private
         FControls           : TList<TNeoCoreControl>;
         FRects              : TList<TRectF>;
         FPaintOccluders     : TList<TRectF>;
         FNeedRebuiild       : Boolean;
         FCurrentLayerFilter : TNeoLayer;
         FNamedControls      : TDictionary<String, TNeoCoreControl>;
         FNeedsRedraw        : Boolean;
         FForceRedrawFrames  : Integer;
         FGrContext          : IGrDirectContext;
      Public
         Constructor Create;
         Destructor Destroy; Override;
         Function NeedRebuild    : Boolean;
         Function NeedsRedraw    : Boolean;
         Procedure ClearNeedsRedraw;
         Procedure NeedRedraw;
         Procedure ForceRedraw(Const aFrames : Integer = 2);
         Function Controls       : TList<TNeoCoreControl>;
         Procedure NeedRebuildList;
         Procedure DetachControl(Const aControl : TNeoCoreControl);
         Procedure TestInvalidates(aRoot : TNeoCoreControl; aScreen : TRectF);
         Function  ControlCount    : Integer;
         Function  PaintVisibleCount : Integer;
         Function  PaintCallCount     : Integer;
         Function  PaintSkippedCount  : Integer;
         Function  BufferRebuildCount : Integer;
         Property CurrentLayerFilter : TNeoLayer Read FCurrentLayerFilter Write FCurrentLayerFilter;
         Property NamedControls      : TDictionary<String, TNeoCoreControl> Read FNamedControls;
         Property GrContext          : IGrDirectContext Read FGrContext Write FGrContext;
      Private
         FPaintVisibleCount : Integer;
      End;

   { Componente Base Ultra-Leve - Performance Extrema (Interfaced) }
   {$M+}
   TNeoCoreControl = class(TObject, IInterface, INeoControlParent, INeoDSLCoreControl)
   private
      FRenderContext   : TNeoCoreRender;
      FBounds          : TRectF;
      FVisible         : Boolean;
      FHitTest         : Boolean;
      FEnabled         : Boolean;
      FRenderSequence  : Integer;
      FClipChildren    : Boolean;
      FInStamp         : Boolean;  // Suprime notificações para o Parent durante renderização de carimbo (Stamp)
      FDestroying      : Boolean;
      FLayer           : TNeoLayer;
      FAlign           : TNeoAlign;
      FAnchors         : TAnchors;
      FOpacity         : Single;
      FRotationAngle   : Single;
      FRotationCenterX : Single;
      FRotationCenterY : Single;
      FRotationX       : Single;
      FRotationY       : Single;
      FRotationCenter3DX : Single;
      FRotationCenter3DY : Single;
      FPerspective     : Single;
      FMargins         : TBounds;
      FPadding         : TBounds;
      FName            : String;
      FTag             : NativeInt;
      FTagString       : String;
      FTagObject       : TNeoCoreControl;
      FTagFloat        : Single;
      FPreviousWidth   : Single;
      FPreviousHeight  : Single;
      FOnResize        : TProc;
      FOnChild         : TProc;
      FOnChildren      : TProc;
      FBackX           : Single;
      FBackY           : Single;
      { Warp (wrap-around de borda) }
      FWarpX           : Boolean;   // Ativa wrap horizontal
      FWarpY           : Boolean;   // Ativa wrap vertical
      FInWarp          : Boolean;   // True quando ha overflow ativo
      FWarpBounds      : TRectF;    // Bounds do overflow (hit-test)
      FWarpWidth       : Single;    // Periodo do ciclo X (0 = auto = PropWidth)
      FWarpHeight      : Single;    // Periodo do ciclo Y (0 = auto = PropHeight)
      { Infraestrutura de Árvore Manual }
      [Weak] FParent   : TObject;
      FChildren        : TList<TNeoCoreControl>;
      FTagInteger      : Integer;
   protected
      FInLayout      : Boolean;  // Suprime Invalidate durante DoAlign
      Class
         Var
            FAppScene     : IScene;
            FScreenWidth  : Single;
            FScreenHeight : Single;
            GPaintCalls     : Integer;
            GPaintSkips     : Integer;
            GBufferRebuilds : Integer;
      Class Procedure ResetPaintStats;
      Class Function  PaintCalls     : Integer;
      Class Function  PaintSkips     : Integer;
      Class Function  BufferRebuilds : Integer;
      Class Procedure NotePaintCall;
      Class Procedure NotePaintSkip;
      Class Procedure NoteBufferRebuild;
   protected
      Function QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
      Function _AddRef: Integer; stdcall;
      Function _Release: Integer; stdcall;
      Procedure PaintChildren     (Const aCanvas : ISkCanvas); Virtual;
      procedure PaintImageChildren(const aCanvas: ISkCanvas);
   protected
      FIsDirty          : Boolean;
      FShouldPaint      : Boolean;
      FInRenderView     : Boolean;
      FPaintVisible     : Boolean;
      FCanTouchTest     : Boolean;
      FHasVisibleChild  : Boolean;
      FRenderAbsRect    : TRectF;
      FRenderClipRect   : TRectF;
      FOpacityPaint     : ISkPaint;
      FClipBuilder      : ISkPathBuilder;
      FClipChildrenPath : ISkPath;
      FClipChildrenW    : Single;
      FClipChildrenH    : Single;
      FClipChildrenTL   : Single;
      FClipChildrenTR   : Single;
      FClipChildrenBR   : Single;
      FClipChildrenBL   : Single;
      FScale         : Single;
      FIsDirtyParent : Boolean;
      FNeedAlign     : Boolean;
      FAddingChildren: Boolean;
      FSiblingShadowPass     : Boolean;
      FExternalShadowHandled : Boolean;
      FBgRadiusTL    : Single;
      FBgRadiusTR    : Single;
      FBgRadiusBR    : Single;
      FBgRadiusBL    : Single;
      Procedure InvalidateClipChildrenPath;
      Procedure EnsureClipChildrenPath;
      Procedure SetPropCornerRadius(Const aValue : Single); Virtual;
      Procedure SetPropVisible (const aValue : Boolean);      Virtual;
      Procedure SetPropEnabled (const aValue : Boolean);      Virtual;
      Procedure SetPropMargins (const aValue : TBounds);      Virtual;
      Procedure SetPropPadding (const aValue : TBounds);      Virtual;
      Procedure SetPropOpacity (const aValue : Single);       Virtual;
      Procedure SetPropRotationAngle(const aValue : Single);  Virtual;
      Procedure SetPropRotationCenterX(const aValue : Single);
      Procedure SetPropRotationCenterY(const aValue : Single);
      Procedure SetPropRotationX(const aValue : Single);
      Procedure SetPropRotationY(const aValue : Single);
      Procedure SetPropRotationCenter3DX(const aValue : Single);
      Procedure SetPropRotationCenter3DY(const aValue : Single);
      Procedure SetPropPerspective(const aValue : Single);
      { Giro 2D + flip X/Y. Não altera bounds nem hit-test. }
      Procedure ApplyVisualTransform(const aCanvas : ISkCanvas);
      Function  HasVisualTransform : Boolean;
      Procedure SetPropLayer   (const aValue : TNeoLayer);     Virtual;
      Procedure SetPropAlign   (const aValue : TNeoAlign); Virtual;
      Procedure SetPropAnchors (const aValue : TAnchors);     Virtual;
      Procedure SetPropParent  (const aValue : TObject);      Virtual;
      Procedure SetPropWidth   (const aValue : Single);       Virtual;
      Procedure SetPropHeight  (const aValue : Single);       Virtual;
      Procedure SetPropY       (const aValue : Single);       Virtual;
      Procedure SetPropX       (const aValue : Single);       Virtual;
      Procedure SetPropCenterX (const aValue : Single);       Virtual;
      Procedure SetPropCenterY (const aValue : Single);       Virtual;
      Procedure SetPropName    (const aValue : String);       Virtual;
      procedure SetIsDirty     (const Value  : Boolean);      Virtual;
      Function  GetPropX        : Single;                     Virtual;
      Function  GetPropY        : Single;                     Virtual;
      Function  GetPropWidth    : Single;                     Virtual;
      Function  GetPropHeight   : Single;                     Virtual;
      Function  GetPropCenterX  : Single;                     Virtual;
      Function  GetPropCenterY  : Single;                     Virtual;
      procedure SetWarpBounds(const Value: TRectF);           Virtual;
      { Interface IUnknown / IInterface - Anti-ARC e Custom Reference }
      Function GetLocalRect: TRectF;
      Function GetAbsoluteWarpRect : TRectF;
      Procedure DoChanged; virtual;
      Procedure DoEnabledChanged; virtual;
      Procedure DoAbsoluteChanged; virtual;
      Procedure Resize;    virtual;
      Procedure PlaceChildBehind(Const aChild : TNeoCoreControl);
      Procedure DoChildAdded; virtual;
      Procedure DoChildrenAdded; virtual;
      Procedure ApplyMargins (Var aRect : TRectF); Virtual;
      Procedure ApplyPadding (Var aRect : TRectF); Virtual;
      Procedure PaintShadow    (Const aCanvas : ISkCanvas); Virtual;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Virtual;
      Procedure PaintMidground (Const aCanvas : ISkCanvas); Virtual;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Virtual;
      Procedure Paint          (Const aCanvas : ISkCanvas); Virtual;
      Procedure SetRenderView(const aInView : Boolean);
      Procedure RenderViewChanged(const aInView : Boolean); Virtual;
   Public
      Function GetRenderContext: TNeoCoreRender;
      Procedure SetRenderContext(const aValue: TNeoCoreRender);
      Procedure RegisterNamedControl;
      Procedure UnregisterNamedControl(const aName: String);
      Property RenderContext: TNeoCoreRender Read GetRenderContext Write SetRenderContext;

      Constructor Create; Virtual;
      Destructor  Destroy; Override;
      Function  AbsoluteToLocal (Const aPoint : TPointF) : TPointF; Virtual;
      Function  GetScene         : IScene; Virtual;
      Property IsDestroying    : Boolean Read FDestroying;
      Property RenderSequence  : Integer Read FRenderSequence Write FRenderSequence;
      { INeoControlParent }
      Procedure AddChild      (Const aChild : TObject);     Virtual;
      Procedure RemoveChild   (Const aChild : TObject);     Virtual;
      Procedure InvalidateControl;                          Virtual;
      Procedure InvalidateVisual;                           Virtual;
      Procedure Invalidate    (Const aSender : TObject);    Virtual;
      Procedure DoAlign;                                    Virtual;
      Function  UsesContentWidth : Boolean;                 Virtual;
      procedure PaintImage     (const aCanvas : ISkCanvas); Virtual;
      Procedure SetBounds      (Const aValue  : TRectF);    Virtual;
      Procedure Realign;                                    Virtual;
      Procedure NotifyChildNeedLayout;                      Virtual;
      Procedure AlignChildIfNeeded(aChild : TNeoCoreControl);
      Procedure ForceAlign;                                 Virtual;
      Function  NeedsLayout : Boolean;
      Function  PaintsOwnChildren    : Boolean;             Virtual;
      Function  CanFocus             : Boolean;             Virtual;
      Function  IsVisible            : Boolean;             Virtual;
      Function  IsHitable            : Boolean;             Virtual;
      Function  IsTransparentContent  : Boolean;             Virtual;
      Function  IsOpaquePaintOccluder : Boolean;             Virtual;
      Function  GetAbsoluteRect      : TRectF;
      Function  GetAbsoluteRectIn    (const aReference : TNeoCoreControl) : TRectF;
      Procedure CancelDirty;
      { Métodos Fluentes — Estilo Flutter }
      Function X           (aV : Single)                   : TNeoCoreControl; Virtual;
      Function Y           (aV : Single)                   : TNeoCoreControl; Virtual;
      Function Width       (aV : Single)                   : TNeoCoreControl; Virtual;
      Function Height      (aV : Single)                   : TNeoCoreControl; Virtual;
      Function Size        (aW, aH : Single)               : TNeoCoreControl; Virtual;
      Function Pos         (aX, aY : Single)               : TNeoCoreControl; Virtual;
      Function Bounds      (aX, aY, aW, aH : Single)       : TNeoCoreControl; Virtual;
      Function CenterX     (aV : Single)                   : TNeoCoreControl; Virtual;
      Function CenterY     (aV : Single)                   : TNeoCoreControl; Virtual;
      Function Align                                : TNeoAlignPicker<TNeoCoreControl>;
      Function Opacity     (aV : Single)                   : TNeoCoreControl; Virtual;
      Function RotationAngle(Const aValue : Single)        : TNeoCoreControl; Virtual;
      Function RotationCenter(const aX, aY : Single)     : TNeoCoreControl;
      Function RotationX(const aValue : Single)          : TNeoCoreControl;
      Function RotationY(const aValue : Single)          : TNeoCoreControl;
      Function RotationCenter3D(const aX, aY : Single)   : TNeoCoreControl;
      Function Perspective(const aDistance : Single)     : TNeoCoreControl;
      Function Visible     (aV : Boolean)                  : TNeoCoreControl; Virtual;
       Function Enabled     (aV : Boolean = True)           : TNeoCoreControl; Virtual;
      Function HitTest     (aV : Boolean)                  : TNeoCoreControl; Virtual;
      Function Padding     (aV : Single)                   : TNeoCoreControl; Overload; Virtual;
      Function Padding     (aL, aT, aR, aB : Single)       : TNeoCoreControl; Overload; Virtual;
      Function Margins     (aV : Single)                   : TNeoCoreControl; Overload; Virtual;
      Function Margins     (aL, aT, aR, aB : Single)       : TNeoCoreControl; Overload; Virtual;
      Function ClipChildren(aV : Boolean = True)           : TNeoCoreControl; Virtual;
      Function AnchorLeft  (const aValue : Boolean = True) : TNeoCoreControl; Virtual;
      Function AnchorTop   (const aValue : Boolean = True) : TNeoCoreControl; Virtual;
      Function AnchorRight (const aValue : Boolean = True) : TNeoCoreControl; Virtual;
      Function AnchorBottom(const aValue : Boolean = True) : TNeoCoreControl; Virtual;
      Function Child       (aChild : TObject)        : TNeoCoreControl; Virtual;
      Function Children    (Const aChildren : Array Of TObject) : TNeoCoreControl;        Overload; Virtual;
      Function ChildrenList                                     : TList<TNeoCoreControl>; Overload; Virtual;
      Function GetChildren                                      : TList<TNeoCoreControl>; Overload; Virtual;
      Function DeleteChildren                                   : TNeoCoreControl;                  Virtual;
      Function ClearChildren                                    : TNeoCoreControl;                  Virtual;
      Function Tag       (aV : NativeInt)          : TNeoCoreControl; Overload; Virtual;
      Function Tag       : NativeInt;              Overload; Virtual;
      Function TagString (const aV : String)       : TNeoCoreControl; Overload; Virtual;
      Function TagString : String;                 Overload; Virtual;
      Function TagObject (aV : TNeoCoreControl)     : TNeoCoreControl; Overload; Virtual;
      Function TagObject : TNeoCoreControl;         Overload; Virtual;
      Function TagFloat  (aV : Single)             : TNeoCoreControl; Overload; Virtual;
      Function TagFloat  : Single;                 Overload; Virtual;
      { Disparado quando largura ou altura mudam (ver SetBounds). Devolve o ancestral. }
      Function OnResize  (aProc : TProc)           : TNeoCoreControl; Virtual;
      { OnChild após .Child; OnChildren após .Children (não dispara OnChild por item). }
      Function OnChild     (aProc : TProc)         : TNeoCoreControl; Virtual;
      Function OnChildren  (aProc : TProc)         : TNeoCoreControl; Virtual;
      Function Name      (aV : String)             : TNeoCoreControl; Virtual;
      Function BringToFront                        : TNeoCoreControl; Virtual;
      Function SendToBack                          : TNeoCoreControl; Virtual;
      Function UnifiedShadows(Const aValue : Boolean = True) : TNeoCoreControl; Virtual;
      { Controle de Renderização (Stamp) }
      Procedure BeginStamp; Virtual;
      Procedure EndStamp;   Virtual;
      Function  InStamp : Boolean; Inline;
      Function  MakeSnapshot(Const aWidth, aHeight : Integer) : TBitmap; Virtual;
      Function  MakeSnapshotSkia(Const aWidth, aHeight : Integer) : ISkImage; Virtual;
      { Snapshot com escala de pixels (burn-in nítido sem mudar o tamanho lógico do widget). }
      Function  MakeSnapshotSkiaHiRes(Const aPixelMul : Integer = 3) : ISkImage; Virtual;
      { Warp: wrap-around de borda para carroséis e grids infinitos }
      Function WarpX      (aV : Boolean = True) : TNeoCoreControl; Virtual;
      Function WarpY      (aV : Boolean = True) : TNeoCoreControl; Virtual;
      Function WarpWidth  (aV : Single  = 0)    : TNeoCoreControl; Virtual;  // 0 = auto (PropWidth do controle)
      Function WarpHeight (aV : Single  = 0)    : TNeoCoreControl; Virtual;  // 0 = auto (PropHeight do controle)
      { Busca por nome na árvore de filhos }
      Function FindByName    (Const aName : String) : TNeoCoreControl; Overload;
      Function FindByName<T : TNeoCoreControl>(Const aName : String) : T; Overload;
      Class Function LookupNamed(Const aName : String) : TNeoCoreControl;
//      Property Children         : TList<TNeoCoreControl> Read FChildren; // Original line
      { Propriedades Físicas para Matemática Linear (Culling e HitTest) }
      Property AbsoluteRect     : TRectF                Read GetAbsoluteRect;
      Property HitTestRect      : TRectF                Read GetLocalRect;
      Property Parent           : TObject               Read FParent;
      Property IsDirty          : Boolean               Read FIsDirty      Write SetIsDirty;
      Property CanTouchTest     : Boolean               Read FCanTouchTest Write FCanTouchTest;
      Property PropBounds       : TRectF                Read FBounds;
      Property PropCornerRadius : Single                Read FBgRadiusTL   Write SetPropCornerRadius;
      Property PropX            : Single                Read GetPropX      Write SetPropX;
      Property PropY            : Single                Read GetPropY      Write SetPropY;
      Property PropWidth        : Single                Read GetPropWidth  Write SetPropWidth;
      Property PropHeight       : Single                Read GetPropHeight Write SetPropHeight;
      Property PropVisible      : Boolean               Read FVisible      Write SetPropVisible;
      Property PropHitTest      : Boolean               Read FHitTest      Write FHitTest;
      Property PropLayer        : TNeoLayer             Read FLayer;
      Property PropAlign        : TNeoAlign             Read FAlign        Write SetPropAlign;
      Property PropAnchors      : TAnchors              Read FAnchors;
      Property PropOpacity      : Single                Read FOpacity      Write SetPropOpacity;
      Property PropRotationAngle : Single               Read FRotationAngle Write SetPropRotationAngle;
      Property PropRotationCenterX : Single            Read FRotationCenterX Write SetPropRotationCenterX;
      Property PropRotationCenterY : Single            Read FRotationCenterY Write SetPropRotationCenterY;
      Property PropRotationX : Single                  Read FRotationX Write SetPropRotationX;
      Property PropRotationY : Single                  Read FRotationY Write SetPropRotationY;
      Property PropRotationCenter3DX : Single          Read FRotationCenter3DX Write SetPropRotationCenter3DX;
      Property PropRotationCenter3DY : Single          Read FRotationCenter3DY Write SetPropRotationCenter3DY;
      Property PropPerspective : Single                Read FPerspective Write SetPropPerspective;
      Property PropMargins      : TBounds               Read FMargins      Write SetPropMargins;
      Property PropPadding      : TBounds               Read FPadding;
      Property PropParent       : TObject               Read FParent       Write SetPropParent;
      Property PropName         : String                Read FName         Write SetPropName;
      Property PropEnabled      : Boolean               Read FEnabled      Write SetPropEnabled;
      Property PropClipChildren      : Boolean               Read FClipChildren      Write FClipChildren;
      Property PropSiblingShadowPass : Boolean               Read FSiblingShadowPass Write FSiblingShadowPass;
      Property PropTagFloat     : Single                Read FTagFloat     Write FTagFloat;
      Property PropInWarp       : Boolean               Read FInWarp;
      Property PropWarpBounds   : TRectF                Read FWarpBounds;
      { Propriedades de Conveniência }
      Property PropCenterX : Single                     Read GetPropCenterX Write SetPropCenterX;
      Property PropCenterY : Single                     Read GetPropCenterY Write SetPropCenterY;
      Property BackX       : Single                     Read FBackX         Write FBackX;
      Property BackY       : Single                     Read FBackY         Write FBackY;
      Property PropScene   : IScene                     Read GetScene;
      Property TagInteger  : Integer                    Read FTagInteger    Write FTagInteger;
      Class Property AppScene     : IScene Read FAppScene Write FAppScene;
      Class Property ScreenWidth  : Single Read FScreenWidth;
      Class Property ScreenHeight : Single Read FScreenHeight;
      { Hit-test: mesma lista/oclusão do render (ver PrepareHitTestOcclusion) }
      Class Function  ActiveRender            : TNeoCoreRender; static;
      Class Procedure PrepareHitTestOcclusion; static;
      { Cache global de ISkTypeface e ISkFont (evita SkFontMgr_Android por frame) }
      Class Function  CachedTypeface(Const aFamily : String; Const aStyle : TSkFontStyle) : ISkTypeface; static;
      Class Function  CachedFont(Const aFamily : String; Const aSize : Single; Const aStyle : TSkFontStyle;
         Const aEdging : TSkFontEdging = TSkFontEdging.AntiAlias) : ISkFont; static;
   End;
   {$M-}

   { Controles Especializados }

   TNeoFocusedControl = class(TNeoCoreControl, INeoFocusable)
      private
         FFocused        : Boolean;
         FCanFocus       : Boolean;
         FTabStop        : Boolean;
         FTabOrder       : Integer;
         Function  GetFocused    : Boolean;
      public
         Constructor Create; Override;
         Procedure SetFocus; virtual;
         Procedure KillFocus; virtual;
         Function  CanFocus      : Boolean; Override;

         Property Focused        : Boolean Read GetFocused;
         Property TabStop        : Boolean Read FTabStop        Write FTabStop;
         Property TabOrder       : Integer Read FTabOrder       Write FTabOrder;
         Property PropCanFocus   : Boolean Read FCanFocus       Write FCanFocus;
      end;

implementation
 
uses
   System.Math.Vectors,
   NeoUI.TouchManager,
   NeoUI.Form;

Var
   GTypefaceCache : TDictionary<String, ISkTypeface> = Nil;
   GFontCache     : TDictionary<String, ISkFont>     = Nil;

Class Function TNeoCoreControl.CachedTypeface(Const aFamily : String; Const aStyle : TSkFontStyle) : ISkTypeface;
Var
   LKey : String;
Begin
If GTypefaceCache = Nil Then
   GTypefaceCache := TDictionary<String, ISkTypeface>.Create;
LKey := LowerCase(Trim(aFamily)) + '|' + IntToStr(aStyle.Weight) + '|' +
        IntToStr(aStyle.Width) + '|' + IntToStr(Ord(aStyle.Slant));
If GTypefaceCache.TryGetValue(LKey, Result) Then
   Exit;
Result := TSkTypeface.MakeFromName(aFamily, aStyle);
If Result = Nil Then
   Begin
   {$IFDEF ANDROID}
   If Not SameText(aFamily, 'Roboto') Then
      Result := TSkTypeface.MakeFromName('Roboto', aStyle);
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   If Not SameText(aFamily, 'Segoe UI') Then
      Result := TSkTypeface.MakeFromName('Segoe UI', aStyle);
   {$ENDIF}
   {$IFDEF IOS}
   If Not SameText(aFamily, '.SF NS Text') Then
      Result := TSkTypeface.MakeFromName('.SF NS Text', aStyle);
   {$ENDIF}
   End;
If Result = Nil Then
   Result := TSkTypeface.MakeDefault;
GTypefaceCache.AddOrSetValue(LKey, Result);
End;

Class Function TNeoCoreControl.CachedFont(Const aFamily : String; Const aSize : Single;
   Const aStyle : TSkFontStyle; Const aEdging : TSkFontEdging) : ISkFont;
Var
   LKey      : String;
   LTypeface : ISkTypeface;
Begin
If GFontCache = Nil Then
   GFontCache := TDictionary<String, ISkFont>.Create;
LKey := LowerCase(Trim(aFamily)) + '|' + IntToStr(Round(aSize * 10)) + '|' +
        IntToStr(aStyle.Weight) + '|' + IntToStr(aStyle.Width) + '|' +
        IntToStr(Ord(aStyle.Slant)) + '|' + IntToStr(Ord(aEdging));
If GFontCache.TryGetValue(LKey, Result) Then
   Exit;
LTypeface := CachedTypeface(aFamily, aStyle);
Result := TSkFont.Create(LTypeface, aSize);
Result.Edging := aEdging;
GFontCache.AddOrSetValue(LKey, Result);
End;

Function ResolveNamedControlsRender(aControl : TNeoCoreControl) : TNeoCoreRender;
Var
   LForm : TNeoCustomForm;
Begin
Result := aControl.GetRenderContext;
If (Result = Nil) And (TNeoCoreControl.AppScene <> Nil) And
   (TNeoCoreControl.AppScene.GetObject Is TNeoCustomForm) Then
   Begin
   LForm  := TNeoCustomForm(TNeoCoreControl.AppScene.GetObject);
   Result := LForm.CoreRender;
   End;
End;

Class Function TNeoCoreControl.ActiveRender : TNeoCoreRender;
Begin
Result := Nil;
If (FAppScene <> Nil) And (FAppScene.GetObject Is TNeoCustomForm) Then
   Result := TNeoCustomForm(FAppScene.GetObject).CoreRender;
End;

Class Procedure TNeoCoreControl.PrepareHitTestOcclusion;
Var
   LForm   : TNeoCustomForm;
   LRender : TNeoCoreRender;
   LRoot   : TNeoCoreControl;
Begin
LRender := ActiveRender;
If LRender = Nil Then Exit;
If (FAppScene = Nil) Or Not (FAppScene.GetObject Is TNeoCustomForm) Then Exit;
LForm := TNeoCustomForm(FAppScene.GetObject);
LRoot := LForm.FindByName('FormContainer');
If LRoot = Nil Then Exit;
{ Sempre atualiza oclusão no hit-test — lista Z + CanTouchTest deve refletir o frame atual }
LRender.TestInvalidates(LRoot, RectF(0, 0, LForm.ClientWidth, LForm.ClientHeight));
End;

Class Procedure TNeoCoreControl.ResetPaintStats;
Begin
GPaintCalls     := 0;
GPaintSkips     := 0;
GBufferRebuilds := 0;
End;

Class Function TNeoCoreControl.PaintCalls : Integer;
Begin
Result := GPaintCalls;
End;

Class Function TNeoCoreControl.PaintSkips : Integer;
Begin
Result := GPaintSkips;
End;

Class Function TNeoCoreControl.BufferRebuilds : Integer;
Begin
Result := GBufferRebuilds;
End;

Class Procedure TNeoCoreControl.NotePaintCall;
Begin
Inc(GPaintCalls);
End;

Class Procedure TNeoCoreControl.NotePaintSkip;
Begin
Inc(GPaintSkips);
End;

Class Procedure TNeoCoreControl.NoteBufferRebuild;
Begin
Inc(GBufferRebuilds);
End;

Procedure TNeoCoreControl.InvalidateClipChildrenPath;
Begin
FClipChildrenPath := Nil;
FClipChildrenW    := -1;
End;

Procedure TNeoCoreControl.EnsureClipChildrenPath;
Var
   LClipRadii     : TSkRoundRectRadii;
   LClipRoundRect : ISkRoundRect;
Begin
If (FClipChildrenPath <> Nil)
   And SameValue(FClipChildrenW, PropWidth)
   And SameValue(FClipChildrenH, PropHeight)
   And SameValue(FClipChildrenTL, FBgRadiusTL)
   And SameValue(FClipChildrenTR, FBgRadiusTR)
   And SameValue(FClipChildrenBR, FBgRadiusBR)
   And SameValue(FClipChildrenBL, FBgRadiusBL) Then
   Exit;

FClipChildrenW  := PropWidth;
FClipChildrenH  := PropHeight;
FClipChildrenTL := FBgRadiusTL;
FClipChildrenTR := FBgRadiusTR;
FClipChildrenBR := FBgRadiusBR;
FClipChildrenBL := FBgRadiusBL;

LClipRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(FBgRadiusTL, FBgRadiusTL);
LClipRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(FBgRadiusTR, FBgRadiusTR);
LClipRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(FBgRadiusBR, FBgRadiusBR);
LClipRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(FBgRadiusBL, FBgRadiusBL);
LClipRoundRect := TSkRoundRect.Create(TRectF.Create(0, 0, PropWidth, PropHeight), LClipRadii);
FClipBuilder.AddRoundRect(LClipRoundRect);
FClipChildrenPath := FClipBuilder.Detach;
End;

{ TNeoCoreControl }

Constructor TNeoCoreControl.Create;
Begin
Inherited Create;
FChildren          := TList<TNeoCoreControl>.Create;
FOpacityPaint      := TSkPaint.Create;
FOpacityPaint.AntiAlias := True;
FClipBuilder       := TSkPathBuilder.Create;
FVisible           := True;
FHitTest           := True;
FEnabled           := True;
FOpacity           := 1.0;
FRotationAngle     := 0;
FRotationCenterX   := 0.5;
FRotationCenterY   := 0.5;
FRotationX         := 0;
FRotationY         := 0;
FRotationCenter3DX := 0.5;
FRotationCenter3DY := 0.5;
FPerspective       := 0;
FBgRadiusTL        := 0;
FBgRadiusTR        := 0;
FBgRadiusBR        := 0;
FBgRadiusBL        := 0;
FIsDirty           := True;
FShouldPaint       := True;
FInRenderView      := False;
FPaintVisible      := True;
FCanTouchTest      := False;
FClipChildren      := False;
FLayer             := TNeoLayer.Top;
FAlign             := TNeoAlign.None;
FAnchors           := [TAnchorKind.akLeft, TAnchorKind.akTop];
FNeedAlign         := True;
FMargins           := TBounds.Create(RectF(0, 0, 0, 0));
FPadding           := TBounds.Create(RectF(0, 0, 0, 0));
FMargins.OnChange  := Nil;
FPadding.OnChange  := Nil;
FWarpX             := False;
FWarpY             := False;
FInWarp            := False;
FWarpWidth         := 0;
FWarpHeight        := 0;
FScale             := Screen.Displays[0].Scale;
   Size(100, 30);
End;

Destructor TNeoCoreControl.Destroy;
Var
   LChild  : TNeoCoreControl;
   LParent : INeoControlParent;
   LRender : TNeoCoreRender;
Begin
FDestroying := True;
{ Tira da lista de hit-test antes de liberar a memória. O mouse seguinte
  não pode consultar um controle que o wizard já liberou. }
LRender := GetRenderContext;
If LRender <> Nil Then
   LRender.DetachControl(Self);
If TouchManager <> Nil Then
   TouchManager.ForgetControl(Self);
FOnResize   := Nil;
FOnChild    := Nil;
FOnChildren := Nil;
UnregisterNamedControl(FName);

If Assigned(FParent) And Supports(FParent, INeoControlParent, LParent) Then
   LParent.RemoveChild(Self);

While Assigned(FChildren) And (FChildren.Count > 0) Do
   Begin
   LChild := FChildren.Last;
   FChildren.Remove(LChild);
   LChild.FParent := Nil; // Previne que o filho tente remover-se do pai durante sua destruição
   FreeAndNil(LChild);
   End;

FreeAndNil(FChildren);
FreeAndNil(FMargins);
FreeAndNil(FPadding);
FOpacityPaint := Nil;
FClipBuilder  := Nil;
FClipChildrenPath := Nil;
Inherited;
End;

Function TNeoCoreControl.QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
Begin If GetInterface(IID, Obj) Then Result := S_OK Else Result := E_NOINTERFACE; End;

Function TNeoCoreControl._AddRef: Integer; stdcall;
Begin
Result := -1;
End;

Function TNeoCoreControl._Release: Integer; stdcall;
Begin
Result := -1;
End;

Procedure TNeoCoreControl.PaintImageChildren(Const aCanvas : ISkCanvas);
Var
   LCtrl : TNeoCoreControl;
Begin
For LCtrl In FChildren Do
   Begin
   If Not LCtrl.PropVisible Then Continue;
   aCanvas.Save;
   Try
      aCanvas.Translate(LCtrl.PropX, LCtrl.PropY);
      LCtrl.PaintImage(aCanvas);
   Finally
      aCanvas.Restore;
      End;
   End;
End;

procedure TNeoCoreControl.PaintImage(Const aCanvas: ISkCanvas);
Var
   LBounds : TRectF;
begin
If Not PropVisible Then Exit;
If FNeedAlign Then DoAlign;

If PropOpacity < 1.0 Then
   Begin
   FOpacityPaint.AlphaF    := PropOpacity;
   FOpacityPaint.AntiAlias := True;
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
   PaintBackground   (aCanvas);
   PaintMidground    (aCanvas);
   PaintImageChildren(aCanvas);
   PaintForeground   (aCanvas);
Finally
   aCanvas.Restore;
   End;
end;

Procedure TNeoCoreControl.SetPropParent(const aValue : TObject);
Var
   LParent : INeoControlParent;
Begin
If FParent <> aValue Then
   Begin
   If Assigned(FParent) And Supports(FParent, INeoControlParent, LParent) Then
      LParent.RemoveChild(Self);
   FParent := aValue;
   If Assigned(FParent) And Supports(FParent, INeoControlParent, LParent) Then
      LParent.AddChild(Self);
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.AddChild(Const aChild : TObject);
Var
   LChild : TNeoCoreControl;
   LOld   : INeoControlParent;
Begin
If Not Assigned(FChildren) Then FChildren := TList<TNeoCoreControl>.Create;
If Not (aChild Is TNeoCoreControl) Then Exit;
LChild := TNeoCoreControl(aChild);
If FChildren.Contains(LChild) Then
   Begin
   If GetRenderContext <> Nil Then GetRenderContext.NeedRebuildList;
   Exit;
   End;
{ Child() reparenta sem passar por SetPropParent. Sem soltar o pai anterior
  o mesmo controle fica em duas listas e o fechamento libera o ponteiro duas vezes. }
If (LChild.FParent <> Nil) And (LChild.FParent <> Self) And
   Supports(LChild.FParent, INeoControlParent, LOld) Then
   LOld.RemoveChild(LChild);
FChildren.Add(LChild);
LChild.FParent := Self;
LChild.RegisterNamedControl;
Realign;
If GetRenderContext <> Nil Then GetRenderContext.NeedRebuildList;
End;

Procedure TNeoCoreControl.PlaceChildBehind(Const aChild : TNeoCoreControl);
Var
   LIdx : Integer;
Begin
If (FChildren = Nil) Or (aChild = Nil) Then Exit;
LIdx := FChildren.IndexOf(aChild);
If LIdx <= 0 Then Exit;
FChildren.Move(LIdx, 0);
If GetRenderContext <> Nil Then GetRenderContext.NeedRebuildList;
End;

Procedure TNeoCoreControl.RemoveChild(Const aChild : TObject);
Var
   LCtrl : TNeoCoreControl;
Begin
If Not (aChild Is TNeoCoreControl) Then Exit;
LCtrl := TNeoCoreControl(aChild);
If Assigned(FChildren) And FChildren.Contains(LCtrl) Then
   Begin
   FChildren.Remove(LCtrl);
   { Não reposiciona nem realinha filho em destruição — evita Resize/layout no teardown.
     Só zera FParent se este controle é o pai atual: uma lista obsoleta não pode
     apagar o vínculo com o pai verdadeiro. }
   If Not FDestroying And Not LCtrl.FDestroying Then
      Begin
      If LCtrl.FParent = Self Then
         LCtrl.FParent := Nil;
      LCtrl.FCanTouchTest := False;
      Realign;
      End;
   End;
If GetRenderContext <> Nil Then GetRenderContext.NeedRebuildList;
End;

Function TNeoCoreControl.Child(aChild: TObject): TNeoCoreControl;
Var
   LAdded : Boolean;
Begin
Result := Self;
If Not Assigned(aChild) Or Not (aChild Is TNeoCoreControl) Then Exit;
LAdded := Not Assigned(FChildren) Or Not FChildren.Contains(TNeoCoreControl(aChild));
AddChild(aChild);
If LAdded Then
   DoChildAdded;
End;

Function TNeoCoreControl.Children(Const aChildren : Array Of TObject) : TNeoCoreControl;
Var
   LItem : TObject;
Begin
FAddingChildren := True;
Try
   For LItem In aChildren Do
      Child(LItem);
Finally
   FAddingChildren := False;
   End;
DoChildrenAdded;
Result := Self;
End;

Function TNeoCoreControl.ChildrenList: TList<TNeoCoreControl>;
Begin
Result := FChildren;
End;

Function TNeoCoreControl.DeleteChildren: TNeoCoreControl;
Var
   I: Integer;
Begin
// Libera os filhos de trás para frente para evitar overhead de Resize no TList
For I := FChildren.Count - 1 DownTo 0 Do
   FChildren[I].Free;
FChildren.Clear;
Result := Self;
End;

Function TNeoCoreControl.ClearChildren: TNeoCoreControl;
Var
   I: Integer;
Begin
For I := FChildren.Count - 1 DownTo 0 Do
   RemoveChild(FChildren[I]);
Result := Self;
End;

Function TNeoCoreControl.BringToFront : TNeoCoreControl;
Var
   LParent : TNeoCoreControl;
Begin
Result := Self;
{ Reordena z-order sem RemoveChild — evita side-effects de desanexar o filho }
If Assigned(FParent) And (FParent Is TNeoCoreControl) Then
   Begin
   LParent := TNeoCoreControl(FParent);
   If LParent.FChildren.Contains(Self) Then
      Begin
      LParent.FChildren.Remove(Self);
      LParent.FChildren.Add(Self);
      LParent.InvalidateControl;
      If GetRenderContext <> Nil Then GetRenderContext.NeedRebuildList;
      End;
   End;
End;

Function TNeoCoreControl.SendToBack : TNeoCoreControl;
Var
   LParent : TNeoCoreControl;
Begin
Result := Self;
If Assigned(FParent) And (FParent Is TNeoCoreControl) Then
   Begin
   LParent := TNeoCoreControl(FParent);
   If LParent.FChildren.Contains(Self) Then
      Begin
      LParent.FChildren.Remove(Self);
      LParent.FChildren.Insert(0, Self);
      LParent.InvalidateControl;
      If GetRenderContext <> Nil Then GetRenderContext.NeedRebuildList;
      End;
   End;
End;

Procedure TNeoCoreControl.SetBounds(const aValue : TRectF);
Var
   LSizeChanged : Boolean;
   LPosChanged  : Boolean;
Begin
If FDestroying Then Exit;
If Not FBounds.EqualsTo(aValue) Then
   Begin
   LSizeChanged := Not SameValue(FBounds.Width, aValue.Width, 1.0) Or
                   Not SameValue(FBounds.Height, aValue.Height, 1.0);
   LPosChanged  := Not SameValue(FBounds.Left, aValue.Left, 1.0) Or
                   Not SameValue(FBounds.Top, aValue.Top, 1.0);
   If LSizeChanged Then
      Begin
      FPreviousWidth  := FBounds.Width;
      FPreviousHeight := FBounds.Height;
      { Garante ciclo de layout consistente apos alteracao de tamanho }
      FNeedAlign      := True;
      Realign;
      End;
   FBounds := aValue;
   If LSizeChanged Then
      Begin
      Resize;
      If Assigned(FOnResize) And (Not FInStamp) Then
         FOnResize();
      End;
   FIsDirtyParent := True;
   
   { Se não for carimbo, notifica o mundo. Se for carimbo, silêncio total. }
   If Not FInStamp Then
      Begin
      DoChanged;
      If LPosChanged Then DoAbsoluteChanged;
      End;
   End;
End;

procedure TNeoCoreControl.SetIsDirty(const Value: Boolean);
begin
FIsDirty := Value;
If FIsDirty And Assigned(FParent) And (FParent Is TNeoCoreControl) Then
   TNeoCoreControl(FParent).IsDirty := True;
end;

Procedure TNeoCoreControl.SetPropVisible(const aValue : Boolean);
Begin
If FVisible <> aValue Then
   Begin
   FVisible := aValue;
   { Visibility affects sibling layout participation (Align/Most*) and child layout pass }
   Realign;
   If Assigned(FParent) And (FParent Is TNeoCoreControl) Then
      TNeoCoreControl(FParent).Realign;
   If Not InStamp Then
      Begin
      If GetRenderContext <> Nil Then GetRenderContext.NeedRebuildList;
      DoChanged;
      End;
   End;
End;

Procedure TNeoCoreControl.SetPropEnabled(const aValue : Boolean);
Begin
If FEnabled <> aValue Then
   Begin
   FEnabled := aValue;
   DoEnabledChanged;
   End;
End;

Procedure TNeoCoreControl.DoEnabledChanged;
Begin
IsDirty := True;
InvalidateControl;
End;

Procedure TNeoCoreControl.SetPropOpacity(const aValue : Single);
Var
   LWasVisible, LIsVisible : Boolean;
Begin
If FOpacity <> aValue Then
   Begin
   LWasVisible := FOpacity > 0;
   FOpacity    := aValue;
   LIsVisible  := FOpacity > 0;
   DoChanged;
   If LWasVisible <> LIsVisible Then
      If GetRenderContext <> Nil Then GetRenderContext.NeedRebuildList;
   End;
End;

Procedure TNeoCoreControl.SetPropRotationAngle(const aValue : Single);
Begin
If FRotationAngle <> aValue Then
   Begin
   FRotationAngle := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.SetPropRotationCenterX(const aValue : Single);
Begin
If FRotationCenterX <> aValue Then
   Begin
   FRotationCenterX := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.SetPropRotationCenterY(const aValue : Single);
Begin
If FRotationCenterY <> aValue Then
   Begin
   FRotationCenterY := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.SetPropRotationX(const aValue : Single);
Begin
If FRotationX <> aValue Then
   Begin
   FRotationX := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.SetPropRotationY(const aValue : Single);
Begin
If FRotationY <> aValue Then
   Begin
   FRotationY := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.SetPropRotationCenter3DX(const aValue : Single);
Begin
If FRotationCenter3DX <> aValue Then
   Begin
   FRotationCenter3DX := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.SetPropRotationCenter3DY(const aValue : Single);
Begin
If FRotationCenter3DY <> aValue Then
   Begin
   FRotationCenter3DY := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.SetPropPerspective(const aValue : Single);
Begin
If FPerspective <> aValue Then
   Begin
   FPerspective := aValue;
   DoChanged;
   End;
End;

Function TNeoCoreControl.HasVisualTransform : Boolean;
Begin
Result := (FRotationAngle <> 0) Or (FRotationX <> 0) Or (FRotationY <> 0);
End;

Procedure TNeoCoreControl.ApplyVisualTransform(const aCanvas : ISkCanvas);

   Function Identity3D : TMatrix3D;
   Begin
   Result := Default(TMatrix3D);
   Result.m11 := 1;
   Result.m22 := 1;
   Result.m33 := 1;
   Result.m44 := 1;
   End;

Var
   LPx, LPy, LD, C, S : Single;
   LMatrix            : TMatrix3D;
Begin
If Not HasVisualTransform Then
   Exit;

{ Flip X/Y em torno de RotationCenter3D. Concat é pre-multiply:
  Translate(P), Persp, Rx, Ry, Translate(-P) => ponto passa por Ry, Rx, Persp. }
If (FRotationX <> 0) Or (FRotationY <> 0) Then
   Begin
   LPx := PropWidth * FRotationCenter3DX;
   LPy := PropHeight * FRotationCenter3DY;
   If FPerspective > 0 Then
      LD := FPerspective
   Else
      LD := 2.5 * Max(PropWidth, PropHeight);
   If LD < 1 Then
      LD := 1;

   aCanvas.Translate(LPx, LPy);

   LMatrix := Identity3D;
   { FMX/Skia4Delphi: m34 = -1/d projeta Z e abre o trapézio. }
   LMatrix.m34 := -1 / LD;
   aCanvas.Concat(LMatrix);

   If FRotationX <> 0 Then
      Begin
      SinCos(DegToRad(FRotationX), S, C);
      LMatrix := Identity3D;
      LMatrix.m22 := C;
      LMatrix.m33 := C;
      LMatrix.m23 := -S;
      LMatrix.m32 := S;
      aCanvas.Concat(LMatrix);
      End;

   If FRotationY <> 0 Then
      Begin
      SinCos(DegToRad(FRotationY), S, C);
      LMatrix := Identity3D;
      LMatrix.m11 := C;
      LMatrix.m33 := C;
      LMatrix.m13 := S;
      LMatrix.m31 := -S;
      aCanvas.Concat(LMatrix);
      End;

   aCanvas.Translate(-LPx, -LPy);
   End;

If FRotationAngle <> 0 Then
   aCanvas.Rotate(FRotationAngle, PropWidth * FRotationCenterX, PropHeight * FRotationCenterY);
End;

Procedure TNeoCoreControl.SetPropCornerRadius(Const aValue : Single);
Begin
If FBgRadiusTL <> aValue Then
   Begin
   FBgRadiusTL := aValue;
   FBgRadiusTR := aValue;
   FBgRadiusBR := aValue;
   FBgRadiusBL := aValue;
   InvalidateClipChildrenPath;
   End;
End;

Procedure TNeoCoreControl.SetPropName(const aValue : String);
Begin
If FName <> aValue Then
   Begin
   UnregisterNamedControl(FName);
   FName := aValue;
   RegisterNamedControl;
   End;
End;

Procedure TNeoCoreControl.SetPropLayer(const aValue : TNeoLayer);
Begin
If FLayer <> aValue Then
   Begin
   FLayer := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.SetPropMargins(const aValue : TBounds);
Begin
FMargins.Assign(aValue);
If Assigned(FParent) And (FParent Is TNeoCoreControl) Then
   TNeoCoreControl(FParent).Realign;
DoChanged;
End;

Procedure TNeoCoreControl.SetPropPadding(const aValue : TBounds);
Begin
FPadding.Assign(aValue);
Realign;
DoChanged;
End;

Procedure TNeoCoreControl.SetPropAlign(const aValue : TNeoAlign);
Begin
If FAlign <> aValue Then
   Begin
   FAlign := aValue;
   If Assigned(FParent) And (FParent Is TNeoCoreControl) Then
      TNeoCoreControl(FParent).Realign;
   Realign;
   { Preserva bounds atuais e recalcula filhos ao sair de alinhamento automático }
   If aValue = TNeoAlign.None Then
      ForceAlign;
   End;
End;

Procedure TNeoCoreControl.SetPropAnchors(const aValue : TAnchors);
Begin
If FAnchors <> aValue Then
   Begin
   FAnchors := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreControl.Invalidate(Const aSender: TObject);
Begin
InvalidateControl;
End;

Procedure TNeoCoreControl.InvalidateControl;
Var
   LRender : TNeoCoreRender;
Begin
If InStamp Then Exit;
IsDirty := True;
LRender := GetRenderContext;
If LRender <> Nil Then
   LRender.NeedRedraw;
End;

Procedure TNeoCoreControl.InvalidateVisual;
Begin
InvalidateControl;
End;

Procedure TNeoCoreControl.SetRenderView(const aInView : Boolean);
Begin
If FInRenderView = aInView Then Exit;
FInRenderView := aInView;
RenderViewChanged(aInView);
End;

Procedure TNeoCoreControl.RenderViewChanged(const aInView : Boolean);
Begin
End;

Procedure TNeoCoreControl.Realign;
Begin
FNeedAlign := True;
{ Durante DoAlign, nao rebubble — evita relayout completo a cada frame }
If FInLayout Then Exit;
If Assigned(FParent) And (FParent Is TNeoCoreControl) Then
   TNeoCoreControl(FParent).NotifyChildNeedLayout;
If Not InStamp Then DoChanged;
End;

Procedure TNeoCoreControl.AlignChildIfNeeded(aChild : TNeoCoreControl);
Begin
If (aChild <> Nil) And aChild.FNeedAlign Then
   aChild.DoAlign;
End;

Function TNeoCoreControl.NeedsLayout : Boolean;
Begin
Result := FNeedAlign;
End;

Procedure TNeoCoreControl.NotifyChildNeedLayout;
Begin
If FNeedAlign Then Exit;
FNeedAlign := True;
If Assigned(FParent) And (FParent Is TNeoCoreControl) Then
   TNeoCoreControl(FParent).NotifyChildNeedLayout;
End;

Procedure TNeoCoreControl.BeginStamp; Begin FInStamp := True;  End;
Procedure TNeoCoreControl.EndStamp;   Begin FInStamp := False; End;

Function TNeoCoreControl.InStamp : Boolean;
Var
   LP : TObject;
Begin
If FInStamp Then Exit(True);
LP := FParent;
While LP <> Nil Do
   Begin
   If LP Is TNeoCoreControl Then
      Begin
      If TNeoCoreControl(LP).FInStamp Then Exit(True);
      LP := TNeoCoreControl(LP).FParent;
      End
   Else
      Break;
   End;
Result := False;
End;

Function TNeoCoreControl.MakeSnapshot(Const aWidth, aHeight : Integer) : TBitmap;
Var
   LControl : TNeoCoreControl;
Begin
Result := TBitmap.Create(aWidth, aHeight);
LControl := Self;
Result.SkiaDraw(
   Procedure(Const aCanvas : ISkCanvas)
   Begin
   LControl.BeginStamp;
   Try
      aCanvas.Clear(TAlphaColors.Null);
      LControl.PaintImage(aCanvas);
   Finally
      LControl.EndStamp;
      End;
   End);
End;

Function TNeoCoreControl.MakeSnapshotSkia(Const aWidth, aHeight : Integer) : ISkImage;
Var
   LSurface : ISkSurface;
Begin
LSurface := TSkSurface.MakeRaster(aWidth, aHeight);
If LSurface = Nil Then Exit(Nil);

BeginStamp;
Try
   LSurface.Canvas.Clear(TAlphaColors.Null);
   PaintImage(LSurface.Canvas);
Finally
   EndStamp;
   End;
Result := LSurface.MakeImageSnapshot;
End;

Function TNeoCoreControl.MakeSnapshotSkiaHiRes(Const aPixelMul : Integer) : ISkImage;
Var
   LMul, LW, LH : Integer;
   LSurface     : ISkSurface;
Begin
LMul := Max(1, aPixelMul);
LW   := Max(1, Round(PropWidth));
LH   := Max(1, Round(PropHeight));
LSurface := TSkSurface.MakeRaster(LW * LMul, LH * LMul);
If LSurface = Nil Then
   Exit(MakeSnapshotSkia(LW, LH));

BeginStamp;
Try
   LSurface.Canvas.Clear(TAlphaColors.Null);
   LSurface.Canvas.Scale(LMul, LMul);
   PaintImage(LSurface.Canvas);
Finally
   EndStamp;
   End;
Result := LSurface.MakeImageSnapshot;
End;

Procedure TNeoCoreControl.DoChanged;
Begin
Invalidate(Self);
End;

Procedure TNeoCoreControl.DoAbsoluteChanged;
Var
   LChild : TNeoCoreControl;
Begin
If Assigned(FChildren) Then
   For LChild In FChildren Do
      LChild.DoAbsoluteChanged;
End;

Procedure TNeoCoreControl.ApplyMargins(Var aRect : TRectF);
Begin
aRect.Left   := aRect.Left   + FMargins.Left;
aRect.Top    := aRect.Top    + FMargins.Top;
aRect.Right  := aRect.Right  - FMargins.Right;
aRect.Bottom := aRect.Bottom - FMargins.Bottom;
End;

Procedure TNeoCoreControl.DoChildAdded;
Begin
If FDestroying Or FAddingChildren Then Exit;
If Assigned(FOnChild) Then
   FOnChild();
End;

Procedure TNeoCoreControl.DoChildrenAdded;
Begin
If FDestroying Then Exit;
If Assigned(FOnChildren) Then
   FOnChildren();
End;

Procedure TNeoCoreControl.Resize;
Begin
InvalidateClipChildrenPath;
If Assigned(FAppScene) Then
   FScale := FAppScene.GetSceneScale
Else
   If Screen.DisplayCount > 0 Then
      FScale := Screen.Displays[0].Scale;
End;

Procedure TNeoCoreControl.ApplyPadding(Var aRect : TRectF);
Begin
aRect.Left   := aRect.Left   + FPadding.Left;
aRect.Top    := aRect.Top    + FPadding.Top;
aRect.Right  := aRect.Right  - FPadding.Right;
aRect.Bottom := aRect.Bottom - FPadding.Bottom;
End;

Procedure TNeoCoreControl.PaintChildren(Const aCanvas : ISkCanvas);
Var
   LCtrl          : TNeoCoreControl;
   LParentW       : Single;
   LParentH       : Single;
   LVisualX       : Single;
   LVisualY       : Single;
   LWarpX         : Single;
   LWarpY         : Single;
   LOverX         : Boolean;
   LOverY         : Boolean;
   LWarpPeriodW   : Single;
   LWarpPeriodH   : Single;
Begin
LParentW := PropWidth;
LParentH := PropHeight;

If FClipChildren Then
   Begin
   aCanvas.Save;
   If (FBgRadiusTL <> 0) Or(FBgRadiusTR <> 0) Or(FBgRadiusBL <> 0) Or(FBgRadiusBR <> 0) Then
      Begin
      EnsureClipChildrenPath;
      aCanvas.ClipPath(FClipChildrenPath, TSkClipOp.Intersect, True);
      End
   Else
      aCanvas.ClipRect(RectF(0, 0, LParentW, LParentH), TSkClipOp.Intersect, True);
   End;
Try
   If FSiblingShadowPass Then
      Begin
      { Passe 1: sombras externas de todos os irmãos antes de qualquer corpo }
      For LCtrl In FChildren Do
         Begin
         If Not LCtrl.IsVisible Then Continue;
         If Not LCtrl.FShouldPaint Then Continue;
         LWarpPeriodW := LCtrl.FWarpWidth;
         If LWarpPeriodW <= 0 Then LWarpPeriodW := LParentW;
         LVisualX     := LCtrl.PropX;
         LWarpPeriodH := LCtrl.FWarpHeight;
         If LWarpPeriodH <= 0 Then
            LWarpPeriodH := LParentH;
         LVisualY     := LCtrl.PropY;
         LOverX := LCtrl.FWarpX And (LVisualX + LCtrl.PropWidth  > LWarpPeriodW);
         LOverY := LCtrl.FWarpY And (LVisualY + LCtrl.PropHeight > LWarpPeriodH);
         LWarpX := LVisualX - LWarpPeriodW;
         LWarpY := LVisualY - LWarpPeriodH;

         aCanvas.Save;
         Try
            aCanvas.Translate(LVisualX, LVisualY);
            LCtrl.PaintShadow(aCanvas);
         Finally
            aCanvas.Restore;
            End;
         If LOverX Then
            Begin
            aCanvas.Save;
            Try
               aCanvas.Translate(LWarpX, LVisualY);
               LCtrl.PaintShadow(aCanvas);
            Finally
               aCanvas.Restore;
               End;
            End;
         If LOverY Then
            Begin
            aCanvas.Save;
            Try
               aCanvas.Translate(LVisualX, LWarpY);
               LCtrl.PaintShadow(aCanvas);
            Finally
               aCanvas.Restore;
               End;
            End;
         If LOverX And LOverY Then
            Begin
            aCanvas.Save;
            Try
               aCanvas.Translate(LWarpX, LWarpY);
               LCtrl.PaintShadow(aCanvas);
            Finally
               aCanvas.Restore;
               End;
            End;
         End;
      End;

   For LCtrl In FChildren Do
      Begin
      If Not LCtrl.IsVisible Then Continue;
      If Not LCtrl.FShouldPaint Then Continue;
      LWarpPeriodW := LCtrl.FWarpWidth;
      If LWarpPeriodW <= 0 Then LWarpPeriodW := LParentW;
      LVisualX     := LCtrl.PropX;
      LWarpPeriodH := LCtrl.FWarpHeight;
      If LWarpPeriodH <= 0 Then
         LWarpPeriodH := LParentH;
      LVisualY     := LCtrl.PropY;
      LOverX := LCtrl.FWarpX And (LVisualX + LCtrl.PropWidth  > LWarpPeriodW);
      LOverY := LCtrl.FWarpY And (LVisualY + LCtrl.PropHeight > LWarpPeriodH);
      LWarpX := LVisualX - LWarpPeriodW;
      LWarpY := LVisualY - LWarpPeriodH;
      LCtrl.FInWarp := LOverX Or LOverY;
      If LCtrl.FInWarp Then
         Begin
         If LOverX Then LCtrl.FWarpBounds.Left := LWarpX Else LCtrl.FWarpBounds.Left := LVisualX;
         If LOverY Then LCtrl.FWarpBounds.Top  := LWarpY Else LCtrl.FWarpBounds.Top  := LVisualY;
         LCtrl.FWarpBounds.Right  := LCtrl.FWarpBounds.Left + LCtrl.PropWidth;
         LCtrl.FWarpBounds.Bottom := LCtrl.FWarpBounds.Top  + LCtrl.PropHeight;
         End;
      If FSiblingShadowPass Then
         LCtrl.FExternalShadowHandled := True;
      Try
         aCanvas.Save;
         Try
            aCanvas.Translate(LVisualX, LVisualY);
            LCtrl.Paint(aCanvas);
         Finally
            aCanvas.Restore;
            End;
         If LOverX Then
            Begin
            aCanvas.Save;
            Try
               aCanvas.Translate(LWarpX, LVisualY);
               LCtrl.Paint(aCanvas);
            Finally
               aCanvas.Restore;
               End;
            End;
         If LOverY Then
            Begin
            aCanvas.Save;
            Try
               aCanvas.Translate(LVisualX, LWarpY);
               LCtrl.Paint(aCanvas);
            Finally
               aCanvas.Restore;
               End;
            End;
         If LOverX And LOverY Then
            Begin
            aCanvas.Save;
            Try
               aCanvas.Translate(LWarpX, LWarpY);
               LCtrl.Paint(aCanvas);
            Finally
               aCanvas.Restore;
               End;
            End;
      Finally
         If FSiblingShadowPass Then
            LCtrl.FExternalShadowHandled := False;
         End;
      End;
Finally
   If FClipChildren Then
      aCanvas.Restore;
   End;
End;

Procedure TNeoCoreControl.PaintShadow(Const aCanvas : ISkCanvas);
Begin
{ Para ser sobrescrito por controles que projetam sombra externa }
End;

Function TNeoCoreControl.UnifiedShadows(Const aValue : Boolean = True) : TNeoCoreControl;
Begin
FSiblingShadowPass := aValue;
InvalidateControl;
Result := Self;
End;

Procedure TNeoCoreControl.PaintBackground(Const aCanvas : ISkCanvas);
Begin
{ Para ser sobrescrito }
End;

Procedure TNeoCoreControl.PaintMidground(Const aCanvas : ISkCanvas);
Begin
{ Para ser sobrescrito }
End;

Procedure TNeoCoreControl.PaintForeground(Const aCanvas : ISkCanvas);
Begin
{ Para ser sobrescrito }
End;

Procedure TNeoCoreControl.Paint(const aCanvas : ISkCanvas);
Var
   LBounds : TRectF;
Begin
If Not PropVisible  Then Exit;
If Not FShouldPaint Then Exit;

TNeoCoreControl.NotePaintCall;

If PropOpacity <= 0 Then
   Begin
   FIsDirty := False;
   Exit;
   End;

{$IFNDEF MSWINDOWS}
If (GetRenderContext <> Nil) And (FLayer <> GetRenderContext.CurrentLayerFilter) Then
   Begin
   PaintChildren(aCanvas);
   Exit;
   End;
{$ENDIF}

If PropOpacity < 0.999 Then
   Begin
   FOpacityPaint.AlphaF    := PropOpacity;
   FOpacityPaint.AntiAlias := True;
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
   PaintBackground(aCanvas);
   PaintMidground (aCanvas);
   PaintChildren  (aCanvas);
   PaintForeground(aCanvas);
Finally
   aCanvas.Restore;
   End;

FIsDirty := False;
End;

Function TNeoCoreControl.PaintsOwnChildren : Boolean;
Begin
Result := False;
End;

Procedure TNeoCoreControl.SetPropWidth(const aValue : Single);
Var
   LRect : TRectF;
Begin
If Not SameValue(FBounds.Width, aValue) Then
   Begin
   LRect := FBounds;
   LRect.Width := aValue;
   SetBounds(LRect);
   If (FParent <> Nil) And (FParent Is TNeoCoreControl) Then
      TNeoCoreControl(FParent).Realign;
   End;
End;

Procedure TNeoCoreControl.SetPropHeight(const aValue : Single);
Var
   LRect : TRectF;
Begin
If Not SameValue(FBounds.Height, aValue) Then
   Begin
   LRect := FBounds;
   LRect.Height := aValue;
   SetBounds(LRect);
   If (FParent <> Nil) And (FParent Is TNeoCoreControl) Then
      TNeoCoreControl(FParent).Realign;
   End;
End;

Function TNeoCoreControl.GetPropX : Single;
Begin
Result := FBounds.Left;
End;

Procedure TNeoCoreControl.SetPropX(const aValue : Single);
Var
   LRect      : TRectF;
   LNormalized : Single;
   LPeriod     : Single;
Begin
If FDestroying Then Exit;
LNormalized := aValue;
If FWarpX Then
   Begin
   LPeriod := FWarpWidth;
   If (LPeriod <= 0) And (FParent <> Nil) And (FParent Is TNeoCoreControl) Then
      LPeriod := TNeoCoreControl(FParent).PropWidth;
   
   If LPeriod > 0 Then
      LNormalized := LNormalized - (Floor(LNormalized / LPeriod) * LPeriod);
   End;

If Not SameValue(FBounds.Left, LNormalized) Then
   Begin
   LRect := FBounds;
   LRect.SetLocation(LNormalized, LRect.Location.Y);
   SetBounds(LRect);
   End;
End;

Function TNeoCoreControl.GetPropY : Single;
Begin
Result := FBounds.Top;
End;

Procedure TNeoCoreControl.SetPropY(const aValue : Single);
Var
   LRect       : TRectF;
   LNormalized : Single;
   LPeriod     : Single;
Begin
If FDestroying Then Exit;
LNormalized := aValue;
If FWarpY Then
   Begin
   LPeriod := FWarpHeight;
   If (LPeriod <= 0) And (FParent <> Nil) And (FParent Is TNeoCoreControl) Then
      LPeriod := TNeoCoreControl(FParent).PropHeight;
   
   If LPeriod > 0 Then
      LNormalized := LNormalized - (Floor(LNormalized / LPeriod) * LPeriod);
   End;

If Not SameValue(FBounds.Top, LNormalized) Then
   Begin
   LRect := FBounds;
   LRect.SetLocation(LRect.Location.X, LNormalized);
   SetBounds(LRect);
   End;
End;

procedure TNeoCoreControl.SetWarpBounds(const Value: TRectF);
begin
FWarpBounds := Value;
end;

Function TNeoCoreControl.GetPropHeight : Single;
Begin
Result := FBounds.Height;
End;

Function TNeoCoreControl.GetPropWidth : Single;
Begin
Result := FBounds.Width;
End;

Function TNeoCoreControl.GetPropCenterX : Single;
Begin
Result := FBounds.Left + FBounds.Width / 2;
End;

Function TNeoCoreControl.GetPropCenterY : Single;
Begin
Result := FBounds.Top + FBounds.Height / 2;
End;

Procedure TNeoCoreControl.SetPropCenterX(Const aValue : Single);
Begin
SetPropX(aValue - FBounds.Width / 2);
End;

Procedure TNeoCoreControl.SetPropCenterY(Const aValue : Single);
Begin
SetPropY(aValue - FBounds.Height / 2);
End;

procedure TNeoCoreControl.CancelDirty;
begin
IsDirty := False;
end;

Function TNeoCoreControl.CanFocus : Boolean;
Begin
Result := False;
End;

Function TNeoCoreControl.UsesContentWidth : Boolean;
Begin
Result := False;
End;

Procedure TNeoCoreControl.DoAlign;
Var
   LHostRect  : TRectF;
   LWorkRect  : TRectF;
   LChild     : TNeoCoreControl;
   LChildRect : TRectF;
   LMargins   : TRectF;
   LW, LH, LX, LY : Single;
Begin
If Not FNeedAlign Then Exit;
FNeedAlign  := False;
FInLayout   := True;
Try
   { LHostRect = area do pai (com Padding), independente dos irmaos.
     LWorkRect = area restante apos Top/Bottom/Left/Right/Most* (so Client). }
   LHostRect := RectF(0, 0, PropWidth, PropHeight);
   ApplyPadding(LHostRect);
   LWorkRect := LHostRect;
   // 1. Alinhamentos Most
   For LChild In FChildren Do
      Begin
      If (LChild = Nil) Or LChild.FDestroying Or (LChild.FMargins = Nil) Then Continue;
      If Not LChild.IsVisible Then Continue;
      LMargins := RectF(LChild.PropMargins.Left, LChild.PropMargins.Top, LChild.PropMargins.Right, LChild.PropMargins.Bottom);
      Case LChild.PropAlign of
         TNeoAlign.MostTop:
            Begin
            If Not LChild.UsesContentWidth Then
               LChild.PropWidth := LWorkRect.Width - LMargins.Left - LMargins.Right;
            AlignChildIfNeeded(LChild);
            If LChild.UsesContentWidth Then
               LW := LChild.PropWidth
            Else
               LW := LWorkRect.Width - LMargins.Left - LMargins.Right;
            LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LWorkRect.Top + LMargins.Top, LWorkRect.Left + LMargins.Left + LW, LWorkRect.Top + LMargins.Top + LChild.PropHeight));
            LWorkRect.Top := LWorkRect.Top + LChild.PropHeight + LMargins.Top + LMargins.Bottom;
            End;
         TNeoAlign.MostBottom:
            Begin
            If Not LChild.UsesContentWidth Then
               LChild.PropWidth := LWorkRect.Width - LMargins.Left - LMargins.Right;
            AlignChildIfNeeded(LChild);
            If LChild.UsesContentWidth Then
               LW := LChild.PropWidth
            Else
               LW := LWorkRect.Width - LMargins.Left - LMargins.Right;
            LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LWorkRect.Bottom - LMargins.Bottom - LChild.PropHeight, LWorkRect.Left + LMargins.Left + LW, LWorkRect.Bottom - LMargins.Bottom));
            LWorkRect.Bottom := LWorkRect.Bottom - LChild.PropHeight - LMargins.Top - LMargins.Bottom;
            End;
         TNeoAlign.MostLeft:
            Begin
            LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LWorkRect.Top + LMargins.Top, LWorkRect.Left + LMargins.Left + LChild.PropWidth, LWorkRect.Bottom - LMargins.Bottom));
            AlignChildIfNeeded(LChild);
            LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LWorkRect.Top + LMargins.Top, LWorkRect.Left + LMargins.Left + LChild.PropWidth, LWorkRect.Bottom - LMargins.Bottom));
            LWorkRect.Left := LWorkRect.Left + LChild.PropWidth + LMargins.Left + LMargins.Right;
            End;
         TNeoAlign.MostRight:
            Begin
            LChild.SetBounds(RectF(LWorkRect.Right - LMargins.Right - LChild.PropWidth, LWorkRect.Top + LMargins.Top, LWorkRect.Right - LMargins.Right, LWorkRect.Bottom - LMargins.Bottom));
            AlignChildIfNeeded(LChild);
            LChild.SetBounds(RectF(LWorkRect.Right - LMargins.Right - LChild.PropWidth, LWorkRect.Top + LMargins.Top, LWorkRect.Right - LMargins.Right, LWorkRect.Bottom - LMargins.Bottom));
            LWorkRect.Right := LWorkRect.Right - LChild.PropWidth - LMargins.Left - LMargins.Right;
            End;
         End;
      End;

   // 2. Alinhamentos Standard
   For LChild In FChildren Do
      Begin
      If (LChild = Nil) Or LChild.FDestroying Or (LChild.FMargins = Nil) Then Continue;
      If Not LChild.IsVisible Then Continue;
      LMargins := RectF(LChild.PropMargins.Left, LChild.PropMargins.Top, LChild.PropMargins.Right, LChild.PropMargins.Bottom);
      Case LChild.PropAlign of
         TNeoAlign.Top:
            Begin
            { Largura antes do filho: AutoHeight mede o texto com a largura final e só então a altura entra no empilhamento. }
            If Not LChild.UsesContentWidth Then
               LChild.PropWidth := LWorkRect.Width - LMargins.Left - LMargins.Right;
            AlignChildIfNeeded(LChild);
            If LChild.UsesContentWidth Then
               LW := LChild.PropWidth
            Else
               LW := LWorkRect.Width - LMargins.Left - LMargins.Right;
            LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LWorkRect.Top + LMargins.Top, LWorkRect.Left + LMargins.Left + LW, LWorkRect.Top + LMargins.Top + LChild.PropHeight));
            LWorkRect.Top := LWorkRect.Top + LChild.PropHeight + LMargins.Top + LMargins.Bottom;
            End;
         TNeoAlign.Bottom:
            Begin
            If Not LChild.UsesContentWidth Then
               LChild.PropWidth := LWorkRect.Width - LMargins.Left - LMargins.Right;
            AlignChildIfNeeded(LChild);
            If LChild.UsesContentWidth Then
               LW := LChild.PropWidth
            Else
               LW := LWorkRect.Width - LMargins.Left - LMargins.Right;
            LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LWorkRect.Bottom - LMargins.Bottom - LChild.PropHeight, LWorkRect.Left + LMargins.Left + LW, LWorkRect.Bottom - LMargins.Bottom));
            LWorkRect.Bottom := LWorkRect.Bottom - LChild.PropHeight - LMargins.Top - LMargins.Bottom;
            End;
         TNeoAlign.Left:
            Begin
            LH := LWorkRect.Height - LMargins.Top - LMargins.Bottom;
            LY := LWorkRect.Top + LMargins.Top;
            { Bounds (altura final) ANTES do DoAlign do filho — AutoWidth/MediaControl dependem disso. }
            LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LY, LWorkRect.Left + LMargins.Left + LChild.PropWidth, LY + LH));
            AlignChildIfNeeded(LChild);
            { Recoloca se o filho mudou PropWidth (AutoWidth). }
            LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LY, LWorkRect.Left + LMargins.Left + LChild.PropWidth, LY + LH));
            LWorkRect.Left := LWorkRect.Left + LChild.PropWidth + LMargins.Left + LMargins.Right;
            End;
         TNeoAlign.Right:
            Begin
            LH := LWorkRect.Height - LMargins.Top - LMargins.Bottom;
            LY := LWorkRect.Top + LMargins.Top;
            LChild.SetBounds(RectF(LWorkRect.Right - LMargins.Right - LChild.PropWidth, LY, LWorkRect.Right - LMargins.Right, LY + LH));
            AlignChildIfNeeded(LChild);
            LChild.SetBounds(RectF(LWorkRect.Right - LMargins.Right - LChild.PropWidth, LY, LWorkRect.Right - LMargins.Right, LY + LH));
            LWorkRect.Right := LWorkRect.Right - LChild.PropWidth - LMargins.Left - LMargins.Right;
            End;
         End;
      End;

   // 3. Client = restante; Contents/Center* = sempre o pai inteiro (LHostRect)
   For LChild In FChildren Do
      Begin
      If (LChild = Nil) Or LChild.FDestroying Or (LChild.FMargins = Nil) Then Continue;
      If Not LChild.IsVisible Then Continue;
      LMargins := RectF(LChild.PropMargins.Left, LChild.PropMargins.Top, LChild.PropMargins.Right, LChild.PropMargins.Bottom);
      Case LChild.PropAlign of
         TNeoAlign.Client:
            Begin
            If LChild.UsesContentWidth Then
               Begin
               AlignChildIfNeeded(LChild);
               LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LWorkRect.Top + LMargins.Top, LWorkRect.Left + LMargins.Left + LChild.PropWidth, LWorkRect.Top + LMargins.Top + LChild.PropHeight));
               End
            Else
               Begin
               LChild.SetBounds(RectF(LWorkRect.Left + LMargins.Left, LWorkRect.Top + LMargins.Top, LWorkRect.Right - LMargins.Right, LWorkRect.Bottom - LMargins.Bottom));
               AlignChildIfNeeded(LChild);
               End;
            End;
         TNeoAlign.Contents:
            Begin
            { Overlay no pai — ignora irmaos Left/Right/Top/Bottom/Most*. }
            If LChild.UsesContentWidth Then
               Begin
               AlignChildIfNeeded(LChild);
               LChild.SetBounds(RectF(LHostRect.Left + LMargins.Left, LHostRect.Top + LMargins.Top, LHostRect.Left + LMargins.Left + LChild.PropWidth, LHostRect.Top + LMargins.Top + LChild.PropHeight));
               End
            Else
               Begin
               LChild.SetBounds(RectF(LHostRect.Left + LMargins.Left, LHostRect.Top + LMargins.Top,
                  LHostRect.Right - LMargins.Right, LHostRect.Bottom - LMargins.Bottom));
               AlignChildIfNeeded(LChild);
               End;
            End;
         TNeoAlign.Center:
            Begin
            LW := LChild.PropWidth;  LH := LChild.PropHeight;
            LX := LHostRect.Left + (LHostRect.Width  - LW) / 2 + (LMargins.Left - LMargins.Right) / 2;
            LY := LHostRect.Top  + (LHostRect.Height - LH) / 2 + (LMargins.Top  - LMargins.Bottom) / 2;
            LChild.SetBounds(RectF(LX, LY, LX + LW, LY + LH));
            AlignChildIfNeeded(LChild);
            End;
         TNeoAlign.VertCenter:
            Begin
            LW := LChild.PropWidth;  LH := LChild.PropHeight;
            LX := LHostRect.Left + LMargins.Left;
            LY := LHostRect.Top  + (LHostRect.Height - LH) / 2 + (LMargins.Top  - LMargins.Bottom) / 2;
            LChild.SetBounds(RectF(LX, LY, LX + LW, LY + LH));
            AlignChildIfNeeded(LChild);
            End;
         TNeoAlign.HorzCenter:
            Begin
            LW := LChild.PropWidth;  LH := LChild.PropHeight;
            LX := LHostRect.Left + (LHostRect.Width - LW) / 2 + (LMargins.Left - LMargins.Right) / 2;
            LY := LHostRect.Top  + LMargins.Top;
            LChild.SetBounds(RectF(LX, LY, LX + LW, LY + LH));
            AlignChildIfNeeded(LChild);
            End;
         End;
      End;

   // 4. Anchors
   If (FPreviousWidth > 0) And (FPreviousHeight > 0) Then
      Begin
      For LChild In FChildren Do
         Begin
         If LChild.IsVisible And (LChild.PropAlign = TNeoAlign.None) Then
            Begin
            LChildRect := LChild.PropBounds;
            If [TAnchorKind.akLeft, TAnchorKind.akRight] <= LChild.PropAnchors Then
               LChildRect.Right := LChildRect.Right + (PropWidth - FPreviousWidth)
            Else If TAnchorKind.akRight In LChild.PropAnchors Then
               Begin
               LChildRect.Left  := LChildRect.Left  + (PropWidth - FPreviousWidth);
               LChildRect.Right := LChildRect.Right + (PropWidth - FPreviousWidth);
               End;
            If [TAnchorKind.akTop, TAnchorKind.akBottom] <= LChild.PropAnchors Then
               LChildRect.Bottom := LChildRect.Bottom + (PropHeight - FPreviousHeight)
            Else If TAnchorKind.akBottom In LChild.PropAnchors Then
               Begin
               LChildRect.Top    := LChildRect.Top    + (PropHeight - FPreviousHeight);
               LChildRect.Bottom := LChildRect.Bottom + (PropHeight - FPreviousHeight);
               End;
            LChild.SetBounds(LChildRect);
            End;
         End;
      End;

   // 5. Filhos com posição manual — layout interno só se pendente
   For LChild In FChildren Do
      Begin
      If LChild.IsVisible And (LChild.PropAlign = TNeoAlign.None) Then
         AlignChildIfNeeded(LChild);
      End;

   FPreviousWidth  := PropWidth;
   FPreviousHeight := PropHeight;

Finally
   FInLayout := False;
   End;
End;

Function TNeoCoreControl.IsTransparentContent : Boolean;
Begin
Result := False;
End;

Function TNeoCoreControl.IsOpaquePaintOccluder : Boolean;
Begin
Result := False;
End;

Function TNeoCoreControl.IsVisible: Boolean;
Begin
Result := PropVisible; // Original implementation, assuming PropHitTest was a typo in the instruction
End;

Function TNeoCoreControl.IsHitable: Boolean;
Begin
Result := PropHitTest And PropEnabled;
End;

{ TNeoCoreControl — Métodos Fluentes Estilo Flutter }

Function TNeoCoreControl.X(aV : Single) : TNeoCoreControl;
Begin
PropX  := aV;
Result := Self;
End;

Function TNeoCoreControl.Y(aV : Single) : TNeoCoreControl;
Begin
PropY  := aV;
Result := Self;
End;

Function TNeoCoreControl.Width(aV : Single) : TNeoCoreControl;
Begin
PropWidth := aV;
Result    := Self;
End;

Function TNeoCoreControl.Height(aV : Single) : TNeoCoreControl;
Begin
PropHeight := aV;
Result     := Self;
End;

Function TNeoCoreControl.Size(aW, aH : Single) : TNeoCoreControl;
Begin
PropWidth  := aW;
PropHeight := aH;
Result     := Self;
End;

function TNeoCoreControl.Tag: NativeInt;
begin
Result := FTag;
end;

function TNeoCoreControl.Tag(aV: NativeInt): TNeoCoreControl;
begin
FTag    := aV;
Result  := Self;
end;

function TNeoCoreControl.TagString: String;
begin
Result := FTagString;
end;

function TNeoCoreControl.TagString(const aV: String): TNeoCoreControl;
begin
FTagString := aV;
Result     := Self;
end;

function TNeoCoreControl.TagObject: TNeoCoreControl;
begin
Result := FTagObject;
end;

function TNeoCoreControl.TagObject(aV: TNeoCoreControl): TNeoCoreControl;
begin
FTagObject := aV;
Result      := Self;
end;

function TNeoCoreControl.TagFloat: Single;
begin
Result := FTagFloat;
end;

function TNeoCoreControl.TagFloat(aV: Single): TNeoCoreControl;
begin
FTagFloat := aV;
Result    := Self;
end;

Function TNeoCoreControl.OnResize(aProc : TProc) : TNeoCoreControl;
Begin
FOnResize := aProc;
Result    := Self;
End;

Function TNeoCoreControl.OnChild(aProc : TProc) : TNeoCoreControl;
Begin
FOnChild := aProc;
Result   := Self;
End;

Function TNeoCoreControl.OnChildren(aProc : TProc) : TNeoCoreControl;
Begin
FOnChildren := aProc;
Result      := Self;
End;

Function TNeoCoreControl.Name(aV : String) : TNeoCoreControl;
Begin
PropName := aV;
Result   := Self;
End;

Function TNeoCoreControl.FindByName(Const aName : String) : TNeoCoreControl;
Var
   LChild  : TNeoCoreControl;
   LResult : TNeoCoreControl;
Begin
Result := Nil;
For LChild In FChildren Do
   Begin
   If LChild.FName = aName Then
      Begin
      Result := LChild;
      Exit;
      End;
   LResult := LChild.FindByName(aName);
   If LResult <> Nil Then
      Begin
      Result := LResult;
      Exit;
      End;
   End;
End;

Function TNeoCoreControl.FindByName<T>(Const aName : String) : T;
Var
   LFound : TNeoCoreControl;
Begin
Result := Nil;
LFound := FindByName(aName);
If (LFound <> Nil) And (LFound Is T) Then
   Result := T(LFound);
End;

Class Function TNeoCoreControl.LookupNamed(Const aName : String) : TNeoCoreControl;
Var
   LRender : TNeoCoreRender;
   LNames  : TArray<String>;
   I       : Integer;
Begin
If aName = '' Then
   Raise Exception.Create('Nome do controle vazio.');
If aName.Contains('.') Then
   LNames := aName.Split(['.'])
Else
   LNames := [aName];
LRender := ActiveRender;
If LRender = Nil Then
   Raise Exception.Create('Controle não encontrado: ' + aName);
System.TMonitor.Enter(LRender.NamedControls);
Try
   If Not LRender.NamedControls.TryGetValue(LNames[0], Result) Then
      Result := Nil;
   If Result = Nil Then
      Raise Exception.Create('Controle não encontrado: ' + aName);
   For I := 1 To High(LNames) Do
      Begin
      Result := Result.FindByName(LNames[I]);
      If Result = Nil Then
         Raise Exception.Create('Controle não encontrado: ' + aName);
      End;
Finally
   System.TMonitor.Exit(LRender.NamedControls);
   End;
End;

procedure TNeoCoreControl.ForceAlign;
begin
FNeedAlign := True;
DoAlign;
end;

Function TNeoCoreControl.Pos(aX, aY : Single) : TNeoCoreControl;
Begin
PropX  := aX;
PropY  := aY;
Result := Self;
End;

Function TNeoCoreControl.Bounds(aX, aY, aW, aH : Single) : TNeoCoreControl;
Begin
SetBounds(RectF(aX, aY, aX + aW, aY + aH));
Result := Self;
End;

Function TNeoCoreControl.CenterX(aV : Single) : TNeoCoreControl;
Begin
PropCenterX := aV;
Result      := Self;
End;

Function TNeoCoreControl.CenterY(aV : Single) : TNeoCoreControl;
Begin
PropCenterY := aV;
Result      := Self;
End;

Function TNeoCoreControl.Align : TNeoAlignPicker<TNeoCoreControl>;
Begin
Result := TNeoAlignPicker<TNeoCoreControl>.Create(
   Procedure(aValue : TNeoAlign)
   Begin
   Self.PropAlign := aValue;
   End, Self);
End;

Constructor TNeoAlignPicker<T>.Create(aApply : TProc<TNeoAlign>; aBack : T);
Begin
Inherited Create;
FApply := aApply;
FBack  := aBack;
End;

Function TNeoAlignPicker<T>.Pick(aValue : TNeoAlign) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
Free;
End;

Function TNeoAlignPicker<T>.None : T;
Begin
Result := Pick(TNeoAlign.None);
End;

Function TNeoAlignPicker<T>.Top : T;
Begin
Result := Pick(TNeoAlign.Top);
End;

Function TNeoAlignPicker<T>.Bottom : T;
Begin
Result := Pick(TNeoAlign.Bottom);
End;

Function TNeoAlignPicker<T>.Left : T;
Begin
Result := Pick(TNeoAlign.Left);
End;

Function TNeoAlignPicker<T>.Right : T;
Begin
Result := Pick(TNeoAlign.Right);
End;

Function TNeoAlignPicker<T>.MostTop : T;
Begin
Result := Pick(TNeoAlign.MostTop);
End;

Function TNeoAlignPicker<T>.MostBottom : T;
Begin
Result := Pick(TNeoAlign.MostBottom);
End;

Function TNeoAlignPicker<T>.MostLeft : T;
Begin
Result := Pick(TNeoAlign.MostLeft);
End;

Function TNeoAlignPicker<T>.MostRight : T;
Begin
Result := Pick(TNeoAlign.MostRight);
End;

Function TNeoAlignPicker<T>.Client : T;
Begin
Result := Pick(TNeoAlign.Client);
End;

Function TNeoAlignPicker<T>.Contents : T;
Begin
Result := Pick(TNeoAlign.Contents);
End;

Function TNeoAlignPicker<T>.Center : T;
Begin
Result := Pick(TNeoAlign.Center);
End;

Function TNeoAlignPicker<T>.VertCenter : T;
Begin
Result := Pick(TNeoAlign.VertCenter);
End;

Function TNeoAlignPicker<T>.HorzCenter : T;
Begin
Result := Pick(TNeoAlign.HorzCenter);
End;

Function TNeoCoreControl.Opacity(aV : Single) : TNeoCoreControl;
Begin
PropOpacity := aV;
Result      := Self;
End;

Function TNeoCoreControl.RotationAngle(Const aValue : Single) : TNeoCoreControl;
Begin
PropRotationAngle := aValue;
Result := Self;
End;

Function TNeoCoreControl.RotationCenter(const aX, aY : Single) : TNeoCoreControl;
Begin
PropRotationCenterX := aX;
PropRotationCenterY := aY;
Result := Self;
End;

Function TNeoCoreControl.RotationX(const aValue : Single) : TNeoCoreControl;
Begin
PropRotationX := aValue;
Result := Self;
End;

Function TNeoCoreControl.RotationY(const aValue : Single) : TNeoCoreControl;
Begin
PropRotationY := aValue;
Result := Self;
End;

Function TNeoCoreControl.RotationCenter3D(const aX, aY : Single) : TNeoCoreControl;
Begin
PropRotationCenter3DX := aX;
PropRotationCenter3DY := aY;
Result := Self;
End;

Function TNeoCoreControl.Perspective(const aDistance : Single) : TNeoCoreControl;
Begin
PropPerspective := aDistance;
Result := Self;
End;

Function TNeoCoreControl.Visible(aV : Boolean) : TNeoCoreControl;
Begin
PropVisible := aV;
Result      := Self;
End;

Function TNeoCoreControl.Enabled(aV : Boolean = True) : TNeoCoreControl;
Begin
PropEnabled := aV;
Result      := Self;
End;

Function TNeoCoreControl.HitTest(aV : Boolean) : TNeoCoreControl;
Begin
PropHitTest := aV;
Result      := Self;
End;

Function TNeoCoreControl.Padding(aV : Single) : TNeoCoreControl;
Begin
FPadding.Left   := aV;
FPadding.Top    := aV;
FPadding.Right  := aV;
FPadding.Bottom := aV;
Realign;
DoChanged;
Result := Self;
End;

Function TNeoCoreControl.Padding(aL, aT, aR, aB : Single) : TNeoCoreControl;
Begin
FPadding.Left   := aL;
FPadding.Top    := aT;
FPadding.Right  := aR;
FPadding.Bottom := aB;
Realign;
DoChanged;
Result := Self;
End;

Function TNeoCoreControl.Margins(aV : Single) : TNeoCoreControl;
Begin
FMargins.Left   := aV;
FMargins.Top    := aV;
FMargins.Right  := aV;
FMargins.Bottom := aV;
If Assigned(FParent) And (FParent Is TNeoCoreControl) Then
   TNeoCoreControl(FParent).Realign;
DoChanged;
Result := Self;
End;

Function TNeoCoreControl.Margins(aL, aT, aR, aB : Single) : TNeoCoreControl;
Begin
FMargins.Left   := aL;
FMargins.Top    := aT;
FMargins.Right  := aR;
FMargins.Bottom := aB;
If Assigned(FParent) And (FParent Is TNeoCoreControl) Then
   TNeoCoreControl(FParent).Realign;
DoChanged;
Result := Self;
End;

Function TNeoCoreControl.WarpX(aV : Boolean) : TNeoCoreControl;
Begin
FWarpX := aV;
If FWarpX Then SetPropX(PropX); // Dispara normalização imediata
Result := Self;
End;

Function TNeoCoreControl.WarpY(aV : Boolean) : TNeoCoreControl;
Begin
FWarpY := aV;
If FWarpY Then SetPropY(PropY); // Dispara normalização imediata
Result := Self;
End;

Function TNeoCoreControl.WarpWidth(aV : Single) : TNeoCoreControl;
Begin
FWarpWidth := aV;
Result     := Self;
End;

Function TNeoCoreControl.WarpHeight(aV : Single) : TNeoCoreControl;
Begin
FWarpHeight := aV;
Result      := Self;
End;

function TNeoCoreControl.ClipChildren(aV: Boolean): TNeoCoreControl;
begin
Result := Self;
PropClipChildren := aV;
end;

Function TNeoCoreControl.AnchorLeft(const aValue : Boolean) : TNeoCoreControl;
Var
   LAnchors : TAnchors;
Begin
LAnchors := FAnchors;
If aValue Then
   Include(LAnchors, TAnchorKind.akLeft)
Else
   Exclude(LAnchors, TAnchorKind.akLeft);
SetPropAnchors(LAnchors);
Result := Self;
End;

Function TNeoCoreControl.AnchorTop(const aValue : Boolean) : TNeoCoreControl;
Var
   LAnchors : TAnchors;
Begin
LAnchors := FAnchors;
If aValue Then
   Include(LAnchors, TAnchorKind.akTop)
Else
   Exclude(LAnchors, TAnchorKind.akTop);
SetPropAnchors(LAnchors);
Result := Self;
End;

Function TNeoCoreControl.AnchorRight(const aValue : Boolean) : TNeoCoreControl;
Var
   LAnchors : TAnchors;
Begin
LAnchors := FAnchors;
If aValue Then
   Include(LAnchors, TAnchorKind.akRight)
Else
   Exclude(LAnchors, TAnchorKind.akRight);
SetPropAnchors(LAnchors);
Result := Self;
End;

Function TNeoCoreControl.AnchorBottom(const aValue : Boolean) : TNeoCoreControl;
Var
   LAnchors : TAnchors;
Begin
LAnchors := FAnchors;
If aValue Then
   Include(LAnchors, TAnchorKind.akBottom)
Else
   Exclude(LAnchors, TAnchorKind.akBottom);
SetPropAnchors(LAnchors);
Result := Self;
End;

{ TNeoFocusedControl }

Constructor TNeoFocusedControl.Create;
Begin
Inherited;
FCanFocus       := True;
FTabStop        := True;
FTabOrder       := -1;
End;

Function TNeoFocusedControl.GetFocused : Boolean;
Begin
Result := FFocused;
End;

Procedure TNeoFocusedControl.SetFocus;
Begin
If TouchManager.FocusedControl <> Self Then
   Begin
   TouchManager.SetFocus(Self);
   Exit;
   End;

FFocused := True;
Invalidate(Self);
End;

Procedure TNeoFocusedControl.KillFocus;
Begin
FFocused := False;
Invalidate(Self);
End;

Function TNeoFocusedControl.CanFocus : Boolean;
Begin
Result := IsVisible And IsHitable And PropEnabled And FCanFocus;
End;

Function TNeoCoreControl.GetRenderContext : TNeoCoreRender;
Var
   LForm : INeoForm;
   LNode : TObject;
Begin
{ O formulário do wizard não é o MainForm da IDE. A lista de hit-test
  fica no container deste controle. }
If FRenderContext <> Nil Then
   Exit(FRenderContext);
LNode := FParent;
While LNode <> Nil Do
   Begin
   If LNode Is TNeoCoreControl Then
      Begin
      If TNeoCoreControl(LNode).FRenderContext <> Nil Then
         Exit(TNeoCoreControl(LNode).FRenderContext);
      LNode := TNeoCoreControl(LNode).FParent;
      End
   Else
      Break;
   End;
Result := ActiveRender;
If Result <> Nil Then
   Exit;
Supports(Application.MainForm, INeoForm, LForm);
If Assigned(LForm) Then
   Result := LForm.GetRender As TNeoCoreRender
Else
   Result := Nil;
End;

Procedure TNeoCoreControl.SetRenderContext(const aValue: TNeoCoreRender);
Begin
If FRenderContext <> aValue Then
   Begin
   UnregisterNamedControl(FName);
   FRenderContext := aValue;
   RegisterNamedControl;
   End;
End;

Procedure TNeoCoreControl.RegisterNamedControl;
Var
   LRender : TNeoCoreRender;
Begin
If FName = '' Then Exit;
LRender := ResolveNamedControlsRender(Self);
If LRender = Nil Then Exit;
System.TMonitor.Enter(LRender.NamedControls);
Try
   LRender.NamedControls.AddOrSetValue(FName, Self);
Finally
   System.TMonitor.Exit(LRender.NamedControls);
   End;
End;

Procedure TNeoCoreControl.UnregisterNamedControl(const aName: String);
Var
   LRender : TNeoCoreRender;
   LCtrl   : TNeoCoreControl;
Begin
If aName = '' Then Exit;
LRender := ResolveNamedControlsRender(Self);
If LRender = Nil Then Exit;
System.TMonitor.Enter(LRender.NamedControls);
Try
   If LRender.NamedControls.TryGetValue(aName, LCtrl) Then
      If LCtrl = Self Then
         LRender.NamedControls.Remove(aName);
Finally
   System.TMonitor.Exit(LRender.NamedControls);
   End;
End;

Function TNeoCoreControl.GetAbsoluteRect : TRectF;
Var
   LCtrl : TNeoCoreControl;
Begin
Result := PropBounds;
LCtrl  := Self;
While (LCtrl.FParent <> Nil) And (LCtrl.FParent Is TNeoCoreControl) Do
   Begin
   LCtrl := TNeoCoreControl(LCtrl.FParent);
   Result.Offset(LCtrl.PropX, LCtrl.PropY);
   End;
End;

Function TNeoCoreControl.GetAbsoluteRectIn(const aReference : TNeoCoreControl) : TRectF;
Var
   LSelfRect, LRefRect : TRectF;
Begin
LSelfRect := GetAbsoluteRect;
If aReference = Nil Then
   Exit(LSelfRect);
LRefRect := aReference.GetAbsoluteRect;
Result := RectF(
   LSelfRect.Left   - LRefRect.Left,
   LSelfRect.Top    - LRefRect.Top,
   LSelfRect.Right  - LRefRect.Left,
   LSelfRect.Bottom - LRefRect.Top);
End;

Function TNeoCoreControl.AbsoluteToLocal(const aPoint : TPointF) : TPointF;
Begin
Result := aPoint - GetAbsoluteRect.TopLeft;
End;

Function TNeoCoreControl.GetScene: IScene;
Begin
Result := FAppScene;
End;

Function TNeoCoreControl.GetAbsoluteWarpRect : TRectF;
Var
   LCtrl : TNeoCoreControl;
Begin
Result := PropWarpBounds;
LCtrl  := Self;
While (LCtrl.FParent <> Nil) And (LCtrl.FParent Is TNeoCoreControl) Do
   Begin
   LCtrl := TNeoCoreControl(LCtrl.FParent);
   Result.Offset(LCtrl.PropX, LCtrl.PropY);
   End;
End;

function TNeoCoreControl.GetChildren: TList<TNeoCoreControl>;
begin
Result := FChildren;
end;

function TNeoCoreControl.GetLocalRect: TRectF;
begin
Result := RectF(0, 0, PropWidth, PropHeight);
end;

{ TNeoCoreRender }

function TNeoCoreRender.Controls: TList<TNeoCoreControl>;
begin
Result := FControls;
end;

Constructor TNeoCoreRender.Create;
Begin
FControls           := TList<TNeoCoreControl>.Create;
FRects              := TList<TRectF>.Create;
FPaintOccluders     := TList<TRectF>.Create;
FNamedControls      := TDictionary<String, TNeoCoreControl>.Create;
FNeedRebuiild       := True;
FNeedsRedraw        := True;
FForceRedrawFrames  := 2;
FCurrentLayerFilter := TNeoLayer.Top;
End;

Destructor TNeoCoreRender.Destroy;
Begin
FGrContext := Nil;
FNamedControls.Free;
FControls.Free;
FRects.Free;
FPaintOccluders.Free;
Inherited;
End;

function TNeoCoreRender.NeedRebuild: Boolean;
begin
Result := FNeedRebuiild;
end;

function TNeoCoreRender.ControlCount: Integer;
begin
Result := FControls.Count;
end;

function TNeoCoreRender.PaintVisibleCount: Integer;
begin
Result := FPaintVisibleCount;
end;

function TNeoCoreRender.PaintCallCount: Integer;
begin
Result := TNeoCoreControl.PaintCalls;
end;

function TNeoCoreRender.PaintSkippedCount: Integer;
begin
Result := TNeoCoreControl.PaintSkips;
end;

function TNeoCoreRender.BufferRebuildCount: Integer;
begin
Result := TNeoCoreControl.BufferRebuilds;
end;

Procedure TNeoCoreRender.NeedRebuildList;
Begin
FNeedRebuiild := True;
FNeedsRedraw  := True;
End;

Procedure TNeoCoreRender.DetachControl(Const aControl : TNeoCoreControl);
Begin
If (aControl <> Nil) And (FControls <> Nil) Then
   FControls.Remove(aControl);
NeedRebuildList;
End;

Procedure TNeoCoreRender.NeedRedraw;
Begin
FNeedsRedraw := True;
End;

Procedure TNeoCoreRender.ForceRedraw(Const aFrames : Integer);
Begin
If aFrames > FForceRedrawFrames Then
   FForceRedrawFrames := aFrames;
FNeedsRedraw := True;
End;

Function TNeoCoreRender.NeedsRedraw : Boolean;
Begin
Result := FNeedsRedraw Or (FForceRedrawFrames > 0);
End;

Procedure TNeoCoreRender.ClearNeedsRedraw;
Begin
FNeedsRedraw := False;
If FForceRedrawFrames > 0 Then
   Dec(FForceRedrawFrames);
End;

Procedure TNeoCoreRender.TestInvalidates(aRoot : TNeoCoreControl; aScreen : TRectF);

   Procedure RebuildControlList;
   Var
      LSequence : Integer;

      Procedure LeaveRenderView(aNode : TNeoCoreControl);
      Var
         i : Integer;
      Begin
      If aNode = Nil Then Exit;
      aNode.FShouldPaint     := False;
      aNode.FHasVisibleChild := False;
      aNode.SetRenderView(False);
      If aNode.FChildren <> Nil Then
         For i := 0 To aNode.FChildren.Count - 1 Do
            LeaveRenderView(aNode.FChildren[i]);
      End;

      Procedure PercorrerArvore(aNode : TNeoCoreControl);
      Var
         i : Integer;
      Begin
      If aNode = Nil Then Exit;
      If Not aNode.PropVisible Then
         Begin
         LeaveRenderView(aNode);
         Exit;
         End;

      Inc(LSequence);
      aNode.RenderSequence := LSequence;

      FControls.Add(aNode);

      If aNode.FChildren <> Nil Then
         For i := 0 To aNode.FChildren.Count - 1 Do
            PercorrerArvore(aNode.FChildren[i]);
      End;

   Begin
   LSequence := 0;
   FControls.Clear;
   PercorrerArvore(aRoot);
   FNeedRebuiild := False;
   End;

   Procedure InvalidateControls;

      Function BlocksTouchOcclusion(Const aControl : TNeoCoreControl) : Boolean;
      Begin
      { Só bloqueia toque atrás: opaco, recebe hit-test, conteúdo não transparente }
      Result := aControl.PropHitTest
                And (aControl.FOpacity >= 0.999)
                And Not aControl.IsTransparentContent;
      End;

      Function IsRectCovered(Const aList : TList<TRectF>; Const aRect : TRectF) : Boolean;
      Var
         j : Integer;
      Begin
      Result := False;
      For j := 0 To aList.Count - 1 Do
         Begin
         If aList[j].Contains(aRect) Then
            Exit(True);
         End;
      End;

   Var
      i             : Integer;
      LCtrl         : TNeoCoreControl;
      LParent       : TNeoCoreControl;
      LClip         : TRectF;
      LRect         : TRectF;
      LIntersects   : Boolean;
      LTouchOcc     : Boolean;
      LPaintOcc     : Boolean;
      LMinOccW      : Single;
      LMinOccH      : Single;
   Begin
   FRects.Clear;
   FPaintOccluders.Clear;
   LMinOccW := aScreen.Width  * 0.4;
   LMinOccH := aScreen.Height * 0.25;

   { Passada 1 (Top-Down, pré-ordem): calcula AbsoluteRect e ClipRect efetivo em O(1) por controle }
   For i := 0 To FControls.Count - 1 Do
      Begin
      LCtrl := FControls[i];
      LCtrl.FHasVisibleChild := False;
      If (LCtrl.FParent <> Nil) And (LCtrl.FParent Is TNeoCoreControl) And (LCtrl <> aRoot) Then
         Begin
         LParent := TNeoCoreControl(LCtrl.FParent);
         LCtrl.FRenderAbsRect := LCtrl.FBounds;
         LCtrl.FRenderAbsRect.Offset(LParent.FRenderAbsRect.Left, LParent.FRenderAbsRect.Top);
         If LParent.FClipChildren Then
            Begin
            LClip := LParent.FRenderClipRect;
            If Not IntersectRectF(LClip, LClip, LParent.FRenderAbsRect) Then
               LClip := TRectF.Empty;
            LCtrl.FRenderClipRect := LClip;
            End
         Else
            LCtrl.FRenderClipRect := LParent.FRenderClipRect;
         End
      Else
         Begin
         LCtrl.FRenderAbsRect  := LCtrl.FBounds;
         LCtrl.FRenderClipRect := aScreen;
         End;
      End;

   { Passada 2 (Bottom-Up, frente-para-trás): culling de viewport + oclusão de toque e pintura }
   For i := FControls.Count - 1 DownTo 0 Do
      Begin
      LCtrl := FControls[i];
      LRect := LCtrl.FRenderAbsRect;

      If (Not LCtrl.PropVisible) Then
         LIntersects := False
      Else If LCtrl.HasVisualTransform Or LCtrl.FWarpX Or LCtrl.FWarpY Then
         LIntersects := aScreen.IntersectsWith(LRect)
      Else
         LIntersects := (Not LCtrl.FRenderClipRect.IsEmpty) And LCtrl.FRenderClipRect.IntersectsWith(LRect);

      If LIntersects Then
         Begin
         LTouchOcc := IsRectCovered(FRects, LRect);
         If BlocksTouchOcclusion(LCtrl) Then
            FRects.Add(LRect);

         LPaintOcc := (Not LCtrl.FHasVisibleChild) And IsRectCovered(FPaintOccluders, LRect);
         If (Not LPaintOcc) And LCtrl.IsOpaquePaintOccluder
            And (LRect.Width >= LMinOccW) And (LRect.Height >= LMinOccH) Then
            FPaintOccluders.Add(LRect);

         LCtrl.FShouldPaint  := (Not LPaintOcc) Or LCtrl.FHasVisibleChild;
         LCtrl.SetRenderView(LCtrl.FShouldPaint);
         LCtrl.FCanTouchTest := Not LTouchOcc;
         LCtrl.FPaintVisible := LCtrl.FShouldPaint And LCtrl.FIsDirty;
         If LCtrl.FPaintVisible Then
            Inc(FPaintVisibleCount);

         If LCtrl.FShouldPaint And (LCtrl.FParent <> Nil) And (LCtrl.FParent Is TNeoCoreControl) Then
            TNeoCoreControl(LCtrl.FParent).FHasVisibleChild := True;
         End
      Else
         Begin
         LCtrl.FShouldPaint  := LCtrl.FHasVisibleChild;
         LCtrl.SetRenderView(LCtrl.FShouldPaint);
         LCtrl.FPaintVisible := False;
         LCtrl.FCanTouchTest := False;
         If LCtrl.FShouldPaint And (LCtrl.FParent <> Nil) And (LCtrl.FParent Is TNeoCoreControl) Then
            TNeoCoreControl(LCtrl.FParent).FHasVisibleChild := True;
         End;
      End;
   End;

Begin
TNeoCoreControl.ResetPaintStats;
FPaintVisibleCount := 0;
If NeedRebuild Then RebuildControlList;
InvalidateControls;
End;

Initialization
TNeoCoreControl.FScreenWidth  := Screen.Width;
TNeoCoreControl.FScreenHeight := Screen.Height;

Finalization
TNeoCoreControl.AppScene := Nil;
FreeAndNil(GFontCache);
FreeAndNil(GTypefaceCache);

end.

