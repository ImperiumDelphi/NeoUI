unit NeoUI.VSync;

interface

uses
   System.Classes,
   System.Generics.Collections,
   System.SyncObjs,
   System.SysUtils;

type
   INeoVSync = Interface
      ['{6F2A1E7A-3B6D-4C91-A9D4-E3C5B1C2A7B0}']
      Procedure VSync(const aTime, aDeltaTime : Double);
      End;

   TNeoDelayedTask = record
      Task   : TProc;
      Cycles : Integer;
   end;

   TNeoVSyncManager = Class
   Private
      FSubscribers : TArray<INeoVSync>;
      FSnapshot    : TArray<INeoVSync>;
      FCount       : Integer;
      FRenderer    : INeoVSync;
      FLock        : TCriticalSection;
      { Fila de Tarefas (Double Buffered) }
      FTaskLock    : TCriticalSection;
      FDelayedTasks: TList<TNeoDelayedTask>;
      FPendingTasks: TArray<TProc>;
      FPendingCount: Integer;
      FRenderTasks : TArray<TProc>;
      FRenderCount : Integer;
      FIsRunning   : Boolean;
      FPaused      : Boolean;
      Procedure CheckHardwareVSync;
      Class Var
         FInstance : TNeoVSyncManager;
   Protected
      Constructor Create;
   Public
      Destructor Destroy; override;
      Class Function GetInstance : TNeoVSyncManager;
      Procedure Register(const aSubscriber : INeoVSync);
      Procedure UnRegister(const aSubscriber : INeoVSync);
      Procedure SetRenderer(const aRenderer: INeoVSync);
      Procedure RemoveRenderer(const aRenderer: INeoVSync);
      Procedure PostTask(const aTask : TProc); overload;
      Procedure PostTask(const aTask : TProc; const aCycles : Integer); overload;
      Procedure DoTick(const aTime, aDeltaTime : Double);
      Procedure Pause;
      Procedure Resume;
      Procedure FlushPendingTasks;
      Property IsRunning : Boolean Read FIsRunning Write FIsRunning;
      Property IsPaused  : Boolean Read FPaused;
   End;

Function VSyncManager : TNeoVSyncManager;

implementation

uses
   {$IF DEFINED(MSWINDOWS)}
   NeoUI.VSync.Windows,
   {$ELSEIF DEFINED(ANDROID)}
   NeoUI.VSync.Android,
   {$ELSEIF DEFINED(IOS)}
   NeoUI.VSync.iOS,
   {$ELSEIF DEFINED(MACOS)}
   NeoUI.VSync.Mac,
   {$ENDIF}
   System.Diagnostics,
   FMX.Types;

Function VSyncManager : TNeoVSyncManager;
Begin
Result := TNeoVSyncManager.GetInstance;
End;

{ TNeoVSyncManager }

Constructor TNeoVSyncManager.Create;
Begin
Inherited Create;
SetLength(FSubscribers, 500);
FCount       := 0;
FLock        := TCriticalSection.Create;
FTaskLock    := TCriticalSection.Create;
SetLength(FPendingTasks, 100);
SetLength(FRenderTasks, 100);
FPendingCount := 0;
FRenderCount  := 0;
FDelayedTasks := TList<TNeoDelayedTask>.Create;
FIsRunning    := False;
End;

Destructor TNeoVSyncManager.Destroy;
Begin
Pause;
FlushPendingTasks;
SetLength(FSubscribers, 0);
FCount := 0;
SetLength(FPendingTasks, 0);
SetLength(FRenderTasks, 0);
FreeAndNil(FLock);
FreeAndNil(FTaskLock);
FreeAndNil(FDelayedTasks);
Inherited Destroy;
End;

Class Function TNeoVSyncManager.GetInstance : TNeoVSyncManager;
Begin
If FInstance = Nil Then
   Begin
   FInstance := TNeoVSyncManager.Create;
   End;
Result := FInstance;
End;

Procedure TNeoVSyncManager.CheckHardwareVSync;
Begin
// Liga o pulso da OS se pelo menos 1 subscriber ou o renderer estiverem vivos
If (FCount > 0) Or (FRenderer <> Nil) Then
   Begin
   If Not FIsRunning Then
      Begin
      FIsRunning := True;
      {$IF DEFINED(MSWINDOWS)} StartWindowsVSync; {$ENDIF}
      {$IF DEFINED(ANDROID)}   StartAndroidVSync; {$ENDIF}
      {$IF DEFINED(IOS)}       StartiOSVSync;     {$ENDIF}
      {$IF DEFINED(MACOS) AND NOT DEFINED(IOS)} StartMacVSync; {$ENDIF}
      End;
   End
Else
   Begin
   If FIsRunning Then
      Begin
      FIsRunning := False;
      {$IF DEFINED(MSWINDOWS)} StopWindowsVSync; {$ENDIF}
      {$IF DEFINED(ANDROID)}   StopAndroidVSync; {$ENDIF}
      {$IF DEFINED(IOS)}       StopiOSVSync;     {$ENDIF}
      {$IF DEFINED(MACOS) AND NOT DEFINED(IOS)} StopMacVSync; {$ENDIF}
      End;
   End;
End;

Procedure TNeoVSyncManager.Register(const aSubscriber : INeoVSync);
Var
   i : Integer;
Begin
FLock.Enter;
Try
   For i := 0 To FCount - 1 Do
      If FSubscribers[i] = aSubscriber Then Exit;
   If FCount >= Length(FSubscribers) Then
      SetLength(FSubscribers, Length(FSubscribers) + 200);
   FSubscribers[FCount] := aSubscriber;
   Inc(FCount);
   CheckHardwareVSync;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoVSyncManager.UnRegister(const aSubscriber : INeoVSync);
Var
   i, j : Integer;
Begin
FLock.Enter;
Try
   For i := 0 To FCount - 1 Do
      Begin
      If FSubscribers[i] = aSubscriber Then
         Begin
         For j := i To FCount - 2 Do
            FSubscribers[j] := FSubscribers[j + 1];
         Dec(FCount);
         FSubscribers[FCount] := Nil; // Liberação imediata da Interface COM fantasma para impedir AccessViolation no Register
         Break;
         End;
      End;
   CheckHardwareVSync;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoVSyncManager.SetRenderer(const aRenderer: INeoVSync);
Begin
FLock.Enter;
Try
   FRenderer := aRenderer;
   CheckHardwareVSync;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoVSyncManager.RemoveRenderer(const aRenderer: INeoVSync);
Begin
FLock.Enter;
Try
   If FRenderer = aRenderer Then FRenderer := Nil;
   CheckHardwareVSync;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoVSyncManager.PostTask(const aTask : TProc);
Begin
PostTask(aTask, 1);
End;

Procedure TNeoVSyncManager.PostTask(const aTask: TProc; const aCycles: Integer);
Var
   LTaskRecord : TNeoDelayedTask;
Begin
If Not Assigned(aTask) Then Exit;

FTaskLock.Enter;
Try
   If aCycles <= 1 Then
      Begin
      If FPendingCount >= Length(FPendingTasks) Then
         SetLength(FPendingTasks, Length(FPendingTasks) + 100);
      FPendingTasks[FPendingCount] := aTask;
      Inc(FPendingCount);
      End
   Else
      Begin
      LTaskRecord.Task   := aTask;
      LTaskRecord.Cycles := aCycles;
      FDelayedTasks.Add(LTaskRecord);
      End;
Finally
   FTaskLock.Leave;
   End;
End;

Procedure TNeoVSyncManager.Pause;
Begin
If FPaused Then Exit;
FPaused := True;
{ Para o ticker de hardware imediatamente — sem acumular fila }
FLock.Enter;
Try
   If FIsRunning Then
      Begin
      FIsRunning := False;
      {$IF DEFINED(MSWINDOWS)} StopWindowsVSync; {$ENDIF}
      {$IF DEFINED(ANDROID)}   StopAndroidVSync; {$ENDIF}
      {$IF DEFINED(IOS)}       StopiOSVSync;     {$ENDIF}
      {$IF DEFINED(MACOS) AND NOT DEFINED(IOS)} StopMacVSync; {$ENDIF}
      End;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoVSyncManager.Resume;
Begin
If Not FPaused Then Exit;
FPaused := False;
{ Religa o ticker — CheckHardwareVSync decide se há subscribers/renderer ativos }
CheckHardwareVSync;
End;

Procedure TNeoVSyncManager.FlushPendingTasks;
Var
   Li        : Integer;
   LTask     : TProc;
   LDelayed  : TNeoDelayedTask;
Begin
FTaskLock.Enter;
Try
   For Li := FDelayedTasks.Count - 1 Downto 0 Do
      Begin
      LDelayed := FDelayedTasks[Li];
      If FPendingCount >= Length(FPendingTasks) Then
         SetLength(FPendingTasks, Length(FPendingTasks) + 100);
      FPendingTasks[FPendingCount] := LDelayed.Task;
      Inc(FPendingCount);
      FDelayedTasks.Delete(Li);
      End;
Finally
   FTaskLock.Leave;
   End;

If FPendingCount > 0 Then
   Begin
   FTaskLock.Enter;
   Try
      If FRenderCount + FPendingCount > Length(FRenderTasks) Then
         SetLength(FRenderTasks, Length(FRenderTasks) + FPendingCount + 100);
      For Li := 0 To FPendingCount - 1 Do
         Begin
         FRenderTasks[FRenderCount] := FPendingTasks[Li];
         FPendingTasks[Li]          := Nil;
         Inc(FRenderCount);
         End;
      FPendingCount := 0;
   Finally
      FTaskLock.Leave;
      End;
   End;

For Li := 0 To FRenderCount - 1 Do
   Begin
   LTask := FRenderTasks[Li];
   FRenderTasks[Li] := Nil;
   Try
      If Assigned(LTask) Then LTask();
   Except
      End;
   End;
FRenderCount := 0;
End;

Procedure TNeoVSyncManager.DoTick(const aTime, aDeltaTime : Double);
Var
   Li             : Integer;
   LSubscriber    : INeoVSync;
   LRenderer      : INeoVSync;
   LTask          : TProc;
   LTaskRecord    : TNeoDelayedTask;
   LSnapshotCount : Integer;
Begin
If FDelayedTasks.Count > 0 Then
   Begin
   FTaskLock.Enter;
   Try
      For Li := FDelayedTasks.Count - 1 Downto 0 Do
         Begin
         LTaskRecord := FDelayedTasks[Li];
         Dec(LTaskRecord.Cycles);
         If LTaskRecord.Cycles <= 1 Then
            Begin
            If FPendingCount >= Length(FPendingTasks) Then
               SetLength(FPendingTasks, Length(FPendingTasks) + 100);
            FPendingTasks[FPendingCount] := LTaskRecord.Task;
            Inc(FPendingCount);
            FDelayedTasks.Delete(Li);
            End
         Else
            FDelayedTasks[Li] := LTaskRecord;
         End;
   Finally
      FTaskLock.Leave;
      End;
   End;

If FPendingCount > 0 Then
   Begin
   FTaskLock.Enter;
   Try
      If FRenderCount + FPendingCount > Length(FRenderTasks) Then
         SetLength(FRenderTasks, Length(FRenderTasks) + FPendingCount + 100);
      For Li := 0 To FPendingCount - 1 Do
         Begin
         FRenderTasks[FRenderCount] := FPendingTasks[Li];
         FPendingTasks[Li]          := Nil;
         Inc(FRenderCount);
         End;
      FPendingCount := 0;
   Finally
      FTaskLock.Leave;
      End;
   End;
If FRenderCount > 0 Then
   Begin
   For Li := 0 To FRenderCount - 1 Do
      Begin
      LTask := FRenderTasks[Li];
      FRenderTasks[Li] := Nil;
      Try
         If Assigned(LTask) Then LTask();
      Except
         // Silencia erros em tarefas do sistema (como Free tardio) para não travar o loop de animação
         End;
      End;
   FRenderCount := 0;
   End;

// Snapshot dos subscribers antes de iterar utilizando buffer persistente.
// Evita memory allocation (SetLength) no loop principal de VSync.
FLock.Enter;
Try
   LSnapshotCount := FCount;
   If Length(FSnapshot) < LSnapshotCount Then
      SetLength(FSnapshot, LSnapshotCount + 50); // Cresce com folga
   For Li := 0 To LSnapshotCount - 1 Do
      FSnapshot[Li] := FSubscribers[Li];
Finally
   FLock.Leave;
   End;

For Li := 0 To LSnapshotCount - 1 Do
   Begin
   LSubscriber := FSnapshot[Li];
   FSnapshot[Li] := Nil;           // Libera referência do buffer imediatamente
   If LSubscriber <> Nil Then
      Begin
      LSubscriber.VSync(aTime, aDeltaTime);
      LSubscriber := Nil;          // Zera antes do próximo ciclo — nunca ponteiro dangling
      End;
   End;

LRenderer := FRenderer;
If LRenderer <> Nil Then
   LRenderer.VSync(aTime, aDeltaTime);
End;

Initialization

Finalization
If TNeoVSyncManager.FInstance <> Nil Then
   Begin
   FreeAndNil(TNeoVSyncManager.FInstance);
   End;

end.
