Unit uDemoHelpers;

{ Helpers visuais e controles de Tema ao vivo do NeoUI Showcase (Mobile-First). }

Interface

Uses
   System.SysUtils,
   System.UITypes,
   NeoUI.Interfaces,
   NeoUI.I18n,
   NeoUI.CoreControl,
   NeoUI.Theme,
   NeoUI.Card,
   NeoUI.Layouts,
   NeoUI.Text,
   NeoUI.Buttons,
   NeoUI.Widget;

Procedure DemoResetDefaultTheme;
Procedure DemoToggleDarkMode;
Procedure DemoSetThemeStyle(Const aStyle : TNeoThemeStyle);

Function MakeDemoHeader(Const aTitle, aSubtitle : String;
   Const aShowThemeControls : Boolean = True) : TNeoCoreControl; Overload;

Function MakeDemoHeader(Const aTitle, aSubtitle : Array Of TNeoLangText;
   Const aShowThemeControls : Boolean = True) : TNeoCoreControl; Overload;

Function MakeDemoCard(Const aTitle, aSubtitle : String;
   Const aChildren : Array Of TNeoCoreControl; Const aHeight : Single = 0) : TNeoCoreControl; Overload;

Function MakeDemoCard(Const aTitle, aSubtitle : Array Of TNeoLangText;
   Const aChildren : Array Of TNeoCoreControl; Const aHeight : Single = 0) : TNeoCoreControl; Overload;

Implementation

Procedure DemoResetDefaultTheme;
Var
   LFresh : TNeoThemeData;
Begin
LFresh := TNeoThemeData.Create;
Try
   TNeoThemeManager.Instance.SetTheme(TNeoThemeStyle.tsFlat, TNeoThemeMode.tmLight, LFresh);
Finally
   LFresh.Free;
   End;
End;

Procedure DemoToggleDarkMode;
Begin
NeoTheme.ToggleMode;
End;

Procedure DemoSetThemeStyle(Const aStyle : TNeoThemeStyle);
Begin
TNeoThemeManager.Instance.SetTheme(aStyle, NeoTheme.Mode, Nil);
End;

Function MakeDemoHeader(Const aTitle, aSubtitle : String;
   Const aShowThemeControls : Boolean) : TNeoCoreControl;
Var
   LBar : TNeoCoreControl;
Begin
LBar := Widget.Layout.Simple
   .Role.Primary
   .Align.Top
   .Height(62)
   .Margins(0, 0, 0, 8);

LBar.Child(
   Widget.TitleText
      .TitleCaption(aTitle)
      .SubtitleCaption(aSubtitle)
      .Align.Client
      .Margins(16, 8, 8, 8));

If aShowThemeControls Then
   LBar.Child(
      Widget.IconButton
         .Icon.Name('theme-light-dark').Size(0.55).Done
         .OnClick(DemoToggleDarkMode)
         .Align.Right
         .Width(44)
         .Margins(0, 9, 10, 9));

Result := LBar;
End;

Function MakeDemoHeader(Const aTitle, aSubtitle : Array Of TNeoLangText;
   Const aShowThemeControls : Boolean) : TNeoCoreControl;
Var
   LBar : TNeoCoreControl;
Begin
LBar := Widget.Layout.Simple
   .Role.Primary
   .Align.Top
   .Height(62)
   .Margins(0, 0, 0, 8);

LBar.Child(
   Widget.TitleText
      .TitleCaption(aTitle)
      .SubtitleCaption(aSubtitle)
      .Align.Client
      .Margins(16, 8, 8, 8));

If aShowThemeControls Then
   LBar.Child(
      Widget.IconButton
         .Icon.Name('theme-light-dark').Size(0.55).Done
         .OnClick(DemoToggleDarkMode)
         .Align.Right
         .Width(44)
         .Margins(0, 9, 10, 9));

Result := LBar;
End;

Function MakeDemoCard(Const aTitle, aSubtitle : String;
   Const aChildren : Array Of TNeoCoreControl; Const aHeight : Single) : TNeoCoreControl;
Var
   LCard : TNeoCoreControl;
   Li    : Integer;
Begin
LCard := Widget.Panel
   .Role.Primary
   .Align.Top
   .Margins(12, 6, 12, 6);

If aHeight > 0 Then
   LCard.Height(aHeight);

If aTitle <> '' Then
   LCard.Child(
      Widget.Text
         .Text.Font.Size(15).Weight.Bold.Done.Done
         .Caption(aTitle)
         .Align.Top
         .Height(22)
         .Margins(14, 12, 14, 0));

If aSubtitle <> '' Then
   LCard.Child(
      Widget.Text
         .Text.Font.Size(11.5).Weight.Normal.Done.Done
         .Caption(aSubtitle)
         .Align.Top
         .Height(18)
         .Margins(14, 2, 14, 8));

For Li := 0 To High(aChildren) Do
   If aChildren[Li] <> Nil Then
      LCard.Child(aChildren[Li]);

Result := LCard;
End;

Function MakeDemoCard(Const aTitle, aSubtitle : Array Of TNeoLangText;
   Const aChildren : Array Of TNeoCoreControl; Const aHeight : Single) : TNeoCoreControl;
Var
   LCard : TNeoCoreControl;
   Li    : Integer;
Begin
LCard := Widget.Panel
   .Role.Primary
   .Align.Top
   .Margins(12, 6, 12, 6);

If aHeight > 0 Then
   LCard.Height(aHeight);

If Length(aTitle) > 0 Then
   LCard.Child(
      Widget.Text
         .Text.Font.Size(15).Weight.Bold.Done.Done
         .Caption(aTitle)
         .Align.Top
         .Height(22)
         .Margins(14, 12, 14, 0));

If Length(aSubtitle) > 0 Then
   LCard.Child(
      Widget.Text
         .Text.Font.Size(11.5).Weight.Normal.Done.Done
         .Caption(aSubtitle)
         .Align.Top
         .Height(18)
         .Margins(14, 2, 14, 8));

For Li := 0 To High(aChildren) Do
   If aChildren[Li] <> Nil Then
      LCard.Child(aChildren[Li]);

Result := LCard;
End;

End.
