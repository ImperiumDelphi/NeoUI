{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.SecureStorage.Android;

Interface

{$IFDEF ANDROID}

Uses
   System.SysUtils,
   System.NetEncoding,
   System.SyncObjs,
   Androidapi.Helpers,
   Androidapi.Jni,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.Java.Security,
   Androidapi.JNI.GraphicsContentViewText,
   NeoUI.Interfaces;

Type
   TNeoAndroidSecureStorageProvider = Class(TInterfacedObject, INeoSecureStorageProvider)
   Private
      FLock : TCriticalSection;
      Function GetPrefs(Const aNamespace : String) : JSharedPreferences;
      Function KeyAlias(Const aNamespace : String) : String;
      Function GetOrCreateKey(Const aNamespace : String) : JKey;
      Function ToJavaBytes(Const aBytes : TBytes) : TJavaArray<Byte>;
      Function FromJavaBytes(Const aArr : TJavaArray<Byte>) : TBytes;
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

{$IFDEF ANDROID}

Type
   JNeoCipher = Interface;
   JNeoKeyGenerator = Interface;
   JNeoKeyGenParameterSpec = Interface;
   JNeoKeyGenParameterSpec_Builder = Interface;
   JNeoGCMParameterSpec = Interface;

   JNeoCipherClass = Interface(JObjectClass)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C5F}']
      Function _GetENCRYPT_MODE : Integer; Cdecl;
      Function _GetDECRYPT_MODE : Integer; Cdecl;
      Function getInstance(transformation : JString) : JNeoCipher; Cdecl; Overload;
      Property ENCRYPT_MODE : Integer Read _GetENCRYPT_MODE;
      Property DECRYPT_MODE : Integer Read _GetDECRYPT_MODE;
   End;

   [JavaSignature('javax/crypto/Cipher')]
   JNeoCipher = Interface(JObject)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C60}']
      Procedure init(opmode : Integer; key : JKey); Cdecl; Overload;
      Procedure init(opmode : Integer; key : JKey; params : JAlgorithmParameterSpec); Cdecl; Overload;
      Function  doFinal(input : TJavaArray<Byte>) : TJavaArray<Byte>; Cdecl; Overload;
      Function  getIV : TJavaArray<Byte>; Cdecl;
   End;
   TJNeoCipher = Class(TJavaGenericImport<JNeoCipherClass, JNeoCipher>) End;

   JNeoKeyGeneratorClass = Interface(JObjectClass)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C61}']
      Function getInstance(algorithm : JString; provider : JString) : JNeoKeyGenerator; Cdecl; Overload;
   End;

   [JavaSignature('javax/crypto/KeyGenerator')]
   JNeoKeyGenerator = Interface(JObject)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C62}']
      Procedure init(params : JAlgorithmParameterSpec); Cdecl; Overload;
      Function  generateKey : JKey; Cdecl;
   End;
   TJNeoKeyGenerator = Class(TJavaGenericImport<JNeoKeyGeneratorClass, JNeoKeyGenerator>) End;

   JNeoKeyGenParameterSpecClass = Interface(JObjectClass)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C63}']
   End;

   [JavaSignature('android/security/keystore/KeyGenParameterSpec')]
   JNeoKeyGenParameterSpec = Interface(JAlgorithmParameterSpec)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C64}']
   End;

   JNeoKeyGenParameterSpec_BuilderClass = Interface(JObjectClass)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C65}']
      Function init(keystoreAlias : JString; purposes : Integer) : JNeoKeyGenParameterSpec_Builder; Cdecl;
   End;

   [JavaSignature('android/security/keystore/KeyGenParameterSpec$Builder')]
   JNeoKeyGenParameterSpec_Builder = Interface(JObject)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C66}']
      Function setBlockModes(blockModes : TJavaObjectArray<JString>) : JNeoKeyGenParameterSpec_Builder; Cdecl;
      Function setEncryptionPaddings(paddings : TJavaObjectArray<JString>) : JNeoKeyGenParameterSpec_Builder; Cdecl;
      Function setKeySize(keySize : Integer) : JNeoKeyGenParameterSpec_Builder; Cdecl;
      Function build : JNeoKeyGenParameterSpec; Cdecl;
   End;
   TJNeoKeyGenParameterSpec_Builder = Class(TJavaGenericImport<JNeoKeyGenParameterSpec_BuilderClass, JNeoKeyGenParameterSpec_Builder>) End;

   JNeoGCMParameterSpecClass = Interface(JObjectClass)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C67}']
      Function init(tLen : Integer; src : TJavaArray<Byte>) : JNeoGCMParameterSpec; Cdecl;
   End;

   [JavaSignature('javax/crypto/spec/GCMParameterSpec')]
   JNeoGCMParameterSpec = Interface(JAlgorithmParameterSpec)
      ['{B1C2D3E4-F5A6-47B8-9C0D-1E2F3A4B5C68}']
   End;
   TJNeoGCMParameterSpec = Class(TJavaGenericImport<JNeoGCMParameterSpecClass, JNeoGCMParameterSpec>) End;

Const
   cAndroidKeyStore   = 'AndroidKeyStore';
   cCipherTransform   = 'AES/GCM/NoPadding';
   cPurposeEncryptDec = 1 Or 2; // PURPOSE_ENCRYPT | PURPOSE_DECRYPT
   cGcmTagBits        = 128;
   cGcmIvLen          = 12;

{ TNeoAndroidSecureStorageProvider }

Constructor TNeoAndroidSecureStorageProvider.Create;
Begin
Inherited Create;
FLock := TCriticalSection.Create;
End;

Destructor TNeoAndroidSecureStorageProvider.Destroy;
Begin
FLock.Free;
Inherited Destroy;
End;

Function TNeoAndroidSecureStorageProvider.GetPrefs(Const aNamespace : String) : JSharedPreferences;
Begin
Result := TAndroidHelper.Context.getSharedPreferences(
   StringToJString('neoui_secure_' + aNamespace),
   TJContext.JavaClass.MODE_PRIVATE);
End;

Function TNeoAndroidSecureStorageProvider.KeyAlias(Const aNamespace : String) : String;
Begin
Result := 'neoui_aes_gcm_' + aNamespace;
End;

Function TNeoAndroidSecureStorageProvider.GetOrCreateKey(Const aNamespace : String) : JKey;
Var
   LStore     : JKeyStore;
   LAlias     : JString;
   LKeyGen    : JNeoKeyGenerator;
   LBuilder   : JNeoKeyGenParameterSpec_Builder;
   LModes     : TJavaObjectArray<JString>;
   LPaddings  : TJavaObjectArray<JString>;
   LSpec      : JNeoKeyGenParameterSpec;
Begin
Result := Nil;
LStore := TJKeyStore.JavaClass.getInstance(StringToJString(cAndroidKeyStore));
LStore.load(Nil);
LAlias := StringToJString(KeyAlias(aNamespace));
If LStore.containsAlias(LAlias) Then
   Begin
   Result := LStore.getKey(LAlias, Nil);
   If Result <> Nil Then
      Exit;
   End;

LKeyGen  := TJNeoKeyGenerator.JavaClass.getInstance(StringToJString('AES'), StringToJString(cAndroidKeyStore));
LBuilder := TJNeoKeyGenParameterSpec_Builder.JavaClass.init(LAlias, cPurposeEncryptDec);

LModes := TJavaObjectArray<JString>.Create(1);
LPaddings := TJavaObjectArray<JString>.Create(1);
Try
   LModes.Items[0]    := StringToJString('GCM');
   LPaddings.Items[0] := StringToJString('NoPadding');
   LBuilder.setBlockModes(LModes);
   LBuilder.setEncryptionPaddings(LPaddings);
   LBuilder.setKeySize(256);
   LSpec := LBuilder.build;
   LKeyGen.init(JAlgorithmParameterSpec(LSpec));
   Result := LKeyGen.generateKey;
Finally
   LPaddings.Free;
   LModes.Free;
   End;
End;

Function TNeoAndroidSecureStorageProvider.ToJavaBytes(Const aBytes : TBytes) : TJavaArray<Byte>;
Begin
Result := TJavaArray<Byte>.Create(Length(aBytes));
If Length(aBytes) > 0 Then
   Move(aBytes[0], Result.Data^, Length(aBytes));
End;

Function TNeoAndroidSecureStorageProvider.FromJavaBytes(Const aArr : TJavaArray<Byte>) : TBytes;
Begin
If (aArr = Nil) Or (aArr.Length = 0) Then
   Begin
   SetLength(Result, 0);
   Exit;
   End;
SetLength(Result, aArr.Length);
Move(aArr.Data^, Result[0], aArr.Length);
End;

Function TNeoAndroidSecureStorageProvider.WriteBytes(Const aNamespace, aKey : String; Const aData : TBytes) : Boolean;
Var
   LKey       : JKey;
   LCipher    : JNeoCipher;
   LJPlain    : TJavaArray<Byte>;
   LJCipher   : TJavaArray<Byte>;
   LJIv       : TJavaArray<Byte>;
   LIvBytes   : TBytes;
   LCiphBytes : TBytes;
   LBlob      : TBytes;
   LEditor    : JSharedPreferences_Editor;
Begin
Result := False;
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   LKey := GetOrCreateKey(aNamespace);
   If LKey = Nil Then
      Exit;
   LCipher := TJNeoCipher.JavaClass.getInstance(StringToJString(cCipherTransform));
   LCipher.init(TJNeoCipher.JavaClass.ENCRYPT_MODE, LKey);

   LJPlain := ToJavaBytes(aData);
   Try
      LJCipher := LCipher.doFinal(LJPlain);
   Finally
      LJPlain.Free;
      End;

   LJIv := LCipher.getIV;
   LIvBytes   := FromJavaBytes(LJIv);
   LCiphBytes := FromJavaBytes(LJCipher);

   SetLength(LBlob, 1 + Length(LIvBytes) + Length(LCiphBytes));
   LBlob[0] := Byte(Length(LIvBytes));
   If Length(LIvBytes) > 0 Then
      Move(LIvBytes[0], LBlob[1], Length(LIvBytes));
   If Length(LCiphBytes) > 0 Then
      Move(LCiphBytes[0], LBlob[1 + Length(LIvBytes)], Length(LCiphBytes));

   LEditor := GetPrefs(aNamespace).edit;
   LEditor.putString(StringToJString(aKey), StringToJString(TNetEncoding.Base64.EncodeBytesToString(LBlob)));
   LEditor.apply;
   Result := True;
Except
   Result := False;
   End;
FLock.Leave;
End;

Function TNeoAndroidSecureStorageProvider.ReadBytes(Const aNamespace, aKey : String; Out aData : TBytes) : Boolean;
Var
   LPrefs     : JSharedPreferences;
   LB64       : JString;
   LBlob      : TBytes;
   LIvLen     : Integer;
   LIvBytes   : TBytes;
   LCiphBytes : TBytes;
   LKey       : JKey;
   LCipher    : JNeoCipher;
   LJIv       : TJavaArray<Byte>;
   LJCiph     : TJavaArray<Byte>;
   LJPlain    : TJavaArray<Byte>;
   LGcmSpec   : JNeoGCMParameterSpec;
Begin
Result := False;
SetLength(aData, 0);
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   LPrefs := GetPrefs(aNamespace);
   If Not LPrefs.contains(StringToJString(aKey)) Then
      Exit;
   LB64 := LPrefs.getString(StringToJString(aKey), Nil);
   If LB64 = Nil Then
      Exit;
   LBlob := TNetEncoding.Base64.DecodeStringToBytes(JStringToString(LB64));
   If Length(LBlob) < 2 Then
      Exit;
   LIvLen := LBlob[0];
   If (LIvLen <= 0) Or ((1 + LIvLen) > Length(LBlob)) Then
      Exit;

   SetLength(LIvBytes, LIvLen);
   Move(LBlob[1], LIvBytes[0], LIvLen);
   SetLength(LCiphBytes, Length(LBlob) - 1 - LIvLen);
   If Length(LCiphBytes) > 0 Then
      Move(LBlob[1 + LIvLen], LCiphBytes[0], Length(LCiphBytes));

   LKey := GetOrCreateKey(aNamespace);
   If LKey = Nil Then
      Exit;

   LCipher := TJNeoCipher.JavaClass.getInstance(StringToJString(cCipherTransform));
   LJIv    := ToJavaBytes(LIvBytes);
   LJCiph  := ToJavaBytes(LCiphBytes);
   Try
      LGcmSpec := TJNeoGCMParameterSpec.JavaClass.init(cGcmTagBits, LJIv);
      LCipher.init(TJNeoCipher.JavaClass.DECRYPT_MODE, LKey, JAlgorithmParameterSpec(LGcmSpec));
      LJPlain := LCipher.doFinal(LJCiph);
      aData   := FromJavaBytes(LJPlain);
      Result  := True;
   Finally
      LJCiph.Free;
      LJIv.Free;
      End;
Except
   SetLength(aData, 0);
   Result := False;
   End;
FLock.Leave;
End;

Function TNeoAndroidSecureStorageProvider.Contains(Const aNamespace, aKey : String) : Boolean;
Begin
If Trim(aKey) = '' Then
   Exit(False);
FLock.Enter;
Try
   Result := GetPrefs(aNamespace).contains(StringToJString(aKey));
Finally
   FLock.Leave;
   End;
End;

Function TNeoAndroidSecureStorageProvider.Remove(Const aNamespace, aKey : String) : Boolean;
Var
   LEditor : JSharedPreferences_Editor;
Begin
Result := False;
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   LEditor := GetPrefs(aNamespace).edit;
   LEditor.remove(StringToJString(aKey));
   LEditor.apply;
   Result := True;
Except
   Result := False;
   End;
FLock.Leave;
End;

Function TNeoAndroidSecureStorageProvider.Clear(Const aNamespace : String) : Boolean;
Var
   LEditor : JSharedPreferences_Editor;
Begin
Result := False;
FLock.Enter;
Try
   LEditor := GetPrefs(aNamespace).edit;
   LEditor.clear;
   LEditor.apply;
   Result := True;
Except
   Result := False;
   End;
FLock.Leave;
End;

{$ENDIF}

End.
