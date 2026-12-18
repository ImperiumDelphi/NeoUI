{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.Base — Base 100% Skia GPU Nativo para todos os gráficos NeoUI 2.0.
  Recursos: Título/Subtítulo, Legenda interativa com quebra de linha, Tooltip M3
  flutuante adaptativo, Animação 60fps EaseOutCubic, Tema Light/Dark automático
  (NeoTheme + TNeoColorsList) e Mini-DSLs fluentes zero-alocação.
*******************************************************************************}
Unit NeoUI.Chart.Base;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Diagnostics,
   System.Generics.Collections,
   System.Skia,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.I18n,
   NeoUI.CoreControl,
   NeoUI.Card,
   NeoUI.Theme,
   NeoUI.Chart.Types,
   NeoUI.Chart.Engine;

Type
   TNeoChartBase = Class;

   { Mini-DSL: Posição da Legenda (zero heap allocation, preserva tipo T) }
   TNeoChartLegendPicker<T : TNeoChartBase> = Record
   Private
      FOwner : T;
   Public
      Class Function Make(aOwner : T) : TNeoChartLegendPicker<T>; Static;
      Function None   : T;
      Function Top    : T;
      Function Bottom : T;
      Function Left   : T;
      Function Right  : T;
   End;

   { Mini-DSL: Modo de Tooltip }
   TNeoChartTooltipPicker<T : TNeoChartBase> = Record
   Private
      FOwner : T;
   Public
      Class Function Make(aOwner : T) : TNeoChartTooltipPicker<T>; Static;
      Function None      : T;
      Function Point     : T;
      Function Crosshair : T;
   End;

   { Mini-DSL: Formatação de Valores }
   TNeoChartFormatPicker<T : TNeoChartBase> = Record
   Private
      FOwner : T;
   Public
      Class Function Make(aOwner : T) : TNeoChartFormatPicker<T>; Static;
      Function Auto     : T;
      Function Number   : T;
      Function Currency : T;
      Function Percent  : T;
      Function Compact  : T;
   End;

   TNeoChartBase = Class(TNeoCard)
   Private
      FTitleLoc       : TNeoLocalizedText;
      FSubtitleLoc    : TNeoLocalizedText;
      FLegendPos      : TNeoChartLegendPos;
      FLegendInteract : Boolean;
      FTooltipMode    : TNeoChartTooltipMode;
      FValueFormat    : TNeoChartValueFormat;
      FValueDecimals  : Integer;
      FValuePrefix    : String;
      FValueSuffix    : String;
      FChartPadding   : Single;
      FAnimate        : Boolean;
      FAnimDuration   : Single;
      FAnimProgress   : Single;
      FAnimTimer      : TTimer;
      FAnimWatch      : TStopwatch;
      FAnimRunning    : Boolean;
      FPlotRect       : TRectF;
      FLegendRect     : TRectF;
      FLegendItems    : TList<TNeoChartLegendItem>;
      FHoverHit       : TNeoChartHit;
      FSelectedHit    : TNeoChartHit;
      FHoverPos       : TPointF;
      FIsHovering     : Boolean;
      FOnSelect       : TNeoChartSelectEvent;
      FOnHover        : TNeoChartSelectEvent;
      FOnFormatValue  : TNeoChartFormatEvent;
      FOnTooltipText  : TNeoChartTooltipEvent;
      FChartCache      : ISkImage;
      FChartCacheW     : Integer;
      FChartCacheH     : Integer;
      FChartCacheScale : Single;
      FChartCacheDark  : Boolean;
      FChartCacheDirty : Boolean;
      Procedure OnAnimTimerTick(aSender : TObject);
      Procedure InvalidateChartCache;
      Procedure RenderChartBody(Const aCanvas : ISkCanvas);
      Function  EnsureChartCache : Boolean;
      Procedure ComputeBaseLayout;
      Procedure DrawHeader(Const aCanvas : ISkCanvas);
      Procedure DrawLegend(Const aCanvas : ISkCanvas);
      Procedure DrawFloatingTooltip(Const aCanvas : ISkCanvas);
      Function  HitTestLegend(Const aPt : TPointF) : Integer;
      Function  GetTitle    : String;
      Function  GetSubtitle : String;
   Protected
      { Recursos Skia pré-alocados no Create (zero alocações por frame no Paint) }
      FFillPaint      : ISkPaint;
      FStrokePaint    : ISkPaint;
      FPathBuilder    : ISkPathBuilder;
      FTextPaint      : ISkPaint;
      FGridPaint      : ISkPaint;
      FDashEffect64   : ISkPathEffect;
      FDashEffect75   : ISkPathEffect;
      FDashEffect44   : ISkPathEffect;
      FTooltipShadow  : ISkImageFilter;
      { Pontos de extensão para subclasses }
      Procedure CollectLegendItems(aItems : TList<TNeoChartLegendItem>); Virtual;
      Procedure ToggleLegendItem(Const aIndex : Integer); Virtual;
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Virtual; Abstract;
      Function  HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit; Virtual;
      Procedure OnChartDataChanged; Virtual;

      { TNeoCoreControl }
      Procedure ApplyThemeColors; Override;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure MouseMove(Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseLeave(Const aX, aY : Single); Override;

      { Helpers Skia & Tema compartilhados por todas as subclasses }
      Function  MakeFont(Const aSize : Single; Const aBold : Boolean = False) : ISkFont;
      Function  ThemeSurfaceColor : TAlphaColor;
      Function  ThemeTextColor : TAlphaColor;
      Function  ThemeMutedTextColor : TAlphaColor;
      Function  ThemeGridColor : TAlphaColor;
      Function  ThemeTrackColor : TAlphaColor;
      Function  ThemeCardFillColor : TAlphaColor;
      Function  ThemeBorderColor : TAlphaColor;
      Function  IsDarkTheme : Boolean;
      Function  FormatValue(Const aValue : Double) : String;
      Procedure DrawTextEllipsis(Const aCanvas : ISkCanvas; Const aText : String;
         Const aX, aY, aMaxW : Single; Const aFont : ISkFont; Const aPaint : ISkPaint);
      Procedure StartAnimation;
      Procedure StopAnimation;
      Procedure MarkChartDirty(Const aRestartAnim : Boolean = False);

      Property PlotRect     : TRectF       Read FPlotRect;
      Property AnimProgress : Single       Read FAnimProgress;
      Property HoverHit     : TNeoChartHit Read FHoverHit;
      Property SelectedHit  : TNeoChartHit Read FSelectedHit;
      Property HoverPos     : TPointF      Read FHoverPos;
      Property IsHovering   : Boolean      Read FIsHovering;
      Property TooltipMode  : TNeoChartTooltipMode Read FTooltipMode;
      Property LegendPos    : TNeoChartLegendPos   Read FLegendPos;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure   DoAlign; Override;
      Procedure   ReplayAnimation;

      { Setters internos usados pelas Mini-DSLs }
      Procedure SetLegendPosInternal(Const aPos : TNeoChartLegendPos);
      Procedure SetTooltipModeInternal(Const aMode : TNeoChartTooltipMode);
      Procedure SetValueFormatInternal(Const aFmt : TNeoChartValueFormat);

      { Propriedades públicas de leitura }
      Property PropTitle       : String               Read GetTitle;
      Property PropSubtitle    : String               Read GetSubtitle;
      Property PropLegendPos   : TNeoChartLegendPos   Read FLegendPos;
      Property PropTooltipMode : TNeoChartTooltipMode Read FTooltipMode;
      Property PropValueFormat : TNeoChartValueFormat Read FValueFormat;
      Property PropAnimate     : Boolean              Read FAnimate;

      { API Fluente Comum (base — subclasses podem expor retornando Self tipado) }
      Function Title(Const aText : String) : TNeoChartBase; Overload;
      Function Title(Const aLang : TNeoLang; Const aText : String) : TNeoChartBase; Overload;
      Function Title(Const aItems : Array Of TNeoLangText) : TNeoChartBase; Overload;
      Function Subtitle(Const aText : String) : TNeoChartBase; Overload;
      Function Subtitle(Const aLang : TNeoLang; Const aText : String) : TNeoChartBase; Overload;
      Function Subtitle(Const aItems : Array Of TNeoLangText) : TNeoChartBase; Overload;
      Function ChartPadding(Const aValue : Single) : TNeoChartBase;
      Function Animate(Const aEnabled : Boolean) : TNeoChartBase;
      Function AnimDuration(Const aSeconds : Single) : TNeoChartBase;
      Function ValueDecimals(Const aDecimals : Integer) : TNeoChartBase;
      Function ValuePrefix(Const aPrefix : String) : TNeoChartBase;
      Function ValueSuffix(Const aSuffix : String) : TNeoChartBase;
      Function LegendInteractive(Const aEnabled : Boolean) : TNeoChartBase;
      Function OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartBase;
      Function OnHover(Const aEvent : TNeoChartSelectEvent) : TNeoChartBase;
      Function OnFormatValue(Const aEvent : TNeoChartFormatEvent) : TNeoChartBase;
      Function OnTooltipText(Const aEvent : TNeoChartTooltipEvent) : TNeoChartBase;
   End;

Implementation

{ TNeoChartLegendPicker<T> }

Class Function TNeoChartLegendPicker<T>.Make(aOwner : T) : TNeoChartLegendPicker<T>;
Begin
Result.FOwner := aOwner;
End;

Function TNeoChartLegendPicker<T>.None : T;
Begin
FOwner.SetLegendPosInternal(TNeoChartLegendPos.None);
Result := FOwner;
End;

Function TNeoChartLegendPicker<T>.Top : T;
Begin
FOwner.SetLegendPosInternal(TNeoChartLegendPos.Top);
Result := FOwner;
End;

Function TNeoChartLegendPicker<T>.Bottom : T;
Begin
FOwner.SetLegendPosInternal(TNeoChartLegendPos.Bottom);
Result := FOwner;
End;

Function TNeoChartLegendPicker<T>.Left : T;
Begin
FOwner.SetLegendPosInternal(TNeoChartLegendPos.Left);
Result := FOwner;
End;

Function TNeoChartLegendPicker<T>.Right : T;
Begin
FOwner.SetLegendPosInternal(TNeoChartLegendPos.Right);
Result := FOwner;
End;

{ TNeoChartTooltipPicker<T> }

Class Function TNeoChartTooltipPicker<T>.Make(aOwner : T) : TNeoChartTooltipPicker<T>;
Begin
Result.FOwner := aOwner;
End;

Function TNeoChartTooltipPicker<T>.None : T;
Begin
FOwner.SetTooltipModeInternal(TNeoChartTooltipMode.None);
Result := FOwner;
End;

Function TNeoChartTooltipPicker<T>.Point : T;
Begin
FOwner.SetTooltipModeInternal(TNeoChartTooltipMode.Point);
Result := FOwner;
End;

Function TNeoChartTooltipPicker<T>.Crosshair : T;
Begin
FOwner.SetTooltipModeInternal(TNeoChartTooltipMode.Crosshair);
Result := FOwner;
End;

{ TNeoChartFormatPicker<T> }

Class Function TNeoChartFormatPicker<T>.Make(aOwner : T) : TNeoChartFormatPicker<T>;
Begin
Result.FOwner := aOwner;
End;

Function TNeoChartFormatPicker<T>.Auto : T;
Begin
FOwner.SetValueFormatInternal(TNeoChartValueFormat.Auto);
Result := FOwner;
End;

Function TNeoChartFormatPicker<T>.Number : T;
Begin
FOwner.SetValueFormatInternal(TNeoChartValueFormat.Number);
Result := FOwner;
End;

Function TNeoChartFormatPicker<T>.Currency : T;
Begin
FOwner.SetValueFormatInternal(TNeoChartValueFormat.Currency);
Result := FOwner;
End;

Function TNeoChartFormatPicker<T>.Percent : T;
Begin
FOwner.SetValueFormatInternal(TNeoChartValueFormat.Percent);
Result := FOwner;
End;

Function TNeoChartFormatPicker<T>.Compact : T;
Begin
FOwner.SetValueFormatInternal(TNeoChartValueFormat.Compact);
Result := FOwner;
End;

{ TNeoChartBase }

Constructor TNeoChartBase.Create;
Begin
Inherited Create;
ClipChildren(True);
FLegendPos      := TNeoChartLegendPos.Bottom;
FLegendInteract := True;
FTooltipMode    := TNeoChartTooltipMode.Point;
FValueFormat    := TNeoChartValueFormat.Auto;
FValueDecimals  := -1;
FValuePrefix    := '';
FValueSuffix    := '';
FChartPadding   := 16;
FAnimate        := True;
FAnimDuration   := 0.42;
FAnimProgress   := 1.0;
FAnimRunning    := False;
FAnimTimer      := Nil;
FLegendItems    := TList<TNeoChartLegendItem>.Create;
FHoverHit       := TNeoChartHit.Empty;
FSelectedHit     := TNeoChartHit.Empty;
FHoverPos        := TPointF.Zero;
FIsHovering      := False;
FChartCache      := Nil;
FChartCacheDirty := True;

FPathBuilder           := TSkPathBuilder.Create;

FFillPaint             := TSkPaint.Create;
FFillPaint.AntiAlias   := True;
FFillPaint.Style       := TSkPaintStyle.Fill;

FStrokePaint           := TSkPaint.Create;
FStrokePaint.AntiAlias := True;
FStrokePaint.Style     := TSkPaintStyle.Stroke;

FTextPaint             := TSkPaint.Create;
FTextPaint.AntiAlias   := True;
FTextPaint.Style       := TSkPaintStyle.Fill;

FGridPaint             := TSkPaint.Create;
FGridPaint.AntiAlias   := True;
FGridPaint.Style       := TSkPaintStyle.Stroke;
FGridPaint.StrokeWidth := 1;

FDashEffect64  := TSkPathEffect.MakeDash([6, 4], 0);
FDashEffect75  := TSkPathEffect.MakeDash([7, 5], 0);
FDashEffect44  := TSkPathEffect.MakeDash([4, 4], 0);
FTooltipShadow := TSkImageFilter.MakeDropShadow(0, 4, 8, 8, $44000000);
End;

Destructor TNeoChartBase.Destroy;
Begin
StopAnimation;
FChartCache    := Nil;
FPathBuilder   := Nil;
FFillPaint     := Nil;
FStrokePaint   := Nil;
FTextPaint     := Nil;
FGridPaint     := Nil;
FDashEffect64  := Nil;
FDashEffect75  := Nil;
FDashEffect44  := Nil;
FTooltipShadow := Nil;
FreeAndNil(FAnimTimer);
FLegendItems.Free;
Inherited Destroy;
End;

Procedure TNeoChartBase.InvalidateChartCache;
Begin
FChartCache      := Nil;
FChartCacheDirty := True;
End;

Procedure TNeoChartBase.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
InvalidateChartCache;
End;

Procedure TNeoChartBase.StartAnimation;
Begin
InvalidateChartCache;
If (Not FAnimate) Or (FAnimDuration <= 0.01) Then
   Begin
   FAnimProgress := 1.0;
   FAnimRunning  := False;
   Exit;
   End;
FAnimProgress := 0.0;
FAnimWatch    := TStopwatch.StartNew;
FAnimRunning  := True;
If FAnimTimer = Nil Then
   Begin
   FAnimTimer          := TTimer.Create(Nil);
   FAnimTimer.Interval := 16;
   FAnimTimer.OnTimer  := OnAnimTimerTick;
   End;
FAnimTimer.Enabled := True;
End;

Procedure TNeoChartBase.StopAnimation;
Begin
FAnimRunning := False;
If FAnimTimer <> Nil Then
   FAnimTimer.Enabled := False;
End;

Procedure TNeoChartBase.OnAnimTimerTick(aSender : TObject);
Var
   LElapsed : Double;
   LRaw     : Single;
Begin
If Not FAnimRunning Then
   Begin
   StopAnimation;
   Exit;
   End;
LElapsed := FAnimWatch.Elapsed.TotalSeconds;
If LElapsed >= FAnimDuration Then
   Begin
   FAnimProgress := 1.0;
   StopAnimation;
   End
Else
   Begin
   LRaw          := EnsureRange(LElapsed / FAnimDuration, 0.0, 1.0);
   FAnimProgress := ChartEaseOutCubic(LRaw);
   End;
InvalidateControl;
End;

Procedure TNeoChartBase.ReplayAnimation;
Begin
StartAnimation;
InvalidateControl;
End;

Procedure TNeoChartBase.MarkChartDirty(Const aRestartAnim : Boolean);
Begin
InvalidateChartCache;
If aRestartAnim And FAnimate Then
   StartAnimation;
InvalidateControl;
End;

Procedure TNeoChartBase.OnChartDataChanged;
Begin
FHoverHit    := TNeoChartHit.Empty;
FSelectedHit := TNeoChartHit.Empty;
MarkChartDirty(FAnimate);
End;

Procedure TNeoChartBase.DoAlign;
Begin
Inherited DoAlign;
ComputeBaseLayout;
End;

Procedure TNeoChartBase.CollectLegendItems(aItems : TList<TNeoChartLegendItem>);
Begin
{ Subclasses preenchem com séries ou fatias }
End;

Procedure TNeoChartBase.ToggleLegendItem(Const aIndex : Integer);
Begin
{ Subclasses podem alternar visibilidade do item }
End;

Function TNeoChartBase.HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit;
Begin
Result := TNeoChartHit.Empty;
End;

Function TNeoChartBase.MakeFont(Const aSize : Single; Const aBold : Boolean) : ISkFont;
Var
   LWeight : TSkFontWeight;
   LFamily : String;
Begin
LFamily := '';
If NeoTheme <> Nil Then
   LFamily := NeoTheme.ActiveRole(FRole).Typography.Body.FontFamily;
If aBold Then
   LWeight := TSkFontWeight.SemiBold
Else
   LWeight := TSkFontWeight.Normal;
Result := TNeoCoreControl.CachedFont(LFamily, aSize,
   TSkFontStyle.Create(LWeight, TSkFontWidth.Normal, TSkFontSlant.Upright),
   TSkFontEdging.AntiAlias);
End;

Function TNeoChartBase.ThemeSurfaceColor : TAlphaColor;
Begin
If NeoTheme <> Nil Then
   Result := NeoTheme.ActiveRole(FRole).Panels.Primary.Background.Color
Else
   Result := $FFFFFFFF;
If Result = TAlphaColors.Null Then
   Result := $FFFFFFFF;
End;

Function TNeoChartBase.IsDarkTheme : Boolean;
Begin
Result := ChartIsDarkColor(ThemeSurfaceColor);
End;

Function TNeoChartBase.ThemeTextColor : TAlphaColor;
Begin
If NeoTheme <> Nil Then
   Result := NeoTheme.ActiveRole(FRole).Typography.Body.Color
Else
   Result := $FF1F2937;
If Result = TAlphaColors.Null Then
   Begin
   If IsDarkTheme Then Result := $FFF3F4F6 Else Result := $FF1F2937;
   End;
End;

Function TNeoChartBase.ThemeMutedTextColor : TAlphaColor;
Begin
Result := ChartWithAlpha(ThemeTextColor, 155);
End;

Function TNeoChartBase.ThemeGridColor : TAlphaColor;
Begin
If IsDarkTheme Then
   Result := ChartWithAlpha($FFFFFFFF, 28)
Else
   Result := ChartWithAlpha($FF000000, 22);
End;

Function TNeoChartBase.ThemeTrackColor : TAlphaColor;
Begin
If IsDarkTheme Then
   Result := ChartWithAlpha($FFFFFFFF, 34)
Else
   Result := ChartWithAlpha($FF000000, 20);
End;

Function TNeoChartBase.ThemeCardFillColor : TAlphaColor;
Begin
If IsDarkTheme Then
   Result := ChartBlendColor(ThemeSurfaceColor, $FFFFFFFF, 0.06)
Else
   Result := ChartBlendColor(ThemeSurfaceColor, $FF000000, 0.03);
End;

Function TNeoChartBase.ThemeBorderColor : TAlphaColor;
Begin
If IsDarkTheme Then
   Result := ChartWithAlpha($FFFFFFFF, 36)
Else
   Result := ChartWithAlpha($FF000000, 26);
End;

Function TNeoChartBase.FormatValue(Const aValue : Double) : String;
Begin
If Assigned(FOnFormatValue) Then
   Result := FOnFormatValue(aValue)
Else
   Result := FormatChartValue(aValue, FValueFormat, FValueDecimals, FValuePrefix, FValueSuffix);
End;

Procedure TNeoChartBase.DrawTextEllipsis(Const aCanvas : ISkCanvas; Const aText : String;
   Const aX, aY, aMaxW : Single; Const aFont : ISkFont; Const aPaint : ISkPaint);
Var
   LStr : String;
Begin
If (aText = '') Or (aMaxW <= 4) Then Exit;
LStr := aText;
If aFont.MeasureText(LStr) <= aMaxW Then
   Begin
   aCanvas.DrawSimpleText(LStr, aX, aY, aFont, aPaint);
   Exit;
   End;
While (Length(LStr) > 1) And (aFont.MeasureText(LStr + #$2026) > aMaxW) Do
   Delete(LStr, Length(LStr), 1);
aCanvas.DrawSimpleText(LStr + #$2026, aX, aY, aFont, aPaint);
End;

Procedure TNeoChartBase.ComputeBaseLayout;
Var
   LPad     : Single;
   LTop     : Single;
   LBottom  : Single;
   LLeft    : Single;
   LRight   : Single;
   LLegH    : Single;
   LLegW    : Single;
   LFont    : ISkFont;
   Li       : Integer;
   LX, LY   : Single;
   LRowH    : Single;
   LItemW   : Single;
   LMaxW    : Single;
   LItem    : TNeoChartLegendItem;
Begin
If FLegendItems = Nil Then Exit;
LPad    := FChartPadding;
LLeft   := LPad;
LRight  := Max(LPad, PropWidth - LPad);
LTop    := LPad;
LBottom := Max(LPad, PropHeight - LPad);

{ Reserva de cabeçalho (Title / Subtitle) }
If GetTitle <> '' Then
   LTop := LTop + 22;
If GetSubtitle <> '' Then
   LTop := LTop + 17;
If (GetTitle <> '') Or (GetSubtitle <> '') Then
   LTop := LTop + 8;

FLegendItems.Clear;
FLegendRect := TRectF.Empty;
If FLegendPos <> TNeoChartLegendPos.None Then
   CollectLegendItems(FLegendItems);

If (FLegendPos <> TNeoChartLegendPos.None) And (FLegendItems.Count > 0) Then
   Begin
   LFont := MakeFont(11.5, False);
   LRowH := 20;
   Case FLegendPos Of
      TNeoChartLegendPos.Top, TNeoChartLegendPos.Bottom:
         Begin
         LMaxW := Max(60, LRight - LLeft);
         LX    := 0;
         LY    := 0;
         For Li := 0 To FLegendItems.Count - 1 Do
            Begin
            LItemW := 16 + LFont.MeasureText(FLegendItems[Li].Caption) + 16;
            If (LX > 0) And (LX + LItemW > LMaxW) Then
               Begin
               LX := 0;
               LY := LY + LRowH;
               End;
            LX := LX + LItemW;
            End;
         LLegH := LY + LRowH + 4;
         If FLegendPos = TNeoChartLegendPos.Top Then
            Begin
            FLegendRect := RectF(LLeft, LTop, LRight, LTop + LLegH);
            LTop        := LTop + LLegH + 6;
            End
         Else
            Begin
            FLegendRect := RectF(LLeft, LBottom - LLegH, LRight, LBottom);
            LBottom     := LBottom - LLegH - 6;
            End;
         End;

      TNeoChartLegendPos.Left, TNeoChartLegendPos.Right:
         Begin
         LLegW := 0;
         For Li := 0 To FLegendItems.Count - 1 Do
            LLegW := Max(LLegW, 18 + LFont.MeasureText(FLegendItems[Li].Caption) + 12);
         LLegW := Min(LLegW, Max(88, PropWidth * 0.34));
         If FLegendPos = TNeoChartLegendPos.Left Then
            Begin
            FLegendRect := RectF(LLeft, LTop, LLeft + LLegW, LBottom);
            LLeft       := LLeft + LLegW + 10;
            End
         Else
            Begin
            FLegendRect := RectF(LRight - LLegW, LTop, LRight, LBottom);
            LRight      := LRight - LLegW - 10;
            End;
         End;
      End;

   { Pré-calcula HitRect de cada item da legenda }
   If (FLegendPos = TNeoChartLegendPos.Top) Or (FLegendPos = TNeoChartLegendPos.Bottom) Then
      Begin
      LX := FLegendRect.Left;
      LY := FLegendRect.Top;
      For Li := 0 To FLegendItems.Count - 1 Do
         Begin
         LItem  := FLegendItems[Li];
         LItemW := 16 + LFont.MeasureText(LItem.Caption) + 16;
         If (LX > FLegendRect.Left) And (LX + LItemW > FLegendRect.Right) Then
            Begin
            LX := FLegendRect.Left;
            LY := LY + LRowH;
            End;
         LItem.HitRect    := RectF(LX, LY, Min(LX + LItemW - 8, FLegendRect.Right), LY + LRowH);
         FLegendItems[Li] := LItem;
         LX := LX + LItemW;
         End;
      End
   Else
      Begin
      LY := FLegendRect.Top + Max(0, (FLegendRect.Height - (FLegendItems.Count * (LRowH + 2))) * 0.5);
      For Li := 0 To FLegendItems.Count - 1 Do
         Begin
         LItem            := FLegendItems[Li];
         LItem.HitRect    := RectF(FLegendRect.Left, LY, FLegendRect.Right, LY + LRowH);
         FLegendItems[Li] := LItem;
         LY := LY + LRowH + 2;
         End;
      End;
   End;

FPlotRect := RectF(LLeft, LTop, Max(LLeft, LRight), Max(LTop, LBottom));
End;

Procedure TNeoChartBase.DrawHeader(Const aCanvas : ISkCanvas);
Var
   LFont  : ISkFont;
   LY     : Single;
   LMaxW  : Single;
   LTitle : String;
   LSub   : String;
Begin
LTitle := GetTitle;
LSub   := GetSubtitle;
If (LTitle = '') And (LSub = '') Then Exit;
LMaxW  := Max(20, PropWidth - (FChartPadding * 2));
LY     := FChartPadding;

If LTitle <> '' Then
   Begin
   LFont            := MakeFont(15, True);
   FTextPaint.Color := ThemeTextColor;
   DrawTextEllipsis(aCanvas, LTitle, FChartPadding, LY + 15, LMaxW, LFont, FTextPaint);
   LY := LY + 22;
   End;

If LSub <> '' Then
   Begin
   LFont            := MakeFont(11.5, False);
   FTextPaint.Color := ThemeMutedTextColor;
   DrawTextEllipsis(aCanvas, LSub, FChartPadding, LY + 12, LMaxW, LFont, FTextPaint);
   End;
End;

Procedure TNeoChartBase.DrawLegend(Const aCanvas : ISkCanvas);
Var
   Li       : Integer;
   LItem    : TNeoChartLegendItem;
   LFont    : ISkFont;
   LCY      : Single;
   LMaxTxtW : Single;
Begin
If (FLegendPos = TNeoChartLegendPos.None) Or (FLegendItems.Count = 0) Then Exit;
FFillPaint.Shader      := Nil;
FFillPaint.ImageFilter := Nil;
LFont := MakeFont(11.5, False);

For Li := 0 To FLegendItems.Count - 1 Do
   Begin
   LItem := FLegendItems[Li];
   If LItem.HitRect.Bottom > FLegendRect.Bottom + 4 Then Continue;
   LCY := (LItem.HitRect.Top + LItem.HitRect.Bottom) * 0.5;

   If LItem.Hidden Then
      Begin
      FFillPaint.Color := ChartWithAlpha(LItem.Color, 75);
      FTextPaint.Color := ChartWithAlpha(ThemeMutedTextColor, 110);
      End
   Else
      Begin
      FFillPaint.Color := LItem.Color;
      FTextPaint.Color := ThemeTextColor;
      End;

   aCanvas.DrawCircle(LItem.HitRect.Left + 5, LCY, 4.5, FFillPaint);
   LMaxTxtW := Max(10, LItem.HitRect.Width - 15);
   DrawTextEllipsis(aCanvas, LItem.Caption, LItem.HitRect.Left + 14, LCY + 4, LMaxTxtW, LFont, FTextPaint);
   End;
End;

Procedure TNeoChartBase.DrawFloatingTooltip(Const aCanvas : ISkCanvas);
Var
   LTitle    : String;
   LBody     : String;
   LTitleFnt : ISkFont;
   LBodyFnt  : ISkFont;
   LTw, LBw  : Single;
   LBoxW     : Single;
   LBoxH     : Single;
   LX, LY    : Single;
   LBox      : TRectF;
Begin
If (FTooltipMode = TNeoChartTooltipMode.None) Or (Not FHoverHit.Valid) Then Exit;

If Assigned(FOnTooltipText) Then
   Begin
   LTitle := FHoverHit.LabelText;
   LBody  := FOnTooltipText(FHoverHit);
   End
Else
   Begin
   If FHoverHit.SeriesName <> '' Then
      LTitle := FHoverHit.SeriesName + ' ' + #$00B7 + ' ' + FHoverHit.LabelText
   Else
      LTitle := FHoverHit.LabelText;

   LBody := FHoverHit.FormattedValue;
   If LBody = '' Then
      LBody := FormatValue(FHoverHit.Value);
   If FHoverHit.Percent > 0 Then
      LBody := LBody + Format(' (%.1f%%)', [FHoverHit.Percent]);
   End;

LTitleFnt := MakeFont(11, False);
LBodyFnt  := MakeFont(12.5, True);
LTw       := LTitleFnt.MeasureText(LTitle);
LBw       := LBodyFnt.MeasureText(LBody) + 14;
LBoxW     := Max(LTw, LBw) + 22;
LBoxH     := 44;

{ Posicionamento inteligente: tenta acima do ponto, senão abaixo, sempre dentro do widget }
LX := FHoverHit.AnchorPoint.X - (LBoxW * 0.5);
LY := FHoverHit.AnchorPoint.Y - LBoxH - 12;
If LY < 6 Then
   LY := FHoverHit.AnchorPoint.Y + 14;
LX := EnsureRange(LX, 6, Max(6, PropWidth - LBoxW - 6));
LY := EnsureRange(LY, 6, Max(6, PropHeight - LBoxH - 6));
LBox := RectF(LX, LY, LX + LBoxW, LY + LBoxH);

FFillPaint.Shader := Nil;
If IsDarkTheme Then
   FFillPaint.Color := $F2262A34
Else
   FFillPaint.Color := $F51E2430;
FFillPaint.ImageFilter := FTooltipShadow;
aCanvas.DrawRoundRect(LBox, 8, 8, FFillPaint);
FFillPaint.ImageFilter := Nil;

FStrokePaint.PathEffect  := Nil;
FStrokePaint.StrokeWidth := 1;
FStrokePaint.Color       := $33FFFFFF;
aCanvas.DrawRoundRect(LBox, 8, 8, FStrokePaint);

FTextPaint.Color := $CCFFFFFF;
aCanvas.DrawSimpleText(LTitle, LBox.Left + 11, LBox.Top + 17, LTitleFnt, FTextPaint);

FFillPaint.Color := FHoverHit.Color;
aCanvas.DrawCircle(LBox.Left + 15, LBox.Top + 31, 4, FFillPaint);

FTextPaint.Color := $FFFFFFFF;
aCanvas.DrawSimpleText(LBody, LBox.Left + 24, LBox.Top + 35, LBodyFnt, FTextPaint);
End;

Procedure TNeoChartBase.RenderChartBody(Const aCanvas : ISkCanvas);
Begin
ComputeBaseLayout;
DrawHeader(aCanvas);
DrawLegend(aCanvas);

If (FPlotRect.Width > 4) And (FPlotRect.Height > 4) Then
   Begin
   aCanvas.Save;
   Try
      PaintChart(aCanvas, FPlotRect, FAnimProgress);
   Finally
      aCanvas.Restore;
      End;
   End;
End;

Function TNeoChartBase.EnsureChartCache : Boolean;
Var
   LW         : Integer;
   LH         : Integer;
   LScale     : Single;
   LDark      : Boolean;
   LInfo      : TSkImageInfo;
   LRender    : TNeoCoreRender;
   LGrContext : IGrDirectContext;
   LSurface   : ISkSurface;
   LCanvas    : ISkCanvas;
Begin
Result := False;
LScale := Max(1.0, FScale);
LW     := Round(PropWidth * LScale);
LH     := Round(PropHeight * LScale);
If (LW <= 2) Or (LH <= 2) Then Exit;
LDark  := IsDarkTheme;

If (FChartCache <> Nil) And (Not FChartCacheDirty) And
   (FChartCacheW = LW) And (FChartCacheH = LH) And
   SameValue(FChartCacheScale, LScale, 0.01) And
   (FChartCacheDark = LDark) Then
   Exit(True);

FChartCache := Nil;
LInfo := TSkImageInfo.Create(LW, LH);
LSurface   := Nil;
LGrContext := Nil;
LRender    := GetRenderContext;
If LRender <> Nil Then
   LGrContext := LRender.GrContext;
If LGrContext <> Nil Then
   LSurface := TSkSurface.MakeRenderTarget(LGrContext, True, LInfo);
If LSurface = Nil Then
   LSurface := TSkSurface.MakeRaster(LInfo);
If LSurface = Nil Then Exit;

LCanvas := LSurface.Canvas;
LCanvas.Clear(TAlphaColors.Null);
LCanvas.Scale(LScale, LScale);
RenderChartBody(LCanvas);

FChartCache      := LSurface.MakeImageSnapshot;
FChartCacheW     := LW;
FChartCacheH     := LH;
FChartCacheScale := LScale;
FChartCacheDark  := LDark;
FChartCacheDirty := False;
Result           := FChartCache <> Nil;
End;

Procedure TNeoChartBase.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LCanUseCache : Boolean;
   LScale       : Single;
Begin
Inherited PaintForeground(aCanvas);
If (PropWidth <= 2) Or (PropHeight <= 2) Then Exit;

LCanUseCache := (Not FAnimRunning) And (FAnimProgress >= 0.999);

If LCanUseCache And EnsureChartCache Then
   Begin
   LScale := Max(1.0, FChartCacheScale);
   aCanvas.Save;
   aCanvas.Scale(1 / LScale, 1 / LScale);
   Try
      aCanvas.DrawImage(FChartCache, 0, 0, TSkSamplingOptions.Medium);
   Finally
      aCanvas.Restore;
      End;
   End
Else
   RenderChartBody(aCanvas);

DrawFloatingTooltip(aCanvas);
End;

Function TNeoChartBase.HitTestLegend(Const aPt : TPointF) : Integer;
Var
   Li : Integer;
Begin
Result := -1;
If (Not FLegendInteract) Or (FLegendPos = TNeoChartLegendPos.None) Then Exit;
For Li := 0 To FLegendItems.Count - 1 Do
   Begin
   If FLegendItems[Li].HitRect.Contains(aPt) Then
      Exit(FLegendItems[Li].Index);
   End;
End;

Procedure TNeoChartBase.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
Var
   LPt  : TPointF;
   LHit : TNeoChartHit;
Begin
Inherited MouseMove(aShift, aX, aY);
LPt         := TPointF.Create(aX, aY);
FHoverPos   := LPt;
FIsHovering := True;
LHit        := HitTestChart(LPt, FPlotRect);

If (LHit.Valid <> FHoverHit.Valid) Or
   (LHit.SeriesIndex <> FHoverHit.SeriesIndex) Or
   (LHit.PointIndex <> FHoverHit.PointIndex) Or
   (FTooltipMode = TNeoChartTooltipMode.Crosshair) Then
   Begin
   FHoverHit := LHit;
   If FHoverHit.Valid And Assigned(FOnHover) Then
      FOnHover(FHoverHit);
   InvalidateControl;
   End;
End;

Procedure TNeoChartBase.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Var
   LPt     : TPointF;
   LLegIdx : Integer;
   LHit    : TNeoChartHit;
Begin
Inherited MouseDown(aButton, aShift, aX, aY);
LPt := TPointF.Create(aX, aY);

LLegIdx := HitTestLegend(LPt);
If LLegIdx >= 0 Then
   Begin
   ToggleLegendItem(LLegIdx);
   InvalidateControl;
   Exit;
   End;

LHit := HitTestChart(LPt, FPlotRect);
If LHit.Valid Then
   Begin
   FHoverHit    := LHit;
   FSelectedHit := LHit;
   If Assigned(FOnSelect) Then
      FOnSelect(LHit);
   InvalidateControl;
   End
Else If FSelectedHit.Valid Then
   Begin
   FSelectedHit := TNeoChartHit.Empty;
   FHoverHit    := TNeoChartHit.Empty;
   InvalidateControl;
   End;
End;

Procedure TNeoChartBase.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
Inherited MouseUp(aButton, aShift, aX, aY);
{$IF Defined(ANDROID) Or Defined(IOS)}
If FIsHovering Then
   Begin
   FIsHovering := False;
   InvalidateControl;
   End;
{$ENDIF}
End;

Procedure TNeoChartBase.MouseLeave(Const aX, aY : Single);
Begin
Inherited MouseLeave(aX, aY);
FIsHovering := False;
If FHoverHit.Valid Then
   Begin
   FHoverHit := TNeoChartHit.Empty;
   InvalidateControl;
   End;
End;

{ Setters internos das Mini-DSLs }

Procedure TNeoChartBase.SetLegendPosInternal(Const aPos : TNeoChartLegendPos);
Begin
FLegendPos := aPos;
ComputeBaseLayout;
InvalidateControl;
End;

Procedure TNeoChartBase.SetTooltipModeInternal(Const aMode : TNeoChartTooltipMode);
Begin
FTooltipMode := aMode;
InvalidateControl;
End;

Procedure TNeoChartBase.SetValueFormatInternal(Const aFmt : TNeoChartValueFormat);
Begin
FValueFormat := aFmt;
InvalidateControl;
End;

{ API Fluente Comum }

Function TNeoChartBase.GetTitle : String;
Begin
Result := FTitleLoc.Resolve;
End;

Function TNeoChartBase.GetSubtitle : String;
Begin
Result := FSubtitleLoc.Resolve;
End;

Function TNeoChartBase.Title(Const aText : String) : TNeoChartBase;
Begin
FTitleLoc.SetNeutral(aText);
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.Title(Const aLang : TNeoLang; Const aText : String) : TNeoChartBase;
Begin
FTitleLoc.SetLang(aLang, aText);
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.Title(Const aItems : Array Of TNeoLangText) : TNeoChartBase;
Begin
FTitleLoc.SetMany(aItems);
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.Subtitle(Const aText : String) : TNeoChartBase;
Begin
FSubtitleLoc.SetNeutral(aText);
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.Subtitle(Const aLang : TNeoLang; Const aText : String) : TNeoChartBase;
Begin
FSubtitleLoc.SetLang(aLang, aText);
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.Subtitle(Const aItems : Array Of TNeoLangText) : TNeoChartBase;
Begin
FSubtitleLoc.SetMany(aItems);
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.ChartPadding(Const aValue : Single) : TNeoChartBase;
Begin
FChartPadding := Max(0, aValue);
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.Animate(Const aEnabled : Boolean) : TNeoChartBase;
Begin
FAnimate := aEnabled;
If Not FAnimate Then
   Begin
   StopAnimation;
   FAnimProgress := 1.0;
   End;
Result := Self;
End;

Function TNeoChartBase.AnimDuration(Const aSeconds : Single) : TNeoChartBase;
Begin
FAnimDuration := Max(0.05, aSeconds);
Result := Self;
End;

Function TNeoChartBase.ValueDecimals(Const aDecimals : Integer) : TNeoChartBase;
Begin
FValueDecimals := aDecimals;
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.ValuePrefix(Const aPrefix : String) : TNeoChartBase;
Begin
FValuePrefix := aPrefix;
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.ValueSuffix(Const aSuffix : String) : TNeoChartBase;
Begin
FValueSuffix := aSuffix;
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.LegendInteractive(Const aEnabled : Boolean) : TNeoChartBase;
Begin
FLegendInteract := aEnabled;
Result := Self;
End;

Function TNeoChartBase.OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoChartBase;
Begin
FOnSelect := aEvent;
Result := Self;
End;

Function TNeoChartBase.OnHover(Const aEvent : TNeoChartSelectEvent) : TNeoChartBase;
Begin
FOnHover := aEvent;
Result := Self;
End;

Function TNeoChartBase.OnFormatValue(Const aEvent : TNeoChartFormatEvent) : TNeoChartBase;
Begin
FOnFormatValue := aEvent;
InvalidateControl;
Result := Self;
End;

Function TNeoChartBase.OnTooltipText(Const aEvent : TNeoChartTooltipEvent) : TNeoChartBase;
Begin
FOnTooltipText := aEvent;
InvalidateControl;
Result := Self;
End;

End.
