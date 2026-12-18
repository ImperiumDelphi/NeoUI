Unit uFrameDashboard;

{ Vitrine Mobile-First do NeoUI Charts 2.0 + Troca de Tema & Estilo ao Vivo. }

Interface

Uses
   NeoUI.FrameBase;

Type
   TFrameDashboard = Class(TNeoFrameBase)
   Private
      Procedure PopulateLiveData;
      Procedure SimulateNewData;
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.UITypes,
   System.Math,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Theme,
   NeoUI.Layouts,
   NeoUI.Text,
   NeoUI.Buttons,
   NeoUI.PillSelect,
   NeoUI.TrackBar,
   NeoUI.Chart.Types,
   NeoUI.Chart.Cartesian,
   NeoUI.Chart.PieDonut,
   NeoUI.Chart.Gauge,
   NeoUI.Chart.MetricStrip,
   NeoUI.Chart.Radar,
   NeoUI.Chart.ProcessFlow,
   NeoUI.Chart.ProgressGrid,
   NeoUI.Chart.DonutGrid,
   NeoUI.Chart.Sparkline,
   NeoUI.Charts,
   NeoUI.Widget,
   NeoUI.Dialogs,
   NeoUI.FrameManager,
   uDemoHelpers;

Constructor TFrameDashboard.Create;
Begin
Inherited Create;
Role.Main;

Child(
   Widget.Layout.Scroll
      .ScrollVertical
      .Align.Client
      .Children([
         { 1. Header com botão Light/Dark }
         MakeDemoHeader('NeoUI Charts 2.0', '100% Skia GPU · Paleta ColorList'),

         { 2. Barra rápida de Estilo (Flat / Neu / Clay) + Simular Dados }
         Widget.Layout.Simple
            .Align.Top
            .Height(62)
            .Margins(12, 4, 12, 6)
            .Children([
               Widget.PillSelect
                  .AddValue('flat', 'Flat')
                  .AddValue('neu',  'Neumorph')
                  .AddValue('clay', 'Clay')
                  .Index(0)
                  .OnChange(Procedure(aSender : TObject)
                     Var
                        LV : String;
                     Begin
                     LV := TNeoPillSelect(aSender).PropValue;
                     If LV = 'neu' Then DemoSetThemeStyle(TNeoThemeStyle.tsNeumorphism)
                     Else If LV = 'clay' Then DemoSetThemeStyle(TNeoThemeStyle.tsClaymorphism)
                     Else DemoSetThemeStyle(TNeoThemeStyle.tsFlat);
                     End)
                  .Align.Client
                  .Margins(0, 2, 8, 2),
               Widget.IconTextButton
                  .Icon.Name('Refresh').Size(0.50).Done
                  .Caption('Simular')
                  .OnClick(SimulateNewData)
                  .Role.Accent
                  .Align.Right
                  .Width(118)
                  .Margins(0, 10, 0, 10)]),

         { 3. MetricStrip KPI (2 colunas no mobile, com Delta + Sparkline) }
         Charts.MetricStrip('DashMetric')
            .Title('Resumo Executivo')
            .Subtitle('KPIs com variação e mini sparkline')
            .Cols(2)
            .Align.Top.Height(276).Margins(12, 6, 12, 6),

         { 4. Cartesian Combo (Barras + Linha Suave + Área + ReferenceLine + Crosshair) }
         Charts.Cartesian('DashCombo')
            .Title('Faturamento vs. Meta')
            .Subtitle('Toque nas barras ou na legenda para filtrar')
            .Legend.Bottom
            .Tooltip.Crosshair
            .ValueFormat.Compact
            .ReferenceLine(30000, 'Meta 30k', $FFEF4444)
            .OnSelect(Procedure(Const aHit : TNeoChartHit)
               Begin
               Dialogs.ShowMessage
                  .Text(Format('%s · %s: %s', [aHit.SeriesName, aHit.LabelText, aHit.FormattedValue]))
                  .Show;
               End)
            .Align.Top.Height(290).Margins(12, 6, 12, 6),

         { 5. Donut / Pizza com KPI Central, Callouts e Morphing ao vivo }
         Charts.Donut('DashDonut')
            .Title('Origem dos Pedidos')
            .Subtitle('Alterne abaixo entre Donut e Pizza com morphing suave')
            .DonutRatio(0.62)
            .CenterText('1.248', 'Pedidos')
            .SliceGap(2.5)
            .Labels.OutsidePercent
            .Legend.Bottom
            .Align.Top.Height(280).Margins(12, 6, 12, 0),

         Widget.PillSelect
            .AddValue('donut', 'Donut')
            .AddValue('pie',   'Pizza')
            .Index(0)
            .OnChange(Procedure(aSender : TObject)
               Begin
               If TNeoPillSelect(aSender).PropValue = 'pie' Then
                  Charts.Donut('DashDonut').Pie
               Else
                  Charts.Donut('DashDonut').Donut(0.62);
               End)
            .Align.Top
            .Height(58)
            .Margins(64, 4, 64, 10),

         { 6. Gauge 180° + Slider ao vivo }
         Charts.Gauge('DashGauge')
            .Title('Atingimento da Meta')
            .Subtitle('Arraste o controle abaixo em tempo real')
            .Sweep.Half180
            .Range(0, 100)
            .ValueFormat.Percent
            .AddZone(0,  50, $FFEF4444)
            .AddZone(50, 80, $FFF59E0B)
            .AddZone(80, 100, $FF10B981)
            .ShowNeedle(True)
            .Value(84.5)
            .Caption('Performance mensal')
            .Align.Top.Height(220).Margins(12, 6, 12, 0),

         Widget.TrackBar
            .MinValue(0)
            .MaxValue(100)
            .Value(84.5)
            .OnTracking(Procedure(aVal : Single)
               Begin
               Charts.Gauge('DashGauge').Animate(False).Value(aVal);
               End)
            .OnChange(Procedure(aVal : Single)
               Begin
               Charts.Gauge('DashGauge').Animate(False).Value(aVal);
               End)
            .Align.Top
            .Height(36)
            .Margins(24, 0, 24, 10),

         { 7. Radar Multi-Série }
         Charts.Radar
            .Title('Avaliação Técnica')
            .Subtitle('Comparativo 2025 vs. 2026')
            .Legend.Bottom
            .Axes(['Velocidade', 'UI/UX', 'Skia', 'Mobile', 'DX'])
            .AddSeries('2025', [68, 74, 72, 70, 78])
            .AddSeries('2026', [96, 95, 98, 94, 97])
            .Align.Top
            .Height(290)
            .Margins(12, 6, 12, 6),

         { 8. Funil de Conversão }
         Charts.Funnel
            .Title('Funil Comercial')
            .Subtitle('Taxa de conversão automática por etapa')
            .Add('Visitantes', 1800)
            .Add('Orçamentos', 740)
            .Add('Propostas',  410)
            .Add('Fechados',   215)
            .Align.Top
            .Height(250)
            .Margins(12, 6, 12, 6),

         { 9. Fluxo de Processo (Modo Chevron Horizontal) }
         Charts.ProcessFlow
            .Title('Pipeline de Atendimento')
            .Subtitle('Modo Chevron · Etapas horizontais interativas')
            .Add('Leads',     1240)
            .Add('Propostas',  480)
            .Add('Fechados',   195)
            .Align.Top
            .Height(156)
            .Margins(12, 6, 12, 6),

         { 10. Sparklines Standalone (Area, Line e Bar) }
         MakeDemoCard(
            'Sparklines Standalone',
            'Charts.Sparkline · Modos Area, Line e Bar ultraleves',
            [
               Charts.Sparkline('DashSparkArea')
                  .Kind.Area
                  .Color($FF2563EB)
                  .Thickness(2.4)
                  .HighlightLast(True)
                  .Values([18, 26, 22, 34, 31, 46, 42, 58])
                  .Title('Área · Tráfego')
                  .Align.Top.Height(78).Margins(12, 2, 12, 6),
               Charts.Sparkline('DashSparkLine')
                  .Kind.Line
                  .Color($FF10B981)
                  .Thickness(2.4)
                  .HighlightLast(True)
                  .Values([42, 38, 45, 33, 29, 31, 24, 21])
                  .Title('Linha · Latência (ms)')
                  .Align.Top.Height(78).Margins(12, 2, 12, 6),
               Charts.Sparkline('DashSparkBar')
                  .Kind.Bar
                  .Color($FFF59E0B)
                  .HighlightLast(True)
                  .Values([12, 19, 15, 28, 24, 36, 31, 44, 39, 52])
                  .Title('Barras · Pedidos/Hora')
                  .Align.Top.Height(78).Margins(12, 2, 12, 10)
            ],
            326),

         { 11. ProgressGrid + DonutGrid }
         Charts.ProgressGrid
            .Title('Metas por Equipe')
            .Cols(1)
            .Add('Comercial Sul',     88.5)
            .Add('Operações Campo',   74.2)
            .Add('Atendimento VIP',   95.0)
            .Align.Top
            .Height(215)
            .Margins(12, 6, 12, 6),

         Charts.DonutGrid
            .Title('SLA por Região')
            .Cols(3)
            .Add('Sul',     92)
            .Add('Sudeste', 84)
            .Add('Centro',  100)
            .Align.Top
            .Height(175)
            .Margins(12, 6, 12, 20)]));

PopulateLiveData;
End;

Procedure TFrameDashboard.PopulateLiveData;
Begin
Charts.MetricStrip('DashMetric').ClearData
   .Card('Faturamento', 128450, Procedure(aCard : TNeoMetricCard)
      Begin
      aCard.Format.Compact.Delta(14.2).Sparkline([82, 91, 88, 105, 118, 128]);
      End)
   .Card('Conversão', 68.4, Procedure(aCard : TNeoMetricCard)
      Begin
      aCard.Format.Percent.Delta(5.8);
      End)
   .Card('Ticket Médio', 342.50, Procedure(aCard : TNeoMetricCard)
      Begin
      aCard.Format.Currency.Delta(-2.1);
      End)
   .Card('NPS Clientes', 92, Procedure(aCard : TNeoMetricCard)
      Begin
      aCard.Format.Number.Delta(4.0);
      End);

Charts.Cartesian('DashCombo').ClearData
   .BarSeries('Realizado', Procedure(aSer : TNeoCartesianSeries)
      Begin
      aSer.BarRadius(6)
          .Add('Jan', 22400).Add('Fev', 28900).Add('Mar', 25800)
          .Add('Abr', 34500).Add('Mai', 31800).Add('Jun', 39200);
      End)
   .LineSeries('Média Móvel', Procedure(aSer : TNeoCartesianSeries)
      Begin
      aSer.Line.Smooth.Marker.Circle.Thickness(3).AreaGradient(True)
          .Add('Jan', 21000).Add('Fev', 25650).Add('Mar', 25700)
          .Add('Abr', 27900).Add('Mai', 28680).Add('Jun', 30430);
      End);

Charts.Donut('DashDonut').ClearData
   .Add('App Mobile', 620)
   .Add('WhatsApp',   388)
   .Add('Web',        240);
End;

Procedure TFrameDashboard.SimulateNewData;
Var
   LM  : Array[0..5] Of String;
   LV  : Array[0..5] Of Double;
   Li  : Integer;
   LTot : Integer;
   LA, LB, LC : Integer;
Begin
LM[0] := 'Jan'; LM[1] := 'Fev'; LM[2] := 'Mar';
LM[3] := 'Abr'; LM[4] := 'Mai'; LM[5] := 'Jun';
For Li := 0 To 5 Do
   LV[Li] := 16000 + Random(28000);

Charts.Cartesian('DashCombo').ClearData
   .BarSeries('Realizado', Procedure(aSer : TNeoCartesianSeries)
      Var
         Lk : Integer;
      Begin
      aSer.BarRadius(6);
      For Lk := 0 To 5 Do
         aSer.Add(LM[Lk], LV[Lk]);
      End)
   .LineSeries('Média Móvel', Procedure(aSer : TNeoCartesianSeries)
      Var
         Lk   : Integer;
         LSum : Double;
      Begin
      aSer.Line.Smooth.Marker.Circle.Thickness(3).AreaGradient(True);
      LSum := 0;
      For Lk := 0 To 5 Do
         Begin
         LSum := LSum + LV[Lk];
         aSer.Add(LM[Lk], LSum / (Lk + 1));
         End;
      End);

LA := 300 + Random(500);
LB := 200 + Random(400);
LC := 150 + Random(300);
LTot := LA + LB + LC;
Charts.Donut('DashDonut').ClearData
   .CenterText(FormatFloat('#,##0', LTot), 'Pedidos')
   .Add('App Mobile', LA)
   .Add('WhatsApp',   LB)
   .Add('Web',        LC);

Charts.Gauge('DashGauge').Animate(True).Value(35 + Random(62));

Charts.Sparkline('DashSparkArea').Values([
   15 + Random(30), 20 + Random(30), 18 + Random(35), 25 + Random(35),
   22 + Random(40), 30 + Random(40), 28 + Random(45), 35 + Random(45)]);
Charts.Sparkline('DashSparkLine').Values([
   20 + Random(30), 18 + Random(30), 22 + Random(28), 15 + Random(28),
   18 + Random(24), 14 + Random(24), 16 + Random(22), 12 + Random(20)]);
Charts.Sparkline('DashSparkBar').Values([
   10 + Random(30), 14 + Random(32), 12 + Random(35), 18 + Random(36),
   16 + Random(38), 22 + Random(40), 20 + Random(42), 26 + Random(44),
   24 + Random(46), 30 + Random(48)]);
End;

Initialization
TNeoFrameManager.Register('Dashboard', TFrameDashboard);

End.
