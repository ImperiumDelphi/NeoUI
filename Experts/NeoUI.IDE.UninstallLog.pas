unit NeoUI.IDE.UninstallLog;

interface

var
   NeoUIUninstallLogFile : string;

const
   NeoUIUninstallShowMessage = False;

procedure NeoUIUninstallSession(const AContext: string);
procedure NeoUIUninstallLog(const AMsg: string);
procedure NeoUIUninstallEnter(const AStep: string);
procedure NeoUIUninstallLeave(const AStep: string);

implementation

procedure NeoUIUninstallLog(const AMsg: string);
begin
  // logging intentionally disabled
end;

procedure NeoUIUninstallSession(const AContext: string);
begin
  // logging intentionally disabled
end;

procedure NeoUIUninstallEnter(const AStep: string);
begin
  // logging intentionally disabled
end;

procedure NeoUIUninstallLeave(const AStep: string);
begin
  // logging intentionally disabled
end;

Initialization
   NeoUIUninstallLogFile := '';

end.
