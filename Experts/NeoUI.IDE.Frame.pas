Unit NeoUI.IDE.Frame;

Interface

Uses
   System.SysUtils,
   System.Classes,
   ToolsAPI,
   DesignIntf,
   DesignEditors,
   NeoUI.Frame.IDE,
   NeoUI.Widget.IDE,
   NeoUI.DataCard.IDE,
   NeoUI.NaviBarFrame.IDE,
   NeoUI.SplashFrame.IDE,
   NeoUI.LoginFrame.IDE;

Type
   TNeoUIProjectMenuItemWizard = Class(TNotifierObject, IOTAProjectMenuItemCreatorNotifier)
   Public
      Procedure AddMenu(Const Project                : IOTAProject;
                        Const IdentList              : TStrings;
                        Const ProjectManagerMenuList : IInterfaceList;
                        IsMultiSelect                : Boolean);
   End;

   TNeoUIProjectMenuItem = Class(TInterfacedObject, IOTALocalMenu, IOTAProjectManagerMenu)
   Private
      FCaption     : String;
      FName        : String;
      FVerb        : String;
      FParent      : String;
      FEnabled     : Boolean;
      FMultiSelect : Boolean;
      FPosition    : Integer;
      FProject     : IOTAProject;
   Public
      Constructor Create;
      { IOTANotifier }
      Procedure AfterSave;
      Procedure BeforeSave;
      Procedure Destroyed;
      Procedure Modified;
      { IOTALocalMenu }
      Function  GetCaption : String;
      Function  GetChecked : Boolean;
      Function  GetEnabled : Boolean;
      Function  GetHelpContext : Integer;
      Function  GetName : String;
      Function  GetParent : String;
      Function  GetPosition : Integer;
      Function  GetVerb : String;
      Procedure SetChecked(Value : Boolean);
      Procedure SetEnabled(Value : Boolean);
      Procedure SetHelpContext(Value : Integer);
      Procedure SetName(Const Value : String);
      Procedure SetParent(Const Value : String);
      Procedure SetPosition(Value : Integer);
      Procedure SetVerb(Const Value : String);
      Procedure SetCaption(Const Value : String);
      { IOTAProjectManagerMenu }
      Function  GetIsMultiSelectable : Boolean;
      Procedure SetIsMultiSelectable(Value : Boolean);
      Procedure Execute(Const MenuContextList : IInterfaceList); Overload;
      Function  PreExecute(Const MenuContextList : IInterfaceList) : Boolean;
      Function  PostExecute(Const MenuContextList : IInterfaceList) : Boolean;

      Property Caption           : String      Read GetCaption           Write SetCaption;
      Property Name              : String      Read GetName              Write SetName;
      Property Verb              : String      Read GetVerb              Write SetVerb;
      Property Parent            : String      Read GetParent            Write SetParent;
      Property Enabled           : Boolean     Read GetEnabled           Write SetEnabled;
      Property Position          : Integer     Read GetPosition          Write SetPosition;
      Property IsMultiSelectable : Boolean     Read GetIsMultiSelectable Write SetIsMultiSelectable;
      Property Project           : IOTAProject Read FProject             Write FProject;
   End;

   { Classes de criação de arquivo para OTA }
   TNeoUIFrameSourceFile = Class(TInterfacedObject, IOTAFile)
   Private
      FSource : String;
   Public
      Constructor Create(Const aSource : String);
      Function GetSource : String;
      Function GetAge : TDateTime;
   End;

   TNeoUIModuleCreator = Class(TInterfacedObject, IOTACreator, IOTAModuleCreator)
   Private
      FAncestorName : String;
   Public
      Constructor Create(Const aAncestorName : String);
      { IOTACreator }
      Function GetCreatorType : String;
      Function GetExisting : Boolean;
      Function GetFileSystem : String;
      Function GetOwner : IOTAModule;
      Function GetUnnamed : Boolean;
      Function GetShowSource : Boolean;
      { IOTAModuleCreator }
      Function  GetAncestorName : String;
      Function  GetImplFileName : String;
      Function  GetIntfFileName : String;
      Function  GetFormName : String;
      Function  GetMainForm : Boolean;
      Function  GetShowForm : Boolean;
      Procedure FormCreated(Const FormEditor : IOTAFormEditor);
      Function  NewFormFile(Const FormIdent, AncestorIdent : String) : IOTAFile;
      Function  NewImplSource(Const ModuleIdent, FormIdent, AncestorIdent : String) : IOTAFile;
      Function  NewIntfSource(Const ModuleIdent, FormIdent, AncestorIdent : String) : IOTAFile;
   End;

Procedure Register;

Implementation

Uses
   Winapi.Windows,
   Winapi.Messages,
   System.Actions,
   System.IOUtils,
   System.RegularExpressions,
   Vcl.ActnList,
   Vcl.Dialogs,
   Vcl.Forms,
   Vcl.Menus;

Type
   TNeoProjectState = (npsNotFmx, npsNeoUI, npsBlankFmx, npsNonBlankFmx);

Var
   FNotifierIndex : Integer = -1;

{ Helpers OTA para leitura/escrita em memória e inspeção do projeto }

Function ReadSourceEditorText(Const aEditor : IOTASourceEditor) : String;
Const
   C_BUF_SIZE = 4096;
Var
   LReader : IOTAEditReader;
   LPos    : Integer;
   LRead   : Integer;
   LBuf    : TBytes;
   LStream : TBytesStream;
Begin
Result := '';
If aEditor = Nil Then
   Exit;
LReader := aEditor.CreateReader;
If LReader = Nil Then
   Exit;
SetLength(LBuf, C_BUF_SIZE);
LStream := TBytesStream.Create;
Try
   LPos := 0;
   Repeat
      LRead := LReader.GetText(LPos, PAnsiChar(@LBuf[0]), C_BUF_SIZE);
      If LRead > 0 Then
         Begin
         LStream.WriteBuffer(LBuf[0], LRead);
         Inc(LPos, LRead);
         End;
   Until LRead < C_BUF_SIZE;
   If LStream.Size > 0 Then
      Result := TEncoding.UTF8.GetString(LStream.Bytes, 0, LStream.Size);
Finally
   LStream.Free;
   End;
End;

Procedure WriteSourceEditorText(Const aEditor : IOTASourceEditor; Const aNewText : String);
Var
   LWriter : IOTAEditWriter;
   LUtf8   : UTF8String;
Begin
If aEditor = Nil Then
   Exit;
LWriter := aEditor.CreateUndoableWriter;
If LWriter = Nil Then
   Exit;
LUtf8 := UTF8String(aNewText);
LWriter.DeleteTo(MaxInt);
If Length(LUtf8) > 0 Then
   LWriter.Insert(PAnsiChar(LUtf8));
LWriter := Nil;
End;

Function FindSourceEditor(Const aModule : IOTAModule) : IOTASourceEditor;
Var
   Li : Integer;
Begin
Result := Nil;
If aModule = Nil Then
   Exit;
For Li := 0 To aModule.ModuleFileCount - 1 Do
   If Supports(aModule.ModuleFileEditors[Li], IOTASourceEditor, Result) Then
      Exit;
End;

Function FindFormEditor(Const aModule : IOTAModule) : IOTAFormEditor;
Var
   Li : Integer;
Begin
Result := Nil;
If aModule = Nil Then
   Exit;
For Li := 0 To aModule.ModuleFileCount - 1 Do
   If Supports(aModule.ModuleFileEditors[Li], IOTAFormEditor, Result) Then
      Exit;
End;

Function GetModuleTextNoOpen(Const aModuleInfo : IOTAModuleInfo; Out aOpenModule : IOTAModule) : String;
Var
   LModSvc   : IOTAModuleServices;
   LSourceEd : IOTASourceEditor;
   LFileName : String;
Begin
Result      := '';
aOpenModule := Nil;
If aModuleInfo = Nil Then
   Exit;
LFileName := aModuleInfo.FileName;
If Supports(BorlandIDEServices, IOTAModuleServices, LModSvc) Then
   Begin
   If LFileName <> '' Then
      aOpenModule := LModSvc.FindModule(LFileName);
   If (aOpenModule = Nil) And (aModuleInfo.FormName <> '') Then
      aOpenModule := LModSvc.FindFormModule(aModuleInfo.FormName);
   End;
If aOpenModule <> Nil Then
   Begin
   LSourceEd := FindSourceEditor(aOpenModule);
   If LSourceEd <> Nil Then
      Exit(ReadSourceEditorText(LSourceEd));
   End;
If (LFileName <> '') And TFile.Exists(LFileName) Then
   Try
      Result := TFile.ReadAllText(LFileName, TEncoding.UTF8);
   Except
      Result := '';
      End;
End;

Function StripPascalComments(Const aText : String) : String;
Var
   LS : String;
Begin
LS := TRegEx.Replace(aText, '\{\$(?:[^}]*)\}', '');
LS := TRegEx.Replace(LS, '\{[^}]*\}', '');
LS := TRegEx.Replace(LS, '\(\*[\s\S]*?\*\)', '');
LS := TRegEx.Replace(LS, '//[^\r\n]*', '');
Result := LS;
End;

Function IsFormUnitBlank(Const aPasSource : String; Const aOpenModule : IOTAModule;
   Const aPasFileName : String) : Boolean;
Var
   LClean    : String;
   LMatch    : TMatch;
   LBody     : String;
   LImplIdx  : Integer;
   LImplBody : String;
   LFormEd   : IOTAFormEditor;
   LRootComp : IOTAComponent;
   LFmxPath  : String;
   LFmxText  : String;
Begin
Result := False;
If aPasSource.Trim = '' Then
   Exit;

{ 1. A classe principal precisa herdar diretamente de TForm }
LClean := StripPascalComments(aPasSource);
LMatch := TRegEx.Match(LClean,
   '=\s*class\s*\(\s*TForm\s*\)([\s\S]*?)\bend\s*;',
   [roIgnoreCase]);
If Not LMatch.Success Then
   Exit;

{ 2. Corpo da classe deve conter apenas seções vazias (private/public/protected/published) }
LBody := TRegEx.Replace(LMatch.Groups[1].Value,
   '\b(strict\s+)?(private|protected|public|published)\b',
   '',
   [roIgnoreCase]);
If LBody.Trim <> '' Then
   Exit;

{ 3. Seção implementation não deve conter nenhum método ou código implementado }
LImplIdx := Pos('implementation', LowerCase(LClean));
If LImplIdx > 0 Then
   Begin
   LImplBody := Copy(LClean, LImplIdx + Length('implementation'), MaxInt);
   LImplBody := TRegEx.Replace(LImplBody, '\bend\s*\.\s*$', '', [roIgnoreCase]);
   If TRegEx.IsMatch(LImplBody, '\b(procedure|function|constructor|destructor|initialization|finalization)\b', [roIgnoreCase]) Then
      Exit;
   End;

{ 4. O .fmx não pode conter componentes filhos }
If aOpenModule <> Nil Then
   Begin
   LFormEd := FindFormEditor(aOpenModule);
   If LFormEd <> Nil Then
      Begin
      LRootComp := LFormEd.GetRootComponent;
      If (LRootComp <> Nil) And (LRootComp.GetComponentCount > 0) Then
         Exit;
      End;
   End
Else If aPasFileName <> '' Then
   Begin
   LFmxPath := ChangeFileExt(aPasFileName, '.fmx');
   If TFile.Exists(LFmxPath) Then
      Begin
      Try
         LFmxText := TFile.ReadAllText(LFmxPath, TEncoding.UTF8);
         If TRegEx.Matches(LFmxText, '^\s*object\s+', [roIgnoreCase, roMultiLine]).Count > 1 Then
            Exit;
      Except
         End;
      End;
   End;

Result := True;
End;

Function AnalyzeProject(Const aProject : IOTAProject; Out aMainFormInfo : IOTAModuleInfo) : TNeoProjectState;
Var
   Li           : Integer;
   LInfo        : IOTAModuleInfo;
   LOpenMod     : IOTAModule;
   LSrc         : String;
   LFormCount   : Integer;
   LFirstForm   : IOTAModuleInfo;
   LFirstSrc    : String;
   LFirstMod    : IOTAModule;
   LExt         : String;
   LIsFmx       : Boolean;
Begin
aMainFormInfo := Nil;
Result        := npsNotFmx;
If aProject = Nil Then
   Exit;

LExt := LowerCase(ExtractFileExt(aProject.FileName));
If LExt = '.dpk' Then
   Exit;

LIsFmx := SameText(aProject.FrameworkType, 'FMX');
LFormCount := 0;
LFirstForm := Nil;
LFirstSrc  := '';
LFirstMod  := Nil;

For Li := 0 To aProject.GetModuleCount - 1 Do
   Begin
   LInfo := aProject.GetModule(Li);
   If LInfo = Nil Then
      Continue;
   If (LInfo.FormName = '') And (LInfo.DesignClass = '') Then
      Continue;

   Inc(LFormCount);
   LSrc := GetModuleTextNoOpen(LInfo, LOpenMod);

   If (Not LIsFmx) And TRegEx.IsMatch(LSrc, '\{\$R\s+\*\.fmx\}', [roIgnoreCase]) Then
      LIsFmx := True;

   If TRegEx.IsMatch(LSrc, '=\s*class\s*\(\s*TNeoMainForm\s*\)', [roIgnoreCase]) Then
      Begin
      aMainFormInfo := LInfo;
      Exit(npsNeoUI);
      End;

   If LFirstForm = Nil Then
      Begin
      LFirstForm := LInfo;
      LFirstSrc  := LSrc;
      LFirstMod  := LOpenMod;
      End;
   End;

If Not LIsFmx Then
   Exit(npsNotFmx);

If (LFormCount = 1) And (LFirstForm <> Nil) And
   IsFormUnitBlank(LFirstSrc, LFirstMod, LFirstForm.FileName) Then
   Begin
   aMainFormInfo := LFirstForm;
   Result        := npsBlankFmx;
   End
Else
   Result := npsNonBlankFmx;
End;

Procedure EnableSkiaInProject(Const aProject : IOTAProject);
Var
   LOptCfg   : IOTAProjectOptionsConfigurations;
   LBaseCfg  : IOTABuildConfiguration;
   LDprEd    : IOTASourceEditor;
   LDprText  : String;
   LUsesM    : TMatch;
   LBeginM   : TMatch;
   LInsert   : String;
   LModified : Boolean;
Begin
If aProject = Nil Then
   Exit;

{ 1. Ativa a configuração Skia = true no projeto (equivalente ao Enable Skia da IDE) }
If Supports(aProject.ProjectOptions, IOTAProjectOptionsConfigurations, LOptCfg) Then
   Begin
   LBaseCfg := LOptCfg.BaseConfiguration;
   If LBaseCfg <> Nil Then
      Try
         LBaseCfg.SetValue('Skia', 'true');
      Except
         End;
   End;

{ 2. Injeta Skia.FMX e GlobalUseSkia := True no buffer em memória do .dpr }
LDprEd := FindSourceEditor(aProject);
If LDprEd = Nil Then
   Exit;

LDprText  := ReadSourceEditorText(LDprEd);
LModified := False;

If Not TRegEx.IsMatch(LDprText, '\bSkia\.FMX\b', [roIgnoreCase]) Then
   Begin
   LUsesM := TRegEx.Match(LDprText, '\buses\b\s*', [roIgnoreCase]);
   If LUsesM.Success Then
      Begin
      LInsert :=
         '{$IF Defined(SKIA) And Not Defined(iOS)}' + sLineBreak +
         '  Skia.FMX,' + sLineBreak +
         '  {$ENDIF}' + sLineBreak + '  ';
      Insert(LInsert, LDprText, LUsesM.Index + LUsesM.Length);
      LModified := True;
      End;
   End;

If Not TRegEx.IsMatch(LDprText, '\bGlobalUseSkia\b', [roIgnoreCase]) Then
   Begin
   LBeginM := TRegEx.Match(LDprText, '\bbegin\b[ \t]*(\r?\n)?', [roIgnoreCase]);
   If LBeginM.Success Then
      Begin
      LInsert :=
         '  {$IF Defined(SKIA) And Not Defined(iOS)}' + sLineBreak +
         '  GlobalUseSkia := True;' + sLineBreak +
         '  GlobalUseSkiaRasterWhenAvailable := False;' + sLineBreak +
         '  {$ENDIF}' + sLineBreak;
      Insert(LInsert, LDprText, LBeginM.Index + LBeginM.Length);
      LModified := True;
      End;
   End;

If LModified Then
   WriteSourceEditorText(LDprEd, LDprText);
End;

Function ResolveOpenModule(Const aMainInfo : IOTAModuleInfo) : IOTAModule;
Var
   LModSvc : IOTAModuleServices;
Begin
Result := Nil;
If aMainInfo = Nil Then
   Exit;
If Supports(BorlandIDEServices, IOTAModuleServices, LModSvc) Then
   Begin
   If aMainInfo.FileName <> '' Then
      Result := LModSvc.FindModule(aMainInfo.FileName);
   If (Result = Nil) And (aMainInfo.FormName <> '') Then
      Result := LModSvc.FindFormModule(aMainInfo.FormName);
   End;
If Result = Nil Then
   Result := aMainInfo.OpenModule;
End;

Function TryExecuteAltF12InActionList(Const aList : TCustomActionList; Const aAltF12 : TShortCut) : Boolean;
Var
   Li   : Integer;
   LAct : TContainedAction;
   LCus : TCustomAction;
Begin
Result := False;
If aList = Nil Then
   Exit;
For Li := 0 To aList.ActionCount - 1 Do
   Begin
   LAct := aList.Actions[Li];
   If LAct Is TCustomAction Then
      Begin
      LCus := TCustomAction(LAct);
      If (LCus.ShortCut = aAltF12) Or
         (LCus.SecondaryShortCuts.IndexOfShortCut(aAltF12) >= 0) Then
         Begin
         LCus.Update;
         If LCus.Enabled Then
            Begin
            Result := LCus.Execute;
            If Result Then
               Exit;
            End;
         End;
      End;
   End;
End;

Function TryExecuteAltF12InOwner(Const aOwner : TComponent; Const aAltF12 : TShortCut) : Boolean;
Var
   Li : Integer;
Begin
Result := False;
If aOwner = Nil Then
   Exit;
For Li := 0 To aOwner.ComponentCount - 1 Do
   If aOwner.Components[Li] Is TCustomActionList Then
      If TryExecuteAltF12InActionList(TCustomActionList(aOwner.Components[Li]), aAltF12) Then
         Exit(True);
End;

Function TryExecuteAltF12InMenu(Const aItem : TMenuItem; Const aAltF12 : TShortCut) : Boolean;
Var
   Li : Integer;
Begin
Result := False;
If aItem = Nil Then
   Exit;
If (aItem.ShortCut = aAltF12) And aItem.Enabled And aItem.Visible Then
   Begin
   aItem.Click;
   Exit(True);
   End;
For Li := 0 To aItem.Count - 1 Do
   If TryExecuteAltF12InMenu(aItem.Items[Li], aAltF12) Then
      Exit(True);
End;

Function TryTriggerViewAsTextOrForm : Boolean;
Var
   LAltF12  : TShortCut;
   LNta     : INTAServices;
   LTarget  : HWND;
   LLParam  : LPARAM;
Begin
Result  := False;
LAltF12 := Vcl.Menus.ShortCut(VK_F12, [ssAlt]);

{ 1. Procura na janela ativa do editor/designer (TEditWindow) }
If TryExecuteAltF12InOwner(Screen.ActiveCustomForm, LAltF12) Then
   Exit(True);

{ 2. Procura na ActionList global da IDE e no MainForm }
If Supports(BorlandIDEServices, INTAServices, LNta) Then
   Begin
   If TryExecuteAltF12InActionList(LNta.ActionList, LAltF12) Then
      Exit(True);
   If (LNta.MainMenu <> Nil) And TryExecuteAltF12InMenu(LNta.MainMenu.Items, LAltF12) Then
      Exit(True);
   End;
If TryExecuteAltF12InOwner(Application.MainForm, LAltF12) Then
   Exit(True);

{ 3. Fallback: envia Alt+F12 (WM_SYSKEYDOWN/WM_SYSKEYUP) para o controle focado }
LTarget := GetFocus;
If (LTarget = 0) And (Screen.ActiveCustomForm <> Nil) Then
   LTarget := Screen.ActiveCustomForm.Handle;
If LTarget <> 0 Then
   Begin
   LLParam := (MapVirtualKey(VK_F12, MAPVK_VK_TO_VSC) Shl 16) Or $20000001;
   SendMessage(LTarget, WM_SYSKEYDOWN, VK_F12, LLParam);
   SendMessage(LTarget, WM_SYSKEYUP,   VK_F12, LLParam Or LPARAM($C0000000));
   Result := True;
   End;
End;

Procedure ReloadFormDesignerDeferred;
Begin
{ Nenhuma interface OTA (IOTAModule/IOTAFormEditor/IOTASourceEditor) pode estar
  retida na pilha durante SwapSourceFormView, caso contrario ToolUtils.TOTAClass.BeforeDestruction
  dispara excecao ao destruir o TFormEditor antigo. }
TThread.ForceQueue(Nil,
   Procedure
   Begin
   If TryTriggerViewAsTextOrForm Then
      Begin
      TThread.ForceQueue(Nil,
         Procedure
         Begin
         TryTriggerViewAsTextOrForm;
         End);
      End;
   End);
End;

Procedure EnableNeoUIInProject(Const aProject : IOTAProject);
Var
   LMainInfo : IOTAModuleInfo;
   LState    : TNeoProjectState;
   LModule   : IOTAModule;
   LSourceEd : IOTASourceEditor;
   LFormEd   : IOTAFormEditor;
   LPasText  : String;
   LIntfIdx  : Integer;
   LUsesM    : TMatch;
   LClassM   : TMatch;
   LSemiPos  : Integer;
   LHasForm  : Boolean;
Begin
LState := AnalyzeProject(aProject, LMainInfo);
If (LState <> npsBlankFmx) Or (LMainInfo = Nil) Then
   Exit;

{ 1. Habilita Skia na configuração do projeto e no .dpr em memória }
EnableSkiaInProject(aProject);

{ 2. Obtém o módulo já aberto em memória (ou abre caso fechado) }
LModule := ResolveOpenModule(LMainInfo);
If LModule = Nil Then
   Exit;

LSourceEd := FindSourceEditor(LModule);
If LSourceEd = Nil Then
   Exit;

LPasText := ReadSourceEditorText(LSourceEd);

{ 2a. Adiciona NeoUI.MainForm na cláusula uses da Interface }
If Not TRegEx.IsMatch(LPasText, '\bNeoUI\.MainForm\b', [roIgnoreCase]) Then
   Begin
   LIntfIdx := Pos('interface', LowerCase(LPasText));
   If LIntfIdx > 0 Then
      Begin
      LUsesM := TRegEx.Create('\buses\b([\s\S]*?);', [roIgnoreCase]).Match(LPasText, LIntfIdx);
      If LUsesM.Success Then
         Begin
         LSemiPos := LUsesM.Index + LUsesM.Length - 1;
         Insert(',' + sLineBreak + '  NeoUI.MainForm', LPasText, LSemiPos);
         End;
      End;
   End;

{ 2b. Altera a herança de TForm para TNeoMainForm }
LClassM := TRegEx.Match(LPasText, '(=\s*class\s*\(\s*)TForm(\s*\))', [roIgnoreCase]);
If LClassM.Success Then
   LPasText := Copy(LPasText, 1, LClassM.Index - 1) +
               LClassM.Groups[1].Value + 'TNeoMainForm' + LClassM.Groups[2].Value +
               Copy(LPasText, LClassM.Index + LClassM.Length, MaxInt);

WriteSourceEditorText(LSourceEd, LPasText);

{ 3. Traz o Form Designer para frente e libera TODAS as interfaces OTA antes do reload }
LFormEd  := FindFormEditor(LModule);
LHasForm := (LFormEd <> Nil);
If LHasForm Then
   Begin
   LFormEd.MarkModified;
   LFormEd.Show;
   End
Else
   LSourceEd.Show;

LFormEd   := Nil;
LSourceEd := Nil;
LModule   := Nil;
LMainInfo := Nil;

If LHasForm Then
   ReloadFormDesignerDeferred;
End;

Procedure Register;
Begin
If FNotifierIndex = -1 Then
   FNotifierIndex := (BorlandIDEServices As IOTAProjectManager).AddMenuItemCreatorNotifier(TNeoUIProjectMenuItemWizard.Create);

RegisterCustomModule(TNeoIDEFrame, TCustomModule);
RegisterCustomModule(TNeoIDEWidget, TCustomModule);
RegisterCustomModule(TNeoIDEClickableWidget, TCustomModule);
RegisterCustomModule(TNeoIDEDataCard, TCustomModule);
RegisterCustomModule(TNeoIDENaviBarFrame, TCustomModule);
RegisterCustomModule(TNeoIDESplashFrame, TCustomModule);
RegisterCustomModule(TNeoIDELoginFrame, TCustomModule);
End;

Procedure RemoveNotifier;
Begin
If FNotifierIndex > -1 Then
   Begin
   If Assigned(BorlandIDEServices) Then
      (BorlandIDEServices As IOTAProjectManager).RemoveMenuItemCreatorNotifier(FNotifierIndex);
   FNotifierIndex := -1;
   End;
End;

{ TNeoUIProjectMenuItemWizard }

Procedure TNeoUIProjectMenuItemWizard.AddMenu(Const Project                : IOTAProject;
                                              Const IdentList              : TStrings;
                                              Const ProjectManagerMenuList : IInterfaceList;
                                              IsMultiSelect                : Boolean);
Var
   LMainItem  : TNeoUIProjectMenuItem;
   LSubItem   : TNeoUIProjectMenuItem;
   LState     : TNeoProjectState;
   LMainInfo  : IOTAModuleInfo;
Begin
If IsMultiSelect Or (Project = Nil) Then
   Exit;
If IdentList.IndexOf('ProjectContainer') = -1 Then
   Exit;

LState := AnalyzeProject(Project, LMainInfo);

Case LState Of
   npsNeoUI:
      Begin
      LMainItem := TNeoUIProjectMenuItem.Create;
      LMainItem.Caption := 'NeoUI';
      LMainItem.Verb    := 'NeoUIMainMenu';
      LMainItem.Name    := 'NeoUIMainMenu';
      LMainItem.Project := Project;
      ProjectManagerMenuList.Add(LMainItem);

      LSubItem := TNeoUIProjectMenuItem.Create;
      LSubItem.Caption := 'New Frame';
      LSubItem.Verb    := 'NeoUINewFrame';
      LSubItem.Name    := 'NeoUINewFrameMenu';
      LSubItem.Parent  := 'NeoUIMainMenu';
      ProjectManagerMenuList.Add(LSubItem);

      LSubItem := TNeoUIProjectMenuItem.Create;
      LSubItem.Caption := 'New Widget';
      LSubItem.Verb    := 'NeoUINewWidget';
      LSubItem.Name    := 'NeoUINewWidgetMenu';
      LSubItem.Parent  := 'NeoUIMainMenu';
      ProjectManagerMenuList.Add(LSubItem);

      LSubItem := TNeoUIProjectMenuItem.Create;
      LSubItem.Caption := 'New Clickable Widget';
      LSubItem.Verb    := 'NeoUINewClickableWidget';
      LSubItem.Name    := 'NeoUINewClickableWidgetMenu';
      LSubItem.Parent  := 'NeoUIMainMenu';
      ProjectManagerMenuList.Add(LSubItem);

      LSubItem := TNeoUIProjectMenuItem.Create;
      LSubItem.Caption := 'New DataCard';
      LSubItem.Verb    := 'NeoUINewDataCard';
      LSubItem.Name    := 'NeoUINewDataCardMenu';
      LSubItem.Parent  := 'NeoUIMainMenu';
      ProjectManagerMenuList.Add(LSubItem);

      LSubItem := TNeoUIProjectMenuItem.Create;
      LSubItem.Caption := 'New NaviBarFrame';
      LSubItem.Verb    := 'NeoUINewNaviBarFrame';
      LSubItem.Name    := 'NeoUINewNaviBarFrameMenu';
      LSubItem.Parent  := 'NeoUIMainMenu';
      ProjectManagerMenuList.Add(LSubItem);

      LSubItem := TNeoUIProjectMenuItem.Create;
      LSubItem.Caption := 'New SplashFrame';
      LSubItem.Verb    := 'NeoUINewSplashFrame';
      LSubItem.Name    := 'NeoUINewSplashFrameMenu';
      LSubItem.Parent  := 'NeoUIMainMenu';
      ProjectManagerMenuList.Add(LSubItem);

      LSubItem := TNeoUIProjectMenuItem.Create;
      LSubItem.Caption := 'New LoginFrame';
      LSubItem.Verb    := 'NeoUINewLoginFrame';
      LSubItem.Name    := 'NeoUINewLoginFrameMenu';
      LSubItem.Parent  := 'NeoUIMainMenu';
      ProjectManagerMenuList.Add(LSubItem);
      End;

   npsBlankFmx, npsNonBlankFmx:
      Begin
      LMainItem := TNeoUIProjectMenuItem.Create;
      LMainItem.Caption := 'Enable NeoUI';
      LMainItem.Verb    := 'NeoUIEnable';
      LMainItem.Name    := 'NeoUIEnableMenu';
      LMainItem.Enabled := (LState = npsBlankFmx);
      LMainItem.Project := Project;
      ProjectManagerMenuList.Add(LMainItem);
      End;
   End;
End;

{ TNeoUIProjectMenuItem }

Constructor TNeoUIProjectMenuItem.Create;
Begin
Inherited Create;
FEnabled := True;
End;

Procedure TNeoUIProjectMenuItem.AfterSave; Begin End;
Procedure TNeoUIProjectMenuItem.BeforeSave; Begin End;
Procedure TNeoUIProjectMenuItem.Destroyed; Begin End;

Procedure TNeoUIProjectMenuItem.Execute(Const MenuContextList : IInterfaceList);
Var
   LModuleServices : IOTAModuleServices;
   LTargetProj     : IOTAProject;
Begin
If Self.Verb = 'NeoUIEnable' Then
   Begin
   If FProject <> Nil Then
      LTargetProj := FProject
   Else
      LTargetProj := GetActiveProject;
   { Adia 1 tick na UI thread para o menu de contexto do Project Manager fechar
     antes de alternar o Form Designer (View as Text -> View as Form). }
   TThread.ForceQueue(Nil,
      Procedure
      Begin
      EnableNeoUIInProject(LTargetProj);
      End);
   End
Else If Self.Verb = 'NeoUINewFrame' Then
   Begin
   LModuleServices := (BorlandIDEServices As IOTAModuleServices);
   LModuleServices.CreateModule(TNeoUIModuleCreator.Create('TNeoIDEFrame'));
   End
Else If Self.Verb = 'NeoUINewWidget' Then
   Begin
   LModuleServices := (BorlandIDEServices As IOTAModuleServices);
   LModuleServices.CreateModule(TNeoUIModuleCreator.Create('TNeoIDEWidget'));
   End
Else If Self.Verb = 'NeoUINewClickableWidget' Then
   Begin
   LModuleServices := (BorlandIDEServices As IOTAModuleServices);
   LModuleServices.CreateModule(TNeoUIModuleCreator.Create('TNeoIDEClickableWidget'));
   End
Else If Self.Verb = 'NeoUINewDataCard' Then
   Begin
   LModuleServices := (BorlandIDEServices As IOTAModuleServices);
   LModuleServices.CreateModule(TNeoUIModuleCreator.Create('TNeoIDEDataCard'));
   End
Else If Self.Verb = 'NeoUINewNaviBarFrame' Then
   Begin
   LModuleServices := (BorlandIDEServices As IOTAModuleServices);
   LModuleServices.CreateModule(TNeoUIModuleCreator.Create('TNeoIDENaviBarFrame'));
   End
Else If Self.Verb = 'NeoUINewSplashFrame' Then
   Begin
   LModuleServices := (BorlandIDEServices As IOTAModuleServices);
   LModuleServices.CreateModule(TNeoUIModuleCreator.Create('TNeoIDESplashFrame'));
   End
Else If Self.Verb = 'NeoUINewLoginFrame' Then
   Begin
   LModuleServices := (BorlandIDEServices As IOTAModuleServices);
   LModuleServices.CreateModule(TNeoUIModuleCreator.Create('TNeoIDELoginFrame'));
   End;
End;

Function TNeoUIProjectMenuItem.PostExecute(Const MenuContextList : IInterfaceList) : Boolean;
Begin
Result := True;
End;

Function TNeoUIProjectMenuItem.PreExecute(Const MenuContextList : IInterfaceList) : Boolean;
Begin
Result := True;
End;

Function  TNeoUIProjectMenuItem.GetCaption : String; Begin Result := FCaption; End;
Function  TNeoUIProjectMenuItem.GetChecked : Boolean; Begin Result := False; End;
Function  TNeoUIProjectMenuItem.GetEnabled : Boolean; Begin Result := FEnabled; End;
Function  TNeoUIProjectMenuItem.GetHelpContext : Integer; Begin Result := 0; End;
Function  TNeoUIProjectMenuItem.GetIsMultiSelectable : Boolean; Begin Result := FMultiSelect; End;
Function  TNeoUIProjectMenuItem.GetName : String; Begin Result := FName; End;
Function  TNeoUIProjectMenuItem.GetParent : String; Begin Result := FParent; End;
Function  TNeoUIProjectMenuItem.GetPosition : Integer; Begin Result := FPosition; End;
Function  TNeoUIProjectMenuItem.GetVerb : String; Begin Result := FVerb; End;
Procedure TNeoUIProjectMenuItem.Modified; Begin End;
Procedure TNeoUIProjectMenuItem.SetCaption(Const Value : String); Begin FCaption := Value; End;
Procedure TNeoUIProjectMenuItem.SetChecked(Value : Boolean); Begin End;
Procedure TNeoUIProjectMenuItem.SetEnabled(Value : Boolean); Begin FEnabled := Value; End;
Procedure TNeoUIProjectMenuItem.SetHelpContext(Value : Integer); Begin End;
Procedure TNeoUIProjectMenuItem.SetIsMultiSelectable(Value : Boolean); Begin FMultiSelect := Value; End;
Procedure TNeoUIProjectMenuItem.SetName(Const Value : String); Begin FName := Value; End;
Procedure TNeoUIProjectMenuItem.SetParent(Const Value : String); Begin FParent := Value; End;
Procedure TNeoUIProjectMenuItem.SetPosition(Value : Integer); Begin FPosition := Value; End;
Procedure TNeoUIProjectMenuItem.SetVerb(Const Value : String); Begin FVerb := Value; End;

{ TNeoUIFrameSourceFile }

Constructor TNeoUIFrameSourceFile.Create(Const aSource : String);
Begin
Inherited Create;
FSource := aSource;
End;

Function TNeoUIFrameSourceFile.GetSource : String;
Begin
Result := FSource;
End;

Function TNeoUIFrameSourceFile.GetAge : TDateTime;
Begin
Result := -1;
End;

{ TNeoUIModuleCreator }

Constructor TNeoUIModuleCreator.Create(Const aAncestorName : String);
Begin
Inherited Create;
FAncestorName := aAncestorName;
End;

Function TNeoUIModuleCreator.GetCreatorType : String;
Begin
Result := sForm;
End;

Function TNeoUIModuleCreator.GetExisting : Boolean;
Begin
Result := False;
End;

Function TNeoUIModuleCreator.GetFileSystem : String;
Begin
Result := '';
End;

Function TNeoUIModuleCreator.GetOwner : IOTAModule;
Begin
Result := GetActiveProject;
End;

Function TNeoUIModuleCreator.GetUnnamed : Boolean;
Begin
Result := True;
End;

Function TNeoUIModuleCreator.GetShowSource : Boolean;
Begin
Result := True;
End;

Function TNeoUIModuleCreator.GetAncestorName : String;
Begin
Result := FAncestorName;
End;

Function TNeoUIModuleCreator.GetImplFileName : String;
Begin
Result := '';
End;

Function TNeoUIModuleCreator.GetIntfFileName : String;
Begin
Result := '';
End;

Function TNeoUIModuleCreator.GetFormName : String;
Begin
Result := '';
End;

Function TNeoUIModuleCreator.GetMainForm : Boolean;
Begin
Result := False;
End;

Function TNeoUIModuleCreator.GetShowForm : Boolean;
Begin
Result := True;
End;

Procedure TNeoUIModuleCreator.FormCreated(Const FormEditor : IOTAFormEditor);
Begin
End;

Function TNeoUIModuleCreator.NewFormFile(Const FormIdent, AncestorIdent : String) : IOTAFile;
Var
   LSource : String;
Begin
LSource := 'object ' + FormIdent + ': T' + FormIdent + #13#10 +
           '  Size.Width = 320.000000000000000000'#13#10 +
           '  Size.Height = 480.000000000000000000'#13#10 +
           'end';
Result := TNeoUIFrameSourceFile.Create(LSource);
End;

Function TNeoUIModuleCreator.NewImplSource(Const ModuleIdent, FormIdent, AncestorIdent : String) : IOTAFile;
Var
   LSource : String;
Begin
LSource := 'unit ' + ModuleIdent + ';'#13#10#13#10 +
           'interface'#13#10#13#10 +
           'uses'#13#10 +
           '   System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, System.Rtti,'#13#10 +
           '   FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,'#13#10 +
           '   NeoUI.Interfaces,'#13#10 +
           '   NeoUI.FrameBase,'#13#10 +
           '   NeoUI.DataCard,'#13#10 +
           '   NeoUI.Widget,'#13#10 +
           '   NeoUI.NaviBarFrame,'#13#10 +
           '   NeoUI.SplashFrame,'#13#10 +
           '   NeoUI.LoginFrame,'#13#10 +
           '   NeoUI.Frame.IDE,'#13#10 +
           '   NeoUI.Widget.IDE,'#13#10 +
           '   NeoUI.DataCard.IDE,'#13#10 +
           '   NeoUI.NaviBarFrame.IDE,'#13#10 +
           '   NeoUI.SplashFrame.IDE,'#13#10 +
           '   NeoUI.LoginFrame.IDE;'#13#10#13#10 +
           'type'#13#10 +
           '  T' + FormIdent + ' = class(' + AncestorIdent + ')'#13#10 +
           '  private'#13#10 +
           '  public'#13#10 +
           '  end;'#13#10#13#10 +
           'var'#13#10 +
           '   ' + FormIdent + ': T' + FormIdent + ';'#13#10#13#10 +
           'implementation'#13#10#13#10 +
           '{$R *.fmx}'#13#10#13#10 +
           'initialization'#13#10 +
           '   RegisterClass(T' + FormIdent + ');'#13#10#13#10 +
           'end.';
Result := TNeoUIFrameSourceFile.Create(LSource);
End;

Function TNeoUIModuleCreator.NewIntfSource(Const ModuleIdent, FormIdent, AncestorIdent : String) : IOTAFile;
Begin
Result := Nil;
End;

Initialization

Finalization
RemoveNotifier;

End.
