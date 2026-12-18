{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.SVG;

interface

uses
   System.SysUtils, System.Classes, System.Generics.Collections, System.Types, System.StrUtils,
   System.Math, System.Generics.Defaults, System.UITypes, System.Math.Vectors, FMX.Graphics,
   FMX.Types, FMX.Platform, System.Diagnostics, System.IOUtils,
   NeoUI.Interfaces,
   NeoUI.SVGElement,
   NeoUI.Core;

Type

   TNeoSVG = Class(TInterfacedObject, INeoSVG)
      Private
         FRoot             : TNeoSVGElement;
         FIDIndex          : TDictionary<String, TNeoSVGElement>;
         FOnChanged        : TNotifyEvent;
         // Context Fields
         FCurrentElement   : TNeoSVGElement; // Target for attributes (Last created element)
         FCurrentGradient  : TNeoSVGElement;
         FCurrentParent    : TNeoSVGElement; // Container for new shapes (Root or Group)
         FCurrentFilter    : TNeoSVGElement;
         Procedure Parse(aXML : String);
         Function  CleanXML(Const aXML : String)       : String;
         // Interface Implementation Accessors
         Function  GetRoot                             : TObject;
         Function  GetOnChanged                        : TNotifyEvent;
         Procedure SetOnChanged(Const aValue : TNotifyEvent);
         // Internal helper to add child correctly and update pointers
         Procedure AppendShape(aElement : TNeoSVGElement);
         Procedure AppendAnimation(aElement : TNeoSVGElement);
      Public
         Constructor Create(Const aXML : String = '');
         Destructor  Destroy; Override;
         Class Function New                            : INeoSVG;
         Procedure Clear;
         Procedure RegisterID(Const aID : String; aElement : TObject);
         Procedure UnregisterID(Const aID : String);
         Function  FindByID(Const aID : String)        : TObject;
         // Shape Creation
         Function  AddRect(aX, aY, aWidth, aHeight : Single; Const aID : String = '') : INeoSVG;
         Function  AddCircle(aCx, aCy, aRadius : Single; Const aID : String = '')     : INeoSVG;
         Function  AddEllipse(aCx, aCy, aRx, aRy : Single; Const aID : String = '')   : INeoSVG;
         Function  AddLine(aX1, aY1, aX2, aY2 : Single; Const aID : String = '')      : INeoSVG;
         Function  AddPath(Const aPathData : String; Const aID : String = '')         : INeoSVG;
         Function  AddText(aX, aY : Single; Const aText : String;
               Const aID : String = '')                                               : INeoSVG;
         Function  AddGroup(Const aID : String = '')                                  : INeoSVG;
         Function  EndGroup                                                           : INeoSVG;
         // File I/O (Fluent)
         Function  LoadFromFile(Const aFileName : String)                             : INeoSVG;
         Function  LoadFromStream(Const aStream : TStream)                            : INeoSVG;
         Function  LoadFromString(Const aXML : String)                                : INeoSVG;
         Function  SaveToFile(Const aFileName : String)                               : INeoSVG;
         Function  SaveToStream(Const aStream : TStream)                              : INeoSVG;
         Function  SaveToString                                                       : String;
         // Context Management (Fluent)
         Function  ForElement(Const aID : String)                                     : INeoSVG;
         Function  EndElement                                                         : INeoSVG;
         Function  Root                                                               : INeoSVG;
         // Modify Methods (UPSERT - Add or Update)
         Function  ModifyFill(Const aColor : TAlphaColor)                             : INeoSVG; Overload;
         Function  ModifyFill(Const aColorHex : String)                               : INeoSVG; Overload;
         Function  ModifyStroke(Const aColor : TAlphaColor)                           : INeoSVG; Overload;
         Function  ModifyStroke(Const aColorHex : String)                             : INeoSVG; Overload;
         Function  ModifyThickness(aWidth : Single)                                   : INeoSVG;
         Function  ModifyStrokeWidth(aWidth : Single)                                 : INeoSVG;
         Function  ModifyOpacity(aOpacity : Single)                                   : INeoSVG;
         Function  ModifyVisibility(aVisible : Boolean)                               : INeoSVG;
         Function  ModifyAttribute(Const aName, aValue : String)                      : INeoSVG;
         Function  SetAttr(Const aName, aValue : String)                              : INeoSVG;
         // Helpers
         Function  SetViewBox(aX, aY, aW, aH : Single)                                : INeoSVG;
         Function  SetWidth(Const aValue : Single)                                    : INeoSVG; Overload;
         Function  SetWidth(Const aValue : String)                                    : INeoSVG; Overload;
         Function  SetHeight(Const aValue : Single)                                   : INeoSVG; Overload;
         Function  SetHeight(Const aValue : String)                                   : INeoSVG; Overload;
         Function  SetSize(Const aW, aH : Single)                                     : INeoSVG;
         Function  SetPreserveAspectRatio(Const aValue : String)                       : INeoSVG;
         // Fill & Stroke (for newly created elements)
         Function  SetFill(Const aColor : TAlphaColor)                                : INeoSVG; Overload;
         Function  SetFill(Const aColorHex : String)                                  : INeoSVG; Overload;
         Function  SetFillNone                                                        : INeoSVG;
         Function  SetFillGradient(Const aGradientID : String)                        : INeoSVG;
         Function  SetStroke(Const aColor : TAlphaColor)                              : INeoSVG; Overload;
         Function  SetStroke(Const aColorHex : String)                                : INeoSVG; Overload;
         Function  SetStroke(Const aColor : TAlphaColor; aWidth : Single)             : INeoSVG; Overload;
         Function  SetStrokeNone                                                      : INeoSVG;
         Function  SetThickness(aWidth : Single)                                      : INeoSVG;
         Function  SetStrokeWidth(aWidth : Single)                                    : INeoSVG;
         Function  StrokeDash                                                         : TNeoStrokeDashPicker<INeoSVG>;
         Function  SetStrokeDashArray(Const aDashes : TArray<Single>)                 : INeoSVG;
         Function  SetStrokeLineCap(Const aValue : String)                            : INeoSVG;
         Function  SetStrokeLineJoin(Const aValue : String)                           : INeoSVG;
         Function  TextAnchor                                                         : TNeoTextAnchorPicker<INeoSVG>;
         Function  DominantBaseline                                                   : TNeoDominantBaselinePicker<INeoSVG>;
         Function  SetFontFamily(Const aFont : String)                                : INeoSVG;
         Function  FontWeight                                                         : TNeoSVGFontWeightPicker<INeoSVG>;
         Function  SetFontWeight(Const aWeight : String)                              : INeoSVG;
         Function  SetFontSize(Const aSize : Single)                                  : INeoSVG;
         Function  SetFillOpacity(Const aOpacity : Single)                            : INeoSVG;
         Function  SetTransform(Const aTransform : String)                            : INeoSVG;
         Function  TextRendering                                                      : TNeoTextRenderingPicker<INeoSVG>;
         Function  ShapeRendering                                                     : TNeoShapeRenderingPicker<INeoSVG>;
         // Gradients
         Function  BeginLinearGradient(Const aID : String;
               aX1, aY1, aX2, aY2 : Single)                                           : INeoSVG; Overload;
         Function  BeginLinearGradient(Const aID : String; aAngleDegrees : Single)    : INeoSVG; Overload;
         Function  BeginRadialGradient(Const aID : String;
               aCx, aCy, aRadius : Single)                                            : INeoSVG; Overload;
         Function  BeginRadialGradient(Const aID : String;
               aCx, aCy, aRadius, aFx, aFy : Single)                                  : INeoSVG; Overload;
         Function  AddGradientStop(aOffset : Single; Const aColor : TAlphaColor;
               aOpacity : Single = 1.0)                                               : INeoSVG; Overload;
         Function  AddGradientStop(aOffset : Single; Const aColorHex : String;
               aOpacity : Single = 1.0)                                               : INeoSVG; Overload;
         Function  EndGradient                                                        : INeoSVG;
         // Filters (Essential)
         Function  BeginFilter(Const aID : String)                                    : INeoSVG;
         Function  AddFeGaussianBlur(aStdDeviation : Single;
               Const aIn : String = ''; Const aResult : String = '')                  : INeoSVG;
         Function  AddFeDropShadow(aDx, aDy, aBlur : Single;
               Const aColor : TAlphaColor)                                            : INeoSVG;
         Function  AddFeOffset(aDx, aDy : Single;
               Const aIn : String = ''; Const aResult : String = '')                  : INeoSVG;
         Function  AddFeBlend(Const aMode : String;
               Const aIn1, aIn2 : String; Const aResult : String = '')                : INeoSVG;
         Function  AddFeColorMatrix(Const aType : String;
               Const aValues : String = ''; Const aIn : String = '')                  : INeoSVG;
         Function  EndFilter                                                          : INeoSVG;
         // Animation Markup
         Function  BeginAnimate(Const aAttributeName : String)                        : INeoSVG;
         Function  SetAnimateValues(Const aValues : String)                           : INeoSVG;
         Function  SetAnimateFromTo(Const aFrom, aTo : String)                        : INeoSVG;
         Function  SetAnimateDuration(Const aDuration : String)                       : INeoSVG;
         Function  SetAnimateRepeatCount(Const aCount : String)                       : INeoSVG;
         Function  EndAnimate                                                         : INeoSVG;
         Function  BeginAnimateTransform(Const aType : String)                        : INeoSVG;
         Function  EndAnimateTransform                                                : INeoSVG;
         Function  SetAnimateBegin(Const aBegin : String)                             : INeoSVG;
         Function  SetAnimateCalcMode(Const aMode : String)                           : INeoSVG;
         Function  SetAnimateKeyTimes(Const aTimes : String)                          : INeoSVG;
         Function  SetAnimateKeySplines(Const aSplines : String)                       : INeoSVG;
         Function  SetAnimateFill(Const aFill : String)                               : INeoSVG;
         Property OnChanged : TNotifyEvent  Read FOnChanged Write FOnChanged;
      End;

Implementation

Uses
   System.UIConsts;

{ TNeoSVG }

Constructor TNeoSVG.Create(Const aXML : String = '');
Begin
FIDIndex        := TDictionary<String, TNeoSVGElement>.Create;

FRoot           := TNeoSVGElement.Create(Self);
FRoot.TagName   := 'svg';
FRoot.SetAttr('xmlns', 'http://www.w3.org/2000/svg');
FRoot.SetAttr('xmlns:xlink', 'http://www.w3.org/1999/xlink');

FCurrentParent  := FRoot;
FCurrentElement := FRoot;

If aXML <> '' Then
   Begin
   Parse(aXML);
   End;
End;

Destructor TNeoSVG.Destroy;
Begin
FRoot   .Free;
FIDIndex.Free;

Inherited;
End;

Class Function TNeoSVG.New : INeoSVG;
Begin
Result := TNeoSVG.Create;
End;

Procedure TNeoSVG.Clear;
Begin
FRoot.Children.Clear;
FIDIndex.Clear;
FCurrentParent  := FRoot;
FCurrentElement := FRoot;
End;

Procedure TNeoSVG.AppendShape(aElement : TNeoSVGElement);
Begin
If FCurrentParent <> Nil Then
   Begin
   aElement.Parent := FCurrentParent;
   FCurrentParent.Children.Add(aElement);
   End;
FCurrentElement := aElement;
End;

Procedure TNeoSVG.AppendAnimation(aElement : TNeoSVGElement);
Begin
// Animations are children of the element they animate (Current Element)
If FCurrentElement <> Nil Then
   Begin
   aElement.Parent := FCurrentElement;
   FCurrentElement.Children.Add(aElement);
   FCurrentElement := aElement; // Switch context to animation
   End
Else
   Begin
   // Fallback: Append to Parent if no element selected
   AppendShape(aElement); 
   End;
End;

Function TNeoSVG.GetRoot : TObject;
Begin
Result := FRoot;
End;

Function TNeoSVG.GetOnChanged : TNotifyEvent;
Begin
Result := FOnChanged;
End;

Procedure TNeoSVG.SetOnChanged(Const aValue : TNotifyEvent);
Begin
FOnChanged := aValue;
End;

Procedure TNeoSVG.RegisterID(Const aID : String; aElement : TObject);
Begin
If (aID <> '') And (aElement Is TNeoSVGElement) Then
   FIDIndex.AddOrSetValue(aID, TNeoSVGElement(aElement));
End;

Procedure TNeoSVG.UnregisterID(Const aID : String);
Begin
If aID <> '' Then
   FIDIndex.Remove(aID);
End;

Function TNeoSVG.FindByID(Const aID : String) : TObject;
Var
   LElement : TNeoSVGElement;
Begin
If FIDIndex.TryGetValue(aID, LElement) Then
   Result := LElement
Else
   Result := Nil;
End;

Function TNeoSVG.CleanXML(Const aXML : String) : String;
Var
   Li, Lj : Integer;
Begin
Result := aXML.Trim;
If (Result <> '') And (Result[1] = #$FEFF) Then Delete(Result, 1, 1);
If Result.StartsWith('ï»¿') Then Delete(Result, 1, 3);
Result := Result.Trim;

While Pos('<!--', Result) > 0 Do
   Begin
   Li := Pos('<!--', Result);
   Lj := PosEx('-->', Result, Li);
   If Lj > 0 Then Delete(Result, Li, Lj - Li + 3) Else Break;
   End;
While Result.StartsWith('<?') Or Result.StartsWith('<!') Do
   Begin
   Lj := Pos('>', Result);
   If Lj > 0 Then Delete(Result, 1, Lj) Else Break;
   Result := Result.Trim;
   End;
End;

Procedure TNeoSVG.Parse(aXML : String);
Var
   Lp, Li, Lj, Lk                                               : Integer;
   LTagContent, LTagName, LAttrName, LAttrVal, LAttrStr, LTextContent : String;
   LStack                                                       : TStack<TNeoSVGElement>;
   LCurrent, LNewEl                                             : TNeoSVGElement;
   LQuote                                                       : Char;
   LSelfClosing                                                 : Boolean;
Begin
aXML   := CleanXML(aXML);
LStack := TStack<TNeoSVGElement>.Create;
Try
   LCurrent := Nil;
   Lp       := 1;
   While Lp <= Length(aXML) Do
      Begin
      Li := PosEx('<', aXML, Lp);
      If Li = 0 Then
         Begin
         LTextContent := Copy(aXML, Lp, MaxInt).Trim;
         If (LTextContent <> '') And Assigned(LCurrent) And (LCurrent <> FRoot) Then
            LCurrent.Content := LCurrent.Content + LTextContent;
         Break;
         End;

      If Li > Lp Then
         Begin
         LTextContent := Copy(aXML, Lp, Li - Lp).Trim;
         If (LTextContent <> '') And Assigned(LCurrent) And (LCurrent <> FRoot) Then
            LCurrent.Content := LCurrent.Content + LTextContent;
         End;
      Lp := Li;

      Lj := PosEx('>', aXML, Lp);
      If Lj = 0 Then Break;

      LTagContent := Copy(aXML, Lp + 1, Lj - Lp - 1).Trim;
      If LTagContent = '' Then { Iterate } Begin Lp := Lj + 1; Continue; End;

      If LTagContent.StartsWith('/') Then
         Begin
         If LStack.Count > 0 Then LCurrent := LStack.Pop;
         Lp := Lj + 1;
         Continue;
         End;

      LSelfClosing := LTagContent.EndsWith('/');
      If LSelfClosing Then LTagContent := Copy(LTagContent, 1, Length(LTagContent) - 1).Trim;

      Li := 1;
      While (Li <= Length(LTagContent)) And (LTagContent[Li] > ' ') Do Inc(Li);
      LTagName := Copy(LTagContent, 1, Li - 1);
      LAttrStr := Copy(LTagContent, Li, MaxInt).Trim;
      
      If LCurrent = Nil Then
         Begin
         If SameText(LTagName, 'svg') Then
            LNewEl := FRoot
         Else
            Begin
            LNewEl         := TNeoSVGElement.Create(Self);
            LNewEl.TagName := LTagName;
            FRoot.Children.Add(LNewEl);
            End;
         End
      Else
         Begin
         LNewEl         := TNeoSVGElement.Create(Self);
         LNewEl.TagName := LTagName;
         LNewEl.Parent  := LCurrent;
         LCurrent.Children.Add(LNewEl);
         End;

      Lk := 1;
      While Lk <= Length(LAttrStr) Do
         Begin
         While (Lk <= Length(LAttrStr)) And (LAttrStr[Lk] <= ' ') Do Inc(Lk);
         If Lk > Length(LAttrStr) Then Break;
         Li := Lk;
         While (Lk <= Length(LAttrStr)) And (LAttrStr[Lk] <> '=') And (LAttrStr[Lk] > ' ') Do Inc(Lk);
         LAttrName := Copy(LAttrStr, Li, Lk - Li);
         While (Lk <= Length(LAttrStr)) And (LAttrStr[Lk] <> '=') And (LAttrStr[Lk] <= ' ') Do Inc(Lk);
         If (Lk <= Length(LAttrStr)) And (LAttrStr[Lk] = '=') Then
            Begin
            Inc(Lk);
            While (Lk <= Length(LAttrStr)) And (LAttrStr[Lk] <= ' ') Do Inc(Lk);
            If (Lk <= Length(LAttrStr)) And ((LAttrStr[Lk] = '"') Or (LAttrStr[Lk] = '''')) Then
               Begin
               LQuote := LAttrStr[Lk]; Inc(Lk); Li := Lk;
               While (Lk <= Length(LAttrStr)) And (LAttrStr[Lk] <> LQuote) Do Inc(Lk);
               LAttrVal := Copy(LAttrStr, Li, Lk - Li); Inc(Lk);
               End
            Else
               Begin
               Li := Lk;
               While (Lk <= Length(LAttrStr)) And (LAttrStr[Lk] > ' ') And (LAttrStr[Lk] <> '/') Do Inc(Lk);
               LAttrVal := Copy(LAttrStr, Li, Lk - Li);
               End;
            LNewEl.SetAttr(LAttrName, LAttrVal);
            End
         Else
            LNewEl.SetAttr(LAttrName, '');
         End;

      If Not LSelfClosing Then
         Begin
         If LCurrent = Nil Then LCurrent := FRoot Else Begin LStack.Push(LCurrent); LCurrent := LNewEl; End;
         End;
      Lp := Lj + 1;
      End;
Finally
   LStack.Free;
   End;
End;

Function TNeoSVG.LoadFromFile(Const aFileName : String) : INeoSVG;
Begin
Try Parse(TFile.ReadAllText(aFileName, TEncoding.UTF8)); Except End;
If Assigned(FOnChanged) Then FOnChanged(Self); Result := Self;
End;

Function TNeoSVG.LoadFromStream(Const aStream : TStream) : INeoSVG;
Var
   LReader : TStreamReader;
Begin
LReader := TStreamReader.Create(aStream, TEncoding.UTF8);
Try Parse(LReader.ReadToEnd); Finally LReader.Free; End;
If Assigned(FOnChanged) Then FOnChanged(Self); Result := Self;
End;

Function TNeoSVG.LoadFromString(Const aXML : String) : INeoSVG;
Begin
Clear;
Try Parse(aXML); Except End;
If Assigned(FOnChanged) Then FOnChanged(Self); Result := Self;
End;

Function TNeoSVG.SaveToString : String;
Begin
If FRoot <> Nil Then Result := FRoot.ToXML Else Result := '';
End;

Function TNeoSVG.SaveToFile(Const aFileName : String) : INeoSVG;
Begin
TFile.WriteAllText(aFileName, SaveToString, TEncoding.UTF8); Result := Self;
End;

Function TNeoSVG.SaveToStream(Const aStream : TStream) : INeoSVG;
Var
   LWriter : TStreamWriter;
Begin
LWriter := TStreamWriter.Create(aStream, TEncoding.UTF8);
Try LWriter.Write(SaveToString); Finally LWriter.Free; End; Result := Self;
End;

Function TNeoSVG.ForElement(Const aID : String) : INeoSVG;
Begin
FCurrentElement := FindByID(aID) As TNeoSVGElement;
Result := Self;
End;

Function TNeoSVG.EndElement : INeoSVG;
Begin
// Pop context if needed, mostly logic is handled by EndGroup/EndAnimate
If (FCurrentElement <> Nil) And (FCurrentElement.Parent <> Nil) Then
   FCurrentElement := FCurrentElement.Parent;
Result := Self;
End;

Function TNeoSVG.Root : INeoSVG;
Begin
FCurrentElement := FRoot;
FCurrentParent  := FRoot;
Result := Self;
End;

Function TNeoSVG.SetViewBox(aX, aY, aW, aH : Single) : INeoSVG;
Begin
FRoot.SetAttr('viewBox', Format('%f %f %f %f', [aX, aY, aW, aH], TFormatSettings.Invariant)); Result := Self;
End;

Function TNeoSVG.SetWidth(Const aValue : Single) : INeoSVG;
Begin
FRoot.SetAttr('width', FloatToStr(aValue, TFormatSettings.Invariant)); Result := Self;
End;

Function TNeoSVG.SetWidth(Const aValue : String) : INeoSVG;
Begin
FRoot.SetAttr('width', aValue); Result := Self;
End;

Function TNeoSVG.SetHeight(Const aValue : Single) : INeoSVG;
Begin
FRoot.SetAttr('height', FloatToStr(aValue, TFormatSettings.Invariant)); Result := Self;
End;

Function TNeoSVG.SetHeight(Const aValue : String) : INeoSVG;
Begin
FRoot.SetAttr('height', aValue); Result := Self;
End;

Function TNeoSVG.SetSize(Const aW, aH : Single) : INeoSVG;
Begin
SetWidth(aW); SetHeight(aH); Result := Self;
End;

Function TNeoSVG.SetPreserveAspectRatio(Const aValue : String) : INeoSVG;
Begin
FRoot.SetAttr('preserveAspectRatio', aValue); Result := Self;
End;

Function TNeoSVG.ModifyAttribute(Const aName, aValue : String) : INeoSVG;
Begin
If FCurrentElement <> Nil Then FCurrentElement.SetAttr(aName, aValue)
Else FRoot.SetAttr(aName, aValue);
Result := Self;
End;

Function TNeoSVG.ModifyFill(Const aColor : TAlphaColor) : INeoSVG;
Begin
Result := ModifyAttribute('fill', AlphaColorToSVGColor(aColor));
End;

Function TNeoSVG.ModifyFill(Const aColorHex : String) : INeoSVG;
Begin
Result := ModifyAttribute('fill', aColorHex);
End;

Function TNeoSVG.ModifyStroke(Const aColor : TAlphaColor) : INeoSVG;
Begin
Result := ModifyAttribute('stroke', AlphaColorToSVGColor(aColor));
End;

Function TNeoSVG.ModifyStroke(Const aColorHex : String) : INeoSVG;
Begin
Result := ModifyAttribute('stroke', aColorHex);
End;

Function TNeoSVG.ModifyThickness(aWidth : Single) : INeoSVG;
Begin
Result := ModifyAttribute('stroke-width', FloatToStr(aWidth, TFormatSettings.Invariant));
End;

Function TNeoSVG.ModifyStrokeWidth(aWidth : Single) : INeoSVG;
Begin
Result := ModifyThickness(aWidth);
End;

Function TNeoSVG.ModifyOpacity(aOpacity : Single) : INeoSVG;
Begin
Result := ModifyAttribute('opacity', FloatToStr(aOpacity, TFormatSettings.Invariant));
End;

Function TNeoSVG.ModifyVisibility(aVisible : Boolean) : INeoSVG;
Begin
If aVisible Then Result := ModifyAttribute('visibility', 'visible')
Else Result := ModifyAttribute('visibility', 'hidden');
End;

Function TNeoSVG.SetAttr(Const aName, aValue : String) : INeoSVG;
Begin
Result := ModifyAttribute(aName, aValue);
End;

Function TNeoSVG.AddRect(aX, aY, aWidth, aHeight : Single; Const aID : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
LFS      := TFormatSettings.Invariant;
LElement := TNeoSVGElement.Create(Self, seRect);
LElement.SetAttr('x',      FloatToStr(aX, LFS));
LElement.SetAttr('y',      FloatToStr(aY, LFS));
LElement.SetAttr('width',  FloatToStr(aWidth, LFS));
LElement.SetAttr('height', FloatToStr(aHeight, LFS));
If aID <> '' Then Begin LElement.SetAttr('id', aID); RegisterID(aID, LElement); End;
AppendShape(LElement);
Result := Self;
End;

Function TNeoSVG.AddCircle(aCx, aCy, aRadius : Single; Const aID : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
LFS      := TFormatSettings.Invariant;
LElement := TNeoSVGElement.Create(Self, seCircle);
LElement.SetAttr('cx', FloatToStr(aCx, LFS));
LElement.SetAttr('cy', FloatToStr(aCy, LFS));
LElement.SetAttr('r',  FloatToStr(aRadius, LFS));
If aID <> '' Then Begin LElement.SetAttr('id', aID); RegisterID(aID, LElement); End;
AppendShape(LElement);
Result := Self;
End;

Function TNeoSVG.AddEllipse(aCx, aCy, aRx, aRy : Single; Const aID : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
LFS      := TFormatSettings.Invariant;
LElement := TNeoSVGElement.Create(Self, seEllipse);
LElement.SetAttr('cx', FloatToStr(aCx, LFS));
LElement.SetAttr('cy', FloatToStr(aCy, LFS));
LElement.SetAttr('rx', FloatToStr(aRx, LFS));
LElement.SetAttr('ry', FloatToStr(aRy, LFS));
If aID <> '' Then Begin LElement.SetAttr('id', aID); RegisterID(aID, LElement); End;
AppendShape(LElement);
Result := Self;
End;

Function TNeoSVG.AddLine(aX1, aY1, aX2, aY2 : Single; Const aID : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
LFS      := TFormatSettings.Invariant;
LElement := TNeoSVGElement.Create(Self, seLine);
LElement.SetAttr('x1',   FloatToStr(aX1, LFS));
LElement.SetAttr('y1',   FloatToStr(aY1, LFS));
LElement.SetAttr('x2',   FloatToStr(aX2, LFS));
LElement.SetAttr('y2',   FloatToStr(aY2, LFS));
LElement.SetAttr('fill', 'none'); // Lines should not have fill
If aID <> '' Then Begin LElement.SetAttr('id', aID); RegisterID(aID, LElement); End;
AppendShape(LElement);
Result := Self;
End;

Function TNeoSVG.AddPath(Const aPathData : String; Const aID : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
Begin
LElement := TNeoSVGElement.Create(Self, sePath);
LElement.SetAttr('d', aPathData);
If aID <> '' Then Begin LElement.SetAttr('id', aID); RegisterID(aID, LElement); End;
AppendShape(LElement);
Result := Self;
End;

Function TNeoSVG.AddText(aX, aY : Single; Const aText, aID : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
LFS              := TFormatSettings.Invariant;
LElement         := TNeoSVGElement.Create(Self, seText);
LElement.SetAttr('x', FloatToStr(aX, LFS));
LElement.SetAttr('y', FloatToStr(aY, LFS));
LElement.Content := aText;
If aID <> '' Then Begin LElement.SetAttr('id', aID); RegisterID(aID, LElement); End;
AppendShape(LElement);
Result := Self;
End;

Function TNeoSVG.AddGroup(Const aID : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
Begin
LElement := TNeoSVGElement.Create(Self, seGroup);
If aID <> '' Then Begin LElement.SetAttr('id', aID); RegisterID(aID, LElement); End;
AppendShape(LElement);
// Group is a container, so we enter it
FCurrentParent := LElement;
Result := Self;
End;

Function TNeoSVG.EndGroup : INeoSVG;
Begin
// Go up one level from current parent
If (FCurrentParent <> Nil) And (FCurrentParent.Parent <> Nil) Then
   Begin
   FCurrentElement := FCurrentParent; // Finish group, reset current element to group itself
   FCurrentParent := FCurrentParent.Parent;
   End;
Result := Self;
End;

Function TNeoSVG.SetFill(Const aColor : TAlphaColor) : INeoSVG;
Begin
Result := ModifyAttribute('fill', AlphaColorToSVGColor(aColor));
End;

Function TNeoSVG.SetFill(Const aColorHex : String) : INeoSVG;
Begin
Result := ModifyAttribute('fill', aColorHex);
End;

Function TNeoSVG.SetFillNone : INeoSVG;
Begin
Result := ModifyAttribute('fill', 'none');
End;

Function TNeoSVG.SetFillGradient(Const aGradientID : String) : INeoSVG;
Begin
Result := ModifyAttribute('fill', 'url(#' + aGradientID + ')');
End;

Function TNeoSVG.SetStroke(Const aColor : TAlphaColor) : INeoSVG;
Begin
Result := ModifyAttribute('stroke', AlphaColorToSVGColor(aColor));
End;

Function TNeoSVG.SetStroke(Const aColorHex : String) : INeoSVG;
Begin
Result := ModifyAttribute('stroke', aColorHex);
End;

Function TNeoSVG.SetStroke(Const aColor : TAlphaColor; aWidth : Single) : INeoSVG;
Begin
ModifyAttribute('stroke', AlphaColorToSVGColor(aColor));
ModifyAttribute('stroke-width', FloatToStr(aWidth, TFormatSettings.Invariant));
Result := Self;
End;

Function TNeoSVG.SetStrokeNone : INeoSVG;
Begin
Result := ModifyAttribute('stroke', 'none');
End;

Function TNeoSVG.SetThickness(aWidth : Single) : INeoSVG;
Begin
Result := ModifyAttribute('stroke-width', FloatToStr(aWidth, TFormatSettings.Invariant));
End;

Function TNeoSVG.SetStrokeWidth(aWidth : Single) : INeoSVG;
Begin
Result := SetThickness(aWidth);
End;

Function TNeoSVG.StrokeDash : TNeoStrokeDashPicker<INeoSVG>;
Begin
Result := TNeoStrokeDashPicker<INeoSVG>.Create(
   Procedure(aDash : TStrokeDash)
   Var
      LDashArray : String;
   Begin
   Case aDash Of
      TStrokeDash.Solid      : LDashArray := '';
      TStrokeDash.Dash       : LDashArray := '6,3';
      TStrokeDash.Dot        : LDashArray := '2,2';
      TStrokeDash.DashDot    : LDashArray := '6,2,2,2';
      TStrokeDash.DashDotDot : LDashArray := '6,2,2,2,2,2';
      Else                     LDashArray := '';
      End;
   If LDashArray <> '' Then
      ModifyAttribute('stroke-dasharray', LDashArray)
   Else
      If FCurrentElement <> Nil Then FCurrentElement.Attributes.Remove('stroke-dasharray');
   End, Self);
End;

Function TNeoSVG.SetStrokeDashArray(Const aDashes : TArray<Single>) : INeoSVG;
Var
   LVal : String;
   Lf   : Single;
Begin
LVal := '';
For Lf In aDashes Do LVal := LVal + FloatToStr(Lf, TFormatSettings.Invariant) + ' ';
Result := ModifyAttribute('stroke-dasharray', LVal.Trim);
End;

Function TNeoSVG.SetStrokeLineCap(Const aValue : String) : INeoSVG;
Begin
Result := ModifyAttribute('stroke-linecap', aValue);
End;

Function TNeoSVG.SetStrokeLineJoin(Const aValue : String) : INeoSVG;
Begin
Result := ModifyAttribute('stroke-linejoin', aValue);
End;

Function TNeoSVG.TextAnchor : TNeoTextAnchorPicker<INeoSVG>;
Begin
Result := TNeoTextAnchorPicker<INeoSVG>.Create(
   Procedure(aAnchor : TNeoTextAnchor)
   Begin
   If FCurrentElement <> Nil Then FCurrentElement.ApplyTextAnchor(aAnchor);
   End, Self);
End;

Function TNeoSVG.DominantBaseline : TNeoDominantBaselinePicker<INeoSVG>;
Begin
Result := TNeoDominantBaselinePicker<INeoSVG>.Create(
   Procedure(aBaseline : TNeoDominantBaseline)
   Begin
   If FCurrentElement <> Nil Then FCurrentElement.ApplyDominantBaseline(aBaseline);
   End, Self);
End;

Function TNeoSVG.SetFontFamily(Const aFont : String) : INeoSVG;
Begin
If FCurrentElement <> Nil Then FCurrentElement.SetFontFamily(aFont);
Result := Self;
End;

Function TNeoSVG.FontWeight : TNeoSVGFontWeightPicker<INeoSVG>;
Begin
Result := TNeoSVGFontWeightPicker<INeoSVG>.Create(
   Procedure(aWeight : TNeoFontWeight)
   Begin
   If FCurrentElement <> Nil Then FCurrentElement.ApplyFontWeight(aWeight);
   End, Self);
End;

Function TNeoSVG.SetFontWeight(Const aWeight : String) : INeoSVG;
Begin
If FCurrentElement <> Nil Then FCurrentElement.SetFontWeight(aWeight);
Result := Self;
End;

Function TNeoSVG.SetFontSize(Const aSize : Single) : INeoSVG;
Begin
If FCurrentElement <> Nil Then FCurrentElement.SetFontSize(aSize);
Result := Self;
End;

Function TNeoSVG.SetFillOpacity(Const aOpacity : Single) : INeoSVG;
Begin
If FCurrentElement <> Nil Then FCurrentElement.SetFillOpacity(aOpacity);
Result := Self;
End;

Function TNeoSVG.SetTransform(Const aTransform : String) : INeoSVG;
Begin
Result := Self;
If FCurrentElement <> Nil Then FCurrentElement.SetTransform(aTransform);
End;

Function TNeoSVG.TextRendering : TNeoTextRenderingPicker<INeoSVG>;
Begin
Result := TNeoTextRenderingPicker<INeoSVG>.Create(
   Procedure(aValue : TNeoTextRendering)
   Begin
   If FCurrentElement <> Nil Then FCurrentElement.ApplyTextRendering(aValue);
   End, Self);
End;

Function TNeoSVG.ShapeRendering : TNeoShapeRenderingPicker<INeoSVG>;
Begin
Result := TNeoShapeRenderingPicker<INeoSVG>.Create(
   Procedure(aValue : TNeoShapeRendering)
   Begin
   If FCurrentElement <> Nil Then FCurrentElement.ApplyShapeRendering(aValue);
   End, Self);
End;

// Gradients
Function TNeoSVG.BeginLinearGradient(Const aID : String; aX1, aY1, aX2, aY2 : Single) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
LFS      := TFormatSettings.Invariant;
LElement := TNeoSVGElement.Create(Self, seLinearGradient);
LElement.SetAttr('id', aID);
LElement.SetAttr('x1', FloatToStr(aX1, LFS)); LElement.SetAttr('y1', FloatToStr(aY1, LFS));
LElement.SetAttr('x2', FloatToStr(aX2, LFS)); LElement.SetAttr('y2', FloatToStr(aY2, LFS));
RegisterID(aID, LElement);
FRoot.Children.Add(LElement); 
FCurrentGradient := LElement;
Result           := Self;
End;

Function TNeoSVG.BeginLinearGradient(Const aID : String; aAngleDegrees : Single) : INeoSVG;
Var
   LRads : Double;
   Lx1, Ly1, Lx2, Ly2 : Single;
Begin
LRads := DegToRad(aAngleDegrees);
Lx1   := 50 - Cos(LRads) * 50;
Ly1   := 50 - Sin(LRads) * 50;
Lx2   := 50 + Cos(LRads) * 50;
Ly2   := 50 + Sin(LRads) * 50;
Result := BeginLinearGradient(aID, Lx1, Ly1, Lx2, Ly2);
// Ensure it uses percentages for angle-based gradient if typical
FCurrentGradient.SetAttr('x1', FloatToStr(Lx1, TFormatSettings.Invariant) + '%');
FCurrentGradient.SetAttr('y1', FloatToStr(Ly1, TFormatSettings.Invariant) + '%');
FCurrentGradient.SetAttr('x2', FloatToStr(Lx2, TFormatSettings.Invariant) + '%');
FCurrentGradient.SetAttr('y2', FloatToStr(Ly2, TFormatSettings.Invariant) + '%');
End;

Function TNeoSVG.BeginRadialGradient(Const aID : String; aCx, aCy, aRadius : Single) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
LFS      := TFormatSettings.Invariant;
LElement := TNeoSVGElement.Create(Self, seRadialGradient);
LElement.SetAttr('id', aID);
LElement.SetAttr('cx', FloatToStr(aCx,     LFS));
LElement.SetAttr('cy', FloatToStr(aCy,     LFS));
LElement.SetAttr('r',  FloatToStr(aRadius, LFS));
RegisterID(aID, LElement);
FRoot.Children.Add(LElement);
FCurrentGradient := LElement;
Result           := Self;
End;

Function TNeoSVG.BeginRadialGradient(Const aID : String; aCx, aCy, aRadius, aFx, aFy : Single) : INeoSVG;
Var
   LFS : TFormatSettings;
Begin
LFS    := TFormatSettings.Invariant;
Result := BeginRadialGradient(aID, aCx, aCy, aRadius);
If FCurrentGradient <> Nil Then
   Begin
   FCurrentGradient.SetAttr('fx', FloatToStr(aFx, LFS));
   FCurrentGradient.SetAttr('fy', FloatToStr(aFy, LFS));
   End;
End;

Function TNeoSVG.AddGradientStop(aOffset : Single; Const aColor : TAlphaColor; aOpacity : Single) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
If FCurrentGradient <> Nil Then
   Begin
   LFS      := TFormatSettings.Invariant;
   LElement := TNeoSVGElement.Create(Self, seStop);
   LElement.SetAttr('offset',       FloatToStr(aOffset * 100, LFS) + '%');
   LElement.SetAttr('stop-color',   AlphaColorToSVGColor(aColor));
   LElement.SetAttr('stop-opacity', FloatToStr(aOpacity, LFS));
   LElement.Parent := FCurrentGradient;
   FCurrentGradient.Children.Add(LElement);
   End;
Result := Self;
End;

Function TNeoSVG.AddGradientStop(aOffset : Single; Const aColorHex : String; aOpacity : Single) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
If FCurrentGradient <> Nil Then
   Begin
   LFS      := TFormatSettings.Invariant;
   LElement := TNeoSVGElement.Create(Self, seStop);
   LElement.SetAttr('offset',       FloatToStr(aOffset * 100, LFS) + '%');
   LElement.SetAttr('stop-color',   aColorHex);
   LElement.SetAttr('stop-opacity', FloatToStr(aOpacity, LFS));
   LElement.Parent := FCurrentGradient;
   FCurrentGradient.Children.Add(LElement);
   End;
Result := Self;
End;

Function TNeoSVG.EndGradient : INeoSVG;
Begin
FCurrentGradient := Nil;
Result := Self;
End;

// Filters
Function TNeoSVG.BeginFilter(Const aID : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
Begin
LElement := TNeoSVGElement.Create(Self, seFilter);
LElement.SetAttr('id', aID);
RegisterID(aID, LElement);
FRoot.Children.Add(LElement);
FCurrentFilter := LElement;
Result := Self;
End;

Function TNeoSVG.AddFeGaussianBlur(aStdDeviation : Single; Const aIn, aResult : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
If FCurrentFilter <> Nil Then
   Begin
   LFS      := TFormatSettings.Invariant;
   LElement := TNeoSVGElement.Create(Self, seFeGaussianBlur);
   LElement.SetAttr('stdDeviation', FloatToStr(aStdDeviation, LFS));
   If aIn     <> '' Then LElement.SetAttr('in',     aIn);
   If aResult <> '' Then LElement.SetAttr('result', aResult);
   LElement.Parent := FCurrentFilter;
   FCurrentFilter.Children.Add(LElement);
   End;
Result := Self;
End;

Function TNeoSVG.AddFeDropShadow(aDx, aDy, aBlur : Single; Const aColor : TAlphaColor) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
If FCurrentFilter <> Nil Then
   Begin
   LFS      := TFormatSettings.Invariant;
   LElement := TNeoSVGElement.Create(Self, seFeDropShadow);
   LElement.SetAttr('dx',           FloatToStr(aDx,   LFS));
   LElement.SetAttr('dy',           FloatToStr(aDy,   LFS));
   LElement.SetAttr('stdDeviation', FloatToStr(aBlur, LFS));
   LElement.SetAttr('flood-color',  AlphaColorToSVGColor(aColor));
   LElement.Parent := FCurrentFilter;
   FCurrentFilter.Children.Add(LElement);
   End;
Result := Self;
End;

Function TNeoSVG.AddFeOffset(aDx, aDy : Single; Const aIn, aResult : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
   LFS      : TFormatSettings;
Begin
If FCurrentFilter <> Nil Then
   Begin
   LFS      := TFormatSettings.Invariant;
   LElement := TNeoSVGElement.Create(Self, seFeOffset);
   LElement.SetAttr('dx', FloatToStr(aDx, LFS));
   LElement.SetAttr('dy', FloatToStr(aDy, LFS));
   If aIn     <> '' Then LElement.SetAttr('in',     aIn);
   If aResult <> '' Then LElement.SetAttr('result', aResult);
   LElement.Parent := FCurrentFilter;
   FCurrentFilter.Children.Add(LElement);
   End;
Result := Self;
End;

Function TNeoSVG.AddFeBlend(Const aMode, aIn1, aIn2, aResult : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
Begin
If FCurrentFilter <> Nil Then
   Begin
   LElement := TNeoSVGElement.Create(Self, seFeBlend);
   LElement.SetAttr('mode', aMode);
   LElement.SetAttr('in',   aIn1);
   LElement.SetAttr('in2',  aIn2);
   If aResult <> '' Then LElement.SetAttr('result', aResult);
   LElement.Parent := FCurrentFilter;
   FCurrentFilter.Children.Add(LElement);
   End;
Result := Self;
End;

Function TNeoSVG.AddFeColorMatrix(Const aType, aValues, aIn : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
Begin
If FCurrentFilter <> Nil Then
   Begin
   LElement := TNeoSVGElement.Create(Self, seFeColorMatrix);
   LElement.SetAttr('type', aType);
   If aValues <> '' Then LElement.SetAttr('values', aValues);
   If aIn     <> '' Then LElement.SetAttr('in',     aIn);
   LElement.Parent := FCurrentFilter;
   FCurrentFilter.Children.Add(LElement);
   End;
Result := Self;
End;

Function TNeoSVG.EndFilter : INeoSVG;
Begin
FCurrentFilter := Nil;
Result := Self;
End;

// Animation
Function TNeoSVG.BeginAnimate(Const aAttributeName : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
Begin
LElement := TNeoSVGElement.Create(Self, seAnimate);
LElement.SetAttr('attributeName', aAttributeName);
AppendAnimation(LElement);
Result := Self;
End;

Function TNeoSVG.BeginAnimateTransform(Const aType : String) : INeoSVG;
Var
   LElement : TNeoSVGElement;
Begin
LElement := TNeoSVGElement.Create(Self, seAnimateTransform);
LElement.SetAttr('attributeName', 'transform');
LElement.SetAttr('type', aType);
AppendAnimation(LElement);
Result := Self;
End;

Function TNeoSVG.SetAnimateValues(Const aValues : String) : INeoSVG;
Begin
Result := ModifyAttribute('values', aValues);
End;

Function TNeoSVG.SetAnimateFromTo(Const aFrom, aTo : String) : INeoSVG;
Begin
ModifyAttribute('from', aFrom);
Result := ModifyAttribute('to', aTo);
End;

Function TNeoSVG.SetAnimateDuration(Const aDuration : String) : INeoSVG;
Begin
Result := ModifyAttribute('dur', aDuration);
End;

Function TNeoSVG.SetAnimateRepeatCount(Const aCount : String) : INeoSVG;
Begin
Result := ModifyAttribute('repeatCount', aCount);
End;

Function TNeoSVG.EndAnimate : INeoSVG;
Begin
// Pop context if needed, mostly logic is handled by EndGroup/EndAnimate
If (FCurrentElement <> Nil) And (FCurrentElement.Parent <> Nil) Then
   Begin
   // If current element is animation
   If (FCurrentElement.ElementType = seAnimate) Or (FCurrentElement.ElementType = seAnimateTransform) Then
      FCurrentElement := FCurrentElement.Parent;
   End;
Result := Self;
End;

Function TNeoSVG.EndAnimateTransform : INeoSVG;
Begin
Result := EndAnimate;
End;

Function TNeoSVG.SetAnimateBegin(Const aBegin : String) : INeoSVG;
Begin
Result := ModifyAttribute('begin', aBegin);
End;

Function TNeoSVG.SetAnimateCalcMode(Const aMode : String) : INeoSVG;
Begin
Result := ModifyAttribute('calcMode', aMode);
End;

Function TNeoSVG.SetAnimateKeyTimes(Const aTimes : String) : INeoSVG;
Begin
Result := ModifyAttribute('keyTimes', aTimes);
End;

Function TNeoSVG.SetAnimateKeySplines(Const aSplines : String) : INeoSVG;
Begin
Result := ModifyAttribute('keySplines', aSplines);
End;

Function TNeoSVG.SetAnimateFill(Const aFill : String) : INeoSVG;
Begin
Result := ModifyAttribute('fill', aFill);
End;

End.
