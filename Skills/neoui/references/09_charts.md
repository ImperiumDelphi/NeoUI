# Gráficos e Dashboards (Charts 2.0 — Skia Nativo)

O NeoUI oferece a fábrica estática **`Charts`** (`uses NeoUI.Charts`) com gráficos **100% Skia GPU nativos**, autocontidos (herdam de `TNeoChartBase(TNeoCard)` — basta colocar direto em `.Children([...])` sem container externo), adaptados automaticamente ao `NeoTheme` (Light/Dark) e alimentados pela paleta oficial **`NeoTheme.Colors.ColorList`**.

> Fonte de verdade: `NeoUI.Charts.pas`, `NeoUI.Chart.Base.pas`, `NeoUI.Chart.Cartesian.pas`, `NeoUI.Chart.PieDonut.pas`, `NeoUI.Chart.Gauge.pas`, `NeoUI.Chart.Radar.pas`, `NeoUI.Chart.MetricStrip.pas`, `NeoUI.Chart.ProgressGrid.pas`, `NeoUI.Chart.DonutGrid.pas`, `NeoUI.Chart.ProcessFlow.pas`, `NeoUI.Chart.Sparkline.pas` e manual `Manuais\NeoUI.Charts.md`.

## Fábrica `Charts`
| Fábrica | Classe | Uso |
|---|---|---|
| `Charts.Cartesian` | `TNeoCartesianChart` | Combo (Barras + Linhas + Área + Scatter), Eixo Y duplo, `ReferenceLine` |
| `Charts.Bars` | `TNeoCartesianChart` | Atalho de barras (Vertical/Horizontal, Clustered/Stacked/Stacked100) |
| `Charts.Line` | `TNeoCartesianChart` | Atalho de linhas (`Straight`, `Smooth` monotônica, `Step`, `Dashed`) |
| `Charts.Area` | `TNeoCartesianChart` | Atalho de área com gradiente vertical |
| `Charts.Pie` / `Charts.Donut` | `TNeoPieDonutChart` | Pizza / Rosca (centro transparente, KPI central, callouts, `SliceGap`) |
| `Charts.Gauge` | `TNeoGaugeChart` | Medidor `180°` ou `270°` com faixas semânticas (`AddZone`) e ponteiro |
| `Charts.Radar` | `TNeoRadarChart` | Gráfico radar/aranha multi-série (`Grid.Polygon` / `Grid.Circle`) |
| `Charts.Funnel` / `Charts.ProcessFlow` | `TNeoChartProcessFlow` | Funil de conversão (`Mode.Funnel`) ou fluxo (`Mode.Chevron`) |
| `Charts.MetricStrip` | `TNeoChartMetricStrip` | Grid responsivo de cards KPI com badge `Delta` e mini sparkline |
| `Charts.ProgressGrid` | `TNeoChartProgressGrid` | Grade responsiva de barras de progresso |
| `Charts.DonutGrid` | `TNeoChartDonutGrid` | Grade responsiva de mini-roscas KPI |
| `Charts.Sparkline` | `TNeoSparklineChart` | Micro-gráfico ultraleve (`Kind.Line`, `Kind.Area`, `Kind.Bar`) |

Cada fábrica possui overload anônimo e nomeado (find-or-create). Para tabelas em dashboards, use **`Widget.DataTable`**.

## Mini-DSLs Comuns (`TNeoChartBase`)
- `.Legend.None` / `.Top` / `.Bottom` / `.Left` / `.Right` (legenda clicável para ocultar/exibir séries/fatias)
- `.Tooltip.None` / `.Point` / `.Crosshair`
- `.ValueFormat.Auto` / `.Number` / `.Currency` / `.Percent` / `.Compact`
- `.Title(s)`, `.Subtitle(s)`, `.Animate(bool)`, `.OnSelect(proc)`, `.OnHover(proc)`, `.OnFormatValue(func)`

## Exemplo 1 — Combo Cartesiano (Barras + Linha Suave + Meta)
```pascal
Uses NeoUI.Charts;

Charts.Cartesian('VendasMensais')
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
   .Height(300)
```

## Exemplo 2 — Rosca (Donut) com KPI Central e Callouts
```pascal
Charts.Donut('CanaisVenda')
   .Title('Origem dos Pedidos')
   .DonutRatio(0.62)
   .CenterText('1.248', 'Pedidos')
   .SliceGap(2)
   .Labels.OutsidePercent
   .Legend.Right
   .Add('App Mobile', 620)     // cores automáticas de NeoTheme.Colors.ColorList
   .Add('WhatsApp',   388)
   .Add('Web',        240)
   .Height(260)
```

## Exemplo 3 — Gauge, MetricStrip, Funnel e Sparkline
```pascal
// Velocímetro 180° com zonas
Charts.Gauge('MetaMes')
   .Title('Atingimento')
   .Sweep.Half180.Range(0, 100).ValueFormat.Percent
   .AddZone(0, 50, $FFEF4444).AddZone(50, 80, $FFF59E0B).AddZone(80, 100, $FF10B981)
   .ShowNeedle(True).Value(84.5).Caption('Acima da meta')
   .Height(220);

// KPI Strip com delta e sparkline embutida
Charts.MetricStrip('ResumoExecutivo')
   .Card('Faturamento', 128450, Procedure(aC : TNeoMetricCard)
      Begin
      aC.Format.Currency.Delta(+14.2).Sparkline([82, 91, 88, 105, 118, 128]);
      End)
   .Card('Conversão', 68.4, Procedure(aC : TNeoMetricCard)
      Begin
      aC.Format.Percent.Delta(+5.8);
      End)
   .Height(110);

// Funil de conversão
Charts.Funnel('FunilVendas')
   .Title('Funil Comercial')
   .Add('Visitantes', 1200).Add('Orçamentos', 420).Add('Fechados', 165)
   .Height(240);

// DataBind rápido
Charts.Bars('VendasJson')
   .ValueFormat.Currency
   .FromJson('[{"label":"Sul","value":45000},{"label":"Sudeste","value":92000}]')
   .Height(220);
```
