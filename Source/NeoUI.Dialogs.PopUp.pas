unit NeoUI.Dialogs.PopUp;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Generics.Collections,
   System.Math,
   FMX.Types,
   FMX.Controls,
   NeoUI.VSync,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CoreIcon,
   NeoUI.Objects,
   NeoUI.Buttons,
   NeoUI.CheckBox,
   NeoUI.Layouts,
   NeoUI.WidgetBase,
   NeoUI.Theme,
   NeoUI.Ani,
   NeoUI.Text,
   NeoUI.FrameBase,
   NeoUI.FrameManager;

type
   TNeoPopUpEntrance = (Context, SlideTop, SlideBottom, SlideLeft, SlideRight, Fade);
   TNeoPopUpPosition = (Center, Sticky);

   TNeoPopUp                    = Class;
   TNeoPopUpPresentationBuilder = Class;
   TNeoPopUpThemeBuilder        = Class;

   { Builder fluente público do PopUp - oculta a herança de TNeoCoreControl }
   TNeoPopUpBuilder = Record
   Private
      FPopUp : TNeoPopUp;
   Public
      Constructor Create(aPopUp : TNeoPopUp);
      Function Name        (Const aValue : String)                     : TNeoPopUpBuilder;
      Function Theme                                                   : TNeoPopUpThemeBuilder;
      Function Presentation                                            : TNeoPopUpPresentationBuilder;
      Function Margins     (Const aValue : Single)                     : TNeoPopUpBuilder;
      Function Padding     (Const aValue : Single)                     : TNeoPopUpBuilder;
      Function AutoHeight  (Const aValue : Boolean = True)             : TNeoPopUpBuilder;
      Function Width       (Const aValue : Single)                     : TNeoPopUpBuilder;
      Function Height      (Const aValue : Single)                     : TNeoPopUpBuilder;
      Function Child       (Const aWidget  : TNeoCoreControl)          : TNeoPopUpBuilder;
      Function Children    (Const aWidgets : Array Of TNeoCoreControl) : TNeoPopUpBuilder;
      Function FreeOnHide  (Const aValue : Boolean = True)             : TNeoPopUpBuilder;
      Function OnHide      (aEvent : TNotifyEvent)                     : TNeoPopUpBuilder; Overload;
      Function OnHide      (aProc  : TProc)                            : TNeoPopUpBuilder; Overload;
      Function OnHide      (aProc  : TProc<TObject>)                   : TNeoPopUpBuilder; Overload;
      Function OnShow      (aEvent : TNotifyEvent)                     : TNeoPopUpBuilder; Overload;
      Function OnShow      (aProc  : TProc)                            : TNeoPopUpBuilder; Overload;
      Function OnShow      (aProc  : TProc<TObject>)                   : TNeoPopUpBuilder; Overload;
      Procedure Show;
      Procedure Hide;
      Procedure ShowAt     (Const aX, aY : Single);
      Function  PopUp                                                  : TNeoPopUp;
   End;

   { Builder para Configuração de Apresentação }
   TNeoPopUpPresentationBuilder = class
   private
      FMenu : TNeoPopUp;
   public
      constructor Create(aMenu : TNeoPopUp);
      function Context                                   : TNeoPopUpPresentationBuilder;
      function Fade                                      : TNeoPopUpPresentationBuilder;
      function SlideTop                                  : TNeoPopUpPresentationBuilder;
      function SlideBottom                               : TNeoPopUpPresentationBuilder;
      function SlideLeft                                 : TNeoPopUpPresentationBuilder;
      function SlideRight                                : TNeoPopUpPresentationBuilder;
      function Center                                    : TNeoPopUpPresentationBuilder;
      function Sticky                                    : TNeoPopUpPresentationBuilder;
      function ScreenMargins(const aValue : Single)      : TNeoPopUpPresentationBuilder;
      function Width(const aValue : Single)              : TNeoPopUpPresentationBuilder;
      function Height(const aValue : Single)             : TNeoPopUpPresentationBuilder;
      function AutoHeight(const aValue : Boolean = True) : TNeoPopUpPresentationBuilder;
      function StartPos(const aX, aY : Single)           : TNeoPopUpPresentationBuilder;
      function AppBar(const aVisible : Boolean)          : TNeoPopUpPresentationBuilder;
      function DimmerColor(const aColor : TAlphaColor; const aOpacity : Single) : TNeoPopUpPresentationBuilder;
      function DimmerFade(const aValue : Boolean = True) : TNeoPopUpPresentationBuilder;
      function BgColor(const aColor : TAlphaColor)       : TNeoPopUpPresentationBuilder;
      function BorderNone                                : TNeoPopUpPresentationBuilder;
      function BorderWidth(const aValue : Single)        : TNeoPopUpPresentationBuilder;
      function BorderColor(const aColor : TAlphaColor)   : TNeoPopUpPresentationBuilder;
      function Radius(const aTL, aTR, aBR, aBL : Single) : TNeoPopUpPresentationBuilder; Overload;
      function Radius(const aRadius : Single)      : TNeoPopUpPresentationBuilder; Overload;
      function Done                                      : TNeoPopUpBuilder;
   end;

   { Componente PopUpMenu Principal - Agora baseado em Frame para seguir o padrão de Dialogs }
   TNeoPopUp = class(TNeoFrameBase, INeoDialogFrame)
   private
      FPanel              : TNeoWidget;
      FEntrance           : TNeoPopUpEntrance;
      FPosition           : TNeoPopUpPosition;
      FScreenMargins      : Single;
      FMargins            : Single;
      FIsShowing          : Boolean;
      FPanelWidth         : Single;
      FPanelHeight        : Single;
      FAutoHeight         : Boolean;
      FStartX             : Single;
      FStartY             : Single;
      FDimmerColor        : TAlphaColor;
      FDimmerOpacity      : Single;
      FDimmerFade         : Boolean;
      FPanelBgColor       : TAlphaColor;
      FPanelBgCustom      : Boolean;
      FCornerRadiusTL     : Single;
      FCornerRadiusTR     : Single;
      FCornerRadiusBR     : Single;
      FCornerRadiusBL     : Single;
      FDimmerAnimID       : Integer;
      FPanelAnimXID       : Integer;
      FPanelAnimYID       : Integer;
      FIsHiding           : Boolean;
      FHidePendingAnims   : Integer;
      FHideFinalizeQueued : Boolean;
      FOnHideProc         : TProc;
      FOnHideProcSender   : TProc<TObject>;
      FOnShowProc         : TProc;
      FOnShowProcSender   : TProc<TObject>;
      Procedure SetAutoHeight(const aValue : Boolean);
      Procedure FireOnHide(Sender : TObject);
      Procedure FireOnShow(Sender : TObject);
      Procedure DimmerClick(Sender : TObject);
      Procedure CancelPopupAnimations;
      Procedure NoteHideAnimFinished;
      Procedure FinalizeHideSafe;
      Function  DimmerFill : TAlphaColor;
      Procedure ApplyDimmer;
      Procedure SetDimmerColor(Const aValue : TAlphaColor);
      Procedure SetDimmerOpacity(Const aValue : Single);
   protected
      Procedure ApplyPanelSurface;
      Procedure ApplyTheme; Override;
      Procedure DoActivate; Override;
      Function  ResolveRenderBgColor : TAlphaColor; Override;
   public
      constructor Create; Override;
      destructor  Destroy; Override;
      Procedure Hide; Override;
      Procedure Show; Override;

      { API Fluente }
      function Theme                                                 : TNeoThemeDefBuilder<TNeoPopUp>; Reintroduce; Overload;
      function Presentation                                          : TNeoPopUpPresentationBuilder;
      function Margins   (aValue : Single)                           : TNeoPopUp; Reintroduce;
      function Padding   (aValue : Single)                           : TNeoPopUp; Reintroduce;
      function AutoHeight(const aValue : Boolean = True)             : TNeoPopUp; Reintroduce; Overload;
      function Height    (const aValue : Single)                     : TNeoPopUp; Reintroduce; Overload;
      Procedure AddContent (Const aWidget  : TNeoCoreControl);
      Procedure SetContents(Const aWidgets : Array Of TNeoCoreControl);
      function FreeOnHide(const aValue : Boolean = True)             : TNeoPopUp;
      function OnHide(aEvent : TNotifyEvent)                         : TNeoPopUp; Overload;
      function OnHide(aProc  : TProc)                                : TNeoPopUp; Overload;
      function OnHide(aProc  : TProc<TObject>)                       : TNeoPopUp; Overload;
      function OnShow(aEvent : TNotifyEvent)                         : TNeoPopUp; Overload;
      function OnShow(aProc  : TProc)                                : TNeoPopUp; Overload;
      function OnShow(aProc  : TProc<TObject>)                       : TNeoPopUp; Overload;
      { Comandos }
      procedure ShowAt(const aX, aY : Single);
      property PropEntrance       : TNeoPopUpEntrance   Read FEntrance       Write FEntrance;
      property PropPosition       : TNeoPopUpPosition   Read FPosition       Write FPosition;
      property PropScreenMargins  : Single              Read FScreenMargins  Write FScreenMargins;
      property PropPanelWidth     : Single              Read FPanelWidth     Write FPanelWidth;
      property PropPanelHeight    : Single              Read FPanelHeight    Write FPanelHeight;
      property PropAutoHeight     : Boolean             Read FAutoHeight     Write SetAutoHeight;
      property PropStartX         : Single              Read FStartX         Write FStartX;
      property PropStartY         : Single              Read FStartY         Write FStartY;
      property PropDimmerColor    : TAlphaColor         Read FDimmerColor    Write SetDimmerColor;
      property PropDimmerOpacity  : Single              Read FDimmerOpacity  Write SetDimmerOpacity;
      property PropDimmerFade     : Boolean             Read FDimmerFade     Write FDimmerFade;
      property PropPanelBgColor   : TAlphaColor         Read FPanelBgColor   Write FPanelBgColor;
      property PropPanelBgCustom  : Boolean             Read FPanelBgCustom  Write FPanelBgCustom;
      property PropCornerRadiusTL : Single              Read FCornerRadiusTL Write FCornerRadiusTL;
      property PropCornerRadiusTR : Single              Read FCornerRadiusTR Write FCornerRadiusTR;
      property PropCornerRadiusBR : Single              Read FCornerRadiusBR Write FCornerRadiusBR;
      property PropCornerRadiusBL : Single              Read FCornerRadiusBL Write FCornerRadiusBL;
      property PropPanel          : TNeoWidget          Read FPanel;
   end;

   { Builder para Configuração de Tema do PopUp }
   TNeoPopUpThemeBuilder = Class
   Private
      FPopUp : TNeoPopUp;
      FInner : TNeoThemeDefBuilder<TNeoPopUp>;
   Public
      Constructor Create(aPopUp : TNeoPopUp);
      Destructor  Destroy; Override;
      Function Use        (Const aValue : Boolean = True) : TNeoPopUpThemeBuilder;
      Function Ignore                                     : TNeoPopUpThemeBuilder;
      Function Colors     (Const aValue : Boolean)        : TNeoPopUpThemeBuilder;
      Function Background (Const aValue : Boolean)        : TNeoPopUpThemeBuilder;
      Function Border     (Const aValue : Boolean)        : TNeoPopUpThemeBuilder;
      Function Shadows    (Const aValue : Boolean)        : TNeoPopUpThemeBuilder;
      Function StateNone                                  : TNeoPopUpThemeBuilder;
      Function StateRaised                                : TNeoPopUpThemeBuilder;
      Function StateFloating                              : TNeoPopUpThemeBuilder;
      Function StatePressed                               : TNeoPopUpThemeBuilder;
      Function Custom                                     : TNeoPopUpThemeBuilder;
      Function Elevation  (Const aValue : Single)         : TNeoPopUpThemeBuilder;
      Function Done                                       : TNeoPopUpBuilder;
   End;

implementation

uses
   FMX.Graphics;

Type
   TNeoShapeAccess = Class(TNeoCoreShape);

Procedure WriteThemeShadow(aShape : TNeoCoreShape; Const aShadow : TNeoShadowSpec; Const aElevation : Single);
Var
   LPoints : Integer;
Begin
If TNeoShapeAccess(aShape).FLockShadow Then Exit;
LPoints := Round(aElevation);
If (LPoints = 0) Or (aShadow.Color = TAlphaColors.Null) Or (aShadow.Blur <= 0) Then
   Begin
   SetLength(TNeoShapeAccess(aShape).FShadows, 0);
   TNeoShapeAccess(aShape).FElevation := TNeoElevation.evNone;
   TNeoShapeAccess(aShape).FCustomElevation := 0;
   End
Else
   Begin
   SetLength(TNeoShapeAccess(aShape).FShadows, 1);
   TNeoShapeAccess(aShape).FShadows[0].Color   := aShadow.Color;
   TNeoShapeAccess(aShape).FShadows[0].Blur    := aShadow.Blur;
   TNeoShapeAccess(aShape).FShadows[0].OffsetX := aShadow.OffsetX * LPoints;
   TNeoShapeAccess(aShape).FShadows[0].OffsetY := aShadow.OffsetY * LPoints;
   TNeoShapeAccess(aShape).FShadows[0].Spread  := aShadow.Spread;
   TNeoShapeAccess(aShape).FShadows[0].Inner   := aShadow.Inner;
   TNeoShapeAccess(aShape).FElevation := TNeoElevation.evNone;
   TNeoShapeAccess(aShape).FCustomElevation := LPoints;
   End;
TNeoShapeAccess(aShape).FBuffer := Nil;
TNeoShapeAccess(aShape).MarkDirty;
End;

Procedure WriteThemeBorder(aShape : TNeoCoreShape; aColor : TAlphaColor; aWidth : Single);
Begin
If Not TNeoShapeAccess(aShape).FLockBorderColor Then
   TNeoShapeAccess(aShape).FBdColor := aColor;
If Not TNeoShapeAccess(aShape).FLockBorderWidth Then
   Begin
   TNeoShapeAccess(aShape).FBdWidth := aWidth;
   If aWidth <= 0 Then
      TNeoShapeAccess(aShape).FBdStyle := TBrushKind.None
   Else If TNeoShapeAccess(aShape).FBdStyle = TBrushKind.None Then
      TNeoShapeAccess(aShape).FBdStyle := TBrushKind.Solid;
   End;
TNeoShapeAccess(aShape).FBuffer := Nil;
TNeoShapeAccess(aShape).MarkDirty;
End;

{ TNeoPopUpPresentationBuilder }

constructor TNeoPopUpPresentationBuilder.Create(aMenu : TNeoPopUp);
begin
inherited Create;
FMenu := aMenu;
end;

function TNeoPopUpPresentationBuilder.Context : TNeoPopUpPresentationBuilder;
begin
FMenu.PropEntrance := TNeoPopUpEntrance.Context;
FMenu.PropPosition := TNeoPopUpPosition.Center;
Result := Self;
end;

function TNeoPopUpPresentationBuilder.Fade : TNeoPopUpPresentationBuilder;
begin
FMenu.PropEntrance := TNeoPopUpEntrance.Fade;
FMenu.PropPosition := TNeoPopUpPosition.Center;
Result := Self;
end;

function TNeoPopUpPresentationBuilder.SlideTop : TNeoPopUpPresentationBuilder;
begin
FMenu.PropEntrance := TNeoPopUpEntrance.SlideTop;
Result := Self;
end;

function TNeoPopUpPresentationBuilder.SlideBottom : TNeoPopUpPresentationBuilder;
begin
FMenu.PropEntrance := TNeoPopUpEntrance.SlideBottom;
Result := Self;
end;

function TNeoPopUpPresentationBuilder.SlideLeft : TNeoPopUpPresentationBuilder;
begin
FMenu.PropEntrance := TNeoPopUpEntrance.SlideLeft;
Result := Self;
end;

function TNeoPopUpPresentationBuilder.SlideRight : TNeoPopUpPresentationBuilder;
begin
FMenu.PropEntrance := TNeoPopUpEntrance.SlideRight;
Result := Self;
end;

function TNeoPopUpPresentationBuilder.Center : TNeoPopUpPresentationBuilder;
begin
FMenu.PropPosition := TNeoPopUpPosition.Center;
Result := Self;
end;

function TNeoPopUpPresentationBuilder.Sticky : TNeoPopUpPresentationBuilder;
begin
FMenu.PropPosition := TNeoPopUpPosition.Sticky;
Result := Self;
end;

function TNeoPopUpPresentationBuilder.ScreenMargins(const aValue : Single) : TNeoPopUpPresentationBuilder;
begin
FMenu.PropScreenMargins := aValue;
Result := Self;
end;

Function TNeoPopUpPresentationBuilder.Width(Const aValue : Single) : TNeoPopUpPresentationBuilder;
Begin
FMenu.PropPanelWidth := aValue;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.Height(Const aValue : Single) : TNeoPopUpPresentationBuilder;
Begin
FMenu.PropPanelHeight := aValue;
FMenu.PropAutoHeight  := False;
If Assigned(FMenu.PropPanel) Then
   FMenu.PropPanel.Height(aValue);
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.AutoHeight(Const aValue : Boolean) : TNeoPopUpPresentationBuilder;
Begin
FMenu.PropAutoHeight := aValue;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.StartPos(Const aX, aY : Single) : TNeoPopUpPresentationBuilder;
Begin
FMenu.PropStartX := aX;
FMenu.PropStartY := aY;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.AppBar(Const aVisible : Boolean) : TNeoPopUpPresentationBuilder;
Begin
FMenu.TitleBarSettings.Visible := aVisible;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.DimmerColor(Const aColor : TAlphaColor; const aOpacity : Single) : TNeoPopUpPresentationBuilder;
Begin
FMenu.PropDimmerColor   := aColor;
FMenu.PropDimmerOpacity := aOpacity;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.DimmerFade(Const aValue : Boolean) : TNeoPopUpPresentationBuilder;
Begin
FMenu.PropDimmerFade := aValue;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.BgColor(Const aColor : TAlphaColor) : TNeoPopUpPresentationBuilder;
Begin
{ Cor do painel sem sair da cadeia Presentation (.Background no PopUp/panel
  estreita para path builder). Mantém este builder. }
FMenu.PropPanelBgColor  := aColor;
FMenu.PropPanelBgCustom := True;
If Assigned(FMenu.PropPanel) Then
   FMenu.PropPanel.Background.Color(aColor).Done;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.BorderNone : TNeoPopUpPresentationBuilder;
Begin
FMenu.PropUseThemeBorder := False;
If Assigned(FMenu.PropPanel) Then
   FMenu.PropPanel.Background.BorderNone.Done;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.BorderWidth(Const aValue : Single) : TNeoPopUpPresentationBuilder;
Begin
If Assigned(FMenu.PropPanel) Then
   FMenu.PropPanel.Background.Thickness(aValue).Done;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.BorderColor(Const aColor : TAlphaColor) : TNeoPopUpPresentationBuilder;
Begin
If Assigned(FMenu.PropPanel) Then
   FMenu.PropPanel.Background.BorderColor(aColor).Done;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.Radius(Const aTL, aTR, aBR, aBL : Single) : TNeoPopUpPresentationBuilder;
Begin
FMenu.PropCornerRadiusTL := aTL;
FMenu.PropCornerRadiusTR := aTR;
FMenu.PropCornerRadiusBR := aBR;
FMenu.PropCornerRadiusBL := aBL;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.Radius(Const aRadius : Single) : TNeoPopUpPresentationBuilder;
Begin
FMenu.PropCornerRadiusTL := aRadius;
FMenu.PropCornerRadiusTR := aRadius;
FMenu.PropCornerRadiusBR := aRadius;
FMenu.PropCornerRadiusBL := aRadius;
Result := Self;
End;

Function TNeoPopUpPresentationBuilder.Done : TNeoPopUpBuilder;
Begin
Result := TNeoPopUpBuilder.Create(FMenu);
Free;
End;

{ TNeoPopUpThemeBuilder }

Constructor TNeoPopUpThemeBuilder.Create(aPopUp : TNeoPopUp);
Begin
Inherited Create;
FPopUp := aPopUp;
FInner := aPopUp.Theme;
End;

Destructor TNeoPopUpThemeBuilder.Destroy;
Begin
FreeAndNil(FInner);
Inherited;
End;

Function TNeoPopUpThemeBuilder.Use(Const aValue : Boolean) : TNeoPopUpThemeBuilder;
Begin
FInner.Use(aValue);
Result := Self;
End;

Function TNeoPopUpThemeBuilder.Ignore : TNeoPopUpThemeBuilder;
Begin
FInner.Ignore;
Result := Self;
End;

Function TNeoPopUpThemeBuilder.Colors(Const aValue : Boolean) : TNeoPopUpThemeBuilder;
Begin
FInner.Colors(aValue);
Result := Self;
End;

Function TNeoPopUpThemeBuilder.Background(Const aValue : Boolean) : TNeoPopUpThemeBuilder;
Begin
FInner.Background(aValue);
Result := Self;
End;

Function TNeoPopUpThemeBuilder.Border(Const aValue : Boolean) : TNeoPopUpThemeBuilder;
Begin
FInner.Border(aValue);
Result := Self;
End;

Function TNeoPopUpThemeBuilder.Shadows(Const aValue : Boolean) : TNeoPopUpThemeBuilder;
Begin
FInner.Shadows(aValue);
Result := Self;
End;

Function TNeoPopUpThemeBuilder.StateNone : TNeoPopUpThemeBuilder;
Begin
FInner.StateNone;
Result := Self;
End;

Function TNeoPopUpThemeBuilder.StateRaised : TNeoPopUpThemeBuilder;
Begin
FInner.StateRaised;
Result := Self;
End;

Function TNeoPopUpThemeBuilder.StateFloating : TNeoPopUpThemeBuilder;
Begin
FInner.StateFloating;
Result := Self;
End;

Function TNeoPopUpThemeBuilder.StatePressed : TNeoPopUpThemeBuilder;
Begin
FInner.StatePressed;
Result := Self;
End;

Function TNeoPopUpThemeBuilder.Custom : TNeoPopUpThemeBuilder;
Begin
FInner.Custom;
Result := Self;
End;

Function TNeoPopUpThemeBuilder.Elevation(Const aValue : Single) : TNeoPopUpThemeBuilder;
Begin
FInner.Elevation(aValue);
Result := Self;
End;

Function TNeoPopUpThemeBuilder.Done : TNeoPopUpBuilder;
Begin
If Assigned(FInner) Then
   Begin
   FInner.Done;
   FInner := Nil;
   End;
Result := TNeoPopUpBuilder.Create(FPopUp);
Free;
End;

{ TNeoPopUpBuilder }

Constructor TNeoPopUpBuilder.Create(aPopUp : TNeoPopUp);
Begin
FPopUp := aPopUp;
End;

Function TNeoPopUpBuilder.Name(Const aValue : String) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.Name(aValue);
Result := Self;
End;

Function TNeoPopUpBuilder.Theme : TNeoPopUpThemeBuilder;
Begin
Result := TNeoPopUpThemeBuilder.Create(FPopUp);
End;

Function TNeoPopUpBuilder.Presentation : TNeoPopUpPresentationBuilder;
Begin
Result := FPopUp.Presentation;
End;

Function TNeoPopUpBuilder.Margins(Const aValue : Single) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.Margins(aValue);
Result := Self;
End;

Function TNeoPopUpBuilder.Padding(Const aValue : Single) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.Padding(aValue);
Result := Self;
End;

Function TNeoPopUpBuilder.AutoHeight(Const aValue : Boolean) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.AutoHeight(aValue);
Result := Self;
End;

Function TNeoPopUpBuilder.Width(Const aValue : Single) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.PropPanelWidth := aValue;
Result := Self;
End;

Function TNeoPopUpBuilder.Height(Const aValue : Single) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.Height(aValue);
Result := Self;
End;

Function TNeoPopUpBuilder.Child(Const aWidget : TNeoCoreControl) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.AddContent(aWidget);
Result := Self;
End;

Function TNeoPopUpBuilder.Children(Const aWidgets : Array Of TNeoCoreControl) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.SetContents(aWidgets);
Result := Self;
End;

Function TNeoPopUpBuilder.FreeOnHide(Const aValue : Boolean) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.FreeOnHide(aValue);
Result := Self;
End;

Function TNeoPopUpBuilder.OnHide(aEvent : TNotifyEvent) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.OnHide(aEvent);
Result := Self;
End;

Function TNeoPopUpBuilder.OnHide(aProc : TProc) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.OnHide(aProc);
Result := Self;
End;

Function TNeoPopUpBuilder.OnHide(aProc : TProc<TObject>) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.OnHide(aProc);
Result := Self;
End;

Function TNeoPopUpBuilder.OnShow(aEvent : TNotifyEvent) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.OnShow(aEvent);
Result := Self;
End;

Function TNeoPopUpBuilder.OnShow(aProc : TProc) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.OnShow(aProc);
Result := Self;
End;

Function TNeoPopUpBuilder.OnShow(aProc : TProc<TObject>) : TNeoPopUpBuilder;
Begin
If Assigned(FPopUp) Then
   FPopUp.OnShow(aProc);
Result := Self;
End;

Procedure TNeoPopUpBuilder.Show;
Begin
If Assigned(FPopUp) Then
   FPopUp.Show;
End;

Procedure TNeoPopUpBuilder.Hide;
Begin
If Assigned(FPopUp) Then
   FPopUp.Hide;
End;

Procedure TNeoPopUpBuilder.ShowAt(Const aX, aY : Single);
Begin
If Assigned(FPopUp) Then
   FPopUp.ShowAt(aX, aY);
End;

Function TNeoPopUpBuilder.PopUp : TNeoPopUp;
Begin
Result := FPopUp;
End;

{ TNeoPopUp }

Constructor TNeoPopUp.Create;
Begin
Inherited Create;
FreeOnHide(True);
TitleBar.Visible(False);
FEntrance           := TNeoPopUpEntrance.SlideBottom;
FPosition           := TNeoPopUpPosition.Sticky;
FScreenMargins      := 0;
FIsShowing          := False;
FPanelWidth         := 0;
FPanelHeight        := 0;
FAutoHeight         := True;
FStartX             := -1;
FStartY             := -1;
FDimmerColor        := $01000000;
FDimmerOpacity      := 1.0;
FDimmerFade         := False;
FPanelBgColor       := 0;
FPanelBgCustom      := False;
FCornerRadiusTL     := 24;
FCornerRadiusTR     := 24;
FCornerRadiusBR     := 24;
FCornerRadiusBL     := 24;
FDimmerAnimID       := 0;
FPanelAnimXID       := 0;
FPanelAnimYID       := 0;
FIsHiding           := False;
FHidePendingAnims   := 0;
FHideFinalizeQueued := False;
PropOpacity         := 0.999; // Impede o FrameManager de ocultar o frame abaixo

OnClick(DimmerClick);
ApplyDimmer;

{ Painel do Menu }
FPanel := TNeoClickableWidget.Create;
FPanel
   .AutoHeight(FAutoHeight)
   .MinWidth(200)
   .Theme.Ignore.Done
   .HitTest(True)
   .Name('FPANEL');
AddChild(FPanel);
End;

destructor TNeoPopUp.Destroy;
begin
CancelPopupAnimations;
inherited;
end;

Procedure TNeoPopUp.CancelPopupAnimations;
Begin
If FDimmerAnimID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FDimmerAnimID);
   FDimmerAnimID := 0;
   End;
If FPanelAnimXID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FPanelAnimXID);
   FPanelAnimXID := 0;
   End;
If FPanelAnimYID <> 0 Then
   Begin
   TNeoAnimator.CancelAnimation(FPanelAnimYID);
   FPanelAnimYID := 0;
   End;
End;

Procedure TNeoPopUp.NoteHideAnimFinished;
Begin
If Not FIsHiding Then Exit;
Dec(FHidePendingAnims);
If FHidePendingAnims > 0 Then Exit;
If FHideFinalizeQueued Then Exit;
FHideFinalizeQueued := True;
{ FreeOnHide fora do VSync/DoTick — so apos todas as animacoes de saida. }
TThread.ForceQueue(Nil,
   Procedure
   Begin
   FinalizeHideSafe;
   End);
End;

Procedure TNeoPopUp.FinalizeHideSafe;
Begin
If Not FIsHiding Then Exit;
{ NoteHideAnimFinished ja nos colocou num ForceQueue apos as animacoes.
  No Android o DoTick tambem vem de ForceQueue — nao reenfileirar Hide/Free
  via Queue/PostTask (volta a rodar no tick e estoura em _IntfClear). }
CancelPopupAnimations;
FIsHiding           := False;
FHideFinalizeQueued := False;
Inherited Hide;
End;

Procedure TNeoPopUp.DoActivate;
Var
   LTargetX, LTargetY : Single;
Begin
Inherited;
{ Instância criada antes do tema, com FreeOnHide falso: cada exibição relê o slot. }
If FIsShowing Then Exit;
CancelPopupAnimations;
FIsHiding           := False;
FHidePendingAnims   := 0;
FHideFinalizeQueued := False;
FIsShowing          := True;

// Aplica cantos individuais ou uniformes antes de renderizar
FPanel.Background.Radius(FCornerRadiusTL, FCornerRadiusTR, FCornerRadiusBR, FCornerRadiusBL).Done;

ApplyDimmer;

If FDimmerFade Then
   Begin
   PropOpacity := 0;
   FDimmerAnimID := TNeoAnimator.Setup
      .StartFrom(0)
      .FinishAt(0.999)
      .Duration(0.25)
      .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin SetPropOpacity(aVal); End)
      .Start;
   End
Else
   PropOpacity := 0.999;

If FPanelWidth > 0 Then
   FPanel.Width(FPanelWidth)
Else
   FPanel.Width(PropWidth - FMargins * 2);

FPanel.AutoHeight(FAutoHeight);
If (Not FAutoHeight) And (FPanelHeight > 0) Then
   FPanel.Height(FPanelHeight);

If FAutoHeight Then
   Begin
   FPanel.Realign;
   FPanel.DoAlign;
   End;

If (FEntrance = Fade) And (FStartX <> -1) And (FStartY <> -1) Then
   Begin
   { Fade ancorado (ex.: ComboBox.ShowAt): opacity, sem slide, sob o controle. }
   FPanel.Align.Center;
   DoAlign; { AutoHeight do painel }
   FPanel.Align.None;
   { ShowAt entrega X/Y no espaço do MainContainer. O popup Client
     começa abaixo da TitleBar (Align Top), então a origem local
     não é o topo do container. }
   If (PropParent <> Nil) And (PropParent Is TNeoCoreControl) Then
      TNeoCoreControl(PropParent).ForceAlign;
   LTargetX := FStartX - PropX;
   LTargetY := FStartY - PropY;
   If LTargetX + FPanel.PropWidth > PropWidth Then
      LTargetX := PropWidth - FPanel.PropWidth - 8;
   If LTargetY + FPanel.PropHeight > PropHeight Then
      LTargetY := PropHeight - FPanel.PropHeight - 8;
   If LTargetX < 8 Then
      LTargetX := 8;
   If LTargetY < 8 Then
      LTargetY := 8;
   FPanel.Pos(LTargetX, LTargetY);
   FPanel.Opacity(0);
   FPanelAnimXID := TNeoAnimator.Setup
      .StartFrom(0)
      .FinishAt(1)
      .Duration(0.2)
      .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin FPanel.Opacity(aVal); End)
      .Start;
   End
Else If FEntrance In [Context, Fade] Then
   Begin
   FPanel.Align.Center;
   DoAlign;
   FPanel.Opacity(0);
   FPanelAnimXID := TNeoAnimator.Setup
      .StartFrom(0.0)
      .FinishAt(1.0)
      .Duration(0.2)
      .AnimateFloat(
         Procedure(aID: Integer; aVal: Single)
         Begin
         FPanel.Opacity(aVal);
         End)
      .Start;
   End
Else
   Begin
   FPanel.Align.Center;
   DoAlign;
   FPanel
      .Align.None
      .DoAlign;

    // Calcula posição de destino X e Y final
    LTargetX := (PropWidth - FPanel.PropWidth) / 2;
    Case FEntrance Of
       SlideTop:
          Begin
          If FPosition = TNeoPopUpPosition.Sticky Then
             LTargetY := 0
          Else
             LTargetY := FMargins;
          End;
       SlideBottom:
          Begin
          If FPosition = TNeoPopUpPosition.Sticky Then
             LTargetY := PropHeight - FPanel.PropHeight
          Else
             LTargetY := PropHeight - FPanel.PropHeight - FMargins;
          End;
       SlideLeft:
          Begin
          If FPosition = TNeoPopUpPosition.Sticky Then
             LTargetX := 0
          Else
             LTargetX := FMargins;
          LTargetY := (PropHeight - FPanel.PropHeight) / 2;
          End;
       SlideRight:
          Begin
          If FPosition = TNeoPopUpPosition.Sticky Then
             LTargetX := PropWidth - FPanel.PropWidth
          Else
             LTargetX := PropWidth - FPanel.PropWidth - FMargins;
          LTargetY := (PropHeight - FPanel.PropHeight) / 2;
          End;
       Else
          LTargetY := (PropHeight - FPanel.PropHeight) / 2;
       End;

   If FStartX <> -1 Then
      LTargetX := FStartX;

   If FStartY <> -1 Then
      LTargetY := FStartY;

   // Define as coordenadas de início da animação
   Case FEntrance Of
      SlideLeft:  FPanel.X(-FPanel.PropWidth);
      SlideRight: FPanel.X(PropWidth);
      Else        FPanel.X(LTargetX);
      End;

   Case FEntrance Of
      SlideTop:    FPanel.Y(-FPanel.PropHeight);
      SlideBottom: FPanel.Y(PropHeight);
      Else         FPanel.Y(LTargetY);
      End;

   FPanelAnimXID := TNeoAnimator.Setup
      .StartFrom(FPanel.PropX)
      .FinishAt(LTargetX)
      .Duration(0.3)
      .Interpolation.Back
      .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin FPanel.X(aVal); End)
      .Start;

   FPanelAnimYID := TNeoAnimator.Setup
      .StartFrom(FPanel.PropY)
      .FinishAt(LTargetY)
      .Duration(0.3)
      .Interpolation.Back
      .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin FPanel.Y(aVal); End)
      .Start;
   End;
End;

Procedure TNeoPopUp.Hide;
Begin
If (Not FIsShowing) Or FIsHiding Then Exit;
FIsHiding           := True;
FIsShowing          := False;
FHideFinalizeQueued := False;
CancelPopupAnimations; { cancela entrada; saida comeca abaixo }
FHidePendingAnims   := 1; { token liberado no fim do setup }

Inc(FHidePendingAnims);
FDimmerAnimID := TNeoAnimator.Setup
   .StartFrom(PropOpacity)
   .FinishAt(0)
   .Duration(0.2)
   .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin SetPropOpacity(aVal); End)
   .OnFinish(
      Procedure
      Begin
      FDimmerAnimID := 0;
      NoteHideAnimFinished;
      End)
   .Start;

If FEntrance In [Context, Fade] Then
   Begin
   Inc(FHidePendingAnims);
   FPanelAnimXID := TNeoAnimator.Setup
      .StartFrom(FPanel.PropOpacity)
      .FinishAt(0)
      .Duration(0.2)
      .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin FPanel.Opacity(aVal); End)
      .OnFinish(
         Procedure
         Begin
         FPanelAnimXID := 0;
         NoteHideAnimFinished;
         End)
      .Start;
   End
Else
   Case FEntrance Of
      SlideTop:
         Begin
         Inc(FHidePendingAnims);
         FPanelAnimYID := TNeoAnimator.Setup
            .StartFrom(FPanel.PropY)
            .FinishAt(-FPanel.PropHeight)
            .Duration(0.2)
            .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin FPanel.Y(aVal); End)
            .OnFinish(
               Procedure
               Begin
               FPanelAnimYID := 0;
               NoteHideAnimFinished;
               End)
            .Start;
         End;
      SlideBottom:
         Begin
         Inc(FHidePendingAnims);
         FPanelAnimYID := TNeoAnimator.Setup
            .StartFrom(FPanel.PropY)
            .FinishAt(PropHeight)
            .Duration(0.2)
            .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin FPanel.Y(aVal); End)
            .OnFinish(
               Procedure
               Begin
               FPanelAnimYID := 0;
               NoteHideAnimFinished;
               End)
            .Start;
         End;
      SlideLeft:
         Begin
         Inc(FHidePendingAnims);
         FPanelAnimXID := TNeoAnimator.Setup
            .StartFrom(FPanel.PropX)
            .FinishAt(-FPanel.PropWidth)
            .Duration(0.2)
            .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin FPanel.X(aVal); End)
            .OnFinish(
               Procedure
               Begin
               FPanelAnimXID := 0;
               NoteHideAnimFinished;
               End)
            .Start;
         End;
      SlideRight:
         Begin
         Inc(FHidePendingAnims);
         FPanelAnimXID := TNeoAnimator.Setup
            .StartFrom(FPanel.PropX)
            .FinishAt(PropWidth)
            .Duration(0.2)
            .AnimateFloat(Procedure(aID: Integer; aVal: Single) Begin FPanel.X(aVal); End)
            .OnFinish(
               Procedure
               Begin
               FPanelAnimXID := 0;
               NoteHideAnimFinished;
               End)
            .Start;
         End;
      End;

NoteHideAnimFinished; { libera o token do setup }
End;

procedure TNeoPopUp.DimmerClick(Sender : TObject);
begin
{ Fora do dispatch do toque nativo Android. }
TThread.ForceQueue(Nil,
   Procedure
   Begin
   Hide;
   End);
end;

function TNeoPopUp.Margins(aValue: Single): TNeoPopUp;
begin
Result   := Self;
FMargins := aValue;
end;

function TNeoPopUp.Padding(aValue: Single): TNeoPopUp;
begin
Result := Self;
FPanel.Padding(aValue);
end;

Procedure TNeoPopUp.SetAutoHeight(Const aValue : Boolean);
Begin
FAutoHeight := aValue;
If Assigned(FPanel) Then
   FPanel.AutoHeight(aValue);
End;

Function TNeoPopUp.AutoHeight(Const aValue : Boolean) : TNeoPopUp;
Begin
PropAutoHeight := aValue;
Result := Self;
End;

Function TNeoPopUp.Height(Const aValue : Single) : TNeoPopUp;
Begin
FPanelHeight   := aValue;
PropAutoHeight := False;
If Assigned(FPanel) Then
   FPanel.Height(aValue);
Result := Self;
End;

Function TNeoPopUp.Theme : TNeoThemeDefBuilder<TNeoPopUp>;
Begin
Result := TNeoThemeDefBuilder<TNeoPopUp>.Create(Self);
End;

function TNeoPopUp.Presentation : TNeoPopUpPresentationBuilder;
begin
Result := TNeoPopUpPresentationBuilder.Create(Self);
end;

Procedure TNeoPopUp.AddContent(Const aWidget : TNeoCoreControl);
Var
   LAdded : Boolean;
Begin
{ Filho do painel. Child do ancestral cairia no dimmer e o painel ficaria vazio. }
If aWidget = Nil Then Exit;
LAdded := (FPanel.GetChildren = Nil) Or Not FPanel.GetChildren.Contains(aWidget);
If aWidget.PropAlign = TNeoAlign.None Then
   aWidget.Align.Top;
FPanel.AddChild(aWidget);
If LAdded Then
   DoChildAdded;
End;

Procedure TNeoPopUp.SetContents(Const aWidgets : Array Of TNeoCoreControl);
Var
   LWidget : TNeoCoreControl;
   LKeep   : TList<TNeoCoreControl>;
   LCtrl   : TNeoCoreControl;
   I       : Integer;
Begin
LKeep := TList<TNeoCoreControl>.Create;
Try
   For LWidget In aWidgets Do
      If LWidget <> Nil Then
         LKeep.Add(LWidget);
   If FPanel.GetChildren <> Nil Then
      Begin
      For I := FPanel.GetChildren.Count - 1 DownTo 0 Do
         Begin
         LCtrl := FPanel.GetChildren[I];
         FPanel.RemoveChild(LCtrl);
         If Not LKeep.Contains(LCtrl) Then
            LCtrl.Free;
         End;
      End;
   FAddingChildren := True;
   Try
      For LWidget In aWidgets Do
         AddContent(LWidget);
   Finally
      FAddingChildren := False;
      End;
Finally
   LKeep.Free;
   End;
DoChildrenAdded;
End;

function TNeoPopUp.FreeOnHide(const aValue: Boolean): TNeoPopUp;
begin
Inherited FreeOnHide(aValue);
Result := Self;
end;

procedure TNeoPopUp.FireOnHide(Sender: TObject);
begin
if Assigned(FOnHideProc) then
   FOnHideProc;
if Assigned(FOnHideProcSender) then
   FOnHideProcSender(Sender);
end;

function TNeoPopUp.OnHide(aEvent: TNotifyEvent): TNeoPopUp;
begin
FOnHideProc := nil;
FOnHideProcSender := nil;
TNeoFrameBase(Self).OnHide := aEvent;
Result := Self;
end;

function TNeoPopUp.OnHide(aProc: TProc): TNeoPopUp;
begin
FOnHideProc := aProc;
FOnHideProcSender := nil;
TNeoFrameBase(Self).OnHide := FireOnHide;
Result := Self;
end;

function TNeoPopUp.OnHide(aProc: TProc<TObject>): TNeoPopUp;
begin
FOnHideProc := nil;
FOnHideProcSender := aProc;
TNeoFrameBase(Self).OnHide := FireOnHide;
Result := Self;
end;

procedure TNeoPopUp.FireOnShow(Sender: TObject);
begin
if Assigned(FOnShowProc) then
   FOnShowProc;
if Assigned(FOnShowProcSender) then
   FOnShowProcSender(Sender);
end;

function TNeoPopUp.OnShow(aEvent: TNotifyEvent): TNeoPopUp;
begin
FOnShowProc := nil;
FOnShowProcSender := nil;
TNeoFrameBase(Self).OnShow := aEvent;
Result := Self;
end;

function TNeoPopUp.OnShow(aProc: TProc): TNeoPopUp;
begin
FOnShowProc := aProc;
FOnShowProcSender := nil;
TNeoFrameBase(Self).OnShow := FireOnShow;
Result := Self;
end;

function TNeoPopUp.OnShow(aProc: TProc<TObject>): TNeoPopUp;
begin
FOnShowProc := nil;
FOnShowProcSender := aProc;
TNeoFrameBase(Self).OnShow := FireOnShow;
Result := Self;
end;

procedure TNeoPopUp.ShowAt(const aX, aY : Single);
begin
FStartX := aX;
FStartY := aY;
If FEntrance = TNeoPopUpEntrance.Context Then
   Begin
   FPanel.Align.None;
   FPanel.Pos(aX, aY);
   If FPanel.PropX + FPanel.PropWidth > PropWidth   Then FPanel.PropX := PropWidth - FPanel.PropWidth - 8;
   If FPanel.PropY + FPanel.PropHeight > PropHeight Then FPanel.PropY := PropY + PropHeight - FPanel.PropHeight - 8;
   End;
Show;
end;

Procedure TNeoPopUp.Show;
Begin
{ O Create grava o tema cedo demais. O Show relê cor, borda e sombra do slot atual. }
ApplyDimmer;
ApplyPanelSurface;
Inherited;
End;

Function TNeoPopUp.DimmerFill : TAlphaColor;
Var
   LColor   : TAlphaColorRec;
   LOpacity : Single;
Begin
LColor   := TAlphaColorRec(FDimmerColor);
LOpacity := FDimmerOpacity;
If LOpacity < 0 Then
   LOpacity := 0
Else If LOpacity > 1 Then
   LOpacity := 1;
LColor.A := Round(LColor.A * LOpacity);
Result   := LColor.Color;
End;

Procedure TNeoPopUp.ApplyDimmer;
Begin
{ O frame é o dimmer. O tema de painel não pode ocupar esse fundo. }
FUseThemeBackground := False;
FBgOpacity          := 1;
Background.Color(DimmerFill).Done;
End;

Procedure TNeoPopUp.SetDimmerColor(Const aValue : TAlphaColor);
Begin
FDimmerColor := aValue;
ApplyDimmer;
End;

Procedure TNeoPopUp.SetDimmerOpacity(Const aValue : Single);
Begin
FDimmerOpacity := aValue;
ApplyDimmer;
End;

Function TNeoPopUp.ResolveRenderBgColor : TAlphaColor;
Begin
Result := DimmerFill;
End;

procedure TNeoPopUp.ApplyPanelSurface;
Var
   LSurface : TNeoPanelSurfaceSpec;
begin
If Not Assigned(FPanel) Then Exit;
{ O cartão usa o mesmo papel e o mesmo slot do popup. O fill não é copiado:
  ThemedFill lê a cor do tema na pintura. Uma cópia travada ficava Null. }
FPanel.SetRole(FRole);
If FPanelSlot <> TNeoPanelKind.Primary Then
   FPanel.SetPanelKind(FPanelSlot);
LSurface := PanelSurface;
If FPanelBgCustom Then
   Begin
   FPanel.Background.Color(FPanelBgColor).Done;
   End
Else If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
   Begin
   FPanel.UseTheme(True);
   FPanel.UseThemeBackground(True);
   FPanel.UseThemeBorder(False);
   FPanel.UseThemeShadows(True);
   TNeoShapeAccess(FPanel).FLockFill := False;
   FPanel.SetPanelKind(TNeoPanelKind.Accent);
   FPanel.Background.BorderNone.Done;
   Exit;
   End
Else
   Begin
   FPanel.UseTheme(False);
   TNeoShapeAccess(FPanel).FLockFill := False;
   FPanel
      .Background
         .Color(LSurface.Background.Color)
         .Radius(LSurface.Background.Radius)
         .Done;
   End;
If PropUseThemeBorder Then
   WriteThemeBorder(FPanel, LSurface.Background.BorderColor, LSurface.Background.Thickness)
Else
   FPanel.Background.BorderNone.Done;
WriteThemeShadow(FPanel, LSurface.Shadow, LSurface.Background.Elevation);
end;

procedure TNeoPopUp.ApplyTheme;
begin
inherited;
//ApplyPanelSurface;
end;

end.
