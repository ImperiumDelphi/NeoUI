unit NeoUI.CardIcon;

interface

uses
   System.SysUtils, System.Types, System.UITypes, System.PushNotification,
   System.Classes, System.Variants, FMX.Types, FMX.Platform,
   FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
   NeoUI.Base, NeoUI.DataCard, NeoUI.Frame, NeoUI.Controls, NeoUI.Text, NeoUI.Shape, NeoUI.Path, NeoUI.Objects, NeoUI.CoreIcon, NeoUI.CoreControl;

type
   [ISAutoCreate(_On)]
   TNeoCardIcon = class(TNeoFrameCard)
    Icon: TNeoCoreIcon;
    Name: TNeoText;
   private
   public
   end;

implementation

{$R *.fmx}

initialization
RegisterFMXClasses([TNeoCardIcon]);

end.
