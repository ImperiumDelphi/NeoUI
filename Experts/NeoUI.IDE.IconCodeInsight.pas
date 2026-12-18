unit NeoUI.IDE.IconCodeInsight;

{ NeoUI — autocomplete de nomes de ícone via Ctrl+Espaço
  Contextos: .Icon.Name('  |  .PrefixIcon.Name('  |  .PrefixIcon('  |
  .PrefixIconName('  |  IconName('  |  .OpenIcon('  |  .CloseIcon(' }

interface

procedure Register;
procedure UnregisterIconCodeInsight;

implementation

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  Vcl.Controls,
  Vcl.Menus,
  ToolsAPI,
  NeoUI.IDE.UninstallLog,
  NeoUI.IDE.IconDSL,
  NeoUI.IDE.IconCompletionPopup,
  NeoUI.IDE.FrameDSL,
  NeoUI.IDE.FrameCompletionPopup,
  NeoUI.IDE.FrameCodeInsight;

const
  cNeoUIIconInsightID = 'NeoUI.IconNames';

type
  TNeoUIIconSymbolList = class(TInterfacedObject, IOTACodeInsightSymbolList80)
  private
    FItems: TStringList;
    FSourceItems: TStringList;
    FFilter: string;
    procedure RebuildVisibleItems;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    function GetCount: Integer;
    function GetSymbolIsReadWrite(I: Integer): Boolean;
    function GetSymbolIsAbstract(I: Integer): Boolean;
    function GetViewerSymbolFlags(I: Integer): TOTAViewerSymbolFlags;
    function GetViewerVisibilityFlags(I: Integer): TOTAViewerVisibilityFlags;
    function GetProcDispatchFlags(I: Integer): TOTAProcDispatchFlags;
    procedure SetSortOrder(const Value: TOTASortOrder);
    function GetSortOrder: TOTASortOrder;
    function FindIdent(const AnIdent: string): Integer;
    function FindSymIndex(const Ident: string; var Index: Integer): Boolean;
    procedure SetFilter(const FilterText: string);
    function GetSymbolText(Index: Integer): string;
    function GetSymbolTypeText(Index: Integer): string;
    function GetSymbolClassText(I: Integer): string;
    function GetSymbolDocumentation(I: Integer): string;
    procedure LoadIcons(ACache: TNeoUIIconNameCache; const APrefix: string);
  end;

  TNeoUIIconCodeInsightManager = class(TInterfacedObject,
    IOTACodeInsightManager,
    IOTACodeInsightSelection)
  private
    FEnabled: Boolean;
    FSymbolList: IOTACodeInsightSymbolList80;
    FIconCache: TNeoUIIconNameCache;
    FInsertPrefix: string;
    FManagerIndex: Integer;
    function InIconNameContext(out APrefix: string): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function GetName: string;
    function GetIDString: string;
    function GetEnabled: Boolean;
    procedure SetEnabled(Value: Boolean);
    function EditorTokenValidChars(PreValidating: Boolean): TSysCharSet;
    procedure AllowCodeInsight(var Allow: Boolean; const Key: Char);
    function PreValidateCodeInsight(const Str: string): Boolean;
    function IsViewerBrowsable(Index: Integer): Boolean;
    function GetMultiSelect: Boolean;
    procedure GetSymbolList(out SymbolList: IOTACodeInsightSymbolList);
    procedure OnEditorKey(Key: Char; var CloseViewer: Boolean; var Accept: Boolean);
    function HandlesFile(const AFileName: string): Boolean;
    function GetLongestItem: string;
    procedure GetParameterList(out ParameterList: IOTACodeInsightParameterList);
    procedure GetCodeInsightType(AChar: Char; AElement: Integer; out CodeInsightType: TOTACodeInsightType; out InvokeType: TOTAInvokeType);
    function InvokeCodeCompletion(HowInvoked: TOTAInvokeType; var Str: string): Boolean;
    function InvokeParameterCodeInsight(HowInvoked: TOTAInvokeType; var SelectedIndex: Integer): Boolean;
    procedure ParameterCodeInsightAnchorPos(var EdPos: TOTAEditPos);
    function ParameterCodeInsightParamIndex(EdPos: TOTAEditPos): Integer;
    function GetHintText(HintLine, HintCol: Integer): string;
    function GotoDefinition(out AFileName: string; out ALineNum: Integer; Index: Integer): Boolean;
    procedure Done(Accepted: Boolean; out DisplayParams: Boolean);
    function GetOptionSetName: string;
    function GetDisplayName: string;
  end;

  TNeoUIIconInsightKeyBinding = class(TNotifierObject, IOTAKeyboardBinding)
  private
    procedure ExecuteIconNamePick(const Context: IOTAKeyContext; KeyCode: TShortcut;
      var BindingResult: TKeyBindingResult);
  public
    function GetBindingType: TBindingType;
    function GetDisplayName: string;
    function GetName: string;
    procedure BindKeyboard(const BindingServices: IOTAKeyBindingServices);
  end;

var
  GIconCodeInsightManager: TNeoUIIconCodeInsightManager;
  GIconCodeInsightIndex: Integer = -1;
  GIconInsightKeyBinding: TNeoUIIconInsightKeyBinding;
  GIconInsightKeyBindingIndex: Integer = -1;
  GIconInsightKeyBindingRegistered: Boolean = False;

{ TNeoUIIconSymbolList }

constructor TNeoUIIconSymbolList.Create;
begin
  inherited Create;
  FItems := TStringList.Create;
  FItems.Sorted := True;
  FSourceItems := TStringList.Create;
  FSourceItems.Sorted := True;
end;

destructor TNeoUIIconSymbolList.Destroy;
begin
  FSourceItems.Free;
  FItems.Free;
  inherited;
end;

procedure TNeoUIIconSymbolList.Clear;
begin
  FItems.Clear;
  FSourceItems.Clear;
  FFilter := '';
end;

procedure TNeoUIIconSymbolList.RebuildVisibleItems;
var
  I: Integer;
  LLowerFilter: string;
begin
  FItems.Clear;
  if FSourceItems.Count = 0 then
    Exit;

  if FFilter.IsEmpty then
  begin
    FItems.Assign(FSourceItems);
    Exit;
  end;

  LLowerFilter := LowerCase(FFilter);
  for I := 0 to FSourceItems.Count - 1 do
    if LowerCase(FSourceItems[I]).StartsWith(LLowerFilter) then
      FItems.Add(FSourceItems[I]);
end;

procedure TNeoUIIconSymbolList.LoadIcons(ACache: TNeoUIIconNameCache; const APrefix: string);
var
  LNames: TArray<string>;
  LName: string;
begin
  Clear;
  LNames := ACache.FilterByPrefix(APrefix);
  for LName in LNames do
    FSourceItems.Add(LName);
  RebuildVisibleItems;
end;

function TNeoUIIconSymbolList.GetCount: Integer;
begin
  Result := FItems.Count;
end;

function TNeoUIIconSymbolList.GetSymbolIsReadWrite(I: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIIconSymbolList.GetSymbolIsAbstract(I: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIIconSymbolList.GetViewerSymbolFlags(I: Integer): TOTAViewerSymbolFlags;
begin
  Result := TOTAViewerSymbolFlags.vsfUnknown;
end;

function TNeoUIIconSymbolList.GetViewerVisibilityFlags(I: Integer): TOTAViewerVisibilityFlags;
begin
  Result := 0;
end;

function TNeoUIIconSymbolList.GetProcDispatchFlags(I: Integer): TOTAProcDispatchFlags;
begin
  Result := pdfNone;
end;

procedure TNeoUIIconSymbolList.SetSortOrder(const Value: TOTASortOrder);
begin
end;

function TNeoUIIconSymbolList.GetSortOrder: TOTASortOrder;
begin
  Result := soAlpha;
end;

function TNeoUIIconSymbolList.FindIdent(const AnIdent: string): Integer;
begin
  Result := FItems.IndexOf(AnIdent);
  if Result < 0 then
    Result := 0;
end;

function TNeoUIIconSymbolList.FindSymIndex(const Ident: string; var Index: Integer): Boolean;
begin
  Index := FItems.IndexOf(Ident);
  Result := Index >= 0;
end;

procedure TNeoUIIconSymbolList.SetFilter(const FilterText: string);
begin
  FFilter := FilterText;
  RebuildVisibleItems;
end;

function TNeoUIIconSymbolList.GetSymbolText(Index: Integer): string;
begin
  if (Index >= 0) and (Index < FItems.Count) then
    Result := FItems[Index]
  else
    Result := '';
end;

function TNeoUIIconSymbolList.GetSymbolTypeText(Index: Integer): string;
begin
  Result := 'string';
end;

function TNeoUIIconSymbolList.GetSymbolClassText(I: Integer): string;
begin
  Result := 'const';
end;

function TNeoUIIconSymbolList.GetSymbolDocumentation(I: Integer): string;
begin
  Result := '';
end;

{ TNeoUIIconCodeInsightManager }

constructor TNeoUIIconCodeInsightManager.Create;
begin
  inherited Create;
  FEnabled := True;
  FSymbolList := TNeoUIIconSymbolList.Create as IOTACodeInsightSymbolList80;
  FIconCache := TNeoUIIconNameCache.Create;
  FInsertPrefix := '';
  FManagerIndex := -1;
end;

destructor TNeoUIIconCodeInsightManager.Destroy;
begin
  FSymbolList := nil;
  FIconCache.Free;
  inherited;
end;

function TNeoUIIconCodeInsightManager.InIconNameContext(out APrefix: string): Boolean;
begin
  Result := NeoUITryParseIconNameContext(NeoUIEditorGetTextBeforeCursor, APrefix);
end;

function TNeoUIIconCodeInsightManager.GetName: string;
begin
  Result := 'NeoUI Icon Names';
end;

function TNeoUIIconCodeInsightManager.GetDisplayName: string;
begin
  Result := GetName;
end;

function TNeoUIIconCodeInsightManager.GetIDString: string;
begin
  Result := cNeoUIIconInsightID;
end;

function TNeoUIIconCodeInsightManager.GetOptionSetName: string;
begin
  Result := 'Delphi';
end;

function TNeoUIIconCodeInsightManager.GetEnabled: Boolean;
begin
  Result := FEnabled;
end;

procedure TNeoUIIconCodeInsightManager.SetEnabled(Value: Boolean);
begin
  FEnabled := Value;
end;

function TNeoUIIconCodeInsightManager.EditorTokenValidChars(PreValidating: Boolean): TSysCharSet;
begin
  Result := ['A'..'Z', 'a'..'z', '0'..'9', '_', '-'];
end;

procedure TNeoUIIconCodeInsightManager.AllowCodeInsight(var Allow: Boolean; const Key: Char);
begin
  Allow := False;
  if not FEnabled then
    Exit;
  if not InIconNameContext(FInsertPrefix) then
    Exit;
  case Key of
    #0, 'A'..'Z', 'a'..'z', '0'..'9', '_', '-':
      Allow := True;
  end;
end;

function TNeoUIIconCodeInsightManager.PreValidateCodeInsight(const Str: string): Boolean;
begin
  Result := FEnabled and InIconNameContext(FInsertPrefix);
end;

function TNeoUIIconCodeInsightManager.IsViewerBrowsable(Index: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIIconCodeInsightManager.GetMultiSelect: Boolean;
begin
  Result := False;
end;

procedure TNeoUIIconCodeInsightManager.GetSymbolList(out SymbolList: IOTACodeInsightSymbolList);
begin
  SymbolList := FSymbolList;
end;

procedure TNeoUIIconCodeInsightManager.OnEditorKey(Key: Char; var CloseViewer, Accept: Boolean);
begin
  case Key of
    #13, #9:
      begin
        CloseViewer := True;
        Accept := True;
      end;
    #27:
      begin
        CloseViewer := True;
        Accept := False;
      end;
  else
    CloseViewer := False;
    Accept := False;
  end;
end;

function TNeoUIIconCodeInsightManager.HandlesFile(const AFileName: string): Boolean;
begin
  Result := NeoUIIsIconInsightFileName(AFileName);
end;

function TNeoUIIconCodeInsightManager.GetLongestItem: string;
var
  LName: string;
begin
  Result := 'icon';
  for LName in FIconCache.GetNames do
    if Length(LName) > Length(Result) then
      Result := LName;
end;

procedure TNeoUIIconCodeInsightManager.GetParameterList(out ParameterList: IOTACodeInsightParameterList);
begin
  ParameterList := nil;
end;

procedure TNeoUIIconCodeInsightManager.GetCodeInsightType(AChar: Char; AElement: Integer;
  out CodeInsightType: TOTACodeInsightType; out InvokeType: TOTAInvokeType);
begin
  CodeInsightType := citNone;
  InvokeType := itManual;
  if not FEnabled then
    Exit;
  if not InIconNameContext(FInsertPrefix) then
    Exit;

  case AChar of
    #0:
      begin
        CodeInsightType := citCodeInsight;
        InvokeType := itManual;
      end;
    'A'..'Z', 'a'..'z', '0'..'9', '_', '-':
      begin
        CodeInsightType := citCodeInsight;
        InvokeType := itTimer;
      end;
  end;
end;

function TNeoUIIconCodeInsightManager.InvokeCodeCompletion(HowInvoked: TOTAInvokeType; var Str: string): Boolean;
begin
  Result := False;
  if not InIconNameContext(FInsertPrefix) then
    Exit;

  Str := FInsertPrefix;
  (FSymbolList as TNeoUIIconSymbolList).LoadIcons(FIconCache, FInsertPrefix);
  Result := FSymbolList.Count > 0;
end;

function TNeoUIIconCodeInsightManager.InvokeParameterCodeInsight(HowInvoked: TOTAInvokeType;
  var SelectedIndex: Integer): Boolean;
begin
  Result := False;
end;

procedure TNeoUIIconCodeInsightManager.ParameterCodeInsightAnchorPos(var EdPos: TOTAEditPos);
begin
end;

function TNeoUIIconCodeInsightManager.ParameterCodeInsightParamIndex(EdPos: TOTAEditPos): Integer;
begin
  Result := -1;
end;

function TNeoUIIconCodeInsightManager.GetHintText(HintLine, HintCol: Integer): string;
begin
  Result := '';
end;

function TNeoUIIconCodeInsightManager.GotoDefinition(out AFileName: string; out ALineNum: Integer;
  Index: Integer): Boolean;
begin
  Result := False;
  AFileName := '';
  ALineNum := 0;
end;

procedure NeoUIClearIconInsightQueryContext;
var
  LCIServices: IOTACodeInsightServices;
begin
  if Supports(BorlandIDEServices, IOTACodeInsightServices, LCIServices) then
    LCIServices.SetQueryContext(nil, nil);
end;

procedure NeoUIInvokeNativeIconCompletion(const AEditView: IOTAEditView);
var
  LCIServices: IOTACodeInsightServices;
  LActions: IOTAEditActions;
begin
  if (AEditView = nil) or (GIconCodeInsightManager = nil) then
    Exit;
  if not Supports(BorlandIDEServices, IOTACodeInsightServices, LCIServices) then
    Exit;

  LCIServices.SetQueryContext(AEditView, GIconCodeInsightManager);
  if Supports(AEditView as IInterface, IOTAEditActions, LActions) then
    LActions.CodeCompletion(csCodelist or csManual);
end;

procedure TNeoUIIconCodeInsightManager.Done(Accepted: Boolean; out DisplayParams: Boolean);
var
  LServices: IOTACodeInsightServices;
  LViewer: IOTACodeInsightViewer;
  LEditorServices: IOTAEditorServices;
  LEditView: IOTAEditView;
  LPosition: IOTAEditPosition;
  LSelected: string;
begin
  DisplayParams := False;
  try
  if not Accepted then
    Exit;
  if not Supports(BorlandIDEServices, IOTACodeInsightServices, LServices) then
    Exit;

  LSelected := '';
  LServices.GetViewer(LViewer);
  if LViewer <> nil then
    LSelected := LViewer.GetSelectedString;

  if LSelected.IsEmpty then
    Exit;

  if not Supports(BorlandIDEServices, IOTAEditorServices, LEditorServices) then
    Exit;
  LEditView := LEditorServices.TopView;
  if LEditView = nil then
    Exit;
  LPosition := LEditView.Position;
  if LPosition = nil then
    Exit;

  Var LTextAfter : String;
  Var LDeleteRightCount : Integer;
  Var I : Integer;
  
  LTextAfter := LPosition.Read(200);
  LDeleteRightCount := 0;
  For I := 1 To Length(LTextAfter) Do
     Begin
     If LTextAfter[I] = '''' Then
        Begin
        LDeleteRightCount := I - 1;
        Break;
        End;
     If Not (LTextAfter[I] In ['A'..'Z', 'a'..'z', '0'..'9', '_', '-']) Then
        Begin
        LDeleteRightCount := I - 1;
        Break;
        End;
     End;

  if not FInsertPrefix.IsEmpty then
    LPosition.BackspaceDelete(Length(FInsertPrefix));
  if LDeleteRightCount > 0 then
    LPosition.Delete(LDeleteRightCount);
  LPosition.InsertText(LSelected);
  finally
    NeoUIClearIconInsightQueryContext;
  end;
end;

{ TNeoUIIconInsightKeyBinding — Ctrl+Espaço abre o Code Insight nativo do IDE }

procedure TNeoUIIconInsightKeyBinding.BindKeyboard(const BindingServices: IOTAKeyBindingServices);
begin
  BindingServices.AddKeyBinding([ShortCut(VK_SPACE, [ssCtrl])], ExecuteIconNamePick, nil);
end;

procedure TNeoUIIconInsightKeyBinding.ExecuteIconNamePick(const Context: IOTAKeyContext; KeyCode: TShortcut; var BindingResult: TKeyBindingResult);
Var
   LPrefix     : String;
   LEditBuffer : IOTAEditBuffer;
   LText       : String;
Begin
   BindingResult := krUnhandled;
   NeoUIUninstallLog('--- ExecuteIconNamePick: Triggered ---');
   LEditBuffer   := Context.EditBuffer;
   If LEditBuffer = Nil Then
      Begin
      NeoUIUninstallLog('ExecuteIconNamePick: EditBuffer is Nil');
      Exit;
      End;

   LText := NeoUIEditorGetTextBeforeCursorInBuffer(LEditBuffer);
   NeoUIUninstallLog('ExecuteIconNamePick: Text before cursor = "' + LText + '"');

   If NeoUITryParseFrameNameContext(LText, LPrefix) Then
      Begin
      NeoUIUninstallLog('ExecuteIconNamePick: NeoUITryParseFrameNameContext parsed prefix = "' + LPrefix + '"');
      If NeoUIShowFrameCompletion(LEditBuffer) Then
         Begin
         NeoUIUninstallLog('ExecuteIconNamePick: NeoUIShowFrameCompletion returned True (Handled)');
         BindingResult := krHandled;
         End
      Else
         Begin
         NeoUIUninstallLog('ExecuteIconNamePick: NeoUIShowFrameCompletion returned False (Unhandled)');
         End;
      Exit;
      End;

   If Not NeoUITryParseIconNameContext(LText, LPrefix) Then
      Begin
      NeoUIUninstallLog('ExecuteIconNamePick: Both NeoUITryParseFrameNameContext and NeoUITryParseIconNameContext returned False');
      Exit;
      End;

   NeoUIUninstallLog('ExecuteIconNamePick: NeoUITryParseIconNameContext parsed prefix = "' + LPrefix + '"');

   If NeoUIShowIconCompletion(LEditBuffer) Then
      Begin
      NeoUIUninstallLog('ExecuteIconNamePick: NeoUIShowIconCompletion returned True (Handled)');
      BindingResult := krHandled;
      End
   Else
      Begin
      NeoUIUninstallLog('ExecuteIconNamePick: NeoUIShowIconCompletion returned False (Unhandled)');
      End;
End;

function TNeoUIIconInsightKeyBinding.GetBindingType: TBindingType;
begin
  Result := btPartial;
end;

function TNeoUIIconInsightKeyBinding.GetDisplayName: string;
begin
  Result := 'NeoUI Icon Name Completion';
end;

function TNeoUIIconInsightKeyBinding.GetName: string;
begin
  Result := 'NeoUI.IconNameCompletion';
end;

procedure Register;
var
  LServices: IOTACodeInsightServices;
  LKeyboard: IOTAKeyboardServices;
begin
  NeoUIResetIconExpertsState;
  if GIconCodeInsightManager = nil then
    GIconCodeInsightManager := TNeoUIIconCodeInsightManager.Create;

  if (GIconCodeInsightIndex < 0) and Supports(BorlandIDEServices, IOTACodeInsightServices, LServices) then
    GIconCodeInsightIndex := LServices.AddCodeInsightManager(GIconCodeInsightManager);

  if GIconInsightKeyBinding = nil then
    GIconInsightKeyBinding := TNeoUIIconInsightKeyBinding.Create;
  if (GIconInsightKeyBindingIndex < 0) and Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
  begin
    GIconInsightKeyBindingIndex := LKeyboard.AddKeyboardBinding(GIconInsightKeyBinding);
    GIconInsightKeyBindingRegistered := GIconInsightKeyBindingIndex >= 0;
  end;
end;

procedure UnregisterIconCodeInsight;
var
  LServices: IOTACodeInsightServices;
  LKeyboard: IOTAKeyboardServices;
begin
  NeoUIUninstallEnter('UnregisterIconCodeInsight');
  try
    NeoUIClearIconInsightQueryContext;
    NeoUIUninstallLog('Ctrl+Space index=' + IntToStr(GIconInsightKeyBindingIndex));
    NeoUIUninstallEnter('RemoveKeyboardBinding Ctrl+Space');
    if (GIconInsightKeyBindingIndex >= 0) and (BorlandIDEServices <> nil) and
       Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
      LKeyboard.RemoveKeyboardBinding(GIconInsightKeyBindingIndex)
    else
      NeoUIUninstallLog('RemoveKeyboardBinding Ctrl+Space: skipped');
    NeoUIUninstallLeave('RemoveKeyboardBinding Ctrl+Space');
    GIconInsightKeyBindingIndex := -1;
    GIconInsightKeyBinding := nil;
    GIconInsightKeyBindingRegistered := False;
    NeoUIUninstallLog('CodeInsight manager index=' + IntToStr(GIconCodeInsightIndex));
    NeoUIUninstallEnter('RemoveCodeInsightManager');
    if (GIconCodeInsightIndex >= 0) and (BorlandIDEServices <> nil) and
       Supports(BorlandIDEServices, IOTACodeInsightServices, LServices) then
      LServices.RemoveCodeInsightManager(GIconCodeInsightIndex)
    else
      NeoUIUninstallLog('RemoveCodeInsightManager: skipped');
    NeoUIUninstallLeave('RemoveCodeInsightManager');
    GIconCodeInsightIndex := -1;
    GIconCodeInsightManager := nil;
  finally
    NeoUIUninstallLeave('UnregisterIconCodeInsight');
  end;
end;

end.

