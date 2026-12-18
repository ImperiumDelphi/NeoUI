{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Camera.Vision.Android — Backend nativo Android via Google ML Kit
  (Barcode Scanning + Text Recognition v2) conectado ao NeoUIVision.jar.
*******************************************************************************}
Unit NeoUI.Camera.Vision.Android;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Math,
   System.JSON,
   {$IFDEF ANDROID}
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.Helpers,
   FMX.Types,
   {$ENDIF}
   NeoUI.Interfaces,
   NeoUI.Camera.Vision.Types,
   NeoUI.Threads;

Type
   TNeoVisionAndroidResultCallback = TProc<TNeoVisionFrameResult>;
   TNeoVisionAndroidErrorCallback  = TProc<String>;

   {$IFDEF ANDROID}
   JNeoUIVisionBridge_Listener = Interface;
   JNeoUIVisionBridge          = Interface;

   JNeoUIVisionBridge_ListenerClass = Interface(IJavaClass)
      ['{5B12A101-7D4C-4B3A-9C11-000000000001}']
   End;

   [JavaSignature('com/imperium/neoui/vision/NeoUIVisionBridge$Listener')]
   JNeoUIVisionBridge_Listener = Interface(IJavaInstance)
      ['{5B12A101-7D4C-4B3A-9C11-000000000002}']
      Procedure onVisionResult(jsonResult : JString); cdecl;
      Procedure onVisionError(errorMessage : JString); cdecl;
   End;
   TJNeoUIVisionBridge_Listener = Class(TJavaGenericImport<JNeoUIVisionBridge_ListenerClass, JNeoUIVisionBridge_Listener>) End;

   JNeoUIVisionBridgeClass = Interface(JObjectClass)
      ['{5B12A101-7D4C-4B3A-9C11-000000000003}']
      Function init(listener : JNeoUIVisionBridge_Listener) : JNeoUIVisionBridge; cdecl;
   End;

   [JavaSignature('com/imperium/neoui/vision/NeoUIVisionBridge')]
   JNeoUIVisionBridge = Interface(JObject)
      ['{5B12A101-7D4C-4B3A-9C11-000000000004}']
      Procedure analyzeRGBA(rgbaBytes : TJavaArray<Byte>; width, height, rotationDeg, mode : Integer); cdecl;
      Procedure analyzeNv21(nv21 : TJavaArray<Byte>; width, height, rotationDeg, mode : Integer); cdecl;
      Procedure close; cdecl;
   End;
   TJNeoUIVisionBridge = Class(TJavaGenericImport<JNeoUIVisionBridgeClass, JNeoUIVisionBridge>) End;
   {$ENDIF}

   TNeoVisionAndroidBackend = Class(TInterfacedObject, INeoVisionBackend)
   Private
      FMode          : TNeoVisionMode;
      FThrottleMs    : Integer;
      FRunning       : Boolean;
      FLastProcessMs : UInt64;
      FOnResult      : TNeoVisionAndroidResultCallback;
      FOnError       : TNeoVisionAndroidErrorCallback;
      {$IFDEF ANDROID}
      FBridge        : JNeoUIVisionBridge;
      FListener      : JNeoUIVisionBridge_Listener;
      {$ENDIF}
      Class Function MapMLKitFormat(Const aFmt : Integer) : TNeoBarcodeFormat;
      Class Function ParseVisionJson(Const aJsonStr : String) : TNeoVisionFrameResult;
      Procedure HandleJsonResult(Const aJsonStr : String);
      Procedure HandleError(Const aErr : String);
   Public
      Constructor Create(Const aOnResult : TNeoVisionAndroidResultCallback;
         Const aOnError : TNeoVisionAndroidErrorCallback = Nil);
      Destructor  Destroy; Override;

      Procedure Configure(Const aMode : TNeoVisionMode; Const aThrottleMs : Integer);
      Procedure Start;
      Procedure Stop;
      Procedure ProcessFrame(Const aFrame : TNeoCameraFrame);
      Procedure ScanImage(Const aWidth, aHeight : Integer; Const aPixels : TBytes);
      Function  IsRunning : Boolean;
   End;

Implementation

{$IFDEF ANDROID}
Type
   TNeoVisionListenerImpl = Class(TJavaLocal, JNeoUIVisionBridge_Listener)
   Private
      [Weak] FOwner : TNeoVisionAndroidBackend;
   Public
      Constructor Create(aOwner : TNeoVisionAndroidBackend);
      Procedure onVisionResult(jsonResult : JString); cdecl;
      Procedure onVisionError(errorMessage : JString); cdecl;
   End;

Constructor TNeoVisionListenerImpl.Create(aOwner : TNeoVisionAndroidBackend);
Begin
Inherited Create;
FOwner := aOwner;
End;

Procedure TNeoVisionListenerImpl.onVisionResult(jsonResult : JString);
Var
   LStr : String;
Begin
If FOwner = Nil Then Exit;
LStr := JStringToString(jsonResult);
TThread.Queue(Nil,
   Procedure
   Begin
   If FOwner <> Nil Then
      FOwner.HandleJsonResult(LStr);
   End);
End;

Procedure TNeoVisionListenerImpl.onVisionError(errorMessage : JString);
Var
   LStr : String;
Begin
If FOwner = Nil Then Exit;
LStr := JStringToString(errorMessage);
TThread.Queue(Nil,
   Procedure
   Begin
   If FOwner <> Nil Then
      FOwner.HandleError(LStr);
   End);
End;
{$ENDIF}

{ TNeoVisionAndroidBackend }

Constructor TNeoVisionAndroidBackend.Create(Const aOnResult : TNeoVisionAndroidResultCallback;
   Const aOnError : TNeoVisionAndroidErrorCallback);
Begin
Inherited Create;
FOnResult      := aOnResult;
FOnError       := aOnError;
FMode          := TNeoVisionMode.vmOff;
FThrottleMs    := 180;
FRunning       := False;
FLastProcessMs := 0;
{$IFDEF ANDROID}
Try
   FListener := TNeoVisionListenerImpl.Create(Self);
   FBridge   := TJNeoUIVisionBridge.JavaClass.init(FListener);
Except
   On E : Exception Do
      HandleError('NeoUIVision.jar não carregado: ' + E.Message);
   End;
{$ENDIF}
End;

Destructor TNeoVisionAndroidBackend.Destroy;
Begin
Stop;
{$IFDEF ANDROID}
If FBridge <> Nil Then
   Begin
   Try
      FBridge.close;
   Except
      End;
   FBridge := Nil;
   End;
FListener := Nil;
{$ENDIF}
Inherited Destroy;
End;

Procedure TNeoVisionAndroidBackend.Configure(Const aMode : TNeoVisionMode; Const aThrottleMs : Integer);
Begin
FMode       := aMode;
FThrottleMs := Max(50, aThrottleMs);
End;

Procedure TNeoVisionAndroidBackend.Start;
Begin
FRunning := (FMode <> TNeoVisionMode.vmOff);
End;

Procedure TNeoVisionAndroidBackend.Stop;
Begin
FRunning := False;
End;

Function TNeoVisionAndroidBackend.IsRunning : Boolean;
Begin
Result := FRunning;
End;

Class Function TNeoVisionAndroidBackend.MapMLKitFormat(Const aFmt : Integer) : TNeoBarcodeFormat;
Begin
Case aFmt Of
   1    : Result := TNeoBarcodeFormat.bfCode128;
   2    : Result := TNeoBarcodeFormat.bfCode39;
   4    : Result := TNeoBarcodeFormat.bfCode93;
   8    : Result := TNeoBarcodeFormat.bfCodabar;
   16   : Result := TNeoBarcodeFormat.bfDataMatrix;
   32   : Result := TNeoBarcodeFormat.bfEAN13;
   64   : Result := TNeoBarcodeFormat.bfEAN8;
   128  : Result := TNeoBarcodeFormat.bfITF;
   256  : Result := TNeoBarcodeFormat.bfQRCode;
   512  : Result := TNeoBarcodeFormat.bfUPCA;
   1024 : Result := TNeoBarcodeFormat.bfUPCE;
   2048 : Result := TNeoBarcodeFormat.bfPDF417;
   4096 : Result := TNeoBarcodeFormat.bfAztec;
Else
   Result := TNeoBarcodeFormat.bfUnknown;
   End;
End;

Class Function TNeoVisionAndroidBackend.ParseVisionJson(Const aJsonStr : String) : TNeoVisionFrameResult;
Var
   LRoot   : TJSONObject;
   LBarArr : TJSONArray;
   LOcrObj : TJSONObject;
   LBlkArr : TJSONArray;
   LLnArr  : TJSONArray;
   Li, Lj  : Integer;
   LO      : TJSONObject;
   LRArr   : TJSONArray;
   LCArr   : TJSONArray;
   LFmt    : TNeoBarcodeFormat;
   LRaw    : String;
   LBlk    : TNeoOCRBlock;
   LLn     : TNeoOCRLine;
Begin
Result := Default(TNeoVisionFrameResult);
Result.TimestampMs := TThread.GetTickCount64;
If Trim(aJsonStr) = '' Then
   Exit;

LRoot := TJSONObject.ParseJSONValue(aJsonStr) As TJSONObject;
If LRoot = Nil Then
   Exit;
Try
   LBarArr := LRoot.GetValue('barcodes') As TJSONArray;
   If (LBarArr <> Nil) And (LBarArr.Count > 0) Then
      Begin
      SetLength(Result.Barcodes, LBarArr.Count);
      For Li := 0 To LBarArr.Count - 1 Do
         Begin
         LO := LBarArr.Items[Li] As TJSONObject;
         If LO = Nil Then Continue;
         LRaw := LO.GetValue<String>('raw', '');
         LFmt := MapMLKitFormat(LO.GetValue<Integer>('fmt', 0));
         Result.Barcodes[Li].RawValue     := LRaw;
         Result.Barcodes[Li].DisplayValue := LO.GetValue<String>('display', LRaw);
         Result.Barcodes[Li].Format       := LFmt;
         Result.Barcodes[Li].Kind         := NeoClassifyBarcodeKind(LRaw, LFmt);
         Result.Barcodes[Li].Confidence   := 1.0;

         LRArr := LO.GetValue('rect') As TJSONArray;
         If (LRArr <> Nil) And (LRArr.Count >= 4) Then
            Result.Barcodes[Li].Bounds := RectF(
               LRArr.Items[0].GetValue<Single>,
               LRArr.Items[1].GetValue<Single>,
               LRArr.Items[2].GetValue<Single>,
               LRArr.Items[3].GetValue<Single>);

         LCArr := LO.GetValue('corners') As TJSONArray;
         If (LCArr <> Nil) And (LCArr.Count >= 8) Then
            Begin
            SetLength(Result.Barcodes[Li].Corners, 4);
            For Lj := 0 To 3 Do
               Result.Barcodes[Li].Corners[Lj] := PointF(
                  LCArr.Items[Lj * 2].GetValue<Single>,
                  LCArr.Items[Lj * 2 + 1].GetValue<Single>);
            End;
         End;
      End;

   LOcrObj := LRoot.GetValue('ocr') As TJSONObject;
   If LOcrObj <> Nil Then
      Begin
      Result.OCR.FullText := LOcrObj.GetValue<String>('text', '');
      LBlkArr := LOcrObj.GetValue('blocks') As TJSONArray;
      If (LBlkArr <> Nil) And (LBlkArr.Count > 0) Then
         Begin
         SetLength(Result.OCR.Blocks, LBlkArr.Count);
         For Li := 0 To LBlkArr.Count - 1 Do
            Begin
            LO := LBlkArr.Items[Li] As TJSONObject;
            If LO = Nil Then Continue;
            LBlk := Default(TNeoOCRBlock);
            LBlk.Text := LO.GetValue<String>('text', '');
            LRArr := LO.GetValue('rect') As TJSONArray;
            If (LRArr <> Nil) And (LRArr.Count >= 4) Then
               LBlk.Bounds := RectF(
                  LRArr.Items[0].GetValue<Single>,
                  LRArr.Items[1].GetValue<Single>,
                  LRArr.Items[2].GetValue<Single>,
                  LRArr.Items[3].GetValue<Single>);

            LLnArr := LO.GetValue('lines') As TJSONArray;
            If (LLnArr <> Nil) And (LLnArr.Count > 0) Then
               Begin
               SetLength(LBlk.Lines, LLnArr.Count);
               For Lj := 0 To LLnArr.Count - 1 Do
                  Begin
                  LO := LLnArr.Items[Lj] As TJSONObject;
                  If LO = Nil Then Continue;
                  LLn := Default(TNeoOCRLine);
                  LLn.Text       := LO.GetValue<String>('text', '');
                  LLn.Confidence := 1.0;
                  LRArr := LO.GetValue('rect') As TJSONArray;
                  If (LRArr <> Nil) And (LRArr.Count >= 4) Then
                     LLn.Bounds := RectF(
                        LRArr.Items[0].GetValue<Single>,
                        LRArr.Items[1].GetValue<Single>,
                        LRArr.Items[2].GetValue<Single>,
                        LRArr.Items[3].GetValue<Single>);
                  LBlk.Lines[Lj] := LLn;
                  End;
               End;
            Result.OCR.Blocks[Li] := LBlk;
            End;
         End;
      End;
Finally
   LRoot.Free;
   End;
End;

Procedure TNeoVisionAndroidBackend.HandleJsonResult(Const aJsonStr : String);
Var
   LRes : TNeoVisionFrameResult;
Begin
If (Not FRunning) Or (Not Assigned(FOnResult)) Then
   Exit;
LRes := ParseVisionJson(aJsonStr);
FOnResult(LRes);
End;

Procedure TNeoVisionAndroidBackend.HandleError(Const aErr : String);
Begin
If Assigned(FOnError) Then
   FOnError(aErr);
End;

Procedure TNeoVisionAndroidBackend.ProcessFrame(Const aFrame : TNeoCameraFrame);
Var
   LNow : UInt64;
   {$IFDEF ANDROID}
   LBytes  : TBytes;
   LSize   : Integer;
   LW, LH  : Integer;
   LRot    : Integer;
   LMode   : Integer;
   LBridge : JNeoUIVisionBridge;
   {$ENDIF}
Begin
If (Not FRunning) Or (FMode = TNeoVisionMode.vmOff) Then
   Exit;
LNow := TThread.GetTickCount64;
If (LNow - FLastProcessMs) < UInt64(FThrottleMs) Then
   Exit;
FLastProcessMs := LNow;

{$IFDEF ANDROID}
If (FBridge = Nil) Or (aFrame.Data = Nil) Or (aFrame.Width <= 0) Or (aFrame.Height <= 0) Then
   Exit;
If aFrame.Format <> TNeoFrameFormat.ffNV21 Then
   Exit;
LSize := aFrame.Width * aFrame.Height * 3 Div 2;
If (LSize <= 0) Or (aFrame.DataSize < LSize) Then
   Exit;
SetLength(LBytes, LSize);
Move(aFrame.Data^, LBytes[0], LSize);
LW := aFrame.Width;
LH := aFrame.Height;
LRot := aFrame.Rotation;
LMode := Ord(FMode);
LBridge := FBridge;
TNeoThreads.AddTask('NeoVisionFrame',
   Procedure
   Var
      LJavaBytes : TJavaArray<Byte>;
   Begin
   If LBridge = Nil Then
      Exit;
   LJavaBytes := TJavaArray<Byte>.Create(LSize);
   Try
      Move(LBytes[0], LJavaBytes.Data^, LSize);
      LBridge.analyzeNv21(LJavaBytes, LW, LH, LRot, LMode);
   Finally
      LJavaBytes.Free;
      End;
   End,
   Procedure(aEx : Exception)
   Var
      LMsg : String;
   Begin
   LMsg := 'JNI analyzeNv21: ' + aEx.Message;
   TThread.Queue(Nil,
      Procedure
      Begin
      HandleError(LMsg);
      End);
   End);
{$ENDIF}
End;

Procedure TNeoVisionAndroidBackend.ScanImage(Const aWidth, aHeight : Integer; Const aPixels : TBytes);
{$IFDEF ANDROID}
Var
   LJavaBytes : TJavaArray<Byte>;
{$ENDIF}
Begin
{$IFDEF ANDROID}
If (FBridge = Nil) Or (Length(aPixels) = 0) Or (aWidth <= 0) Or (aHeight <= 0) Then
   Exit;
LJavaBytes := TJavaArray<Byte>.Create(Length(aPixels));
Try
   Move(aPixels[0], LJavaBytes.Data^, Length(aPixels));
   FBridge.analyzeRGBA(LJavaBytes, aWidth, aHeight, 0, Ord(FMode));
Finally
   LJavaBytes.Free;
   End;
{$ENDIF}
End;

End.
