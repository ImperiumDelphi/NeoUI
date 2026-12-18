{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.Haptics.Windows;

Interface

{$IFDEF MSWINDOWS}

Uses
   NeoUI.Interfaces;

Type
   TNeoWindowsHapticsProvider = Class(TInterfacedObject, INeoHapticsProvider)
   Public
      Function  IsSupported : Boolean;
      Procedure PlayPreset(Const aPreset : TNeoHapticPreset);
      Procedure PlayPattern(Const aSteps : TArray<TNeoHapticStep>; Const aLoop : Boolean; Const aRepeatCount : Integer);
      Procedure Stop;
   End;

{$ENDIF}

Implementation

{$IFDEF MSWINDOWS}

Function TNeoWindowsHapticsProvider.IsSupported : Boolean;
Begin
Result := False;
End;

Procedure TNeoWindowsHapticsProvider.PlayPreset(Const aPreset : TNeoHapticPreset);
Begin
{ Desktop Windows: no-op seguro }
End;

Procedure TNeoWindowsHapticsProvider.PlayPattern(Const aSteps : TArray<TNeoHapticStep>;
   Const aLoop : Boolean; Const aRepeatCount : Integer);
Begin
{ Desktop Windows: no-op seguro }
End;

Procedure TNeoWindowsHapticsProvider.Stop;
Begin
End;

{$ENDIF}

End.
