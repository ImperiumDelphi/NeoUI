unit NeoUI.WaitWidget;

interface

uses
   System.SysUtils,
   System.Classes,
   System.UITypes,
   FMX.Types,
   NeoUI.SvgWidget,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.Interfaces,
   NeoUI.WaitAnimations;

Type
   TNeoWaitWidget = Class;

   INeoDSLWaitWidget = interface
      ['{C0E10017-5A10-4E21-9B01-000000000017}']
      Function WaitType : TNeoWaitTypePicker<TNeoWaitWidget>;
      Function WaitColor(Const aValue : TAlphaColor) : TNeoWaitWidget;
      Function CustomSVG(Const aValue : String) : TNeoWaitWidget;
      Function Align : TNeoAlignPicker<TNeoWaitWidget>;
      Function Margins(aL, aT, aR, aB : Single) : TNeoWaitWidget;
      Function Size(Const aW, aH : Single) : TNeoWaitWidget;
   End;

   TNeoWaitWidget = Class(TNeoSvgWidget, INeoDSLWaitWidget)
      Private
         FWaitType  : TNeoWaitType;
         FWaitColor : TAlphaColor;
         FLockColor : Boolean;
         FCustomSVG : String;
         Procedure SetPropWaitType (Const aValue : TNeoWaitType);
         Procedure SetPropWaitColor(Const aValue : TAlphaColor);
         Procedure SetPropCustomSVG(Const aValue : String);
         Procedure UpdateSVG;
      Protected
         { Temas }
         Procedure ApplyThemeColors; Override;
      Public
         Constructor Create; Override;
         Function Start : TNeoWaitWidget; Reintroduce;
         Function Stop  : TNeoWaitWidget; Reintroduce;

         Function Role : TNeoRoleBuilder<TNeoWaitWidget>; Overload;
         Function Panel : TNeoPanelKindBuilder<TNeoWaitWidget>;

         Function WaitType  : TNeoWaitTypePicker<TNeoWaitWidget>;
         Function WaitColor(Const aValue : TAlphaColor) : TNeoWaitWidget;
         Function CustomSVG(Const aValue : String)      : TNeoWaitWidget;

         { Reintrodução de Métodos da Base para manter Fluency do Tipo }
         Function Align                               : TNeoAlignPicker<TNeoWaitWidget>; Reintroduce;
         Function Margins(aL, aT, aR, aB : Single)           : TNeoWaitWidget; Reintroduce;
         Function Size   (Const aW, aH : Single)             : TNeoWaitWidget; Reintroduce;

         Property PropWaitType  : TNeoWaitType  Read FWaitType  Write SetPropWaitType;
         Property PropWaitColor : TAlphaColor  Read FWaitColor Write SetPropWaitColor;
         Property PropCustomSVG : String       Read FCustomSVG Write SetPropCustomSVG;
      End;

implementation

Uses
   NeoUI.Theme;

{ TNeoWaitWidget }

Constructor TNeoWaitWidget.Create;
Begin
Inherited Create;
AutoPlay(False);
UseThemeBackground(False);
UseThemeBorder(False);
UseThemeShadows(False);
Bg(TAlphaColors.Null);
Background.BorderNone.Done;
FWaitType := TNeoWaitType.CircleSpin;
ApplyThemeColors;
Start;
End;

Function TNeoWaitWidget.Start : TNeoWaitWidget;
Begin
Play;
Result := Self;
End;

Function TNeoWaitWidget.Stop : TNeoWaitWidget;
Begin
Inherited Stop;
Result := Self;
End;

Procedure TNeoWaitWidget.SetPropWaitType(Const aValue : TNeoWaitType);
Begin
If FWaitType <> aValue Then
   Begin
   FWaitType := aValue;
   UpdateSVG;
   End;
End;

Procedure TNeoWaitWidget.SetPropWaitColor(Const aValue : TAlphaColor);
Begin
FLockColor := True;
If FWaitColor <> aValue Then
   Begin
   FWaitColor := aValue;
   UpdateSVG;
   End;
End;

Procedure TNeoWaitWidget.SetPropCustomSVG(Const aValue : String);
Begin
If FCustomSVG <> aValue Then
   Begin
   FCustomSVG := aValue;
   If FWaitType = TNeoWaitType.Custom Then UpdateSVG;
   End;
End;

Function TNeoWaitWidget.WaitType : TNeoWaitTypePicker<TNeoWaitWidget>;
Begin
Result := TNeoWaitTypePicker<TNeoWaitWidget>.Create(
   Procedure(aValue : TNeoWaitType)
   Begin
   Self.SetPropWaitType(aValue);
   End, Self);
End;

Function TNeoWaitWidget.WaitColor(Const aValue : TAlphaColor) : TNeoWaitWidget;
Begin
PropWaitColor := aValue;
Result        := Self;
End;

Function TNeoWaitWidget.CustomSVG(Const aValue : String) : TNeoWaitWidget;
Begin
PropCustomSVG := aValue;
Result        := Self;
End;

Function TNeoWaitWidget.Align : TNeoAlignPicker<TNeoWaitWidget>;
Begin
Result := TNeoAlignPicker<TNeoWaitWidget>.Create(
   Procedure(aValue : TNeoAlign)
   Begin
   Self.PropAlign := aValue;
   End, Self);
End;

Function TNeoWaitWidget.Margins(aL, aT, aR, aB : Single) : TNeoWaitWidget;
Begin
Inherited Margins(aL, aT, aR, aB);
Result := Self;
End;

Function TNeoWaitWidget.Size(Const aW, aH : Single) : TNeoWaitWidget;
Begin
Inherited Size(aW, aH);
Result := Self;
End;

Procedure TNeoWaitWidget.UpdateSVG;
Var
   LSvg : String;
Begin
If PropDom = Nil Then Exit;
LSvg := '';
Case FWaitType Of
   TNeoWaitType.CircleSpin      : LSvg := TNeoWaitAnimations.CircleSpin     (FWaitColor);
   TNeoWaitType.ThreeDotsBounce : LSvg := TNeoWaitAnimations.ThreeDotsBounce(FWaitColor);
   TNeoWaitType.WindowsRing     : LSvg := TNeoWaitAnimations.WindowsRing    (FWaitColor);
   TNeoWaitType.Pulse           : LSvg := TNeoWaitAnimations.Pulse          (FWaitColor);
   TNeoWaitType.Wave            : LSvg := TNeoWaitAnimations.Wave           (FWaitColor);
   TNeoWaitType.DualRing        : LSvg := TNeoWaitAnimations.DualRing       (FWaitColor);
   TNeoWaitType.Clock           : LSvg := TNeoWaitAnimations.Clock          (FWaitColor);
   TNeoWaitType.Gear            : LSvg := TNeoWaitAnimations.Gear           (FWaitColor);
   TNeoWaitType.FadingGrid      : LSvg := TNeoWaitAnimations.FadingGrid     (FWaitColor);
   TNeoWaitType.InfinityLoop    : LSvg := TNeoWaitAnimations.InfinityLoop   (FWaitColor);
   TNeoWaitType.Custom          : LSvg := FCustomSVG;
   End;

If LSvg <> '' Then
   Begin
   Stop;
   LoadFromString(LSvg);
   Loop(True);
   Start;
   End;
End;

Function TNeoWaitWidget.Role : TNeoRoleBuilder<TNeoWaitWidget>;
Begin
Result := TNeoRoleBuilder<TNeoWaitWidget>.Create(Self);
End;

Function TNeoWaitWidget.Panel : TNeoPanelKindBuilder<TNeoWaitWidget>;
Begin
Result := TNeoPanelKindBuilder<TNeoWaitWidget>.Create(Self);
End;

Procedure TNeoWaitWidget.ApplyThemeColors;
Var
   LWaits : TNeoWaitsCatalog;
   LColor : TAlphaColor;
Begin
Inherited ApplyThemeColors;
If FLockColor Or (FWaitType = TNeoWaitType.Custom) Then Exit;
LWaits := NeoTheme.ActiveRole(FRole).Waits;
If LWaits.PrimaryColor <> TAlphaColors.Null Then
   LColor := LWaits.PrimaryColor
Else
   LColor := NeoTheme.Colors.WaitColor;
If LColor = FWaitColor Then Exit;
FWaitColor := LColor;
UpdateSVG;
End;

end.
