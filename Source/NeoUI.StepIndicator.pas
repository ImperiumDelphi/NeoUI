{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.StepIndicator — Stepper / Indicador de Etapas Material 3 (Skia Nativo):
  4 variantes (Circles, Dots, Segmented, Pills), 2 orientações (Horizontal e
  Vertical), ícones via TNeoIconRegistry, estados semânticos (Pending, Active,
  Completed, Warning, Error, Disabled), navegação controlada, animação Trim Path
  e troca automática de Frames com transição direcional (Horizontal: Left/Right,
  Vertical: Top/Bottom com FollowIncoming).
*******************************************************************************}
Unit NeoUI.StepIndicator;

Interface

Uses
   System.Types,
   System.UITypes,
   System.Classes,
   System.SysUtils,
   System.Math,
   System.Skia,
   System.Generics.Collections,
   FMX.Types,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Ani,
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

Type
   TNeoStepIndicator = Class;

   TNeoStepBeforeChangeEvent = Reference To Function(Const aFromIndex, aToIndex : Integer) : Boolean;
   TNeoStepSelectEvent       = Reference To Procedure(Const aIndex : Integer; Const aFrameName : String);

   TNeoStepItem = Class
   Strict Private
      FText        : String;
      FSubtitle    : String;
      FIconName    : String;
      FFrameName   : String;
      FStatusText  : String;
      FProgress    : Single;
      FOptional    : Boolean;
      FState       : TNeoStepState;
      FHitRect     : TRectF;
   Public
      Constructor Create(Const aText : String; Const aSubtitle : String = '';
         Const aIconName : String = ''; Const aFrameName : String = '');
      Property PropText       : String        Read FText       Write FText;
      Property PropSubtitle   : String        Read FSubtitle   Write FSubtitle;
      Property PropIconName   : String        Read FIconName   Write FIconName;
      Property PropFrameName  : String        Read FFrameName  Write FFrameName;
      Property PropStatusText : String        Read FStatusText Write FStatusText;
      Property PropProgress   : Single        Read FProgress   Write FProgress;
      Property PropOptional   : Boolean       Read FOptional   Write FOptional;
      Property PropState      : TNeoStepState Read FState      Write FState;
      Property PropHitRect    : TRectF        Read FHitRect    Write FHitRect;
   End;

   { Mini-DSL: Variante Visual }
   TNeoStepVariantPicker = Record
   Private
      FOwner : TNeoStepIndicator;
   Public
      Class Function Make(aOwner : TNeoStepIndicator) : TNeoStepVariantPicker; Static;
      Function Circles   : TNeoStepIndicator;
      Function Dots      : TNeoStepIndicator;
      Function Segmented : TNeoStepIndicator;
      Function Pills     : TNeoStepIndicator;
   End;

   { Mini-DSL: Orientação }
   TNeoStepOrientationPicker = Record
   Private
      FOwner : TNeoStepIndicator;
   Public
      Class Function Make(aOwner : TNeoStepIndicator) : TNeoStepOrientationPicker; Static;
      Function Horizontal : TNeoStepIndicator;
      Function Vertical   : TNeoStepIndicator;
   End;

   { Mini-DSL: Estilo do Conector }
   TNeoStepConnectorPicker = Record
   Private
      FOwner : TNeoStepIndicator;
   Public
      Class Function Make(aOwner : TNeoStepIndicator) : TNeoStepConnectorPicker; Static;
      Function Solid  : TNeoStepIndicator;
      Function Dashed : TNeoStepIndicator;
   End;

   { Mini-DSL: Posição do Rótulo }
   TNeoStepLabelPosPicker = Record
   Private
      FOwner : TNeoStepIndicator;
   Public
      Class Function Make(aOwner : TNeoStepIndicator) : TNeoStepLabelPosPicker; Static;
      Function Bottom : TNeoStepIndicator;
      Function Right  : TNeoStepIndicator;
      Function None   : TNeoStepIndicator;
   End;

   { Mini-DSL: Modo de Navegação por Clique/Toque }
   TNeoStepNavModePicker = Record
   Private
      FOwner : TNeoStepIndicator;
   Public
      Class Function Make(aOwner : TNeoStepIndicator) : TNeoStepNavModePicker; Static;
      Function Free          : TNeoStepIndicator;
      Function CompletedOnly : TNeoStepIndicator;
      Function Disabled      : TNeoStepIndicator;
   End;

   { Mini-DSL: Comportamento do Voltar no StepIndicator }
   TNeoStepBackPicker = Record
   Private
      FOwner : TNeoStepIndicator;
   Public
      Class Function Make(aOwner : TNeoStepIndicator) : TNeoStepBackPicker; Static;
      Function PopFrame     : TNeoStepIndicator;
      Function StepPrevious : TNeoStepIndicator;
      Function BackToFirst  : TNeoStepIndicator;
   End;

   { Mini-DSL: Construtor Fluente de Etapa (.Step.Title(...).Subtitle(...).Icon(...).Frame(...).Done) }
   TNeoStepBuilder = Record
   Private
      FOwner     : TNeoStepIndicator;
      FTitle     : String;
      FSubtitle  : String;
      FIconName  : String;
      FFrameName : String;
      FOptional  : Boolean;
      FDisabled  : Boolean;
   Public
      Class Function Make(aOwner : TNeoStepIndicator) : TNeoStepBuilder; Static;
      Function Title   (Const aValue : String)         : TNeoStepBuilder;
      Function Subtitle(Const aValue : String)         : TNeoStepBuilder;
      Function Icon    (Const aValue : String)         : TNeoStepBuilder;
      Function Frame   (Const aValue : String)         : TNeoStepBuilder;
      Function Optional(Const aValue : Boolean = True) : TNeoStepBuilder;
      Function Disabled(Const aValue : Boolean = True) : TNeoStepBuilder;
      Function Done                                    : TNeoStepIndicator;
   End;

   INeoDSLStepIndicator = Interface
      ['{C0E10033-5A10-4E21-9B01-000000000033}']
      Function CurrentIndex(Const aValue : Integer) : TNeoStepIndicator;
      Function StepSize(Const aValue : Single) : TNeoStepIndicator;
      Function LineThickness(Const aValue : Single) : TNeoStepIndicator;
      Function ActiveColor(Const aValue : TAlphaColor) : TNeoStepIndicator;
      Function InactiveColor(Const aValue : TAlphaColor) : TNeoStepIndicator;
      Function CompletedColor(Const aValue : TAlphaColor) : TNeoStepIndicator;
      Function ShowNumbers(Const aValue : Boolean) : TNeoStepIndicator;
      Function ShowStatusBars(Const aValue : Boolean) : TNeoStepIndicator;
   End;

   TNeoStepIndicator = Class(TNeoClickableWidget, INeoDSLStepIndicator, INeoBackHandler)
   Strict Private
      FItems             : TObjectList<TNeoStepItem>;
      FCurrentIndex      : Integer;
      FAllCompleted      : Boolean;
      FVariant           : TNeoStepVariant;
      FOrientation       : TNeoStepOrientation;
      FConnector         : TNeoStepConnector;
      FLabelPos          : TNeoStepLabelPos;
      FNavMode           : TNeoStepNavMode;
      FBackBehavior      : TNeoBackStepBehavior;
      FStepSize          : Single;
      FLineThickness     : Single;
      FActiveColor       : TAlphaColor;
      FInactiveColor     : TAlphaColor;
      FCompletedColor    : TAlphaColor;
      FWarningColor      : TAlphaColor;
      FErrorColor        : TAlphaColor;
      FSurfaceColor      : TAlphaColor;
      FTextColor         : TAlphaColor;
      FMutedTextColor    : TAlphaColor;
      FOnAccentColor     : TAlphaColor;
      FShowNumbers       : Boolean;
      FShowStatusBars    : Boolean;
      FAutoSwitchFrames  : Boolean;
      FFrameAnimDuration : Single;
      FCheckProgress     : Single;
      FLineProgress      : Single;
      FAnimLineFromIdx   : Integer;
      FAnimCheckIdx      : Integer;
      FLineAnimID        : Integer;
      FCheckAnimID       : Integer;
      FHoverIndex        : Integer;
      FColorsLocked      : Boolean;
      FOnChange          : TProc<Integer>;
      FOnSelect          : TNeoStepSelectEvent;
      FOnBeforeChange    : TNeoStepBeforeChangeEvent;
      FPaintA            : ISkPaint;
      FPaintB            : ISkPaint;
      FPaintC            : ISkPaint;
      FPaintD            : ISkPaint;
      FPathBuilder       : ISkPathBuilder;

      Function  GetCount : Integer;
      Function  MakeFont(Const aSize : Single; Const aBold : Boolean) : ISkFont;
      Function  CanNavigateTo(Const aTargetIndex : Integer) : Boolean;
      Procedure SyncStepStates;
      Procedure TriggerFrameTransition(Const aFromIndex, aToIndex : Integer);
      Procedure DrawConnector(Const aCanvas : ISkCanvas; Const aPos1, aPos2 : TPointF;
         Const aFillProgress : Single; Const aCompletedColor : TAlphaColor);
      Procedure DrawStepIconOrBadge(Const aCanvas : ISkCanvas; Const aIndex : Integer;
         Const aPos : TPointF; Const aRadius, aCheckAnim : Single);
      Procedure DrawTextEllipsis(Const aCanvas : ISkCanvas; Const aText : String;
         Const aX, aY, aMaxW : Single; Const aFont : ISkFont; Const aPaint : ISkPaint;
         Const aCentered : Boolean = False);
      Procedure PaintHorizontalCircles(Const aCanvas : ISkCanvas);
      Procedure PaintVerticalCircles(Const aCanvas : ISkCanvas);
      Procedure PaintDots(Const aCanvas : ISkCanvas);
      Procedure PaintSegmented(Const aCanvas : ISkCanvas);
      Procedure PaintPills(Const aCanvas : ISkCanvas);
      Function  HitTestStep(Const aX, aY : Single) : Integer;
   Protected
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
      Procedure ApplyThemeColors; Override;
      Procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseMove(Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseLeave(Const aX, aY : Single); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Function    Role : TNeoRoleBuilder<TNeoStepIndicator>; Overload;

      { Setters internos das Mini-DSLs }
      Procedure SetVariantInternal(Const aValue : TNeoStepVariant);
      Procedure SetOrientationInternal(Const aValue : TNeoStepOrientation);
      Procedure SetConnectorInternal(Const aValue : TNeoStepConnector);
      Procedure SetLabelPosInternal(Const aValue : TNeoStepLabelPos);
      Procedure SetNavModeInternal(Const aValue : TNeoStepNavMode);
      Procedure SetBackBehaviorInternal(Const aValue : TNeoBackStepBehavior);
      Function  AddStepInternal(Const aText, aSubtitle, aIconName, aFrameName : String;
         Const aOptional, aDisabled : Boolean) : TNeoStepIndicator;

      { Mini-DSLs fluentes }
      Function Variant      : TNeoStepVariantPicker;
      Function Orientation  : TNeoStepOrientationPicker;
      Function Connector    : TNeoStepConnectorPicker;
      Function LabelPos     : TNeoStepLabelPosPicker;
      Function Navigation   : TNeoStepNavModePicker;
      Function BackBehavior : TNeoStepBackPicker;

      { INeoBackHandler }
      Function HandleBack : Boolean;
      Function CanGoBack  : Boolean;

      { Construção de passos }
      Function Step : TNeoStepBuilder;
      Function AddStep(Const aText : String) : TNeoStepIndicator;
      Function ClearSteps : TNeoStepIndicator;

      { Controle de fluxo }
      Function CurrentIndex(Const aValue : Integer) : TNeoStepIndicator;
      Function Next : TNeoStepIndicator;
      Function Previous : TNeoStepIndicator;
      Function CompleteAll : TNeoStepIndicator;
      Function Reset : TNeoStepIndicator;

      { Estados & metadados por passo }
      Function StepError(Const aIndex : Integer; Const aMessage : String = '') : TNeoStepIndicator;
      Function StepWarning(Const aIndex : Integer; Const aMessage : String = '') : TNeoStepIndicator;
      Function StepDisabled(Const aIndex : Integer; Const aDisabled : Boolean = True) : TNeoStepIndicator;
      Function StepOptional(Const aIndex : Integer; Const aOptional : Boolean = True) : TNeoStepIndicator;
      Function StepProgress(Const aIndex : Integer; Const aProgress : Single) : TNeoStepIndicator;
      Function StepFrame(Const aIndex : Integer; Const aFrameName : String) : TNeoStepIndicator;
      Function StepClearStatus(Const aIndex : Integer) : TNeoStepIndicator;

      { Aparência & comportamento }
      Function StepSize(Const aValue : Single) : TNeoStepIndicator;
      Function LineThickness(Const aValue : Single) : TNeoStepIndicator;
      Function ActiveColor(Const aValue : TAlphaColor) : TNeoStepIndicator;
      Function InactiveColor(Const aValue : TAlphaColor) : TNeoStepIndicator;
      Function CompletedColor(Const aValue : TAlphaColor) : TNeoStepIndicator;
      Function ShowNumbers(Const aValue : Boolean) : TNeoStepIndicator;
      Function ShowStatusBars(Const aValue : Boolean) : TNeoStepIndicator;
      Function AutoSwitchFrames(Const aEnabled : Boolean = True) : TNeoStepIndicator;
      Function FrameAnimDuration(Const aSeconds : Single) : TNeoStepIndicator;

      { Eventos }
      Function OnChange(Const aValue : TProc<Integer>) : TNeoStepIndicator;
      Function OnSelect(Const aValue : TNeoStepSelectEvent) : TNeoStepIndicator;
      Function OnBeforeChange(Const aValue : TNeoStepBeforeChangeEvent) : TNeoStepIndicator;

      { Leitura }
      Property PropCurrentIndex : Integer Read FCurrentIndex;
      Property PropAllCompleted : Boolean Read FAllCompleted;
      Property PropStepCount    : Integer Read GetCount;
   End;

Implementation

Uses
   System.Rtti,
   NeoUI.CoreIcon,
   NeoUI.FrameBase,
   NeoUI.FrameManager,
   NeoUI.PubSub,
   NeoUI.FrameTransition;

Function StepWithAlpha(Const aColor : TAlphaColor; Const aAlpha : Byte) : TAlphaColor;
Begin
Result := (aColor And $00FFFFFF) Or (Cardinal(aAlpha) Shl 24);
End;

{ TNeoStepItem }

Constructor TNeoStepItem.Create(Const aText, aSubtitle, aIconName, aFrameName : String);
Begin
Inherited Create;
FText       := aText;
FSubtitle   := aSubtitle;
FIconName   := aIconName;
FFrameName  := aFrameName;
FStatusText := '';
FProgress   := 0.0;
FOptional   := False;
FState      := TNeoStepState.Pending;
FHitRect    := TRectF.Empty;
End;

{ Mini-DSL Pickers }

Class Function TNeoStepVariantPicker.Make(aOwner : TNeoStepIndicator) : TNeoStepVariantPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoStepVariantPicker.Circles : TNeoStepIndicator;
Begin
FOwner.SetVariantInternal(TNeoStepVariant.Circles);
Result := FOwner;
End;

Function TNeoStepVariantPicker.Dots : TNeoStepIndicator;
Begin
FOwner.SetVariantInternal(TNeoStepVariant.Dots);
Result := FOwner;
End;

Function TNeoStepVariantPicker.Segmented : TNeoStepIndicator;
Begin
FOwner.SetVariantInternal(TNeoStepVariant.Segmented);
Result := FOwner;
End;

Function TNeoStepVariantPicker.Pills : TNeoStepIndicator;
Begin
FOwner.SetVariantInternal(TNeoStepVariant.Pills);
Result := FOwner;
End;

Class Function TNeoStepOrientationPicker.Make(aOwner : TNeoStepIndicator) : TNeoStepOrientationPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoStepOrientationPicker.Horizontal : TNeoStepIndicator;
Begin
FOwner.SetOrientationInternal(TNeoStepOrientation.Horizontal);
Result := FOwner;
End;

Function TNeoStepOrientationPicker.Vertical : TNeoStepIndicator;
Begin
FOwner.SetOrientationInternal(TNeoStepOrientation.Vertical);
Result := FOwner;
End;

Class Function TNeoStepConnectorPicker.Make(aOwner : TNeoStepIndicator) : TNeoStepConnectorPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoStepConnectorPicker.Solid : TNeoStepIndicator;
Begin
FOwner.SetConnectorInternal(TNeoStepConnector.Solid);
Result := FOwner;
End;

Function TNeoStepConnectorPicker.Dashed : TNeoStepIndicator;
Begin
FOwner.SetConnectorInternal(TNeoStepConnector.Dashed);
Result := FOwner;
End;

Class Function TNeoStepLabelPosPicker.Make(aOwner : TNeoStepIndicator) : TNeoStepLabelPosPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoStepLabelPosPicker.Bottom : TNeoStepIndicator;
Begin
FOwner.SetLabelPosInternal(TNeoStepLabelPos.Bottom);
Result := FOwner;
End;

Function TNeoStepLabelPosPicker.Right : TNeoStepIndicator;
Begin
FOwner.SetLabelPosInternal(TNeoStepLabelPos.Right);
Result := FOwner;
End;

Function TNeoStepLabelPosPicker.None : TNeoStepIndicator;
Begin
FOwner.SetLabelPosInternal(TNeoStepLabelPos.None);
Result := FOwner;
End;

Class Function TNeoStepNavModePicker.Make(aOwner : TNeoStepIndicator) : TNeoStepNavModePicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoStepNavModePicker.Free : TNeoStepIndicator;
Begin
FOwner.SetNavModeInternal(TNeoStepNavMode.Free);
Result := FOwner;
End;

Function TNeoStepNavModePicker.CompletedOnly : TNeoStepIndicator;
Begin
FOwner.SetNavModeInternal(TNeoStepNavMode.CompletedOnly);
Result := FOwner;
End;

Function TNeoStepNavModePicker.Disabled : TNeoStepIndicator;
Begin
FOwner.SetNavModeInternal(TNeoStepNavMode.Disabled);
Result := FOwner;
End;

{ TNeoStepIndicator }

Constructor TNeoStepIndicator.Create;
Begin
Inherited Create;
SetRole(TNeoRole.nrPrimary);
FItems             := TObjectList<TNeoStepItem>.Create(True);
FCurrentIndex      := 0;
FAllCompleted      := False;
FVariant           := TNeoStepVariant.Circles;
FOrientation       := TNeoStepOrientation.Horizontal;
FConnector         := TNeoStepConnector.Solid;
FLabelPos          := TNeoStepLabelPos.Bottom;
FNavMode           := TNeoStepNavMode.Free;
FBackBehavior      := TNeoBackStepBehavior.bsStepPrevious;
FStepSize          := 32;
FLineThickness     := 3;
FActiveColor       := $FF1E3A5F;
FInactiveColor     := $FFE2E8F0;
FCompletedColor    := $FF1E3A5F;
FWarningColor      := $FFF59E0B;
FErrorColor        := $FFEF4444;
FSurfaceColor      := $FFFFFFFF;
FTextColor         := $FF0F172A;
FMutedTextColor    := $FF64748B;
FOnAccentColor     := $FFFFFFFF;
FShowNumbers       := True;
FShowStatusBars    := False;
FAutoSwitchFrames  := True;
FFrameAnimDuration := 0.28;
FCheckProgress     := 1.0;
FLineProgress      := 1.0;
FAnimLineFromIdx   := -1;
FAnimCheckIdx      := -1;
FLineAnimID        := 0;
FCheckAnimID       := 0;
FHoverIndex        := -1;
FColorsLocked      := False;
FPaintA            := TSkPaint.Create;
FPaintA.AntiAlias  := True;
FPaintB            := TSkPaint.Create;
FPaintB.AntiAlias  := True;
FPaintC            := TSkPaint.Create;
FPaintC.AntiAlias  := True;
FPaintD            := TSkPaint.Create;
FPaintD.AntiAlias  := True;
FPathBuilder       := TSkPathBuilder.Create;
ApplyTheme;
PropWidth          := 400;
PropHeight         := 84;
TouchMode.Click;
End;

Destructor TNeoStepIndicator.Destroy;
Begin
TNeoAnimator.CancelAnimation(FLineAnimID);
TNeoAnimator.CancelAnimation(FCheckAnimID);
FreeAndNil(FItems);
Inherited Destroy;
End;

Function TNeoStepIndicator.GetCount : Integer;
Begin
Result := FItems.Count;
End;

Function TNeoStepIndicator.Role : TNeoRoleBuilder<TNeoStepIndicator>;
Begin
Result := TNeoRoleBuilder<TNeoStepIndicator>.Create(Self);
End;

Procedure TNeoStepIndicator.ApplyThemeColors;
Var
   LDef      : TNeoRoleDefinition;
   LProgress : TNeoTrackVisualSpec;
Begin
Inherited ApplyThemeColors;
If NeoTheme = Nil Then Exit;
LDef := NeoTheme.ActiveRole(FRole);
FSurfaceColor   := LDef.Panels.Primary.Background.Color;
If FSurfaceColor = TAlphaColors.Null Then FSurfaceColor := $FFFFFFFF;
FTextColor      := LDef.Typography.Title.Color;
FMutedTextColor := LDef.Typography.Caption.Color;
FOnAccentColor  := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Text.Color;
If FOnAccentColor = TAlphaColors.Null Then FOnAccentColor := $FFFFFFFF;
FWarningColor   := LDef.Dialogs.IconWarning.Fill;
FErrorColor     := LDef.Dialogs.IconError.Fill;

If FColorsLocked Then
   Begin
   InvalidateControl;
   Exit;
   End;

LProgress       := LDef.Bars.Progress;
FActiveColor    := LProgress.ActiveTrackColor;
FCompletedColor := LProgress.ActiveTrackColor;
If LProgress.TrackColor <> TAlphaColors.Null Then
   FInactiveColor := LProgress.TrackColor
Else
   FInactiveColor := $FFE2E8F0;
InvalidateControl;
End;

Procedure TNeoStepIndicator.SyncStepStates;
Var
   Li : Integer;
Begin
For Li := 0 To FItems.Count - 1 Do
   Begin
   If FItems[Li].PropState In [TNeoStepState.Warning, TNeoStepState.Error, TNeoStepState.Disabled] Then
      Continue;
   If FAllCompleted Or (Li < FCurrentIndex) Then
      FItems[Li].PropState := TNeoStepState.Completed
   Else If Li = FCurrentIndex Then
      FItems[Li].PropState := TNeoStepState.Active
   Else
      FItems[Li].PropState := TNeoStepState.Pending;
   End;
End;

Function TNeoStepIndicator.CanNavigateTo(Const aTargetIndex : Integer) : Boolean;
Begin
Result := False;
If (aTargetIndex < 0) Or (aTargetIndex >= FItems.Count) Then Exit;
If FItems[aTargetIndex].PropState = TNeoStepState.Disabled Then Exit;
Case FNavMode Of
   TNeoStepNavMode.Disabled:
      Result := False;
   TNeoStepNavMode.CompletedOnly:
      Result := (aTargetIndex <= FCurrentIndex) Or
                (FItems[aTargetIndex].PropState = TNeoStepState.Completed);
   TNeoStepNavMode.Free:
      Result := True;
   End;
End;

Procedure TNeoStepIndicator.TriggerFrameTransition(Const aFromIndex, aToIndex : Integer);
Var
   LFrameName : String;
   LForward   : Boolean;
   LKind      : TNeoFrameTransitionKind;
   LFrame     : INeoFrame;
   LBase      : TNeoFrameBase;
Begin
If (Not FAutoSwitchFrames) Or (aToIndex < 0) Or (aToIndex >= FItems.Count) Then Exit;
LFrameName := Trim(FItems[aToIndex].PropFrameName);
If LFrameName = '' Then Exit;

LForward := (aToIndex >= aFromIndex);
If FOrientation = TNeoStepOrientation.Vertical Then
   Begin
   If LForward Then
      LKind := TNeoFrameTransitionKind.SlideFromBottom
   Else
      LKind := TNeoFrameTransitionKind.SlideFromTop;
   End
Else
   Begin
   If LForward Then
      LKind := TNeoFrameTransitionKind.SlideFromRight
   Else
      LKind := TNeoFrameTransitionKind.SlideFromLeft;
   End;

If TNeoFrameManager.Current = Nil Then Exit;
LFrame := TNeoFrameManager.Current.Frame(LFrameName);
If (LFrame <> Nil) And (LFrame Is TNeoFrameBase) Then
   Begin
   LBase := TNeoFrameBase(LFrame);
   LBase.ApplyAnimation(
      LKind, LKind,
      FFrameAnimDuration,
      TNeoFrameInterpolation.Cubic,
      TNeoFrameCoverBehavior.FollowIncoming,
      False,
      True, True, True, True);
   End;
TNeoFrameManager.Current.Show(LFrameName);
End;

{ Setters internos }

Procedure TNeoStepIndicator.SetVariantInternal(Const aValue : TNeoStepVariant);
Begin
FVariant := aValue;
InvalidateControl;
End;

Procedure TNeoStepIndicator.SetOrientationInternal(Const aValue : TNeoStepOrientation);
Begin
FOrientation := aValue;
InvalidateControl;
End;

Procedure TNeoStepIndicator.SetConnectorInternal(Const aValue : TNeoStepConnector);
Begin
FConnector := aValue;
InvalidateControl;
End;

Procedure TNeoStepIndicator.SetLabelPosInternal(Const aValue : TNeoStepLabelPos);
Begin
FLabelPos := aValue;
InvalidateControl;
End;

Procedure TNeoStepIndicator.SetNavModeInternal(Const aValue : TNeoStepNavMode);
Begin
FNavMode := aValue;
End;

Procedure TNeoStepIndicator.SetBackBehaviorInternal(Const aValue : TNeoBackStepBehavior);
Begin
FBackBehavior := aValue;
End;

{ TNeoStepBackPicker }

Class Function TNeoStepBackPicker.Make(aOwner : TNeoStepIndicator) : TNeoStepBackPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoStepBackPicker.PopFrame : TNeoStepIndicator;
Begin
FOwner.SetBackBehaviorInternal(TNeoBackStepBehavior.bsPopFrame);
Result := FOwner;
End;

Function TNeoStepBackPicker.StepPrevious : TNeoStepIndicator;
Begin
FOwner.SetBackBehaviorInternal(TNeoBackStepBehavior.bsStepPrevious);
Result := FOwner;
End;

Function TNeoStepBackPicker.BackToFirst : TNeoStepIndicator;
Begin
FOwner.SetBackBehaviorInternal(TNeoBackStepBehavior.bsBackToFirst);
Result := FOwner;
End;

{ Mini-DSLs }

Function TNeoStepIndicator.BackBehavior : TNeoStepBackPicker;
Begin
Result := TNeoStepBackPicker.Make(Self);
End;

Function TNeoStepIndicator.HandleBack : Boolean;
Var
   LOldIdx : Integer;
Begin
Result := False;
If (FItems.Count = 0) Or (FCurrentIndex <= 0) Then
   Exit;
LOldIdx := FCurrentIndex;
Case FBackBehavior Of
   TNeoBackStepBehavior.bsPopFrame:
      Result := False;
   TNeoBackStepBehavior.bsStepPrevious:
      Begin
      Previous;
      Result := (FCurrentIndex <> LOldIdx);
      End;
   TNeoBackStepBehavior.bsBackToFirst:
      Begin
      CurrentIndex(0);
      Result := (FCurrentIndex <> LOldIdx);
      End;
   End;
End;

Function TNeoStepIndicator.CanGoBack : Boolean;
Begin
Result := (FBackBehavior <> TNeoBackStepBehavior.bsPopFrame) And (FCurrentIndex > 0);
End;

Function TNeoStepIndicator.Variant : TNeoStepVariantPicker;
Begin
Result := TNeoStepVariantPicker.Make(Self);
End;

Function TNeoStepIndicator.Orientation : TNeoStepOrientationPicker;
Begin
Result := TNeoStepOrientationPicker.Make(Self);
End;

Function TNeoStepIndicator.Connector : TNeoStepConnectorPicker;
Begin
Result := TNeoStepConnectorPicker.Make(Self);
End;

Function TNeoStepIndicator.LabelPos : TNeoStepLabelPosPicker;
Begin
Result := TNeoStepLabelPosPicker.Make(Self);
End;

Function TNeoStepIndicator.Navigation : TNeoStepNavModePicker;
Begin
Result := TNeoStepNavModePicker.Make(Self);
End;

{ Construção de passos }

{ TNeoStepBuilder }

Class Function TNeoStepBuilder.Make(aOwner : TNeoStepIndicator) : TNeoStepBuilder;
Begin
Result            := Default(TNeoStepBuilder);
Result.FOwner     := aOwner;
End;

Function TNeoStepBuilder.Title(Const aValue : String) : TNeoStepBuilder;
Begin
FTitle := aValue;
Result := Self;
End;

Function TNeoStepBuilder.Subtitle(Const aValue : String) : TNeoStepBuilder;
Begin
FSubtitle := aValue;
Result    := Self;
End;

Function TNeoStepBuilder.Icon(Const aValue : String) : TNeoStepBuilder;
Begin
FIconName := aValue;
Result    := Self;
End;

Function TNeoStepBuilder.Frame(Const aValue : String) : TNeoStepBuilder;
Begin
FFrameName := aValue;
Result     := Self;
End;

Function TNeoStepBuilder.Optional(Const aValue : Boolean) : TNeoStepBuilder;
Begin
FOptional := aValue;
Result    := Self;
End;

Function TNeoStepBuilder.Disabled(Const aValue : Boolean) : TNeoStepBuilder;
Begin
FDisabled := aValue;
Result    := Self;
End;

Function TNeoStepBuilder.Done : TNeoStepIndicator;
Begin
Result := FOwner.AddStepInternal(FTitle, FSubtitle, FIconName, FFrameName, FOptional, FDisabled);
End;

Function TNeoStepIndicator.AddStepInternal(Const aText, aSubtitle, aIconName, aFrameName : String;
   Const aOptional, aDisabled : Boolean) : TNeoStepIndicator;
Var
   LItem : TNeoStepItem;
Begin
LItem              := TNeoStepItem.Create(aText, aSubtitle, aIconName, aFrameName);
LItem.PropOptional := aOptional;
If aDisabled Then
   LItem.PropState := TNeoStepState.Disabled;
FItems.Add(LItem);
SyncStepStates;
InvalidateControl;
Result := Self;
End;

Function TNeoStepIndicator.Step : TNeoStepBuilder;
Begin
Result := TNeoStepBuilder.Make(Self);
End;

Function TNeoStepIndicator.AddStep(Const aText : String) : TNeoStepIndicator;
Begin
Result := AddStepInternal(aText, '', '', '', False, False);
End;

Function TNeoStepIndicator.ClearSteps : TNeoStepIndicator;
Begin
TNeoAnimator.CancelAnimation(FLineAnimID);
TNeoAnimator.CancelAnimation(FCheckAnimID);
FItems.Clear;
FCurrentIndex    := 0;
FAllCompleted    := False;
FHoverIndex      := -1;
FAnimLineFromIdx := -1;
FAnimCheckIdx    := -1;
InvalidateControl;
Result := Self;
End;

{ Controle de fluxo }

Function TNeoStepIndicator.CurrentIndex(Const aValue : Integer) : TNeoStepIndicator;
Var
   LPrev    : Integer;
   LForward : Boolean;
Begin
Result := Self;
If (aValue < 0) Or (aValue >= FItems.Count) Then Exit;
If (aValue = FCurrentIndex) And (Not FAllCompleted) Then Exit;

If Assigned(FOnBeforeChange) Then
   If Not FOnBeforeChange(FCurrentIndex, aValue) Then
      Exit;

TNeoAnimator.CancelAnimation(FLineAnimID);
TNeoAnimator.CancelAnimation(FCheckAnimID);

LPrev         := FCurrentIndex;
LForward      := aValue > LPrev;
FCurrentIndex := aValue;
FAllCompleted := False;

If LForward Then
   Begin
   FAnimLineFromIdx := LPrev;
   FAnimCheckIdx    := LPrev;
   FLineProgress    := 0.0;
   FCheckProgress   := 0.0;

   { Anima o check do passo recém-concluído e a linha conectora simultaneamente }
   FCheckAnimID := TNeoAnimator.Setup
      .StartFrom(0.0)
      .FinishAt (1.0)
      .Duration (0.26)
      .AniType.EaseOut
      .Interpolation.Cubic
      .AnimateFloat(Procedure(aIdx : Integer; aVal : Single)
         Begin
         FCheckProgress := aVal;
         InvalidateControl;
         End)
      .Start;

   FLineAnimID := TNeoAnimator.Setup
      .StartFrom(0.0)
      .FinishAt (1.0)
      .Duration (0.28)
      .AniType.EaseOut
      .Interpolation.Cubic
      .AnimateFloat(Procedure(aIdx : Integer; aVal : Single)
         Begin
         FLineProgress := aVal;
         InvalidateControl;
         End)
      .OnFinish(Procedure
         Begin
         FAnimLineFromIdx := -1;
         FAnimCheckIdx    := -1;
         InvalidateControl;
         End)
      .Start;
   End
Else
   Begin
   FAnimLineFromIdx := -1;
   FAnimCheckIdx    := -1;
   FLineProgress    := 1.0;
   FCheckProgress   := 1.0;
   End;

SyncStepStates;
TriggerFrameTransition(LPrev, FCurrentIndex);

If Assigned(FOnChange) Then
   FOnChange(FCurrentIndex);
If Assigned(FOnSelect) Then
   FOnSelect(FCurrentIndex, FItems[FCurrentIndex].PropFrameName);
TNeoMessageBus.Current.Publish('TITLEBAR_SYNC', TValue.Empty);
InvalidateControl;
End;

Function TNeoStepIndicator.Next : TNeoStepIndicator;
Var
   LNext : Integer;
Begin
Result := Self;
If FItems.Count = 0 Then Exit;
If FCurrentIndex >= FItems.Count - 1 Then
   Exit(CompleteAll);
LNext := FCurrentIndex + 1;
While (LNext < FItems.Count) And (FItems[LNext].PropState = TNeoStepState.Disabled) Do
   Inc(LNext);
If LNext < FItems.Count Then
   CurrentIndex(LNext)
Else
   CompleteAll;
End;

Function TNeoStepIndicator.Previous : TNeoStepIndicator;
Var
   LPrev : Integer;
Begin
Result := Self;
If FItems.Count = 0 Then Exit;
If FAllCompleted Then
   Begin
   FAllCompleted := False;
   SyncStepStates;
   InvalidateControl;
   Exit;
   End;
LPrev := FCurrentIndex - 1;
While (LPrev >= 0) And (FItems[LPrev].PropState = TNeoStepState.Disabled) Do
   Dec(LPrev);
If LPrev >= 0 Then
   CurrentIndex(LPrev);
End;

Function TNeoStepIndicator.CompleteAll : TNeoStepIndicator;
Begin
Result := Self;
If FItems.Count = 0 Then Exit;
TNeoAnimator.CancelAnimation(FLineAnimID);
TNeoAnimator.CancelAnimation(FCheckAnimID);
FAllCompleted    := True;
FAnimCheckIdx    := FItems.Count - 1;
FCheckProgress   := 0.0;
FLineProgress    := 1.0;
SyncStepStates;

FCheckAnimID := TNeoAnimator.Setup
   .StartFrom(0.0)
   .FinishAt (1.0)
   .Duration (0.28)
   .AniType.EaseOut
   .Interpolation.Cubic
   .AnimateFloat(Procedure(aIdx : Integer; aVal : Single)
      Begin
      FCheckProgress := aVal;
      InvalidateControl;
      End)
   .OnFinish(Procedure
      Begin
      FAnimCheckIdx := -1;
      InvalidateControl;
      End)
   .Start;

InvalidateControl;
End;

Function TNeoStepIndicator.Reset : TNeoStepIndicator;
Var
   Li : Integer;
Begin
TNeoAnimator.CancelAnimation(FLineAnimID);
TNeoAnimator.CancelAnimation(FCheckAnimID);
FCurrentIndex    := 0;
FAllCompleted    := False;
FAnimLineFromIdx := -1;
FAnimCheckIdx    := -1;
FLineProgress    := 1.0;
FCheckProgress   := 1.0;
For Li := 0 To FItems.Count - 1 Do
   Begin
   FItems[Li].PropState      := TNeoStepState.Pending;
   FItems[Li].PropStatusText := '';
   FItems[Li].PropProgress   := 0.0;
   End;
SyncStepStates;
InvalidateControl;
Result := Self;
End;

{ Estados & metadados por passo }

Function TNeoStepIndicator.StepError(Const aIndex : Integer; Const aMessage : String) : TNeoStepIndicator;
Begin
If (aIndex >= 0) And (aIndex < FItems.Count) Then
   Begin
   FItems[aIndex].PropState      := TNeoStepState.Error;
   FItems[aIndex].PropStatusText := aMessage;
   InvalidateControl;
   End;
Result := Self;
End;

Function TNeoStepIndicator.StepWarning(Const aIndex : Integer; Const aMessage : String) : TNeoStepIndicator;
Begin
If (aIndex >= 0) And (aIndex < FItems.Count) Then
   Begin
   FItems[aIndex].PropState      := TNeoStepState.Warning;
   FItems[aIndex].PropStatusText := aMessage;
   InvalidateControl;
   End;
Result := Self;
End;

Function TNeoStepIndicator.StepDisabled(Const aIndex : Integer; Const aDisabled : Boolean) : TNeoStepIndicator;
Begin
If (aIndex >= 0) And (aIndex < FItems.Count) Then
   Begin
   If aDisabled Then
      FItems[aIndex].PropState := TNeoStepState.Disabled
   Else
      Begin
      FItems[aIndex].PropState := TNeoStepState.Pending;
      SyncStepStates;
      End;
   InvalidateControl;
   End;
Result := Self;
End;

Function TNeoStepIndicator.StepOptional(Const aIndex : Integer; Const aOptional : Boolean) : TNeoStepIndicator;
Begin
If (aIndex >= 0) And (aIndex < FItems.Count) Then
   Begin
   FItems[aIndex].PropOptional := aOptional;
   InvalidateControl;
   End;
Result := Self;
End;

Function TNeoStepIndicator.StepProgress(Const aIndex : Integer; Const aProgress : Single) : TNeoStepIndicator;
Begin
If (aIndex >= 0) And (aIndex < FItems.Count) Then
   Begin
   FItems[aIndex].PropProgress := EnsureRange(aProgress, 0.0, 1.0);
   InvalidateControl;
   End;
Result := Self;
End;

Function TNeoStepIndicator.StepFrame(Const aIndex : Integer; Const aFrameName : String) : TNeoStepIndicator;
Begin
If (aIndex >= 0) And (aIndex < FItems.Count) Then
   FItems[aIndex].PropFrameName := aFrameName;
Result := Self;
End;

Function TNeoStepIndicator.StepClearStatus(Const aIndex : Integer) : TNeoStepIndicator;
Begin
If (aIndex >= 0) And (aIndex < FItems.Count) Then
   Begin
   FItems[aIndex].PropState      := TNeoStepState.Pending;
   FItems[aIndex].PropStatusText := '';
   SyncStepStates;
   InvalidateControl;
   End;
Result := Self;
End;

{ Aparência & comportamento }

Function TNeoStepIndicator.StepSize(Const aValue : Single) : TNeoStepIndicator;
Begin
FStepSize := EnsureRange(aValue, 18, 52);
InvalidateControl;
Result := Self;
End;

Function TNeoStepIndicator.LineThickness(Const aValue : Single) : TNeoStepIndicator;
Begin
FLineThickness := EnsureRange(aValue, 1.5, 8);
InvalidateControl;
Result := Self;
End;

Function TNeoStepIndicator.ActiveColor(Const aValue : TAlphaColor) : TNeoStepIndicator;
Begin
FColorsLocked := True;
FActiveColor  := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoStepIndicator.InactiveColor(Const aValue : TAlphaColor) : TNeoStepIndicator;
Begin
FColorsLocked  := True;
FInactiveColor := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoStepIndicator.CompletedColor(Const aValue : TAlphaColor) : TNeoStepIndicator;
Begin
FColorsLocked   := True;
FCompletedColor := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoStepIndicator.ShowNumbers(Const aValue : Boolean) : TNeoStepIndicator;
Begin
FShowNumbers := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoStepIndicator.ShowStatusBars(Const aValue : Boolean) : TNeoStepIndicator;
Begin
FShowStatusBars := aValue;
InvalidateControl;
Result := Self;
End;

Function TNeoStepIndicator.AutoSwitchFrames(Const aEnabled : Boolean) : TNeoStepIndicator;
Begin
FAutoSwitchFrames := aEnabled;
Result := Self;
End;

Function TNeoStepIndicator.FrameAnimDuration(Const aSeconds : Single) : TNeoStepIndicator;
Begin
FFrameAnimDuration := EnsureRange(aSeconds, 0.05, 1.0);
Result := Self;
End;

Function TNeoStepIndicator.OnChange(Const aValue : TProc<Integer>) : TNeoStepIndicator;
Begin
FOnChange := aValue;
Result    := Self;
End;

Function TNeoStepIndicator.OnSelect(Const aValue : TNeoStepSelectEvent) : TNeoStepIndicator;
Begin
FOnSelect := aValue;
Result    := Self;
End;

Function TNeoStepIndicator.OnBeforeChange(Const aValue : TNeoStepBeforeChangeEvent) : TNeoStepIndicator;
Begin
FOnBeforeChange := aValue;
Result          := Self;
End;

{ Interação Mouse / Toque }

Function TNeoStepIndicator.HitTestStep(Const aX, aY : Single) : Integer;
Var
   Li  : Integer;
   LPt : TPointF;
Begin
Result := -1;
LPt    := PointF(aX, aY);
For Li := 0 To FItems.Count - 1 Do
   If FItems[Li].PropHitRect.Contains(LPt) Then
      Exit(Li);
End;

Procedure TNeoStepIndicator.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Var
   LIdx : Integer;
Begin
Inherited MouseDown(aButton, aShift, aX, aY);
If FItems.Count = 0 Then Exit;
LIdx := HitTestStep(aX, aY);
If (LIdx >= 0) And CanNavigateTo(LIdx) Then
   CurrentIndex(LIdx);
End;

Procedure TNeoStepIndicator.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
Var
   LIdx : Integer;
Begin
Inherited MouseMove(aShift, aX, aY);
LIdx := HitTestStep(aX, aY);
If (LIdx >= 0) And (Not CanNavigateTo(LIdx)) Then
   LIdx := -1;
If LIdx <> FHoverIndex Then
   Begin
   FHoverIndex := LIdx;
   InvalidateControl;
   End;
End;

Procedure TNeoStepIndicator.MouseLeave(Const aX, aY : Single);
Begin
Inherited MouseLeave(aX, aY);
If FHoverIndex <> -1 Then
   Begin
   FHoverIndex := -1;
   InvalidateControl;
   End;
End;

{ Helpers Skia }

Function TNeoStepIndicator.MakeFont(Const aSize : Single; Const aBold : Boolean) : ISkFont;
Var
   LFamily : String;
   LWeight : TSkFontWeight;
Begin
LFamily := '';
If NeoTheme <> Nil Then
   LFamily := NeoTheme.ActiveRole(FRole).Typography.Body.FontFamily;
If aBold Then LWeight := TSkFontWeight.SemiBold Else LWeight := TSkFontWeight.Normal;
Result := TNeoCoreControl.CachedFont(LFamily, aSize,
   TSkFontStyle.Create(LWeight, TSkFontWidth.Normal, TSkFontSlant.Upright),
   TSkFontEdging.AntiAlias);
End;

Procedure TNeoStepIndicator.DrawTextEllipsis(Const aCanvas : ISkCanvas; Const aText : String;
   Const aX, aY, aMaxW : Single; Const aFont : ISkFont; Const aPaint : ISkPaint; Const aCentered : Boolean);
Var
   LStr : String;
   LW   : Single;
Begin
If (aText = '') Or (aMaxW <= 4) Then Exit;
LStr := aText;
LW   := aFont.MeasureText(LStr);
If LW > aMaxW Then
   Begin
   While (Length(LStr) > 1) And (aFont.MeasureText(LStr + '…') > aMaxW) Do
      Delete(LStr, Length(LStr), 1);
   LStr := LStr + '…';
   LW   := aFont.MeasureText(LStr);
   End;
If aCentered Then
   aCanvas.DrawSimpleText(LStr, aX - (LW * 0.5), aY, aFont, aPaint)
Else
   aCanvas.DrawSimpleText(LStr, aX, aY, aFont, aPaint);
End;

Procedure TNeoStepIndicator.DrawConnector(Const aCanvas : ISkCanvas; Const aPos1, aPos2 : TPointF;
   Const aFillProgress : Single; Const aCompletedColor : TAlphaColor);
Var
   LPaint      : ISkPaint;
   LDiff       : TPointF;
   LIsHorz     : Boolean;
   LGrooveW    : Single;
   LTubeW      : Single;
   LProg       : Single;
   LGrooveRect : TRectF;
   LTubeRect   : TRectF;
   LSpecRect   : TRectF;
   LTopClr     : TAlphaColor;
   LBotClr     : TAlphaColor;
Begin
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   LIsHorz  := Abs(aPos2.Y - aPos1.Y) <= Abs(aPos2.X - aPos1.X);
   LGrooveW := Max(8.0, FLineThickness * 2.4);
   LTubeW   := Max(3.6, LGrooveW * 0.46);

   { 1. Canaleta / sulco escavado contínuo (sempre visível em todos os conectores) }
   If LIsHorz Then
      LGrooveRect := RectF(Min(aPos1.X, aPos2.X), aPos1.Y - LGrooveW * 0.5,
                           Max(aPos1.X, aPos2.X), aPos1.Y + LGrooveW * 0.5)
   Else
      LGrooveRect := RectF(aPos1.X - LGrooveW * 0.5, Min(aPos1.Y, aPos2.Y),
                           aPos1.X + LGrooveW * 0.5, Max(aPos1.Y, aPos2.Y));
   TNeoNeu.DrawInsetRect(aCanvas, LGrooveRect, LGrooveW * 0.5, TNeoNeuDepth.ndDeep);

   { 2. Tubo cilíndrico 3D mais fino correndo pelo centro do sulco (mantendo as bordas do sulco visíveis!) }
   LProg := EnsureRange(aFillProgress, 0.0, 1.0);
   If LProg > 0.005 Then
      Begin
      If LIsHorz Then
         LTubeRect := RectF(LGrooveRect.Left + 1.5, aPos1.Y - LTubeW * 0.5,
                            LGrooveRect.Left + 1.5 + Max(LTubeW, (LGrooveRect.Width - 3.0) * LProg),
                            aPos1.Y + LTubeW * 0.5)
      Else
         LTubeRect := RectF(aPos1.X - LTubeW * 0.5, LGrooveRect.Top + 1.5,
                            aPos1.X + LTubeW * 0.5,
                            LGrooveRect.Top + 1.5 + Max(LTubeW, (LGrooveRect.Height - 3.0) * LProg));

      LPaint := FPaintA;
      LPaint.Reset;
      LPaint.AntiAlias := True;
      LPaint.Style     := TSkPaintStyle.Fill;

      { Sombra suave do tubo dentro da canaleta }
      LPaint.Color  := TNeoNeu.ActiveTokens.DarkShadow;
      LPaint.AlphaF := 0.45;
      aCanvas.Save;
      Try
         aCanvas.Translate(0.7, 1.0);
         aCanvas.DrawRoundRect(LTubeRect, LTubeW * 0.5, LTubeW * 0.5, LPaint);
      Finally
         aCanvas.Restore;
         End;

      { Corpo cilíndrico 3D com gradiente perpendicular }
      LTopClr := TNeoColors.Blend(TAlphaColors.White, aCompletedColor, 0.28);
      LBotClr := TNeoColors.Blend(TAlphaColors.Black, aCompletedColor, 0.14);
      LPaint.AlphaF := 1.0;
      If LIsHorz Then
         LPaint.Shader := TSkShader.MakeGradientLinear(
            PointF(LTubeRect.Left, LTubeRect.Top), PointF(LTubeRect.Left, LTubeRect.Bottom),
            [LTopClr, LBotClr], [0.0, 1.0], TSkTileMode.Clamp)
      Else
         LPaint.Shader := TSkShader.MakeGradientLinear(
            PointF(LTubeRect.Left, LTubeRect.Top), PointF(LTubeRect.Right, LTubeRect.Top),
            [LTopClr, LBotClr], [0.0, 1.0], TSkTileMode.Clamp);
      aCanvas.DrawRoundRect(LTubeRect, LTubeW * 0.5, LTubeW * 0.5, LPaint);
      LPaint.Shader := Nil;

      { Reflexo especular fino no topo do tubo }
      LPaint.Color  := TAlphaColors.White;
      LPaint.AlphaF := 0.34;
      If LIsHorz Then
         LSpecRect := RectF(LTubeRect.Left + 1.5, LTubeRect.Top + 0.5,
                            Max(LTubeRect.Left + 2.5, LTubeRect.Right - 1.5), LTubeRect.Top + Max(1.0, LTubeW * 0.32))
      Else
         LSpecRect := RectF(LTubeRect.Left + 0.5, LTubeRect.Top + 1.5,
                            LTubeRect.Left + Max(1.0, LTubeW * 0.32), Max(LTubeRect.Top + 2.5, LTubeRect.Bottom - 1.5));
      aCanvas.DrawRoundRect(LSpecRect, 1.0, 1.0, LPaint);
      LPaint.AlphaF := 1.0;
      End;
   Exit;
   End;

LPaint             := FPaintA;
LPaint.AntiAlias   := True;
LPaint.Style       := TSkPaintStyle.Stroke;
LPaint.PathEffect  := Nil;
LPaint.StrokeWidth := FLineThickness;
LPaint.StrokeCap   := TSkStrokeCap.Round;
If FConnector = TNeoStepConnector.Dashed Then
   LPaint.PathEffect := TSkPathEffect.MakeDash([6, 4], 0);

{ 1. Trilha inativa (sempre visível) }
LPaint.Color := FInactiveColor;
aCanvas.DrawLine(aPos1.X, aPos1.Y, aPos2.X, aPos2.Y, LPaint);

{ 2. Preenchimento concluído / animado }
If aFillProgress > 0.005 Then
   Begin
   LPaint.PathEffect := Nil;
   LPaint.Color      := aCompletedColor;
   LDiff             := (aPos2 - aPos1) * EnsureRange(aFillProgress, 0.0, 1.0);
   aCanvas.DrawLine(aPos1.X, aPos1.Y, aPos1.X + LDiff.X, aPos1.Y + LDiff.Y, LPaint);
   End;
End;

Procedure TNeoStepIndicator.DrawStepIconOrBadge(Const aCanvas : ISkCanvas; Const aIndex : Integer;
   Const aPos : TPointF; Const aRadius, aCheckAnim : Single);
Var
   LItem      : TNeoStepItem;
   LPaint     : ISkPaint;
   LFillClr   : TAlphaColor;
   LStrokeClr : TAlphaColor;
   LFgClr     : TAlphaColor;
   LIsHover   : Boolean;
   LBuilder   : ISkPathBuilder;
   LPath      : ISkPath;
   LMeasure   : ISkPathMeasure;
   LIconPath  : ISkPath;
   LBounds    : TRectF;
   LScale     : Single;
   LTarget    : Single;
   LFont      : ISkFont;
   LNum       : String;
Begin
LItem    := FItems[aIndex];
LIsHover := (FHoverIndex = aIndex);
LPaint   := FPaintA;
LPaint.AntiAlias := True;

{ Halo externo no passo ativo ou hover }
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   If LItem.PropState = TNeoStepState.Active Then
      TNeoNeu.DrawInsetRect(aCanvas,
         RectF(aPos.X - (aRadius + 5.0), aPos.Y - (aRadius + 5.0),
               aPos.X + (aRadius + 5.0), aPos.Y + (aRadius + 5.0)),
         aRadius + 5.0, TNeoNeuDepth.ndDeep);
   End
Else If LItem.PropState = TNeoStepState.Active Then
   Begin
   LPaint.Style := TSkPaintStyle.Fill;
   LPaint.Color := StepWithAlpha(FActiveColor, 44);
   aCanvas.DrawCircle(aPos.X, aPos.Y, aRadius + 5.0, LPaint);
   End
Else If LIsHover Then
   Begin
   LPaint.Style := TSkPaintStyle.Fill;
   LPaint.Color := StepWithAlpha(FActiveColor, 26);
   aCanvas.DrawCircle(aPos.X, aPos.Y, aRadius + 4.0, LPaint);
   End;

{ Resolve cores por estado }
LStrokeClr := TAlphaColors.Null;
Case LItem.PropState Of
   TNeoStepState.Completed:
      Begin
      LFillClr := FCompletedColor;
      LFgClr   := FOnAccentColor;
      End;
   TNeoStepState.Active:
      Begin
      LFillClr := FActiveColor;
      LFgClr   := FOnAccentColor;
      End;
   TNeoStepState.Warning:
      Begin
      LFillClr := FWarningColor;
      LFgClr   := $FFFFFFFF;
      End;
   TNeoStepState.Error:
      Begin
      LFillClr := FErrorColor;
      LFgClr   := $FFFFFFFF;
      End;
   TNeoStepState.Disabled:
      Begin
      LFillClr   := FInactiveColor;
      LStrokeClr := FInactiveColor;
      LFgClr     := StepWithAlpha(FMutedTextColor, 140);
      End;
Else { Pending }
   Begin
   LFillClr   := FSurfaceColor;
   LStrokeClr := FInactiveColor;
   LFgClr     := FMutedTextColor;
   End;
   End;

{ Círculo base }
If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   If LItem.PropState In [TNeoStepState.Pending, TNeoStepState.Disabled] Then
      Begin
      TNeoNeu.DrawInsetRect(aCanvas,
         RectF(aPos.X - aRadius, aPos.Y - aRadius, aPos.X + aRadius, aPos.Y + aRadius),
         aRadius, TNeoNeuDepth.ndNormal);
      LFgClr := TNeoNeu.ActiveTokens.IconGradStart;
      End
   Else
      TNeoNeu.DrawRaisedRect(aCanvas,
         RectF(aPos.X - aRadius, aPos.Y - aRadius, aPos.X + aRadius, aPos.Y + aRadius),
         aRadius, TNeoNeuDepth.ndNormal, TNeoNeuSurface.nsConvex, LFillClr);
   End
Else
   Begin
   LPaint.Style := TSkPaintStyle.Fill;
   LPaint.Color := LFillClr;
   aCanvas.DrawCircle(aPos.X, aPos.Y, aRadius, LPaint);

   If LStrokeClr <> TAlphaColors.Null Then
      Begin
      LPaint.Style       := TSkPaintStyle.Stroke;
      LPaint.StrokeWidth := 2.0;
      LPaint.Color       := LStrokeClr;
      aCanvas.DrawCircle(aPos.X, aPos.Y, aRadius - 1.0, LPaint);
      End;
   End;

{ Conteúdo interno: Check / Warning / Error / Ícone / Número }
Case LItem.PropState Of
   TNeoStepState.Completed:
      Begin
      LBuilder := FPathBuilder;
      LBuilder.MoveTo(aPos.X - aRadius * 0.42, aPos.Y + aRadius * 0.02);
      LBuilder.LineTo(aPos.X - aRadius * 0.10, aPos.Y + aRadius * 0.34);
      LBuilder.LineTo(aPos.X + aRadius * 0.44, aPos.Y - aRadius * 0.34);
      LPath    := LBuilder.Detach;
      LMeasure := TSkPathMeasure.Create(LPath);

      LPaint.Style       := TSkPaintStyle.Stroke;
      LPaint.StrokeWidth := 2.6;
      LPaint.StrokeCap   := TSkStrokeCap.Round;
      LPaint.StrokeJoin  := TSkStrokeJoin.Round;
      LPaint.Color       := LFgClr;
      aCanvas.DrawPath(LMeasure.GetSegment(0, LMeasure.Length * EnsureRange(aCheckAnim, 0.0, 1.0), True), LPaint);
      End;

   TNeoStepState.Error:
      Begin
      LPaint.Style       := TSkPaintStyle.Stroke;
      LPaint.StrokeWidth := 2.4;
      LPaint.StrokeCap   := TSkStrokeCap.Round;
      LPaint.Color       := LFgClr;
      aCanvas.DrawLine(aPos.X - aRadius * 0.32, aPos.Y - aRadius * 0.32,
                       aPos.X + aRadius * 0.32, aPos.Y + aRadius * 0.32, LPaint);
      aCanvas.DrawLine(aPos.X + aRadius * 0.32, aPos.Y - aRadius * 0.32,
                       aPos.X - aRadius * 0.32, aPos.Y + aRadius * 0.32, LPaint);
      End;

   TNeoStepState.Warning:
      Begin
      LPaint.Style       := TSkPaintStyle.Stroke;
      LPaint.StrokeWidth := 2.4;
      LPaint.StrokeCap   := TSkStrokeCap.Round;
      LPaint.Color       := LFgClr;
      aCanvas.DrawLine(aPos.X, aPos.Y - aRadius * 0.38, aPos.X, aPos.Y + aRadius * 0.10, LPaint);
      LPaint.Style := TSkPaintStyle.Fill;
      aCanvas.DrawCircle(aPos.X, aPos.Y + aRadius * 0.36, 1.6, LPaint);
      End;
Else
   Begin
   LIconPath := Nil;
   If LItem.PropIconName <> '' Then
      LIconPath := TNeoIconRegistry.Instance.GetInternalPath(LItem.PropIconName);

   If LIconPath <> Nil Then
      Begin
      LBounds := LIconPath.Bounds;
      If (LBounds.Width > 0) And (LBounds.Height > 0) Then
         Begin
         LTarget := aRadius * 1.05;
         LScale  := LTarget / Max(LBounds.Width, LBounds.Height);
         aCanvas.Save;
         Try
            aCanvas.Translate(aPos.X, aPos.Y);
            aCanvas.Scale(LScale, LScale);
            aCanvas.Translate(-LBounds.CenterPoint.X, -LBounds.CenterPoint.Y);
            LPaint.Style := TSkPaintStyle.Fill;
            LPaint.Color := LFgClr;
            aCanvas.DrawPath(LIconPath, LPaint);
         Finally
            aCanvas.Restore;
            End;
         End;
      End
   Else If FShowNumbers Then
      Begin
      LNum  := IntToStr(aIndex + 1);
      LFont := MakeFont(EnsureRange(aRadius * 0.82, 10, 16), True);
      LPaint.Style := TSkPaintStyle.Fill;
      LPaint.Color := LFgClr;
      aCanvas.DrawSimpleText(LNum, aPos.X - LFont.MeasureText(LNum) * 0.5, aPos.Y + LFont.Size * 0.36, LFont, LPaint);
      End;
   End;
   End;
End;

{ Renderização por Variante }

Procedure TNeoStepIndicator.PaintMidground(Const aCanvas : ISkCanvas);
Begin
Inherited PaintMidground(aCanvas);
If (FItems.Count = 0) Or (PropWidth <= 4) Or (PropHeight <= 4) Then Exit;

Case FVariant Of
   TNeoStepVariant.Dots:      PaintDots(aCanvas);
   TNeoStepVariant.Segmented: PaintSegmented(aCanvas);
   TNeoStepVariant.Pills:     PaintPills(aCanvas);
Else
   If FOrientation = TNeoStepOrientation.Vertical Then
      PaintVerticalCircles(aCanvas)
   Else
      PaintHorizontalCircles(aCanvas);
   End;
End;

Procedure TNeoStepIndicator.PaintHorizontalCircles(Const aCanvas : ISkCanvas);
Var
   Li           : Integer;
   LN           : Integer;
   LSlotW       : Single;
   LRadius      : Single;
   LCircleY     : Single;
   LPos1, LPos2 : TPointF;
   LFillProg    : Single;
   LCheckAnim   : Single;
   LTitleFont   : ISkFont;
   LSubFont     : ISkFont;
   LTxtPaint    : ISkPaint;
   LBarPaint    : ISkPaint;
   LItem        : TNeoStepItem;
   LSub         : String;
   LBarRect     : TRectF;
   LConnClr     : TAlphaColor;
Begin
LN       := FItems.Count;
LSlotW   := PropWidth / LN;
LRadius  := FStepSize * 0.5;

{ Posicionamento vertical inteligente — zero clipping! }
If FLabelPos = TNeoStepLabelPos.None Then
   LCircleY := PropHeight * 0.5
Else If FLabelPos = TNeoStepLabelPos.Right Then
   LCircleY := PropHeight * 0.5
Else
   LCircleY := Max(LRadius + 6, Min(PropHeight * 0.34, LRadius + 10));

{ 1. Linhas conectoras }
For Li := 0 To LN - 2 Do
   Begin
   LPos1 := PointF(Li * LSlotW + LSlotW * 0.5 + LRadius + 4, LCircleY);
   LPos2 := PointF((Li + 1) * LSlotW + LSlotW * 0.5 - LRadius - 4, LCircleY);
   If LPos2.X <= LPos1.X Then Continue;

   If FAllCompleted Or (Li < FCurrentIndex - 1) Then
      LFillProg := 1.0
   Else If (Li = FCurrentIndex - 1) Then
      Begin
      If FAnimLineFromIdx = Li Then LFillProg := FLineProgress Else LFillProg := 1.0;
      End
   Else If (Li = FCurrentIndex) And (FItems[Li].PropProgress > 0) Then
      LFillProg := FItems[Li].PropProgress
   Else
      LFillProg := 0.0;

   If FItems[Li].PropState = TNeoStepState.Error Then
      LConnClr := FErrorColor
   Else If FItems[Li].PropState = TNeoStepState.Warning Then
      LConnClr := FWarningColor
   Else
      LConnClr := FCompletedColor;

   DrawConnector(aCanvas, LPos1, LPos2, LFillProg, LConnClr);
   End;

{ 2. Círculos + Rótulos }
LTitleFont := MakeFont(12, True);
LSubFont   := MakeFont(10.5, False);
LTxtPaint  := FPaintB;
LTxtPaint.AntiAlias := True;
LTxtPaint.Style     := TSkPaintStyle.Fill;

For Li := 0 To LN - 1 Do
   Begin
   LItem := FItems[Li];
   LPos1 := PointF(Li * LSlotW + LSlotW * 0.5, LCircleY);
   LItem.PropHitRect := RectF(Li * LSlotW, 0, (Li + 1) * LSlotW, PropHeight);

   If Li = FAnimCheckIdx Then
      LCheckAnim := FCheckProgress
   Else
      LCheckAnim := 1.0;

   DrawStepIconOrBadge(aCanvas, Li, LPos1, LRadius, LCheckAnim);

   If FLabelPos <> TNeoStepLabelPos.None Then
      Begin
      If LItem.PropState = TNeoStepState.Error Then
         LTxtPaint.Color := FErrorColor
      Else If LItem.PropState = TNeoStepState.Warning Then
         LTxtPaint.Color := FWarningColor
      Else If LItem.PropState In [TNeoStepState.Active, TNeoStepState.Completed] Then
         LTxtPaint.Color := FTextColor
      Else
         LTxtPaint.Color := FMutedTextColor;

      DrawTextEllipsis(aCanvas, LItem.PropText, LPos1.X, LCircleY + LRadius + 17,
         Max(24, LSlotW - 8), LTitleFont, LTxtPaint, True);

      LSub := LItem.PropStatusText;
      If LSub = '' Then LSub := LItem.PropSubtitle;
      If (LSub = '') And LItem.PropOptional Then LSub := 'Opcional';

      If (LSub <> '') And (LCircleY + LRadius + 32 <= PropHeight) Then
         Begin
         If LItem.PropState = TNeoStepState.Error Then
            LTxtPaint.Color := FErrorColor
         Else If LItem.PropState = TNeoStepState.Warning Then
            LTxtPaint.Color := FWarningColor
         Else
            LTxtPaint.Color := FMutedTextColor;
         DrawTextEllipsis(aCanvas, LSub, LPos1.X, LCircleY + LRadius + 31,
            Max(24, LSlotW - 8), LSubFont, LTxtPaint, True);
         End;

      { Barra inferior opcional (retrocompatibilidade ShowStatusBars) }
      If FShowStatusBars And (LCircleY + LRadius + 40 <= PropHeight) Then
         Begin
         LBarPaint := FPaintC;
         LBarPaint.AntiAlias := True;
         LBarPaint.Style     := TSkPaintStyle.Fill;
         LBarRect := RectF(LPos1.X - 18, LCircleY + LRadius + 35, LPos1.X + 18, LCircleY + LRadius + 39);
         LBarPaint.Color := FInactiveColor;
         aCanvas.DrawRoundRect(LBarRect, 2, 2, LBarPaint);
         If LItem.PropState = TNeoStepState.Completed Then
            Begin
            LBarPaint.Color := FCompletedColor;
            aCanvas.DrawRoundRect(LBarRect, 2, 2, LBarPaint);
            End
         Else If LItem.PropState = TNeoStepState.Active Then
            Begin
            LBarPaint.Color := FActiveColor;
            LBarRect.Right  := LBarRect.Left + LBarRect.Width * Max(0.35, LItem.PropProgress);
            aCanvas.DrawRoundRect(LBarRect, 2, 2, LBarPaint);
            End;
         End;
      End;
   End;
End;

Procedure TNeoStepIndicator.PaintVerticalCircles(Const aCanvas : ISkCanvas);
Var
   Li           : Integer;
   LN           : Integer;
   LRowH        : Single;
   LRadius      : Single;
   LCircleX     : Single;
   LPos1, LPos2 : TPointF;
   LFillProg    : Single;
   LCheckAnim   : Single;
   LTitleFont   : ISkFont;
   LSubFont     : ISkFont;
   LTxtPaint    : ISkPaint;
   LItem        : TNeoStepItem;
   LSub         : String;
   LTextX       : Single;
   LMaxTextW    : Single;
   LConnClr     : TAlphaColor;
Begin
LN       := FItems.Count;
LRowH    := PropHeight / LN;
LRadius  := Min(FStepSize * 0.5, Max(10, LRowH * 0.34));
LCircleX := LRadius + 10;
LTextX   := LCircleX + LRadius + 14;
LMaxTextW := Max(20, PropWidth - LTextX - 8);

{ 1. Conectores verticais }
For Li := 0 To LN - 2 Do
   Begin
   LPos1 := PointF(LCircleX, Li * LRowH + LRowH * 0.5 + LRadius + 4);
   LPos2 := PointF(LCircleX, (Li + 1) * LRowH + LRowH * 0.5 - LRadius - 4);
   If LPos2.Y <= LPos1.Y Then Continue;

   If FAllCompleted Or (Li < FCurrentIndex - 1) Then
      LFillProg := 1.0
   Else If (Li = FCurrentIndex - 1) Then
      Begin
      If FAnimLineFromIdx = Li Then LFillProg := FLineProgress Else LFillProg := 1.0;
      End
   Else If (Li = FCurrentIndex) And (FItems[Li].PropProgress > 0) Then
      LFillProg := FItems[Li].PropProgress
   Else
      LFillProg := 0.0;

   If FItems[Li].PropState = TNeoStepState.Error Then
      LConnClr := FErrorColor
   Else If FItems[Li].PropState = TNeoStepState.Warning Then
      LConnClr := FWarningColor
   Else
      LConnClr := FCompletedColor;

   DrawConnector(aCanvas, LPos1, LPos2, LFillProg, LConnClr);
   End;

{ 2. Círculos + Título & Subtítulo à direita }
LTitleFont := MakeFont(13, True);
LSubFont   := MakeFont(11.5, False);
LTxtPaint  := FPaintB;
LTxtPaint.AntiAlias := True;
LTxtPaint.Style     := TSkPaintStyle.Fill;

For Li := 0 To LN - 1 Do
   Begin
   LItem := FItems[Li];
   LPos1 := PointF(LCircleX, Li * LRowH + LRowH * 0.5);
   LItem.PropHitRect := RectF(0, Li * LRowH, PropWidth, (Li + 1) * LRowH);

   If Li = FAnimCheckIdx Then LCheckAnim := FCheckProgress Else LCheckAnim := 1.0;
   DrawStepIconOrBadge(aCanvas, Li, LPos1, LRadius, LCheckAnim);

   If FLabelPos <> TNeoStepLabelPos.None Then
      Begin
      LSub := LItem.PropStatusText;
      If LSub = '' Then LSub := LItem.PropSubtitle;
      If (LSub = '') And LItem.PropOptional Then LSub := 'Opcional';

      If LItem.PropState = TNeoStepState.Error Then
         LTxtPaint.Color := FErrorColor
      Else If LItem.PropState = TNeoStepState.Warning Then
         LTxtPaint.Color := FWarningColor
      Else If LItem.PropState In [TNeoStepState.Active, TNeoStepState.Completed] Then
         LTxtPaint.Color := FTextColor
      Else
         LTxtPaint.Color := FMutedTextColor;

      If LSub <> '' Then
         Begin
         DrawTextEllipsis(aCanvas, LItem.PropText, LTextX, LPos1.Y - 2, LMaxTextW, LTitleFont, LTxtPaint, False);
         If LItem.PropState = TNeoStepState.Error Then
            LTxtPaint.Color := FErrorColor
         Else If LItem.PropState = TNeoStepState.Warning Then
            LTxtPaint.Color := FWarningColor
         Else
            LTxtPaint.Color := FMutedTextColor;
         DrawTextEllipsis(aCanvas, LSub, LTextX, LPos1.Y + 14, LMaxTextW, LSubFont, LTxtPaint, False);
         End
      Else
         DrawTextEllipsis(aCanvas, LItem.PropText, LTextX, LPos1.Y + 4, LMaxTextW, LTitleFont, LTxtPaint, False);
      End;
   End;
End;

Procedure TNeoStepIndicator.PaintDots(Const aCanvas : ISkCanvas);
Var
   Li       : Integer;
   LN       : Integer;
   LDotH    : Single;
   LGap     : Single;
   LTotal   : Single;
   LX, LY   : Single;
   LW, LH   : Single;
   LRect    : TRectF;
   LTrayR   : TRectF;
   LSpecR   : TRectF;
   LPaint   : ISkPaint;
   LItem    : TNeoStepItem;
   LIsNeu   : Boolean;
   LTrayH   : Single;
   LPad     : Single;
   LTopClr  : TAlphaColor;
   LBotClr  : TAlphaColor;
   LFillClr : TAlphaColor;
Begin
LN     := FItems.Count;
LIsNeu := (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism);
LDotH  := 10;
If LIsNeu Then
   LGap := 10
Else
   LGap := 8;
LTrayH := 24;
LPad   := 9;

LPaint           := FPaintA;
LPaint.AntiAlias := True;
LPaint.Style     := TSkPaintStyle.Fill;

If FOrientation = TNeoStepOrientation.Vertical Then
   Begin
   LTotal := (LN - 1) * (LDotH + LGap) + (LDotH * 2.6);
   LX     := (PropWidth - LDotH) * 0.5;
   LY     := (PropHeight - LTotal) * 0.5;

   If LIsNeu Then
      Begin
      LTrayR := RectF((PropWidth - LTrayH) * 0.5, LY - LPad,
                      (PropWidth + LTrayH) * 0.5, LY + LTotal + LPad);
      TNeoNeu.DrawInsetRect(aCanvas, LTrayR, LTrayH * 0.5, TNeoNeuDepth.ndDeep);
      End;

   For Li := 0 To LN - 1 Do
      Begin
      LItem := FItems[Li];
      If LItem.PropState = TNeoStepState.Active Then
         Begin
         LH       := LDotH * 2.6;
         LFillClr := FActiveColor;
         End
      Else
         Begin
         LH := LDotH;
         Case LItem.PropState Of
            TNeoStepState.Completed: LFillClr := FCompletedColor;
            TNeoStepState.Warning:   LFillClr := FWarningColor;
            TNeoStepState.Error:     LFillClr := FErrorColor;
         Else
            LFillClr := FInactiveColor;
            End;
         End;
      LRect := RectF(LX, LY, LX + LDotH, LY + LH);
      LItem.PropHitRect := RectF(0, LY - 4, PropWidth, LY + LH + 4);
      If LIsNeu Then
         Begin
         If LItem.PropState = TNeoStepState.Active Then
            Begin
            LPaint.Reset;
            LPaint.AntiAlias := True;
            LPaint.Style     := TSkPaintStyle.Fill;
            LPaint.Color     := TNeoNeu.ActiveTokens.DarkShadow;
            LPaint.AlphaF    := 0.45;
            aCanvas.Save;
            Try
               aCanvas.Translate(0.8, 1.0);
               aCanvas.DrawRoundRect(LRect, LDotH * 0.5, LDotH * 0.5, LPaint);
            Finally
               aCanvas.Restore;
               End;
            LTopClr := TNeoColors.Blend(TAlphaColors.White, LFillClr, 0.28);
            LBotClr := TNeoColors.Blend(TAlphaColors.Black, LFillClr, 0.14);
            LPaint.AlphaF := 1.0;
            LPaint.Shader := TSkShader.MakeGradientLinear(
               PointF(LRect.Left, LRect.Top), PointF(LRect.Right, LRect.Top),
               [LTopClr, LBotClr], [0.0, 1.0], TSkTileMode.Clamp);
            aCanvas.DrawRoundRect(LRect, LDotH * 0.5, LDotH * 0.5, LPaint);
            LPaint.Shader := Nil;
            LPaint.Color  := TAlphaColors.White;
            LPaint.AlphaF := 0.34;
            LSpecR := RectF(LRect.Left + 1.2, LRect.Top + 2.5,
                            LRect.Left + 3.2, LRect.Bottom - 2.5);
            aCanvas.DrawRoundRect(LSpecR, 1.0, 1.0, LPaint);
            LPaint.AlphaF := 1.0;
            End
         Else If LItem.PropState In [TNeoStepState.Pending, TNeoStepState.Disabled] Then
            TNeoNeu.DrawGrooveBead(aCanvas, LRect.CenterPoint, 4.4)
         Else
            TNeoNeu.DrawGrooveBead(aCanvas, LRect.CenterPoint, 4.8, LFillClr);
         End
      Else
         Begin
         LPaint.Color := LFillClr;
         aCanvas.DrawRoundRect(LRect, LDotH * 0.5, LDotH * 0.5, LPaint);
         End;
      LY := LY + LH + LGap;
      End;
   End
Else
   Begin
   LTotal := (LN - 1) * (LDotH + LGap) + (LDotH * 2.6);
   LX     := (PropWidth - LTotal) * 0.5;
   LY     := (PropHeight - LDotH) * 0.5;

   If LIsNeu Then
      Begin
      LTrayR := RectF(LX - LPad, (PropHeight - LTrayH) * 0.5,
                      LX + LTotal + LPad, (PropHeight + LTrayH) * 0.5);
      TNeoNeu.DrawInsetRect(aCanvas, LTrayR, LTrayH * 0.5, TNeoNeuDepth.ndDeep);
      End;

   For Li := 0 To LN - 1 Do
      Begin
      LItem := FItems[Li];
      If LItem.PropState = TNeoStepState.Active Then
         Begin
         LW       := LDotH * 2.6;
         LFillClr := FActiveColor;
         End
      Else
         Begin
         LW := LDotH;
         Case LItem.PropState Of
            TNeoStepState.Completed: LFillClr := FCompletedColor;
            TNeoStepState.Warning:   LFillClr := FWarningColor;
            TNeoStepState.Error:     LFillClr := FErrorColor;
         Else
            LFillClr := FInactiveColor;
            End;
         End;
      LRect := RectF(LX, LY, LX + LW, LY + LDotH);
      LItem.PropHitRect := RectF(LX - 4, 0, LX + LW + 4, PropHeight);
      If LIsNeu Then
         Begin
         If LItem.PropState = TNeoStepState.Active Then
            Begin
            LPaint.Reset;
            LPaint.AntiAlias := True;
            LPaint.Style     := TSkPaintStyle.Fill;
            LPaint.Color     := TNeoNeu.ActiveTokens.DarkShadow;
            LPaint.AlphaF    := 0.45;
            aCanvas.Save;
            Try
               aCanvas.Translate(0.8, 1.2);
               aCanvas.DrawRoundRect(LRect, LDotH * 0.5, LDotH * 0.5, LPaint);
            Finally
               aCanvas.Restore;
               End;
            LTopClr := TNeoColors.Blend(TAlphaColors.White, LFillClr, 0.28);
            LBotClr := TNeoColors.Blend(TAlphaColors.Black, LFillClr, 0.14);
            LPaint.AlphaF := 1.0;
            LPaint.Shader := TSkShader.MakeGradientLinear(
               PointF(LRect.Left, LRect.Top), PointF(LRect.Left, LRect.Bottom),
               [LTopClr, LBotClr], [0.0, 1.0], TSkTileMode.Clamp);
            aCanvas.DrawRoundRect(LRect, LDotH * 0.5, LDotH * 0.5, LPaint);
            LPaint.Shader := Nil;
            LPaint.Color  := TAlphaColors.White;
            LPaint.AlphaF := 0.34;
            LSpecR := RectF(LRect.Left + 2.5, LRect.Top + 1.2,
                            LRect.Right - 2.5, LRect.Top + 3.2);
            aCanvas.DrawRoundRect(LSpecR, 1.0, 1.0, LPaint);
            LPaint.AlphaF := 1.0;
            End
         Else If LItem.PropState In [TNeoStepState.Pending, TNeoStepState.Disabled] Then
            TNeoNeu.DrawGrooveBead(aCanvas, LRect.CenterPoint, 4.4)
         Else
            TNeoNeu.DrawGrooveBead(aCanvas, LRect.CenterPoint, 4.8, LFillClr);
         End
      Else
         Begin
         LPaint.Color := LFillClr;
         aCanvas.DrawRoundRect(LRect, LDotH * 0.5, LDotH * 0.5, LPaint);
         End;
      LX := LX + LW + LGap;
      End;
   End;
End;

Procedure TNeoStepIndicator.PaintSegmented(Const aCanvas : ISkCanvas);
Var
   Li       : Integer;
   LN       : Integer;
   LGap     : Single;
   LSegW    : Single;
   LSegH    : Single;
   LBarH    : Single;
   LBarY    : Single;
   LBarX    : Single;
   LX, LY   : Single;
   LRect    : TRectF;
   LFillR   : TRectF;
   LPaint   : ISkPaint;
   LFont    : ISkFont;
   LTxtP    : ISkPaint;
   LItem    : TNeoStepItem;
   LProg    : Single;
   LPadX    : Single;
   LTubeW   : Single;
   LTubeR   : TRectF;
   LSpecR   : TRectF;
   LFillClr : TAlphaColor;
   LTopClr  : TAlphaColor;
   LBotClr  : TAlphaColor;
Begin
LN    := FItems.Count;
LGap  := 8;
LPadX := 12;
LBarH := 12;

LPaint           := FPaintA;
LPaint.AntiAlias := True;
LPaint.Style     := TSkPaintStyle.Fill;

LFont := MakeFont(11, False);
LTxtP := FPaintB;
LTxtP.AntiAlias := True;
LTxtP.Style     := TSkPaintStyle.Fill;

If FOrientation = TNeoStepOrientation.Vertical Then
   Begin
   LSegH := Max(18, (PropHeight - 12 - (LN - 1) * LGap) / LN);
   If FLabelPos = TNeoStepLabelPos.None Then
      LBarX := (PropWidth - LBarH) * 0.5
   Else
      LBarX := 10;

   For Li := 0 To LN - 1 Do
      Begin
      LItem := FItems[Li];
      LY    := 6 + Li * (LSegH + LGap);
      LRect := RectF(LBarX, LY, LBarX + LBarH, LY + LSegH);
      LItem.PropHitRect := RectF(0, LY, PropWidth, LY + LSegH);

      If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
         TNeoNeu.DrawInsetRect(aCanvas, LRect, LBarH * 0.5, TNeoNeuDepth.ndDeep)
      Else
         Begin
         LPaint.Color := FInactiveColor;
         aCanvas.DrawRoundRect(LRect, LBarH * 0.5, LBarH * 0.5, LPaint);
         End;

      LProg := 0;
      Case LItem.PropState Of
         TNeoStepState.Completed:
            Begin
            LProg        := 1.0;
            LPaint.Color := FCompletedColor;
            End;
         TNeoStepState.Active:
            Begin
            If LItem.PropProgress > 0 Then LProg := LItem.PropProgress Else LProg := 1.0;
            LPaint.Color := FActiveColor;
            End;
         TNeoStepState.Warning:
            Begin
            LProg        := 1.0;
            LPaint.Color := FWarningColor;
            End;
         TNeoStepState.Error:
            Begin
            LProg        := 1.0;
            LPaint.Color := FErrorColor;
            End;
         End;

      If LProg > 0.01 Then
         Begin
         If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
            Begin
            LFillClr := LPaint.Color;
            LTubeW   := Max(4.0, LBarH * 0.46);
            LTubeR   := RectF(LRect.CenterPoint.X - LTubeW * 0.5, LRect.Top + 2.0,
                              LRect.CenterPoint.X + LTubeW * 0.5,
                              LRect.Top + 2.0 + Max(LTubeW, (LRect.Height - 4.0) * LProg));
            LPaint.Reset;
            LPaint.AntiAlias := True;
            LPaint.Style     := TSkPaintStyle.Fill;
            LPaint.Color     := TNeoNeu.ActiveTokens.DarkShadow;
            LPaint.AlphaF    := 0.45;
            aCanvas.Save;
            Try
               aCanvas.Translate(0.7, 1.0);
               aCanvas.DrawRoundRect(LTubeR, LTubeW * 0.5, LTubeW * 0.5, LPaint);
            Finally
               aCanvas.Restore;
               End;
            LTopClr := TNeoColors.Blend(TAlphaColors.White, LFillClr, 0.28);
            LBotClr := TNeoColors.Blend(TAlphaColors.Black, LFillClr, 0.14);
            LPaint.AlphaF := 1.0;
            LPaint.Shader := TSkShader.MakeGradientLinear(
               PointF(LTubeR.Left, LTubeR.Top), PointF(LTubeR.Right, LTubeR.Top),
               [LTopClr, LBotClr], [0.0, 1.0], TSkTileMode.Clamp);
            aCanvas.DrawRoundRect(LTubeR, LTubeW * 0.5, LTubeW * 0.5, LPaint);
            LPaint.Shader := Nil;
            LPaint.Color  := TAlphaColors.White;
            LPaint.AlphaF := 0.34;
            LSpecR := RectF(LTubeR.Left + 0.6, LTubeR.Top + 1.5,
                            LTubeR.Left + Max(1.0, LTubeW * 0.32), Max(LTubeR.Top + 2.5, LTubeR.Bottom - 1.5));
            aCanvas.DrawRoundRect(LSpecR, 1.0, 1.0, LPaint);
            LPaint.AlphaF := 1.0;
            End
         Else
            Begin
            LFillR := RectF(LRect.Left, LRect.Top, LRect.Right, LRect.Top + LRect.Height * LProg);
            aCanvas.DrawRoundRect(LFillR, LBarH * 0.5, LBarH * 0.5, LPaint);
            End;
         End;

      If (FLabelPos <> TNeoStepLabelPos.None) And (LBarX + LBarH + 14 < PropWidth) Then
         Begin
         If LItem.PropState In [TNeoStepState.Active, TNeoStepState.Completed] Then
            LTxtP.Color := FTextColor
         Else
            LTxtP.Color := FMutedTextColor;
         DrawTextEllipsis(aCanvas, LItem.PropText, LBarX + LBarH + 10, LY + LSegH * 0.5 + 4,
            Max(16, PropWidth - (LBarX + LBarH + 16)), LFont, LTxtP, False);
         End;
      End;
   End
Else
   Begin
   LSegW := Max(10, (PropWidth - (LPadX * 2) - (LN - 1) * LGap) / LN);
   If FLabelPos = TNeoStepLabelPos.None Then
      LBarY := (PropHeight - LBarH) * 0.5
   Else
      LBarY := Max(14, (PropHeight - (LBarH + 20)) * 0.5);

   For Li := 0 To LN - 1 Do
      Begin
      LItem := FItems[Li];
      LX    := LPadX + Li * (LSegW + LGap);
      LRect := RectF(LX, LBarY, LX + LSegW, LBarY + LBarH);
      LItem.PropHitRect := RectF(LX, 0, LX + LSegW, PropHeight);

      If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
         TNeoNeu.DrawInsetRect(aCanvas, LRect, LBarH * 0.5, TNeoNeuDepth.ndDeep)
      Else
         Begin
         LPaint.Color := FInactiveColor;
         aCanvas.DrawRoundRect(LRect, LBarH * 0.5, LBarH * 0.5, LPaint);
         End;

      LProg := 0;
      Case LItem.PropState Of
         TNeoStepState.Completed:
            Begin
            LProg        := 1.0;
            LPaint.Color := FCompletedColor;
            End;
         TNeoStepState.Active:
            Begin
            If LItem.PropProgress > 0 Then LProg := LItem.PropProgress Else LProg := 1.0;
            LPaint.Color := FActiveColor;
            End;
         TNeoStepState.Warning:
            Begin
            LProg        := 1.0;
            LPaint.Color := FWarningColor;
            End;
         TNeoStepState.Error:
            Begin
            LProg        := 1.0;
            LPaint.Color := FErrorColor;
            End;
         End;

      If LProg > 0.01 Then
         Begin
         If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
            Begin
            LFillClr := LPaint.Color;
            LTubeW   := Max(4.0, LBarH * 0.46);
            LTubeR   := RectF(LRect.Left + 2.0, LRect.CenterPoint.Y - LTubeW * 0.5,
                              LRect.Left + 2.0 + Max(LTubeW, (LRect.Width - 4.0) * LProg),
                              LRect.CenterPoint.Y + LTubeW * 0.5);
            LPaint.Reset;
            LPaint.AntiAlias := True;
            LPaint.Style     := TSkPaintStyle.Fill;
            LPaint.Color     := TNeoNeu.ActiveTokens.DarkShadow;
            LPaint.AlphaF    := 0.45;
            aCanvas.Save;
            Try
               aCanvas.Translate(0.7, 1.0);
               aCanvas.DrawRoundRect(LTubeR, LTubeW * 0.5, LTubeW * 0.5, LPaint);
            Finally
               aCanvas.Restore;
               End;
            LTopClr := TNeoColors.Blend(TAlphaColors.White, LFillClr, 0.28);
            LBotClr := TNeoColors.Blend(TAlphaColors.Black, LFillClr, 0.14);
            LPaint.AlphaF := 1.0;
            LPaint.Shader := TSkShader.MakeGradientLinear(
               PointF(LTubeR.Left, LTubeR.Top), PointF(LTubeR.Left, LTubeR.Bottom),
               [LTopClr, LBotClr], [0.0, 1.0], TSkTileMode.Clamp);
            aCanvas.DrawRoundRect(LTubeR, LTubeW * 0.5, LTubeW * 0.5, LPaint);
            LPaint.Shader := Nil;
            LPaint.Color  := TAlphaColors.White;
            LPaint.AlphaF := 0.34;
            LSpecR := RectF(LTubeR.Left + 1.5, LTubeR.Top + 0.6,
                            Max(LTubeR.Left + 2.5, LTubeR.Right - 1.5), LTubeR.Top + Max(1.0, LTubeW * 0.32));
            aCanvas.DrawRoundRect(LSpecR, 1.0, 1.0, LPaint);
            LPaint.AlphaF := 1.0;
            End
         Else
            Begin
            LFillR := RectF(LRect.Left, LRect.Top, LRect.Left + LRect.Width * LProg, LRect.Bottom);
            aCanvas.DrawRoundRect(LFillR, LBarH * 0.5, LBarH * 0.5, LPaint);
            End;
         End;

      If (FLabelPos <> TNeoStepLabelPos.None) And (LBarY + LBarH + 16 <= PropHeight) Then
         Begin
         If LItem.PropState In [TNeoStepState.Active, TNeoStepState.Completed] Then
            LTxtP.Color := FTextColor
         Else
            LTxtP.Color := FMutedTextColor;
         DrawTextEllipsis(aCanvas, LItem.PropText, LX + LSegW * 0.5, LBarY + LBarH + 17,
            Max(16, LSegW - 4), LFont, LTxtP, True);
         End;
      End;
   End;
End;

Procedure TNeoStepIndicator.PaintPills(Const aCanvas : ISkCanvas);
Var
   Li      : Integer;
   LN      : Integer;
   LGap    : Single;
   LPillW  : Single;
   LPillH  : Single;
   LX, LY  : Single;
   LStartY : Single;
   LTotalH : Single;
   LRect   : TRectF;
   LBgP    : ISkPaint;
   LBdP    : ISkPaint;
   LTxtP   : ISkPaint;
   LFont   : ISkFont;
   LItem   : TNeoStepItem;
   LBadgeR : Single;
   LCap    : String;
   LChkP   : ISkPaint;
   LChkBld : ISkPathBuilder;
   LChkSz  : Single;
   LTextW  : Single;
   LGrpX   : Single;
   LCy     : Single;
   LPadX   : Single;
Begin
LN    := FItems.Count;
LGap  := 8;
LPadX := 12;

If FOrientation = TNeoStepOrientation.Vertical Then
   Begin
   LPillW  := Max(48, PropWidth - (LPadX * 2));
   LPillH  := Min(38, Max(26, (PropHeight - 12 - (LN - 1) * LGap) / LN));
   LTotalH := LN * LPillH + (LN - 1) * LGap;
   LStartY := Max(6, (PropHeight - LTotalH) * 0.5);
   LX      := (PropWidth - LPillW) * 0.5;
   End
Else
   Begin
   LPillW  := Max(40, (PropWidth - (LPadX * 2) - (LN - 1) * LGap) / LN);
   LPillH  := Min(38, PropHeight - 8);
   LStartY := (PropHeight - LPillH) * 0.5;
   LX      := LPadX;
   End;
LBadgeR := LPillH * 0.32;

LBgP           := FPaintA;
LBgP.AntiAlias := True;
LBgP.Style     := TSkPaintStyle.Fill;

LBdP             := FPaintB;
LBdP.AntiAlias   := True;
LBdP.Style       := TSkPaintStyle.Stroke;
LBdP.StrokeWidth := 1.2;

LTxtP           := FPaintC;
LTxtP.AntiAlias := True;
LTxtP.Style     := TSkPaintStyle.Fill;
LFont           := MakeFont(12, True);

For Li := 0 To LN - 1 Do
   Begin
   LItem := FItems[Li];
   If FOrientation = TNeoStepOrientation.Vertical Then
      Begin
      LY    := LStartY + Li * (LPillH + LGap);
      LRect := RectF(LX, LY, LX + LPillW, LY + LPillH);
      End
   Else
      Begin
      LX    := LPadX + Li * (LPillW + LGap);
      LRect := RectF(LX, LStartY, LX + LPillW, LStartY + LPillH);
      End;
   LItem.PropHitRect := LRect;

   Case LItem.PropState Of
      TNeoStepState.Active:
         Begin
         LBgP.Color  := FActiveColor;
         LBdP.Color  := FActiveColor;
         LTxtP.Color := FOnAccentColor;
         End;
      TNeoStepState.Completed:
         Begin
         LBgP.Color  := StepWithAlpha(FCompletedColor, 26);
         LBdP.Color  := StepWithAlpha(FCompletedColor, 90);
         LTxtP.Color := FCompletedColor;
         End;
      TNeoStepState.Warning:
         Begin
         LBgP.Color  := StepWithAlpha(FWarningColor, 28);
         LBdP.Color  := FWarningColor;
         LTxtP.Color := FWarningColor;
         End;
      TNeoStepState.Error:
         Begin
         LBgP.Color  := StepWithAlpha(FErrorColor, 28);
         LBdP.Color  := FErrorColor;
         LTxtP.Color := FErrorColor;
         End;
   Else
      Begin
      LBgP.Color  := FSurfaceColor;
      LBdP.Color  := FInactiveColor;
      LTxtP.Color := FMutedTextColor;
      End;
      End;

   If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
      Begin
      Case LItem.PropState Of
         TNeoStepState.Active:
            TNeoNeu.DrawInsetRect(aCanvas, LRect, LPillH * 0.5, TNeoNeuDepth.ndNormal, FActiveColor, 0.92);
         TNeoStepState.Completed, TNeoStepState.Warning, TNeoStepState.Error:
            TNeoNeu.DrawRaisedRect(aCanvas, LRect, LPillH * 0.5, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsConvex);
      Else
         TNeoNeu.DrawRaisedRect(aCanvas, LRect, LPillH * 0.5, TNeoNeuDepth.ndSubtle);
         End;
      End
   Else
      Begin
      aCanvas.DrawRoundRect(LRect, LPillH * 0.5, LPillH * 0.5, LBgP);
      aCanvas.DrawRoundRect(LRect, LPillH * 0.5, LPillH * 0.5, LBdP);
      End;

   If LItem.PropState = TNeoStepState.Completed Then
      Begin
      LCap   := LItem.PropText;
      LChkSz := 10.0;
      LTextW := Min(Max(20, LPillW - LBadgeR - LChkSz - 6), LFont.MeasureText(LCap));
      LGrpX  := LRect.Left + (LRect.Width - (LChkSz + 5 + LTextW)) * 0.5;
      LCy    := LRect.Top + LPillH * 0.5;

      LChkP             := FPaintD;
      LChkP.AntiAlias   := True;
      LChkP.Style       := TSkPaintStyle.Stroke;
      LChkP.StrokeWidth := 1.8;
      LChkP.StrokeCap   := TSkStrokeCap.Round;
      LChkP.StrokeJoin  := TSkStrokeJoin.Round;
      LChkP.Color       := LTxtP.Color;

      LChkBld := FPathBuilder;
      LChkBld.MoveTo(LGrpX, LCy + 0.5);
      LChkBld.LineTo(LGrpX + LChkSz * 0.36, LCy + LChkSz * 0.36);
      LChkBld.LineTo(LGrpX + LChkSz, LCy - LChkSz * 0.34);
      aCanvas.DrawPath(LChkBld.Detach, LChkP);

      DrawTextEllipsis(aCanvas, LCap, LGrpX + LChkSz + 5, LCy + 4,
         Max(20, LRect.Right - (LGrpX + LChkSz + 9)), LFont, LTxtP, False);
      End
   Else
      Begin
      If FShowNumbers Then
         LCap := IntToStr(Li + 1) + '. ' + LItem.PropText
      Else
         LCap := LItem.PropText;
      DrawTextEllipsis(aCanvas, LCap, LRect.Left + LRect.Width * 0.5, LRect.Top + LPillH * 0.5 + 4,
         Max(20, LPillW - LBadgeR), LFont, LTxtP, True);
      End;
   End;
End;

End.
