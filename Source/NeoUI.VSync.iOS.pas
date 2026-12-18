unit NeoUI.VSync.iOS;

{ ============================================================================ }
{ NeoUI Framework � VSync iOS Provider                                         }
{ ============================================================================ }

interface

{$IFDEF IOS}
Procedure StartiOSVSync;
Procedure StopiOSVSync;
{$ENDIF}

implementation

{$IFDEF IOS}
uses
   Macapi.ObjectiveC, 
   Macapi.ObjCRuntime, 
   iOSapi.Foundation, 
   iOSapi.QuartzCore,
   System.Classes,
   System.SysUtils, 
   FMX.Types, 
   NeoUI.VSync;

type
   { Interface Objective-C para o listener de VSync }
   IVSyncListener = Interface(IObjectiveC)
      ['{7E2A1E7A-3B6D-4C91-A9D4-E3C5B1C2A7B2}']
      Procedure vSyncUpdated(sender : CADisplayLink); cdecl;
      End;

   { Implementa��o do Delegate em Delphi }
   TNeoiOSVSyncListener = Class(TOCLocal, IVSyncListener)
   Private
      FLastTime : Double;
      FInTick   : Boolean;
   Public
      Constructor Create;
      Procedure vSyncUpdated(sender : CADisplayLink); cdecl;
   End;

Var
   LVSyncListener : TNeoiOSVSyncListener;
   LDisplayLink   : CADisplayLink;

{ TNeoiOSVSyncListener }

Constructor TNeoiOSVSyncListener.Create;
Begin
Inherited Create;
FLastTime := 0;
FInTick   := False;
End;

Procedure TNeoiOSVSyncListener.vSyncUpdated(sender : CADisplayLink);
Var
   LNewTime   : Double;
   LDeltaTime : Double;
Begin
   LNewTime   := sender.timestamp;
   If FLastTime = 0 Then FLastTime := LNewTime;
   LDeltaTime := LNewTime - FLastTime;
   FLastTime  := LNewTime;

   { O pulso � enviado ao Manager global para processar tarefas e anima��es }
   If (LDeltaTime > 0) And (Not FInTick) Then
      Begin
      FInTick := True;
      Try
         TNeoVSyncManager.GetInstance.DoTick(LNewTime, LDeltaTime);
      Finally
         FInTick := False;
         End;
      End;
End;

Procedure StartiOSVSync;
Begin
   If LVSyncListener = Nil Then
      Begin
      LVSyncListener := TNeoiOSVSyncListener.Create;
      
      { Cria o DisplayLink apontando para o nosso seletor Delphi }
      LDisplayLink := TCADisplayLink.Wrap(TCADisplayLink.OCClass.displayLinkWithTarget(LVSyncListener.GetObjectID,
         sel_getUid('vSyncUpdated:')));
      
      { Retain manual para garantir persist�ncia durante o ciclo de vida }
      LDisplayLink.retain;
      
      { Adiciona ao RunLoop principal para garantir prioridade de UI }
      LDisplayLink.addToRunLoop(TNSRunLoop.OCClass.mainRunLoop, NSRunLoopCommonModes);
      LDisplayLink.setPaused(False);
      End;
End;

Procedure StopiOSVSync;
Begin
   If LDisplayLink <> Nil Then
      Begin
      LDisplayLink.setPaused(True);
      LDisplayLink.invalidate;
      LDisplayLink.release;
      LDisplayLink := Nil;
      End;

   If LVSyncListener <> Nil Then
      Begin
      FreeAndNil(LVSyncListener);
      End;
End;

Initialization

Finalization
   StopiOSVSync;
{$ENDIF}

end.
