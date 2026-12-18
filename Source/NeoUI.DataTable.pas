{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Componente TNeoDataTable (Material Design 3 + TreeGrid + Banded Headers +
  Pinned Columns + Sticky-Push Dynamic Schema Sections + Virtualização Skia 2D).
*******************************************************************************}
Unit NeoUI.DataTable;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Math,
   System.Variants,
   System.Generics.Collections,
   System.Skia,
   Data.DB,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.I18n,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.Card,
   NeoUI.Theme,
   NeoUI.PhysicalInertia,
   NeoUI.DataTable.Types,
   NeoUI.DataTable.Engine,
   NeoUI.DataTable.Renderer;

Type
   TNeoDataTable            = Class;
   TNeoTableColumnBuilder   = Class;
   TNeoTableGroupBuilder    = Class;
   TNeoTableSchemaBuilder   = Class;
   TNeoTableRowBuilder      = Class;

   { Mini-DSL: Densidade M3 }
   TNeoTableDensityPicker = Class
   Private
      FOwner : TNeoDataTable;
   Public
      Constructor Create(aOwner : TNeoDataTable);
      Function Compact     : TNeoDataTable;
      Function Standard    : TNeoDataTable;
      Function Comfortable : TNeoDataTable;
   End;

   { Mini-DSL: Modo de Seleção }
   TNeoTableSelectionPicker = Class
   Private
      FOwner : TNeoDataTable;
   Public
      Constructor Create(aOwner : TNeoDataTable);
      Function None   : TNeoDataTable;
      Function Single : TNeoDataTable;
      Function Multi  : TNeoDataTable;
   End;

   { Mini-DSL: Tipo de Célula da Coluna }
   TNeoTableCellKindPicker = Class
   Private
      FOwner : TNeoTableColumnBuilder;
   Public
      Constructor Create(aOwner : TNeoTableColumnBuilder);
      Function Text      : TNeoTableColumnBuilder;
      Function Number    : TNeoTableColumnBuilder;
      Function Currency  : TNeoTableColumnBuilder;
      Function Percent   : TNeoTableColumnBuilder;
      Function Date      : TNeoTableColumnBuilder;
      Function DateTime  : TNeoTableColumnBuilder;
      Function Badge     : TNeoTableColumnBuilder;
      Function Checkbox  : TNeoTableColumnBuilder;
      Function Switch    : TNeoTableColumnBuilder;
      Function Progress  : TNeoTableColumnBuilder;
      Function Avatar    : TNeoTableColumnBuilder;
      Function Icon      : TNeoTableColumnBuilder;
      Function Actions   : TNeoTableColumnBuilder;
      Function Rating    : TNeoTableColumnBuilder;
      Function Link      : TNeoTableColumnBuilder;
      Function Sparkline : TNeoTableColumnBuilder;
   End;

   { Mini-DSL: Alinhamento da Coluna }
   TNeoTableAlignPicker = Class
   Private
      FOwner : TNeoTableColumnBuilder;
   Public
      Constructor Create(aOwner : TNeoTableColumnBuilder);
      Function Leading  : TNeoTableColumnBuilder;
      Function Left     : TNeoTableColumnBuilder;
      Function Center   : TNeoTableColumnBuilder;
      Function Trailing : TNeoTableColumnBuilder;
      Function Right    : TNeoTableColumnBuilder;
   End;

   { Mini-DSL: Fixação (Pin) da Coluna }
   TNeoTablePinPicker = Class
   Private
      FOwner : TNeoTableColumnBuilder;
   Public
      Constructor Create(aOwner : TNeoTableColumnBuilder);
      Function None  : TNeoTableColumnBuilder;
      Function Left  : TNeoTableColumnBuilder;
      Function Right : TNeoTableColumnBuilder;
   End;

   { Mini-DSL: Fixação (Pin) do Grupo (Band) }
   TNeoTableGroupPinPicker = Class
   Private
      FOwner : TNeoTableGroupBuilder;
   Public
      Constructor Create(aOwner : TNeoTableGroupBuilder);
      Function None  : TNeoTableGroupBuilder;
      Function Left  : TNeoTableGroupBuilder;
      Function Right : TNeoTableGroupBuilder;
   End;

   { Mini-DSL: Totalizador da Coluna }
   TNeoTableSummaryPicker = Class
   Private
      FOwner : TNeoTableColumnBuilder;
   Public
      Constructor Create(aOwner : TNeoTableColumnBuilder);
      Function None   : TNeoTableColumnBuilder;
      Function Sum    : TNeoTableColumnBuilder;
      Function Count  : TNeoTableColumnBuilder;
      Function Avg    : TNeoTableColumnBuilder;
      Function Min    : TNeoTableColumnBuilder;
      Function Max    : TNeoTableColumnBuilder;
      Function Custom : TNeoTableColumnBuilder;
   End;

   { Builder Fluente de Coluna }
   TNeoTableColumnBuilder = Class
   Private
      FTable        : TNeoDataTable;
      FSchemaBld    : TNeoTableSchemaBuilder;
      FGroupBld     : TNeoTableGroupBuilder;
      FCol          : TNeoTableColumn;
      FKindPicker   : TNeoTableCellKindPicker;
      FAlignPicker  : TNeoTableAlignPicker;
      FPinPicker    : TNeoTablePinPicker;
      FSummaryPicker: TNeoTableSummaryPicker;
   Public
      Constructor Create(aTable : TNeoDataTable; aCol : TNeoTableColumn;
         aSchemaBld : TNeoTableSchemaBuilder = Nil; aGroupBld : TNeoTableGroupBuilder = Nil);
      Destructor  Destroy; Override;
      Function Width(Const aValue : Single) : TNeoTableColumnBuilder;
      Function MinWidth(Const aValue : Single) : TNeoTableColumnBuilder;
      Function Visible(Const aValue : Boolean) : TNeoTableColumnBuilder;
      Function Sortable(Const aValue : Boolean = True) : TNeoTableColumnBuilder;
      Function Editable(Const aValue : Boolean = True) : TNeoTableColumnBuilder;
      Function DisplayFormat(Const aFmt : String) : TNeoTableColumnBuilder;
      Function SummaryFormat(Const aFmt : String) : TNeoTableColumnBuilder;
      Function AddAction(Const aId, aIconName : String; Const aColor : TAlphaColor = 0; Const aTooltip : String = '') : TNeoTableColumnBuilder;
      Function Kind    : TNeoTableCellKindPicker;
      Function Align   : TNeoTableAlignPicker;
      Function Pin     : TNeoTablePinPicker;
      Function Summary : TNeoTableSummaryPicker;
      Function Done       : TNeoDataTable;
      Function DoneGroup  : TNeoTableGroupBuilder;
      Function DoneSchema : TNeoTableSchemaBuilder;
      { Encadeamento direto de próxima coluna no mesmo contexto }
      Function Column(Const aField, aCaption : String) : TNeoTableColumnBuilder;
   End;

   { Builder Fluente de Grupo de Colunas (Banded Header) }
   TNeoTableGroupBuilder = Class
   Private
      FTable     : TNeoDataTable;
      FSchemaBld : TNeoTableSchemaBuilder;
      FSchema    : TNeoTableSchema;
      FGroupName : String;
      FPin       : TNeoTablePinSide;
      FPinPicker : TNeoTableGroupPinPicker;
      FColBlds   : TObjectList<TNeoTableColumnBuilder>;
   Public
      Constructor Create(aTable : TNeoDataTable; aSchema : TNeoTableSchema;
         Const aGroupName : String; aSchemaBld : TNeoTableSchemaBuilder = Nil);
      Destructor  Destroy; Override;
      Function Pin : TNeoTableGroupPinPicker;
      Function Column(Const aField, aCaption : String) : TNeoTableColumnBuilder;
      Function Done       : TNeoDataTable;
      Function DoneSchema : TNeoTableSchemaBuilder;
   End;

   { Builder Fluente de Schema Dinâmico }
   TNeoTableSchemaBuilder = Class
   Private
      FTable     : TNeoDataTable;
      FSchema    : TNeoTableSchema;
      FGroupBlds : TObjectList<TNeoTableGroupBuilder>;
      FColBlds   : TObjectList<TNeoTableColumnBuilder>;
   Public
      Constructor Create(aTable : TNeoDataTable; aSchema : TNeoTableSchema);
      Destructor  Destroy; Override;
      Function Group(Const aTitle : String) : TNeoTableGroupBuilder;
      Function Column(Const aField, aCaption : String) : TNeoTableColumnBuilder;
      Function Done : TNeoDataTable;
   End;

   { Builder Fluente de Linha + Filhos Hierárquicos (TreeGrid) }
   TNeoTableRowBuilder = Class
   Private
      FTable  : TNeoDataTable;
      FParent : TNeoTableRowBuilder;
      FRow    : TNeoTableRow;
      FChilds : TObjectList<TNeoTableRowBuilder>;
   Public
      Constructor Create(aTable : TNeoDataTable; aRow : TNeoTableRow; aParent : TNeoTableRowBuilder = Nil);
      Destructor  Destroy; Override;
      Function SubTitle(Const aText : String) : TNeoTableRowBuilder;
      Function Expanded(Const aValue : Boolean = True) : TNeoTableRowBuilder;
      Function Selected(Const aValue : Boolean = True) : TNeoTableRowBuilder;
      Function Checked(Const aValue : Boolean = True) : TNeoTableRowBuilder;
      Function Tag(Const aValue : NativeInt) : TNeoTableRowBuilder;
      Function AddChild(Const aId : String; Const aValues : Array Of Variant) : TNeoTableRowBuilder;
      Function AddRow(Const aId : String; Const aValues : Array Of Variant) : TNeoTableRowBuilder;
      Function EndChild : TNeoTableRowBuilder;
      Function Done     : TNeoDataTable;
      Property Row      : TNeoTableRow Read FRow;
   End;

   { Componente Principal TNeoDataTable }
   TNeoDataTable = Class(TNeoCard, INeoPhysicalInertiaListener)
   Private
      FEngine          : TNeoTableEngine;
      FInertia         : TNeoPhysicalInertia;
      FDensity         : TNeoTableDensity;
      FSelectionMode   : TNeoTableSelectionMode;
      FPalette         : TNeoTablePalette;
      FLockPalette     : Boolean;
      FFontFamily      : String;
      FLockFontFamily  : Boolean;
      FStriped         : Boolean;
      FShowGridLines   : Boolean;
      FShowTreeLines   : Boolean;
      FShowFooter      : Boolean;
      FColumnResize    : Boolean;
      FTreeIndent      : Single;
      FScrollY         : Single;
      FUpdateCount     : Integer;
      FLayoutDirty     : Boolean;
      FActiveSection   : TNeoTableSection;

      { Estado de interação }
      FDragging        : Boolean;
      FResizing        : Boolean;
      FResizeCol       : TNeoTableColumn;
      FResizeStartX    : Single;
      FResizeStartW    : Single;
      FDragMoved       : Boolean;
      FDownPos         : TPointF;
      FLastDragPos     : TPointF;
      FScrollModeHoriz : Boolean;
      FHoverRow        : TNeoTableRow;
      FHoverCol        : TNeoTableColumn;
      FHoverPos        : TPointF;
      FActiveTooltip   : TNeoTableTooltipData;
      FDraw            : TNeoTableDrawTools;
      FPaintStamp      : Integer;
      FGridImage       : ISkImage;
      FGridImageW      : Integer;
      FGridImageH      : Integer;
      FGridImageScale  : Single;
      FGridImageDark   : Boolean;
      FGridImageLang   : Integer;
      FGridImageStamp  : Integer;
      FGridImageScrollY: Integer;
      FGridImageScrolls: String;
      FGridStamp       : Integer;

      { Builders mantidos em pool limpo }
      FDensityPicker   : TNeoTableDensityPicker;
      FSelectionPicker : TNeoTableSelectionPicker;
      FSchemaBlds      : TObjectList<TNeoTableSchemaBuilder>;
      FGroupBlds       : TObjectList<TNeoTableGroupBuilder>;
      FColBlds         : TObjectList<TNeoTableColumnBuilder>;
      FRowBlds         : TObjectList<TNeoTableRowBuilder>;

      { Eventos }
      FOnRowClick      : TNeoTableRowEvent;
      FOnCellClick     : TNeoTableCellEvent;
      FOnCellStyle     : TNeoTableCellStyleEvent;
      FOnCellTooltip   : TNeoTableTooltipEvent;
      FOnActionClick   : TNeoTableActionClickEvent;
      FOnToggle        : TNeoTableToggleEvent;
      FOnCellEdit      : TNeoTableCellEditEvent;
      FOnSummary       : TNeoTableSummaryEvent;

      Function  RowHeightPx : Single;
      Function  BaseHeaderHeightPx : Single;
      Function  FooterHeightPx : Single;
      Function  SectionBannerHeightPx : Single;
      Function  BodyViewportHeight : Single;
      Procedure MarkTableDirty;
      Procedure DropGridImage;
      Function  GridIsLive : Boolean;
      Function  GridScrollToken : String;
      Function  GridImageMatches : Boolean;
      Procedure PaintGridBody(Const aCanvas : ISkCanvas);
      Function  CaptureGridImage : Boolean;
      Procedure BlitGridImage(Const aCanvas : ISkCanvas);
      Procedure PaintHoverRow(Const aCanvas : ISkCanvas);
      Procedure EnsureLayout;
      Procedure ClampScroll;
      Function  MakeRenderContext(Const aCanvas : ISkCanvas) : TNeoTableRenderContext;
      Function  HitTestColumnInSchema(aSchema : TNeoTableSchema; aX : Single;
         Out aColRect : TRectF) : TNeoTableColumn;
      Function  HitTestResizeBorder(aSchema : TNeoTableSchema; aX, aY : Single;
         aHeaderTop, aHeaderH : Single) : TNeoTableColumn;
      Function  HitTestRowAt(aY : Single; Out aSchema : TNeoTableSchema) : TNeoTableRow;
      Procedure ClearSelection;
      Procedure UpdateHover(aX, aY : Single);
      Procedure OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
      Procedure OnPhysicalInertiaStopped;
   Protected
      Procedure Resize; Override;
      Procedure ApplyThemeColors; Override;
      Procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseMove(Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseLeave(Const aX, aY : Single); Override;
      Procedure DoClick(Const aX, aY : Single); Override;
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Configuração Fluente (Mini-DSLs) }
      Function Density   : TNeoTableDensityPicker;
      Function Selection : TNeoTableSelectionPicker;
      Function Striped(Const aValue : Boolean = True) : TNeoDataTable;
      Function GridLines(Const aValue : Boolean = True) : TNeoDataTable;
      Function TreeLines(Const aValue : Boolean = True) : TNeoDataTable;
      Function TreeIndent(Const aValue : Single) : TNeoDataTable;
      Function ShowFooter(Const aValue : Boolean = True) : TNeoDataTable;
      Function ColumnResize(Const aValue : Boolean = True) : TNeoDataTable;
      Function Role : TNeoRoleBuilder<TNeoDataTable>; Overload;
      Function Palette(Const aValue : TNeoTablePalette) : TNeoDataTable;
      Function DarkMode(Const aValue : Boolean = True) : TNeoDataTable;
      Function FontFamily(Const aName : String) : TNeoDataTable;

      { Definição de Schemas, Grupos e Colunas }
      Function Schema(Const aSchemaId : String) : TNeoTableSchemaBuilder;
      Function Group(Const aTitle : String) : TNeoTableGroupBuilder;
      Function Column(Const aField, aCaption : String) : TNeoTableColumnBuilder;

      { Inserção e Gestão de Dados }
      Function BeginUpdate : TNeoDataTable;
      Function EndUpdate : TNeoDataTable;
      Function Clear : TNeoDataTable;
      Function ClearAll : TNeoDataTable;
      Function BeginSection(Const aSchemaId, aTitle : String; Const aSubTitle : String = '') : TNeoDataTable;
      Function EndSection : TNeoDataTable;
      Function AddRow(Const aId : String; Const aValues : Array Of Variant) : TNeoTableRowBuilder;
      Function Filter(Const aText : String) : TNeoDataTable;
      Function ExpandAll : TNeoDataTable;
      Function CollapseAll : TNeoDataTable;
      Function ScrollToTop : TNeoDataTable;

      { DataBind & Personalização de Colunas / Edição Inline }
      Function FromJson(Const aJsonText : String; Const aIdField : String = 'id';
         Const aSchemaId : String = ''; Const aSectionTitle : String = '') : TNeoDataTable;
      Function FromDataSet(aDataSet : TDataSet; Const aIdField : String = '';
         Const aSchemaId : String = ''; Const aSectionTitle : String = '') : TNeoDataTable;
      Function MoveColumn(Const aField : String; aNewIndex : Integer; Const aSchemaId : String = '') : TNeoDataTable;
      Function SetColumnVisible(Const aField : String; aVisible : Boolean; Const aSchemaId : String = '') : TNeoDataTable;
      Function OpenColumnChooser(Const aSchemaId : String = '') : TNeoDataTable;
      Function BeginEditCell(aRow : TNeoTableRow; aCol : TNeoTableColumn) : TNeoDataTable;
      Function ExportToPdf(Const aFilePath : String; Const aTitle : String = 'Relatório';
         Const aLandscape : Boolean = False) : String;
      Function SharePdf(Const aTitle : String = 'Relatório'; Const aLandscape : Boolean = False) : String;

      { Eventos Fluentes }
      Function OnRowClick(Const aEvent : TNeoTableRowEvent) : TNeoDataTable;
      Function OnCellClick(Const aEvent : TNeoTableCellEvent) : TNeoDataTable;
      Function OnCellStyle(Const aEvent : TNeoTableCellStyleEvent) : TNeoDataTable;
      Function OnCellTooltip(Const aEvent : TNeoTableTooltipEvent) : TNeoDataTable;
      Function OnActionClick(Const aEvent : TNeoTableActionClickEvent) : TNeoDataTable;
      Function OnToggle(Const aEvent : TNeoTableToggleEvent) : TNeoDataTable;
      Function OnCellEdit(Const aEvent : TNeoTableCellEditEvent) : TNeoDataTable;
      Function OnSummary(Const aEvent : TNeoTableSummaryEvent) : TNeoDataTable;

      Property Engine : TNeoTableEngine Read FEngine;
      Property PropPalette : TNeoTablePalette Read FPalette;
   End;

Implementation

Uses
   System.IOUtils,
   NeoUI.Dialogs,
   NeoUI.Edit,
   NeoUI.Report,
   NeoUI.Report.Elements,
   NeoUI.Report.Engine,
   NeoUI.Buttons,
   NeoUI.Text,
   NeoUI.Layouts,
   NeoUI.Objects,
   NeoUI.Ani;

Function VariantsToArray(Const aValues : Array Of Variant) : TArray<Variant>;
Var
   I : Integer;
Begin
SetLength(Result, Length(aValues));
For I := 0 To High(aValues) Do
   Result[I] := aValues[I];
End;

{ TNeoTableDensityPicker }

Constructor TNeoTableDensityPicker.Create(aOwner : TNeoDataTable);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoTableDensityPicker.Compact : TNeoDataTable;
Begin
FOwner.FDensity := TNeoTableDensity.Compact;
FOwner.MarkTableDirty;
Result := FOwner;
End;

Function TNeoTableDensityPicker.Standard : TNeoDataTable;
Begin
FOwner.FDensity := TNeoTableDensity.Standard;
FOwner.MarkTableDirty;
Result := FOwner;
End;

Function TNeoTableDensityPicker.Comfortable : TNeoDataTable;
Begin
FOwner.FDensity := TNeoTableDensity.Comfortable;
FOwner.MarkTableDirty;
Result := FOwner;
End;

{ TNeoTableSelectionPicker }

Constructor TNeoTableSelectionPicker.Create(aOwner : TNeoDataTable);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoTableSelectionPicker.None : TNeoDataTable;
Begin
FOwner.FSelectionMode := TNeoTableSelectionMode.None;
FOwner.ClearSelection;
Result := FOwner;
End;

Function TNeoTableSelectionPicker.Single : TNeoDataTable;
Begin
FOwner.FSelectionMode := TNeoTableSelectionMode.Single;
Result := FOwner;
End;

Function TNeoTableSelectionPicker.Multi : TNeoDataTable;
Begin
FOwner.FSelectionMode := TNeoTableSelectionMode.Multi;
Result := FOwner;
End;

{ TNeoTableCellKindPicker }

Constructor TNeoTableCellKindPicker.Create(aOwner : TNeoTableColumnBuilder);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoTableCellKindPicker.Text : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Text; Result := FOwner; End;

Function TNeoTableCellKindPicker.Number : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Number; FOwner.FCol.Align := TNeoTableAlign.Trailing; Result := FOwner; End;

Function TNeoTableCellKindPicker.Currency : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Currency; FOwner.FCol.Align := TNeoTableAlign.Trailing; Result := FOwner; End;

Function TNeoTableCellKindPicker.Percent : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Percent; FOwner.FCol.Align := TNeoTableAlign.Trailing; Result := FOwner; End;

Function TNeoTableCellKindPicker.Date : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Date; FOwner.FCol.Align := TNeoTableAlign.Center; Result := FOwner; End;

Function TNeoTableCellKindPicker.DateTime : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.DateTime; FOwner.FCol.Align := TNeoTableAlign.Center; Result := FOwner; End;

Function TNeoTableCellKindPicker.Badge : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Badge; FOwner.FCol.Align := TNeoTableAlign.Center; Result := FOwner; End;

Function TNeoTableCellKindPicker.Checkbox : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Checkbox; FOwner.FCol.Align := TNeoTableAlign.Center; Result := FOwner; End;

Function TNeoTableCellKindPicker.Switch : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Switch; FOwner.FCol.Align := TNeoTableAlign.Center; Result := FOwner; End;

Function TNeoTableCellKindPicker.Progress : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Progress; Result := FOwner; End;

Function TNeoTableCellKindPicker.Avatar : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Avatar; Result := FOwner; End;

Function TNeoTableCellKindPicker.Icon : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Icon; FOwner.FCol.Align := TNeoTableAlign.Center; Result := FOwner; End;

Function TNeoTableCellKindPicker.Actions : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Actions; FOwner.FCol.Align := TNeoTableAlign.Center; Result := FOwner; End;

Function TNeoTableCellKindPicker.Rating : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Rating; Result := FOwner; End;

Function TNeoTableCellKindPicker.Link : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Link; Result := FOwner; End;

Function TNeoTableCellKindPicker.Sparkline : TNeoTableColumnBuilder;
Begin FOwner.FCol.Kind := TNeoTableCellKind.Sparkline; Result := FOwner; End;

{ TNeoTableAlignPicker }

Constructor TNeoTableAlignPicker.Create(aOwner : TNeoTableColumnBuilder);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoTableAlignPicker.Leading : TNeoTableColumnBuilder;
Begin FOwner.FCol.Align := TNeoTableAlign.Leading; Result := FOwner; End;

Function TNeoTableAlignPicker.Left : TNeoTableColumnBuilder;
Begin FOwner.FCol.Align := TNeoTableAlign.Leading; Result := FOwner; End;

Function TNeoTableAlignPicker.Center : TNeoTableColumnBuilder;
Begin FOwner.FCol.Align := TNeoTableAlign.Center; Result := FOwner; End;

Function TNeoTableAlignPicker.Trailing : TNeoTableColumnBuilder;
Begin FOwner.FCol.Align := TNeoTableAlign.Trailing; Result := FOwner; End;

Function TNeoTableAlignPicker.Right : TNeoTableColumnBuilder;
Begin FOwner.FCol.Align := TNeoTableAlign.Trailing; Result := FOwner; End;

{ TNeoTablePinPicker }

Constructor TNeoTablePinPicker.Create(aOwner : TNeoTableColumnBuilder);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoTablePinPicker.None : TNeoTableColumnBuilder;
Begin FOwner.FCol.Pin := TNeoTablePinSide.None; Result := FOwner; End;

Function TNeoTablePinPicker.Left : TNeoTableColumnBuilder;
Begin FOwner.FCol.Pin := TNeoTablePinSide.Left; Result := FOwner; End;

Function TNeoTablePinPicker.Right : TNeoTableColumnBuilder;
Begin FOwner.FCol.Pin := TNeoTablePinSide.Right; Result := FOwner; End;

{ TNeoTableGroupPinPicker }

Constructor TNeoTableGroupPinPicker.Create(aOwner : TNeoTableGroupBuilder);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoTableGroupPinPicker.None : TNeoTableGroupBuilder;
Begin FOwner.FPin := TNeoTablePinSide.None; Result := FOwner; End;

Function TNeoTableGroupPinPicker.Left : TNeoTableGroupBuilder;
Begin FOwner.FPin := TNeoTablePinSide.Left; Result := FOwner; End;

Function TNeoTableGroupPinPicker.Right : TNeoTableGroupBuilder;
Begin FOwner.FPin := TNeoTablePinSide.Right; Result := FOwner; End;

{ TNeoTableSummaryPicker }

Constructor TNeoTableSummaryPicker.Create(aOwner : TNeoTableColumnBuilder);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoTableSummaryPicker.None : TNeoTableColumnBuilder;
Begin FOwner.FCol.SummaryKind := TNeoTableSummaryKind.None; Result := FOwner; End;

Function TNeoTableSummaryPicker.Sum : TNeoTableColumnBuilder;
Begin FOwner.FCol.SummaryKind := TNeoTableSummaryKind.Sum; Result := FOwner; End;

Function TNeoTableSummaryPicker.Count : TNeoTableColumnBuilder;
Begin FOwner.FCol.SummaryKind := TNeoTableSummaryKind.Count; Result := FOwner; End;

Function TNeoTableSummaryPicker.Avg : TNeoTableColumnBuilder;
Begin FOwner.FCol.SummaryKind := TNeoTableSummaryKind.Avg; Result := FOwner; End;

Function TNeoTableSummaryPicker.Min : TNeoTableColumnBuilder;
Begin FOwner.FCol.SummaryKind := TNeoTableSummaryKind.Min; Result := FOwner; End;

Function TNeoTableSummaryPicker.Max : TNeoTableColumnBuilder;
Begin FOwner.FCol.SummaryKind := TNeoTableSummaryKind.Max; Result := FOwner; End;

Function TNeoTableSummaryPicker.Custom : TNeoTableColumnBuilder;
Begin FOwner.FCol.SummaryKind := TNeoTableSummaryKind.Custom; Result := FOwner; End;

{ TNeoTableColumnBuilder }

Constructor TNeoTableColumnBuilder.Create(aTable : TNeoDataTable; aCol : TNeoTableColumn;
   aSchemaBld : TNeoTableSchemaBuilder; aGroupBld : TNeoTableGroupBuilder);
Begin
Inherited Create;
FTable         := aTable;
FCol           := aCol;
FSchemaBld     := aSchemaBld;
FGroupBld      := aGroupBld;
FKindPicker    := TNeoTableCellKindPicker.Create(Self);
FAlignPicker   := TNeoTableAlignPicker.Create(Self);
FPinPicker     := TNeoTablePinPicker.Create(Self);
FSummaryPicker := TNeoTableSummaryPicker.Create(Self);
End;

Destructor TNeoTableColumnBuilder.Destroy;
Begin
FSummaryPicker.Free;
FPinPicker.Free;
FAlignPicker.Free;
FKindPicker.Free;
Inherited Destroy;
End;

Function TNeoTableColumnBuilder.Width(Const aValue : Single) : TNeoTableColumnBuilder;
Begin FCol.Width := Max(FCol.MinWidth, aValue); FTable.MarkTableDirty; Result := Self; End;

Function TNeoTableColumnBuilder.MinWidth(Const aValue : Single) : TNeoTableColumnBuilder;
Begin FCol.MinWidth := Max(24, aValue); Result := Self; End;

Function TNeoTableColumnBuilder.Visible(Const aValue : Boolean) : TNeoTableColumnBuilder;
Begin FCol.Visible := aValue; FTable.MarkTableDirty; Result := Self; End;

Function TNeoTableColumnBuilder.Sortable(Const aValue : Boolean) : TNeoTableColumnBuilder;
Begin FCol.Sortable := aValue; Result := Self; End;

Function TNeoTableColumnBuilder.Editable(Const aValue : Boolean) : TNeoTableColumnBuilder;
Begin FCol.Editable := aValue; Result := Self; End;

Function TNeoTableColumnBuilder.DisplayFormat(Const aFmt : String) : TNeoTableColumnBuilder;
Begin FCol.DisplayFormat := aFmt; Result := Self; End;

Function TNeoTableColumnBuilder.SummaryFormat(Const aFmt : String) : TNeoTableColumnBuilder;
Begin FCol.SummaryFormat := aFmt; Result := Self; End;

Function TNeoTableColumnBuilder.AddAction(Const aId, aIconName : String;
   Const aColor : TAlphaColor; Const aTooltip : String) : TNeoTableColumnBuilder;
Var
   LN : Integer;
Begin
FCol.Kind := TNeoTableCellKind.Actions;
LN := Length(FCol.Actions);
SetLength(FCol.Actions, LN + 1);
FCol.Actions[LN].Id       := aId;
FCol.Actions[LN].IconName := aIconName;
FCol.Actions[LN].Color    := aColor;
FCol.Actions[LN].Tooltip  := aTooltip;
Result := Self;
End;

Function TNeoTableColumnBuilder.Kind : TNeoTableCellKindPicker;
Begin Result := FKindPicker; End;

Function TNeoTableColumnBuilder.Align : TNeoTableAlignPicker;
Begin Result := FAlignPicker; End;

Function TNeoTableColumnBuilder.Pin : TNeoTablePinPicker;
Begin Result := FPinPicker; End;

Function TNeoTableColumnBuilder.Summary : TNeoTableSummaryPicker;
Begin Result := FSummaryPicker; End;

Function TNeoTableColumnBuilder.Done : TNeoDataTable;
Begin
FTable.MarkTableDirty;
Result := FTable;
End;

Function TNeoTableColumnBuilder.DoneGroup : TNeoTableGroupBuilder;
Begin
FTable.MarkTableDirty;
Result := FGroupBld;
End;

Function TNeoTableColumnBuilder.DoneSchema : TNeoTableSchemaBuilder;
Begin
FTable.MarkTableDirty;
Result := FSchemaBld;
End;

Function TNeoTableColumnBuilder.Column(Const aField, aCaption : String) : TNeoTableColumnBuilder;
Begin
If FGroupBld <> Nil Then
   Result := FGroupBld.Column(aField, aCaption)
Else If FSchemaBld <> Nil Then
   Result := FSchemaBld.Column(aField, aCaption)
Else
   Result := FTable.Column(aField, aCaption);
End;

{ TNeoTableGroupBuilder }

Constructor TNeoTableGroupBuilder.Create(aTable : TNeoDataTable; aSchema : TNeoTableSchema;
   Const aGroupName : String; aSchemaBld : TNeoTableSchemaBuilder);
Begin
Inherited Create;
FTable     := aTable;
FSchema    := aSchema;
FGroupName := aGroupName;
FSchemaBld := aSchemaBld;
FPin       := TNeoTablePinSide.None;
FPinPicker := TNeoTableGroupPinPicker.Create(Self);
FColBlds   := TObjectList<TNeoTableColumnBuilder>.Create(True);
End;

Destructor TNeoTableGroupBuilder.Destroy;
Begin
FColBlds.Free;
FPinPicker.Free;
Inherited Destroy;
End;

Function TNeoTableGroupBuilder.Pin : TNeoTableGroupPinPicker;
Begin Result := FPinPicker; End;

Function TNeoTableGroupBuilder.Column(Const aField, aCaption : String) : TNeoTableColumnBuilder;
Var
   LCol : TNeoTableColumn;
Begin
LCol := TNeoTableColumn.Create(aField, aCaption);
LCol.GroupName := FGroupName;
LCol.Pin       := FPin;
FSchema.Columns.Add(LCol);
Result := TNeoTableColumnBuilder.Create(FTable, LCol, FSchemaBld, Self);
FColBlds.Add(Result);
FTable.MarkTableDirty;
End;

Function TNeoTableGroupBuilder.Done : TNeoDataTable;
Begin
FTable.MarkTableDirty;
Result := FTable;
End;

Function TNeoTableGroupBuilder.DoneSchema : TNeoTableSchemaBuilder;
Begin
FTable.MarkTableDirty;
Result := FSchemaBld;
End;

{ TNeoTableSchemaBuilder }

Constructor TNeoTableSchemaBuilder.Create(aTable : TNeoDataTable; aSchema : TNeoTableSchema);
Begin
Inherited Create;
FTable     := aTable;
FSchema    := aSchema;
FGroupBlds := TObjectList<TNeoTableGroupBuilder>.Create(True);
FColBlds   := TObjectList<TNeoTableColumnBuilder>.Create(True);
End;

Destructor TNeoTableSchemaBuilder.Destroy;
Begin
FColBlds.Free;
FGroupBlds.Free;
Inherited Destroy;
End;

Function TNeoTableSchemaBuilder.Group(Const aTitle : String) : TNeoTableGroupBuilder;
Begin
Result := TNeoTableGroupBuilder.Create(FTable, FSchema, aTitle, Self);
FGroupBlds.Add(Result);
End;

Function TNeoTableSchemaBuilder.Column(Const aField, aCaption : String) : TNeoTableColumnBuilder;
Var
   LCol : TNeoTableColumn;
Begin
LCol := TNeoTableColumn.Create(aField, aCaption);
FSchema.Columns.Add(LCol);
Result := TNeoTableColumnBuilder.Create(FTable, LCol, Self, Nil);
FColBlds.Add(Result);
FTable.MarkTableDirty;
End;

Function TNeoTableSchemaBuilder.Done : TNeoDataTable;
Begin
FTable.MarkTableDirty;
Result := FTable;
End;

{ TNeoTableRowBuilder }

Constructor TNeoTableRowBuilder.Create(aTable : TNeoDataTable; aRow : TNeoTableRow;
   aParent : TNeoTableRowBuilder);
Begin
Inherited Create;
FTable  := aTable;
FRow    := aRow;
FParent := aParent;
FChilds := TObjectList<TNeoTableRowBuilder>.Create(True);
End;

Destructor TNeoTableRowBuilder.Destroy;
Begin
FChilds.Free;
Inherited Destroy;
End;

Function TNeoTableRowBuilder.SubTitle(Const aText : String) : TNeoTableRowBuilder;
Begin FRow.SubTitle := aText; Result := Self; End;

Function TNeoTableRowBuilder.Expanded(Const aValue : Boolean) : TNeoTableRowBuilder;
Begin FRow.Expanded := aValue; FTable.MarkTableDirty; Result := Self; End;

Function TNeoTableRowBuilder.Selected(Const aValue : Boolean) : TNeoTableRowBuilder;
Begin FRow.Selected := aValue; Result := Self; End;

Function TNeoTableRowBuilder.Checked(Const aValue : Boolean) : TNeoTableRowBuilder;
Begin FRow.Checked := aValue; Result := Self; End;

Function TNeoTableRowBuilder.Tag(Const aValue : NativeInt) : TNeoTableRowBuilder;
Begin FRow.Tag := aValue; Result := Self; End;

Function TNeoTableRowBuilder.AddChild(Const aId : String; Const aValues : Array Of Variant) : TNeoTableRowBuilder;
Var
   LChild : TNeoTableRow;
Begin
LChild := TNeoTableRow.Create(aId, VariantsToArray(aValues));
LChild.Parent := FRow;
LChild.Level  := FRow.Level + 1;
FRow.Children.Add(LChild);
Result := TNeoTableRowBuilder.Create(FTable, LChild, Self);
FChilds.Add(Result);
FTable.MarkTableDirty;
End;

Function TNeoTableRowBuilder.AddRow(Const aId : String; Const aValues : Array Of Variant) : TNeoTableRowBuilder;
Begin
Result := FTable.AddRow(aId, aValues);
End;

Function TNeoTableRowBuilder.EndChild : TNeoTableRowBuilder;
Begin
If FParent <> Nil Then
   Result := FParent
Else
   Result := Self;
End;

Function TNeoTableRowBuilder.Done : TNeoDataTable;
Begin
FTable.MarkTableDirty;
Result := FTable;
End;

{ TNeoDataTable }

Constructor TNeoDataTable.Create;
Begin
Inherited Create;
FEngine          := TNeoTableEngine.Create;
FDraw            := TNeoTableDrawTools.Create;
FInertia         := TNeoPhysicalInertia.Create(Self);
FDensity         := TNeoTableDensity.Standard;
FSelectionMode   := TNeoTableSelectionMode.Single;
FLockPalette     := False;
FLockFontFamily  := False;
FPalette         := TNeoTablePalette.FromTheme(FRole);
FFontFamily      := NeoTheme.ActiveRole(FRole).Typography.FontFamily;
If FFontFamily = '' Then
   FFontFamily := 'Inter';
FStriped         := True;
FShowGridLines   := True;
FShowTreeLines   := True;
FShowFooter      := False;
FColumnResize    := True;
FTreeIndent      := 20;
FScrollY         := 0;
FUpdateCount     := 0;
FLayoutDirty     := True;
FActiveSection   := Nil;
FDensityPicker   := TNeoTableDensityPicker.Create(Self);
FSelectionPicker := TNeoTableSelectionPicker.Create(Self);
FSchemaBlds      := TObjectList<TNeoTableSchemaBuilder>.Create(True);
FGroupBlds       := TObjectList<TNeoTableGroupBuilder>.Create(True);
FColBlds         := TObjectList<TNeoTableColumnBuilder>.Create(True);
FRowBlds         := TObjectList<TNeoTableRowBuilder>.Create(True);
FActiveTooltip.Clear;
ClipChildren(True);
ApplyThemeColors;
End;

Procedure TNeoDataTable.ApplyThemeColors;
Var
   LRoleDef : TNeoRoleDefinition;
Begin
Inherited ApplyThemeColors;
If Not FUseTheme Then
   Exit;
LRoleDef := NeoTheme.ActiveRole(FRole);
If Not FLockPalette Then
   FPalette := TNeoTablePalette.FromTheme(FRole);
If (Not FLockFontFamily) And (LRoleDef.Typography.FontFamily <> '') Then
   FFontFamily := LRoleDef.Typography.FontFamily;
DropGridImage;
InvalidateControl;
End;

Destructor TNeoDataTable.Destroy;
Begin
FRowBlds.Free;
FColBlds.Free;
FGroupBlds.Free;
FSchemaBlds.Free;
FSelectionPicker.Free;
FDensityPicker.Free;
FInertia.Free;
FGridImage := Nil;
FDraw.Free;
FEngine.Free;
Inherited Destroy;
End;

Function TNeoDataTable.RowHeightPx : Single;
Begin
Case FDensity Of
   TNeoTableDensity.Compact:     Result := 32;
   TNeoTableDensity.Comfortable: Result := 52;
Else
   Result := 42;
   End;
End;

Function TNeoDataTable.BaseHeaderHeightPx : Single;
Begin
Case FDensity Of
   TNeoTableDensity.Compact:     Result := 34;
   TNeoTableDensity.Comfortable: Result := 48;
Else
   Result := 40;
   End;
End;

Function TNeoDataTable.FooterHeightPx : Single;
Begin
If FShowFooter Then
   Result := 38
Else
   Result := 0;
End;

Function TNeoDataTable.SectionBannerHeightPx : Single;
Begin
Result := 30;
End;

Function TNeoDataTable.BodyViewportHeight : Single;
Begin
Result := Max(0, PropHeight - FooterHeightPx);
End;

Procedure TNeoDataTable.DropGridImage;
Begin
FGridImage := Nil;
Inc(FGridStamp);
End;

Function TNeoDataTable.GridIsLive : Boolean;
Begin
Result := FDragging Or FResizing Or ((FInertia <> Nil) And FInertia.Running);
End;

Function TNeoDataTable.GridScrollToken : String;
Var
   LSchema : TNeoTableSchema;
   LParts  : TArray<String>;
   LSwap   : String;
   I, J    : Integer;
Begin
SetLength(LParts, FEngine.Schemas.Count);
I := 0;
For LSchema In FEngine.Schemas.Values Do
   Begin
   LParts[I] := LSchema.Id + ':' + IntToStr(Round(LSchema.ScrollX * 10));
   Inc(I);
   End;
For I := 0 To High(LParts) - 1 Do
   For J := I + 1 To High(LParts) Do
      If LParts[J] < LParts[I] Then
         Begin
         LSwap := LParts[I];
         LParts[I] := LParts[J];
         LParts[J] := LSwap;
         End;
Result := String.Join('|', LParts);
End;

Function TNeoDataTable.GridImageMatches : Boolean;
Var
   LScale : Single;
   LW, LH : Integer;
   LDark  : Boolean;
Begin
LScale := Max(1.0, FScale);
LW     := Round(PropWidth * LScale);
LH     := Round(PropHeight * LScale);
LDark  := (NeoTheme <> Nil) And (NeoTheme.Mode = TNeoThemeMode.tmDark);
Result := (FGridImage <> Nil) And
   (FGridImageW = LW) And (FGridImageH = LH) And
   SameValue(FGridImageScale, LScale, 0.01) And
   (FGridImageDark = LDark) And
   (FGridImageLang = NeoLang.Version) And
   (FGridImageStamp = FGridStamp) And
   (FGridImageScrollY = Round(FScrollY * 10)) And
   (FGridImageScrolls = GridScrollToken);
End;

Procedure TNeoDataTable.MarkTableDirty;
Begin
FLayoutDirty := True;
DropGridImage;
If FEngine <> Nil Then
   FEngine.InvalidateSummaries;
If FUpdateCount = 0 Then
   InvalidateControl;
End;

Procedure TNeoDataTable.EnsureLayout;
Begin
If Not FLayoutDirty Then
   Exit;
FEngine.RebuildFlat(RowHeightPx, SectionBannerHeightPx, BaseHeaderHeightPx);
FLayoutDirty := False;
ClampScroll;
End;

Procedure TNeoDataTable.ClampScroll;
Var
   LMaxY   : Single;
   LSchema : TNeoTableSchema;
   LViewW  : Single;
   LMaxX   : Single;
Begin
If FEngine = Nil Then Exit;
LMaxY := Max(0, FEngine.TotalHeight - BodyViewportHeight);
FScrollY := EnsureRange(FScrollY, 0, LMaxY);

For LSchema In FEngine.Schemas.Values Do
   Begin
   LViewW := Max(0, PropWidth - LSchema.LeftPinnedWidth - LSchema.RightPinnedWidth);
   LMaxX  := Max(0, LSchema.CenterTotalWidth - LViewW);
   LSchema.ScrollX := EnsureRange(LSchema.ScrollX, 0, LMaxX);
   End;
End;

Function TNeoDataTable.MakeRenderContext(Const aCanvas : ISkCanvas) : TNeoTableRenderContext;
Begin
Result.Canvas           := aCanvas;
Result.Bounds           := RectF(0, 0, PropWidth, PropHeight);
Result.Palette          := FPalette;
Result.FontFamily       := FFontFamily;
Case FDensity Of
   TNeoTableDensity.Compact:     Result.FontSize := 12;
   TNeoTableDensity.Comfortable: Result.FontSize := 14;
Else
   Result.FontSize := 13;
   End;
Result.HeaderFontSize   := Max(11, Result.FontSize - 0.5);
Result.RowHeight        := RowHeightPx;
Result.BaseHeaderHeight := BaseHeaderHeightPx;
Result.FooterHeight     := FooterHeightPx;
Result.TreeIndent       := FTreeIndent;
Result.Striped          := FStriped;
Result.ShowGridLines    := FShowGridLines;
Result.ShowTreeLines    := FShowTreeLines;
Result.ShowFooter       := FShowFooter;
Result.ScrollY          := FScrollY;
Result.PaintStamp       := FPaintStamp;
Result.Tools            := FDraw;
Result.HoverRow         := FHoverRow;
Result.HoverCol         := FHoverCol;
Result.OnCellStyle      := FOnCellStyle;
Result.OnSummary        := FOnSummary;
End;

Function TNeoDataTable.HitTestColumnInSchema(aSchema : TNeoTableSchema; aX : Single;
   Out aColRect : TRectF) : TNeoTableColumn;
Var
   LCol       : TNeoTableColumn;
   LRightEdge : Single;
   LCenterL   : Single;
   LX         : Single;
Begin
Result := Nil;
aColRect := TRectF.Empty;
If aSchema = Nil Then
   Exit;

{ 1. Pinned Left }
If aX <= aSchema.LeftPinnedWidth Then
   Begin
   For LCol In aSchema.LeftCols Do
      If (aX >= LCol.LayoutX) And (aX <= LCol.LayoutX + LCol.Width) Then
         Begin
         aColRect := RectF(LCol.LayoutX, 0, LCol.LayoutX + LCol.Width, 0);
         Exit(LCol);
         End;
   Exit;
   End;

{ 2. Pinned Right }
LRightEdge := PropWidth - aSchema.RightPinnedWidth;
If (aSchema.RightPinnedWidth > 0) And (aX >= LRightEdge) Then
   Begin
   For LCol In aSchema.RightCols Do
      If (aX >= LRightEdge + LCol.LayoutX) And (aX <= LRightEdge + LCol.LayoutX + LCol.Width) Then
         Begin
         aColRect := RectF(LRightEdge + LCol.LayoutX, 0, LRightEdge + LCol.LayoutX + LCol.Width, 0);
         Exit(LCol);
         End;
   Exit;
   End;

{ 3. Center scrollable }
LCenterL := aSchema.LeftPinnedWidth;
For LCol In aSchema.CenterCols Do
   Begin
   LX := LCenterL + LCol.LayoutX - aSchema.ScrollX;
   If (aX >= LX) And (aX <= LX + LCol.Width) Then
      Begin
      aColRect := RectF(LX, 0, LX + LCol.Width, 0);
      Exit(LCol);
      End;
   End;
End;

Function TNeoDataTable.HitTestResizeBorder(aSchema : TNeoTableSchema; aX, aY : Single;
   aHeaderTop, aHeaderH : Single) : TNeoTableColumn;
Var
   LCol       : TNeoTableColumn;
   LCenterL   : Single;
   LX         : Single;
Begin
Result := Nil;
If (Not FColumnResize) Or (aSchema = Nil) Or (aY < aHeaderTop) Or (aY > aHeaderTop + aHeaderH) Then
   Exit;

For LCol In aSchema.LeftCols Do
   If Abs(aX - (LCol.LayoutX + LCol.Width)) <= 5 Then
      Exit(LCol);

LCenterL := aSchema.LeftPinnedWidth;
For LCol In aSchema.CenterCols Do
   Begin
   LX := LCenterL + LCol.LayoutX - aSchema.ScrollX + LCol.Width;
   If (LX >= LCenterL) And (LX <= PropWidth - aSchema.RightPinnedWidth) And (Abs(aX - LX) <= 5) Then
      Exit(LCol);
   End;
End;

Function TNeoDataTable.HitTestRowAt(aY : Single; Out aSchema : TNeoTableSchema) : TNeoTableRow;
Var
   LContentY : Single;
   LIdx      : Integer;
   LItem     : TNeoTableFlatItem;
Begin
Result := Nil;
aSchema := Nil;
If (aY < 0) Or (aY >= BodyViewportHeight) Then
   Exit;
LContentY := aY + FScrollY;
LIdx := FEngine.FindFirstVisibleIndex(LContentY);
If (LIdx < 0) Or (LIdx >= FEngine.Flat.Count) Then
   Exit;
LItem := FEngine.Flat[LIdx];
If (Not LItem.IsSectionBanner) And (Not LItem.IsSchemaHeader) And
   (LContentY >= LItem.TopY) And (LContentY <= LItem.TopY + LItem.Height) Then
   Begin
   Result  := LItem.Row;
   aSchema := FEngine.FindSchema(LItem.SchemaId);
   End;
End;

Procedure TNeoDataTable.ClearSelection;
Var
   LSec : TNeoTableSection;

   Procedure UnselectTree(aRow : TNeoTableRow);
   Var
      LChild : TNeoTableRow;
   Begin
   aRow.Selected := False;
   For LChild In aRow.Children Do
      UnselectTree(LChild);
   End;

Var
   LRoot : TNeoTableRow;
Begin
For LSec In FEngine.Sections Do
   For LRoot In LSec.Roots Do
      UnselectTree(LRoot);
End;

Procedure TNeoDataTable.UpdateHover(aX, aY : Single);
Var
   LRow     : TNeoTableRow;
   LSchema  : TNeoTableSchema;
   LCol     : TNeoTableColumn;
   LColR    : TRectF;
   LChanged : Boolean;
Begin
EnsureLayout;
LRow := HitTestRowAt(aY, LSchema);
LCol := Nil;
If (LRow <> Nil) And (LSchema <> Nil) Then
   LCol := HitTestColumnInSchema(LSchema, aX, LColR);

LChanged := (LRow <> FHoverRow) Or (LCol <> FHoverCol);
FHoverRow := LRow;
FHoverCol := LCol;
FHoverPos := PointF(aX, aY);

If LChanged Then
   Begin
   FActiveTooltip.Clear;
   If (FHoverRow <> Nil) And (FHoverCol <> Nil) And Assigned(FOnCellTooltip) Then
      FOnCellTooltip(FHoverRow, FHoverCol, FActiveTooltip);
   InvalidateControl;
   End
Else If Not FActiveTooltip.IsEmpty Then
   InvalidateControl;
End;

Procedure TNeoDataTable.OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
Var
   LSecIdx : Integer;
   LSchema : TNeoTableSchema;
   LPushY  : Single;
Begin
If FScrollModeHoriz Then
   Begin
   FEngine.ResolveStickyHeader(FScrollY, BaseHeaderHeightPx, LSecIdx, LSchema, LPushY);
   If LSchema <> Nil Then
      LSchema.ScrollX := LSchema.ScrollX - (aNewPosition.X - FLastDragPos.X);
   End
Else
   FScrollY := FScrollY - (aNewPosition.Y - FLastDragPos.Y);

FLastDragPos := aNewPosition;
ClampScroll;
InvalidateControl;
End;

Procedure TNeoDataTable.OnPhysicalInertiaStopped;
Begin
InvalidateControl;
End;

Procedure TNeoDataTable.Resize;
Begin
Inherited Resize;
If FEngine = Nil Then Exit;
ClampScroll;
InvalidateControl;
End;

Procedure TNeoDataTable.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState;
   Const aX, aY : Single);
Var
   LSecIdx  : Integer;
   LSchema  : TNeoTableSchema;
   LPushY   : Single;
   LHeaderH : Single;
   LResCol  : TNeoTableColumn;
Begin
Inherited MouseDown(aButton, aShift, aX, aY);
EnsureLayout;
FDownPos     := PointF(aX, aY);
FLastDragPos := FDownPos;
FDragMoved   := False;
FResizing    := False;
FDragging    := False;

FEngine.ResolveStickyHeader(FScrollY, BaseHeaderHeightPx, LSecIdx, LSchema, LPushY);
LHeaderH := FEngine.SchemaHeaderHeight(LSchema, BaseHeaderHeightPx);
LResCol := HitTestResizeBorder(LSchema, aX, aY, LPushY, LHeaderH);
If LResCol <> Nil Then
   Begin
   FResizing     := True;
   FResizeCol    := LResCol;
   FResizeStartX := aX;
   FResizeStartW := LResCol.Width;
   Exit;
   End;

FDragging := True;
FInertia.Friction(0.92).MouseDown(FDownPos);
End;

Procedure TNeoDataTable.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
Var
   LDx, LDy : Single;
Begin
Inherited MouseMove(aShift, aX, aY);
If FResizing And (FResizeCol <> Nil) Then
   Begin
   FResizeCol.Width := Max(FResizeCol.MinWidth, FResizeStartW + (aX - FResizeStartX));
   FDragMoved := True;
   MarkTableDirty;
   Exit;
   End;

If FDragging Then
   Begin
   LDx := Abs(aX - FDownPos.X);
   LDy := Abs(aY - FDownPos.Y);
   If (Not FDragMoved) And ((LDx > 6) Or (LDy > 6)) Then
      Begin
      FDragMoved := True;
      FScrollModeHoriz := LDx > LDy;
      FActiveTooltip.Clear;
      End;
   If FDragMoved Then
      FInertia.MouseMove(PointF(aX, aY));
   Exit;
   End;

UpdateHover(aX, aY);
End;

Procedure TNeoDataTable.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState;
   Const aX, aY : Single);
Begin
If FResizing Then
   Begin
   FResizing  := False;
   FResizeCol := Nil;
   InvalidateControl;
   Inherited MouseUp(aButton, aShift, aX, aY);
   Exit;
   End;
If FDragging Then
   Begin
   FDragging := False;
   If FDragMoved Then
      FInertia.MouseUp(PointF(aX, aY));
   End;
Inherited MouseUp(aButton, aShift, aX, aY);
End;

Procedure TNeoDataTable.MouseLeave(Const aX, aY : Single);
Begin
Inherited MouseLeave(aX, aY);
If (FHoverRow <> Nil) Or (Not FActiveTooltip.IsEmpty) Then
   Begin
   FHoverRow := Nil;
   FHoverCol := Nil;
   FActiveTooltip.Clear;
   InvalidateControl;
   End;
End;

Procedure TNeoDataTable.DoClick(Const aX, aY : Single);
Var
   LSecIdx     : Integer;
   LSchema     : TNeoTableSchema;
   LPushY      : Single;
   LHeaderH    : Single;
   LCol        : TNeoTableColumn;
   LColR       : TRectF;
   LRow        : TNeoTableRow;
   LFirstField : String;
   LChevLeft   : Single;
   LChevRight  : Single;
   LNewBool    : Boolean;
   LActW       : Single;
   LActIdx     : Integer;
Begin
If FDragMoved Then
   Exit;
EnsureLayout;

{ 1. Clique no Cabeçalho Fixo (Ordenação) }
FEngine.ResolveStickyHeader(FScrollY, BaseHeaderHeightPx, LSecIdx, LSchema, LPushY);
LHeaderH := FEngine.SchemaHeaderHeight(LSchema, BaseHeaderHeightPx);
If (aY >= 0) And (aY <= LHeaderH + LPushY) And (LSchema <> Nil) Then
   Begin
   LCol := HitTestColumnInSchema(LSchema, aX, LColR);
   If (LCol <> Nil) And LCol.Sortable Then
      Begin
      FEngine.ToggleSort(LSchema, LCol.Field);
      MarkTableDirty;
      End;
   Exit;
   End;

{ 2. Clique em Linha de Dados }
LRow := HitTestRowAt(aY, LSchema);
If (LRow = Nil) Or (LSchema = Nil) Then
   Exit;

LCol := HitTestColumnInSchema(LSchema, aX, LColR);

{ 2a. Expansão/colapso de TreeGrid na primeira coluna }
LFirstField := '';
If LSchema.LeftCols.Count > 0 Then
   LFirstField := LSchema.LeftCols[0].Field
Else If LSchema.CenterCols.Count > 0 Then
   LFirstField := LSchema.CenterCols[0].Field;

If (LCol <> Nil) And SameText(LCol.Field, LFirstField) And LRow.HasChildren Then
   Begin
   LChevLeft  := LColR.Left + LRow.Level * FTreeIndent;
   LChevRight := LChevLeft + 28;
   If (aX >= LChevLeft) And (aX <= LChevRight) Then
      Begin
      LRow.Expanded := Not LRow.Expanded;
      MarkTableDirty;
      Exit;
      End;
   End;

{ 2b. Toggle direto em Checkbox / Switch }
If (LCol <> Nil) And (LCol.Kind In [TNeoTableCellKind.Checkbox, TNeoTableCellKind.Switch]) Then
   Begin
   LNewBool := Not LRow.GetBool(LCol.ColIndex);
   LRow.SetValue(LCol.ColIndex, LNewBool);
   If Assigned(FOnToggle) Then
      FOnToggle(LRow, LCol, LNewBool);
   FEngine.InvalidateSummaries;
   DropGridImage;
   InvalidateControl;
   Exit;
   End;

{ 2c. Clique em ícone inline de Actions }
If (LCol <> Nil) And (LCol.Kind = TNeoTableCellKind.Actions) And (Length(LCol.Actions) > 0) Then
   Begin
   LActW := Min(30, (LColR.Width - 12) / Length(LCol.Actions));
   If LActW > 0 Then
      Begin
      LActIdx := Trunc((aX - (LColR.Left + 6)) / LActW);
      If (LActIdx >= 0) And (LActIdx <= High(LCol.Actions)) Then
         Begin
         If Assigned(FOnActionClick) Then
            FOnActionClick(LRow, LCol, LCol.Actions[LActIdx].Id);
         Exit;
         End;
      End;
   End;

{ 2d. Seleção da linha + Edição Inline (clique em célula editável já selecionada) }
If (LCol <> Nil) And LCol.Editable And LRow.Selected Then
   Begin
   BeginEditCell(LRow, LCol);
   Exit;
   End;

Case FSelectionMode Of
   TNeoTableSelectionMode.Single:
      Begin
      ClearSelection;
      LRow.Selected := True;
      DropGridImage;
      InvalidateControl;
      End;
   TNeoTableSelectionMode.Multi:
      Begin
      LRow.Selected := Not LRow.Selected;
      DropGridImage;
      InvalidateControl;
      End;
   End;

If (LCol <> Nil) And Assigned(FOnCellClick) Then
   FOnCellClick(LRow, LCol);
If Assigned(FOnRowClick) Then
   FOnRowClick(LRow);
End;

Procedure TNeoDataTable.PaintGridBody(Const aCanvas : ISkCanvas);
Var
   LCtx       : TNeoTableRenderContext;
   LViewH     : Single;
   LStartIdx  : Integer;
   I          : Integer;
   LItem      : TNeoTableFlatItem;
   LDrawY     : Single;
   LSchema    : TNeoTableSchema;
   LActiveIdx : Integer;
   LActiveSch : TNeoTableSchema;
   LPushY     : Single;
   LActiveH   : Single;
   LInset     : Single;
   LClipRect  : TRectF;
   LRadii     : TSkRoundRectRadii;
   LSchemaSh  : TNeoTableSchema;
Begin
Inc(FPaintStamp);
If FPaintStamp = 0 Then
   Inc(FPaintStamp);
LCtx           := MakeRenderContext(aCanvas);
LCtx.HoverRow  := Nil;
LViewH         := BodyViewportHeight;

LInset    := Max(0.0, FBdWidth * 0.5);
LClipRect := RectF(LInset, LInset, Max(LInset, PropWidth - LInset), Max(LInset, PropHeight - LInset));
LRadii[TSkRoundRectCorner.UpperLeft]  := PointF(Max(0.0, FBgRadiusTL - LInset), Max(0.0, FBgRadiusTL - LInset));
LRadii[TSkRoundRectCorner.UpperRight] := PointF(Max(0.0, FBgRadiusTR - LInset), Max(0.0, FBgRadiusTR - LInset));
LRadii[TSkRoundRectCorner.LowerRight] := PointF(Max(0.0, FBgRadiusBR - LInset), Max(0.0, FBgRadiusBR - LInset));
LRadii[TSkRoundRectCorner.LowerLeft]  := PointF(Max(0.0, FBgRadiusBL - LInset), Max(0.0, FBgRadiusBL - LInset));
FDraw.Clip.SetRect(LClipRect, LRadii);

aCanvas.Save;
Try
   aCanvas.ClipRoundRect(FDraw.Clip, TSkClipOp.Intersect, True);

   aCanvas.Save;
   Try
      aCanvas.ClipRect(RectF(0, 0, PropWidth, LViewH));
      LStartIdx := FEngine.FindFirstVisibleIndex(FScrollY);
      If LStartIdx >= 0 Then
         Begin
         For I := LStartIdx To FEngine.Flat.Count - 1 Do
            Begin
            LItem := FEngine.Flat[I];
            LDrawY := LItem.TopY - FScrollY;
            If LDrawY > LViewH Then
               Break;
            LSchema := FEngine.FindSchema(LItem.SchemaId);
            If LItem.IsSectionBanner Then
               TNeoTableRenderer.DrawSectionBanner(LCtx, FEngine.Sections[LItem.SectionIndex], LDrawY, LItem.Height)
            Else If LItem.IsSchemaHeader Then
               TNeoTableRenderer.DrawSchemaHeader(LCtx, LSchema, LDrawY)
            Else
               TNeoTableRenderer.DrawRow(LCtx, LSchema, LItem.Row, LItem.RowOrderInSec, LDrawY, LItem.Height);
            End;
         End;
      For LSchemaSh In FEngine.Schemas.Values Do
         TNeoTableRenderer.DrawBodyShadows(LCtx, LSchemaSh, LViewH);
   Finally
      aCanvas.Restore;
      End;

   FEngine.ResolveStickyHeader(FScrollY, BaseHeaderHeightPx, LActiveIdx, LActiveSch, LPushY);
   If LActiveSch <> Nil Then
      Begin
      LActiveH := FEngine.SchemaHeaderHeight(LActiveSch, BaseHeaderHeightPx);
      aCanvas.Save;
      Try
         aCanvas.ClipRect(RectF(0, 0, PropWidth, Max(0, LActiveH + LPushY)));
         TNeoTableRenderer.DrawSchemaHeader(LCtx, LActiveSch, LPushY);
      Finally
         aCanvas.Restore;
         End;
      End;

   If FShowFooter And (LActiveSch <> Nil) Then
      TNeoTableRenderer.DrawSummaryFooter(LCtx, FEngine, LActiveSch, LActiveIdx, LViewH);
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoDataTable.CaptureGridImage : Boolean;
Var
   LScale   : Single;
   LW, LH   : Integer;
   LDark    : Boolean;
   LInfo    : TSkImageInfo;
   LRender  : TNeoCoreRender;
   LGr      : IGrDirectContext;
   LSurface : ISkSurface;
   LCanvas  : ISkCanvas;
Begin
Result := False;
LScale := Max(1.0, FScale);
LW     := Round(PropWidth * LScale);
LH     := Round(PropHeight * LScale);
If (LW <= 2) Or (LH <= 2) Then
   Exit;
LDark := (NeoTheme <> Nil) And (NeoTheme.Mode = TNeoThemeMode.tmDark);

FGridImage := Nil;
LInfo      := TSkImageInfo.Create(LW, LH);
LSurface   := Nil;
LGr        := Nil;
LRender    := GetRenderContext;
If LRender <> Nil Then
   LGr := LRender.GrContext;
If LGr <> Nil Then
   LSurface := TSkSurface.MakeRenderTarget(LGr, True, LInfo);
If LSurface = Nil Then
   LSurface := TSkSurface.MakeRaster(LInfo);
If LSurface = Nil Then
   Exit;

LCanvas := LSurface.Canvas;
LCanvas.Clear(TAlphaColors.Null);
LCanvas.Scale(LScale, LScale);
PaintGridBody(LCanvas);

FGridImage        := LSurface.MakeImageSnapshot;
FGridImageW       := LW;
FGridImageH       := LH;
FGridImageScale   := LScale;
FGridImageDark    := LDark;
FGridImageLang    := NeoLang.Version;
FGridImageStamp   := FGridStamp;
FGridImageScrollY := Round(FScrollY * 10);
FGridImageScrolls := GridScrollToken;
Result            := FGridImage <> Nil;
End;

Procedure TNeoDataTable.BlitGridImage(Const aCanvas : ISkCanvas);
Var
   LScale : Single;
Begin
If FGridImage = Nil Then
   Exit;
LScale := Max(1.0, FGridImageScale);
aCanvas.Save;
Try
   aCanvas.Scale(1 / LScale, 1 / LScale);
   aCanvas.DrawImage(FGridImage, 0, 0, TSkSamplingOptions.Medium);
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoDataTable.PaintHoverRow(Const aCanvas : ISkCanvas);
Var
   LCtx      : TNeoTableRenderContext;
   LViewH    : Single;
   LStartIdx : Integer;
   I         : Integer;
   LItem     : TNeoTableFlatItem;
   LDrawY    : Single;
   LSchema   : TNeoTableSchema;
   LSecIdx   : Integer;
   LActive   : TNeoTableSchema;
   LPushY    : Single;
   LHeadH    : Single;
   LTop      : Single;
Begin
If FHoverRow = Nil Then
   Exit;
LViewH := BodyViewportHeight;
LStartIdx := FEngine.FindFirstVisibleIndex(FScrollY);
If LStartIdx < 0 Then
   Exit;
For I := LStartIdx To FEngine.Flat.Count - 1 Do
   Begin
   LItem := FEngine.Flat[I];
   LDrawY := LItem.TopY - FScrollY;
   If LDrawY > LViewH Then
      Break;
   If LItem.Row <> FHoverRow Then
      Continue;
   LSchema := FEngine.FindSchema(LItem.SchemaId);
   If LSchema = Nil Then
      Exit;
   FEngine.ResolveStickyHeader(FScrollY, BaseHeaderHeightPx, LSecIdx, LActive, LPushY);
   LHeadH := 0;
   If LActive <> Nil Then
      LHeadH := FEngine.SchemaHeaderHeight(LActive, BaseHeaderHeightPx);
   LTop := Max(0, LHeadH + LPushY);
   aCanvas.Save;
   Try
      aCanvas.ClipRect(RectF(0, LTop, PropWidth, LViewH), TSkClipOp.Intersect, True);
      LCtx := MakeRenderContext(aCanvas);
      LCtx.HoverRow := FHoverRow;
      TNeoTableRenderer.DrawRow(LCtx, LSchema, LItem.Row, LItem.RowOrderInSec, LDrawY, LItem.Height);
   Finally
      aCanvas.Restore;
      End;
   Exit;
   End;
End;

Procedure TNeoDataTable.PaintMidground(Const aCanvas : ISkCanvas);
Var
   LCtx      : TNeoTableRenderContext;
   LInset    : Single;
   LClipRect : TRectF;
   LRadii    : TSkRoundRectRadii;
Begin
Inherited PaintMidground(aCanvas);
EnsureLayout;
If (PropWidth <= 0) Or (PropHeight <= 0) Then
   Exit;

LInset    := Max(0.0, FBdWidth * 0.5);
LClipRect := RectF(LInset, LInset, Max(LInset, PropWidth - LInset), Max(LInset, PropHeight - LInset));
LRadii[TSkRoundRectCorner.UpperLeft]  := PointF(Max(0.0, FBgRadiusTL - LInset), Max(0.0, FBgRadiusTL - LInset));
LRadii[TSkRoundRectCorner.UpperRight] := PointF(Max(0.0, FBgRadiusTR - LInset), Max(0.0, FBgRadiusTR - LInset));
LRadii[TSkRoundRectCorner.LowerRight] := PointF(Max(0.0, FBgRadiusBR - LInset), Max(0.0, FBgRadiusBR - LInset));
LRadii[TSkRoundRectCorner.LowerLeft]  := PointF(Max(0.0, FBgRadiusBL - LInset), Max(0.0, FBgRadiusBL - LInset));
FDraw.Clip.SetRect(LClipRect, LRadii);

aCanvas.Save;
Try
   aCanvas.ClipRoundRect(FDraw.Clip, TSkClipOp.Intersect, True);
   If GridIsLive Then
      PaintGridBody(aCanvas)
   Else
      Begin
      If Not GridImageMatches Then
         CaptureGridImage;
      If FGridImage <> Nil Then
         BlitGridImage(aCanvas)
      Else
         PaintGridBody(aCanvas);
      End;

   PaintHoverRow(aCanvas);
   If Not FActiveTooltip.IsEmpty Then
      Begin
      LCtx := MakeRenderContext(aCanvas);
      TNeoTableRenderer.DrawTooltipCard(LCtx, FActiveTooltip, FHoverPos.X, FHoverPos.Y);
      End;
Finally
   aCanvas.Restore;
   End;
End;

{ API Fluente }

Function TNeoDataTable.Density : TNeoTableDensityPicker;
Begin Result := FDensityPicker; End;

Function TNeoDataTable.Selection : TNeoTableSelectionPicker;
Begin Result := FSelectionPicker; End;

Function TNeoDataTable.Striped(Const aValue : Boolean) : TNeoDataTable;
Begin FStriped := aValue; DropGridImage; InvalidateControl; Result := Self; End;

Function TNeoDataTable.GridLines(Const aValue : Boolean) : TNeoDataTable;
Begin FShowGridLines := aValue; DropGridImage; InvalidateControl; Result := Self; End;

Function TNeoDataTable.TreeLines(Const aValue : Boolean) : TNeoDataTable;
Begin FShowTreeLines := aValue; DropGridImage; InvalidateControl; Result := Self; End;

Function TNeoDataTable.TreeIndent(Const aValue : Single) : TNeoDataTable;
Begin FTreeIndent := Max(8, aValue); DropGridImage; InvalidateControl; Result := Self; End;

Function TNeoDataTable.ShowFooter(Const aValue : Boolean) : TNeoDataTable;
Begin FShowFooter := aValue; MarkTableDirty; Result := Self; End;

Function TNeoDataTable.ColumnResize(Const aValue : Boolean) : TNeoDataTable;
Begin FColumnResize := aValue; Result := Self; End;

Function TNeoDataTable.Role : TNeoRoleBuilder<TNeoDataTable>;
Begin
Result := TNeoRoleBuilder<TNeoDataTable>.Create(Self);
End;

Function TNeoDataTable.Palette(Const aValue : TNeoTablePalette) : TNeoDataTable;
Begin
FLockPalette := True;
FPalette     := aValue;
Background.Color(FPalette.SurfaceBg).BorderColor(FPalette.BorderColor).Done;
DropGridImage;
InvalidateControl;
Result := Self;
End;

Function TNeoDataTable.DarkMode(Const aValue : Boolean) : TNeoDataTable;
Begin
FLockPalette := True;
If aValue Then
   FPalette := TNeoTablePalette.DarkM3
Else
   FPalette := TNeoTablePalette.LightM3;
Background.Color(FPalette.SurfaceBg).BorderColor(FPalette.BorderColor).Done;
DropGridImage;
InvalidateControl;
Result := Self;
End;

Function TNeoDataTable.FontFamily(Const aName : String) : TNeoDataTable;
Begin
If Trim(aName) <> '' Then
   Begin
   FFontFamily     := Trim(aName);
   FLockFontFamily := True;
   End;
DropGridImage;
InvalidateControl;
Result := Self;
End;

Function TNeoDataTable.Schema(Const aSchemaId : String) : TNeoTableSchemaBuilder;
Var
   LSch : TNeoTableSchema;
Begin
LSch := FEngine.GetOrCreateSchema(aSchemaId);
Result := TNeoTableSchemaBuilder.Create(Self, LSch);
FSchemaBlds.Add(Result);
End;

Function TNeoDataTable.Group(Const aTitle : String) : TNeoTableGroupBuilder;
Begin
Result := TNeoTableGroupBuilder.Create(Self, FEngine.DefaultSchema, aTitle, Nil);
FGroupBlds.Add(Result);
End;

Function TNeoDataTable.Column(Const aField, aCaption : String) : TNeoTableColumnBuilder;
Var
   LCol : TNeoTableColumn;
Begin
LCol := TNeoTableColumn.Create(aField, aCaption);
FEngine.DefaultSchema.Columns.Add(LCol);
Result := TNeoTableColumnBuilder.Create(Self, LCol, Nil, Nil);
FColBlds.Add(Result);
MarkTableDirty;
End;

Function TNeoDataTable.BeginUpdate : TNeoDataTable;
Begin
Inc(FUpdateCount);
Result := Self;
End;

Function TNeoDataTable.EndUpdate : TNeoDataTable;
Begin
If FUpdateCount > 0 Then
   Dec(FUpdateCount);
If FUpdateCount = 0 Then
   Begin
   FLayoutDirty := True;
   DropGridImage;
   InvalidateControl;
   End;
Result := Self;
End;

Function TNeoDataTable.Clear : TNeoDataTable;
Begin
FRowBlds.Clear;
FActiveSection := Nil;
FHoverRow      := Nil;
FHoverCol      := Nil;
FActiveTooltip.Clear;
FScrollY       := 0;
FEngine.ClearData;
MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.ClearAll : TNeoDataTable;
Begin
Clear;
FColBlds.Clear;
FGroupBlds.Clear;
FSchemaBlds.Clear;
FEngine.ClearAll;
MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.BeginSection(Const aSchemaId, aTitle, aSubTitle : String) : TNeoDataTable;
Begin
FActiveSection := FEngine.AddSection(aSchemaId, aTitle, aSubTitle);
MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.EndSection : TNeoDataTable;
Begin
FActiveSection := Nil;
Result := Self;
End;

Function TNeoDataTable.AddRow(Const aId : String; Const aValues : Array Of Variant) : TNeoTableRowBuilder;
Var
   LSec : TNeoTableSection;
   LRow : TNeoTableRow;
Begin
If FActiveSection <> Nil Then
   LSec := FActiveSection
Else
   LSec := FEngine.EnsureDefaultSection;
LRow := TNeoTableRow.Create(aId, VariantsToArray(aValues));
LSec.Roots.Add(LRow);
Result := TNeoTableRowBuilder.Create(Self, LRow, Nil);
FRowBlds.Add(Result);
MarkTableDirty;
End;

Function TNeoDataTable.Filter(Const aText : String) : TNeoDataTable;
Begin
FEngine.FilterText := aText;
FScrollY := 0;
MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.ExpandAll : TNeoDataTable;

   Procedure ExpandRec(aRow : TNeoTableRow);
   Var
      LChild : TNeoTableRow;
   Begin
   aRow.Expanded := True;
   For LChild In aRow.Children Do
      ExpandRec(LChild);
   End;

Var
   LSec  : TNeoTableSection;
   LRoot : TNeoTableRow;
Begin
For LSec In FEngine.Sections Do
   For LRoot In LSec.Roots Do
      ExpandRec(LRoot);
MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.CollapseAll : TNeoDataTable;

   Procedure CollapseRec(aRow : TNeoTableRow);
   Var
      LChild : TNeoTableRow;
   Begin
   aRow.Expanded := False;
   For LChild In aRow.Children Do
      CollapseRec(LChild);
   End;

Var
   LSec  : TNeoTableSection;
   LRoot : TNeoTableRow;
Begin
For LSec In FEngine.Sections Do
   For LRoot In LSec.Roots Do
      CollapseRec(LRoot);
MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.ScrollToTop : TNeoDataTable;
Begin
FScrollY := 0;
InvalidateControl;
Result := Self;
End;

Function TNeoDataTable.FromJson(Const aJsonText, aIdField, aSchemaId, aSectionTitle : String) : TNeoDataTable;
Begin
FEngine.LoadFromJson(aJsonText, aIdField, aSchemaId, aSectionTitle);
MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.FromDataSet(aDataSet : TDataSet; Const aIdField, aSchemaId, aSectionTitle : String) : TNeoDataTable;
Begin
FEngine.LoadFromDataSet(aDataSet, aIdField, aSchemaId, aSectionTitle);
MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.MoveColumn(Const aField : String; aNewIndex : Integer; Const aSchemaId : String) : TNeoDataTable;
Var
   LSch : TNeoTableSchema;
Begin
LSch := FEngine.FindSchema(aSchemaId);
If LSch = Nil Then
   LSch := FEngine.DefaultSchema;
If FEngine.MoveColumn(LSch, aField, aNewIndex) Then
   MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.SetColumnVisible(Const aField : String; aVisible : Boolean; Const aSchemaId : String) : TNeoDataTable;
Var
   LSch : TNeoTableSchema;
Begin
LSch := FEngine.FindSchema(aSchemaId);
If LSch = Nil Then
   LSch := FEngine.DefaultSchema;
If FEngine.SetColumnVisible(LSch, aField, aVisible) Then
   MarkTableDirty;
Result := Self;
End;

Function TNeoDataTable.BeginEditCell(aRow : TNeoTableRow; aCol : TNeoTableColumn) : TNeoDataTable;
Var
   LOldVal  : Variant;
   LOldText : String;
   LEdit    : TNeoEdit;
   LTit     : TNeoText;
   LClose   : TNeoIconButton;
   LSave    : TNeoTextButton;
   LTable   : TNeoDataTable;
Begin
Result := Self;
If (aRow = Nil) Or (aCol = Nil) Then
   Exit;

LTable   := Self;
LOldVal  := aRow.GetValue(aCol.ColIndex);
LOldText := aRow.GetStr(aCol.ColIndex);

LClose := TNeoIconButton.Create;
LClose
   .Icon.Name('Close').Size(0.50).Done
   .OnClick(Procedure Begin Dialogs.PopUp('PopNeoTableInlineEdit').Hide End)
   .Role.Secondary
   .Align.Right.Width(30).Height(30).Margins(6, 5, 0, 5);

LTit := TNeoText.Create;
LTit
   .Caption('Editar: ' + aCol.Caption)
   .Text.Font.Size(14).Weight.Bold.Color(FPalette.HeaderText).Done
   .Align.HorizontalLeading.Align.VerticalCenter.Done
   .Align.Top.Height(40).Margins(14, 6, 10, 0)
   .Child(LClose);

LEdit := TNeoEdit.Create;
LEdit.Name('EdtNeoTableInlineCell');
If aCol.Kind In [TNeoTableCellKind.Number, TNeoTableCellKind.Currency, TNeoTableCellKind.Percent] Then
   LEdit.InputType.Number
Else
   LEdit.InputType.Text;
LEdit
   .Prompt.Above
   .TextPrompt(aCol.Caption)
   .Text(LOldText)
   .Align.Top.Height(46).Margins(14, 8, 14, 12);

LSave := TNeoTextButton.Create;
LSave
   .Caption('Aplicar alteração')
   .Text.Font.Size(13).Weight.Bold.Color(TAlphaColors.White).Done.Done
   .OnClick(
      Procedure
      Var
         LNewText : String;
         LNewVal  : Variant;
         LAccept  : Boolean;
         LNum     : Double;
         LFS      : TFormatSettings;
      Begin
      LNewText := Trim(LEdit.Text);
      If aCol.Kind In [TNeoTableCellKind.Number, TNeoTableCellKind.Currency, TNeoTableCellKind.Percent] Then
         Begin
         LFS := TFormatSettings.Invariant;
         If TryStrToFloat(StringReplace(LNewText, ',', '.', [rfReplaceAll]), LNum, LFS) Then
            LNewVal := LNum
         Else
            LNewVal := 0.0;
         End
      Else
         LNewVal := LNewText;

      LAccept := True;
      If Assigned(LTable.FOnCellEdit) Then
         LTable.FOnCellEdit(aRow, aCol, LOldVal, LNewVal, LAccept);
      If LAccept Then
         Begin
         aRow.SetValue(aCol.ColIndex, LNewVal);
         LTable.MarkTableDirty;
         End;
      Dialogs.PopUp('PopNeoTableInlineEdit').Hide;
      End)
   .Role.Accent
   .Align.Top.Height(40).Margins(14, 0, 14, 14);

Dialogs.PopUp('PopNeoTableInlineEdit')
   .Presentation
      .AppBar(False)
      .Radius(14)
      .ScreenMargins(24)
      .Center
      .Fade
      .DimmerFade
      .DimmerColor(NeoTheme.Colors.Overlay, 1)
      .Done
   .AutoHeight
   .Margins(16)
   .Children([LTit, LEdit, LSave])
   .Show;
End;

Function TNeoDataTable.OpenColumnChooser(Const aSchemaId : String) : TNeoDataTable;
Var
   LSch        : TNeoTableSchema;
   LActIdx     : Integer;
   LPushY      : Single;
   LTit        : TNeoText;
   LClose      : TNeoIconButton;
   LScroll     : TNeoScroll;
   LListBox    : TNeoLayout;
   LTable      : TNeoDataTable;
   LRebuild    : TProc;
   LRows       : TArray<TNeoRectangle>;
   LAnimating  : Boolean;
   LAccentClr  : TAlphaColor;
Begin
Result := Self;
EnsureLayout;
LTable     := Self;
LAnimating := False;
LAccentClr := FPalette.PrimaryColor;

If Trim(aSchemaId) <> '' Then
   LSch := FEngine.FindSchema(aSchemaId)
Else
   FEngine.ResolveStickyHeader(FScrollY, BaseHeaderHeightPx, LActIdx, LSch, LPushY);

If LSch = Nil Then
   LSch := FEngine.DefaultSchema;
If (LSch = Nil) Or (LSch.Columns.Count = 0) Then
   Exit;

LClose := TNeoIconButton.Create;
LClose
   .Icon.Name('Cancel').Size(0.52).Done
   .OnClick(Procedure Begin Dialogs.PopUp('PopNeoTableCols').Hide End)
   .Role.Secondary
   .Align.Right.Width(30).Height(30).Margins(6, 5, 0, 5);

LTit := TNeoText.Create;
LTit
   .Caption(NeoLang.T('datatable.columns'))
   .Text.Font.Size(15).Weight.Bold.Color(FPalette.HeaderText).Done
   .Align.HorizontalLeading.Align.VerticalCenter.Done
   .Align.Top.Height(42).Margins(14, 6, 10, 4)
   .Child(LClose);

LListBox := TNeoLayout.Create;
LListBox.AutoHeight.UseTheme(False).Bg(0).Align.Top;

LScroll := TNeoScroll.Create;
LScroll.ScrollVertical.Align.Client.Margins(0, 0, 0, 10).Child(LListBox);

LRebuild := Procedure
   Var
      I       : Integer;
      LCol    : TNeoTableColumn;
      LRowBox : TNeoRectangle;
      LLbl    : TNeoText;
      LBtnVis : TNeoTextButton;
      LBtnUp  : TNeoIconButton;
      LBtnDn  : TNeoIconButton;

      Function MakeVisHandler(Const aField : String; aNextVis : Boolean) : TProc;
      Begin
      Result := Procedure
         Begin
         If LAnimating Then Exit;
         LTable.SetColumnVisible(aField, aNextVis, LSch.Id);
         TThread.ForceQueue(Nil, Procedure Begin LRebuild(); End);
         End;
      End;

      Function MakeMoveHandler(Const aField : String; aFromIdx, aTargetIdx : Integer) : TProc;
      Begin
      Result := Procedure
         Var
            LRowA, LRowB : TNeoRectangle;
            LYA, LYB     : Single;
            LDelta       : Single;
         Begin
         If LAnimating Then Exit;
         If (aFromIdx < 0) Or (aFromIdx > High(LRows)) Or
            (aTargetIdx < 0) Or (aTargetIdx > High(LRows)) Then
            Exit;
         LAnimating := True;
         LRowA      := LRows[aFromIdx];
         LRowB      := LRows[aTargetIdx];
         LYA        := LRowA.PropY;
         LYB        := LRowB.PropY;
         LDelta     := LYB - LYA;

         { Destaca suavemente o card em movimento para o olhar acompanhar a troca }
         LRowA.Background.Color(FPalette.SelectedBg).BorderColor(LAccentClr).Thickness(1.8).Done;

         TNeoAnimator.Setup
            .StartFrom(0.0)
            .FinishAt(1.0)
            .Duration(0.24)
            .AniType.EaseOut
            .Interpolation.Cubic
            .AnimateFloat(Procedure(aAniID : Integer; aVal : Single)
               Begin
               LRowA.PropY := LYA + LDelta * aVal;
               LRowB.PropY := LYB - LDelta * aVal;
               LListBox.InvalidateControl;
               End)
            .OnFinish(Procedure
               Begin
               LTable.MoveColumn(aField, aTargetIdx, LSch.Id);
               LAnimating := False;
               TThread.ForceQueue(Nil, Procedure Begin LRebuild(); End);
               End)
            .Start;
         End;
      End;
   Begin
   LListBox.DeleteChildren;
   SetLength(LRows, LSch.Columns.Count);
   For I := 0 To LSch.Columns.Count - 1 Do
      Begin
      LCol := LSch.Columns[I];
      LRowBox := TNeoRectangle.Create;
      LRowBox
         .Theme.Ignore.Done
         .Background.Color(FPalette.HeaderBg).Radius(10).BorderColor(FPalette.BorderColor).Thickness(1).Done
         .Align.Top.Height(42).Margins(12, 0, 12, 6);
      LRows[I] := LRowBox;

      LBtnDn := TNeoIconButton.Create;
      LBtnDn
         .Icon.Name('Down').Color(IfThen(I < LSch.Columns.Count - 1, FPalette.HeaderText, FPalette.BorderColor)).Size(0.62).Done
         .OnClick(MakeMoveHandler(LCol.Field, I, I + 1))
         .Background.Color(FPalette.BandBg).Radius(8).Done
         .Theme.Ignore.Done
         .Enabled(I < LSch.Columns.Count - 1)
         .Align.Right.Width(30).Height(30).Margins(4, 6, 6, 6);

      LBtnUp := TNeoIconButton.Create;
      LBtnUp
         .Icon.Name('Up').Color(IfThen(I > 0, FPalette.HeaderText, FPalette.BorderColor)).Size(0.62).Done
         .OnClick(MakeMoveHandler(LCol.Field, I, I - 1))
         .Background.Color(FPalette.BandBg).Radius(8).Done
         .Theme.Ignore.Done
         .Enabled(I > 0)
         .Align.Right.Width(30).Height(30).Margins(4, 6, 0, 6);

      LBtnVis := TNeoTextButton.Create;
      If LCol.Visible Then
         Begin
         If NeoTheme.Mode = TNeoThemeMode.tmDark Then
            LBtnVis
               .Caption('Visível')
               .Text.Font.Size(11).Weight.Bold.Color($FF86EFAC).Done.Done
               .OnClick(MakeVisHandler(LCol.Field, False))
               .Background.Color($FF14532D).Radius(8).Done
         Else
            LBtnVis
               .Caption('Visível')
               .Text.Font.Size(11).Weight.Bold.Color($FF166534).Done.Done
               .OnClick(MakeVisHandler(LCol.Field, False))
               .Background.Color($FFDCFCE7).Radius(8).Done;
         End
      Else
         LBtnVis
            .Caption('Oculta')
            .Text.Font.Size(11).Weight.Bold.Color(FPalette.SubText).Done.Done
            .OnClick(MakeVisHandler(LCol.Field, True))
            .Background.Color(FPalette.BandBg).Radius(8).Done;
      LBtnVis.Theme.Ignore.Done.Align.Right.Width(64).Height(30).Margins(6, 6, 0, 6);

      LLbl := TNeoText.Create;
      If Trim(LCol.GroupName) <> '' Then
         LLbl.Caption(LCol.Caption + '  (' + LCol.GroupName + ')')
      Else
         LLbl.Caption(LCol.Caption);
      LLbl
         .Text.Font.Size(12).Weight.SemiBold.Color(FPalette.HeaderText).Done
         .Align.HorizontalLeading.Align.VerticalCenter.Done
         .Theme.Ignore.Done
         .Align.Client.Margins(10, 0, 4, 0);

      LRowBox.Children([LBtnDn, LBtnUp, LBtnVis, LLbl]);
      LListBox.Child(LRowBox);
      End;
   If LScroll.Parent <> Nil Then
      Begin
      LListBox.ForceAlign;
      LScroll.ForceAlign;
      End;
   End;

LRebuild();

Dialogs.PopUp('PopNeoTableCols')
   .Presentation
      .AppBar(False)
      .Radius(16)
      .ScreenMargins(20)
      .Center
      .Fade
      .DimmerFade
      .DimmerColor(NeoTheme.Colors.Overlay, 1)
      .Done
   .Height(Min(460, 76 + LSch.Columns.Count * 48))
   .Margins(14)
   .Children([LTit, LScroll])
   .Show;
End;

Function TNeoDataTable.OnRowClick(Const aEvent : TNeoTableRowEvent) : TNeoDataTable;
Begin FOnRowClick := aEvent; Result := Self; End;

Function TNeoDataTable.OnCellClick(Const aEvent : TNeoTableCellEvent) : TNeoDataTable;
Begin FOnCellClick := aEvent; Result := Self; End;

Function TNeoDataTable.OnCellStyle(Const aEvent : TNeoTableCellStyleEvent) : TNeoDataTable;
Begin FOnCellStyle := aEvent; DropGridImage; InvalidateControl; Result := Self; End;

Function TNeoDataTable.OnCellTooltip(Const aEvent : TNeoTableTooltipEvent) : TNeoDataTable;
Begin FOnCellTooltip := aEvent; Result := Self; End;

Function TNeoDataTable.OnActionClick(Const aEvent : TNeoTableActionClickEvent) : TNeoDataTable;
Begin FOnActionClick := aEvent; Result := Self; End;

Function TNeoDataTable.OnToggle(Const aEvent : TNeoTableToggleEvent) : TNeoDataTable;
Begin FOnToggle := aEvent; Result := Self; End;

Function TNeoDataTable.OnCellEdit(Const aEvent : TNeoTableCellEditEvent) : TNeoDataTable;
Begin FOnCellEdit := aEvent; Result := Self; End;

Function TNeoDataTable.OnSummary(Const aEvent : TNeoTableSummaryEvent) : TNeoDataTable;
Begin FOnSummary := aEvent; FEngine.InvalidateSummaries; DropGridImage; InvalidateControl; Result := Self; End;

Function TNeoDataTable.ExportToPdf(Const aFilePath, aTitle : String; Const aLandscape : Boolean) : String;
Var
   LRep    : TNeoReport;
   LSch    : TNeoTableSchema;
   LCols   : TList<TNeoTableColumn>;
   LCol    : TNeoTableColumn;
   I, J    : Integer;
   LItem   : TNeoTableFlatItem;
   LCells  : TArray<String>;
   LAlign  : TNeoReportTextAlign;
Begin
Result := '';
LSch   := FEngine.DefaultSchema;
If LSch = Nil Then
   Exit;

LCols := TList<TNeoTableColumn>.Create;
LRep  := Report.Create;
Try
   For I := 0 To LSch.Columns.Count - 1 Do
      If LSch.Columns[I].Visible Then
         LCols.Add(LSch.Columns[I]);

   LRep.Page.A4.UnitMm.Margins(12);
   If aLandscape Then
      LRep.Page.Landscape
   Else
      LRep.Page.Portrait;
   LRep.Meta.Title(aTitle).Done;

   LRep.PageHeader(Procedure(Const aBand : TNeoReportBand)
      Begin
      aBand.AddText(aTitle).Font.Size(14).Bold.Color($FF0F172A).Done;
      aBand.AddText('Gerado em {{DateTime}}').Font.Size(8.5).Color($FF64748B).Done;
      aBand.AddDivider($FFCBD5E1, 0.75);
      End);

   LRep.PageFooter(Procedure(Const aBand : TNeoReportBand)
      Begin
      aBand.AddDivider($FFE2E8F0, 0.5);
      aBand.AddText('Página {{Page}} de {{TotalPages}}').AlignText.Right.Font.Size(8.0).Color($FF64748B).Done;
      End);

   LRep.Detail(Procedure(Const aBand : TNeoReportBand)
      Var
         LTbl : TNeoReportTableElement;
         K, M : Integer;
      Begin
      LTbl := aBand.AddTable.TableBorder.Horizontal.RepeatHeader(True).FontSize(8.5);
      For K := 0 To LCols.Count - 1 Do
         Begin
         LCol := LCols[K];
         Case LCol.Align Of
            TNeoTableAlign.Center:   LTbl.Column(LCol.Caption, LCol.Field).Weight(Max(1.0, LCol.Width / 80.0)).Align.Center.Done;
            TNeoTableAlign.Trailing: LTbl.Column(LCol.Caption, LCol.Field).Weight(Max(1.0, LCol.Width / 80.0)).Align.Right.Done;
         Else
            LTbl.Column(LCol.Caption, LCol.Field).Weight(Max(1.0, LCol.Width / 80.0)).Align.Left.Done;
            End;
         End;
      For K := 0 To FEngine.Flat.Count - 1 Do
         Begin
         LItem := FEngine.Flat[K];
         If LItem.Row <> Nil Then
            Begin
            SetLength(LCells, LCols.Count);
            For M := 0 To LCols.Count - 1 Do
               LCells[M] := FormatTableCellText(LItem.Row, LCols[M]);
            LTbl.AddRow(LCells);
            End;
         End;
      End);

   Result := LRep.SaveToFile(aFilePath);
Finally
   LRep.Free;
   LCols.Free;
   End;
End;

Function TNeoDataTable.SharePdf(Const aTitle : String; Const aLandscape : Boolean) : String;
Var
   LPath : String;
Begin
LPath := TPath.Combine(TPath.GetTempPath, 'DataTable_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.pdf');
Result := ExportToPdf(LPath, aTitle, aLandscape);
If Result <> '' Then
   TNeoReportBuild.SharePdfFile(Result, aTitle);
End;

End.
