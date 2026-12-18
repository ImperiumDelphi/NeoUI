unit NeoUI.MediaPlayer.Provider;

{ Provider base do MediaPlayer NeoUI.
  AutoPlay: SetAutoPlay só grava a flag; cada platform chama Play ao ficar Ready/Prepared. }

interface

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.SyncObjs,
   FMX.Types,
   NeoUI.Interfaces,
   NeoUI.CoreControl;

type
   TNeoMediaPlayerProvider = class abstract(TObject, IInterface, INeoNativeLifecycle)
   protected
      FControl            : TNeoCoreControl;
      FVideoMode          : Boolean;
      FSource             : TNeoMediaSource;
      FState              : TNeoPlaybackState;
      FVolume             : Single;
      FSpeed              : Single;
      FLoop               : Boolean;
      FAutoPlay           : Boolean;
      FDurationMs         : Int64;
      FPositionMs         : Int64;
      FProgressActive     : Boolean;
      FPausedByLifecycle  : Boolean;
      FWantNativeVisible  : Boolean;
      FVideoWidth         : Integer;
      FVideoHeight        : Integer;
      FProgressTimer      : TTimer;
      FOnStateChanged     : TProc<TNeoPlaybackState>;
      FOnProgress         : TProc<Int64, Int64>;
      FOnError            : TProc<String>;
      FOnEnded            : TProc;
      FOnVideoSizeChanged : TProc;
      function  QueryInterface(const IID : TGUID; out Obj) : HResult; stdcall;
      function  _AddRef  : Integer; stdcall;
      function  _Release : Integer; stdcall;
      procedure SetState(const aState : TNeoPlaybackState);
      procedure NotifyError(const aMessage : String);
      procedure NotifyEnded;
      procedure NotifyVideoSizeChanged;
      procedure SetVideoSize(const aWidth, aHeight : Integer);
      procedure StartProgressTimer;
      procedure StopProgressTimer;
      procedure OnProgressTimer(Sender : TObject);
      { Platforms atualizam FPositionMs/FDurationMs de forma thread-safe (main/UI). }
      procedure RefreshPlaybackClock; virtual;
      function  ShouldRestartFromBeginning : Boolean;
   public
      constructor Create(const aVideoMode : Boolean); virtual;
      destructor  Destroy; override;
      property VideoMode : Boolean read FVideoMode;
      property AutoPlay  : Boolean read FAutoPlay;
      property Loop      : Boolean read FLoop;
      property Volume    : Single  read FVolume;
      property Speed     : Single  read FSpeed;
      class function NormalizeMediaURI(const aURI : String) : String; static;
      procedure SetSource(const aSource : TNeoMediaSource); virtual;
      procedure Play;   virtual; abstract;
      procedure Pause;  virtual; abstract;
      procedure Stop;   virtual; abstract;
      procedure Seek(const aPositionMs : Int64); virtual; abstract;
      function  GetDuration : Int64; virtual;
      function  GetPosition : Int64; virtual;
      function  GetState : TNeoPlaybackState;
      function  HasVideoSize : Boolean;
      function  GetVideoWidth : Integer;
      function  GetVideoHeight : Integer;
      procedure SetVolume(const aValue : Single); virtual;
      procedure SetPlaybackSpeed(const aRate : Single); virtual;
      procedure SetLoop(const aValue : Boolean); virtual;
      procedure SetAutoPlay(const aValue : Boolean); virtual;
      procedure Setup(const aControl : TNeoCoreControl); virtual;
      procedure UpdateBounds(const aRect : TRectF; const aScale : Single); virtual;
      { Clip = AbsoluteRect do widget; Content = ScaledDestRect em coords de tela; RotationDeg = 0/90/180/270. }
      procedure UpdateContentBounds(const aClipRect, aContentRect : TRectF; const aScale : Single;
         const aContentRotationDeg : Integer); virtual;
      procedure SetNativeVisible(const aVisible : Boolean); virtual;
      procedure LowMemory; virtual;
      procedure Resume; virtual;
      procedure PauseLifecycle; virtual;
      procedure ResumeLifecycle; virtual;
      property OnStateChanged     : TProc<TNeoPlaybackState> read FOnStateChanged     write FOnStateChanged;
      property OnProgress         : TProc<Int64, Int64>       read FOnProgress         write FOnProgress;
      property OnError            : TProc<String>             read FOnError            write FOnError;
      property OnEnded            : TProc                     read FOnEnded            write FOnEnded;
      property OnVideoSizeChanged : TProc                     read FOnVideoSizeChanged write FOnVideoSizeChanged;
   end;

function CreateNeoMediaPlayerProvider(const aVideoMode : Boolean) : TNeoMediaPlayerProvider;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.MediaPlayer.Android;
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.MediaPlayer.iOS;
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.MediaPlayer.Windows;
   {$ENDIF}

{ TNeoMediaPlayerProvider }

class function TNeoMediaPlayerProvider.NormalizeMediaURI(const aURI : String) : String;
begin
Result := Trim(aURI);
If Result = '' Then
   Exit;
If Result.StartsWith('http://', True) Or Result.StartsWith('https://', True) Or
   Result.StartsWith('file:', True) Or Result.StartsWith('content:', True) Then
   Exit;
{ Path absoluto / relativo local → file URI. }
If (Length(Result) >= 2) And (Result[2] = ':') Then
   Result := 'file:///' + StringReplace(Result, '\', '/', [rfReplaceAll])
Else If Result.StartsWith('\\') Then
   Result := 'file:' + StringReplace(Result, '\', '/', [rfReplaceAll])
Else If Result.StartsWith('/') Then
   Result := 'file://' + Result
Else
   Result := 'file://' + StringReplace(ExpandFileName(Result), '\', '/', [rfReplaceAll]);
end;

constructor TNeoMediaPlayerProvider.Create(const aVideoMode : Boolean);
begin
inherited Create;
FVideoMode         := aVideoMode;
FState             := TNeoPlaybackState.psStopped;
FVolume            := 1.0;
FSpeed             := 1.0;
FLoop              := False;
FAutoPlay          := False;
FDurationMs        := 0;
FPositionMs        := 0;
FProgressActive    := False;
FPausedByLifecycle := False;
FWantNativeVisible := False;
FVideoWidth        := 0;
FVideoHeight       := 0;
FProgressTimer     := TTimer.Create(nil);
FProgressTimer.Interval := 250;
FProgressTimer.Enabled  := False;
FProgressTimer.OnTimer  := OnProgressTimer;
end;

destructor TNeoMediaPlayerProvider.Destroy;
begin
StopProgressTimer;
FreeAndNil(FProgressTimer);
try
   Stop;
except
end;
inherited Destroy;
end;

function TNeoMediaPlayerProvider.QueryInterface(const IID : TGUID; out Obj) : HResult;
begin
If GetInterface(IID, Obj) Then
   Result := 0
Else
   Result := HResult($80004002);
end;

function TNeoMediaPlayerProvider._AddRef : Integer;
begin
Result := -1;
end;

function TNeoMediaPlayerProvider._Release : Integer;
begin
Result := -1;
end;

procedure TNeoMediaPlayerProvider.SetState(const aState : TNeoPlaybackState);
var
   LState : TNeoPlaybackState;
begin
If FState = aState Then Exit;
FState := aState;
LState := aState;
If Assigned(FOnStateChanged) Then
   TThread.Queue(nil,
      procedure
      begin
      If Assigned(FOnStateChanged) Then
         FOnStateChanged(LState);
      end);
If FState = TNeoPlaybackState.psPlaying Then
   StartProgressTimer
Else If (FState = TNeoPlaybackState.psStopped) Or (FState = TNeoPlaybackState.psPaused) Or
        (FState = TNeoPlaybackState.psEnded) Or (FState = TNeoPlaybackState.psError) Then
   StopProgressTimer;
end;

procedure TNeoMediaPlayerProvider.NotifyError(const aMessage : String);
begin
SetState(TNeoPlaybackState.psError);
If Assigned(FOnError) Then
   TThread.Queue(nil,
      procedure
      begin
      If Assigned(FOnError) Then
         FOnError(aMessage);
      end);
end;

procedure TNeoMediaPlayerProvider.NotifyEnded;
begin
SetState(TNeoPlaybackState.psEnded);
If Assigned(FOnEnded) Then
   TThread.Queue(nil,
      procedure
      begin
      If Assigned(FOnEnded) Then
         FOnEnded();
      end);
end;

procedure TNeoMediaPlayerProvider.NotifyVideoSizeChanged;
begin
If not Assigned(FOnVideoSizeChanged) Then Exit;
{ No main thread: aplica já — senão o 1º layout usa fallback (ex.: 16:9) e depois
  “pula” para o tamanho real, deixando lixo do frame maior no Windows. }
If TThread.Current.ThreadID = MainThreadID Then
   FOnVideoSizeChanged()
Else
   TThread.Queue(nil,
      procedure
      begin
      If Assigned(FOnVideoSizeChanged) Then
         FOnVideoSizeChanged();
      end);
end;

procedure TNeoMediaPlayerProvider.SetVideoSize(const aWidth, aHeight : Integer);
begin
If (aWidth <= 0) Or (aHeight <= 0) Then Exit;
If (FVideoWidth = aWidth) And (FVideoHeight = aHeight) Then Exit;
FVideoWidth  := aWidth;
FVideoHeight := aHeight;
NotifyVideoSizeChanged;
end;

function TNeoMediaPlayerProvider.ShouldRestartFromBeginning : Boolean;
begin
{ Após Ended/Stop, ou no fim do arquivo, Play precisa voltar ao início. }
Result := (FState = TNeoPlaybackState.psEnded) Or
          (FState = TNeoPlaybackState.psStopped) Or
          ((FDurationMs > 0) And (FPositionMs >= FDurationMs - 50));
end;

procedure TNeoMediaPlayerProvider.StartProgressTimer;
begin
FProgressActive := True;
If FProgressTimer <> nil Then
   FProgressTimer.Enabled := True;
end;

procedure TNeoMediaPlayerProvider.StopProgressTimer;
begin
FProgressActive := False;
If FProgressTimer <> nil Then
   FProgressTimer.Enabled := False;
end;

procedure TNeoMediaPlayerProvider.RefreshPlaybackClock;
begin
{ Default: mantém cache. Platforms sobrescrevem. }
end;

procedure TNeoMediaPlayerProvider.OnProgressTimer(Sender : TObject);
begin
If not FProgressActive Then Exit;
If FState <> TNeoPlaybackState.psPlaying Then Exit;
RefreshPlaybackClock;
If Assigned(FOnProgress) Then
   FOnProgress(FPositionMs, FDurationMs);
end;

procedure TNeoMediaPlayerProvider.SetSource(const aSource : TNeoMediaSource);
begin
Stop;
FSource := aSource;
FSource.URI := NormalizeMediaURI(aSource.URI);
FDurationMs := 0;
FPositionMs := 0;
FVideoWidth := 0;
FVideoHeight := 0;
FPausedByLifecycle := False;
end;

function TNeoMediaPlayerProvider.GetDuration : Int64;
begin
Result := FDurationMs;
end;

function TNeoMediaPlayerProvider.GetPosition : Int64;
begin
Result := FPositionMs;
end;

function TNeoMediaPlayerProvider.GetState : TNeoPlaybackState;
begin
Result := FState;
end;

function TNeoMediaPlayerProvider.HasVideoSize : Boolean;
begin
Result := (FVideoWidth > 0) And (FVideoHeight > 0);
end;

function TNeoMediaPlayerProvider.GetVideoWidth : Integer;
begin
Result := FVideoWidth;
end;

function TNeoMediaPlayerProvider.GetVideoHeight : Integer;
begin
Result := FVideoHeight;
end;

procedure TNeoMediaPlayerProvider.SetVolume(const aValue : Single);
begin
If aValue < 0 Then
   FVolume := 0
Else If aValue > 1 Then
   FVolume := 1
Else
   FVolume := aValue;
end;

procedure TNeoMediaPlayerProvider.SetPlaybackSpeed(const aRate : Single);
begin
If aRate < 0.1 Then
   FSpeed := 0.1
Else If aRate > 4.0 Then
   FSpeed := 4.0
Else
   FSpeed := aRate;
end;

procedure TNeoMediaPlayerProvider.SetLoop(const aValue : Boolean);
begin
FLoop := aValue;
end;

procedure TNeoMediaPlayerProvider.SetAutoPlay(const aValue : Boolean);
begin
FAutoPlay := aValue;
{ Permite .Source(...).AutoPlay(True) mesmo após Ready/Stopped. }
If FAutoPlay And (FSource.URI <> '') And
   ((FState = TNeoPlaybackState.psStopped) Or (FState = TNeoPlaybackState.psEnded)) Then
   Play;
end;

procedure TNeoMediaPlayerProvider.Setup(const aControl : TNeoCoreControl);
begin
FControl := aControl;
end;

procedure TNeoMediaPlayerProvider.UpdateBounds(const aRect : TRectF; const aScale : Single);
begin
UpdateContentBounds(aRect, aRect, aScale, 0);
end;

procedure TNeoMediaPlayerProvider.UpdateContentBounds(const aClipRect, aContentRect : TRectF;
   const aScale : Single; const aContentRotationDeg : Integer);
begin
{ Default: platforms sobrescrevem. Compat: só content. }
end;

procedure TNeoMediaPlayerProvider.SetNativeVisible(const aVisible : Boolean);
begin
FWantNativeVisible := aVisible;
If aVisible Then
   ResumeLifecycle
Else
   PauseLifecycle;
end;

procedure TNeoMediaPlayerProvider.LowMemory;
begin
PauseLifecycle;
end;

procedure TNeoMediaPlayerProvider.PauseLifecycle;
begin
If FState = TNeoPlaybackState.psPlaying Then
   begin
   FPausedByLifecycle := True;
   Pause;
   end;
end;

procedure TNeoMediaPlayerProvider.ResumeLifecycle;
begin
If FPausedByLifecycle Then
   begin
   FPausedByLifecycle := False;
   Play;
   end;
end;

procedure TNeoMediaPlayerProvider.Resume;
begin
ResumeLifecycle;
end;

function CreateNeoMediaPlayerProvider(const aVideoMode : Boolean) : TNeoMediaPlayerProvider;
begin
{$IFDEF ANDROID}
Result := TNeoAndroidMediaPlayerProvider.Create(aVideoMode);
{$ELSEIF DEFINED(IOS)}
Result := TNeoiOSMediaPlayerProvider.Create(aVideoMode);
{$ELSEIF DEFINED(MSWINDOWS)}
Result := TNeoWindowsMediaPlayerProvider.Create(aVideoMode);
{$ELSE}
Result := nil;
{$ENDIF}
end;

end.
