Unit NeoUI.Frame.IDE;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   FMX.Forms,
   FMX.Types,
   FMX.Controls,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.FrameBase,
   NeoUI.FrameTransition,
   NeoUI.TitleBar,
   NeoUI.FrameManager;

Type
   TNeoIDEFrameMessageEvent = Procedure(Sender: TObject; const aMessage: INeoMessage) of object;
   TNeoIDEFrameEvent = Procedure(Sender: TObject; aFrame: TNeoFrameBase) of object;

   TNeoIDEFrameAnimationSettings = Class(TPersistent)
   Private
      FShowTransition : TNeoFrameTransitionKind;
      FHideTransition : TNeoFrameTransitionKind;
      FDuration       : Single;
      FInterpolation  : TNeoFrameInterpolation;
   Public
      Constructor Create;
      Procedure Assign(Source: TPersistent); Override;
   Published
      Property ShowTransition : TNeoFrameTransitionKind Read FShowTransition Write FShowTransition Default TNeoFrameTransitionKind.None;
      Property HideTransition : TNeoFrameTransitionKind Read FHideTransition Write FHideTransition Default TNeoFrameTransitionKind.None;
      Property Duration       : Single                 Read FDuration       Write FDuration;
      Property Interpolation  : TNeoFrameInterpolation  Read FInterpolation  Write FInterpolation  Default TNeoFrameInterpolation.Back;
   End;

   TNeoIDEFrameTitleBarSettings = Class(TPersistent)
   Private
      FVisible             : Boolean;
      FBackButtonVisible   : Boolean;
      FBackButtonEnabled   : Boolean;
      FActionButtonVisible : Boolean;
   Public
      Constructor Create;
      Procedure Assign(Source: TPersistent); Override;
   Published
      Property Visible             : Boolean Read FVisible             Write FVisible             Default True;
      Property BackButtonVisible   : Boolean Read FBackButtonVisible   Write FBackButtonVisible   Default True;
      Property BackButtonEnabled   : Boolean Read FBackButtonEnabled   Write FBackButtonEnabled   Default True;
      Property ActionButtonVisible : Boolean Read FActionButtonVisible Write FActionButtonVisible Default True;
   End;

   TNeoIDEFrame = Class(TControl, IControl)
   Private
      { Background / Layout }
      FBackgroundColor : TAlphaColor;
      FCornerRadius    : Single;
      FMargins         : TBounds;
      FPadding         : TBounds;
      FStatusBarColor  : TAlphaColor;
      FNaviBarColor    : TAlphaColor;

      { Grupos }
      FAnimationSettings : TNeoIDEFrameAnimationSettings;
      FTitleBarSettings  : TNeoIDEFrameTitleBarSettings;

      { Events }
      FOnShow                    : TNeoIDEFrameEvent;
      FOnHide                    : TNeoIDEFrameEvent;
      FOnActivate                : TNeoIDEFrameEvent;
      FOnDeactivate              : TNeoIDEFrameEvent;
      FOnCreate                  : TNeoIDEFrameEvent;
      FOnDestroy                 : TNeoIDEFrameEvent;
      FOnTitleBarButtonClick     : TNeoTitleBarButtonEvent;
      FOnTitleBarButtonLongClick : TNeoTitleBarButtonEvent;
      FOnReceiveMessage          : TNeoIDEFrameMessageEvent;

      Procedure SetMargins(const Value: TBounds);
      Procedure SetPadding(const Value: TBounds);
      Procedure SetBackgroundColor(const Value: TAlphaColor);
      Procedure SetCornerRadius(const Value: Single);
      Procedure SetStatusBarColor(const Value: TAlphaColor);
      Procedure SetNaviBarColor(const Value: TAlphaColor);
      Procedure SetAnimationSettings(const Value: TNeoIDEFrameAnimationSettings);
      Procedure SetTitleBarSettings(const Value: TNeoIDEFrameTitleBarSettings);

      Procedure MarginsChanged(Sender: TObject);
      Procedure PaddingChanged(Sender: TObject);
      Procedure SetOnTitleBarButtonClick(const Value: TNeoTitleBarButtonEvent);
      Procedure SetOnTitleBarButtonLongClick(const Value: TNeoTitleBarButtonEvent);

      Procedure FrameBaseShow(Sender: TObject);
      Procedure FrameBaseHide(Sender: TObject);
      Procedure FrameBaseActivate(Sender: TObject);
      Procedure FrameBaseDeactivate(Sender: TObject);
   Protected
      FFrameBase : TNeoFrameBase;
      Function CreateFrameBase: TNeoFrameBase; Virtual;
      Procedure Loaded; Override;
      Procedure Paint; Override;
      function CheckHitTest(const AHitTest: Boolean): Boolean; override;
   Public
      Constructor Create(AOwner: TComponent); Override;
      Destructor Destroy; Override;
      function IControl.GetVisible = ShouldTestMouseHits;
      procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
      function ShouldTestMouseHits: Boolean; override;
      Property FrameBase: TNeoFrameBase Read FFrameBase;
   Published
      Property Align;
      Property Anchors;
      Property Position;
      Property Size;
      property Height;
      Property Width;
      Property Visible;

      Property BackgroundColor : TAlphaColor Read FBackgroundColor Write SetBackgroundColor Default TAlphaColorRec.White;
      Property CornerRadius    : Single      Read FCornerRadius    Write SetCornerRadius;
      Property Margins         : TBounds     Read FMargins         Write SetMargins;
      Property Padding         : TBounds     Read FPadding         Write SetPadding;
      Property StatusBarColor  : TAlphaColor Read FStatusBarColor  Write SetStatusBarColor Default TAlphaColorRec.Null;
      Property NaviBarColor    : TAlphaColor Read FNaviBarColor    Write SetNaviBarColor   Default TAlphaColorRec.Null;

      Property AppAnimation    : TNeoIDEFrameAnimationSettings Read FAnimationSettings Write SetAnimationSettings;
      Property AppTitleBar     : TNeoIDEFrameTitleBarSettings  Read FTitleBarSettings  Write SetTitleBarSettings;

      { Eventos }
      Property OnCreate                 : TNeoIDEFrameEvent               Read FOnCreate                  Write FOnCreate;
      Property OnDestroy                : TNeoIDEFrameEvent               Read FOnDestroy                 Write FOnDestroy;
      Property OnShow                   : TNeoIDEFrameEvent               Read FOnShow                    Write FOnShow;
      Property OnHide                   : TNeoIDEFrameEvent               Read FOnHide                    Write FOnHide;
      Property OnActivate               : TNeoIDEFrameEvent               Read FOnActivate                Write FOnActivate;
      Property OnDeactivate             : TNeoIDEFrameEvent               Read FOnDeactivate              Write FOnDeactivate;
      Property OnTitleBarButtonClick    : TNeoTitleBarButtonEvent     Read FOnTitleBarButtonClick     Write SetOnTitleBarButtonClick;
      Property OnTitleBarButtonLongClick: TNeoTitleBarButtonEvent     Read FOnTitleBarButtonLongClick Write SetOnTitleBarButtonLongClick;
      Property OnReceiveMessage         : TNeoIDEFrameMessageEvent    Read FOnReceiveMessage          Write FOnReceiveMessage;
   End;

Implementation

Procedure TNeoIDEFrame.SetOnTitleBarButtonClick(const Value: TNeoTitleBarButtonEvent);
Begin
FOnTitleBarButtonClick := Value;
If Assigned(FFrameBase) Then
   FFrameBase.ClickTitleButton(Value);
End;

Procedure TNeoIDEFrame.SetOnTitleBarButtonLongClick(const Value: TNeoTitleBarButtonEvent);
Begin
FOnTitleBarButtonLongClick := Value;
If Assigned(FFrameBase) Then
   FFrameBase.LongClickTitleButton(Value);
End;

{ TNeoIDEFrameAnimationSettings }

Constructor TNeoIDEFrameAnimationSettings.Create;
Begin
Inherited Create;
FShowTransition := TNeoFrameTransitionKind.None;
FHideTransition := TNeoFrameTransitionKind.None;
FDuration       := 0.3;
FInterpolation  := TNeoFrameInterpolation.Back;
End;

Procedure TNeoIDEFrameAnimationSettings.Assign(Source: TPersistent);
Begin
If Source Is TNeoIDEFrameAnimationSettings Then
   Begin
   FShowTransition := TNeoIDEFrameAnimationSettings(Source).ShowTransition;
   FHideTransition := TNeoIDEFrameAnimationSettings(Source).HideTransition;
   FDuration       := TNeoIDEFrameAnimationSettings(Source).Duration;
   FInterpolation  := TNeoIDEFrameAnimationSettings(Source).Interpolation;
   End
Else
   Inherited;
End;

{ TNeoIDEFrameTitleBarSettings }

Constructor TNeoIDEFrameTitleBarSettings.Create;
Begin
Inherited Create;
FVisible             := True;
FBackButtonVisible   := True;
FBackButtonEnabled   := True;
FActionButtonVisible := True;
End;

Procedure TNeoIDEFrameTitleBarSettings.Assign(Source: TPersistent);
Begin
If Source Is TNeoIDEFrameTitleBarSettings Then
   Begin
   FVisible             := TNeoIDEFrameTitleBarSettings(Source).Visible;
   FBackButtonVisible   := TNeoIDEFrameTitleBarSettings(Source).BackButtonVisible;
   FBackButtonEnabled   := TNeoIDEFrameTitleBarSettings(Source).BackButtonEnabled;
   FActionButtonVisible := TNeoIDEFrameTitleBarSettings(Source).ActionButtonVisible;
   End
Else
   Inherited;
End;

{ TNeoIDEFrame }

Constructor TNeoIDEFrame.Create(AOwner: TComponent);
var
   LRoot : IRoot;
Begin
Inherited;
Locked               := True;
if (AOwner <> nil) and (IInterface(AOwner).QueryInterface(IRoot, LRoot) = S_OK) then
    Self.SetRoot(LRoot);
Size.PlatformDefault := False;
EnableExecuteAction  := False;
FMargins             := TBounds.Create(RectF(0, 0, 0, 0));
FMargins.OnChange    := MarginsChanged;
FPadding             := TBounds.Create(RectF(0, 0, 0, 0));
FPadding.OnChange    := PaddingChanged;
FAnimationSettings   := TNeoIDEFrameAnimationSettings.Create;
FTitleBarSettings    := TNeoIDEFrameTitleBarSettings.Create;
FBackgroundColor     := TAlphaColorRec.White;
FCornerRadius        := 0;
FStatusBarColor      := TAlphaColorRec.Null;
FNaviBarColor        := TAlphaColorRec.Null;

{ Criação do FrameBase em Design e Runtime }
FFrameBase := CreateFrameBase;
FFrameBase.Name(Self.Name);

if (ClassType <> TNeoIDEFrame) and not (csDesignInstance in ComponentState) then
   begin
   if not InitInheritedComponent(Self, TNeoIDEFrame) then
      raise EResNotFound.CreateFmt('SResNotFound', [ClassName]);
   end
Else
   Begin
   Width  := 320;
   Height := 430;
   End;
End;

Destructor TNeoIDEFrame.Destroy;
Begin
If Not (csDesigning In ComponentState) Then
   Begin
   If Assigned(FOnDestroy) Then
      FOnDestroy(Self, FFrameBase);
   End;

FAnimationSettings.Free;
FTitleBarSettings.Free;
FMargins.Free;
FPadding.Free;
Inherited Destroy;
End;

function TNeoIDEFrame.CreateFrameBase: TNeoFrameBase;
Begin
Result := TNeoFrameBase.Create;
End;

function TNeoIDEFrame.CheckHitTest(const AHitTest: Boolean): Boolean;
begin
Result := AHitTest;
if csDesigning in ComponentState then
   begin
   if Visible then Result := True;
   if (Parent <> nil) and not Supports(Parent, IDesignerForm) and FLocked then Result := False;
   end;
end;
procedure TNeoIDEFrame.GetChildren(Proc: TGetChildProc; Root: TComponent);
var
   I              : Integer;
   OwnedComponent : TComponent;
begin
inherited GetChildren(Proc, Root);
if Root = Self then
   for I := 0 to ComponentCount - 1 do
      begin
      OwnedComponent := Components[I];
      if not OwnedComponent.HasParent then Proc(OwnedComponent);
      end;
end;

function TNeoIDEFrame.ShouldTestMouseHits: Boolean;
begin
Result := inherited or ((csDesigning in ComponentState) and Supports(Root, IDesignerForm));
end;

Procedure TNeoIDEFrame.MarginsChanged(Sender: TObject);
Begin
if Assigned(FFrameBase) then
   FFrameBase.Margins(FMargins.Left, FMargins.Top, FMargins.Right, FMargins.Bottom);
End;

Procedure TNeoIDEFrame.PaddingChanged(Sender: TObject);
Begin
if Assigned(FFrameBase) then
   FFrameBase.Padding(FPadding.Left, FPadding.Top, FPadding.Right, FPadding.Bottom);
End;

Procedure TNeoIDEFrame.SetMargins(const Value: TBounds);
Begin
FMargins.Assign(Value);
End;

Procedure TNeoIDEFrame.SetPadding(const Value: TBounds);
Begin
FPadding.Assign(Value);
End;

Procedure TNeoIDEFrame.SetBackgroundColor(const Value: TAlphaColor);
Begin
If FBackgroundColor <> Value Then
   Begin
   FBackgroundColor := Value;
   if Assigned(FFrameBase) then FFrameBase.Background.Color(Value).Done;
   Repaint;
   End;
End;

Procedure TNeoIDEFrame.SetCornerRadius(const Value: Single);
Begin
If FCornerRadius <> Value Then
   Begin
   FCornerRadius := Value;
   if Assigned(FFrameBase) then FFrameBase.Background.Radius(Value).Done;
   Repaint;
   End;
End;

Procedure TNeoIDEFrame.SetStatusBarColor(const Value: TAlphaColor);
Begin
FStatusBarColor := Value;
If Assigned(FFrameBase) Then FFrameBase.StatusBarColor(Value);
End;

Procedure TNeoIDEFrame.SetNaviBarColor(const Value: TAlphaColor);
Begin
FNaviBarColor := Value;
If Assigned(FFrameBase) Then FFrameBase.NaviBarColor(Value);
End;

Procedure TNeoIDEFrame.SetAnimationSettings(const Value: TNeoIDEFrameAnimationSettings);
Begin
FAnimationSettings.Assign(Value);
End;

Procedure TNeoIDEFrame.SetTitleBarSettings(const Value: TNeoIDEFrameTitleBarSettings);
Begin
FTitleBarSettings.Assign(Value);
End;

Procedure TNeoIDEFrame.Loaded;
Begin
Inherited Loaded;
If (csDesigning In ComponentState) Then
   Exit;
FFrameBase
   .Background.Color(FBackgroundColor).Radius(FCornerRadius).Done
   .Margins(FMargins.Left, FMargins.Top, FMargins.Right, FMargins.Bottom)
   .Padding(FPadding.Left, FPadding.Top, FPadding.Right, FPadding.Bottom)
   .Name(Self.Name);

FFrameBase.StatusBarColor(FStatusBarColor);
FFrameBase.NaviBarColor(FNaviBarColor);

If (FAnimationSettings.ShowTransition <> TNeoFrameTransitionKind.None) Or
   (FAnimationSettings.HideTransition <> TNeoFrameTransitionKind.None) Then
   FFrameBase.ApplyAnimation(
      FAnimationSettings.ShowTransition,
      FAnimationSettings.HideTransition,
      FAnimationSettings.Duration,
      FAnimationSettings.Interpolation,
      TNeoFrameCoverBehavior.Stay,
      True, True, True, True, True);

FFrameBase.TitleBarSettings.Back.Enabled := FTitleBarSettings.BackButtonEnabled;
FFrameBase.TitleBar
   .Visible(FTitleBarSettings.Visible)
   .Back.Visible(FTitleBarSettings.BackButtonVisible).Done
   .Action.Visible(FTitleBarSettings.ActionButtonVisible).Done
   .Done;

If Assigned(FOnTitleBarButtonClick) Then
   FFrameBase.ClickTitleButton(FOnTitleBarButtonClick);
If Assigned(FOnTitleBarButtonLongClick) Then
   FFrameBase.LongClickTitleButton(FOnTitleBarButtonLongClick);

FFrameBase.OnShow       := FrameBaseShow;
FFrameBase.OnHide       := FrameBaseHide;
FFrameBase.OnActivate   := FrameBaseActivate;
FFrameBase.OnDeactivate := FrameBaseDeactivate;

TNeoFrameManager.RegisterInstance(FFrameBase.PropName, FFrameBase);

If Assigned(FOnCreate) Then
   FOnCreate(Self, FFrameBase);
End;

Procedure TNeoIDEFrame.Paint;
Begin
Inherited Paint;
If (csDesigning In ComponentState) Then
   Begin
   If FBackgroundColor <> TAlphaColorRec.Null Then
      Begin
      Canvas.Fill.Color := FBackgroundColor;
      Canvas.Fill.Kind  := TBrushKind.Solid;
      Canvas.FillRect(LocalRect, FCornerRadius, FCornerRadius, AllCorners, 1.0);
      End;
   End;
End;

Procedure TNeoIDEFrame.FrameBaseShow(Sender: TObject);
Begin
If Assigned(FOnShow) Then FOnShow(Self, FFrameBase);
End;

Procedure TNeoIDEFrame.FrameBaseHide(Sender: TObject);
Begin
If Assigned(FOnHide) Then FOnHide(Self, FFrameBase);
End;

Procedure TNeoIDEFrame.FrameBaseActivate(Sender: TObject);
Begin
If Assigned(FOnActivate) Then FOnActivate(Self, FFrameBase);
End;

Procedure TNeoIDEFrame.FrameBaseDeactivate(Sender: TObject);
Begin
If Assigned(FOnDeactivate) Then FOnDeactivate(Self, FFrameBase);
End;

Initialization
RegisterClass(TNeoIDEFrame);

Finalization
UnRegisterClass(TNeoIDEFrame);

End.
