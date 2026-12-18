Program Teste;

uses
  System.StartUpCopy,
  FMX.Forms,
  {$IF Defined(SKIA) And Not Defined(iOS)}
  Skia.FMX,
  {$ENDIF }
  uMainForm in 'uMainForm.pas' {MainForm},
  uDemoHelpers in 'uDemoHelpers.pas',
  uFrameDashboard in 'uFrameDashboard.pas',
  uFrameDataTable in 'uFrameDataTable.pas',
  uFrameComponentes in 'uFrameComponentes.pas',
  uFrameWizard in 'uFrameWizard.pas',
  uFrameLab in 'uFrameLab.pas',
  uFrameCamera in 'uFrameCamera.pas',
  uFrameMapa in 'uFrameMapa.pas',
  uFramePokedex in 'uFramePokedex.pas',
  uMainNaviBar in 'uMainNaviBar.pas';

{$R *.res}

Begin
   {$IF Defined(SKIA) And Not Defined(iOS)}
   GlobalUseSkia := True;
   GlobalUseSkiaRasterWhenAvailable := False;
   {$ENDIF}
   Application.Initialize;
   Application.CreateForm(TMainForm, MainForm);
  Application.Run;
End.
