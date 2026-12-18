unit NeoUI.Core;

interface

uses
   System.Classes, System.SysUtils, System.Types, System.UITypes,
   System.Skia, FMX.Types, FMX.Controls, FMX.Graphics, FMX.Skia,
   System.Generics.Collections,
   FMX.Forms,
   NeoUI.Interfaces,
   NeoUI.CoreControl;

Type
   // -----------------------------------------------------------------------
   // TNeoColors
   // Ajudante matem�tico para misturas Alpha, Blend e Lumin�ncia, substituindo
   // as lacunas do TAlphaColor nativo em FMX.
   // -----------------------------------------------------------------------
   TNeoColors = Record
      Class Function Blend(const aForeground, aBackground: TAlphaColor; const aFactor: Single): TAlphaColor; Static;
      Class Function WithAlpha(const aColor: TAlphaColor; const aAlpha: Byte): TAlphaColor; Overload; Static;
      Class Function WithAlpha(const aColor: TAlphaColor; const aAlpha: Single): TAlphaColor; Overload; Static;
      Class Function Luminance(const aColor: TAlphaColor): Single; Static;
      Class Function IsDark(const aColor: TAlphaColor): Boolean; Static;
      Class Function ContrastColor(const aColor: TAlphaColor): TAlphaColor; Static;
   End;

   // -----------------------------------------------------------------------
   // TNeoGradientStop
   // Record simples: sem heap extra, alocado inline no TArray
   // -----------------------------------------------------------------------
   TNeoGradientStop = Record
      Position : Single;       // 0.0 (in�cio) a 1.0 (fim)
      Color    : TAlphaColor;
   End;

   // -----------------------------------------------------------------------
   // TNeoCoreGradient
   // Gradiente leve para fill/stroke, instanciado sob demanda (lazy).
   // Herda de TObject para compatibilidade com streaming no Windows.
   // -----------------------------------------------------------------------
   TNeoCoreGradient = Class(TObject)
   Private
      FKind       : TNeoGradientKind;
      FStartPoint : TPointF;     // Relativo ao bounds [0,0] = top-left [1,1] = bottom-right
      FEndPoint   : TPointF;
      FCenter     : TPointF;     // Para TNeoGradientKind.gkRadial
      FRadius     : Single;      // Para TNeoGradientKind.gkRadial (0 = auto = até o canto mais distante)
      FStops      : TArray<TNeoGradientStop>;
      FStopCount  : Integer;
      FTileMode   : TSkTileMode;
      FOnChanged  : TNotifyEvent;
      Procedure DoChanged;
      Procedure SetKind      (Const aValue : TNeoGradientKind); 
      Procedure SetStartPoint(Const aValue : TPointF);
      Procedure SetEndPoint  (Const aValue : TPointF);
      Procedure SetCenter    (Const aValue : TPointF);
      Procedure SetRadius    (Const aValue : Single);
      Procedure SetTileMode  (Const aValue : TSkTileMode);
   Public
      Constructor Create;
      Destructor  Destroy; Override;

      Procedure AddStop  (aPosition : Single; aColor : TAlphaColor);
      Procedure ClearStops;

      Function  MakeShader(Const aBounds : TRectF) : ISkShader;

      Property Kind       : TNeoGradientKind Read FKind       Write SetKind       Default TNeoGradientKind.gkLinear;
      Property StartPoint : TPointF         Read FStartPoint Write SetStartPoint;
      Property EndPoint   : TPointF         Read FEndPoint   Write SetEndPoint;
      Property Center     : TPointF         Read FCenter     Write SetCenter;
      Property Radius     : Single          Read FRadius     Write SetRadius;
      Property TileMode   : TSkTileMode     Read FTileMode   Write SetTileMode   Default TSkTileMode.Clamp;
      Property StopCount  : Integer         Read FStopCount;
      Property Stops      : TArray<TNeoGradientStop> Read FStops;
      Property OnChanged  : TNotifyEvent    Read FOnChanged  Write FOnChanged;
   End;

   // -----------------------------------------------------------------------
   // TNeoCoreStroke
   // Stroke avan�ado: Dash, Cap, Join. Instanciado sob demanda (lazy).
   // -----------------------------------------------------------------------
   TNeoStrokeCap  = (scFlat, scRound, scSquare);
   TNeoStrokeJoin = (sjMiter, sjRound, sjBevel);

   TNeoCoreStroke = Class(TObject)
   Private
      FDash        : TArray<Single>;
      FDashOffset  : Single;
      FCap         : TNeoStrokeCap;
      FJoin        : TNeoStrokeJoin;
      FMiterLimit  : Single;
      FEffectDirty : Boolean;
      FCachedEffect: ISkPathEffect;
      FOnChanged   : TNotifyEvent;
      Procedure DoChanged;
      Procedure SetCap       (Const aValue : TNeoStrokeCap);
      Procedure SetJoin      (Const aValue : TNeoStrokeJoin);
      Procedure SetMiterLimit(Const aValue : Single);
      Procedure SetDashOffset(Const aValue : Single);
   Public
      Constructor Create;
      Destructor  Destroy; Override;

      Procedure SetDash(Const aDash : TArray<Single>; aDashOffset : Single = 0);
      Procedure ClearDash;

      Function  MakePathEffect : ISkPathEffect;  // Cache interno
      Function  SkiaStrokeCap  : TSkStrokeCap;
      Function  SkiaStrokeJoin : TSkStrokeJoin;

      Property Cap        : TNeoStrokeCap  Read FCap        Write SetCap        Default TNeoStrokeCap.scFlat;
      Property Join       : TNeoStrokeJoin Read FJoin       Write SetJoin       Default TNeoStrokeJoin.sjMiter;
      Property MiterLimit : Single        Read FMiterLimit Write SetMiterLimit;
      Property DashOffset : Single        Read FDashOffset Write SetDashOffset;
      Property HasDash    : Boolean       Read FEffectDirty; // True se dash foi definido
      Property OnChanged  : TNotifyEvent  Read FOnChanged  Write FOnChanged;
   End;

implementation

Uses
   System.Math;

// -----------------------------------------------------------------------
// TNeoColors
// -----------------------------------------------------------------------

Class Function TNeoColors.Blend(const aForeground, aBackground: TAlphaColor; const aFactor: Single): TAlphaColor;
Var
   LBase, LOverlay: TAlphaColorRec;
   R, G, B, A: Byte;
   LFactorClamped: Single;
Begin
// aFactor varia de 0.0 (total Background) a 1.0 (total Foreground)
LFactorClamped := Max(0.0, Min(1.0, aFactor));

If LFactorClamped = 0.0 Then Exit(aBackground);
If LFactorClamped = 1.0 Then Exit(aForeground);

LBase.Color    := aBackground;
LOverlay.Color := aForeground;

A := Round(LBase.A + (LOverlay.A - LBase.A) * LFactorClamped);
R := Round(LBase.R + (LOverlay.R - LBase.R) * LFactorClamped);
G := Round(LBase.G + (LOverlay.G - LBase.G) * LFactorClamped);
B := Round(LBase.B + (LOverlay.B - LBase.B) * LFactorClamped);

Result := (A SHL 24) Or (R SHL 16) Or (G SHL 8) Or B;
End;

Class Function TNeoColors.WithAlpha(const aColor: TAlphaColor; const aAlpha: Byte): TAlphaColor;
Begin
// Limpa o canal Alpha original (AND $00FFFFFF) e aplica o novo SHL 24
Result := (aColor AND $00FFFFFF) OR (Cardinal(aAlpha) SHL 24);
End;

Class Function TNeoColors.WithAlpha(const aColor: TAlphaColor; const aAlpha: Single): TAlphaColor;
Begin
Result := WithAlpha(aColor, Byte(Round(Max(0.0, Min(1.0, aAlpha)) * 255)));
End;

Class Function TNeoColors.Luminance(const aColor: TAlphaColor): Single;
Var
   C: TAlphaColorRec;
Begin
C.Color := aColor;
// F�rmula de percep��o Luma aproximada (BT.601)
Result := (0.299 * C.R + 0.587 * C.G + 0.114 * C.B) / 255.0;
End;

Class Function TNeoColors.IsDark(const aColor: TAlphaColor): Boolean;
Begin
Result := Luminance(aColor) < 0.5;
End;

Class Function TNeoColors.ContrastColor(const aColor: TAlphaColor): TAlphaColor;
Begin
If IsDark(aColor) Then
   Result := TAlphaColors.White
Else
   Result := TAlphaColors.Black;
End;

// -----------------------------------------------------------------------
// TNeoCoreGradient
// -----------------------------------------------------------------------

Constructor TNeoCoreGradient.Create;
Begin
Inherited Create;
FKind       := TNeoGradientKind.gkLinear;
FStartPoint := TPointF.Create(0, 0);
FEndPoint   := TPointF.Create(1, 1);
FCenter     := TPointF.Create(0.5, 0.5);
FRadius     := 0;
FTileMode   := TSkTileMode.Clamp;
FStopCount  := 0;
SetLength(FStops, 8); // Pr�-aloca 8 slots sem realloc frequente
End;

Destructor TNeoCoreGradient.Destroy;
Begin
SetLength(FStops, 0);
Inherited;
End;

Procedure TNeoCoreGradient.DoChanged;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoCoreGradient.SetKind(Const aValue : TNeoGradientKind);
Begin
If FKind <> aValue Then Begin FKind := aValue; DoChanged; End;
End;

Procedure TNeoCoreGradient.SetStartPoint(Const aValue : TPointF);
Begin
If (FStartPoint.X <> aValue.X) Or (FStartPoint.Y <> aValue.Y) Then
   Begin
   FStartPoint := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreGradient.SetEndPoint(Const aValue : TPointF);
Begin
If (FEndPoint.X <> aValue.X) Or (FEndPoint.Y <> aValue.Y) Then
   Begin
   FEndPoint := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreGradient.SetCenter(Const aValue : TPointF);
Begin
If (FCenter.X <> aValue.X) Or (FCenter.Y <> aValue.Y) Then
   Begin
   FCenter := aValue;
   DoChanged;
   End;
End;

Procedure TNeoCoreGradient.SetRadius(Const aValue : Single);
Begin
If FRadius <> aValue Then Begin FRadius := aValue; DoChanged; End;
End;

Procedure TNeoCoreGradient.SetTileMode(Const aValue : TSkTileMode);
Begin
If FTileMode <> aValue Then Begin FTileMode := aValue; DoChanged; End;
End;

Procedure TNeoCoreGradient.AddStop(aPosition : Single; aColor : TAlphaColor);
Begin
If FStopCount >= Length(FStops) Then
   SetLength(FStops, Length(FStops) + 8);
FStops[FStopCount].Position := aPosition;
FStops[FStopCount].Color    := aColor;
Inc(FStopCount);
DoChanged;
End;

Procedure TNeoCoreGradient.ClearStops;
Begin
FStopCount := 0;
DoChanged;
End;

Function TNeoCoreGradient.MakeShader(Const aBounds : TRectF) : ISkShader;
Var
   LColors    : TArray<TAlphaColor>;
   LPositions : TArray<Single>;
   LStart     : TPointF;
   LEnd       : TPointF;
   LCenter    : TPointF;
   LRadius    : Single;
   Li         : Integer;
Begin
Result := Nil;
If FStopCount < 2 Then Exit;

// Converte stops para arrays do Skia
SetLength(LColors,    FStopCount);
SetLength(LPositions, FStopCount);
For Li := 0 To FStopCount - 1 Do
   Begin
   LColors   [Li] := FStops[Li].Color;
   LPositions[Li] := FStops[Li].Position;
   End;

// Converte pontos relativos (0..1) para coordenadas absolutas do bounds
Case FKind Of
   TNeoGradientKind.gkLinear :
      Begin
      LStart := TPointF.Create(aBounds.Left + FStartPoint.X * aBounds.Width,
                               aBounds.Top  + FStartPoint.Y * aBounds.Height);
      LEnd   := TPointF.Create(aBounds.Left + FEndPoint.X   * aBounds.Width,
                               aBounds.Top  + FEndPoint.Y   * aBounds.Height);
      Result := TSkShader.MakeGradientLinear(LStart, LEnd, LColors, LPositions, FTileMode);
      End;
   TNeoGradientKind.gkRadial :
      Begin
      LCenter := TPointF.Create(aBounds.Left + FCenter.X * aBounds.Width,
                                aBounds.Top  + FCenter.Y * aBounds.Height);
      If FRadius <= 0 Then
         LRadius := Max(
            Max(Hypot(aBounds.Left  - LCenter.X, aBounds.Top    - LCenter.Y),
                Hypot(aBounds.Right - LCenter.X, aBounds.Top    - LCenter.Y)),
            Max(Hypot(aBounds.Left  - LCenter.X, aBounds.Bottom - LCenter.Y),
                Hypot(aBounds.Right - LCenter.X, aBounds.Bottom - LCenter.Y)))
      Else
         LRadius := FRadius;
      Result := TSkShader.MakeGradientRadial(LCenter, LRadius, LColors, LPositions, FTileMode);
      End;
   TNeoGradientKind.gkSweep :
      Begin
      LCenter := TPointF.Create(aBounds.Left + FCenter.X * aBounds.Width,
                                aBounds.Top  + FCenter.Y * aBounds.Height);
      Result := TSkShader.MakeGradientSweep(LCenter, LColors, LPositions);
      End;
   End;
End;

// -----------------------------------------------------------------------
// TNeoCoreStroke
// -----------------------------------------------------------------------

Constructor TNeoCoreStroke.Create;
Begin
Inherited Create;
FCap         := TNeoStrokeCap.scFlat;
FJoin        := TNeoStrokeJoin.sjMiter;
FMiterLimit  := 4.0;
FDashOffset  := 0;
FEffectDirty := False;
End;

Destructor TNeoCoreStroke.Destroy;
Begin
SetLength(FDash, 0);
FCachedEffect := Nil;
Inherited;
End;

Procedure TNeoCoreStroke.DoChanged;
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Procedure TNeoCoreStroke.SetCap(Const aValue : TNeoStrokeCap);
Begin
If FCap <> aValue Then Begin FCap := aValue; DoChanged; End;
End;

Procedure TNeoCoreStroke.SetJoin(Const aValue : TNeoStrokeJoin);
Begin
If FJoin <> aValue Then Begin FJoin := aValue; DoChanged; End;
End;

Procedure TNeoCoreStroke.SetMiterLimit(Const aValue : Single);
Begin
If FMiterLimit <> aValue Then Begin FMiterLimit := aValue; DoChanged; End;
End;

Procedure TNeoCoreStroke.SetDashOffset(Const aValue : Single);
Begin
If FDashOffset <> aValue Then
   Begin
   FDashOffset  := aValue;
   FEffectDirty := True;
   DoChanged;
   End;
End;

Procedure TNeoCoreStroke.SetDash(Const aDash : TArray<Single>; aDashOffset : Single);
Begin
FDash        := Copy(aDash);
FDashOffset  := aDashOffset;
FEffectDirty := True;
FCachedEffect := Nil;
DoChanged;
End;

Procedure TNeoCoreStroke.ClearDash;
Begin
SetLength(FDash, 0);
FEffectDirty  := False;
FCachedEffect := Nil;
DoChanged;
End;

Function TNeoCoreStroke.MakePathEffect : ISkPathEffect;
Begin
If Length(FDash) >= 2 Then
   Begin
   If FEffectDirty Or (FCachedEffect = Nil) Then
      Begin
      FCachedEffect := TSkPathEffect.MakeDash(FDash, FDashOffset);
      FEffectDirty  := False;
      End;
   Result := FCachedEffect;
   End
Else
   Result := Nil;
End;

Function TNeoCoreStroke.SkiaStrokeCap : TSkStrokeCap;
Begin
Case FCap Of
   TNeoStrokeCap.scFlat   : Result := TSkStrokeCap.Butt;
   TNeoStrokeCap.scRound  : Result := TSkStrokeCap.Round;
   TNeoStrokeCap.scSquare : Result := TSkStrokeCap.Square;
   Else                    Result := TSkStrokeCap.Butt;
   End;
End;

Function TNeoCoreStroke.SkiaStrokeJoin : TSkStrokeJoin;
Begin
Case FJoin Of
   TNeoStrokeJoin.sjMiter : Result := TSkStrokeJoin.Miter;
   TNeoStrokeJoin.sjRound : Result := TSkStrokeJoin.Round;
   TNeoStrokeJoin.sjBevel : Result := TSkStrokeJoin.Bevel;
   Else                    Result := TSkStrokeJoin.Miter;
   End;
End;

end.
