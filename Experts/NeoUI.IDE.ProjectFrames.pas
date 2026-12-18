unit NeoUI.IDE.ProjectFrames;

{ NeoUI IDE â€” carrega nomes de Frames analisando arquivos .fmx e .pas do projeto }

interface

uses
  System.Classes,
  System.Generics.Collections,
  DesignIntf,
  DesignEditors;

procedure NeoUIIDESyncProjectFrames;
procedure NeoUIIDEResetProjectFramesSync;
function NeoUIGetProjectFrames(const AFilterBaseClass: string = ''): TList<string>;

type
  TNeoProjectFramesProperty = class(TStringProperty)
  public
    function GetAttributes: TPropertyAttributes; override;
    procedure GetValues(Proc: TGetStrProc); override;
  end;

implementation

uses
  System.SysUtils,
  System.IOUtils,
  System.DateUtils,
  ToolsAPI;

var
  GNeoUIProjectFramesSyncedKey: string = '';
  GNeoUIProjectFramesSyncing: Boolean = False;
  GProjectFramesCache: TDictionary<string, string> = nil;
  GProjectBaseCache: TDictionary<string, string> = nil;

function NeoUIPosFrom(const ASub, AText: string; AStart: Integer): Integer;
var
  LFound: Integer;
begin
  if AStart < 1 then
    AStart := 1;
  LFound := Pos(ASub, Copy(AText, AStart, MaxInt));
  if LFound = 0 then
    Result := 0
  else
    Result := LFound + AStart - 1;
end;

function NeoUIGetActiveProject: IOTAProject;
var
  LMS: IOTAModuleServices;
begin
  Result := nil;
  if BorlandIDEServices = nil then
    Exit;
  if Supports(BorlandIDEServices, IOTAModuleServices, LMS) then
    Result := LMS.GetActiveProject;
end;

function NeoUIGetProjectDprFile(const AProject: IOTAProject): string;
begin
  Result := '';
  if AProject = nil then
    Exit;
  Result := ChangeFileExt(AProject.FileName, '.dpr');
  if not FileExists(Result) then
    Result := '';
end;

function NeoUIProjectFramesSyncKey(const AProject: IOTAProject): string;
var
  LModule: IOTAModule;
  LFileEditor: IOTAEditor;
  I, J: Integer;
  LFileName: string;
  LStamp: Int64;
  LMaxStamp: Int64;
  LMS: IOTAModuleServices;
begin
  Result := '';
  if AProject = nil then
    Exit;

  LMaxStamp := 0;
  Result := AProject.FileName;

  LFileName := NeoUIGetProjectDprFile(AProject);
  if (LFileName <> '') and FileExists(LFileName) then
  begin
    LStamp := DateTimeToUnix(TFile.GetLastWriteTime(LFileName));
    if LStamp > LMaxStamp then
      LMaxStamp := LStamp;
  end;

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

procedure NeoUIMergeFramesFromFmx(const AFmxFile: string; ASeen: TDictionary<string, Byte>; AFrameToClass: TDictionary<string, string>);
var
  LLines: TStringList;
  I: Integer;
  LLine: string;
  LPosStart, LPosColon: Integer;
  LFrameName: string;
  LClassName: string;
  LPasFile: string;
  LPasLines: TStringList;
  J: Integer;
  LLineLower: string;
begin
  if (AFmxFile = '') or not FileExists(AFmxFile) then
    Exit;

  if ASeen.ContainsKey(LowerCase(AFmxFile)) then
    Exit;
  ASeen.Add(LowerCase(AFmxFile), 0);

  LPasFile := ChangeFileExt(AFmxFile, '.pas');
  if FileExists(LPasFile) then
  begin
    LPasLines := TStringList.Create;
    try
      try
        LPasLines.LoadFromFile(LPasFile);
        for J := 0 to LPasLines.Count - 1 do
        begin
          LLineLower := LowerCase(Trim(LPasLines[J]));
          if (Pos('= class(tneomainform)', LLineLower) > 0) or
             (Pos('=class(tneomainform)', LLineLower) > 0) or
             (Pos('= class(tismainform)', LLineLower) > 0) or
             (Pos('=class(tismainform)', LLineLower) > 0) or
             (Pos('= class(tform)', LLineLower) > 0) or
             (Pos('=class(tform)', LLineLower) > 0) then
          begin
            Exit;
          end;
        end;
      except
      end;
    finally
      LPasLines.Free;
    end;
  end;

  LLines := TStringList.Create;
  try
    try
      LLines.LoadFromFile(AFmxFile);
    except
      Exit;
    end;
    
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
          LFrameName := Trim(Copy(LLine, LPosStart, LPosColon - LPosStart));
          LClassName := Trim(Copy(LLine, LPosColon + 1, MaxInt));
          
          if not SameText(LClassName, 'TNeoMainForm') and not SameText(LClassName, 'TForm') then
          begin
            if not AFrameToClass.ContainsKey(LFrameName) then
              AFrameToClass.Add(LFrameName, LClassName);
          end;
        end;
        Break; // only the root object
      end;
    end;
  finally
    LLines.Free;
  end;
end;

procedure NeoUIMergeFramesFromPas(const APasFile: string; ASeen: TDictionary<string, Byte>; AFrameToClass, AClassToBase: TDictionary<string, string>);
var
  LLines: TStringList;
  I: Integer;
  LLine, LLower: string;
  LPosReg: Integer;
  LPosQuoteStart, LPosQuoteEnd: Integer;
  LFrameName, LClassName, LBaseClass: string;
  LPosComma, LPosParenEnd, LPosClass: Integer;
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
    
    for I := 0 to LLines.Count - 1 do
    begin
      LLine := LLines[I];
      LLower := LowerCase(LLine);
      
      LPosReg := Pos('.register(', LLower);
      if LPosReg = 0 then
        LPosReg := Pos('register(', LLower);
        
      if LPosReg > 0 then
      begin
        // TNeoFrameManager.Register('NomeDoFrame', ClasseDoFrame)
        LPosQuoteStart := NeoUIPosFrom('''', LLine, LPosReg);
        if LPosQuoteStart > 0 then
        begin
          LPosQuoteEnd := NeoUIPosFrom('''', LLine, LPosQuoteStart + 1);
          if LPosQuoteEnd > LPosQuoteStart then
          begin
            LFrameName := Copy(LLine, LPosQuoteStart + 1, LPosQuoteEnd - LPosQuoteStart - 1);
            LPosComma := NeoUIPosFrom(',', LLine, LPosQuoteEnd + 1);
            if LPosComma > 0 then
            begin
              LPosParenEnd := NeoUIPosFrom(')', LLine, LPosComma + 1);
              if LPosParenEnd > LPosComma then
              begin
                LClassName := Trim(Copy(LLine, LPosComma + 1, LPosParenEnd - LPosComma - 1));
                if (LFrameName <> '') and not AFrameToClass.ContainsKey(LFrameName) then
                  AFrameToClass.Add(LFrameName, LClassName);
              end;
            end;
          end;
        end;
      end;
      
      // Busca classe base (Ex: TMySplash = class(TNeoSplashFrame))
      LPosClass := Pos('= class(', LLower);
      if LPosClass = 0 then
        LPosClass := Pos('=class(', LLower);
        
      if LPosClass > 0 then
      begin
        LPosParenEnd := Pos(')', LLower, LPosClass + 7);
        if LPosParenEnd > 0 then
        begin
          LClassName := Trim(Copy(LLine, 1, LPosClass - 1));
          if Pos(' ', LClassName) > 0 then
            LClassName := Trim(Copy(LClassName, LastDelimiter(' ', LClassName) + 1, MaxInt));
            
          LBaseClass := Trim(Copy(LLine, LPosClass + 8, LPosParenEnd - LPosClass - 8));
          if not AClassToBase.ContainsKey(LowerCase(LClassName)) then
            AClassToBase.Add(LowerCase(LClassName), LowerCase(LBaseClass));
        end;
      end;
    end;
  finally
    LLines.Free;
  end;
end;

procedure NeoUICollectProjectFrames(const AProject: IOTAProject; AFrameToClass, AClassToBase: TDictionary<string, string>);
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
        NeoUIMergeFramesFromFmx(LFileName, LSeen, AFrameToClass)
      else if SameText(ExtractFileExt(LFileName), '.pas') then
      begin
        NeoUIMergeFramesFromPas(LFileName, LSeen, AFrameToClass, AClassToBase);
        LFmx := ChangeFileExt(LFileName, '.fmx');
        if FileExists(LFmx) then
          NeoUIMergeFramesFromFmx(LFmx, LSeen, AFrameToClass);
      end;
    end;

    if Supports(BorlandIDEServices, IOTAModuleServices, LMS) then
    begin
      for I := 0 to LMS.ModuleCount - 1 do
      begin
        LModule := LMS.Modules[I];
        if LModule = nil then
          Continue;
        
        // ensure we only process modules from the same directory or project
        // for simplicity we process all open modules that are pas or fmx
        for J := 0 to LModule.GetModuleFileCount - 1 do
        begin
          LFileEditor := LModule.GetModuleFileEditor(J);
          if LFileEditor = nil then Continue;
          
          LFileName := LFileEditor.FileName;
          if SameText(ExtractFileExt(LFileName), '.fmx') then
            NeoUIMergeFramesFromFmx(LFileName, LSeen, AFrameToClass)
          else if SameText(ExtractFileExt(LFileName), '.pas') then
          begin
            NeoUIMergeFramesFromPas(LFileName, LSeen, AFrameToClass, AClassToBase);
            LFmx := ChangeFileExt(LFileName, '.fmx');
            if FileExists(LFmx) then
              NeoUIMergeFramesFromFmx(LFmx, LSeen, AFrameToClass);
          end;
        end;
      end;
    end;

  finally
    LSeen.Free;
  end;
end;

procedure NeoUIIDESyncProjectFrames;
var
  LProject: IOTAProject;
  LKey: string;
begin
  if GNeoUIProjectFramesSyncing then Exit;
  GNeoUIProjectFramesSyncing := True;
  try
    LProject := NeoUIGetActiveProject;
    if LProject = nil then Exit;

    LKey := NeoUIProjectFramesSyncKey(LProject);
    if LKey = GNeoUIProjectFramesSyncedKey then Exit;

    if GProjectFramesCache = nil then
      GProjectFramesCache := TDictionary<string, string>.Create;
    if GProjectBaseCache = nil then
      GProjectBaseCache := TDictionary<string, string>.Create;
      
    GProjectFramesCache.Clear;
    GProjectBaseCache.Clear;
    NeoUICollectProjectFrames(LProject, GProjectFramesCache, GProjectBaseCache);
    
    GNeoUIProjectFramesSyncedKey := LKey;
  finally
    GNeoUIProjectFramesSyncing := False;
  end;
end;

procedure NeoUIIDEResetProjectFramesSync;
begin
  GNeoUIProjectFramesSyncedKey := '';
  if GProjectFramesCache <> nil then
    GProjectFramesCache.Clear;
  if GProjectBaseCache <> nil then
    GProjectBaseCache.Clear;
end;

function NeoUIGetProjectFrames(const AFilterBaseClass: string = ''): TList<string>;
var
  LList: TList<string>;
  LFrame, LClass, LBase: string;
begin
  LList := TList<string>.Create;
  if GProjectFramesCache <> nil then
  begin
    for LFrame in GProjectFramesCache.Keys do
    begin
      LClass := GProjectFramesCache[LFrame];
      LBase := '';
      if (GProjectBaseCache <> nil) and GProjectBaseCache.TryGetValue(LowerCase(LClass), LBase) then
      begin
         if (AFilterBaseClass <> '') then
         begin
           if not SameText(LBase, AFilterBaseClass) then
             Continue;
         end
         else
         begin
           if SameText(LBase, 'tneosplashframe') or SameText(LBase, 'tneoidesplashframe') or 
              SameText(LBase, 'tneologinframe') or SameText(LBase, 'tneoideloginframe') then
             Continue;
         end;
      end
      else
      begin
         if AFilterBaseClass <> '' then Continue;
      end;
      LList.Add(LFrame);
    end;
  end;
  LList.Sort;
  Result := LList;
end;

{ TNeoProjectFramesProperty }

function TNeoProjectFramesProperty.GetAttributes: TPropertyAttributes;
begin
  Result := [paValueList, paSortList];
end;

procedure TNeoProjectFramesProperty.GetValues(Proc: TGetStrProc);
var
  LList: TList<string>;
  LName, LFilter: string;
begin
  LFilter := '';
  if SameText(GetName, 'Splash') then
    LFilter := 'tneoidesplashframe'
  else if SameText(GetName, 'Login') then
    LFilter := 'tneoideloginframe';
    
  NeoUIIDESyncProjectFrames;
  LList := NeoUIGetProjectFrames(LFilter);
  try
    for LName in LList do
      Proc(LName);
  finally
    LList.Free;
  end;
end;

initialization

finalization
  if Assigned(GProjectFramesCache) then
    FreeAndNil(GProjectFramesCache);
  if Assigned(GProjectBaseCache) then
    FreeAndNil(GProjectBaseCache);

end.
