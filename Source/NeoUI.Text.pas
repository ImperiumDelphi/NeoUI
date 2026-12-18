unit NeoUI.Text;

interface

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Skia,
   System.Math,
   FMX.Types,
   FMX.Graphics,
   NeoUI.Interfaces,
   NeoUI.WidgetBase,
   NeoUI.Objects,
   NeoUI.CoreShape,
   NeoUI.CorePath,
   NeoUI.CoreText,
   NeoUI.CoreIcon,
   NeoUI.Theme,
   NeoUI.CoreControl;

type
   TNeoTextWidget = Class;

   { TNeoIconRoleBuilder<T> - DSL fluente para definir o papel do ícone }
   TNeoIconRoleBuilder<T> = Class
   Private
      FOwner : T;
      FApply : TProc<TNeoRole>;
   Public
      Constructor Create(aOwner : T; aApply : TProc<TNeoRole>);
      Function Main      : T;
      Function Primary   : T;
      Function Secondary : T;
      Function Accent    : T;
      Function Done      : T;
   End;

   { TNeoTextBackgroundBuilder<T> - DSL fluente para o fundo de componentes de texto }
   TNeoTextBackgroundBuilder<T : TNeoTextWidget> = Class
   Private
      FOwner : T;
      Function Pick(Const aStyle : TNeoTextBgStyle) : T;
   Public
      Constructor Create(aOwner : T);
      Function Transparent : T;
      Function Filled      : T;
      Function Outlined    : T;
      Function Accent      : T;
      Function Done : T;
   End;

   TNeoText = Class;
   TNeoTitleText = Class;
   TNeoIconTitleText = Class;
   TNeoIconText = Class;
   TNeoBadge = Class;

   INeoDSLTextWidget = interface
      ['{C0E10011-5A10-4E21-9B01-000000000011}']
      Function BackgroundText : TNeoTextBackgroundBuilder<TNeoTextWidget>;
   End;

   INeoDSLTextControl = interface
      ['{C0E10012-5A10-4E21-9B01-000000000012}']
      Function Caption(Const aValue : String) : TNeoText; Overload;
      Function Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoText; Overload;
      Function Caption(Const aItems : Array Of TNeoLangText) : TNeoText; Overload;
      Function TextLeftMargins(Const aValue : Single) : TNeoText;
      Function TextRightMargins(Const aValue : Single) : TNeoText;
      Function AutoFontSize(Const aEnabled : Boolean = True) : TNeoText; Overload;
      Function AutoFontSize(Const aMinSize, aMaxSize : Single) : TNeoText; Overload;
   End;

   INeoDSLTitleText = interface
      ['{C0E10013-5A10-4E21-9B01-000000000013}']
      Function Title : TNeoTextDefBuilder<TNeoTitleText>;
      Function Subtitle : TNeoTextDefBuilder<TNeoTitleText>;
      Function TitleCaption(Const aValue : String) : TNeoTitleText; Overload;
      Function TitleCaption(Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText; Overload;
      Function TitleCaption(Const aItems : Array Of TNeoLangText) : TNeoTitleText; Overload;
      Function SubtitleCaption(Const aValue : String) : TNeoTitleText; Overload;
      Function SubtitleCaption(Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText; Overload;
      Function SubtitleCaption(Const aItems : Array Of TNeoLangText) : TNeoTitleText; Overload;
      Function Description(Const aValue : String) : TNeoTitleText; Overload;
      Function Description(Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText; Overload;
      Function Description(Const aItems : Array Of TNeoLangText) : TNeoTitleText; Overload;
      Function Description : TNeoTextDefBuilder<TNeoTitleText>; Overload;
      Function MessageText(Const aValue : String) : TNeoTitleText; Overload;
      Function MessageText(Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText; Overload;
      Function MessageText(Const aItems : Array Of TNeoLangText) : TNeoTitleText; Overload;
      Function MessageText : TNeoTextDefBuilder<TNeoTitleText>; Overload;
   End;

   INeoDSLIconTitleText = interface
      ['{C0E10060-5A10-4E21-9B01-000000000060}']
      Function Icon : TNeoIconDefBuilder<TNeoIconTitleText>;
      Function Title : TNeoTextDefBuilder<TNeoIconTitleText>;
      Function Subtitle : TNeoTextDefBuilder<TNeoIconTitleText>;
      Function TitleCaption(Const aValue : String) : TNeoIconTitleText; Overload;
      Function TitleCaption(Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText; Overload;
      Function TitleCaption(Const aItems : Array Of TNeoLangText) : TNeoIconTitleText; Overload;
      Function SubtitleCaption(Const aValue : String) : TNeoIconTitleText; Overload;
      Function SubtitleCaption(Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText; Overload;
      Function SubtitleCaption(Const aItems : Array Of TNeoLangText) : TNeoIconTitleText; Overload;
      Function Description(Const aValue : String) : TNeoIconTitleText; Overload;
      Function Description(Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText; Overload;
      Function Description(Const aItems : Array Of TNeoLangText) : TNeoIconTitleText; Overload;
      Function Description : TNeoTextDefBuilder<TNeoIconTitleText>; Overload;
      Function MessageText(Const aValue : String) : TNeoIconTitleText; Overload;
      Function MessageText(Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText; Overload;
      Function MessageText(Const aItems : Array Of TNeoLangText) : TNeoIconTitleText; Overload;
      Function MessageText : TNeoTextDefBuilder<TNeoIconTitleText>; Overload;
   End;

   INeoDSLIconText = interface
      ['{C0E10014-5A10-4E21-9B01-000000000014}']
      Function Spacing(Const aValue : Single) : TNeoIconText;
      Function IconName(Const aValue : String) : TNeoIconText;
      Function Caption(Const aValue : String) : TNeoIconText; Overload;
      Function Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoIconText; Overload;
      Function Caption(Const aItems : Array Of TNeoLangText) : TNeoIconText; Overload;
      Function IconRole : TNeoIconRoleBuilder<TNeoIconText>;
   End;

   INeoDSLBadge = interface
      ['{C0E10015-5A10-4E21-9B01-000000000015}']
      Function Size(Const aValue : Single) : TNeoBadge; Overload;
      Function HorizontalAlign : TNeoBadgeAlignPicker<TNeoBadge>;
      Function VerticalAlign : TNeoBadgeAlignPicker<TNeoBadge>;
      Function MidOnBorder(Const aValue : Boolean = True) : TNeoBadge;
      Function Caption(Const aValue : String) : TNeoBadge; Overload;
      Function Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoBadge; Overload;
      Function Caption(Const aItems : Array Of TNeoLangText) : TNeoBadge; Overload;
   End;

   { Base Comum Transparente para Widgets de Texto }
   TNeoTextWidget = Class(TNeoClickableWidget, INeoDSLTextWidget)
   Private
      FTextBgStyle : TNeoTextBgStyle;
      Procedure SetTextBgStyle(Const aValue : TNeoTextBgStyle);
   Protected
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
      Function  ResolveRenderBgColor : TAlphaColor; Override;
   Public
      Constructor Create; Override;
      Function BackgroundText : TNeoTextBackgroundBuilder<TNeoTextWidget>; Overload;
      Property PropTextBgStyle : TNeoTextBgStyle Read FTextBgStyle Write SetTextBgStyle Default TNeoTextBgStyle.Transparent;
   End;

   { TNeoText: Um texto simples empacotado como Widget para herdar Bg, Radius, etc }
   TNeoText = Class(TNeoTextWidget, INeoDSLTextControl)
   Private
      FTextDef          : TNeoTextDefinitions;
      FTextLeftMargin   : Single;
      FTextRightMargin  : Single;
      FAutoFontSize     : Boolean;
      FMinFontSize      : Single;
      FMaxFontSize      : Single;
      FApplyingAutoFont : Boolean;
      Procedure TextDefChanged(Sender : TObject);
      Function  ContentBoundsWidth  : Single;
      Function  ContentBoundsHeight : Single;
      Function  TextFitsAtSize(Const aSize, aAvailW, aAvailH : Single) : Boolean;
      Procedure ApplyAutoFontSize;
   Protected
      FParagraph : ISkParagraph;
      Procedure PaintForeground(const aCanvas : ISkCanvas); Override;
      Procedure Resize; Override;
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create;  Override;
      Destructor  Destroy; Override;
      Procedure   DoAlign; Override;
      Function    Theme                           : TNeoThemeDefBuilder<TNeoText>; Overload;
      Function    Theme(Const aName : String)     : TNeoText; Overload;
      Function    Text                            : TNeoTextDefBuilder<TNeoText>;
      Function    Caption (Const aValue : String) : TNeoText; Overload;
      Function    Caption (Const aLang : TNeoLang; Const aValue : String) : TNeoText; Overload;
      Function    Caption (Const aItems : Array Of TNeoLangText) : TNeoText; Overload;
      Function    GetCaption                      : String;
      Function    TextLeftMargins (Const aValue : Single) : TNeoText;
      Function    TextRightMargins(Const aValue : Single) : TNeoText;
      Function    AutoFontSize(Const aEnabled : Boolean = True) : TNeoText; Overload;
      Function    AutoFontSize(Const aMinSize, aMaxSize : Single) : TNeoText; Overload;
      Function    BackgroundText                  : TNeoTextBackgroundBuilder<TNeoText>; Overload;
      Function    Role                            : TNeoRoleBuilder<TNeoText>;
      Property    PropTextSettings                : TNeoTextDefinitions Read FTextDef;
    End;

   { TNeoTitleText: Título e Subtítulo verticalmente }
   TNeoTitleText = Class(TNeoTextWidget, INeoDSLTitleText)
   Private
      FTitleDef    : TNeoTextDefinitions;
      FSubtitleDef : TNeoTextDefinitions;
      FTitlePara   : ISkParagraph;
      FSubPara     : ISkParagraph;
      Procedure TextDefChanged(Sender : TObject);
   Protected
      Procedure PaintForeground(const aCanvas : ISkCanvas); Override;
      Procedure Resize; Override;
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create          ; Override;
      Destructor  Destroy         ; Override;
      Procedure   DoAlign; Override;
      Function    Theme           : TNeoThemeDefBuilder<TNeoTitleText>; Overload;
      Function    Theme(Const aName : String) : TNeoTitleText; Overload;
      Function    Title           : TNeoTextDefBuilder<TNeoTitleText>;
      Function    Subtitle        : TNeoTextDefBuilder<TNeoTitleText>;
      Function    TitleCaption    (Const aValue : String) : TNeoTitleText; Overload;
      Function    TitleCaption    (Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText; Overload;
      Function    TitleCaption    (Const aItems : Array Of TNeoLangText) : TNeoTitleText; Overload;
      Function    SubtitleCaption (Const aValue : String) : TNeoTitleText; Overload;
      Function    SubtitleCaption (Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText; Overload;
      Function    SubtitleCaption (Const aItems : Array Of TNeoLangText) : TNeoTitleText; Overload;
      Function    Description     (Const aValue : String) : TNeoTitleText; Overload;
      Function    Description     (Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText; Overload;
      Function    Description     (Const aItems : Array Of TNeoLangText) : TNeoTitleText; Overload;
      Function    Description     : TNeoTextDefBuilder<TNeoTitleText>; Overload;
      Function    MessageText     (Const aValue : String) : TNeoTitleText; Overload;
      Function    MessageText     (Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText; Overload;
      Function    MessageText     (Const aItems : Array Of TNeoLangText) : TNeoTitleText; Overload;
      Function    MessageText     : TNeoTextDefBuilder<TNeoTitleText>; Overload;
      Function    GetTitle        : String;
      Function    GetSubtitle     : String;
      Function    BackgroundText  : TNeoTextBackgroundBuilder<TNeoTitleText>; Overload;
      Function    Role            : TNeoRoleBuilder<TNeoTitleText>;
   End;

   { TNeoIconTitleText: ícone à esquerda, título e subtítulo }
   TNeoIconTitleText = Class(TNeoTextWidget, INeoDSLIconTitleText)
   Private
      FIconDef     : TNeoIconDefinitions;
      FPath        : ISkPath;
      FTitleDef    : TNeoTextDefinitions;
      FSubtitleDef : TNeoTextDefinitions;
      FTitlePara   : ISkParagraph;
      FSubPara     : ISkParagraph;
      FSpacing     : Single;
      Procedure IconChanged(Sender : TObject);
      Procedure TextDefChanged(Sender : TObject);
   Protected
      Procedure PaintForeground(const aCanvas : ISkCanvas); Override;
      Procedure Resize; Override;
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure   DoAlign; Override;
      Function    Theme           : TNeoThemeDefBuilder<TNeoIconTitleText>; Overload;
      Function    Theme(Const aName : String) : TNeoIconTitleText; Overload;
      Function    Icon            : TNeoIconDefBuilder<TNeoIconTitleText>;
      Function    Title           : TNeoTextDefBuilder<TNeoIconTitleText>;
      Function    Subtitle        : TNeoTextDefBuilder<TNeoIconTitleText>;
      Function    TitleCaption    (Const aValue : String) : TNeoIconTitleText; Overload;
      Function    TitleCaption    (Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText; Overload;
      Function    TitleCaption    (Const aItems : Array Of TNeoLangText) : TNeoIconTitleText; Overload;
      Function    SubtitleCaption (Const aValue : String) : TNeoIconTitleText; Overload;
      Function    SubtitleCaption (Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText; Overload;
      Function    SubtitleCaption (Const aItems : Array Of TNeoLangText) : TNeoIconTitleText; Overload;
      Function    Description     (Const aValue : String) : TNeoIconTitleText; Overload;
      Function    Description     (Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText; Overload;
      Function    Description     (Const aItems : Array Of TNeoLangText) : TNeoIconTitleText; Overload;
      Function    Description     : TNeoTextDefBuilder<TNeoIconTitleText>; Overload;
      Function    MessageText     (Const aValue : String) : TNeoIconTitleText; Overload;
      Function    MessageText     (Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText; Overload;
      Function    MessageText     (Const aItems : Array Of TNeoLangText) : TNeoIconTitleText; Overload;
      Function    MessageText     : TNeoTextDefBuilder<TNeoIconTitleText>; Overload;
      Function    BackgroundText  : TNeoTextBackgroundBuilder<TNeoIconTitleText>; Overload;
      Function    Role            : TNeoRoleBuilder<TNeoIconTitleText>;
   End;

   { TNeoIconText: Ícone à esquerda e texto à direita }
   TNeoIconText = Class(TNeoTextWidget, INeoDSLIcon, INeoDSLIconText)
   Private
      FIconDef           : TNeoIconDefinitions;
      FPath              : ISkPath;
      FTextDef           : TNeoTextDefinitions;
      FTextPara          : ISkParagraph;
      FSpacing           : Single;
      FIconRole          : TNeoRole;
      FHasCustomIconRole : Boolean;
      Procedure SetIconRole(Const aRole : TNeoRole);
      Procedure IconChanged(Sender : TObject);
      Procedure TextDefChanged(Sender : TObject);
   Protected
      Procedure PaintForeground(const aCanvas : ISkCanvas); Override;
      Procedure Resize; Override;
      Procedure ApplyDefaultColors; Override;
      Procedure ApplyThemeColors; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure DoAlign; Override;
      Function Spacing(Const aValue : Single) : TNeoIconText;
      Function Theme : TNeoThemeDefBuilder<TNeoIconText>; Overload;
      Function Theme(Const aName : String) : TNeoIconText; Overload;
      Function Icon : TNeoIconDefBuilder<TNeoIconText>;
      Function Text : TNeoTextDefBuilder<TNeoIconText>;
      Function DSLIcon : TNeoIconDefinitions;
      Function IconName(Const aValue : String) : TNeoIconText;
      Function Caption(Const aValue : String) : TNeoIconText; Overload;
      Function Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoIconText; Overload;
      Function Caption(Const aItems : Array Of TNeoLangText) : TNeoIconText; Overload;
      Function BackgroundText : TNeoTextBackgroundBuilder<TNeoIconText>; Overload;
      Function Role           : TNeoRoleBuilder<TNeoIconText>;
      Function IconRole       : TNeoIconRoleBuilder<TNeoIconText>;
   End;

   { TNeoBadge: Status Pill flutuante com alinhamento customizado }

   TNeoBadge = Class(TNeoText, INeoDSLBadge)
   Private
      FHAlign         : TNeoBadgeAlignment;
      FVAlign         : TNeoBadgeAlignment;
      FMidOnBorder    : Boolean;
      FResizing       : Boolean;
      FIsButtonBadge  : Boolean;
      FLockSize       : Boolean;
   Protected
      Procedure BuildPath; Override;
      Procedure PaintForeground(const aCanvas : ISkCanvas); Override;
      Procedure Resize; Override;
      Procedure ApplyDefaultColors; Override;
      Function  ResolveRenderBgColor : TAlphaColor; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
      Procedure   ApplyThemeColors; Override;
      Procedure   LockSize;
      Function Size(Const aValue : Single) : TNeoBadge; Overload;
      Function Theme : TNeoThemeDefBuilder<TNeoBadge>; Overload;
      Function Theme(Const aName : String) : TNeoBadge; Overload;
      Procedure SetBadgeAlign(Const aH, aV : TNeoBadgeAlignment);
      Function HorizontalAlign : TNeoBadgeAlignPicker<TNeoBadge>;
      Function VerticalAlign   : TNeoBadgeAlignPicker<TNeoBadge>;
      Function MidOnBorder(Const aValue : Boolean = True) : TNeoBadge;
      Function Caption(Const aValue : String) : TNeoBadge; Overload;
      Function Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoBadge; Overload;
      Function Caption(Const aItems : Array Of TNeoLangText) : TNeoBadge; Overload;
      Function BackgroundText : TNeoTextBackgroundBuilder<TNeoBadge>; Overload;
      Function Role           : TNeoRoleBuilder<TNeoBadge>;
      Property PropIsButtonBadge : Boolean Read FIsButtonBadge Write FIsButtonBadge;
      Property PropLockSize      : Boolean Read FLockSize;
   End;

implementation

{ ============================================================================ }
{ TNeoIconRoleBuilder<T> }
{ ============================================================================ }

Constructor TNeoIconRoleBuilder<T>.Create(aOwner : T; aApply : TProc<TNeoRole>);
Begin
Inherited Create;
FOwner := aOwner;
FApply := aApply;
End;

Function TNeoIconRoleBuilder<T>.Main : T;
Begin
If Assigned(FApply) Then FApply(TNeoRole.nrMain);
Result := FOwner;
Free;
End;

Function TNeoIconRoleBuilder<T>.Primary : T;
Begin
If Assigned(FApply) Then FApply(TNeoRole.nrPrimary);
Result := FOwner;
Free;
End;

Function TNeoIconRoleBuilder<T>.Secondary : T;
Begin
If Assigned(FApply) Then FApply(TNeoRole.nrSecondary);
Result := FOwner;
Free;
End;

Function TNeoIconRoleBuilder<T>.Accent : T;
Begin
If Assigned(FApply) Then FApply(TNeoRole.nrAccent);
Result := FOwner;
Free;
End;

Function TNeoIconRoleBuilder<T>.Done : T;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoTextBackgroundBuilder<T> }
{ ============================================================================ }

Constructor TNeoTextBackgroundBuilder<T>.Create(aOwner : T);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoTextBackgroundBuilder<T>.Pick(Const aStyle : TNeoTextBgStyle) : T;
Begin
FOwner.PropTextBgStyle := aStyle;
Result := FOwner;
Free;
End;

Function TNeoTextBackgroundBuilder<T>.Transparent : T;
Begin
Result := Pick(TNeoTextBgStyle.Transparent);
End;

Function TNeoTextBackgroundBuilder<T>.Filled : T;
Begin
Result := Pick(TNeoTextBgStyle.Filled);
End;

Function TNeoTextBackgroundBuilder<T>.Outlined : T;
Begin
Result := Pick(TNeoTextBgStyle.Outlined);
End;

Function TNeoTextBackgroundBuilder<T>.Accent : T;
Begin
Result := Pick(TNeoTextBgStyle.Accent);
End;

Function TNeoTextBackgroundBuilder<T>.Done : T;
Begin
Result := FOwner;
Free;
End;

{ ============================================================================ }
{ TNeoTextWidget }
{ ============================================================================ }

Constructor TNeoTextWidget.Create;
Begin
Inherited Create;
FUseThemeBackground := False;
FUseThemeBorder     := False;
FUseThemeShadows    := False;
FTextBgStyle        := TNeoTextBgStyle.Transparent;
FBgColor            := TAlphaColors.Null;
FBdStyle            := TBrushKind.None;
FBdWidth            := 0;
End;

Procedure TNeoTextWidget.SetTextBgStyle(Const aValue : TNeoTextBgStyle);
Begin
If FTextBgStyle <> aValue Then
   Begin
   FTextBgStyle := aValue;
   FLockFill        := False;
   FLockBorderColor := False;
   FLockBorderWidth := False;
   FLockRadius      := False;
   ApplyThemeColors;
   Invalidate(Self);
   End;
End;

Function TNeoTextWidget.BackgroundText : TNeoTextBackgroundBuilder<TNeoTextWidget>;
Begin
Result := TNeoTextBackgroundBuilder<TNeoTextWidget>.Create(Self);
End;

Procedure TNeoTextWidget.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
End;

Procedure TNeoTextWidget.ApplyThemeColors;
Var
   LTypo  : TNeoTypographyCatalog;
   LPanel : TNeoPanelSpec;
Begin
Inherited ApplyThemeColors;
LTypo := NeoTheme.ActiveRole(FRole).Typography;
Case FTextBgStyle Of
   TNeoTextBgStyle.Transparent: LPanel := LTypo.BgTransparent;
   TNeoTextBgStyle.Filled:      LPanel := LTypo.BgFilled;
   TNeoTextBgStyle.Outlined:    LPanel := LTypo.BgOutlined;
   TNeoTextBgStyle.Accent:      LPanel := LTypo.BgAccent;
   End;

If Not FLockFill Then
   FBgColor := LPanel.Color;

If Not FLockBorderColor Then
   FBdColor := LPanel.BorderColor;

If Not FLockBorderWidth Then
   Begin
   FBdWidth := LPanel.Thickness;
   If LPanel.Thickness > 0 Then FBdStyle := TBrushKind.Solid Else FBdStyle := TBrushKind.None;
   End;

If Not FLockRadius Then
   Begin
   FBgRadiusTL := LPanel.Radius;
   FBgRadiusTR := LPanel.Radius;
   FBgRadiusBL := LPanel.Radius;
   FBgRadiusBR := LPanel.Radius;
   End;
End;

Function TNeoTextWidget.ResolveRenderBgColor : TAlphaColor;
Var
   LTypo : TNeoTypographyCatalog;
Begin
If FLockFill Then
   Exit(FBgColor);

If Not FUseTheme Then
   Exit(FBgColor);

LTypo := NeoTheme.ActiveRole(FRole).Typography;
Case FTextBgStyle Of
   TNeoTextBgStyle.Transparent: Result := LTypo.BgTransparent.Color;
   TNeoTextBgStyle.Filled:      Result := LTypo.BgFilled.Color;
   TNeoTextBgStyle.Outlined:    Result := LTypo.BgOutlined.Color;
   TNeoTextBgStyle.Accent:      Result := LTypo.BgAccent.Color;
Else
   Result := FBgColor;
   End;
End;

{ ============================================================================ }
{ TNeoText }
{ ============================================================================ }

Constructor TNeoText.Create;
Begin
   FTextDef               := TNeoTextDefinitions.Create(Nil);
   FTextDef.OnChanged     := TextDefChanged;
   FTextDef.PropHorzAlign := TTextAlign.Leading;
   FTextDef.PropVertAlign := TTextAlign.Center;
   FTextLeftMargin        := 0;
   FTextRightMargin       := 0;
   FAutoFontSize          := False;
   FMinFontSize           := 8;
   FMaxFontSize           := 0;
   FApplyingAutoFont      := False;
   Inherited Create;
   Width(100);
   Height(30);
   ApplyTheme;
End;

Destructor TNeoText.Destroy;
Begin
FTextDef.Free;
Inherited Destroy;
End;

Procedure TNeoText.TextDefChanged(Sender : TObject);
Begin
If FApplyingAutoFont Then
   Begin
   FParagraph := Nil;
   Exit;
   End;
FParagraph := Nil;
If FAutoFontSize Then
   ApplyAutoFontSize;
Invalidate(Self);
Realign;
End;

Function TNeoText.ContentBoundsWidth : Single;
Begin
Result := Max(1, PropWidth - PropPadding.Left - PropPadding.Right - FTextLeftMargin - FTextRightMargin);
End;

Function TNeoText.ContentBoundsHeight : Single;
Begin
Result := Max(1, PropHeight - PropPadding.Top - PropPadding.Bottom);
End;

Function TNeoText.TextFitsAtSize(Const aSize, aAvailW, aAvailH : Single) : Boolean;
Var
   LPara : ISkParagraph;
   LPrev : TNotifyEvent;
   LW, LH : Single;
   LWrap  : Boolean;
Begin
LPrev := FTextDef.OnChanged;
FTextDef.OnChanged := Nil;
Try
   FTextDef.PropFontSize := aSize;
Finally
   FTextDef.OnChanged := LPrev;
End;

LPara := Nil;
LWrap := FTextDef.PropWordWrap Or
         FTextDef.PropText.Contains(#10) Or
         FTextDef.PropText.Contains(#13);

If LWrap Then
   Begin
   { WordWrap / quebras manuais: layout na largura útil e cabe se altura (e linhas) couberem }
   LH := TNeoCoreText.MeasureCachedHeight(FTextDef, LPara, aAvailW);
   LW := TNeoCoreText.MeasureCachedWidth(FTextDef, LPara, aAvailW);
   Result := (LH <= aAvailH + 0.5) And (LW <= aAvailW + 0.5);
   End
Else
   Begin
   LW := TNeoCoreText.MeasureCachedWidth(FTextDef, LPara, 1000000.0);
   LH := TNeoCoreText.MeasureCachedHeight(FTextDef, LPara, 1000000.0);
   Result := (LW <= aAvailW + 0.5) And (LH <= aAvailH + 0.5);
   End;
End;

Procedure TNeoText.ApplyAutoFontSize;
Var
   LAvailW, LAvailH : Single;
   LLo, LHi, LMid, LBest : Single;
   LPrev : TNotifyEvent;
Begin
If Not FAutoFontSize Or FApplyingAutoFont Then Exit;
If FTextDef.PropText = '' Then Exit;
If PropWidth <= 1 Then Exit;

LAvailW := ContentBoundsWidth;
LAvailH := ContentBoundsHeight;

LHi := FMaxFontSize;
If LHi <= 0 Then
   LHi := FTextDef.PropFontSize;
If LHi <= 0 Then
   LHi := 12;
LLo := FMinFontSize;
If LLo <= 0 Then
   LLo := 8;
If LLo > LHi Then
   LLo := LHi;

FApplyingAutoFont := True;
Try
   LBest := LLo;
   While (LHi - LLo) > 0.35 Do
      Begin
      LMid := (LLo + LHi) * 0.5;
      If TextFitsAtSize(LMid, LAvailW, LAvailH) Then
         Begin
         LBest := LMid;
         LLo   := LMid;
         End
      Else
         LHi := LMid;
      End;

   If TextFitsAtSize(LHi, LAvailW, LAvailH) Then
      LBest := LHi;

   LPrev := FTextDef.OnChanged;
   FTextDef.OnChanged := Nil;
   Try
      FTextDef.PropFontSize := LBest;
   Finally
      FTextDef.OnChanged := LPrev;
   End;
   FParagraph := Nil;
Finally
   FApplyingAutoFont := False;
End;
End;

Procedure TNeoText.Resize;
Var
   LContentH : Single;
   LNewH     : Single;
Begin
Inherited;
If FAutoFontSize Then
   ApplyAutoFontSize;
If PropAutoHeight And (PropWidth > 1) And Assigned(FTextDef) And (FTextDef.PropText <> '') Then
   Begin
   LContentH := TNeoCoreText.MeasureCachedHeight(FTextDef, FParagraph, ContentBoundsWidth);
   LNewH     := Ceil(LContentH + PropPadding.Top + PropPadding.Bottom);
   If Abs(PropHeight - LNewH) > 0.5 Then
      Begin
      PropHeight := LNewH;
      If Assigned(Parent) And (Parent Is TNeoCoreControl) Then
         TNeoCoreControl(Parent).Realign;
      End;
   End;
End;
 
Procedure TNeoText.DoAlign;
Var
   LContentW : Single;
   LContentH : Single;
Begin
   If Not FNeedAlign Then Exit;
   Inherited;
   If FAutoFontSize And Not PropAutoWidth Then
      ApplyAutoFontSize;
   If PropAutoWidth Then
      Begin
      LContentW := TNeoCoreText.MeasureCachedWidth(FTextDef, FParagraph);
      PropWidth := Ceil(LContentW + PropPadding.Left + PropPadding.Right + FTextLeftMargin + FTextRightMargin);
      End;
   If PropAutoHeight Then
      Begin
      LContentH  := TNeoCoreText.MeasureCachedHeight(FTextDef, FParagraph, Max(0, PropWidth - (PropPadding.Left + PropPadding.Right + FTextLeftMargin + FTextRightMargin)));
      PropHeight := Ceil(LContentH + PropPadding.Top + PropPadding.Bottom);
      End;
End;

Procedure TNeoText.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
End;

Procedure TNeoText.ApplyThemeColors;
Var
   LTypo : TNeoTypographyCatalog;
Begin
Inherited ApplyThemeColors;
LTypo := NeoTheme.ActiveRole(FRole).Typography;
If FAutoFontSize Then
   FTextDef.LockThemeSize;
FTextDef.ApplyThemeFont(LTypo.Body);
End;

Procedure TNeoText.PaintForeground(const aCanvas : ISkCanvas);
Var
   LRect : TRectF;
Begin
   Inherited;
   If FAutoFontSize Then
      ApplyAutoFontSize;
   If FTextDef.PropText <> '' Then
      Begin
      aCanvas.Save;
      Try
         aCanvas.ClipRect(RectF(0, 0, PropWidth, PropHeight), TSkClipOp.Intersect, True);
         LRect := RectF(FTextLeftMargin, 0, PropWidth - FTextRightMargin, PropHeight);
         TNeoCoreText.DrawCachedText(aCanvas, FTextDef, LRect, FParagraph, PropOpacity);
      Finally
         aCanvas.Restore;
      End;
      End;
End;

Function TNeoText.Theme : TNeoThemeDefBuilder<TNeoText>;
Begin
Result := TNeoThemeDefBuilder<TNeoText>.Create(Self);
End;

Function TNeoText.Theme(Const aName : String) : TNeoText;
Begin
Result := TNeoText(Inherited Theme(aName));
End;

Function TNeoText.BackgroundText : TNeoTextBackgroundBuilder<TNeoText>;
Begin
Result := TNeoTextBackgroundBuilder<TNeoText>.Create(Self);
End;

Function TNeoText.Role : TNeoRoleBuilder<TNeoText>;
Begin
Result := TNeoRoleBuilder<TNeoText>.Create(Self);
End;

Function TNeoText.Text : TNeoTextDefBuilder<TNeoText>;
Begin
Result := TNeoTextDefBuilder<TNeoText>.Create(Self, FTextDef);
End;

Function TNeoText.Caption(Const aValue : String) : TNeoText;
Begin
FTextDef.PropText := aValue;
If FAutoFontSize Then
   ApplyAutoFontSize;
Result := Self;
End;

Function TNeoText.Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoText;
Begin
FTextDef.SetTextLang(aLang, aValue);
If FAutoFontSize Then
   ApplyAutoFontSize;
Result := Self;
End;

Function TNeoText.Caption(Const aItems : Array Of TNeoLangText) : TNeoText;
Begin
FTextDef.SetTextLangs(aItems);
If FAutoFontSize Then
   ApplyAutoFontSize;
Result := Self;
End;

Function TNeoText.GetCaption : String;
Begin
Result := FTextDef.PropText;
End;

Function TNeoText.TextLeftMargins(Const aValue : Single) : TNeoText;
Begin
FTextLeftMargin := aValue;
FParagraph      := Nil;
If FAutoFontSize Then
   ApplyAutoFontSize;
Realign;
Invalidate(Self);
Result          := Self;
End;

Function TNeoText.TextRightMargins(Const aValue : Single) : TNeoText;
Begin
FTextRightMargin := aValue;
FParagraph       := Nil;
If FAutoFontSize Then
   ApplyAutoFontSize;
Realign;
Invalidate(Self);
Result           := Self;
End;

Function TNeoText.AutoFontSize(Const aEnabled : Boolean) : TNeoText;
Begin
FAutoFontSize := aEnabled;
If aEnabled Then
   Begin
   If FMaxFontSize <= 0 Then
      FMaxFontSize := FTextDef.PropFontSize;
   If FMaxFontSize <= 0 Then
      FMaxFontSize := 12;
   If FMinFontSize <= 0 Then
      FMinFontSize := 8;
   ApplyAutoFontSize;
   End;
Result := Self;
End;

Function TNeoText.AutoFontSize(Const aMinSize, aMaxSize : Single) : TNeoText;
Begin
FMinFontSize  := Max(1, aMinSize);
FMaxFontSize  := Max(FMinFontSize, aMaxSize);
FAutoFontSize := True;
FTextDef.OnChanged := Nil;
Try
   FTextDef.PropFontSize := FMaxFontSize;
Finally
   FTextDef.OnChanged := TextDefChanged;
End;
ApplyAutoFontSize;
Invalidate(Self);
Result := Self;
End;

{ ============================================================================ }
{ TNeoTitleText }
{ ============================================================================ }

Constructor TNeoTitleText.Create;
Begin
{ Antes do Inherited: o tema do ancestral chama ApplyThemeColors com estes campos ainda nil. }
FTitleDef := TNeoTextDefinitions.Create(Nil);
FTitleDef.OnChanged := TextDefChanged;
FTitleDef.PropFontWeight := TSkFontWeight.Bold;
FTitleDef.PropFontSize   := 16;
FTitleDef.PropHorzAlign  := TTextAlign.Leading;
FTitleDef.PropVertAlign  := TTextAlign.Trailing;

FSubtitleDef := TNeoTextDefinitions.Create(Nil);
FSubtitleDef.OnChanged := TextDefChanged;
FSubtitleDef.PropFontWeight := TSkFontWeight.Normal;
FSubtitleDef.PropFontSize   := 13;
FSubtitleDef.PropFontColor  := $FF888888;
FSubtitleDef.PropHorzAlign  := TTextAlign.Leading;
FSubtitleDef.PropVertAlign  := TTextAlign.Leading;
Inherited Create;
ApplyTheme;
End;

Destructor TNeoTitleText.Destroy;
Begin
FTitleDef.Free;
FSubtitleDef.Free;
Inherited Destroy;
End;

Procedure TNeoTitleText.TextDefChanged(Sender : TObject);
Begin
FTitlePara := Nil;
FSubPara   := Nil;
Invalidate(Self);
Realign;
End;

Procedure TNeoTitleText.Resize;
Begin
Inherited;
// Cache preservado durante Resize
End;
 
Procedure TNeoTitleText.DoAlign;
Var
   LTitleW, LSubW, LContentW : Single;
   LTitleH, LSubH, LContentH : Single;
   LAutoW, LAutoH : Boolean;
   LWidth : Single;
Begin
If Not FNeedAlign Then Exit;
{ O AutoHeight do ancestral soma filhos e apagaria a altura do texto. }
LAutoW := PropAutoWidth;
LAutoH := PropAutoHeight;
PropAutoWidth := False;
PropAutoHeight := False;
Try
   Inherited;
Finally
   PropAutoWidth := LAutoW;
   PropAutoHeight := LAutoH;
   End;

If LAutoW Then
   Begin
   LTitleW   := TNeoCoreText.MeasureCachedWidth(FTitleDef, FTitlePara);
   LSubW     := TNeoCoreText.MeasureCachedWidth(FSubtitleDef, FSubPara);
   LContentW := Max(LTitleW, LSubW);
   PropWidth := LContentW + PropPadding.Left + PropPadding.Right;
   End;

If LAutoH Then
   Begin
   LWidth := Max(0, PropWidth - (PropPadding.Left + PropPadding.Right));
   LTitleH := 0;
   LSubH := 0;
   If FTitleDef.PropText <> '' Then
      LTitleH := TNeoCoreText.MeasureCachedHeight(FTitleDef, FTitlePara, LWidth);
   If FSubtitleDef.PropText <> '' Then
      LSubH := TNeoCoreText.MeasureCachedHeight(FSubtitleDef, FSubPara, LWidth);
   LContentH := LTitleH + LSubH;
   PropHeight := LContentH + PropPadding.Top + PropPadding.Bottom;
   End;
End;

Procedure TNeoTitleText.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
End;

Procedure TNeoTitleText.ApplyThemeColors;
Var
   LTypo : TNeoTypographyCatalog;
Begin
Inherited ApplyThemeColors;
LTypo := NeoTheme.ActiveRole(FRole).Typography;
FTitleDef.ApplyThemeFont(LTypo.Title);
FSubtitleDef.ApplyThemeFont(LTypo.Subtitle);
End;

Procedure TNeoTitleText.PaintForeground(const aCanvas : ISkCanvas);
Var
   LTitleRect, LSubRect : TRectF;
   LWidth, LTitleH, LSubH, LTop : Single;
Begin
Inherited;
If PropAutoHeight Then
   Begin
   LWidth := Max(0, PropWidth - PropPadding.Left - PropPadding.Right);
   LTop := PropPadding.Top;
   LTitleH := 0;
   LSubH := 0;
   If FTitleDef.PropText <> '' Then
      LTitleH := TNeoCoreText.MeasureCachedHeight(FTitleDef, FTitlePara, LWidth);
   If FSubtitleDef.PropText <> '' Then
      LSubH := TNeoCoreText.MeasureCachedHeight(FSubtitleDef, FSubPara, LWidth);
   LTitleRect := RectF(PropPadding.Left, LTop, PropPadding.Left + LWidth, LTop + LTitleH);
   LSubRect := RectF(PropPadding.Left, LTop + LTitleH, PropPadding.Left + LWidth, LTop + LTitleH + LSubH);
   End
Else
   Begin
   LTitleRect := RectF(0, 0, PropWidth, PropHeight / 2);
   LSubRect   := RectF(0, PropHeight / 2, PropWidth, PropHeight);
   End;

If FTitleDef.PropText <> '' Then
   TNeoCoreText.DrawCachedText(aCanvas, FTitleDef, LTitleRect, FTitlePara, PropOpacity);

If FSubtitleDef.PropText <> '' Then
   TNeoCoreText.DrawCachedText(aCanvas, FSubtitleDef, LSubRect, FSubPara, PropOpacity);
End;

Function TNeoTitleText.Theme : TNeoThemeDefBuilder<TNeoTitleText>;
Begin
Result := TNeoThemeDefBuilder<TNeoTitleText>.Create(Self);
End;

Function TNeoTitleText.Theme(Const aName : String) : TNeoTitleText;
Begin
Result := TNeoTitleText(Inherited Theme(aName));
End;

Function TNeoTitleText.BackgroundText : TNeoTextBackgroundBuilder<TNeoTitleText>;
Begin
Result := TNeoTextBackgroundBuilder<TNeoTitleText>.Create(Self);
End;

Function TNeoTitleText.Role : TNeoRoleBuilder<TNeoTitleText>;
Begin
Result := TNeoRoleBuilder<TNeoTitleText>.Create(Self);
End;

Function TNeoTitleText.Title : TNeoTextDefBuilder<TNeoTitleText>;
Begin
Result := TNeoTextDefBuilder<TNeoTitleText>.Create(Self, FTitleDef);
End;

Function TNeoTitleText.Subtitle : TNeoTextDefBuilder<TNeoTitleText>;
Begin
Result := TNeoTextDefBuilder<TNeoTitleText>.Create(Self, FSubtitleDef);
End;

Function TNeoTitleText.TitleCaption(Const aValue : String) : TNeoTitleText;
Begin
FTitleDef.PropText := aValue;
Result := Self;
End;

Function TNeoTitleText.TitleCaption(Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText;
Begin
FTitleDef.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoTitleText.TitleCaption(Const aItems : Array Of TNeoLangText) : TNeoTitleText;
Begin
FTitleDef.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoTitleText.SubtitleCaption(Const aValue : String) : TNeoTitleText;
Begin
FSubtitleDef.PropText := aValue;
Result := Self;
End;

Function TNeoTitleText.SubtitleCaption(Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText;
Begin
FSubtitleDef.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoTitleText.SubtitleCaption(Const aItems : Array Of TNeoLangText) : TNeoTitleText;
Begin
FSubtitleDef.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoTitleText.Description(Const aValue : String) : TNeoTitleText;
Begin
Result := SubtitleCaption(aValue);
End;

Function TNeoTitleText.Description(Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText;
Begin
Result := SubtitleCaption(aLang, aValue);
End;

Function TNeoTitleText.Description(Const aItems : Array Of TNeoLangText) : TNeoTitleText;
Begin
Result := SubtitleCaption(aItems);
End;

Function TNeoTitleText.Description : TNeoTextDefBuilder<TNeoTitleText>;
Begin
Result := Subtitle;
End;

Function TNeoTitleText.MessageText(Const aValue : String) : TNeoTitleText;
Begin
Result := SubtitleCaption(aValue);
End;

Function TNeoTitleText.MessageText(Const aLang : TNeoLang; Const aValue : String) : TNeoTitleText;
Begin
Result := SubtitleCaption(aLang, aValue);
End;

Function TNeoTitleText.MessageText(Const aItems : Array Of TNeoLangText) : TNeoTitleText;
Begin
Result := SubtitleCaption(aItems);
End;

Function TNeoTitleText.MessageText : TNeoTextDefBuilder<TNeoTitleText>;
Begin
Result := Subtitle;
End;

Function TNeoTitleText.GetSubtitle : String;
Begin
Result := FSubtitleDef.PropText;
End;

Function TNeoTitleText.GetTitle : String;
Begin
Result := FTitleDef.PropText;
End;

{ ============================================================================ }
{ TNeoIconTitleText }
{ ============================================================================ }

Constructor TNeoIconTitleText.Create;
Begin
FSpacing := 8;
FIconDef := TNeoIconDefinitions.Create(Nil);
FIconDef.OnChanged := IconChanged;

FTitleDef := TNeoTextDefinitions.Create(Nil);
FTitleDef.OnChanged := TextDefChanged;
FTitleDef.PropFontWeight := TSkFontWeight.Bold;
FTitleDef.PropFontSize   := 16;
FTitleDef.PropHorzAlign  := TTextAlign.Leading;
FTitleDef.PropVertAlign  := TTextAlign.Trailing;

FSubtitleDef := TNeoTextDefinitions.Create(Nil);
FSubtitleDef.OnChanged := TextDefChanged;
FSubtitleDef.PropFontWeight := TSkFontWeight.Normal;
FSubtitleDef.PropFontSize   := 13;
FSubtitleDef.PropFontColor  := $FF888888;
FSubtitleDef.PropHorzAlign  := TTextAlign.Leading;
FSubtitleDef.PropVertAlign  := TTextAlign.Leading;
Inherited Create;
End;

Destructor TNeoIconTitleText.Destroy;
Begin
FIconDef.Free;
FTitleDef.Free;
FSubtitleDef.Free;
Inherited Destroy;
End;

Procedure TNeoIconTitleText.IconChanged(Sender : TObject);
Begin
FPath := TNeoCoreIcon.GetIconPath(FIconDef.PropName);
Invalidate(Self);
Realign;
End;

Procedure TNeoIconTitleText.TextDefChanged(Sender : TObject);
Begin
FTitlePara := Nil;
FSubPara   := Nil;
Invalidate(Self);
Realign;
End;

Procedure TNeoIconTitleText.Resize;
Begin
Inherited;
End;

Procedure TNeoIconTitleText.DoAlign;
Var
   LTitleW, LSubW, LContentW : Single;
   LTitleH, LSubH, LContentH : Single;
   LAutoW, LAutoH : Boolean;
   LIconSize, LWidth : Single;
Begin
If Not FNeedAlign Then Exit;
LAutoW := PropAutoWidth;
LAutoH := PropAutoHeight;
PropAutoWidth := False;
PropAutoHeight := False;
Try
   Inherited;
Finally
   PropAutoWidth := LAutoW;
   PropAutoHeight := LAutoH;
   End;

LIconSize := 24;
If LAutoW Then
   Begin
   LTitleW   := TNeoCoreText.MeasureCachedWidth(FTitleDef, FTitlePara);
   LSubW     := TNeoCoreText.MeasureCachedWidth(FSubtitleDef, FSubPara);
   LContentW := LIconSize + FSpacing + Max(LTitleW, LSubW);
   PropWidth := LContentW + PropPadding.Left + PropPadding.Right;
   End;

If LAutoH Then
   Begin
   LWidth := Max(0, PropWidth - (PropPadding.Left + PropPadding.Right + LIconSize + FSpacing));
   LTitleH := 0;
   LSubH := 0;
   If FTitleDef.PropText <> '' Then
      LTitleH := TNeoCoreText.MeasureCachedHeight(FTitleDef, FTitlePara, LWidth);
   If FSubtitleDef.PropText <> '' Then
      LSubH := TNeoCoreText.MeasureCachedHeight(FSubtitleDef, FSubPara, LWidth);
   LContentH := Max(LIconSize, LTitleH + LSubH);
   PropHeight := LContentH + PropPadding.Top + PropPadding.Bottom;
   End;
End;

Procedure TNeoIconTitleText.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
End;

Procedure TNeoIconTitleText.ApplyThemeColors;
Var
   LTypo : TNeoTypographyCatalog;
Begin
Inherited ApplyThemeColors;
LTypo := NeoTheme.ActiveRole(FRole).Typography;
FTitleDef.ApplyThemeFont(LTypo.Title);
FSubtitleDef.ApplyThemeFont(LTypo.Subtitle);
FIconDef.ApplyThemeIcon(NeoTheme.ActiveRole(FRole).Icons.Text);
End;

Procedure TNeoIconTitleText.PaintForeground(const aCanvas : ISkCanvas);
Var
   LTitleRect, LSubRect, LIconRect : TRectF;
   LWidth, LTitleH, LSubH, LTop, LIconSize, LContentH, LTextLeft : Single;
Begin
Inherited;
LContentH := Max(0, PropHeight - PropPadding.Top - PropPadding.Bottom);
If LContentH > 0 Then
   LIconSize := LContentH
Else
   LIconSize := 24;
LTextLeft := PropPadding.Left + LIconSize + FSpacing;
LIconRect := RectF(
   PropPadding.Left,
   PropPadding.Top + (LContentH - LIconSize) / 2,
   PropPadding.Left + LIconSize,
   PropPadding.Top + (LContentH + LIconSize) / 2);

If PropAutoHeight Then
   Begin
   LWidth := Max(0, PropWidth - LTextLeft - PropPadding.Right);
   LTop := PropPadding.Top;
   LTitleH := 0;
   LSubH := 0;
   If FTitleDef.PropText <> '' Then
      LTitleH := TNeoCoreText.MeasureCachedHeight(FTitleDef, FTitlePara, LWidth);
   If FSubtitleDef.PropText <> '' Then
      LSubH := TNeoCoreText.MeasureCachedHeight(FSubtitleDef, FSubPara, LWidth);
   LTitleRect := RectF(LTextLeft, LTop, LTextLeft + LWidth, LTop + LTitleH);
   LSubRect := RectF(LTextLeft, LTop + LTitleH, LTextLeft + LWidth, LTop + LTitleH + LSubH);
   End
Else
   Begin
   LTitleRect := RectF(LTextLeft, 0, PropWidth - PropPadding.Right, PropHeight / 2);
   LSubRect   := RectF(LTextLeft, PropHeight / 2, PropWidth - PropPadding.Right, PropHeight);
   End;

If FPath <> Nil Then
   TNeoCoreIcon.DrawIcon(aCanvas, FIconDef, LIconRect, FPath, PropOpacity);
If FTitleDef.PropText <> '' Then
   TNeoCoreText.DrawCachedText(aCanvas, FTitleDef, LTitleRect, FTitlePara, PropOpacity);
If FSubtitleDef.PropText <> '' Then
   TNeoCoreText.DrawCachedText(aCanvas, FSubtitleDef, LSubRect, FSubPara, PropOpacity);
End;

Function TNeoIconTitleText.Theme : TNeoThemeDefBuilder<TNeoIconTitleText>;
Begin
Result := TNeoThemeDefBuilder<TNeoIconTitleText>.Create(Self);
End;

Function TNeoIconTitleText.Theme(Const aName : String) : TNeoIconTitleText;
Begin
Result := TNeoIconTitleText(Inherited Theme(aName));
End;

Function TNeoIconTitleText.Icon : TNeoIconDefBuilder<TNeoIconTitleText>;
Begin
Result := TNeoIconDefBuilder<TNeoIconTitleText>.Create(Self, FIconDef);
End;

Function TNeoIconTitleText.BackgroundText : TNeoTextBackgroundBuilder<TNeoIconTitleText>;
Begin
Result := TNeoTextBackgroundBuilder<TNeoIconTitleText>.Create(Self);
End;

Function TNeoIconTitleText.Role : TNeoRoleBuilder<TNeoIconTitleText>;
Begin
Result := TNeoRoleBuilder<TNeoIconTitleText>.Create(Self);
End;

Function TNeoIconTitleText.Title : TNeoTextDefBuilder<TNeoIconTitleText>;
Begin
Result := TNeoTextDefBuilder<TNeoIconTitleText>.Create(Self, FTitleDef);
End;

Function TNeoIconTitleText.Subtitle : TNeoTextDefBuilder<TNeoIconTitleText>;
Begin
Result := TNeoTextDefBuilder<TNeoIconTitleText>.Create(Self, FSubtitleDef);
End;

Function TNeoIconTitleText.TitleCaption(Const aValue : String) : TNeoIconTitleText;
Begin
FTitleDef.PropText := aValue;
Result := Self;
End;

Function TNeoIconTitleText.TitleCaption(Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText;
Begin
FTitleDef.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoIconTitleText.TitleCaption(Const aItems : Array Of TNeoLangText) : TNeoIconTitleText;
Begin
FTitleDef.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoIconTitleText.SubtitleCaption(Const aValue : String) : TNeoIconTitleText;
Begin
FSubtitleDef.PropText := aValue;
Result := Self;
End;

Function TNeoIconTitleText.SubtitleCaption(Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText;
Begin
FSubtitleDef.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoIconTitleText.SubtitleCaption(Const aItems : Array Of TNeoLangText) : TNeoIconTitleText;
Begin
FSubtitleDef.SetTextLangs(aItems);
Result := Self;
End;

Function TNeoIconTitleText.Description(Const aValue : String) : TNeoIconTitleText;
Begin
Result := SubtitleCaption(aValue);
End;

Function TNeoIconTitleText.Description(Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText;
Begin
Result := SubtitleCaption(aLang, aValue);
End;

Function TNeoIconTitleText.Description(Const aItems : Array Of TNeoLangText) : TNeoIconTitleText;
Begin
Result := SubtitleCaption(aItems);
End;

Function TNeoIconTitleText.Description : TNeoTextDefBuilder<TNeoIconTitleText>;
Begin
Result := Subtitle;
End;

Function TNeoIconTitleText.MessageText(Const aValue : String) : TNeoIconTitleText;
Begin
Result := SubtitleCaption(aValue);
End;

Function TNeoIconTitleText.MessageText(Const aLang : TNeoLang; Const aValue : String) : TNeoIconTitleText;
Begin
Result := SubtitleCaption(aLang, aValue);
End;

Function TNeoIconTitleText.MessageText(Const aItems : Array Of TNeoLangText) : TNeoIconTitleText;
Begin
Result := SubtitleCaption(aItems);
End;

Function TNeoIconTitleText.MessageText : TNeoTextDefBuilder<TNeoIconTitleText>;
Begin
Result := Subtitle;
End;

{ ============================================================================ }
{ TNeoIconText }
{ ============================================================================ }

Constructor TNeoIconText.Create;
Begin
{ Antes do Inherited: TNeoRectangle.Create aplica o tema e chama ApplyThemeColors
  enquanto o construtor do filho ainda não voltou. }
FSpacing := 8;

FIconDef := TNeoIconDefinitions.Create(Nil);
FIconDef.OnChanged := IconChanged;

FTextDef := TNeoTextDefinitions.Create(Nil);
FTextDef.OnChanged := TextDefChanged;
FTextDef.PropHorzAlign := TTextAlign.Leading;
FTextDef.PropVertAlign := TTextAlign.Center;
FIconRole := TNeoRole.nrPrimary;
FHasCustomIconRole := False;
Inherited Create;
ApplyTheme;
End;

Destructor TNeoIconText.Destroy;
Begin
FIconDef.Free;
FTextDef.Free;
Inherited Destroy;
End;

Procedure TNeoIconText.IconChanged(Sender : TObject);
Begin
FPath := TNeoCoreIcon.GetIconPath(FIconDef.PropName);
Invalidate(Self);
Realign;
End;

Procedure TNeoIconText.TextDefChanged(Sender : TObject);
Begin
FTextPara := Nil;
Invalidate(Self);
Realign;
End;

Procedure TNeoIconText.Resize;
Begin
Inherited;
// Cache preservado durante Resize
End;
 
Procedure TNeoIconText.DoAlign;
Var
   LIconSize : Single;
   LTextW    : Single;
   LTextH    : Single;
   LAutoW, LAutoH : Boolean;
Begin
If Not FNeedAlign Then Exit;
Inherited;

If Not (PropAutoWidth Or PropAutoHeight) Then Exit;

LIconSize := 24;

If PropAutoWidth Then
   Begin
   LTextW := TNeoCoreText.MeasureCachedWidth(FTextDef, FTextPara);
   PropWidth := LIconSize + FSpacing + LTextW + PropPadding.Left + PropPadding.Right;
   End;

If PropAutoHeight Then
   Begin
   LTextH := TNeoCoreText.MeasureCachedHeight(FTextDef, FTextPara, Max(0, PropWidth - (LIconSize + FSpacing + PropPadding.Left + PropPadding.Right)));
   PropHeight := Max(LIconSize, LTextH) + PropPadding.Top + PropPadding.Bottom;
   End;

{ Segunda passagem sem AutoWidth: o ancestral mediria os filhos e apagaria o tamanho do texto. }
LAutoW := PropAutoWidth;
LAutoH := PropAutoHeight;
PropAutoWidth  := False;
PropAutoHeight := False;
Try
   FNeedAlign := True;
   Inherited;
Finally
   PropAutoWidth  := LAutoW;
   PropAutoHeight := LAutoH;
   End;
End;

Procedure TNeoIconText.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
End;

Procedure TNeoIconText.ApplyThemeColors;
Var
   LTextRoleDef : TNeoRoleDefinition;
   LIconRoleDef : TNeoRoleDefinition;
   LRoleIcon    : TNeoRole;
Begin
Inherited ApplyThemeColors;
LTextRoleDef := NeoTheme.ActiveRole(FRole);
FTextDef.ApplyThemeFont(LTextRoleDef.Typography.Body);

If FHasCustomIconRole Then
   LRoleIcon := FIconRole
Else
   LRoleIcon := FRole;

LIconRoleDef := NeoTheme.ActiveRole(LRoleIcon);
FIconDef.ApplyThemeIcon(LIconRoleDef.Icons.Text);
End;

Procedure TNeoIconText.PaintForeground(const aCanvas : ISkCanvas);
Var
   LIconRect, LTextRect : TRectF;
   LIconSize            : Single;
   LPadLeft, LPadTop    : Single;
   LContentH            : Single;
Begin
Inherited;
LPadLeft  := PropPadding.Left;
LPadTop   := PropPadding.Top;
LContentH := Max(0, PropHeight - PropPadding.Top - PropPadding.Bottom);
If LContentH > 0 Then
   LIconSize := LContentH
Else
   LIconSize := 24;

LIconRect := RectF(LPadLeft, LPadTop + (LContentH - LIconSize) / 2, LPadLeft + LIconSize, LPadTop + (LContentH + LIconSize) / 2);
LTextRect := RectF(LPadLeft + LIconSize + FSpacing, LPadTop, Max(LPadLeft + LIconSize + FSpacing, PropWidth - PropPadding.Right), LPadTop + LContentH);

If FPath <> Nil Then
   TNeoCoreIcon.DrawIcon(aCanvas, FIconDef, LIconRect, FPath, PropOpacity);

If FTextDef.PropText <> '' Then
   TNeoCoreText.DrawCachedText(aCanvas, FTextDef, LTextRect, FTextPara, PropOpacity);
End;

Function TNeoIconText.Spacing(Const aValue : Single) : TNeoIconText;
Begin
FSpacing := aValue;
Invalidate(Self);
Result := Self;
End;

Function TNeoIconText.Theme : TNeoThemeDefBuilder<TNeoIconText>;
Begin
Result := TNeoThemeDefBuilder<TNeoIconText>.Create(Self);
End;

Function TNeoIconText.Theme(Const aName : String) : TNeoIconText;
Begin
Result := TNeoIconText(Inherited Theme(aName));
End;

Function TNeoIconText.BackgroundText : TNeoTextBackgroundBuilder<TNeoIconText>;
Begin
Result := TNeoTextBackgroundBuilder<TNeoIconText>.Create(Self);
End;

Function TNeoIconText.Role : TNeoRoleBuilder<TNeoIconText>;
Begin
Result := TNeoRoleBuilder<TNeoIconText>.Create(Self);
End;

Procedure TNeoIconText.SetIconRole(Const aRole : TNeoRole);
Begin
FIconRole          := aRole;
FHasCustomIconRole := True;
ApplyThemeColors;
Invalidate(Self);
End;

Function TNeoIconText.IconRole : TNeoIconRoleBuilder<TNeoIconText>;
Begin
Result := TNeoIconRoleBuilder<TNeoIconText>.Create(Self,
   Procedure(aR : TNeoRole)
   Begin
   SetIconRole(aR);
   End);
End;

Function TNeoIconText.Icon : TNeoIconDefBuilder<TNeoIconText>;
Begin
Result := TNeoIconDefBuilder<TNeoIconText>.Create(Self, FIconDef);
End;

Function TNeoIconText.Text : TNeoTextDefBuilder<TNeoIconText>;
Begin
Result := TNeoTextDefBuilder<TNeoIconText>.Create(Self, FTextDef);
End;

Function TNeoIconText.DSLIcon : TNeoIconDefinitions;
Begin
Result := FIconDef;
End;

Function TNeoIconText.IconName(Const aValue : String) : TNeoIconText;
Begin
FIconDef.PropName := aValue;
Result := Self;
End;

Function TNeoIconText.Caption(Const aValue : String) : TNeoIconText;
Begin
FTextDef.PropText := aValue;
Result := Self;
End;

Function TNeoIconText.Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoIconText;
Begin
FTextDef.SetTextLang(aLang, aValue);
Result := Self;
End;

Function TNeoIconText.Caption(Const aItems : Array Of TNeoLangText) : TNeoIconText;
Begin
FTextDef.SetTextLangs(aItems);
Result := Self;
End;

{ ============================================================================ }
{ TNeoBadge }
{ ============================================================================ }

Constructor TNeoBadge.Create;
Begin
Inherited Create;
HitTest(False);
FIsButtonBadge := False;
FLockSize      := False;
FHAlign        := TNeoBadgeAlignment.TrailingEdge;
FVAlign        := TNeoBadgeAlignment.LeadingEdge;
FMidOnBorder   := True;

FTextBgStyle := TNeoTextBgStyle.Filled;
FRole        := TNeoRole.nrPrimary;
FBdWidth     := 0;
FBdColor     := TAlphaColors.Null;
FBdStyle     := TBrushKind.None;
PropWidth    := 20;
PropHeight   := 20;

PropTextSettings.PropText       := '';
PropTextSettings.PropFontWeight := TSkFontWeight.Bold;
PropTextSettings.PropFontSize   := 12;
PropTextSettings.PropFontColor  := TAlphaColors.White;
PropTextSettings.PropHorzAlign  := TTextAlign.Center;
PropTextSettings.PropVertAlign  := TTextAlign.Center;
ApplyThemeColors;
End;

Destructor TNeoBadge.Destroy;
Begin
Inherited Destroy;
End;

Procedure TNeoBadge.LockSize;
Begin
FLockSize := True;
End;

Function TNeoBadge.Size(Const aValue : Single) : TNeoBadge;
Begin
If aValue > 0 Then
   Begin
   PropHeight := aValue;
   FLockSize  := True;
   Resize;
   End;
Result := Self;
End;

Procedure TNeoBadge.SetBadgeAlign(Const aH, aV : TNeoBadgeAlignment);
Begin
FHAlign := aH;
FVAlign := aV;
Resize;
End;

Function TNeoBadge.HorizontalAlign : TNeoBadgeAlignPicker<TNeoBadge>;
Begin
Result := TNeoBadgeAlignPicker<TNeoBadge>.Create(
   Procedure(aValue : TNeoBadgeAlignment)
   Begin
   FHAlign := aValue;
   Resize;
   End, Self);
End;

Function TNeoBadge.VerticalAlign : TNeoBadgeAlignPicker<TNeoBadge>;
Begin
Result := TNeoBadgeAlignPicker<TNeoBadge>.Create(
   Procedure(aValue : TNeoBadgeAlignment)
   Begin
   FVAlign := aValue;
   Resize;
   End, Self);
End;

Function TNeoBadge.MidOnBorder(Const aValue : Boolean) : TNeoBadge;
Begin
FMidOnBorder := aValue;
Resize;
Result := Self;
End;

Function TNeoBadge.Caption(Const aValue : String) : TNeoBadge;
Begin
PropTextSettings.PropText := aValue;
Resize;
Result := Self;
End;

Function TNeoBadge.Caption(Const aLang : TNeoLang; Const aValue : String) : TNeoBadge;
Begin
PropTextSettings.SetTextLang(aLang, aValue);
Resize;
Result := Self;
End;

Function TNeoBadge.Caption(Const aItems : Array Of TNeoLangText) : TNeoBadge;
Begin
PropTextSettings.SetTextLangs(aItems);
Resize;
Result := Self;
End;

Function TNeoBadge.Theme : TNeoThemeDefBuilder<TNeoBadge>;
Begin
Result := TNeoThemeDefBuilder<TNeoBadge>.Create(Self);
End;

Function TNeoBadge.Theme(Const aName : String) : TNeoBadge;
Begin
Result := TNeoBadge(Inherited Theme(aName));
End;

Function TNeoBadge.BackgroundText : TNeoTextBackgroundBuilder<TNeoBadge>;
Begin
Result := TNeoTextBackgroundBuilder<TNeoBadge>.Create(Self);
End;

Function TNeoBadge.Role : TNeoRoleBuilder<TNeoBadge>;
Begin
Result := TNeoRoleBuilder<TNeoBadge>.Create(Self);
End;

Procedure TNeoBadge.ApplyDefaultColors;
Begin
Inherited ApplyDefaultColors;
End;

Procedure TNeoBadge.BuildPath;
Var
   LRect      : TRectF;
   LBuilder   : ISkPathBuilder;
   LRadii     : TSkRoundRectRadii;
   LRoundRect : ISkRoundRect;
Begin
Inherited;
LRect := RectF(0, 0, PropWidth, PropHeight);
LBuilder := TSkPathBuilder.Create;
LRadii[TSkRoundRectCorner.UpperLeft]  := TPointF.Create(FBgRadiusTL, FBgRadiusTL);
LRadii[TSkRoundRectCorner.UpperRight] := TPointF.Create(FBgRadiusTR, FBgRadiusTR);
LRadii[TSkRoundRectCorner.LowerRight] := TPointF.Create(FBgRadiusBR, FBgRadiusBR);
LRadii[TSkRoundRectCorner.LowerLeft]  := TPointF.Create(FBgRadiusBL, FBgRadiusBL);
LRoundRect := TSkRoundRect.Create;
LRoundRect.SetRect(LRect, LRadii);
LBuilder.AddRoundRect(LRoundRect);
FPathData := LBuilder.Detach;
End;

Function TNeoBadge.ResolveRenderBgColor : TAlphaColor;
Begin
If FBgColor <> TAlphaColors.Null Then
   Result := FBgColor
Else
   Result := Inherited ResolveRenderBgColor;
End;

Procedure TNeoBadge.ApplyThemeColors;
Var
   LTypo      : TNeoTypographyCatalog;
   LRoleDef   : TNeoRoleDefinition;
   LBadgeSpec : TNeoBadgeSpec;
Begin
If FIsButtonBadge Then Exit;
Inherited ApplyThemeColors;

LRoleDef := NeoTheme.ActiveRole(FRole);
LTypo    := LRoleDef.Typography;
PropTextSettings.ApplyThemeFont(LTypo.Caption);

LBadgeSpec := LRoleDef.Badges;

If (LBadgeSpec.Color <> TAlphaColors.Null) And (Not FLockFill) Then
   FBgColor := LBadgeSpec.Color;

If (LBadgeSpec.TextColor <> TAlphaColors.Null) And (Not PropTextSettings.PropThemeColorLocked) Then
   PropTextSettings.PropFontColor := LBadgeSpec.TextColor;

If Not FLockBorderColor Then
   FBdColor := LBadgeSpec.BorderColor;

If Not FLockBorderWidth Then
   Begin
   If (LBadgeSpec.Thickness > 0) And (LBadgeSpec.BorderColor <> TAlphaColors.Null) Then
      Begin
      FBdWidth := LBadgeSpec.Thickness;
      FBdStyle := TBrushKind.Solid;
      End
   Else
      Begin
      FBdWidth := 0;
      FBdStyle := TBrushKind.None;
      End;
   End;

If (LBadgeSpec.Size > 0) And (Not FLockSize) Then
   PropHeight := LBadgeSpec.Size;

If (LBadgeSpec.FontSize > 0) And (Not PropTextSettings.PropThemeSizeLocked) Then
   PropTextSettings.PropFontSize := LBadgeSpec.FontSize;
End;

Procedure TNeoBadge.PaintForeground(const aCanvas: ISkCanvas);
Var
   LRect           : TRectF;
   LOpticalOffsetY : Single;
Begin
If PropTextSettings.PropText = '' Then Exit;

// Ajuste �ptico para badges pequenos: centraliza visualmente o glifo no eixo Y.
LOpticalOffsetY := -(PropHeight * 0.04);
LRect := RectF(0, LOpticalOffsetY, PropWidth, PropHeight + LOpticalOffsetY);
TNeoCoreText.DrawCachedText(aCanvas, PropTextSettings, LRect, FParagraph, PropOpacity);
End;

Procedure TNeoBadge.Resize;
Var
   LParentWidth  : Single;
   LParentHeight : Single;
   LTextWidth    : Single;
   LParentCtrl   : TNeoCoreControl;
Begin
If IsDestroying Then Exit;
If FResizing Then Exit;
FResizing := True;
Try
   Inherited Resize;

   // Mant�m formato Pill
   Radius(PropHeight / 2, PropHeight / 2, PropHeight / 2, PropHeight / 2);

   // Auto-ajusta largura ao conte�do
   If Assigned(PropTextSettings) And (PropTextSettings.PropText <> '') Then
      Begin
      LTextWidth := TNeoCoreText.MeasureCachedWidth(PropTextSettings, FParagraph);
      If LTextWidth + 12 > PropHeight Then
         Begin
         PropWidth := LTextWidth + 12;
         End
      Else
         Begin
         PropWidth := PropHeight; // M�nimo
         End;
      End
   Else
      Begin
      PropWidth := PropHeight;
      End;

   // Alinhamento inteligente (Zero-code parent attachment)
   If Assigned(Parent) And (Parent Is TNeoCoreControl) Then
      Begin
      LParentCtrl   := TNeoCoreControl(Parent);
      LParentWidth  := LParentCtrl.PropWidth;
      LParentHeight := LParentCtrl.PropHeight;

      If FHAlign = TNeoBadgeAlignment.LeadingEdge Then
         Begin
         If FMidOnBorder Then 
            PropX := -(PropWidth / 2)
         Else                 
            PropX := 2;
         End
      Else 
      If FHAlign = TNeoBadgeAlignment.Center Then
         Begin
         PropX := (LParentWidth - PropWidth) / 2;
         End
      Else 
      If FHAlign = TNeoBadgeAlignment.TrailingEdge Then
         Begin
         If FMidOnBorder Then 
            PropX := LParentWidth - (PropWidth / 2)
         Else                 
            PropX := LParentWidth - PropWidth - 2;
         End;

      If FVAlign = TNeoBadgeAlignment.LeadingEdge Then
         Begin
         If FMidOnBorder Then 
            PropY := -(PropHeight / 2)
         Else                 
            PropY := 2;
         End
      Else 
      If FVAlign = TNeoBadgeAlignment.Center Then
         Begin
         PropY := (LParentHeight - PropHeight) / 2;
         End
      Else 
      If FVAlign = TNeoBadgeAlignment.TrailingEdge Then
         Begin
         If FMidOnBorder Then 
            PropY := LParentHeight - (PropHeight / 2)
         Else                 
            PropY := LParentHeight - PropHeight - 2;
         End;
      End;
Finally
   FResizing := False;
   End;
End;

end.
