{*******************************************************************************
  NeoUI.Report.Fonts - Gerenciador de Fontes TrueType/OpenType para PDF (Skia)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Gerencia cache thread-safe de ISkTypeface, registro de arquivos .ttf/.otf
  (por arquivo, stream ou resource) e conversão de TNeoReportFontWeight para
  TSkFontStyle, garantindo tipografia idêntica em todas as plataformas.
*******************************************************************************}
Unit NeoUI.Report.Fonts;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.UITypes,
   System.SyncObjs,
   System.Generics.Collections,
   System.Skia,
   NeoUI.Interfaces;

Type
   TNeoReportFontManager = Class
   Private
      FLock        : TCriticalSection;
      FCustomFaces : TDictionary<String, ISkTypeface>;
      FSystemCache : TDictionary<String, ISkTypeface>;
      FDefaultFont : String;
      Class Var FInstance : TNeoReportFontManager;
      Class Function BuildKey(Const aFamily : String; Const aWeight : TNeoReportFontWeight;
         Const aItalic : Boolean) : String; Static;
   Public
      Constructor Create;
      Destructor  Destroy; Override;

      Class Function Current : TNeoReportFontManager;
      Class Procedure ReleaseInstance;

      Class Function ToSkFontWeight(Const aWeight : TNeoReportFontWeight) : TSkFontWeight; Static;
      Class Function ToSkFontStyle(Const aWeight : TNeoReportFontWeight; Const aItalic : Boolean) : TSkFontStyle; Static;
      Class Function DefaultFontSpec : TNeoReportFontSpec; Static;

      Function  RegisterFile(Const aFamily, aFilePath : String;
         Const aWeight : TNeoReportFontWeight = rfwRegular; Const aItalic : Boolean = False) : TNeoReportFontManager;
      Function  RegisterStream(Const aFamily : String; Const aStream : TStream;
         Const aWeight : TNeoReportFontWeight = rfwRegular; Const aItalic : Boolean = False) : TNeoReportFontManager;
      Function  RegisterResource(Const aFamily, aResName : String;
         Const aWeight : TNeoReportFontWeight = rfwRegular; Const aItalic : Boolean = False) : TNeoReportFontManager;
      Function  SetDefaultFamily(Const aFamily : String) : TNeoReportFontManager;

      Function  ResolveTypeface(Const aFamily : String; Const aWeight : TNeoReportFontWeight;
         Const aItalic : Boolean) : ISkTypeface;
      Function  MakeSkFont(Const aSpec : TNeoReportFontSpec) : ISkFont;
      Procedure ClearCache;

      Property DefaultFamily : String Read FDefaultFont Write FDefaultFont;
   End;

Implementation

Uses
   System.Types,
   System.IOUtils;

{ TNeoReportFontManager }

Constructor TNeoReportFontManager.Create;
Begin
Inherited Create;
FLock        := TCriticalSection.Create;
FCustomFaces := TDictionary<String, ISkTypeface>.Create;
FSystemCache := TDictionary<String, ISkTypeface>.Create;
{$IFDEF MSWINDOWS}
FDefaultFont := 'Segoe UI';
{$ELSE}
{$IFDEF ANDROID}
FDefaultFont := 'Roboto';
{$ELSE}
FDefaultFont := 'Helvetica Neue';
{$ENDIF}
{$ENDIF}
End;

Destructor TNeoReportFontManager.Destroy;
Begin
FLock.Enter;
Try
   FCustomFaces.Free;
   FSystemCache.Free;
Finally
   FLock.Leave;
   End;
FLock.Free;
Inherited Destroy;
End;

Class Function TNeoReportFontManager.Current : TNeoReportFontManager;
Begin
If FInstance = Nil Then
   FInstance := TNeoReportFontManager.Create;
Result := FInstance;
End;

Class Procedure TNeoReportFontManager.ReleaseInstance;
Begin
FreeAndNil(FInstance);
End;

Class Function TNeoReportFontManager.BuildKey(Const aFamily : String; Const aWeight : TNeoReportFontWeight;
   Const aItalic : Boolean) : String;
Begin
Result := LowerCase(Trim(aFamily)) + '|' + IntToStr(Ord(aWeight)) + '|' + IntToStr(Ord(aItalic));
End;

Class Function TNeoReportFontManager.ToSkFontWeight(Const aWeight : TNeoReportFontWeight) : TSkFontWeight;
Begin
Case aWeight Of
   rfwThin:       Result := TSkFontWeight.Thin;
   rfwExtraLight: Result := TSkFontWeight.ExtraLight;
   rfwLight:      Result := TSkFontWeight.Light;
   rfwRegular:    Result := TSkFontWeight.Normal;
   rfwMedium:     Result := TSkFontWeight.Medium;
   rfwSemiBold:   Result := TSkFontWeight.SemiBold;
   rfwBold:       Result := TSkFontWeight.Bold;
   rfwExtraBold:  Result := TSkFontWeight.ExtraBold;
   rfwBlack:      Result := TSkFontWeight.Black;
Else
   Result := TSkFontWeight.Normal;
   End;
End;

Class Function TNeoReportFontManager.ToSkFontStyle(Const aWeight : TNeoReportFontWeight;
   Const aItalic : Boolean) : TSkFontStyle;
Var
   LSlant : TSkFontSlant;
Begin
If aItalic Then
   LSlant := TSkFontSlant.Italic
Else
   LSlant := TSkFontSlant.Upright;
Result := TSkFontStyle.Create(ToSkFontWeight(aWeight), TSkFontWidth.Normal, LSlant);
End;

Class Function TNeoReportFontManager.DefaultFontSpec : TNeoReportFontSpec;
Begin
Result.Family          := Current.DefaultFamily;
Result.Size            := 10.0;
Result.Weight          := rfwRegular;
Result.Italic          := False;
Result.Underline       := False;
Result.StrikeThrough   := False;
Result.Color           := $FF0F172A;
Result.BackgroundColor := TAlphaColors.Null;
Result.LetterSpacing   := 0.0;
Result.LineHeight      := 1.30;
End;

Function TNeoReportFontManager.RegisterFile(Const aFamily, aFilePath : String;
   Const aWeight : TNeoReportFontWeight; Const aItalic : Boolean) : TNeoReportFontManager;
Var
   LFace : ISkTypeface;
   LKey  : String;
Begin
Result := Self;
If (Trim(aFamily) = '') Or (Not TFile.Exists(aFilePath)) Then
   Exit;
LFace := TSkTypeface.MakeFromFile(aFilePath);
If LFace = Nil Then
   Exit;
LKey := BuildKey(aFamily, aWeight, aItalic);
FLock.Enter;
Try
   FCustomFaces.AddOrSetValue(LKey, LFace);
Finally
   FLock.Leave;
   End;
End;

Function TNeoReportFontManager.RegisterStream(Const aFamily : String; Const aStream : TStream;
   Const aWeight : TNeoReportFontWeight; Const aItalic : Boolean) : TNeoReportFontManager;
Var
   LFace : ISkTypeface;
   LKey  : String;
Begin
Result := Self;
If (Trim(aFamily) = '') Or (aStream = Nil) Then
   Exit;
LFace := TSkTypeface.MakeFromStream(aStream);
If LFace = Nil Then
   Exit;
LKey := BuildKey(aFamily, aWeight, aItalic);
FLock.Enter;
Try
   FCustomFaces.AddOrSetValue(LKey, LFace);
Finally
   FLock.Leave;
   End;
End;

Function TNeoReportFontManager.RegisterResource(Const aFamily, aResName : String;
   Const aWeight : TNeoReportFontWeight; Const aItalic : Boolean) : TNeoReportFontManager;
Var
   LStream : TResourceStream;
Begin
Result := Self;
If (Trim(aFamily) = '') Or (Trim(aResName) = '') Then
   Exit;
Try
   LStream := TResourceStream.Create(HInstance, aResName, RT_RCDATA);
   Try
      RegisterStream(aFamily, LStream, aWeight, aItalic);
   Finally
      LStream.Free;
      End;
Except
   { Resource ausente: ignora silenciosamente mantendo fallback do sistema }
   End;
End;

Function TNeoReportFontManager.SetDefaultFamily(Const aFamily : String) : TNeoReportFontManager;
Begin
Result := Self;
If Trim(aFamily) <> '' Then
   FDefaultFont := Trim(aFamily);
End;

Function TNeoReportFontManager.ResolveTypeface(Const aFamily : String; Const aWeight : TNeoReportFontWeight;
   Const aItalic : Boolean) : ISkTypeface;
Var
   LFam   : String;
   LKey   : String;
   LStyle : TSkFontStyle;
Begin
LFam := Trim(aFamily);
If LFam = '' Then
   LFam := FDefaultFont;
LKey := BuildKey(LFam, aWeight, aItalic);

FLock.Enter;
Try
   If FCustomFaces.TryGetValue(LKey, Result) Then
      Exit;
   If FCustomFaces.TryGetValue(BuildKey(LFam, rfwRegular, False), Result) Then
      Exit;
   If FSystemCache.TryGetValue(LKey, Result) Then
      Exit;
Finally
   FLock.Leave;
   End;

LStyle := ToSkFontStyle(aWeight, aItalic);
Result := TSkTypeface.MakeFromName(LFam, LStyle);
If Result = Nil Then
   Result := TSkTypeface.MakeFromName(FDefaultFont, LStyle);
If Result = Nil Then
   Result := TSkTypeface.MakeDefault;

FLock.Enter;
Try
   FSystemCache.AddOrSetValue(LKey, Result);
Finally
   FLock.Leave;
   End;
End;

Function TNeoReportFontManager.MakeSkFont(Const aSpec : TNeoReportFontSpec) : ISkFont;
Var
   LFace : ISkTypeface;
   LSize : Single;
Begin
LFace := ResolveTypeface(aSpec.Family, aSpec.Weight, aSpec.Italic);
LSize := aSpec.Size;
If LSize <= 0 Then
   LSize := 10.0;
Result := TSkFont.Create(LFace, LSize);
Result.Edging    := TSkFontEdging.SubpixelAntiAlias;
Result.Subpixel  := True;
End;

Procedure TNeoReportFontManager.ClearCache;
Begin
FLock.Enter;
Try
   FSystemCache.Clear;
Finally
   FLock.Leave;
   End;
End;

Initialization

Finalization
   TNeoReportFontManager.ReleaseInstance;

End.
