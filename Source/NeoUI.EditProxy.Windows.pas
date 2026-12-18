{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
*******************************************************************************}
Unit NeoUI.EditProxy.Windows;

Interface

Uses
   System.Classes,
   System.SysUtils,
   System.Types,
   System.UITypes,
   FMX.Types,
   FMX.Graphics,
   System.Skia,
   NeoUI.CoreControl,
   NeoUI.Interfaces,
   NeoUI.Edit.Types,
   NeoUI.Edit.Windows,
   NeoUI.CoreText;

Type
   TNeoEditProxyWindows = Class(TInterfacedObject, INeoEditProxy)
   Private
      FOwner           : TNeoCoreControl;
      FEdit            : TNeoWindowsEdit;
      FText            : String;
      FHint            : String;
      FHintColor       : TAlphaColor;
      FTextColor       : TAlphaColor;
      FInputType       : TNeoInputType;
      FVTextAlign      : TTextAlign;
      FHorzAlign       : TTextAlign;
      FPassword        : Boolean;
      FReadOnly        : Boolean;
      FMaxLength       : Integer;
      FMultiline       : Boolean;
      FMinLines        : Integer;
      FMaxLines        : Integer;
      FAutoHeight      : Boolean;
      FDecorationOffset: Single;
      FInAdjust        : Boolean;
      FBounds          : TRectF;
      FOnChange        : TProc<String>;
      FFontName        : String;
      FFontSize        : Single;
      FFontWeight      : TSkFontWeight;
      FScale           : Single;

      Procedure SyncTextToNative;
      Procedure SyncEditMode;
      Procedure AdjustAutoHeight;
   Public
      Constructor Create(aOwner : TNeoCoreControl);
      Destructor  Destroy; Override;

      { INeoEditProxy }
      Procedure Detach;
      Function  GetText : String;
      Procedure SetFocus;
      Procedure KillFocus;
      Procedure Attach              (Const aParentHandle : TWindowHandle; Const aBounds : TRectF);
      Procedure SetBounds           (Const aBounds : TRectF);
      Procedure SetText             (Const aText : String);
      Procedure SetHint             (Const aHint : String);
      Procedure SetHintColor        (Const aColor : TAlphaColor);
      Procedure SetTextColor        (Const aColor : TAlphaColor);
      Procedure SetBackgroundColor  (Const aColor : TAlphaColor);
      Procedure SetInputType        (Const aType : Integer);
      Procedure SetPassword         (Const aVisible : Boolean);
      Procedure SetReadOnly         (Const aValue : Boolean);
      Procedure SetMaxLength        (Const aValue : Integer);
      Procedure SetSelection        (aStart, aLength : Integer);
      Procedure GetSelection        (Out aStart, aLength : Integer);
      Procedure SetOnChange         (Const aEvent : TProc<String>);
      Procedure SetVisible          (Const aValue : Boolean);
      Procedure SetFont             (const aFontName : String; const aFontSize : Single; const aScale : Single; const aFontWeight : TSkFontWeight);
      Procedure SetMultiline        (Const aValue : Boolean);
      Procedure SetMinLines         (Const aValue : Integer);
      Procedure SetMaxLines         (Const aValue : Integer);
      Procedure SetAutoHeight       (Const aValue : Boolean);
      Procedure SetDecorationOffset (Const aValue : Single);
      Procedure SetVAlign           (Const aValue : TTextAlign);
      Procedure SetHorzAlign        (Const aValue : TTextAlign);
      Function  GetContentHeight : Single;
      Procedure SyncScrollViewport;
      Procedure OpenKeyboard;
      Procedure CloseKeyboard;
   End;

Implementation

Constructor TNeoEditProxyWindows.Create(aOwner : TNeoCoreControl);
Begin
Inherited Create;
FOwner            := aOwner;
FText             := '';
FInputType        := TNeoInputType.itText;
FDecorationOffset := 20;
FEdit             := Nil;
FHintColor        := TAlphaColors.Silver;
FTextColor        := TAlphaColors.Black;
FFontWeight       := TSkFontWeight.Normal;
FHorzAlign        := TTextAlign.Leading;
End;

Destructor TNeoEditProxyWindows.Destroy;
Begin
If FEdit <> Nil Then FEdit.Free;
Inherited Destroy;
End;

Procedure TNeoEditProxyWindows.Attach(Const aParentHandle: TWindowHandle; Const aBounds: TRectF);
Begin
If FEdit = Nil Then
   Begin
   FEdit := TNeoWindowsEdit.Create;
   FEdit.SetOnChange(
      Procedure
      Begin
      If Assigned(FOnChange) Then FOnChange(FEdit.Text);
      End);
   If FOwner <> Nil Then 
      Begin
      FOwner.Child(FEdit); // O Proxy agora é apenas um wrapper pro nosso FMX Control
      FEdit.SendToBack;    // Envia para trás para não cobrir botões irmãos
      End;

   SyncTextToNative;
   End;

SetBounds(aBounds);
End;

Procedure TNeoEditProxyWindows.Detach;
Begin
If FEdit <> Nil Then
   Begin
   If FOwner <> Nil Then FOwner.RemoveChild(FEdit); // Remove e o próprio free cuidará.
   FreeAndNil(FEdit);
   End;
End;

Procedure TNeoEditProxyWindows.SetBounds(Const aBounds: TRectF);
Begin
FBounds := aBounds;
If FEdit <> Nil Then
   Begin
   FEdit.X(aBounds.Left).Y(aBounds.Top)
      .Width(aBounds.Width).Height(aBounds.Height);
   FEdit.SendToBack;
   If FAutoHeight And FMultiline And (aBounds.Width > 0) And (aBounds.Height > 0) Then
      SyncScrollViewport;
   End;
End;

Procedure TNeoEditProxyWindows.SyncScrollViewport;
Begin
If FEdit <> Nil Then
   FEdit.SyncScrollViewport;
End;

Procedure TNeoEditProxyWindows.SyncEditMode;
Begin
If FEdit = Nil Then Exit;
FEdit.Multiline(FMultiline);
FEdit.AutoHeight(FAutoHeight);
If FMultiline Then
   FEdit.WordWrap(True)
Else
   FEdit.WordWrap(False);
End;

Procedure TNeoEditProxyWindows.SyncTextToNative;
Begin
If FEdit <> Nil Then
   Begin
   FEdit.Text(FText);
   If FPassword Then
      Begin
      // TODO: PropTextSettings passará a ler um mascarador visual
      End;

   SyncEditMode;
   FEdit.PropTextSettings.PropFontFamily := FFontName;
   FEdit.PropTextSettings.PropFontSize := FFontSize;
   FEdit.PropTextSettings.PropFontWeight := FFontWeight;
   Case FVTextAlign of
      TTextAlign.Leading  : FEdit.PropTextSettings.VertAlignLeading;
      TTextAlign.Trailing : FEdit.PropTextSettings.VertAlignTrailing;
      TTextAlign.Center   : FEdit.PropTextSettings.VertAlignCenter;
      End;
   FEdit.SetTextHorzAlign(FHorzAlign);
   FEdit.TextPrompt(FHint);
   FEdit.PromptColor(FHintColor);
   FEdit.PropTextSettings.PropFontColor := FTextColor;
   FEdit.Invalidate(FEdit);
   End;
End;

Procedure TNeoEditProxyWindows.SetText(Const aText: String);
Begin
If FText <> aText Then
   Begin
   FText := aText;
   SyncTextToNative;
   End;
End;

Function TNeoEditProxyWindows.GetText: String;
Begin
If FEdit <> Nil Then FText := FEdit.Text;
Result := FText;
End;

Procedure TNeoEditProxyWindows.SetHint(Const aHint: String);
Begin
FHint := aHint;
If FEdit <> Nil Then FEdit.TextPrompt(FHint);
End;

Procedure TNeoEditProxyWindows.SetTextColor(Const aColor : TAlphaColor);
Begin
If FTextColor <> aColor Then
   Begin
   FTextColor := aColor;
   If FEdit <> Nil Then
      Begin
      FEdit.PropTextSettings.PropFontColor := FTextColor;
      FEdit.Invalidate(FEdit);
      End;
   End;
End;

Procedure TNeoEditProxyWindows.SetHintColor(Const aColor: TAlphaColor);
Begin
If FHintColor <> aColor Then
   Begin
   FHintColor := aColor;
   If FEdit <> Nil Then FEdit.PromptColor(FHintColor);
   End;
End;

Procedure TNeoEditProxyWindows.SetBackgroundColor(Const aColor: TAlphaColor);
Begin
{ TNeoWindowsEdit pinta fundo transparente — o Skia do TNeoEdit cobre o fundo }
End;

Procedure TNeoEditProxyWindows.SetInputType(Const aType : Integer);
Begin
FInputType := TNeoInputType(aType);
SetPassword(FInputType = TNeoInputType.itPassword);
End;

Procedure TNeoEditProxyWindows.SetPassword(Const aVisible: Boolean);
Begin
FPassword := aVisible;
SyncTextToNative;
End;

Procedure TNeoEditProxyWindows.SetReadOnly(Const aValue: Boolean);
Begin
FReadOnly := aValue;
// TODO: Travar o KeyBoard Hook em NeoUI.Edit.Windows.pas
End;

Procedure TNeoEditProxyWindows.SetMaxLength(Const aValue: Integer);
Begin
FMaxLength := aValue;
End;

Procedure TNeoEditProxyWindows.SetFocus;
Begin
If FEdit <> Nil Then
   If Not FEdit.PropFocused Then
      Begin
      FOwner.HitTest(False);
      Case FVTextAlign of
         TTextAlign.Leading  : FEdit.PropTextSettings.VertAlignLeading;
         TTextAlign.Trailing : FEdit.PropTextSettings.VertAlignTrailing;
         TTextAlign.Center   : FEdit.PropTextSettings.VertAlignCenter;
         End;
      FEdit.SetKillFocus(
         Procedure
         Begin
         TThread.Queue(Nil,
            Procedure
            Begin
            If Assigned(FOwner) And Not (FOwner As TNeoCoreControl).IsDestroying Then
               Begin
               FOwner.HitTest(True);
               (FOwner As INeoFocusable).KillFocus;
               End;
            End);
         End);
      FEdit.EnterEditingMode;
      End;
End;

procedure TNeoEditProxyWindows.KillFocus;
begin
If FEdit <> Nil Then
   FEdit.KillFocus;
If FOwner <> Nil Then
   FOwner.HitTest(True);
end;

Procedure TNeoEditProxyWindows.SetSelection(aStart, aLength: Integer);
Begin
If FEdit = Nil Then Exit;
FEdit.SetTextSelection(aStart, aLength);
End;

Procedure TNeoEditProxyWindows.GetSelection(Out aStart, aLength: Integer);
Begin
aStart  := 0;
aLength := 0;
If FEdit <> Nil Then
   FEdit.ReadSelection(aStart, aLength);
End;

Procedure TNeoEditProxyWindows.SetHorzAlign(const aValue: TTextAlign);
Begin
FHorzAlign := aValue;
If FEdit <> Nil Then
   FEdit.SetTextHorzAlign(aValue);
End;

Procedure TNeoEditProxyWindows.SetOnChange(Const aEvent: TProc<String>);
Begin
FOnChange := aEvent;
End;

procedure TNeoEditProxyWindows.SetVAlign(const aValue: TTextAlign);
begin
FVTextAlign := aValue;
If FEdit <> Nil Then
   Begin
   Case aValue of
      TTextAlign.Leading  : FEdit.PropTextSettings.VertAlignLeading;
      TTextAlign.Trailing : FEdit.PropTextSettings.VertAlignTrailing;
      TTextAlign.Center   : FEdit.PropTextSettings.VertAlignCenter;
      End;
   FEdit.InvalidateControl;
   End;
end;

Procedure TNeoEditProxyWindows.SetVisible(Const aValue: Boolean);
Begin
If FEdit <> Nil Then FEdit.Visible(aValue);
End;

Procedure TNeoEditProxyWindows.SetFont(const aFontName: String; const aFontSize, aScale: Single; const aFontWeight: TSkFontWeight);
Begin
If (FFontName <> aFontName) Or (FFontSize <> aFontSize) Or (FScale <> aScale) Or (FFontWeight <> aFontWeight) Then
   Begin
   FFontName   := aFontName;
   FFontSize   := aFontSize;
   FScale      := aScale;
   FFontWeight := aFontWeight;
   SyncTextToNative;
   End;
End;

Procedure TNeoEditProxyWindows.SetMultiline(const aValue: Boolean);
Begin
If FMultiline <> aValue Then
   Begin
   FMultiline := aValue;
   SyncEditMode;
   End;
End;

Procedure TNeoEditProxyWindows.SetMinLines(const aValue: Integer);
Begin
FMinLines := aValue;
End;

Procedure TNeoEditProxyWindows.SetMaxLines(const aValue: Integer);
Begin
FMaxLines := aValue;
End;

Procedure TNeoEditProxyWindows.SetAutoHeight(const aValue: Boolean);
Begin
If FAutoHeight <> aValue Then
   Begin
   FAutoHeight := aValue;
   SyncEditMode;
   End;
End;

Procedure TNeoEditProxyWindows.SetDecorationOffset(Const aValue: Single);
Begin
If aValue > 0 Then FDecorationOffset := aValue;
End;

Function TNeoEditProxyWindows.GetContentHeight: Single;
Var
   LText     : String;
   LTempText : String;
   LTempWrap : Boolean;
Begin
Result := 0;
If FEdit = Nil Then Exit;

LText := FEdit.Text;
If LText = '' Then
   LText := 'W';

LTempText := FEdit.PropTextSettings.PropText;
LTempWrap := FEdit.PropTextSettings.PropWordWrap;
Try
   FEdit.PropTextSettings.PropText := LText;
   If FMultiline Then
      FEdit.PropTextSettings.PropWordWrap := FAutoHeight Or FEdit.PropWordWrap;
   Result := TNeoCoreText.MeasureHeight(FEdit.PropTextSettings, FBounds.Width);
Finally
   FEdit.PropTextSettings.PropText := LTempText;
   FEdit.PropTextSettings.PropWordWrap := LTempWrap;
   End;
End;

Procedure TNeoEditProxyWindows.AdjustAutoHeight;
Var
   LContentH    : Single;
   LNewPropH    : Single;
Begin
If Not FAutoHeight Or Not FMultiline Or (FEdit = Nil) Then Exit;
If FInAdjust                                          Then Exit;
FInAdjust := True;
Try
   LContentH := GetContentHeight;
   
   If FScale <= 0 Then FScale := 1;
   LNewPropH := LContentH + FDecorationOffset;
   
   If (LNewPropH < FOwner.PropHeight) And (Abs(LNewPropH - FOwner.PropHeight) < 2) Then
      Exit;
      
   If Assigned(FOwner) And (Abs(LNewPropH - FOwner.PropHeight) > 0.5) Then
      FOwner.PropHeight := LNewPropH;
Finally
   FInAdjust := False;
   End;
End;

Procedure TNeoEditProxyWindows.OpenKeyboard;
Begin
End;

Procedure TNeoEditProxyWindows.CloseKeyboard;
Begin
End;

End.
