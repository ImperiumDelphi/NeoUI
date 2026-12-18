Unit NeoUI.Biometrics;

Interface

Uses
   System.Classes,
   System.SysUtils;

Type
   TNeoBiometricsSuccessProc = Reference To Procedure;
   TNeoBiometricsErrorProc   = Reference To Procedure(const aMessage: String);

   INeoNativeBiometrics = Interface
      ['{6FCAE9BA-10B5-40F0-B8E3-13D9A4C07705}']
      Function Reason(const aReason: String): INeoNativeBiometrics;
      Function OnSuccess(const aProc: TNeoBiometricsSuccessProc): INeoNativeBiometrics;
      Function OnError(const aProc: TNeoBiometricsErrorProc): INeoNativeBiometrics;
      Procedure Execute;
   End;

   TNeoNativeBiometricsBase = Class(TInterfacedObject, INeoNativeBiometrics)
   Protected
      FReason     : String;
      FOnSuccess  : TNeoBiometricsSuccessProc;
      FOnError    : TNeoBiometricsErrorProc;
   Public
      Procedure DoSuccess;
      Procedure DoError(const aMessage: String);
      Function Reason(const aReason: String): INeoNativeBiometrics;
      Function OnSuccess(const aProc: TNeoBiometricsSuccessProc): INeoNativeBiometrics;
      Function OnError(const aProc: TNeoBiometricsErrorProc): INeoNativeBiometrics;
      Procedure Execute; Virtual; Abstract;
   End;

   TNeoBiometricsFactory = Class
   Public
      Class Function CreateBiometrics: INeoNativeBiometrics;
   End;

Var
   GActiveBiometrics: INeoNativeBiometrics;

Implementation
{$IFDEF ANDROID}
Uses
   NeoUI.Biometrics.Android;
{$ENDIF}
{$IFDEF IOS}
Uses
   NeoUI.Biometrics.iOS;
{$ENDIF}
{$IFDEF MSWINDOWS}
Uses
   NeoUI.Biometrics.Windows;
{$ENDIF}

{ TNeoNativeBiometricsBase }

Function TNeoNativeBiometricsBase.Reason(const aReason: String): INeoNativeBiometrics;
Begin
FReason := aReason;
Result  := Self;
End;

Function TNeoNativeBiometricsBase.OnSuccess(const aProc: TNeoBiometricsSuccessProc): INeoNativeBiometrics;
Begin
FOnSuccess := aProc;
Result     := Self;
End;

Function TNeoNativeBiometricsBase.OnError(const aProc: TNeoBiometricsErrorProc): INeoNativeBiometrics;
Begin
FOnError := aProc;
Result   := Self;
End;

Procedure TNeoNativeBiometricsBase.DoSuccess;
Var
   LProc: TNeoBiometricsSuccessProc;
Begin
If not Assigned(GActiveBiometrics) Then Exit;

LProc := FOnSuccess;
GActiveBiometrics := Nil; // Neste exato momento, o objeto pode ser destruído!

If Assigned(LProc) Then
   LProc();
End;

Procedure TNeoNativeBiometricsBase.DoError(const aMessage: String);
Var
   LProc: TNeoBiometricsErrorProc;
Begin
If not Assigned(GActiveBiometrics) Then Exit;

LProc := FOnError;
GActiveBiometrics := Nil; // Neste exato momento, o objeto pode ser destruído!

If Assigned(LProc) Then
   LProc(aMessage);
End;

{ TNeoBiometricsFactory }

Class Function TNeoBiometricsFactory.CreateBiometrics: INeoNativeBiometrics;
Begin
{$IFDEF ANDROID}
Result := TNeoNativeBiometricsAndroid.Create;
{$ENDIF}
{$IFDEF IOS}
Result := TNeoNativeBiometricsiOS.Create;
{$ENDIF}
{$IFDEF MSWINDOWS}
Result := TNeoWindowsBiometrics.Create;
{$ENDIF}
{$IFNDEF ANDROID}{$IFNDEF IOS}{$IFNDEF MSWINDOWS}
Result := Nil;
{$ENDIF}{$ENDIF}{$ENDIF}

GActiveBiometrics := Result;
End;

End.
