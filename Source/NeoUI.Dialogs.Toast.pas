unit NeoUI.Dialogs.Toast;

interface

uses
   System.SysUtils,
   System.Classes,
   System.UITypes,
   System.Generics.Collections,
   System.Math,
   System.Types,
   FMX.Types,
   NeoUI.FrameManager,
   NeoUI.CoreControl,
   NeoUI.Ani,
   NeoUI.Interfaces,
   NeoUI.Theme;

type
   TNeoToastPosition = (Top, Bottom);

   { Configurações Globais }
   TNeoToastConfig = class
   private
      class var FDuration: Single;
      class var FPosition: TNeoToastPosition;
   public
      class constructor Create;
      class property Duration: Single           read FDuration write FDuration;
      class property Position: TNeoToastPosition read FPosition write FPosition;
   end;

   TNeoToastItem = class
   private
      FWidget      : TNeoCoreControl;
      FPosition    : TNeoToastPosition;
      FTargetY     : Single;
      FIsClosing   : Boolean;
      FDuration    : Single;
      FManager     : TObject;
      FAniMove     : Integer;
      FAniFade     : Integer;
      FAniTimer    : Integer;
      Procedure    AnimateTo(aY: Single);
      Procedure    FadeOut;
   public
      Constructor Create(aWidget: TNeoCoreControl; aPos: TNeoToastPosition; aDuration: Single; aManager: TObject);
      Destructor  Destroy; override;
      Procedure   Show;
      Property    Widget    : TNeoCoreControl   read FWidget;
      Property    TargetY   : Single           read FTargetY write FTargetY;
   end;

   TNeoToastManager = class
   private
      class var FInstance: TNeoToastManager;
      FTopStack    : TList<TNeoToastItem>;
      FBottomStack : TList<TNeoToastItem>;
      Procedure    UpdatePositions(aPos: TNeoToastPosition);
   public
      Constructor Create;
      Destructor  Destroy; override;
      class function Current: TNeoToastManager;
      Procedure    AddToast(aWidget: TNeoCoreControl; aPos: TNeoToastPosition; aDuration: Single);
      Procedure    RemoveItem(aItem: TNeoToastItem);
   end;

   { Builders }
   TNeoToast = class;

   TNeoToastConfigBuilder = class
   private
      FParent : TNeoToast;
   public
      Constructor Create(aParent: TNeoToast);
      Function Duration(aSeconds: Single): TNeoToastConfigBuilder;
      Function Top    : TNeoToastConfigBuilder;
      Function Bottom : TNeoToastConfigBuilder;
      Function Done   : TNeoToast;
   end;

   TNeoToast = class
   private
      FWidget : TNeoCoreControl;
   public
      class function Config : TNeoToastConfigBuilder;
      Function Dialog(aWidget: TNeoCoreControl): TNeoToast;
      Procedure Show;
   end;

implementation

{ TNeoToastConfig }

class constructor TNeoToastConfig.Create;
begin
FDuration := 3.0;
FPosition := TNeoToastPosition.Bottom;
end;

{ TNeoToastItem }

Constructor TNeoToastItem.Create(aWidget: TNeoCoreControl; aPos: TNeoToastPosition; aDuration: Single; aManager: TObject);
Begin
FWidget    := aWidget;
FPosition  := aPos;
FDuration  := aDuration;
FManager   := aManager;
FIsClosing := False;
FWidget.Opacity(0);
End;

Destructor TNeoToastItem.Destroy;
Begin
TNeoAnimator.CancelAnimation(FAniMove);
TNeoAnimator.CancelAnimation(FAniFade);
TNeoAnimator.CancelAnimation(FAniTimer);
FWidget.Free;
Inherited Destroy;
End;

Procedure TNeoToastItem.Show;
Begin
{ Animação de entrada }
FAniFade := TNeoAnimator.Setup
   .Duration(0.4)
   .AniType.EaseOut
   .Interpolation.Quartic
   .AnimateFloat(Procedure(aIdx: Integer; aV: Single)
      Begin
      FWidget.Opacity(aV);
      End)
   .Start;

{ Timer de exibição usando Animator }
FAniTimer := TNeoAnimator.Setup
   .Duration(FDuration)
   .OnFinish(Procedure
      Begin
      FadeOut;
      End)
   .Start;
End;

Procedure TNeoToastItem.AnimateTo(aY: Single);
Var
   LStart : Single;
Begin
If FIsClosing Then Exit;
LStart := FWidget.PropY;
FAniMove := TNeoAnimator.Setup
   .Duration(0.5)
   .AniType.EaseOut
   .Interpolation.Quartic
   .AnimateFloat(Procedure(aIdx: Integer; aV: Single)
      Begin
      FWidget.Y(LStart + (aY - LStart) * aV);
      End)
   .Start;
End;

Procedure TNeoToastItem.FadeOut;
Begin
If FIsClosing Then Exit;
FIsClosing := True;
FAniFade := TNeoAnimator.Setup
   .Duration(0.4)
   .AniType.EaseIn
   .Interpolation.Quartic
   .OnFinish(Procedure
      Begin
      TNeoToastManager(FManager).RemoveItem(Self);
      End)
   .AnimateFloat(Procedure(aIdx: Integer; aV: Single)
      Begin
      FWidget.Opacity(1 - aV);
      End)
   .Start;
End;

{ TNeoToastManager }

Constructor TNeoToastManager.Create;
Begin
Inherited Create;
FTopStack    := TList<TNeoToastItem>.Create;
FBottomStack := TList<TNeoToastItem>.Create;
End;

Destructor TNeoToastManager.Destroy;
Begin
FTopStack.Free;
FBottomStack.Free;
Inherited Destroy;
End;

Class Function TNeoToastManager.Current: TNeoToastManager;
Begin
If Not Assigned(FInstance) Then FInstance := TNeoToastManager.Create;
Result := FInstance;
End;

Procedure TNeoToastManager.AddToast(aWidget: TNeoCoreControl; aPos: TNeoToastPosition; aDuration: Single);
Var
   LItem      : TNeoToastItem;
   LContainer : TNeoCoreControl;
   LWidth     : Single;
Begin
LContainer := GFrameManager.MainContainer;
If LContainer = Nil Then Exit;

LItem := TNeoToastItem.Create(aWidget, aPos, aDuration, Self);

{ Configuração de largura e alinhamento inicial }
LWidth := LContainer.PropWidth * 0.8;
aWidget
   .Width(LWidth)
   .X((LContainer.PropWidth - LWidth) / 2);

If aPos = TNeoToastPosition.Top Then
   Begin
   aWidget.Y(-aWidget.PropHeight); // Começa fora da tela
   FTopStack.Insert(0, LItem);
   End
Else
   Begin
   aWidget.Y(LContainer.PropHeight); // Começa fora da tela
   FBottomStack.Insert(0, LItem);
   End;

LContainer.Child(aWidget);
UpdatePositions(aPos);
LItem.Show;
End;

Procedure TNeoToastManager.RemoveItem(aItem: TNeoToastItem);
Var
   LPos : TNeoToastPosition;
Begin
LPos := aItem.FPosition;
If LPos = TNeoToastPosition.Top Then
   FTopStack.Remove(aItem)
Else
   FBottomStack.Remove(aItem);
   
aItem.Free;
End;

Procedure TNeoToastManager.UpdatePositions(aPos: TNeoToastPosition);
Var
   LStack     : TList<TNeoToastItem>;
   LI         : Integer;
   LCurrentY  : Single;
   LContainer : TNeoCoreControl;
   LSpacing   : Single;
Begin
LContainer := GFrameManager.MainContainer;
If LContainer = Nil Then Exit;

LSpacing := 12;

If aPos = TNeoToastPosition.Top Then
   Begin
   LStack    := FTopStack;
   LCurrentY := 24; // Margem topo
   For LI := 0 To LStack.Count - 1 Do
      Begin
      LStack[LI].AnimateTo(LCurrentY);
      LCurrentY := LCurrentY + LStack[LI].Widget.PropHeight + LSpacing;
      End;
   End
Else
   Begin
   LStack    := FBottomStack;
   LCurrentY := LContainer.PropHeight - 24; // Margem base inicial
   For LI := 0 To LStack.Count - 1 Do
      Begin
      { No bottom, o Y do item é LCurrentY - Height }
      LStack[LI].AnimateTo(LCurrentY - LStack[LI].Widget.PropHeight);
      LCurrentY := LCurrentY - LStack[LI].Widget.PropHeight - LSpacing;
      End;
   End;
End;

{ TNeoToastConfigBuilder }

Constructor TNeoToastConfigBuilder.Create(aParent: TNeoToast);
Begin
FParent := aParent;
End;

Function TNeoToastConfigBuilder.Duration(aSeconds: Single): TNeoToastConfigBuilder;
Begin
TNeoToastConfig.Duration := aSeconds;
Result := Self;
End;

Function TNeoToastConfigBuilder.Top: TNeoToastConfigBuilder;
Begin
TNeoToastConfig.Position := TNeoToastPosition.Top;
Result := Self;
End;

Function TNeoToastConfigBuilder.Bottom: TNeoToastConfigBuilder;
Begin
TNeoToastConfig.Position := TNeoToastPosition.Bottom;
Result := Self;
End;

Function TNeoToastConfigBuilder.Done: TNeoToast;
Begin
Result := FParent;
Self.Free;
End;

{ TNeoToast }

Class Function TNeoToast.Config: TNeoToastConfigBuilder;
Begin
Result := TNeoToastConfigBuilder.Create(TNeoToast.Create);
End;

Function TNeoToast.Dialog(aWidget: TNeoCoreControl): TNeoToast;
Begin
FWidget := aWidget;
Result  := Self;
End;

Procedure TNeoToast.Show;
Begin
If Assigned(FWidget) Then
   TNeoToastManager.Current.AddToast(FWidget, TNeoToastConfig.Position, TNeoToastConfig.Duration);
Free; // O Builder morre após o Show, o Manager assume
End;

Initialization

Finalization
If Assigned(TNeoToastManager.FInstance) Then TNeoToastManager.FInstance.Free;

end.
