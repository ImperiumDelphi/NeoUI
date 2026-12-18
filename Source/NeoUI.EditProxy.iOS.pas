{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
*******************************************************************************}
Unit NeoUI.EditProxy.iOS;

Interface

Uses
   System.Classes,
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.Edit.Types,
   {$IFDEF IOS}
   iOSapi.UIKit,
   iOSapi.Foundation,
   iOSapi.CoreGraphics,
   iOSapi.CocoaTypes,
   iOSapi.QuartzCore,
   iOSapi.Helpers,
   Macapi.ObjCRuntime,
   Macapi.Helpers,
   Macapi.ObjectiveC,
   FMX.Helpers.iOS,
   {$ENDIF}
   NeoUI.CoreText,
   NeoUI.CoreControl,
   System.Messaging;

Type
   TNeoEditProxyiOS = Class;

   {$IFDEF IOS}
   { Interfaces customizadas para evitar implementar m�todos opcionais do iOS }
   INeoTextFieldDelegate = interface(IObjectiveC)
      ['{6F2A1E7A-3B6D-4C91-A9D4-E3C5B1C2A7B3}']
      procedure textFieldDidBeginEditing(textField: UITextField); cdecl;
      procedure textFieldDidEndEditing(textField: UITextField); cdecl;
      function textFieldShouldReturn(textField: UITextField): Boolean; cdecl;
      [MethodName('EditingChanged')]
      procedure EditingChanged; cdecl;
   end;

   INeoTextViewDelegate = interface(IObjectiveC)
      ['{7F2A1E7A-3B6D-4C91-A9D4-E3C5B1C2A7B4}']
      procedure textViewDidBeginEditing(textView: UITextView); cdecl;
      procedure textViewDidEndEditing(textView: UITextView); cdecl;
      procedure textViewDidChange(textView: UITextView); cdecl;
   end;

   TNeoNativeDelegate = Class(TOCLocal, INeoTextFieldDelegate, INeoTextViewDelegate)
   Private
      [Weak] FOwner : TNeoEditProxyiOS;
   Public
      Constructor Create(aOwner : TNeoEditProxyiOS);
      Procedure SetOwner(aOwner : TNeoEditProxyiOS);
      
      { INeoTextFieldDelegate }
      Procedure textFieldDidBeginEditing(textField: UITextField); cdecl;
      Procedure textFieldDidEndEditing(textField: UITextField); cdecl;
      Function  textFieldShouldReturn(textField: UITextField): Boolean; cdecl;
      Procedure EditingChanged; cdecl;

      { INeoTextViewDelegate }
      Procedure textViewDidBeginEditing(textView: UITextView); cdecl;
      Procedure textViewDidEndEditing(textView: UITextView); cdecl;
      Procedure textViewDidChange(textView: UITextView); cdecl;
   End;

   INeoTextPosition = interface(NSObject)
      ['{8C4E2A11-6B70-4F2E-9A55-1D0C7E4B2A91}']
   end;

   INeoTextRange = interface(NSObject)
      ['{9D5F3B22-7C81-403F-8B66-2E1D8F5C3B02}']
      function start: INeoTextPosition; cdecl;
      [MethodName('end')]
      function TextEnd: INeoTextPosition; cdecl;
   end;

   INeoTextInput = interface(IObjectiveC)
      ['{AE603C33-8D92-4140-9C77-3F2E906D4C13}']
      function beginningOfDocument: INeoTextPosition; cdecl;
      function positionFromPosition(position: INeoTextPosition; offset: NativeInt): INeoTextPosition; cdecl;
      function textRangeFromPosition(fromPosition: INeoTextPosition; toPosition: INeoTextPosition): INeoTextRange; cdecl;
      procedure setSelectedTextRange(selectedTextRange: INeoTextRange); cdecl;
      function selectedTextRange: INeoTextRange; cdecl;
      [MethodName('offsetFromPosition:toPosition:')]
      function offsetFromPosition(fromPosition: INeoTextPosition; toPosition: INeoTextPosition): NSInteger; cdecl;
   end;

   TNeoTextInput = class(TOCGenericImport<NSObjectClass, INeoTextInput>)
   end;
   {$ENDIF}

   TNeoEditProxyiOS = Class(TInterfacedObject, INeoEditProxy, INeoNativeZOrderControl)
   Private
      { Shared Native Resources (Singleton Pattern) }
      Class Var FActiveProxy : TNeoEditProxyiOS;
      {$IFDEF IOS}
      Class Var FNativeEdit  : UITextField;
      Class Var FNativeMemo  : UITextView;
      Class Var FDelegate    : TNeoNativeDelegate;
      {$ENDIF}
      
      FText : String;
      FHint : String;
      FHintColor : TAlphaColor;
      FBackgroundColor : TAlphaColor;
      FInputType : TNeoInputType;
      FPassword  : Boolean;
      FReadOnly  : Boolean;
      FMaxLength : Integer;
      FBounds    : TRectF;
      FOnChange  : TProc<String>;
      FFontName  : String;
      FFontSize  : Single;
      FFontWeight: TSkFontWeight;
      FScale     : Single;
      FMultiline : Boolean;
      FVTextAlign: TTextAlign;
      FHorzAlign : TTextAlign;
      FNativeEditorVisible : Boolean;
      [Weak] FOwner : TNeoCoreControl;
      
      Procedure UpdateNative;
      Procedure SyncTextFromNative;
      Function  GetNativeKeyboardType : UIKeyboardType;
      Procedure SyncOwner;
      {$IFDEF IOS}
      Function  GetNativeColor(Const aColor : TAlphaColor) : UIColor;
      Function  GetNativeFont : UIFont;
      Procedure ApplyNativeHint;
      Procedure ApplyNativeBackground;
      {$ENDIF}
   Public
      Constructor Create(aOwner: TNeoCoreControl); Reintroduce;
      Destructor  Destroy; Override;

      { INeoEditProxy }
      Procedure Attach(Const aParentHandle : TWindowHandle; Const aBounds : TRectF);
      Procedure Detach;
      Procedure SetBounds(Const aBounds : TRectF);
      Procedure SetText(Const aText : String);
      Function  GetText : String;
      Procedure SetHint(Const aHint : String);
      Procedure SetHintColor(Const aColor : TAlphaColor);
      Procedure SetBackgroundColor(Const aColor : TAlphaColor);
      Procedure SetInputType(Const aType : Integer);
      Procedure SetPassword(Const aVisible : Boolean);
      Procedure SetReadOnly(Const aValue : Boolean);
      Procedure SetMaxLength(Const aValue : Integer);
      Procedure SetFocus;
      Procedure KillFocus;
      Procedure SetSelection(aStart, aLength : Integer);
      Procedure GetSelection(Out aStart, aLength : Integer);
      Procedure SetOnChange(Const aEvent : TProc<String>);
      Procedure SetVisible(Const aValue : Boolean);
      Procedure SetVAlign(Const aValue : TTextAlign);
      Procedure SetHorzAlign(Const aValue : TTextAlign);
      Procedure SetFont(const aFontName : String; const aFontSize : Single; const aScale : Single; const aFontWeight : TSkFontWeight);
      Procedure SetMultiline(Const aValue : Boolean);
      Procedure SetMinLines(Const aValue : Integer);
      Procedure SetMaxLines(Const aValue : Integer);
      Procedure SetAutoHeight(Const aValue : Boolean);
      Procedure SetDecorationOffset(Const aValue : Single);
      Function  GetContentHeight : Single;
      Procedure OpenKeyboard;
      Procedure CloseKeyboard;
      Procedure SyncScrollViewport;
      Procedure HideNativeEditorSynced;

      { INeoNativeZOrderControl }
      Procedure BringNativeToFront;
      Procedure SendNativeToBack;
   End;

Implementation

Uses
   NeoUI.NativeLayer;

{$IFDEF IOS}
{ TNeoNativeDelegate }

Constructor TNeoNativeDelegate.Create(aOwner: TNeoEditProxyiOS);
Begin
   Inherited Create;
   FOwner := aOwner;
End;

Procedure TNeoNativeDelegate.SetOwner(aOwner: TNeoEditProxyiOS);
Begin
   FOwner := aOwner;
End;

Procedure TNeoNativeDelegate.EditingChanged;
Begin
   If (FOwner <> Nil) And (TNeoEditProxyiOS.FActiveProxy = FOwner) Then
      Begin
      FOwner.SyncTextFromNative;
      If Assigned(FOwner.FOnChange) Then
         FOwner.FOnChange(FOwner.FText);
      End;
End;

Procedure TNeoNativeDelegate.textFieldDidBeginEditing(textField: UITextField);
Begin
End;

Procedure TNeoNativeDelegate.textFieldDidEndEditing(textField: UITextField);
Begin
   If (FOwner <> Nil) And (FOwner.FOwner <> Nil) Then
      (FOwner.FOwner As INeoFocusable).KillFocus;
End;

Function TNeoNativeDelegate.textFieldShouldReturn(textField: UITextField): Boolean;
Begin
   textField.resignFirstResponder;
   Result := True;
End;

Procedure TNeoNativeDelegate.textViewDidBeginEditing(textView: UITextView);
Begin
End;

Procedure TNeoNativeDelegate.textViewDidEndEditing(textView: UITextView);
Begin
   If (FOwner <> Nil) And (FOwner.FOwner <> Nil) Then
      (FOwner.FOwner As INeoFocusable).KillFocus;
End;

Procedure TNeoNativeDelegate.textViewDidChange(textView: UITextView);
Begin
   If (FOwner <> Nil) And (TNeoEditProxyiOS.FActiveProxy = FOwner) Then
      Begin
      FOwner.SyncTextFromNative;
      If Assigned(FOwner.FOnChange) Then
         FOwner.FOnChange(FOwner.FText);
      End;
End;
{$ENDIF}

{ TNeoEditProxyiOS }

Constructor TNeoEditProxyiOS.Create(aOwner: TNeoCoreControl);
Begin
   Inherited Create;
   FOwner      := aOwner;
   FText       := '';
   FInputType  := TNeoInputType.itText;
   FFontSize   := 14;
   FFontWeight := TSkFontWeight.Normal;
   FScale      := 1.0;
   FVTextAlign := TTextAlign.Leading;
   FHorzAlign  := TTextAlign.Leading;
   FMultiline  := False;
   FHintColor  := TAlphaColors.Gray;
   FBackgroundColor := TAlphaColors.Null;
   FNativeEditorVisible := False;
End;

Destructor TNeoEditProxyiOS.Destroy;
Begin
   If FActiveProxy = Self Then Detach;
   Inherited Destroy;
End;

Procedure TNeoEditProxyiOS.SyncOwner;
Begin
   {$IFDEF IOS}
   If FDelegate <> Nil Then
      Begin
      If FActiveProxy = Self Then FDelegate.SetOwner(Self) Else FDelegate.SetOwner(Nil);
      End;
   {$ENDIF}
End;

Procedure TNeoEditProxyiOS.Attach(Const aParentHandle: TWindowHandle; Const aBounds: TRectF);
Begin
   FActiveProxy := Self;
   FBounds      := aBounds;
   SyncOwner;
   UpdateNative;
End;

Procedure TNeoEditProxyiOS.HideNativeEditorSynced;

   Procedure DoHide;
   Begin
   If Not FNativeEditorVisible Then
      Exit;
   If FActiveProxy <> Self Then
      Exit;
   FNativeEditorVisible := False;
   If FNativeEdit <> Nil Then
      Begin
      FNativeEdit.setHidden(True);
      FNativeEdit.resignFirstResponder;
      End;
   If FNativeMemo <> Nil Then
      Begin
      FNativeMemo.setHidden(True);
      FNativeMemo.resignFirstResponder;
      End;
   TNeoNativeLayerManager.ClearFocusedEditTier;
   End;

Begin
{$IFDEF IOS}
If TThread.CurrentThread.ThreadID = MainThreadID Then
   DoHide
Else
   TThread.Synchronize(Nil, DoHide);
{$ENDIF}
End;

Procedure TNeoEditProxyiOS.Detach;
Begin
   If FActiveProxy = Self Then
      Begin
      FActiveProxy := Nil;
      SyncOwner;
      HideNativeEditorSynced;
      End;
End;

Procedure TNeoEditProxyiOS.SetBounds(Const aBounds: TRectF);
Begin
   FBounds := aBounds;
   UpdateNative;
End;

Procedure TNeoEditProxyiOS.SetText(Const aText: String);
Begin
   If FText <> aText Then
      Begin
      FText := aText;
      {$IFDEF IOS}
      If FActiveProxy = Self Then
         TThread.Synchronize(Nil, Procedure
            Begin
            If FMultiline Then
               Begin
               If FNativeMemo <> Nil Then FNativeMemo.setText(StrToNSStr(FText));
               End
            Else
               Begin
               If FNativeEdit <> Nil Then FNativeEdit.setText(StrToNSStr(FText));
               End;
            End);
      {$ENDIF}
      End;
End;

Function TNeoEditProxyiOS.GetText: String;
Begin
   SyncTextFromNative;
   Result := FText;
End;

Procedure TNeoEditProxyiOS.SyncTextFromNative;
Begin
   {$IFDEF IOS}
   If FMultiline Then
      Begin
      If FNativeMemo <> Nil Then FText := NSStrToStr(FNativeMemo.text);
      End
   Else
      Begin
      If FNativeEdit <> Nil Then FText := NSStrToStr(FNativeEdit.text);
      End;
   {$ENDIF}
End;

Procedure TNeoEditProxyiOS.SetHint(Const aHint: String);
Begin
   FHint := aHint;
   UpdateNative;
End;

Procedure TNeoEditProxyiOS.SetHintColor(Const aColor: TAlphaColor);
Begin
   If FHintColor <> aColor Then
      Begin
      FHintColor := aColor;
      UpdateNative;
      End;
End;

Procedure TNeoEditProxyiOS.SetBackgroundColor(Const aColor: TAlphaColor);
Begin
   If FBackgroundColor <> aColor Then
      Begin
      FBackgroundColor := aColor;
      UpdateNative;
      End;
End;

Procedure TNeoEditProxyiOS.SetInputType(Const aType: Integer);
Begin
   FInputType := TNeoInputType(aType);
   UpdateNative;
End;

Procedure TNeoEditProxyiOS.SetPassword(Const aVisible: Boolean);
Begin
   FPassword := aVisible;
   UpdateNative;
End;

Procedure TNeoEditProxyiOS.SetReadOnly(Const aValue: Boolean);
Begin
   FReadOnly := aValue;
   UpdateNative;
End;

Procedure TNeoEditProxyiOS.SetMaxLength(Const aValue: Integer);
Begin
   FMaxLength := aValue;
   UpdateNative;
End;

Procedure TNeoEditProxyiOS.SetFocus;
Begin
   {$IFDEF IOS}
   If FActiveProxy <> Self Then
      Begin
      FActiveProxy := Self;
      SyncOwner;
      UpdateNative;
      End;

   TThread.Synchronize(Nil, Procedure
      Begin
      If FMultiline Then
         Begin
         If FNativeMemo <> Nil Then FNativeMemo.becomeFirstResponder;
         End
      Else
         Begin
         If FNativeEdit <> Nil Then FNativeEdit.becomeFirstResponder;                              End;
      End);
   {$ENDIF}
End;

Procedure TNeoEditProxyiOS.KillFocus;
Begin
   Detach;
End;

Procedure TNeoEditProxyiOS.GetSelection(Out aStart, aLength: Integer);
{$IFDEF IOS}
Var
   LRange : NSRange;
   LInput : INeoTextInput;
   LSel   : INeoTextRange;
   LBegin : INeoTextPosition;
   LFrom  : INeoTextPosition;
   LTo    : INeoTextPosition;
   LStart : NSInteger;
   LEnd   : NSInteger;
{$ENDIF}
Begin
aStart  := Length(FText);
aLength := 0;
{$IFDEF IOS}
If FMultiline Then
   Begin
   If FNativeMemo = Nil Then Exit;
   LRange  := FNativeMemo.selectedRange;
   aStart  := LRange.location;
   aLength := LRange.length;
   End
Else If FNativeEdit <> Nil Then
   Begin
   LInput := TNeoTextInput.Wrap((FNativeEdit as ILocalObject).GetObjectID);
   If LInput = Nil Then Exit;
   LSel   := LInput.selectedTextRange;
   LBegin := LInput.beginningOfDocument;
   If (LSel = Nil) Or (LBegin = Nil) Then Exit;
   LFrom := LSel.start;
   LTo   := LSel.TextEnd;
   If (LFrom = Nil) Or (LTo = Nil) Then Exit;
   LStart := LInput.offsetFromPosition(LBegin, LFrom);
   LEnd   := LInput.offsetFromPosition(LBegin, LTo);
   If LStart < 0 Then LStart := 0;
   If LEnd < LStart Then LEnd := LStart;
   aStart  := LStart;
   aLength := LEnd - LStart;
   End;
{$ENDIF}
End;

Procedure TNeoEditProxyiOS.SetSelection(aStart, aLength: Integer);
{$IFDEF IOS}
Var
   LRange : NSRange;
   LInput : INeoTextInput;
   LStart : INeoTextPosition;
   LFrom  : INeoTextPosition;
   LTo    : INeoTextPosition;
   LTextRange : INeoTextRange;
{$ENDIF}
Begin
   {$IFDEF IOS}
   TThread.Synchronize(Nil, Procedure
      Begin
      If FMultiline Then
         Begin
         If FNativeMemo = Nil Then Exit;
         LRange.location := aStart;
         LRange.length   := aLength;
         FNativeMemo.setSelectedRange(LRange);
         End
      Else If FNativeEdit <> Nil Then
         Begin
         LInput := TNeoTextInput.Wrap((FNativeEdit as ILocalObject).GetObjectID);
         If LInput = Nil Then Exit;
         LStart := LInput.beginningOfDocument;
         If LStart = Nil Then Exit;
         LFrom := LInput.positionFromPosition(LStart, aStart);
         LTo := LInput.positionFromPosition(LStart, aStart + aLength);
         If (LFrom = Nil) Or (LTo = Nil) Then Exit;
         LTextRange := LInput.textRangeFromPosition(LFrom, LTo);
         If LTextRange = Nil Then Exit;
         LInput.setSelectedTextRange(LTextRange);
         End;
      End);
   {$ENDIF}
End;

Procedure TNeoEditProxyiOS.SetHorzAlign(const aValue: TTextAlign);
Begin
   FHorzAlign := aValue;
   {$IFDEF IOS}
   TThread.Synchronize(Nil, Procedure
      Begin
      If FNativeEdit = Nil Then Exit;
      Case FHorzAlign Of
         TTextAlign.Center   : FNativeEdit.setTextAlignment(NSTextAlignmentCenter);
         TTextAlign.Trailing : FNativeEdit.setTextAlignment(NSTextAlignmentRight);
      Else
         FNativeEdit.setTextAlignment(NSTextAlignmentLeft);
      End;
      End);
   {$ENDIF}
End;
Procedure TNeoEditProxyiOS.SetOnChange(Const aEvent: TProc<String>);
Begin
   FOnChange := aEvent;
End;

Procedure TNeoEditProxyiOS.SetVisible(Const aValue: Boolean);
Begin
   {$IFDEF IOS}
   If aValue Then
      TThread.Synchronize(Nil, Procedure
         Begin
         If FNativeEdit <> Nil Then
            Begin
            FNativeEdit.setHidden(False);
            FNativeEditorVisible := True;
            End;
         If FNativeMemo <> Nil Then
            Begin
            FNativeMemo.setHidden(False);
            FNativeEditorVisible := True;
            End;
         End)
   Else
      HideNativeEditorSynced;
   {$ENDIF}
End;

Procedure TNeoEditProxyiOS.SetVAlign(Const aValue: TTextAlign);
Begin
   FVTextAlign := aValue;
   UpdateNative;
End;

Procedure TNeoEditProxyiOS.SetFont(const aFontName: String; const aFontSize, aScale: Single; const aFontWeight: TSkFontWeight);
Begin
   If (FFontName <> aFontName) Or (FFontSize <> aFontSize) Or (FScale <> aScale) Or (FFontWeight <> aFontWeight) Then
      Begin
      FFontName   := aFontName;
      FFontSize   := aFontSize;
      FScale      := aScale;
      FFontWeight := aFontWeight;
      UpdateNative;
      End;
End;

Procedure TNeoEditProxyiOS.SetMultiline(Const aValue: Boolean);
Begin
   If FMultiline <> aValue Then
      Begin
      FMultiline := aValue;
      UpdateNative;
      End;
End;

Procedure TNeoEditProxyiOS.SetMinLines(Const aValue: Integer);
Begin
End;

Procedure TNeoEditProxyiOS.SetMaxLines(Const aValue: Integer);
Begin
End;

Procedure TNeoEditProxyiOS.SetAutoHeight(Const aValue: Boolean);
Begin
End;

Procedure TNeoEditProxyiOS.SetDecorationOffset(Const aValue: Single);
Begin
End;

Function TNeoEditProxyiOS.GetContentHeight: Single;
Var
   LTextDef : TNeoTextDefinitions;
Begin
   Result := 0;
   LTextDef := TNeoTextDefinitions.Create(Nil);
   Try
      LTextDef.PropText := FText;
      If LTextDef.PropText = '' Then LTextDef.PropText := 'W';
      LTextDef.PropFontSize := FFontSize;
      LTextDef.PropFontFamily := FFontName;
      LTextDef.PropFontWeight := FFontWeight;
      Result := TNeoCoreText.MeasureHeight(LTextDef, FBounds.Width);
   Finally
      LTextDef.Free;
      End;
End;

Procedure TNeoEditProxyiOS.OpenKeyboard;
Begin
   SetFocus;
End;

Procedure TNeoEditProxyiOS.CloseKeyboard;
Begin
{$IFDEF IOS}
If TThread.CurrentThread.ThreadID = MainThreadID Then
   Begin
   If FNativeEdit <> Nil Then
      FNativeEdit.resignFirstResponder;
   If FNativeMemo <> Nil Then
      FNativeMemo.resignFirstResponder;
   End
Else
   TThread.Synchronize(Nil,
      Procedure
      Begin
      If FNativeEdit <> Nil Then
         FNativeEdit.resignFirstResponder;
      If FNativeMemo <> Nil Then
         FNativeMemo.resignFirstResponder;
      End);
{$ENDIF}
End;

Procedure TNeoEditProxyiOS.SyncScrollViewport;
Begin
End;

Function TNeoEditProxyiOS.GetNativeKeyboardType: UIKeyboardType;
Begin
   {$IFDEF IOS}
   Case FInputType Of
      TNeoInputType.itNumber        : Result := UIKeyboardTypeNumberPad;
      TNeoInputType.itPhone         : Result := UIKeyboardTypePhonePad;
      TNeoInputType.itEmail         : Result := UIKeyboardTypeEmailAddress;
      TNeoInputType.itUrl           : Result := UIKeyboardTypeURL;
      TNeoInputType.itNumberDecimal : Result := UIKeyboardTypeDecimalPad;
   Else
      Result := UIKeyboardTypeDefault;
   End;
   {$ELSE}
   Result := 0;
   {$ENDIF}
End;

Procedure TNeoEditProxyiOS.UpdateNative;
Begin
   {$IFDEF IOS}
   If FActiveProxy <> Self Then Exit;

   TThread.Synchronize(Nil, Procedure
      Var
         LRect   : CGRect;
         LWindow : UIWindow;
      Begin
         If FDelegate = Nil Then FDelegate := TNeoNativeDelegate.Create(Self);
         FDelegate.SetOwner(Self);

         LRect.origin.x    := FBounds.Left;
         LRect.origin.y    := FBounds.Top;
         LRect.size.width  := FBounds.Width;
         LRect.size.height := FBounds.Height;

         LWindow := TiOSHelper.SharedApplication.keyWindow;
         If LWindow = Nil Then Exit;

         If FMultiline Then
            Begin
            { Modo Multiline: UITextView }
            If FNativeEdit <> Nil Then FNativeEdit.setHidden(True);
            
            If FNativeMemo = Nil Then
               Begin
               FNativeMemo := TUITextView.Create;
               FNativeMemo.setBackgroundColor(TUIColor.OCClass.clearColor);
               FNativeMemo.setDelegate(FDelegate.GetObjectID);
               TNeoNativeLayerManager.AttachFocusedEditView(Pointer(FNativeMemo));
               End;

            FNativeMemo.setFrame(LRect);
            FNativeMemo.setText(StrToNSStr(FText));
            FNativeMemo.setFont(GetNativeFont);
            FNativeMemo.setKeyboardType(GetNativeKeyboardType);
            FNativeMemo.setEditable(Not FReadOnly);
            ApplyNativeBackground;
            FNativeMemo.setHidden(False);
            FNativeEditorVisible := True;
            End
         Else
            Begin
            { Modo Single Line: UITextField }
            If FNativeMemo <> Nil Then FNativeMemo.setHidden(True);

            If FNativeEdit = Nil Then
               Begin
               FNativeEdit := TUITextField.Create;
               FNativeEdit.setBackgroundColor(TUIColor.OCClass.clearColor);
               FNativeEdit.setDelegate(FDelegate.GetObjectID);
               FNativeEdit.addTarget(FDelegate.GetObjectID, sel_getUid('EditingChanged'), UIControlEventEditingChanged);
               TNeoNativeLayerManager.AttachFocusedEditView(Pointer(FNativeEdit));
               End;

            FNativeEdit.setFrame(LRect);
            FNativeEdit.setText(StrToNSStr(FText));
            ApplyNativeHint;
            FNativeEdit.setFont(GetNativeFont);
            FNativeEdit.setKeyboardType(GetNativeKeyboardType);
            FNativeEdit.setSecureTextEntry(FPassword);
            FNativeEdit.setEnabled(Not FReadOnly);
            ApplyNativeBackground;
            
            Case FHorzAlign Of
               TTextAlign.Center : FNativeEdit.setTextAlignment(NSTextAlignmentCenter);
               TTextAlign.Trailing: FNativeEdit.setTextAlignment(NSTextAlignmentRight);
            Else
               FNativeEdit.setTextAlignment(NSTextAlignmentLeft);
            End;

            FNativeEdit.setHidden(False);
            FNativeEditorVisible := True;
            End;
      End);
   {$ENDIF}
End;

{ INeoNativeZOrderControl }

Procedure TNeoEditProxyiOS.BringNativeToFront;
Begin
{$IFDEF IOS}
If FMultiline Then
   Begin
   If Not Assigned(FNativeMemo) Then Exit;
   TThread.Queue(Nil, procedure
      Begin
      Try
         TNeoNativeLayerManager.EnforceFocusedEditTier(Pointer(FNativeMemo));
      Except
         End;
      End);
   End
Else
   Begin
   If Not Assigned(FNativeEdit) Then Exit;
   TThread.Queue(Nil, procedure
      Begin
      Try
         TNeoNativeLayerManager.EnforceFocusedEditTier(Pointer(FNativeEdit));
      Except
         End;
      End);
   End;
{$ENDIF}
End;

Procedure TNeoEditProxyiOS.SendNativeToBack;
Begin
{$IFDEF IOS}
If FMultiline Then
   Begin
   If Not Assigned(FNativeMemo) Then Exit;
   TThread.Queue(Nil, procedure
      Begin
      Try
         TNeoNativeLayerManager.SendBackgroundToBack(Pointer(FNativeMemo));
         FNativeMemo.setHidden(True);
      Except
         End;
      End);
   End
Else
   Begin
   If Not Assigned(FNativeEdit) Then Exit;
   TThread.Queue(Nil, procedure
      Begin
      Try
         TNeoNativeLayerManager.SendBackgroundToBack(Pointer(FNativeEdit));
         FNativeEdit.setHidden(True);
      Except
         End;
      End);
   End;
{$ENDIF}
End;

{$IFDEF IOS}
Function TNeoEditProxyiOS.GetNativeColor(Const aColor : TAlphaColor) : UIColor;
Begin
Result := TUIColor.Wrap(TUIColor.OCClass.colorWithRed(
   TAlphaColorRec(aColor).R / 255.0,
   TAlphaColorRec(aColor).G / 255.0,
   TAlphaColorRec(aColor).B / 255.0,
   TAlphaColorRec(aColor).A / 255.0));
End;

Procedure TNeoEditProxyiOS.ApplyNativeBackground;
Begin
If (FBackgroundColor = TAlphaColors.Null) Or (TAlphaColorRec(FBackgroundColor).A = 0) Then
   Begin
   If FNativeEdit <> Nil Then
      FNativeEdit.setBackgroundColor(TUIColor.OCClass.clearColor);
   If FNativeMemo <> Nil Then
      FNativeMemo.setBackgroundColor(TUIColor.OCClass.clearColor);
   End
Else
   Begin
   If FNativeEdit <> Nil Then
      FNativeEdit.setBackgroundColor(GetNativeColor(FBackgroundColor));
   If FNativeMemo <> Nil Then
      FNativeMemo.setBackgroundColor(GetNativeColor(FBackgroundColor));
   End;
End;

Function TNeoEditProxyiOS.GetNativeFont : UIFont;
Var
   LWeight    : Single;
   LTraits    : NSDictionary;
   LAttrs     : NSDictionary;
   LDescriptor: UIFontDescriptor;
   LFont      : UIFont;
Begin
{$IFDEF IOS}
LWeight := 0;
Case FFontWeight Of
   TSkFontWeight.Thin, TSkFontWeight.ExtraLight : LWeight := -0.40;
   TSkFontWeight.Light                          : LWeight := -0.20;
   TSkFontWeight.Medium                         : LWeight :=  0.23;
   TSkFontWeight.SemiBold                       : LWeight :=  0.30;
   TSkFontWeight.Bold                           : LWeight :=  0.40;
   TSkFontWeight.ExtraBold                      : LWeight :=  0.56;
   TSkFontWeight.Black                          : LWeight :=  0.62;
End;
If FFontName <> '' Then
   Begin
   LTraits := TNSDictionary.dictionaryWithObject(
      TNSNumber.OCClass.numberWithFloat(LWeight),
      UIFontWeightTrait);
   LAttrs := TNSDictionary.dictionaryWithObjectsAndKeys(
      StrToNSStr(FFontName), UIFontDescriptorFamilyAttribute,
      LTraits, UIFontDescriptorTraitsAttribute,
      nil);
   LDescriptor := TUIFontDescriptor.OCClass.fontDescriptorWithFontAttributes(LAttrs);
   LFont := TUIFont.OCClass.fontWithDescriptor(LDescriptor, FFontSize * FScale);
   If LFont <> Nil Then
      Exit(LFont);
   LFont := TUIFont.OCClass.fontWithName_size(StrToNSStr(FFontName), FFontSize * FScale);
   If LFont <> Nil Then
      Exit(LFont);
   End;
Result := TUIFont.OCClass.systemFontOfSize_weight(FFontSize * FScale, LWeight);
{$ELSE}
Result := Nil;
{$ENDIF}
End;

Procedure TNeoEditProxyiOS.ApplyNativeHint;
Var
   LAttrs : NSDictionary;
Begin
If FNativeEdit = Nil Then Exit;
If FHint = '' Then
   Begin
   FNativeEdit.setPlaceholder(Nil);
   FNativeEdit.setAttributedPlaceholder(Nil);
   Exit;
   End;
LAttrs := TNSDictionary.dictionaryWithObject(
   GetNativeColor(FHintColor),
   NSForegroundColorAttributeName);
FNativeEdit.setAttributedPlaceholder(
   TNSAttributedString.Wrap(TNSAttributedString.OCClass.alloc.initWithString_attributes(
      StrToNSStr(FHint), LAttrs)));
End;
{$ENDIF}

End.
