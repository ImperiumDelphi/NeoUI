unit NeoUI.MediaControl;

interface

{$SCOPEDENUMS ON}

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Generics.Collections,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase,
   NeoUI.Objects,
   NeoUI.Buttons,
   NeoUI.WaitWidget,
   NeoUI.Interfaces,
   NeoUI.VideoPlayer,
   NeoUI.AudioPlayer;

type
   TNeoMediaControl = class;
   TNeoMediaButtonsStyleBuilder = class;
   TNeoMediaButtonStyleBuilder  = class;

   TNeoMediaButtonStyle = record
      Size            : Single;
      CornerRadius    : Single;
      IconSize        : Single;
      BgColor         : TAlphaColor;
      BorderColor     : TAlphaColor;
      IconColor       : TAlphaColor;
      BorderThickness : Single;
      UseCircle       : Boolean;
      class function DefaultStyle : TNeoMediaButtonStyle; static;
      class function AccentPlay   : TNeoMediaButtonStyle; static;
   end;

   TNeoMediaButtonStyleSlot = record
      Style       : TNeoMediaButtonStyle;
      HasOverride : Boolean;
   end;

   { ---- Defaults (ButtonsStyle) ---- }

   TNeoMediaButtonsBgBuilder = class
   private
      [Weak] FParent : TNeoMediaButtonsStyleBuilder;
   public
      constructor Create(aParent : TNeoMediaButtonsStyleBuilder);
      function Color(const aValue : TAlphaColor) : TNeoMediaButtonsBgBuilder;
      function Done : TNeoMediaButtonsStyleBuilder;
   end;

   TNeoMediaButtonsBorderBuilder = class
   private
      [Weak] FParent : TNeoMediaButtonsStyleBuilder;
   public
      constructor Create(aParent : TNeoMediaButtonsStyleBuilder);
      function Color(const aValue : TAlphaColor) : TNeoMediaButtonsBorderBuilder;
      function Width(const aValue : Single) : TNeoMediaButtonsBorderBuilder;
      function None : TNeoMediaButtonsBorderBuilder;
      function Done : TNeoMediaButtonsStyleBuilder;
   end;

   TNeoMediaButtonsIconBuilder = class
   private
      [Weak] FParent : TNeoMediaButtonsStyleBuilder;
   public
      constructor Create(aParent : TNeoMediaButtonsStyleBuilder);
      function Color(const aValue : TAlphaColor) : TNeoMediaButtonsIconBuilder;
      function Size(const aValue : Single) : TNeoMediaButtonsIconBuilder;
      function Done : TNeoMediaButtonsStyleBuilder;
   end;

   TNeoMediaButtonsStyleBuilder = class
   private
      [Weak] FOwner : TNeoMediaControl;
   public
      constructor Create(aOwner : TNeoMediaControl);
      function Size(const aValue : Single) : TNeoMediaButtonsStyleBuilder;
      function Circle : TNeoMediaButtonsStyleBuilder;
      function Rounded(const aValue : Single) : TNeoMediaButtonsStyleBuilder;
      function Gap(const aValue : Single) : TNeoMediaButtonsStyleBuilder;
      function Background : TNeoMediaButtonsBgBuilder;
      function Border : TNeoMediaButtonsBorderBuilder;
      function Icon : TNeoMediaButtonsIconBuilder;
      function Done : TNeoMediaControl;
   end;

   { ---- Per-button (ButtonStyle) ---- }

   TNeoMediaOneBgBuilder = class
   private
      [Weak] FParent : TNeoMediaButtonStyleBuilder;
   public
      constructor Create(aParent : TNeoMediaButtonStyleBuilder);
      function Color(const aValue : TAlphaColor) : TNeoMediaOneBgBuilder;
      function Done : TNeoMediaButtonStyleBuilder;
   end;

   TNeoMediaOneBorderBuilder = class
   private
      [Weak] FParent : TNeoMediaButtonStyleBuilder;
   public
      constructor Create(aParent : TNeoMediaButtonStyleBuilder);
      function Color(const aValue : TAlphaColor) : TNeoMediaOneBorderBuilder;
      function Width(const aValue : Single) : TNeoMediaOneBorderBuilder;
      function None : TNeoMediaOneBorderBuilder;
      function Done : TNeoMediaButtonStyleBuilder;
   end;

   TNeoMediaOneIconBuilder = class
   private
      [Weak] FParent : TNeoMediaButtonStyleBuilder;
   public
      constructor Create(aParent : TNeoMediaButtonStyleBuilder);
      function Color(const aValue : TAlphaColor) : TNeoMediaOneIconBuilder;
      function Size(const aValue : Single) : TNeoMediaOneIconBuilder;
      function Done : TNeoMediaButtonStyleBuilder;
   end;

   TNeoMediaButtonStyleBuilder = class
   private
      [Weak] FOwner : TNeoMediaControl;
      FButton : TNeoMediaButton;
   public
      constructor Create(aOwner : TNeoMediaControl; const aButton : TNeoMediaButton);
      function Size(const aValue : Single) : TNeoMediaButtonStyleBuilder;
      function Circle : TNeoMediaButtonStyleBuilder;
      function Rounded(const aValue : Single) : TNeoMediaButtonStyleBuilder;
      function Background : TNeoMediaOneBgBuilder;
      function Border : TNeoMediaOneBorderBuilder;
      function Icon : TNeoMediaOneIconBuilder;
      function Done : TNeoMediaControl;
   end;

   TNeoMediaOrientationPicker<T> = Record
   Private
      FApply : TProc<TNeoMediaControlOrientation>;
      FBack  : T;
      Function Pick(Const aValue : TNeoMediaControlOrientation) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoMediaControlOrientation>; Const aBack : T) : TNeoMediaOrientationPicker<T>; Static;
      Function Horizontal : T;
      Function Vertical   : T;
   End;

   TNeoPlaybackStatePicker<T> = Record
   Private
      FApply : TProc<TNeoPlaybackState>;
      FBack  : T;
      Function Pick(Const aValue : TNeoPlaybackState) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoPlaybackState>; Const aBack : T) : TNeoPlaybackStatePicker<T>; Static;
      Function Stopped   : T;
      Function Buffering : T;
      Function Playing   : T;
      Function Paused    : T;
      Function Ended     : T;
      Function Error     : T;
   End;

   TNeoMediaButtonsBuilder = Class
   Private
      FOwner : TNeoMediaControl;
      FList  : TList<TNeoMediaButton>;
   Public
      Constructor Create(aOwner : TNeoMediaControl);
      Destructor  Destroy; Override;
      Function Play        : TNeoMediaButtonsBuilder;
      Function Pause       : TNeoMediaButtonsBuilder;
      Function Stop        : TNeoMediaButtonsBuilder;
      Function RecordBtn   : TNeoMediaButtonsBuilder;
      Function SkipBack    : TNeoMediaButtonsBuilder;
      Function SkipForward : TNeoMediaButtonsBuilder;
      Function Done        : TNeoMediaControl;
   End;

   TNeoMediaButtonStylePicker = Record
   Private
      FOwner : TNeoMediaControl;
   Public
      Class Function Create(aOwner : TNeoMediaControl) : TNeoMediaButtonStylePicker; Static;
      Function Play        : TNeoMediaButtonStyleBuilder;
      Function Pause       : TNeoMediaButtonStyleBuilder;
      Function Stop        : TNeoMediaButtonStyleBuilder;
      Function RecordBtn   : TNeoMediaButtonStyleBuilder;
      Function SkipBack    : TNeoMediaButtonStyleBuilder;
      Function SkipForward : TNeoMediaButtonStyleBuilder;
   End;

   INeoDSLMediaControl = interface
      ['{C0E1003D-5A10-4E21-9B01-00000000003D}']
      function Radius(const aValue : Single) : TNeoMediaControl; overload;
      function Radius(const aTL, aTR, aBR, aBL : Single) : TNeoMediaControl; overload;
      function Radius(const aRadius : TNeoRadius) : TNeoMediaControl; overload;
      function UseTheme(const aValue : Boolean) : TNeoMediaControl;
      Function Buttons : TNeoMediaButtonsBuilder;
      function ShowPlay(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowPause(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowStop(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowRecord(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowSkipBack(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowSkipForward(const aValue : Boolean = True) : TNeoMediaControl;
      Function Orientation : TNeoMediaOrientationPicker<TNeoMediaControl>;
      function WaveArea(const aValue : Boolean = True) : TNeoMediaControl;
      function WaveActive(const aValue : Boolean = True) : TNeoMediaControl;
      function ButtonGap(const aValue : Single) : TNeoMediaControl;
      function ContentPadding(const aLeft, aTop, aRight, aBottom : Single) : TNeoMediaControl; overload;
      function ContentPadding(const aValue : Single) : TNeoMediaControl; overload;
      function AutoWidth(const aValue : Boolean = True) : TNeoMediaControl;
      function AutoHeight(const aValue : Boolean = True) : TNeoMediaControl;
      function ButtonsStyle : TNeoMediaButtonsStyleBuilder;
      Function ButtonStyle : TNeoMediaButtonStylePicker;
      function Bind(const aPlayer : TNeoVideoPlayer) : TNeoMediaControl; overload;
      function Bind(const aPlayer : TNeoAudioPlayer) : TNeoMediaControl; overload;
      function Bind(const aPlayer : INeoMediaPlayer) : TNeoMediaControl; overload;
   End;

   TNeoMediaControl = class(TNeoWidget, INeoDSLMediaControl)
   private
      FOrder           : TList<TNeoMediaButton>;
      FOrientation     : TNeoMediaControlOrientation;
      FShowWave        : Boolean;
      FWaveActive      : Boolean;
      FButtonVis       : array[TNeoMediaButton] of Boolean;
      FIcons           : array[TNeoMediaButton] of TNeoIconButton;
      FOnPlay          : TProc;
      FOnPause         : TProc;
      FOnStop          : TProc;
      FOnRecord        : TProc;
      FOnSkipBack      : TProc;
      FOnSkipForward   : TProc;
      FWaveWidget      : TNeoWaitWidget;
      FDefaultStyle    : TNeoMediaButtonStyle;
      FOverrides       : array[TNeoMediaButton] of TNeoMediaButtonStyleSlot;
      FButtonGap       : Single;
      FPadL, FPadT, FPadR, FPadB : Single;
      FPlaying         : Boolean;
      FAwaitingStart   : Boolean; { Play otimista ate TNeoPlaybackState.psPlaying; Stopped externo zera o icone }
      procedure EnsureButtons;
      procedure EnsureWave;
      function  ContentCrossSize : Single;
      function  ResolveButtonSize(const aStyle : TNeoMediaButtonStyle) : Single;
      procedure ApplyStyleTo(const aIcon : TNeoIconButton; const aStyle : TNeoMediaButtonStyle);
      procedure ApplyTransportAlign(const aChild : TNeoCoreControl; const aSize : Single;
         const aTrailingGap : Boolean);
      procedure FinalizeTrailingGaps;
      procedure SyncStyles;
      procedure SyncStyle(const aButton : TNeoMediaButton);
      procedure SyncChildren;
      procedure SyncPlayPauseIcon;
      procedure SetButtonVisible(const aButton : TNeoMediaButton; const aVisible : Boolean);
      procedure ButtonClicked(Sender : TObject);
      function  IconForButton(const aButton : TNeoMediaButton) : String;
      function  EffectiveStyle(const aButton : TNeoMediaButton) : TNeoMediaButtonStyle;
      procedure SyncPlayPauseFromState(const aState : TNeoPlaybackState);
      procedure SyncHostPadding;
   protected
      procedure DoAlign; override;
   public
      constructor Create; override;
      destructor  Destroy; override;

      function Background : TNeoBackgroundBuilder<TNeoMediaControl>;
      function Shadow     : TNeoShadowBuilder<TNeoMediaControl>;
      function Theme      : TNeoThemeDefBuilder<TNeoMediaControl>; overload;
      function Theme(const aName : String) : TNeoMediaControl; overload;
      function Radius(const aValue : Single) : TNeoMediaControl; overload;
      function Radius(const aTL, aTR, aBR, aBL : Single) : TNeoMediaControl; overload;
      function Radius(const aRadius : TNeoRadius) : TNeoMediaControl; overload;
      function UseTheme(const aValue : Boolean) : TNeoMediaControl;

      { Play/Pause e um unico botao (icone alterna). ShowPause = ShowPlay. }
      Function Buttons : TNeoMediaButtonsBuilder;
      function ShowPlay(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowPause(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowStop(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowRecord(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowSkipBack(const aValue : Boolean = True) : TNeoMediaControl;
      function ShowSkipForward(const aValue : Boolean = True) : TNeoMediaControl;

      Function Orientation : TNeoMediaOrientationPicker<TNeoMediaControl>;
      function WaveArea(const aValue : Boolean = True) : TNeoMediaControl;
      function WaveActive(const aValue : Boolean = True) : TNeoMediaControl;
      function ButtonGap(const aValue : Single) : TNeoMediaControl;
      function ContentPadding(const aLeft, aTop, aRight, aBottom : Single) : TNeoMediaControl; overload;
      function ContentPadding(const aValue : Single) : TNeoMediaControl; overload;
      function AutoWidth(const aValue : Boolean = True) : TNeoMediaControl; reintroduce;
      function AutoHeight(const aValue : Boolean = True) : TNeoMediaControl; reintroduce;
      function ButtonsStyle : TNeoMediaButtonsStyleBuilder;
      Function ButtonStyle : TNeoMediaButtonStylePicker;

      function OnPlay(const aProc : TProc) : TNeoMediaControl;
      function OnPause(const aProc : TProc) : TNeoMediaControl;
      function OnStop(const aProc : TProc) : TNeoMediaControl;
      function OnRecord(const aProc : TProc) : TNeoMediaControl;
      function OnSkipBack(const aProc : TProc) : TNeoMediaControl;
      function OnSkipForward(const aProc : TProc) : TNeoMediaControl;
      function Bind(const aPlayer : TNeoVideoPlayer) : TNeoMediaControl; overload;
      function Bind(const aPlayer : TNeoAudioPlayer) : TNeoMediaControl; overload;
      function Bind(const aPlayer : INeoMediaPlayer) : TNeoMediaControl; overload;
      { Zera toggle Play/Pause (ex.: troca de midia no carousel). }
      function ResetPlayState : TNeoMediaControl;
      { Atualiza icone Play/Pause a partir do estado do player (para handlers compostos). }
      Procedure SetPlaybackState(const aState : TNeoPlaybackState);
      Function  PlaybackState : TNeoPlaybackStatePicker<TNeoMediaControl>;
      function Done : TNeoMediaControl;
   end;

implementation

{ TNeoMediaButtonStyle }

class function TNeoMediaButtonStyle.DefaultStyle : TNeoMediaButtonStyle;
begin
Result.Size            := 44;
Result.UseCircle       := True;
Result.CornerRadius    := 22;
Result.IconSize        := 0;
Result.BgColor         := $FFFFFFFF;
Result.BorderColor     := TAlphaColors.Null;
Result.BorderThickness := 0;
Result.IconColor       := $FF4A5568;
end;

class function TNeoMediaButtonStyle.AccentPlay : TNeoMediaButtonStyle;
begin
Result := DefaultStyle;
Result.Size         := 52;
Result.CornerRadius := 26;
Result.BgColor      := $FF2B6CB0;
Result.IconColor    := $FFFFFFFF;
end;

{ TNeoMediaButtonsBgBuilder }

constructor TNeoMediaButtonsBgBuilder.Create(aParent : TNeoMediaButtonsStyleBuilder);
begin
inherited Create;
FParent := aParent;
end;

function TNeoMediaButtonsBgBuilder.Color(const aValue : TAlphaColor) : TNeoMediaButtonsBgBuilder;
begin
FParent.FOwner.FDefaultStyle.BgColor := aValue;
Result := Self;
end;

function TNeoMediaButtonsBgBuilder.Done : TNeoMediaButtonsStyleBuilder;
begin
Result := FParent;
end;

{ TNeoMediaButtonsBorderBuilder }

constructor TNeoMediaButtonsBorderBuilder.Create(aParent : TNeoMediaButtonsStyleBuilder);
begin
inherited Create;
FParent := aParent;
end;

function TNeoMediaButtonsBorderBuilder.Color(const aValue : TAlphaColor) : TNeoMediaButtonsBorderBuilder;
begin
FParent.FOwner.FDefaultStyle.BorderColor := aValue;
Result := Self;
end;

function TNeoMediaButtonsBorderBuilder.Width(const aValue : Single) : TNeoMediaButtonsBorderBuilder;
begin
FParent.FOwner.FDefaultStyle.BorderThickness := aValue;
Result := Self;
end;

function TNeoMediaButtonsBorderBuilder.None : TNeoMediaButtonsBorderBuilder;
begin
FParent.FOwner.FDefaultStyle.BorderThickness := 0;
FParent.FOwner.FDefaultStyle.BorderColor := TAlphaColors.Null;
Result := Self;
end;

function TNeoMediaButtonsBorderBuilder.Done : TNeoMediaButtonsStyleBuilder;
begin
Result := FParent;
end;

{ TNeoMediaButtonsIconBuilder }

constructor TNeoMediaButtonsIconBuilder.Create(aParent : TNeoMediaButtonsStyleBuilder);
begin
inherited Create;
FParent := aParent;
end;

function TNeoMediaButtonsIconBuilder.Color(const aValue : TAlphaColor) : TNeoMediaButtonsIconBuilder;
begin
FParent.FOwner.FDefaultStyle.IconColor := aValue;
Result := Self;
end;

function TNeoMediaButtonsIconBuilder.Size(const aValue : Single) : TNeoMediaButtonsIconBuilder;
begin
FParent.FOwner.FDefaultStyle.IconSize := aValue;
Result := Self;
end;

function TNeoMediaButtonsIconBuilder.Done : TNeoMediaButtonsStyleBuilder;
begin
Result := FParent;
end;

{ TNeoMediaButtonsStyleBuilder }

constructor TNeoMediaButtonsStyleBuilder.Create(aOwner : TNeoMediaControl);
begin
inherited Create;
FOwner := aOwner;
end;

function TNeoMediaButtonsStyleBuilder.Size(const aValue : Single) : TNeoMediaButtonsStyleBuilder;
begin
FOwner.FDefaultStyle.Size := aValue;
If FOwner.FDefaultStyle.UseCircle Then
   FOwner.FDefaultStyle.CornerRadius := aValue / 2;
Result := Self;
end;

function TNeoMediaButtonsStyleBuilder.Circle : TNeoMediaButtonsStyleBuilder;
begin
FOwner.FDefaultStyle.UseCircle := True;
FOwner.FDefaultStyle.CornerRadius := FOwner.FDefaultStyle.Size / 2;
Result := Self;
end;

function TNeoMediaButtonsStyleBuilder.Rounded(const aValue : Single) : TNeoMediaButtonsStyleBuilder;
begin
FOwner.FDefaultStyle.UseCircle := False;
FOwner.FDefaultStyle.CornerRadius := aValue;
Result := Self;
end;

function TNeoMediaButtonsStyleBuilder.Gap(const aValue : Single) : TNeoMediaButtonsStyleBuilder;
begin
FOwner.FButtonGap := aValue;
Result := Self;
end;

function TNeoMediaButtonsStyleBuilder.Background : TNeoMediaButtonsBgBuilder;
begin
Result := TNeoMediaButtonsBgBuilder.Create(Self);
end;

function TNeoMediaButtonsStyleBuilder.Border : TNeoMediaButtonsBorderBuilder;
begin
Result := TNeoMediaButtonsBorderBuilder.Create(Self);
end;

function TNeoMediaButtonsStyleBuilder.Icon : TNeoMediaButtonsIconBuilder;
begin
Result := TNeoMediaButtonsIconBuilder.Create(Self);
end;

function TNeoMediaButtonsStyleBuilder.Done : TNeoMediaControl;
begin
FOwner.SyncStyles;
FOwner.SyncChildren;
Result := FOwner;
end;

{ TNeoMediaOneBgBuilder }

constructor TNeoMediaOneBgBuilder.Create(aParent : TNeoMediaButtonStyleBuilder);
begin
inherited Create;
FParent := aParent;
end;

function TNeoMediaOneBgBuilder.Color(const aValue : TAlphaColor) : TNeoMediaOneBgBuilder;
begin
FParent.FOwner.FOverrides[FParent.FButton].Style.BgColor := aValue;
Result := Self;
end;

function TNeoMediaOneBgBuilder.Done : TNeoMediaButtonStyleBuilder;
begin
Result := FParent;
end;

{ TNeoMediaOneBorderBuilder }

constructor TNeoMediaOneBorderBuilder.Create(aParent : TNeoMediaButtonStyleBuilder);
begin
inherited Create;
FParent := aParent;
end;

function TNeoMediaOneBorderBuilder.Color(const aValue : TAlphaColor) : TNeoMediaOneBorderBuilder;
begin
FParent.FOwner.FOverrides[FParent.FButton].Style.BorderColor := aValue;
Result := Self;
end;

function TNeoMediaOneBorderBuilder.Width(const aValue : Single) : TNeoMediaOneBorderBuilder;
begin
FParent.FOwner.FOverrides[FParent.FButton].Style.BorderThickness := aValue;
Result := Self;
end;

function TNeoMediaOneBorderBuilder.None : TNeoMediaOneBorderBuilder;
begin
FParent.FOwner.FOverrides[FParent.FButton].Style.BorderThickness := 0;
FParent.FOwner.FOverrides[FParent.FButton].Style.BorderColor := TAlphaColors.Null;
Result := Self;
end;

function TNeoMediaOneBorderBuilder.Done : TNeoMediaButtonStyleBuilder;
begin
Result := FParent;
end;

{ TNeoMediaOneIconBuilder }

constructor TNeoMediaOneIconBuilder.Create(aParent : TNeoMediaButtonStyleBuilder);
begin
inherited Create;
FParent := aParent;
end;

function TNeoMediaOneIconBuilder.Color(const aValue : TAlphaColor) : TNeoMediaOneIconBuilder;
begin
FParent.FOwner.FOverrides[FParent.FButton].Style.IconColor := aValue;
Result := Self;
end;

function TNeoMediaOneIconBuilder.Size(const aValue : Single) : TNeoMediaOneIconBuilder;
begin
FParent.FOwner.FOverrides[FParent.FButton].Style.IconSize := aValue;
Result := Self;
end;

function TNeoMediaOneIconBuilder.Done : TNeoMediaButtonStyleBuilder;
begin
Result := FParent;
end;

{ TNeoMediaButtonStyleBuilder }

constructor TNeoMediaButtonStyleBuilder.Create(aOwner : TNeoMediaControl; const aButton : TNeoMediaButton);
begin
inherited Create;
FOwner := aOwner;
If aButton = TNeoMediaButton.mbPause Then
   FButton := TNeoMediaButton.mbPlay
Else
   FButton := aButton;
If not FOwner.FOverrides[FButton].HasOverride Then
   begin
   FOwner.FOverrides[FButton].Style := FOwner.FDefaultStyle;
   FOwner.FOverrides[FButton].HasOverride := True;
   end;
end;

function TNeoMediaButtonStyleBuilder.Size(const aValue : Single) : TNeoMediaButtonStyleBuilder;
begin
FOwner.FOverrides[FButton].Style.Size := aValue;
If FOwner.FOverrides[FButton].Style.UseCircle Then
   FOwner.FOverrides[FButton].Style.CornerRadius := aValue / 2;
Result := Self;
end;

function TNeoMediaButtonStyleBuilder.Circle : TNeoMediaButtonStyleBuilder;
begin
FOwner.FOverrides[FButton].Style.UseCircle := True;
FOwner.FOverrides[FButton].Style.CornerRadius :=
   FOwner.FOverrides[FButton].Style.Size / 2;
Result := Self;
end;

function TNeoMediaButtonStyleBuilder.Rounded(const aValue : Single) : TNeoMediaButtonStyleBuilder;
begin
FOwner.FOverrides[FButton].Style.UseCircle := False;
FOwner.FOverrides[FButton].Style.CornerRadius := aValue;
Result := Self;
end;

function TNeoMediaButtonStyleBuilder.Background : TNeoMediaOneBgBuilder;
begin
Result := TNeoMediaOneBgBuilder.Create(Self);
end;

function TNeoMediaButtonStyleBuilder.Border : TNeoMediaOneBorderBuilder;
begin
Result := TNeoMediaOneBorderBuilder.Create(Self);
end;

function TNeoMediaButtonStyleBuilder.Icon : TNeoMediaOneIconBuilder;
begin
Result := TNeoMediaOneIconBuilder.Create(Self);
end;

function TNeoMediaButtonStyleBuilder.Done : TNeoMediaControl;
begin
If FButton = TNeoMediaButton.mbPause Then
   FOwner.SyncStyle(TNeoMediaButton.mbPlay)
Else
   FOwner.SyncStyle(FButton);
Result := FOwner;
end;

{ TNeoMediaControl }

constructor TNeoMediaControl.Create;
var
   LBtn : TNeoMediaButton;
begin
inherited Create;
FOrder       := TList<TNeoMediaButton>.Create;
FOrientation := TNeoMediaControlOrientation.mcHorizontal;
FShowWave    := False;
FWaveActive  := False;
FButtonGap   := 8;
FPadL := 8; FPadT := 4; FPadR := 8; FPadB := 4;
FPlaying       := False;
FAwaitingStart := False;
FDefaultStyle := TNeoMediaButtonStyle.DefaultStyle;

For LBtn := Low(TNeoMediaButton) To High(TNeoMediaButton) do
   begin
   FIcons[LBtn] := nil;
   FButtonVis[LBtn] := False;
   FOverrides[LBtn].HasOverride := False;
   If LBtn <> TNeoMediaButton.mbPause Then
      FOrder.Add(LBtn);
   end;

FOverrides[TNeoMediaButton.mbPlay].Style := TNeoMediaButtonStyle.AccentPlay;
FOverrides[TNeoMediaButton.mbPlay].HasOverride := True;

{ Play/Pause = um botao; Stop separado }
FButtonVis[TNeoMediaButton.mbPlay] := True;
FButtonVis[TNeoMediaButton.mbStop] := True;

UseTheme(False);
Background.Color($FFE8EEF2).Radius(28).Done;
ClipChildren(True);
SyncHostPadding;
EnsureButtons;
SyncChildren;
end;

destructor TNeoMediaControl.Destroy;
var
   LBtn : TNeoMediaButton;
begin
For LBtn := Low(TNeoMediaButton) To High(TNeoMediaButton) do
   If FIcons[LBtn] <> nil Then
      begin
      RemoveChild(FIcons[LBtn]);
      FreeAndNil(FIcons[LBtn]);
      end;
If FWaveWidget <> nil Then
   begin
   RemoveChild(FWaveWidget);
   FreeAndNil(FWaveWidget);
   end;
FOrder.Free;
inherited Destroy;
end;

function TNeoMediaControl.Background : TNeoBackgroundBuilder<TNeoMediaControl>;
begin
Result := TNeoBackgroundBuilder<TNeoMediaControl>.Create(Self);
end;


function TNeoMediaControl.Shadow : TNeoShadowBuilder<TNeoMediaControl>;
begin
Result := TNeoShadowBuilder<TNeoMediaControl>.Create(Self);
end;

function TNeoMediaControl.Theme : TNeoThemeDefBuilder<TNeoMediaControl>;
begin
Result := TNeoThemeDefBuilder<TNeoMediaControl>.Create(Self);
end;

function TNeoMediaControl.Theme(const aName : String) : TNeoMediaControl;
begin
Result := TNeoMediaControl(Inherited Theme(aName));
end;

function TNeoMediaControl.Radius(const aValue : Single) : TNeoMediaControl;
begin
TNeoRectangle(Self).Radius(aValue);
Result := Self;
end;

function TNeoMediaControl.Radius(const aTL, aTR, aBR, aBL : Single) : TNeoMediaControl;
begin
Inherited Radius(aTL, aTR, aBR, aBL);
Result := Self;
end;

function TNeoMediaControl.Radius(const aRadius : TNeoRadius) : TNeoMediaControl;
begin
Inherited Radius(aRadius);
Result := Self;
end;

function TNeoMediaControl.UseTheme(const aValue : Boolean) : TNeoMediaControl;
begin
inherited UseTheme(aValue);
Result := Self;
end;

function TNeoMediaControl.EffectiveStyle(const aButton : TNeoMediaButton) : TNeoMediaButtonStyle;
begin
If FOverrides[aButton].HasOverride Then
   Result := FOverrides[aButton].Style
Else
   Result := FDefaultStyle;
end;

function TNeoMediaControl.IconForButton(const aButton : TNeoMediaButton) : String;
begin
case aButton of
   TNeoMediaButton.mbPlay:
      If FPlaying Then
         Result := 'pause'
      Else
         Result := 'play';
   TNeoMediaButton.mbPause       : Result := 'pause';
   TNeoMediaButton.mbStop        : Result := 'stop';
   TNeoMediaButton.mbRecord      : Result := 'record';
   TNeoMediaButton.mbSkipBack    : Result := 'skip_previous';
   TNeoMediaButton.mbSkipForward : Result := 'skip_next';
else
   Result := '';
end;
end;

procedure TNeoMediaControl.SyncPlayPauseIcon;
var
   LIcon : TNeoIconButton;
begin
LIcon := FIcons[TNeoMediaButton.mbPlay];
If LIcon = nil Then Exit;
LIcon.IconName(IconForButton(TNeoMediaButton.mbPlay));
end;

procedure TNeoMediaControl.SyncHostPadding;
begin
Padding(FPadL, FPadT, FPadR, FPadB);
end;

function TNeoMediaControl.ContentCrossSize : Single;
begin
{ Eixo cruzado da barra (altura na horizontal, largura na vertical), ja sem Padding do host. }
If FOrientation = TNeoMediaControlOrientation.mcHorizontal Then
   Result := Max(0, PropHeight - FPadT - FPadB)
Else
   Result := Max(0, PropWidth - FPadL - FPadR);
end;

function TNeoMediaControl.ResolveButtonSize(const aStyle : TNeoMediaButtonStyle) : Single;
var
   LAvail : Single;
   LPref  : Single;
begin
LPref := aStyle.Size;
If LPref <= 0 Then
   LPref := 44;
LAvail := ContentCrossSize;
If LAvail <= 0 Then
   Exit(LPref);
{ Cabe no pai: Size = min(preferido, area util). Margens verticais/horiz. centrarao o resto. }
Result := Min(LPref, LAvail);
end;

procedure TNeoMediaControl.ApplyStyleTo(const aIcon : TNeoIconButton; const aStyle : TNeoMediaButtonStyle);
var
   LRadius : Single;
   LSize   : Single;
begin
If aIcon = nil Then Exit;
LSize := ResolveButtonSize(aStyle);
LRadius := aStyle.CornerRadius;
If aStyle.UseCircle Then
   LRadius := LSize / 2;

aIcon.Theme.Ignore.Done;
aIcon.Size(LSize, LSize);
If aStyle.BorderThickness > 0 Then
   aIcon.Background
      .Color(aStyle.BgColor)
      .Radius(LRadius)
      .BorderColor(aStyle.BorderColor)
      .Thickness(aStyle.BorderThickness)
      .Done
Else
   aIcon.Background
      .Color(aStyle.BgColor)
      .Radius(LRadius)
      .BorderNone
      .Done;
aIcon.Icon.Color(aStyle.IconColor).Done;
aIcon.Size(LSize, LSize);
{ Gap trailing definido em FinalizeTrailingGaps (ultimo filho = 0). }
ApplyTransportAlign(aIcon, LSize, True);
end;

procedure TNeoMediaControl.ApplyTransportAlign(const aChild : TNeoCoreControl; const aSize : Single;
   const aTrailingGap : Boolean);
var
   LAvail : Single;
   LInset : Single;
   LGap   : Single;
begin
If aChild = nil Then Exit;
LAvail := ContentCrossSize;
LInset := 0;
If (LAvail > 0) And (aSize > 0) And (LAvail > aSize) Then
   LInset := (LAvail - aSize) / 2;
If aTrailingGap Then
   LGap := FButtonGap
Else
   LGap := 0;

{ Align Left/Top estica o eixo cruzado; Margens fazem a altura/largura esticada = aSize (circulo). }
If FOrientation = TNeoMediaControlOrientation.mcHorizontal Then
   begin
   aChild.Align.Left;
   aChild.Margins(0, LInset, LGap, LInset);
   end
Else
   begin
   aChild.Align.Top;
   aChild.Margins(LInset, 0, LInset, LGap);
   end;
end;

procedure TNeoMediaControl.FinalizeTrailingGaps;
var
   I, LLast : Integer;
   LChild   : TNeoCoreControl;
   LSize    : Single;
begin
LLast := -1;
For I := 0 To GetChildren.Count - 1 do
   begin
   LChild := GetChildren[I];
   If (LChild = nil) Or LChild.IsDestroying Or (not LChild.IsVisible) Then Continue;
   LLast := I;
   end;

For I := 0 To GetChildren.Count - 1 do
   begin
   LChild := GetChildren[I];
   If (LChild = nil) Or LChild.IsDestroying Or (not LChild.IsVisible) Then Continue;
   If LChild is TNeoIconButton Then
      LSize := ResolveButtonSize(EffectiveStyle(TNeoMediaButton(TNeoIconButton(LChild).TagInteger)))
   Else
      LSize := ResolveButtonSize(FDefaultStyle);
   ApplyTransportAlign(LChild, LSize, I <> LLast);
   end;
end;

procedure TNeoMediaControl.DoAlign;
begin
{ Recalcula Size/Margens com a Height/Width real do host (pai ja aplicou SetBounds). }
If not FNeedAlign Then Exit;
FInLayout := True;
try
   SyncStyles;
   If (FWaveWidget <> nil) And (FWaveWidget.PropParent = Self) Then
      begin
      EnsureWave;
      FWaveWidget.Size(Max(FWaveWidget.PropWidth, 80), ResolveButtonSize(FDefaultStyle));
      end;
   FinalizeTrailingGaps;
   inherited DoAlign;
finally
   FInLayout := False;
   FNeedAlign := False;
   end;
end;

procedure TNeoMediaControl.EnsureButtons;
var
   LBtn  : TNeoMediaButton;
   LIcon : TNeoIconButton;
begin
For LBtn := Low(TNeoMediaButton) To High(TNeoMediaButton) do
   begin
   { Pause nao tem instancia propria — vive no botao Play. }
   If LBtn = TNeoMediaButton.mbPause Then Continue;
   If FIcons[LBtn] <> nil Then Continue;
   LIcon := TNeoIconButton.Create;
   LIcon.IconName(IconForButton(LBtn));
   LIcon.TagInteger := Ord(LBtn);
   LIcon.OnClick(ButtonClicked);
   ApplyStyleTo(LIcon, EffectiveStyle(LBtn));
   FIcons[LBtn] := LIcon;
   end;
end;

procedure TNeoMediaControl.EnsureWave;
begin
If FWaveWidget <> nil Then Exit;
FWaveWidget := TNeoWaitWidget.Create;
FWaveWidget.WaitType.Wave.Stop;
FWaveWidget.Size(80, 32);
end;

procedure TNeoMediaControl.SyncStyle(const aButton : TNeoMediaButton);
begin
If FIcons[aButton] <> nil Then
   ApplyStyleTo(FIcons[aButton], EffectiveStyle(aButton));
end;

procedure TNeoMediaControl.SyncStyles;
var
   LBtn : TNeoMediaButton;
begin
EnsureButtons;
For LBtn := Low(TNeoMediaButton) To High(TNeoMediaButton) do
   SyncStyle(LBtn);
end;

procedure TNeoMediaControl.SyncChildren;
var
   LBtn  : TNeoMediaButton;
   LIcon : TNeoIconButton;
   LSize : Single;
begin
EnsureButtons;

For LBtn := Low(TNeoMediaButton) To High(TNeoMediaButton) do
   begin
   LIcon := FIcons[LBtn];
   If (LIcon <> nil) And (LIcon.PropParent = Self) Then
      RemoveChild(LIcon);
   end;
If (FWaveWidget <> nil) And (FWaveWidget.PropParent = Self) Then
   RemoveChild(FWaveWidget);

For LBtn In FOrder do
   begin
   If LBtn = TNeoMediaButton.mbPause Then Continue;
   If not FButtonVis[LBtn] Then Continue;
   LIcon := FIcons[LBtn];
   If LIcon = nil Then Continue;
   ApplyStyleTo(LIcon, EffectiveStyle(LBtn));
   If LBtn = TNeoMediaButton.mbPlay Then
      SyncPlayPauseIcon;
   AddChild(LIcon);
   end;

If FShowWave Then
   begin
   EnsureWave;
   LSize := ResolveButtonSize(FDefaultStyle);
   FWaveWidget.Size(Max(FWaveWidget.PropWidth, 80), LSize);
   If FWaveActive Then
      FWaveWidget.Start
   Else
      FWaveWidget.Stop;
   AddChild(FWaveWidget);
   end;

FinalizeTrailingGaps;
Realign;
end;

procedure TNeoMediaControl.SetButtonVisible(const aButton : TNeoMediaButton;
   const aVisible : Boolean);
var
   LBtn : TNeoMediaButton;
begin
{ Pause redireciona para o toggle Play. }
LBtn := aButton;
If LBtn = TNeoMediaButton.mbPause Then
   LBtn := TNeoMediaButton.mbPlay;
If FButtonVis[LBtn] = aVisible Then
   Exit;
FButtonVis[LBtn] := aVisible;
If LBtn = TNeoMediaButton.mbPlay Then
   FButtonVis[TNeoMediaButton.mbPause] := False;
SyncChildren;
end;

procedure TNeoMediaControl.ButtonClicked(Sender : TObject);
var
   LBtn : TNeoMediaButton;
begin
If not (Sender is TNeoIconButton) Then Exit;
LBtn := TNeoMediaButton(TNeoIconButton(Sender).TagInteger);
case LBtn of
   TNeoMediaButton.mbPlay:
      begin
      If FPlaying Then
         begin
         { Pause }
         FPlaying := False;
         FAwaitingStart := False;
         SyncPlayPauseIcon;
         If Assigned(FOnPause) Then FOnPause();
         end
      Else
         begin
         { Play — icone otimista; estados intermediarios (Buffering/Stopped do prepare) nao revertem. }
         FPlaying := True;
         FAwaitingStart := True;
         SyncPlayPauseIcon;
         If Assigned(FOnPlay) Then FOnPlay();
         end;
      end;
   TNeoMediaButton.mbStop:
      begin
      FPlaying := False;
      FAwaitingStart := False;
      SyncPlayPauseIcon;
      If Assigned(FOnStop) Then FOnStop();
      end;
   TNeoMediaButton.mbRecord      : If Assigned(FOnRecord) Then FOnRecord();
   TNeoMediaButton.mbSkipBack    : If Assigned(FOnSkipBack) Then FOnSkipBack();
   TNeoMediaButton.mbSkipForward : If Assigned(FOnSkipForward) Then FOnSkipForward();
end;
end;

procedure TNeoMediaControl.SyncPlayPauseFromState(const aState : TNeoPlaybackState);
var
   LPlaying : Boolean;
begin
{ Buffering: prepareAsync — nao mexe no icone (evita apagar o Pause otimista). }
If aState = TNeoPlaybackState.psBuffering Then Exit;

case aState of
   TNeoPlaybackState.psPlaying:
      begin
      FAwaitingStart := False;
      LPlaying := True;
      end;
   TNeoPlaybackState.psStopped:
      begin
      { onPrepared emite Stopped antes do start — so ignora enquanto aguarda o Play. }
      If FAwaitingStart Then Exit;
      LPlaying := False;
      end;
   TNeoPlaybackState.psEnded:
      begin
      { Fim da faixa: botao volta para Play (mesmo com o ultimo quadro na tela). }
      FAwaitingStart := False;
      FPlaying := False;
      SyncPlayPauseIcon;
      Exit;
      end;
else
   { Paused / Error }
   begin
   FAwaitingStart := False;
   LPlaying := False;
   end;
end;

If FPlaying = LPlaying Then Exit;
FPlaying := LPlaying;
SyncPlayPauseIcon;
end;

{ TNeoMediaOrientationPicker<T> }

Class Function TNeoMediaOrientationPicker<T>.Create(Const aApply : TProc<TNeoMediaControlOrientation>; Const aBack : T) : TNeoMediaOrientationPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoMediaOrientationPicker<T>.Pick(Const aValue : TNeoMediaControlOrientation) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoMediaOrientationPicker<T>.Horizontal : T; Begin Result := Pick(TNeoMediaControlOrientation.mcHorizontal); End;
Function TNeoMediaOrientationPicker<T>.Vertical   : T; Begin Result := Pick(TNeoMediaControlOrientation.mcVertical);   End;

{ TNeoPlaybackStatePicker<T> }

Class Function TNeoPlaybackStatePicker<T>.Create(Const aApply : TProc<TNeoPlaybackState>; Const aBack : T) : TNeoPlaybackStatePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoPlaybackStatePicker<T>.Pick(Const aValue : TNeoPlaybackState) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoPlaybackStatePicker<T>.Stopped   : T; Begin Result := Pick(TNeoPlaybackState.psStopped);   End;
Function TNeoPlaybackStatePicker<T>.Buffering : T; Begin Result := Pick(TNeoPlaybackState.psBuffering); End;
Function TNeoPlaybackStatePicker<T>.Playing   : T; Begin Result := Pick(TNeoPlaybackState.psPlaying);   End;
Function TNeoPlaybackStatePicker<T>.Paused    : T; Begin Result := Pick(TNeoPlaybackState.psPaused);    End;
Function TNeoPlaybackStatePicker<T>.Ended     : T; Begin Result := Pick(TNeoPlaybackState.psEnded);     End;
Function TNeoPlaybackStatePicker<T>.Error     : T; Begin Result := Pick(TNeoPlaybackState.psError);     End;

{ TNeoMediaButtonsBuilder }

Constructor TNeoMediaButtonsBuilder.Create(aOwner : TNeoMediaControl);
Begin
Inherited Create;
FOwner := aOwner;
FList  := TList<TNeoMediaButton>.Create;
End;

Destructor TNeoMediaButtonsBuilder.Destroy;
Begin
FList.Free;
Inherited;
End;

Function TNeoMediaButtonsBuilder.Play        : TNeoMediaButtonsBuilder; Begin FList.Add(TNeoMediaButton.mbPlay);        Result := Self; End;
Function TNeoMediaButtonsBuilder.Pause       : TNeoMediaButtonsBuilder; Begin FList.Add(TNeoMediaButton.mbPause);       Result := Self; End;
Function TNeoMediaButtonsBuilder.Stop        : TNeoMediaButtonsBuilder; Begin FList.Add(TNeoMediaButton.mbStop);        Result := Self; End;
Function TNeoMediaButtonsBuilder.RecordBtn   : TNeoMediaButtonsBuilder; Begin FList.Add(TNeoMediaButton.mbRecord);      Result := Self; End;
Function TNeoMediaButtonsBuilder.SkipBack    : TNeoMediaButtonsBuilder; Begin FList.Add(TNeoMediaButton.mbSkipBack);    Result := Self; End;
Function TNeoMediaButtonsBuilder.SkipForward : TNeoMediaButtonsBuilder; Begin FList.Add(TNeoMediaButton.mbSkipForward); Result := Self; End;

Function TNeoMediaButtonsBuilder.Done : TNeoMediaControl;
Var
   I    : Integer;
   LBtn : TNeoMediaButton;
Begin
Result := FOwner;
For LBtn := Low(TNeoMediaButton) To High(TNeoMediaButton) Do
   FOwner.FButtonVis[LBtn] := False;
FOwner.FOrder.Clear;
For I := 0 To FList.Count - 1 Do
   Begin
   LBtn := FList[I];
   If LBtn = TNeoMediaButton.mbPause Then
      LBtn := TNeoMediaButton.mbPlay;
   If FOwner.FOrder.Contains(LBtn) Then
      Begin
      FOwner.FButtonVis[LBtn] := True;
      Continue;
      End;
   FOwner.FOrder.Add(LBtn);
   FOwner.FButtonVis[LBtn] := True;
   End;
FOwner.FButtonVis[TNeoMediaButton.mbPause] := False;
For LBtn := Low(TNeoMediaButton) To High(TNeoMediaButton) Do
   If (LBtn <> TNeoMediaButton.mbPause) And (Not FOwner.FOrder.Contains(LBtn)) Then
      FOwner.FOrder.Add(LBtn);
FOwner.SyncChildren;
Free;
End;

{ TNeoMediaButtonStylePicker }

Class Function TNeoMediaButtonStylePicker.Create(aOwner : TNeoMediaControl) : TNeoMediaButtonStylePicker;
Begin
Result.FOwner := aOwner;
End;

Function TNeoMediaButtonStylePicker.Play        : TNeoMediaButtonStyleBuilder; Begin Result := TNeoMediaButtonStyleBuilder.Create(FOwner, TNeoMediaButton.mbPlay);        End;
Function TNeoMediaButtonStylePicker.Pause       : TNeoMediaButtonStyleBuilder; Begin Result := TNeoMediaButtonStyleBuilder.Create(FOwner, TNeoMediaButton.mbPause);       End;
Function TNeoMediaButtonStylePicker.Stop        : TNeoMediaButtonStyleBuilder; Begin Result := TNeoMediaButtonStyleBuilder.Create(FOwner, TNeoMediaButton.mbStop);        End;
Function TNeoMediaButtonStylePicker.RecordBtn   : TNeoMediaButtonStyleBuilder; Begin Result := TNeoMediaButtonStyleBuilder.Create(FOwner, TNeoMediaButton.mbRecord);      End;
Function TNeoMediaButtonStylePicker.SkipBack    : TNeoMediaButtonStyleBuilder; Begin Result := TNeoMediaButtonStyleBuilder.Create(FOwner, TNeoMediaButton.mbSkipBack);    End;
Function TNeoMediaButtonStylePicker.SkipForward : TNeoMediaButtonStyleBuilder; Begin Result := TNeoMediaButtonStyleBuilder.Create(FOwner, TNeoMediaButton.mbSkipForward); End;

Function TNeoMediaControl.Buttons : TNeoMediaButtonsBuilder;
Begin
Result := TNeoMediaButtonsBuilder.Create(Self);
End;

function TNeoMediaControl.ShowPlay(const aValue : Boolean) : TNeoMediaControl;
begin
SetButtonVisible(TNeoMediaButton.mbPlay, aValue);
Result := Self;
end;

function TNeoMediaControl.ShowPause(const aValue : Boolean) : TNeoMediaControl;
begin
{ Alias: Play/Pause e o mesmo controle. }
Result := ShowPlay(aValue);
end;

function TNeoMediaControl.ShowStop(const aValue : Boolean) : TNeoMediaControl;
begin
SetButtonVisible(TNeoMediaButton.mbStop, aValue);
Result := Self;
end;

function TNeoMediaControl.ShowRecord(const aValue : Boolean) : TNeoMediaControl;
begin
SetButtonVisible(TNeoMediaButton.mbRecord, aValue);
Result := Self;
end;

function TNeoMediaControl.ShowSkipBack(const aValue : Boolean) : TNeoMediaControl;
begin
SetButtonVisible(TNeoMediaButton.mbSkipBack, aValue);
Result := Self;
end;

function TNeoMediaControl.ShowSkipForward(const aValue : Boolean) : TNeoMediaControl;
begin
SetButtonVisible(TNeoMediaButton.mbSkipForward, aValue);
Result := Self;
end;

Function TNeoMediaControl.Orientation : TNeoMediaOrientationPicker<TNeoMediaControl>;
Begin
Result := TNeoMediaOrientationPicker<TNeoMediaControl>.Create(
   Procedure(aValue : TNeoMediaControlOrientation)
   Begin
   If FOrientation = aValue Then
      Exit;
   FOrientation := aValue;
   If FOrientation = TNeoMediaControlOrientation.mcHorizontal Then
      Begin
      FPadL := 8; FPadT := 4; FPadR := 8; FPadB := 4;
      End
   Else
      Begin
      FPadL := 4; FPadT := 8; FPadR := 4; FPadB := 8;
      End;
   SyncHostPadding;
   SyncChildren;
   End, Self);
End;

function TNeoMediaControl.WaveArea(const aValue : Boolean) : TNeoMediaControl;
begin
FShowWave := aValue;
SyncChildren;
Result := Self;
end;

function TNeoMediaControl.WaveActive(const aValue : Boolean) : TNeoMediaControl;
begin
FWaveActive := aValue;
If FWaveWidget <> nil Then
   begin
   If aValue Then
      FWaveWidget.Start
   Else
      FWaveWidget.Stop;
   end;
Result := Self;
end;

function TNeoMediaControl.ButtonGap(const aValue : Single) : TNeoMediaControl;
begin
FButtonGap := aValue;
SyncChildren;
Result := Self;
end;

function TNeoMediaControl.ContentPadding(const aLeft, aTop, aRight, aBottom : Single) : TNeoMediaControl;
begin
FPadL := aLeft; FPadT := aTop; FPadR := aRight; FPadB := aBottom;
SyncHostPadding;
Realign;
Result := Self;
end;

function TNeoMediaControl.ContentPadding(const aValue : Single) : TNeoMediaControl;
begin
Result := ContentPadding(aValue, aValue, aValue, aValue);
end;

function TNeoMediaControl.AutoWidth(const aValue : Boolean) : TNeoMediaControl;
begin
inherited AutoWidth(aValue);
Result := Self;
end;

function TNeoMediaControl.AutoHeight(const aValue : Boolean) : TNeoMediaControl;
begin
inherited AutoHeight(aValue);
Result := Self;
end;

function TNeoMediaControl.ButtonsStyle : TNeoMediaButtonsStyleBuilder;
begin
Result := TNeoMediaButtonsStyleBuilder.Create(Self);
end;

Function TNeoMediaControl.ButtonStyle : TNeoMediaButtonStylePicker;
Begin
Result := TNeoMediaButtonStylePicker.Create(Self);
End;

function TNeoMediaControl.OnPlay(const aProc : TProc) : TNeoMediaControl;
begin
FOnPlay := aProc;
Result := Self;
end;

function TNeoMediaControl.OnPause(const aProc : TProc) : TNeoMediaControl;
begin
FOnPause := aProc;
Result := Self;
end;

function TNeoMediaControl.OnStop(const aProc : TProc) : TNeoMediaControl;
begin
FOnStop := aProc;
Result := Self;
end;

function TNeoMediaControl.OnRecord(const aProc : TProc) : TNeoMediaControl;
begin
FOnRecord := aProc;
Result := Self;
end;

function TNeoMediaControl.OnSkipBack(const aProc : TProc) : TNeoMediaControl;
begin
FOnSkipBack := aProc;
Result := Self;
end;

function TNeoMediaControl.OnSkipForward(const aProc : TProc) : TNeoMediaControl;
begin
FOnSkipForward := aProc;
Result := Self;
end;

function TNeoMediaControl.Bind(const aPlayer : TNeoVideoPlayer) : TNeoMediaControl;
begin
If aPlayer = nil Then
   Exit(Self);
OnPlay(procedure begin aPlayer.Play; end);
OnPause(procedure begin aPlayer.Pause; end);
OnStop(procedure begin aPlayer.Stop; end);
aPlayer.OnStateChanged(
   procedure(aState : TNeoPlaybackState)
   begin
   SyncPlayPauseFromState(aState);
   end);
aPlayer.OnEnded(
   procedure
   begin
   SyncPlayPauseFromState(TNeoPlaybackState.psEnded);
   end);
ResetPlayState;
SyncPlayPauseFromState(aPlayer.GetState);
Result := Self;
end;

function TNeoMediaControl.Bind(const aPlayer : TNeoAudioPlayer) : TNeoMediaControl;
begin
If aPlayer = nil Then
   Exit(Self);
OnPlay(procedure begin aPlayer.Play; end);
OnPause(procedure begin aPlayer.Pause; end);
OnStop(procedure begin aPlayer.Stop; end);
aPlayer.OnStateChanged(
   procedure(aState : TNeoPlaybackState)
   begin
   SyncPlayPauseFromState(aState);
   end);
aPlayer.OnEnded(
   procedure
   begin
   SyncPlayPauseFromState(TNeoPlaybackState.psEnded);
   end);
ResetPlayState;
SyncPlayPauseFromState(aPlayer.GetState);
Result := Self;
end;

function TNeoMediaControl.Bind(const aPlayer : INeoMediaPlayer) : TNeoMediaControl;
begin
If aPlayer = nil Then
   Exit(Self);
OnPlay(procedure begin aPlayer.Play; end);
OnPause(procedure begin aPlayer.Pause; end);
OnStop(procedure begin aPlayer.Stop; end);
aPlayer.OnStateChanged(
   procedure(aState : TNeoPlaybackState)
   begin
   SyncPlayPauseFromState(aState);
   end);
aPlayer.OnEnded(
   procedure
   begin
   SyncPlayPauseFromState(TNeoPlaybackState.psEnded);
   end);
ResetPlayState;
SyncPlayPauseFromState(aPlayer.GetState);
Result := Self;
end;

function TNeoMediaControl.ResetPlayState : TNeoMediaControl;
begin
FPlaying := False;
FAwaitingStart := False;
SyncPlayPauseIcon;
Result := Self;
end;

Procedure TNeoMediaControl.SetPlaybackState(const aState : TNeoPlaybackState);
Begin
SyncPlayPauseFromState(aState);
End;

Function TNeoMediaControl.PlaybackState : TNeoPlaybackStatePicker<TNeoMediaControl>;
Begin
Result := TNeoPlaybackStatePicker<TNeoMediaControl>.Create(
   Procedure(aState : TNeoPlaybackState)
   Begin
   SyncPlayPauseFromState(aState);
   End, Self);
End;

function TNeoMediaControl.Done : TNeoMediaControl;
begin
Result := Self;
end;

end.
