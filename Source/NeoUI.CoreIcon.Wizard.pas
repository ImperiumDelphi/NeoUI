unit NeoUI.CoreIcon.Wizard;

interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Variants,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   System.UIConsts,
   FMX.Types,
   FMX.Forms,
   NeoUI.DataCardList,
   NeoUI.Widget,
   NeoUI.Dialogs,
   NeoUI.Threads,
   NeoUI.MainForm,
   NeoUI.Objects,
   NeoUI.Interfaces,
   NeoUI.Theme;

Type

   TNeoIconThemeKind = (itkStandard, itkButton, itkBar, itkPrefix);

   TNeoIconWizard = Class(TNeoMainForm)
      Procedure ISMainFormCreate(Sender : TObject);
      Strict Private
         Function FlipFromFlags : TNeoFlip;
         Procedure ApplySelectedIconPreview;
         Function QuantizeSize(aValue : Single) : Single;
         Function QuantizeThickness(aValue : Single) : Single;
         Function QuantizeAngle(aValue : Single) : Single;
         Function ColorToDSL(aColor : TAlphaColor) : String;
         Procedure QuantizeEdited;
      Private
         FOk           : Boolean;
         FDSLString    : String;
         FThemeReady   : Boolean;
         FPrefixBlock  : Boolean;
         FBaseColor    : TAlphaColor;
         FBaseStroke   : TAlphaColor;
         FBaseThickness: Single;
         FBaseSize     : Single;
         Procedure ListProjectIcons;
         Procedure FormShow(Sender : TObject);
         Function BuildDSLString : String;
      Public
         FSelectedIconName : String;
         FIconColor        : TAlphaColor;
         FIconSize         : Single;
         FIconAngle        : Single;
         FThickness        : Single;
         FStrokeColor      : TAlphaColor;
         FStrokeColorSet   : Boolean;
         FApplying         : Boolean;
         FFlipHor          : Boolean;
         FFlipVert         : Boolean;
         Procedure CaptureThemeBaseline(aKind : TNeoIconThemeKind);
         Procedure SetPrefixBlock(aValue : Boolean);
         Function IconMethodCalls : TArray<String>;
         Destructor Destroy; Override;
         Property Ok        : Boolean            Read FOk        Write FOk;
         Property DSLString : String             Read FDSLString Write FDSLString;
      End;

Var
   ISIconWizard : TNeoIconWizard;

Implementation

{$R *.fmx}

Uses
   NeoUI.Ani,
   NeoUI.CoreIcon,
   NeoUI.IDE.ProjectIcons;

{ TNeoIconWizard }

Procedure TNeoIconWizard.ISMainFormCreate(Sender : TObject);

   Procedure FillSteps(aName : String; aCount : Integer; aStep : Single; aDecimals : Integer);
   Var
      I     : Integer;
      LText : String;
      LFmt  : String;
   Begin
   If aDecimals <= 0 Then
      LFmt := '0'
   Else
      LFmt := '0.' + StringOfChar('0', aDecimals);
   For I := 0 To aCount Do
      Begin
      LText := FormatFloat(LFmt, I * aStep, TFormatSettings.Invariant);
      Widget.PillSelect(aName).AddValue(LText, LText);
      End;
   End;

Begin
Inherited;
FOk                 := False;
FSelectedIconName   := '';
FIconColor          := TAlphaColors.Gray;
FIconSize           := 0.8;
FIconAngle          := 0;
FThickness        := 0;
FStrokeColor        := TAlphaColors.Null;
FStrokeColorSet     := False;
FApplying           := False;
FFlipHor            := False;
FFlipVert           := False;
Width               := 1024;
Height            := 768;
Caption           := 'Define Icon Wizard';

Widget.IconButton('Cancel')
   .Icon.Name('Cancel').Done
   .OnClick(
      Procedure (aSender : TObject)
         Begin
         FOk := False;
         Close;
         End)
   .Background.Radius(16).Done
   .UseThemeColors(False)
   .Align.Right
   .Width(32)
   .Height(32);

Widget.Rectangle('PainelIcon')
   .Background.Color(TAlphaColors.White).Radius(24).Done
   .Align.Contents
   .Margins(24, 24, 24, 24)
   .Children([

      Widget.Text
         .Caption('Define Icons')
         .Text
            .Font.Size(22).Color(TAlphaColors.Black).Done
            .Align.HorizontalCenter
            .Align.VerticalCenter
            .Done
         .Align.Top
         .Height(32)
         .Margins(24, 24, 24, 0)
         .Child(Widget.IconButton('Cancel')),

      Widget.Edit('Search')
         .Prompt.Inside
         .Decoration.Prompt.Caption('Search icons...').Done.Done
         .OnChange(
            Procedure (aSender : TObject)
            Begin
            Widget.DataCardList('ListIcons').Search(Widget.Edit('Search').PropText);
            End)
         .Align.Top
         .Margins(24, 24, 24, 0)
         .Height(46),

      Widget.DataCardList('ListIcons')
         .Spacing(8)
         .RegisterTemplate('CardIcon',
            Widget.DataCard
               .AddFieldIcon('Icon')
                  .Align.Client
                  .Margins(8, 8, 8, 8)
                  .Done
               .AddFieldText('Name')
                  .Align.Bottom
                  .Height(40)
                  .HorzAlign.Center
                  .WordWrap
                  .FontSize(11)
                  .Done
               .Columns(10)
               .Height(100))
         .SelectionUnic
         .OnSelected(
            Procedure (aSender : TObject)
            Var
               LItem : TNeoDataItemRecord;
            Begin
            LItem := Widget.DataCardList('ListIcons').FirstSelection;
            If Not LItem.IsNil Then
               Begin
               FSelectedIconName := LItem.Values[1];
               Widget.Icon('SelectedIcon').Icon.Name(FSelectedIconName).Done;
               ApplySelectedIconPreview;
               End;
            End)
         .Background.None.Done
         .Align.Client
         .ClipChildren
         .Margins(12),

      Widget.Layout.Simple
         .Align.Bottom
         .Margins(24, 24, 24, 24)
         .Height(40)
         .Children([
            Widget.TextButton
               .Text.Font.Color($FF6B7280).Size(18).Done.Align.HorizontalCenter.Done
               .Caption('Done')
               .OnClick(
                  Procedure (aSender : TObject)
                  Begin
                  If FSelectedIconName.IsEmpty Then
                     Exit;
                  FOk        := True;
                  FDSLString := BuildDSLString;
                  Close;
                  End)
               .UseThemeColors(False)
               .Background.Color($FFF8FAFC).Radius(8).BorderColor($FFD1D5DB).Thickness(2).Done
               .Align.Right
               .Width(120)]),

      Widget.Layout.Simple
         .Align.Bottom
         .Margins(24, 8, 24, 0)
         .Height(128)
         .Children([
            Widget.Rectangle('IconFrame')
               .Background.Color(TAlphaColors.Null).Thickness(1).BorderColor($FF64748B).Elevation(0).Done
               .Align.Left
               .Width(88)
               .Margins(8, 16, 8, 0)
               .Child(
                  Widget.Icon('SelectedIcon')
                     .Align.Contents),
            Widget.Layout.Simple
               .Align.Left
               .Width(300)
               .Children([
                  Widget.Text.Caption('Color').Align.Top.Height(32).Child(
                     Widget.ColorSelect('Color')
                        .ShowOpacity(True)
                        .Color(TAlphaColors.Gray)
                        .OnChange(
                           Procedure (aColor : TAlphaColor)
                           Begin
                           FIconColor := aColor;
                           ApplySelectedIconPreview;
                           End)
                        .Background.Thickness(0).Elevation(0).Done
                        .Align.Right.Width(180).Height(28)),
                  Widget.Text.Caption('Size').Align.Top.Height(32).Child(
                     Widget.PillSelect('IcoSize')
                        .Legend.Left
                        .IndicatorColor($FF6495ED)
                        .ActiveTrackColor($FFF1F5F9)
                        .ColorTrack($FF94A3B8)
                        .TrackWidth(130)
                        .TrackHeight(22)
                        .Text.Font.Size(12).Color($FF111827).Done.Done
                        .OnChange(
                           Procedure (aSender : TObject)
                           Begin
                           If FApplying Then Exit;
                           FIconSize := StrToFloatDef(Widget.PillSelect('IcoSize').PropValue, FIconSize, TFormatSettings.Invariant);
                           ApplySelectedIconPreview;
                           End)
                        .Theme.Ignore.Done
                        .Background.Thickness(0).Elevation(0).Done
                        .Align.Right.Width(210).Height(28)),
                  Widget.Text.Caption('Thickness').Align.Top.Height(32).Child(
                     Widget.PillSelect('IcoStroke')
                        .Legend.Left
                        .IndicatorColor($FF6495ED)
                        .ActiveTrackColor($FFF1F5F9)
                        .ColorTrack($FF94A3B8)
                        .TrackWidth(130)
                        .TrackHeight(22)
                        .Text.Font.Size(12).Color($FF111827).Done.Done
                        .OnChange(
                           Procedure (aSender : TObject)
                           Begin
                           If FApplying Then Exit;
                           FThickness := StrToFloatDef(Widget.PillSelect('IcoStroke').PropValue, FThickness, TFormatSettings.Invariant);
                           ApplySelectedIconPreview;
                           End)
                        .Theme.Ignore.Done
                        .Background.Thickness(0).Elevation(0).Done
                        .Align.Right.Width(210).Height(28)),
                  Widget.Text.Caption('Stroke color').Align.Top.Height(32).Child(
                     Widget.ColorSelect('StrokeColor')
                        .ShowOpacity(True)
                        .Color(TAlphaColors.Null)
                        .OnChange(
                           Procedure (aColor : TAlphaColor)
                           Begin
                           If FApplying Then Exit;
                           FStrokeColor := aColor;
                           FStrokeColorSet := True;
                           ApplySelectedIconPreview;
                           End)
                        .Background.Thickness(0).Elevation(0).Done
                        .Align.Right.Width(180).Height(28))
                  ]),
            Widget.Layout.Simple
               .Align.Left
               .Width(300)
               .Margins(16, 0, 0, 0)
               .Children([
                  Widget.Text.Caption('Angle').Align.Top.Height(32).Child(
                     Widget.PillSelect('IcoAngle')
                        .Legend.Left
                        .IndicatorColor($FF6495ED)
                        .ActiveTrackColor($FFF1F5F9)
                        .ColorTrack($FF94A3B8)
                        .TrackWidth(130)
                        .TrackHeight(22)
                        .Text.Font.Size(12).Color($FF111827).Done.Done
                        .OnChange(
                           Procedure (aSender : TObject)
                           Begin
                           If FApplying Then Exit;
                           FIconAngle := StrToFloatDef(Widget.PillSelect('IcoAngle').PropValue, FIconAngle, TFormatSettings.Invariant);
                           ApplySelectedIconPreview;
                           End)
                        .Theme.Ignore.Done
                        .Background.Thickness(0).Elevation(0).Done
                        .Align.Right.Width(210).Height(28)),
                  Widget.CheckBox('FlipHor')
                     .OnChange(
                        TProc<TObject>(
                        Procedure (aSender : TObject)
                        Begin
                        FFlipHor := Widget.CheckBox('FlipHor').IsChecked;
                        ApplySelectedIconPreview;
                        End))
                     .Text('Horizontal Flip').AsPill
                     .Background.Thickness(0).Elevation(0).Done
                     .Align.Top.Height(32),
                  Widget.CheckBox('FlipVert')
                     .OnChange(
                        TProc<TObject>(
                        Procedure (aSender : TObject)
                        Begin
                        FFlipVert := Widget.CheckBox('FlipVert').IsChecked;
                        ApplySelectedIconPreview;
                        End))
                     .Text('Vertical Flip').AsPill
                     .Background.Thickness(0).Elevation(0).Done
                     .Align.Top.Height(32)
                  ])
            ])
   ]);

AddChild(Widget.Rectangle('PainelIcon'));
FillSteps('IcoSize', 20, 0.05, 2);
FillSteps('IcoStroke', 8, 1, 0);
FillSteps('IcoAngle', 24, 15, 0);
OnShow := FormShow;
End;

Function TNeoIconWizard.QuantizeSize(aValue : Single) : Single;
Begin
If aValue > 1 Then
   aValue := aValue / 100;
aValue := EnsureRange(aValue, 0, 1);
aValue := EnsureRange(Round(aValue / 0.05) * 0.05, 0, 1);
Result := StrToFloat(FormatFloat('0.00', aValue, TFormatSettings.Invariant), TFormatSettings.Invariant);
End;

Function TNeoIconWizard.QuantizeThickness(aValue : Single) : Single;
Begin
Result := EnsureRange(Round(aValue), 0, 8);
End;

Function TNeoIconWizard.QuantizeAngle(aValue : Single) : Single;
Begin
Result := EnsureRange(Round(aValue / 15) * 15, 0, 360);
End;

Function TNeoIconWizard.ColorToDSL(aColor : TAlphaColor) : String;
Begin
Result := AlphaColorToString(aColor);
If Result.StartsWith('#') Then
   Result := '$' + Copy(Result, 2, MaxInt);
If Not Result.StartsWith('$') Then
   Result := 'TAlphaColors.' + Result;
End;

Procedure TNeoIconWizard.QuantizeEdited;
Begin
FIconSize   := QuantizeSize(FIconSize);
FThickness  := QuantizeThickness(FThickness);
FIconAngle  := QuantizeAngle(FIconAngle);
End;

Procedure TNeoIconWizard.CaptureThemeBaseline(aKind : TNeoIconThemeKind);
Var
   LTheme : TNeoTheme;
   LSpec  : TNeoIconSpec;
Begin
LTheme := TNeoTheme.Create(AppTheme.Style, AppTheme.Mode, AppTheme.Data);
Try
   Case aKind Of
      itkButton  : LSpec := LTheme.ActiveRole(TNeoRole.nrPrimary).Buttons.Normal.Icon;
      itkBar     : LSpec := LTheme.ActiveRole(TNeoRole.nrPrimary).Bars.Icons;
      itkPrefix  : LSpec := LTheme.ActiveRole(TNeoRole.nrPrimary).Edits.Unfocused.Icon;
      Else         LSpec := LTheme.ActiveRole(TNeoRole.nrPrimary).Icons.Standard;
      End;
Finally
   LTheme.Free;
   End;

FBaseColor     := LSpec.Fill;
FBaseStroke    := LSpec.Stroke;
FBaseThickness := QuantizeThickness(LSpec.Thickness);
If (LSpec.Size > 0) And (LSpec.Size <= 1) Then
   FBaseSize := QuantizeSize(LSpec.Size)
Else
   FBaseSize := QuantizeSize(1);

FIconColor      := FBaseColor;
FStrokeColor    := FBaseStroke;
FStrokeColorSet := FBaseStroke <> TAlphaColors.Null;
FThickness      := FBaseThickness;
FIconSize       := FBaseSize;
FIconAngle      := 0;
FFlipHor        := False;
FFlipVert       := False;
FThemeReady     := True;
End;

Procedure TNeoIconWizard.SetPrefixBlock(aValue : Boolean);
Begin
FPrefixBlock := aValue;
End;

Function TNeoIconWizard.IconMethodCalls : TArray<String>;
Var
   LCalls : TList<String>;
   LFlip  : TNeoFlip;
Begin
QuantizeEdited;
LCalls := TList<String>.Create;
Try
   If Not FSelectedIconName.IsEmpty Then
      LCalls.Add('.Name(''' + FSelectedIconName + ''')');
   If FIconColor <> FBaseColor Then
      LCalls.Add('.Color(' + ColorToDSL(FIconColor) + ')');
   If FThickness <> FBaseThickness Then
      LCalls.Add('.Thickness(' + IntToStr(Round(FThickness)) + ')');
   If FStrokeColor <> FBaseStroke Then
      LCalls.Add('.StrokeColor(' + ColorToDSL(FStrokeColor) + ')');
   If Abs(FIconSize - FBaseSize) > 0.001 Then
      LCalls.Add('.Size(' + FormatFloat('0.00', FIconSize, TFormatSettings.Invariant) + ')');
   If FIconAngle <> 0 Then
      LCalls.Add('.Angle(' + IntToStr(Round(FIconAngle)) + ')');
   LFlip := FlipFromFlags;
   Case LFlip Of
      TNeoFlip.ifHorizontal : LCalls.Add('.FlipHorizontal');
      TNeoFlip.ifVertical   : LCalls.Add('.FlipVertical');
      TNeoFlip.ifBoth :
         Begin
         LCalls.Add('.FlipHorizontal');
         LCalls.Add('.FlipVertical');
         End;
      End;
   Result := LCalls.ToArray;
Finally
   LCalls.Free;
   End;
End;

Function TNeoIconWizard.BuildDSLString : String;
Var
   LCall : String;
Begin
If FPrefixBlock Then
   Result := '.PrefixIcon'
Else
   Result := '.Icon';
For LCall In IconMethodCalls Do
   Result := Result + LCall;
Result := Result + '.Done';
End;

Destructor TNeoIconWizard.Destroy;
Begin
Inherited;
End;

Procedure TNeoIconWizard.FormShow(Sender : TObject);
Begin
FOk        := False;
FDSLString := '';
If Not FThemeReady Then
   CaptureThemeBaseline(itkStandard);
QuantizeEdited;
ListProjectIcons;
FApplying := True;
Try
   Widget.ColorSelect('Color').Color(FIconColor);
   Widget.PillSelect('IcoSize').Value(FormatFloat('0.00', FIconSize, TFormatSettings.Invariant));
   Widget.PillSelect('IcoStroke').Value(IntToStr(Round(FThickness)));
   Widget.ColorSelect('StrokeColor').Color(FStrokeColor);
   Widget.PillSelect('IcoAngle').Value(IntToStr(Round(FIconAngle)));
   Widget.CheckBox('FlipHor').IsChecked := FFlipHor;
   Widget.CheckBox('FlipVert').IsChecked := FFlipVert;
Finally
   FApplying := False;
   End;
If Not FSelectedIconName.IsEmpty Then
   Begin
   Widget.Icon('SelectedIcon').Icon.Name(FSelectedIconName).Done;
   ApplySelectedIconPreview;
   End;
End;

Procedure TNeoIconWizard.ListProjectIcons;
Var
   LNames : TList<String>;
   LName  : String;
   LSvg   : String;
   LList  : TNeoDataCardList;
Begin
NeoUIIDESyncProjectAppIcons;
LList := Widget.DataCardList('ListIcons');
LList.Search('');
LList.Clear;
LList.BeginUpdate;
LNames := NeoIcons.GetIconNamesBySource(TNeoIconSource.isAll);
Try
   For LName In LNames Do
      Begin
      LSvg := NeoIcons.GetInternalIcon(LName);
      If LSvg.IsEmpty Then
         Continue;
      LList.AddData('CardIcon', ['SVG://' + LSvg, LName]);
      End;
Finally
   LNames.Free;
   End;
LList.EndUpdate;
End;

Function TNeoIconWizard.FlipFromFlags : TNeoFlip;
Begin
If FFlipHor And FFlipVert Then
   Result := TNeoFlip.ifBoth
Else If FFlipHor Then
   Result := TNeoFlip.ifHorizontal
Else If FFlipVert Then
   Result := TNeoFlip.ifVertical
Else
   Result := TNeoFlip.ifNone;
End;

Procedure TNeoIconWizard.ApplySelectedIconPreview;
Begin
If FSelectedIconName.IsEmpty Then
   Exit;

Widget.Icon('SelectedIcon').Icon
   .Name(FSelectedIconName)
   .Color(FIconColor)
   .Thickness(FThickness)
   .StrokeColor(FStrokeColor)
   .Size(FIconSize)
   .Angle(FIconAngle)
   .Done;
Widget.Icon('SelectedIcon').PropIcon.PropFlip := FlipFromFlags;
End;





End.
