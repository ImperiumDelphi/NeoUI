{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}Unit NeoUI.EditProxy.Android;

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
   NeoUI.CoreControl,
   {$IFDEF ANDROID}
   Androidapi.Helpers,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Widget,
   FMX.Helpers.Android,
   FMX.Platform.Android,
   Androidapi.Log,
   Androidapi.JNI.TextMethod,
   {$ENDIF}
   FMX.Forms,
   NeoUI.CoreText,
   System.Messaging,
   NeoUI.NativeLayer,
   NeoUI.TouchManager;

Type
   TNeoEditProxyAndroid = Class;

   {$IFDEF ANDROID}
   TNeoTextWatcher = Class(TJavaLocal, JTextWatcher)
   Private
      [Weak] FOwner : TNeoEditProxyAndroid;
   Public
      Constructor Create;
      Procedure SetOwner(aOwner : TNeoEditProxyAndroid);
      Procedure afterTextChanged(editable: JEditable); cdecl;
      Procedure beforeTextChanged(sequence: JCharSequence; start, count, after: Integer); cdecl;
      Procedure onTextChanged(sequence: JCharSequence; start, before, count: Integer); cdecl;
   End;

   TNeoFocusChangeListener = Class(TJavaLocal, JView_OnFocusChangeListener)
   Private
      [Weak] FOwner : TNeoEditProxyAndroid;
   Public
      Constructor Create;
      Procedure SetOwner(aOwner : TNeoEditProxyAndroid);
      Procedure onFocusChange(v: JView; hasFocus: Boolean); cdecl;
   End;

   TNeoEditorActionListener = Class(TJavaLocal, JTextView_OnEditorActionListener)
   Private
      [Weak] FOwner : TNeoEditProxyAndroid;
   Public
      Constructor Create;
      Procedure SetOwner(aOwner : TNeoEditProxyAndroid);
      Function  onEditorAction(v: JTextView; actionId: Integer; event: JKeyEvent): Boolean; cdecl;
   End;

   TNeoShowImeRunnable = Class(TJavaLocal, JRunnable)
   Private
      [Weak] FOwner : TNeoEditProxyAndroid;
   Public
      Constructor Create(aOwner : TNeoEditProxyAndroid);
      Procedure run; cdecl;
   End;
   {$ENDIF}

   TNeoEditProxyAndroid = Class(TInterfacedObject, INeoEditProxy, INeoNativeZOrderControl)
   Private
      { Shared Native Resources (Singleton Pattern) }
      Class
         Var
            FActiveProxy          : TNeoEditProxyAndroid;
            FNativeEdit           : JEditText;
            FTextWatcher          : TNeoTextWatcher;
            FFocusChangeListener  : TNeoFocusChangeListener;
            FEditorActionListener : TNeoEditorActionListener;
            FSuppressFocusLoss    : Boolean;
            FIgnoringTextChange   : Boolean;
   Private
      FText : String;
      FHint : String;
      FHintColor : TAlphaColor;
      FTextColor : TAlphaColor;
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
      FVTextAlign: TTextAlign;
      FHorzAlign : TTextAlign;
      FMultiline : Boolean;
      FMinLines  : Integer;
      FMaxLines  : Integer;
      FAutoHeight: Boolean;
      FNativeEditorVisible : Boolean;
      FWantKeyboard        : Boolean;
      FShowImeRunnable     : TNeoShowImeRunnable;
      [Weak] FParentHandle : TWindowHandle;
      [Weak] FOwner : TNeoCoreControl;
      
      Procedure UpdateNative;
      Procedure ApplyNativeOnUiThread(const aPresentFocused : Boolean; const aSelStart, aSelLen : Integer);
      Procedure ApplySelectionOnUi(aStart, aLength : Integer);
      Procedure ApplyGravity;
      Procedure ApplyNativeBackground;
      Procedure ApplyMultilineNativeSettings;
      Function  GetNativeGravity: Integer;
      Function  GetNativeInputType: Integer;
      Function  GetNativeTypeface : JTypeface;
      Procedure SyncTextFromNative;
      Procedure SyncOwner;
    procedure DoHideNativeEditorSynced;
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
      Procedure SetTextColor(Const aColor : TAlphaColor);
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
      Function  GetNativeEditorView : IInterface;
      Procedure SyncScrollViewport;
      Procedure PresentNativeEditor(const aSelStart, aSelLen : Integer);
      { Fecha o JEditText somente após o overlay Skia repintar (evita flash do mapa no buraco) }
      Procedure HideNativeEditorSynced;
      { INeoNativeZOrderControl }
      Procedure BringNativeToFront;
      Procedure SendNativeToBack;
   End;

Implementation

{ TNeoTextWatcher }

{$IFDEF ANDROID}
Constructor TNeoTextWatcher.Create;
Begin
Inherited Create;
FOwner := Nil;
End;

Procedure TNeoTextWatcher.SetOwner(aOwner: TNeoEditProxyAndroid);
Begin
FOwner := aOwner;
End;

Procedure TNeoTextWatcher.afterTextChanged(editable: JEditable);
Begin
End;

Procedure TNeoTextWatcher.beforeTextChanged(sequence: JCharSequence; start, count, after: Integer);
Begin
End;

Procedure TNeoTextWatcher.onTextChanged(sequence: JCharSequence; start, before, count: Integer);
Var
   LText          : String;
   LOwner         : TNeoEditProxyAndroid;
   LGlobalActive  : TNeoEditProxyAndroid;
Begin
If TNeoEditProxyAndroid.FIgnoringTextChange Then
   Exit;
LOwner := FOwner; // CAPTURA LOCAL IMEDIATA (Padr�o Legado)
If LOwner <> Nil Then
   Begin
   LText := JCharSequenceToStr(sequence); // Converte o texto no exato momento do evento
   LOwner.FText := LText;
   Log.d('NeoEdit watcher len=' + Length(LText).ToString + ' start=' + start.ToString +
      ' before=' + before.ToString + ' count=' + count.ToString + ' text=' + Copy(LText, 1, 40));

   { Queue na UI executa na hora, ainda dentro do setText do Android.
     ForceQueue deixa o OnChange da mascara rodar depois que o setText volta. }
   TThread.ForceQueue(Nil,
      Procedure
      Begin
      Log.d('NeoEdit watcher deferred');
      If (LOwner <> Nil) And (TNeoEditProxyAndroid.FActiveProxy = LOwner) And Assigned(LOwner.FOnChange) Then
         LOwner.FOnChange(LText);
      End);
   End;
End;

{ TNeoFocusChangeListener }

Constructor TNeoFocusChangeListener.Create;
Begin
Inherited Create;
FOwner := Nil;
End;

Procedure TNeoFocusChangeListener.SetOwner(aOwner: TNeoEditProxyAndroid);
Begin
FOwner := aOwner;
End;

Procedure TNeoFocusChangeListener.onFocusChange(v: JView; hasFocus: Boolean);
Var
   LOwner : TNeoEditProxyAndroid;
Begin
LOwner := FOwner;
If (LOwner = Nil) Or hasFocus Then
   Exit;
If LOwner <> TNeoEditProxyAndroid.FActiveProxy Then
   Exit;
If TNeoEditProxyAndroid.FSuppressFocusLoss Or TouchManager.IsSuppressingNativeEditFocusLoss Or
   TouchManager.IsCapturingNativeEditorTouch Then
   Begin
   Log.d('NeoEdit focusLoss suppressed');
   Exit;
   End;
Log.d('NeoEdit focusLoss queue');
TThread.ForceQueue(Nil,
   Procedure
   Begin
   Log.d('NeoEdit focusLoss run');
   If (LOwner <> Nil) And (LOwner.FOwner <> Nil) And Not LOwner.FOwner.IsDestroying Then
      Begin
      LOwner.FOwner.HitTest(True);
      (LOwner.FOwner As INeoFocusable).KillFocus;
      End;
   End);
End;

{ TNeoEditorActionListener }

Constructor TNeoEditorActionListener.Create;
Begin
Inherited Create;
FOwner := Nil;
End;

Procedure TNeoEditorActionListener.SetOwner(aOwner: TNeoEditProxyAndroid);
Begin
FOwner := aOwner;
End;

Function TNeoEditorActionListener.onEditorAction(v: JTextView; actionId: Integer; event: JKeyEvent): Boolean;
Var
   Handled : Boolean;
   LOwner  : TNeoEditProxyAndroid;
Begin
Result  := False;
LOwner  := FOwner; // Captura local
If actionId = TJEditorInfo.JavaClass.IME_ACTION_DONE Then
   Begin
   If LOwner <> Nil Then
      TThread.ForceQueue(Nil,
         Procedure
         Begin
         Log.d('NeoEdit imeDone');
         If (LOwner <> Nil) And (LOwner.FOwner <> Nil) And Not LOwner.FOwner.IsDestroying Then
            Begin
            LOwner.FOwner.HitTest(True);
            (LOwner.FOwner As INeoFocusable).KillFocus;
            End;
         End);
   Result := True;
   End;
End;

Constructor TNeoShowImeRunnable.Create(aOwner: TNeoEditProxyAndroid);
Begin
Inherited Create;
FOwner := aOwner;
End;

Procedure TNeoShowImeRunnable.run;
Var
   LView : JView;
   LImm  : JInputMethodManager;
   LOk   : Boolean;
Begin
If (FOwner = Nil) Or (Not FOwner.FWantKeyboard) Then
   Exit;
If (TNeoEditProxyAndroid.FActiveProxy <> FOwner) Or (Not FOwner.FNativeEditorVisible) Then
   Exit;
If FOwner.FNativeEdit = Nil Then
   Exit;
LView := JView(FOwner.FNativeEdit);
If Not LView.isFocused Then
   Exit;
LImm := TJInputMethodManager.Wrap(
   (TAndroidHelper.Context.getSystemService(TJContext.JavaClass.INPUT_METHOD_SERVICE) as ILocalObject).GetObjectID);
LOk := LImm.showSoftInput(LView, TJInputMethodManager.JavaClass.SHOW_IMPLICIT);
Log.d('NeoEdit ime frame w=' + LView.getWidth.ToString + ' h=' + LView.getHeight.ToString +
   ' ok=' + BoolToStr(LOk, True));
End;
{$ENDIF}

{ TNeoEditProxyAndroid }

Constructor TNeoEditProxyAndroid.Create(aOwner: TNeoCoreControl);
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
FMinLines   := 1;
FMaxLines   := 0;
FAutoHeight := False;
FHintColor  := TAlphaColors.Gray;
FTextColor  := TAlphaColors.Black;
FBackgroundColor := TAlphaColors.Null;
FNativeEditorVisible := False;
End;

Destructor TNeoEditProxyAndroid.Destroy;
Begin
If FActiveProxy = Self Then Detach;
{$IFDEF ANDROID}
If (FNativeEdit <> Nil) And (FShowImeRunnable <> Nil) Then
   JView(FNativeEdit).removeCallbacks(JRunnable(FShowImeRunnable));
FreeAndNil(FShowImeRunnable);
{$ENDIF}
Inherited Destroy;
End;

Procedure TNeoEditProxyAndroid.SyncOwner;
Begin
Log.d('Sync Owner');
{$IFDEF ANDROID}
If FTextWatcher <> Nil Then
   Begin
   If FActiveProxy = Self Then FTextWatcher.SetOwner(Self) Else FTextWatcher.SetOwner(Nil);
   End;
If FFocusChangeListener <> Nil Then
   Begin
   If FActiveProxy = Self Then FFocusChangeListener.SetOwner(Self) Else FFocusChangeListener.SetOwner(Nil);
   End;
If FEditorActionListener <> Nil Then
   Begin
   If FActiveProxy = Self Then FEditorActionListener.SetOwner(Self) Else FEditorActionListener.SetOwner(Nil);
   End;
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.Attach(Const aParentHandle: TWindowHandle; Const aBounds: TRectF);
Begin
FParentHandle := aParentHandle;
FBounds       := aBounds;
End;

Procedure TNeoEditProxyAndroid.DoHideNativeEditorSynced;
Begin
If Not FNativeEditorVisible Then
   Exit;
If FActiveProxy <> Self Then
   Exit;
FNativeEditorVisible := False;
FWantKeyboard := False;
If FNativeEdit = Nil Then
   Exit;
JView(FNativeEdit).setVisibility(TJView.JavaClass.INVISIBLE);
JView(FNativeEdit).clearFocus;
TNeoNativeLayerManager.ClearFocusedEditTier;
FSuppressFocusLoss := False;
TouchManager.ClearNativeEditorTouchCapture;
TNeoNativeLayerManager.EnforceOverlayTier;
End;

Procedure TNeoEditProxyAndroid.HideNativeEditorSynced;

Begin
{$IFDEF ANDROID}
If TThread.CurrentThread.ThreadID = MainThreadID Then
   DoHideNativeEditorSynced
Else
   TThread.Synchronize(Nil, DoHideNativeEditorSynced);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.Detach;
Begin
If FActiveProxy = Self Then
   Begin
   FActiveProxy := Nil;
   SyncOwner; // Limpa propriet�rios dos listeners (Padr�o Legado)
   If FOwner <> Nil Then FOwner.HitTest(True);
   HideNativeEditorSynced;
   End;
End;

Procedure TNeoEditProxyAndroid.SetBounds(Const aBounds: TRectF);
Begin
FBounds := aBounds;
{$IFDEF ANDROID}
If FActiveProxy = Self Then
   CallInUIThread(
      Procedure
      Var
         LPar : JViewGroup_LayoutParams;
      Begin
      If FNativeEdit <> Nil Then
         Begin
         JView(FNativeEdit).setX(FBounds.Left);
         JView(FNativeEdit).setY(FBounds.Top);
         LPar        := JView(FNativeEdit).getLayoutParams;
         LPar.width  := Trunc(FBounds.Width);
         LPar.height := Trunc(FBounds.Height);
         JView(FNativeEdit).setLayoutParams(LPar);
         ApplyMultilineNativeSettings;
         End;
      End);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SetText(Const aText: String);
{$IFDEF ANDROID}
Var
   LText : String;
{$ENDIF}
Begin
If FText <> aText Then
   Begin
   FText := aText;
   {$IFDEF ANDROID}
   LText := FText;
   // Apenas atualiza o Singleton se este proxy for o dono atual dele
   If (FNativeEdit <> Nil) And (FActiveProxy = Self) Then
      CallInUIThread(
         Procedure
         Begin
         If (FNativeEdit = Nil) Or (FActiveProxy <> Self) Then
            Exit;
         TNeoEditProxyAndroid.FIgnoringTextChange := True;
         Try
            JTextView(FNativeEdit).setText(StrToJCharSequence(LText));
            ApplySelectionOnUi(Length(LText), 0);
         Finally
            TNeoEditProxyAndroid.FIgnoringTextChange := False;
            End;
         End);
   {$ENDIF}
   End;
End;

Function TNeoEditProxyAndroid.GetText: String;
Begin
Result := FText;
End;

Procedure TNeoEditProxyAndroid.SyncTextFromNative;
Begin
// A chamada sincrona de m�todos JNI de UI travava a Thead principal.
// FText � mantido perfeitamente atualizado pelo watcher interno TNeoTextWatcher.
End;

Procedure TNeoEditProxyAndroid.SetHint(Const aHint: String);
Begin
If FHint = aHint Then Exit;
FHint := aHint;
UpdateNative;
End;

Procedure TNeoEditProxyAndroid.SetTextColor(Const aColor : TAlphaColor);
Begin
If FTextColor <> aColor Then
   Begin
   FTextColor := aColor;
   UpdateNative;
   End;
End;

Procedure TNeoEditProxyAndroid.SetHintColor(Const aColor: TAlphaColor);
Begin
If FHintColor <> aColor Then
   Begin
   FHintColor := aColor;
   UpdateNative;
   End;
End;

Procedure TNeoEditProxyAndroid.SetBackgroundColor(Const aColor: TAlphaColor);
Begin
If FBackgroundColor <> aColor Then
   Begin
   FBackgroundColor := aColor;
   UpdateNative;
   End;
End;

Procedure TNeoEditProxyAndroid.ApplyNativeBackground;
Begin
{$IFDEF ANDROID}
If FNativeEdit = Nil Then
   Exit;
JView(FNativeEdit).setBackgroundTintList(Nil);
If (FBackgroundColor = TAlphaColors.Null) Or (TAlphaColorRec(FBackgroundColor).A = 0) Then
   JTextView(FNativeEdit).setBackgroundColor(TJColor.JavaClass.TRANSPARENT)
Else
   JTextView(FNativeEdit).setBackgroundColor(TAndroidHelper.AlphaColorToJColor(FBackgroundColor));
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SetInputType(Const aType: Integer);
Begin
If FInputType = TNeoInputType(aType) Then Exit;
FInputType := TNeoInputType(aType);
UpdateNative;
End;

Procedure TNeoEditProxyAndroid.SetPassword(Const aVisible: Boolean);
Begin
If FPassword = aVisible Then Exit;
FPassword := aVisible;
UpdateNative;
End;

Procedure TNeoEditProxyAndroid.SetReadOnly(Const aValue: Boolean);
Begin
If FReadOnly = aValue Then Exit;
FReadOnly := aValue;
UpdateNative;
End;

Procedure TNeoEditProxyAndroid.SetMaxLength(Const aValue: Integer);
Begin
If FMaxLength = aValue Then Exit;
FMaxLength := aValue;
UpdateNative;
End;

Procedure TNeoEditProxyAndroid.SetFocus;
Begin
{$IFDEF ANDROID}
If FActiveProxy <> Self Then
   Begin
   Log.d('SetFocus');
   FActiveProxy := Self;
   SyncOwner;
   UpdateNative;
   If FOwner <> Nil Then FOwner.HitTest(True);
   If FNativeEdit <> Nil Then
      CallInUIThread(
         Procedure
         Begin
         Log.d('RequestFocus FNativeEdit');
         { Garante visibilidade e z-order antes de pedir foco }
         JView(FNativeEdit).setVisibility(TJView.JavaClass.VISIBLE);
         TNeoNativeLayerManager.EnforceFocusedEditTier(Pointer(FNativeEdit));
         JView(FNativeEdit).requestFocus;
         End);
   End;
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.KillFocus;
Begin
If FOwner <> Nil Then FOwner.HitTest(True);
End;

Procedure TNeoEditProxyAndroid.ApplySelectionOnUi(aStart, aLength: Integer);
Var
   LEnd, LJava : Integer;
Begin
{$IFDEF ANDROID}
If FNativeEdit = Nil Then
   Begin
   Log.d('NeoEdit sel skip nil');
   Exit;
   End;
Try
   LJava := JTextView(FNativeEdit).length;
   If aStart < 0 Then
      aStart := 0;
   If aLength < 0 Then
      aLength := 0;
   If aStart > LJava Then
      aStart := LJava;
   LEnd := aStart + aLength;
   If LEnd > LJava Then
      LEnd := LJava;
   Log.d('NeoEdit sel java=' + LJava.ToString + ' ' + aStart.ToString + '..' + LEnd.ToString +
      ' ftext=' + Length(FText).ToString);
   FNativeEdit.setSelection(aStart, LEnd);
Except
   On E: Exception Do
      Log.d('NeoEdit sel FAIL ' + E.ClassName + ': ' + E.Message);
End;
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.GetSelection(Out aStart, aLength: Integer);
{$IFDEF ANDROID}
Var
   LStart, LEnd : Integer;
{$ENDIF}
Begin
aStart  := Length(FText);
aLength := 0;
{$IFDEF ANDROID}
If FNativeEdit = Nil Then Exit;
Try
   LStart := JTextView(FNativeEdit).getSelectionStart;
   LEnd   := JTextView(FNativeEdit).getSelectionEnd;
   If LStart < 0 Then LStart := 0;
   If LEnd < LStart Then LEnd := LStart;
   aStart  := LStart;
   aLength := LEnd - LStart;
Except
   aStart  := Length(FText);
   aLength := 0;
End;
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SetSelection(aStart, aLength: Integer);
Begin
{$IFDEF ANDROID}
Log.d('NeoEdit SetSelection start=' + aStart.ToString + ' len=' + aLength.ToString +
   ' ftext=' + Length(FText).ToString + ' native=' + BoolToStr(FNativeEdit <> Nil, True));
If FNativeEdit <> Nil Then
   CallInUIThread(
      Procedure
      Begin
      ApplySelectionOnUi(aStart, aLength);
      End);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SetOnChange(Const aEvent: TProc<String>);
Begin
FOnChange := aEvent;
End;

Procedure TNeoEditProxyAndroid.SetVisible(Const aValue: Boolean);
Begin
{$IFDEF ANDROID}
If aValue Then
   CallInUIThread(
      Procedure
      Begin
      If FNativeEdit <> Nil Then
         Begin
         JView(FNativeEdit).setVisibility(TJView.JavaClass.VISIBLE);
         FNativeEditorVisible := True;
         TNeoNativeLayerManager.EnforceFocusedEditTier(Pointer(FNativeEdit));
         End;
      End)
Else
   HideNativeEditorSynced;
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SetFont(const aFontName: String; const aFontSize, aScale: Single; const aFontWeight: TSkFontWeight);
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

Procedure TNeoEditProxyAndroid.OpenKeyboard;
Begin
{$IFDEF ANDROID}
CallInUIThread(
   Procedure
   Var
      Imm : JInputMethodManager;
   Begin
   JView(FNativeEdit).requestFocus;
   Imm := TJInputMethodManager.Wrap((TAndroidHelper.Context.getSystemService(TJContext.JavaClass.INPUT_METHOD_SERVICE) as ILocalObject).GetObjectID);
   Imm.showSoftInput(JView(FNativeEdit), 0);
   End);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.CloseKeyboard;
Begin
{$IFDEF ANDROID}
CallInUIThread(
   Procedure
   Var
      Imm : JInputMethodManager;
   Begin
   FWantKeyboard := False;
   Imm := TJInputMethodManager.Wrap((TAndroidHelper.Context.getSystemService(TJContext.JavaClass.INPUT_METHOD_SERVICE) as ILocalObject).GetObjectID);
   Imm.hideSoftInputFromWindow(JView(FNativeEdit).getWindowToken, 0);
   End);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SyncScrollViewport;
Begin
End;

Function TNeoEditProxyAndroid.GetNativeEditorView : IInterface;
Begin
Result := Nil;
{$IFDEF ANDROID}
If FNativeEdit <> Nil Then
   Result := FNativeEdit;
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.PresentNativeEditor(const aSelStart, aSelLen : Integer);
Begin
{$IFDEF ANDROID}
Log.d('NeoEdit Present sel=' + aSelStart.ToString + ',' + aSelLen.ToString +
   ' ftext=' + Length(FText).ToString + ' max=' + FMaxLength.ToString);
FActiveProxy := Self;
SyncOwner;
CallInUIThread(
   Procedure
   Begin
   ApplyNativeOnUiThread(True, aSelStart, aSelLen);
   End);
Log.d('NeoEdit Present back');
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.ApplyNativeOnUiThread(const aPresentFocused : Boolean; const aSelStart, aSelLen : Integer);
Var
   LPar     : JViewGroup_LayoutParams;
   LFilters : TJavaObjectArray<JInputFilter>;
   LImm     : JInputMethodManager;
   LOk      : Boolean;
Begin
{$IFDEF ANDROID}
If FActiveProxy <> Self Then
   Begin
   Log.d('NeoEdit apply skip inactive');
   Exit;
   End;
Log.d('NeoEdit apply enter focused=' + BoolToStr(aPresentFocused, True) +
   ' sel=' + aSelStart.ToString + ',' + aSelLen.ToString +
   ' ftext=' + Length(FText).ToString + ' max=' + FMaxLength.ToString +
   ' nativeNil=' + BoolToStr(FNativeEdit = Nil, True));
Try

If FNativeEdit = Nil Then
   Begin
   Log.d('NeoEdit apply create');
   FNativeEdit := TJEditText.JavaClass.init(TAndroidHelper.Context);
   FNativeEdit.setPadding(0, 0, 0, 0);
   FNativeEdit.setIncludeFontPadding(False);
   FNativeEdit.setHeight(Trunc(FBounds.Height));
   FNativeEdit.setMinimumHeight(0);
   FNativeEdit.setMinimumWidth(0);
   JView(FNativeEdit).setClickable(True);
   JView(FNativeEdit).setFocusable(True);
   JView(FNativeEdit).setFocusableInTouchMode(True);

   FTextWatcher := TNeoTextWatcher.Create;
   FTextWatcher.SetOwner(Self);
   FNativeEdit.addTextChangedListener(FTextWatcher);

   FFocusChangeListener := TNeoFocusChangeListener.Create;
   FFocusChangeListener.SetOwner(Self);
   JView(FNativeEdit).setOnFocusChangeListener(FFocusChangeListener);

   FEditorActionListener := TNeoEditorActionListener.Create;
   FEditorActionListener.SetOwner(Self);
   FNativeEdit.setOnEditorActionListener(FEditorActionListener);

   TNeoNativeLayerManager.AttachFocusedEditView(JView(FNativeEdit));
   Log.d('NeoEdit apply attached');
   End;

Log.d(Format('NeoEdit apply layout %.1f,%.1f %.0fx%.0f', [FBounds.Left, FBounds.Top, FBounds.Width, FBounds.Height]));
JView(FNativeEdit).setX(FBounds.Left);
JView(FNativeEdit).setY(FBounds.Top);
LPar := JView(FNativeEdit).getLayoutParams;
If LPar = Nil Then
   LPar := TJViewGroup_LayoutParams.JavaClass.init(Trunc(FBounds.Width), Trunc(FBounds.Height));
LPar.width  := Trunc(FBounds.Width);
LPar.height := Trunc(FBounds.Height);
JView(FNativeEdit).setLayoutParams(LPar);
Log.d('NeoEdit apply setText len=' + Length(FText).ToString);
TNeoEditProxyAndroid.FIgnoringTextChange := True;
Try
   JTextView(FNativeEdit).setText(StrToJCharSequence(FText));
Finally
   TNeoEditProxyAndroid.FIgnoringTextChange := False;
   End;
JTextView(FNativeEdit).setHint(StrToJCharSequence(FHint));
Log.d('NeoEdit apply typeface font=' + FFontName);
JTextView(FNativeEdit).setTypeface(GetNativeTypeface);
JTextView(FNativeEdit).setTextSize(0, FFontSize * FScale);
ApplyNativeBackground;
JTextView(FNativeEdit).setTextColor(TAndroidHelper.AlphaColorToJColor(FTextColor));
JTextView(FNativeEdit).setHintTextColor(TAndroidHelper.AlphaColorToJColor(FHintColor));

Log.d('NeoEdit apply filters max=' + FMaxLength.ToString);
If FMaxLength > 0 Then
   Begin
   LFilters          := TJavaObjectArray<JInputFilter>.Create(1);
   LFilters.Items[0] := JInputFilter(TJInputFilter_LengthFilter.JavaClass.init(FMaxLength));
   JTextView(FNativeEdit).setFilters(LFilters);
   End
Else
   JTextView(FNativeEdit).setFilters(TJavaObjectArray<JInputFilter>.Create(0));

Log.d('NeoEdit apply inputType=' + Integer(FInputType).ToString);
JTextView(FNativeEdit).setInputType(GetNativeInputType);

ApplyMultilineNativeSettings;
JView(FNativeEdit).invalidate;

If aPresentFocused Then
   Begin
   Log.d('NeoEdit apply focus');
   TNeoEditProxyAndroid.FSuppressFocusLoss := True;
   TNeoNativeLayerManager.EnforceFocusedEditTier(Pointer(FNativeEdit));
   JView(FNativeEdit).setVisibility(TJView.JavaClass.VISIBLE);
   FNativeEditorVisible := True;
   JView(FNativeEdit).setFocusable(True);
   JView(FNativeEdit).setFocusableInTouchMode(True);
   JView(FNativeEdit).requestFocus;
   ApplySelectionOnUi(aSelStart, aSelLen);
   LImm := TJInputMethodManager.Wrap(
      (TAndroidHelper.Context.getSystemService(TJContext.JavaClass.INPUT_METHOD_SERVICE) as ILocalObject).GetObjectID);
   FWantKeyboard := True;
   LOk := LImm.showSoftInput(JView(FNativeEdit), TJInputMethodManager.JavaClass.SHOW_IMPLICIT);
   Log.d('NeoEdit ime implicit=' + BoolToStr(LOk, True) +
      ' focused=' + BoolToStr(JView(FNativeEdit).isFocused, True));
   { O 1º showSoftInput cai fora se a view acabou de entrar na janela.
     O post repete no frame seguinte, com o editor ainda em foco.
     Se o foco já saiu, FWantKeyboard está falso e o teclado não pisca. }
   If FShowImeRunnable = Nil Then
      FShowImeRunnable := TNeoShowImeRunnable.Create(Self);
   JView(FNativeEdit).post(JRunnable(FShowImeRunnable));
   If FOwner <> Nil Then
      FOwner.Invalidate(FOwner);
   TThread.CreateAnonymousThread(
      Procedure
      Begin
      Sleep(500);
      TThread.Queue(Nil,
         Procedure
         Begin
         TNeoEditProxyAndroid.FSuppressFocusLoss := False;
         End);
      End).FreeOnTerminate := True;
   End;
Log.d('NeoEdit apply done');
Except
   On E: Exception Do
      Log.d('NeoEdit apply FAIL ' + E.ClassName + ': ' + E.Message);
End;
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.UpdateNative;
Begin
{$IFDEF ANDROID}
If FActiveProxy <> Self Then Exit;
CallInUIThread(
   Procedure
   Begin
   ApplyNativeOnUiThread(False, 0, 0);
   End);
{$ENDIF}
End;

Function TNeoEditProxyAndroid.GetNativeGravity: Integer;
Begin
Case FHorzAlign Of
   TTextAlign.Trailing : Result := TJGravity.JavaClass.RIGHT;
   TTextAlign.Center   : Result := TJGravity.JavaClass.CENTER_HORIZONTAL;
Else
   Result := TJGravity.JavaClass.LEFT;
End;
If FMultiline Then
   { Multiline: texto sempre no topo; scroll quando a altura fixa é menor que o conteúdo }
   Result := Result Or TJGravity.JavaClass.TOP
Else
   Result := Result Or TJGravity.JavaClass.CENTER_VERTICAL;
End;

Procedure TNeoEditProxyAndroid.SetHorzAlign(const aValue: TTextAlign);
Begin
FHorzAlign := aValue;
{$IFDEF ANDROID}
If (FNativeEdit <> Nil) And (FActiveProxy = Self) Then
   CallInUIThread(Procedure Begin ApplyGravity; End);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.ApplyGravity;
Begin
{$IFDEF ANDROID}
If FNativeEdit <> Nil Then
   JTextView(FNativeEdit).setGravity(GetNativeGravity);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.ApplyMultilineNativeSettings;
Begin
{$IFDEF ANDROID}
If FNativeEdit = Nil Then
   Exit;
If FMultiline Then
   Begin
   JTextView(FNativeEdit).setSingleLine(False);
   JTextView(FNativeEdit).setScrollContainer(True);
   JTextView(FNativeEdit).setVerticalScrollBarEnabled(True);
   JTextView(FNativeEdit).setMovementMethod(TJScrollingMovementMethod.JavaClass.getInstance);
   If FMinLines > 1 Then
      JTextView(FNativeEdit).setMinLines(FMinLines)
   Else
      JTextView(FNativeEdit).setMinLines(1);
   If FMaxLines > 0 Then
      JTextView(FNativeEdit).setMaxLines(FMaxLines);
   End
Else
   Begin
   JTextView(FNativeEdit).setSingleLine(True);
   JTextView(FNativeEdit).setScrollContainer(False);
   JTextView(FNativeEdit).setVerticalScrollBarEnabled(False);
   End;
ApplyGravity;
{$ENDIF}
End;

Function TNeoEditProxyAndroid.GetNativeInputType : Integer;
Begin
{$IFDEF ANDROID}
   Case FInputType Of
      TNeoInputType.itText           : Result := TJInputType.JavaClass.TYPE_CLASS_TEXT;
      TNeoInputType.itNumber         : Result := TJInputType.JavaClass.TYPE_CLASS_NUMBER;
      TNeoInputType.itPhone          : Result := TJInputType.JavaClass.TYPE_CLASS_PHONE;
      TNeoInputType.itEmail          : Result := TJInputType.JavaClass.TYPE_CLASS_TEXT   Or TJInputType.JavaClass.TYPE_TEXT_VARIATION_EMAIL_ADDRESS;
      TNeoInputType.itUrl            : Result := TJInputType.JavaClass.TYPE_CLASS_TEXT   Or TJInputType.JavaClass.TYPE_TEXT_VARIATION_URI;
      TNeoInputType.itPassword       : Result := TJInputType.JavaClass.TYPE_CLASS_TEXT   Or TJInputType.JavaClass.TYPE_TEXT_VARIATION_PASSWORD;
      TNeoInputType.itNumberDecimal  : Result := TJInputType.JavaClass.TYPE_CLASS_NUMBER Or TJInputType.JavaClass.TYPE_NUMBER_FLAG_DECIMAL;
      TNeoInputType.itNumberSigned   : Result := TJInputType.JavaClass.TYPE_CLASS_NUMBER Or TJInputType.JavaClass.TYPE_NUMBER_FLAG_SIGNED;
      TNeoInputType.itMultiLine      : Result := TJInputType.JavaClass.TYPE_CLASS_TEXT   Or TJInputType.JavaClass.TYPE_TEXT_FLAG_MULTI_LINE;
      Else               Result := TJInputType.JavaClass.TYPE_CLASS_TEXT;
   End;

   If FMultiline Then
      Result := Result Or TJInputType.JavaClass.TYPE_TEXT_FLAG_MULTI_LINE;
      
   If FPassword Then
      Result := Result Or TJInputType.JavaClass.TYPE_TEXT_VARIATION_PASSWORD;
{$ELSE}
   Result := 0;
{$ENDIF}
End;

Function TNeoEditProxyAndroid.GetNativeTypeface : JTypeface;
Var
   LWeight : Integer;
   LStyle  : Integer;
   LFamily : JTypeface;
Begin
{$IFDEF ANDROID}
LWeight := Integer(FFontWeight);
If LWeight <= 0 Then
   LWeight := Integer(TSkFontWeight.Normal);
If FFontName <> '' Then
   Begin
   LFamily := TJTypeface.JavaClass.create(StringToJString(FFontName), TJTypeface.JavaClass.NORMAL);
   Try
      Log.d('NeoEdit typeface weight=' + LWeight.ToString);
      Result := TJTypeface.JavaClass.create(LFamily, LWeight, False);
   Except
      Log.d('NeoEdit typeface fallback weight=' + LWeight.ToString);
      If LWeight >= Integer(TSkFontWeight.SemiBold) Then
         LStyle := TJTypeface.JavaClass.BOLD
      Else
         LStyle := TJTypeface.JavaClass.NORMAL;
      Result := TJTypeface.JavaClass.create(StringToJString(FFontName), LStyle);
   End;
   End
Else
   Begin
   If LWeight >= Integer(TSkFontWeight.SemiBold) Then
      Result := TJTypeface.JavaClass.DEFAULT_BOLD
   Else
      Result := TJTypeface.JavaClass.DEFAULT;
   End;
{$ELSE}
Result := Nil;
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SetVAlign(Const aValue : TTextAlign);
Begin
If FVTextAlign <> aValue Then
   Begin
   FVTextAlign := aValue;
   {$IFDEF ANDROID}
   If FActiveProxy = Self Then
      CallInUIThread(Procedure Begin ApplyGravity; End);
   {$ENDIF}
   End;
End;

Procedure TNeoEditProxyAndroid.SetMultiline(const aValue: Boolean);
Begin
If FMultiline = aValue Then
   Exit;
FMultiline := aValue;
{$IFDEF ANDROID}
If FActiveProxy = Self Then
   CallInUIThread(
      Procedure
      Begin
      If FNativeEdit <> Nil Then
         Begin
         JTextView(FNativeEdit).setInputType(GetNativeInputType);
         ApplyMultilineNativeSettings;
         End;
      End);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SetMinLines(const aValue: Integer);
Begin
FMinLines := Max(1, aValue);
{$IFDEF ANDROID}
If (FNativeEdit <> Nil) And (FActiveProxy = Self) Then
   CallInUIThread(Procedure Begin ApplyMultilineNativeSettings; End);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SetMaxLines(const aValue: Integer);
Begin
FMaxLines := aValue;
{$IFDEF ANDROID}
If (FNativeEdit <> Nil) And (FActiveProxy = Self) Then
   CallInUIThread(Procedure Begin ApplyMultilineNativeSettings; End);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SetAutoHeight(const aValue: Boolean);
Begin
FAutoHeight := aValue;
End;

Procedure TNeoEditProxyAndroid.SetDecorationOffset(Const aValue: Single);
Begin
// No Android, a decora��o � controlada pelo TNeoEdit
End;

Function TNeoEditProxyAndroid.GetContentHeight: Single;
Var
   LTextDef : TNeoTextDefinitions;
   LScale   : Single;
   LLineH   : Single;
   LMinH    : Single;
   LSaved   : String;
Begin
Result := 0;
If FBounds.Width <= 0 Then
   Exit;
LScale := FScale;
If LScale <= 0 Then
   LScale := 1;
LTextDef := TNeoTextDefinitions.Create(Nil);
Try
   LTextDef.PropFontFamily := FFontName;
   LTextDef.PropFontSize   := FFontSize * LScale;
   LTextDef.PropFontWeight := FFontWeight;
   LTextDef.PropText       := FText;
   If LTextDef.PropText = '' Then
      LTextDef.PropText := 'W';
   If FMultiline Then
      LTextDef.PropWordWrap := True
   Else
      LTextDef.PropWordWrap := False;
   If FMaxLines > 0 Then
      LTextDef.PropMaxLines := FMaxLines;
   Result := TNeoCoreText.MeasureHeight(LTextDef, FBounds.Width);
   LSaved := LTextDef.PropText;
   LTextDef.PropText     := 'W';
   LTextDef.PropMaxLines := 0;
   LLineH := TNeoCoreText.MeasureHeight(LTextDef, FBounds.Width);
   If LLineH <= 0 Then
      LLineH := LTextDef.PropFontSize * 1.2;
   LMinH := Max(1, FMinLines) * LLineH;
   If Result < LMinH Then
      Result := LMinH;
   LTextDef.PropText := LSaved;
Finally
   LTextDef.Free;
   End;
End;

{ INeoNativeZOrderControl }

Procedure TNeoEditProxyAndroid.BringNativeToFront;
Begin
{$IFDEF ANDROID}
If FNativeEdit = Nil Then Exit;
CallInUIThread(
   Procedure
   Begin
   Try
      TNeoNativeLayerManager.EnforceFocusedEditTier(Pointer(FNativeEdit));
      JView(FNativeEdit).invalidate;
   Except
      End;
   End);
{$ENDIF}
End;

Procedure TNeoEditProxyAndroid.SendNativeToBack;
Begin
{$IFDEF ANDROID}
HideNativeEditorSynced;
{$ENDIF}
End;

End.
