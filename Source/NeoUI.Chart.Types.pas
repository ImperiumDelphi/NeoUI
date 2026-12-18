Unit NeoUI.Chart.Types;

{ ============================================================================ }
{ NeoUI.Chart.Types — Tipos, Registros, Eventos e Paleta dos Gráficos NeoUI    }
{ ============================================================================ }

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Generics.Collections,
   NeoUI.Interfaces;

Type
   TNeoChartPoint = Record
      LabelText : String;
      SubLabel  : String;
      Value     : Double;
      Color     : TAlphaColor;
      TagStr    : String;
      Class Function Create(Const aLabel : String; Const aValue : Double;
         Const aColor : TAlphaColor = TAlphaColors.Null;
         Const aSubLabel : String = ''; Const aTagStr : String = '') : TNeoChartPoint; Static;
   End;

   TNeoChartHit = Record
      Valid          : Boolean;
      SeriesIndex    : Integer;
      PointIndex     : Integer;
      SeriesName     : String;
      LabelText      : String;
      SubLabel       : String;
      Value          : Double;
      FormattedValue : String;
      Percent        : Double;
      Color          : TAlphaColor;
      AnchorPoint    : TPointF;
      Bounds         : TRectF;
      TagStr         : String;
      Class Function Empty : TNeoChartHit; Static;
   End;

   TNeoChartLegendItem = Record
      Index      : Integer;
      Caption    : String;
      Color      : TAlphaColor;
      Hidden     : Boolean;
      HitRect    : TRectF;
   End;

   TNeoChartRefLine = Record
      Value   : Double;
      Caption : String;
      Color   : TAlphaColor;
      Dashed  : Boolean;
   End;

   TNeoChartGaugeZone = Record
      FromVal   : Double;
      ToVal     : Double;
      Color     : TAlphaColor;
      LabelText : String;
   End;

   TNeoChartSelectEvent = Reference To Procedure(Const aHit : TNeoChartHit);
   TNeoChartFormatEvent = Reference To Function(Const aValue : Double) : String;
   TNeoChartTooltipEvent = Reference To Function(Const aHit : TNeoChartHit) : String;

Const
   { Fallback Material 3 caso NeoTheme ainda não esteja inicializado }
   NEO_CHART_FALLBACK_PALETTE : Array[0..15] Of TAlphaColor = (
      $FF2563EB, { Indigo/Blue   }
      $FF10B981, { Emerald       }
      $FFF59E0B, { Amber         }
      $FFEF4444, { Rose/Red      }
      $FF8B5CF6, { Violet        }
      $FF06B6D4, { Cyan          }
      $FFEC4899, { Pink          }
      $FF84CC16, { Lime          }
      $FFF97316, { Orange        }
      $FF14B8A6, { Teal          }
      $FF6366F1, { Indigo 500    }
      $FFA855F7, { Purple        }
      $FF0EA5E9, { Sky           }
      $FFD946EF, { Fuchsia       }
      $FF22C55E, { Green         }
      $FF64748B  { Slate         }
   );

Function ResolveChartColor(Const aIndex : Integer; Const aOverride : TAlphaColor = TAlphaColors.Null) : TAlphaColor;

Implementation

Uses
   NeoUI.Theme;

{ TNeoChartPoint }

Class Function TNeoChartPoint.Create(Const aLabel : String; Const aValue : Double;
   Const aColor : TAlphaColor; Const aSubLabel : String; Const aTagStr : String) : TNeoChartPoint;
Begin
Result.LabelText := aLabel;
Result.SubLabel  := aSubLabel;
Result.Value     := aValue;
Result.Color     := aColor;
Result.TagStr    := aTagStr;
End;

{ TNeoChartHit }

Class Function TNeoChartHit.Empty : TNeoChartHit;
Begin
Result.Valid          := False;
Result.SeriesIndex    := -1;
Result.PointIndex     := -1;
Result.SeriesName     := '';
Result.LabelText      := '';
Result.SubLabel       := '';
Result.Value          := 0;
Result.FormattedValue := '';
Result.Percent        := 0;
Result.Color          := TAlphaColors.Null;
Result.AnchorPoint    := TPointF.Zero;
Result.Bounds         := TRectF.Empty;
Result.TagStr         := '';
End;

{ ResolveChartColor — Prioriza TNeoColorsList do NeoTheme (Light & Dark) }

Function ResolveChartColor(Const aIndex : Integer; Const aOverride : TAlphaColor) : TAlphaColor;
Var
   LIdx   : Integer;
   LTheme : TNeoTheme;
   LLen   : Integer;
Begin
If aOverride <> TAlphaColors.Null Then
   Exit(aOverride);

LIdx := Abs(aIndex);
LTheme := NeoTheme;
If LTheme <> Nil Then
   Begin
   LLen := Length(LTheme.Colors.ColorList);
   If LLen > 0 Then
      Begin
      Result := LTheme.Colors.ColorList[LIdx Mod LLen];
      If Result <> TAlphaColors.Null Then
         Exit;
      End;
   End;
Result := NEO_CHART_FALLBACK_PALETTE[LIdx Mod Length(NEO_CHART_FALLBACK_PALETTE)];
End;

End.
