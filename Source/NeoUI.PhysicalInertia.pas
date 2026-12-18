unit NeoUI.PhysicalInertia;

{******************************************************************************}
{                                                                              }
{  Motor de Física Inercial Baseado em Cinemática Pura                         }
{  Focado em Alta Performance, Naturalidade e Interface Fluente                 }
{                                                                              }
{******************************************************************************}

interface

uses
   System.SysUtils, System.Types, System.UITypes, System.Classes, System.Math,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.VSync;

type
   { Interface de Notificação }
   { Gerenciador Inercial }
   TNeoPhysicalInertia = class(TInterfacedObject, INeoVSync)
   private
      FListener      : INeoPhysicalInertiaListener;
      FPosition      : TPointF;
      FVelocity      : TPointF;
      FFriction      : Single;
      FIsDragging    : Boolean;
      FRunning       : Boolean;
      FHistory       : Array[0..31] of record
                                      Pos  : TPointF;
                                      Time : Double;
                                      end;
      FHistoryIdx    : Integer;
      FHistoryCount  : Integer;
      Procedure AddHistory (const aPoint : TPointF);
      Function  CalculateVelocity : TPointF;
      Procedure SetRunning (const aValue : Boolean);
   protected
      { INeoVSync }
      Procedure VSync(const aTime, aDeltaTime : Double);

      { ARC Killer para instâncias gerenciadas manualmente }
      Function _AddRef  : Integer; stdcall;
      Function _Release : Integer; stdcall;
   public
      Constructor Create(const aListener : INeoPhysicalInertiaListener);
      Destructor  Destroy; Override;

      { API Fluente }
      Function Friction   (const aValue : Single)   : TNeoPhysicalInertia;
      Function MouseDown  (const aPoint : TPointF)  : TNeoPhysicalInertia;
      Function MouseMove  (const aPoint : TPointF)  : TNeoPhysicalInertia;
      Function MouseUp    (const aPoint : TPointF)  : TNeoPhysicalInertia;
      Function Stop                                 : TNeoPhysicalInertia;
      Function Reset      (const aPoint : TPointF)  : TNeoPhysicalInertia;
      { Inicia fling com velocidade já calculada (ex.: handoff Tree → List). }
      Function StartFling (const aVelocity, aStartPos : TPointF) : TNeoPhysicalInertia;

      Property Position : TPointF Read FPosition;
      Property Velocity : TPointF Read FVelocity;
      Property Running  : Boolean Read FRunning;
   end;

implementation

{ TNeoPhysicalInertia }

Constructor TNeoPhysicalInertia.Create(const aListener : INeoPhysicalInertiaListener);
Begin
Inherited Create;
FListener     := aListener;
FFriction     := 2.0;
FPosition     := PointF(0, 0);
FVelocity     := PointF(0, 0);
FIsDragging   := False;
FRunning      := False;
FHistoryIdx   := 0;
FHistoryCount := 0;
End;

Destructor TNeoPhysicalInertia.Destroy;
Begin
Stop;
Inherited;
End;

Procedure TNeoPhysicalInertia.SetRunning(const aValue : Boolean);
Begin
If FRunning <> aValue Then
   Begin
   FRunning := aValue;
   If FRunning Then
      TNeoVSyncManager.GetInstance.Register(Self)
   Else
      TNeoVSyncManager.GetInstance.UnRegister(Self);
   End;
End;

Procedure TNeoPhysicalInertia.AddHistory(const aPoint : TPointF);
Begin
FHistory[FHistoryIdx].Pos  := aPoint;
FHistory[FHistoryIdx].Time := TThread.GetTickCount64 / 1000.0;
FHistoryIdx   := (FHistoryIdx + 1) Mod 32;
FHistoryCount := Min(32, FHistoryCount + 1);
End;

Function TNeoPhysicalInertia.CalculateVelocity : TPointF;
Var
   I, LStartIdx, LEndIdx, LIdx : Integer;
   LNow, LTargetTime, LDT      : Double;
Begin
Result := PointF(0, 0);
If FHistoryCount < 2 Then Exit;

LEndIdx     := (FHistoryIdx - 1 + 32) Mod 32;
LNow        := FHistory[LEndIdx].Time;
LTargetTime := LNow - 0.1; { Janela de 100ms para detectar o "flick" }

{ Busca o ponto mais antigo dentro da janela de 100ms }
LStartIdx := LEndIdx;
For I := 1 To FHistoryCount - 1 Do
   Begin
   LIdx := (FHistoryIdx - 1 - I + 32) Mod 32;
   LStartIdx := LIdx;
   If FHistory[LIdx].Time < LTargetTime Then Break;
   End;

LDT := FHistory[LEndIdx].Time - FHistory[LStartIdx].Time;

{ Se o tempo entre o último movimento e o MouseUp for muito grande (> 100ms), 
  significa que o usuário parou o mouse antes de soltar. }
If (TThread.GetTickCount64 / 1000.0) - LNow > 0.1 Then
   Begin
   Result := PointF(0, 0);
   Exit;
   End;

If LDT > 0.01 Then
   Begin
   Result.X := (FHistory[LEndIdx].Pos.X - FHistory[LStartIdx].Pos.X) / LDT;
   Result.Y := (FHistory[LEndIdx].Pos.Y - FHistory[LStartIdx].Pos.Y) / LDT;
   End;
End;

Function TNeoPhysicalInertia.Friction(const aValue : Single) : TNeoPhysicalInertia;
Begin
FFriction := aValue;
Result    := Self;
End;

Function TNeoPhysicalInertia.MouseDown(const aPoint : TPointF) : TNeoPhysicalInertia;
Begin
Stop;
FIsDragging   := True;
FPosition     := aPoint;
FHistoryIdx   := 0;
FHistoryCount := 0;
AddHistory(aPoint);
Result        := Self;
End;

Function TNeoPhysicalInertia.MouseMove(const aPoint : TPointF) : TNeoPhysicalInertia;
Begin
If FIsDragging Then
   Begin
   FPosition := aPoint;
   AddHistory(aPoint);
   { NeoUI: posição é só dado para o VSync ler — sem Queue/ForceQueue }
   If Assigned(FListener) Then
      FListener.OnPhysicalInertiaChanged(FPosition);
   End;
Result := Self;
End;

Function TNeoPhysicalInertia.MouseUp(const aPoint : TPointF) : TNeoPhysicalInertia;
Begin
If FIsDragging Then
   Begin
   FIsDragging := False;
   AddHistory(aPoint);
   FVelocity := CalculateVelocity;
   If (Abs(FVelocity.X) > 10) Or (Abs(FVelocity.Y) > 10) Then
      Begin
      SetRunning(True);
      End
   Else
      Begin
      If Assigned(FListener) Then FListener.OnPhysicalInertiaStopped;
      End;
   End;
Result := Self;
End;

Function TNeoPhysicalInertia.Stop : TNeoPhysicalInertia;
Begin
SetRunning(False);
FVelocity   := PointF(0, 0);
FIsDragging := False;
Result      := Self;
End;

Function TNeoPhysicalInertia.Reset(const aPoint : TPointF) : TNeoPhysicalInertia;
Begin
Stop;
FPosition := aPoint;
Result    := Self;
End;

Function TNeoPhysicalInertia.StartFling(const aVelocity, aStartPos : TPointF) : TNeoPhysicalInertia;
Begin
Result := Self;
SetRunning(False);
FIsDragging   := False;
FHistoryIdx   := 0;
FHistoryCount := 0;
FPosition     := aStartPos;
FVelocity     := aVelocity;
If (Abs(FVelocity.X) > 10) Or (Abs(FVelocity.Y) > 10) Then
   SetRunning(True)
Else
   Begin
   FVelocity := PointF(0, 0);
   If Assigned(FListener) Then
      FListener.OnPhysicalInertiaStopped;
   End;
End;

Procedure TNeoPhysicalInertia.VSync(const aTime, aDeltaTime : Double);
Var
   LFrictionFactor : Single;
Begin
If FIsDragging Then Exit;

{ Física Pura: Desaceleração Exponencial }
LFrictionFactor := Exp(-FFriction * aDeltaTime);
FVelocity.X     := FVelocity.X * LFrictionFactor;
FVelocity.Y     := FVelocity.Y * LFrictionFactor;

FPosition.X     := FPosition.X + (FVelocity.X * aDeltaTime);
FPosition.Y     := FPosition.Y + (FVelocity.Y * aDeltaTime);

{ NeoUI: notifica no mesmo tick do VSync — o render lê FScrollX/posição no paint }
If Assigned(FListener) Then
   FListener.OnPhysicalInertiaChanged(FPosition);

{ Listener pode ter Stop'd (ex.: carousel no limite) — não disparar Stopped de novo. }
If Not FRunning Then Exit;

{ Condição de Parada: 15px/s é imperceptível (0.25px por frame a 60Hz) }
if (Abs(FVelocity.X) < 15.0) and (Abs(FVelocity.Y) < 15.0) then
   begin
   Stop;
   if Assigned(FListener) then FListener.OnPhysicalInertiaStopped;
   end;
End;

Function TNeoPhysicalInertia._AddRef : Integer;
Begin
Result := -1;
End;

Function TNeoPhysicalInertia._Release : Integer;
Begin
Result := -1;
End;

end.
