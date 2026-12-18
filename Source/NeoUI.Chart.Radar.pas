{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.Radar — Gráfico Radar / Aranha Multi-Série 100% Skia GPU Nativo:
  Grade poligonal ou circular, múltiplas séries translúcidas com cores do
  NeoTheme.Colors.ColorList, vértices interativos, tooltip e legenda clicável.
*******************************************************************************}
Unit NeoUI.Chart.Radar;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.Chart.Types,
   NeoUI.Chart.Engine,
   NeoUI.Chart.Base;

Type
   TNeoRadarChart = Class;

   TNeoRadarSeries = Class
   Public
      Name   : String;
      Color  : TAlphaColor;
      Values : TArray<Double>;
      Hidden : Boolean;
      Constructor Create(Const aName : String; Const aValues : TArray<Double>;
         Const aColor : TAlphaColor = TAlphaColors.Null);
   End;

   TNeoRadarGridPicker = Record
   Private
      FOwner : TNeoRadarChart;
   Public
      Class Function Make(aOwner : TNeoRadarChart) : TNeoRadarGridPicker; Static;
      Function Polygon : TNeoRadarChart;
      Function Circle  : TNeoRadarChart;
   End;

   TNeoRadarChart = Class(TNeoChartBase)
   Private
      FAxes      : TArray<String>;
      FSeries    : TObjectList<TNeoRadarSeries>;
      FMaxValue  : Double;
      FGridKind  : TNeoChartRadarGrid;
      FRings     : Integer;
      FHitCache  : TList<TNeoChartHit>;
      Function ResolveMaxValue : Double;
   Protected
      Procedure CollectLegendItems(aItems : TList<TNeoChartLegendItem>); Override;
      Procedure ToggleLegendItem(Const aIndex : Integer); Override;
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Override;
      Function  HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Mini-DSLs }
      Function Legend      : TNeoChartLegendPicker<TNeoRadarChart>;
      Function Tooltip     : TNeoChartTooltipPicker<TNeoRadarChart>;
      Function ValueFormat : TNeoChartFormatPicker<TNeoRadarChart>;
      Function Grid        : TNeoRadarGridPicker;

      { API Fluente }
      Function Title(Const aText : String) : TNeoRadarChart;
      Function Subtitle(Const aText : String) : TNeoRadarChart;
      Function Animate(Const aEnabled : Boolean) : TNeoRadarChart;
      Function Axes(Const aLabels : TArray<String>) : TNeoRadarChart;
      Function MaxValue(Const aMax : Double) : TNeoRadarChart;
      Function Rings(Const aCount : Integer) : TNeoRadarChart;
      Function AddSeries(Const aName : String; Const aValues : TArray<Double>;
         Const aColor : TAlphaColor = TAlphaColors.Null) : TNeoRadarChart;
      Function ClearData : TNeoRadarChart;
      Function OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoRadarChart;
   End;

Implementation

Uses
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

{ TNeoRadarSeries }

Constructor TNeoRadarSeries.Create(Const aName : String; Const aValues : TArray<Double>;
   Const aColor : TAlphaColor);
Begin
Inherited Create;
Name   := aName;
Values := aValues;
Color  := aColor;
Hidden := False;
End;

{ TNeoRadarGridPicker }

Class Function TNeoRadarGridPicker.Make(aOwner : TNeoRadarChart) : TNeoRadarGridPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoRadarGridPicker.Polygon : TNeoRadarChart;
Begin
FOwner.FGridKind := TNeoChartRadarGrid.Polygon;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoRadarGridPicker.Circle : TNeoRadarChart;
Begin
FOwner.FGridKind := TNeoChartRadarGrid.Circle;
FOwner.InvalidateControl;
Result := FOwner;
End;

{ TNeoRadarChart }

Constructor TNeoRadarChart.Create;
Begin
Inherited Create;
FSeries   := TObjectList<TNeoRadarSeries>.Create(True);
FHitCache := TList<TNeoChartHit>.Create;
FMaxValue := 0;
FGridKind := TNeoChartRadarGrid.Polygon;
FRings    := 4;
End;

Destructor TNeoRadarChart.Destroy;
Begin
FHitCache.Free;
FSeries.Free;
Inherited Destroy;
End;

Function TNeoRadarChart.ResolveMaxValue : Double;
Var
   LS : TNeoRadarSeries;
   LV : Double;
Begin
If FMaxValue > 0 Then Exit(FMaxValue);
Result := 0;
For LS In FSeries Do
   If Not LS.Hidden Then
      For LV In LS.Values Do
         Result := Max(Result, LV);
If Result <= 0 Then Result := 100;
End;

Procedure TNeoRadarChart.CollectLegendItems(aItems : TList<TNeoChartLegendItem>);
Var
   Li    : Integer;
   LItem : TNeoChartLegendItem;
Begin
For Li := 0 To FSeries.Count - 1 Do
   Begin
   LItem.Index   := Li;
   LItem.Caption := FSeries[Li].Name;
   LItem.Color   := ResolveChartColor(Li, FSeries[Li].Color);
   LItem.Hidden  := FSeries[Li].Hidden;
   LItem.HitRect := TRectF.Empty;
   aItems.Add(LItem);
   End;
End;

Procedure TNeoRadarChart.ToggleLegendItem(Const aIndex : Integer);
Begin
If (aIndex >= 0) And (aIndex < FSeries.Count) Then
   Begin
   FSeries[aIndex].Hidden := Not FSeries[aIndex].Hidden;
   MarkChartDirty(False);
   End;
End;

Procedure TNeoRadarChart.PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LN        : Integer;
   LCX, LCY  : Single;
   LRadius   : Single;
   LMaxV     : Double;
   Lr, Li, Ls: Integer;
   LAng      : Single;
   LRR       : Single;
   LGridP    : ISkPaint;
   LFillP    : ISkPaint;
   LStrokeP  : ISkPaint;
   LTxtP     : ISkPaint;
   LFont     : ISkFont;
   LBld      : ISkPathBuilder;
   LPx, LPy  : Single;
   LSer      : TNeoRadarSeries;
   LClr      : TAlphaColor;
   LV        : Double;
   LHit      : TNeoChartHit;
   LLblW     : Single;
   LIsNeu    : Boolean;
   LOrder    : TArray<Integer>;
   LSums     : TArray<Double>;
   LOrdCount : Integer;
   La, Lb    : Integer;
   LTmpI     : Integer;
   LTmpD     : Double;
   LDepth    : TNeoNeuDepth;
   LHitStart : Integer;
Begin
FHitCache.Clear;
LN := Length(FAxes);
If LN < 3 Then Exit;

LIsNeu  := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
LCX     := aPlotRect.Left + aPlotRect.Width * 0.5;
LCY     := aPlotRect.Top + aPlotRect.Height * 0.5;
LRadius := Max(18, Min(aPlotRect.Width, aPlotRect.Height) * 0.36);
LMaxV   := ResolveMaxValue;

FGridPaint.StrokeWidth := 1;
FGridPaint.Color       := ThemeGridColor;
FTextPaint.Color       := ThemeMutedTextColor;
LFont                  := MakeFont(10.5, False);

{ 1. Anéis da grade }
For Lr := 1 To FRings Do
   Begin
   LRR := LRadius * (Lr / FRings);
   If FGridKind = TNeoChartRadarGrid.Circle Then
      aCanvas.DrawCircle(LCX, LCY, LRR, FGridPaint)
   Else
      Begin
      LBld := FPathBuilder;
      For Li := 0 To LN - 1 Do
         Begin
         LAng := -Pi * 0.5 + (2 * Pi * Li / LN);
         LPx  := LCX + Cos(LAng) * LRR;
         LPy  := LCY + Sin(LAng) * LRR;
         If Li = 0 Then LBld.MoveTo(LPx, LPy) Else LBld.LineTo(LPx, LPy);
         End;
      LBld.Close;
      aCanvas.DrawPath(LBld.Detach, FGridPaint);
      End;
   End;

{ 2. Raios e rótulos dos eixos }
For Li := 0 To LN - 1 Do
   Begin
   LAng := -Pi * 0.5 + (2 * Pi * Li / LN);
   LPx  := LCX + Cos(LAng) * LRadius;
   LPy  := LCY + Sin(LAng) * LRadius;
   aCanvas.DrawLine(LCX, LCY, LPx, LPy, FGridPaint);

   LLblW := LFont.MeasureText(FAxes[Li]);
   LPx   := LCX + Cos(LAng) * (LRadius + 14);
   LPy   := LCY + Sin(LAng) * (LRadius + 14);
   If Abs(Cos(LAng)) < 0.25 Then
      LPx := LPx - LLblW * 0.5
   Else If Cos(LAng) < 0 Then
      LPx := LPx - LLblW;
   aCanvas.DrawSimpleText(FAxes[Li], LPx, LPy + 4, LFont, FTextPaint);
   End;

{ 3. Polígonos das séries }
FFillPaint.Shader        := Nil;
FFillPaint.ImageFilter   := Nil;
FStrokePaint.PathEffect  := Nil;
FStrokePaint.StrokeWidth := 2.2;

If LIsNeu Then
   Begin
   { Ordena séries visíveis da MAIOR (base) para a MENOR (topo mais elevado) }
   SetLength(LOrder, FSeries.Count);
   SetLength(LSums, FSeries.Count);
   LOrdCount := 0;
   For Ls := 0 To FSeries.Count - 1 Do
      Begin
      If FSeries[Ls].Hidden Then Continue;
      LTmpD := 0;
      For Li := 0 To LN - 1 Do
         If Li < Length(FSeries[Ls].Values) Then
            LTmpD := LTmpD + FSeries[Ls].Values[Li];
      LOrder[LOrdCount] := Ls;
      LSums[LOrdCount]  := LTmpD;
      Inc(LOrdCount);
      End;

   For La := 0 To LOrdCount - 2 Do
      For Lb := La + 1 To LOrdCount - 1 Do
         If LSums[Lb] > LSums[La] Then
            Begin
            LTmpD     := LSums[La];  LSums[La]  := LSums[Lb];  LSums[Lb]  := LTmpD;
            LTmpI     := LOrder[La]; LOrder[La] := LOrder[Lb]; LOrder[Lb] := LTmpI;
            End;

   For La := 0 To LOrdCount - 1 Do
      Begin
      Ls   := LOrder[La];
      LSer := FSeries[Ls];
      LClr := ResolveChartColor(Ls, LSer.Color);
      LBld := FPathBuilder;
      LHitStart := FHitCache.Count;

      For Li := 0 To LN - 1 Do
         Begin
         If Li < Length(LSer.Values) Then LV := LSer.Values[Li] Else LV := 0;
         LRR  := EnsureRange(LV / LMaxV, 0.0, 1.0) * LRadius * aAnim;
         LAng := -Pi * 0.5 + (2 * Pi * Li / LN);
         LPx  := LCX + Cos(LAng) * LRR;
         LPy  := LCY + Sin(LAng) * LRR;
         If Li = 0 Then LBld.MoveTo(LPx, LPy) Else LBld.LineTo(LPx, LPy);

         LHit                := TNeoChartHit.Empty;
         LHit.Valid          := True;
         LHit.SeriesIndex    := Ls;
         LHit.PointIndex     := Li;
         LHit.SeriesName     := LSer.Name;
         LHit.LabelText      := FAxes[Li];
         LHit.Value          := LV;
         LHit.FormattedValue := FormatValue(LV);
         LHit.Color          := LClr;
         LHit.AnchorPoint    := TPointF.Create(LPx, LPy);
         LHit.Bounds         := RectF(LPx - 10, LPy - 10, LPx + 10, LPy + 10);
         FHitCache.Add(LHit);
         End;
      LBld.Close;

      Var LPoly : ISkPath := LBld.Detach;
      { Camada interna (topo) ganha elevação profunda (ndDeep) projetando sombra sobre a externa }
      If (LOrdCount > 1) And (La = LOrdCount - 1) Then
         LDepth := TNeoNeuDepth.ndDeep
      Else
         LDepth := TNeoNeuDepth.ndNormal;

      TNeoNeu.DrawRaisedShapeShadowsOnly(aCanvas, LPoly, LDepth);
      TNeoNeu.DrawRaisedShapeSurfaceOnly(aCanvas, LPoly, LClr);

      { Vértices em esferas 3D elevadas }
      For Li := LHitStart To FHitCache.Count - 1 Do
         TNeoNeu.DrawRaisedSphere(aCanvas, FHitCache[Li].AnchorPoint, 4.0, LClr);
      End;
   End
Else
   Begin
   For Ls := 0 To FSeries.Count - 1 Do
      Begin
      LSer := FSeries[Ls];
      If LSer.Hidden Then Continue;
      LClr := ResolveChartColor(Ls, LSer.Color);
      LBld := FPathBuilder;

      For Li := 0 To LN - 1 Do
         Begin
         If Li < Length(LSer.Values) Then LV := LSer.Values[Li] Else LV := 0;
         LRR  := EnsureRange(LV / LMaxV, 0.0, 1.0) * LRadius * aAnim;
         LAng := -Pi * 0.5 + (2 * Pi * Li / LN);
         LPx  := LCX + Cos(LAng) * LRR;
         LPy  := LCY + Sin(LAng) * LRR;
         If Li = 0 Then LBld.MoveTo(LPx, LPy) Else LBld.LineTo(LPx, LPy);

         LHit                := TNeoChartHit.Empty;
         LHit.Valid          := True;
         LHit.SeriesIndex    := Ls;
         LHit.PointIndex     := Li;
         LHit.SeriesName     := LSer.Name;
         LHit.LabelText      := FAxes[Li];
         LHit.Value          := LV;
         LHit.FormattedValue := FormatValue(LV);
         LHit.Color          := LClr;
         LHit.AnchorPoint    := TPointF.Create(LPx, LPy);
         LHit.Bounds         := RectF(LPx - 10, LPy - 10, LPx + 10, LPy + 10);
         FHitCache.Add(LHit);
         End;
      LBld.Close;

      FFillPaint.Color   := ChartWithAlpha(LClr, 58);
      FStrokePaint.Color := LClr;
      Var LPoly : ISkPath := LBld.Detach;
      aCanvas.DrawPath(LPoly, FFillPaint);
      aCanvas.DrawPath(LPoly, FStrokePaint);

      { Vértices }
      FFillPaint.Color := LClr;
      For Li := FHitCache.Count - LN To FHitCache.Count - 1 Do
         If (Li >= 0) And (Li < FHitCache.Count) Then
            aCanvas.DrawCircle(FHitCache[Li].AnchorPoint.X, FHitCache[Li].AnchorPoint.Y, 3.6, FFillPaint);
      End;
   End;
End;

Function TNeoRadarChart.HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit;
Var
   Li : Integer;
Begin
Result := TNeoChartHit.Empty;
For Li := FHitCache.Count - 1 DownTo 0 Do
   If FHitCache[Li].Bounds.Contains(aPt) Then
      Exit(FHitCache[Li]);
End;

{ Mini-DSLs & Fluente }

Function TNeoRadarChart.Legend : TNeoChartLegendPicker<TNeoRadarChart>;
Begin
Result := TNeoChartLegendPicker<TNeoRadarChart>.Make(Self);
End;

Function TNeoRadarChart.Tooltip : TNeoChartTooltipPicker<TNeoRadarChart>;
Begin
Result := TNeoChartTooltipPicker<TNeoRadarChart>.Make(Self);
End;

Function TNeoRadarChart.ValueFormat : TNeoChartFormatPicker<TNeoRadarChart>;
Begin
Result := TNeoChartFormatPicker<TNeoRadarChart>.Make(Self);
End;

Function TNeoRadarChart.Grid : TNeoRadarGridPicker;
Begin
Result := TNeoRadarGridPicker.Make(Self);
End;

Function TNeoRadarChart.Title(Const aText : String) : TNeoRadarChart;
Begin
Inherited Title(aText);
Result := Self;
End;

Function TNeoRadarChart.Subtitle(Const aText : String) : TNeoRadarChart;
Begin
Inherited Subtitle(aText);
Result := Self;
End;

Function TNeoRadarChart.Animate(Const aEnabled : Boolean) : TNeoRadarChart;
Begin
Inherited Animate(aEnabled);
Result := Self;
End;

Function TNeoRadarChart.Axes(Const aLabels : TArray<String>) : TNeoRadarChart;
Begin
FAxes := aLabels;
OnChartDataChanged;
Result := Self;
End;

Function TNeoRadarChart.MaxValue(Const aMax : Double) : TNeoRadarChart;
Begin
FMaxValue := Max(0, aMax);
InvalidateControl;
Result := Self;
End;

Function TNeoRadarChart.Rings(Const aCount : Integer) : TNeoRadarChart;
Begin
FRings := EnsureRange(aCount, 2, 10);
InvalidateControl;
Result := Self;
End;

Function TNeoRadarChart.AddSeries(Const aName : String; Const aValues : TArray<Double>;
   Const aColor : TAlphaColor) : TNeoRadarChart;
Begin
FSeries.Add(TNeoRadarSeries.Create(aName, aValues, aColor));
OnChartDataChanged;
Result := Self;
End;

Function TNeoRadarChart.ClearData : TNeoRadarChart;
Begin
FSeries.Clear;
FHitCache.Clear;
OnChartDataChanged;
Result := Self;
End;

Function TNeoRadarChart.OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoRadarChart;
Begin
Inherited OnSelect(aEvent);
Result := Self;
End;

End.
