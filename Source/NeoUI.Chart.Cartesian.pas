{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Chart.Cartesian — Gráficos Cartesianos 100% Skia GPU Nativo:
  Barras (Vertical/Horizontal, Clustered, Stacked, Stacked100, negativos),
  Linhas (Straight, Smooth Monotônica, Step, Dashed), Área com Gradiente,
  Scatter, Combo multi-série, Eixo Y Secundário, ReferenceLines e Crosshair.
*******************************************************************************}
Unit NeoUI.Chart.Cartesian;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   System.Diagnostics,
   FMX.Types,
   Data.DB,
   NeoUI.Interfaces,
   NeoUI.Chart.Types,
   NeoUI.Chart.Engine,
   NeoUI.Chart.Base;

Type
   TNeoCartesianChart  = Class;
   TNeoCartesianSeries = Class;

   { Mini-DSL: Estilo de Linha da Série }
   TNeoChartLinePicker = Record
   Private
      FSeries : TNeoCartesianSeries;
   Public
      Class Function Make(aSeries : TNeoCartesianSeries) : TNeoChartLinePicker; Static;
      Function Straight : TNeoCartesianSeries;
      Function Smooth   : TNeoCartesianSeries;
      Function Step     : TNeoCartesianSeries;
      Function Dashed   : TNeoCartesianSeries;
   End;

   { Mini-DSL: Estilo de Marcador da Série }
   TNeoChartMarkerPicker = Record
   Private
      FSeries : TNeoCartesianSeries;
   Public
      Class Function Make(aSeries : TNeoCartesianSeries) : TNeoChartMarkerPicker; Static;
      Function None     : TNeoCartesianSeries;
      Function Circle   : TNeoCartesianSeries;
      Function Square   : TNeoCartesianSeries;
      Function Diamond  : TNeoCartesianSeries;
      Function Triangle : TNeoCartesianSeries;
      Function Ring     : TNeoCartesianSeries;
   End;

   { Mini-DSL: Modo de Barras }
   TNeoChartBarModePicker = Record
   Private
      FOwner : TNeoCartesianChart;
   Public
      Class Function Make(aOwner : TNeoCartesianChart) : TNeoChartBarModePicker; Static;
      Function Clustered  : TNeoCartesianChart;
      Function Stacked    : TNeoCartesianChart;
      Function Stacked100 : TNeoCartesianChart;
   End;

   { Mini-DSL: Orientação }
   TNeoChartOrientationPicker = Record
   Private
      FOwner : TNeoCartesianChart;
   Public
      Class Function Make(aOwner : TNeoCartesianChart) : TNeoChartOrientationPicker; Static;
      Function Vertical   : TNeoCartesianChart;
      Function Horizontal : TNeoCartesianChart;
   End;

   TNeoCartesianSeries = Class
   Private
      FName          : String;
      FKind          : TNeoChartSeriesKind;
      FColor         : TAlphaColor;
      FLineMode      : TNeoChartLineMode;
      FMarkerKind    : TNeoChartMarkerKind;
      FMarkerSize    : Single;
      FThickness     : Single;
      FBarRadius     : Single;
      FAreaGradient  : Boolean;
      FShowValues    : Boolean;
      FColorByPoint  : Boolean;
      FSecondaryAxis : Boolean;
      FHidden        : Boolean;
      FPoints        : TList<TNeoChartPoint>;
   Public
      Constructor Create(Const aName : String; Const aKind : TNeoChartSeriesKind);
      Destructor  Destroy; Override;

      { API Fluente da Série }
      Function Clear : TNeoCartesianSeries;
      Function Add(Const aLabel : String; Const aValue : Double;
         Const aColor : TAlphaColor = TAlphaColors.Null; Const aTagStr : String = '') : TNeoCartesianSeries;
      Function AddValues(Const aLabels : TArray<String>; Const aValues : TArray<Double>) : TNeoCartesianSeries;
      Function Color(Const aColor : TAlphaColor) : TNeoCartesianSeries;
      Function Line : TNeoChartLinePicker;
      Function Marker : TNeoChartMarkerPicker;
      Function MarkerSize(Const aRadius : Single) : TNeoCartesianSeries;
      Function Thickness(Const aWidth : Single) : TNeoCartesianSeries;
      Function BarRadius(Const aRadius : Single) : TNeoCartesianSeries;
      Function AreaGradient(Const aEnabled : Boolean = True) : TNeoCartesianSeries;
      Function ShowValues(Const aShow : Boolean = True) : TNeoCartesianSeries;
      Function ColorByPoint(Const aEnabled : Boolean = True) : TNeoCartesianSeries;
      Function SecondaryAxis(Const aEnabled : Boolean = True) : TNeoCartesianSeries;
      Function FromJson(Const aJsonText : String; Const aLabelField : String = 'label';
         Const aValueField : String = 'value'; Const aColorField : String = 'color') : TNeoCartesianSeries;
      Function FromDataSet(aDataSet : TDataSet; Const aLabelField, aValueField : String;
         Const aColorField : String = '') : TNeoCartesianSeries;

      Property PropName          : String               Read FName;
      Property PropKind          : TNeoChartSeriesKind  Read FKind;
      Property PropColor         : TAlphaColor          Read FColor;
      Property PropLineMode      : TNeoChartLineMode    Read FLineMode;
      Property PropMarkerKind    : TNeoChartMarkerKind  Read FMarkerKind;
      Property PropMarkerSize    : Single               Read FMarkerSize;
      Property PropThickness     : Single               Read FThickness;
      Property PropBarRadius     : Single               Read FBarRadius;
      Property PropAreaGradient  : Boolean              Read FAreaGradient;
      Property PropShowValues    : Boolean              Read FShowValues;
      Property PropColorByPoint  : Boolean              Read FColorByPoint;
      Property PropSecondaryAxis : Boolean              Read FSecondaryAxis;
      Property PropHidden        : Boolean              Read FHidden Write FHidden;
      Property Points            : TList<TNeoChartPoint> Read FPoints;
   End;

   TNeoCartesianSeriesProc = Reference To Procedure(aSeries : TNeoCartesianSeries);

   TNeoChartSeriesKindPicker<T> = Record
   Private
      FApply : TProc<TNeoChartSeriesKind>;
      FBack  : T;
      Function Pick(Const aValue : TNeoChartSeriesKind) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoChartSeriesKind>; Const aBack : T) : TNeoChartSeriesKindPicker<T>; Static;
      Function Bar     : T;
      Function Line    : T;
      Function Area    : T;
      Function Scatter : T;
   End;

   TNeoCartesianChart = Class(TNeoChartBase)
   Private
      FSeries        : TObjectList<TNeoCartesianSeries>;
      FRefLines      : TList<TNeoChartRefLine>;
      FDefaultKind   : TNeoChartSeriesKind;
      FBarMode       : TNeoChartBarMode;
      FOrientation   : TNeoChartOrientation;
      FShowXAxis     : Boolean;
      FShowYAxis     : Boolean;
      FShowGridLines : Boolean;
      FAnchorZero    : Boolean;
      FBarGapRatio   : Single;
      FHitCache      : TList<TNeoChartHit>;
      FInnerPlot     : TRectF;
      FMinY, FMaxY   : Double;
      FMinY2, FMaxY2 : Double;
      FHasSecondary  : Boolean;
      Function  EnsureDefaultSeries : TNeoCartesianSeries;
      Function  CollectCategories : TArray<String>;
      Function  CountVisibleBars : Integer;
      Procedure ComputeScales(Const aCatCount : Integer; Out aTicks1, aTicks2 : TArray<Double>);
      Procedure DrawMarker(Const aCanvas : ISkCanvas; Const aKind : TNeoChartMarkerKind;
         Const aX, aY, aRadius : Single; Const aColor, aSurface : TAlphaColor);
      Procedure PaintVertical(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
      Procedure PaintHorizontal(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
   Protected
      Procedure CollectLegendItems(aItems : TList<TNeoChartLegendItem>); Override;
      Procedure ToggleLegendItem(Const aIndex : Integer); Override;
      Procedure PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single); Override;
      Function  HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Mini-DSLs fluentes tipadas }
      Function Legend      : TNeoChartLegendPicker<TNeoCartesianChart>;
      Function Tooltip     : TNeoChartTooltipPicker<TNeoCartesianChart>;
      Function ValueFormat : TNeoChartFormatPicker<TNeoCartesianChart>;
      Function BarMode     : TNeoChartBarModePicker;
      Function Orientation : TNeoChartOrientationPicker;

      { Configuração fluente tipada }
      Function Title(Const aText : String) : TNeoCartesianChart;
      Function Subtitle(Const aText : String) : TNeoCartesianChart;
      Function Animate(Const aEnabled : Boolean) : TNeoCartesianChart;
      Function AxisX(Const aShow : Boolean = True) : TNeoCartesianChart;
      Function AxisY(Const aShow : Boolean = True) : TNeoCartesianChart;
      Function GridLines(Const aShow : Boolean = True) : TNeoCartesianChart;
      Function AnchorZero(Const aEnabled : Boolean = True) : TNeoCartesianChart;
      Function DefaultSeriesKind : TNeoChartSeriesKindPicker<TNeoCartesianChart>;
      Function ReferenceLine(Const aValue : Double; Const aCaption : String = '';
         Const aColor : TAlphaColor = $FFEF4444; Const aDashed : Boolean = True) : TNeoCartesianChart;
      Function ClearRefLines : TNeoCartesianChart;
      Function ClearData : TNeoCartesianChart;

      { Séries multi-tipo (Combo) }
      Function BarSeries(Const aName : String; Const aBuild : TNeoCartesianSeriesProc = Nil) : TNeoCartesianChart;
      Function LineSeries(Const aName : String; Const aBuild : TNeoCartesianSeriesProc = Nil) : TNeoCartesianChart;
      Function AreaSeries(Const aName : String; Const aBuild : TNeoCartesianSeriesProc = Nil) : TNeoCartesianChart;
      Function ScatterSeries(Const aName : String; Const aBuild : TNeoCartesianSeriesProc = Nil) : TNeoCartesianChart;

      { Atalhos rápidos de série única }
      Function Add(Const aLabel : String; Const aValue : Double;
         Const aColor : TAlphaColor = TAlphaColors.Null; Const aTagStr : String = '') : TNeoCartesianChart;
      Function FromJson(Const aJsonText : String; Const aLabelField : String = 'label';
         Const aValueField : String = 'value'; Const aColorField : String = 'color') : TNeoCartesianChart;
      Function FromDataSet(aDataSet : TDataSet; Const aLabelField, aValueField : String;
         Const aColorField : String = '') : TNeoCartesianChart;
      Function OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoCartesianChart;
      Function OnHover(Const aEvent : TNeoChartSelectEvent) : TNeoCartesianChart;
      Function OnFormatValue(Const aEvent : TNeoChartFormatEvent) : TNeoCartesianChart;

      Property Series : TObjectList<TNeoCartesianSeries> Read FSeries;
   End;

Implementation

Uses
   NeoUI.Theme,
   NeoUI.Style.Neumorphism;

{ TNeoChartLinePicker }

Class Function TNeoChartLinePicker.Make(aSeries : TNeoCartesianSeries) : TNeoChartLinePicker;
Begin
Result.FSeries := aSeries;
End;

Function TNeoChartLinePicker.Straight : TNeoCartesianSeries;
Begin
FSeries.FLineMode := TNeoChartLineMode.Straight;
Result := FSeries;
End;

Function TNeoChartLinePicker.Smooth : TNeoCartesianSeries;
Begin
FSeries.FLineMode := TNeoChartLineMode.Smooth;
Result := FSeries;
End;

Function TNeoChartLinePicker.Step : TNeoCartesianSeries;
Begin
FSeries.FLineMode := TNeoChartLineMode.Step;
Result := FSeries;
End;

Function TNeoChartLinePicker.Dashed : TNeoCartesianSeries;
Begin
FSeries.FLineMode := TNeoChartLineMode.Dashed;
Result := FSeries;
End;

{ TNeoChartMarkerPicker }

Class Function TNeoChartMarkerPicker.Make(aSeries : TNeoCartesianSeries) : TNeoChartMarkerPicker;
Begin
Result.FSeries := aSeries;
End;

Function TNeoChartMarkerPicker.None : TNeoCartesianSeries;
Begin
FSeries.FMarkerKind := TNeoChartMarkerKind.None;
Result := FSeries;
End;

Function TNeoChartMarkerPicker.Circle : TNeoCartesianSeries;
Begin
FSeries.FMarkerKind := TNeoChartMarkerKind.Circle;
Result := FSeries;
End;

Function TNeoChartMarkerPicker.Square : TNeoCartesianSeries;
Begin
FSeries.FMarkerKind := TNeoChartMarkerKind.Square;
Result := FSeries;
End;

Function TNeoChartMarkerPicker.Diamond : TNeoCartesianSeries;
Begin
FSeries.FMarkerKind := TNeoChartMarkerKind.Diamond;
Result := FSeries;
End;

Function TNeoChartMarkerPicker.Triangle : TNeoCartesianSeries;
Begin
FSeries.FMarkerKind := TNeoChartMarkerKind.Triangle;
Result := FSeries;
End;

Function TNeoChartMarkerPicker.Ring : TNeoCartesianSeries;
Begin
FSeries.FMarkerKind := TNeoChartMarkerKind.Ring;
Result := FSeries;
End;

{ TNeoChartBarModePicker }

Class Function TNeoChartBarModePicker.Make(aOwner : TNeoCartesianChart) : TNeoChartBarModePicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoChartBarModePicker.Clustered : TNeoCartesianChart;
Begin
FOwner.FBarMode := TNeoChartBarMode.Clustered;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoChartBarModePicker.Stacked : TNeoCartesianChart;
Begin
FOwner.FBarMode := TNeoChartBarMode.Stacked;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoChartBarModePicker.Stacked100 : TNeoCartesianChart;
Begin
FOwner.FBarMode := TNeoChartBarMode.Stacked100;
FOwner.InvalidateControl;
Result := FOwner;
End;

{ TNeoChartOrientationPicker }

Class Function TNeoChartOrientationPicker.Make(aOwner : TNeoCartesianChart) : TNeoChartOrientationPicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoChartOrientationPicker.Vertical : TNeoCartesianChart;
Begin
FOwner.FOrientation := TNeoChartOrientation.Vertical;
FOwner.InvalidateControl;
Result := FOwner;
End;

Function TNeoChartOrientationPicker.Horizontal : TNeoCartesianChart;
Begin
FOwner.FOrientation := TNeoChartOrientation.Horizontal;
FOwner.InvalidateControl;
Result := FOwner;
End;

{ TNeoCartesianSeries }

Constructor TNeoCartesianSeries.Create(Const aName : String; Const aKind : TNeoChartSeriesKind);
Begin
Inherited Create;
FName          := aName;
FKind          := aKind;
FColor         := TAlphaColors.Null;
FLineMode      := TNeoChartLineMode.Smooth;
FMarkerKind    := TNeoChartMarkerKind.Circle;
FMarkerSize    := 4.0;
FThickness     := 2.8;
FBarRadius     := 6.0;
FAreaGradient  := (aKind = TNeoChartSeriesKind.Area);
FShowValues    := False;
FColorByPoint  := False;
FSecondaryAxis := False;
FHidden        := False;
FPoints        := TList<TNeoChartPoint>.Create;
End;

Destructor TNeoCartesianSeries.Destroy;
Begin
FPoints.Free;
Inherited Destroy;
End;

Function TNeoCartesianSeries.Clear : TNeoCartesianSeries;
Begin
FPoints.Clear;
Result := Self;
End;

Function TNeoCartesianSeries.Add(Const aLabel : String; Const aValue : Double;
   Const aColor : TAlphaColor; Const aTagStr : String) : TNeoCartesianSeries;
Begin
FPoints.Add(TNeoChartPoint.Create(aLabel, aValue, aColor, '', aTagStr));
Result := Self;
End;

Function TNeoCartesianSeries.AddValues(Const aLabels : TArray<String>; Const aValues : TArray<Double>) : TNeoCartesianSeries;
Var
   Li   : Integer;
   LLen : Integer;
   LLbl : String;
Begin
LLen := Length(aValues);
For Li := 0 To LLen - 1 Do
   Begin
   If Li < Length(aLabels) Then LLbl := aLabels[Li] Else LLbl := IntToStr(Li + 1);
   FPoints.Add(TNeoChartPoint.Create(LLbl, aValues[Li]));
   End;
Result := Self;
End;

Function TNeoCartesianSeries.Color(Const aColor : TAlphaColor) : TNeoCartesianSeries;
Begin
FColor := aColor;
Result := Self;
End;

Function TNeoCartesianSeries.Line : TNeoChartLinePicker;
Begin
Result := TNeoChartLinePicker.Make(Self);
End;

Function TNeoCartesianSeries.Marker : TNeoChartMarkerPicker;
Begin
Result := TNeoChartMarkerPicker.Make(Self);
End;

Function TNeoCartesianSeries.MarkerSize(Const aRadius : Single) : TNeoCartesianSeries;
Begin
FMarkerSize := Max(1.5, aRadius);
Result := Self;
End;

Function TNeoCartesianSeries.Thickness(Const aWidth : Single) : TNeoCartesianSeries;
Begin
FThickness := Max(1.0, aWidth);
Result := Self;
End;

Function TNeoCartesianSeries.BarRadius(Const aRadius : Single) : TNeoCartesianSeries;
Begin
FBarRadius := Max(0.0, aRadius);
Result := Self;
End;

Function TNeoCartesianSeries.AreaGradient(Const aEnabled : Boolean) : TNeoCartesianSeries;
Begin
FAreaGradient := aEnabled;
Result := Self;
End;

Function TNeoCartesianSeries.ShowValues(Const aShow : Boolean) : TNeoCartesianSeries;
Begin
FShowValues := aShow;
Result := Self;
End;

Function TNeoCartesianSeries.ColorByPoint(Const aEnabled : Boolean) : TNeoCartesianSeries;
Begin
FColorByPoint := aEnabled;
Result := Self;
End;

Function TNeoCartesianSeries.SecondaryAxis(Const aEnabled : Boolean) : TNeoCartesianSeries;
Begin
FSecondaryAxis := aEnabled;
Result := Self;
End;

Function TNeoCartesianSeries.FromJson(Const aJsonText, aLabelField, aValueField, aColorField : String) : TNeoCartesianSeries;
Var
   LPts : TArray<TNeoChartPoint>;
   LPt  : TNeoChartPoint;
Begin
FPoints.Clear;
LPts := ChartParseJsonPoints(aJsonText, aLabelField, aValueField, aColorField);
For LPt In LPts Do
   FPoints.Add(LPt);
Result := Self;
End;

Function TNeoCartesianSeries.FromDataSet(aDataSet : TDataSet; Const aLabelField, aValueField, aColorField : String) : TNeoCartesianSeries;
Var
   LPts : TArray<TNeoChartPoint>;
   LPt  : TNeoChartPoint;
Begin
FPoints.Clear;
LPts := ChartReadDataSetPoints(aDataSet, aLabelField, aValueField, aColorField);
For LPt In LPts Do
   FPoints.Add(LPt);
Result := Self;
End;

{ TNeoCartesianChart }

Constructor TNeoCartesianChart.Create;
Begin
Inherited Create;
FSeries        := TObjectList<TNeoCartesianSeries>.Create(True);
FRefLines      := TList<TNeoChartRefLine>.Create;
FHitCache      := TList<TNeoChartHit>.Create;
FDefaultKind   := TNeoChartSeriesKind.Bar;
FBarMode       := TNeoChartBarMode.Clustered;
FOrientation   := TNeoChartOrientation.Vertical;
FShowXAxis     := True;
FShowYAxis     := True;
FShowGridLines := True;
FAnchorZero    := True;
FBarGapRatio   := 0.28;
FMinY          := 0;
FMaxY          := 100;
FMinY2         := 0;
FMaxY2         := 100;
FHasSecondary  := False;
End;

Destructor TNeoCartesianChart.Destroy;
Begin
FHitCache.Free;
FRefLines.Free;
FSeries.Free;
Inherited Destroy;
End;

Function TNeoCartesianChart.EnsureDefaultSeries : TNeoCartesianSeries;
Begin
If FSeries.Count = 0 Then
   FSeries.Add(TNeoCartesianSeries.Create('', FDefaultKind));
Result := FSeries[0];
End;

Function TNeoCartesianChart.CollectCategories : TArray<String>;
Var
   LS     : TNeoCartesianSeries;
   LMax   : Integer;
   Li     : Integer;
   LFirst : TNeoCartesianSeries;
Begin
LMax   := 0;
LFirst := Nil;
For LS In FSeries Do
   Begin
   If LS.Points.Count > LMax Then
      Begin
      LMax   := LS.Points.Count;
      LFirst := LS;
      End;
   End;
SetLength(Result, LMax);
If LFirst <> Nil Then
   For Li := 0 To LMax - 1 Do
      Result[Li] := LFirst.Points[Li].LabelText;
End;

Function TNeoCartesianChart.CountVisibleBars : Integer;
Var
   LS : TNeoCartesianSeries;
Begin
Result := 0;
For LS In FSeries Do
   If (Not LS.FHidden) And (LS.FKind = TNeoChartSeriesKind.Bar) Then
      Inc(Result);
End;

Procedure TNeoCartesianChart.CollectLegendItems(aItems : TList<TNeoChartLegendItem>);
Var
   Li    : Integer;
   LItem : TNeoChartLegendItem;
   LS    : TNeoCartesianSeries;
Begin
If FSeries.Count = 0 Then Exit;
{ Se for série única sem nome, não exibe legenda redundante }
If (FSeries.Count = 1) And (FSeries[0].FName = '') Then Exit;

For Li := 0 To FSeries.Count - 1 Do
   Begin
   LS            := FSeries[Li];
   LItem.Index   := Li;
   LItem.Caption := LS.FName;
   If LItem.Caption = '' Then
      LItem.Caption := 'Série ' + IntToStr(Li + 1);
   LItem.Color   := ResolveChartColor(Li, LS.FColor);
   LItem.Hidden  := LS.FHidden;
   LItem.HitRect := TRectF.Empty;
   aItems.Add(LItem);
   End;
End;

Procedure TNeoCartesianChart.ToggleLegendItem(Const aIndex : Integer);
Begin
If (aIndex >= 0) And (aIndex < FSeries.Count) Then
   Begin
   FSeries[aIndex].FHidden := Not FSeries[aIndex].FHidden;
   MarkChartDirty(False);
   End;
End;

Procedure TNeoCartesianChart.ComputeScales(Const aCatCount : Integer; Out aTicks1, aTicks2 : TArray<Double>);
Var
   LMin1, LMax1 : Double;
   LMin2, LMax2 : Double;
   LHas1, LHas2 : Boolean;
   LS           : TNeoCartesianSeries;
   Li, Lj       : Integer;
   LPosSum      : Double;
   LNegSum      : Double;
   LV           : Double;
   LStep        : Double;
   LRef         : TNeoChartRefLine;
Begin
LHas1 := False; LMin1 := 0; LMax1 := 10;
LHas2 := False; LMin2 := 0; LMax2 := 10;
FHasSecondary := False;

If (FBarMode = TNeoChartBarMode.Stacked100) And (CountVisibleBars > 0) Then
   Begin
   LHas1 := True;
   LMin1 := 0;
   LMax1 := 100;
   End
Else
   Begin
   If (FBarMode = TNeoChartBarMode.Stacked) And (CountVisibleBars > 0) Then
      Begin
      For Li := 0 To aCatCount - 1 Do
         Begin
         LPosSum := 0;
         LNegSum := 0;
         For LS In FSeries Do
            Begin
            If LS.FHidden Or (LS.FKind <> TNeoChartSeriesKind.Bar) Or LS.FSecondaryAxis Then Continue;
            If Li < LS.Points.Count Then
               Begin
               LV := LS.Points[Li].Value;
               If LV >= 0 Then LPosSum := LPosSum + LV Else LNegSum := LNegSum + LV;
               End;
            End;
         If Not LHas1 Then
            Begin
            LMin1 := LNegSum;
            LMax1 := LPosSum;
            LHas1 := True;
            End
         Else
            Begin
            LMin1 := Min(LMin1, LNegSum);
            LMax1 := Max(LMax1, LPosSum);
            End;
         End;
      End;

   For LS In FSeries Do
      Begin
      If LS.FHidden Then Continue;
      If (FBarMode = TNeoChartBarMode.Stacked) And (LS.FKind = TNeoChartSeriesKind.Bar) And (Not LS.FSecondaryAxis) Then
         Continue;
      For Lj := 0 To LS.Points.Count - 1 Do
         Begin
         LV := LS.Points[Lj].Value;
         If LS.FSecondaryAxis Then
            Begin
            FHasSecondary := True;
            If Not LHas2 Then
               Begin
               LMin2 := LV; LMax2 := LV; LHas2 := True;
               End
            Else
               Begin
               LMin2 := Min(LMin2, LV);
               LMax2 := Max(LMax2, LV);
               End;
            End
         Else
            Begin
            If Not LHas1 Then
               Begin
               LMin1 := LV; LMax1 := LV; LHas1 := True;
               End
            Else
               Begin
               LMin1 := Min(LMin1, LV);
               LMax1 := Max(LMax1, LV);
               End;
            End;
         End;
      End;
   End;

For LRef In FRefLines Do
   Begin
   If Not LHas1 Then
      Begin
      LMin1 := LRef.Value; LMax1 := LRef.Value; LHas1 := True;
      End
   Else
      Begin
      LMin1 := Min(LMin1, LRef.Value);
      LMax1 := Max(LMax1, LRef.Value);
      End;
   End;

If Not LHas1 Then
   Begin
   LMin1 := 0; LMax1 := 100;
   End;

ComputeNiceScale(LMin1, LMax1, 5, FAnchorZero Or (CountVisibleBars > 0), FMinY, FMaxY, LStep, aTicks1);
If FHasSecondary Then
   ComputeNiceScale(LMin2, LMax2, 5, FAnchorZero, FMinY2, FMaxY2, LStep, aTicks2)
Else
   aTicks2 := Nil;
End;

Procedure TNeoCartesianChart.DrawMarker(Const aCanvas : ISkCanvas; Const aKind : TNeoChartMarkerKind;
   Const aX, aY, aRadius : Single; Const aColor, aSurface : TAlphaColor);
Var
   LBuilder : ISkPathBuilder;
Begin
If aKind = TNeoChartMarkerKind.None Then Exit;
If (NeoTheme.Style = TNeoThemeStyle.tsNeumorphism) And
   (aKind In [TNeoChartMarkerKind.Circle, TNeoChartMarkerKind.Ring]) Then
   Begin
   TNeoNeu.DrawRaisedSphere(aCanvas, TPointF.Create(aX, aY), Max(3.6, aRadius + 0.8), aColor);
   Exit;
   End;
FFillPaint.Shader        := Nil;
FFillPaint.ImageFilter   := Nil;
FStrokePaint.PathEffect  := Nil;

Case aKind Of
   TNeoChartMarkerKind.Circle:
      Begin
      FFillPaint.Color := aColor;
      aCanvas.DrawCircle(aX, aY, aRadius, FFillPaint);
      FStrokePaint.StrokeWidth := 1.5;
      FStrokePaint.Color       := aSurface;
      aCanvas.DrawCircle(aX, aY, aRadius, FStrokePaint);
      End;

   TNeoChartMarkerKind.Ring:
      Begin
      FFillPaint.Color := aSurface;
      aCanvas.DrawCircle(aX, aY, aRadius, FFillPaint);
      FStrokePaint.StrokeWidth := 2.2;
      FStrokePaint.Color       := aColor;
      aCanvas.DrawCircle(aX, aY, aRadius, FStrokePaint);
      End;

   TNeoChartMarkerKind.Square:
      Begin
      FFillPaint.Color := aColor;
      aCanvas.DrawRect(RectF(aX - aRadius, aY - aRadius, aX + aRadius, aY + aRadius), FFillPaint);
      End;

   TNeoChartMarkerKind.Diamond:
      Begin
      LBuilder := FPathBuilder;
      LBuilder.MoveTo(aX, aY - aRadius * 1.15);
      LBuilder.LineTo(aX + aRadius * 1.15, aY);
      LBuilder.LineTo(aX, aY + aRadius * 1.15);
      LBuilder.LineTo(aX - aRadius * 1.15, aY);
      LBuilder.Close;
      FFillPaint.Color := aColor;
      aCanvas.DrawPath(LBuilder.Detach, FFillPaint);
      End;

   TNeoChartMarkerKind.Triangle:
      Begin
      LBuilder := FPathBuilder;
      LBuilder.MoveTo(aX, aY - aRadius * 1.2);
      LBuilder.LineTo(aX + aRadius * 1.15, aY + aRadius * 0.95);
      LBuilder.LineTo(aX - aRadius * 1.15, aY + aRadius * 0.95);
      LBuilder.Close;
      FFillPaint.Color := aColor;
      aCanvas.DrawPath(LBuilder.Detach, FFillPaint);
      End;
   End;
End;

Procedure TNeoCartesianChart.PaintChart(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Begin
FHitCache.Clear;
If FSeries.Count = 0 Then Exit;
If FOrientation = TNeoChartOrientation.Horizontal Then
   PaintHorizontal(aCanvas, aPlotRect, aAnim)
Else
   PaintVertical(aCanvas, aPlotRect, aAnim);
End;

Procedure TNeoCartesianChart.PaintVertical(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LCats       : TArray<String>;
   LCatCount   : Integer;
   LTicks1     : TArray<Double>;
   LTicks2     : TArray<Double>;
   LAxisFont   : ISkFont;
   LValFont    : ISkFont;
   LGridPaint  : ISkPaint;
   LTxtPaint   : ISkPaint;
   LPaint      : ISkPaint;
   LLeftMargin : Single;
   LRightMarg  : Single;
   LBotMargin  : Single;
   LTopMargin  : Single;
   Li, Ls      : Integer;
   LYPos       : Single;
   LXPos       : Single;
   LZeroY      : Single;
   LSlotW      : Single;
   LBarCount   : Integer;
   LBarIdx     : Integer;
   LGroupW     : Single;
   LBarW       : Single;
   LStackPos   : TArray<Double>;
   LStackNeg   : TArray<Double>;
   LStackTot   : TArray<Double>;
   LSeries     : TNeoCartesianSeries;
   LSerColor   : TAlphaColor;
   LPtColor    : TAlphaColor;
   LV, LBaseV  : Double;
   LTopY, LBotY: Single;
   LRect       : TRectF;
   LRRect      : ISkRoundRect;
   LHit        : TNeoChartHit;
   LPts        : TArray<TPointF>;
   LPath       : ISkPath;
   LAreaBld    : ISkPathBuilder;
   LRef        : TNeoChartRefLine;
   LStepLbl    : Integer;
   LStr        : String;
   LRange1     : Double;
   LRange2     : Double;
   LSurface    : TAlphaColor;
   LIsNeu      : Boolean;
   LTok        : TNeoNeuTokens;
   LNeuBars    : TArray<TRectF>;
   LNeuBarRad  : TArray<Single>;
   LNeuBarClr  : TArray<TAlphaColor>;
   LNeuBarTxt  : TArray<String>;
   LNeuBarCnt  : Integer;
   Lk          : Integer;
   LBarRad     : Single;
   LDrawClr    : TAlphaColor;

   Function ValToY(Const aVal : Double; Const aSec : Boolean) : Single;
   Var
      LMinV, LRng : Double;
   Begin
   If aSec Then
      Begin
      LMinV := FMinY2;
      LRng  := LRange2;
      End
   Else
      Begin
      LMinV := FMinY;
      LRng  := LRange1;
      End;
   Result := FInnerPlot.Bottom - ((aVal - LMinV) / LRng) * FInnerPlot.Height;
   End;

Begin
LCats     := CollectCategories;
LCatCount := Length(LCats);
If LCatCount = 0 Then Exit;

ComputeScales(LCatCount, LTicks1, LTicks2);
LRange1 := Max(1e-9, FMaxY - FMinY);
LRange2 := Max(1e-9, FMaxY2 - FMinY2);

LAxisFont := MakeFont(10.5, False);
LValFont  := MakeFont(10.0, True);
LSurface  := ThemeSurfaceColor;
LIsNeu    := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
If LIsNeu Then
   LTok := TNeoNeu.ActiveTokens;

{ Calcula margens dos eixos com base no texto real }
LLeftMargin := 8;
If FShowYAxis Then
   Begin
   For Li := 0 To High(LTicks1) Do
      LLeftMargin := Max(LLeftMargin, LAxisFont.MeasureText(FormatValue(LTicks1[Li])) + 12);
   LLeftMargin := Min(LLeftMargin, aPlotRect.Width * 0.28);
   End;

LRightMarg := 8;
If FShowYAxis And FHasSecondary Then
   Begin
   For Li := 0 To High(LTicks2) Do
      LRightMarg := Max(LRightMarg, LAxisFont.MeasureText(FormatValue(LTicks2[Li])) + 12);
   LRightMarg := Min(LRightMarg, aPlotRect.Width * 0.22);
   End;

LBotMargin := 6;
If FShowXAxis Then LBotMargin := 24;
LTopMargin := 10;

FInnerPlot := RectF(
   aPlotRect.Left + LLeftMargin,
   aPlotRect.Top + LTopMargin,
   Max(aPlotRect.Left + LLeftMargin + 20, aPlotRect.Right - LRightMarg),
   Max(aPlotRect.Top + LTopMargin + 20, aPlotRect.Bottom - LBotMargin));

FGridPaint.StrokeWidth := 1;
FGridPaint.Color       := ThemeGridColor;
FTextPaint.Color       := ThemeMutedTextColor;

{ 1. Grade horizontal + Eixo Y principal }
For Li := 0 To High(LTicks1) Do
   Begin
   LYPos := ValToY(LTicks1[Li], False);
   If FShowGridLines Then
      Begin
      If LIsNeu Then
         Begin
         FGridPaint.StrokeWidth := 1.0;
         FGridPaint.Color       := ChartWithAlpha(LTok.DarkShadow, 115);
         aCanvas.DrawLine(FInnerPlot.Left, LYPos, FInnerPlot.Right, LYPos, FGridPaint);
         FGridPaint.Color       := ChartWithAlpha(LTok.LightShadow, 195);
         aCanvas.DrawLine(FInnerPlot.Left, LYPos + 1.0, FInnerPlot.Right, LYPos + 1.0, FGridPaint);
         End
      Else
         aCanvas.DrawLine(FInnerPlot.Left, LYPos, FInnerPlot.Right, LYPos, FGridPaint);
      End;
   If FShowYAxis Then
      Begin
      LStr := FormatValue(LTicks1[Li]);
      aCanvas.DrawSimpleText(LStr,
         FInnerPlot.Left - 8 - LAxisFont.MeasureText(LStr),
         LYPos + 3.5, LAxisFont, FTextPaint);
      End;
   End;

{ 1b. Eixo Y secundário (direito) }
If FShowYAxis And FHasSecondary Then
   For Li := 0 To High(LTicks2) Do
      Begin
      LYPos := ValToY(LTicks2[Li], True);
      LStr  := FormatValue(LTicks2[Li]);
      aCanvas.DrawSimpleText(LStr, FInnerPlot.Right + 8, LYPos + 3.5, LAxisFont, FTextPaint);
      End;

{ 2. Eixo X (com auto-skip para nunca sobrepor em mobile) }
LSlotW := FInnerPlot.Width / LCatCount;
If FShowXAxis Then
   Begin
   LStepLbl := Max(1, Ceil(52 / Max(1, LSlotW)));
   For Li := 0 To LCatCount - 1 Do
      Begin
      If (Li Mod LStepLbl <> 0) And (Li <> LCatCount - 1) Then Continue;
      LXPos := FInnerPlot.Left + (Li + 0.5) * LSlotW;
      LStr  := LCats[Li];
      Var LLblW : Single := LAxisFont.MeasureText(LStr);
      If LLblW <= (LSlotW * LStepLbl - 4) Then
         aCanvas.DrawSimpleText(LStr, LXPos - LLblW * 0.5,
            FInnerPlot.Bottom + 16, LAxisFont, FTextPaint)
      Else
         DrawTextEllipsis(aCanvas, LStr, FInnerPlot.Left + Li * LSlotW + 2,
            FInnerPlot.Bottom + 16, Max(16, LSlotW * LStepLbl - 4), LAxisFont, FTextPaint);
      End;
   End;

{ 3. Linha de base Y = 0 }
LZeroY := EnsureRange(ValToY(0, False), FInnerPlot.Top, FInnerPlot.Bottom);
If (FMinY < 0) And (FMaxY > 0) Then
   Begin
   FGridPaint.Color       := ThemeBorderColor;
   FGridPaint.StrokeWidth := 1.25;
   aCanvas.DrawLine(FInnerPlot.Left, LZeroY, FInnerPlot.Right, LZeroY, FGridPaint);
   End;

{ 4. Séries de Barras }
LBarCount := CountVisibleBars;
If LBarCount > 0 Then
   Begin
   SetLength(LStackPos, LCatCount);
   SetLength(LStackNeg, LCatCount);
   SetLength(LStackTot, LCatCount);

   If FBarMode = TNeoChartBarMode.Stacked100 Then
      For Li := 0 To LCatCount - 1 Do
         Begin
         LStackTot[Li] := 0;
         For Ls := 0 To FSeries.Count - 1 Do
            If (Not FSeries[Ls].FHidden) And (FSeries[Ls].FKind = TNeoChartSeriesKind.Bar) And (Li < FSeries[Ls].Points.Count) Then
               LStackTot[Li] := LStackTot[Li] + Abs(FSeries[Ls].Points[Li].Value);
         End;

   LGroupW := LSlotW * (1.0 - FBarGapRatio);
   If FBarMode = TNeoChartBarMode.Clustered Then
      LBarW := Max(3, (LGroupW - (LBarCount - 1) * 3) / LBarCount)
   Else
      LBarW := Max(4, LGroupW);

   FFillPaint.Shader      := Nil;
   FFillPaint.ImageFilter := Nil;
   LNeuBarCnt             := 0;
   If LIsNeu Then
      Begin
      SetLength(LNeuBars,   LBarCount * LCatCount);
      SetLength(LNeuBarRad, LBarCount * LCatCount);
      SetLength(LNeuBarClr, LBarCount * LCatCount);
      SetLength(LNeuBarTxt, LBarCount * LCatCount);
      End;

   LBarIdx := 0;
   For Ls := 0 To FSeries.Count - 1 Do
      Begin
      LSeries := FSeries[Ls];
      If LSeries.FHidden Or (LSeries.FKind <> TNeoChartSeriesKind.Bar) Then Continue;
      LSerColor := ResolveChartColor(Ls, LSeries.FColor);

      For Li := 0 To Min(LCatCount, LSeries.Points.Count) - 1 Do
         Begin
         LV := LSeries.Points[Li].Value;
         If FBarMode = TNeoChartBarMode.Stacked100 Then
            Begin
            If LStackTot[Li] > 0 Then
               LV := (Abs(LV) / LStackTot[Li]) * 100.0
            Else
               LV := 0;
            End;

         If FBarMode = TNeoChartBarMode.Clustered Then
            Begin
            LXPos  := FInnerPlot.Left + Li * LSlotW + (LSlotW - LGroupW) * 0.5 + LBarIdx * (LBarW + 3);
            LBaseV := 0;
            End
         Else
            Begin
            LXPos := FInnerPlot.Left + Li * LSlotW + (LSlotW - LBarW) * 0.5;
            If LV >= 0 Then
               Begin
               LBaseV        := LStackPos[Li];
               LStackPos[Li] := LStackPos[Li] + LV;
               End
            Else
               Begin
               LBaseV        := LStackNeg[Li];
               LStackNeg[Li] := LStackNeg[Li] + LV;
               End;
            End;

         LBotY := ValToY(LBaseV, LSeries.FSecondaryAxis);
         LTopY := ValToY(LBaseV + LV * aAnim, LSeries.FSecondaryAxis);
         LRect := RectF(LXPos, Min(LTopY, LBotY), LXPos + LBarW, Max(LTopY, LBotY));
         If LRect.Height < 1.5 Then LRect.Top := LRect.Bottom - 1.5;

         If LSeries.Points[Li].Color <> TAlphaColors.Null Then
            LPtColor := LSeries.Points[Li].Color
         Else If LSeries.FColorByPoint Then
            LPtColor := ResolveChartColor(Li, TAlphaColors.Null)
         Else
            LPtColor := LSerColor;

         If HoverHit.Valid And (HoverHit.SeriesIndex = Ls) And (HoverHit.PointIndex = Li) Then
            LDrawClr := ChartBlendColor(LPtColor, $FFFFFFFF, 0.16)
         Else
            LDrawClr := LPtColor;

         LBarRad := Min(LSeries.FBarRadius, Min(LBarW, LRect.Height) * 0.45);
         If LIsNeu Then
            Begin
            If LNeuBarCnt >= Length(LNeuBars) Then
               Begin
               SetLength(LNeuBars,   LNeuBarCnt + 16);
               SetLength(LNeuBarRad, LNeuBarCnt + 16);
               SetLength(LNeuBarClr, LNeuBarCnt + 16);
               SetLength(LNeuBarTxt, LNeuBarCnt + 16);
               End;
            LNeuBars[LNeuBarCnt]   := LRect;
            LNeuBarRad[LNeuBarCnt] := LBarRad;
            LNeuBarClr[LNeuBarCnt] := LDrawClr;
            If LSeries.FShowValues And (aAnim > 0.75) Then
               LNeuBarTxt[LNeuBarCnt] := FormatValue(LSeries.Points[Li].Value)
            Else
               LNeuBarTxt[LNeuBarCnt] := '';
            Inc(LNeuBarCnt);
            End
         Else
            Begin
            FFillPaint.Color := LDrawClr;
            aCanvas.DrawRoundRect(LRect,
               Min(LSeries.FBarRadius, LBarW * 0.45),
               Min(LSeries.FBarRadius, LRect.Height * 0.45),
               FFillPaint);

            If LSeries.FShowValues And (aAnim > 0.75) Then
               Begin
               LStr := FormatValue(LSeries.Points[Li].Value);
               FTextPaint.Color := ThemeTextColor;
               aCanvas.DrawSimpleText(LStr,
                  LRect.Left + (LRect.Width - LValFont.MeasureText(LStr)) * 0.5,
                  LRect.Top - 5, LValFont, FTextPaint);
               FTextPaint.Color := ThemeMutedTextColor;
               End;
            End;

         LHit                := TNeoChartHit.Empty;
         LHit.Valid          := True;
         LHit.SeriesIndex    := Ls;
         LHit.PointIndex     := Li;
         LHit.SeriesName     := LSeries.FName;
         LHit.LabelText      := LSeries.Points[Li].LabelText;
         LHit.Value          := LSeries.Points[Li].Value;
         LHit.FormattedValue := FormatValue(LSeries.Points[Li].Value);
         LHit.Color          := LPtColor;
         LHit.Bounds         := LRect;
         LHit.AnchorPoint    := TPointF.Create(LRect.Left + LRect.Width * 0.5, LRect.Top);
         LHit.TagStr         := LSeries.Points[Li].TagStr;
         FHitCache.Add(LHit);
         End;
      Inc(LBarIdx);
      End;

   If LIsNeu And (LNeuBarCnt > 0) Then
      Begin
      { Passe 1: sombras externas de todas as barras atrás das colunas }
      For Lk := 0 To LNeuBarCnt - 1 Do
         TNeoNeu.DrawRaisedShadowsOnly(aCanvas, LNeuBars[Lk],
            LNeuBarRad[Lk], LNeuBarRad[Lk], LNeuBarRad[Lk], LNeuBarRad[Lk], TNeoNeuDepth.ndNormal);
      { Passe 2: colunas 3D convexas + chanfro especular + valores }
      For Lk := 0 To LNeuBarCnt - 1 Do
         Begin
         TNeoNeu.DrawRaisedSurfaceOnly(aCanvas, LNeuBars[Lk],
            LNeuBarRad[Lk], LNeuBarRad[Lk], LNeuBarRad[Lk], LNeuBarRad[Lk],
            TNeoNeuSurface.nsConvex, LNeuBarClr[Lk]);
         If LNeuBarTxt[Lk] <> '' Then
            Begin
            FTextPaint.Color := ThemeTextColor;
            aCanvas.DrawSimpleText(LNeuBarTxt[Lk],
               LNeuBars[Lk].Left + (LNeuBars[Lk].Width - LValFont.MeasureText(LNeuBarTxt[Lk])) * 0.5,
               LNeuBars[Lk].Top - 5, LValFont, FTextPaint);
            FTextPaint.Color := ThemeMutedTextColor;
            End;
         End;
      End;
   End;

{ 5. Séries de Linha / Área / Scatter }
For Ls := 0 To FSeries.Count - 1 Do
   Begin
   LSeries := FSeries[Ls];
   If LSeries.FHidden Or (LSeries.FKind = TNeoChartSeriesKind.Bar) Then Continue;
   If LSeries.Points.Count = 0 Then Continue;
   LSerColor := ResolveChartColor(Ls, LSeries.FColor);

   SetLength(LPts, Min(LCatCount, LSeries.Points.Count));
   For Li := 0 To High(LPts) Do
      Begin
      LXPos := FInnerPlot.Left + (Li + 0.5) * LSlotW;
      LYPos := ValToY(LSeries.Points[Li].Value * aAnim, LSeries.FSecondaryAxis);
      LPts[Li] := TPointF.Create(LXPos, LYPos);
      End;

   If LSeries.FKind <> TNeoChartSeriesKind.Scatter Then
      Begin
      Case LSeries.FLineMode Of
         TNeoChartLineMode.Smooth: LPath := BuildMonotonicSpline(LPts, FPathBuilder);
         TNeoChartLineMode.Step:   LPath := BuildStepPath(LPts, FPathBuilder);
      Else
         LPath := BuildPolylinePath(LPts, FPathBuilder);
         End;

      { Preenchimento de área com gradiente vertical }
      If (LSeries.FKind = TNeoChartSeriesKind.Area) Or LSeries.FAreaGradient Then
         Begin
         LAreaBld := FPathBuilder;
         LAreaBld.AddPath(LPath);
         LAreaBld.LineTo(LPts[High(LPts)].X, LZeroY);
         LAreaBld.LineTo(LPts[0].X, LZeroY);
         LAreaBld.Close;

         FFillPaint.ImageFilter := Nil;
         FFillPaint.Shader      := TSkShader.MakeGradientLinear(
            TPointF.Create(0, FInnerPlot.Top),
            TPointF.Create(0, LZeroY),
            ChartWithAlpha(LSerColor, 90),
            ChartWithAlpha(LSerColor, 6),
            TSkTileMode.Clamp);
         aCanvas.DrawPath(LAreaBld.Detach, FFillPaint);
         FFillPaint.Shader := Nil;
         End;

      { Traço da linha }
      If LIsNeu And (LSeries.FLineMode <> TNeoChartLineMode.Dashed) Then
         TNeoNeu.DrawRaisedAccentPath(aCanvas, LPath, Max(2.8, LSeries.FThickness + 0.8), LSerColor)
      Else
         Begin
         FStrokePaint.StrokeWidth := LSeries.FThickness;
         FStrokePaint.StrokeCap   := TSkStrokeCap.Round;
         FStrokePaint.StrokeJoin  := TSkStrokeJoin.Round;
         FStrokePaint.Color       := LSerColor;
         If LSeries.FLineMode = TNeoChartLineMode.Dashed Then
            FStrokePaint.PathEffect := FDashEffect75
         Else
            FStrokePaint.PathEffect := Nil;
         aCanvas.DrawPath(LPath, FStrokePaint);
         FStrokePaint.PathEffect := Nil;
         End;
      End;

   { Marcadores + HitCache }
   For Li := 0 To High(LPts) Do
      Begin
      If LSeries.Points[Li].Color <> TAlphaColors.Null Then
         LPtColor := LSeries.Points[Li].Color
      Else
         LPtColor := LSerColor;

      If (LSeries.FMarkerKind <> TNeoChartMarkerKind.None) Or (LSeries.FKind = TNeoChartSeriesKind.Scatter) Then
         Begin
         Var LR : Single := LSeries.FMarkerSize;
         If HoverHit.Valid And (HoverHit.SeriesIndex = Ls) And (HoverHit.PointIndex = Li) Then
            LR := LR + 2.2;
         DrawMarker(aCanvas, LSeries.FMarkerKind, LPts[Li].X, LPts[Li].Y, LR, LPtColor, LSurface);
         End;

      If LSeries.FShowValues And (aAnim > 0.75) Then
         Begin
         LStr := FormatValue(LSeries.Points[Li].Value);
         FTextPaint.Color := ThemeTextColor;
         aCanvas.DrawSimpleText(LStr,
            LPts[Li].X - LValFont.MeasureText(LStr) * 0.5,
            LPts[Li].Y - 9, LValFont, FTextPaint);
         FTextPaint.Color := ThemeMutedTextColor;
         End;

      LHit                := TNeoChartHit.Empty;
      LHit.Valid          := True;
      LHit.SeriesIndex    := Ls;
      LHit.PointIndex     := Li;
      LHit.SeriesName     := LSeries.FName;
      LHit.LabelText      := LSeries.Points[Li].LabelText;
      LHit.Value          := LSeries.Points[Li].Value;
      LHit.FormattedValue := FormatValue(LSeries.Points[Li].Value);
      LHit.Color          := LPtColor;
      LHit.AnchorPoint    := LPts[Li];
      LHit.Bounds         := RectF(LPts[Li].X - 14, LPts[Li].Y - 14, LPts[Li].X + 14, LPts[Li].Y + 14);
      LHit.TagStr         := LSeries.Points[Li].TagStr;
      FHitCache.Add(LHit);
      End;
   End;

{ 6. Linhas de Referência / Meta }
For LRef In FRefLines Do
   Begin
   LYPos := ValToY(LRef.Value, False);
   If (LYPos < FInnerPlot.Top - 2) Or (LYPos > FInnerPlot.Bottom + 2) Then Continue;
   FStrokePaint.StrokeWidth := 1.6;
   FStrokePaint.Color       := LRef.Color;
   If LRef.Dashed Then
      FStrokePaint.PathEffect := FDashEffect64
   Else
      FStrokePaint.PathEffect := Nil;
   aCanvas.DrawLine(FInnerPlot.Left, LYPos, FInnerPlot.Right, LYPos, FStrokePaint);
   FStrokePaint.PathEffect := Nil;

   If LRef.Caption <> '' Then
      Begin
      Var LW : Single := LValFont.MeasureText(LRef.Caption) + 12;
      LRect  := RectF(FInnerPlot.Right - LW, LYPos - 18, FInnerPlot.Right, LYPos - 2);
      If LIsNeu Then
         TNeoNeu.DrawRaisedRect(aCanvas, LRect, 5.0, TNeoNeuDepth.ndSubtle, TNeoNeuSurface.nsConvex, LRef.Color)
      Else
         Begin
         FFillPaint.Shader      := Nil;
         FFillPaint.ImageFilter := Nil;
         FFillPaint.Color       := LRef.Color;
         aCanvas.DrawRoundRect(LRect, 4, 4, FFillPaint);
         End;
      FTextPaint.Color := $FFFFFFFF;
      aCanvas.DrawSimpleText(LRef.Caption, LRect.Left + 6, LRect.Bottom - 4, LValFont, FTextPaint);
      FTextPaint.Color := ThemeMutedTextColor;
      End;
   End;

{ 7. Crosshair Vertical }
If (TooltipMode = TNeoChartTooltipMode.Crosshair) And IsHovering And FInnerPlot.Contains(HoverPos) Then
   Begin
   FStrokePaint.StrokeWidth := 1;
   FStrokePaint.Color       := ChartWithAlpha(ThemeTextColor, 95);
   FStrokePaint.PathEffect  := FDashEffect44;
   If HoverHit.Valid Then
      LXPos := HoverHit.AnchorPoint.X
   Else
      LXPos := HoverPos.X;
   aCanvas.DrawLine(LXPos, FInnerPlot.Top, LXPos, FInnerPlot.Bottom, FStrokePaint);
   FStrokePaint.PathEffect := Nil;
   End;
End;

Procedure TNeoCartesianChart.PaintHorizontal(Const aCanvas : ISkCanvas; Const aPlotRect : TRectF; Const aAnim : Single);
Var
   LCats       : TArray<String>;
   LCatCount   : Integer;
   LTicks1     : TArray<Double>;
   LTicks2     : TArray<Double>;
   LAxisFont   : ISkFont;
   LValFont    : ISkFont;
   LGridPaint  : ISkPaint;
   LTxtPaint   : ISkPaint;
   LPaint      : ISkPaint;
   LLeftMargin : Single;
   LBotMargin  : Single;
   Li, Ls      : Integer;
   LXPos       : Single;
   LYPos       : Single;
   LSlotH      : Single;
   LBarCount   : Integer;
   LBarIdx     : Integer;
   LGroupH     : Single;
   LBarH       : Single;
   LSeries     : TNeoCartesianSeries;
   LSerColor   : TAlphaColor;
   LPtColor    : TAlphaColor;
   LRange1     : Double;
   LX0, LX1    : Single;
   LRect       : TRectF;
   LHit        : TNeoChartHit;
   LStr        : String;
   LIsNeu      : Boolean;
   LTok        : TNeoNeuTokens;
   LBarRad     : Single;
   LDrawClr    : TAlphaColor;
   LNeuBars    : TArray<TRectF>;
   LNeuBarRad  : TArray<Single>;
   LNeuBarClr  : TArray<TAlphaColor>;
   LNeuBarTxt  : TArray<String>;
   LNeuBarCnt  : Integer;
   Lk          : Integer;

   Function ValToX(Const aVal : Double) : Single;
   Begin
   Result := FInnerPlot.Left + ((aVal - FMinY) / LRange1) * FInnerPlot.Width;
   End;

Begin
LCats     := CollectCategories;
LCatCount := Length(LCats);
If LCatCount = 0 Then Exit;

ComputeScales(LCatCount, LTicks1, LTicks2);
LRange1   := Max(1e-9, FMaxY - FMinY);
LAxisFont := MakeFont(10.5, False);
LValFont  := MakeFont(10.0, True);

LLeftMargin := 10;
If FShowYAxis Then
   Begin
   For Li := 0 To LCatCount - 1 Do
      LLeftMargin := Max(LLeftMargin, LAxisFont.MeasureText(LCats[Li]) + 14);
   LLeftMargin := Min(LLeftMargin, aPlotRect.Width * 0.32);
   End;
LBotMargin := 6;
If FShowXAxis Then LBotMargin := 22;

FInnerPlot := RectF(
   aPlotRect.Left + LLeftMargin,
   aPlotRect.Top + 6,
   Max(aPlotRect.Left + LLeftMargin + 20, aPlotRect.Right - 14),
   Max(aPlotRect.Top + 26, aPlotRect.Bottom - LBotMargin));

FGridPaint.StrokeWidth := 1;
FGridPaint.Color       := ThemeGridColor;
FTextPaint.Color       := ThemeMutedTextColor;
LIsNeu                 := NeoTheme.Style = TNeoThemeStyle.tsNeumorphism;
If LIsNeu Then
   LTok := TNeoNeu.ActiveTokens;

{ Grade vertical + eixo X numérico }
For Li := 0 To High(LTicks1) Do
   Begin
   LXPos := ValToX(LTicks1[Li]);
   If FShowGridLines Then
      Begin
      If LIsNeu Then
         Begin
         FGridPaint.StrokeWidth := 1.0;
         FGridPaint.Color       := ChartWithAlpha(LTok.DarkShadow, 115);
         aCanvas.DrawLine(LXPos, FInnerPlot.Top, LXPos, FInnerPlot.Bottom, FGridPaint);
         FGridPaint.Color       := ChartWithAlpha(LTok.LightShadow, 195);
         aCanvas.DrawLine(LXPos + 1.0, FInnerPlot.Top, LXPos + 1.0, FInnerPlot.Bottom, FGridPaint);
         End
      Else
         aCanvas.DrawLine(LXPos, FInnerPlot.Top, LXPos, FInnerPlot.Bottom, FGridPaint);
      End;
   If FShowXAxis Then
      Begin
      LStr := FormatValue(LTicks1[Li]);
      aCanvas.DrawSimpleText(LStr, LXPos - LAxisFont.MeasureText(LStr) * 0.5,
         FInnerPlot.Bottom + 15, LAxisFont, FTextPaint);
      End;
   End;

LSlotH    := FInnerPlot.Height / LCatCount;
LBarCount := Max(1, CountVisibleBars);
LGroupH   := LSlotH * (1.0 - FBarGapRatio);
LBarH     := Max(4, (LGroupH - (LBarCount - 1) * 3) / LBarCount);

{ Labels de categoria à esquerda }
If FShowYAxis Then
   For Li := 0 To LCatCount - 1 Do
      Begin
      LYPos := FInnerPlot.Top + (Li + 0.5) * LSlotH + 4;
      DrawTextEllipsis(aCanvas, LCats[Li], aPlotRect.Left, LYPos, LLeftMargin - 8, LAxisFont, FTextPaint);
      End;

FFillPaint.Shader      := Nil;
FFillPaint.ImageFilter := Nil;
LNeuBarCnt             := 0;
If LIsNeu Then
   Begin
   SetLength(LNeuBars,   LBarCount * LCatCount);
   SetLength(LNeuBarRad, LBarCount * LCatCount);
   SetLength(LNeuBarClr, LBarCount * LCatCount);
   SetLength(LNeuBarTxt, LBarCount * LCatCount);
   End;

LBarIdx := 0;
For Ls := 0 To FSeries.Count - 1 Do
   Begin
   LSeries := FSeries[Ls];
   If LSeries.FHidden Then Continue;
   LSerColor := ResolveChartColor(Ls, LSeries.FColor);
   For Li := 0 To Min(LCatCount, LSeries.Points.Count) - 1 Do
      Begin
      LYPos := FInnerPlot.Top + Li * LSlotH + (LSlotH - LGroupH) * 0.5 + LBarIdx * (LBarH + 3);
      LX0   := ValToX(0);
      LX1   := ValToX(LSeries.Points[Li].Value * aAnim);
      LRect := RectF(Min(LX0, LX1), LYPos, Max(LX0, LX1), LYPos + LBarH);
      If LRect.Width < 2 Then LRect.Right := LRect.Left + 2;

      If LSeries.Points[Li].Color <> TAlphaColors.Null Then
         LPtColor := LSeries.Points[Li].Color
      Else If LSeries.FColorByPoint Then
         LPtColor := ResolveChartColor(Li, TAlphaColors.Null)
      Else
         LPtColor := LSerColor;

      If HoverHit.Valid And (HoverHit.SeriesIndex = Ls) And (HoverHit.PointIndex = Li) Then
         LDrawClr := ChartBlendColor(LPtColor, $FFFFFFFF, 0.16)
      Else
         LDrawClr := LPtColor;

      LBarRad := Min(LSeries.FBarRadius, Min(LBarH, LRect.Width) * 0.45);
      If LIsNeu Then
         Begin
         If LNeuBarCnt >= Length(LNeuBars) Then
            Begin
            SetLength(LNeuBars,   LNeuBarCnt + 16);
            SetLength(LNeuBarRad, LNeuBarCnt + 16);
            SetLength(LNeuBarClr, LNeuBarCnt + 16);
            SetLength(LNeuBarTxt, LNeuBarCnt + 16);
            End;
         LNeuBars[LNeuBarCnt]   := LRect;
         LNeuBarRad[LNeuBarCnt] := LBarRad;
         LNeuBarClr[LNeuBarCnt] := LDrawClr;
         If LSeries.FShowValues And (aAnim > 0.75) Then
            LNeuBarTxt[LNeuBarCnt] := FormatValue(LSeries.Points[Li].Value)
         Else
            LNeuBarTxt[LNeuBarCnt] := '';
         Inc(LNeuBarCnt);
         End
      Else
         Begin
         FFillPaint.Color := LDrawClr;
         aCanvas.DrawRoundRect(LRect,
            Min(LSeries.FBarRadius, LBarH * 0.45),
            Min(LSeries.FBarRadius, LBarH * 0.45),
            FFillPaint);

         If LSeries.FShowValues And (aAnim > 0.75) Then
            Begin
            LStr := FormatValue(LSeries.Points[Li].Value);
            FTextPaint.Color := ThemeTextColor;
            aCanvas.DrawSimpleText(LStr, LRect.Right + 6, LRect.Top + LBarH * 0.5 + 3.5, LValFont, FTextPaint);
            FTextPaint.Color := ThemeMutedTextColor;
            End;
         End;

      LHit                := TNeoChartHit.Empty;
      LHit.Valid          := True;
      LHit.SeriesIndex    := Ls;
      LHit.PointIndex     := Li;
      LHit.SeriesName     := LSeries.FName;
      LHit.LabelText      := LSeries.Points[Li].LabelText;
      LHit.Value          := LSeries.Points[Li].Value;
      LHit.FormattedValue := FormatValue(LSeries.Points[Li].Value);
      LHit.Color          := LPtColor;
      LHit.Bounds         := LRect;
      LHit.AnchorPoint    := TPointF.Create(LRect.Right, LRect.Top + LBarH * 0.5);
      LHit.TagStr         := LSeries.Points[Li].TagStr;
      FHitCache.Add(LHit);
      End;
   Inc(LBarIdx);
   End;

If LIsNeu And (LNeuBarCnt > 0) Then
   Begin
   For Lk := 0 To LNeuBarCnt - 1 Do
      TNeoNeu.DrawRaisedShadowsOnly(aCanvas, LNeuBars[Lk],
         LNeuBarRad[Lk], LNeuBarRad[Lk], LNeuBarRad[Lk], LNeuBarRad[Lk], TNeoNeuDepth.ndNormal);
   For Lk := 0 To LNeuBarCnt - 1 Do
      Begin
      TNeoNeu.DrawRaisedSurfaceOnly(aCanvas, LNeuBars[Lk],
         LNeuBarRad[Lk], LNeuBarRad[Lk], LNeuBarRad[Lk], LNeuBarRad[Lk],
         TNeoNeuSurface.nsConvex, LNeuBarClr[Lk]);
      If LNeuBarTxt[Lk] <> '' Then
         Begin
         FTextPaint.Color := ThemeTextColor;
         aCanvas.DrawSimpleText(LNeuBarTxt[Lk], LNeuBars[Lk].Right + 6,
            LNeuBars[Lk].Top + LBarH * 0.5 + 3.5, LValFont, FTextPaint);
         FTextPaint.Color := ThemeMutedTextColor;
         End;
      End;
   End;
End;

Function TNeoCartesianChart.HitTestChart(Const aPt : TPointF; Const aPlotRect : TRectF) : TNeoChartHit;
Var
   Li       : Integer;
   LBest    : Integer;
   LBestD   : Single;
   LDist    : Single;
   LItem    : TNeoChartHit;
Begin
Result := TNeoChartHit.Empty;
If FHitCache.Count = 0 Then Exit;

{ Primeiro: hit direto dentro do Bounds }
For Li := FHitCache.Count - 1 DownTo 0 Do
   Begin
   If FHitCache[Li].Bounds.Contains(aPt) Then
      Exit(FHitCache[Li]);
   End;

{ Em modo Crosshair, busca o ponto mais próximo no eixo X }
If (TooltipMode = TNeoChartTooltipMode.Crosshair) And FInnerPlot.Contains(aPt) Then
   Begin
   LBest  := -1;
   LBestD := 1e9;
   For Li := 0 To FHitCache.Count - 1 Do
      Begin
      LItem := FHitCache[Li];
      LDist := Hypot(aPt.X - LItem.AnchorPoint.X, (aPt.Y - LItem.AnchorPoint.Y) * 0.35);
      If LDist < LBestD Then
         Begin
         LBestD := LDist;
         LBest  := Li;
         End;
      End;
   If LBest >= 0 Then
      Result := FHitCache[LBest];
   End;
End;

{ Mini-DSLs & Fluente }

Function TNeoCartesianChart.Legend : TNeoChartLegendPicker<TNeoCartesianChart>;
Begin
Result := TNeoChartLegendPicker<TNeoCartesianChart>.Make(Self);
End;

Function TNeoCartesianChart.Tooltip : TNeoChartTooltipPicker<TNeoCartesianChart>;
Begin
Result := TNeoChartTooltipPicker<TNeoCartesianChart>.Make(Self);
End;

Function TNeoCartesianChart.ValueFormat : TNeoChartFormatPicker<TNeoCartesianChart>;
Begin
Result := TNeoChartFormatPicker<TNeoCartesianChart>.Make(Self);
End;

Function TNeoCartesianChart.BarMode : TNeoChartBarModePicker;
Begin
Result := TNeoChartBarModePicker.Make(Self);
End;

Function TNeoCartesianChart.Orientation : TNeoChartOrientationPicker;
Begin
Result := TNeoChartOrientationPicker.Make(Self);
End;

Function TNeoCartesianChart.Title(Const aText : String) : TNeoCartesianChart;
Begin
Inherited Title(aText);
Result := Self;
End;

Function TNeoCartesianChart.Subtitle(Const aText : String) : TNeoCartesianChart;
Begin
Inherited Subtitle(aText);
Result := Self;
End;

Function TNeoCartesianChart.Animate(Const aEnabled : Boolean) : TNeoCartesianChart;
Begin
Inherited Animate(aEnabled);
Result := Self;
End;

Function TNeoCartesianChart.AxisX(Const aShow : Boolean) : TNeoCartesianChart;
Begin
FShowXAxis := aShow;
InvalidateControl;
Result := Self;
End;

Function TNeoCartesianChart.AxisY(Const aShow : Boolean) : TNeoCartesianChart;
Begin
FShowYAxis := aShow;
InvalidateControl;
Result := Self;
End;

Function TNeoCartesianChart.GridLines(Const aShow : Boolean) : TNeoCartesianChart;
Begin
FShowGridLines := aShow;
InvalidateControl;
Result := Self;
End;

Function TNeoCartesianChart.AnchorZero(Const aEnabled : Boolean) : TNeoCartesianChart;
Begin
FAnchorZero := aEnabled;
InvalidateControl;
Result := Self;
End;

{ TNeoChartSeriesKindPicker<T> }

Class Function TNeoChartSeriesKindPicker<T>.Create(Const aApply : TProc<TNeoChartSeriesKind>; Const aBack : T) : TNeoChartSeriesKindPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoChartSeriesKindPicker<T>.Pick(Const aValue : TNeoChartSeriesKind) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoChartSeriesKindPicker<T>.Bar     : T; Begin Result := Pick(TNeoChartSeriesKind.Bar);     End;
Function TNeoChartSeriesKindPicker<T>.Line    : T; Begin Result := Pick(TNeoChartSeriesKind.Line);    End;
Function TNeoChartSeriesKindPicker<T>.Area    : T; Begin Result := Pick(TNeoChartSeriesKind.Area);    End;
Function TNeoChartSeriesKindPicker<T>.Scatter : T; Begin Result := Pick(TNeoChartSeriesKind.Scatter); End;

Function TNeoCartesianChart.DefaultSeriesKind : TNeoChartSeriesKindPicker<TNeoCartesianChart>;
Begin
Result := TNeoChartSeriesKindPicker<TNeoCartesianChart>.Create(
   Procedure(aKind : TNeoChartSeriesKind)
   Begin
   FDefaultKind := aKind;
   End, Self);
End;

Function TNeoCartesianChart.ReferenceLine(Const aValue : Double; Const aCaption : String;
   Const aColor : TAlphaColor; Const aDashed : Boolean) : TNeoCartesianChart;
Var
   LRef : TNeoChartRefLine;
Begin
LRef.Value   := aValue;
LRef.Caption := aCaption;
LRef.Color   := aColor;
LRef.Dashed  := aDashed;
FRefLines.Add(LRef);
InvalidateControl;
Result := Self;
End;

Function TNeoCartesianChart.ClearRefLines : TNeoCartesianChart;
Begin
FRefLines.Clear;
InvalidateControl;
Result := Self;
End;

Function TNeoCartesianChart.ClearData : TNeoCartesianChart;
Begin
FSeries.Clear;
FHitCache.Clear;
OnChartDataChanged;
Result := Self;
End;

Function TNeoCartesianChart.BarSeries(Const aName : String; Const aBuild : TNeoCartesianSeriesProc) : TNeoCartesianChart;
Var
   LS : TNeoCartesianSeries;
Begin
LS := TNeoCartesianSeries.Create(aName, TNeoChartSeriesKind.Bar);
FSeries.Add(LS);
If Assigned(aBuild) Then aBuild(LS);
OnChartDataChanged;
Result := Self;
End;

Function TNeoCartesianChart.LineSeries(Const aName : String; Const aBuild : TNeoCartesianSeriesProc) : TNeoCartesianChart;
Var
   LS : TNeoCartesianSeries;
Begin
LS := TNeoCartesianSeries.Create(aName, TNeoChartSeriesKind.Line);
FSeries.Add(LS);
If Assigned(aBuild) Then aBuild(LS);
OnChartDataChanged;
Result := Self;
End;

Function TNeoCartesianChart.AreaSeries(Const aName : String; Const aBuild : TNeoCartesianSeriesProc) : TNeoCartesianChart;
Var
   LS : TNeoCartesianSeries;
Begin
LS := TNeoCartesianSeries.Create(aName, TNeoChartSeriesKind.Area);
FSeries.Add(LS);
If Assigned(aBuild) Then aBuild(LS);
OnChartDataChanged;
Result := Self;
End;

Function TNeoCartesianChart.ScatterSeries(Const aName : String; Const aBuild : TNeoCartesianSeriesProc) : TNeoCartesianChart;
Var
   LS : TNeoCartesianSeries;
Begin
LS := TNeoCartesianSeries.Create(aName, TNeoChartSeriesKind.Scatter);
FSeries.Add(LS);
If Assigned(aBuild) Then aBuild(LS);
OnChartDataChanged;
Result := Self;
End;

Function TNeoCartesianChart.Add(Const aLabel : String; Const aValue : Double;
   Const aColor : TAlphaColor; Const aTagStr : String) : TNeoCartesianChart;
Begin
EnsureDefaultSeries.Add(aLabel, aValue, aColor, aTagStr);
OnChartDataChanged;
Result := Self;
End;

Function TNeoCartesianChart.FromJson(Const aJsonText, aLabelField, aValueField, aColorField : String) : TNeoCartesianChart;
Begin
EnsureDefaultSeries.FromJson(aJsonText, aLabelField, aValueField, aColorField);
OnChartDataChanged;
Result := Self;
End;

Function TNeoCartesianChart.FromDataSet(aDataSet : TDataSet; Const aLabelField, aValueField, aColorField : String) : TNeoCartesianChart;
Begin
EnsureDefaultSeries.FromDataSet(aDataSet, aLabelField, aValueField, aColorField);
OnChartDataChanged;
Result := Self;
End;

Function TNeoCartesianChart.OnSelect(Const aEvent : TNeoChartSelectEvent) : TNeoCartesianChart;
Begin
Inherited OnSelect(aEvent);
Result := Self;
End;

Function TNeoCartesianChart.OnHover(Const aEvent : TNeoChartSelectEvent) : TNeoCartesianChart;
Begin
Inherited OnHover(aEvent);
Result := Self;
End;

Function TNeoCartesianChart.OnFormatValue(Const aEvent : TNeoChartFormatEvent) : TNeoCartesianChart;
Begin
Inherited OnFormatValue(aEvent);
Result := Self;
End;

End.
