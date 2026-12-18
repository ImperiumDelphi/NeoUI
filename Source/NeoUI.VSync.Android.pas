unit NeoUI.VSync.Android;

interface

{$IFDEF ANDROID}
Procedure StartAndroidVSync;
Procedure StopAndroidVSync;
{$ENDIF}

implementation

{$IFDEF ANDROID}
uses
   Androidapi.JNIBridge,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.JavaTypes,
   System.SysUtils,
   System.Classes,
   FMX.Types,
   NeoUI.VSync;

type
   TNeoChoreographerFrameCallback = class(TJavaLocal, JChoreographer_FrameCallback)
      Private
         FLastTime : Double;
         FInTick   : Boolean;
      Public
         Constructor Create;
         Procedure doFrame(frameTimeNanos : Int64); cdecl;
      End;

Var
   LFrameCallback : TNeoChoreographerFrameCallback;
   LChoreographer : JChoreographer;

{ TNeoChoreographerFrameCallback }

Constructor TNeoChoreographerFrameCallback.Create;
Begin
Inherited Create;
FLastTime := 0;
FInTick   := False;
End;

Procedure TNeoChoreographerFrameCallback.doFrame(frameTimeNanos : Int64);
Var
   LNewTime   : Double;
   LDeltaTime : Double;
Begin
LNewTime   := frameTimeNanos / 1000000000;
If FLastTime = 0 Then FLastTime := LNewTime;
LDeltaTime := LNewTime - FLastTime;
FLastTime  := LNewTime;
If Not FInTick Then
   Begin
   FInTick := True;
   Try
      TNeoVSyncManager.GetInstance.DoTick(LNewTime, LDeltaTime);
   Finally
      FInTick := False;
      End;
   End;
If LChoreographer <> Nil Then
   Begin
   LChoreographer.postFrameCallback(Self);
   End;
End;

Procedure StartAndroidVSync;
Begin
If LChoreographer = Nil Then
   Begin
   LChoreographer := TJChoreographer.JavaClass.getInstance;
   End;

If LFrameCallback = Nil Then
   Begin
   LFrameCallback := TNeoChoreographerFrameCallback.Create;
   LChoreographer.postFrameCallback(LFrameCallback);
   End;
End;

Procedure StopAndroidVSync;
Begin
If (LChoreographer <> Nil) And (LFrameCallback <> Nil) Then
   Begin
   LChoreographer.removeFrameCallback(LFrameCallback);
   End;
LFrameCallback := Nil;
LChoreographer := Nil;
End;

Initialization

Finalization
StopAndroidVSync;
{$ENDIF}

end.
