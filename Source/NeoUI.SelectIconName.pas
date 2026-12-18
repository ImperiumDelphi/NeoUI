Unit NeoUI.SelectIconName;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Variants,
   System.Generics.Collections,
   FMX.Types,
   FMX.Controls,
   FMX.Forms,
   FMX.Graphics,
   FMX.Dialogs,
   NeoUI.CoreIcon,
   NeoUI.DataCard,
   NeoUI.Objects,
   NeoUI.Shape,
   NeoUI.Path,
   NeoUI.Controls,
   NeoUI.SearchEdit,
   NeoUI.DataCardList,
   NeoUI.Edit,
   NeoUI.BaseButtons,
   NeoUI.Buttons,
   NeoUI.CoreControl;

Type
   TNeoSelectIconName = Class(TForm)
      Procedure FormCreate(Sender : TObject);
      Procedure FormShow(Sender : TObject);
      Procedure BtCloseClicked(Sender : TObject);
   Private
      Search     : TNeoSearchEdit;
      ListIcons  : TNeoDataCardList;
      BtClose    : TNeoTextButton;
      Background : TNeoRectangle;
      FIconList : TList<String>;
      FOk       : Boolean;
      FName     : String;
      Procedure ListAllIcons;
   Public
      Property Ok   : Boolean Read FOk   Write FOk;
      Property Name : String  Read FName Write FName;
   End;

Implementation

{$R *.fmx}

Procedure TNeoSelectIconName.FormCreate(Sender : TObject);
Begin
FIconList := ISIcons.GetIconNames;
FOk       := False;
FName     := '';

ListIcons
   .Columns(6)
   .Spacing(8)
   .RegisterTemplate('CardIcon',
      TNeoDataCard.Create
         .AddFieldIcon('Icon')
            .Align.Client
            .Margins(8)
            .Done
         .AddFieldText('Name')
            .Align.Bottom
            .Height(20)
            .HorzAlign.Center
            .FontSize(11)
            .Done
         .Height(70)
   )
   .OnCardClick(
      Procedure(aItem : TNeoDataItemRecord)
      Begin
      If Not aItem.IsNil Then
         Begin
         FName := aItem.Values[1];
         FOk   := True;
         Close;
         End;
      End);
End;

Procedure TNeoSelectIconName.FormShow(Sender : TObject);
Begin
ListAllIcons;
End;

Procedure TNeoSelectIconName.ListAllIcons;
Var
   i : Integer;
Begin
ListIcons.Clear;
For i := 0 To FIconList.Count - 1 Do
   Begin
   ListIcons.AddData('CardIcon', [FIconList[i], FIconList[i]]);
   End;
End;

Procedure TNeoSelectIconName.BtCloseClicked(Sender : TObject);
Begin
FOk   := False;
FName := '';
Close;
End;

End.
