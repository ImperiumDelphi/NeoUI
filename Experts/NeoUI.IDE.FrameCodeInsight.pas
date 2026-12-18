unit NeoUI.IDE.FrameCodeInsight;

{ NeoUI — autocomplete de nomes de frames }

interface

uses
  ToolsAPI;

procedure RegisterFrameCodeInsight;
procedure UnregisterFrameCodeInsight;
procedure NeoUIInvokeNativeFrameCompletion(const AEditView: IOTAEditView);

implementation

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  NeoUI.IDE.UninstallLog,
  NeoUI.IDE.FrameDSL;

const
  cNeoUIFrameInsightID = 'NeoUI.FrameNames';

type
  TNeoUIFrameSymbolList = class(TInterfacedObject, IOTACodeInsightSymbolList80)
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
    procedure LoadFrames(ACache: TNeoUIFrameNameCache; const APrefix: string);
  end;

  TNeoUIFrameCodeInsightManager = class(TInterfacedObject,
    IOTACodeInsightManager,
    IOTACodeInsightSelection)
  private
    FEnabled: Boolean;
    FSymbolList: IOTACodeInsightSymbolList80;
    FFrameCache: TNeoUIFrameNameCache;
    FInsertPrefix: string;
    function InFrameNameContext(out APrefix: string): Boolean;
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
    procedure GetCodeInsightType(AChar: Char; AElement: Integer;
      out CodeInsightType: TOTACodeInsightType; out InvokeType: TOTAInvokeType);
    function InvokeCodeCompletion(HowInvoked: TOTAInvokeType; var Str: string): Boolean;
    function InvokeParameterCodeInsight(HowInvoked: TOTAInvokeType;
      var SelectedIndex: Integer): Boolean;
    procedure ParameterCodeInsightAnchorPos(var EdPos: TOTAEditPos);
    function ParameterCodeInsightParamIndex(EdPos: TOTAEditPos): Integer;
    function GetHintText(HintLine, HintCol: Integer): string;
    function GotoDefinition(out AFileName: string; out ALineNum: Integer;
      Index: Integer): Boolean;
    procedure Done(Accepted: Boolean; out DisplayParams: Boolean);
    function GetOptionSetName: string;
    function GetDisplayName: string;
  end;

var
  GFrameCodeInsightManager: TNeoUIFrameCodeInsightManager;
  GFrameCodeInsightIndex: Integer = -1;

{ TNeoUIFrameSymbolList }

constructor TNeoUIFrameSymbolList.Create;
begin
  inherited Create;
  FItems := TStringList.Create;
  FItems.Sorted := True;
  FSourceItems := TStringList.Create;
  FSourceItems.Sorted := True;
  FSourceItems.Duplicates := dupIgnore;
end;

destructor TNeoUIFrameSymbolList.Destroy;
begin
  FSourceItems.Free;
  FItems.Free;
  inherited;
end;

procedure TNeoUIFrameSymbolList.Clear;
begin
  FItems.Clear;
  FSourceItems.Clear;
  FFilter := '';
end;

procedure TNeoUIFrameSymbolList.RebuildVisibleItems;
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

procedure TNeoUIFrameSymbolList.LoadFrames(ACache: TNeoUIFrameNameCache; const APrefix: string);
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

function TNeoUIFrameSymbolList.GetCount: Integer;
begin
  Result := FItems.Count;
end;

function TNeoUIFrameSymbolList.GetSymbolIsReadWrite(I: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIFrameSymbolList.GetSymbolIsAbstract(I: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIFrameSymbolList.GetViewerSymbolFlags(I: Integer): TOTAViewerSymbolFlags;
begin
  Result := TOTAViewerSymbolFlags.vsfUnknown;
end;

function TNeoUIFrameSymbolList.GetViewerVisibilityFlags(I: Integer): TOTAViewerVisibilityFlags;
begin
  Result := 0;
end;

function TNeoUIFrameSymbolList.GetProcDispatchFlags(I: Integer): TOTAProcDispatchFlags;
begin
  Result := pdfNone;
end;

procedure TNeoUIFrameSymbolList.SetSortOrder(const Value: TOTASortOrder);
begin
end;

function TNeoUIFrameSymbolList.GetSortOrder: TOTASortOrder;
begin
  Result := soAlpha;
end;

function TNeoUIFrameSymbolList.FindIdent(const AnIdent: string): Integer;
begin
  Result := FItems.IndexOf(AnIdent);
  if Result < 0 then
    Result := 0;
end;

function TNeoUIFrameSymbolList.FindSymIndex(const Ident: string; var Index: Integer): Boolean;
begin
  Index := FItems.IndexOf(Ident);
  Result := Index >= 0;
end;

procedure TNeoUIFrameSymbolList.SetFilter(const FilterText: string);
begin
  FFilter := FilterText;
  RebuildVisibleItems;
end;

function TNeoUIFrameSymbolList.GetSymbolText(Index: Integer): string;
begin
  if (Index >= 0) and (Index < FItems.Count) then
    Result := FItems[Index]
  else
    Result := '';
end;

function TNeoUIFrameSymbolList.GetSymbolTypeText(Index: Integer): string;
begin
  Result := 'string';
end;

function TNeoUIFrameSymbolList.GetSymbolClassText(I: Integer): string;
begin
  Result := 'const';
end;

function TNeoUIFrameSymbolList.GetSymbolDocumentation(I: Integer): string;
begin
  Result := '';
end;

{ TNeoUIFrameCodeInsightManager }

constructor TNeoUIFrameCodeInsightManager.Create;
begin
  inherited Create;
  FEnabled := True;
  FSymbolList := TNeoUIFrameSymbolList.Create as IOTACodeInsightSymbolList80;
  FFrameCache := TNeoUIFrameNameCache.Create;
  FInsertPrefix := '';
end;

destructor TNeoUIFrameCodeInsightManager.Destroy;
begin
  FSymbolList := nil;
  FFrameCache.Free;
  inherited;
end;

function TNeoUIFrameCodeInsightManager.InFrameNameContext(out APrefix: string): Boolean;
begin
  Result := NeoUITryParseFrameNameContext(NeoUIEditorGetTextBeforeCursor, APrefix);
end;

function TNeoUIFrameCodeInsightManager.GetName: string;
begin
  Result := 'NeoUI Frame Names';
end;

function TNeoUIFrameCodeInsightManager.GetDisplayName: string;
begin
  Result := GetName;
end;

function TNeoUIFrameCodeInsightManager.GetIDString: string;
begin
  Result := cNeoUIFrameInsightID;
end;

function TNeoUIFrameCodeInsightManager.GetOptionSetName: string;
begin
  Result := 'Delphi';
end;

function TNeoUIFrameCodeInsightManager.GetEnabled: Boolean;
begin
  Result := FEnabled;
end;

procedure TNeoUIFrameCodeInsightManager.SetEnabled(Value: Boolean);
begin
  FEnabled := Value;
end;

function TNeoUIFrameCodeInsightManager.EditorTokenValidChars(PreValidating: Boolean): TSysCharSet;
begin
  Result := ['A'..'Z', 'a'..'z', '0'..'9', '_'];
end;

procedure TNeoUIFrameCodeInsightManager.AllowCodeInsight(var Allow: Boolean; const Key: Char);
begin
  Allow := False;
  if not FEnabled then
    Exit;
  if not InFrameNameContext(FInsertPrefix) then
    Exit;
  case Key of
    #0, 'A'..'Z', 'a'..'z', '0'..'9', '_':
      Allow := True;
  end;
end;

function TNeoUIFrameCodeInsightManager.PreValidateCodeInsight(const Str: string): Boolean;
begin
  Result := FEnabled and InFrameNameContext(FInsertPrefix);
end;

function TNeoUIFrameCodeInsightManager.IsViewerBrowsable(Index: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIFrameCodeInsightManager.GetMultiSelect: Boolean;
begin
  Result := False;
end;

procedure TNeoUIFrameCodeInsightManager.GetSymbolList(out SymbolList: IOTACodeInsightSymbolList);
begin
  SymbolList := FSymbolList;
end;

procedure TNeoUIFrameCodeInsightManager.OnEditorKey(Key: Char; var CloseViewer, Accept: Boolean);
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

function TNeoUIFrameCodeInsightManager.HandlesFile(const AFileName: string): Boolean;
begin
  Result := NeoUIIsFrameInsightFileName(AFileName);
end;

function TNeoUIFrameCodeInsightManager.GetLongestItem: string;
var
  LName: string;
begin
  Result := 'frame_name';
  for LName in FFrameCache.GetNames do
    if Length(LName) > Length(Result) then
      Result := LName;
end;

procedure TNeoUIFrameCodeInsightManager.GetParameterList(out ParameterList: IOTACodeInsightParameterList);
begin
  ParameterList := nil;
end;

procedure TNeoUIFrameCodeInsightManager.GetCodeInsightType(AChar: Char; AElement: Integer;
  out CodeInsightType: TOTACodeInsightType; out InvokeType: TOTAInvokeType);
begin
  CodeInsightType := citNone;
  InvokeType := itManual;
  if not FEnabled then
    Exit;
  if not InFrameNameContext(FInsertPrefix) then
    Exit;

  case AChar of
    #0:
      begin
        CodeInsightType := citCodeInsight;
        InvokeType := itManual;
      end;
    'A'..'Z', 'a'..'z', '0'..'9', '_':
      begin
        CodeInsightType := citCodeInsight;
        InvokeType := itTimer;
      end;
  end;
end;

function TNeoUIFrameCodeInsightManager.InvokeCodeCompletion(HowInvoked: TOTAInvokeType; var Str: string): Boolean;
begin
  Result := False;
  if not InFrameNameContext(FInsertPrefix) then
    Exit;

  Str := FInsertPrefix;
  (FSymbolList as TNeoUIFrameSymbolList).LoadFrames(FFrameCache, FInsertPrefix);
  Result := FSymbolList.Count > 0;
end;

function TNeoUIFrameCodeInsightManager.InvokeParameterCodeInsight(HowInvoked: TOTAInvokeType;
  var SelectedIndex: Integer): Boolean;
begin
  Result := False;
end;

procedure TNeoUIFrameCodeInsightManager.ParameterCodeInsightAnchorPos(var EdPos: TOTAEditPos);
begin
end;

function TNeoUIFrameCodeInsightManager.ParameterCodeInsightParamIndex(EdPos: TOTAEditPos): Integer;
begin
  Result := -1;
end;

function TNeoUIFrameCodeInsightManager.GetHintText(HintLine, HintCol: Integer): string;
begin
  Result := '';
end;

function TNeoUIFrameCodeInsightManager.GotoDefinition(out AFileName: string; out ALineNum: Integer;
  Index: Integer): Boolean;
begin
  Result := False;
  AFileName := '';
  ALineNum := 0;
end;

procedure NeoUIClearFrameInsightQueryContext;
var
  LCIServices: IOTACodeInsightServices;
begin
  if Supports(BorlandIDEServices, IOTACodeInsightServices, LCIServices) then
    LCIServices.SetQueryContext(nil, nil);
end;

procedure NeoUIInvokeNativeFrameCompletion(const AEditView: IOTAEditView);
var
  LCIServices: IOTACodeInsightServices;
  LActions: IOTAEditActions;
begin
  if (AEditView = nil) or (GFrameCodeInsightManager = nil) then
    Exit;
  if not Supports(BorlandIDEServices, IOTACodeInsightServices, LCIServices) then
    Exit;

  LCIServices.SetQueryContext(AEditView, GFrameCodeInsightManager);
  if Supports(AEditView as IInterface, IOTAEditActions, LActions) then
    LActions.CodeCompletion(csCodelist or csManual);
end;

procedure TNeoUIFrameCodeInsightManager.Done(Accepted: Boolean; out DisplayParams: Boolean);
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
       If Not (LTextAfter[I] In ['A'..'Z', 'a'..'z', '0'..'9', '_']) Then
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
    NeoUIClearFrameInsightQueryContext;
  end;
end;

procedure RegisterFrameCodeInsight;
var
  LServices: IOTACodeInsightServices;
begin
  if GFrameCodeInsightManager = nil then
    GFrameCodeInsightManager := TNeoUIFrameCodeInsightManager.Create;

  if (GFrameCodeInsightIndex < 0) and Supports(BorlandIDEServices, IOTACodeInsightServices, LServices) then
    GFrameCodeInsightIndex := LServices.AddCodeInsightManager(GFrameCodeInsightManager);
end;

procedure UnregisterFrameCodeInsight;
var
  LServices: IOTACodeInsightServices;
begin
  NeoUIUninstallEnter('UnregisterFrameCodeInsight');
  try
    NeoUIClearFrameInsightQueryContext;
    if (GFrameCodeInsightIndex >= 0) and (BorlandIDEServices <> nil) and
       Supports(BorlandIDEServices, IOTACodeInsightServices, LServices) then
      LServices.RemoveCodeInsightManager(GFrameCodeInsightIndex);
    GFrameCodeInsightIndex := -1;
    GFrameCodeInsightManager := nil;
  finally
    NeoUIUninstallLeave('UnregisterFrameCodeInsight');
  end;
end;

end.
