{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Camera.Vision.Types — Tipos, Resultados e Smart Parsers BR para
  QRCode, Código de Barras e OCR acoplados à TNeoCamera.
*******************************************************************************}
Unit NeoUI.Camera.Vision.Types;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Math,
   System.RegularExpressions,
   System.Generics.Collections,
   NeoUI.Interfaces;

Type
   { Dados extraídos de um BR Code Pix (padrão EMV / Banco Central) }
   TNeoPixInfo = Record
      Valid        : Boolean;
      PixKey       : String;
      MerchantName : String;
      MerchantCity : String;
      Amount       : Double;
      TxId         : String;
   End;

   { Dados extraídos de um Boleto Bancário (ITF-44 ou Linha Digitável) }
   TNeoBoletoInfo = Record
      Valid         : Boolean;
      BankCode      : String;
      Amount        : Double;
      Barcode44     : String;
      DigitableLine : String;
   End;

   { Item individual de QRCode / Código de Barras detectado na imagem }
   TNeoBarcodeItem = Record
      RawValue     : String;
      DisplayValue : String;
      Format       : TNeoBarcodeFormat;
      Kind         : TNeoBarcodeKind;
      Bounds       : TRectF;           // Coordenadas normalizadas 0..1 no preview
      Corners      : TArray<TPointF>;  // 4 vértices normalizados 0..1 (polígono inclinado)
      Confidence   : Single;
      Function FormatName : String;
      Function KindName   : String;
      Function BoundsInRect(Const aViewRect : TRectF) : TRectF;
      Function CornersInRect(Const aViewRect : TRectF) : TArray<TPointF>;
      Function IsPix    : Boolean;
      Function IsBoleto : Boolean;
      Function IsNFe    : Boolean;
      Function ParsePix    : TNeoPixInfo;
      Function ParseBoleto : TNeoBoletoInfo;
   End;

   TNeoBarcodeArray = TArray<TNeoBarcodeItem>;

   { Linha de texto reconhecida por OCR }
   TNeoOCRLine = Record
      Text       : String;
      Bounds     : TRectF;           // 0..1 normalizado no preview
      Corners    : TArray<TPointF>;
      Confidence : Single;
      Function BoundsInRect(Const aViewRect : TRectF) : TRectF;
   End;

   { Bloco de texto reconhecido por OCR }
   TNeoOCRBlock = Record
      Text    : String;
      Bounds  : TRectF;              // 0..1 normalizado no preview
      Corners : TArray<TPointF>;
      Lines   : TArray<TNeoOCRLine>;
      Function BoundsInRect(Const aViewRect : TRectF) : TRectF;
      Function CornersInRect(Const aViewRect : TRectF) : TArray<TPointF>;
   End;

   { Resultado completo de OCR de um frame ou imagem }
   TNeoOCRResult = Record
      FullText : String;
      Blocks   : TArray<TNeoOCRBlock>;
      Function IsEmpty       : Boolean;
      Function ExtractCPFs   : TArray<String>;
      Function ExtractCNPJs  : TArray<String>;
      Function ExtractPlates : TArray<String>;
      Function ExtractEmails : TArray<String>;
      Function ExtractPhones : TArray<String>;
      Function ExtractMoney  : TArray<String>;
      Function ExtractCEPs   : TArray<String>;
   End;

   { Resultado consolidado de um frame analisado pela engine de Vision }
   TNeoVisionFrameResult = Record
      Barcodes    : TNeoBarcodeArray;
      OCR         : TNeoOCRResult;
      TimestampMs : UInt64;
   End;

   { Callbacks de eventos }
   TNeoOnBarcodesEvent = Reference To Procedure(Const aItems : TNeoBarcodeArray);
   TNeoOnBarcodeEvent  = Reference To Procedure(Const aItem  : TNeoBarcodeItem);
   TNeoOnOCREvent      = Reference To Procedure(Const aRes   : TNeoOCRResult);
   TNeoOnOCRBlockEvent = Reference To Procedure(Const aBlock : TNeoOCRBlock);

   { Interface de backend por plataforma (Android ML Kit / iOS Vision / Windows Fake+OCR) }
   INeoVisionBackend = Interface
      ['{8F41C2B9-3E7A-4D62-9A0B-112233445566}']
      Procedure Configure(Const aMode : TNeoVisionMode; Const aThrottleMs : Integer);
      Procedure Start;
      Procedure Stop;
      Procedure ProcessFrame(Const aFrame : TNeoCameraFrame);
      Procedure ScanImage(Const aWidth, aHeight : Integer; Const aPixels : TBytes);
      Function  IsRunning : Boolean;
   End;

Function NeoBarcodeFormatToStr(Const aFormat : TNeoBarcodeFormat) : String;
Function NeoBarcodeKindToStr  (Const aKind   : TNeoBarcodeKind)   : String;
Function NeoClassifyBarcodeKind(Const aRaw : String; Const aFormat : TNeoBarcodeFormat) : TNeoBarcodeKind;
Function NeoParsePixEMV(Const aRaw : String) : TNeoPixInfo;
Function NeoParseBoleto(Const aRaw : String) : TNeoBoletoInfo;
Function NeoExtractRegexMatches(Const aText, aPattern : String) : TArray<String>;

Implementation

Function MapNormRect(Const aNorm, aView : TRectF) : TRectF;
Begin
Result := RectF(
   aView.Left + aNorm.Left   * aView.Width,
   aView.Top  + aNorm.Top    * aView.Height,
   aView.Left + aNorm.Right  * aView.Width,
   aView.Top  + aNorm.Bottom * aView.Height);
End;

Function MapNormPoints(Const aPts : TArray<TPointF>; Const aView : TRectF) : TArray<TPointF>;
Var
   Li : Integer;
Begin
SetLength(Result, Length(aPts));
For Li := 0 To High(aPts) Do
   Result[Li] := PointF(
      aView.Left + aPts[Li].X * aView.Width,
      aView.Top  + aPts[Li].Y * aView.Height);
End;

Function OnlyDigits(Const aStr : String) : String;
Var
   LC : Char;
Begin
Result := '';
For LC In aStr Do
   If CharInSet(LC, ['0'..'9']) Then
      Result := Result + LC;
End;

Function NeoBarcodeFormatToStr(Const aFormat : TNeoBarcodeFormat) : String;
Begin
Case aFormat Of
   TNeoBarcodeFormat.bfQRCode     : Result := 'QR Code';
   TNeoBarcodeFormat.bfEAN13      : Result := 'EAN-13';
   TNeoBarcodeFormat.bfEAN8       : Result := 'EAN-8';
   TNeoBarcodeFormat.bfUPCA       : Result := 'UPC-A';
   TNeoBarcodeFormat.bfUPCE       : Result := 'UPC-E';
   TNeoBarcodeFormat.bfCode128    : Result := 'Code 128';
   TNeoBarcodeFormat.bfCode39     : Result := 'Code 39';
   TNeoBarcodeFormat.bfCode93     : Result := 'Code 93';
   TNeoBarcodeFormat.bfCodabar    : Result := 'Codabar';
   TNeoBarcodeFormat.bfITF        : Result := 'ITF';
   TNeoBarcodeFormat.bfPDF417     : Result := 'PDF417';
   TNeoBarcodeFormat.bfDataMatrix : Result := 'DataMatrix';
   TNeoBarcodeFormat.bfAztec      : Result := 'Aztec';
Else
   Result := 'Desconhecido';
   End;
End;

Function NeoBarcodeKindToStr(Const aKind : TNeoBarcodeKind) : String;
Begin
Case aKind Of
   TNeoBarcodeKind.bkURL     : Result := 'URL';
   TNeoBarcodeKind.bkPix     : Result := 'Pix';
   TNeoBarcodeKind.bkBoleto  : Result := 'Boleto';
   TNeoBarcodeKind.bkNFe     : Result := 'NF-e / NFC-e';
   TNeoBarcodeKind.bkWiFi    : Result := 'Wi-Fi';
   TNeoBarcodeKind.bkEmail   : Result := 'E-mail';
   TNeoBarcodeKind.bkPhone   : Result := 'Telefone';
   TNeoBarcodeKind.bkSMS     : Result := 'SMS';
   TNeoBarcodeKind.bkContact : Result := 'Contato';
   TNeoBarcodeKind.bkGeo     : Result := 'Localização';
Else
   Result := 'Texto';
   End;
End;

Function ParseEMVTag(Const aPayload, aTag : String) : String;
Var
   LPos : Integer;
   LId  : String;
   LLen : Integer;
Begin
Result := '';
LPos := 1;
While LPos + 3 <= Length(aPayload) Do
   Begin
   LId  := Copy(aPayload, LPos, 2);
   LLen := StrToIntDef(Copy(aPayload, LPos + 2, 2), -1);
   If (LLen < 0) Or (LPos + 3 + LLen > Length(aPayload)) Then
      Break;
   If LId = aTag Then
      Exit(Copy(aPayload, LPos + 4, LLen));
   Inc(LPos, 4 + LLen);
   End;
End;

Function NeoParsePixEMV(Const aRaw : String) : TNeoPixInfo;
Var
   LS     : String;
   LAcc   : String;
   LAdd   : String;
   LAmt   : String;
   LFS    : TFormatSettings;
Begin
Result := Default(TNeoPixInfo);
LS := Trim(aRaw);
If (Length(LS) < 24) Or (Copy(LS, 1, 6) <> '000201') Then
   Exit;
LAcc := ParseEMVTag(LS, '26');
If Pos('BR.GOV.BCB.PIX', UpperCase(LAcc)) = 0 Then
   Exit;

Result.Valid        := True;
Result.PixKey       := ParseEMVTag(LAcc, '01');
Result.MerchantName := ParseEMVTag(LS, '59');
Result.MerchantCity := ParseEMVTag(LS, '60');
LAmt                := ParseEMVTag(LS, '54');
If LAmt <> '' Then
   Begin
   LFS := TFormatSettings.Invariant;
   Result.Amount := StrToFloatDef(LAmt, 0.0, LFS);
   End;
LAdd := ParseEMVTag(LS, '62');
If LAdd <> '' Then
   Result.TxId := ParseEMVTag(LAdd, '05');
End;

Function NeoParseBoleto(Const aRaw : String) : TNeoBoletoInfo;
Var
   LDigits : String;
   LCents  : Int64;
Begin
Result  := Default(TNeoBoletoInfo);
LDigits := OnlyDigits(aRaw);
If Length(LDigits) = 44 Then
   Begin
   Result.Valid     := True;
   Result.Barcode44 := LDigits;
   Result.BankCode  := Copy(LDigits, 1, 3);
   LCents           := StrToInt64Def(Copy(LDigits, 10, 10), 0);
   Result.Amount    := LCents / 100.0;
   End
Else If (Length(LDigits) = 47) Or (Length(LDigits) = 48) Then
   Begin
   Result.Valid         := True;
   Result.DigitableLine := LDigits;
   Result.BankCode      := Copy(LDigits, 1, 3);
   If Length(LDigits) = 47 Then
      Begin
      LCents        := StrToInt64Def(Copy(LDigits, 38, 10), 0);
      Result.Amount := LCents / 100.0;
      End;
   End;
End;

Function NeoClassifyBarcodeKind(Const aRaw : String; Const aFormat : TNeoBarcodeFormat) : TNeoBarcodeKind;
Var
   LS      : String;
   LUpper  : String;
   LDigits : String;
Begin
LS     := Trim(aRaw);
LUpper := UpperCase(LS);

If NeoParsePixEMV(LS).Valid Then
   Exit(TNeoBarcodeKind.bkPix);

If (Pos('NFCE', LUpper) > 0) Or (Pos('NFE.FAZENDA', LUpper) > 0) Or (Pos('SEFAZ', LUpper) > 0) Then
   Exit(TNeoBarcodeKind.bkNFe);

LDigits := OnlyDigits(LS);
If (aFormat = TNeoBarcodeFormat.bfITF) And ((Length(LDigits) = 44) Or (Length(LDigits) = 47) Or (Length(LDigits) = 48)) Then
   Exit(TNeoBarcodeKind.bkBoleto);
If (Length(LS) = Length(LDigits)) And ((Length(LDigits) = 44) Or (Length(LDigits) = 47)) Then
   Exit(TNeoBarcodeKind.bkBoleto);

If (Pos('HTTP://', LUpper) = 1) Or (Pos('HTTPS://', LUpper) = 1) Then
   Exit(TNeoBarcodeKind.bkURL);
If Pos('WIFI:', LUpper) = 1 Then
   Exit(TNeoBarcodeKind.bkWiFi);
If (Pos('MAILTO:', LUpper) = 1) Then
   Exit(TNeoBarcodeKind.bkEmail);
If (Pos('TEL:', LUpper) = 1) Then
   Exit(TNeoBarcodeKind.bkPhone);
If (Pos('SMSTO:', LUpper) = 1) Or (Pos('SMS:', LUpper) = 1) Then
   Exit(TNeoBarcodeKind.bkSMS);
If (Pos('BEGIN:VCARD', LUpper) = 1) Or (Pos('MECARD:', LUpper) = 1) Then
   Exit(TNeoBarcodeKind.bkContact);
If Pos('GEO:', LUpper) = 1 Then
   Exit(TNeoBarcodeKind.bkGeo);

Result := TNeoBarcodeKind.bkText;
End;

Function NeoExtractRegexMatches(Const aText, aPattern : String) : TArray<String>;
Var
   LMatches : TMatchCollection;
   LList    : TList<String>;
   Li       : Integer;
   LVal     : String;
Begin
Result := Nil;
If (aText = '') Or (aPattern = '') Then
   Exit;
LList := TList<String>.Create;
Try
   LMatches := TRegEx.Matches(aText, aPattern, [roIgnoreCase]);
   For Li := 0 To LMatches.Count - 1 Do
      Begin
      LVal := Trim(LMatches[Li].Value);
      If (LVal <> '') And (Not LList.Contains(LVal)) Then
         LList.Add(LVal);
      End;
   Result := LList.ToArray;
Finally
   LList.Free;
   End;
End;

{ TNeoBarcodeItem }

Function TNeoBarcodeItem.FormatName : String;
Begin
Result := NeoBarcodeFormatToStr(Format);
End;

Function TNeoBarcodeItem.KindName : String;
Begin
Result := NeoBarcodeKindToStr(Kind);
End;

Function TNeoBarcodeItem.BoundsInRect(Const aViewRect : TRectF) : TRectF;
Begin
Result := MapNormRect(Bounds, aViewRect);
End;

Function TNeoBarcodeItem.CornersInRect(Const aViewRect : TRectF) : TArray<TPointF>;
Begin
Result := MapNormPoints(Corners, aViewRect);
End;

Function TNeoBarcodeItem.IsPix : Boolean;
Begin
Result := (Kind = TNeoBarcodeKind.bkPix);
End;

Function TNeoBarcodeItem.IsBoleto : Boolean;
Begin
Result := (Kind = TNeoBarcodeKind.bkBoleto);
End;

Function TNeoBarcodeItem.IsNFe : Boolean;
Begin
Result := (Kind = TNeoBarcodeKind.bkNFe);
End;

Function TNeoBarcodeItem.ParsePix : TNeoPixInfo;
Begin
Result := NeoParsePixEMV(RawValue);
End;

Function TNeoBarcodeItem.ParseBoleto : TNeoBoletoInfo;
Begin
Result := NeoParseBoleto(RawValue);
End;

{ TNeoOCRLine }

Function TNeoOCRLine.BoundsInRect(Const aViewRect : TRectF) : TRectF;
Begin
Result := MapNormRect(Bounds, aViewRect);
End;

{ TNeoOCRBlock }

Function TNeoOCRBlock.BoundsInRect(Const aViewRect : TRectF) : TRectF;
Begin
Result := MapNormRect(Bounds, aViewRect);
End;

Function TNeoOCRBlock.CornersInRect(Const aViewRect : TRectF) : TArray<TPointF>;
Begin
Result := MapNormPoints(Corners, aViewRect);
End;

{ TNeoOCRResult }

Function TNeoOCRResult.IsEmpty : Boolean;
Begin
Result := (Trim(FullText) = '') And (Length(Blocks) = 0);
End;

Function TNeoOCRResult.ExtractCPFs : TArray<String>;
Begin
Result := NeoExtractRegexMatches(FullText, '\b\d{3}\.\d{3}\.\d{3}-\d{2}\b');
End;

Function TNeoOCRResult.ExtractCNPJs : TArray<String>;
Begin
Result := NeoExtractRegexMatches(FullText, '\b\d{2}\.\d{3}\.\d{3}/\d{4}-\d{2}\b');
End;

Function TNeoOCRResult.ExtractPlates : TArray<String>;
Begin
Result := NeoExtractRegexMatches(FullText, '\b[A-Z]{3}-?\d[A-Z0-9]\d{2}\b');
End;

Function TNeoOCRResult.ExtractEmails : TArray<String>;
Begin
Result := NeoExtractRegexMatches(FullText, '\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b');
End;

Function TNeoOCRResult.ExtractPhones : TArray<String>;
Begin
Result := NeoExtractRegexMatches(FullText, '(\(\d{2}\)\s?|\b\d{2}\s?)(9?\d{4}-?\d{4})\b');
End;

Function TNeoOCRResult.ExtractMoney : TArray<String>;
Begin
Result := NeoExtractRegexMatches(FullText, 'R\$\s?\d{1,3}(\.\d{3})*(,\d{2})');
End;

Function TNeoOCRResult.ExtractCEPs : TArray<String>;
Begin
Result := NeoExtractRegexMatches(FullText, '\b\d{5}-\d{3}\b');
End;

End.
