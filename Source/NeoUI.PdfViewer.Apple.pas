(*******************************************************************************
  NeoUI.PdfViewer.Apple - Provedor Nativo iOS e macOS (CoreGraphics CGPDFDocument)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Usa CGPDFDocument / CGPDFPage nativamente (zero bibliotecas externas), com
  suporte a PDF protegido por senha (CGPDFDocumentUnlockWithPassword) e
  renderização RGBA8888 direta para ISkImage.
*******************************************************************************)
Unit NeoUI.PdfViewer.Apple;

Interface

{$IF Defined(IOS) Or Defined(MACOS)}

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Math,
   System.SyncObjs,
   System.Skia,
   Macapi.CoreFoundation,
   Macapi.Helpers,
   {$IFDEF IOS}
   iOSapi.Foundation,
   iOSapi.CoreGraphics,
   {$ELSE}
   Macapi.Foundation,
   Macapi.CoreGraphics,
   {$ENDIF}
   NeoUI.Interfaces,
   NeoUI.PdfViewer.Provider;

Type
   TNeoPdfAppleProvider = Class(TNeoPdfProvider)
   Private
      FDocRef : CGPDFDocumentRef;
      FLock   : TCriticalSection;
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

{$IF Defined(IOS) Or Defined(MACOS)}

Uses
   System.IOUtils;

{ TNeoPdfAppleProvider }

Constructor TNeoPdfAppleProvider.Create;
Begin
Inherited Create;
FLock := TCriticalSection.Create;
End;

Destructor TNeoPdfAppleProvider.Destroy;
Begin
Close;
FLock.Free;
Inherited Destroy;
End;

Function TNeoPdfAppleProvider.OpenFile(Const aFilePath : String; Const aPassword : String) : Boolean;
Var
   LUrl     : NSURL;
   LPwdUtf8 : UTF8String;
Begin
Close;
If Not TFile.Exists(aFilePath) Then
   Begin
   FLastError := 'Arquivo PDF não encontrado: ' + aFilePath;
   Exit(False);
   End;

FLock.Enter;
Try
   LUrl := TNSURL.Wrap(TNSURL.OCClass.fileURLWithPath(StrToNSStr(aFilePath)));
   If LUrl = Nil Then
      Exit(False);
   FDocRef := CGPDFDocumentCreateWithURL(CFURLRef(NSObjectToID(LUrl)));
   If FDocRef = Nil Then
      Begin
      FLastError := 'Não foi possível abrir o arquivo PDF.';
      Exit(False);
      End;

   If CGPDFDocumentIsEncrypted(FDocRef) <> 0 Then
      Begin
      LPwdUtf8 := UTF8String(aPassword);
      If CGPDFDocumentUnlockWithPassword(FDocRef, PAnsiChar(LPwdUtf8)) = 0 Then
         Begin
         FNeedsPassword := True;
         FLastError     := 'PDF protegido por senha.';
         CGPDFDocumentRelease(FDocRef);
         FDocRef := Nil;
         Exit(False);
         End;
      End;

   FPageCount  := Integer(CGPDFDocumentGetNumberOfPages(FDocRef));
   FSourcePath := aFilePath;
   FIsOpen     := True;
   FLastError  := '';
   Result      := True;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoPdfAppleProvider.Close;
Begin
FLock.Enter;
Try
   If FDocRef <> Nil Then
      Begin
      CGPDFDocumentRelease(FDocRef);
      FDocRef := Nil;
      End;
Finally
   FLock.Leave;
   End;
Inherited Close;
End;

Function TNeoPdfAppleProvider.GetPageInfo(Const aPageIndex : Integer) : TNeoPdfPageInfo;
Var
   LPage : CGPDFPageRef;
   LBox  : CGRect;
Begin
Result.WidthPt  := 595.28;
Result.HeightPt := 841.89;
Result.Rotation := 0;
If (Not FIsOpen) Or (FDocRef = Nil) Or (aPageIndex < 0) Or (aPageIndex >= FPageCount) Then
   Exit;

FLock.Enter;
Try
   LPage := CGPDFDocumentGetPage(FDocRef, aPageIndex + 1); { 1-based no CoreGraphics }
   If LPage <> Nil Then
      Begin
      LBox := CGPDFPageGetBoxRect(LPage, kCGPDFMediaBox);
      Result.WidthPt  := Max(72.0, LBox.size.width);
      Result.HeightPt := Max(72.0, LBox.size.height);
      Result.Rotation := CGPDFPageGetRotationAngle(LPage);
      End;
Finally
   FLock.Leave;
   End;
End;

Function TNeoPdfAppleProvider.RenderPage(Const aPageIndex, aPixelWidth, aPixelHeight : Integer;
   Const aRotationDeg : Integer) : ISkImage;
Var
   LPage    : CGPDFPageRef;
   LBox     : CGRect;
   LW, LH   : Integer;
   LStride  : Integer;
   LPixels  : TBytes;
   LCSpace  : CGColorSpaceRef;
   LCtx     : CGContextRef;
   LInfo    : TSkImageInfo;
Begin
Result := Nil;
If (Not FIsOpen) Or (FDocRef = Nil) Or (aPageIndex < 0) Or (aPageIndex >= FPageCount) Then
   Exit;

LW := Max(32, aPixelWidth);
LH := Max(32, aPixelHeight);
LStride := LW * 4;
SetLength(LPixels, LStride * LH);

FLock.Enter;
Try
   LPage := CGPDFDocumentGetPage(FDocRef, aPageIndex + 1);
   If LPage = Nil Then
      Exit;
   LBox := CGPDFPageGetBoxRect(LPage, kCGPDFMediaBox);
   LCSpace := CGColorSpaceCreateDeviceRGB;
   Try
      LCtx := CGBitmapContextCreate(@LPixels[0], LW, LH, 8, LStride, LCSpace,
         kCGImageAlphaPremultipliedLast Or kCGBitmapByteOrder32Big);
      If LCtx = Nil Then
         Exit;
      Try
         CGContextSetRGBFillColor(LCtx, 1, 1, 1, 1);
         CGContextFillRect(LCtx, CGRectMake(0, 0, LW, LH));
         CGContextScaleCTM(LCtx, LW / Max(1.0, LBox.size.width), LH / Max(1.0, LBox.size.height));
         CGContextDrawPDFPage(LCtx, LPage);
      Finally
         CGContextRelease(LCtx);
         End;
   Finally
      CGColorSpaceRelease(LCSpace);
      End;
   LInfo := TSkImageInfo.Create(LW, LH, TSkColorType.RGBA8888, TSkAlphaType.Premul);
   Result := TSkImage.MakeRasterCopy(LInfo, @LPixels[0], LStride);
Finally
   FLock.Leave;
   End;
End;

Initialization
   RegisterNeoPdfProvider(TNeoPdfAppleProvider, 100);

{$ENDIF}

End.
