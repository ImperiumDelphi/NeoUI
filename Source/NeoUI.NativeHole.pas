{*******************************************************************************
  NeoUI - Furo transparente no overlay Skia para views nativas (câmera, mapa, vídeo)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
*******************************************************************************}
unit NeoUI.NativeHole;

interface

uses
   System.Types,
   System.UITypes,
   System.Skia;

type
   TNeoNativeHoleCorners = record
      TopLeft     : Single;
      TopRight    : Single;
      BottomRight : Single;
      BottomLeft  : Single;
      class function Uniform(const aRadius : Single) : TNeoNativeHoleCorners; static;
      class function Zero : TNeoNativeHoleCorners; static;
      function IsRect : Boolean;
   end;

{ Abre um buraco transparente no overlay para a view nativa por baixo.
  aRect em coordenadas locais do controle. Cantos seguem Background.Radius do shape. }
procedure NeoPunchNativeHole(const aCanvas : ISkCanvas; const aRect : TRectF;
   const aCorners : TNeoNativeHoleCorners);

implementation

uses
   System.Math;

{ TNeoNativeHoleCorners }

class function TNeoNativeHoleCorners.Uniform(const aRadius : Single) : TNeoNativeHoleCorners;
begin
Result.TopLeft     := aRadius;
Result.TopRight    := aRadius;
Result.BottomRight := aRadius;
Result.BottomLeft  := aRadius;
end;

class function TNeoNativeHoleCorners.Zero : TNeoNativeHoleCorners;
begin
Result := Uniform(0);
end;

function TNeoNativeHoleCorners.IsRect : Boolean;
begin
Result := (TopLeft <= 0) and (TopRight <= 0) and (BottomRight <= 0) and (BottomLeft <= 0);
end;

Var
   GNativeHolePaint : ISkPaint;

Function NativeHolePaint : ISkPaint;
Begin
If GNativeHolePaint = Nil Then
   Begin
   GNativeHolePaint           := TSkPaint.Create;
   GNativeHolePaint.Blender   := TSkBlender.MakeMode(TSkBlendMode.Clear);
   GNativeHolePaint.Style     := TSkPaintStyle.Fill;
   { AntiAlias no Clear gera franja semi-transparente na borda -> linha clara
     de ~1px (fundo FMX) na costura com a view nativa. }
   GNativeHolePaint.AntiAlias := False;
   End;
Result := GNativeHolePaint;
End;

Procedure NeoPunchNativeHole(const aCanvas : ISkCanvas; const aRect : TRectF;
   const aCorners : TNeoNativeHoleCorners);
Var
   LPaint       : ISkPaint;
   LRadii       : TSkRoundRectRadii;
   LRoundRect   : ISkRoundRect;
   LPathBuilder : ISkPathBuilder;
Begin
If (aCanvas = Nil) Or aRect.IsEmpty Then
   Exit;

LPaint := NativeHolePaint;
If aCorners.IsRect Then
   aCanvas.DrawRect(aRect, LPaint)
Else
   Begin
   LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(aCorners.TopLeft, aCorners.TopLeft);
   LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(aCorners.TopRight, aCorners.TopRight);
   LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(aCorners.BottomRight, aCorners.BottomRight);
   LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(aCorners.BottomLeft, aCorners.BottomLeft);
   LRoundRect   := TSkRoundRect.Create(aRect, LRadii);
   LPathBuilder := TSkPathBuilder.Create;
   LPathBuilder.AddRoundRect(LRoundRect);
   aCanvas.DrawPath(LPathBuilder.Detach, LPaint);
   End;
End;

end.
