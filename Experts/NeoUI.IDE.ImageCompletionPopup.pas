unit NeoUI.IDE.ImageCompletionPopup;

{ Autocomplete de nomes de icone — THintWindow com lista desenhada (TListBox nao aparece no IDE) }

interface

uses
  ToolsAPI;

function NeoUIShowImageCompletion(const AEditBuffer: IOTAEditBuffer): Boolean;
procedure NeoUICloseImageCompletion;
procedure NeoUIShutdownImageExperts;
procedure NeoUIResetImageExpertsState;
function NeoUIImageExpertsUnloading: Boolean;
procedure RegisterImageCompletionNotifier;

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
  System.Skia,
  NeoUI.IDE.UninstallLog,
  NeoUI.IDE.ImageDSL,
  NeoUI.IDE.ProjectImages,
  System.NetEncoding,
  NeoUI.CoreImage;

const
  cPopupWidth = 410;
  cPopupMinItemHeight = 48;
  cPopupMaxVisibleItems = 12;

type
  TNeoUIImageCompletionNotifier = class(TNotifierObject, IOTAIDENotifier)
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

  TNeoUIImageCompletionPopup = class(TCustomForm)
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
    class var Active: TNeoUIImageCompletionPopup;
    class var FUserWidth: Integer;
    class var FUserHeight: Integer;
    class function ShowForBuffer(const AEditBuffer: IOTAEditBuffer): Boolean;
    class procedure CloseActive;
  end;

var
  GImageCompletionNotifier: TNeoUIImageCompletionNotifier;
  GImageCompletionNotifierIndex: Integer = -1;
  GNeoUIImageExpertsUnloading: Boolean = False;

procedure RegisterImageCompletionNotifier;
var
  LServices: IOTAServices;
begin
  if GImageCompletionNotifierIndex >= 0 then
    Exit;
  if BorlandIDEServices = nil then
    Exit;
  if not Supports(BorlandIDEServices, IOTAServices, LServices) then
    Exit;
  GImageCompletionNotifier := TNeoUIImageCompletionNotifier.Create;
  GImageCompletionNotifierIndex := LServices.AddNotifier(GImageCompletionNotifier);
end;

procedure UnregisterImageCompletionNotifier;
var
  LServices: IOTAServices;
  LNotifier: TNeoUIImageCompletionNotifier;
begin
  NeoUIUninstallEnter('UnregisterImageCompletionNotifier');
  try
    if GImageCompletionNotifierIndex < 0 then
      Exit;
    NeoUIUninstallEnter('UnregisterImageCompletionNotifier.RemoveNotifier');
    if Supports(BorlandIDEServices, IOTAServices, LServices) then
      LServices.RemoveNotifier(GImageCompletionNotifierIndex);
    NeoUIUninstallLeave('UnregisterImageCompletionNotifier.RemoveNotifier');
    GImageCompletionNotifierIndex := -1;
    NeoUIUninstallEnter('UnregisterImageCompletionNotifier.Free');
    LNotifier := GImageCompletionNotifier;
    GImageCompletionNotifier := nil;
    if LNotifier <> nil then
      LNotifier.Free;
    NeoUIUninstallLeave('UnregisterImageCompletionNotifier.Free');
  finally
    NeoUIUninstallLeave('UnregisterImageCompletionNotifier');
  end;
end;

function NeoUIImageExpertsUnloading: Boolean;
begin
  Result := GNeoUIImageExpertsUnloading;
end;

procedure NeoUIResetImageExpertsState;
begin
  GNeoUIImageExpertsUnloading := False;
end;

procedure NeoUIShutdownImageExperts;
begin
  NeoUIUninstallEnter('NeoUIShutdownImageExperts');
  try
    if GNeoUIImageExpertsUnloading then
      Exit;
    GNeoUIImageExpertsUnloading := True;
    NeoUICloseImageCompletion;
    UnregisterImageCompletionNotifier;
  finally
    NeoUIUninstallLeave('NeoUIShutdownImageExperts');
  end;
end;

{ TNeoUIImageCompletionNotifier }

procedure TNeoUIImageCompletionNotifier.AfterSave;
begin
end;

procedure TNeoUIImageCompletionNotifier.BeforeSave;
begin
end;

procedure TNeoUIImageCompletionNotifier.Destroyed;
begin
end;

procedure TNeoUIImageCompletionNotifier.Modified;
begin
  NeoUIIDEResetProjectAppImagesSync;
end;

procedure TNeoUIImageCompletionNotifier.FileNotification(NotifyCode: TOTAFileNotification;
  const FileName: string; var Cancel: Boolean);
begin
  case NotifyCode of
    ofnFileOpened:
      if SameText(ExtractFileExt(FileName), '.fmx') then
        NeoUIIDEResetProjectAppImagesSync;
    ofnFileClosing:
      begin
        if SameText(ExtractFileExt(FileName), '.fmx') then
          NeoUIIDEResetProjectAppImagesSync;
        NeoUICloseImageCompletion;
      end;
    ofnActiveProjectChanged:
      NeoUIIDEResetProjectAppImagesSync;
    ofnBeginProjectGroupClose:
      begin
        NeoUIIDEResetProjectAppImagesSync;
        NeoUICloseImageCompletion;
      end;
    ofnPackageUninstalled:
      begin
        NeoUIUninstallLog('IDE FileNotification ofnPackageUninstalled: ' + FileName);
        NeoUICloseImageCompletion;
      end;
    ofnPackageInstalled:
      NeoUIUninstallLog('IDE FileNotification ofnPackageInstalled: ' + FileName);
  end;
end;

procedure TNeoUIImageCompletionNotifier.BeforeCompile(const Project: IOTAProject; var Cancel: Boolean);
begin
  NeoUIIDEResetProjectAppImagesSync;
  NeoUIIDESyncProjectAppImages;
end;

procedure TNeoUIImageCompletionNotifier.AfterCompile(Succeeded: Boolean);
begin
end;

{ TNeoUIImageCompletionPopup }

constructor TNeoUIImageCompletionPopup.Create(AOwner : TComponent);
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

procedure TNeoUIImageCompletionPopup.UpdateItemMetrics;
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

destructor TNeoUIImageCompletionPopup.Destroy;
begin
  FItems.Free;
  inherited;
end;

procedure TNeoUIImageCompletionPopup.CreateParams(var Params : TCreateParams);
Begin
   Inherited CreateParams(Params);
   Params.Style := WS_POPUP;
   Params.ExStyle := Params.ExStyle Or WS_EX_TOPMOST Or WS_EX_TOOLWINDOW;
End;

procedure TNeoUIImageCompletionPopup.WMMouseActivate(var Msg : TWMMouseActivate);
Begin
   Msg.Result := MA_NOACTIVATE;
End;

function TNeoUIImageCompletionPopup.CurrentEditBuffer: IOTAEditBuffer;
var
  LEditorServices: IOTAEditorServices;
begin
  Result := nil;
  if BorlandIDEServices = nil then
    Exit;
  if Supports(BorlandIDEServices, IOTAEditorServices, LEditorServices) then
    Result := LEditorServices.TopBuffer;
end;

procedure TNeoUIImageCompletionPopup.UpdatePopupSize;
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

function TNeoUIImageCompletionPopup.MaxVisibleItems : Integer;
Begin
   Result := Height Div FItemHeight;
   If Result < 1 Then
      Result := 1;
End;

procedure DrawImagePreview(const AVclCanvas : TCanvas; const AX, AY : Integer; const AImageName : string; const ABgColor, AFgColor : TColor);
Var
   LBase64  : String;
   LItem    : TNeoImageItem;
   LBytes   : TBytes;
   LStream  : TBytesStream;
   LSkImage : ISkImage;
   LInfo    : TSkImageInfo;
   LSurface : ISkSurface;
   LCanvas  : ISkCanvas;
   LPaint   : ISkPaint;
   LPixels  : TArray<Byte>;
   LWidth   : Integer;
   LHeight  : Integer;
   LScaleX  : Single;
   LScaleY  : Single;
   LScale   : Single;
   LTransX  : Single;
   LTransY  : Single;
   LColor   : Longint;
   LSkBg    : TAlphaColor;
   LInfoBmp : TBitmapInfo;
Begin
   LItem := NeoUIGetProjectImagesCache.FindImage(AImageName);
   If LItem = Nil Then Exit;
   LBase64 := LItem.PropBase64;
   If LBase64.IsEmpty Then Exit;

   LWidth  := 40;
   LHeight := 40;
   SetLength(LPixels, LWidth * LHeight * 4);

   LInfo.Width     := LWidth;
   LInfo.Height    := LHeight;
   LInfo.ColorType := TSkColorType.BGRA8888;
   LInfo.AlphaType := TSkAlphaType.Premul;

   LSurface := TSkSurface.MakeRasterDirect(LInfo, @LPixels[0], LWidth * 4);
   If LSurface = Nil Then
      Exit;

   LCanvas := LSurface.Canvas;

   LColor := ColorToRGB(ABgColor);
   LSkBg  := ($FF000000) or (Cardinal(GetRValue(LColor)) shl 16) or (Cardinal(GetGValue(LColor)) shl 8) or Cardinal(GetBValue(LColor));

   LCanvas.Clear(LSkBg);

   Try
      LBytes := System.NetEncoding.TNetEncoding.Base64.DecodeStringToBytes(LBase64);
      If Length(LBytes) > 0 Then
         Begin
         LStream := TBytesStream.Create(LBytes);
         Try
            LSkImage := TSkImage.MakeFromEncodedStream(LStream);
            If LSkImage <> Nil Then
               Begin
               LScaleX := 36.0 / LSkImage.Width;
               LScaleY := 36.0 / LSkImage.Height;
               If LScaleX < LScaleY Then
                  LScale := LScaleX
               Else
                  LScale := LScaleY;

               LTransX := 2.0 + (36.0 - LSkImage.Width * LScale) / 2.0;
               LTransY := 2.0 + (36.0 - LSkImage.Height * LScale) / 2.0;

               LCanvas.Save;
               LCanvas.Translate(LTransX, LTransY);
               LCanvas.Scale(LScale, LScale);
               
               LPaint := TSkPaint.Create;
               LPaint.AntiAlias := True;
               LCanvas.DrawImage(LSkImage, 0, 0, LPaint);
               LCanvas.Restore;
               End;
         Finally
            LStream.Free;
            End;
         End;
   Except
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

procedure TNeoUIImageCompletionPopup.Paint;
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
      Canvas.TextOut(8, 6, '(no images)');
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
         DrawImagePreview(Canvas, 8, LRowTop + (FItemHeight - 40) Div 2, FItems[LIdx], LBgCol, LFgCol);
         
         // Draw text shifted right
         Canvas.Brush.Style := bsClear;
         Canvas.TextOut(56, LTextY, FItems[LIdx]);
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

procedure TNeoUIImageCompletionPopup.WMSize(var Msg : TWMSize);
Begin
   Inherited;
   If (Width <> cPopupWidth) Or (FUserWidth > 0) Then
      Begin
      FUserWidth := Width;
      FUserHeight := Height;
      End;
End;

procedure TNeoUIImageCompletionPopup.EnsureItemVisible;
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

procedure TNeoUIImageCompletionPopup.ActivateAtCaret;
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

procedure TNeoUIImageCompletionPopup.HookMessages;
begin
  if (Application = nil) or FMessageHooked then
    Exit;
  FOldAppMessage := Application.OnMessage;
  Application.OnMessage := HandleApplicationMessage;
  FMessageHooked := True;
end;

procedure TNeoUIImageCompletionPopup.UnhookMessages;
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
    LOurs.Code := @TNeoUIImageCompletionPopup.HandleApplicationMessage;
    if (LCurrent.Code = LOurs.Code) and (LCurrent.Data = LOurs.Data) then
      Application.OnMessage := FOldAppMessage;
  end;
  FMessageHooked := False;
  FOldAppMessage := nil;
end;

procedure TNeoUIImageCompletionPopup.SyncPrefixFromEditor;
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
   If Not NeoUITryParseImageNameContext(LText, FPrefix) Then
      Begin
      NeoUIUninstallLog('SyncPrefixFromEditor: NeoUITryParseImageNameContext failed, closing active');
      CloseActive;
      Exit;
      End;
   NeoUIUninstallLog('SyncPrefixFromEditor: Successfully parsed prefix = "' + FPrefix + '"');
   BuildList;
   UpdatePopupSize;
   Invalidate;
End;

procedure TNeoUIImageCompletionPopup.BuildList;
Var
   LCache    : TNeoUIImageNameCache;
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
      LCache := TNeoUIImageNameCache.Create;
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

procedure TNeoUIImageCompletionPopup.MoveSelection(ADelta: Integer);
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

procedure TNeoUIImageCompletionPopup.AcceptSelection;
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

procedure TNeoUIImageCompletionPopup.WMLButtonDown(var Msg : TWMLButtonDown);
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

procedure TNeoUIImageCompletionPopup.WMLButtonDblClk(var Msg : TWMLButtonDblClk);
Begin
   Inherited;
   AcceptSelection;
End;

procedure TNeoUIImageCompletionPopup.WMMouseMove(var Msg : TWMMouseMove);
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

procedure TNeoUIImageCompletionPopup.WMLButtonUp(var Msg : TWMLButtonUp);
Begin
   If FResizing Then
      Begin
      FResizing := False;
      ReleaseCapture;
      End;
   Inherited;
End;

procedure TNeoUIImageCompletionPopup.WMCancelMode(var Msg : TMessage);
Begin
   If FResizing Then
      Begin
      FResizing := False;
      ReleaseCapture;
      End;
   Inherited;
End;

procedure TNeoUIImageCompletionPopup.HandleApplicationMessage(var Msg : TMsg; var Handled : Boolean);
Var
   LOldMethod : TMethod;
Begin
   If GNeoUIImageExpertsUnloading Then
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

procedure TNeoUIImageCompletionPopup.WMSyncPrefix(var Msg : TMessage);
Begin
   NeoUIUninstallLog('WMSyncPrefix: Message received, syncing prefix');
   SyncPrefixFromEditor;
End;

class function TNeoUIImageCompletionPopup.ShowForBuffer(const AEditBuffer: IOTAEditBuffer): Boolean;
Var
   LPopup  : TNeoUIImageCompletionPopup;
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

   If GNeoUIImageExpertsUnloading Then
      Begin
      NeoUIUninstallLog('ShowForBuffer: Unloading, exiting');
      Exit;
      End;

   CloseActive;

   LText := NeoUIEditorGetTextBeforeCursorInBuffer(AEditBuffer);
   If Not NeoUITryParseImageNameContext(LText, LPrefix) Then
      Begin
      NeoUIUninstallLog('ShowForBuffer: NeoUITryParseImageNameContext failed');
      Exit;
      End;

   { Owner nil — o pacote libera o popup em CloseActive; evita conflito com Application ao descarregar o BPL }
   LPopup := TNeoUIImageCompletionPopup.Create(Nil);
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

class procedure TNeoUIImageCompletionPopup.CloseActive;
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

function NeoUIShowImageCompletion(const AEditBuffer: IOTAEditBuffer): Boolean;
begin
  Result := TNeoUIImageCompletionPopup.ShowForBuffer(AEditBuffer);
end;

procedure NeoUICloseImageCompletion;
begin
  TNeoUIImageCompletionPopup.CloseActive;
end;

end.
