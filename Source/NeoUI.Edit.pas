{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
*******************************************************************************}
Unit NeoUI.Edit;

Interface

Uses
   System.Classes,
   System.SysUtils,
   System.StrUtils,
   System.Types,
   System.UITypes,
   System.DateUtils,
   System.Math,
   System.Skia,
   System.Math.Vectors,
   System.Generics.Collections,
   FMX.Controls,
   FMX.Types,
   FMX.Graphics,
   FMX.Platform,
   FMX.Pickers,
   NeoUI.Interfaces,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.CoreText,
   NeoUI.CoreIcon,
   NeoUI.Style.Neumorphism,
   NeoUI.WidgetBase,
   NeoUI.CoreShape,
   NeoUI.Theme,
   NeoUI.Ani,
   NeoUI.VSync,
   NeoUI.Edit.Types;

Type
   TNeoEdit = Class;

   { .InputType.Phone devolve o Edit, no mesmo passo de .Align.Top. }
   TNeoInputTypePicker<T> = Class
   Private
      FApply : TProc<TNeoInputType>;
      FBack  : T;
      Function Pick(aValue : TNeoInputType) : T;
   Public
      Constructor Create(aApply : TProc<TNeoInputType>; aBack : T);
      Function Text          : T;
      Function Number        : T;
      Function Phone         : T;
      Function Email         : T;
      Function Url           : T;
      Function Password      : T;
      Function NumberDecimal : T;
      Function NumberSigned  : T;
      Function MultiLine     : T;
      Function Date          : T;
      Function Time          : T;
      Function DateTime      : T;
   End;

   { .Prompt.Inside devolve o Edit, no mesmo passo de .InputType.Phone. }
   TNeoPromptTypePicker<T> = Class
   Private
      FApply : TProc<TNeoPromptType>;
      FBack  : T;
      Function Pick(aValue : TNeoPromptType) : T;
   Public
      Constructor Create(aApply : TProc<TNeoPromptType>; aBack : T);
      Function Inner  : T;
      Function Inside : T;
      Function Above  : T;
   End;

   INeoDSLEdit = interface
      ['{C0E1000B-5A10-4E21-9B01-00000000000B}']
      Function Decoration : TNeoInputDecoration<TNeoEdit>; Overload;
      Function Decoration(Const aName : String) : TNeoEdit; Overload;
      Function Warning(Const aValue : Boolean) : TNeoEdit;
      Function Text(Const aValue : String) : TNeoEdit; Overload;
      Function TextPrompt(Const aValue : String) : TNeoEdit; Overload;
      Function TextPrompt(Const aLang : TNeoLang; Const aValue : String) : TNeoEdit; Overload;
      Function TextPrompt(Const aItems : Array Of TNeoLangText) : TNeoEdit; Overload;
      Function TextHint(Const aValue : String) : TNeoEdit; Overload;
      Function TextHint(Const aLang : TNeoLang; Const aValue : String) : TNeoEdit; Overload;
      Function TextHint(Const aItems : Array Of TNeoLangText) : TNeoEdit; Overload;
      Function Mask(Const aValue : String) : TNeoEdit;
      Function Currency(Const aMask : String = '#,##0.00') : TNeoEdit;
      Function InputType : TNeoInputTypePicker<TNeoEdit>;
      Function PrefixIcon(Const aValue : String) : TNeoEdit; Overload;
      Function PrefixIcon : TNeoIconDefBuilder<TNeoEdit>; Overload;
      Function SuffixIcon(Const aValue : String) : TNeoEdit; Overload;
      Function Password(Const aValue : Boolean) : TNeoEdit; Overload;
      Function UpperCase(Const aValue : Boolean = True) : TNeoEdit; Overload;
      Function ReadOnly(Const aValue : Boolean) : TNeoEdit; Overload;
      Function MaxLength(Const aValue : Integer) : TNeoEdit; Overload;
      Function Prompt : TNeoPromptTypePicker<TNeoEdit>;
      Function Multiline(Const aValue : Boolean = True) : TNeoEdit; Overload;
      Function MinLines(Const aValue : Integer) : TNeoEdit; Overload;
      Function MaxLines(Const aValue : Integer) : TNeoEdit; Overload;
      Function AutoHeight(Const aValue : Boolean = True) : TNeoEdit; Overload;
      Function MaxHeight(Const aValue : Single) : TNeoEdit; Overload;
      Function MinHeight(Const aValue : Single) : TNeoEdit; Overload;
      Function ColorError(Const aValue : TAlphaColor) : TNeoEdit; Overload;
   End;

   { Componente de Entrada de Texto NeoUI }
   [ComponentPlatformsAttribute(pidAllPlatforms)]
   TNeoEdit = Class(TNeoFocusedWidget, INeoEditSupport, INeoNativeVisibility, INeoNativeEditTouch, INeoDSLEdit)
   Private
      FFocusAniID     : Integer;
      FLabelAniID     : Integer;

      FDecoration     : TNeoInputDecoration<TNeoEdit>;
      FText           : String;
      FProxy          : INeoEditProxy;
      FInputType      : TNeoInputType;
      FPassword       : Boolean;
      FUpperCase      : Boolean;
      FReadOnly       : Boolean;
      FMaxLength      : Integer;
      FStayOpen       : Boolean;
      FMultiline      : Boolean;
      FMinLines       : Integer;
      FMaxLines       : Integer;
      FAutoHeight     : Boolean;
      FAutoHeightFloor: Single;  // Altura mínima capturada ao focar (piso)
      { Animações do Controle }
      FFocusProgress  : Single; // 0..1
      FLabelProgress  : Single; // 0..1 (0=na linha do cursor, 1=flutuando ou fade)
      FPromptPlaced   : Boolean;
      FInSetFocus     : Boolean;
      FEditorActive   : Boolean;
      FDeferredNativeHide  : Boolean;
      FOnChange       : TNotifyEvent;
      FOnChangeAnon   : TProc<TObject>;
      FOnExit         : TNotifyEvent;
      FOnExitAnon     : TProc<TObject>;
      FOnEditorAction : TNeoEditorActionEvent;
      FSuffixIconDef  : TNeoIconDefinitions;
      FHintDef        : TNeoTextDefinitions;
      FHintPara       : ISkParagraph;
      FLabelDef       : TNeoTextDefinitions;
      FLabelPara      : ISkParagraph;
      FLabelRestDef   : TNeoTextDefinitions;
      FLabelRestPara  : ISkParagraph;
      FValueDef       : TNeoTextDefinitions;
      FValuePara      : ISkParagraph;
      FMessageDef     : TNeoTextDefinitions;
      FMessagePara    : ISkParagraph;
      FGapDef         : TNeoTextDefinitions;
      FGapPara        : ISkParagraph;
      FMeasureDef     : TNeoTextDefinitions;
      FMeasurePara    : ISkParagraph;
      FGapPaint       : ISkPaint;
      FHintHave       : Boolean;
      FHintH          : Single;
      FHintW          : Single;
      FHintSize       : Single;
      FLabelHave      : Boolean;
      FLabelH         : Single;
      FLabelW         : Single;
      FLabelSize      : Single;
      FLabelRestHave  : Boolean;
      FLabelRestH     : Single;
      FLabelRestW     : Single;
      FLabelRestSize  : Single;
      FGapHave        : Boolean;
      FGapW           : Single;
      FGapSize        : Single;
      FIsWarning      : Boolean;
      FMask           : String;
      FCurrency       : Boolean;
      FApplyingMask   : Boolean;
      FApplyingCase   : Boolean;
      FDateTimePicker : TCustomDateTimePicker;
      FPickerPass     : Integer;
      FPickerDate     : TDateTime;
      Procedure UpdateAnimations;
      Procedure DecorationChanged(Sender : TObject);
      Procedure SetText(Const aValue : String);
      Function  MaskActive : Boolean;
      Function  DigitCapacity : Integer;
      Function  NativeLimit : Integer;
      Function  DigitsOnly(Const aText : String) : String;
      Function  LimitDigits(Const aDigits : String) : String;
      Procedure SplitCurrencyMask(out aIntSlots, aDecSlots, aMinInt : Integer);
      Function  FormatPattern(Const aDigits : String) : String;
      Function  FormatCurrency(Const aDigits : String) : String;
      Function  RawFromIncoming(Const aIncoming : String) : String;
      Procedure PushMaskToProxy;
      Procedure ApplyMaskChange;
      Procedure SetInputType(Const aValue : TNeoInputType);
      Function  GetInputType : TNeoInputType;
      Procedure SetPassword(Const aValue : Boolean);
      Procedure SetUpperCase(Const aValue : Boolean);
      Procedure SetReadOnly(Const aValue : Boolean);
      Function  IsPickerInputType : Boolean;
      Procedure ApplyPickerDecoration;
      Procedure EnsureDateTimePicker;
      Procedure OpenDateTimePicker;
      Procedure PickerDateTimeChanged(Sender : TObject; Const ADate : TDateTime);
      Procedure NotifyTextChanged;
      Function  GetDateTimeValue : TDateTime;
      Procedure SetDateTimeValue(Const aValue : TDateTime);

      Procedure UpdateProxyLayout;
      Procedure ApplyProxyTextStyle(Const aScale : Single);
      Procedure GetChildContentInsets(out aLeftPad, aRightPad : Single);
      Procedure CreateProxy;
      Function  GetPromptType : TNeoPromptType;
      Function  EditVisualState : TNeoEditVisualState;
      Function  GetPromptText : String;
      Function  MessageBandHeight : Single;
      Function  RoleColor(Const aKind : TNeoEditTextKind; Const aFallback : TAlphaColor) : TAlphaColor;
      Procedure PreparePaintText(aDef : TNeoTextDefinitions; Var aPara : ISkParagraph;
         Const aText, aFamily : String; Const aSize : Single; Const aWeight : TSkFontWeight;
         Const aSlant : TSkFontSlant; Const aWrap : Boolean; Const aHorz, aVert : TTextAlign);
      Procedure NotePaintColor(aDef : TNeoTextDefinitions; Var aPara : ISkParagraph; Const aColor : TAlphaColor);
      Function  PaintTextHeight(aDef : TNeoTextDefinitions; Var aPara : ISkParagraph;
         Var aHave : Boolean; Var aH, aW, aSize : Single;
         Const aText, aFamily : String; Const aWeight : TSkFontWeight;
         Const aAskSize, aAskW : Single) : Single;
      Function  PaintTextWidth(aDef : TNeoTextDefinitions; Var aPara : ISkParagraph;
         Var aHave : Boolean; Var aWidth, aSize : Single;
         Const aText, aFamily : String; Const aWeight : TSkFontWeight;
         Const aAskSize : Single) : Single;
      Procedure DrawPrompt(Const aCanvas : ISkCanvas; Const aKind : TNeoEditTextKind; Const aProgress, aOpacity : Single; Const aFloat : Boolean);
      Procedure SetPromptType(Const aValue : TNeoPromptType);
      Function  GetInternalEditHeight : Single;
      Function  GetEditRect : TRectF;
      Function  GetNativeEditorRect : TRectF;
      Function  SingleLineVAlign : TTextAlign;
      Function  UsesLeadingTextAlign : Boolean;
      Procedure SyncProxyVAlign;
      Function  ShouldPaintDisplayText : Boolean;
      Procedure PunchNativeEditorHole(Const aCanvas : ISkCanvas);
      Procedure PaintFieldPlaceholder(Const aCanvas : ISkCanvas);
      Procedure UpdateAutoHeight;
      Procedure ActivateNativeEditor;
      Procedure DeactivateNativeEditor;
      Procedure CompleteDeferredNativeHide;
      Procedure SetMultiline(Const aValue : Boolean);
      Procedure SetMinLines(Const aValue : Integer);
      Procedure SetMaxLines(Const aValue : Integer);
      Procedure SetAutoHeight(Const aValue : Boolean);
      Function  GetColorError : TAlphaColor;
      Procedure SetColorError(Const aValue : TAlphaColor);
      Function  GetLabelPaintColor : TAlphaColor;
      Function  GetHintPaintColor  : TAlphaColor;
      Function  ResolveAboveGapColor : TAlphaColor;
    Protected
       Procedure CopyThemeFrom(aSource : TNeoCoreShape); Override;
       Function  RequiresBuffer : Boolean; Override;
       Function  PaintNeumorphismBackground(Const aCanvas : ISkCanvas) : Boolean; Override;
       Procedure Paint(Const aCanvas : ISkCanvas); Override;
       Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
       Procedure Resize; Override;
       Procedure DoAlign; Override;
       Procedure DoAbsoluteChanged; Override;
       Procedure ApplyDefaultColors; Override;
       Procedure ApplyThemeColors; Override;
       Function  ResolveRenderBgColor : TAlphaColor; Override;
      
      { Interações }
      Procedure DoClick(Const aX, aY : Single); Override;
      Procedure SetFocus; Override;
      Procedure KillFocus; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      
      { INeoEditSupport }
      Procedure SetStayOpen(Const aValue : Boolean);
      Function Decoration : TNeoInputDecoration<TNeoEdit>; Overload;
      Function Decoration(Const aName : String) : TNeoEdit; Overload;
      Function Theme      : TNeoThemeDefBuilder<TNeoEdit>; Overload;
      Function Theme(Const aName : String) : TNeoEdit; Overload;
      Function Warning (Const aValue : Boolean) : TNeoEdit;

      { INeoNativeVisibility }
      Procedure SetNativeVisible(const aVisible: Boolean);

      { INeoNativeEditTouch }
      Function  IsNativeEditorActive : Boolean;
      Function  GetNativeEditorTouchRect : TRectF;
      Function  GetNativeEditorView : IInterface;
      
      { Métodos Fluentes Diretos }
      Function Text      (Const aValue : String)        : TNeoEdit;        Overload;
      Function TextPrompt(Const aValue : String)        : TNeoEdit;        Overload;
      Function TextPrompt(Const aLang : TNeoLang; Const aValue : String) : TNeoEdit; Overload;
      Function TextPrompt(Const aItems : Array Of TNeoLangText) : TNeoEdit; Overload;
      Function TextHint  (Const aValue : String)        : TNeoEdit;        Overload;
      Function TextHint  (Const aLang : TNeoLang; Const aValue : String) : TNeoEdit; Overload;
      Function TextHint  (Const aItems : Array Of TNeoLangText) : TNeoEdit; Overload;
      Function Mask      (Const aValue : String)        : TNeoEdit;
      Function Currency  (Const aMask : String = '#,##0.00') : TNeoEdit;
      Function MaskedText                                : String;
      Function PrefixIcon(Const aValue : String)        : TNeoEdit;        Overload;
      Function PrefixIcon                                : TNeoIconDefBuilder<TNeoEdit>; Overload;
      Function SuffixIcon(Const aValue : String)        : TNeoEdit;        Overload;
      Function Password  (Const aValue : Boolean)       : TNeoEdit;        Overload;
      Function UpperCase (Const aValue : Boolean = True) : TNeoEdit;    Overload;

      function BringNativeToFront: TNeoEdit;
      function SendNativeToBack: TNeoEdit;
      Function ReadOnly  (Const aValue : Boolean)        : TNeoEdit;       Overload;
      Function MaxLength (Const aValue : Integer)        : TNeoEdit;       Overload;
      Function Prompt                                    : TNeoPromptTypePicker<TNeoEdit>;
      Function Multiline (Const aValue : Boolean = True) : TNeoEdit;       Overload;
      Function MinLines  (Const aValue : Integer)        : TNeoEdit;       Overload;
      Function MaxLines  (Const aValue : Integer)        : TNeoEdit;       Overload;
      Function AutoHeight(Const aValue : Boolean = True) : TNeoEdit;       Overload;
      Function MaxHeight (Const aValue : Single)         : TNeoEdit;       Overload;
      Function MinHeight (Const aValue : Single)         : TNeoEdit;       Overload;
      Function ColorError(Const aValue : TAlphaColor)    : TNeoEdit;       Overload;
      Function Role : TNeoRoleBuilder<TNeoEdit>; Overload;
      Function Panel : TNeoPanelKindBuilder<TNeoEdit>;

      Function OnChange  (Const aEvent : TNotifyEvent)   : TNeoEdit;       Overload;
      Function OnChange  (Const aEvent : TProc<TObject>) : TNeoEdit;       Overload;
      Function OnExit    (Const aEvent : TNotifyEvent)   : TNeoEdit;       Overload;
      Function OnExit    (Const aEvent : TProc<TObject>) : TNeoEdit;       Overload;

      Function DateTimeValue(Const aValue : TDateTime)   : TNeoEdit;       Overload;
      Function DateTimeValue                             : TDateTime;      Overload;

      Function Text                                      : String;         Overload;
      Function InputType                                 : TNeoInputTypePicker<TNeoEdit>;
      Function PromptType                                : TNeoPromptType;
      Function SuffixIcon                                : String;         Overload;
      Function Password                                  : Boolean;        Overload;
      Function UpperCase                                 : Boolean;        Overload;
      Function ReadOnly                                  : Boolean;        Overload;
      Function MaxLength                                 : Integer;        Overload;
      Function MinLines                                  : Integer;        Overload;
      Function MaxLines                                  : Integer;        Overload;
      Function AutoHeight                                : Boolean;        Overload;
      Function ColorError                                : TAlphaColor;    Overload;
      Property PropText         : String              Read Text            Write SetText;
      Property PropPromptType   : TNeoPromptType      Read GetPromptType   Write SetPromptType;
      Property PropMaxLines     : Integer             Read MaxLines        Write SetMaxLines     Default 0;
      Property PropAutoHeight   : Boolean             Read AutoHeight      Write SetAutoHeight   Default False;
      Property PropColorError   : TAlphaColor         Read GetColorError   Write SetColorError;

      Property OnEditorAction : TNeoEditorActionEvent Read FOnEditorAction Write FOnEditorAction;
   End;

Implementation

Uses
   FMX.Forms,
   {$IFDEF MSWINDOWS}
   NeoUI.EditProxy.Windows,
   NeoUI.Edit.Windows,
   NeoUI.TouchManager,
   {$ENDIF}
   {$IFDEF ANDROID}
   NeoUI.EditProxy.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.EditProxy.iOS,
   {$ENDIF}
   {$IF Defined(ANDROID) Or Defined(IOS)}
   NeoUI.NativeLayer,
   NeoUI.NativeHole,
   NeoUI.Form,
   NeoUI.TouchManager,
   {$ENDIF}
   {$IFDEF ANDROID}
   Androidapi.Log,
   {$ENDIF}
   NeoUI.CorePath,
   NeoUI.PubSub;

{ TNeoEdit }

Constructor TNeoEdit.Create;
Begin
Inherited Create;
FDecoration           := TNeoInputDecoration<TNeoEdit>.Create(Self);
FDecoration.OnChanged := DecorationChanged;
FSuffixIconDef        := TNeoIconDefinitions.Create(Self);
FHintDef              := TNeoTextDefinitions.Create(Nil);
FLabelDef             := TNeoTextDefinitions.Create(Nil);
FLabelRestDef         := TNeoTextDefinitions.Create(Nil);
FValueDef             := TNeoTextDefinitions.Create(Nil);
FMessageDef           := TNeoTextDefinitions.Create(Nil);
FGapDef               := TNeoTextDefinitions.Create(Nil);
FMeasureDef           := TNeoTextDefinitions.Create(Nil);
FGapPaint             := TSkPaint.Create(TSkPaintStyle.Stroke);
FGapPaint.AntiAlias   := True;
FText        := '';
FInputType   := TNeoInputType.itText;
FPassword    := False;
FUpperCase   := False;
FApplyingCase := False;
FReadOnly    := False;
FMaxLength   := 0;
FDateTimePicker := Nil;
FPickerPass     := 0;
FPickerDate     := 0;
FMultiline   := False;
FMinLines    := 1;
FMaxLines    := 0;
FAutoHeight  := False;
PropWidth    := 280;
PropHeight   := 56; // Padrão M3
PropCanFocus := True;
PropCornerRadius := 8;
FBdWidth     := 1.0;
FBdStyle     := TBrushKind.Solid;
FIsWarning   := False;
FMask        := '';
FCurrency    := False;
FApplyingMask := False;
SetRole(TNeoRole.nrPrimary);
ApplyTheme;
End;

Destructor TNeoEdit.Destroy;
Begin
If FDeferredNativeHide And (FProxy <> Nil) Then
   Begin
   {$IFDEF ANDROID}
   If TObject(FProxy) Is TNeoEditProxyAndroid Then
      TNeoEditProxyAndroid(TObject(FProxy)).HideNativeEditorSynced;
   {$ENDIF}
   {$IFDEF IOS}
   If TObject(FProxy) Is TNeoEditProxyiOS Then
      TNeoEditProxyiOS(TObject(FProxy)).HideNativeEditorSynced;
   {$ENDIF}
   End;
FDeferredNativeHide := False;
If FFocusAniID <> 0 Then
   Begin
   TNeoAnimator.FreeAnimation(FFocusAniID);
   FFocusAniID := 0;
   End;
If FLabelAniID <> 0 Then
   Begin
   TNeoAnimator.FreeAnimation(FLabelAniID);
   FLabelAniID := 0;
   End;
If FProxy <> Nil Then FProxy.Detach;
FreeAndNil(FDateTimePicker);
FDecoration.Free;
FSuffixIconDef.Free;
FHintDef.Free;
FLabelDef.Free;
FLabelRestDef.Free;
FValueDef.Free;
FMessageDef.Free;
FGapDef.Free;
FMeasureDef.Free;
FGapPaint := Nil;
Inherited Destroy;
End;

Procedure TNeoEdit.UpdateAnimations;
Var
   LTargetFocus, LTargetLabel : Single;
   LEdits                     : TNeoEditsCatalog;
   LFocusWidth, LUnfocusWidth : Single;
Begin
LTargetFocus := IfThen(PropFocused, 1.0, 0.0);
{ O rótulo acompanha o valor, não o foco. Antes da primeira pintura, já nasce no estado final. }
LTargetLabel := IfThen(PropText <> '', 1.0, 0.0);
If Not FPromptPlaced Then
   FLabelProgress := LTargetLabel;

If Abs(LTargetFocus - FFocusProgress) > 0.001 Then
   Begin
   If FFocusAniID <> 0 Then
      TNeoAnimator.FreeAnimation(FFocusAniID);
   LEdits := NeoTheme.ActiveRole(FRole).Edits;
   LUnfocusWidth := IfThen(LEdits.Unfocused.Background.Thickness > 0, LEdits.Unfocused.Background.Thickness, 1.0);
   LFocusWidth   := IfThen(LEdits.Focused.Background.Thickness > 0, LEdits.Focused.Background.Thickness, 2.0);
   FFocusAniID := TNeoAnimator.Setup
      .StartFrom(FFocusProgress)
      .FinishAt(LTargetFocus)
      .Duration(0.2)
      .AnimateFloat(
         Procedure(aID: Integer; aValue: Single)
         Begin
         FFocusProgress := aValue;
         If Not FLockBorderWidth Then
            Begin
            FBdWidth := LUnfocusWidth + (FFocusProgress * (LFocusWidth - LUnfocusWidth));
            If (FBdWidth > 0) And (FBdColor <> TAlphaColors.Null) Then
               FBdStyle := TBrushKind.Solid;
            FBuffer := Nil;
            MarkDirty;
            End;
         Invalidate(Self);
         End)
      .Start;
   End;

If Abs(LTargetLabel - FLabelProgress) > 0.001 Then
   Begin
   If FLabelAniID <> 0 Then
      TNeoAnimator.FreeAnimation(FLabelAniID);
   FLabelAniID := TNeoAnimator.Setup
      .StartFrom(FLabelProgress)
      .FinishAt(LTargetLabel)
      .Duration(0.2)
      .AnimateFloat(
         Procedure(aID: Integer; aValue: Single)
         Begin
         FLabelProgress := aValue;
         Invalidate(Self);
         End)
      .Start;
   End;
End;

Procedure TNeoEdit.CreateProxy;
Var
   LScene : IScene;
Begin
If FProxy <> Nil Then Exit;
LScene := PropScene; If LScene = Nil Then Exit;
{$IFDEF ANDROID}
Log.d('NeoEdit CreateProxy ' + PropName);
{$ENDIF}
{$IFDEF MSWINDOWS}
FProxy := TNeoEditProxyWindows.Create(Self);
{$ENDIF}
{$IFDEF ANDROID}
FProxy := TNeoEditProxyAndroid.Create(Self);
{$ENDIF}
{$IFDEF IOS}
FProxy := TNeoEditProxyiOS.Create(Self);
{$ENDIF}
If FProxy <> Nil Then
   Begin
   FProxy.Attach((LScene.GetObject as TCommonCustomForm).Handle, GetAbsoluteRect);
   FProxy.SetVisible(False); // Inicia oculto até ganhar foco
   FProxy.SetText(FText);
   FProxy.SetHint(GetPromptText);
   FProxy.SetPassword(FPassword);
   FProxy.SetInputType(Integer(FInputType));
   FProxy.SetReadOnly(FReadOnly);
   FProxy.SetMaxLength(FMaxLength);
   FProxy.SetMultiline(FMultiline);
   FProxy.SetMinLines(FMinLines);
   FProxy.SetMaxLines(FMaxLines);
   FProxy.SetAutoHeight(FAutoHeight);
   SyncProxyVAlign;
   FProxy.SetOnChange(
      Procedure(aText : String)
      Var
         LRaw      : String;
         LIncoming : String;
         LChanged  : Boolean;
         LRewrite  : Boolean;
         LStart    : Integer;
         LLen      : Integer;
      Begin
      {$IFDEF ANDROID}
      Log.d('NeoEdit onChange len=' + Length(aText).ToString + ' mask=' + BoolToStr(MaskActive, True) +
         ' applying=' + BoolToStr(FApplyingMask, True) + ' text=' + Copy(aText, 1, 40));
      {$ENDIF}
      If FApplyingMask Then Exit;
      If FApplyingCase Then
         Begin
         FApplyingCase := False;
         Exit;
         End;
      LIncoming := aText;
      If FUpperCase Then
         LIncoming := aText.ToUpper;
      LRewrite := FUpperCase And (LIncoming <> aText) And Not MaskActive;
      If LRewrite And (FProxy <> Nil) Then
         FProxy.GetSelection(LStart, LLen)
      Else
         Begin
         LStart := 0;
         LLen   := 0;
         End;
      If MaskActive Then
         Begin
         If LIncoming = MaskedText Then Exit;
         LRaw := RawFromIncoming(LIncoming);
         LChanged := LRaw <> FText;
         FText := LRaw;
         If LIncoming <> MaskedText Then
            PushMaskToProxy;
         If Not LChanged Then Exit;
         End
      Else
         Begin
         FText := LIncoming;
         If LRewrite And (FProxy <> Nil) Then
            Begin
            If LStart < 0 Then LStart := 0;
            If LStart > Length(FText) Then LStart := Length(FText);
            If LLen < 0 Then LLen := 0;
            If LStart + LLen > Length(FText) Then LLen := Length(FText) - LStart;
            FApplyingCase := True;
            FProxy.SetText(FText);
            {$IFNDEF ANDROID}
            If FApplyingCase Then
               FApplyingCase := False;
            {$ENDIF}
            FProxy.SetSelection(LStart, LLen);
            End;
         End;
      { No Android o estilo já foi aplicado em UpdateProxyLayout, antes do
        teclado. Repetir aqui chama setText/setInputType de novo e o IME
        que acabou de abrir é descartado — o teclado só aparece no 2º foco. }
      {$IFDEF MSWINDOWS}
      If PropScene <> Nil Then
         ApplyProxyTextStyle(PropScene.GetSceneScale);
      {$ENDIF}
      UpdateAnimations;
      If Assigned(FOnChange) Then FOnChange(Self);
      If Assigned(FOnChangeAnon) Then FOnChangeAnon(Self);
      If FAutoHeight Then UpdateAutoHeight;
      Invalidate(Self);
      End);
   PushMaskToProxy;
   UpdateProxyLayout;
   End;
End;

Procedure TNeoEdit.DecorationChanged(Sender: TObject);
Begin
If (FProxy <> Nil) And (PropScene <> Nil) Then
   ApplyProxyTextStyle(PropScene.GetSceneScale);
ApplyTheme;
Invalidate(Self);
End;

Function TNeoEdit.Decoration: TNeoInputDecoration<TNeoEdit>;
Begin
Result := FDecoration;
End;

Function TNeoEdit.Decoration(Const aName : String) : TNeoEdit;
Var
   LSource : TNeoCoreControl;
Begin
LSource := TNeoCoreControl.LookupNamed(aName);
If Not (LSource Is TNeoEdit) Then
   Raise Exception.Create('O controle "' + aName + '" não é um Edit.');
FDecoration.Assign(TNeoEdit(LSource).Decoration);
Result := Self;
End;

Function TNeoEdit.Theme: TNeoThemeDefBuilder<TNeoEdit>;
Begin
Result := TNeoThemeDefBuilder<TNeoEdit>.Create(Self);
End;

Function TNeoEdit.Theme(Const aName : String) : TNeoEdit;
Begin
Result := TNeoEdit(Inherited Theme(aName));
End;

Procedure TNeoEdit.CopyThemeFrom(aSource : TNeoCoreShape);
Begin
Inherited;
End;

Function TNeoEdit.Warning(Const aValue : Boolean) : TNeoEdit;
Begin
FIsWarning := aValue;
ApplyTheme;
Result := Self;
End;

Procedure TNeoEdit.SetText(Const aValue: String);
Var
   LValue : String;
Begin
If MaskActive Then
   LValue := LimitDigits(DigitsOnly(aValue))
Else If FUpperCase Then
   LValue := aValue.ToUpper
Else
   LValue := aValue;
If FText = LValue Then
   Begin
   If MaskActive Then
      Begin
      PushMaskToProxy;
      Invalidate(Self);
      End;
   Exit;
   End;
FText := LValue;
If FProxy <> Nil Then
   Begin
   If MaskActive Then
      PushMaskToProxy
   Else
      FProxy.SetText(FText);
   If PropScene <> Nil Then
      ApplyProxyTextStyle(PropScene.GetSceneScale);
   End;
UpdateAnimations;
If FAutoHeight And FMultiline Then
   UpdateAutoHeight;
Invalidate(Self);
End;

Function TNeoEdit.Text(Const aValue: String): TNeoEdit;
Begin SetText(aValue); Result := Self; End;

Function TNeoEdit.TextPrompt(Const aValue : String) : TNeoEdit;
Begin
FDecoration.PropLabelText := aValue;
UpdateAnimations;
Result := Self;
End;

Function TNeoEdit.TextPrompt(Const aLang : TNeoLang; Const aValue : String) : TNeoEdit;
Begin
FDecoration.TextStyle(etkLabel).SetTextLang(aLang, aValue);
UpdateAnimations;
Result := Self;
End;

Function TNeoEdit.TextPrompt(Const aItems : Array Of TNeoLangText) : TNeoEdit;
Begin
FDecoration.TextStyle(etkLabel).SetTextLangs(aItems);
UpdateAnimations;
Result := Self;
End;

Function TNeoEdit.TextHint(Const aValue : String) : TNeoEdit;
Begin
FDecoration.PropHintText := aValue;
UpdateAnimations;
Result := Self;
End;

Function TNeoEdit.TextHint(Const aLang : TNeoLang; Const aValue : String) : TNeoEdit;
Begin
FDecoration.TextStyle(etkHint).SetTextLang(aLang, aValue);
UpdateAnimations;
Result := Self;
End;

Function TNeoEdit.TextHint(Const aItems : Array Of TNeoLangText) : TNeoEdit;
Begin
FDecoration.TextStyle(etkHint).SetTextLangs(aItems);
UpdateAnimations;
Result := Self;
End;

Function TNeoEdit.Text: String;
Begin
If FProxy <> Nil Then
   Begin
   { Com máscara, o que a pessoa vê está no editor nativo. Sem esta leitura,
     .Text devolvia o valor antigo e o CPF digitado não ia no gravar. }
   If MaskActive And FEditorActive Then
      FText := LimitDigits(DigitsOnly(FProxy.GetText))
   Else If Not MaskActive Then
      FText := FProxy.GetText;
   End;
Result := FText;
End;

Function TNeoEdit.MaskActive: Boolean;
Begin
Result := (FMask <> '') And (Not FMultiline);
End;

Procedure TNeoEdit.SplitCurrencyMask(out aIntSlots, aDecSlots, aMinInt: Integer);
Var
   I, P : Integer;
Begin
P := System.Pos('.', FMask);
aIntSlots := 0;
aDecSlots := 0;
aMinInt := 0;
For I := 1 To Length(FMask) Do
   If (P > 0) And (I > P) Then
      Begin
      If CharInSet(FMask[I], ['#', '0']) Then
         Inc(aDecSlots);
      End
   Else If (FMask[I] <> '.') And CharInSet(FMask[I], ['#', '0']) Then
      Begin
      Inc(aIntSlots);
      If FMask[I] = '0' Then
         Inc(aMinInt);
      End;
End;

Function TNeoEdit.DigitCapacity: Integer;
Var
   I, LInt, LDec, LMin : Integer;
Begin
If FCurrency Then
   Begin
   SplitCurrencyMask(LInt, LDec, LMin);
   Result := LInt + LDec;
   End
Else
   Begin
   Result := 0;
   For I := 1 To Length(FMask) Do
      If FMask[I] = '#' Then
         Inc(Result);
   End;
If (FMaxLength > 0) And (FMaxLength < Result) Then
   Result := FMaxLength;
End;

Function TNeoEdit.DigitsOnly(Const aText: String): String;
Var
   I : Integer;
Begin
Result := '';
For I := 1 To Length(aText) Do
   If CharInSet(aText[I], ['0'..'9']) Then
      Result := Result + aText[I];
End;

Function TNeoEdit.LimitDigits(Const aDigits: String): String;
Var
   LMax : Integer;
Begin
LMax := DigitCapacity;
If Length(aDigits) > LMax Then
   Result := Copy(aDigits, 1, LMax)
Else
   Result := aDigits;
End;

Function TNeoEdit.FormatPattern(Const aDigits: String): String;
Var
   I, D : Integer;
Begin
Result := '';
If aDigits = '' Then
   Exit;
D := 1;
I := 1;
{ Literais são inseridos somente antes de existir o dígito seguinte,
  evitando separadores pendentes no fim que conflitam com o IME Android. }
While (I <= Length(FMask)) And (D <= Length(aDigits)) Do
   Begin
   If FMask[I] = '#' Then
      Begin
      Result := Result + aDigits[D];
      Inc(D);
      End
   Else
      Result := Result + FMask[I];
   Inc(I);
   End;
End;

Function TNeoEdit.FormatCurrency(Const aDigits: String): String;
Var
   LIntSlots, LDec, LMinInt, I, LGroup : Integer;
   LPad, LInt, LFrac, LGrouped : String;
   LSep : Char;
   LHead : String;
Begin
SplitCurrencyMask(LIntSlots, LDec, LMinInt);
LPad := aDigits;
If (LIntSlots > 0) And (Length(LPad) > LIntSlots + LDec) Then
   LPad := Copy(LPad, 1, LIntSlots + LDec);
If LDec > 0 Then
   While Length(LPad) < LDec Do
      LPad := '0' + LPad;
If LDec > 0 Then
   Begin
   LFrac := Copy(LPad, Length(LPad) - LDec + 1, LDec);
   LInt := Copy(LPad, 1, Length(LPad) - LDec);
   End
Else
   Begin
   LFrac := '';
   LInt := LPad;
   End;
While (Length(LInt) > 1) And (LInt[1] = '0') Do
   Delete(LInt, 1, 1);
If LInt = '' Then
   LInt := '0';
While Length(LInt) < LMinInt Do
   LInt := '0' + LInt;
LHead := FMask;
If System.Pos('.', LHead) > 0 Then
   LHead := Copy(LHead, 1, System.Pos('.', LHead) - 1);
If System.Pos(',', LHead) > 0 Then
   Begin
   LSep := FormatSettings.ThousandSeparator;
   LGrouped := '';
   LGroup := 0;
   For I := Length(LInt) DownTo 1 Do
      Begin
      LGrouped := LInt[I] + LGrouped;
      Inc(LGroup);
      If (I > 1) And ((LGroup Mod 3) = 0) Then
         LGrouped := LSep + LGrouped;
      End;
   End
Else
   LGrouped := LInt;
If LDec > 0 Then
   Result := LGrouped + FormatSettings.DecimalSeparator + LFrac
Else
   Result := LGrouped;
End;

Function TNeoEdit.NativeLimit: Integer;
Begin
If Not MaskActive Then
   Begin
   Result := FMaxLength;
   Exit;
   End;
If FCurrency Then
   Result := Length(FormatCurrency(StringOfChar('9', DigitCapacity)))
Else
   Result := Length(FormatPattern(StringOfChar('9', DigitCapacity)));
If Result < 1 Then
   Result := 1;
End;

Function TNeoEdit.RawFromIncoming(Const aIncoming: String): String;
Var
   LShow, LSuffix : String;
Begin
If FCurrency Then
   Begin
   LShow := FormatCurrency(FText);
   If (Length(aIncoming) > Length(LShow)) And (Copy(aIncoming, 1, Length(LShow)) = LShow) Then
      Begin
      LSuffix := Copy(aIncoming, Length(LShow) + 1, MaxInt);
      Result := FText + DigitsOnly(LSuffix);
      End
   Else If (Length(aIncoming) = Length(LShow) - 1) And (Copy(LShow, 1, Length(aIncoming)) = aIncoming) Then
      Begin
      If FText = '' Then
         Result := ''
      Else
         Result := Copy(FText, 1, Length(FText) - 1);
      End
   Else
      Result := DigitsOnly(aIncoming);
   End
Else
   Begin
   LShow := FormatPattern(FText);
   Result := DigitsOnly(aIncoming);
   If (Result = FText) And (Length(aIncoming) = Length(LShow) - 1) And
      (Copy(LShow, 1, Length(aIncoming)) = aIncoming) And (FText <> '') Then
      Result := Copy(FText, 1, Length(FText) - 1);
   End;
Result := LimitDigits(Result);
End;

Function TNeoEdit.MaskedText: String;
Begin
If Not MaskActive Then
   Result := Text
Else If FCurrency Then
   Result := FormatCurrency(FText)
Else
   Result := FormatPattern(FText);
End;

Procedure TNeoEdit.PushMaskToProxy;
Var
   LShow : String;
Begin
If FProxy = Nil Then Exit;
FApplyingMask := True;
Try
   If MaskActive Then
      Begin
      LShow := MaskedText;
      {$IFDEF ANDROID}
      Log.d('NeoEdit PushMask currency=' + BoolToStr(FCurrency, True) + ' digits=' + Copy(FText, 1, 20) +
         ' show=' + Copy(LShow, 1, 40) + ' limit=' + NativeLimit.ToString);
      {$ENDIF}
      If FCurrency Then
         FProxy.SetHorzAlign(TTextAlign.Trailing)
      Else
         FProxy.SetHorzAlign(TTextAlign.Leading);
      FProxy.SetMaxLength(NativeLimit);
      FProxy.SetText(LShow);
      FProxy.SetSelection(Length(LShow), 0);
      End
   Else
      Begin
      FProxy.SetHorzAlign(TTextAlign.Leading);
      FProxy.SetMaxLength(FMaxLength);
      FProxy.SetText(FText);
      End;
Finally
   FApplyingMask := False;
End;
End;

Procedure TNeoEdit.ApplyMaskChange;
Begin
If MaskActive Then
   FText := LimitDigits(DigitsOnly(FText));
PushMaskToProxy;
UpdateAnimations;
Invalidate(Self);
End;

Function TNeoEdit.Mask(Const aValue: String): TNeoEdit;
Begin
Result := Self;
FCurrency := False;
FMask := aValue;
ApplyMaskChange;
End;

Function TNeoEdit.Currency(Const aMask: String): TNeoEdit;
Begin
Result := Self;
FCurrency := True;
If aMask = '' Then
   FMask := '#,##0.00'
Else
   FMask := aMask;
ApplyMaskChange;
End;

Function TNeoEdit.IsPickerInputType : Boolean;
Begin
Result := FInputType In [TNeoInputType.itDate, TNeoInputType.itTime, TNeoInputType.itDateTime];
End;

Procedure TNeoEdit.ApplyPickerDecoration;
Begin
Case FInputType Of
   TNeoInputType.itDate     : FDecoration.PropSuffixIconName := 'CalendarDay';
   TNeoInputType.itTime     : FDecoration.PropSuffixIconName := 'Alarm';
   TNeoInputType.itDateTime : FDecoration.PropSuffixIconName := 'CalendarSchedule';
End;
FReadOnly := True;
If FProxy <> Nil Then
   FProxy.SetReadOnly(True);
Invalidate(Self);
End;

Procedure TNeoEdit.NotifyTextChanged;
Begin
If Assigned(FOnChange) Then
   FOnChange(Self);
If Assigned(FOnChangeAnon) Then
   FOnChangeAnon(Self);
UpdateAnimations;
Invalidate(Self);
End;

Procedure TNeoEdit.EnsureDateTimePicker;
Var
   LPickerService : IFMXPickerService;
Begin
If FDateTimePicker <> Nil Then
   Exit;
If Not TPlatformServices.Current.SupportsPlatformService(IFMXPickerService, LPickerService) Then
   Exit;

FDateTimePicker := LPickerService.CreateDateTimePicker;
{ Parent precisa ser TControl; o form FMX não é. Usamos AbsoluteTargetRect no Show. }
FDateTimePicker.Parent := Nil;
FDateTimePicker.OnDateChanged := PickerDateTimeChanged;
End;

Procedure TNeoEdit.OpenDateTimePicker;
Var
   LValue : TDateTime;
Begin
If Not IsPickerInputType Then
   Exit;
EnsureDateTimePicker;
If FDateTimePicker = Nil Then
   Exit;

LValue := GetDateTimeValue;
If LValue = 0 Then
   Case FInputType Of
      TNeoInputType.itDate     : LValue := Date;
      TNeoInputType.itTime     : LValue := Time;
   Else
      LValue := Now;
   End;

FDateTimePicker.Date := LValue;
FDateTimePicker.AbsoluteTargetRect := GetAbsoluteRect;
FPickerPass := 0;
FPickerDate := DateOf(LValue);

Case FInputType Of
   TNeoInputType.itDate :
      FDateTimePicker.ShowMode := TDatePickerShowMode.Date;
   TNeoInputType.itTime :
      FDateTimePicker.ShowMode := TDatePickerShowMode.Time;
   TNeoInputType.itDateTime :
      Begin
      {$IFDEF ANDROID}
      FDateTimePicker.ShowMode := TDatePickerShowMode.Date;
      {$ELSE}
      FDateTimePicker.ShowMode := TDatePickerShowMode.DateTime;
      {$ENDIF}
      End;
End;

FDateTimePicker.Show;
End;

Procedure TNeoEdit.PickerDateTimeChanged(Sender : TObject; Const ADate : TDateTime);
Var
   LText : String;
Begin
Case FInputType Of
   TNeoInputType.itDate :
      Begin
      LText := FormatDateTime('dd/mm/yyyy', ADate);
      SetText(LText);
      NotifyTextChanged;
      End;
   TNeoInputType.itTime :
      Begin
      LText := FormatDateTime('hh:nn', ADate);
      SetText(LText);
      NotifyTextChanged;
      End;
   TNeoInputType.itDateTime :
      Begin
      {$IFDEF ANDROID}
      If FPickerPass = 0 Then
         Begin
         Inc(FPickerPass);
         FPickerDate := DateOf(ADate);
         SetText(FormatDateTime('dd/mm/yyyy', FPickerDate));
         Invalidate(Self);
         If FDateTimePicker <> Nil Then
            Begin
            FDateTimePicker.ShowMode := TDatePickerShowMode.Time;
            FDateTimePicker.Date := FPickerDate + TimeOf(ADate);
            FDateTimePicker.Show;
            End;
         End
      Else
         Begin
         LText := FormatDateTime('dd/mm/yyyy hh:nn', FPickerDate + TimeOf(ADate));
         SetText(LText);
         NotifyTextChanged;
         End;
      {$ELSE}
      LText := FormatDateTime('dd/mm/yyyy hh:nn', ADate);
      SetText(LText);
      NotifyTextChanged;
      {$ENDIF}
      End;
End;
End;

Function TNeoEdit.GetDateTimeValue : TDateTime;
Var
   LText : String;
Begin
LText := Text;
Result := 0;
Case FInputType Of
   TNeoInputType.itDate :
      If Not TryStrToDate(LText, Result) Then
         Result := 0;
   TNeoInputType.itTime :
      If Not TryStrToTime(LText, Result) Then
         Result := 0;
   TNeoInputType.itDateTime :
      If Not TryStrToDateTime(LText, Result) Then
         Result := 0;
Else
   If Not TryStrToDateTime(LText, Result) Then
      Result := 0;
End;
End;

Procedure TNeoEdit.SetDateTimeValue(Const aValue : TDateTime);
Begin
Case FInputType Of
   TNeoInputType.itDate     : SetText(FormatDateTime('dd/mm/yyyy', aValue));
   TNeoInputType.itTime     : SetText(FormatDateTime('hh:nn', aValue));
   TNeoInputType.itDateTime : SetText(FormatDateTime('dd/mm/yyyy hh:nn', aValue));
Else
   SetText(FormatDateTime('dd/mm/yyyy hh:nn', aValue));
End;
NotifyTextChanged;
End;

Function TNeoEdit.DateTimeValue(Const aValue : TDateTime) : TNeoEdit;
Begin
SetDateTimeValue(aValue);
Result := Self;
End;

Function TNeoEdit.DateTimeValue : TDateTime;
Begin
Result := GetDateTimeValue;
End;

Procedure TNeoEdit.SetInputType(Const aValue: TNeoInputType);
Begin
FInputType := aValue;
If IsPickerInputType Then
   ApplyPickerDecoration;
If FProxy <> Nil Then
   FProxy.SetInputType(Integer(aValue));
End;

Function TNeoEdit.GetInputType : TNeoInputType;
Begin
Result := FInputType;
End;

Function TNeoEdit.InputType : TNeoInputTypePicker<TNeoEdit>;
Begin
Result := TNeoInputTypePicker<TNeoEdit>.Create(
   Procedure(aValue : TNeoInputType)
   Begin
   Self.SetInputType(aValue);
   End, Self);
End;

Constructor TNeoInputTypePicker<T>.Create(aApply : TProc<TNeoInputType>; aBack : T);
Begin
Inherited Create;
FApply := aApply;
FBack  := aBack;
End;

Function TNeoInputTypePicker<T>.Pick(aValue : TNeoInputType) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
Free;
End;

Function TNeoInputTypePicker<T>.Text : T;
Begin
Result := Pick(TNeoInputType.itText);
End;

Function TNeoInputTypePicker<T>.Number : T;
Begin
Result := Pick(TNeoInputType.itNumber);
End;

Function TNeoInputTypePicker<T>.Phone : T;
Begin
Result := Pick(TNeoInputType.itPhone);
End;

Function TNeoInputTypePicker<T>.Email : T;
Begin
Result := Pick(TNeoInputType.itEmail);
End;

Function TNeoInputTypePicker<T>.Url : T;
Begin
Result := Pick(TNeoInputType.itUrl);
End;

Function TNeoInputTypePicker<T>.Password : T;
Begin
Result := Pick(TNeoInputType.itPassword);
End;

Function TNeoInputTypePicker<T>.NumberDecimal : T;
Begin
Result := Pick(TNeoInputType.itNumberDecimal);
End;

Function TNeoInputTypePicker<T>.NumberSigned : T;
Begin
Result := Pick(TNeoInputType.itNumberSigned);
End;

Function TNeoInputTypePicker<T>.MultiLine : T;
Begin
Result := Pick(TNeoInputType.itMultiLine);
End;

Function TNeoInputTypePicker<T>.Date : T;
Begin
Result := Pick(TNeoInputType.itDate);
End;

Function TNeoInputTypePicker<T>.Time : T;
Begin
Result := Pick(TNeoInputType.itTime);
End;

Function TNeoInputTypePicker<T>.DateTime : T;
Begin
Result := Pick(TNeoInputType.itDateTime);
End;

Constructor TNeoPromptTypePicker<T>.Create(aApply : TProc<TNeoPromptType>; aBack : T);
Begin
Inherited Create;
FApply := aApply;
FBack  := aBack;
End;

Function TNeoPromptTypePicker<T>.Pick(aValue : TNeoPromptType) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
Free;
End;

Function TNeoPromptTypePicker<T>.Inner : T;
Begin
Result := Pick(TNeoPromptType.ptInner);
End;

Function TNeoPromptTypePicker<T>.Inside : T;
Begin
Result := Pick(TNeoPromptType.ptInside);
End;

Function TNeoPromptTypePicker<T>.Above : T;
Begin
Result := Pick(TNeoPromptType.ptAbove);
End;

Function TNeoEdit.Prompt : TNeoPromptTypePicker<TNeoEdit>;
Begin
Result := TNeoPromptTypePicker<TNeoEdit>.Create(
   Procedure(aValue : TNeoPromptType)
   Begin
   Self.SetPromptType(aValue);
   End, Self);
End;

Function TNeoEdit.PrefixIcon : TNeoIconDefBuilder<TNeoEdit>;
Begin
Result := TNeoIconDefBuilder<TNeoEdit>.Create(Self, FDecoration.PropPrefixIcon);
End;
Function TNeoEdit.SuffixIcon  : String;         Begin Result := FDecoration.PropSuffixIconName; End;
Function TNeoEdit.Password    : Boolean;        Begin Result := FPassword; End;
Function TNeoEdit.ReadOnly    : Boolean;        Begin Result := FReadOnly; End;
Function TNeoEdit.MaxLength   : Integer;        Begin Result := FMaxLength; End;
Function TNeoEdit.PromptType  : TNeoPromptType; Begin Result := GetPromptType; End;
Function TNeoEdit.MinLines    : Integer;        Begin Result := FMinLines; End;
Function TNeoEdit.MaxLines    : Integer;        Begin Result := FMaxLines; End;
Function TNeoEdit.AutoHeight  : Boolean;        Begin Result := FAutoHeight; End;

Function TNeoEdit.PrefixIcon (Const aValue: String)         : TNeoEdit; Begin FDecoration.PropPrefixIconName := aValue; Result := Self; End;
Function TNeoEdit.SuffixIcon (Const aValue: String)         : TNeoEdit; Begin FDecoration.PropSuffixIconName := aValue; Result := Self; End;
Function TNeoEdit.Password   (Const aValue: Boolean)        : TNeoEdit; Begin SetPassword  (aValue);                Result := Self; End;
Function TNeoEdit.UpperCase  : Boolean;                     Begin Result := FUpperCase; End;
Function TNeoEdit.UpperCase  (Const aValue: Boolean)        : TNeoEdit; Begin SetUpperCase(aValue); Result := Self; End;

Procedure TNeoEdit.SetUpperCase(Const aValue: Boolean);
Begin
If FUpperCase = aValue Then Exit;
FUpperCase := aValue;
If aValue Then
   SetText(FText);
End;
Procedure TNeoEdit.SetReadOnly(Const aValue : Boolean);
Begin
FReadOnly    := aValue;
PropCanFocus := Not aValue;
If aValue And PropFocused Then
   KillFocus;
If FProxy <> Nil Then
   FProxy.SetReadOnly(aValue);
InvalidateControl;
End;

Function TNeoEdit.ReadOnly(Const aValue : Boolean) : TNeoEdit;
Begin
SetReadOnly(aValue);
Result := Self;
End;
Function TNeoEdit.MaxLength  (Const aValue: Integer)        : TNeoEdit;
Begin
FMaxLength := aValue;
If MaskActive Then
   Begin
   FText := LimitDigits(FText);
   PushMaskToProxy;
   End
Else If FProxy <> Nil Then
   FProxy.SetMaxLength(aValue);
Result := Self;
End;
Function TNeoEdit.Multiline  (Const aValue: Boolean)       : TNeoEdit; Begin SetMultiline (aValue); Result := Self; End;
Function TNeoEdit.MinLines   (Const aValue: Integer)       : TNeoEdit; Begin SetMinLines  (aValue); Result := Self; End;
Function TNeoEdit.MaxLines   (Const aValue: Integer)       : TNeoEdit; Begin SetMaxLines  (aValue); Result := Self; End;
Function TNeoEdit.AutoHeight (Const aValue: Boolean)       : TNeoEdit; Begin SetAutoHeight(aValue); Result := Self; End;

Function TNeoEdit.MaxHeight(Const aValue : Single) : TNeoEdit;
Begin
Inherited MaxHeight(aValue);
If FAutoHeight Then UpdateAutoHeight;
Result := Self;
End;

Function TNeoEdit.MinHeight(Const aValue : Single) : TNeoEdit;
Begin
Inherited MinHeight(aValue);
If FAutoHeight Then UpdateAutoHeight;
Result := Self;
End;

Procedure TNeoEdit.SetMultiline(const aValue: Boolean);
Begin
If FMultiline <> aValue Then
   Begin
   FMultiline := aValue;
   If FProxy <> Nil Then FProxy.SetMultiline(aValue);
   SyncProxyVAlign;
   ApplyMaskChange;
   If FAutoHeight Then UpdateAutoHeight;
   End;
End;

Procedure TNeoEdit.SetMinLines(const aValue: Integer);
Begin
If FMinLines <> Max(1, aValue) Then
   Begin
   FMinLines := Max(1, aValue);
   If FProxy <> Nil Then FProxy.SetMinLines(FMinLines);
   If FAutoHeight Then UpdateAutoHeight;
   End;
End;

Procedure TNeoEdit.SetMaxLines(const aValue: Integer);
Begin
If FMaxLines <> aValue Then
   Begin
   FMaxLines := aValue;
   If FProxy <> Nil Then FProxy.SetMaxLines(aValue);
   If FAutoHeight Then UpdateAutoHeight;
   End;
End;

Procedure TNeoEdit.SetAutoHeight(const aValue: Boolean);
Begin
If FAutoHeight <> aValue Then
   Begin
   FAutoHeight := aValue;
   If FProxy <> Nil Then FProxy.SetAutoHeight(aValue);
   SyncProxyVAlign;
   If FAutoHeight Then UpdateAutoHeight;
   End;
End;

Function TNeoEdit.ColorError   : TAlphaColor; Begin Result := GetColorError; End;

Function TNeoEdit.ColorError  (Const aValue: TAlphaColor) : TNeoEdit; Begin SetColorError(aValue);   Result := Self; End;

Function TNeoEdit.OnChange(Const aEvent: TNotifyEvent): TNeoEdit;
Begin
FOnChange := aEvent;
Result := Self;
End;

Function TNeoEdit.OnChange(Const aEvent: TProc<TObject>): TNeoEdit;
Begin
FOnChangeAnon := aEvent;
Result := Self;
End;

Function TNeoEdit.GetColorError : TAlphaColor;
Begin
Result := FDecoration.PropColorError;
End;

Procedure TNeoEdit.SetColorError(Const aValue : TAlphaColor);
Begin
FDecoration.PropColorError := aValue;
End;

Function TNeoEdit.GetLabelPaintColor : TAlphaColor;
Begin
If PropFocused And (FDecoration.PropLabelColorFocus <> TAlphaColors.Null) Then
   Exit(FDecoration.PropLabelColorFocus);
If (Not PropFocused) And (FDecoration.PropLabelColorUnfocus <> TAlphaColors.Null) Then
   Exit(FDecoration.PropLabelColorUnfocus);
Result := EditVisualState.PromptColor;
End;

Function TNeoEdit.GetHintPaintColor : TAlphaColor;
Begin
If FDecoration.PropHintColor <> TAlphaColors.Null Then
   Result := FDecoration.PropHintColor
Else
   Result := EditVisualState.HintColor;
End;

Procedure TNeoEdit.UpdateAutoHeight;
Var
   LNewHeight : Single;
   LTextHeight : Single;
   LLineHeight : Single;
   LMeasureWidth : Single;
   {$IFNDEF MSWINDOWS}
   LScale : Single;
   {$ENDIF}
Begin
If (Not FAutoHeight) Or (Not FMultiline) Then Exit;
{ Largura do campo, não a do editor nativo: o texto corrido é medido
  antes do foco, quando o proxy ainda não tem bounds. }
LMeasureWidth := GetEditRect.Width;
If LMeasureWidth <= 1 Then Exit;
PreparePaintText(FMeasureDef, FMeasurePara, 'W', FDecoration.PropFontFamily,
   FDecoration.PropFontSize, FDecoration.PropFontWeight, TSkFontSlant.Upright, True,
   TTextAlign.Leading, TTextAlign.Leading);
LLineHeight := TNeoCoreText.MeasureCachedHeight(FMeasureDef, FMeasurePara, LMeasureWidth);
If LLineHeight <= 0 Then
   LLineHeight := FDecoration.PropFontSize * 1.2;
If FText = '' Then
   LTextHeight := LLineHeight
Else
   Begin
   PreparePaintText(FMeasureDef, FMeasurePara, FText, FDecoration.PropFontFamily,
      FDecoration.PropFontSize, FDecoration.PropFontWeight, TSkFontSlant.Upright, True,
      TTextAlign.Leading, TTextAlign.Leading);
   LTextHeight := TNeoCoreText.MeasureCachedHeight(FMeasureDef, FMeasurePara, LMeasureWidth);
   End;
If LTextHeight < LLineHeight * FMinLines Then
   LTextHeight := LLineHeight * FMinLines;
If (FMaxLines > 0) And (LTextHeight > LLineHeight * FMaxLines) Then
   LTextHeight := LLineHeight * FMaxLines;
{$IFNDEF MSWINDOWS}
If (FProxy <> Nil) And (PropScene <> Nil) Then
   Begin
   LScale := PropScene.GetSceneScale;
   If LScale = 0 Then LScale := 1;
   LTextHeight := FProxy.GetContentHeight / LScale;
   If LTextHeight < LLineHeight * FMinLines Then
      LTextHeight := LLineHeight * FMinLines;
   End;
{$ENDIF}
Case GetPromptType Of
   TNeoPromptType.ptInner:           LNewHeight := LTextHeight + 8;
   TNeoPromptType.ptInside:          LNewHeight := LTextHeight + 24;
   TNeoPromptType.ptAbove:           LNewHeight := LTextHeight + 12;
Else
   LNewHeight := LTextHeight + 4;
   End;
If (FAutoHeightFloor > 0) And (LNewHeight < FAutoHeightFloor) Then
   LNewHeight := FAutoHeightFloor;
If PropMaxHeight < 100000 Then
   LNewHeight := Min(LNewHeight, PropMaxHeight);
If Abs(PropHeight - LNewHeight) > 0.1 Then
   Begin
   PropHeight := LNewHeight;
   UpdateProxyLayout;
   End;
If FProxy <> Nil Then
   FProxy.SyncScrollViewport;
End;

Procedure TNeoEdit.SetPassword(Const aValue: Boolean);
Begin
FPassword := aValue;
If FProxy <> Nil Then FProxy.SetPassword(aValue);
End;

Procedure TNeoEdit.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
End;

Function TNeoEdit.EditVisualState : TNeoEditVisualState;
Var
   LEdits : TNeoEditsCatalog;
Begin
LEdits := NeoTheme.ActiveRole(FRole).Edits;
If Not PropEnabled Then
   Result := LEdits.Disabled
Else If (FDecoration <> Nil) And (FDecoration.PropErrorText <> '') Then
   Result := LEdits.Error
Else If FIsWarning Then
   Result := LEdits.Warning
Else If PropFocused Then
   Result := LEdits.Focused
Else
   Result := LEdits.Unfocused;
End;

Function TNeoEdit.ResolveRenderBgColor : TAlphaColor;
Begin
{ ThemedFill devolve o slot do painel. O campo pinta o fundo já gravado de Edits. }
Result := FBgColor;
End;

Procedure TNeoEdit.ApplyThemeColors;
Var
   LEdits : TNeoEditsCatalog;
   LState : TNeoEditVisualState;
Begin
If FDecoration = Nil Then Exit;
DropThemeShadow;

LEdits := NeoTheme.ActiveRole(FRole).Edits;
LState := EditVisualState;

If Not FLockFill Then
   FBgColor := LState.Background.Color;

If Not FLockBorderColor Then
   Begin
   If (FDecoration.PropErrorText <> '') And (FDecoration.PropColorError <> TAlphaColors.Null) Then
      FBdColor := FDecoration.PropColorError
   Else If PropFocused And FDecoration.PropColorFocusSet Then
      FBdColor := FDecoration.PropColorFocus
   Else If (Not PropFocused) And (Not FIsWarning) And FDecoration.PropColorUnfocusSet Then
      FBdColor := FDecoration.PropColorUnfocus
   Else If LState.Background.BorderColor <> TAlphaColors.Null Then
      FBdColor := LState.Background.BorderColor;
   End;

If Not FLockBorderWidth Then
   Begin
   If LState.Background.Thickness > 0 Then
      FBdWidth := LState.Background.Thickness
   Else If FBdColor <> TAlphaColors.Null Then
      FBdWidth := IfThen(PropFocused, 2.0, 1.0);

   If (FBdWidth > 0) And (FBdColor <> TAlphaColors.Null) Then
      FBdStyle := TBrushKind.Solid
   Else
      FBdStyle := TBrushKind.None;
   End;

If (Not FLockRadius) And (LEdits.Radius > 0) Then
   Radius(LEdits.Radius);

If LEdits.Font.FontFamily <> '' Then
   FDecoration.ApplyValueTheme(LEdits.Font)
Else
   FDecoration.ApplyValueTheme(NeoTheme.ActiveRole(FRole).Typography.Body);
End;

Procedure TNeoEdit.Resize;
Begin
Inherited Resize;
UpdateProxyLayout;
If FAutoHeight And FMultiline Then
   UpdateAutoHeight;
End;

Procedure TNeoEdit.DoAlign;
Begin
Inherited;
UpdateProxyLayout;
If FAutoHeight And FMultiline Then
   UpdateAutoHeight;
End;

Procedure TNeoEdit.DoAbsoluteChanged;
Begin
Inherited;
UpdateProxyLayout;
End;

Function TNeoEdit.GetInternalEditHeight: Single;
Var
   LLines : Integer;
   {$IFNDEF MSWINDOWS}
   LScale : Single;
   {$ENDIF}
Begin
If FProxy <> Nil Then
   Begin
   Result := FProxy.GetContentHeight;
   {$IFNDEF MSWINDOWS}
   LScale := 1;
   If PropScene <> Nil Then LScale := PropScene.GetSceneScale;
   If LScale = 0 Then LScale := 1;
   Result := Result / LScale;
   {$ENDIF}
   Exit;
   End;

LLines := 1;
If FAutoHeight Or FMultiline Then
   Begin
   LLines := Length(FText.Split([sLineBreak, #10, #13]));
   If LLines < FMinLines Then LLines := FMinLines;
   If (FMaxLines > 0) And (LLines > FMaxLines) Then LLines := FMaxLines;
   End;
Result := LLines * (FDecoration.PropFontSize * 1.5);
End;

Function TNeoEdit.GetPromptType: TNeoPromptType;
Begin
Result := FDecoration.PropPromptType;
End;

Function TNeoEdit.GetPromptText : String;
Begin
If FDecoration.PropHintText <> '' Then
   Result := FDecoration.PropHintText
Else
   Result := FDecoration.PropLabelText;
End;

Function TNeoEdit.MessageBandHeight : Single;
Var
   LStyle : TNeoTextDefinitions;
   LSize  : Single;
Begin
Result := 0;
If FDecoration.PropErrorText <> '' Then
   LStyle := FDecoration.TextStyle(etkError)
Else If FDecoration.PropHelperText <> '' Then
   LStyle := FDecoration.TextStyle(etkHelp)
Else
   Exit;
LSize := LStyle.PropFontSize;
If LSize <= 0 Then
   LSize := FDecoration.PropFontSize;
Result := LSize + 4;
End;

Function TNeoEdit.Role : TNeoRoleBuilder<TNeoEdit>;
Begin
Result := TNeoRoleBuilder<TNeoEdit>.Create(Self);
End;

Function TNeoEdit.Panel : TNeoPanelKindBuilder<TNeoEdit>;
Begin
Result := TNeoPanelKindBuilder<TNeoEdit>.Create(Self);
End;

Function TNeoEdit.RoleColor(Const aKind : TNeoEditTextKind; Const aFallback : TAlphaColor) : TAlphaColor;
Var
   LStyle : TNeoTextDefinitions;
Begin
LStyle := FDecoration.TextStyle(aKind);
If LStyle.PropThemeColorLocked Then
   Exit(LStyle.PropFontColor);
If FDecoration.TextToneSet(aKind) Then
   Exit(NeoTheme.ActiveRole(FDecoration.TextTone(aKind)).Typography.Body.Color);
Result := aFallback;
End;

Procedure TNeoEdit.SetPromptType(const aValue: TNeoPromptType);
Begin
If FDecoration.PropPromptType <> aValue Then
   Begin
   FDecoration.PropPromptType := aValue;
   UpdateProxyLayout;
   End;
Case aValue Of
   TNeoPromptType.ptInner  : Height(32);
   TNeoPromptType.ptInside : Height(48);
   TNeoPromptType.ptAbove  : Height(42);
   End;
End;

Procedure TNeoEdit.GetChildContentInsets(out aLeftPad, aRightPad : Single);
Const
   MIN_PAD   = 16;
   CHILD_GAP = 4;
Var
   LChildren   : TList<TNeoCoreControl>;
   LChild      : TNeoCoreControl;
   LChildRect  : TRectF;
   LRightEdge  : Single;
Begin
aLeftPad  := MIN_PAD;
aRightPad := MIN_PAD;
LChildren := GetChildren;
If Not Assigned(LChildren) Then Exit;
If FNeedAlign Then
   DoAlign;
For LChild In LChildren Do
   Begin
   If Not LChild.IsVisible Then Continue;
   {$IFDEF MSWINDOWS}
   If LChild Is TNeoWindowsEdit Then Continue;
   {$ENDIF}
   LChildRect := LChild.PropBounds;
   If LChildRect.Width <= 0 Then Continue;
   Case LChild.PropAlign Of
      TNeoAlign.Left, TNeoAlign.MostLeft:
         Begin
         LRightEdge := LChildRect.Right + CHILD_GAP;
         If LRightEdge > aLeftPad Then
            aLeftPad := LRightEdge;
         End;
      TNeoAlign.Right, TNeoAlign.MostRight:
         Begin
         LRightEdge := PropWidth - LChildRect.Left + CHILD_GAP;
         If LRightEdge > aRightPad Then
            aRightPad := LRightEdge;
         End;
   Else
      Begin
      If LChildRect.Right <= PropWidth * 0.55 Then
         Begin
         LRightEdge := LChildRect.Right + CHILD_GAP;
         If LRightEdge > aLeftPad Then
            aLeftPad := LRightEdge;
         End;
      If LChildRect.Left >= PropWidth * 0.45 Then
         Begin
         LRightEdge := PropWidth - LChildRect.Left + CHILD_GAP;
         If LRightEdge > aRightPad Then
            aRightPad := LRightEdge;
         End;
      End;
      End;
   End;
End;

Function TNeoEdit.GetEditRect : TRectF;
Var
   LLeftPad    : Single;
   LRightPad   : Single;
Begin
GetChildContentInsets(LLeftPad, LRightPad);
Result := RectF(LLeftPad, 0, PropWidth - LRightPad, PropHeight);
If FDecoration.PropPrefixIconName <> '' Then
   If Result.Left < 38 Then
      Result.Left := 38;
If FDecoration.PropSuffixIconName <> '' Then
   If Result.Right > PropWidth - 38 Then
      Result.Right := PropWidth - 38;
Case GetPromptType Of
   TNeoPromptType.ptInner :
      Begin
      { Área vertical inteira: o prompt e o texto em edição compartilham o centro do widget }
      Result.Top    := 0;
      Result.Bottom := PropHeight;
      End;
   TNeoPromptType.ptInside:
      Begin
      Result.Top    := 20;
      Result.Height := PropHeight-24;
      End;
   TNeoPromptType.ptAbove:
      Begin
      Result.Top    := 8;
      Result.Height := PropHeight-12;
      End;
   End;
If MessageBandHeight > 0 Then
   Result.Bottom := Result.Bottom - MessageBandHeight;
If Result.Bottom < Result.Top + 8 Then
   Result.Bottom := Result.Top + 8;
End;

Function TNeoEdit.GetNativeEditorRect : TRectF;
Var
   LInset : Single;
Begin
{ O traço da borda fica dentro do retângulo do widget. O furo e o editor
  nativo usam a área interna para não apagar as faixas de cima e de baixo. }
Result := GetEditRect;
LInset := PropBdWidth;
If LInset < 0 Then
   LInset := 0;
Result.Inflate(-LInset, -LInset);
End;

Function TNeoEdit.ShouldPaintDisplayText : Boolean;
Begin
{ Valor/hint só em repouso — nunca por cima do TNeoWindowsEdit }
Result := Not FEditorActive;
End;

Procedure TNeoEdit.PunchNativeEditorHole(Const aCanvas : ISkCanvas);
{$IF Defined(ANDROID) or Defined(IOS)}
Var
   LRect : TRectF;
{$ENDIF}
Begin
{$IF Defined(ANDROID) or Defined(IOS)}
If Not FEditorActive Then
   Exit;
LRect := GetNativeEditorRect;
If (LRect.Width <= 1) Or (LRect.Height <= 1) Then
   Exit;
{ Mesmo retângulo enviado ao EditText/UITextField. Sem o raio do widget:
  o editor nativo é retangular e o canto arredondado cobriria o texto. }
NeoPunchNativeHole(aCanvas, LRect, TNeoNativeHoleCorners.Zero);
{$ENDIF}
End;

Procedure TNeoEdit.PaintFieldPlaceholder(Const aCanvas : ISkCanvas);
{$IF Defined(ANDROID) or Defined(IOS)}
Var
   LProgress : Single;
   LOpacity  : Single;
{$ENDIF}
Begin
If aCanvas = Nil Then
   Exit;
{$IF Defined(ANDROID) or Defined(IOS)}
If Not FEditorActive Or (PropText <> '') Then
   Exit;
LProgress := FLabelProgress;
If LProgress < 0 Then LProgress := 0
Else If LProgress > 1 Then LProgress := 1;
If FDecoration.PropHintText <> '' Then
   Begin
   If LProgress < 0.999 Then
      DrawPrompt(aCanvas, etkHint, 0, PropOpacity * (1 - LProgress), False);
   End
Else If FDecoration.PropLabelText <> '' Then
   Begin
   If GetPromptType = TNeoPromptType.ptInner Then
      LOpacity := PropOpacity * (1 - LProgress)
   Else
      LOpacity := PropOpacity;
   DrawPrompt(aCanvas, etkLabel, LProgress, LOpacity, True);
   End;
{$ENDIF}
End;

Function TNeoEdit.RequiresBuffer : Boolean;
Begin
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Exit(False);
Result := Inherited RequiresBuffer;
End;

Function TNeoEdit.PaintNeumorphismBackground(Const aCanvas : ISkCanvas) : Boolean;
Var
   LRect           : TRectF;
   LRad            : Single;
   LStrokeW        : Single;
   LProgress       : Single;
   LPromptProgress : Single;
   LHasPrompt      : Boolean;
   LHasHint        : Boolean;
   LGapWidth       : Single;
   LMaskWidth      : Single;
   LGapL           : Single;
   LGapR           : Single;
   LTint           : TAlphaColor;
Begin
Result := False;
If Not FUseTheme Then Exit;
If (PropWidth <= 2) Or (PropHeight <= 2) Then Exit(True);
If FLockBorderWidth And (FBdStyle = TBrushKind.None) Then Exit(True);

LRect := RectF(0, 0, PropWidth, PropHeight);
LRad  := Max(Max(FBgRadiusTL, FBgRadiusTR), Max(FBgRadiusBR, FBgRadiusBL));
If LRad <= 0 Then
   LRad := 10.0;

If PropFocused Then
   LStrokeW := 3.0
Else
   LStrokeW := 2.4;

LTint := TAlphaColors.Null;
If (FDecoration <> Nil) And (FDecoration.PropErrorText <> '') Then
   LTint := EditVisualState.Background.BorderColor
Else If FIsWarning Then
   LTint := EditVisualState.Background.BorderColor;

LProgress := EnsureRange(FLabelProgress, 0.0, 1.0);
LHasPrompt := (FDecoration <> Nil) And (FDecoration.PropLabelText <> '');
LHasHint   := (FDecoration <> Nil) And (FDecoration.PropHintText <> '');
If LHasPrompt And LHasHint Then
   LPromptProgress := 1.0
Else
   LPromptProgress := LProgress;

LGapL := 0;
LGapR := 0;
If (GetPromptType = TNeoPromptType.ptAbove) And (LPromptProgress > 0.001) And LHasPrompt Then
   Begin
   LGapWidth := PaintTextWidth(FGapDef, FGapPara, FGapHave, FGapW, FGapSize,
      FDecoration.PropLabelText, FDecoration.LabelFontFamily, FDecoration.LabelFontWeight,
      FDecoration.LabelFontSize(LPromptProgress * 4)) + 12;
   LMaskWidth := LGapWidth * LPromptProgress;
   If LMaskWidth > 0 Then
      Begin
      LGapL := 8.0;
      LGapR := 8.0 + LMaskWidth;
      End;
   End;

TNeoNeu.DrawRaisedOutline(aCanvas, LRect, LRad, LStrokeW, TNeoNeuDepth.ndNormal, LTint, LGapL, LGapR);
Result := True;
End;

Procedure TNeoEdit.Paint(Const aCanvas : ISkCanvas);
Begin
Inherited Paint(aCanvas);
PunchNativeEditorHole(aCanvas);
PaintFieldPlaceholder(aCanvas);
End;

Procedure TNeoEdit.ApplyProxyTextStyle(Const aScale : Single);
{$IFDEF MSWINDOWS}
Var
   LStyle  : TNeoTextDefinitions;
   LKind   : TNeoEditTextKind;
   LFamily : String;
   LSize   : Single;
   LWeight : TSkFontWeight;
   LEmpty  : Boolean;
{$ENDIF}
Begin
If (FProxy = Nil) Or (PropScene = Nil) Then
   Exit;
{$IFDEF MSWINDOWS}
LEmpty := PropText = '';
If LEmpty And (FDecoration.PropHintText <> '') Then
   LKind := etkHint
Else
   LKind := etkLabel;
If LEmpty And ((FDecoration.PropHintText <> '') Or (FDecoration.PropLabelText <> '')) Then
   Begin
   LStyle := FDecoration.TextStyle(LKind);
   FProxy.SetFont(FDecoration.PropFontFamily, FDecoration.PropFontSize, aScale, FDecoration.PropFontWeight);
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      TNeoEditProxyWindows(TObject(FProxy)).SetTextColor(TNeoNeu.ActiveTokens.TextPrimary)
   Else
      TNeoEditProxyWindows(TObject(FProxy)).SetTextColor(EditVisualState.TextColor);
   FProxy.SetHint(LStyle.PropText);
   If LKind = etkHint Then
      FProxy.SetHintColor(RoleColor(etkHint, GetHintPaintColor))
   Else
      FProxy.SetHintColor(RoleColor(etkLabel, GetLabelPaintColor));
   End
Else
   Begin
   FProxy.SetFont(FDecoration.PropFontFamily, FDecoration.PropFontSize, aScale, FDecoration.PropFontWeight);
   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      TNeoEditProxyWindows(TObject(FProxy)).SetTextColor(TNeoNeu.ActiveTokens.TextPrimary)
   Else
      TNeoEditProxyWindows(TObject(FProxy)).SetTextColor(EditVisualState.TextColor);
   FProxy.SetHint(GetPromptText);
   FProxy.SetHintColor(GetHintPaintColor);
   End;
{$ELSE}
FProxy.SetFont(FDecoration.PropFontFamily, FDecoration.PropFontSize, aScale, FDecoration.PropFontWeight);
{$IFDEF ANDROID}
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   TNeoEditProxyAndroid(TObject(FProxy)).SetTextColor(TNeoNeu.ActiveTokens.TextPrimary)
Else
   TNeoEditProxyAndroid(TObject(FProxy)).SetTextColor(EditVisualState.TextColor);
{$ENDIF}
FProxy.SetHint('');
FProxy.SetHintColor(GetHintPaintColor);
{$ENDIF}
End;

Procedure TNeoEdit.UpdateProxyLayout;
Var
   {$IFNDEF MSWINDOWS}
   LAbsRect : TRectF;
   LProxyBg : TAlphaColor;
   {$EndIF}
   LRect    : TRectF;
   LScale   : Single;
Begin
If (FProxy = Nil) Or (PropScene = Nil) Then Exit;
LScale := PropScene.GetSceneScale;
{$IFDEF MSWINDOWS}
LRect  := GetEditRect;
{$ELSE}
LRect  := GetNativeEditorRect;
{$ENDIF}
{$IFDEF MSWINDOWS}
{ Bounds locais — evita drift pixel/absoluto que desalinha texto single-line }
FProxy.SetBounds(LRect);
{$ELSE}
LAbsRect := GetAbsoluteRect;
LRect.Offset(LAbsRect.TopLeft);
LRect.Left   := LRect.Left   * LScale;
LRect.Top    := LRect.Top    * LScale;
LRect.Right  := LRect.Right  * LScale;
LRect.Bottom := LRect.Bottom * LScale;
FProxy.SetBounds(LRect);
{$ENDIF}
ApplyProxyTextStyle(LScale);
{$IFDEF MSWINDOWS}
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   FProxy.SetBackgroundColor(TNeoNeu.ActiveTokens.Surface)
Else
   FProxy.SetBackgroundColor(ResolveRenderBgColor);
{$ELSE}
{ No Android/iOS o editor nativo aparece num recorte (hole-punch) da surface Skia:
  se o fundo nativo for transparente, views nativas abaixo (ex.: mapa) vazam pelo recorte.
  Resolve a cor efetiva do Edit ou do painel ancestral e garante opacidade total. }
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   LProxyBg := TNeoNeu.ActiveTokens.Surface
Else
   LProxyBg := ResolveAboveGapColor;
If TAlphaColorRec(LProxyBg).A = 0 Then
   LProxyBg := NeoTheme.ActiveRole(FRole).Panels.Main.Background.Color;
If TAlphaColorRec(LProxyBg).A = 0 Then
   LProxyBg := TAlphaColors.White;
TAlphaColorRec(LProxyBg).A := 255;
FProxy.SetBackgroundColor(LProxyBg);
{$ENDIF}
SyncProxyVAlign;
End;

Function TNeoEdit.UsesLeadingTextAlign : Boolean;
Const
   SINGLE_LINE_TALL_THRESHOLD = 56;
Begin
Result := FMultiline Or FAutoHeight Or (PropHeight > SINGLE_LINE_TALL_THRESHOLD);
End;

Function TNeoEdit.SingleLineVAlign : TTextAlign;
Begin
If (GetPromptType = TNeoPromptType.ptInner) And Not FMultiline And Not FAutoHeight Then
   Result := TTextAlign.Center
Else If UsesLeadingTextAlign Then
   Result := TTextAlign.Leading
Else
   Result := TTextAlign.Center;
End;

Procedure TNeoEdit.SyncProxyVAlign;
Begin
If FProxy = Nil Then Exit;
FProxy.SetVAlign(SingleLineVAlign);
End;

Procedure TNeoEdit.PreparePaintText(aDef : TNeoTextDefinitions; Var aPara : ISkParagraph;
   Const aText, aFamily : String; Const aSize : Single; Const aWeight : TSkFontWeight;
   Const aSlant : TSkFontSlant; Const aWrap : Boolean; Const aHorz, aVert : TTextAlign);
Var
   LChanged : Boolean;
Begin
LChanged := (aDef.PropText <> aText) Or (aDef.PropFontFamily <> aFamily) Or
   (Abs(aDef.PropFontSize - aSize) > 0.01) Or (aDef.PropFontWeight <> aWeight) Or
   (aDef.PropFontSlant <> aSlant) Or (aDef.PropWordWrap <> aWrap) Or
   (aDef.PropHorzAlign <> aHorz) Or (aDef.PropVertAlign <> aVert);
If Not LChanged Then
   Exit;
aPara := Nil;
aDef.PropText       := aText;
aDef.PropFontFamily := aFamily;
aDef.PropFontWeight := aWeight;
aDef.PropFontSlant  := aSlant;
aDef.PropFontSize   := aSize;
aDef.PropWordWrap   := aWrap;
aDef.PropHorzAlign  := aHorz;
aDef.PropVertAlign  := aVert;
End;

Procedure TNeoEdit.NotePaintColor(aDef : TNeoTextDefinitions; Var aPara : ISkParagraph; Const aColor : TAlphaColor);
Begin
If aDef.PropFontColor = aColor Then
   Exit;
aPara := Nil;
aDef.PropFontColor := aColor;
End;

Function TNeoEdit.PaintTextHeight(aDef : TNeoTextDefinitions; Var aPara : ISkParagraph;
   Var aHave : Boolean; Var aH, aW, aSize : Single;
   Const aText, aFamily : String; Const aWeight : TSkFontWeight;
   Const aAskSize, aAskW : Single) : Single;
Begin
PreparePaintText(aDef, aPara, aText, aFamily, aAskSize, aWeight, TSkFontSlant.Upright, False,
   TTextAlign.Leading, TTextAlign.Leading);
If aHave And (aPara <> Nil) And SameValue(aSize, aAskSize, 0.05) And SameValue(aW, aAskW, 0.5) Then
   Exit(aH);
aH := TNeoCoreText.MeasureCachedHeight(aDef, aPara, aAskW);
aW := aAskW;
aSize := aAskSize;
aHave := aH > 0;
Result := aH;
End;

Function TNeoEdit.PaintTextWidth(aDef : TNeoTextDefinitions; Var aPara : ISkParagraph;
   Var aHave : Boolean; Var aWidth, aSize : Single;
   Const aText, aFamily : String; Const aWeight : TSkFontWeight;
   Const aAskSize : Single) : Single;
Begin
PreparePaintText(aDef, aPara, aText, aFamily, aAskSize, aWeight, TSkFontSlant.Upright, False,
   TTextAlign.Leading, TTextAlign.Leading);
If aHave And (aPara <> Nil) And SameValue(aSize, aAskSize, 0.05) Then
   Exit(aWidth);
aWidth := TNeoCoreText.MeasureCachedWidth(aDef, aPara);
aSize := aAskSize;
aHave := True;
Result := aWidth;
End;

Procedure TNeoEdit.DrawPrompt(Const aCanvas : ISkCanvas; Const aKind : TNeoEditTextKind;
   Const aProgress, aOpacity : Single; Const aFloat : Boolean);
Var
   LStyle     : TNeoTextDefinitions;
   LFamily    : String;
   LWeight    : TSkFontWeight;
   LEditRect  : TRectF;
   LLabelRect : TRectF;
   LProgress  : Single;
   LRestSize  : Single;
   LFloatSize : Single;
   LDrawSize  : Single;
   LRestH     : Single;
   LFloatH    : Single;
   LRestY     : Single;
   LFloatY    : Single;
   LFloatLeft : Single;
   LFloatRight: Single;
   LY         : Single;
   LColor     : TAlphaColor;
Begin
If aOpacity <= 0 Then Exit;
LStyle := FDecoration.TextStyle(aKind);
If LStyle.PropText = '' Then Exit;
LProgress := aProgress;
If LProgress < 0 Then LProgress := 0
Else If LProgress > 1 Then LProgress := 1;

LEditRect := GetEditRect;
If LStyle.PropFontFamily <> '' Then
   LFamily := LStyle.PropFontFamily
Else
   LFamily := FDecoration.PropFontFamily;
If (LStyle.PropFontFamily <> '') Or (LStyle.PropFontSize > 0) Then
   LWeight := LStyle.PropFontWeight
Else
   LWeight := FDecoration.PropFontWeight;
If LStyle.PropFontSize > 0 Then
   LRestSize := LStyle.PropFontSize
Else
   LRestSize := FDecoration.PropFontSize;

If aKind = etkHint Then
   LRestH := PaintTextHeight(FHintDef, FHintPara, FHintHave, FHintH, FHintW, FHintSize,
      LStyle.PropText, LFamily, LWeight, LRestSize, Max(1, LEditRect.Width))
Else
   LRestH := PaintTextHeight(FLabelRestDef, FLabelRestPara, FLabelRestHave, FLabelRestH, FLabelRestW, FLabelRestSize,
      LStyle.PropText, LFamily, LWeight, LRestSize, Max(1, LEditRect.Width));
If SingleLineVAlign = TTextAlign.Center Then
   LRestY := LEditRect.Top + (LEditRect.Height - LRestH) / 2
Else
   LRestY := LEditRect.Top;

LFloatLeft  := LEditRect.Left;
LFloatRight := LEditRect.Right;
LFloatSize  := LRestSize;
LFloatH     := LRestH;
LFloatY     := LRestY;

If aFloat And (GetPromptType <> TNeoPromptType.ptInner) Then
   Begin
   LFloatSize := Max(1, LRestSize - 4);
   LFloatH := PaintTextHeight(FLabelDef, FLabelPara, FLabelHave, FLabelH, FLabelW, FLabelSize,
      LStyle.PropText, LFamily, LWeight, LFloatSize, Max(1, PropWidth - 32));
   If GetPromptType = TNeoPromptType.ptAbove Then
      Begin
      LFloatY     := -LFloatH / 2;
      LFloatLeft  := 14;
      LFloatRight := PropWidth - 16;
      End
   Else
      Begin
      LFloatY     := 4;
      LFloatLeft  := 16;
      LFloatRight := PropWidth - 16;
      End;
   End;

If Not aFloat Then
   LProgress := 0;
LDrawSize := LRestSize + (LFloatSize - LRestSize) * LProgress;
LY := LRestY + (LFloatY - LRestY) * LProgress;
LLabelRect := RectF(
   LEditRect.Left + (LFloatLeft - LEditRect.Left) * LProgress,
   LY,
   LEditRect.Right + (LFloatRight - LEditRect.Right) * LProgress,
   LY + LRestH + LFloatH + 4);
If aKind = etkHint Then
   Begin
   LColor := RoleColor(etkHint, GetHintPaintColor);
   PreparePaintText(FHintDef, FHintPara, LStyle.PropText, LFamily, LDrawSize, LWeight,
      TSkFontSlant.Upright, False, TTextAlign.Leading, TTextAlign.Leading);
   NotePaintColor(FHintDef, FHintPara, LColor);
   TNeoCoreText.DrawCachedText(aCanvas, FHintDef, LLabelRect, FHintPara, aOpacity);
   End
Else
   Begin
   LColor := RoleColor(aKind, GetLabelPaintColor);
   PreparePaintText(FLabelDef, FLabelPara, LStyle.PropText, LFamily, LDrawSize, LWeight,
      TSkFontSlant.Upright, False, TTextAlign.Leading, TTextAlign.Leading);
   NotePaintColor(FLabelDef, FLabelPara, LColor);
   TNeoCoreText.DrawCachedText(aCanvas, FLabelDef, LLabelRect, FLabelPara, aOpacity);
   End;
End;

Function TNeoEdit.ResolveAboveGapColor : TAlphaColor;
Var
   LColor : TAlphaColor;
   LCtrl  : TNeoCoreControl;
Begin
{ O preenchimento do Edit costuma ser transparente. O vão tem de usar a cor
  que se vê atrás do traço: o próprio fill, se for opaco, ou o ancestral. }
LColor := ResolveRenderBgColor;
If (TAlphaColorRec(LColor).A > 0) And (FBgOpacity > 0.01) Then
   Exit(LColor);

LCtrl := Self;
While (LCtrl.PropParent <> Nil) And (LCtrl.PropParent Is TNeoCoreControl) Do
   Begin
   LCtrl := TNeoCoreControl(LCtrl.PropParent);
   If LCtrl Is TNeoCorePath Then
      Begin
      LColor := TNeoCorePath(LCtrl).PropRenderBgColor;
      If TAlphaColorRec(LColor).A > 0 Then
         Exit(LColor);
      End;
   End;
Result := LColor;
End;

Procedure TNeoEdit.PaintForeground(Const aCanvas: ISkCanvas);
Var
   LStyle       : TNeoTextDefinitions;
   LGapWidth    : Single;
   LMaskWidth   : Single;
   LIconTop     : Single;
   LIcon        : TNeoIconSpec;
   LRect        : TRectF;
   LFamily      : String;
   LWeight      : TSkFontWeight;
   LSize        : Single;
   LColor       : TAlphaColor;
   LHorz        : TTextAlign;
   LProgress       : Single;
   LPromptProgress : Single;
   LOpacity        : Single;
   LHasPrompt      : Boolean;
   LHasHint        : Boolean;
   LSkipField      : Boolean;
   LValueLocked    : Boolean;
   LMessageKind : TNeoEditTextKind;
   LDisplay     : String;
   LIconAsset   : ISkPath;
   LIconShader  : ISkShader;
   LIconClr     : TAlphaColor;
   LIconBox     : TRectF;
Begin
Inherited;

aCanvas.Save;
Try
   LRect := GetLocalRect;
   If GetPromptType = TNeoPromptType.ptAbove Then
      LRect.Top := LRect.Top - FDecoration.LabelFontSize;

   aCanvas.ClipRect(LRect);

   LProgress := FLabelProgress;
   If LProgress < 0 Then LProgress := 0
   Else If LProgress > 1 Then LProgress := 1;
   LHasPrompt := FDecoration.PropLabelText <> '';
   LHasHint   := FDecoration.PropHintText <> '';
   { Os dois juntos: o Prompt ja nasce na posicao final, sem animar. }
   If LHasPrompt And LHasHint Then
      LPromptProgress := 1
   Else
      LPromptProgress := LProgress;
   { Linha do cursor fica com o editor no Windows, ou e redesenhada depois do furo no mobile. }
   LSkipField := FEditorActive And (PropText = '');

// 1. Desenhar Ícones na mesma faixa do hint e do editor nativo
LRect := GetEditRect;
LIconTop := LRect.Top + (LRect.Height - 24) / 2;
LIcon := EditVisualState.Icon;
If FDecoration.PropPrefixIcon.PropName <> '' Then
   Begin
   FDecoration.PropPrefixIcon.ApplyThemeIcon(LIcon);
   LIconBox := RectF(10, LIconTop, 34, LIconTop + 24);
   If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And FUseTheme And (Not FDecoration.PropPrefixIcon.PropThemeColorLocked) Then
      Begin
      LIconAsset := TNeoCoreIcon.GetAsset(FDecoration.PropPrefixIcon, LIconBox, Nil);
      If LIconAsset <> Nil Then
         Begin
         LIconShader := Nil;
         LIconClr    := FDecoration.PropPrefixIcon.PropColor;
         If NeoTheme.Neumorphism.IconStyle = TNeoNeuIconStyle.nisEngraved Then
            LIconShader := TNeoNeu.MakeEngravedIconShader(LIconAsset.Bounds, PropFocused)
         Else If PropFocused Then
            LIconClr := TNeoNeu.ActiveAccentColor
         Else
            LIconClr := TNeoNeu.ActiveTokens.IconGradStart;
         TNeoCoreIcon.DrawIconPath(aCanvas, LIconAsset, LIconClr, PropOpacity,
            FDecoration.PropPrefixIcon.PropThickness, FDecoration.PropPrefixIcon.PropStrokeColor, LIconShader);
         End;
      End
   Else
      TNeoCoreIcon.DrawIcon(aCanvas, FDecoration.PropPrefixIcon, LIconBox, Nil, PropOpacity);
   End;

If FDecoration.PropSuffixIconName <> '' Then
   Begin
   FSuffixIconDef.PropName := FDecoration.PropSuffixIconName;
   FSuffixIconDef.ApplyThemeIcon(LIcon);
   LIconBox := RectF(PropWidth - 34, LIconTop, PropWidth - 10, LIconTop + 24);
   If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And FUseTheme Then
      Begin
      LIconAsset := TNeoCoreIcon.GetAsset(FSuffixIconDef, LIconBox, Nil);
      If LIconAsset <> Nil Then
         Begin
         LIconShader := Nil;
         LIconClr    := FSuffixIconDef.PropColor;
         If NeoTheme.Neumorphism.IconStyle = TNeoNeuIconStyle.nisEngraved Then
            LIconShader := TNeoNeu.MakeEngravedIconShader(LIconAsset.Bounds, PropFocused)
         Else If PropFocused Then
            LIconClr := TNeoNeu.ActiveAccentColor
         Else
            LIconClr := TNeoNeu.ActiveTokens.IconGradStart;
         TNeoCoreIcon.DrawIconPath(aCanvas, LIconAsset, LIconClr, PropOpacity,
            FSuffixIconDef.PropThickness, FSuffixIconDef.PropStrokeColor, LIconShader);
         End;
      End
   Else
      TNeoCoreIcon.DrawIcon(aCanvas, FSuffixIconDef, LIconBox, Nil, PropOpacity);
   End;

// Vão na borda superior: o traço é coberto pela cor do fundo na largura do rótulo.
If (NeoTheme.Style <> TNeoThemeStyle.tsNeumorphism) And
   (GetPromptType = TNeoPromptType.ptAbove) And (LPromptProgress > 0) And LHasPrompt And (FBdWidth > 0) Then
   Begin
   LGapWidth := PaintTextWidth(FGapDef, FGapPara, FGapHave, FGapW, FGapSize,
      FDecoration.PropLabelText, FDecoration.LabelFontFamily, FDecoration.LabelFontWeight,
      FDecoration.LabelFontSize(LPromptProgress * 4)) + 12;
   LMaskWidth := LGapWidth * LPromptProgress;

   FGapPaint.Color := ResolveAboveGapColor;
   FGapPaint.StrokeWidth := FBdWidth + 2;
   If (TAlphaColorRec(FGapPaint.Color).A > 0) And (PropPathData <> Nil) And (LMaskWidth > 0) Then
      Begin
      aCanvas.Save;
      Try
         { A faixa vertical acompanha a queda do canto, sem alcançar a borda de baixo. }
         LRect := RectF(8, -FBdWidth - 2, 8 + LMaskWidth, FBdWidth + 4);
         If (FBgRadiusTL > 0) And (LRect.Left < FBdWidth / 2 + FBgRadiusTL) Then
            LRect.Bottom := LRect.Bottom + (FBgRadiusTL - Sqrt(Max(0, Sqr(FBgRadiusTL) - Sqr(Max(0, FBgRadiusTL - (LRect.Left - FBdWidth / 2))))));
         aCanvas.ClipRect(LRect, TSkClipOp.Intersect, False);
         aCanvas.DrawPath(PropPathData, FGapPaint);
      Finally
         aCanvas.Restore;
         End;
      End;
   End;

{ 2. So Hint: fade na linha do cursor, sem subir.
     So Prompt: na linha do cursor e anima para o estado final.
     Os dois: Prompt fixo no estado final; Hint faz o fade. }
If LHasHint And (LProgress < 0.999) Then
   Begin
   {$IFDEF MSWINDOWS}
   If Not FEditorActive Then
   {$ELSE}
   If Not LSkipField Then
   {$ENDIF}
      DrawPrompt(aCanvas, etkHint, 0, PropOpacity * (1 - LProgress), False);
   End;

If LHasPrompt Then
   Begin
   If LHasHint Then
      Begin
      If GetPromptType <> TNeoPromptType.ptInner Then
         DrawPrompt(aCanvas, etkLabel, 1, PropOpacity, True);
      End
   Else If Not LSkipField Then
      Begin
      If GetPromptType = TNeoPromptType.ptInner Then
         LOpacity := PropOpacity * (1 - LProgress)
      Else
         LOpacity := PropOpacity;
      DrawPrompt(aCanvas, etkLabel, LProgress, LOpacity, True);
      End;
   End;

// 3. Valor, s� com o editor nativo fechado.
If MaskActive Then
   LDisplay := MaskedText
Else
   LDisplay := PropText;
If ShouldPaintDisplayText And (LDisplay <> '') Then
   Begin
   LRect := GetEditRect;
   LValueLocked := False;
   LColor := FDecoration.ValueFontColor(LValueLocked);
   If Not LValueLocked Then
      Begin
      If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
         LColor := TNeoNeu.ActiveTokens.TextPrimary
      Else
         LColor := EditVisualState.TextColor;
      End;
   If FCurrency And MaskActive Then
      LHorz := TTextAlign.Trailing
   Else
      LHorz := TTextAlign.Leading;
   PreparePaintText(FValueDef, FValuePara, LDisplay, FDecoration.PropFontFamily,
      FDecoration.PropFontSize, FDecoration.PropFontWeight, FDecoration.ValueFontSlant,
      FMultiline Or FAutoHeight, LHorz, SingleLineVAlign);
   NotePaintColor(FValueDef, FValuePara, LColor);
   TNeoCoreText.DrawCachedText(aCanvas, FValueDef, LRect, FValuePara, PropOpacity);
   End;

{ 4. Help ou Error, abaixo da borda. Error ocupa o lugar do Help. }
If FDecoration.PropErrorText <> '' Then
   LMessageKind := etkError
Else If FDecoration.PropHelperText <> '' Then
   LMessageKind := etkHelp
Else
   LMessageKind := etkLabel;
If (FDecoration.PropErrorText <> '') Or (FDecoration.PropHelperText <> '') Then
   Begin
   LStyle := FDecoration.TextStyle(LMessageKind);
   If LStyle.PropFontFamily <> '' Then
      LFamily := LStyle.PropFontFamily
   Else
      LFamily := FDecoration.PropFontFamily;
   If LStyle.PropFontSize > 0 Then
      LSize := LStyle.PropFontSize
   Else
      LSize := FDecoration.PropFontSize;
   If (LStyle.PropFontFamily <> '') Or (LStyle.PropFontSize > 0) Then
      LWeight := LStyle.PropFontWeight
   Else
      LWeight := FDecoration.PropFontWeight;
   If LMessageKind = etkError Then
      LColor := RoleColor(etkError, NeoTheme.ActiveRole(FRole).Edits.Error.TextColor)
   Else
      LColor := RoleColor(etkHelp, NeoTheme.ActiveRole(FRole).Typography.Caption.Color);
   PreparePaintText(FMessageDef, FMessagePara, LStyle.PropText, LFamily, LSize, LWeight,
      TSkFontSlant.Upright, False, TTextAlign.Leading, TTextAlign.Leading);
   NotePaintColor(FMessageDef, FMessagePara, LColor);
   LRect := RectF(16, PropHeight - MessageBandHeight, PropWidth - 16, PropHeight);
   TNeoCoreText.DrawCachedText(aCanvas, FMessageDef, LRect, FMessagePara, PropOpacity);
   End;
Finally
   aCanvas.Restore;
   End;
FPromptPlaced := True;
End;

Procedure TNeoEdit.DoClick(Const aX, aY: Single);
Begin
If FReadOnly Then Exit;
Inherited;
If IsPickerInputType Then
   OpenDateTimePicker;
End;

Procedure TNeoEdit.SetNativeVisible(const aVisible: Boolean);
Begin
If Not aVisible Then
   KillFocus;
End;

Function TNeoEdit.IsNativeEditorActive : Boolean;
Begin
Result := FEditorActive;
End;

Function TNeoEdit.GetNativeEditorTouchRect : TRectF;
Begin
Result := GetNativeEditorRect;
Result.Offset(GetAbsoluteRect.TopLeft);
End;

Function TNeoEdit.GetNativeEditorView : IInterface;
Begin
Result := Nil;
{$IFDEF ANDROID}
If FEditorActive And (FProxy <> Nil) And (TObject(FProxy) Is TNeoEditProxyAndroid) Then
   Result := TNeoEditProxyAndroid(TObject(FProxy)).GetNativeEditorView;
{$ENDIF}
End;

Procedure TNeoEdit.CompleteDeferredNativeHide;
Begin
If Not FDeferredNativeHide Then
   Exit;
FDeferredNativeHide := False;
If FEditorActive Or (FProxy = Nil) Then
   Exit;
{$IF Defined(ANDROID) or Defined(IOS)}
{$IFDEF ANDROID}
If TObject(FProxy) Is TNeoEditProxyAndroid Then
   TNeoEditProxyAndroid(TObject(FProxy)).HideNativeEditorSynced;
{$ENDIF}
{$IFDEF IOS}
If TObject(FProxy) Is TNeoEditProxyiOS Then
   TNeoEditProxyiOS(TObject(FProxy)).HideNativeEditorSynced;
{$ENDIF}
FProxy.Detach;
FProxy := Nil;
{$ENDIF}
End;

Procedure TNeoEdit.DeactivateNativeEditor;
{$IF Defined(ANDROID) or Defined(IOS)}
Var
   LForm : TNeoCustomForm;
{$ENDIF}
Begin
If Not FEditorActive Then
   Exit;
If FProxy <> Nil Then
   Begin
   If MaskActive Then
      FText := LimitDigits(DigitsOnly(FProxy.GetText))
   Else
      FText := FProxy.GetText;
   End;
FEditorActive := False;
{$IF Defined(ANDROID) or Defined(IOS)}
TouchManager.ClearNativeEditorTouchCapture;
{$ENDIF}
ApplyTheme;
UpdateAnimations;
IsDirty := True;
{$IF Defined(ANDROID) or Defined(IOS)}
If (PropScene <> Nil) And (PropScene.GetObject Is TNeoCustomForm) Then
   Begin
   LForm := TNeoCustomForm(PropScene.GetObject);
   LForm.InvalidateControl;
   { 1) Repinta overlay sem PunchNativeEditorHole — fecha o buraco no TextureView }
   LForm.FlushNativeOverlayRender;
   { 2) Esconde o edit nativo 4 ciclos depois (buraco já fechado no overlay) }
   If FProxy <> Nil Then
      Begin
      FDeferredNativeHide := True;
      VSyncManager.PostTask(
         Procedure
         Begin
         CompleteDeferredNativeHide;
         End, 4);
      End;
   End
Else
   Invalidate(Self);
{$ELSE}
Invalidate(Self);
{$ENDIF}
End;

Procedure TNeoEdit.ActivateNativeEditor;
Var
   LText : String;
   LLen  : Integer;
Begin
If (FProxy = Nil) Or IsDestroying Then
   Exit;
FDeferredNativeHide := False;
UpdateProxyLayout;
FAutoHeightFloor := PropHeight;
If FAutoHeight And FMultiline Then
   UpdateAutoHeight;
FEditorActive := True;
If MaskActive Then
   LText := MaskedText
Else
   LText := PropText;
LLen := LText.Length;
{$IFDEF ANDROID}
Log.d('NeoEdit Activate ' + PropName + ' mask=' + BoolToStr(MaskActive, True) +
   ' len=' + LLen.ToString + ' text=' + Copy(LText, 1, 40));
TNeoEditProxyAndroid(TObject(FProxy)).PresentNativeEditor(0, LLen);
{$ELSE}
FProxy.SetVisible(True);
FProxy.SetFocus;
FProxy.SetSelection(0, LLen);
FProxy.OpenKeyboard;
{$ENDIF}
BringNativeToFront;
Invalidate(Self);
End;

Procedure TNeoEdit.SetFocus;
Begin
If FReadOnly Then Exit;
{$IFDEF ANDROID}
Log.d('NeoEdit SetFocus ' + PropName + ' already=' + BoolToStr(TouchManager.FocusedControl = Self, True) +
   ' mask=' + BoolToStr(MaskActive, True));
{$ENDIF}
{ O TouchManager tira o foco de quem estava ativo. Sem isso o editor
  anterior continua inscrito no teclado e recebe as teclas deste. }
If TouchManager.FocusedControl <> Self Then
   Begin
   TouchManager.SetFocus(Self);
   Exit;
   End;
Inherited;
ApplyTheme;

{ Data/hora: foco visual sem teclado; o picker abre no DoClick }
If IsPickerInputType Then
   Begin
   UpdateAnimations;
   Invalidate(Self);
   Exit;
   End;

FInSetFocus := True;
Try
   If FProxy = Nil Then
      CreateProxy;
   If FProxy = Nil Then
      Exit;

   FProxy.SetHint(GetPromptText);
   Case GetPromptType Of
      TNeoPromptType.ptInner:           FProxy.SetDecorationOffset(20);
      TNeoPromptType.ptInside, TNeoPromptType.ptAbove: FProxy.SetDecorationOffset(28);
   Else
      FProxy.SetDecorationOffset(12);
   End;
   UpdateProxyLayout;
   UpdateAnimations;
   ActivateNativeEditor;
Finally
   FInSetFocus := False;
   End;
End;

Procedure TNeoEdit.KillFocus;
Begin
If FInSetFocus Then Exit;
If FLabelAniID <> 0 Then
   Begin
   TNeoAnimator.FreeAnimation(FLabelAniID);
   FLabelAniID := 0;
   End;
If FEditorActive Then
   DeactivateNativeEditor;
If (FProxy <> Nil) And (Not FEditorActive) And (Not MaskActive) Then
   FText := FProxy.GetText;
FAutoHeightFloor := 0;
Inherited;
ApplyTheme;
UpdateAnimations;
If FProxy <> Nil Then
   Begin
   If Not FStayOpen Then
      FProxy.CloseKeyboard;
   If FDeferredNativeHide Then
      FStayOpen := False
   Else
      Begin
      FProxy.Detach;
      FProxy    := Nil;
      FStayOpen := False;
      End;
   End;
If Assigned(FOnExit) Then
   FOnExit(Self);
If Assigned(FOnExitAnon) Then
   FOnExitAnon(Self);
End;

Function TNeoEdit.OnExit(Const aEvent : TNotifyEvent) : TNeoEdit;
Begin
FOnExit := aEvent;
Result := Self;
End;

Function TNeoEdit.OnExit(Const aEvent : TProc<TObject>) : TNeoEdit;
Begin
FOnExitAnon := aEvent;
Result := Self;
End;

Procedure TNeoEdit.SetStayOpen(Const aValue: Boolean);
Begin
FStayOpen := aValue;
End;

function TNeoEdit.BringNativeToFront: TNeoEdit;
var
   LNative : INeoNativeZOrderControl;
begin
Result := Self;
if Supports(FProxy, INeoNativeZOrderControl, LNative) then
   LNative.BringNativeToFront;
end;

function TNeoEdit.SendNativeToBack: TNeoEdit;
var
   LNative : INeoNativeZOrderControl;
begin
Result := Self;
if Supports(FProxy, INeoNativeZOrderControl, LNative) then
   LNative.SendNativeToBack;
end;

End.
