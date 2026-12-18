unit NeoUI.WidgetBase;

{ ============================================================================ }
{ TNeoWidget — Classe base obrigatória para COMPONENTES RICOS do ISFramework     }
{                                                                               }
{ Ela herda do primitivo TNeoRectangle para carregar propriedades fundamentais   }
{   - Integração Automática com TNeoThemeManager                                 }
{   - Ponto de extensão ApplyTheme (virtual)                            }
{ ============================================================================ }

interface

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Generics.Collections,
   System.UITypes,
   System.Math,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.Objects,
   NeoUI.Theme,
   NeoUI.TouchManager,
   NeoUI.VSync,
   NeoUI.PubSub,
   System.Rtti;

type
   { Ancestral de TODOS os componentes ricos e temáveis do framework (Botões, etc) }
   TNeoWidget = class(TNeoRectangle)
   protected
      FAutoWidth  : Boolean;
      FAutoHeight : Boolean;
      FMinWidth   : Single;
      FMinHeight  : Single;
      FMaxWidth   : Single;
      FMaxHeight  : Single;
      Procedure SetPropWidth (const aValue : Single); Override;
   public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure SetBounds    (const aValue : TRectF); Override;
      Procedure DoAlign      ; Override;

      { Métodos Fluentes }
      Function AutoWidth (aV : Boolean = True) : TNeoWidget; Virtual;
      Function AutoHeight(aV : Boolean = True) : TNeoWidget; Virtual;
      Function MinWidth  (aV : Single)         : TNeoWidget; Virtual;
      Function MinHeight (aV : Single)         : TNeoWidget; Virtual;
      Function MaxWidth  (aV : Single)         : TNeoWidget; Virtual;
      Function MaxHeight (aV : Single)         : TNeoWidget; Virtual;

      Property PropAutoWidth  : Boolean Read FAutoWidth  Write FAutoWidth;
      Property PropAutoHeight : Boolean Read FAutoHeight Write FAutoHeight;
      Property PropMinHeight  : Single  Read FMinHeight;
      Property PropMaxHeight  : Single  Read FMaxHeight;

      { Mensagens }
      Function SubscribeMessage  (const aCommand : String; aHandler : TNeoMessageHandler) : TNeoWidget;
      Function UnsubscribeMessage(const aCommand : String) : TNeoWidget;
      Procedure PublishMessage    (const aCommand : String; const aPayload : TValue);
      Procedure SendMessage       (const aToFrame, aCommand : String; const aPayload : TValue);
   end;

   TNeoTouchControlPicker<T> = Record
   Private
      FApply : TProc<TNeoTouchControl>;
      FBack  : T;
      Function Pick(Const aValue : TNeoTouchControl) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoTouchControl>; Const aBack : T) : TNeoTouchControlPicker<T>; Static;
      Function Click      : T;
      Function Scroll     : T;
      Function Zoom       : T;
      Function ScrollZoom : T;
      Function Manual     : T;
   End;

   { Widget que suporta interações de toque e mouse com detecção de clique e clique longo }
   TNeoClickableWidget = class(TNeoWidget, INeoTouch, INeoVSync)
   private
      FTouchControl    : TNeoTouchControl;
      FDownTime        : Cardinal;
      FOnMouseDown     : TMouseEvent;
      FOnMouseMove     : TMouseMoveEvent;
      FOnMouseUp       : TMouseEvent;
      FOnMouseEnter    : TNotifyEvent;
      FOnMouseLeave    : TNotifyEvent;
      FOnClick         : TNotifyEvent;
      FOnLongClick     : TNotifyEvent;
      FOnClickProc     : TProc<TObject>;
      FOnLongClickProc : TProc<TObject>;
      FLastX           : Single;
      FLastY           : Single;
      FClickOpenFrame  : String;
      FClickOpenClass  : TNeoFrameClass;
      FClickCloseFrame : String;
      FClickCloseClass : TNeoFrameClass;
      FLongOpenFrame   : String;
      FLongOpenClass   : TNeoFrameClass;
      FLongCloseFrame  : String;
      FLongCloseClass  : TNeoFrameClass;

      { Mensagens NeoUI }
      FToFrame         : String;
      FCommand         : String;
      FPayload         : TValue;
      FLongToFrame     : String;
      FLongCommand     : String;
      FLongPayload     : TValue;
   protected
      FIsDown          : Boolean;
      { INeoTouch }
      Function  TouchControl : TNeoTouchControl; Overload; Virtual;
      Procedure MouseEvent   (aType : TNeoTouchType; aX, aY : Single); Virtual;

      { INeoVSync }
      Procedure VSync(const aTime, aDeltaTime : Double); Virtual;

      { Métodos de Interação }
      Procedure MouseMove (Const aShift  : TShiftState;  Const aX, aY : Single); Virtual;
      Procedure MouseDown (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Virtual;
      Procedure MouseUp   (Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single); Virtual;
      Procedure MouseEnter(Const aX, aY  : Single); Virtual;
      Procedure MouseLeave(Const aX, aY  : Single); Virtual;

      Procedure DoClick    (Const aX, aY : Single); Virtual;
      Procedure DoLongClick(Const aX, aY : Single); Virtual;
   public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Property PropOnMouseDown  : TMouseEvent      Read FOnMouseDown      Write FOnMouseDown;
      Property PropOnMouseUp    : TMouseEvent      Read FOnMouseUp        Write FOnMouseUp;
      Property PropOnMouseLeave : TNotifyEvent     Read FOnMouseLeave     Write FOnMouseLeave;
      Property PropOnClick      : TNotifyEvent     Read FOnClick          Write FOnClick;
      Property PropOnClickProc  : TProc<TObject>   Read FOnClickProc      Write FOnClickProc;

      Function TouchMode                                       : TNeoTouchControlPicker<TNeoClickableWidget>;
      Function OnMouseDown   (aV          : TMouseEvent)      : TNeoClickableWidget;
      Function OnMouseMove   (aV          : TMouseMoveEvent)  : TNeoClickableWidget;
      Function OnMouseUp     (aV          : TMouseEvent)      : TNeoClickableWidget;
      Function OnMouseEnter  (aV          : TNotifyEvent)     : TNeoClickableWidget;
      Function OnMouseLeave  (aV          : TNotifyEvent)     : TNeoClickableWidget;
      Function OnClick       (aV          : TNotifyEvent)     : TNeoClickableWidget; Overload;
      Function OnClick       (aV          : TProc<TObject>)   : TNeoClickableWidget; Overload;
      Function OnClick       (aV          : TProc)            : TNeoClickableWidget; Overload;
      Function OnLongClick   (aV          : TNotifyEvent)     : TNeoClickableWidget; Overload;
      Function OnLongClick   (aV          : TProc<TObject>)   : TNeoClickableWidget; Overload;
      Function OnLongClick   (aV          : TProc)            : TNeoClickableWidget; Overload;
      Function ClickOpen     (Const aName : String)           : TNeoClickableWidget; Overload;
      Function ClickOpen     (aFrame      : INeoFrame)         : TNeoClickableWidget; Overload;
      Function ClickOpen     (aClass      : TNeoFrameClass)    : TNeoClickableWidget; Overload;
      Function ClickClose    (Const aName : String)           : TNeoClickableWidget; Overload;
      Function ClickClose    (aFrame      : INeoFrame)         : TNeoClickableWidget; Overload;
      Function ClickClose    (aClass      : TNeoFrameClass)    : TNeoClickableWidget; Overload;
      Function LongClickOpen (Const aName : String)           : TNeoClickableWidget; Overload;
      Function LongClickOpen (aFrame      : INeoFrame)         : TNeoClickableWidget; Overload;
      Function LongClickOpen (aClass      : TNeoFrameClass)    : TNeoClickableWidget; Overload;
      Function LongClickClose(Const aName : String)           : TNeoClickableWidget; Overload;
      Function LongClickClose(aFrame      : INeoFrame)         : TNeoClickableWidget; Overload;
      Function LongClickClose(aClass      : TNeoFrameClass)    : TNeoClickableWidget; Overload;

      Function SendMessageOnClick         (const aToFrame, aCommand : String; const aPayload : TValue) : TNeoClickableWidget;
      Function PublishMessageOnClick      (const aCommand : String; const aPayload : TValue) : TNeoClickableWidget;
      Function SendMessageOnLongClick     (const aToFrame, aCommand : String; const aPayload : TValue) : TNeoClickableWidget;
      Function PublishMessageOnLongClick  (const aCommand : String; const aPayload : TValue) : TNeoClickableWidget;
   end;

   { Widget que suporta foco e tabulação }
   TNeoFocusedWidget = class(TNeoClickableWidget, INeoFocusable)
   private
      FFocused     : Boolean;
      FCanFocus    : Boolean;
      FTabStop     : Boolean;
      FTabOrder    : Integer;
      FOnEnter     : TNotifyEvent;
      FOnEnterProc : TProc<TObject>;
      FOnExit      : TNotifyEvent;
      FOnExitProc  : TProc<TObject>;
      Function  GetFocused    : Boolean;
      Function  AncestorsVisible(aCtrl : TNeoCoreControl) : Boolean;
      Procedure CollectFocusable(aNode : TNeoCoreControl; aList : TList<TNeoFocusedWidget>);
      Procedure MoveFocus(aForward : Boolean);
   Protected
      Procedure DoClick    (Const aX, aY : Single); Override;
   public
      Constructor Create; Override;
      Procedure SetFocus; virtual;
      Procedure KillFocus; virtual;
      Procedure FocusNext;
      Procedure FocusPrior;
      Function  CanFocus      : Boolean; Reintroduce; Overload;
      Function  TabStop (Const aValue : Boolean) : TNeoFocusedWidget;
      Function  TabOrder(Const aValue : Integer) : TNeoFocusedWidget;
      Function  CanFocus(Const aValue : Boolean) : TNeoFocusedWidget; Reintroduce; OverLoad;
      Property PropFocused    : Boolean        Read GetFocused;
      Property PropTabStop    : Boolean        Read FTabStop     Write FTabStop;
      Property PropTabOrder   : Integer        Read FTabOrder    Write FTabOrder;
      Property PropCanFocus   : Boolean        Read FCanFocus    Write FCanFocus;
      property OnEnter        : TNotifyEvent   Read FOnEnter     Write FOnEnter;
      property OnEnterProc    : TProc<TObject> Read FOnEnterProc Write FOnEnterProc;
      property OnExit         : TNotifyEvent   Read FOnExit      Write FOnExit;
      property OnExitProc     : TProc<TObject> Read FOnExitProc  Write FOnExitProc;
   end;

implementation

uses
   System.Generics.Defaults,
   NeoUI.FrameBase,
   NeoUI.FrameManager;

{ TNeoWidget }
 
 Constructor TNeoWidget.Create;
 Begin
 Inherited Create;
 FElevation    := TNeoElevation.evNone;
 FAutoWidth    := False;
 FAutoHeight   := False;
 FMinWidth     := 0;
 FMinHeight    := 0;
 FMaxWidth     := 100000;
 FMaxHeight    := 100000;
 End;
 
 Destructor TNeoWidget.Destroy;
 Begin
 TNeoMessageBus.Current.Unsubscribe(Self);
 Inherited;
 End;
 
 Procedure TNeoWidget.SetPropWidth(const aValue : Single);
 Begin
 Inherited SetPropWidth(Max(FMinWidth, Min(FMaxWidth, aValue)));
 End;
 
 Procedure TNeoWidget.SetBounds(const aValue : TRectF);
 Var
    LRect : TRectF;
 Begin
 LRect        := aValue;
 LRect.Width  := Max(FMinWidth,  Min(FMaxWidth,  LRect.Width));
 LRect.Height := Max(FMinHeight, Min(FMaxHeight, LRect.Height));
 Inherited SetBounds(LRect);
 End;

 Procedure TNeoWidget.DoAlign;
 Var
    LChild : TNeoCoreControl;
    LVal   : Single;
    LMaxW  : Single;
    LMaxH  : Single;
    LPrevW : Single;
    LPrevH : Single;
 Begin
 If Not FNeedAlign Then Exit;
 FInLayout := True;
 Try
    Inherited DoAlign;
    If FAutoWidth Or FAutoHeight Then
       Begin
       LPrevW := PropWidth;
       LPrevH := PropHeight;
       LMaxW  := 0;
       LMaxH  := 0;
       For LChild In GetChildren Do
          Begin
          If Not LChild.PropVisible Then Continue;
          LVal := LChild.PropX + LChild.PropWidth + LChild.PropMargins.Right;
          If LVal > LMaxW Then LMaxW := LVal;
          LVal := LChild.PropY + LChild.PropHeight + LChild.PropMargins.Bottom;
          If LVal > LMaxH Then LMaxH := LVal;
          End;
       If FAutoWidth  Then PropWidth  := LMaxW + PropPadding.Right;
       If FAutoHeight Then PropHeight := LMaxH + PropPadding.Bottom;
       { Left/Right/Client foram medidos com o tamanho anterior.
         A segunda passada estica esses lados no tamanho já medido. }
       If (FAutoWidth And Not SameValue(PropWidth, LPrevW)) Or
          (FAutoHeight And Not SameValue(PropHeight, LPrevH)) Then
          Begin
          FNeedAlign := True;
          Inherited DoAlign;
          End;
       End;
 Finally
    FInLayout  := False;
    FNeedAlign := False;
    End;
 End;

 Function TNeoWidget.AutoWidth(aV : Boolean) : TNeoWidget;
 Begin
 FAutoWidth := aV;
 Realign;
 Result     := Self;
 End;

 Function TNeoWidget.AutoHeight(aV : Boolean) : TNeoWidget;
 Begin
 FAutoHeight := aV;
 Realign;
 Result      := Self;
 End;

 Function TNeoWidget.MinWidth(aV : Single) : TNeoWidget;
 Begin
 FMinWidth := aV;
 Realign;
 Result    := Self;
 End;

 Function TNeoWidget.MinHeight(aV : Single) : TNeoWidget;
 Begin
 FMinHeight := aV;
 Realign;
 Result     := Self;
 End;

 Function TNeoWidget.MaxWidth(aV : Single) : TNeoWidget;
 Begin
 FMaxWidth := aV;
 Realign;
 Result    := Self;
 End;

 Function TNeoWidget.MaxHeight(aV: Single): TNeoWidget;
Begin
FMaxHeight := aV;
Result     := Self;
DoAlign;
End;

Function TNeoWidget.SubscribeMessage(const aCommand: String; aHandler: TNeoMessageHandler): TNeoWidget;
Begin
TNeoMessageBus.Current.Subscribe(aCommand, Self, aHandler);
Result := Self;
End;

Function TNeoWidget.UnsubscribeMessage(const aCommand: String): TNeoWidget;
Begin
TNeoMessageBus.Current.Unsubscribe(aCommand, Self);
Result := Self;
End;

Procedure TNeoWidget.PublishMessage(const aCommand: String; const aPayload: TValue);
Begin
TNeoMessageBus.Current.Publish(aCommand, aPayload);
End;

Procedure TNeoWidget.SendMessage(const aToFrame, aCommand: String; const aPayload: TValue);
Begin
TNeoMessageBus.Current.Publish(aToFrame + '.' + aCommand, aPayload);
End;

{ TNeoClickableWidget }

Constructor TNeoClickableWidget.Create;
Begin
Inherited Create;
FTouchControl := TNeoTouchControl.tcClick;
FIsDown       := False;
VSyncManager.Register(Self);
NeoUI.TouchManager.TouchManager.Subscribe(Self);
End;

Destructor TNeoClickableWidget.Destroy;
Begin
VSyncManager.UnRegister(Self);
NeoUI.TouchManager.TouchManager.Unsubscribe(Self);
Inherited;
End;

Procedure TNeoClickableWidget.VSync(const aTime, aDeltaTime : Double);
Var
   LDuration : Cardinal;
Begin
If Not FIsDown Then Exit;

LDuration := TThread.GetTickCount - FDownTime;
If LDuration > 600 Then
   Begin
   FIsDown := False;
   TThread.ForceQueue(Nil,
      Procedure
      Begin
      DoLongClick(FLastX, FLastY);
      End);
   End;
End;

Function TNeoClickableWidget.TouchControl : TNeoTouchControl;
Begin
Result := FTouchControl;
End;

Procedure TNeoClickableWidget.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
Begin
Case aType of
   TNeoTouchType.ttDown : MouseDown (TMouseButton.mbLeft, [], aX, aY);
   TNeoTouchType.ttMove : MouseMove ([], aX, aY);
   TNeoTouchType.ttUp   : MouseUp   (TMouseButton.mbLeft, [], aX, aY);
   TNeoTouchType.ttEnter: MouseEnter(aX, aY);
   TNeoTouchType.ttLeave: MouseLeave(aX, aY);
   TNeoTouchType.ttCancel:
      Begin
      FIsDown := False;
      End;
   End;
End;

Procedure TNeoClickableWidget.MouseDown(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Begin
FIsDown   := True;
FDownTime := TThread.GetTickCount;
FLastX    := aX;
FLastY    := aY;
If Assigned(FOnMouseDown) Then FOnMouseDown(Self, aButton, aShift, aX, aY);
End;

Procedure TNeoClickableWidget.MouseMove(Const aShift : TShiftState; Const aX, aY : Single);
Begin
If Assigned(FOnMouseMove) Then FOnMouseMove(Self, aShift, aX, aY);
End;

Procedure TNeoClickableWidget.MouseUp(Const aButton : TMouseButton; Const aShift : TShiftState; Const aX, aY : Single);
Var
   LDuration : Cardinal;
Begin
If Not FIsDown Then Exit;
FIsDown   := False;
LDuration := TThread.GetTickCount - FDownTime;

If Assigned(FOnMouseUp) Then FOnMouseUp(Self, aButton, aShift, aX, aY);

If LDuration < 600 Then
   DoClick(aX, aY);
End;

Procedure TNeoClickableWidget.MouseEnter(Const aX, aY  : Single);
Begin
If Assigned(FOnMouseEnter) Then FOnMouseEnter(Self);
End;

Procedure TNeoClickableWidget.MouseLeave(Const aX, aY  : Single);
Begin
If Assigned(FOnMouseLeave) Then FOnMouseLeave(Self);
End;

Procedure TNeoClickableWidget.DoClick(Const aX, aY : Single);
Var
   LFrame : INeoFrame;
   LObj   : TObject;
Begin
If FClickOpenFrame  <> ''  Then TNeoFrameManager.Current.Show(FClickOpenFrame)
Else If FClickOpenClass <> Nil Then TNeoFrameManager.Current.Show(TNeoFrameBaseClass(FClickOpenClass));

If FClickCloseFrame <> ''  Then TNeoFrameManager.Current.Hide(FClickCloseFrame)
Else If FClickCloseClass <> Nil Then TNeoFrameManager.Current.Hide(TNeoFrameBaseClass(FClickCloseClass));

If Assigned(FOnClick)     Then FOnClick(Self);
If Assigned(FOnClickProc) Then FOnClickProc(Self);

If FCommand <> '' Then
   Begin
   If FToFrame <> '' Then
      Begin
      { Mensagem Direcionada }
      LObj := Parent;
      While (LObj <> Nil) Do
         Begin
         If Supports(LObj, INeoFrame, LFrame) Then Break;
         If LObj Is TNeoCoreControl Then LObj := TNeoCoreControl(LObj).Parent
         Else LObj := Nil;
         End;

      If LFrame <> Nil Then
         Begin
         LFrame.SendMessage(FToFrame, FCommand, FPayload);
         End;
      End
   Else
      Begin
      { Broadcast }
      TNeoMessageBus.Current.Publish(FCommand, FPayload);
      End;
   End;
End;

Procedure TNeoClickableWidget.DoLongClick(Const aX, aY : Single);
Var
   LFrame : INeoFrame;
   LObj   : TObject;
Begin
If FLongOpenFrame  <> ''  Then TNeoFrameManager.Current.Show(FLongOpenFrame)
Else If FLongOpenClass <> Nil Then TNeoFrameManager.Current.Show(TNeoFrameBaseClass(FLongOpenClass));

If FLongCloseFrame <> ''  Then TNeoFrameManager.Current.Hide(FLongCloseFrame)
Else If FLongCloseClass <> Nil Then TNeoFrameManager.Current.Hide(TNeoFrameBaseClass(FLongCloseClass));

If Assigned(FOnLongClick)     Then FOnLongClick(Self);
If Assigned(FOnLongClickProc) Then FOnLongClickProc(Self);

If FLongCommand <> '' Then
   Begin
   If FLongToFrame <> '' Then
      Begin
      { Mensagem Direcionada }
      LObj := Parent;
      While (LObj <> Nil) Do
         Begin
         If Supports(LObj, INeoFrame, LFrame) Then Break;
         If LObj Is TNeoCoreControl Then LObj := TNeoCoreControl(LObj).Parent
         Else LObj := Nil;
         End;

      If LFrame <> Nil Then
         Begin
         LFrame.SendMessage(FLongToFrame, FLongCommand, FLongPayload);
         End;
      End
   Else
      Begin
      { Broadcast }
      TNeoMessageBus.Current.Publish(FLongCommand, FLongPayload);
      End;
   End;
End;

{ TNeoTouchControlPicker<T> }

Class Function TNeoTouchControlPicker<T>.Create(Const aApply : TProc<TNeoTouchControl>; Const aBack : T) : TNeoTouchControlPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoTouchControlPicker<T>.Pick(Const aValue : TNeoTouchControl) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoTouchControlPicker<T>.Click      : T; Begin Result := Pick(TNeoTouchControl.tcClick);      End;
Function TNeoTouchControlPicker<T>.Scroll     : T; Begin Result := Pick(TNeoTouchControl.tcScroll);     End;
Function TNeoTouchControlPicker<T>.Zoom       : T; Begin Result := Pick(TNeoTouchControl.tcZoom);       End;
Function TNeoTouchControlPicker<T>.ScrollZoom : T; Begin Result := Pick(TNeoTouchControl.tcScrollZoom); End;
Function TNeoTouchControlPicker<T>.Manual     : T; Begin Result := Pick(TNeoTouchControl.tcManual);     End;

Function TNeoClickableWidget.TouchMode : TNeoTouchControlPicker<TNeoClickableWidget>;
Begin
Result := TNeoTouchControlPicker<TNeoClickableWidget>.Create(
   Procedure(aValue : TNeoTouchControl)
   Begin
   FTouchControl := aValue;
   End, Self);
End;

Function TNeoClickableWidget.OnMouseDown(aV : TMouseEvent) : TNeoClickableWidget;
Begin
FOnMouseDown := aV;
Result       := Self;
End;

Function TNeoClickableWidget.OnMouseMove(aV : TMouseMoveEvent) : TNeoClickableWidget;
Begin
FOnMouseMove := aV;
Result       := Self;
End;

Function TNeoClickableWidget.OnMouseUp(aV : TMouseEvent) : TNeoClickableWidget;
Begin
FOnMouseUp := aV;
Result     := Self;
End;

Function TNeoClickableWidget.OnMouseEnter(aV : TNotifyEvent) : TNeoClickableWidget;
Begin
FOnMouseEnter := aV;
Result        := Self;
End;

Function TNeoClickableWidget.OnMouseLeave(aV : TNotifyEvent) : TNeoClickableWidget;
Begin
FOnMouseLeave := aV;
Result        := Self;
End;

Function TNeoClickableWidget.OnClick(aV : TNotifyEvent) : TNeoClickableWidget;
Begin
FOnClick := aV;
Result   := Self;
End;

Function TNeoClickableWidget.OnClick(aV : TProc<TObject>) : TNeoClickableWidget;
Begin
FOnClickProc := aV;
Result       := Self;
End;

Function TNeoClickableWidget.OnClick(aV : TProc) : TNeoClickableWidget;
Begin
Result       := Self;
FOnClickProc := Procedure(aSender : TObject)
                Begin
                aV();
                End;
End;

Function TNeoClickableWidget.OnLongClick(aV : TNotifyEvent) : TNeoClickableWidget;
Begin
FOnLongClick := aV;
Result       := Self;
End;

Function TNeoClickableWidget.OnLongClick(aV : TProc<TObject>) : TNeoClickableWidget;
Begin
FOnLongClickProc := aV;
Result           := Self;
End;

Function TNeoClickableWidget.OnLongClick(aV : TProc) : TNeoClickableWidget;
Begin
Result           := Self;
FOnLongClickProc := Procedure(aSender : TObject)
                    Begin
                    aV();
                    End;
End;

Function TNeoClickableWidget.ClickOpen(Const aName : String) : TNeoClickableWidget;
Begin
FClickOpenFrame := aName;
FClickOpenClass := Nil;
Result          := Self;
End;

Function TNeoClickableWidget.ClickOpen(aFrame : INeoFrame) : TNeoClickableWidget;
Begin
If Assigned(aFrame) Then
   Begin
   FClickOpenClass := TNeoFrameClass(aFrame.GetClassType);
   FClickOpenFrame := '';
   End;
Result := Self;
End;

Function TNeoClickableWidget.ClickOpen(aClass : TNeoFrameClass) : TNeoClickableWidget;
Begin
If Assigned(aClass) Then
   Begin
   FClickOpenClass := aClass;
   FClickOpenFrame := '';
   End;
Result := Self;
End;

Function TNeoClickableWidget.ClickClose(Const aName : String) : TNeoClickableWidget;
Begin
FClickCloseFrame := aName;
FClickCloseClass := Nil;
Result           := Self;
End;

Function TNeoClickableWidget.ClickClose(aFrame : INeoFrame) : TNeoClickableWidget;
Begin
If Assigned(aFrame) Then
   Begin
   FClickCloseClass := TNeoFrameClass(aFrame.GetClassType);
   FClickCloseFrame := '';
   End;
Result := Self;
End;

Function TNeoClickableWidget.ClickClose(aClass : TNeoFrameClass) : TNeoClickableWidget;
Begin
If Assigned(aClass) Then
   Begin
   FClickCloseClass := aClass;
   FClickCloseFrame := '';
   End;
Result := Self;
End;

Function TNeoClickableWidget.LongClickOpen(Const aName : String) : TNeoClickableWidget;
Begin
FLongOpenFrame := aName;
FLongOpenClass := Nil;
Result         := Self;
End;

Function TNeoClickableWidget.LongClickOpen(aFrame : INeoFrame) : TNeoClickableWidget;
Begin
If Assigned(aFrame) Then
   Begin
   FLongOpenClass := TNeoFrameClass(aFrame.GetClassType);
   FLongOpenFrame := '';
   End;
Result := Self;
End;

Function TNeoClickableWidget.LongClickOpen(aClass : TNeoFrameClass) : TNeoClickableWidget;
Begin
If Assigned(aClass) Then
   Begin
   FLongOpenClass := aClass;
   FLongOpenFrame := '';
   End;
Result := Self;
End;

Function TNeoClickableWidget.LongClickClose(Const aName : String) : TNeoClickableWidget;
Begin
FLongCloseFrame := aName;
FLongCloseClass := Nil;
Result          := Self;
End;

Function TNeoClickableWidget.LongClickClose(aFrame : INeoFrame) : TNeoClickableWidget;
Begin
If Assigned(aFrame) Then
   Begin
   FLongCloseClass := TNeoFrameClass(aFrame.GetClassType);
   FLongCloseFrame := '';
   End;
Result := Self;
End;

Function TNeoClickableWidget.LongClickClose(aClass : TNeoFrameClass) : TNeoClickableWidget;
Begin
If Assigned(aClass) Then
   Begin
   FLongCloseClass := aClass;
   FLongCloseFrame := '';
   End;
Result := Self;
End;

Function TNeoClickableWidget.SendMessageOnClick(const aToFrame, aCommand: String; const aPayload: TValue): TNeoClickableWidget;
Begin
FToFrame := aToFrame;
FCommand := aCommand;
FPayload := aPayload;
Result   := Self;
End;

Function TNeoClickableWidget.PublishMessageOnClick(const aCommand: String; const aPayload: TValue): TNeoClickableWidget;
Begin
FToFrame := '';
FCommand := aCommand;
FPayload := aPayload;
Result   := Self;
End;

Function TNeoClickableWidget.SendMessageOnLongClick(const aToFrame, aCommand: String; const aPayload: TValue): TNeoClickableWidget;
Begin
FLongToFrame := aToFrame;
FLongCommand := aCommand;
FLongPayload := aPayload;
Result       := Self;
End;

Function TNeoClickableWidget.PublishMessageOnLongClick(const aCommand: String; const aPayload: TValue): TNeoClickableWidget;
Begin
FLongToFrame := '';
FLongCommand := aCommand;
FLongPayload := aPayload;
Result       := Self;
End;

{ TNeoFocusedWidget }

Constructor TNeoFocusedWidget.Create;
Begin
Inherited;
FCanFocus := True;
FTabStop  := True;
FTabOrder := -1;
End;

procedure TNeoFocusedWidget.DoClick(const aX, aY: Single);
begin
inherited;
end;

Function TNeoFocusedWidget.GetFocused : Boolean;
Begin
Result := FFocused;
End;

Procedure TNeoFocusedWidget.SetFocus;
Begin
If Not FFocused Then
   Begin
   FFocused := True;
   If Assigned(FOnEnter)     Then FOnEnter(Self);
   If Assigned(FOnEnterProc) Then FOnEnterProc(Self);
   Invalidate(Self);
   End;
End;

Procedure TNeoFocusedWidget.KillFocus;
Begin
If FFocused Then
   Begin
   FFocused := False;
   If Assigned(FOnExit)     Then FOnExit(Self);
   If Assigned(FOnExitProc) Then FOnExitProc(Self);
   Invalidate(Self);
   End;
End;

Function TNeoFocusedWidget.CanFocus : Boolean;
Begin
Result := IsVisible And IsHitable And PropEnabled And FCanFocus;
End;

Function TNeoFocusedWidget.TabStop(Const aValue : Boolean) : TNeoFocusedWidget;
Begin
PropTabStop := aValue;
Result      := Self;
End;

Function TNeoFocusedWidget.TabOrder(Const aValue : Integer) : TNeoFocusedWidget;
Begin
PropTabOrder := aValue;
Result       := Self;
End;

Function TNeoFocusedWidget.CanFocus(Const aValue : Boolean) : TNeoFocusedWidget;
Begin
PropCanFocus := aValue;
Result       := Self;
End;

Function TNeoFocusedWidget.AncestorsVisible(aCtrl : TNeoCoreControl) : Boolean;
Var
   LParent : TObject;
Begin
Result := True;
If aCtrl = Nil Then Exit;
LParent := aCtrl.PropParent;
While (LParent <> Nil) And (LParent Is TNeoCoreControl) Do
   Begin
   If Not TNeoCoreControl(LParent).IsVisible Then
      Exit(False);
   LParent := TNeoCoreControl(LParent).PropParent;
   End;
End;

Procedure TNeoFocusedWidget.CollectFocusable(aNode : TNeoCoreControl; aList : TList<TNeoFocusedWidget>);
Var
   LChild : TNeoCoreControl;
   LKids  : TList<TNeoCoreControl>;
   LFocus  : TNeoFocusedWidget;
   LAccept : Boolean;
Begin
If (aNode = Nil) Or aNode.IsDestroying Or (Not aNode.IsVisible) Then Exit;
If aNode Is TNeoFocusedWidget Then
   Begin
   LFocus := TNeoFocusedWidget(aNode);
   { HitTest fica False enquanto o editor interno está aberto. Isso não tira o widget da tabulação. }
   LAccept := LFocus.PropCanFocus And LFocus.PropEnabled And LFocus.PropTabStop And AncestorsVisible(LFocus);
   If LAccept Then
      aList.Add(LFocus);
   End;
LKids := aNode.ChildrenList;
If LKids = Nil Then Exit;
For LChild In LKids Do
   CollectFocusable(LChild, aList);
End;

Procedure TNeoFocusedWidget.MoveFocus(aForward : Boolean);
Var
   LRoot  : TNeoCoreControl;
   LList  : TList<TNeoFocusedWidget>;
   LIndex : Integer;
   LStep  : Integer;
Begin
LRoot := Self;
While (LRoot.PropParent <> Nil) And (LRoot.PropParent Is TNeoCoreControl) Do
   LRoot := TNeoCoreControl(LRoot.PropParent);
LList := TList<TNeoFocusedWidget>.Create;
Try
   CollectFocusable(LRoot, LList);
   If LList.Count < 2 Then Exit;
   LList.Sort(
      TComparer<TNeoFocusedWidget>.Construct(
         Function(Const A, B : TNeoFocusedWidget) : Integer
         Var
            LRectA, LRectB : TRectF;
            LBandA, LBandB : Integer;
         Begin
         LRectA := A.AbsoluteRect;
         LRectB := B.AbsoluteRect;
         LBandA := Trunc(LRectA.Top / 32);
         LBandB := Trunc(LRectB.Top / 32);
         If LBandA < LBandB Then Exit(-1);
         If LBandA > LBandB Then Exit(1);
         If LRectA.Left < LRectB.Left Then Exit(-1);
         If LRectA.Left > LRectB.Left Then Exit(1);
         If LRectA.Top < LRectB.Top Then Exit(-1);
         If LRectA.Top > LRectB.Top Then Exit(1);
         Result := 0;
         End));
   LIndex := LList.IndexOf(Self);
   If LIndex < 0 Then Exit;
   If aForward Then LStep := 1 Else LStep := -1;
   LIndex := (LIndex + LStep + LList.Count) Mod LList.Count;
   TouchManager.SetFocus(LList[LIndex]);
Finally
   LList.Free;
End;
End;

Procedure TNeoFocusedWidget.FocusNext;
Begin
MoveFocus(True);
End;

Procedure TNeoFocusedWidget.FocusPrior;
Begin
MoveFocus(False);
End;

end.
