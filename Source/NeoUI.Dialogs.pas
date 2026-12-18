unit NeoUI.Dialogs;

interface

uses
   NeoUI.Dialogs.Message,
   NeoUI.Dialogs.PopUp,
   NeoUI.Dialogs.Toast,
   NeoUI.Dialogs.Default,
   NeoUI.Dialogs.Gallery,
   NeoUI.Dialogs.Speech;

type
   Dialogs = class
   public
      class function Message     : TNeoDialogMessageBuilder; overload;
      class function Message     (const aName : String) : TNeoDialogMessageBuilder; overload;
      class function PopUp       : TNeoPopUpBuilder; overload;
      class function PopUp       (const aName : String) : TNeoPopUpBuilder; overload;
      class function Toast       : TNeoToast;
      class function Gallery     : TNeoGalleryDialogBuilder;
      class function Speech      : TNeoDialogSpeechBuilder; overload;
      class function Speech      (const aName : String) : TNeoDialogSpeechBuilder; overload;

      class function ShowMessage : TNeoShowMessageBuilder;
      class function Confirm     : TNeoConfirmMessageBuilder;
      class function Warning     : TNeoWarningMessageBuilder;
      class function Success     : TNeoSuccessMessageBuilder;
      class function Error       : TNeoErrorMessageBuilder;
   end;

implementation

Uses
   NeoUI.Interfaces,
   NeoUI.FrameManager;

{ Dialogs }

class function Dialogs.Message                         : TNeoDialogMessageBuilder; begin Result := TNeoDialogMessageBuilder.Create;        end;
class function Dialogs.Message  (const aName : String) : TNeoDialogMessageBuilder; begin Result := TNeoDialogMessageBuilder.Create(aName); end;
class function Dialogs.PopUp                           : TNeoPopUpBuilder;         begin Result := TNeoPopUpBuilder.Create(TNeoPopUp.Create); end;

class function Dialogs.PopUp(const aName : String) : TNeoPopUpBuilder;
var
   LFrame : INeoFrame;
   LPopUp : TNeoPopUp;
begin
   LFrame := TNeoFrameManager.Current.Frame(aName);
   if (LFrame <> nil) and (LFrame is TNeoPopUp) then
      LPopUp := TNeoPopUp(LFrame)
   else
      begin
      LPopUp := TNeoPopUp.Create;
      LPopUp.Name(aName);
      TNeoFrameManager.RegisterInstance(aName, LPopUp);
      end;
   Result := TNeoPopUpBuilder.Create(LPopUp);
end;

class function Dialogs.Toast       : TNeoToast;                 begin Result := TNeoToast.Create;                 end;
class function Dialogs.Gallery     : TNeoGalleryDialogBuilder;  begin Result := TNeoGalleryDialogBuilder.Create;  end;
class function Dialogs.Speech      : TNeoDialogSpeechBuilder;   begin Result := TNeoDialogSpeechBuilder.Create;   end;

class function Dialogs.Speech(const aName: String): TNeoDialogSpeechBuilder;
begin
Result := TNeoDialogSpeechBuilder.Create(aName);
end;

class function Dialogs.ShowMessage : TNeoShowMessageBuilder;    begin Result := TNeoShowMessageBuilder   .Create; end;
class function Dialogs.Confirm     : TNeoConfirmMessageBuilder; begin Result := TNeoConfirmMessageBuilder.Create; end;
class function Dialogs.Warning     : TNeoWarningMessageBuilder; begin Result := TNeoWarningMessageBuilder.Create; end;
class function Dialogs.Success     : TNeoSuccessMessageBuilder; begin Result := TNeoSuccessMessageBuilder.Create; end;
class function Dialogs.Error       : TNeoErrorMessageBuilder;   begin Result := TNeoErrorMessageBuilder  .Create; end;

end.
