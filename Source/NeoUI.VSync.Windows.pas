unit NeoUI.VSync.Windows;

interface

{$IFDEF MSWINDOWS}
Procedure StartWindowsVSync;
Procedure StopWindowsVSync;
{$ENDIF}

implementation

{$IFDEF MSWINDOWS}
uses
   Winapi.Windows, System.Classes, System.SysUtils, System.Diagnostics, System.SyncObjs, NeoUI.VSync;

Const
   ISVSyncFrameMs     = 16;
   ISVSyncStopWaitMs  = 2000;

type
   TNeoWindowsVSyncThread = Class(TThread)
   Private
      FStopwatch        : TStopwatch;
      FLastTime         : Double;
      FPendingNewTime   : Double;
      FPendingDeltaTime : Double;
      FTickPending      : Integer;
      FStopEvent        : THandle;
      Procedure SignalStop;
      Procedure DispatchTick;
   Protected
      Procedure Execute; override;
   Public
      Constructor Create;
      Destructor Destroy; override;
   End;

Var
   LVSyncThread : TNeoWindowsVSyncThread;

{ TNeoWindowsVSyncThread }

Constructor TNeoWindowsVSyncThread.Create;
Begin
Inherited Create(False);
FreeOnTerminate := False;
FTickPending    := 0;
{$Warnings Off}
Priority        := TThreadPriority.tpTimeCritical;
{$Warnings On}
FStopwatch      := TStopwatch.StartNew;
FLastTime       := 0;
FStopEvent      := CreateEvent(Nil, True, False, Nil);
End;

Destructor TNeoWindowsVSyncThread.Destroy;
Begin
SignalStop;
If FStopEvent <> 0 Then
   Begin
   CloseHandle(FStopEvent);
   FStopEvent := 0;
   End;
Inherited;
End;

Procedure TNeoWindowsVSyncThread.SignalStop;
Begin
If FStopEvent <> 0 Then
   SetEvent(FStopEvent);
End;

Procedure TNeoWindowsVSyncThread.DispatchTick;
Begin
Try
   If (LVSyncThread = Self) And (Not Terminated) Then
      TNeoVSyncManager.GetInstance.DoTick(FPendingNewTime, FPendingDeltaTime);
Finally
   FTickPending := 0;
   End;
End;

Procedure TNeoWindowsVSyncThread.Execute;
Var
   LNewTime   : Double;
   LDeltaTime : Double;
   LWait      : DWORD;
Begin
While Not Terminated Do
   Begin
   { Intervalo fixo — não usar DwmFlush no loop (pode bloquear segundos no shutdown) }
   LWait := WaitForSingleObject(FStopEvent, ISVSyncFrameMs);
   If (LWait = WAIT_OBJECT_0) Or Terminated Then
      Break;

   LNewTime   := FStopwatch.Elapsed.TotalSeconds;
   LDeltaTime := LNewTime - FLastTime;
   FLastTime  := LNewTime;

   If TInterlocked.CompareExchange(FTickPending, 1, 0) = 0 Then
      Begin
      FPendingNewTime   := LNewTime;
      FPendingDeltaTime := LDeltaTime;
      TThread.Queue(Self, DispatchTick);
      End;
   End;
End;

Procedure StartWindowsVSync;
Begin
If LVSyncThread = Nil Then
   LVSyncThread := TNeoWindowsVSyncThread.Create;
End;

Procedure StopWindowsVSync;
Var
   LThread : TNeoWindowsVSyncThread;
   LStart  : Cardinal;
Begin
LThread := LVSyncThread;
If LThread = Nil Then Exit;

LVSyncThread := Nil;
LThread.Terminate;
LThread.SignalStop;
LStart := TThread.GetTickCount;
While (Not LThread.Finished) And (TThread.GetTickCount - LStart < ISVSyncStopWaitMs) Do
   Sleep(10);
TThread.RemoveQueuedEvents(LThread);
FreeAndNil(LThread);
End;

Initialization
Finalization
StopWindowsVSync;
{$ENDIF}

end.
