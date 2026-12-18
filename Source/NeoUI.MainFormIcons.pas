unit NeoUI.MainFormIcons;

interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Variants,
   System.Generics.Collections,
   System.Skia,
   FMX.Types,
   FMX.Controls,
   FMX.Forms,
   FMX.Graphics,
   FMX.Dialogs,
   NeoUI.Layouts,
   NeoUI.CoreControl,
   NeoUI.CoreIcon,
   NeoUI.CoreText,
   NeoUI.Buttons,
   NeoUI.Edit,
   NeoUI.DataCardList,
   NeoUI.DataCard,
   NeoUI.Widget,
   NeoUI.Dialogs,
   NeoUI.Threads,
   NeoUI.MainForm,
   NeoUI.Objects,
   NeoUI.Interfaces;

Type

   TNeoProjectIconName = Record
      LName : String;
      LSVG  : String;
      Class Function Create (aName, aSVG : String) : TNeoProjectIconName; Static;
      End;

   TNeoProjectIcons = Class(TNeoMainForm)
      Procedure ISMainFormCreate(Sender : TObject);
      Private
         FLayoutContainer     : TNeoLayout;
         FShowProjectIcons    : TNeoRectangle;
         FAddProjectIcons     : TNeoRectangle;
         FSearch              : TNeoEdit;
         FListIcons           : TNeoDataCardList;
         FBtCancel            : TNeoTextButton;
         FBtRemove            : TNeoTextButton;
         FBtAdd               : TNeoTextButton;
         FBtDone              : TNeoTextButton;
         FSearchAdd           : TNeoEdit;
         FListIconsAdd        : TNeoDataCardList;
         FIconsPath           : TNeoEdit;
         FBtScan              : TNeoTextButton;
         FBtBack              : TNeoIconButton;
         FIconsList           : TNeoCollectionIcons;
         FOk                  : Boolean;
         FSelectedIndex       : Integer;
         FLocalIcons          : TList<TNeoProjectIconName>;
         FBtImport            : TNeoTextButton;
         FBtSelectAllAdd      : TNeoTextButton;
         FBtClearSelectionAdd : TNeoTextButton;
         Procedure ListProjectIcons;
         Procedure ShowAddIcons;
         Procedure ShowAppIcons;
         Procedure BtSelectAllAddClicked(Sender : TObject);
         Procedure BtClearSelectionAddClicked(Sender : TObject);
         Procedure SetIconsList      (Const aValue : TNeoCollectionIcons);
         Procedure BtRemoveClicked   (Sender : TObject);
         Procedure BtAddClicked      (Sender : TObject);
         Procedure BtBackClicked     (Sender : TObject);
         Procedure BtCancelClicked   (Sender : TObject);
         Procedure BtDoneClicked     (Sender : TObject);
         Procedure BtScanClicked     (Sender : TObject);
         Procedure BtSelectDirClicked(Sender : TObject);
         Procedure BtImportClicked   (Sender : TObject);
         Procedure OnSearchChanged   (Sender : TObject);
         Procedure OnSearchAddChanged(Sender : TObject);
         Procedure FormShow          (Sender : TObject);
      Public
         Destructor Destroy; Override;
         Property IconsList : TNeoCollectionIcons Read FIconsList Write SetIconsList;
         Property Ok        : Boolean            Read FOk        Write FOk;
      End;

Var
   ISProjectIcons: TNeoProjectIcons;

Implementation

{$R *.fmx}

Uses
   NeoUI.Ani;

{ TNeoProjectIcons }

Procedure TNeoProjectIcons.ISMainFormCreate(Sender : TObject);
Begin
Inherited;
FIconsList        := TNeoCollectionIcons.Create(Nil);
FLocalIcons       := TList<TNeoProjectIconName>.Create;
FOk               := False;
FSelectedIndex    := -1;
Width             := 1024;
Height            := 768;
Caption           := 'Project Icons Manager';

{ Container central da interface }
FLayoutContainer := Widget.Layout.Simple
   .ClipChildren
   .Align.Center
   .Width(888)
   .Height(700) As TNeoLayout;

{ 1. PAINEL DE VISUALIZAÇÃO E CONTROLE }
FShowProjectIcons := Widget.Rectangle
   .Radius(24)
   .UseTheme(False)
   .Bg(TAlphaColors.White)
   .Shadow
      .Color(TAlphaColors.Gray)
      .Opacity(0.6)
      .Blur(12)
      .Offset(0, 4)
      .Done
   .Align.None
   .Width(848)
   .Height(660)
   .Pos(20, 20) As TNeoRectangle;

FSearch := Widget.Edit
   .Prompt.Inside
   .Decoration.Prompt.Caption('Search icons...').Done.Done
   .Align.Top
   .Margins(24, 12, 24, 12)
   .Height(46) As TNeoEdit;
FSearch.OnChange(OnSearchChanged);

FListIcons := Widget.DataCardList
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
   .SelectionMulti
   .OnSelected(
      Procedure (aSender : TObject)
      Var
         i : Integer;
      Begin
      i := FListIcons.SelectedCount;
      FBtRemove.Badge.Value(i).Done;
      End)
   .Align.Client
   .ClipChildren
   .Margins(24, 12, 24, 72) As TNeoDataCardList;

FBtCancel := Widget.TextButton
   .Text.Font.Color($FF6B7280).Size(18).Done.Align.HorizontalCenter.Done
   .Caption('Cancel')
   .OnClick(BtCancelClicked)
   .Background.Color($FFF8FAFC).Radius(8).Done
   .Background.BorderColor($FFD1D5DB).Thickness(2).Done
   .Align.None
   .Width(120)
   .Height(39)
   .Pos(704, 600) As TNeoTextButton;

FBtRemove := Widget.TextButton
   .Text.Font.Color($FF6B7280).Size(18).Done.Align.HorizontalCenter.Done
   .Caption('Remove')
   .OnClick(BtRemoveClicked)
   .UseThemeColors(False)
   .Background.Color($FFF8FAFC).Radius(8).Done
   .Background.BorderColor($FFD1D5DB).Thickness(2).Done
   .Align.None
   .Width(120)
   .Height(39)
   .Pos(24, 600) As TNeoTextButton;

FBtAdd := Widget.TextButton
   .Text.Font.Color($FF6B7280).Size(18).Done.Align.HorizontalCenter.Done
   .Caption('Add')
   .OnClick(BtAddClicked)
   .UseThemeColors(False)
   .Background.Color($FFF8FAFC).Radius(8).Done
   .Background.BorderColor($FFD1D5DB).Thickness(2).Done
   .Align.None
   .Width(120)
   .Height(39)
   .Pos(156, 600) As TNeoTextButton;

FBtDone := Widget.TextButton
   .Text.Font.Color(TAlphaColors.White).Size(18).Done.Align.HorizontalCenter.Done
   .Caption('Done')
   .OnClick(BtDoneClicked)
   .UseThemeColors(False)
   .Background.Color($FF606CFF).Radius(8).Done
   .Align.None
   .Width(120)
   .Height(39)
   .Pos(572, 600) As TNeoTextButton;

FShowProjectIcons.Children([
   Widget.Text()
      .Caption('Custom Project Icons')
      .Text
         .Font.Size(22).Color(TAlphaColors.Black).Done
         .Align.HorizontalCenter
         .Align.VerticalCenter
         .Done
      .Align.Top
      .Height(57)
      .Margins(24, 24, 24, 0),
   FSearch,
   FListIcons,
   FBtCancel,
   FBtRemove,
   FBtAdd,
   FBtDone
]);

{ 2. PAINEL DE IMPORTAÇÃO DE DIRETÓRIO }
FAddProjectIcons := Widget.Rectangle
   .Radius(24)
   .UseTheme(False)
   .Bg(TAlphaColors.White)
   .Shadow
      .Color(TAlphaColors.Gray)
      .Opacity(0.6)
      .Blur(12)
      .Offset(0, 4)
      .Done
   .Align.None
   .Width(848)
   .Height(660)
   .Pos(908, 20) As TNeoRectangle;

FBtBack := Widget.IconButton
   .Icon.Name('ArrowLeft').Color(TAlphaColors.Gray).Done
   .OnClick(BtBackClicked)
   .Background.Radius(16).Done
   .UseThemeColors(False)
   .Align.Left
   .Width(32)
   .Height(32) As TNeoIconButton;

Widget.IconButton('Cancel')
   .Icon.Name('Cancel').Color(TAlphaColors.Gray).Done
   .OnClick(
      Procedure (aSender : TObject)
         Begin
         FBtImport.Badge.Value(0).Done;
         FListIconsAdd.Clear;
         ShowAppIcons;
         End)
   .Background.Radius(16).Done
   .UseThemeColors(False)
   .Align.Right
   .Width(32)
   .Height(32);

FBtScan := Widget.TextButton
   .Text.Font.Color(TAlphaColors.White).Size(18).Done.Align.HorizontalCenter.Done
   .Caption('Scan')
   .OnClick(BtScanClicked)
   .UseThemeColors(False)
   .Background.Color($FF606CFF).Radius(22).Done
   .Align.Right
   .Width(120)
   .Margins(0, 0, -130, 0) As TNeoTextButton;

FIconsPath := Widget.Edit
   .Prompt.Inside
   .Decoration.Prompt.Caption('Icons directory path').Done.Done
   .Align.Top
   .Height(44)
   .Child(FBtScan)
   .Child(Widget.IconButton('File')
      .Background.None.Done
      .Icon.Name('File').Color(TAlphaColors.LightGray).Done
      .OnClick(BtSelectDirClicked)
      .UseTheme(False)
      .Radius(8)
      .Margins(0, 4, 16, 4)
      .Width(36)
      .Align.Right)
   .Margins(24, 12, 160, 12) As TNeoEdit;

FSearchAdd := Widget.Edit
   .Prompt.Inside
   .Decoration.Prompt.Caption('Search scan results...').Done.Done
   .OnChange(OnSearchAddChanged)
   .Align.Top
   .Margins(24, 12, 24, 12)
   .Height(44) As TNeoEdit;

FBtImport := Widget.TextButton
   .Text.Font.Color(TAlphaColors.White).Size(18).Done.Align.HorizontalCenter.Done
   .Caption('Import')
   .OnClick(BtImportClicked)
   .UseThemeColors(False)
   .Background.Color($FF606CFF).Radius(8).Done
   .Align.None
   .Width(120)
   .Height(39)
   .Pos(704, 600) As TNeoTextButton;

FBtSelectAllAdd := Widget.TextButton
   .Text.Font.Color($FF6B7280).Size(16).Done.Align.HorizontalCenter.Done
   .Caption('Select All')
   .OnClick(BtSelectAllAddClicked)
   .UseThemeColors(False)
   .Background.Color($FFF8FAFC).Radius(8).Done
   .Background.BorderColor($FFD1D5DB).Thickness(2).Done
   .Align.None
   .Width(120)
   .Height(39)
   .Pos(24, 600) As TNeoTextButton;

FBtClearSelectionAdd := Widget.TextButton
   .Text.Font.Color($FF6B7280).Size(16).Done.Align.HorizontalCenter.Done
   .Caption('Clear Selection')
   .OnClick(BtClearSelectionAddClicked)
   .UseThemeColors(False)
   .Background.Color($FFF8FAFC).Radius(8).Done
   .Background.BorderColor($FFD1D5DB).Thickness(2).Done
   .Align.None
   .Width(140)
   .Height(39)
   .Pos(152, 600) As TNeoTextButton;

FListIconsAdd := Widget.DataCardList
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
   .SelectionMulti
   .OnSelected(
      Procedure (aSender : TObject)
      Begin
      FBtImport.Badge.Value(FListIconsAdd.SelectedCount).Done;
      End)
   .Align.Client
   .Margins(24, 12, 24, 72) As TNeoDataCardList;

FAddProjectIcons
   .Children([
      Widget.Text
         .Caption('Add Icons to Project')
         .Text
            .Font.Size(22).Color(TAlphaColors.Black).Done
            .Align.HorizontalCenter
            .Align.VerticalCenter
            .Done
         .Align.Top
         .Height(32)
         .Margins(24, 16, 24, 0)
         .Children([FBtBack, Widget.IconButton('Cancel')]),
      FIconsPath,
      FSearchAdd,
      FListIconsAdd,
      FBtSelectAllAdd,
      FBtClearSelectionAdd,
      FBtImport]);

FLayoutContainer.Children([
   FShowProjectIcons,
   FAddProjectIcons
]);

AddChild(FLayoutContainer);

{ Ciclo de vida conectado de forma dinâmica }
OnShow := FormShow;
End;

Destructor TNeoProjectIcons.Destroy;
Begin
FreeAndNil(FIconsList);
FreeAndNil(FLocalIcons);
Inherited;
End;



Procedure TNeoProjectIcons.FormShow(Sender : TObject);
Begin
ListProjectIcons;
End;

Procedure TNeoProjectIcons.SetIconsList(Const aValue : TNeoCollectionIcons);
Var
   i : Integer;
Begin
FIconsList.Assign(aValue);
FLocalIcons.Clear;
For i := 0 To aValue.Count - 1 Do
   Begin
   FLocalIcons.Add(TNeoProjectIconName.Create(aValue.Items[i].PropName, aValue.Items[i].PropSVG));
   End;
End;

Procedure TNeoProjectIcons.ListProjectIcons;
Var
   i      : Integer;
   LName  : String;
Begin
FListIcons.Search('');
FListIcons.Clear;
FListIcons.BeginUpdate;
For i := 0 To FLocalIcons.Count-1 Do
   Begin
   FListIcons.AddData('CardIcon', ['SVG://'+FLocalIcons.Items[i].LSVG, FLocalIcons.Items[i].LName]);
   End;
FListIcons.EndUpdate;
End;

Procedure TNeoProjectIcons.OnSearchChanged(Sender : TObject);
Begin
FListIcons.Search(FSearch.PropText);
End;

Procedure TNeoProjectIcons.OnSearchAddChanged(Sender : TObject);
Begin
FListIconsAdd.Search(FSearchAdd.PropText);
End;

Procedure TNeoProjectIcons.BtAddClicked(Sender : TObject);
Begin
ShowAddIcons;
End;

Procedure TNeoProjectIcons.BtBackClicked(Sender : TObject);
Begin
ShowAppIcons;
End;

Procedure TNeoProjectIcons.BtCancelClicked(Sender : TObject);
Begin
FOk := False;
Close;
End;

Procedure TNeoProjectIcons.BtDoneClicked(Sender : TObject);
Var
   i : Integer;
Begin
FIconsList.Clear;
For i := 0 To FLocalIcons.Count - 1 Do
   FIconsList.Add(FLocalIcons[i].LName, FLocalIcons[i].LSVG);
FOk := True;
Close;
End;

Procedure TNeoProjectIcons.BtRemoveClicked(Sender : TObject);
Begin
If FListIcons.SelectedCount = 0 Then
   Begin
   Dialogs.Message
      .Title.Text('Remove Icons').Done
      .Message.Text('Please select the icons you wish to remove.').Done
      .AddButton.Caption('OK').Done
      .Show;
   Exit;
   End;

Dialogs.Message
   .Title.Text('Remove Icons').Done
   .Message.Text('Are you sure you want to remove the selected icons?').Done
   .AddButton
      .Caption('Yes')
      .CloseDialogOnClick
      .OnClick(
         Procedure (aBtn: TObject)
         Var
            I, J  : Integer;
            LName : String;
         Begin
         FListIcons.BeginUpdate;
         For I := FListIcons.Count - 1 DownTo 0 Do
            Begin
            If FListIcons.GetItem(I).Selected Then
               Begin
               LName := FListIcons.GetItem(I).Values[1];

               { Remove from the internal memory buffer }
               For J := FLocalIcons.Count - 1 DownTo 0 Do
                  Begin
                  If FLocalIcons[J].LName = LName Then
                     Begin
                     FLocalIcons.Delete(J);
                     Break;
                     End;
                  End;

               { Remove from the visual component while keeping the scroll position }
               FListIcons.RemoveItem(I);
               End;
            End;
         FListIcons.EndUpdate;
         FBtRemove.Badge.Value(0).Done;
         End)
      .Done
   .AddButton
      .CloseDialogOnClick
      .Caption('No')
      .Done
   .Show;
End;

Procedure TNeoProjectIcons.BtScanClicked(Sender : TObject);
Var
   LPath        : String;
   LSearchQuery : String;
Begin
LPath := FIconsPath.PropText.Trim;
If LPath.IsEmpty Then
   Begin
   Dialogs.Message
      .Title.Text('Scan Directory').Done
      .Message.Text('Please enter the directory path containing the icons.').Done
      .AddButton.Caption('OK').Done
      .Show;
   Exit;
   End;
If Not DirectoryExists(LPath) Then
   Begin
   Dialogs.Message
      .Title.Text('Scan Directory').Done
      .Message.Text('The specified directory does not exist.').Done
      .AddButton.Caption('OK').Done
      .Show;
   Exit;
   End;
If Not LPath.EndsWith(PathDelim) Then
   LPath := LPath + PathDelim;

LSearchQuery := FSearchAdd.PropText;

Dialogs.Message('ScanProgress')
   .Wait.WaitType.Gear.WaitColor($FF606CFF).Done
   .Title.Text('Scanning Icons').Done
   .Message.Text('Please wait while reading icons from the directory.').Done
   .Persistent(True)
   .Cancelable(False)
   .FreeOnHide(True)
   .Show;

TNeoThreads.AddTask('ScanIconsTask',
   Procedure
   Var
      LSR      : TSearchRec;
      LFile    : TStringList;
      LName    : String;
      LContent : String;
      LXML     : TNeoSimpleXMLReader;
      LPathStr : String;
      LNewData : TList<TArray<String>>;
      LData    : TArray<String>;
   Begin
   LNewData := TList<TArray<String>>.Create;
   LFile := TStringList.Create;
   LXML  := TNeoSimpleXMLReader.Create('');
   FListIconsAdd.BeginUpdate;
   Try
      If FindFirst(LPath + '*.svg', faAnyFile, LSR) = 0 Then
         Begin
         Try
            Repeat
               If (LSR.Attr And faDirectory) = 0 Then
                  Begin
                  LName := ChangeFileExt(LSR.Name, '');
                  LFile.LoadFromFile(LPath + LSR.Name, TEncoding.UTF8);
                  LContent := LFile.Text;
                  If Not LContent.IsEmpty Then
                     Begin
                     LXML.Text := LContent;
                     LXML.SetElement('svg');
                     LPathStr := LXML.GetAttribute('d');
                     If LPathStr.IsEmpty Then
                        Begin
                        LXML.SetElement('path');
                        LPathStr := LXML.GetAttribute('d');
                        End;
                     If Not LPathStr.IsEmpty Then
                        FListIconsAdd.AddData('CardIcon', ['SVG://' + LPathStr, LName]);
                     End;
                  End;
               Until FindNext(LSR) <> 0;
         Finally
            FindClose(LSR);
            End;
         End;
   Finally
      LXML.Free;
      LFile.Free;
      End;
   Dialogs.Message('ScanProgress').Hide;
   FListIconsAdd.EndUpdate;
   End);
End;

Procedure TNeoProjectIcons.BtSelectDirClicked(Sender : TObject);
Var
   LPath : String;
Begin
LPath := FIconsPath.PropText.Trim;
If SelectDirectory('Selecione a pasta com os ícones', '', LPath) Then
   FIconsPath.PropText := LPath;
End;

Procedure TNeoProjectIcons.BtImportClicked(Sender : TObject);
Var
   I    : Integer;
   LSVG : String;
Begin
If FListIconsAdd.SelectedCount = 0 Then
   Begin
   Dialogs.Message
      .Title.Text('NeoUI Icons import').Done
      .Message.Text('Please select the icons you wish to import.').Done
      .AddButton.Caption('OK').Done
      .Show;
   Exit;
   End;
For i := 0 To FListIconsAdd.Count - 1 Do
   Begin
   If FListIconsAdd.GetItem(i).Selected Then
      Begin
      LSVG := FListIconsAdd.GetItem(i).Values[0].Remove(0, 6);
      FLocalIcons.Add(TNeoProjectIconName.Create(FListIconsAdd.GetItem(i).Values[1], LSVG));
      End;
   End;
FListIconsAdd.ClearSelections;
FBtImport.Badge.Value(0).Done;
ListProjectIcons;
ShowAppIcons;
End;

Procedure TNeoProjectIcons.BtSelectAllAddClicked(Sender : TObject);
Begin
FListIconsAdd.SelectAll;
End;

Procedure TNeoProjectIcons.BtClearSelectionAddClicked(Sender : TObject);
Begin
FListIconsAdd.ClearSelections;
End;

Procedure TNeoProjectIcons.ShowAddIcons;
Begin
TNeoAnimator.MoveTo(FShowProjectIcons, -908, 20, 0.3);
TNeoAnimator.MoveTo(FAddProjectIcons,   20, 20, 0.3);
End;

Procedure TNeoProjectIcons.ShowAppIcons;
Begin
TNeoAnimator.MoveTo(FShowProjectIcons,  20, 20, 0.3);
TNeoAnimator.MoveTo(FAddProjectIcons, 908, 20, 0.3);
End;

{ TNeoProjectIconName }

class function TNeoProjectIconName.Create(aName, aSVG: String): TNeoProjectIconName;
begin
Result.LName := aName;
Result.LSVG  := aSVG;
end;

End.
