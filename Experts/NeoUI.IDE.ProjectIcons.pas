unit NeoUI.IDE.ProjectIcons;

{ NeoUI IDE   carrega AppIcons via .dpr (uses) + designer + .fmx em NeoIcons para wizard / Code Insight }

interface

procedure NeoUIIDESyncProjectAppIcons;
procedure NeoUIIDEResetProjectAppIconsSync;

implementation

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.DateUtils,
  System.Generics.Collections,
  ToolsAPI,
  NeoUI.MainForm,
  NeoUI.CoreIcon;

var
  GNeoUIProjectIconsSyncedKey: string = '';
  GNeoUIProjectIconsSyncing: Boolean = False;

procedure NeoUIProjectIconsLog(const AMsg: string);
begin
  // logging intentionally disabled
end;

procedure NeoUIProjectIconsLogCollection(const AStep: string; AIcons: TNeoCollectionIcons);
begin
  // logging intentionally disabled
end;

procedure NeoUIParseAppIconsFromFmx(const AFileName: string; AIcons: TNeoCollectionIcons); forward;
procedure NeoUIMergeCollectionIcons(const ASource: TNeoCollectionIcons; ADest: TNeoCollectionIcons); forward;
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

Function NeoUIGetFormEditor(Const AModule : IOTAModule) : IOTAFormEditor;
Var
   J       : Integer;
   LEditor : IOTAEditor;
Begin
Result := Nil;
If AModule = Nil Then
   Exit;
For J := 0 To AModule.GetModuleFileCount - 1 Do
   Begin
   LEditor := AModule.GetModuleFileEditor(J);
   If (LEditor <> Nil) And Supports(LEditor, IOTAFormEditor, Result) Then
      Exit;
   End;
End;

Function NeoUIGetTopEditorFileName : String;
Var
   LES : IOTAEditorServices;
   LBuf : IOTAEditBuffer;
Begin
Result := '';
If (BorlandIDEServices = Nil) Or (Not Supports(BorlandIDEServices, IOTAEditorServices, LES)) Then
   Exit;
LBuf := LES.TopBuffer;
If LBuf <> Nil Then
   Result := LBuf.FileName;
End;

Function NeoUIProjectContainsFile(Const AProject : IOTAProject; Const AFileName : String) : Boolean;
Var
   I     : Integer;
   LInfo : IOTAModuleInfo;
   LDir  : String;
Begin
Result := False;
If (AProject = Nil) Or (AFileName = '') Then
   Exit;
For I := 0 To AProject.GetModuleCount - 1 Do
   Begin
   LInfo := AProject.GetModule(I);
   If (LInfo <> Nil) And SameText(LInfo.FileName, AFileName) Then
      Exit(True);
   End;
LDir := ExtractFilePath(AProject.FileName);
If (LDir <> '') And AFileName.StartsWith(LDir, True) Then
   Result := True;
End;

Function NeoUISelectProjectForAppIcons : IOTAProject;
Var
   LMS      : IOTAModuleServices;
   LPG      : IOTAProjectGroup;
   LProject : IOTAProject;
   LTopFile : String;
   I        : Integer;
Begin
Result := Nil;
If (BorlandIDEServices <> Nil) And Supports(BorlandIDEServices, IOTAModuleServices, LMS) Then
   Begin
   LTopFile := NeoUIGetTopEditorFileName;
   LPG      := LMS.GetMainProjectGroup;
   If (LPG <> Nil) And (LTopFile <> '') Then
      For I := 0 To LPG.ProjectCount - 1 Do
         Begin
         LProject := LPG.Projects[I];
         If (LProject <> Nil) And (NeoUIGetProjectDprFile(LProject) <> '') And
            NeoUIProjectContainsFile(LProject, LTopFile) Then
            Exit(LProject);
         End;
   End;

Result := NeoUIGetActiveProject;
If (Result <> Nil) And (NeoUIGetProjectDprFile(Result) <> '') Then
   Exit;

If Not Supports(BorlandIDEServices, IOTAModuleServices, LMS) Then
   Exit;

LPG := LMS.GetMainProjectGroup;
If LPG = Nil Then
   Exit;

For I := 0 To LPG.ProjectCount - 1 Do
   Begin
   LProject := LPG.Projects[I];
   If (LProject <> Nil) And (NeoUIGetProjectDprFile(LProject) <> '') Then
      Exit(LProject);
   End;
End;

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

procedure NeoUIMergeFmxIntoIcons(const AFmxFile: string; ASeen: TDictionary<string, Byte>; AScratch, ADest: TNeoCollectionIcons);
var
  LKey: string;
  LBefore: Integer;
begin
  if AFmxFile = '' then
    Exit;
  LKey := ExpandFileName(AFmxFile);
  if not FileExists(LKey) then
  begin
    NeoUIProjectIconsLog('FMX skip (not found): ' + AFmxFile);
    Exit;
  end;
  if ASeen.ContainsKey(LowerCase(LKey)) then
  begin
    NeoUIProjectIconsLog('FMX skip (already scanned): ' + LKey);
    Exit;
  end;
  ASeen.Add(LowerCase(LKey), 0);
  NeoUIProjectIconsLog('FMX parse start: ' + LKey);
  AScratch.Clear;
  NeoUIParseAppIconsFromFmx(LKey, AScratch);
  LBefore := ADest.Count;
  NeoUIMergeCollectionIcons(AScratch, ADest);
  NeoUIProjectIconsLog(Format('FMX parse done: %d AppIcons in file, dest %d -> %d', [AScratch.Count, LBefore, ADest.Count]));
end;

procedure NeoUICollectAppIconsFromDpr(const ADprFile: string; ASeen: TDictionary<string, Byte>; AScratch, ADest: TNeoCollectionIcons);
var
  LLines, LEntries: TStringList;
  I, J: Integer;
  LDir, LLine, LUsesText, LPas, LFmx: string;
  LInUses: Boolean;
begin
  if (ADprFile = '') or not FileExists(ADprFile) then
  begin
    NeoUIProjectIconsLog('DPR skip: file missing or empty (' + ADprFile + ')');
    Exit;
  end;

  NeoUIProjectIconsLog('DPR collect start: ' + ADprFile);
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
      NeoUIProjectIconsLog('DPR collect: uses clause not found');
      Exit;
    end;

    NeoUISplitCommaList(LUsesText, LEntries);
    NeoUIProjectIconsLog(Format('DPR uses: %d entries', [LEntries.Count]));
    for J := 0 to LEntries.Count - 1 do
    begin
      NeoUIProjectIconsLog('DPR entry: ' + LEntries[J]);
      LPas := NeoUIResolvePasFromUsesEntry(LEntries[J], LDir);
      if LPas = '' then
      begin
        NeoUIProjectIconsLog('  -> pas not resolved, skip');
        Continue;
      end;
      LFmx := ChangeFileExt(LPas, '.fmx');
      NeoUIProjectIconsLog('  -> pas=' + LPas + ' fmx=' + LFmx);
      NeoUIMergeFmxIntoIcons(LFmx, ASeen, AScratch, ADest);
    end;
    NeoUIProjectIconsLog('DPR collect end');
  finally
    LEntries.Free;
    LLines.Free;
  end;
end;

function NeoUIProjectIconsSyncKey(const AProject: IOTAProject): string;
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

Function NeoUIFmxLineIsAppIconsStart(Const ALine : String) : Boolean;
Begin
Result := (Pos('AppIcons', ALine) > 0) And
   (Pos('<>', ALine) = 0) And
   ((Pos('AppIcons = <', ALine) > 0) Or (Pos('AppIcons=<', ALine) > 0));
End;

function NeoUIFmxLineIsItemEnd(const ALine: string): Boolean;
var
  LTrim: string;
begin
  LTrim := Trim(ALine);
  Result := SameText(LTrim, 'end') or SameText(LTrim, 'end>');
end;

function NeoUIFmxLineIsAppIconsBlockEnd(const ALine: string): Boolean;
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

procedure NeoUIParseAppIconsFromFmx(const AFileName: string; AIcons: TNeoCollectionIcons);
var
  LLines: TStringList;
  LEncoding: TEncoding;
  I: Integer;
  LLine, LTrim: string;
  LInBlock: Boolean;
  LInItem: Boolean;
  LInSVG: Boolean;
  LPropName: string;
  LPropSVG: string;
  LItem: TNeoIconItem;
  LFoundBlock: Boolean;
  LEncName: string;

  procedure FlushItem;
  begin
    if (LPropName <> '') and (LPropSVG <> '') then
    begin
      LItem := AIcons.Add;
      LItem.PropName := LPropName;
      LItem.PropSVG := LPropSVG;
      NeoUIProjectIconsLog(Format('  parsed icon: %s (svg len=%d)', [LPropName, Length(LPropSVG)]));
    end
    else if LPropName <> '' then
      NeoUIProjectIconsLog('  skipped icon (empty SVG): ' + LPropName)
    else if LPropSVG <> '' then
      NeoUIProjectIconsLog(Format('  skipped item (name empty, svg len=%d)', [Length(LPropSVG)]));
    LPropName := '';
    LPropSVG := '';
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
    LPropSVG := '';
    LInSVG := False;

    for I := 0 to LLines.Count - 1 do
    begin
      LLine := LLines[I];
      if not LInBlock then
      begin
        if NeoUIFmxLineIsAppIconsStart(LLine) then
        begin
          LInBlock := True;
          Result := True;
          NeoUIProjectIconsLog('FMX AppIcons block start at line ' + IntToStr(I + 1));
        end;
        Continue;
      end;

      LTrim := Trim(LLine);
      if NeoUIFmxLineIsAppIconsBlockEnd(LLine) then
      begin
        FlushItem;
        NeoUIProjectIconsLog('FMX AppIcons block end at line ' + IntToStr(I + 1) + ' (' + LTrim + ')');
        Exit;
      end;

      if SameText(LTrim, 'item') then
      begin
        NeoUIProjectIconsLog('  item start line ' + IntToStr(I + 1));
        FlushItem;
        LInItem := True;
        Continue;
      end;

      If Not LInItem Then
         Continue;

      If NeoUIFmxLineIsItemEnd(LLine) Then
         Begin
         NeoUIProjectIconsLog('    item end line ' + IntToStr(I + 1));
         FlushItem;
         LInItem := False;
         If SameText(LTrim, 'end>') Then
            Exit;
         Continue;
         End;

      If NeoUITryExtractPropName(LLine, LPropName) Then
         Begin
         NeoUIProjectIconsLog('    PropName=' + LPropName + ' line ' + IntToStr(I + 1));
         LInSVG := False;
         Continue;
         End;

      If Pos('PropSVG', LLine) > 0 Then
         Begin
         NeoUIProjectIconsLog('    PropSVG start line ' + IntToStr(I + 1));
         LInSVG := True;
         LLenBefore := Length(LPropSVG);
         NeoUIAppendQuotedStringsFromLine(LLine, LPropSVG);
         NeoUIProjectIconsLog(Format('    PropSVG inline chunk len +%d', [Length(LPropSVG) - LLenBefore]));
         Continue;
         End;

      If LInSVG Then
         Begin
         LLenBefore := Length(LPropSVG);
         NeoUIAppendQuotedStringsFromLine(LLine, LPropSVG);
         If Length(LPropSVG) <> LLenBefore Then
            NeoUIProjectIconsLog(Format('    PropSVG chunk line %d len +%d', [I + 1, Length(LPropSVG) - LLenBefore]));
         End;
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
    NeoUIProjectIconsLog(Format('FMX load %s: %d lines, encoding=%s', [AFileName, LLines.Count, LEncName]));
    LFoundBlock := ParseLines;
    if not LFoundBlock then
    begin
      NeoUIProjectIconsLog('FMX retry with default encoding');
      LLines.LoadFromFile(AFileName, TEncoding.Default);
      LFoundBlock := ParseLines;
    end;
    if not LFoundBlock then
      NeoUIProjectIconsLog('FMX AppIcons block not found in ' + AFileName);
  finally
    LLines.Free;
  end;
end;

procedure NeoUIMergeCollectionIcons(const ASource: TNeoCollectionIcons; ADest: TNeoCollectionIcons);
var
  Li: Integer;
  LSrc: TNeoIconItem;
  LDest: TNeoIconItem;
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
      LDest.PropSVG := LSrc.PropSVG;
    end
    else
    begin
      LDest := ADest.Add;
      LDest.Assign(LSrc);
    end;
  end;
end;

Function NeoUICollectAppIconsFromDesignModules(AIcons : TNeoCollectionIcons;
   ASeen : TDictionary<String, Byte>) : Integer;
Var
   LMS         : IOTAModuleServices;
   I           : Integer;
   LModule     : IOTAModule;
   LFormEditor : IOTAFormEditor;
   LRootOTA    : IOTAComponent;
   LINTA       : INTAComponent;
   LRoot       : TComponent;
   LMain       : TNeoMainForm;
   LFmxKey     : String;
Begin
Result := 0;
NeoUIProjectIconsLog('Designer collect start');
If BorlandIDEServices = Nil Then
   Exit;
If Not Supports(BorlandIDEServices, IOTAModuleServices, LMS) Then
   Exit;

For I := 0 To LMS.ModuleCount - 1 Do
   Begin
   LModule := LMS.Modules[I];
   If LModule = Nil Then
      Continue;
   LFormEditor := NeoUIGetFormEditor(LModule);
   If LFormEditor = Nil Then
      Continue;
   LRootOTA := LFormEditor.GetRootComponent;
   If (LRootOTA = Nil) Or (Not Supports(LRootOTA, INTAComponent, LINTA)) Then
      Continue;
   LRoot := LINTA.GetComponent;
   If (LRoot = Nil) Or (Not (LRoot Is TNeoMainForm)) Then
      Continue;
   Inc(Result);
   LMain := TNeoMainForm(LRoot);
   If (ASeen <> Nil) And (LFormEditor.FileName <> '') Then
      Begin
      LFmxKey := LowerCase(ExpandFileName(ChangeFileExt(LFormEditor.FileName, '.fmx')));
      ASeen.AddOrSetValue(LFmxKey, 1);
      End;
   NeoUIProjectIconsLog('Designer TNeoMainForm: ' + LMain.Name + ' ClassName=' + LMain.ClassName);
   If LMain.AppIcons <> Nil Then
      Begin
      NeoUIProjectIconsLog(Format('  AppIcons in memory: %d', [LMain.AppIcons.Count]));
      NeoUIMergeCollectionIcons(LMain.AppIcons, AIcons);
      End;
   End;
NeoUIProjectIconsLog('Designer collect end');
End;

Procedure NeoUICollectAppIconsFromProjectFmx(Const AProject : IOTAProject;
   ASeen : TDictionary<String, Byte>; AIcons : TNeoCollectionIcons);
Var
   LModule     : IOTAModule;
   LFileEditor : IOTAEditor;
   I           : Integer;
   LFileName   : String;
   LFmx        : String;
   LProjFile   : String;
   LScratch    : TNeoCollectionIcons;
   LOwner      : TComponent;
Begin
If AProject = Nil Then
   Exit;

LProjFile := AProject.FileName;
NeoUIProjectIconsLog('Project FMX collect start: ' + LProjFile);

LOwner   := TComponent.Create(Nil);
LScratch := TNeoCollectionIcons.Create(LOwner);
Try
   NeoUICollectAppIconsFromDpr(NeoUIGetProjectDprFile(AProject), ASeen, LScratch, AIcons);

   If Supports(AProject, IOTAModule, LModule) Then
      Begin
      For I := 0 To LModule.GetModuleFileCount - 1 Do
         Begin
         LFileEditor := LModule.GetModuleFileEditor(I);
         If LFileEditor = Nil Then
            Continue;
         LFileName := LFileEditor.FileName;
         If SameText(ExtractFileExt(LFileName), '.fmx') Then
            NeoUIMergeFmxIntoIcons(LFileName, ASeen, LScratch, AIcons)
         Else If SameText(ExtractFileExt(LFileName), '.pas') Then
            Begin
            LFmx := ChangeFileExt(LFileName, '.fmx');
            NeoUIMergeFmxIntoIcons(LFmx, ASeen, LScratch, AIcons);
            End;
         End;
      End;
Finally
   LScratch.Free;
   LOwner.Free;
   End;
End;

Procedure NeoUIIDESyncProjectAppIcons;
Var
   LProject     : IOTAProject;
   LKey, LDpr   : String;
   LIcons       : TNeoCollectionIcons;
   LOwner       : TComponent;
   LSeen        : TDictionary<String, Byte>;
   LDesignCount : Integer;
Begin
NeoUIProjectIconsLog('======== NeoUIIDESyncProjectAppIcons BEGIN ========');
If GNeoUIProjectIconsSyncing Then
   Exit;
GNeoUIProjectIconsSyncing := True;
Try
   LProject := NeoUISelectProjectForAppIcons;
   LDpr     := NeoUIGetProjectDprFile(LProject);

   LOwner := TComponent.Create(Nil);
   LIcons := TNeoCollectionIcons.Create(LOwner);
   LSeen  := TDictionary<String, Byte>.Create;
   Try
      LDesignCount := NeoUICollectAppIconsFromDesignModules(LIcons, LSeen);

      If (LProject = Nil) Or (LDpr = '') Then
         Begin
         If LDesignCount = 0 Then
            Exit;
         End
      Else
         Begin
         LKey := NeoUIProjectIconsSyncKey(LProject);
         NeoUICollectAppIconsFromProjectFmx(LProject, LSeen, LIcons);
         GNeoUIProjectIconsSyncedKey := LKey;
         End;

      NeoIcons.SyncProjectIcons(LIcons);
   Finally
      LSeen.Free;
      LIcons.Free;
      LOwner.Free;
      End;
Finally
   GNeoUIProjectIconsSyncing := False;
   NeoUIProjectIconsLog('======== NeoUIIDESyncProjectAppIcons END ========');
   End;
End;

procedure NeoUIIDEResetProjectAppIconsSync;
begin
  NeoUIProjectIconsLog('NeoUIIDEResetProjectAppIconsSync (cache cleared)');
  GNeoUIProjectIconsSyncedKey := '';
end;

end.
