{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.CoreIcon;

interface

uses
   System.SysUtils, System.Classes, System.Types, System.UITypes, System.Generics.Collections, System.SyncObjs,
   FMX.Types, FMX.Controls, FMX.Objects, FMX.Graphics, FMX.StdCtrls,
   System.Skia,
   FMX.Skia,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.CoreControl;

Type

{$M+}
   { TNeoSimpleXMLReader - Optimized for simple SVG Path extraction }
   TNeoSimpleXMLReader = Class
   Private
      FXMLLines      : TStringList;
      FXMLAttributes : TStringList;
      FXMLText       : String;
      Procedure SetXMLText(Const Value : String);
   Public
      Constructor Create(aXML : String);
      Destructor Destroy; Override;
      Function GetAttribute (Const aName    : String) : String;
      Function GetElement   (aElement       : String) : String;
      Function GetAttributes(aElement       : String) : TStringList;
      Procedure SetElement  (aElement       : String);
      Property Text : String Read FXMLText Write SetXMLText;
   End;

   TNeoIconSource = (isFramework, isProject, isAll);

   TNeoCollectionIcons = Class;

   { TNeoIconRegistry - Global Manager for Icon Resources }
   TNeoIconRegistry = Class
   Private
      FCache     : TDictionary<String, String>;
      FPathCache : TDictionary<String, ISkPath>;
      FSources   : TDictionary<String, TNeoIconSource>;
      FNames     : TList<String>;
      FLock      : TCriticalSection;
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Class Function Instance : TNeoIconRegistry;
      Procedure RegisterIcon       (Const aName, aSVGContent : String; aSource : TNeoIconSource = isProject);
      Procedure UnregisterIcon     (Const aName : String);
      { Substitui todos os icones isProject pela lista informada (IDE + runtime) }
      Procedure SyncProjectIcons   (aIcons : TNeoCollectionIcons);
      Function GetInternalIcon     (Const aName : String) : String;
      Function GetInternalPath     (Const aName : String) : ISkPath;
      Function GetIconNames        : TList<String>;
      Function GetIconNamesBySource(aSource : TNeoIconSource) : TList<String>;
   End;

   TNeoCoreIcon = Class;
   TNeoIconDefinitions = Class;

   { TNeoIconDefBuilder<T> - Fluent API Genérica para Icon Settings }
   TNeoIconDefBuilder<T : Class> = Class
   Private
      FOwner   : T;
      FIconDef : TNeoIconDefinitions;
   Public
      Constructor Create(aOwner : T; aIconDef : TNeoIconDefinitions);
      Function Name   (Const aValue : String)      : TNeoIconDefBuilder<T>;
      Function Color       (Const aValue : TAlphaColor) : TNeoIconDefBuilder<T>;
      Function Thickness   (Const aValue : Single)      : TNeoIconDefBuilder<T>;
      Function StrokeColor (Const aValue : TAlphaColor) : TNeoIconDefBuilder<T>;
      Function Angle       (Const aValue : Single)      : TNeoIconDefBuilder<T>;
      Function Size   (Const aValue : Single)      : TNeoIconDefBuilder<T>;
      Function Flip                                : TNeoFlipPicker<TNeoIconDefBuilder<T>>;
      Function FlipHorizontal                      : TNeoIconDefBuilder<T>;
      Function FlipVertical                        : TNeoIconDefBuilder<T>;
      Function FlipNone                            : TNeoIconDefBuilder<T>;
      Function Done : T;
   End;

   { TNeoIconDefinitions - Property Grouping for Object Inspector }
   TNeoIconDefinitions = Class(TObject)
   Private
      FName        : String;
      FAngle       : Single;
      FColor       : TAlphaColor;
      FThickness : Single;
      FStrokeColor : TAlphaColor;
      FSize        : Single;
      FOnChanged   : TNotifyEvent;
      FThemeColorLocked      : Boolean;
      FThemeStrokeLocked     : Boolean;
      FThemeThicknessLocked: Boolean;
      FThemeSizeLocked       : Boolean;
      FFlip        : TNeoFlip;
      Procedure SetPropAngle      (Const Value : Single);
      Procedure SetPropColor       (Const Value : TAlphaColor);
      Procedure SetPropThickness(Const Value : Single);
      Procedure SetPropStrokeColor(Const Value : TAlphaColor);
      Procedure SetPropSize        (Const Value : Single);
      Procedure SetPropName       (Const Value : String);
      Procedure SetPropFlip       (Const Value : TNeoFlip);
   Protected
      FOwner     : TNeoCoreControl;
      Procedure DoChange; Virtual;
   Public
      Constructor Create(aOwner : TNeoCoreControl); Virtual;
      // Fluent API
      Function Assign(aSrc : TObject)                : TNeoIconDefinitions;
      Function Name      (Const Value : String)      : TNeoIconDefinitions;
      Function Color       (Const Value : TAlphaColor) : TNeoIconDefinitions;
      Function Thickness   (Const Value : Single)      : TNeoIconDefinitions;
      Function StrokeColor (Const Value : TAlphaColor) : TNeoIconDefinitions;
      Function Angle       (Const Value : Single)      : TNeoIconDefinitions;
      Function Size      (Const Value : Single)      : TNeoIconDefinitions;
      Function Flip                                  : TNeoFlipPicker<TNeoIconDefinitions>;
      Function FlipHorizontal                        : TNeoIconDefinitions;
      Function FlipVertical                          : TNeoIconDefinitions;
      Function FlipNone                              : TNeoIconDefinitions;
      Function Done                                  : TNeoCoreControl; Virtual;
      Property OnChanged : TNotifyEvent     Read FOnChanged Write FOnChanged;
      Property PropThemeColorLocked       : Boolean Read FThemeColorLocked;
      Property PropThemeStrokeLocked     : Boolean Read FThemeStrokeLocked;
      Property PropThemeThicknessLocked  : Boolean Read FThemeThicknessLocked;
      Property PropThemeSizeLocked       : Boolean Read FThemeSizeLocked;
      Procedure ApplyThemeIcon(Const aIcon : TNeoIconSpec);
      Procedure ClearThemeLocks;
      Property Icon      : TNeoCoreControl   Read FOwner;
      Property PropName        : String      Read FName        Write SetPropName;
      Property PropSize        : Single      Read FSize        Write SetPropSize;
      Property PropFlip        : TNeoFlip     Read FFlip        Write SetPropFlip;
      Property PropColor       : TAlphaColor Read FColor       Write SetPropColor;
      Property PropThickness   : Single      Read FThickness   Write SetPropThickness;
      Property PropStrokeColor : TAlphaColor Read FStrokeColor Write SetPropStrokeColor;
      Property PropAngle       : Single      Read FAngle       Write SetPropAngle;
   End;

   { Quem tem .Icon entrega a definição que o builder já grava. }
   INeoDSLIcon = interface
      ['{C0E10009-5A10-4E21-9B01-000000000009}']
      Function DSLIcon : TNeoIconDefinitions;
   End;

   { TNeoCoreIcon - The Visual Component }
   [ComponentPlatformsAttribute(pidAllPlatforms)]
   TNeoCoreIcon = Class(TNeoCoreControl, INeoDSLIcon)
   Private
      FIconDef      : TNeoIconDefinitions;
      FPath         : ISkPath;
      Procedure SetPropIcon(Const Value : TNeoIconDefinitions);
      Procedure LoadIcon  (Const aName : String);
      Procedure InvalidateBuffer;
      Procedure IconChanged(Sender : TObject);
   Protected
      FAssetPath : ISkPath;
      Procedure UpdateAsset; Virtual;
      Procedure Resize; Override;
   Public
      Constructor Create; Override;
      Destructor Destroy; Override;
      { Métodos fluentes — Estilo Flutter — retornam Builder }
      Function Icon : TNeoIconDefBuilder<TNeoCoreIcon>;
      Function DSLIcon : TNeoIconDefinitions;
      Procedure Redraw;
      Procedure PaintBackground(const aCanvas : ISkCanvas); Override;
      Class Function  GetIconPath (Const aName : String) : ISKPath;
      Class Function  GetAsset    (Const aDef : TNeoIconDefinitions; Const aRect : TRectF; Const aPath : ISKPath = Nil) : ISKPath;
      Class Procedure DrawIcon     (Const aCanvas : ISkCanvas; Const aDef : TNeoIconDefinitions; Const aRect : TRectF; Const aPath : ISKPath = Nil; Const aOpacity : Single = 1);
      Class Procedure DrawIconPath (Const aCanvas : ISkCanvas; Const aPath : ISKPath; Const aColor : TAlphaColor; Const aOpacity : Single = 1; Const aThickness : Single = 0; Const aStrokeColor : TAlphaColor = TAlphaColors.Null; Const aShader : ISkShader = Nil);
      Class Function  GetIconImage(Const aDef : TNeoIconDefinitions; Const aSize : Single; Const aScale : Single = 1) : TBitmap;
      Property PropIcon : TNeoIconDefinitions Read FIconDef Write SetPropIcon;
      Property PropAlign;
      Property PropAnchors;
      Property PropEnabled;
      Property PropHeight;
      Property PropHitTest;
      Property PropMargins;
      Property PropOpacity;
      Property PropPadding;
      Property PropVisible;
      Property PropWidth;
   End;

   TNeoIconItem = Class(TCollectionItem)
   Private
      FName : String;
      FSVG  : String;
      Procedure SetPropName(Const aValue : String);
      Procedure SetPropSVG (Const aValue : String);
   Protected
      Function GetDisplayName : String; Override;
   Public
      Procedure Assign(aSource : TPersistent); Override;
   Published
      Property PropName : String Read FName Write SetPropName;
      Property PropSVG  : String Read FSVG  Write SetPropSVG;
   End;

   { TNeoCollectionIcons - Compatibility Wrapper for Legacy Code }
   { This class provides backward compatibility by wrapping TNeoIconRegistry }
   TNeoCollectionIcons = Class(TOwnedCollection)
   Private
      Function GetCount(aSource : TNeoIconSource = isProject) : Integer;
      function GetCountAll: Integer;
      function GetCountFramework: Integer;
      function GetCountProject: Integer;
      Function  GetItem(aIndex : Integer) : TNeoIconItem;
      Procedure SetItem(aIndex : Integer; Const aValue : TNeoIconItem);
   Public
      Constructor Create(aOwner : TPersistent);
      Procedure Assign(aSource : TPersistent); Override;
      Function  Add : TNeoIconItem; Overload;
      Procedure Add   (Const aName, aSVGContent : String); Overload;
      Procedure Remove(Const aName : String);
      Procedure Clear;
      Procedure ClearIconList;  // Compatibility method
      Procedure SyncToRegistry;
      Function GetIcon(Const aName : String) : String;
      Function GetNames : TList<String>;
      Function GetListIcons : TNeoCollectionIcons;  // Compatibility method
      Procedure SetListIcons(Const Value : TNeoCollectionIcons);  // Compatibility method
      Property Items[Index : Integer] : TNeoIconItem Read GetItem Write SetItem; Default;
      Property CountAll       : Integer  Read GetCountAll;
      Property CountFramework : Integer  Read GetCountFramework;
      Property CountProject   : Integer  Read GetCountProject;
   End;

{$M-}

   { Singleton Access }
   Function NeoIcons : TNeoIconRegistry;
   Function ISIcons  : TNeoIconRegistry; Inline;

implementation

Uses
   System.Math,
   System.Math.Vectors,
   NeoUI.Logs;

Var
   _GlobalIcons     : TNeoIconRegistry = Nil;
   _SharedIconPaint  : ISkPaint        = Nil;
   _SharedIconStroke : ISkPaint        = Nil;

Function NeoIcons : TNeoIconRegistry;
Begin
If _GlobalIcons = Nil Then
   _GlobalIcons := TNeoIconRegistry.Create;
Result := _GlobalIcons;
End;

Function ISIcons : TNeoIconRegistry;
Begin
Result := NeoIcons;
End;

{ TNeoSimpleXMLReader }

Constructor TNeoSimpleXMLReader.Create(aXML : String);
Begin
FXMLLines      := TStringList.Create;
FXMLAttributes := TStringList.Create;
Text           := aXML;
End;

Destructor TNeoSimpleXMLReader.Destroy;
Begin
FreeAndNil(FXMLLines);
FreeAndNil(FXMLAttributes);
Inherited;
End;

{ ============================================================================ }
{ TNeoIconDefBuilder<T> }
{ ============================================================================ }

Constructor TNeoIconDefBuilder<T>.Create(aOwner : T; aIconDef : TNeoIconDefinitions);
Begin
Inherited Create;
FOwner   := aOwner;
FIconDef := aIconDef;
End;

Function TNeoIconDefBuilder<T>.Name(Const aValue : String) : TNeoIconDefBuilder<T>;
Begin
FIconDef.Name(aValue);
Result := Self;
End;

Function TNeoIconDefBuilder<T>.Color(Const aValue : TAlphaColor) : TNeoIconDefBuilder<T>;
Begin
FIconDef.Color(aValue);
Result := Self;
End;

Function TNeoIconDefBuilder<T>.Thickness(Const aValue : Single) : TNeoIconDefBuilder<T>;
Begin
FIconDef.Thickness(aValue);
Result := Self;
End;

Function TNeoIconDefBuilder<T>.StrokeColor(Const aValue : TAlphaColor) : TNeoIconDefBuilder<T>;
Begin
FIconDef.StrokeColor(aValue);
Result := Self;
End;

Function TNeoIconDefBuilder<T>.Angle(Const aValue : Single) : TNeoIconDefBuilder<T>;
Begin
FIconDef.Angle(aValue);
Result := Self;
End;


Function TNeoIconDefBuilder<T>.Size(Const aValue : Single) : TNeoIconDefBuilder<T>;
Begin
FIconDef.Size(aValue);
Result := Self;
End;

Function TNeoIconDefBuilder<T>.Flip : TNeoFlipPicker<TNeoIconDefBuilder<T>>;
Begin
Result := TNeoFlipPicker<TNeoIconDefBuilder<T>>.Create(
   Procedure(aValue : TNeoFlip)
   Begin
   FIconDef.PropFlip := aValue;
   End, Self);
End;

Function TNeoIconDefBuilder<T>.FlipHorizontal : TNeoIconDefBuilder<T>;
Begin
FIconDef.FlipHorizontal;
Result := Self;
End;

Function TNeoIconDefBuilder<T>.FlipVertical : TNeoIconDefBuilder<T>;
Begin
FIconDef.FlipVertical;
Result := Self;
End;

Function TNeoIconDefBuilder<T>.FlipNone : TNeoIconDefBuilder<T>;
Begin
FIconDef.FlipNone;
Result := Self;
End;

Function TNeoIconDefBuilder<T>.Done : T;
Begin
Result := FOwner;
Free;
End;

Function TNeoCoreIcon.Icon : TNeoIconDefBuilder<TNeoCoreIcon>;
Begin
Result := TNeoIconDefBuilder<TNeoCoreIcon>.Create(Self, FIconDef);
End;

Function TNeoCoreIcon.DSLIcon : TNeoIconDefinitions;
Begin
Result := FIconDef;
End;

Procedure TNeoCoreIcon.Redraw;
Begin
UpdateAsset;
Invalidate(Self);
End;

Procedure TNeoSimpleXMLReader.SetElement(aElement : String);
Begin
GetAttributes(aElement);
End;

Procedure TNeoSimpleXMLReader.SetXMLText(Const Value : String);
Begin
FXMLText := Value;
// Simple normalization
FXMLText       := FXMLText.Replace('> ', '>').Replace(' <', '<');
FXMLText       := FXMLText.Replace('><', '>'#13#10'<');
FXMLLines.Text := FXMLText;
End;

Function TNeoSimpleXMLReader.GetAttribute(Const aName : String) : String;
Var
   I : Integer;
Begin
Result := '';
I      := FXMLAttributes.IndexOfName(aName);
If I <> -1 Then
   Result := FXMLAttributes.ValueFromIndex[I]; // Safer than manual parsing
End;

Function TNeoSimpleXMLReader.GetAttributes(aElement : String) : TStringList;
Var
   LElementStr : String;
   
   Function ExtractAttr(Const ALine : String) : Boolean;
   Var
      EqPos : Integer;
      Q1    : Integer;
      Q2    : Integer;
      I     : Integer;
      Key   : String;
      Val   : String;
      Temp  : String;
   Begin
   Temp   := ALine;
   Result := False;
   EqPos  := Temp.IndexOf('="');
   While EqPos > 0 Do
      Begin
      Key := Temp.Substring(0, EqPos).Trim;
      // Find start of key (space before it)
      I := Key.LastIndexOf(' ');
      If I >= 0 Then Key := Key.Substring(I + 1);

      Q1 := EqPos + 2;   
      Q2 := Temp.IndexOf('"', Q1);
      If Q2 > Q1 Then
         Begin
         Val := Temp.Substring(Q1, Q2 - Q1);
         FXMLAttributes.AddPair(Key, Val);
         // Remove processed part to find next
         Temp  := Temp.Substring(Q2 + 1);
         EqPos := Temp.IndexOf('="');
         End
      Else
         Break;
      End;
   End;

Begin
LElementStr := GetElement(aElement);
FXMLAttributes.Clear;
ExtractAttr(LElementStr);
Result := FXMLAttributes;
End;

Function TNeoSimpleXMLReader.GetElement(aElement : String) : String;
Var
   I    : Integer;
   LTag : String;
Begin
Result := '';
LTag   := '<' + aElement + ' ';
For I := 0 To FXMLLines.Count - 1 Do
   Begin
   If FXMLLines[I].Trim.StartsWith(LTag, True) Then // Case insensitive
      Begin
      Result := FXMLLines[I];
      Break;
      End;
   End;
End;

{ TNeoIconRegistry }

Constructor TNeoIconRegistry.Create;
Begin
FCache     := TDictionary<String, String>.Create;
FPathCache := TDictionary<String, ISkPath>.Create;
FSources   := TDictionary<String, TNeoIconSource>.Create;
FNames     := TList<String>.Create;
FLock      := TCriticalSection.Create;
End;

Destructor TNeoIconRegistry.Destroy;
Begin
FreeAndNil(FCache);
FreeAndNil(FPathCache);
FreeAndNil(FSources);
FreeAndNil(FLock);
FreeAndNil(FNames);
Inherited;
End;

Class Function TNeoIconRegistry.Instance : TNeoIconRegistry;
Begin
Result := NeoIcons;
End;

Procedure TNeoIconRegistry.RegisterIcon(Const aName, aSVGContent : String; aSource : TNeoIconSource = isProject);
Begin
FLock.Enter;
Try
   If Not FCache.ContainsKey(aName.ToLower) Then
      Begin
      FCache  .Add(aName.ToLower, aSVGContent);
      FSources.Add(aName.ToLower, aSource);
      FNames.Add(aName);
      End
   Else
      Begin
      FCache [aName.ToLower] := aSVGContent;
      FSources[aName.ToLower] := aSource;
      End;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoIconRegistry.SyncProjectIcons(aIcons : TNeoCollectionIcons);
Var
   LNames : TList<String>;
   Li, i  : Integer;
   LItem  : TNeoIconItem;
Begin
LNames := GetIconNamesBySource(isProject);
Try
   For i := 0 To LNames.Count - 1 Do
      UnregisterIcon(LNames[i]);
Finally
   LNames.Free;
   End;
If aIcons = Nil Then Exit;
For Li := 0 To aIcons.Count - 1 Do
   Begin
   LItem := aIcons.Items[Li];
   If LItem.PropName <> '' Then
      RegisterIcon(LItem.PropName, LItem.PropSVG, isProject);
   End;
End;

Procedure TNeoIconRegistry.UnregisterIcon(Const aName : String);
Var
   LNameLower : String;
   i          : Integer;
Begin
LNameLower := aName.ToLower;
FLock.Enter;
Try
   If FCache.ContainsKey(LNameLower) Then
      Begin
      FCache.Remove(LNameLower);
      FSources.Remove(LNameLower);
      FPathCache.Remove(LNameLower);
      For i := FNames.Count - 1 DownTo 0 Do
         Begin
         If FNames[i].ToLower = LNameLower Then
            Begin
            FNames.Delete(i);
            Break;
            End;
         End;
      End;
Finally
   FLock.Leave;
   End;
End;

Function TNeoIconRegistry.GetIconNames : TList<String>;
Begin
Result := FNames;
End;

Function TNeoIconRegistry.GetIconNamesBySource(aSource : TNeoIconSource) : TList<String>;
Var
   LName : String;
Begin
Result := TList<String>.Create;
FLock.Enter;
Try
   If aSource = isAll Then
      Result.AddRange(FNames)
   Else
      Begin
      For LName In FNames Do
         Begin
         If FSources[LName.ToLower] = aSource Then
            Result.Add(LName);
         End;
      End;
Finally
   FLock.Leave;
   End;
End;

Function TNeoIconRegistry.GetInternalIcon(Const aName : String) : String;
Begin
FLock.Enter;
Try
   If FCache.TryGetValue(aName.ToLower, Result) Then Exit;
   Result := '';
Finally
   FLock.Leave;
   End;
End;

Function TNeoIconRegistry.GetInternalPath(Const aName : String) : ISkPath;
Var
   LSVG       : String;
   LSVGPath   : String;
   LXML       : TNeoSimpleXMLReader;
   LNameLower : String;
Begin
Result     := Nil;
LNameLower := aName.ToLower;

FLock.Enter;
Try
   If FPathCache.TryGetValue(LNameLower, Result) Then Exit;
Finally
   FLock.Leave;
   End;

If LNameLower.StartsWith('svg://') Then
   Begin
   Try
      LSVGPath := aName.Substring(6);
      Result := TSkPath.Create(LSVGPath);
   Except
      Result := Nil;
      End;
   If Result <> Nil Then
      Begin
      FLock.Enter;
      Try
         FPathCache.AddOrSetValue(LNameLower, Result);
      Finally
         FLock.Leave;
         End;
      End;
   Exit;
   End;

FLock.Enter;
Try
   If Not FCache.TryGetValue(LNameLower, LSVG) Then Exit;
Finally
   FLock.Leave;
   End;

If LSVG.IsEmpty Then Exit;

If LSVG.Trim.StartsWith('<') Then
   Begin
   LXML := TNeoSimpleXMLReader.Create(LSVG);
   Try
      LXML.SetElement('svg');
      LSVGPath := LXML.GetAttribute('d');
      If LSVGPath.IsEmpty Then
         Begin
         LXML.SetElement('path');
         LSVGPath := LXML.GetAttribute('d');
         End;
      Result := TSkPath.Create(LSVGPath);
   Finally
      LXML.Free;
      End;
   End
Else
   Begin
   Try
      Result := TSkPath.Create(LSVG);
   Except
      Result := Nil;
      End;
   End;

If Result <> Nil Then
   Begin
   FLock.Enter;
   Try
      FPathCache.AddOrSetValue(LNameLower, Result);
   Finally
      FLock.Leave;
      End;
   End;
End;

{ TNeoIconDefinitions }

Constructor TNeoIconDefinitions.Create(aOwner : TNeoCoreControl);
Begin
Inherited Create;
FOwner   := aOwner;
FName    := '';
FColor       := TAlphaColorRec.Gray;
FThickness := 0;
FStrokeColor := TAlphaColors.Null;
FSize        := 1.0;
FAngle       := 0;
End;

Function TNeoIconDefinitions.Assign(aSrc : TObject) : TNeoIconDefinitions;
Begin
Result := Self;
If aSrc = Self Then Exit;
If aSrc Is TNeoIconDefinitions Then
   Begin
   FName        := TNeoIconDefinitions(aSrc).PropName;
   FColor       := TNeoIconDefinitions(aSrc).PropColor;
   FThickness := TNeoIconDefinitions(aSrc).PropThickness;
   FStrokeColor := TNeoIconDefinitions(aSrc).PropStrokeColor;
   FAngle       := TNeoIconDefinitions(aSrc).PropAngle;
   FFlip        := TNeoIconDefinitions(aSrc).PropFlip;
   FSize        := TNeoIconDefinitions(aSrc).PropSize;
   { Sem as travas, IconButton.FIconRender.Assign(FIconDef) perdia Color/Stroke
     e ApplyThemeIcon (papel Primary = branco) sobrescrevia a cor do DSL. }
   FThemeColorLocked       := TNeoIconDefinitions(aSrc).FThemeColorLocked;
   FThemeStrokeLocked      := TNeoIconDefinitions(aSrc).FThemeStrokeLocked;
   FThemeThicknessLocked := TNeoIconDefinitions(aSrc).FThemeThicknessLocked;
   FThemeSizeLocked        := TNeoIconDefinitions(aSrc).FThemeSizeLocked;
   DoChange;
   End;
End;

Procedure TNeoIconDefinitions.DoChange;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

function TNeoIconDefinitions.Done: TNeoCoreControl;
begin
Result := FOwner;
end;

Procedure TNeoIconDefinitions.SetPropAngle(Const Value : Single);
Begin
If FAngle <> Value Then
   Begin
   FAngle := Value;
   DoChange;
   End;
End;

Function TNeoIconDefinitions.Angle(Const Value : Single) : TNeoIconDefinitions;
Begin
Result := Self;
SetPropAngle(Value);
End;

Procedure TNeoIconDefinitions.SetPropColor(Const Value : TAlphaColor);
Begin
If FColor <> Value Then
   Begin
   FColor := Value;
   DoChange;
   End;
End;

procedure TNeoIconDefinitions.SetPropFlip(const Value: TNeoFlip);
begin
If FFlip <> Value Then
   Begin
   FFlip := Value;
   DoChange;
   End;
end;

Procedure TNeoIconDefinitions.ClearThemeLocks;
Begin
FThemeColorLocked     := False;
FThemeStrokeLocked    := False;
FThemeThicknessLocked := False;
FThemeSizeLocked      := False;
End;

Function TNeoIconDefinitions.Color(Const Value : TAlphaColor) : TNeoIconDefinitions;
Begin
Result := Self;
FThemeColorLocked := True;
If FColor = Value Then
   DoChange
Else
   SetPropColor(Value);
End;

Procedure TNeoIconDefinitions.SetPropThickness(Const Value : Single);
Begin
If FThickness <> Max(0, Value) Then
   Begin
   FThickness := Max(0, Value);
   If (FThickness = 0) And (Not FThemeStrokeLocked) Then
      FStrokeColor := TAlphaColors.Null;
   DoChange;
   End;
End;

Function TNeoIconDefinitions.Thickness(Const Value : Single) : TNeoIconDefinitions;
Var
   LVal : Single;
Begin
Result := Self;
FThemeThicknessLocked := True;
LVal := Max(0, Value);
If (LVal > 0) And (FStrokeColor = TAlphaColors.Null) And (Not FThemeStrokeLocked) Then
   FStrokeColor := FColor
Else If (LVal = 0) And (Not FThemeStrokeLocked) Then
   FStrokeColor := TAlphaColors.Null;
If FThickness = LVal Then
   DoChange
Else
   SetPropThickness(Value);
End;

Procedure TNeoIconDefinitions.SetPropStrokeColor(Const Value : TAlphaColor);
Begin
If FStrokeColor <> Value Then
   Begin
   FStrokeColor := Value;
   If (Value = TAlphaColors.Null) And (Not FThemeThicknessLocked) Then
      FThickness := 0;
   DoChange;
   End;
End;

Function TNeoIconDefinitions.StrokeColor(Const Value : TAlphaColor) : TNeoIconDefinitions;
Begin
Result := Self;
FThemeStrokeLocked := True;
If (Value = TAlphaColors.Null) And (Not FThemeThicknessLocked) Then
   FThickness := 0;
If FStrokeColor = Value Then
   DoChange
Else
   SetPropStrokeColor(Value);
End;

Procedure TNeoIconDefinitions.ApplyThemeIcon(Const aIcon : TNeoIconSpec);
Begin
If Not FThemeColorLocked Then
   SetPropColor(aIcon.Fill);
If Not FThemeStrokeLocked Then
   SetPropStrokeColor(aIcon.Stroke);
If Not FThemeThicknessLocked Then
   SetPropThickness(aIcon.Thickness);
If (Not FThemeSizeLocked) And (aIcon.Size > 0) And (aIcon.Size <= 1.0) Then
   SetPropSize(aIcon.Size);
End;

Function TNeoIconDefinitions.Flip : TNeoFlipPicker<TNeoIconDefinitions>;
Begin
Result := TNeoFlipPicker<TNeoIconDefinitions>.Create(
   Procedure(aValue : TNeoFlip)
   Begin
   SetPropFlip(aValue);
   End, Self);
End;

Function TNeoIconDefinitions.FlipHorizontal : TNeoIconDefinitions;
Begin
Result := Self;
SetPropFlip(TNeoFlip.ifHorizontal);
End;

Function TNeoIconDefinitions.FlipVertical : TNeoIconDefinitions;
Begin
Result := Self;
SetPropFlip(TNeoFlip.ifVertical);
End;

Function TNeoIconDefinitions.FlipNone : TNeoIconDefinitions;
Begin
Result := Self;
SetPropFlip(TNeoFlip.ifNone);
End;

Procedure TNeoIconDefinitions.SetPropSize(Const Value : Single);
Var
   LVal : Single;
Begin
LVal := Value;
If LVal > 1.0 Then
   LVal := LVal / 100.0;
LVal := EnsureRange(LVal, 0.0, 1.0);
If FSize <> LVal Then
   Begin
   FSize    := LVal;
   DoChange;
   End;
End;


Function TNeoIconDefinitions.Size(Const Value : Single) : TNeoIconDefinitions;
Var
   LOld : Single;
Begin
Result := Self;
FThemeSizeLocked := True;
LOld := FSize;
SetPropSize(Value);
If FSize = LOld Then
   DoChange;
End;

Procedure TNeoIconDefinitions.SetPropName(Const Value : String);
Begin
If FName <> Value Then
   Begin
   FName := Value;
   DoChange;
   End;
End;

Function TNeoIconDefinitions.Name(Const Value : String) : TNeoIconDefinitions;
Begin
Result := Self;
SetPropName(Value);
End;

{ TNeoCoreIcon }

Constructor TNeoCoreIcon.Create;
Begin
Inherited Create;
PropWidth                  := 24;
PropHeight                 := 24;
FIconDef                   := TNeoIconDefinitions.Create(Self);
// Só armazeno o callbeck depois do Create Base estar completo
LoadIcon(FIconDef.PropName);
FIconDef.OnChanged         := IconChanged;
End;

Destructor TNeoCoreIcon.Destroy;
Begin
FreeAndNil(FIconDef);
Inherited;
End;

Procedure TNeoCoreIcon.IconChanged(Sender : TObject);
Begin
LoadIcon(FIconDef.PropName);
InvalidateBuffer;
End;

Procedure TNeoCoreIcon.SetPropIcon(Const Value : TNeoIconDefinitions);
Begin
FIconDef.Assign(Value);
InvalidateBuffer;
End;

// -----------------------------------------------------------------------------
// Component Properties Implementation
// -----------------------------------------------------------------------------

Class Function TNeoCoreIcon.GetIconPath(Const aName : String) : ISkPath;
Begin
Result := NeoIcons.GetInternalPath(aName);
End;

Class Function TNeoCoreIcon.GetAsset(Const aDef : TNeoIconDefinitions; Const aRect : TRectF; Const aPath : ISKPath = Nil) : ISKPath;
Var
   LPath       : ISkPath;
   LMatrix     : TMatrix;
   LBounds     : TRectF;
   LCx, LCy    : Single;
   LTargetCx   : Single;
   LTargetCy   : Single;
   LAvailable  : Single;
   LIcoScl     : Single;
Begin
Result := Nil;
LPath := aPath;
If LPath = Nil Then
   LPath := GetIconPath(aDef.PropName);
If LPath = Nil Then Exit;
LBounds := LPath.Bounds;
If LBounds.IsEmpty Then Exit;
LAvailable := Min(aRect.Width, aRect.Height) * aDef.PropSize;
If LAvailable <= 0 Then Exit;
LIcoScl   := (LAvailable / Max(LBounds.Width, LBounds.Height));
LCx       := LBounds.Left + LBounds.Width / 2;
LCy       := LBounds.Top  + LBounds.Height / 2;

LTargetCx := aRect.Left + aRect.Width / 2;
LTargetCy := aRect.Top  + aRect.Height / 2;

LMatrix   := TMatrix.CreateTranslation(-LCx, -LCy);
If aDef.PropAngle <> 0 Then
    LMatrix := LMatrix * TMatrix.CreateRotation(DegToRad(aDef.PropAngle));
Case aDef.PropFlip of
   TNeoFlip.ifVertical   : LMatrix := LMatrix * TMatrix.CreateScaling( 1, -1);
   TNeoFlip.ifHorizontal : LMatrix := LMatrix * TMatrix.CreateScaling(-1,  1);
   TNeoFlip.ifBoth       : LMatrix := LMatrix * TMatrix.CreateScaling(-1, -1);
   End;
LMatrix := LMatrix * TMatrix.CreateScaling(LIcoScl, LIcoScl);
LMatrix := LMatrix * TMatrix.CreateTranslation(LTargetCx, LTargetCy);
Result  := LPath.Transform(LMatrix);
End;

Class Procedure TNeoCoreIcon.DrawIconPath(Const aCanvas : ISkCanvas; Const aPath : ISKPath; Const aColor : TAlphaColor; Const aOpacity : Single; Const aThickness : Single; Const aStrokeColor : TAlphaColor; Const aShader : ISkShader);
Var
   LStrokeColor : TAlphaColor;
Begin
If (aPath = Nil) Or (aOpacity <= 0) Then Exit;
If _SharedIconPaint = Nil Then
   Begin
   _SharedIconPaint           := TSkPaint.Create;
   _SharedIconPaint.AntiAlias := True;
   End;
_SharedIconPaint.Style  := TSkPaintStyle.Fill;
_SharedIconPaint.Shader := aShader;
_SharedIconPaint.Color  := aColor;
_SharedIconPaint.AlphaF := aOpacity;
aCanvas.DrawPath(aPath, _SharedIconPaint);
_SharedIconPaint.Shader := Nil;

If (aThickness <= 0) Or (aStrokeColor = TAlphaColors.Null) Then Exit;

LStrokeColor := aStrokeColor;
If _SharedIconStroke = Nil Then
   Begin
   _SharedIconStroke           := TSkPaint.Create;
   _SharedIconStroke.Style     := TSkPaintStyle.Stroke;
   _SharedIconStroke.AntiAlias := True;
   End;
_SharedIconStroke.StrokeWidth := aThickness;
_SharedIconStroke.Color       := LStrokeColor;
_SharedIconStroke.AlphaF      := aOpacity;
aCanvas.DrawPath(aPath, _SharedIconStroke);
End;

Class Procedure TNeoCoreIcon.DrawIcon(Const aCanvas : ISkCanvas; Const aDef : TNeoIconDefinitions; Const aRect : TRectF; Const aPath : ISKPath; Const aOpacity : Single);
Var
   LAsset : ISkPath;
Begin
{ aPath nil = path bruto do registry; GetAsset aplica escala/rotação }
LAsset := GetAsset(aDef, aRect, aPath);
If LAsset <> Nil Then
   DrawIconPath(aCanvas, LAsset, aDef.PropColor, aOpacity, aDef.PropThickness, aDef.PropStrokeColor);
End;

Class Function TNeoCoreIcon.GetIconImage(Const aDef : TNeoIconDefinitions; Const aSize : Single; Const aScale : Single) : TBitmap;
Var
   LPath, LImgPath : ISkPath;
   LReqW, LReqH : Integer;
Begin
LPath  := GetIconPath(aDef.PropName);
LReqW  := Round(aSize * aScale); If LReqW < 1 Then LReqW := 1;
LReqH  := Round(aSize * aScale); If LReqH < 1 Then LReqH := 1;
Result := TBitmap.Create(LReqW, LReqH);
If LPath = Nil Then
   Begin
   Result.Clear(0);
   Exit;
   End;
Result.SkiaDraw(
   Procedure(Const ACanvas : ISkCanvas)
   Begin
   ACanvas.Clear(TAlphaColors.Null);
   LImgPath := GetAsset(aDef, TRectF.Create(0, 0, LReqW, LReqH), LPath);
   If LImgPath <> Nil Then
      DrawIconPath(ACanvas, LImgPath, aDef.PropColor, 1, aDef.PropThickness, aDef.PropStrokeColor);
   End);
End;

Procedure TNeoCoreIcon.LoadIcon(Const aName : String);
Begin
FPath := GetIconPath(aName);
UpdateAsset;
End;

Procedure TNeoCoreIcon.Resize;
Begin
Inherited;
UpdateAsset;
End;

Procedure TNeoCoreIcon.UpdateAsset;
Begin
If FPath = Nil Then
   Begin
   FAssetPath := Nil;
   Exit;
   End;
FAssetPath := TNeoCoreIcon.GetAsset(FIconDef, RectF(0, 0, PropWidth, PropHeight), FPath);
End;

Procedure TNeoCoreIcon.PaintBackground(const aCanvas : ISkCanvas);
Begin
inherited;
If (PropWidth <= 0) Or (PropHeight <= 0) Or (PropOpacity <= 0) Then Exit;

// Usa o próprio método unificado, que puxará do GetAsset as escalas/offsets baseadas na LocalRect
TNeoCoreIcon.DrawIcon(aCanvas, FIconDef, RectF(0, 0, PropWidth, PropHeight), FPath, PropOpacity);
End;

Procedure TNeoCoreIcon.InvalidateBuffer;
Begin
UpdateAsset;
Invalidate(Self);
End;

{ TNeoIconItem }

Procedure TNeoIconItem.SetPropName(Const aValue : String);
Begin
If FName <> aValue Then
   FName := aValue;
End;

Procedure TNeoIconItem.SetPropSVG(Const aValue : String);
Begin
If FSVG <> aValue Then
   FSVG := aValue;
End;

Function TNeoIconItem.GetDisplayName : String;
Begin
If FName.IsEmpty Then
   Result := 'IconItem'
Else
   Result := FName;
End;

Procedure TNeoIconItem.Assign(aSource : TPersistent);
Begin
If aSource Is TNeoIconItem Then
   Begin
   FName := TNeoIconItem(aSource).FName;
   FSVG  := TNeoIconItem(aSource).FSVG;
   End
Else
   Inherited;
End;

{ TNeoCollectionIcons - Compatibility Wrapper }

Constructor TNeoCollectionIcons.Create(aOwner : TPersistent);
Begin
Inherited Create(aOwner, TNeoIconItem);
End;

Procedure TNeoCollectionIcons.Assign(aSource : TPersistent);
Begin
Inherited Assign(aSource);
End;

Function TNeoCollectionIcons.Add : TNeoIconItem;
Begin
Result := TNeoIconItem(Inherited Add);
End;

Function TNeoCollectionIcons.GetItem(aIndex : Integer) : TNeoIconItem;
Begin
Result := TNeoIconItem(Inherited GetItem(aIndex));
End;

Procedure TNeoCollectionIcons.SetItem(aIndex : Integer; Const aValue : TNeoIconItem);
Begin
Inherited SetItem(aIndex, aValue);
End;

Procedure TNeoCollectionIcons.Add(Const aName, aSVGContent : String);
Var
   LItem : TNeoIconItem;
Begin
LItem           := Add;
LItem.PropName  := aName;
LItem.PropSVG   := aSVGContent;
End;

Procedure TNeoCollectionIcons.Remove(Const aName : String);
Var
   Li : Integer;
Begin
For Li := Count - 1 Downto 0 Do
   Begin
   If SameText(Items[Li].PropName, aName) Then
      Begin
      Delete(Li);
      Break;
      End;
   End;
NeoIcons.UnregisterIcon(aName);
End;

Procedure TNeoCollectionIcons.Clear;
Var
   Li : Integer;
Begin
For Li := 0 To Count - 1 Do
   NeoIcons.UnregisterIcon(Items[Li].PropName);
Inherited Clear;
End;

Function TNeoCollectionIcons.GetIcon(Const aName : String) : String;
Begin
Result := NeoIcons.GetInternalIcon(aName);
End;

Function TNeoCollectionIcons.GetNames : TList<String>;
Begin
Result := NeoIcons.GetIconNames;
End;

Function TNeoCollectionIcons.GetCount(aSource : TNeoIconSource) : Integer;
Var
   LNames : TList<String>;
Begin
LNames := NeoIcons.GetIconNamesBySource(aSource);
Try
   Result := LNames.Count;
Finally
   LNames.Free;
   End;
End;

function TNeoCollectionIcons.GetCountAll: Integer;
begin
Result := getCount(TNeoIconSource.isAll);
end;

function TNeoCollectionIcons.GetCountFramework: Integer;
begin
Result := getCount(TNeoIconSource.isFramework);
end;

function TNeoCollectionIcons.GetCountProject: Integer;
begin
{ Itens da collection = ícones do projeto persistidos no .fmx }
Result := Count;
end;

Procedure TNeoCollectionIcons.ClearIconList;
Begin
Clear;
End;

Procedure TNeoCollectionIcons.SyncToRegistry;
Begin
NeoIcons.SyncProjectIcons(Self);
End;

Function TNeoCollectionIcons.GetListIcons : TNeoCollectionIcons;
Begin
Result := Self;
End;

Procedure TNeoCollectionIcons.SetListIcons(Const Value : TNeoCollectionIcons);
Begin
If Value <> Nil Then Assign(Value);
End;

initialization
_SharedIconPaint  := Nil;
_SharedIconStroke := Nil;

finalization
FreeAndNil(_GlobalIcons);
_SharedIconPaint  := Nil;
_SharedIconStroke := Nil;

end.

