{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
*******************************************************************************}
Unit NeoUI.Edit.Types;

Interface

Uses
   System.Classes,
   System.SysUtils,
   System.UITypes,
   System.Skia,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.Theme,
   NeoUI.CoreText,
   NeoUI.CoreIcon;

Type

   TNeoEditTextKind = (etkLabel, etkHint, etkHelp, etkError);

   TNeoInputDecoration<T : Class> = Class;
   TNeoEditTextThemeBuilder<T : Class> = Class;
   TNeoEditTextBuilder<T : Class> = Class;

   { Cor de texto do fragmento. N�o � o Theme do widget. }
   TNeoEditTextThemeBuilder<T : Class> = Class
   Private
      FOwner : TNeoEditTextBuilder<T>;
      Function Pick(Const aRole : TNeoRole) : TNeoEditTextBuilder<T>;
   Public
      Constructor Create(aOwner : TNeoEditTextBuilder<T>);
      Function Main      : TNeoEditTextBuilder<T>;
      Function Primary   : TNeoEditTextBuilder<T>;
      Function Secondary : TNeoEditTextBuilder<T>;
      Function Accent    : TNeoEditTextBuilder<T>;
   End;

   { Caption, fonte e cor de um texto do Edit. Done devolve a decora��o. }
   TNeoEditTextBuilder<T : Class> = Class
   Private
      FDecoration : TNeoInputDecoration<T>;
      FKind       : TNeoEditTextKind;
      Function Style : TNeoTextDefinitions;
   Public
      Constructor Create(aDecoration : TNeoInputDecoration<T>; aKind : TNeoEditTextKind);
      Function Caption(Const aValue : String) : TNeoEditTextBuilder<T>; Overload;
      Function Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoEditTextBuilder<T>; Overload;
      Function Caption(Const aItems : Array Of TNeoLangText) : TNeoEditTextBuilder<T>; Overload;
      Function Text : TNeoTextDefBuilder<TNeoEditTextBuilder<T>>;
      Function Theme : TNeoEditTextThemeBuilder<T>;
      Function Done : TNeoInputDecoration<T>;
      Procedure SetTone(Const aTone : TNeoRole);
   End;

   { Decora��o do Campo de Entrada (Inspirado no Flutter InputDecoration) }
   TNeoInputDecoration<T : Class> = Class(TPersistent)
   Private
      FOwner              : T;
      FLabelText          : String;
      FHintText           : String;
      FHelperText         : String;
      FErrorText          : String;
      FPrefixIconName     : String;
      FPrefixIcon         : TNeoIconDefinitions;
      FSuffixIconName     : String;
      FFloatingLabel      : Boolean;
      FPromptType         : TNeoPromptType;
      FValueStyle         : TNeoTextDefinitions;
      FLabelStyle         : TNeoTextDefinitions;
      FHintStyle          : TNeoTextDefinitions;
      FHelpStyle          : TNeoTextDefinitions;
      FErrorStyle         : TNeoTextDefinitions;
      FLabelTone          : TNeoRole;
      FHintTone           : TNeoRole;
      FHelpTone           : TNeoRole;
      FErrorTone          : TNeoRole;
      FLabelToneSet       : Boolean;
      FHintToneSet        : Boolean;
      FHelpToneSet        : Boolean;
      FErrorToneSet       : Boolean;
      FColorFocus         : TAlphaColor;
      FColorUnfocus       : TAlphaColor;
      FColorFocusSet      : Boolean;
      FColorUnfocusSet    : Boolean;
      FColorError         : TAlphaColor;
      FLabelColorFocus    : TAlphaColor;
      FLabelColorUnfocus  : TAlphaColor;
      FHintColor          : TAlphaColor;
      FOnChanged          : TNotifyEvent;
      Procedure StyleChanged(Sender : TObject);
      Function  StyleHasOverrides(Const aStyle : TNeoTextDefinitions) : Boolean;
      Function  EffectiveFontFamily(Const aStyle : TNeoTextDefinitions) : String;
      Function  EffectiveFontSize  (Const aStyle : TNeoTextDefinitions; Const aReduce : Single = 0) : Single;
      Function  EffectiveFontWeight (Const aStyle : TNeoTextDefinitions) : TSkFontWeight;
      Function  GetFontFamily : String;
      Function  GetFontSize   : Single;
      Function  GetFontWeight : TSkFontWeight;
      Function  GetLabelText  : String;
      Function  GetHintText   : String;
      Function  GetHelperText : String;
      Function  GetErrorText  : String;
      Procedure SetErrorText     (Const aValue : String);
      Procedure SetHelperText    (Const aValue : String);
      Procedure SetHintText      (Const aValue : String);
      Procedure SetLabelText     (Const aValue : String);
      Procedure SetPrefixIconName(Const aValue : String);
      Procedure PrefixIconDefChanged(Sender : TObject);
      Procedure SetSuffixIconName(Const aValue : String);
      Procedure SetFloatingLabel (Const aValue : Boolean);
      Procedure SetPromptType    (Const aValue : TNeoPromptType);
      Procedure SetFontFamily    (Const aValue : String);
      Procedure SetFontSize      (Const aValue : Single);
      Procedure SetFontWeight    (Const aValue : TSkFontWeight);
      Procedure SetColorFocus    (Const aValue : TAlphaColor);
      Procedure SetColorUnfocus  (Const aValue : TAlphaColor);
      Procedure SetColorError    (Const aValue : TAlphaColor);
      Procedure SetLabelColorFocus   (Const aValue : TAlphaColor);
      Procedure SetLabelColorUnfocus (Const aValue : TAlphaColor);
      Procedure SetHintColor         (Const aValue : TAlphaColor);
   Public
      Constructor Create(Const aOwner : T);
      Destructor  Destroy; Override;
      Procedure Assign(Source : TPersistent); Override;

      Function Text                                          : TNeoTextDefBuilder<TNeoInputDecoration<T>>;
      Function Prompt                                        : TNeoEditTextBuilder<T>;
      Function Hint                                          : TNeoEditTextBuilder<T>;
      Function Help                                          : TNeoEditTextBuilder<T>;
      Function Error                                         : TNeoEditTextBuilder<T>;
      Function ValueFontColor(Out aLocked : Boolean) : TAlphaColor;
      Function ValueFontSlant : TSkFontSlant;
      Procedure ApplyValueTheme(Const aFont : TNeoFontSpec);
      Function TextStyle(Const aKind : TNeoEditTextKind) : TNeoTextDefinitions;
      Function TextTone(Const aKind : TNeoEditTextKind) : TNeoRole;
      Function TextToneSet(Const aKind : TNeoEditTextKind) : Boolean;

      Function LabelFontFamily                               : String;
      Function LabelFontSize   (Const aReduce : Single = 0)  : Single;
      Function LabelFontWeight                               : TSkFontWeight;
      Function HintFontFamily                                : String;
      Function HintFontSize                                  : Single;
      Function HintFontWeight                                : TSkFontWeight;

      { M�todos Fluentes (DSL) }
      Function Done                                          : T;
      Function PrefixIconName(Const aValue : String)         : TNeoInputDecoration<T>; Overload;
      Function PrefixIconName                                : String;                Overload;
      Function PrefixIcon                                    : TNeoIconDefBuilder<TNeoInputDecoration<T>>;
      Function SuffixIconName(Const aValue : String)         : TNeoInputDecoration<T>; Overload;
      Function SuffixIconName                                : String;                Overload;
      Function FloatingLabel (Const aValue : Boolean)        : TNeoInputDecoration<T>; Overload;
      Function FloatingLabel                                 : Boolean;               Overload;
      Function PromptType                                    : TNeoPromptType;
      Function FontFamily    (Const aValue : String)         : TNeoInputDecoration<T>; Overload;
      Function FontFamily                                    : String;                Overload;
      Function FontSize      (Const aValue : Single)         : TNeoInputDecoration<T>; Overload;
      Function FontSize                                      : Single;                Overload;
      Function FontWeight                                    : TSkFontWeight;
      Function Thin                                          : TNeoInputDecoration<T>;
      Function Light                                         : TNeoInputDecoration<T>;
      Function Normal                                        : TNeoInputDecoration<T>;
      Function Medium                                        : TNeoInputDecoration<T>;
      Function SemiBold                                      : TNeoInputDecoration<T>;
      Function Bold                                          : TNeoInputDecoration<T>;
      Function ExtraBold                                     : TNeoInputDecoration<T>;
      Function Black                                         : TNeoInputDecoration<T>;
      Function ColorFocus    (Const aValue : TAlphaColor)    : TNeoInputDecoration<T>; Overload;
      Function ColorFocus                                    : TAlphaColor;           Overload;
      Function ColorUnfocus  (Const aValue : TAlphaColor)    : TNeoInputDecoration<T>; Overload;
      Function ColorUnfocus                                  : TAlphaColor;           Overload;
      Function ColorError    (Const aValue : TAlphaColor)    : TNeoInputDecoration<T>; Overload;
      Function ColorError                                    : TAlphaColor;           Overload;

      Property OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
      Property PropPrefixIcon : TNeoIconDefinitions Read FPrefixIcon;
      Property PropLabelText     : String  Read GetLabelText     Write SetLabelText;
      Property PropHintText      : String  Read GetHintText      Write SetHintText;
      Property PropHelperText    : String  Read GetHelperText    Write SetHelperText;
      Property PropErrorText     : String  Read GetErrorText     Write SetErrorText;
      Property PropPrefixIconName: String  Read FPrefixIconName  Write SetPrefixIconName;
      Property PropSuffixIconName: String  Read FSuffixIconName  Write SetSuffixIconName;
      Property PropFloatingLabel : Boolean Read FFloatingLabel Default True;
      Property PropPromptType    : TNeoPromptType Read FPromptType Write SetPromptType Default TNeoPromptType.ptInside;
      Property PropFontFamily    : String        Read GetFontFamily   Write SetFontFamily;
      Property PropFontSize      : Single        Read GetFontSize     Write SetFontSize;
      Property PropFontWeight    : TSkFontWeight Read GetFontWeight   Write SetFontWeight Default TSkFontWeight.Normal;
      Property PropColorFocus    : TAlphaColor Read FColorFocus;
      Property PropColorUnfocus  : TAlphaColor Read FColorUnfocus;
      Property PropColorFocusSet   : Boolean Read FColorFocusSet;
      Property PropColorUnfocusSet : Boolean Read FColorUnfocusSet;
      Property PropColorError    : TAlphaColor Read FColorError   Write SetColorError;
      Property PropLabelColorFocus   : TAlphaColor Read FLabelColorFocus;
      Property PropLabelColorUnfocus : TAlphaColor Read FLabelColorUnfocus;
      Property PropHintColor         : TAlphaColor Read FHintColor;
   End;

   { Eventos }
   TNeoEditorActionEvent      = Procedure(Sender : TObject; ActionId : Integer; Var Handled : Boolean) Of Object;
   TNeoKeyDownEvent           = Procedure(Sender : TObject; Var Key : Word; Var KeyChar : WideChar; Shift : TShiftState) Of Object;
   TNeoFocusChangeEvent       = Procedure(Sender : TObject; HasFocus : Boolean) Of Object;

Implementation

{ TNeoInputDecoration<T> }

Constructor TNeoInputDecoration<T>.Create(Const aOwner : T);
Begin
Inherited Create;
FOwner         := aOwner;
FFloatingLabel := True;
FPromptType    := TNeoPromptType.ptInside;
FValueStyle    := TNeoTextDefinitions.Create(Nil);
FLabelStyle    := TNeoTextDefinitions.Create(Nil);
FHintStyle     := TNeoTextDefinitions.Create(Nil);
FHelpStyle     := TNeoTextDefinitions.Create(Nil);
FErrorStyle    := TNeoTextDefinitions.Create(Nil);
FLabelTone     := TNeoRole.nrAccent;
FHintTone      := TNeoRole.nrSecondary;
FHelpTone      := TNeoRole.nrSecondary;
FErrorTone     := TNeoRole.nrAccent;
FValueStyle.PropFontFamily := 'Inter';
FValueStyle.PropFontSize   := 16;
FValueStyle.PropFontWeight := TSkFontWeight.Normal;
FValueStyle.OnChanged      := StyleChanged;
FLabelStyle.PropFontSize   := 0;
FLabelStyle.OnChanged      := StyleChanged;
FHintStyle.PropFontSize    := 0;
FHintStyle.OnChanged       := StyleChanged;
FHelpStyle.PropFontSize    := 12;
FHelpStyle.OnChanged       := StyleChanged;
FErrorStyle.PropFontSize   := 12;
FErrorStyle.OnChanged      := StyleChanged;
FPrefixIcon               := TNeoIconDefinitions.Create(Nil);
FPrefixIcon.OnChanged     := PrefixIconDefChanged;
FColorFocus    := TAlphaColors.Blue;
FColorUnfocus  := TAlphaColors.Gray;
FColorError    := TAlphaColors.Red;
FLabelColorFocus   := TAlphaColors.Null;
FLabelColorUnfocus := TAlphaColors.Null;
FHintColor         := TAlphaColors.Null;
End;

Destructor TNeoInputDecoration<T>.Destroy;
Begin
FValueStyle.Free;
FLabelStyle.Free;
FHintStyle.Free;
FHelpStyle.Free;
FErrorStyle.Free;
FPrefixIcon.Free;
Inherited Destroy;
End;

Procedure TNeoInputDecoration<T>.StyleChanged(Sender : TObject);
Begin
If Sender = FLabelStyle Then
   If FLabelText <> FLabelStyle.PropText Then
      FLabelText := FLabelStyle.PropText;
If Sender = FHintStyle Then
   If FHintText <> FHintStyle.PropText Then
      FHintText := FHintStyle.PropText;
If Sender = FHelpStyle Then
   If FHelperText <> FHelpStyle.PropText Then
      FHelperText := FHelpStyle.PropText;
If Sender = FErrorStyle Then
   If FErrorText <> FErrorStyle.PropText Then
      FErrorText := FErrorStyle.PropText;
If Assigned(FOnChanged) Then
   FOnChanged(Self);
End;

Function TNeoInputDecoration<T>.StyleHasOverrides(Const aStyle : TNeoTextDefinitions) : Boolean;
Begin
Result := (aStyle.PropFontFamily <> '') Or (aStyle.PropFontSize > 0);
End;

Function TNeoInputDecoration<T>.EffectiveFontFamily(Const aStyle : TNeoTextDefinitions) : String;
Begin
If aStyle.PropFontFamily <> '' Then
   Result := aStyle.PropFontFamily
Else
   Result := FValueStyle.PropFontFamily;
End;

Function TNeoInputDecoration<T>.EffectiveFontSize(Const aStyle : TNeoTextDefinitions; Const aReduce : Single) : Single;
Begin
If aStyle.PropFontSize > 0 Then
   Result := aStyle.PropFontSize - aReduce
Else
   Result := FValueStyle.PropFontSize - aReduce;
End;

Function TNeoInputDecoration<T>.EffectiveFontWeight(Const aStyle : TNeoTextDefinitions) : TSkFontWeight;
Begin
If StyleHasOverrides(aStyle) Then
   Result := aStyle.PropFontWeight
Else
   Result := FValueStyle.PropFontWeight;
End;

Function TNeoInputDecoration<T>.Text : TNeoTextDefBuilder<TNeoInputDecoration<T>>;
Begin
Result := TNeoTextDefBuilder<TNeoInputDecoration<T>>.Create(Self, FValueStyle);
End;

Function TNeoInputDecoration<T>.LabelFontFamily : String;
Begin
Result := EffectiveFontFamily(FLabelStyle);
End;

Function TNeoInputDecoration<T>.LabelFontSize(Const aReduce : Single) : Single;
Begin
Result := EffectiveFontSize(FLabelStyle, aReduce);
End;

Function TNeoInputDecoration<T>.LabelFontWeight : TSkFontWeight;
Begin
Result := EffectiveFontWeight(FLabelStyle);
End;

Function TNeoInputDecoration<T>.HintFontFamily : String;
Begin
Result := EffectiveFontFamily(FHintStyle);
End;

Function TNeoInputDecoration<T>.HintFontSize : Single;
Begin
Result := EffectiveFontSize(FHintStyle, 0);
End;

Function TNeoInputDecoration<T>.HintFontWeight : TSkFontWeight;
Begin
Result := EffectiveFontWeight(FHintStyle);
End;

Procedure TNeoInputDecoration<T>.Assign(Source : TPersistent);
Begin
If Source Is TNeoInputDecoration<T> Then
   Begin
   FLabelText      := TNeoInputDecoration<T>(Source).PropLabelText;
   FHintText       := TNeoInputDecoration<T>(Source).PropHintText;
   FHelperText     := TNeoInputDecoration<T>(Source).PropHelperText;
   FErrorText      := TNeoInputDecoration<T>(Source).PropErrorText;
   FPrefixIconName := TNeoInputDecoration<T>(Source).PropPrefixIconName;
   FPrefixIcon.OnChanged := Nil;
   Try
      FPrefixIcon.Assign(TNeoInputDecoration<T>(Source).PropPrefixIcon);
      If TNeoInputDecoration<T>(Source).PropPrefixIcon.PropThemeColorLocked Then
         FPrefixIcon.Color(TNeoInputDecoration<T>(Source).PropPrefixIcon.PropColor);
   Finally
      FPrefixIcon.OnChanged := PrefixIconDefChanged;
   End;
   FPrefixIconName := FPrefixIcon.PropName;
   FSuffixIconName := TNeoInputDecoration<T>(Source).PropSuffixIconName;
   FFloatingLabel  := TNeoInputDecoration<T>(Source).PropFloatingLabel;
   FPromptType     := TNeoInputDecoration<T>(Source).PropPromptType;
   FValueStyle.PropFontFamily := TNeoInputDecoration<T>(Source).PropFontFamily;
   FValueStyle.PropFontSize   := TNeoInputDecoration<T>(Source).PropFontSize;
   FValueStyle.PropFontWeight := TNeoInputDecoration<T>(Source).PropFontWeight;
   FLabelStyle.PropFontFamily := TNeoInputDecoration<T>(Source).FLabelStyle.PropFontFamily;
   FLabelStyle.PropFontSize   := TNeoInputDecoration<T>(Source).FLabelStyle.PropFontSize;
   FLabelStyle.PropFontWeight := TNeoInputDecoration<T>(Source).FLabelStyle.PropFontWeight;
   FHintStyle.PropFontFamily  := TNeoInputDecoration<T>(Source).FHintStyle.PropFontFamily;
   FHintStyle.PropFontSize    := TNeoInputDecoration<T>(Source).FHintStyle.PropFontSize;
   FHintStyle.PropFontWeight  := TNeoInputDecoration<T>(Source).FHintStyle.PropFontWeight;
   FHelpStyle.PropFontFamily  := TNeoInputDecoration<T>(Source).FHelpStyle.PropFontFamily;
   FHelpStyle.PropFontSize    := TNeoInputDecoration<T>(Source).FHelpStyle.PropFontSize;
   FHelpStyle.PropFontWeight  := TNeoInputDecoration<T>(Source).FHelpStyle.PropFontWeight;
   If TNeoInputDecoration<T>(Source).FHelpStyle.PropThemeColorLocked Then
      FHelpStyle.PropFontColor := TNeoInputDecoration<T>(Source).FHelpStyle.PropFontColor;
   FErrorStyle.PropFontFamily := TNeoInputDecoration<T>(Source).FErrorStyle.PropFontFamily;
   FErrorStyle.PropFontSize   := TNeoInputDecoration<T>(Source).FErrorStyle.PropFontSize;
   FErrorStyle.PropFontWeight := TNeoInputDecoration<T>(Source).FErrorStyle.PropFontWeight;
   If TNeoInputDecoration<T>(Source).FErrorStyle.PropThemeColorLocked Then
      FErrorStyle.PropFontColor := TNeoInputDecoration<T>(Source).FErrorStyle.PropFontColor;
   FLabelTone     := TNeoInputDecoration<T>(Source).FLabelTone;
   FHintTone      := TNeoInputDecoration<T>(Source).FHintTone;
   FHelpTone      := TNeoInputDecoration<T>(Source).FHelpTone;
   FErrorTone     := TNeoInputDecoration<T>(Source).FErrorTone;
   FLabelToneSet  := TNeoInputDecoration<T>(Source).FLabelToneSet;
   FHintToneSet   := TNeoInputDecoration<T>(Source).FHintToneSet;
   FHelpToneSet   := TNeoInputDecoration<T>(Source).FHelpToneSet;
   FErrorToneSet  := TNeoInputDecoration<T>(Source).FErrorToneSet;
   FColorFocus     := TNeoInputDecoration<T>(Source).PropColorFocus;
   FColorUnfocus   := TNeoInputDecoration<T>(Source).PropColorUnfocus;
   FColorFocusSet  := TNeoInputDecoration<T>(Source).PropColorFocusSet;
   FColorUnfocusSet := TNeoInputDecoration<T>(Source).PropColorUnfocusSet;
   FColorError     := TNeoInputDecoration<T>(Source).PropColorError;
   FLabelColorFocus   := TNeoInputDecoration<T>(Source).PropLabelColorFocus;
   FLabelColorUnfocus := TNeoInputDecoration<T>(Source).PropLabelColorUnfocus;
   FHintColor         := TNeoInputDecoration<T>(Source).PropHintColor;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End
Else
   Inherited;
End;

Procedure TNeoInputDecoration<T>.SetPromptType(Const aValue : TNeoPromptType);
Begin
If FPromptType <> aValue Then
   Begin
   FPromptType := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Procedure TNeoInputDecoration<T>.SetFontFamily(Const aValue : String);
Begin
If FValueStyle.PropFontFamily <> aValue Then
   FValueStyle.PropFontFamily := aValue;
End;

Procedure TNeoInputDecoration<T>.SetFontSize(Const aValue : Single);
Begin
If FValueStyle.PropFontSize <> aValue Then
   FValueStyle.PropFontSize := aValue;
End;

Procedure TNeoInputDecoration<T>.SetFontWeight(Const aValue : TSkFontWeight);
Begin
If FValueStyle.PropFontWeight <> aValue Then
   FValueStyle.PropFontWeight := aValue;
End;

Function TNeoInputDecoration<T>.GetFontFamily : String;
Begin
Result := FValueStyle.PropFontFamily;
End;

Function TNeoInputDecoration<T>.GetFontSize : Single;
Begin
Result := FValueStyle.PropFontSize;
End;

Function TNeoInputDecoration<T>.GetFontWeight : TSkFontWeight;
Begin
Result := FValueStyle.PropFontWeight;
End;

Function TNeoInputDecoration<T>.GetLabelText : String;
Begin
Result := FLabelStyle.PropText;
If (Result = '') And (FLabelText <> '') Then
   Result := FLabelText;
End;

Function TNeoInputDecoration<T>.GetHintText : String;
Begin
Result := FHintStyle.PropText;
If (Result = '') And (FHintText <> '') Then
   Result := FHintText;
End;

Function TNeoInputDecoration<T>.GetHelperText : String;
Begin
Result := FHelpStyle.PropText;
If (Result = '') And (FHelperText <> '') Then
   Result := FHelperText;
End;

Function TNeoInputDecoration<T>.GetErrorText : String;
Begin
Result := FErrorStyle.PropText;
If (Result = '') And (FErrorText <> '') Then
   Result := FErrorText;
End;

Procedure TNeoInputDecoration<T>.SetErrorText(Const aValue : String);
Begin
If FErrorText <> aValue Then
   Begin
   FErrorText := aValue;
   If FErrorStyle.PropText <> aValue Then
      FErrorStyle.PropText := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Procedure TNeoInputDecoration<T>.SetFloatingLabel(Const aValue : Boolean);
Begin
If FFloatingLabel <> aValue Then
   Begin
   FFloatingLabel := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Procedure TNeoInputDecoration<T>.SetHelperText(Const aValue : String);
Begin
If FHelperText <> aValue Then
   Begin
   FHelperText := aValue;
   If FHelpStyle.PropText <> aValue Then
      FHelpStyle.PropText := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Procedure TNeoInputDecoration<T>.SetHintText(Const aValue : String);
Begin
If FHintText <> aValue Then
   Begin
   FHintText := aValue;
   If FHintStyle.PropText <> aValue Then
      FHintStyle.PropText := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Procedure TNeoInputDecoration<T>.SetLabelText(Const aValue : String);
Begin
If FLabelText <> aValue Then
   Begin
   FLabelText := aValue;
   If FLabelStyle.PropText <> aValue Then
      FLabelStyle.PropText := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Procedure TNeoInputDecoration<T>.SetPrefixIconName(Const aValue : String);
Begin
If FPrefixIconName <> aValue Then
   Begin
   FPrefixIconName := aValue;
   If FPrefixIcon.PropName <> aValue Then
      FPrefixIcon.PropName := aValue
   Else If Assigned(FOnChanged) Then
      FOnChanged(Self);
   End;
End;

Procedure TNeoInputDecoration<T>.PrefixIconDefChanged(Sender : TObject);
Begin
If FPrefixIconName <> FPrefixIcon.PropName Then
   FPrefixIconName := FPrefixIcon.PropName;
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoInputDecoration<T>.SetSuffixIconName(Const aValue : String);
Begin
If FSuffixIconName <> aValue Then
   Begin
   FSuffixIconName := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Function TNeoInputDecoration<T>.Done : T;
Begin
Result := FOwner;
End;

Function TNeoInputDecoration<T>.PrefixIconName(Const aValue : String) : TNeoInputDecoration<T>;
Begin
SetPrefixIconName(aValue);
Result := Self;
End;

Function TNeoInputDecoration<T>.PrefixIconName : String;
Begin
Result := FPrefixIconName;
End;

Function TNeoInputDecoration<T>.PrefixIcon : TNeoIconDefBuilder<TNeoInputDecoration<T>>;
Begin
Result := TNeoIconDefBuilder<TNeoInputDecoration<T>>.Create(Self, FPrefixIcon);
End;

Function TNeoInputDecoration<T>.SuffixIconName(Const aValue : String) : TNeoInputDecoration<T>;
Begin
SetSuffixIconName(aValue);
Result := Self;
End;

Function TNeoInputDecoration<T>.SuffixIconName : String;
Begin
Result := FSuffixIconName;
End;

Function TNeoInputDecoration<T>.FloatingLabel(Const aValue : Boolean) : TNeoInputDecoration<T>;
Begin
SetFloatingLabel(aValue);
Result := Self;
End;

Function TNeoInputDecoration<T>.FloatingLabel : Boolean;
Begin
Result := FFloatingLabel;
End;

Function TNeoInputDecoration<T>.PromptType : TNeoPromptType;
Begin
Result := FPromptType;
End;

Function TNeoInputDecoration<T>.FontFamily(Const aValue : String) : TNeoInputDecoration<T>;
Begin
SetFontFamily(aValue);
Result := Self;
End;

Function TNeoInputDecoration<T>.FontFamily : String;
Begin
Result := GetFontFamily;
End;

Function TNeoInputDecoration<T>.FontSize(Const aValue : Single) : TNeoInputDecoration<T>;
Begin
SetFontSize(aValue);
Result := Self;
End;

Function TNeoInputDecoration<T>.FontSize : Single;
Begin
Result := GetFontSize;
End;

Function TNeoInputDecoration<T>.FontWeight : TSkFontWeight;
Begin
Result := GetFontWeight;
End;

Function TNeoInputDecoration<T>.Thin : TNeoInputDecoration<T>;
Begin
SetFontWeight(TSkFontWeight.Thin);
Result := Self;
End;

Function TNeoInputDecoration<T>.Light : TNeoInputDecoration<T>;
Begin
SetFontWeight(TSkFontWeight.Light);
Result := Self;
End;

Function TNeoInputDecoration<T>.Normal : TNeoInputDecoration<T>;
Begin
SetFontWeight(TSkFontWeight.Normal);
Result := Self;
End;

Function TNeoInputDecoration<T>.Medium : TNeoInputDecoration<T>;
Begin
SetFontWeight(TSkFontWeight.Medium);
Result := Self;
End;

Function TNeoInputDecoration<T>.SemiBold : TNeoInputDecoration<T>;
Begin
SetFontWeight(TSkFontWeight.SemiBold);
Result := Self;
End;

Function TNeoInputDecoration<T>.Bold : TNeoInputDecoration<T>;
Begin
SetFontWeight(TSkFontWeight.Bold);
Result := Self;
End;

Function TNeoInputDecoration<T>.ExtraBold : TNeoInputDecoration<T>;
Begin
SetFontWeight(TSkFontWeight.ExtraBold);
Result := Self;
End;

Function TNeoInputDecoration<T>.Black : TNeoInputDecoration<T>;
Begin
SetFontWeight(TSkFontWeight.Black);
Result := Self;
End;

Procedure TNeoInputDecoration<T>.SetColorFocus(Const aValue : TAlphaColor);
Begin
FColorFocusSet := True;
If FColorFocus <> aValue Then
   FColorFocus := aValue;
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoInputDecoration<T>.SetColorUnfocus(Const aValue : TAlphaColor);
Begin
FColorUnfocusSet := True;
If FColorUnfocus <> aValue Then
   FColorUnfocus := aValue;
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoInputDecoration<T>.SetColorError(Const aValue : TAlphaColor);
Begin
If FColorError <> aValue Then
   Begin
   FColorError := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Function TNeoInputDecoration<T>.ColorFocus(Const aValue : TAlphaColor) : TNeoInputDecoration<T>;
Begin
SetColorFocus(aValue);
Result := Self;
End;

Function TNeoInputDecoration<T>.ColorFocus : TAlphaColor;
Begin
Result := FColorFocus;
End;

Function TNeoInputDecoration<T>.ColorUnfocus(Const aValue : TAlphaColor) : TNeoInputDecoration<T>;
Begin
SetColorUnfocus(aValue);
Result := Self;
End;

Function TNeoInputDecoration<T>.ColorUnfocus : TAlphaColor;
Begin
Result := FColorUnfocus;
End;

Function TNeoInputDecoration<T>.ColorError(Const aValue : TAlphaColor) : TNeoInputDecoration<T>;
Begin
SetColorError(aValue);
Result := Self;
End;

Function TNeoInputDecoration<T>.ColorError : TAlphaColor;
Begin
Result := FColorError;
End;

Procedure TNeoInputDecoration<T>.SetLabelColorFocus(Const aValue : TAlphaColor);
Begin
If FLabelColorFocus <> aValue Then
   Begin
   FLabelColorFocus := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Procedure TNeoInputDecoration<T>.SetLabelColorUnfocus(Const aValue : TAlphaColor);
Begin
If FLabelColorUnfocus <> aValue Then
   Begin
   FLabelColorUnfocus := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Procedure TNeoInputDecoration<T>.SetHintColor(Const aValue : TAlphaColor);
Begin
If FHintColor <> aValue Then
   Begin
   FHintColor := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Function TNeoInputDecoration<T>.Prompt : TNeoEditTextBuilder<T>;
Begin
Result := TNeoEditTextBuilder<T>.Create(Self, etkLabel);
End;

Function TNeoInputDecoration<T>.Hint : TNeoEditTextBuilder<T>;
Begin
Result := TNeoEditTextBuilder<T>.Create(Self, etkHint);
End;

Function TNeoInputDecoration<T>.Help : TNeoEditTextBuilder<T>;
Begin
Result := TNeoEditTextBuilder<T>.Create(Self, etkHelp);
End;

Function TNeoInputDecoration<T>.Error : TNeoEditTextBuilder<T>;
Begin
Result := TNeoEditTextBuilder<T>.Create(Self, etkError);
End;

Function TNeoInputDecoration<T>.ValueFontColor(Out aLocked : Boolean) : TAlphaColor;
Begin
aLocked := FValueStyle.PropThemeColorLocked;
Result := FValueStyle.PropFontColor;
End;

Function TNeoInputDecoration<T>.ValueFontSlant : TSkFontSlant;
Begin
Result := FValueStyle.PropFontSlant;
End;


Procedure TNeoInputDecoration<T>.ApplyValueTheme(Const aFont : TNeoFontSpec);
Begin
FValueStyle.ApplyThemeFont(aFont);
End;

Function TNeoInputDecoration<T>.TextStyle(Const aKind : TNeoEditTextKind) : TNeoTextDefinitions;
Begin
Case aKind Of
   etkLabel : Result := FLabelStyle;
   etkHint  : Result := FHintStyle;
   etkHelp  : Result := FHelpStyle;
   etkError : Result := FErrorStyle;
Else
   Result := FLabelStyle;
End;
End;

Function TNeoInputDecoration<T>.TextTone(Const aKind : TNeoEditTextKind) : TNeoRole;
Begin
Case aKind Of
   etkLabel : Result := FLabelTone;
   etkHint  : Result := FHintTone;
   etkHelp  : Result := FHelpTone;
   etkError : Result := FErrorTone;
Else
   Result := TNeoRole.nrPrimary;
   End;
End;

Function TNeoInputDecoration<T>.TextToneSet(Const aKind : TNeoEditTextKind) : Boolean;
Begin
Case aKind Of
   etkLabel : Result := FLabelToneSet;
   etkHint  : Result := FHintToneSet;
   etkHelp  : Result := FHelpToneSet;
   etkError : Result := FErrorToneSet;
Else
   Result := False;
   End;
End;

{ TNeoEditTextBuilder<T> }

Constructor TNeoEditTextBuilder<T>.Create(aDecoration : TNeoInputDecoration<T>; aKind : TNeoEditTextKind);
Begin
Inherited Create;
FDecoration := aDecoration;
FKind := aKind;
End;

Function TNeoEditTextBuilder<T>.Style : TNeoTextDefinitions;
Begin
Result := FDecoration.TextStyle(FKind);
End;

Function TNeoEditTextBuilder<T>.Caption(Const aValue : String) : TNeoEditTextBuilder<T>;
Begin
Case FKind Of
   etkLabel : FDecoration.PropLabelText := aValue;
   etkHint  : FDecoration.PropHintText := aValue;
   etkHelp  : FDecoration.PropHelperText := aValue;
   etkError : FDecoration.PropErrorText := aValue;
   End;
Result := Self;
End;

Function TNeoEditTextBuilder<T>.Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoEditTextBuilder<T>;
Begin
Style.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoEditTextBuilder<T>.Caption(Const aItems : Array Of TNeoLangText) : TNeoEditTextBuilder<T>;
Begin
Style.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoEditTextBuilder<T>.Text : TNeoTextDefBuilder<TNeoEditTextBuilder<T>>;
Begin
Result := TNeoTextDefBuilder<TNeoEditTextBuilder<T>>.Create(Self, Style);
End;

Function TNeoEditTextBuilder<T>.Theme : TNeoEditTextThemeBuilder<T>;
Begin
Result := TNeoEditTextThemeBuilder<T>.Create(Self);
End;

Function TNeoEditTextBuilder<T>.Done : TNeoInputDecoration<T>;
Begin
Result := FDecoration;
Free;
End;

Procedure TNeoEditTextBuilder<T>.SetTone(Const aTone : TNeoRole);
Begin
Case FKind Of
   etkLabel :
      Begin
      FDecoration.FLabelTone := aTone;
      FDecoration.FLabelToneSet := True;
      End;
   etkHint :
      Begin
      FDecoration.FHintTone := aTone;
      FDecoration.FHintToneSet := True;
      End;
   etkHelp :
      Begin
      FDecoration.FHelpTone := aTone;
      FDecoration.FHelpToneSet := True;
      End;
   etkError :
      Begin
      FDecoration.FErrorTone := aTone;
      FDecoration.FErrorToneSet := True;
      End;
   End;
If Assigned(FDecoration.FOnChanged) Then
   FDecoration.FOnChanged(FDecoration);
End;

{ TNeoEditTextThemeBuilder<T> }

Constructor TNeoEditTextThemeBuilder<T>.Create(aOwner : TNeoEditTextBuilder<T>);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoEditTextThemeBuilder<T>.Pick(Const aRole : TNeoRole) : TNeoEditTextBuilder<T>;
Begin
FOwner.SetTone(aRole);
Result := FOwner;
Free;
End;

Function TNeoEditTextThemeBuilder<T>.Main : TNeoEditTextBuilder<T>;
Begin
Result := Pick(TNeoRole.nrMain);
End;

Function TNeoEditTextThemeBuilder<T>.Primary : TNeoEditTextBuilder<T>;
Begin
Result := Pick(TNeoRole.nrPrimary);
End;

Function TNeoEditTextThemeBuilder<T>.Secondary : TNeoEditTextBuilder<T>;
Begin
Result := Pick(TNeoRole.nrSecondary);
End;

Function TNeoEditTextThemeBuilder<T>.Accent : TNeoEditTextBuilder<T>;
Begin
Result := Pick(TNeoRole.nrAccent);
End;

End.
