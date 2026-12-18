unit NeoUI.IDE.Shutdown;

{ Desregistro dos experts IDE — notifier de pacote (poUninstalling) + finalization }

interface

procedure NeoUIIDEUnregisterAll;

implementation

uses
  System.SysUtils,
  System.Classes,
  ToolsAPI,
  {$IFDEF MSWINDOWS}
  NeoUI.VSync.Windows,
  {$ENDIF}
  NeoUI.CoreImage,
  NeoUI.Threads,
  NeoUI.IDE.UninstallLog,
  NeoUI.IDE.IconCompletionPopup,
  NeoUI.IDE.IconCodeInsight,
  NeoUI.IDE.Expert,
  NeoUI.IDE.ProjectIcons,
  NeoUI.IDE.ImageCompletionPopup,
  NeoUI.IDE.ImageCodeInsight,
  NeoUI.IDE.ProjectImages;

type
  TNeoUIPackageNotifier = class
  public
    procedure OnPackage(const APackageName: string; APackageOp: TPackageOp);
  end;

var
  GPackageNotifier: TNeoUIPackageNotifier;
  GPackageNotifierRegistered: Boolean = False;

function IsNeoUIFMXPackage(const APackageName: string): Boolean;
var
  LName: string;
begin
  LName := LowerCase(ChangeFileExt(ExtractFileName(APackageName), ''));
  Result := (LName = 'neouifmx') or (Pos('neouifmx', LowerCase(APackageName)) > 0);
end;

procedure NeoUIIDEUnregisterAll;
begin
  NeoUIUninstallEnter('NeoUIIDEUnregisterAll');
  try
    try
      NeoUIUninstallEnter('NeoUIShutdownIconExperts');
      NeoUIShutdownIconExperts;
      NeoUIUninstallLeave('NeoUIShutdownIconExperts');
    except
      on E: Exception do
        NeoUIUninstallLog('!!! EXCEPTION NeoUIShutdownIconExperts: ' + E.ClassName + ' - ' + E.Message);
    end;
    try
      NeoUIUninstallEnter('UnregisterIconCodeInsight');
      UnregisterIconCodeInsight;
      NeoUIUninstallLeave('UnregisterIconCodeInsight');
    except
      on E: Exception do
        NeoUIUninstallLog('!!! EXCEPTION UnregisterIconCodeInsight: ' + E.ClassName + ' - ' + E.Message);
    end;
    try
      NeoUIUninstallEnter('NeoUIShutdownImageExperts');
      NeoUIShutdownImageExperts;
      NeoUIUninstallLeave('NeoUIShutdownImageExperts');
    except
      on E: Exception do
        NeoUIUninstallLog('!!! EXCEPTION NeoUIShutdownImageExperts: ' + E.ClassName + ' - ' + E.Message);
    end;
    try
      NeoUIUninstallEnter('UnregisterImageCodeInsight');
      UnregisterImageCodeInsight;
      NeoUIUninstallLeave('UnregisterImageCodeInsight');
    except
      on E: Exception do
        NeoUIUninstallLog('!!! EXCEPTION UnregisterImageCodeInsight: ' + E.ClassName + ' - ' + E.Message);
    end;
    try
      NeoUIUninstallEnter('UnregisterNeoUIExpert');
      UnregisterNeoUIExpert;
      NeoUIUninstallLeave('UnregisterNeoUIExpert');
    except
      on E: Exception do
        NeoUIUninstallLog('!!! EXCEPTION UnregisterNeoUIExpert: ' + E.ClassName + ' - ' + E.Message);
    end;
    try
      {$IFDEF MSWINDOWS}
      StopWindowsVSync;
      {$ENDIF}
      TNeoImages.PrepareShutdown;
      TNeoThreads.PrepareShutdown;
      CheckSynchronize(0);
    except
      on E: Exception do
        NeoUIUninstallLog('!!! EXCEPTION StopRuntimeServices: ' + E.ClassName + ' - ' + E.Message);
    end;
  finally
    NeoUIUninstallLeave('NeoUIIDEUnregisterAll');
  end;
end;

procedure RegisterPackageNotifier;
var
  LPkg: IOTAPackageServices;
begin
  if GPackageNotifierRegistered then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if not Supports(BorlandIDEServices, IOTAPackageServices, LPkg) then
    Exit;
  if GPackageNotifier = nil then
    GPackageNotifier := TNeoUIPackageNotifier.Create;
  LPkg.RegisterPackageNotifier(GPackageNotifier.OnPackage);
  GPackageNotifierRegistered := True;
end;

procedure UnregisterPackageNotifier;
var
  LPkg: IOTAPackageServices;
begin
  NeoUIUninstallEnter('UnregisterPackageNotifier');
  try
    if not GPackageNotifierRegistered then
      Exit;
    GPackageNotifierRegistered := False;
    if (GPackageNotifier <> nil) and (BorlandIDEServices <> nil) and
       Supports(BorlandIDEServices, IOTAPackageServices, LPkg) then
    begin
      NeoUIUninstallEnter('UnregisterPackageNotifier.UnregisterPackageNotifier');
      LPkg.UnregisterPackageNotifier(GPackageNotifier.OnPackage);
      NeoUIUninstallLeave('UnregisterPackageNotifier.UnregisterPackageNotifier');
    end;
    NeoUIUninstallEnter('UnregisterPackageNotifier.FreeNotifier');
    FreeAndNil(GPackageNotifier);
    NeoUIUninstallLeave('UnregisterPackageNotifier.FreeNotifier');
  finally
    NeoUIUninstallLeave('UnregisterPackageNotifier');
  end;
end;

{ TNeoUIPackageNotifier }

procedure TNeoUIPackageNotifier.OnPackage(const APackageName: string; APackageOp: TPackageOp);
const
  LOpNames: array[TPackageOp] of string = ('poInstalled', 'poUninstalling', 'poUninstalled');
begin
  NeoUIUninstallLog('OnPackage Op=' + LOpNames[APackageOp] + ' Name=' + APackageName);
  if IsNeoUIFMXPackage(APackageName) and (APackageOp in [poUninstalling, poUninstalled]) then
  begin
    NeoUIUninstallSession(LOpNames[APackageOp]);
    NeoUIIDEUnregisterAll;
  end;
end;

Initialization
   NeoUIUninstallSession('NeoUIFMX package loaded');
   NeoUIResetIconExpertsState;
   RegisterIconCompletionNotifier;
   NeoUIResetImageExpertsState;
   RegisterImageCompletionNotifier;
   RegisterPackageNotifier;
   If GPackageNotifierRegistered Then
      NeoUIUninstallLog('RegisterPackageNotifier: OK')
   Else
      NeoUIUninstallLog('RegisterPackageNotifier: FAILED');
   NeoUI.IDE.IconCodeInsight.Register;
   NeoUI.IDE.ImageCodeInsight.Register;
   NeoUI.IDE.Expert.Register;
   NeoUIIDESyncProjectAppIcons;
   NeoUIIDESyncProjectAppImages;

finalization
  NeoUIUninstallSession('Shutdown.finalization');
  NeoUIUninstallEnter('Shutdown.finalization');
  try
    NeoUIIDEUnregisterAll;
    UnregisterPackageNotifier;
  finally
    NeoUIUninstallLeave('Shutdown.finalization');
  end;

end.
