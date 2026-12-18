{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Motor de dados do TNeoDataTable:
  - Flatten recursivo da árvore (TreeGrid multi-nível)
  - Filtragem textual rápida
  - Ordenação por coluna (por Schema)
  - Cálculo de totalizadores (Sum, Count, Avg, Min, Max, Custom)
  - Busca binária O(log N) e resolução de Sticky-Push entre Schemas dinâmicos
*******************************************************************************}
Unit NeoUI.DataTable.Engine;

Interface

Uses
   System.SysUtils,
   System.Math,
   System.Variants,
   System.JSON,
   System.Generics.Collections,
   System.Generics.Defaults,
   Data.DB,
   NeoUI.Interfaces,
   NeoUI.DataTable.Types;

Type
   TNeoTableEngine = Class
   Private
      FSchemas      : TObjectDictionary<String, TNeoTableSchema>;
      FDefaultSchema: String;
      FSections     : TObjectList<TNeoTableSection>;
      FFlat         : TList<TNeoTableFlatItem>;
      FTotalHeight  : Single;
      FFilterText   : String;
      Function  RowMatchesFilter(aRow : TNeoTableRow; Const aLowerFilter : String) : Boolean;
      Function  SubtreeMatchesFilter(aRow : TNeoTableRow; Const aLowerFilter : String) : Boolean;
      Procedure SortRowList(aRows : TObjectList<TNeoTableRow>; aSchema : TNeoTableSchema);
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Procedure   ClearData;
      Procedure   ClearAll;
      Function    GetOrCreateSchema(Const aSchemaId : String) : TNeoTableSchema;
      Function    FindSchema(Const aSchemaId : String) : TNeoTableSchema;
      Function    DefaultSchema : TNeoTableSchema;
      Function    AddSection(Const aSchemaId, aTitle : String; Const aSubTitle : String = '') : TNeoTableSection;
      Function    EnsureDefaultSection : TNeoTableSection;
      Function    SchemaHeaderHeight(aSchema : TNeoTableSchema; aBaseHeaderHeight : Single) : Single;
      Procedure   RebuildFlat(aRowHeight, aSectionBannerHeight, aBaseHeaderHeight : Single);
      Function    FindFirstVisibleIndex(aScrollY : Single) : Integer;
      Procedure   ResolveStickyHeader(aScrollY, aBaseHeaderHeight : Single;
         Out aActiveSectionIdx : Integer; Out aActiveSchema : TNeoTableSchema;
         Out aPushOffsetY : Single);
      Function    ComputeSummaryText(aSchema : TNeoTableSchema; aSectionIdx : Integer;
         aCol : TNeoTableColumn; Const aCustomFn : TNeoTableSummaryEvent) : String;
      Procedure   InvalidateSummaries;
      Function    ToggleSort(aSchema : TNeoTableSchema; Const aField : String) : TNeoTableSortDir;
      Function    MoveColumn(aSchema : TNeoTableSchema; Const aField : String; aNewIndex : Integer) : Boolean;
      Function    SetColumnVisible(aSchema : TNeoTableSchema; Const aField : String; aVisible : Boolean) : Boolean;
      Procedure   LoadFromJson(Const aJsonText, aIdField, aSchemaId, aSectionTitle : String);
      Procedure   LoadFromDataSet(aDataSet : TDataSet; Const aIdField, aSchemaId, aSectionTitle : String);
      Property    Schemas : TObjectDictionary<String, TNeoTableSchema> Read FSchemas;
      Property    Sections : TObjectList<TNeoTableSection> Read FSections;
      Property    Flat : TList<TNeoTableFlatItem> Read FFlat;
      Property    TotalHeight : Single Read FTotalHeight;
      Property    FilterText : String Read FFilterText Write FFilterText;
      Property    DefaultSchemaId : String Read FDefaultSchema Write FDefaultSchema;
   End;

Function FormatTableCellText(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn) : String;

Implementation

Uses
   System.DateUtils,
   NeoUI.I18n;

Function FormatMoneyBr(Const aVal : Double) : String;
Var
   LFS : TFormatSettings;
Begin
LFS := NeoLang.FormatSettings;
Result := 'R$ ' + FormatFloat('#,##0.00', aVal, LFS);
End;

Function FormatNumberBr(Const aVal : Double; Const aFmt : String) : String;
Var
   LFS : TFormatSettings;
Begin
LFS := NeoLang.FormatSettings;
If Trim(aFmt) <> '' Then
   Result := FormatFloat(aFmt, aVal, LFS)
Else If SameValue(Frac(aVal), 0, 0.00001) Then
   Result := FormatFloat('#,##0', aVal, LFS)
Else
   Result := FormatFloat('#,##0.00', aVal, LFS);
End;

Function FormatTableCellText(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn) : String;
Var
   LV   : Variant;
   LDt  : TDateTime;
   LFmt : String;
Begin
If (aRow = Nil) Or (aCol = Nil) Then
   Exit('');
LV := aRow.GetValue(aCol.ColIndex);
If VarIsNull(LV) Or VarIsEmpty(LV) Then
   Exit('');

Case aCol.Kind Of
   TNeoTableCellKind.Currency:
      Result := FormatMoneyBr(aRow.GetFloat(aCol.ColIndex));
   TNeoTableCellKind.Number:
      Result := FormatNumberBr(aRow.GetFloat(aCol.ColIndex), aCol.DisplayFormat);
   TNeoTableCellKind.Percent:
      Result := FormatNumberBr(aRow.GetFloat(aCol.ColIndex), '0.##') + '%';
   TNeoTableCellKind.Date:
      Begin
      If VarType(LV) = varDate Then
         Begin
         LDt := TDateTime(LV);
         LFmt := aCol.DisplayFormat;
         If LFmt = '' Then
            LFmt := 'dd/mm/yyyy';
         Result := FormatDateTime(LFmt, LDt);
         End
      Else
         Result := VarToStr(LV);
      End;
   TNeoTableCellKind.DateTime:
      Begin
      If VarType(LV) = varDate Then
         Begin
         LDt := TDateTime(LV);
         LFmt := aCol.DisplayFormat;
         If LFmt = '' Then
            LFmt := 'dd/mm/yyyy hh:nn';
         Result := FormatDateTime(LFmt, LDt);
         End
      Else
         Result := VarToStr(LV);
      End;
Else
   Result := VarToStr(LV);
   End;
End;

{ TNeoTableEngine }

Constructor TNeoTableEngine.Create;
Begin
Inherited Create;
FSchemas       := TObjectDictionary<String, TNeoTableSchema>.Create([doOwnsValues]);
FSections      := TObjectList<TNeoTableSection>.Create(True);
FFlat          := TList<TNeoTableFlatItem>.Create;
FDefaultSchema := 'default';
FTotalHeight   := 0;
FFilterText    := '';
End;

Destructor TNeoTableEngine.Destroy;
Begin
FFlat.Free;
FSections.Free;
FSchemas.Free;
Inherited Destroy;
End;

Procedure TNeoTableEngine.ClearData;
Begin
FSections.Clear;
FFlat.Clear;
FTotalHeight := 0;
End;

Procedure TNeoTableEngine.ClearAll;
Begin
ClearData;
FSchemas.Clear;
FDefaultSchema := 'default';
End;

Function TNeoTableEngine.GetOrCreateSchema(Const aSchemaId : String) : TNeoTableSchema;
Var
   LKey : String;
Begin
LKey := LowerCase(Trim(aSchemaId));
If LKey = '' Then
   LKey := 'default';
If Not FSchemas.TryGetValue(LKey, Result) Then
   Begin
   Result := TNeoTableSchema.Create(LKey);
   FSchemas.Add(LKey, Result);
   If FSchemas.Count = 1 Then
      FDefaultSchema := LKey;
   End;
End;

Function TNeoTableEngine.FindSchema(Const aSchemaId : String) : TNeoTableSchema;
Var
   LKey : String;
Begin
LKey := LowerCase(Trim(aSchemaId));
If LKey = '' Then
   LKey := FDefaultSchema;
If Not FSchemas.TryGetValue(LKey, Result) Then
   Result := Nil;
End;

Function TNeoTableEngine.DefaultSchema : TNeoTableSchema;
Begin
Result := GetOrCreateSchema(FDefaultSchema);
End;

Function TNeoTableEngine.AddSection(Const aSchemaId, aTitle, aSubTitle : String) : TNeoTableSection;
Var
   LSchemaId : String;
Begin
LSchemaId := LowerCase(Trim(aSchemaId));
If LSchemaId = '' Then
   LSchemaId := FDefaultSchema;
GetOrCreateSchema(LSchemaId);
Result := TNeoTableSection.Create('sec_' + IntToStr(FSections.Count), LSchemaId, aTitle);
Result.SubTitle := aSubTitle;
FSections.Add(Result);
End;

Function TNeoTableEngine.EnsureDefaultSection : TNeoTableSection;
Begin
If FSections.Count > 0 Then
   Exit(FSections[FSections.Count - 1]);
Result := AddSection(FDefaultSchema, '');
Result.ShowTitleBar := False;
End;

Function TNeoTableEngine.SchemaHeaderHeight(aSchema : TNeoTableSchema; aBaseHeaderHeight : Single) : Single;
Begin
If (aSchema <> Nil) And aSchema.HasGroups Then
   Result := aBaseHeaderHeight + Round(aBaseHeaderHeight * 0.72)
Else
   Result := aBaseHeaderHeight;
End;

Function TNeoTableEngine.RowMatchesFilter(aRow : TNeoTableRow; Const aLowerFilter : String) : Boolean;
Var
   I : Integer;
Begin
If aLowerFilter = '' Then
   Exit(True);
For I := 0 To High(aRow.Values) Do
   If Pos(aLowerFilter, LowerCase(aRow.GetStr(I))) > 0 Then
      Exit(True);
If (aRow.SubTitle <> '') And (Pos(aLowerFilter, LowerCase(aRow.SubTitle)) > 0) Then
   Exit(True);
Result := False;
End;

Function TNeoTableEngine.SubtreeMatchesFilter(aRow : TNeoTableRow; Const aLowerFilter : String) : Boolean;
Var
   LChild : TNeoTableRow;
Begin
If RowMatchesFilter(aRow, aLowerFilter) Then
   Exit(True);
For LChild In aRow.Children Do
   If SubtreeMatchesFilter(LChild, aLowerFilter) Then
      Exit(True);
Result := False;
End;

Procedure TNeoTableEngine.SortRowList(aRows : TObjectList<TNeoTableRow>; aSchema : TNeoTableSchema);
Var
   LColIdx : Integer;
   LCol    : TNeoTableColumn;
   LIsNum  : Boolean;
   LDir    : Integer;
   LRow    : TNeoTableRow;
Begin
If (aRows = Nil) Or (aRows.Count <= 1) Or (aSchema = Nil) Then
   Exit;
If (aSchema.SortField = '') Or (aSchema.SortDir = TNeoTableSortDir.None) Then
   Exit;
LColIdx := aSchema.IndexOfField(aSchema.SortField);
If LColIdx < 0 Then
   Exit;
LCol := aSchema.Columns[LColIdx];
LIsNum := LCol.Kind In [TNeoTableCellKind.Number, TNeoTableCellKind.Currency,
   TNeoTableCellKind.Percent, TNeoTableCellKind.Progress, TNeoTableCellKind.Rating];
If aSchema.SortDir = TNeoTableSortDir.Asc Then
   LDir := 1
Else
   LDir := -1;

aRows.Sort(TComparer<TNeoTableRow>.Construct(
   Function(Const L, R : TNeoTableRow) : Integer
   Var
      LA, LB : Double;
   Begin
   If LIsNum Then
      Begin
      LA := L.GetFloat(LColIdx);
      LB := R.GetFloat(LColIdx);
      If LA < LB Then
         Result := -1
      Else If LA > LB Then
         Result := 1
      Else
         Result := 0;
      End
   Else
      Result := AnsiCompareText(L.GetStr(LColIdx), R.GetStr(LColIdx));
   Result := Result * LDir;
   End));

For LRow In aRows Do
   If LRow.HasChildren Then
      SortRowList(LRow.Children, aSchema);
End;

Procedure TNeoTableEngine.RebuildFlat(aRowHeight, aSectionBannerHeight, aBaseHeaderHeight : Single);
Var
   LSecIdx   : Integer;
   LSec      : TNeoTableSection;
   LSchema   : TNeoTableSchema;
   LY        : Single;
   LLower    : String;
   LRowOrder : Integer;
   LHeaderH  : Single;

   Procedure AppendRowTree(aRow : TNeoTableRow; aLevel : Integer);
   Var
      LItem  : TNeoTableFlatItem;
      LChild : TNeoTableRow;
   Begin
   If (LLower <> '') And (Not SubtreeMatchesFilter(aRow, LLower)) Then
      Exit;
   aRow.Level := aLevel;
   aRow.SectionIndex := LSecIdx;

   LItem := Default(TNeoTableFlatItem);
   LItem.IsSectionBanner := False;
   LItem.IsSchemaHeader  := False;
   LItem.SectionIndex    := LSecIdx;
   LItem.SchemaId        := LSec.SchemaId;
   LItem.Row             := aRow;
   LItem.RowOrderInSec   := LRowOrder;
   LItem.TopY            := LY;
   LItem.Height          := aRowHeight;
   FFlat.Add(LItem);
   LY := LY + aRowHeight;
   Inc(LRowOrder);

   If aRow.Expanded Or (LLower <> '') Then
      For LChild In aRow.Children Do
         AppendRowTree(LChild, aLevel + 1);
   End;

Var
   LBanner : TNeoTableFlatItem;
   LHdr    : TNeoTableFlatItem;
   LRoot   : TNeoTableRow;
Begin
FFlat.Clear;
For LSchema In FSchemas.Values Do
   LSchema.ComputeLayout;

LLower := LowerCase(Trim(FFilterText));
LY := 0;

For LSecIdx := 0 To FSections.Count - 1 Do
   Begin
   LSec := FSections[LSecIdx];
   LSchema := FindSchema(LSec.SchemaId);
   If LSchema = Nil Then
      LSchema := DefaultSchema;

   LSec.StartY := LY;
   LHeaderH := SchemaHeaderHeight(LSchema, aBaseHeaderHeight);

   If LSecIdx = 0 Then
      Begin
      { Na seção 0, o cabeçalho fica alinhado em Y=0 com o Sticky Header (sem duplicação);
        o banner opcional aparece logo abaixo dele e rola suavemente para cima no scroll. }
      LSec.HeaderY := LY;
      LHdr := Default(TNeoTableFlatItem);
      LHdr.IsSchemaHeader := True;
      LHdr.SectionIndex   := LSecIdx;
      LHdr.SchemaId       := LSec.SchemaId;
      LHdr.TopY           := LY;
      LHdr.Height         := LHeaderH;
      FFlat.Add(LHdr);
      LY := LY + LHeaderH;

      If LSec.ShowTitleBar And (Trim(LSec.Title) <> '') Then
         Begin
         LBanner := Default(TNeoTableFlatItem);
         LBanner.IsSectionBanner := True;
         LBanner.SectionIndex    := LSecIdx;
         LBanner.SchemaId        := LSec.SchemaId;
         LBanner.TopY            := LY;
         LBanner.Height          := aSectionBannerHeight;
         FFlat.Add(LBanner);
         LY := LY + aSectionBannerHeight;
         End;
      End
   Else
      Begin
      { Nas seções seguintes: Banner acima e Cabeçalho logo abaixo para Sticky-Push! }
      If LSec.ShowTitleBar And (Trim(LSec.Title) <> '') Then
         Begin
         LBanner := Default(TNeoTableFlatItem);
         LBanner.IsSectionBanner := True;
         LBanner.SectionIndex    := LSecIdx;
         LBanner.SchemaId        := LSec.SchemaId;
         LBanner.TopY            := LY;
         LBanner.Height          := aSectionBannerHeight;
         FFlat.Add(LBanner);
         LY := LY + aSectionBannerHeight;
         End;

      LSec.HeaderY := LY;
      LHdr := Default(TNeoTableFlatItem);
      LHdr.IsSchemaHeader := True;
      LHdr.SectionIndex   := LSecIdx;
      LHdr.SchemaId       := LSec.SchemaId;
      LHdr.TopY           := LY;
      LHdr.Height         := LHeaderH;
      FFlat.Add(LHdr);
      LY := LY + LHeaderH;
      End;

   { Ordena se houver ordenação ativa neste Schema }
   If (LSchema.SortField <> '') And (LSchema.SortDir <> TNeoTableSortDir.None) Then
      SortRowList(LSec.Roots, LSchema);

   LRowOrder := 0;
   For LRoot In LSec.Roots Do
      AppendRowTree(LRoot, 0);

   LSec.EndY := LY;
   End;

FTotalHeight := LY;
End;

Function TNeoTableEngine.FindFirstVisibleIndex(aScrollY : Single) : Integer;
Var
   LLow, LHigh, LMid : Integer;
   LItem             : TNeoTableFlatItem;
Begin
If FFlat.Count = 0 Then
   Exit(-1);
LLow := 0;
LHigh := FFlat.Count - 1;
Result := 0;
While LLow <= LHigh Do
   Begin
   LMid := (LLow + LHigh) Div 2;
   LItem := FFlat[LMid];
   If LItem.TopY + LItem.Height < aScrollY Then
      LLow := LMid + 1
   Else
      Begin
      Result := LMid;
      LHigh := LMid - 1;
      End;
   End;
End;

Procedure TNeoTableEngine.ResolveStickyHeader(aScrollY, aBaseHeaderHeight : Single;
   Out aActiveSectionIdx : Integer; Out aActiveSchema : TNeoTableSchema;
   Out aPushOffsetY : Single);
Var
   I          : Integer;
   LSec       : TNeoTableSection;
   LNextSec   : TNeoTableSection;
   LActiveH   : Single;
   LDist      : Single;
Begin
aActiveSectionIdx := -1;
aActiveSchema     := DefaultSchema;
aPushOffsetY      := 0;

If FSections.Count = 0 Then
   Exit;

aActiveSectionIdx := 0;
For I := 0 To FSections.Count - 1 Do
   Begin
   LSec := FSections[I];
   If aScrollY >= LSec.HeaderY Then
      aActiveSectionIdx := I
   Else
      Break;
   End;

LSec := FSections[aActiveSectionIdx];
aActiveSchema := FindSchema(LSec.SchemaId);
If aActiveSchema = Nil Then
   aActiveSchema := DefaultSchema;

{ Sticky-Push suave: quando o cabeçalho da próxima seção se aproxima do topo }
If aActiveSectionIdx + 1 < FSections.Count Then
   Begin
   LNextSec := FSections[aActiveSectionIdx + 1];
   LActiveH := SchemaHeaderHeight(aActiveSchema, aBaseHeaderHeight);
   LDist := LNextSec.HeaderY - aScrollY;
   If (LDist > 0) And (LDist < LActiveH) Then
      aPushOffsetY := LDist - LActiveH;
   End;
End;

Procedure TNeoTableEngine.InvalidateSummaries;
Var
   LSchema : TNeoTableSchema;
   LCol    : TNeoTableColumn;
Begin
For LSchema In FSchemas.Values Do
   For LCol In LSchema.Columns Do
      LCol.SummaryValid := False;
End;

Function TNeoTableEngine.ComputeSummaryText(aSchema : TNeoTableSchema; aSectionIdx : Integer;
   aCol : TNeoTableColumn; Const aCustomFn : TNeoTableSummaryEvent) : String;
Var
   LCount : Integer;
   LSum   : Double;
   LMin   : Double;
   LMax   : Double;
   LHas   : Boolean;
   LSec   : TNeoTableSection;

   Procedure Walk(aRow : TNeoTableRow);
   Var
      LV     : Double;
      LChild : TNeoTableRow;
   Begin
   Inc(LCount);
   LV := aRow.GetFloat(aCol.ColIndex);
   LSum := LSum + LV;
   If Not LHas Then
      Begin
      LMin := LV;
      LMax := LV;
      LHas := True;
      End
   Else
      Begin
      If LV < LMin Then LMin := LV;
      If LV > LMax Then LMax := LV;
      End;
   For LChild In aRow.Children Do
      Walk(LChild);
   End;

Var
   LRoot : TNeoTableRow;
Begin
Result := '';
If (aSchema = Nil) Or (aCol = Nil) Or (aCol.SummaryKind = TNeoTableSummaryKind.None) Then
   Exit;

If aCol.SummaryKind = TNeoTableSummaryKind.Custom Then
   Begin
   If Assigned(aCustomFn) Then
      Result := aCustomFn(aSchema, aCol);
   Exit;
   End;

LCount := 0;
LSum   := 0;
LMin   := 0;
LMax   := 0;
LHas   := False;

If (aSectionIdx >= 0) And (aSectionIdx < FSections.Count) Then
   Begin
   LSec := FSections[aSectionIdx];
   For LRoot In LSec.Roots Do
      Walk(LRoot);
   End;

Case aCol.SummaryKind Of
   TNeoTableSummaryKind.Count:
      Result := FormatNumberBr(LCount, '#,##0');
   TNeoTableSummaryKind.Sum:
      If aCol.Kind = TNeoTableCellKind.Currency Then
         Result := FormatMoneyBr(LSum)
      Else
         Result := FormatNumberBr(LSum, aCol.SummaryFormat);
   TNeoTableSummaryKind.Avg:
      If LCount > 0 Then
         Begin
         If aCol.Kind = TNeoTableCellKind.Currency Then
            Result := FormatMoneyBr(LSum / LCount)
         Else
            Result := FormatNumberBr(LSum / LCount, aCol.SummaryFormat);
         End;
   TNeoTableSummaryKind.Min:
      If LHas Then
         Begin
         If aCol.Kind = TNeoTableCellKind.Currency Then
            Result := FormatMoneyBr(LMin)
         Else
            Result := FormatNumberBr(LMin, aCol.SummaryFormat);
         End;
   TNeoTableSummaryKind.Max:
      If LHas Then
         Begin
         If aCol.Kind = TNeoTableCellKind.Currency Then
            Result := FormatMoneyBr(LMax)
         Else
            Result := FormatNumberBr(LMax, aCol.SummaryFormat);
         End;
   End;
End;

Function TNeoTableEngine.ToggleSort(aSchema : TNeoTableSchema; Const aField : String) : TNeoTableSortDir;
Begin
If aSchema = Nil Then
   Exit(TNeoTableSortDir.None);
If SameText(aSchema.SortField, aField) Then
   Begin
   Case aSchema.SortDir Of
      TNeoTableSortDir.None: aSchema.SortDir := TNeoTableSortDir.Asc;
      TNeoTableSortDir.Asc:  aSchema.SortDir := TNeoTableSortDir.Desc;
      TNeoTableSortDir.Desc:
         Begin
         aSchema.SortDir   := TNeoTableSortDir.None;
         aSchema.SortField := '';
         End;
      End;
   End
Else
   Begin
   aSchema.SortField := aField;
   aSchema.SortDir   := TNeoTableSortDir.Asc;
   End;
Result := aSchema.SortDir;
End;

Function TNeoTableEngine.MoveColumn(aSchema : TNeoTableSchema; Const aField : String;
   aNewIndex : Integer) : Boolean;
Var
   LOldIdx : Integer;
   LTarget : Integer;
Begin
Result := False;
If aSchema = Nil Then
   Exit;
LOldIdx := aSchema.IndexOfField(aField);
If LOldIdx < 0 Then
   Exit;
LTarget := EnsureRange(aNewIndex, 0, aSchema.Columns.Count - 1);
If LOldIdx = LTarget Then
   Exit(True);
aSchema.Columns.Move(LOldIdx, LTarget);
aSchema.ComputeLayout;
Result := True;
End;

Function TNeoTableEngine.SetColumnVisible(aSchema : TNeoTableSchema; Const aField : String;
   aVisible : Boolean) : Boolean;
Var
   LCol : TNeoTableColumn;
Begin
Result := False;
If aSchema = Nil Then
   Exit;
LCol := aSchema.FindColumn(aField);
If LCol = Nil Then
   Exit;
LCol.Visible := aVisible;
aSchema.ComputeLayout;
Result := True;
End;

Procedure TNeoTableEngine.LoadFromJson(Const aJsonText, aIdField, aSchemaId, aSectionTitle : String);
Var
   LRoot   : TJSONValue;
   LArr    : TJSONArray;
   LSchema : TNeoTableSchema;
   LSec    : TNeoTableSection;

   Function JsonValToVariant(aVal : TJSONValue) : Variant;
   Begin
   If (aVal = Nil) Or (aVal Is TJSONNull) Then
      Exit(Null);
   If aVal Is TJSONBool Then
      Exit(TJSONBool(aVal).AsBoolean);
   If aVal Is TJSONNumber Then
      Exit(TJSONNumber(aVal).AsDouble);
   Result := aVal.Value;
   End;

   Procedure AddJsonObjectRow(aObj : TJSONObject; aParent : TNeoTableRow; aLevel : Integer);
   Var
      LVals    : TArray<Variant>;
      I        : Integer;
      LId      : String;
      LNode    : TJSONValue;
      LRow     : TNeoTableRow;
      LChilds  : TJSONArray;
      J        : Integer;
   Begin
   If aObj = Nil Then
      Exit;
   SetLength(LVals, LSchema.Columns.Count);
   For I := 0 To LSchema.Columns.Count - 1 Do
      LVals[I] := JsonValToVariant(aObj.GetValue(LSchema.Columns[I].Field));

   LId := '';
   If Trim(aIdField) <> '' Then
      Begin
      LNode := aObj.GetValue(aIdField);
      If (LNode <> Nil) And Not (LNode Is TJSONNull) Then
         LId := Trim(LNode.Value);
      End;
   If LId = '' Then
      LId := 'row_' + IntToStr(LSec.Roots.Count + 1);

   LRow := TNeoTableRow.Create(LId, LVals);
   LRow.Level  := aLevel;
   LRow.Parent := aParent;
   If aParent <> Nil Then
      aParent.Children.Add(LRow)
   Else
      LSec.Roots.Add(LRow);

   LNode := aObj.GetValue('children');
   If LNode Is TJSONArray Then
      Begin
      LChilds := TJSONArray(LNode);
      For J := 0 To LChilds.Count - 1 Do
         If LChilds.Items[J] Is TJSONObject Then
            AddJsonObjectRow(TJSONObject(LChilds.Items[J]), LRow, aLevel + 1);
      End;
   End;

Var
   I     : Integer;
   LNode : TJSONValue;
Begin
If Trim(aJsonText) = '' Then
   Exit;
LRoot := TJSONObject.ParseJSONValue(aJsonText);
If LRoot = Nil Then
   Exit;
Try
   LArr := Nil;
   If LRoot Is TJSONArray Then
      LArr := TJSONArray(LRoot)
   Else If LRoot Is TJSONObject Then
      Begin
      LNode := TJSONObject(LRoot).GetValue('items');
      If LNode Is TJSONArray Then
         LArr := TJSONArray(LNode);
      End;
   If LArr = Nil Then
      Exit;

   LSchema := FindSchema(aSchemaId);
   If LSchema = Nil Then
      LSchema := DefaultSchema;

   If Trim(aSectionTitle) <> '' Then
      LSec := AddSection(LSchema.Id, aSectionTitle)
   Else If FSections.Count = 0 Then
      Begin
      LSec := AddSection(LSchema.Id, '');
      LSec.ShowTitleBar := False;
      End
   Else
      LSec := FSections[FSections.Count - 1];

   For I := 0 To LArr.Count - 1 Do
      If LArr.Items[I] Is TJSONObject Then
         AddJsonObjectRow(TJSONObject(LArr.Items[I]), Nil, 0);
Finally
   LRoot.Free;
   End;
End;

Procedure TNeoTableEngine.LoadFromDataSet(aDataSet : TDataSet; Const aIdField, aSchemaId, aSectionTitle : String);
Var
   LSchema : TNeoTableSchema;
   LSec    : TNeoTableSection;
   LFields : TArray<TField>;
   LIdFld  : TField;
   I       : Integer;
   LVals   : TArray<Variant>;
   LId     : String;
   LRow    : TNeoTableRow;
   LIdx    : Integer;
Begin
If (aDataSet = Nil) Or (Not aDataSet.Active) Then
   Exit;

LSchema := FindSchema(aSchemaId);
If LSchema = Nil Then
   LSchema := DefaultSchema;

If Trim(aSectionTitle) <> '' Then
   LSec := AddSection(LSchema.Id, aSectionTitle)
Else If FSections.Count = 0 Then
   Begin
   LSec := AddSection(LSchema.Id, '');
   LSec.ShowTitleBar := False;
   End
Else
   LSec := FSections[FSections.Count - 1];

SetLength(LFields, LSchema.Columns.Count);
For I := 0 To LSchema.Columns.Count - 1 Do
   LFields[I] := aDataSet.FindField(LSchema.Columns[I].Field);

LIdFld := Nil;
If Trim(aIdField) <> '' Then
   LIdFld := aDataSet.FindField(aIdField);

aDataSet.DisableControls;
Try
   LIdx := 0;
   aDataSet.First;
   While Not aDataSet.Eof Do
      Begin
      Inc(LIdx);
      SetLength(LVals, LSchema.Columns.Count);
      For I := 0 To LSchema.Columns.Count - 1 Do
         If (LFields[I] <> Nil) And (Not LFields[I].IsNull) Then
            LVals[I] := LFields[I].Value
         Else
            LVals[I] := Null;

      If (LIdFld <> Nil) And (Not LIdFld.IsNull) Then
         LId := Trim(LIdFld.AsString)
      Else
         LId := 'ds_' + IntToStr(LIdx);

      LRow := TNeoTableRow.Create(LId, LVals);
      LSec.Roots.Add(LRow);
      aDataSet.Next;
      End;
Finally
   aDataSet.EnableControls;
   End;
End;

End.
