{*******************************************************************************
  ISFramework - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  https://github.com/ImperiumDelphi
  https://imperiumdelphi.wordpress.com
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.Threads;

interface

Uses
   FMX.Types,
   System.Math,
   System.Classes,
   System.SyncObjs,
   System.SysUtils,
   System.Generics.Collections;

Const

   ISMaxThreads : Integer = 24;

Type

   TNeoThread = Class(TThread)
      Private
         FStart     : TEvent;
         FAction    : TProc;
         FFinaly    : TProc;
         FException : TProc<Exception>;
         FNext      : TProc;
         FInUse     : Boolean;
         FId        : String;
      Protected
         Procedure Execute; Override;
      Public
         Constructor Create;
         Destructor Destroy; Override;
         Procedure StartThread;
         Function SetAction   (aValue : TProc)            : TNeoThread;
         Function SetException(aValue : TProc<Exception>) : TNeoThread;
         Function SetFinaly   (aValue : TProc)            : TNeoThread;
         Function SetNext     (aValue : TProc)            : TNeoThread;
         Function SetId       (aValue : String)           : TNeoThread;
         Property Id        : String  Read FId        Write FId;
         Property InUse     : Boolean Read FInUse;
      End;

   TThreadGroup = Record
      GroupID    : String;
      MaxThreads : Integer;
      Running    : Integer;
   End;

   TNeoThreads = Class
      Private
         Type
            TProcs = Record
               FId        : String;
               FGroupID   : String;
               FAction    : Tproc;
               FFinaly    : TProc;
               FException : TProc<Exception>;
               End;
      Private
         Class Var
            FThreads        : TArray<TNeoThread>;
            FQueue          : TList <TProcs>;
            FOnAllTerminate : TProc;
            FGroups         : TList<TThreadGroup>;
            FDestroying     : Boolean;
            FTerminated     : Boolean;
         Class Procedure StartThread; Overload;
         Class Procedure StartThread(aQueue : TProcs); Overload;
         Class Function CanStartGroupTask(aGroupID: String): Boolean;
         Class Procedure IncrementGroupCount(aGroupID: String);
         Class Procedure DecrementGroupCount(aGroupID: String);
      Public
         Class Constructor Create;
         Class Destructor Destroy;
         Class Procedure AddTask(aId: String; aAction : TProc); Overload;
         Class Procedure AddTask(aId: String; aAction : TProc; aException : TProc<Exception>); Overload;
         Class Procedure AddTask(aId: String; aAction, aFinaly : TProc); Overload;
         Class Procedure AddTask(aId: String; aAction, aFinaly : TProc; aException : TProc<Exception>); Overload;
         Class Procedure AddTask(aGroupID, aId: String; aAction : TProc); Overload;
         Class Procedure AddTask(aGroupID, aId: String; aAction : TProc; aException : TProc<Exception>); Overload;
         Class Procedure AddTask(aGroupID, aId: String; aAction, aFinaly : TProc); Overload;
         Class Procedure AddTask(aGroupID, aId: String; aAction, aFinaly : TProc; aException : TProc<Exception>); Overload;
         Class Procedure RegisterGroup(aGroupID: String; aMaxThreads: Integer);
         Class Procedure RemoveTask(aID : String);
         Class Function GetThreadsCount: Integer;
         Class Function GetGroupRunningCount(aGroupID: String): Integer;
         Class Procedure OnAllTerminate(aValue : TProc);
         Class Procedure PrepareShutdown;
         { O expert fecha um form e dispara PrepareShutdown, mas o IDE continua.
           Volta a aceitar tarefas enquanto as threads ainda existem. }
         Class Procedure Resume;
      End;


implementation

Uses
   FMX.Dialogs,
   System.Diagnostics;

{ TNeoThread }

constructor TNeoThread.Create;
begin
FreeOnTerminate := False;
FInUse          := False;
FStart          := TEvent.Create(nil, True, False, '');
FFinaly         := Procedure Begin End;
FException      := Procedure(E : Exception) Begin End;
FAction         := Procedure Begin End;
inherited Create(False);
end;

destructor TNeoThread.Destroy;
begin
FStart.Free;
inherited;
end;

procedure TNeoThread.StartThread;
begin
FInUse := True;
FStart.SetEvent;
end;

procedure TNeoThread.Execute;
begin
inherited;
While Not Terminated Do
   Begin
   FStart.WaitFor(INFINITE);
   If Not Terminated Then
      Begin
      Try
         FAction;
         FFinaly;
      Except
         On E : Exception Do
            Begin
            FException(E);
            End;
         End;
      End;
   FStart.ResetEvent;
   FInUse := False;
   If Not Terminated Then FNext;
   End;
end;

function TNeoThread.SetAction(aValue: TProc): TNeoThread;
begin
Result  := Self;
FAction := aValue;
end;

function TNeoThread.SetException(aValue: TProc<Exception>): TNeoThread;
begin
Result     := Self;
FException := aValue;
end;

function TNeoThread.SetFinaly(aValue: TProc): TNeoThread;
begin
Result  := Self;
FFinaly := aValue;
end;

function TNeoThread.SetId(aValue: String): TNeoThread;
begin
Result := Self;
FId    := aValue;
end;

function TNeoThread.SetNext(aValue: TProc): TNeoThread;
begin
Result := Self;
FNext  := aValue;
end;

{ TNeoThreads }

Class constructor TNeoThreads.Create;
Var
   i : Integer;
begin
SetLength(FThreads, ISMaxThreads);
FQueue          := TList<TProcs>.Create;
FGroups         := TList<TThreadGroup>.Create;
FOnAllTerminate := Procedure Begin End;
FDestroying     := False;
For i := 0 To ISMaxThreads-1 Do
   Begin
   FThreads[i] := TNeoThread
      .Create
      .SetNext(
         Procedure
         Begin
         StartThread;
         End);
   End;
end;

Class Procedure TNeoThreads.Resume;
Begin
If FTerminated Then Exit;
FDestroying := False;
End;

Class Procedure TNeoThreads.PrepareShutdown;
Begin
If FDestroying Then Exit;
FDestroying := True;
TMonitor.Enter(FQueue);
Try
   FQueue.Clear;
Finally
   TMonitor.Exit(FQueue);
   End;
End;

Class destructor TNeoThreads.Destroy;
Var
   i : Integer;
   LStopwatch : TStopwatch;
begin
FTerminated := True;
PrepareShutdown;
FOnAllTerminate := Procedure Begin End;
For i := 0 To ISMaxThreads-1 do
   Begin
   If FThreads[i] <> Nil Then
      Begin
      FThreads[i].Terminate;
      FThreads[i].FStart.SetEvent;
      End;
   End;
For i := 0 To ISMaxThreads-1 do
   Begin
   If FThreads[i] <> Nil Then
      Begin
      LStopwatch := TStopwatch.StartNew;
      While (Not FThreads[i].Finished) And (LStopwatch.ElapsedMilliseconds < 300) Do
         Sleep(1);
      If FThreads[i].Finished Then
         FreeAndNil(FThreads[i])
      Else
         FThreads[i] := Nil;
      End;
   End;
FGroups.Free;
FQueue.Free;
end;

Class Procedure TNeoThreads.RegisterGroup(aGroupID: String; aMaxThreads: Integer);
Var
   LGroup : TThreadGroup;
   i      : Integer;
begin
TMonitor.Enter(FGroups);
Try
   For i := 0 To FGroups.Count-1 Do
      if FGroups[i].GroupID = aGroupID then
         Begin
         LGroup := FGroups[i];
         LGroup.MaxThreads := aMaxThreads;
         FGroups[i] := LGroup;
         Exit;
         End;

   LGroup.GroupID := aGroupID;
   LGroup.MaxThreads := aMaxThreads;
   LGroup.Running := 0;
   FGroups.Add(LGroup);
Finally
   TMonitor.Exit(FGroups);
   End;
end;

Class Function TNeoThreads.GetGroupRunningCount(aGroupID: String): Integer;
Var
   i : Integer;
begin
Result := 0;
TMonitor.Enter(FGroups);
Try
   For i := 0 To FGroups.Count-1 Do
      if FGroups[i].GroupID = aGroupID then
         Begin
         Result := FGroups[i].Running;
         Exit;
         End;
Finally
   TMonitor.Exit(FGroups);
   End;
end;

Class Function TNeoThreads.CanStartGroupTask(aGroupID: String): Boolean;
Var
   i : Integer;
begin
Result := True;
if aGroupID.IsEmpty then Exit;
TMonitor.Enter(FGroups);
Try
   For i := 0 To FGroups.Count-1 Do
      if FGroups[i].GroupID = aGroupID then
         Begin
         Result := FGroups[i].Running < FGroups[i].MaxThreads;
         Exit;
         End;
Finally
   TMonitor.Exit(FGroups);
   End;
end;

Class Procedure TNeoThreads.IncrementGroupCount(aGroupID: String);
Var
   i : Integer;
   LGroup : TThreadGroup;
begin
if aGroupID.IsEmpty then Exit;

TMonitor.Enter(FGroups);
Try
   For i := 0 To FGroups.Count-1 Do
      if FGroups[i].GroupID = aGroupID then
         Begin
         LGroup := FGroups[i];
         LGroup.Running := LGroup.Running + 1;
         FGroups[i] := LGroup;
         Exit;
         End;
Finally
   TMonitor.Exit(FGroups);
End;
end;

Class Procedure TNeoThreads.DecrementGroupCount(aGroupID: String);
Var
   i : Integer;
   LGroup : TThreadGroup;
begin
if aGroupID.IsEmpty then Exit;

TMonitor.Enter(FGroups);
Try
   For i := 0 To FGroups.Count-1 Do
      if FGroups[i].GroupID = aGroupID then
         Begin
         LGroup := FGroups[i];
         LGroup.Running := Max(0, LGroup.Running - 1);
         FGroups[i] := LGroup;
         Exit;
         End;
Finally
   TMonitor.Exit(FGroups);
End;
end;


Class function TNeoThreads.GetThreadsCount: Integer;
Var
   i : Integer;
begin
Result := 0;
For i := 0 To Length(FThreads) -1 Do
   If FThreads[i].InUse Then
      Inc(Result);
end;

class procedure TNeoThreads.OnAllTerminate(aValue: TProc);
begin
FOnAllTerminate := aValue;
end;

Class procedure TNeoThreads.StartThread;
Var
   i : Integer;
begin
If FDestroying Then Exit;
TMonitor.Enter(FQueue);
If FQueue.Count > 0 Then
   For i := 0 To Length(FThreads) -1 Do
      If Not FThreads[i].InUse Then
         Begin
         FThreads[i]
            .SetId       (FQueue[0].FId)
            .SetAction   (FQueue[0].FAction)
            .SetFinaly   (FQueue[0].FFinaly)
            .SetException(FQueue[0].FException)
            .StartThread;
         FQueue.Delete(0);
         Break;
         End;
TMonitor.Exit(FQueue);
If GetThreadsCount = 0 Then
   FOnAllTerminate;
end;

class procedure TNeoThreads.StartThread(aQueue : TProcs);
Var
   i        : Integer;
   LOk      : Boolean;
   LGroupID : String;
   LFinaly  : TProc;
begin
if Not CanStartGroupTask(aQueue.FGroupID) then
   Begin
   TMonitor.Enter(FQueue);
   FQueue.Add(aQueue);
   TMonitor.Exit(FQueue);
   Exit;
   End;
LGroupID := aQueue.FGroupID;
LFinaly  := aQueue.FFinaly;
LOk      := False;
For i := 0 To Length(FThreads) -1 Do
   If Not FThreads[i].InUse Then
      Begin
      IncrementGroupCount(LGroupID);
      FThreads[i]
         .SetId       (aQueue.FId)
         .SetAction   (aQueue.FAction)
         .SetFinaly   (
            Procedure
            Begin
            LFinaly;
            // Decrement group counter when task finishes
            DecrementGroupCount(LGroupID);
            End)
         .SetException(aQueue.FException)
         .StartThread;
      LOk := True;
      Break;
      End;
If Not LOk Then
   Begin
   TMonitor.Enter(FQueue);
   FQueue.Add(aQueue);
   TMonitor.Exit(FQueue);
   End;
end;

Class procedure TNeoThreads.AddTask(aId: String; aAction, aFinaly: TProc; aException: TProc<Exception>);
Var
   LQueue : TProcs;
begin
LQueue.FId        := aID;
LQueue.FAction    := aAction;
LQueue.FFinaly    := aFinaly;
LQueue.FException := aException;
StartThread(LQueue);
end;

Class procedure TNeoThreads.AddTask(aId: String; aAction: TProc; aException: TProc<Exception>);
Var
   LQueue : TProcs;
begin
LQueue.FId        := aID;
LQueue.FAction    := aAction;
LQueue.FFinaly    := Procedure Begin End;
LQueue.FException := aException;
StartThread(LQueue);
end;

Class procedure TNeoThreads.AddTask(aId: String; aAction, aFinaly: TProc);
Var
   LQueue : TProcs;
begin
LQueue.FId        := aID;
LQueue.FAction    := aAction;
LQueue.FFinaly    := aFinaly;
LQueue.FException := Procedure(E : Exception) Begin End;
StartThread(LQueue);
end;

Class procedure TNeoThreads.AddTask(aId: String; aAction: TProc);
Var
   LQueue : TProcs;
begin
LQueue.FId        := aID;
LQueue.FAction    := aAction;
LQueue.FFinaly    := Procedure Begin End;
LQueue.FException := Procedure(E : Exception) Begin End;
StartThread(LQueue);
end;

Class procedure TNeoThreads.AddTask(aGroupID, aId: String; aAction, aFinaly: TProc; aException: TProc<Exception>);
Var
   LQueue : TProcs;
begin
LQueue.FGroupID   := aGroupID;
LQueue.FId        := aID;
LQueue.FAction    := aAction;
LQueue.FFinaly    := aFinaly;
LQueue.FException := aException;
StartThread(LQueue);
end;

Class procedure TNeoThreads.AddTask(aGroupID, aId: String; aAction: TProc; aException: TProc<Exception>);
Var
   LQueue : TProcs;
begin
LQueue.FGroupID   := aGroupID;
LQueue.FId        := aID;
LQueue.FAction    := aAction;
LQueue.FFinaly    := Procedure Begin End;
LQueue.FException := aException;
StartThread(LQueue);
end;

Class procedure TNeoThreads.AddTask(aGroupID, aId: String; aAction, aFinaly: TProc);
Var
   LQueue : TProcs;
begin
LQueue.FGroupID   := aGroupID;
LQueue.FId        := aID;
LQueue.FAction    := aAction;
LQueue.FFinaly    := aFinaly;
LQueue.FException := Procedure(E : Exception) Begin End;
StartThread(LQueue);
end;

Class procedure TNeoThreads.AddTask(aGroupID, aId: String; aAction: TProc);
Var
   LQueue : TProcs;
begin
LQueue.FGroupID   := aGroupID;
LQueue.FId        := aID;
LQueue.FAction    := aAction;
LQueue.FFinaly    := Procedure Begin End;
LQueue.FException := Procedure(E : Exception) Begin End;
StartThread(LQueue);
end;

Class procedure TNeoThreads.RemoveTask(aID: String);
Var
   i : Integer;
begin
TMonitor.Enter(FQueue);
For i := 0 To FQueue.Count-1 Do
   if FQueue[i].FId.ToUpper = aID.ToUpper then
      Begin
      FQueue.Delete(i);
      Break;
      End;
TMonitor.Exit(FQueue);
end;

end.
