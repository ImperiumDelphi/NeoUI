Unit NeoUI.Navigation;

{ ============================================================================ }
{ ISNavigation — Componentes de Navegação Material 3 para ISFramework           }
{                                                                               }
{ Componentes:                                                                  }
{   TNeoNavigationBar    — Barra horizontal (mobile bottom nav, 3-5 itens)       }
{   TNeoNavigationRail   — Coluna vertical (tablet, 3-7 itens)                   }
{   TNeoNavigationDrawer — Painel lateral modal (desktop/tablet)                 }
{ ============================================================================ }

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Math.Vectors,
   System.Skia,
   FMX.Types,
   FMX.Graphics,
   FMX.Controls,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Objects,
   NeoUI.WidgetBase,
   NeoUI.Ani,
   NeoUI.Theme;

Type

   { Forward Declarations }
   TNeoNavItem                     = Class;
   TNeoNavigationBar               = Class;
   TNeoNavigationBarBuilder        = Class;
   TNeoNavigationBarItemBuilder    = Class;
   TNeoNavigationRail              = Class;
   TNeoNavigationRailBuilder       = Class;
   TNeoNavigationRailItemBuilder   = Class;
   TNeoNavigationDrawer            = Class;
   TNeoNavigationDrawerBuilder     = Class;
   TNeoNavigationDrawerItemBuilder = Class;

   TNeoNavOnChangeEvent = Reference To Procedure(aIndex : Integer);

   { ======================================================================== }
   { TNeoNavItem — Elemento Visual de cada Destino de Navegação                }
   { ======================================================================== }
   {
     Representa um item individual de navegação (ícone + label + indicador Oval).
     O indicador M3 é um Oval de 56x32dp que aparece com animação Spring ao
     selecionar. a cor segue SecondaryContainer do tema.
   }
   TNeoNavItem = Class(TNeoClickableWidget)
   Private
      FIconName   : String;
      FLabel      : String;
      FBadge      : String;
      FSelected   : Boolean;
      FAnimStep   : Single;  // 0.0 = Deselected, 1.0 = Selected
      FAnimID     : Integer;
      FIconPath   : ISkPath;
      FIconColor  : TAlphaColor;
      FLabelColor : TAlphaColor;
      FIndColor   : TAlphaColor; // Cor do indicador Oval
      FDrawPaint  : ISkPaint;
      FBadgePaint : ISkPaint;
      FIndicatorRound : ISkRoundRect;
      FVertical   : Boolean;     // True = Modo Rail (ícone centralizado, label abaixo)
      FOnNavClick : TNotifyEvent;

      Procedure SetSelected(const aValue : Boolean);
      Procedure AnimateIndicator(const aTarget : Single);
      Procedure CacheIconPath;

   Protected
      Procedure DoClick(Const aX, aY : Single); Override;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;

   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Procedure SetIconName (Const aValue : String);
      Procedure SetLabel    (Const aValue : String);
      Procedure SetBadge    (Const aValue : String);
      Procedure SetVertical (Const aValue : Boolean);

      Property IsSelected  : Boolean        Read FSelected      Write SetSelected;
      Property OnNavClick  : TNotifyEvent   Read FOnNavClick    Write FOnNavClick;
   End;

   { ======================================================================== }
   { TNeoNavigationBar — Barra Horizontal de Navegação (Mobile)                }
   { ======================================================================== }
   TNeoNavigationBar = Class(TNeoRectangle)
   Private
      FItems        : Array Of TNeoNavItem;
      FSelectedIndex: Integer;
      FOnChange     : TNeoNavOnChangeEvent;

      Procedure ItemClicked(aSender : TObject);
      Procedure UpdateItemSizes;

   Protected
      Procedure Resize; Override;

   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Procedure AddItem       (const aItem : TNeoNavItem);
      Procedure SelectIndex   (const aIndex : Integer);

      Function  BeginConfig   : TNeoNavigationBarBuilder;

      Property OnChange          : TNeoNavOnChangeEvent  Read FOnChange    Write FOnChange;
   End;

   { ======================================================================== }
   { TNeoNavigationBarBuilder                                                  }
   { ======================================================================== }
   TNeoNavigationBarBuilder = Class
   Private
      FOwner : TNeoNavigationBar;
   Public
      Constructor Create(aOwner : TNeoNavigationBar);
      Function Item         : TNeoNavigationBarItemBuilder;
      Function SelectedIndex(const aValue : Integer) : TNeoNavigationBarBuilder;
      Function OnChange     (const aProc : TNeoNavOnChangeEvent) : TNeoNavigationBarBuilder;
      Function Done         : TNeoNavigationBar;
   End;

   { ======================================================================== }
   { TNeoNavigationBarItemBuilder                                              }
   { ======================================================================== }
   TNeoNavigationBarItemBuilder = Class
   Private
      FParent  : TNeoNavigationBarBuilder;
      FItem    : TNeoNavItem;
   Public
      Constructor Create(aParent : TNeoNavigationBarBuilder);
      Function Icon   (const aValue : String) : TNeoNavigationBarItemBuilder;
      Function Label_ (const aValue : String) : TNeoNavigationBarItemBuilder;
      Function Badge  (const aValue : String) : TNeoNavigationBarItemBuilder;
      Function Done   : TNeoNavigationBarBuilder;
   End;

   { ======================================================================== }
   { TNeoNavigationRail — Coluna Vertical de Navegação (Tablet)                }
   { ======================================================================== }
   TNeoNavigationRail = Class(TNeoRectangle)
   Private
      FItems        : Array Of TNeoNavItem;
      FSelectedIndex: Integer;
      FOnChange     : TNeoNavOnChangeEvent;
      FFabIcon      : String;
      FFabControl   : TNeoCoreControl;

      Procedure ItemClicked(aSender : TObject);
      Procedure UpdateItemLayout;
      Procedure BuildFab;

   Protected
      Procedure Resize; Override;

   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Procedure AddItem       (const aItem : TNeoNavItem);
      Procedure SelectIndex   (const aIndex : Integer);

      Function  BeginConfig   : TNeoNavigationRailBuilder;

      Property OnChange          : TNeoNavOnChangeEvent  Read FOnChange    Write FOnChange;
   End;

   { ======================================================================== }
   { TNeoNavigationRailBuilder                                                 }
   { ======================================================================== }
   TNeoNavigationRailBuilder = Class
   Private
      FOwner : TNeoNavigationRail;
   Public
      Constructor Create(aOwner : TNeoNavigationRail);
      Function FabIcon      (const aValue : String) : TNeoNavigationRailBuilder;
      Function Item         : TNeoNavigationRailItemBuilder;
      Function SelectedIndex(const aValue : Integer) : TNeoNavigationRailBuilder;
      Function OnChange     (const aProc : TNeoNavOnChangeEvent) : TNeoNavigationRailBuilder;
      Function Done         : TNeoNavigationRail;
   End;

   { ======================================================================== }
   { TNeoNavigationRailItemBuilder                                             }
   { ======================================================================== }
   TNeoNavigationRailItemBuilder = Class
   Private
      FParent : TNeoNavigationRailBuilder;
      FItem   : TNeoNavItem;
   Public
      Constructor Create(aParent : TNeoNavigationRailBuilder);
      Function Icon   (const aValue : String) : TNeoNavigationRailItemBuilder;
      Function Label_ (const aValue : String) : TNeoNavigationRailItemBuilder;
      Function Badge  (const aValue : String) : TNeoNavigationRailItemBuilder;
      Function Done   : TNeoNavigationRailBuilder;
   End;

   { ======================================================================== }
   { TNeoNavigationDrawer — Painel Lateral de Navegação (Desktop)              }
   { ======================================================================== }
   TNeoNavDrawerItem = Record
      IconName  : String;
      LabelText : String;
      IsDivider : Boolean;
      IsHeader  : Boolean;
      IsSelected: Boolean;
      AnimStep  : Single;
      AnimID    : Integer;
   End;

   TNeoNavigationDrawer = Class(TNeoClickableWidget)
   Private
      FItems          : Array Of TNeoNavDrawerItem;
      FHeaderTitle    : String;
      FHeaderSubtitle : String;
      FIsOpen         : Boolean;
      FSelectedIndex  : Integer;
      FOnChange       : TNeoNavOnChangeEvent;
      FOverlay        : TNeoRectangle;
      FAnimID         : Integer;
      FTranslateX     : Single;
      FDrawerWidth    : Single;
      FDrawPaint      : ISkPaint;

      Procedure AnimateOpenClose(const aTarget : Single);
      Function  GetDrawItemRect(const aIndex : Integer) : TRectF;

   Protected
      Procedure DoClick   (Const aX, aY : Single); Override;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure Resize    ; Override;

   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Procedure AddItem    (const aIconName, aLabel : String);
      Procedure AddDivider;
      Procedure AddHeader  (const aTitle, aSubtitle : String);
      Procedure SelectIndex(const aIndex : Integer);
      Procedure Open;
      Procedure Close;
      Procedure ToggleOpen;

      Function BeginConfig  : TNeoNavigationDrawerBuilder;

      Property IsOpen           : Boolean              Read FIsOpen;
      Property OnChange         : TNeoNavOnChangeEvent  Read FOnChange Write FOnChange;
   End;

   { ======================================================================== }
   { TNeoNavigationDrawerBuilder                                               }
   { ======================================================================== }
   TNeoNavigationDrawerBuilder = Class
   Private
      FOwner : TNeoNavigationDrawer;
   Public
      Constructor Create(aOwner : TNeoNavigationDrawer);
      Function Header        (const aTitle, aSubtitle : String) : TNeoNavigationDrawerBuilder;
      Function Item          : TNeoNavigationDrawerItemBuilder;
      Function Divider       : TNeoNavigationDrawerBuilder;
      Function SelectedIndex (const aValue : Integer) : TNeoNavigationDrawerBuilder;
      Function OnChange      (const aProc : TNeoNavOnChangeEvent) : TNeoNavigationDrawerBuilder;
      Function Done          : TNeoNavigationDrawer;
   End;

   { ======================================================================== }
   { TNeoNavigationDrawerItemBuilder                                           }
   { ======================================================================== }
   TNeoNavigationDrawerItemBuilder = Class
   Private
      FParent    : TNeoNavigationDrawerBuilder;
      FIconName  : String;
      FLabelText : String;
   Public
      Constructor Create(aParent : TNeoNavigationDrawerBuilder);
      Function Icon   (const aValue : String) : TNeoNavigationDrawerItemBuilder;
      Function Label_ (const aValue : String) : TNeoNavigationDrawerItemBuilder;
      Function Done   : TNeoNavigationDrawerBuilder;
   End;

Implementation

{ ============================================================================ }
{ TNeoNavItem                                                                   }
{ ============================================================================ }

Constructor TNeoNavItem.Create;
Begin
Inherited Create;
FIconName   := '';
FLabel      := '';
FBadge      := '';
FSelected   := False;
FAnimStep   := 0.0;
FAnimID     := 0;
FIconPath   := Nil;
FVertical   := False;
FIconColor  := $FF49454F; // M3 OnSurfaceVariant
FLabelColor := $FF49454F;
FIndColor   := $FFFFD8E4; // M3 SecondaryContainer
FDrawPaint  := TSkPaint.Create;
FDrawPaint.AntiAlias := True;
FBadgePaint := TSkPaint.Create;
FBadgePaint.AntiAlias := True;
FIndicatorRound := TSkRoundRect.Create;
PropHitTest := True;
End;

Destructor TNeoNavItem.Destroy;
Begin
If FAnimID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FAnimID);
   FAnimID := 0;
   End;
FIconPath := Nil;
Inherited;
End;

Procedure TNeoNavItem.CacheIconPath;
Var
   LSvg : String;
Begin
FIconPath := Nil;
If FIconName = '' Then Exit;
LSvg := TNeoIconRegistry.Instance.GetInternalIcon(FIconName);
If LSvg <> '' Then
   FIconPath := TNeoIconRegistry.Instance.GetInternalPath(FIconName);
End;

Procedure TNeoNavItem.SetIconName(Const aValue : String);
Begin
FIconName := aValue;
CacheIconPath;
MarkDirty;
End;

Procedure TNeoNavItem.SetLabel(Const aValue : String);
Begin
FLabel := aValue;
MarkDirty;
End;

Procedure TNeoNavItem.SetBadge(Const aValue : String);
Begin
FBadge := aValue;
MarkDirty;
End;

Procedure TNeoNavItem.SetVertical(Const aValue : Boolean);
Begin
FVertical := aValue;
MarkDirty;
End;

Procedure TNeoNavItem.SetSelected(Const aValue : Boolean);
Begin
If FSelected = aValue Then Exit;
FSelected := aValue;
If FSelected Then
   AnimateIndicator(1.0)
Else
   AnimateIndicator(0.0);
End;

Procedure TNeoNavItem.AnimateIndicator(Const aTarget : Single);
Begin
If FAnimID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FAnimID);
   FAnimID := 0;
   End;

FAnimID := TNeoAnimator.Setup
   .StartFrom(FAnimStep)
   .FinishAt(aTarget)
   .Duration(0.25)
   .Interpolation.Cubic
   .AnimateFloat(
      Procedure(aId : Integer; aValue : Single)
      Begin
      FAnimStep := aValue;
      MarkDirty;
      End)
   .OnFinish(
      Procedure
      Begin
      FAnimID   := 0;
      FAnimStep := aTarget;
      MarkDirty;
      End)
   .Start;
End;

Procedure TNeoNavItem.DoClick(Const aX, aY : Single);
Begin
Inherited;
If Assigned(FOnNavClick) Then
   FOnNavClick(Self);
End;

Procedure TNeoNavItem.PaintBackground(Const aCanvas : ISkCanvas);
Var
   LPaint      : ISkPaint;
   LIndW       : Single;
   LIndH       : Single;
   LIndX       : Single;
   LIndY       : Single;
   LRadii      : TSkRoundRectRadii;
   LRoundRect  : ISkRoundRect;
Begin
If FAnimStep <= 0.001 Then Exit;

LPaint := FDrawPaint;
LPaint.AntiAlias := True;
LPaint.Style     := TSkPaintStyle.Fill;

// Cor do Indicador interpolada com Alpha conforme AnimStep
LPaint.Color := TNeoColors.WithAlpha(FIndColor, FAnimStep);

// Dimensões M3: 56 x 32 dp centralizados horizontalmente
LIndW := 56;
LIndH := 32;

If FVertical Then
   Begin
   // Rail: Indicator centralizado no topo do item antes do label
   LIndX := (PropWidth - LIndW) / 2;
   LIndY := 4; // Margem do topo
   End
Else
   Begin
   // Bar: Indicator centralizado horizontalmente acima do label
   LIndX := (PropWidth  - LIndW) / 2;
   LIndY := (PropHeight - 48) / 2 - 4; // Acima do label
   End;

// Oval (raio = metade da altura = 16)
LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(16, 16);
LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(16, 16);
LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(16, 16);
LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(16, 16);

FIndicatorRound.SetRect(TRectF.Create(LIndX, LIndY, LIndX + LIndW, LIndY + LIndH), LRadii);
LRoundRect := FIndicatorRound;
aCanvas.DrawRoundRect(LRoundRect, LPaint);
End;

Procedure TNeoNavItem.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LPaint      : ISkPaint;
   LBadgePaint : ISkPaint;
   LIconSize   : Single;
   LIconX      : Single;
   LIconY      : Single;
   LLabelY     : Single;
   LIndH       : Single;
   LMatrix     : TMatrix;
   LIconBounds : TRectF;
   LFont       : ISkFont;
   LTextW      : Single;
   LTextX      : Single;
   LColor      : TAlphaColor;
Begin
LPaint := FDrawPaint;
LPaint.AntiAlias := True;
LPaint.Style     := TSkPaintStyle.Fill;

LIndH     := 32;
LIconSize := 24;

// Cor do ícone: interpola OnSurfaceVariant → OnSecondaryContainer
LColor := TNeoColors.Blend($FF1D192B, FIconColor, FAnimStep); // M3 OnSecondaryContainer → OnSurfaceVariant

LPaint.Color := LColor;

// Posição do ícone conforme modo vertical (Rail) ou horizontal (Bar)
If FVertical Then
   Begin
   LIconX  := (PropWidth - LIconSize) / 2;
   LIconY  := 4 + (LIndH - LIconSize) / 2; // Centro do Indicator
   LLabelY := LIconY + LIconSize + 4;
   End
Else
   Begin
   LIconX  := (PropWidth  - LIconSize) / 2;
   LIconY  := (PropHeight - 48) / 2 - 4 + (LIndH - LIconSize) / 2;
   LLabelY := LIconY + LIconSize + 4;
   End;

// Desenha o Ícone
If Assigned(FIconPath) Then
   Begin
   LIconBounds := FIconPath.Bounds;
   LMatrix     := TMatrix.Identity;
   If (LIconBounds.Width > 0) And (LIconBounds.Height > 0) Then
      Begin
      LMatrix     := TMatrix.CreateScaling(LIconSize / LIconBounds.Width, LIconSize / LIconBounds.Height);
      LMatrix.m31 := LIconX - LIconBounds.Left * (LIconSize / LIconBounds.Width);
      LMatrix.m32 := LIconY - LIconBounds.Top  * (LIconSize / LIconBounds.Height);
      End;
   aCanvas.Save;
   aCanvas.Concat(LMatrix);
   aCanvas.DrawPath(FIconPath, LPaint);
   aCanvas.Restore;
   End;

// Badge no canto superior direito do ícone
If FBadge <> '' Then
   Begin
   LBadgePaint           := FBadgePaint;
   LBadgePaint.AntiAlias := True;
   LBadgePaint.Style     := TSkPaintStyle.Fill;
   LBadgePaint.Color     := $FFB3261E; // M3 Error Color
   aCanvas.DrawCircle(LIconX + LIconSize, LIconY, 6, LBadgePaint);
   End;

// Label abaixo do ícone
If FLabel <> '' Then
   Begin
   LFont := TNeoCoreControl.CachedFont('Roboto', 11, TSkFontStyle.Normal);

   LTextW := LFont.MeasureText(FLabel);
   LTextX := (PropWidth - LTextW) / 2;

   LPaint.Color := TNeoColors.Blend($FF1D192B, $FF49454F, 1.0 - FAnimStep);

   aCanvas.DrawSimpleText(FLabel, LTextX, LLabelY + 11, LFont, LPaint);
   End;
End;

{ ============================================================================ }
{ TNeoNavigationBar                                                              }
{ ============================================================================ }

Constructor TNeoNavigationBar.Create;
Begin
Inherited Create;
PropHeight := 80; // M3 NavigationBar height
Background.Color($FFFEF7FF).Done; // M3 Surface
FSelectedIndex := -1;
End;

Destructor TNeoNavigationBar.Destroy;
Begin
SetLength(FItems, 0);
Inherited;
End;

Procedure TNeoNavigationBar.AddItem(Const aItem : TNeoNavItem);
Begin
SetLength(FItems, Length(FItems) + 1);
FItems[High(FItems)] := aItem;

aItem.SetVertical(False);
aItem.OnNavClick := ItemClicked;
AddChild(aItem);
UpdateItemSizes;

// Seleciona o primeiro por padrão
If Length(FItems) = 1 Then
   SelectIndex(0);
End;

Procedure TNeoNavigationBar.SelectIndex(Const aIndex : Integer);
Var
   Li : Integer;
Begin
If (aIndex < 0) Or (aIndex > High(FItems)) Then Exit;
FSelectedIndex := aIndex;
For Li := 0 To High(FItems) Do
   FItems[Li].IsSelected := (Li = FSelectedIndex);
End;

Procedure TNeoNavigationBar.ItemClicked(aSender : TObject);
Var
   Li : Integer;
Begin
For Li := 0 To High(FItems) Do
   Begin
   If FItems[Li] = aSender Then
      Begin
      If FSelectedIndex = Li Then Exit; // Já selecionado
      SelectIndex(Li);
      If Assigned(FOnChange) Then FOnChange(Li);
      Exit;
      End;
   End;
End;

Procedure TNeoNavigationBar.UpdateItemSizes;
Var
   LCount  : Integer;
   LItemW  : Single;
   Li      : Integer;
Begin
LCount := Length(FItems);
If LCount = 0 Then Exit;

LItemW := PropWidth / LCount;
For Li := 0 To High(FItems) Do
   Begin
   FItems[Li].PropX := Li * LItemW;
   FItems[Li].PropY := 0;
   FItems[Li].PropWidth := LItemW;
   FItems[Li].PropHeight := PropHeight;
   End;
End;

Procedure TNeoNavigationBar.Resize;
Begin
Inherited;
UpdateItemSizes;
End;

Function TNeoNavigationBar.BeginConfig : TNeoNavigationBarBuilder;
Begin
Result := TNeoNavigationBarBuilder.Create(Self);
End;

{ ============================================================================ }
{ TNeoNavigationBarBuilder                                                       }
{ ============================================================================ }

Constructor TNeoNavigationBarBuilder.Create(aOwner : TNeoNavigationBar);
Begin
FOwner := aOwner;
End;

Function TNeoNavigationBarBuilder.Item : TNeoNavigationBarItemBuilder;
Begin
Result := TNeoNavigationBarItemBuilder.Create(Self);
End;

Function TNeoNavigationBarBuilder.SelectedIndex(Const aValue : Integer) : TNeoNavigationBarBuilder;
Begin
FOwner.SelectIndex(aValue);
Result := Self;
End;

Function TNeoNavigationBarBuilder.OnChange(Const aProc : TNeoNavOnChangeEvent) : TNeoNavigationBarBuilder;
Begin
FOwner.OnChange := aProc;
Result := Self;
End;

Function TNeoNavigationBarBuilder.Done : TNeoNavigationBar;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoNavigationBarItemBuilder                                                   }
{ ============================================================================ }

Constructor TNeoNavigationBarItemBuilder.Create(aParent : TNeoNavigationBarBuilder);
Begin
FParent := aParent;
FItem   := TNeoNavItem.Create;
End;

Function TNeoNavigationBarItemBuilder.Icon(Const aValue : String) : TNeoNavigationBarItemBuilder;
Begin
FItem.SetIconName(aValue);
Result := Self;
End;

Function TNeoNavigationBarItemBuilder.Label_(Const aValue : String) : TNeoNavigationBarItemBuilder;
Begin
FItem.SetLabel(aValue);
Result := Self;
End;

Function TNeoNavigationBarItemBuilder.Badge(Const aValue : String) : TNeoNavigationBarItemBuilder;
Begin
FItem.SetBadge(aValue);
Result := Self;
End;

Function TNeoNavigationBarItemBuilder.Done : TNeoNavigationBarBuilder;
Begin
FParent.FOwner.AddItem(FItem);
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNavigationRail                                                             }
{ ============================================================================ }

Constructor TNeoNavigationRail.Create;
Begin
Inherited Create;
PropWidth := 80; // M3 NavigationRail min width
Background.Color($FFFEF7FF).Done; // M3 Surface
FSelectedIndex := -1;
FFabIcon       := '';
FFabControl    := Nil;
End;

Destructor TNeoNavigationRail.Destroy;
Begin
SetLength(FItems, 0);
Inherited;
End;

Procedure TNeoNavigationRail.AddItem(Const aItem : TNeoNavItem);
Begin
SetLength(FItems, Length(FItems) + 1);
FItems[High(FItems)] := aItem;

aItem.SetVertical(True);
aItem.OnNavClick := ItemClicked;
AddChild(aItem);
UpdateItemLayout;

If Length(FItems) = 1 Then
   SelectIndex(0);
End;

Procedure TNeoNavigationRail.SelectIndex(Const aIndex : Integer);
Var
   Li : Integer;
Begin
If (aIndex < 0) Or (aIndex > High(FItems)) Then Exit;
FSelectedIndex := aIndex;
For Li := 0 To High(FItems) Do
   FItems[Li].IsSelected := (Li = FSelectedIndex);
End;

Procedure TNeoNavigationRail.ItemClicked(aSender : TObject);
Var
   Li : Integer;
Begin
For Li := 0 To High(FItems) Do
   Begin
   If FItems[Li] = aSender Then
      Begin
      If FSelectedIndex = Li Then Exit;
      SelectIndex(Li);
      If Assigned(FOnChange) Then FOnChange(Li);
      Exit;
      End;
   End;
End;

Procedure TNeoNavigationRail.BuildFab;
Begin
If FFabIcon = '' Then Exit;
// FAB opcional no topo do Rail — usando ISIconButton como base
// O builder pode injetar o FAB; para agora deixamos o espaço
End;

Procedure TNeoNavigationRail.UpdateItemLayout;
Var
   LCount   : Integer;
   LItemH   : Single;
   LTopY    : Single;
   Li       : Integer;
Begin
LCount := Length(FItems);
If LCount = 0 Then Exit;

// Cada item tem altura de 56dp (M3 spec)
LItemH := 56;
// Itens ficam centralizados verticalmente, com espaço pro FAB no topo
LTopY := 88; // 24 de padding + 64 do FAB (se houver) ou apenas 24 marginTop
If FFabIcon = '' Then
   LTopY := (PropHeight - (LCount * LItemH)) / 2;

For Li := 0 To High(FItems) Do
   Begin
   FItems[Li].PropX      := 0;
   FItems[Li].PropY      := LTopY + Li * LItemH;
   FItems[Li].PropWidth  := PropWidth;
   FItems[Li].PropHeight := LItemH;
   End;
End;

Procedure TNeoNavigationRail.Resize;
Begin
Inherited;
UpdateItemLayout;
End;

Function TNeoNavigationRail.BeginConfig : TNeoNavigationRailBuilder;
Begin
Result := TNeoNavigationRailBuilder.Create(Self);
End;

{ ============================================================================ }
{ TNeoNavigationRailBuilder                                                      }
{ ============================================================================ }

Constructor TNeoNavigationRailBuilder.Create(aOwner : TNeoNavigationRail);
Begin
FOwner := aOwner;
End;

Function TNeoNavigationRailBuilder.FabIcon(Const aValue : String) : TNeoNavigationRailBuilder;
Begin
FOwner.FFabIcon := aValue;
FOwner.BuildFab;
Result := Self;
End;

Function TNeoNavigationRailBuilder.Item : TNeoNavigationRailItemBuilder;
Begin
Result := TNeoNavigationRailItemBuilder.Create(Self);
End;

Function TNeoNavigationRailBuilder.SelectedIndex(Const aValue : Integer) : TNeoNavigationRailBuilder;
Begin
FOwner.SelectIndex(aValue);
Result := Self;
End;

Function TNeoNavigationRailBuilder.OnChange(Const aProc : TNeoNavOnChangeEvent) : TNeoNavigationRailBuilder;
Begin
FOwner.OnChange := aProc;
Result := Self;
End;

Function TNeoNavigationRailBuilder.Done : TNeoNavigationRail;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoNavigationRailItemBuilder                                                  }
{ ============================================================================ }

Constructor TNeoNavigationRailItemBuilder.Create(aParent : TNeoNavigationRailBuilder);
Begin
FParent := aParent;
FItem   := TNeoNavItem.Create;
End;

Function TNeoNavigationRailItemBuilder.Icon(Const aValue : String) : TNeoNavigationRailItemBuilder;
Begin
FItem.SetIconName(aValue);
Result := Self;
End;

Function TNeoNavigationRailItemBuilder.Label_(Const aValue : String) : TNeoNavigationRailItemBuilder;
Begin
FItem.SetLabel(aValue);
Result := Self;
End;

Function TNeoNavigationRailItemBuilder.Badge(Const aValue : String) : TNeoNavigationRailItemBuilder;
Begin
FItem.SetBadge(aValue);
Result := Self;
End;

Function TNeoNavigationRailItemBuilder.Done : TNeoNavigationRailBuilder;
Begin
FParent.FOwner.AddItem(FItem);
Result := FParent;
Free;
End;

{ ============================================================================ }
{ TNeoNavigationDrawer                                                           }
{ ============================================================================ }

Constructor TNeoNavigationDrawer.Create;
Begin
Inherited Create;
FDrawerWidth    := 360; // M3 spec
PropWidth       := FDrawerWidth;
PropHeight      := 800; // inicial
FIsOpen         := False;
FTranslateX     := -FDrawerWidth; // Começa fora da tela (esquerda)
FSelectedIndex  := -1;
FHeaderTitle    := '';
FHeaderSubtitle := '';
FAnimID         := 0;
FDrawPaint      := TSkPaint.Create;
FDrawPaint.AntiAlias := True;
Background.Color($FFFEF7FF).Done; // M3 Surface
Background.Radius(0).Done;

// É necessário aplicar uma tradução inicial para esconder
PropX := -FDrawerWidth;

// Overlay escuro atrás
FOverlay := TNeoRectangle.Create;
FOverlay.Background.Color(TAlphaColors.Black).Done;
FOverlay.PropOpacity := 0;
FOverlay.PropHitTest := False;
End;

Destructor TNeoNavigationDrawer.Destroy;
Begin
If FAnimID <> 0 Then TNeoAnimator.CancelAnimation(FAnimID);
SetLength(FItems, 0);
FOverlay := Nil;
Inherited;
End;

Procedure TNeoNavigationDrawer.AddItem(Const aIconName, aLabel : String);
Var
   LItem : TNeoNavDrawerItem;
Begin
LItem.IconName   := aIconName;
LItem.LabelText  := aLabel;
LItem.IsDivider  := False;
LItem.IsHeader   := False;
LItem.IsSelected := False;
LItem.AnimStep   := 0;
LItem.AnimID     := 0;
SetLength(FItems, Length(FItems) + 1);
FItems[High(FItems)] := LItem;
MarkDirty;
End;

Procedure TNeoNavigationDrawer.AddDivider;
Var
   LItem : TNeoNavDrawerItem;
Begin
LItem.IconName   := '';
LItem.LabelText  := '';
LItem.IsDivider  := True;
LItem.IsHeader   := False;
LItem.IsSelected := False;
LItem.AnimStep   := 0;
LItem.AnimID     := 0;
SetLength(FItems, Length(FItems) + 1);
FItems[High(FItems)] := LItem;
MarkDirty;
End;

Procedure TNeoNavigationDrawer.AddHeader(Const aTitle, aSubtitle : String);
Var
   LItem : TNeoNavDrawerItem;
Begin
If (FHeaderTitle = '') And (FHeaderSubtitle = '') Then
   Begin
   FHeaderTitle    := aTitle;
   FHeaderSubtitle := aSubtitle;
   MarkDirty;
   Exit;
   End;

// Header secundário como item de grupo
LItem.IconName   := '';
LItem.LabelText  := aTitle;
LItem.IsDivider  := False;
LItem.IsHeader   := True;
LItem.IsSelected := False;
LItem.AnimStep   := 0;
LItem.AnimID     := 0;
SetLength(FItems, Length(FItems) + 1);
FItems[High(FItems)] := LItem;
MarkDirty;
End;

Procedure TNeoNavigationDrawer.SelectIndex(Const aIndex : Integer);
Var
   Li : Integer;
Begin
FSelectedIndex := aIndex;
For Li := 0 To High(FItems) Do
   Begin
   If FItems[Li].IsDivider Or FItems[Li].IsHeader Then Continue;
   FItems[Li].IsSelected := (Li = FSelectedIndex);
   End;
MarkDirty;
End;

Procedure TNeoNavigationDrawer.Open;
Begin
If FIsOpen Then Exit;
FIsOpen := True;
FOverlay.PropHitTest := True;
AnimateOpenClose(0);
End;

Procedure TNeoNavigationDrawer.Close;
Begin
If Not FIsOpen Then Exit;
FIsOpen := False;
FOverlay.PropHitTest := False;
AnimateOpenClose(-FDrawerWidth);
End;

Procedure TNeoNavigationDrawer.ToggleOpen;
Begin
If FIsOpen Then Close Else Open;
End;

Procedure TNeoNavigationDrawer.AnimateOpenClose(Const aTarget : Single);
Begin
If FAnimID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FAnimID);
   FAnimID := 0;
   End;

FAnimID := TNeoAnimator.Setup
   .StartFrom(FTranslateX)
   .FinishAt(aTarget)
   .Duration(0.30)
   .Interpolation.Cubic
   .AnimateFloat(
      Procedure(aId : Integer; aValue : Single)
      Begin
      FTranslateX := aValue;
      PropX       := FTranslateX;
      FOverlay.PropOpacity := System.Math.Min(0.4, System.Math.Max(0, (aValue + FDrawerWidth) / FDrawerWidth * 0.4));
      InvalidateControl;
      End)
   .OnFinish(
      Procedure
      Begin
      FAnimID := 0;
      End)
   .Start;
End;

Function TNeoNavigationDrawer.GetDrawItemRect(Const aIndex : Integer) : TRectF;
Var
   LY     : Single;
   Li     : Integer;
   LItem  : TNeoNavDrawerItem;
Begin
LY := 0;
// Header Area (72px se houver)
If (FHeaderTitle <> '') Or (FHeaderSubtitle <> '') Then
   LY := 72;

For Li := 0 To aIndex - 1 Do
   Begin
   LItem := FItems[Li];
   If LItem.IsHeader Then
      LY := LY + 40 // Group header height
   Else If LItem.IsDivider Then
      LY := LY + 17 // Divider height (1px + 8 margin top + 8 bottom)
   Else
      LY := LY + 56; // Item height
   End;

LItem := FItems[aIndex];
If LItem.IsHeader Then
   Result := TRectF.Create(0, LY, PropWidth, LY + 40)
Else If LItem.IsDivider Then
   Result := TRectF.Create(16, LY + 8, PropWidth - 16, LY + 9) // Linha fina
Else
   Result := TRectF.Create(12, LY, PropWidth - 12, LY + 56);
End;

Procedure TNeoNavigationDrawer.PaintBackground(Const aCanvas : ISkCanvas);
Var
   LPaint    : ISkPaint;
   LHeaderH  : Single;
Begin
// Fundo principal já é desenhado pelo Ancestor
LPaint := FDrawPaint;
LPaint.AntiAlias := True;
LPaint.Style     := TSkPaintStyle.Fill;

// Header do Drawer
If (FHeaderTitle <> '') Or (FHeaderSubtitle <> '') Then
   Begin
   LHeaderH := 72;
   LPaint.Color := $FFF3EDF7; // M3 Surface Container
   aCanvas.DrawRect(TRectF.Create(0, 0, PropWidth, LHeaderH), LPaint);
   End;
End;

Procedure TNeoNavigationDrawer.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LPaint     : ISkPaint;
   LFont      : ISkFont;
   Li         : Integer;
   LItem      : TNeoNavDrawerItem;
   LRect      : TRectF;
   LIconPath  : ISkPath;
   LMatrix    : TMatrix;
   LIconBnds  : TRectF;
   LIconSize  : Single;
   LIconX     : Single;
   LIconY     : Single;
   LIndRect   : TRectF;
Begin
LPaint := FDrawPaint;
LPaint.AntiAlias := True;
LPaint.Style     := TSkPaintStyle.Fill;

// Header
If (FHeaderTitle <> '') Or (FHeaderSubtitle <> '') Then
   Begin
   LFont := TNeoCoreControl.CachedFont('Roboto', 16, TSkFontStyle.Normal);
   LPaint.Color := $FF1D192B;
   aCanvas.DrawSimpleText(FHeaderTitle, 16, 36, LFont, LPaint);

   If FHeaderSubtitle <> '' Then
      Begin
      LFont        := TNeoCoreControl.CachedFont('Roboto', 12, TSkFontStyle.Normal);
      LPaint.Color := $FF49454F;
      aCanvas.DrawSimpleText(FHeaderSubtitle, 16, 56, LFont, LPaint);
      End;
   End;

// Itens
For Li := 0 To High(FItems) Do
   Begin
   LItem := FItems[Li];
   LRect := GetDrawItemRect(Li);
   LRect.Offset(0, 0); // Já em posição local

   If LItem.IsDivider Then
      Begin
      LPaint.Color := $1F000000; // 12% Black
      aCanvas.DrawRect(LRect, LPaint);
      Continue;
      End;

   If LItem.IsHeader Then
      Begin
      LFont        := TNeoCoreControl.CachedFont('Roboto', 12, TSkFontStyle.Normal);
      LPaint.Color := $FF49454F; // OnSurfaceVariant
      aCanvas.DrawSimpleText(LItem.LabelText, LRect.Left + 4, LRect.CenterPoint.Y + 4, LFont, LPaint);
      Continue;
      End;

   // Indicador Ativo
   If LItem.IsSelected Then
      Begin
      LIndRect   := TRectF.Create(LRect.Left, LRect.Top + (56 - 32) / 2, LRect.Right, LRect.Bottom - (56 - 32) / 2);
      LPaint.Color := $FFFFD8E4; // SecondaryContainer
      aCanvas.DrawRoundRect(LIndRect, 16, 16, LPaint);
      End;

   // Ícone
   LIconPath := TNeoIconRegistry.Instance.GetInternalPath(LItem.IconName);

   If Assigned(LIconPath) Then
      Begin
      LIconBnds := LIconPath.Bounds;
      If (LIconBnds.Width > 0) And (LIconBnds.Height > 0) Then
         Begin
         LIconSize   := 24.0;
         LIconX      := LRect.Left + 16.0;
         LIconY      := LRect.CenterPoint.Y - LIconSize / 2;
         LMatrix     := TMatrix.CreateScaling(LIconSize / LIconBnds.Width, LIconSize / LIconBnds.Height);
         LMatrix.m31 := LIconX - LIconBnds.Left * (LIconSize / LIconBnds.Width);
         LMatrix.m32 := LIconY - LIconBnds.Top  * (LIconSize / LIconBnds.Height);

         If LItem.IsSelected Then
            LPaint.Color := $FF1D192B   // M3 OnSecondaryContainer
         Else
            LPaint.Color := $FF49454F;  // M3 OnSurfaceVariant

         aCanvas.Save;
         aCanvas.Concat(LMatrix);
         aCanvas.DrawPath(LIconPath, LPaint);
         aCanvas.Restore;
         End;
      End;

   // Label
   LFont := TNeoCoreControl.CachedFont('Roboto', 14, TSkFontStyle.Normal);
   If LItem.IsSelected Then
      LPaint.Color := $FF1D192B    // M3 OnSecondaryContainer
   Else
      LPaint.Color := $FF49454F;   // M3 OnSurfaceVariant

   aCanvas.DrawSimpleText(LItem.LabelText, LRect.Left + 16 + 24 + 12, LRect.CenterPoint.Y + 5, LFont, LPaint);
   End;
End;

Procedure TNeoNavigationDrawer.DoClick(Const aX, aY : Single);
Var
   Li      : Integer;
   LRect   : TRectF;
   LFound  : Boolean;
Begin
LFound := False;
For Li := 0 To High(FItems) Do
   Begin
   If FItems[Li].IsDivider Or FItems[Li].IsHeader Then Continue;
   LRect := GetDrawItemRect(Li);
   If TRectF.Create(0, LRect.Top, PropWidth, LRect.Bottom).Contains(TPointF.Create(aX, aY)) Then
      Begin
      SelectIndex(Li);
      If Assigned(FOnChange) Then FOnChange(Li);
      LFound := True;
      Break;
      End;
   End;
If Not LFound And Not TRectF.Create(0, 0, PropWidth, PropHeight).Contains(TPointF.Create(aX, aY)) Then
   Close;
End;

Procedure TNeoNavigationDrawer.Resize;
Begin
Inherited;
MarkDirty;
End;

Function TNeoNavigationDrawer.BeginConfig : TNeoNavigationDrawerBuilder;
Begin
Result := TNeoNavigationDrawerBuilder.Create(Self);
End;

{ ============================================================================ }
{ TNeoNavigationDrawerBuilder                                                    }
{ ============================================================================ }

Constructor TNeoNavigationDrawerBuilder.Create(aOwner : TNeoNavigationDrawer);
Begin
FOwner := aOwner;
End;

Function TNeoNavigationDrawerBuilder.Header(Const aTitle, aSubtitle : String) : TNeoNavigationDrawerBuilder;
Begin
FOwner.AddHeader(aTitle, aSubtitle);
Result := Self;
End;

Function TNeoNavigationDrawerBuilder.Item : TNeoNavigationDrawerItemBuilder;
Begin
Result := TNeoNavigationDrawerItemBuilder.Create(Self);
End;

Function TNeoNavigationDrawerBuilder.Divider : TNeoNavigationDrawerBuilder;
Begin
FOwner.AddDivider;
Result := Self;
End;

Function TNeoNavigationDrawerBuilder.SelectedIndex(Const aValue : Integer) : TNeoNavigationDrawerBuilder;
Begin
FOwner.SelectIndex(aValue);
Result := Self;
End;

Function TNeoNavigationDrawerBuilder.OnChange(Const aProc : TNeoNavOnChangeEvent) : TNeoNavigationDrawerBuilder;
Begin
FOwner.OnChange := aProc;
Result := Self;
End;

Function TNeoNavigationDrawerBuilder.Done : TNeoNavigationDrawer;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoNavigationDrawerItemBuilder                                                }
{ ============================================================================ }

Constructor TNeoNavigationDrawerItemBuilder.Create(aParent : TNeoNavigationDrawerBuilder);
Begin
FParent    := aParent;
FIconName  := '';
FLabelText := '';
End;

Function TNeoNavigationDrawerItemBuilder.Icon(Const aValue : String) : TNeoNavigationDrawerItemBuilder;
Begin
FIconName := aValue;
Result    := Self;
End;

Function TNeoNavigationDrawerItemBuilder.Label_(Const aValue : String) : TNeoNavigationDrawerItemBuilder;
Begin
FLabelText := aValue;
Result     := Self;
End;

Function TNeoNavigationDrawerItemBuilder.Done : TNeoNavigationDrawerBuilder;
Begin
FParent.FOwner.AddItem(FIconName, FLabelText);
Result := FParent;
Free;
End;

End.
