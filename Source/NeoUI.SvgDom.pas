unit NeoUI.SvgDom;

{ *******************************************************************************
  ISFramework - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  
  Adaptado para NeoFMX / Skia Integration
******************************************************************************* }

interface

uses
   System.SysUtils,
   System.Classes,
   System.Generics.Collections,
   System.Math,
   System.UITypes,
   System.Math.Vectors,
   System.StrUtils,
   System.Types,
   System.Diagnostics,
   System.Threading,
   System.Skia,
   FMX.Graphics,
   FMX.Skia,
   FMX.Types,
   NeoUI.Ani,
   NeoUI.Interfaces,
   NeoUI.VSync;

type
   TNeoSvgDom = Class;

   TNeoSVGRepeat = Record
      Value : String;
      Class Function Indefinite                   : TNeoSVGRepeat; Static;
      Class Function Once                         : TNeoSVGRepeat; Static;
      Class Function Count(Const aCount : Single) : TNeoSVGRepeat; Static;
   End;

   TSVGAnimation = Class
      Protected
         FOwner              : TNeoSvgDom;
         FTarget             : ISkSVGNode;
         FTargetID           : String;
         FRunning            : Boolean;
         FIsColorAttribute   : Boolean;
         FIndestruction      : Boolean;
         FCurrentTime        : Double;
         FDuration           : Double;
         FDelay              : Double;
         FAttribute          : String;
         FRepeatCount        : Single;
         FFillMode           : String;
         FValues             : TArray<String>;
         FKeyTimes           : TArray<Single>;
         FRepeats            : Integer;
         FInterpolation      : TNeoInterpolationType;
         FCalcMode           : String;
         FKeySplines         : TArray<String>;
         FFromStr            : String;
         FToStr              : String;
         FLastValue          : String;
         FCalculatedValue    : String;
         FBakedFrames        : TArray<String>;
         FCachedValuesF      : TArray<Single>;
         FCachedValuesC      : TArray<TAlphaColor>;
         FCachedKeyTimes     : TArray<Single>;
         FCachedLastNormTime : Single;

         Function  GetNormalizedTime : Single;
         Procedure ResolveTarget;
         Procedure UpdateTargetAttribute(Const aName, aValue : String);
         Procedure UpdateTimes(aGlobalTime : Double);
      Public
         Constructor Create(aOwner : TNeoSvgDom; Const aTargetID : String); Virtual;
         Destructor Destroy; Override;
         Procedure Prepare; Virtual;
         Procedure Bake(Const aFPS : Integer; Const aDuration : Double); Virtual;
         Procedure Process(aGlobalTime : Double); Virtual;
         Procedure Calculate(aGlobalTime : Double); Virtual;
         Procedure Apply; Virtual;
         Procedure Reset;

         Function  GetBakedValue(aFrameIndex : Integer) : String;

         Property AttributeName : String         Read FAttribute   Write FAttribute;
         Property FromValue     : String         Read FFromStr     Write FFromStr;
         Property ToValue       : String         Read FToStr       Write FToStr;
         Property Duration      : Double         Read FDuration    Write FDuration;
         Property Delay         : Double         Read FDelay       Write FDelay;
         Property RepeatCount   : Single         Read FRepeatCount Write FRepeatCount;
         Property FillMode      : String         Read FFillMode    Write FFillMode;
         Property Values        : TArray<String> Read FValues      Write FValues;
         Property KeyTimes      : TArray<Single> Read FKeyTimes    Write FKeyTimes;
         Property CalcMode      : String         Read FCalcMode    Write FCalcMode;
         Property KeySplines    : TArray<String> Read FKeySplines  Write FKeySplines;
      End;

   TSVGAnimate = Class(TSVGAnimation)
      Private
         FCachedDashParts   : TArray<TArray<String>>;
         FCachedResultParts : TArray<String>;
      Public
         Procedure Prepare; Override;
         Procedure Calculate(aGlobalTime : Double); Override;
      End;

   TSVGSet = Class(TSVGAnimation)
      Public
         Procedure Calculate(aGlobalTime : Double); Override;
      End;

   TSVGAnimateTransform = Class(TSVGAnimation)
      Private
         FType          : String;
         FCachedStartF  : TArray<Single>;
         FCachedEndF    : TArray<Single>;
         FCachedValuesM : TArray<TArray<Single>>;
      Public
         Procedure Prepare; Override;
         Procedure Calculate(aGlobalTime : Double); Override;
         Property TransformType : String Read FType Write FType;
      End;

   TSVGAnimateMotion = Class(TSVGAnimation)
      Private
         FPath          : String;
         FBaseTransform : String;
         FSkPath        : ISkPath;
         FPathMeasure   : ISkPathMeasure;
         FCachedLen     : Single;
      Public
         Procedure Prepare; Override;
         Procedure Calculate(aGlobalTime : Double); Override;
         Property Path : String Read FPath Write FPath;
      End;

   TNeoSvgDom = Class(TObject, INeoVSync)
      Private
         FDom           : ISkSVGDOM;
         FAnimations    : TObjectList<TSVGAnimation>;
         FGlobalTime    : Double;
         FIsAnimating      : Boolean;
         FAnimateRequested : Boolean;
         FDuration      : Double;
         FTimer         : TTimer;
         FStopwatch     : TStopwatch;
         FOnChanged     : TNotifyEvent;
         FOnCycleEnd    : TNotifyEvent;
         FClockBase     : Double;
         FFps           : Integer;
         FBaked         : Boolean;
         FIsBaking      : Boolean;
         FBakeCompleted : Boolean;
         FBakeTask      : ITask;
         FXML           : String;
         FMinTime       : Double;
         FMaxTime       : Double;
         FLoop          : Boolean;
         FReverse       : Boolean;
         FReportedCycles: Integer;
         FBakeGeneration: Integer;

         { IInterface }
         Function QueryInterface(Const IID : TGUID; Out Obj) : HResult; Stdcall;
         Function _AddRef  : Integer; Stdcall;
         Function _Release : Integer; Stdcall;

         { INeoVSync }
         Procedure VSync(Const aTime, aDeltaTime : Double);

         Procedure FinishBake;
         Procedure FailBake;
         Procedure CancelBake;
         Procedure TimerExecute(Sender : TObject);
         Procedure DisplayLinkUpdated(Const aTime, aDeltaTime : Double);
         Procedure ProcessXML(Var aXML : String);
         Function  CleanXML(Const aXML : String) : String;
         Procedure ParseAnimations(Const aXML : String; Const aList : TObjectList<TSVGAnimation> = Nil);

      Public
         Constructor Create;
         Destructor  Destroy; Override;

         Procedure LoadFromString(Const aString : String);
         Procedure LoadFromFile(Const aFileName : String);
         Procedure LoadFromStream(Const aStream : TStream);
         Procedure Render(Const aCanvas : ISkCanvas);
         
         Procedure StartAnimation;
         Procedure StopAnimation;
         
         Procedure RunAnimation(Const aTargetID, aAttribute, aFromValue, aToValue : String; Const aDuration : Double; Const aAutoStart : Boolean);
         Procedure AddAnimation(aAnim : TSVGAnimation);
         
         Function  FindNodeById(Const aId : String)           : ISkSVGNode;
         Function  SetPlayFrom (Const aMilliseconds : Single) : TNeoSvgDom;
         Function  SetPlayTo   (Const aMilliseconds : Single) : TNeoSvgDom;
         Function  SetLoop     (Const aValue : Boolean)       : TNeoSvgDom;
         Function  SetReverse  (Const aValue : Boolean)       : TNeoSvgDom;

         Property Dom          : ISkSVGDOM                  Read FDom;
         Property XML          : String                     Read FXML;
         Property IsAnimating  : Boolean                    Read FIsAnimating;
         Property OnChanged    : TNotifyEvent               Read FOnChanged Write FOnChanged;
         Property OnCycleEnd   : TNotifyEvent               Read FOnCycleEnd Write FOnCycleEnd;
         Property Animations   : TObjectList<TSVGAnimation> Read FAnimations;
         Property GlobalTime   : Double                     Read FGlobalTime;
         Property Fps          : Integer                    Read FFps       Write FFps;
      End;

Function AlphaColorToSVGColor(Const aSVGColor : TAlphaColor)                    : String;
Function SVGFloat            (Const aValue : String)                            : Single;
Function ParseSVGColor       (Const aSVGColor : String)                         : TAlphaColor;
Function InterpolateSingle   (Const aStart, aStop, aT : Single)                 : Single;
Function InterpolateColor    (Const aStart, aStop : TAlphaColor; Const aT : Single) : TAlphaColor;

implementation

uses
   System.IOUtils,
   System.UIConsts,
   NeoUI.Shapes.Math;

Function SolveCubicBezier(at, ax1, ay1, ax2, ay2 : Single) : Single; Forward;

Function AlphaColorToSVGColor(Const aSVGColor : TAlphaColor) : String;
Begin
If aSVGColor = TAlphaColors.Null Then Exit('none');
Result := '#' + IntToHex(TAlphaColorRec(aSVGColor).R, 2) +
          IntToHex(TAlphaColorRec(aSVGColor).G, 2) +
          IntToHex(TAlphaColorRec(aSVGColor).B, 2);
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
If TryStrToFloat(aValue, Result, LFS) Then Exit;

LValue := aValue.Trim.Replace(',', '.', [rfReplaceAll]);

Li := 1;
While (Li <= Length(LValue)) And (CharInSet(LValue[Li], ['0'..'9', '.', '-', '+', 'e', 'E'])) Do Inc(Li);

If Li > Length(LValue) Then
   Begin
   Result := StrToFloatDef(LValue, 0, LFS);
   Exit;
   End;

LNumeric := StrToFloatDef(Copy(LValue, 1, Li - 1), 0, LFS);
LUnit    := Copy(LValue, Li, MaxInt).Trim.ToLower;

Case IndexStr(Lunit, ['', 'px', '%', 'em', 'ex', 'pt', 'pc', 'cm', 'mm', 'in', 'q']) Of
   0, 1 : Result := LNumeric;
   2    : Result := LNumeric;
   3    : Result := LNumeric * 16;
   4    : Result := LNumeric * 8;
   5    : Result := LNumeric * 1.333333;
   6    : Result := LNumeric * 16;
   7    : Result := LNumeric * 37.795276;
   8    : Result := LNumeric * 3.7795276;
   9    : Result := LNumeric * 96;
   10   : Result := LNumeric * 0.944882;
Else
   Result := LNumeric;
   End;
End;

Function ParseSVGColor(Const aSVGColor : String) : TAlphaColor;
Var
   LS, LColorStr : String;
Begin
LS := aSVGColor.Trim;
If (LS = '') Or SameText(LS, 'none') Or SameText(LS, 'null') Then Exit(TAlphaColors.Null);

If LS.StartsWith('#') Then
   Begin
   LS := LS.Substring(1);
   If LS.Length = 3 Then
      LColorStr := LS.Chars[0] + LS.Chars[0] + LS.Chars[1] + LS.Chars[1] + LS.Chars[2] + LS.Chars[2]
   Else
   If LS.Length = 4 Then
      LColorStr := LS.Chars[0] + LS.Chars[0] + LS.Chars[1] + LS.Chars[1] + LS.Chars[2] + LS.Chars[2] + LS.Chars[3] + LS.Chars[3]
   Else
      LColorStr := LS;

   If LColorStr.Length = 6 Then
      Result := StringToAlphaColor('$FF' + LColorStr)
   Else
      Result := StringToAlphaColor('$' + LColorStr);
   End
Else
If LS.ToLower.StartsWith('rgb') Then
   Begin
   Result := StringToAlphaColor(LS);
   End
Else
   Result := StringToAlphaColor(LS);

If (TAlphaColorRec(Result).A = 0) And (Not SameText(LS, 'transparent')) Then
   TAlphaColorRec(Result).A := $FF;
End;

Function InterpolateSingle(Const aStart, aStop, aT : Single) : Single;
Begin
Result := aStart + (aStop - aStart) * aT;
End;

Function InterpolateColor(Const aStart, aStop : TAlphaColor; Const aT : Single) : TAlphaColor;
Var
   LC1, LC2 : TAlphaColorRec;
   LRec     : TAlphaColorRec;
Begin
LC1    := TAlphaColorRec(aStart);
LC2    := TAlphaColorRec(aStop);
LRec.R := Round(LC1.R + (LC2.R - LC1.R) * aT);
LRec.G := Round(LC1.G + (LC2.G - LC1.G) * aT);
LRec.B := Round(LC1.B + (LC2.B - LC1.B) * aT);
LRec.A := Round(LC1.A + (LC2.A - LC1.A) * aT);
Result := LRec.Color;
End;

{ TSVGAnimation }

Constructor TSVGAnimation.Create(aOwner : TNeoSvgDom; Const aTargetID : String);
Begin
FOwner         := aOwner;
FTargetID      := aTargetID;
FRunning       := False;
FCurrentTime   := 0;
FDuration      := 0;
FDelay         := 0;
FRepeatCount   := 1;
FRepeats       := 0;
FIndestruction := False;
FInterpolation := TNeoInterpolationType.Linear;
End;

destructor TSVGAnimation.Destroy;
begin
FIndestruction := True;
inherited;
end;

Procedure TSVGAnimation.ResolveTarget;
Begin
If (FTarget = Nil) Then
   Begin
   FTarget := FOwner.FindNodeById(FTargetID);
   End;
End;

Procedure TSVGAnimation.Prepare;
Begin
If FTarget = Nil Then ResolveTarget;
FIsColorAttribute := (AttributeName.ToLower.Contains('color')) Or (AttributeName.ToLower = 'fill') Or (AttributeName.ToLower = 'stroke');
End;

Procedure TSVGAnimation.UpdateTargetAttribute(Const aName, aValue : String);
Begin
FCalculatedValue := aValue;
End;

Procedure TSVGAnimation.Apply;
Begin
If FTarget = Nil Then Exit;
If FCalculatedValue <> FLastValue Then
   Begin
   FLastValue := FCalculatedValue;
   FTarget.TrySetAttribute(AttributeName, FCalculatedValue);
   End;
End;

Procedure TSVGAnimation.Calculate(aGlobalTime : Double);
Begin
{ Interface }
End;

Procedure TSVGAnimation.Bake(Const aFPS : Integer; Const aDuration : Double);
Var
   Li, LTotalFrames : Integer;
   LTime  : Double;
   LStep  : Double;
   LOrigD : Double;
   LGen   : Integer;
Begin
If (aDuration <= 0) Or (FOwner = Nil) Then Exit;
LGen         := FOwner.FBakeGeneration;
LStep        := 1 / aFPS;
LTotalFrames := Ceil(aDuration * aFPS) + 1;
SetLength(FBakedFrames, LTotalFrames);
LOrigD := FDelay;
FDelay := 0;
Try
   For Li := 0 To LTotalFrames - 1 Do
      Begin
      If FIndestruction Or (FOwner.FBakeGeneration <> LGen) Then Exit;
      LTime := Li * LStep;
      Calculate(LTime);
      If Li < Length(FBakedFrames) Then
         FBakedFrames[Li] := FCalculatedValue;
      End;
Finally
   If Not FIndestruction Then FDelay := LOrigD;
   End;
End;

Function TSVGAnimation.GetBakedValue(aFrameIndex : Integer) : String;
Begin
If (aFrameIndex >= 0) And (aFrameIndex < Length(FBakedFrames)) Then Result := FBakedFrames[aFrameIndex]
Else If Length(FBakedFrames) > 0 Then Result := FBakedFrames[High(FBakedFrames)]
Else Result := '';
End;

Procedure TSVGAnimation.Process(aGlobalTime : Double);
Var
   LFrame : Integer;
Begin
If Length(FBakedFrames) > 0 Then
   Begin
   UpdateTimes(aGlobalTime);
   If FCurrentTime < 0 Then Exit;
   LFrame := Round(FCurrentTime * FOwner.Fps);
   UpdateTargetAttribute(AttributeName, GetBakedValue(LFrame));
   Apply;
   End
Else
   Begin
   Calculate(aGlobalTime);
   Apply;
   End;
End;

Procedure TSVGAnimation.Reset;
Begin
FRepeats := 0;
ResolveTarget;
End;

Function TSVGAnimation.GetNormalizedTime : Single;
Begin
Result := 0;
If FDuration > 0 Then
   Begin
   // Utilizando as funções de interpolação do NeoFMX (NeoUI.Shapes.Math)
   Case FInterpolation Of
      TNeoInterpolationType.Linear      : Result := InterpolateLinear (FCurrentTime, 0, 1, FDuration);
      TNeoInterpolationType.Quadratic   : Result := InterpolateQuad   (FCurrentTime, 0, 1, FDuration, TNeoAnimationType.In);
      TNeoInterpolationType.Cubic       : Result := InterpolateCubic  (FCurrentTime, 0, 1, FDuration, TNeoAnimationType.In);
      TNeoInterpolationType.Quartic     : Result := InterpolateQuart  (FCurrentTime, 0, 1, FDuration, TNeoAnimationType.In);
      TNeoInterpolationType.Quintic     : Result := InterpolateQuint  (FCurrentTime, 0, 1, FDuration, TNeoAnimationType.In);
      TNeoInterpolationType.Sinusoidal  : Result := InterpolateSine   (FCurrentTime, 0, 1, FDuration, TNeoAnimationType.In);
      TNeoInterpolationType.Exponential : Result := InterpolateExpo   (FCurrentTime, 0, 1, FDuration, TNeoAnimationType.In);
      TNeoInterpolationType.Circular    : Result := InterpolateCirc   (FCurrentTime, 0, 1, FDuration, TNeoAnimationType.In);
      TNeoInterpolationType.Elastic     : Result := InterpolateElastic(FCurrentTime, 0, 1, FDuration, 0, 0, TNeoAnimationType.In);
      TNeoInterpolationType.Back        : Result := InterpolateBack   (FCurrentTime, 0, 1, FDuration, 0, TNeoAnimationType.In);
      TNeoInterpolationType.Bounce      : Result := InterpolateBounce (FCurrentTime, 0, 1, FDuration, TNeoAnimationType.In);
      End;
   End;
End;

Procedure TSVGAnimation.UpdateTimes(aGlobalTime : Double);
Var
   LLocalTime : Double;
Begin
If FTarget = Nil Then ResolveTarget;
If FTarget = Nil Then Exit;

LLocalTime := aGlobalTime - FDelay;

If LLocalTime < 0 Then
   Begin
   FCurrentTime := -1;
   Exit;
   End;

If FDuration > 0 Then
   Begin
   FRepeats     := Floor(LLocalTime / FDuration);
   FCurrentTime := LLocalTime - (FRepeats * FDuration);

   If FCurrentTime > FDuration Then FCurrentTime := FDuration;
   If FCurrentTime < 0 Then FCurrentTime := 0;

   If (FRepeatCount > 0) And (FRepeats >= FRepeatCount) Then
      Begin
      FCurrentTime := FDuration;
      If FFillMode <> 'freeze' Then FCurrentTime := -1;
      End;
   End
Else
   FCurrentTime := 0;
End;

{ TSVGAnimate }

Procedure TSVGAnimate.Prepare;
Var
   Li : Integer;
Begin
Inherited;
If Length(FValues) > 0 Then
   Begin
   If FIsColorAttribute Then
      Begin
      SetLength(FCachedValuesC, Length(FValues));
      For Li := 0 To High(FValues) Do FCachedValuesC[Li] := ParseSVGColor(FValues[Li]);
      End
   Else
      Begin
      If AttributeName = 'stroke-dasharray' Then
         Begin
         SetLength(FCachedDashParts, Length(FValues));
         For Li := 0 To High(FValues) Do FCachedDashParts[Li] := FValues[Li].Split([' ', ','], TStringSplitOptions.ExcludeEmpty);
         Exit;
         End;

      SetLength(FCachedValuesF, Length(FValues));
      For Li := 0 To High(FValues) Do FCachedValuesF[Li] := SVGFloat(FValues[Li]);
      End;
   End
Else
   Begin
   If FIsColorAttribute Then
      Begin
      SetLength(FCachedValuesC, 2);
      FCachedValuesC[0] := ParseSVGColor(FromValue);
      FCachedValuesC[1] := ParseSVGColor(ToValue);
      End
   Else
      Begin
      SetLength(FCachedValuesF, 2);
      FCachedValuesF[0] := SVGFloat(FromValue);
      FCachedValuesF[1] := SVGFloat(ToValue);
      End;
   End;
End;

Procedure TSVGAnimate.Calculate(aGlobalTime : Double);
Var
   LVal                    : Single;
   LNormTime               : Single;
   Li                      : Integer;
   LSegmentTime            : Single;
   LSegmentStart           : Single;
   LStartParts, LEndParts  : TArray<String>;
   LMaxParts, Lj           : Integer;
   LStartVal, LEndVal      : Single;

   Function SplineTime(aTime : Single; aIndex : Integer) : Single;
   Var
      LSP : TArray<String>;
   Begin
   Result := aTime;
   If (FCalcMode = 'spline') And (aIndex >= 0) And (aIndex < Length(FKeySplines)) Then
      Begin
      LSP := FKeySplines[aIndex].Split([' ', ','], TStringSplitOptions.ExcludeEmpty);
      If Length(LSP) = 4 Then
         Result := SolveCubicBezier(aTime, SVGFloat(LSP[0]), SVGFloat(LSP[1]), SVGFloat(LSP[2]), SVGFloat(LSP[3]));
      End;
   End;

Begin
UpdateTimes(aGlobalTime);
If FCurrentTime < 0 Then Exit;

LNormTime := GetNormalizedTime;
If Abs(LNormTime - FCachedLastNormTime) < 0.001 Then Exit;
FCachedLastNormTime := LNormTime;

If (Not FIsColorAttribute) And (AttributeName = 'stroke-dasharray') And (Length(FValues) > 0) Then
   Begin
   If Length(FKeyTimes) = Length(FValues) Then
      Begin
      For Li := 0 To High(FKeyTimes) - 1 Do
         Begin
         If (LNormTime >= FKeyTimes[Li]) And (LNormTime <= FKeyTimes[Li + 1]) Then
            Begin
            LSegmentTime := SplineTime((LNormTime - FKeyTimes[Li]) / (FKeyTimes[Li + 1] - FKeyTimes[Li]), Li);
            LStartParts := FCachedDashParts[Li];
            LEndParts := FCachedDashParts[Li + 1];
            LMaxParts := Max(Length(LStartParts), Length(LEndParts));
            If Length(FCachedResultParts) <> LMaxParts Then SetLength(FCachedResultParts, LMaxParts);
            For Lj := 0 To LMaxParts - 1 Do
               Begin
               LStartVal := 0.0; LEndVal := 0.0;
               If Lj < Length(LStartParts) Then LStartVal := SVGFloat(LStartParts[Lj]);
               If Lj < Length(LEndParts) Then LEndVal := SVGFloat(LEndParts[Lj]);
               FCachedResultParts[Lj] := FloatToStr(InterpolateSingle(LStartVal, LEndVal, LSegmentTime), TFormatSettings.Invariant);
               End;
            UpdateTargetAttribute(AttributeName, String.Join(' ', FCachedResultParts));
            Exit;
            End;
         End;
      End;
   Exit;
   End;

If Length(FValues) > 0 Then
   Begin
   If Length(FKeyTimes) = Length(FValues) Then
      Begin
      For Li := 0 To High(FKeyTimes) - 1 Do
         Begin
         If (LNormTime >= FKeyTimes[Li]) And (LNormTime <= FKeyTimes[Li + 1]) Then
            Begin
            LSegmentTime := SplineTime((LNormTime - FKeyTimes[Li]) / (FKeyTimes[Li + 1] - FKeyTimes[Li]), Li);
            If FIsColorAttribute Then UpdateTargetAttribute(AttributeName, AlphaColorToSVGColor(InterpolateColor(FCachedValuesC[Li], FCachedValuesC[Li+1], LSegmentTime)))
            Else
               Begin
               LVal := InterpolateSingle(FCachedValuesF[Li], FCachedValuesF[Li+1], LSegmentTime);
               If FValues[Li].Contains('%') Then UpdateTargetAttribute(AttributeName, FloatToStr(LVal, TFormatSettings.Invariant) + '%')
               Else UpdateTargetAttribute(AttributeName, FloatToStr(LVal, TFormatSettings.Invariant));
               End;
            Exit;
            End;
         End;
      End
   Else
      Begin
      If Length(FValues) < 2 Then Exit;  // Protege contra valores únicos (Li ficaria -1)
      LSegmentStart := LNormTime * (Length(FValues) - 1);
      Li := Floor(LSegmentStart);
      If Li >= High(FValues) Then Li := High(FValues) - 1;
      If Li < 0 Then Li := 0;
      LSegmentTime := SplineTime(Frac(LSegmentStart), Li);
      If FIsColorAttribute Then UpdateTargetAttribute(AttributeName, AlphaColorToSVGColor(InterpolateColor(FCachedValuesC[Li], FCachedValuesC[Min(Li+1, High(FCachedValuesC))], LSegmentTime)))
      Else
         Begin
         LVal := InterpolateSingle(FCachedValuesF[Li], FCachedValuesF[Min(Li+1, High(FCachedValuesF))], LSegmentTime);
         If FValues[Li].Contains('%') Then UpdateTargetAttribute(AttributeName, FloatToStr(LVal, TFormatSettings.Invariant) + '%')
         Else UpdateTargetAttribute(AttributeName, FloatToStr(LVal, TFormatSettings.Invariant));
         End;
      End;
   End
Else
   Begin
   If FIsColorAttribute Then UpdateTargetAttribute(AttributeName, AlphaColorToSVGColor(InterpolateColor(FCachedValuesC[0], FCachedValuesC[1], LNormTime)))
   Else
      Begin
      LVal := InterpolateSingle(FCachedValuesF[0], FCachedValuesF[1], LNormTime);
      If FromValue.Contains('%') Then UpdateTargetAttribute(AttributeName, FloatToStr(LVal, TFormatSettings.Invariant) + '%')
      Else UpdateTargetAttribute(AttributeName, FloatToStr(LVal, TFormatSettings.Invariant));
      End;
   End;
End;

{ TSVGSet }

Procedure TSVGSet.Calculate(aGlobalTime : Double);
Begin
UpdateTimes(aGlobalTime);
If FCurrentTime >= 0 Then UpdateTargetAttribute(AttributeName, ToValue);
End;

{ TSVGAnimateTransform }

// Bezier Solver for SVG KeySplines
Function SampleCurveX(at, ap1x, ap2x : Single) : Single;
Begin
Result := (3 * ap1x - 3 * ap2x + 1) * at * at * at + (3 * ap2x - 6 * ap1x) * at * at + 3 * ap1x * at;
End;

Function SampleCurveY(at, ap1y, ap2y : Single) : Single;
Begin
Result := (3 * ap1y - 3 * ap2y + 1) * at * at * at + (3 * ap2y - 6 * ap1y) * at * at + 3 * ap1y * at;
End;

Function SampleCurveDerivativeX(at, ap1x, ap2x : Single) : Single;
Begin
Result := (3 * (3 * ap1x - 3 * ap2x + 1) * at * at) + (2 * (3 * ap2x - 6 * ap1x) * at) + (3 * ap1x);
End;

Function SolveCurveX(ax, ap1x, ap2x, aepsilon : Single) : Single;
Var
   Lt2, Lx2, Ld2 : Single;
   Li            : Integer;
Begin
Lt2 := ax;
For Li := 0 To 7 Do
   Begin
   Lx2 := SampleCurveX(Lt2, ap1x, ap2x) - ax;
   If Abs(Lx2) < aepsilon Then Exit(Lt2);
   Ld2 := SampleCurveDerivativeX(Lt2, ap1x, ap2x);
   If Abs(Ld2) < 1e-6 Then Break;
   Lt2 := Lt2 - Lx2 / Ld2;
   End;
Result := Lt2;
End;

Function SolveCubicBezier(at, ax1, ay1, ax2, ay2 : Single) : Single;
Begin
Result := SampleCurveY(SolveCurveX(at, ax1, ax2, 1e-6), ay1, ay2);
End;

Procedure TSVGAnimateTransform.Prepare;
Var
   LStartS, LEndS, LValS : TArray<String>;
   Li, Lj : Integer;
Begin
Inherited;
If Length(FValues) > 0 Then
   Begin
   SetLength(FCachedValuesM, Length(FValues));
   For Li := 0 To High(FValues) Do
      Begin
      LValS := FValues[Li].Split([' ', ',', #9, #10, #13], TStringSplitOptions.ExcludeEmpty);
      SetLength(FCachedValuesM[Li], Length(LValS));
      For Lj := 0 To High(LValS) Do FCachedValuesM[Li][Lj] := SVGFloat(LValS[Lj]);
      End;
   End;

LStartS := FromValue.Split([' ', ',', #9, #10, #13], TStringSplitOptions.ExcludeEmpty);
SetLength(FCachedStartF, Length(LStartS));
For Li := 0 To High(LStartS) Do FCachedStartF[Li] := SVGFloat(LStartS[Li]);

LEndS := ToValue.Split([' ', ',', #9, #10, #13], TStringSplitOptions.ExcludeEmpty);
SetLength(FCachedEndF, Length(LEndS));
For Li := 0 To High(LEndS) Do FCachedEndF[Li] := SVGFloat(LEndS[Li]);
End;

Procedure TSVGAnimateTransform.Calculate(aGlobalTime : Double);
Var
   LVal            : Single;
   LNormTime       : Single;
   LRes            : String;
   LIdx            : Integer;
   LSegStart       : Single;
   LSegTime        : Single;
   LVStart, LVEnd  : TArray<Single>;
   Lk              : Integer;
   LVCount         : Integer;
   LInterpVal      : Single;
   LSP             : TArray<String>;
   LS1, LE1        : Single;
   LS2, LE2, LS3   : Single;
Begin
UpdateTimes(aGlobalTime);
If FCurrentTime < 0 Then Exit;

LNormTime := GetNormalizedTime;
If Abs(LNormTime - FCachedLastNormTime) < 0.001 Then Exit;
FCachedLastNormTime := LNormTime;

LSegTime := 0;
If Length(FCachedValuesM) > 0 Then
   Begin
   If Length(FKeyTimes) = Length(FCachedValuesM) Then
      Begin
      LIdx := -1;
      For Lk := 0 To High(FKeyTimes) - 1 Do
         If (LNormTime >= FKeyTimes[Lk]) And (LNormTime <= FKeyTimes[Lk + 1]) Then
            Begin
            LIdx := Lk;
            LSegTime := (LNormTime - FKeyTimes[Lk]) / (FKeyTimes[Lk + 1] - FKeyTimes[Lk]);
            Break;
            End;
      If LIdx = -1 Then Exit;
      End
   Else
      Begin
      LSegStart := LNormTime * (Length(FCachedValuesM) - 1);
      LIdx      := Floor(LSegStart);
      If LIdx >= High(FCachedValuesM) Then LIdx := High(FCachedValuesM) - 1;
      LSegTime  := Frac(LSegStart);
      End;

   If (FCalcMode = 'spline') And (Length(FKeySplines) > LIdx) Then
      Begin
      LSP := FKeySplines[LIdx].Split([' ', ','], TStringSplitOptions.ExcludeEmpty);
      If Length(LSP) = 4 Then LSegTime := SolveCubicBezier(LSegTime, SVGFloat(LSP[0]), SVGFloat(LSP[1]), SVGFloat(LSP[2]), SVGFloat(LSP[3]));
      End;

   LVStart := FCachedValuesM[LIdx];
   If (LIdx + 1) > High(FCachedValuesM) Then Exit;  // Protege contra acesso fora do array
   LVEnd   := FCachedValuesM[LIdx + 1];
   LVCount := Min(Length(LVStart), Length(LVEnd));

   If SameText(FType, 'rotate') Then
      Begin
      LRes := 'rotate(';
      For Lk := 0 To LVCount - 1 Do
         Begin
         LInterpVal := InterpolateSingle(LVStart[Lk], LVEnd[Lk], LSegTime);
         If Lk > 0 Then LRes := LRes + ' ';
         LRes := LRes + FloatToStr(LInterpVal, TFormatSettings.Invariant);
         End;
      LRes := LRes + ')';
      UpdateTargetAttribute('transform', LRes);
      End
   Else If SameText(FType, 'translate') Then
      Begin
      LRes := 'translate(';
      For Lk := 0 To LVCount - 1 Do
         Begin
         LInterpVal := InterpolateSingle(LVStart[Lk], LVEnd[Lk], LSegTime);
         If Lk > 0 Then LRes := LRes + ' ';
         LRes := LRes + FloatToStr(LInterpVal, TFormatSettings.Invariant);
         End;
      LRes := LRes + ')';
      UpdateTargetAttribute('transform', LRes);
      End
   Else If SameText(FType, 'scale') Then
      Begin
      LRes := 'scale(';
      For Lk := 0 To LVCount - 1 Do
         Begin
         LInterpVal := InterpolateSingle(LVStart[Lk], LVEnd[Lk], LSegTime);
         If Lk > 0 Then LRes := LRes + ' ';
         LRes := LRes + FloatToStr(LInterpVal, TFormatSettings.Invariant);
         End;
      LRes := LRes + ')';
      UpdateTargetAttribute('transform', LRes);
      End;
   Exit;
   End;

If (Length(FCachedStartF) = 0) Or (Length(FCachedEndF) = 0) Then Exit;

If SameText(FType, 'rotate') Then
   Begin
   LS1 := FCachedStartF[0];
   LE1 := FCachedEndF[0];
   LVal := InterpolateSingle(LS1, LE1, LNormTime);
   LS2 := 0; LS3 := 0;
   If Length(FCachedStartF) >= 3 Then
      Begin
      LS2 := FCachedStartF[1];
      LS3 := FCachedStartF[2];
      End;
   LRes := 'rotate(' + FloatToStr(LVal, TFormatSettings.Invariant);
   If (LS2 <> 0) Or (LS3 <> 0) Then
      LRes := LRes + ' ' + FloatToStr(LS2, TFormatSettings.Invariant) + ' ' + FloatToStr(LS3, TFormatSettings.Invariant);
   LRes := LRes + ')';
   UpdateTargetAttribute('transform', LRes);
   End
Else If SameText(FType, 'translate') Then
   Begin
   LS1 := FCachedStartF[0];
   LE1 := FCachedEndF[0];
   LS2 := 0; LE2 := 0;
   If Length(FCachedStartF) > 1 Then LS2 := FCachedStartF[1];
   If Length(FCachedEndF) > 1   Then LE2 := FCachedEndF[1];
   LRes := 'translate(' + FloatToStr(InterpolateSingle(LS1, LE1, LNormTime), TFormatSettings.Invariant);
   If (LS2 <> 0) Or (LE2 <> 0) Then
      LRes := LRes + ' ' + FloatToStr(InterpolateSingle(LS2, LE2, LNormTime), TFormatSettings.Invariant);
   LRes := LRes + ')';
   UpdateTargetAttribute('transform', LRes);
   End
Else If SameText(FType, 'scale') Then
   Begin
   LS1 := FCachedStartF[0];
   LE1 := FCachedEndF[0];
   LRes := 'scale(' + FloatToStr(InterpolateSingle(LS1, LE1, LNormTime), TFormatSettings.Invariant) + ')';
   UpdateTargetAttribute('transform', LRes);
   End;
End;

{ TSVGAnimateMotion }

Procedure TSVGAnimateMotion.Prepare;
Begin
Inherited;
If FPath <> '' Then
   Begin
   FSkPath      := TSkPath.Create(FPath);
   FPathMeasure := TSkPathMeasure.Create(FSkPath, False);
   FCachedLen   := FPathMeasure.Length;
   End;
End;

Procedure TSVGAnimateMotion.Calculate(aGlobalTime : Double);
Var
   LNormTime : Single;
   LP        : TPointF;
   LTan      : TPointF;
   LRes      : String;
Begin
UpdateTimes(aGlobalTime);
If (FCurrentTime < 0) Or (FPathMeasure = Nil) Then Exit;

LNormTime := GetNormalizedTime;
If Abs(LNormTime - FCachedLastNormTime) < 0.001 Then Exit;
FCachedLastNormTime := LNormTime;

// Interpolação precisa no path via Skia
If FPathMeasure.GetPositionAndTangent(LNormTime * FCachedLen, LP, LTan) Then
   Begin
   LRes := 'translate(' + FloatToStr(LP.X, TFormatSettings.Invariant) + ' ' + FloatToStr(LP.Y, TFormatSettings.Invariant) + ')';
   If FBaseTransform <> '' Then LRes := FBaseTransform + ' ' + LRes;
   UpdateTargetAttribute('transform', LRes);
   End;
End;

{ TNeoSvgDom }

Constructor TNeoSvgDom.Create;
Begin
Inherited Create;
FAnimations    := TObjectList<TSVGAnimation>.Create(True);
FTimer         := TTimer.Create(Nil);
FTimer.Interval := 16;
FTimer.Enabled := False;
FTimer.OnTimer := TimerExecute;
FStopwatch     := TStopwatch.Create;
FXML           := '';
FIsAnimating   := False;
FGlobalTime    := 0;
FClockBase     := 0;
FLoop          := True;
FReverse       := False;
FFps           := 60;
FBaked         := False;
FIsBaking      := False;
End;

Destructor TNeoSvgDom.Destroy;
Begin
StopAnimation;
CancelBake;
If FTimer <> Nil Then FTimer.Free;
FAnimations.Free;
Inherited Destroy;
End;

Procedure TNeoSvgDom.LoadFromString(Const aString : String);
Var
   LCleaned : String;
Begin
If FXML = aString Then Exit;   // Mesmo SVG: não recria nada
CancelBake;
StopAnimation;
FXML := aString;
FBaked := False;
FBakeCompleted := False;
FAnimations.Clear;
FMinTime := 0;
FMaxTime := 0;
FReportedCycles := 0;
FDom := Nil;
If aString.Trim.IsEmpty Then Exit;
LCleaned := CleanXML(aString);
ProcessXML(LCleaned);
Try
   FDom := TSkSVGDOM.Make(LCleaned, TSkDefaultProviders.Resource, TSkDefaultProviders.TypefaceFont);
   If FDom <> Nil Then
      Begin
      ParseAnimations(LCleaned);
      StartAnimation;
      End;
Except
   FDom := Nil;
   End;
End;

Procedure TNeoSvgDom.LoadFromFile(Const aFileName : String);
Begin
FXML := TFile.ReadAllText(aFileName);
LoadFromString(FXML);
End;

Procedure TNeoSvgDom.LoadFromStream(Const aStream : TStream);
Var
   LReader : TStreamReader;
Begin
LReader := TStreamReader.Create(aStream);
Try
   LoadFromString(LReader.ReadToEnd);
Finally
   LReader.Free;
   End;
End;

Procedure TNeoSvgDom.Render(Const aCanvas : ISkCanvas);
Begin
If FDom <> Nil Then FDom.Render(aCanvas);
End;

Procedure TNeoSvgDom.StartAnimation;
Var
   LAnim : TSVGAnimation;
Begin
FAnimateRequested := True;
If FAnimations.Count = 0 Then Exit;
If FIsAnimating Then Exit;

If Not FBaked Then
   Begin
   For LAnim In FAnimations Do LAnim.Prepare;
   End;

If FBaked And FBakeCompleted Then
   Begin
   FIsAnimating := True;
   If FReverse Then FGlobalTime := FMaxTime Else FGlobalTime := FMinTime;
   FReportedCycles := 0;
   FClockBase := FGlobalTime;
   FStopwatch := TStopwatch.StartNew;
   DisplayLinkUpdated(FGlobalTime, 0);
   VSyncManager.Register(Self);
   Exit;
   End;

If (Not FBaked) And (Not FIsBaking) Then
   Begin
   FIsBaking := True;
   FBakeCompleted := False;
   FBakeTask := TTask.Run(
      Procedure
      Var
         LLocalAnim : TSVGAnimation;
         Li         : Integer;
         LGen       : Integer;
      Begin
      LGen := FBakeGeneration;
      Try
         For Li := 0 To FAnimations.Count - 1 Do
            Begin
            If FBakeGeneration <> LGen Then Exit;
            LLocalAnim := FAnimations[Li];
            If LLocalAnim = Nil Then Exit;
            LLocalAnim.Bake(FFps, LLocalAnim.Duration);
            End;
         If FBakeGeneration = LGen Then TThread.Queue(Nil, FinishBake);
      Except
         If FBakeGeneration = LGen Then TThread.Queue(Nil, FailBake);
         End;
      End);
   Exit;
   End;
End;

Procedure TNeoSvgDom.StopAnimation;
Begin
FAnimateRequested := False;
FIsAnimating := False;
FStopwatch.Stop;
VSyncManager.UnRegister(Self);
If FTimer <> Nil Then FTimer.Enabled := False;
End;

Function TNeoSvgDom.QueryInterface(Const IID : TGUID; Out Obj) : HResult;
Begin
If GetInterface(IID, Obj) Then Result := S_OK Else Result := E_NOINTERFACE;
End;

Function TNeoSvgDom._AddRef : Integer;
Begin
Result := -1;
End;

Function TNeoSvgDom._Release : Integer;
Begin
Result := -1;
End;

Procedure TNeoSvgDom.TimerExecute(Sender : TObject);
Begin
DisplayLinkUpdated(0, 0);
End;

Procedure TNeoSvgDom.VSync(Const aTime, aDeltaTime : Double);
Begin
If FIsAnimating Then DisplayLinkUpdated(aTime, aDeltaTime);
End;

Procedure TNeoSvgDom.DisplayLinkUpdated(Const aTime, aDeltaTime : Double);
Var
   LSeconds        : Double;
   LSpan           : Double;
   LCycles         : Integer;
   LCycleIndex     : Integer;
   Li              : Integer;
   LIndefiniteOnly : Boolean;
Begin
If Not FIsAnimating Then Exit;
If Not FBakeCompleted Then Exit;

If aDeltaTime > 0 Then
   Begin
   If FReverse Then FGlobalTime := FGlobalTime - aDeltaTime
   Else FGlobalTime := FGlobalTime + aDeltaTime;
   End
Else
   Begin
   LSeconds := FStopwatch.Elapsed.TotalSeconds;
   If FReverse Then FGlobalTime := FClockBase - LSeconds
   Else FGlobalTime := FClockBase + LSeconds;
   End;

LCycles := 0;
LSpan   := FMaxTime - FMinTime;
LIndefiniteOnly := FAnimations.Count > 0;
For Li := 0 To FAnimations.Count - 1 Do
   If FAnimations[Li].RepeatCount >= 0 Then LIndefiniteOnly := False;

{ Cada animação indefinida já repete no próprio período. Voltar o relógio do documento
  no meio desse período faz o quadro saltar. }
If LIndefiniteOnly And FLoop And (LSpan >= 0.001) And (Not FReverse) Then
   Begin
   LCycleIndex := Trunc((FGlobalTime - FMinTime) / LSpan);
   If LCycleIndex > FReportedCycles Then
      Begin
      LCycles         := LCycleIndex - FReportedCycles;
      FReportedCycles := LCycleIndex;
      End;
   End
Else If LSpan >= 0.001 Then
   Begin
   If Not FReverse Then
      Begin
      If FGlobalTime >= FMaxTime Then
         Begin
         If FLoop Then
            Begin
            LCycles     := Trunc((FGlobalTime - FMaxTime) / LSpan) + 1;
            FGlobalTime := FGlobalTime - (LCycles * LSpan);
            If FGlobalTime >= FMaxTime Then FGlobalTime := FMinTime;
            FReportedCycles := 0;
            FClockBase  := FGlobalTime;
            FStopwatch  := TStopwatch.StartNew;
            End
         Else
            Begin
            FGlobalTime := FMaxTime;
            LCycles     := 1;
            End;
         End;
      End
   Else If FGlobalTime <= FMinTime Then
      Begin
      If FLoop Then
         Begin
         LCycles     := Trunc((FMinTime - FGlobalTime) / LSpan) + 1;
         FGlobalTime := FGlobalTime + (LCycles * LSpan);
         If FGlobalTime <= FMinTime Then FGlobalTime := FMaxTime;
         FReportedCycles := 0;
         FClockBase  := FGlobalTime;
         FStopwatch  := TStopwatch.StartNew;
         End
      Else
         Begin
         FGlobalTime := FMinTime;
         LCycles     := 1;
         End;
      End;
   End;

For Li := 0 To FAnimations.Count - 1 Do FAnimations[Li].Process(FGlobalTime);
If Assigned(FOnChanged) Then FOnChanged(Self);

If LCycles > 0 Then
   Begin
   If Not FLoop Then StopAnimation;
   For Li := 1 To LCycles Do
      If Assigned(FOnCycleEnd) Then FOnCycleEnd(Self);
   End
Else If (Not FLoop) And ((FGlobalTime > FMaxTime) Or (FGlobalTime < FMinTime)) Then
   StopAnimation;
End;

Procedure TNeoSvgDom.RunAnimation(Const aTargetID, aAttribute, aFromValue, aToValue : String; Const aDuration : Double; Const aAutoStart : Boolean);
Var
   LAnim : TSVGAnimate;
Begin
LAnim               := TSVGAnimate.Create(Self, aTargetID);
LAnim.AttributeName := aAttribute;
LAnim.FromValue     := aFromValue;
LAnim.ToValue       := aToValue;
LAnim.Duration      := aDuration;
LAnim.FillMode      := 'freeze';
LAnim.RepeatCount   := 1;

If (aDuration + 0.1) > FMaxTime Then FMaxTime := aDuration + 0.1;

FAnimations.Add(LAnim);
LAnim.Prepare;
If aAutoStart And (Not IsAnimating) Then StartAnimation;
End;

Procedure TNeoSvgDom.AddAnimation(aAnim : TSVGAnimation);
Begin
FAnimations.Add(aAnim);
aAnim.Prepare;
End;

Function TNeoSvgDom.FindNodeById(Const aId : String) : ISkSVGNode;
Begin
Result := Nil;
If FDom <> Nil Then Result := FDom.FindNodeById(aId);
End;

Function TNeoSvgDom.SetPlayFrom(Const aMilliseconds : Single) : TNeoSvgDom;
Begin
FMinTime := aMilliseconds / 1000;
Result   := Self;
End;

Function TNeoSvgDom.SetPlayTo(Const aMilliseconds : Single) : TNeoSvgDom;
Begin
FMaxTime := aMilliseconds / 1000;
Result   := Self;
End;

Function TNeoSvgDom.SetLoop(Const aValue : Boolean) : TNeoSvgDom;
Begin
FLoop  := aValue;
Result := Self;
End;

Function TNeoSvgDom.SetReverse(Const aValue : Boolean) : TNeoSvgDom;
Begin
FReverse := aValue;
Result   := Self;
End;

Function TNeoSvgDom.CleanXML(Const aXML : String) : String;
Begin
Result := aXML.Trim;
If (Result <> '') And (Result[1] = #$FEFF) Then Delete(Result, 1, 1);
If Result.StartsWith('ï»¿') Then Delete(Result, 1, 3);
End;

Procedure TNeoSvgDom.ProcessXML(Var aXML : String);
Var
   LPos, LTagStart, LTagEnd : Integer;
   LTagContent, LTagName : String;
   LIDCounter           : Integer;
   LNewID               : String;
   LInsStr              : String;
   LPInsert             : Integer;

   Function GetTagName(Const S : String) : String;
   Var K : Integer;
   Begin
   Result := ''; K := 1;
   While (K <= Length(S)) And (S[K] > ' ') And (S[K] <> '/') Do Inc(K);
   Result := Copy(S, 1, K - 1);
   End;

   Function HasID(Const S : String) : Boolean;
   Begin
   Result := (Pos(' id=', S) > 0) Or (Pos('"id=', S) > 0) Or (Pos('''id=', S) > 0);
   End;

Begin
LIDCounter := 0;
LPos := 1;
While True Do
   Begin
   LPos := PosEx('<', aXML, LPos);
   If LPos = 0 Then Break;
   LTagStart := LPos;
   LTagEnd := PosEx('>', aXML, LPos);
   If LTagEnd = 0 Then Break;
   LTagContent := Copy(aXML, LTagStart + 1, LTagEnd - LTagStart - 1);
   LTagName := GetTagName(LTagContent);
   If LTagContent.StartsWith('/') Or LTagContent.EndsWith('/') Or LTagContent.StartsWith('?') Or LTagContent.StartsWith('!') Then
      Begin
      LPos := LTagEnd + 1;
      Continue;
      End;
   If Not HasID(LTagContent) Then
      Begin
      Inc(LIDCounter);
      LNewID   := 'auto_id_' + IntToStr(LIDCounter);
      LInsStr  := ' id="' + LNewID + '"';
      LPInsert := LTagStart + 1 + Length(LTagName);
      Insert(LInsStr, aXML, LPInsert);
      LPos     := LTagEnd + Length(LInsStr) + 1;
      End
   Else
      LPos := LTagEnd + 1;
   End;
End;

Procedure TNeoSvgDom.ParseAnimations(Const aXML : String; Const aList : TObjectList<TSVGAnimation>);

   Function GetAttr(Const Txt, Name : String) : String;
   Var
      PAttr     : Integer;
      Quote     : Char;
      PEndQuote : Integer;
   Begin
   Result := '';
   PAttr  := PosEx(Name + '=', Txt);
   If PAttr = 0 Then Exit;
   Inc(PAttr, Length(Name) + 1);
   If PAttr > Length(Txt) Then Exit;
   Quote := Txt[PAttr];
   If (Quote = '"') Or (Quote = '''') Then
      Begin
      PEndQuote := PosEx(Quote, Txt, PAttr + 1);
      If PEndQuote > 0 Then
         Result := Copy(Txt, PAttr + 1, PEndQuote - PAttr - 1);
      End;
   End;

   Function GetTagName(Const S : String) : String;
   Var K : Integer;
   Begin
   Result := ''; K := 1;
   While (K <= Length(S)) And (S[K] > ' ') And (S[K] <> '/') Do Inc(K);
   Result := Copy(S, 1, K - 1);
   End;

Var
   P,
   TagStart,
   TagEnd      : Integer;
   TagContent,
   AnimType,
   TagName     : String;
   Anim        : TSVGAnimation;
   ID,
   DurStr,
   KeyTimesStr : String;
   Keys        : TArray<String>;
   K           : Integer;
   BeginStr    : String;
   ParentStack : TStack<String>;
   LList       : TObjectList<TSVGAnimation>;
Begin
If aList = Nil Then LList := FAnimations Else LList := aList;
ParentStack := TStack<String>.Create;
Try
   LList.Clear;
   P := 1;
   While True Do
      Begin
      P := PosEx('<', aXML, P);
      If P = 0 Then Break;
      TagStart := P;
      TagEnd := PosEx('>', aXML, P);
      If TagEnd = 0 Then Break;
      TagContent := Copy(aXML, TagStart + 1, TagEnd - TagStart - 1);
      TagName := GetTagName(TagContent);
      If TagContent.StartsWith('/') Then
         Begin
         If ParentStack.Count > 0 Then ParentStack.Pop;
         P := TagEnd + 1;
         Continue;
         End;
      
      If TagName.Contains('animateTransform') Then AnimType := 'animateTransform'
      Else If TagName.Contains('animateMotion')    Then AnimType := 'animateMotion'
      Else If TagName.Contains('animate')          Then AnimType := 'animate'
      Else If TagName.Contains('set')              Then AnimType := 'set'
      Else AnimType := '';

      If AnimType <> '' Then
         Begin
         ID := GetAttr(TagContent, 'xlink:href').Replace('#', '');
         If ID.IsEmpty Then ID := GetAttr(TagContent, 'href').Replace('#', '');
         If ID.IsEmpty And (ParentStack.Count > 0) Then ID := ParentStack.Peek;
         
         If ID <> '' Then
            Begin
            If AnimType = 'animateTransform' Then Anim := TSVGAnimateTransform.Create(Self, ID)
            Else If AnimType = 'animateMotion'    Then Anim := TSVGAnimateMotion.Create(Self, ID)
            Else If AnimType = 'set'              Then Anim := TSVGSet.Create(Self, ID)
            Else Anim := TSVGAnimate.Create(Self, ID);

            Anim.AttributeName := GetAttr(TagContent, 'attributeName');
            Anim.FromValue     := GetAttr(TagContent, 'from');
            Anim.ToValue       := GetAttr(TagContent, 'to');
            Anim.Values        := GetAttr(TagContent, 'values').Split([';'], TStringSplitOptions.ExcludeEmpty);
            
            KeyTimesStr := GetAttr(TagContent, 'keyTimes');
            If KeyTimesStr <> '' Then
               Begin
               Keys := KeyTimesStr.Split([';'], TStringSplitOptions.ExcludeEmpty);
               SetLength(Anim.FKeyTimes, Length(Keys));
               For K := 0 To High(Keys) Do Anim.FKeyTimes[K] := SVGFloat(Keys[K]);
               End;

            Anim.CalcMode := GetAttr(TagContent, 'calcMode');
            If Anim.CalcMode = 'spline' Then
               Anim.KeySplines := GetAttr(TagContent, 'keySplines').Split([';'], TStringSplitOptions.ExcludeEmpty);
            
            DurStr := GetAttr(TagContent, 'dur');
            If DurStr.EndsWith('ms') Then Anim.Duration := SVGFloat(DurStr.Replace('ms', '')) / 1000
            Else If DurStr.EndsWith('s')  Then Anim.Duration := SVGFloat(DurStr.Replace('s', ''))
            Else Anim.Duration := SVGFloat(DurStr);

            BeginStr := GetAttr(TagContent, 'begin');
            If BeginStr <> '' Then
               Begin
               If BeginStr.EndsWith('ms') Then Anim.Delay := SVGFloat(BeginStr.Replace('ms', '')) / 1000
               Else If BeginStr.EndsWith('s') Then Anim.Delay := SVGFloat(BeginStr.Replace('s', ''))
               Else Anim.Delay := SVGFloat(BeginStr);
               End;

            If GetAttr(TagContent, 'repeatCount') = 'indefinite' Then
               Anim.RepeatCount := -1
            Else
               Anim.RepeatCount := StrToFloatDef(GetAttr(TagContent, 'repeatCount'), 1);

            If GetAttr(TagContent, 'fill') = 'freeze' Then Anim.FillMode := 'freeze';
            If Anim Is TSVGAnimateTransform Then TSVGAnimateTransform(Anim).TransformType := GetAttr(TagContent, 'type');
            If Anim Is TSVGAnimateMotion    Then TSVGAnimateMotion(Anim).Path            := GetAttr(TagContent, 'path');

            LList.Add(Anim);
            If (Anim.Duration + Anim.Delay) > FMaxTime Then FMaxTime := Anim.Duration + Anim.Delay;
            End;
         End
      Else If (Not TagContent.EndsWith('/')) And (Not TagContent.StartsWith('?')) And (Not TagContent.StartsWith('!')) Then
         Begin
         ID := GetAttr(TagContent, 'id');
         ParentStack.Push(ID);
         End;
      P := TagEnd + 1;
      End;
Finally
   ParentStack.Free;
   End;
End;

Procedure TNeoSvgDom.FinishBake;
Begin
If Not FIsBaking Then Exit;
FBaked := True;
FBakeCompleted := True;
FIsBaking := False;
If Not FAnimateRequested Then
   Begin
   FIsAnimating := False;
   Exit;
   End;
FIsAnimating := True;
If FReverse Then FGlobalTime := FMaxTime Else FGlobalTime := FMinTime;
FReportedCycles := 0;
FClockBase := FGlobalTime;
FStopwatch := TStopwatch.StartNew;
DisplayLinkUpdated(FGlobalTime, 0);
VSyncManager.Register(Self);
End;

Procedure TNeoSvgDom.FailBake;
Begin
FIsBaking := False;
FBakeCompleted := True;
End;

Procedure TNeoSvgDom.CancelBake;
Var
   LTask : ITask;
Begin
{ A preparação roda fora da thread da tela. Trocar o SVG no meio dela libera a animação ainda em uso. }
Inc(FBakeGeneration);
FIsBaking := False;
LTask := FBakeTask;
FBakeTask := Nil;
If LTask <> Nil Then
   LTask.Wait(5000);
TThread.RemoveQueuedEvents(Nil, FinishBake);
TThread.RemoveQueuedEvents(Nil, FailBake);
End;

{ TNeoSVGRepeat }

Class Function TNeoSVGRepeat.Indefinite : TNeoSVGRepeat;
Begin
Result.Value := 'indefinite';
End;

Class Function TNeoSVGRepeat.Once : TNeoSVGRepeat;
Begin
Result.Value := '1';
End;

Class Function TNeoSVGRepeat.Count(const aCount : Single) : TNeoSVGRepeat;
Begin
Result.Value := FloatToStr(aCount, TFormatSettings.Invariant);
End;

end.
