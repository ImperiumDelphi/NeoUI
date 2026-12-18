(*******************************************************************************
  NeoUI.PdfViewer.Windows - Provedor Nativo Windows (PDFium dinâmico + Fallback)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Carrega dinamicamente pdfium.dll quando disponível ao lado do executável ou
  no PATH (renderização nativa de alta velocidade com suporte a senha, rotação
  e qualquer DPI). Caso pdfium.dll não esteja presente, mantém abertura e
  pré-visualização segura sem impedir o início da aplicação.
*******************************************************************************)
Unit NeoUI.PdfViewer.Windows;

Interface

{$IFDEF MSWINDOWS}

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Math,
   System.SyncObjs,
   System.Skia,
   Winapi.Windows,
   NeoUI.Interfaces,
   NeoUI.PdfViewer.Provider;

Type
   TNeoPdfWindowsProvider = Class(TNeoPdfProvider)
   Private
      FDocHandle  : Pointer;
      FLock       : TCriticalSection;
      FUsingPdfium: Boolean;
      FFallback   : TNeoPdfFakeProvider;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function  OpenFile(Const aFilePath : String; Const aPassword : String = '') : Boolean; Override;
      Procedure Close; Override;
      Function  GetPageInfo(Const aPageIndex : Integer) : TNeoPdfPageInfo; Override;
      Function  RenderPage(Const aPageIndex, aPixelWidth, aPixelHeight : Integer;
         Const aRotationDeg : Integer = 0) : ISkImage; Override;
   End;

{$ENDIF}

Implementation

{$IFDEF MSWINDOWS}

Uses
   System.IOUtils;

Type
   TFPDF_InitLibrary       = Procedure; Cdecl;
   TFPDF_DestroyLibrary    = Procedure; Cdecl;
   TFPDF_LoadDocument      = Function(file_path : PAnsiChar; password : PAnsiChar) : Pointer; Cdecl;
   TFPDF_CloseDocument     = Procedure(document : Pointer); Cdecl;
   TFPDF_GetLastError      = Function : Cardinal; Cdecl;
   TFPDF_GetPageCount      = Function(document : Pointer) : Integer; Cdecl;
   TFPDF_LoadPage          = Function(document : Pointer; page_index : Integer) : Pointer; Cdecl;
   TFPDF_ClosePage         = Procedure(page : Pointer); Cdecl;
   TFPDF_GetPageWidth      = Function(page : Pointer) : Double; Cdecl;
   TFPDF_GetPageHeight     = Function(page : Pointer) : Double; Cdecl;
   TFPDFBitmap_Create      = Function(width, height, alpha : Integer) : Pointer; Cdecl;
   TFPDFBitmap_FillRect    = Procedure(bitmap : Pointer; left, top, width, height : Integer; color : Cardinal); Cdecl;
   TFPDFBitmap_GetBuffer   = Function(bitmap : Pointer) : Pointer; Cdecl;
   TFPDFBitmap_GetStride   = Function(bitmap : Pointer) : Integer; Cdecl;
   TFPDFBitmap_Destroy     = Procedure(bitmap : Pointer); Cdecl;
   TFPDF_RenderPageBitmap  = Procedure(bitmap, page : Pointer; start_x, start_y, size_x, size_y,
      rotate, flags : Integer); Cdecl;

Const
   FPDF_ERR_PASSWORD = 4;
   FPDF_ANNOT        = $01;

Var
   GPdfiumLib            : HMODULE = 0;
   GPdfiumChecked        : Boolean = False;
   GPdfiumInit           : TFPDF_InitLibrary = Nil;
   GPdfiumDestroy        : TFPDF_DestroyLibrary = Nil;
   GPdfiumLoadDocument   : TFPDF_LoadDocument = Nil;
   GPdfiumCloseDocument  : TFPDF_CloseDocument = Nil;
   GPdfiumGetLastError   : TFPDF_GetLastError = Nil;
   GPdfiumGetPageCount   : TFPDF_GetPageCount = Nil;
   GPdfiumLoadPage       : TFPDF_LoadPage = Nil;
   GPdfiumClosePage      : TFPDF_ClosePage = Nil;
   GPdfiumGetPageWidth   : TFPDF_GetPageWidth = Nil;
   GPdfiumGetPageHeight  : TFPDF_GetPageHeight = Nil;
   GPdfiumBitmapCreate   : TFPDFBitmap_Create = Nil;
   GPdfiumBitmapFillRect : TFPDFBitmap_FillRect = Nil;
   GPdfiumBitmapBuffer   : TFPDFBitmap_GetBuffer = Nil;
   GPdfiumBitmapStride   : TFPDFBitmap_GetStride = Nil;
   GPdfiumBitmapDestroy  : TFPDFBitmap_Destroy = Nil;
   GPdfiumRenderBitmap   : TFPDF_RenderPageBitmap = Nil;

Function EnsurePdfiumLoaded : Boolean;
Var
   LPath : String;
Begin
If GPdfiumChecked Then
   Exit(Assigned(GPdfiumLoadDocument));
GPdfiumChecked := True;

LPath := TPath.Combine(ExtractFilePath(ParamStr(0)), 'pdfium.dll');
If TFile.Exists(LPath) Then
   GPdfiumLib := LoadLibrary(PChar(LPath));
If GPdfiumLib = 0 Then
   GPdfiumLib := LoadLibrary('pdfium.dll');

If GPdfiumLib <> 0 Then
   Begin
   @GPdfiumInit           := GetProcAddress(GPdfiumLib, 'FPDF_InitLibrary');
   @GPdfiumDestroy        := GetProcAddress(GPdfiumLib, 'FPDF_DestroyLibrary');
   @GPdfiumLoadDocument   := GetProcAddress(GPdfiumLib, 'FPDF_LoadDocument');
   @GPdfiumCloseDocument  := GetProcAddress(GPdfiumLib, 'FPDF_CloseDocument');
   @GPdfiumGetLastError   := GetProcAddress(GPdfiumLib, 'FPDF_GetLastError');
   @GPdfiumGetPageCount   := GetProcAddress(GPdfiumLib, 'FPDF_GetPageCount');
   @GPdfiumLoadPage       := GetProcAddress(GPdfiumLib, 'FPDF_LoadPage');
   @GPdfiumClosePage      := GetProcAddress(GPdfiumLib, 'FPDF_ClosePage');
   @GPdfiumGetPageWidth   := GetProcAddress(GPdfiumLib, 'FPDF_GetPageWidth');
   @GPdfiumGetPageHeight  := GetProcAddress(GPdfiumLib, 'FPDF_GetPageHeight');
   @GPdfiumBitmapCreate   := GetProcAddress(GPdfiumLib, 'FPDFBitmap_Create');
   @GPdfiumBitmapFillRect := GetProcAddress(GPdfiumLib, 'FPDFBitmap_FillRect');
   @GPdfiumBitmapBuffer   := GetProcAddress(GPdfiumLib, 'FPDFBitmap_GetBuffer');
   @GPdfiumBitmapStride   := GetProcAddress(GPdfiumLib, 'FPDFBitmap_GetStride');
   @GPdfiumBitmapDestroy  := GetProcAddress(GPdfiumLib, 'FPDFBitmap_Destroy');
   @GPdfiumRenderBitmap   := GetProcAddress(GPdfiumLib, 'FPDF_RenderPageBitmap');
   If Assigned(GPdfiumInit) And Assigned(GPdfiumLoadDocument) And Assigned(GPdfiumRenderBitmap) Then
      GPdfiumInit
   Else
      Begin
      FreeLibrary(GPdfiumLib);
      GPdfiumLib          := 0;
      GPdfiumLoadDocument := Nil;
      End;
   End;
Result := Assigned(GPdfiumLoadDocument);
End;

{ TNeoPdfWindowsProvider }

Constructor TNeoPdfWindowsProvider.Create;
Begin
Inherited Create;
FLock     := TCriticalSection.Create;
FFallback := TNeoPdfFakeProvider.Create;
End;

Destructor TNeoPdfWindowsProvider.Destroy;
Begin
Close;
FFallback.Free;
FLock.Free;
Inherited Destroy;
End;

Function TNeoPdfWindowsProvider.OpenFile(Const aFilePath : String; Const aPassword : String) : Boolean;
Var
   LPathUtf8 : UTF8String;
   LPwdUtf8  : UTF8String;
   LPwdPtr   : PAnsiChar;
   LErr      : Cardinal;
Begin
Close;
If Not TFile.Exists(aFilePath) Then
   Begin
   FLastError := 'Arquivo PDF não encontrado: ' + aFilePath;
   Exit(False);
   End;

If EnsurePdfiumLoaded Then
   Begin
   FLock.Enter;
   Try
      LPathUtf8 := UTF8String(aFilePath);
      If aPassword <> '' Then
         Begin
         LPwdUtf8 := UTF8String(aPassword);
         LPwdPtr  := PAnsiChar(LPwdUtf8);
         End
      Else
         LPwdPtr := Nil;

      FDocHandle := GPdfiumLoadDocument(PAnsiChar(LPathUtf8), LPwdPtr);
      If FDocHandle = Nil Then
         Begin
         If Assigned(GPdfiumGetLastError) Then
            LErr := GPdfiumGetLastError
         Else
            LErr := 0;
         If LErr = FPDF_ERR_PASSWORD Then
            Begin
            FNeedsPassword := True;
            FLastError     := 'PDF protegido por senha.';
            End
         Else
            FLastError := 'Não foi possível abrir o PDF (código ' + IntToStr(LErr) + ').';
         Exit(False);
         End;

      FUsingPdfium := True;
      FPageCount   := GPdfiumGetPageCount(FDocHandle);
      FSourcePath  := aFilePath;
      FIsOpen      := True;
      FLastError   := '';
      Exit(True);
   Finally
      FLock.Leave;
      End;
   End;

{ Fallback seguro quando pdfium.dll não estiver instalada }
FUsingPdfium := False;
Result := FFallback.OpenFile(aFilePath, aPassword);
If Result Then
   Begin
   FPageCount  := FFallback.PageCount;
   FSourcePath := aFilePath;
   FIsOpen     := True;
   FLastError  := '';
   End
Else
   Begin
   FNeedsPassword := FFallback.NeedsPassword;
   FLastError     := FFallback.LastError;
   End;
End;

Procedure TNeoPdfWindowsProvider.Close;
Begin
FLock.Enter;
Try
   If (FDocHandle <> Nil) And Assigned(GPdfiumCloseDocument) Then
      GPdfiumCloseDocument(FDocHandle);
   FDocHandle   := Nil;
   FUsingPdfium := False;
   If FFallback <> Nil Then
      FFallback.Close;
Finally
   FLock.Leave;
   End;
Inherited Close;
End;

Function TNeoPdfWindowsProvider.GetPageInfo(Const aPageIndex : Integer) : TNeoPdfPageInfo;
Var
   LPage : Pointer;
Begin
Result.WidthPt  := 595.28;
Result.HeightPt := 841.89;
Result.Rotation := 0;
If (Not FIsOpen) Or (aPageIndex < 0) Or (aPageIndex >= FPageCount) Then
   Exit;

If Not FUsingPdfium Then
   Exit(FFallback.GetPageInfo(aPageIndex));

FLock.Enter;
Try
   LPage := GPdfiumLoadPage(FDocHandle, aPageIndex);
   If LPage <> Nil Then
      Try
         Result.WidthPt  := Max(72.0, GPdfiumGetPageWidth(LPage));
         Result.HeightPt := Max(72.0, GPdfiumGetPageHeight(LPage));
      Finally
         GPdfiumClosePage(LPage);
         End;
Finally
   FLock.Leave;
   End;
End;

Function TNeoPdfWindowsProvider.RenderPage(Const aPageIndex, aPixelWidth, aPixelHeight : Integer;
   Const aRotationDeg : Integer) : ISkImage;
Var
   LPage   : Pointer;
   LBitmap : Pointer;
   LBuf    : Pointer;
   LStride : Integer;
   LW, LH  : Integer;
   LRotIdx : Integer;
   LInfo   : TSkImageInfo;
Begin
Result := Nil;
If (Not FIsOpen) Or (aPageIndex < 0) Or (aPageIndex >= FPageCount) Then
   Exit;

If Not FUsingPdfium Then
   Exit(FFallback.RenderPage(aPageIndex, aPixelWidth, aPixelHeight, aRotationDeg));

LW := Max(32, aPixelWidth);
LH := Max(32, aPixelHeight);
LRotIdx := ((aRotationDeg Div 90) Mod 4 + 4) Mod 4;

FLock.Enter;
Try
   LPage := GPdfiumLoadPage(FDocHandle, aPageIndex);
   If LPage = Nil Then
      Exit;
   Try
      LBitmap := GPdfiumBitmapCreate(LW, LH, 1);
      If LBitmap = Nil Then
         Exit;
      Try
         GPdfiumBitmapFillRect(LBitmap, 0, 0, LW, LH, $FFFFFFFF);
         GPdfiumRenderBitmap(LBitmap, LPage, 0, 0, LW, LH, LRotIdx, FPDF_ANNOT);
         LBuf    := GPdfiumBitmapBuffer(LBitmap);
         LStride := GPdfiumBitmapStride(LBitmap);
         If (LBuf <> Nil) And (LStride > 0) Then
            Begin
            LInfo := TSkImageInfo.Create(LW, LH, TSkColorType.BGRA8888, TSkAlphaType.Premul);
            Result := TSkImage.MakeRasterCopy(LInfo, LBuf, LStride);
            End;
      Finally
         GPdfiumBitmapDestroy(LBitmap);
         End;
   Finally
      GPdfiumClosePage(LPage);
      End;
Finally
   FLock.Leave;
   End;
End;

Initialization
   RegisterNeoPdfProvider(TNeoPdfWindowsProvider, 100);

Finalization
   If Assigned(GPdfiumDestroy) And (GPdfiumLib <> 0) Then
      GPdfiumDestroy;
   If GPdfiumLib <> 0 Then
      FreeLibrary(GPdfiumLib);

{$ENDIF}

End.
