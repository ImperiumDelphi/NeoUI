Unit NeoUI.NaviBarFrame.IDE;

Interface

Uses
   System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math, System.Rtti,
   System.Skia,
   FMX.Types, FMX.Controls, FMX.Graphics, FMX.Forms,
   NeoUI.Interfaces, NeoUI.Text, NeoUI.Theme, NeoUI.Frame.IDE, NeoUI.NaviBarFrame, NeoUI.FrameBase;

Type
   TNeoIDENaviBarButtonItem = Class(TCollectionItem)
   Private
      FIconName  : String;
      FIconSize  : Single;
      FTextValue : String;
      FFrameName : String;
      FTextBadge : String;
      Procedure SetIconSize(Const aValue : Single);
      Function  GetBadge: String;
      Procedure SetBadge(Const aValue : String);
   Published
      Property IconName  : String Read FIconName  Write FIconName;
      Property IconSize  : Single Read FIconSize  Write SetIconSize;
      Property TextValue : String Read FTextValue Write FTextValue;
      Property FrameName : String Read FFrameName Write FFrameName;
      Property TextBadge : String Read FTextBadge Write FTextBadge;
      { Alias de compatibilidade com FMXs existentes que salvaram 'Badge' }
      Property Badge     : String Read GetBadge   Write SetBadge;
   End;

   TNeoIDENaviBarButtons = Class(TCollection)
   Private
      Function  GetItem(Index: Integer): TNeoIDENaviBarButtonItem;
      Procedure SetItem(Index: Integer; Const Value : TNeoIDENaviBarButtonItem);
   Public
      Constructor Create;
      Property Items[Index: Integer]: TNeoIDENaviBarButtonItem Read GetItem Write SetItem; Default;
   End;

   TNeoIDENaviBarFrame = Class(TNeoIDEFrame)
   Private
      FRole            : TNeoRole;
      FPosition        : TNeoNaviBarFramePosition;
      FFloatingButtons : Boolean;
      FStartIndex      : Integer;
      FNaviBarButtons  : TNeoIDENaviBarButtons;
      FOnChange        : TNotifyEvent;
      Procedure SetRole    (Const aValue : TNeoRole);
      Procedure SetPosition(Const aValue : TNeoNaviBarFramePosition);
   Protected
      Function  CreateFrameBase: TNeoFrameBase; Override;
      Procedure Loaded; Override;
   Public
      Constructor Create(AOwner: TComponent); Override;
      Destructor  Destroy; Override;
   Published
      Property Role            : TNeoRole                 Read FRole            Write SetRole            Default TNeoRole.nrPrimary;
      Property Position        : TNeoNaviBarFramePosition Read FPosition        Write SetPosition        Default TNeoNaviBarFramePosition.Bottom;
      Property FloatingButtons : Boolean                  Read FFloatingButtons Write FFloatingButtons Default False;
      Property StartIndex      : Integer                  Read FStartIndex      Write FStartIndex      Default 0;
      Property NaviBarButtons  : TNeoIDENaviBarButtons    Read FNaviBarButtons  Write FNaviBarButtons;
      Property OnChange        : TNotifyEvent            Read FOnChange        Write FOnChange;
   End;

Implementation

{ TNeoIDENaviBarButtonItem }

Procedure TNeoIDENaviBarButtonItem.SetIconSize(Const aValue : Single);
Var
   LVal : Single;
Begin
LVal := aValue;
If LVal > 1.0 Then
   LVal := LVal / 100.0;
LVal := EnsureRange(LVal, 0.0, 1.0);
FIconSize := LVal;
End;

Function TNeoIDENaviBarButtonItem.GetBadge: String;
Begin
Result := FTextBadge;
End;

Procedure TNeoIDENaviBarButtonItem.SetBadge(Const aValue : String);
Begin
FTextBadge := aValue;
End;

{ TNeoIDENaviBarButtons }

Constructor TNeoIDENaviBarButtons.Create;
Begin
Inherited Create(TNeoIDENaviBarButtonItem);
End;

Function TNeoIDENaviBarButtons.GetItem(Index: Integer): TNeoIDENaviBarButtonItem;
Begin
Result := TNeoIDENaviBarButtonItem(Inherited GetItem(Index));
End;

Procedure TNeoIDENaviBarButtons.SetItem(Index: Integer; Const Value : TNeoIDENaviBarButtonItem);
Begin
Inherited SetItem(Index, Value);
End;

{ TNeoIDENaviBarFrame }

Constructor TNeoIDENaviBarFrame.Create(AOwner: TComponent);
Begin
FNaviBarButtons  := TNeoIDENaviBarButtons.Create;
FRole            := TNeoRole.nrPrimary;
FPosition        := TNeoNaviBarFramePosition.Bottom;
FFloatingButtons := False;
FStartIndex      := 0;
Inherited Create(AOwner);
End;

Destructor TNeoIDENaviBarFrame.Destroy;
Begin
FNaviBarButtons.Free;
Inherited Destroy;
End;

Function TNeoIDENaviBarFrame.CreateFrameBase: TNeoFrameBase;
Begin
Result := TNeoNaviBarFrame.Create;
End;

Procedure TNeoIDENaviBarFrame.SetRole(Const aValue : TNeoRole);
Begin
If FRole <> aValue Then
   Begin
   FRole := aValue;
   If (FFrameBase <> Nil) And (FFrameBase Is TNeoNaviBarFrame) Then
      TNeoNaviBarFrame(FFrameBase).PropNaviBar.SetRole(FRole);
   End;
End;

Procedure TNeoIDENaviBarFrame.SetPosition(Const aValue : TNeoNaviBarFramePosition);
Begin
FPosition := aValue;
End;

Procedure TNeoIDENaviBarFrame.Loaded;
Var
   LBase    : TNeoNaviBarFrame;
   LBuilder : TNeoNaviBarFrameBuilder;
   LNaviBld : TNeoNaviBarFrameWidgetBuilder;
   LIconBld : TNeoNaviBarFrameBtnIconBuilder;
   LText    : TNeoNaviBarFrameBtnTextBuilder;
   LBtn     : TNeoNaviBarFrameButtonBuilder;
   LBadge   : TNeoNaviBarFrameBtnBadgeBuilder;
   I        : Integer;
   LButton  : TNeoIDENaviBarButtonItem;
Begin
Inherited Loaded;
If csDesigning In ComponentState Then
   Exit;

LBase := FFrameBase As TNeoNaviBarFrame;
LBase.PropNaviBar.SetRole(FRole);

LBuilder := LBase.BeginConfig;
LBuilder
   .StartIndex(FStartIndex)
   .FloatingButtons(FFloatingButtons)
   .OnChange(
      Procedure(aIndex: Integer)
      Begin
      If Assigned(FOnChange) Then FOnChange(Self);
      End);

If FPosition = TNeoNaviBarFramePosition.Top Then
   LBuilder.Top
Else
   LBuilder.Bottom;

LNaviBld := LBuilder.NaviBar;

If FNaviBarButtons.Count > 0 Then
   Begin
   For I := 0 To FNaviBarButtons.Count - 1 Do
      Begin
      LButton := FNaviBarButtons[I];

      LIconBld := LNaviBld.AddButton
         .Icon
            .Name(LButton.IconName);

      If LButton.IconSize > 0 Then
         LIconBld.Size(LButton.IconSize);

      LText := LIconBld.Done
         .Text
            .Value(LButton.TextValue);

      LBtn := LText.Done;

      If LButton.TextBadge <> '' Then
         Begin
         LBadge := LBtn.Badge
            .Value(LButton.TextBadge);
         LBtn := LBadge.Done;
         End;

      LBtn
         .Frame(LButton.FrameName)
         .Done;
      End;
   End;

LNaviBld.Done.Done;

LBase.PropNaviBar.SetRole(FRole);
LBase.PropNaviBar.ApplyThemeColors;
LBase.DoAlign;
End;

End.
