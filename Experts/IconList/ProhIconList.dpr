program ProhIconList;

uses
  System.StartUpCopy,
  FMX.Forms,
  uISIconList in 'uISIconList.pas' {Form32};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm32, Form32);
  Application.Run;
end.
