unit NeoUI.ButtonGroup;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   FMX.Types,
   FMX.Graphics,
   FMX.Controls,
   System.Skia,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Theme,
   NeoUI.CoreShape,
   NeoUI.VSync,
   NeoUI.Ani,
   NeoUI.PubSub,
   NeoUI.Layouts,
   NeoUI.WidgetBase,
   NeoUI.Buttons;

type
   TNeoElasticButtonGroup = class; // Forward
   TNeoElasticButtonGroupBtnBuilder = class;

   TNeoElasticButtonGroupBuilder = class
   private
      FOwner: TNeoElasticButtonGroup;
   public
      constructor Create(aOwner: TNeoElasticButtonGroup);
      function Style         (const aStyle: Integer)           : TNeoElasticButtonGroupBuilder;
      function Button                                          : TNeoElasticButtonGroupBtnBuilder;
      function AlignItems                                      : TNeoStackAlignPicker<TNeoElasticButtonGroupBuilder>;
      function UseColorsList (const aValue: Boolean = True)    : TNeoElasticButtonGroupBuilder;
      function UseThemeColors(const aValue: Boolean = True)    : TNeoElasticButtonGroupBuilder;
      function Group                                           : TNeoElasticButtonGroup;
      function Build         (aOwner: TObject = nil)           : TNeoElasticButtonGroup;
   end;

   TNeoElasticButtonGroupBtnBuilder = class
   private
      FParentBuilder: TNeoElasticButtonGroupBuilder;
      FGroup: TNeoElasticButtonGroup;
      FButton: TNeoIconTextButton;
      FHasCustomCorners: Boolean;
   public
      constructor Create(aParent: TNeoElasticButtonGroupBuilder; aGroup: TNeoElasticButtonGroup);
      function Icon: TNeoIconDefBuilder<TNeoElasticButtonGroupBtnBuilder>; Overload;
      function Icon(const aIconDef: TNeoIconDefinitions): TNeoElasticButtonGroupBtnBuilder; Overload;
      function IconName(const aValue: String): TNeoElasticButtonGroupBtnBuilder;
      function IconColor(const aColor: TAlphaColor): TNeoElasticButtonGroupBtnBuilder;
      function TextColor(const aColor: TAlphaColor): TNeoElasticButtonGroupBtnBuilder;
      function Text: TNeoTextDefBuilder<TNeoElasticButtonGroupBtnBuilder>; Overload;
      function Text(const aStr: String): TNeoElasticButtonGroupBtnBuilder; Overload;
      function Text(const aLang : TNeoLang; const aStr : String) : TNeoElasticButtonGroupBtnBuilder; Overload;
      function Text(const aItems : Array Of TNeoLangText) : TNeoElasticButtonGroupBtnBuilder; Overload;
      function Caption(const aStr: String): TNeoElasticButtonGroupBtnBuilder; Overload;
      function Caption(const aLang : TNeoLang; const aStr : String) : TNeoElasticButtonGroupBtnBuilder; Overload;
      function Caption(const aItems : Array Of TNeoLangText) : TNeoElasticButtonGroupBtnBuilder; Overload;
      function Bg(const aColor: TAlphaColor): TNeoElasticButtonGroupBtnBuilder;
      function Radius(const aValue: Single): TNeoElasticButtonGroupBtnBuilder; Overload;
      function Radius(const aTL, aTR, aBR, aBL: Single): TNeoElasticButtonGroupBtnBuilder; Overload;
      function OnClick      (aEvent : TNotifyEvent) : TNeoElasticButtonGroupBtnBuilder; Overload;
      function OnClick      (aProc  : TProc<TObject>) : TNeoElasticButtonGroupBtnBuilder; Overload;
      function Width(const aValue: Single): TNeoElasticButtonGroupBtnBuilder;
      function Done: TNeoElasticButtonGroupBuilder;
      function Group: TNeoElasticButtonGroupBuilder;
   end;

   TNeoElasticButtonGroup = class(TNeoClickableWidget)
   private
      FStack: TNeoStackLayout;
      FCornerRadius: Single;
      FSpacing: Single;
      FExpandedRatio: Single;
      FAlignItems: TNeoStackAlignment;
      FInteractedChild: TNeoButtonBase;
      FLastInteractedChild: TNeoButtonBase;
      FUseColorsList: Boolean;

      FAnimID: Integer;
      FAnimStep: Single;
      FChildOriginalWidths: array of Single;
      FChildFlexSettings   : array of Boolean;
      FChildDefinedWidths  : array of Single;
      FChildDefinedColors  : array of TAlphaColor;

      procedure SetCornerRadius(const aValue: Single);
      procedure SetSpacing(const aValue: Single);
      procedure ChildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
      procedure ChildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
      procedure ChildMouseLeave(Sender: TObject);
      procedure AnimateExpansion(const aTarget: Single);
      procedure ApplyElasticWidths;
   public
      constructor Create; override;
      destructor Destroy; override;

      Function Role : TNeoRoleBuilder<TNeoElasticButtonGroup>; Overload;
      Function Panel : TNeoPanelKindBuilder<TNeoElasticButtonGroup>;
      function Background: TNeoBackgroundBuilder<TNeoElasticButtonGroup>;

      function AlignItems : TNeoStackAlignPicker<TNeoElasticButtonGroup>;
      function UseColorsList(const aValue: Boolean): TNeoElasticButtonGroup;
      procedure RefreshCorners;
      function BeginGroup: TNeoElasticButtonGroupBuilder;
      property Stack: TNeoStackLayout read FStack;
   protected
      procedure Resize; override;
      procedure ApplyDefaultColors; override;
      procedure ApplyThemeColors;   override;
   Public
      property PropCornerRadius: Single read FCornerRadius write SetCornerRadius;
      property PropAlignItems: TNeoStackAlignment read FAlignItems write FAlignItems default TNeoStackAlignment.Start;
      property PropUseColorsList: Boolean read FUseColorsList write FUseColorsList default True;

   end;

implementation

Type
   TNeoClickableWidgetAccess = Class(TNeoClickableWidget);

{ ============================================================================ }
{ TNeoElasticButtonGroupBuilder }
{ ============================================================================ }

constructor TNeoElasticButtonGroupBuilder.Create(aOwner: TNeoElasticButtonGroup);
begin
FOwner := aOwner;
end;

function TNeoElasticButtonGroupBuilder.Style(const aStyle: Integer): TNeoElasticButtonGroupBuilder;
begin
Result := Self;
end;

function TNeoElasticButtonGroupBuilder.Button: TNeoElasticButtonGroupBtnBuilder;
begin
Result := TNeoElasticButtonGroupBtnBuilder.Create(Self, FOwner);
end;

Function TNeoElasticButtonGroupBuilder.AlignItems : TNeoStackAlignPicker<TNeoElasticButtonGroupBuilder>;
Begin
Result := TNeoStackAlignPicker<TNeoElasticButtonGroupBuilder>.Create(
   Procedure(aValue : TNeoStackAlignment)
   Begin
   FOwner.PropAlignItems := aValue;
   End, Self);
End;

function TNeoElasticButtonGroupBuilder.UseColorsList(const aValue: Boolean): TNeoElasticButtonGroupBuilder;
begin
FOwner.PropUseColorsList := aValue;
Result := Self;
end;

function TNeoElasticButtonGroupBuilder.UseThemeColors(const aValue: Boolean): TNeoElasticButtonGroupBuilder;
begin
FOwner.UseThemeColors(aValue);
Result := Self;
end;

function TNeoElasticButtonGroupBuilder.Group: TNeoElasticButtonGroup;
begin
FOwner.RefreshCorners;
FOwner.ApplyTheme;
Result := FOwner;
Free;
end;

function TNeoElasticButtonGroupBuilder.Build(aOwner: TObject = nil): TNeoElasticButtonGroup;
begin
FOwner.RefreshCorners;
FOwner.ApplyTheme;
if aOwner <> nil then
   TNeoCoreControl(aOwner).Child(FOwner);
Result := FOwner;
Free;
end;

{ ============================================================================ }
{ TNeoElasticButtonGroupBtnBuilder }
{ ============================================================================ }

constructor TNeoElasticButtonGroupBtnBuilder.Create(aParent: TNeoElasticButtonGroupBuilder; aGroup: TNeoElasticButtonGroup);
begin
FParentBuilder := aParent;
FGroup := aGroup;
FButton := TNeoIconTextButton.Create;
FButton
   .Caption('')
   .Theme
      .Use
      .Colors(False)
      .Background(False)
      .Done
   .Width(0) // 0 indíca botão flexível que preencherá o espaço
   .HitTest(True);
aGroup.Stack.AddChild(FButton);

// Registra como Flex no array persistente do grupo
SetLength(aGroup.FChildFlexSettings,  aGroup.Stack.GetChildren.Count);
SetLength(aGroup.FChildDefinedWidths, aGroup.Stack.GetChildren.Count);
SetLength(aGroup.FChildDefinedColors, aGroup.Stack.GetChildren.Count);
aGroup.FChildFlexSettings [aGroup.Stack.GetChildren.Count - 1] := True;
aGroup.FChildDefinedWidths[aGroup.Stack.GetChildren.Count - 1] := 0;
aGroup.FChildDefinedColors[aGroup.Stack.GetChildren.Count - 1] := TAlphaColors.Null;
// Acopla os listeners para M3 Expressive Engine
FButton.PropOnMouseDown := aGroup.ChildMouseDown;
FButton.PropOnMouseUp   := aGroup.ChildMouseUp;
FButton.PropOnMouseLeave:= aGroup.ChildMouseLeave;
FHasCustomCorners   := False;
end;

function TNeoElasticButtonGroupBtnBuilder.Icon: TNeoIconDefBuilder<TNeoElasticButtonGroupBtnBuilder>;
begin
Result := TNeoIconDefBuilder<TNeoElasticButtonGroupBtnBuilder>.Create(Self, FButton.PropIcon);
end;

function TNeoElasticButtonGroupBtnBuilder.Icon(const aIconDef: TNeoIconDefinitions): TNeoElasticButtonGroupBtnBuilder;
begin
If aIconDef <> Nil Then
   FButton.PropIcon.Assign(aIconDef);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.IconName(const aValue: String): TNeoElasticButtonGroupBtnBuilder;
begin
FButton.IconName(aValue);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.IconColor(const aColor: TAlphaColor): TNeoElasticButtonGroupBtnBuilder;
begin
FButton.Icon.Color(aColor).Done;
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.TextColor(const aColor: TAlphaColor): TNeoElasticButtonGroupBtnBuilder;
begin
FButton.Text.Font.Color(aColor).Done.Done;
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Text: TNeoTextDefBuilder<TNeoElasticButtonGroupBtnBuilder>;
begin
Result := TNeoTextDefBuilder<TNeoElasticButtonGroupBtnBuilder>.Create(Self, FButton.PropText);
end;

function TNeoElasticButtonGroupBtnBuilder.Text(const aStr: String): TNeoElasticButtonGroupBtnBuilder;
begin
FButton.Caption(aStr);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Text(const aLang : TNeoLang; const aStr : String) : TNeoElasticButtonGroupBtnBuilder;
begin
FButton.Caption(aLang, aStr);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Text(const aItems : Array Of TNeoLangText) : TNeoElasticButtonGroupBtnBuilder;
begin
FButton.Caption(aItems);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Caption(const aStr: String): TNeoElasticButtonGroupBtnBuilder;
begin
FButton.Caption(aStr);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Caption(const aLang : TNeoLang; const aStr : String) : TNeoElasticButtonGroupBtnBuilder;
begin
FButton.Caption(aLang, aStr);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Caption(const aItems : Array Of TNeoLangText) : TNeoElasticButtonGroupBtnBuilder;
begin
FButton.Caption(aItems);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Bg(const aColor: TAlphaColor): TNeoElasticButtonGroupBtnBuilder;
var
   LIdx : Integer;
begin
FButton.Background.Color(aColor).Done;
LIdx := FGroup.Stack.GetChildren.Count - 1;
FGroup.FChildDefinedColors[LIdx] := aColor;
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Radius(const aValue: Single): TNeoElasticButtonGroupBtnBuilder;
begin
FHasCustomCorners    := True;
FButton.PropTagFloat := 1.0; // Usaremos TagFloat como flag pra saltar o RefreshCorners
FButton.Background.Radius(aValue).Done;
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Radius(const aTL, aTR, aBR, aBL: Single): TNeoElasticButtonGroupBtnBuilder;
begin
FHasCustomCorners    := True;
FButton.PropTagFloat := 1.0;
FButton.Background.Radius(aTL, aTR, aBR, aBL).Done;
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.OnClick(aEvent: System.Classes.TNotifyEvent): TNeoElasticButtonGroupBtnBuilder;
begin
FButton.OnClick(aEvent);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.OnClick(aProc: TProc<TObject>): TNeoElasticButtonGroupBtnBuilder;
begin
FButton.OnClick(aProc);
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Width(const aValue: Single): TNeoElasticButtonGroupBtnBuilder;
var
   LIdx : Integer;
begin
FButton.PropWidth := aValue;
// Marca como não-flex e guarda a largura original definida pelo dev
LIdx := FGroup.Stack.GetChildren.Count - 1;
FGroup.FChildFlexSettings [LIdx] := False;
FGroup.FChildDefinedWidths[LIdx] := aValue;
Result := Self;
end;

function TNeoElasticButtonGroupBtnBuilder.Done: TNeoElasticButtonGroupBuilder;
begin
Result := FParentBuilder;
Free;
end;

function TNeoElasticButtonGroupBtnBuilder.Group: TNeoElasticButtonGroupBuilder;
begin
Result := FParentBuilder;
Free;
end;

{ ============================================================================ }
{ TNeoElasticButtonGroup }
{ ============================================================================ }

constructor TNeoElasticButtonGroup.Create;
begin
inherited Create;
SetRole(TNeoRole.nrPrimary);
Background
   .None
   .Done
.UseTheme(True)
.UseThemeColors(False)
.Width(300)
.Height(48);
FSpacing         := 2;
FAlignItems      := TNeoStackAlignment.Start;
FExpandedRatio   := 0.24; // Expansão elástica expressiva (24%)
FUseColorsList   := False;
FAnimID          := 0;

FAnimStep        := 0;
FInteractedChild := nil;
FStack := TNeoStackLayout.Create;
FStack
   .Orientation.Horizontal
   .Spacing(FSpacing)
   .UseTheme(False)
   .Bg(TAlphaColors.Null)
   .UnifiedShadows(True)
   .Align.Client;
AddChild(FStack);
end;

Function TNeoElasticButtonGroup.Role : TNeoRoleBuilder<TNeoElasticButtonGroup>;
Begin
Result := TNeoRoleBuilder<TNeoElasticButtonGroup>.Create(Self);
End;

Function TNeoElasticButtonGroup.Panel : TNeoPanelKindBuilder<TNeoElasticButtonGroup>;
Begin
Result := TNeoPanelKindBuilder<TNeoElasticButtonGroup>.Create(Self);
End;

destructor TNeoElasticButtonGroup.Destroy;
begin
{ Cancela animações ativas da expansão elástica }
if FAnimID <> 0 then
   TNeoAnimator.CancelAnimation(FAnimID);
   
{ Limpa referências e arrays dinâmicos }
FStack := Nil; // Referência aos filhos (gerenciados pelo componente pai)
SetLength(FChildOriginalWidths, 0);
SetLength(FChildFlexSettings, 0);
SetLength(FChildDefinedWidths, 0);
SetLength(FChildDefinedColors, 0);
inherited;
end;

procedure TNeoElasticButtonGroup.ApplyDefaultColors;
var
   Li     : Integer;
   LBtnIdx: Integer;
   LBtn   : TNeoIconTextButton;
begin
Inherited ApplyDefaultColors;
if not Assigned(FStack) then Exit;
LBtnIdx := 0;
for Li := 0 to FStack.GetChildren.Count - 1 do
   begin
   if FStack.GetChildren[Li] is TNeoIconTextButton then
      begin
      LBtn := TNeoIconTextButton(FStack.GetChildren[Li]);
      // Se o desenvolvedor definiu uma cor manual (.Bg), restauramos aqui
      if FChildDefinedColors[LBtnIdx] <> TAlphaColors.Null then
         begin
         LBtn.Theme.Background(False).Done;
         LBtn.Background.Color(FChildDefinedColors[LBtnIdx]).Done;
         end;
      Inc(LBtnIdx);
      end;
   end;
end;

procedure TNeoElasticButtonGroup.ApplyThemeColors;
var
   Li       : Integer;
   LBtnIdx  : Integer;
   LBtn     : TNeoIconTextButton;
   LBg      : TAlphaColor;
   LContrast: TAlphaColor;
   LRoleDef : TNeoRoleDefinition;
begin
Inherited ApplyThemeColors;
if not Assigned(FStack) then Exit;
LRoleDef := NeoTheme.ActiveRole(FRole);
LBtnIdx := 0;
for Li := 0 to FStack.GetChildren.Count - 1 do
   begin
   if FStack.GetChildren[Li] is TNeoIconTextButton then
      begin
      LBtn := TNeoIconTextButton(FStack.GetChildren[Li]);
      LBg  := TNeoClickableWidgetAccess(LBtn).FBgColor;
      if (LBtnIdx < Length(FChildDefinedColors)) And
         (FChildDefinedColors[LBtnIdx] <> TAlphaColors.Null) Then
         Begin
         LBg := FChildDefinedColors[LBtnIdx];
         If Not TNeoClickableWidgetAccess(LBtn).FLockFill Then
            LBtn.Background.Color(LBg).Done;
         End
      Else If Not TNeoClickableWidgetAccess(LBtn).FLockFill Then
         Begin
         if FUseColorsList then
            begin
            TNeoClickableWidgetAccess(LBtn).FUseThemeBackground := False;
            if Length(NeoTheme.Colors.ColorList) > 0 then
               Begin
               LBg := NeoTheme.Colors.ColorList[LBtnIdx mod 16];
               TNeoClickableWidgetAccess(LBtn).FBgColor       := LBg;
               TNeoClickableWidgetAccess(LBtn).FBgGradient    := Nil;
               TNeoClickableWidgetAccess(LBtn).FBgShader      := Nil;
               TNeoClickableWidgetAccess(LBtn).FBgShaderDirty := False;
               TNeoClickableWidgetAccess(LBtn).FBuffer        := Nil;
               TNeoClickableWidgetAccess(LBtn).MarkDirty;
               End;
            end
         else
            begin
            LBtn.SetRole(FRole);
            LBg := LRoleDef.Buttons.Normal.Background.Color;
            end;
         End;

      { Cor automática de ícone e texto: respeita locks manuais; usa contraste no ColorList/Bg custom ou a Role ativa }
      If FUseColorsList Or
         ((LBtnIdx < Length(FChildDefinedColors)) And (FChildDefinedColors[LBtnIdx] <> TAlphaColors.Null)) Then
         Begin
         LContrast := TNeoColors.ContrastColor(LBg);
         If (LBtn.PropIcon <> Nil) And (Not LBtn.PropIcon.PropThemeColorLocked) Then
            LBtn.PropIcon.PropColor := LContrast;
         If (LBtn.PropText <> Nil) And (Not LBtn.PropText.PropThemeColorLocked) Then
            LBtn.PropText.PropFontColor := LContrast;
         End
      Else
         Begin
         If (LBtn.PropIcon <> Nil) And (Not LBtn.PropIcon.PropThemeColorLocked) Then
            LBtn.PropIcon.PropColor := LRoleDef.Buttons.Normal.Icon.Fill;
         If (LBtn.PropText <> Nil) And (Not LBtn.PropText.PropThemeColorLocked) Then
            LBtn.PropText.PropFontColor := LRoleDef.Buttons.Normal.Text.Color;
         End;

      If NeoTheme.Style = TNeoThemeStyle.tsNeumorphism Then
         Begin
         LBtn.UseTheme(True);
         LBtn.UseThemeShadows(True);
         End;
      Inc(LBtnIdx);
      end;
   end;
end;

function TNeoElasticButtonGroup.Background: TNeoBackgroundBuilder<TNeoElasticButtonGroup>;
begin
Result := TNeoBackgroundBuilder<TNeoElasticButtonGroup>.Create(Self);
end;

procedure TNeoElasticButtonGroup.SetCornerRadius(const aValue: Single);
begin
FCornerRadius := aValue;
RefreshCorners;
end;

procedure TNeoElasticButtonGroup.SetSpacing(const aValue: Single);
begin
if SameValue(FSpacing, aValue, 0.001) then
   Exit;
FSpacing := aValue;
if Assigned(FStack) then
   FStack.Spacing(FSpacing);
RefreshCorners;
end;

procedure TNeoElasticButtonGroup.Resize;
begin
inherited;
RefreshCorners;
end;

function TNeoElasticButtonGroup.BeginGroup: TNeoElasticButtonGroupBuilder;
begin
Result := TNeoElasticButtonGroupBuilder.Create(Self);
end;

Function TNeoElasticButtonGroup.AlignItems : TNeoStackAlignPicker<TNeoElasticButtonGroup>;
Begin
Result := TNeoStackAlignPicker<TNeoElasticButtonGroup>.Create(
   Procedure(aValue : TNeoStackAlignment)
   Begin
   PropAlignItems := aValue;
   End, Self);
End;

function TNeoElasticButtonGroup.UseColorsList(const aValue: Boolean): TNeoElasticButtonGroup;
begin
if FUseColorsList <> aValue then
   begin
   FUseColorsList := aValue;
   ApplyTheme;
   end;
Result := Self;
end;

procedure TNeoElasticButtonGroup.ChildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
if Button = TMouseButton.mbLeft then
   begin
   if Length(FChildOriginalWidths) = 0 then
      RefreshCorners;
   if Sender is TNeoButtonBase then
      begin
      FInteractedChild := TNeoButtonBase(Sender);
      FLastInteractedChild := FInteractedChild;
      end;
   AnimateExpansion(1.0);
   end;
end;

procedure TNeoElasticButtonGroup.ChildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
if Button = TMouseButton.mbLeft then
   AnimateExpansion(0.0);
end;

procedure TNeoElasticButtonGroup.ChildMouseLeave(Sender: TObject);
begin
if (FInteractedChild <> nil) and (Sender = FInteractedChild) then
   AnimateExpansion(0.0);
end;

procedure TNeoElasticButtonGroup.AnimateExpansion(const aTarget: Single);
var
   LAnim : TNeoAnimation;
begin
if FAnimID <> 0 then
   begin
   TNeoAnimator.CancelAnimation(FAnimID);
   FAnimID := 0;
   end;

// Transição súbita para Zero
if (aTarget = 0) and (Abs(FAnimStep) < 0.001) then
   begin
   FAnimStep := 0;
   FInteractedChild := nil;
   ApplyElasticWidths;
   Exit;
   end;

LAnim := TNeoAnimator.Setup
   .StartFrom(FAnimStep)
   .FinishAt(aTarget)
   .AniType.EaseOut;
if aTarget > 0.5 then
   LAnim.Duration(0.16).Interpolation.Cubic
else
   LAnim.Duration(0.24).Interpolation.Back;

FAnimID := LAnim
   .AnimateFloat(
      procedure(aId: Integer; aValue: Single)
      begin
      FAnimStep := aValue;
      ApplyElasticWidths;
      end)
   .OnFinish(
      procedure
      begin
      FAnimID := 0;
      FAnimStep := aTarget;
      if aTarget = 0.0 then
         FInteractedChild := nil;
      ApplyElasticWidths;
      end)
   .Start;
end;

procedure TNeoElasticButtonGroup.ApplyElasticWidths;
var
   Li: Integer;
   LBtnIdx: Integer;
   LChild: TNeoIconTextButton;
   LCount: Integer;
   LChildIndex: Integer;
   LGrowth: Single;
   LTotalSiblingsSize: Single;
   LTotalOriginalSize: Single;
   LAccumSize: Single;
   LCurPos: Single;
   LNewSize: Single;
   LIsVertical: Boolean;

   procedure SyncChildGeometry(aBtn : TNeoIconTextButton; const aPos, aSize : Single);
   begin
   if LIsVertical then
      begin
      aBtn.PropY      := aPos;
      aBtn.PropHeight := aSize;
      end
   else
      begin
      aBtn.PropX     := aPos;
      aBtn.PropWidth := aSize;
      end;
   { Garante reconstrução imediata de FBuffer/FPathData/Asset e posição absoluta
     mesmo quando o delta por frame é menor que a tolerância de 1px do SetBounds }
   TNeoClickableWidgetAccess(aBtn).Resize;
   TNeoClickableWidgetAccess(aBtn).MarkDirty;
   TNeoClickableWidgetAccess(aBtn).DoAbsoluteChanged;
   end;
begin
if not Assigned(FStack) then Exit;

LCount := Length(FChildOriginalWidths);
if LCount <= 1 then Exit;

LIsVertical := FStack.PropOrientation = TNeoStackOrientation.Vertical;
FStack.Spacing(FSpacing);

// SEÇÃO DE REPOUSO
if (FAnimID = 0) and (Abs(FAnimStep) < 0.001) then
   begin
   LCurPos := 0;
   LBtnIdx := 0;
   for Li := 0 to FStack.GetChildren.Count - 1 do
      begin
      if FStack.GetChildren[Li] is TNeoIconTextButton then
         begin
         LChild := TNeoIconTextButton(FStack.GetChildren[Li]);
         if LBtnIdx < LCount then
            begin
            SyncChildGeometry(LChild, LCurPos, FChildOriginalWidths[LBtnIdx]);
            LCurPos := LCurPos + FChildOriginalWidths[LBtnIdx] + FSpacing;
            end;
         Inc(LBtnIdx);
         end;
      end;
   Invalidate(Self);
   Exit;
   end;

LChildIndex := -1;
if Assigned(FInteractedChild) then
   begin
   LBtnIdx := 0;
   for Li := 0 to FStack.GetChildren.Count - 1 do
      begin
      if FStack.GetChildren[Li] is TNeoIconTextButton then
         begin
         if FStack.GetChildren[Li] = FInteractedChild then
            begin
            LChildIndex := LBtnIdx;
            Break;
            end;
         Inc(LBtnIdx);
         end;
      end;
   end
else if Assigned(FLastInteractedChild) and (Abs(FAnimStep) >= 0.001) then
   begin
   LBtnIdx := 0;
   for Li := 0 to FStack.GetChildren.Count - 1 do
      begin
      if FStack.GetChildren[Li] is TNeoIconTextButton then
         begin
         if FStack.GetChildren[Li] = FLastInteractedChild then
            begin
            LChildIndex := LBtnIdx;
            Break;
            end;
         Inc(LBtnIdx);
         end;
      end;
   end;

if (LChildIndex <> -1) and (LChildIndex < LCount) then
   begin
   LGrowth := FChildOriginalWidths[LChildIndex] * FExpandedRatio * FAnimStep;
   LTotalSiblingsSize := 0;
   LTotalOriginalSize := 0;

   for Li := 0 to LCount - 1 do
      begin
      LTotalOriginalSize := LTotalOriginalSize + FChildOriginalWidths[Li];
      if (Li <> LChildIndex) then
         LTotalSiblingsSize := LTotalSiblingsSize + FChildOriginalWidths[Li];
      end;

   LAccumSize := 0;
   LCurPos    := 0;
   LBtnIdx    := 0;
   for Li := 0 to FStack.GetChildren.Count - 1 do
      begin
      if FStack.GetChildren[Li] is TNeoIconTextButton then
         begin
         LChild := TNeoIconTextButton(FStack.GetChildren[Li]);
         if LBtnIdx = LCount - 1 then
            LNewSize := Max(1.0, LTotalOriginalSize - LAccumSize)
         else if LBtnIdx = LChildIndex then
            LNewSize := Max(1.0, FChildOriginalWidths[LBtnIdx] + LGrowth)
         else if LTotalSiblingsSize > 0 then
            LNewSize := Max(1.0, FChildOriginalWidths[LBtnIdx] - (LGrowth * (FChildOriginalWidths[LBtnIdx] / LTotalSiblingsSize)))
         else
            LNewSize := Max(1.0, FChildOriginalWidths[LBtnIdx] - (LGrowth / (LCount - 1)));

         LAccumSize := LAccumSize + LNewSize;
         SyncChildGeometry(LChild, LCurPos, LNewSize);
         LCurPos := LCurPos + LNewSize + FSpacing;
         Inc(LBtnIdx);
         end;
      end;
   Invalidate(Self);
   end;
end;

procedure TNeoElasticButtonGroup.RefreshCorners;
var
   Li: Integer;
   LBtnIdx: Integer;
   LChild: TNeoIconTextButton;
   LCount: Integer;
   LFlexCount: Integer;
   LTotalFixedSize: Single;
   LTotalSpacing: Single;
   LScale: Single;
   LFlexSize: Single;
   LCurPos: Single;
   LIsVertical: Boolean;
   LParentSize: Single;
begin
if not Assigned(FStack) then Exit;

LIsVertical := FStack.PropOrientation = TNeoStackOrientation.Vertical;
if LIsVertical then LParentSize := Self.PropHeight
else                LParentSize := Self.PropWidth;

LCount := 0;
LFlexCount := 0;
LTotalFixedSize := 0;

LBtnIdx := 0;
for Li := 0 to FStack.GetChildren.Count - 1 do
   if FStack.GetChildren[Li] is TNeoIconTextButton then
      begin
      Inc(LCount);
      if FChildFlexSettings[LBtnIdx] then
         Inc(LFlexCount)
      else
         begin
         if LIsVertical then LTotalFixedSize := LTotalFixedSize + TNeoIconTextButton(FStack.GetChildren[Li]).PropHeight
         else                LTotalFixedSize := LTotalFixedSize + FChildDefinedWidths[LBtnIdx];
         end;
      Inc(LBtnIdx);
      end;

if LCount = 0 then Exit;

LTotalSpacing := FSpacing * (LCount - 1);
if LTotalSpacing < 0 then LTotalSpacing := 0;
SetLength(FChildOriginalWidths, LCount);

case FAlignItems of
   TNeoStackAlignment.Center:       FStack.Alignment.Center;
   TNeoStackAlignment.Trailing:     FStack.Alignment.Trailing;
   TNeoStackAlignment.SpaceBetween: FStack.Alignment.SpaceBetween;
else
   FStack.Alignment.Start;
end;

// Algoritimo Flex vs Fixo Redutor
if LTotalFixedSize + LTotalSpacing > LParentSize then
   begin
   if LTotalFixedSize > 0 then LScale := (LParentSize - LTotalSpacing) / LTotalFixedSize
   else                        LScale := 1.0;
   LFlexSize := 0;
   end
else
   begin
   LScale := 1.0;
   if LFlexCount > 0 then LFlexSize := (LParentSize - LTotalSpacing - LTotalFixedSize) / LFlexCount
   else                   LFlexSize := 0;
   end;

LCurPos := 0;
LBtnIdx := 0;
for Li := 0 to FStack.GetChildren.Count - 1 do
   begin
   if FStack.GetChildren[Li] is TNeoIconTextButton then
      begin
      LChild := TNeoIconTextButton(FStack.GetChildren[Li]);

      if FChildFlexSettings[LBtnIdx] then
         FChildOriginalWidths[LBtnIdx] := LFlexSize
      else
         begin
         if LIsVertical then FChildOriginalWidths[LBtnIdx] := LChild.PropHeight * LScale
         else                FChildOriginalWidths[LBtnIdx] := FChildDefinedWidths[LBtnIdx] * LScale;
         end;

      if FAnimStep = 0 then
         begin
         if LIsVertical then
            begin
            LChild.PropHeight := FChildOriginalWidths[LBtnIdx];
            LChild.PropWidth  := Self.PropWidth;
            LChild.PropY      := LCurPos;
            LChild.PropX      := 0;
            end
         else
            begin
            LChild.PropWidth  := FChildOriginalWidths[LBtnIdx];
            LChild.PropHeight := Self.PropHeight;
            LChild.PropX      := LCurPos;
            LChild.PropY      := 0;
            end;
         end;

      LCurPos := LCurPos + FChildOriginalWidths[LBtnIdx] + FSpacing;

      if LChild.TagFloat = 0 then
         begin
         if LCount = 1 then
            LChild.Background.Radius(FCornerRadius).Done
         else if LBtnIdx = 0 then
            begin
            if LIsVertical then LChild.Background.Radius(FCornerRadius, FCornerRadius, 0, 0).Done
            else                LChild.Background.Radius(FCornerRadius, 0, 0, FCornerRadius).Done;
            end
         else if LBtnIdx = LCount - 1 then
            begin
            if LIsVertical then LChild.Background.Radius(0, 0, FCornerRadius, FCornerRadius).Done
            else                LChild.Background.Radius(0, FCornerRadius, FCornerRadius, 0).Done;
            end
         else
            LChild.Background.Radius(0).Done;
         end;

      Inc(LBtnIdx);
      end;
   end;
FStack.Spacing(FSpacing);
if FAnimStep = 0 then
   FStack.ForceAlign;
end;

end.

