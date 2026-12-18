Unit NeoUI.LoginFrame;

Interface

Uses
   System.SysUtils, System.Classes, System.Rtti,
   NeoUI.FrameBase, NeoUI.PubSub;

Type
   TNeoLoginFrame = Class(TNeoFrameBase)
   Protected
      Procedure DoHide; Override;
   End;

Implementation

{ TNeoLoginFrame }

Procedure TNeoLoginFrame.DoHide;
Begin
Inherited DoHide;
{ Quando o frame de login for escondido (seja via código ou transição),
  sinalizamos o MainForm de que o processo de login encerrou }
TNeoMessageBus.Current.Publish('APP_LOGIN_SUCCESS', TValue.Empty);
End;

End.
