{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.SVGElement;

interface

uses
   System.SysUtils, System.Classes, System.Generics.Collections, System.Types, System.StrUtils, System.Skia,
   System.Math, System.Generics.Defaults, System.UITypes, System.Math.Vectors, FMX.Graphics,
   FMX.Platform, System.Diagnostics, FMX.Skia,
   NeoUI.Interfaces,
   NeoUI.Core;

Type
   TNeoSVGElement     = Class;
   TNeoSVGElementType = (seUnknown, seSVG, seGroup, sePath, seRect, seCircle, seEllipse, seLine,
                        sePolygon, sePolyline, seText, seLinearGradient, seRadialGradient, seStop, seFilter,
                        seFeGaussianBlur, seFeDropShadow, seFeOffset, seFeBlend, seFeColorMatrix,
                        seAnimate, seAnimateTransform, seAnimateMotion, seSet, seDefs, seUse,
                        seImage, seClipPath, seMask, seTSpan);


   TNeoSVGAttribute = Record
      Private
         FElement : TNeoSVGElement;
         FName    : String;
         Function  GetValue : String;
         Procedure SetValue(Const aValue : String);
      Public
         Class Function Create(AElement : TNeoSVGElement; Const AName : String) : TNeoSVGAttribute; Static;
         Property Value : String Read GetValue Write SetValue;
         Procedure SetValueChain(Const aValue : String);
      End;

   TNeoSVGRepeat = Record
      Value : String;
      Class Function Indefinite : TNeoSVGRepeat; Static;
      Class Function Once : TNeoSVGRepeat; Static;
      Class Function Count(Const ACount : Single) : TNeoSVGRepeat; Static;
      End;

   TNeoSVGProperty = Class
      Private
         FName      : String;
         FValue     : String;
         FOnChanged : TNotifyEvent;
         Procedure SetValue(Const aValue : String);
      Public
         Constructor Create(Const aName, aValue : String);
         Property Name      : String       Read FName;
         Property Value     : String       Read FValue     Write SetValue;
         Property OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
         Procedure SetValueChain(Const AValue : String);
      End;

   TNeoSVGStyle = Class
      Private
         FElement    : TNeoSVGElement;
         FProperties : TObjectDictionary<String, TNeoSVGProperty>;
         Procedure ParseStyle(Const AStyle : String);
         Procedure PropertyChanged(aSender : TObject);
         Function  UpdateStyleString : String;
      Public
         Constructor Create(AElement : TNeoSVGElement);
         Destructor  Destroy; Override;
         Function  GetProperty(Const AName : String) : TNeoSVGProperty;
         Procedure SetProperty(Const AName, AValue : String);
         Function Content : String;
      End;

   TNeoSVGElement = Class(TObject)
      Private
         FISSVG  : INeoSVG;
         FStyle  : TNeoSVGStyle;
         FParent : TNeoSVGElement;

      Public
         TagName    : String;
         Attributes : TDictionary<String, String>;
         Children   : TObjectList<TNeoSVGElement>;
         Content    : String;

         Constructor Create(aISSVG : INeoSVG); Overload;
         Constructor Create(aISSVG : INeoSVG; aType : TNeoSVGElementType); Overload;
         Destructor Destroy; Override;

         Function SetContent(Const aValue : String) : TNeoSVGElement;
         Function UpdateTransform(Const aType, aValue : String) : TNeoSVGElement;
         Function GetAttr(Const aName : String; Const aDefault : String = '') : String;
         Function SetAttr(Const aName, aValue : String) : TNeoSVGElement;
         Function SetAttrFloat(Const aName : String; Const aValue : Single) : TNeoSVGElement;

         // Fluent API
         Property Parent : TNeoSVGElement Read FParent Write FParent;
         Function GetElement(Const aID : String) : TNeoSVGElement;
         Function GetChild(Const aTagName : String; aIndex : Integer = 0) : TNeoSVGElement;
         Function GetAttribute(Const aName : String) : TNeoSVGAttribute;
         Function GetStyle : TNeoSVGStyle;

         // Builder API
         Function AddChild(Const aTagName : String) : TNeoSVGElement; Overload;
         Function AddChild(aElement : TNeoSVGElement) : TNeoSVGElement; Overload;
         Function Clone(aISSVG : INeoSVG = Nil) : TNeoSVGElement;
         Function AddPath(Const aData : String; Const aID : String = '') : TNeoSVGElement;
         Function AddRect(aX, aY, aW, aH : Single; Const aID : String = '') : TNeoSVGElement;
         Function AddLine(aX1, aY1, aX2, aY2 : Single; Const aID : String = '') : TNeoSVGElement;
         Function AddPolygon(Const aPoints : String; Const aID : String = '') : TNeoSVGElement;
         Function AddPolyline(Const aPoints : String; Const aID : String = '') : TNeoSVGElement;
         Function AddText(Const aText : String; aX, aY : Single; Const aID : String = '') : TNeoSVGElement;
         Function AddImage(Const aHref : String; aX, aY, aW, aH : Single; Const aID : String = '') : TNeoSVGElement;

         // Writer API
         Function ToXML(Const aDeep : Integer = 0) : String;

         // ShortHands (Fluent)
         Function SetFill(Const aColor : TAlphaColor) : TNeoSVGElement; Overload;
         Function SetFill(Const aValue : String) : TNeoSVGElement; Overload;
         Function SetFillGradient(Const aID : String) : TNeoSVGElement;
         Function SetStroke(Const aColor : TAlphaColor; Const aWidth : Single = -1) : TNeoSVGElement;
         Function StrokeDash : TNeoStrokeDashPicker<TNeoSVGElement>;
         Function SetStrokeDash(Const aDashArray : String; Const aOffset : Single = 0) : TNeoSVGElement;
         Function SetStrokeCap(Const aCap : String) : TNeoSVGElement;
         Function SetStrokeJoin(Const aJoin : String) : TNeoSVGElement;
         Function SetOpacity(Const aValue : Single) : TNeoSVGElement;
         Function SetBlur(Const aDeviation : Single) : TNeoSVGElement;
         Function SetBlurFilter(Const aID : String) : TNeoSVGElement;
         Function SetVisibility(Const aVisible : Boolean) : TNeoSVGElement; Overload;
         Function SetVisibility(Const aValue : String) : TNeoSVGElement; Overload;
         Function SetFontSize(Const aSize : Single) : TNeoSVGElement; Overload;
         Function SetFontSize(Const aValue : String) : TNeoSVGElement; Overload;
         Function SetRotation(Const aAngle : Single; Const aCenterX : Single = 0; Const aCenterY : Single = 0) : TNeoSVGElement;
         Function SetScale(Const aScale : Single; Const aCenterX : Single = 0; Const aCenterY : Single = 0) : TNeoSVGElement;
         Function SetTranslation(Const aDX, aDY : Single) : TNeoSVGElement;
         Function SetSkewX(Const aAngle : Single) : TNeoSVGElement;
         Function SetSkewY(Const aAngle : Single) : TNeoSVGElement;
         Function SetMatrix(Const a, b, c, d, e, f : Single) : TNeoSVGElement; Overload;
         Function SetMatrix(Const aMatrix : TMatrix) : TNeoSVGElement; Overload;
         Function SetID(Const aID : String) : TNeoSVGElement;
         Function SetClass(Const aClass : String) : TNeoSVGElement;
         Function SetViewBox(aX, aY, aW, aH : Single) : TNeoSVGElement;
         Function AddGroup(Const aID : String = '') : TNeoSVGElement;
         Function TextRendering : TNeoTextRenderingPicker<TNeoSVGElement>;
         Function ShapeRendering : TNeoShapeRenderingPicker<TNeoSVGElement>;

         // Fluent Type-Safe Attributes
         Function TextAnchor : TNeoTextAnchorPicker<TNeoSVGElement>;
         Function DominantBaseline : TNeoDominantBaselinePicker<TNeoSVGElement>;
         Function SetFontFamily(Const aFont : String) : TNeoSVGElement;
         Function FontWeight : TNeoSVGFontWeightPicker<TNeoSVGElement>;
         Function SetFontWeight(Const aWeight : String) : TNeoSVGElement;
         Procedure ApplyTextRendering(Const aValue : TNeoTextRendering);
         Procedure ApplyShapeRendering(Const aValue : TNeoShapeRendering);
         Procedure ApplyTextAnchor(Const aAnchor : TNeoTextAnchor);
         Procedure ApplyDominantBaseline(Const aBaseline : TNeoDominantBaseline);
         Procedure ApplyFontWeight(Const aWeight : TNeoFontWeight);
         Function SetFillOpacity(Const aOpacity : Single) : TNeoSVGElement;
         Function SetTransform(Const aValue : String) : TNeoSVGElement;
         Function AddCircle(Const aCX, aCY, aR : Single; Const aID : String = '') : TNeoSVGElement;
         Function AddEllipse(Const aCX, aCY, aRX, aRY : Single; Const aID : String = '') : TNeoSVGElement;
         Function AddLinearGradient(Const aID : String; aX1, aY1, aX2, aY2 : Single; Const aStops : TArray<String>) : TNeoSVGElement;
         Function AddRadialGradient(Const aID : String; aCX, aCY, aR, aFX, aFY : Single; Const aStops : TArray<String>) : TNeoSVGElement;
         Function AddBlurFilter(Const aID : String; Const aDeviation : Single) : TNeoSVGElement;
         Function AddAnimate(Const aAttrName : String; Const aFrom, aTo : String; aDuration : Single; Const aRepeatCount : String = 'indefinite'; Const aID : String = '') : TNeoSVGElement;
         Function AddAnimateTransform(Const aTransformType : String; Const aFrom, aTo : String; aDuration : Single; Const aRepeatCount : String = 'indefinite'; Const aID : String = '') : TNeoSVGElement;
         Function AddAnimateMotion(Const aPath : String; aDuration : Single; Const aRepeatCount : String = 'indefinite'; Const aID : String = '') : TNeoSVGElement;
         Function AddAnimateSet(Const aAttrName, aTo, aBegin, aRepeatCount, aID : String) : TNeoSVGElement;

         // Fluent Type-Safe Animations
         Function AnimateValues(Const aAttrName : String; Const aValues : TArray<Single>; Const aKeyTimes : TArray<Single>; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single = 0) : TNeoSVGElement;
         Function AnimateColorValues(Const aAttrName : String; Const aValues : TArray<TAlphaColor>; Const aKeyTimes : TArray<Single>; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single = 0) : TNeoSVGElement;
         Function AnimateFill(Const aFrom, aTo : TAlphaColor; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single = 0) : TNeoSVGElement;
         Function AnimateOpacity(Const aFrom, aTo : Single; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single = 0) : TNeoSVGElement;
         Function AnimateStrokeDash(Const aValues : TArray<String>; Const aKeyTimes : TArray<Single>; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single = 0) : TNeoSVGElement;
         Function AnimateStrokeDashOffset(Const aFrom, aTo : Single; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single = 0) : TNeoSVGElement;
         Function AnimateStrokeDraw(Const aDuration : Single; Const aRepeat : TNeoSVGRepeat) : TNeoSVGElement;

         Function AddDefs(Const aID : String = '') : TNeoSVGElement;
         Function AddUse(Const aHref : String; aX, aY : Single; Const aID : String = '') : TNeoSVGElement;
         Function AddClipPath(Const aID : String) : TNeoSVGElement;
         Function AddMask(Const aID : String) : TNeoSVGElement;

         // Fixed AddStop (Returns Self/Gradient)
         Function AddStop(Const aColor : TAlphaColor; Const aOffset : Single; Const aOpacity : Single = 1) : TNeoSVGElement; Overload;
         Function AddStop(Const aColor : TAlphaColor; Const aOffset : String; Const aOpacity : Single = 1) : TNeoSVGElement; Overload;

         Function SetX(Const aValue : Single) : TNeoSVGElement;
         Function SetY(Const aValue : Single) : TNeoSVGElement;
         Function SetWidth(Const aValue : Single) : TNeoSVGElement;
         Function SetHeight(Const aValue : Single) : TNeoSVGElement;
         Function SetCX(Const aValue : Single) : TNeoSVGElement;
         Function SetCY(Const aValue : Single) : TNeoSVGElement;
         Function SetR(Const aValue : Single) : TNeoSVGElement;
         Function SetRX(Const aValue : Single) : TNeoSVGElement;
         Function SetRY(Const aValue : Single) : TNeoSVGElement;
         Function SetD(Const aValue : String) : TNeoSVGElement;
         Function SetPoints(Const aValue : String) : TNeoSVGElement;
         Function ElementType : TNeoSVGElementType;
         Function GetInheritedStyleProperty(Const aName : String) : String;

      End;

Function AlphaColorToSVGColor(Const ASVGColor : TAlphaColor) : String;
Function SVGFloat            (Const aValue    : String) : Single; Overload;
Function SVGFloat            (Const aValue    : String; Const aReferenceValue : Single) : Single; Overload;
Function ParseDashArray      (Const aValue    : String) : TArray<Single>;
Function ParseSVGColor       (Const aSVGColor : String) : TAlphaColor;
Function InterpolateKeyFrames(Const aTimePct   : Single; Const aKeyTimes : TArray<Single>; Out aIndex : Integer; Out aLocalPct : Single) : Boolean;

Implementation

Uses
   System.UIConsts;

Procedure LogDebug(Const Msg : String);
Var
   LFile : String;
   LText : TStreamWriter;
Begin
LFile := 'c:\temp\svg_debug.log';
Try
   LText := TStreamWriter.Create(LFile, True);
   Try
      LText.WriteLine(FormatDateTime('hh:nn:ss.zzz', Now) + ' - ' + Msg);
   Finally
      LText.Free;
   End;
Except
   End;
End;

Function SVGFloat(Const aValue : String) : Single;
Var
   LFS      : TFormatSettings;
   LValue   : String;
   LUnit    : String;
   LNumeric : Single;
   Li       : Integer;
Begin
LFS := TFormatSettings.Invariant;
// FAST PATH: Try direct conversion first (optimizes for simple numbers)
If TryStrToFloat(aValue, Result, LFS) Then Exit;

LValue := aValue.Trim.Replace(',', '.', [rfReplaceAll]);

// Separar n�mero da unidade
Li := 1;
While (Li <= Length(LValue)) And (CharInSet(LValue[Li], ['0'..'9', '.', '-', '+', 'e', 'E'])) Do Inc(Li);

If Li > Length(LValue) Then
   Begin
   // Tentar novamente (caso falhe por espa�os ou chars inv�lidos antes)
   Result := StrToFloatDef(LValue, 0, LFS);
   Exit;
   End;

LNumeric := StrToFloatDef(Copy(LValue, 1, Li - 1), 0, LFS);
LUnit    := Copy(LValue, Li, MaxInt).Trim.ToLower;

// Convers�o de unidades para pixels
// Refer�ncia: https://www.w3.org/TR/SVG/coords.html#Units
Case IndexStr(Lunit, ['', 'px', '%', 'em', 'ex', 'pt', 'pc', 'cm', 'mm', 'in', 'q']) Of
   0, 1 : Result := LNumeric;                      // Pixels (padr�o)
   2    : Result := LNumeric;                      // Porcentagem (contexto-dependente, retorna valor bruto)
   3    : Result := LNumeric * 16;                 // 1em = tamanho da fonte (assumindo 16px padr�o)
   4    : Result := LNumeric * 8;                  // 1ex � 0.5em
   5    : Result := LNumeric * 1.333333;           // 1pt = 1.333px (96 DPI)
   6    : Result := LNumeric * 16;                 // 1pc = 12pt = 16px
   7    : Result := LNumeric * 37.795276;          // 1cm = 37.795px (96 DPI)
   8    : Result := LNumeric * 3.7795276;          // 1mm = 3.78px (96 DPI)
   9    : Result := LNumeric * 96;                 // 1in = 96px (96 DPI)
   10   : Result := LNumeric * 0.944882;           // 1q = 0.25mm
Else
   Result := LNumeric;                             // Unidade desconhecida, retorna valor bruto
   End;
End;

Function SVGFloat(Const aValue : String; Const aReferenceValue : Single) : Single;
Var
   LFS      : TFormatSettings;
   LValue   : String;
   LUnit    : String;
   LNumeric : Single;
   Li       : Integer;
Begin
LFS := TFormatSettings.Invariant;
// FAST PATH
If TryStrToFloat(aValue, Result, LFS) Then Exit;

LValue := aValue.Trim.Replace(',', '.', [rfReplaceAll]);

// Separar n�mero da unidade
Li := 1;
While (Li <= Length(LValue)) And (CharInSet(LValue[Li], ['0'..'9', '.', '-', '+', 'e', 'E'])) Do Inc(Li);

If Li > Length(LValue) Then
   Begin
   Result := StrToFloatDef(LValue, 0, LFS);
   Exit;
   End;

LNumeric := StrToFloatDef(Copy(LValue, 1, Li - 1), 0, LFS);
LUnit    := Copy(LValue, Li, MaxInt).Trim.ToLower;

// Convers�o de unidades para pixels
Case IndexStr(Lunit, ['', 'px', '%', 'em', 'ex', 'pt', 'pc', 'cm', 'mm', 'in', 'q']) Of
   0, 1 : Result := LNumeric;                                                  // Pixels (padr�o)
   2    : Result := (LNumeric / 100) * aReferenceValue;                        // Porcentagem (contexto-dependente, retorna valor bruto)
   3    : Result := LNumeric * 16;                                             // 1em = tamanho da fonte (assumindo 16px padr�o)
   4    : Result := LNumeric * 8;                                              // 1ex � 0.5em
   5    : Result := LNumeric * 1.333333;                                       // 1pt = 1.333px (96 DPI)
   6    : Result := LNumeric * 16;                                             // 1pc = 12pt = 16px
   7    : Result := LNumeric * 37.795276;                                      // 1cm = 37.795px (96 DPI)
   8    : Result := LNumeric * 3.7795276;                                      // 1mm = 3.78px (96 DPI)
   9    : Result := LNumeric * 96;                                             // 1in = 96px (96 DPI)
   10   : Result := LNumeric * 0.944882;                                       // 1q = 0.25mm
Else
   Result := LNumeric;                                                         // Unidade desconhecida, retorna valor bruto
   End;
End;

Function ParseDashArray(Const aValue : String) : TArray<Single>;
Var
   LParts : TArray<String>;
   Li     : Integer;
Begin
LParts := aValue.Split([' ', ',', ';'], TStringSplitOptions.ExcludeEmpty);
SetLength(Result, Length(LParts));
For Li := 0 To High(LParts) Do Result[Li] := SVGFloat(LParts[Li]);
End;

Function ParseSVGColor(Const aSVGColor : String) : TAlphaColor;
Var
   LS, LColorStr : String;
   Lp1, Lp2      : Integer;
   LContent      : String;
   LParts        : TArray<String>;
   LR, LG, LB    : Byte;
   LA            : Byte;
   LAlphaVal     : Single;
Begin
LS      := aSVGColor.Trim;
If (LS  = '') Or SameText(LS, 'none') Or SameText(LS, 'null') Then Exit(TAlphaColors.Null);

If LS.StartsWith('#') Then
   Begin
   LS := LS.Substring(1);
   If LS.Length      = 3 Then // #RGB -> #RRGGBB
      LColorStr := LS.Chars[0] + LS.Chars[0] + LS.Chars[1] + LS.Chars[1] + LS.Chars[2] + LS.Chars[2]
   Else If LS.Length = 4 Then // #RGBA -> #RRGGBBAA
      LColorStr := LS.Chars[0] + LS.Chars[0] + LS.Chars[1] + LS.Chars[1] + LS.Chars[2] + LS.Chars[2] + LS.Chars[3] + LS.Chars[3]
   Else
      LColorStr := LS;

   If (LColorStr.Length = 6) Then // #RRGGBB
      Result := StringToAlphaColor('$FF' + LColorStr)
   Else // #RRGGBBAA or other formats StringToAlphaColor can handle
      Result := StringToAlphaColor('$' + LColorStr);
   End
Else If LS.ToLower.StartsWith('rgb') Then
   Begin
   Lp1 := Pos('(', LS);
   Lp2 := Pos(')', LS);
   If (Lp1 > 0) And (Lp2 > Lp1) Then
      Begin
      LContent := Copy(LS, Lp1 + 1, Lp2 - Lp1 - 1);
      LParts   := LContent.Split([',', ' '], TStringSplitOptions.ExcludeEmpty);
      If Length(LParts) >= 3 Then
         Begin
         LR := Round(SVGFloat(LParts[0]));
         LG := Round(SVGFloat(LParts[1]));
         LB := Round(SVGFloat(LParts[2]));
         LA := 255;
         If Length(LParts) >= 4 Then
            Begin
            LAlphaVal := SVGFloat(LParts[3]);
            If LAlphaVal <= 1 Then LA := Round(LAlphaVal * 255) Else LA := Round(LAlphaVal);
            End;
         TAlphaColorRec(Result).R := LR;
         TAlphaColorRec(Result).G := LG;
         TAlphaColorRec(Result).B := LB;
         TAlphaColorRec(Result).A := LA;
         Exit;
         End;
      End;
   Result := TAlphaColors.Null;
   End
Else
   Result := StringToAlphaColor(LS);

// Garantir que n�o seja transparente por erro de convers�o
If (TAlphaColorRec(Result).A = 0) And (Not SameText(LS, 'transparent')) Then TAlphaColorRec(Result).A := $FF;
End;

{ TNeoSVGAttribute }

Class Function TNeoSVGAttribute.Create(aElement : TNeoSVGElement; Const aName : String) : TNeoSVGAttribute;
Begin
Result.FElement := aElement;
Result.FName    := aName;
End;

Function TNeoSVGAttribute.GetValue : String;
Begin
Result := FElement.GetAttr(FName);
End;

Procedure TNeoSVGAttribute.SetValue(Const aValue : String);
Begin
FElement.SetAttr(FName, aValue);
End;

Procedure TNeoSVGAttribute.SetValueChain(Const aValue : String);
Begin
SetValue(aValue);
End;

{ TNeoSVGAttribute }

{ TNeoSVGRepeat }

Class Function TNeoSVGRepeat.Indefinite : TNeoSVGRepeat;
Begin
Result.Value := 'indefinite';
End;

Class Function TNeoSVGRepeat.Once : TNeoSVGRepeat;
Begin
Result.Value := '1';
End;

Class Function TNeoSVGRepeat.Count(Const aCount : Single) : TNeoSVGRepeat;
Begin
Result.Value := FloatToStr(aCount, TFormatSettings.Invariant);
End;

{ TNeoSVGProperty }

Constructor TNeoSVGProperty.Create(Const aName, aValue : String);
Begin
FName  := aName.ToLower;
FValue := aValue.Trim;
End;

Procedure TNeoSVGProperty.SetValue(Const aValue : String);
Begin
If FValue <> aValue Then
   Begin
   FValue := aValue;
   If Assigned(FOnChanged) Then FOnChanged(Self);
   End;
End;

Procedure TNeoSVGProperty.SetValueChain(Const aValue : String);
Begin
SetValue(aValue);
End;

{ TNeoSVGStyle }

Function TNeoSVGStyle.Content : String;
Begin
Result := FElement.GetAttr('style');
End;

Constructor TNeoSVGStyle.Create(aElement : TNeoSVGElement);
Begin
FElement    := aElement;
FProperties := TObjectDictionary<String, TNeoSVGProperty>.Create([doOwnsValues]);
ParseStyle(FElement.GetAttr('style'));
End;

Destructor TNeoSVGStyle.Destroy;
Begin
FProperties.Free;
Inherited;
End;

Procedure TNeoSVGStyle.ParseStyle(Const aStyle : String);
Var
   LParts : TArray<String>;
   LVals  : TArray<String>;
   LPart  : String;
   LProp  : TNeoSVGProperty;
Begin
If aStyle = '' Then Exit;
LParts := aStyle.Split([';']);
For LPart In LParts Do
   Begin
   LVals := LPart.Split([':']);
   If Length(LVals) > 1 Then
      Begin
      LProp           := TNeoSVGProperty.Create(LVals[0].Trim.ToLower, LVals[1].Trim);
      LProp.OnChanged := PropertyChanged;
      FProperties.AddOrSetValue(LProp.Name, LProp);
      End;
   End;
End;

Procedure TNeoSVGStyle.PropertyChanged(aSender : TObject);
Begin
FElement.SetAttr('style', UpdateStyleString);
End;

Function TNeoSVGStyle.UpdateStyleString : String;
Var
   LProp    : TNeoSVGProperty;
   LBuilder : TStringBuilder;
Begin
LBuilder := TStringBuilder.Create;
Try
   For LProp In FProperties.Values Do
      Begin
      If LBuilder.Length > 0 Then LBuilder.Append(';');
      LBuilder.Append(LProp.Name).Append(':').Append(LProp.Value);
      End;
   Result := LBuilder.ToString;
Finally LBuilder.Free; End;
End;

Function TNeoSVGStyle.GetProperty(Const aName : String) : TNeoSVGProperty;
Begin
If Not FProperties.TryGetValue(aName.ToLower, Result) Then
   Begin
   Result           := TNeoSVGProperty.Create(aName, '');
   Result.OnChanged := PropertyChanged;
   FProperties.Add(aName.ToLower, Result);
   End;
End;

Procedure TNeoSVGStyle.SetProperty(Const aName, aValue : String);
Begin
GetProperty(aName).Value := aValue;
End;

{ TNeoSVGElement }

Constructor TNeoSVGElement.Create(aISSVG : INeoSVG);
Begin
FISSVG     := aISSVG;
Attributes := TDictionary<String, String>.Create;
Children   := TObjectList<TNeoSVGElement>.Create(True);
End;

Constructor TNeoSVGElement.Create(aISSVG : INeoSVG; aType : TNeoSVGElementType);
Begin
Create(aISSVG);
Case aType Of
   seRect             : TagName := 'rect';
   seCircle           : TagName := 'circle';
   seEllipse          : TagName := 'ellipse';
   seLine             : TagName := 'line';
   sePath             : TagName := 'path';
   seText             : TagName := 'text';
   seGroup            : TagName := 'g';
   seLinearGradient   : TagName := 'linearGradient';
   seRadialGradient   : TagName := 'radialGradient';
   seStop             : TagName := 'stop';
   seDefs             : TagName := 'defs';
   seFilter           : TagName := 'filter';
   seFeGaussianBlur   : TagName := 'feGaussianBlur';
   seFeDropShadow     : TagName := 'feDropShadow';
   seFeOffset         : TagName := 'feOffset';
   seFeBlend          : TagName := 'feBlend';
   seFeColorMatrix    : TagName := 'feColorMatrix';
   seAnimate          : TagName := 'animate';
   seAnimateTransform : TagName := 'animateTransform';
   seAnimateMotion    : TagName := 'animateMotion';
   seUse              : TagName := 'use';
   seImage            : TagName := 'image';
   seSVG              : TagName := 'svg';
   End;
End;

Destructor TNeoSVGElement.Destroy;
Begin
If Assigned(FStyle) Then FStyle.Free;
Attributes.Free;
Children.Free;
Inherited;
End;

Function TNeoSVGElement.GetAttr(Const aName, aDefault : String) : String;
Begin
If Not Attributes.TryGetValue(aName, Result) Then Result := aDefault;
End;

Function TNeoSVGElement.SetAttr(Const aName, aValue : String) : TNeoSVGElement;
Var
   LOldVal : String;
Begin
If Not Attributes.TryGetValue(aName, LOldVal) Then LOldVal := '';
If LOldVal = aValue Then Exit(Self);
If SameText(aName, 'id') Then
   Begin
   If (LOldVal <> '') And (LOldVal <> aValue) Then FISSVG.UnregisterID(LOldVal);
   FISSVG.RegisterID(aValue, Self);
   End;
Attributes.AddOrSetValue(aName, aValue);
If SameText(aName, 'style') And Assigned(FStyle) Then FStyle.ParseStyle(aValue);
Result := Self;
End;

Function TNeoSVGElement.SetAttrFloat(Const aName : String; Const aValue : Single) : TNeoSVGElement;
Begin
If Assigned(FISSVG) Then Attributes.AddOrSetValue(aName, FloatToStr(aValue, TFormatSettings.Invariant))
Else SetAttr(aName, FloatToStr(aValue, TFormatSettings.Invariant));
Result := Self;
End;

Function TNeoSVGElement.GetElement(Const aID : String) : TNeoSVGElement;
Begin
Result := FISSVG.FindByID(aID) As TNeoSVGElement;
End;

Function TNeoSVGElement.GetChild(Const aTagName : String; aIndex : Integer) : TNeoSVGElement;
Var
   LChild : TNeoSVGElement;
   LCount : Integer;
Begin
LCount := 0;
For LChild In Children Do
   Begin
   If SameText(LChild.TagName, aTagName) Then
      Begin
      If LCount = aIndex Then Exit(LChild);
      Inc(LCount);
      End;
   End;
Result := Nil;
End;

Function TNeoSVGElement.GetAttribute(Const aName : String) : TNeoSVGAttribute;
Begin
Result := TNeoSVGAttribute.Create(Self, aName);
End;

Function TNeoSVGElement.GetStyle : TNeoSVGStyle;
Begin
If Not Assigned(FStyle) Then FStyle := TNeoSVGStyle.Create(Self);
Result := FStyle;
End;

Function TNeoSVGElement.SetContent(Const aValue : String) : TNeoSVGElement;
Begin
Content := aValue;
Result  := Self;
End;

Function AlphaColorToSVGColor(Const aSVGColor : TAlphaColor) : String;
Begin
If aSVGColor = TAlphaColors.Null Then Exit('none');
Result := '#' + IntToHex(TAlphaColorRec(aSVGColor).R, 2) +
                IntToHex(TAlphaColorRec(aSVGColor).G, 2) +
                IntToHex(TAlphaColorRec(aSVGColor).B, 2);
End;

Function TNeoSVGElement.SetFill(Const aColor : TAlphaColor) : TNeoSVGElement;
Begin
GetStyle.GetProperty('fill').Value := AlphaColorToSVGColor(aColor);
Result := Self;
End;

Function TNeoSVGElement.SetFill(Const aValue : String) : TNeoSVGElement;
Begin
GetStyle.GetProperty('fill').Value := aValue;
Result := Self;
End;

Function TNeoSVGElement.SetFillGradient(Const aID : String) : TNeoSVGElement;
Begin
Result := SetFill('url(#' + aID + ')');
End;

Function TNeoSVGElement.SetStroke(Const aColor : TAlphaColor; Const aWidth : Single) : TNeoSVGElement;
Begin
GetStyle.GetProperty('stroke').Value := AlphaColorToSVGColor(aColor);
If aWidth >= 0 Then GetStyle.GetProperty('stroke-width').Value := FloatToStr(aWidth, TFormatSettings.Invariant);
Result := Self;
End;

Function TNeoSVGElement.StrokeDash : TNeoStrokeDashPicker<TNeoSVGElement>;
Begin
Result := TNeoStrokeDashPicker<TNeoSVGElement>.Create(
   Procedure(aDash : TStrokeDash)
   Begin
   Case aDash Of
      TStrokeDash.Solid      : GetStyle.SetProperty('stroke-dasharray', 'none');
      TStrokeDash.Dash       : GetStyle.SetProperty('stroke-dasharray', 'dash');
      TStrokeDash.Dot        : GetStyle.SetProperty('stroke-dasharray', 'dot');
      TStrokeDash.DashDot    : GetStyle.SetProperty('stroke-dasharray', 'dashdot');
      TStrokeDash.DashDotDot : GetStyle.SetProperty('stroke-dasharray', 'dashdotdot');
      TStrokeDash.Custom     : ;
      End;
   End, Self);
End;

Function TNeoSVGElement.SetStrokeDash(Const aDashArray : String; Const aOffset : Single) : TNeoSVGElement;
Begin
GetStyle.SetProperty('stroke-dasharray', aDashArray);
If aOffset <> 0 Then GetStyle.SetProperty('stroke-dashoffset', FloatToStr(aOffset, TFormatSettings.Invariant));
Result := Self;
End;

Function TNeoSVGElement.SetStrokeCap(Const aCap : String) : TNeoSVGElement;
Begin
GetStyle.SetProperty('stroke-linecap', aCap);
Result := Self;
End;

Function TNeoSVGElement.SetStrokeJoin(Const aJoin : String) : TNeoSVGElement;
Begin
GetStyle.SetProperty('stroke-linejoin', aJoin);
Result := Self;
End;

Function TNeoSVGElement.SetOpacity(Const aValue : Single) : TNeoSVGElement;
Begin
SetAttr('opacity', FloatToStr(aValue, TFormatSettings.Invariant));
Result := Self;
End;

Function TNeoSVGElement.SetBlur(Const aDeviation : Single) : TNeoSVGElement;
Var
   LID : String;
Begin
LID := 'filter_' + TagName + '_' + IntToHex(Random(65535), 4);
TNeoSVGElement(FISSVG.GetRoot).AddBlurFilter(LID, aDeviation);
Result := SetBlurFilter(LID);
End;

Function TNeoSVGElement.SetBlurFilter(Const aID : String) : TNeoSVGElement;
Begin
GetStyle.SetProperty('filter', 'url(#' + aID + ')');
Result := Self;
End;

Function TNeoSVGElement.SetVisibility(Const aVisible : Boolean) : TNeoSVGElement;
Begin
If aVisible Then SetAttr('visibility', 'visible') Else SetAttr('visibility', 'hidden');
Result := Self;
End;

Function TNeoSVGElement.SetVisibility(Const aValue : String) : TNeoSVGElement;
Begin
SetAttr('visibility', aValue);
Result := Self;
End;

Function TNeoSVGElement.SetFontSize(Const aSize : Single) : TNeoSVGElement;
Begin
SetAttr('font-size', FloatToStr(aSize, TFormatSettings.Invariant));
Result := Self;
End;

Function TNeoSVGElement.SetFontSize(Const aValue : String) : TNeoSVGElement;
Begin
SetAttr('font-size', aValue);
Result := Self;
End;

Function TNeoSVGElement.UpdateTransform(Const aType, aValue : String) : TNeoSVGElement;
Var
   LCurrent : String;
   Lp, Li, Lj : Integer;
Begin
LCurrent := GetAttr('transform');
Lp        := PosEx(aType + '(', LCurrent, 1);
If Lp > 0 Then
   Begin
   // Substituir transforma��o existente
   Li := Lp;
   Lj := PosEx(')', LCurrent, Li);
   If Lj > 0 Then
      Begin
      Delete(LCurrent, Li, Lj - Li + 1);
      If LCurrent <> '' Then LCurrent := LCurrent + ' ' + aValue Else LCurrent := aValue;
      End;
   End
Else
   Begin
   // Adicionar nova transforma��o
   If LCurrent <> '' Then LCurrent := LCurrent + ' ' + aValue Else LCurrent := aValue;
   End;
SetAttr('transform', LCurrent.Trim);
Result := Self;
End;

Procedure TNeoSVGElement.ApplyTextRendering(Const aValue : TNeoTextRendering);
Var
   LStr : String;
Begin
Case aValue Of
   TNeoTextRendering.trAuto:               LStr := 'auto';
   TNeoTextRendering.trOptimizeSpeed:      LStr := 'optimizeSpeed';
   TNeoTextRendering.trOptimizeLegibility: LStr := 'optimizeLegibility';
   TNeoTextRendering.trGeometricPrecision: LStr := 'geometricPrecision';
   End;
SetAttr('text-rendering', LStr);
End;

Procedure TNeoSVGElement.ApplyShapeRendering(Const aValue : TNeoShapeRendering);
Var
   LStr : String;
Begin
Case aValue Of
   TNeoShapeRendering.srAuto:               LStr := 'auto';
   TNeoShapeRendering.srOptimizeSpeed:      LStr := 'optimizeSpeed';
   TNeoShapeRendering.srCrispEdges:         LStr := 'crispEdges';
   TNeoShapeRendering.srGeometricPrecision: LStr := 'geometricPrecision';
   End;
SetAttr('shape-rendering', LStr);
End;

Function TNeoSVGElement.TextRendering : TNeoTextRenderingPicker<TNeoSVGElement>;
Begin
Result := TNeoTextRenderingPicker<TNeoSVGElement>.Create(
   Procedure(aValue : TNeoTextRendering)
   Begin
   ApplyTextRendering(aValue);
   End, Self);
End;

Function TNeoSVGElement.ShapeRendering : TNeoShapeRenderingPicker<TNeoSVGElement>;
Begin
Result := TNeoShapeRenderingPicker<TNeoSVGElement>.Create(
   Procedure(aValue : TNeoShapeRendering)
   Begin
   ApplyShapeRendering(aValue);
   End, Self);
End;


Function TNeoSVGElement.SetRotation(Const aAngle : Single; Const aCenterX, aCenterY : Single) : TNeoSVGElement;
Var
   LFS  : TFormatSettings;
   LRot : String;
Begin
LFS  := TFormatSettings.Invariant;
LRot := 'rotate(' + FloatToStr(aAngle, LFS);
If (aCenterX <> 0) Or (aCenterY <> 0) Then
   LRot := LRot + ',' + FloatToStr(aCenterX, LFS) + ',' + FloatToStr(aCenterY, LFS);
LRot   := LRot + ')';
UpdateTransform('rotate', LRot);
Result := Self;
End;

Procedure TNeoSVGElement.ApplyTextAnchor(Const aAnchor : TNeoTextAnchor);
Begin
Case aAnchor Of
   TNeoTextAnchor.taStart : SetAttr('text-anchor', 'start');
   TNeoTextAnchor.taMiddle: SetAttr('text-anchor', 'middle');
   TNeoTextAnchor.taEnd   : SetAttr('text-anchor', 'end');
   End;
End;

Procedure TNeoSVGElement.ApplyDominantBaseline(Const aBaseline : TNeoDominantBaseline);
Begin
Case aBaseline Of
   TNeoDominantBaseline.dbAuto        : SetAttr('dominant-baseline', 'auto');
   TNeoDominantBaseline.dbCentral     : SetAttr('dominant-baseline', 'central');
   TNeoDominantBaseline.dbMiddle      : SetAttr('dominant-baseline', 'middle');
   TNeoDominantBaseline.dbHanging     : SetAttr('dominant-baseline', 'hanging');
   TNeoDominantBaseline.dbAlphabetic  : SetAttr('dominant-baseline', 'alphabetic');
   TNeoDominantBaseline.dbIdeographic : SetAttr('dominant-baseline', 'ideographic');
   TNeoDominantBaseline.dbMathematical: SetAttr('dominant-baseline', 'mathematical');
   End;
End;

Function TNeoSVGElement.TextAnchor : TNeoTextAnchorPicker<TNeoSVGElement>;
Begin
Result := TNeoTextAnchorPicker<TNeoSVGElement>.Create(
   Procedure(aAnchor : TNeoTextAnchor)
   Begin
   ApplyTextAnchor(aAnchor);
   End, Self);
End;

Function TNeoSVGElement.DominantBaseline : TNeoDominantBaselinePicker<TNeoSVGElement>;
Begin
Result := TNeoDominantBaselinePicker<TNeoSVGElement>.Create(
   Procedure(aBaseline : TNeoDominantBaseline)
   Begin
   ApplyDominantBaseline(aBaseline);
   End, Self);
End;

Function TNeoSVGElement.SetFontFamily(Const aFont : String) : TNeoSVGElement;
Begin
SetAttr('font-family', aFont);
Result := Self;
End;

Procedure TNeoSVGElement.ApplyFontWeight(Const aWeight : TNeoFontWeight);
Begin
Case aWeight Of
   TNeoFontWeight.fwNormal : SetAttr('font-weight', 'normal');
   TNeoFontWeight.fwBold   : SetAttr('font-weight', 'bold');
   TNeoFontWeight.fwBolder : SetAttr('font-weight', 'bolder');
   TNeoFontWeight.fwLighter: SetAttr('font-weight', 'lighter');
   End;
End;

Function TNeoSVGElement.FontWeight : TNeoSVGFontWeightPicker<TNeoSVGElement>;
Begin
Result := TNeoSVGFontWeightPicker<TNeoSVGElement>.Create(
   Procedure(aWeight : TNeoFontWeight)
   Begin
   ApplyFontWeight(aWeight);
   End, Self);
End;

Function TNeoSVGElement.SetFontWeight(Const aWeight : String) : TNeoSVGElement;
Begin
SetAttr('font-weight', aWeight);
Result := Self;
End;

Function TNeoSVGElement.SetFillOpacity(Const aOpacity : Single) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS := TFormatSettings.Invariant;
SetAttr('fill-opacity', FloatToStr(aOpacity, LFS));
Result := Self;
End;

Function TNeoSVGElement.SetTransform(Const aValue : String) : TNeoSVGElement;
Begin
SetAttr('transform', aValue);
Result := Self;
End;

Function TNeoSVGElement.SetScale(Const aScale : Single; Const aCenterX, aCenterY : Single) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS := TFormatSettings.Invariant;
UpdateTransform('scale', 'scale(' + FloatToStr(aScale, LFS) + ')');
Result := Self;
End;

Function TNeoSVGElement.SetTranslation(Const aDX, aDY : Single) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS := TFormatSettings.Invariant;
UpdateTransform('translate', 'translate(' + FloatToStr(aDX, LFS) + ',' + FloatToStr(aDY, LFS) + ')');
Result := Self;
End;

Function TNeoSVGElement.SetSkewX(Const aAngle : Single) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS := TFormatSettings.Invariant;
UpdateTransform('skewX', 'skewX(' + FloatToStr(aAngle, LFS) + ')');
Result := Self;
End;

Function TNeoSVGElement.SetSkewY(Const aAngle : Single) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS := TFormatSettings.Invariant;
UpdateTransform('skewY', 'skewY(' + FloatToStr(aAngle, LFS) + ')');
Result := Self;
End;

Function TNeoSVGElement.SetMatrix(Const a, b, c, d, e, f : Single) : TNeoSVGElement;
Var
   LFS  : TFormatSettings;
   LMat : String;
Begin
LFS  := TFormatSettings.Invariant;
LMat := Format('matrix(%g,%g,%g,%g,%g,%g)', [a, b, c, d, e, f], LFS);
UpdateTransform('matrix', LMat);
Result := Self;
End;

Function TNeoSVGElement.SetMatrix(Const aMatrix : TMatrix) : TNeoSVGElement;
Begin
Result := SetMatrix(aMatrix.m11, aMatrix.m12, aMatrix.m21, aMatrix.m22, aMatrix.m31, aMatrix.m32);
End;

Function TNeoSVGElement.SetID(Const aID : String) : TNeoSVGElement;
Begin
SetAttr('id', aID);
Result := Self;
End;

Function TNeoSVGElement.SetClass(Const aClass : String) : TNeoSVGElement;
Begin
SetAttr('class', aClass);
Result := Self;
End;

Function TNeoSVGElement.SetViewBox(aX, aY, aW, aH : Single) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS    := TFormatSettings.Invariant;
SetAttr('viewBox', Format('%g %g %g %g', [aX, aY, aW, aH], LFS));
Result := Self;
End;

Function TNeoSVGElement.AddChild(Const aTagName : String) : TNeoSVGElement;
Begin
Result         := TNeoSVGElement.Create(FISSVG);
Result.TagName := aTagName;
Result.Parent  := Self;
Children.Add(Result);
End;

Function TNeoSVGElement.AddChild(aElement : TNeoSVGElement) : TNeoSVGElement;
Begin
aElement.Parent := Self;
Children.Add(aElement);
Result := aElement;
End;

Function TNeoSVGElement.Clone(aISSVG : INeoSVG = Nil) : TNeoSVGElement;
Var
   LISSVG : INeoSVG;
   LChild : TNeoSVGElement;
   LPair  : TPair<String, String>;
Begin
If aISSVG <> Nil Then LISSVG := aISSVG Else LISSVG := FISSVG;
Result         := TNeoSVGElement.Create(LISSVG);
Result.TagName := TagName;
Result.Content := Content;

// Clone Attributes
For LPair In Attributes Do
   Result.Attributes.Add(LPair.Key, LPair.Value);

// Clone Children
For LChild In Children Do
   Result.Children.Add(LChild.Clone(LISSVG));
End;

Function TNeoSVGElement.AddGroup(Const aID : String) : TNeoSVGElement;
Begin
Result := AddChild('g');
If aID <> '' Then Result.SetAttr('id', aID);
End;

Function TNeoSVGElement.AddPath(Const aData : String; Const aID : String) : TNeoSVGElement;
Begin
Result := AddChild('path');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('d', aData);
End;

Function TNeoSVGElement.AddRect(aX, aY, aW, aH : Single; Const aID : String) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS    := TFormatSettings.Invariant;
Result := AddChild('rect');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('x', FloatToStr(aX, LFS));
Result.SetAttr('y', FloatToStr(aY, LFS));
Result.SetAttr('width', FloatToStr(aW, LFS));
Result.SetAttr('height', FloatToStr(aH, LFS));
End;

Function TNeoSVGElement.AddLine(aX1, aY1, aX2, aY2 : Single; Const aID : String) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS    := TFormatSettings.Invariant;
Result := AddChild('line');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('x1', FloatToStr(aX1, LFS));
Result.SetAttr('y1', FloatToStr(aY1, LFS));
Result.SetAttr('x2', FloatToStr(aX2, LFS));
Result.SetAttr('y2', FloatToStr(aY2, LFS));
End;

Function TNeoSVGElement.AddPolygon(Const aPoints : String; Const aID : String) : TNeoSVGElement;
Begin
Result := AddChild('polygon');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('points', aPoints);
End;

Function TNeoSVGElement.AddPolyline(Const aPoints : String; Const aID : String) : TNeoSVGElement;
Begin
Result := AddChild('polyline');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('points', aPoints);
End;

Function TNeoSVGElement.AddText(Const aText : String; aX, aY : Single; Const aID : String) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS    := TFormatSettings.Invariant;
Result := AddChild('text');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('x', FloatToStr(aX, LFS));
Result.SetAttr('y', FloatToStr(aY, LFS));
Result.Content := aText;
End;

Function TNeoSVGElement.AddImage(Const aHref : String; aX, aY, aW, aH : Single; Const aID : String) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS    := TFormatSettings.Invariant;
Result := AddChild('image');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('xlink:href', aHref);
Result.SetAttr('x', FloatToStr(aX, LFS));
Result.SetAttr('y', FloatToStr(aY, LFS));
Result.SetAttr('width', FloatToStr(aW, LFS));
Result.SetAttr('height', FloatToStr(aH, LFS));
End;

Function TNeoSVGElement.AddCircle(Const aCX, aCY, aR : Single; Const aID : String) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS    := TFormatSettings.Invariant;
Result := AddChild('circle');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('cx', FloatToStr(aCX, LFS));
Result.SetAttr('cy', FloatToStr(aCY, LFS));
Result.SetAttr('r', FloatToStr(aR, LFS));
End;

Function TNeoSVGElement.AddEllipse(Const aCX, aCY, aRX, aRY : Single; Const aID : String) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS    := TFormatSettings.Invariant;
Result := AddChild('ellipse');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('cx', FloatToStr(aCX, LFS));
Result.SetAttr('cy', FloatToStr(aCY, LFS));
Result.SetAttr('rx', FloatToStr(aRX, LFS));
Result.SetAttr('ry', FloatToStr(aRY, LFS));
End;

Function TNeoSVGElement.AddLinearGradient(Const aID : String; aX1, aY1, aX2, aY2 : Single; Const aStops : TArray<String>) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
   Li  : Integer;
Begin
LFS    := TFormatSettings.Invariant;
Result := AddChild('linearGradient');
Result.SetAttr('id', aID);
Result.SetAttr('x1', FloatToStr(aX1, LFS));
Result.SetAttr('y1', FloatToStr(aY1, LFS));
Result.SetAttr('x2', FloatToStr(aX2, LFS));
Result.SetAttr('y2', FloatToStr(aY2, LFS));

Li := 0;
While Li < Length(aStops) Do
   Begin
   Result.AddChild('stop').SetAttr('stop-color', aStops[Li]).SetAttr('offset', aStops[Li+1]);
   Inc(Li, 2);
   End;
End;

Function TNeoSVGElement.AddRadialGradient(Const aID : String; aCX, aCY, aR, aFX, aFY : Single; Const aStops : TArray<String>) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
   Li  : Integer;
Begin
LFS    := TFormatSettings.Invariant;
Result := AddChild('radialGradient');
Result.SetAttr('id', aID);
Result.SetAttr('cx', FloatToStr(aCX, LFS));
Result.SetAttr('cy', FloatToStr(aCY, LFS));
Result.SetAttr('r', FloatToStr(aR, LFS));
Result.SetAttr('fx', FloatToStr(aFX, LFS));
Result.SetAttr('fy', FloatToStr(aFY, LFS));

Li := 0;
While Li < Length(aStops) Do
   Begin
   Result.AddChild('stop').SetAttr('stop-color', aStops[Li]).SetAttr('offset', aStops[Li+1]);
   Inc(Li, 2);
   End;
End;

Function TNeoSVGElement.AddStop(Const aColor : TAlphaColor; Const aOffset : Single; Const aOpacity : Single = 1) : TNeoSVGElement;
Begin
Result := AddStop(aColor, FloatToStr(aOffset, TFormatSettings.Invariant), aOpacity);
End;

Function TNeoSVGElement.AddStop(Const aColor : TAlphaColor; Const aOffset : String; Const aOpacity : Single = 1) : TNeoSVGElement;
Var
   LStop : TNeoSVGElement;
Begin
LStop := AddChild('stop');
LStop.SetAttr('stop-color', AlphaColorToSVGColor(aColor));
LStop.SetAttr('offset', aOffset);
If aOpacity <> 1 Then LStop.SetAttr('stop-opacity', FloatToStr(aOpacity, TFormatSettings.Invariant));
Result := Self;
End;

Function TNeoSVGElement.AddBlurFilter(Const aID : String; Const aDeviation : Single) : TNeoSVGElement;
Begin
Result := AddChild('filter');
Result.SetAttr('id', aID);
Result.AddChild('feGaussianBlur').SetAttr('stdDeviation', FloatToStr(aDeviation, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.AddAnimate(Const aAttrName, aFrom, aTo : String; aDuration : Single; Const aRepeatCount, aID : String) : TNeoSVGElement;
Var
   LAnim : TNeoSVGElement;
Begin
LAnim := AddChild('animate');
If aID <> '' Then LAnim.SetAttr('id', aID);
LAnim.SetAttr('attributeName', aAttrName);
LAnim.SetAttr('from', aFrom);
LAnim.SetAttr('to', aTo);
LAnim.SetAttr('dur', FloatToStr(aDuration, TFormatSettings.Invariant) + 's');
If aRepeatCount <> '' Then LAnim.SetAttr('repeatCount', aRepeatCount);
Result := LAnim;
End;

Function TNeoSVGElement.AddAnimateTransform(Const aTransformType, aFrom, aTo : String; aDuration : Single; Const aRepeatCount, aID : String) : TNeoSVGElement;
Var
   LAnim : TNeoSVGElement;
Begin
LAnim := AddChild('animateTransform');
If aID <> '' Then LAnim.SetAttr('id', aID);
LAnim.SetAttr('attributeName', 'transform');
LAnim.SetAttr('type', aTransformType);
LAnim.SetAttr('from', aFrom);
LAnim.SetAttr('to', aTo);
LAnim.SetAttr('dur', FloatToStr(aDuration, TFormatSettings.Invariant) + 's');
If aRepeatCount <> '' Then LAnim.SetAttr('repeatCount', aRepeatCount);
Result := LAnim;
End;

Function TNeoSVGElement.AddAnimateMotion(Const aPath : String; aDuration : Single; Const aRepeatCount, aID : String) : TNeoSVGElement;
Var
   LAnim : TNeoSVGElement;
Begin
LAnim := AddChild('animateMotion');
If aID <> '' Then LAnim.SetAttr('id', aID);
LAnim.SetAttr('path', aPath);
LAnim.SetAttr('dur', FloatToStr(aDuration, TFormatSettings.Invariant) + 's');
If aRepeatCount <> '' Then LAnim.SetAttr('repeatCount', aRepeatCount);
Result := LAnim;
End;

Function TNeoSVGElement.AddAnimateSet(Const aAttrName, aTo, aBegin, aRepeatCount, aID : String) : TNeoSVGElement;
Var
   LSet : TNeoSVGElement;
Begin
LSet := AddChild('set');
If aID <> '' Then LSet.SetAttr('id', aID);
LSet.SetAttr('attributeName', aAttrName);
LSet.SetAttr('to', aTo);
If aBegin <> '' Then LSet.SetAttr('begin', aBegin);
If aRepeatCount <> '' Then LSet.SetAttr('repeatCount', aRepeatCount);
Result := LSet;
End;

Function TNeoSVGElement.AddDefs(Const aID : String) : TNeoSVGElement;
Begin
Result := AddChild('defs');
If aID <> '' Then Result.SetAttr('id', aID);
End;

Function TNeoSVGElement.AddUse(Const aHref : String; aX, aY : Single; Const aID : String) : TNeoSVGElement;
Var
   LFS : TFormatSettings;
Begin
LFS    := TFormatSettings.Invariant;
Result := AddChild('use');
If aID <> '' Then Result.SetAttr('id', aID);
Result.SetAttr('xlink:href', aHref);
Result.SetAttr('x', FloatToStr(aX, LFS));
Result.SetAttr('y', FloatToStr(aY, LFS));
End;

Function TNeoSVGElement.AddClipPath(Const aID : String) : TNeoSVGElement;
Begin
Result := AddChild('clipPath');
Result.SetAttr('id', aID);
End;

Function TNeoSVGElement.AddMask(Const aID : String) : TNeoSVGElement;
Begin
Result := AddChild('mask');
Result.SetAttr('id', aID);
End;

Function TNeoSVGElement.AnimateValues(Const aAttrName : String; Const aValues : TArray<Single>; Const aKeyTimes : TArray<Single>; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single) : TNeoSVGElement;
Var
   LAnim    : TNeoSVGElement;
   LValStr  : String;
   LKeyStr  : String;
   Li       : Integer;
   LFS      : TFormatSettings;
Begin
LFS := TFormatSettings.Invariant;
LAnim := AddChild('animate');
LAnim.SetAttr('attributeName', aAttrName);
LAnim.SetAttr('dur', FloatToStr(aDuration, LFS) + 's');
LAnim.SetAttr('repeatCount', aRepeat.Value);
If aBegin <> 0 Then LAnim.SetAttr('begin', FloatToStr(aBegin, LFS) + 's');

LValStr := '';
For Li := 0 To High(aValues) Do
   Begin
   If Li > 0 Then LValStr := LValStr + ';';
   LValStr := LValStr + FloatToStr(aValues[Li], LFS);
   End;
LAnim.SetAttr('values', LValStr);

If Length(aKeyTimes) > 0 Then
   Begin
   LKeyStr := '';
   For Li := 0 To High(aKeyTimes) Do
      Begin
      If Li > 0 Then LKeyStr := LKeyStr + ';';
      LKeyStr := LKeyStr + FloatToStr(aKeyTimes[Li], LFS);
      End;
   LAnim.SetAttr('keyTimes', LKeyStr);
   End;

Result := Self;
End;

Function TNeoSVGElement.AnimateColorValues(Const aAttrName : String; Const aValues : TArray<TAlphaColor>; Const aKeyTimes : TArray<Single>; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single) : TNeoSVGElement;
Var
   LAnim    : TNeoSVGElement;
   LValStr  : String;
   LKeyStr  : String;
   Li       : Integer;
   LFS      : TFormatSettings;
Begin
LFS := TFormatSettings.Invariant;
LAnim := AddChild('animate');
LAnim.SetAttr('attributeName', aAttrName);
LAnim.SetAttr('dur', FloatToStr(aDuration, LFS) + 's');
LAnim.SetAttr('repeatCount', aRepeat.Value);
If aBegin <> 0 Then LAnim.SetAttr('begin', FloatToStr(aBegin, LFS) + 's');

LValStr := '';
For Li := 0 To High(aValues) Do
   Begin
   If Li > 0 Then LValStr := LValStr + ';';
   LValStr := LValStr + AlphaColorToSVGColor(aValues[Li]);
   End;
LAnim.SetAttr('values', LValStr);

If Length(aKeyTimes) > 0 Then
   Begin
   LKeyStr := '';
   For Li := 0 To High(aKeyTimes) Do
      Begin
      If Li > 0 Then LKeyStr := LKeyStr + ';';
      LKeyStr := LKeyStr + FloatToStr(aKeyTimes[Li], LFS);
      End;
   LAnim.SetAttr('keyTimes', LKeyStr);
   End;

Result := Self;
End;

Function TNeoSVGElement.AnimateFill(Const aFrom, aTo : TAlphaColor; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single) : TNeoSVGElement;
Begin
Result := AnimateColorValues('fill', [aFrom, aTo], [0, 1], aDuration, aRepeat, aBegin);
End;

Function TNeoSVGElement.AnimateOpacity(Const aFrom, aTo : Single; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single) : TNeoSVGElement;
Begin
Result := AnimateValues('opacity', [aFrom, aTo], [0, 1], aDuration, aRepeat, aBegin);
End;

Function TNeoSVGElement.AnimateStrokeDash(Const aValues : TArray<String>; Const aKeyTimes : TArray<Single>; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single) : TNeoSVGElement;
Var
   LAnim    : TNeoSVGElement;
   LValStr  : String;
   LKeyStr  : String;
   Li       : Integer;
   LFS      : TFormatSettings;
Begin
LFS   := TFormatSettings.Invariant;
LAnim := AddChild('animate');
LAnim.SetAttr('attributeName', 'stroke-dasharray');
LAnim.SetAttr('dur', FloatToStr(aDuration, LFS) + 's');
LAnim.SetAttr('repeatCount', aRepeat.Value);
If aBegin <> 0 Then LAnim.SetAttr('begin', FloatToStr(aBegin, LFS) + 's');

LValStr := '';
For Li := 0 To High(aValues) Do
   Begin
   If Li > 0 Then LValStr := LValStr + ';';
   LValStr := LValStr + aValues[Li];
   End;
LAnim.SetAttr('values', LValStr);

If Length(aKeyTimes) > 0 Then
   Begin
   LKeyStr := '';
   For Li := 0 To High(aKeyTimes) Do
      Begin
      If Li > 0 Then LKeyStr := LKeyStr + ';';
      LKeyStr := LKeyStr + FloatToStr(aKeyTimes[Li], LFS);
      End;
   LAnim.SetAttr('keyTimes', LKeyStr);
   End;

Result := Self;
End;

Function TNeoSVGElement.AnimateStrokeDashOffset(Const aFrom, aTo : Single; aDuration : Single; Const aRepeat : TNeoSVGRepeat; Const aBegin : Single) : TNeoSVGElement;
Begin
Result := AnimateValues('stroke-dashoffset', [aFrom, aTo], [0, 1], aDuration, aRepeat, aBegin);
End;

Function TNeoSVGElement.AnimateStrokeDraw(Const aDuration : Single; Const aRepeat : TNeoSVGRepeat) : TNeoSVGElement;
Var
   LLength : Single;
   LPath   : TPathData;
   LPoly   : TPolygon;
   La, Lb  : Single;
   Li      : Integer;
Begin
LLength := 0;
// Calcular comprimento aproximado
If SameText(TagName, 'path') Then
   Begin
   LPath := TPathData.Create;
   Try
      LPath.Data := GetAttr('d');
      LPath.FlattenToPolygon(LPoly, 1);
      For Li := 0 To Length(LPoly) - 2 Do LLength := LLength + LPoly[Li].Distance(LPoly[Li+1]);
   Finally LPath.Free; End;
   End
Else If SameText(TagName, 'rect') Then
   Begin
   LLength := (SVGFloat(GetAttr('width')) + SVGFloat(GetAttr('height'))) * 2;
   End
Else If SameText(TagName, 'circle') Then
   Begin
   LLength := 2 * PI * SVGFloat(GetAttr('r'));
   End
Else If SameText(TagName, 'ellipse') Then
   Begin
   La := SVGFloat(GetAttr('rx'));
   Lb := SVGFloat(GetAttr('ry'));
   LLength := PI * (3*(La+Lb) - Sqrt((3*La+Lb)*(La+3*Lb)));
   End
Else If SameText(TagName, 'line') Then
   Begin
   LLength := PointF(SVGFloat(GetAttr('x1')), SVGFloat(GetAttr('y1'))).Distance(PointF(SVGFloat(GetAttr('x2')), SVGFloat(GetAttr('y2'))));
   End;

If LLength > 0 Then
   Begin
   SetStrokeDash(FloatToStr(LLength, TFormatSettings.Invariant), LLength);
   AnimateStrokeDashOffset(LLength, 0, aDuration, aRepeat);
   End;
Result := Self;
End;

Function TNeoSVGElement.GetInheritedStyleProperty(Const aName : String) : String;
Var
   LProp : TNeoSVGProperty;
Begin
Result := GetAttr(aName);
If Result = '' Then
   Begin
   LProp := GetStyle.GetProperty(aName);
   If (LProp <> Nil) And (LProp.Value <> '') Then Result := LProp.Value;
   End;
If (Result = '') And (FParent <> Nil) Then Result := FParent.GetInheritedStyleProperty(aName);
End;

Function TNeoSVGElement.ElementType : TNeoSVGElementType;
Begin
If      TagName = 'svg'              Then Result := seSVG
Else If TagName = 'g'                Then Result := seGroup
Else If TagName = 'path'             Then Result := sePath
Else If TagName = 'rect'             Then Result := seRect
Else If TagName = 'circle'           Then Result := seCircle
Else If TagName = 'ellipse'          Then Result := seEllipse
Else If TagName = 'line'             Then Result := seLine
Else If TagName = 'polygon'          Then Result := sePolygon
Else If TagName = 'polyline'         Then Result := sePolyline
Else If TagName = 'text'             Then Result := seText
Else If TagName = 'linearGradient'   Then Result := seLinearGradient
Else If TagName = 'radialGradient'   Then Result := seRadialGradient
Else If TagName = 'stop'             Then Result := seStop
Else If TagName = 'filter'           Then Result := seFilter
Else If TagName = 'feGaussianBlur'   Then Result := seFeGaussianBlur
Else If TagName = 'feDropShadow'     Then Result := seFeDropShadow
Else If TagName = 'feOffset'         Then Result := seFeOffset
Else If TagName = 'feBlend'          Then Result := seFeBlend
Else If TagName = 'feColorMatrix'    Then Result := seFeColorMatrix
Else If TagName = 'animate'          Then Result := seAnimate
Else If TagName = 'animateTransform' Then Result := seAnimateTransform
Else If TagName = 'animateMotion'    Then Result := seAnimateMotion
Else If TagName = 'set'              Then Result := seSet
Else If TagName = 'defs'             Then Result := seDefs
Else If TagName = 'use'              Then Result := seUse
Else If TagName = 'tspan'            Then Result := seTSpan
Else If TagName = 'image'            Then Result := seImage
Else If TagName = 'clipPath'         Then Result := seClipPath
Else If TagName = 'mask'             Then Result := seMask
Else                                      Result := seUnknown;
End;

Function TNeoSVGElement.SetX(Const aValue : Single) : TNeoSVGElement;
Begin
Result := SetAttr('x', FloatToStr(aValue, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.SetY(Const aValue : Single) : TNeoSVGElement;
Begin
Result := SetAttr('y', FloatToStr(aValue, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.SetWidth(Const aValue : Single) : TNeoSVGElement;
Begin
Result := SetAttr('width', FloatToStr(aValue, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.SetHeight(Const aValue : Single) : TNeoSVGElement;
Begin
Result := SetAttr('height', FloatToStr(aValue, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.SetCX(Const aValue : Single) : TNeoSVGElement;
Begin
Result := SetAttr('cx', FloatToStr(aValue, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.SetCY(Const aValue : Single) : TNeoSVGElement;
Begin
Result := SetAttr('cy', FloatToStr(aValue, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.SetR(Const aValue : Single) : TNeoSVGElement;
Begin
Result := SetAttr('r', FloatToStr(aValue, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.SetRX(Const aValue : Single) : TNeoSVGElement;
Begin
Result := SetAttr('rx', FloatToStr(aValue, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.SetRY(Const aValue : Single) : TNeoSVGElement;
Begin
Result := SetAttr('ry', FloatToStr(aValue, TFormatSettings.Invariant));
End;

Function TNeoSVGElement.SetD(Const aValue : String) : TNeoSVGElement;
Begin
Result := SetAttr('d', aValue);
End;

Function TNeoSVGElement.SetPoints(Const aValue : String) : TNeoSVGElement;
Begin
Result := SetAttr('points', aValue);
End;

Function TNeoSVGElement.ToXML(Const aDeep : Integer) : String;
Var
   LIndent  : String;
   LChild   : TNeoSVGElement;
   LBuilder : TStringBuilder;
   LPair    : TPair<String, String>;
Begin
LIndent  := StringOfChar(' ', aDeep * 3);
LBuilder := TStringBuilder.Create;
Try
   LBuilder.Append(LIndent).Append('<').Append(TagName);
   For LPair In Attributes Do LBuilder.Append(' ').Append(LPair.Key).Append('="').Append(LPair.Value).Append('"');

   If (Children.Count = 0) And (Content = '') Then LBuilder.Append(' />')
   Else
      Begin
      LBuilder.Append('>');
      If Content <> '' Then LBuilder.Append(Content);
      If Children.Count > 0 Then
         Begin
         LBuilder.Append(#13#10);
         For LChild In Children Do LBuilder.Append(LChild.ToXML(aDeep + 1)).Append(#13#10);
         LBuilder.Append(LIndent);
         End;
      LBuilder.Append('</').Append(TagName).Append('>');
      End;
   Result := LBuilder.ToString;
Finally LBuilder.Free; End;
End;

Function InterpolateSingle(Const aStart, aStop, aT : Single) : Single;
Begin
Result := aStart + (aStop - aStart) * aT;
End;

Function InterpolateKeyFrames(Const aTimePct : Single; Const aKeyTimes : TArray<Single>; Out aIndex : Integer; Out aLocalPct : Single) : Boolean;
Var
   Li : Integer;
Begin
Result := False;
aIndex := 0;
aLocalPct := 0;
If Length(aKeyTimes) < 2 Then Exit;

For Li := 0 To Length(aKeyTimes) - 2 Do
   Begin
   If (aTimePct >= aKeyTimes[Li]) And (aTimePct <= aKeyTimes[Li+1]) Then
      Begin
      aIndex := Li;
      If (aKeyTimes[Li+1] - aKeyTimes[Li]) > 0 Then aLocalPct := (aTimePct - aKeyTimes[Li]) / (aKeyTimes[Li+1] - aKeyTimes[Li]) Else aLocalPct := 0;
      Result := True;
      Break;
      End;
   End;
End;

end.
