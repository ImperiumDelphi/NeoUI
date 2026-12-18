{*******************************************************************************
   NeoUI - Framework para Desenvolvimento Mobile em Delphi
   Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
   https://github.com/ImperiumDelphi
   https://imperiumdelphi.wordpress.com
   Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.MainFormImages;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Variants,
   System.Generics.Collections,
   System.IOUtils,
   System.NetEncoding,
   System.Skia,
   FMX.Types,
   FMX.Controls,
   FMX.Forms,
   FMX.Graphics,
   FMX.Dialogs,
   NeoUI.Layouts,
   NeoUI.CoreControl,
   NeoUI.CoreImage,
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

   TNeoProjectImageName = Record
      LName   : String;
      LBase64 : String;
      Class Function Create(aName, aBase64 : String) : TNeoProjectImageName; Static;
      Property PropName   : String Read LName   Write LName;
      Property PropBase64 : String Read LBase64 Write LBase64;
   End;

   TNeoProjectImages = Class(TNeoMainForm)
      Procedure ISMainFormCreate(Sender : TObject);
   Private
      FLayoutContainer     : TNeoLayout;
      FShowProjectImages   : TNeoRectangle;
      FAddProjectImages    : TNeoRectangle;
      FSearch              : TNeoEdit;
      FListImages          : TNeoDataCardList;
      FBtCancel            : TNeoTextButton;
      FBtRemove            : TNeoTextButton;
      FBtAdd               : TNeoTextButton;
      FBtDone              : TNeoTextButton;
      FSearchAdd           : TNeoEdit;
      FListImagesAdd       : TNeoDataCardList;
      FImagesPath          : TNeoEdit;
      FBtScan              : TNeoTextButton;
      FBtBack              : TNeoIconButton;
      FImagesList          : TNeoCollectionImages;
      FOk                  : Boolean;
      FSelectedIndex       : Integer;
      FLocalImages         : TList<TNeoProjectImageName>;
      FScanResults         : TDictionary<String, TNeoProjectImageName>;
      FBtImport            : TNeoTextButton;
      FBtSelectAllAdd      : TNeoTextButton;
      FBtClearSelectionAdd : TNeoTextButton;
      Procedure ListProjectImages;
      Procedure ShowAddImages;
      Procedure ShowAppImages;
      Procedure BtSelectAllAddClicked(Sender : TObject);
      Procedure BtClearSelectionAddClicked(Sender : TObject);
      Procedure SetImagesList      (Const aValue : TNeoCollectionImages);
      Procedure BtRemoveClicked    (Sender : TObject);
      Procedure BtAddClicked       (Sender : TObject);
      Procedure BtBackClicked      (Sender : TObject);
      Procedure BtCancelClicked    (Sender : TObject);
      Procedure BtDoneClicked      (Sender : TObject);
      Procedure BtScanClicked      (Sender : TObject);
      Procedure BtSelectDirClicked (Sender : TObject);
      Procedure BtImportClicked    (Sender : TObject);
      Procedure OnSearchChanged    (Sender : TObject);
      Procedure OnSearchAddChanged (Sender : TObject);
      Procedure FormShow           (Sender : TObject);
   Public
      Destructor Destroy; Override;
      Property ImagesList : TNeoCollectionImages Read FImagesList Write SetImagesList;
      Property Ok         : Boolean               Read FOk         Write FOk;
   End;

Var
   ISProjectImages : TNeoProjectImages;

Implementation

{$R *.fmx}

Uses
   NeoUI.Ani;

{ TNeoProjectImages }

Procedure TNeoProjectImages.ISMainFormCreate(Sender : TObject);
Begin
Inherited;
FImagesList        := TNeoCollectionImages.Create(Nil);
FLocalImages       := TList<TNeoProjectImageName>.Create;
FScanResults       := TDictionary<String, TNeoProjectImageName>.Create;
FOk                := False;
FSelectedIndex     := -1;
Width              := 1024;
Height             := 768;
Caption            := 'Project Images Manager';

FLayoutContainer := Widget.Layout.Simple
   .ClipChildren
   .Align.Center
   .Width(888)
   .Height(700) As TNeoLayout;

FShowProjectImages := Widget.Rectangle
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
   .Decoration.Prompt.Caption('Search images...').Done.Done
   .Align.Top
   .Margins(24, 12, 24, 12)
   .Height(46) As TNeoEdit;
FSearch.OnChange(OnSearchChanged);

FListImages := Widget.DataCardList
   .Spacing(8)
   .RegisterTemplate('CardImage',
      Widget.DataCard
         .AddFieldImage('Image')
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
         .Columns(4)
         .Height(200)
         .Background.Color(TAlphaColors.White).BorderNone.Done)
   .SelectionMulti
   .OnSelected(
      Procedure(aSender : TObject)
      Var
         i : Integer;
      Begin
      i := FListImages.SelectedCount;
      FBtRemove.Badge.Value(i).Done;
      End)
   .Background.Color(TAlphaColors.White).BorderNone.Done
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

FShowProjectImages.Children([
   Widget.Text()
      .Caption('Custom Project Images')
      .Text
         .Font.Size(22).Color(TAlphaColors.Black).Done
         .Align.HorizontalCenter
         .Align.VerticalCenter
         .Done
      .Align.Top
      .Height(57)
      .Margins(24, 24, 24, 0),
   FSearch,
   FListImages,
   FBtCancel,
   FBtRemove,
   FBtAdd,
   FBtDone
]);

FAddProjectImages := Widget.Rectangle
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
      Procedure(aSender : TObject)
      Begin
      FBtImport.Badge.Value(0).Done;
      FListImagesAdd.Clear;
      FScanResults.Clear;
      ShowAppImages;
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

FImagesPath := Widget.Edit
   .Prompt.Inside
   .Decoration.Prompt.Caption('Images directory path').Done.Done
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

FListImagesAdd := Widget.DataCardList
   .Spacing(8)
   .RegisterTemplate('CardImage',
      Widget.DataCard
         .AddFieldImage('Image')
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
         .Columns(4)
         .Height(200)
         .Background.Color(TAlphaColors.White).BorderNone.Done)
   .SelectionMulti
   .OnSelected(
      Procedure(aSender : TObject)
      Begin
      FBtImport.Badge.Value(FListImagesAdd.SelectedCount).Done;
      End)
   .Background.Color(TAlphaColors.White).BorderNone.Done
   .Align.Client
   .Margins(24, 12, 24, 72) As TNeoDataCardList;

FAddProjectImages
   .Children([
      Widget.Text
         .Caption('Add Images to Project')
         .Text
            .Font.Size(22).Color(TAlphaColors.Black).Done
            .Align.HorizontalCenter
            .Align.VerticalCenter
            .Done
         .Align.Top
         .Height(32)
         .Margins(24, 16, 24, 0)
         .Children([FBtBack, Widget.IconButton('Cancel')]),
      FImagesPath,
      FSearchAdd,
      FListImagesAdd,
      FBtSelectAllAdd,
      FBtClearSelectionAdd,
      FBtImport]);

FLayoutContainer.Children([
   FShowProjectImages,
   FAddProjectImages
]);

AddChild(FLayoutContainer);

OnShow := FormShow;
End;

Destructor TNeoProjectImages.Destroy;
Begin
FreeAndNil(FImagesList);
FreeAndNil(FLocalImages);
FreeAndNil(FScanResults);
Inherited;
End;

Procedure TNeoProjectImages.FormShow(Sender : TObject);
Begin
ListProjectImages;
End;

Procedure TNeoProjectImages.SetImagesList(Const aValue : TNeoCollectionImages);
Var
   i : Integer;
Begin
FImagesList.Assign(aValue);
FLocalImages.Clear;
For i := 0 To aValue.Count - 1 Do
   FLocalImages.Add(TNeoProjectImageName.Create(aValue.Items[i].PropName, aValue.Items[i].PropBase64));
End;

Procedure TNeoProjectImages.ListProjectImages;
Var
   i       : Integer;
   LName   : String;
   LBase64 : String;
   LSource : String;
Begin
FListImages.Search('');
FListImages.Clear;
FListImages.BeginUpdate;
For i := 0 To FLocalImages.Count - 1 Do
   Begin
   LName   := FLocalImages.Items[i].LName;
   LBase64 := FLocalImages.Items[i].LBase64.Replace(#13, '').Replace(#10, '').Replace(' ', '');
   NeoImages.AddImageFromBase64(LName, LBase64);
   If LBase64 <> '' Then
      LSource := 'b64:' + LBase64
   Else
      LSource := LName;
   FListImages.AddData('CardImage', [LSource, LName]);
   End;
FListImages.EndUpdate;
End;

Procedure TNeoProjectImages.OnSearchChanged(Sender : TObject);
Begin
FListImages.Search(FSearch.PropText);
End;

Procedure TNeoProjectImages.OnSearchAddChanged(Sender : TObject);
Begin
FListImagesAdd.Search(FSearchAdd.PropText);
End;

Procedure TNeoProjectImages.BtAddClicked(Sender : TObject);
Begin
ShowAddImages;
End;

Procedure TNeoProjectImages.BtBackClicked(Sender : TObject);
Begin
ShowAppImages;
End;

Procedure TNeoProjectImages.BtCancelClicked(Sender : TObject);
Begin
FOk := False;
Close;
End;

Procedure TNeoProjectImages.BtDoneClicked(Sender : TObject);
Var
   i     : Integer;
   LItem : TNeoImageItem;
Begin
FImagesList.Clear;
For i := 0 To FLocalImages.Count - 1 Do
   Begin
   LItem             := FImagesList.Add;
   LItem.PropName    := FLocalImages[i].LName;
   LItem.PropBase64  := FLocalImages[i].LBase64;
   End;
FOk := True;
Close;
End;

Procedure TNeoProjectImages.BtRemoveClicked(Sender : TObject);
Begin
If FListImages.SelectedCount = 0 Then
   Begin
   Dialogs.Message
      .Title.Text('Remove Images').Done
      .Message.Text('Please select the images you wish to remove.').Done
      .AddButton.Caption('OK').Done
      .Show;
   Exit;
   End;

Dialogs.Message
   .Title.Text('Remove Images').Done
   .Message.Text('Are you sure you want to remove the selected images?').Done
   .AddButton
      .Caption('Yes')
      .CloseDialogOnClick
      .OnClick(
         Procedure(aBtn : TObject)
         Var
            I, J  : Integer;
            LName : String;
         Begin
         FListImages.BeginUpdate;
         For I := FListImages.Count - 1 DownTo 0 Do
            Begin
            If FListImages.GetItem(I).Selected Then
               Begin
               LName := FListImages.GetItem(I).Values[1];
               For J := FLocalImages.Count - 1 DownTo 0 Do
                  Begin
                  If FLocalImages[J].LName = LName Then
                     Begin
                     FLocalImages.Delete(J);
                     Break;
                     End;
                  End;
               FListImages.RemoveItem(I);
               End;
            End;
         FListImages.EndUpdate;
         FBtRemove.Badge.Value(0).Done;
         End)
      .Done
   .AddButton
      .CloseDialogOnClick
      .Caption('No')
      .Done
   .Show;
End;

Procedure TNeoProjectImages.BtScanClicked(Sender : TObject);
Var
   LPath : String;
Begin
LPath := FImagesPath.PropText.Trim;
If LPath.IsEmpty Then
   Begin
   Dialogs.Message
      .Title.Text('Scan Directory').Done
      .Message.Text('Please enter the directory path containing the images.').Done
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

FScanResults.Clear;
FListImagesAdd.Clear;

Dialogs.Message('ScanProgress')
   .Wait.WaitType.Gear.WaitColor($FF606CFF).Done
   .Title.Text('Scanning Images').Done
   .Message.Text('Please wait while reading images from the directory.').Done
   .Persistent(True)
   .Cancelable(False)
   .FreeOnHide(True)
   .Show;

TNeoThreads.AddTask('ScanImagesTask',
   Procedure
   Var
      LSR      : TSearchRec;
      LName    : String;
      LBytes   : TBytes;
      LBase64  : String;
      LExt     : String;
      LExts    : TArray<String>;
      LEntry   : TNeoProjectImageName;
      LEnc     : TBase64Encoding;
   Begin
   LExts := TArray<String>.Create('*.png', '*.jpg', '*.jpeg', '*.webp');
   FListImagesAdd.BeginUpdate;
   Try
      For LExt In LExts Do
         Begin
         If FindFirst(LPath + LExt, faAnyFile, LSR) = 0 Then
            Begin
            Try
               Repeat
                  If (LSR.Attr And faDirectory) = 0 Then
                     Begin
                     LName   := ChangeFileExt(LSR.Name, '').ToLower;
                     LBytes  := TFile.ReadAllBytes(LPath + LSR.Name);
                     If Length(LBytes) > 0 Then
                        Begin
                        LEnc := TBase64Encoding.Create(0);
                        Try
                           LBase64 := LEnc.EncodeBytesToString(LBytes);
                        Finally
                           LEnc.Free;
                           End;
                        LEntry  := TNeoProjectImageName.Create(LName, LBase64);
                        FScanResults.AddOrSetValue(LName, LEntry);
                        NeoImages.AddImageFromBase64(LName, LBase64);
                        FListImagesAdd.AddData('CardImage', [LName, LName]);
                        End;
                     End;
               Until FindNext(LSR) <> 0;
            Finally
               FindClose(LSR);
               End;
            End;
         End;
   Finally
      Dialogs.Message('ScanProgress').Hide;
      FListImagesAdd.EndUpdate;
      End;
   End);
End;

Procedure TNeoProjectImages.BtSelectDirClicked(Sender : TObject);
Var
   LPath : String;
Begin
LPath := FImagesPath.PropText.Trim;
If SelectDirectory('Selecione a pasta com as imagens', '', LPath) Then
   FImagesPath.PropText := LPath;
End;

Procedure TNeoProjectImages.BtImportClicked(Sender : TObject);
Var
   I     : Integer;
   LName : String;
   LEntry: TNeoProjectImageName;
Begin
If FListImagesAdd.SelectedCount = 0 Then
   Begin
   Dialogs.Message
      .Title.Text('NeoUI Images import').Done
      .Message.Text('Please select the images you wish to import.').Done
      .AddButton.Caption('OK').Done
      .Show;
   Exit;
   End;
For I := 0 To FListImagesAdd.Count - 1 Do
   Begin
   If FListImagesAdd.GetItem(I).Selected Then
      Begin
      LName := FListImagesAdd.GetItem(I).Values[1];
      If FScanResults.TryGetValue(LName, LEntry) Then
         FLocalImages.Add(TNeoProjectImageName.Create(LName, LEntry.LBase64));
      End;
   End;
ListProjectImages;
ShowAppImages;
End;

Procedure TNeoProjectImages.BtSelectAllAddClicked(Sender : TObject);
Begin
FListImagesAdd.SelectAll;
End;

Procedure TNeoProjectImages.BtClearSelectionAddClicked(Sender : TObject);
Begin
FListImagesAdd.ClearSelections;
End;

Procedure TNeoProjectImages.ShowAddImages;
Begin
TNeoAnimator.MoveTo(FShowProjectImages, -908, 20, 0.3);
TNeoAnimator.MoveTo(FAddProjectImages, 20, 20, 0.3);
End;

Procedure TNeoProjectImages.ShowAppImages;
Begin
TNeoAnimator.MoveTo(FShowProjectImages, 20, 20, 0.3);
TNeoAnimator.MoveTo(FAddProjectImages, 908, 20, 0.3);
End;

{ TNeoProjectImageName }

Class Function TNeoProjectImageName.Create(aName, aBase64 : String) : TNeoProjectImageName;
Begin
Result.LName   := aName;
Result.LBase64 := aBase64;
End;

End.
