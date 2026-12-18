(*******************************************************************************
  NeoUI.Report.Data - Fontes de Dados, Variáveis, Formatadores e Agregadores
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Abstrai TDataSet, TJSONArray, TArray<T>/callbacks e modo livre em um contrato
  unificado INeoReportDataSource, além de resolver placeholders ({{Page}},
  {{TotalPages}}, {{DocPage}}, {{DocTotalPages}}, {{Date}}, {{Time}}, {{Row}},
  {{Field:nome}}, {{Sum:campo}}), formatadores BR/internacionais e agregadores.
*******************************************************************************)
Unit NeoUI.Report.Data;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Variants,
   System.JSON,
   System.Generics.Collections,
   Data.DB,
   NeoUI.Interfaces;

Type
   TNeoReportFieldGetter = Reference To Function(Const aRowIndex : Integer; Const aFieldName : String) : Variant;
   TNeoReportFormatFunc  = Reference To Function(Const aValue : Variant) : String;

   INeoReportDataSource = Interface
      ['{5B2C849A-0E18-4D90-9F42-5C8F3F7A9C11}']
      Function GetRecordCount : Integer;
      Function GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant;
      Function GetFieldString(Const aRowIndex : Integer; Const aFieldName : String) : String;
      Function GetFieldFloat(Const aRowIndex : Integer; Const aFieldName : String) : Double;
      Property RecordCount : Integer Read GetRecordCount;
   End;

   TNeoReportBaseDataSource = Class(TInterfacedObject, INeoReportDataSource)
   Public
      Function GetRecordCount : Integer; Virtual; Abstract;
      Function GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant; Virtual; Abstract;
      Function GetFieldString(Const aRowIndex : Integer; Const aFieldName : String) : String; Virtual;
      Function GetFieldFloat(Const aRowIndex : Integer; Const aFieldName : String) : Double; Virtual;
   End;

   TNeoReportDataSetSource = Class(TNeoReportBaseDataSource)
   Private
      FDataSet : TDataSet;
      FRows    : TList<TDictionary<String, Variant>>;
      Procedure SnapshotDataSet;
   Public
      Constructor Create(Const aDataSet : TDataSet);
      Destructor  Destroy; Override;
      Function GetRecordCount : Integer; Override;
      Function GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant; Override;
   End;

   TNeoReportJsonSource = Class(TNeoReportBaseDataSource)
   Private
      FArray     : TJSONArray;
      FOwnsArray : Boolean;
   Public
      Constructor Create(Const aJsonArray : TJSONArray; Const aOwnsArray : Boolean = False); Overload;
      Constructor Create(Const aJsonText : String); Overload;
      Destructor  Destroy; Override;
      Function GetRecordCount : Integer; Override;
      Function GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant; Override;
   End;

   TNeoReportCallbackSource = Class(TNeoReportBaseDataSource)
   Private
      FCount  : Integer;
      FGetter : TNeoReportFieldGetter;
   Public
      Constructor Create(Const aCount : Integer; Const aGetter : TNeoReportFieldGetter);
      Function GetRecordCount : Integer; Override;
      Function GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant; Override;
   End;

   TNeoReportMemorySource = Class(TNeoReportBaseDataSource)
   Private
      FRows : TList<TDictionary<String, Variant>>;
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Function AddRow(Const aPairs : Array Of String; Const aValues : Array Of Variant) : Integer;
      Function GetRecordCount : Integer; Override;
      Function GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant; Override;
   End;

   { Acumulador de agregações (Sum, Avg, Min, Max, Count) para grupos e relatório }
   TNeoReportAggregator = Class
   Private
      FCount : Integer;
      FSums  : TDictionary<String, Double>;
      FMins  : TDictionary<String, Double>;
      FMaxs  : TDictionary<String, Double>;
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Procedure Reset;
      Procedure Accumulate(Const aSource : INeoReportDataSource; Const aRowIndex : Integer;
         Const aFields : TArray<String>);
      Procedure AccumulateValue(Const aFieldName : String; Const aValue : Double);
      Procedure IncCount;
      Function  GetAgg(Const aKind : TNeoReportAggKind; Const aFieldName : String) : Double;
      Property  Count : Integer Read FCount;
   End;

   { Contexto de execução passado durante Passagem 1 e Passagem 2 }
   TNeoReportEvalContext = Record
      PageNumber      : Integer;
      TotalPages      : Integer;
      DocPageNumber   : Integer;
      DocTotalPages   : Integer;
      RowIndex        : Integer;
      GroupIndex      : Integer;
      GroupValue      : String;
      DataSource      : INeoReportDataSource;
      GroupAgg        : TNeoReportAggregator;
      ReportAgg       : TNeoReportAggregator;
      Variables       : TDictionary<String, String>;
      GeneratedAt     : TDateTime;
   End;

   TNeoReportFormatter = Class
   Public
      Class Function FormatValue(Const aValue : Variant; Const aKind : TNeoReportFormatKind;
         Const aMask : String = ''; Const aCustom : TNeoReportFormatFunc = Nil) : String; Static;
      Class Function FormatCpfCnpj(Const aDigits : String) : String; Static;
      Class Function FormatPhone(Const aDigits : String) : String; Static;
      Class Function ResolveTokens(Const aText : String; Const aCtx : TNeoReportEvalContext) : String; Static;
      Class Function VariantToFloat(Const aValue : Variant) : Double; Static;
   End;

Implementation

Uses
   System.DateUtils,
   System.Math,
   NeoUI.I18n;

Function OnlyDigits(Const aText : String) : String;
Var
   LCh : Char;
Begin
Result := '';
For LCh In aText Do
   If CharInSet(LCh, ['0'..'9']) Then
      Result := Result + LCh;
End;

{ TNeoReportBaseDataSource }

Function TNeoReportBaseDataSource.GetFieldString(Const aRowIndex : Integer; Const aFieldName : String) : String;
Var
   LV : Variant;
Begin
LV := GetFieldValue(aRowIndex, aFieldName);
If VarIsNull(LV) Or VarIsEmpty(LV) Then
   Result := ''
Else
   Result := VarToStr(LV);
End;

Function TNeoReportBaseDataSource.GetFieldFloat(Const aRowIndex : Integer; Const aFieldName : String) : Double;
Begin
Result := TNeoReportFormatter.VariantToFloat(GetFieldValue(aRowIndex, aFieldName));
End;

{ TNeoReportDataSetSource }

Constructor TNeoReportDataSetSource.Create(Const aDataSet : TDataSet);
Begin
Inherited Create;
FDataSet := aDataSet;
FRows    := TList<TDictionary<String, Variant>>.Create;
SnapshotDataSet;
End;

Destructor TNeoReportDataSetSource.Destroy;
Var
   I : Integer;
Begin
For I := 0 To FRows.Count - 1 Do
   FRows[I].Free;
FRows.Free;
Inherited Destroy;
End;

Procedure TNeoReportDataSetSource.SnapshotDataSet;
Var
   LBookmark : TBookmark;
   LRow      : TDictionary<String, Variant>;
   I         : Integer;
Begin
If (FDataSet = Nil) Or (Not FDataSet.Active) Then
   Exit;
FDataSet.DisableControls;
LBookmark := FDataSet.GetBookmark;
Try
   FDataSet.First;
   While Not FDataSet.Eof Do
      Begin
      LRow := TDictionary<String, Variant>.Create;
      For I := 0 To FDataSet.FieldCount - 1 Do
         LRow.AddOrSetValue(LowerCase(FDataSet.Fields[I].FieldName), FDataSet.Fields[I].Value);
      FRows.Add(LRow);
      FDataSet.Next;
      End;
Finally
   If (LBookmark <> Nil) And FDataSet.BookmarkValid(LBookmark) Then
      FDataSet.GotoBookmark(LBookmark);
   If LBookmark <> Nil Then
      FDataSet.FreeBookmark(LBookmark);
   FDataSet.EnableControls;
   End;
End;

Function TNeoReportDataSetSource.GetRecordCount : Integer;
Begin
Result := FRows.Count;
End;

Function TNeoReportDataSetSource.GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant;
Begin
Result := Null;
If (aRowIndex < 0) Or (aRowIndex >= FRows.Count) Then
   Exit;
FRows[aRowIndex].TryGetValue(LowerCase(Trim(aFieldName)), Result);
End;

{ TNeoReportJsonSource }

Constructor TNeoReportJsonSource.Create(Const aJsonArray : TJSONArray; Const aOwnsArray : Boolean);
Begin
Inherited Create;
FArray     := aJsonArray;
FOwnsArray := aOwnsArray;
End;

Constructor TNeoReportJsonSource.Create(Const aJsonText : String);
Var
   LVal : TJSONValue;
Begin
Inherited Create;
FOwnsArray := True;
FArray     := Nil;
LVal       := TJSONObject.ParseJSONValue(aJsonText);
If LVal Is TJSONArray Then
   FArray := TJSONArray(LVal)
Else
   LVal.Free;
End;

Destructor TNeoReportJsonSource.Destroy;
Begin
If FOwnsArray And (FArray <> Nil) Then
   FArray.Free;
Inherited Destroy;
End;

Function TNeoReportJsonSource.GetRecordCount : Integer;
Begin
If FArray <> Nil Then
   Result := FArray.Count
Else
   Result := 0;
End;

Function TNeoReportJsonSource.GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant;
Var
   LItem  : TJSONValue;
   LObj   : TJSONObject;
   LField : TJSONValue;
   LNum   : Double;
   LBool  : Boolean;
Begin
Result := Null;
If (FArray = Nil) Or (aRowIndex < 0) Or (aRowIndex >= FArray.Count) Then
   Exit;
LItem := FArray.Items[aRowIndex];
If Not (LItem Is TJSONObject) Then
   Exit;
LObj := TJSONObject(LItem);
LField := LObj.GetValue(aFieldName);
If LField = Nil Then
   Exit;
If LField Is TJSONNumber Then
   Begin
   If TryStrToFloat(LField.Value, LNum, TFormatSettings.Invariant) Then
      Result := LNum
   Else
      Result := LField.Value;
   End
Else If LField Is TJSONBool Then
   Begin
   LBool := TJSONBool(LField).AsBoolean;
   Result := LBool;
   End
Else If LField Is TJSONNull Then
   Result := Null
Else
   Result := LField.Value;
End;

{ TNeoReportCallbackSource }

Constructor TNeoReportCallbackSource.Create(Const aCount : Integer; Const aGetter : TNeoReportFieldGetter);
Begin
Inherited Create;
FCount  := Max(0, aCount);
FGetter := aGetter;
End;

Function TNeoReportCallbackSource.GetRecordCount : Integer;
Begin
Result := FCount;
End;

Function TNeoReportCallbackSource.GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant;
Begin
If Assigned(FGetter) And (aRowIndex >= 0) And (aRowIndex < FCount) Then
   Result := FGetter(aRowIndex, aFieldName)
Else
   Result := Null;
End;

{ TNeoReportMemorySource }

Constructor TNeoReportMemorySource.Create;
Begin
Inherited Create;
FRows := TList<TDictionary<String, Variant>>.Create;
End;

Destructor TNeoReportMemorySource.Destroy;
Var
   I : Integer;
Begin
For I := 0 To FRows.Count - 1 Do
   FRows[I].Free;
FRows.Free;
Inherited Destroy;
End;

Function TNeoReportMemorySource.AddRow(Const aPairs : Array Of String; Const aValues : Array Of Variant) : Integer;
Var
   LRow : TDictionary<String, Variant>;
   I    : Integer;
   LLen : Integer;
Begin
LRow := TDictionary<String, Variant>.Create;
LLen := Min(Length(aPairs), Length(aValues));
For I := 0 To LLen - 1 Do
   LRow.AddOrSetValue(LowerCase(Trim(aPairs[I])), aValues[I]);
Result := FRows.Add(LRow);
End;

Function TNeoReportMemorySource.GetRecordCount : Integer;
Begin
Result := FRows.Count;
End;

Function TNeoReportMemorySource.GetFieldValue(Const aRowIndex : Integer; Const aFieldName : String) : Variant;
Begin
Result := Null;
If (aRowIndex < 0) Or (aRowIndex >= FRows.Count) Then
   Exit;
FRows[aRowIndex].TryGetValue(LowerCase(Trim(aFieldName)), Result);
End;

{ TNeoReportAggregator }

Constructor TNeoReportAggregator.Create;
Begin
Inherited Create;
FSums := TDictionary<String, Double>.Create;
FMins := TDictionary<String, Double>.Create;
FMaxs := TDictionary<String, Double>.Create;
End;

Destructor TNeoReportAggregator.Destroy;
Begin
FSums.Free;
FMins.Free;
FMaxs.Free;
Inherited Destroy;
End;

Procedure TNeoReportAggregator.Reset;
Begin
FCount := 0;
FSums.Clear;
FMins.Clear;
FMaxs.Clear;
End;

Procedure TNeoReportAggregator.IncCount;
Begin
Inc(FCount);
End;

Procedure TNeoReportAggregator.AccumulateValue(Const aFieldName : String; Const aValue : Double);
Var
   LKey : String;
   LCur : Double;
Begin
LKey := LowerCase(Trim(aFieldName));
If LKey = '' Then
   Exit;
If FSums.TryGetValue(LKey, LCur) Then
   FSums[LKey] := LCur + aValue
Else
   FSums.Add(LKey, aValue);

If FMins.TryGetValue(LKey, LCur) Then
   Begin
   If aValue < LCur Then
      FMins[LKey] := aValue;
   End
Else
   FMins.Add(LKey, aValue);

If FMaxs.TryGetValue(LKey, LCur) Then
   Begin
   If aValue > LCur Then
      FMaxs[LKey] := aValue;
   End
Else
   FMaxs.Add(LKey, aValue);
End;

Procedure TNeoReportAggregator.Accumulate(Const aSource : INeoReportDataSource; Const aRowIndex : Integer;
   Const aFields : TArray<String>);
Var
   I : Integer;
Begin
Inc(FCount);
If aSource = Nil Then
   Exit;
For I := 0 To High(aFields) Do
   AccumulateValue(aFields[I], aSource.GetFieldFloat(aRowIndex, aFields[I]));
End;

Function TNeoReportAggregator.GetAgg(Const aKind : TNeoReportAggKind; Const aFieldName : String) : Double;
Var
   LKey : String;
   LVal : Double;
Begin
Result := 0.0;
If aKind = rakCount Then
   Exit(FCount);
LKey := LowerCase(Trim(aFieldName));
Case aKind Of
   rakSum:
      If FSums.TryGetValue(LKey, LVal) Then
         Result := LVal;
   rakAvg:
      If (FCount > 0) And FSums.TryGetValue(LKey, LVal) Then
         Result := LVal / FCount;
   rakMin:
      If FMins.TryGetValue(LKey, LVal) Then
         Result := LVal;
   rakMax:
      If FMaxs.TryGetValue(LKey, LVal) Then
         Result := LVal;
   End;
End;

{ TNeoReportFormatter }

Class Function TNeoReportFormatter.VariantToFloat(Const aValue : Variant) : Double;
Var
   LStr : String;
   LFS  : TFormatSettings;
Begin
Result := 0.0;
If VarIsNull(aValue) Or VarIsEmpty(aValue) Then
   Exit;
If VarIsNumeric(aValue) Then
   Exit(Double(aValue));
LStr := Trim(VarToStr(aValue));
If LStr = '' Then
   Exit;
If TryStrToFloat(LStr, Result, TFormatSettings.Invariant) Then
   Exit;
LFS := NeoLang.FormatSettings;
If Not TryStrToFloat(LStr, Result, LFS) Then
   Result := 0.0;
End;

Class Function TNeoReportFormatter.FormatCpfCnpj(Const aDigits : String) : String;
Var
   LD : String;
Begin
LD := OnlyDigits(aDigits);
If Length(LD) = 11 Then
   Result := Copy(LD, 1, 3) + '.' + Copy(LD, 4, 3) + '.' + Copy(LD, 7, 3) + '-' + Copy(LD, 10, 2)
Else If Length(LD) = 14 Then
   Result := Copy(LD, 1, 2) + '.' + Copy(LD, 3, 3) + '.' + Copy(LD, 6, 3) + '/' + Copy(LD, 9, 4) + '-' + Copy(LD, 13, 2)
Else
   Result := aDigits;
End;

Class Function TNeoReportFormatter.FormatPhone(Const aDigits : String) : String;
Var
   LD : String;
Begin
LD := OnlyDigits(aDigits);
If Length(LD) = 11 Then
   Result := '(' + Copy(LD, 1, 2) + ') ' + Copy(LD, 3, 5) + '-' + Copy(LD, 8, 4)
Else If Length(LD) = 10 Then
   Result := '(' + Copy(LD, 1, 2) + ') ' + Copy(LD, 3, 4) + '-' + Copy(LD, 7, 4)
Else
   Result := aDigits;
End;

Class Function TNeoReportFormatter.FormatValue(Const aValue : Variant; Const aKind : TNeoReportFormatKind;
   Const aMask : String; Const aCustom : TNeoReportFormatFunc) : String;
Var
   LFS  : TFormatSettings;
   LNum : Double;
   LDt  : TDateTime;
   LStr : String;
Begin
If (aKind = rfmCustom) And Assigned(aCustom) Then
   Exit(aCustom(aValue));
If VarIsNull(aValue) Or VarIsEmpty(aValue) Then
   Exit('');

LFS := NeoLang.FormatSettings;
Case aKind Of
   rfmNone:
      Result := VarToStr(aValue);
   rfmCurrency:
      Begin
      LNum := VariantToFloat(aValue);
      If aMask <> '' Then
         Result := FormatFloat(aMask, LNum, LFS)
      Else
         Result := 'R$ ' + FormatFloat('#,##0.00', LNum, LFS);
      End;
   rfmNumber:
      Begin
      LNum := VariantToFloat(aValue);
      If aMask <> '' Then
         Result := FormatFloat(aMask, LNum, LFS)
      Else
         Result := FormatFloat('#,##0.##', LNum, LFS);
      End;
   rfmPercent:
      Begin
      LNum := VariantToFloat(aValue);
      If aMask <> '' Then
         Result := FormatFloat(aMask, LNum, LFS) + '%'
      Else
         Result := FormatFloat('0.##', LNum, LFS) + '%';
      End;
   rfmDate:
      Begin
      If VarType(aValue) = varDate Then
         LDt := VarToDateTime(aValue)
      Else
         Begin
         LStr := Trim(VarToStr(aValue));
         If Not TryISO8601ToDate(LStr, LDt, False) Then
            If Not TryStrToDateTime(LStr, LDt, LFS) Then
               Exit(LStr);
         End;
      If aMask <> '' Then
         Result := FormatDateTime(aMask, LDt, LFS)
      Else
         Result := FormatDateTime('dd/mm/yyyy', LDt, LFS);
      End;
   rfmDateTime:
      Begin
      If VarType(aValue) = varDate Then
         LDt := VarToDateTime(aValue)
      Else
         Begin
         LStr := Trim(VarToStr(aValue));
         If Not TryISO8601ToDate(LStr, LDt, False) Then
            If Not TryStrToDateTime(LStr, LDt, LFS) Then
               Exit(LStr);
         End;
      If aMask <> '' Then
         Result := FormatDateTime(aMask, LDt, LFS)
      Else
         Result := FormatDateTime('dd/mm/yyyy hh:nn', LDt, LFS);
      End;
   rfmCpfCnpj:
      Result := FormatCpfCnpj(VarToStr(aValue));
   rfmPhone:
      Result := FormatPhone(VarToStr(aValue));
Else
   Result := VarToStr(aValue);
   End;
End;

Class Function TNeoReportFormatter.ResolveTokens(Const aText : String; Const aCtx : TNeoReportEvalContext) : String;
Var
   LP1    : Integer;
   LP2    : Integer;
   LTok   : String;
   LKey   : String;
   LVal   : String;
   LArg   : String;
   LOut   : String;
   LRest  : String;
   LFS    : TFormatSettings;
   LNum   : Double;
Begin
If Pos('{{', aText) = 0 Then
   Exit(aText);
LFS   := NeoLang.FormatSettings;
LOut  := '';
LRest := aText;
While True Do
   Begin
   LP1 := Pos('{{', LRest);
   If LP1 = 0 Then
      Begin
      LOut := LOut + LRest;
      Break;
      End;
   LP2 := Pos('}}', LRest, LP1 + 2);
   If LP2 = 0 Then
      Begin
      LOut := LOut + LRest;
      Break;
      End;
   LOut := LOut + Copy(LRest, 1, LP1 - 1);
   LTok := Trim(Copy(LRest, LP1 + 2, LP2 - (LP1 + 2)));
   LRest := Copy(LRest, LP2 + 2, MaxInt);

   LKey := LowerCase(LTok);
   LVal := '';
   If LKey = 'page' Then
      LVal := IntToStr(aCtx.PageNumber)
   Else If LKey = 'totalpages' Then
      LVal := IntToStr(aCtx.TotalPages)
   Else If LKey = 'docpage' Then
      LVal := IntToStr(aCtx.DocPageNumber)
   Else If LKey = 'doctotalpages' Then
      LVal := IntToStr(aCtx.DocTotalPages)
   Else If LKey = 'date' Then
      LVal := FormatDateTime('dd/mm/yyyy', aCtx.GeneratedAt, LFS)
   Else If LKey = 'time' Then
      LVal := FormatDateTime('hh:nn', aCtx.GeneratedAt, LFS)
   Else If LKey = 'datetime' Then
      LVal := FormatDateTime('dd/mm/yyyy hh:nn', aCtx.GeneratedAt, LFS)
   Else If LKey = 'row' Then
      LVal := IntToStr(aCtx.RowIndex + 1)
   Else If LKey = 'groupindex' Then
      LVal := IntToStr(aCtx.GroupIndex + 1)
   Else If LKey = 'group' Then
      LVal := aCtx.GroupValue
   Else If LKey.StartsWith('field:') Then
      Begin
      LArg := Trim(Copy(LTok, 7, MaxInt));
      If (aCtx.DataSource <> Nil) And (aCtx.RowIndex >= 0) Then
         LVal := aCtx.DataSource.GetFieldString(aCtx.RowIndex, LArg);
      End
   Else If LKey.StartsWith('sum:') Then
      Begin
      LArg := Trim(Copy(LTok, 5, MaxInt));
      If aCtx.ReportAgg <> Nil Then
         LNum := aCtx.ReportAgg.GetAgg(rakSum, LArg)
      Else
         LNum := 0;
      LVal := FormatFloat('#,##0.00', LNum, LFS);
      End
   Else If LKey.StartsWith('gsum:') Then
      Begin
      LArg := Trim(Copy(LTok, 6, MaxInt));
      If aCtx.GroupAgg <> Nil Then
         LNum := aCtx.GroupAgg.GetAgg(rakSum, LArg)
      Else
         LNum := 0;
      LVal := FormatFloat('#,##0.00', LNum, LFS);
      End
   Else If LKey.StartsWith('count') Then
      Begin
      If (LKey = 'gcount') And (aCtx.GroupAgg <> Nil) Then
         LVal := IntToStr(aCtx.GroupAgg.Count)
      Else If aCtx.ReportAgg <> Nil Then
         LVal := IntToStr(aCtx.ReportAgg.Count)
      Else
         LVal := '0';
      End
   Else If (aCtx.Variables <> Nil) And aCtx.Variables.TryGetValue(LKey, LVal) Then
      { resolvido via variável customizada }
   Else
      LVal := '{{' + LTok + '}}';

   LOut := LOut + LVal;
   End;
Result := LOut;
End;

End.
