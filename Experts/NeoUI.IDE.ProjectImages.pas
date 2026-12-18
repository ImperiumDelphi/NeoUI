unit NeoUI.IDE.ProjectImages;

{ NeoUI IDE � carrega AppImages via .dpr (uses) + designer + .fmx em ISIcons para wizard / Code Insight }

interface

uses
  NeoUI.CoreImage;

procedure NeoUIIDESyncProjectAppImages;
procedure NeoUIIDEResetProjectAppImagesSync;
function NeoUIGetProjectImagesCache: TNeoCollectionImages;

implementation

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.DateUtils,
  System.Generics.Collections,
  ToolsAPI,
  NeoUI.MainForm;

var
  GNeoUIProjectImagesSyncedKey: string = '';
  GNeoUIProjectImagesSyncing: Boolean = False;
  GNeoUIProjectImagesCache: TNeoCollectionImages = nil;

function NeoUIGetProjectImagesCache: TNeoCollectionImages;
begin
  if GNeoUIProjectImagesCache = nil then
    GNeoUIProjectImagesCache := TNeoCollectionImages.Create(nil);
  Result := GNeoUIProjectImagesCache;
end;

procedure NeoUIProjectImagesLog(const AMsg: string);
begin
  // logging intentionally disabled
end;

procedure NeoUIProjectImagesLogCollection(const AStep: string; AIcons: TNeoCollectionImages);
begin
  // logging intentionally disabled
end;

procedure NeoUIParseAppImagesFromFmx(const AFileName: string; AIcons: TNeoCollectionImages); forward;
procedure NeoUIMergeCollectionIcons(const ASource: TNeoCollectionImages; ADest: TNeoCollectionImages); forward;
function NeoUIGetProjectDprFile(const AProject: IOTAProject): string; forward;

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

function NeoUISelectProjectForAppImages: IOTAProject;
var
  LMS: IOTAModuleServices;
  LPG: IOTAProjectGroup;
  LProject: IOTAProject;
  I: Integer;
begin
  Result := NeoUIGetActiveProject;
  if (Result <> nil) and (NeoUIGetProjectDprFile(Result) <> '') then
    Exit;

  if not Supports(BorlandIDEServices, IOTAModuleServices, LMS) then
    Exit;

  LPG := LMS.GetMainProjectGroup;
  if LPG = nil then
    Exit;

  for I := 0 to LPG.ProjectCount - 1 do
  begin
    LProject := LPG.Projects[I];
    if (LProject <> nil) and (NeoUIGetProjectDprFile(LProject) <> '') then
    begin
      Result := LProject;
      Exit;
    end;
  end;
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

function NeoUIRemoveBraceComments(const AText: string): string;
var
  P1, P2: Integer;
begin
  Result := AText;
  while True do
  begin
    P1 := Pos('{', Result);
    if P1 = 0 then
      Break;
    P2 := Pos('}', Result);
    if (P2 = 0) or (P2 < P1) then
      Break;
    Delete(Result, P1, P2 - P1 + 1);
  end;
end;

procedure NeoUISplitCommaList(const AText: string; AList: TStrings);
var
  I, LStart: Integer;
  LInQuote: Boolean;
  LCh: Char;
  LPart: string;
begin
  AList.Clear;
  if AText = '' then
    Exit;

  LStart := 1;
  LInQuote := False;
  for I := 1 to Length(AText) do
  begin
    LCh := AText[I];
    if LCh = '''' then
      LInQuote := not LInQuote
    else if (LCh = ',') and not LInQuote then
    begin
      LPart := Trim(Copy(AText, LStart, I - LStart));
      if LPart <> '' then
        AList.Add(LPart);
      LStart := I + 1;
    end;
  end;

  LPart := Trim(Copy(AText, LStart, MaxInt));
  if LPart <> '' then
  begin
    if LPart[Length(LPart)] = ';' then
      Delete(LPart, Length(LPart), 1);
    AList.Add(Trim(LPart));
  end;
end;

function NeoUIResolvePasFromUsesEntry(const AEntry, AProjectDir: string): string;
var
   LToken, LLower, LRel: string;
   LQ1, LQ2, LInPos : Integer;
begin
  Result := '';
  LToken := NeoUIRemoveBraceComments(Trim(AEntry));
  if LToken = '' then
    Exit;

  LLower := LowerCase(LToken);
  LInPos := Pos(' in ', LLower);
  if LInPos > 0 then
  begin
    LQ1 := NeoUIPosFrom('''', LToken, LInPos);
    if LQ1 = 0 then
      Exit;
    LQ2 := NeoUIPosFrom('''', LToken, LQ1 + 1);
    if LQ2 <= LQ1 then
      Exit;
    LRel := Copy(LToken, LQ1 + 1, LQ2 - LQ1 - 1);
    if not SameText(ExtractFileExt(LRel), '.pas') then
      Exit;
    Result := TPath.GetFullPath(TPath.Combine(AProjectDir, LRel));
    Exit;
  end;

  if Pos(' ', LToken) > 0 then
    Exit;
  Result := TPath.GetFullPath(TPath.Combine(AProjectDir, LToken + '.pas'));
  if not FileExists(Result) then
    Result := '';
end;

procedure NeoUIMergeFmxIntoIcons(const AFmxFile: string; ASeen: TDictionary<string, Byte>; AScratch, ADest: TNeoCollectionImages);
var
  LKey: string;
  LBefore: Integer;
begin
  if AFmxFile = '' then
    Exit;
  LKey := ExpandFileName(AFmxFile);
  if not FileExists(LKey) then
  begin
    NeoUIProjectImagesLog('FMX skip (not found): ' + AFmxFile);
    Exit;
  end;
  if ASeen.ContainsKey(LowerCase(LKey)) then
  begin
    NeoUIProjectImagesLog('FMX skip (already scanned): ' + LKey);
    Exit;
  end;
  ASeen.Add(LowerCase(LKey), 0);
  NeoUIProjectImagesLog('FMX parse start: ' + LKey);
  AScratch.Clear;
  NeoUIParseAppImagesFromFmx(LKey, AScratch);
  LBefore := ADest.Count;
  NeoUIMergeCollectionIcons(AScratch, ADest);
  NeoUIProjectImagesLog(Format('FMX parse done: %d AppImages in file, dest %d -> %d', [AScratch.Count, LBefore, ADest.Count]));
end;

procedure NeoUICollectAppImagesFromDpr(const ADprFile: string; ASeen: TDictionary<string, Byte>; AScratch, ADest: TNeoCollectionImages);
var
  LLines, LEntries: TStringList;
  I, J: Integer;
  LDir, LLine, LUsesText, LPas, LFmx: string;
  LInUses: Boolean;
begin
  if (ADprFile = '') or not FileExists(ADprFile) then
  begin
    NeoUIProjectImagesLog('DPR skip: file missing or empty (' + ADprFile + ')');
    Exit;
  end;

  NeoUIProjectImagesLog('DPR collect start: ' + ADprFile);
  LDir := ExtractFilePath(ADprFile);
  LLines := TStringList.Create;
  LEntries := TStringList.Create;
  try
    LLines.LoadFromFile(ADprFile);
    LInUses := False;
    LUsesText := '';
    for I := 0 to LLines.Count - 1 do
    begin
      LLine := Trim(LLines[I]);
      if LLine = '' then
        Continue;
      if not LInUses then
      begin
        if SameText(LLine, 'uses') then
        begin
          LInUses := True;
          Continue;
        end;
        if Length(LLine) > 5 then
          if SameText(Copy(LLine, 1, 5), 'uses ') then
          begin
            LInUses := True;
            LUsesText := Trim(Copy(LLine, 6, MaxInt));
            if Pos(';', LUsesText) > 0 then
              Break;
          end;
        Continue;
      end;

      LUsesText := LUsesText + ' ' + LLine;
      if Pos(';', LLine) > 0 then
        Break;
    end;

    if LUsesText = '' then
    begin
      NeoUIProjectImagesLog('DPR collect: uses clause not found');
      Exit;
    end;

    NeoUISplitCommaList(LUsesText, LEntries);
    NeoUIProjectImagesLog(Format('DPR uses: %d entries', [LEntries.Count]));
    for J := 0 to LEntries.Count - 1 do
    begin
      NeoUIProjectImagesLog('DPR entry: ' + LEntries[J]);
      LPas := NeoUIResolvePasFromUsesEntry(LEntries[J], LDir);
      if LPas = '' then
      begin
        NeoUIProjectImagesLog('  -> pas not resolved, skip');
        Continue;
      end;
      LFmx := ChangeFileExt(LPas, '.fmx');
      NeoUIProjectImagesLog('  -> pas=' + LPas + ' fmx=' + LFmx);
      NeoUIMergeFmxIntoIcons(LFmx, ASeen, AScratch, ADest);
    end;
    NeoUIProjectImagesLog('DPR collect end');
  finally
    LEntries.Free;
    LLines.Free;
  end;
end;

function NeoUIProjectImagesSyncKey(const AProject: IOTAProject): string;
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

  if Supports(AProject, IOTAModule, LModule) then
  begin
    for I := 0 to LModule.GetModuleFileCount - 1 do
    begin
      LFileEditor := LModule.GetModuleFileEditor(I);
      if LFileEditor = nil then
        Continue;
      LFileName := LFileEditor.FileName;
      if SameText(ExtractFileExt(LFileName), '.fmx') and FileExists(LFileName) then
      begin
        LStamp := DateTimeToUnix(TFile.GetLastWriteTime(LFileName));
        if LStamp > LMaxStamp then
          LMaxStamp := LStamp;
      end;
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
        if (LFileName <> '') and SameText(ExtractFileExt(LFileName), '.fmx') and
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

procedure NeoUIAppendQuotedStringsFromLine(const ALine: string; var ATarget: string);
var
  P, LStart: Integer;
begin
  P := 1;
  while P <= Length(ALine) do
  begin
    if ALine[P] <> '''' then
    begin
      Inc(P);
      Continue;
    end;
    Inc(P);
    LStart := P;
    while P <= Length(ALine) do
    begin
      if ALine[P] <> '''' then
      begin
        Inc(P);
        Continue;
      end;
      if (P < Length(ALine)) and (ALine[P + 1] = '''') then
      begin
        ATarget := ATarget + Copy(ALine, LStart, P - LStart) + '''';
        Inc(P, 2);
        LStart := P;
        Continue;
      end;
      ATarget := ATarget + Copy(ALine, LStart, P - LStart);
      Inc(P);
      Break;
    end;
  end;
end;

function NeoUITryExtractPropName(const ALine: string; var AName: string): Boolean;
var
  LPos, LQuote, LEnd: Integer;
  LName: string;
begin
  Result := False;
  LPos := Pos('PropName', ALine);
  if LPos = 0 then
    Exit;
  LQuote := NeoUIPosFrom('''', ALine, Pos('=', ALine));
  if LQuote = 0 then
    Exit;
  LEnd := NeoUIPosFrom('''', ALine, LQuote + 1);
  if LEnd <= LQuote then
    Exit;
  LName := Copy(ALine, LQuote + 1, LEnd - LQuote - 1);
  Result := LName <> '';
  if Result then
    AName := LName;
end;

function NeoUIFmxLineIsAppImagesStart(const ALine: string): Boolean;
begin
  Result := (Pos('AppImages', ALine) > 0) and
    ((Pos('AppImages = <', ALine) > 0) or (Pos('AppImages=<', ALine) > 0));
end;

function NeoUIFmxLineIsItemEnd(const ALine: string): Boolean;
var
  LTrim: string;
begin
  LTrim := Trim(ALine);
  Result := SameText(LTrim, 'end') or SameText(LTrim, 'end>');
end;

function NeoUIFmxLineIsAppImagesBlockEnd(const ALine: string): Boolean;
var
  LTrim: string;
begin
  LTrim := Trim(ALine);
  Result := SameText(LTrim, 'end>') or SameText(LTrim, '>');
end;

function NeoUILoadFmxLines(const AFileName: string; ALines: TStringList): TEncoding;
var
  LBytes: TBytes;
  LStream: TStream;
begin
  Result := TEncoding.UTF8;
  ALines.Clear;
  LBytes := TFile.ReadAllBytes(AFileName);
  if Length(LBytes) >= 2 then
  begin
    if (LBytes[0] = $FF) and (LBytes[1] = $FE) then
      Result := TEncoding.Unicode
    else if (Length(LBytes) >= 3) and (LBytes[0] = $EF) and (LBytes[1] = $BB) and (LBytes[2] = $BF) then
      Result := TEncoding.UTF8;
  end;
  LStream := TBytesStream.Create(LBytes);
  try
    ALines.LoadFromStream(LStream, Result);
  finally
    LStream.Free;
  end;
end;

procedure NeoUIParseAppImagesFromFmx(const AFileName: string; AIcons: TNeoCollectionImages);
var
  LLines: TStringList;
  LEncoding: TEncoding;
  I: Integer;
  LLine, LTrim: string;
  LInBlock: Boolean;
  LInItem: Boolean;
  LInSVG: Boolean;
  LPropName: string;
  LPropBase64: string;
  LItem: TNeoImageItem;
  LFoundBlock: Boolean;
  LEncName: string;

  procedure FlushItem;
  begin
    if (LPropName <> '') and (LPropBase64 <> '') then
    begin
      LItem := AIcons.Add;
      LItem.PropName := LPropName;
      LItem.PropBase64 := LPropBase64;
      NeoUIProjectImagesLog(Format('  parsed icon: %s (svg len=%d)', [LPropName, Length(LPropBase64)]));
    end
    else if LPropName <> '' then
      NeoUIProjectImagesLog('  skipped icon (empty SVG): ' + LPropName)
    else if LPropBase64 <> '' then
      NeoUIProjectImagesLog(Format('  skipped item (name empty, svg len=%d)', [Length(LPropBase64)]));
    LPropName := '';
    LPropBase64 := '';
    LInSVG := False;
  end;

  function ParseLines: Boolean;
  Var
     I, LLenBefore : Integer;
  begin
    Result := False;
    LInBlock := False;
    LInItem := False;
    LPropName := '';
    LPropBase64 := '';
    LInSVG := False;

    for I := 0 to LLines.Count - 1 do
    begin
      LLine := LLines[I];
      if not LInBlock then
      begin
        if NeoUIFmxLineIsAppImagesStart(LLine) then
        begin
          LInBlock := True;
          Result := True;
          NeoUIProjectImagesLog('FMX AppImages block start at line ' + IntToStr(I + 1));
        end;
        Continue;
      end;

      LTrim := Trim(LLine);
      if NeoUIFmxLineIsAppImagesBlockEnd(LLine) then
      begin
        FlushItem;
        NeoUIProjectImagesLog('FMX AppImages block end at line ' + IntToStr(I + 1) + ' (' + LTrim + ')');
        Exit;
      end;

      if SameText(LTrim, 'item') then
      begin
        NeoUIProjectImagesLog('  item start line ' + IntToStr(I + 1));
        FlushItem;
        LInItem := True;
        Continue;
      end;

      if not LInItem then
        Continue;

      if NeoUITryExtractPropName(LLine, LPropName) then
      begin
        NeoUIProjectImagesLog('    PropName=' + LPropName + ' line ' + IntToStr(I + 1));
        LInSVG := False;
        Continue;
      end;

      if Pos('PropBase64', LLine) > 0 then
      begin
        NeoUIProjectImagesLog('    PropBase64 start line ' + IntToStr(I + 1));
        LInSVG := True;
        LLenBefore := Length(LPropBase64);
        NeoUIAppendQuotedStringsFromLine(LLine, LPropBase64);
        NeoUIProjectImagesLog(Format('    PropBase64 inline chunk len +%d', [Length(LPropBase64) - LLenBefore]));
        Continue;
      end;

      if LInSVG then
      begin
        if NeoUIFmxLineIsItemEnd(LLine) then
        begin
          NeoUIProjectImagesLog('    item end line ' + IntToStr(I + 1));
          FlushItem;
          LInItem := False;
          if SameText(LTrim, 'end>') then
            Exit;
          Continue;
        end;
        LLenBefore := Length(LPropBase64);
        NeoUIAppendQuotedStringsFromLine(LLine, LPropBase64);
        if Length(LPropBase64) <> LLenBefore then
          NeoUIProjectImagesLog(Format('    PropBase64 chunk line %d len +%d', [I + 1, Length(LPropBase64) - LLenBefore]));
      end;
    end;
    FlushItem;
  end;

begin
  if (AFileName = '') or not FileExists(AFileName) then
    Exit;

  LLines := TStringList.Create;
  try
    LEncoding := NeoUILoadFmxLines(AFileName, LLines);
    if LEncoding = TEncoding.Unicode then
      LEncName := 'UTF-16'
    else if LEncoding = TEncoding.UTF8 then
      LEncName := 'UTF-8'
    else
      LEncName := 'Default';
    NeoUIProjectImagesLog(Format('FMX load %s: %d lines, encoding=%s', [AFileName, LLines.Count, LEncName]));
    LFoundBlock := ParseLines;
    if not LFoundBlock then
    begin
      NeoUIProjectImagesLog('FMX retry with default encoding');
      LLines.LoadFromFile(AFileName, TEncoding.Default);
      LFoundBlock := ParseLines;
    end;
    if not LFoundBlock then
      NeoUIProjectImagesLog('FMX AppImages block not found in ' + AFileName);
  finally
    LLines.Free;
  end;
end;

procedure NeoUIMergeCollectionIcons(const ASource: TNeoCollectionImages; ADest: TNeoCollectionImages);
var
  Li: Integer;
  LSrc: TNeoImageItem;
  LDest: TNeoImageItem;
  LExisting: Integer;
begin
  if (ASource = nil) or (ADest = nil) then
    Exit;

  for Li := 0 to ASource.Count - 1 do
  begin
    LSrc := ASource.Items[Li];
    if LSrc.PropName = '' then
      Continue;
    LExisting := -1;
    for var Dj := 0 to ADest.Count - 1 do
      if SameText(ADest.Items[Dj].PropName, LSrc.PropName) then
      begin
        LExisting := Dj;
        Break;
      end;
    if LExisting >= 0 then
    begin
      LDest := ADest.Items[LExisting];
      LDest.PropName := LSrc.PropName;
      LDest.PropBase64 := LSrc.PropBase64;
    end
    else
    begin
      LDest := ADest.Add;
      LDest.Assign(LSrc);
    end;
  end;
end;

procedure NeoUICollectAppImagesFromDesignModules(AIcons: TNeoCollectionImages);
var
  LMS: IOTAModuleServices;
  I: Integer;
  LModule: IOTAModule;
  LFormEditor: IOTAFormEditor;
  LRootOTA: IOTAComponent;
  LINTA: INTAComponent;
  LRoot: TComponent;
  LMain: TNeoMainForm;
begin
  NeoUIProjectImagesLog('Designer collect start');
  if BorlandIDEServices = nil then
  begin
    NeoUIProjectImagesLog('Designer collect: BorlandIDEServices nil');
    Exit;
  end;
  if not Supports(BorlandIDEServices, IOTAModuleServices, LMS) then
  begin
    NeoUIProjectImagesLog('Designer collect: IOTAModuleServices not supported');
    Exit;
  end;

  for I := 0 to LMS.ModuleCount - 1 do
  begin
    LModule := LMS.Modules[I];
    if (LModule = nil) or not Supports(LModule, IOTAFormEditor, LFormEditor) then
      Continue;
    LRootOTA := LFormEditor.GetRootComponent;
    if (LRootOTA = nil) or not Supports(LRootOTA, INTAComponent, LINTA) then
      Continue;
    LRoot := LINTA.GetComponent;
    if (LRoot = nil) or not (LRoot is TNeoMainForm) then
      Continue;
    LMain := TNeoMainForm(LRoot);
    NeoUIProjectImagesLog('Designer TNeoMainForm: ' + LMain.Name + ' ClassName=' + LMain.ClassName);
    if LMain.AppImages <> nil then
    begin
      NeoUIProjectImagesLog(Format('  AppImages in memory: %d', [LMain.AppImages.Count]));
      NeoUIMergeCollectionIcons(LMain.AppImages, AIcons);
    end
    else
      NeoUIProjectImagesLog('  AppImages nil');
  end;
  NeoUIProjectImagesLog('Designer collect end');
end;

procedure NeoUICollectAppImagesFromProjectFmx(const AProject: IOTAProject; AIcons: TNeoCollectionImages);
var
  LModule: IOTAModule;
  LFileEditor: IOTAEditor;
  I: Integer;
  LFileName, LFmx, LProjFile: string;
  LScratch: TNeoCollectionImages;
  LOwner: TComponent;
  LSeen: TDictionary<string, Byte>;
begin
  if AProject = nil then
  begin
    NeoUIProjectImagesLog('Project FMX collect: no active project');
    Exit;
  end;

  LProjFile := AProject.FileName;
  NeoUIProjectImagesLog('Project FMX collect start: ' + LProjFile);

  LOwner := TComponent.Create(nil);
  LScratch := TNeoCollectionImages.Create(LOwner);
  LSeen := TDictionary<string, Byte>.Create;
  try
    NeoUICollectAppImagesFromDpr(NeoUIGetProjectDprFile(AProject), LSeen, LScratch, AIcons);

    if Supports(AProject, IOTAModule, LModule) then
    begin
      NeoUIProjectImagesLog(Format('IDE module files: %d', [LModule.GetModuleFileCount]));
      for I := 0 to LModule.GetModuleFileCount - 1 do
      begin
        LFileEditor := LModule.GetModuleFileEditor(I);
        if LFileEditor = nil then
          Continue;
        LFileName := LFileEditor.FileName;
        NeoUIProjectImagesLog('IDE module file: ' + LFileName);
        if SameText(ExtractFileExt(LFileName), '.fmx') then
          NeoUIMergeFmxIntoIcons(LFileName, LSeen, LScratch, AIcons)
        else if SameText(ExtractFileExt(LFileName), '.pas') then
        begin
          LFmx := ChangeFileExt(LFileName, '.fmx');
          NeoUIMergeFmxIntoIcons(LFmx, LSeen, LScratch, AIcons);
        end;
      end;
    end
    else
      NeoUIProjectImagesLog('Project is not IOTAModule � skip IDE file list');
    NeoUIProjectImagesLog('Project FMX collect end');
  finally
    LSeen.Free;
    LScratch.Free;
    LOwner.Free;
  end;
end;

procedure NeoUIIDESyncProjectAppImages;
var
  LProject: IOTAProject;
  LKey, LDpr: string;
  LIcons: TNeoCollectionImages;
  LOwner: TComponent;
  LRegistryNames: TList<string>;
  LName: string;
begin
  NeoUIProjectImagesLog('======== NeoUIIDESyncProjectAppImages BEGIN ========');
  if GNeoUIProjectImagesSyncing then
  begin
    NeoUIProjectImagesLog('Sync skipped: reentrant call');
    Exit;
  end;
  GNeoUIProjectImagesSyncing := True;
  try
    LProject := NeoUISelectProjectForAppImages;
    if LProject = nil then
      NeoUIProjectImagesLog('Step 1: active project = (nil)')
    else
      NeoUIProjectImagesLog('Step 1: active project = ' + LProject.FileName);

    LDpr := NeoUIGetProjectDprFile(LProject);
    if LDpr = '' then
      NeoUIProjectImagesLog('Step 2: DPR = (not found)')
    else
      NeoUIProjectImagesLog('Step 2: DPR = ' + LDpr);

    if (LProject = nil) or (LDpr = '') then
    begin
      NeoUIProjectImagesLog('Sync aborted: no application project (.dpr) available');
      Exit;
    end;

    LKey := NeoUIProjectImagesSyncKey(LProject);
    NeoUIProjectImagesLog('Step 3: sync key = ' + LKey);
    NeoUIProjectImagesLog('Step 3: previous key = ' + GNeoUIProjectImagesSyncedKey);

    LOwner := TComponent.Create(nil);
    LIcons := TNeoCollectionImages.Create(LOwner);
    try
      NeoUIProjectImagesLog('Step 4: collect from open designer forms');
      NeoUICollectAppImagesFromDesignModules(LIcons);
      NeoUIProjectImagesLogCollection('Step 4 result', LIcons);

      NeoUIProjectImagesLog('Step 5: collect from DPR / IDE module files');
      NeoUICollectAppImagesFromProjectFmx(LProject, LIcons);
      NeoUIProjectImagesLogCollection('Step 5 result (merged)', LIcons);

      NeoUIProjectImagesLog(Format('Step 6: Sync GNeoUIProjectImagesCache (%d images)', [LIcons.Count]));
      NeoUIMergeCollectionIcons(LIcons, NeoUIGetProjectImagesCache);

      GNeoUIProjectImagesSyncedKey := LKey;
      NeoUIProjectImagesLog('Step 8: cache key updated');
    finally
      LIcons.Free;
      LOwner.Free;
    end;
  finally
    GNeoUIProjectImagesSyncing := False;
    NeoUIProjectImagesLog('======== NeoUIIDESyncProjectAppImages END ========');
  end;
end;

procedure NeoUIIDEResetProjectAppImagesSync;
begin
  NeoUIProjectImagesLog('NeoUIIDEResetProjectAppImagesSync (cache cleared)');
  GNeoUIProjectImagesSyncedKey := '';
  if GNeoUIProjectImagesCache <> nil then
    GNeoUIProjectImagesCache.Clear;
end;

initialization

finalization
  if GNeoUIProjectImagesCache <> nil then
    FreeAndNil(GNeoUIProjectImagesCache);

end.
