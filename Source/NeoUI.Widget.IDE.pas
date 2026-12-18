unit NeoUI.Widget.IDE;

interface

uses
   System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math, System.Rtti,
   FMX.Types, FMX.Controls, FMX.Graphics, FMX.Forms,
   NeoUI.Interfaces,
   NeoUI.WidgetBase,
   NeoUI.FrameManager,
   NeoUI.PubSub;

type
   TNeoIDEBackgroundSettings = Class(TPersistent)
   Private
      FBackgroundColor : TAlphaColor;
      FBorderColor     : TAlphaColor;
      FBorderThickness : Single;
      FCornerRadius    : Single;
      FRounded         : Boolean;
      FOnChange        : TNotifyEvent;
      
      Procedure SetBackgroundColor(Const aValue : TAlphaColor);
      Procedure SetBorderColor(Const aValue : TAlphaColor);
      Procedure SetBorderThickness(Const aValue : Single);
      Procedure SetCornerRadius(Const aValue : Single);
      Procedure SetRounded(Const aValue : Boolean);
   Protected
      Procedure DoChange;
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Property OnChange : TNotifyEvent Read FOnChange Write FOnChange;
   Published
      Property BackgroundColor : TAlphaColor Read FBackgroundColor Write SetBackgroundColor Default TAlphaColorRec.Null;
      Property BorderColor     : TAlphaColor Read FBorderColor     Write SetBorderColor     Default TAlphaColorRec.Null;
      Property BorderThickness : Single      Read FBorderThickness Write SetBorderThickness;
      Property CornerRadius    : Single      Read FCornerRadius    Write SetCornerRadius;
      Property Rounded         : Boolean     Read FRounded         Write SetRounded     Default False;
   End;

   TNeoIDEShadowSettings = Class(TPersistent)
   Private
      FColor     : TAlphaColor;
      FBlur      : Single;
      FOffsetX   : Single;
      FOffsetY   : Single;
      FOnChange  : TNotifyEvent;
      
      Procedure SetColor(Const aValue : TAlphaColor);
      Procedure SetBlur(Const aValue : Single);
      Procedure SetOffsetX(Const aValue : Single);
      Procedure SetOffsetY(Const aValue : Single);
   Protected
      Procedure DoChange;
   Public
      Constructor Create;
      Procedure Assign(Source : TPersistent); Override;
      Property OnChange : TNotifyEvent Read FOnChange Write FOnChange;
   Published
      Property Color   : TAlphaColor Read FColor   Write SetColor   Default TAlphaColorRec.Null;
      Property Blur    : Single      Read FBlur    Write SetBlur;
      Property OffsetX : Single      Read FOffsetX Write SetOffsetX;
      Property OffsetY : Single      Read FOffsetY Write SetOffsetY;
   End;

   TNeoIDEThemeSettings = Class(TPersistent)
   Private
      FUseTheme           : Boolean;
      FUseThemeBackground : Boolean;
      FOnChange           : TNotifyEvent;
      Procedure SetUseTheme(Const aValue : Boolean);
      Procedure SetUseThemeBackground(Const aValue : Boolean);
   Protected
      Procedure DoChange;
   Public
      Constructor Create;
      Property OnChange : TNotifyEvent Read FOnChange Write FOnChange;
   Published
      Property UseTheme           : Boolean Read FUseTheme           Write SetUseTheme           Default False;
      Property UseThemeBackground : Boolean Read FUseThemeBackground Write SetUseThemeBackground Default False;
   End;

   TNeoIDEWidgetEvent = Procedure(Sender : TObject; aWidget : TNeoWidget) Of Object;
   TNeoIDEMessageEvent = Procedure(Sender : TObject; Const aCommand : String; Const aPayload : TValue) Of Object;

   TNeoIDEWidget = Class(TControl, IControl)
   Private
      FWidgetBase       : TNeoWidget;
      FBackground       : TNeoIDEBackgroundSettings;
      FShadow           : TNeoIDEShadowSettings;
      FThemeSettings    : TNeoIDEThemeSettings;
      FOnCreate         : TNeoIDEWidgetEvent;
      FOnDestroy        : TNeoIDEWidgetEvent;
      FListenToMessages : TStrings;
      FOnMessageReceive : TNeoIDEMessageEvent;

      Procedure SetBackground      (Const aValue : TNeoIDEBackgroundSettings);
      Procedure SetShadow          (Const aValue : TNeoIDEShadowSettings);
      Procedure SetThemeSettings   (Const aValue : TNeoIDEThemeSettings);
      Procedure SetListenToMessages(Const aValue : TStrings);

      Procedure OnBackgroundChanged   (Sender : TObject);
      Procedure OnShadowChanged       (Sender : TObject);
      Procedure OnThemeSettingsChanged(Sender : TObject);
   Protected
      Function  CreateWidgetBase : TNeoWidget; Virtual;
      Procedure Loaded; Override;
      Procedure Paint; Override;
      Function  CheckHitTest(Const aHitTest : Boolean) : Boolean; Override;
      procedure SetName(const Value: TComponentName); override;
   Public
      Constructor Create(aOwner : TComponent); Override;
      Destructor  Destroy; Override;
      Function  IControl.GetVisible = ShouldTestMouseHits;
      Procedure GetChildren(Proc : TGetChildProc; Root : TComponent); Override;
      Function  ShouldTestMouseHits : Boolean; Override;
      Property  WidgetBase : TNeoWidget Read FWidgetBase;
   Published
      Property Align;
      Property Anchors;
      Property Position;
      Property Size;
      Property Height;
      Property Width;
      Property Visible;
      Property Margins;
      Property Padding;

      Property Background       : TNeoIDEBackgroundSettings Read FBackground        Write SetBackground;
      Property Shadow           : TNeoIDEShadowSettings     Read FShadow            Write SetShadow;
      Property ThemeSettings    : TNeoIDEThemeSettings      Read FThemeSettings     Write SetThemeSettings;
      Property ListenToMessages : TStrings                 Read FListenToMessages  Write SetListenToMessages;

      Property OnCreate         : TNeoIDEWidgetEvent        Read FOnCreate          Write FOnCreate;
      Property OnDestroy        : TNeoIDEWidgetEvent        Read FOnDestroy         Write FOnDestroy;
      Property OnMessageReceive : TNeoIDEMessageEvent       Read FOnMessageReceive  Write FOnMessageReceive;
   End;

   TNeoIDEClickableWidgetEvent = Procedure(Sender : TObject; aWidget : TNeoClickableWidget) Of Object;

   TNeoIDEClickableWidget = Class(TNeoIDEWidget)
   Private
      FOnClick         : TNotifyEvent;
      FOnLongClick     : TNotifyEvent;
      FClickOpenFrame  : String;
      FClickCloseFrame : String;
      FLongOpenFrame   : String;
      FLongCloseFrame  : String;
      FToFrame         : String;
      FCommand         : String;
      FPayload         : String;
      FLongToFrame     : String;
      FLongCommand     : String;
      FLongPayload     : String;
      Procedure DoNativeClick(Sender : TObject);
      Procedure DoNativeLongClick(Sender : TObject);
   Protected
      Function  CreateWidgetBase : TNeoWidget; Override;
      Procedure Loaded; Override;
   Published
      Property OnClick         : TNotifyEvent Read FOnClick         Write FOnClick;
      Property OnLongClick     : TNotifyEvent Read FOnLongClick     Write FOnLongClick;
      Property ClickOpenFrame  : String       Read FClickOpenFrame  Write FClickOpenFrame;
      Property ClickCloseFrame : String       Read FClickCloseFrame Write FClickCloseFrame;
      Property LongOpenFrame   : String       Read FLongOpenFrame   Write FLongOpenFrame;
      Property LongCloseFrame  : String       Read FLongCloseFrame  Write FLongCloseFrame;
      Property MsgToFrame      : String       Read FToFrame         Write FToFrame;
      Property MsgCommand      : String       Read FCommand         Write FCommand;
      Property MsgPayload      : String       Read FPayload         Write FPayload;
      Property MsgLongToFrame  : String       Read FLongToFrame     Write FLongToFrame;
      Property MsgLongCommand  : String       Read FLongCommand     Write FLongCommand;
      Property MsgLongPayload  : String       Read FLongPayload     Write FLongPayload;
      Property HitTest Default True;
   End;

implementation

{ TNeoIDEBackgroundSettings }

Constructor TNeoIDEBackgroundSettings.Create;
Begin
Inherited Create;
FBackgroundColor := TAlphaColorRec.Null;
FBorderColor     := TAlphaColorRec.Null;
FBorderThickness := 0;
FCornerRadius    := 0;
FRounded         := False;
End;

Procedure TNeoIDEBackgroundSettings.Assign(Source : TPersistent);
Begin
If Source Is TNeoIDEBackgroundSettings Then
   Begin
   FBackgroundColor := TNeoIDEBackgroundSettings(Source).BackgroundColor;
   FBorderColor     := TNeoIDEBackgroundSettings(Source).BorderColor;
   FBorderThickness := TNeoIDEBackgroundSettings(Source).BorderThickness;
   FCornerRadius    := TNeoIDEBackgroundSettings(Source).CornerRadius;
   FRounded         := TNeoIDEBackgroundSettings(Source).Rounded;
   DoChange;
   End
Else
   Inherited Assign(Source);
End;

Procedure TNeoIDEBackgroundSettings.DoChange;
Begin
If Assigned(FOnChange) Then
   FOnChange(Self);
End;

Procedure TNeoIDEBackgroundSettings.SetBackgroundColor(Const aValue : TAlphaColor);
Begin
If FBackgroundColor <> aValue Then
   Begin
   FBackgroundColor := aValue;
   DoChange;
   End;
End;

Procedure TNeoIDEBackgroundSettings.SetBorderColor(Const aValue : TAlphaColor);
Begin
If FBorderColor <> aValue Then
   Begin
   FBorderColor := aValue;
   DoChange;
   End;
End;

Procedure TNeoIDEBackgroundSettings.SetBorderThickness(Const aValue : Single);
Begin
If FBorderThickness <> aValue Then
   Begin
   FBorderThickness := aValue;
   DoChange;
   End;
End;

Procedure TNeoIDEBackgroundSettings.SetCornerRadius(Const aValue : Single);
Begin
If FCornerRadius <> aValue Then
   Begin
   FCornerRadius := aValue;
   DoChange;
   End;
End;

Procedure TNeoIDEBackgroundSettings.SetRounded(Const aValue : Boolean);
Begin
If FRounded <> aValue Then
   Begin
   FRounded := aValue;
   DoChange;
   End;
End;

{ TNeoIDEShadowSettings }

Constructor TNeoIDEShadowSettings.Create;
Begin
Inherited Create;
FColor   := TAlphaColorRec.Null;
FBlur    := 0;
FOffsetX := 0;
FOffsetY := 0;
End;

Procedure TNeoIDEShadowSettings.Assign(Source : TPersistent);
Begin
If Source Is TNeoIDEShadowSettings Then
   Begin
   FColor   := TNeoIDEShadowSettings(Source).Color;
   FBlur    := TNeoIDEShadowSettings(Source).Blur;
   FOffsetX := TNeoIDEShadowSettings(Source).OffsetX;
   FOffsetY := TNeoIDEShadowSettings(Source).OffsetY;
   DoChange;
   End
Else
   Inherited Assign(Source);
End;

Procedure TNeoIDEShadowSettings.DoChange;
Begin
If Assigned(FOnChange) Then
   FOnChange(Self);
End;

Procedure TNeoIDEShadowSettings.SetColor(Const aValue : TAlphaColor);
Begin
If FColor <> aValue Then
   Begin
   FColor := aValue;
   DoChange;
   End;
End;

Procedure TNeoIDEShadowSettings.SetBlur(Const aValue : Single);
Begin
If FBlur <> aValue Then
   Begin
   FBlur := aValue;
   DoChange;
   End;
End;

Procedure TNeoIDEShadowSettings.SetOffsetX(Const aValue : Single);
Begin
If FOffsetX <> aValue Then
   Begin
   FOffsetX := aValue;
   DoChange;
   End;
End;

Procedure TNeoIDEShadowSettings.SetOffsetY(Const aValue : Single);
Begin
If FOffsetY <> aValue Then
   Begin
   FOffsetY := aValue;
   DoChange;
   End;
End;

{ TNeoIDEThemeSettings }

Constructor TNeoIDEThemeSettings.Create;
Begin
Inherited Create;
FUseTheme           := False;
FUseThemeBackground := False;
End;

Procedure TNeoIDEThemeSettings.DoChange;
Begin
If Assigned(FOnChange) Then
   FOnChange(Self);
End;

Procedure TNeoIDEThemeSettings.SetUseTheme(Const aValue : Boolean);
Begin
If FUseTheme <> aValue Then
   Begin
   FUseTheme := aValue;
   DoChange;
   End;
End;

Procedure TNeoIDEThemeSettings.SetUseThemeBackground(Const aValue : Boolean);
Begin
If FUseThemeBackground <> aValue Then
   Begin
   FUseThemeBackground := aValue;
   DoChange;
   End;
End;

{ TNeoIDEWidget }

Function TNeoIDEWidget.CreateWidgetBase : TNeoWidget;
Begin
Result := TNeoWidget.Create;
End;

Constructor TNeoIDEWidget.Create(aOwner : TComponent);
Var
   LRoot : IRoot;
Begin
Inherited;
Locked               := True;
If (aOwner <> Nil) And (IInterface(aOwner).QueryInterface(IRoot, LRoot) = S_OK) Then
    Self.SetRoot(LRoot);
Size.PlatformDefault := False;
EnableExecuteAction  := False;

FBackground             := TNeoIDEBackgroundSettings.Create;
FBackground.OnChange    := OnBackgroundChanged;
FShadow                 := TNeoIDEShadowSettings.Create;
FShadow.OnChange        := OnShadowChanged;
FThemeSettings          := TNeoIDEThemeSettings.Create;
FThemeSettings.OnChange := OnThemeSettingsChanged;
FListenToMessages       := TStringList.Create;

FWidgetBase := CreateWidgetBase;

If (ClassType <> TNeoIDEWidget) And Not (csDesignInstance In ComponentState) Then
   Begin
   If Not InitInheritedComponent(Self, TNeoIDEWidget) Then
      Raise EResNotFound.CreateFmt('SResNotFound', [ClassName]);
   End
Else
   Begin
   Width  := 320;
   Height := 430;
   End;
End;

Destructor TNeoIDEWidget.Destroy;
Begin
If Not (csDesigning In ComponentState) Then
   Begin
   If Assigned(FOnDestroy) Then
      FOnDestroy(Self, FWidgetBase);
   TNeoMessageBus.Current.Unsubscribe(Self);
   End;
FListenToMessages.Free;
FBackground.Free;
FShadow.Free;
FThemeSettings.Free;
Inherited Destroy;
End;

Procedure TNeoIDEWidget.Loaded;
Var
   I : Integer;
Begin
Inherited Loaded;
If csDesigning In ComponentState Then
   Exit;

FWidgetBase
   .Background
      .Color(FBackground.BackgroundColor)
      .Radius(FBackground.CornerRadius)
      .Rounded(FBackground.Rounded)
      .BorderColor(FBackground.BorderColor)
      .Thickness(FBackground.BorderThickness)
      .Done
   .Shadow.Color(FShadow.Color).Blur(FShadow.Blur).OffsetX(FShadow.OffsetX).OffsetY(FShadow.OffsetY).Done
   .Margins(Margins.Left, Margins.Top, Margins.Right, Margins.Bottom)
   .Padding(Padding.Left, Padding.Top, Padding.Right, Padding.Bottom);

FWidgetBase.Name(Self.Name);

If Assigned(FOnCreate) Then
   FOnCreate(Self, FWidgetBase);

If FListenToMessages.Count > 0 Then
   Begin
   For I := 0 To FListenToMessages.Count - 1 Do
      Begin
      If FListenToMessages[I].Trim <> '' Then
         TNeoMessageBus.Current.Subscribe(FListenToMessages[I].Trim, Self,
            Procedure(aMessage : INeoMessage)
            Begin
            If Assigned(FOnMessageReceive) Then
               FOnMessageReceive(Self, aMessage.Command, aMessage.Payload);
            End);
      End;
   End;
End;

Procedure TNeoIDEWidget.Paint;
Var
   LRadius : Single;
Begin
Inherited Paint;
If csDesigning In ComponentState Then
   Begin
   LRadius := FBackground.CornerRadius;
   If FBackground.Rounded Then LRadius := Min(Width, Height) / 2;

   If FBackground.BackgroundColor <> TAlphaColorRec.Null Then
      Begin
      Canvas.Fill.Color := FBackground.BackgroundColor;
      Canvas.Fill.Kind  := TBrushKind.Solid;
      Canvas.FillRect(LocalRect, LRadius, LRadius, AllCorners, 1.0);
      End;
      
   Canvas.Stroke.Color := TAlphaColorRec.Dimgray;
   If FBackground.BorderColor <> TAlphaColorRec.Null Then
      Begin
      Canvas.Stroke.Color     := FBackground.BorderColor;
      Canvas.Stroke.Thickness := Max(1, FBackground.BorderThickness);
      End
   Else
      Begin
      Canvas.Stroke.Thickness := 1;
      Canvas.Stroke.Dash      := TStrokeDash.Dash;
      End;
      
   If FBackground.BorderThickness = 0 Then
      Begin
      Canvas.Stroke.Color     := TAlphaColorRec.Dimgray;
      Canvas.Stroke.Thickness := 1;
      Canvas.Stroke.Dash      := TStrokeDash.Dash;
      End
   Else
      Canvas.Stroke.Dash := TStrokeDash.Solid;
         
   Canvas.DrawRect(LocalRect, LRadius, LRadius, AllCorners, 1.0);
   End;
End;

Function TNeoIDEWidget.CheckHitTest(Const aHitTest : Boolean) : Boolean;
Begin
Result := aHitTest;
If csDesigning In ComponentState Then
   Begin
   If Visible Then Result := True;
   If (Parent <> Nil) And Not Supports(Parent, IDesignerForm) And FLocked Then
      Result := False;
   End;
End;

Procedure TNeoIDEWidget.GetChildren(Proc : TGetChildProc; Root : TComponent);
Var
   I              : Integer;
   OwnedComponent : TComponent;
Begin
Inherited GetChildren(Proc, Root);
If Root = Self Then
   For I := 0 To ComponentCount - 1 Do
      Begin
      OwnedComponent := Components[I];
      If Not OwnedComponent.HasParent Then
         Proc(OwnedComponent);
      End;
End;

Function TNeoIDEWidget.ShouldTestMouseHits : Boolean;
Begin
Result := Inherited Or ((csDesigning In ComponentState) And Supports(Root, IDesignerForm));
End;

Procedure TNeoIDEWidget.SetBackground(Const aValue : TNeoIDEBackgroundSettings);
Begin
FBackground.Assign(aValue);
End;

Procedure TNeoIDEWidget.OnBackgroundChanged(Sender : TObject);
Begin
Repaint;
End;

Procedure TNeoIDEWidget.SetShadow(Const aValue : TNeoIDEShadowSettings);
Begin
FShadow.Assign(aValue);
End;

Procedure TNeoIDEWidget.OnShadowChanged(Sender : TObject);
Begin
Repaint;
End;

Procedure TNeoIDEWidget.SetThemeSettings(Const aValue : TNeoIDEThemeSettings);
Begin
FThemeSettings.Assign(aValue);
End;

Procedure TNeoIDEWidget.SetListenToMessages(Const aValue : TStrings);
Begin
FListenToMessages.Assign(aValue);
End;

procedure TNeoIDEWidget.SetName(const Value: TComponentName);
begin
inherited;
FWidgetBase.Name(Value);
end;

Procedure TNeoIDEWidget.OnThemeSettingsChanged(Sender : TObject);
Begin
Repaint;
End;

{ TNeoIDEClickableWidget }

Function TNeoIDEClickableWidget.CreateWidgetBase : TNeoWidget;
Begin
Result := TNeoClickableWidget.Create;
End;

Procedure TNeoIDEClickableWidget.Loaded;
Var
   LBase : TNeoClickableWidget;
Begin
Inherited Loaded;
If csDesigning In ComponentState Then
   Exit;

LBase := FWidgetBase As TNeoClickableWidget;

If Assigned(FOnClick) Then
   LBase.OnClick(DoNativeClick);

If Assigned(FOnLongClick) Then
   LBase.OnLongClick(DoNativeLongClick);

If FClickOpenFrame <> '' Then LBase.ClickOpen(FClickOpenFrame);
If FClickCloseFrame <> '' Then LBase.ClickClose(FClickCloseFrame);
If FLongOpenFrame <> '' Then LBase.LongClickOpen(FLongOpenFrame);
If FLongCloseFrame <> '' Then LBase.LongClickClose(FLongCloseFrame);

If FCommand <> '' Then LBase.SendMessageOnClick(FToFrame, FCommand, TValue.From<String>(FPayload));
If FLongCommand <> '' Then LBase.SendMessageOnLongClick(FLongToFrame, FLongCommand, TValue.From<String>(FLongPayload));
End;

Procedure TNeoIDEClickableWidget.DoNativeClick(Sender : TObject);
Begin
If Assigned(FOnClick) Then
   FOnClick(Self);
End;

Procedure TNeoIDEClickableWidget.DoNativeLongClick(Sender : TObject);
Begin
If Assigned(FOnLongClick) Then
   FOnLongClick(Self);
End;

End.
