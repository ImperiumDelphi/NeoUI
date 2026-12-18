(*******************************************************************************
  NeoUI.Report - Fachada Fluente para Geração de Relatórios Vetoriais em PDF
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Ponto de entrada fluente:
    Report.Create
       .Page.A4.Portrait.UnitMm.Margins(12).Done
       .Meta.Title('Orçamento #1042').Author('Minha Empresa').Done
       .DataSource.FromJson(LJson).Done
       .PageHeader(...)
       .Detail(...)
       .PageFooter(...)
       .Build
          .SaveToFile('orcamento.pdf');
*******************************************************************************)
Unit NeoUI.Report;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.JSON,
   System.Generics.Collections,
   Data.DB,
   NeoUI.Interfaces,
   NeoUI.Report.Fonts,
   NeoUI.Report.Data,
   NeoUI.Report.Elements,
   NeoUI.Report.Engine;

Type
   TNeoReport = Class;

   TNeoReportBandConfigProc = Reference To Procedure(Const aBand : TNeoReportBand);

   { Mini-DSL de Página }
   TNeoReportPageBuilder = Class
   Private
      FOwner : TNeoReport;
   Public
      Constructor Create(Const aOwner : TNeoReport);
      Function A4 : TNeoReportPageBuilder;
      Function A5 : TNeoReportPageBuilder;
      Function A3 : TNeoReportPageBuilder;
      Function Letter : TNeoReportPageBuilder;
      Function Legal : TNeoReportPageBuilder;
      Function Thermal80mm : TNeoReportPageBuilder;
      Function Thermal58mm : TNeoReportPageBuilder;
      Function Custom(Const aWidth, aHeight : Single) : TNeoReportPageBuilder;
      Function Portrait : TNeoReportPageBuilder;
      Function Landscape : TNeoReportPageBuilder;
      Function ContinuousHeight(Const aValue : Boolean = True) : TNeoReportPageBuilder;
      Function UnitPt : TNeoReportPageBuilder;
      Function UnitMm : TNeoReportPageBuilder;
      Function UnitCm : TNeoReportPageBuilder;
      Function UnitInch : TNeoReportPageBuilder;
      Function Margins(Const aAll : Single) : TNeoReportPageBuilder; Overload;
      Function Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoReportPageBuilder; Overload;
      Function BackgroundColor(Const aColor : TAlphaColor) : TNeoReportPageBuilder;
      Function Done : TNeoReport;
   End;

   { Mini-DSL de Metadados PDF }
   TNeoReportMetaBuilder = Class
   Private
      FOwner : TNeoReport;
   Public
      Constructor Create(Const aOwner : TNeoReport);
      Function Title(Const aValue : String) : TNeoReportMetaBuilder;
      Function Author(Const aValue : String) : TNeoReportMetaBuilder;
      Function Subject(Const aValue : String) : TNeoReportMetaBuilder;
      Function Keywords(Const aValue : String) : TNeoReportMetaBuilder;
      Function Creator(Const aValue : String) : TNeoReportMetaBuilder;
      Function PdfA(Const aValue : Boolean = True) : TNeoReportMetaBuilder;
      Function RasterDPI(Const aDPI : Single) : TNeoReportMetaBuilder;
      Function Done : TNeoReport;
   End;

   { Mini-DSL de Fonte de Dados }
   TNeoReportDataBuilder = Class
   Private
      FOwner : TNeoReport;
   Public
      Constructor Create(Const aOwner : TNeoReport);
      Function FromDataSet(Const aDataSet : TDataSet) : TNeoReportDataBuilder;
      Function FromJson(Const aJsonArray : TJSONArray; Const aOwns : Boolean = False) : TNeoReportDataBuilder; Overload;
      Function FromJson(Const aJsonText : String) : TNeoReportDataBuilder; Overload;
      Function FromCount(Const aCount : Integer; Const aGetter : TNeoReportFieldGetter) : TNeoReportDataBuilder;
      Function FromSource(Const aSource : INeoReportDataSource) : TNeoReportDataBuilder;
      Function Done : TNeoReport;
   End;

   { Relatório Fluente Principal }
   TNeoReport = Class
   Private
      FPageSettings : TNeoReportPageSettings;
      FMetadata     : TNeoReportMetadata;
      FDataSource   : INeoReportDataSource;
      FVariables    : TDictionary<String, String>;
      FAggFields    : TArray<String>;
      FBands        : TObjectList<TNeoReportBand>;
      FPageBuilder  : TNeoReportPageBuilder;
      FMetaBuilder  : TNeoReportMetaBuilder;
      FDataBuilder  : TNeoReportDataBuilder;
      Function EnsureBand(Const aKind : TNeoReportBandKind) : TNeoReportBand;
   Public
      Constructor Create;
      Destructor  Destroy; Override;

      Function Page : TNeoReportPageBuilder;
      Function Meta : TNeoReportMetaBuilder;
      Function DataSource : TNeoReportDataBuilder;

      Function Variable(Const aName, aValue : String) : TNeoReport;
      Function AggregateFields(Const aFields : Array Of String) : TNeoReport;
      Function Watermark(Const aText : String; Const aColor : TAlphaColor = $181E3A5F;
         Const aAngleDeg : Single = -38.0; Const aFontSize : Single = 64.0) : TNeoReport;

      { Configuração de Bandas }
      Function Background(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
      Function PageHeader(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
      Function ReportHeader(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
      Function GroupHeader(Const aGroupField : String; Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
      Function Detail(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
      Function GroupFooter(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
      Function ReportSummary(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
      Function PageFooter(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;

      { Compilação Two-Pass }
      Function Build : TNeoReportBuild;
      Function SaveToFile(Const aFilePath : String) : String;
      Function ToBytes : TBytes;
      Function Share(Const aTitle : String = 'Relatório PDF'; Const aFileName : String = '') : String;
   End;

   { Fachada estática Report.* }
   Report = Record
      Class Function Create : TNeoReport; Static;
      Class Function Fonts  : TNeoReportFontManager; Static;
      Class Function Batch  : TNeoReportBatch; Static;
   End;

Implementation

{ TNeoReportPageBuilder }

Constructor TNeoReportPageBuilder.Create(Const aOwner : TNeoReport);
Begin Inherited Create; FOwner := aOwner; End;

Function TNeoReportPageBuilder.A4 : TNeoReportPageBuilder;          Begin FOwner.FPageSettings.Size := rpsA4;          Result := Self; End;
Function TNeoReportPageBuilder.A5 : TNeoReportPageBuilder;          Begin FOwner.FPageSettings.Size := rpsA5;          Result := Self; End;
Function TNeoReportPageBuilder.A3 : TNeoReportPageBuilder;          Begin FOwner.FPageSettings.Size := rpsA3;          Result := Self; End;
Function TNeoReportPageBuilder.Letter : TNeoReportPageBuilder;      Begin FOwner.FPageSettings.Size := rpsLetter;      Result := Self; End;
Function TNeoReportPageBuilder.Legal : TNeoReportPageBuilder;       Begin FOwner.FPageSettings.Size := rpsLegal;       Result := Self; End;
Function TNeoReportPageBuilder.Thermal80mm : TNeoReportPageBuilder; Begin FOwner.FPageSettings.Size := rpsThermal80mm; Result := Self; End;
Function TNeoReportPageBuilder.Thermal58mm : TNeoReportPageBuilder; Begin FOwner.FPageSettings.Size := rpsThermal58mm; Result := Self; End;

Function TNeoReportPageBuilder.Custom(Const aWidth, aHeight : Single) : TNeoReportPageBuilder;
Begin
FOwner.FPageSettings.Size         := rpsCustom;
FOwner.FPageSettings.CustomWidth  := aWidth;
FOwner.FPageSettings.CustomHeight := aHeight;
Result := Self;
End;

Function TNeoReportPageBuilder.Portrait : TNeoReportPageBuilder;  Begin FOwner.FPageSettings.Orientation := rpoPortrait;  Result := Self; End;
Function TNeoReportPageBuilder.Landscape : TNeoReportPageBuilder; Begin FOwner.FPageSettings.Orientation := rpoLandscape; Result := Self; End;
Function TNeoReportPageBuilder.ContinuousHeight(Const aValue : Boolean) : TNeoReportPageBuilder; Begin FOwner.FPageSettings.ContinuousHeight := aValue; Result := Self; End;
Function TNeoReportPageBuilder.UnitPt : TNeoReportPageBuilder;    Begin FOwner.FPageSettings.UnitKind := rpuPt;   Result := Self; End;
Function TNeoReportPageBuilder.UnitMm : TNeoReportPageBuilder;    Begin FOwner.FPageSettings.UnitKind := rpuMm;   Result := Self; End;
Function TNeoReportPageBuilder.UnitCm : TNeoReportPageBuilder;    Begin FOwner.FPageSettings.UnitKind := rpuCm;   Result := Self; End;
Function TNeoReportPageBuilder.UnitInch : TNeoReportPageBuilder;  Begin FOwner.FPageSettings.UnitKind := rpuInch; Result := Self; End;

Function TNeoReportPageBuilder.Margins(Const aAll : Single) : TNeoReportPageBuilder;
Begin
FOwner.FPageSettings.Margins.Left   := aAll;
FOwner.FPageSettings.Margins.Top    := aAll;
FOwner.FPageSettings.Margins.Right  := aAll;
FOwner.FPageSettings.Margins.Bottom := aAll;
Result := Self;
End;

Function TNeoReportPageBuilder.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoReportPageBuilder;
Begin
FOwner.FPageSettings.Margins.Left   := aLeft;
FOwner.FPageSettings.Margins.Top    := aTop;
FOwner.FPageSettings.Margins.Right  := aRight;
FOwner.FPageSettings.Margins.Bottom := aBottom;
Result := Self;
End;

Function TNeoReportPageBuilder.BackgroundColor(Const aColor : TAlphaColor) : TNeoReportPageBuilder;
Begin FOwner.FPageSettings.BackgroundColor := aColor; Result := Self; End;

Function TNeoReportPageBuilder.Done : TNeoReport;
Begin Result := FOwner; End;

{ TNeoReportMetaBuilder }

Constructor TNeoReportMetaBuilder.Create(Const aOwner : TNeoReport);
Begin Inherited Create; FOwner := aOwner; End;

Function TNeoReportMetaBuilder.Title(Const aValue : String) : TNeoReportMetaBuilder;    Begin FOwner.FMetadata.Title := aValue;    Result := Self; End;
Function TNeoReportMetaBuilder.Author(Const aValue : String) : TNeoReportMetaBuilder;   Begin FOwner.FMetadata.Author := aValue;   Result := Self; End;
Function TNeoReportMetaBuilder.Subject(Const aValue : String) : TNeoReportMetaBuilder;  Begin FOwner.FMetadata.Subject := aValue;  Result := Self; End;
Function TNeoReportMetaBuilder.Keywords(Const aValue : String) : TNeoReportMetaBuilder; Begin FOwner.FMetadata.Keywords := aValue; Result := Self; End;
Function TNeoReportMetaBuilder.Creator(Const aValue : String) : TNeoReportMetaBuilder;  Begin FOwner.FMetadata.Creator := aValue;  Result := Self; End;
Function TNeoReportMetaBuilder.PdfA(Const aValue : Boolean) : TNeoReportMetaBuilder;    Begin FOwner.FMetadata.PdfA := aValue;     Result := Self; End;
Function TNeoReportMetaBuilder.RasterDPI(Const aDPI : Single) : TNeoReportMetaBuilder;  Begin FOwner.FMetadata.RasterDPI := aDPI;  Result := Self; End;
Function TNeoReportMetaBuilder.Done : TNeoReport; Begin Result := FOwner; End;

{ TNeoReportDataBuilder }

Constructor TNeoReportDataBuilder.Create(Const aOwner : TNeoReport);
Begin Inherited Create; FOwner := aOwner; End;

Function TNeoReportDataBuilder.FromDataSet(Const aDataSet : TDataSet) : TNeoReportDataBuilder;
Begin FOwner.FDataSource := TNeoReportDataSetSource.Create(aDataSet); Result := Self; End;

Function TNeoReportDataBuilder.FromJson(Const aJsonArray : TJSONArray; Const aOwns : Boolean) : TNeoReportDataBuilder;
Begin FOwner.FDataSource := TNeoReportJsonSource.Create(aJsonArray, aOwns); Result := Self; End;

Function TNeoReportDataBuilder.FromJson(Const aJsonText : String) : TNeoReportDataBuilder;
Begin FOwner.FDataSource := TNeoReportJsonSource.Create(aJsonText); Result := Self; End;

Function TNeoReportDataBuilder.FromCount(Const aCount : Integer; Const aGetter : TNeoReportFieldGetter) : TNeoReportDataBuilder;
Begin FOwner.FDataSource := TNeoReportCallbackSource.Create(aCount, aGetter); Result := Self; End;

Function TNeoReportDataBuilder.FromSource(Const aSource : INeoReportDataSource) : TNeoReportDataBuilder;
Begin FOwner.FDataSource := aSource; Result := Self; End;

Function TNeoReportDataBuilder.Done : TNeoReport;
Begin Result := FOwner; End;

{ TNeoReport }

Constructor TNeoReport.Create;
Begin
Inherited Create;
FPageSettings := TNeoReportEngine.DefaultPageSettings;
FMetadata     := TNeoReportEngine.DefaultMetadata;
FVariables    := TDictionary<String, String>.Create;
FBands        := TObjectList<TNeoReportBand>.Create(True);
FPageBuilder  := TNeoReportPageBuilder.Create(Self);
FMetaBuilder  := TNeoReportMetaBuilder.Create(Self);
FDataBuilder  := TNeoReportDataBuilder.Create(Self);
End;

Destructor TNeoReport.Destroy;
Begin
FDataBuilder.Free;
FMetaBuilder.Free;
FPageBuilder.Free;
FBands.Free;
FVariables.Free;
Inherited Destroy;
End;

Function TNeoReport.EnsureBand(Const aKind : TNeoReportBandKind) : TNeoReportBand;
Var
   I : Integer;
Begin
For I := 0 To FBands.Count - 1 Do
   If FBands[I].Kind = aKind Then
      Exit(FBands[I]);
Result := TNeoReportBand.CreateBand(aKind);
FBands.Add(Result);
End;

Function TNeoReport.Page : TNeoReportPageBuilder;       Begin Result := FPageBuilder; End;
Function TNeoReport.Meta : TNeoReportMetaBuilder;       Begin Result := FMetaBuilder; End;
Function TNeoReport.DataSource : TNeoReportDataBuilder; Begin Result := FDataBuilder; End;

Function TNeoReport.Variable(Const aName, aValue : String) : TNeoReport;
Begin
FVariables.AddOrSetValue(LowerCase(Trim(aName)), aValue);
Result := Self;
End;

Function TNeoReport.AggregateFields(Const aFields : Array Of String) : TNeoReport;
Var
   I : Integer;
Begin
SetLength(FAggFields, Length(aFields));
For I := 0 To High(aFields) Do
   FAggFields[I] := aFields[I];
Result := Self;
End;

Function TNeoReport.Watermark(Const aText : String; Const aColor : TAlphaColor;
   Const aAngleDeg, aFontSize : Single) : TNeoReport;
Begin
EnsureBand(rbkBackground).Watermark(aText, aColor, aAngleDeg, aFontSize);
Result := Self;
End;

Function TNeoReport.Background(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
Begin
If Assigned(aConfig) Then aConfig(EnsureBand(rbkBackground));
Result := Self;
End;

Function TNeoReport.PageHeader(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
Begin
If Assigned(aConfig) Then aConfig(EnsureBand(rbkPageHeader));
Result := Self;
End;

Function TNeoReport.ReportHeader(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
Begin
If Assigned(aConfig) Then aConfig(EnsureBand(rbkReportHeader));
Result := Self;
End;

Function TNeoReport.GroupHeader(Const aGroupField : String; Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
Var
   LBand : TNeoReportBand;
Begin
LBand := EnsureBand(rbkGroupHeader);
LBand.GroupBy(aGroupField);
If Assigned(aConfig) Then aConfig(LBand);
Result := Self;
End;

Function TNeoReport.Detail(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
Begin
If Assigned(aConfig) Then aConfig(EnsureBand(rbkDetail));
Result := Self;
End;

Function TNeoReport.GroupFooter(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
Begin
If Assigned(aConfig) Then aConfig(EnsureBand(rbkGroupFooter));
Result := Self;
End;

Function TNeoReport.ReportSummary(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
Begin
If Assigned(aConfig) Then aConfig(EnsureBand(rbkReportSummary));
Result := Self;
End;

Function TNeoReport.PageFooter(Const aConfig : TNeoReportBandConfigProc) : TNeoReport;
Begin
If Assigned(aConfig) Then aConfig(EnsureBand(rbkPageFooter));
Result := Self;
End;

Function TNeoReport.Build : TNeoReportBuild;
Begin
Result := TNeoReportEngine.BuildReport(FPageSettings, FMetadata, FDataSource, FVariables, FAggFields, FBands);
End;

Function TNeoReport.SaveToFile(Const aFilePath : String) : String;
Var
   LB : TNeoReportBuild;
Begin
LB := Build;
Try
   Result := LB.SaveToFile(aFilePath);
Finally
   LB.Free;
   End;
End;

Function TNeoReport.ToBytes : TBytes;
Var
   LB : TNeoReportBuild;
Begin
LB := Build;
Try
   Result := LB.ToBytes;
Finally
   LB.Free;
   End;
End;

Function TNeoReport.Share(Const aTitle, aFileName : String) : String;
Var
   LB : TNeoReportBuild;
Begin
LB := Build;
Try
   Result := LB.Share(aTitle, aFileName);
Finally
   LB.Free;
   End;
End;

{ Report }

Class Function Report.Create : TNeoReport;
Begin
Result := TNeoReport.Create;
End;

Class Function Report.Fonts : TNeoReportFontManager;
Begin
Result := TNeoReportFontManager.Current;
End;

Class Function Report.Batch : TNeoReportBatch;
Begin
Result := TNeoReportBatch.Create;
End;

End.
