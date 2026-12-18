{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1
*******************************************************************************}
unit NeoUI.DataCardTree;

interface

uses
   System.Types,
   System.UITypes,
   System.Classes,
   System.SysUtils,
   System.Math,
   System.Generics.Collections,
   System.Hash,
   System.Skia,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.WidgetBase,
   NeoUI.Card,
   NeoUI.DataCard,
   NeoUI.CoreIcon,
   NeoUI.PhysicalInertia,
   NeoUI.ScrollBar;

type
   TNeoDataCardTree = class;
   TNeoDataCardTreeNode = class;
   TNeoDataCardTreeExpanderBuilder = class;
   TNeoDataCardTreeLinesBuilder = class;

   TNeoDataCardTreeExpanderSide = (tesRight, tesLeft);

   { Pares fechado/aberto (ícones do registry NeoUI). }
   TNeoDataCardTreeExpanderKind = (
      tekChevron,      { Next / Down }
      tekPlusMinus,    { Add / Minus }
      tekPlusMinusBox, { PlusBox / MinusBox }
      tekCircle,       { CircleAdd / CircleRemove }
      tekCustom        { OpenIcon / CloseIcon }
   );

   TNeoTreeFlatEntry = record
      Node   : TNeoDataCardTreeNode;
      Level  : Integer;
      PosY   : Single;
      Height : Single;
   end;

   TNeoTreeStampCache = record
      Snapshot : ISkImage;
      Key      : UInt64;
   end;

   { .Expander.Left/Right.Chevron|PlusMinus|...OpenIcon().CloseIcon().Size().Done }
   TNeoDataCardTreeExpanderBuilder = class
   private
      FOwner : TNeoDataCardTree;
   public
      constructor Create(aOwner : TNeoDataCardTree);
      function Left : TNeoDataCardTreeExpanderBuilder;
      function Right : TNeoDataCardTreeExpanderBuilder;
      { Estilos (pares de ícone) }
      function Chevron : TNeoDataCardTreeExpanderBuilder;
      function PlusMinus : TNeoDataCardTreeExpanderBuilder;
      function PlusMinusBox : TNeoDataCardTreeExpanderBuilder;
      function Circle : TNeoDataCardTreeExpanderBuilder;
      function OpenIcon(const aName : String) : TNeoDataCardTreeExpanderBuilder;   { colapsado → abrir }
      function CloseIcon(const aName : String) : TNeoDataCardTreeExpanderBuilder;  { expandido → fechar }
      function Color(const aValue : TAlphaColor) : TNeoDataCardTreeExpanderBuilder;
      Function IconSize(Const aValue : Single) : TNeoDataCardTreeExpanderBuilder;
      function Padding(const aValue : Single) : TNeoDataCardTreeExpanderBuilder; { folga da borda L/R do card }
      function Size(const aValue : Single) : TNeoDataCardTreeExpanderBuilder; overload; { W = H }
      function Size(const aWidth, aHeight : Single) : TNeoDataCardTreeExpanderBuilder; overload;
      function Width(const aValue : Single) : TNeoDataCardTreeExpanderBuilder; { só largura }
      function Done : TNeoDataCardTree;
   end;

   { .Lines.Thickness().Color().Done — guias da árvore (opt-in) }
   TNeoDataCardTreeLinesBuilder = class
   private
      FOwner : TNeoDataCardTree;
   public
      constructor Create(aOwner : TNeoDataCardTree);
      function Thickness(const aValue : Single) : TNeoDataCardTreeLinesBuilder;
      function Color(const aValue : TAlphaColor) : TNeoDataCardTreeLinesBuilder;
      function Done : TNeoDataCardTree;
   end;

   TNeoDataCardTreeNode = class
   private
      FOwner         : TNeoDataCardTree;
      FParent        : TNeoDataCardTreeNode;
      FChildren      : TObjectList<TNeoDataCardTreeNode>;
      FTemplateName  : String;
      FValues        : TArray<String>;
      FExpanded      : Boolean;
      FCanExpand     : Boolean;
      FExpandedSet   : Boolean;
      function GetChildCount : Integer;
      function GetChild(aIndex : Integer) : TNeoDataCardTreeNode;
      function ShowsExpander : Boolean;
   public
      constructor Create(aOwner : TNeoDataCardTree; aParent : TNeoDataCardTreeNode;
         const aTemplateName : String; const aValues : TArray<String>);
      destructor Destroy; override;

      function AddChild(const aTemplateName : String; const aValues : TArray<String>) : TNeoDataCardTreeNode;
      function RemoveChild(aNode : TNeoDataCardTreeNode) : TNeoDataCardTreeNode;
      function DeleteChild(aIndex : Integer) : TNeoDataCardTreeNode;
      function ClearChildren : TNeoDataCardTreeNode;
      function Expanded(const aValue : Boolean) : TNeoDataCardTreeNode;
      function CanExpand(const aValue : Boolean = True) : TNeoDataCardTreeNode;
      function EndNode : TNeoDataCardTree;

      property Owner : TNeoDataCardTree read FOwner;
      property Parent : TNeoDataCardTreeNode read FParent;
      property TemplateName : String read FTemplateName write FTemplateName;
      property Values : TArray<String> read FValues write FValues;
      property PropExpanded : Boolean read FExpanded write FExpanded;
      property ChildCount : Integer read GetChildCount;
      property Children[aIndex : Integer] : TNeoDataCardTreeNode read GetChild;
   end;

   INeoDSLDataCardTree = interface
      ['{C0E10044-5A10-4E21-9B01-000000000044}']
      function TreeIndent(const aValue : Single) : TNeoDataCardTree;
      function Expander : TNeoDataCardTreeExpanderBuilder;
      function Chevron : TNeoDataCardTreeExpanderBuilder;
      function Lines : TNeoDataCardTreeLinesBuilder;
      function DefaultExpanded(const aValue : Boolean) : TNeoDataCardTree;
      function Spacing(const aValue : Single) : TNeoDataCardTree;
      function Padding(const aValue : Single) : TNeoDataCardTree; overload;
      function Padding(const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardTree; overload;
      function AutoHeight(const aValue : Boolean = True) : TNeoDataCardTree;
      function ScrollChain(const aValue : Boolean = True) : TNeoDataCardTree;
   End;

   TNeoDataCardTree = class(TNeoCard, INeoPhysicalInertiaListener, INeoScrollHost, INeoScrollBarConfigurable, INeoDSLDataCardTree)
   private
      FTemplates        : TObjectDictionary<String, TNeoDataCard>;
      FRoots            : TObjectList<TNeoDataCardTreeNode>;
      FBuildStack       : TList<TNeoDataCardTreeNode>;
      FFlat             : TList<TNeoTreeFlatEntry>;
      FUpdateCount      : Integer;
      FSpacing          : Single;
      FTreeIndent       : Single;
      FExpanderWidth    : Single;
      FExpanderHeight   : Single;
      FExpanderPadding  : Single;
      FExpanderSide     : TNeoDataCardTreeExpanderSide;
      FExpanderKind     : TNeoDataCardTreeExpanderKind;
      FExpanderCollapsed: String;
      FExpanderExpanded : String;
      FDefaultExpanded  : Boolean;
      FContentHeight    : Single;
      FScrollPosY       : Single;
      FLayoutDirty      : Boolean;
      FStampCaches      : TArray<TNeoTreeStampCache>;
      FStampWidth       : Single;
      FExpanderIcon     : TNeoIconDefinitions;
      FExpanderBuilder  : TNeoDataCardTreeExpanderBuilder;
      FLinesBuilder     : TNeoDataCardTreeLinesBuilder;
      FLinesEnabled     : Boolean;
      FLinesThickness   : Single;
      FLinesColor       : TAlphaColor;
      FLinesPaint       : ISkPaint;
      FInertia          : TNeoPhysicalInertia;
      FFriction         : Single;
      FIsScrolling      : Boolean;
      FGestureDownPos   : TPointF;
      FLastPos          : TPointF;
      FOnNodeClick      : TProc<TNeoDataCardTreeNode>;
      FOnExpandedChange : TProc<TNeoDataCardTreeNode, Boolean>;
      FReady            : Boolean;
      FScrollBarKind       : TNeoScrollBarKind;
      FScrollBar           : TNeoScrollBar;
      FScrollBarInset      : Boolean;
      FScrollBarAutoHide   : Boolean;
      FScrollBarPresentTime: Single;
      FScrollBarCaptured   : Boolean;
      FScrollBarPending    : Boolean;
      FScrollBarBuilder    : TNeoScrollBarBuilder<TNeoDataCardTree>;
      FScrollChain         : Boolean;
      FFingerScrolling     : Boolean;
      FChainActiveGesture  : Boolean;
      procedure OnTemplateInvalidate(Sender : TObject);
      procedure ClearStampCaches;
      procedure EnsureStampCacheCapacity(const aIndex : Integer);
      function  BuildStampKey(const aEntry : TNeoTreeFlatEntry; const aWidth : Single) : UInt64;
      function  TryDrawStampCache(const aCanvas : ISkCanvas; const aRect : TRectF; const aIndex : Integer; const aKey : UInt64) : Boolean;
      procedure PaintNodeStamp(const aCanvas : ISkCanvas; const aEntry : TNeoTreeFlatEntry; const aIndex : Integer; const aRect : TRectF; const aCardWidth : Single);
      procedure DrawExpander(const aCanvas : ISkCanvas; const aEntry : TNeoTreeFlatEntry; const aRowRect : TRectF);
      function  ExpanderRect(const aCardRect : TRectF) : TRectF;
      function  ExpanderHitRect(const aCardRect : TRectF) : TRectF;
      function  CardRect(const aEntry : TNeoTreeFlatEntry; const aRowRect : TRectF) : TRectF;
      procedure ResolveExpanderIcons(out aCollapsed, aExpanded : String);
      function  ResolveNodeHeight(aNode : TNeoDataCardTreeNode; const aCardWidth : Single) : Single;
      function  TemplateOf(const aName : String) : TNeoDataCard;
      procedure RebuildFlat;
      procedure UpdateTreeLayout;
      procedure ApplyAutoHeight;
      procedure NotifyHostLayout;
      function  NeedsInternalScroll : Boolean;
      function  MaxScroll : Single;
      procedure SetScrollPosY(const aValue : Single);
      procedure ClampScroll;
      procedure OnPhysicalInertiaChanged(const aNewPosition : TPointF);
      procedure OnPhysicalInertiaStopped;
      function  FindScrollChainParent : INeoScrollChain;
      function  HitFlatIndex(const aX, aY : Single) : Integer;
      procedure ToggleNode(aNode : TNeoDataCardTreeNode);
      procedure StructureChanged;
      function  CreateNode(aParent : TNeoDataCardTreeNode; const aTemplateName : String; const aValues : TArray<String>) : TNeoDataCardTreeNode;
      procedure PushBuild(aNode : TNeoDataCardTreeNode);
      function  CurrentBuildParent : TNeoDataCardTreeNode;
      function  ContentPadL : Single;
      function  ContentPadT : Single;
      function  ContentPadR : Single;
      function  ContentPadB : Single;
      function  ContentWidth : Single;
      function  ContentViewportHeight : Single;
      procedure InvalidateExpander;
      procedure InvalidateLines;
      function  FlatIndexOf(aNode : TNeoDataCardTreeNode) : Integer;
      function  HasLaterSibling(const aFromIndex : Integer; aNode : TNeoDataCardTreeNode) : Boolean;
      function  GuideX(const aDepth : Integer) : Single;
      function  EntryMidY(const aEntry : TNeoTreeFlatEntry) : Single;
      procedure PaintTreeLines(const aCanvas : ISkCanvas);
      procedure EnsureScrollBar;
      procedure DestroyScrollBar;
      procedure SyncScrollBar;
      procedure ApplyScrollBar(const aKind : TNeoScrollBarKind;
         const aInset, aAutoHide : Boolean; const aPresentTime : Single);
      function  GetScrollPos : Single;
      function  GetContentHeight : Single;
      function  GetViewportHeight : Single;
      procedure SetScrollPos(const aValue : Single);
      procedure InvalidateHost;
   protected
      function  CanRelayToParent : Boolean; override;
      procedure Resize; override;
      procedure DoClick(const aX, aY : Single); override;
      procedure MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); override;
      procedure MouseMove(const aShift : TShiftState; const aX, aY : Single); override;
      procedure MouseUp(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single); override;
      procedure PaintBackground(const aCanvas : ISkCanvas); override;
      procedure PaintMidground(const aCanvas : ISkCanvas); override;
   public
      constructor Create; override;
      destructor Destroy; override;

      function RegisterTemplate(const aName : String; const aCard : TNeoDataCard) : TNeoDataCardTree;
      function BeginUpdate : TNeoDataCardTree;
      function EndUpdate : TNeoDataCardTree;
      function Clear : TNeoDataCardTree;
      function AddNode(const aTemplateName : String; const aValues : TArray<String>) : TNeoDataCardTreeNode;
      function AddChild(const aTemplateName : String; const aValues : TArray<String>) : TNeoDataCardTreeNode;
      function EndNode : TNeoDataCardTree;
      function TreeIndent(const aValue : Single) : TNeoDataCardTree;
      function Expander : TNeoDataCardTreeExpanderBuilder;
      function Chevron : TNeoDataCardTreeExpanderBuilder; { alias de Expander }
      function Lines : TNeoDataCardTreeLinesBuilder;
      function DefaultExpanded(const aValue : Boolean) : TNeoDataCardTree;
      function Spacing(const aValue : Single) : TNeoDataCardTree;
      function Padding(const aValue : Single) : TNeoDataCardTree; reintroduce; overload;
      function Padding(const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardTree; reintroduce; overload;
      function AutoHeight(const aValue : Boolean = True) : TNeoDataCardTree; reintroduce;
      function ScrollBar : TNeoScrollBarBuilder<TNeoDataCardTree>;
      function ScrollChain(const aValue : Boolean = True) : TNeoDataCardTree;
      function OnNodeClick(const aProc : TProc<TNeoDataCardTreeNode>) : TNeoDataCardTree;
      function OnExpandedChange(const aProc : TProc<TNeoDataCardTreeNode, Boolean>) : TNeoDataCardTree;
      function Template(const aName : String = '') : TNeoDataCard;
      function RootCount : Integer;
      function Roots(aIndex : Integer) : TNeoDataCardTreeNode;
      procedure Rebuild;

      property PropDefaultExpanded : Boolean read FDefaultExpanded;
   end;

implementation

uses
   NeoUI.DataCardList;

{ TNeoDataCardTreeNode }

constructor TNeoDataCardTreeNode.Create(aOwner : TNeoDataCardTree; aParent : TNeoDataCardTreeNode;
   const aTemplateName : String; const aValues : TArray<String>);
begin
inherited Create;
FOwner := aOwner;
FParent := aParent;
FChildren := TObjectList<TNeoDataCardTreeNode>.Create(True);
FTemplateName := aTemplateName;
FValues := aValues;
FCanExpand := False;
FExpandedSet := False;
if Assigned(aOwner) then
   FExpanded := aOwner.PropDefaultExpanded
else
   FExpanded := False;
end;

destructor TNeoDataCardTreeNode.Destroy;
begin
FChildren.Free;
inherited;
end;

function TNeoDataCardTreeNode.GetChildCount : Integer;
begin
Result := FChildren.Count;
end;

function TNeoDataCardTreeNode.GetChild(aIndex : Integer) : TNeoDataCardTreeNode;
begin
Result := FChildren[aIndex];
end;

function TNeoDataCardTreeNode.ShowsExpander : Boolean;
begin
Result := (FChildren.Count > 0) or FCanExpand;
end;

function TNeoDataCardTreeNode.AddChild(const aTemplateName : String; const aValues : TArray<String>) : TNeoDataCardTreeNode;
begin
Result := FOwner.CreateNode(Self, aTemplateName, aValues);
FChildren.Add(Result);
FOwner.PushBuild(Result);
FOwner.StructureChanged;
end;

function TNeoDataCardTreeNode.RemoveChild(aNode : TNeoDataCardTreeNode) : TNeoDataCardTreeNode;
begin
Result := Self;
if (aNode = nil) or (aNode.FParent <> Self) then
   Exit;
FChildren.Remove(aNode);
FOwner.StructureChanged;
end;

function TNeoDataCardTreeNode.DeleteChild(aIndex : Integer) : TNeoDataCardTreeNode;
begin
Result := Self;
if (aIndex < 0) or (aIndex >= FChildren.Count) then
   Exit;
FChildren.Delete(aIndex);
FOwner.StructureChanged;
end;

function TNeoDataCardTreeNode.ClearChildren : TNeoDataCardTreeNode;
begin
Result := Self;
if FChildren.Count = 0 then
   Exit;
FChildren.Clear;
FOwner.StructureChanged;
end;

function TNeoDataCardTreeNode.Expanded(const aValue : Boolean) : TNeoDataCardTreeNode;
begin
Result := Self;
FExpanded := aValue;
FExpandedSet := True;
if Assigned(FOwner) and (FOwner.FUpdateCount = 0) then
   FOwner.StructureChanged;
end;

function TNeoDataCardTreeNode.CanExpand(const aValue : Boolean) : TNeoDataCardTreeNode;
begin
Result := Self;
FCanExpand := aValue;
if Assigned(FOwner) and (FOwner.FUpdateCount = 0) then
   FOwner.StructureChanged;
end;

function TNeoDataCardTreeNode.EndNode : TNeoDataCardTree;
begin
Result := FOwner.EndNode;
end;

{ TNeoDataCardTree }

constructor TNeoDataCardTree.Create;
begin
{ Listas antes do inherited: TNeoCard.Create seta PropHeight e dispara Resize. }
FTemplates := TObjectDictionary<String, TNeoDataCard>.Create([doOwnsValues]);
FRoots := TObjectList<TNeoDataCardTreeNode>.Create(True);
FBuildStack := TList<TNeoDataCardTreeNode>.Create;
FFlat := TList<TNeoTreeFlatEntry>.Create;
FSpacing := 4;
FTreeIndent := 20;
FExpanderWidth := 40;
FExpanderHeight := 40;
FExpanderPadding := 0;
FExpanderSide := tesRight;
FExpanderKind := tekChevron;
FExpanderCollapsed := 'Next';
FExpanderExpanded := 'Down';
FDefaultExpanded := False;
FContentHeight := 0;
FScrollPosY := 0;
FLayoutDirty := True;
FStampWidth := 0;
FFriction := 2.0;
FReady := False;
FScrollBarKind := TNeoScrollBarKind.sbNone;
FScrollBar := nil;
FScrollBarInset := False;
FScrollBarAutoHide := True;
FScrollBarPresentTime := 1.5;
FScrollBarCaptured := False;
FScrollBarPending := False;
FScrollBarBuilder := nil;
FScrollChain := True;
FFingerScrolling := False;
FChainActiveGesture := False;
inherited;
FExpanderIcon := TNeoIconDefinitions.Create(Self);
{ Default expander: Chevron (Next/Down), Gray, Size 0.70. }
FExpanderIcon.Color(TAlphaColorRec.Gray).Size(0.70);
FExpanderBuilder := TNeoDataCardTreeExpanderBuilder.Create(Self);
FLinesBuilder := TNeoDataCardTreeLinesBuilder.Create(Self);
FLinesEnabled := False;
FLinesPaint := TSkPaint.Create;
FLinesPaint.AntiAlias := True;
FLinesPaint.Style := TSkPaintStyle.Stroke;
FLinesThickness := 1.5;
FLinesColor := $FFC5CAD3;
FInertia := TNeoPhysicalInertia.Create(Self);
ClipChildren(True);
Selectable(False);
RegisterTemplate('', TNeoDataCard.Create);
FReady := True;
end;

destructor TNeoDataCardTree.Destroy;
begin
FReady := False;
DestroyScrollBar;
FScrollBarBuilder.Free;
FScrollBarBuilder := nil;
FInertia.Free;
FLinesBuilder.Free;
FExpanderBuilder.Free;
FExpanderIcon.Free;
ClearStampCaches;
FFlat.Free;
FFlat := nil;
FBuildStack.Free;
FRoots.Free;
FRoots := nil;
FTemplates.Free;
FTemplates := nil;
inherited;
end;

procedure TNeoDataCardTree.OnTemplateInvalidate(Sender : TObject);
begin
ClearStampCaches;
FLayoutDirty := True;
InvalidateControl;
end;

procedure TNeoDataCardTree.ClearStampCaches;
begin
SetLength(FStampCaches, 0);
end;

procedure TNeoDataCardTree.EnsureStampCacheCapacity(const aIndex : Integer);
begin
if Length(FStampCaches) <= aIndex then
   SetLength(FStampCaches, aIndex + 1);
end;

function TNeoDataCardTree.TemplateOf(const aName : String) : TNeoDataCard;
begin
if not FTemplates.TryGetValue(aName, Result) then
   FTemplates.TryGetValue('', Result);
end;

function TNeoDataCardTree.Template(const aName : String) : TNeoDataCard;
begin
Result := TemplateOf(aName);
end;

function TNeoDataCardTree.RegisterTemplate(const aName : String; const aCard : TNeoDataCard) : TNeoDataCardTree;
begin
Result := Self;
if Assigned(aCard) then
   begin
   aCard.PropName := aName;
   aCard.OnInvalidate := OnTemplateInvalidate;
   FTemplates.AddOrSetValue(aName, aCard);
   end;
end;

function TNeoDataCardTree.BeginUpdate : TNeoDataCardTree;
begin
Result := Self;
Inc(FUpdateCount);
end;

function TNeoDataCardTree.EndUpdate : TNeoDataCardTree;
begin
Result := Self;
if FUpdateCount > 0 then
   Dec(FUpdateCount);
if FUpdateCount = 0 then
   StructureChanged;
end;

function TNeoDataCardTree.Clear : TNeoDataCardTree;
begin
Result := Self;
FBuildStack.Clear;
FRoots.Clear;
StructureChanged;
end;

function TNeoDataCardTree.CreateNode(aParent : TNeoDataCardTreeNode; const aTemplateName : String;
   const aValues : TArray<String>) : TNeoDataCardTreeNode;
begin
Result := TNeoDataCardTreeNode.Create(Self, aParent, aTemplateName, aValues);
end;

procedure TNeoDataCardTree.PushBuild(aNode : TNeoDataCardTreeNode);
begin
FBuildStack.Add(aNode);
end;

function TNeoDataCardTree.CurrentBuildParent : TNeoDataCardTreeNode;
begin
if FBuildStack.Count > 0 then
   Result := FBuildStack[FBuildStack.Count - 1]
else
   Result := nil;
end;

function TNeoDataCardTree.AddNode(const aTemplateName : String; const aValues : TArray<String>) : TNeoDataCardTreeNode;
begin
{ AddNode sempre cria raiz; use AddChild/EndNode para hierarquia. }
FBuildStack.Clear;
Result := CreateNode(nil, aTemplateName, aValues);
FRoots.Add(Result);
PushBuild(Result);
if FUpdateCount = 0 then
   StructureChanged;
end;

function TNeoDataCardTree.AddChild(const aTemplateName : String; const aValues : TArray<String>) : TNeoDataCardTreeNode;
begin
if CurrentBuildParent = nil then
   Result := AddNode(aTemplateName, aValues)
else
   begin
   Result := CreateNode(CurrentBuildParent, aTemplateName, aValues);
   CurrentBuildParent.FChildren.Add(Result);
   PushBuild(Result);
   if FUpdateCount = 0 then
      StructureChanged;
   end;
end;

function TNeoDataCardTree.EndNode : TNeoDataCardTree;
begin
Result := Self;
if FBuildStack.Count > 0 then
   FBuildStack.Delete(FBuildStack.Count - 1);
end;

function TNeoDataCardTree.TreeIndent(const aValue : Single) : TNeoDataCardTree;
begin
Result := Self;
FTreeIndent := aValue;
FLayoutDirty := True;
InvalidateControl;
end;

function TNeoDataCardTree.Expander : TNeoDataCardTreeExpanderBuilder;
begin
Result := FExpanderBuilder;
end;

function TNeoDataCardTree.Chevron : TNeoDataCardTreeExpanderBuilder;
begin
Result := Expander;
end;

function TNeoDataCardTree.Lines : TNeoDataCardTreeLinesBuilder;
begin
FLinesEnabled := True;
Result := FLinesBuilder;
InvalidateLines;
end;

function TNeoDataCardTree.DefaultExpanded(const aValue : Boolean) : TNeoDataCardTree;
begin
Result := Self;
FDefaultExpanded := aValue;
end;

function TNeoDataCardTree.Spacing(const aValue : Single) : TNeoDataCardTree;
begin
Result := Self;
FSpacing := aValue;
FLayoutDirty := True;
InvalidateControl;
end;

function TNeoDataCardTree.Padding(const aValue : Single) : TNeoDataCardTree;
begin
inherited Padding(aValue);
Result := Self;
FLayoutDirty := True;
if FReady then
   begin
   UpdateTreeLayout;
   ApplyAutoHeight;
   ClearStampCaches;
   NotifyHostLayout;
   InvalidateControl;
   end;
end;

function TNeoDataCardTree.Padding(const aLeft, aTop, aRight, aBottom : Single) : TNeoDataCardTree;
begin
inherited Padding(aLeft, aTop, aRight, aBottom);
Result := Self;
FLayoutDirty := True;
if FReady then
   begin
   UpdateTreeLayout;
   ApplyAutoHeight;
   ClearStampCaches;
   NotifyHostLayout;
   InvalidateControl;
   end;
end;

function TNeoDataCardTree.AutoHeight(const aValue : Boolean) : TNeoDataCardTree;
begin
inherited AutoHeight(aValue);
Result := Self;
ApplyAutoHeight;
NotifyHostLayout;
end;

function TNeoDataCardTree.ScrollBar : TNeoScrollBarBuilder<TNeoDataCardTree>;
begin
FScrollBarBuilder.Free;
FScrollBarBuilder := TNeoScrollBarBuilder<TNeoDataCardTree>.Create(Self);
Result := FScrollBarBuilder;
end;

function TNeoDataCardTree.ScrollChain(const aValue : Boolean) : TNeoDataCardTree;
begin
FScrollChain := aValue;
Result := Self;
end;

function TNeoDataCardTree.OnNodeClick(const aProc : TProc<TNeoDataCardTreeNode>) : TNeoDataCardTree;
begin
Result := Self;
FOnNodeClick := aProc;
end;

function TNeoDataCardTree.OnExpandedChange(const aProc : TProc<TNeoDataCardTreeNode, Boolean>) : TNeoDataCardTree;
begin
Result := Self;
FOnExpandedChange := aProc;
end;

function TNeoDataCardTree.RootCount : Integer;
begin
Result := FRoots.Count;
end;

function TNeoDataCardTree.Roots(aIndex : Integer) : TNeoDataCardTreeNode;
begin
Result := FRoots[aIndex];
end;

procedure TNeoDataCardTree.Rebuild;
begin
StructureChanged;
end;

procedure TNeoDataCardTree.StructureChanged;
begin
if not FReady or (FFlat = nil) or (FRoots = nil) then
   Exit;
if FUpdateCount > 0 then
   Exit;
FLayoutDirty := True;
RebuildFlat;
UpdateTreeLayout;
ApplyAutoHeight;
ClearStampCaches;
NotifyHostLayout;
InvalidateControl;
end;

procedure TNeoDataCardTree.RebuildFlat;

   procedure Walk(aNode : TNeoDataCardTreeNode; aLevel : Integer);
   var
      LEntry : TNeoTreeFlatEntry;
      I      : Integer;
   begin
   LEntry.Node := aNode;
   LEntry.Level := aLevel;
   LEntry.PosY := 0;
   LEntry.Height := 0;
   FFlat.Add(LEntry);
   if aNode.PropExpanded and (aNode.ChildCount > 0) then
      for I := 0 to aNode.ChildCount - 1 do
         Walk(aNode.Children[I], aLevel + 1);
   end;

var
   I : Integer;
begin
if (FFlat = nil) or (FRoots = nil) then
   Exit;
FFlat.Clear;
for I := 0 to FRoots.Count - 1 do
   Walk(FRoots[I], 0);
end;

function TNeoDataCardTree.ResolveNodeHeight(aNode : TNeoDataCardTreeNode; const aCardWidth : Single) : Single;
var
   LCard : TNeoDataCard;
begin
LCard := TemplateOf(aNode.TemplateName);
if LCard = nil then
   Exit(48);
if LCard.HasDynamicHeightFields or LCard.PropAutoHeight then
   begin
   LCard.EnsureItemLayout(aNode.Values, aCardWidth, 0, -1);
   Result := LCard.GetLayoutContentHeight;
   if Result <= 0 then
      Result := LCard.PropHeight;
   end
else
   Result := LCard.PropHeight;
if Result <= 0 then
   Result := 48;
end;

procedure TNeoDataCardTree.UpdateTreeLayout;
var
   I         : Integer;
   LEntry    : TNeoTreeFlatEntry;
   LY        : Single;
   LRowW     : Single;
   LCardW    : Single;
   LIndent   : Single;
begin
if (FFlat = nil) then
   Exit;
LY := 0;
LRowW := Max(1, ContentWidth);
for I := 0 to FFlat.Count - 1 do
   begin
   LEntry := FFlat[I];
   LIndent := LEntry.Level * FTreeIndent;
   { Card usa largura total (row - indent); expander sobrepõe o canto, sem somar altura. }
   LCardW := Max(1, LRowW - LIndent);
   LEntry.PosY := LY;
   LEntry.Height := ResolveNodeHeight(LEntry.Node, LCardW);
   FFlat[I] := LEntry;
   LY := LY + LEntry.Height + FSpacing;
   end;
if FFlat.Count > 0 then
   FContentHeight := LY - FSpacing
else
   FContentHeight := 0;
FLayoutDirty := False;
ClampScroll;
SyncScrollBar;
end;

procedure TNeoDataCardTree.ApplyAutoHeight;
var
   LTarget : Single;
begin
if not PropAutoHeight then
   Exit;
LTarget := FContentHeight + ContentPadT + ContentPadB;
if (PropMaxHeight > 0) and (LTarget > PropMaxHeight) then
   LTarget := PropMaxHeight;
if LTarget < PropMinHeight then
   LTarget := PropMinHeight;
if not SameValue(PropHeight, LTarget, 0.5) then
   PropHeight := LTarget;
end;

procedure TNeoDataCardTree.NotifyHostLayout;
var
   LParent : TObject;
begin
MarkListDirty;
LParent := PropParent;
while Assigned(LParent) do
   begin
   if LParent is TNeoDataCardList then
      begin
      TNeoDataCardList(LParent).RequestLayoutUpdate;
      Break;
      end;
   if LParent is TNeoCoreControl then
      LParent := TNeoCoreControl(LParent).PropParent
   else
      Break;
   end;
end;

function TNeoDataCardTree.NeedsInternalScroll : Boolean;
begin
Result := (not PropAutoHeight) or ((PropMaxHeight > 0) and (FContentHeight > ContentViewportHeight + 0.5));
Result := Result and (FContentHeight > ContentViewportHeight + 0.5);
end;

function TNeoDataCardTree.MaxScroll : Single;
begin
Result := Max(0, FContentHeight - ContentViewportHeight);
end;

procedure TNeoDataCardTree.SetScrollPosY(const aValue : Single);
begin
FScrollPosY := Max(0, Min(MaxScroll, aValue));
if Assigned(FScrollBar) then
   begin
   FScrollBar.SyncFromHost;
   FScrollBar.NotifyScrollActivity;
   end;
end;

procedure TNeoDataCardTree.ClampScroll;
begin
SetScrollPosY(FScrollPosY);
end;

procedure TNeoDataCardTree.OnPhysicalInertiaChanged(const aNewPosition : TPointF);
var
   LDeltaY        : Single;
   LOld           : Single;
   LNew           : Single;
   LConsumedFinger: Single;
   LRemainFinger  : Single;
   LChain         : INeoScrollChain;
begin
LDeltaY := aNewPosition.Y - FLastPos.Y;
FLastPos := aNewPosition;
if Abs(LDeltaY) < 0.01 then
   Exit;

LOld := FScrollPosY;
LNew := Max(0, Min(MaxScroll, LOld - LDeltaY));
SetScrollPosY(LNew);
InvalidateControl;

LConsumedFinger := LOld - LNew;
LRemainFinger := LDeltaY - LConsumedFinger;

if FScrollChain and FFingerScrolling and (not FScrollBarCaptured) and
   (Abs(LRemainFinger) > 0.01) then
   begin
   LChain := FindScrollChainParent;
   if Assigned(LChain) and LChain.CanAcceptChainedScroll then
      begin
      FChainActiveGesture := True;
      LChain.ApplyChainedScrollDelta(LRemainFinger);
      end;
   end;
end;

function TNeoDataCardTree.FindScrollChainParent : INeoScrollChain;
var
   LParent : TObject;
begin
Result := nil;
LParent := PropParent;
while Assigned(LParent) do
   begin
   if Supports(LParent, INeoScrollChain, Result) then
      Exit;
   if LParent is TNeoCoreControl then
      LParent := TNeoCoreControl(LParent).PropParent
   else
      Break;
   end;
Result := nil;
end;

procedure TNeoDataCardTree.OnPhysicalInertiaStopped;
begin
FIsScrolling := False;
FFingerScrolling := False;
ClampScroll;
InvalidateControl;
end;

procedure TNeoDataCardTree.Resize;
begin
inherited;
if not FReady or (FFlat = nil) or (FRoots = nil) then
   Exit;
FLayoutDirty := True;
RebuildFlat;
UpdateTreeLayout;
ApplyAutoHeight;
ClearStampCaches;
SyncScrollBar;
NotifyHostLayout;
end;

function TNeoDataCardTree.ExpanderRect(const aCardRect : TRectF) : TRectF;
var
   LW, LH, LPad : Single;
begin
{ Sempre no TOPO — canto esquerdo ou direito, com folga (Padding) da borda. }
LW := Min(FExpanderWidth, aCardRect.Width);
LH := Min(FExpanderHeight, aCardRect.Height);
LPad := Max(0, FExpanderPadding);
if LPad + LW > aCardRect.Width then
   LPad := Max(0, aCardRect.Width - LW);
if FExpanderSide = tesLeft then
   Result := RectF(aCardRect.Left + LPad, aCardRect.Top,
      aCardRect.Left + LPad + LW, aCardRect.Top + LH)
else
   Result := RectF(aCardRect.Right - LPad - LW, aCardRect.Top,
      aCardRect.Right - LPad, aCardRect.Top + LH);
end;

function TNeoDataCardTree.ExpanderHitRect(const aCardRect : TRectF) : TRectF;
begin
{ Hit um pouco maior que o ícone (altura do card + folga lateral). }
Result := ExpanderRect(aCardRect);
Result.Top := aCardRect.Top;
Result.Bottom := aCardRect.Bottom;
if FExpanderSide = tesRight then
   Result.Inflate(8, 0)
else
   Result.Inflate(8, 0);
end;

function TNeoDataCardTree.CardRect(const aEntry : TNeoTreeFlatEntry; const aRowRect : TRectF) : TRectF;
var
   LIndent : Single;
   LLeft   : Single;
begin
LIndent := aEntry.Level * FTreeIndent;
LLeft := aRowRect.Left + LIndent;
Result := RectF(LLeft, aRowRect.Top, Max(LLeft + 1, aRowRect.Right), aRowRect.Bottom);
end;

procedure TNeoDataCardTree.ResolveExpanderIcons(out aCollapsed, aExpanded : String);
begin
case FExpanderKind of
   tekPlusMinus:
      begin
      aCollapsed := 'Add';
      aExpanded := 'Minus';
      end;
   tekPlusMinusBox:
      begin
      aCollapsed := 'PlusBox';
      aExpanded := 'MinusBox';
      end;
   tekCircle:
      begin
      aCollapsed := 'CircleAdd';
      aExpanded := 'CircleRemove';
      end;
   tekCustom:
      begin
      aCollapsed := FExpanderCollapsed;
      aExpanded := FExpanderExpanded;
      end;
else
   begin
   aCollapsed := 'Next';
   aExpanded := 'Down';
   end;
end;
end;

procedure TNeoDataCardTree.DrawExpander(const aCanvas : ISkCanvas; const aEntry : TNeoTreeFlatEntry; const aRowRect : TRectF);
var
   LRect      : TRectF;
   LCollapsed : String;
   LExpanded  : String;
begin
if not aEntry.Node.ShowsExpander then
   Exit;
LRect := ExpanderRect(aRowRect);
ResolveExpanderIcons(LCollapsed, LExpanded);
if aEntry.Node.PropExpanded then
   FExpanderIcon.Name(LExpanded)
else
   FExpanderIcon.Name(LCollapsed);
TNeoCoreIcon.DrawIcon(aCanvas, FExpanderIcon, LRect, nil, PropOpacity);
end;

function TNeoDataCardTree.BuildStampKey(const aEntry : TNeoTreeFlatEntry; const aWidth : Single) : UInt64;
var
   I      : Integer;
   H      : UInt64;
   LScale : Single;
begin
H := UInt64(UInt32(THashBobJenkins.GetHashValue(aEntry.Node.TemplateName)));
if aEntry.Node.PropExpanded then
   H := H xor UInt64($E5E5E5E5);
if aEntry.Node.ShowsExpander then
   H := H xor UInt64($11111111);
H := H xor UInt64(aEntry.Level * 17);
H := H xor UInt64(Ord(FExpanderSide) * 31);
H := H xor UInt64(Ord(FExpanderKind) * 47);
if FExpanderKind = tekCustom then
   begin
   H := H xor UInt64(UInt32(THashBobJenkins.GetHashValue(FExpanderCollapsed)));
   H := H xor UInt64(UInt32(THashBobJenkins.GetHashValue(FExpanderExpanded)));
   end;
H := H xor UInt64(Round(aWidth * 4));
LScale := 1.0;
if PropScene <> nil then
   LScale := PropScene.GetSceneScale;
if LScale < 1.0 then
   LScale := 1.0;
H := H xor UInt64(Round(LScale * 100));
for I := 0 to High(aEntry.Node.Values) do
   H := H xor UInt64(UInt32(THashBobJenkins.GetHashValue(aEntry.Node.Values[I])));
Result := H;
end;

function TNeoDataCardTree.TryDrawStampCache(const aCanvas : ISkCanvas; const aRect : TRectF;
   const aIndex : Integer; const aKey : UInt64) : Boolean;
var
   LCache : TNeoTreeStampCache;
   LSrc   : TRectF;
begin
Result := False;
if (aIndex < 0) or (aIndex >= Length(FStampCaches)) then
   Exit;
LCache := FStampCaches[aIndex];
if (LCache.Snapshot = nil) or (LCache.Key <> aKey) then
   Exit;
LSrc := RectF(0, 0, LCache.Snapshot.Width, LCache.Snapshot.Height);
aCanvas.DrawImageRect(LCache.Snapshot, LSrc, aRect, TSkSamplingOptions.Medium);
Result := True;
end;

procedure TNeoDataCardTree.PaintNodeStamp(const aCanvas : ISkCanvas; const aEntry : TNeoTreeFlatEntry;
   const aIndex : Integer; const aRect : TRectF; const aCardWidth : Single);
var
   LCard     : TNeoDataCard;
   LKey      : UInt64;
   LW, LH    : Integer;
   LScale    : Single;
   LInfo     : TSkImageInfo;
   LSurface  : ISkSurface;
   LTarget   : ISkCanvas;
   LUseCache : Boolean;
   LItem     : TNeoDataItemRecord;
begin
LCard := TemplateOf(aEntry.Node.TemplateName);
if LCard = nil then
   Exit;

LKey := BuildStampKey(aEntry, aCardWidth);
if TryDrawStampCache(aCanvas, aRect, aIndex, LKey) then
   Exit;

LScale := 1.0;
if PropScene <> nil then
   LScale := PropScene.GetSceneScale;
if LScale < 1.0 then
   LScale := 1.0;

LUseCache := True;
LW := Max(1, Ceil(aRect.Width * LScale));
LH := Max(1, Ceil(aRect.Height * LScale));
LInfo := TSkImageInfo.Create(LW, LH, TSkColorType.BGRA8888, TSkAlphaType.Premul);
LSurface := TSkSurface.MakeRaster(LInfo);
if LSurface = nil then
   begin
   LUseCache := False;
   LTarget := aCanvas;
   end
else
   begin
   LTarget := LSurface.Canvas;
   LTarget.Clear(TAlphaColors.Null);
   end;

LItem := TNeoDataItemRecord.NilItem;
LItem.TemplateName := aEntry.Node.TemplateName;
LItem.Values := aEntry.Node.Values;
LItem.ItemIndex := aIndex;
LItem.TagObject := aEntry.Node;

LCard.BeginStamp;
try
   { Card usa Height/Width definidos — expander não reserva faixa. }
   if aCardWidth > 0 then
      LCard.PropWidth := aCardWidth;
   if aRect.Height > 0 then
      LCard.PropHeight := aRect.Height;
   LCard.EnsureStampGeometry(aCardWidth);

   LTarget.Save;
   try
      if LUseCache then
         LTarget.Scale(LScale, LScale)
      else
         LTarget.Translate(aRect.Left, aRect.Top);
      LCard.SetItemContext(LItem);
      LCard.PropSelected := False;
      LCard.PaintCardBackground(LTarget, False);

      if LCard.HasDynamicHeightFields or LCard.PropAutoHeight then
         LCard.EnsureItemLayout(aEntry.Node.Values, aCardWidth, aRect.Height, aIndex)
      else
         begin
         LCard.EnsureStampGeometry(aCardWidth);
         LCard.PropHeight := aRect.Height;
         end;
      LCard.RenderCard(LTarget, aIndex, aEntry.Node.Values, False, False);
   finally
      LTarget.Restore;
   end;
finally
   LCard.EndStamp;
end;

if LUseCache then
   begin
   EnsureStampCacheCapacity(aIndex);
   FStampCaches[aIndex].Snapshot := LSurface.MakeImageSnapshot;
   FStampCaches[aIndex].Key := LKey;
   aCanvas.DrawImageRect(FStampCaches[aIndex].Snapshot, RectF(0, 0, LW, LH), aRect, TSkSamplingOptions.Medium);
   end;
end;

procedure TNeoDataCardTree.InvalidateLines;
begin
InvalidateControl;
end;

function TNeoDataCardTree.FlatIndexOf(aNode : TNeoDataCardTreeNode) : Integer;
var
   I : Integer;
begin
Result := -1;
if (aNode = nil) or (FFlat = nil) then
   Exit;
for I := 0 to FFlat.Count - 1 do
   if FFlat[I].Node = aNode then
      Exit(I);
end;

function TNeoDataCardTree.HasLaterSibling(const aFromIndex : Integer; aNode : TNeoDataCardTreeNode) : Boolean;
var
   I, LLevel : Integer;
   LParent   : TNeoDataCardTreeNode;
begin
Result := False;
if aNode = nil then
   Exit;
LParent := aNode.Parent;
LLevel := -1;
for I := 0 to FFlat.Count - 1 do
   if FFlat[I].Node = aNode then
      begin
      LLevel := FFlat[I].Level;
      Break;
      end;
if LLevel < 0 then
   Exit;
for I := aFromIndex + 1 to FFlat.Count - 1 do
   begin
   if FFlat[I].Node.Parent = LParent then
      Exit(True);
   if FFlat[I].Level < LLevel then
      Exit(False);
   end;
end;

function TNeoDataCardTree.GuideX(const aDepth : Integer) : Single;
begin
{ Coluna vertical no centro do indent (depth 0 = filhos da raiz / raízes). }
Result := ContentPadL + (aDepth * FTreeIndent) + (FTreeIndent * 0.5);
end;

function TNeoDataCardTree.EntryMidY(const aEntry : TNeoTreeFlatEntry) : Single;
begin
Result := ContentPadT + aEntry.PosY - FScrollPosY + (aEntry.Height * 0.5);
end;

procedure TNeoDataCardTree.PaintTreeLines(const aCanvas : ISkCanvas);
var
   I, J, LFirst, LLast, LParentIdx : Integer;
   LEntry : TNeoTreeFlatEntry;
   LPaint : ISkPaint;
   LPadT, LViewTop, LViewBot : Single;
   LMidY, LX, LCardLeft, LY0, LY1 : Single;
   LParent : TNeoDataCardTreeNode;
   LClip : TRectF;
begin
{ Linhas contínuas por grupo de irmãos (pai → último filho), sem segmentos
  que deixam buraco entre arquivo-2 e Subpasta. }
if (not FLinesEnabled) or (FFlat = nil) or (FFlat.Count = 0) then
   Exit;
if FLayoutDirty or not SameValue(FStampWidth, ContentWidth, 0.5) then
   begin
   FStampWidth := ContentWidth;
   RebuildFlat;
   UpdateTreeLayout;
   ApplyAutoHeight;
   end;

LPadT := ContentPadT;
LClip := RectF(ContentPadL, LPadT, PropWidth - ContentPadR, PropHeight - ContentPadB);
LViewTop := FScrollPosY;
LViewBot := FScrollPosY + ContentViewportHeight;

LPaint := FLinesPaint;
LPaint.AntiAlias := True;
LPaint.Style := TSkPaintStyle.Stroke;
LPaint.StrokeWidth := Max(1, FLinesThickness);
LPaint.StrokeCap := TSkStrokeCap.Round;
LPaint.StrokeJoin := TSkStrokeJoin.Round;
LPaint.Color := FLinesColor;

aCanvas.Save;
try
   aCanvas.ClipRect(LClip, TSkClipOp.Intersect, True);

   { 1) Verticais contínuas: do meio do pai até o meio do último irmão visível. }
   I := 0;
   while I < FFlat.Count do
      begin
      LEntry := FFlat[I];
      LParent := LEntry.Node.Parent;
      if (I > 0) and (FFlat[I - 1].Node.Parent = LParent) then
         begin
         Inc(I);
         Continue;
         end;

      LFirst := I;
      LLast := I;
      for J := I + 1 to FFlat.Count - 1 do
         begin
         if FFlat[J].Node.Parent = LParent then
            LLast := J
         else if FFlat[J].Level <= LEntry.Level then
            Break;
         end;

      if LEntry.Level <= 0 then
         LX := GuideX(0)
      else
         LX := GuideX(LEntry.Level - 1);

      LParentIdx := FlatIndexOf(LParent);
      if LParentIdx >= 0 then
         LY0 := EntryMidY(FFlat[LParentIdx])
      else
         LY0 := EntryMidY(FFlat[LFirst]);
      LY1 := EntryMidY(FFlat[LLast]);

      if LY1 > LY0 + 0.5 then
         aCanvas.DrawLine(LX, LY0, LX, LY1, LPaint);

      Inc(I);
      end;

   { 2) Horizontais até a borda esquerda do card (inclui raízes). }
   for I := 0 to FFlat.Count - 1 do
      begin
      LEntry := FFlat[I];
      if LEntry.PosY + LEntry.Height < LViewTop then
         Continue;
      if LEntry.PosY > LViewBot then
         Break;

      LMidY := EntryMidY(LEntry);
      LCardLeft := ContentPadL + (LEntry.Level * FTreeIndent);
      if LEntry.Level <= 0 then
         LX := GuideX(0)
      else
         LX := GuideX(LEntry.Level - 1);

      if Abs(LCardLeft - LX) > 0.5 then
         aCanvas.DrawLine(LX, LMidY, LCardLeft, LMidY, LPaint);
      end;
finally
   aCanvas.Restore;
end;
end;

procedure TNeoDataCardTree.PaintBackground(const aCanvas : ISkCanvas);
begin
inherited PaintBackground(aCanvas);
if FLinesEnabled then
   PaintTreeLines(aCanvas);
end;

procedure TNeoDataCardTree.PaintMidground(const aCanvas : ISkCanvas);
var
   I        : Integer;
   LEntry   : TNeoTreeFlatEntry;
   LRowRect : TRectF;
   LCardR   : TRectF;
   LViewTop : Single;
   LViewBot : Single;
   LClip    : TRectF;
   LPadL    : Single;
   LPadT    : Single;
   LPadR    : Single;
begin
inherited PaintMidground(aCanvas);
if FLayoutDirty or not SameValue(FStampWidth, ContentWidth, 0.5) then
   begin
   FStampWidth := ContentWidth;
   RebuildFlat;
   UpdateTreeLayout;
   ApplyAutoHeight;
   ClearStampCaches;
   end;

LPadL := ContentPadL;
LPadT := ContentPadT;
LPadR := ContentPadR;
LClip := RectF(LPadL, LPadT, PropWidth - LPadR, PropHeight - ContentPadB);

aCanvas.Save;
try
   aCanvas.ClipRect(LClip, TSkClipOp.Intersect, True);
   LViewTop := FScrollPosY;
   LViewBot := FScrollPosY + ContentViewportHeight;
   for I := 0 to FFlat.Count - 1 do
      begin
      LEntry := FFlat[I];
      if LEntry.PosY + LEntry.Height < LViewTop then
         Continue;
      if LEntry.PosY > LViewBot then
         Break;
      LRowRect := RectF(
         LPadL,
         LPadT + LEntry.PosY - FScrollPosY,
         PropWidth - LPadR,
         LPadT + LEntry.PosY - FScrollPosY + LEntry.Height);
      LCardR := CardRect(LEntry, LRowRect);
      PaintNodeStamp(aCanvas, LEntry, I, LCardR, LCardR.Width);
      { Expander por cima do fundo do card (não na faixa cinza do tree). }
      DrawExpander(aCanvas, LEntry, LCardR);
      end;
finally
   aCanvas.Restore;
end;
end;

function TNeoDataCardTree.HitFlatIndex(const aX, aY : Single) : Integer;
var
   I      : Integer;
   LEntry : TNeoTreeFlatEntry;
   LY     : Single;
   LPadL  : Single;
   LPadT  : Single;
begin
Result := -1;
LPadL := ContentPadL;
LPadT := ContentPadT;
if (aX < LPadL) or (aX > PropWidth - ContentPadR) then
   Exit;
if (aY < LPadT) or (aY > PropHeight - ContentPadB) then
   Exit;
LY := (aY - LPadT) + FScrollPosY;
for I := 0 to FFlat.Count - 1 do
   begin
   LEntry := FFlat[I];
   if (LY >= LEntry.PosY) and (LY <= LEntry.PosY + LEntry.Height) then
      Exit(I);
   end;
end;

procedure TNeoDataCardTree.ToggleNode(aNode : TNeoDataCardTreeNode);
begin
if (aNode = nil) or not aNode.ShowsExpander then
   Exit;
aNode.FExpanded := not aNode.FExpanded;
aNode.FExpandedSet := True;
if Assigned(FOnExpandedChange) then
   FOnExpandedChange(aNode, aNode.FExpanded);
RebuildFlat;
UpdateTreeLayout;
ApplyAutoHeight;
ClearStampCaches;
NotifyHostLayout;
InvalidateControl;
end;

procedure TNeoDataCardTree.DoClick(const aX, aY : Single);
var
   LIdx     : Integer;
   LEntry   : TNeoTreeFlatEntry;
   LRowRect : TRectF;
   LCardR   : TRectF;
   LCard    : TNeoDataCard;
   LItem    : TNeoDataItemRecord;
   LLocalX  : Single;
   LLocalY  : Single;
begin
LIdx := HitFlatIndex(aX, aY);
if LIdx < 0 then
   begin
   inherited;
   Exit;
   end;

LEntry := FFlat[LIdx];
LRowRect := RectF(
   ContentPadL,
   ContentPadT + LEntry.PosY - FScrollPosY,
   PropWidth - ContentPadR,
   ContentPadT + LEntry.PosY - FScrollPosY + LEntry.Height);
LCardR := CardRect(LEntry, LRowRect);

if LEntry.Node.ShowsExpander and ExpanderHitRect(LCardR).Contains(PointF(aX, aY)) then
   begin
   ToggleNode(LEntry.Node);
   Exit;
   end;

LCard := TemplateOf(LEntry.Node.TemplateName);
if Assigned(LCard) then
   begin
   LItem := TNeoDataItemRecord.NilItem;
   LItem.TemplateName := LEntry.Node.TemplateName;
   LItem.Values := LEntry.Node.Values;
   LItem.ItemIndex := LIdx;
   LItem.TagObject := LEntry.Node;
   LLocalX := aX - LCardR.Left;
   LLocalY := aY - LCardR.Top;
   LCard.PrepareClickContext(LItem, LCardR.Width, LCardR.Height);
   if LCard.ClickAt(LLocalX, LLocalY) then
      Exit;
   end;

if Assigned(FOnNodeClick) then
   FOnNodeClick(LEntry.Node)
else
   inherited;
end;

function TNeoDataCardTree.CanRelayToParent : Boolean;
begin
{ Com scroll interno o Tree consome o gesto; senão o pan sobe para a DataCardList. }
Result := not NeedsInternalScroll;
end;

procedure TNeoDataCardTree.MouseDown(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
var
   LChain : INeoScrollChain;
begin
FScrollBarCaptured := False;
FScrollBarPending := Assigned(FScrollBar) and FScrollBar.PropVisible and
   FScrollBar.HitsInteractive(aX, aY);
FGestureDownPos := PointF(aX, aY);
FLastPos := FGestureDownPos;
FIsScrolling := False;
FFingerScrolling := False;
FChainActiveGesture := False;
{ Toque no Tree cancela inércia da List (ou outro pai chain). }
LChain := FindScrollChainParent;
if Assigned(LChain) then
   LChain.StopChainedScroll;
{ Sempre o caminho do TNeoCard (FDidScroll/FIsDown/DoClick) — igual ao caso "cabe na tela". }
inherited MouseDown(aButton, aShift, aX, aY);
if NeedsInternalScroll and not FScrollBarPending then
   FInertia.Friction(FFriction).MouseDown(FGestureDownPos);
end;

procedure TNeoDataCardTree.MouseMove(const aShift : TShiftState; const aX, aY : Single);
const
   cScrollSlop = 15;
var
   LDelta : TPointF;
begin
if FScrollBarCaptured then
   begin
   if Assigned(FScrollBar) then
      FScrollBar.HandleMouseMove(aX, aY);
   Exit;
   end;

if FScrollBarPending and Assigned(FScrollBar) then
   begin
   LDelta := PointF(aX, aY) - FGestureDownPos;
   if (Abs(LDelta.Y) >= cScrollSlop) and (Abs(LDelta.Y) >= Abs(LDelta.X)) then
      begin
      FScrollBarPending := False;
      if FScrollBar.HandleMouseDown(FGestureDownPos.X, FGestureDownPos.Y) then
         begin
         FScrollBarCaptured := True;
         FIsScrolling := True;
         FDidScroll := True;
         FFingerScrolling := False; { thumb: sem chain }
         FScrollBar.HandleMouseMove(aX, aY);
         end;
      end;
   Exit;
   end;

if NeedsInternalScroll then
   begin
   LDelta := PointF(aX, aY) - FGestureDownPos;
   if not FIsScrolling then
      begin
      { Não chama inherited Move: senão FDidScroll=True e o tap morre. }
      if Abs(LDelta.Y) >= cScrollSlop then
         begin
         FIsScrolling := True;
         FDidScroll := True;
         FFingerScrolling := True;
         FLastPos := PointF(aX, aY);
         FInertia.Friction(FFriction).MouseDown(PointF(aX, aY));
         end;
      Exit;
      end;
   FInertia.MouseMove(PointF(aX, aY));
   Exit;
   end;

inherited MouseMove(aShift, aX, aY);
end;

procedure TNeoDataCardTree.MouseUp(const aButton : TMouseButton; const aShift : TShiftState; const aX, aY : Single);
var
   LChain     : INeoScrollChain;
   LVelocityY : Single;
   LDidChain  : Boolean;
begin
if FScrollBarCaptured then
   begin
   if Assigned(FScrollBar) then
      FScrollBar.HandleMouseUp(aX, aY);
   FScrollBarCaptured := False;
   FScrollBarPending := False;
   FIsScrolling := False;
   FFingerScrolling := False;
   FChainActiveGesture := False;
   { FDidScroll já True se houve pan; senão inherited gera DoClick. }
   inherited MouseUp(aButton, aShift, aX, aY);
   Exit;
   end;

FScrollBarPending := False;
LDidChain := FChainActiveGesture;
LChain := nil;
if LDidChain then
   LChain := FindScrollChainParent;

if NeedsInternalScroll then
   begin
   if FIsScrolling then
      FInertia.MouseUp(PointF(aX, aY))
   else
      FInertia.Stop;
   FIsScrolling := False;
   FFingerScrolling := False;
   FChainActiveGesture := False;
   { Pan já encadeou na List: flick vai para o pai, não para o Tree. }
   if LDidChain and Assigned(LChain) then
      begin
      LVelocityY := FInertia.Velocity.Y;
      FInertia.Stop;
      LChain.ApplyChainedFling(LVelocityY);
      end;
   end;

{ Mesmo caminho que funciona quando o conteúdo cabe: Card → DoClick se not FDidScroll. }
inherited MouseUp(aButton, aShift, aX, aY);
end;

function TNeoDataCardTree.ContentPadL : Single;
begin
Result := PropPadding.Left;
end;

function TNeoDataCardTree.ContentPadT : Single;
begin
Result := PropPadding.Top;
end;

function TNeoDataCardTree.ContentPadR : Single;
begin
Result := PropPadding.Right;
end;

function TNeoDataCardTree.ContentPadB : Single;
begin
Result := PropPadding.Bottom;
end;

function TNeoDataCardTree.ContentWidth : Single;
begin
Result := Max(1, PropWidth - ContentPadL - ContentPadR);
if FScrollBarInset and Assigned(FScrollBar) and FScrollBar.NeedsScrollBar then
   Result := Result - FScrollBar.ReservedWidth;
end;

function TNeoDataCardTree.ContentViewportHeight : Single;
begin
Result := Max(1, PropHeight - ContentPadT - ContentPadB);
end;

procedure TNeoDataCardTree.DestroyScrollBar;
begin
if FScrollBar = nil then
   Exit;
RemoveChild(FScrollBar);
FScrollBar.Free;
FScrollBar := nil;
end;

procedure TNeoDataCardTree.EnsureScrollBar;
begin
if FScrollBarKind = TNeoScrollBarKind.sbNone then
   begin
   DestroyScrollBar;
   Exit;
   end;
if (FScrollBar = nil) or (FScrollBar.PropKind <> FScrollBarKind) then
   begin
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
   end;
end;

procedure TNeoDataCardTree.SyncScrollBar;
begin
if FScrollBarKind = TNeoScrollBarKind.sbNone then
   begin
   DestroyScrollBar;
   Exit;
   end;
EnsureScrollBar;
if Assigned(FScrollBar) then
   begin
   FScrollBar.LayoutInHost(PropWidth, PropHeight);
   FScrollBar.SyncFromHost;
   end;
end;

procedure TNeoDataCardTree.ApplyScrollBar(const aKind : TNeoScrollBarKind;
   const aInset, aAutoHide : Boolean; const aPresentTime : Single);
begin
FScrollBarKind := aKind;
FScrollBarInset := aInset;
FScrollBarAutoHide := aAutoHide;
FScrollBarPresentTime := aPresentTime;
if Assigned(FScrollBar) then
   FScrollBar
      .Inset(FScrollBarInset)
      .AutoHide(FScrollBarAutoHide)
      .PresentTime(FScrollBarPresentTime);
SyncScrollBar;
if FScrollBarInset then
   begin
   FLayoutDirty := True;
   UpdateTreeLayout;
   end;
end;

function TNeoDataCardTree.GetScrollPos : Single;
begin
Result := FScrollPosY;
end;

function TNeoDataCardTree.GetContentHeight : Single;
begin
Result := FContentHeight;
end;

function TNeoDataCardTree.GetViewportHeight : Single;
begin
Result := ContentViewportHeight;
end;

procedure TNeoDataCardTree.SetScrollPos(const aValue : Single);
begin
SetScrollPosY(aValue);
InvalidateControl;
end;

procedure TNeoDataCardTree.InvalidateHost;
begin
InvalidateControl;
end;

procedure TNeoDataCardTree.InvalidateExpander;
begin
ClearStampCaches;
FLayoutDirty := True;
InvalidateControl;
end;

{ TNeoDataCardTreeExpanderBuilder }

constructor TNeoDataCardTreeExpanderBuilder.Create(aOwner : TNeoDataCardTree);
begin
inherited Create;
FOwner := aOwner;
end;

function TNeoDataCardTreeExpanderBuilder.Left : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderSide := tesLeft;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.Right : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderSide := tesRight;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.Chevron : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderKind := tekChevron;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.PlusMinus : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderKind := tekPlusMinus;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.PlusMinusBox : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderKind := tekPlusMinusBox;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.Circle : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderKind := tekCircle;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.OpenIcon(const aName : String) : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderKind := tekCustom;
FOwner.FExpanderCollapsed := aName;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.CloseIcon(const aName : String) : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderKind := tekCustom;
FOwner.FExpanderExpanded := aName;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.Color(const aValue : TAlphaColor) : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderIcon.Color(aValue);
FOwner.InvalidateExpander;
end;

Function TNeoDataCardTreeExpanderBuilder.IconSize(Const aValue : Single) : TNeoDataCardTreeExpanderBuilder;
Begin
Result := Self;
FOwner.FExpanderIcon.Size(aValue);
FOwner.InvalidateExpander;
End;

function TNeoDataCardTreeExpanderBuilder.Padding(const aValue : Single) : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderPadding := Max(0, aValue);
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.Size(const aValue : Single) : TNeoDataCardTreeExpanderBuilder;
begin
Result := Size(aValue, aValue);
end;

function TNeoDataCardTreeExpanderBuilder.Size(const aWidth, aHeight : Single) : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderWidth := Max(1, aWidth);
FOwner.FExpanderHeight := Max(1, aHeight);
FOwner.FLayoutDirty := True;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.Width(const aValue : Single) : TNeoDataCardTreeExpanderBuilder;
begin
Result := Self;
FOwner.FExpanderWidth := Max(1, aValue);
FOwner.FLayoutDirty := True;
FOwner.InvalidateExpander;
end;

function TNeoDataCardTreeExpanderBuilder.Done : TNeoDataCardTree;
begin
Result := FOwner;
end;

{ TNeoDataCardTreeLinesBuilder }

constructor TNeoDataCardTreeLinesBuilder.Create(aOwner : TNeoDataCardTree);
begin
inherited Create;
FOwner := aOwner;
end;

function TNeoDataCardTreeLinesBuilder.Thickness(const aValue : Single) : TNeoDataCardTreeLinesBuilder;
begin
Result := Self;
FOwner.FLinesThickness := Max(0.5, aValue);
FOwner.InvalidateLines;
end;

function TNeoDataCardTreeLinesBuilder.Color(const aValue : TAlphaColor) : TNeoDataCardTreeLinesBuilder;
begin
Result := Self;
FOwner.FLinesColor := aValue;
FOwner.InvalidateLines;
end;

function TNeoDataCardTreeLinesBuilder.Done : TNeoDataCardTree;
begin
Result := FOwner;
end;

end.
