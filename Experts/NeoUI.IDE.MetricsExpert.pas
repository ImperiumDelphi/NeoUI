unit NeoUI.IDE.MetricsExpert;

{ Ctrl+Shift+I em .Margins, .Radius ou .MenuCornerRadius abre o wizard visual.
  Fora desses tokens o binding devolve krUnhandled. }

interface

procedure RegisterMarginsExpert;
procedure RegisterRadiusExpert;
procedure UnregisterMarginsExpert;
procedure UnregisterRadiusExpert;

implementation

uses
  System.SysUtils,
  System.Classes,
  Vcl.Menus,
  ToolsAPI,
  NeoUI.IDE.Span,
  NeoUI.Metrics.Wizard;

type
  TNeoUIMetricKeyBinding = class(TNotifierObject, IOTAKeyboardBinding)
  private
    FToken: string;
    FMargins: Boolean;
  public
    constructor Create(const AToken: string; AMargins: Boolean);
    procedure BindKeyboard(const BindingServices: IOTAKeyBindingServices);
    procedure ExecuteMetric(const Context: IOTAKeyContext; KeyCode: TShortcut;
      var BindingResult: TKeyBindingResult);
    function GetBindingType: TBindingType;
    function GetDisplayName: string;
    function GetName: string;
  end;

var
  GMarginsBinding: TNeoUIMetricKeyBinding;
  GRadiusBinding: TNeoUIMetricKeyBinding;
  GMarginsIndex: Integer = -1;
  GRadiusIndex: Integer = -1;

function IsPascalSource(const AFileName: string): Boolean;
var
  LExt: string;
begin
  LExt := LowerCase(ExtractFileExt(AFileName));
  Result := (LExt = '.pas') or (LExt = '.dpr');
end;

function FindMetric(const APos: IOTAEditPosition; ARow, ACol: Integer; const AToken: string;
  out AStartRow, AStartCol, AEndRow, AEndCol: Integer; out ABlock: string): Boolean;
var
  LMin, LScan, I, LMax, LActual: Integer;
  LRaw, LLine: string;
begin
  Result := False;
  AStartRow := 0;
  AStartCol := 0;
  AEndRow := 0;
  AEndCol := 0;
  ABlock := '';
  if APos = nil then
    Exit;
  LMin := ARow - 16;
  if LMin < 1 then
    LMin := 1;
  for LScan := ARow downto LMin do
  begin
    NeoUIReadRawLine(APos, LScan, LRaw, LActual);
    LLine := NeoUILineContent(LRaw);
    LMax := Length(LLine);
    if (LScan = ARow) and (ACol < LMax) then
      LMax := ACol;
    for I := LMax downto 1 do
      if NeoUIMatchToken(LLine, I, AToken) then
      begin
        if not NeoUIFindCallEnd(APos, LScan, I, Length(AToken), AEndRow, AEndCol) then
          Continue;
        if not NeoUICaretInside(ARow, ACol, LScan, I, AEndRow, AEndCol) then
          Continue;
        AStartRow := LScan;
        AStartCol := I;
        NeoUIExtractSpan(APos, AStartRow, AStartCol, AEndRow, AEndCol, ABlock);
        Exit(True);
      end;
  end;
end;

constructor TNeoUIMetricKeyBinding.Create(const AToken: string; AMargins: Boolean);
begin
  inherited Create;
  FToken := AToken;
  FMargins := AMargins;
end;

procedure TNeoUIMetricKeyBinding.BindKeyboard(const BindingServices: IOTAKeyBindingServices);
begin
  BindingServices.AddKeyBinding([ShortCut(Ord('I'), [ssCtrl, ssShift])], ExecuteMetric, nil);
end;

procedure TNeoUIMetricKeyBinding.ExecuteMetric(const Context: IOTAKeyContext; KeyCode: TShortcut;
  var BindingResult: TKeyBindingResult);
var
  LBuffer: IOTAEditBuffer;
  LPos: IOTAEditPosition;
  LWizard: TNeoMetricWizard;
  LBlock: string;
  LRow, LCol, LEndRow, LEndCol: Integer;
  LMethod: string;
begin
  BindingResult := krUnhandled;
  if (Context = nil) or (Context.EditBuffer = nil) then
    Exit;
  LBuffer := Context.EditBuffer;
  if not IsPascalSource(LBuffer.FileName) then
    Exit;
  LPos := LBuffer.EditPosition;
  if LPos = nil then
    Exit;
  LMethod := '';
  if FMargins then
  begin
    if not FindMetric(LPos, LPos.Row, LPos.Column, FToken, LRow, LCol, LEndRow, LEndCol, LBlock) then
      Exit;
  end
  else if FindMetric(LPos, LPos.Row, LPos.Column, '.menucornerradius', LRow, LCol, LEndRow, LEndCol, LBlock) then
    LMethod := 'MenuCornerRadius'
  else if FindMetric(LPos, LPos.Row, LPos.Column, '.radius', LRow, LCol, LEndRow, LEndCol, LBlock) then
    LMethod := 'Radius'
  else
    Exit;

  BindingResult := krHandled;
  if FMargins then
    LWizard := TNeoMarginsWizard.CreateNew(nil)
  else
    LWizard := TNeoRadiusWizard.CreateNew(nil);
  try
    if FMargins then
      LWizard.UseKind(mkMargins)
    else
      LWizard.UseKind(mkRadius);
    if LMethod <> '' then
      LWizard.UseMethod(LMethod);
    LWizard.LoadBlock(LBlock);
    LWizard.BuildUI;
    LWizard.ShowModal;
    if LWizard.Ok and (LWizard.Chain <> '') then
      NeoUIReplaceSpan(LPos, LRow, LCol, LEndRow, LEndCol, LWizard.Chain);
  finally
    LWizard.Free;
  end;
end;

function TNeoUIMetricKeyBinding.GetBindingType: TBindingType;
begin
  Result := btPartial;
end;

function TNeoUIMetricKeyBinding.GetDisplayName: string;
begin
  if FMargins then
    Result := 'NeoUI Margins Wizard'
  else
    Result := 'NeoUI Radius Wizard';
end;

function TNeoUIMetricKeyBinding.GetName: string;
begin
  if FMargins then
    Result := 'NeoUI.MarginsWizard'
  else
    Result := 'NeoUI.RadiusWizard';
end;

procedure RegisterOne(var ABinding: TNeoUIMetricKeyBinding; var AIndex: Integer;
  const AToken: string; AMargins: Boolean);
var
  LKeyboard: IOTAKeyboardServices;
begin
  if AIndex >= 0 then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if ABinding = nil then
    ABinding := TNeoUIMetricKeyBinding.Create(AToken, AMargins);
  if Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    AIndex := LKeyboard.AddKeyboardBinding(ABinding);
end;

procedure UnregisterOne(var ABinding: TNeoUIMetricKeyBinding; var AIndex: Integer);
var
  LKeyboard: IOTAKeyboardServices;
begin
  if (AIndex >= 0) and (BorlandIDEServices <> nil) and
     Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    LKeyboard.RemoveKeyboardBinding(AIndex);
  AIndex := -1;
  ABinding := nil;
end;

procedure RegisterMarginsExpert;
begin
  RegisterOne(GMarginsBinding, GMarginsIndex, '.margins', True);
end;

procedure RegisterRadiusExpert;
begin
  RegisterOne(GRadiusBinding, GRadiusIndex, '.radius', False);
end;

procedure UnregisterMarginsExpert;
begin
  UnregisterOne(GMarginsBinding, GMarginsIndex);
end;

procedure UnregisterRadiusExpert;
begin
  UnregisterOne(GRadiusBinding, GRadiusIndex);
end;

end.
