Unit NeoUI.PanNavigation;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.BaseFrame,
   NeoUI.CoreControl;

Type
   TNeoPanNavigation = Class(TNeoCoreControl, INeoScrollable)
   Private
      FFrameCenter : INeoFrame;
      FFrameUp     : INeoFrame;
      FFrameDown   : INeoFrame;
      FFrameLeft   : INeoFrame;
      FFrameRight  : INeoFrame;
      FOffsetX     : Single;
      FOffsetY     : Single;
      Procedure ApplyOffsets;
   Protected
      Procedure ScrollTo      (const aDeltaX, aDeltaY : Single);
      Function  GetContentRect : TRectF;
   Public
      Constructor Create; Override;
      Procedure SetFrames(aCenter, aUp, aDown, aLeft, aRight : INeoFrame);
   End;

Implementation

{ TNeoPanNavigation }

Constructor TNeoPanNavigation.Create;
Begin
Inherited Create;
FClipChildren := True;
FOffsetX := 0;
FOffsetY := 0;
End;

Procedure TNeoPanNavigation.SetFrames(aCenter, aUp, aDown, aLeft, aRight : INeoFrame);
Begin
FFrameCenter := aCenter;
FFrameUp     := aUp;
FFrameDown   := aDown;
FFrameLeft   := aLeft;
FFrameRight  := aRight;

If Assigned(FFrameCenter) Then FFrameCenter.Parent := Self;
If Assigned(FFrameUp)     Then FFrameUp.Parent     := Self;
If Assigned(FFrameDown)   Then FFrameDown.Parent   := Self;
If Assigned(FFrameLeft)   Then FFrameLeft.Parent   := Self;
If Assigned(FFrameRight)  Then FFrameRight.Parent  := Self;

ApplyOffsets;
End;

Procedure TNeoPanNavigation.ApplyOffsets;
Var
   LWidth  : Single;
   LHeight : Single;
Begin
LWidth  := Width;
LHeight := Height;

If Assigned(FFrameCenter) Then
   Begin
   FFrameCenter.SetBounds(FOffsetX, FOffsetY, LWidth, LHeight);
   FFrameCenter.Visible := True;
   End;

If Assigned(FFrameLeft) Then
   Begin
   FFrameLeft.SetBounds(FOffsetX - LWidth, FOffsetY, LWidth, LHeight);
   FFrameLeft.Visible := (FOffsetX > 0);
   End;

If Assigned(FFrameRight) Then
   Begin
   FFrameRight.SetBounds(FOffsetX + LWidth, FOffsetY, LWidth, LHeight);
   FFrameRight.Visible := (FOffsetX < 0);
   End;

If Assigned(FFrameUp) Then
   Begin
   FFrameUp.SetBounds(FOffsetX, FOffsetY - LHeight, LWidth, LHeight);
   FFrameUp.Visible := (FOffsetY > 0);
   End;

If Assigned(FFrameDown) Then
   Begin
   FFrameDown.SetBounds(FOffsetX, FOffsetY + LHeight, LWidth, LHeight);
   FFrameDown.Visible := (FOffsetY < 0);
   End;
End;

Procedure TNeoPanNavigation.ScrollTo(const aDeltaX, aDeltaY : Single);
Begin
FOffsetX := FOffsetX + aDeltaX;
FOffsetY := FOffsetY + aDeltaY;

If (FOffsetX > 0) And Not Assigned(FFrameLeft)  Then FOffsetX := 0;
If (FOffsetX < 0) And Not Assigned(FFrameRight) Then FOffsetX := 0;
If (FOffsetY > 0) And Not Assigned(FFrameUp)    Then FOffsetY := 0;
If (FOffsetY < 0) And Not Assigned(FFrameDown)  Then FOffsetY := 0;

ApplyOffsets;
End;

Function TNeoPanNavigation.GetContentRect : TRectF;
Begin
Result := RectF(0, 0, Width, Height);
End;

End.
