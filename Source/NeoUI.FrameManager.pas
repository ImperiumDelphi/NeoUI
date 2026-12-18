Unit NeoUI.FrameManager;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Generics.Collections,
   System.Generics.Defaults,
   System.Rtti,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.FrameBase,
   NeoUI.CoreControl,
   NeoUI.PubSub,
   NeoUI.FrameTransition;

Type

   TNeoFrameManager = Class
   Private
      FRegisteredFrames : TDictionary<String, TNeoFrameBaseClass>;
      FFrames           : TDictionary<String, INeoFrame>;
      FStack            : TList<INeoFrame>;
      FMainContainer    : TNeoCoreControl;
      FRootFrameName    : String;
      Procedure SyncWithContainer;
      Function  EnsureFrame(const aName : String; out aFrame : INeoFrame) : Boolean;
      Procedure CompleteShowHandoff(const aIncoming, aPrevious : INeoFrame);
      Procedure FinalizeHide(const aFrame, aNewTop : INeoFrame);
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Class Procedure Register(const aName : String; aClass : TNeoFrameBaseClass);
      Class Procedure RegisterInstance(const aName : String; const aFrame : INeoFrame);

      Procedure InitializeAutoCreateFrames; Overload;
      Procedure InitializeAutoCreateFrames(Const aSkipNames : TArray<String>); Overload;

      Procedure Show(const aName : String);            Overload;
      Procedure Show(aFrame      : INeoFrame);          Overload;
      Procedure Show(aClass      : TNeoFrameBaseClass); Overload;
      Procedure Hide(const aName : String);            Overload;
      Procedure Hide(aFrame      : INeoFrame);          Overload;
      Procedure Hide(aClass      : TNeoFrameBaseClass); Overload;
      Procedure Clear;
      Function  Frame       (const aName : String)                    : INeoFrame;
      Function  ActiveFrame                                           : INeoFrame;
      Function  TopDialog                                             : INeoFrame;
      Function  StackCount                                            : Integer;
      Function  IsAtRoot                                              : Boolean;
      Function  PopFrame                                              : Boolean;
      Function  RegisterNew (const aNewName, aBaseFrameName : String) : INeoFrame;
      Property  MainContainer    : TNeoCoreControl Read FMainContainer    Write FMainContainer;
      Property  RootFrameName    : String          Read FRootFrameName    Write FRootFrameName;
      Class Function Current : TNeoFrameManager;
      { Re-sincroniza visibilidade nativa e z-order após bind assíncrono (câmera/permissão). }
      Class Procedure SyncNativeLayers;
   End;

Var
   GFrameManager : TNeoFrameManager;

Implementation

Uses System.UITypes, NeoUI.CoreShape, NeoUI.NativeLayer, NeoUI.Camera, NeoUI.Map, NeoUI.VideoPlayer;

function CalcVisibleStackStartIdx(aStack: TList<INeoFrame>): Integer;
var
   LFrame : INeoFrame;
   LCore  : TNeoCoreControl;
   LBg    : TAlphaColor;
begin
{ Usa o fundo explícito do frame (não tema) e ignora opacidade transitória de fade:
  evita reexpor MainFrame/mapa durante PrepareEnter e após CompleteShowHandoff. }
Result := aStack.Count - 1;
while Result > 0 do
   begin
   LFrame := aStack[Result];
   if LFrame is TNeoCoreControl then
      begin
      LCore := TNeoCoreControl(LFrame);
      if LCore is TNeoCoreShape then
         LBg := TNeoCoreShape(LCore).PropBgColor
      else
         LBg := TAlphaColors.Null;
      if TAlphaColorRec(LBg).A = 255 then
         Break;
      end;
   Dec(Result);
   end;
if Result < 0 then
   Result := 0;
end;

procedure ApplyNativeZOrderFromControl(aControl: TNeoCoreControl);
var
   LChild: TNeoCoreControl;
begin
for LChild in aControl.ChildrenList do ApplyNativeZOrderFromControl(LChild);
if aControl is TNeoCamera      then TNeoCamera(aControl).BringNativeToFront
else
if aControl is TNeoMapView     then TNeoMapView(aControl).BringNativeToFront
else
if aControl is TNeoVideoPlayer then TNeoVideoPlayer(aControl).BringNativeToFront;
end;

procedure SyncNativeZOrderWithStack(aStack: TList<INeoFrame>; const aStartIdx: Integer);
{$IF Defined(ANDROID) or Defined(IOS)}
var
   LIdx: Integer;
{$ENDIF}
begin
{$IF Defined(ANDROID) or Defined(IOS)}
{ Z-order dos nativos = ordem da pilha visivel. Nao esconder nativo so porque
  outro nativo esta por cima — BringNativeToFront. SetNativeVisible(False) so
  quando o frame/container ficou fora da faixa renderizada (LIdx < aStartIdx). }
for LIdx := aStartIdx to aStack.Count - 1 do
   if aStack[LIdx] is TNeoCoreControl then
      ApplyNativeZOrderFromControl(TNeoCoreControl(aStack[LIdx]));
{$ENDIF}
end;

Procedure UpdateNativeVisibility(aControl : TNeoCoreControl; Const aVisible : Boolean);
Var
   LChild  : TNeoCoreControl;
   LNative : INeoNativeVisibility;
Begin
If aControl = Nil Then
   Exit;
{ aVisible=False apenas por oclusao de render (frame removido da pilha visivel),
  nunca como substituto de z-order entre mapa/camera/video. }
If Supports(aControl, INeoNativeVisibility, LNative) Then
   LNative.SetNativeVisible(aVisible);
If aControl.ChildrenList <> Nil Then
   For LChild In aControl.ChildrenList Do
      UpdateNativeVisibility(LChild, aVisible);
End;

{ TNeoFrameManager }

Constructor TNeoFrameManager.Create;
Begin
Inherited Create;
FRegisteredFrames := TDictionary<String, TNeoFrameBaseClass>.Create(TOrdinalIStringComparer.Ordinal);
FFrames           := TDictionary<String, INeoFrame>         .Create(TOrdinalIStringComparer.Ordinal);
FStack            := TList<INeoFrame>                       .Create;
End;

Destructor TNeoFrameManager.Destroy;
Begin
FFrames.Free;
FStack .Free;
FRegisteredFrames.Free;
Inherited Destroy;
End;

Class Function TNeoFrameManager.Current : TNeoFrameManager;
Begin
If Not Assigned(GFrameManager) Then
   GFrameManager := TNeoFrameManager.Create;
Result := GFrameManager;
End;

Class Procedure TNeoFrameManager.SyncNativeLayers;
Begin
If Assigned(GFrameManager) Then
   GFrameManager.SyncWithContainer;
End;

Class Procedure TNeoFrameManager.Register(const aName : String; aClass : TNeoFrameBaseClass);
Begin
Current.FRegisteredFrames.AddOrSetValue(aName, aClass);
End;

Class Procedure TNeoFrameManager.RegisterInstance(const aName : String; const aFrame : INeoFrame);
Begin
Current.FFrames.AddOrSetValue(aName, aFrame);
End;

Procedure TNeoFrameManager.CompleteShowHandoff(const aIncoming, aPrevious : INeoFrame);
Var
   LIsDialog : Boolean;
Begin
LIsDialog := Supports(aIncoming, INeoDialogFrame);
{ Dialog/PopUp cobre o frame atual — nao desativa (ex.: Camera.OnActivate). }
If Assigned(aPrevious) And Not LIsDialog Then
   aPrevious.DeactivateFrame;
If aIncoming Is TNeoFrameBase Then
   Begin
   TNeoFrameBase(aIncoming).MarkShownInStack;
   TNeoCoreControl(aIncoming).Align.Client;
   TNeoCoreControl(aIncoming).BringToFront;
   End;
aIncoming.ActivateFrame;
SyncWithContainer;
If Not LIsDialog Then
   TNeoMessageBus.Current.Publish('FRAME_ACTIVATED', TValue.From<INeoFrame>(aIncoming));
End;

Procedure TNeoFrameManager.FinalizeHide(const aFrame, aNewTop : INeoFrame);
Var
   LToFree : TNeoFrameBase;
Begin
LToFree := Nil;
FStack.Remove(aFrame);
{ Frame removido da stack não passa pelo Else de SyncWithContainer — esconde
  views nativas (VideoPlayer/Map/Edit) antes de desanexar. }
If aFrame Is TNeoCoreControl Then
   UpdateNativeVisibility(TNeoCoreControl(aFrame), False);
If Assigned(FMainContainer) Then
   FMainContainer.RemoveChild(TNeoCoreControl(aFrame));
aFrame.HideFrame;
If aFrame.FreeOnHide Then
   Begin
   { Free sincrono com INeoFrame ainda vivo no caller → _IntfClear no objeto
     ja liberado (AV no Android: _AddRef/_Release sao stub). Adia o Free. }
   LToFree := aFrame as TNeoFrameBase;
   FFrames.Remove(aFrame.PropName);
   End;
SyncWithContainer;
{ Fechar dialog/popup nao reativa o frame de baixo (evita reiniciar Camera etc.). }
If Assigned(aNewTop) And Not Supports(aFrame, INeoDialogFrame) Then
   Begin
   aNewTop.ActivateFrame;
   TNeoMessageBus.Current.Publish('FRAME_ACTIVATED', TValue.From<INeoFrame>(aNewTop));
   End;
If LToFree <> Nil Then
   TThread.ForceQueue(Nil,
      Procedure
      Begin
      LToFree.Free;
      End);
End;

Function SkipAutoCreateName(Const aName : String; Const aSkipNames : TArray<String>) : Boolean;
Var
   LSkip : String;
Begin
Result := False;
If aName = '' Then
   Exit;
For LSkip In aSkipNames Do
   If (LSkip <> '') And SameText(aName, LSkip) Then
      Exit(True);
End;

Procedure TNeoFrameManager.InitializeAutoCreateFrames;
Begin
InitializeAutoCreateFrames(Nil);
End;

Procedure TNeoFrameManager.InitializeAutoCreateFrames(Const aSkipNames : TArray<String>);
Var
   LPair  : TPair<String, TNeoFrameBaseClass>;
   LName  : String;
   LClass : TNeoFrameBaseClass;
   LCount : Integer;
   LI     : Integer;
Begin
{ Frames NeoUI criam widgets que Subscribe no TouchManager/VSync — isso tem
  de rodar na main thread. O caller pode estar em background (splash); cada
  create é serializado via Synchronize para não corromper as listas. }
LCount := FRegisteredFrames.Count;
LI     := 0;
For LPair In FRegisteredFrames Do
   Begin
   LName  := LPair.Key;
   LClass := LPair.Value;
   If SkipAutoCreateName(LName, aSkipNames) Then
      Begin
      Inc(LI);
      Continue;
      End;
   TThread.Synchronize(Nil,
      Procedure
      Var
         LFrame : INeoFrame;
      Begin
      If FFrames.ContainsKey(LName) Then
         Exit;
      LFrame := LClass.Create;
      If LFrame Is TNeoCoreControl Then
         TNeoCoreControl(LFrame).PropName := LName;
      LFrame.Parent := Nil;
      LFrame.Align  := TNeoAlign.None;
      FFrames.Add(LName, LFrame);
      End);
   Inc(LI);
   TNeoMessageBus.Current.Publish('FRAME_CREATION_PROGRESS', TValue.From<TArray<Integer>>([LCount, LI]));
   End;
End;

Function TNeoFrameManager.EnsureFrame(const aName : String; out aFrame : INeoFrame) : Boolean;
Var
   LClass : TNeoFrameBaseClass;
Begin
If FFrames.TryGetValue(aName, aFrame)               Then Exit(True);
If Not FRegisteredFrames.TryGetValue(aName, LClass) Then Exit(False);
aFrame        := LClass.Create;
If aFrame Is TNeoCoreControl Then
   TNeoCoreControl(aFrame).PropName := aName;
aFrame.Parent := Nil;
aFrame.Align  := TNeoAlign.None;
FFrames.Add(aName, aFrame);
Result := True;
End;

Function TNeoFrameManager.Frame(const aName : String) : INeoFrame;
Var
   I : Integer;
Begin
For I := FStack.Count - 1 DownTo 0 Do
   If FStack[I].PropName = aName Then
      Begin
      Result := FStack[I];
      Exit;
      End;

If Not EnsureFrame(aName, Result) Then
   Result := Nil;
End;

Procedure TNeoFrameManager.Show(const aName : String);
Var
   LFrame : INeoFrame;
Begin
If EnsureFrame(aName, LFrame) Then
   Show(LFrame)
Else
   Raise Exception.CreateFmt('Frame "%s" not registered in TNeoFrameManager.', [aName]);
End;

Procedure TNeoFrameManager.Show(aFrame : INeoFrame);
Var
   LPreviousTop : INeoFrame;
   LBase        : TNeoFrameBase;
   LCore        : TNeoCoreControl;
   LSettings    : TNeoFrameTransitionSettings;
   LPrevCore    : TNeoCoreControl;
Begin
If aFrame = Nil Then Exit;
If (FStack.Count > 0) And (FStack.Last = aFrame) Then Exit;

If FStack.Contains(aFrame) Then
   FStack.Remove(aFrame);

LPreviousTop := Nil;
If FStack.Count > 0 Then
   LPreviousTop := FStack.Last;

FStack.Add(aFrame);
aFrame.Align := TNeoAlign.Client;
SyncWithContainer;

If Not (aFrame Is TNeoFrameBase) Then
   Begin
   aFrame.ShowFrame;
   CompleteShowHandoff(aFrame, LPreviousTop);
   Exit;
   End;

LBase := TNeoFrameBase(aFrame);
LCore := LBase;
LBase.CancelTransitionAnimations;

If Assigned(FMainContainer) Then
   FMainContainer.ForceAlign;
LCore.Align.None;

LSettings := LBase.GetShowTransitionSettings;
aFrame.ShowFrame;

If LBase.ShownInStack Then
   Begin
   CompleteShowHandoff(aFrame, LPreviousTop);
   Exit;
   End;

If Assigned(LPreviousTop) And (LPreviousTop Is TNeoFrameBase) Then
   Begin
   LPrevCore := TNeoCoreControl(LPreviousTop);
   If (LSettings.CoverBehavior = TNeoFrameCoverBehavior.FollowIncoming) And
      TNeoFrameTransitionExecutor.HasAnimation(LSettings.Kind) Then
      TNeoFrameTransitionExecutor.PlayExit(LPrevCore, LSettings, Nil);
   End;

If TNeoFrameTransitionExecutor.HasAnimation(LSettings.Kind) Then
   Begin
   TNeoFrameTransitionExecutor.PrepareEnter(LCore, LSettings);
   SyncWithContainer;
   LBase.SetEnterAnimationId(
      TNeoFrameTransitionExecutor.PlayEnter(LCore, LSettings,
         Procedure
         Begin
         LBase.SetEnterAnimationId(0);
         CompleteShowHandoff(aFrame, LPreviousTop);
         End));
   End
Else
   CompleteShowHandoff(aFrame, LPreviousTop);
End;

Function TNeoFrameManager.ActiveFrame : INeoFrame;
Begin
Result := Nil;
If FStack.Count > 0 Then
   Result := FStack.Last;
End;

Procedure TNeoFrameManager.Show(aClass : TNeoFrameBaseClass);
Var
   LFrame : INeoFrame;
Begin
For LFrame In FFrames.Values Do
   Begin
   If LFrame.GetClassType = aClass Then
      Begin
      Show(LFrame);
      Exit;
      End;
   End;
End;

Procedure TNeoFrameManager.Hide(const aName : String);
Var
   LFrame : INeoFrame;
Begin
If FFrames.TryGetValue(aName, LFrame) Then
   Hide(LFrame);
End;

Procedure TNeoFrameManager.Hide(aFrame : INeoFrame);
Var
   LNewTop    : INeoFrame;
   LWasTop    : Boolean;
   LBase      : TNeoFrameBase;
   LSettings  : TNeoFrameTransitionSettings;
Begin
If aFrame = Nil Then Exit;
If Not FStack.Contains(aFrame) Then Exit;

LWasTop := FStack.Last = aFrame;
LNewTop := Nil;
If LWasTop And (FStack.Count > 1) Then
   LNewTop := FStack[FStack.Count - 2];

If LWasTop Then
   aFrame.DeactivateFrame;

If LWasTop And (aFrame Is TNeoFrameBase) Then
   Begin
   LBase      := TNeoFrameBase(aFrame);
   LSettings  := LBase.GetHideTransitionSettings;
   If TNeoFrameTransitionExecutor.HasAnimation(LSettings.Kind) Then
      Begin
      { Surface nativa fica por cima do Skia — esconde já no início do exit. }
      UpdateNativeVisibility(TNeoCoreControl(LBase), False);
      LBase.CancelTransitionAnimations;
      TNeoCoreControl(LBase).Align.None;
      LBase.SetExitAnimationId(
         TNeoFrameTransitionExecutor.PlayExit(TNeoCoreControl(LBase), LSettings,
            Procedure
            Begin
            LBase.SetExitAnimationId(0);
            FinalizeHide(aFrame, LNewTop);
            End));
      Exit;
      End;
   End;

FinalizeHide(aFrame, LNewTop);
End;

Procedure TNeoFrameManager.Hide(aClass : TNeoFrameBaseClass);
Var
   LFrame : INeoFrame;
Begin
For LFrame In FFrames.Values Do
   Begin
   If LFrame.GetClassType = aClass Then
      Begin
      Hide(LFrame);
      Exit;
      End;
   End;
End;

Function TNeoFrameManager.RegisterNew(const aNewName, aBaseFrameName : String) : INeoFrame;
Var
   LClass     : TNeoFrameBaseClass;
   LBaseFrame : INeoFrame;
Begin
If Not FFrames.TryGetValue(aBaseFrameName, LBaseFrame) Then
   Begin
   If Not FRegisteredFrames.TryGetValue(aBaseFrameName, LClass) Then
      Exit(Nil);
   End
Else
   LClass := TNeoFrameBaseClass(LBaseFrame.GetClassType);

Result        := LClass.Create;
Result.Parent := Nil;
Result.Align  := TNeoAlign.None;
FFrames.AddOrSetValue(aNewName, Result);
End;

Procedure TNeoFrameManager.SyncWithContainer;
Var
   LIdx       : Integer;
   LStartIdx  : Integer;
   LCore      : TNeoCoreControl;
   LContainer : INeoControlParent;
   LFrame     : INeoFrame;
Begin
If Not Assigned(FMainContainer) Then Exit;
If Not Supports(FMainContainer, INeoControlParent, LContainer) Then Exit;

LStartIdx := CalcVisibleStackStartIdx(FStack);

For LIdx := 0 To FStack.Count - 1 Do
   Begin
   LFrame := FStack[LIdx];
   LCore  := TNeoCoreControl(LFrame);
   LCore.Align.Client;
   If LIdx >= LStartIdx Then
      Begin
      FMainContainer.Child(LCore);
      LCore.Realign;
      UpdateNativeVisibility(LCore, True);
      End
   Else
      Begin
      { Frame ocluido (abaixo de opaco) — nao e renderizado; nativos GONE. }
      FMainContainer.RemoveChild(LCore);
      UpdateNativeVisibility(LCore, False);
      End;
   End;

{ Garante z-order = ordem da pilha (frame do topo por cima). Sem isso, re-anexar
  frames opacos após PrepareEnter (opacity 0) coloca o frame anterior na frente. }
For LIdx := LStartIdx To FStack.Count - 1 Do
   TNeoCoreControl(FStack[LIdx]).BringToFront;

SyncNativeZOrderWithStack(FStack, LStartIdx);

FMainContainer.Realign;
LContainer.InvalidateControl;
End;


Procedure TNeoFrameManager.Clear;
Begin
FStack.Clear;
FFrames.Clear;
End;

Function TNeoFrameManager.StackCount : Integer;
Begin
Result := FStack.Count;
End;

Function TNeoFrameManager.TopDialog : INeoFrame;
Var
   LTop : INeoFrame;
Begin
Result := Nil;
If FStack.Count = 0 Then
   Exit;
LTop := FStack.Last;
If Supports(LTop, INeoDialogFrame) Then
   Result := LTop;
End;

Function TNeoFrameManager.IsAtRoot : Boolean;
Var
   LTop          : INeoFrame;
   LNonDialogCnt : Integer;
   Li            : Integer;
Begin
If FStack.Count = 0 Then
   Exit(True);
LTop := FStack.Last;
If Supports(LTop, INeoDialogFrame) Then
   Exit(False);
If (FRootFrameName <> '') And SameText(LTop.PropName, FRootFrameName) Then
   Exit(True);
LNonDialogCnt := 0;
For Li := 0 To FStack.Count - 1 Do
   If Not Supports(FStack[Li], INeoDialogFrame) Then
      Inc(LNonDialogCnt);
Result := (LNonDialogCnt <= 1);
End;

Function TNeoFrameManager.PopFrame : Boolean;
Var
   LTop : INeoFrame;
Begin
Result := False;
If FStack.Count = 0 Then
   Exit;
LTop := FStack.Last;
If (Not Supports(LTop, INeoDialogFrame)) And IsAtRoot Then
   Exit;
Hide(LTop);
Result := True;
End;

Initialization

Finalization
If Assigned(GFrameManager) Then GFrameManager.Free;

End.
