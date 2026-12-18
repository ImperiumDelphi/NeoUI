unit NeoUI.VSync.Mac;

interface

{$IFDEF MACOS}
Procedure StartMacVSync;
Procedure StopMacVSync;
{$ENDIF}

implementation

{$IFDEF MACOS}
uses
   Macapi.ObjectiveC, Macapi.ObjCRuntime, Macapi.Foundation, Macapi.QuartzCore,
   System.SysUtils, System.TypInfo, FMX.Types, NeoUI.VSync;

type
   TNeoMacVSyncListener = Class;

   IFMXVSyncListener = Interface(NSObject)
      ['{7E2A1E7A-3B6D-4C91-A9D4-E3C5B1C2A7B1}']
      Procedure vSyncUpdated(sender : CADisplayLink); cdecl;
      End;

   TNeoMacVSyncListener = Class(TOCLocal)
   Public
      { IFMXVSyncListener }
      Procedure vSyncUpdated(sender : CADisplayLink); cdecl;
   Protected
      Function GetObjectiveCClass : PTypeInfo; override;
   End;

Var
   LVSyncListener : TNeoMacVSyncListener;
   LDisplayLink   : CADisplayLink;

{ TNeoMacVSyncListener }

Procedure TNeoMacVSyncListener.vSyncUpdated(sender : CADisplayLink);
Var
   LNewTime   : Double;
   LDeltaTime : Double;
Begin
LNewTime   := sender.targetTimestamp;
LDeltaTime := LNewTime - sender.timestamp;

TNeoVSyncManager.GetInstance.DoTick(LNewTime, LDeltaTime);
End;

Function TNeoMacVSyncListener.GetObjectiveCClass : PTypeInfo;
Begin
Result := TypeInfo(IFMXVSyncListener);
End;

Procedure StartMacVSync;
Begin
If LVSyncListener = Nil Then
   Begin
   LVSyncListener := TNeoMacVSyncListener.Create;
   LDisplayLink   := TCADisplayLink.Wrap(MainScreen.displayLinkWithTarget(LVSyncListener.GetObjectID,
      sel_getUid('vSyncUpdated:')));
   LDisplayLink.retain;
   LDisplayLink.addToRunLoop(TNSRunLoop.Wrap(TNSRunLoop.OCClass.currentRunLoop), NSRunLoopCommonModes);
   LDisplayLink.setPaused(False);
   End;
End;

Procedure StopMacVSync;
Begin
If LDisplayLink <> Nil Then
   Begin
   LDisplayLink.invalidate;
   LDisplayLink.release;
   LDisplayLink := Nil;
   End;
FreeAndNil(LVSyncListener);
End;

Initialization
Finalization
StopMacVSync;
{$ENDIF}

end.
