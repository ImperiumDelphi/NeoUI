unit NeoUI.IDE.ColorCodeInsight;

{ Ctrl+Espaço dentro dos () de um método de cor.
  A lista abre junto do cursor, como a de ícones, e o ColorSelect fica ao lado.
  O texto gravado é sempre $AARRGGBB. Fora desse contexto o binding devolve krUnhandled. }

interface

procedure RegisterColorCodeInsight;
procedure UnregisterColorCodeInsight;

implementation

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  System.Types,
  System.Generics.Collections,
  Vcl.Forms,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Menus,
  FMX.Types,
  FMX.Forms,
  FMX.Platform.Win,
  ToolsAPI,
  NeoUI.Form,
  NeoUI.Objects,
  NeoUI.Widget,
  NeoUI.Edit,
  NeoUI.Buttons,
  NeoUI.ColorSelect,
  NeoUI.IDE.ColorDSL,
  NeoUI.IDE.IconDSL;

const
  cListWidth   = 280;
  cPaneWidth   = 480;
  cPaneHeight  = 560;
  cPopupHeight = 560;
  cItemHeight  = 26;
  cHeaderHeight = 28;
  WM_NEO_COLOR = WM_USER + $4E43;

type
  TNeoColorHost = class(TNeoCustomForm)
  private
    FPick: TNeoColorSelect;
    FUse: TNeoTextButton;
    FNotify: HWND;
  public
    destructor Destroy; override;
    procedure Build(ANotify: HWND);
    procedure ApplySeed(const ASeed: string);
  end;

  TNeoUIColorCompletionPopup = class(Vcl.Forms.TCustomForm)
  private
    FItems: TStringList;
    FColors: TList<TAlphaColor>;
    FItemIndex: Integer;
    FTopIndex: Integer;
    FFilter: string;
    FBuffer: IOTAEditBuffer;
    FRow: Integer;
    FCol: Integer;
    FHost: TNeoColorHost;
    FHostWnd: HWND;
    FOldAppMessage: TMessageEvent;
    FMessageHooked: Boolean;
    function VisibleCount: Integer;
    function MaxTopIndex: Integer;
    procedure Rebuild;
    procedure ScrollBy(ADelta: Integer);
    procedure EnsureItemVisible;
    procedure ApplyColor(AColor: TAlphaColor);
    procedure PlaceHost;
    procedure HookMessages;
    procedure UnhookMessages;
    procedure HandleApplicationMessage(var Msg: TMsg; var Handled: Boolean);
    procedure ActivateAtCaret;
    procedure WMNeoColor(var Msg: TMessage); message WM_NEO_COLOR;
    procedure WMLButtonDown(var Msg: TWMLButtonDown); message WM_LBUTTONDOWN;
    procedure WMMouseActivate(var Msg: TWMMouseActivate); message WM_MOUSEACTIVATE;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    class var Active: TNeoUIColorCompletionPopup;
    class procedure ShowAtCursor(const ABuffer: IOTAEditBuffer; ARow, ACol: Integer; const ASeed: string);
    class procedure CloseActive;
  end;

  TNeoUIColorKeyBinding = class(TNotifierObject, IOTAKeyboardBinding)
  public
    function GetBindingType: TBindingType;
    function GetDisplayName: string;
    function GetName: string;
    procedure BindKeyboard(const BindingServices: IOTAKeyBindingServices);
    procedure ExecuteColorPick(const Context: IOTAKeyContext; KeyCode: TShortcut;
      var BindingResult: TKeyBindingResult);
  end;

var
  GColorKeyBinding: TNeoUIColorKeyBinding;
  GColorKeyBindingIndex: Integer = -1;

function IsPascalSource(const AFileName: string): Boolean;
var
  LExt: string;
begin
  LExt := LowerCase(ExtractFileExt(AFileName));
  Result := (LExt = '.pas') or (LExt = '.dpr');
end;

function AlphaToVcl(AColor: TAlphaColor): TColor;
var
  LRec: TAlphaColorRec;
begin
  LRec := TAlphaColorRec(AColor);
  Result := RGB(LRec.R, LRec.G, LRec.B);
end;

function BelongsToHost(AHostWnd, AWnd: HWND): Boolean;
begin
  Result := (AHostWnd <> 0) and ((AWnd = AHostWnd) or IsChild(AHostWnd, AWnd));
end;

destructor TNeoColorHost.Destroy;
begin
  { Libera os widgets com o AppScene ainda vivo. O destructor do form
    derruba o message manager antes dos filhos, e o picker aberto quebrava. }
  FreeAndNil(FPick);
  FreeAndNil(FUse);
  inherited;
end;

procedure TNeoColorHost.ApplySeed(const ASeed: string);
var
  LSeed: TAlphaColor;
begin
  if (FPick <> nil) and NeoUITryColorFromText(ASeed, LSeed) then
    FPick.Color(LSeed);
end;

procedure TNeoColorHost.Build(ANotify: HWND);
var
  LRoot: TNeoRectangle;
begin
  FNotify := ANotify;
  Caption := '';
  BorderStyle := TFmxFormBorderStyle.None;
  Width := cPaneWidth;
  Height := cPaneHeight;

  LRoot := Widget.Rectangle;
  AddChild(LRoot);
  LRoot.Align.Client;
  LRoot.Background.Color($FFF8FAFC).Thickness(0).Elevation(0).Done;

  FPick := Widget.ColorSelect;
  LRoot.Child(FPick);
  FPick.ShowOpacity(True);
  FPick.Theme.Ignore.Done;
  FPick.Background.Thickness(0).Elevation(0).Done;
  FPick.Align.Top;
  FPick.Height(32);
  FPick.Margins(8, 8, 8, 4);

  FUse := Widget.TextButton;
  LRoot.Child(FUse);
  FUse.Caption('Use this color');
  FUse.Text.Font.Color($FFFFFFFF).Size(14).Done.Done;
  FUse.Theme.Ignore.Done;
  FUse.Background.Color($FF6495ED).Radius(10).Thickness(0).Elevation(0).Done;
  FUse.OnClick(procedure(aSender: TObject)
    begin
      if (FPick <> nil) and (FNotify <> 0) then
        PostMessage(FNotify, WM_NEO_COLOR, WPARAM(FPick.PropColor), 0);
    end);
  FUse.Align.Bottom;
  FUse.Height(44);
  FUse.Margins(8, 0, 8, 8);
end;

constructor TNeoUIColorCompletionPopup.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  BorderStyle := bsNone;
  Position := poDesigned;
  DoubleBuffered := True;
  Width := cListWidth;
  Height := cPopupHeight;
  Color := clWindow;
  ParentFont := False;
  Font.Name := 'Segoe UI';
  Font.Size := 9;
  TabStop := False;
  FItems := TStringList.Create;
  FColors := TList<TAlphaColor>.Create;
  FItemIndex := 0;
  FTopIndex := 0;
end;

destructor TNeoUIColorCompletionPopup.Destroy;
begin
  UnhookMessages;
  FreeAndNil(FHost);
  FreeAndNil(FColors);
  FreeAndNil(FItems);
  inherited;
end;

procedure TNeoUIColorCompletionPopup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := WS_POPUP;
  Params.ExStyle := Params.ExStyle or WS_EX_TOPMOST or WS_EX_TOOLWINDOW;
end;

procedure TNeoUIColorCompletionPopup.WMMouseActivate(var Msg: TWMMouseActivate);
begin
  Msg.Result := MA_NOACTIVATE;
end;

function TNeoUIColorCompletionPopup.VisibleCount: Integer;
begin
  Result := (ClientHeight - cHeaderHeight) div cItemHeight;
  if Result < 1 then
    Result := 1;
end;

function TNeoUIColorCompletionPopup.MaxTopIndex: Integer;
begin
  Result := FItems.Count - VisibleCount;
  if Result < 0 then
    Result := 0;
end;

procedure TNeoUIColorCompletionPopup.Rebuild;
var
  LItem: TNeoNamedColor;
  LFilter: string;
  LSeed: TAlphaColor;
  I: Integer;
begin
  FItems.Clear;
  FColors.Clear;
  LFilter := LowerCase(Trim(FFilter));
  for LItem in NeoUINamedColors do
    if (LFilter = '') or (Pos(LFilter, LowerCase(LItem.Name)) > 0) then
    begin
      FItems.Add(LItem.Name);
      FColors.Add(LItem.Color);
    end;
  if FItems.Count = 0 then
    FItemIndex := -1
  else
  begin
    if (FItemIndex < 0) or (FItemIndex >= FItems.Count) then
      FItemIndex := 0;
    if NeoUITryColorFromText(FFilter, LSeed) then
      for I := 0 to FColors.Count - 1 do
        if FColors[I] = LSeed then
        begin
          FItemIndex := I;
          Break;
        end;
  end;
  if FTopIndex > MaxTopIndex then
    FTopIndex := MaxTopIndex;
  if FTopIndex < 0 then
    FTopIndex := 0;
  EnsureItemVisible;
  Invalidate;
end;

procedure TNeoUIColorCompletionPopup.EnsureItemVisible;
begin
  if FItemIndex < 0 then
    Exit;
  if FItemIndex < FTopIndex then
    FTopIndex := FItemIndex
  else if FItemIndex >= FTopIndex + VisibleCount then
    FTopIndex := FItemIndex - VisibleCount + 1;
  if FTopIndex < 0 then
    FTopIndex := 0;
  if FTopIndex > MaxTopIndex then
    FTopIndex := MaxTopIndex;
end;

procedure TNeoUIColorCompletionPopup.ScrollBy(ADelta: Integer);
var
  LTop: Integer;
begin
  LTop := FTopIndex + ADelta;
  if LTop < 0 then
    LTop := 0;
  if LTop > MaxTopIndex then
    LTop := MaxTopIndex;
  if LTop <> FTopIndex then
  begin
    FTopIndex := LTop;
    Invalidate;
  end;
end;

procedure TNeoUIColorCompletionPopup.Paint;
var
  I, LIdx, LRowTop, LTextY: Integer;
  LRect, LSwatch, LTrack, LThumb: TRect;
  LCaption: string;
  LRange, LThumbH, LThumbTop: Integer;
begin
  Canvas.Brush.Color := clWindow;
  Canvas.FillRect(ClientRect);
  Canvas.Font.Assign(Font);

  Canvas.Brush.Color := $00F4F4F4;
  Canvas.FillRect(Rect(0, 0, ClientWidth, cHeaderHeight));
  Canvas.Font.Color := clGrayText;
  if FFilter = '' then
    LCaption := 'Colors  (' + IntToStr(FItems.Count) + ')'
  else
    LCaption := FFilter;
  Canvas.TextOut(8, (cHeaderHeight - Canvas.TextHeight('Ag')) div 2, LCaption);

  for I := 0 to VisibleCount - 1 do
  begin
    LIdx := FTopIndex + I;
    if LIdx >= FItems.Count then
      Break;
    LRowTop := cHeaderHeight + I * cItemHeight;
    LRect := Rect(2, LRowTop, ClientWidth - 10, LRowTop + cItemHeight - 1);
    if LIdx = FItemIndex then
    begin
      Canvas.Brush.Color := clHighlight;
      Canvas.Font.Color := clHighlightText;
    end
    else
    begin
      Canvas.Brush.Color := clWindow;
      Canvas.Font.Color := clWindowText;
    end;
    Canvas.FillRect(LRect);
    LSwatch := Rect(8, LRowTop + 4, 26, LRowTop + cItemHeight - 5);
    Canvas.Brush.Color := AlphaToVcl(FColors[LIdx]);
    Canvas.Pen.Color := clGray;
    Canvas.Rectangle(LSwatch);
    Canvas.Brush.Style := bsClear;
    LTextY := LRowTop + (cItemHeight - Canvas.TextHeight('Ag')) div 2;
    Canvas.TextOut(32, LTextY, FItems[LIdx]);
    Canvas.Brush.Style := bsSolid;
  end;

  LTrack := Rect(ClientWidth - 8, cHeaderHeight, ClientWidth - 2, ClientHeight - 2);
  Canvas.Brush.Color := $00E6E6E6;
  Canvas.Pen.Color := $00E6E6E6;
  Canvas.Rectangle(LTrack);
  if FItems.Count > VisibleCount then
  begin
    LRange := LTrack.Height;
    LThumbH := MulDiv(LRange, VisibleCount, FItems.Count);
    if LThumbH < 18 then
      LThumbH := 18;
    if MaxTopIndex = 0 then
      LThumbTop := LTrack.Top
    else
      LThumbTop := LTrack.Top + MulDiv(LRange - LThumbH, FTopIndex, MaxTopIndex);
    LThumb := Rect(LTrack.Left, LThumbTop, LTrack.Right, LThumbTop + LThumbH);
    Canvas.Brush.Color := $00A0A0A0;
    Canvas.Pen.Color := $00A0A0A0;
    Canvas.Rectangle(LThumb);
  end;

  Canvas.Pen.Color := $00C0C0C0;
  Canvas.Brush.Style := bsClear;
  Canvas.Rectangle(0, 0, Width, Height);
end;

procedure TNeoUIColorCompletionPopup.WMLButtonDown(var Msg: TWMLButtonDown);
var
  LIdx, LRange, LThumbH, LThumbTop: Integer;
begin
  if Msg.XPos >= ClientWidth - 8 then
  begin
    if FItems.Count > VisibleCount then
    begin
      LRange := ClientHeight - cHeaderHeight - 2;
      LThumbH := MulDiv(LRange, VisibleCount, FItems.Count);
      if LThumbH < 18 then
        LThumbH := 18;
      LThumbTop := Msg.YPos - cHeaderHeight - (LThumbH div 2);
      if LThumbTop < 0 then
        LThumbTop := 0;
      if LRange <= LThumbH then
        FTopIndex := 0
      else
        FTopIndex := MulDiv(MaxTopIndex, LThumbTop, LRange - LThumbH);
      if FTopIndex < 0 then
        FTopIndex := 0;
      if FTopIndex > MaxTopIndex then
        FTopIndex := MaxTopIndex;
      Invalidate;
    end;
    Exit;
  end;
  if Msg.YPos < cHeaderHeight then
    Exit;
  LIdx := FTopIndex + ((Msg.YPos - cHeaderHeight) div cItemHeight);
  if (LIdx >= 0) and (LIdx < FItems.Count) then
    ApplyColor(FColors[LIdx]);
end;

procedure TNeoUIColorCompletionPopup.WMNeoColor(var Msg: TMessage);
begin
  ApplyColor(TAlphaColor(Msg.WParam));
end;

procedure TNeoUIColorCompletionPopup.ApplyColor(AColor: TAlphaColor);
var
  LPosition: IOTAEditPosition;
  LText, LAfter, LMethod: string;
  LArg, LBefore, LTail: Integer;
begin
  if FBuffer = nil then
  begin
    CloseActive;
    Exit;
  end;
  LPosition := FBuffer.EditPosition;
  if LPosition = nil then
  begin
    CloseActive;
    Exit;
  end;
  LPosition.Move(FRow, FCol);
  LText := NeoUIEditorGetTextBeforeCursorInBuffer(FBuffer);
  if not NeoUITryParseColorContext(LText, LMethod, LArg, LBefore) then
  begin
    CloseActive;
    Exit;
  end;
  LAfter := LPosition.Read(400);
  LTail := NeoUIColorArgTailLength(LAfter);
  if LBefore > 0 then
    LPosition.BackspaceDelete(LBefore);
  if LTail > 0 then
    LPosition.Delete(LTail);
  LPosition.InsertText(NeoUIAlphaColorLiteral(AColor));
  CloseActive;
end;

procedure TNeoUIColorCompletionPopup.ActivateAtCaret;
var
  LCaret: TPoint;
  LFocus: HWND;
  LX, LY: Integer;
begin
  LFocus := GetFocus;
  if (LFocus <> 0) and GetCaretPos(LCaret) then
  begin
    Winapi.Windows.ClientToScreen(LFocus, LCaret);
    LX := LCaret.X;
    LY := LCaret.Y + 18;
  end
  else
  begin
    LX := (Vcl.Forms.Screen.Width - (cListWidth + cPaneWidth)) div 2;
    LY := (Vcl.Forms.Screen.Height - Height) div 3;
  end;
  if LX + cListWidth + cPaneWidth > Vcl.Forms.Screen.WorkAreaWidth then
    LX := Vcl.Forms.Screen.WorkAreaWidth - (cListWidth + cPaneWidth);
  if LY + cPaneHeight > Vcl.Forms.Screen.WorkAreaHeight then
    LY := Vcl.Forms.Screen.WorkAreaHeight - cPaneHeight;
  if LX < 0 then
    LX := 0;
  if LY < 0 then
    LY := 0;
  HandleNeeded;
  SetBounds(LX, LY, cListWidth, cPopupHeight);
  ShowWindow(Handle, SW_SHOWNOACTIVATE);
  SetWindowPos(Handle, HWND_TOPMOST, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
  Invalidate;
end;

procedure TNeoUIColorCompletionPopup.PlaceHost;
var
  LWnd: HWND;
  LPt: TPoint;
begin
  if FHost = nil then
    Exit;
  LWnd := FmxHandleToHWND(FHost.Handle);
  FHostWnd := LWnd;
  LPt := Point(Width, 0);
  Winapi.Windows.ClientToScreen(Handle, LPt);
  SetWindowPos(LWnd, HWND_TOPMOST, LPt.X, LPt.Y, cPaneWidth, cPaneHeight,
    SWP_SHOWWINDOW or SWP_NOACTIVATE);
end;

procedure TNeoUIColorCompletionPopup.HookMessages;
begin
  if (Vcl.Forms.Application = nil) or FMessageHooked then
    Exit;
  FOldAppMessage := Vcl.Forms.Application.OnMessage;
  Vcl.Forms.Application.OnMessage := HandleApplicationMessage;
  FMessageHooked := True;
end;

procedure TNeoUIColorCompletionPopup.UnhookMessages;
var
  LCurrent, LOurs: TMethod;
begin
  if not FMessageHooked then
    Exit;
  if Vcl.Forms.Application <> nil then
  begin
    LCurrent := TMethod(Vcl.Forms.Application.OnMessage);
    LOurs.Data := Self;
    LOurs.Code := @TNeoUIColorCompletionPopup.HandleApplicationMessage;
    if (LCurrent.Code = LOurs.Code) and (LCurrent.Data = LOurs.Data) then
      Vcl.Forms.Application.OnMessage := FOldAppMessage;
  end;
  FMessageHooked := False;
  FOldAppMessage := nil;
end;

procedure TNeoUIColorCompletionPopup.HandleApplicationMessage(var Msg: TMsg; var Handled: Boolean);
var
  LOld: TMethod;
  LChar: Char;
begin
  LOld := TMethod(FOldAppMessage);
  if LOld.Code <> nil then
    FOldAppMessage(Msg, Handled);
  if Handled or (Active <> Self) then
    Exit;

  case Msg.message of
    WM_LBUTTONDOWN, WM_RBUTTONDOWN, WM_MBUTTONDOWN, WM_NCLBUTTONDOWN:
      if (Msg.hwnd <> Handle) and not BelongsToHost(FHostWnd, Msg.hwnd) then
        CloseActive;
    WM_MOUSEWHEEL:
      if not BelongsToHost(FHostWnd, Msg.hwnd) then
      begin
        if SmallInt(Msg.wParam shr 16) > 0 then
          ScrollBy(-3)
        else
          ScrollBy(3);
        Handled := True;
      end;
    WM_KEYDOWN:
      case Msg.wParam of
        VK_ESCAPE:
          begin
            CloseActive;
            Handled := True;
          end;
        VK_RETURN:
          begin
            if (FItemIndex >= 0) and (FItemIndex < FColors.Count) then
              ApplyColor(FColors[FItemIndex]);
            Handled := True;
          end;
        VK_UP:
          begin
            if FItemIndex > 0 then
              Dec(FItemIndex);
            EnsureItemVisible;
            Invalidate;
            Handled := True;
          end;
        VK_DOWN:
          begin
            if FItemIndex < FItems.Count - 1 then
              Inc(FItemIndex);
            EnsureItemVisible;
            Invalidate;
            Handled := True;
          end;
        VK_PRIOR:
          begin
            ScrollBy(-VisibleCount);
            FItemIndex := FTopIndex;
            Invalidate;
            Handled := True;
          end;
        VK_NEXT:
          begin
            ScrollBy(VisibleCount);
            FItemIndex := FTopIndex;
            Invalidate;
            Handled := True;
          end;
        VK_BACK:
          if not BelongsToHost(FHostWnd, GetFocus) then
          begin
            if FFilter <> '' then
              Delete(FFilter, Length(FFilter), 1);
            Rebuild;
            Handled := True;
          end;
      end;
    WM_CHAR:
      if not BelongsToHost(FHostWnd, GetFocus) then
      begin
        LChar := Char(Msg.wParam);
        if (Ord(LChar) >= 32) and (Ord(LChar) <> 127) then
        begin
          FFilter := FFilter + LChar;
          FItemIndex := 0;
          FTopIndex := 0;
          Rebuild;
          Handled := True;
        end;
      end;
  end;
end;

class procedure TNeoUIColorCompletionPopup.ShowAtCursor(const ABuffer: IOTAEditBuffer;
  ARow, ACol: Integer; const ASeed: string);
var
  LPopup: TNeoUIColorCompletionPopup;
  LSeedColor: TAlphaColor;
  LEditor: HWND;
  I: Integer;
begin
  CloseActive;
  LPopup := TNeoUIColorCompletionPopup.Create(nil);
  try
    LPopup.FBuffer := ABuffer;
    LPopup.FRow := ARow;
    LPopup.FCol := ACol;
    LPopup.Rebuild;
    if NeoUITryColorFromText(ASeed, LSeedColor) then
      for I := 0 to LPopup.FColors.Count - 1 do
        if LPopup.FColors[I] = LSeedColor then
        begin
          LPopup.FItemIndex := I;
          LPopup.EnsureItemVisible;
          Break;
        end;
    Active := LPopup;
    LPopup.ActivateAtCaret;
    LEditor := GetFocus;
    LPopup.FHost := TNeoColorHost.CreateNew(nil);
    LPopup.FHost.Build(LPopup.Handle);
    LPopup.FHost.Show;
    LPopup.PlaceHost;
    { Igual ao Ctrl+I: a cor do texto só entra no frame depois que ele está na tela. }
    LPopup.FHost.ApplySeed(ASeed);
    if LEditor <> 0 then
      Winapi.Windows.SetFocus(LEditor);
    LPopup.HookMessages;
  except
    LPopup.Free;
    if Active = LPopup then
      Active := nil;
    raise;
  end;
end;

class procedure TNeoUIColorCompletionPopup.CloseActive;
var
  LPopup: TNeoUIColorCompletionPopup;
begin
  LPopup := Active;
  if LPopup = nil then
    Exit;
  Active := nil;
  LPopup.Free;
end;

procedure TNeoUIColorKeyBinding.BindKeyboard(const BindingServices: IOTAKeyBindingServices);
begin
  BindingServices.AddKeyBinding([ShortCut(VK_SPACE, [ssCtrl])], ExecuteColorPick, nil);
end;

function EditorTextAfter(const APosition: IOTAEditPosition; ARow, ACol: Integer): string;
var
  I, LBreak: Integer;
  LLine: string;
begin
  Result := '';
  if APosition = nil then
    Exit;
  APosition.Save;
  try
    for I := 0 to 6 do
    begin
      if not APosition.Move(ARow + I, 1) then
        Break;
      LLine := APosition.Read(1000);
      LBreak := Pos(#13, LLine);
      if LBreak = 0 then
        LBreak := Pos(#10, LLine);
      if LBreak > 0 then
        LLine := Copy(LLine, 1, LBreak - 1);
      if I = 0 then
      begin
        if ACol > Length(LLine) then
          LLine := ''
        else
          LLine := Copy(LLine, ACol, MaxInt);
      end;
      if (Result <> '') and (LLine <> '') then
        Result := Result + ' ';
      Result := Result + LLine;
      if Pos(')', LLine) > 0 then
        Break;
    end;
  finally
    APosition.Restore;
  end;
end;

procedure TNeoUIColorKeyBinding.ExecuteColorPick(const Context: IOTAKeyContext; KeyCode: TShortcut;
  var BindingResult: TKeyBindingResult);
var
  LBuffer: IOTAEditBuffer;
  LPosition: IOTAEditPosition;
  LText, LAfter, LSeed, LMethod: string;
  LArg, LBefore, LTail, LRow, LCol: Integer;
begin
  BindingResult := krUnhandled;
  if Context = nil then
    Exit;
  LBuffer := Context.EditBuffer;
  if LBuffer = nil then
    Exit;
  if not IsPascalSource(LBuffer.FileName) then
    Exit;

  LText := NeoUIEditorGetTextBeforeCursorInBuffer(LBuffer);
  if not NeoUITryParseColorContext(LText, LMethod, LArg, LBefore) then
    Exit;

  LPosition := LBuffer.EditPosition;
  if LPosition = nil then
    Exit;
  LRow := LPosition.Row;
  LCol := LPosition.Column;
  LAfter := EditorTextAfter(LPosition, LRow, LCol);
  LTail := NeoUIColorArgTailLength(LAfter);
  LSeed := '';
  if LBefore > 0 then
    LSeed := Copy(LText, Length(LText) - LBefore + 1, LBefore);
  LSeed := LSeed + Copy(LAfter, 1, LTail);

  BindingResult := krHandled;
  TNeoUIColorCompletionPopup.ShowAtCursor(LBuffer, LRow, LCol, LSeed);
end;

function TNeoUIColorKeyBinding.GetBindingType: TBindingType;
begin
  Result := btPartial;
end;

function TNeoUIColorKeyBinding.GetDisplayName: string;
begin
  Result := 'NeoUI Color Completion';
end;

function TNeoUIColorKeyBinding.GetName: string;
begin
  Result := 'NeoUI.ColorCompletion';
end;

procedure RegisterColorCodeInsight;
var
  LKeyboard: IOTAKeyboardServices;
begin
  if GColorKeyBindingIndex >= 0 then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if GColorKeyBinding = nil then
    GColorKeyBinding := TNeoUIColorKeyBinding.Create;
  if Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    GColorKeyBindingIndex := LKeyboard.AddKeyboardBinding(GColorKeyBinding);
end;

procedure UnregisterColorCodeInsight;
var
  LKeyboard: IOTAKeyboardServices;
begin
  TNeoUIColorCompletionPopup.CloseActive;
  if (GColorKeyBindingIndex >= 0) and (BorlandIDEServices <> nil) and
     Supports(BorlandIDEServices, IOTAKeyboardServices, LKeyboard) then
    LKeyboard.RemoveKeyboardBinding(GColorKeyBindingIndex);
  GColorKeyBindingIndex := -1;
  GColorKeyBinding := nil;
end;

end.
