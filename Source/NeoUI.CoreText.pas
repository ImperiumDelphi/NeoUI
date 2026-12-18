Unit NeoUI.CoreText;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math.Vectors,
   FMX.Types,
   FMX.Graphics,
   FMX.Controls,
   System.Skia,
   FMX.Skia,
   NeoUI.CoreControl,
   NeoUI.Interfaces,
   NeoUI.I18n;


{$M+}

Type
   TNeoCoreText = Class;
   TNeoTextDefinitions = Class;

   { TNeoTextDefBuilder<T> - Fluent API Genérica para Text Settings }
   TNeoTextDefBuilder<T : Class> = Class;
   TNeoFontBuilder<T : Class> = Class;

   { Peso da fonte. Cada escolha volta ao builder de fonte. }
   TNeoFontWeightPicker<T : Class> = Class
   Private
      FBack : TNeoFontBuilder<T>;
      Function Pick(Const aWeight : TSkFontWeight) : TNeoFontBuilder<T>;
   Public
      Constructor Create(aBack : TNeoFontBuilder<T>);
      Function Thin      : TNeoFontBuilder<T>;
      Function Light     : TNeoFontBuilder<T>;
      Function Normal    : TNeoFontBuilder<T>;
      Function Medium    : TNeoFontBuilder<T>;
      Function SemiBold  : TNeoFontBuilder<T>;
      Function Bold      : TNeoFontBuilder<T>;
      Function ExtraBold : TNeoFontBuilder<T>;
      Function Black     : TNeoFontBuilder<T>;
   End;

   { Inclinação da fonte. Cada escolha volta ao builder de fonte. }
   TNeoFontStylePicker<T : Class> = Class
   Private
      FBack : TNeoFontBuilder<T>;
      Function Pick(Const aSlant : TSkFontSlant) : TNeoFontBuilder<T>;
   Public
      Constructor Create(aBack : TNeoFontBuilder<T>);
      Function Upright : TNeoFontBuilder<T>;
      Function Italic  : TNeoFontBuilder<T>;
      Function Oblique : TNeoFontBuilder<T>;
   End;

   { Alinhamento. Cada escolha volta ao builder de texto. }
   TNeoTextAlignPicker<T : Class> = Class
   Private
      FBack : TNeoTextDefBuilder<T>;
   Public
      Constructor Create(aBack : TNeoTextDefBuilder<T>);
      Function HorizontalLeading  : TNeoTextDefBuilder<T>;
      Function HorizontalCenter   : TNeoTextDefBuilder<T>;
      Function HorizontalTrailing : TNeoTextDefBuilder<T>;
      Function VerticalLeading    : TNeoTextDefBuilder<T>;
      Function VerticalCenter     : TNeoTextDefBuilder<T>;
      Function VerticalTrailing   : TNeoTextDefBuilder<T>;
   End;

   { Corte do texto. Cada escolha volta ao builder de texto. }
   TNeoTextTrimmingPicker<T : Class> = Class
   Private
      FBack : TNeoTextDefBuilder<T>;
      Function Pick(Const aValue : TTextTrimming) : TNeoTextDefBuilder<T>;
   Public
      Constructor Create(aBack : TNeoTextDefBuilder<T>);
      Function None      : TNeoTextDefBuilder<T>;
      Function Character : TNeoTextDefBuilder<T>;
      Function Word      : TNeoTextDefBuilder<T>;
   End;

   TNeoFontBuilder<T : Class> = Class
   Private
      FText    : TNeoTextDefBuilder<T>;
      FTextDef : TNeoTextDefinitions;
   Public
      Constructor Create(aText : TNeoTextDefBuilder<T>; aTextDef : TNeoTextDefinitions);
      Function Family (Const aValue : String)      : TNeoFontBuilder<T>;
      Function Size   (Const aValue : Single)      : TNeoFontBuilder<T>;
      Function Color  (Const aValue : TAlphaColor) : TNeoFontBuilder<T>;
      Function Weight                              : TNeoFontWeightPicker<T>; Overload;
      Function Weight (Const aValue : Integer)     : TNeoFontBuilder<T>;      Overload;
      Function Style                               : TNeoFontStylePicker<T>;
      Function Done                                : TNeoTextDefBuilder<T>;
   End;

   TNeoTextDefBuilder<T : Class> = Class
   Private
      FOwner   : T;
      FTextDef : TNeoTextDefinitions;
   Public
      Constructor Create(aOwner : T; aTextDef : TNeoTextDefinitions);
      Function Text       (Const aValue : String)                         : TNeoTextDefBuilder<T>; Overload;
      Function Text       (Const aLang : TNeoLang; Const aValue : String) : TNeoTextDefBuilder<T>; Overload;
      Function Text       (Const aItems : Array Of TNeoLangText)          : TNeoTextDefBuilder<T>; Overload;
      Function TextLength (Const aValue : Single)           : TNeoTextDefBuilder<T>;
      Function WordWrap   (Const aValue : Boolean = True)   : TNeoTextDefBuilder<T>;
      Function MaxLines   (Const aValue : Integer)          : TNeoTextDefBuilder<T>;
      Function Font                                         : TNeoFontBuilder<T>;
      Function Align                                        : TNeoTextAlignPicker<T>;
      Function Trimming                                     : TNeoTextTrimmingPicker<T>;
      Function Done : T;
   End;

   { TNeoTextDefinitions - Configurações Visuais de Texto }
   TNeoTextDefinitions = Class(TObject)
   Private
      FOwner        : TNeoCoreText;
      FTextLoc      : TNeoLocalizedText;
      FBuiltLangVer : Integer;
      FFontFamily   : String;
      FFontSize     : Single;
      FFontColor    : TAlphaColor;
      FNameWeight   : TSkFontWeight;
      FSlant        : TSkFontSlant;
      FHorzAlign    : TTextAlign;
      FVertAlign    : TTextAlign;
      FWordWrap     : Boolean;
      FMaxLines     : Integer;
      FTrimming     : TTextTrimming;
      FTextLength   : Single;
      FLengthAdjust : TNeoLengthAdjust;
      FOnChanged    : TNotifyEvent;
      FThemeColorLocked  : Boolean;
      FThemeSizeLocked   : Boolean;
      FThemeWeightLocked : Boolean;
      FThemeSlantLocked  : Boolean;
      FThemeFamilyLocked : Boolean;
       
      Function  GetText        : String;
      Procedure SetText        (const Value : String);
      Procedure SetFontFamily  (const Value : String);
      Procedure SetFontSize    (const Value : Single);
      Procedure SetFontColor   (const Value : TAlphaColor);
      Procedure SetFontWeight  (const Value : TSkFontWeight);
      Procedure SetSlant       (const Value : TSkFontSlant);
      Procedure SetHorzAlign   (const Value : TTextAlign);
      Procedure SetVertAlign   (const Value : TTextAlign);
      Procedure SetWordWrap    (const Value : Boolean);
      Procedure SetMaxLines    (const Value : Integer);
      Procedure SetTrimming    (const Value : TTextTrimming);
      Procedure SetTextLength  (const Value : Single);
      Procedure SetLengthAdjust(const Value : TNeoLengthAdjust);
      Property PropLengthAdjust : TNeoLengthAdjust Read FLengthAdjust;

   Protected
      Procedure DoChange; Virtual;
   Public
      Constructor Create(aOwner : TNeoCoreText); Virtual;
      Procedure Assign(aSrc : TObject);
      Property OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
      Property PropThemeColorLocked  : Boolean Read FThemeColorLocked;
      Property PropThemeSizeLocked   : Boolean Read FThemeSizeLocked;
      Property PropThemeWeightLocked : Boolean Read FThemeWeightLocked;
      Property PropThemeSlantLocked  : Boolean Read FThemeSlantLocked;
      Property PropThemeFamilyLocked : Boolean Read FThemeFamilyLocked;
      Procedure ApplyThemeFont(Const aFont : TNeoFontSpec);
      Procedure LockThemeSize;

      // Fluent API (Builders)
      Function Text       (const aValue: String)                          : TNeoTextDefinitions; Overload;
      Function Text       (const aLang : TNeoLang; const aValue : String) : TNeoTextDefinitions; Overload;
      Function Text       (const aItems : Array Of TNeoLangText)          : TNeoTextDefinitions; Overload;
      Procedure SetTextLang (Const aLang : TNeoLang; Const aValue : String);
      Procedure SetTextLangs(Const aItems : Array Of TNeoLangText);
      Procedure SetTextLoc  (Const aLoc : TNeoLocalizedText);
      Function  ConsumeLanguageChange : Boolean;
      Function FontFamily (const aValue: String)        : TNeoTextDefinitions;
      Function FontSize   (const aValue: Single)        : TNeoTextDefinitions;
      Function FontWeight (const aValue: Integer)       : TNeoTextDefinitions;
      Function FontColor  (const aValue: TAlphaColor)   : TNeoTextDefinitions;
      Function TextLength (const aValue: Single)        : TNeoTextDefinitions;
      Function Thin                                     : TNeoTextDefinitions;
      Function Light                                    : TNeoTextDefinitions;
      Function Normal                                   : TNeoTextDefinitions;
      Function Medium                                   : TNeoTextDefinitions;
      Function SemiBold                                 : TNeoTextDefinitions;
      Function Bold                                     : TNeoTextDefinitions;
      Function ExtraBold                                : TNeoTextDefinitions;
      Function Black                                    : TNeoTextDefinitions;
      Function Italic                                   : TNeoTextDefinitions;
      Function Upright                                  : TNeoTextDefinitions;
      Function Oblique                                  : TNeoTextDefinitions;
      Function HorzAlignLeading                         : TNeoTextDefinitions;
      Function HorzAlignCenter                          : TNeoTextDefinitions;
      Function HorzAlignTrailing                        : TNeoTextDefinitions;
      Function VertAlignLeading                         : TNeoTextDefinitions;
      Function VertAlignCenter                          : TNeoTextDefinitions;
      Function VertAlignTrailing                        : TNeoTextDefinitions;
      Function HorzAlign                                : TNeoTextAlignValuePicker<TNeoTextDefinitions>;
      Function VertAlign                                : TNeoTextAlignValuePicker<TNeoTextDefinitions>;
      Function WordWrap   (const aValue: Boolean)       : TNeoTextDefinitions;
      Function MaxLines   (const aValue: Integer)       : TNeoTextDefinitions;
      Function Trimming                                 : TNeoTextTrimmingValuePicker<TNeoTextDefinitions>;
      Function TrimmingNone                             : TNeoTextDefinitions;
      Function TrimmingCharacter                        : TNeoTextDefinitions;
      Function TrimmingWord                             : TNeoTextDefinitions;
      Property PropText       : String          Read GetText       Write SetText;
      Property PropFontFamily : String          Read FFontFamily   Write SetFontFamily;
      Property PropFontSize   : Single          Read FFontSize     Write SetFontSize;
      Property PropFontColor  : TAlphaColor     Read FFontColor    Write SetFontColor    Default TAlphaColors.Black;
      Property PropFontWeight : TSkFontWeight   Read FNameWeight   Write SetFontWeight   Default TSkFontWeight.Normal;
      Property PropFontSlant  : TSkFontSlant    Read FSlant        Write SetSlant        Default TSkFontSlant.Upright;
      Property PropHorzAlign  : TTextAlign      Read FHorzAlign    Write SetHorzAlign    Default TTextAlign.Leading;
      Property PropVertAlign  : TTextAlign      Read FVertAlign    Write SetVertAlign    Default TTextAlign.Leading;
      Property PropWordWrap   : Boolean         Read FWordWrap     Write SetWordWrap     Default False;
      Property PropMaxLines   : Integer         Read FMaxLines     Write SetMaxLines     Default 0;
      Property PropTrimming     : TTextTrimming    Read FTrimming      Write SetTrimming      Default TTextTrimming.None;
      Property PropTextLength   : Single           Read FTextLength;
   End;

   { TNeoCoreText - O Objeto Visual Base }
   TNeoCoreText = Class(TNeoCoreControl)
   Private
      FDef        : TNeoTextDefinitions;
      FParagraph  : ISkParagraph;
      
      Procedure DefChanged(Sender : TObject);
      Procedure SetPropTextSettings(const Value : TNeoTextDefinitions);
      Procedure UpdateParagraph;
   Protected
      Procedure Resize; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure PaintBackground(const aCanvas : ISkCanvas); Override;
      Function GetContentWidth  : Single;
      Function GetContentHeight : Single;
      Function GetCursorRectsForRange(const aStart, aEnd: Cardinal): TArray<TSkTextBox>;
      Function GetPositionFromCoordinate(const aX, aY: Single): Integer;
      // Rotinas Estáticas (Classe) p/ Renderização de Texto Direta
      Class Function  CreateParagraph(const aDef : TNeoTextDefinitions; const aBoundsWidth: Single) : ISkParagraph;
      Class Function  MeasureWidth   (const aDef : TNeoTextDefinitions; const aBoundsWidth: Single = 99999999999999999999.0) : Single;
      Class Function  MeasureHeight  (const aDef : TNeoTextDefinitions; const aBoundsWidth: Single = 99999999999999999999.0) : Single;
      Class Function  MeasureCachedWidth (const aDef : TNeoTextDefinitions; var aParagraphCache : ISkParagraph; const aBoundsWidth: Single = 99999999999999999999.0) : Single;
      Class Function  MeasureCachedHeight(const aDef : TNeoTextDefinitions; var aParagraphCache : ISkParagraph; const aBoundsWidth: Single = 99999999999999999999.0) : Single;
      Class Procedure DrawText       (const aCanvas : ISkCanvas; const aDef : TNeoTextDefinitions; const aRect : TRectF; const aOpacity : Single = 1);
      Class Procedure DrawCachedText (const aCanvas : ISkCanvas; const aDef : TNeoTextDefinitions; const aRect : TRectF; var aParagraphCache : ISkParagraph; const aOpacity : Single = 1);
      Property PropTextSettings : TNeoTextDefinitions Read FDef;
      Property PropAlign;
      Property PropAnchors;
      Property PropHeight;
      Property PropWidth;
      Property PropMargins;
      Property PropPadding;
      Property PropOpacity;
      Property PropHitTest Default False; // Textos furam cliques por padrão
   End;

{$M-}

Implementation

{ ============================================================================ }
{ TNeoTextDefinitions }
{ ============================================================================ }

Constructor TNeoTextDefinitions.Create(aOwner : TNeoCoreText);
Begin
FOwner        := aOwner;
FTextLoc.Clear;
FBuiltLangVer := -1;
FFontFamily  := 'Inter'; // Fonte recomendada e moderna
FFontSize    := 14;
FFontColor   := TAlphaColors.Black;
FNameWeight  := TSkFontWeight.Normal;
FSlant       := TSkFontSlant.Upright;
FHorzAlign   := TTextAlign.Leading;
FVertAlign   := TTextAlign.Leading;
FWordWrap    := False;
FMaxLines    := 0;
FTrimming     := TTextTrimming.None;
FTextLength   := 0;
FLengthAdjust := TNeoLengthAdjust.laNone;
End;

{ ============================================================================ }
{ TNeoTextDefBuilder<T> }
{ ============================================================================ }

Constructor TNeoTextDefBuilder<T>.Create(aOwner : T; aTextDef : TNeoTextDefinitions);
Begin
Inherited Create;
FOwner   := aOwner;
FTextDef := aTextDef;
End;

Function TNeoTextDefBuilder<T>.Text(const aValue: String) : TNeoTextDefBuilder<T>;
Begin
FTextDef.PropText := aValue;
Result := Self;
End;

Function TNeoTextDefBuilder<T>.Text(const aLang : TNeoLang; const aValue : String) : TNeoTextDefBuilder<T>;
Begin
FTextDef.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoTextDefBuilder<T>.Text(const aItems : Array Of TNeoLangText) : TNeoTextDefBuilder<T>;
Begin
FTextDef.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoTextDefBuilder<T>.TextLength(const aValue: Single) : TNeoTextDefBuilder<T>;
Begin
FTextDef.TextLength(aValue);
Result := Self;
End;

Function TNeoTextDefBuilder<T>.WordWrap(const aValue: Boolean) : TNeoTextDefBuilder<T>;
Begin
FTextDef.PropWordWrap := aValue;
Result := Self;
End;

Function TNeoTextDefBuilder<T>.MaxLines(const aValue: Integer) : TNeoTextDefBuilder<T>;
Begin
FTextDef.PropMaxLines := aValue;
Result := Self;
End;

Function TNeoTextDefBuilder<T>.Font : TNeoFontBuilder<T>;
Begin
Result := TNeoFontBuilder<T>.Create(Self, FTextDef);
End;

Function TNeoTextDefBuilder<T>.Align : TNeoTextAlignPicker<T>;
Begin
Result := TNeoTextAlignPicker<T>.Create(Self);
End;

Function TNeoTextDefBuilder<T>.Trimming : TNeoTextTrimmingPicker<T>;
Begin
Result := TNeoTextTrimmingPicker<T>.Create(Self);
End;

Function TNeoTextDefBuilder<T>.Done : T;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoFontBuilder<T> }
{ ============================================================================ }

Constructor TNeoFontBuilder<T>.Create(aText : TNeoTextDefBuilder<T>; aTextDef : TNeoTextDefinitions);
Begin
Inherited Create;
FText    := aText;
FTextDef := aTextDef;
End;

Function TNeoFontBuilder<T>.Family(const aValue: String) : TNeoFontBuilder<T>;
Begin
FTextDef.PropFontFamily := aValue;
FTextDef.FThemeFamilyLocked := True;
Result := Self;
End;

Function TNeoFontBuilder<T>.Size(const aValue: Single) : TNeoFontBuilder<T>;
Begin
FTextDef.PropFontSize := aValue;
FTextDef.FThemeSizeLocked := True;
Result := Self;
End;

Function TNeoFontBuilder<T>.Color(const aValue: TAlphaColor) : TNeoFontBuilder<T>;
Begin
FTextDef.FontColor(aValue);
Result := Self;
End;

Function TNeoFontBuilder<T>.Weight : TNeoFontWeightPicker<T>;
Begin
Result := TNeoFontWeightPicker<T>.Create(Self);
End;

Function TNeoFontBuilder<T>.Weight(const aValue: Integer) : TNeoFontBuilder<T>;
Begin
FTextDef.FontWeight(aValue);
Result := Self;
End;

Function TNeoFontBuilder<T>.Style : TNeoFontStylePicker<T>;
Begin
Result := TNeoFontStylePicker<T>.Create(Self);
End;

Function TNeoFontBuilder<T>.Done : TNeoTextDefBuilder<T>;
Begin
Result := FText;
Free;
End;

{ ============================================================================ }
{ TNeoFontWeightPicker<T> }
{ ============================================================================ }

Constructor TNeoFontWeightPicker<T>.Create(aBack : TNeoFontBuilder<T>);
Begin
Inherited Create;
FBack := aBack;
End;

Function TNeoFontWeightPicker<T>.Pick(const aWeight: TSkFontWeight) : TNeoFontBuilder<T>;
Begin
FBack.FTextDef.PropFontWeight := aWeight;
FBack.FTextDef.FThemeWeightLocked := True;
Result := FBack;
Free;
End;

Function TNeoFontWeightPicker<T>.Thin      : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontWeight.Thin);      End;
Function TNeoFontWeightPicker<T>.Light     : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontWeight.Light);     End;
Function TNeoFontWeightPicker<T>.Normal    : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontWeight.Normal);    End;
Function TNeoFontWeightPicker<T>.Medium    : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontWeight.Medium);    End;
Function TNeoFontWeightPicker<T>.SemiBold  : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontWeight.SemiBold);  End;
Function TNeoFontWeightPicker<T>.Bold      : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontWeight.Bold);      End;
Function TNeoFontWeightPicker<T>.ExtraBold : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontWeight.ExtraBold); End;
Function TNeoFontWeightPicker<T>.Black     : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontWeight.Black);     End;

{ ============================================================================ }
{ TNeoFontStylePicker<T> }
{ ============================================================================ }

Constructor TNeoFontStylePicker<T>.Create(aBack : TNeoFontBuilder<T>);
Begin
Inherited Create;
FBack := aBack;
End;

Function TNeoFontStylePicker<T>.Pick(const aSlant: TSkFontSlant) : TNeoFontBuilder<T>;
Begin
FBack.FTextDef.PropFontSlant := aSlant;
FBack.FTextDef.FThemeSlantLocked := True;
Result := FBack;
Free;
End;

Function TNeoFontStylePicker<T>.Upright : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontSlant.Upright); End;
Function TNeoFontStylePicker<T>.Italic  : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontSlant.Italic);  End;
Function TNeoFontStylePicker<T>.Oblique : TNeoFontBuilder<T>; Begin Result := Pick(TSkFontSlant.Oblique); End;

{ ============================================================================ }
{ TNeoTextAlignPicker<T> }
{ ============================================================================ }

Constructor TNeoTextAlignPicker<T>.Create(aBack : TNeoTextDefBuilder<T>);
Begin
Inherited Create;
FBack := aBack;
End;

Function TNeoTextAlignPicker<T>.HorizontalLeading  : TNeoTextDefBuilder<T>;
Begin
FBack.FTextDef.PropHorzAlign := TTextAlign.Leading;
Result := FBack;
Free;
End;

Function TNeoTextAlignPicker<T>.HorizontalCenter : TNeoTextDefBuilder<T>;
Begin
FBack.FTextDef.PropHorzAlign := TTextAlign.Center;
Result := FBack;
Free;
End;

Function TNeoTextAlignPicker<T>.HorizontalTrailing : TNeoTextDefBuilder<T>;
Begin
FBack.FTextDef.PropHorzAlign := TTextAlign.Trailing;
Result := FBack;
Free;
End;

Function TNeoTextAlignPicker<T>.VerticalLeading : TNeoTextDefBuilder<T>;
Begin
FBack.FTextDef.PropVertAlign := TTextAlign.Leading;
Result := FBack;
Free;
End;

Function TNeoTextAlignPicker<T>.VerticalCenter : TNeoTextDefBuilder<T>;
Begin
FBack.FTextDef.PropVertAlign := TTextAlign.Center;
Result := FBack;
Free;
End;

Function TNeoTextAlignPicker<T>.VerticalTrailing : TNeoTextDefBuilder<T>;
Begin
FBack.FTextDef.PropVertAlign := TTextAlign.Trailing;
Result := FBack;
Free;
End;

{ ============================================================================ }
{ TNeoTextTrimmingPicker<T> }
{ ============================================================================ }

Constructor TNeoTextTrimmingPicker<T>.Create(aBack : TNeoTextDefBuilder<T>);
Begin
Inherited Create;
FBack := aBack;
End;

Function TNeoTextTrimmingPicker<T>.Pick(const aValue: TTextTrimming) : TNeoTextDefBuilder<T>;
Begin
FBack.FTextDef.PropTrimming := aValue;
Result := FBack;
Free;
End;

Function TNeoTextTrimmingPicker<T>.None      : TNeoTextDefBuilder<T>; Begin Result := Pick(TTextTrimming.None);      End;
Function TNeoTextTrimmingPicker<T>.Character : TNeoTextDefBuilder<T>; Begin Result := Pick(TTextTrimming.Character); End;
Function TNeoTextTrimmingPicker<T>.Word      : TNeoTextDefBuilder<T>; Begin Result := Pick(TTextTrimming.Word);      End;

Procedure TNeoTextDefinitions.Assign(aSrc: TObject);
Var
   LSource : TNeoTextDefinitions;
Begin
If aSrc Is TNeoTextDefinitions Then
   Begin
   LSource      := TNeoTextDefinitions(aSrc);
   FTextLoc     := LSource.FTextLoc;
   FBuiltLangVer := -1;
   FFontFamily  := LSource.PropFontFamily;
   FFontSize    := LSource.PropFontSize;
   FFontColor   := LSource.PropFontColor;
   FThemeSizeLocked   := LSource.PropThemeSizeLocked;
   FThemeColorLocked  := LSource.PropThemeColorLocked;
   FThemeWeightLocked := LSource.PropThemeWeightLocked;
   FThemeSlantLocked  := LSource.PropThemeSlantLocked;
   FThemeFamilyLocked := LSource.PropThemeFamilyLocked;
   FNameWeight  := LSource.PropFontWeight;
   FSlant       := LSource.PropFontSlant;
   FHorzAlign   := LSource.PropHorzAlign;
   FVertAlign   := LSource.PropVertAlign;
   FWordWrap    := LSource.PropWordWrap;
   FMaxLines    := LSource.PropMaxLines;
   FTrimming      := LSource.PropTrimming;
   FTextLength    := LSource.PropTextLength;
   FLengthAdjust  := LSource.PropLengthAdjust;
   DoChange;
   End
End;

Procedure TNeoTextDefinitions.DoChange;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Function TNeoTextDefinitions.GetText : String;
Begin
Result := FTextLoc.Resolve;
End;

Procedure TNeoTextDefinitions.SetText(const Value: String);
Begin
If (Not FTextLoc.HasTranslations) And (FTextLoc.NeutralText = Value) Then
   Exit;
FTextLoc.SetNeutral(Value);
FBuiltLangVer := -1;
DoChange;
End;

Procedure TNeoTextDefinitions.SetTextLang(Const aLang : TNeoLang; Const aValue : String);
Begin
FTextLoc.SetLang(aLang, aValue);
FBuiltLangVer := -1;
DoChange;
End;

Procedure TNeoTextDefinitions.SetTextLangs(Const aItems : Array Of TNeoLangText);
Begin
FTextLoc.SetMany(aItems);
FBuiltLangVer := -1;
DoChange;
End;

Procedure TNeoTextDefinitions.SetTextLoc(Const aLoc : TNeoLocalizedText);
Begin
FTextLoc := aLoc;
FBuiltLangVer := -1;
DoChange;
End;

Function TNeoTextDefinitions.ConsumeLanguageChange : Boolean;
Begin
Result := FTextLoc.HasTranslations And (FBuiltLangVer <> NeoLang.Version);
If Result Then
   FBuiltLangVer := NeoLang.Version;
End;

Procedure TNeoTextDefinitions.SetFontFamily(const Value: String);
Begin
If FFontFamily <> Value Then
   Begin
   FFontFamily := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetFontSize(const Value: Single);
Begin
If FFontSize <> Value Then
   Begin
   FFontSize := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetFontColor(const Value: TAlphaColor);
Begin
If FFontColor <> Value Then
   Begin
   FFontColor := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetFontWeight(const Value: TSkFontWeight);
Begin
If FNameWeight <> Value Then
   Begin
   FNameWeight := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetSlant(const Value: TSkFontSlant);
Begin
If FSlant <> Value Then
   Begin
   FSlant := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetHorzAlign(const Value: TTextAlign);
Begin
If FHorzAlign <> Value Then
   Begin
   FHorzAlign := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetVertAlign(const Value: TTextAlign);
Begin
If FVertAlign <> Value Then
   Begin
   FVertAlign := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetWordWrap(const Value: Boolean);
Begin
If FWordWrap <> Value Then
   Begin
   FWordWrap := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetMaxLines(const Value: Integer);
Begin
If FMaxLines <> Value Then
   Begin
   FMaxLines := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetTrimming(const Value: TTextTrimming);
Begin
If FTrimming <> Value Then
   Begin
   FTrimming := Value;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetTextLength(const Value: Single);
Begin
If FTextLength <> Value Then
   Begin
   FTextLength := Value;
   If FTextLength <= 0 Then
      Begin
      FTextLength   := 0;
      FLengthAdjust := TNeoLengthAdjust.laNone;
      End
   Else If FLengthAdjust = TNeoLengthAdjust.laNone Then
      FLengthAdjust := TNeoLengthAdjust.laSpacing;
   DoChange;
   End;
End;

Procedure TNeoTextDefinitions.SetLengthAdjust(const Value: TNeoLengthAdjust);
Begin
If FLengthAdjust <> Value Then
   Begin
   FLengthAdjust := Value;
   DoChange;
   End;
End;

// Fluent API
Function TNeoTextDefinitions.Text      (const aValue: String)                          : TNeoTextDefinitions; Begin Result := Self; SetText(aValue);                        End;
Function TNeoTextDefinitions.Text      (const aLang : TNeoLang; const aValue : String) : TNeoTextDefinitions; Begin Result := Self; SetTextLang(aLang, aValue);             End;
Function TNeoTextDefinitions.Text      (const aItems : Array Of TNeoLangText)          : TNeoTextDefinitions; Begin Result := Self; SetTextLangs(aItems);                   End;
Function TNeoTextDefinitions.FontFamily(const aValue: String)        : TNeoTextDefinitions; Begin Result := Self; SetFontFamily(aValue); FThemeFamilyLocked := True; End;
Function TNeoTextDefinitions.FontSize  (const aValue: Single)        : TNeoTextDefinitions; Begin Result := Self; SetFontSize(aValue); FThemeSizeLocked := True; End;

Function TNeoTextDefinitions.FontWeight(const aValue: Integer) : TNeoTextDefinitions;
Var
   LStep : Integer;
Begin
Result := Self;
LStep  := aValue;
If LStep < 100 Then LStep := 100;
If LStep > 1000 Then LStep := 1000;
LStep := ((LStep + 50) Div 100) * 100;
Case LStep Of
   100:  SetFontWeight(TSkFontWeight.Thin);
   200:  SetFontWeight(TSkFontWeight.ExtraLight);
   300:  SetFontWeight(TSkFontWeight.Light);
   400:  SetFontWeight(TSkFontWeight.Normal);
   500:  SetFontWeight(TSkFontWeight.Medium);
   600:  SetFontWeight(TSkFontWeight.SemiBold);
   700:  SetFontWeight(TSkFontWeight.Bold);
   800:  SetFontWeight(TSkFontWeight.ExtraBold);
   900:  SetFontWeight(TSkFontWeight.Black);
   Else SetFontWeight(TSkFontWeight.ExtraBlack);
   End;
FThemeWeightLocked := True;
End;


Procedure TNeoTextDefinitions.ApplyThemeFont(Const aFont : TNeoFontSpec);
Begin
If (Not FThemeFamilyLocked) And (aFont.FontFamily <> '') Then
   SetFontFamily(aFont.FontFamily);
If (Not FThemeSizeLocked) And (aFont.Size > 0) Then
   SetFontSize(aFont.Size);
If Not FThemeColorLocked Then
   SetFontColor(aFont.Color);
If Not FThemeWeightLocked Then
   SetFontWeight(NeoFontWeightToSkia(aFont.Weight));
If Not FThemeSlantLocked Then
   SetSlant(aFont.Slant);
End;

Procedure TNeoTextDefinitions.LockThemeSize;
Begin
FThemeSizeLocked := True;
End;

Function TNeoTextDefinitions.TextLength(const aValue: Single) : TNeoTextDefinitions;
Begin
Result := Self;
SetTextLength(aValue);
End;

Function TNeoTextDefinitions.FontColor (const aValue: TAlphaColor)   : TNeoTextDefinitions;
Begin
Result := Self;
SetFontColor(aValue);
FThemeColorLocked := True;
End;
Function TNeoTextDefinitions.Thin                                    : TNeoTextDefinitions; Begin Result := Self; SetFontWeight(TSkFontWeight.Thin);      FThemeWeightLocked := True; End;
Function TNeoTextDefinitions.Light                                   : TNeoTextDefinitions; Begin Result := Self; SetFontWeight(TSkFontWeight.Light);     FThemeWeightLocked := True; End;
Function TNeoTextDefinitions.Normal                                  : TNeoTextDefinitions; Begin Result := Self; SetFontWeight(TSkFontWeight.Normal);    FThemeWeightLocked := True; End;
Function TNeoTextDefinitions.Medium                                  : TNeoTextDefinitions; Begin Result := Self; SetFontWeight(TSkFontWeight.Medium);    FThemeWeightLocked := True; End;
Function TNeoTextDefinitions.SemiBold                                : TNeoTextDefinitions; Begin Result := Self; SetFontWeight(TSkFontWeight.SemiBold);  FThemeWeightLocked := True; End;
Function TNeoTextDefinitions.Bold                                    : TNeoTextDefinitions; Begin Result := Self; SetFontWeight(TSkFontWeight.Bold);      FThemeWeightLocked := True; End;
Function TNeoTextDefinitions.ExtraBold                               : TNeoTextDefinitions; Begin Result := Self; SetFontWeight(TSkFontWeight.ExtraBold); FThemeWeightLocked := True; End;
Function TNeoTextDefinitions.Black                                   : TNeoTextDefinitions; Begin Result := Self; SetFontWeight(TSkFontWeight.Black);     FThemeWeightLocked := True; End;
Function TNeoTextDefinitions.Italic                                  : TNeoTextDefinitions; Begin Result := Self; SetSlant(TSkFontSlant.Italic);  FThemeSlantLocked := True; End;
Function TNeoTextDefinitions.Upright                                 : TNeoTextDefinitions; Begin Result := Self; SetSlant(TSkFontSlant.Upright); FThemeSlantLocked := True; End;
Function TNeoTextDefinitions.Oblique                                 : TNeoTextDefinitions; Begin Result := Self; SetSlant(TSkFontSlant.Oblique); FThemeSlantLocked := True; End;
Function TNeoTextDefinitions.HorzAlignLeading                        : TNeoTextDefinitions; Begin Result := Self; SetHorzAlign(TTextAlign.Leading);       End;
Function TNeoTextDefinitions.HorzAlignCenter                         : TNeoTextDefinitions; Begin Result := Self; SetHorzAlign(TTextAlign.Center);        End;
Function TNeoTextDefinitions.HorzAlignTrailing                       : TNeoTextDefinitions; Begin Result := Self; SetHorzAlign(TTextAlign.Trailing);      End;
Function TNeoTextDefinitions.VertAlignLeading                        : TNeoTextDefinitions; Begin Result := Self; SetVertAlign(TTextAlign.Leading);       End;
Function TNeoTextDefinitions.VertAlignCenter                         : TNeoTextDefinitions; Begin Result := Self; SetVertAlign(TTextAlign.Center);        End;
Function TNeoTextDefinitions.VertAlignTrailing                       : TNeoTextDefinitions; Begin Result := Self; SetVertAlign(TTextAlign.Trailing);      End;

Function TNeoTextDefinitions.HorzAlign : TNeoTextAlignValuePicker<TNeoTextDefinitions>;
Begin
Result := TNeoTextAlignValuePicker<TNeoTextDefinitions>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   SetHorzAlign(aValue);
   End, Self);
End;

Function TNeoTextDefinitions.VertAlign : TNeoTextAlignValuePicker<TNeoTextDefinitions>;
Begin
Result := TNeoTextAlignValuePicker<TNeoTextDefinitions>.Create(
   Procedure(aValue : TTextAlign)
   Begin
   SetVertAlign(aValue);
   End, Self);
End;

Function TNeoTextDefinitions.WordWrap  (const aValue: Boolean)       : TNeoTextDefinitions; Begin Result := Self; SetWordWrap(aValue);                    End;
Function TNeoTextDefinitions.MaxLines  (const aValue: Integer)       : TNeoTextDefinitions; Begin Result := Self; SetMaxLines(aValue);                    End;
Function TNeoTextDefinitions.TrimmingNone                            : TNeoTextDefinitions; Begin Result := Self; SetTrimming(TTextTrimming.None);        End;
Function TNeoTextDefinitions.TrimmingCharacter                       : TNeoTextDefinitions; Begin Result := Self; SetTrimming(TTextTrimming.Character);   End;
Function TNeoTextDefinitions.TrimmingWord                            : TNeoTextDefinitions; Begin Result := Self; SetTrimming(TTextTrimming.Word);        End;

Function TNeoTextDefinitions.Trimming : TNeoTextTrimmingValuePicker<TNeoTextDefinitions>;
Begin
Result := TNeoTextTrimmingValuePicker<TNeoTextDefinitions>.Create(
   Procedure(aValue : TTextTrimming)
   Begin
   SetTrimming(aValue);
   End, Self);
End;

{ ============================================================================ }
{ TNeoCoreText }
{ ============================================================================ }

Constructor TNeoCoreText.Create;
Begin
Inherited Create;
HitTest(False); // É recomendável que textos base ignorem toques fluindo para o pai (botão/fundo)
PropWidth      := 100;
PropHeight     := 30;
FDef           := TNeoTextDefinitions.Create(Self);
FDef.OnChanged := DefChanged;
End;

Destructor TNeoCoreText.Destroy;
Begin
FDef.Free;
FParagraph := Nil;
Inherited Destroy;
End;

Procedure TNeoCoreText.SetPropTextSettings(const Value: TNeoTextDefinitions);
Begin
FDef.Assign(Value);
End;

Procedure TNeoCoreText.DefChanged(Sender: TObject);
Begin
UpdateParagraph;
Invalidate(Self);
End;

Procedure TNeoCoreText.Resize;
Begin
Inherited;
UpdateParagraph;
End;

Function LongestLineGaps(const aText: String): Integer;
Var
   LText  : String;
   LStart : Integer;
   Li     : Integer;
   LLen   : Integer;
   LBest  : Integer;
Begin
Result := 0;
LBest  := 0;
LText  := aText.Replace(#13#10, #10).Replace(#13, #10);
LStart := 1;
For Li := 1 To LText.Length + 1 Do
   Begin
   If (Li > LText.Length) Or (LText[Li] = #10) Then
      Begin
      LLen := Li - LStart;
      If LLen > LBest Then
         Begin
         LBest  := LLen;
         Result := LLen - 1;
         If Result < 0 Then Result := 0;
         End;
      LStart := Li + 1;
      End;
   End;
End;

{ Em escala 1 o baseline fracionário cai entre dois pixels e o hinting embaça.
  Em 1.5 o canvas do FMX já está em pixel físico; não mexe nesse caso. }
Procedure SnapTextToDevicePixel(const aCanvas : ISkCanvas; var aX, aY : Single);
{$IFDEF MSWINDOWS}
Var
   M      : TMatrix;
   Sx, Sy : Single;
{$ENDIF}
Begin
{$IFDEF MSWINDOWS}
If aCanvas = Nil Then Exit;
M := aCanvas.GetLocalToDeviceAs3x3;
If (Abs(M.m12) > 0.001) Or (Abs(M.m21) > 0.001) Then Exit;
Sx := M.m11;
Sy := M.m22;
If (Abs(Abs(Sx) - 1) > 0.05) Or (Abs(Abs(Sy) - 1) > 0.05) Then Exit;
aX := Round((aX * Sx) + M.m31) - M.m31;
aY := Round((aY * Sy) + M.m32) - M.m32;
If Sx <> 0 Then aX := aX / Sx;
If Sy <> 0 Then aY := aY / Sy;
{$ENDIF}
End;

Procedure PaintLengthAdjusted(const aCanvas: ISkCanvas; const aPara: ISkParagraph; const aDef: TNeoTextDefinitions; const aPaintX, aPaintY, aNaturalWidth: Single);
Var
   LScale : Single;
   LPivot : Single;
Begin
LScale := 1;
If (aDef <> Nil) And (Not aDef.PropWordWrap) And (aDef.PropLengthAdjust = TNeoLengthAdjust.laSpacingAndGlyphs) And (aDef.PropTextLength > 0) And (aNaturalWidth > 0) Then
   LScale := aDef.PropTextLength / aNaturalWidth;

If (LScale > 0.999) And (LScale < 1.001) Then
   Begin
   aPara.Paint(aCanvas, aPaintX, aPaintY);
   Exit;
   End;

LPivot := aPaintX;
If aDef.PropHorzAlign = TTextAlign.Center Then
   LPivot := aPaintX + (aNaturalWidth * 0.5)
Else If aDef.PropHorzAlign = TTextAlign.Trailing Then
   LPivot := aPaintX + aNaturalWidth;

aCanvas.Save;
aCanvas.Translate(LPivot, aPaintY);
aCanvas.Scale(LScale, 1);
aCanvas.Translate(-LPivot, -aPaintY);
aPara.Paint(aCanvas, aPaintX, aPaintY);
aCanvas.Restore;
End;

Procedure TNeoCoreText.UpdateParagraph;
Var
   LParaStyle   : ISkParagraphStyle;
   LTextStyle   : ISkTextStyle;
   LBuilder     : ISkParagraphBuilder;
   LGaps        : Integer;
   LSpacing     : Single;
Begin
If FDef = Nil Then Exit;

If (PropWidth <= 0) Or (PropHeight <= 0) Then
   Begin
   FParagraph := Nil;
   Exit;
   End;

// Se não há texto, poupa processamento
If FDef.PropText = '' Then
   Begin
   FParagraph := Nil;
   Exit;
   End;

LParaStyle := TSkParagraphStyle.Create;
LTextStyle := TSkTextStyle.Create;

// Tratamento de Fontes
If FDef.PropFontFamily <> '' Then
   LTextStyle.SetFontFamilies([FDef.PropFontFamily]);
LTextStyle.FontSize  := FDef.PropFontSize;
LTextStyle.Color     := FDef.PropFontColor;
LTextStyle.FontStyle := TSkFontStyle.Create(FDef.PropFontWeight, TSkFontWidth.Normal, FDef.PropFontSlant);

// Multiline e Wrap
If FDef.PropMaxLines > 0 Then
   LParaStyle.MaxLines := FDef.PropMaxLines;

   { Se não há WordWrap e nem MaxLines definido, forçamos 1 linha APENAS se não houver quebras manuais }
   if (not FDef.PropWordWrap) and (FDef.PropMaxLines = 0) then
      begin
      if not FDef.PropText.Contains(#10) and not FDef.PropText.Contains(#13) then
         LParaStyle.MaxLines := 1;
      end;

// Ellipsis behavior
If FDef.PropTrimming <> TTextTrimming.None Then
   Begin
   LParaStyle.Ellipsis := '...'; // Trimming usando "..." tradicional
   End;

// Alinhamento Horizontal do Parágrafo nativo do Skia Paragraph
Case FDef.PropHorzAlign Of
   TTextAlign.Leading  : LParaStyle.TextAlign := TSkTextAlign.Left;
   TTextAlign.Center   : LParaStyle.TextAlign := TSkTextAlign.Center;
   TTextAlign.Trailing : LParaStyle.TextAlign := TSkTextAlign.Right;
   End;

LParaStyle.TextStyle := LTextStyle;

LBuilder := TSkParagraphBuilder.Create(LParaStyle);

LBuilder.PushStyle(LTextStyle);
LBuilder.AddText(FDef.PropText.Replace(#13#10, #10).Replace(#13, #10));
LBuilder.Pop;

FParagraph := LBuilder.Build;

If (FDef.PropLengthAdjust = TNeoLengthAdjust.laSpacing) And (FDef.PropTextLength > 0) Then
   Begin
   FParagraph.Layout(1000000);
   LGaps := LongestLineGaps(FDef.PropText);
   If (LGaps > 0) And (FParagraph.MaxIntrinsicWidth > 0) Then
      Begin
      LSpacing := (FDef.PropTextLength - FParagraph.MaxIntrinsicWidth) / LGaps;
      LTextStyle.LetterSpacing := LSpacing;
      LBuilder := TSkParagraphBuilder.Create(LParaStyle);
      LBuilder.PushStyle(LTextStyle);
      LBuilder.AddText(FDef.PropText.Replace(#13#10, #10).Replace(#13, #10));
      LBuilder.Pop;
      FParagraph := LBuilder.Build;
      End;
   End;

   { Sempre faz o Layout com a largura do componente p/ o TextAlign do Skia funcionar }
   FParagraph.Layout(PropWidth);
End;

Function TNeoCoreText.GetContentWidth : Single;
Begin
If Assigned(FParagraph) Then
   Result := FParagraph.MaxIntrinsicWidth
Else
   Result := 0;
If (Not FDef.PropWordWrap) And (FDef.PropLengthAdjust = TNeoLengthAdjust.laSpacingAndGlyphs) And (FDef.PropTextLength > 0) Then
   Result := FDef.PropTextLength;
End;

Function TNeoCoreText.GetContentHeight : Single;
Begin
If Assigned(FParagraph) Then
   Result := FParagraph.Height
Else
   Result := 0;
End;

Function TNeoCoreText.GetCursorRectsForRange(const aStart, aEnd: Cardinal): TArray<TSkTextBox>;
Begin
If Assigned(FParagraph) Then
   Result := FParagraph.GetRectsForRange(aStart, aEnd, TSkRectHeightStyle.Tight, TSkRectWidthStyle.Tight)
Else
   SetLength(Result, 0);
End;

Function TNeoCoreText.GetPositionFromCoordinate(const aX, aY: Single): Integer;
Var
   LAffinity: TSkPositionAffinity;
Begin
If Assigned(FParagraph) Then
   Begin
   LAffinity := FParagraph.GetGlyphPositionAtCoordinate(aX, aY);
   Result    := LAffinity.Position;
   End
Else
   Result := 0;
End;

Procedure TNeoCoreText.PaintBackground(const aCanvas: ISkCanvas);
Var
   LPaintX, LPaintY : Single;
   LParaHeight      : Single;
Begin
inherited;
if (PropWidth <= 0) or (PropHeight <= 0) or (PropOpacity <= 0) then Exit;

{ Garante que o parágrafo esteja criado ou atualizado quando mudar o idioma }
if (FParagraph = nil) or FDef.ConsumeLanguageChange then
   UpdateParagraph;

if FParagraph = nil then Exit;

// Tratamento do Alinhamento Vertical p/ renderização
LParaHeight := FParagraph.Height;

// Y (Vertical)
Case FDef.PropVertAlign Of
   TTextAlign.Leading:  LPaintY := 0;
   TTextAlign.Center:   LPaintY := (PropHeight - LParaHeight) / 2;
   TTextAlign.Trailing: LPaintY := PropHeight - LParaHeight;
   Else                 LPaintY := 0;
   End;

// X (Horizontal)
// O próprio Paragraph do Skia resolve o alinhamento horizontal se passarmos a largura no Layout.
LPaintX := 0;
SnapTextToDevicePixel(aCanvas, LPaintX, LPaintY);

// Aplicação de Opacidade no Texto
If PropOpacity < 1.0 Then
   Begin
   aCanvas.SaveLayerAlpha(Round(PropOpacity * 255));
   End;

PaintLengthAdjusted(aCanvas, FParagraph, FDef, LPaintX, LPaintY, FParagraph.MaxIntrinsicWidth);

If PropOpacity < 1.0 Then
   Begin
   aCanvas.Restore;
   End;
End;

{ ---------------------------------------------------------------------------- }
{ IMPLEMENTAÇÃO DAS ROTINAS ESTÁTICAS DE CLASSE                                }
{ ---------------------------------------------------------------------------- }

Class Function TNeoCoreText.CreateParagraph(const aDef: TNeoTextDefinitions; const aBoundsWidth: Single): ISkParagraph;
Var
   LParaStyle   : ISkParagraphStyle;
   LTextStyle   : ISkTextStyle;
   LBuilder     : ISkParagraphBuilder;
   LGaps        : Integer;
   LSpacing     : Single;
Begin
If (aDef = Nil) Or (aDef.PropText = '') Then
   Exit(Nil);

LTextStyle           := TSkTextStyle.Create;
LTextStyle.Color     := aDef.PropFontColor;
LTextStyle.FontSize  := aDef.PropFontSize;
LTextStyle.FontStyle := TSkFontStyle.Create(aDef.PropFontWeight, TSkFontWidth.Normal, aDef.PropFontSlant);

If String.IsNullOrWhiteSpace(aDef.PropFontFamily) Then
   LTextStyle.FontFamilies := ['Inter']
Else
   LTextStyle.FontFamilies := [aDef.PropFontFamily];

LParaStyle := TSkParagraphStyle.Create;
// Configurações do ParagraphStyle (MaxLines, Trimming)
if aDef.PropMaxLines > 0 then
   LParaStyle.MaxLines := aDef.PropMaxLines
else if not aDef.PropWordWrap then
   begin
   { Respeita quebras manuais no modo estático também }
   if not aDef.PropText.Contains(#10) and not aDef.PropText.Contains(#13) then
      LParaStyle.MaxLines := 1;
   end;

Case aDef.PropTrimming Of
   TTextTrimming.Character: LParaStyle.Ellipsis := '...';
   TTextTrimming.Word:      LParaStyle.Ellipsis := '...';
   End;

LParaStyle.TextStyle := LTextStyle;

If aDef.PropWordWrap Then
   Begin
   Case aDef.PropHorzAlign Of
      TTextAlign.Leading  : LParaStyle.TextAlign := TSkTextAlign.Left;
      TTextAlign.Center   : LParaStyle.TextAlign := TSkTextAlign.Center;
      TTextAlign.Trailing : LParaStyle.TextAlign := TSkTextAlign.Right;
      End;
   End
Else
   LParaStyle.TextAlign := TSkTextAlign.Left;

LBuilder := TSkParagraphBuilder.Create(LParaStyle);
LBuilder.PushStyle(LTextStyle);
{ Normaliza as quebras de linha para #10 (o Skia prefere LF para quebrar linhas) }
LBuilder.AddText(aDef.PropText.Replace(#13#10, #10).Replace(#13, #10));
LBuilder.Pop;

Result := LBuilder.Build;

If (aDef.PropLengthAdjust = TNeoLengthAdjust.laSpacing) And (aDef.PropTextLength > 0) Then
   Begin
   Result.Layout(1000000);
   LGaps := LongestLineGaps(aDef.PropText);
   If (LGaps > 0) And (Result.MaxIntrinsicWidth > 0) Then
      Begin
      LSpacing := (aDef.PropTextLength - Result.MaxIntrinsicWidth) / LGaps;
      LTextStyle.LetterSpacing := LSpacing;
      LBuilder := TSkParagraphBuilder.Create(LParaStyle);
      LBuilder.PushStyle(LTextStyle);
      LBuilder.AddText(aDef.PropText.Replace(#13#10, #10).Replace(#13, #10));
      LBuilder.Pop;
      Result := LBuilder.Build;
      End;
   End;

// Layout
If aDef.PropWordWrap Then
   Result.Layout(aBoundsWidth)
Else
   Result.Layout(1000000.0); // Impede de quebrar (sem usar Single.MaxValue para evitar overflow de Matrix no Skia)
End;

Class Function TNeoCoreText.MeasureWidth(const aDef: TNeoTextDefinitions; const aBoundsWidth: Single): Single;
Var
   LPara : ISkParagraph;
Begin
LPara := CreateParagraph(aDef, aBoundsWidth);
If Assigned(LPara) Then
   Result := LPara.MaxIntrinsicWidth
Else
   Result := 0;
If (aDef <> Nil) And (Not aDef.PropWordWrap) And (aDef.PropLengthAdjust = TNeoLengthAdjust.laSpacingAndGlyphs) And (aDef.PropTextLength > 0) Then
   Result := aDef.PropTextLength;
End;

Class Function TNeoCoreText.MeasureHeight(const aDef: TNeoTextDefinitions; const aBoundsWidth: Single): Single;
Var
   LPara : ISkParagraph;
Begin
LPara := CreateParagraph(aDef, aBoundsWidth);
If Assigned(LPara) Then
   Result := LPara.Height
Else
   Result := 0;
End;

Class Function TNeoCoreText.MeasureCachedWidth(const aDef: TNeoTextDefinitions; var aParagraphCache: ISkParagraph; const aBoundsWidth: Single): Single;
Begin
If (aDef <> Nil) And aDef.ConsumeLanguageChange Then
   aParagraphCache := Nil;
If aParagraphCache = Nil Then
   aParagraphCache := CreateParagraph(aDef, aBoundsWidth)
Else
   aParagraphCache.Layout(aBoundsWidth);

If Assigned(aParagraphCache) Then
   Result := aParagraphCache.MaxIntrinsicWidth
Else
   Result := 0;
If (aDef <> Nil) And (Not aDef.PropWordWrap) And (aDef.PropLengthAdjust = TNeoLengthAdjust.laSpacingAndGlyphs) And (aDef.PropTextLength > 0) Then
   Result := aDef.PropTextLength;
End;

Class Function TNeoCoreText.MeasureCachedHeight(const aDef: TNeoTextDefinitions; var aParagraphCache: ISkParagraph; const aBoundsWidth: Single): Single;
Begin
If (aDef <> Nil) And aDef.ConsumeLanguageChange Then
   aParagraphCache := Nil;
If aParagraphCache = Nil Then
   aParagraphCache := CreateParagraph(aDef, aBoundsWidth)
Else
   aParagraphCache.Layout(aBoundsWidth);

If Assigned(aParagraphCache) Then
   Result := aParagraphCache.Height
Else
   Result := 0;
End;

Class Procedure TNeoCoreText.DrawText(const aCanvas: ISkCanvas; const aDef: TNeoTextDefinitions; const aRect: TRectF; const aOpacity: Single);
Var
   LPara : ISkParagraph;
   LPaintX, LPaintY : Single;
   LParaHeight, LParaWidth : Single;
Begin
If (aRect.Width <= 0) Or (aRect.Height <= 0) Or (aOpacity <= 0) Or (aDef = Nil) Then Exit;
If aDef.PropText = '' Then Exit;

LPara := CreateParagraph(aDef, aRect.Width);
If LPara = Nil Then Exit;

LParaHeight := LPara.Height;
LParaWidth  := LPara.MaxIntrinsicWidth;

// Y (Vertical)
Case aDef.PropVertAlign Of
   TTextAlign.Leading:  LPaintY := aRect.Top;
   TTextAlign.Center:   LPaintY := aRect.Top + ((aRect.Height - LParaHeight) / 2);
   TTextAlign.Trailing: LPaintY := aRect.Bottom - LParaHeight;
   Else                 LPaintY := aRect.Top;
   End;

// X (Horizontal)
LPaintX := aRect.Left;
If Not aDef.PropWordWrap Then
   Begin
   Case aDef.PropHorzAlign Of
      TTextAlign.Center:   LPaintX := aRect.Left + ((aRect.Width - LParaWidth) / 2);
      TTextAlign.Trailing: LPaintX := aRect.Right - LParaWidth;
      End;
   End;

SnapTextToDevicePixel(aCanvas, LPaintX, LPaintY);

// Aplicação de Opacidade no Texto
If aOpacity < 1.0 Then
   aCanvas.SaveLayerAlpha(Round(aOpacity * 255));

PaintLengthAdjusted(aCanvas, LPara, aDef, LPaintX, LPaintY, LParaWidth);

If aOpacity < 1.0 Then
   aCanvas.Restore;
End;

Class Procedure TNeoCoreText.DrawCachedText(const aCanvas: ISkCanvas; const aDef: TNeoTextDefinitions; const aRect: TRectF; var aParagraphCache: ISkParagraph; const aOpacity: Single);
Var
   LPaintX, LPaintY : Single;
   LParaHeight, LParaWidth : Single;
Begin
If (aRect.Width <= 0) Or (aRect.Height <= 0) Or (aOpacity <= 0) Or (aDef = Nil) Then Exit;
If aDef.PropText = '' Then Exit;

If aDef.ConsumeLanguageChange Then
   aParagraphCache := Nil;

If aParagraphCache = Nil Then
   aParagraphCache := CreateParagraph(aDef, aRect.Width)
Else
   Begin
   If aDef.PropWordWrap Then
      aParagraphCache.Layout(aRect.Width)
   Else
      aParagraphCache.Layout(1000000.0);
   End;

If aParagraphCache = Nil Then Exit;

LParaHeight := aParagraphCache.Height;
LParaWidth  := aParagraphCache.MaxIntrinsicWidth;

// Y (Vertical)
Case aDef.PropVertAlign Of
   TTextAlign.Leading:  LPaintY := aRect.Top;
   TTextAlign.Center:   LPaintY := aRect.Top + ((aRect.Height - LParaHeight) / 2);
   TTextAlign.Trailing: LPaintY := aRect.Bottom - LParaHeight;
   Else                 LPaintY := aRect.Top;
   End;

// X (Horizontal)
LPaintX := aRect.Left;
If Not aDef.PropWordWrap Then
   Begin
   Case aDef.PropHorzAlign Of
      TTextAlign.Center:   LPaintX := aRect.Left + ((aRect.Width - LParaWidth) / 2);
      TTextAlign.Trailing: LPaintX := aRect.Right - LParaWidth;
      End;
   End;

SnapTextToDevicePixel(aCanvas, LPaintX, LPaintY);

// Aplicação de Opacidade no Texto
If aOpacity < 1.0 Then
   aCanvas.SaveLayerAlpha(Round(aOpacity * 255));

PaintLengthAdjusted(aCanvas, aParagraphCache, aDef, LPaintX, LPaintY, LParaWidth);

If aOpacity < 1.0 Then
   aCanvas.Restore;
End;

End.
