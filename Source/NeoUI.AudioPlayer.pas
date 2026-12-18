unit NeoUI.AudioPlayer;

interface

{$SCOPEDENUMS ON}

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Skia,
   NeoUI.CoreControl,
   NeoUI.MediaPlayer.Provider,
   NeoUI.Interfaces;

type
   TNeoAudioPlayer = class;

   INeoDSLAudioPlayer = interface
      ['{C0E1002F-5A10-4E21-9B01-00000000002F}']
      function Source(const aURI : String) : TNeoAudioPlayer;
      function AutoPlay(const aValue : Boolean = True) : TNeoAudioPlayer;
      function Loop(const aValue : Boolean = True) : TNeoAudioPlayer;
      function Volume(const aValue : Single) : TNeoAudioPlayer;
   End;

   TNeoAudioPlayer = class(TNeoCoreControl, INeoNativeVisibility, INeoDSLAudioPlayer)
   private
      FProvider : TNeoMediaPlayerProvider;
      procedure EnsureProvider;
   protected
      procedure PaintBackground(const aCanvas : ISkCanvas); override;
      procedure PaintForeground(const aCanvas : ISkCanvas); override;
      procedure Resize; override;
      procedure DoAbsoluteChanged; override;
   public
      constructor Create; override;
      destructor  Destroy; override;
      procedure SetNativeVisible(const aVisible : Boolean);
      function  Source(const aURI : String) : TNeoAudioPlayer;
      function  AutoPlay(const aValue : Boolean = True) : TNeoAudioPlayer;
      function  Loop(const aValue : Boolean = True) : TNeoAudioPlayer;
      function  Volume(const aValue : Single) : TNeoAudioPlayer;
      function  PlaybackSpeed(const aValue : Single) : TNeoAudioPlayer;
      function  GetPlaybackSpeed : Single;
      function  OnStateChanged(const aProc : TProc<TNeoPlaybackState>) : TNeoAudioPlayer;
      function  OnProgress(const aProc : TProc<Int64, Int64>) : TNeoAudioPlayer;
      function  OnError(const aProc : TProc<String>) : TNeoAudioPlayer;
      function  OnEnded(const aProc : TProc) : TNeoAudioPlayer;
      procedure Play;
      procedure Pause;
      procedure Stop;
      procedure Seek(const aPositionMs : Int64);
      function  GetDuration : Int64;
      function  GetPosition : Int64;
      function  GetState : TNeoPlaybackState;
   end;

   TNeoMediaPlayerFacade = class(TInterfacedObject, INeoMediaPlayer)
   private
      FProvider : TNeoMediaPlayerProvider;
      procedure EnsureProvider;
   public
      constructor Create;
      destructor  Destroy; override;
      function Source(const aURI : String) : INeoMediaPlayer;
      function AutoPlay(const aValue : Boolean) : INeoMediaPlayer;
      function Loop(const aValue : Boolean) : INeoMediaPlayer;
      function Volume(const aValue : Single) : INeoMediaPlayer;
      function PlaybackSpeed(const aValue : Single) : INeoMediaPlayer;
      function GetPlaybackSpeed : Single;
      function OnStateChanged(const aProc : TProc<TNeoPlaybackState>) : INeoMediaPlayer;
      function OnProgress(const aProc : TProc<Int64, Int64>) : INeoMediaPlayer;
      function OnError(const aProc : TProc<String>) : INeoMediaPlayer;
      function OnEnded(const aProc : TProc) : INeoMediaPlayer;
      procedure Play;
      procedure Pause;
      procedure Stop;
      procedure Seek(const aPositionMs : Int64);
      function  GetDuration : Int64;
      function  GetPosition : Int64;
      function  GetState : TNeoPlaybackState;
   end;

implementation

{ TNeoAudioPlayer }

constructor TNeoAudioPlayer.Create;
begin
inherited Create;
PropVisible := False;
PropHitTest := False;
EnsureProvider;
end;

destructor TNeoAudioPlayer.Destroy;
begin
If Assigned(FProvider) Then
   FProvider.Free;
inherited Destroy;
end;

procedure TNeoAudioPlayer.EnsureProvider;
begin
If FProvider = nil Then
   begin
      FProvider := CreateNeoMediaPlayerProvider(False);
      FProvider.Setup(Self);
   end;
end;

procedure TNeoAudioPlayer.PaintBackground(const aCanvas : ISkCanvas);
begin
end;

procedure TNeoAudioPlayer.PaintForeground(const aCanvas : ISkCanvas);
begin
end;

procedure TNeoAudioPlayer.Resize;
begin
inherited Resize;
If Assigned(FProvider) And (PropScene <> nil) Then
   FProvider.UpdateBounds(AbsoluteRect, PropScene.GetSceneScale);
end;

procedure TNeoAudioPlayer.DoAbsoluteChanged;
begin
inherited DoAbsoluteChanged;
If Assigned(FProvider) And (PropScene <> nil) Then
   FProvider.UpdateBounds(AbsoluteRect, PropScene.GetSceneScale);
end;

procedure TNeoAudioPlayer.SetNativeVisible(const aVisible : Boolean);
begin
{ Engine invisível por padrão; lifecycle pausa/retoma via provider. }
If Assigned(FProvider) Then
   FProvider.SetNativeVisible(aVisible);
end;

function TNeoAudioPlayer.Source(const aURI : String) : TNeoAudioPlayer;
begin
EnsureProvider;
FProvider.SetSource(TNeoMediaSource.FromPath(aURI));
Result := Self;
end;

function TNeoAudioPlayer.AutoPlay(const aValue : Boolean) : TNeoAudioPlayer;
begin
EnsureProvider;
FProvider.SetAutoPlay(aValue);
Result := Self;
end;

function TNeoAudioPlayer.Loop(const aValue : Boolean) : TNeoAudioPlayer;
begin
EnsureProvider;
FProvider.SetLoop(aValue);
Result := Self;
end;

function TNeoAudioPlayer.Volume(const aValue : Single) : TNeoAudioPlayer;
begin
EnsureProvider;
FProvider.SetVolume(aValue);
Result := Self;
end;

function TNeoAudioPlayer.PlaybackSpeed(const aValue : Single) : TNeoAudioPlayer;
begin
EnsureProvider;
FProvider.SetPlaybackSpeed(aValue);
Result := Self;
end;

function TNeoAudioPlayer.GetPlaybackSpeed : Single;
begin
EnsureProvider;
Result := FProvider.Speed;
end;

function TNeoAudioPlayer.OnStateChanged(const aProc : TProc<TNeoPlaybackState>) : TNeoAudioPlayer;
begin
EnsureProvider;
FProvider.OnStateChanged := aProc;
Result := Self;
end;

function TNeoAudioPlayer.OnProgress(const aProc : TProc<Int64, Int64>) : TNeoAudioPlayer;
begin
EnsureProvider;
FProvider.OnProgress := aProc;
Result := Self;
end;

function TNeoAudioPlayer.OnError(const aProc : TProc<String>) : TNeoAudioPlayer;
begin
EnsureProvider;
FProvider.OnError := aProc;
Result := Self;
end;

function TNeoAudioPlayer.OnEnded(const aProc : TProc) : TNeoAudioPlayer;
begin
EnsureProvider;
FProvider.OnEnded := aProc;
Result := Self;
end;

procedure TNeoAudioPlayer.Play;
begin
EnsureProvider;
FProvider.Play;
end;

procedure TNeoAudioPlayer.Pause;
begin
EnsureProvider;
FProvider.Pause;
end;

procedure TNeoAudioPlayer.Stop;
begin
EnsureProvider;
FProvider.Stop;
end;

procedure TNeoAudioPlayer.Seek(const aPositionMs : Int64);
begin
EnsureProvider;
FProvider.Seek(aPositionMs);
end;

function TNeoAudioPlayer.GetDuration : Int64;
begin
EnsureProvider;
Result := FProvider.GetDuration;
end;

function TNeoAudioPlayer.GetPosition : Int64;
begin
EnsureProvider;
Result := FProvider.GetPosition;
end;

function TNeoAudioPlayer.GetState : TNeoPlaybackState;
begin
EnsureProvider;
Result := FProvider.GetState;
end;

{ TNeoMediaPlayerFacade }

constructor TNeoMediaPlayerFacade.Create;
begin
inherited Create;
FProvider := CreateNeoMediaPlayerProvider(False);
end;

destructor TNeoMediaPlayerFacade.Destroy;
begin
If Assigned(FProvider) Then
   FProvider.Free;
inherited Destroy;
end;

procedure TNeoMediaPlayerFacade.EnsureProvider;
begin
If FProvider = nil Then
   FProvider := CreateNeoMediaPlayerProvider(False);
end;

function TNeoMediaPlayerFacade.Source(const aURI : String) : INeoMediaPlayer;
begin
EnsureProvider;
FProvider.SetSource(TNeoMediaSource.FromPath(aURI));
Result := Self;
end;

function TNeoMediaPlayerFacade.AutoPlay(const aValue : Boolean) : INeoMediaPlayer;
begin
EnsureProvider;
FProvider.SetAutoPlay(aValue);
Result := Self;
end;

function TNeoMediaPlayerFacade.Loop(const aValue : Boolean) : INeoMediaPlayer;
begin
EnsureProvider;
FProvider.SetLoop(aValue);
Result := Self;
end;

function TNeoMediaPlayerFacade.Volume(const aValue : Single) : INeoMediaPlayer;
begin
EnsureProvider;
FProvider.SetVolume(aValue);
Result := Self;
end;

function TNeoMediaPlayerFacade.PlaybackSpeed(const aValue : Single) : INeoMediaPlayer;
begin
EnsureProvider;
FProvider.SetPlaybackSpeed(aValue);
Result := Self;
end;

function TNeoMediaPlayerFacade.GetPlaybackSpeed : Single;
begin
EnsureProvider;
Result := FProvider.Speed;
end;

function TNeoMediaPlayerFacade.OnStateChanged(const aProc : TProc<TNeoPlaybackState>) : INeoMediaPlayer;
begin
EnsureProvider;
FProvider.OnStateChanged := aProc;
Result := Self;
end;

function TNeoMediaPlayerFacade.OnProgress(const aProc : TProc<Int64, Int64>) : INeoMediaPlayer;
begin
EnsureProvider;
FProvider.OnProgress := aProc;
Result := Self;
end;

function TNeoMediaPlayerFacade.OnError(const aProc : TProc<String>) : INeoMediaPlayer;
begin
EnsureProvider;
FProvider.OnError := aProc;
Result := Self;
end;

function TNeoMediaPlayerFacade.OnEnded(const aProc : TProc) : INeoMediaPlayer;
begin
EnsureProvider;
FProvider.OnEnded := aProc;
Result := Self;
end;

procedure TNeoMediaPlayerFacade.Play;
begin
EnsureProvider;
FProvider.Play;
end;

procedure TNeoMediaPlayerFacade.Pause;
begin
EnsureProvider;
FProvider.Pause;
end;

procedure TNeoMediaPlayerFacade.Stop;
begin
EnsureProvider;
FProvider.Stop;
end;

procedure TNeoMediaPlayerFacade.Seek(const aPositionMs : Int64);
begin
EnsureProvider;
FProvider.Seek(aPositionMs);
end;

function TNeoMediaPlayerFacade.GetDuration : Int64;
begin
EnsureProvider;
Result := FProvider.GetDuration;
end;

function TNeoMediaPlayerFacade.GetPosition : Int64;
begin
EnsureProvider;
Result := FProvider.GetPosition;
end;

function TNeoMediaPlayerFacade.GetState : TNeoPlaybackState;
begin
EnsureProvider;
Result := FProvider.GetState;
end;

end.
