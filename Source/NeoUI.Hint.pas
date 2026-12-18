unit NeoUI.Hint;

interface

{$SCOPEDENUMS ON}

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   FMX.Types,
   FMX.Skia,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Theme,
   NeoUI.TouchManager;

type
   TNeoHint = class;

   INeoDSLHint = interface
      ['{C0E1003B-5A10-4E21-9B01-00000000003B}']
      function Top : TNeoHint;
      function Bottom : TNeoHint;
      function Left : TNeoHint;
      function Right : TNeoHint;
      function Leading : TNeoHint;
      function ShowLeading : TNeoHint;
      function Center : TNeoHint;
      function ShowCenter : TNeoHint;
      function Trailing : TNeoHint;
      function ShowTrailing : TNeoHint;
      function Offset(const aValue : Single) : TNeoHint;
      function ArrowSize(const aValue : Single) : TNeoHint;
      function ShowArrow(const aValue : Boolean = True) : TNeoHint;
      function AutoDismiss(const aValue : Boolean = True) : TNeoHint;
   End;

   TNeoHint = class(TNeoFocusedWidget, INeoDSLHint)
   private
      FPosition          : TNeoHintPosition;
      FAlignment         : TNeoHintAlignment;
      FHintState         : TNeoHintState;
      FOffset            : Single;
      FArrowSize         : Single;
      FShowArrow         : Boolean;
      FAutoDismiss       : Boolean;
      FTargetName        : String;
      [Weak] FTargetCtrl : TNeoCoreControl;
      FLastTargetPos     : TPointF;
      FPaint             : ISkPaint;
      FArrowBuilder      : ISkPathBuilder;

      Function  GetSceneRect : TRectF;
      Procedure CalculatePositionAndBounds(Const aTargetRect : TRectF; Out aFinalRect : TRectF);
      Procedure ClampToScreen(Var aRect : TRectF; Const aScreenRect : TRectF);
      Function  FindTargetByName(Const aName : String) : TNeoCoreControl;
      Procedure DrawArrow(Const aCanvas : ISkCanvas; Const aRect : TRectF; Const aTargetRect : TRectF);
   Protected
      Procedure Paint(Const aCanvas : ISkCanvas); Override;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure ApplyCurrentState; Virtual;
      Procedure OnThemeChanged(aSender : TObject);
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure   KillFocus; Override;
      function    Role : TNeoRoleBuilder<TNeoHint>; Overload;

      { Métodos Fluentes de Posição }
      function Top : TNeoHint;
      function Bottom : TNeoHint;
      function Left : TNeoHint;
      function Right : TNeoHint;

      { Métodos Fluentes de Alinhamento }
      function Leading : TNeoHint;
      function ShowLeading : TNeoHint;
      function Center : TNeoHint;
      function ShowCenter : TNeoHint;
      function Trailing : TNeoHint;
      function ShowTrailing : TNeoHint;

      { Métodos Fluentes de Configuração }
      function Offset(const aValue : Single) : TNeoHint;
      function ArrowSize(const aValue : Single) : TNeoHint;
      function ShowArrow(const aValue : Boolean = True) : TNeoHint;
      function AutoDismiss(const aValue : Boolean = True) : TNeoHint;

      { Métodos de Ação }
      function Show(const aTargetName : string) : TNeoHint; overload;
      function Show(const aTargetControl : TNeoCoreControl) : TNeoHint; overload;
      function Hide : TNeoHint;
      function Toggle : TNeoHint;
      function UpdatePosition : TNeoHint;

      property TargetControl : TNeoCoreControl Read FTargetCtrl;
      property HintState     : TNeoHintState   Read FHintState;
   end;

implementation

uses
   FMX.Forms,
   NeoUI.Widget,
   NeoUI.Form;

{ TNeoHint }

constructor TNeoHint.Create;
Begin
inherited Create;
FPosition    := TNeoHintPosition.hpBottom;
FAlignment   := TNeoHintAlignment.haCenter;
FHintState   := TNeoHintState.hsHidden;
FOffset      := 6.0;
FArrowSize   := 8.0;
FShowArrow   := True;
FAutoDismiss := True;
FPaint        := TSkPaint.Create;
FArrowBuilder := TSkPathBuilder.Create;

PropVisible := False;
SetPropWidth(140.0);
SetPropHeight(50.0);

SetRole(TNeoRole.nrPrimary);
End;

Destructor TNeoHint.Destroy;
Begin
Inherited Destroy;
End;

Function TNeoHint.Role : TNeoRoleBuilder<TNeoHint>;
Begin
Result := TNeoRoleBuilder<TNeoHint>.Create(Self);
End;

Procedure TNeoHint.ApplyCurrentState;
Begin
ApplyTheme;
End;

procedure TNeoHint.OnThemeChanged(aSender : TObject);
Begin
ApplyCurrentState;
InvalidateControl;
End;

function TNeoHint.GetSceneRect : TRectF;
Var
   LForm : TCommonCustomForm;
Begin
If (PropScene <> nil) and (PropScene.GetObject is TCommonCustomForm) Then
   Begin
   LForm := TCommonCustomForm(PropScene.GetObject);
   Result := TRectF.Create(0.0, 0.0, LForm.ClientWidth, LForm.ClientHeight);
   End
Else
   Result := TRectF.Create(0.0, 0.0, 1920.0, 1080.0);
End;

function TNeoHint.FindTargetByName(const aName : string) : TNeoCoreControl;
Begin
If aName.IsEmpty Then
   Exit(nil);
Result := Widget.Control(aName);
End;

function TNeoHint.Top : TNeoHint;
Begin
FPosition := TNeoHintPosition.hpTop;
Result    := Self;
End;

function TNeoHint.Bottom : TNeoHint;
Begin
FPosition := TNeoHintPosition.hpBottom;
Result    := Self;
End;

function TNeoHint.Left : TNeoHint;
Begin
FPosition := TNeoHintPosition.hpLeft;
Result    := Self;
End;

function TNeoHint.Right : TNeoHint;
Begin
FPosition := TNeoHintPosition.hpRight;
Result    := Self;
End;

function TNeoHint.Leading : TNeoHint;
Begin
FAlignment := TNeoHintAlignment.haLeading;
Result     := Self;
End;

function TNeoHint.ShowLeading : TNeoHint;
Begin
Result := Leading;
End;

function TNeoHint.Center : TNeoHint;
Begin
FAlignment := TNeoHintAlignment.haCenter;
Result     := Self;
End;

function TNeoHint.ShowCenter : TNeoHint;
Begin
Result := Center;
End;

function TNeoHint.Trailing : TNeoHint;
Begin
FAlignment := TNeoHintAlignment.haTrailing;
Result     := Self;
End;

function TNeoHint.ShowTrailing : TNeoHint;
Begin
Result := Trailing;
End;

function TNeoHint.Offset(const aValue : Single) : TNeoHint;
Begin
FOffset := Max(0.0, aValue);
Result  := Self;
End;

function TNeoHint.ArrowSize(const aValue : Single) : TNeoHint;
Begin
FArrowSize := Max(0.0, aValue);
InvalidateControl;
Result := Self;
End;

function TNeoHint.ShowArrow(const aValue : Boolean) : TNeoHint;
Begin
FShowArrow := aValue;
InvalidateControl;
Result := Self;
End;

function TNeoHint.AutoDismiss(const aValue : Boolean) : TNeoHint;
Begin
FAutoDismiss := aValue;
Result       := Self;
End;

procedure TNeoHint.CalculatePositionAndBounds(const aTargetRect : TRectF; out aFinalRect : TRectF);
Var
   LX, LY, LW, LH : Single;
Begin
LW := PropWidth;
LH := PropHeight;

Case FPosition Of
   TNeoHintPosition.hpTop:
      Begin
      LY := aTargetRect.Top - LH - FOffset;
      Case FAlignment Of
         TNeoHintAlignment.haLeading  : LX := aTargetRect.Left;
         TNeoHintAlignment.haCenter   : LX := aTargetRect.Left + (aTargetRect.Width - LW) / 2.0;
         TNeoHintAlignment.haTrailing : LX := aTargetRect.Right - LW;
         End;
      End;

   TNeoHintPosition.hpBottom:
      Begin
      LY := aTargetRect.Bottom + FOffset;
      Case FAlignment Of
         TNeoHintAlignment.haLeading  : LX := aTargetRect.Left;
         TNeoHintAlignment.haCenter   : LX := aTargetRect.Left + (aTargetRect.Width - LW) / 2.0;
         TNeoHintAlignment.haTrailing : LX := aTargetRect.Right - LW;
         End;
      End;

   TNeoHintPosition.hpLeft:
      Begin
      LX := aTargetRect.Left - LW - FOffset;
      Case FAlignment Of
         TNeoHintAlignment.haLeading  : LY := aTargetRect.Top;
         TNeoHintAlignment.haCenter   : LY := aTargetRect.Top + (aTargetRect.Height - LH) / 2.0;
         TNeoHintAlignment.haTrailing : LY := aTargetRect.Bottom - LH;
         End;
      End;

   TNeoHintPosition.hpRight:
      Begin
      LX := aTargetRect.Right + FOffset;
      Case FAlignment Of
         TNeoHintAlignment.haLeading  : LY := aTargetRect.Top;
         TNeoHintAlignment.haCenter   : LY := aTargetRect.Top + (aTargetRect.Height - LH) / 2.0;
         TNeoHintAlignment.haTrailing : LY := aTargetRect.Bottom - LH;
         End;
      End;
   End;

aFinalRect := TRectF.Create(LX, LY, LX + LW, LY + LH);
End;

procedure TNeoHint.ClampToScreen(var aRect : TRectF; const aScreenRect : TRectF);
Var
   LMargin, LWidth, LHeight : Single;
Begin
LMargin := 8.0;
LWidth  := aRect.Width;
LHeight := aRect.Height;

If aRect.Right > aScreenRect.Right - LMargin Then
   aRect.Left := aScreenRect.Right - LMargin - LWidth;

If aRect.Left < aScreenRect.Left + LMargin Then
   aRect.Left := aScreenRect.Left + LMargin;

If aRect.Bottom > aScreenRect.Bottom - LMargin Then
   aRect.Top := aScreenRect.Bottom - LMargin - LHeight;

If aRect.Top < aScreenRect.Top + LMargin Then
   aRect.Top := aScreenRect.Top + LMargin;

aRect.Right  := aRect.Left + LWidth;
aRect.Bottom := aRect.Top + LHeight;
End;

Function TNeoHint.UpdatePosition : TNeoHint;
Var
   LTargetRect, LFinalRect, LScreenRect : TRectF;
Begin
If (FTargetCtrl = Nil) Or (FHintState = TNeoHintState.hsHidden) Then
   Exit(Self);

LTargetRect    := FTargetCtrl.GetAbsoluteRect;
LScreenRect    := GetSceneRect;
FLastTargetPos := LTargetRect.TopLeft;

CalculatePositionAndBounds(LTargetRect, LFinalRect);
ClampToScreen(LFinalRect, LScreenRect);

SetBounds(LFinalRect);
InvalidateControl;
Result := Self;
End;

Procedure TNeoHint.KillFocus;
Begin
Inherited KillFocus;
If FAutoDismiss And (FHintState = TNeoHintState.hsVisible) Then
   Hide;
End;

Procedure TNeoHint.Paint(Const aCanvas : ISkCanvas);
Var
   LTargetRect : TRectF;
Begin
If (FHintState = TNeoHintState.hsVisible) And FAutoDismiss Then
   Begin
   If (FTargetCtrl = Nil) Or (Not FTargetCtrl.PropVisible) Then
      Begin
      Hide;
      Exit;
      End;
   LTargetRect := FTargetCtrl.GetAbsoluteRect;
   If (Not SameValue(LTargetRect.Left, FLastTargetPos.X, 1.0)) Or
      (Not SameValue(LTargetRect.Top, FLastTargetPos.Y, 1.0)) Then
      Begin
      Hide;
      Exit;
      End;
   End;
Inherited Paint(aCanvas);
End;

function TNeoHint.Show(const aTargetName : string) : TNeoHint;
Var
   LCtrl : TNeoCoreControl;
Begin
FTargetName := aTargetName;
LCtrl := FindTargetByName(aTargetName);
If LCtrl <> nil Then
   Show(LCtrl);
Result := Self;
End;

function TNeoHint.Show(const aTargetControl : TNeoCoreControl) : TNeoHint;
Var
   LForm : TNeoCustomForm;
Begin
If aTargetControl = nil Then
   Exit(Self);

FTargetCtrl := aTargetControl;
FHintState  := TNeoHintState.hsVisible;
PropVisible := True;

{ Garante que o hint está na árvore da cena (senão não pinta). }
If PropParent = nil Then
   Begin
   If (TNeoCoreControl.AppScene <> nil) And
      (TNeoCoreControl.AppScene.GetObject Is TNeoCustomForm) Then
      Begin
      LForm := TNeoCustomForm(TNeoCoreControl.AppScene.GetObject);
      LForm.AddChild(Self);
      End;
   End;

ApplyCurrentState;
UpdatePosition;
If FAutoDismiss Then
   TouchManager.SetFocus(Self);
Result := Self;
End;

function TNeoHint.Hide : TNeoHint;
Begin
FHintState  := TNeoHintState.hsHidden;
PropVisible := False;
If TouchManager.FocusedControl = Self Then
   TouchManager.SetFocus(Nil);
ApplyCurrentState;
InvalidateControl;
Result := Self;
End;

function TNeoHint.Toggle : TNeoHint;
Begin
If FHintState = TNeoHintState.hsVisible Then
   Hide
Else if FTargetCtrl <> nil Then
   Show(FTargetCtrl)
Else if not FTargetName.IsEmpty Then
   Show(FTargetName);
Result := Self;
End;

procedure TNeoHint.DrawArrow(const aCanvas : ISkCanvas; const aRect : TRectF; const aTargetRect : TRectF);
Var
   LBuilder : ISkPathBuilder;
   LPath    : ISkPath;
   LCenterX, LCenterY, LHalf : Single;
   LTargetCenterLocal       : TPointF;
Begin
If not FShowArrow Then
   Exit;

LTargetCenterLocal := AbsoluteToLocal(
   PointF(aTargetRect.Left + aTargetRect.Width / 2.0,
          aTargetRect.Top + aTargetRect.Height / 2.0));

FPaint.Reset;
FPaint.Style := TSkPaintStyle.Fill;
FPaint.AntiAlias := True;
FPaint.Color := ThemedFill;

LHalf := FArrowSize / 2.0;

Case FPosition Of
   TNeoHintPosition.hpBottom:
      Begin
      LCenterX := Max(aRect.Left + LHalf + 4.0, Min(aRect.Right - LHalf - 4.0, LTargetCenterLocal.X));
      LBuilder := FArrowBuilder;
      LBuilder.MoveTo(LCenterX - LHalf, aRect.Top);
      LBuilder.LineTo(LCenterX, aRect.Top - FArrowSize);
      LBuilder.LineTo(LCenterX + LHalf, aRect.Top);
      LBuilder.Close;
      LPath := LBuilder.Detach;
      aCanvas.DrawPath(LPath, FPaint);
      End;

   TNeoHintPosition.hpTop:
      Begin
      LCenterX := Max(aRect.Left + LHalf + 4.0, Min(aRect.Right - LHalf - 4.0, LTargetCenterLocal.X));
      LBuilder := FArrowBuilder;
      LBuilder.MoveTo(LCenterX - LHalf, aRect.Bottom);
      LBuilder.LineTo(LCenterX, aRect.Bottom + FArrowSize);
      LBuilder.LineTo(LCenterX + LHalf, aRect.Bottom);
      LBuilder.Close;
      LPath := LBuilder.Detach;
      aCanvas.DrawPath(LPath, FPaint);
      End;

   TNeoHintPosition.hpRight:
      Begin
      LCenterY := Max(aRect.Top + LHalf + 4.0, Min(aRect.Bottom - LHalf - 4.0, LTargetCenterLocal.Y));
      LBuilder := FArrowBuilder;
      LBuilder.MoveTo(aRect.Left, LCenterY - LHalf);
      LBuilder.LineTo(aRect.Left - FArrowSize, LCenterY);
      LBuilder.LineTo(aRect.Left, LCenterY + LHalf);
      LBuilder.Close;
      LPath := LBuilder.Detach;
      aCanvas.DrawPath(LPath, FPaint);
      End;

   TNeoHintPosition.hpLeft:
      Begin
      LCenterY := Max(aRect.Top + LHalf + 4.0, Min(aRect.Bottom - LHalf - 4.0, LTargetCenterLocal.Y));
      LBuilder := FArrowBuilder;
      LBuilder.MoveTo(aRect.Right, LCenterY - LHalf);
      LBuilder.LineTo(aRect.Right + FArrowSize, LCenterY);
      LBuilder.LineTo(aRect.Right, LCenterY + LHalf);
      LBuilder.Close;
      LPath := LBuilder.Detach;
      aCanvas.DrawPath(LPath, FPaint);
      End;
   End;
End;

procedure TNeoHint.PaintForeground(const aCanvas : ISkCanvas);
Var
   LRect, LTargetRect : TRectF;
Begin
inherited PaintForeground(aCanvas);

If (FHintState = TNeoHintState.hsVisible) and (FTargetCtrl <> nil) Then
   Begin
   LRect       := GetLocalRect;
   LTargetRect := FTargetCtrl.GetAbsoluteRect;
   DrawArrow(aCanvas, LRect, LTargetRect);
   End;
End;

end.
