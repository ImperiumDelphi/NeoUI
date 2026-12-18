unit NeoUI.IDE.ImageCodeInsight;

{ NeoUI — autocomplete de nomes de ícone em .Icon.Name(' via Ctrl+Espaço }

interface

procedure Register;
procedure UnregisterImageCodeInsight;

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
  NeoUI.IDE.ImageDSL,
  NeoUI.IDE.ImageCompletionPopup;

const
  cNeoUIIconInsightID = 'NeoUI.ImageNames';

type
  TNeoUIImageSymbolList = class(TInterfacedObject, IOTACodeInsightSymbolList80)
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
    procedure LoadIcons(ACache: TNeoUIImageNameCache; const APrefix: string);
  end;

  TNeoUIImageCodeInsightManager = class(TInterfacedObject,
    IOTACodeInsightManager,
    IOTACodeInsightSelection)
  private
    FEnabled: Boolean;
    FSymbolList: IOTACodeInsightSymbolList80;
    FIconCache: TNeoUIImageNameCache;
    FInsertPrefix: string;
    FManagerIndex: Integer;
    function InImageNameContext(out APrefix: string): Boolean;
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

  TNeoUIImageInsightKeyBinding = class(TNotifierObject, IOTAKeyboardBinding)
  private
    procedure ExecuteImageNamePick(const Context: IOTAKeyContext; KeyCode: TShortcut;
      var BindingResult: TKeyBindingResult);
  public
    function GetBindingType: TBindingType;
    function GetDisplayName: string;
    function GetName: string;
    procedure BindKeyboard(const BindingServices: IOTAKeyBindingServices);
  end;

var
  GImageCodeInsightManager: TNeoUIImageCodeInsightManager;
  GImageCodeInsightIndex: Integer = -1;
  GImageInsightKeyBinding: TNeoUIImageInsightKeyBinding;
  GImageInsightKeyBindingIndex: Integer = -1;
  GImageInsightKeyBindingRegistered: Boolean = False;

{ TNeoUIImageSymbolList }

constructor TNeoUIImageSymbolList.Create;
begin
  inherited Create;
  FItems := TStringList.Create;
  FItems.Sorted := True;
  FSourceItems := TStringList.Create;
  FSourceItems.Sorted := True;
end;

destructor TNeoUIImageSymbolList.Destroy;
begin
  FSourceItems.Free;
  FItems.Free;
  inherited;
end;

procedure TNeoUIImageSymbolList.Clear;
begin
  FItems.Clear;
  FSourceItems.Clear;
  FFilter := '';
end;

procedure TNeoUIImageSymbolList.RebuildVisibleItems;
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

procedure TNeoUIImageSymbolList.LoadIcons(ACache: TNeoUIImageNameCache; const APrefix: string);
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

function TNeoUIImageSymbolList.GetCount: Integer;
begin
  Result := FItems.Count;
end;

function TNeoUIImageSymbolList.GetSymbolIsReadWrite(I: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIImageSymbolList.GetSymbolIsAbstract(I: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIImageSymbolList.GetViewerSymbolFlags(I: Integer): TOTAViewerSymbolFlags;
begin
  Result := TOTAViewerSymbolFlags.vsfUnknown;
end;

function TNeoUIImageSymbolList.GetViewerVisibilityFlags(I: Integer): TOTAViewerVisibilityFlags;
begin
  Result := 0;
end;

function TNeoUIImageSymbolList.GetProcDispatchFlags(I: Integer): TOTAProcDispatchFlags;
begin
  Result := pdfNone;
end;

procedure TNeoUIImageSymbolList.SetSortOrder(const Value: TOTASortOrder);
begin
end;

function TNeoUIImageSymbolList.GetSortOrder: TOTASortOrder;
begin
  Result := soAlpha;
end;

function TNeoUIImageSymbolList.FindIdent(const AnIdent: string): Integer;
begin
  Result := FItems.IndexOf(AnIdent);
  if Result < 0 then
    Result := 0;
end;

function TNeoUIImageSymbolList.FindSymIndex(const Ident: string; var Index: Integer): Boolean;
begin
  Index := FItems.IndexOf(Ident);
  Result := Index >= 0;
end;

procedure TNeoUIImageSymbolList.SetFilter(const FilterText: string);
begin
  FFilter := FilterText;
  RebuildVisibleItems;
end;

function TNeoUIImageSymbolList.GetSymbolText(Index: Integer): string;
begin
  if (Index >= 0) and (Index < FItems.Count) then
    Result := FItems[Index]
  else
    Result := '';
end;

function TNeoUIImageSymbolList.GetSymbolTypeText(Index: Integer): string;
begin
  Result := 'string';
end;

function TNeoUIImageSymbolList.GetSymbolClassText(I: Integer): string;
begin
  Result := 'const';
end;

function TNeoUIImageSymbolList.GetSymbolDocumentation(I: Integer): string;
begin
  Result := '';
end;

{ TNeoUIImageCodeInsightManager }

constructor TNeoUIImageCodeInsightManager.Create;
begin
  inherited Create;
  FEnabled := True;
  FSymbolList := TNeoUIImageSymbolList.Create as IOTACodeInsightSymbolList80;
  FIconCache := TNeoUIImageNameCache.Create;
  FInsertPrefix := '';
  FManagerIndex := -1;
end;

destructor TNeoUIImageCodeInsightManager.Destroy;
begin
  FSymbolList := nil;
  FIconCache.Free;
  inherited;
end;

function TNeoUIImageCodeInsightManager.InImageNameContext(out APrefix: string): Boolean;
begin
  Result := NeoUITryParseImageNameContext(NeoUIEditorGetTextBeforeCursor, APrefix);
end;

function TNeoUIImageCodeInsightManager.GetName: string;
begin
  Result := 'NeoUI Image Names';
end;

function TNeoUIImageCodeInsightManager.GetDisplayName: string;
begin
  Result := GetName;
end;

function TNeoUIImageCodeInsightManager.GetIDString: string;
begin
  Result := cNeoUIIconInsightID;
end;

function TNeoUIImageCodeInsightManager.GetOptionSetName: string;
begin
  Result := 'Delphi';
end;

function TNeoUIImageCodeInsightManager.GetEnabled: Boolean;
begin
  Result := FEnabled;
end;

procedure TNeoUIImageCodeInsightManager.SetEnabled(Value: Boolean);
begin
  FEnabled := Value;
end;

function TNeoUIImageCodeInsightManager.EditorTokenValidChars(PreValidating: Boolean): TSysCharSet;
begin
  Result := ['A'..'Z', 'a'..'z', '0'..'9', '_', '-'];
end;

procedure TNeoUIImageCodeInsightManager.AllowCodeInsight(var Allow: Boolean; const Key: Char);
begin
  Allow := False;
  if not FEnabled then
    Exit;
  if not InImageNameContext(FInsertPrefix) then
    Exit;
  case Key of
    #0, 'A'..'Z', 'a'..'z', '0'..'9', '_', '-':
      Allow := True;
  end;
end;

function TNeoUIImageCodeInsightManager.PreValidateCodeInsight(const Str: string): Boolean;
begin
  Result := FEnabled and InImageNameContext(FInsertPrefix);
end;

function TNeoUIImageCodeInsightManager.IsViewerBrowsable(Index: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIImageCodeInsightManager.GetMultiSelect: Boolean;
begin
  Result := False;
end;

procedure TNeoUIImageCodeInsightManager.GetSymbolList(out SymbolList: IOTACodeInsightSymbolList);
begin
  SymbolList := FSymbolList;
end;

procedure TNeoUIImageCodeInsightManager.OnEditorKey(Key: Char; var CloseViewer, Accept: Boolean);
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

function TNeoUIImageCodeInsightManager.HandlesFile(const AFileName: string): Boolean;
begin
  Result := NeoUIIsImageInsightFileName(AFileName);
end;

function TNeoUIImageCodeInsightManager.GetLongestItem: string;
var
  LName: string;
begin
  Result := 'icon';
  for LName in FIconCache.GetNames do
    if Length(LName) > Length(Result) then
      Result := LName;
end;

procedure TNeoUIImageCodeInsightManager.GetParameterList(out ParameterList: IOTACodeInsightParameterList);
begin
  ParameterList := nil;
end;

procedure TNeoUIImageCodeInsightManager.GetCodeInsightType(AChar: Char; AElement: Integer;
  out CodeInsightType: TOTACodeInsightType; out InvokeType: TOTAInvokeType);
begin
  CodeInsightType := citNone;
  InvokeType := itManual;
  if not FEnabled then
    Exit;
  if not InImageNameContext(FInsertPrefix) then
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

function TNeoUIImageCodeInsightManager.InvokeCodeCompletion(HowInvoked: TOTAInvokeType; var Str: string): Boolean;
begin
  Result := False;
  if not InImageNameContext(FInsertPrefix) then
    Exit;

  Str := FInsertPrefix;
  (FSymbolList as TNeoUIImageSymbolList).LoadIcons(FIconCache, FInsertPrefix);
  Result := FSymbolList.Count > 0;
end;

function TNeoUIImageCodeInsightManager.InvokeParameterCodeInsight(HowInvoked: TOTAInvokeType;
  var SelectedIndex: Integer): Boolean;
begin
  Result := False;
end;

procedure TNeoUIImageCodeInsightManager.ParameterCodeInsightAnchorPos(var EdPos: TOTAEditPos);
begin
end;

function TNeoUIImageCodeInsightManager.ParameterCodeInsightParamIndex(EdPos: TOTAEditPos): Integer;
begin
  Result := -1;
end;

function TNeoUIImageCodeInsightManager.GetHintText(HintLine, HintCol: Integer): string;
begin
  Result := '';
end;

function TNeoUIImageCodeInsightManager.GotoDefinition(out AFileName: string; out ALineNum: Integer;
  Index: Integer): Boolean;
begin
  Result := False;
  AFileName := '';
  ALineNum := 0;
end;

procedure NeoUIClearImageInsightQueryContext;
var
  LCIServices: IOTACodeInsightServices;
begin
  if Supports(BorlandIDEServices, IOTACodeInsightServices, LCIServices) then
    LCIServices.SetQueryContext(nil, nil);
end;

procedure NeoUIInvokeNativeImageCompletion(const AEditView: IOTAEditView);
var
  LCIServices: IOTACodeInsightServices;
  LActions: IOTAEditActions;
begin
  if (AEditView = nil) or (GImageCodeInsightManager = nil) then
    Exit;
  if not Supports(BorlandIDEServices, IOTACodeInsightServices, LCIServices) then
    Exit;

  LCIServices.SetQueryContext(AEditView, GImageCodeInsightManager);
  if Supports(AEditView as IInterface, IOTAEditActions, LActions) then
    LActions.CodeCompletion(csCodelist or csManual);
end;

procedure TNeoUIImageCodeInsightManager.Done(Accepted: Boolean; out DisplayParams: Boolean);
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
    NeoUIClearImageInsightQueryContext;
  end;
end;

{ TNeoUIImageInsightKeyBinding — Ctrl+Espaço abre o Code Insight nativo do IDE }

procedure TNeoUIImageInsightKeyBinding.BindKeyboard(const BindingServices: IOTAKeyBindingServices);
begin
  BindingServices.AddKeyBinding([ShortCut(VK_SPACE, [ssCtrl])], ExecuteImageNamePick, nil);
end;

procedure TNeoUIImageInsightKeyBinding.ExecuteImageNamePick(const Context: IOTAKeyContext; KeyCode: TShortcut; var BindingResult: TKeyBindingResult);
Var
   LPrefix     : String;
   LEditBuffer : IOTAEditBuffer;
   LText       : String;
Begin
   BindingResult := krUnhandled;
   NeoUIUninstallLog('--- ExecuteImageNamePick: Triggered ---');
   LEditBuffer   := Context.EditBuffer;
   If LEditBuffer = Nil Then
      Begin
      NeoUIUninstallLog('ExecuteImageNamePick: EditBuffer is Nil');
      Exit;
      End;

   LText := NeoUIEditorGetTextBeforeCursorInBuffer(LEditBuffer);
   NeoUIUninstallLog('ExecuteImageNamePick: Text before cursor = "' + LText + '"');

   If Not NeoUITryParseImageNameContext(LText, LPrefix) Then
      Begin
      NeoUIUninstallLog('ExecuteImageNamePick: NeoUITryParseImageNameContext returned False');
      Exit;
      End;

   NeoUIUninstallLog('ExecuteImageNamePick: NeoUITryParseImageNameContext parsed prefix = "' + LPrefix + '"');

   If NeoUIShowImageCompletion(LEditBuffer) Then
      Begin
      NeoUIUninstallLog('ExecuteImageNamePick: NeoUIShowImageCompletion returned True (Handled)');
      BindingResult := krHandled;
      End
   Else
      Begin
      NeoUIUninstallLog('ExecuteImageNamePick: NeoUIShowImageCompletion returned False (Unhandled)');
      End;
End;

function TNeoUIImageInsightKeyBinding.GetBindingType: TBindingType;
begin
  Result := btPartial;
end;

function TNeoUIImageInsightKeyBinding.GetDisplayName: string;
begin
  Result := 'NeoUI Image Name Completion';
end;

function TNeoUIImageInsightKeyBinding.GetName: string;
begin
  Result := 'NeoUI.ImageNameCompletion';
end;

procedure Register;
var
  LServices: IOTACodeInsightServices;
  LKeyboard: IOTAKeyboardServices;
begin
  NeoUIResetImageExpertsState;
  if GImageCodeInsightManager = nil then
    GImageCodeInsightManager := TNeoUIImageCodeInsightManager.Create;

  if (GImageCodeInsightIndex < 0) and Supports(BorlandIDEServices, IOTACodeInsightServices, LServices) then
    GImageCodeInsightIndex := LServices.AddCodeInsightManager(GImageCodeInsightManager);

  if GImageInsightKeyBinding = nil then
    GImageInsightKeyBinding := TNeoUIImageInsightKeyBinding.Create;
  if (GImageInsightKeyBindingIndex < 0) and Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
  begin
    GImageInsightKeyBindingIndex := LKeyboard.AddKeyboardBinding(GImageInsightKeyBinding);
    GImageInsightKeyBindingRegistered := GImageInsightKeyBindingIndex >= 0;
  end;
end;

procedure UnregisterImageCodeInsight;
var
  LServices: IOTACodeInsightServices;
  LKeyboard: IOTAKeyboardServices;
begin
  NeoUIUninstallEnter('UnregisterImageCodeInsight');
  try
    NeoUIClearImageInsightQueryContext;
    NeoUIUninstallLog('Ctrl+Space index=' + IntToStr(GImageInsightKeyBindingIndex));
    NeoUIUninstallEnter('RemoveKeyboardBinding Ctrl+Space');
    if (GImageInsightKeyBindingIndex >= 0) and (BorlandIDEServices <> nil) and
       Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
      LKeyboard.RemoveKeyboardBinding(GImageInsightKeyBindingIndex)
    else
      NeoUIUninstallLog('RemoveKeyboardBinding Ctrl+Space: skipped');
    NeoUIUninstallLeave('RemoveKeyboardBinding Ctrl+Space');
    GImageInsightKeyBindingIndex := -1;
    GImageInsightKeyBinding := nil;
    GImageInsightKeyBindingRegistered := False;
    NeoUIUninstallLog('CodeInsight manager index=' + IntToStr(GImageCodeInsightIndex));
    NeoUIUninstallEnter('RemoveCodeInsightManager');
    if (GImageCodeInsightIndex >= 0) and (BorlandIDEServices <> nil) and
       Supports(BorlandIDEServices, IOTACodeInsightServices, LServices) then
      LServices.RemoveCodeInsightManager(GImageCodeInsightIndex)
    else
      NeoUIUninstallLog('RemoveCodeInsightManager: skipped');
    NeoUIUninstallLeave('RemoveCodeInsightManager');
    GImageCodeInsightIndex := -1;
    GImageCodeInsightManager := nil;
  finally
    NeoUIUninstallLeave('UnregisterImageCodeInsight');
  end;
end;

end.

