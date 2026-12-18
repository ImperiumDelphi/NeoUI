Unit NeoUI.Edit.Windows.Cursor;

Interface

Uses
   System.Classes, System.SysUtils, System.Types, System.UITypes,
   FMX.Types, FMX.Graphics, System.Skia, FMX.Skia,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Ani;

Type
   TNeoCursorType = (ctInsert, ctReplace);

   TNeoWindowsCursor = Class(TNeoCoreControl)
   Private
      FCursorType  : TNeoCursorType;
      FCursorColor : TAlphaColor;
      FAniID       : Integer;
      FPaint       : ISkPaint;
   Protected
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
   Public
      Constructor Create; Override;
      Destructor Destroy; Override;
      Class Function GetInstance: TNeoWindowsCursor;
      Class Procedure FreeInstance;

      Function CursorType(const aType : TNeoCursorType) : TNeoWindowsCursor;
      Function Color(const aColor : TAlphaColor) : TNeoWindowsCursor;
      
      Procedure Show;
      Procedure Hide;
      Property PropCursorType  : TNeoCursorType Read FCursorType;
   End;

Function WindowsCursor: TNeoWindowsCursor;

Implementation

Var FInstance : TNeoWindowsCursor;

Function WindowsCursor: TNeoWindowsCursor;
Begin
Result := TNeoWindowsCursor.GetInstance;
End;

{ TNeoWindowsCursor }

Class Function TNeoWindowsCursor.GetInstance: TNeoWindowsCursor;
Begin
If FInstance = Nil Then FInstance := TNeoWindowsCursor.Create;
Result := FInstance;
End;

Class Procedure TNeoWindowsCursor.FreeInstance;
Begin
If FInstance <> Nil Then FreeAndNil(FInstance);
End;

Constructor TNeoWindowsCursor.Create;
Begin
Inherited Create;
FCursorType  := TNeoCursorType.ctInsert;
FCursorColor := TAlphaColors.Black;
FAniID       := -1;
FPaint       := TSkPaint.Create(TSkPaintStyle.Fill);
FPaint.AntiAlias := False;
PropHitTest  := False; // Cursor n�o deve engolir clicks do mouse
PropOpacity  := 0;     // Nasce invis�vel
End;

Destructor TNeoWindowsCursor.Destroy;
Begin
If FAniID <> -1 Then TNeoAnimator.CancelAnimation(FAniID);
FPaint := Nil;
Inherited;
End;

Function TNeoWindowsCursor.CursorType(const aType: TNeoCursorType): TNeoWindowsCursor;
Begin
If FCursorType <> aType Then
   Begin
   FCursorType := aType;
   InvalidateControl;
   End;
Result := Self;
End;

Function TNeoWindowsCursor.Color(const aColor: TAlphaColor): TNeoWindowsCursor;
Begin
If FCursorColor <> aColor Then
   Begin
   FCursorColor := aColor;
   InvalidateControl;
   End;
Result := Self;
End;

Procedure TNeoWindowsCursor.Show;
Begin
If FAniID <> -1 Then TNeoAnimator.CancelAnimation(FAniID);
FAniID := TNeoAnimator.Setup
   .StartFrom(1.0)
   .FinishAt(0.0)
   .Duration(0.3)
   .Loop(True)
   .Reverse(True)
   .AnimateFloat(
      Procedure(aID: Integer; aValue: Single)
      Begin
      PropOpacity := aValue;
      End)
   .Start;
End;

Procedure TNeoWindowsCursor.Hide;
Begin
If FAniID <> -1 Then
   Begin
   TNeoAnimator.CancelAnimation(FAniID);
   FAniID := -1;
   End;
PropOpacity := 0;
End;

Procedure TNeoWindowsCursor.PaintBackground(Const aCanvas: ISkCanvas);
Var
   LRect  : TRectF;
Begin
If PropOpacity <= 0 Then Exit;

FPaint.Color  := FCursorColor;
FPaint.AlphaF := PropOpacity;

If FCursorType = TNeoCursorType.ctInsert Then
   Begin
   LRect := TRectF.Create(0, 0, 2, PropHeight);
   aCanvas.DrawRect(LRect, FPaint);
   End
Else
   Begin
   LRect := TRectF.Create(0, PropHeight - 2, PropWidth, PropHeight);
   aCanvas.DrawRect(LRect, FPaint);
   End;
End;

Initialization

finalization

TNeoWindowsCursor.FreeInstance;

End.
