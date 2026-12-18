Unit NeoUI.LoginFrame.IDE;

Interface

Uses
   System.SysUtils, System.Classes, FMX.Types, FMX.Controls,
   NeoUI.Frame.IDE, NeoUI.LoginFrame, NeoUI.FrameBase;

Type
   TNeoIDELoginFrame = Class(TNeoIDEFrame)
   Private
      Function GetLoginFrame: TNeoLoginFrame;
   Protected
      Function CreateFrameBase: TNeoFrameBase; Override;
   Public
      Procedure Show; Reintroduce;
      Procedure Hide; Reintroduce;
      Property LoginFrame: TNeoLoginFrame Read GetLoginFrame;
   End;

Implementation

{ TNeoIDELoginFrame }

Function TNeoIDELoginFrame.CreateFrameBase: TNeoFrameBase;
Begin
Result := TNeoLoginFrame.Create;
End;

Function TNeoIDELoginFrame.GetLoginFrame: TNeoLoginFrame;
Begin
Result := FFrameBase As TNeoLoginFrame;
End;

procedure TNeoIDELoginFrame.Hide;
begin
FFrameBase.Hide;
end;

procedure TNeoIDELoginFrame.Show;
begin
FFrameBase.Show;
end;

Initialization
RegisterClass(TNeoIDELoginFrame);

Finalization
UnRegisterClass(TNeoIDELoginFrame);

End.
