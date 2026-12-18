unit NeoUI.IDE.FrameDSL;

{ NeoUI — contexto para autocompletar de frames e cache }

interface

uses
  ToolsAPI,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections;

type
  TNeoUIFrameNameCache = class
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

function NeoUITryParseFrameNameContext(const ATextBeforeCursor: string; out APrefix: string): Boolean;
function NeoUIEditorGetTextBeforeCursorInBuffer(const AEditBuffer: IOTAEditBuffer): string;
function NeoUIEditorGetTextBeforeCursor: string;
function NeoUIIsFrameInsightFileName(const AFileName: string): Boolean;

implementation

uses
  NeoUI.IDE.ProjectFrames;

function NeoUIIsFrameInsightFileName(const AFileName: string): Boolean;
var
  LExt: string;
begin
  LExt := LowerCase(ExtractFileExt(AFileName));
  Result := (LExt = '.pas') or (LExt = '.dpr');
end;

function NeoUIEditorGetTextBeforeCursorInBuffer(const AEditBuffer: IOTAEditBuffer): string;
Var
   LPosition  : IOTAEditPosition;
   LRow       : Integer;
   LCol       : Integer;
   LStartRow  : Integer;
   I          : Integer;
   LLineText  : string;
   LBreakPos  : Integer;
Begin
   Result := '';
   If AEditBuffer = Nil Then
      Exit;
   LPosition := AEditBuffer.EditPosition;
   If LPosition = Nil Then
      Exit;
   LRow := LPosition.Row;
   LCol := LPosition.Column;
   LPosition.Save;
   Try
      LStartRow := LRow - 10;
      If LStartRow < 1 Then
         LStartRow := 1;

      For I := LStartRow To LRow - 1 Do
         Begin
         LPosition.Move(I, 1);
         LLineText := LPosition.Read(1000);
         LBreakPos := Pos(#13, LLineText);
         If LBreakPos > 0 Then
            LLineText := Copy(LLineText, 1, LBreakPos - 1)
         Else
            Begin
            LBreakPos := Pos(#10, LLineText);
            If LBreakPos > 0 Then
               LLineText := Copy(LLineText, 1, LBreakPos - 1);
            End;
         Result := Result + LLineText + sLineBreak;
         End;

      LPosition.Move(LRow, 1);
      LLineText := LPosition.Read(1000);
      LBreakPos := Pos(#13, LLineText);
      If LBreakPos > 0 Then
         LLineText := Copy(LLineText, 1, LBreakPos - 1)
      Else
         Begin
         LBreakPos := Pos(#10, LLineText);
         If LBreakPos > 0 Then
            LLineText := Copy(LLineText, 1, LBreakPos - 1);
         End;
      Result := Result + Copy(LLineText, 1, LCol - 1);
   Finally
      LPosition.Restore;
      End;
End;

function NeoUIEditorGetTextBeforeCursor: string;
var
  LEditorServices: IOTAEditorServices;
  LEditBuffer: IOTAEditBuffer;
begin
  Result := '';
  if BorlandIDEServices = nil then
    Exit;
  if not Supports(BorlandIDEServices, IOTAEditorServices, LEditorServices) then
    Exit;
  LEditBuffer := LEditorServices.TopBuffer;
  Result := NeoUIEditorGetTextBeforeCursorInBuffer(LEditBuffer);
end;

function NeoUITryParseFrameNameContext(const ATextBeforeCursor : string; out APrefix : string) : Boolean;
Var
   LLower        : string;
   LQuotePos     : Integer;
   LScan         : Integer;
   LIsFrameCtx   : Boolean;
   LBeforeMethod : string;
   LTriggers     : TArray<string>;
   LTrigger      : string;
   I             : Integer;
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

   LTriggers := ['.show', '.hide', '.clickopen', '.clickclose', '.longclickopen', '.longclickclose', 'lognclickopen'];
   LIsFrameCtx := False;

   for LTrigger in LTriggers do
   begin
     if (LScan >= Length(LTrigger)) and 
        (Copy(LLower, LScan - Length(LTrigger) + 1, Length(LTrigger)) = LTrigger) then
     begin
       LIsFrameCtx := True;
       Break;
     end;
   end;

   if not LIsFrameCtx then
   begin
     // check without dot
     LTriggers := ['show', 'hide', 'clickopen', 'clickclose', 'longclickopen', 'longclickclose', 'lognclickopen'];
     for LTrigger in LTriggers do
     begin
       if (LScan >= Length(LTrigger)) and 
          (Copy(LLower, LScan - Length(LTrigger) + 1, Length(LTrigger)) = LTrigger) then
       begin
         // must be preceded by a dot
         if (LScan > Length(LTrigger)) and (LLower[LScan - Length(LTrigger)] = '.') then
         begin
           LIsFrameCtx := True;
           Break;
         end;
       end;
     end;
   end;

   If Not LIsFrameCtx Then
      Begin
      { Funcao global Frame('...') ou metodo .Frame('...') }
      If (LScan >= 5) And (Copy(LLower, LScan - 4, 5) = 'frame') Then
         Begin
         If (LScan = 5) Or Not CharInSet(LLower[LScan - 5], ['a'..'z', '0'..'9', '_']) Then
            LIsFrameCtx := True;
         End;
      End;

   If Not LIsFrameCtx Then
      Exit;

   Result := True;
End;

{ TNeoUIFrameNameCache }

constructor TNeoUIFrameNameCache.Create;
begin
  inherited Create;
  FNames := TStringList.Create;
  FNames.Sorted := True;
  FNames.Duplicates := dupIgnore;
end;

destructor TNeoUIFrameNameCache.Destroy;
begin
  FNames.Free;
  inherited;
end;

procedure TNeoUIFrameNameCache.Invalidate;
begin
  FNames.Clear;
  NeoUIIDEResetProjectFramesSync;
end;

Procedure TNeoUIFrameNameCache.RefreshLocked;
Var
   LSource : TList<String>;
   LName   : String;
Begin
NeoUIIDESyncProjectFrames;
FNames.Clear;
LSource := NeoUIGetProjectFrames;
Try
   If LSource <> Nil Then
      For LName In LSource Do
         FNames.Add(LName);
Finally
   LSource.Free;
   End;
End;

function TNeoUIFrameNameCache.GetNames: TStringList;
begin
  RefreshLocked;
  Result := FNames;
end;

function TNeoUIFrameNameCache.FilterByPrefix(const APrefix: string): TArray<string>;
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
