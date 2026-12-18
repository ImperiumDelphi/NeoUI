(*******************************************************************************
  NeoUI.Report.Elements - Elementos Vetoriais, Tipografia e Layouts para PDF
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Contém todos os elementos renderizáveis no ISkCanvas do NeoUI.Report:
  - Formas geométricas: Line, Divider, Rect, RoundRect, Circle, Oval, Arc,
    PieSlice, Polygon, Star, Polyline, Path (SVG path)
  - Tipografia: Text, RichText (ISkParagraph), Field, Badge, KeyValue
  - Mídia/Vetores: Image (File/Stream/Bytes/Base64/URL/ISkImage), Icon (ISIcons),
    Svg (ISkSVGDOM), QRCode (vetorial), Barcode 1D (Code128/ITF25/Code39/EAN13),
    CheckBox, ProgressBar, Signature, CustomDraw (Charts/Skia livre)
  - Layouts: Row, Column, Box/Card, Spacer, Table (com quebra de página)
*******************************************************************************)
Unit NeoUI.Report.Elements;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Variants,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.Report.Fonts,
   NeoUI.Report.Data;

Type
   TNeoReportElement = Class;
   TNeoReportContainer = Class;
   TNeoReportTableElement = Class;

   TNeoReportVisibleFunc = Reference To Function(Const aCtx : TNeoReportEvalContext) : Boolean;
   TNeoReportDrawProc    = Reference To Procedure(Const aCanvas : ISkCanvas; Const aRect : TRectF;
      Const aCtx : TNeoReportEvalContext);

   { Mini-DSL para Fontes }
   TNeoReportFontWeightPicker<T : Class> = Class
   Private
      FOwner : T;
      FSpec  : ^TNeoReportFontSpec;
   Public
      Constructor Create(Const aOwner : T; Const aSpec : Pointer);
      Function Thin       : T;
      Function ExtraLight : T;
      Function Light      : T;
      Function Regular    : T;
      Function Medium     : T;
      Function SemiBold   : T;
      Function Bold       : T;
      Function ExtraBold  : T;
      Function Black      : T;
   End;

   TNeoReportFontBuilder<T : Class> = Class
   Private
      FOwner  : T;
      FSpec   : ^TNeoReportFontSpec;
      FWeight : TNeoReportFontWeightPicker<TNeoReportFontBuilder<T>>;
   Public
      Constructor Create(Const aOwner : T; Const aSpec : Pointer);
      Destructor  Destroy; Override;
      Function Family(Const aName : String) : TNeoReportFontBuilder<T>;
      Function Size(Const aPt : Single) : TNeoReportFontBuilder<T>;
      Function Weight : TNeoReportFontWeightPicker<TNeoReportFontBuilder<T>>;
      Function Bold(Const aValue : Boolean = True) : TNeoReportFontBuilder<T>;
      Function Italic(Const aValue : Boolean = True) : TNeoReportFontBuilder<T>;
      Function Underline(Const aValue : Boolean = True) : TNeoReportFontBuilder<T>;
      Function StrikeThrough(Const aValue : Boolean = True) : TNeoReportFontBuilder<T>;
      Function Color(Const aColor : TAlphaColor) : TNeoReportFontBuilder<T>;
      Function Background(Const aColor : TAlphaColor) : TNeoReportFontBuilder<T>;
      Function LetterSpacing(Const aPt : Single) : TNeoReportFontBuilder<T>;
      Function LineHeight(Const aMultiplier : Single) : TNeoReportFontBuilder<T>;
      Function Done : T;
   End;

   { Mini-DSL de Alinhamento Horizontal }
   TNeoReportTextAlignPicker<T : Class> = Class
   Private
      FOwner : T;
      FAlign : ^TNeoReportTextAlign;
   Public
      Constructor Create(Const aOwner : T; Const aAlign : Pointer);
      Function Left    : T;
      Function Center  : T;
      Function Right   : T;
      Function Justify : T;
   End;

   { Mini-DSL de Alinhamento Vertical }
   TNeoReportVAlignPicker<T : Class> = Class
   Private
      FOwner  : T;
      FVAlign : ^TNeoReportVAlign;
   Public
      Constructor Create(Const aOwner : T; Const aVAlign : Pointer);
      Function Top    : T;
      Function Center : T;
      Function Bottom : T;
   End;

   { Mini-DSL de Estilo de Traço }
   TNeoReportStrokeStylePicker<T : Class> = Class
   Private
      FOwner : T;
      FStyle : ^TNeoReportStrokeStyle;
   Public
      Constructor Create(Const aOwner : T; Const aStyle : Pointer);
      Function Solid   : T;
      Function Dashed  : T;
      Function Dotted  : T;
      Function DashDot : T;
      Function Double  : T;
   End;

   { Mini-DSL de Formatador de Campo }
   TNeoReportFormatPicker<T : Class> = Class
   Private
      FOwner  : T;
      FKind   : ^TNeoReportFormatKind;
      FMask   : ^String;
      FCustom : ^TNeoReportFormatFunc;
   Public
      Constructor Create(Const aOwner : T; Const aKind, aMask, aCustom : Pointer);
      Function None : T;
      Function Currency(Const aMask : String = '') : T;
      Function Number(Const aMask : String = '#,##0.##') : T;
      Function Percent(Const aMask : String = '0.##') : T;
      Function Date(Const aMask : String = 'dd/mm/yyyy') : T;
      Function DateTime(Const aMask : String = 'dd/mm/yyyy hh:nn') : T;
      Function CpfCnpj : T;
      Function Phone : T;
      Function Custom(Const aFunc : TNeoReportFormatFunc) : T;
   End;

   { Mini-DSL de Ajuste de Imagem }
   TNeoReportImageFitPicker<T : Class> = Class
   Private
      FOwner : T;
      FFit   : ^TNeoReportImageFit;
   Public
      Constructor Create(Const aOwner : T; Const aFit : Pointer);
      Function Contain : T;
      Function Cover   : T;
      Function Stretch : T;
      Function Center  : T;
   End;

   { Mini-DSL de Tipo de Código de Barras }
   TNeoReportBarcodeKindPicker<T : Class> = Class
   Private
      FOwner : T;
      FKind  : ^TNeoReportBarcodeKind;
   Public
      Constructor Create(Const aOwner : T; Const aKind : Pointer);
      Function Code128 : T;
      Function EAN13   : T;
      Function EAN8    : T;
      Function ITF25   : T;
      Function Code39  : T;
   End;

   { Mini-DSL de Bordas de Tabela }
   TNeoReportTableBorderPicker<T : Class> = Class
   Private
      FOwner  : T;
      FBorder : ^TNeoReportTableBorder;
   Public
      Constructor Create(Const aOwner : T; Const aBorder : Pointer);
      Function None       : T;
      Function Horizontal : T;
      Function Grid       : T;
      Function Outline    : T;
   End;

   { Base de todos os elementos do relatório }
   TNeoReportElement = Class Abstract
   Protected
      FAbsolute       : Boolean;
      FAbsX           : Single;
      FAbsY           : Single;
      FWidth          : Single; { <= 0 = auto / disponível }
      FHeight         : Single; { <= 0 = auto }
      FWidthPercent   : Single; { 0..100 }
      FFlex           : Single; { peso em Row }
      FMarginLeft     : Single;
      FMarginTop      : Single;
      FMarginRight    : Single;
      FMarginBottom   : Single;
      FPadLeft        : Single;
      FPadTop         : Single;
      FPadRight       : Single;
      FPadBottom      : Single;
      FFillColor      : TAlphaColor;
      FGradKind       : TNeoReportGradientKind;
      FGradStart      : TAlphaColor;
      FGradEnd        : TAlphaColor;
      FGradAngle      : Single;
      FBorderColor    : TAlphaColor;
      FBorderWidth    : Single;
      FBorderStyle    : TNeoReportStrokeStyle;
      FRadiusTL       : Single;
      FRadiusTR       : Single;
      FRadiusBR       : Single;
      FRadiusBL       : Single;
      FShadowBlur     : Single;
      FShadowOffX     : Single;
      FShadowOffY     : Single;
      FShadowColor    : TAlphaColor;
      FOpacity        : Single;
      FRotation       : Single;
      FLinkUrl        : String;
      FKeepTogether   : Boolean;
      FVisibleWhen    : TNeoReportVisibleFunc;
      FFillPaint      : ISkPaint;
      FStrokePaint    : ISkPaint;
      FPathBuilder    : ISkPathBuilder;
      FRoundRect      : ISkRoundRect;
      Procedure ApplyStrokeStyle(Const aPaint : ISkPaint; Const aStyle : TNeoReportStrokeStyle;
         Const aWidth : Single);
      Function  MakeFillPaint(Const aRect : TRectF) : ISkPaint;
      Procedure DrawBoxChrome(Const aCanvas : ISkCanvas; Const aRect : TRectF);
      Procedure DrawLinkAnnotation(Const aCanvas : ISkCanvas; Const aRect : TRectF;
         Const aCtx : TNeoReportEvalContext);
   Public
      Constructor Create; Virtual;
      Function IsVisible(Const aCtx : TNeoReportEvalContext) : Boolean;
      Function Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Virtual; Abstract;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Virtual; Abstract;

      Function At(Const aX, aY : Single) : TNeoReportElement;
      Function Width(Const aValue : Single) : TNeoReportElement;
      Function Height(Const aValue : Single) : TNeoReportElement;
      Function Size(Const aW, aH : Single) : TNeoReportElement;
      Function WidthPercent(Const aPercent : Single) : TNeoReportElement;
      Function Flex(Const aWeight : Single = 1.0) : TNeoReportElement;
      Function Margins(Const aAll : Single) : TNeoReportElement; Overload;
      Function Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoReportElement; Overload;
      Function Padding(Const aAll : Single) : TNeoReportElement; Overload;
      Function Padding(Const aLeft, aTop, aRight, aBottom : Single) : TNeoReportElement; Overload;
      Function Fill(Const aColor : TAlphaColor) : TNeoReportElement;
      Function GradientLinear(Const aStart, aEnd : TAlphaColor; Const aAngleDeg : Single = 0) : TNeoReportElement;
      Function GradientRadial(Const aCenter, aEdge : TAlphaColor) : TNeoReportElement;
      Function Border(Const aColor : TAlphaColor; Const aWidth : Single = 0.75) : TNeoReportElement;
      Function Radius(Const aValue : Single) : TNeoReportElement; Overload;
      Function Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoReportElement; Overload;
      Function Shadow(Const aBlur : Single = 4.0; Const aOffX : Single = 0; Const aOffY : Single = 1.5;
         Const aColor : TAlphaColor = $26000000) : TNeoReportElement;
      Function Opacity(Const aValue : Single) : TNeoReportElement;
      Function Rotation(Const aDegrees : Single) : TNeoReportElement;
      Function Link(Const aUrl : String) : TNeoReportElement;
      Function KeepTogether(Const aValue : Boolean = True) : TNeoReportElement;
      Function VisibleWhen(Const aFunc : TNeoReportVisibleFunc) : TNeoReportElement;

      Property IsAbsolute    : Boolean Read FAbsolute;
      Property AbsX          : Single  Read FAbsX;
      Property AbsY          : Single  Read FAbsY;
      Property PropWidth     : Single  Read FWidth;
      Property PropHeight    : Single  Read FHeight;
      Property PropWidthPct  : Single  Read FWidthPercent;
      Property PropFlex      : Single  Read FFlex;
      Property MarginLeft    : Single  Read FMarginLeft;
      Property MarginTop     : Single  Read FMarginTop;
      Property MarginRight   : Single  Read FMarginRight;
      Property MarginBottom  : Single  Read FMarginBottom;
      Property PropKeep      : Boolean Read FKeepTogether;
   End;

   { Formas Geométricas Vetoriais }
   TNeoReportShapeKind = (rskLine, rskDivider, rskRect, rskRoundRect, rskCircle, rskOval, rskArc,
      rskPieSlice, rskPolygon, rskStar, rskPolyline, rskPath);

   TNeoReportShapeElement = Class(TNeoReportElement)
   Private
      FKind         : TNeoReportShapeKind;
      FStrokeColor  : TAlphaColor;
      FStrokeWidth  : Single;
      FStrokeStyle  : TNeoReportStrokeStyle;
      FStrokeCap    : TNeoReportStrokeCap;
      FArrowStart   : Boolean;
      FArrowEnd     : Boolean;
      FStartAngle   : Single;
      FSweepAngle   : Single;
      FSides        : Integer;
      FInnerRatio   : Single;
      FPoints       : TArray<TPointF>;
      FSvgPath      : String;
      FDividerLabel : String;
      FLabelFont    : TNeoReportFontSpec;
      FStrokePicker : TNeoReportStrokeStylePicker<TNeoReportShapeElement>;
      Procedure DrawArrowHead(Const aCanvas : ISkCanvas; Const aFrom, aTip : TPointF; Const aPaint : ISkPaint);
   Public
      Constructor CreateKind(Const aKind : TNeoReportShapeKind);
      Destructor  Destroy; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;

      Function Stroke(Const aColor : TAlphaColor; Const aWidth : Single = 1.0) : TNeoReportShapeElement;
      Function Style : TNeoReportStrokeStylePicker<TNeoReportShapeElement>;
      Function ArrowStart(Const aValue : Boolean = True) : TNeoReportShapeElement;
      Function ArrowEnd(Const aValue : Boolean = True) : TNeoReportShapeElement;
      Function Angles(Const aStartDeg, aSweepDeg : Single) : TNeoReportShapeElement;
      Function Sides(Const aCount : Integer) : TNeoReportShapeElement;
      Function InnerRatio(Const aRatio : Single) : TNeoReportShapeElement;
      Function Points(Const aPts : TArray<TPointF>) : TNeoReportShapeElement;
      Function SvgPath(Const aPathData : String) : TNeoReportShapeElement;
      Function DividerLabel(Const aText : String) : TNeoReportShapeElement;
   End;

   { Texto, Campo, Badge e KeyValue }
   TNeoReportTextElement = Class(TNeoReportElement)
   Private
      FText         : String;
      FFieldName    : String;
      FLabelPrefix  : String;
      FStackedKV    : Boolean;
      FIsBadge      : Boolean;
      FFont         : TNeoReportFontSpec;
      FLabelFont    : TNeoReportFontSpec;
      FTextAlign    : TNeoReportTextAlign;
      FVAlign       : TNeoReportVAlign;
      FWordWrap     : Boolean;
      FMaxLines     : Integer;
      FFormatKind   : TNeoReportFormatKind;
      FFormatMask   : String;
      FFormatCustom : TNeoReportFormatFunc;
      FFontBuilder  : TNeoReportFontBuilder<TNeoReportTextElement>;
      FAlignPicker  : TNeoReportTextAlignPicker<TNeoReportTextElement>;
      FVAlignPicker : TNeoReportVAlignPicker<TNeoReportTextElement>;
      FFormatPicker : TNeoReportFormatPicker<TNeoReportTextElement>;
      Function ResolveText(Const aCtx : TNeoReportEvalContext) : String;
      Function BuildParagraph(Const aText : String; Const aSpec : TNeoReportFontSpec;
         Const aAlign : TNeoReportTextAlign; Const aMaxWidth : Single) : ISkParagraph;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;

      Function Text(Const aValue : String) : TNeoReportTextElement;
      Function DataField(Const aName : String) : TNeoReportTextElement;
      Function KeyValue(Const aLabel, aValue : String; Const aStacked : Boolean = True) : TNeoReportTextElement;
      Function AsBadge(Const aBgColor, aTextColor : TAlphaColor; Const aRadius : Single = 8.0) : TNeoReportTextElement;
      Function Font : TNeoReportFontBuilder<TNeoReportTextElement>;
      Function AlignText : TNeoReportTextAlignPicker<TNeoReportTextElement>;
      Function VAlign : TNeoReportVAlignPicker<TNeoReportTextElement>;
      Function Format : TNeoReportFormatPicker<TNeoReportTextElement>;
      Function WordWrap(Const aValue : Boolean = True) : TNeoReportTextElement;
      Function MaxLines(Const aCount : Integer) : TNeoReportTextElement;
   End;

   { RichText com múltiplos Spans }
   TNeoReportRichSpan = Record
      Text : String;
      Font : TNeoReportFontSpec;
   End;

   TNeoReportRichTextElement = Class;

   TNeoReportRichSpanBuilder = Class
   Private
      FOwner : TNeoReportRichTextElement;
      FIndex : Integer;
   Public
      Constructor Create(Const aOwner : TNeoReportRichTextElement; Const aIndex : Integer);
      Function Family(Const aName : String) : TNeoReportRichSpanBuilder;
      Function Size(Const aPt : Single) : TNeoReportRichSpanBuilder;
      Function Bold(Const aValue : Boolean = True) : TNeoReportRichSpanBuilder;
      Function Italic(Const aValue : Boolean = True) : TNeoReportRichSpanBuilder;
      Function Underline(Const aValue : Boolean = True) : TNeoReportRichSpanBuilder;
      Function StrikeThrough(Const aValue : Boolean = True) : TNeoReportRichSpanBuilder;
      Function Color(Const aColor : TAlphaColor) : TNeoReportRichSpanBuilder;
      Function Background(Const aColor : TAlphaColor) : TNeoReportRichSpanBuilder;
      Function Done : TNeoReportRichTextElement;
   End;

   TNeoReportRichTextElement = Class(TNeoReportElement)
   Private
      FSpans        : TArray<TNeoReportRichSpan>;
      FBaseFont     : TNeoReportFontSpec;
      FTextAlign    : TNeoReportTextAlign;
      FAlignPicker  : TNeoReportTextAlignPicker<TNeoReportRichTextElement>;
      FLastSpanBld  : TNeoReportRichSpanBuilder;
      Function BuildParagraph(Const aMaxWidth : Single; Const aCtx : TNeoReportEvalContext) : ISkParagraph;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Function  Span(Const aText : String) : TNeoReportRichSpanBuilder;
      Function  AlignText : TNeoReportTextAlignPicker<TNeoReportRichTextElement>;
   End;

   { Imagem (Arquivo, Stream, Bytes, Base64, URL, ISkImage + Fallback de Iniciais) }
   TNeoReportImageElement = Class(TNeoReportElement)
   Private
      FImage            : ISkImage;
      FFit              : TNeoReportImageFit;
      FCircleClip       : Boolean;
      FFallbackInitials : String;
      FFallbackBg       : TAlphaColor;
      FFallbackFg       : TAlphaColor;
      FFitPicker        : TNeoReportImageFitPicker<TNeoReportImageElement>;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;

      Function FromFile(Const aFilePath : String) : TNeoReportImageElement;
      Function FromStream(Const aStream : TStream) : TNeoReportImageElement;
      Function FromBytes(Const aBytes : TBytes) : TNeoReportImageElement;
      Function FromSkImage(Const aImage : ISkImage) : TNeoReportImageElement;
      Function FromBase64(Const aBase64 : String) : TNeoReportImageElement;
      Function FromUrl(Const aUrl : String; Const aTimeoutMs : Integer = 3000) : TNeoReportImageElement;
      Function Fit : TNeoReportImageFitPicker<TNeoReportImageElement>;
      Function Circle(Const aValue : Boolean = True) : TNeoReportImageElement;
      Function FallbackInitials(Const aInitials : String; Const aBgColor : TAlphaColor = $FF1E3A5F;
         Const aFgColor : TAlphaColor = TAlphaColors.White) : TNeoReportImageElement;
   End;

   { Ícone vetorial do TNeoIconRegistry (ISIcons) }
   TNeoReportIconElement = Class(TNeoReportElement)
   Private
      FIconName : String;
      FColor    : TAlphaColor;
   Public
      Constructor Create; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Function  IconName(Const aName : String) : TNeoReportIconElement;
      Function  Color(Const aColor : TAlphaColor) : TNeoReportIconElement;
   End;

   { SVG vetorial (ISkSVGDOM) }
   TNeoReportSvgElement = Class(TNeoReportElement)
   Private
      FDom : ISkSVGDOM;
   Public
      Constructor Create; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Function  FromString(Const aSvgXml : String) : TNeoReportSvgElement;
      Function  FromFile(Const aFilePath : String) : TNeoReportSvgElement;
   End;

   { QRCode vetorial (NeoUI.QRCode) }
   TNeoReportQRCodeElement = Class(TNeoReportElement)
   Private
      FPayload      : String;
      FColor        : TAlphaColor;
      FBgColor      : TAlphaColor;
      FRoundModules : Boolean;
   Public
      Constructor Create; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Function  Payload(Const aData : String) : TNeoReportQRCodeElement;
      Function  Color(Const aColor : TAlphaColor) : TNeoReportQRCodeElement;
      Function  Background(Const aColor : TAlphaColor) : TNeoReportQRCodeElement;
      Function  RoundModules(Const aValue : Boolean = True) : TNeoReportQRCodeElement;
   End;

   { Código de Barras 1D vetorial puro em Pascal (Code128, ITF25, Code39, EAN13) }
   TNeoReportBarcodeElement = Class(TNeoReportElement)
   Private
      FData          : String;
      FKind          : TNeoReportBarcodeKind;
      FBarColor      : TAlphaColor;
      FShowHumanText : Boolean;
      FKindPicker    : TNeoReportBarcodeKindPicker<TNeoReportBarcodeElement>;
      Function EncodePattern(Const aCode : String) : String;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Function  Data(Const aValue : String) : TNeoReportBarcodeElement;
      Function  Kind : TNeoReportBarcodeKindPicker<TNeoReportBarcodeElement>;
      Function  Color(Const aColor : TAlphaColor) : TNeoReportBarcodeElement;
      Function  ShowHumanText(Const aValue : Boolean = True) : TNeoReportBarcodeElement;
   End;

   { CheckBox vetorial para checklists e vistorias }
   TNeoReportCheckBoxElement = Class(TNeoReportElement)
   Private
      FChecked  : Boolean;
      FLabel    : String;
      FColor    : TAlphaColor;
      FFont     : TNeoReportFontSpec;
   Public
      Constructor Create; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Function  Checked(Const aValue : Boolean = True) : TNeoReportCheckBoxElement;
      Function  Caption(Const aText : String) : TNeoReportCheckBoxElement;
      Function  Color(Const aColor : TAlphaColor) : TNeoReportCheckBoxElement;
   End;

   { Barra de Progresso vetorial }
   TNeoReportProgressBarElement = Class(TNeoReportElement)
   Private
      FPercent    : Single;
      FBarColor   : TAlphaColor;
      FTrackColor : TAlphaColor;
      FShowLabel  : Boolean;
   Public
      Constructor Create; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Function  Value(Const aPercent0To100 : Single) : TNeoReportProgressBarElement;
      Function  Colors(Const aActive, aTrack : TAlphaColor) : TNeoReportProgressBarElement;
      Function  ShowLabel(Const aValue : Boolean = True) : TNeoReportProgressBarElement;
   End;

   { Bloco de Assinatura }
   TNeoReportSignatureElement = Class(TNeoReportElement)
   Private
      FSignerName : String;
      FSignerRole : String;
      FDateText   : String;
      FSignImage  : ISkImage;
      FLineColor  : TAlphaColor;
   Public
      Constructor Create; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Function  Signer(Const aName : String; Const aRoleOrDoc : String = '') : TNeoReportSignatureElement;
      Function  DateText(Const aText : String) : TNeoReportSignatureElement;
      Function  SignatureImage(Const aImage : ISkImage) : TNeoReportSignatureElement;
   End;

   { Desenho Customizado (Gráficos NeoUI.Charts ou Skia livre) }
   TNeoReportCustomDrawElement = Class(TNeoReportElement)
   Private
      FOnDraw : TNeoReportDrawProc;
   Public
      Constructor Create; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Function  OnDraw(Const aProc : TNeoReportDrawProc) : TNeoReportCustomDrawElement;
   End;

   { Espaçador simples }
   TNeoReportSpacerElement = Class(TNeoReportElement)
   Public
      Constructor CreateSize(Const aHeight : Single);
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
   End;

   { Tabela Declarativa com suporte a Zebra, Bordas, Formatação e Quebra de Página }
   TNeoReportTableColumn = Record
      Title      : String;
      FieldName  : String;
      Width      : Single; { >0 fixo; <=0 usa Weight }
      Weight     : Single;
      Align      : TNeoReportTextAlign;
      FormatKind : TNeoReportFormatKind;
      FormatMask : String;
   End;

   TNeoReportColAlignPicker<T> = Record
   Private
      FApply : TProc<TNeoReportTextAlign>;
      FBack  : T;
      Function Pick(Const aValue : TNeoReportTextAlign) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoReportTextAlign>; Const aBack : T) : TNeoReportColAlignPicker<T>; Static;
      Function Left    : T;
      Function Center  : T;
      Function Right   : T;
      Function Justify : T;
   End;

   TNeoReportColFormatPicker<T> = Record
   Private
      FApply : TProc<TNeoReportFormatKind>;
      FBack  : T;
      Function Pick(Const aValue : TNeoReportFormatKind) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoReportFormatKind>; Const aBack : T) : TNeoReportColFormatPicker<T>; Static;
      Function None     : T;
      Function Currency : T;
      Function Number   : T;
      Function Percent  : T;
      Function Date     : T;
      Function DateTime : T;
      Function CpfCnpj  : T;
      Function Phone    : T;
      Function Custom   : T;
   End;

   TNeoReportColumnBuilder = Class
   Private
      FOwner      : TNeoReportTableElement;
      FTitle      : String;
      FFieldName  : String;
      FWeight     : Single;
      FWidth      : Single;
      FFixedWidth : Boolean;
      FAlign      : TNeoReportTextAlign;
      FFormat     : TNeoReportFormatKind;
      FMask       : String;
   Public
      Constructor Create(aOwner : TNeoReportTableElement);
      Function Title  (Const aValue : String) : TNeoReportColumnBuilder;
      Function Field  (Const aValue : String) : TNeoReportColumnBuilder;
      Function Weight (Const aValue : Single) : TNeoReportColumnBuilder;
      Function Width  (Const aPt : Single)    : TNeoReportColumnBuilder;
      Function Align                          : TNeoReportColAlignPicker<TNeoReportColumnBuilder>;
      Function Format                         : TNeoReportColFormatPicker<TNeoReportColumnBuilder>;
      Function Mask   (Const aValue : String) : TNeoReportColumnBuilder;
      Function Done                           : TNeoReportTableElement;
   End;

   TNeoReportTableElement = Class(TNeoReportElement)
   Private
      FColumns      : TArray<TNeoReportTableColumn>;
      FStaticRows   : TList<TArray<String>>;
      FDataSource   : INeoReportDataSource;
      FFooterCells  : TArray<String>;
      FHeaderBg     : TAlphaColor;
      FHeaderFg     : TAlphaColor;
      FZebraEven    : TAlphaColor;
      FZebraOdd     : TAlphaColor;
      FFooterBg     : TAlphaColor;
      FGridColor    : TAlphaColor;
      FBorderStyle  : TNeoReportTableBorder;
      FHeaderHeight : Single;
      FRowHeight    : Single;
      FFont         : TNeoReportFontSpec;
      FHeaderFont   : TNeoReportFontSpec;
      FRepeatHeader : Boolean;
      FBorderPicker : TNeoReportTableBorderPicker<TNeoReportTableElement>;
      Function ResolveColumnWidths(Const aTotalW : Single) : TArray<Single>;
      Function GetTotalRowCount(Const aCtx : TNeoReportEvalContext) : Integer;
      Function GetCellText(Const aRowIdx, aColIdx : Integer; Const aCtx : TNeoReportEvalContext) : String;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;
      Procedure RenderRowRange(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aStartRow, aEndRow : Integer;
         Const aIncludeHeader, aIncludeFooter : Boolean; Const aCtx : TNeoReportEvalContext);

      Function AddColumn(Const aTitle, aFieldName : String; Const aWeightOrWidth : Single = 1.0;
         Const aFixedWidth : Boolean = False) : TNeoReportTableElement;
      Function Column : TNeoReportColumnBuilder; Overload;
      Function Column(Const aTitle, aFieldName : String) : TNeoReportColumnBuilder; Overload;
      Function AddRow(Const aCells : Array Of String) : TNeoReportTableElement;
      Function FooterRow(Const aCells : Array Of String) : TNeoReportTableElement;
      Function BindDataSource(Const aSource : INeoReportDataSource) : TNeoReportTableElement;
      Function HeaderColors(Const aBg, aFg : TAlphaColor) : TNeoReportTableElement;
      Function Zebra(Const aEven, aOdd : TAlphaColor) : TNeoReportTableElement;
      Function GridColor(Const aColor : TAlphaColor) : TNeoReportTableElement;
      Function TableBorder : TNeoReportTableBorderPicker<TNeoReportTableElement>;
      Function HeaderHeight(Const aPt : Single) : TNeoReportTableElement;
      Function RowHeight(Const aPt : Single) : TNeoReportTableElement;
      Function RepeatHeader(Const aValue : Boolean = True) : TNeoReportTableElement;
      Function FontSize(Const aPt : Single) : TNeoReportTableElement;

      Property PropHeaderHeight : Single  Read FHeaderHeight;
      Property PropRowHeight    : Single  Read FRowHeight;
      Property PropRepeatHeader : Boolean Read FRepeatHeader;
      Property HasFooter        : Boolean Read FRepeatHeader; { ver GetHasFooter }
      Function GetHasFooter : Boolean;
      Function RowCountFor(Const aCtx : TNeoReportEvalContext) : Integer;
   End;

   { Contêiner de Layout (Column / Row / Box) }
   TNeoReportContainer = Class(TNeoReportElement)
   Private
      FIsRow    : Boolean;
      FGap      : Single;
      FChildren : TObjectList<TNeoReportElement>;
   Public
      Constructor CreateLayout(Const aIsRow : Boolean);
      Destructor  Destroy; Override;
      Function  Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF; Override;
      Procedure Render(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aCtx : TNeoReportEvalContext); Override;

      Function Gap(Const aPt : Single) : TNeoReportContainer;
      Function Add(Const aElement : TNeoReportElement) : TNeoReportElement;

      { Fábricas fluentes de elementos }
      Function AddText(Const aText : String = '') : TNeoReportTextElement;
      Function AddField(Const aFieldName : String) : TNeoReportTextElement;
      Function AddKeyValue(Const aLabel, aValue : String; Const aStacked : Boolean = True) : TNeoReportTextElement;
      Function AddBadge(Const aText : String; Const aBgColor, aTextColor : TAlphaColor) : TNeoReportTextElement;
      Function AddRichText : TNeoReportRichTextElement;
      Function AddLine(Const aColor : TAlphaColor = $FFCBD5E1; Const aWidth : Single = 0.75) : TNeoReportShapeElement;
      Function AddDivider(Const aColor : TAlphaColor = $FFE2E8F0; Const aThickness : Single = 0.75) : TNeoReportShapeElement;
      Function AddRect(Const aW, aH : Single) : TNeoReportShapeElement;
      Function AddRoundRect(Const aW, aH : Single; Const aRadius : Single = 6.0) : TNeoReportShapeElement;
      Function AddCircle(Const aDiameter : Single) : TNeoReportShapeElement;
      Function AddOval(Const aW, aH : Single) : TNeoReportShapeElement;
      Function AddArc(Const aSize, aStartDeg, aSweepDeg : Single) : TNeoReportShapeElement;
      Function AddPieSlice(Const aSize, aStartDeg, aSweepDeg : Single) : TNeoReportShapeElement;
      Function AddPolygon(Const aSize : Single; Const aSides : Integer = 6) : TNeoReportShapeElement;
      Function AddStar(Const aSize : Single; Const aPoints : Integer = 5) : TNeoReportShapeElement;
      Function AddPath(Const aSvgPath : String; Const aW, aH : Single) : TNeoReportShapeElement;
      Function AddImage : TNeoReportImageElement;
      Function AddIcon(Const aIconName : String; Const aSize : Single = 18.0;
         Const aColor : TAlphaColor = $FF1E3A5F) : TNeoReportIconElement;
      Function AddSvg : TNeoReportSvgElement;
      Function AddQRCode(Const aPayload : String; Const aSize : Single = 84.0) : TNeoReportQRCodeElement;
      Function AddBarcode(Const aData : String; Const aW : Single = 160.0; Const aH : Single = 44.0) : TNeoReportBarcodeElement;
      Function AddCheckBox(Const aCaption : String; Const aChecked : Boolean = False) : TNeoReportCheckBoxElement;
      Function AddProgressBar(Const aPercent : Single; Const aHeight : Single = 12.0) : TNeoReportProgressBarElement;
      Function AddSignature(Const aName : String; Const aRole : String = '') : TNeoReportSignatureElement;
      Function AddCustomDraw(Const aHeight : Single; Const aProc : TNeoReportDrawProc) : TNeoReportCustomDrawElement;
      Function AddSpacer(Const aHeight : Single) : TNeoReportSpacerElement;
      Function AddRow(Const aGap : Single = 8.0) : TNeoReportContainer;
      Function AddColumn(Const aGap : Single = 4.0) : TNeoReportContainer;
      Function AddBox(Const aPadding : Single = 10.0) : TNeoReportContainer;
      Function AddTable : TNeoReportTableElement;

      Property Children : TObjectList<TNeoReportElement> Read FChildren;
      Property IsRow    : Boolean Read FIsRow;
      Property PropGap  : Single  Read FGap;
   End;

Implementation

Uses
   System.NetEncoding,
   System.Net.HttpClient,
   System.IOUtils,
   NeoUI.CoreIcon,
   NeoUI.QRCode;

{ TNeoReportFontWeightPicker<T> }

Constructor TNeoReportFontWeightPicker<T>.Create(Const aOwner : T; Const aSpec : Pointer);
Begin
Inherited Create;
FOwner := aOwner;
FSpec  := aSpec;
End;

Function TNeoReportFontWeightPicker<T>.Thin : T;       Begin FSpec^.Weight := rfwThin;       Result := FOwner; End;
Function TNeoReportFontWeightPicker<T>.ExtraLight : T; Begin FSpec^.Weight := rfwExtraLight; Result := FOwner; End;
Function TNeoReportFontWeightPicker<T>.Light : T;      Begin FSpec^.Weight := rfwLight;      Result := FOwner; End;
Function TNeoReportFontWeightPicker<T>.Regular : T;    Begin FSpec^.Weight := rfwRegular;    Result := FOwner; End;
Function TNeoReportFontWeightPicker<T>.Medium : T;     Begin FSpec^.Weight := rfwMedium;     Result := FOwner; End;
Function TNeoReportFontWeightPicker<T>.SemiBold : T;   Begin FSpec^.Weight := rfwSemiBold;   Result := FOwner; End;
Function TNeoReportFontWeightPicker<T>.Bold : T;       Begin FSpec^.Weight := rfwBold;       Result := FOwner; End;
Function TNeoReportFontWeightPicker<T>.ExtraBold : T;  Begin FSpec^.Weight := rfwExtraBold;  Result := FOwner; End;
Function TNeoReportFontWeightPicker<T>.Black : T;      Begin FSpec^.Weight := rfwBlack;      Result := FOwner; End;

{ TNeoReportFontBuilder<T> }

Constructor TNeoReportFontBuilder<T>.Create(Const aOwner : T; Const aSpec : Pointer);
Begin
Inherited Create;
FOwner  := aOwner;
FSpec   := aSpec;
FWeight := TNeoReportFontWeightPicker<TNeoReportFontBuilder<T>>.Create(Self, aSpec);
End;

Destructor TNeoReportFontBuilder<T>.Destroy;
Begin
FWeight.Free;
Inherited Destroy;
End;

Function TNeoReportFontBuilder<T>.Family(Const aName : String) : TNeoReportFontBuilder<T>;
Begin FSpec^.Family := aName; Result := Self; End;

Function TNeoReportFontBuilder<T>.Size(Const aPt : Single) : TNeoReportFontBuilder<T>;
Begin FSpec^.Size := Max(4.0, aPt); Result := Self; End;

Function TNeoReportFontBuilder<T>.Weight : TNeoReportFontWeightPicker<TNeoReportFontBuilder<T>>;
Begin Result := FWeight; End;

Function TNeoReportFontBuilder<T>.Bold(Const aValue : Boolean) : TNeoReportFontBuilder<T>;
Begin
If aValue Then FSpec^.Weight := rfwBold Else FSpec^.Weight := rfwRegular;
Result := Self;
End;

Function TNeoReportFontBuilder<T>.Italic(Const aValue : Boolean) : TNeoReportFontBuilder<T>;
Begin FSpec^.Italic := aValue; Result := Self; End;

Function TNeoReportFontBuilder<T>.Underline(Const aValue : Boolean) : TNeoReportFontBuilder<T>;
Begin FSpec^.Underline := aValue; Result := Self; End;

Function TNeoReportFontBuilder<T>.StrikeThrough(Const aValue : Boolean) : TNeoReportFontBuilder<T>;
Begin FSpec^.StrikeThrough := aValue; Result := Self; End;

Function TNeoReportFontBuilder<T>.Color(Const aColor : TAlphaColor) : TNeoReportFontBuilder<T>;
Begin FSpec^.Color := aColor; Result := Self; End;

Function TNeoReportFontBuilder<T>.Background(Const aColor : TAlphaColor) : TNeoReportFontBuilder<T>;
Begin FSpec^.BackgroundColor := aColor; Result := Self; End;

Function TNeoReportFontBuilder<T>.LetterSpacing(Const aPt : Single) : TNeoReportFontBuilder<T>;
Begin FSpec^.LetterSpacing := aPt; Result := Self; End;

Function TNeoReportFontBuilder<T>.LineHeight(Const aMultiplier : Single) : TNeoReportFontBuilder<T>;
Begin FSpec^.LineHeight := Max(0.8, aMultiplier); Result := Self; End;

Function TNeoReportFontBuilder<T>.Done : T;
Begin Result := FOwner; End;

{ Pickers }

Constructor TNeoReportTextAlignPicker<T>.Create(Const aOwner : T; Const aAlign : Pointer);
Begin Inherited Create; FOwner := aOwner; FAlign := aAlign; End;
Function TNeoReportTextAlignPicker<T>.Left : T;    Begin FAlign^ := rtaLeft;    Result := FOwner; End;
Function TNeoReportTextAlignPicker<T>.Center : T;  Begin FAlign^ := rtaCenter;  Result := FOwner; End;
Function TNeoReportTextAlignPicker<T>.Right : T;   Begin FAlign^ := rtaRight;   Result := FOwner; End;
Function TNeoReportTextAlignPicker<T>.Justify : T; Begin FAlign^ := rtaJustify; Result := FOwner; End;

Constructor TNeoReportVAlignPicker<T>.Create(Const aOwner : T; Const aVAlign : Pointer);
Begin Inherited Create; FOwner := aOwner; FVAlign := aVAlign; End;
Function TNeoReportVAlignPicker<T>.Top : T;    Begin FVAlign^ := rvaTop;    Result := FOwner; End;
Function TNeoReportVAlignPicker<T>.Center : T; Begin FVAlign^ := rvaCenter; Result := FOwner; End;
Function TNeoReportVAlignPicker<T>.Bottom : T; Begin FVAlign^ := rvaBottom; Result := FOwner; End;

Constructor TNeoReportStrokeStylePicker<T>.Create(Const aOwner : T; Const aStyle : Pointer);
Begin Inherited Create; FOwner := aOwner; FStyle := aStyle; End;
Function TNeoReportStrokeStylePicker<T>.Solid : T;   Begin FStyle^ := rssSolid;   Result := FOwner; End;
Function TNeoReportStrokeStylePicker<T>.Dashed : T;  Begin FStyle^ := rssDashed;  Result := FOwner; End;
Function TNeoReportStrokeStylePicker<T>.Dotted : T;  Begin FStyle^ := rssDotted;  Result := FOwner; End;
Function TNeoReportStrokeStylePicker<T>.DashDot : T; Begin FStyle^ := rssDashDot; Result := FOwner; End;
Function TNeoReportStrokeStylePicker<T>.Double : T;  Begin FStyle^ := rssDouble;  Result := FOwner; End;

Constructor TNeoReportFormatPicker<T>.Create(Const aOwner : T; Const aKind, aMask, aCustom : Pointer);
Begin Inherited Create; FOwner := aOwner; FKind := aKind; FMask := aMask; FCustom := aCustom; End;
Function TNeoReportFormatPicker<T>.None : T; Begin FKind^ := rfmNone; FMask^ := ''; Result := FOwner; End;
Function TNeoReportFormatPicker<T>.Currency(Const aMask : String) : T; Begin FKind^ := rfmCurrency; FMask^ := aMask; Result := FOwner; End;
Function TNeoReportFormatPicker<T>.Number(Const aMask : String) : T;   Begin FKind^ := rfmNumber;   FMask^ := aMask; Result := FOwner; End;
Function TNeoReportFormatPicker<T>.Percent(Const aMask : String) : T;  Begin FKind^ := rfmPercent;  FMask^ := aMask; Result := FOwner; End;
Function TNeoReportFormatPicker<T>.Date(Const aMask : String) : T;     Begin FKind^ := rfmDate;     FMask^ := aMask; Result := FOwner; End;
Function TNeoReportFormatPicker<T>.DateTime(Const aMask : String) : T; Begin FKind^ := rfmDateTime; FMask^ := aMask; Result := FOwner; End;
Function TNeoReportFormatPicker<T>.CpfCnpj : T; Begin FKind^ := rfmCpfCnpj; Result := FOwner; End;
Function TNeoReportFormatPicker<T>.Phone : T;   Begin FKind^ := rfmPhone;   Result := FOwner; End;
Function TNeoReportFormatPicker<T>.Custom(Const aFunc : TNeoReportFormatFunc) : T;
Begin FKind^ := rfmCustom; FCustom^ := aFunc; Result := FOwner; End;

Constructor TNeoReportImageFitPicker<T>.Create(Const aOwner : T; Const aFit : Pointer);
Begin Inherited Create; FOwner := aOwner; FFit := aFit; End;
Function TNeoReportImageFitPicker<T>.Contain : T; Begin FFit^ := rifContain; Result := FOwner; End;
Function TNeoReportImageFitPicker<T>.Cover : T;   Begin FFit^ := rifCover;   Result := FOwner; End;
Function TNeoReportImageFitPicker<T>.Stretch : T; Begin FFit^ := rifStretch; Result := FOwner; End;
Function TNeoReportImageFitPicker<T>.Center : T;  Begin FFit^ := rifCenter;  Result := FOwner; End;

Constructor TNeoReportBarcodeKindPicker<T>.Create(Const aOwner : T; Const aKind : Pointer);
Begin Inherited Create; FOwner := aOwner; FKind := aKind; End;
Function TNeoReportBarcodeKindPicker<T>.Code128 : T; Begin FKind^ := rbcCode128; Result := FOwner; End;
Function TNeoReportBarcodeKindPicker<T>.EAN13 : T;   Begin FKind^ := rbcEAN13;   Result := FOwner; End;
Function TNeoReportBarcodeKindPicker<T>.EAN8 : T;    Begin FKind^ := rbcEAN8;    Result := FOwner; End;
Function TNeoReportBarcodeKindPicker<T>.ITF25 : T;   Begin FKind^ := rbcITF25;   Result := FOwner; End;
Function TNeoReportBarcodeKindPicker<T>.Code39 : T;  Begin FKind^ := rbcCode39;  Result := FOwner; End;

Constructor TNeoReportTableBorderPicker<T>.Create(Const aOwner : T; Const aBorder : Pointer);
Begin Inherited Create; FOwner := aOwner; FBorder := aBorder; End;
Function TNeoReportTableBorderPicker<T>.None : T;       Begin FBorder^ := rtbNone;       Result := FOwner; End;
Function TNeoReportTableBorderPicker<T>.Horizontal : T; Begin FBorder^ := rtbHorizontal; Result := FOwner; End;
Function TNeoReportTableBorderPicker<T>.Grid : T;       Begin FBorder^ := rtbGrid;       Result := FOwner; End;
Function TNeoReportTableBorderPicker<T>.Outline : T;    Begin FBorder^ := rtbOutline;    Result := FOwner; End;

{ TNeoReportElement }

Constructor TNeoReportElement.Create;
Begin
Inherited Create;
FFillColor   := TAlphaColors.Null;
FBorderColor := TAlphaColors.Null;
FShadowColor := TAlphaColors.Null;
FOpacity     := 1.0;
FKeepTogether := True;
FFillPaint    := TSkPaint.Create;
FFillPaint.AntiAlias := True;
FStrokePaint  := TSkPaint.Create;
FStrokePaint.AntiAlias := True;
FPathBuilder  := TSkPathBuilder.Create;
FRoundRect    := TSkRoundRect.Create;
End;

Function TNeoReportElement.IsVisible(Const aCtx : TNeoReportEvalContext) : Boolean;
Begin
If Assigned(FVisibleWhen) Then
   Result := FVisibleWhen(aCtx)
Else
   Result := True;
End;

Procedure TNeoReportElement.ApplyStrokeStyle(Const aPaint : ISkPaint; Const aStyle : TNeoReportStrokeStyle;
   Const aWidth : Single);
Var
   LW : Single;
Begin
LW := Max(0.5, aWidth);
Case aStyle Of
   rssDashed:  aPaint.PathEffect := TSkPathEffect.MakeDash([LW * 5, LW * 3], 0);
   rssDotted:  aPaint.PathEffect := TSkPathEffect.MakeDash([LW, LW * 2.5], 0);
   rssDashDot: aPaint.PathEffect := TSkPathEffect.MakeDash([LW * 5, LW * 2.5, LW, LW * 2.5], 0);
   End;
End;

Function TNeoReportElement.MakeFillPaint(Const aRect : TRectF) : ISkPaint;
Var
   LRad : Single;
   LP1  : TPointF;
   LP2  : TPointF;
Begin
Result := FFillPaint;
Result.Shader := Nil;
Result.ImageFilter := Nil;
Result.PathEffect := Nil;
Result.AntiAlias := True;
Result.Style     := TSkPaintStyle.Fill;
If FGradKind = rgkLinear Then
   Begin
   LRad := DegToRad(FGradAngle);
   LP1  := PointF(aRect.Left, aRect.Top);
   LP2  := PointF(aRect.Left + Cos(LRad) * aRect.Width, aRect.Top + Sin(LRad) * aRect.Height);
   If (Abs(LP2.X - LP1.X) < 0.1) And (Abs(LP2.Y - LP1.Y) < 0.1) Then
      LP2 := PointF(aRect.Right, aRect.Top);
   Result.Shader := TSkShader.MakeGradientLinear(LP1, LP2, FGradStart, FGradEnd, TSkTileMode.Clamp);
   End
Else If FGradKind = rgkRadial Then
   Result.Shader := TSkShader.MakeGradientRadial(aRect.CenterPoint, Max(1.0, Max(aRect.Width, aRect.Height) * 0.5),
      FGradStart, FGradEnd, TSkTileMode.Clamp)
Else
   Result.Color := FFillColor;

If FOpacity < 0.999 Then
   Result.AlphaF := EnsureRange(FOpacity, 0.0, 1.0);
End;

Procedure TNeoReportElement.DrawBoxChrome(Const aCanvas : ISkCanvas; Const aRect : TRectF);
Var
   LPaint   : ISkPaint;
   LRRect   : ISkRoundRect;
   LHasRad  : Boolean;
   LRadii   : TSkRoundRectRadii;
Begin
LHasRad := (FRadiusTL > 0) Or (FRadiusTR > 0) Or (FRadiusBR > 0) Or (FRadiusBL > 0);
If LHasRad Then
   Begin
   LRadii[TSkRoundRectCorner.UpperLeft]  := PointF(FRadiusTL, FRadiusTL);
   LRadii[TSkRoundRectCorner.UpperRight] := PointF(FRadiusTR, FRadiusTR);
   LRadii[TSkRoundRectCorner.LowerRight] := PointF(FRadiusBR, FRadiusBR);
   LRadii[TSkRoundRectCorner.LowerLeft]  := PointF(FRadiusBL, FRadiusBL);
   FRoundRect.SetRect(aRect, LRadii);
   LRRect := FRoundRect;
   End;

If (FShadowBlur > 0) And (FShadowColor <> TAlphaColors.Null) Then
   Begin
   LPaint := FFillPaint;
   LPaint.AntiAlias := True;
   LPaint.Color := FShadowColor;
   LPaint.ImageFilter := TSkImageFilter.MakeDropShadowOnly(FShadowOffX, FShadowOffY, FShadowBlur * 0.5,
      FShadowBlur * 0.5, FShadowColor);
   If LHasRad Then
      aCanvas.DrawRoundRect(LRRect, LPaint)
   Else
      aCanvas.DrawRect(aRect, LPaint);
   End;

If (FFillColor <> TAlphaColors.Null) Or (FGradKind <> rgkNone) Then
   Begin
   LPaint := MakeFillPaint(aRect);
   If LHasRad Then
      aCanvas.DrawRoundRect(LRRect, LPaint)
   Else
      aCanvas.DrawRect(aRect, LPaint);
   End;

If (FBorderColor <> TAlphaColors.Null) And (FBorderWidth > 0) Then
   Begin
   LPaint := FFillPaint;
   LPaint.AntiAlias   := True;
   LPaint.Style       := TSkPaintStyle.Stroke;
   LPaint.Color       := FBorderColor;
   LPaint.StrokeWidth := FBorderWidth;
   ApplyStrokeStyle(LPaint, FBorderStyle, FBorderWidth);
   If LHasRad Then
      aCanvas.DrawRoundRect(LRRect, LPaint)
   Else
      aCanvas.DrawRect(aRect, LPaint);
   End;
End;

Procedure TNeoReportElement.DrawLinkAnnotation(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LUrl   : String;
   LBytes : TBytes;
Begin
If FLinkUrl = '' Then
   Exit;
LUrl := TNeoReportFormatter.ResolveTokens(FLinkUrl, aCtx);
If LUrl <> '' Then
   Begin
   LBytes := TEncoding.UTF8.GetBytes(LUrl + #0);
   aCanvas.DrawAnnotation(aRect, 'PDF_URL', LBytes[0], Length(LBytes));
   End;
End;

Function TNeoReportElement.At(Const aX, aY : Single) : TNeoReportElement;
Begin FAbsolute := True; FAbsX := aX; FAbsY := aY; Result := Self; End;

Function TNeoReportElement.Width(Const aValue : Single) : TNeoReportElement;
Begin FWidth := aValue; Result := Self; End;

Function TNeoReportElement.Height(Const aValue : Single) : TNeoReportElement;
Begin FHeight := aValue; Result := Self; End;

Function TNeoReportElement.Size(Const aW, aH : Single) : TNeoReportElement;
Begin FWidth := aW; FHeight := aH; Result := Self; End;

Function TNeoReportElement.WidthPercent(Const aPercent : Single) : TNeoReportElement;
Begin FWidthPercent := EnsureRange(aPercent, 0, 100); Result := Self; End;

Function TNeoReportElement.Flex(Const aWeight : Single) : TNeoReportElement;
Begin FFlex := Max(0.0, aWeight); Result := Self; End;

Function TNeoReportElement.Margins(Const aAll : Single) : TNeoReportElement;
Begin FMarginLeft := aAll; FMarginTop := aAll; FMarginRight := aAll; FMarginBottom := aAll; Result := Self; End;

Function TNeoReportElement.Margins(Const aLeft, aTop, aRight, aBottom : Single) : TNeoReportElement;
Begin FMarginLeft := aLeft; FMarginTop := aTop; FMarginRight := aRight; FMarginBottom := aBottom; Result := Self; End;

Function TNeoReportElement.Padding(Const aAll : Single) : TNeoReportElement;
Begin FPadLeft := aAll; FPadTop := aAll; FPadRight := aAll; FPadBottom := aAll; Result := Self; End;

Function TNeoReportElement.Padding(Const aLeft, aTop, aRight, aBottom : Single) : TNeoReportElement;
Begin FPadLeft := aLeft; FPadTop := aTop; FPadRight := aRight; FPadBottom := aBottom; Result := Self; End;

Function TNeoReportElement.Fill(Const aColor : TAlphaColor) : TNeoReportElement;
Begin FFillColor := aColor; FGradKind := rgkNone; Result := Self; End;

Function TNeoReportElement.GradientLinear(Const aStart, aEnd : TAlphaColor; Const aAngleDeg : Single) : TNeoReportElement;
Begin FGradKind := rgkLinear; FGradStart := aStart; FGradEnd := aEnd; FGradAngle := aAngleDeg; Result := Self; End;

Function TNeoReportElement.GradientRadial(Const aCenter, aEdge : TAlphaColor) : TNeoReportElement;
Begin FGradKind := rgkRadial; FGradStart := aCenter; FGradEnd := aEdge; Result := Self; End;

Function TNeoReportElement.Border(Const aColor : TAlphaColor; Const aWidth : Single) : TNeoReportElement;
Begin FBorderColor := aColor; FBorderWidth := aWidth; Result := Self; End;

Function TNeoReportElement.Radius(Const aValue : Single) : TNeoReportElement;
Begin FRadiusTL := aValue; FRadiusTR := aValue; FRadiusBR := aValue; FRadiusBL := aValue; Result := Self; End;

Function TNeoReportElement.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoReportElement;
Begin FRadiusTL := aTL; FRadiusTR := aTR; FRadiusBR := aBR; FRadiusBL := aBL; Result := Self; End;

Function TNeoReportElement.Shadow(Const aBlur, aOffX, aOffY : Single; Const aColor : TAlphaColor) : TNeoReportElement;
Begin FShadowBlur := aBlur; FShadowOffX := aOffX; FShadowOffY := aOffY; FShadowColor := aColor; Result := Self; End;

Function TNeoReportElement.Opacity(Const aValue : Single) : TNeoReportElement;
Begin FOpacity := EnsureRange(aValue, 0.0, 1.0); Result := Self; End;

Function TNeoReportElement.Rotation(Const aDegrees : Single) : TNeoReportElement;
Begin FRotation := aDegrees; Result := Self; End;

Function TNeoReportElement.Link(Const aUrl : String) : TNeoReportElement;
Begin FLinkUrl := aUrl; Result := Self; End;

Function TNeoReportElement.KeepTogether(Const aValue : Boolean) : TNeoReportElement;
Begin FKeepTogether := aValue; Result := Self; End;

Function TNeoReportElement.VisibleWhen(Const aFunc : TNeoReportVisibleFunc) : TNeoReportElement;
Begin FVisibleWhen := aFunc; Result := Self; End;

{ TNeoReportShapeElement }

Constructor TNeoReportShapeElement.CreateKind(Const aKind : TNeoReportShapeKind);
Begin
Inherited Create;
FKind         := aKind;
FStrokeColor  := $FFCBD5E1;
FStrokeWidth  := 1.0;
FStrokeStyle  := rssSolid;
FStrokeCap    := rscRound;
FSides        := 6;
FInnerRatio   := 0.45;
FStartAngle   := -90;
FSweepAngle   := 270;
FLabelFont    := TNeoReportFontManager.DefaultFontSpec;
FLabelFont.Size  := 8.5;
FLabelFont.Color := $FF64748B;
FStrokePicker := TNeoReportStrokeStylePicker<TNeoReportShapeElement>.Create(Self, @FStrokeStyle);
End;

Destructor TNeoReportShapeElement.Destroy;
Begin
FStrokePicker.Free;
Inherited Destroy;
End;

Function TNeoReportShapeElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Var
   LW, LH : Single;
Begin
If FWidth > 0 Then
   LW := FWidth
Else If FWidthPercent > 0 Then
   LW := aAvailWidth * (FWidthPercent / 100.0)
Else
   LW := aAvailWidth;

If FHeight > 0 Then
   LH := FHeight
Else If FKind In [rskLine, rskDivider] Then
   Begin
   If FDividerLabel <> '' Then
      LH := Max(14.0, FStrokeWidth + 10.0)
   Else
      LH := Max(2.0, FStrokeWidth + 2.0);
   End
Else
   LH := 24.0;
Result := TSizeF.Create(LW, LH);
End;

Procedure TNeoReportShapeElement.DrawArrowHead(Const aCanvas : ISkCanvas; Const aFrom, aTip : TPointF;
   Const aPaint : ISkPaint);
Var
   LAng : Single;
   LLen : Single;
   LP1  : TPointF;
   LP2  : TPointF;
   LBld : ISkPathBuilder;
   LF   : ISkPaint;
Begin
LAng := ArcTan2(aTip.Y - aFrom.Y, aTip.X - aFrom.X);
LLen := Max(6.0, FStrokeWidth * 4.0);
LP1  := PointF(aTip.X - LLen * Cos(LAng - 0.45), aTip.Y - LLen * Sin(LAng - 0.45));
LP2  := PointF(aTip.X - LLen * Cos(LAng + 0.45), aTip.Y - LLen * Sin(LAng + 0.45));
LBld := FPathBuilder;
LBld.MoveTo(aTip.X, aTip.Y);
LBld.LineTo(LP1.X, LP1.Y);
LBld.LineTo(LP2.X, LP2.Y);
LBld.Close;
LF := FFillPaint;
LF.AntiAlias := True;
LF.Style := TSkPaintStyle.Fill;
LF.Color := aPaint.Color;
aCanvas.DrawPath(LBld.Detach, LF);
End;

Procedure TNeoReportShapeElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LPaint   : ISkPaint;
   LFill    : ISkPaint;
   LPath    : ISkPath;
   LBld     : ISkPathBuilder;
   LCx, LCy : Single;
   LRx, LRy : Single;
   LR       : Single;
   I, N     : Integer;
   LAng     : Single;
   LFont    : ISkFont;
   LBounds  : TRectF;
   LLbl     : String;
   LGap     : Single;
Begin
aCanvas.Save;
Try
   If Abs(FRotation) > 0.01 Then
      aCanvas.Rotate(FRotation, aRect.CenterPoint.X, aRect.CenterPoint.Y);

   LPaint := FFillPaint;
   LPaint.AntiAlias   := True;
   LPaint.Style       := TSkPaintStyle.Stroke;
   LPaint.Color       := FStrokeColor;
   LPaint.StrokeWidth := FStrokeWidth;
   Case FStrokeCap Of
      rscButt:   LPaint.StrokeCap := TSkStrokeCap.Butt;
      rscRound:  LPaint.StrokeCap := TSkStrokeCap.Round;
      rscSquare: LPaint.StrokeCap := TSkStrokeCap.Square;
      End;
   ApplyStrokeStyle(LPaint, FStrokeStyle, FStrokeWidth);

   Case FKind Of
      rskLine:
         Begin
         aCanvas.DrawLine(aRect.Left, aRect.CenterPoint.Y, aRect.Right, aRect.CenterPoint.Y, LPaint);
         If FStrokeStyle = rssDouble Then
            aCanvas.DrawLine(aRect.Left, aRect.CenterPoint.Y + FStrokeWidth + 1.5, aRect.Right,
               aRect.CenterPoint.Y + FStrokeWidth + 1.5, LPaint);
         If FArrowStart Then
            DrawArrowHead(aCanvas, PointF(aRect.Right, aRect.CenterPoint.Y),
               PointF(aRect.Left, aRect.CenterPoint.Y), LPaint);
         If FArrowEnd Then
            DrawArrowHead(aCanvas, PointF(aRect.Left, aRect.CenterPoint.Y),
               PointF(aRect.Right, aRect.CenterPoint.Y), LPaint);
         End;

      rskDivider:
         Begin
         LCy := aRect.CenterPoint.Y;
         If FDividerLabel = '' Then
            Begin
            aCanvas.DrawLine(aRect.Left, LCy, aRect.Right, LCy, LPaint);
            If FStrokeStyle = rssDouble Then
               aCanvas.DrawLine(aRect.Left, LCy + FStrokeWidth + 1.5, aRect.Right, LCy + FStrokeWidth + 1.5, LPaint);
            End
         Else
            Begin
            LLbl  := TNeoReportFormatter.ResolveTokens(FDividerLabel, aCtx);
            LFont := TNeoReportFontManager.Current.MakeSkFont(FLabelFont);
            LFont.MeasureText(LLbl, LBounds);
            LGap := LBounds.Width + 12.0;
            LCx  := aRect.CenterPoint.X;
            aCanvas.DrawLine(aRect.Left, LCy, Max(aRect.Left, LCx - LGap * 0.5), LCy, LPaint);
            aCanvas.DrawLine(Min(aRect.Right, LCx + LGap * 0.5), LCy, aRect.Right, LCy, LPaint);
            LFill := FFillPaint;
            LFill.AntiAlias := True;
            LFill.Color := FLabelFont.Color;
            aCanvas.DrawSimpleText(LLbl, LCx - LBounds.Width * 0.5, LCy + LBounds.Height * 0.35, LFont, LFill);
            End;
         End;

      rskRect, rskRoundRect:
         Begin
         If (FBorderColor = TAlphaColors.Null) And (FStrokeColor <> TAlphaColors.Null) And (FStrokeWidth > 0) Then
            Begin
            FBorderColor := FStrokeColor;
            FBorderWidth := FStrokeWidth;
            FBorderStyle := FStrokeStyle;
            End;
         DrawBoxChrome(aCanvas, aRect);
         End;

      rskCircle:
         Begin
         LR := Min(aRect.Width, aRect.Height) * 0.5;
         If (FFillColor <> TAlphaColors.Null) Or (FGradKind <> rgkNone) Then
            aCanvas.DrawCircle(aRect.CenterPoint.X, aRect.CenterPoint.Y, LR, MakeFillPaint(aRect));
         If (FStrokeColor <> TAlphaColors.Null) And (FStrokeWidth > 0) Then
            aCanvas.DrawCircle(aRect.CenterPoint.X, aRect.CenterPoint.Y, LR, LPaint);
         End;

      rskOval:
         Begin
         If (FFillColor <> TAlphaColors.Null) Or (FGradKind <> rgkNone) Then
            aCanvas.DrawOval(aRect, MakeFillPaint(aRect));
         If (FStrokeColor <> TAlphaColors.Null) And (FStrokeWidth > 0) Then
            aCanvas.DrawOval(aRect, LPaint);
         End;

      rskArc, rskPieSlice:
         Begin
         If (FKind = rskPieSlice) And ((FFillColor <> TAlphaColors.Null) Or (FGradKind <> rgkNone)) Then
            aCanvas.DrawArc(aRect, FStartAngle, FSweepAngle, True, MakeFillPaint(aRect));
         If (FStrokeColor <> TAlphaColors.Null) And (FStrokeWidth > 0) Then
            aCanvas.DrawArc(aRect, FStartAngle, FSweepAngle, FKind = rskPieSlice, LPaint);
         End;

      rskPolygon, rskStar:
         Begin
         LCx := aRect.CenterPoint.X;
         LCy := aRect.CenterPoint.Y;
         LRx := aRect.Width * 0.5;
         LRy := aRect.Height * 0.5;
         LBld := FPathBuilder;
         If FKind = rskPolygon Then
            Begin
            N := Max(3, FSides);
            For I := 0 To N - 1 Do
               Begin
               LAng := -Pi * 0.5 + (2 * Pi * I / N);
               If I = 0 Then
                  LBld.MoveTo(LCx + Cos(LAng) * LRx, LCy + Sin(LAng) * LRy)
               Else
                  LBld.LineTo(LCx + Cos(LAng) * LRx, LCy + Sin(LAng) * LRy);
               End;
            End
         Else
            Begin
            N := Max(3, FSides) * 2;
            For I := 0 To N - 1 Do
               Begin
               LAng := -Pi * 0.5 + (2 * Pi * I / N);
               If (I Mod 2) = 0 Then
                  LR := 1.0
               Else
                  LR := EnsureRange(FInnerRatio, 0.15, 0.9);
               If I = 0 Then
                  LBld.MoveTo(LCx + Cos(LAng) * LRx * LR, LCy + Sin(LAng) * LRy * LR)
               Else
                  LBld.LineTo(LCx + Cos(LAng) * LRx * LR, LCy + Sin(LAng) * LRy * LR);
               End;
            End;
         LBld.Close;
         LPath := LBld.Detach;
         If (FFillColor <> TAlphaColors.Null) Or (FGradKind <> rgkNone) Then
            aCanvas.DrawPath(LPath, MakeFillPaint(aRect));
         If (FStrokeColor <> TAlphaColors.Null) And (FStrokeWidth > 0) Then
            aCanvas.DrawPath(LPath, LPaint);
         End;

      rskPolyline:
         Begin
         If Length(FPoints) >= 2 Then
            Begin
            LBld := FPathBuilder;
            LBld.MoveTo(aRect.Left + FPoints[0].X, aRect.Top + FPoints[0].Y);
            For I := 1 To High(FPoints) Do
               LBld.LineTo(aRect.Left + FPoints[I].X, aRect.Top + FPoints[I].Y);
            aCanvas.DrawPath(LBld.Detach, LPaint);
            End;
         End;

      rskPath:
         Begin
         If FSvgPath <> '' Then
            Begin
            LPath := TSkPath.Create(FSvgPath);
            If (LPath <> Nil) And (Not LPath.Bounds.IsEmpty) Then
               Begin
               aCanvas.Save;
               Try
                  aCanvas.Translate(aRect.Left, aRect.Top);
                  aCanvas.Scale(aRect.Width / Max(1.0, LPath.Bounds.Width),
                     aRect.Height / Max(1.0, LPath.Bounds.Height));
                  aCanvas.Translate(-LPath.Bounds.Left, -LPath.Bounds.Top);
                  If (FFillColor <> TAlphaColors.Null) Or (FGradKind <> rgkNone) Then
                     aCanvas.DrawPath(LPath, MakeFillPaint(LPath.Bounds));
                  If (FStrokeColor <> TAlphaColors.Null) And (FStrokeWidth > 0) Then
                     aCanvas.DrawPath(LPath, LPaint);
               Finally
                  aCanvas.Restore;
                  End;
               End;
            End;
         End;
      End;

   DrawLinkAnnotation(aCanvas, aRect, aCtx);
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoReportShapeElement.Stroke(Const aColor : TAlphaColor; Const aWidth : Single) : TNeoReportShapeElement;
Begin FStrokeColor := aColor; FStrokeWidth := aWidth; Result := Self; End;

Function TNeoReportShapeElement.Style : TNeoReportStrokeStylePicker<TNeoReportShapeElement>;
Begin Result := FStrokePicker; End;

Function TNeoReportShapeElement.ArrowStart(Const aValue : Boolean) : TNeoReportShapeElement;
Begin FArrowStart := aValue; Result := Self; End;

Function TNeoReportShapeElement.ArrowEnd(Const aValue : Boolean) : TNeoReportShapeElement;
Begin FArrowEnd := aValue; Result := Self; End;

Function TNeoReportShapeElement.Angles(Const aStartDeg, aSweepDeg : Single) : TNeoReportShapeElement;
Begin FStartAngle := aStartDeg; FSweepAngle := aSweepDeg; Result := Self; End;

Function TNeoReportShapeElement.Sides(Const aCount : Integer) : TNeoReportShapeElement;
Begin FSides := Max(3, aCount); Result := Self; End;

Function TNeoReportShapeElement.InnerRatio(Const aRatio : Single) : TNeoReportShapeElement;
Begin FInnerRatio := EnsureRange(aRatio, 0.15, 0.9); Result := Self; End;

Function TNeoReportShapeElement.Points(Const aPts : TArray<TPointF>) : TNeoReportShapeElement;
Begin FPoints := aPts; Result := Self; End;

Function TNeoReportShapeElement.SvgPath(Const aPathData : String) : TNeoReportShapeElement;
Begin FSvgPath := aPathData; Result := Self; End;

Function TNeoReportShapeElement.DividerLabel(Const aText : String) : TNeoReportShapeElement;
Begin FDividerLabel := aText; Result := Self; End;

{ TNeoReportTextElement }

Constructor TNeoReportTextElement.Create;
Begin
Inherited Create;
FFont         := TNeoReportFontManager.DefaultFontSpec;
FLabelFont    := TNeoReportFontManager.DefaultFontSpec;
FLabelFont.Size   := 8.0;
FLabelFont.Color  := $FF64748B;
FLabelFont.Weight := rfwSemiBold;
FTextAlign    := rtaLeft;
FVAlign       := rvaTop;
FWordWrap     := True;
FMaxLines     := 0;
FFontBuilder  := TNeoReportFontBuilder<TNeoReportTextElement>.Create(Self, @FFont);
FAlignPicker  := TNeoReportTextAlignPicker<TNeoReportTextElement>.Create(Self, @FTextAlign);
FVAlignPicker := TNeoReportVAlignPicker<TNeoReportTextElement>.Create(Self, @FVAlign);
FFormatPicker := TNeoReportFormatPicker<TNeoReportTextElement>.Create(Self, @FFormatKind, @FFormatMask, @FFormatCustom);
End;

Destructor TNeoReportTextElement.Destroy;
Begin
FFormatPicker.Free;
FVAlignPicker.Free;
FAlignPicker.Free;
FFontBuilder.Free;
Inherited Destroy;
End;

Function TNeoReportTextElement.ResolveText(Const aCtx : TNeoReportEvalContext) : String;
Var
   LVal : Variant;
Begin
If FFieldName <> '' Then
   Begin
   If (aCtx.DataSource <> Nil) And (aCtx.RowIndex >= 0) Then
      LVal := aCtx.DataSource.GetFieldValue(aCtx.RowIndex, FFieldName)
   Else
      LVal := Null;
   Result := TNeoReportFormatter.FormatValue(LVal, FFormatKind, FFormatMask, FFormatCustom);
   End
Else
   Result := TNeoReportFormatter.ResolveTokens(FText, aCtx);
End;

Function TNeoReportTextElement.BuildParagraph(Const aText : String; Const aSpec : TNeoReportFontSpec;
   Const aAlign : TNeoReportTextAlign; Const aMaxWidth : Single) : ISkParagraph;
Var
   LPStyle : ISkParagraphStyle;
   LTStyle : ISkTextStyle;
   LBld    : ISkParagraphBuilder;
   LDec    : TSkTextDecorations;
   LPaint  : ISkPaint;
Begin
LPStyle := TSkParagraphStyle.Create;
Case aAlign Of
   rtaLeft:    LPStyle.TextAlign := TSkTextAlign.Left;
   rtaCenter:  LPStyle.TextAlign := TSkTextAlign.Center;
   rtaRight:   LPStyle.TextAlign := TSkTextAlign.Right;
   rtaJustify: LPStyle.TextAlign := TSkTextAlign.Justify;
   End;
If FMaxLines > 0 Then
   Begin
   LPStyle.MaxLines := FMaxLines;
   LPStyle.Ellipsis := '...';
   End
Else If Not FWordWrap Then
   LPStyle.MaxLines := 1;

LTStyle := TSkTextStyle.Create;
LTStyle.Color            := aSpec.Color;
LTStyle.FontSize         := Max(4.0, aSpec.Size);
LTStyle.FontFamilies     := [aSpec.Family, TNeoReportFontManager.Current.DefaultFamily];
LTStyle.FontStyle        := TNeoReportFontManager.ToSkFontStyle(aSpec.Weight, aSpec.Italic);
LTStyle.HeightMultiplier := Max(1.0, aSpec.LineHeight);
If Abs(aSpec.LetterSpacing) > 0.01 Then
   LTStyle.LetterSpacing := aSpec.LetterSpacing;
LDec := [];
If aSpec.Underline Then
   Include(LDec, TSkTextDecoration.Underline);
If aSpec.StrikeThrough Then
   Include(LDec, TSkTextDecoration.LineThrough);
If LDec <> [] Then
   LTStyle.Decorations := LDec;
If aSpec.BackgroundColor <> TAlphaColors.Null Then
   Begin
   LPaint := FFillPaint;
   LPaint.Color := aSpec.BackgroundColor;
   LTStyle.SetBackgroundColor(LPaint);
   End;

LBld := TSkParagraphBuilder.Create(LPStyle);
LBld.PushStyle(LTStyle);
LBld.AddText(aText);
Result := LBld.Build;
Result.Layout(Max(4.0, aMaxWidth));
End;

Function TNeoReportTextElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Var
   LW     : Single;
   LInner : Single;
   LTxt   : String;
   LP1    : ISkParagraph;
   LP2    : ISkParagraph;
   LH     : Single;
Begin
If FWidth > 0 Then
   LW := FWidth
Else If FWidthPercent > 0 Then
   LW := aAvailWidth * (FWidthPercent / 100.0)
Else
   LW := aAvailWidth;

LInner := Max(4.0, LW - FPadLeft - FPadRight);
LTxt   := ResolveText(aCtx);

If FLabelPrefix <> '' Then
   Begin
   If FStackedKV Then
      Begin
      LP1 := BuildParagraph(TNeoReportFormatter.ResolveTokens(FLabelPrefix, aCtx), FLabelFont, FTextAlign, LInner);
      LP2 := BuildParagraph(LTxt, FFont, FTextAlign, LInner);
      LH  := LP1.Height + 1.5 + LP2.Height + FPadTop + FPadBottom;
      End
   Else
      Begin
      LP1 := BuildParagraph(TNeoReportFormatter.ResolveTokens(FLabelPrefix, aCtx) + ': ' + LTxt, FFont, FTextAlign, LInner);
      LH  := LP1.Height + FPadTop + FPadBottom;
      End;
   End
Else
   Begin
   LP1 := BuildParagraph(LTxt, FFont, FTextAlign, LInner);
   If FIsBadge And (FWidth <= 0) Then
      LW := Min(aAvailWidth, LP1.MaxIntrinsicWidth + FPadLeft + FPadRight + 2.0);
   LH := LP1.Height + FPadTop + FPadBottom;
   End;

If FHeight > 0 Then
   LH := FHeight;
Result := TSizeF.Create(LW, Max(6.0, LH));
End;

Procedure TNeoReportTextElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LInner : TRectF;
   LTxt   : String;
   LP1    : ISkParagraph;
   LP2    : ISkParagraph;
   LY     : Single;
   LTotH  : Single;
Begin
aCanvas.Save;
Try
   If Abs(FRotation) > 0.01 Then
      aCanvas.Rotate(FRotation, aRect.CenterPoint.X, aRect.CenterPoint.Y);
   DrawBoxChrome(aCanvas, aRect);

   LInner := TRectF.Create(aRect.Left + FPadLeft, aRect.Top + FPadTop,
      aRect.Right - FPadRight, aRect.Bottom - FPadBottom);
   LTxt := ResolveText(aCtx);

   If FLabelPrefix <> '' Then
      Begin
      If FStackedKV Then
         Begin
         LP1 := BuildParagraph(TNeoReportFormatter.ResolveTokens(FLabelPrefix, aCtx), FLabelFont, FTextAlign, LInner.Width);
         LP2 := BuildParagraph(LTxt, FFont, FTextAlign, LInner.Width);
         LTotH := LP1.Height + 1.5 + LP2.Height;
         Case FVAlign Of
            rvaCenter: LY := LInner.Top + Max(0.0, (LInner.Height - LTotH) * 0.5);
            rvaBottom: LY := LInner.Bottom - LTotH;
         Else
            LY := LInner.Top;
            End;
         LP1.Paint(aCanvas, LInner.Left, LY);
         LP2.Paint(aCanvas, LInner.Left, LY + LP1.Height + 1.5);
         End
      Else
         Begin
         LP1 := BuildParagraph(TNeoReportFormatter.ResolveTokens(FLabelPrefix, aCtx) + ': ' + LTxt, FFont, FTextAlign, LInner.Width);
         Case FVAlign Of
            rvaCenter: LY := LInner.Top + Max(0.0, (LInner.Height - LP1.Height) * 0.5);
            rvaBottom: LY := LInner.Bottom - LP1.Height;
         Else
            LY := LInner.Top;
            End;
         LP1.Paint(aCanvas, LInner.Left, LY);
         End;
      End
   Else
      Begin
      LP1 := BuildParagraph(LTxt, FFont, FTextAlign, LInner.Width);
      Case FVAlign Of
         rvaCenter: LY := LInner.Top + Max(0.0, (LInner.Height - LP1.Height) * 0.5);
         rvaBottom: LY := LInner.Bottom - LP1.Height;
      Else
         LY := LInner.Top;
         End;
      LP1.Paint(aCanvas, LInner.Left, LY);
      End;

   DrawLinkAnnotation(aCanvas, aRect, aCtx);
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoReportTextElement.Text(Const aValue : String) : TNeoReportTextElement;
Begin FText := aValue; Result := Self; End;

Function TNeoReportTextElement.DataField(Const aName : String) : TNeoReportTextElement;
Begin FFieldName := aName; Result := Self; End;

Function TNeoReportTextElement.KeyValue(Const aLabel, aValue : String; Const aStacked : Boolean) : TNeoReportTextElement;
Begin FLabelPrefix := aLabel; FText := aValue; FStackedKV := aStacked; Result := Self; End;

Function TNeoReportTextElement.AsBadge(Const aBgColor, aTextColor : TAlphaColor; Const aRadius : Single) : TNeoReportTextElement;
Begin
FIsBadge := True;
Fill(aBgColor);
Radius(aRadius);
Padding(8, 3, 8, 3);
FFont.Color  := aTextColor;
FFont.Weight := rfwSemiBold;
FFont.Size   := 8.5;
FTextAlign   := rtaCenter;
FVAlign      := rvaCenter;
Result       := Self;
End;

Function TNeoReportTextElement.Font : TNeoReportFontBuilder<TNeoReportTextElement>;
Begin Result := FFontBuilder; End;

Function TNeoReportTextElement.AlignText : TNeoReportTextAlignPicker<TNeoReportTextElement>;
Begin Result := FAlignPicker; End;

Function TNeoReportTextElement.VAlign : TNeoReportVAlignPicker<TNeoReportTextElement>;
Begin Result := FVAlignPicker; End;

Function TNeoReportTextElement.Format : TNeoReportFormatPicker<TNeoReportTextElement>;
Begin Result := FFormatPicker; End;

Function TNeoReportTextElement.WordWrap(Const aValue : Boolean) : TNeoReportTextElement;
Begin FWordWrap := aValue; Result := Self; End;

Function TNeoReportTextElement.MaxLines(Const aCount : Integer) : TNeoReportTextElement;
Begin FMaxLines := Max(0, aCount); Result := Self; End;

{ TNeoReportRichSpanBuilder }

Constructor TNeoReportRichSpanBuilder.Create(Const aOwner : TNeoReportRichTextElement; Const aIndex : Integer);
Begin Inherited Create; FOwner := aOwner; FIndex := aIndex; End;

Function TNeoReportRichSpanBuilder.Family(Const aName : String) : TNeoReportRichSpanBuilder;
Begin FOwner.FSpans[FIndex].Font.Family := aName; Result := Self; End;

Function TNeoReportRichSpanBuilder.Size(Const aPt : Single) : TNeoReportRichSpanBuilder;
Begin FOwner.FSpans[FIndex].Font.Size := Max(4.0, aPt); Result := Self; End;

Function TNeoReportRichSpanBuilder.Bold(Const aValue : Boolean) : TNeoReportRichSpanBuilder;
Begin
If aValue Then FOwner.FSpans[FIndex].Font.Weight := rfwBold Else FOwner.FSpans[FIndex].Font.Weight := rfwRegular;
Result := Self;
End;

Function TNeoReportRichSpanBuilder.Italic(Const aValue : Boolean) : TNeoReportRichSpanBuilder;
Begin FOwner.FSpans[FIndex].Font.Italic := aValue; Result := Self; End;

Function TNeoReportRichSpanBuilder.Underline(Const aValue : Boolean) : TNeoReportRichSpanBuilder;
Begin FOwner.FSpans[FIndex].Font.Underline := aValue; Result := Self; End;

Function TNeoReportRichSpanBuilder.StrikeThrough(Const aValue : Boolean) : TNeoReportRichSpanBuilder;
Begin FOwner.FSpans[FIndex].Font.StrikeThrough := aValue; Result := Self; End;

Function TNeoReportRichSpanBuilder.Color(Const aColor : TAlphaColor) : TNeoReportRichSpanBuilder;
Begin FOwner.FSpans[FIndex].Font.Color := aColor; Result := Self; End;

Function TNeoReportRichSpanBuilder.Background(Const aColor : TAlphaColor) : TNeoReportRichSpanBuilder;
Begin FOwner.FSpans[FIndex].Font.BackgroundColor := aColor; Result := Self; End;

Function TNeoReportRichSpanBuilder.Done : TNeoReportRichTextElement;
Begin Result := FOwner; End;

{ TNeoReportRichTextElement }

Constructor TNeoReportRichTextElement.Create;
Begin
Inherited Create;
FBaseFont    := TNeoReportFontManager.DefaultFontSpec;
FTextAlign   := rtaLeft;
FAlignPicker := TNeoReportTextAlignPicker<TNeoReportRichTextElement>.Create(Self, @FTextAlign);
End;

Destructor TNeoReportRichTextElement.Destroy;
Begin
FreeAndNil(FLastSpanBld);
FAlignPicker.Free;
Inherited Destroy;
End;

Function TNeoReportRichTextElement.BuildParagraph(Const aMaxWidth : Single;
   Const aCtx : TNeoReportEvalContext) : ISkParagraph;
Var
   LPStyle : ISkParagraphStyle;
   LBld    : ISkParagraphBuilder;
   LTStyle : ISkTextStyle;
   LDec    : TSkTextDecorations;
   LPaint  : ISkPaint;
   I       : Integer;
Begin
LPStyle := TSkParagraphStyle.Create;
Case FTextAlign Of
   rtaLeft:    LPStyle.TextAlign := TSkTextAlign.Left;
   rtaCenter:  LPStyle.TextAlign := TSkTextAlign.Center;
   rtaRight:   LPStyle.TextAlign := TSkTextAlign.Right;
   rtaJustify: LPStyle.TextAlign := TSkTextAlign.Justify;
   End;
LBld := TSkParagraphBuilder.Create(LPStyle);
For I := 0 To High(FSpans) Do
   Begin
   LTStyle := TSkTextStyle.Create;
   LTStyle.Color            := FSpans[I].Font.Color;
   LTStyle.FontSize         := Max(4.0, FSpans[I].Font.Size);
   LTStyle.FontFamilies     := [FSpans[I].Font.Family, TNeoReportFontManager.Current.DefaultFamily];
   LTStyle.FontStyle        := TNeoReportFontManager.ToSkFontStyle(FSpans[I].Font.Weight, FSpans[I].Font.Italic);
   LTStyle.HeightMultiplier := Max(1.0, FSpans[I].Font.LineHeight);
   LDec := [];
   If FSpans[I].Font.Underline Then Include(LDec, TSkTextDecoration.Underline);
   If FSpans[I].Font.StrikeThrough Then Include(LDec, TSkTextDecoration.LineThrough);
   If LDec <> [] Then LTStyle.Decorations := LDec;
   If FSpans[I].Font.BackgroundColor <> TAlphaColors.Null Then
      Begin
      LPaint := FFillPaint;
      LPaint.Color := FSpans[I].Font.BackgroundColor;
      LTStyle.SetBackgroundColor(LPaint);
      End;
   LBld.PushStyle(LTStyle);
   LBld.AddText(TNeoReportFormatter.ResolveTokens(FSpans[I].Text, aCtx));
   LBld.Pop;
   End;
Result := LBld.Build;
Result.Layout(Max(4.0, aMaxWidth));
End;

Function TNeoReportRichTextElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Var
   LW : Single;
   LP : ISkParagraph;
Begin
If FWidth > 0 Then LW := FWidth
Else If FWidthPercent > 0 Then LW := aAvailWidth * (FWidthPercent / 100.0)
Else LW := aAvailWidth;
LP := BuildParagraph(Max(4.0, LW - FPadLeft - FPadRight), aCtx);
If FHeight > 0 Then
   Result := TSizeF.Create(LW, FHeight)
Else
   Result := TSizeF.Create(LW, Max(8.0, LP.Height + FPadTop + FPadBottom));
End;

Procedure TNeoReportRichTextElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LP : ISkParagraph;
Begin
DrawBoxChrome(aCanvas, aRect);
LP := BuildParagraph(Max(4.0, aRect.Width - FPadLeft - FPadRight), aCtx);
LP.Paint(aCanvas, aRect.Left + FPadLeft, aRect.Top + FPadTop);
DrawLinkAnnotation(aCanvas, aRect, aCtx);
End;

Function TNeoReportRichTextElement.Span(Const aText : String) : TNeoReportRichSpanBuilder;
Var
   LIdx : Integer;
Begin
LIdx := Length(FSpans);
SetLength(FSpans, LIdx + 1);
FSpans[LIdx].Text := aText;
FSpans[LIdx].Font := FBaseFont;
FreeAndNil(FLastSpanBld);
FLastSpanBld := TNeoReportRichSpanBuilder.Create(Self, LIdx);
Result := FLastSpanBld;
End;

Function TNeoReportRichTextElement.AlignText : TNeoReportTextAlignPicker<TNeoReportRichTextElement>;
Begin Result := FAlignPicker; End;

{ TNeoReportImageElement }

Constructor TNeoReportImageElement.Create;
Begin
Inherited Create;
FFit        := rifContain;
FFallbackBg := $FF1E3A5F;
FFallbackFg := TAlphaColors.White;
FFitPicker  := TNeoReportImageFitPicker<TNeoReportImageElement>.Create(Self, @FFit);
End;

Destructor TNeoReportImageElement.Destroy;
Begin
FFitPicker.Free;
Inherited Destroy;
End;

Function TNeoReportImageElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Var
   LW, LH : Single;
Begin
If FWidth > 0 Then LW := FWidth
Else If FWidthPercent > 0 Then LW := aAvailWidth * (FWidthPercent / 100.0)
Else LW := Min(aAvailWidth, 120.0);

If FHeight > 0 Then LH := FHeight
Else If (FImage <> Nil) And (FImage.Width > 0) Then LH := LW * (FImage.Height / FImage.Width)
Else LH := 60.0;
Result := TSizeF.Create(LW, LH);
End;

Procedure TNeoReportImageElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LInner   : TRectF;
   LDst     : TRectF;
   LSrc     : TRectF;
   LScale   : Single;
   LW, LH   : Single;
   LPaint   : ISkPaint;
   LRad     : Single;
   LRadii   : TSkRoundRectRadii;
   LFont    : ISkFont;
   LSpec    : TNeoReportFontSpec;
   LBounds  : TRectF;
Begin
DrawBoxChrome(aCanvas, aRect);
LInner := TRectF.Create(aRect.Left + FPadLeft, aRect.Top + FPadTop,
   aRect.Right - FPadRight, aRect.Bottom - FPadBottom);
If (LInner.Width <= 0) Or (LInner.Height <= 0) Then
   Exit;

aCanvas.Save;
Try
   If FCircleClip Then
      Begin
      LRad := Min(LInner.Width, LInner.Height) * 0.5;
      LRadii[TSkRoundRectCorner.UpperLeft]  := PointF(LRad, LRad);
      LRadii[TSkRoundRectCorner.UpperRight] := PointF(LRad, LRad);
      LRadii[TSkRoundRectCorner.LowerRight] := PointF(LRad, LRad);
      LRadii[TSkRoundRectCorner.LowerLeft]  := PointF(LRad, LRad);
      FRoundRect.SetRect(LInner, LRadii);
      aCanvas.ClipRoundRect(FRoundRect, TSkClipOp.Intersect, True);
      End
   Else If (FRadiusTL > 0) Or (FRadiusTR > 0) Or (FRadiusBR > 0) Or (FRadiusBL > 0) Then
      Begin
      LRadii[TSkRoundRectCorner.UpperLeft]  := PointF(FRadiusTL, FRadiusTL);
      LRadii[TSkRoundRectCorner.UpperRight] := PointF(FRadiusTR, FRadiusTR);
      LRadii[TSkRoundRectCorner.LowerRight] := PointF(FRadiusBR, FRadiusBR);
      LRadii[TSkRoundRectCorner.LowerLeft]  := PointF(FRadiusBL, FRadiusBL);
      FRoundRect.SetRect(LInner, LRadii);
      aCanvas.ClipRoundRect(FRoundRect, TSkClipOp.Intersect, True);
      End;

   If FImage <> Nil Then
      Begin
      LSrc := TRectF.Create(0, 0, FImage.Width, FImage.Height);
      Case FFit Of
         rifStretch: LDst := LInner;
         rifCenter:
            Begin
            LDst := TRectF.Create(
               LInner.CenterPoint.X - FImage.Width * 0.5,
               LInner.CenterPoint.Y - FImage.Height * 0.5,
               LInner.CenterPoint.X + FImage.Width * 0.5,
               LInner.CenterPoint.Y + FImage.Height * 0.5);
            End;
         rifCover:
            Begin
            LScale := Max(LInner.Width / Max(1, FImage.Width), LInner.Height / Max(1, FImage.Height));
            LW := FImage.Width * LScale;
            LH := FImage.Height * LScale;
            LDst := TRectF.Create(LInner.CenterPoint.X - LW * 0.5, LInner.CenterPoint.Y - LH * 0.5,
               LInner.CenterPoint.X + LW * 0.5, LInner.CenterPoint.Y + LH * 0.5);
            End;
      Else
         Begin
         LScale := Min(LInner.Width / Max(1, FImage.Width), LInner.Height / Max(1, FImage.Height));
         LW := FImage.Width * LScale;
         LH := FImage.Height * LScale;
         LDst := TRectF.Create(LInner.CenterPoint.X - LW * 0.5, LInner.CenterPoint.Y - LH * 0.5,
            LInner.CenterPoint.X + LW * 0.5, LInner.CenterPoint.Y + LH * 0.5);
         End;
         End;
      LPaint := FFillPaint;
      LPaint.AntiAlias := True;
      If FOpacity < 0.999 Then
         LPaint.AlphaF := FOpacity;
      aCanvas.DrawImageRect(FImage, LSrc, LDst, TSkSamplingOptions.High, LPaint);
      End
   Else If FFallbackInitials <> '' Then
      Begin
      LPaint := FFillPaint;
      LPaint.AntiAlias := True;
      LPaint.Color := FFallbackBg;
      aCanvas.DrawRect(LInner, LPaint);
      LSpec := TNeoReportFontManager.DefaultFontSpec;
      LSpec.Size   := Min(LInner.Width, LInner.Height) * 0.40;
      LSpec.Weight := rfwBold;
      LSpec.Color  := FFallbackFg;
      LFont := TNeoReportFontManager.Current.MakeSkFont(LSpec);
      LFont.MeasureText(FFallbackInitials, LBounds);
      LPaint := FFillPaint;
      LPaint.AntiAlias := True;
      LPaint.Color := FFallbackFg;
      aCanvas.DrawSimpleText(FFallbackInitials,
         LInner.CenterPoint.X - LBounds.Width * 0.5,
         LInner.CenterPoint.Y + LBounds.Height * 0.35, LFont, LPaint);
      End;

   DrawLinkAnnotation(aCanvas, aRect, aCtx);
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoReportImageElement.FromFile(Const aFilePath : String) : TNeoReportImageElement;
Begin
Result := Self;
If TFile.Exists(aFilePath) Then
   FImage := TSkImage.MakeFromEncodedFile(aFilePath);
End;

Function TNeoReportImageElement.FromStream(Const aStream : TStream) : TNeoReportImageElement;
Begin
Result := Self;
If aStream <> Nil Then
   FImage := TSkImage.MakeFromEncodedStream(aStream);
End;

Function TNeoReportImageElement.FromBytes(Const aBytes : TBytes) : TNeoReportImageElement;
Begin
Result := Self;
If Length(aBytes) > 0 Then
   FImage := TSkImage.MakeFromEncoded(aBytes);
End;

Function TNeoReportImageElement.FromSkImage(Const aImage : ISkImage) : TNeoReportImageElement;
Begin FImage := aImage; Result := Self; End;

Function TNeoReportImageElement.FromBase64(Const aBase64 : String) : TNeoReportImageElement;
Var
   LBytes : TBytes;
   LRaw   : String;
   LP     : Integer;
Begin
Result := Self;
LRaw := Trim(aBase64);
LP := Pos('base64,', LRaw);
If LP > 0 Then
   LRaw := Copy(LRaw, LP + 7, MaxInt);
If LRaw <> '' Then
   Begin
   LBytes := TNetEncoding.Base64.DecodeStringToBytes(LRaw);
   If Length(LBytes) > 0 Then
      FImage := TSkImage.MakeFromEncoded(LBytes);
   End;
End;

Function TNeoReportImageElement.FromUrl(Const aUrl : String; Const aTimeoutMs : Integer) : TNeoReportImageElement;
Var
   LHttp   : THTTPClient;
   LStream : TMemoryStream;
   LResp   : IHTTPResponse;
Begin
Result := Self;
If Trim(aUrl) = '' Then
   Exit;
LHttp   := THTTPClient.Create;
LStream := TMemoryStream.Create;
Try
   LHttp.ConnectionTimeout := aTimeoutMs;
   LHttp.ResponseTimeout   := aTimeoutMs;
   Try
      LResp := LHttp.Get(aUrl, LStream);
      If (LResp <> Nil) And (LResp.StatusCode = 200) And (LStream.Size > 0) Then
         Begin
         LStream.Position := 0;
         FImage := TSkImage.MakeFromEncodedStream(LStream);
         End;
   Except
      FImage := Nil;
      End;
Finally
   LStream.Free;
   LHttp.Free;
   End;
End;

Function TNeoReportImageElement.Fit : TNeoReportImageFitPicker<TNeoReportImageElement>;
Begin Result := FFitPicker; End;

Function TNeoReportImageElement.Circle(Const aValue : Boolean) : TNeoReportImageElement;
Begin FCircleClip := aValue; Result := Self; End;

Function TNeoReportImageElement.FallbackInitials(Const aInitials : String; Const aBgColor,
   aFgColor : TAlphaColor) : TNeoReportImageElement;
Begin
FFallbackInitials := aInitials;
FFallbackBg       := aBgColor;
FFallbackFg       := aFgColor;
Result            := Self;
End;

{ TNeoReportIconElement }

Constructor TNeoReportIconElement.Create;
Begin
Inherited Create;
FWidth  := 18.0;
FHeight := 18.0;
FColor  := $FF1E3A5F;
End;

Function TNeoReportIconElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Begin
Result := TSizeF.Create(Max(8.0, FWidth), Max(8.0, FHeight));
End;

Procedure TNeoReportIconElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LPath   : ISkPath;
   LPaint  : ISkPaint;
   LBounds : TRectF;
   LScale  : Single;
   LOx, LOy : Single;
Begin
DrawBoxChrome(aCanvas, aRect);
If FIconName = '' Then
   Exit;
LPath := TNeoCoreIcon.GetIconPath(FIconName);
If (LPath = Nil) Or LPath.Bounds.IsEmpty Then
   Exit;
LBounds := LPath.Bounds;
LScale  := Min((aRect.Width - FPadLeft - FPadRight) / Max(1.0, LBounds.Width),
               (aRect.Height - FPadTop - FPadBottom) / Max(1.0, LBounds.Height));
LOx := aRect.CenterPoint.X - (LBounds.Width * LScale) * 0.5 - LBounds.Left * LScale;
LOy := aRect.CenterPoint.Y - (LBounds.Height * LScale) * 0.5 - LBounds.Top * LScale;

aCanvas.Save;
Try
   aCanvas.Translate(LOx, LOy);
   aCanvas.Scale(LScale, LScale);
   LPaint := FFillPaint;
   LPaint.AntiAlias := True;
   LPaint.Style     := TSkPaintStyle.Fill;
   LPaint.Color     := FColor;
   aCanvas.DrawPath(LPath, LPaint);
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoReportIconElement.IconName(Const aName : String) : TNeoReportIconElement;
Begin FIconName := aName; Result := Self; End;

Function TNeoReportIconElement.Color(Const aColor : TAlphaColor) : TNeoReportIconElement;
Begin FColor := aColor; Result := Self; End;

{ TNeoReportSvgElement }

Constructor TNeoReportSvgElement.Create;
Begin
Inherited Create;
FWidth  := 64.0;
FHeight := 64.0;
End;

Function TNeoReportSvgElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Begin
Result := TSizeF.Create(IfThen(FWidth > 0, FWidth, aAvailWidth), Max(12.0, FHeight));
End;

Procedure TNeoReportSvgElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Begin
DrawBoxChrome(aCanvas, aRect);
If FDom = Nil Then
   Exit;
aCanvas.Save;
Try
   aCanvas.Translate(aRect.Left + FPadLeft, aRect.Top + FPadTop);
   FDom.SetContainerSize(TSizeF.Create(Max(1.0, aRect.Width - FPadLeft - FPadRight),
      Max(1.0, aRect.Height - FPadTop - FPadBottom)));
   FDom.Render(aCanvas);
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoReportSvgElement.FromString(Const aSvgXml : String) : TNeoReportSvgElement;
Begin
Result := Self;
If Trim(aSvgXml) <> '' Then
   FDom := TSkSVGDOM.Make(aSvgXml);
End;

Function TNeoReportSvgElement.FromFile(Const aFilePath : String) : TNeoReportSvgElement;
Begin
Result := Self;
If TFile.Exists(aFilePath) Then
   FDom := TSkSVGDOM.MakeFromFile(aFilePath);
End;

{ TNeoReportQRCodeElement }

Constructor TNeoReportQRCodeElement.Create;
Begin
Inherited Create;
FWidth   := 84.0;
FHeight  := 84.0;
FColor   := TAlphaColors.Black;
FBgColor := TAlphaColors.White;
End;

Function TNeoReportQRCodeElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Var
   LS : Single;
Begin
LS := Max(24.0, Min(aAvailWidth, IfThen(FWidth > 0, FWidth, 84.0)));
Result := TSizeF.Create(LS, IfThen(FHeight > 0, FHeight, LS));
End;

Procedure TNeoReportQRCodeElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LData    : String;
   LModules : TArray<Boolean>;
   LGridW   : Integer;
   LSize    : Single;
   LQuiet   : Single;
   LCell    : Single;
   LOx, LOy : Single;
   X, Y     : Integer;
   LPaint   : ISkPaint;
   LCellR   : TRectF;
Begin
DrawBoxChrome(aCanvas, aRect);
LData := TNeoReportFormatter.ResolveTokens(FPayload, aCtx);
If LData = '' Then
   Exit;
LModules := TNeoQRCodeEncoder.Encode(LData, TNeoQRECCLevel.elM, LGridW);
If (LGridW <= 0) Or (Length(LModules) < LGridW * LGridW) Then
   Exit;

LSize  := Min(aRect.Width - FPadLeft - FPadRight, aRect.Height - FPadTop - FPadBottom);
LOx    := aRect.CenterPoint.X - LSize * 0.5;
LOy    := aRect.CenterPoint.Y - LSize * 0.5;
LQuiet := LSize * 0.05;
LCell  := (LSize - 2 * LQuiet) / LGridW;

If FBgColor <> TAlphaColors.Null Then
   Begin
   LPaint := FFillPaint;
   LPaint.Color := FBgColor;
   aCanvas.DrawRect(TRectF.Create(LOx, LOy, LOx + LSize, LOy + LSize), LPaint);
   End;

LPaint := FFillPaint;
LPaint.AntiAlias := FRoundModules;
LPaint.Color     := FColor;
For Y := 0 To LGridW - 1 Do
   For X := 0 To LGridW - 1 Do
      If LModules[Y * LGridW + X] Then
         Begin
         LCellR := TRectF.Create(
            LOx + LQuiet + X * LCell,
            LOy + LQuiet + Y * LCell,
            LOx + LQuiet + (X + 1) * LCell + 0.05,
            LOy + LQuiet + (Y + 1) * LCell + 0.05);
         If FRoundModules Then
            aCanvas.DrawRoundRect(LCellR, LCell * 0.35, LCell * 0.35, LPaint)
         Else
            aCanvas.DrawRect(LCellR, LPaint);
         End;
End;

Function TNeoReportQRCodeElement.Payload(Const aData : String) : TNeoReportQRCodeElement;
Begin FPayload := aData; Result := Self; End;

Function TNeoReportQRCodeElement.Color(Const aColor : TAlphaColor) : TNeoReportQRCodeElement;
Begin FColor := aColor; Result := Self; End;

Function TNeoReportQRCodeElement.Background(Const aColor : TAlphaColor) : TNeoReportQRCodeElement;
Begin FBgColor := aColor; Result := Self; End;

Function TNeoReportQRCodeElement.RoundModules(Const aValue : Boolean) : TNeoReportQRCodeElement;
Begin FRoundModules := aValue; Result := Self; End;

{ TNeoReportBarcodeElement (Code128B / ITF25 / Code39 / EAN13 vetorial puro) }

Const
   C_CODE128_PATTERNS : Array[0..106] Of String = (
      '212222','222122','222221','121223','121322','131222','122213','122312','132212','221213',
      '221312','231212','112232','122132','122231','113222','123122','123221','223211','221132',
      '221231','213212','223112','312131','311222','321122','321221','312212','322112','322211',
      '212123','212321','232121','111323','131123','131321','112313','132113','132311','211313',
      '231113','231311','112133','112331','132131','113123','113321','133121','313121','211331',
      '231131','213113','213311','213131','311123','311321','331121','312113','312311','332111',
      '314111','221411','431111','111224','111422','121124','121421','141122','141221','112214',
      '112412','122114','122411','142112','142211','241211','221114','413111','241112','134111',
      '111242','121142','121241','114212','124112','124211','411212','421112','421211','212141',
      '214121','412121','111143','111341','131141','114113','114311','411113','411311','113141',
      '114131','311141','411131','211412','211214','211232','2331112'
   );

   C_ITF_DIGITS : Array[0..9] Of String = (
      'nnwwn','wnnnw','nwnnw','wwnnn','nnwnw','wnwnn','nwwnn','nnnww','wnnwn','nwnwn'
   );

Constructor TNeoReportBarcodeElement.Create;
Begin
Inherited Create;
FWidth         := 160.0;
FHeight        := 44.0;
FKind          := rbcCode128;
FBarColor      := TAlphaColors.Black;
FShowHumanText := True;
FKindPicker    := TNeoReportBarcodeKindPicker<TNeoReportBarcodeElement>.Create(Self, @FKind);
End;

Destructor TNeoReportBarcodeElement.Destroy;
Begin
FKindPicker.Free;
Inherited Destroy;
End;

Function TNeoReportBarcodeElement.EncodePattern(Const aCode : String) : String;
Var
   I, J     : Integer;
   LSum     : Integer;
   LVal     : Integer;
   LPat     : String;
   LDigits  : String;
   LD1, LD2 : Integer;
   LP1, LP2 : String;
   LBar     : Boolean;
   LCount   : Integer;
Begin
Result := '';
If aCode = '' Then
   Exit;

If FKind = rbcITF25 Then
   Begin
   LDigits := '';
   For I := 1 To Length(aCode) Do
      If CharInSet(aCode[I], ['0'..'9']) Then
         LDigits := LDigits + aCode[I];
   If LDigits = '' Then Exit;
   If (Length(LDigits) Mod 2) = 1 Then
      LDigits := '0' + LDigits;
   Result := '1010'; { Start ITF }
   I := 1;
   While I <= Length(LDigits) Do
      Begin
      LD1 := Ord(LDigits[I]) - Ord('0');
      LD2 := Ord(LDigits[I + 1]) - Ord('0');
      LP1 := C_ITF_DIGITS[LD1];
      LP2 := C_ITF_DIGITS[LD2];
      For J := 1 To 5 Do
         Begin
         If LP1[J] = 'w' Then Result := Result + '111' Else Result := Result + '1';
         If LP2[J] = 'w' Then Result := Result + '000' Else Result := Result + '0';
         End;
      Inc(I, 2);
      End;
   Result := Result + '11101'; { Stop ITF }
   Exit;
   End;

{ Padrão Code128B (suporta ASCII 32..126 com dígito verificador módulo 103) }
LPat := C_CODE128_PATTERNS[104]; { Start B }
LSum := 104;
For I := 1 To Length(aCode) Do
   Begin
   LVal := Ord(aCode[I]) - 32;
   If (LVal < 0) Or (LVal > 94) Then
      LVal := 0;
   LSum := LSum + (LVal * I);
   LPat := LPat + C_CODE128_PATTERNS[LVal];
   End;
LPat := LPat + C_CODE128_PATTERNS[LSum Mod 103];
LPat := LPat + C_CODE128_PATTERNS[106]; { Stop }

LBar := True;
For I := 1 To Length(LPat) Do
   Begin
   LCount := Ord(LPat[I]) - Ord('0');
   If LBar Then
      Result := Result + StringOfChar('1', LCount)
   Else
      Result := Result + StringOfChar('0', LCount);
   LBar := Not LBar;
   End;
End;

Function TNeoReportBarcodeElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Begin
Result := TSizeF.Create(IfThen(FWidth > 0, Min(aAvailWidth, FWidth), aAvailWidth), Max(24.0, FHeight));
End;

Procedure TNeoReportBarcodeElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LCode   : String;
   LBits   : String;
   LInner  : TRectF;
   LTextH  : Single;
   LBarH   : Single;
   LModW   : Single;
   I       : Integer;
   LPaint  : ISkPaint;
   LFont   : ISkFont;
   LSpec   : TNeoReportFontSpec;
   LBounds : TRectF;
Begin
DrawBoxChrome(aCanvas, aRect);
LCode := TNeoReportFormatter.ResolveTokens(FData, aCtx);
LBits := EncodePattern(LCode);
If LBits = '' Then
   Exit;

LInner := TRectF.Create(aRect.Left + FPadLeft, aRect.Top + FPadTop,
   aRect.Right - FPadRight, aRect.Bottom - FPadBottom);
If FShowHumanText Then
   LTextH := 11.0
Else
   LTextH := 0.0;
LBarH := Max(8.0, LInner.Height - LTextH);
LModW := LInner.Width / Length(LBits);

LPaint := FFillPaint;
LPaint.AntiAlias := False;
LPaint.Color     := FBarColor;
For I := 1 To Length(LBits) Do
   If LBits[I] = '1' Then
      aCanvas.DrawRect(TRectF.Create(
         LInner.Left + (I - 1) * LModW,
         LInner.Top,
         LInner.Left + I * LModW + 0.05,
         LInner.Top + LBarH), LPaint);

If FShowHumanText Then
   Begin
   LSpec := TNeoReportFontManager.DefaultFontSpec;
   LSpec.Size  := 8.0;
   LSpec.Color := FBarColor;
   LFont := TNeoReportFontManager.Current.MakeSkFont(LSpec);
   LFont.MeasureText(LCode, LBounds);
   LPaint.AntiAlias := True;
   aCanvas.DrawSimpleText(LCode, LInner.CenterPoint.X - LBounds.Width * 0.5,
      LInner.Top + LBarH + 9.0, LFont, LPaint);
   End;
End;

Function TNeoReportBarcodeElement.Data(Const aValue : String) : TNeoReportBarcodeElement;
Begin FData := aValue; Result := Self; End;

Function TNeoReportBarcodeElement.Kind : TNeoReportBarcodeKindPicker<TNeoReportBarcodeElement>;
Begin Result := FKindPicker; End;

Function TNeoReportBarcodeElement.Color(Const aColor : TAlphaColor) : TNeoReportBarcodeElement;
Begin FBarColor := aColor; Result := Self; End;

Function TNeoReportBarcodeElement.ShowHumanText(Const aValue : Boolean) : TNeoReportBarcodeElement;
Begin FShowHumanText := aValue; Result := Self; End;

{ TNeoReportCheckBoxElement }

Constructor TNeoReportCheckBoxElement.Create;
Begin
Inherited Create;
FColor := $FF1E3A5F;
FFont  := TNeoReportFontManager.DefaultFontSpec;
FFont.Size := 9.5;
End;

Function TNeoReportCheckBoxElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Begin
Result := TSizeF.Create(IfThen(FWidth > 0, FWidth, aAvailWidth), Max(16.0, FHeight));
End;

Procedure TNeoReportCheckBoxElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LBox    : TRectF;
   LPaint  : ISkPaint;
   LBld    : ISkPathBuilder;
   LFont   : ISkFont;
   LCap    : String;
Begin
DrawBoxChrome(aCanvas, aRect);
LBox := TRectF.Create(aRect.Left + FPadLeft, aRect.CenterPoint.Y - 6.0,
   aRect.Left + FPadLeft + 12.0, aRect.CenterPoint.Y + 6.0);

LPaint := FFillPaint;
LPaint.AntiAlias := True;
If FChecked Then
   Begin
   LPaint.Style := TSkPaintStyle.Fill;
   LPaint.Color := FColor;
   aCanvas.DrawRoundRect(LBox, 2.5, 2.5, LPaint);

   LPaint.Style       := TSkPaintStyle.Stroke;
   LPaint.Color       := TAlphaColors.White;
   LPaint.StrokeWidth := 1.6;
   LPaint.StrokeCap   := TSkStrokeCap.Round;
   LBld := FPathBuilder;
   LBld.MoveTo(LBox.Left + 2.5, LBox.CenterPoint.Y);
   LBld.LineTo(LBox.Left + 5.0, LBox.Bottom - 3.0);
   LBld.LineTo(LBox.Right - 2.5, LBox.Top + 3.0);
   aCanvas.DrawPath(LBld.Detach, LPaint);
   End
Else
   Begin
   LPaint.Style       := TSkPaintStyle.Stroke;
   LPaint.Color       := $FF94A3B8;
   LPaint.StrokeWidth := 1.1;
   aCanvas.DrawRoundRect(LBox, 2.5, 2.5, LPaint);
   End;

LCap := TNeoReportFormatter.ResolveTokens(FLabel, aCtx);
If LCap <> '' Then
   Begin
   LFont := TNeoReportFontManager.Current.MakeSkFont(FFont);
   LPaint := FFillPaint;
   LPaint.AntiAlias := True;
   LPaint.Color := FFont.Color;
   aCanvas.DrawSimpleText(LCap, LBox.Right + 6.0, aRect.CenterPoint.Y + FFont.Size * 0.35, LFont, LPaint);
   End;
End;

Function TNeoReportCheckBoxElement.Checked(Const aValue : Boolean) : TNeoReportCheckBoxElement;
Begin FChecked := aValue; Result := Self; End;

Function TNeoReportCheckBoxElement.Caption(Const aText : String) : TNeoReportCheckBoxElement;
Begin FLabel := aText; Result := Self; End;

Function TNeoReportCheckBoxElement.Color(Const aColor : TAlphaColor) : TNeoReportCheckBoxElement;
Begin FColor := aColor; Result := Self; End;

{ TNeoReportProgressBarElement }

Constructor TNeoReportProgressBarElement.Create;
Begin
Inherited Create;
FHeight     := 12.0;
FBarColor   := $FF1E3A5F;
FTrackColor := $FFE2E8F0;
FShowLabel  := True;
End;

Function TNeoReportProgressBarElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Begin
Result := TSizeF.Create(IfThen(FWidth > 0, FWidth, aAvailWidth), Max(8.0, FHeight));
End;

Procedure TNeoReportProgressBarElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LPct    : Single;
   LBarR   : TRectF;
   LFillR  : TRectF;
   LRad    : Single;
   LPaint  : ISkPaint;
   LFont   : ISkFont;
   LSpec   : TNeoReportFontSpec;
   LLbl    : String;
Begin
LPct  := EnsureRange(FPercent, 0, 100);
LBarR := aRect;
If FShowLabel Then
   LBarR.Right := Max(LBarR.Left + 20, LBarR.Right - 34.0);
LRad := LBarR.Height * 0.5;

LPaint := FFillPaint;
LPaint.AntiAlias := True;
LPaint.Color := FTrackColor;
aCanvas.DrawRoundRect(LBarR, LRad, LRad, LPaint);

If LPct > 0 Then
   Begin
   LFillR := TRectF.Create(LBarR.Left, LBarR.Top, LBarR.Left + LBarR.Width * (LPct / 100.0), LBarR.Bottom);
   LPaint.Color := FBarColor;
   aCanvas.DrawRoundRect(LFillR, LRad, LRad, LPaint);
   End;

If FShowLabel Then
   Begin
   LLbl := IntToStr(Round(LPct)) + '%';
   LSpec := TNeoReportFontManager.DefaultFontSpec;
   LSpec.Size   := 8.5;
   LSpec.Weight := rfwSemiBold;
   LFont := TNeoReportFontManager.Current.MakeSkFont(LSpec);
   LPaint.Color := LSpec.Color;
   aCanvas.DrawSimpleText(LLbl, LBarR.Right + 6.0, LBarR.CenterPoint.Y + 3.0, LFont, LPaint);
   End;
End;

Function TNeoReportProgressBarElement.Value(Const aPercent0To100 : Single) : TNeoReportProgressBarElement;
Begin FPercent := EnsureRange(aPercent0To100, 0, 100); Result := Self; End;

Function TNeoReportProgressBarElement.Colors(Const aActive, aTrack : TAlphaColor) : TNeoReportProgressBarElement;
Begin FBarColor := aActive; FTrackColor := aTrack; Result := Self; End;

Function TNeoReportProgressBarElement.ShowLabel(Const aValue : Boolean) : TNeoReportProgressBarElement;
Begin FShowLabel := aValue; Result := Self; End;

{ TNeoReportSignatureElement }

Constructor TNeoReportSignatureElement.Create;
Begin
Inherited Create;
FHeight    := 58.0;
FLineColor := $FF64748B;
End;

Function TNeoReportSignatureElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Begin
Result := TSizeF.Create(IfThen(FWidth > 0, FWidth, aAvailWidth), Max(44.0, FHeight));
End;

Procedure TNeoReportSignatureElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LLineY  : Single;
   LPaint  : ISkPaint;
   LFont   : ISkFont;
   LSpec   : TNeoReportFontSpec;
   LBounds : TRectF;
   LImgR   : TRectF;
   LSrc    : TRectF;
   LTxt    : String;
Begin
DrawBoxChrome(aCanvas, aRect);
LLineY := aRect.Bottom - 24.0;

If FSignImage <> Nil Then
   Begin
   LSrc  := TRectF.Create(0, 0, FSignImage.Width, FSignImage.Height);
   LImgR := TRectF.Create(aRect.Left + 16, aRect.Top + 2, aRect.Right - 16, LLineY - 4);
   aCanvas.DrawImageRect(FSignImage, LSrc, LImgR, TSkSamplingOptions.High);
   End;

LPaint := FFillPaint;
LPaint.AntiAlias   := True;
LPaint.Style       := TSkPaintStyle.Stroke;
LPaint.Color       := FLineColor;
LPaint.StrokeWidth := 0.8;
aCanvas.DrawLine(aRect.Left + 8, LLineY, aRect.Right - 8, LLineY, LPaint);

LPaint.Style := TSkPaintStyle.Fill;
LTxt := TNeoReportFormatter.ResolveTokens(FSignerName, aCtx);
If LTxt <> '' Then
   Begin
   LSpec := TNeoReportFontManager.DefaultFontSpec;
   LSpec.Size   := 9.0;
   LSpec.Weight := rfwSemiBold;
   LFont := TNeoReportFontManager.Current.MakeSkFont(LSpec);
   LFont.MeasureText(LTxt, LBounds);
   LPaint.Color := LSpec.Color;
   aCanvas.DrawSimpleText(LTxt, aRect.CenterPoint.X - LBounds.Width * 0.5, LLineY + 11.0, LFont, LPaint);
   End;

LTxt := Trim(TNeoReportFormatter.ResolveTokens(FSignerRole, aCtx));
If FDateText <> '' Then
   Begin
   If LTxt <> '' Then LTxt := LTxt + ' · ';
   LTxt := LTxt + TNeoReportFormatter.ResolveTokens(FDateText, aCtx);
   End;
If LTxt <> '' Then
   Begin
   LSpec := TNeoReportFontManager.DefaultFontSpec;
   LSpec.Size  := 7.8;
   LSpec.Color := $FF64748B;
   LFont := TNeoReportFontManager.Current.MakeSkFont(LSpec);
   LFont.MeasureText(LTxt, LBounds);
   LPaint.Color := LSpec.Color;
   aCanvas.DrawSimpleText(LTxt, aRect.CenterPoint.X - LBounds.Width * 0.5, LLineY + 21.0, LFont, LPaint);
   End;
End;

Function TNeoReportSignatureElement.Signer(Const aName, aRoleOrDoc : String) : TNeoReportSignatureElement;
Begin FSignerName := aName; FSignerRole := aRoleOrDoc; Result := Self; End;

Function TNeoReportSignatureElement.DateText(Const aText : String) : TNeoReportSignatureElement;
Begin FDateText := aText; Result := Self; End;

Function TNeoReportSignatureElement.SignatureImage(Const aImage : ISkImage) : TNeoReportSignatureElement;
Begin FSignImage := aImage; Result := Self; End;

{ TNeoReportCustomDrawElement }

Constructor TNeoReportCustomDrawElement.Create;
Begin
Inherited Create;
FHeight := 120.0;
End;

Function TNeoReportCustomDrawElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Begin
Result := TSizeF.Create(IfThen(FWidth > 0, FWidth, aAvailWidth), Max(10.0, FHeight));
End;

Procedure TNeoReportCustomDrawElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Begin
DrawBoxChrome(aCanvas, aRect);
If Assigned(FOnDraw) Then
   FOnDraw(aCanvas, aRect, aCtx);
End;

Function TNeoReportCustomDrawElement.OnDraw(Const aProc : TNeoReportDrawProc) : TNeoReportCustomDrawElement;
Begin FOnDraw := aProc; Result := Self; End;

{ TNeoReportSpacerElement }

Constructor TNeoReportSpacerElement.CreateSize(Const aHeight : Single);
Begin
Inherited Create;
FHeight := Max(0.0, aHeight);
End;

Function TNeoReportSpacerElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Begin
Result := TSizeF.Create(aAvailWidth, FHeight);
End;

Procedure TNeoReportSpacerElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Begin
{ Espaço em branco intencional }
End;

{ TNeoReportTableElement }

Constructor TNeoReportTableElement.Create;
Begin
Inherited Create;
FStaticRows   := TList<TArray<String>>.Create;
FHeaderBg     := $FF1E3A5F;
FHeaderFg     := TAlphaColors.White;
FZebraEven    := TAlphaColors.White;
FZebraOdd     := $FFF8FAFC;
FFooterBg     := $FFF1F5F9;
FGridColor    := $FFE2E8F0;
FBorderStyle  := rtbHorizontal;
FHeaderHeight := 24.0;
FRowHeight    := 21.0;
FRepeatHeader := True;
FFont         := TNeoReportFontManager.DefaultFontSpec;
FFont.Size    := 9.0;
FHeaderFont   := FFont;
FHeaderFont.Weight := rfwSemiBold;
FHeaderFont.Color  := FHeaderFg;
FBorderPicker := TNeoReportTableBorderPicker<TNeoReportTableElement>.Create(Self, @FBorderStyle);
FKeepTogether := False; { Tabelas podem quebrar entre páginas! }
End;

Destructor TNeoReportTableElement.Destroy;
Begin
FBorderPicker.Free;
FStaticRows.Free;
Inherited Destroy;
End;

Function TNeoReportTableElement.ResolveColumnWidths(Const aTotalW : Single) : TArray<Single>;
Var
   I         : Integer;
   LFixedSum : Single;
   LWeightSum: Single;
   LRem      : Single;
Begin
SetLength(Result, Length(FColumns));
LFixedSum  := 0;
LWeightSum := 0;
For I := 0 To High(FColumns) Do
   If FColumns[I].Width > 0 Then
      LFixedSum := LFixedSum + FColumns[I].Width
   Else
      LWeightSum := LWeightSum + Max(0.1, FColumns[I].Weight);
LRem := Max(0.0, aTotalW - LFixedSum);
For I := 0 To High(FColumns) Do
   If FColumns[I].Width > 0 Then
      Result[I] := FColumns[I].Width
   Else
      Result[I] := LRem * (Max(0.1, FColumns[I].Weight) / Max(0.1, LWeightSum));
End;

Function TNeoReportTableElement.GetTotalRowCount(Const aCtx : TNeoReportEvalContext) : Integer;
Begin
If FDataSource <> Nil Then
   Result := FDataSource.RecordCount
Else If FStaticRows.Count > 0 Then
   Result := FStaticRows.Count
Else If aCtx.DataSource <> Nil Then
   Result := aCtx.DataSource.RecordCount
Else
   Result := 0;
End;

Function TNeoReportTableElement.RowCountFor(Const aCtx : TNeoReportEvalContext) : Integer;
Begin
Result := GetTotalRowCount(aCtx);
End;

Function TNeoReportTableElement.GetHasFooter : Boolean;
Begin
Result := Length(FFooterCells) > 0;
End;

Function TNeoReportTableElement.GetCellText(Const aRowIdx, aColIdx : Integer; Const aCtx : TNeoReportEvalContext) : String;
Var
   LSrc : INeoReportDataSource;
   LVal : Variant;
Begin
Result := '';
If (aColIdx < 0) Or (aColIdx > High(FColumns)) Then
   Exit;
If FDataSource <> Nil Then
   LSrc := FDataSource
Else If FStaticRows.Count > 0 Then
   Begin
   If (aRowIdx >= 0) And (aRowIdx < FStaticRows.Count) And (aColIdx <= High(FStaticRows[aRowIdx])) Then
      Result := TNeoReportFormatter.ResolveTokens(FStaticRows[aRowIdx][aColIdx], aCtx);
   Exit;
   End
Else
   LSrc := aCtx.DataSource;

If (LSrc <> Nil) And (aRowIdx >= 0) And (aRowIdx < LSrc.RecordCount) Then
   Begin
   LVal := LSrc.GetFieldValue(aRowIdx, FColumns[aColIdx].FieldName);
   Result := TNeoReportFormatter.FormatValue(LVal, FColumns[aColIdx].FormatKind, FColumns[aColIdx].FormatMask);
   End;
End;

Function TNeoReportTableElement.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Var
   LW   : Single;
   LH   : Single;
   LRows: Integer;
Begin
LW    := IfThen(FWidth > 0, Min(aAvailWidth, FWidth), aAvailWidth);
LRows := GetTotalRowCount(aCtx);
LH    := FHeaderHeight + (LRows * FRowHeight);
If Length(FFooterCells) > 0 Then
   LH := LH + FRowHeight;
Result := TSizeF.Create(LW, LH);
End;

Procedure TNeoReportTableElement.RenderRowRange(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aStartRow, aEndRow : Integer; Const aIncludeHeader, aIncludeFooter : Boolean;
   Const aCtx : TNeoReportEvalContext);
Var
   LColW   : TArray<Single>;
   LY      : Single;
   LX      : Single;
   R, C    : Integer;
   LPaint  : ISkPaint;
   LGridP  : ISkPaint;
   LFont   : ISkFont;
   LHFont  : ISkFont;
   LBounds : TRectF;
   LTxt    : String;
   LDrawX  : Single;
   LCellW  : Single;
   LFSpec  : TNeoReportFontSpec;
Begin
If Length(FColumns) = 0 Then
   Exit;
LColW := ResolveColumnWidths(aRect.Width);
LY    := aRect.Top;

LPaint := FFillPaint;
LPaint.AntiAlias := True;

LGridP := FStrokePaint;
LGridP.AntiAlias   := True;
LGridP.Style       := TSkPaintStyle.Stroke;
LGridP.Color       := FGridColor;
LGridP.StrokeWidth := 0.6;

FHeaderFont.Color := FHeaderFg;
LHFont := TNeoReportFontManager.Current.MakeSkFont(FHeaderFont);
LFont  := TNeoReportFontManager.Current.MakeSkFont(FFont);

{ Cabeçalho }
If aIncludeHeader Then
   Begin
   LPaint.Color := FHeaderBg;
   aCanvas.DrawRoundRect(TRectF.Create(aRect.Left, LY, aRect.Right, LY + FHeaderHeight), 3, 3, LPaint);
   LX := aRect.Left;
   LPaint.Color := FHeaderFg;
   For C := 0 To High(FColumns) Do
      Begin
      LCellW := LColW[C];
      LTxt   := FColumns[C].Title;
      LHFont.MeasureText(LTxt, LBounds);
      Case FColumns[C].Align Of
         rtaCenter: LDrawX := LX + (LCellW - LBounds.Width) * 0.5;
         rtaRight:  LDrawX := LX + LCellW - LBounds.Width - 6.0;
      Else
         LDrawX := LX + 6.0;
         End;
      aCanvas.DrawSimpleText(LTxt, LDrawX, LY + FHeaderHeight * 0.5 + FHeaderFont.Size * 0.35, LHFont, LPaint);
      LX := LX + LCellW;
      End;
   LY := LY + FHeaderHeight;
   End;

{ Linhas de dados }
For R := aStartRow To aEndRow Do
   Begin
   If (R Mod 2) = 0 Then
      LPaint.Color := FZebraEven
   Else
      LPaint.Color := FZebraOdd;
   aCanvas.DrawRect(TRectF.Create(aRect.Left, LY, aRect.Right, LY + FRowHeight), LPaint);

   LX := aRect.Left;
   LPaint.Color := FFont.Color;
   For C := 0 To High(FColumns) Do
      Begin
      LCellW := LColW[C];
      LTxt   := GetCellText(R, C, aCtx);
      LFont.MeasureText(LTxt, LBounds);
      Case FColumns[C].Align Of
         rtaCenter: LDrawX := LX + (LCellW - LBounds.Width) * 0.5;
         rtaRight:  LDrawX := LX + LCellW - LBounds.Width - 6.0;
      Else
         LDrawX := LX + 6.0;
         End;
      aCanvas.Save;
      Try
         aCanvas.ClipRect(TRectF.Create(LX + 2, LY, LX + LCellW - 2, LY + FRowHeight));
         aCanvas.DrawSimpleText(LTxt, LDrawX, LY + FRowHeight * 0.5 + FFont.Size * 0.35, LFont, LPaint);
      Finally
         aCanvas.Restore;
         End;
      If (FBorderStyle = rtbGrid) And (C > 0) Then
         aCanvas.DrawLine(LX, LY, LX, LY + FRowHeight, LGridP);
      LX := LX + LCellW;
      End;

   If FBorderStyle In [rtbHorizontal, rtbGrid] Then
      aCanvas.DrawLine(aRect.Left, LY + FRowHeight, aRect.Right, LY + FRowHeight, LGridP);
   LY := LY + FRowHeight;
   End;

{ Rodapé / Totais }
If aIncludeFooter And (Length(FFooterCells) > 0) Then
   Begin
   LPaint.Color := FFooterBg;
   aCanvas.DrawRect(TRectF.Create(aRect.Left, LY, aRect.Right, LY + FRowHeight), LPaint);
   LFSpec := FFont;
   LFSpec.Weight := rfwBold;
   LHFont := TNeoReportFontManager.Current.MakeSkFont(LFSpec);
   LX := aRect.Left;
   LPaint.Color := LFSpec.Color;
   For C := 0 To High(FColumns) Do
      Begin
      LCellW := LColW[C];
      If C <= High(FFooterCells) Then
         LTxt := TNeoReportFormatter.ResolveTokens(FFooterCells[C], aCtx)
      Else
         LTxt := '';
      If LTxt <> '' Then
         Begin
         LHFont.MeasureText(LTxt, LBounds);
         Case FColumns[C].Align Of
            rtaCenter: LDrawX := LX + (LCellW - LBounds.Width) * 0.5;
            rtaRight:  LDrawX := LX + LCellW - LBounds.Width - 6.0;
         Else
            LDrawX := LX + 6.0;
            End;
         aCanvas.DrawSimpleText(LTxt, LDrawX, LY + FRowHeight * 0.5 + LFSpec.Size * 0.35, LHFont, LPaint);
         End;
      LX := LX + LCellW;
      End;
   LY := LY + FRowHeight;
   End;

If FBorderStyle In [rtbGrid, rtbOutline] Then
   aCanvas.DrawRect(TRectF.Create(aRect.Left, aRect.Top, aRect.Right, LY), LGridP);
End;

Procedure TNeoReportTableElement.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LRows : Integer;
Begin
LRows := GetTotalRowCount(aCtx);
RenderRowRange(aCanvas, aRect, 0, LRows - 1, True, Length(FFooterCells) > 0, aCtx);
End;

{ TNeoReportColAlignPicker<T> }

Class Function TNeoReportColAlignPicker<T>.Create(Const aApply : TProc<TNeoReportTextAlign>; Const aBack : T) : TNeoReportColAlignPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoReportColAlignPicker<T>.Pick(Const aValue : TNeoReportTextAlign) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoReportColAlignPicker<T>.Left    : T; Begin Result := Pick(TNeoReportTextAlign.rtaLeft);    End;
Function TNeoReportColAlignPicker<T>.Center  : T; Begin Result := Pick(TNeoReportTextAlign.rtaCenter);  End;
Function TNeoReportColAlignPicker<T>.Right   : T; Begin Result := Pick(TNeoReportTextAlign.rtaRight);   End;
Function TNeoReportColAlignPicker<T>.Justify : T; Begin Result := Pick(TNeoReportTextAlign.rtaJustify); End;

{ TNeoReportColFormatPicker<T> }

Class Function TNeoReportColFormatPicker<T>.Create(Const aApply : TProc<TNeoReportFormatKind>; Const aBack : T) : TNeoReportColFormatPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoReportColFormatPicker<T>.Pick(Const aValue : TNeoReportFormatKind) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoReportColFormatPicker<T>.None     : T; Begin Result := Pick(TNeoReportFormatKind.rfmNone);     End;
Function TNeoReportColFormatPicker<T>.Currency : T; Begin Result := Pick(TNeoReportFormatKind.rfmCurrency); End;
Function TNeoReportColFormatPicker<T>.Number   : T; Begin Result := Pick(TNeoReportFormatKind.rfmNumber);   End;
Function TNeoReportColFormatPicker<T>.Percent  : T; Begin Result := Pick(TNeoReportFormatKind.rfmPercent);  End;
Function TNeoReportColFormatPicker<T>.Date     : T; Begin Result := Pick(TNeoReportFormatKind.rfmDate);     End;
Function TNeoReportColFormatPicker<T>.DateTime : T; Begin Result := Pick(TNeoReportFormatKind.rfmDateTime); End;
Function TNeoReportColFormatPicker<T>.CpfCnpj  : T; Begin Result := Pick(TNeoReportFormatKind.rfmCpfCnpj);  End;
Function TNeoReportColFormatPicker<T>.Phone    : T; Begin Result := Pick(TNeoReportFormatKind.rfmPhone);    End;
Function TNeoReportColFormatPicker<T>.Custom   : T; Begin Result := Pick(TNeoReportFormatKind.rfmCustom);   End;

{ TNeoReportColumnBuilder }

Constructor TNeoReportColumnBuilder.Create(aOwner : TNeoReportTableElement);
Begin
Inherited Create;
FOwner      := aOwner;
FWeight     := 1.0;
FWidth      := 0;
FFixedWidth := False;
FAlign      := TNeoReportTextAlign.rtaLeft;
FFormat     := TNeoReportFormatKind.rfmNone;
End;

Function TNeoReportColumnBuilder.Title(Const aValue : String) : TNeoReportColumnBuilder;
Begin
FTitle := aValue;
Result := Self;
End;

Function TNeoReportColumnBuilder.Field(Const aValue : String) : TNeoReportColumnBuilder;
Begin
FFieldName := aValue;
Result     := Self;
End;

Function TNeoReportColumnBuilder.Weight(Const aValue : Single) : TNeoReportColumnBuilder;
Begin
FWeight     := aValue;
FFixedWidth := False;
Result      := Self;
End;

Function TNeoReportColumnBuilder.Width(Const aPt : Single) : TNeoReportColumnBuilder;
Begin
FWidth      := aPt;
FFixedWidth := True;
Result      := Self;
End;

Function TNeoReportColumnBuilder.Align : TNeoReportColAlignPicker<TNeoReportColumnBuilder>;
Begin
Result := TNeoReportColAlignPicker<TNeoReportColumnBuilder>.Create(
   Procedure(aValue : TNeoReportTextAlign)
   Begin
   FAlign := aValue;
   End, Self);
End;

Function TNeoReportColumnBuilder.Format : TNeoReportColFormatPicker<TNeoReportColumnBuilder>;
Begin
Result := TNeoReportColFormatPicker<TNeoReportColumnBuilder>.Create(
   Procedure(aValue : TNeoReportFormatKind)
   Begin
   FFormat := aValue;
   End, Self);
End;

Function TNeoReportColumnBuilder.Mask(Const aValue : String) : TNeoReportColumnBuilder;
Begin
FMask  := aValue;
Result := Self;
End;

Function TNeoReportColumnBuilder.Done : TNeoReportTableElement;
Var
   LIdx : Integer;
Begin
Result := FOwner;
LIdx   := Length(FOwner.FColumns);
SetLength(FOwner.FColumns, LIdx + 1);
FOwner.FColumns[LIdx].Title     := FTitle;
FOwner.FColumns[LIdx].FieldName := FFieldName;
If FFixedWidth Then
   Begin
   FOwner.FColumns[LIdx].Width  := FWidth;
   FOwner.FColumns[LIdx].Weight := 0;
   End
Else
   Begin
   FOwner.FColumns[LIdx].Width  := 0;
   FOwner.FColumns[LIdx].Weight := Max(0.1, FWeight);
   End;
FOwner.FColumns[LIdx].Align      := FAlign;
FOwner.FColumns[LIdx].FormatKind := FFormat;
FOwner.FColumns[LIdx].FormatMask := FMask;
Free;
End;

Function TNeoReportTableElement.AddColumn(Const aTitle, aFieldName : String; Const aWeightOrWidth : Single;
   Const aFixedWidth : Boolean) : TNeoReportTableElement;
Var
   LIdx : Integer;
Begin
LIdx := Length(FColumns);
SetLength(FColumns, LIdx + 1);
FColumns[LIdx].Title      := aTitle;
FColumns[LIdx].FieldName  := aFieldName;
If aFixedWidth Then
   Begin
   FColumns[LIdx].Width  := aWeightOrWidth;
   FColumns[LIdx].Weight := 0;
   End
Else
   Begin
   FColumns[LIdx].Width  := 0;
   FColumns[LIdx].Weight := Max(0.1, aWeightOrWidth);
   End;
FColumns[LIdx].Align      := TNeoReportTextAlign.rtaLeft;
FColumns[LIdx].FormatKind := TNeoReportFormatKind.rfmNone;
FColumns[LIdx].FormatMask := '';
Result := Self;
End;

Function TNeoReportTableElement.Column : TNeoReportColumnBuilder;
Begin
Result := TNeoReportColumnBuilder.Create(Self);
End;

Function TNeoReportTableElement.Column(Const aTitle, aFieldName : String) : TNeoReportColumnBuilder;
Begin
Result := TNeoReportColumnBuilder.Create(Self).Title(aTitle).Field(aFieldName);
End;

Function TNeoReportTableElement.AddRow(Const aCells : Array Of String) : TNeoReportTableElement;
Var
   LArr : TArray<String>;
   I    : Integer;
Begin
SetLength(LArr, Length(aCells));
For I := 0 To High(aCells) Do
   LArr[I] := aCells[I];
FStaticRows.Add(LArr);
Result := Self;
End;

Function TNeoReportTableElement.FooterRow(Const aCells : Array Of String) : TNeoReportTableElement;
Var
   I : Integer;
Begin
SetLength(FFooterCells, Length(aCells));
For I := 0 To High(aCells) Do
   FFooterCells[I] := aCells[I];
Result := Self;
End;

Function TNeoReportTableElement.BindDataSource(Const aSource : INeoReportDataSource) : TNeoReportTableElement;
Begin FDataSource := aSource; Result := Self; End;

Function TNeoReportTableElement.HeaderColors(Const aBg, aFg : TAlphaColor) : TNeoReportTableElement;
Begin FHeaderBg := aBg; FHeaderFg := aFg; Result := Self; End;

Function TNeoReportTableElement.Zebra(Const aEven, aOdd : TAlphaColor) : TNeoReportTableElement;
Begin FZebraEven := aEven; FZebraOdd := aOdd; Result := Self; End;

Function TNeoReportTableElement.GridColor(Const aColor : TAlphaColor) : TNeoReportTableElement;
Begin FGridColor := aColor; Result := Self; End;

Function TNeoReportTableElement.TableBorder : TNeoReportTableBorderPicker<TNeoReportTableElement>;
Begin Result := FBorderPicker; End;

Function TNeoReportTableElement.HeaderHeight(Const aPt : Single) : TNeoReportTableElement;
Begin FHeaderHeight := Max(14.0, aPt); Result := Self; End;

Function TNeoReportTableElement.RowHeight(Const aPt : Single) : TNeoReportTableElement;
Begin FRowHeight := Max(12.0, aPt); Result := Self; End;

Function TNeoReportTableElement.RepeatHeader(Const aValue : Boolean) : TNeoReportTableElement;
Begin FRepeatHeader := aValue; Result := Self; End;

Function TNeoReportTableElement.FontSize(Const aPt : Single) : TNeoReportTableElement;
Begin FFont.Size := Max(5.0, aPt); FHeaderFont.Size := FFont.Size; Result := Self; End;

{ TNeoReportContainer }

Constructor TNeoReportContainer.CreateLayout(Const aIsRow : Boolean);
Begin
Inherited Create;
FIsRow    := aIsRow;
FGap      := 4.0;
FChildren := TObjectList<TNeoReportElement>.Create(True);
End;

Destructor TNeoReportContainer.Destroy;
Begin
FChildren.Free;
Inherited Destroy;
End;

Function TNeoReportContainer.Measure(Const aAvailWidth : Single; Const aCtx : TNeoReportEvalContext) : TSizeF;
Var
   LW         : Single;
   LInnerW    : Single;
   I          : Integer;
   LChild     : TNeoReportElement;
   LFlowCount : Integer;
   LFixedW    : Single;
   LFlexSum   : Single;
   LMaxH      : Single;
   LTotalH    : Single;
   LSz        : TSizeF;
   LChildW    : Single;
   LVisCount  : Integer;
Begin
If FWidth > 0 Then LW := Min(aAvailWidth, FWidth)
Else If FWidthPercent > 0 Then LW := aAvailWidth * (FWidthPercent / 100.0)
Else LW := aAvailWidth;

LInnerW := Max(4.0, LW - FPadLeft - FPadRight);

If FIsRow Then
   Begin
   LFixedW    := 0;
   LFlexSum   := 0;
   LFlowCount := 0;
   For I := 0 To FChildren.Count - 1 Do
      Begin
      LChild := FChildren[I];
      If (Not LChild.IsVisible(aCtx)) Or LChild.IsAbsolute Then
         Continue;
      Inc(LFlowCount);
      If LChild.PropWidth > 0 Then
         LFixedW := LFixedW + LChild.PropWidth + LChild.MarginLeft + LChild.MarginRight
      Else If LChild.PropWidthPct > 0 Then
         LFixedW := LFixedW + (LInnerW * LChild.PropWidthPct / 100.0) + LChild.MarginLeft + LChild.MarginRight
      Else
         LFlexSum := LFlexSum + Max(1.0, LChild.PropFlex);
      End;

   LMaxH := 0;
   For I := 0 To FChildren.Count - 1 Do
      Begin
      LChild := FChildren[I];
      If (Not LChild.IsVisible(aCtx)) Or LChild.IsAbsolute Then
         Continue;
      If LChild.PropWidth > 0 Then
         LChildW := LChild.PropWidth
      Else If LChild.PropWidthPct > 0 Then
         LChildW := LInnerW * (LChild.PropWidthPct / 100.0)
      Else
         LChildW := Max(4.0, (LInnerW - LFixedW - Max(0, LFlowCount - 1) * FGap) *
            (Max(1.0, LChild.PropFlex) / Max(1.0, LFlexSum)));
      LSz := LChild.Measure(LChildW, aCtx);
      LMaxH := Max(LMaxH, LSz.Height + LChild.MarginTop + LChild.MarginBottom);
      End;
   LTotalH := LMaxH + FPadTop + FPadBottom;
   End
Else
   Begin
   LTotalH   := FPadTop + FPadBottom;
   LVisCount := 0;
   For I := 0 To FChildren.Count - 1 Do
      Begin
      LChild := FChildren[I];
      If (Not LChild.IsVisible(aCtx)) Or LChild.IsAbsolute Then
         Continue;
      If LVisCount > 0 Then
         LTotalH := LTotalH + FGap;
      LSz := LChild.Measure(Max(4.0, LInnerW - LChild.MarginLeft - LChild.MarginRight), aCtx);
      LTotalH := LTotalH + LSz.Height + LChild.MarginTop + LChild.MarginBottom;
      Inc(LVisCount);
      End;
   End;

If FHeight > 0 Then
   LTotalH := FHeight;
Result := TSizeF.Create(LW, LTotalH);
End;

Procedure TNeoReportContainer.Render(Const aCanvas : ISkCanvas; Const aRect : TRectF;
   Const aCtx : TNeoReportEvalContext);
Var
   LInner     : TRectF;
   I          : Integer;
   LChild     : TNeoReportElement;
   LFlowCount : Integer;
   LFixedW    : Single;
   LFlexSum   : Single;
   LX, LY     : Single;
   LChildW    : Single;
   LSz        : TSizeF;
   LChildR    : TRectF;
   LVisCount  : Integer;
Begin
DrawBoxChrome(aCanvas, aRect);
LInner := TRectF.Create(aRect.Left + FPadLeft, aRect.Top + FPadTop,
   aRect.Right - FPadRight, aRect.Bottom - FPadBottom);

If FIsRow Then
   Begin
   LFixedW    := 0;
   LFlexSum   := 0;
   LFlowCount := 0;
   For I := 0 To FChildren.Count - 1 Do
      Begin
      LChild := FChildren[I];
      If (Not LChild.IsVisible(aCtx)) Or LChild.IsAbsolute Then
         Continue;
      Inc(LFlowCount);
      If LChild.PropWidth > 0 Then
         LFixedW := LFixedW + LChild.PropWidth + LChild.MarginLeft + LChild.MarginRight
      Else If LChild.PropWidthPct > 0 Then
         LFixedW := LFixedW + (LInner.Width * LChild.PropWidthPct / 100.0) + LChild.MarginLeft + LChild.MarginRight
      Else
         LFlexSum := LFlexSum + Max(1.0, LChild.PropFlex);
      End;

   LX := LInner.Left;
   LVisCount := 0;
   For I := 0 To FChildren.Count - 1 Do
      Begin
      LChild := FChildren[I];
      If Not LChild.IsVisible(aCtx) Then
         Continue;
      If LChild.IsAbsolute Then
         Begin
         LSz := LChild.Measure(LInner.Width, aCtx);
         LChild.Render(aCanvas, TRectF.Create(aRect.Left + LChild.AbsX, aRect.Top + LChild.AbsY,
            aRect.Left + LChild.AbsX + LSz.Width, aRect.Top + LChild.AbsY + LSz.Height), aCtx);
         Continue;
         End;
      If LVisCount > 0 Then
         LX := LX + FGap;
      If LChild.PropWidth > 0 Then
         LChildW := LChild.PropWidth
      Else If LChild.PropWidthPct > 0 Then
         LChildW := LInner.Width * (LChild.PropWidthPct / 100.0)
      Else
         LChildW := Max(4.0, (LInner.Width - LFixedW - Max(0, LFlowCount - 1) * FGap) *
            (Max(1.0, LChild.PropFlex) / Max(1.0, LFlexSum)));
      LSz := LChild.Measure(LChildW, aCtx);
      LChildR := TRectF.Create(LX + LChild.MarginLeft, LInner.Top + LChild.MarginTop,
         LX + LChild.MarginLeft + LChildW, LInner.Top + LChild.MarginTop + LSz.Height);
      LChild.Render(aCanvas, LChildR, aCtx);
      LX := LX + LChild.MarginLeft + LChildW + LChild.MarginRight;
      Inc(LVisCount);
      End;
   End
Else
   Begin
   LY := LInner.Top;
   LVisCount := 0;
   For I := 0 To FChildren.Count - 1 Do
      Begin
      LChild := FChildren[I];
      If Not LChild.IsVisible(aCtx) Then
         Continue;
      If LChild.IsAbsolute Then
         Begin
         LSz := LChild.Measure(LInner.Width, aCtx);
         LChild.Render(aCanvas, TRectF.Create(aRect.Left + LChild.AbsX, aRect.Top + LChild.AbsY,
            aRect.Left + LChild.AbsX + LSz.Width, aRect.Top + LChild.AbsY + LSz.Height), aCtx);
         Continue;
         End;
      If LVisCount > 0 Then
         LY := LY + FGap;
      LChildW := Max(4.0, LInner.Width - LChild.MarginLeft - LChild.MarginRight);
      LSz := LChild.Measure(LChildW, aCtx);
      LChildR := TRectF.Create(LInner.Left + LChild.MarginLeft, LY + LChild.MarginTop,
         LInner.Left + LChild.MarginLeft + LSz.Width, LY + LChild.MarginTop + LSz.Height);
      LChild.Render(aCanvas, LChildR, aCtx);
      LY := LY + LChild.MarginTop + LSz.Height + LChild.MarginBottom;
      Inc(LVisCount);
      End;
   End;
DrawLinkAnnotation(aCanvas, aRect, aCtx);
End;

Function TNeoReportContainer.Gap(Const aPt : Single) : TNeoReportContainer;
Begin FGap := Max(0.0, aPt); Result := Self; End;

Function TNeoReportContainer.Add(Const aElement : TNeoReportElement) : TNeoReportElement;
Begin
FChildren.Add(aElement);
Result := aElement;
End;

Function TNeoReportContainer.AddText(Const aText : String) : TNeoReportTextElement;
Begin
Result := TNeoReportTextElement.Create;
Result.Text(aText);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddField(Const aFieldName : String) : TNeoReportTextElement;
Begin
Result := TNeoReportTextElement.Create;
Result.DataField(aFieldName);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddKeyValue(Const aLabel, aValue : String; Const aStacked : Boolean) : TNeoReportTextElement;
Begin
Result := TNeoReportTextElement.Create;
Result.KeyValue(aLabel, aValue, aStacked);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddBadge(Const aText : String; Const aBgColor,
   aTextColor : TAlphaColor) : TNeoReportTextElement;
Begin
Result := TNeoReportTextElement.Create;
Result.Text(aText).AsBadge(aBgColor, aTextColor);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddRichText : TNeoReportRichTextElement;
Begin
Result := TNeoReportRichTextElement.Create;
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddLine(Const aColor : TAlphaColor; Const aWidth : Single) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskLine);
Result.Stroke(aColor, aWidth);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddDivider(Const aColor : TAlphaColor; Const aThickness : Single) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskDivider);
Result.Stroke(aColor, aThickness);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddRect(Const aW, aH : Single) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskRect);
Result.Size(aW, aH);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddRoundRect(Const aW, aH, aRadius : Single) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskRoundRect);
Result.Size(aW, aH).Radius(aRadius);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddCircle(Const aDiameter : Single) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskCircle);
Result.Size(aDiameter, aDiameter);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddOval(Const aW, aH : Single) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskOval);
Result.Size(aW, aH);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddArc(Const aSize, aStartDeg, aSweepDeg : Single) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskArc);
Result.Size(aSize, aSize);
Result.Angles(aStartDeg, aSweepDeg);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddPieSlice(Const aSize, aStartDeg, aSweepDeg : Single) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskPieSlice);
Result.Size(aSize, aSize);
Result.Angles(aStartDeg, aSweepDeg);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddPolygon(Const aSize : Single; Const aSides : Integer) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskPolygon);
Result.Size(aSize, aSize);
Result.Sides(aSides);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddStar(Const aSize : Single; Const aPoints : Integer) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskStar);
Result.Size(aSize, aSize);
Result.Sides(aPoints);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddPath(Const aSvgPath : String; Const aW, aH : Single) : TNeoReportShapeElement;
Begin
Result := TNeoReportShapeElement.CreateKind(rskPath);
Result.SvgPath(aSvgPath).Size(aW, aH);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddImage : TNeoReportImageElement;
Begin
Result := TNeoReportImageElement.Create;
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddIcon(Const aIconName : String; Const aSize : Single;
   Const aColor : TAlphaColor) : TNeoReportIconElement;
Begin
Result := TNeoReportIconElement.Create;
Result.IconName(aIconName).Color(aColor).Size(aSize, aSize);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddSvg : TNeoReportSvgElement;
Begin
Result := TNeoReportSvgElement.Create;
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddQRCode(Const aPayload : String; Const aSize : Single) : TNeoReportQRCodeElement;
Begin
Result := TNeoReportQRCodeElement.Create;
Result.Payload(aPayload).Size(aSize, aSize);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddBarcode(Const aData : String; Const aW, aH : Single) : TNeoReportBarcodeElement;
Begin
Result := TNeoReportBarcodeElement.Create;
Result.Data(aData).Size(aW, aH);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddCheckBox(Const aCaption : String; Const aChecked : Boolean) : TNeoReportCheckBoxElement;
Begin
Result := TNeoReportCheckBoxElement.Create;
Result.Caption(aCaption).Checked(aChecked);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddProgressBar(Const aPercent, aHeight : Single) : TNeoReportProgressBarElement;
Begin
Result := TNeoReportProgressBarElement.Create;
Result.Value(aPercent).Height(aHeight);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddSignature(Const aName, aRole : String) : TNeoReportSignatureElement;
Begin
Result := TNeoReportSignatureElement.Create;
Result.Signer(aName, aRole);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddCustomDraw(Const aHeight : Single;
   Const aProc : TNeoReportDrawProc) : TNeoReportCustomDrawElement;
Begin
Result := TNeoReportCustomDrawElement.Create;
Result.OnDraw(aProc).Height(aHeight);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddSpacer(Const aHeight : Single) : TNeoReportSpacerElement;
Begin
Result := TNeoReportSpacerElement.CreateSize(aHeight);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddRow(Const aGap : Single) : TNeoReportContainer;
Begin
Result := TNeoReportContainer.CreateLayout(True);
Result.Gap(aGap);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddColumn(Const aGap : Single) : TNeoReportContainer;
Begin
Result := TNeoReportContainer.CreateLayout(False);
Result.Gap(aGap);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddBox(Const aPadding : Single) : TNeoReportContainer;
Begin
Result := TNeoReportContainer.CreateLayout(False);
Result.Padding(aPadding);
FChildren.Add(Result);
End;

Function TNeoReportContainer.AddTable : TNeoReportTableElement;
Begin
Result := TNeoReportTableElement.Create;
FChildren.Add(Result);
End;

End.
