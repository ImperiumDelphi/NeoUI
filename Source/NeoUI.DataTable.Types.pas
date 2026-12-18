{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Estruturas de dados do componente TNeoDataTable (Material 3 + TreeGrid +
  Banded Headers + Pinned Columns + Dynamic Schema Sections).
*******************************************************************************}
Unit NeoUI.DataTable.Types;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.UITypes,
   System.Variants,
   System.Generics.Collections,
   NeoUI.Interfaces;

Type
   TNeoTableColumn = Class;
   TNeoTableSchema = Class;
   TNeoTableRow    = Class;

   TNeoTableCellStyle = Record
      BgColor          : TAlphaColor;
      TextColor        : TAlphaColor;
      BadgeBgColor     : TAlphaColor;
      BadgeTextColor   : TAlphaColor;
      BadgeBorderColor : TAlphaColor;
      Bold             : Boolean;
      Italic           : Boolean;
      HasBg            : Boolean;
      HasTextColor     : Boolean;
      HasBadgeColors   : Boolean;
      Procedure Reset;
      Procedure SetBadge(Const aBg, aText : TAlphaColor; Const aBorder : TAlphaColor = 0);
      Procedure SetTextColor(Const aColor : TAlphaColor; Const aBold : Boolean = False);
      Procedure SetBg(Const aColor : TAlphaColor);
   End;

   TNeoTableTooltipLine = Record
      LabelText  : String;
      ValueText  : String;
      ValueColor : TAlphaColor;
   End;

   TNeoTableTooltipData = Record
      Title : String;
      Lines : TArray<TNeoTableTooltipLine>;
      Procedure Clear;
      Procedure AddLine(Const aLabel, aValue : String; Const aValueColor : TAlphaColor = 0);
      Function  IsEmpty : Boolean;
   End;

   TNeoTableActionItem = Record
      Id       : String;
      IconName : String;
      Color    : TAlphaColor;
      Tooltip  : String;
   End;

   TNeoTableColumn = Class
   Public
      Field         : String;
      Caption       : String;
      GroupName     : String;
      Width         : Single;
      MinWidth      : Single;
      Visible       : Boolean;
      Sortable      : Boolean;
      Editable      : Boolean;
      Kind          : TNeoTableCellKind;
      Align         : TNeoTableAlign;
      Pin           : TNeoTablePinSide;
      SummaryKind   : TNeoTableSummaryKind;
      SummaryFormat : String;
      DisplayFormat : String;
      Actions       : TArray<TNeoTableActionItem>;
      { Layout computado no Schema }
      ColIndex      : Integer;
      LayoutX       : Single;
      SummaryText    : String;
      SummaryValid  : Boolean;
      SummarySection : Integer;
      HeadSource    : String;
      HeadFontId    : Integer;
      HeadMaxW      : Integer;
      HeadShown     : String;
      HeadWidth     : Single;
      Constructor Create(Const aField, aCaption : String);
   End;

   TNeoTableBandSpan = Record
      Title    : String;
      StartX   : Single;
      Width    : Single;
      Pin      : TNeoTablePinSide;
   End;

   TNeoTableSchema = Class
   Public
      Id               : String;
      Columns          : TObjectList<TNeoTableColumn>;
      LeftCols         : TList<TNeoTableColumn>;
      CenterCols       : TList<TNeoTableColumn>;
      RightCols        : TList<TNeoTableColumn>;
      Bands            : TArray<TNeoTableBandSpan>;
      HasGroups        : Boolean;
      LeftPinnedWidth  : Single;
      CenterTotalWidth : Single;
      RightPinnedWidth : Single;
      ScrollX          : Single;
      SeenStamp        : Integer;
      SeenTop          : Single;
      SeenBottom       : Single;
      SortField        : String;
      SortDir          : TNeoTableSortDir;
      Constructor Create(Const aId : String);
      Destructor  Destroy; Override;
      Function    FindColumn(Const aField : String) : TNeoTableColumn;
      Function    IndexOfField(Const aField : String) : Integer;
      Procedure   ComputeLayout;
   End;

   TNeoTableTextSlot = Record
      Source     : String;
      FontId     : Integer;
      RawWidth   : Single;
      MaxW       : Integer;
      Shown      : String;
      ShownWidth : Single;
   End;

   TNeoTableRow = Class
   Public
      Id           : String;
      SectionIndex : Integer;
      Level        : Integer;
      Expanded     : Boolean;
      Selected     : Boolean;
      Checked      : Boolean;
      Values       : TArray<Variant>;
      TextSlots    : TArray<TNeoTableTextSlot>;
      SubTitle     : String;
      Tag          : NativeInt;
      Parent       : TNeoTableRow;
      Children     : TObjectList<TNeoTableRow>;
      Constructor Create(Const aId : String; Const aValues : TArray<Variant>);
      Destructor  Destroy; Override;
      Function    HasChildren : Boolean;
      Function    GetValue(Const aIndex : Integer) : Variant;
      Procedure   SetValue(Const aIndex : Integer; Const aValue : Variant);
      Function    GetStr(Const aIndex : Integer) : String;
      Function    GetFloat(Const aIndex : Integer) : Double;
      Function    GetBool(Const aIndex : Integer) : Boolean;
   End;

   TNeoTableSection = Class
   Public
      Id             : String;
      SchemaId       : String;
      Title          : String;
      SubTitle       : String;
      ShowTitleBar   : Boolean;
      Roots          : TObjectList<TNeoTableRow>;
      { Offsets computados no Flatten }
      StartY         : Single;
      HeaderY        : Single;
      EndY           : Single;
      Constructor Create(Const aId, aSchemaId, aTitle : String);
      Destructor  Destroy; Override;
   End;

   TNeoTableFlatItem = Record
      IsSectionBanner : Boolean;
      IsSchemaHeader  : Boolean;
      SectionIndex    : Integer;
      SchemaId        : String;
      Row             : TNeoTableRow;
      RowOrderInSec   : Integer;
      TopY            : Single;
      Height          : Single;
   End;

   TNeoTableCellStyleEvent   = Reference To Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Var aStyle : TNeoTableCellStyle);
   TNeoTableTooltipEvent     = Reference To Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Var aTooltip : TNeoTableTooltipData);
   TNeoTableRowEvent         = Reference To Procedure(Const aRow : TNeoTableRow);
   TNeoTableCellEvent        = Reference To Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn);
   TNeoTableActionClickEvent = Reference To Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Const aActionId : String);
   TNeoTableToggleEvent      = Reference To Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Const aNewValue : Boolean);
   TNeoTableCellEditEvent    = Reference To Procedure(Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn; Const aOldValue, aNewValue : Variant; Var aAccept : Boolean);
   TNeoTableSummaryEvent     = Reference To Function(Const aSchema : TNeoTableSchema; Const aCol : TNeoTableColumn) : String;

Implementation

{ TNeoTableCellStyle }

Procedure TNeoTableCellStyle.Reset;
Begin
BgColor          := 0;
TextColor        := 0;
BadgeBgColor     := 0;
BadgeTextColor   := 0;
BadgeBorderColor := 0;
Bold             := False;
Italic           := False;
HasBg            := False;
HasTextColor     := False;
HasBadgeColors   := False;
End;

Procedure TNeoTableCellStyle.SetBadge(Const aBg, aText : TAlphaColor; Const aBorder : TAlphaColor);
Begin
BadgeBgColor     := aBg;
BadgeTextColor   := aText;
BadgeBorderColor := aBorder;
HasBadgeColors   := True;
End;

Procedure TNeoTableCellStyle.SetTextColor(Const aColor : TAlphaColor; Const aBold : Boolean);
Begin
TextColor    := aColor;
Bold         := aBold;
HasTextColor := True;
End;

Procedure TNeoTableCellStyle.SetBg(Const aColor : TAlphaColor);
Begin
BgColor := aColor;
HasBg   := True;
End;

{ TNeoTableTooltipData }

Procedure TNeoTableTooltipData.Clear;
Begin
Title := '';
SetLength(Lines, 0);
End;

Procedure TNeoTableTooltipData.AddLine(Const aLabel, aValue : String; Const aValueColor : TAlphaColor);
Var
   LN : Integer;
Begin
LN := Length(Lines);
SetLength(Lines, LN + 1);
Lines[LN].LabelText  := aLabel;
Lines[LN].ValueText  := aValue;
Lines[LN].ValueColor := aValueColor;
End;

Function TNeoTableTooltipData.IsEmpty : Boolean;
Begin
Result := (Trim(Title) = '') And (Length(Lines) = 0);
End;

{ TNeoTableColumn }

Constructor TNeoTableColumn.Create(Const aField, aCaption : String);
Begin
Inherited Create;
Field         := Trim(aField);
Caption       := aCaption;
GroupName     := '';
Width         := 120;
MinWidth      := 48;
Visible       := True;
Sortable      := False;
Editable      := False;
Kind          := TNeoTableCellKind.Text;
Align         := TNeoTableAlign.Leading;
Pin           := TNeoTablePinSide.None;
SummaryKind   := TNeoTableSummaryKind.None;
SummaryFormat := '';
DisplayFormat := '';
ColIndex      := -1;
LayoutX       := 0;
End;

{ TNeoTableSchema }

Constructor TNeoTableSchema.Create(Const aId : String);
Begin
Inherited Create;
Id         := Trim(aId);
Columns    := TObjectList<TNeoTableColumn>.Create(True);
LeftCols   := TList<TNeoTableColumn>.Create;
CenterCols := TList<TNeoTableColumn>.Create;
RightCols  := TList<TNeoTableColumn>.Create;
ScrollX    := 0;
SortField  := '';
SortDir    := TNeoTableSortDir.None;
End;

Destructor TNeoTableSchema.Destroy;
Begin
RightCols.Free;
CenterCols.Free;
LeftCols.Free;
Columns.Free;
Inherited Destroy;
End;

Function TNeoTableSchema.FindColumn(Const aField : String) : TNeoTableColumn;
Var
   LCol : TNeoTableColumn;
Begin
Result := Nil;
For LCol In Columns Do
   If SameText(LCol.Field, aField) Then
      Exit(LCol);
End;

Function TNeoTableSchema.IndexOfField(Const aField : String) : Integer;
Var
   I : Integer;
Begin
Result := -1;
For I := 0 To Columns.Count - 1 Do
   If SameText(Columns[I].Field, aField) Then
      Exit(I);
End;

Procedure TNeoTableSchema.ComputeLayout;
Var
   I      : Integer;
   LCol   : TNeoTableColumn;
   LX     : Single;
   LList  : TList<TNeoTableBandSpan>;

   Procedure CollectBands(aCols : TList<TNeoTableColumn>; aPin : TNeoTablePinSide);
   Var
      J      : Integer;
      LC     : TNeoTableColumn;
      LSpan  : TNeoTableBandSpan;
      LOpen  : Boolean;
   Begin
   LOpen := False;
   LSpan := Default(TNeoTableBandSpan);
   For J := 0 To aCols.Count - 1 Do
      Begin
      LC := aCols[J];
      If LOpen And SameText(LSpan.Title, LC.GroupName) Then
         LSpan.Width := LSpan.Width + LC.Width
      Else
         Begin
         If LOpen Then
            LList.Add(LSpan);
         LSpan.Title  := LC.GroupName;
         LSpan.StartX := LC.LayoutX;
         LSpan.Width  := LC.Width;
         LSpan.Pin    := aPin;
         LOpen        := True;
         End;
      End;
   If LOpen Then
      LList.Add(LSpan);
   End;

Begin
LeftCols.Clear;
CenterCols.Clear;
RightCols.Clear;
HasGroups := False;

For I := 0 To Columns.Count - 1 Do
   Begin
   LCol := Columns[I];
   If LCol.ColIndex < 0 Then
      LCol.ColIndex := I;
   If Not LCol.Visible Then
      Continue;
   If Trim(LCol.GroupName) <> '' Then
      HasGroups := True;
   Case LCol.Pin Of
      TNeoTablePinSide.Left:  LeftCols.Add(LCol);
      TNeoTablePinSide.Right: RightCols.Add(LCol);
   Else
      CenterCols.Add(LCol);
      End;
   End;

LX := 0;
For LCol In LeftCols Do
   Begin
   LCol.LayoutX := LX;
   LX := LX + LCol.Width;
   End;
LeftPinnedWidth := LX;

LX := 0;
For LCol In CenterCols Do
   Begin
   LCol.LayoutX := LX;
   LX := LX + LCol.Width;
   End;
CenterTotalWidth := LX;

LX := 0;
For LCol In RightCols Do
   Begin
   LCol.LayoutX := LX;
   LX := LX + LCol.Width;
   End;
RightPinnedWidth := LX;

LList := TList<TNeoTableBandSpan>.Create;
Try
   If HasGroups Then
      Begin
      CollectBands(LeftCols, TNeoTablePinSide.Left);
      CollectBands(CenterCols, TNeoTablePinSide.None);
      CollectBands(RightCols, TNeoTablePinSide.Right);
      End;
   Bands := LList.ToArray;
Finally
   LList.Free;
   End;
End;

{ TNeoTableRow }

Constructor TNeoTableRow.Create(Const aId : String; Const aValues : TArray<Variant>);
Begin
Inherited Create;
Id           := aId;
SectionIndex := 0;
Level        := 0;
Expanded     := True;
Selected     := False;
Checked      := False;
Values       := Copy(aValues);
SubTitle     := '';
Tag          := 0;
Parent       := Nil;
Children     := TObjectList<TNeoTableRow>.Create(True);
End;

Destructor TNeoTableRow.Destroy;
Begin
Children.Free;
Inherited Destroy;
End;

Function TNeoTableRow.HasChildren : Boolean;
Begin
Result := (Children <> Nil) And (Children.Count > 0);
End;

Function TNeoTableRow.GetValue(Const aIndex : Integer) : Variant;
Begin
If (aIndex >= 0) And (aIndex < Length(Values)) Then
   Result := Values[aIndex]
Else
   Result := Null;
End;

Procedure TNeoTableRow.SetValue(Const aIndex : Integer; Const aValue : Variant);
Begin
If aIndex < 0 Then
   Exit;
If aIndex >= Length(Values) Then
   SetLength(Values, aIndex + 1);
Values[aIndex] := aValue;
End;

Function TNeoTableRow.GetStr(Const aIndex : Integer) : String;
Var
   LV : Variant;
Begin
LV := GetValue(aIndex);
If VarIsNull(LV) Or VarIsEmpty(LV) Then
   Result := ''
Else
   Result := VarToStr(LV);
End;

Function TNeoTableRow.GetFloat(Const aIndex : Integer) : Double;
Var
   LV : Variant;
   LS : String;
   LFS: TFormatSettings;
Begin
Result := 0;
LV := GetValue(aIndex);
If VarIsNull(LV) Or VarIsEmpty(LV) Then
   Exit;
If VarIsNumeric(LV) Then
   Exit(Double(LV));
LS := Trim(VarToStr(LV));
LS := StringReplace(LS, 'R$', '', [rfReplaceAll, rfIgnoreCase]);
LS := StringReplace(LS, '%', '', [rfReplaceAll]);
LS := Trim(LS);
If LS = '' Then
   Exit;
LFS := TFormatSettings.Invariant;
If (Pos(',', LS) > 0) And (Pos('.', LS) > 0) Then
   LS := StringReplace(StringReplace(LS, '.', '', [rfReplaceAll]), ',', '.', [rfReplaceAll])
Else
   LS := StringReplace(LS, ',', '.', [rfReplaceAll]);
If Not TryStrToFloat(LS, Result, LFS) Then
   Result := 0;
End;

Function TNeoTableRow.GetBool(Const aIndex : Integer) : Boolean;
Var
   LV : Variant;
   LS : String;
Begin
LV := GetValue(aIndex);
If VarIsNull(LV) Or VarIsEmpty(LV) Then
   Exit(False);
If VarType(LV) = varBoolean Then
   Exit(Boolean(LV));
If VarIsNumeric(LV) Then
   Exit(Integer(LV) <> 0);
LS := LowerCase(Trim(VarToStr(LV)));
Result := (LS = 'true') Or (LS = '1') Or (LS = 'sim') Or (LS = 's');
End;

{ TNeoTableSection }

Constructor TNeoTableSection.Create(Const aId, aSchemaId, aTitle : String);
Begin
Inherited Create;
Id           := aId;
SchemaId     := aSchemaId;
Title        := aTitle;
SubTitle     := '';
ShowTitleBar := Trim(aTitle) <> '';
Roots        := TObjectList<TNeoTableRow>.Create(True);
StartY       := 0;
HeaderY      := 0;
EndY         := 0;
End;

Destructor TNeoTableSection.Destroy;
Begin
Roots.Free;
Inherited Destroy;
End;

End.
