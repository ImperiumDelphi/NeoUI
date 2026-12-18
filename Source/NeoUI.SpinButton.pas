{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.SpinButton;

{ ============================================================================ }
{ TNeoSpinButton — Controle numerico com botoes de incremento/decremento       }
{                                                                              }
{ - Container externo e valor central possuem fundo transparente.              }
{ - Os dois TNeoIconButton ('Minus' / 'Add') seguem o tema de botoes do NeoUI  }
{   e podem ser customizados em conjunto via .Background.                      }
{ - Suporta modo inteiro (.AsInteger) ou decimal (.AsFloat), passo (.Step),    }
{   limites (.Min / .Max / .Range) e mascara de formatacao (.Mask).            }
{ ============================================================================ }

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CoreText,
   NeoUI.WidgetBase,
   NeoUI.Buttons,
   NeoUI.Text;

Type
   TNeoSpinButton = Class;

   { ======================================================================== }
   { TNeoSpinButtonBackgroundBuilder — Estiliza ambos os botoes em conjunto   }
   { ======================================================================== }
   TNeoSpinButtonBackgroundBuilder = Class
   Private
      FOwner : TNeoSpinButton;
   Public
      Constructor Create(aOwner : TNeoSpinButton);
      Function Color       (Const aValue : TAlphaColor)                       : TNeoSpinButtonBackgroundBuilder;
      Function BorderColor (Const aValue : TAlphaColor)                       : TNeoSpinButtonBackgroundBuilder;
      Function Thickness   (Const aValue : Single)                            : TNeoSpinButtonBackgroundBuilder;
      Function BorderSize  (Const aValue : Single)                            : TNeoSpinButtonBackgroundBuilder;
      Function Radius      (Const aValue : Single)                            : TNeoSpinButtonBackgroundBuilder; Overload;
      Function Radius      (Const aTL, aTR, aBR, aBL : Single)                : TNeoSpinButtonBackgroundBuilder; Overload;
      Function None                                                           : TNeoSpinButtonBackgroundBuilder;
      Function Transparent                                                    : TNeoSpinButtonBackgroundBuilder;
      Function Done                                                           : TNeoSpinButton;
   End;

   { ======================================================================== }
   { TNeoSpinButton                                                           }
   { ======================================================================== }
   TNeoSpinButton = Class(TNeoWidget)
   Private
      FBtnMinus       : TNeoIconButton;
      FBtnPlus        : TNeoIconButton;
      FValueText      : TNeoText;
      FValueKind      : TNeoSpinValueKind;
      FValue          : Double;
      FStep           : Double;
      FMin            : Double;
      FMax            : Double;
      FHasMin         : Boolean;
      FHasMax         : Boolean;
      FMask           : String;
      FButtonWidth    : Single;
      FIconSize       : Single;
      FOnChangeValue  : TProc<Double>;
      FOnChangeSimple : TProc;
      Function  NormalizeValue(Const aValue : Double) : Double;
      Function  FormatDisplayValue : String;
      Procedure RefreshDisplay;
      Procedure ApplyDelta(Const aSign : Integer);
      Procedure SetPropValue(Const aValue : Double);
      Function  GetPropIntValue : Integer;
      Procedure SetPropIntValue(Const aValue : Integer);
      Function  GetPropFormattedValue : String;
   Protected
      Procedure ApplyButtonBackground(Const aApply : TProc<TNeoIconButton>);
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Configuracao numerica }
      Function AsInteger                                                      : TNeoSpinButton;
      Function AsFloat                                                        : TNeoSpinButton;
      Function Value      (Const aValue : Double)                             : TNeoSpinButton; Overload;
      Function Value      (Const aValue : Integer)                            : TNeoSpinButton; Overload;
      Function Step       (Const aValue : Double)                             : TNeoSpinButton;
      Function Min        (Const aValue : Double)                             : TNeoSpinButton;
      Function Max        (Const aValue : Double)                             : TNeoSpinButton;
      Function Range      (Const aMin, aMax : Double)                         : TNeoSpinButton;
      Function Mask       (Const aValue : String)                             : TNeoSpinButton;

      { Aparencia dos botoes (sempre ambos juntos) e texto central }
      Function Background                                                     : TNeoSpinButtonBackgroundBuilder; Reintroduce;
      Function ButtonWidth        (Const aValue : Single)                     : TNeoSpinButton;
      Function IconSize           (Const aValue : Single)                     : TNeoSpinButton;
      Function IconColor          (Const aColor : TAlphaColor)                : TNeoSpinButton;
      Function Icons              (Const aMinus, aPlus : String)              : TNeoSpinButton;
      Function ButtonsThemeIgnore (Const aValue : Boolean = True)             : TNeoSpinButton;
      Function Text                                                           : TNeoTextDefBuilder<TNeoSpinButton>;

      { Eventos }
      Function OnChange(Const aProc : TProc<Double>)                          : TNeoSpinButton; Overload;
      Function OnChange(Const aProc : TProc)                                  : TNeoSpinButton; Overload;

      { Propriedades }
      Property PropValue          : Double            Read FValue                Write SetPropValue;
   End;

Implementation

{ ============================================================================ }
{ Helper de precisao decimal                                                   }
{ ============================================================================ }

Function StepDecimalPlaces(Const aStep : Double) : Integer;
Var
   LText : String;
   LPos  : Integer;
   LFS   : TFormatSettings;
Begin
Result := 0;
If Abs(Frac(aStep)) < 1e-9 Then Exit;
LFS := TFormatSettings.Invariant;
LText := FormatFloat('0.######', Abs(aStep), LFS);
LPos := Pos('.', LText);
If LPos > 0 Then
   Result := Length(LText) - LPos;
End;

{ ============================================================================ }
{ TNeoSpinButtonBackgroundBuilder                                              }
{ ============================================================================ }

Constructor TNeoSpinButtonBackgroundBuilder.Create(aOwner : TNeoSpinButton);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoSpinButtonBackgroundBuilder.Color(Const aValue : TAlphaColor) : TNeoSpinButtonBackgroundBuilder;
Begin
FOwner.ApplyButtonBackground(
   Procedure(aBtn : TNeoIconButton)
   Begin
   aBtn.Background.Color(aValue).Done;
   End);
Result := Self;
End;

Function TNeoSpinButtonBackgroundBuilder.BorderColor(Const aValue : TAlphaColor) : TNeoSpinButtonBackgroundBuilder;
Begin
FOwner.ApplyButtonBackground(
   Procedure(aBtn : TNeoIconButton)
   Begin
   aBtn.Background.BorderColor(aValue).Done;
   End);
Result := Self;
End;

Function TNeoSpinButtonBackgroundBuilder.Thickness(Const aValue : Single) : TNeoSpinButtonBackgroundBuilder;
Begin
FOwner.ApplyButtonBackground(
   Procedure(aBtn : TNeoIconButton)
   Begin
   aBtn.Background.Thickness(aValue).Done;
   End);
Result := Self;
End;

Function TNeoSpinButtonBackgroundBuilder.BorderSize(Const aValue : Single) : TNeoSpinButtonBackgroundBuilder;
Begin
Result := Thickness(aValue);
End;

Function TNeoSpinButtonBackgroundBuilder.Radius(Const aValue : Single) : TNeoSpinButtonBackgroundBuilder;
Begin
FOwner.ApplyButtonBackground(
   Procedure(aBtn : TNeoIconButton)
   Begin
   aBtn.Background.Radius(aValue).Done;
   End);
Result := Self;
End;

Function TNeoSpinButtonBackgroundBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoSpinButtonBackgroundBuilder;
Begin
FOwner.ApplyButtonBackground(
   Procedure(aBtn : TNeoIconButton)
   Begin
   aBtn.Background.Radius(aTL, aTR, aBR, aBL).Done;
   End);
Result := Self;
End;

Function TNeoSpinButtonBackgroundBuilder.None : TNeoSpinButtonBackgroundBuilder;
Begin
FOwner.ApplyButtonBackground(
   Procedure(aBtn : TNeoIconButton)
   Begin
   aBtn.Background.Color(TAlphaColors.Null).Thickness(0).Done;
   End);
Result := Self;
End;

Function TNeoSpinButtonBackgroundBuilder.Transparent : TNeoSpinButtonBackgroundBuilder;
Begin
Result := None;
End;

Function TNeoSpinButtonBackgroundBuilder.Done : TNeoSpinButton;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoSpinButton                                                               }
{ ============================================================================ }

Constructor TNeoSpinButton.Create;
Begin
Inherited Create;
FValueKind   := svkInteger;
FValue       := 0;
FStep        := 1;
FMin         := 0;
FMax         := 0;
FHasMin      := False;
FHasMax      := False;
FMask        := '';
FButtonWidth := 32;
FIconSize    := 0.5;

{ Container externo sempre transparente }
Inherited Background.Color(TAlphaColors.Null).Thickness(0).Done;
Theme.Ignore.Done;

FBtnPlus := TNeoIconButton.Create;
FBtnPlus
   .Icon.Name('Add').Size(FIconSize).Done
   .OnClick(TProc(Procedure Begin ApplyDelta(1) End))
   .Role.Secondary
   .Align.Right
   .Width(FButtonWidth);
FBtnPlus.Background.Radius(10).Done;

FBtnMinus := TNeoIconButton.Create;
FBtnMinus
   .Icon.Name('Minus').Size(FIconSize).Done
   .OnClick(TProc(Procedure Begin ApplyDelta(-1) End))
   .Role.Secondary
   .Align.Left
   .Width(FButtonWidth);
FBtnMinus.Background.Radius(10).Done;

FValueText := TNeoText.Create;
FValueText
   .Caption('0')
   .Text
      .Font.Size(15).Weight.SemiBold.Done
      .WordWrap(False)
      .Align.HorizontalCenter
      .Align.VerticalCenter
      .Done
   .Align.Client;
FValueText.Background.Color(TAlphaColors.Null).Thickness(0).Done;

Children([FBtnPlus, FBtnMinus, FValueText]);
RefreshDisplay;
End;

Destructor TNeoSpinButton.Destroy;
Begin
FOnChangeValue  := Nil;
FOnChangeSimple := Nil;
Inherited Destroy;
End;

Procedure TNeoSpinButton.ApplyButtonBackground(Const aApply : TProc<TNeoIconButton>);
Begin
If Not Assigned(aApply) Then Exit;
If Assigned(FBtnMinus) Then aApply(FBtnMinus);
If Assigned(FBtnPlus)  Then aApply(FBtnPlus);
End;

Function TNeoSpinButton.NormalizeValue(Const aValue : Double) : Double;
Var
   LDec : Integer;
Begin
Result := aValue;
If FValueKind = svkInteger Then
   Result := Round(Result)
Else
   Begin
   LDec := StepDecimalPlaces(FStep);
   If LDec > 0 Then
      Result := RoundTo(Result, -LDec);
   End;

If FHasMin And (Result < FMin) Then
   Result := FMin;
If FHasMax And (Result > FMax) Then
   Result := FMax;

If FValueKind = svkInteger Then
   Result := Round(Result);
End;

Function TNeoSpinButton.FormatDisplayValue : String;
Begin
If FMask <> '' Then
   Result := FormatFloat(FMask, FValue)
Else If FValueKind = svkInteger Then
   Result := IntToStr(Round(FValue))
Else
   Result := FormatFloat('0.00', FValue);
End;

Procedure TNeoSpinButton.RefreshDisplay;
Var
   LAtMin : Boolean;
   LAtMax : Boolean;
Begin
If Assigned(FValueText) Then
   FValueText.Caption(FormatDisplayValue);

LAtMin := FHasMin And (FValue <= FMin + 1e-9);
LAtMax := FHasMax And (FValue >= FMax - 1e-9);

If Assigned(FBtnMinus) Then
   Begin
   FBtnMinus.PropEnabled := Not LAtMin;
   If LAtMin Then
      FBtnMinus.Opacity(0.45)
   Else
      FBtnMinus.Opacity(1.0);
   End;

If Assigned(FBtnPlus) Then
   Begin
   FBtnPlus.PropEnabled := Not LAtMax;
   If LAtMax Then
      FBtnPlus.Opacity(0.45)
   Else
      FBtnPlus.Opacity(1.0);
   End;
End;

Procedure TNeoSpinButton.ApplyDelta(Const aSign : Integer);
Var
   LOld  : Double;
   LNew  : Double;
   LStep : Double;
Begin
LStep := Abs(FStep);
If LStep <= 0 Then
   LStep := 1;
LOld := FValue;
LNew := NormalizeValue(FValue + (aSign * LStep));
If SameValue(LNew, LOld, 1e-9) Then
   Begin
   RefreshDisplay;
   Exit;
   End;
FValue := LNew;
RefreshDisplay;
If Assigned(FOnChangeValue)  Then FOnChangeValue(FValue);
If Assigned(FOnChangeSimple) Then FOnChangeSimple;
End;

Procedure TNeoSpinButton.SetPropValue(Const aValue : Double);
Begin
FValue := NormalizeValue(aValue);
RefreshDisplay;
End;

Function TNeoSpinButton.GetPropIntValue : Integer;
Begin
Result := Round(FValue);
End;

Procedure TNeoSpinButton.SetPropIntValue(Const aValue : Integer);
Begin
SetPropValue(aValue);
End;

Function TNeoSpinButton.GetPropFormattedValue : String;
Begin
Result := FormatDisplayValue;
End;

Function TNeoSpinButton.AsInteger : TNeoSpinButton;
Begin
FValueKind := svkInteger;
FValue     := NormalizeValue(FValue);
RefreshDisplay;
Result := Self;
End;

Function TNeoSpinButton.AsFloat : TNeoSpinButton;
Begin
FValueKind := svkFloat;
FValue     := NormalizeValue(FValue);
RefreshDisplay;
Result := Self;
End;

Function TNeoSpinButton.Value(Const aValue : Double) : TNeoSpinButton;
Begin
SetPropValue(aValue);
Result := Self;
End;

Function TNeoSpinButton.Value(Const aValue : Integer) : TNeoSpinButton;
Begin
SetPropValue(aValue);
Result := Self;
End;

Function TNeoSpinButton.Step(Const aValue : Double) : TNeoSpinButton;
Begin
If aValue > 0 Then
   FStep := aValue;
Result := Self;
End;

Function TNeoSpinButton.Min(Const aValue : Double) : TNeoSpinButton;
Begin
FMin    := aValue;
FHasMin := True;
FValue  := NormalizeValue(FValue);
RefreshDisplay;
Result := Self;
End;

Function TNeoSpinButton.Max(Const aValue : Double) : TNeoSpinButton;
Begin
FMax    := aValue;
FHasMax := True;
FValue  := NormalizeValue(FValue);
RefreshDisplay;
Result := Self;
End;

Function TNeoSpinButton.Range(Const aMin, aMax : Double) : TNeoSpinButton;
Begin
FMin    := aMin;
FMax    := aMax;
FHasMin := True;
FHasMax := True;
FValue  := NormalizeValue(FValue);
RefreshDisplay;
Result := Self;
End;

Function TNeoSpinButton.Mask(Const aValue : String) : TNeoSpinButton;
Begin
FMask := aValue;
RefreshDisplay;
Result := Self;
End;

Function TNeoSpinButton.Background : TNeoSpinButtonBackgroundBuilder;
Begin
Result := TNeoSpinButtonBackgroundBuilder.Create(Self);
End;

Function TNeoSpinButton.ButtonWidth(Const aValue : Single) : TNeoSpinButton;
Begin
If aValue > 0 Then
   Begin
   FButtonWidth := aValue;
   If Assigned(FBtnMinus) Then FBtnMinus.Width(FButtonWidth);
   If Assigned(FBtnPlus)  Then FBtnPlus.Width(FButtonWidth);
   Realign;
   End;
Result := Self;
End;

Function TNeoSpinButton.IconSize(Const aValue : Single) : TNeoSpinButton;
Begin
If aValue > 0 Then
   Begin
   FIconSize := aValue;
   If Assigned(FBtnMinus) Then FBtnMinus.Icon.Size(FIconSize).Done;
   If Assigned(FBtnPlus)  Then FBtnPlus.Icon.Size(FIconSize).Done;
   End;
Result := Self;
End;

Function TNeoSpinButton.IconColor(Const aColor : TAlphaColor) : TNeoSpinButton;
Begin
If Assigned(FBtnMinus) Then FBtnMinus.Icon.Color(aColor).Done;
If Assigned(FBtnPlus)  Then FBtnPlus.Icon.Color(aColor).Done;
Result := Self;
End;

Function TNeoSpinButton.Icons(Const aMinus, aPlus : String) : TNeoSpinButton;
Begin
If Assigned(FBtnMinus) And (aMinus <> '') Then FBtnMinus.Icon.Name(aMinus).Done;
If Assigned(FBtnPlus)  And (aPlus <> '')  Then FBtnPlus.Icon.Name(aPlus).Done;
Result := Self;
End;

Function TNeoSpinButton.ButtonsThemeIgnore(Const aValue : Boolean) : TNeoSpinButton;
Begin
If aValue Then
   Begin
   If Assigned(FBtnMinus) Then FBtnMinus.Theme.Ignore.Done;
   If Assigned(FBtnPlus)  Then FBtnPlus.Theme.Ignore.Done;
   End;
Result := Self;
End;

Function TNeoSpinButton.Text : TNeoTextDefBuilder<TNeoSpinButton>;
Begin
Result := TNeoTextDefBuilder<TNeoSpinButton>.Create(Self, FValueText.PropTextSettings);
End;

Function TNeoSpinButton.OnChange(Const aProc : TProc<Double>) : TNeoSpinButton;
Begin
FOnChangeValue := aProc;
Result := Self;
End;

Function TNeoSpinButton.OnChange(Const aProc : TProc) : TNeoSpinButton;
Begin
FOnChangeSimple := aProc;
Result := Self;
End;

End.
