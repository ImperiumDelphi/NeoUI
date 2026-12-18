unit NeoUI.MediaPlayer.Windows;

interface

{$IFDEF MSWINDOWS}

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Math,
   System.IOUtils,
   System.Skia,
   Winapi.Windows,
   Winapi.Messages,
   Winapi.MMSystem,
   FMX.Forms,
   FMX.Platform.Win,
   NeoUI.MediaPlayer.Provider,
   NeoUI.MediaPaths,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.Interfaces;

type
   TNeoWindowsMediaPlayerProvider = class(TNeoMediaPlayerProvider, INeoNativeZOrderControl)
   private
      FAlias         : String;
      FVideoHwnd     : HWND;
      FClipHwnd      : HWND;
      FNotifyWnd     : HWND;
      FLastClip      : TRectF;
      FLastContent   : TRectF;
      FLastRotDeg    : Integer;
      FLastClipPx    : TRect;
      FLastVidPx     : TRect;
      FLastRadiusPx  : Integer;
      FPlaying       : Boolean;
      FNativeShown   : Boolean;
      procedure NotifyWndProc(var Message : TMessage);
      procedure SendMCI(const aCommand : String; out aError : String);
      procedure SendMCIOrRaise(const aCommand : String);
      procedure SendMCISoft(const aCommand : String);
      procedure CloseMCI;
      procedure EnsureHost;
      procedure EnsureNotifyWnd;
      procedure EnsureParentClipChildren(const aParent : HWND);
      procedure UpdateHostBounds(const aClipRect, aContentRect : TRectF; const aScale : Single;
         const aContentRotationDeg : Integer);
      function  MCISource : String;
      procedure ApplyTimeFormatMs;
      procedure HandleMCINotify;
      procedure PlayInternal(const aFromStart : Boolean);
      procedure ResolveVideoSize;
      function  QueryMCISourceSize(out aW, aH : Integer) : Boolean;
      function  QueryAviFileSize(const aPath : String; out aW, aH : Integer) : Boolean;
      function  QueryThumbSize(const aPath : String; out aW, aH : Integer) : Boolean;
      procedure ApplyNativeShown(const aVisible : Boolean);
      procedure ApplyHostRoundRegion(const aWidthPx, aHeightPx, aRadiusPx : Integer);
      function  HostCornerRadiusPx(const aScale : Single) : Integer;
   public
      destructor Destroy; override;
      procedure SetSource(const aSource : TNeoMediaSource); override;
      procedure Play; override;
      procedure Pause; override;
      procedure Stop; override;
      procedure Seek(const aPositionMs : Int64); override;
      function  GetDuration : Int64; override;
      function  GetPosition : Int64; override;
      procedure SetVolume(const aValue : Single); override;
      procedure SetPlaybackSpeed(const aRate : Single); override;
      procedure Setup(const aControl : TNeoCoreControl); override;
      procedure UpdateBounds(const aRect : TRectF; const aScale : Single); override;
      procedure UpdateContentBounds(const aClipRect, aContentRect : TRectF; const aScale : Single;
         const aContentRotationDeg : Integer); override;
      procedure SetNativeVisible(const aVisible : Boolean); override;
      procedure RefreshPlaybackClock; override;
      procedure BringNativeToFront;
      procedure SendNativeToBack;
   end;

{$ENDIF}

implementation

{$IFDEF MSWINDOWS}

const
   cNeoVideoWndClass = 'NeoUI.MediaPlayer.VideoHost';

var
   GVideoClassRegistered : Boolean = False;

function NeoVideoWndProc(aWnd : HWND; aMsg : UINT; aWParam : WPARAM; aLParam : LPARAM) : LRESULT; stdcall;
var
   LDC : HDC;
   LRect : TRect;
   LBrush : HBRUSH;
begin
If aMsg = WM_ERASEBKGND Then
   begin
   { Vídeo (filho): não apaga — evita flicker do MCI.
     Clip (pai): USERDATA=1 → pinta letterbox sólido (remove “lixo” ao encolher). }
   If GetWindowLongPtr(aWnd, GWLP_USERDATA) = 1 Then
      begin
      LDC := HDC(aWParam);
      GetClientRect(aWnd, LRect);
      LBrush := CreateSolidBrush(RGB($F0, $FF, $FF)); { ~ ShowMedia stage }
      FillRect(LDC, LRect, LBrush);
      DeleteObject(LBrush);
      end;
   Exit(1);
   end;
Result := DefWindowProc(aWnd, aMsg, aWParam, aLParam);
end;

procedure EnsureVideoWndClass;
var
   LWC : TWndClass;
begin
If GVideoClassRegistered Then Exit;
FillChar(LWC, SizeOf(LWC), 0);
LWC.lpfnWndProc   := @NeoVideoWndProc;
LWC.hInstance     := HInstance;
LWC.lpszClassName := cNeoVideoWndClass;
LWC.hCursor       := LoadCursor(0, IDC_ARROW);
LWC.hbrBackground := 0;
If RegisterClass(LWC) = 0 Then
   begin
   If GetLastError <> ERROR_CLASS_ALREADY_EXISTS Then
      Exit;
   end;
GVideoClassRegistered := True;
end;

{ TNeoWindowsMediaPlayerProvider }

destructor TNeoWindowsMediaPlayerProvider.Destroy;
begin
CloseMCI;
If FNotifyWnd <> 0 Then
   begin
   DeallocateHWnd(FNotifyWnd);
   FNotifyWnd := 0;
   end;
If FVideoHwnd <> 0 Then
   begin
   DestroyWindow(FVideoHwnd);
   FVideoHwnd := 0;
   end;
If FClipHwnd <> 0 Then
   begin
   DestroyWindow(FClipHwnd);
   FClipHwnd := 0;
   end;
inherited Destroy;
end;

procedure TNeoWindowsMediaPlayerProvider.EnsureNotifyWnd;
begin
If FNotifyWnd <> 0 Then Exit;
FNotifyWnd := AllocateHWnd(NotifyWndProc);
end;

procedure TNeoWindowsMediaPlayerProvider.NotifyWndProc(var Message : TMessage);
begin
If Message.Msg = MM_MCINOTIFY Then
   begin
   If LOWORD(Message.WParam) = MCI_NOTIFY_SUCCESSFUL Then
      HandleMCINotify;
   Message.Result := 0;
   end
Else
   Message.Result := DefWindowProc(FNotifyWnd, Message.Msg, Message.WParam, Message.LParam);
end;

procedure TNeoWindowsMediaPlayerProvider.HandleMCINotify;
begin
If not FPlaying Then Exit;
If FLoop Then
   begin
   PlayInternal(True);
   end
Else
   begin
   FPlaying := False;
   NotifyEnded;
   end;
end;

procedure TNeoWindowsMediaPlayerProvider.SendMCI(const aCommand : String; out aError : String);
var
   LBuf  : array[0..255] of Char;
   LCode : MMRESULT;
begin
aError := '';
LCode := mciSendString(PChar(aCommand), nil, 0, 0);
If LCode <> 0 Then
   begin
   mciGetErrorString(LCode, LBuf, Length(LBuf));
   aError := StrPas(LBuf);
   end;
end;

procedure TNeoWindowsMediaPlayerProvider.SendMCIOrRaise(const aCommand : String);
var
   LErr : String;
begin
SendMCI(aCommand, LErr);
If LErr <> '' Then
   NotifyError('MCI: ' + LErr);
end;

procedure TNeoWindowsMediaPlayerProvider.SendMCISoft(const aCommand : String);
var
   LErr : String;
begin
SendMCI(aCommand, LErr);
{ Volume / extras: soft-fail — não derruba o play. }
end;

procedure TNeoWindowsMediaPlayerProvider.CloseMCI;
begin
If FAlias <> '' Then
   begin
   mciSendString(PChar('stop ' + FAlias), nil, 0, 0);
   mciSendString(PChar('close ' + FAlias), nil, 0, 0);
   FAlias := '';
   end;
FPlaying := False;
end;

function TNeoWindowsMediaPlayerProvider.MCISource : String;
begin
Result := FSource.URI;
If Result.StartsWith('file:///', True) Then
   Result := Copy(Result, 9, MaxInt)
Else If Result.StartsWith('file://', True) Then
   Result := Copy(Result, 8, MaxInt);
Result := StringReplace(Result, '/', '\', [rfReplaceAll]);
{ file:///C:/path → \C:\path → C:\path }
If (Length(Result) >= 3) And (Result[1] = '\') And (Result[3] = ':') Then
   Result := Copy(Result, 2, MaxInt);
end;

procedure TNeoWindowsMediaPlayerProvider.ApplyTimeFormatMs;
begin
If FAlias = '' Then Exit;
SendMCISoft('set ' + FAlias + ' time format milliseconds');
end;

procedure TNeoWindowsMediaPlayerProvider.EnsureParentClipChildren(const aParent : HWND);
var
   LStyle : NativeInt;
begin
If aParent = 0 Then Exit;
LStyle := GetWindowLong(aParent, GWL_STYLE);
If (LStyle And WS_CLIPCHILDREN) = 0 Then
   SetWindowLong(aParent, GWL_STYLE, LStyle Or WS_CLIPCHILDREN);
end;

procedure TNeoWindowsMediaPlayerProvider.EnsureHost;
var
   LForm   : TCommonCustomForm;
   LParent : HWND;
begin
If not FVideoMode Then Exit;
If FClipHwnd <> 0 Then Exit;
If (FControl = nil) Or (FControl.PropScene = nil) Then Exit;
If not (FControl.PropScene.GetObject is TCommonCustomForm) Then Exit;
LForm := TCommonCustomForm(FControl.PropScene.GetObject);
If LForm = nil Then Exit;
LParent := FmxHandleToHWND(LForm.Handle);
EnsureParentClipChildren(LParent);
EnsureVideoWndClass;
If not GVideoClassRegistered Then Exit;

{ Sem WS_EX_TRANSPARENT: evita composição estranha com DWM/Skia. }
FClipHwnd := CreateWindowEx(0, cNeoVideoWndClass, '',
   WS_CHILD Or WS_CLIPCHILDREN Or WS_CLIPSIBLINGS, 0, 0, 1, 1, LParent, 0, HInstance, nil);
If FClipHwnd = 0 Then Exit;
SetWindowLongPtr(FClipHwnd, GWLP_USERDATA, 1); { erase com cor de letterbox }
FVideoHwnd := CreateWindowEx(0, cNeoVideoWndClass, '',
   WS_CHILD Or WS_CLIPSIBLINGS, 0, 0, 1, 1, FClipHwnd, 0, HInstance, nil);
SetWindowLongPtr(FVideoHwnd, GWLP_USERDATA, 0); { não erase — MCI }
FNativeShown := False;
ApplyNativeShown(FWantNativeVisible);
end;

procedure TNeoWindowsMediaPlayerProvider.ApplyNativeShown(const aVisible : Boolean);
begin
If FClipHwnd = 0 Then Exit;
If aVisible = FNativeShown Then Exit;
FNativeShown := aVisible;
If aVisible Then
   begin
   ShowWindow(FClipHwnd, SW_SHOWNOACTIVATE);
   BringNativeToFront;
   end
Else
   ShowWindow(FClipHwnd, SW_HIDE);
end;

function TNeoWindowsMediaPlayerProvider.HostCornerRadiusPx(const aScale : Single) : Integer;
var
   LRadius : Single;
begin
LRadius := 0;
If FControl is TNeoCoreShape Then
   LRadius := TNeoCoreShape(FControl).PropCornerRadius;
Result := Max(0, Round(LRadius * aScale));
end;

procedure TNeoWindowsMediaPlayerProvider.ApplyHostRoundRegion(const aWidthPx, aHeightPx, aRadiusPx : Integer);
var
   LRgn : HRGN;
begin
If FClipHwnd = 0 Then Exit;
If (aRadiusPx <= 0) Or (aWidthPx <= 0) Or (aHeightPx <= 0) Then
   begin
   SetWindowRgn(FClipHwnd, 0, True);
   Exit;
   end;
{ CreateRoundRectRgn: elipse = diâmetro do canto; right/bottom exclusivos. }
LRgn := CreateRoundRectRgn(0, 0, aWidthPx + 1, aHeightPx + 1, aRadiusPx * 2, aRadiusPx * 2);
If LRgn <> 0 Then
   SetWindowRgn(FClipHwnd, LRgn, True);
end;

procedure TNeoWindowsMediaPlayerProvider.UpdateHostBounds(const aClipRect, aContentRect : TRectF;
   const aScale : Single; const aContentRotationDeg : Integer);
var
   LScale : Single;
   LHost : TRectF;
   LHostPx : TRect;
   LFlags : UINT;
   LDC : HDC;
   LClient : TRect;
   LBrush : HBRUSH;
   LRadiusPx : Integer;
   LW, LH : Integer;
begin
If FClipHwnd = 0 Then Exit;
LScale := aScale;
If (FControl <> nil) And (FControl.PropScene <> nil) Then
   LScale := FControl.PropScene.GetSceneScale;

{ Windows sem zoom: HWND = área do vídeo (Fit/Fill). Letterbox fica no Skia —
  evita “lixo” de um frame maior (ex.: 16:9) ao lado do Fit correto. }
LHost := aContentRect;
If (LHost.Width <= 0) Or (LHost.Height <= 0) Then
   LHost := aClipRect;

LHostPx.Left   := Round(LHost.Left * LScale);
LHostPx.Top    := Round(LHost.Top * LScale);
LHostPx.Right  := LHostPx.Left + Max(1, Round(LHost.Width * LScale));
LHostPx.Bottom := LHostPx.Top + Max(1, Round(LHost.Height * LScale));
LRadiusPx := HostCornerRadiusPx(LScale);
LW := LHostPx.Right - LHostPx.Left;
LH := LHostPx.Bottom - LHostPx.Top;

If EqualRect(LHostPx, FLastClipPx) And EqualRect(LHostPx, FLastVidPx) And
   (LRadiusPx = FLastRadiusPx) Then
   Exit;
FLastClipPx   := LHostPx;
FLastVidPx    := LHostPx;
FLastRadiusPx := LRadiusPx;

LFlags := SWP_NOACTIVATE Or SWP_NOZORDER;
SetWindowPos(FClipHwnd, 0,
   LHostPx.Left, LHostPx.Top, LW, LH, LFlags);
If FVideoHwnd <> 0 Then
   begin
   SetWindowPos(FVideoHwnd, 0, 0, 0, LW, LH, LFlags);
   If FAlias <> '' Then
      SendMCISoft(Format('put %s destination at %d %d %d %d', [FAlias, 0, 0, LW, LH]));
   end;

ApplyHostRoundRegion(LW, LH, LRadiusPx);

{ Força limpeza do clip ao mudar bounds (região que o HWND deixou de cobrir
  é invalidada no Skia pelo VideoPlayer; aqui limpa o próprio host). }
LDC := GetDC(FClipHwnd);
If LDC <> 0 Then
   begin
   GetClientRect(FClipHwnd, LClient);
   LBrush := CreateSolidBrush(RGB($F0, $FF, $FF));
   FillRect(LDC, LClient, LBrush);
   DeleteObject(LBrush);
   ReleaseDC(FClipHwnd, LDC);
   end;
end;

function TNeoWindowsMediaPlayerProvider.QueryMCISourceSize(out aW, aH : Integer) : Boolean;
var
   LBuf : array[0..127] of Char;
   LParts : TArray<String>;
   LX, LY : Integer;
begin
Result := False;
aW := 0;
aH := 0;
If FAlias = '' Then Exit;
If mciSendString(PChar('where ' + FAlias + ' source'), LBuf, Length(LBuf), 0) <> 0 Then
   Exit;
LParts := string(LBuf).Trim.Split([' ', #9], TStringSplitOptions.ExcludeEmpty);
If Length(LParts) < 4 Then Exit;
LX := StrToIntDef(LParts[0], 0);
LY := StrToIntDef(LParts[1], 0);
aW := StrToIntDef(LParts[2], 0);
aH := StrToIntDef(LParts[3], 0);
{ Alguns drivers devolvem right/bottom em vez de width/height. }
If (aW > 0) And (aH > 0) And ((LX <> 0) Or (LY <> 0)) Then
   begin
   If aW > LX Then aW := aW - LX;
   If aH > LY Then aH := aH - LY;
   end;
Result := (aW > 0) And (aH > 0);
end;

function TNeoWindowsMediaPlayerProvider.QueryAviFileSize(const aPath : String; out aW, aH : Integer) : Boolean;
var
   LStream : TFileStream;
   LBytes : TBytes;
   LRead, I : Integer;
   LWdw, LHdw : Cardinal;
begin
Result := False;
aW := 0;
aH := 0;
If (aPath = '') Or (not TFile.Exists(aPath)) Then Exit;
Try
   LStream := TFileStream.Create(aPath, fmOpenRead Or fmShareDenyNone);
Except
   Exit;
   End;
Try
   SetLength(LBytes, Min(65536, LStream.Size));
   LRead := LStream.Read(LBytes[0], Length(LBytes));
Finally
   LStream.Free;
   End;
If LRead < 64 Then Exit;
{ Procura chunk avih e lê dwWidth/dwHeight. }
For I := 0 To LRead - 48 Do
   If (LBytes[I] = Ord('a')) And (LBytes[I + 1] = Ord('v')) And
      (LBytes[I + 2] = Ord('i')) And (LBytes[I + 3] = Ord('h')) Then
      begin
      Move(LBytes[I + 8 + 32], LWdw, SizeOf(LWdw));
      Move(LBytes[I + 8 + 36], LHdw, SizeOf(LHdw));
      aW := Integer(LWdw);
      aH := Integer(LHdw);
      Result := (aW > 0) And (aH > 0) And (aW < 16384) And (aH < 16384);
      Exit;
      end;
end;

function TNeoWindowsMediaPlayerProvider.QueryThumbSize(const aPath : String; out aW, aH : Integer) : Boolean;
var
   LThumb : String;
   LImg : ISkImage;
begin
Result := False;
aW := 0;
aH := 0;
LThumb := TNeoMediaPaths.VideoThumbPath(aPath);
If (LThumb = '') Or (not TFile.Exists(LThumb)) Then Exit;
LImg := TSkImage.MakeFromEncodedFile(LThumb);
If LImg = nil Then Exit;
aW := LImg.Width;
aH := LImg.Height;
Result := (aW > 0) And (aH > 0);
end;

procedure TNeoWindowsMediaPlayerProvider.ResolveVideoSize;
var
   LW, LH : Integer;
   LPath : String;
begin
If HasVideoSize Then Exit;
LPath := MCISource;
{ Arquivo/thumb antes do MCI: `where source` no Windows costuma mentir (paisagem). }
If QueryAviFileSize(LPath, LW, LH) Then
   begin
   SetVideoSize(LW, LH);
   Exit;
   end;
If QueryThumbSize(LPath, LW, LH) Then
   begin
   SetVideoSize(LW, LH);
   Exit;
   end;
If QueryMCISourceSize(LW, LH) Then
   begin
   SetVideoSize(LW, LH);
   Exit;
   end;
SetVideoSize(9, 16);
end;

procedure TNeoWindowsMediaPlayerProvider.SetSource(const aSource : TNeoMediaSource);
var
   LPath : String;
begin
inherited SetSource(aSource);
CloseMCI;
FLastClip     := TRectF.Empty;
FLastContent  := TRectF.Empty;
FLastClipPx   := TRect.Empty;
FLastVidPx    := TRect.Empty;
FLastRadiusPx := -1;
If FSource.URI = '' Then Exit;
LPath := MCISource;
If LPath = '' Then
   begin
   NotifyError('Empty media path');
   Exit;
   end;
{ Aspect correto ANTES do 1º layout / show do HWND. }
If FVideoMode Then
   ResolveVideoSize;
EnsureNotifyWnd;
If FVideoMode Then
   EnsureHost;
FAlias := 'neomedia' + IntToStr(NativeInt(Self));
If FVideoMode Then
   SendMCIOrRaise('open "' + LPath + '" type mpegvideo alias ' + FAlias)
Else
   SendMCIOrRaise('open "' + LPath + '" alias ' + FAlias);
If FAlias = '' Then Exit;
ApplyTimeFormatMs;
If FVideoMode And (FVideoHwnd <> 0) Then
   SendMCIOrRaise('window ' + FAlias + ' handle ' + IntToStr(FVideoHwnd));
SendMCISoft('setaudio ' + FAlias + ' volume to ' + IntToStr(Round(FVolume * 1000)));
GetDuration;
If FVideoMode And (not HasVideoSize) Then
   ResolveVideoSize;
SetState(TNeoPlaybackState.psStopped);
If FAutoPlay Then
   Play;
end;

procedure TNeoWindowsMediaPlayerProvider.PlayInternal(const aFromStart : Boolean);
var
   LCmd : String;
   LCode : MMRESULT;
begin
If FAlias = '' Then Exit;
EnsureNotifyWnd;
If FWantNativeVisible Then
   begin
   ApplyNativeShown(True);
   BringNativeToFront;
   end;
If aFromStart Then
   SendMCISoft('seek ' + FAlias + ' to start');
LCmd := 'play ' + FAlias + ' notify';
LCode := mciSendString(PChar(LCmd), nil, 0, FNotifyWnd);
If LCode <> 0 Then
   begin
   NotifyError('MCI: play failed');
   Exit;
   end;
FPlaying := True;
SetState(TNeoPlaybackState.psPlaying);
end;

procedure TNeoWindowsMediaPlayerProvider.Play;
begin
If FAlias = '' Then
   begin
   If FSource.URI <> '' Then
      SetSource(FSource);
   end;
If FAlias = '' Then Exit;
PlayInternal(ShouldRestartFromBeginning);
end;

procedure TNeoWindowsMediaPlayerProvider.Pause;
begin
If FAlias = '' Then Exit;
SendMCIOrRaise('pause ' + FAlias);
FPlaying := False;
RefreshPlaybackClock;
SetState(TNeoPlaybackState.psPaused);
end;

procedure TNeoWindowsMediaPlayerProvider.Stop;
begin
If FAlias <> '' Then
   begin
   mciSendString(PChar('stop ' + FAlias), nil, 0, 0);
   SendMCISoft('seek ' + FAlias + ' to start');
   end;
FPlaying := False;
FPositionMs := 0;
SetState(TNeoPlaybackState.psStopped);
end;

procedure TNeoWindowsMediaPlayerProvider.Seek(const aPositionMs : Int64);
begin
If FAlias = '' Then Exit;
ApplyTimeFormatMs;
SendMCIOrRaise('seek ' + FAlias + ' to ' + IntToStr(aPositionMs));
FPositionMs := aPositionMs;
If FPlaying Then
   PlayInternal(False);
end;

function TNeoWindowsMediaPlayerProvider.GetDuration : Int64;
var
   LBuf : array[0..63] of Char;
begin
Result := FDurationMs;
If FAlias = '' Then Exit;
If mciSendString(PChar('status ' + FAlias + ' length'), LBuf, Length(LBuf), 0) = 0 Then
   FDurationMs := StrToIntDef(string(LBuf), 0);
Result := FDurationMs;
end;

function TNeoWindowsMediaPlayerProvider.GetPosition : Int64;
begin
Result := FPositionMs;
end;

procedure TNeoWindowsMediaPlayerProvider.RefreshPlaybackClock;
var
   LBuf : array[0..63] of Char;
begin
If FAlias = '' Then Exit;
If mciSendString(PChar('status ' + FAlias + ' position'), LBuf, Length(LBuf), 0) = 0 Then
   FPositionMs := StrToIntDef(string(LBuf), 0);
If mciSendString(PChar('status ' + FAlias + ' length'), LBuf, Length(LBuf), 0) = 0 Then
   FDurationMs := StrToIntDef(string(LBuf), 0);
end;

procedure TNeoWindowsMediaPlayerProvider.SetVolume(const aValue : Single);
begin
inherited SetVolume(aValue);
If FAlias = '' Then Exit;
SendMCISoft('setaudio ' + FAlias + ' volume to ' + IntToStr(Round(FVolume * 1000)));
end;

procedure TNeoWindowsMediaPlayerProvider.SetPlaybackSpeed(const aRate : Single);
begin
inherited SetPlaybackSpeed(aRate);
If FAlias = '' Then Exit;
SendMCISoft('set ' + FAlias + ' speed ' + IntToStr(Round(FSpeed * 1000)));
end;

procedure TNeoWindowsMediaPlayerProvider.Setup(const aControl : TNeoCoreControl);
begin
inherited Setup(aControl);
EnsureNotifyWnd;
EnsureHost;
end;

procedure TNeoWindowsMediaPlayerProvider.UpdateBounds(const aRect : TRectF; const aScale : Single);
begin
UpdateContentBounds(aRect, aRect, aScale, 0);
end;

procedure TNeoWindowsMediaPlayerProvider.UpdateContentBounds(const aClipRect, aContentRect : TRectF;
   const aScale : Single; const aContentRotationDeg : Integer);
var
   LScale : Single;
   LRadiusPx : Integer;
begin
If not FVideoMode Then Exit;
EnsureHost;
LScale := aScale;
If (FControl <> nil) And (FControl.PropScene <> nil) Then
   LScale := FControl.PropScene.GetSceneScale;
LRadiusPx := HostCornerRadiusPx(LScale);
If aClipRect.EqualsTo(FLastClip) And aContentRect.EqualsTo(FLastContent) And
   (aContentRotationDeg = FLastRotDeg) And (LRadiusPx = FLastRadiusPx) Then Exit;
FLastClip    := aClipRect;
FLastContent := aContentRect;
FLastRotDeg  := aContentRotationDeg;
UpdateHostBounds(aClipRect, aContentRect, aScale, aContentRotationDeg);
end;

procedure TNeoWindowsMediaPlayerProvider.SetNativeVisible(const aVisible : Boolean);
begin
inherited SetNativeVisible(aVisible);
ApplyNativeShown(aVisible);
end;

procedure TNeoWindowsMediaPlayerProvider.BringNativeToFront;
begin
If FClipHwnd <> 0 Then
   SetWindowPos(FClipHwnd, HWND_TOP, 0, 0, 0, 0, SWP_NOMOVE Or SWP_NOSIZE Or SWP_NOACTIVATE);
end;

procedure TNeoWindowsMediaPlayerProvider.SendNativeToBack;
begin
If FClipHwnd <> 0 Then
   SetWindowPos(FClipHwnd, HWND_BOTTOM, 0, 0, 0, 0, SWP_NOMOVE Or SWP_NOSIZE Or SWP_NOACTIVATE);
end;

{$ENDIF}

end.
