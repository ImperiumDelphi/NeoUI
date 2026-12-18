Unit NeoUI.Edit.Windows;

Interface

Uses
   System.Classes, System.SysUtils, System.Types, System.UITypes, System.Math,
   FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Platform,
   System.Rtti,

   System.Generics.Collections,
   System.StrUtils,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.TouchManager,
   NeoUI.CoreText,
   NeoUI.Edit.Windows.Cursor,
   NeoUI.WidgetBase;

Type
   TNeoEditUndoState = Record
      Text : String;
      FX   : Integer;
      FY   : Integer;
   End;

   TNeoWindowsEdit = Class(TNeoCoreText, INeoKeyBoard, INeoFocusable, INeoTouch)
   Private
      { INeoFocusable }
      FFocused        : Boolean;
      FTabStop        : Boolean;
      FTabOrder       : Integer;
      FCursorHeight   : Single;
      FLineHeight     : Single;
      FWordWrap       : Boolean;
      FCaretUpstream  : Boolean;
      { Elementos Internos }
      FIniSelX        : Integer;
      FIniSelY        : Integer;
      FFinSelX        : Integer;
      FFinSelY        : Integer;
      FSelColor       : TAlphaColor;
      FCursorPosition : Integer;
      FX              : Integer;
      FY              : Integer;
      { Scroll Horizontal e Vertical }
      FScrollOffsetX  : Single;
      FScrollOffsetY  : Single;
      FIsDragging     : Boolean;
      FUndoStack      : TList<TNeoEditUndoState>;
      FOnKillFocus    : TProc;
      FOnChange       : TProc;
      { TextPrompt }
      FTextPrompt     : String;
      FPromptColor    : TAlphaColor;
      FPromptOpacity  : Single;
      FPromptAniID    : Integer;
      FPromptDef      : TNeoTextDefinitions;
      FPromptPara     : ISkParagraph;
      FPromptKey      : String;
      FBodyPara       : ISkParagraph;
      FBodyKey        : String;
      FMeasurePara    : ISkParagraph;
      FMeasureKey     : String;
      FSelPaint       : ISkPaint;
      Function  ParaKey(Const aText : String; aWrap : Boolean) : String;
      Function  BuildParagraph(Const aText : String; aWrap : Boolean) : ISkParagraph;
      Procedure UpdatePromptAnimation(aInstant: Boolean = False);
      Function  GetVOffset(aParaHeight: Single): Single;
      Function  GetTextPaintHeight : Single;
      Function  GetContentVOffset : Single;
      Function  GetTextHOffset(Const aLineWidth : Single) : Single;
      Procedure UpdateCursorLayout;
      Procedure UpdateCursorPos;
      Procedure EnsureCursorVisible;
      Function  GetPropText: String;

      { Mouse/Touch Interaction }
      Procedure MouseToTextPos(aX, aY: Single; Out aCol, aLine: Integer);
      Procedure GlobalIndexToPos(aIndex: Integer; Out aCol, aLine: Integer);

      { Seleção e Undo }
      Procedure SaveUndoState;
      Procedure Undo;
      
      Function  HasSelection: Boolean;
      Procedure ClearSelection;
      Procedure DeleteSelection(aSaveUndo: Boolean = True);
      Procedure NormalizedSelection(Out aStartX, aStartY, aEndX, aEndY: Integer);
      Function  ColToPixelX(aLine, aCol: Integer): Single;
      Function  LayoutText: String;
      Function  CharIndexAt(aCol, aLine: Integer): Integer;
      Procedure PosFromLayoutIndex(aIndex: Integer; Out aCol, aLine: Integer);
      Function  Utf8Count(Const aText: String; aChars: Integer): Integer;
      Function  CharsFromUtf8(Const aText: String; aBytes: Integer): Integer;
      Function  EditParagraph: ISkParagraph;
      Function  CaretInParagraph(Out aX, aY, aW, aH: Single): Boolean;
      Procedure MoveVisualLine(aDown: Boolean);
      Procedure MoveVisualEdge(aEnd: Boolean);
      Function  ContentExceedsViewport : Boolean;
      Function  GetMaxScrollOffsetY : Single;
      Procedure ClampScrollOffsetY;
   Protected
      { Text e Selection }
      FMultiline  : Boolean;
      FMLText     : TStringList;
      FAutoHeight : Boolean;
      Procedure SetPropText(const aValue: String);
      Procedure SetPropMultiline(const aValue: Boolean);
      Procedure SetPropWordWrap(const aValue: Boolean);
      Procedure SetPropAutoHeight(const aValue: Boolean);

      { INeoFocusable }
      Function  GetFocused : Boolean;

      { Rendering Pipeline }
      Procedure Resize; Override;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure Paint(const aCanvas: ISkCanvas); Override;
      Procedure PaintMidground(Const aCanvas: ISkCanvas); Override;
      Procedure PaintForeground(Const aCanvas: ISkCanvas); Override;

      { INeoTouch }
      Function  TouchControl : TNeoTouchControl;
      Procedure MouseEvent   (aType : TNeoTouchType; aX, aY : Single);

      { INeoKeyBoard }
      Procedure KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
      Procedure KeyUp(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
   Public
      Constructor Create; Override;
      Destructor Destroy; Override;

      Procedure SetFocus;
      Procedure KillFocus;
      Function  CanFocus   : Boolean; Override;
      Function TextFont : TNeoTextDefBuilder<TNeoWindowsEdit>;

      Function Text(const aValue: String): TNeoWindowsEdit; Overload;
      Function Text: String; Overload;

      Function Multiline(const aValue: Boolean): TNeoWindowsEdit;
      Function WordWrap(const aValue: Boolean): TNeoWindowsEdit;
      Function AutoHeight(const aValue: Boolean): TNeoWindowsEdit;

      Procedure SetKillFocus(aProc : TProc);
      Procedure SetOnChange(aProc : TProc);
      Function  IsEmbeddedInISEdit : Boolean;
      Procedure EnterEditingMode;
      Function Focused(const aValue: Boolean): TNeoWindowsEdit;
      Function TabStop(const aValue: Boolean): TNeoWindowsEdit;
      Function TabOrder(const aValue: Integer): TNeoWindowsEdit;

      { Seleção - Fluent API }
      Function SelStart(aX, aY: Integer): TNeoWindowsEdit;
      Function SelEnd(aX, aY: Integer): TNeoWindowsEdit;
      Function SelColor(aColor: TAlphaColor): TNeoWindowsEdit;

      { TextPrompt }
      Function TextPrompt(const aValue: String): TNeoWindowsEdit;
      Function PromptColor(const aValue: TAlphaColor): TNeoWindowsEdit;

      { Clipboard }
      Procedure Copy;
      Procedure Cut;
      Procedure Paste;
      Procedure SelectAll;
      Procedure PlaceCaret(aIndex: Integer);
      Procedure ReadSelection(Out aStart, aLength: Integer);
      Procedure SetTextSelection(aStart, aLength: Integer);
      Procedure SetTextHorzAlign(aAlign: TTextAlign);

      Procedure SyncScrollViewport;

      { Propriedades }
      Property PropText       : String       Read GetPropText Write SetPropText;
      Property PropWordWrap   : Boolean      Read FWordWrap   Write SetPropWordWrap;
      Property PropAutoHeight : Boolean      Read FAutoHeight Write SetPropAutoHeight;
      Property PropFocused    : Boolean      Read GetFocused;
   End;

Implementation

Uses System.Character, Winapi.Windows, NeoUI.Ani;

Function GetKeyShiftState: TShiftState;
Begin
Result := [];
If GetKeyState(VK_SHIFT) < 0 Then Include(Result, ssShift);
If GetKeyState(VK_CONTROL) < 0 Then Include(Result, ssCtrl);
If GetKeyState(VK_MENU) < 0 Then Include(Result, ssAlt);
End;

Function TNeoWindowsEdit.GetVOffset(aParaHeight: Single): Single;
Begin
Result := 0;
If (PropTextSettings = Nil) Or (PropHeight <= 0) Then Exit;
If FMultiline And (aParaHeight > PropHeight) Then Exit;

Case PropTextSettings.PropVertAlign Of
   TTextAlign.Center:   Result := (PropHeight - aParaHeight) / 2;
   TTextAlign.Trailing: Result := PropHeight - aParaHeight;
   End;
If Result < 0 Then Result := 0;
End;

Function TNeoWindowsEdit.ParaKey(Const aText : String; aWrap : Boolean) : String;
Begin
Result := aText + '|' + aWrap.ToString(TUseBoolStrs.True) + '|' +
   PropWidth.ToString + '|' + PropTextSettings.PropFontSize.ToString + '|' +
   Integer(PropTextSettings.PropFontColor).ToString + '|' +
   Ord(PropTextSettings.PropFontWeight).ToString + '|' +
   PropTextSettings.PropFontFamily + '|' +
   Ord(PropTextSettings.PropFontSlant).ToString + '|' +
   PropTextSettings.PropMaxLines.ToString;
End;

Function TNeoWindowsEdit.BuildParagraph(Const aText : String; aWrap : Boolean) : ISkParagraph;
Var
   LSaved : String;
   LWrap  : Boolean;
Begin
Result := Nil;
If (PropTextSettings = Nil) Or (PropWidth <= 0) Then Exit;
LSaved := PropTextSettings.PropText;
LWrap  := PropTextSettings.PropWordWrap;
PropTextSettings.PropText := aText;
PropTextSettings.PropWordWrap := aWrap;
Try
   Result := TNeoCoreText.CreateParagraph(PropTextSettings, PropWidth);
Finally
   PropTextSettings.PropText := LSaved;
   PropTextSettings.PropWordWrap := LWrap;
   End;
End;

Function TNeoWindowsEdit.GetTextPaintHeight : Single;
Var
   LText  : String;
   LWrap  : Boolean;
   LKey   : String;
   LBreak : Integer;
Begin
If (PropWidth <= 0) Or (PropHeight <= 0) Then
   Exit(0);
If FMultiline Then
   LText := LayoutText
Else
   Begin
   { Uma linha só. A quebra extra do TStringList não pode aumentar a altura. }
   LText := FMLText.Text.Replace(#13#10, #10).Replace(#13, #10);
   LBreak := LText.IndexOf(#10);
   If LBreak >= 0 Then
      LText := LText.Substring(0, LBreak);
   End;
If LText = '' Then
   LText := FTextPrompt;
If LText = '' Then
   Exit(FLineHeight);
LWrap := FMultiline And FWordWrap;
LKey  := ParaKey(LText, LWrap);
If (FBodyPara <> Nil) And (LKey = FBodyKey) Then
   Exit(FBodyPara.Height);
If (FMeasurePara = Nil) Or (LKey <> FMeasureKey) Then
   Begin
   FMeasureKey  := LKey;
   FMeasurePara := BuildParagraph(LText, LWrap);
   End;
If FMeasurePara <> Nil Then
   Result := FMeasurePara.Height
Else
   Result := FLineHeight;
End;

Function TNeoWindowsEdit.GetContentVOffset : Single;
Begin
If (PropTextSettings = Nil) Or (PropHeight <= 0) Then
   Exit(0);
Result := GetVOffset(GetTextPaintHeight);
End;

Function TNeoWindowsEdit.ContentExceedsViewport : Boolean;
Begin
If Not FMultiline Then
   Exit(False);
If PropHeight <= 0 Then
   Exit(False);
Result := GetTextPaintHeight > PropHeight + 0.5;
End;

Function TNeoWindowsEdit.GetMaxScrollOffsetY : Single;
Begin
Result := 0;
If PropHeight <= 0 Then Exit;
Result := GetTextPaintHeight - PropHeight;
If Result < 0 Then Result := 0;
End;

Procedure TNeoWindowsEdit.ClampScrollOffsetY;
Var
   LMax : Single;
Begin
LMax := GetMaxScrollOffsetY;
If FScrollOffsetY > LMax Then
   FScrollOffsetY := LMax;
If FScrollOffsetY < 0 Then
   FScrollOffsetY := 0;
End;

Procedure TNeoWindowsEdit.SyncScrollViewport;
Begin
If (PropTextSettings = Nil) Or (PropWidth <= 0) Or (PropHeight <= 0) Then Exit;
If WindowsCursor.Parent <> Self Then Exit;
UpdateCursorLayout;
EnsureCursorVisible;
UpdateCursorPos;
InvalidateControl;
End;

{ TNeoWindowsEdit }

Constructor TNeoWindowsEdit.Create;
Begin
FMLText         := TStringList.Create;
FMLText.Add('');
FUndoStack      := TList<TNeoEditUndoState>.Create;
Inherited Create;
FTextPrompt     := '';
FPromptColor    := TAlphaColors.Silver;
FPromptOpacity  := 1.0;
FPromptDef      := TNeoTextDefinitions.Create(Nil);
FPromptDef.VertAlignLeading;
FSelPaint       := TSkPaint.Create(TSkPaintStyle.Fill);
FSelPaint.AntiAlias := False;
PropTextSettings.VertAlignLeading;
{ Single-line começa com MaxLines 1. Sem isso, o LineBreak do TStringList vira
  uma segunda linha e o centro vertical sobe em relação ao texto do widget. }
PropTextSettings.PropMaxLines := 1;
FFocused        := False;
FTabStop        := True;
FX              := 0;
FY              := 0;
FIniSelX        := -1;
FIniSelY        := 0;
FFinSelX        := 0;
FFinSelY        := 0;
FSelColor       := $553399FF;
FCursorPosition := 0;
FScrollOffsetX  := 0;
FScrollOffsetY  := 0;
FLineHeight     := 0;
FWordWrap       := False;
FCaretUpstream  := False;
FIsDragging     := False;
PropHitTest     := True;
name('Windows Edit');
Width(160);
Height(24);
End;

Destructor TNeoWindowsEdit.Destroy;
Begin
TouchManager.Unsubscribe(Self);
TouchManager.UnsubscribeKeyboard(Self);
FMLText.Free;
If FFocused Then KillFocus;
TNeoAnimator.CancelAnimation(FPromptAniID);
FPromptPara  := Nil;
FBodyPara    := Nil;
FMeasurePara := Nil;
FPromptDef.Free;
FSelPaint   := Nil;
FUndoStack.Free;
Inherited;
End;

Function TNeoWindowsEdit.IsEmbeddedInISEdit : Boolean;
Begin
Result := (Parent <> Nil) And Supports(Parent, INeoEditSupport);
End;

Procedure TNeoWindowsEdit.EnterEditingMode;
Begin
If FFocused Then Exit;
FFocused := True;
HitTest(True);
Child(WindowsCursor);
WindowsCursor.Show;
If FMultiline Then
   FScrollOffsetX := 0;
UpdateCursorLayout;
TouchManager.SubscribeKeyboard(Self);
TouchManager.Subscribe(Self);
InvalidateControl;
End;

Procedure TNeoWindowsEdit.SetFocus;
Begin
If IsEmbeddedInISEdit Then
   Begin
   EnterEditingMode;
   Exit;
   End;

If TouchManager.FocusedControl <> Self Then
   Begin
   TouchManager.SetFocus(Self);
   Exit;
   End;

EnterEditingMode;
End;

procedure TNeoWindowsEdit.SetKillFocus(aProc: TProc);
begin
FOnKillFocus := aProc;
end;

procedure TNeoWindowsEdit.SetOnChange(aProc: TProc);
begin
FOnChange := aProc;
end;

Procedure TNeoWindowsEdit.KillFocus;
Begin
FFocused := False;
HitTest(False);
FUndoStack.Clear;
WindowsCursor.Hide;
TouchManager.UnsubscribeKeyboard(Self);
TouchManager.Unsubscribe        (Self);
RemoveChild(WindowsCursor);
If Assigned(FOnKillFocus) Then FonKillFocus;
End;

Function TNeoWindowsEdit.CanFocus: Boolean;
Begin
Result := FTabStop And IsVisible And PropEnabled;
End;

Function TNeoWindowsEdit.GetFocused: Boolean;
Begin
Result := FFocused;
End;

function TNeoWindowsEdit.GetPropText: String;
Var
   I: Integer;
begin
   Result := '';
   For I := 0 To FMLText.Count - 1 Do
   Begin
      Result := Result + FMLText[I];
      If I < FMLText.Count - 1 Then
         Result := Result + sLineBreak;
   End;
end;

Function TNeoWindowsEdit.TextFont: TNeoTextDefBuilder<TNeoWindowsEdit>;
Begin
Result := TNeoTextDefBuilder<TNeoWindowsEdit>.Create(Self, PropTextSettings);
End;

Function TNeoWindowsEdit.Text(const aValue: String): TNeoWindowsEdit;
Begin
SetPropText(aValue);
Result := Self;
End;

Function TNeoWindowsEdit.Text: String;
Begin
Result := GetPropText;
End;

Procedure TNeoWindowsEdit.SetPropText(const aValue: String);
Begin
If FMLText.text <> aValue Then
   Begin
   FMLText.Text              := aValue;
   If FMLText.Count = 0 Then
      FMLText.Add('');
   PropTextSettings.PropText := aValue;
   FCursorPosition           := FMLText.Text.Length;
   FScrollOffsetX            := 0;
   FScrollOffsetY            := 0;
   UpdateCursorLayout;
   UpdatePromptAnimation(True);
   InvalidateControl;
   If Assigned(FOnChange) Then FOnChange;
   End;
End;

Function TNeoWindowsEdit.Multiline(const aValue: Boolean): TNeoWindowsEdit;
Begin
SetPropMultiline(aValue);
Result := Self;
End;

Function TNeoWindowsEdit.WordWrap(const aValue: Boolean): TNeoWindowsEdit;
Begin
SetPropWordWrap(aValue);
Result := Self;
End;

Function TNeoWindowsEdit.AutoHeight(const aValue: Boolean): TNeoWindowsEdit;
Begin
SetPropAutoHeight(aValue);
Result := Self;
End;

Procedure TNeoWindowsEdit.SetPropMultiline(const aValue: Boolean);
Begin
If FMultiline <> aValue Then
   Begin
   FMultiline := aValue;
   If FMultiline Then
      Begin
      FWordWrap := True;
      FScrollOffsetX := 0;
      End;
   InvalidateControl;
   End;
{ Sempre, inclusive quando já era single-line: o construtor e o SyncEditMode
  não passavam por aqui se o flag não mudava, e MaxLines ficava 0. }
If FMultiline Then
   PropTextSettings.PropMaxLines := 0
Else
   PropTextSettings.PropMaxLines := 1;
End;

Procedure TNeoWindowsEdit.SetPropWordWrap(const aValue: Boolean);
Begin
If FWordWrap <> aValue Then
   Begin
   FWordWrap := aValue;
   InvalidateControl;
   End;
End;

Procedure TNeoWindowsEdit.SetPropAutoHeight(const aValue: Boolean);
Begin
If FAutoHeight <> aValue Then
   Begin
   FAutoHeight := aValue;
   InvalidateControl; // O cálculo real do Height virá depois na medição do Paragraph
   End;
End;

Procedure TNeoWindowsEdit.Resize;
Begin
Inherited;
If (PropTextSettings = Nil) Or (PropWidth <= 0) Or (PropHeight <= 0) Then Exit;
If FMultiline Then
   FScrollOffsetX := 0;
If FAutoHeight And FMultiline And Not ContentExceedsViewport Then
   FScrollOffsetY := 0;
If WindowsCursor.Parent = Self Then
   SyncScrollViewport;
End;

Procedure TNeoWindowsEdit.UpdateCursorPos;
Var
   LTemp  : String;
   LWidth : Single;
   LY     : Single;
   LShift : Single;
   LX, LCaretY, LW, LH : Single;
Begin
If (PropTextSettings = Nil) Or (PropWidth <= 0) Or (PropHeight <= 0) Then Exit;

LTemp                     := PropTextSettings.PropText;
PropTextSettings.PropText := 'W';
FLineHeight               := TNeoCoreText.MeasureHeight(PropTextSettings, PropWidth);
PropTextSettings.PropText := LTemp;
If FLineHeight <= 0 Then FLineHeight := 20;
FCursorHeight := Max(2.0, FLineHeight - 4.0);
WindowsCursor.Height(FCursorHeight);

If FWordWrap And FMultiline And CaretInParagraph(LX, LCaretY, LW, LH) Then
   Begin
   If WindowsCursor.PropCursorType = TNeoCursorType.ctReplace Then
      WindowsCursor.Width(Max(8, LW));
   WindowsCursor.X(LX - FScrollOffsetX).Y(LCaretY - FScrollOffsetY + GetContentVOffset);
   Exit;
   End;

If (FMLText.Count = 0) Or ((FMLText.Count = 1) And (FMLText[0] = '')) Then
   Begin
   WindowsCursor.X(GetTextHOffset(0)).Y(GetContentVOffset + 2);
   Exit;
   End;
If WindowsCursor.PropCursorType = TNeoCursorType.ctReplace Then
   Begin
   LTemp                     := PropTextSettings.PropText;
   PropTextSettings.PropText := FMLText[FY].Chars[FX];
   LWidth                    := TNeoCoreText.MeasureWidth (PropTextSettings, PropWidth) + 2;
   If LWidth = 0 Then LWidth := 8;
   PropTextSettings.PropText := LTemp;
   LY                        := (FY+1) * FLineHeight - 4 - FScrollOffsetY;
   WindowsCursor.Width(LWidth);
   End
Else
   Begin
   LY := (FY * FLineHeight) + 2 - FScrollOffsetY + GetContentVOffset;
   End;
PropTextSettings.Text(FMLText[FY].Substring(0, FX));
LWidth := TNeoCoreText.MeasureWidth (PropTextSettings, PropWidth);
If (PropTextSettings.PropHorzAlign = TTextAlign.Trailing) Or
   (PropTextSettings.PropHorzAlign = TTextAlign.Center) Then
   Begin
   LTemp := PropTextSettings.PropText;
   PropTextSettings.PropText := FMLText[FY];
   LShift := GetTextHOffset(TNeoCoreText.MeasureWidth(PropTextSettings, PropWidth));
   PropTextSettings.PropText := LTemp;
   LWidth := LWidth + LShift;
   End;
If WindowsCursor.PropCursorType = TNeoCursorType.ctReplace Then
   WindowsCursor.X(LWidth - 1 - FScrollOffsetX).Y(LY)
Else
   WindowsCursor.X(LWidth - FScrollOffsetX).Y(LY);
End;

Procedure TNeoWindowsEdit.UpdateCursorLayout;
Var
   LHeight : Single;
   LWidth  : Single;
   LTemp   : String;
Begin
If (PropTextSettings = Nil) Or (PropWidth <= 0) Or (PropHeight <= 0) Then Exit;
If WindowsCursor.Parent <> Self Then Exit;
LTemp                     := PropTextSettings.PropText;
PropTextSettings.PropText := 'W';
FLineHeight               := TNeoCoreText.MeasureHeight(PropTextSettings, PropWidth);
FCursorHeight             := Max(2.0, FLineHeight - 4.0);
If WindowsCursor.PropCursorType = TNeoCursorType.ctReplace Then
   Begin
   LWidth  := TNeoCoreText.MeasureWidth (PropTextSettings, PropWidth);
   LHeight := 4;
   End
Else
   Begin
   LWidth  := 2;
   LHeight := FCursorHeight;
   End;
PropTextSettings.PropText := LTemp;
WindowsCursor
   .Height(LHeight)
   .Width(LWidth);
UpdateCursorPos;
End;

Procedure TNeoWindowsEdit.EnsureCursorVisible;
Var
   LCursorTop    : Single;
   LCursorBottom : Single;
   LCursorPixelX : Single;
   LCaretW       : Single;
   LCaretH       : Single;
Begin
If FLineHeight <= 0 Then Exit;

{ Multiline nunca tem scroll horizontal — linhas quebram na largura útil }
If FMultiline Then
   Begin
   FScrollOffsetX := 0;
   If FWordWrap And CaretInParagraph(LCursorPixelX, LCursorTop, LCaretW, LCaretH) Then
      Begin
      If FAutoHeight And Not ContentExceedsViewport Then
         Begin
         FScrollOffsetY := 0;
         Exit;
         End;
      If LCursorTop < FScrollOffsetY Then
         FScrollOffsetY := LCursorTop;
      If LCursorTop + LCaretH > (FScrollOffsetY + PropHeight) Then
         FScrollOffsetY := LCursorTop + LCaretH - PropHeight;
      ClampScrollOffsetY;
      Exit;
      End;
   End
Else
   Begin
   LCursorPixelX := ColToPixelX(FY, FX);
   If LCursorPixelX < FScrollOffsetX Then
      FScrollOffsetX := LCursorPixelX;
   If LCursorPixelX > (FScrollOffsetX + PropWidth - 2) Then
      FScrollOffsetX := LCursorPixelX - PropWidth + 2;
   FScrollOffsetX := Max(0, FScrollOffsetX);
   End;

{ AutoHeight sem estouro: o container cresce; com MaxHeight o conteúdo faz scroll }
If FAutoHeight And FMultiline And Not ContentExceedsViewport Then
   Begin
   FScrollOffsetY := 0;
   Exit;
   End;

{ Scroll Vertical }
LCursorTop    := FY * FLineHeight;
LCursorBottom := LCursorTop + FLineHeight;

{ Se o cursor está acima da janela visível, scroll para cima }
If LCursorTop < FScrollOffsetY Then
   FScrollOffsetY := LCursorTop;

{ Se o cursor está abaixo da janela visível, scroll para baixo }
If LCursorBottom > (FScrollOffsetY + PropHeight) Then
   FScrollOffsetY := LCursorBottom - PropHeight;

ClampScrollOffsetY;
End;

Function TNeoWindowsEdit.HasSelection: Boolean;
Begin
Result := FIniSelX >= 0;
End;

Procedure TNeoWindowsEdit.ClearSelection;
Begin
FIniSelX := -1;
FIniSelY := 0;
FFinSelX := 0;
FFinSelY := 0;
InvalidateControl;
End;

Procedure TNeoWindowsEdit.SaveUndoState;
Var
   LState: TNeoEditUndoState;
Begin
   If (FUndoStack.Count > 0) And (FUndoStack.Last.Text = FMLText.Text) Then 
      Exit; 

   If FUndoStack.Count >= 10 Then
      FUndoStack.Delete(0);
      
   LState.Text := FMLText.Text;
   LState.FX   := FX;
   LState.FY   := FY;
   FUndoStack.Add(LState);
End;

Procedure TNeoWindowsEdit.Undo;
Var
   LState: TNeoEditUndoState;
Begin
   If FUndoStack.Count > 0 Then
   Begin
      LState := FUndoStack.Last;
      FUndoStack.Delete(FUndoStack.Count - 1);
      
      FMLText.Text := LState.Text;
      If FMLText.Count = 0 Then
         FMLText.Add('');
      FX := LState.FX;
      FY := LState.FY;
      
      PropTextSettings.PropText := FMLText.Text;
      ClearSelection;
      
      EnsureCursorVisible;
      UpdateCursorPos;
      InvalidateControl;
   End;
End;

Procedure TNeoWindowsEdit.DeleteSelection(aSaveUndo: Boolean = True);
Var
   LStartX, LStartY, LEndX, LEndY : Integer;
   LTopStr, LBotStr : String;
   I : Integer;
Begin
If Not HasSelection Then Exit;
If FMLText.Count = 0 Then
   Begin
   ClearSelection;
   Exit;
   End;
If aSaveUndo Then SaveUndoState;

NormalizedSelection(LStartX, LStartY, LEndX, LEndY);

If LStartY = LEndY Then
   Begin
   FMLText[LStartY] := FMLText[LStartY].Remove(LStartX, LEndX - LStartX);
   End
Else
   Begin
   LTopStr := FMLText[LStartY].Substring(0, LStartX);
   LBotStr := FMLText[LEndY].Substring(LEndX);
   
   FMLText[LStartY] := LTopStr + LBotStr;
   
   For I := LEndY DownTo LStartY + 1 Do
      FMLText.Delete(I);
   End;

FY := LStartY;
FX := LStartX;
FCaretUpstream := False;
ClearSelection;
UpdatePromptAnimation;
End;

Procedure TNeoWindowsEdit.NormalizedSelection(Out aStartX, aStartY, aEndX, aEndY: Integer);
Begin
If (FIniSelY < FFinSelY) Or
   ((FIniSelY = FFinSelY) And (FIniSelX <= FFinSelX)) Then
   Begin
   aStartX := FIniSelX;  aStartY := FIniSelY;
   aEndX   := FFinSelX;  aEndY   := FFinSelY;
   End
Else
   Begin
   aStartX := FFinSelX;  aStartY := FFinSelY;
   aEndX   := FIniSelX;  aEndY   := FIniSelY;
   End;
End;

Function TNeoWindowsEdit.ColToPixelX(aLine, aCol: Integer): Single;
Var
   LTemp : String;
Begin
Result := 0;
If FMLText.IsEmpty Then exit;
LTemp                     := PropTextSettings.PropText;
PropTextSettings.PropText := FMLText[aLine].Substring(0, aCol);
Result                    := TNeoCoreText.MeasureWidth(PropTextSettings, PropWidth);
PropTextSettings.PropText := LTemp;
End;

Function TNeoWindowsEdit.LayoutText: String;
Begin
Result := GetPropText.Replace(#13#10, #10).Replace(#13, #10);
End;

Function TNeoWindowsEdit.CharIndexAt(aCol, aLine: Integer): Integer;
Var
   I : Integer;
Begin
Result := 0;
If FMLText.Count = 0 Then Exit;
If aLine < 0 Then aLine := 0;
If aLine >= FMLText.Count Then aLine := FMLText.Count - 1;
For I := 0 To aLine - 1 Do
   Result := Result + FMLText[I].Length + 1;
If aCol < 0 Then aCol := 0;
If aCol > FMLText[aLine].Length Then aCol := FMLText[aLine].Length;
Result := Result + aCol;
End;

Procedure TNeoWindowsEdit.PosFromLayoutIndex(aIndex: Integer; Out aCol, aLine: Integer);
Var
   I, LLen, LCur : Integer;
Begin
LCur := 0;
For I := 0 To FMLText.Count - 1 Do
   Begin
   LLen := FMLText[I].Length;
   If aIndex <= LCur + LLen Then
      Begin
      aLine := I;
      aCol  := aIndex - LCur;
      Exit;
      End;
   LCur := LCur + LLen + 1;
   End;
aLine := FMLText.Count - 1;
If aLine < 0 Then aLine := 0;
If FMLText.Count > 0 Then
   aCol := FMLText[aLine].Length
Else
   aCol := 0;
End;

Function TNeoWindowsEdit.Utf8Count(Const aText: String; aChars: Integer): Integer;
Begin
If aChars <= 0 Then Exit(0);
If aChars >= Length(aText) Then
   Result := TEncoding.UTF8.GetByteCount(aText)
Else
   Result := TEncoding.UTF8.GetByteCount(System.Copy(aText, 1, aChars));
End;

Function TNeoWindowsEdit.CharsFromUtf8(Const aText: String; aBytes: Integer): Integer;
Var
   LLow, LHigh, LMid, LLen : Integer;
Begin
If aBytes <= 0 Then Exit(0);
LLow  := 0;
LHigh := Length(aText);
While LLow < LHigh Do
   Begin
   LMid := (LLow + LHigh + 1) Div 2;
   LLen := TEncoding.UTF8.GetByteCount(System.Copy(aText, 1, LMid));
   If LLen <= aBytes Then
      LLow := LMid
   Else
      LHigh := LMid - 1;
   End;
Result := LLow;
End;

Function TNeoWindowsEdit.EditParagraph: ISkParagraph;
Var
   LText : String;
   LWrap : Boolean;
   LKey  : String;
Begin
Result := Nil;
If (PropTextSettings = Nil) Or (PropWidth <= 0) Then Exit;
LText := LayoutText;
LWrap := FWordWrap And FMultiline;
LKey  := ParaKey(LText, LWrap);
If (FBodyPara = Nil) Or (LKey <> FBodyKey) Then
   Begin
   FBodyKey  := LKey;
   FBodyPara := BuildParagraph(LText, LWrap);
   End;
Result := FBodyPara;
End;

Function TNeoWindowsEdit.CaretInParagraph(Out aX, aY, aW, aH: Single): Boolean;
Var
   LPara   : ISkParagraph;
   LText   : String;
   LChars  : Integer;
   LUtf8   : Integer;
   LOther  : Integer;
   LBoxes  : TArray<TSkTextBox>;
   LUsePrev: Boolean;
Begin
aX := 0;
aY := 0;
aW := 2;
aH := FCursorHeight;
Result := False;
LText := LayoutText;
If LText = '' Then Exit;
LPara := EditParagraph;
If LPara = Nil Then Exit;
LChars := CharIndexAt(FX, FY);
LUtf8  := Utf8Count(LText, LChars);
LUsePrev := FCaretUpstream And (LChars > 0) And (LText[LChars] <> #10);
If LUsePrev Or (LChars >= Length(LText)) Then
   Begin
   If LChars <= 0 Then Exit;
   LOther := Utf8Count(LText, LChars - 1);
   LBoxes := LPara.GetRectsForRange(LOther, LUtf8, TSkRectHeightStyle.Tight, TSkRectWidthStyle.Tight);
   If Length(LBoxes) = 0 Then Exit;
   aX := LBoxes[High(LBoxes)].Rect.Right;
   aY := LBoxes[High(LBoxes)].Rect.Top;
   aW := Max(2, LBoxes[High(LBoxes)].Rect.Width);
   aH := Max(2, LBoxes[High(LBoxes)].Rect.Height);
   Result := True;
   Exit;
   End;
LOther := Utf8Count(LText, LChars + 1);
LBoxes := LPara.GetRectsForRange(LUtf8, LOther, TSkRectHeightStyle.Tight, TSkRectWidthStyle.Tight);
If Length(LBoxes) = 0 Then Exit;
aX := LBoxes[0].Rect.Left;
aY := LBoxes[0].Rect.Top;
aW := Max(2, LBoxes[0].Rect.Width);
aH := Max(2, LBoxes[0].Rect.Height);
Result := True;
End;

Procedure TNeoWindowsEdit.MoveVisualLine(aDown: Boolean);
Var
   LX, LY, LW, LH : Single;
   LPara : ISkParagraph;
   LText : String;
   LHit  : TSkPositionAffinity;
   LChars: Integer;
Begin
FCaretUpstream := False;
If Not (FWordWrap And FMultiline) Or Not CaretInParagraph(LX, LY, LW, LH) Then
   Begin
   If FMLText.Count = 0 Then Exit;
   If aDown Then
      Inc(FY)
   Else
      Dec(FY);
   If FY < 0 Then FY := 0;
   If FY >= FMLText.Count Then FY := FMLText.Count - 1;
   If FX > FMLText[FY].Length Then
      FX := FMLText[FY].Length;
   Exit;
   End;
If aDown Then
   LY := LY + LH + (LH * 0.5)
Else
   LY := LY - (LH * 0.5);
If LY < 0 Then
   Begin
   FX := 0;
   FY := 0;
   Exit;
   End;
LPara := EditParagraph;
LText := LayoutText;
If (LPara = Nil) Or (LY >= LPara.Height) Then
   Begin
   FY := Max(0, FMLText.Count - 1);
   If FMLText.Count > 0 Then
      FX := FMLText[FY].Length;
   Exit;
   End;
LHit   := LPara.GetGlyphPositionAtCoordinate(LX, LY);
LChars := CharsFromUtf8(LText, LHit.Position);
PosFromLayoutIndex(LChars, FX, FY);
End;

Procedure TNeoWindowsEdit.MoveVisualEdge(aEnd: Boolean);
Var
   LPara    : ISkParagraph;
   LMetrics : TArray<TSkMetrics>;
   LText    : String;
   LChars   : Integer;
   LUtf8    : Integer;
   I, LLine : Integer;
Begin
If Not (FWordWrap And FMultiline) Then
   Begin
   If aEnd And (FMLText.Count > 0) Then
      FX := FMLText[FY].Length
   Else
      FX := 0;
   FCaretUpstream := False;
   Exit;
   End;
LText := LayoutText;
LPara := EditParagraph;
If (LPara = Nil) Or (LText = '') Then
   Begin
   FX := 0;
   FCaretUpstream := False;
   Exit;
   End;
LChars   := CharIndexAt(FX, FY);
LUtf8    := Utf8Count(LText, LChars);
LMetrics := LPara.LineMetrics;
If Length(LMetrics) = 0 Then Exit;
LLine := High(LMetrics);
For I := 0 To High(LMetrics) Do
   If (LUtf8 >= Integer(LMetrics[I].StartIndex)) And
      (LUtf8 < Integer(LMetrics[I].EndIncludingNewline)) Then
      Begin
      LLine := I;
      If FCaretUpstream And (I > 0) And (LUtf8 = Integer(LMetrics[I].StartIndex)) Then
         LLine := I - 1;
      Break;
      End;
If aEnd Then
   Begin
   PosFromLayoutIndex(CharsFromUtf8(LText, Integer(LMetrics[LLine].EndIndex)), FX, FY);
   FCaretUpstream := True;
   End
Else
   Begin
   PosFromLayoutIndex(CharsFromUtf8(LText, Integer(LMetrics[LLine].StartIndex)), FX, FY);
   FCaretUpstream := False;
   End;
End;

Function TNeoWindowsEdit.TouchControl: TNeoTouchControl;
Begin
Result := TNeoTouchControl.tcManual;
End;

Procedure TNeoWindowsEdit.MouseEvent(aType: TNeoTouchType; aX, aY: Single);
Var
   LCol, LLine: Integer;
   LShift: TShiftState;
Begin
LShift := GetKeyShiftState;
 
Case aType Of
   TNeoTouchType.ttDown:
      Begin
      MouseToTextPos(aX, aY, LCol, LLine);
      FX := LCol;
      FY := LLine;
      UpdateCursorPos;
      
      If Not (ssShift In LShift) Then
         Begin
         ClearSelection;
         FIniSelX := FX;
         FIniSelY := FY;
         FFinSelX := FX;
         FFinSelY := FY;
         End
      Else
         Begin
         If Not HasSelection Then
            Begin
            FIniSelX := FX;
            FIniSelY := FY;
            End;
         FFinSelX := FX;
         FFinSelY := FY;
         End;
      FIsDragging := True;
      InvalidateControl;
      End;
 
   TNeoTouchType.ttMove:
      Begin
      If FIsDragging Then
         Begin
         { Auto-Scroll Vertical }
         If aY < 0 Then
            FScrollOffsetY := Max(0, FScrollOffsetY - FLineHeight)
         Else If aY > PropHeight Then
            FScrollOffsetY := FScrollOffsetY + FLineHeight;
 
         MouseToTextPos(aX, aY, LCol, LLine);
         FX := LCol;
         FY := LLine;
         FFinSelX := FX;
         FFinSelY := FY;
         EnsureCursorVisible;
         UpdateCursorPos;
         InvalidateControl;
         End;
      End;
 
   TNeoTouchType.ttUp, TNeoTouchType.ttCancel:
      Begin
      FIsDragging := False;
      End;
   End;
End;

Function TNeoWindowsEdit.GetTextHOffset(Const aLineWidth : Single) : Single;
Begin
Result := 0;
If (PropTextSettings = Nil) Or (FMultiline And FWordWrap) Then Exit;
Case PropTextSettings.PropHorzAlign Of
   TTextAlign.Trailing : Result := PropWidth - aLineWidth;
   TTextAlign.Center   : Result := (PropWidth - aLineWidth) / 2;
   End;
If Result < 0 Then
   Result := 0;
End;

Procedure TNeoWindowsEdit.MouseToTextPos(aX, aY: Single; Out aCol, aLine: Integer);
Var
   LPara    : ISkParagraph;
   LText    : String;
   LPos     : Integer;
   LChars   : Integer;
   LHOffset : Single;
Begin
LText := LayoutText;
LPara := EditParagraph;
If LPara <> Nil Then
   Begin
   LHOffset := GetTextHOffset(LPara.MaxIntrinsicWidth);
   LPos     := LPara.GetGlyphPositionAtCoordinate(aX - LHOffset + FScrollOffsetX, aY + FScrollOffsetY - GetContentVOffset).Position;
   LChars   := CharsFromUtf8(LText, LPos);
   PosFromLayoutIndex(LChars, aCol, aLine);
   End
Else
   Begin
   aCol  := 0;
   aLine := 0;
   End;
FCaretUpstream := False;
End;

Procedure TNeoWindowsEdit.GlobalIndexToPos(aIndex: Integer; Out aCol, aLine: Integer);
Var
   I, LLen: Integer;
   LCur: Integer;
Begin
LCur := 0;
For I := 0 To FMLText.Count - 1 Do
   Begin
   LLen := FMLText[I].Length;
   // Se o índice está dentro da linha ou exatamente no fim dela (antes do linebreak)
   If aIndex <= LCur + LLen Then
      Begin
      aLine := I;
      aCol  := aIndex - LCur;
      Exit;
      End;
   
   // Se o índice está no linebreak desta linha, posiciona no fim da linha
   If aIndex < LCur + LLen + Length(sLineBreak) Then
      Begin
      aLine := I;
      aCol  := LLen;
      Exit;
      End;

   LCur := LCur + LLen + Length(sLineBreak);
   End;
aLine := FMLText.Count - 1;
If aLine < 0 Then aLine := 0;
If FMLText.Count > 0 Then
   aCol := FMLText[aLine].Length
Else
   aCol := 0;
End;

Procedure TNeoWindowsEdit.PaintBackground(Const aCanvas : ISkCanvas);
Begin
{ Evita a renderização do texto estático herdada de TNeoCoreText }
End;

Procedure TNeoWindowsEdit.Paint(const aCanvas: ISkCanvas);
Var
   LRect : TRectF;
Begin
If Not IsVisible Then Exit;
PaintBackground(aCanvas);

{ Clip ao bounds — texto e cursor são recortados na viewport }
LRect := TRectF.Create(0, 0, PropWidth, PropHeight);
aCanvas.Save;
Try
   aCanvas.ClipRect(LRect, TSkClipOp.Intersect, True);
   PaintMidground(aCanvas);
   PaintForeground(aCanvas);
   PaintChildren(aCanvas);
Finally
   aCanvas.Restore;
End;

FIsDirty := False;
End;

Procedure TNeoWindowsEdit.PaintMidground(Const aCanvas: ISkCanvas);
Var
   LStartX, LStartY, LEndX, LEndY : Integer;
   LY     : Integer;
   LLeft, LRight, LTop : Single;
   LRect  : TRectF;
   LPara  : ISkParagraph;
   LText  : String;
   LUtf8A : Integer;
   LUtf8B : Integer;
   LBoxes : TArray<TSkTextBox>;
   LBox   : TSkTextBox;
Begin
If Not HasSelection Then Exit;

NormalizedSelection(LStartX, LStartY, LEndX, LEndY);

FSelPaint.Color := FSelColor;

If FWordWrap And FMultiline Then
   Begin
   LText := LayoutText;
   LPara := EditParagraph;
   If LPara = Nil Then Exit;
   LUtf8A := Utf8Count(LText, CharIndexAt(LStartX, LStartY));
   LUtf8B := Utf8Count(LText, CharIndexAt(LEndX, LEndY));
   If LUtf8B < LUtf8A Then
      Begin
      LY := LUtf8A;
      LUtf8A := LUtf8B;
      LUtf8B := LY;
      End;
   LBoxes := LPara.GetRectsForRange(LUtf8A, LUtf8B, TSkRectHeightStyle.Tight, TSkRectWidthStyle.Tight);
   For LBox In LBoxes Do
      Begin
      LRect := LBox.Rect;
      LRect.Offset(-FScrollOffsetX, -FScrollOffsetY + GetContentVOffset);
      aCanvas.DrawRect(LRect, FSelPaint);
      End;
   Exit;
   End;

For LY := LStartY To LEndY Do
   Begin
   LTop := (LY * FLineHeight) - FScrollOffsetY + GetContentVOffset;
   Var LLineW   : Single := ColToPixelX(LY, FMLText[LY].Length);
   Var LHOffset : Single := GetTextHOffset(LLineW);

   { Determina Left }
   If LY = LStartY Then
      LLeft := LHOffset + ColToPixelX(LY, LStartX) - FScrollOffsetX
   Else
      LLeft := LHOffset - FScrollOffsetX;

   { Determina Right }
   If LY = LEndY Then
      LRight := LHOffset + ColToPixelX(LY, LEndX) - FScrollOffsetX
   Else
      LRight := LHOffset + LLineW - FScrollOffsetX;

   LRect := TRectF.Create(LLeft, LTop, LRight, LTop + FLineHeight);
   aCanvas.DrawRect(LRect, FSelPaint);
   End;
End;

Procedure TNeoWindowsEdit.PaintForeground(Const aCanvas: ISkCanvas);
Var
   LPara : ISkParagraph;
   LKey  : String;
Begin
{ Renderização do Prompt (Hint) }
If (FTextPrompt <> '') And (FPromptOpacity > 0) And (PropTextSettings <> Nil) Then
   Begin
   FPromptDef.PropFontFamily := PropTextSettings.PropFontFamily;
   FPromptDef.PropFontSize   := PropTextSettings.PropFontSize;
   FPromptDef.PropFontWeight := PropTextSettings.PropFontWeight;
   FPromptDef.PropFontSlant  := PropTextSettings.PropFontSlant;
   FPromptDef.PropHorzAlign  := PropTextSettings.PropHorzAlign;
   FPromptDef.PropMaxLines   := PropTextSettings.PropMaxLines;
   FPromptDef.PropText       := FTextPrompt;
   FPromptDef.PropFontColor  := FPromptColor;
   LKey := FTextPrompt + '|' + Integer(FPromptColor).ToString + '|' +
      PropWidth.ToString + '|' + PropTextSettings.PropFontSize.ToString + '|' +
      PropTextSettings.PropFontFamily + '|' + Ord(PropTextSettings.PropFontWeight).ToString;
   If LKey <> FPromptKey Then
      Begin
      FPromptKey  := LKey;
      FPromptPara := Nil;
      End;
   If FPromptPara = Nil Then
      FPromptPara := TNeoCoreText.CreateParagraph(FPromptDef, PropWidth);
   If FPromptPara <> Nil Then
      Begin
      aCanvas.Save;
      Try
         aCanvas.Translate(-FScrollOffsetX, -FScrollOffsetY + GetContentVOffset);
         If FPromptOpacity < 1.0 Then
            aCanvas.SaveLayerAlpha(Round(FPromptOpacity * 255));
         FPromptPara.Paint(aCanvas, 0, 0);
         If FPromptOpacity < 1.0 Then
            aCanvas.Restore;
      Finally
         aCanvas.Restore;
      End;
      End;
   End;

{ Renderização do texto com scroll vertical. A quebra da largura fica no parágrafo. }
LPara := EditParagraph;
If LPara <> Nil Then
   Begin
   aCanvas.Save;
   Try
      aCanvas.Translate(GetTextHOffset(LPara.MaxIntrinsicWidth) - FScrollOffsetX, -FScrollOffsetY + GetContentVOffset);

      If PropOpacity < 1.0 Then
         aCanvas.SaveLayerAlpha(Round(PropOpacity * 255));

      LPara.Paint(aCanvas, 0, 0);

      If PropOpacity < 1.0 Then
         aCanvas.Restore;
   Finally
      aCanvas.Restore;
      End;
   End;
End;

Function TNeoWindowsEdit.Focused(const aValue: Boolean): TNeoWindowsEdit;
Begin
Result := Self;
If aValue Then SetFocus Else KillFocus;
End;

Function TNeoWindowsEdit.TabStop(const aValue: Boolean): TNeoWindowsEdit;
Begin
Result   := Self;
FTabStop := aValue;
End;

Function TNeoWindowsEdit.TabOrder(const aValue: Integer): TNeoWindowsEdit;
Begin
Result    := Self;
FTabOrder := aValue;
End;

Function TNeoWindowsEdit.SelStart(aX, aY: Integer): TNeoWindowsEdit;
Begin
Result   := Self;
FIniSelX := aX;
FIniSelY := aY;
InvalidateControl;
End;

Function TNeoWindowsEdit.SelEnd(aX, aY: Integer): TNeoWindowsEdit;
Begin
Result   := Self;
FFinSelX := aX;
FFinSelY := aY;
InvalidateControl;
End;

Procedure TNeoWindowsEdit.PlaceCaret(aIndex: Integer);
Begin
If FMLText.Count = 0 Then Exit;
If aIndex < 0 Then aIndex := 0;
GlobalIndexToPos(aIndex, FX, FY);
FIniSelX := FX;
FIniSelY := FY;
FFinSelX := FX;
FFinSelY := FY;
EnsureCursorVisible;
UpdateCursorPos;
InvalidateControl;
End;

Procedure TNeoWindowsEdit.ReadSelection(Out aStart, aLength: Integer);

   Function IndexAt(aCol, aLine: Integer): Integer;
   Var
      I : Integer;
   Begin
   Result := 0;
   If FMLText.Count = 0 Then Exit;
   If aLine < 0 Then aLine := 0;
   If aLine >= FMLText.Count Then aLine := FMLText.Count - 1;
   For I := 0 To aLine - 1 Do
      Result := Result + FMLText[I].Length + Length(sLineBreak);
   If aCol < 0 Then aCol := 0;
   If aCol > FMLText[aLine].Length Then aCol := FMLText[aLine].Length;
   Result := Result + aCol;
   End;

Var
   LStartX, LStartY, LEndX, LEndY : Integer;
Begin
If FMLText.Count = 0 Then
   Begin
   aStart  := 0;
   aLength := 0;
   Exit;
   End;
If Not HasSelection Then
   Begin
   aStart  := IndexAt(FX, FY);
   aLength := 0;
   Exit;
   End;
NormalizedSelection(LStartX, LStartY, LEndX, LEndY);
aStart  := IndexAt(LStartX, LStartY);
aLength := IndexAt(LEndX, LEndY) - aStart;
If aLength < 0 Then aLength := 0;
End;

Procedure TNeoWindowsEdit.SetTextSelection(aStart, aLength: Integer);
Var
   LCol, LLine, LCol2, LLine2 : Integer;
Begin
If aLength <= 0 Then
   Begin
   PlaceCaret(aStart);
   Exit;
   End;
If FMLText.Count = 0 Then Exit;
If aStart < 0 Then aStart := 0;
GlobalIndexToPos(aStart, LCol, LLine);
GlobalIndexToPos(aStart + aLength, LCol2, LLine2);
FIniSelX := LCol;
FIniSelY := LLine;
FFinSelX := LCol2;
FFinSelY := LLine2;
FX := LCol2;
FY := LLine2;
EnsureCursorVisible;
UpdateCursorPos;
InvalidateControl;
End;

Procedure TNeoWindowsEdit.SetTextHorzAlign(aAlign: TTextAlign);
Begin
If PropTextSettings = Nil Then Exit;
If PropTextSettings.PropHorzAlign = aAlign Then Exit;
PropTextSettings.PropHorzAlign := aAlign;
UpdateCursorPos;
InvalidateControl;
End;

Function TNeoWindowsEdit.SelColor(aColor: TAlphaColor): TNeoWindowsEdit;
Begin
Result    := Self;
FSelColor := aColor;
InvalidateControl;
End;

Procedure TNeoWindowsEdit.SelectAll;
Begin
FIniSelX := 0;
FIniSelY := 0;
If FMLText.Count > 0 Then
   Begin
   FY := FMLText.Count - 1;
   FX := FMLText[FY].Length;
   End;
FFinSelX := FX;
FFinSelY := FY;
EnsureCursorVisible;
UpdateCursorPos;
InvalidateControl;
End;

Function TNeoWindowsEdit.TextPrompt(const aValue: String): TNeoWindowsEdit;
Begin
Result := Self;
FTextPrompt := aValue;
InvalidateControl;
End;

Function TNeoWindowsEdit.PromptColor(const aValue: TAlphaColor): TNeoWindowsEdit;
Begin
Result := Self;
FPromptColor := aValue;
InvalidateControl;
End;

Procedure TNeoWindowsEdit.UpdatePromptAnimation(aInstant: Boolean = False);
Var
   LTargetOpacity : Single;
   LIsEmpty       : Boolean;
Begin
LIsEmpty := (FMLText.Count = 0) Or ((FMLText.Count = 1) And (FMLText[0] = ''));
LTargetOpacity := IfThen(LIsEmpty, 1.0, 0.0);
If Abs(FPromptOpacity - LTargetOpacity) > 0.001 Then
   Begin
   TNeoAnimator.CancelAnimation(FPromptAniID);
   If aInstant Then
      Begin
      FPromptOpacity := LTargetOpacity;
      InvalidateControl;
      End
   Else
      Begin
      FPromptAniID := TNeoAnimator.Setup
         .StartFrom(FPromptOpacity)
         .FinishAt(LTargetOpacity)
         .Duration(0.2)
         .AnimateFloat(
            Procedure(aID: Integer; aValue: Single)
            Begin
               FPromptOpacity := aValue;
               InvalidateControl;
            End)
         .Start;
      End;
   End;
End;

Procedure TNeoWindowsEdit.Copy;
Var
   uClipBoard  : IFMXClipboardService;
   LStartX     : Integer;
   LStartY     : Integer;
   LEndX       : Integer;
   LEndY       : Integer;
   I           : Integer;
   LCopiedText : String;
Begin
If Not HasSelection Then Exit;
NormalizedSelection(LStartX, LStartY, LEndX, LEndY);
LCopiedText := '';
If LStartY = LEndY Then
   LCopiedText := FMLText[LStartY].Substring(LStartX, LEndX - LStartX)
Else
   Begin
   LCopiedText := FMLText[LStartY].Substring(LStartX) + #13#10;
   For I := LStartY + 1 To LEndY - 1 Do
      LCopiedText := LCopiedText + FMLText[I] + #13#10;
   LCopiedText := LCopiedText + FMLText[LEndY].Substring(0, LEndX);
   End;
If TPlatformServices.Current.SupportsPlatformService(IFMXClipboardService, uClipBoard) Then
   uClipBoard.SetClipboard(LCopiedText);
End;

Procedure TNeoWindowsEdit.Cut;
Begin
If Not HasSelection Then Exit;
Copy;
DeleteSelection(True);
End;

Procedure TNeoWindowsEdit.Paste;
Var
   uClipBoard   : IFMXClipboardService;
   LValue       : TValue;
   LText        : String;
   LLeftStr     : String;
   LRightStr    : String;
   LLinesPasted : TArray<String>;
   I            : Integer;
Begin
If TPlatformServices.Current.SupportsPlatformService(IFMXClipboardService, uClipBoard) Then
   Begin
   LValue := uClipBoard.GetClipboard;
   If (Not LValue.IsEmpty) And LValue.TryAsType<String>(LText) Then
      Begin
      If LText.Trim = '' Then Exit;
      
      SaveUndoState;
      If HasSelection Then DeleteSelection(False);
      
      LText        := LText.Replace(#13#10, #10).Replace(#13, #10);
      LLinesPasted := LText.Split([#10]);
      If Length(LLinesPasted) = 0 Then Exit;
      LLeftStr  := FMLText[FY].Substring(0, FX);
      LRightStr := FMLText[FY].Substring(FX);
      If Length(LLinesPasted) = 1 Then
         Begin
         FMLText[FY] := LLeftStr + LLinesPasted[0] + LRightStr;
         FX := FX + LLinesPasted[0].Length;
         End
      Else
         Begin
         FMLText[FY] := LLeftStr + LLinesPasted[0];
         For I := 1 To Length(LLinesPasted) - 2 Do
            FMLText.Insert(FY + I, LLinesPasted[I]);
         FMLText.Insert(FY + Length(LLinesPasted) - 1, LLinesPasted[Length(LLinesPasted) - 1] + LRightStr);
         Inc(FY, Length(LLinesPasted) - 1);
         FX := LLinesPasted[Length(LLinesPasted) - 1].Length;
         End;
      If Assigned(FOnChange) Then FOnChange;
      SyncScrollViewport;
      End;
   End;
End;

Procedure TNeoWindowsEdit.KeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);

   Function GetCharClass(C: Char): Integer;
   Begin
   If C <= ' ' Then
      Result := 0
   Else If C.IsLetterOrDigit Then
      Result := 1
   Else
      Result := 2;
   End;

   Procedure ReturnKey;
   Begin
   SaveUndoState;
   If HasSelection Then DeleteSelection(False);
   If WindowsCursor.PropCursorType = TNeoCursorType.ctInsert Then  // Se insert, insere linhas
      begin
      If FY = FMLText.Count-1 Then // Se está na ultima linha,  cria nova linha o final
         begin
         Inc(FY);
         FMLText.Add('');
         end
      Else
         begin                    // Se não está na última linha, insere linha abaixo do cursor
         Inc(FY);
         FMLText.Insert(FY, '');
         end;
      If (FX >= 0) And (FX < FMLText[FY-1].Length) Then  // Quebrou linha com o cursor no meio do Texto
         Begin
         FMLText[FY]   := FMLText[FY-1].Substring(FX);
         FMLText[FY-1] := FMLText[FY-1].Remove(FX);
         End;
      FX := 0;
      end
   Else
      Begin                                          // Se replace, apenas desce um alinha
      Inc(FY); If FY > FMLText.Count-1 Then FY := FMLText.Count-1;
      FX := 0;
      End;
   End;

   Procedure BackSpaceKey;
   Var
      LDelStart : Integer;
      LStr      : String;
      LClass    : Integer;
   Begin
   If HasSelection Then Begin DeleteSelection; Exit; End;
   If ssCtrl In Shift Then
      Begin
      LDelStart := FX;
      LStr      := FMLText[FY];
      If LDelStart > 0 Then
         Begin
         LClass := GetCharClass(LStr.Chars[LDelStart-1]);
         While (LDelStart > 0) And (GetCharClass(LStr.Chars[LDelStart-1]) = LClass) Do Dec(LDelStart);
         
         SaveUndoState;
         FMLText[FY] := FMLText[FY].Remove(LDelStart, FX - LDelStart);
         FX := LDelStart;
         End;
      End
   Else
      Begin
      If FX > 0 Then
         Begin
         SaveUndoState;
         FMLText[FY] := FMLText[FY].Remove(FX-1, 1);
         Dec(FX);
         End
      Else If FMultiline And (FY > 0) Then
         Begin
         SaveUndoState;
         FX            := FMLText[FY-1].Length;
         FMLText[FY-1] := FMLText[FY-1] + FMLText[FY];
         FMLText.Delete(FY);
         Dec(FY);
         End;
      End;
   End;

   Procedure DeleteKey;
   Var
      LDelEnd : Integer;
      LStr    : String;
      LClass  : Integer;
   Begin
   If HasSelection Then Begin DeleteSelection; Exit; End;
   If ssCtrl In Shift Then
      Begin
      LDelEnd := FX;
      LStr    := FMLText[FY];
      If LDelEnd < LStr.Length Then
         Begin
         LClass := GetCharClass(LStr.Chars[LDelEnd]);
         While (LDelEnd < LStr.Length) And (GetCharClass(LStr.Chars[LDelEnd]) = LClass) Do Inc(LDelEnd);
         
         SaveUndoState;
         FMLText[FY] := FMLText[FY].Remove(FX, LDelEnd - FX);
         End;
      End
   Else
      Begin
      If FX < FMLText[FY].Length Then
         Begin
         SaveUndoState;
         FMLText[FY] := FMLText[FY].Remove(FX,   1);
         End
      Else If FMultiline And (FY < FMLText.Count-1) Then
         Begin
         SaveUndoState;
         FMLText[FY] := FMLText[FY] + FMLText[FY+1];
         FMLText.Delete(FY+1);
         End;
      End;
   End;

   Procedure RightKey;
   Var
      LStr: String;
   Begin
   If ssCtrl In Shift Then
      Begin
      LStr := FMLText[FY];
      If (FX >= LStr.Length) Then
         Begin
         If FMultiline And (FY < FMLText.Count - 1) Then
            Begin
            Inc(FY);
            FX := 0;
            End;
         End
      Else
         Begin
         If LStr.Chars[FX].IsLetterOrDigit Then
            While (FX < LStr.Length) And LStr.Chars[FX].IsLetterOrDigit Do Inc(FX);
            
         While (FX < LStr.Length) And Not LStr.Chars[FX].IsLetterOrDigit Do Inc(FX);
         End;
      End
   Else
      Begin
      Inc(FX);
      If FX > FMLText[FY].Length Then FX := FMLText[FY].Length;
      End;
   End;

   Procedure LeftKey;
   Var
      LStr: String;
   Begin
   If ssCtrl In Shift Then
      Begin
      LStr := FMLText[FY];
      If (FX <= 0) Then
         Begin
         If FMultiline And (FY > 0) Then
         Begin
            Dec(FY);
            FX := FMLText[FY].Length;
         End;
         End
      Else
         Begin
         While (FX > 0) And Not LStr.Chars[FX-1].IsLetterOrDigit Do Dec(FX);
         While (FX > 0) And LStr.Chars[FX-1].IsLetterOrDigit Do Dec(FX);
         End;
      End
   Else
      Begin
      Dec(FX);
      If FX < 0 Then FX := 0;
      End;
   End;

Var
   LIsNavKey : Boolean;
   LTextBefore: String;
Begin
If Not ((Key = vkEnd) And Not (ssCtrl In Shift)) Then
   FCaretUpstream := False;
If Key = vkTab Then
   Begin
   If (Parent <> Nil) And (Parent Is TNeoFocusedWidget) Then
      Begin
      If ssShift In Shift Then
         TNeoFocusedWidget(Parent).FocusPrior
      Else
         TNeoFocusedWidget(Parent).FocusNext;
      End;
   Key     := 0;
   KeyChar := #0;
   Exit;
   End;
LTextBefore := FMLText.Text;
LIsNavKey := (Key = vkLeft) Or (Key = vkRight) Or (Key = vkUp) Or
             (Key = vkDown) Or (Key = vkHome)  Or (Key = vkEnd);

{ Shift+Navegação: inicia seleção se ainda não há }
If (ssShift In Shift) And LIsNavKey And (Not HasSelection) Then
   Begin
   FIniSelX := FX;
   FIniSelY := FY;
   End;

If Key = vkInsert Then
   Begin
   If WindowsCursor.PropCursorType = TNeoCursorType.ctInsert Then
      WindowsCursor.CursorType(TNeoCursorType.ctReplace)
   Else
      WindowsCursor.CursorType(TNeoCursorType.ctInsert);
   UpdateCursorLayout;
   End;

If Key = vkRight  Then RightKey;
If Key = vkLeft   Then LeftKey;
If FMultiline Then
   Begin
   If Key = vkReturn Then ReturnKey;
   If Key = vkUp     Then MoveVisualLine(False);
   If key = vkDown   Then MoveVisualLine(True);
   End;
If Key = vkBack   Then BackSpaceKey;
If Key = vkDelete Then DeleteKey;

// Select All (Ctrl + A)
If (Key = 65 {vkA}) And (ssCtrl In Shift) Then
Begin
SelectAll;
KeyChar  := #0; // anula a inserção de texto
End;

If Key = vkHome Then
Begin
   If ssCtrl In Shift Then
      Begin
      FY := 0;
      FX := 0;
      End
   Else
      MoveVisualEdge(False);
End;

If Key = vkEnd Then
Begin
   If ssCtrl In Shift Then
      Begin
      FY := Max(0, FMLText.Count - 1);
      If FMLText.Count > 0 Then
         FX := FMLText[FY].Length;
      End
   Else
      MoveVisualEdge(True);
   End;

// Clipboard & Undo (Ctrl + C / X / V / Z)
If (ssCtrl In Shift) And ((Key = vkC) Or (Key = vkX) Or (Key = vkV) Or (Key = vkZ)) Then
Begin
   KeyChar := #0;
   If Key = vkC Then Copy;
   If Key = vkX Then Cut;
   If Key = vkV Then Paste;
   If Key = vkZ Then Undo;
End;

If Not FMultiline Then FY := 0;

If KeyChar <> #0 Then
   Begin
   If KeyChar = ' ' Then SaveUndoState;
   If HasSelection Then DeleteSelection(True);
   If WindowsCursor.PropCursorType = TNeoCursorType.ctInsert Then
      If FMLText.Text.IsEmpty Or FMLText.Text.Equals(#$d#$a) Then
         FMLText.Text := KeyChar
      Else
         FMLText[FY] := FMLText[FY].Insert(FX, KeyChar)
   Else
      If FMLText.Text.IsEmpty Or FMLText.Text.Equals(#$d#$a) Then
         FMLText.Text := KeyChar
      Else
         FMLText[FY] := FMLText[FY].Remove(FX, 1).Insert(FX, KeyChar);
   Inc(FX);
   FCaretUpstream := False;
   End;

{ Atualiza fim da seleção ou limpa }
If (ssShift In Shift) And LIsNavKey Then
   Begin
   FFinSelX := FX;
   FFinSelY := FY;
   If (FIniSelX = FFinSelX) And (FIniSelY = FFinSelY) Then
      ClearSelection;
   End
Else
   If LIsNavKey Then
      ClearSelection
   Else
      If (KeyChar <> #0) Or (Key = vkBack) Or (Key = vkDelete) Or (Key = vkReturn) Then
         ClearSelection;

If (LTextBefore <> FMLText.Text) And Assigned(FOnChange) Then
   FOnChange;
EnsureCursorVisible;
UpdateCursorPos;
UpdatePromptAnimation;
InvalidateControl;
End;

Procedure TNeoWindowsEdit.KeyUp(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
Begin
End;

End.
