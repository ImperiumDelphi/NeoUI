{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.SecureStorage;

Interface

Uses
   System.SysUtils,
   NeoUI.Interfaces;

Type
   TNeoSecureScope = Record
   Private
      FProvider  : INeoSecureStorageProvider;
      FNamespace : String;
   Public
      Class Function Create(Const aProvider : INeoSecureStorageProvider; Const aNamespace : String) : TNeoSecureScope; Static;
      Function SetString (Const aKey, aValue : String) : TNeoSecureScope;
      Function GetString (Const aKey : String; Const aDefault : String = '') : String;
      Function SetInteger(Const aKey : String; Const aValue : Integer) : TNeoSecureScope;
      Function GetInteger(Const aKey : String; Const aDefault : Integer = 0) : Integer;
      Function SetBoolean(Const aKey : String; Const aValue : Boolean) : TNeoSecureScope;
      Function GetBoolean(Const aKey : String; Const aDefault : Boolean = False) : Boolean;
      Function SetBytes  (Const aKey : String; Const aValue : TBytes) : TNeoSecureScope;
      Function GetBytes  (Const aKey : String) : TBytes;
      Function Contains  (Const aKey : String) : Boolean;
      Function Remove    (Const aKey : String) : Boolean;
      Function Clear : Boolean;
   End;

   TNeoSecureStorage = Class
   Private
      FProvider : INeoSecureStorageProvider;
      Function CreateProvider : INeoSecureStorageProvider;
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Function Namespace (Const aName : String) : TNeoSecureScope;
      Function SetString (Const aKey, aValue : String) : TNeoSecureStorage;
      Function GetString (Const aKey : String; Const aDefault : String = '') : String;
      Function SetInteger(Const aKey : String; Const aValue : Integer) : TNeoSecureStorage;
      Function GetInteger(Const aKey : String; Const aDefault : Integer = 0) : Integer;
      Function SetBoolean(Const aKey : String; Const aValue : Boolean) : TNeoSecureStorage;
      Function GetBoolean(Const aKey : String; Const aDefault : Boolean = False) : Boolean;
      Function SetBytes  (Const aKey : String; Const aValue : TBytes) : TNeoSecureStorage;
      Function GetBytes  (Const aKey : String) : TBytes;
      Function Contains  (Const aKey : String) : Boolean;
      Function Remove    (Const aKey : String) : Boolean;
      Function Clear : Boolean;
   End;

   { Fachada estática direta (alternativa a Hardware.SecureStorage) }
   SecureStorage = Class
   Private
      Class Var FInstance : TNeoSecureStorage;
      Class Function Current : TNeoSecureStorage; Static;
   Public
      Class Function Namespace (Const aName : String) : TNeoSecureScope; Static;
      Class Function SetString (Const aKey, aValue : String) : TNeoSecureStorage; Static;
      Class Function GetString (Const aKey : String; Const aDefault : String = '') : String; Static;
      Class Function SetInteger(Const aKey : String; Const aValue : Integer) : TNeoSecureStorage; Static;
      Class Function GetInteger(Const aKey : String; Const aDefault : Integer = 0) : Integer; Static;
      Class Function SetBoolean(Const aKey : String; Const aValue : Boolean) : TNeoSecureStorage; Static;
      Class Function GetBoolean(Const aKey : String; Const aDefault : Boolean = False) : Boolean; Static;
      Class Function SetBytes  (Const aKey : String; Const aValue : TBytes) : TNeoSecureStorage; Static;
      Class Function GetBytes  (Const aKey : String) : TBytes; Static;
      Class Function Contains  (Const aKey : String) : Boolean; Static;
      Class Function Remove    (Const aKey : String) : Boolean; Static;
      Class Function Clear : Boolean; Static;
      Class Procedure Release; Static;
   End;

Implementation

Uses
   {$IFDEF MSWINDOWS}
   NeoUI.SecureStorage.Windows;
   {$ENDIF}
   {$IFDEF ANDROID}
   NeoUI.SecureStorage.Android;
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.SecureStorage.iOS;
   {$ENDIF}

Const
   cDefaultNamespace = 'default';

Function NormalizeNamespace(Const aName : String) : String;
Begin
Result := Trim(aName);
If Result = '' Then
   Result := cDefaultNamespace;
End;

{ TNeoSecureScope }

Class Function TNeoSecureScope.Create(Const aProvider : INeoSecureStorageProvider; Const aNamespace : String) : TNeoSecureScope;
Begin
Result.FProvider  := aProvider;
Result.FNamespace := NormalizeNamespace(aNamespace);
End;

Function TNeoSecureScope.SetString(Const aKey, aValue : String) : TNeoSecureScope;
Begin
If FProvider <> Nil Then
   FProvider.WriteBytes(FNamespace, aKey, TEncoding.UTF8.GetBytes(aValue));
Result := Self;
End;

Function TNeoSecureScope.GetString(Const aKey, aDefault : String) : String;
Var
   LBytes : TBytes;
Begin
If (FProvider <> Nil) And FProvider.ReadBytes(FNamespace, aKey, LBytes) Then
   Result := TEncoding.UTF8.GetString(LBytes)
Else
   Result := aDefault;
End;

Function TNeoSecureScope.SetInteger(Const aKey : String; Const aValue : Integer) : TNeoSecureScope;
Begin
Result := SetString(aKey, IntToStr(aValue));
End;

Function TNeoSecureScope.GetInteger(Const aKey : String; Const aDefault : Integer) : Integer;
Var
   LStr : String;
Begin
LStr := GetString(aKey, '');
If Not TryStrToInt(LStr, Result) Then
   Result := aDefault;
End;

Function TNeoSecureScope.SetBoolean(Const aKey : String; Const aValue : Boolean) : TNeoSecureScope;
Begin
If aValue Then
   Result := SetString(aKey, '1')
Else
   Result := SetString(aKey, '0');
End;

Function TNeoSecureScope.GetBoolean(Const aKey : String; Const aDefault : Boolean) : Boolean;
Var
   LStr : String;
Begin
LStr := GetString(aKey, '');
If LStr = '1' Then
   Result := True
Else If LStr = '0' Then
   Result := False
Else
   Result := aDefault;
End;

Function TNeoSecureScope.SetBytes(Const aKey : String; Const aValue : TBytes) : TNeoSecureScope;
Begin
If FProvider <> Nil Then
   FProvider.WriteBytes(FNamespace, aKey, aValue);
Result := Self;
End;

Function TNeoSecureScope.GetBytes(Const aKey : String) : TBytes;
Begin
SetLength(Result, 0);
If FProvider <> Nil Then
   FProvider.ReadBytes(FNamespace, aKey, Result);
End;

Function TNeoSecureScope.Contains(Const aKey : String) : Boolean;
Begin
Result := (FProvider <> Nil) And FProvider.Contains(FNamespace, aKey);
End;

Function TNeoSecureScope.Remove(Const aKey : String) : Boolean;
Begin
Result := (FProvider <> Nil) And FProvider.Remove(FNamespace, aKey);
End;

Function TNeoSecureScope.Clear : Boolean;
Begin
Result := (FProvider <> Nil) And FProvider.Clear(FNamespace);
End;

{ TNeoSecureStorage }

Constructor TNeoSecureStorage.Create;
Begin
Inherited Create;
FProvider := CreateProvider;
End;

Destructor TNeoSecureStorage.Destroy;
Begin
FProvider := Nil;
Inherited Destroy;
End;

Function TNeoSecureStorage.CreateProvider : INeoSecureStorageProvider;
Begin
Result := Nil;
{$IFDEF MSWINDOWS}
Result := TNeoWindowsSecureStorageProvider.Create;
{$ENDIF}
{$IFDEF ANDROID}
Result := TNeoAndroidSecureStorageProvider.Create;
{$ENDIF}
{$IFDEF IOS}
Result := TNeoiOSSecureStorageProvider.Create;
{$ENDIF}
End;

Function TNeoSecureStorage.Namespace(Const aName : String) : TNeoSecureScope;
Begin
Result := TNeoSecureScope.Create(FProvider, aName);
End;

Function TNeoSecureStorage.SetString(Const aKey, aValue : String) : TNeoSecureStorage;
Begin
Namespace(cDefaultNamespace).SetString(aKey, aValue);
Result := Self;
End;

Function TNeoSecureStorage.GetString(Const aKey, aDefault : String) : String;
Begin
Result := Namespace(cDefaultNamespace).GetString(aKey, aDefault);
End;

Function TNeoSecureStorage.SetInteger(Const aKey : String; Const aValue : Integer) : TNeoSecureStorage;
Begin
Namespace(cDefaultNamespace).SetInteger(aKey, aValue);
Result := Self;
End;

Function TNeoSecureStorage.GetInteger(Const aKey : String; Const aDefault : Integer) : Integer;
Begin
Result := Namespace(cDefaultNamespace).GetInteger(aKey, aDefault);
End;

Function TNeoSecureStorage.SetBoolean(Const aKey : String; Const aValue : Boolean) : TNeoSecureStorage;
Begin
Namespace(cDefaultNamespace).SetBoolean(aKey, aValue);
Result := Self;
End;

Function TNeoSecureStorage.GetBoolean(Const aKey : String; Const aDefault : Boolean) : Boolean;
Begin
Result := Namespace(cDefaultNamespace).GetBoolean(aKey, aDefault);
End;

Function TNeoSecureStorage.SetBytes(Const aKey : String; Const aValue : TBytes) : TNeoSecureStorage;
Begin
Namespace(cDefaultNamespace).SetBytes(aKey, aValue);
Result := Self;
End;

Function TNeoSecureStorage.GetBytes(Const aKey : String) : TBytes;
Begin
Result := Namespace(cDefaultNamespace).GetBytes(aKey);
End;

Function TNeoSecureStorage.Contains(Const aKey : String) : Boolean;
Begin
Result := Namespace(cDefaultNamespace).Contains(aKey);
End;

Function TNeoSecureStorage.Remove(Const aKey : String) : Boolean;
Begin
Result := Namespace(cDefaultNamespace).Remove(aKey);
End;

Function TNeoSecureStorage.Clear : Boolean;
Begin
Result := Namespace(cDefaultNamespace).Clear;
End;

{ SecureStorage }

Class Function SecureStorage.Current : TNeoSecureStorage;
Begin
If FInstance = Nil Then
   FInstance := TNeoSecureStorage.Create;
Result := FInstance;
End;

Class Function SecureStorage.Namespace(Const aName : String) : TNeoSecureScope;
Begin
Result := Current.Namespace(aName);
End;

Class Function SecureStorage.SetString(Const aKey, aValue : String) : TNeoSecureStorage;
Begin
Result := Current.SetString(aKey, aValue);
End;

Class Function SecureStorage.GetString(Const aKey, aDefault : String) : String;
Begin
Result := Current.GetString(aKey, aDefault);
End;

Class Function SecureStorage.SetInteger(Const aKey : String; Const aValue : Integer) : TNeoSecureStorage;
Begin
Result := Current.SetInteger(aKey, aValue);
End;

Class Function SecureStorage.GetInteger(Const aKey : String; Const aDefault : Integer) : Integer;
Begin
Result := Current.GetInteger(aKey, aDefault);
End;

Class Function SecureStorage.SetBoolean(Const aKey : String; Const aValue : Boolean) : TNeoSecureStorage;
Begin
Result := Current.SetBoolean(aKey, aValue);
End;

Class Function SecureStorage.GetBoolean(Const aKey : String; Const aDefault : Boolean) : Boolean;
Begin
Result := Current.GetBoolean(aKey, aDefault);
End;

Class Function SecureStorage.SetBytes(Const aKey : String; Const aValue : TBytes) : TNeoSecureStorage;
Begin
Result := Current.SetBytes(aKey, aValue);
End;

Class Function SecureStorage.GetBytes(Const aKey : String) : TBytes;
Begin
Result := Current.GetBytes(aKey);
End;

Class Function SecureStorage.Contains(Const aKey : String) : Boolean;
Begin
Result := Current.Contains(aKey);
End;

Class Function SecureStorage.Remove(Const aKey : String) : Boolean;
Begin
Result := Current.Remove(aKey);
End;

Class Function SecureStorage.Clear : Boolean;
Begin
Result := Current.Clear;
End;

Class Procedure SecureStorage.Release;
Begin
FreeAndNil(FInstance);
End;

Initialization

Finalization
SecureStorage.Release;

End.
