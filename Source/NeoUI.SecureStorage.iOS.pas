{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.SecureStorage.iOS;

Interface

{$IFDEF IOS}

Uses
   System.SysUtils,
   System.SyncObjs,
   Macapi.CoreFoundation,
   Macapi.Helpers,
   iOSapi.Foundation,
   iOSapi.Security,
   NeoUI.Interfaces;

Type
   TNeoiOSSecureStorageProvider = Class(TInterfacedObject, INeoSecureStorageProvider)
   Private
      FLock : TCriticalSection;
      Function ServiceName(Const aNamespace : String) : NSString;
      Function BuildBaseQuery(Const aNamespace, aKey : String) : NSMutableDictionary;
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

{$IFDEF IOS}

{ TNeoiOSSecureStorageProvider }

Constructor TNeoiOSSecureStorageProvider.Create;
Begin
Inherited Create;
FLock := TCriticalSection.Create;
End;

Destructor TNeoiOSSecureStorageProvider.Destroy;
Begin
FLock.Free;
Inherited Destroy;
End;

Function TNeoiOSSecureStorageProvider.ServiceName(Const aNamespace : String) : NSString;
Var
   LBundleId : String;
Begin
LBundleId := NSStrToStr(TNSBundle.Wrap(TNSBundle.OCClass.mainBundle).bundleIdentifier);
If LBundleId = '' Then
   LBundleId := 'NeoUI.App';
Result := StrToNSStr(LBundleId + '.' + aNamespace);
End;

Function TNeoiOSSecureStorageProvider.BuildBaseQuery(Const aNamespace, aKey : String) : NSMutableDictionary;
Begin
Result := TNSMutableDictionary.Create;
Result.setObject(kSecClassGenericPassword, Pointer(kSecClass));
Result.setObject((ServiceName(aNamespace) As ILocalObject).GetObjectID, Pointer(kSecAttrService));
If aKey <> '' Then
   Result.setObject((StrToNSStr(aKey) As ILocalObject).GetObjectID, Pointer(kSecAttrAccount));
End;

Function TNeoiOSSecureStorageProvider.WriteBytes(Const aNamespace, aKey : String; Const aData : TBytes) : Boolean;
Var
   LQuery  : NSMutableDictionary;
   LNSData : NSData;
   LStatus : OSStatus;
Begin
Result := False;
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   Remove(aNamespace, aKey);
   LQuery := BuildBaseQuery(aNamespace, aKey);
   Try
      If Length(aData) > 0 Then
         LNSData := TNSData.Wrap(TNSData.OCClass.dataWithBytes(@aData[0], Length(aData)))
      Else
         LNSData := TNSData.Wrap(TNSData.OCClass.data);
      LQuery.setObject((LNSData As ILocalObject).GetObjectID, Pointer(kSecValueData));
      LQuery.setObject(kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly, Pointer(kSecAttrAccessible));
      LStatus := SecItemAdd((LQuery As ILocalObject).GetObjectID, Nil);
      Result  := (LStatus = errSecSuccess);
   Finally
      LQuery.release;
      End;
Finally
   FLock.Leave;
   End;
End;

Function TNeoiOSSecureStorageProvider.ReadBytes(Const aNamespace, aKey : String; Out aData : TBytes) : Boolean;
Var
   LQuery  : NSMutableDictionary;
   LOutRef : CFTypeRef;
   LNSData : NSData;
   LStatus : OSStatus;
Begin
Result := False;
SetLength(aData, 0);
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   LQuery := BuildBaseQuery(aNamespace, aKey);
   Try
      LQuery.setObject(Pointer(kCFBooleanTrue), Pointer(kSecReturnData));
      LQuery.setObject(kSecMatchLimitOne, Pointer(kSecMatchLimit));
      LOutRef := Nil;
      LStatus := SecItemCopyMatching((LQuery As ILocalObject).GetObjectID, @LOutRef);
      If (LStatus = errSecSuccess) And (LOutRef <> Nil) Then
         Try
            LNSData := TNSData.Wrap(LOutRef);
            SetLength(aData, LNSData.length);
            If LNSData.length > 0 Then
               Move(LNSData.bytes^, aData[0], LNSData.length);
            Result := True;
         Finally
            CFRelease(LOutRef);
            End;
   Finally
      LQuery.release;
      End;
Finally
   FLock.Leave;
   End;
End;

Function TNeoiOSSecureStorageProvider.Contains(Const aNamespace, aKey : String) : Boolean;
Var
   LQuery  : NSMutableDictionary;
   LStatus : OSStatus;
Begin
Result := False;
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   LQuery := BuildBaseQuery(aNamespace, aKey);
   Try
      LQuery.setObject(kSecMatchLimitOne, Pointer(kSecMatchLimit));
      LStatus := SecItemCopyMatching((LQuery As ILocalObject).GetObjectID, Nil);
      Result  := (LStatus = errSecSuccess);
   Finally
      LQuery.release;
      End;
Finally
   FLock.Leave;
   End;
End;

Function TNeoiOSSecureStorageProvider.Remove(Const aNamespace, aKey : String) : Boolean;
Var
   LQuery  : NSMutableDictionary;
   LStatus : OSStatus;
Begin
Result := False;
If Trim(aKey) = '' Then
   Exit;
FLock.Enter;
Try
   LQuery := BuildBaseQuery(aNamespace, aKey);
   Try
      LStatus := SecItemDelete((LQuery As ILocalObject).GetObjectID);
      Result  := (LStatus = errSecSuccess);
   Finally
      LQuery.release;
      End;
Finally
   FLock.Leave;
   End;
End;

Function TNeoiOSSecureStorageProvider.Clear(Const aNamespace : String) : Boolean;
Var
   LQuery  : NSMutableDictionary;
   LStatus : OSStatus;
Begin
FLock.Enter;
Try
   LQuery := BuildBaseQuery(aNamespace, '');
   Try
      LStatus := SecItemDelete((LQuery As ILocalObject).GetObjectID);
      Result  := (LStatus = errSecSuccess) Or (LStatus = errSecItemNotFound);
   Finally
      LQuery.release;
      End;
Finally
   FLock.Leave;
   End;
End;

{$ENDIF}

End.
