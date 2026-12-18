Unit NeoUI.Objects;

Interface

Uses
   System.Types,
   System.UITypes,
   System.Classes,
   System.SysUtils,
   System.Math,
   System.Skia,
   FMX.Types,
   FMX.Graphics,
   FMX.Skia,
   NeoUI.Interfaces,
   NeoUI.Theme,
   NeoUI.CorePath;

Type
   {$M+}
   { TNeoRectangle }
   TNeoRectangle = Class(TNeoCorePath)
   Protected
      Procedure BuildPath; Override;
   Public
      Constructor Create; Override;
      Function Radius(aV: Single)                  : TNeoRectangle; Overload;
      Function Radius(aTL, aTR, aBR, aBL: Single)      : TNeoRectangle; Overload;
      Function Radius(Const aRadius : TNeoRadius)      : TNeoRectangle; Overload;
   End;

   { TNeoCircle }
   TNeoCircle = Class(TNeoCorePath)
   Protected
      Procedure BuildPath; Override;
   Public
      Constructor Create; Override;
   End;

   { TNeoEllipse }
   TNeoEllipse = Class(TNeoCorePath)
   Protected
      Procedure BuildPath; Override;
   Public
      Constructor Create; Override;
   End;

   { TNeoPie }
   TNeoPie = Class(TNeoCorePath)
   Private
      FStartAngle: Single;
      FSweepAngle: Single;
      FCircleMode: Boolean;
      Procedure SetPropStartAngle(Const Value: Single);
      Procedure SetPropSweepAngle(Const Value: Single);
      Procedure SetPropCircleMode(Const Value: Boolean);
   Protected
      Procedure BuildPath; Override;
   Public
      Constructor Create; Override;
      Function StartAngle (Const aValue: Single) : TNeoPie;
      Function SweepAngle (Const aValue: Single) : TNeoPie;
      Function CircleMode (Const aValue: Boolean): TNeoPie;
   End;

   { TNeoArc }
   TNeoArc = Class(TNeoCorePath)
   Private
      FStartAngle: Single;
      FSweepAngle: Single;
      FCircleMode: Boolean;
      Procedure SetPropStartAngle(Const Value: Single);
      Procedure SetPropSweepAngle(Const Value: Single);
      Procedure SetPropCircleMode(Const Value: Boolean);
   Protected
      Procedure BuildPath; Override;
   Public
      Constructor Create; Override;
      Function StartAngle (Const aValue: Single)  : TNeoArc;
      Function SweepAngle (Const aValue: Single)  : TNeoArc;
      Function CircleMode (Const aValue: Boolean) : TNeoArc;
   End;

   { TNeoLine }
   TNeoLine = Class(TNeoCorePath)
   Private
      FStartPoint: TPointF;
      FStopPoint: TPointF;
      Procedure SetPropStartPoint(Const Value: TPointF);
      Procedure SetPropStopPoint(Const Value: TPointF);
   Protected
      Procedure BuildPath; Override;
   Public
      Constructor Create; Override;
      Function StartPoint (Const aValue: TPointF): TNeoLine;
      Function StopPoint  (Const aValue: TPointF): TNeoLine;
   End;

   { TNeoPath }
   TNeoPath = Class(TNeoCorePath)
   Public
      Constructor Create; Override;
   End;

   { TNeoHorizontalLine }
   TNeoHorizontalLine = Class(TNeoCorePath)
   Private
      FAlign: TTextAlign;
      Procedure SetPropLineAlign(Const Value: TTextAlign);
   Protected
      Procedure BuildPath; Override;
   Public
      Constructor Create; Override;
      Function AlignLeading  : TNeoHorizontalLine;
      Function AlignCenter   : TNeoHorizontalLine;
      Function AlignTrailing : TNeoHorizontalLine;
      Function Color(Const aColor: TAlphaColor): TNeoHorizontalLine;
      Function Thickness(Const aValue: Single) : TNeoHorizontalLine;
   End;

   { TNeoVerticalLine }
   TNeoVerticalLine = Class(TNeoCorePath)
   Private
      FAlign: TTextAlign;
      Procedure SetPropLineAlign(Const Value: TTextAlign);
   Protected
      Procedure BuildPath; Override;
   Public
      Constructor Create; Override;
      Function AlignLeading  : TNeoVerticalLine;
      Function AlignCenter   : TNeoVerticalLine;
      Function AlignTrailing : TNeoVerticalLine;
      Function Color(Const aColor: TAlphaColor): TNeoVerticalLine;
      Function Thickness(Const aValue: Single) : TNeoVerticalLine;
   End;
   {$M-}

Implementation

{ ============================================================================ }
{ TNeoRectangle                                                                 }
{ ============================================================================ }

Constructor TNeoRectangle.Create;
Begin
Inherited Create;
ApplyState(TNeoElevation.evFloating);
End;

Function TNeoRectangle.Radius(aV: Single): TNeoRectangle;
Begin
Background.Radius(aV).Done;
Result := Self;
End;

Function TNeoRectangle.Radius(aTL, aTR, aBR, aBL: Single): TNeoRectangle;
Begin
Background.Radius(aTL, aTR, aBR, aBL).Done;
Result := Self;
End;

Function TNeoRectangle.Radius(Const aRadius : TNeoRadius): TNeoRectangle;
Begin
Result := TNeoRectangle(Inherited Radius(aRadius));
End;

Procedure TNeoRectangle.BuildPath;
Var
   LRect      : TRectF;
   LBuilder   : ISkPathBuilder;
   LRadii     : TSkRoundRectRadii;
   LRoundRect : ISkRoundRect;
Begin
Inherited;
LRect := RectF(0, 0, PropWidth, PropHeight);

If FBdStyle <> TBrushKind.None Then
   Begin
   LRect.Inflate(-(FBdWidth / 2), -(FBdWidth / 2));
   End;

LBuilder := TSkPathBuilder.Create;

If (FBgRadiusTL > 0) Or (FBgRadiusTR > 0) Or 
   (FBgRadiusBR > 0) Or (FBgRadiusBL > 0) Then
   Begin
   LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(FBgRadiusTL, FBgRadiusTL);
   LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(FBgRadiusTR, FBgRadiusTR);
   LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(FBgRadiusBR, FBgRadiusBR);
   LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(FBgRadiusBL, FBgRadiusBL);

   LRoundRect := TSkRoundRect.Create;
   LRoundRect.SetRect(LRect, LRadii);
   LBuilder.AddRoundRect(LRoundRect);
   End
Else
   Begin
   LBuilder.AddRect(LRect);
   End;

FPathData := LBuilder.Detach;
FNeedUpdate := False;
End;

{ ============================================================================ }
{ TNeoCircle                                                                    }
{ ============================================================================ }

Constructor TNeoCircle.Create;
Begin
Inherited Create;
ApplyState(TNeoElevation.evRaised);
End;

Procedure TNeoCircle.BuildPath;
Var
   LBuilder: ISkPathBuilder;
   LRect: TRectF;
Begin
Inherited;
If PropWidth < PropHeight Then
   LRect := RectF(0, 0, PropWidth, PropWidth)
Else
   LRect := RectF(0, 0, PropHeight, PropHeight);

If FBdStyle <> TBrushKind.None Then
   LRect.Inflate(-(FBdWidth / 2), -(FBdWidth / 2));

LRect := LRect.CenterAt(RectF(0, 0, PropWidth, PropHeight));

LBuilder := TSkPathBuilder.Create;
LBuilder.AddOval(LRect);

FPathData := LBuilder.Detach;
FNeedUpdate := False;
End;

{ ============================================================================ }
{ TNeoEllipse                                                                   }
{ ============================================================================ }

Constructor TNeoEllipse.Create;
Begin
Inherited Create;
ApplyState(TNeoElevation.evFloating);
End;

Procedure TNeoEllipse.BuildPath;
Var
   LBuilder: ISkPathBuilder;
   LRect: TRectF;
Begin
Inherited;
LRect := RectF(0, 0, PropWidth, PropHeight);

If FBdStyle <> TBrushKind.None Then
   LRect.Inflate(-(FBdWidth / 2), -(FBdWidth / 2));

LBuilder := TSkPathBuilder.Create;
LBuilder.AddOval(LRect);

FPathData := LBuilder.Detach;
FNeedUpdate := False;
End;

{ ============================================================================ }
{ TNeoPie                                                                       }
{ ============================================================================ }

Constructor TNeoPie.Create;
Begin
Inherited Create;
SetRole(TNeoRole.nrPrimary);
FStartAngle := 0;
FSweepAngle := -90;
FCircleMode := False;
End;

Procedure TNeoPie.SetPropStartAngle(Const Value: Single);
Begin
If FStartAngle <> Value Then
   Begin
   FStartAngle := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Procedure TNeoPie.SetPropSweepAngle(Const Value: Single);
Begin
If FSweepAngle <> Value Then
   Begin
   FSweepAngle := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Procedure TNeoPie.SetPropCircleMode(Const Value: Boolean);
Begin
If FCircleMode <> Value Then
   Begin
   FCircleMode := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Function TNeoPie.StartAngle(Const aValue: Single): TNeoPie;
Begin
SetPropStartAngle(aValue);
Result := Self;
End;

Function TNeoPie.SweepAngle(Const aValue: Single): TNeoPie;
Begin
SetPropSweepAngle(aValue);
Result := Self;
End;

Function TNeoPie.CircleMode(Const aValue: Boolean): TNeoPie;
Begin
SetPropCircleMode(aValue);
Result := Self;
End;

Procedure TNeoPie.BuildPath;
Var
   LBuilder: ISkPathBuilder;
   LRect: TRectF;
Begin
Inherited;
If FCircleMode Then
   Begin
   If PropWidth < PropHeight Then
      LRect := RectF(0, 0, PropWidth, PropWidth)
   Else
      LRect := RectF(0, 0, PropHeight, PropHeight);
   End
Else
   LRect := RectF(0, 0, PropWidth, PropHeight);

If FBdStyle <> TBrushKind.None Then
   LRect.Inflate(-(FBdWidth / 2), -(FBdWidth / 2));

If FCircleMode Then
   LRect := LRect.CenterAt(RectF(0, 0, PropWidth, PropHeight));

LBuilder := TSkPathBuilder.Create;
LBuilder.MoveTo(LRect.CenterPoint.X, LRect.CenterPoint.Y);
LBuilder.ArcTo(LRect, FStartAngle, FSweepAngle, False);
LBuilder.Close;

FPathData := LBuilder.Detach;
FNeedUpdate := False;
End;

{ ============================================================================ }
{ TNeoArc                                                                       }
{ ============================================================================ }

Constructor TNeoArc.Create;
Begin
Inherited Create;
SetRole(TNeoRole.nrPrimary);
FStartAngle := 0;
FSweepAngle := -90;
FCircleMode := False;
End;

Procedure TNeoArc.SetPropStartAngle(Const Value: Single);
Begin
If FStartAngle <> Value Then
   Begin
   FStartAngle := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Procedure TNeoArc.SetPropSweepAngle(Const Value: Single);
Begin
If FSweepAngle <> Value Then
   Begin
   FSweepAngle := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Procedure TNeoArc.SetPropCircleMode(Const Value: Boolean);
Begin
If FCircleMode <> Value Then
   Begin
   FCircleMode := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Function TNeoArc.StartAngle(Const aValue: Single): TNeoArc;
Begin
SetPropStartAngle(aValue);
Result := Self;
End;

Function TNeoArc.SweepAngle(Const aValue: Single): TNeoArc;
Begin
SetPropSweepAngle(aValue);
Result := Self;
End;

Function TNeoArc.CircleMode(Const aValue: Boolean): TNeoArc;
Begin
SetPropCircleMode(aValue);
Result := Self;
End;

Procedure TNeoArc.BuildPath;
Var
   LBuilder: ISkPathBuilder;
   LRect: TRectF;
Begin
Inherited;
If FCircleMode Then
   Begin
   If PropWidth < PropHeight Then
      LRect := RectF(0, 0, PropWidth, PropWidth)
   Else
      LRect := RectF(0, 0, PropHeight, PropHeight);
   End
Else
   LRect := RectF(0, 0, PropWidth, PropHeight);

If FBdStyle <> TBrushKind.None Then
   LRect.Inflate(-(FBdWidth / 2), -(FBdWidth / 2));

If FCircleMode Then
   LRect := LRect.CenterAt(RectF(0, 0, PropWidth, PropHeight));

LBuilder := TSkPathBuilder.Create;
LBuilder.AddArc(LRect, FStartAngle, FSweepAngle);

FPathData := LBuilder.Detach;
FNeedUpdate := False;
End;

{ ============================================================================ }
{ TNeoLine                                                                      }
{ ============================================================================ }

Constructor TNeoLine.Create;
Begin
Inherited Create;
SetRole(TNeoRole.nrPrimary);
FStartPoint := TPointF.Create(0, 0);
FStopPoint := TPointF.Create(1, 1);
PropBgColor := TAlphaColors.Null; 
End;

Procedure TNeoLine.SetPropStartPoint(Const Value: TPointF);
Begin
If (FStartPoint.X <> Value.X) Or (FStartPoint.Y <> Value.Y) Then
   Begin
   FStartPoint := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Procedure TNeoLine.SetPropStopPoint(Const Value: TPointF);
Begin
If (FStopPoint.X <> Value.X) Or (FStopPoint.Y <> Value.Y) Then
   Begin
   FStopPoint := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Function TNeoLine.StartPoint(Const aValue: TPointF): TNeoLine;
Begin
SetPropStartPoint(aValue);
Result := Self;
End;

Function TNeoLine.StopPoint(Const aValue: TPointF): TNeoLine;
Begin
SetPropStopPoint(aValue);
Result := Self;
End;

Procedure TNeoLine.BuildPath;
Var
   LBuilder: ISkPathBuilder;
Begin
Inherited;
LBuilder := TSkPathBuilder.Create;
LBuilder.MoveTo(FStartPoint.X * PropWidth, FStartPoint.Y * PropHeight);
LBuilder.LineTo(FStopPoint.X * PropWidth, FStopPoint.Y * PropHeight);

FPathData := LBuilder.Detach;
FNeedUpdate := False;
End;

{ ============================================================================ }
{ TNeoPath                                                                      }
{ ============================================================================ }

Constructor TNeoPath.Create;
Begin
Inherited Create;
Background.None.Done;
SetRole(TNeoRole.nrPrimary);
End;

{ ============================================================================ }
{ TNeoHorizontalLine                                                            }
{ ============================================================================ }

Constructor TNeoHorizontalLine.Create;
Begin
Inherited Create;
FAlign := TTextAlign.Center;
PropBgColor := TAlphaColors.Null;
Background.BorderColor(TAlphaColors.Black).Thickness(1).Done;
End;

Procedure TNeoHorizontalLine.SetPropLineAlign(Const Value: TTextAlign);
Begin
If FAlign <> Value Then
   Begin
   FAlign := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Function TNeoHorizontalLine.AlignLeading: TNeoHorizontalLine;
Begin
SetPropLineAlign(TTextAlign.Leading);
Result := Self;
End;

Function TNeoHorizontalLine.AlignCenter: TNeoHorizontalLine;
Begin
SetPropLineAlign(TTextAlign.Center);
Result := Self;
End;

Function TNeoHorizontalLine.AlignTrailing: TNeoHorizontalLine;
Begin
SetPropLineAlign(TTextAlign.Trailing);
Result := Self;
End;

Function TNeoHorizontalLine.Color(Const aColor: TAlphaColor): TNeoHorizontalLine;
Begin
Background.BorderColor(aColor).Done;
Result := Self;
End;

Function TNeoHorizontalLine.Thickness(Const aValue: Single): TNeoHorizontalLine;
Begin
Background.Thickness(aValue).Done;
Result := Self;
End;

Procedure TNeoHorizontalLine.BuildPath;
Var
   LBuilder : ISkPathBuilder;
   LY       : Single;
Begin
Inherited;
LBuilder := TSkPathBuilder.Create;
Case FAlign Of
   TTextAlign.Leading:  LY := 0;
   TTextAlign.Center:   LY := PropHeight / 2;
   TTextAlign.Trailing: LY := PropHeight;
   Else                 LY := PropHeight / 2;
   End;

LBuilder.MoveTo(0, LY);
LBuilder.LineTo(PropWidth, LY);
FPathData := LBuilder.Detach;
FNeedUpdate := False;
End;

{ ============================================================================ }
{ TNeoVerticalLine                                                              }
{ ============================================================================ }

Constructor TNeoVerticalLine.Create;
Begin
Inherited Create;
FAlign := TTextAlign.Center;
PropBgColor := TAlphaColors.Null;
Background.BorderColor(TAlphaColors.Black).Thickness(1).Done;
End;

Procedure TNeoVerticalLine.SetPropLineAlign(Const Value: TTextAlign);
Begin
If FAlign <> Value Then
   Begin
   FAlign := Value;
   FNeedUpdate := True;
   Invalidate(Self);
   End;
End;

Function TNeoVerticalLine.AlignLeading: TNeoVerticalLine;
Begin
SetPropLineAlign(TTextAlign.Leading);
Result := Self;
End;

Function TNeoVerticalLine.AlignCenter: TNeoVerticalLine;
Begin
SetPropLineAlign(TTextAlign.Center);
Result := Self;
End;

Function TNeoVerticalLine.AlignTrailing: TNeoVerticalLine;
Begin
SetPropLineAlign(TTextAlign.Trailing);
Result := Self;
End;

Function TNeoVerticalLine.Color(Const aColor: TAlphaColor): TNeoVerticalLine;
Begin
Background.BorderColor(aColor).Done;
Result := Self;
End;

Function TNeoVerticalLine.Thickness(Const aValue: Single): TNeoVerticalLine;
Begin
Background.Thickness(aValue).Done;
Result := Self;
End;

Procedure TNeoVerticalLine.BuildPath;
Var
   LBuilder : ISkPathBuilder;
   LX       : Single;
Begin
Inherited;
LBuilder := TSkPathBuilder.Create;
Case FAlign Of
   TTextAlign.Leading:  LX := 0;
   TTextAlign.Center:   LX := PropWidth / 2;
   TTextAlign.Trailing: LX := PropWidth;
   Else                 LX := PropWidth / 2;
   End;

LBuilder.MoveTo(LX, 0);
LBuilder.LineTo(LX, PropHeight);
FPathData := LBuilder.Detach;
FNeedUpdate := False;
End;

End.
