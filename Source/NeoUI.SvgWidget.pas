unit NeoUI.SvgWidget;

interface

uses
   System.SysUtils,
   System.Classes,
   System.UITypes,
   System.Types,
   System.Skia,
   System.Math,
   FMX.Skia,
   NeoUI.WidgetBase,
   NeoUI.Interfaces,
   NeoUI.SvgDom;

Type
   TNeoSvgWidget = Class;

   INeoDSLSvgWidget = interface
      ['{C0E1002A-5A10-4E21-9B01-00000000002A}']
      Function Loop(Const aValue : Boolean) : TNeoSvgWidget;
      Function AutoPlay(Const aValue : Boolean) : TNeoSvgWidget;
   End;

   TNeoSvgWidget = Class(TNeoClickableWidget, INeoDSLSvgWidget)
      Private
         FDom               : TNeoSvgDom;
         FAutoPlay          : Boolean;
         FOnAnimationEnd    : TProc;
         FOnAnimationEndLoop: TProc<Integer>;
         FAnimationLoop     : Integer;
         FPlayRequested     : Boolean;
         Procedure SetPropAutoPlay(Const aValue : Boolean);
         Procedure DomChanged     (aSender : TObject);
         Procedure AnimationEnded (aSender : TObject);
      Protected
         { TNeoCoreControl }
         Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
         Procedure RenderViewChanged(const aInView : Boolean); Override;
      Public
         Constructor Create; Override;
         Destructor  Destroy; Override;

         Function LoadFromFile  (Const aFileName : String)  : TNeoSvgWidget;
         Function LoadFromString(Const aXml      : String)  : TNeoSvgWidget;
         Function LoadFromStream(Const aStream   : TStream) : TNeoSvgWidget;

         Function Play : TNeoSvgWidget;
         Function Stop : TNeoSvgWidget;
         Function Loop(Const aValue : Boolean) : TNeoSvgWidget;
         Function OnAnimationEnd(aProc : TProc) : TNeoSvgWidget; Overload;
         Function OnAnimationEnd(aProc : TProc<Integer>) : TNeoSvgWidget; Overload;

         Function AutoPlay(Const aValue : Boolean) : TNeoSvgWidget;

         Property PropDom      : TNeoSvgDom Read FDom;
      End;

implementation

{ TNeoSvgWidget }

Constructor TNeoSvgWidget.Create;
Begin
Inherited Create;
FDom            := TNeoSvgDom.Create;
FDom.OnChanged  := DomChanged;
FDom.OnCycleEnd := AnimationEnded;
FAutoPlay       := True;
FAnimationLoop  := 0;
End;

Destructor TNeoSvgWidget.Destroy;
Begin
FDom.OnCycleEnd := Nil;
FDom.OnChanged  := Nil;
FDom.Free;
Inherited Destroy;
End;

Procedure TNeoSvgWidget.DomChanged(aSender : TObject);
Begin
InvalidateControl;
End;

Procedure TNeoSvgWidget.AnimationEnded(aSender : TObject);
Var
   LLoop : Integer;
Begin
LLoop := FAnimationLoop;
Inc(FAnimationLoop);
If Assigned(FOnAnimationEnd) Then FOnAnimationEnd();
If Assigned(FOnAnimationEndLoop) Then FOnAnimationEndLoop(LLoop);
End;

Procedure TNeoSvgWidget.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LRect      : TRectF;
   LViewBox   : TRectF;
   LSvgSize   : TSizeF;
   LScale     : Single;
   LTranslate : TPointF;
Begin
If FDom.Dom = Nil Then Exit;

LRect := RectF(0, 0, PropWidth, PropHeight);
If LRect.IsEmpty Then Exit;

LSvgSize := FDom.Dom.Root.GetIntrinsicSize(TSizeF.Create(0, 0));
If (LSvgSize.Width > 0) And (LSvgSize.Height > 0) Then
   Begin
   LScale := Min(LRect.Width / LSvgSize.Width, LRect.Height / LSvgSize.Height);
   LTranslate.X := (LRect.Width  - (LSvgSize.Width  * LScale)) / 2;
   LTranslate.Y := (LRect.Height - (LSvgSize.Height * LScale)) / 2;
   End
Else If FDom.Dom.Root.TryGetViewBox(LViewBox) And (LViewBox.Width > 0) And (LViewBox.Height > 0) Then
   Begin
   LSvgSize := LViewBox.Size;
   FDom.Dom.SetContainerSize(LSvgSize);
   LScale := Min(LRect.Width / LSvgSize.Width, LRect.Height / LSvgSize.Height);
   LTranslate.X := (LRect.Width  - (LSvgSize.Width  * LScale)) / 2;
   LTranslate.Y := (LRect.Height - (LSvgSize.Height * LScale)) / 2;
   End
Else
   Begin
   FDom.Dom.SetContainerSize(LRect.Size);
   LScale := 1;
   LTranslate := PointF(0, 0);
   End;

aCanvas.Save;
Try
   aCanvas.Translate(LTranslate.X, LTranslate.Y);
   aCanvas.Scale(LScale, LScale);
   FDom.Render(aCanvas);
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoSvgWidget.LoadFromFile(Const aFileName : String) : TNeoSvgWidget;
Begin
FAnimationLoop := 0;
FDom.LoadFromFile(aFileName);
If FAutoPlay Then Play;
InvalidateControl;
Result := Self;
End;

Function TNeoSvgWidget.LoadFromString(Const aXml : String) : TNeoSvgWidget;
Begin
FAnimationLoop := 0;
FDom.LoadFromString(aXml);
If FAutoPlay Then Play;
InvalidateControl;
Result := Self;
End;

Function TNeoSvgWidget.LoadFromStream(Const aStream : TStream) : TNeoSvgWidget;
Begin
FAnimationLoop := 0;
FDom.LoadFromStream(aStream);
If FAutoPlay Then Play;
InvalidateControl;
Result := Self;
End;

Function TNeoSvgWidget.Play : TNeoSvgWidget;
Begin
FPlayRequested := True;
If Not FInRenderView Then
   Begin
   Result := Self;
   Exit;
   End;
If Not FDom.IsAnimating Then FAnimationLoop := 0;
FDom.StartAnimation;
Result := Self;
End;

Function TNeoSvgWidget.Stop : TNeoSvgWidget;
Begin
FPlayRequested := False;
FDom.StopAnimation;
Result := Self;
End;

Procedure TNeoSvgWidget.RenderViewChanged(const aInView : Boolean);
Begin
Inherited;
If aInView Then
   Begin
   If FPlayRequested Then FDom.StartAnimation;
   End
Else If FPlayRequested Then
   FDom.StopAnimation;
End;

Function TNeoSvgWidget.Loop(Const aValue : Boolean) : TNeoSvgWidget;
Begin
FDom.SetLoop(aValue);
Result := Self;
End;

Function TNeoSvgWidget.OnAnimationEnd(aProc : TProc) : TNeoSvgWidget;
Begin
FOnAnimationEnd := aProc;
Result          := Self;
End;

Function TNeoSvgWidget.OnAnimationEnd(aProc : TProc<Integer>) : TNeoSvgWidget;
Begin
FOnAnimationEndLoop := aProc;
Result              := Self;
End;

Function TNeoSvgWidget.AutoPlay(Const aValue : Boolean) : TNeoSvgWidget;
Begin
FAutoPlay := aValue;
Result    := Self;
End;

Procedure TNeoSvgWidget.SetPropAutoPlay(Const aValue : Boolean);
Begin
FAutoPlay := aValue;
End;

end.
