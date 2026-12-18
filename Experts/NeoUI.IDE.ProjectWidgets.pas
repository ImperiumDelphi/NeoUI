unit NeoUI.IDE.ProjectWidgets;

interface

uses
  System.Classes,
  System.SysUtils,
  System.IOUtils,
  System.DateUtils,
  System.RegularExpressions,
  System.Generics.Collections,
  ToolsAPI;

procedure NeoUIIDESyncProjectWidgets;
procedure NeoUIIDEResetProjectWidgetsSync;
function NeoUIGetProjectWidgets: TList<string>;

implementation

var
  GProjectWidgetsCache: TList<string> = nil;
  GNeoUIProjectWidgetsSyncing: Boolean = False;
  GNeoUIProjectWidgetsSyncedKey: string = '';

function NeoUIPosFrom(const ASubStr, AStr: string; AStartPos: Integer): Integer;
var
  I: Integer;
  LLenSubStr, LLenStr: Integer;
  LMatch: Boolean;
begin
  Result := 0;
  LLenSubStr := Length(ASubStr);
  LLenStr := Length(AStr);
  if (LLenSubStr = 0) or (LLenStr = 0) or (AStartPos > LLenStr) then
    Exit;

  for I := AStartPos to LLenStr - LLenSubStr + 1 do
  begin
    LMatch := True;
    for var J := 1 to LLenSubStr do
    begin
      if AStr[I + J - 1] <> ASubStr[J] then
      begin
        LMatch := False;
        Break;
      end;
    end;
    if LMatch then
    begin
      Result := I;
      Exit;
    end;
  end;
end;

function NeoUIGetActiveProject: IOTAProject;
var
  LModuleServices: IOTAModuleServices;
  LProjectGroup: IOTAProjectGroup;
  I: Integer;
begin
  Result := nil;
  if BorlandIDEServices = nil then Exit;
  
  if Supports(BorlandIDEServices, IOTAModuleServices, LModuleServices) then
  begin
    for I := 0 to LModuleServices.ModuleCount - 1 do
    begin
      if Supports(LModuleServices.Modules[I], IOTAProjectGroup, LProjectGroup) then
      begin
        Result := LProjectGroup.ActiveProject;
        if Result <> nil then Exit;
      end;
      if (Result = nil) and Supports(LModuleServices.Modules[I], IOTAProject, Result) then
        Exit;
    end;
  end;
end;

function NeoUIProjectWidgetsSyncKey(AProject: IOTAProject): string;
var
  LMaxStamp: Int64;
  I, J: Integer;
  LFileName: string;
  LStamp: Int64;
  LMS: IOTAModuleServices;
  LModule: IOTAModule;
  LFileEditor: IOTAEditor;
begin
  Result := AProject.FileName;
  LMaxStamp := 0;

  for I := 0 to AProject.GetModuleCount - 1 do
  begin
    LFileName := AProject.GetModule(I).FileName;
    if (LFileName <> '') and (SameText(ExtractFileExt(LFileName), '.fmx') or SameText(ExtractFileExt(LFileName), '.pas')) and FileExists(LFileName) then
    begin
      LStamp := DateTimeToUnix(TFile.GetLastWriteTime(LFileName));
      if LStamp > LMaxStamp then
        LMaxStamp := LStamp;
    end;
  end;

  if Supports(BorlandIDEServices, IOTAModuleServices, LMS) then
  begin
    for I := 0 to LMS.ModuleCount - 1 do
    begin
      LModule := LMS.Modules[I];
      if LModule = nil then
        Continue;
      for J := 0 to LModule.GetModuleFileCount - 1 do
      begin
        LFileEditor := LModule.GetModuleFileEditor(J);
        if LFileEditor = nil then
          Continue;
        LFileName := LFileEditor.FileName;
        if (LFileName <> '') and (SameText(ExtractFileExt(LFileName), '.fmx') or SameText(ExtractFileExt(LFileName), '.pas')) and
           FileExists(LFileName) then
        begin
          LStamp := DateTimeToUnix(TFile.GetLastWriteTime(LFileName));
          if LStamp > LMaxStamp then
            LMaxStamp := LStamp;
        end;
      end;
    end;
  end;

  Result := Result + '|' + IntToStr(LMaxStamp);
end;

procedure NeoUIMergeWidgetsFromFmx(const AFmxFile: string; ASeen: TDictionary<string, Byte>; AList: TList<string>);
var
  LLines: TStringList;
  I: Integer;
  LLine: string;
  LPosStart, LPosColon: Integer;
  LObjectName: string;
  LClassName: string;
  LRootName: string;
begin
  if (AFmxFile = '') or not FileExists(AFmxFile) then
    Exit;

  if ASeen.ContainsKey(LowerCase(AFmxFile)) then
    Exit;
  ASeen.Add(LowerCase(AFmxFile), 0);

  LLines := TStringList.Create;
  try
    try
      LLines.LoadFromFile(AFmxFile);
    except
      Exit;
    end;
    
    LRootName := '';
    for I := 0 to LLines.Count - 1 do
    begin
      LLine := Trim(LLines[I]);
      if LLine = '' then
        Continue;
        
      if LowerCase(Copy(LLine, 1, 6)) = 'object' then
      begin
        LPosStart := 7;
        LPosColon := Pos(':', LLine);
        if LPosColon > LPosStart then
        begin
          LObjectName := Trim(Copy(LLine, LPosStart, LPosColon - LPosStart));
          LClassName := Trim(Copy(LLine, LPosColon + 1, MaxInt));
          
          if LRootName = '' then
          begin
             // Captura a raiz se for IDEWidget ou IDEFrame
             if SameText(LClassName, 'TNeoIDEWidget') or SameText(LClassName, 'TNeoIDEFrame') then
                LRootName := LObjectName
             else
                Break; // Ignora se nÃ£o for componente NeoUI raiz
          end
          else
          begin
             // Ã‰ um filho! Anota o padrÃ£o NomePai.NomeFilho
             if SameText(Copy(LClassName, 1, 6), 'TNeoIDE') then
             begin
                if not AList.Contains(LRootName + '.' + LObjectName) then
                   AList.Add(LRootName + '.' + LObjectName);
             end;
          end;
        end;
      end;
    end;
  finally
    LLines.Free;
  end;
end;

procedure NeoUIMergeWidgetsFromPas(const APasFile: string; ASeen: TDictionary<string, Byte>; AList: TList<string>);
var
  LLines: TStringList;
  I: Integer;
  LText: string;
  LRegexContextName: TRegEx;
  LRegexWidgetFactory: TRegEx;
  LMatch: TMatch;
  LName: string;
begin
  if (APasFile = '') or not FileExists(APasFile) then
    Exit;

  if ASeen.ContainsKey(LowerCase(APasFile)) then
    Exit;
  ASeen.Add(LowerCase(APasFile), 0);

  LLines := TStringList.Create;
  try
    try
      LLines.LoadFromFile(APasFile);
    except
      Exit;
    end;
    
    LText := LLines.Text;
    
    // Busca 1: .Name('MeuWidget')
    LRegexContextName := TRegEx.Create('\.Name\s*\(\s*''([^'']+)''', [roIgnoreCase, roMultiLine]);
    LMatch := LRegexContextName.Match(LText);
    while LMatch.Success do
    begin
       LName := Trim(LMatch.Groups[1].Value);
       if (LName <> '') and not AList.Contains(LName) then
          AList.Add(LName);
       LMatch := LMatch.NextMatch;
    end;

    // Busca 2: Widget.Text('MeuWidget')
    LRegexWidgetFactory := TRegEx.Create('Widget\.[a-zA-Z0-9_]+\s*\(\s*''([^'']+)''', [roIgnoreCase, roMultiLine]);
    LMatch := LRegexWidgetFactory.Match(LText);
    while LMatch.Success do
    begin
       LName := Trim(LMatch.Groups[1].Value);
       if (LName <> '') and not AList.Contains(LName) then
          AList.Add(LName);
       LMatch := LMatch.NextMatch;
    end;

  finally
    LLines.Free;
  end;
end;

procedure NeoUICollectProjectWidgets(const AProject: IOTAProject; AList: TList<string>);
var
  LModule: IOTAModule;
  LFileEditor: IOTAEditor;
  I, J: Integer;
  LFileName, LFmx: string;
  LSeen: TDictionary<string, Byte>;
  LMS: IOTAModuleServices;
begin
  if AProject = nil then Exit;

  LSeen := TDictionary<string, Byte>.Create;
  try
    for I := 0 to AProject.GetModuleCount - 1 do
    begin
      LFileName := AProject.GetModule(I).FileName;
      if LFileName = '' then
        Continue;
        
      if SameText(ExtractFileExt(LFileName), '.fmx') then
        NeoUIMergeWidgetsFromFmx(LFileName, LSeen, AList)
      else if SameText(ExtractFileExt(LFileName), '.pas') then
      begin
        NeoUIMergeWidgetsFromPas(LFileName, LSeen, AList);
        LFmx := ChangeFileExt(LFileName, '.fmx');
        if FileExists(LFmx) then
          NeoUIMergeWidgetsFromFmx(LFmx, LSeen, AList);
      end;
    end;

    if Supports(BorlandIDEServices, IOTAModuleServices, LMS) then
    begin
      for I := 0 to LMS.ModuleCount - 1 do
      begin
        LModule := LMS.Modules[I];
        if LModule = nil then
          Continue;
        
        for J := 0 to LModule.GetModuleFileCount - 1 do
        begin
          LFileEditor := LModule.GetModuleFileEditor(J);
          if LFileEditor = nil then Continue;
          
          LFileName := LFileEditor.FileName;
          if SameText(ExtractFileExt(LFileName), '.fmx') then
            NeoUIMergeWidgetsFromFmx(LFileName, LSeen, AList)
          else if SameText(ExtractFileExt(LFileName), '.pas') then
          begin
            NeoUIMergeWidgetsFromPas(LFileName, LSeen, AList);
            LFmx := ChangeFileExt(LFileName, '.fmx');
            if FileExists(LFmx) then
              NeoUIMergeWidgetsFromFmx(LFmx, LSeen, AList);
          end;
        end;
      end;
    end;
  finally
    LSeen.Free;
  end;
end;

procedure NeoUIIDESyncProjectWidgets;
var
  LProject: IOTAProject;
  LKey: string;
begin
  if GNeoUIProjectWidgetsSyncing then Exit;
  GNeoUIProjectWidgetsSyncing := True;
  try
    LProject := NeoUIGetActiveProject;
    if LProject = nil then Exit;

    LKey := NeoUIProjectWidgetsSyncKey(LProject);
    if LKey = GNeoUIProjectWidgetsSyncedKey then Exit;

    if GProjectWidgetsCache = nil then
      GProjectWidgetsCache := TList<string>.Create;
      
    GProjectWidgetsCache.Clear;
    NeoUICollectProjectWidgets(LProject, GProjectWidgetsCache);
    
    GNeoUIProjectWidgetsSyncedKey := LKey;
  finally
    GNeoUIProjectWidgetsSyncing := False;
  end;
end;

procedure NeoUIIDEResetProjectWidgetsSync;
begin
  GNeoUIProjectWidgetsSyncedKey := '';
  if GProjectWidgetsCache <> nil then
    GProjectWidgetsCache.Clear;
end;

function NeoUIGetProjectWidgets: TList<string>;
var
  LList: TList<string>;
  LName: string;
begin
  LList := TList<string>.Create;
  if GProjectWidgetsCache <> nil then
  begin
    for LName in GProjectWidgetsCache do
      LList.Add(LName);
  end;
  Result := LList;
end;

initialization

finalization
  if Assigned(GProjectWidgetsCache) then
    FreeAndNil(GProjectWidgetsCache);

end.
