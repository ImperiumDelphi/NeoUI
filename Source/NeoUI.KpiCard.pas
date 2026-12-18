Unit NeoUI.KpiCard;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.WidgetBase,
   NeoUI.Theme;

Type
   TNeoKpiCard = Class(TNeoClickableWidget)
   Private
      FTitle          : String;
      FCount          : Integer;
      FCountSuffix    : String;
      FValueText      : String;
      FSubtitle       : String;
      FFillColor      : TAlphaColor;
      FBorderColor    : TAlphaColor;
      FTextColor      : TAlphaColor;
      FBadgeFillColor : TAlphaColor;
      FSubColor       : TAlphaColor;
      FCornerRadius   : Single;
      FIsHovered      : Boolean;
      FIsPressed      : Boolean;
      FFontTitle      : ISkFont;
      FDrawPaint      : ISkPaint;
      FFontBadge      : ISkFont;
      FFontValue      : ISkFont;
      FFontSub        : ISkFont;
      FOnTap          : TProc;
      Procedure EnsureFonts;
   Protected
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseMove(Const aShift : TShiftState; Const aX, aY : Single); Override;
      Procedure MouseLeave(Const aX, aY : Single); Override;
   Public
      Constructor Create; Override;

      Function Title          (Const aText   : String)      : TNeoKpiCard;
      Function Count          (Const aCount  : Integer)     : TNeoKpiCard;
      Function CountSuffix    (Const aSuffix : String)      : TNeoKpiCard;
      Function ValueText      (Const aText   : String)      : TNeoKpiCard;
      Function ValueCurrency  (Const aValue  : Double)      : TNeoKpiCard;
      Function Subtitle       (Const aText   : String)      : TNeoKpiCard;
      Function FillColor      (Const aColor  : TAlphaColor) : TNeoKpiCard;
      Function BorderColor    (Const aColor  : TAlphaColor) : TNeoKpiCard;
      Function TextColor      (Const aColor  : TAlphaColor) : TNeoKpiCard;
      Function BadgeFillColor (Const aColor  : TAlphaColor) : TNeoKpiCard;
      Function SubColor       (Const aColor  : TAlphaColor) : TNeoKpiCard;
      Function Radius   (Const aRadius : Single)      : TNeoKpiCard;
      Function OnTap          (Const aProc   : TProc)       : TNeoKpiCard;
   End;

Implementation

Uses
   NeoUI.I18n;

{ TNeoKpiCard }

Constructor TNeoKpiCard.Create;
Begin
Inherited Create;
FTitle          := '';
FCount          := 0;
FCountSuffix    := '';
FValueText      := 'R$ 0,00';
FSubtitle       := 'Toque para ver lista';
FFillColor      := $FFF4F5F7;
FBorderColor    := $FFE0E4EA;
FTextColor      := $FF334155;
FBadgeFillColor := $FFE6E9EE;
FSubColor       := $FF64748B;
FCornerRadius   := 14;
FIsHovered      := False;
FIsPressed      := False;
PropHeight      := 86;
PropHitTest     := True;
FDrawPaint      := TSkPaint.Create;
FDrawPaint.AntiAlias := True;
Theme.Ignore.Done;
Background.Color(TAlphaColors.Null).Thickness(0).Done;
End;

Procedure TNeoKpiCard.EnsureFonts;
Var
   LTypeNorm : ISkTypeface;
   LTypeBold : ISkTypeface;
Begin
If FFontTitle <> Nil Then
   Exit;
LTypeNorm  := TSkTypeface.MakeFromName('Roboto', TSkFontStyle.Normal);
LTypeBold  := TSkTypeface.MakeFromName('Roboto', TSkFontStyle.Bold);
FFontTitle := TSkFont.Create(LTypeBold, 12);
FFontBadge := TSkFont.Create(LTypeBold, 11);
FFontValue := TSkFont.Create(LTypeBold, 17);
FFontSub   := TSkFont.Create(LTypeNorm, 10.5);
End;

Function TNeoKpiCard.Title(Const aText : String) : TNeoKpiCard;
Begin
Result := Self;
FTitle := aText;
InvalidateControl;
End;

Function TNeoKpiCard.Count(Const aCount : Integer) : TNeoKpiCard;
Begin
Result := Self;
FCount := aCount;
InvalidateControl;
End;

Function TNeoKpiCard.CountSuffix(Const aSuffix : String) : TNeoKpiCard;
Begin
Result       := Self;
FCountSuffix := aSuffix;
InvalidateControl;
End;

Function TNeoKpiCard.ValueText(Const aText : String) : TNeoKpiCard;
Begin
Result     := Self;
FValueText := aText;
InvalidateControl;
End;

Function TNeoKpiCard.ValueCurrency(Const aValue : Double) : TNeoKpiCard;
Var
   LFs : TFormatSettings;
Begin
Result     := Self;
LFs        := NeoLang.FormatSettings;
FValueText := 'R$ ' + FormatFloat('#,##0.00', aValue, LFs);
InvalidateControl;
End;

Function TNeoKpiCard.Subtitle(Const aText : String) : TNeoKpiCard;
Begin
Result    := Self;
FSubtitle := aText;
InvalidateControl;
End;

Function TNeoKpiCard.FillColor(Const aColor : TAlphaColor) : TNeoKpiCard;
Begin
Result     := Self;
FFillColor := aColor;
InvalidateControl;
End;

Function TNeoKpiCard.BorderColor(Const aColor : TAlphaColor) : TNeoKpiCard;
Begin
Result       := Self;
FBorderColor := aColor;
InvalidateControl;
End;

Function TNeoKpiCard.TextColor(Const aColor : TAlphaColor) : TNeoKpiCard;
Begin
Result     := Self;
FTextColor := aColor;
InvalidateControl;
End;

Function TNeoKpiCard.BadgeFillColor(Const aColor : TAlphaColor) : TNeoKpiCard;
Begin
Result          := Self;
FBadgeFillColor := aColor;
InvalidateControl;
End;

Function TNeoKpiCard.SubColor(Const aColor : TAlphaColor) : TNeoKpiCard;
Begin
Result    := Self;
FSubColor := aColor;
InvalidateControl;
End;

Function TNeoKpiCard.Radius(Const aRadius : Single) : TNeoKpiCard;
Begin
Result        := Self;
FCornerRadius := Max(0, aRadius);
InvalidateControl;
End;

Function TNeoKpiCard.OnTap(Const aProc : TProc) : TNeoKpiCard;
Begin
Result := Self;
FOnTap := aProc;
End;

Procedure TNeoKpiCard.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
Inherited MouseDown(aButton, aShift, aX, aY);
FIsPressed := True;
InvalidateControl;
End;

Procedure TNeoKpiCard.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
Begin
Inherited MouseMove(aShift, aX, aY);
If Not FIsHovered Then
   Begin
   FIsHovered := True;
   InvalidateControl;
   End;
End;

Procedure TNeoKpiCard.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Var
   LInside : Boolean;
Begin
Inherited MouseUp(aButton, aShift, aX, aY);
LInside := (aX >= 0) And (aY >= 0) And (aX <= PropWidth) And (aY <= PropHeight);
If FIsPressed And LInside And Assigned(FOnTap) Then
   FOnTap();
FIsPressed := False;
InvalidateControl;
End;

Procedure TNeoKpiCard.MouseLeave(Const aX, aY : Single);
Begin
Inherited MouseLeave(aX, aY);
If FIsHovered Or FIsPressed Then
   Begin
   FIsHovered := False;
   FIsPressed := False;
   InvalidateControl;
   End;
End;

Procedure TNeoKpiCard.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LRect     : TRectF;
   LBadgeTxt : String;
   LBadgeTw  : Single;
   LBadgeW   : Single;
   LBadgeR   : TRectF;
Begin
Inherited PaintForeground(aCanvas);
EnsureFonts;

LRect            := RectF(0.5, 0.5, PropWidth - 0.5, PropHeight - 0.5);

{ Fundo sólido pastel sóbrio }
FDrawPaint.Style := TSkPaintStyle.Fill;
FDrawPaint.Color := FFillColor;
aCanvas.DrawRoundRect(LRect, FCornerRadius, FCornerRadius, FDrawPaint);

If FIsPressed Then
   Begin
   FDrawPaint.Color := $120F172A;
   aCanvas.DrawRoundRect(LRect, FCornerRadius, FCornerRadius, FDrawPaint);
   End
Else If FIsHovered Then
   Begin
   FDrawPaint.Color := $080F172A;
   aCanvas.DrawRoundRect(LRect, FCornerRadius, FCornerRadius, FDrawPaint);
   End;

{ Borda discreta }
FDrawPaint.Style       := TSkPaintStyle.Stroke;
FDrawPaint.StrokeWidth := 1;
FDrawPaint.Color       := FBorderColor;
aCanvas.DrawRoundRect(LRect, FCornerRadius, FCornerRadius, FDrawPaint);

{ Pill de quantidade no canto superior direito }
LBadgeTxt := IntToStr(FCount);
If FCountSuffix <> '' Then
   LBadgeTxt := LBadgeTxt + ' ' + FCountSuffix;
LBadgeTw := FFontBadge.MeasureText(LBadgeTxt);
LBadgeW  := Max(26, LBadgeTw + 14);
LBadgeR  := RectF(PropWidth - 12 - LBadgeW, 10, PropWidth - 12, 30);

FDrawPaint.Style := TSkPaintStyle.Fill;
FDrawPaint.Color := FBadgeFillColor;
aCanvas.DrawRoundRect(LBadgeR, 10, 10, FDrawPaint);

FDrawPaint.Color := FTextColor;
aCanvas.DrawSimpleText(LBadgeTxt,
   LBadgeR.Left + (LBadgeR.Width - LBadgeTw) * 0.5,
   LBadgeR.Top + 14, FFontBadge, FDrawPaint);

{ Título no topo esquerdo }
FDrawPaint.Color := FTextColor;
aCanvas.DrawSimpleText(FTitle, 12, 24, FFontTitle, FDrawPaint);

{ Valor monetário em destaque }
FDrawPaint.Color := FTextColor;
aCanvas.DrawSimpleText(FValueText, 12, 54, FFontValue, FDrawPaint);

{ Subtítulo discreto no rodapé }
If FSubtitle <> '' Then
   Begin
   FDrawPaint.Color := FSubColor;
   aCanvas.DrawSimpleText(FSubtitle, 12, PropHeight - 11, FFontSub, FDrawPaint);
   End;
End;

End.
