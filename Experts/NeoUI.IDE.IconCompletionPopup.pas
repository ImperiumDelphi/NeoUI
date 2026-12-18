unit NeoUI.IDE.IconCompletionPopup;

{ Autocomplete de nomes de icone — THintWindow com lista desenhada (TListBox nao aparece no IDE) }

interface

uses
  ToolsAPI,
  Vcl.Graphics;

procedure DrawIconPreview(const AVclCanvas: TCanvas; const AX, AY: Integer; const AIconName: string; const ABgColor, AFgColor: TColor; const ASize: Integer = 24);
function NeoUIShowIconCompletion(const AEditBuffer: IOTAEditBuffer): Boolean;
procedure NeoUICloseIconCompletion;
procedure NeoUIShutdownIconExperts;
procedure NeoUIResetIconExpertsState;
function NeoUIIconExpertsUnloading: Boolean;
procedure RegisterIconCompletionNotifier;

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
  Vcl.Controls,
  System.Skia,
  NeoUI.IDE.UninstallLog,
  NeoUI.IDE.IconDSL,
  NeoUI.IDE.ProjectIcons,
  NeoUI.CoreIcon;

const
  cPopupWidth = 410;
  cPopupMinItemHeight = 32;
  cPopupMaxVisibleItems = 16;

type
  TNeoUIIconCompletionNotifier = class(TNotifierObject, IOTAIDENotifier)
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

  TNeoUIIconCompletionPopup = class(TCustomForm)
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
    class var Active: TNeoUIIconCompletionPopup;
    class var FUserWidth: Integer;
    class var FUserHeight: Integer;
    class function ShowForBuffer(const AEditBuffer: IOTAEditBuffer): Boolean;
    class procedure CloseActive;
  end;

var
  GIconCompletionNotifier: TNeoUIIconCompletionNotifier;
  GIconCompletionNotifierIndex: Integer = -1;
  GNeoUIIconExpertsUnloading: Boolean = False;

procedure RegisterIconCompletionNotifier;
var
  LServices: IOTAServices;
begin
  if GIconCompletionNotifierIndex >= 0 then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if not Supports(BorlandIDEServices, IOTAServices, LServices) then
    Exit;
  GIconCompletionNotifier := TNeoUIIconCompletionNotifier.Create;
  GIconCompletionNotifierIndex := LServices.AddNotifier(GIconCompletionNotifier);
end;

procedure UnregisterIconCompletionNotifier;
var
  LServices: IOTAServices;
  LNotifier: TNeoUIIconCompletionNotifier;
begin
  NeoUIUninstallEnter('UnregisterIconCompletionNotifier');
  try
    if GIconCompletionNotifierIndex < 0 then
      Exit;
    NeoUIUninstallEnter('UnregisterIconCompletionNotifier.RemoveNotifier');
    if Supports(BorlandIDEServices, IOTAServices, LServices) then
      LServices.RemoveNotifier(GIconCompletionNotifierIndex);
    NeoUIUninstallLeave('UnregisterIconCompletionNotifier.RemoveNotifier');
    GIconCompletionNotifierIndex := -1;
    NeoUIUninstallEnter('UnregisterIconCompletionNotifier.Free');
    LNotifier := GIconCompletionNotifier;
    GIconCompletionNotifier := nil;
    if LNotifier <> nil then
      LNotifier.Free;
    NeoUIUninstallLeave('UnregisterIconCompletionNotifier.Free');
  finally
    NeoUIUninstallLeave('UnregisterIconCompletionNotifier');
  end;
end;

function NeoUIIconExpertsUnloading: Boolean;
begin
  Result := GNeoUIIconExpertsUnloading;
end;

procedure NeoUIResetIconExpertsState;
begin
  GNeoUIIconExpertsUnloading := False;
end;

procedure NeoUIShutdownIconExperts;
begin
  NeoUIUninstallEnter('NeoUIShutdownIconExperts');
  try
    if GNeoUIIconExpertsUnloading then
      Exit;
    GNeoUIIconExpertsUnloading := True;
    NeoUICloseIconCompletion;
    UnregisterIconCompletionNotifier;
  finally
    NeoUIUninstallLeave('NeoUIShutdownIconExperts');
  end;
end;

{ TNeoUIIconCompletionNotifier }

procedure TNeoUIIconCompletionNotifier.AfterSave;
begin
end;

procedure TNeoUIIconCompletionNotifier.BeforeSave;
begin
end;

procedure TNeoUIIconCompletionNotifier.Destroyed;
begin
end;

procedure TNeoUIIconCompletionNotifier.Modified;
begin
  NeoUIIDEResetProjectAppIconsSync;
end;

procedure TNeoUIIconCompletionNotifier.FileNotification(NotifyCode: TOTAFileNotification;
  const FileName: string; var Cancel: Boolean);
begin
  case NotifyCode of
    ofnFileOpened:
      if SameText(ExtractFileExt(FileName), '.fmx') then
        NeoUIIDEResetProjectAppIconsSync;
    ofnFileClosing:
      begin
        if SameText(ExtractFileExt(FileName), '.fmx') then
          NeoUIIDEResetProjectAppIconsSync;
        NeoUICloseIconCompletion;
      end;
    ofnActiveProjectChanged:
      NeoUIIDEResetProjectAppIconsSync;
    ofnBeginProjectGroupClose:
      begin
        NeoUIIDEResetProjectAppIconsSync;
        NeoUICloseIconCompletion;
      end;
    ofnPackageUninstalled:
      begin
        NeoUIUninstallLog('IDE FileNotification ofnPackageUninstalled: ' + FileName);
        NeoUICloseIconCompletion;
      end;
    ofnPackageInstalled:
      NeoUIUninstallLog('IDE FileNotification ofnPackageInstalled: ' + FileName);
  end;
end;

procedure TNeoUIIconCompletionNotifier.BeforeCompile(const Project: IOTAProject; var Cancel: Boolean);
begin
  NeoUIIDEResetProjectAppIconsSync;
  NeoUIIDESyncProjectAppIcons;
end;

procedure TNeoUIIconCompletionNotifier.AfterCompile(Succeeded: Boolean);
begin
end;

{ TNeoUIIconCompletionPopup }

constructor TNeoUIIconCompletionPopup.Create(AOwner : TComponent);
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

procedure TNeoUIIconCompletionPopup.UpdateItemMetrics;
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

destructor TNeoUIIconCompletionPopup.Destroy;
begin
  FItems.Free;
  inherited;
end;

procedure TNeoUIIconCompletionPopup.CreateParams(var Params : TCreateParams);
Begin
   Inherited CreateParams(Params);
   Params.Style := WS_POPUP;
   Params.ExStyle := Params.ExStyle Or WS_EX_TOPMOST Or WS_EX_TOOLWINDOW;
End;

procedure TNeoUIIconCompletionPopup.WMMouseActivate(var Msg : TWMMouseActivate);
Begin
   Msg.Result := MA_NOACTIVATE;
End;

function TNeoUIIconCompletionPopup.CurrentEditBuffer: IOTAEditBuffer;
var
  LEditorServices: IOTAEditorServices;
begin
  Result := nil;
  if BorlandIDEServices = nil then
    Exit;
  if Supports(BorlandIDEServices, IOTAEditorServices, LEditorServices) then
    Result := LEditorServices.TopBuffer;
end;

procedure TNeoUIIconCompletionPopup.UpdatePopupSize;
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

function TNeoUIIconCompletionPopup.MaxVisibleItems : Integer;
Begin
   Result := Height Div FItemHeight;
   If Result < 1 Then
      Result := 1;
End;

procedure DrawIconPreview(const AVclCanvas : TCanvas; const AX, AY : Integer; const AIconName : string; const ABgColor, AFgColor : TColor; const ASize : Integer);
Var
   LSvgPath : String;
   LInfo    : TSkImageInfo;
   LSurface : ISkSurface;
   LCanvas  : ISkCanvas;
   LPath    : ISkPath;
   LPaint   : ISkPaint;
   LPixels  : TArray<Byte>;
   LWidth   : Integer;
   LHeight  : Integer;
   LBounds  : TRectF;
   LFit     : Single;
   LScaleX  : Single;
   LScaleY  : Single;
   LScale   : Single;
   LTransX  : Single;
   LTransY  : Single;
   LColor   : Longint;
   LSkBg    : TAlphaColor;
   LSkFg    : TAlphaColor;
   LInfoBmp : TBitmapInfo;
Begin
   LSvgPath := NeoIcons.GetInternalIcon(AIconName);
   If LSvgPath.IsEmpty Then
      Exit;

    LWidth  := ASize;
    LHeight := ASize;
    SetLength(LPixels, LWidth * LHeight * 4);

    LInfo.Width     := LWidth;
    LInfo.Height    := LHeight;
    LInfo.ColorType := TSkColorType.BGRA8888;
    LInfo.AlphaType := TSkAlphaType.Premul;

    LSurface := TSkSurface.MakeRasterDirect(LInfo, @LPixels[0], LWidth * 4);
    If LSurface = Nil Then
       Exit;

    LCanvas := LSurface.Canvas;

    // Convert TColor to TAlphaColor safely without Range Check Errors
    LColor := ColorToRGB(ABgColor);
    LSkBg  := ($FF000000) or (Cardinal(GetRValue(LColor)) shl 16) or (Cardinal(GetGValue(LColor)) shl 8) or Cardinal(GetBValue(LColor));
    LColor := ColorToRGB(AFgColor);
    LSkFg  := ($FF000000) or (Cardinal(GetRValue(LColor)) shl 16) or (Cardinal(GetGValue(LColor)) shl 8) or Cardinal(GetBValue(LColor));

    LCanvas.Clear(LSkBg);

    Try
       LPath := TSkPath.Create(LSvgPath);
       LBounds := LPath.Bounds;
       If Not LBounds.IsEmpty Then
          Begin
          // 2 px de margem; o traço ocupa o restante do bitmap
          LFit    := ASize - 4;
          LScaleX := LFit / LBounds.Width;
          LScaleY := LFit / LBounds.Height;
          If LScaleX < LScaleY Then
             LScale := LScaleX
          Else
             LScale := LScaleY;

          LTransX := 2.0 - LBounds.Left * LScale + (LFit - LBounds.Width * LScale) / 2.0;
          LTransY := 2.0 - LBounds.Top * LScale + (LFit - LBounds.Height * LScale) / 2.0;

          LCanvas.Save;
          LCanvas.Translate(LTransX, LTransY);
          LCanvas.Scale(LScale, LScale);

          LPaint := TSkPaint.Create;
          LPaint.Color := LSkFg;
          LPaint.AntiAlias := True;
          
          LCanvas.DrawPath(LPath, LPaint);
          LCanvas.Restore;
          End;
    Except
       // Catch any Skia parse exception to prevent IDE crash
    End;

   FillChar(LInfoBmp, SizeOf(LInfoBmp), 0);
   LInfoBmp.bmiHeader.biSize        := SizeOf(TBitmapInfoHeader);
   LInfoBmp.bmiHeader.biWidth       := LWidth;
   LInfoBmp.bmiHeader.biHeight      := -LHeight; // Top-down
   LInfoBmp.bmiHeader.biPlanes      := 1;
   LInfoBmp.bmiHeader.biBitCount    := 32;
   LInfoBmp.bmiHeader.biCompression := BI_RGB;

   SetDIBitsToDevice(
      AVclCanvas.Handle,
      AX, AY, LWidth, LHeight,
      0, 0, 0, LHeight,
      @LPixels[0], LInfoBmp, DIB_RGB_COLORS);
End;

procedure TNeoUIIconCompletionPopup.Paint;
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
      Canvas.TextOut(8, 6, '(no icons)');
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
            
         // Draw icon preview shifted right
         DrawIconPreview(Canvas, 8, LRowTop + (FItemHeight - 24) Div 2, FItems[LIdx], LBgCol, LFgCol);
         
         // Draw text shifted right
         Canvas.Brush.Style := bsClear;
         Canvas.TextOut(38, LTextY, FItems[LIdx]);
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

procedure TNeoUIIconCompletionPopup.WMSize(var Msg : TWMSize);
Begin
   Inherited;
   If (Width <> cPopupWidth) Or (FUserWidth > 0) Then
      Begin
      FUserWidth := Width;
      FUserHeight := Height;
      End;
End;

procedure TNeoUIIconCompletionPopup.EnsureItemVisible;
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

procedure TNeoUIIconCompletionPopup.ActivateAtCaret;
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

procedure TNeoUIIconCompletionPopup.HookMessages;
begin
  if (Application = nil) or FMessageHooked then
    Exit;
  FOldAppMessage := Application.OnMessage;
  Application.OnMessage := HandleApplicationMessage;
  FMessageHooked := True;
end;

procedure TNeoUIIconCompletionPopup.UnhookMessages;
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
    LOurs.Code := @TNeoUIIconCompletionPopup.HandleApplicationMessage;
    if (LCurrent.Code = LOurs.Code) and (LCurrent.Data = LOurs.Data) then
      Application.OnMessage := FOldAppMessage;
  end;
  FMessageHooked := False;
  FOldAppMessage := nil;
end;

procedure TNeoUIIconCompletionPopup.SyncPrefixFromEditor;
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
   If Not NeoUITryParseIconNameContext(LText, FPrefix) Then
      Begin
      NeoUIUninstallLog('SyncPrefixFromEditor: NeoUITryParseIconNameContext failed, closing active');
      CloseActive;
      Exit;
      End;
   NeoUIUninstallLog('SyncPrefixFromEditor: Successfully parsed prefix = "' + FPrefix + '"');
   BuildList;
   UpdatePopupSize;
   Invalidate;
End;

procedure TNeoUIIconCompletionPopup.BuildList;
Var
   LCache    : TNeoUIIconNameCache;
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
      LCache := TNeoUIIconNameCache.Create;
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

procedure TNeoUIIconCompletionPopup.MoveSelection(ADelta: Integer);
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

procedure TNeoUIIconCompletionPopup.AcceptSelection;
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

procedure TNeoUIIconCompletionPopup.WMLButtonDown(var Msg : TWMLButtonDown);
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

procedure TNeoUIIconCompletionPopup.WMLButtonDblClk(var Msg : TWMLButtonDblClk);
Begin
   Inherited;
   AcceptSelection;
End;

procedure TNeoUIIconCompletionPopup.WMMouseMove(var Msg : TWMMouseMove);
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

procedure TNeoUIIconCompletionPopup.WMLButtonUp(var Msg : TWMLButtonUp);
Begin
   If FResizing Then
      Begin
      FResizing := False;
      ReleaseCapture;
      End;
   Inherited;
End;

procedure TNeoUIIconCompletionPopup.WMCancelMode(var Msg : TMessage);
Begin
   If FResizing Then
      Begin
      FResizing := False;
      ReleaseCapture;
      End;
   Inherited;
End;

procedure TNeoUIIconCompletionPopup.HandleApplicationMessage(var Msg : TMsg; var Handled : Boolean);
Var
   LOldMethod : TMethod;
Begin
   If GNeoUIIconExpertsUnloading Then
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

procedure TNeoUIIconCompletionPopup.WMSyncPrefix(var Msg : TMessage);
Begin
   NeoUIUninstallLog('WMSyncPrefix: Message received, syncing prefix');
   SyncPrefixFromEditor;
End;

class function TNeoUIIconCompletionPopup.ShowForBuffer(const AEditBuffer: IOTAEditBuffer): Boolean;
Var
   LPopup  : TNeoUIIconCompletionPopup;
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

   If GNeoUIIconExpertsUnloading Then
      Begin
      NeoUIUninstallLog('ShowForBuffer: Unloading, exiting');
      Exit;
      End;

   CloseActive;

   LText := NeoUIEditorGetTextBeforeCursorInBuffer(AEditBuffer);
   If Not NeoUITryParseIconNameContext(LText, LPrefix) Then
      Begin
      NeoUIUninstallLog('ShowForBuffer: NeoUITryParseIconNameContext failed');
      Exit;
      End;

   { Owner nil — o pacote libera o popup em CloseActive; evita conflito com Application ao descarregar o BPL }
   LPopup := TNeoUIIconCompletionPopup.Create(Nil);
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

class procedure TNeoUIIconCompletionPopup.CloseActive;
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

function NeoUIShowIconCompletion(const AEditBuffer: IOTAEditBuffer): Boolean;
begin
  Result := TNeoUIIconCompletionPopup.ShowForBuffer(AEditBuffer);
end;

procedure NeoUICloseIconCompletion;
begin
  TNeoUIIconCompletionPopup.CloseActive;
end;

end.
