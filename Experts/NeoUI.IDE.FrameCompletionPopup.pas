unit NeoUI.IDE.FrameCompletionPopup;

{ Autocomplete de nomes de Framee — THintWindow com lista desenhada (TListBox nao aparece no IDE) }

interface

uses
  ToolsAPI;

function NeoUIShowFrameCompletion(const AEditBuffer: IOTAEditBuffer): Boolean;
procedure NeoUICloseFrameCompletion;
procedure NeoUIShutdownFrameExperts;
procedure NeoUIResetFrameExpertsState;
function NeoUIFrameExpertsUnloading: Boolean;
procedure RegisterFrameCompletionNotifier;

implementation

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Types,
  System.UITypes,
  System.Math,
  System.Classes,
  Vcl.Forms,
  Vcl.Graphics,
  Vcl.Controls,
  NeoUI.IDE.UninstallLog,
  NeoUI.IDE.FrameDSL,
  NeoUI.IDE.ProjectFrames;

const
  cPopupWidth = 410;
  cPopupMinItemHeight = 32;
  cPopupMaxVisibleItems = 16;

type
  TNeoUIFrameCompletionNotifier = class(TNotifierObject, IOTAIDENotifier)
  public
    procedure AfterSave;
    procedure BeforeSave;
    procedure Destroyed;
    procedure Modified;
    procedure FileNotification(NotifyCode: TOTAFileNotification;
      const FileName: string; var Cancel: Boolean);
    procedure BeforeCompile(const Project: IOTAProject; var Cancel: Boolean);
    procedure AfterCompile(Succeeded: Boolean);
  end;

  TNeoUIFrameCompletionPopup = class(TCustomForm)
  private
    FItems         : TStringList;
    FItemIndex     : Integer;
    FTopIndex      : Integer;
    FItemHeight    : Integer;
    FPrefix        : string;
    FOldAppMessage : TMessageEvent;
    FMessageHooked : Boolean;
    FResizing      : Boolean;
    FResizeDir     : Integer;
    FStartMouse    : TPoint;
    FStartWidth    : Integer;
    FStartHeight   : Integer;
    procedure UpdateItemMetrics;
    function CurrentEditBuffer: IOTAEditBuffer;
    procedure BuildList;
    procedure SyncPrefixFromEditor;
    procedure AcceptSelection;
    procedure MoveSelection(ADelta: Integer);
    procedure EnsureItemVisible;
    procedure UpdatePopupSize;
    function MaxVisibleItems: Integer;
    procedure HandleApplicationMessage(var Msg: TMsg; var Handled: Boolean);
    procedure HookMessages;
    procedure UnhookMessages;
    procedure ActivateAtCaret;
    procedure WMSyncPrefix(var Msg: TMessage); message WM_USER + $4E49;
    procedure WMLButtonDown(var Msg: TWMLButtonDown); message WM_LBUTTONDOWN;
    procedure WMLButtonDblClk(var Msg: TWMLButtonDblClk); message WM_LBUTTONDBLCLK;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;
    procedure WMMouseMove(var Msg: TWMMouseMove); message WM_MOUSEMOVE;
    procedure WMLButtonUp(var Msg: TWMLButtonUp); message WM_LBUTTONUP;
    procedure WMCancelMode(var Msg: TMessage); message WM_CANCELMODE;
    procedure WMMouseActivate(var Msg: TWMMouseActivate); message WM_MOUSEACTIVATE;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    class var Active: TNeoUIFrameCompletionPopup;
    class var FUserWidth: Integer;
    class var FUserHeight: Integer;
    class function ShowForBuffer(const AEditBuffer: IOTAEditBuffer): Boolean;
    class procedure CloseActive;
  end;

var
  GFrameCompletionNotifier: TNeoUIFrameCompletionNotifier;
  GFrameCompletionNotifierIndex: Integer = -1;
  GNeoUIFrameExpertsUnloading: Boolean = False;

procedure RegisterFrameCompletionNotifier;
var
  LServices: IOTAServices;
begin
  if GFrameCompletionNotifierIndex >= 0 then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if not Supports(BorlandIDEServices, IOTAServices, LServices) then
    Exit;
  GFrameCompletionNotifier := TNeoUIFrameCompletionNotifier.Create;
  GFrameCompletionNotifierIndex := LServices.AddNotifier(GFrameCompletionNotifier);
end;

procedure UnregisterFrameCompletionNotifier;
var
  LServices: IOTAServices;
  LNotifier: TNeoUIFrameCompletionNotifier;
begin
  NeoUIUninstallEnter('UnregisterFrameCompletionNotifier');
  try
    if GFrameCompletionNotifierIndex < 0 then
      Exit;
    NeoUIUninstallEnter('UnregisterFrameCompletionNotifier.RemoveNotifier');
    if Supports(BorlandIDEServices, IOTAServices, LServices) then
      LServices.RemoveNotifier(GFrameCompletionNotifierIndex);
    NeoUIUninstallLeave('UnregisterFrameCompletionNotifier.RemoveNotifier');
    GFrameCompletionNotifierIndex := -1;
    NeoUIUninstallEnter('UnregisterFrameCompletionNotifier.Free');
    LNotifier := GFrameCompletionNotifier;
    GFrameCompletionNotifier := nil;
    if LNotifier <> nil then
      LNotifier.Free;
    NeoUIUninstallLeave('UnregisterFrameCompletionNotifier.Free');
  finally
    NeoUIUninstallLeave('UnregisterFrameCompletionNotifier');
  end;
end;

function NeoUIFrameExpertsUnloading: Boolean;
begin
  Result := GNeoUIFrameExpertsUnloading;
end;

procedure NeoUIResetFrameExpertsState;
begin
  GNeoUIFrameExpertsUnloading := False;
end;

procedure NeoUIShutdownFrameExperts;
begin
  NeoUIUninstallEnter('NeoUIShutdownFrameExperts');
  try
    if GNeoUIFrameExpertsUnloading then
      Exit;
    GNeoUIFrameExpertsUnloading := True;
    NeoUICloseFrameCompletion;
    UnregisterFrameCompletionNotifier;
  finally
    NeoUIUninstallLeave('NeoUIShutdownFrameExperts');
  end;
end;

{ TNeoUIFrameCompletionNotifier }

procedure TNeoUIFrameCompletionNotifier.AfterSave;
begin
end;

procedure TNeoUIFrameCompletionNotifier.BeforeSave;
begin
end;

procedure TNeoUIFrameCompletionNotifier.Destroyed;
begin
end;

procedure TNeoUIFrameCompletionNotifier.Modified;
begin
  NeoUIIDEResetProjectFramesSync;
end;

procedure TNeoUIFrameCompletionNotifier.FileNotification(NotifyCode: TOTAFileNotification;
  const FileName: string; var Cancel: Boolean);
begin
  case NotifyCode of
    ofnFileOpened:
      if SameText(ExtractFileExt(FileName), '.fmx') then
        NeoUIIDEResetProjectFramesSync;
    ofnFileClosing:
      begin
        if SameText(ExtractFileExt(FileName), '.fmx') then
          NeoUIIDEResetProjectFramesSync;
        NeoUICloseFrameCompletion;
      end;
    ofnActiveProjectChanged:
      NeoUIIDEResetProjectFramesSync;
    ofnBeginProjectGroupClose:
      begin
        NeoUIIDEResetProjectFramesSync;
        NeoUICloseFrameCompletion;
      end;
    ofnPackageUninstalled:
      begin
        NeoUIUninstallLog('IDE FileNotification ofnPackageUninstalled: ' + FileName);
        NeoUICloseFrameCompletion;
      end;
    ofnPackageInstalled:
      NeoUIUninstallLog('IDE FileNotification ofnPackageInstalled: ' + FileName);
  end;
end;

procedure TNeoUIFrameCompletionNotifier.BeforeCompile(const Project: IOTAProject; var Cancel: Boolean);
begin
  NeoUIIDEResetProjectFramesSync;
  NeoUIIDESyncProjectFrames;
end;

procedure TNeoUIFrameCompletionNotifier.AfterCompile(Succeeded: Boolean);
begin
end;

{ TNeoUIFrameCompletionPopup }

constructor TNeoUIFrameCompletionPopup.Create(AOwner : TComponent);
Begin
   Inherited CreateNew(AOwner);
   BorderStyle := bsNone;
   Position := poDesigned;
   DoubleBuffered := True;
   Width := cPopupWidth;
   Color := clWindow;
   ParentFont := False;
   Font.Name := 'Segoe UI';
   Font.Size := 9;
   TabStop := False;
   Enabled := True;
   FItems := TStringList.Create;
   FItemIndex := 0;
   FTopIndex := 0;
   FItemHeight := cPopupMinItemHeight;
   FMessageHooked := False;
   FResizing := False;
   FResizeDir := 0;
   UpdateItemMetrics;
   Height := FItemHeight * 8;
End;

procedure TNeoUIFrameCompletionPopup.UpdateItemMetrics;
var
  LTextH: Integer;
  LDC: HDC;
  LCanvas: TCanvas;
begin
  LTextH := 0;
  if HandleAllocated then
  begin
    Canvas.Font.Assign(Font);
    LTextH := Canvas.TextHeight('Ag');
  end
  else
  begin
    LDC := GetDC(0);
    LCanvas := TCanvas.Create;
    try
      LCanvas.Handle := LDC;
      LCanvas.Font.Assign(Font);
      LTextH := LCanvas.TextHeight('Ag');
    finally
      LCanvas.Handle := 0;
      ReleaseDC(0, LDC);
      LCanvas.Free;
    end;
  end;
  FItemHeight := LTextH + 6;
  if FItemHeight < cPopupMinItemHeight then
    FItemHeight := cPopupMinItemHeight;
end;

destructor TNeoUIFrameCompletionPopup.Destroy;
begin
  FItems.Free;
  inherited;
end;

procedure TNeoUIFrameCompletionPopup.CreateParams(var Params : TCreateParams);
Begin
   Inherited CreateParams(Params);
   Params.Style := WS_POPUP;
   Params.ExStyle := Params.ExStyle Or WS_EX_TOPMOST Or WS_EX_TOOLWINDOW;
End;

procedure TNeoUIFrameCompletionPopup.WMMouseActivate(var Msg : TWMMouseActivate);
Begin
   Msg.Result := MA_NOACTIVATE;
End;

function TNeoUIFrameCompletionPopup.CurrentEditBuffer: IOTAEditBuffer;
var
  LEditorServices: IOTAEditorServices;
begin
  Result := nil;
  if BorlandIDEServices = nil then
    Exit;
  if Supports(BorlandIDEServices, IOTAEditorServices, LEditorServices) then
    Result := LEditorServices.TopBuffer;
end;

procedure TNeoUIFrameCompletionPopup.UpdatePopupSize;
var
  LVisible: Integer;
begin
  UpdateItemMetrics;
  if FUserWidth > 0 then
    Width := FUserWidth
  else
    Width := cPopupWidth;

  if FUserHeight > 0 then
    Height := FUserHeight
  else
    begin
    if FItems.Count = 0 then
      LVisible := 1
    else
      LVisible := Min(FItems.Count, cPopupMaxVisibleItems);
    Height := LVisible * FItemHeight + 8;
    end;
end;

function TNeoUIFrameCompletionPopup.MaxVisibleItems : Integer;
Begin
   Result := Height Div FItemHeight;
   If Result < 1 Then
      Result := 1;
End;



procedure TNeoUIFrameCompletionPopup.Paint;
Var
   I, LIdx, LRowTop, LTextY, LTextH : Integer;
   LRect                           : TRect;
   LBgCol, LFgCol                  : TColor;
Begin
   UpdateItemMetrics;
   Canvas.Font.Assign(Font);
   LTextH := Canvas.TextHeight('Ag');
   Canvas.Brush.Color := clWindow;
   Canvas.FillRect(ClientRect);

   If FItems.Count = 0 Then
      Begin
      Canvas.Font.Color := clGrayText;
      Canvas.TextOut(8, 6, '(no frames)');
      End
   Else
      Begin
      For I := 0 to Min(MaxVisibleItems, FItems.Count - FTopIndex) - 1 Do
         Begin
         LIdx    := FTopIndex + I;
         LRowTop := 4 + I * FItemHeight;
         LRect   := Rect(4, LRowTop, Width - 4, LRowTop + FItemHeight);
         If LIdx = FItemIndex Then
            Begin
            LBgCol := clHighlight;
            LFgCol := clHighlightText;
            End
         Else
            Begin
            LBgCol := clWindow;
            LFgCol := clWindowText;
            End;
            
         Canvas.Brush.Color := LBgCol;
         Canvas.Font.Color  := LFgCol;
         Canvas.Pen.Color   := LBgCol;
         
         If LIdx = FItemIndex Then
            Begin
            Canvas.RoundRect(LRect.Left, LRect.Top, LRect.Right, LRect.Bottom, 6, 6);
            End;
         
         LTextY := LRowTop + (FItemHeight - LTextH) Div 2;
         If LTextY < LRowTop Then
            LTextY := LRowTop;
            
         // Draw text without icon shift
         Canvas.Brush.Style := bsClear;
         Canvas.TextOut(8, LTextY, FItems[LIdx]);
         End;
      End;

   // Draw beautiful, premium, subtle border
   Canvas.Pen.Color := $00C0C0C0; // elegant light gray
   Canvas.Pen.Width := 1;
   Canvas.Brush.Style := bsClear;
   Canvas.Rectangle(0, 0, Width, Height);

   // Draw subtle, elegant bottom-right resize grip
   Canvas.Pen.Color := $00909090; // slightly darker gray
   Canvas.MoveTo(Width - 4, Height - 12);
   Canvas.LineTo(Width - 12, Height - 4);
   
   Canvas.MoveTo(Width - 4, Height - 8);
   Canvas.LineTo(Width - 8, Height - 4);
   
   Canvas.MoveTo(Width - 4, Height - 4);
   Canvas.LineTo(Width - 5, Height - 4);
End;

procedure TNeoUIFrameCompletionPopup.WMSize(var Msg : TWMSize);
Begin
   Inherited;
   If (Width <> cPopupWidth) Or (FUserWidth > 0) Then
      Begin
      FUserWidth := Width;
      FUserHeight := Height;
      End;
End;

procedure TNeoUIFrameCompletionPopup.EnsureItemVisible;
Var
   LMaxVisible : Integer;
Begin
   LMaxVisible := MaxVisibleItems;
   If FItemIndex < FTopIndex Then
      FTopIndex := FItemIndex
   Else If FItemIndex >= FTopIndex + LMaxVisible Then
      FTopIndex := FItemIndex - LMaxVisible + 1;
   If FTopIndex < 0 Then
      FTopIndex := 0;
End;

procedure TNeoUIFrameCompletionPopup.ActivateAtCaret;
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
    LX := (Screen.Width - Width) div 2;
    LY := (Screen.Height - Height) div 3;
  end;

  if LX + Width > Screen.WorkAreaWidth then
    LX := Screen.WorkAreaWidth - Width;
  if LY + Height > Screen.WorkAreaHeight then
    LY := Screen.WorkAreaHeight - Height;
  if LX < 0 then
    LX := 0;
  if LY < 0 then
    LY := 0;

  HandleNeeded;
  SetBounds(LX, LY, Width, Height);
  ShowWindow(Handle, SW_SHOWNOACTIVATE);
  SetWindowPos(Handle, HWND_TOPMOST, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_NOACTIVATE);
  Invalidate;
end;

procedure TNeoUIFrameCompletionPopup.HookMessages;
begin
  if (Application = nil) or FMessageHooked then
    Exit;
  FOldAppMessage := Application.OnMessage;
  Application.OnMessage := HandleApplicationMessage;
  FMessageHooked := True;
end;

procedure TNeoUIFrameCompletionPopup.UnhookMessages;
var
  LCurrent: TMethod;
  LOurs: TMethod;
begin
  if not FMessageHooked then
    Exit;
  if Application <> nil then
  begin
    LCurrent := TMethod(Application.OnMessage);
    LOurs.Data := Self;
    LOurs.Code := @TNeoUIFrameCompletionPopup.HandleApplicationMessage;
    if (LCurrent.Code = LOurs.Code) and (LCurrent.Data = LOurs.Data) then
      Application.OnMessage := FOldAppMessage;
  end;
  FMessageHooked := False;
  FOldAppMessage := nil;
end;

procedure TNeoUIFrameCompletionPopup.SyncPrefixFromEditor;
Var
   LText   : string;
   LBuffer : IOTAEditBuffer;
Begin
   LBuffer := CurrentEditBuffer;
   If LBuffer = Nil Then
      Begin
      NeoUIUninstallLog('SyncPrefixFromEditor: LBuffer is Nil, closing active');
      CloseActive;
      Exit;
      End;
   LText := NeoUIEditorGetTextBeforeCursorInBuffer(LBuffer);
   NeoUIUninstallLog('SyncPrefixFromEditor: Text before cursor = "' + LText + '"');
   If Not NeoUITryParseFrameNameContext(LText, FPrefix) Then
      Begin
      NeoUIUninstallLog('SyncPrefixFromEditor: NeoUITryParseFrameNameContext failed, closing active');
      CloseActive;
      Exit;
      End;
   NeoUIUninstallLog('SyncPrefixFromEditor: Successfully parsed prefix = "' + FPrefix + '"');
   BuildList;
   UpdatePopupSize;
   Invalidate;
End;

procedure TNeoUIFrameCompletionPopup.BuildList;
Var
   LCache    : TNeoUIFrameNameCache;
   LAllNames : TStringList;
   LName     : string;
   LSel      : string;
   LIdx      : Integer;
   LFilter   : string;
Begin
   LSel := '';
   If (FItemIndex >= 0) And (FItemIndex < FItems.Count) Then
      LSel := FItems[FItemIndex];

   FItems.BeginUpdate;
   Try
      FItems.Clear;
      LCache := TNeoUIFrameNameCache.Create;
      Try
         LAllNames := LCache.GetNames;
         LFilter := LowerCase(FPrefix);
         For LName In LAllNames Do
            Begin
            If LFilter.IsEmpty Or (Pos(LFilter, LowerCase(LName)) > 0) Then
               FItems.Add(LName);
            End;
      Finally
         LCache.Free;
         End;

      If FItems.Count = 0 Then
         Begin
         FItemIndex := -1;
         FTopIndex := 0;
         End
      Else
         Begin
         LIdx := FItems.IndexOf(LSel);
         If LIdx >= 0 Then
            FItemIndex := LIdx
         Else
            FItemIndex := 0;
         EnsureItemVisible;
         End;
   Finally
      FItems.EndUpdate;
      End;
End;

procedure TNeoUIFrameCompletionPopup.MoveSelection(ADelta: Integer);
begin
  if FItems.Count = 0 then
    Exit;
  if FItemIndex < 0 then
    FItemIndex := 0
  else
    FItemIndex := (FItemIndex + ADelta + FItems.Count) mod FItems.Count;
  EnsureItemVisible;
  Invalidate;
end;

procedure TNeoUIFrameCompletionPopup.AcceptSelection;
var
  LPosition: IOTAEditPosition;
  LSelected: string;
  LBuffer: IOTAEditBuffer;
begin
  if (FItemIndex < 0) or (FItemIndex >= FItems.Count) then
  begin
    CloseActive;
    Exit;
  end;

  LSelected := FItems[FItemIndex];
  LBuffer := CurrentEditBuffer;
  if (LBuffer = nil) or LSelected.IsEmpty then
  begin
    CloseActive;
    Exit;
  end;

  LPosition := LBuffer.EditPosition;
  if LPosition = nil then
  begin
    CloseActive;
    Exit;
  end;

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

  if not FPrefix.IsEmpty then
    LPosition.BackspaceDelete(Length(FPrefix));
  if LDeleteRightCount > 0 then
    LPosition.Delete(LDeleteRightCount);
  LPosition.InsertText(LSelected);
  CloseActive;
end;

procedure TNeoUIFrameCompletionPopup.WMLButtonDown(var Msg : TWMLButtonDown);
Var
   LIdx : Integer;
Begin
   If (Msg.XPos >= Width - 12) And (Msg.YPos >= Height - 12) Then
      Begin
      FResizing := True;
      FResizeDir := 3;
      FStartMouse := ClientToScreen(Point(Msg.XPos, Msg.YPos));
      FStartWidth := Width;
      FStartHeight := Height;
      SetCapture(Handle);
      Exit;
      End
   Else If Msg.XPos >= Width - 6 Then
      Begin
      FResizing := True;
      FResizeDir := 1;
      FStartMouse := ClientToScreen(Point(Msg.XPos, Msg.YPos));
      FStartWidth := Width;
      FStartHeight := Height;
      SetCapture(Handle);
      Exit;
      End
   Else If Msg.YPos >= Height - 6 Then
      Begin
      FResizing := True;
      FResizeDir := 2;
      FStartMouse := ClientToScreen(Point(Msg.XPos, Msg.YPos));
      FStartWidth := Width;
      FStartHeight := Height;
      SetCapture(Handle);
      Exit;
      End;

   Inherited;
   If FItems.Count = 0 Then
      Exit;
   LIdx := FTopIndex + ((Msg.YPos - 4) Div FItemHeight);
   If (LIdx >= 0) And (LIdx < FItems.Count) Then
      Begin
      FItemIndex := LIdx;
      Invalidate;
      End;
End;

procedure TNeoUIFrameCompletionPopup.WMLButtonDblClk(var Msg : TWMLButtonDblClk);
Begin
   Inherited;
   AcceptSelection;
End;

procedure TNeoUIFrameCompletionPopup.WMMouseMove(var Msg : TWMMouseMove);
Var
   LScreenMouse : TPoint;
   LDeltaX      : Integer;
   LDeltaY      : Integer;
   LNewWidth    : Integer;
   LNewHeight   : Integer;
Begin
   If FResizing Then
      Begin
      LScreenMouse := ClientToScreen(Point(Msg.XPos, Msg.YPos));
      LDeltaX := LScreenMouse.X - FStartMouse.X;
      LDeltaY := LScreenMouse.Y - FStartMouse.Y;

      LNewWidth := FStartWidth;
      LNewHeight := FStartHeight;

      If (FResizeDir = 1) Or (FResizeDir = 3) Then
         LNewWidth := Max(150, FStartWidth + LDeltaX);

      If (FResizeDir = 2) Or (FResizeDir = 3) Then
         LNewHeight := Max(100, FStartHeight + LDeltaY);

      If (Width <> LNewWidth) Or (Height <> LNewHeight) Then
         Begin
         SetBounds(Left, Top, LNewWidth, LNewHeight);
         FUserWidth := LNewWidth;
         FUserHeight := LNewHeight;
         Invalidate;
         End;
      End
   Else
      Begin
      If (Msg.XPos >= Width - 12) And (Msg.YPos >= Height - 12) Then
         Cursor := crSizeNWSE
      Else If Msg.XPos >= Width - 6 Then
         Cursor := crSizeWE
      Else If Msg.YPos >= Height - 6 Then
         Cursor := crSizeNS
      Else
         Cursor := crDefault;
      End;
   Inherited;
End;

procedure TNeoUIFrameCompletionPopup.WMLButtonUp(var Msg : TWMLButtonUp);
Begin
   If FResizing Then
      Begin
      FResizing := False;
      ReleaseCapture;
      End;
   Inherited;
End;

procedure TNeoUIFrameCompletionPopup.WMCancelMode(var Msg : TMessage);
Begin
   If FResizing Then
      Begin
      FResizing := False;
      ReleaseCapture;
      End;
   Inherited;
End;

procedure TNeoUIFrameCompletionPopup.HandleApplicationMessage(var Msg : TMsg; var Handled : Boolean);
Var
   LOldMethod : TMethod;
Begin
   If GNeoUIFrameExpertsUnloading Then
      Exit;
   LOldMethod := TMethod(FOldAppMessage);
   If LOldMethod.Code <> Nil Then
      FOldAppMessage(Msg, Handled);
   If Handled Or (Active <> Self) Then
      Exit;

   Case Msg.message Of
      WM_LBUTTONDOWN, WM_RBUTTONDOWN, WM_MBUTTONDOWN, WM_NCLBUTTONDOWN:
         Begin
         If Msg.hwnd <> Handle Then
            Begin
            CloseActive;
            // Do NOT set Handled := True so that the click is actually processed by the target window/editor!
            End;
         End;
      WM_KEYDOWN:
         Begin
         NeoUIUninstallLog('HandleApplicationMessage: WM_KEYDOWN Key=' + IntToStr(Msg.wParam));
         Case Msg.wParam Of
            VK_ESCAPE:
               Begin
               CloseActive;
               Handled := True;
               End;
            VK_RETURN:
               Begin
               AcceptSelection;
               Handled := True;
               End;
            VK_UP:
               Begin
               MoveSelection(-1);
               Handled := True;
               End;
            VK_DOWN:
               Begin
               MoveSelection(1);
               Handled := True;
               End;
            VK_PRIOR:
               Begin
               MoveSelection(-5);
               Handled := True;
               End;
            VK_NEXT:
               Begin
               MoveSelection(5);
               Handled := True;
               End;
            Else
               Begin
               If Not (Msg.wParam In [VK_SHIFT, VK_CONTROL, VK_MENU, VK_CAPITAL, VK_NUMLOCK, VK_SCROLL]) Then
                  Begin
                  NeoUIUninstallLog('HandleApplicationMessage: Posting WMSyncPrefix for Key: ' + IntToStr(Msg.wParam));
                  PostMessage(Handle, WM_USER + $4E49, 0, 0);
                  End;
               End;
            End;
         End;
      End;
End;

procedure TNeoUIFrameCompletionPopup.WMSyncPrefix(var Msg : TMessage);
Begin
   NeoUIUninstallLog('WMSyncPrefix: Message received, syncing prefix');
   SyncPrefixFromEditor;
End;

class function TNeoUIFrameCompletionPopup.ShowForBuffer(const AEditBuffer: IOTAEditBuffer): Boolean;
Var
   LPopup  : TNeoUIFrameCompletionPopup;
   LText   : String;
   LPrefix : String;
Begin
   Result := False;
   NeoUIUninstallLog('ShowForBuffer: Started');
   If AEditBuffer = Nil Then
      Begin
      NeoUIUninstallLog('ShowForBuffer: EditBuffer is Nil');
      Exit;
      End;

   If GNeoUIFrameExpertsUnloading Then
      Begin
      NeoUIUninstallLog('ShowForBuffer: Unloading, exiting');
      Exit;
      End;

   CloseActive;

   LText := NeoUIEditorGetTextBeforeCursorInBuffer(AEditBuffer);
   If Not NeoUITryParseFrameNameContext(LText, LPrefix) Then
      Begin
      NeoUIUninstallLog('ShowForBuffer: NeoUITryParseFrameNameContext failed');
      Exit;
      End;

   { Owner nil — o pacote libera o popup em CloseActive; evita conflito com Application ao descarregar o BPL }
   LPopup := TNeoUIFrameCompletionPopup.Create(Nil);
   Try
      LPopup.FPrefix := LPrefix;
      LPopup.BuildList;
      NeoUIUninstallLog('ShowForBuffer: FItems.Count = ' + IntToStr(LPopup.FItems.Count));
      If LPopup.FItems.Count = 0 Then
         Begin
         NeoUIUninstallLog('ShowForBuffer: FItems.Count is 0, exiting');
         Exit;
         End;

      LPopup.UpdatePopupSize;
      Active := LPopup;
      LPopup.HookMessages;
      LPopup.ActivateAtCaret;
      Result := True;
      NeoUIUninstallLog('ShowForBuffer: Popup successfully displayed');
   Finally
      If Not Result Then
         Begin
         NeoUIUninstallLog('ShowForBuffer: Result was False, freeing popup');
         LPopup.Free;
         If Active = LPopup Then
            Active := Nil;
         End;
      End;
End;

class procedure TNeoUIFrameCompletionPopup.CloseActive;
begin
  if Active = nil then
    Exit;
  try
    Active.UnhookMessages;
  finally
    Active.Free;
    Active := nil;
  end;
end;

function NeoUIShowFrameCompletion(const AEditBuffer: IOTAEditBuffer): Boolean;
begin
  Result := TNeoUIFrameCompletionPopup.ShowForBuffer(AEditBuffer);
end;

procedure NeoUICloseFrameCompletion;
begin
  TNeoUIFrameCompletionPopup.CloseActive;
end;

end.
