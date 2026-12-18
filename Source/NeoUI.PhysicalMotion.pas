unit NeoUI.PhysicalMotion;

{******************************************************************************}
{                                                                              }
{  Motor de Física Harmônica Amortecida (M3 Expressive Spring-Physics)         }
{  Focado em Overshoot Elástico (Bounce) e Retargeting Fluído                  }
{                                                                              }
{******************************************************************************}

interface

uses
   System.SysUtils, System.Classes, System.Math, FMX.Types, NeoUI.VSync;

type
   INeoPhysicalMotionListener = interface
      ['{A1B2C3D4-E5F6-7890-1234-567890ABCDEF}']
      Procedure OnSpringPhysicsChanged(const aValue: Single);
      Procedure OnSpringPhysicsStopped;
   end;

   INeoPhysicalMotion = interface
      ['{C5D6E7F8-9012-3456-7890-ABCDEF123456}']
      Procedure Setup(const aStiffness, aDamping: Single; const aMass: Single = 1.0);
      Procedure Reset(const aValue: Single);
      Procedure AnimateTo(const aTarget: Single);
      Procedure Stop;
      Function  GetPosition: Single;
      Function  GetVelocity: Single;
      Procedure SetVelocity(const aValue: Single);
      Function  GetGoal: Single;
      
      Property Position: Single Read GetPosition;
      Property Velocity: Single Read GetVelocity Write SetVelocity;
      Property Goal: Single Read GetGoal;
   end;

   TNeoSpringPhysics1D = record
   private
      FPosition  : Single;
      FVelocity  : Single;
      FGoal      : Single;
      FStiffness : Single;
      FDamping   : Single;
      FMass      : Single;
   public
      Procedure Setup  (const aStiffness, aDamping: Single; const aMass: Single = 1.0);
      Procedure Reset  (const aPosition: Single);
      Procedure SetGoal(const aGoal: Single);
      Procedure Update (const aDeltaTime: Single);
      Function  IsAtRest: Boolean;

      Property Position  : Single Read FPosition  Write FPosition;
      Property Velocity  : Single Read FVelocity  Write FVelocity;
      Property Goal      : Single Read FGoal      Write FGoal;
      Property Stiffness : Single Read FStiffness Write FStiffness;
      Property Damping   : Single Read FDamping   Write FDamping;
      Property Mass      : Single Read FMass      Write FMass;
   end;

   TNeoSpringMotion = class(TInterfacedObject, INeoPhysicalMotion, INeoVSync)
   private
      [Weak] FListener : INeoPhysicalMotionListener;
      FPhysics         : TNeoSpringPhysics1D;
      FRunning         : Boolean;

      Procedure SetRunning(const aValue: Boolean);
   protected
      { INeoVSync }
      Procedure VSync(const aTime, aDeltaTime: Double);
   public
      Constructor Create(const aListener: INeoPhysicalMotionListener);
      Destructor  Destroy; Override;

      { INeoPhysicalMotion }
      Procedure Setup(const aStiffness, aDamping: Single; const aMass: Single = 1.0);
      Procedure Reset(const aValue: Single);
      Procedure AnimateTo(const aTarget: Single);
      Procedure Stop;
      
      Function  GetPosition: Single;
      Function  GetVelocity: Single;
      Procedure SetVelocity(const aValue: Single);
      Function  GetGoal: Single;

      Property Position: Single Read GetPosition;
      Property Velocity: Single Read GetVelocity Write SetVelocity;
      Property Goal: Single Read GetGoal;
   end;

implementation

{ TNeoSpringPhysics1D }

Procedure TNeoSpringPhysics1D.Setup(const aStiffness, aDamping: Single; const aMass: Single);
Begin
FStiffness := aStiffness;
FDamping   := aDamping;
FMass      := aMass;
If FMass <= 0 Then FMass := 1.0;
End;

Procedure TNeoSpringPhysics1D.Reset(const aPosition: Single);
Begin
FPosition := aPosition;
FVelocity := 0;
FGoal     := aPosition;
End;

Procedure TNeoSpringPhysics1D.SetGoal(const aGoal: Single);
Begin
FGoal := aGoal;
End;

Function TNeoSpringPhysics1D.IsAtRest: Boolean;
Begin
// Tolerância estreita para evitar tremores imperceptíveis visuais, poupando CPU.
Result := (Abs(FVelocity) < 0.005) and (Abs(FPosition - FGoal) < 0.005);
End;

Procedure TNeoSpringPhysics1D.Update(const aDeltaTime: Single);
Var
   LForce: Single;
   LAccel: Single;
   LSteps: Integer;
   i: Integer;
   LSubDelta: Single;
Begin
If IsAtRest Then
   Begin
   FPosition := FGoal;
   FVelocity := 0;
   Exit;
   End;

// Para estabilidade de simulações com altíssima rigidez (Stiffness), dividimos o DeltaTime em passos menores se for muito grande
LSteps := Max(1, Trunc((aDeltaTime * 1000) / 16.0)); // Base 60FPS (~16ms)
LSubDelta := aDeltaTime / LSteps;

For i := 1 to LSteps do
   Begin
   // Hooke's Law com Amortecimento: F = -k*(x - target) - c*v
   LForce := (-FStiffness * (FPosition - FGoal)) - (FDamping * FVelocity);
   LAccel := LForce / FMass;

   FVelocity := FVelocity + (LAccel * LSubDelta);
   FPosition := FPosition + (FVelocity * LSubDelta);
   End;
End;


{ TNeoSpringMotion }

Constructor TNeoSpringMotion.Create(const aListener: INeoPhysicalMotionListener);
Begin
Inherited Create;
FListener := aListener;
FRunning  := False;
// Valores Base do M3 (Tensão Rápida, Amortecimento médio = Leve Bounce elástico)
FPhysics.Setup(300.0, 20.0, 1.0); 
End;

Destructor TNeoSpringMotion.Destroy;
Begin
Stop;
Inherited;
End;

Procedure TNeoSpringMotion.Setup(const aStiffness, aDamping: Single; const aMass: Single);
Begin
FPhysics.Setup(aStiffness, aDamping, aMass);
End;

Procedure TNeoSpringMotion.Reset(const aValue: Single);
Begin
Stop;
FPhysics.Reset(aValue);
End;

Procedure TNeoSpringMotion.SetRunning(const aValue: Boolean);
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

Procedure TNeoSpringMotion.AnimateTo(const aTarget: Single);
Begin
FPhysics.SetGoal(aTarget);
SetRunning(True);
End;

Procedure TNeoSpringMotion.Stop;
Begin
SetRunning(False);
FPhysics.FVelocity := 0;
End;

Procedure TNeoSpringMotion.VSync(const aTime, aDeltaTime: Double);
Begin
FPhysics.Update(aDeltaTime);

If Assigned(FListener) Then
   FListener.OnSpringPhysicsChanged(FPhysics.Position);

If FPhysics.IsAtRest Then
   Begin
   FPhysics.Position := FPhysics.Goal; // Crava no alvo matematicamente perfeito
   FPhysics.Velocity := 0;
   SetRunning(False);
   If Assigned(FListener) Then
      FListener.OnSpringPhysicsStopped;
   End;
End;

Function TNeoSpringMotion.GetPosition: Single;
Begin
Result := FPhysics.Position;
End;

Function TNeoSpringMotion.GetVelocity: Single;
Begin
Result := FPhysics.Velocity;
End;

Procedure TNeoSpringMotion.SetVelocity(const aValue: Single);
Begin
FPhysics.Velocity := aValue;
End;

Function TNeoSpringMotion.GetGoal: Single;
Begin
Result := FPhysics.Goal;
End;

end.
