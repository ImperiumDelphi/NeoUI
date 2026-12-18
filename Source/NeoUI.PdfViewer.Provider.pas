(*******************************************************************************
  NeoUI.PdfViewer.Provider - Contrato Multiplataforma de Decodificação PDF
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Abstrai os decodificadores nativos do SO (Windows PDFium/Fallback, Android
  PdfRenderer, iOS/macOS CoreGraphics) e inclui TNeoPdfFakeProvider para
  testes unitários headless e fallback seguro.
*******************************************************************************)
Unit NeoUI.PdfViewer.Provider;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Math,
   System.Skia,
   NeoUI.Interfaces;

Type
   TNeoPdfProvider = Class Abstract
   Protected
      FIsOpen        : Boolean;
      FNeedsPassword : Boolean;
      FPageCount     : Integer;
      FLastError     : String;
      FSourcePath    : String;
      FTempFile      : String;
      Procedure CleanupTempFile;
      Function  WriteBytesToTempFile(Const aBytes : TBytes) : String;
   Public
      Constructor Create; Virtual;
      Destructor  Destroy; Override;

      Function  OpenFile(Const aFilePath : String; Const aPassword : String = '') : Boolean; Virtual; Abstract;
      Function  OpenBytes(Const aBytes : TBytes; Const aPassword : String = '') : Boolean; Virtual;
      Procedure Close; Virtual;
      Function  GetPageInfo(Const aPageIndex : Integer) : TNeoPdfPageInfo; Virtual; Abstract;
      Function  RenderPage(Const aPageIndex, aPixelWidth, aPixelHeight : Integer;
         Const aRotationDeg : Integer = 0) : ISkImage; Virtual; Abstract;

      Property IsOpen        : Boolean Read FIsOpen;
      Property NeedsPassword : Boolean Read FNeedsPassword;
      Property PageCount     : Integer Read FPageCount;
      Property LastError     : String  Read FLastError;
      Property SourcePath    : String  Read FSourcePath;
   End;

   TNeoPdfProviderClass = Class Of TNeoPdfProvider;

   { Provedor Fake / Headless para testes unitários e fallback }
   TNeoPdfFakeProvider = Class(TNeoPdfProvider)
   Private
      FExpectedPassword : String;
   Public
      Constructor Create; Override;
      Function  OpenFile(Const aFilePath : String; Const aPassword : String = '') : Boolean; Override;
      Function  OpenBytes(Const aBytes : TBytes; Const aPassword : String = '') : Boolean; Override;
      Function  GetPageInfo(Const aPageIndex : Integer) : TNeoPdfPageInfo; Override;
      Function  RenderPage(Const aPageIndex, aPixelWidth, aPixelHeight : Integer;
         Const aRotationDeg : Integer = 0) : ISkImage; Override;
      Property  ExpectedPassword : String Read FExpectedPassword Write FExpectedPassword;
   End;

Procedure RegisterNeoPdfProvider(Const aProviderClass : TNeoPdfProviderClass; Const aPriority : Integer = 0);
Function  CreateNeoPdfProvider : TNeoPdfProvider;

Implementation

Uses
   System.IOUtils;

Var
   GPdfProviderClass    : TNeoPdfProviderClass = Nil;
   GPdfProviderPriority : Integer = Low(Integer);

Procedure RegisterNeoPdfProvider(Const aProviderClass : TNeoPdfProviderClass; Const aPriority : Integer);
Begin
If (aProviderClass <> Nil) And ((GPdfProviderClass = Nil) Or (aPriority >= GPdfProviderPriority)) Then
   Begin
   GPdfProviderClass    := aProviderClass;
   GPdfProviderPriority := aPriority;
   End;
End;

Function CreateNeoPdfProvider : TNeoPdfProvider;
Begin
If GPdfProviderClass <> Nil Then
   Result := GPdfProviderClass.Create
Else
   Result := TNeoPdfFakeProvider.Create;
End;

{ TNeoPdfProvider }

Constructor TNeoPdfProvider.Create;
Begin
Inherited Create;
End;

Destructor TNeoPdfProvider.Destroy;
Begin
Close;
CleanupTempFile;
Inherited Destroy;
End;

Procedure TNeoPdfProvider.CleanupTempFile;
Begin
If (FTempFile <> '') And TFile.Exists(FTempFile) Then
   Begin
   Try
      TFile.Delete(FTempFile);
   Except
      End;
   End;
FTempFile := '';
End;

Function TNeoPdfProvider.WriteBytesToTempFile(Const aBytes : TBytes) : String;
Begin
CleanupTempFile;
FTempFile := TPath.Combine(TPath.GetTempPath, 'neoui_pdf_' + FormatDateTime('yyyymmddhhnnsszzz', Now) + '_' +
   IntToStr(Random(99999)) + '.pdf');
TFile.WriteAllBytes(FTempFile, aBytes);
Result := FTempFile;
End;

Function TNeoPdfProvider.OpenBytes(Const aBytes : TBytes; Const aPassword : String) : Boolean;
Var
   LPath : String;
Begin
If Length(aBytes) = 0 Then
   Begin
   FLastError := 'Buffer PDF vazio.';
   Exit(False);
   End;
LPath := WriteBytesToTempFile(aBytes);
Result := OpenFile(LPath, aPassword);
End;

Procedure TNeoPdfProvider.Close;
Begin
FIsOpen        := False;
FNeedsPassword := False;
FPageCount     := 0;
FSourcePath    := '';
End;

{ TNeoPdfFakeProvider }

Constructor TNeoPdfFakeProvider.Create;
Begin
Inherited Create;
FExpectedPassword := '';
End;

Function TNeoPdfFakeProvider.OpenFile(Const aFilePath : String; Const aPassword : String) : Boolean;
Var
   LBytes : TBytes;
Begin
Close;
If Not TFile.Exists(aFilePath) Then
   Begin
   FLastError := 'Arquivo PDF não encontrado: ' + aFilePath;
   Exit(False);
   End;
LBytes := TFile.ReadAllBytes(aFilePath);
Result := OpenBytes(LBytes, aPassword);
If Result Then
   FSourcePath := aFilePath;
End;

Function TNeoPdfFakeProvider.OpenBytes(Const aBytes : TBytes; Const aPassword : String) : Boolean;
Var
   LSig   : String;
   LPages : Integer;
   LText  : String;
   LPos   : Integer;
Begin
Close;
If Length(aBytes) < 5 Then
   Begin
   FLastError := 'Arquivo PDF inválido.';
   Exit(False);
   End;
LSig := Chr(aBytes[0]) + Chr(aBytes[1]) + Chr(aBytes[2]) + Chr(aBytes[3]) + Chr(aBytes[4]);
If LSig <> '%PDF-' Then
   Begin
   FLastError := 'Cabeçalho %PDF- ausente.';
   Exit(False);
   End;
If (FExpectedPassword <> '') And (aPassword <> FExpectedPassword) Then
   Begin
   FNeedsPassword := True;
   FLastError     := 'PDF protegido por senha.';
   Exit(False);
   End;

LText  := TEncoding.ANSI.GetString(aBytes);
LPages := 0;
LPos   := 1;
While True Do
   Begin
   LPos := Pos('/Type /Page', LText, LPos);
   If LPos = 0 Then
      Break;
   If (LPos + 11 > Length(LText)) Or (LText[LPos + 11] <> 's') Then
      Inc(LPages);
   Inc(LPos, 11);
   End;
If LPages <= 0 Then
   LPages := 1;

FPageCount := LPages;
FIsOpen    := True;
FLastError := '';
Result     := True;
End;

Function TNeoPdfFakeProvider.GetPageInfo(Const aPageIndex : Integer) : TNeoPdfPageInfo;
Begin
Result.WidthPt  := 595.28;
Result.HeightPt := 841.89;
Result.Rotation := 0;
End;

Function TNeoPdfFakeProvider.RenderPage(Const aPageIndex, aPixelWidth, aPixelHeight : Integer;
   Const aRotationDeg : Integer) : ISkImage;
Var
   LSurf   : ISkSurface;
   LCanvas : ISkCanvas;
   LPaint  : ISkPaint;
   LFont   : ISkFont;
   LTxt    : String;
   LW, LH  : Integer;
Begin
Result := Nil;
If (Not FIsOpen) Or (aPageIndex < 0) Or (aPageIndex >= FPageCount) Then
   Exit;
LW := Max(32, aPixelWidth);
LH := Max(32, aPixelHeight);
LSurf := TSkSurface.MakeRaster(LW, LH);
If LSurf = Nil Then
   Exit;
LCanvas := LSurf.Canvas;
LCanvas.Clear(TAlphaColors.White);

LPaint := TSkPaint.Create;
LPaint.AntiAlias := True;
LPaint.Color     := $FF1E3A5F;
LCanvas.DrawRect(TRectF.Create(0, 0, LW, Max(4, LH * 0.015)), LPaint);

LFont := TSkFont.Create(TSkTypeface.MakeDefault, Max(12, LW * 0.04));
LTxt  := Format('PDF Página %d de %d', [aPageIndex + 1, FPageCount]);
LCanvas.DrawSimpleText(LTxt, LW * 0.08, LH * 0.12, LFont, LPaint);

Result := LSurf.MakeImageSnapshot;
End;

Initialization
   RegisterNeoPdfProvider(TNeoPdfFakeProvider, -100);

End.
