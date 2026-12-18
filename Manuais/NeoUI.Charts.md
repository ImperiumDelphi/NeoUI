# NeoUI.Charts — Gráficos e Dashboards 2.0 (Skia Nativo + Material 3)

O módulo **`NeoUI.Charts`** fornece uma suíte completa de gráficos vetoriais renderizados **100% em Skia GPU nativo (`ISkCanvas`)**, com API declarativa fluente (`Charts.*`), mini-DSLs sem enumerados expostos, adaptação automática ao `NeoTheme` (Light & Dark), paleta categórica oficial via `NeoTheme.Colors.ColorList` (`TNeoColorsList`), animações 60fps (`EaseOutCubic`), tooltip flutuante Material 3, legenda interativa e DataBind rápido (`FromJson` / `FromDataSet`).

---

## 1. Arquitetura das Units

| Unit | Responsabilidade |
|---|---|
| `NeoUI.Charts.pas` | Fábrica estática `Charts.*` (anônima e find-or-create por nome). |
| `NeoUI.Chart.Types.pas` | `TNeoChartPoint`, `TNeoChartHit`, `TNeoChartRefLine`, `TNeoChartGaugeZone`, eventos e `ResolveChartColor` (prioriza `NeoTheme.Colors.ColorList`). |
| `NeoUI.Chart.Engine.pas` | Escala *Nice Numbers* (`ComputeNiceScale`), spline monotônica Fritsch-Carlson (`BuildMonotonicSpline`), arco anelar real (`BuildAnnularArcPath`), formatação `pt-BR` e parsers JSON/DataSet. |
| `NeoUI.Chart.Base.pas` | `TNeoChartBase(TNeoCard)` — cabeçalho (`Title`/`Subtitle`), legenda interativa com quebra de linha, tooltip flutuante adaptativo, animação 60fps e mini-DSLs (`Legend`, `Tooltip`, `ValueFormat`). |
| `NeoUI.Chart.Cartesian.pas` | `TNeoCartesianChart` — Barras (Vertical/Horizontal, Clustered/Stacked/Stacked100, valores negativos), Linhas (Straight/Smooth/Step/Dashed), Área com gradiente, Scatter, Combo multi-série, eixo Y secundário, `ReferenceLine` e Crosshair. |
| `NeoUI.Chart.PieDonut.pas` | `TNeoPieDonutChart` — Pizza e Rosca (anelar transparente no centro, proteção 360°, `SliceGap`, KPI central, callouts internos/externos, explode no hover/seleção). |
| `NeoUI.Chart.Gauge.pas` | `TNeoGaugeChart` — Medidor/Velocímetro `180°` ou `270°`, faixas semânticas (`AddZone`), ponteiro opcional e valor central. |
| `NeoUI.Chart.Radar.pas` | `TNeoRadarChart` — Radar/Aranha multi-série com grade `Polygon` ou `Circle`. |
| `NeoUI.Chart.MetricStrip.pas` | `TNeoChartMetricStrip` — Grid responsivo de cards KPI com formatação individual, badge de tendência (`Delta`) e mini sparkline embutida. |
| `NeoUI.Chart.ProgressGrid.pas` | `TNeoChartProgressGrid` — Grade responsiva de barras de progresso com clamp `0..MaxValue`. |
| `NeoUI.Chart.DonutGrid.pas` | `TNeoChartDonutGrid` — Grade responsiva de mini-roscas KPI com proteção 100% (360°). |
| `NeoUI.Chart.ProcessFlow.pas` | `TNeoChartProcessFlow` — Funil de conversão (`Mode.Funnel` com taxa de conversão automática) e fluxo `Mode.Chevron` responsivo. |
| `NeoUI.Chart.Sparkline.pas` | `TNeoSparklineChart` — Micro-gráfico ultraleve (`Kind.Line`, `Kind.Area`, `Kind.Bar`) sem eixos. |

> **Nota sobre tabelas:** para tabelas de dados em dashboards, utilize `Widget.DataTable` (`NeoUI.DataTable`).

---

## 2. Fábrica `Charts`

Todos os métodos possuem overload anônimo e nomeado (find-or-create):

- **Cartesianos:** `Charts.Cartesian`, `Charts.Bars`, `Charts.Line`, `Charts.Area`
- **Radiais e Metas:** `Charts.Pie`, `Charts.Donut`, `Charts.Gauge`, `Charts.Radar`
- **Funil / Fluxo:** `Charts.Funnel`, `Charts.ProcessFlow`
- **KPIs e Micro-gráficos:** `Charts.MetricStrip`, `Charts.ProgressGrid`, `Charts.DonutGrid`, `Charts.Sparkline`

---

## 3. Paleta de Cores (`NeoTheme.Colors.ColorList`)

Quando a cor de uma série ou fatia não é passada explicitamente (`TAlphaColors.Null`), `ResolveChartColor(aIndex)` consome automaticamente as 16 cores de `NeoTheme.Colors.ColorList` (`TNeoColorsList` em `TNeoThemeCustomColors`), alternando automaticamente entre a paleta **Light** e **Dark** configurada no tema da aplicação.

---

## 4. Exemplos de Uso Fluente

### 4.1 Combo: Barras + Linha Suave + Meta + Crosshair
```pascal
Uses NeoUI.Charts;

Charts.Cartesian('Faturamento')
   .Title('Faturamento vs. Meta')
   .Subtitle('Últimos 6 meses')
   .Legend.Bottom
   .Tooltip.Crosshair
   .ValueFormat.Currency
   .ReferenceLine(30000, 'Meta R$ 30k', $FFEF4444)
   .BarSeries('Realizado', Procedure(aSer : TNeoCartesianSeries)
      Begin
      aSer.BarRadius(6).ShowValues(True)
        .Add('Jan', 22400).Add('Fev', 28900).Add('Mar', 26100)
        .Add('Abr', 34500).Add('Mai', 31800).Add('Jun', 39200);
      End)
   .LineSeries('Média Móvel', Procedure(aSer : TNeoCartesianSeries)
      Begin
      aSer.Line.Smooth.Marker.Circle.Thickness(3).AreaGradient(True)
        .Add('Jan', 21000).Add('Fev', 25650).Add('Mar', 25800)
        .Add('Abr', 27975).Add('Mai', 28740).Add('Jun', 30480);
      End)
   .OnSelect(Procedure(Const aHit : TNeoChartHit)
      Begin
      // aHit.SeriesName, aHit.LabelText, aHit.Value, aHit.FormattedValue
      End)
   .Height(300)
```

### 4.2 Rosca (Donut) com KPI Central e Callouts
```pascal
Charts.Donut('Canais')
   .Title('Origem dos Pedidos')
   .DonutRatio(0.62)
   .CenterText('1.248', 'Pedidos')
   .SliceGap(2)
   .Labels.OutsidePercent
   .Legend.Right
   .Add('App Mobile', 620)
   .Add('WhatsApp',   388)
   .Add('Web',        240)
   .Height(260)
```

### 4.3 Velocímetro (Gauge) com Faixas Semânticas
```pascal
Charts.Gauge('MetaMes')
   .Title('Atingimento da Meta')
   .Sweep.Half180
   .Range(0, 100)
   .ValueFormat.Percent
   .AddZone(0,  50, $FFEF4444)
   .AddZone(50, 80, $FFF59E0B)
   .AddZone(80, 100, $FF10B981)
   .ShowNeedle(True)
   .Value(84.5)
   .Caption('Acima da meta')
   .Height(220)
```

### 4.4 Faixa de Métricas (KPI Strip) com Tendência e Mini Sparkline
```pascal
Charts.MetricStrip('ResumoExecutivo')
   .Card('Faturamento', 128450, Procedure(aC : TNeoMetricCard)
      Begin
      aC.Format.Currency.Delta(+14.2).Sparkline([82, 91, 88, 105, 118, 128]);
      End)
   .Card('Ticket Médio', 342.50, Procedure(aC : TNeoMetricCard)
      Begin
      aC.Format.Currency.Delta(-2.1);
      End)
   .Card('Conversão', 68.4, Procedure(aC : TNeoMetricCard)
      Begin
      aC.Format.Percent.Delta(+5.8);
      End)
   .Height(110)
```

### 4.5 DataBind via JSON ou DataSet
```pascal
Charts.Bars('VendasJson')
   .Title('Vendas por Região')
   .ValueFormat.Currency
   .FromJson('[{"label":"Sul","value":45000},{"label":"Sudeste","value":92000}]')
   .Height(240);

Charts.Donut('StatusDataSet')
   .FromDataSet(LQuery, 'status_nome', 'total')
   .Height(240);
```
