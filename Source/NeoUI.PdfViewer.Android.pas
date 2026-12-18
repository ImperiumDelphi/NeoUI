(*******************************************************************************
  NeoUI.PdfViewer.Android - Provedor Nativo Android (PdfRenderer via JNI)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Usa android.graphics.pdf.PdfRenderer diretamente via JNI (nativo API 21+,
  zero bibliotecas externas), renderizando cada página para JBitmap -> ISkImage.
*******************************************************************************)
Unit NeoUI.PdfViewer.Android;

Interface

{$IFDEF ANDROID}

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Math,
   System.SyncObjs,
   System.Skia,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Os,
   Androidapi.Helpers,
   NeoUI.Interfaces,
   NeoUI.PdfViewer.Provider;

Type
   TNeoPdfAndroidProvider = Class(TNeoPdfProvider)
   Private
      FFileDesc : JParcelFileDescriptor;
      FRenderer : JPdfRenderer;
      FLock     : TCriticalSection;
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

{$IFDEF ANDROID}

Uses
   System.IOUtils;

{ TNeoPdfAndroidProvider }

Constructor TNeoPdfAndroidProvider.Create;
Begin
Inherited Create;
FLock := TCriticalSection.Create;
End;

Destructor TNeoPdfAndroidProvider.Destroy;
Begin
Close;
FLock.Free;
Inherited Destroy;
End;

Function TNeoPdfAndroidProvider.OpenFile(Const aFilePath : String; Const aPassword : String) : Boolean;
Var
   LJFile : JFile;
Begin
Close;
If Not TFile.Exists(aFilePath) Then
   Begin
   FLastError := 'Arquivo PDF não encontrado: ' + aFilePath;
   Exit(False);
   End;

FLock.Enter;
Try
   Try
      LJFile    := TJFile.JavaClass.init(StringToJString(aFilePath));
      FFileDesc := TJParcelFileDescriptor.JavaClass.open(LJFile, TJParcelFileDescriptor.JavaClass.MODE_READ_ONLY);
      FRenderer := TJPdfRenderer.JavaClass.init(FFileDesc);
      FPageCount  := FRenderer.getPageCount;
      FSourcePath := aFilePath;
      FIsOpen     := True;
      FLastError  := '';
      Result      := True;
   Except
      On E : Exception Do
         Begin
         FLastError := E.Message;
         Close;
         Result := False;
         End;
      End;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoPdfAndroidProvider.Close;
Begin
FLock.Enter;
Try
   If FRenderer <> Nil Then
      Begin
      Try FRenderer.close; Except End;
      FRenderer := Nil;
      End;
   If FFileDesc <> Nil Then
      Begin
      Try FFileDesc.close; Except End;
      FFileDesc := Nil;
      End;
Finally
   FLock.Leave;
   End;
Inherited Close;
End;

Function TNeoPdfAndroidProvider.GetPageInfo(Const aPageIndex : Integer) : TNeoPdfPageInfo;
Var
   LPage : JPdfRenderer_Page;
Begin
Result.WidthPt  := 595.28;
Result.HeightPt := 841.89;
Result.Rotation := 0;
If (Not FIsOpen) Or (FRenderer = Nil) Or (aPageIndex < 0) Or (aPageIndex >= FPageCount) Then
   Exit;

FLock.Enter;
Try
   LPage := FRenderer.openPage(aPageIndex);
   If LPage <> Nil Then
      Try
         Result.WidthPt  := Max(72.0, LPage.getWidth);
         Result.HeightPt := Max(72.0, LPage.getHeight);
      Finally
         LPage.close;
         End;
Finally
   FLock.Leave;
   End;
End;

Function TNeoPdfAndroidProvider.RenderPage(Const aPageIndex, aPixelWidth, aPixelHeight : Integer;
   Const aRotationDeg : Integer) : ISkImage;
Var
   LPage    : JPdfRenderer_Page;
   LBmp     : JBitmap;
   LCanvas  : JCanvas;
   LOut     : JByteArrayOutputStream;
   LJBytes  : TJavaArray<Byte>;
   LBytes   : TBytes;
   LW, LH   : Integer;
Begin
Result := Nil;
If (Not FIsOpen) Or (FRenderer = Nil) Or (aPageIndex < 0) Or (aPageIndex >= FPageCount) Then
   Exit;

LW := Max(32, aPixelWidth);
LH := Max(32, aPixelHeight);

FLock.Enter;
Try
   LPage := FRenderer.openPage(aPageIndex);
   If LPage = Nil Then
      Exit;
   Try
      LBmp := TJBitmap.JavaClass.createBitmap(LW, LH, TJBitmap_Config.JavaClass.ARGB_8888);
      Try
         LCanvas := TJCanvas.JavaClass.init(LBmp);
         LCanvas.drawColor(Integer(TAlphaColors.White));
         LPage.render(LBmp, Nil, Nil, TJPdfRenderer_Page.JavaClass.RENDER_MODE_FOR_DISPLAY);
         LOut := TJByteArrayOutputStream.JavaClass.init;
         LBmp.compress(TJBitmap_CompressFormat.JavaClass.PNG, 100, LOut);
         LJBytes := LOut.toByteArray;
         If (LJBytes <> Nil) And (LJBytes.Length > 0) Then
            Begin
            SetLength(LBytes, LJBytes.Length);
            Move(LJBytes.Data^, LBytes[0], LJBytes.Length);
            Result := TSkImage.MakeFromEncoded(LBytes);
            End;
      Finally
         LBmp.recycle;
         End;
   Finally
      LPage.close;
      End;
Finally
   FLock.Leave;
   End;
End;

Initialization
   RegisterNeoPdfProvider(TNeoPdfAndroidProvider, 100);

{$ENDIF}

End.
