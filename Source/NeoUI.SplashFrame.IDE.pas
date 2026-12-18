Unit NeoUI.SplashFrame.IDE;

Interface

Uses
   System.SysUtils, System.Classes, FMX.Types, FMX.Controls,
   NeoUI.Frame.IDE, NeoUI.SplashFrame, NeoUI.FrameBase;

Type
   TNeoIDESplashFrameLoadProgressEvent = Procedure(Sender: TObject; aFrame: TNeoSplashFrame; const aTotal, aCurrent: Integer) of object;
   TNeoIDESplashFrameEvent = Procedure(Sender: TObject; aFrame: TNeoSplashFrame) of object;

   TNeoIDESplashFrame = Class(TNeoIDEFrame)
   Private
      FOnLoadProgress : TNeoIDESplashFrameLoadProgressEvent;
      FOnCreateStart  : TNeoIDESplashFrameEvent;
      FOnCreateEnd    : TNeoIDESplashFrameEvent;
      FAutoStart      : Boolean;
      FCloseOnFinish  : Boolean;
      Procedure SplashFrameLoadProgress(Sender: TObject; const aTotal, aCurrent: Integer);
      Procedure SplashFrameCreateStart(Sender: TObject);
      Procedure SplashFrameCreateEnd(Sender: TObject);
      Procedure SetAutoStart(const aValue: Boolean);
      Procedure SetCloseOnFinish(const aValue: Boolean);
      Function  GetSplashFrame: TNeoSplashFrame;
   Protected
      Function CreateFrameBase: TNeoFrameBase; Override;
      Procedure Loaded; Override;
   Public
      Constructor Create(AOwner: TComponent); Override;
      Property SplashFrame: TNeoSplashFrame Read GetSplashFrame;
   Published
      Property AutoStart      : Boolean Read FAutoStart Write SetAutoStart Default True;
      Property CloseOnFinish  : Boolean Read FCloseOnFinish Write SetCloseOnFinish Default True;
      Property OnLoadProgress : TNeoIDESplashFrameLoadProgressEvent Read FOnLoadProgress Write FOnLoadProgress;
      Property OnCreateStart  : TNeoIDESplashFrameEvent Read FOnCreateStart Write FOnCreateStart;
      Property OnCreateEnd    : TNeoIDESplashFrameEvent Read FOnCreateEnd Write FOnCreateEnd;
   End;

Implementation

{ TNeoIDESplashFrame }

Constructor TNeoIDESplashFrame.Create(AOwner: TComponent);
Begin
FAutoStart     := True;
FCloseOnFinish := True;
Inherited;
End;

Function TNeoIDESplashFrame.CreateFrameBase: TNeoFrameBase;
Begin
Result := TNeoSplashFrame.Create;
End;

Function TNeoIDESplashFrame.GetSplashFrame: TNeoSplashFrame;
Begin
Result := FFrameBase As TNeoSplashFrame;
End;

Procedure TNeoIDESplashFrame.SetAutoStart(const aValue: Boolean);
Begin
FAutoStart := aValue;
If (FFrameBase <> Nil) And (FFrameBase Is TNeoSplashFrame) Then
   TNeoSplashFrame(FFrameBase).AutoStart := aValue;
End;

Procedure TNeoIDESplashFrame.SetCloseOnFinish(const aValue: Boolean);
Begin
FCloseOnFinish := aValue;
If (FFrameBase <> Nil) And (FFrameBase Is TNeoSplashFrame) Then
   TNeoSplashFrame(FFrameBase).CloseOnFinish := aValue;
End;

Procedure TNeoIDESplashFrame.Loaded;
Begin
If Not (csDesigning In ComponentState) And (FFrameBase Is TNeoSplashFrame) Then
   Begin
   TNeoSplashFrame(FFrameBase).AutoStart := FAutoStart;
   TNeoSplashFrame(FFrameBase).CloseOnFinish := FCloseOnFinish;
   End;
Inherited Loaded;
If Not (csDesigning In ComponentState) Then
   Begin
   If Assigned(FFrameBase) And (FFrameBase Is TNeoSplashFrame) Then
      Begin
      TNeoSplashFrame(FFrameBase).OnLoadProgress := SplashFrameLoadProgress;
      TNeoSplashFrame(FFrameBase).OnCreateStart := SplashFrameCreateStart;
      TNeoSplashFrame(FFrameBase).OnCreateEnd := SplashFrameCreateEnd;
      End;
   End;
End;

Procedure TNeoIDESplashFrame.SplashFrameLoadProgress(Sender: TObject; const aTotal, aCurrent: Integer);
Begin
If Assigned(FOnLoadProgress) Then
   FOnLoadProgress(Self, SplashFrame, aTotal, aCurrent);
End;

Procedure TNeoIDESplashFrame.SplashFrameCreateStart(Sender: TObject);
Begin
If Assigned(FOnCreateStart) Then
   FOnCreateStart(Self, SplashFrame);
End;

Procedure TNeoIDESplashFrame.SplashFrameCreateEnd(Sender: TObject);
Begin
If Assigned(FOnCreateEnd) Then
   FOnCreateEnd(Self, SplashFrame);
End;

Initialization
RegisterClass(TNeoIDESplashFrame);

Finalization
UnRegisterClass(TNeoIDESplashFrame);

End.
