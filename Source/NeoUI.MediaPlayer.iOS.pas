unit NeoUI.MediaPlayer.iOS;

interface

{$IFDEF IOS}

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   Macapi.ObjectiveC,
   Macapi.Helpers,
   Macapi.ObjCRuntime,
   Macapi.Dispatch,
   iOSapi.Foundation,
   iOSapi.UIKit,
   iOSapi.QuartzCore,
   iOSapi.AVFoundation,
   iOSapi.AVFAudio,
   iOSapi.CoreMedia,
   iOSapi.CoreGraphics,
   FMX.Forms,
   FMX.Platform.iOS,
   NeoUI.MediaPlayer.Provider,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.Interfaces;

type
   TNeoiOSMediaPlayerProvider = class;

   TNeoIOSPlayerObserver = class(TOCLocal)
   strict private
      [Weak] FOwner : TNeoiOSMediaPlayerProvider;
   public
      constructor Create(aOwner : TNeoiOSMediaPlayerProvider);
      [MethodName('observeValueForKeyPath:ofObject:change:context:')]
      procedure observeValueForKeyPath(keyPath : NSString; ofObject : Pointer;
         change : NSDictionary; context : Pointer); cdecl;
   end;

   TNeoIOSEndObserver = class(TOCLocal)
   strict private
      [Weak] FOwner : TNeoiOSMediaPlayerProvider;
   public
      constructor Create(aOwner : TNeoiOSMediaPlayerProvider);
      procedure onItemEnded(aNotification : NSNotification); cdecl;
   end;

   TNeoiOSMediaPlayerProvider = class(TNeoMediaPlayerProvider, INeoNativeZOrderControl)
   private
      FPlayer       : AVPlayer;
      FPlayerItem   : AVPlayerItem;
      FPlayerLayer  : AVPlayerLayer;
      FView         : UIView;
      FContentView  : UIView;
      FObserver     : TNeoIOSPlayerObserver;
      FEndObserver  : TNeoIOSEndObserver;
      FLastClip     : TRectF;
      FLastContent  : TRectF;
      FLastRotDeg   : Integer;
      FLastRadius   : Single;
      FAudioSessionReady : Boolean;
      procedure EnsureView;
      procedure EnsureAudioSession;
      procedure AttachItem;
      procedure DetachObservers;
      procedure OnPlaybackEnded;
      procedure OnItemReady;
      procedure OnItemFailed;
      function  NormalizeURL(const aURI : String) : NSURL;
      procedure RunOnMain(const aProc : TProc);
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

{$IFDEF IOS}

uses
   NeoUI.NativeLayer;

{ TNeoIOSPlayerObserver }

constructor TNeoIOSPlayerObserver.Create(aOwner : TNeoiOSMediaPlayerProvider);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoIOSPlayerObserver.observeValueForKeyPath(keyPath : NSString; ofObject : Pointer;
   change : NSDictionary; context : Pointer);
var
   LStatus : NSInteger;
begin
If FOwner = nil Then Exit;
If (FOwner.FPlayerItem = nil) Or (ofObject <> (FOwner.FPlayerItem as ILocalObject).GetObjectID) Then
   Exit;
LStatus := FOwner.FPlayerItem.status;
If LStatus = AVPlayerItemStatusReadyToPlay Then
   FOwner.OnItemReady
Else If LStatus = AVPlayerItemStatusFailed Then
   FOwner.OnItemFailed;
end;

{ TNeoIOSEndObserver }

constructor TNeoIOSEndObserver.Create(aOwner : TNeoiOSMediaPlayerProvider);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoIOSEndObserver.onItemEnded(aNotification : NSNotification);
begin
If FOwner <> nil Then
   FOwner.OnPlaybackEnded;
end;

{ TNeoiOSMediaPlayerProvider }

destructor TNeoiOSMediaPlayerProvider.Destroy;
begin
Stop;
DetachObservers;
FreeAndNil(FObserver);
FreeAndNil(FEndObserver);
If FPlayerLayer <> nil Then
   FPlayerLayer.removeFromSuperlayer;
If FView <> nil Then
   FView.removeFromSuperview;
inherited Destroy;
end;

procedure TNeoiOSMediaPlayerProvider.RunOnMain(const aProc : TProc);
begin
If TThread.Current.ThreadID = MainThreadID Then
   begin
   If Assigned(aProc) Then
      aProc();
   end
Else
   TThread.Queue(nil,
      procedure
      begin
      If Assigned(aProc) Then
         aProc();
      end);
end;

function TNeoiOSMediaPlayerProvider.NormalizeURL(const aURI : String) : NSURL;
var
   LPath : String;
begin
If aURI = '' Then
   Exit(nil);
If aURI.StartsWith('http://', True) Or aURI.StartsWith('https://', True) Then
   Exit(TNSURL.URLWithString(StrToNSStr(aURI)));
If aURI.StartsWith('file://', True) Then
   begin
   LPath := Copy(aURI, 8, MaxInt);
   While LPath.StartsWith('//') Do
      Delete(LPath, 1, 1);
   If (Length(LPath) > 0) And (LPath[1] <> '/') Then
      LPath := '/' + LPath;
   Result := TNSURL.OCClass.fileURLWithPath(StrToNSStr(LPath));
   Exit;
   end;
{ Path local absoluto. }
Result := TNSURL.OCClass.fileURLWithPath(StrToNSStr(aURI));
end;

procedure TNeoiOSMediaPlayerProvider.EnsureAudioSession;
var
   LSession : AVAudioSession;
   LErr     : Pointer;
begin
If FAudioSessionReady Then Exit;
LSession := TAVAudioSession.OCClass.sharedInstance;
LErr := nil;
LSession.setCategory(AVAudioSessionCategoryPlayback, @LErr);
LSession.setActive(True, @LErr);
FAudioSessionReady := True;
end;

procedure TNeoiOSMediaPlayerProvider.EnsureView;
var
   LForm : TCommonCustomForm;
   LRoot : UIView;
begin
If not FVideoMode Then Exit;
If FView <> nil Then Exit;
If (FControl = nil) Or (FControl.PropScene = nil) Then Exit;
If not (FControl.PropScene.GetObject is TCommonCustomForm) Then Exit;
LForm := TCommonCustomForm(FControl.PropScene.GetObject);
If LForm = nil Then Exit;
LRoot := WindowHandleToPlatform(LForm.Handle).View;
If LRoot = nil Then Exit;
FView := TUIView.Alloc.initWithFrame(TCGRect.Make(0, 0, 1, 1));
FView.setBackgroundColor(TUIColor.clearColor);
FView.setClipsToBounds(True);
FView.setUserInteractionEnabled(False);
LRoot.addSubview(FView);
TNeoNativeLayerManager.AttachBackgroundView(Pointer(FView));
FContentView := TUIView.Alloc.initWithFrame(TCGRect.Make(0, 0, 1, 1));
FContentView.setBackgroundColor(TUIColor.clearColor);
FContentView.setUserInteractionEnabled(False);
FView.addSubview(FContentView);
FPlayerLayer := TAVPlayerLayer.layer;
FPlayerLayer.setVideoGravity(AVLayerVideoGravityResize);
FContentView.layer.addSublayer(FPlayerLayer);
FView.setHidden(True);
end;

procedure TNeoiOSMediaPlayerProvider.DetachObservers;
var
   LObj : NSObject;
begin
If (FPlayerItem <> nil) And (FObserver <> nil) Then
   begin
   LObj := TNSObject.Wrap((FObserver as ILocalObject).GetObjectID);
   try
      FPlayerItem.removeObserver(LObj, StrToNSStr('status'));
   except
   end;
   end;
If FEndObserver <> nil Then
   TNSNotificationCenter.defaultCenter.removeObserver((FEndObserver as ILocalObject).GetObjectID);
end;

procedure TNeoiOSMediaPlayerProvider.OnItemReady;
begin
RunOnMain(
   procedure
   var
      LSize : CGSize;
   begin
   If (FPlayerItem <> nil) And CMTIME_IS_NUMERIC(FPlayerItem.duration) Then
      FDurationMs := Round(CMTimeGetSeconds(FPlayerItem.duration) * 1000);
   If FPlayerItem <> nil Then
      begin
      LSize := FPlayerItem.presentationSize;
      If (LSize.width > 1) And (LSize.height > 1) Then
         SetVideoSize(Round(LSize.width), Round(LSize.height));
      end;
   SetState(TNeoPlaybackState.psStopped);
   If FAutoPlay Then
      Play;
   end);
end;

procedure TNeoiOSMediaPlayerProvider.OnItemFailed;
var
   LMsg : String;
begin
LMsg := 'AVPlayerItem failed to load media';
If (FPlayerItem <> nil) And (FPlayerItem.error <> nil) Then
   LMsg := NSStrToStr(FPlayerItem.error.localizedDescription);
RunOnMain(
   procedure
   begin
   NotifyError(LMsg);
   end);
end;

procedure TNeoiOSMediaPlayerProvider.OnPlaybackEnded;
begin
RunOnMain(
   procedure
   begin
   If FLoop And (FPlayer <> nil) Then
      begin
      FPlayer.seekToTime(kCMTimeZero);
      FPlayer.play;
      SetState(TNeoPlaybackState.psPlaying);
      end
   Else
      NotifyEnded;
   end);
end;

procedure TNeoiOSMediaPlayerProvider.AttachItem;
var
   LURL : NSURL;
   LObj : NSObject;
begin
DetachObservers;
If FSource.URI = '' Then Exit;
EnsureAudioSession;
LURL := NormalizeURL(FSource.URI);
If LURL = nil Then
   begin
   NotifyError('Invalid media URL');
   Exit;
   end;
If FPlayer = nil Then
   FPlayer := TAVPlayer.Alloc.init;
FPlayerItem := TAVPlayerItem.playerItemWithURL(LURL);
If FObserver = nil Then
   FObserver := TNeoIOSPlayerObserver.Create(Self);
If FEndObserver = nil Then
   FEndObserver := TNeoIOSEndObserver.Create(Self);
LObj := TNSObject.Wrap((FObserver as ILocalObject).GetObjectID);
FPlayerItem.addObserver(LObj, StrToNSStr('status'), NSKeyValueObservingOptionNew, nil);
TNSNotificationCenter.defaultCenter.addObserver((FEndObserver as ILocalObject).GetObjectID,
   sel_getUid('onItemEnded:'),
   AVPlayerItemDidPlayToEndTimeNotification,
   (FPlayerItem as ILocalObject).GetObjectID);
FPlayer.replaceCurrentItemWithPlayerItem(FPlayerItem);
If FPlayerLayer <> nil Then
   FPlayerLayer.setPlayer(FPlayer);
FPlayer.setVolume(FVolume);
SetState(TNeoPlaybackState.psBuffering);
end;

procedure TNeoiOSMediaPlayerProvider.SetSource(const aSource : TNeoMediaSource);
begin
inherited SetSource(aSource);
RunOnMain(
   procedure
   begin
   EnsureView;
   AttachItem;
   end);
end;

procedure TNeoiOSMediaPlayerProvider.Play;
begin
RunOnMain(
   procedure
   begin
   If FSource.URI = '' Then Exit;
   EnsureAudioSession;
   If (FPlayer = nil) Or (FPlayerItem = nil) Then
      AttachItem;
   If FPlayer = nil Then Exit;
   If ShouldRestartFromBeginning Then
      FPlayer.seekToTime(kCMTimeZero);
   FPlayer.play;
   SetState(TNeoPlaybackState.psPlaying);
   end);
end;

procedure TNeoiOSMediaPlayerProvider.Pause;
begin
RunOnMain(
   procedure
   begin
   If FPlayer <> nil Then
      begin
      FPlayer.pause;
      RefreshPlaybackClock;
      SetState(TNeoPlaybackState.psPaused);
      end;
   end);
end;

procedure TNeoiOSMediaPlayerProvider.Stop;
begin
RunOnMain(
   procedure
   begin
   { Mantém o item anexado para o próximo Play funcionar sem re-prepare. }
   If FPlayer <> nil Then
      begin
      FPlayer.pause;
      FPlayer.seekToTime(kCMTimeZero);
      end;
   FPositionMs := 0;
   SetState(TNeoPlaybackState.psStopped);
   end);
end;

procedure TNeoiOSMediaPlayerProvider.Seek(const aPositionMs : Int64);
begin
RunOnMain(
   procedure
   var
      LTime : CMTime;
   begin
   If FPlayer = nil Then Exit;
   LTime := CMTimeMake(aPositionMs, 1000);
   FPlayer.seekToTime(LTime);
   FPositionMs := aPositionMs;
   end);
end;

function TNeoiOSMediaPlayerProvider.GetDuration : Int64;
begin
Result := FDurationMs;
end;

function TNeoiOSMediaPlayerProvider.GetPosition : Int64;
begin
Result := FPositionMs;
end;

procedure TNeoiOSMediaPlayerProvider.RefreshPlaybackClock;
begin
If FPlayer <> nil Then
   FPositionMs := Round(CMTimeGetSeconds(FPlayer.currentTime) * 1000);
If (FPlayerItem <> nil) And CMTIME_IS_NUMERIC(FPlayerItem.duration) Then
   FDurationMs := Round(CMTimeGetSeconds(FPlayerItem.duration) * 1000);
end;

procedure TNeoiOSMediaPlayerProvider.SetVolume(const aValue : Single);
begin
inherited SetVolume(aValue);
If FPlayer <> nil Then
   FPlayer.setVolume(FVolume);
end;

procedure TNeoiOSMediaPlayerProvider.SetPlaybackSpeed(const aRate : Single);
begin
inherited SetPlaybackSpeed(aRate);
If (FPlayer <> nil) and (FState = TNeoPlaybackState.psPlaying) Then
   FPlayer.setRate(FSpeed);
end;

procedure TNeoiOSMediaPlayerProvider.Setup(const aControl : TNeoCoreControl);
begin
inherited Setup(aControl);
EnsureView;
EnsureAudioSession;
end;

procedure TNeoiOSMediaPlayerProvider.UpdateBounds(const aRect : TRectF; const aScale : Single);
begin
UpdateContentBounds(aRect, aRect, aScale, 0);
end;

procedure TNeoiOSMediaPlayerProvider.UpdateContentBounds(const aClipRect, aContentRect : TRectF;
   const aScale : Single; const aContentRotationDeg : Integer);
var
   LScale : Single;
   LRel : TRectF;
   LSW, LSH, LL, LT : Single;
   LRot : Integer;
   LRad : Single;
   LCorner : Single;
begin
If not FVideoMode Then Exit;
EnsureView;
If FView = nil Then Exit;
LCorner := 0;
If FControl is TNeoCoreShape Then
   LCorner := TNeoCoreShape(FControl).PropCornerRadius;
If aClipRect.EqualsTo(FLastClip) And aContentRect.EqualsTo(FLastContent) And
   (aContentRotationDeg = FLastRotDeg) And SameValue(LCorner, FLastRadius) Then Exit;
FLastClip    := aClipRect;
FLastContent := aContentRect;
FLastRotDeg  := aContentRotationDeg;
FLastRadius  := LCorner;
LScale := aScale;
If (FControl <> nil) And (FControl.PropScene <> nil) Then
   LScale := FControl.PropScene.GetSceneScale;
FView.setFrame(TCGRect.Make(
   aClipRect.Left * LScale,
   aClipRect.Top * LScale,
   Max(1, aClipRect.Width * LScale),
   Max(1, aClipRect.Height * LScale)));
FView.setClipsToBounds(True);
FView.layer.setCornerRadius(LCorner * LScale);
FView.layer.setMasksToBounds(True);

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

If FContentView <> nil Then
   begin
   FContentView.setBounds(TCGRect.Make(0, 0, Max(1, LSW * LScale), Max(1, LSH * LScale)));
   FContentView.setCenter(CGPointMake(
      (LL + LSW / 2) * LScale,
      (LT + LSH / 2) * LScale));
   LRad := LRot * Pi / 180;
   FContentView.setTransform(CGAffineTransformMakeRotation(LRad));
   If FPlayerLayer <> nil Then
      FPlayerLayer.setFrame(FContentView.bounds);
   end;
end;

procedure TNeoiOSMediaPlayerProvider.SetNativeVisible(const aVisible : Boolean);
begin
inherited SetNativeVisible(aVisible);
If FView <> nil Then
   FView.setHidden(not aVisible);
end;

procedure TNeoiOSMediaPlayerProvider.BringNativeToFront;
begin
If FView <> nil Then
   TNeoNativeLayerManager.BringBackgroundToFront(Pointer(FView));
end;

procedure TNeoiOSMediaPlayerProvider.SendNativeToBack;
begin
If FView <> nil Then
   TNeoNativeLayerManager.SendBackgroundToBack(Pointer(FView));
end;

{$ENDIF}

end.
