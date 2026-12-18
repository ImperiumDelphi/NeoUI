{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.Charts — Fábrica Universal Fluente para Gráficos NeoUI 2.0 (Skia Nativo).
*******************************************************************************}
Unit NeoUI.Charts;

Interface

Uses
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Chart.Types,
   NeoUI.Chart.Engine,
   NeoUI.Chart.Base,
   NeoUI.Chart.Cartesian,
   NeoUI.Chart.PieDonut,
   NeoUI.Chart.Gauge,
   NeoUI.Chart.Radar,
   NeoUI.Chart.MetricStrip,
   NeoUI.Chart.ProgressGrid,
   NeoUI.Chart.DonutGrid,
   NeoUI.Chart.ProcessFlow,
   NeoUI.Chart.Sparkline;

Type
   { Factory Global para Instanciação Declarativa de Gráficos (Top-Down UI) }
   Charts = Class
   Private
      Class Function FindControl<T : TNeoCoreControl, Constructor>(Const aName : String) : T; Overload;
      Class Function FindControl<T : TNeoCoreControl, Constructor>(Const aName : String; Out aCreated : Boolean) : T; Overload;
   Public
      { Criação anônima }
      Class Function Cartesian    : TNeoCartesianChart;    Overload;
      Class Function Bars         : TNeoCartesianChart;    Overload;
      Class Function Line         : TNeoCartesianChart;    Overload;
      Class Function Area         : TNeoCartesianChart;    Overload;
      Class Function Pie          : TNeoPieDonutChart;     Overload;
      Class Function Donut        : TNeoPieDonutChart;     Overload;
      Class Function Gauge        : TNeoGaugeChart;        Overload;
      Class Function Radar        : TNeoRadarChart;        Overload;
      Class Function Funnel       : TNeoChartProcessFlow;  Overload;
      Class Function ProcessFlow  : TNeoChartProcessFlow;  Overload;
      Class Function MetricStrip  : TNeoChartMetricStrip;  Overload;
      Class Function ProgressGrid : TNeoChartProgressGrid; Overload;
      Class Function DonutGrid    : TNeoChartDonutGrid;    Overload;
      Class Function Sparkline    : TNeoSparklineChart;    Overload;

      { Find-or-Create por nome }
      Class Function Cartesian   (Const aName : String) : TNeoCartesianChart;    Overload;
      Class Function Bars        (Const aName : String) : TNeoCartesianChart;    Overload;
      Class Function Line        (Const aName : String) : TNeoCartesianChart;    Overload;
      Class Function Area        (Const aName : String) : TNeoCartesianChart;    Overload;
      Class Function Pie         (Const aName : String) : TNeoPieDonutChart;     Overload;
      Class Function Donut       (Const aName : String) : TNeoPieDonutChart;     Overload;
      Class Function Gauge       (Const aName : String) : TNeoGaugeChart;        Overload;
      Class Function Radar       (Const aName : String) : TNeoRadarChart;        Overload;
      Class Function Funnel      (Const aName : String) : TNeoChartProcessFlow;  Overload;
      Class Function ProcessFlow (Const aName : String) : TNeoChartProcessFlow;  Overload;
      Class Function MetricStrip (Const aName : String) : TNeoChartMetricStrip;  Overload;
      Class Function ProgressGrid(Const aName : String) : TNeoChartProgressGrid; Overload;
      Class Function DonutGrid   (Const aName : String) : TNeoChartDonutGrid;    Overload;
      Class Function Sparkline   (Const aName : String) : TNeoSparklineChart;    Overload;
   End;

Implementation

Uses
   System.SysUtils,
   NeoUI.Form;

Class Function Charts.FindControl<T>(Const aName : String) : T;
Var
   LCreated : Boolean;
Begin
Result := FindControl<T>(aName, LCreated);
End;

Class Function Charts.FindControl<T>(Const aName : String; Out aCreated : Boolean) : T;
Var
   LForm       : TNeoCustomForm;
   LRender     : TNeoCoreRender;
   LCtrl       : TNeoCoreControl;
   LNames      : TArray<String>;
   LParentName : String;
   I           : Integer;
Begin
Result   := Nil;
aCreated := False;

If aName.Contains('.') Then
   LNames := aName.Split(['.'])
Else
   LNames := [aName];

LParentName := LNames[0];

{ 1. Busca no registro de nomes do render do form ativo (AppScene) }
If (TNeoCoreControl.AppScene <> Nil) And (TNeoCoreControl.AppScene.GetObject Is TNeoCustomForm) Then
   Begin
   LForm   := TNeoCustomForm(TNeoCoreControl.AppScene.GetObject);
   LRender := LForm.CoreRender;
   If LRender <> Nil Then
      Begin
      System.TMonitor.Enter(LRender.NamedControls);
      Try
         If LRender.NamedControls.TryGetValue(LParentName, LCtrl) Then
            Begin
            For I := 1 To High(LNames) Do
               Begin
               LCtrl := LCtrl.FindByName(LNames[I]);
               If LCtrl = Nil Then Break;
               End;
            If (LCtrl <> Nil) And (LCtrl Is T) Then
               Result := T(LCtrl);
            End;
      Finally
         System.TMonitor.Exit(LRender.NamedControls);
         End;
      End;
   End;

{ 2. Se não achou, cria um novo e já registra em NamedControls via Name(...) }
If Result = Nil Then
   Begin
   aCreated := True;
   Result   := T.Create;
   Result.Name(LNames[High(LNames)]);
   End;
End;

{ Criação anônima }

Class Function Charts.Cartesian : TNeoCartesianChart;
Begin
Result := TNeoCartesianChart.Create;
End;

Class Function Charts.Bars : TNeoCartesianChart;
Begin
Result := TNeoCartesianChart.Create.DefaultSeriesKind.Bar;
End;

Class Function Charts.Line : TNeoCartesianChart;
Begin
Result := TNeoCartesianChart.Create.DefaultSeriesKind.Line;
End;

Class Function Charts.Area : TNeoCartesianChart;
Begin
Result := TNeoCartesianChart.Create.DefaultSeriesKind.Area;
End;

Class Function Charts.Pie : TNeoPieDonutChart;
Begin
Result := TNeoPieDonutChart.Create.Pie;
End;

Class Function Charts.Donut : TNeoPieDonutChart;
Begin
Result := TNeoPieDonutChart.Create.Donut;
End;

Class Function Charts.Gauge : TNeoGaugeChart;
Begin
Result := TNeoGaugeChart.Create;
End;

Class Function Charts.Radar : TNeoRadarChart;
Begin
Result := TNeoRadarChart.Create;
End;

Class Function Charts.Funnel : TNeoChartProcessFlow;
Begin
Result := TNeoChartProcessFlow.Create.Mode.Funnel;
End;

Class Function Charts.ProcessFlow : TNeoChartProcessFlow;
Begin
Result := TNeoChartProcessFlow.Create.Mode.Chevron;
End;

Class Function Charts.MetricStrip : TNeoChartMetricStrip;
Begin
Result := TNeoChartMetricStrip.Create;
End;

Class Function Charts.ProgressGrid : TNeoChartProgressGrid;
Begin
Result := TNeoChartProgressGrid.Create;
End;

Class Function Charts.DonutGrid : TNeoChartDonutGrid;
Begin
Result := TNeoChartDonutGrid.Create;
End;

Class Function Charts.Sparkline : TNeoSparklineChart;
Begin
Result := TNeoSparklineChart.Create;
End;

{ Find-or-Create por nome }

Class Function Charts.Cartesian(Const aName : String) : TNeoCartesianChart;
Begin
Result := FindControl<TNeoCartesianChart>(aName);
End;

Class Function Charts.Bars(Const aName : String) : TNeoCartesianChart;
Var
   LCreated : Boolean;
Begin
Result := FindControl<TNeoCartesianChart>(aName, LCreated);
If LCreated Then
   Result.DefaultSeriesKind.Bar;
End;

Class Function Charts.Line(Const aName : String) : TNeoCartesianChart;
Var
   LCreated : Boolean;
Begin
Result := FindControl<TNeoCartesianChart>(aName, LCreated);
If LCreated Then
   Result.DefaultSeriesKind.Line;
End;

Class Function Charts.Area(Const aName : String) : TNeoCartesianChart;
Var
   LCreated : Boolean;
Begin
Result := FindControl<TNeoCartesianChart>(aName, LCreated);
If LCreated Then
   Result.DefaultSeriesKind.Area;
End;

Class Function Charts.Pie(Const aName : String) : TNeoPieDonutChart;
Var
   LCreated : Boolean;
Begin
Result := FindControl<TNeoPieDonutChart>(aName, LCreated);
If LCreated Then
   Result.Pie;
End;

Class Function Charts.Donut(Const aName : String) : TNeoPieDonutChart;
Var
   LCreated : Boolean;
Begin
Result := FindControl<TNeoPieDonutChart>(aName, LCreated);
If LCreated Then
   Result.Donut;
End;

Class Function Charts.Gauge(Const aName : String) : TNeoGaugeChart;
Begin
Result := FindControl<TNeoGaugeChart>(aName);
End;

Class Function Charts.Radar(Const aName : String) : TNeoRadarChart;
Begin
Result := FindControl<TNeoRadarChart>(aName);
End;

Class Function Charts.Funnel(Const aName : String) : TNeoChartProcessFlow;
Var
   LCreated : Boolean;
Begin
Result := FindControl<TNeoChartProcessFlow>(aName, LCreated);
If LCreated Then
   Result.Mode.Funnel;
End;

Class Function Charts.ProcessFlow(Const aName : String) : TNeoChartProcessFlow;
Var
   LCreated : Boolean;
Begin
Result := FindControl<TNeoChartProcessFlow>(aName, LCreated);
If LCreated Then
   Result.Mode.Chevron;
End;

Class Function Charts.MetricStrip(Const aName : String) : TNeoChartMetricStrip;
Begin
Result := FindControl<TNeoChartMetricStrip>(aName);
End;

Class Function Charts.ProgressGrid(Const aName : String) : TNeoChartProgressGrid;
Begin
Result := FindControl<TNeoChartProgressGrid>(aName);
End;

Class Function Charts.DonutGrid(Const aName : String) : TNeoChartDonutGrid;
Begin
Result := FindControl<TNeoChartDonutGrid>(aName);
End;

Class Function Charts.Sparkline(Const aName : String) : TNeoSparklineChart;
Begin
Result := FindControl<TNeoSparklineChart>(aName);
End;

End.
