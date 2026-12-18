unit NeoUI.ColorUtils;

interface

uses
   System.SysUtils,
   System.UITypes,
   System.Types,
   System.Skia;

type
   TNeoColorChangeEvent = procedure(const aColor : TAlphaColor) of object;

   TNeoHSVColor = record
      H : Single;  // 0 .. 360
      S : Single;  // 0 .. 1
      V : Single;  // 0 .. 1
      class function Create(const aH, aSs, aV : Single) : TNeoHSVColor; static;
      function ToAlphaColor : TAlphaColor;
   end;

function ISColorToHex(const aColor : TAlphaColor) : String;
function ISTryParseHexColor(const aText : String; out aColor : TAlphaColor) : Boolean;
function ISRGBToHSV(const aColor : TAlphaColor; const aPreserveHue : Single = -1) : TNeoHSVColor;
function ISHSVToRGB(const aHSV : TNeoHSVColor) : TAlphaColor;
function ISHueBarPositionToHue(const aPosition : Single) : Single;
function ISHueToBarPosition(const aHue : Single) : Single;
function ISHueStripColor(const aHue : Single) : TAlphaColor;
function NeoThemeColorPalette : TArray<TAlphaColor>;
function ISClampF(const aValue, aMin, aMax : Single) : Single;
{ Shader tiled 2x2 — um DrawRect em vez de N tiles. aOrigin = canto do retângulo. }
function ISCheckerboardShader(const aOrigin : TPointF; const aCell : Single = 6) : ISkShader;
procedure ISDrawCheckerboard(const aCanvas : ISkCanvas; const aRect : TRectF; const aCell : Single = 6);

implementation

uses
   System.Math,
   System.Math.Vectors,
   NeoUI.Interfaces,
   NeoUI.Theme;

var
   _CheckerImg  : ISkImage;
   _CheckerCell : Single = -1;

function ISClampF(const aValue, aMin, aMax : Single) : Single;
begin
if aValue < aMin then
   Exit(aMin);
if aValue > aMax then
   Exit(aMax);
Result := aValue;
end;

class function TNeoHSVColor.Create(const aH, aSs, aV : Single) : TNeoHSVColor;
begin
Result.H := aH;
Result.S := aSs;
Result.V := aV;
end;

function TNeoHSVColor.ToAlphaColor : TAlphaColor;
begin
Result := ISHSVToRGB(Self);
end;

function ISColorToHex(const aColor : TAlphaColor) : String;
begin
Result := '#' + UpperCase(IntToHex(Cardinal(aColor), 8));
end;

function ISTryParseHexColor(const aText : String; out aColor : TAlphaColor) : Boolean;
var
   LHex : String;
   LVal : Integer;
begin
LHex := Trim(aText).Replace('#', '');
if Length(LHex) = 6 then
   LHex := 'FF' + LHex;
Result := (Length(LHex) = 8) and TryStrToInt('$' + LHex, LVal);
if Result then
   aColor := TAlphaColor(Cardinal(LVal));
end;

function ISRGBToHSV(const aColor : TAlphaColor; const aPreserveHue : Single) : TNeoHSVColor;
var
   LA   : TAlphaColorRec;
   LR   : Single;
   LG   : Single;
   LB   : Single;
   LMin : Single;
   LMax : Single;
   LD   : Single;
begin
LA := TAlphaColorRec(aColor);
LR := LA.R / 255;
LG := LA.G / 255;
LB := LA.B / 255;
LMin := Min(Min(LR, LG), LB);
LMax := Max(Max(LR, LG), LB);
LD   := LMax - LMin;

Result.V := LMax;
if LD <= 0.0001 then
   begin
   Result.S := 0;
   if aPreserveHue >= 0 then
      Result.H := aPreserveHue
   else
      Result.H := 0;
   Exit;
   end;

Result.S := LD / LMax;

if LMax = LR then
   Result.H := 60 * ((LG - LB) / LD)
else if LMax = LG then
   Result.H := 60 * (2 + (LB - LR) / LD)
else
   Result.H := 60 * (4 + (LR - LG) / LD);

if Result.H < 0 then
   Result.H := Result.H + 360;
end;

function ISHSVToRGB(const aHSV : TNeoHSVColor) : TAlphaColor;
var
   LC   : Single;
   LX   : Single;
   LM   : Single;
   LR   : Single;
   LG   : Single;
   LB   : Single;
   LH   : Single;
   LS   : Single;
   LV   : Single;
   LA   : TAlphaColorRec;
   LHi    : Integer;
   LFract : Single;
begin
LH := aHSV.H;
while LH < 0 do
   LH := LH + 360;
while LH >= 360 do
   LH := LH - 360;
LS := ISClampF(aHSV.S, 0, 1);
LV := ISClampF(aHSV.V, 0, 1);

if LS <= 0.0001 then
   begin
   LA.A := 255;
   LA.R := Round(LV * 255);
   LA.G := Round(LV * 255);
   LA.B := Round(LV * 255);
   Result := LA.Color;
   Exit;
   end;

LC := LV * LS;
LH := LH / 60;
LHi := Trunc(LH) mod 6;
LFract := LH - Trunc(LH);

if (LHi mod 2) = 0 then
   LX := LC * LFract
else
   LX := LC * (1 - LFract);

LM := LV - LC;

case LHi of
   0: begin LR := LC;     LG := LX;     LB := 0;  end;
   1: begin LR := LX;     LG := LC;     LB := 0;  end;
   2: begin LR := 0;      LG := LC;     LB := LX; end;
   3: begin LR := 0;      LG := LX;     LB := LC; end;
   4: begin LR := LX;     LG := 0;      LB := LC; end;
else
   LR := LC;     LG := 0;      LB := LX;
end;

LR := LR + LM;
LG := LG + LM;
LB := LB + LM;

LA.A := 255;
LA.R := Round(ISClampF(LR, 0, 1) * 255);
LA.G := Round(ISClampF(LG, 0, 1) * 255);
LA.B := Round(ISClampF(LB, 0, 1) * 255);
Result := LA.Color;
end;

function ISHueBarPositionToHue(const aPosition : Single) : Single;
begin
Result := ISClampF(aPosition, 0, 1) * 360;
end;

function ISHueToBarPosition(const aHue : Single) : Single;
var
   LH : Single;
begin
LH := aHue;
while LH < 0 do
   LH := LH + 360;
while LH >= 360 do
   LH := LH - 360;
Result := LH / 360;
end;

function ISHueStripColor(const aHue : Single) : TAlphaColor;
begin
Result := ISHSVToRGB(TNeoHSVColor.Create(aHue, 1, 1));
end;

Function NeoThemeColorPalette : TArray<TAlphaColor>;
Var
   I : Integer;
Begin
Result := NeoTheme.Colors.ColorList;
If Length(Result) = 16 Then
   Exit;

SetLength(Result, 16);
If Length(NeoTheme.Colors.ColorList) > 0 Then
   Begin
   For I := 0 To 15 Do
      Result[I] := NeoTheme.Colors.ColorList[I Mod Length(NeoTheme.Colors.ColorList)];
   End
Else
   Begin
   For I := 0 To 15 Do
      Result[I] := NeoTheme.ActiveRole(TNeoRole.nrPrimary).Panels.Primary.Background.Color;
   End;
End;


function EnsureCheckerImage(const aCell : Single) : ISkImage;
var
   LSurf  : ISkSurface;
   LPaint : ISkPaint;
   LSize  : Integer;
   LC     : Single;
begin
LC := Max(2, aCell);
if (_CheckerImg <> nil) and SameValue(_CheckerCell, LC, 0.01) then
   Exit(_CheckerImg);

_CheckerCell := LC;
LSize := Max(2, Round(LC * 2));
LSurf := TSkSurface.MakeRaster(LSize, LSize);
if LSurf = nil then
   Exit(nil);

LPaint := TSkPaint.Create;
LPaint.Style := TSkPaintStyle.Fill;
LPaint.AntiAlias := False;

LPaint.Color := $FFFFFFFF;
LSurf.Canvas.DrawRect(RectF(0, 0, LC, LC), LPaint);
LSurf.Canvas.DrawRect(RectF(LC, LC, LSize, LSize), LPaint);
LPaint.Color := $FFD1D5DB;
LSurf.Canvas.DrawRect(RectF(LC, 0, LSize, LC), LPaint);
LSurf.Canvas.DrawRect(RectF(0, LC, LC, LSize), LPaint);

_CheckerImg := LSurf.MakeImageSnapshot;
Result := _CheckerImg;
end;

function ISCheckerboardShader(const aOrigin : TPointF; const aCell : Single) : ISkShader;
var
   LImg : ISkImage;
   LMat : TMatrix;
begin
LImg := EnsureCheckerImage(aCell);
if LImg = nil then
   Exit(nil);
LMat := TMatrix.CreateTranslation(aOrigin.X, aOrigin.Y);
Result := TSkShader.MakeImage(LImg, LMat, TSkTileMode.Repeat, TSkTileMode.Repeat);
end;

procedure ISDrawCheckerboard(const aCanvas : ISkCanvas; const aRect : TRectF; const aCell : Single);
var
   LPaint  : ISkPaint;
   LShader : ISkShader;
begin
if (aCanvas = nil) or (aRect.Width <= 0) or (aRect.Height <= 0) then
   Exit;
LShader := ISCheckerboardShader(PointF(aRect.Left, aRect.Top), aCell);
if LShader = nil then
   Exit;
LPaint := TSkPaint.Create;
LPaint.Style := TSkPaintStyle.Fill;
LPaint.AntiAlias := False;
LPaint.Shader := LShader;
aCanvas.DrawRect(aRect, LPaint);
end;

end.
