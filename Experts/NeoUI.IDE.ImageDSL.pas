unit NeoUI.IDE.ImageDSL;

{ NeoUI — contexto .ImageName(' e cache de nomes para wizard / Code Insight }

interface

uses
  ToolsAPI,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  NeoUI.CoreImage,
  NeoUI.CoreIcon;

type
  TNeoUIImageNameCache = class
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

function NeoUIEditorGetTextBeforeCursor: string;
function NeoUIEditorGetTextBeforeCursorInBuffer(const AEditBuffer: IOTAEditBuffer): string;
function NeoUITryParseImageNameContext(const ATextBeforeCursor: string; out APrefix: string): Boolean;
function NeoUIIsImageInsightFileName(const AFileName: string): Boolean;

implementation

uses
  NeoUI.Assets,
  NeoUI.IDE.ProjectImages;

function NeoUIIsImageInsightFileName(const AFileName: string): Boolean;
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

function NeoUITryParseImageNameContext(const ATextBeforeCursor : string; out APrefix : string) : Boolean;
Var
   LLower        : string;
   LQuotePos     : Integer;
   LScan         : Integer;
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

   If LScan < 10 Then
      Exit;

   If (LScan >= 10) And (Copy(LLower, LScan - 9, 10) = '.imagename') Then
      Result := True
   Else If (LScan >= 9) And (Copy(LLower, LScan - 8, 9) = 'imagename') Then
      Result := True
   Else If (LScan >= 16) And (Copy(LLower, LScan - 15, 16) = '.centerindicator') Then
      Result := True;
End;

{ TNeoUIImageNameCache }

constructor TNeoUIImageNameCache.Create;
begin
  inherited Create;
  FNames := TStringList.Create;
  FNames.Sorted := True;
  FNames.Duplicates := dupIgnore;
end;

destructor TNeoUIImageNameCache.Destroy;
begin
  FNames.Free;
  inherited;
end;

procedure TNeoUIImageNameCache.Invalidate;
begin
  FNames.Clear;
  NeoUIIDEResetProjectAppImagesSync;
end;

Procedure TNeoUIImageNameCache.RefreshLocked;
Var
   LSource : TNeoCollectionImages;
   Li      : Integer;
Begin
NeoUIIDESyncProjectAppImages;
FNames.Clear;
LSource := NeoUIGetProjectImagesCache;
If LSource <> Nil Then
   For Li := 0 To LSource.Count - 1 Do
      FNames.Add(LSource.Items[Li].PropName);
End;

function TNeoUIImageNameCache.GetNames: TStringList;
begin
  RefreshLocked;
  Result := FNames;
end;

function TNeoUIImageNameCache.FilterByPrefix(const APrefix: string): TArray<string>;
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
