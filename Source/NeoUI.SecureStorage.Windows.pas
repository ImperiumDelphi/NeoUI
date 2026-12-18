{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.SecureStorage.Windows;

Interface

{$IFDEF MSWINDOWS}

Uses
   System.SysUtils,
   System.IOUtils,
   System.SyncObjs,
   Winapi.Windows,
   NeoUI.Interfaces;

Type
   TNeoWindowsSecureStorageProvider = Class(TInterfacedObject, INeoSecureStorageProvider)
   Private
      FLock : TCriticalSection;
      Function AppSlug : String;
      Function NamespaceDir(Const aNamespace : String) : String;
      Function KeyFilePath(Const aNamespace, aKey : String) : String;
      Function EntropyBytes(Const aNamespace : String) : TBytes;
      Function ProtectData(Const aPlain, aEntropy : TBytes; Out aCipher : TBytes) : Boolean;
      Function UnprotectData(Const aCipher, aEntropy : TBytes; Out aPlain : TBytes) : Boolean;
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Function WriteBytes(Const aNamespace, aKey : String; Const aData : TBytes) : Boolean;
      Function ReadBytes(Const aNamespace, aKey : String; Out aData : TBytes) : Boolean;
      Function Contains(Const aNamespace, aKey : String) : Boolean;
      Function Remove(Const aNamespace, aKey : String) : Boolean;
      Function Clear(Const aNamespace : String) : Boolean;
   End;

{$ENDIF}

Implementation

{$IFDEF MSWINDOWS}

Const
   cCrypt32                  = 'crypt32.dll';
   CRYPTPROTECT_UI_FORBIDDEN = $1;

Type
   TDataBlob = Record
      cbData : DWORD;
      pbData : PByte;
   End;
   PDataBlob = ^TDataBlob;

Function CryptProtectData(
   pDataIn : PDataBlob;
   szDataDescr : LPCWSTR;
   pOptionalEntropy : PDataBlob;
   pvReserved : Pointer;
   pPromptStruct : Pointer;
   dwFlags : DWORD;
   pDataOut : PDataBlob) : BOOL; Stdcall; External cCrypt32 Name 'CryptProtectData';

Function CryptUnprotectData(
   pDataIn : PDataBlob;
   ppszDataDescr : PLPWSTR;
   pOptionalEntropy : PDataBlob;
   pvReserved : Pointer;
   pPromptStruct : Pointer;
   dwFlags : DWORD;
   pDataOut : PDataBlob) : BOOL; Stdcall; External cCrypt32 Name 'CryptUnprotectData';

Function BytesToHex(Const aBytes : TBytes) : String;
Const
   cHex : Array[0..15] Of Char = '0123456789ABCDEF';
Var
   I : Integer;
Begin
SetLength(Result, Length(aBytes) * 2);
For I := 0 To High(aBytes) Do
   Begin
   Result[I * 2 + 1] := cHex[aBytes[I] Shr 4];
   Result[I * 2 + 2] := cHex[aBytes[I] And $0F];
   End;
End;

Function SafeFolderName(Const aName : String) : String;
Var
   I   : Integer;
   LCh : Char;
Begin
Result := '';
For I := 1 To Length(aName) Do
   Begin
   LCh := aName[I];
   If CharInSet(LCh, ['A'..'Z', 'a'..'z', '0'..'9', '_', '-']) Then
      Result := Result + LCh
   Else
      Result := Result + '_';
   End;
If Result = '' Then
   Result := 'default';
End;

{ TNeoWindowsSecureStorageProvider }

Constructor TNeoWindowsSecureStorageProvider.Create;
Begin
Inherited Create;
FLock := TCriticalSection.Create;
End;

Destructor TNeoWindowsSecureStorageProvider.Destroy;
Begin
FLock.Free;
Inherited Destroy;
End;

Function TNeoWindowsSecureStorageProvider.AppSlug : String;
Begin
Result := SafeFolderName(ChangeFileExt(ExtractFileName(ParamStr(0)), ''));
End;

Function TNeoWindowsSecureStorageProvider.NamespaceDir(Const aNamespace : String) : String;
Begin
Result := TPath.Combine(TPath.Combine(TPath.Combine(TPath.GetHomePath, AppSlug), 'NeoSecure'),
   SafeFolderName(aNamespace));
End;

Function TNeoWindowsSecureStorageProvider.KeyFilePath(Const aNamespace, aKey : String) : String;
Begin
Result := TPath.Combine(NamespaceDir(aNamespace),
   BytesToHex(TEncoding.UTF8.GetBytes(aKey)) + '.sec');
End;

Function TNeoWindowsSecureStorageProvider.EntropyBytes(Const aNamespace : String) : TBytes;
Begin
Result := TEncoding.UTF8.GetBytes('NeoUI.DPAPI:' + AppSlug + ':' + SafeFolderName(aNamespace));
End;

Function TNeoWindowsSecureStorageProvider.ProtectData(Const aPlain, aEntropy : TBytes; Out aCipher : TBytes) : Boolean;
Var
   LIn  : TDataBlob;
   LEnt : TDataBlob;
   LOut : TDataBlob;
   LZero : Byte;
Begin
Result := False;
SetLength(aCipher, 0);
LZero := 0;

If Length(aPlain) > 0 Then
   Begin
   LIn.cbData := Length(aPlain);
   LIn.pbData := @aPlain[0];
   End
Else
   Begin
   LIn.cbData := 0;
   LIn.pbData := @LZero;
   End;

LEnt.cbData := Length(aEntropy);
If Length(aEntropy) > 0 Then
   LEnt.pbData := @aEntropy[0]
Else
   LEnt.pbData := Nil;

FillChar(LOut, SizeOf(LOut), 0);
If CryptProtectData(@LIn, 'NeoUI.SecureStorage', @LEnt, Nil, Nil, CRYPTPROTECT_UI_FORBIDDEN, @LOut) Then
   Try
      SetLength(aCipher, LOut.cbData);
      If LOut.cbData > 0 Then
         Move(LOut.pbData^, aCipher[0], LOut.cbData);
      Result := True;
   Finally
      If LOut.pbData <> Nil Then
         LocalFree(HLOCAL(LOut.pbData));
      End;
End;

Function TNeoWindowsSecureStorageProvider.UnprotectData(Const aCipher, aEntropy : TBytes; Out aPlain : TBytes) : Boolean;
Var
   LIn  : TDataBlob;
   LEnt : TDataBlob;
   LOut : TDataBlob;
Begin
Result := False;
SetLength(aPlain, 0);
If Length(aCipher) = 0 Then
   Exit(False);

LIn.cbData := Length(aCipher);
LIn.pbData := @aCipher[0];

LEnt.cbData := Length(aEntropy);
If Length(aEntropy) > 0 Then
   LEnt.pbData := @aEntropy[0]
Else
   LEnt.pbData := Nil;

FillChar(LOut, SizeOf(LOut), 0);
If CryptUnprotectData(@LIn, Nil, @LEnt, Nil, Nil, CRYPTPROTECT_UI_FORBIDDEN, @LOut) Then
   Try
      SetLength(aPlain, LOut.cbData);
      If LOut.cbData > 0 Then
         Move(LOut.pbData^, aPlain[0], LOut.cbData);
      Result := True;
   Finally
      If LOut.pbData <> Nil Then
         LocalFree(HLOCAL(LOut.pbData));
      End;
End;

Function TNeoWindowsSecureStorageProvider.WriteBytes(Const aNamespace, aKey : String; Const aData : TBytes) : Boolean;
Var
   LCipher : TBytes;
   LDir    : String;
   LPath   : String;
Begin
Result := False;
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   If Not ProtectData(aData, EntropyBytes(aNamespace), LCipher) Then
      Exit;
   LDir := NamespaceDir(aNamespace);
   If Not TDirectory.Exists(LDir) Then
      TDirectory.CreateDirectory(LDir);
   LPath := KeyFilePath(aNamespace, aKey);
   TFile.WriteAllBytes(LPath, LCipher);
   Result := True;
Except
   Result := False;
   End;
FLock.Leave;
End;

Function TNeoWindowsSecureStorageProvider.ReadBytes(Const aNamespace, aKey : String; Out aData : TBytes) : Boolean;
Var
   LPath   : String;
   LCipher : TBytes;
Begin
Result := False;
SetLength(aData, 0);
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   LPath := KeyFilePath(aNamespace, aKey);
   If Not TFile.Exists(LPath) Then
      Exit;
   LCipher := TFile.ReadAllBytes(LPath);
   Result  := UnprotectData(LCipher, EntropyBytes(aNamespace), aData);
Except
   SetLength(aData, 0);
   Result := False;
   End;
FLock.Leave;
End;

Function TNeoWindowsSecureStorageProvider.Contains(Const aNamespace, aKey : String) : Boolean;
Begin
If Trim(aKey) = '' Then
   Exit(False);
FLock.Enter;
Try
   Result := TFile.Exists(KeyFilePath(aNamespace, aKey));
Finally
   FLock.Leave;
   End;
End;

Function TNeoWindowsSecureStorageProvider.Remove(Const aNamespace, aKey : String) : Boolean;
Var
   LPath : String;
Begin
Result := False;
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   LPath := KeyFilePath(aNamespace, aKey);
   If TFile.Exists(LPath) Then
      Begin
      TFile.Delete(LPath);
      Result := True;
      End;
Except
   Result := False;
   End;
FLock.Leave;
End;

Function TNeoWindowsSecureStorageProvider.Clear(Const aNamespace : String) : Boolean;
Var
   LDir   : String;
   LFiles : TArray<String>;
   LFile  : String;
Begin
Result := True;
FLock.Enter;
Try
   LDir := NamespaceDir(aNamespace);
   If TDirectory.Exists(LDir) Then
      Begin
      LFiles := TDirectory.GetFiles(LDir, '*.sec');
      For LFile In LFiles Do
         TFile.Delete(LFile);
      End;
Except
   Result := False;
   End;
FLock.Leave;
End;

{$ENDIF}

End.
