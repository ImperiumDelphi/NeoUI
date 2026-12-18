{*******************************************************************************
  NeoUI - Diálogo de reconhecimento de voz (STT)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
*******************************************************************************}
unit NeoUI.Dialogs.Speech;

interface

uses
   System.SysUtils,
   System.Classes,
   System.UITypes,
   System.Math,
   FMX.Types,
   NeoUI.CoreControl,
   NeoUI.FrameBase,
   NeoUI.Objects,
   NeoUI.CoreShape,
   NeoUI.CorePath,
   NeoUI.CoreText,
   NeoUI.Buttons,
   NeoUI.WaitWidget,
   NeoUI.Text,
   NeoUI.Theme,
   NeoUI.Interfaces,
   NeoUI.Ani,
   NeoUI.FrameManager,
   NeoUI.WidgetBase,
   NeoUI.Widget,
   NeoUI.Hardware;

type
   TNeoDialogSpeechFrame   = class;
   TNeoDialogSpeechBuilder = class;
   TNeoDialogSpeechBackgroundBuilder = class;
   TNeoDialogSpeechBorderBuilder     = class;
   TNeoDialogSpeechShadowBuilder     = class;
   TNeoDialogSpeechMicBuilder        = class;
   TNeoDialogSpeechWaitBuilder       = class;
   TNeoDialogSpeechPreviewBuilder    = class;

   { Frame visual: overlay transparente + card central com mic / ondas / preview }
   TNeoDialogSpeechFrame = class(TNeoFrameBase, INeoDialogFrame)
   private
      FBody         : TNeoWidget;
      FTitle        : TNeoText;
      FMicHost      : TNeoWidget;
      FWait         : TNeoWaitWidget;
      FMic          : TNeoIconButton;
      FPreview      : TNeoText;
      FCancelable   : Boolean;
      FIsShowing    : Boolean;
      FListening    : Boolean;
      FShowPreview  : Boolean;
      FShowWave     : Boolean;
      FCloseOnFinal : Boolean;
      FAutoListen   : Boolean;
      FLanguage     : string;
      FContinuous   : Boolean;
      FRecognizer   : INeoSpeechRecognizer;
      FLastText     : string;
      FAnimIds      : TArray<Integer>;
      FOnPartial    : TProc<string>;
      FOnFinal      : TProc<string>;
      FOnError      : TProc<string>;
      FOnTranscription : TProc<string, Boolean>;
      procedure OverlayClick(Sender: TObject);
      procedure MicClick;
      procedure ApplyListeningUI(const aListening: Boolean);
      procedure EnsureRecognizer;
      procedure StartListening;
      procedure StopListening(const aCancel: Boolean);
      procedure HandleTranscription(const aText: string; const aIsFinal: Boolean);
      procedure HandleError(const aMsg: string);
   protected
      procedure DoActivate; override;
   public
      constructor Create; override;
      destructor Destroy; override;
      procedure CloseDialog;
      procedure Hide; override;
      property Body        : TNeoWidget     read FBody;
      property TitleLabel  : TNeoText       read FTitle;
      property WaitWidget  : TNeoWaitWidget read FWait;
      property MicButton   : TNeoIconButton read FMic;
      property PreviewLabel: TNeoText       read FPreview;
      property Cancelable  : Boolean read FCancelable  write FCancelable;
      property ShowPreview : Boolean read FShowPreview write FShowPreview;
      property ShowWave    : Boolean read FShowWave    write FShowWave;
      property CloseOnFinal: Boolean read FCloseOnFinal write FCloseOnFinal;
      property AutoListen  : Boolean read FAutoListen  write FAutoListen;
      property Language    : string  read FLanguage    write FLanguage;
      property Continuous  : Boolean read FContinuous  write FContinuous;
      property OnPartial   : TProc<string> read FOnPartial write FOnPartial;
      property OnFinal     : TProc<string> read FOnFinal   write FOnFinal;
      property OnError     : TProc<string> read FOnError   write FOnError;
      property OnTranscription: TProc<string, Boolean> read FOnTranscription write FOnTranscription;
      property LastText    : string read FLastText;
      property IsListening : Boolean read FListening;
   end;

   { Builder fluent — Dialogs.Speech }
   TNeoDialogSpeechBuilder = class
   private
      FName      : string;
      FFrame     : TNeoDialogSpeechFrame;
      FIsEditing : Boolean;
      procedure EnsureFrame;
   public
      constructor Create; overload;
      constructor Create(const aName: string); overload;

      function Name(const aValue: string): TNeoDialogSpeechBuilder;
      function Title(const aValue: string): TNeoDialogSpeechBuilder;
      function Language(const aValue: string): TNeoDialogSpeechBuilder;
      function Continuous(const aValue: Boolean = True): TNeoDialogSpeechBuilder;
      function ShowPreview(const aValue: Boolean = True): TNeoDialogSpeechBuilder;
      function ShowWave(const aValue: Boolean = True): TNeoDialogSpeechBuilder;
      function Cancelable(const aValue: Boolean = True): TNeoDialogSpeechBuilder;
      function CloseOnFinal(const aValue: Boolean = True): TNeoDialogSpeechBuilder;
      function AutoListen(const aValue: Boolean = True): TNeoDialogSpeechBuilder;
      function FreeOnHide(const aValue: Boolean = True): TNeoDialogSpeechBuilder;

      function Background: TNeoDialogSpeechBackgroundBuilder;
      function Border    : TNeoDialogSpeechBorderBuilder;
      function Shadow    : TNeoDialogSpeechShadowBuilder;
      function Mic       : TNeoDialogSpeechMicBuilder;
      function Wait      : TNeoDialogSpeechWaitBuilder;
      function Preview   : TNeoDialogSpeechPreviewBuilder;
      function TitleStyle: TNeoTextDefBuilder<TNeoDialogSpeechBuilder>;

      function OnPartial(const aProc: TProc<string>): TNeoDialogSpeechBuilder;
      function OnFinal(const aProc: TProc<string>): TNeoDialogSpeechBuilder;
      function OnError(const aProc: TProc<string>): TNeoDialogSpeechBuilder;
      function OnTranscription(const aProc: TProc<string, Boolean>): TNeoDialogSpeechBuilder;

      procedure Show;
      procedure Hide;
      function Done: TNeoDialogSpeechBuilder;
      function Frame: TNeoDialogSpeechFrame;
   end;

   TNeoDialogSpeechBackgroundBuilder = class
   private
      FParent  : TNeoDialogSpeechBuilder;
      FBuilder : TNeoBackgroundBuilder<TNeoCorePath>;
   public
      constructor Create(aParent: TNeoDialogSpeechBuilder; aBody: TNeoWidget);
      destructor Destroy; override;
      function Color(aV: TAlphaColor): TNeoDialogSpeechBackgroundBuilder;
      function Radius(aV: Single): TNeoDialogSpeechBackgroundBuilder; overload;
      function Radius(aTL, aTR, aBR, aBL: Single): TNeoDialogSpeechBackgroundBuilder; overload;
      function BorderColor(aV: TAlphaColor): TNeoDialogSpeechBackgroundBuilder;
      function Thickness(aV: Single): TNeoDialogSpeechBackgroundBuilder;
      function Done: TNeoDialogSpeechBuilder;
   end;

   TNeoDialogSpeechBorderBuilder = class
   private
      FParent  : TNeoDialogSpeechBuilder;
      FBuilder : TNeoBackgroundBuilder<TNeoCorePath>;
   public
      constructor Create(aParent: TNeoDialogSpeechBuilder; aBody: TNeoWidget);
      destructor Destroy; override;
      function Width(aV: Single): TNeoDialogSpeechBorderBuilder;
      function Color(aV: TAlphaColor): TNeoDialogSpeechBorderBuilder;
      function Done: TNeoDialogSpeechBuilder;
   end;

   TNeoDialogSpeechShadowBuilder = class
   private
      FParent  : TNeoDialogSpeechBuilder;
      FBuilder : TNeoShadowBuilder<TNeoWidget>;
   public
      constructor Create(aParent: TNeoDialogSpeechBuilder; aBody: TNeoWidget);
      destructor Destroy; override;
      function Color(aV: TAlphaColor): TNeoDialogSpeechShadowBuilder;
      function Blur(aV: Single): TNeoDialogSpeechShadowBuilder;
      function OffsetY(aV: Single): TNeoDialogSpeechShadowBuilder;
      function OffsetX(aV: Single): TNeoDialogSpeechShadowBuilder;
      function Done: TNeoDialogSpeechBuilder;
   end;

   TNeoDialogSpeechMicBuilder = class
   private
      FParent : TNeoDialogSpeechBuilder;
      FMic    : TNeoIconButton;
   public
      constructor Create(aParent: TNeoDialogSpeechBuilder; aMic: TNeoIconButton);
      function Size(const aValue: Single): TNeoDialogSpeechMicBuilder;
      function IconName(const aValue: string): TNeoDialogSpeechMicBuilder;
      function IconColor(const aValue: TAlphaColor): TNeoDialogSpeechMicBuilder;
      function Background(const aValue: TAlphaColor): TNeoDialogSpeechMicBuilder;
      function Done: TNeoDialogSpeechBuilder;
   end;

   TNeoDialogSpeechWaitBuilder = class
   private
      FParent : TNeoDialogSpeechBuilder;
      FWait   : TNeoWaitWidget;
   public
      constructor Create(aParent: TNeoDialogSpeechBuilder; aWait: TNeoWaitWidget);
      function WaitType : TNeoWaitTypePicker<TNeoDialogSpeechWaitBuilder>;
      function WaitColor(const aValue: TAlphaColor): TNeoDialogSpeechWaitBuilder;
      function Wave: TNeoDialogSpeechWaitBuilder;
      function Size(const aValue: Single): TNeoDialogSpeechWaitBuilder;
      function Done: TNeoDialogSpeechBuilder;
   end;

   TNeoDialogSpeechPreviewBuilder = class
   private
      FParent  : TNeoDialogSpeechBuilder;
      FPreview : TNeoText;
   public
      constructor Create(aParent: TNeoDialogSpeechBuilder; aPreview: TNeoText);
      function Text: TNeoTextDefBuilder<TNeoDialogSpeechPreviewBuilder>;
      function Caption(const aValue: string): TNeoDialogSpeechPreviewBuilder;
      function Visible(const aValue: Boolean = True): TNeoDialogSpeechPreviewBuilder;
      function Done: TNeoDialogSpeechBuilder;
   end;

implementation

{ TNeoDialogSpeechFrame }

constructor TNeoDialogSpeechFrame.Create;
begin
inherited Create;
TitleBar.Visible(False);
FIsShowing    := False;
FListening    := False;
FCancelable   := True;
FShowPreview  := True;
FShowWave     := True;
FCloseOnFinal := False;
FAutoListen   := False;
FLanguage     := 'pt-BR';
FContinuous   := False;
FLastText     := '';
Align.Contents;
PropOpacity := 0.999;

OnClick(OverlayClick);
{ Overlay quase transparente (máximo alpha baixo em branco) }
Background.Color($01FFFFFF).Done;
UseThemeColors(False);
UseThemeBackground(False);
HitTest(True);

FBody := TNeoWidget.Create;
FBody
   .AutoHeight
   .UseThemeColors(False)
   .UseThemeBackground(False)
   .Bg(TAlphaColors.White)
   .Radius(24)
   .Shadow.Color($60000000).Blur(30).OffsetY(15).Done
   .Padding(24)
   .Align.Center
   .Width(320);
AddChild(FBody);

FTitle := TNeoText.Create;
FTitle
   .Text.Font.Size(18).Weight.SemiBold.Done.Align.HorizontalCenter.Done
   .Caption('Fale agora')
   .AutoHeight
   .UseTheme(False)
   .Background.None.Done
   .Align.Top
   .Margins(0, 0, 0, 8);
FBody.Child(FTitle);

FMicHost := TNeoWidget.Create;
FMicHost
   .UseTheme(False)
   .Background.None.Done
   .Align.Top
   .Height(120)
   .Margins(0, 4, 0, 8);
FBody.Child(FMicHost);

FWait := TNeoWaitWidget.Create;
FWait
   .WaitType.Wave
   .WaitColor($FFE65100)
   .Align.Center
   .Size(100, 100)
   .Visible(False);
FMicHost.Child(FWait);

FMic := TNeoIconButton.Create;
FMic
   .Icon.Name('microphone').Color($FFFFFFFF).Size(0.80).Done
   .Theme.Ignore.Done
   .Background.Color($FFE65100).Radius(40).Done
   .OnClick(MicClick)
   .Align.Center
   .Size(80, 80);
FMicHost.Child(FMic);

FPreview := TNeoText.Create;
FPreview
   .Text.Font.Size(14).Done.Align.HorizontalCenter.WordWrap(True).Done
   .Caption('')
   .AutoHeight
   .UseTheme(False)
   .Background.None.Done
   .Align.Top
   .Margins(8, 0, 8, 0)
   .Visible(True);
FBody.Child(FPreview);
end;

destructor TNeoDialogSpeechFrame.Destroy;
begin
StopListening(True);
FRecognizer := nil;
inherited;
end;

procedure TNeoDialogSpeechFrame.OverlayClick(Sender: TObject);
begin
if FCancelable then
   CloseDialog;
end;

procedure TNeoDialogSpeechFrame.CloseDialog;
begin
Hide;
end;

procedure TNeoDialogSpeechFrame.ApplyListeningUI(const aListening: Boolean);
begin
FListening := aListening;
if FShowWave and (FWait <> nil) then
   begin
   FWait.Visible(aListening);
   if aListening then
      FWait.Start
   else
      FWait.Stop;
   end
else if FWait <> nil then
   begin
   FWait.Visible(False);
   FWait.Stop;
   end;

if FMic <> nil then
   begin
   if aListening then
      FMic.Icon.Name('microphone').Done
   else
      FMic.Icon.Name('microphone').Done;
   end;

if FPreview <> nil then
   FPreview.Visible(FShowPreview);
end;

procedure TNeoDialogSpeechFrame.EnsureRecognizer;
begin
if FRecognizer <> nil then
   Exit;
FRecognizer := Hardware.SpeechRecognizer
   .Language(FLanguage)
   .Continuous(FContinuous)
   .OnTranscription(
      procedure(aText: string; aIsFinal: Boolean)
      begin
      HandleTranscription(aText, aIsFinal);
      end)
   .OnError(
      procedure(aMsg: string)
      begin
      HandleError(aMsg);
      end);
end;

procedure TNeoDialogSpeechFrame.StartListening;
begin
EnsureRecognizer;
FRecognizer
   .Language(FLanguage)
   .Continuous(FContinuous);
ApplyListeningUI(True);
FRecognizer.Start;
end;

procedure TNeoDialogSpeechFrame.StopListening(const aCancel: Boolean);
begin
if FRecognizer <> nil then
   begin
   if aCancel then
      FRecognizer.Cancel
   else
      FRecognizer.Stop;
   end;
ApplyListeningUI(False);
end;

procedure TNeoDialogSpeechFrame.MicClick;
begin
if FListening then
   StopListening(False)
else
   StartListening;
end;

procedure TNeoDialogSpeechFrame.HandleTranscription(const aText: string; const aIsFinal: Boolean);
begin
FLastText := aText;
if FShowPreview and (FPreview <> nil) then
   FPreview.Caption(aText);

if Assigned(FOnTranscription) then
   FOnTranscription(aText, aIsFinal);

if aIsFinal then
   begin
   if Assigned(FOnFinal) then
      FOnFinal(aText);
   if FCloseOnFinal then
      CloseDialog;
   end
else if Assigned(FOnPartial) then
   FOnPartial(aText);
end;

procedure TNeoDialogSpeechFrame.HandleError(const aMsg: string);
begin
if not FContinuous then
   ApplyListeningUI(False);
if Assigned(FOnError) then
   FOnError(aMsg);
end;

procedure TNeoDialogSpeechFrame.DoActivate;
begin
inherited;
FIsShowing := True;
SetLength(FAnimIds, 0);

FBody.Opacity(0);
if FBody.PropWidth <= 0 then
   FBody.Width(PropWidth * 0.85);
FBody.DoAlign;
Realign;

PropOpacity := 0;
FAnimIds := FAnimIds + [TNeoAnimator.Setup
   .StartFrom(0)
   .FinishAt(0.999)
   .Duration(0.4)
   .AniType.EaseOut
   .Interpolation.Quartic
   .AnimateFloat(
      procedure(aIdx: Integer; aV: Single)
      begin
      SetPropOpacity(aV);
      end)
   .Start];

FAnimIds := FAnimIds + [TNeoAnimator.Setup
   .StartFrom(0)
   .FinishAt(1)
   .Duration(0.6)
   .AniType.EaseOut
   .Interpolation.Back
   .AnimateFloat(
      procedure(aIdx: Integer; aV: Single)
      begin
      FBody.Opacity(aV);
      end)
   .OnFinish(
      procedure
      begin
      if TNeoCoreControl.ActiveRender <> nil then
         TNeoCoreControl.ActiveRender.NeedRebuildList;
      if FAutoListen then
         StartListening;
      end)
   .Start];

ApplyListeningUI(False);
if FPreview <> nil then
   FPreview.Visible(FShowPreview);
end;

procedure TNeoDialogSpeechFrame.Hide;
var
   I: Integer;
begin
if not FIsShowing then
   Exit;
FIsShowing := False;
StopListening(True);

for I := Low(FAnimIds) to High(FAnimIds) do
   TNeoAnimator.CancelAnimation(FAnimIds[I]);
SetLength(FAnimIds, 0);

TNeoAnimator.Setup
   .StartFrom(0.999)
   .FinishAt(0)
   .Duration(0.2)
   .AniType.EaseIn
   .Interpolation.Quartic
   .OnFinish(
      procedure
      begin
      inherited Hide;
      if TNeoCoreControl.ActiveRender <> nil then
         TNeoCoreControl.ActiveRender.NeedRebuildList;
      end)
   .AnimateFloat(
      procedure(aIdx: Integer; aV: Single)
      begin
      SetPropOpacity(aV);
      FBody.Opacity(aV);
      end)
   .Start;
end;

{ TNeoDialogSpeechBuilder }

constructor TNeoDialogSpeechBuilder.Create;
begin
inherited Create;
FIsEditing := False;
EnsureFrame;
end;

constructor TNeoDialogSpeechBuilder.Create(const aName: string);
var
   LFrame: INeoFrame;
begin
inherited Create;
FName := aName;
LFrame := TNeoFrameManager.Current.Frame(aName);
if Assigned(LFrame) and (LFrame is TNeoDialogSpeechFrame) then
   begin
   FFrame := TNeoDialogSpeechFrame(LFrame);
   FIsEditing := True;
   end
else
   begin
   EnsureFrame;
   FFrame.Name(aName);
   end;
end;

procedure TNeoDialogSpeechBuilder.EnsureFrame;
begin
if FFrame = nil then
   begin
   FFrame := TNeoDialogSpeechFrame.Create;
   if FName <> '' then
      FFrame.Name(FName);
   FFrame.FreeOnHide(True);
   end;
end;

function TNeoDialogSpeechBuilder.Frame: TNeoDialogSpeechFrame;
begin
Result := FFrame;
end;

function TNeoDialogSpeechBuilder.Name(const aValue: string): TNeoDialogSpeechBuilder;
begin
FName := aValue;
FFrame.Name(aValue);
Result := Self;
end;

function TNeoDialogSpeechBuilder.Title(const aValue: string): TNeoDialogSpeechBuilder;
begin
FFrame.TitleLabel.Caption(aValue);
Result := Self;
end;

function TNeoDialogSpeechBuilder.Language(const aValue: string): TNeoDialogSpeechBuilder;
begin
FFrame.Language := aValue;
Result := Self;
end;

function TNeoDialogSpeechBuilder.Continuous(const aValue: Boolean): TNeoDialogSpeechBuilder;
begin
FFrame.Continuous := aValue;
Result := Self;
end;

function TNeoDialogSpeechBuilder.ShowPreview(const aValue: Boolean): TNeoDialogSpeechBuilder;
begin
FFrame.ShowPreview := aValue;
FFrame.PreviewLabel.Visible(aValue);
Result := Self;
end;

function TNeoDialogSpeechBuilder.ShowWave(const aValue: Boolean): TNeoDialogSpeechBuilder;
begin
FFrame.ShowWave := aValue;
Result := Self;
end;

function TNeoDialogSpeechBuilder.Cancelable(const aValue: Boolean): TNeoDialogSpeechBuilder;
begin
FFrame.Cancelable := aValue;
Result := Self;
end;

function TNeoDialogSpeechBuilder.CloseOnFinal(const aValue: Boolean): TNeoDialogSpeechBuilder;
begin
FFrame.CloseOnFinal := aValue;
Result := Self;
end;

function TNeoDialogSpeechBuilder.AutoListen(const aValue: Boolean): TNeoDialogSpeechBuilder;
begin
FFrame.AutoListen := aValue;
Result := Self;
end;

function TNeoDialogSpeechBuilder.FreeOnHide(const aValue: Boolean): TNeoDialogSpeechBuilder;
begin
FFrame.FreeOnHide(aValue);
Result := Self;
end;

function TNeoDialogSpeechBuilder.Background: TNeoDialogSpeechBackgroundBuilder;
begin
Result := TNeoDialogSpeechBackgroundBuilder.Create(Self, FFrame.Body);
end;

function TNeoDialogSpeechBuilder.Border: TNeoDialogSpeechBorderBuilder;
begin
Result := TNeoDialogSpeechBorderBuilder.Create(Self, FFrame.Body);
end;

function TNeoDialogSpeechBuilder.Shadow: TNeoDialogSpeechShadowBuilder;
begin
Result := TNeoDialogSpeechShadowBuilder.Create(Self, FFrame.Body);
end;

function TNeoDialogSpeechBuilder.Mic: TNeoDialogSpeechMicBuilder;
begin
Result := TNeoDialogSpeechMicBuilder.Create(Self, FFrame.MicButton);
end;

function TNeoDialogSpeechBuilder.Wait: TNeoDialogSpeechWaitBuilder;
begin
Result := TNeoDialogSpeechWaitBuilder.Create(Self, FFrame.WaitWidget);
end;

function TNeoDialogSpeechBuilder.Preview: TNeoDialogSpeechPreviewBuilder;
begin
Result := TNeoDialogSpeechPreviewBuilder.Create(Self, FFrame.PreviewLabel);
end;

function TNeoDialogSpeechBuilder.TitleStyle: TNeoTextDefBuilder<TNeoDialogSpeechBuilder>;
begin
Result := TNeoTextDefBuilder<TNeoDialogSpeechBuilder>.Create(Self, FFrame.TitleLabel.PropTextSettings);
end;

function TNeoDialogSpeechBuilder.OnPartial(const aProc: TProc<string>): TNeoDialogSpeechBuilder;
begin
FFrame.OnPartial := aProc;
Result := Self;
end;

function TNeoDialogSpeechBuilder.OnFinal(const aProc: TProc<string>): TNeoDialogSpeechBuilder;
begin
FFrame.OnFinal := aProc;
Result := Self;
end;

function TNeoDialogSpeechBuilder.OnError(const aProc: TProc<string>): TNeoDialogSpeechBuilder;
begin
FFrame.OnError := aProc;
Result := Self;
end;

function TNeoDialogSpeechBuilder.OnTranscription(const aProc: TProc<string, Boolean>): TNeoDialogSpeechBuilder;
begin
FFrame.OnTranscription := aProc;
Result := Self;
end;

procedure TNeoDialogSpeechBuilder.Show;
begin
if Assigned(FFrame) then
   TNeoFrameManager.Current.Show(FFrame);
end;

procedure TNeoDialogSpeechBuilder.Hide;
begin
if Assigned(FFrame) then
   FFrame.Hide;
end;

function TNeoDialogSpeechBuilder.Done: TNeoDialogSpeechBuilder;
begin
Result := Self;
end;

{ TNeoDialogSpeechBackgroundBuilder }

constructor TNeoDialogSpeechBackgroundBuilder.Create(aParent: TNeoDialogSpeechBuilder; aBody: TNeoWidget);
begin
inherited Create;
FParent  := aParent;
FBuilder := aBody.Background;
end;

destructor TNeoDialogSpeechBackgroundBuilder.Destroy;
begin
FBuilder.Free;
inherited;
end;

function TNeoDialogSpeechBackgroundBuilder.Color(aV: TAlphaColor): TNeoDialogSpeechBackgroundBuilder;
begin
FBuilder.Color(aV);
Result := Self;
end;

function TNeoDialogSpeechBackgroundBuilder.Radius(aV: Single): TNeoDialogSpeechBackgroundBuilder;
begin
FBuilder.Radius(aV);
Result := Self;
end;

function TNeoDialogSpeechBackgroundBuilder.Radius(aTL, aTR, aBR, aBL: Single): TNeoDialogSpeechBackgroundBuilder;
begin
FBuilder.Radius(aTL, aTR, aBR, aBL);
Result := Self;
end;

function TNeoDialogSpeechBackgroundBuilder.BorderColor(aV: TAlphaColor): TNeoDialogSpeechBackgroundBuilder;
begin
FBuilder.BorderColor(aV);
Result := Self;
end;

function TNeoDialogSpeechBackgroundBuilder.Thickness(aV: Single): TNeoDialogSpeechBackgroundBuilder;
begin
FBuilder.Thickness(aV);
Result := Self;
end;

function TNeoDialogSpeechBackgroundBuilder.Done: TNeoDialogSpeechBuilder;
begin
FBuilder.Done;
Result := FParent;
Free;
end;

{ TNeoDialogSpeechBorderBuilder }

constructor TNeoDialogSpeechBorderBuilder.Create(aParent: TNeoDialogSpeechBuilder; aBody: TNeoWidget);
begin
inherited Create;
FParent  := aParent;
FBuilder := aBody.Background;
end;

destructor TNeoDialogSpeechBorderBuilder.Destroy;
begin
FBuilder.Free;
inherited;
end;

function TNeoDialogSpeechBorderBuilder.Width(aV: Single): TNeoDialogSpeechBorderBuilder;
begin
FBuilder.Thickness(aV);
Result := Self;
end;

function TNeoDialogSpeechBorderBuilder.Color(aV: TAlphaColor): TNeoDialogSpeechBorderBuilder;
begin
FBuilder.BorderColor(aV);
Result := Self;
end;

function TNeoDialogSpeechBorderBuilder.Done: TNeoDialogSpeechBuilder;
begin
FBuilder.Done;
Result := FParent;
Free;
end;

{ TNeoDialogSpeechShadowBuilder }

constructor TNeoDialogSpeechShadowBuilder.Create(aParent: TNeoDialogSpeechBuilder; aBody: TNeoWidget);
begin
inherited Create;
FParent  := aParent;
FBuilder := TNeoShadowBuilder<TNeoWidget>.Create(aBody);
end;

destructor TNeoDialogSpeechShadowBuilder.Destroy;
begin
FBuilder.Free;
inherited;
end;

function TNeoDialogSpeechShadowBuilder.Color(aV: TAlphaColor): TNeoDialogSpeechShadowBuilder;
begin
FBuilder.Color(aV);
Result := Self;
end;

function TNeoDialogSpeechShadowBuilder.Blur(aV: Single): TNeoDialogSpeechShadowBuilder;
begin
FBuilder.Blur(aV);
Result := Self;
end;

function TNeoDialogSpeechShadowBuilder.OffsetY(aV: Single): TNeoDialogSpeechShadowBuilder;
begin
FBuilder.OffsetY(aV);
Result := Self;
end;

function TNeoDialogSpeechShadowBuilder.OffsetX(aV: Single): TNeoDialogSpeechShadowBuilder;
begin
FBuilder.OffsetX(aV);
Result := Self;
end;

function TNeoDialogSpeechShadowBuilder.Done: TNeoDialogSpeechBuilder;
begin
FBuilder.Done;
Result := FParent;
Free;
end;

{ TNeoDialogSpeechMicBuilder }

constructor TNeoDialogSpeechMicBuilder.Create(aParent: TNeoDialogSpeechBuilder; aMic: TNeoIconButton);
begin
inherited Create;
FParent := aParent;
FMic    := aMic;
end;

function TNeoDialogSpeechMicBuilder.Size(const aValue: Single): TNeoDialogSpeechMicBuilder;
begin
FMic.Size(aValue, aValue);
FMic.Background.Radius(aValue * 0.5).Done;
Result := Self;
end;

function TNeoDialogSpeechMicBuilder.IconName(const aValue: string): TNeoDialogSpeechMicBuilder;
begin
FMic.Icon.Name(aValue).Done;
Result := Self;
end;

function TNeoDialogSpeechMicBuilder.IconColor(const aValue: TAlphaColor): TNeoDialogSpeechMicBuilder;
begin
FMic.Icon.Color(aValue).Done;
Result := Self;
end;

function TNeoDialogSpeechMicBuilder.Background(const aValue: TAlphaColor): TNeoDialogSpeechMicBuilder;
begin
FMic.Background.Color(aValue).Done;
Result := Self;
end;

function TNeoDialogSpeechMicBuilder.Done: TNeoDialogSpeechBuilder;
begin
Result := FParent;
Free;
end;

{ TNeoDialogSpeechWaitBuilder }

constructor TNeoDialogSpeechWaitBuilder.Create(aParent: TNeoDialogSpeechBuilder; aWait: TNeoWaitWidget);
begin
inherited Create;
FParent := aParent;
FWait   := aWait;
end;

Function TNeoDialogSpeechWaitBuilder.WaitType : TNeoWaitTypePicker<TNeoDialogSpeechWaitBuilder>;
Begin
Result := TNeoWaitTypePicker<TNeoDialogSpeechWaitBuilder>.Create(
   Procedure(aValue : TNeoWaitType)
   Begin
   FWait.PropWaitType := aValue;
   End, Self);
End;

function TNeoDialogSpeechWaitBuilder.WaitColor(const aValue: TAlphaColor): TNeoDialogSpeechWaitBuilder;
begin
FWait.WaitColor(aValue);
Result := Self;
end;

function TNeoDialogSpeechWaitBuilder.Wave: TNeoDialogSpeechWaitBuilder;
begin
FWait.PropWaitType := TNeoWaitType.Wave;
Result := Self;
end;

function TNeoDialogSpeechWaitBuilder.Size(const aValue: Single): TNeoDialogSpeechWaitBuilder;
begin
FWait.Size(aValue, aValue * 0.55);
Result := Self;
end;

function TNeoDialogSpeechWaitBuilder.Done: TNeoDialogSpeechBuilder;
begin
Result := FParent;
Free;
end;

{ TNeoDialogSpeechPreviewBuilder }

constructor TNeoDialogSpeechPreviewBuilder.Create(aParent: TNeoDialogSpeechBuilder; aPreview: TNeoText);
begin
inherited Create;
FParent  := aParent;
FPreview := aPreview;
end;

function TNeoDialogSpeechPreviewBuilder.Text: TNeoTextDefBuilder<TNeoDialogSpeechPreviewBuilder>;
begin
Result := TNeoTextDefBuilder<TNeoDialogSpeechPreviewBuilder>.Create(Self, FPreview.PropTextSettings);
end;

function TNeoDialogSpeechPreviewBuilder.Caption(const aValue: string): TNeoDialogSpeechPreviewBuilder;
begin
FPreview.Caption(aValue);
Result := Self;
end;

function TNeoDialogSpeechPreviewBuilder.Visible(const aValue: Boolean): TNeoDialogSpeechPreviewBuilder;
begin
FParent.Frame.ShowPreview := aValue;
FPreview.Visible(aValue);
Result := Self;
end;

function TNeoDialogSpeechPreviewBuilder.Done: TNeoDialogSpeechBuilder;
begin
Result := FParent;
Free;
end;

end.
