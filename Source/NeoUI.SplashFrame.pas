Unit NeoUI.SplashFrame;

Interface

Uses
   System.SysUtils, System.Classes, System.Rtti, System.Threading, System.SyncObjs,
   NeoUI.FrameBase, NeoUI.PubSub, NeoUI.Interfaces;

Type
   TNeoLoadProgressEvent = Procedure(Sender: TObject; const aTotal, aCurrent: Integer) Of Object;

   TNeoSplashFrame = Class(TNeoFrameBase)
   Private
      FOnLoadProgress : TNeoLoadProgressEvent;
      FOnCreateStart  : TNotifyEvent;
      FOnCreateEnd    : TNotifyEvent;
      FAutoStart      : Boolean;
      FCloseOnFinish  : Boolean;
      FCanStart       : Boolean;
      FCanClose       : Boolean;
      FWaitingStart   : Integer;
      FWaitingClose   : Integer;
      FStartEvent     : TEvent;
      FCloseEvent     : TEvent;
      Procedure SetAutoStart(Const aValue : Boolean);
      Procedure SetCloseOnFinish(Const aValue : Boolean);
   Public
      Constructor Create; Override;
      Destructor Destroy; Override;
      Function  CanStart : Boolean;
      Function  CanClose : Boolean;
      Procedure StartFrames;
      Procedure CloseSplash;
      Procedure WaitUntilCanStart;
      Procedure WaitUntilCanClose;
      Procedure NotifyCreateStart;
      Procedure NotifyCreateEnd;
   Published
      Property AutoStart      : Boolean Read FAutoStart Write SetAutoStart Default True;
      Property CloseOnFinish  : Boolean Read FCloseOnFinish Write SetCloseOnFinish Default True;
      Property OnLoadProgress : TNeoLoadProgressEvent Read FOnLoadProgress Write FOnLoadProgress;
      Property OnCreateStart  : TNotifyEvent Read FOnCreateStart Write FOnCreateStart;
      Property OnCreateEnd    : TNotifyEvent Read FOnCreateEnd Write FOnCreateEnd;
   End;

Implementation

{ TNeoSplashFrame }

Constructor TNeoSplashFrame.Create;
Begin
Inherited Create;
FAutoStart     := True;
FCloseOnFinish := True;
FCanStart      := True;
FCanClose      := True;
FStartEvent    := TEvent.Create(Nil, True, False, '');
FCloseEvent    := TEvent.Create(Nil, True, False, '');

TNeoMessageBus.Current.Subscribe('FRAME_CREATION_PROGRESS', Self,
   Procedure(aMsg : INeoMessage)
   Var
      LProgresso : TArray<Integer>;
      LTotal     : Integer;
      LAtual     : Integer;
   Begin
   If Assigned(FOnLoadProgress) Then
      Begin
      LProgresso := aMsg.Payload.AsType<TArray<Integer>>;
      LTotal     := LProgresso[0];
      LAtual     := LProgresso[1];

      TThread.Synchronize(Nil,
         Procedure
         Begin
         If Assigned(FOnLoadProgress) Then
            FOnLoadProgress(Self, LTotal, LAtual);
         End);
      End;
   End);
End;

Destructor TNeoSplashFrame.Destroy;
Begin
TNeoMessageBus.Current.Unsubscribe('FRAME_CREATION_PROGRESS', Self);
FCanStart := True;
FCanClose := True;
If Assigned(FStartEvent) Then FStartEvent.SetEvent;
If Assigned(FCloseEvent) Then FCloseEvent.SetEvent;
While (FWaitingStart > 0) Or (FWaitingClose > 0) Do
   Sleep(1);
FStartEvent.Free;
FCloseEvent.Free;
Inherited Destroy;
End;

Function TNeoSplashFrame.CanStart : Boolean;
Begin
Result := FCanStart;
End;

Function TNeoSplashFrame.CanClose : Boolean;
Begin
Result := FCanClose;
End;

Procedure TNeoSplashFrame.SetAutoStart(Const aValue : Boolean);
Begin
FAutoStart := aValue;
FCanStart  := aValue;
If aValue Then
   FStartEvent.SetEvent
Else
   FStartEvent.ResetEvent;
End;

Procedure TNeoSplashFrame.SetCloseOnFinish(Const aValue : Boolean);
Begin
FCloseOnFinish := aValue;
FCanClose      := aValue;
If aValue Then
   FCloseEvent.SetEvent
Else
   FCloseEvent.ResetEvent;
End;

Procedure TNeoSplashFrame.StartFrames;
Begin
FCanStart := True;
FStartEvent.SetEvent;
End;

Procedure TNeoSplashFrame.CloseSplash;
Begin
FCanClose := True;
FCloseEvent.SetEvent;
End;

Procedure TNeoSplashFrame.WaitUntilCanStart;
Begin
TInterlocked.Increment(FWaitingStart);
If FCanStart Then
   Begin
   TInterlocked.Decrement(FWaitingStart);
   Exit;
   End;
FStartEvent.WaitFor(INFINITE);
TInterlocked.Decrement(FWaitingStart);
End;

Procedure TNeoSplashFrame.WaitUntilCanClose;
Begin
TInterlocked.Increment(FWaitingClose);
If FCanClose Then
   Begin
   TInterlocked.Decrement(FWaitingClose);
   Exit;
   End;
FCloseEvent.WaitFor(INFINITE);
TInterlocked.Decrement(FWaitingClose);
End;

Procedure TNeoSplashFrame.NotifyCreateStart;
Begin
If Assigned(FOnCreateStart) Then
   FOnCreateStart(Self);
End;

Procedure TNeoSplashFrame.NotifyCreateEnd;
Begin
If Assigned(FOnCreateEnd) Then
   FOnCreateEnd(Self);
End;

End.
