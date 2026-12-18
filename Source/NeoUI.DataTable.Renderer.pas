{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Renderizador 100% Skia (Material Design 3) para o TNeoDataTable:
  - Banded Headers (2 níveis) + Sort Arrows + Resize dividers
  - Colunas Pinned Left / Right com sombra de elevação
  - 16 tipos nativos de célula (Text, Number, Currency, Percent, Date, DateTime,
    Badge, Checkbox, Switch, Progress, Avatar, Icon, Actions, Rating, Link, Sparkline)
  - TreeGrid multi-nível com indentação, chevron vetorial e linhas-guia
  - Sticky-Push de cabeçalhos em seções com Schemas diferentes
  - Rodapé Totalizador fixo (Sticky Summary Footer)
  - Hover Card / Tooltip rico flutuante
*******************************************************************************}
Unit NeoUI.DataTable.Renderer;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.DataTable.Types,
   NeoUI.DataTable.Engine;

Type
   TNeoTablePalette = Record
      SurfaceBg         : TAlphaColor;
      HeaderBg          : TAlphaColor;
      BandBg            : TAlphaColor;
      StripedBg         : TAlphaColor;
      HoverBg           : TAlphaColor;
      SelectedBg        : TAlphaColor;
      FooterBg          : TAlphaColor;
      BorderColor       : TAlphaColor;
      HeaderText        : TAlphaColor;
      CellText          : TAlphaColor;
      SubText           : TAlphaColor;
      PrimaryColor      : TAlphaColor;
      BadgeBg           : TAlphaColor;
      BadgeText         : TAlphaColor;
      BadgeBorder       : TAlphaColor;
      SectionBannerBg   : TAlphaColor;
      SectionBannerText : TAlphaColor;
      TooltipBg         : TAlphaColor;
      TooltipBorder     : TAlphaColor;
      TreeLineColor     : TAlphaColor;
      Class Function LightM3 : TNeoTablePalette; Static;
      Class Function DarkM3 : TNeoTablePalette; Static;
      Class Function FromTheme(Const aRole : TNeoRole = TNeoRole.nrPrimary) : TNeoTablePalette; Static;
   End;

   TNeoTableDrawTools = Class
   Public
      Fill         : ISkPaint;
      Stroke       : ISkPaint;
      Path         : ISkPathBuilder;
      Clip         : ISkRoundRect;
      ShadowLeft   : ISkShader;
      ShadowRight  : ISkShader;
      SoftBlur     : ISkMaskFilter;
      MetricId     : Integer;
      Ascent       : Single;
      Descent      : Single;
      Constructor Create;
      Procedure SetFill(Const aColor : TAlphaColor);
      Procedure SetStroke(Const aColor : TAlphaColor; Const aWidth : Single;
         Const aCap : TSkStrokeCap = TSkStrokeCap.Butt);
      Procedure UseFont(Const aFont : ISkFont; Const aFontId : Integer);
   End;

   TNeoTableRenderContext = Record
      Canvas           : ISkCanvas;
      Tools            : TNeoTableDrawTools;
      Bounds           : TRectF;
      Palette          : TNeoTablePalette;
      FontFamily       : String;
      FontSize         : Single;
      HeaderFontSize   : Single;
      RowHeight        : Single;
      BaseHeaderHeight : Single;
      FooterHeight     : Single;
      TreeIndent       : Single;
      Striped          : Boolean;
      ShowGridLines    : Boolean;
      ShowTreeLines    : Boolean;
      ShowFooter       : Boolean;
      ScrollY          : Single;
      PaintStamp   : Integer;
      HoverRow         : TNeoTableRow;
      HoverCol         : TNeoTableColumn;
      OnCellStyle      : TNeoTableCellStyleEvent;
      OnSummary        : TNeoTableSummaryEvent;
   End;

   TNeoTableRenderer = Class
   Private
      Class Function  MakeFont(Const aFamily : String; aSize : Single; aBold : Boolean; aItalic : Boolean = False) : ISkFont; Static;
      Class Function  FontKey(Const aSize : Single; Const aBold, aItalic : Boolean) : Integer; Static;
      Class Function  EllipsizeText(Const aFont : ISkFont; Const aText : String; aMaxWidth : Single) : String; Static;
      Class Procedure DrawAlignedText(Const aCtx : TNeoTableRenderContext; Const aRect : TRectF;
         Const aText : String; Const aFont : ISkFont; Const aFontId : Integer; aColor : TAlphaColor;
         aAlign : TNeoTableAlign; aPadX : Single = 10; aRow : TNeoTableRow = Nil;
         aCol : TNeoTableColumn = Nil); Static;
      Class Procedure DrawIconCentered(Const aCtx : TNeoTableRenderContext; Const aRect : TRectF;
         Const aIconName : String; aColor : TAlphaColor; aScale : Single = 0.62); Static;
      Class Procedure DrawChevron(Const aCtx : TNeoTableRenderContext; Const aRect : TRectF;
         aExpanded : Boolean; aColor : TAlphaColor); Static;
      Class Procedure DrawCellContent(Const aCtx : TNeoTableRenderContext;
         Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn;
         Const aRect : TRectF; aIsFirstCol : Boolean); Static;
      Class Procedure DrawPinnedShadow(Const aCtx : TNeoTableRenderContext;
         aX, aTop, aHeight : Single; aLeftSide : Boolean); Static;
   Public
      Class Procedure DrawBodyShadows(Const aCtx : TNeoTableRenderContext;
         aSchema : TNeoTableSchema; aClipBottom : Single); Static;
      Class Procedure DrawSchemaHeader(Const aCtx : TNeoTableRenderContext;
         aSchema : TNeoTableSchema; aTopY : Single); Static;
      Class Procedure DrawSectionBanner(Const aCtx : TNeoTableRenderContext;
         aSec : TNeoTableSection; aTopY, aHeight : Single); Static;
      Class Procedure DrawRow(Const aCtx : TNeoTableRenderContext;
         aSchema : TNeoTableSchema; aRow : TNeoTableRow; aOrderInSec : Integer;
         aTopY, aHeight : Single); Static;
      Class Procedure DrawSummaryFooter(Const aCtx : TNeoTableRenderContext;
         aEngine : TNeoTableEngine; aSchema : TNeoTableSchema; aSectionIdx : Integer;
         aTopY : Single); Static;
      Class Procedure DrawTooltipCard(Const aCtx : TNeoTableRenderContext;
         Const aTooltip : TNeoTableTooltipData; aAnchorX, aAnchorY : Single); Static;
   End;

Implementation

Uses
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.CoreIcon,
   NeoUI.Theme;

{ TNeoTableDrawTools }

Constructor TNeoTableDrawTools.Create;
Begin
Fill := TSkPaint.Create;
Fill.AntiAlias := True;
Fill.Style := TSkPaintStyle.Fill;
Stroke := TSkPaint.Create(TSkPaintStyle.Stroke);
Stroke.AntiAlias := True;
Path := TSkPathBuilder.Create;
Clip := TSkRoundRect.Create;
ShadowLeft := TSkShader.MakeGradientLinear(PointF(0, 0), PointF(6, 0), $24000000, $00000000);
ShadowRight := TSkShader.MakeGradientLinear(PointF(0, 0), PointF(6, 0), $00000000, $24000000);
SoftBlur := TSkMaskFilter.MakeBlur(TSkBlurStyle.Normal, 6);
MetricId := -1;
End;

Procedure TNeoTableDrawTools.SetFill(Const aColor : TAlphaColor);
Begin
Fill.Shader := Nil;
Fill.MaskFilter := Nil;
Fill.Style := TSkPaintStyle.Fill;
Fill.AntiAlias := True;
Fill.Color := aColor;
End;

Procedure TNeoTableDrawTools.SetStroke(Const aColor : TAlphaColor; Const aWidth : Single;
   Const aCap : TSkStrokeCap);
Begin
Stroke.Shader := Nil;
Stroke.Style := TSkPaintStyle.Stroke;
Stroke.PathEffect := Nil;
Stroke.AntiAlias := True;
Stroke.Color := aColor;
Stroke.StrokeWidth := aWidth;
Stroke.StrokeCap := aCap;
Stroke.StrokeJoin := TSkStrokeJoin.Miter;
End;

Procedure TNeoTableDrawTools.UseFont(Const aFont : ISkFont; Const aFontId : Integer);
Var
   LMetrics : TSkFontMetrics;
Begin
If MetricId = aFontId Then
   Exit;
aFont.GetMetrics(LMetrics);
Ascent := LMetrics.Ascent;
Descent := LMetrics.Descent;
MetricId := aFontId;
End;

Procedure EnsureTextSlot(Var aSlot : TNeoTableTextSlot; Const aFont : ISkFont;
   Const aSource : String; Const aFontId : Integer; Const aMaxW : Single);
Var
   LMax : Integer;
Begin
If (aSlot.FontId <> aFontId) Or (aSlot.Source <> aSource) Then
   Begin
   aSlot.Source := aSource;
   aSlot.FontId := aFontId;
   aSlot.RawWidth := aFont.MeasureText(aSource);
   aSlot.MaxW := -1;
   End;
LMax := Round(aMaxW * 4);
If aSlot.MaxW = LMax Then
   Exit;
aSlot.MaxW := LMax;
aSlot.Shown := TNeoTableRenderer.EllipsizeText(aFont, aSource, aMaxW);
If aSlot.Shown = aSource Then
   aSlot.ShownWidth := aSlot.RawWidth
Else
   aSlot.ShownWidth := aFont.MeasureText(aSlot.Shown);
End;

{ TNeoTablePalette }

Class Function TNeoTablePalette.LightM3 : TNeoTablePalette;
Begin
Result.SurfaceBg         := $FFFFFFFF;
Result.HeaderBg          := $FFF3F4F8;
Result.BandBg            := $FFECEEF5;
Result.StripedBg         := $FFFAFBFD;
Result.HoverBg           := $FFF1F5FB;
Result.SelectedBg        := $FFE4EAF7;
Result.FooterBg          := $FFF5F6FA;
Result.BorderColor       := $FFE2E6F0;
Result.HeaderText        := $FF1F2937;
Result.CellText          := $FF1E293B;
Result.SubText           := $FF64748B;
Result.PrimaryColor      := $FF3F51B5;
Result.BadgeBg           := $FFFEF3C7;
Result.BadgeText         := $FF92400E;
Result.BadgeBorder       := $FFFDE68A;
Result.SectionBannerBg   := $FFE8EEF8;
Result.SectionBannerText := $FF1E3A5F;
Result.TooltipBg         := $FFF8F9FD;
Result.TooltipBorder     := $FFD0D7E6;
Result.TreeLineColor     := $FFCBD5E1;
End;

Class Function TNeoTablePalette.DarkM3 : TNeoTablePalette;
Begin
Result.SurfaceBg         := $FF14171F;
Result.HeaderBg          := $FF1E222D;
Result.BandBg            := $FF242936;
Result.StripedBg         := $FF181C26;
Result.HoverBg           := $FF222838;
Result.SelectedBg        := $FF283450;
Result.FooterBg          := $FF1C202B;
Result.BorderColor       := $FF2E3546;
Result.HeaderText        := $FFE2E8F0;
Result.CellText          := $FFF1F5F9;
Result.SubText           := $FF94A3B8;
Result.PrimaryColor      := $FF7C93FF;
Result.BadgeBg           := $FF3B2F15;
Result.BadgeText         := $FFFDE68A;
Result.BadgeBorder       := $FF6B5322;
Result.SectionBannerBg   := $FF1F293D;
Result.SectionBannerText := $FFCBD5E1;
Result.TooltipBg         := $FF232836;
Result.TooltipBorder     := $FF3E475E;
Result.TreeLineColor     := $FF475569;
End;

Class Function TNeoTablePalette.FromTheme(Const aRole : TNeoRole) : TNeoTablePalette;
Var
   LRoleDef   : TNeoRoleDefinition;
   LAccentDef : TNeoRoleDefinition;
   LIsDark    : Boolean;
   LSurface   : TAlphaColor;
   LSecondary : TAlphaColor;
   LPrimary   : TAlphaColor;
   LDivider   : TAlphaColor;
   LTitleClr  : TAlphaColor;
   LBodyClr   : TAlphaColor;
   LCapClr    : TAlphaColor;
Begin
LIsDark    := NeoTheme.Mode = TNeoThemeMode.tmDark;
LRoleDef   := NeoTheme.ActiveRole(aRole);
LAccentDef := NeoTheme.ActiveRole(TNeoRole.nrAccent);

LSurface := LRoleDef.Panels.Primary.Background.Color;
If LSurface = TAlphaColors.Null Then
   LSurface := LRoleDef.Panels.Main.Background.Color;

LSecondary := LRoleDef.Panels.Secondary.Background.Color;
If LSecondary = TAlphaColors.Null Then
   LSecondary := LSurface;

LPrimary := LRoleDef.Bars.Progress.ActiveTrackColor;
If LPrimary = TAlphaColors.Null Then
   LPrimary := LAccentDef.Buttons.Normal.Background.Color;

LDivider := NeoTheme.Colors.Divider;
If LDivider = TAlphaColors.Null Then
   LDivider := LRoleDef.Panels.Primary.Background.BorderColor;

LTitleClr := LRoleDef.Typography.Title.Color;
LBodyClr  := LRoleDef.Typography.Subtitle.Color;
If LBodyClr = TAlphaColors.Null Then
   LBodyClr := LRoleDef.Typography.Body.Color;
LCapClr   := LRoleDef.Typography.Caption.Color;

Result.SurfaceBg    := LSurface;
Result.HeaderBg     := LSecondary;
Result.FooterBg     := LSecondary;
Result.BorderColor  := LDivider;
Result.HeaderText   := LTitleClr;
Result.CellText     := LBodyClr;
Result.SubText      := LCapClr;
Result.PrimaryColor := LPrimary;
Result.TooltipBg    := LSurface;
Result.TooltipBorder:= LDivider;

If LIsDark Then
   Begin
   Result.BandBg            := TNeoColors.Blend(LSecondary, LDivider, 0.30);
   Result.StripedBg         := TNeoColors.Blend(LSurface, LSecondary, 0.35);
   Result.HoverBg           := TNeoColors.Blend(LSurface, LPrimary, 0.14);
   Result.SelectedBg        := TNeoColors.Blend(LSurface, LPrimary, 0.24);
   Result.BadgeBg           := TNeoColors.Blend(LSurface, LPrimary, 0.26);
   Result.BadgeText         := LTitleClr;
   Result.BadgeBorder       := TNeoColors.Blend(LSurface, LPrimary, 0.45);
   Result.SectionBannerBg   := TNeoColors.Blend(LSurface, LPrimary, 0.20);
   Result.SectionBannerText := LTitleClr;
   Result.TreeLineColor     := TNeoColors.Blend(LDivider, LCapClr, 0.35);
   End
Else
   Begin
   Result.BandBg            := TNeoColors.Blend(LSecondary, LDivider, 0.35);
   Result.StripedBg         := TNeoColors.Blend(LSurface, LSecondary, 0.45);
   Result.HoverBg           := TNeoColors.Blend(LSurface, LPrimary, 0.06);
   Result.SelectedBg        := TNeoColors.Blend(LSurface, LPrimary, 0.12);
   Result.BadgeBg           := TNeoColors.Blend(LSurface, LPrimary, 0.12);
   Result.BadgeText         := LPrimary;
   Result.BadgeBorder       := TNeoColors.Blend(LSurface, LPrimary, 0.25);
   Result.SectionBannerBg   := TNeoColors.Blend(LSurface, LPrimary, 0.10);
   Result.SectionBannerText := LPrimary;
   Result.TreeLineColor     := TNeoColors.Blend(LDivider, LCapClr, 0.35);
   End;
End;

{ TNeoTableRenderer }

Class Function TNeoTableRenderer.MakeFont(Const aFamily : String; aSize : Single;
   aBold : Boolean; aItalic : Boolean) : ISkFont;
Var
   LWeight : TSkFontWeight;
   LSlant  : TSkFontSlant;
Begin
If aBold Then
   LWeight := TSkFontWeight.SemiBold
Else
   LWeight := TSkFontWeight.Normal;
If aItalic Then
   LSlant := TSkFontSlant.Italic
Else
   LSlant := TSkFontSlant.Upright;
Result := TNeoCoreControl.CachedFont(aFamily, aSize,
   TSkFontStyle.Create(LWeight, TSkFontWidth.Normal, LSlant),
   TSkFontEdging.SubpixelAntiAlias);
End;

Class Function TNeoTableRenderer.FontKey(Const aSize : Single; Const aBold, aItalic : Boolean) : Integer;
Begin
Result := Round(aSize * 10) + Ord(aBold) * 100000 + Ord(aItalic) * 200000;
End;

Class Function TNeoTableRenderer.EllipsizeText(Const aFont : ISkFont; Const aText : String;
   aMaxWidth : Single) : String;
Var
   LLow, LHigh, LMid : Integer;
   LCand             : String;
Begin
If (aText = '') Or (aMaxWidth <= 4) Then
   Exit('');
If aFont.MeasureText(aText) <= aMaxWidth Then
   Exit(aText);
LLow := 1;
LHigh := Length(aText);
Result := '';
While LLow <= LHigh Do
   Begin
   LMid := (LLow + LHigh) Div 2;
   LCand := Copy(aText, 1, LMid) + #$2026;
   If aFont.MeasureText(LCand) <= aMaxWidth Then
      Begin
      Result := LCand;
      LLow := LMid + 1;
      End
   Else
      LHigh := LMid - 1;
   End;
End;

Class Procedure TNeoTableRenderer.DrawAlignedText(Const aCtx : TNeoTableRenderContext; Const aRect : TRectF;
   Const aText : String; Const aFont : ISkFont; Const aFontId : Integer; aColor : TAlphaColor;
   aAlign : TNeoTableAlign; aPadX : Single; aRow : TNeoTableRow; aCol : TNeoTableColumn);
Var
   LMaxW    : Single;
   LShown   : String;
   LTextW   : Single;
   LSlot    : TNeoTableTextSlot;
Begin
If (aCtx.Tools = Nil) Or (aText = '') Then
   Exit;
LMaxW := aRect.Width - (aPadX * 2);
If LMaxW <= 4 Then
   Exit;

If (aRow <> Nil) And (aCol <> Nil) And (aCol.ColIndex >= 0) Then
   Begin
   If Length(aRow.TextSlots) <= aCol.ColIndex Then
      SetLength(aRow.TextSlots, aCol.ColIndex + 1);
   EnsureTextSlot(aRow.TextSlots[aCol.ColIndex], aFont, aText, aFontId, LMaxW);
   LShown := aRow.TextSlots[aCol.ColIndex].Shown;
   LTextW := aRow.TextSlots[aCol.ColIndex].ShownWidth;
   End
Else If aCol <> Nil Then
   Begin
   If (aCol.HeadFontId <> aFontId) Or (aCol.HeadSource <> aText) Or (aCol.HeadMaxW <> Round(LMaxW * 4)) Then
      Begin
      LSlot.Source := '';
      LSlot.FontId := 0;
      LSlot.MaxW := -1;
      EnsureTextSlot(LSlot, aFont, aText, aFontId, LMaxW);
      aCol.HeadSource := aText;
      aCol.HeadFontId := aFontId;
      aCol.HeadMaxW := Round(LMaxW * 4);
      aCol.HeadShown := LSlot.Shown;
      aCol.HeadWidth := LSlot.ShownWidth;
      End;
   LShown := aCol.HeadShown;
   LTextW := aCol.HeadWidth;
   End
Else
   Begin
   LSlot.Source := '';
   LSlot.FontId := 0;
   LSlot.MaxW := -1;
   EnsureTextSlot(LSlot, aFont, aText, aFontId, LMaxW);
   LShown := LSlot.Shown;
   LTextW := LSlot.ShownWidth;
   End;

If LShown = '' Then
   Exit;
aCtx.Tools.UseFont(aFont, aFontId);
aCtx.Tools.SetFill(aColor);
Case aAlign Of
   TNeoTableAlign.Center:
      aCtx.Canvas.DrawSimpleText(LShown,
         aRect.Left + (aRect.Width - LTextW) * 0.5,
         aRect.Top + (aRect.Height - (aCtx.Tools.Ascent + aCtx.Tools.Descent)) * 0.5,
         aFont, aCtx.Tools.Fill);
   TNeoTableAlign.Trailing:
      aCtx.Canvas.DrawSimpleText(LShown,
         aRect.Right - aPadX - LTextW,
         aRect.Top + (aRect.Height - (aCtx.Tools.Ascent + aCtx.Tools.Descent)) * 0.5,
         aFont, aCtx.Tools.Fill);
Else
   aCtx.Canvas.DrawSimpleText(LShown,
      aRect.Left + aPadX,
      aRect.Top + (aRect.Height - (aCtx.Tools.Ascent + aCtx.Tools.Descent)) * 0.5,
      aFont, aCtx.Tools.Fill);
   End;
End;

Class Procedure TNeoTableRenderer.DrawIconCentered(Const aCtx : TNeoTableRenderContext; Const aRect : TRectF;
   Const aIconName : String; aColor : TAlphaColor; aScale : Single);
Var
   LPath   : ISkPath;
   LBounds : TRectF;
   LTarget : Single;
   LS      : Single;
   LDx, LDy: Single;
Begin
If aCtx.Tools = Nil Then
   Exit;
LPath := TNeoIconRegistry.Instance.GetInternalPath(aIconName);
If LPath = Nil Then
   Exit;
LBounds := LPath.Bounds;
If (LBounds.Width <= 0.01) Or (LBounds.Height <= 0.01) Then
   Exit;

LTarget := Min(aRect.Width, aRect.Height) * aScale;
LS := Min(LTarget / LBounds.Width, LTarget / LBounds.Height);
LDx := aRect.Left + (aRect.Width - LBounds.Width * LS) * 0.5 - LBounds.Left * LS;
LDy := aRect.Top + (aRect.Height - LBounds.Height * LS) * 0.5 - LBounds.Top * LS;

aCtx.Tools.SetFill(aColor);
aCtx.Canvas.Save;
Try
   aCtx.Canvas.Translate(LDx, LDy);
   aCtx.Canvas.Scale(LS, LS);
   aCtx.Canvas.DrawPath(LPath, aCtx.Tools.Fill);
Finally
   aCtx.Canvas.Restore;
   End;
End;

Class Procedure TNeoTableRenderer.DrawChevron(Const aCtx : TNeoTableRenderContext; Const aRect : TRectF;
   aExpanded : Boolean; aColor : TAlphaColor);
Var
   LCx, LCy : Single;
   LR       : Single;
Begin
If (aCtx.Tools = Nil) Or (aCtx.Tools.Path = Nil) Then
   Exit;
LCx := aRect.CenterPoint.X;
LCy := aRect.CenterPoint.Y;
LR := 3.5;

aCtx.Tools.Path.Reset;
If aExpanded Then
   Begin
   aCtx.Tools.Path.MoveTo(LCx - LR, LCy - LR * 0.5);
   aCtx.Tools.Path.LineTo(LCx, LCy + LR * 0.7);
   aCtx.Tools.Path.LineTo(LCx + LR, LCy - LR * 0.5);
   End
Else
   Begin
   aCtx.Tools.Path.MoveTo(LCx - LR * 0.5, LCy - LR);
   aCtx.Tools.Path.LineTo(LCx + LR * 0.7, LCy);
   aCtx.Tools.Path.LineTo(LCx - LR * 0.5, LCy + LR);
   End;

aCtx.Tools.SetStroke(aColor, 1.6, TSkStrokeCap.Round);
aCtx.Tools.Stroke.StrokeJoin := TSkStrokeJoin.Round;
aCtx.Canvas.DrawPath(aCtx.Tools.Path.Detach, aCtx.Tools.Stroke);
End;

Class Procedure TNeoTableRenderer.DrawPinnedShadow(Const aCtx : TNeoTableRenderContext;
   aX, aTop, aHeight : Single; aLeftSide : Boolean);
Begin
If (aCtx.Tools = Nil) Or (aHeight <= 0) Then
   Exit;
aCtx.Tools.Fill.Style := TSkPaintStyle.Fill;
aCtx.Tools.Fill.AntiAlias := False;
aCtx.Canvas.Save;
Try
   If aLeftSide Then
      Begin
      aCtx.Tools.Fill.Shader := aCtx.Tools.ShadowLeft;
      aCtx.Canvas.Translate(aX, aTop);
      aCtx.Canvas.DrawRect(RectF(0, 0, 6, aHeight), aCtx.Tools.Fill);
      End
   Else
      Begin
      aCtx.Tools.Fill.Shader := aCtx.Tools.ShadowRight;
      aCtx.Canvas.Translate(aX - 6, aTop);
      aCtx.Canvas.DrawRect(RectF(0, 0, 6, aHeight), aCtx.Tools.Fill);
      End;
Finally
   aCtx.Canvas.Restore;
   aCtx.Tools.Fill.Shader := Nil;
   aCtx.Tools.Fill.AntiAlias := True;
   End;
End;

Class Procedure TNeoTableRenderer.DrawSchemaHeader(Const aCtx : TNeoTableRenderContext;
   aSchema : TNeoTableSchema; aTopY : Single);
Var
   LBandH     : Single;
   LColTopY   : Single;
   LTotalH    : Single;
   LFontBand  : ISkFont;
   LFontCol   : ISkFont;
   LRightEdge : Single;

   Procedure PaintBandRect(Const aRect : TRectF; Const aTitle : String);
   Begin
   aCtx.Tools.SetFill(aCtx.Palette.BandBg);
   aCtx.Canvas.DrawRect(aRect, aCtx.Tools.Fill);
   aCtx.Tools.SetStroke(aCtx.Palette.BorderColor, 1);
   aCtx.Canvas.DrawLine(aRect.Right, aRect.Top, aRect.Right, aRect.Bottom, aCtx.Tools.Stroke);
   aCtx.Canvas.DrawLine(aRect.Left, aRect.Bottom, aRect.Right, aRect.Bottom, aCtx.Tools.Stroke);
   If Trim(aTitle) <> '' Then
      DrawAlignedText(aCtx, aRect, aTitle, LFontBand, FontKey(LFontBand.Size, True, False),
         aCtx.Palette.HeaderText, TNeoTableAlign.Center, 6);
   End;

   Procedure PaintColRect(aCol : TNeoTableColumn; Const aRect : TRectF);
   Var
      LCap : String;
   Begin
   aCtx.Tools.SetFill(aCtx.Palette.HeaderBg);
   aCtx.Canvas.DrawRect(aRect, aCtx.Tools.Fill);
   aCtx.Tools.SetStroke(aCtx.Palette.BorderColor, 1);
   If aCtx.ShowGridLines Then
      aCtx.Canvas.DrawLine(aRect.Right, aRect.Top + 4, aRect.Right, aRect.Bottom - 4, aCtx.Tools.Stroke);
   aCtx.Canvas.DrawLine(aRect.Left, aRect.Bottom, aRect.Right, aRect.Bottom, aCtx.Tools.Stroke);

   LCap := aCol.Caption;
   If SameText(aSchema.SortField, aCol.Field) Then
      Begin
      If aSchema.SortDir = TNeoTableSortDir.Asc Then
         LCap := LCap + ' ' + #$25B2
      Else If aSchema.SortDir = TNeoTableSortDir.Desc Then
         LCap := LCap + ' ' + #$25BC;
      End;
   DrawAlignedText(aCtx, aRect, LCap, LFontCol, FontKey(LFontCol.Size, True, False),
      aCtx.Palette.HeaderText, aCol.Align, 10, Nil, aCol);
   End;

Var
   LCol       : TNeoTableColumn;
   LBand      : TNeoTableBandSpan;
   LCenterClip: TRectF;
   LX         : Single;
Begin
If aSchema = Nil Then
   Exit;

If aSchema.HasGroups Then
   LBandH := Round(aCtx.BaseHeaderHeight * 0.72)
Else
   LBandH := 0;

LColTopY := aTopY + LBandH;
LTotalH  := LBandH + aCtx.BaseHeaderHeight;
LRightEdge := aCtx.Bounds.Right - aSchema.RightPinnedWidth;

aCtx.Tools.SetFill(aCtx.Palette.HeaderBg);
aCtx.Canvas.DrawRect(RectF(aCtx.Bounds.Left, aTopY, aCtx.Bounds.Right, aTopY + LTotalH), aCtx.Tools.Fill);
aCtx.Tools.SetStroke(aCtx.Palette.BorderColor, 1);

LFontBand := MakeFont(aCtx.FontFamily, Max(10, aCtx.HeaderFontSize - 0.5), True);
LFontCol  := MakeFont(aCtx.FontFamily, aCtx.HeaderFontSize, True);

{ 1. Colunas centrais (scroll horizontal) }
LCenterClip := RectF(aCtx.Bounds.Left + aSchema.LeftPinnedWidth, aTopY, LRightEdge, aTopY + LTotalH);
aCtx.Canvas.Save;
Try
   aCtx.Canvas.ClipRect(LCenterClip);
   If aSchema.HasGroups Then
      For LBand In aSchema.Bands Do
         If LBand.Pin = TNeoTablePinSide.None Then
            Begin
            LX := LCenterClip.Left + LBand.StartX - aSchema.ScrollX;
            If (LX + LBand.Width >= LCenterClip.Left) And (LX <= LCenterClip.Right) Then
               PaintBandRect(RectF(LX, aTopY, LX + LBand.Width, aTopY + LBandH), LBand.Title);
            End;

   For LCol In aSchema.CenterCols Do
      Begin
      LX := LCenterClip.Left + LCol.LayoutX - aSchema.ScrollX;
      If (LX + LCol.Width < LCenterClip.Left) Or (LX > LCenterClip.Right) Then
         Continue;
      PaintColRect(LCol, RectF(LX, LColTopY, LX + LCol.Width, LColTopY + aCtx.BaseHeaderHeight));
      End;
Finally
   aCtx.Canvas.Restore;
   End;

{ 2. Colunas fixas à esquerda }
If aSchema.LeftPinnedWidth > 0 Then
   Begin
   If aSchema.HasGroups Then
      For LBand In aSchema.Bands Do
         If LBand.Pin = TNeoTablePinSide.Left Then
            PaintBandRect(RectF(aCtx.Bounds.Left + LBand.StartX, aTopY,
               aCtx.Bounds.Left + LBand.StartX + LBand.Width, aTopY + LBandH), LBand.Title);

   For LCol In aSchema.LeftCols Do
      PaintColRect(LCol, RectF(aCtx.Bounds.Left + LCol.LayoutX, LColTopY,
         aCtx.Bounds.Left + LCol.LayoutX + LCol.Width, LColTopY + aCtx.BaseHeaderHeight));

   If aSchema.ScrollX > 0.5 Then
      DrawPinnedShadow(aCtx, aCtx.Bounds.Left + aSchema.LeftPinnedWidth, aTopY, LTotalH, True);
   End;

{ 3. Colunas fixas à direita }
If aSchema.RightPinnedWidth > 0 Then
   Begin
   If aSchema.HasGroups Then
      For LBand In aSchema.Bands Do
         If LBand.Pin = TNeoTablePinSide.Right Then
            PaintBandRect(RectF(LRightEdge + LBand.StartX, aTopY,
               LRightEdge + LBand.StartX + LBand.Width, aTopY + LBandH), LBand.Title);

   For LCol In aSchema.RightCols Do
      PaintColRect(LCol, RectF(LRightEdge + LCol.LayoutX, LColTopY,
         LRightEdge + LCol.LayoutX + LCol.Width, LColTopY + aCtx.BaseHeaderHeight));

   DrawPinnedShadow(aCtx, LRightEdge, aTopY, LTotalH, False);
   End;

{ Linha inferior forte do cabeçalho }
aCtx.Canvas.DrawLine(aCtx.Bounds.Left, aTopY + LTotalH, aCtx.Bounds.Right, aTopY + LTotalH, aCtx.Tools.Stroke);
End;

Class Procedure TNeoTableRenderer.DrawSectionBanner(Const aCtx : TNeoTableRenderContext;
   aSec : TNeoTableSection; aTopY, aHeight : Single);
Var
   LFont  : ISkFont;
   LRect  : TRectF;
   LText  : String;
Begin
If (aSec = Nil) Or (aCtx.Tools = Nil) Then
   Exit;
LRect := RectF(aCtx.Bounds.Left, aTopY, aCtx.Bounds.Right, aTopY + aHeight);
aCtx.Tools.SetFill(aCtx.Palette.SectionBannerBg);
aCtx.Canvas.DrawRect(LRect, aCtx.Tools.Fill);

aCtx.Tools.SetFill(aCtx.Palette.PrimaryColor);
aCtx.Canvas.DrawRect(RectF(LRect.Left, LRect.Top, LRect.Left + 3.5, LRect.Bottom), aCtx.Tools.Fill);

LText := aSec.Title;
If Trim(aSec.SubTitle) <> '' Then
   LText := LText + '  ' + #$00B7 + '  ' + aSec.SubTitle;

LFont := MakeFont(aCtx.FontFamily, aCtx.HeaderFontSize, True);
DrawAlignedText(aCtx, LRect, LText, LFont, FontKey(LFont.Size, True, False),
   aCtx.Palette.SectionBannerText, TNeoTableAlign.Leading, 14);
End;

Class Procedure TNeoTableRenderer.DrawCellContent(Const aCtx : TNeoTableRenderContext;
   Const aRow : TNeoTableRow; Const aCol : TNeoTableColumn;
   Const aRect : TRectF; aIsFirstCol : Boolean);
Var
   LStyle     : TNeoTableCellStyle;
   LFont      : ISkFont;
   LText      : String;
   LWorkRect  : TRectF;
   LIndentX   : Single;
   LChevRect  : TRectF;
   LColor     : TAlphaColor;
   LPillRect  : TRectF;
   LTextW     : Single;
   LChecked   : Boolean;
   LBoxRect   : TRectF;
   LTrackR    : TRectF;
   LProg      : Single;
   LBarR      : TRectF;
   LInit      : String;
   LAvatarR   : TRectF;
   I          : Integer;
   LActW      : Single;
   LActRect   : TRectF;
   LRating    : Integer;
   LStarR     : TRectF;
   LPts       : TArray<String>;
   LVals      : TArray<Double>;
   LMinV, LMaxV: Double;
   LFS        : TFormatSettings;
   LSpX, LSpY : Single;
   LLineX     : Single;
   LLineBot   : Single;
   LIsLast    : Boolean;
   LAnc       : TNeoTableRow;
Begin
LStyle.Reset;
If Assigned(aCtx.OnCellStyle) Then
   aCtx.OnCellStyle(aRow, aCol, LStyle);

If LStyle.HasBg Then
   Begin
   aCtx.Tools.SetFill(LStyle.BgColor);
   aCtx.Canvas.DrawRect(aRect, aCtx.Tools.Fill);
   End;

LWorkRect := aRect;

{ Indentação + linhas-guia + chevron de TreeGrid na primeira coluna }
If aIsFirstCol And ((aRow.Level > 0) Or aRow.HasChildren) Then
   Begin
   LIndentX := aRow.Level * aCtx.TreeIndent;
   If aCtx.ShowTreeLines And (aRow.Level > 0) Then
      Begin
      aCtx.Tools.SetStroke(aCtx.Palette.TreeLineColor, 1);

      { Linhas verticais contínuas dos ancestrais que ainda possuem irmãos abaixo }
      LAnc := aRow.Parent;
      While (LAnc <> Nil) And (LAnc.Level > 0) Do
         Begin
         If (LAnc.Parent <> Nil) And (LAnc.Parent.Children.Count > 0) And
            (LAnc.Parent.Children.Last <> LAnc) Then
            Begin
            LLineX := aRect.Left + (LAnc.Level - 1) * aCtx.TreeIndent + 14;
            aCtx.Canvas.DrawLine(LLineX, aRect.Top, LLineX, aRect.Bottom, aCtx.Tools.Stroke);
            End;
         LAnc := LAnc.Parent;
         End;

      { Conector do item atual: "L" no último filho ou "├" quando há irmãos abaixo }
      LIsLast := (aRow.Parent = Nil) Or (aRow.Parent.Children.Count = 0) Or
                 (aRow.Parent.Children.Last = aRow);
      LLineX := aRect.Left + (aRow.Level - 1) * aCtx.TreeIndent + 14;
      If LIsLast Then
         LLineBot := aRect.CenterPoint.Y
      Else
         LLineBot := aRect.Bottom;
      aCtx.Canvas.DrawLine(LLineX, aRect.Top, LLineX, LLineBot, aCtx.Tools.Stroke);
      aCtx.Canvas.DrawLine(LLineX, aRect.CenterPoint.Y, LLineX + aCtx.TreeIndent * 0.55, aRect.CenterPoint.Y, aCtx.Tools.Stroke);
      End;
   LWorkRect.Left := LWorkRect.Left + LIndentX;
   If aRow.HasChildren Then
      Begin
      LChevRect := RectF(LWorkRect.Left + 6, LWorkRect.Top + (LWorkRect.Height - 18) * 0.5,
         LWorkRect.Left + 24, LWorkRect.Top + (LWorkRect.Height + 18) * 0.5);
      DrawChevron(aCtx, LChevRect, aRow.Expanded, aCtx.Palette.SubText);
      LWorkRect.Left := LWorkRect.Left + 22;
      End
   Else
      LWorkRect.Left := LWorkRect.Left + 14;
   End;

If LStyle.HasTextColor Then
   LColor := LStyle.TextColor
Else
   LColor := aCtx.Palette.CellText;

Case aCol.Kind Of
   TNeoTableCellKind.Badge:
      Begin
      LText := FormatTableCellText(aRow, aCol);
      If LText = '' Then
         Exit;
      LFont := MakeFont(aCtx.FontFamily, Max(10, aCtx.FontSize - 1), True);
      If Length(aRow.TextSlots) <= aCol.ColIndex Then
         SetLength(aRow.TextSlots, aCol.ColIndex + 1);
      If (aRow.TextSlots[aCol.ColIndex].Source <> LText) Or
         (aRow.TextSlots[aCol.ColIndex].FontId <> FontKey(LFont.Size, True, False)) Then
         EnsureTextSlot(aRow.TextSlots[aCol.ColIndex], LFont, LText, FontKey(LFont.Size, True, False), 100000);
      LTextW := Min(LWorkRect.Width - 16, aRow.TextSlots[aCol.ColIndex].RawWidth + 16);
      LPillRect := RectF(0, 0, LTextW, Min(24, LWorkRect.Height - 8));
      Case aCol.Align Of
         TNeoTableAlign.Center:
            LPillRect.Offset(LWorkRect.Left + (LWorkRect.Width - LPillRect.Width) * 0.5,
               LWorkRect.Top + (LWorkRect.Height - LPillRect.Height) * 0.5);
         TNeoTableAlign.Trailing:
            LPillRect.Offset(LWorkRect.Right - 8 - LPillRect.Width,
               LWorkRect.Top + (LWorkRect.Height - LPillRect.Height) * 0.5);
      Else
         LPillRect.Offset(LWorkRect.Left + 8,
            LWorkRect.Top + (LWorkRect.Height - LPillRect.Height) * 0.5);
         End;

      If LStyle.HasBadgeColors Then
         aCtx.Tools.SetFill(LStyle.BadgeBgColor)
      Else
         aCtx.Tools.SetFill(aCtx.Palette.BadgeBg);
      aCtx.Canvas.DrawRoundRect(LPillRect, 6, 6, aCtx.Tools.Fill);

      If (LStyle.HasBadgeColors And (LStyle.BadgeBorderColor <> 0)) Or (Not LStyle.HasBadgeColors) Then
         Begin
         If LStyle.HasBadgeColors Then
            aCtx.Tools.SetStroke(LStyle.BadgeBorderColor, 1)
         Else
            aCtx.Tools.SetStroke(aCtx.Palette.BadgeBorder, 1);
         aCtx.Canvas.DrawRoundRect(LPillRect, 6, 6, aCtx.Tools.Stroke);
         End;

      If LStyle.HasBadgeColors Then
         LColor := LStyle.BadgeTextColor
      Else
         LColor := aCtx.Palette.BadgeText;
      DrawAlignedText(aCtx, LPillRect, LText, LFont, FontKey(LFont.Size, True, False), LColor,
         TNeoTableAlign.Center, 6, aRow, aCol);
      End;

   TNeoTableCellKind.Checkbox:
      Begin
      LChecked := aRow.GetBool(aCol.ColIndex);
      LBoxRect := RectF(0, 0, 17, 17);
      LBoxRect.Offset(LWorkRect.CenterPoint.X - 8.5, LWorkRect.CenterPoint.Y - 8.5);
      If LChecked Then
         Begin
         aCtx.Tools.SetFill(aCtx.Palette.PrimaryColor);
         aCtx.Canvas.DrawRoundRect(LBoxRect, 4, 4, aCtx.Tools.Fill);

         aCtx.Tools.Path.Reset;
         aCtx.Tools.Path.MoveTo(LBoxRect.Left + 4, LBoxRect.CenterPoint.Y);
         aCtx.Tools.Path.LineTo(LBoxRect.Left + 7.2, LBoxRect.Bottom - 4.2);
         aCtx.Tools.Path.LineTo(LBoxRect.Right - 3.8, LBoxRect.Top + 4.5);
         aCtx.Tools.SetStroke(TAlphaColors.White, 2, TSkStrokeCap.Round);
         aCtx.Tools.Stroke.StrokeJoin := TSkStrokeJoin.Round;
         aCtx.Canvas.DrawPath(aCtx.Tools.Path.Detach, aCtx.Tools.Stroke);
         End
      Else
         Begin
         aCtx.Tools.SetStroke(aCtx.Palette.SubText, 1.5);
         aCtx.Canvas.DrawRoundRect(LBoxRect, 4, 4, aCtx.Tools.Stroke);
         End;
      End;

   TNeoTableCellKind.Switch:
      Begin
      LChecked := aRow.GetBool(aCol.ColIndex);
      LTrackR := RectF(0, 0, 34, 18);
      LTrackR.Offset(LWorkRect.CenterPoint.X - 17, LWorkRect.CenterPoint.Y - 9);
      If LChecked Then
         aCtx.Tools.SetFill(aCtx.Palette.PrimaryColor)
      Else
         aCtx.Tools.SetFill(aCtx.Palette.BorderColor);
      aCtx.Canvas.DrawRoundRect(LTrackR, 9, 9, aCtx.Tools.Fill);

      aCtx.Tools.SetFill(TAlphaColors.White);
      If LChecked Then
         aCtx.Canvas.DrawCircle(LTrackR.Right - 9, LTrackR.CenterPoint.Y, 6.5, aCtx.Tools.Fill)
      Else
         aCtx.Canvas.DrawCircle(LTrackR.Left + 9, LTrackR.CenterPoint.Y, 6.5, aCtx.Tools.Fill);
      End;

   TNeoTableCellKind.Progress:
      Begin
      LProg := aRow.GetFloat(aCol.ColIndex);
      If LProg > 1.0 Then
         LProg := LProg / 100.0;
      LProg := EnsureRange(LProg, 0, 1);

      LBarR := RectF(LWorkRect.Left + 10, LWorkRect.CenterPoint.Y - 4, LWorkRect.Right - 48, LWorkRect.CenterPoint.Y + 4);
      If LBarR.Width > 12 Then
         Begin
         aCtx.Tools.SetFill(aCtx.Palette.BorderColor);
         aCtx.Canvas.DrawRoundRect(LBarR, 4, 4, aCtx.Tools.Fill);
         If LProg > 0 Then
            Begin
            aCtx.Tools.SetFill(aCtx.Palette.PrimaryColor);
            aCtx.Canvas.DrawRoundRect(RectF(LBarR.Left, LBarR.Top, LBarR.Left + LBarR.Width * LProg, LBarR.Bottom), 4, 4, aCtx.Tools.Fill);
            End;
         End;
      LFont := MakeFont(aCtx.FontFamily, Max(10, aCtx.FontSize - 1), True);
      DrawAlignedText(aCtx, RectF(LWorkRect.Right - 46, LWorkRect.Top, LWorkRect.Right, LWorkRect.Bottom),
         IntToStr(Round(LProg * 100)) + '%', LFont, FontKey(LFont.Size, True, False),
         aCtx.Palette.SubText, TNeoTableAlign.Trailing, 6, aRow, aCol);
      End;

   TNeoTableCellKind.Avatar:
      Begin
      LText := FormatTableCellText(aRow, aCol);
      LAvatarR := RectF(LWorkRect.Left + 10, LWorkRect.CenterPoint.Y - 12,
         LWorkRect.Left + 34, LWorkRect.CenterPoint.Y + 12);
      aCtx.Tools.SetFill(aCtx.Palette.SelectedBg);
      aCtx.Canvas.DrawOval(LAvatarR, aCtx.Tools.Fill);

      LInit := UpperCase(Copy(Trim(LText), 1, 1));
      LFont := MakeFont(aCtx.FontFamily, 11, True);
      DrawAlignedText(aCtx, LAvatarR, LInit, LFont, FontKey(11, True, False),
         aCtx.Palette.PrimaryColor, TNeoTableAlign.Center, 0);

      LFont := MakeFont(aCtx.FontFamily, aCtx.FontSize, LStyle.Bold, LStyle.Italic);
      DrawAlignedText(aCtx, RectF(LAvatarR.Right + 4, LWorkRect.Top, LWorkRect.Right, LWorkRect.Bottom),
         LText, LFont, FontKey(aCtx.FontSize, LStyle.Bold, LStyle.Italic), LColor, TNeoTableAlign.Leading, 6, aRow, aCol);
      End;

   TNeoTableCellKind.Icon:
      Begin
      LText := Trim(aRow.GetStr(aCol.ColIndex));
      If LText <> '' Then
         DrawIconCentered(aCtx, LWorkRect, LText, LColor, 0.56);
      End;

   TNeoTableCellKind.Actions:
      Begin
      If Length(aCol.Actions) > 0 Then
         Begin
         LActW := Min(30, (LWorkRect.Width - 12) / Length(aCol.Actions));
         For I := 0 To High(aCol.Actions) Do
            Begin
            LActRect := RectF(LWorkRect.Left + 6 + I * LActW, LWorkRect.Top + 4,
               LWorkRect.Left + 6 + (I + 1) * LActW - 2, LWorkRect.Bottom - 4);
            If aCol.Actions[I].Color <> 0 Then
               LColor := aCol.Actions[I].Color
            Else
               LColor := aCtx.Palette.SubText;
            DrawIconCentered(aCtx, LActRect, aCol.Actions[I].IconName, LColor, 0.58);
            End;
         End;
      End;

   TNeoTableCellKind.Rating:
      Begin
      LRating := Round(EnsureRange(aRow.GetFloat(aCol.ColIndex), 0, 5));
      For I := 1 To 5 Do
         Begin
         LStarR := RectF(LWorkRect.Left + 8 + (I - 1) * 14, LWorkRect.CenterPoint.Y - 6,
            LWorkRect.Left + 20 + (I - 1) * 14, LWorkRect.CenterPoint.Y + 6);
         If I <= LRating Then
            aCtx.Tools.SetFill($FFF59E0B)
         Else
            aCtx.Tools.SetFill(aCtx.Palette.BorderColor);
         aCtx.Canvas.DrawCircle(LStarR.CenterPoint, 4.2, aCtx.Tools.Fill);
         End;
      End;

   TNeoTableCellKind.Link:
      Begin
      LText := FormatTableCellText(aRow, aCol);
      LFont := MakeFont(aCtx.FontFamily, aCtx.FontSize, True);
      If Not LStyle.HasTextColor Then
         LColor := aCtx.Palette.PrimaryColor;
      DrawAlignedText(aCtx, LWorkRect, LText, LFont, FontKey(aCtx.FontSize, True, False),
         LColor, aCol.Align, 10, aRow, aCol);
      End;

   TNeoTableCellKind.Sparkline:
      Begin
      LPts := aRow.GetStr(aCol.ColIndex).Split([',', ';', ' ']);
      SetLength(LVals, 0);
      LFS := TFormatSettings.Invariant;
      LMinV := 1e30;
      LMaxV := -1e30;
      For I := 0 To High(LPts) Do
         If Trim(LPts[I]) <> '' Then
            Begin
            SetLength(LVals, Length(LVals) + 1);
            LVals[High(LVals)] := StrToFloatDef(Trim(LPts[I]), 0, LFS);
            If LVals[High(LVals)] < LMinV Then LMinV := LVals[High(LVals)];
            If LVals[High(LVals)] > LMaxV Then LMaxV := LVals[High(LVals)];
            End;
      If Length(LVals) >= 2 Then
         Begin
         If SameValue(LMaxV, LMinV, 0.0001) Then
            LMaxV := LMinV + 1;
         aCtx.Tools.Path.Reset;
         For I := 0 To High(LVals) Do
            Begin
            LSpX := LWorkRect.Left + 10 + (I / High(LVals)) * Max(4, LWorkRect.Width - 20);
            LSpY := LWorkRect.Bottom - 7 - ((LVals[I] - LMinV) / (LMaxV - LMinV)) * Max(4, LWorkRect.Height - 14);
            If I = 0 Then
               aCtx.Tools.Path.MoveTo(LSpX, LSpY)
            Else
               aCtx.Tools.Path.LineTo(LSpX, LSpY);
            End;
         aCtx.Tools.SetStroke(aCtx.Palette.PrimaryColor, 1.6, TSkStrokeCap.Butt);
         aCtx.Tools.Stroke.StrokeJoin := TSkStrokeJoin.Round;
         aCtx.Canvas.DrawPath(aCtx.Tools.Path.Detach, aCtx.Tools.Stroke);
         End;
      End;
Else
   Begin
   LText := FormatTableCellText(aRow, aCol);
   LFont := MakeFont(aCtx.FontFamily, aCtx.FontSize, LStyle.Bold, LStyle.Italic);
   DrawAlignedText(aCtx, LWorkRect, LText, LFont, FontKey(aCtx.FontSize, LStyle.Bold, LStyle.Italic),
      LColor, aCol.Align, 10, aRow, aCol);
   End;
   End;
End;

Class Procedure TNeoTableRenderer.DrawRow(Const aCtx : TNeoTableRenderContext;
   aSchema : TNeoTableSchema; aRow : TNeoTableRow; aOrderInSec : Integer;
   aTopY, aHeight : Single);
Var
   LRowBg      : TAlphaColor;
   LRowRect    : TRectF;
   LRightEdge  : Single;
   LCenterClip : TRectF;
   LCol        : TNeoTableColumn;
   LX          : Single;
   LFirstField : String;
Begin
If (aSchema = Nil) Or (aRow = Nil) Then
   Exit;

LRowRect := RectF(aCtx.Bounds.Left, aTopY, aCtx.Bounds.Right, aTopY + aHeight);
If aRow.Selected Then
   LRowBg := aCtx.Palette.SelectedBg
Else If aRow = aCtx.HoverRow Then
   LRowBg := aCtx.Palette.HoverBg
Else If aCtx.Striped And ((aOrderInSec Mod 2) = 1) Then
   LRowBg := aCtx.Palette.StripedBg
Else
   LRowBg := aCtx.Palette.SurfaceBg;

aCtx.Tools.SetFill(LRowBg);
aCtx.Canvas.DrawRect(LRowRect, aCtx.Tools.Fill);
aCtx.Tools.SetStroke(aCtx.Palette.BorderColor, 0.8);
If aSchema.SeenStamp <> aCtx.PaintStamp Then
   Begin
   aSchema.SeenStamp := aCtx.PaintStamp;
   aSchema.SeenTop := aTopY;
   aSchema.SeenBottom := aTopY + aHeight;
   End
Else
   Begin
   aSchema.SeenTop := Min(aSchema.SeenTop, aTopY);
   aSchema.SeenBottom := Max(aSchema.SeenBottom, aTopY + aHeight);
   End;

LRightEdge := aCtx.Bounds.Right - aSchema.RightPinnedWidth;

{ Primeira coluna visível (onde fica o chevron do TreeGrid) }
LFirstField := '';
If aSchema.LeftCols.Count > 0 Then
   LFirstField := aSchema.LeftCols[0].Field
Else If aSchema.CenterCols.Count > 0 Then
   LFirstField := aSchema.CenterCols[0].Field;

{ 1. Células centrais }
LCenterClip := RectF(aCtx.Bounds.Left + aSchema.LeftPinnedWidth, aTopY, LRightEdge, aTopY + aHeight);
aCtx.Canvas.Save;
Try
   aCtx.Canvas.ClipRect(LCenterClip);
   For LCol In aSchema.CenterCols Do
      Begin
      LX := LCenterClip.Left + LCol.LayoutX - aSchema.ScrollX;
      If (LX + LCol.Width < LCenterClip.Left) Or (LX > LCenterClip.Right) Then
         Continue;
      DrawCellContent(aCtx, aRow, LCol, RectF(LX, aTopY, LX + LCol.Width, aTopY + aHeight),
         SameText(LCol.Field, LFirstField));
      End;
Finally
   aCtx.Canvas.Restore;
   End;

{ 2. Células fixas à esquerda }
If aSchema.LeftPinnedWidth > 0 Then
   Begin
   aCtx.Tools.SetFill(LRowBg);
   aCtx.Canvas.DrawRect(RectF(aCtx.Bounds.Left, aTopY, aCtx.Bounds.Left + aSchema.LeftPinnedWidth, aTopY + aHeight), aCtx.Tools.Fill);
   For LCol In aSchema.LeftCols Do
      DrawCellContent(aCtx, aRow, LCol,
         RectF(aCtx.Bounds.Left + LCol.LayoutX, aTopY, aCtx.Bounds.Left + LCol.LayoutX + LCol.Width, aTopY + aHeight),
         SameText(LCol.Field, LFirstField));
   End;

{ 3. Células fixas à direita }
If aSchema.RightPinnedWidth > 0 Then
   Begin
   aCtx.Tools.SetFill(LRowBg);
   aCtx.Canvas.DrawRect(RectF(LRightEdge, aTopY, aCtx.Bounds.Right, aTopY + aHeight), aCtx.Tools.Fill);
   For LCol In aSchema.RightCols Do
      DrawCellContent(aCtx, aRow, LCol,
         RectF(LRightEdge + LCol.LayoutX, aTopY, LRightEdge + LCol.LayoutX + LCol.Width, aTopY + aHeight),
         False);
   End;

{ Divisor horizontal sutil }
aCtx.Tools.SetStroke(aCtx.Palette.BorderColor, 0.8);
aCtx.Canvas.DrawLine(LRowRect.Left, LRowRect.Bottom, LRowRect.Right, LRowRect.Bottom, aCtx.Tools.Stroke);
End;

Class Procedure TNeoTableRenderer.DrawBodyShadows(Const aCtx : TNeoTableRenderContext;
   aSchema : TNeoTableSchema; aClipBottom : Single);
Var
   LTop   : Single;
   LBot   : Single;
   LRight : Single;
Begin
If (aSchema = Nil) Or (aCtx.Tools = Nil) Or (aSchema.SeenStamp <> aCtx.PaintStamp) Then
   Exit;
LTop := Max(0, aSchema.SeenTop);
LBot := Min(aClipBottom, aSchema.SeenBottom);
If LBot <= LTop Then
   Exit;
If aSchema.ScrollX > 0.5 Then
   DrawPinnedShadow(aCtx, aCtx.Bounds.Left + aSchema.LeftPinnedWidth, LTop, LBot - LTop, True);
If aSchema.RightPinnedWidth > 0 Then
   Begin
   LRight := aCtx.Bounds.Right - aSchema.RightPinnedWidth;
   DrawPinnedShadow(aCtx, LRight, LTop, LBot - LTop, False);
   End;
End;

Class Procedure TNeoTableRenderer.DrawSummaryFooter(Const aCtx : TNeoTableRenderContext;
   aEngine : TNeoTableEngine; aSchema : TNeoTableSchema; aSectionIdx : Integer;
   aTopY : Single);
Var
   LFont       : ISkFont;
   LRect       : TRectF;
   LRightEdge  : Single;
   LCenterClip : TRectF;
   LCol        : TNeoTableColumn;
   LX          : Single;

   Procedure PaintSummaryCell(aCol : TNeoTableColumn; Const aCellRect : TRectF);
   Var
      LVal  : String;
      LBox  : TRectF;
   Begin
   If (Not aCol.SummaryValid) Or (aCol.SummarySection <> aSectionIdx) Then
      Begin
      aCol.SummaryText := aEngine.ComputeSummaryText(aSchema, aSectionIdx, aCol, aCtx.OnSummary);
      aCol.SummarySection := aSectionIdx;
      aCol.SummaryValid := True;
      End;
   LVal := aCol.SummaryText;
   If LVal = '' Then
      Exit;
   LBox := RectF(aCellRect.Left + 4, aCellRect.Top + 5, aCellRect.Right - 4, aCellRect.Bottom - 5);
   aCtx.Tools.SetFill(aCtx.Palette.SurfaceBg);
   aCtx.Canvas.DrawRoundRect(LBox, 6, 6, aCtx.Tools.Fill);
   aCtx.Tools.SetStroke(aCtx.Palette.BorderColor, 1);
   aCtx.Canvas.DrawRoundRect(LBox, 6, 6, aCtx.Tools.Stroke);
   DrawAlignedText(aCtx, LBox, LVal, LFont, FontKey(LFont.Size, True, False),
      aCtx.Palette.HeaderText, aCol.Align, 8);
   End;

Begin
If (aSchema = Nil) Or (aEngine = Nil) Then
   Exit;

LRect := RectF(aCtx.Bounds.Left, aTopY, aCtx.Bounds.Right, aTopY + aCtx.FooterHeight);
aCtx.Tools.SetFill(aCtx.Palette.FooterBg);
aCtx.Canvas.DrawRect(LRect, aCtx.Tools.Fill);
aCtx.Tools.SetStroke(aCtx.Palette.BorderColor, 1);
aCtx.Canvas.DrawLine(LRect.Left, LRect.Top, LRect.Right, LRect.Top, aCtx.Tools.Stroke);

LFont := MakeFont(aCtx.FontFamily, Max(10, aCtx.FontSize - 0.5), True);
LRightEdge := aCtx.Bounds.Right - aSchema.RightPinnedWidth;

LCenterClip := RectF(aCtx.Bounds.Left + aSchema.LeftPinnedWidth, aTopY, LRightEdge, aTopY + aCtx.FooterHeight);
aCtx.Canvas.Save;
Try
   aCtx.Canvas.ClipRect(LCenterClip);
   For LCol In aSchema.CenterCols Do
      Begin
      LX := LCenterClip.Left + LCol.LayoutX - aSchema.ScrollX;
      If (LX + LCol.Width < LCenterClip.Left) Or (LX > LCenterClip.Right) Then
         Continue;
      PaintSummaryCell(LCol, RectF(LX, aTopY, LX + LCol.Width, aTopY + aCtx.FooterHeight));
      End;
Finally
   aCtx.Canvas.Restore;
   End;

If aSchema.LeftPinnedWidth > 0 Then
   For LCol In aSchema.LeftCols Do
      PaintSummaryCell(LCol, RectF(aCtx.Bounds.Left + LCol.LayoutX, aTopY,
         aCtx.Bounds.Left + LCol.LayoutX + LCol.Width, aTopY + aCtx.FooterHeight));

If aSchema.RightPinnedWidth > 0 Then
   For LCol In aSchema.RightCols Do
      PaintSummaryCell(LCol, RectF(LRightEdge + LCol.LayoutX, aTopY,
         LRightEdge + LCol.LayoutX + LCol.Width, aTopY + aCtx.FooterHeight));
End;

Class Procedure TNeoTableRenderer.DrawTooltipCard(Const aCtx : TNeoTableRenderContext;
   Const aTooltip : TNeoTableTooltipData; aAnchorX, aAnchorY : Single);
Var
   LFontB   : ISkFont;
   LFontR   : ISkFont;
   LMaxW    : Single;
   LH       : Single;
   I        : Integer;
   LLineW   : Single;
   LCardR   : TRectF;
   LY       : Single;
   LLblW    : Single;
   LValCol  : TAlphaColor;
Begin
If aTooltip.IsEmpty Then
   Exit;

LFontB := MakeFont(aCtx.FontFamily, 11.5, True);
LFontR := MakeFont(aCtx.FontFamily, 11.5, False);

LMaxW := 180;
If aTooltip.Title <> '' Then
   LMaxW := Max(LMaxW, LFontB.MeasureText(aTooltip.Title) + 24);

For I := 0 To High(aTooltip.Lines) Do
   Begin
   LLineW := LFontB.MeasureText(aTooltip.Lines[I].LabelText + ' ') +
             LFontR.MeasureText(aTooltip.Lines[I].ValueText) + 24;
   If LLineW > LMaxW Then
      LMaxW := LLineW;
   End;
LMaxW := Min(LMaxW, 340);

LH := 16 + Length(aTooltip.Lines) * 18;
If aTooltip.Title <> '' Then
   LH := LH + 20;

LCardR := RectF(aAnchorX + 12, aAnchorY + 14, aAnchorX + 12 + LMaxW, aAnchorY + 14 + LH);
If LCardR.Right > aCtx.Bounds.Right - 8 Then
   LCardR.Offset(aCtx.Bounds.Right - 8 - LCardR.Right, 0);
If LCardR.Bottom > aCtx.Bounds.Bottom - 8 Then
   LCardR.Offset(0, -(LH + 26));
If LCardR.Left < aCtx.Bounds.Left + 8 Then
   LCardR.Offset(aCtx.Bounds.Left + 8 - LCardR.Left, 0);

{ Sombra suave M3 }
aCtx.Tools.SetFill($28000000);
aCtx.Tools.Fill.MaskFilter := aCtx.Tools.SoftBlur;
aCtx.Canvas.DrawRoundRect(RectF(LCardR.Left, LCardR.Top + 3, LCardR.Right, LCardR.Bottom + 3), 10, 10, aCtx.Tools.Fill);
aCtx.Tools.Fill.MaskFilter := Nil;

aCtx.Tools.SetFill(aCtx.Palette.TooltipBg);
aCtx.Canvas.DrawRoundRect(LCardR, 10, 10, aCtx.Tools.Fill);

aCtx.Tools.SetStroke(aCtx.Palette.TooltipBorder, 1);
aCtx.Canvas.DrawRoundRect(LCardR, 10, 10, aCtx.Tools.Stroke);

LY := LCardR.Top + 8;
If aTooltip.Title <> '' Then
   Begin
   DrawAlignedText(aCtx, RectF(LCardR.Left, LY, LCardR.Right, LY + 18),
      aTooltip.Title, LFontB, FontKey(11.5, True, False), aCtx.Palette.PrimaryColor, TNeoTableAlign.Leading, 12);
   LY := LY + 20;
   End;

For I := 0 To High(aTooltip.Lines) Do
   Begin
   LLblW := LFontB.MeasureText(aTooltip.Lines[I].LabelText + ' ');
   DrawAlignedText(aCtx, RectF(LCardR.Left, LY, LCardR.Left + 12 + LLblW + 4, LY + 17),
      aTooltip.Lines[I].LabelText, LFontB, FontKey(11.5, True, False), aCtx.Palette.HeaderText, TNeoTableAlign.Leading, 12);
   If aTooltip.Lines[I].ValueColor <> 0 Then
      LValCol := aTooltip.Lines[I].ValueColor
   Else
      LValCol := aCtx.Palette.PrimaryColor;
   DrawAlignedText(aCtx, RectF(LCardR.Left + 12 + LLblW, LY, LCardR.Right - 4, LY + 17),
      aTooltip.Lines[I].ValueText, LFontR, FontKey(11.5, False, False), LValCol, TNeoTableAlign.Leading, 2);
   LY := LY + 18;
   End;
End;

End.
