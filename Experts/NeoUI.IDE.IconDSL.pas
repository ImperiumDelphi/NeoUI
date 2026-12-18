unit NeoUI.IDE.IconDSL;

{ NeoUI — contexto de nome de ícone e cache de nomes.
  Abre em IconName, .Icon(, PrefixIcon, PrefixIconName, OpenIcon, CloseIcon,
  SuffixIcon, SuffixIconName, MainIcon, SideIcon, FabIcon, AddIcon e Icons.
  Icons vale para as duas aspas. O token precisa de limite de palavra. }

interface

uses
  ToolsAPI,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  NeoUI.CoreIcon;

type
  TNeoUIIconNameCache = class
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
function NeoUITryParseIconNameContext(const ATextBeforeCursor: string; out APrefix: string): Boolean;
function NeoUIIsIconInsightFileName(const AFileName: string): Boolean;

implementation

uses
  NeoUI.Assets,
  NeoUI.IDE.ProjectIcons;

function NeoUIIsIconInsightFileName(const AFileName: string): Boolean;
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

function NeoUITokenAt(const ALower, AToken : string; AIndex : Integer) : Boolean;
Var
   LLen : Integer;
Begin
   LLen := Length(AToken);
   Result := (AIndex >= 1) And (AIndex + LLen - 1 <= Length(ALower)) And
      (Copy(ALower, AIndex, LLen) = AToken);
   If Not Result Then
      Exit;
   If AIndex + LLen <= Length(ALower) Then
      Result := Not (ALower[AIndex + LLen] In ['a'..'z', '0'..'9', '_']);
End;

function NeoUILastIconOpenerPos(const ALower : string) : Integer;
Var
   I, LPrefix, LIcon : Integer;
Begin
   LPrefix := 0;
   LIcon   := 0;
   For I := Length(ALower) DownTo 1 Do
      Begin
      If (LPrefix = 0) And NeoUITokenAt(ALower, '.prefixicon', I) Then
         LPrefix := I;
      If (LIcon = 0) And NeoUITokenAt(ALower, '.icon', I) Then
         LIcon := I;
      If (LPrefix > 0) And (LIcon > 0) Then
         Break;
      End;
   If LPrefix > LIcon Then
      Result := LPrefix
   Else
      Result := LIcon;
End;

function NeoUIIdentEnds(const ALower, AToken : string; AEnd : Integer) : Boolean;
Var
   LStart : Integer;
Begin
   Result := False;
   If (AToken = '') Or (AEnd < Length(AToken)) Or (AEnd > Length(ALower)) Then
      Exit;
   LStart := AEnd - Length(AToken) + 1;
   If Copy(ALower, LStart, Length(AToken)) <> AToken Then
      Exit;
   If (AToken[1] <> '.') And (LStart > 1) And
      (ALower[LStart - 1] In ['a'..'z', '0'..'9', '_']) Then
      Exit;
   Result := True;
End;

function NeoUIMatchIconMethod(const ALower : string; AEnd : Integer; out AIsName : Boolean) : Boolean;
Begin
   AIsName := False;
   Result := False;
   If NeoUIIdentEnds(ALower, 'prefixiconname', AEnd) Or
      NeoUIIdentEnds(ALower, 'suffixiconname', AEnd) Or
      NeoUIIdentEnds(ALower, 'prefixicon', AEnd) Or
      NeoUIIdentEnds(ALower, 'suffixicon', AEnd) Or
      NeoUIIdentEnds(ALower, 'closeicon', AEnd) Or
      NeoUIIdentEnds(ALower, 'openicon', AEnd) Or
      NeoUIIdentEnds(ALower, 'iconname', AEnd) Or
      NeoUIIdentEnds(ALower, 'mainicon', AEnd) Or
      NeoUIIdentEnds(ALower, 'sideicon', AEnd) Or
      NeoUIIdentEnds(ALower, 'fabicon', AEnd) Or
      NeoUIIdentEnds(ALower, 'addicon', AEnd) Or
      NeoUIIdentEnds(ALower, 'icons', AEnd) Or
      NeoUIIdentEnds(ALower, '.icon', AEnd) Then
      Exit(True);
   If NeoUIIdentEnds(ALower, '.name', AEnd) Then
      Begin
      AIsName := True;
      Result := True;
      End;
End;

function NeoUISkipStringBackward(const ALower : string; var AScan : Integer) : Boolean;
Begin
   Result := False;
   If (AScan < 1) Or (ALower[AScan] <> '''') Then
      Exit;
   Dec(AScan);
   While AScan >= 1 Do
      Begin
      If ALower[AScan] = '''' Then
         Begin
         If (AScan > 1) And (ALower[AScan - 1] = '''') Then
            Dec(AScan, 2)
         Else
            Begin
            Dec(AScan);
            Exit(True);
            End;
         End
      Else
         Dec(AScan);
      End;
End;

function NeoUITryParseIconNameContext(const ATextBeforeCursor : string; out APrefix : string) : Boolean;
Var
   LLower        : string;
   LQuotePos     : Integer;
   LScan         : Integer;
   LIsName       : Boolean;
   LMatched      : Boolean;
   LBeforeMethod : string;
   I             : Integer;
   LIconPos      : Integer;
   LDonePos      : Integer;
   LStep         : Integer;
Begin
   Result := False;
   APrefix := '';
   If ATextBeforeCursor.IsEmpty Then
      Exit;

   LLower := LowerCase(ATextBeforeCursor);

   LQuotePos := LastDelimiter('''', LLower);
   If LQuotePos = 0 Then
      Exit;

   APrefix := Copy(ATextBeforeCursor, LQuotePos + 1, MaxInt);
   If Pos('''', APrefix) > 0 Then
      Exit;

   LScan := LQuotePos - 1;
   While (LScan >= 1) And (LLower[LScan] In [' ', #9, #13, #10, '(']) Do
      Dec(LScan);

   LIsName := False;
   LMatched := False;
   For LStep := 1 To 4 Do
      Begin
      While (LScan >= 1) And (LLower[LScan] In [' ', #9, #13, #10, '(', ',']) Do
         Dec(LScan);
      If LScan < 4 Then
         Exit;
      If NeoUIMatchIconMethod(LLower, LScan, LIsName) Then
         Begin
         LMatched := True;
         Break;
         End;
      If (LScan >= 1) And (LLower[LScan] = '''') And NeoUISkipStringBackward(LLower, LScan) Then
         Continue;
      Exit;
      End;
   If Not LMatched Then
      Exit;

   If LIsName Then
      Begin
      LBeforeMethod := Copy(LLower, 1, LScan - 4);
      LIconPos := NeoUILastIconOpenerPos(LBeforeMethod);

      If LIconPos = 0 Then
         Exit;

      LDonePos := 0;
      For I := Length(LBeforeMethod) - 4 DownTo 1 Do
         Begin
         If Copy(LBeforeMethod, I, 5) = '.done' Then
            Begin
            LDonePos := I;
            Break;
            End;
         End;

      If LDonePos > LIconPos Then
         Exit;
      End;

   Result := True;
End;

{ TNeoUIIconNameCache }

constructor TNeoUIIconNameCache.Create;
begin
  inherited Create;
  FNames := TStringList.Create;
  FNames.Sorted := True;
  FNames.Duplicates := dupIgnore;
end;

destructor TNeoUIIconNameCache.Destroy;
begin
  FNames.Free;
  inherited;
end;

procedure TNeoUIIconNameCache.Invalidate;
begin
  FNames.Clear;
  NeoUIIDEResetProjectAppIconsSync;
end;

Procedure TNeoUIIconNameCache.RefreshLocked;
Var
   LSource : TList<String>;
   LName   : String;
Begin
NeoUIIDESyncProjectAppIcons;
FNames.Clear;
LSource := NeoIcons.GetIconNamesBySource(TNeoIconSource.isAll);
Try
   If LSource <> Nil Then
      For LName In LSource Do
         FNames.Add(LName);
Finally
   LSource.Free;
   End;
End;

function TNeoUIIconNameCache.GetNames: TStringList;
begin
  RefreshLocked;
  Result := FNames;
end;

function TNeoUIIconNameCache.FilterByPrefix(const APrefix: string): TArray<string>;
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
