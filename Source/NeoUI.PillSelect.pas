{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.PillSelect;

interface

uses
   System.SysUtils, System.Types, System.UITypes, System.Classes, System.Math,
   System.Generics.Collections, System.Skia, FMX.Types, FMX.Skia,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.I18n,
   NeoUI.Theme,
   NeoUI.MotionScheme,
   NeoUI.PhysicalMotion,
   NeoUI.Ani,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CoreText,
   NeoUI.WidgetBase,
   NeoUI.TouchManager,
   NeoUI.Style.Neumorphism;

type
   TNeoPillSelectLegend = (pslNone, pslBottom, pslTop, pslLeft, pslRight);

   TNeoPillSelectValue = record
      Value    : String;
      Title    : String;
      TitleLoc : TNeoLocalizedText;
      Color    : TAlphaColor;
   end;

   TNeoPillSelect = class;

   TNeoPillSelectLegendPicker<T> = class
   private
      FApply : TProc<TNeoPillSelectLegend>;
      FBack  : T;
      function Pick(aValue : TNeoPillSelectLegend) : T;
   public
      constructor Create(aApply : TProc<TNeoPillSelectLegend>; aBack : T);
      function Top : T;
      function Bottom : T;
      function Left : T;
      function Right : T;
      function None : T;
   end;

   INeoDSLPillSelect = interface
      ['{C0E10037-5A10-4E21-9B01-000000000037}']
      function Index(const aValue: Integer): TNeoPillSelect;
      function Value(const aValue: String): TNeoPillSelect;
      function Legend: TNeoPillSelectLegendPicker<TNeoPillSelect>;
      function Text: TNeoTextDefBuilder<TNeoPillSelect>;
      function IndicatorColor(const aValue: TAlphaColor): TNeoPillSelect;
      function ColorThumb(const aValue: TAlphaColor): TNeoPillSelect;
      function ColorActiveTrack(const aValue: TAlphaColor): TNeoPillSelect;
      function ActiveTrackColor(const aValue: TAlphaColor): TNeoPillSelect;
      function ColorTrack(const aValue: TAlphaColor): TNeoPillSelect;
      function TrackWidth(const aValue: Single): TNeoPillSelect;
      function TrackHeight(const aValue: Single): TNeoPillSelect;
   End;

   TNeoPillSelect = class(TNeoClickableWidget, INeoPhysicalMotionListener, INeoDSLPillSelect)
   private
      FValues            : TList<TNeoPillSelectValue>;
      FIndex             : Integer;
      FSpringPos         : Single;
      FLegend            : TNeoPillSelectLegend;
      FColorThumb        : TAlphaColor;
      FColorActiveTrack  : TAlphaColor;
      FColorTrack        : TAlphaColor;
      FTrackFill         : TAlphaColor; { cor atual da cápsula (blend animado) }
      FCustomThumb       : Boolean;
      FCustomActiveTrack : Boolean;
      FCustomTrack       : Boolean;
      FThumbCenter       : TPointF;     { centro do indicador (animado) }
      FSpringEngine      : INeoPhysicalMotion;
      FIsEngineSetup     : Boolean;
      FPointerDown       : Boolean;
      FDragMoved         : Boolean;
      FOnLegend          : Boolean; { gesto iniciado na legenda (ciclo +1 wrap) }
      FDownX             : Single;
      FDownY             : Single;
      FThumbPulse        : Single;
      FLegendOpacity     : Single;
      FLegendTitle       : String;
      FPendingTitle      : String;
      FLegendFading      : Boolean;
      FTextSettings      : TNeoTextDefinitions;
      FParagraph         : ISkParagraph;
      FPaint             : ISkPaint;
      FOnChange          : TNotifyEvent;
      FOnChangeProc      : TProc;
      FOnChangeProcObj   : TProc<TObject>;
      FTrackRect         : TRectF;
      FLegendRect        : TRectF;
      FThumbSize         : Single;
      FTrackWidth        : Single; { 0 = preenche a largura útil; >0 = largura fixa da cápsula }
      FTrackHeight       : Single; { 0 = preenche a altura útil;  >0 = altura fixa da cápsula }
      FLaidOut           : Boolean;

      procedure EnsureSpring;
      procedure DefineLayout;
      procedure ApplyVisualFromSpring(const aPos: Single);
      function  ThumbRadius: Single;
      procedure SetIndexInternal(const aIndex: Integer; const aAnimate: Boolean; const aNotify: Boolean);
      function  ClampIndex(const aIndex: Integer): Integer;
      function  PointToContinuousIndex(const aX: Single): Single;
      function  NearestIndex(const aPos: Single): Integer;
      function  ColorAt(const aPos: Single): TAlphaColor;
      function  ResolvedColor(const aItem: TNeoPillSelectValue): TAlphaColor;
      function  CurrentTitle: String;
      procedure StartLegendCrossfade(const aNewTitle: String);
      procedure FireChange;
      procedure BeginPointer(const aX, aY: Single; const aOnLegend: Boolean);
      procedure UpdateDiscreteDrag(const aX, aY: Single);
      procedure EndPointer(const aX, aY: Single; const aCommit: Boolean);
      procedure CycleNext;
      procedure ApplyLegend(aValue : TNeoPillSelectLegend);
      function  WidestLegendWidth: Single;
      function  LegendLineHeight: Single;
      procedure TextDefChanged(Sender: TObject);
      { INeoPhysicalMotionListener }
      procedure OnSpringPhysicsChanged(const aValue: Single);
      procedure OnSpringPhysicsStopped;
   protected
      procedure PaintBackground(const aCanvas: ISkCanvas); override;
      procedure PaintMidground(const aCanvas: ISkCanvas); override;
      procedure PaintForeground(const aCanvas: ISkCanvas); override;
      procedure Resize; override;
      procedure ApplyDefaultColors; override;
      procedure ApplyThemeColors; override;
      procedure MouseEvent(aType: TNeoTouchType; aX, aY: Single); override;
      procedure MouseDown(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single); override;
      procedure MouseMove(const aShift: TShiftState; const aX, aY: Single); override;
      procedure MouseUp(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single); override;
   public
      constructor Create; override;
      destructor Destroy; override;

      function AddValue(const aValue, aTitle: String; const aColor: TAlphaColor = 0): TNeoPillSelect; overload;
      function AddValue(const aValue: String; const aTitles: array of TNeoLangText; const aColor: TAlphaColor = 0): TNeoPillSelect; overload;
      function ClearValues: TNeoPillSelect;
      function Index(const aValue: Integer): TNeoPillSelect;
      function Value(const aValue: String): TNeoPillSelect;
      function Legend: TNeoPillSelectLegendPicker<TNeoPillSelect>;
      { Estilo da legenda — mesmo builder de TNeoIconTextButton.Text }
      function Text: TNeoTextDefBuilder<TNeoPillSelect>;
      function Theme: TNeoThemeDefBuilder<TNeoPillSelect>; overload;
      function Theme(const aName : String): TNeoPillSelect; overload;
      function Role : TNeoRoleBuilder<TNeoPillSelect>;
      function IndicatorColor(const aValue: TAlphaColor): TNeoPillSelect;
      function ColorThumb(const aValue: TAlphaColor): TNeoPillSelect; { alias de IndicatorColor }
      function ColorActiveTrack(const aValue: TAlphaColor): TNeoPillSelect;
      function ActiveTrackColor(const aValue: TAlphaColor): TNeoPillSelect;
      function ColorTrack(const aValue: TAlphaColor): TNeoPillSelect;
      function OnChange(const aValue: TNotifyEvent): TNeoPillSelect; overload;
      function OnChange(const aValue: TProc): TNeoPillSelect; overload;
      function OnChange(const aValue: TProc<TObject>): TNeoPillSelect; overload;

      { Tamanho da cápsula (não confundir com Width/Height da base). 0 = preencher área útil. }
      function TrackWidth(const aValue: Single): TNeoPillSelect;
      function TrackHeight(const aValue: Single): TNeoPillSelect;

      function GetPropValue: String;
      function GetPropTitle: String;

      property PropValue        : String              read GetPropValue;
      property PropTextSettings : TNeoTextDefinitions read FTextSettings;
   end;

implementation

{ TNeoPillSelect }

constructor TNeoPillSelect.Create;
begin
inherited Create;
FValues          := TList<TNeoPillSelectValue>.Create;
FIndex           := 0;
FSpringPos       := 0;
FLegend          := pslBottom;
FThumbPulse      := 1.0;
FLegendOpacity   := 1.0;
FLegendFading    := False;
FPointerDown     := False;
FDragMoved       := False;
FOnLegend        := False;
FIsEngineSetup   := False;
FLaidOut         := False;
FTrackWidth      := 0;
FTrackHeight     := 28;
FCustomThumb       := False;
FCustomActiveTrack := False;
FCustomTrack       := False;
FTrackFill         := 0;
FThumbCenter     := PointF(0, 0);
FSpringEngine    := TNeoSpringMotion.Create(Self);
FTextSettings    := TNeoTextDefinitions.Create(nil);
{ Mesmos defaults de TNeoIconTextButton (Inter / 14 / Black já vêm de TNeoTextDefinitions). }
FTextSettings.PropFontSize   := 14;
FTextSettings.PropFontFamily := 'Inter';
FTextSettings.PropHorzAlign  := TTextAlign.Center;
FTextSettings.PropVertAlign  := TTextAlign.Center;
FTextSettings.OnChanged      := TextDefChanged;
FPaint := TSkPaint.Create;
FPaint.AntiAlias := True;

PropWidth  := 180;
PropHeight := 40;
UseThemeBackground(False);
UseThemeBorder(False);
UseThemeShadows(False);
Background.None.BorderNone.Done;
SetRole(TNeoRole.nrPrimary);
TouchMode.Manual;
{ Via ApplyTheme: respeita Theme.Ignore como IconTextButton. }
ApplyTheme;
DefineLayout;
end;

destructor TNeoPillSelect.Destroy;
begin
if FPointerDown then
   TouchManager.ReleaseTouchCapture(Self);
FSpringEngine := nil;
FTextSettings.Free;
FValues.Free;
inherited;
end;

function TNeoPillSelect.GetPropValue: String;
begin
if (FIndex >= 0) and (FIndex < FValues.Count) then
   Result := FValues[FIndex].Value
else
   Result := '';
end;

function TNeoPillSelect.GetPropTitle: String;
begin
Result := CurrentTitle;
end;

function TNeoPillSelect.CurrentTitle: String;
begin
if (FIndex >= 0) and (FIndex < FValues.Count) then
   begin
   if FValues[FIndex].TitleLoc.HasTranslations then
      Result := FValues[FIndex].TitleLoc.Resolve
   else
      Result := FValues[FIndex].Title;
   end
else
   Result := '';
end;

procedure TNeoPillSelect.EnsureSpring;
var
   LSpec: TNeoSpringSpec;
begin
if FIsEngineSetup then Exit;
if (TNeoThemeManager.Instance.Theme <> nil) then
   begin
   LSpec := TNeoThemeManager.Instance.Theme.Motion.Expressive.FastSpatial;
   FSpringEngine.Setup(LSpec.Stiffness, LSpec.Damping, 1.0);
   end
else
   FSpringEngine.Setup(400.0, 22.0, 1.0);
FIsEngineSetup := True;
end;

function TNeoPillSelect.ClampIndex(const aIndex: Integer): Integer;
begin
if FValues.Count = 0 then
   Exit(0);
Result := EnsureRange(aIndex, 0, FValues.Count - 1);
end;

function TNeoPillSelect.ResolvedColor(const aItem: TNeoPillSelectValue): TAlphaColor;
begin
if aItem.Color <> 0 then
   Result := aItem.Color
else
   Result := FColorActiveTrack;
end;

function TNeoPillSelect.ColorAt(const aPos: Single): TAlphaColor;
var
   LFloor : Integer;
   LCeil  : Integer;
   LFrac  : Single;
   LMax   : Integer;
begin
if FValues.Count = 0 then
   Exit(FColorActiveTrack);
LMax := FValues.Count - 1;
LFloor := EnsureRange(Trunc(aPos), 0, LMax);
LCeil  := EnsureRange(LFloor + 1, 0, LMax);
LFrac  := EnsureRange(aPos - LFloor, 0, 1);
Result := TNeoColors.Blend(ResolvedColor(FValues[LCeil]), ResolvedColor(FValues[LFloor]), LFrac);
end;

function TNeoPillSelect.WidestLegendWidth: Single;
var
   LPara     : ISkParagraph;
   LSaved    : String;
   LNotify   : TNotifyEvent;
   LWidth    : Single;
   LEstimate : Single;
   LSize     : Single;
   I         : Integer;
begin
{ A medida do Skia pode voltar 0 fora do paint. Sem um piso pelo texto,
  a cápsula (Align Top, largura do pai) come a linha e a legenda fica sem faixa. }
Result := 0;
if (FTextSettings = nil) or (FValues.Count = 0) then
   Exit;
LSize   := Max(8, FTextSettings.PropFontSize);
LSaved  := FTextSettings.PropText;
LNotify := FTextSettings.OnChanged;
FTextSettings.OnChanged := nil;
try
   for I := 0 to FValues.Count - 1 do
      begin
      if FValues[I].Title = '' then
         Continue;
      LEstimate := Length(FValues[I].Title) * LSize * 0.75;
      if LEstimate > Result then
         Result := LEstimate;
      FTextSettings.PropText := FValues[I].Title;
      LPara  := nil;
      LWidth := TNeoCoreText.MeasureCachedWidth(FTextSettings, LPara);
      if (LWidth > Result) and (LWidth < 2000) then
         Result := LWidth;
      end;
finally
   FTextSettings.PropText  := LSaved;
   FTextSettings.OnChanged := LNotify;
   end;
end;

function TNeoPillSelect.LegendLineHeight: Single;
var
   LPara : ISkParagraph;
begin
if FTextSettings = nil then
   Exit(0);
Result := FTextSettings.PropFontSize;
if FTextSettings.PropText = '' then
   Exit;
LPara  := nil;
Result := TNeoCoreText.MeasureCachedHeight(FTextSettings, LPara);
if Result < 1 then
   Result := FTextSettings.PropFontSize;
end;

function TNeoPillSelect.ThumbRadius: Single;
begin
Result := Max(2, (FThumbSize - 4) * 0.5 * FThumbPulse);
end;

procedure TNeoPillSelect.DefineLayout;
var
   LPad    : Single;
   LGap    : Single;
   LTrackW : Single;
   LTrackH : Single;
begin
{ TrackWidth/TrackHeight > 0 fixam a cápsula e a legenda fica com o resto.
  Em Left/Right com largura automática, o título mais longo reserva a faixa
  e a cápsula ocupa o que sobra — senão ela come a linha inteira. }
if FTextSettings = nil then
   Exit;

LPad := 4;
LGap := 8;

if FTrackHeight > 0 then
   LTrackH := Min(FTrackHeight, Max(8, PropHeight - (LPad * 2)))
else
   LTrackH := Max(8, PropHeight - (LPad * 2));

if FLegend in [pslTop, pslBottom] then
   LTrackH := Min(LTrackH, Max(8, PropHeight - (LPad * 2) - LGap - LegendLineHeight));

if FTrackWidth > 0 then
   LTrackW := Min(FTrackWidth, Max(8, PropWidth - (LPad * 2)))
else if FLegend in [pslLeft, pslRight] then
   { Cápsula cede a largura do título. O resto da linha (Align Top) é a legenda. }
   LTrackW := Max(LTrackH, PropWidth - (LPad * 2) - LGap - WidestLegendWidth)
else
   LTrackW := Max(40, PropWidth - (LPad * 2));

case FLegend of
   pslNone:
      begin
      { Sem legenda: cápsula no centro e nenhum alvo de toque. }
      FTrackRect := RectF(
         (PropWidth - LTrackW) * 0.5,
         (PropHeight - LTrackH) * 0.5,
         (PropWidth - LTrackW) * 0.5 + LTrackW,
         (PropHeight - LTrackH) * 0.5 + LTrackH);
      FLegendRect := TRectF.Empty;
      end;

   pslLeft:
      begin
      { Track colado à direita. }
      FTrackRect                  := RectF(PropWidth - LPad - LTrackW, (PropHeight - LTrackH) * 0.5, PropWidth - LPad, (PropHeight - LTrackH) * 0.5 + LTrackH);
      FLegendRect                 := RectF(0, 0, Max(0, FTrackRect.Left - LGap), PropHeight);
      FTextSettings.PropHorzAlign := TTextAlign.Leading;
      FTextSettings.PropVertAlign := TTextAlign.Center;
      end;

   pslRight:
      begin
      { Track colado à esquerda. }
      FTrackRect                  := RectF(LPad, (PropHeight - LTrackH) * 0.5, LPad + LTrackW, (PropHeight - LTrackH) * 0.5 + LTrackH);
      FLegendRect                 := RectF(Min(PropWidth, FTrackRect.Right + LGap), 0, PropWidth, PropHeight);
      FTextSettings.PropHorzAlign := TTextAlign.Leading;
      FTextSettings.PropVertAlign := TTextAlign.Center;
      end;

   pslTop:
      begin
      { Track colado embaixo. }
      FTrackRect                  := RectF((PropWidth - LTrackW) * 0.5, PropHeight - LPad - LTrackH, (PropWidth - LTrackW) * 0.5 + LTrackW, PropHeight - LPad);
      FLegendRect                 := RectF(0, 0, PropWidth, Max(0, FTrackRect.Top - LGap));
      FTextSettings.PropHorzAlign := TTextAlign.Center;
      FTextSettings.PropVertAlign := TTextAlign.Center;
      end;

   pslBottom:
      begin
      { Track colado em cima. }
      FTrackRect                  := RectF((PropWidth - LTrackW) * 0.5, LPad, (PropWidth - LTrackW) * 0.5 + LTrackW, LPad + LTrackH);
      FLegendRect                 := RectF(0, Min(PropHeight, FTrackRect.Bottom + LGap), PropWidth, PropHeight);
      FTextSettings.PropHorzAlign := TTextAlign.Center;
      FTextSettings.PropVertAlign := TTextAlign.Center;
      end;
end;

{ Igual ao checkbox pill: o corpo da bolinha é a altura da cápsula. O traço fica 2px para dentro. }
FThumbSize := FTrackRect.Height;
ApplyVisualFromSpring(FSpringPos);
FLaidOut := True;
end;

procedure TNeoPillSelect.ApplyVisualFromSpring(const aPos: Single);
var
   LTravel : Single;
   LCount  : Integer;
begin
FSpringPos := aPos;
LCount := FValues.Count;
if LCount <= 0 then
   begin
   FTrackFill   := FColorActiveTrack;
   FThumbCenter := PointF(
      FTrackRect.Left + FTrackRect.Width * 0.5,
      FTrackRect.Top + FTrackRect.Height * 0.5);
   InvalidateControl;
   Exit;
   end;

FTrackFill := ColorAt(aPos);
LTravel := Max(0, FTrackRect.Width - FThumbSize);
if LCount = 1 then
   FThumbCenter.X := FTrackRect.Left + FTrackRect.Width * 0.5
else
   FThumbCenter.X := FTrackRect.Left + (FThumbSize * 0.5) +
      (LTravel / (LCount - 1)) * EnsureRange(aPos, 0, LCount - 1);
FThumbCenter.Y := FTrackRect.Top + FTrackRect.Height * 0.5;
InvalidateControl;
end;

procedure TNeoPillSelect.FireChange;
begin
if Assigned(FOnChange) then
   FOnChange(Self);
if Assigned(FOnChangeProc) then
   FOnChangeProc();
if Assigned(FOnChangeProcObj) then
   FOnChangeProcObj(Self);
end;

procedure TNeoPillSelect.StartLegendCrossfade(const aNewTitle: String);
begin
if SameText(aNewTitle, FLegendTitle) and not FLegendFading then
   Exit;
FPendingTitle  := aNewTitle;
FLegendFading  := True;
TNeoAnimator.Setup
   .StartFrom(FLegendOpacity)
   .FinishAt(0)
   .Duration(0.12)
   .AnimateFloat(
      procedure(aID: Integer; aVal: Single)
      begin
      FLegendOpacity := aVal;
      InvalidateControl;
      end)
   .OnFinish(
      procedure
      begin
      FLegendTitle := FPendingTitle;
      FParagraph := nil;
      FTextSettings.PropText := FLegendTitle;
      TNeoAnimator.Setup
         .StartFrom(0)
         .FinishAt(1)
         .Duration(0.16)
         .AnimateFloat(
            procedure(aID: Integer; aVal: Single)
            begin
            FLegendOpacity := aVal;
            InvalidateControl;
            end)
         .OnFinish(
            procedure
            begin
            FLegendFading := False;
            end)
         .Start;
      end)
   .Start;
end;

procedure TNeoPillSelect.SetIndexInternal(const aIndex: Integer; const aAnimate: Boolean; const aNotify: Boolean);
var
   LIndex   : Integer;
   LChanged : Boolean;
   LTitle   : String;
begin
LIndex   := ClampIndex(aIndex);
LChanged := LIndex <> FIndex;
if LChanged then
   begin
   FIndex := LIndex;
   LTitle := CurrentTitle;
   if FLegendTitle = '' then
      begin
      FLegendTitle := LTitle;
      FTextSettings.PropText := LTitle;
      FLegendOpacity := 1;
      end
   else
      StartLegendCrossfade(LTitle);
   end;

EnsureSpring;
if aAnimate and FLaidOut and (FValues.Count > 0) then
   FSpringEngine.AnimateTo(FIndex)
else
   begin
   FSpringEngine.Reset(FIndex);
   ApplyVisualFromSpring(FIndex);
   end;

if LChanged and aNotify then
   FireChange;
end;

function TNeoPillSelect.PointToContinuousIndex(const aX: Single): Single;
var
   LLocalX : Single;
   LTravel : Single;
   LCount  : Integer;
begin
LCount := FValues.Count;
if LCount <= 1 then
   Exit(0);
LLocalX := aX - FTrackRect.Left - (FThumbSize * 0.5);
LTravel := Max(1, FTrackRect.Width - FThumbSize);
Result := EnsureRange(LLocalX / LTravel, 0, 1) * (LCount - 1);
end;

function TNeoPillSelect.NearestIndex(const aPos: Single): Integer;
begin
Result := ClampIndex(Round(aPos));
end;

procedure TNeoPillSelect.BeginPointer(const aX, aY: Single; const aOnLegend: Boolean);
begin
FPointerDown := True;
FDragMoved   := False;
FOnLegend    := aOnLegend;
FDownX       := aX;
FDownY       := aY;
TouchManager.SetTouchCapture(Self);
end;

procedure TNeoPillSelect.CycleNext;
var
   LNext : Integer;
begin
if FValues.Count = 0 then Exit;
LNext := (FIndex + 1) mod FValues.Count;
SetIndexInternal(LNext, True, True);
end;

procedure TNeoPillSelect.UpdateDiscreteDrag(const aX, aY: Single);
const
   CDragThreshold = 8.0;
var
   LTarget : Integer;
begin
if not FPointerDown then Exit;
{ Arraste na legenda não move o pill — só o tap cicla. }
if FOnLegend then
   begin
   if (Abs(aX - FDownX) >= CDragThreshold) or (Abs(aY - FDownY) >= CDragThreshold) then
      FDragMoved := True;
   Exit;
   end;

if not FDragMoved then
   begin
   if (Abs(aX - FDownX) < CDragThreshold) and (Abs(aY - FDownY) < CDragThreshold) then
      Exit;
   FDragMoved := True;
   end;

LTarget := NearestIndex(PointToContinuousIndex(aX));
if LTarget <> FIndex then
   SetIndexInternal(LTarget, True, True);
end;

procedure TNeoPillSelect.EndPointer(const aX, aY: Single; const aCommit: Boolean);
begin
if not FPointerDown then Exit;
FPointerDown := False;
TouchManager.ReleaseTouchCapture(Self);

if not aCommit then
   begin
   EnsureSpring;
   FSpringEngine.AnimateTo(FIndex);
   FDragMoved := False;
   FOnLegend  := False;
   Exit;
   end;

if FOnLegend then
   begin
   { Tap na legenda: +1 com wrap (último → 0). Arraste na legenda: ignora. }
   if not FDragMoved then
      CycleNext;
   end
else if not FDragMoved then
   begin
   { Tap no track: ±1 em relação à bolinha (clamp, sem wrap). }
   if aX >= FThumbCenter.X then
      SetIndexInternal(FIndex + 1, True, True)
   else
      SetIndexInternal(FIndex - 1, True, True);
   end
else
   begin
   { Já hopou nos índices durante o drag; assenta o spring. }
   EnsureSpring;
   FSpringEngine.AnimateTo(FIndex);
   end;
FDragMoved := False;
FOnLegend  := False;
end;

procedure TNeoPillSelect.OnSpringPhysicsChanged(const aValue: Single);
begin
ApplyVisualFromSpring(aValue);
end;

procedure TNeoPillSelect.OnSpringPhysicsStopped;
begin
FThumbPulse := 1.08;
InvalidateControl;
TNeoAnimator.Setup
   .StartFrom(1.08)
   .FinishAt(1.0)
   .Duration(0.18)
   .Interpolation.Back
   .AnimateFloat(
      procedure(aID: Integer; aVal: Single)
      begin
      FThumbPulse := aVal;
      InvalidateControl;
      end)
   .Start;
end;

procedure TNeoPillSelect.Resize;
begin
inherited;
DefineLayout;
end;

procedure TNeoPillSelect.ApplyDefaultColors;
begin
inherited ApplyDefaultColors;
{ Pode ser chamado no inherited Create (antes de FTextSettings existir). }
if FTextSettings = nil then
   Exit;
FTextSettings.PropFontColor := TAlphaColors.Null;
end;

procedure TNeoPillSelect.ApplyThemeColors;
var
   LRoleDef : TNeoRoleDefinition;
   LPill    : TNeoTrackVisualSpec;
begin
inherited ApplyThemeColors;
{ Pode ser chamado no inherited Create (antes de FTextSettings existir). }
if FTextSettings = nil then
   Exit;
FUseThemeBackground := False;
FBgColor := TAlphaColors.Null;

LRoleDef := NeoTheme.ActiveRole(FRole);
LPill    := LRoleDef.Bars.PillSelect;

if not FCustomActiveTrack then
   begin
   if LPill.ActiveTrackColor <> TAlphaColors.Null then
      FColorActiveTrack := LPill.ActiveTrackColor
   else
      FColorActiveTrack := $FFF1F5F9;
   end;

if not FCustomTrack then
   begin
   if LPill.TrackColor <> TAlphaColors.Null then
      FColorTrack := LPill.TrackColor
   else
      FColorTrack := $FF94A3B8;
   end;

if not FCustomThumb then
   begin
   if LPill.ThumbColor <> TAlphaColors.Null then
      FColorThumb := LPill.ThumbColor
   else
      FColorThumb := NeoTheme.ActiveRole(TNeoRole.nrAccent).Buttons.Normal.Background.Color;
   end;

if FTrackFill = 0 then
   FTrackFill := FColorActiveTrack;

{ A cápsula contém a bolinha. Espessura fina de trackbar (< 18px) não achata o pill. }
if FTrackHeight = 28 then
   begin
   if LPill.TrackThickness >= 18 then
      FTrackHeight := LPill.TrackThickness;
   end;

FTextSettings.ApplyThemeFont(LRoleDef.Typography.Body);
if (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) and (not FTextSettings.PropThemeColorLocked) then
   FTextSettings.PropFontColor := TNeoNeu.ActiveTokens.TextPrimary;
if FLaidOut then
   DefineLayout;
end;

procedure TNeoPillSelect.PaintBackground(const aCanvas: ISkCanvas);
var
   I       : Integer;
   LCount  : Integer;
   LTravel : Single;
   LCx     : Single;
   LCy     : Single;
   LRadius : Single;
   LFill   : TAlphaColor;
begin
inherited;
if (FTrackRect.Width <= 0) or (FTrackRect.Height <= 0) then
   Exit;

{ Fundo: cápsula (tracker) com ActiveTrackColor. }
LRadius := FTrackRect.Height * 0.5;
if NeoTheme.Style = TNeoThemeStyle.tsNeumorphism then
   begin
   TNeoNeu.DrawInsetRect(aCanvas, FTrackRect, LRadius, TNeoNeuDepth.ndDeep);
   LCount := FValues.Count;
   if LCount >= 2 then
      begin
      LTravel := Max(0, FTrackRect.Width - FThumbSize);
      LCy     := FTrackRect.Top + FTrackRect.Height * 0.5;
      for I := 0 to LCount - 1 do
         begin
         LCx := FTrackRect.Left + (FThumbSize * 0.5) + (LTravel / (LCount - 1)) * I;
         if Abs(LCx - FThumbCenter.X) < (FThumbSize * 0.35) then
            Continue;
         TNeoNeu.DrawGrooveBead(aCanvas, PointF(LCx, LCy), 3.0);
         end;
      end;
   Exit;
   end;

if FTrackFill <> 0 then
   LFill := FTrackFill
else
   LFill := FColorActiveTrack;
FPaint.Style := TSkPaintStyle.Fill;
FPaint.Color := LFill;
aCanvas.DrawRoundRect(FTrackRect, LRadius, LRadius, FPaint);

{ Bolinhas que marcam os pontos de parada com TrackColor. }
LCount := FValues.Count;
if LCount < 2 then
   Exit;
LTravel := Max(0, FTrackRect.Width - FThumbSize);
LCy     := FTrackRect.Top + FTrackRect.Height * 0.5;
FPaint.Color := FColorTrack;
for I := 0 to LCount - 1 do
   begin
   LCx := FTrackRect.Left + (FThumbSize * 0.5) + (LTravel / (LCount - 1)) * I;
   if Abs(LCx - FThumbCenter.X) < (FThumbSize * 0.35) then
      Continue;
   aCanvas.DrawCircle(LCx, LCy, 2.4, FPaint);
   end;
end;

procedure TNeoPillSelect.PaintMidground(const aCanvas: ISkCanvas);
var
   LBallR     : Single;
   LDotClr    : TAlphaColor;
   LClipRRect : ISkRoundRect;
begin
inherited;
if (FTrackRect.Width <= 0) or (FThumbSize <= 0) then
   Exit;

if NeoTheme.Style = TNeoThemeStyle.tsNeumorphism then
   begin
   LBallR := Max(4.0, (FTrackRect.Height * 0.5) - 3.0);
   if (FIndex >= 0) and (FIndex < FValues.Count) and (FValues[FIndex].Color <> TAlphaColors.Null) then
      LDotClr := FValues[FIndex].Color
   else
      LDotClr := TNeoNeu.ActiveAccentColor;

   LClipRRect := TSkRoundRect.Create(FTrackRect, FTrackRect.Height * 0.5, FTrackRect.Height * 0.5);
   aCanvas.Save;
   try
      aCanvas.ClipRoundRect(LClipRRect, TSkClipOp.Intersect, True);
      TNeoNeu.DrawRaisedSphere(aCanvas, FThumbCenter, LBallR, LDotClr, True);
   finally
      aCanvas.Restore;
      end;
   Exit;
   end;

{ Meio: indicador com animação de viagem / pulse. }
FPaint.Style := TSkPaintStyle.Fill;
FPaint.Color := FColorThumb;
aCanvas.DrawCircle(FThumbCenter.X, FThumbCenter.Y, ThumbRadius, FPaint);
end;

procedure TNeoPillSelect.PaintForeground(const aCanvas: ISkCanvas);
begin
inherited;
if not FLegendFading then
   FLegendTitle := CurrentTitle;
{ Topo: legenda do valor selecionado — DrawCachedText evita CreateParagraph a cada frame. }
if (FLegend <> pslNone) and (FLegendTitle <> '') then
   begin
   if FTextSettings.PropText <> FLegendTitle then
      FTextSettings.PropText := FLegendTitle;
   TNeoCoreText.DrawCachedText(aCanvas, FTextSettings, FLegendRect, FParagraph, FLegendOpacity);
   end;
end;

procedure TNeoPillSelect.MouseEvent(aType: TNeoTouchType; aX, aY: Single);
begin
if FPointerDown then
   begin
   case aType of
      TNeoTouchType.ttUp:
         begin
         EndPointer(aX, aY, True);
         inherited MouseEvent(aType, aX, aY);
         Exit;
         end;
      TNeoTouchType.ttCancel:
         begin
         EndPointer(aX, aY, False);
         Exit;
         end;
      TNeoTouchType.ttLeave:
         Exit;
   end;
   end;
inherited MouseEvent(aType, aX, aY);
end;

procedure TNeoPillSelect.MouseDown(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
begin
inherited;
if aButton <> TMouseButton.mbLeft then Exit;
if FValues.Count = 0 then Exit;
if FLegendRect.Contains(PointF(aX, aY)) then
   begin
   BeginPointer(aX, aY, True);
   Exit;
   end;
if not FTrackRect.Contains(PointF(aX, aY)) then Exit;
BeginPointer(aX, aY, False);
end;

procedure TNeoPillSelect.MouseMove(const aShift: TShiftState; const aX, aY: Single);
begin
inherited;
if FPointerDown then
   UpdateDiscreteDrag(aX, aY);
end;

procedure TNeoPillSelect.MouseUp(const aButton: TMouseButton; const aShift: TShiftState; const aX, aY: Single);
begin
inherited;
if FPointerDown then
   EndPointer(aX, aY, True);
end;

function TNeoPillSelect.AddValue(const aValue, aTitle: String; const aColor: TAlphaColor): TNeoPillSelect;
var
   LItem: TNeoPillSelectValue;
begin
LItem := Default(TNeoPillSelectValue);
LItem.Value := aValue;
LItem.Title := aTitle;
LItem.Color := aColor;
FValues.Add(LItem);
if FValues.Count = 1 then
   begin
   FIndex := 0;
   FLegendTitle := aTitle;
   FTextSettings.PropText := aTitle;
   FSpringEngine.Reset(0);
   end;
DefineLayout;
Result := Self;
end;

function TNeoPillSelect.AddValue(const aValue: String; const aTitles: array of TNeoLangText; const aColor: TAlphaColor): TNeoPillSelect;
var
   LItem: TNeoPillSelectValue;
begin
LItem := Default(TNeoPillSelectValue);
LItem.Value := aValue;
LItem.TitleLoc.SetMany(aTitles);
LItem.Title := LItem.TitleLoc.Resolve;
LItem.Color := aColor;
FValues.Add(LItem);
if FValues.Count = 1 then
   begin
   FIndex := 0;
   FLegendTitle := LItem.Title;
   FTextSettings.PropText := LItem.Title;
   FSpringEngine.Reset(0);
   end;
DefineLayout;
Result := Self;
end;

function TNeoPillSelect.ClearValues: TNeoPillSelect;
begin
FValues.Clear;
FIndex := 0;
FSpringPos := 0;
FLegendTitle := '';
FTextSettings.PropText := '';
FSpringEngine.Reset(0);
DefineLayout;
Result := Self;
end;

function TNeoPillSelect.Index(const aValue: Integer): TNeoPillSelect;
begin
SetIndexInternal(aValue, FLaidOut and (FValues.Count > 0), True);
Result := Self;
end;

function TNeoPillSelect.Value(const aValue: String): TNeoPillSelect;
var
   I: Integer;
begin
for I := 0 to FValues.Count - 1 do
   if SameText(FValues[I].Value, aValue) then
      begin
      SetIndexInternal(I, FLaidOut, True);
      Break;
      end;
Result := Self;
end;

procedure TNeoPillSelect.ApplyLegend(aValue : TNeoPillSelectLegend);
begin
FLegend := aValue;
DefineLayout;
end;

function TNeoPillSelect.Legend: TNeoPillSelectLegendPicker<TNeoPillSelect>;
begin
Result := TNeoPillSelectLegendPicker<TNeoPillSelect>.Create(
   procedure(aValue : TNeoPillSelectLegend)
   begin
   Self.ApplyLegend(aValue);
   end, Self);
end;

constructor TNeoPillSelectLegendPicker<T>.Create(aApply : TProc<TNeoPillSelectLegend>; aBack : T);
begin
inherited Create;
FApply := aApply;
FBack  := aBack;
end;

function TNeoPillSelectLegendPicker<T>.Pick(aValue : TNeoPillSelectLegend) : T;
begin
if Assigned(FApply) then
   FApply(aValue);
Result := FBack;
Free;
end;

function TNeoPillSelectLegendPicker<T>.Top : T;
begin
Result := Pick(pslTop);
end;

function TNeoPillSelectLegendPicker<T>.Bottom : T;
begin
Result := Pick(pslBottom);
end;

function TNeoPillSelectLegendPicker<T>.Left : T;
begin
Result := Pick(pslLeft);
end;

function TNeoPillSelectLegendPicker<T>.Right : T;
begin
Result := Pick(pslRight);
end;

function TNeoPillSelectLegendPicker<T>.None : T;
begin
Result := Pick(pslNone);
end;

function TNeoPillSelect.Text: TNeoTextDefBuilder<TNeoPillSelect>;
begin
Result := TNeoTextDefBuilder<TNeoPillSelect>.Create(Self, FTextSettings);
end;

function TNeoPillSelect.Theme: TNeoThemeDefBuilder<TNeoPillSelect>;
begin
Result := TNeoThemeDefBuilder<TNeoPillSelect>.Create(Self);
end;

function TNeoPillSelect.Theme(const aName : String): TNeoPillSelect;
begin
Result := TNeoPillSelect(Inherited Theme(aName));
end;

Function TNeoPillSelect.Role : TNeoRoleBuilder<TNeoPillSelect>;
Begin
Result := TNeoRoleBuilder<TNeoPillSelect>.Create(Self);
End;

procedure TNeoPillSelect.TextDefChanged(Sender: TObject);
begin
FParagraph := nil;
InvalidateControl;
end;

function TNeoPillSelect.IndicatorColor(const aValue: TAlphaColor): TNeoPillSelect;
begin
FCustomThumb := True;
FColorThumb  := aValue;
InvalidateControl;
Result := Self;
end;

function TNeoPillSelect.ColorThumb(const aValue: TAlphaColor): TNeoPillSelect;
begin
Result := IndicatorColor(aValue);
end;

function TNeoPillSelect.ColorActiveTrack(const aValue: TAlphaColor): TNeoPillSelect;
begin
FCustomActiveTrack := True;
FColorActiveTrack  := aValue;
ApplyVisualFromSpring(FSpringPos);
Result := Self;
end;

function TNeoPillSelect.ActiveTrackColor(const aValue: TAlphaColor): TNeoPillSelect;
begin
Result := ColorActiveTrack(aValue);
end;

function TNeoPillSelect.ColorTrack(const aValue: TAlphaColor): TNeoPillSelect;
begin
FCustomTrack := True;
FColorTrack  := aValue;
InvalidateControl;
Result := Self;
end;

function TNeoPillSelect.OnChange(const aValue: TNotifyEvent): TNeoPillSelect;
begin
FOnChange := aValue;
Result := Self;
end;

function TNeoPillSelect.OnChange(const aValue: TProc): TNeoPillSelect;
begin
FOnChangeProc := aValue;
Result := Self;
end;

function TNeoPillSelect.OnChange(const aValue: TProc<TObject>): TNeoPillSelect;
begin
FOnChangeProcObj := aValue;
Result := Self;
end;

function TNeoPillSelect.TrackWidth(const aValue: Single): TNeoPillSelect;
begin
FTrackWidth := Max(0, aValue);
DefineLayout;
Result := Self;
end;

function TNeoPillSelect.TrackHeight(const aValue: Single): TNeoPillSelect;
begin
FTrackHeight := Max(0, aValue);
DefineLayout;
Result := Self;
end;

end.
