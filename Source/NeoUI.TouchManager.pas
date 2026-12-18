Unit NeoUI.TouchManager;

Interface

Uses
   System.Classes,
   System.SysUtils,
   System.SyncObjs,
   System.Generics.Collections,
   System.Types,
   System.UITypes,
   System.Math,
   {$IFDEF ANDROID}
   Androidapi.JNIBridge,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.JavaTypes,
   Androidapi.Helpers,
   {$ENDIF}
   FMX.Platform,
   FMX.Types,
   FMX.Controls,
   FMX.Forms,
   NeoUI.Interfaces,
   NeoUI.CoreControl;

Type
   TNeoTouchState = Record
      ID           : Integer;
      DownPos      : TPointF;
      LastPos      : TPointF;
      ThresholdMet : Boolean;
      IsActive     : Boolean;
      End;

   TNeoNativeTarget = Record
      View      : IInterface; // Usamos IInterface para manter agn�stico � plataforma na Interface
      Control   : TNeoCoreControl;
      Lifecycle : INeoNativeLifecycle;
      End;

   TNeoTouchManager = Class
   Private
      FLock           : TCriticalSection;
      FSubscribers    : TList<INeoTouch>;
      FKeyBoardSubs   : TList<INeoKeyBoard>;
      FActiveTouches  : TDictionary<Integer, TNeoTouchState>;
      FLastControl    : TNeoCoreControl;
      FCapturedControl : TNeoCoreControl;
      FFocusedControl : TNeoCoreControl;
      FLastMousePos   : TPointF;
      FLastIsDown     : Boolean;
      FNativeTargets  : TList<TNeoNativeTarget>;
      FAllowNativePassthrough : Boolean;
      FNativeEditTouchOwner   : TNeoCoreControl;
      FSuppressNativeEditFocusLoss : Boolean;
      Function  GetNativeTouchRect(const aControl : TNeoCoreControl) : TRectF;
      Function  NativeTargetInRender(const aControl : TNeoCoreControl) : Boolean;
      Function  FindActiveNativeEditAt(const aPos : TPointF) : TNeoCoreControl;
      Function  ResolveNativeEditTouchOwner(const aPos : TPointF) : TNeoCoreControl;
      {$IFDEF ANDROID}
      Function  TransformMotionEventForView(const aEvent : JMotionEvent; const aSourceView, aTargetView : JView) : JMotionEvent;
      Function  TryDispatchNativeEditorTouch(const aSourceView : JView; const aPos : TPointF; const aEvent : Pointer) : Boolean;
      {$ENDIF}
      Class Var FInstance : TNeoTouchManager;
      Constructor Create;
      Function  GetTouchState(aID : Integer) : TNeoTouchState;
      Procedure UpdateTouchState(aID : Integer; Const aState : TNeoTouchState);
   Public
      Destructor Destroy; Override;
      Class Function GetInstance: TNeoTouchManager;
      Class Procedure FreeInstance; Reintroduce;
      Function  GetGlobalMousePos : TPointF;
      Function  IsLButtonDown     : Boolean;
      Function  GetFocusedControl : TNeoCoreControl;
      {$IFDEF ANDROID}
      Function  HandleAndroidMotionEvent(const aView: JView; const aEvent: JMotionEvent; const aScale, aStatusBarHeight: Single): Boolean;
      {$ENDIF}
      Function  ShouldHijackNativeTouch(const aPos: TPointF): Boolean;
      Procedure ClearFocus;
      Procedure ClearNativeEditorTouchCapture;
      Function  IsCapturingNativeEditorTouch : Boolean;
      Function  IsSuppressingNativeEditFocusLoss : Boolean;
      Function  DispatchNativeTouch    (Const aNativeEvent : Pointer; Const aPos : TPointF; Const aSourceView : Pointer = Nil) : Boolean;
      Procedure Subscribe              (Const aControl : INeoTouch);
      Procedure Unsubscribe            (Const aControl : INeoTouch);
      Procedure SubscribeKeyboard      (Const aControl : INeoKeyBoard);
      Procedure UnsubscribeKeyboard    (Const aControl : INeoKeyBoard);
      Procedure ProcessTouches         (Const aTouches : TTouches; Const aAction : TTouchAction);
      Procedure ClearHover;
      Procedure ForgetControl          (Const aControl : TNeoCoreControl);
      Procedure SetTouchCapture        (Const aControl : TNeoCoreControl);
      Procedure ReleaseTouchCapture    (Const aControl : TNeoCoreControl);
      Procedure ProcessKeyDown         (var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
      Procedure ProcessKeyUp           (var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
      Function  GetControlUnder        (aPosition : TPointF) : TNeoCoreControl;
      Procedure SetFocusedControl      (Const aValue : TNeoCoreControl);
      Procedure SetFocus               (Const aControl : TNeoCoreControl);
      Procedure RegisterNativeTarget   (Const aView : IInterface; Const aControl : TNeoCoreControl; Const aLifecycle : INeoNativeLifecycle = Nil);
      Procedure UnregisterNativeTarget (Const aView : IInterface);
      Procedure BroadcastAppEvent      (Const aEvent : TApplicationEvent);
      Property  FocusedControl          : TNeoCoreControl Read GetFocusedControl Write SetFocusedControl;
   End;

Function TouchManager : TNeoTouchManager;

Implementation

Uses
   System.Generics.Defaults,
   NeoUI.ColorPopup,
   NeoUI.WidgetBase;

Function TouchManager : TNeoTouchManager;
Begin
Result := TNeoTouchManager.GetInstance;
End;

{ TNeoTouchManager }

Constructor TNeoTouchManager.Create;
Begin
Inherited Create;
FLock            := TCriticalSection.Create;
FLastControl     := Nil;
FCapturedControl := Nil;
FSubscribers   := TList<INeoTouch>.Create;
FKeyBoardSubs  := TList<INeoKeyBoard>.Create;
FActiveTouches := TDictionary<Integer, TNeoTouchState>.Create;
FNativeTargets := TList<TNeoNativeTarget>.Create;
FAllowNativePassthrough := True;
FNativeEditTouchOwner   := Nil;
End;

Destructor TNeoTouchManager.Destroy;
Begin
FActiveTouches.Free;
FKeyBoardSubs.Free;
FSubscribers.Free;
FNativeTargets.Free;
FreeAndNil(FLock);
Inherited Destroy;
End;

Class Function TNeoTouchManager.GetInstance: TNeoTouchManager;
Begin
If FInstance = Nil Then FInstance := TNeoTouchManager.Create;
Result := FInstance;
End;

Class Procedure TNeoTouchManager.FreeInstance;
Begin
If FInstance <> Nil Then FreeAndNil(FInstance);
End;

Procedure TNeoTouchManager.Subscribe(Const aControl: INeoTouch);
Begin
If aControl = Nil Then Exit;
FLock.Enter;
Try
   If Not FSubscribers.Contains(aControl) Then
      FSubscribers.Add(aControl);
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoTouchManager.Unsubscribe(Const aControl: INeoTouch);
Begin
If aControl = Nil Then Exit;
FLock.Enter;
Try
   ForgetControl(TNeoCoreControl(aControl As TObject));
   FSubscribers.Remove(aControl);
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoTouchManager.ForgetControl(Const aControl : TNeoCoreControl);
Begin
If aControl = Nil Then Exit;
If FLastControl = aControl Then FLastControl := Nil;
If FCapturedControl = aControl Then FCapturedControl := Nil;
If FFocusedControl = aControl Then FFocusedControl := Nil;
If FNativeEditTouchOwner = aControl Then FNativeEditTouchOwner := Nil;
End;

Procedure TNeoTouchManager.SubscribeKeyboard(Const aControl: INeoKeyBoard);
Begin
If aControl = Nil Then Exit;
FLock.Enter;
Try
   If Not FKeyBoardSubs.Contains(aControl) Then
      FKeyBoardSubs.Add(aControl);
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoTouchManager.UnsubscribeKeyboard(Const aControl: INeoKeyBoard);
Begin
If aControl = Nil Then Exit;
FLock.Enter;
Try
   FKeyBoardSubs.Remove(aControl);
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoTouchManager.ProcessKeyDown(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
Var
   I     : Integer;
   LSubs : TArray<INeoKeyBoard>;
   {$IFDEF MSWINDOWS}
   LCtrl   : TNeoCoreControl;
   LWidget : TNeoFocusedWidget;
   {$ENDIF}
Begin
{$IFDEF MSWINDOWS}
If Key = vkTab Then
   Begin
   LWidget := Nil;
   LCtrl   := FFocusedControl;
   While LCtrl <> Nil Do
      Begin
      If LCtrl Is TNeoFocusedWidget Then
         Begin
         LWidget := TNeoFocusedWidget(LCtrl);
         Break;
         End;
      If (LCtrl.PropParent <> Nil) And (LCtrl.PropParent Is TNeoCoreControl) Then
         LCtrl := TNeoCoreControl(LCtrl.PropParent)
      Else
         LCtrl := Nil;
      End;
   If LWidget <> Nil Then
      Begin
      If ssShift In Shift Then
         LWidget.FocusPrior
      Else
         LWidget.FocusNext;
      Key     := 0;
      KeyChar := #0;
      Exit;
      End;
   End;
{$ENDIF}
FLock.Enter;
Try
   LSubs := FKeyBoardSubs.ToArray;
Finally
   FLock.Leave;
   End;
For I := High(LSubs) Downto 0 Do
   If LSubs[I] <> Nil Then
      LSubs[I].KeyDown(Key, KeyChar, Shift);
End;

Procedure TNeoTouchManager.ProcessKeyUp(var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
Var
   I     : Integer;
   LSubs : TArray<INeoKeyBoard>;
Begin
FLock.Enter;
Try
   LSubs := FKeyBoardSubs.ToArray;
Finally
   FLock.Leave;
   End;
For I := High(LSubs) Downto 0 Do
   If LSubs[I] <> Nil Then
      LSubs[I].KeyUp(Key, KeyChar, Shift);
End;

Function ScrollBarClaim(Const AControl : TNeoCoreControl; Const APos : TPointF) : TNeoCoreControl;
Var
   LNode  : TObject;
   LClaim : INeoScrollBarOverlay;
Begin
Result := AControl;
LNode  := AControl;
While LNode Is TNeoCoreControl Do
   Begin
   If Supports(LNode, INeoScrollBarOverlay, LClaim) And LClaim.OverlayClaims(APos) Then
      Exit(TNeoCoreControl(LNode));
   LNode := TNeoCoreControl(LNode).Parent;
   End;
End;

Function TNeoTouchManager.GetControlUnder(aPosition : TPointF) : TNeoCoreControl;

   Function InsideClipAncestors(aControl : TNeoCoreControl) : Boolean;
   Var
      LNode : TObject;
   Begin
   Result := True;
   LNode  := aControl.Parent;
   While LNode Is TNeoCoreControl Do
      Begin
      If TNeoCoreControl(LNode).PropClipChildren Then
         If Not TNeoCoreControl(LNode).AbsoluteRect.Contains(aPosition) Then
            Exit(False);
      LNode := TNeoCoreControl(LNode).Parent;
      End;
   End;

Var
   i        : Integer;
   S        : Integer;
   LC       : TNeoCoreControl;
   LRender  : TNeoCoreRender;
   LTouched : INeoTouch;
Begin
Result := Nil;
S      := -1;
LRender := TNeoCoreControl.ActiveRender;
If LRender = Nil Then Exit;

TNeoCoreControl.PrepareHitTestOcclusion;

{ Mesma lista e ordem Z do passo de oclusão — ignora subscribers órfãos fora da árvore }
For i := LRender.Controls.Count - 1 DownTo 0 Do
   Begin
   LC := LRender.Controls[i];
   If Not Supports(LC, INeoTouch, LTouched) Then Continue;
   If LC.IsVisible And LC.PropHitTest And LC.CanTouchTest Then
      If LC.AbsoluteRect.Contains(aPosition) And InsideClipAncestors(LC) Then
         Begin
         If LC.RenderSequence > S Then
            Begin
            Result := LC;
            S      := LC.RenderSequence;
            End;
         End;
   End;
If Result <> Nil Then
   Result := ScrollBarClaim(Result, aPosition);
End;

Function TNeoTouchManager.GetTouchState(aID: Integer): TNeoTouchState;
Begin
If Not FActiveTouches.TryGetValue(aID, Result) Then
   Begin
   Result.ID           := aID;
   Result.IsActive     := False;
   Result.ThresholdMet := False;
   End;
End;

Procedure TNeoTouchManager.UpdateTouchState(aID: Integer; Const aState: TNeoTouchState);
Begin
FActiveTouches.AddOrSetValue(aID, aState);
End;

Procedure TNeoTouchManager.SetTouchCapture(Const aControl : TNeoCoreControl);
Begin
FCapturedControl := aControl;
End;

Procedure TNeoTouchManager.ReleaseTouchCapture(Const aControl : TNeoCoreControl);
Begin
If FCapturedControl = aControl Then
   FCapturedControl := Nil;
End;

Function ScrollHostOf(aControl : TNeoCoreControl; Const aDx, aDy : Single) : TNeoCoreControl;
Var
   LNode  : TObject;
   LTouch : INeoTouch;
   LAxis  : INeoTouchAxis;
Begin
Result := Nil;
If aControl = Nil Then Exit;
LNode := aControl.Parent;
While LNode Is TNeoCoreControl Do
   Begin
   If Supports(LNode, INeoTouch, LTouch) And
      (LTouch.TouchControl In [TNeoTouchControl.tcScroll, TNeoTouchControl.tcScrollZoom]) Then
      Begin
      If (Not Supports(LNode, INeoTouchAxis, LAxis)) Or LAxis.CanHandleDrag(aDx, aDy) Then
         Exit(TNeoCoreControl(LNode));
      End;
   LNode := TNeoCoreControl(LNode).Parent;
   End;
End;

Procedure TNeoTouchManager.ClearHover;
Var
   LPos   : TPointF;
   LTouch : INeoTouch;
Begin
If FLastControl = Nil Then Exit;
If Supports(FLastControl, INeoTouch, LTouch) Then
   Begin
   LPos := FLastControl.AbsoluteToLocal(FLastMousePos);
   LTouch.MouseEvent(TNeoTouchType.ttLeave, LPos.X, LPos.Y);
   End;
FLastControl := Nil;
End;

Procedure TNeoTouchManager.ProcessTouches(Const aTouches : TTouches; Const aAction : TTouchAction);
Var
   LHitControl   : TNeoCoreControl;
   LControl      : TNeoCoreControl;
   LSecond       : TNeoCoreControl;
   LScroll       : TNeoCoreControl;
   LDown         : TPointF;
   LNow          : TPointF;
   LDx           : Single;
   LDy           : Single;
   LType         : TNeoTouchControl;
   LC            : INeoTouch;
   LAxis         : INeoTouchAxis;
   LState        : TNeoTouchState;
   LPos          : TPointF;
   LmidPos       : TPointF;
   LDist         : Single;
   LNewFocusable : INeoFocusable;
   LEditSupport  : INeoEditSupport;
   LNextIsEdit   : Boolean;
   LChangeFocus  : Boolean;
Begin
If Length(aTouches) = 0 Then Exit;
{$IFDEF ANDROID}
If FindActiveNativeEditAt(aTouches[0].Location) <> Nil Then
   Exit;
{$ENDIF}
FLastMousePos := aTouches[0].Location;
If aAction = TTouchAction.Down Then FLastIsDown := True;
If aAction In [TTouchAction.Up, TTouchAction.Cancel] Then FLastIsDown := False;
LHitControl := GetControlUnder(aTouches[0].Location);
If FCapturedControl <> Nil Then
   LControl := FCapturedControl
Else
   LControl := LHitControl;
// Enter/leave s� quando n�o h� capture (evita TNeoTouchType.ttLeave no meio do arraste)
If FCapturedControl = Nil Then
   Begin
   If (FLastControl <> Nil) And FLastControl.IsDestroying Then
      FLastControl := Nil;
   If FLastControl <> LHitControl Then
      Begin
      If FLastControl <> Nil Then
         Begin
         LPos := FLastControl.AbsoluteToLocal(aTouches[0].Location);
         (FLastControl As INeoTouch).MouseEvent(TNeoTouchType.ttLeave, LPos.X, LPos.Y);
         End;
      If LHitControl <> Nil Then
         Begin
         LPos := LHitControl.AbsoluteToLocal(aTouches[0].Location);
         (LHitControl As INeoTouch).MouseEvent(TNeoTouchType.ttEnter, LPos.X, LPos.Y);
         End;
      FLastControl := LHitControl;
      End;
   End;
If aAction = TTouchAction.Down Then
   TNeoColorPopup.DismissIfOutside(LHitControl);
If LControl = Nil Then Exit;
LSecond := LControl;
If Length(aTouches) > 1 Then
   LSecond := GetControlUnder(aTouches[1].Location);
If LControl <> LSecond Then Exit;      // Abandona se os toques forem em controles diferentes
LC     := LControl As INeoTouch;
LType  := LC.TouchControl;
LState := GetTouchState(aTouches[0].ID);
LPos   := LControl.AbsoluteToLocal(aTouches[0].Location);

// L�gica de Zoom Multi-Touch
If (LType In [TNeoTouchControl.tcZoom, TNeoTouchControl.tcScrollZoom]) And (Length(aTouches) = 2) Then
   Begin
   If aAction = TTouchAction.Move Then
      Begin
      { Calcula Ponto M�dio e Dist�ncia }
      LMidPos := PointF((aTouches[0].Location.X + aTouches[1].Location.X) / 2,
                        (aTouches[0].Location.Y + aTouches[1].Location.Y) / 2);
      LPos    := LControl.AbsoluteToLocal(LMidPos);
      LDist   := aTouches[0].Location.Distance(aTouches[1].Location);
      { Atualizamos a dist�ncia global ANTES de disparar os eventos para que o Receptor leia o valor correto }
      FLastMousePos.X := LDist;
      If Not LState.ThresholdMet Then
         Begin
         LState.ThresholdMet := True;
         LC.MouseEvent(TNeoTouchType.ttStartZoom, LPos.X, LPos.Y);
         End;
      LC.MouseEvent(TNeoTouchType.ttZoom, LPos.X, LPos.Y);
      End
   Else If aAction = TTouchAction.Up Then
      Begin
      If LState.ThresholdMet Then
         Begin
         LState.ThresholdMet := False;
         LC.MouseEvent(TNeoTouchType.ttEndZoom, aTouches[0].Location.X, aTouches[0].Location.Y);
         End;
      End;
   UpdateTouchState(aTouches[0].ID, LState);
   If LType = TNeoTouchControl.tcZoom Then Exit;
   End;

// Toque Simples ou Arraste
If Length(aTouches) = 1 Then
   Begin
   Case aAction Of
      TTouchAction.Down:
         Begin
         LState.ID           := aTouches[0].ID;
         LState.DownPos      := aTouches[0].Location;
         LState.LastPos      := LState.DownPos;
         LState.ThresholdMet := False;
         LState.IsActive     := True;
         { Mantém Move/Up no mesmo controle do Down (Tree interno vs List pai). }
         FCapturedControl := LControl;
         LC.MouseEvent(TNeoTouchType.ttDown, LPos.X, LPos.Y);
         End;
      TTouchAction.Move:
         Begin
         If Not LState.IsActive Then Exit;
         LDist := LState.DownPos.Distance(aTouches[0].Location);
         LDx   := aTouches[0].Location.X - LState.DownPos.X;
         LDy   := aTouches[0].Location.Y - LState.DownPos.Y;
         If (LType = TNeoTouchControl.tcClick) And (LDist > 10) Then
            Begin
            If Not LState.ThresholdMet Then
               Begin
               LState.ThresholdMet := True;
               If (FFocusedControl <> Nil) And (Not Supports(FFocusedControl, INeoEditSupport)) Then
                  SetFocus(Nil);
               LC.MouseEvent(TNeoTouchType.ttCancel, LPos.X, LPos.Y);
               { Clique cancelado: o ancestral que rola na direção do gesto recebe o arrasto. }
               LScroll := ScrollHostOf(LControl, LDx, LDy);
               If LScroll <> Nil Then
                  Begin
                  FCapturedControl := LScroll;
                  LDown := LScroll.AbsoluteToLocal(LState.DownPos);
                  LNow  := LScroll.AbsoluteToLocal(aTouches[0].Location);
                  (LScroll As INeoTouch).MouseEvent(TNeoTouchType.ttDown, LDown.X, LDown.Y);
                  (LScroll As INeoTouch).MouseEvent(TNeoTouchType.ttMove, LNow.X, LNow.Y);
                  End;
               End;
            End
         Else If (LType In [TNeoTouchControl.tcScroll, TNeoTouchControl.tcScrollZoom]) Then
            Begin
            If LDist > 10 Then
               Begin
               If (Not LState.ThresholdMet) And (FFocusedControl <> Nil) And
                  (Not Supports(FFocusedControl, INeoEditSupport)) Then
                  SetFocus(Nil);
               If (Not LState.ThresholdMet) And
                  Supports(LControl, INeoTouchAxis, LAxis) And
                  (Not LAxis.CanHandleDrag(LDx, LDy)) Then
                  Begin
                  LScroll := ScrollHostOf(LControl, LDx, LDy);
                  If LScroll <> Nil Then
                     Begin
                     LState.ThresholdMet := True;
                     LC.MouseEvent(TNeoTouchType.ttCancel, LPos.X, LPos.Y);
                     FCapturedControl := LScroll;
                     LDown := LScroll.AbsoluteToLocal(LState.DownPos);
                     LNow  := LScroll.AbsoluteToLocal(aTouches[0].Location);
                     (LScroll As INeoTouch).MouseEvent(TNeoTouchType.ttDown, LDown.X, LDown.Y);
                     (LScroll As INeoTouch).MouseEvent(TNeoTouchType.ttMove, LNow.X, LNow.Y);
                     End
                  Else
                     Begin
                     LState.ThresholdMet := True;
                     LC.MouseEvent(TNeoTouchType.ttMove, LPos.X, LPos.Y);
                     End;
                  End
               Else
                  Begin
                  LState.ThresholdMet := True;
                  LC.MouseEvent(TNeoTouchType.ttMove, LPos.X, LPos.Y);
                  End;
               End;
            End
         Else If Not LState.ThresholdMet Then
            Begin
            LC.MouseEvent(TNeoTouchType.ttMove, LPos.X, LPos.Y);
            End;
         End;
      TTouchAction.Up:
         Begin
         If Not LState.IsActive Then Exit;

         { L�gica de Foco Global (NeoUI) }
         If Not LState.ThresholdMet Then
            Begin
            { Clique no editor interno (TNeoWindowsEdit) deve focar o TNeoEdit, n�o bot�es filhos }
            While (LControl <> Nil) And (LControl.Parent <> Nil) And Not Supports(LControl, INeoEditSupport) And
               (Supports(LControl, INeoKeyBoard) Or (LControl.Parent Is TNeoCoreControl)) Do
               Begin
               If Supports(LControl.Parent, INeoEditSupport) Then
                  Begin
                  LControl := TNeoCoreControl(LControl.Parent);
                  Break;
                  End;
               If LControl.Parent Is TNeoCoreControl Then
                  LControl := TNeoCoreControl(LControl.Parent)
               Else
                  Break;
               End;

            If LControl <> FFocusedControl Then
               Begin
               LChangeFocus  := True;
               LNextIsEdit   := Supports(LControl, INeoEditSupport);
               LNewFocusable := Nil;
               { 1. Se for foc�vel, verificar se est� apto }
               If (LControl <> Nil) And Supports(LControl, INeoFocusable, LNewFocusable) Then
                  Begin
                  If Not LNewFocusable.CanFocus Then
                     LChangeFocus := False; // Aborta! Ex: Clique em componente Desabilitado/ReadOnly
                  End;
               If LChangeFocus Then
                  Begin
                  { Intelig�ncia de Teclado }
                  If (FFocusedControl <> Nil) And Supports(FFocusedControl, INeoEditSupport, LEditSupport) Then
                     LEditSupport.SetStayOpen(LNextIsEdit);
                  SetFocus(LControl);
                  End;
               End;
            End;

         If LType = TNeoTouchControl.tcClick Then
            Begin
            If Not LState.ThresholdMet Then
               LC.MouseEvent(TNeoTouchType.ttUp, LPos.X, LPos.Y);
            End
         Else
            Begin
            LC.MouseEvent(TNeoTouchType.ttUp, LPos.X, LPos.Y);
            End;
         LState.IsActive := False;
         FCapturedControl := Nil;
         End;
      TTouchAction.Cancel:
         Begin
         LC.MouseEvent(TNeoTouchType.ttCancel, LPos.X, LPos.Y);
         LState.IsActive := False;
         FCapturedControl := Nil;
         End;
      End;
   UpdateTouchState(aTouches[0].ID, LState);
   End;
End;

Function TNeoTouchManager.GetGlobalMousePos: TPointF;
Begin
Result := FLastMousePos;
End;

Function TNeoTouchManager.IsLButtonDown: Boolean;
Begin
Result := FLastIsDown;
End;

Function TNeoTouchManager.GetFocusedControl: TNeoCoreControl;
Begin
Result := FFocusedControl;
End;

Procedure TNeoTouchManager.SetFocusedControl(Const aValue: TNeoCoreControl);
Begin
SetFocus(aValue);
End;

Procedure TNeoTouchManager.SetFocus(Const aControl: TNeoCoreControl);
Var
   LFoc    : INeoFocusable;
   LTarget : TNeoCoreControl;
Begin
LTarget := aControl;
While (LTarget <> Nil) And (LTarget.Parent <> Nil) And Not Supports(LTarget, INeoEditSupport) And
   (Supports(LTarget, INeoKeyBoard) Or (LTarget.Parent Is TNeoCoreControl)) Do
   Begin
   If Supports(LTarget.Parent, INeoEditSupport) Then
      Begin
      LTarget := TNeoCoreControl(LTarget.Parent);
      Break;
      End;
   If LTarget.Parent Is TNeoCoreControl Then
      LTarget := TNeoCoreControl(LTarget.Parent)
   Else
      Break;
   End;

If FFocusedControl <> LTarget Then
   Begin
   If (FFocusedControl <> Nil) And Supports(FFocusedControl, INeoFocusable, LFoc) Then
      Begin
      LFoc.KillFocus;
      End;
   FFocusedControl := LTarget;
   If (FFocusedControl <> Nil) And Supports(FFocusedControl, INeoFocusable, LFoc) Then
      LFoc.SetFocus;
   End;
End;

Procedure TNeoTouchManager.RegisterNativeTarget(Const aView: IInterface; Const aControl: TNeoCoreControl; Const aLifecycle : INeoNativeLifecycle);
Var
   I       : Integer;
   LTarget : TNeoNativeTarget;
Begin
If aView = Nil Then Exit;
{ OnMapReady e SetVisible(True) registram o mesmo MapView. Um segundo Add
  deixaria dois alvos no mesmo retângulo. }
For I := 0 To FNativeTargets.Count - 1 Do
   If FNativeTargets[I].View = aView Then
      Exit;
LTarget.View      := aView;
LTarget.Control   := aControl;
LTarget.Lifecycle := aLifecycle;
FNativeTargets.Add(LTarget);
End;

Procedure TNeoTouchManager.UnregisterNativeTarget(Const aView: IInterface);
Var
   I : Integer;
Begin
For I := FNativeTargets.Count - 1 DownTo 0 Do
   If FNativeTargets[I].View = aView Then
      Begin
      FNativeTargets.Delete(I);
      Break;
      End;
End;

Function TNeoTouchManager.DispatchNativeTouch(Const aNativeEvent: Pointer; Const aPos: TPointF; Const aSourceView: Pointer): Boolean;
{$IFDEF ANDROID}
Var
   LTarget     : TNeoNativeTarget;
   LAbsRect    : TRectF;
   LTargetView : JView;
   LMotion     : JMotionEvent;
   LCopy       : JMotionEvent;
{$ENDIF}
Begin
Result := False;
{$IFDEF ANDROID}
LMotion := JMotionEvent(aNativeEvent);
For LTarget In FNativeTargets Do
   Begin
   If Not NativeTargetInRender(LTarget.Control) Then
      Continue;
   LAbsRect := GetNativeTouchRect(LTarget.Control);
   If LAbsRect.Contains(aPos) Then
      Begin
      LTargetView := JView(LTarget.View);
      If aSourceView <> Nil Then
         Begin
         LCopy := TransformMotionEventForView(LMotion, JView(aSourceView), LTargetView);
         Try
            If (LMotion.getActionMasked = TJMotionEvent.JavaClass.ACTION_DOWN) And
               LTargetView.isFocusableInTouchMode Then
               LTargetView.requestFocusFromTouch;
            Result := LTargetView.dispatchTouchEvent(LCopy);
         Finally
            LCopy.recycle;
            End;
         End
      Else
         Result := LTargetView.dispatchTouchEvent(LMotion);
      If Result Then Break;
      End;
   End;
{$ENDIF}
End;

Procedure TNeoTouchManager.BroadcastAppEvent(Const aEvent: TApplicationEvent);
Var
   LTarget : TNeoNativeTarget;
Begin
For LTarget In FNativeTargets Do
   Begin
   If LTarget.Lifecycle <> Nil Then
      Begin
      Case aEvent Of
         TApplicationEvent.LowMemory         : LTarget.Lifecycle.LowMemory;
         TApplicationEvent.WillBecomeInactive,
         TApplicationEvent.EnteredBackground : LTarget.Lifecycle.Pause;
         TApplicationEvent.BecameActive      : LTarget.Lifecycle.Resume;
         End;
      End;
   End;
End;

Procedure TNeoTouchManager.ClearFocus;
Begin
SetFocusedControl(Nil);
End;

Procedure TNeoTouchManager.ClearNativeEditorTouchCapture;
Begin
FNativeEditTouchOwner := Nil;
FSuppressNativeEditFocusLoss := False;
End;

Function TNeoTouchManager.IsCapturingNativeEditorTouch : Boolean;
Begin
Result := FNativeEditTouchOwner <> Nil;
End;

Function TNeoTouchManager.IsSuppressingNativeEditFocusLoss : Boolean;
Begin
Result := FSuppressNativeEditFocusLoss;
End;

Function TNeoTouchManager.FindActiveNativeEditAt(const aPos : TPointF) : TNeoCoreControl;
Var
   I         : Integer;
   S         : Integer;
   LC        : TNeoCoreControl;
   LRender   : TNeoCoreRender;
   LEditTouch : INeoNativeEditTouch;
Begin
Result  := Nil;
S       := -1;
LRender := TNeoCoreControl.ActiveRender;
If LRender = Nil Then
   Exit;
For I := LRender.Controls.Count - 1 DownTo 0 Do
   Begin
   LC := LRender.Controls[I];
   If Not Supports(LC, INeoNativeEditTouch, LEditTouch) Then
      Continue;
   If Not LEditTouch.IsNativeEditorActive Then
      Continue;
   If Not LEditTouch.GetNativeEditorTouchRect.Contains(aPos) Then
      Continue;
   If LC.RenderSequence > S Then
      Begin
      Result := LC;
      S      := LC.RenderSequence;
      End;
   End;
End;

Function TNeoTouchManager.NativeTargetInRender(const aControl : TNeoCoreControl) : Boolean;
Var
   LRender : TNeoCoreRender;
Begin
Result := False;
If aControl = Nil Then Exit;
{ RemoveChild marca rebuild. Sem este passo o frame já saiu e a lista ainda
  guarda o mapa com o RenderSequence da ficha. }
TNeoCoreControl.PrepareHitTestOcclusion;
LRender := TNeoCoreControl.ActiveRender;
If LRender = Nil Then Exit;
Result := LRender.Controls.Contains(aControl);
End;

Function TNeoTouchManager.GetNativeTouchRect(const aControl : TNeoCoreControl) : TRectF;
Var
   LEditTouch : INeoNativeEditTouch;
Begin
If Supports(aControl, INeoNativeEditTouch, LEditTouch) And LEditTouch.IsNativeEditorActive Then
   Result := LEditTouch.GetNativeEditorTouchRect
Else
   Result := aControl.GetAbsoluteRect;
End;

Function TNeoTouchManager.ResolveNativeEditTouchOwner(const aPos : TPointF) : TNeoCoreControl;
Var
   LEditTouch : INeoNativeEditTouch;
Begin
Result := FindActiveNativeEditAt(aPos);
If Result = Nil Then
   Result := GetControlUnder(aPos);
If (Result <> Nil) And Not Supports(Result, INeoNativeEditTouch, LEditTouch) Then
   Result := Nil;
If (Result <> Nil) And Not LEditTouch.IsNativeEditorActive Then
   Result := Nil;
If (Result <> Nil) And Not LEditTouch.GetNativeEditorTouchRect.Contains(aPos) Then
   Result := Nil;
End;

{$IFDEF ANDROID}
Function TNeoTouchManager.TransformMotionEventForView(const aEvent : JMotionEvent; const aSourceView, aTargetView : JView) : JMotionEvent;
Var
   LSrcLoc : TJavaArray<Integer>;
   LDstLoc : TJavaArray<Integer>;
Begin
LSrcLoc := TJavaArray<Integer>.Create(2);
LDstLoc := TJavaArray<Integer>.Create(2);
Try
   aSourceView.getLocationOnScreen(LSrcLoc);
   aTargetView.getLocationOnScreen(LDstLoc);
   Result := TJMotionEvent.JavaClass.obtain(aEvent);
   Result.offsetLocation(LSrcLoc[0] - LDstLoc[0], LSrcLoc[1] - LDstLoc[1]);
Finally
   LSrcLoc.Free;
   LDstLoc.Free;
   End;
End;

Function TNeoTouchManager.TryDispatchNativeEditorTouch(const aSourceView : JView; const aPos : TPointF; const aEvent : Pointer) : Boolean;
Var
   LEditTouch : INeoNativeEditTouch;
   LView      : IInterface;
   LTarget    : JView;
   LMotion    : JMotionEvent;
   LCopy      : JMotionEvent;
   LAction    : Integer;
Begin
Result := False;
If FNativeEditTouchOwner = Nil Then
   Exit;
If Not Supports(FNativeEditTouchOwner, INeoNativeEditTouch, LEditTouch) Then
   Begin
   FNativeEditTouchOwner := Nil;
   Exit;
   End;
If Not LEditTouch.IsNativeEditorActive Then
   Begin
   FNativeEditTouchOwner := Nil;
   Exit;
   End;
LView := LEditTouch.GetNativeEditorView;
If LView = Nil Then
   Exit;
LMotion := JMotionEvent(aEvent);
LAction := LMotion.getActionMasked;
If LAction = TJMotionEvent.JavaClass.ACTION_DOWN Then
   FSuppressNativeEditFocusLoss := True;
LTarget := JView(LView);
LCopy   := TransformMotionEventForView(LMotion, aSourceView, LTarget);
Try
   LTarget.requestFocusFromTouch;
   Result := LTarget.dispatchTouchEvent(LCopy);
   If Not Result Then
      Result := LTarget.onTouchEvent(LCopy);
Finally
   LCopy.recycle;
   End;
If (LAction = TJMotionEvent.JavaClass.ACTION_UP) Or
   (LAction = TJMotionEvent.JavaClass.ACTION_CANCEL) Then
   Begin
   FNativeEditTouchOwner := Nil;
   FSuppressNativeEditFocusLoss := False;
   End;
End;

{$ENDIF}

Function TNeoTouchManager.ShouldHijackNativeTouch(const aPos: TPointF): Boolean;
Var
   LControl   : TNeoCoreControl;
   LTarget    : TNeoNativeTarget;
Begin
Result   := False;
LControl := GetControlUnder(aPos);
If LControl = Nil Then Exit;

{ Edit nativo ativo: buraco repassa toque — não sequestrar para o Skia }
If FindActiveNativeEditAt(aPos) <> Nil Then
   Exit;

{ Verifica se existe um Native Target (como o Mapa) que esteja visualmente à frente }
{ do componente NeoUI (RenderSequence maior) e que contenha a mesma coordenada. }
For LTarget In FNativeTargets Do
   Begin
   If Not NativeTargetInRender(LTarget.Control) Then
      Continue;
   If GetNativeTouchRect(LTarget.Control).Contains(aPos) And
      (LTarget.Control.RenderSequence > LControl.RenderSequence) Then
      Begin
      Exit; // Tem um nativo na frente, então não devemos sequestrar
      End;
   End;

Result := True; // NeoUI deve sequestrar
End;

{$IFDEF ANDROID}
Function TNeoTouchManager.HandleAndroidMotionEvent(const aView: JView; const aEvent: JMotionEvent; const aScale, aStatusBarHeight: Single): Boolean;
Var
   LPos      : TPointF;
   LAction   : Integer;
   LControl  : TNeoCoreControl;
   LActionT  : TTouchAction;
   LTouches  : TTouches;
   I         : Integer;
   LPtrCount : Integer;
   LTarget   : TNeoNativeTarget;
   LInteract : INeoNativeInteractionListener;
Begin
Result    := False;
LAction   := aEvent.getActionMasked;
LPtrCount := aEvent.getPointerCount;
{ 1. Cálculo de coordenadas centralizado para o ponteiro primário }
LPos.X    := (aEvent.getX / aScale);
LPos.Y    := (aEvent.getY / aScale) + (aStatusBarHeight / aScale);
{ 1.25 Edit nativo (buraco): repassa gesto completo ao JEditText }
If (FNativeEditTouchOwner <> Nil) Or
   ((LAction = TJMotionEvent.JavaClass.ACTION_DOWN) And
    (ResolveNativeEditTouchOwner(LPos) <> Nil)) Then
   Begin
   If FNativeEditTouchOwner = Nil Then
      FNativeEditTouchOwner := ResolveNativeEditTouchOwner(LPos);
   aView.setTag(TJInteger.JavaClass.valueOf(0));
   TryDispatchNativeEditorTouch(aView, LPos, Pointer(aEvent));
   Result := True;
   Exit;
   End;
{ 1.5. Intercepta fim de interação globalmente para garantir notificação aos listeners }
If (LAction = TJMotionEvent.JavaClass.ACTION_UP) Or (LAction = TJMotionEvent.JavaClass.ACTION_CANCEL) Then
   Begin
   For LTarget In FNativeTargets Do
      If Supports(LTarget.Control, INeoNativeInteractionListener, LInteract) Then
         LInteract.OnNativeInteractionEnd;
   End;
{ 2. Lógica de Soberania (Hijack) - Executada apenas no primeiro toque }
If LAction = TJMotionEvent.JavaClass.ACTION_DOWN Then
   Begin
   If ShouldHijackNativeTouch(LPos) Then
      aView.setTag(TJInteger.JavaClass.valueOf(1)) // Tag 1: NeoUI seqüestra o toque
   Else
      aView.setTag(TJInteger.JavaClass.valueOf(0)); // Tag 0: Deixa passar para o Mapa
   End;

{ 3. Tenta despacho para componentes nativos (Mapa, etc) }
If FAllowNativePassthrough Then
   If (aView.getTag = Nil) Or (TJInteger.Wrap((aView.getTag As ILocalObject).GetObjectID).intValue = 0) Then
      Begin
      Result := DispatchNativeTouch(Pointer(aEvent), LPos, Pointer(aView));
      If Result Then
         Begin
         { Notifica in�cio de intera��o nativa (Drag/Zoom no Mapa) }
         If LAction = TJMotionEvent.JavaClass.ACTION_DOWN Then
            Begin
            For LTarget In FNativeTargets Do
               If Supports(LTarget.Control, INeoNativeInteractionListener, LInteract) Then
                  LInteract.OnNativeInteractionStart;
            End;
         Exit;
         End;
      End;
{ 4. Se o gesto for para o NeoUI (Tag 1), processa para o Skia }
If (aView.getTag <> Nil) And (TJInteger.Wrap((aView.getTag As ILocalObject).GetObjectID).intValue = 1) Then
   Begin
   { Mapeamento de A��o }
   Case LAction Of
      0, 5: LActionT := TTouchAction.Down;   // ACTION_DOWN, ACTION_POINTER_DOWN
      1, 6: LActionT := TTouchAction.Up;     // ACTION_UP, ACTION_POINTER_UP
      2:    LActionT := TTouchAction.Move;   // ACTION_MOVE
      3:    LActionT := TTouchAction.Cancel; // ACTION_CANCEL
   Else
      Exit(True);
      End;
   { Coleta todos os ponteiros ativos (Multi-touch) }
   SetLength(LTouches, LPtrCount);
   For I := 0 To LPtrCount - 1 Do
      Begin
      LTouches[I].ID       := aEvent.getPointerId(I);
      LTouches[I].Location.X := (aEvent.getX(I) / aScale);
      LTouches[I].Location.Y := (aEvent.getY(I) / aScale) + (aStatusBarHeight / aScale);
      End;
   ProcessTouches(LTouches, LActionT);
   Result := True;
   End;
End;
{$ENDIF}

Initialization

Finalization
TNeoTouchManager.FreeInstance;

End.
