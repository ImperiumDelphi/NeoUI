Unit NeoUI.OverlayFrame;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.BaseFrame,
   NeoUI.CoreControl;

Type
   TNeoOverlayAlignSurface = (Top, Bottom, Left, Right);

   TNeoOverlayFrame = Class(TNeoBaseFrame, INeoScrollable)
   Private
      FAlignSurface : TNeoOverlayAlignSurface;
      FMinSize      : Single;
      FMaxSize      : Single;
      FCurrentSize  : Single;
      Procedure SetAlignSurface(const aValue : TNeoOverlayAlignSurface);
      Procedure SetMinSize     (const aValue : Single);
      Procedure SetMaxSize     (const aValue : Single);
   Protected
      Procedure ScrollTo      (const aDeltaX, aDeltaY : Single);
      Function  GetContentRect : TRectF;
   Public
      Constructor Create; Override;
      Procedure ApplySize;
   Published
      Property AlignSurface : TNeoOverlayAlignSurface Read FAlignSurface Write SetAlignSurface;
      Property MinSize      : Single                 Read FMinSize      Write SetMinSize;
      Property MaxSize      : Single                 Read FMaxSize      Write SetMaxSize;
   End;

Implementation

{ TNeoOverlayFrame }

Constructor TNeoOverlayFrame.Create;
Begin
Inherited Create;
FAlignSurface := TNeoOverlayAlignSurface.Bottom;
FMinSize      := 100;
FMaxSize      := 500;
FCurrentSize  := 100;
End;

Procedure TNeoOverlayFrame.SetAlignSurface(const aValue : TNeoOverlayAlignSurface);
Begin
If FAlignSurface <> aValue Then
   Begin
   FAlignSurface := aValue;
   ApplySize;
   End;
End;

Procedure TNeoOverlayFrame.SetMinSize(const aValue : Single);
Begin
If FMinSize <> aValue Then
   Begin
   FMinSize := aValue;
   If FCurrentSize < FMinSize Then FCurrentSize := FMinSize;
   ApplySize;
   End;
End;

Procedure TNeoOverlayFrame.SetMaxSize(const aValue : Single);
Begin
If FMaxSize <> aValue Then
   Begin
   FMaxSize := aValue;
   If FCurrentSize > FMaxSize Then FCurrentSize := FMaxSize;
   ApplySize;
   End;
End;

Procedure TNeoOverlayFrame.ApplySize;
Begin
Case FAlignSurface Of
   TNeoOverlayAlignSurface.Top, TNeoOverlayAlignSurface.Bottom:
      Height := FCurrentSize;
   TNeoOverlayAlignSurface.Left, TNeoOverlayAlignSurface.Right:
      Width := FCurrentSize;
   End;
End;

Procedure TNeoOverlayFrame.ScrollTo(const aDeltaX, aDeltaY : Single);
Var
   LDelta : Single;
Begin
LDelta := 0;
Case FAlignSurface Of
   TNeoOverlayAlignSurface.Bottom : LDelta := -aDeltaY;
   TNeoOverlayAlignSurface.Top    : LDelta := aDeltaY;
   TNeoOverlayAlignSurface.Left   : LDelta := aDeltaX;
   TNeoOverlayAlignSurface.Right  : LDelta := -aDeltaX;
   End;
FCurrentSize := FCurrentSize + LDelta;
If FCurrentSize < FMinSize Then FCurrentSize := FMinSize;
If FCurrentSize > FMaxSize Then FCurrentSize := FMaxSize;
ApplySize;
End;

Function TNeoOverlayFrame.GetContentRect : TRectF;
Begin
Result := RectF(0, 0, Width, Height);
End;

End.
