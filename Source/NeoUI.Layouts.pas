unit NeoUI.Layouts;

interface

uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math, System.Generics.Collections,
   FMX.Types,
   NeoUI.core,
   NeoUI.CoreControl,
   NeoUI.Interfaces,
   NeoUI.PhysicalInertia,
   NeoUI.TouchManager,
   NeoUI.WidgetBase,
   NeoUI.Objects,
   NeoUI.ScrollBar;

type

   TNeoScroll = class;
   TNeoFlexFlowLayout = class;
   TNeoUniformGridLayout = class;
   TNeoMasonryLayout = class;
   TNeoAdaptiveSpanningLayout = class;
   TNeoStaggeredLayout = class;
   TNeoAspectLayout = class;

   INeoDSLScroll = interface
      ['{C0E10018-5A10-4E21-9B01-000000000018}']
      Function ScrollHorizontal : TNeoScroll;
      Function ScrollVertical : TNeoScroll;
      Function ScrollBoth : TNeoScroll;
      Function Friction(aValue : Single) : TNeoScroll;
   End;

   INeoDSLFlexFlowLayout = interface
      ['{C0E10019-5A10-4E21-9B01-000000000019}']
      Function LineHeight(const aValue : Single) : TNeoFlexFlowLayout;
      Function LineSpacing(const aValue : Single) : TNeoFlexFlowLayout;
      Function ItemSpacing(const aValue : Single) : TNeoFlexFlowLayout;
      Function AutoArrange(const aValue : Boolean = True) : TNeoFlexFlowLayout;
      Function Justify(const aValue : Boolean = True) : TNeoFlexFlowLayout;
   End;

   INeoDSLUniformGridLayout = interface
      ['{C0E1001A-5A10-4E21-9B01-00000000001A}']
      Function Columns(const aValue : Integer) : TNeoUniformGridLayout;
      Function Spacing(const aValue : Single) : TNeoUniformGridLayout;
      Function ItemWidth(const aValue : Single) : TNeoUniformGridLayout;
      Function ItemHeight(const aValue : Single) : TNeoUniformGridLayout;
   End;

   INeoDSLMasonryLayout = interface
      ['{C0E1001B-5A10-4E21-9B01-00000000001B}']
      Function Columns(const aValue : Integer) : TNeoMasonryLayout;
      Function Spacing(const aValue : Single) : TNeoMasonryLayout;
   End;

   INeoDSLAdaptiveSpanningLayout = interface
      ['{C0E1001F-5A10-4E21-9B01-00000000001F}']
      Function MaxColumnWidth(const aValue : Single) : TNeoAdaptiveSpanningLayout;
      Function Spacing(const aValue : Single) : TNeoAdaptiveSpanningLayout;
      Function ItemAutoHeight(const aValue : Boolean) : TNeoAdaptiveSpanningLayout;
   End;

   INeoDSLStaggeredLayout = interface
      ['{C0E10020-5A10-4E21-9B01-000000000020}']
      Function Spacing(const aValue : Single) : TNeoStaggeredLayout;
      Function Columns(const aValue : Integer) : TNeoStaggeredLayout;
   End;

   INeoDSLAspectLayout = interface
      ['{C0E10021-5A10-4E21-9B01-000000000021}']
      Function Ratio(const aValue : Single) : TNeoAspectLayout;
   End;

   { TNeoClickableLayout }
   TNeoScroll = class(TNeoClickableWidget, INeoPhysicalInertiaListener, INeoTouchAxis, INeoScrollHost, INeoScrollBarConfigurable, INeoScrollBarOverlay, INeoDSLScroll)
   Private
      const cScrollSlop = 10.0; { igual ao limiar do TouchManager (LDist > 10) }
   Private
      FIniPos       : TPointF;
      FLastPos      : TPointF;
      FInertia      : TNeoPhysicalInertia;
      FFriction     : Single;
      FUseX         : Boolean;
      FUseY         : Boolean;
      FPtrTracking  : Boolean;
      FPtrDragging  : Boolean;
      FPtrIgnored   : Boolean;
      FPtrDown      : TPointF;
      FPtrLast      : TPointF;
      FScrollAniID  : Integer;
      FBounceFrom   : TPointF;
      FBounceTo     : TPointF;
      FScrollBar              : TNeoScrollBar;
      FScrollBarKind          : TNeoScrollBarKind;
      FScrollBarInset         : Boolean;
      FScrollBarAutoHide      : Boolean;
      FScrollBarPresentTime   : Single;
      FScrollBarBuilder       : TNeoScrollBarBuilder<TNeoScroll>;
      FScrollBarCaptured      : Boolean;
      Procedure DestroyScrollBar;
      Procedure EnsureScrollBar;
      Procedure SyncScrollBar;
      Procedure EndScrollBarGesture(Const ALocal : TPointF);
      Class Function FindScrollAncestor(aControl : TNeoCoreControl) : TNeoScroll; Static;
      Function  HasInnerScrollAt(Const aPos : TPointF) : Boolean;
      Function  OwnsGestureAt(Const aPos : TPointF) : Boolean;
      Function  AxisAllows(Const aDx, aDy : Single) : Boolean;
      Function  GetMinOffsetX : Single;
      Function  GetMinOffsetY : Single;
      Procedure CancelBounce;
      Procedure CheckOverscroll;
      Procedure EndPointerGesture;
      Procedure ProcessPointerScroll;
      Procedure AdoptStrayChildren;
      Procedure ApplyContainerOffset;
      Procedure OnPhysicalInertiaChanged(const aNewPosition : TPointF); Virtual;
      Procedure OnPhysicalInertiaStopped;                               Virtual;
      Procedure DistributControls;                                      Virtual;
      Procedure ResetPositions;                                         Virtual;
   Protected
      FContainer : TNeoCoreControl;
      Procedure AddChild(const aValue : TObject); Reintroduce;
      Procedure DoAlign; Override;
      Procedure VSync(const aTime, aDeltaTime : Double); Override;
      Procedure MouseMove (Const aShift  : TShiftState;  Const aX, aY : Single); Override;
      Procedure MouseDown (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseUp   (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseEnter(Const aX, aY  : Single); Override;
      Procedure MouseLeave(Const aX, aY  : Single); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function Child(aChild : TObject) : TNeoScroll; Reintroduce;
      Function Children(Const aChildren : Array Of TObject) : TNeoScroll; Reintroduce;
      Function ScrollHorizontal           : TNeoScroll;
      Function ScrollVertical             : TNeoScroll;
      Function ScrollBoth                 : TNeoScroll;
      Function Friction(aValue  : Single) : TNeoScroll;
      Function ScrollBar                  : TNeoScrollBarBuilder<TNeoScroll>;
      { INeoScrollHost }
      Function  GetScrollPos      : Single;
      Function  GetContentHeight  : Single;
      Function  GetViewportHeight : Single;
      Procedure SetScrollPos(Const aValue : Single);
      Procedure InvalidateHost;
      { INeoScrollBarConfigurable }
      Procedure ApplyScrollBar(Const aKind : TNeoScrollBarKind;
         Const aInset, aAutoHide : Boolean; Const aPresentTime : Single);
      Function OverlayClaims(Const AGlobal : TPointF) : Boolean;
      { INeoTouchAxis }
      Function CanHandleDrag(Const aDx, aDy : Single) : Boolean;
   end;

   { TNeoLayout }
   TNeoLayout = class(TNeoWidget)
   public
      Constructor Create; override;
   end;

   { TNeoElasticLayout }
   TNeoElasticLayout = class(TNeoLayout)
   public
      Constructor Create; override;
      Destructor  Destroy; override;
      Procedure DoAlign; override;
   end;

   { TNeoFlexFlowLayout }
   TNeoFlexFlowLayout = class(TNeoElasticLayout, INeoDSLFlexFlowLayout)
   private
      FLineHeight  : Single;
      FLineSpacing : Single;
      FItemSpacing : Single;
      FAutoArrange : Boolean;
      FJustify     : Boolean;
   protected
   public
      Constructor Create; override;
      Procedure DoAlign; override;
      Function LineHeight  (const aValue : Single)  : TNeoFlexFlowLayout;
      Function LineSpacing (const aValue : Single)  : TNeoFlexFlowLayout;
      Function ItemSpacing (const aValue : Single)  : TNeoFlexFlowLayout;
      Function AutoArrange (const aValue : Boolean = True) : TNeoFlexFlowLayout;
      Function Justify     (const aValue : Boolean = True) : TNeoFlexFlowLayout;
   end;

   { TNeoUniformGridLayout }
   TNeoUniformGridLayout = class(TNeoElasticLayout, INeoDSLUniformGridLayout)
   private
      FColumns    : Integer;
      FSpacing    : Single;
      FItemWidth  : Single; { 0 = calcula pela largura do grid / Columns }
      FItemHeight : Single; { 0 = igual à largura da célula (quadrado) }
   protected
   public
      Constructor Create; override;
      Procedure DoAlign; override;
      Function Columns    (const aValue : Integer) : TNeoUniformGridLayout;
      Function Spacing    (const aValue : Single)  : TNeoUniformGridLayout;
      Function ItemWidth  (const aValue : Single)  : TNeoUniformGridLayout;
      Function ItemHeight (const aValue : Single)  : TNeoUniformGridLayout;
   end;

   { TNeoMasonryLayout }
   TNeoMasonryLayout = class(TNeoElasticLayout, INeoDSLMasonryLayout)
   private
      FColumns : Integer;
      FSpacing : Single;
   protected
   public
      Constructor Create; override;
      Procedure DoAlign; override;
      Function Columns (const aValue : Integer) : TNeoMasonryLayout;
      Function Spacing (const aValue : Single)  : TNeoMasonryLayout;
   end;

   { TNeoAdaptiveSpanningLayout }
   TNeoAdaptiveSpanningLayout = class(TNeoElasticLayout, INeoDSLAdaptiveSpanningLayout)
   private
      FMaxColumnWidth : Single;
      FSpacing        : Single;
      FItemAutoHeight : Boolean;
   protected
   public
      Constructor Create; override;
      Procedure DoAlign; override;
      Function MaxColumnWidth (const aValue : Single)  : TNeoAdaptiveSpanningLayout;
      Function Spacing        (const aValue : Single)  : TNeoAdaptiveSpanningLayout;
      Function ItemAutoHeight (const aValue : Boolean) : TNeoAdaptiveSpanningLayout;
   end;

   { TNeoStaggeredLayout }
   TNeoStaggeredLayout = class(TNeoElasticLayout, INeoDSLStaggeredLayout)
   private
      FSpacing : Single;
      FColumns : Integer;
   protected
   public
      Constructor Create; override;
      Procedure DoAlign; override;
      Function Spacing (const aValue : Single)  : TNeoStaggeredLayout;
      Function Columns (const aValue : Integer) : TNeoStaggeredLayout;
   end;

   { TNeoStackLayout — pickers devolvem o layout no mesmo passo, sem .Done }
   TNeoStackLayout = class;

   TNeoStackOrientationPicker = class
   private
      FApply : TProc<TNeoStackOrientation>;
      FBack  : TNeoStackLayout;
      function Pick(aValue : TNeoStackOrientation) : TNeoStackLayout;
   public
      constructor Create(aApply : TProc<TNeoStackOrientation>; aBack : TNeoStackLayout);
      function Horizontal : TNeoStackLayout;
      function Vertical   : TNeoStackLayout;
   end;

   TNeoStackAlignmentPicker = class
   private
      FApply : TProc<TNeoStackAlignment>;
      FBack  : TNeoStackLayout;
      function Pick(aValue : TNeoStackAlignment) : TNeoStackLayout;
   public
      constructor Create(aApply : TProc<TNeoStackAlignment>; aBack : TNeoStackLayout);
      function Start        : TNeoStackLayout;
      function Center       : TNeoStackLayout;
      function Trailing     : TNeoStackLayout;
      function SpaceBetween : TNeoStackLayout;
   end;

   INeoDSLStackLayout = interface
      ['{C0E10022-5A10-4E21-9B01-000000000022}']
      Function Orientation : TNeoStackOrientationPicker;
      Function Alignment : TNeoStackAlignmentPicker;
      Function Spacing(const aValue : Single) : TNeoStackLayout;
   End;

   TNeoStackLayout = class(TNeoElasticLayout, INeoDSLStackLayout)
   private
      FOrientation : TNeoStackOrientation;
      FAlignment   : TNeoStackAlignment;
      FSpacing     : Single;
   protected
   public
      Constructor Create; override;
      Procedure DoAlign; override;
      Function Orientation : TNeoStackOrientationPicker;
      Function Alignment   : TNeoStackAlignmentPicker;
      Function Spacing     (const aValue : Single) : TNeoStackLayout;
      property PropOrientation : TNeoStackOrientation read FOrientation;
   end;

   { TNeoAspectLayout }
   TNeoAspectLayout = class(TNeoElasticLayout, INeoDSLAspectLayout)
   private
      FRatio : Single;
   protected
   public
      Constructor Create; override;
      Procedure DoAlign; override;
      Function Ratio (const aValue : Single) : TNeoAspectLayout;
   end;

implementation

uses
   NeoUI.Ani;

{ TNeoLayout }

constructor TNeoLayout.Create;
begin
inherited;
Theme.Ignore.Done;
Bg(TAlphaColors.Null);
end;

{ TNeoElasticLayout }

Constructor TNeoElasticLayout.Create;
Begin
Inherited Create;
PropAutoHeight := True;
End;

Destructor TNeoElasticLayout.Destroy;
Begin
Inherited Destroy;
End;

Procedure TNeoElasticLayout.DoAlign;
Begin
Inherited DoAlign;
End;

{ TNeoFlexFlowLayout }

Constructor TNeoFlexFlowLayout.Create;
Begin
Inherited Create;
FLineHeight  := 40;
FLineSpacing := 8;
FItemSpacing := 8;
FAutoArrange := False;
FJustify     := False;
End;

Function TNeoFlexFlowLayout.LineHeight(const aValue: Single): TNeoFlexFlowLayout;
Begin
Result := Self;
If FLineHeight <> aValue Then
   begin
   FLineHeight := aValue;
   InvalidateControl;
   end;
End;

Function TNeoFlexFlowLayout.LineSpacing(const aValue: Single): TNeoFlexFlowLayout;
Begin
Result := Self;
If FLineSpacing <> aValue Then
   begin
   FLineSpacing := aValue;
   InvalidateControl;
   end;
End;

Function TNeoFlexFlowLayout.ItemSpacing(const aValue: Single): TNeoFlexFlowLayout;
Begin
Result := Self;
If FItemSpacing <> aValue Then
   begin
   FItemSpacing := aValue;
   InvalidateControl;
   end;
End;

Function TNeoFlexFlowLayout.AutoArrange(const aValue: Boolean = True): TNeoFlexFlowLayout;
Begin
Result := Self;
If FAutoArrange <> aValue Then
   Begin
   FAutoArrange := aValue;
   InvalidateControl;
   End;
End;

Function TNeoFlexFlowLayout.Justify(const aValue: Boolean = True): TNeoFlexFlowLayout;
Begin
Result := Self;
If FJustify <> aValue Then
   begin
   FJustify := aValue;
   InvalidateControl;
   end;
End;

Procedure TNeoFlexFlowLayout.DoAlign;
Var
   LChild     : TNeoCoreControl;
   LCurX      : Single;
   LCurY      : Single;
   LPendents  : TList<TNeoCoreControl>;
   LLineItems : TList<TNeoCoreControl>;
   Li         : Integer;
   LFound     : Boolean;

   Procedure ApplyJustify;
   Var
      LTotalWidth : Single;
      LExtraSpace : Single;
      LNewSpacing : Single;
      Lx          : Single;
      Lj          : Integer;
   Begin
   If FJustify And (LLineItems.Count >= 3) Then
      Begin
      LTotalWidth := 0;
      For Lj := 0 To LLineItems.Count - 1 Do
         LTotalWidth := LTotalWidth + LLineItems[Lj].PropWidth;
      
      LExtraSpace := PropWidth - LTotalWidth;
      If LExtraSpace > 0 Then
         Begin
         LNewSpacing := LExtraSpace / (LLineItems.Count - 1);
         Lx := 0;
         For Lj := 0 To LLineItems.Count - 1 Do
            Begin
            LLineItems[Lj].PropX := Lx;
            Lx := Lx + LLineItems[Lj].PropWidth + LNewSpacing;
            End;
         End;
      End;
   LLineItems.Clear;
   End;

Begin
LCurX := 0;
LCurY := 0;
LLineItems := TList<TNeoCoreControl>.Create;
Try
   If Not FAutoArrange Then
      Begin
      { Fluxo Linear Normal: Mantém ordem e quebra linha }
      For LChild In GetChildren() Do
         Begin
         If Not LChild.IsVisible Then Continue;

         LChild.PropHeight := FLineHeight;
         If (LCurX + LChild.PropWidth) > PropWidth Then
            Begin
            If LCurX > 0 Then
               Begin
               ApplyJustify;
               LCurX := 0;
               LCurY := LCurY + FLineHeight + FLineSpacing;
               End;
            End;

         LChild.PropX := LCurX;
         LChild.PropY := LCurY;
         LCurX := LCurX + LChild.PropWidth + FItemSpacing;
         LLineItems.Add(LChild);
         End;
      ApplyJustify;
      End
Else
   Begin
   { Fluxo AutoArrange: Algoritmo Guloso (Greedy Gap-Filling) }
   LPendents := TList<TNeoCoreControl>.Create;
   Try
      { Preenche pendentes apenas com visíveis }
      For LChild In GetChildren() Do
         If LChild.IsVisible Then LPendents.Add(LChild);

      While LPendents.Count > 0 Do
         Begin
         LFound := False;
         // Tenta achar o primeiro da lista que cabe no espaço atual da linha
         For Li := 0 To LPendents.Count - 1 Do
            Begin
            LChild := LPendents[Li];

            // Se couber (ou se a linha estiver vazia garantindo pelo menos um por linha)
            If (LCurX = 0) Or ((LCurX + LChild.PropWidth) <= PropWidth) Then
               Begin
               LChild.PropHeight := FLineHeight;
               LChild.PropX      := LCurX;
               LChild.PropY      := LCurY;

               LCurX := LCurX + LChild.PropWidth + FItemSpacing;
               LLineItems.Add(LChild);

               LPendents.Delete(Li);
               LFound := True;
               Break; // Reinicia a busca olhando os pendentes que sobraram
               End;
            End;

         // Se varreu toda a lista e ninguém coube no restante da linha... Quebra a linha!
         If Not LFound Then
            Begin
            ApplyJustify;
            LCurX := 0;
            LCurY := LCurY + FLineHeight + FLineSpacing;
            End;
         End;
      ApplyJustify;
   Finally
      LPendents.Free;
      End;
   End;
Finally
   LLineItems.Free;
   End;

Inherited DoAlign;
End;

{ TNeoUniformGridLayout }

Constructor TNeoUniformGridLayout.Create;
Begin
Inherited Create;
FColumns    := 2;
FSpacing    := 8;
FItemWidth  := 0;
FItemHeight := 0;
End;

Function TNeoUniformGridLayout.Columns(const aValue: Integer): TNeoUniformGridLayout;
Begin
FColumns := Max(1, aValue);
InvalidateControl;
Result := Self;
End;

Function TNeoUniformGridLayout.Spacing(const aValue: Single): TNeoUniformGridLayout;
Begin
FSpacing := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoUniformGridLayout.ItemWidth(const aValue: Single): TNeoUniformGridLayout;
Begin
FItemWidth := Max(0, aValue);
InvalidateControl;
Result := Self;
End;

Function TNeoUniformGridLayout.ItemHeight(const aValue: Single): TNeoUniformGridLayout;
Begin
FItemHeight := Max(0, aValue);
InvalidateControl;
Result := Self;
End;

Procedure TNeoUniformGridLayout.DoAlign;
Var
   LChild     : TNeoCoreControl;
   LCellW     : Single;
   LCellH     : Single;
   LColIndex  : Integer;
   LRowIndex  : Integer;
   LIndex     : Integer;
Begin
If FColumns <= 0 Then FColumns := 1;

If FItemWidth > 0 Then
   LCellW := FItemWidth
Else
   Begin
   LCellW := (PropWidth - (FSpacing * (FColumns - 1))) / FColumns;
   If LCellW < 0 Then LCellW := 0;
   End;

If FItemHeight > 0 Then
   LCellH := FItemHeight
Else
   LCellH := LCellW;

LIndex := 0;
For LChild In GetChildren() Do
   Begin
   If Not LChild.IsVisible Then Continue;
   LColIndex := LIndex mod FColumns;
   LRowIndex := LIndex div FColumns;
   LChild.PropWidth  := LCellW;
   LChild.PropHeight := LCellH;
   LChild.PropX := LColIndex * (LCellW + FSpacing);
   LChild.PropY := LRowIndex * (LCellH + FSpacing);
   Inc(LIndex);
   End;
Inherited DoAlign;
End;

{ TNeoMasonryLayout }

Constructor TNeoMasonryLayout.Create;
Begin
Inherited Create;
FColumns := 2;
FSpacing := 8;
End;

Function TNeoMasonryLayout.Columns(const aValue: Integer): TNeoMasonryLayout;
Begin
FColumns := Max(1, aValue);
InvalidateControl;
Result := Self;
End;

Function TNeoMasonryLayout.Spacing(const aValue: Single): TNeoMasonryLayout;
Begin
FSpacing := aValue;
InvalidateControl;
Result := Self;
End;

Procedure TNeoMasonryLayout.DoAlign;
Var
   LChild     : TNeoCoreControl;
   LColWidth  : Single;
   LBottoms   : TArray<Single>;
   LMinBottom : Single;
   LColTarget : Integer;
   Lc         : Integer;
Begin
If FColumns <= 0 Then FColumns := 1;
LColWidth := (PropWidth - (FSpacing * (FColumns - 1))) / FColumns;
If LColWidth < 0 Then LColWidth := 0;

SetLength(LBottoms, FColumns);
For Lc := 0 To FColumns - 1 Do LBottoms[Lc] := 0;

For LChild In GetChildren() Do
   Begin
   If Not LChild.IsVisible Then Continue;
   
   LMinBottom := LBottoms[0];
   LColTarget := 0;
   For Lc := 1 To FColumns - 1 Do
      Begin
      If LBottoms[Lc] < LMinBottom Then
         Begin
         LMinBottom := LBottoms[Lc];
         LColTarget := Lc;
         End;
      End;
      
   LChild.PropWidth := LColWidth;
   LChild.PropX := LColTarget * (LColWidth + FSpacing);
   LChild.PropY := LMinBottom;
   LBottoms[LColTarget] := LChild.PropY + LChild.PropHeight + FSpacing;
   End;
Inherited DoAlign;
End;

{ TNeoAdaptiveSpanningLayout }

Constructor TNeoAdaptiveSpanningLayout.Create;
Begin
Inherited Create;
FMaxColumnWidth := 150;
FSpacing        := 8;
FItemAutoHeight := False;
End;

Function TNeoAdaptiveSpanningLayout.MaxColumnWidth(const aValue: Single): TNeoAdaptiveSpanningLayout;
Begin
FMaxColumnWidth := aValue;
InvalidateControl;
Result          := Self;
End;

Function TNeoAdaptiveSpanningLayout.Spacing(const aValue: Single): TNeoAdaptiveSpanningLayout;
Begin
FSpacing    := aValue;
InvalidateControl;
Result      := Self;
End;

Function TNeoAdaptiveSpanningLayout.ItemAutoHeight(const aValue: Boolean): TNeoAdaptiveSpanningLayout;
Begin
FItemAutoHeight := aValue;
InvalidateControl;
Result          := Self;
End;

Procedure TNeoAdaptiveSpanningLayout.DoAlign;
Var
   LCols      : Integer;
   LColWidth  : Single;
   LChild     : TNeoCoreControl;
   LBottoms   : TArray<Single>;
   LMinBottom : Single;
   LColTarget : Integer;
   Lc         : Integer;
Begin
If FMaxColumnWidth <= 10 Then FMaxColumnWidth := 150;
LCols := Trunc((PropWidth + FSpacing) / (FMaxColumnWidth + FSpacing));
If LCols <= 0 Then LCols := 1;

LColWidth := (PropWidth - (FSpacing * (LCols - 1))) / LCols;
If LColWidth < 0 Then LColWidth := 0;

SetLength(LBottoms, LCols);
For Lc := 0 To LCols - 1 Do LBottoms[Lc] := 0;

For LChild In GetChildren() Do
   Begin
   If Not LChild.IsVisible Then Continue;
   LMinBottom := LBottoms[0];
   LColTarget := 0;
   For Lc := 1 To LCols - 1 Do
      Begin
      If LBottoms[Lc] < LMinBottom Then
         Begin
         LMinBottom := LBottoms[Lc];
         LColTarget := Lc;
         End;
      End;
      
   LChild.PropWidth := LColWidth;
   If Not FItemAutoHeight Then LChild.PropHeight := LColWidth; 
   LChild.PropX := LColTarget * (LColWidth + FSpacing);
   LChild.PropY := LMinBottom;
   LBottoms[LColTarget] := LChild.PropY + LChild.PropHeight + FSpacing;
   End;
Inherited DoAlign;
End;

{ TNeoStaggeredLayout }

Constructor TNeoStaggeredLayout.Create;
Begin
Inherited Create;
FColumns := 2;
FSpacing := 8;
End;

Function TNeoStaggeredLayout.Spacing(const aValue: Single): TNeoStaggeredLayout;
Begin
FSpacing    := aValue;
InvalidateControl;
Result      := Self;
End;

Function TNeoStaggeredLayout.Columns(const aValue: Integer): TNeoStaggeredLayout;
Begin
FColumns    := Max(1, aValue);
InvalidateControl;
Result      := Self;
End;

Procedure TNeoStaggeredLayout.DoAlign;
Var
   LChild     : TNeoCoreControl;
   LColWidth  : Single;
   LBottoms   : TArray<Single>;
   LIndex     : Integer;
   LColIndex  : Integer;
   Lc         : Integer;
Begin
If FColumns <= 0 Then FColumns := 1;
LColWidth := (PropWidth - (FSpacing * (FColumns - 1))) / FColumns;
If LColWidth < 0 Then LColWidth := 0;

SetLength(LBottoms, FColumns);

For Lc := 0 To FColumns - 1 Do
   Begin
   If (Lc mod 2) = 1 Then LBottoms[Lc] := LColWidth / 2
                     Else LBottoms[Lc] := 0;
   End;

LIndex := 0;
For LChild In GetChildren() Do
   Begin
   If Not LChild.IsVisible Then Continue;
   LColIndex := LIndex mod FColumns;
   LChild.PropWidth := LColWidth;
   LChild.PropX := LColIndex * (LColWidth + FSpacing);
   LChild.PropY := LBottoms[LColIndex];
   LBottoms[LColIndex] := LChild.PropY + LChild.PropHeight + FSpacing;
   Inc(LIndex);
   End;
Inherited DoAlign;
End;

{ TNeoStackLayout }

Constructor TNeoStackLayout.Create;
Begin
Inherited Create;
FOrientation := TNeoStackOrientation.Horizontal;
FAlignment   := TNeoStackAlignment.Start;
FSpacing     := 8;
End;

Constructor TNeoStackOrientationPicker.Create(aApply : TProc<TNeoStackOrientation>;
   aBack : TNeoStackLayout);
Begin
Inherited Create;
FApply := aApply;
FBack  := aBack;
End;

Function TNeoStackOrientationPicker.Pick(aValue : TNeoStackOrientation) : TNeoStackLayout;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
Free;
End;

Function TNeoStackOrientationPicker.Horizontal : TNeoStackLayout;
Begin
Result := Pick(TNeoStackOrientation.Horizontal);
End;

Function TNeoStackOrientationPicker.Vertical : TNeoStackLayout;
Begin
Result := Pick(TNeoStackOrientation.Vertical);
End;

Constructor TNeoStackAlignmentPicker.Create(aApply : TProc<TNeoStackAlignment>;
   aBack : TNeoStackLayout);
Begin
Inherited Create;
FApply := aApply;
FBack  := aBack;
End;

Function TNeoStackAlignmentPicker.Pick(aValue : TNeoStackAlignment) : TNeoStackLayout;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
Free;
End;

Function TNeoStackAlignmentPicker.Start : TNeoStackLayout;
Begin
Result := Pick(TNeoStackAlignment.Start);
End;

Function TNeoStackAlignmentPicker.Center : TNeoStackLayout;
Begin
Result := Pick(TNeoStackAlignment.Center);
End;

Function TNeoStackAlignmentPicker.Trailing : TNeoStackLayout;
Begin
Result := Pick(TNeoStackAlignment.Trailing);
End;

Function TNeoStackAlignmentPicker.SpaceBetween : TNeoStackLayout;
Begin
Result := Pick(TNeoStackAlignment.SpaceBetween);
End;

Function TNeoStackLayout.Orientation : TNeoStackOrientationPicker;
Begin
Result := TNeoStackOrientationPicker.Create(
   Procedure(aValue : TNeoStackOrientation)
   Begin
   FOrientation := aValue;
   InvalidateControl;
   End, Self);
End;

Function TNeoStackLayout.Alignment : TNeoStackAlignmentPicker;
Begin
Result := TNeoStackAlignmentPicker.Create(
   Procedure(aValue : TNeoStackAlignment)
   Begin
   FAlignment := aValue;
   InvalidateControl;
   End, Self);
End;

Function TNeoStackLayout.Spacing(const aValue: Single): TNeoStackLayout;
Begin
FSpacing    := aValue;
InvalidateControl;
Result      := Self;
End;

Procedure TNeoStackLayout.DoAlign;
Var
   LChild        : TNeoCoreControl;
   LTotalFixed   : Single;
   LFlexCount    : Integer;
   LVisibleCount : Integer;
   LCurPos       : Single;
   LFlexSize     : Single;
   LSpaceBetween : Single;
Begin
LTotalFixed   := 0;
LFlexCount    := 0;
LVisibleCount := 0;

For LChild In GetChildren() Do
   Begin
   If Not LChild.IsVisible Then Continue;
   Inc(LVisibleCount);

   If FOrientation = TNeoStackOrientation.Horizontal Then
      Begin
      If LChild.PropWidth > 0 Then LTotalFixed := LTotalFixed + LChild.PropWidth
                              Else Inc(LFlexCount);
      End
   Else
      Begin
      If LChild.PropHeight > 0 Then LTotalFixed := LTotalFixed + LChild.PropHeight
                               Else Inc(LFlexCount);
      End;
   End;

LTotalFixed := LTotalFixed + (FSpacing * Max(0, LVisibleCount - 1));

LFlexSize     := 0;
LSpaceBetween := FSpacing;

If LFlexCount > 0 Then
   Begin
   If FOrientation = TNeoStackOrientation.Horizontal Then
      LFlexSize := Max(0, (PropWidth - LTotalFixed) / LFlexCount)
   Else
      LFlexSize := Max(0, (PropHeight - LTotalFixed) / LFlexCount);
   End
Else If (FAlignment = TNeoStackAlignment.SpaceBetween) And (LVisibleCount > 1) Then
   Begin
   LSpaceBetween := FSpacing;
   If FOrientation = TNeoStackOrientation.Horizontal Then
      LSpaceBetween := LSpaceBetween + Max(0, (PropWidth - LTotalFixed) / (LVisibleCount - 1))
   Else
      LSpaceBetween := LSpaceBetween + Max(0, (PropHeight - LTotalFixed) / (LVisibleCount - 1));
   End;

LCurPos := 0;
If LFlexCount = 0 Then
   Begin
   If FAlignment = TNeoStackAlignment.Center Then
      Begin
      If FOrientation = TNeoStackOrientation.Horizontal Then LCurPos := (PropWidth  - LTotalFixed) / 2
                                                       Else LCurPos := (PropHeight - LTotalFixed) / 2;
      End
   Else If FAlignment = TNeoStackAlignment.Trailing Then
      Begin
      If FOrientation = TNeoStackOrientation.Horizontal Then LCurPos := PropWidth  - LTotalFixed
                                                       Else LCurPos := PropHeight - LTotalFixed;
      End;
   End;

For LChild In GetChildren() Do
   Begin
   If Not LChild.IsVisible Then Continue;

   If FOrientation = TNeoStackOrientation.Horizontal Then
      Begin
      LChild.PropX := LCurPos;
      If LChild.PropWidth <= 0 Then LChild.PropWidth := LFlexSize;
      If LChild.PropHeight <= 0 Then
         Begin
         LChild.PropY := 0;
         LChild.PropHeight := PropHeight;
         End
      Else
         { Eixo cruzado: centra na altura do stack (barras / toolbars). }
         LChild.PropY := Max(0, (PropHeight - LChild.PropHeight) / 2);
      LCurPos := LCurPos + LChild.PropWidth + LSpaceBetween;
      End
   Else
      Begin
      LChild.PropY := LCurPos;
      If LChild.PropHeight <= 0 Then LChild.PropHeight := LFlexSize;
      If LChild.PropWidth <= 0 Then
         Begin
         LChild.PropX := 0;
         LChild.PropWidth := PropWidth;
         End
      Else
         LChild.PropX := Max(0, (PropWidth - LChild.PropWidth) / 2);
      LCurPos := LCurPos + LChild.PropHeight + LSpaceBetween;
      End;
   End;

Inherited DoAlign;
End;

{ TNeoAspectLayout }

Constructor TNeoAspectLayout.Create;
Begin
Inherited Create;
FRatio := 1.7777;
End;

Function TNeoAspectLayout.Ratio(const aValue: Single): TNeoAspectLayout;
Begin
If aValue > 0 Then FRatio := aValue;
InvalidateControl;
Result      := Self;
End;

Procedure TNeoAspectLayout.DoAlign;
Var
   LTargetHeight : Single;
Begin
If FRatio > 0 Then
   Begin
   LTargetHeight := PropWidth / FRatio;
   If PropHeight <> LTargetHeight Then PropHeight := LTargetHeight;
   End;
Inherited DoAlign;
End;

{ TNeoScroll }

constructor TNeoScroll.Create;
begin
inherited;
Theme.Ignore.Done;
Bg(TAlphaColors.Null);
Self.PropClipChildren := True;
FContainer := TNeoCoreControl.Create;
FContainer.PropName := 'Content';
FContainer.Align.None;
FContainer.HitTest(False);
{ aValue = FContainer → AddChild cai na base (não redireciona). }
AddChild(FContainer);

FFriction     := 2.0;
FInertia      := TNeoPhysicalInertia.Create(Self).Friction(FFriction);
FIniPos       := PointF(0, 0);
FPtrTracking  := False;
FPtrDragging  := False;
FPtrIgnored   := False;
FScrollAniID  := -1;
FScrollBarKind        := TNeoScrollBarKind.sbNone;
FScrollBar            := Nil;
FScrollBarInset       := False;
FScrollBarAutoHide    := True;
FScrollBarPresentTime := 1.5;
TouchMode.Scroll;
end;

procedure TNeoScroll.AddChild(const aValue : TObject);
begin
If (FContainer <> Nil) And (aValue <> FContainer) Then
   FContainer.AddChild(aValue)
Else
   TNeoCoreControl(Self).AddChild(aValue);
end;

function TNeoScroll.Child(aChild : TObject) : TNeoScroll;
var
   LHost  : TNeoCoreControl;
   LAdded : Boolean;
begin
Result := Self;
If (FContainer <> Nil) And (aChild <> FContainer) Then
   LHost := FContainer
Else
   LHost := Self;
LAdded := (aChild Is TNeoCoreControl) And
          ((LHost.GetChildren = Nil) Or Not LHost.GetChildren.Contains(TNeoCoreControl(aChild)));
AddChild(aChild);
If LAdded Then
   DoChildAdded;
end;

function TNeoScroll.Children(const aChildren : Array Of TObject) : TNeoScroll;
var
   LItem : TObject;
begin
FAddingChildren := True;
Try
   For LItem In aChildren Do
      Child(LItem);
Finally
   FAddingChildren := False;
   End;
DoChildrenAdded;
Result := Self;
end;

destructor TNeoScroll.Destroy;
begin
CancelBounce;
FScrollBarBuilder.Free;
FScrollBarBuilder := Nil;
FScrollBar := Nil;
FInertia.Free;
inherited;
end;

procedure TNeoScroll.DestroyScrollBar;
begin
If FScrollBar = Nil Then Exit;
TNeoCoreControl(Self).RemoveChild(FScrollBar);
FScrollBar.Free;
FScrollBar := Nil;
end;

procedure TNeoScroll.EnsureScrollBar;
begin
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
   TNeoCoreControl(Self).AddChild(FScrollBar);
   FScrollBar.BringToFront;
   End;
end;

procedure TNeoScroll.SyncScrollBar;
begin
If FScrollBarKind = TNeoScrollBarKind.sbNone Then
   Begin
   DestroyScrollBar;
   Exit;
   End;
EnsureScrollBar;
If FScrollBar <> Nil Then
   Begin
   FScrollBar.LayoutInHost(PropWidth, PropHeight);
   FScrollBar.SyncFromHost;
   FScrollBar.BringToFront;
   End;
end;

function TNeoScroll.ScrollBar : TNeoScrollBarBuilder<TNeoScroll>;
begin
FScrollBarBuilder.Free;
FScrollBarBuilder := TNeoScrollBarBuilder<TNeoScroll>.Create(Self);
Result := FScrollBarBuilder;
end;

procedure TNeoScroll.ApplyScrollBar(const aKind : TNeoScrollBarKind;
   const aInset, aAutoHide : Boolean; const aPresentTime : Single);
begin
FScrollBarKind := aKind;
FScrollBarInset := aInset;
FScrollBarAutoHide := aAutoHide;
FScrollBarPresentTime := aPresentTime;
If FScrollBar <> Nil Then
   FScrollBar
      .Inset(FScrollBarInset)
      .AutoHide(FScrollBarAutoHide)
      .PresentTime(FScrollBarPresentTime);
SyncScrollBar;
end;

function TNeoScroll.GetScrollPos : Single;
begin
Result := 0;
If FUseY Then
   Result := -FIniPos.Y;
end;

function TNeoScroll.GetContentHeight : Single;
begin
If FContainer = Nil Then
   Exit(PropHeight);
Result := FContainer.PropHeight;
end;

function TNeoScroll.GetViewportHeight : Single;
begin
Result := PropHeight;
end;

procedure TNeoScroll.SetScrollPos(const aValue : Single);
var
   LMax : Single;
begin
If Not FUseY Then Exit;
CancelBounce;
If FInertia <> Nil Then
   FInertia.Stop;
LMax := Max(0, -GetMinOffsetY);
FIniPos.Y := -EnsureRange(aValue, 0, LMax);
ApplyContainerOffset;
If FScrollBar <> Nil Then
   FScrollBar.SyncFromHost;
InvalidateControl;
end;

procedure TNeoScroll.InvalidateHost;
begin
InvalidateControl;
end;

function TNeoScroll.OverlayClaims(const AGlobal : TPointF) : Boolean;
var
   LLocal : TPointF;
begin
Result := False;
If (FScrollBar = Nil) Or (Not FScrollBar.PropVisible) Then Exit;
If Not AbsoluteRect.Contains(AGlobal) Then Exit;
LLocal := AbsoluteToLocal(AGlobal);
Result := FScrollBar.HitsInteractive(LLocal.X, LLocal.Y);
end;

procedure TNeoScroll.EndScrollBarGesture(const ALocal : TPointF);
begin
If FScrollBar <> Nil Then
   FScrollBar.HandleMouseUp(ALocal.X, ALocal.Y);
FScrollBarCaptured := False;
end;

function TNeoScroll.GetMinOffsetX : Single;
begin
If (FContainer = Nil) Or Not FUseX Then
   Exit(0);
Result := Min(0, PropWidth - FContainer.PropWidth);
end;

function TNeoScroll.GetMinOffsetY : Single;
begin
If (FContainer = Nil) Or Not FUseY Then
   Exit(0);
Result := Min(0, PropHeight - FContainer.PropHeight);
end;

procedure TNeoScroll.CancelBounce;
begin
If FScrollAniID > -1 Then
   Begin
   TNeoAnimator.FreeAnimation(FScrollAniID);
   FScrollAniID := -1;
   End;
end;

procedure TNeoScroll.CheckOverscroll;
begin
If FScrollAniID > -1 Then
   Exit;

FBounceTo := FIniPos;
If FUseX Then
   FBounceTo.X := EnsureRange(FIniPos.X, GetMinOffsetX, 0);
If FUseY Then
   FBounceTo.Y := EnsureRange(FIniPos.Y, GetMinOffsetY, 0);

If SameValue(FBounceTo.X, FIniPos.X, 0.5) And SameValue(FBounceTo.Y, FIniPos.Y, 0.5) Then
   Exit;

FInertia.Stop;
FBounceFrom  := FIniPos;
FScrollAniID := TNeoAnimator.Setup
   .Duration(0.3)
   .Interpolation.Quintic
   .AniType.EaseOut
   .StartFrom(0)
   .FinishAt(1)
   .AnimateFloat(
      Procedure(aID : Integer; aValue : Single)
      Begin
      FIniPos.X := FBounceFrom.X + (FBounceTo.X - FBounceFrom.X) * aValue;
      FIniPos.Y := FBounceFrom.Y + (FBounceTo.Y - FBounceFrom.Y) * aValue;
      DistributControls;
      End)
   .OnFinish(
      Procedure
      Begin
      FScrollAniID := -1;
      FIniPos      := FBounceTo;
      DistributControls;
      End)
   .Start;
end;

procedure TNeoScroll.AdoptStrayChildren;
var
   LSnap  : TArray<TNeoCoreControl>;
   LChild : TNeoCoreControl;
   LList  : TList<TNeoCoreControl>;
   I      : Integer;
begin
If (FContainer = Nil) Or (ChildrenList = Nil) Then
   Exit;
LList := ChildrenList;
SetLength(LSnap, 0);
For LChild In LList Do
   If (LChild <> FContainer) And (LChild <> FScrollBar) Then
      Begin
      SetLength(LSnap, Length(LSnap) + 1);
      LSnap[High(LSnap)] := LChild;
      End;
For I := 0 To High(LSnap) Do
   Begin
   { Remove da base (não pelo AddChild do scroll). }
   TNeoCoreControl(Self).RemoveChild(LSnap[I]);
   FContainer.AddChild(LSnap[I]);
   End;
end;

procedure TNeoScroll.ApplyContainerOffset;
begin
If FContainer = Nil Then
   Exit;
If FUseX Then
   FContainer.PropX := FIniPos.X
Else
   FContainer.PropX := 0;
If FUseY Then
   FContainer.PropY := FIniPos.Y
Else
   FContainer.PropY := 0;
end;

procedure TNeoScroll.DoAlign;
var
   LChild : TNeoCoreControl;
   LList  : TList<TNeoCoreControl>;
   LMaxB  : Single;
   LWidth : Single;
begin
AdoptStrayChildren;

{ Conteúdo vive no FContainer (Align None) para o offset de scroll não ser
  zerado pelo empilhamento Top/Client do próprio scroll. }
If FContainer <> Nil Then
   Begin
   LWidth := Max(1, PropWidth - PropPadding.Left - PropPadding.Right);
   FContainer.PropWidth := LWidth;
   FContainer.PropX := 0;
   FContainer.PropY := 0;
   FContainer.Realign;
   FContainer.DoAlign;

   LMaxB := 0;
   LList := FContainer.ChildrenList;
   If LList <> Nil Then
      For LChild In LList Do
         If (LChild <> Nil) And LChild.IsVisible Then
            LMaxB := Max(LMaxB, LChild.PropY + LChild.PropHeight + LChild.PropMargins.Bottom);
   If LMaxB < 1 Then
      LMaxB := Max(1, PropHeight);
   FContainer.PropHeight := LMaxB;
   End;

Inherited DoAlign;
{ Mantém offset dentro do conteúdo após relayout. }
If FUseX Then
   FIniPos.X := EnsureRange(FIniPos.X, GetMinOffsetX, 0);
If FUseY Then
   FIniPos.Y := EnsureRange(FIniPos.Y, GetMinOffsetY, 0);
ApplyContainerOffset;
SyncScrollBar;
end;

class function TNeoScroll.FindScrollAncestor(aControl : TNeoCoreControl) : TNeoScroll;
var
   LCur : TObject;
begin
Result := Nil;
LCur   := aControl;
While LCur <> Nil Do
   Begin
   If LCur is TNeoScroll Then
      Exit(TNeoScroll(LCur));
   If LCur is TNeoCoreControl Then
      LCur := TNeoCoreControl(LCur).Parent
   Else
      Break;
   End;
end;

function TNeoScroll.HasInnerScrollAt(const aPos : TPointF) : Boolean;

   function Walk(const aCtrl : TNeoCoreControl) : Boolean;
   var
      LChild : TNeoCoreControl;
      LList  : TList<TNeoCoreControl>;
   begin
   Result := False;
   If aCtrl = Nil Then
      Exit;
   If (aCtrl <> Self) And (aCtrl is TNeoScroll) And aCtrl.AbsoluteRect.Contains(aPos) Then
      Exit(True);
   LList := aCtrl.ChildrenList;
   If LList = Nil Then
      Exit;
   For LChild In LList Do
      If Walk(LChild) Then
         Exit(True);
   end;

begin
Result := Walk(Self);
end;

function TNeoScroll.OwnsGestureAt(const aPos : TPointF) : Boolean;
var
   LHit : TNeoCoreControl;
begin
Result := False;
If Not IsVisible Then
   Exit;
If Not AbsoluteRect.Contains(aPos) Then
   Exit;

LHit := TouchManager.GetControlUnder(aPos);
If LHit = Nil Then
   Result := Not HasInnerScrollAt(aPos)
Else
   Result := FindScrollAncestor(LHit) = Self;
end;

function TNeoScroll.AxisAllows(const aDx, aDy : Single) : Boolean;
begin
If FUseX And FUseY Then
   Result := True
Else If FUseY And Not FUseX Then
   Result := Abs(aDy) >= Abs(aDx)
Else If FUseX And Not FUseY Then
   Result := Abs(aDx) >= Abs(aDy)
Else
   Result := False;
end;

procedure TNeoScroll.EndPointerGesture;
begin
If FPtrDragging Then
   Begin
   FPtrDragging := False;
   FInertia.MouseUp(FPtrLast);
   End;
FPtrTracking := False;
CheckOverscroll;
end;

procedure TNeoScroll.ProcessPointerScroll;
var
   LPos   : TPointF;
   LLocal : TPointF;
   LDx    : Single;
   LDy    : Single;
   LDist  : Single;
begin
LPos   := TouchManager.GetGlobalMousePos;
LLocal := AbsoluteToLocal(LPos);

If Not TouchManager.IsLButtonDown Then
   Begin
   If FScrollBarCaptured Then
      EndScrollBarGesture(LLocal);
   If FPtrTracking Or FPtrDragging Then
      EndPointerGesture;
   FPtrIgnored := False;
   Exit;
   End;

If FScrollBarCaptured Then
   Begin
   If FScrollBar <> Nil Then
      FScrollBar.HandleMouseMove(LLocal.X, LLocal.Y);
   Exit;
   End;

If FPtrIgnored Then
   Exit;

If Not FPtrTracking Then
   Begin
   If (FScrollBar <> Nil) And FScrollBar.PropVisible And
      FScrollBar.HitsInteractive(LLocal.X, LLocal.Y) Then
      Begin
      CancelBounce;
      If FInertia <> Nil Then
         FInertia.Stop;
      FScrollBarCaptured := True;
      FScrollBar.HandleMouseDown(LLocal.X, LLocal.Y);
      Exit;
      End;

   If Not OwnsGestureAt(LPos) Then
      Begin
      FPtrIgnored := True;
      Exit;
      End;
   FPtrTracking := True;
   FPtrDragging := False;
   FPtrDown     := LPos;
   FPtrLast     := LPos;
   Exit;
   End;

LDx   := LPos.X - FPtrDown.X;
LDy   := LPos.Y - FPtrDown.Y;
LDist := Hypot(LDx, LDy);

If Not FPtrDragging Then
   Begin
   If LDist < cScrollSlop Then
      Exit;
   If Not AxisAllows(LDx, LDy) Then
      Begin
      FPtrTracking := False;
      FPtrIgnored  := True;
      Exit;
      End;
   CancelBounce;
   ResetPositions;
   FLastPos := FPtrDown;
   FInertia.Friction(FFriction).MouseDown(FPtrDown);
   FPtrDragging := True;
   End;

FInertia.MouseMove(LPos);
FPtrLast := LPos;
end;

procedure TNeoScroll.VSync(const aTime, aDeltaTime : Double);
begin
inherited;
ProcessPointerScroll;
end;

procedure TNeoScroll.MouseEnter(Const aX, aY  : Single);
begin
inherited;
end;

procedure TNeoScroll.MouseLeave(Const aX, aY  : Single);
begin
inherited;
{ Inércia do scroll é gerida pelo proxy VSync — não encerrar no Leave. }
end;

procedure TNeoScroll.MouseDown(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
begin
inherited;
{ Drag unificado em ProcessPointerScroll (VSync). }
end;

procedure TNeoScroll.MouseMove(const aShift: TShiftState; const aX, aY: Single);
begin
inherited;
end;

procedure TNeoScroll.MouseUp(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
begin
inherited;
end;

procedure TNeoScroll.OnPhysicalInertiaChanged(const aNewPosition: TPointF);
var
   LDelta : TPointF;
   LMinX  : Single;
   LMinY  : Single;
   LResX  : Single;
   LResY  : Single;
begin
If FScrollAniID > -1 Then
   Exit;

LDelta := PointF(aNewPosition.X - FLastPos.X, aNewPosition.Y - FLastPos.Y);
LMinX  := GetMinOffsetX;
LMinY  := GetMinOffsetY;

If FUseX And (Abs(LDelta.X) > 0) Then
   Begin
   LResX := 1.0;
   If (FIniPos.X < LMinX) Or (FIniPos.X > 0) Then
      Begin
      LResX := 0.5;
      If Not FPtrDragging Then
         FInertia.Friction(10.0);
      End
   Else If Not FPtrDragging Then
      FInertia.Friction(FFriction);

   FIniPos.X := FIniPos.X + (LDelta.X * LResX);

   If FPtrDragging Then
      FIniPos.X := EnsureRange(FIniPos.X, LMinX - 150, 150)
   Else If (FIniPos.X < LMinX - 100) Or (FIniPos.X > 100) Then
      Begin
      FIniPos.X := EnsureRange(FIniPos.X, LMinX - 100, 100);
      FInertia.Stop;
      CheckOverscroll;
      End;
   End;

If FUseY And (Abs(LDelta.Y) > 0) Then
   Begin
   LResY := 1.0;
   If (FIniPos.Y < LMinY) Or (FIniPos.Y > 0) Then
      Begin
      LResY := 0.5;
      If Not FPtrDragging Then
         FInertia.Friction(10.0);
      End
   Else If Not FPtrDragging Then
      FInertia.Friction(FFriction);

   FIniPos.Y := FIniPos.Y + (LDelta.Y * LResY);

   If FPtrDragging Then
      FIniPos.Y := EnsureRange(FIniPos.Y, LMinY - 150, 150)
   Else If (FIniPos.Y < LMinY - 100) Or (FIniPos.Y > 100) Then
      Begin
      FIniPos.Y := EnsureRange(FIniPos.Y, LMinY - 100, 100);
      FInertia.Stop;
      CheckOverscroll;
      End;
   End;

FLastPos := aNewPosition;
DistributControls;
end;

procedure TNeoScroll.OnPhysicalInertiaStopped;
begin
CheckOverscroll;
end;

procedure TNeoScroll.DistributControls;
begin
ApplyContainerOffset;
If FScrollBar <> Nil Then
   Begin
   FScrollBar.SyncFromHost;
   FScrollBar.NotifyScrollActivity;
   End;
InvalidateControl;
end;

function TNeoScroll.Friction(aValue: Single): TNeoScroll;
begin
Result    := Self;
FFriction := aValue;
FInertia.Friction(aValue);
end;

procedure TNeoScroll.ResetPositions;
begin
FIniPos.X := FContainer.PropX;
FIniPos.Y := FContainer.PropY;
end;

function TNeoScroll.ScrollBoth: TNeoScroll;
begin
Result := Self;
FUseX  := True;
FUseY  := True;
end;

Function TNeoScroll.CanHandleDrag(Const aDx, aDy : Single) : Boolean;
Begin
If FUseX And FUseY Then
   Result := True
Else If FUseY Then
   Result := Abs(aDy) >= (Abs(aDx) * 0.8)
Else If FUseX Then
   Result := Abs(aDx) >= (Abs(aDy) * 0.8)
Else
   Result := False;
End;

function TNeoScroll.ScrollHorizontal: TNeoScroll;
begin
Result := Self;
FUseX  := True;
FUseY  := False;
end;

function TNeoScroll.ScrollVertical: TNeoScroll;
begin
Result := Self;
FUseX  := False;
FUseY  := True;
end;

end.
