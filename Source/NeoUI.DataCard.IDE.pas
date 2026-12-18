unit NeoUI.DataCard.IDE;

interface

uses
   System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math, System.Rtti,
   FMX.Types, FMX.Controls, FMX.Graphics, FMX.Forms,
   NeoUI.Interfaces, NeoUI.Widget.IDE, NeoUI.DataCard, NeoUI.PubSub;

type

   TNeoIDEDataCardEvent = procedure(Sender: TObject; aCard: TNeoDataCard) of object;

   TNeoIDEDataCard = class(TControl, IControl)
   private

      FOnCreate        : TNeoIDEDataCardEvent;
      FOnDestroy       : TNeoIDEDataCardEvent;
      FListenToMessages: TStrings;
      FOnMessageReceive: TNeoIDEMessageEvent;
      FCardBase        : TNeoDataCard;
      FBackgroundColor : TAlphaColor;
      FBorderColor     : TAlphaColor;
      FBorderThickness : Single;
      FCornerRadius    : Single;
      FShadowColor     : TAlphaColor;
      FShadowBlur      : Single;
      FThemeSettings   : TNeoIDEThemeSettings;

      procedure SetBackgroundColor(const Value: TAlphaColor);
      procedure SetBorderColor(const Value: TAlphaColor);
      procedure SetBorderThickness(const Value: Single);
      procedure SetCornerRadius(const Value: Single);
      procedure SetShadowColor(const Value: TAlphaColor);
      procedure SetShadowBlur(const Value: Single);
      procedure SetThemeSettings(const Value: TNeoIDEThemeSettings);
      procedure SetListenToMessages(const Value: TStrings);
      procedure OnThemeSettingsChanged(Sender: TObject);
   protected
      procedure Loaded; override;
      procedure Paint; override;
      function CheckHitTest(const AHitTest: Boolean): Boolean; override;
   public
      constructor Create(AOwner: TComponent); override;
      destructor Destroy; override;
      function IControl.GetVisible = ShouldTestMouseHits;
      procedure GetChildren(Proc: TGetChildProc; Root: TComponent); override;
      function ShouldTestMouseHits: Boolean; override;
      procedure ConfigureRuntime;
      property CardBase : TNeoDataCard read FCardBase;
   published
      property Align;
      property Anchors;
      property Position;
      property Size;
      property Height;
      Property Width;
      property Visible;
      property Margins;
      property Padding;

      property BackgroundColor : TAlphaColor Read FBackgroundColor Write SetBackgroundColor Default TAlphaColorRec.Null;
      property BorderColor     : TAlphaColor Read FBorderColor     Write SetBorderColor     Default TAlphaColorRec.Null;
      property BorderThickness : Single      Read FBorderThickness Write SetBorderThickness;
      property CornerRadius    : Single      Read FCornerRadius    Write SetCornerRadius;
      property ShadowColor     : TAlphaColor Read FShadowColor     Write SetShadowColor     Default TAlphaColorRec.Null;
      property ShadowBlur      : Single      Read FShadowBlur      Write SetShadowBlur;
      
      property ThemeSettings   : TNeoIDEThemeSettings Read FThemeSettings Write SetThemeSettings;
      property ListenToMessages: TStrings            Read FListenToMessages Write SetListenToMessages;
      
      property OnCreate        : TNeoIDEDataCardEvent Read FOnCreate Write FOnCreate;
      property OnDestroy       : TNeoIDEDataCardEvent Read FOnDestroy Write FOnDestroy;
      property OnMessageReceive: TNeoIDEMessageEvent  Read FOnMessageReceive Write FOnMessageReceive;
   end;

implementation

{ TNeoIDEDataCard }

constructor TNeoIDEDataCard.Create(AOwner: TComponent);
Begin
Inherited Create(AOwner);
Locked           := True;
FBackgroundColor := TAlphaColorRec.Null;
FBorderColor     := TAlphaColorRec.Null;
FShadowColor     := TAlphaColorRec.Null;

FThemeSettings          := TNeoIDEThemeSettings.Create;
FThemeSettings.OnChange := OnThemeSettingsChanged;

FListenToMessages := TStringList.Create;

FCardBase := TNeoDataCard.Create;
End;

destructor TNeoIDEDataCard.Destroy;
Begin
If Not (csDesigning In ComponentState) Then
   Begin
   If Assigned(FOnDestroy) Then
      FOnDestroy(Self, FCardBase);
   
   TNeoMessageBus.Current.Unsubscribe(Self);
   End;

FListenToMessages.Free;
FThemeSettings.Free;
Inherited Destroy;
End;

procedure TNeoIDEDataCard.Loaded;
Var
   I : Integer;
Begin
Inherited Loaded;
If csDesigning In ComponentState Then
   Exit;
ConfigureRuntime;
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

procedure TNeoIDEDataCard.Paint;
Begin
Inherited Paint;
If csDesigning In ComponentState Then
   Begin
   If FBackgroundColor <> TAlphaColorRec.Null Then
      Begin
      Canvas.Fill.Color := FBackgroundColor;
      Canvas.Fill.Kind  := TBrushKind.Solid;
      Canvas.FillRect(LocalRect, FCornerRadius, FCornerRadius, AllCorners, 1.0);
      End;
      
   Canvas.Stroke.Color := TAlphaColorRec.Dodgerblue;
   If FBorderColor <> TAlphaColorRec.Null Then
      Canvas.Stroke.Color := FBorderColor;
         
   Canvas.Stroke.Kind      := TBrushKind.Solid;
   Canvas.Stroke.Thickness := Max(2, FBorderThickness);
      
   If FBorderColor = TAlphaColorRec.Null Then
      Canvas.Stroke.Dash := TStrokeDash.Dash
   Else
      Canvas.Stroke.Dash := TStrokeDash.Solid;
         
   Canvas.DrawRect(LocalRect, Max(8, FCornerRadius), Max(8, FCornerRadius), AllCorners, 1.0);
   End;
End;

function TNeoIDEDataCard.CheckHitTest(const AHitTest: Boolean): Boolean;
Begin
Result := AHitTest;
If csDesigning In ComponentState Then
   Begin
   If Visible Then Result := True;
   If (Parent <> Nil) And Not Supports(Parent, IDesignerForm) And FLocked Then
      Result := False;
   End;
End;

procedure TNeoIDEDataCard.GetChildren(Proc: TGetChildProc; Root: TComponent);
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

function TNeoIDEDataCard.ShouldTestMouseHits: Boolean;
Begin
Result := Inherited Or ((csDesigning In ComponentState) And Supports(Root, IDesignerForm));
End;

procedure TNeoIDEDataCard.ConfigureRuntime;
Begin
FCardBase
   .Background
      .Color(FBackgroundColor)
      .Radius(FCornerRadius)
      .BorderColor(FBorderColor)
      .Thickness(FBorderThickness)
      .Done
   .Shadow.Color(FShadowColor).Blur(FShadowBlur).Done
   .Margins(Margins.Left, Margins.Top, Margins.Right, Margins.Bottom)
   .Padding(Padding.Left, Padding.Top, Padding.Right, Padding.Bottom)
   .Name(Self.Name);
If Assigned(FOnCreate) Then
   FOnCreate(Self, FCardBase);
End;

procedure TNeoIDEDataCard.SetBackgroundColor(const Value: TAlphaColor);
Begin
If FBackgroundColor <> Value Then
   Begin
   FBackgroundColor := Value;
   Repaint;
   End;
End;

procedure TNeoIDEDataCard.SetBorderColor(const Value: TAlphaColor);
Begin
If FBorderColor <> Value Then
   Begin
   FBorderColor := Value;
   Repaint;
   End;
End;

procedure TNeoIDEDataCard.SetBorderThickness(const Value: Single);
Begin
If FBorderThickness <> Value Then
   Begin
   FBorderThickness := Value;
   Repaint;
   End;
End;

procedure TNeoIDEDataCard.SetCornerRadius(const Value: Single);
Begin
If FCornerRadius <> Value Then
   Begin
   FCornerRadius := Value;
   Repaint;
   End;
End;

procedure TNeoIDEDataCard.SetShadowColor(const Value: TAlphaColor);
Begin
If FShadowColor <> Value Then
   Begin
   FShadowColor := Value;
   Repaint;
   End;
End;

procedure TNeoIDEDataCard.SetShadowBlur(const Value: Single);
Begin
If FShadowBlur <> Value Then
   Begin
   FShadowBlur := Value;
   Repaint;
   End;
End;

procedure TNeoIDEDataCard.SetThemeSettings(const Value: TNeoIDEThemeSettings);
Begin
FThemeSettings.Assign(Value);
End;

procedure TNeoIDEDataCard.SetListenToMessages(const Value: TStrings);
Begin
FListenToMessages.Assign(Value);
End;

procedure TNeoIDEDataCard.OnThemeSettingsChanged(Sender: TObject);
Begin
Repaint;
End;

end.




