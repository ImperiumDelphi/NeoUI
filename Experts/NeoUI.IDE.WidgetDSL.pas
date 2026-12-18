unit NeoUI.IDE.WidgetDSL;

interface

uses
  ToolsAPI,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections;

type
  TNeoUIWidgetNameCache = class
  private
    FNames: TStringList;
    procedure RefreshLocked;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Invalidate;
    function GetNames: TStringList;
    function FilterByPrefix(const APrefix: string): TArray<string>;
  end;

function NeoUITryParseWidgetNameContext(const ATextBeforeCursor: string; out APrefix: string): Boolean;
function NeoUIIsWidgetInsightFileName(const AFileName: string): Boolean;

implementation

uses
  NeoUI.IDE.ProjectWidgets, NeoUI.IDE.FrameDSL;

function NeoUIIsWidgetInsightFileName(const AFileName: string): Boolean;
var
  LExt: string;
begin
  LExt := LowerCase(ExtractFileExt(AFileName));
  Result := (LExt = '.pas') or (LExt = '.dpr');
end;

function NeoUITryParseWidgetNameContext(const ATextBeforeCursor : string; out APrefix : string) : Boolean;
Var
   LLower        : string;
   LQuotePos     : Integer;
   LScan         : Integer;
   LIsWidgetCtx  : Boolean;
   LTrigger      : string;
Begin
   Result := False;
   APrefix := '';
   If ATextBeforeCursor.IsEmpty Then
      Exit;

   LLower := LowerCase(ATextBeforeCursor);

   // Find the last single quote
   LQuotePos := LastDelimiter('''', LLower);
   If LQuotePos = 0 Then
      Exit;

   // Prefix is everything from the last quote to the end
   APrefix := Copy(ATextBeforeCursor, LQuotePos + 1, MaxInt);
   
   // If there's a closing quote after it, we are not typing a new name
   If Pos('''', APrefix) > 0 Then
      Exit;

   // Scan backwards from LQuotePos - 1 to find the method name
   LScan := LQuotePos - 1;
   
   // Skip spaces, tabs, newlines, and opening parenthesis '('
   While (LScan >= 1) And (LLower[LScan] In [' ', #9, #13, #10, '(']) Do
      Dec(LScan);

   If LScan < 5 Then
      Exit;

   LIsWidgetCtx := False;

   // Regra 1: .name('
   LTrigger := '.name';
   if (LScan >= Length(LTrigger)) and 
      (Copy(LLower, LScan - Length(LTrigger) + 1, Length(LTrigger)) = LTrigger) then
   begin
     LIsWidgetCtx := True;
   end;

   // Regra 2: widget.algumacoisa(' ou .widget('
   // Procuramos por "widget." mais para tras
   if not LIsWidgetCtx then
   begin
      var LTempScan := LScan;
      // pular letras do metodo
      while (LTempScan >= 1) and (LLower[LTempScan] in ['a'..'z', '0'..'9', '_']) do
         Dec(LTempScan);
      
      if (LTempScan >= 1) and (LLower[LTempScan] = '.') then
      begin
         Dec(LTempScan);
         LTrigger := 'widget';
         if (LTempScan >= Length(LTrigger)) and 
            (Copy(LLower, LTempScan - Length(LTrigger) + 1, Length(LTrigger)) = LTrigger) then
         begin
            LIsWidgetCtx := True;
         end;
      end;
   end;

   If Not LIsWidgetCtx Then
      Exit;

   Result := True;
End;

{ TNeoUIWidgetNameCache }

constructor TNeoUIWidgetNameCache.Create;
begin
  inherited Create;
  FNames := TStringList.Create;
  FNames.Sorted := True;
  FNames.Duplicates := dupIgnore;
end;

destructor TNeoUIWidgetNameCache.Destroy;
begin
  FNames.Free;
  inherited;
end;

procedure TNeoUIWidgetNameCache.Invalidate;
begin
  FNames.Clear;
  NeoUIIDEResetProjectWidgetsSync;
end;

procedure TNeoUIWidgetNameCache.RefreshLocked;
var
   LSource : TList<string>;
   LName   : string;
begin
  NeoUIIDESyncProjectWidgets;
  FNames.Clear;
  LSource := NeoUIGetProjectWidgets;
  try
     if LSource <> nil then
        for LName in LSource do
           FNames.Add(LName);
  finally
     LSource.Free;
  end;
end;

function TNeoUIWidgetNameCache.GetNames: TStringList;
begin
  RefreshLocked;
  Result := FNames;
end;

function TNeoUIWidgetNameCache.FilterByPrefix(const APrefix: string): TArray<string>;
var
  LName: string;
  LList: TList<string>;
  LLowerPrefix: string;
begin
  RefreshLocked;
  LList := TList<string>.Create;
  try
    LLowerPrefix := LowerCase(APrefix);
    for LName in FNames do
    begin
      if LLowerPrefix.IsEmpty or LowerCase(LName).StartsWith(LLowerPrefix) then
        LList.Add(LName);
    end;
    Result := LList.ToArray;
  finally
    LList.Free;
  end;
end;

end.
