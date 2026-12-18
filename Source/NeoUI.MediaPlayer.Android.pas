unit NeoUI.MediaPlayer.Android;

interface

{$IFDEF ANDROID}

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.SyncObjs,
   Androidapi.JNIBridge,
   Androidapi.JNI,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.Media,
   Androidapi.JNI.Net,
   Androidapi.JNI.Os,
   Androidapi.JNI.View,
   Androidapi.JNI.Widget,
   Androidapi.Helpers,
   FMX.Helpers.Android,
   FMX.Platform.Android,
   NeoUI.MediaPlayer.Provider,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.Interfaces,
   NeoUI.NativeLayer;

type
   TNeoAndroidMediaPlayerProvider = class;

   TMediaPreparedListener = class(TJavaLocal, JMediaPlayer_OnPreparedListener)
   private
      [Weak] FOwner : TNeoAndroidMediaPlayerProvider;
   public
      constructor Create(aOwner : TNeoAndroidMediaPlayerProvider);
      procedure onPrepared(mp : JMediaPlayer); cdecl;
   end;

   TMediaCompletionListener = class(TJavaLocal, JMediaPlayer_OnCompletionListener)
   private
      [Weak] FOwner : TNeoAndroidMediaPlayerProvider;
   public
      constructor Create(aOwner : TNeoAndroidMediaPlayerProvider);
      procedure onCompletion(mp : JMediaPlayer); cdecl;
   end;

   TMediaErrorListener = class(TJavaLocal, JMediaPlayer_OnErrorListener)
   private
      [Weak] FOwner : TNeoAndroidMediaPlayerProvider;
   public
      constructor Create(aOwner : TNeoAndroidMediaPlayerProvider);
      function onError(mp : JMediaPlayer; what, extra : Integer) : Boolean; cdecl;
   end;

   TMediaSeekListener = class(TJavaLocal, JMediaPlayer_OnSeekCompleteListener)
   private
      [Weak] FOwner : TNeoAndroidMediaPlayerProvider;
   public
      constructor Create(aOwner : TNeoAndroidMediaPlayerProvider);
      procedure onSeekComplete(mp : JMediaPlayer); cdecl;
   end;

   { TextureView (mesmo stack da câmera) — SurfaceView fica atrás do overlay Skia. }
   TVideoTextureListener = class(TJavaLocal, JTextureView_SurfaceTextureListener)
   private
      [Weak] FOwner : TNeoAndroidMediaPlayerProvider;
   public
      constructor Create(aOwner : TNeoAndroidMediaPlayerProvider);
      procedure onSurfaceTextureAvailable(texture : JSurfaceTexture; width, height : Integer); cdecl;
      function  onSurfaceTextureDestroyed(texture : JSurfaceTexture) : Boolean; cdecl;
      procedure onSurfaceTextureSizeChanged(texture : JSurfaceTexture; width, height : Integer); cdecl;
      procedure onSurfaceTextureUpdated(texture : JSurfaceTexture); cdecl;
   end;

   TAudioFocusListener = class(TJavaLocal, JAudioManager_OnAudioFocusChangeListener)
   private
      [Weak] FOwner : TNeoAndroidMediaPlayerProvider;
   public
      constructor Create(aOwner : TNeoAndroidMediaPlayerProvider);
      procedure onAudioFocusChange(focusChange : Integer); cdecl;
   end;

   TNeoAndroidMediaPlayerProvider = class(TNeoMediaPlayerProvider, INeoNativeZOrderControl)
   private
      FPlayer              : JMediaPlayer;
      FClipHost            : JFrameLayout;
      FTextureView         : JTextureView;
      FSurface             : JSurface;
      FPrepared            : Boolean;
      FSurfaceReady        : Boolean;
      FLastClip            : TRectF;
      FLastContent         : TRectF;
      FLastRotDeg          : Integer;
      FLastRadiusPx        : Integer;
      FPreparedListener    : TMediaPreparedListener;
      FCompletionListener  : TMediaCompletionListener;
      FErrorListener       : TMediaErrorListener;
      FSeekListener        : TMediaSeekListener;
      FTextureListener     : TVideoTextureListener;
      FFocusListener       : TAudioFocusListener;
      FHasAudioFocus       : Boolean;
      FPlayWhenReady       : Boolean;
      procedure RunInUIThread(const aProc : TProc);
      procedure RunInUIThreadSync(const aProc : TProc);
      procedure EnsurePlayer;
      procedure ReleasePlayer;
      procedure DestroyNativeUI;
      procedure ReleaseSurface;
      procedure ApplySource;
      procedure ApplyVolume;
      procedure ApplyDisplay;
      procedure TryStartPlayback;
      procedure RequestLayoutFromControl;
      procedure RequestAudioFocus;
      procedure AbandonAudioFocus;
      procedure UpdateClockFromPlayer;
      procedure SyncCorners;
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
      procedure SetLoop(const aValue : Boolean); override;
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

{$IFDEF ANDROID}

{ TMediaPreparedListener }

constructor TMediaPreparedListener.Create(aOwner : TNeoAndroidMediaPlayerProvider);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TMediaPreparedListener.onPrepared(mp : JMediaPlayer);
begin
If FOwner = nil Then Exit;
FOwner.FPrepared := True;
FOwner.FDurationMs := mp.getDuration;
FOwner.FPositionMs := mp.getCurrentPosition;
FOwner.SetVideoSize(mp.getVideoWidth, mp.getVideoHeight);
FOwner.ApplyDisplay;
FOwner.SetState(TNeoPlaybackState.psStopped);
If FOwner.FAutoPlay Or FOwner.FPlayWhenReady Then
   FOwner.TryStartPlayback;
end;

{ TMediaCompletionListener }

constructor TMediaCompletionListener.Create(aOwner : TNeoAndroidMediaPlayerProvider);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TMediaCompletionListener.onCompletion(mp : JMediaPlayer);
begin
If FOwner = nil Then Exit;
If FOwner.FLoop Then
   begin
   mp.seekTo(0);
   mp.start;
   FOwner.UpdateClockFromPlayer;
   FOwner.SetState(TNeoPlaybackState.psPlaying);
   end
Else
   begin
   FOwner.AbandonAudioFocus;
   FOwner.NotifyEnded;
   end;
end;

{ TMediaErrorListener }

constructor TMediaErrorListener.Create(aOwner : TNeoAndroidMediaPlayerProvider);
begin
inherited Create;
FOwner := aOwner;
end;

function TMediaErrorListener.onError(mp : JMediaPlayer; what, extra : Integer) : Boolean;
begin
If FOwner <> nil Then
   FOwner.NotifyError(Format('MediaPlayer error %d/%d', [what, extra]));
Result := True;
end;

{ TMediaSeekListener }

constructor TMediaSeekListener.Create(aOwner : TNeoAndroidMediaPlayerProvider);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TMediaSeekListener.onSeekComplete(mp : JMediaPlayer);
begin
If FOwner = nil Then Exit;
FOwner.FPositionMs := mp.getCurrentPosition;
end;

{ TVideoTextureListener }

constructor TVideoTextureListener.Create(aOwner : TNeoAndroidMediaPlayerProvider);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TVideoTextureListener.onSurfaceTextureAvailable(texture : JSurfaceTexture; width, height : Integer);
begin
If FOwner = nil Then Exit;
FOwner.ReleaseSurface;
FOwner.FSurface := TJSurface.JavaClass.init(texture);
FOwner.FSurfaceReady := True;
FOwner.ApplyDisplay;
{ setSurface atrasado: força um frame se já estiver prepared. }
If (FOwner.FPlayer <> nil) And FOwner.FPrepared Then
   try
      FOwner.FPlayer.seekTo(FOwner.FPlayer.getCurrentPosition);
   except
   end;
FOwner.TryStartPlayback;
end;

function TVideoTextureListener.onSurfaceTextureDestroyed(texture : JSurfaceTexture) : Boolean;
begin
If FOwner <> nil Then
   begin
   FOwner.FSurfaceReady := False;
   If FOwner.FPlayer <> nil Then
      try
         FOwner.FPlayer.setSurface(nil);
      except
      end;
   FOwner.ReleaseSurface;
   end;
Result := True;
end;

procedure TVideoTextureListener.onSurfaceTextureSizeChanged(texture : JSurfaceTexture; width, height : Integer);
begin
If FOwner <> nil Then
   FOwner.ApplyDisplay;
end;

procedure TVideoTextureListener.onSurfaceTextureUpdated(texture : JSurfaceTexture);
begin
end;

{ TAudioFocusListener }

constructor TAudioFocusListener.Create(aOwner : TNeoAndroidMediaPlayerProvider);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TAudioFocusListener.onAudioFocusChange(focusChange : Integer);
begin
If FOwner = nil Then Exit;
If focusChange < 0 Then
   FOwner.PauseLifecycle;
end;

{ TNeoAndroidMediaPlayerProvider }

destructor TNeoAndroidMediaPlayerProvider.Destroy;
begin
RunInUIThreadSync(
   procedure
   begin
   AbandonAudioFocus;
   ReleasePlayer;
   DestroyNativeUI;
   end);
FreeAndNil(FPreparedListener);
FreeAndNil(FCompletionListener);
FreeAndNil(FErrorListener);
FreeAndNil(FSeekListener);
FreeAndNil(FTextureListener);
FreeAndNil(FFocusListener);
inherited Destroy;
end;

procedure TNeoAndroidMediaPlayerProvider.RunInUIThread(const aProc : TProc);
begin
CallInUIThread(
   procedure
   begin
   If Assigned(aProc) Then
      aProc();
   end);
end;

procedure TNeoAndroidMediaPlayerProvider.RunInUIThreadSync(const aProc : TProc);
begin
CallInUIThreadAndWaitFinishing(
   procedure
   begin
   If Assigned(aProc) Then
      aProc();
   end);
end;

procedure TNeoAndroidMediaPlayerProvider.UpdateClockFromPlayer;
begin
If FPlayer = nil Then Exit;
try
   FDurationMs := FPlayer.getDuration;
   FPositionMs := FPlayer.getCurrentPosition;
except
end;
end;

procedure TNeoAndroidMediaPlayerProvider.RefreshPlaybackClock;
begin
{ Timer FMX roda na main/UI — seguro atualizar cache aqui. }
UpdateClockFromPlayer;
end;

procedure TNeoAndroidMediaPlayerProvider.EnsurePlayer;
begin
If FPlayer <> nil Then Exit;
FPlayer := TJMediaPlayer.JavaClass.init;
If FPreparedListener = nil Then
   FPreparedListener := TMediaPreparedListener.Create(Self);
If FCompletionListener = nil Then
   FCompletionListener := TMediaCompletionListener.Create(Self);
If FErrorListener = nil Then
   FErrorListener := TMediaErrorListener.Create(Self);
If FSeekListener = nil Then
   FSeekListener := TMediaSeekListener.Create(Self);
If FFocusListener = nil Then
   FFocusListener := TAudioFocusListener.Create(Self);
FPlayer.setOnPreparedListener(JMediaPlayer_OnPreparedListener(FPreparedListener));
FPlayer.setOnCompletionListener(JMediaPlayer_OnCompletionListener(FCompletionListener));
FPlayer.setOnErrorListener(JMediaPlayer_OnErrorListener(FErrorListener));
FPlayer.setOnSeekCompleteListener(JMediaPlayer_OnSeekCompleteListener(FSeekListener));
FPrepared := False;
end;

procedure TNeoAndroidMediaPlayerProvider.ReleaseSurface;
begin
If FSurface <> nil Then
   begin
   try
      FSurface.release;
   except
   end;
   FSurface := nil;
   end;
end;

procedure TNeoAndroidMediaPlayerProvider.ReleasePlayer;
begin
If FPlayer = nil Then Exit;
try
   FPlayer.setOnPreparedListener(nil);
   FPlayer.setOnCompletionListener(nil);
   FPlayer.setOnErrorListener(nil);
   FPlayer.setOnSeekCompleteListener(nil);
   try
      FPlayer.setSurface(nil);
   except
   end;
   If FPlayer.isPlaying Then
      FPlayer.stop;
   FPlayer.reset;
   FPlayer.release;
finally
   FPlayer := nil;
   FPrepared := False;
   end;
end;

procedure TNeoAndroidMediaPlayerProvider.DestroyNativeUI;
var
   LParent : JViewGroup;
begin
If FTextureView <> nil Then
   begin
   FTextureView.setSurfaceTextureListener(nil);
   LParent := TJViewGroup.Wrap(FTextureView.getParent);
   If Assigned(LParent) Then
      LParent.removeView(FTextureView);
   FTextureView := nil;
   end;
ReleaseSurface;
If FClipHost <> nil Then
   begin
   LParent := TJViewGroup.Wrap(FClipHost.getParent);
   If Assigned(LParent) Then
      LParent.removeView(FClipHost);
   FClipHost := nil;
   end;
FSurfaceReady := False;
end;

procedure TNeoAndroidMediaPlayerProvider.ApplyDisplay;
begin
If (not FVideoMode) Or (FPlayer = nil) Or (not FSurfaceReady) Or (FSurface = nil) Then
   Exit;
try
   FPlayer.setSurface(FSurface);
except
end;
end;

procedure TNeoAndroidMediaPlayerProvider.TryStartPlayback;
begin
If not FPlayWhenReady Then Exit;
If FSource.URI = '' Then Exit;
If FPlayer = nil Then Exit;
If not FPrepared Then Exit;
If FVideoMode And (not FSurfaceReady) Then Exit;

FPlayWhenReady := False;
If ShouldRestartFromBeginning Then
   FPlayer.seekTo(0);
RequestAudioFocus;
FPlayer.start;
UpdateClockFromPlayer;
SetState(TNeoPlaybackState.psPlaying);
end;

procedure TNeoAndroidMediaPlayerProvider.RequestLayoutFromControl;
var
   LAbs : TRectF;
   LScale : Single;
begin
If (not FVideoMode) Or (FControl = nil) Then Exit;
LAbs := FControl.AbsoluteRect;
If (LAbs.Width <= 0) Or (LAbs.Height <= 0) Then Exit;
LScale := 1;
If FControl.PropScene <> nil Then
   LScale := FControl.PropScene.GetSceneScale;
UpdateContentBounds(LAbs, LAbs, LScale, FLastRotDeg);
end;

procedure TNeoAndroidMediaPlayerProvider.RequestAudioFocus;
var
   LMgr : JAudioManager;
begin
If FHasAudioFocus Then Exit;
If FFocusListener = nil Then
   FFocusListener := TAudioFocusListener.Create(Self);
LMgr := TJAudioManager.Wrap(TAndroidHelper.Context.getSystemService(TJContext.JavaClass.AUDIO_SERVICE));
If LMgr.requestAudioFocus(JAudioManager_OnAudioFocusChangeListener(FFocusListener),
      TJAudioManager.JavaClass.STREAM_MUSIC,
      TJAudioManager.JavaClass.AUDIOFOCUS_GAIN_TRANSIENT) =
   TJAudioManager.JavaClass.AUDIOFOCUS_REQUEST_GRANTED Then
   FHasAudioFocus := True;
end;

procedure TNeoAndroidMediaPlayerProvider.AbandonAudioFocus;
var
   LMgr : JAudioManager;
begin
If not FHasAudioFocus Then Exit;
If FFocusListener = nil Then Exit;
LMgr := TJAudioManager.Wrap(TAndroidHelper.Context.getSystemService(TJContext.JavaClass.AUDIO_SERVICE));
LMgr.abandonAudioFocus(JAudioManager_OnAudioFocusChangeListener(FFocusListener));
FHasAudioFocus := False;
end;

procedure TNeoAndroidMediaPlayerProvider.ApplySource;
var
   LURI  : String;
   LJuri : Jnet_Uri;
begin
EnsurePlayer;
FPrepared := False;
FPlayer.reset;
LURI := FSource.URI;
If LURI = '' Then Exit;
If LURI.StartsWith('content:', True) Then
   begin
   LJuri := StrToJURI(LURI);
   FPlayer.setDataSource(TAndroidHelper.Context, LJuri);
   end
Else If LURI.StartsWith('http://', True) Or LURI.StartsWith('https://', True) Then
   FPlayer.setDataSource(StringToJString(LURI))
Else
   begin
   If LURI.StartsWith('file://', True) Then
      begin
      LURI := Copy(LURI, 8, MaxInt);
      While LURI.StartsWith('//') Do
         Delete(LURI, 1, 1);
      end;
   FPlayer.setDataSource(StringToJString(LURI));
   end;
FPlayer.setLooping(False); { Loop tratado em onCompletion para OnEnded limpo }
ApplyVolume;
ApplyDisplay;
FPlayer.prepareAsync;
SetState(TNeoPlaybackState.psBuffering);
end;

procedure TNeoAndroidMediaPlayerProvider.ApplyVolume;
begin
If FPlayer <> nil Then
   FPlayer.setVolume(FVolume, FVolume);
end;

procedure TNeoAndroidMediaPlayerProvider.SetPlaybackSpeed(const aRate : Single);
begin
inherited SetPlaybackSpeed(aRate);
If FPlayer <> nil Then
   try
      If TJBuild_VERSION.JavaClass.SDK_INT >= 23 Then
         FPlayer.setPlaybackParams(FPlayer.getPlaybackParams.setSpeed(FSpeed));
   except
      end;
end;

procedure TNeoAndroidMediaPlayerProvider.SetSource(const aSource : TNeoMediaSource);
begin
{ Evita race com Stop assíncrono do base. }
RunInUIThreadSync(
   procedure
   begin
   AbandonAudioFocus;
   ReleasePlayer;
   FSource := aSource;
   FSource.URI := NormalizeMediaURI(aSource.URI);
   FDurationMs := 0;
   FPositionMs := 0;
   FPausedByLifecycle := False;
   FPlayWhenReady := False;
   If FSource.URI <> '' Then
      ApplySource
   Else
      SetState(TNeoPlaybackState.psStopped);
   end);
end;

procedure TNeoAndroidMediaPlayerProvider.Play;
begin
RunInUIThread(
   procedure
   begin
   If FSource.URI = '' Then Exit;
   FPlayWhenReady := True;
   If FPlayer = nil Then
      begin
      ApplySource;
      Exit;
      end;
   TryStartPlayback;
   end);
end;

procedure TNeoAndroidMediaPlayerProvider.Pause;
begin
RunInUIThread(
   procedure
   begin
   FPlayWhenReady := False;
   If (FPlayer <> nil) And FPlayer.isPlaying Then
      begin
      FPlayer.pause;
      UpdateClockFromPlayer;
      AbandonAudioFocus;
      SetState(TNeoPlaybackState.psPaused);
      end;
   end);
end;

procedure TNeoAndroidMediaPlayerProvider.Stop;
begin
RunInUIThreadSync(
   procedure
   begin
   AbandonAudioFocus;
   FPlayWhenReady := False;
   { Não libera o player — senão o próximo Play cai no prepareAsync e sai cedo. }
   If (FPlayer <> nil) And FPrepared Then
      begin
      If FPlayer.isPlaying Then
         FPlayer.pause;
      FPlayer.seekTo(0);
      end;
   FPositionMs := 0;
   SetState(TNeoPlaybackState.psStopped);
   end);
end;

procedure TNeoAndroidMediaPlayerProvider.Seek(const aPositionMs : Int64);
begin
RunInUIThread(
   procedure
   begin
   If FPlayer <> nil Then
      begin
      FPlayer.seekTo(Integer(aPositionMs));
      FPositionMs := aPositionMs;
      end;
   end);
end;

function TNeoAndroidMediaPlayerProvider.GetDuration : Int64;
begin
Result := FDurationMs;
end;

function TNeoAndroidMediaPlayerProvider.GetPosition : Int64;
begin
Result := FPositionMs;
end;

procedure TNeoAndroidMediaPlayerProvider.SetVolume(const aValue : Single);
begin
inherited SetVolume(aValue);
RunInUIThread(ApplyVolume);
end;

procedure TNeoAndroidMediaPlayerProvider.SetLoop(const aValue : Boolean);
begin
inherited SetLoop(aValue);
end;

procedure TNeoAndroidMediaPlayerProvider.Setup(const aControl : TNeoCoreControl);
begin
inherited Setup(aControl);
If not FVideoMode Then Exit;
RunInUIThread(
   procedure
   var
      LParams : JFrameLayout_LayoutParams;
   begin
   If FClipHost <> nil Then Exit;
   FClipHost := TJFrameLayout.JavaClass.init(TAndroidHelper.Activity);
   FClipHost.setClipChildren(True);
   FClipHost.setClickable(False);
   FClipHost.setFocusable(False);
   FTextureView := TJTextureView.JavaClass.init(TAndroidHelper.Activity);
   FTextureView.setClickable(False);
   FTextureView.setFocusable(False);
   FTextureView.setOpaque(True);
   If FTextureListener = nil Then
      FTextureListener := TVideoTextureListener.Create(Self);
   FTextureView.setSurfaceTextureListener(JTextureView_SurfaceTextureListener(FTextureListener));
   { SurfaceTexture já disponível (recreate / attach tardio). }
   If FTextureView.isAvailable Then
      begin
      ReleaseSurface;
      FSurface := TJSurface.JavaClass.init(FTextureView.getSurfaceTexture);
      FSurfaceReady := True;
      end;
   LParams := TJFrameLayout_LayoutParams.JavaClass.init(1, 1);
   FClipHost.addView(FTextureView, JViewGroup_LayoutParams(LParams));
   TNeoNativeLayerManager.AttachBackgroundView(Pointer(FClipHost));
   { Não forçar INVISIBLE: ShowMedia pode já ter Visible=True antes do Setup async. }
   If FWantNativeVisible Then
      FClipHost.setVisibility(TJView.JavaClass.VISIBLE)
   Else
      FClipHost.setVisibility(TJView.JavaClass.INVISIBLE);
   SyncCorners;
   RequestLayoutFromControl;
   ApplyDisplay;
   TryStartPlayback;
   end);
end;

procedure TNeoAndroidMediaPlayerProvider.SyncCorners;
begin
RunInUIThread(
   procedure
   var
      LRadius   : Single;
      LDrawable : JGradientDrawable;
      LScale    : Single;
   begin
   If FClipHost = nil Then Exit;
   LRadius := 0;
   If FControl is TNeoCoreShape Then
      LRadius := TNeoCoreShape(FControl).PropCornerRadius;
   LScale := 1;
   If (FControl <> nil) And (FControl.PropScene <> nil) Then
      LScale := FControl.PropScene.GetSceneScale;
   If LRadius > 0 Then
      begin
      LDrawable := TJGradientDrawable.JavaClass.init;
      LDrawable.setShape(TJGradientDrawable.JavaClass.RECTANGLE);
      LDrawable.setColor(TJColor.JavaClass.TRANSPARENT);
      LDrawable.setCornerRadius(LRadius * LScale);
      FClipHost.setBackground(LDrawable);
      FClipHost.setClipToOutline(True);
      end
   Else
      begin
      FClipHost.setBackground(nil);
      FClipHost.setClipToOutline(False);
      end;
   end);
end;

procedure TNeoAndroidMediaPlayerProvider.UpdateBounds(const aRect : TRectF; const aScale : Single);
begin
UpdateContentBounds(aRect, aRect, aScale, 0);
end;

procedure TNeoAndroidMediaPlayerProvider.UpdateContentBounds(const aClipRect, aContentRect : TRectF;
   const aScale : Single; const aContentRotationDeg : Integer);
var
   LScale : Single;
   LRadiusPx : Integer;
   LRadius : Single;
begin
If not FVideoMode Then Exit;
If FClipHost = nil Then Exit;
LScale := aScale;
If (FControl <> nil) And (FControl.PropScene <> nil) Then
   LScale := FControl.PropScene.GetSceneScale;
LRadius := 0;
If FControl is TNeoCoreShape Then
   LRadius := TNeoCoreShape(FControl).PropCornerRadius;
LRadiusPx := Max(0, Round(LRadius * LScale));
If aClipRect.EqualsTo(FLastClip) And aContentRect.EqualsTo(FLastContent) And
   (aContentRotationDeg = FLastRotDeg) And (LRadiusPx = FLastRadiusPx) Then Exit;
FLastClip     := aClipRect;
FLastContent  := aContentRect;
FLastRotDeg   := aContentRotationDeg;
FLastRadiusPx := LRadiusPx;
RunInUIThread(
   procedure
   var
      LHostParams : JViewGroup_LayoutParams;
      LChildParams : JFrameLayout_LayoutParams;
      LUIScale : Single;
      LRel : TRectF;
      LSW, LSH, LL, LT : Single;
      LRot : Integer;
   begin
   If FClipHost = nil Then Exit;
   LUIScale := aScale;
   If (FControl <> nil) And (FControl.PropScene <> nil) Then
      LUIScale := FControl.PropScene.GetSceneScale;
   FClipHost.setX(aClipRect.Left * LUIScale);
   FClipHost.setY(aClipRect.Top * LUIScale);
   LHostParams := FClipHost.getLayoutParams;
   If Assigned(LHostParams) Then
      begin
      LHostParams.width  := Max(1, Round(aClipRect.Width * LUIScale));
      LHostParams.height := Max(1, Round(aClipRect.Height * LUIScale));
      FClipHost.setLayoutParams(LHostParams);
      end;

   LRel := aContentRect;
   LRel.Offset(-aClipRect.Left, -aClipRect.Top);
   LRot := aContentRotationDeg Mod 360;
   If LRot < 0 Then Inc(LRot, 360);
   If (LRot = 90) Or (LRot = 270) Then
      begin
      LSW := LRel.Height;
      LSH := LRel.Width;
      end
   Else
      begin
      LSW := LRel.Width;
      LSH := LRel.Height;
      end;
   LL := LRel.CenterPoint.X - (LSW / 2);
   LT := LRel.CenterPoint.Y - (LSH / 2);

   If FTextureView <> nil Then
      begin
      LChildParams := TJFrameLayout_LayoutParams.JavaClass.init(
         Max(1, Round(LSW * LUIScale)), Max(1, Round(LSH * LUIScale)));
      LChildParams.leftMargin := Round(LL * LUIScale);
      LChildParams.topMargin  := Round(LT * LUIScale);
      FTextureView.setLayoutParams(JViewGroup_LayoutParams(LChildParams));
      FTextureView.setPivotX((LSW * LUIScale) / 2);
      FTextureView.setPivotY((LSH * LUIScale) / 2);
      FTextureView.setRotation(LRot);
      end;
   end);
SyncCorners;
end;

procedure TNeoAndroidMediaPlayerProvider.SetNativeVisible(const aVisible : Boolean);
begin
inherited SetNativeVisible(aVisible);
If not FVideoMode Then Exit;
RunInUIThread(
   procedure
   begin
   If FClipHost = nil Then Exit;
   If aVisible Then
      begin
      FClipHost.setVisibility(TJView.JavaClass.VISIBLE);
      RequestLayoutFromControl;
      ApplyDisplay;
      end
   Else
      FClipHost.setVisibility(TJView.JavaClass.INVISIBLE);
   end);
end;

procedure TNeoAndroidMediaPlayerProvider.BringNativeToFront;
begin
If FClipHost <> nil Then
   RunInUIThread(
      procedure
      begin
      TNeoNativeLayerManager.BringBackgroundToFront(Pointer(FClipHost));
      end);
end;

procedure TNeoAndroidMediaPlayerProvider.SendNativeToBack;
begin
If FClipHost <> nil Then
   RunInUIThread(
      procedure
      begin
      TNeoNativeLayerManager.SendBackgroundToBack(Pointer(FClipHost));
      end);
end;

{$ENDIF}

end.
