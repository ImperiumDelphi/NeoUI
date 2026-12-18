(*******************************************************************************
  NeoUI.Report.Engine - Motor Two-Pass de Paginação, Renderização PDF e Batch
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Implementa:
  - TNeoReportBand (Background/Watermark, PageHeader, ReportHeader, GroupHeader,
    Detail com Zebra/MultiColunas, GroupFooter, ReportSummary, PageFooter)
  - Passagem 1 (Layout, medição, quebra automática de página e de tabelas,
    KeepTogether, ContinuousHeight para bobinas térmicas, ResetPageNumber)
  - Passagem 2 (Renderização vetorial em ISkCanvas -> PDF, PNG/ISkImage, Preview)
  - TNeoReportBatch (Streaming em 1 único PDF sem acumular RAM + Exportação)
  - Share nativo multiplataforma (Windows, Android, iOS, macOS)
*******************************************************************************)
Unit NeoUI.Report.Engine;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.Report.Fonts,
   NeoUI.Report.Data,
   NeoUI.Report.Elements;

Type
   TNeoReportBand = Class(TNeoReportContainer)
   Private
      FKind               : TNeoReportBandKind;
      FParity             : TNeoReportPageParity;
      FSuppressOnFirst    : Boolean;
      FSuppressOnLast     : Boolean;
      FStartNewPage       : Boolean;
      FStartNewPageAfter  : Boolean;
      FResetPageNumber    : Boolean;
      FRepeatOnNewPage    : Boolean;
      FPrintAtBottom      : Boolean;
      FGroupField         : String;
      FColumns            : Integer;
      FColumnGap          : Single;
      FZebraEven          : TAlphaColor;
      FZebraOdd           : TAlphaColor;
      FWatermarkText      : String;
      FWatermarkColor     : TAlphaColor;
      FWatermarkAngle     : Single;
      FWatermarkSize      : Single;
   Public
      Constructor CreateBand(Const aKind : TNeoReportBandKind);
      Function ParityAll : TNeoReportBand;
      Function ParityOddOnly : TNeoReportBand;
      Function ParityEvenOnly : TNeoReportBand;
      Function SuppressOnFirstPage(Const aValue : Boolean = True) : TNeoReportBand;
      Function SuppressOnLastPage(Const aValue : Boolean = True) : TNeoReportBand;
      Function StartNewPage(Const aValue : Boolean = True) : TNeoReportBand;
      Function StartNewPageAfter(Const aValue : Boolean = True) : TNeoReportBand;
      Function ResetPageNumber(Const aValue : Boolean = True) : TNeoReportBand;
      Function RepeatOnNewPage(Const aValue : Boolean = True) : TNeoReportBand;
      Function PrintAtBottom(Const aValue : Boolean = True) : TNeoReportBand;
      Function GroupBy(Const aFieldName : String) : TNeoReportBand;
      Function Columns(Const aCount : Integer; Const aGap : Single = 10.0) : TNeoReportBand;
      Function Zebra(Const aEven, aOdd : TAlphaColor) : TNeoReportBand;
      Function Watermark(Const aText : String; Const aColor : TAlphaColor = $181E3A5F;
         Const aAngleDeg : Single = -38.0; Const aFontSize : Single = 64.0) : TNeoReportBand;

      Property Kind              : TNeoReportBandKind   Read FKind;
      Property Parity            : TNeoReportPageParity Read FParity;
      Property PropSuppressFirst : Boolean Read FSuppressOnFirst;
      Property PropSuppressLast  : Boolean Read FSuppressOnLast;
      Property PropStartNewPage  : Boolean Read FStartNewPage;
      Property PropStartNewAfter : Boolean Read FStartNewPageAfter;
      Property PropResetPageNum  : Boolean Read FResetPageNumber;
      Property PropRepeatOnPage  : Boolean Read FRepeatOnNewPage;
      Property PropPrintAtBottom : Boolean Read FPrintAtBottom;
      Property PropGroupField    : String  Read FGroupField;
      Property PropColumns       : Integer Read FColumns;
      Property PropColumnGap     : Single  Read FColumnGap;
      Property PropZebraEven     : TAlphaColor Read FZebraEven;
      Property PropZebraOdd      : TAlphaColor Read FZebraOdd;
      Property PropWatermarkText : String  Read FWatermarkText;
      Property PropWatermarkColor: TAlphaColor Read FWatermarkColor;
      Property PropWatermarkAngle: Single  Read FWatermarkAngle;
      Property PropWatermarkSize : Single  Read FWatermarkSize;
   End;

   TNeoReportPageSettings = Record
      Size             : TNeoReportPageSize;
      Orientation      : TNeoReportOrientation;
      UnitKind         : TNeoReportUnit;
      CustomWidth      : Single;
      CustomHeight     : Single;
      Margins          : TNeoReportMargins;
      ContinuousHeight : Boolean;
      BackgroundColor  : TAlphaColor;
      Function ToPoints(Const aVal : Single) : Single;
      Function PageWidthPt : Single;
      Function PageHeightPt : Single;
      Function MarginsPt : TNeoReportMargins;
   End;

   TNeoReportPlacement = Record
      Band            : TNeoReportBand;
      Element         : TNeoReportElement; { usado quando uma tabela é fatiada }
      Rect            : TRectF;
      RowIndex        : Integer;
      GroupIndex      : Integer;
      GroupValue      : String;
      IsTableSlice    : Boolean;
      TableStartRow   : Integer;
      TableEndRow     : Integer;
      TableIncHeader  : Boolean;
      TableIncFooter  : Boolean;
      ZebraBg         : TAlphaColor;
      GroupAggSnap    : TArray<TPair<String, Double>>;
      GroupCountSnap  : Integer;
   End;

   TNeoReportPagePlan = Class
   Public
      PageWidth       : Single;
      PageHeight      : Single;
      PageNumber      : Integer;
      DocPageNumber   : Integer;
      DocTotalPages   : Integer;
      Placements      : TList<TNeoReportPlacement>;
      Constructor Create(Const aW, aH : Single);
      Destructor  Destroy; Override;
   End;

   { Resultado compilado (Passagem 1 concluída) pronto para PDF, PNG, Preview ou Share }
   TNeoReportBuild = Class
   Private
      FPageSettings : TNeoReportPageSettings;
      FMetadata     : TNeoReportMetadata;
      FDataSource   : INeoReportDataSource;
      FVariables    : TDictionary<String, String>;
      FReportAgg    : TNeoReportAggregator;
      FGeneratedAt  : TDateTime;
      FPages        : TObjectList<TNeoReportPagePlan>;
      FPictures     : TArray<ISkPicture>;
      FBackground   : TNeoReportBand;
      FPageHeader   : TNeoReportBand;
      FPageFooter   : TNeoReportBand;
      Procedure BakeVectorPictures;
      Function  MakeEvalCtx(Const aPage : TNeoReportPagePlan; Const aRowIndex, aGroupIndex : Integer;
         Const aGroupValue : String; Const aGroupAgg : TNeoReportAggregator) : TNeoReportEvalContext;
      Procedure RenderWatermark(Const aCanvas : ISkCanvas; Const aBand : TNeoReportBand;
         Const aW, aH : Single; Const aCtx : TNeoReportEvalContext);
      Procedure RenderPageInternal(Const aPageIdx : Integer; Const aCanvas : ISkCanvas;
         Const aGlobalPageOffset : Integer = 0; Const aGlobalTotalOverride : Integer = 0);
      Function  BuildSkMetadata : TSkPDFMetadata;
   Public
      Constructor Create;
      Destructor  Destroy; Override;

      Function  PageCount : Integer;
      Function  PageSizePt(Const aPageIndex : Integer) : TSizeF;
      Procedure RenderPageToCanvas(Const aPageIndex : Integer; Const aCanvas : ISkCanvas);
      Function  RenderPageToImage(Const aPageIndex : Integer; Const aDPI : Single = 144.0) : ISkImage;
      Procedure SaveToStream(Const aStream : TStream);
      Function  SaveToFile(Const aFilePath : String) : String;
      Function  ToBytes : TBytes;
      Function  Share(Const aTitle : String = 'Relatório PDF'; Const aFileName : String = '') : String;
      Procedure WritePagesToDocument(Const aDoc : ISkDocument; Const aGlobalPageOffset : Integer);

      Class Procedure SharePdfFile(Const aFilePath, aTitle : String); Static;
      Property Pages : TObjectList<TNeoReportPagePlan> Read FPages;
   End;

   { Motor Two-Pass }
   TNeoReportEngine = Class
   Public
      Class Function DefaultPageSettings : TNeoReportPageSettings; Static;
      Class Function DefaultMetadata : TNeoReportMetadata; Static;
      Class Function BuildReport(Const aPage : TNeoReportPageSettings; Const aMeta : TNeoReportMetadata;
         Const aDataSource : INeoReportDataSource; Const aVariables : TDictionary<String, String>;
         Const aAggFields : TArray<String>; Const aBands : TList<TNeoReportBand>) : TNeoReportBuild; Static;
   End;

   { Emissão em Lote (Batch) em Streaming para 1 PDF unificado sem estourar RAM }
   TNeoReportBatch = Class
   Private
      FStream       : TStream;
      FOwnsStream   : Boolean;
      FDocument     : ISkDocument;
      FFilePath     : String;
      FMetadata     : TNeoReportMetadata;
      FDocCount     : Integer;
      FTotalPages   : Integer;
      FActive       : Boolean;
   Public
      Constructor Create;
      Destructor  Destroy; Override;

      Function BeginFile(Const aFilePath : String; Const aTitle : String = '') : TNeoReportBatch;
      Function BeginStream(Const aStream : TStream; Const aTitle : String = '') : TNeoReportBatch;
      Function AddBuild(Const aBuild : TNeoReportBuild; Const aFreeBuild : Boolean = True) : TNeoReportBatch;
      Function Finish : String;

      Property DocumentCount : Integer Read FDocCount;
      Property TotalPages    : Integer Read FTotalPages;
      Property FilePath      : String  Read FFilePath;
   End;

Implementation

Uses
   System.IOUtils
   {$IFDEF MSWINDOWS}
   , Winapi.Windows, Winapi.ShellAPI
   {$ENDIF}
   {$IFDEF ANDROID}
   , Androidapi.Helpers,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.Net,
   Androidapi.JNI.Os
   {$ENDIF}
   {$IFDEF IOS}
   , Macapi.Helpers,
   iOSapi.Foundation,
   iOSapi.UIKit,
   FMX.Platform.iOS
   {$ENDIF};

{ TNeoReportBand }

Constructor TNeoReportBand.CreateBand(Const aKind : TNeoReportBandKind);
Begin
Inherited CreateLayout(False);
FKind            := aKind;
FParity          := rppAll;
FColumns         := 1;
FColumnGap       := 10.0;
FZebraEven       := TAlphaColors.Null;
FZebraOdd        := TAlphaColors.Null;
FWatermarkColor  := $181E3A5F;
FWatermarkAngle  := -38.0;
FWatermarkSize   := 64.0;
FKeepTogether    := True;
End;

Function TNeoReportBand.ParityAll : TNeoReportBand;      Begin FParity := rppAll;      Result := Self; End;
Function TNeoReportBand.ParityOddOnly : TNeoReportBand;  Begin FParity := rppOddOnly;  Result := Self; End;
Function TNeoReportBand.ParityEvenOnly : TNeoReportBand; Begin FParity := rppEvenOnly; Result := Self; End;
Function TNeoReportBand.SuppressOnFirstPage(Const aValue : Boolean) : TNeoReportBand; Begin FSuppressOnFirst := aValue; Result := Self; End;
Function TNeoReportBand.SuppressOnLastPage(Const aValue : Boolean) : TNeoReportBand;  Begin FSuppressOnLast := aValue;  Result := Self; End;
Function TNeoReportBand.StartNewPage(Const aValue : Boolean) : TNeoReportBand;        Begin FStartNewPage := aValue;    Result := Self; End;
Function TNeoReportBand.StartNewPageAfter(Const aValue : Boolean) : TNeoReportBand;   Begin FStartNewPageAfter := aValue; Result := Self; End;
Function TNeoReportBand.ResetPageNumber(Const aValue : Boolean) : TNeoReportBand;     Begin FResetPageNumber := aValue; Result := Self; End;
Function TNeoReportBand.RepeatOnNewPage(Const aValue : Boolean) : TNeoReportBand;     Begin FRepeatOnNewPage := aValue; Result := Self; End;
Function TNeoReportBand.PrintAtBottom(Const aValue : Boolean) : TNeoReportBand;       Begin FPrintAtBottom := aValue;   Result := Self; End;
Function TNeoReportBand.GroupBy(Const aFieldName : String) : TNeoReportBand;          Begin FGroupField := aFieldName;  Result := Self; End;

Function TNeoReportBand.Columns(Const aCount : Integer; Const aGap : Single) : TNeoReportBand;
Begin
FColumns   := Max(1, aCount);
FColumnGap := Max(0.0, aGap);
Result     := Self;
End;

Function TNeoReportBand.Zebra(Const aEven, aOdd : TAlphaColor) : TNeoReportBand;
Begin
FZebraEven := aEven;
FZebraOdd  := aOdd;
Result     := Self;
End;

Function TNeoReportBand.Watermark(Const aText : String; Const aColor : TAlphaColor;
   Const aAngleDeg, aFontSize : Single) : TNeoReportBand;
Begin
FWatermarkText  := aText;
FWatermarkColor := aColor;
FWatermarkAngle := aAngleDeg;
FWatermarkSize  := Max(12.0, aFontSize);
Result          := Self;
End;

{ TNeoReportPageSettings }

Function TNeoReportPageSettings.ToPoints(Const aVal : Single) : Single;
Begin
Case UnitKind Of
   rpuMm:   Result := aVal * 2.83464567;
   rpuCm:   Result := aVal * 28.3464567;
   rpuInch: Result := aVal * 72.0;
Else
   Result := aVal;
   End;
End;

Function TNeoReportPageSettings.PageWidthPt : Single;
Var
   LW, LH : Single;
Begin
Case Size Of
   rpsA4:          Begin LW := 595.28; LH := 841.89; End;
   rpsA5:          Begin LW := 419.53; LH := 595.28; End;
   rpsA3:          Begin LW := 841.89; LH := 1190.55; End;
   rpsLetter:      Begin LW := 612.0;  LH := 792.0; End;
   rpsLegal:       Begin LW := 612.0;  LH := 1008.0; End;
   rpsThermal80mm: Begin LW := 226.77; LH := 841.89; End;
   rpsThermal58mm: Begin LW := 164.41; LH := 841.89; End;
Else
   Begin
   LW := Max(72.0, ToPoints(CustomWidth));
   LH := Max(72.0, ToPoints(CustomHeight));
   End;
   End;
If Orientation = rpoLandscape Then
   Result := LH
Else
   Result := LW;
End;

Function TNeoReportPageSettings.PageHeightPt : Single;
Var
   LW, LH : Single;
Begin
Case Size Of
   rpsA4:          Begin LW := 595.28; LH := 841.89; End;
   rpsA5:          Begin LW := 419.53; LH := 595.28; End;
   rpsA3:          Begin LW := 841.89; LH := 1190.55; End;
   rpsLetter:      Begin LW := 612.0;  LH := 792.0; End;
   rpsLegal:       Begin LW := 612.0;  LH := 1008.0; End;
   rpsThermal80mm: Begin LW := 226.77; LH := 841.89; End;
   rpsThermal58mm: Begin LW := 164.41; LH := 841.89; End;
Else
   Begin
   LW := Max(72.0, ToPoints(CustomWidth));
   LH := Max(72.0, ToPoints(CustomHeight));
   End;
   End;
If Orientation = rpoLandscape Then
   Result := LW
Else
   Result := LH;
End;

Function TNeoReportPageSettings.MarginsPt : TNeoReportMargins;
Begin
Result.Left   := ToPoints(Margins.Left);
Result.Top    := ToPoints(Margins.Top);
Result.Right  := ToPoints(Margins.Right);
Result.Bottom := ToPoints(Margins.Bottom);
End;

{ TNeoReportPagePlan }

Constructor TNeoReportPagePlan.Create(Const aW, aH : Single);
Begin
Inherited Create;
PageWidth  := aW;
PageHeight := aH;
Placements := TList<TNeoReportPlacement>.Create;
End;

Destructor TNeoReportPagePlan.Destroy;
Begin
Placements.Free;
Inherited Destroy;
End;

{ TNeoReportBuild }

Constructor TNeoReportBuild.Create;
Begin
Inherited Create;
FPages      := TObjectList<TNeoReportPagePlan>.Create(True);
FVariables  := TDictionary<String, String>.Create;
FReportAgg  := TNeoReportAggregator.Create;
FGeneratedAt := Now;
End;

Destructor TNeoReportBuild.Destroy;
Begin
FReportAgg.Free;
FVariables.Free;
FPages.Free;
Inherited Destroy;
End;

Function TNeoReportBuild.PageCount : Integer;
Begin
Result := FPages.Count;
End;

Function TNeoReportBuild.PageSizePt(Const aPageIndex : Integer) : TSizeF;
Begin
If (aPageIndex >= 0) And (aPageIndex < FPages.Count) Then
   Result := TSizeF.Create(FPages[aPageIndex].PageWidth, FPages[aPageIndex].PageHeight)
Else
   Result := TSizeF.Create(FPageSettings.PageWidthPt, FPageSettings.PageHeightPt);
End;

Function TNeoReportBuild.MakeEvalCtx(Const aPage : TNeoReportPagePlan; Const aRowIndex, aGroupIndex : Integer;
   Const aGroupValue : String; Const aGroupAgg : TNeoReportAggregator) : TNeoReportEvalContext;
Begin
Result.PageNumber    := aPage.PageNumber;
Result.TotalPages    := FPages.Count;
Result.DocPageNumber := aPage.DocPageNumber;
Result.DocTotalPages := aPage.DocTotalPages;
Result.RowIndex      := aRowIndex;
Result.GroupIndex    := aGroupIndex;
Result.GroupValue    := aGroupValue;
Result.DataSource    := FDataSource;
Result.GroupAgg      := aGroupAgg;
Result.ReportAgg     := FReportAgg;
Result.Variables     := FVariables;
Result.GeneratedAt   := FGeneratedAt;
End;

Procedure TNeoReportBuild.RenderWatermark(Const aCanvas : ISkCanvas; Const aBand : TNeoReportBand;
   Const aW, aH : Single; Const aCtx : TNeoReportEvalContext);
Var
   LTxt    : String;
   LSpec   : TNeoReportFontSpec;
   LFont   : ISkFont;
   LBounds : TRectF;
   LPaint  : ISkPaint;
Begin
If (aBand = Nil) Or (aBand.PropWatermarkText = '') Then
   Exit;
LTxt := TNeoReportFormatter.ResolveTokens(aBand.PropWatermarkText, aCtx);
If LTxt = '' Then
   Exit;
LSpec := TNeoReportFontManager.DefaultFontSpec;
LSpec.Size   := aBand.PropWatermarkSize;
LSpec.Weight := rfwBold;
LSpec.Color  := aBand.PropWatermarkColor;
LFont := TNeoReportFontManager.Current.MakeSkFont(LSpec);
LFont.MeasureText(LTxt, LBounds);
LPaint := TSkPaint.Create;
LPaint.AntiAlias := True;
LPaint.Color     := aBand.PropWatermarkColor;

aCanvas.Save;
Try
   aCanvas.Translate(aW * 0.5, aH * 0.5);
   aCanvas.Rotate(aBand.PropWatermarkAngle);
   aCanvas.DrawSimpleText(LTxt, -LBounds.Width * 0.5, LBounds.Height * 0.35, LFont, LPaint);
Finally
   aCanvas.Restore;
   End;
End;

Function BandMatchesParity(Const aBand : TNeoReportBand; Const aPageNum : Integer) : Boolean;
Begin
Case aBand.Parity Of
   rppOddOnly:  Result := (aPageNum Mod 2) = 1;
   rppEvenOnly: Result := (aPageNum Mod 2) = 0;
Else
   Result := True;
   End;
End;

Procedure TNeoReportBuild.RenderPageInternal(Const aPageIdx : Integer; Const aCanvas : ISkCanvas;
   Const aGlobalPageOffset, aGlobalTotalOverride : Integer);
Var
   LPage    : TNeoReportPagePlan;
   LMargins : TNeoReportMargins;
   LCtx     : TNeoReportEvalContext;
   LBgPaint : ISkPaint;
   LUsableW : Single;
   LSz      : TSizeF;
   I        : Integer;
   LP       : TNeoReportPlacement;
   LGTemp   : TNeoReportAggregator;
   K        : Integer;
   LIsFirst : Boolean;
   LIsLast  : Boolean;
Begin
If (aPageIdx < 0) Or (aPageIdx >= FPages.Count) Or (aCanvas = Nil) Then
   Exit;
LPage    := FPages[aPageIdx];
LMargins := FPageSettings.MarginsPt;
LUsableW := Max(20.0, LPage.PageWidth - LMargins.Left - LMargins.Right);
LIsFirst := (aPageIdx = 0);
LIsLast  := (aPageIdx = FPages.Count - 1);

{ Fundo da página }
LBgPaint := TSkPaint.Create;
If FPageSettings.BackgroundColor <> TAlphaColors.Null Then
   LBgPaint.Color := FPageSettings.BackgroundColor
Else
   LBgPaint.Color := TAlphaColors.White;
aCanvas.DrawRect(TRectF.Create(0, 0, LPage.PageWidth, LPage.PageHeight), LBgPaint);

LCtx := MakeEvalCtx(LPage, -1, 0, '', Nil);
If aGlobalPageOffset > 0 Then
   LCtx.PageNumber := LPage.PageNumber + aGlobalPageOffset;
If aGlobalTotalOverride > 0 Then
   LCtx.TotalPages := aGlobalTotalOverride;

{ Camada de Background + Marca d'água }
If (FBackground <> Nil) And BandMatchesParity(FBackground, LPage.DocPageNumber) Then
   Begin
   If FBackground.Children.Count > 0 Then
      FBackground.Render(aCanvas, TRectF.Create(0, 0, LPage.PageWidth, LPage.PageHeight), LCtx);
   RenderWatermark(aCanvas, FBackground, LPage.PageWidth, LPage.PageHeight, LCtx);
   End;

{ PageHeader }
If (FPageHeader <> Nil) And BandMatchesParity(FPageHeader, LPage.DocPageNumber) And
   (Not (LIsFirst And FPageHeader.PropSuppressFirst)) And (Not (LIsLast And FPageHeader.PropSuppressLast)) Then
   Begin
   LSz := FPageHeader.Measure(LUsableW, LCtx);
   FPageHeader.Render(aCanvas, TRectF.Create(LMargins.Left, LMargins.Top,
      LMargins.Left + LUsableW, LMargins.Top + LSz.Height), LCtx);
   End;

{ Placements do corpo (ReportHeader, GroupHeader, Detail, Tables, GroupFooter, ReportSummary) }
For I := 0 To LPage.Placements.Count - 1 Do
   Begin
   LP := LPage.Placements[I];
   LGTemp := Nil;
   Try
      If (Length(LP.GroupAggSnap) > 0) Or (LP.GroupCountSnap > 0) Then
         Begin
         LGTemp := TNeoReportAggregator.Create;
         For K := 0 To LP.GroupCountSnap - 1 Do
            LGTemp.IncCount;
         For K := 0 To High(LP.GroupAggSnap) Do
            LGTemp.AccumulateValue(LP.GroupAggSnap[K].Key, LP.GroupAggSnap[K].Value);
         End;
      LCtx := MakeEvalCtx(LPage, LP.RowIndex, LP.GroupIndex, LP.GroupValue, LGTemp);
      If aGlobalPageOffset > 0 Then
         LCtx.PageNumber := LPage.PageNumber + aGlobalPageOffset;
      If aGlobalTotalOverride > 0 Then
         LCtx.TotalPages := aGlobalTotalOverride;

      If LP.ZebraBg <> TAlphaColors.Null Then
         Begin
         LBgPaint.Color := LP.ZebraBg;
         aCanvas.DrawRect(LP.Rect, LBgPaint);
         End;

      If LP.IsTableSlice And (LP.Element Is TNeoReportTableElement) Then
         TNeoReportTableElement(LP.Element).RenderRowRange(aCanvas, LP.Rect,
            LP.TableStartRow, LP.TableEndRow, LP.TableIncHeader, LP.TableIncFooter, LCtx)
      Else If LP.Band <> Nil Then
         LP.Band.Render(aCanvas, LP.Rect, LCtx);
   Finally
      LGTemp.Free;
      End;
   End;

{ PageFooter }
If (FPageFooter <> Nil) And BandMatchesParity(FPageFooter, LPage.DocPageNumber) And
   (Not (LIsFirst And FPageFooter.PropSuppressFirst)) And (Not (LIsLast And FPageFooter.PropSuppressLast)) Then
   Begin
   LCtx := MakeEvalCtx(LPage, -1, 0, '', Nil);
   If aGlobalPageOffset > 0 Then
      LCtx.PageNumber := LPage.PageNumber + aGlobalPageOffset;
   If aGlobalTotalOverride > 0 Then
      LCtx.TotalPages := aGlobalTotalOverride;
   LSz := FPageFooter.Measure(LUsableW, LCtx);
   FPageFooter.Render(aCanvas, TRectF.Create(LMargins.Left, LPage.PageHeight - LMargins.Bottom - LSz.Height,
      LMargins.Left + LUsableW, LPage.PageHeight - LMargins.Bottom), LCtx);
   End;
End;

Procedure TNeoReportBuild.BakeVectorPictures;
Var
   I       : Integer;
   LPage   : TNeoReportPagePlan;
   LRec    : ISkPictureRecorder;
   LCanvas : ISkCanvas;
Begin
SetLength(FPictures, FPages.Count);
For I := 0 To FPages.Count - 1 Do
   Begin
   LPage := FPages[I];
   LRec  := TSkPictureRecorder.Create;
   LCanvas := LRec.BeginRecording(LPage.PageWidth, LPage.PageHeight);
   RenderPageInternal(I, LCanvas, 0, 0);
   FPictures[I] := LRec.FinishRecording;
   End;
End;

Procedure TNeoReportBuild.RenderPageToCanvas(Const aPageIndex : Integer; Const aCanvas : ISkCanvas);
Begin
If (aPageIndex < 0) Or (aPageIndex >= FPages.Count) Or (aCanvas = Nil) Then
   Exit;
If (aPageIndex <= High(FPictures)) And (FPictures[aPageIndex] <> Nil) Then
   aCanvas.DrawPicture(FPictures[aPageIndex])
Else
   RenderPageInternal(aPageIndex, aCanvas, 0, 0);
End;

Function TNeoReportBuild.RenderPageToImage(Const aPageIndex : Integer; Const aDPI : Single) : ISkImage;
Var
   LSz     : TSizeF;
   LScale  : Single;
   LPixW   : Integer;
   LPixH   : Integer;
   LSurf   : ISkSurface;
   LCanvas : ISkCanvas;
Begin
Result := Nil;
If (aPageIndex < 0) Or (aPageIndex >= FPages.Count) Then
   Exit;
LSz    := PageSizePt(aPageIndex);
LScale := Max(0.5, aDPI / 72.0);
LPixW  := Max(1, Round(LSz.Width * LScale));
LPixH  := Max(1, Round(LSz.Height * LScale));
LSurf  := TSkSurface.MakeRaster(LPixW, LPixH);
If LSurf = Nil Then
   Exit;
LCanvas := LSurf.Canvas;
LCanvas.Save;
Try
   LCanvas.Scale(LScale, LScale);
   RenderPageToCanvas(aPageIndex, LCanvas);
Finally
   LCanvas.Restore;
   End;
Result := LSurf.MakeImageSnapshot;
End;

Function TNeoReportBuild.BuildSkMetadata : TSkPDFMetadata;
Begin
Result := TSkPDFMetadata.Create(
   FMetadata.Title,
   FMetadata.Author,
   FMetadata.Subject,
   FMetadata.Keywords,
   FMetadata.Creator,
   FGeneratedAt,
   FGeneratedAt,
   FMetadata.Producer,
   Max(72.0, FMetadata.RasterDPI),
   FMetadata.PdfA);
End;

Procedure TNeoReportBuild.WritePagesToDocument(Const aDoc : ISkDocument; Const aGlobalPageOffset : Integer);
Var
   I       : Integer;
   LPage   : TNeoReportPagePlan;
   LCanvas : ISkCanvas;
Begin
If aDoc = Nil Then
   Exit;
For I := 0 To FPages.Count - 1 Do
   Begin
   LPage   := FPages[I];
   LCanvas := aDoc.BeginPage(LPage.PageWidth, LPage.PageHeight);
   Try
      If (aGlobalPageOffset = 0) And (I <= High(FPictures)) And (FPictures[I] <> Nil) Then
         LCanvas.DrawPicture(FPictures[I])
      Else
         RenderPageInternal(I, LCanvas, aGlobalPageOffset, 0);
   Finally
      aDoc.EndPage;
      End;
   End;
End;

Procedure TNeoReportBuild.SaveToStream(Const aStream : TStream);
Var
   LDoc : ISkDocument;
Begin
If aStream = Nil Then
   Exit;
LDoc := TSkDocument.MakePDF(aStream, BuildSkMetadata);
Try
   WritePagesToDocument(LDoc, 0);
Finally
   LDoc.Close;
   End;
End;

Function TNeoReportBuild.SaveToFile(Const aFilePath : String) : String;
Var
   LDir    : String;
   LStream : TFileStream;
Begin
Result := aFilePath;
LDir   := ExtractFilePath(aFilePath);
If (LDir <> '') And (Not TDirectory.Exists(LDir)) Then
   TDirectory.CreateDirectory(LDir);
LStream := TFileStream.Create(aFilePath, fmCreate);
Try
   SaveToStream(LStream);
Finally
   LStream.Free;
   End;
End;

Function TNeoReportBuild.ToBytes : TBytes;
Var
   LMem : TMemoryStream;
Begin
LMem := TMemoryStream.Create;
Try
   SaveToStream(LMem);
   SetLength(Result, LMem.Size);
   If LMem.Size > 0 Then
      Move(LMem.Memory^, Result[0], LMem.Size);
Finally
   LMem.Free;
   End;
End;

Class Procedure TNeoReportBuild.SharePdfFile(Const aFilePath, aTitle : String);
{$IFDEF ANDROID}
Var
   LIntent : JIntent;
   LFile   : JFile;
   LUri    : Jnet_Uri;
   LShare  : JIntent;
{$ENDIF}
{$IFDEF IOS}
Var
   LUrl        : NSURL;
   LItems      : NSArray;
   LController : UIActivityViewController;
   LRoot       : UIViewController;
{$ENDIF}
Begin
If Not TFile.Exists(aFilePath) Then
   Exit;
{$IFDEF MSWINDOWS}
ShellExecute(0, 'open', PChar(aFilePath), Nil, Nil, SW_SHOWNORMAL);
{$ENDIF}
{$IFDEF ANDROID}
Try
   LFile := TJFile.JavaClass.init(StringToJString(aFilePath));
   LUri  := TAndroidHelper.JFileToJURI(LFile);
   If LUri = Nil Then
      Exit;
   LIntent := TJIntent.JavaClass.init(TJIntent.JavaClass.ACTION_SEND);
   LIntent.setType(StringToJString('application/pdf'));
   LIntent.putExtra(TJIntent.JavaClass.EXTRA_STREAM, TJParcelable.Wrap(LUri));
   LIntent.putExtra(TJIntent.JavaClass.EXTRA_SUBJECT, StringToJString(aTitle));
   LIntent.addFlags(TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION);
   LShare := TJIntent.JavaClass.createChooser(LIntent, StrToJCharSequence(aTitle));
   LShare.addFlags(TJIntent.JavaClass.FLAG_GRANT_READ_URI_PERMISSION);
   TAndroidHelper.Activity.startActivity(LShare);
Except
   { Exige Project Options -> Entitlement List -> Secure File Sharing = True no Android }
   End;
{$ENDIF}
{$IFDEF IOS}
LUrl := TNSURL.Wrap(TNSURL.OCClass.fileURLWithPath(StrToNSStr(aFilePath)));
LItems := TNSArray.Wrap(TNSArray.OCClass.arrayWithObject(NSObjectToID(LUrl)));
LController := TUIActivityViewController.Wrap(
   TUIActivityViewController.Alloc.initWithActivityItems(LItems, Nil));
LRoot := TiOSHelper.SharedApplication.keyWindow.rootViewController;
If LRoot <> Nil Then
   LRoot.presentViewController(LController, True, Nil);
{$ENDIF}
End;

Function TNeoReportBuild.Share(Const aTitle, aFileName : String) : String;
Var
   LName : String;
   LPath : String;
Begin
LName := Trim(aFileName);
If LName = '' Then
   LName := 'NeoUI_Report_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.pdf';
If Not LName.EndsWith('.pdf', True) Then
   LName := LName + '.pdf';
LPath := TPath.Combine(TPath.GetTempPath, LName);
SaveToFile(LPath);
SharePdfFile(LPath, aTitle);
Result := LPath;
End;

{ TNeoReportEngine }

Class Function TNeoReportEngine.DefaultPageSettings : TNeoReportPageSettings;
Begin
Result.Size             := rpsA4;
Result.Orientation      := rpoPortrait;
Result.UnitKind         := rpuMm;
Result.CustomWidth      := 210.0;
Result.CustomHeight     := 297.0;
Result.Margins.Left     := 12.0;
Result.Margins.Top      := 12.0;
Result.Margins.Right    := 12.0;
Result.Margins.Bottom   := 12.0;
Result.ContinuousHeight := False;
Result.BackgroundColor  := TAlphaColors.White;
End;

Class Function TNeoReportEngine.DefaultMetadata : TNeoReportMetadata;
Begin
Result.Title     := 'NeoUI Report';
Result.Author    := '';
Result.Subject   := '';
Result.Keywords  := '';
Result.Creator   := 'NeoUI.Report (Skia)';
Result.Producer  := 'NeoUI Framework';
Result.PdfA      := False;
Result.RasterDPI := 144.0;
End;

Class Function TNeoReportEngine.BuildReport(Const aPage : TNeoReportPageSettings; Const aMeta : TNeoReportMetadata;
   Const aDataSource : INeoReportDataSource; Const aVariables : TDictionary<String, String>;
   Const aAggFields : TArray<String>; Const aBands : TList<TNeoReportBand>) : TNeoReportBuild;
Var
   LPageW       : Single;
   LPageH       : Single;
   LMargins     : TNeoReportMargins;
   LUsableW     : Single;
   LHeaderH     : Single;
   LFooterH     : Single;
   LContentTop  : Single;
   LContentBot  : Single;
   LBackground  : TNeoReportBand;
   LPageHeader  : TNeoReportBand;
   LReportHdr   : TNeoReportBand;
   LGroupHdr    : TNeoReportBand;
   LDetail      : TNeoReportBand;
   LGroupFtr    : TNeoReportBand;
   LReportSum   : TNeoReportBand;
   LPageFooter  : TNeoReportBand;
   LCurPage     : TNeoReportPagePlan;
   LCurY        : Single;
   LDocPageSeq  : Integer;
   LDocPages    : TList<TNeoReportPagePlan>;
   LGroupAgg    : TNeoReportAggregator;
   LDummyCtx    : TNeoReportEvalContext;
   I            : Integer;
   LRecCount    : Integer;
   LCurGroupVal : String;
   LNewGroupVal : String;
   LGroupIdx    : Integer;
   LColIdx      : Integer;
   LColCount    : Integer;
   LColW        : Single;
   LRowMaxH     : Single;
   LPair        : TPair<String, String>;

   Procedure FinalizeDocGroupPages;
   Var
      K : Integer;
   Begin
   For K := 0 To LDocPages.Count - 1 Do
      LDocPages[K].DocTotalPages := LDocPages.Count;
   LDocPages.Clear;
   End;

   Procedure StartNewPage(Const aResetDocPage : Boolean = False);
   Begin
   If aResetDocPage Then
      Begin
      FinalizeDocGroupPages;
      LDocPageSeq := 1;
      End
   Else
      Inc(LDocPageSeq);

   LCurPage := TNeoReportPagePlan.Create(LPageW, LPageH);
   LCurPage.PageNumber    := Result.FPages.Count + 1;
   LCurPage.DocPageNumber := LDocPageSeq;
   LCurPage.DocTotalPages := LDocPageSeq;
   Result.FPages.Add(LCurPage);
   LDocPages.Add(LCurPage);
   LCurY := LContentTop;
   End;

   Procedure EnsureSpace(Const aNeededH : Single);
   Begin
   If aPage.ContinuousHeight Then
      Exit;
   If (LCurY + aNeededH > LContentBot) And (LCurY > LContentTop + 1.0) Then
      StartNewPage(False);
   End;

   Function SnapshotGroupAgg : TArray<TPair<String, Double>>;
   Var
      K : Integer;
   Begin
   SetLength(Result, Length(aAggFields));
   For K := 0 To High(aAggFields) Do
      Result[K] := TPair<String, Double>.Create(aAggFields[K], LGroupAgg.GetAgg(rakSum, aAggFields[K]));
   End;

   Procedure PlaceBandOrSplitTables(Const aBand : TNeoReportBand; Const aRowIndex, aGroupIdx : Integer;
      Const aGroupVal : String; Const aZebraBg : TAlphaColor; Const aCaptureGroupSnap : Boolean);
   Var
      LCtx     : TNeoReportEvalContext;
      LSz      : TSizeF;
      LP       : TNeoReportPlacement;
      LChild   : TNeoReportElement;
      LTable   : TNeoReportTableElement;
      LRows    : Integer;
      LRowCur  : Integer;
      LFitRows : Integer;
      LRemH    : Single;
      LNeedH   : Single;
      LEndRow  : Integer;
      LIncHdr  : Boolean;
      LIncFtr  : Boolean;
   Begin
   If aBand = Nil Then
      Exit;
   LCtx := LDummyCtx;
   LCtx.RowIndex   := aRowIndex;
   LCtx.GroupIndex := aGroupIdx;
   LCtx.GroupValue := aGroupVal;
   LCtx.GroupAgg   := LGroupAgg;
   LCtx.ReportAgg  := Result.FReportAgg;
   If Not aBand.IsVisible(LCtx) Then
      Exit;

   { Caso especial: banda contendo uma única Tabela longa -> fatiamento automático por página! }
   If (aBand.Children.Count = 1) And (aBand.Children[0] Is TNeoReportTableElement) And (Not aPage.ContinuousHeight) Then
      Begin
      LTable := TNeoReportTableElement(aBand.Children[0]);
      LRows  := LTable.RowCountFor(LCtx);
      LSz    := LTable.Measure(LUsableW, LCtx);
      If LCurY + LSz.Height > LContentBot Then
         Begin
         LRowCur := 0;
         While (LRowCur < LRows) Or ((LRowCur = 0) And (LRows = 0)) Do
            Begin
            LIncHdr := (LRowCur = 0) Or LTable.PropRepeatHeader;
            LNeedH  := IfThen(LIncHdr, LTable.PropHeaderHeight, 0) + LTable.PropRowHeight;
            If LCurY + LNeedH > LContentBot Then
               StartNewPage(False);
            LRemH := LContentBot - LCurY - IfThen(LIncHdr, LTable.PropHeaderHeight, 0);
            LFitRows := Max(1, Trunc(LRemH / Max(1.0, LTable.PropRowHeight)));
            LEndRow  := Min(LRows - 1, LRowCur + LFitRows - 1);
            LIncFtr  := (LEndRow >= LRows - 1) And LTable.GetHasFooter;
            If LIncFtr And (LCurY + IfThen(LIncHdr, LTable.PropHeaderHeight, 0) +
               ((LEndRow - LRowCur + 1) + 1) * LTable.PropRowHeight > LContentBot) And (LEndRow > LRowCur) Then
               Begin
               Dec(LEndRow);
               LIncFtr := False;
               End;
            LNeedH := IfThen(LIncHdr, LTable.PropHeaderHeight, 0) +
               Max(0, LEndRow - LRowCur + 1) * LTable.PropRowHeight +
               IfThen(LIncFtr, LTable.PropRowHeight, 0);

            LP := Default(TNeoReportPlacement);
            LP.Element        := LTable;
            LP.IsTableSlice   := True;
            LP.TableStartRow  := LRowCur;
            LP.TableEndRow    := LEndRow;
            LP.TableIncHeader := LIncHdr;
            LP.TableIncFooter := LIncFtr;
            LP.RowIndex       := aRowIndex;
            LP.GroupIndex     := aGroupIdx;
            LP.GroupValue     := aGroupVal;
            LP.Rect           := TRectF.Create(LMargins.Left, LCurY, LMargins.Left + LUsableW, LCurY + LNeedH);
            LCurPage.Placements.Add(LP);
            LCurY := LCurY + LNeedH;
            If LRows = 0 Then
               Break;
            LRowCur := LEndRow + 1;
            End;
         Exit;
         End;
      End;

   LSz := aBand.Measure(LUsableW, LCtx);
   EnsureSpace(LSz.Height);

   LP := Default(TNeoReportPlacement);
   LP.Band       := aBand;
   LP.RowIndex   := aRowIndex;
   LP.GroupIndex := aGroupIdx;
   LP.GroupValue := aGroupVal;
   LP.ZebraBg    := aZebraBg;
   If aCaptureGroupSnap Then
      Begin
      LP.GroupAggSnap   := SnapshotGroupAgg;
      LP.GroupCountSnap := LGroupAgg.Count;
      End;
   LP.Rect := TRectF.Create(LMargins.Left, LCurY, LMargins.Left + LUsableW, LCurY + LSz.Height);
   LCurPage.Placements.Add(LP);
   LCurY := LCurY + LSz.Height;
   End;

Begin
Result := TNeoReportBuild.Create;
Result.FPageSettings := aPage;
Result.FMetadata     := aMeta;
Result.FDataSource   := aDataSource;
If aVariables <> Nil Then
   For LPair In aVariables Do
      Result.FVariables.AddOrSetValue(LowerCase(Trim(LPair.Key)), LPair.Value);

LBackground := Nil;
LPageHeader := Nil;
LReportHdr  := Nil;
LGroupHdr   := Nil;
LDetail     := Nil;
LGroupFtr   := Nil;
LReportSum  := Nil;
LPageFooter := Nil;

For I := 0 To aBands.Count - 1 Do
   Case aBands[I].Kind Of
      rbkBackground:    LBackground := aBands[I];
      rbkPageHeader:    LPageHeader := aBands[I];
      rbkReportHeader:  LReportHdr  := aBands[I];
      rbkGroupHeader:   LGroupHdr   := aBands[I];
      rbkDetail:        LDetail     := aBands[I];
      rbkGroupFooter:   LGroupFtr   := aBands[I];
      rbkReportSummary: LReportSum  := aBands[I];
      rbkPageFooter:    LPageFooter := aBands[I];
      End;

Result.FBackground := LBackground;
Result.FPageHeader := LPageHeader;
Result.FPageFooter := LPageFooter;

LPageW   := aPage.PageWidthPt;
LPageH   := aPage.PageHeightPt;
LMargins := aPage.MarginsPt;
LUsableW := Max(20.0, LPageW - LMargins.Left - LMargins.Right);

LDummyCtx := Default(TNeoReportEvalContext);
LDummyCtx.PageNumber    := 1;
LDummyCtx.TotalPages    := 1;
LDummyCtx.DocPageNumber := 1;
LDummyCtx.DocTotalPages := 1;
LDummyCtx.RowIndex      := -1;
LDummyCtx.DataSource    := aDataSource;
LDummyCtx.Variables     := Result.FVariables;
LDummyCtx.ReportAgg     := Result.FReportAgg;
LDummyCtx.GeneratedAt   := Result.FGeneratedAt;

If LPageHeader <> Nil Then
   LHeaderH := LPageHeader.Measure(LUsableW, LDummyCtx).Height + 4.0
Else
   LHeaderH := 0.0;

If LPageFooter <> Nil Then
   LFooterH := LPageFooter.Measure(LUsableW, LDummyCtx).Height + 4.0
Else
   LFooterH := 0.0;

LContentTop := LMargins.Top + LHeaderH;
LContentBot := LPageH - LMargins.Bottom - LFooterH;

LDocPages := TList<TNeoReportPagePlan>.Create;
LGroupAgg := TNeoReportAggregator.Create;
Try
   LDocPageSeq := 0;
   StartNewPage(False);

   { 1. ReportHeader }
   If LReportHdr <> Nil Then
      Begin
      PlaceBandOrSplitTables(LReportHdr, -1, 0, '', TAlphaColors.Null, False);
      If LReportHdr.PropStartNewAfter Then
         StartNewPage(LReportHdr.PropResetPageNum);
      End;

   { 2. Detail + Grupos }
   If aDataSource <> Nil Then
      LRecCount := aDataSource.RecordCount
   Else
      LRecCount := 0;

   LCurGroupVal := '';
   LGroupIdx    := -1;
   LColCount    := 1;
   If LDetail <> Nil Then
      LColCount := Max(1, LDetail.PropColumns);

   If (LDetail <> Nil) And (LRecCount > 0) Then
      Begin
      LColIdx  := 0;
      LRowMaxH := 0;
      LColW    := (LUsableW - Max(0, LColCount - 1) * LDetail.PropColumnGap) / LColCount;

      For I := 0 To LRecCount - 1 Do
         Begin
         { Quebra de grupo }
         If (LGroupHdr <> Nil) And (LGroupHdr.PropGroupField <> '') Then
            Begin
            LNewGroupVal := aDataSource.GetFieldString(I, LGroupHdr.PropGroupField);
            If (I = 0) Or (Not SameText(LNewGroupVal, LCurGroupVal)) Then
               Begin
               If (I > 0) Then
                  Begin
                  If LColIdx > 0 Then
                     Begin
                     LCurY   := LCurY + LRowMaxH;
                     LColIdx := 0;
                     LRowMaxH := 0;
                     End;
                  If LGroupFtr <> Nil Then
                     PlaceBandOrSplitTables(LGroupFtr, I - 1, LGroupIdx, LCurGroupVal, TAlphaColors.Null, True);
                  If LGroupHdr.PropStartNewPage Then
                     StartNewPage(LGroupHdr.PropResetPageNum);
                  End;
               LGroupAgg.Reset;
               Inc(LGroupIdx);
               LCurGroupVal := LNewGroupVal;
               PlaceBandOrSplitTables(LGroupHdr, I, LGroupIdx, LCurGroupVal, TAlphaColors.Null, False);
               End;
            End;

         { Acumula agregações }
         Result.FReportAgg.Accumulate(aDataSource, I, aAggFields);
         LGroupAgg.Accumulate(aDataSource, I, aAggFields);

         If LColCount = 1 Then
            Begin
            Var LZebra : TAlphaColor;
            If (I Mod 2) = 0 Then
               LZebra := LDetail.PropZebraEven
            Else
               LZebra := LDetail.PropZebraOdd;
            PlaceBandOrSplitTables(LDetail, I, Max(0, LGroupIdx), LCurGroupVal, LZebra, False);
            End
         Else
            Begin
            { Layout multi-colunas (Etiquetas / Catálogos) }
            Var LCtx : TNeoReportEvalContext := LDummyCtx;
            LCtx.RowIndex   := I;
            LCtx.GroupIndex := Max(0, LGroupIdx);
            LCtx.GroupValue := LCurGroupVal;
            Var LSz : TSizeF := LDetail.Measure(LColW, LCtx);
            If (LColIdx = 0) Then
               EnsureSpace(LSz.Height);
            Var LX : Single := LMargins.Left + LColIdx * (LColW + LDetail.PropColumnGap);
            Var LP : TNeoReportPlacement := Default(TNeoReportPlacement);
            LP.Band       := LDetail;
            LP.RowIndex   := I;
            LP.GroupIndex := Max(0, LGroupIdx);
            LP.GroupValue := LCurGroupVal;
            LP.Rect       := TRectF.Create(LX, LCurY, LX + LColW, LCurY + LSz.Height);
            LCurPage.Placements.Add(LP);
            LRowMaxH := Max(LRowMaxH, LSz.Height);
            Inc(LColIdx);
            If LColIdx >= LColCount Then
               Begin
               LCurY    := LCurY + LRowMaxH + LDetail.PropGap;
               LColIdx  := 0;
               LRowMaxH := 0;
               End;
            End;
         End;

      If LColIdx > 0 Then
         LCurY := LCurY + LRowMaxH;

      If (LGroupHdr <> Nil) And (LGroupHdr.PropGroupField <> '') And (LGroupFtr <> Nil) Then
         PlaceBandOrSplitTables(LGroupFtr, LRecCount - 1, Max(0, LGroupIdx), LCurGroupVal, TAlphaColors.Null, True);
      End
   Else If (LDetail <> Nil) And (LRecCount = 0) And (LDetail.Children.Count > 0) Then
      Begin
      { Modo livre (sem DataSource): renderiza o Detail uma vez }
      PlaceBandOrSplitTables(LDetail, -1, 0, '', TAlphaColors.Null, False);
      End;

   { 3. ReportSummary }
   If LReportSum <> Nil Then
      Begin
      If LReportSum.PropPrintAtBottom And (Not aPage.ContinuousHeight) Then
         Begin
         Var LSzSum : TSizeF := LReportSum.Measure(LUsableW, LDummyCtx);
         If LCurY + LSzSum.Height > LContentBot Then
            StartNewPage(False);
         LCurY := Max(LCurY, LContentBot - LSzSum.Height);
         End;
      PlaceBandOrSplitTables(LReportSum, LRecCount - 1, Max(0, LGroupIdx), LCurGroupVal, TAlphaColors.Null, True);
      End;

   { Altura contínua (Bobina Térmica 80mm / 58mm) }
   If aPage.ContinuousHeight And (Result.FPages.Count > 0) Then
      Result.FPages[0].PageHeight := Max(120.0, LCurY + LFooterH + LMargins.Bottom);

   FinalizeDocGroupPages;
   Result.BakeVectorPictures;
Finally
   LGroupAgg.Free;
   LDocPages.Free;
   End;
End;

{ TNeoReportBatch }

Constructor TNeoReportBatch.Create;
Begin
Inherited Create;
FMetadata := TNeoReportEngine.DefaultMetadata;
End;

Destructor TNeoReportBatch.Destroy;
Begin
If FActive Then
   Finish;
Inherited Destroy;
End;

Function TNeoReportBatch.BeginFile(Const aFilePath, aTitle : String) : TNeoReportBatch;
Var
   LDir : String;
Begin
Result    := Self;
FFilePath := aFilePath;
If aTitle <> '' Then
   FMetadata.Title := aTitle;
LDir := ExtractFilePath(aFilePath);
If (LDir <> '') And (Not TDirectory.Exists(LDir)) Then
   TDirectory.CreateDirectory(LDir);
FStream     := TFileStream.Create(aFilePath, fmCreate);
FOwnsStream := True;
FDocument   := TSkDocument.MakePDF(FStream, TSkPDFMetadata.Create(
   FMetadata.Title, FMetadata.Author, FMetadata.Subject, FMetadata.Keywords,
   FMetadata.Creator, Now, Now, FMetadata.Producer, 144.0, FMetadata.PdfA));
FDocCount   := 0;
FTotalPages := 0;
FActive     := True;
End;

Function TNeoReportBatch.BeginStream(Const aStream : TStream; Const aTitle : String) : TNeoReportBatch;
Begin
Result      := Self;
FFilePath   := '';
If aTitle <> '' Then
   FMetadata.Title := aTitle;
FStream     := aStream;
FOwnsStream := False;
FDocument   := TSkDocument.MakePDF(FStream, TSkPDFMetadata.Create(
   FMetadata.Title, FMetadata.Author, FMetadata.Subject, FMetadata.Keywords,
   FMetadata.Creator, Now, Now, FMetadata.Producer, 144.0, FMetadata.PdfA));
FDocCount   := 0;
FTotalPages := 0;
FActive     := True;
End;

Function TNeoReportBatch.AddBuild(Const aBuild : TNeoReportBuild; Const aFreeBuild : Boolean) : TNeoReportBatch;
Begin
Result := Self;
If (Not FActive) Or (FDocument = Nil) Or (aBuild = Nil) Then
   Exit;
Try
   aBuild.WritePagesToDocument(FDocument, FTotalPages);
   Inc(FDocCount);
   Inc(FTotalPages, aBuild.PageCount);
Finally
   If aFreeBuild Then
      aBuild.Free;
   End;
End;

Function TNeoReportBatch.Finish : String;
Begin
Result := FFilePath;
If Not FActive Then
   Exit;
FActive := False;
If FDocument <> Nil Then
   Begin
   FDocument.Close;
   FDocument := Nil;
   End;
If FOwnsStream And (FStream <> Nil) Then
   FreeAndNil(FStream)
Else
   FStream := Nil;
End;

End.
