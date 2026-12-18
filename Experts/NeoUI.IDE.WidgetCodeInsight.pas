unit NeoUI.IDE.WidgetCodeInsight;

{ NeoUI - autocomplete de nomes de widgets (Dot Notation e Fluent) }

interface

uses
  ToolsAPI;

procedure RegisterWidgetCodeInsight;
procedure UnregisterWidgetCodeInsight;
procedure NeoUIInvokeNativeWidgetCompletion(const AEditView: IOTAEditView);

implementation

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  NeoUI.IDE.UninstallLog,
  NeoUI.IDE.WidgetDSL,
  NeoUI.IDE.FrameDSL; // For Editor utility functions

const
  cNeoUIWidgetInsightID = 'NeoUI.WidgetNames';

type
  TNeoUIWidgetSymbolList = class(TInterfacedObject, IOTACodeInsightSymbolList80)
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
    procedure LoadWidgets(ACache: TNeoUIWidgetNameCache; const APrefix: string);
  end;

  TNeoUIWidgetCodeInsightManager = class(TInterfacedObject,
    IOTACodeInsightManager,
    IOTACodeInsightSelection)
  private
    FEnabled: Boolean;
    FSymbolList: IOTACodeInsightSymbolList80;
    FWidgetCache: TNeoUIWidgetNameCache;
    FInsertPrefix: string;
    function InWidgetNameContext(out APrefix: string): Boolean;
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
  GWidgetCodeInsightManager: TNeoUIWidgetCodeInsightManager;
  GWidgetCodeInsightIndex: Integer = -1;

{ TNeoUIWidgetSymbolList }

constructor TNeoUIWidgetSymbolList.Create;
begin
  inherited Create;
  FItems := TStringList.Create;
  FItems.Sorted := True;
  FItems.Duplicates := dupIgnore;
  FSourceItems := TStringList.Create;
  FSourceItems.Sorted := True;
  FSourceItems.Duplicates := dupIgnore;
  FFilter := '';
end;

destructor TNeoUIWidgetSymbolList.Destroy;
begin
  FItems.Free;
  FSourceItems.Free;
  inherited;
end;

procedure TNeoUIWidgetSymbolList.Clear;
begin
  FSourceItems.Clear;
  FItems.Clear;
  FFilter := '';
end;

function TNeoUIWidgetSymbolList.GetCount: Integer;
begin
  Result := FItems.Count;
end;

function TNeoUIWidgetSymbolList.GetSymbolIsReadWrite(I: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIWidgetSymbolList.GetSymbolIsAbstract(I: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIWidgetSymbolList.GetViewerSymbolFlags(I: Integer): TOTAViewerSymbolFlags;
begin
  Result := TOTAViewerSymbolFlags.vsfUnknown;
end;

function TNeoUIWidgetSymbolList.GetViewerVisibilityFlags(I: Integer): TOTAViewerVisibilityFlags;
begin
  Result := 0;
end;

function TNeoUIWidgetSymbolList.GetProcDispatchFlags(I: Integer): TOTAProcDispatchFlags;
begin
  Result := pdfNone;
end;

procedure TNeoUIWidgetSymbolList.SetSortOrder(const Value: TOTASortOrder);
begin
end;

function TNeoUIWidgetSymbolList.GetSortOrder: TOTASortOrder;
begin
  Result := soAlpha;
end;

function TNeoUIWidgetSymbolList.FindIdent(const AnIdent: string): Integer;
begin
  Result := -1;
end;

function TNeoUIWidgetSymbolList.FindSymIndex(const Ident: string; var Index: Integer): Boolean;
begin
  Result := FItems.Find(Ident, Index);
end;

procedure TNeoUIWidgetSymbolList.RebuildVisibleItems;
var
  I: Integer;
begin
  FItems.Clear;
  if FFilter = '' then
  begin
    FItems.Assign(FSourceItems);
  end
  else
  begin
    for I := 0 to FSourceItems.Count - 1 do
    begin
      if LowerCase(FSourceItems[I]).StartsWith(LowerCase(FFilter)) then
        FItems.Add(FSourceItems[I]);
    end;
  end;
end;

procedure TNeoUIWidgetSymbolList.SetFilter(const FilterText: string);
begin
  if FFilter <> FilterText then
  begin
    FFilter := FilterText;
    RebuildVisibleItems;
  end;
end;

function TNeoUIWidgetSymbolList.GetSymbolText(Index: Integer): string;
begin
  if (Index >= 0) and (Index < FItems.Count) then
    Result := FItems[Index]
  else
    Result := '';
end;

function TNeoUIWidgetSymbolList.GetSymbolTypeText(Index: Integer): string;
begin
  Result := 'NeoUI Widget';
end;

function TNeoUIWidgetSymbolList.GetSymbolClassText(I: Integer): string;
begin
  Result := 'TNeoWidget';
end;

function TNeoUIWidgetSymbolList.GetSymbolDocumentation(I: Integer): string;
begin
  Result := 'NeoUI Component Reference';
end;

procedure TNeoUIWidgetSymbolList.LoadWidgets(ACache: TNeoUIWidgetNameCache; const APrefix: string);
var
  LNames: TStringList;
  I: Integer;
begin
  Clear;
  FFilter := APrefix;
  LNames := ACache.GetNames;
  for I := 0 to LNames.Count - 1 do
    FSourceItems.Add(LNames[I]);
  RebuildVisibleItems;
end;

{ TNeoUIWidgetCodeInsightManager }

constructor TNeoUIWidgetCodeInsightManager.Create;
begin
  inherited Create;
  FEnabled := True;
  FSymbolList := TNeoUIWidgetSymbolList.Create as IOTACodeInsightSymbolList80;
  FWidgetCache := TNeoUIWidgetNameCache.Create;
  FInsertPrefix := '';
end;

destructor TNeoUIWidgetCodeInsightManager.Destroy;
begin
  FSymbolList := nil;
  FWidgetCache.Free;
  inherited;
end;

function TNeoUIWidgetCodeInsightManager.InWidgetNameContext(out APrefix: string): Boolean;
begin
  Result := NeoUITryParseWidgetNameContext(NeoUIEditorGetTextBeforeCursor, APrefix);
end;

function TNeoUIWidgetCodeInsightManager.GetName: string;
begin
  Result := 'NeoUI Widget Names';
end;

function TNeoUIWidgetCodeInsightManager.GetDisplayName: string;
begin
  Result := GetName;
end;

function TNeoUIWidgetCodeInsightManager.GetIDString: string;
begin
  Result := cNeoUIWidgetInsightID;
end;

function TNeoUIWidgetCodeInsightManager.GetOptionSetName: string;
begin
  Result := 'Delphi';
end;

function TNeoUIWidgetCodeInsightManager.GetEnabled: Boolean;
begin
  Result := FEnabled;
end;

procedure TNeoUIWidgetCodeInsightManager.SetEnabled(Value: Boolean);
begin
  FEnabled := Value;
end;

function TNeoUIWidgetCodeInsightManager.EditorTokenValidChars(PreValidating: Boolean): TSysCharSet;
begin
  Result := ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']; // Added dot for dot notation!
end;

procedure TNeoUIWidgetCodeInsightManager.AllowCodeInsight(var Allow: Boolean; const Key: Char);
begin
  Allow := False;
  if not FEnabled then
    Exit;
  if not InWidgetNameContext(FInsertPrefix) then
    Exit;
  case Key of
    #0, 'A'..'Z', 'a'..'z', '0'..'9', '_', '.':
      Allow := True;
  end;
end;

function TNeoUIWidgetCodeInsightManager.PreValidateCodeInsight(const Str: string): Boolean;
begin
  Result := FEnabled and InWidgetNameContext(FInsertPrefix);
end;

function TNeoUIWidgetCodeInsightManager.IsViewerBrowsable(Index: Integer): Boolean;
begin
  Result := False;
end;

function TNeoUIWidgetCodeInsightManager.GetMultiSelect: Boolean;
begin
  Result := False;
end;

procedure TNeoUIWidgetCodeInsightManager.GetSymbolList(out SymbolList: IOTACodeInsightSymbolList);
begin
  SymbolList := FSymbolList;
end;

procedure TNeoUIWidgetCodeInsightManager.OnEditorKey(Key: Char; var CloseViewer, Accept: Boolean);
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

function TNeoUIWidgetCodeInsightManager.HandlesFile(const AFileName: string): Boolean;
begin
  Result := NeoUIIsWidgetInsightFileName(AFileName);
end;

function TNeoUIWidgetCodeInsightManager.GetLongestItem: string;
var
  LName: string;
begin
  Result := 'widget_name_example_long';
  for LName in FWidgetCache.GetNames do
    if Length(LName) > Length(Result) then
      Result := LName;
end;

procedure TNeoUIWidgetCodeInsightManager.GetParameterList(out ParameterList: IOTACodeInsightParameterList);
begin
  ParameterList := nil;
end;

procedure TNeoUIWidgetCodeInsightManager.GetCodeInsightType(AChar: Char; AElement: Integer;
  out CodeInsightType: TOTACodeInsightType; out InvokeType: TOTAInvokeType);
begin
  CodeInsightType := citNone;
  InvokeType := itManual;
  if not FEnabled then
    Exit;
  if not InWidgetNameContext(FInsertPrefix) then
    Exit;

  case AChar of
    #0:
      begin
        CodeInsightType := citCodeInsight;
        InvokeType := itManual;
      end;
    'A'..'Z', 'a'..'z', '0'..'9', '_', '.':
      begin
        CodeInsightType := citCodeInsight;
        InvokeType := itTimer;
      end;
  end;
end;

function TNeoUIWidgetCodeInsightManager.InvokeCodeCompletion(HowInvoked: TOTAInvokeType; var Str: string): Boolean;
begin
  Result := False;
  if not InWidgetNameContext(FInsertPrefix) then
    Exit;

  Str := FInsertPrefix;
  (FSymbolList as TNeoUIWidgetSymbolList).LoadWidgets(FWidgetCache, FInsertPrefix);
  Result := FSymbolList.Count > 0;
end;

function TNeoUIWidgetCodeInsightManager.InvokeParameterCodeInsight(HowInvoked: TOTAInvokeType;
  var SelectedIndex: Integer): Boolean;
begin
  Result := False;
end;

procedure TNeoUIWidgetCodeInsightManager.ParameterCodeInsightAnchorPos(var EdPos: TOTAEditPos);
begin
end;

function TNeoUIWidgetCodeInsightManager.ParameterCodeInsightParamIndex(EdPos: TOTAEditPos): Integer;
begin
  Result := -1;
end;

function TNeoUIWidgetCodeInsightManager.GetHintText(HintLine, HintCol: Integer): string;
begin
  Result := '';
end;

function TNeoUIWidgetCodeInsightManager.GotoDefinition(out AFileName: string; out ALineNum: Integer;
  Index: Integer): Boolean;
begin
  Result := False;
  AFileName := '';
  ALineNum := 0;
end;

procedure NeoUIClearWidgetInsightQueryContext;
var
  LCIServices: IOTACodeInsightServices;
begin
  if Supports(BorlandIDEServices, IOTACodeInsightServices, LCIServices) then
    LCIServices.SetQueryContext(nil, nil);
end;

procedure NeoUIInvokeNativeWidgetCompletion(const AEditView: IOTAEditView);
var
  LCIServices: IOTACodeInsightServices;
  LActions: IOTAEditActions;
begin
  if (AEditView = nil) or (GWidgetCodeInsightManager = nil) then
    Exit;
  if not Supports(BorlandIDEServices, IOTACodeInsightServices, LCIServices) then
    Exit;

  LCIServices.SetQueryContext(AEditView, GWidgetCodeInsightManager);
  if Supports(AEditView as IInterface, IOTAEditActions, LActions) then
    LActions.CodeCompletion(csCodelist or csManual);
end;

procedure TNeoUIWidgetCodeInsightManager.Done(Accepted: Boolean; out DisplayParams: Boolean);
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
       If Not (LTextAfter[I] In ['A'..'Z', 'a'..'z', '0'..'9', '_', '.']) Then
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
    NeoUIClearWidgetInsightQueryContext;
  end;
end;

procedure RegisterWidgetCodeInsight;
var
  LServices: IOTACodeInsightServices;
begin
  if GWidgetCodeInsightManager = nil then
    GWidgetCodeInsightManager := TNeoUIWidgetCodeInsightManager.Create;

  if (GWidgetCodeInsightIndex < 0) and Supports(BorlandIDEServices, IOTACodeInsightServices, LServices) then
    GWidgetCodeInsightIndex := LServices.AddCodeInsightManager(GWidgetCodeInsightManager);
end;

procedure UnregisterWidgetCodeInsight;
var
  LServices: IOTACodeInsightServices;
begin
  NeoUIUninstallEnter('UnregisterWidgetCodeInsight');
  try
    NeoUIClearWidgetInsightQueryContext;
    if (GWidgetCodeInsightIndex >= 0) and (BorlandIDEServices <> nil) and
       Supports(BorlandIDEServices, IOTACodeInsightServices, LServices) then
      LServices.RemoveCodeInsightManager(GWidgetCodeInsightIndex);
    GWidgetCodeInsightIndex := -1;
    GWidgetCodeInsightManager := nil;
  finally
    NeoUIUninstallLeave('UnregisterWidgetCodeInsight');
  end;
end;

end.
