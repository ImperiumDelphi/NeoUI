unit NeoUI.Form;



interface



uses
   System.Types, System.UITypes, System.Classes, System.SysUtils,
   {$IFDEF MSWINDOWS} Winapi.Windows, Winapi.Messages, FMX.Platform.Win, {$ENDIF}
   System.Generics.Collections,
   System.Messaging,
   FMX.Controls, FMX.Layouts, FMX.Gestures,
   FMX.Types, FMX.Forms, FMX.Graphics, System.Skia, FMX.Skia,
   FMX.Platform,
   {$IFDEF ANDROID}
   NeoUI.Overlay.Android,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.Helpers,
   Androidapi.Log,
   {$ENDIF}
   {$IFDEF IOS}
   iOSapi.UIKit,
   NeoUI.Overlay.iOS,
   {$ENDIF}



   FMX.Dialogs,





   NeoUI.Assets,
   NeoUI.Interfaces,
   NeoUI.VSync,
   NeoUI.TouchManager,
   NeoUI.CoreControl;



type
   {$IFDEF MSWINDOWS}
   TNeoOverlayBase = TCommonCustomForm;
   TNeoOverlayForm = class(TNeoOverlayBase, IScene)
   {$ELSE}
   TNeoOverlayBase = TLayout;
   TNeoOverlayForm = class(TNeoOverlayBase)
   {$ENDIF}
   Private
      FCanvas      : TCanvas;
      FClipBuilder : ISkPathBuilder;
      Procedure InternalDraw(const aCanvas : ISkCanvas; const aScale : Single);
      { IScene }
      Function  GetCanvas               : TCanvas;
      Function  GetUpdateRectsCount     : Integer;
      Function  GetUpdateRect           (const aIndex : Integer) : TRectF;
      Function  GetObject               : TFmxObject;
      Function  GetSceneScale           : Single;
      Function  LocalToScreen           (const aScenePoint : TPointF) : TPointF;
      Function  ScreenToLocal           (const aScreenPoint : TPointF) : TPointF;
      Procedure AddUpdateRect           (const aR : TRectF);
      Procedure ChangeScrollingState    (const aControl : TControl; const aActive : Boolean);
      Procedure DisableUpdating;
      Procedure EnableUpdating;
   protected
      {$IFDEF MSWINDOWS}
      Procedure CreateHandle; override;
      Procedure ResizeHandle; override;
      Procedure DestroyHandle; override;
      Procedure RecreateCanvas;
      Procedure PaintRects(const aUpdateRects : array of TRectF); override;
      {$ENDIF}
      {$IF Defined(ANDROID) Or Defined(iOS)}
      Procedure Paint; override;
   private
      {$IFDEF ANDROID}
      FNativeOverlay : TNeoNativeOverlay;
      {$ENDIF}
      {$IFDEF IOS}
      FNativeOverlay : TNeoiOSOverlay;
      {$ENDIF}
   protected
      {$IFDEF IOS}
      Procedure Resize; override;
      {$ENDIF}
   public
      Constructor Create(AOwner: TComponent); override;
      Destructor  Destroy; override;
      Procedure   DoNativeRender;       { Chamado pelo VSync a cada frame }
      {$IFDEF IOS}
      Procedure   NotifyNativeResize;   { Chamado quando o form muda de tamanho }
      {$ENDIF}
      {$ENDIF}
      {$IFDEF MSWINDOWS}
   public



//      Constructor CreateNew(AOwner: TComponent; Dummy: NativeInt = 0); override;
      Property Canvas : TCanvas Read GetCanvas;
      {$ENDIF}
   end;



   TNeoFormContainer = Class(TNeoCoreControl, INeoFormContainer)
   public
      //Procedure PaintBackground(const aCanvas: ISkCanvas); override;
   End;





   TNeoCustomForm = class(TCommonCustomForm, INeoForm, INeoVSync, INeoControlParent, IScene)
   private
      FRender          : TNeoCoreRender;
      FCanvas          : TCanvas;
      FIsDirty         : Boolean;
      FOverlayForm     : TNeoOverlayForm;
      FChildren        : TList<TObject>;
      FFill            : TBrush;
      FPreviousWidth   : Single;
      FPreviousHeight  : Single;
      FScale           : Single;
      FClipBuilder     : ISkPathBuilder;
      { Controle de Clicks }
      FStatusBarColor  : TAlphaColor;
      FNaviBarColor    : TAlphaColor;
      FKeepScreenOn        : Boolean;
      FRuntimeInitialized  : Boolean;
      FMessageSubscription : Integer;  // Handle de subscri��o ao TApplicationEventMessage
      {$If Defined(Android) Or Defined(iOS)}
      FStatusBarHeight : Single;
      FNaviBarheight   : Single;
      FStatusBarRect   : TRectF;
      FNaviBarRect     : TRectF;
      {$EndIf}



      Procedure DoAlign;
      Procedure SetFill         (const aValue : TBrush);
      Procedure FillChanged     (aSender : TObject);
      Procedure SetStatusBarColor(const aValue : TAlphaColor);
      Procedure SetNaviBarColor  (const aValue : TAlphaColor);
      Procedure SetKeepScreenOn  (const aValue : Boolean);
      Procedure ApplyKeepScreenOn;
      Function  FindObjectAtPoint(const aControl : TNeoCoreControl; const aPoint : TPointF; Out aLocalHit : TPointF) : TNeoCoreControl;
      Procedure SincronizarOverlay;
      { IScene }
      Function  GetCanvas           : TCanvas;
      Function  GetUpdateRectsCount : Integer;
      Function  GetObject           : TFmxObject;
      Function  GetSceneScale       : Single;
      Function  GetRender           : TObject;
      Function  GetUpdateRect        (const aIndex : Integer) : TRectF;
      Function  LocalToScreen        (const aScenePoint : TPointF) : TPointF;
      Function  ScreenToLocal        (const aScreenPoint : TPointF) : TPointF;
      Procedure AddUpdateRect        (const aR : TRectF);
      Procedure ChangeScrollingState (const aControl : TControl; const aActive : Boolean);
      Procedure DisableUpdating;
      Procedure EnableUpdating;
   protected
      FContainer       : TNeoFormContainer;
      Function  ObjectAtPoint    (const aPoint : TPointF; Out aLocalHit : TPointF) : TNeoCoreControl; Reintroduce;
      { INeoVSync }
      Procedure VSync(const aTime, aDeltaTime : Double); virtual;



      { Eventos de Janela }
      Procedure DoShow; override;
      Procedure DoClose(var aAction : TCloseAction); override;
      Procedure Resize; override;
      Procedure CreateHandle; override;
      Procedure ResizeHandle; override;
      Procedure DestroyHandle; override;
      Procedure RecreateCanvas;
      procedure CMGesture(var aEventInfo : TGestureEventInfo); override;
      Procedure PaintRects(const aUpdateRects : array of TRectF); override;
      Procedure InitializeInternal; Virtual;
      {$IF defined(Android) or Defined(iOS)}
      procedure RotationTest;
      {$EndIf}



   public
      Constructor Create(aOwner : TComponent); Override;
      Constructor CreateNew(aOwner : TComponent; Dummy : NativeInt = 0); Override;
      Destructor  Destroy; Override;
      Procedure Show; Reintroduce; Virtual;
      procedure SetBoundsF(const ALeft, ATop, AWidth, AHeight: Single); Override;
      Procedure MouseDown        (aButton : TMouseButton; aShift : TShiftState; aX, aY : Single); override;
      Procedure MouseMove        (aShift : TShiftState; aX, aY : Single); override;
      Procedure MouseLeave; override;
      Procedure MouseUp          (aButton : TMouseButton; aShift : TShiftState; aX, aY : Single; aDoClick : Boolean = True); override;
      Procedure KeyDown          (var Key : Word; var KeyChar : WideChar; Shift : TShiftState); override;
      Procedure KeyUp            (var Key : Word; var KeyChar : WideChar; Shift : TShiftState); override;
      { INeoControlParent }
      Procedure AddChild         (const aChild  : TObject);
      Procedure RemoveChild      (const aChild  : TObject);
      Procedure InvalidateControl;
      Function  NeedsRedraw : Boolean;
      Procedure Invalidate       (Const aSender : TObject);
      {$IF Defined(ANDROID) or Defined(IOS)}
      Procedure FlushNativeOverlayRender;
      {$ENDIF}
      Procedure AddControl       (const aControl : TNeoCoreControl);
      Procedure RemoveControl    (const aControl : TNeoCoreControl);
      Procedure AddOverlay       (const aControl : TNeoCoreControl);
      Procedure RemoveOverlay    (const aControl : TNeoCoreControl);
      Procedure LoadFromResource (const aResourceName : String);
      { Fluent API }
      Function Child    (aChild            : TObject)              : TNeoCustomForm;
      Function Children (Const aChildren   : Array Of TObject)     : TNeoCustomForm;
      { Busca por nome na �rvore de controles do Form }
      Function FindByName    (Const aName : String) : TNeoCoreControl;    Overload;
      Function FindByName<T : TNeoCoreControl>(Const aName : String) : T; Overload;
      Property  IsDirty        : Boolean       Read FIsDirty;
      Property  CoreRender     : TNeoCoreRender Read FRender;
      Property  Canvas         : TCanvas       Read GetCanvas;
      Property  Fill           : TBrush        Read FFill           Write SetFill;
      Property  StatusBarColor : TAlphaColor   Read FStatusBarColor Write SetStatusBarColor;
      Property  NaviBarColor   : TAlphaColor   Read FNaviBarColor   Write SetNaviBarColor;
      Property  KeepScreenOn   : Boolean       Read FKeepScreenOn   Write SetKeepScreenOn;
      Function  GetStatusBarHeight : Single;
      Function  GetNaviBarHeight   : Single;
   end;



implementation



uses
   System.Diagnostics,
   System.Math,
   NeoUI.Ani,
   NeoUI.CoreImage,
   NeoUI.Threads
   {$IF Defined(ANDROID) or Defined(IOS)}
   , NeoUI.NativeLayer
   {$ENDIF}
   ;



{ TNeoFormContainer }



//procedure TNeoFormContainer.PaintBackground(const aCanvas: ISkCanvas);
//var
//   LPaint: ISkPaint;
//begin
//   inherited;
//   LPaint := TSkPaint.Create;
//   LPaint.Style := TSkPaintStyle.Stroke;
//   LPaint.StrokeWidth := 2;
//   LPaint.Color := TAlphaColors.Black;
//   aCanvas.DrawRect(GetLocalRect, LPaint);
//end;



{ TNeoCustomForm }



Constructor TNeoCustomForm.Create(aOwner : TComponent);
Begin
{ Pre-instancia��o para streaming do .fmx }
FStatusBarColor := TAlphaColors.White;
FNaviBarColor   := TAlphaColors.White;
FKeepScreenOn   := False;
FChildren       := TList<TObject>.Create;
FFill           := TBrush.Create(TBrushKind.Solid, TAlphaColors.White);
FClipBuilder    := TSkPathBuilder.Create;
Inherited Create(aOwner);
InitializeInternal;
End;



Constructor TNeoCustomForm.CreateNew(aOwner : TComponent; Dummy : NativeInt);
Begin
{ Pre-instancia��o para streaming }
FStatusBarColor := TAlphaColors.White;
FNaviBarColor   := TAlphaColors.White;
FKeepScreenOn   := False;
FChildren       := TList<TObject>.Create;
FFill           := TBrush.Create(TBrushKind.Solid, TAlphaColors.White);
FClipBuilder    := TSkPathBuilder.Create;
Inherited CreateNew(aOwner, Dummy);
InitializeInternal;
End;



Procedure TNeoCustomForm.InitializeInternal;
Begin
FRender                  := TNeoCoreRender.Create;
FIsDirty                 := True;
FRuntimeInitialized      := False;
FMessageSubscription     := 0;
If Not (csDesigning In ComponentState) Then
   TNeoCoreControl.AppScene := Self as IScene; // Registro Singleton Global
FContainer               := TNeoFormContainer.Create;
FContainer.RenderContext := FRender;
FFill.OnChanged          := FillChanged;
FScale                   := Screen.Displays[0].Scale;
FContainer
   .Align.Client
   .Name('FormContainer');
Child(FContainer);
{$IFDEF MSWINDOWS}
{ No Windows, renderizamos direto no Form para performance em 4K }
FOverlayForm := Nil;
{$ENDIF}
{$IFDEF ANDROID}
TAndroidHelper.Activity.getWindow.ClearFlags(TJWindowManager_LayoutParams.JavaClass.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS);
TAndroidHelper.Activity.getWindow.AddFlags  (TJWindowManager_LayoutParams.JavaClass.FLAG_LAYOUT_NO_LIMITS);
TAndroidHelper.Activity.getWindow.AddFlags  (TJWindowManager_LayoutParams.JavaClass.FLAG_LAYOUT_IN_SCREEN);
{$ENDIF}
{$If Defined(Android) Or Defined(iOS)}
FOverlayForm         := TNeoOverlayForm.Create(Self);
FOverlayForm.Parent  := Self;
FOverlayForm.Align   := TAlignLayout.Contents;
FOverlayForm.HitTest := False;
FStatusBarHeight     := GetStatusBarHeight;
FNaviBarheight       := GetNaviBarHeight;
{$ENDIF}
Top                  := 0;
Left                 := 0;
Touch.InteractiveGestures := [TInteractiveGesture.Pan, TInteractiveGesture.Zoom];
If Not (csDesigning In ComponentState) Then
   Begin
   FRuntimeInitialized := True;
   TNeoVSyncManager.GetInstance.SetRenderer(Self);
   { Escuta eventos de ciclo de vida do app para pausar/resumir o VSync }
   FMessageSubscription := TMessageManager.DefaultManager.SubscribeToMessage(
      TApplicationEventMessage,
      Procedure(const aSender : TObject; const aMessage : TMessage)
      Var
         LEvt : TApplicationEventMessage;
      Begin
      LEvt := TApplicationEventMessage(aMessage);
      Case LEvt.Value.Event of
         TApplicationEvent.WillBecomeInactive,
         TApplicationEvent.EnteredBackground : TNeoVSyncManager.GetInstance.Pause;
         TApplicationEvent.BecameActive      : TNeoVSyncManager.GetInstance.Resume;
         End;
      { Repasse de Ciclo de Vida para Nativos }
      NeoUI.TouchManager.TouchManager.BroadcastAppEvent(LEvt.Value.Event);
      Invalidate(Nil);
      End);
   End;
End;

Destructor TNeoCustomForm.Destroy;
Var
   LControlObj : TObject;
Begin
If FRuntimeInitialized And (Not (csDesigning In ComponentState)) Then
   Begin
   TNeoImages.PrepareShutdown;
   TNeoThreads.PrepareShutdown;
   End;
If (TNeoCoreControl.AppScene <> Nil) And (TNeoCoreControl.AppScene.GetObject = Self) Then
   TNeoCoreControl.AppScene := Nil;
If FMessageSubscription <> 0 Then
   Begin
   TMessageManager.DefaultManager.Unsubscribe(TApplicationEventMessage, FMessageSubscription);
   FMessageSubscription := 0;
   End;
If FRuntimeInitialized Then
   Begin
   TNeoVSyncManager.GetInstance.RemoveRenderer(Self);
   If Not (csDesigning In ComponentState) Then
      Begin
      TNeoAnimator.FreeAllAnimations;
      TNeoVSyncManager.GetInstance.Pause;
      TNeoVSyncManager.GetInstance.FlushPendingTasks;
      End;
   End;
While FChildren.Count > 0 Do
   Begin
   LControlObj := FChildren.Last;
   FChildren.Remove(LControlObj);
   FreeAndNil(LControlObj);
   End;
FreeAndNil(FChildren);
FreeAndNil(FFill);
If FOverlayForm <> Nil Then
   Begin
   {$IFDEF MSWINDOWS}
   FOverlayForm.Close;
   {$ENDIF}
   FreeAndNil(FOverlayForm);
   End;
FreeAndNil(FRender);
Inherited;
End;



Function TNeoCustomForm.Child(aChild: TObject): TNeoCustomForm;
Begin
If Assigned(aChild) And (aChild Is TNeoCoreControl) Then
   AddChild(aChild);
Result := Self;
End;



Function TNeoCustomForm.Children(Const aChildren : Array Of TObject) : TNeoCustomForm;
Var
   LItem : TObject;
Begin
For LItem In aChildren Do
   Child(LItem);
Result := Self;
End;



Function TNeoCustomForm.FindByName(Const aName : String) : TNeoCoreControl;
Var
   LChildObj : TObject;
   LCtrl     : TNeoCoreControl;
   LResult   : TNeoCoreControl;
Begin
Result := Nil;
For LChildObj In FChildren Do
   Begin
   If Not (LChildObj Is TNeoCoreControl) Then Continue;
   LCtrl := TNeoCoreControl(LChildObj);
   If LCtrl.PropName = aName Then
      Exit(LCtrl);
   LResult := LCtrl.FindByName(aName);
   If LResult <> Nil Then
      Exit(LResult);
   End;
End;



Function TNeoCustomForm.FindByName<T>(Const aName : String) : T;
Var
   LFound : TNeoCoreControl;
Begin
Result := Nil;
LFound := FindByName(aName);
If (LFound <> Nil) And (LFound Is T) Then
   Result := T(LFound);
End;



Procedure TNeoCustomForm.DoShow;
Begin
Inherited;
ApplyKeepScreenOn;
End;



Procedure TNeoCustomForm.DoClose(var aAction : TCloseAction);
Begin
Inherited;
{$IFDEF MSWINDOWS}
If FOverlayForm <> Nil Then FOverlayForm.Close;
{$ENDIF}
End;



procedure TNeoCustomForm.Show;
begin
SincronizarOverlay;
{$IFDEF MSWINDOWS}
If FOverlayForm <> Nil Then FOverlayForm.Show;
{$ELSE}
If FOverlayForm <> Nil Then FOverlayForm.Visible := True;
{$ENDIF}
{$IF defined(Android) or Defined(iOS)}
RotationTest;
{$EndIf}
Inherited Show;
end;



Procedure TNeoCustomForm.Resize;
Begin
Inherited;
{$IFDEF IOS}
FScale := Screen.Displays[0].scale;
{$ELSE}
If Screen.DisplayCount > 0 Then
   Begin
   {$IFDEF ANDROID}
   FScale := Screen.Displays[0].Scale;
   {$ELSE}
   FScale := Screen.DisplayFromForm(Self).Scale;
   {$ENDIF}
   End;
{$ENDIF}
{$IF defined(Android) or Defined(iOS)}
RotationTest;
{$EndIf}
If FOverlayForm <> Nil Then
   SincronizarOverlay;
DoAlign;
Invalidate(Nil);
End;



{$IF defined(Android) or Defined(iOS)}
procedure TNeoCustomForm.RotationTest;
Var
   {$IFDEF ANDROID}
   LDisplay  : JDisplay;
   {$ENDIF}
   LRotation : Integer;
   LWidth    : Single;
   LHeight   : Single;
Begin
LRotation := 0;
FContainer.Margins(0);
{$IFDEF ANDROID}
LDisplay := TAndroidHelper.Activity.getWindowManager.getDefaultDisplay;
If Assigned(LDisplay) Then LRotation := LDisplay.getRotation;
{$EndIf}
{$IFDEF IOS}
FStatusBarHeight := GetStatusBarHeight;
{$ENDIF}



{$IF Defined(ANDROID) Or Defined(IOS)}
LWidth  := Screen.Width;
LHeight := Screen.Height;
{$ELSE}
LWidth  := Width;
LHeight := Height;
{$ENDIF}



If (LRotation = 1) Then // ROTATION_90 (Landscape normal)
   Begin
   FContainer.Margins(0, FStatusBarHeight, FNaviBarheight, 0);
   FStatusBarRect := RectF(0, 0, LWidth, FStatusBarHeight);
   FNaviBarRect   := RectF(LWidth, 0, LWidth + FNaviBarheight, LHeight);
   End
Else
If (LRotation = 3) Then // ROTATION_270 (Reverse Landscape)
   Begin
   FContainer.Margins(FNaviBarheight, FStatusBarHeight, 0, 0);
   FStatusBarRect := RectF(0, 0, LWidth, FStatusBarHeight);
   FNaviBarRect   := RectF(0, 0, FNaviBarheight, LHeight);
   End
Else // ROTATION_0 ou ROTATION_180 (Portrait)
   Begin
   FContainer.Margins(0, FStatusBarHeight, 0, FNaviBarheight);
   FStatusBarRect := RectF(0, 0, LWidth, FStatusBarHeight);
   FNaviBarRect   := RectF(0, LHeight+FStatusBarHeight, LWidth, LHeight + FStatusBarHeight + FNaviBarheight);
   End;
End;
{$EndIf}



procedure TNeoCustomForm.SetBoundsF(const ALeft, ATop, AWidth, AHeight: Single);
begin
inherited;
{$IFDEF IOS}
FScale := Screen.Displays[0].scale;
{$ELSE}
If Screen.DisplayCount > 0 Then
   Begin
   {$IFDEF ANDROID}
   FScale := Screen.Displays[0].Scale;
   {$ELSE}
   FScale := Screen.DisplayFromForm(Self).Scale;
   {$ENDIF}
   End;
{$ENDIF}
SincronizarOverlay;
Invalidate(Nil);
end;



Procedure TNeoCustomForm.SetFill(const aValue : TBrush);
Begin
FFill.Assign(aValue);
End;



Procedure TNeoCustomForm.FillChanged(aSender : TObject);
Begin
InvalidateControl;
End;



Procedure TNeoCustomForm.SetStatusBarColor(const aValue : TAlphaColor);
{$IFDEF ANDROID}
Var
   LCor       : TAlphaColorRec;
   LLight     : Boolean;
   LFlags     : Integer;
   LDecorView : JView;
{$EndIf}
Begin
If FStatusBarColor <> aValue Then
   Begin
   FStatusBarColor := aValue;
   Invalidate(Nil);
   if Assigned(FContainer) then
      FContainer.Invalidate(Nil);
   End;



{$IF Defined(ANDROID)}
LCor.Color := aValue;
LLight     := (LCor.R + LCor.G + LCor.B) Div 3 > 127;
LDecorView := TAndroidHelper.Activity.getWindow.getDecorView;
LFlags     := LDecorView.getSystemUiVisibility;
If LLight Then
   LFlags  := LFlags Or TJView.JavaClass.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR
Else
   LFlags  := LFlags And Not TJView.JavaClass.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR;
LDecorView.setSystemUiVisibility(LFlags);
{$ENDIF}
End;



Procedure TNeoCustomForm.SetNaviBarColor(const aValue : TAlphaColor);
{$IF Defined(ANDROID)}
Var
   LCor   : TAlphaColorRec;
   LLight : Boolean;
   LFlags : Integer;
{$ENDIF}
Begin
If FNaviBarColor <> aValue Then
   Begin
   FNaviBarColor := aValue;
   Invalidate(Nil);
   End;
{$IF Defined(ANDROID)}
If TOSVersion.Major >= 8 Then
   Begin
   LFlags := TAndroidHelper.Activity.getWindow.getDecorView.getSystemUiVisibility;
   LCor.Color := aValue;
   LLight     := (LCor.R + LCor.G + LCor.B) Div 3 > 127;
   If LLight Then
      LFlags := LFlags Or TJView.JavaClass.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR
   Else
      LFlags := LFlags And Not TJView.JavaClass.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR;
   TAndroidHelper.Activity.getWindow.getDecorView.setSystemUiVisibility(LFlags);
   End;
{$ENDIF}
End;

Procedure TNeoCustomForm.ApplyKeepScreenOn;
Begin
{$IF Defined(ANDROID)}
If TAndroidHelper.Activity <> Nil Then
   Begin
   If FKeepScreenOn Then
      TAndroidHelper.Activity.getWindow.addFlags(
         TJWindowManager_LayoutParams.JavaClass.FLAG_KEEP_SCREEN_ON)
   Else
      TAndroidHelper.Activity.getWindow.clearFlags(
         TJWindowManager_LayoutParams.JavaClass.FLAG_KEEP_SCREEN_ON);
   End;
{$ELSEIF Defined(IOS)}
TUIApplication.Wrap(TUIApplication.OCClass.sharedApplication)
   .setIdleTimerDisabled(FKeepScreenOn);
{$ELSEIF Defined(MSWINDOWS)}
If FKeepScreenOn Then
   SetThreadExecutionState(ES_CONTINUOUS Or ES_DISPLAY_REQUIRED Or ES_SYSTEM_REQUIRED)
Else
   SetThreadExecutionState(ES_CONTINUOUS);
{$ENDIF}
End;

Procedure TNeoCustomForm.SetKeepScreenOn(const aValue : Boolean);
Begin
If FKeepScreenOn = aValue Then
   Begin
   { Ainda reaplica: Activity/window pode ter sido recriada. }
   ApplyKeepScreenOn;
   Exit;
   End;
FKeepScreenOn := aValue;
ApplyKeepScreenOn;
End;





Procedure TNeoCustomForm.SincronizarOverlay;
Var
   LClientPos : TPointF;
Begin
If FOverlayForm = Nil Then Exit;
{$IFDEF MSWINDOWS}
LClientPos := ClientToScreen(TPointF.Zero);
FOverlayForm.SetBoundsF(LClientPos.X, LClientPos.Y, ClientWidth, ClientHeight);
{$ELSE}
{ No Android/iOS, o Overlay  um TLayout filho do Form  o Align j garante o posicionamento }
FOverlayForm.Align := TAlignLayout.Contents;
{$ENDIF}
{$IFDEF IOS}
{ Notifica a CAMetalLayer do novo tamanho em pixels fsicos }
FOverlayForm.NotifyNativeResize;
{$ENDIF}
End;



Procedure TNeoCustomForm.DoAlign;
Var
   LMargins : TRectF;
   LWidth, LHeight: Single;
Begin
If FContainer = Nil Then Exit;



{$IFDEF IOS}
LWidth  := Screen.Width;
LHeight := Screen.Height;
{$ELSE}
LWidth  := ClientWidth;
LHeight := ClientHeight;
{$ENDIF}



{ O FContainer é a raiz visual única do Form. Ele ocupa todo o espaço respeitando as margens definidas (StatusBar / NaviBar). }
LMargins := RectF(FContainer.PropMargins.Left, FContainer.PropMargins.Top, FContainer.PropMargins.Right, FContainer.PropMargins.Bottom);
FContainer.SetBounds(RectF(LMargins.Left, LMargins.Top, LWidth  - LMargins.Right, LHeight - LMargins.Bottom ));
FContainer.DoAlign;
FPreviousWidth  := Width;
FPreviousHeight := Height;
End;



Procedure TNeoCustomForm.Invalidate(Const aSender  : TObject);
Begin
InvalidateControl;
InvalidateRect(RectF(0, 0, Width, Height));
End;



procedure TNeoCustomForm.InvalidateControl;
begin
FIsDirty := True;
If Assigned(FRender) then FRender.NeedRebuildList; // Dispara avaliação do VSync
end;



Function TNeoCustomForm.NeedsRedraw : Boolean;
Begin
Result := FIsDirty;
If Not Result And Assigned(FRender) Then
   Result := FRender.NeedsRedraw;
If Not Result Then
   Result := TNeoAnimator.HasRunningAnimations;
{$IF Defined(ANDROID) or Defined(IOS)}
If Not Result Then
   Result := TNeoNativeLayerManager.HasFocusedEditActive;
{$ENDIF}
End;



Procedure TNeoCustomForm.AddControl(const aControl : TNeoCoreControl);
Begin
If FContainer <> Nil Then
   FContainer.AddChild(aControl);
End;



Procedure TNeoCustomForm.RemoveControl(const aControl : TNeoCoreControl);
Begin
If FContainer <> Nil Then
   FContainer.RemoveChild(aControl);
End;



Procedure TNeoCustomForm.AddOverlay(const aControl : TNeoCoreControl);
Begin
aControl.PropParent := Self;
End;



Procedure TNeoCustomForm.RemoveOverlay(const aControl : TNeoCoreControl);
Begin
If aControl.PropParent = Self Then
   aControl.PropParent := Nil;
End;



Procedure TNeoCustomForm.AddChild(const aChild  : TObject);
Begin
If aChild = FContainer Then
   Begin
   If Not FChildren.Contains(aChild) Then
      Begin
      FChildren.Add(aChild);
      If aChild Is TNeoCoreControl Then TNeoCoreControl(aChild).PropParent := Self;
      End;
   End
Else
   If FContainer <> Nil Then
      Begin
      FContainer.AddChild(aChild);
      If aChild Is TNeoCoreControl Then TNeoCoreControl(aChild).PropParent := FContainer;
      End
   Else
      Begin
      // Se o container ainda n�o existe, guardamos o objeto para n�o vazar
      If Not FChildren.Contains(aChild) Then
         FChildren.Add(aChild);
      End;
If Assigned(FRender) then FRender.NeedRebuildList;
End;



Procedure TNeoCustomForm.RemoveChild(const aChild  : TObject);
Begin
If aChild = FContainer Then
   Begin
   If FChildren.Contains(aChild) Then
      Begin
      FChildren.Remove(aChild);
      End;
   End
Else
   Begin
   If FChildren.Contains(aChild) Then
      FChildren.Remove(aChild);
   If FContainer <> Nil Then
      FContainer.RemoveChild(aChild);
   End;
If Assigned(FRender) then FRender.NeedRebuildList;
End;



Procedure TNeoCustomForm.LoadFromResource(const aResourceName : String);
Var
   LRoot : TNeoCoreControl;
Begin
LRoot := TNeoCoreControl.Create;
AddControl(LRoot);
//TNeoResourceParser.LoadFromResource(aResourceName, LRoot);
End;



{$IF Defined(ANDROID) or Defined(IOS)}
Procedure TNeoCustomForm.FlushNativeOverlayRender;
Begin
If FOverlayForm <> Nil Then
   Begin
   If FRender <> Nil Then
      FRender.ForceRedraw(2);
   FOverlayForm.DoNativeRender;
   End;
End;
{$ENDIF}



Procedure TNeoCustomForm.VSync(const aTime, aDeltaTime : Double);
Begin
If (FContainer = Nil) Or FContainer.NeedsLayout Then
   Begin
   DoAlign;
   If FRender <> Nil Then
      FRender.NeedRedraw;
   End;
{ Notifica o SO que a janela Overlay precisa de repintura (GPU nativa) }
If FOverlayForm <> Nil Then
   Begin
   {$IFDEF MSWINDOWS}
   FOverlayForm.Invalidate;
   {$ELSE}
   If (FContainer = Nil) Or FContainer.IsDirty Or (FRender = Nil) Or FRender.NeedsRedraw Then
      Begin
      FOverlayForm.DoNativeRender;
      If FRender <> Nil Then
         FRender.ClearNeedsRedraw;
      End;
   {$ENDIF}
   End
Else
   Begin
   {$IFDEF MSWINDOWS}
   InvalidateControl;
   InvalidateRect(RectF(0, 0, Width, Height));
   {$ENDIF}
   End;
End;



Function TNeoCustomForm.ObjectAtPoint(const aPoint : TPointF; Out aLocalHit : TPointF) : TNeoCoreControl;
Var
   Li       : Integer;
   LResult  : TNeoCoreControl;
   LControl : TNeoCoreControl;
Begin
Result    := Nil;
aLocalHit := aPoint;
{ Passagem �nica (Maior Z-Order primeiro) }
For Li := FChildren.Count - 1 DownTo 0 Do
   Begin
   If FChildren[Li] Is TNeoCoreControl Then
      Begin
      LControl := TNeoCoreControl(FChildren[Li]);
      LResult  := FindObjectAtPoint(LControl, aPoint, aLocalHit);
      If LResult <> Nil Then Exit(LResult);
      End;
   End;
End;



Function TNeoCustomForm.FindObjectAtPoint(const aControl : TNeoCoreControl; const aPoint : TPointF; Out aLocalHit : TPointF) : TNeoCoreControl;
Var
   Li      : Integer;
   LResult : TNeoCoreControl;
   LHitPos : TPointF;
Begin
Result    := Nil;
aLocalHit := aPoint; // Transborda caso falhe hit-test
If (Not aControl.IsVisible) Or (Not aControl.IsHitable) Then Exit;
// Verifica se o componente base suporta o toque nessas coordenadas.
// Como no Render a UI translada as matrizes, o Componente � alcan�ado se a coordenada estiver dentro dele:
If aControl.PropBounds.Contains(aPoint) Then
   Begin
   LHitPos.X := aPoint.X - aControl.PropBounds.Left;
   LHitPos.Y := aPoint.Y - aControl.PropBounds.Top;
   End
Else If aControl.PropInWarp And aControl.PropWarpBounds.Contains(aPoint) Then
   Begin
   // Toque na regi�o "warp" � coordenada local parte do WarpBounds
   LHitPos.X := aPoint.X - aControl.PropWarpBounds.Left;
   LHitPos.Y := aPoint.Y - aControl.PropWarpBounds.Top;
   End
Else
   Exit;



// S� desce nos filhos se o controle N�O gerencia o pr�prio paint deles (CompositeBuffer)
If Not aControl.PaintsOwnChildren Then
   Begin
   For Li := aControl.ChildrenList.Count - 1 DownTo 0 Do
      Begin
      If aControl.ChildrenList[Li] Is TNeoCoreControl Then
         Begin
         LResult := FindObjectAtPoint(TNeoCoreControl(aControl.ChildrenList[Li]), LHitPos, aLocalHit);
         If LResult <> Nil Then Exit(LResult);
         End;
      End;
   End;



// Se aPoint coube na bounding box, e n�o achamos nenhum filho interno clicado:
Result    := aControl;
aLocalHit := LHitPos;
End;



Procedure TNeoCustomForm.MouseDown(aButton : TMouseButton; aShift : TShiftState; aX, aY : Single);
Var
   LTouch    : TTouch;
Begin
Inherited;
{$IFDEF MSWINDOWS}
LTouch.Id       := 0;
LTouch.Location := TPointf.Create(Ax, aY);
LTouch.Action   := TTouchAction.Down;
NeoUI.TouchManager.TouchManager.ProcessTouches([LTouch], TTouchAction.Down);
{$ENDIF}
End;



Procedure TNeoCustomForm.MouseLeave;
Begin
Inherited;
{$IFDEF MSWINDOWS}
NeoUI.TouchManager.TouchManager.ClearHover;
{$ENDIF}
End;

Procedure TNeoCustomForm.MouseMove(aShift : TShiftState; aX, aY : Single);
Var
   LTouch    : TTouch;
Begin
Inherited;
{$IFDEF MSWINDOWS}
LTouch.Id       := 0;
LTouch.Location := TPointf.Create(Ax, aY);
LTouch.Action   := TTouchAction.Move;
NeoUI.TouchManager.TouchManager.ProcessTouches([LTouch], TTouchAction.Move);
{$ENDIF}
End;



Procedure TNeoCustomForm.MouseUp(aButton : TMouseButton; aShift : TShiftState; aX, aY : Single; aDoClick : Boolean);
Var
   LTouch    : TTouch;
Begin
Inherited;
{$IFDEF MSWINDOWS}
LTouch.Id       := 0;
LTouch.Location := TPointf.Create(Ax, aY);
LTouch.Action   := TTouchAction.Up;
NeoUI.TouchManager.TouchManager.ProcessTouches([LTouch], TTouchAction.Up);
{$ENDIF}
End;



Procedure TNeoCustomForm.KeyDown(var Key : Word; var KeyChar : WideChar; Shift : TShiftState);
Begin
{$IFDEF MSWINDOWS}
{ O FMX trata vkTab dentro de Inherited e zera a tecla antes do NeoUI. }
If Key = vkTab Then
   Begin
   NeoUI.TouchManager.TouchManager.ProcessKeyDown(Key, KeyChar, Shift);
   If Key = 0 Then
      Exit;
   End;
{$ENDIF}
Inherited;
NeoUI.TouchManager.TouchManager.ProcessKeyDown(Key, KeyChar, Shift);
End;



Procedure TNeoCustomForm.KeyUp(var Key : Word; var KeyChar : WideChar; Shift : TShiftState);
Begin
Inherited;
// Envia o lift global do OS para o motor FMX de UI
NeoUI.TouchManager.TouchManager.ProcessKeyUp(Key, KeyChar, Shift);
End;



Procedure TNeoCustomForm.CMGesture(var aEventInfo : TGestureEventInfo);
Begin
Inherited;
End;



Procedure TNeoCustomForm.CreateHandle;
Begin
Inherited;
RecreateCanvas;
End;



Procedure TNeoCustomForm.ResizeHandle;
Begin
Inherited;
{$IFDEF MSWINDOWS}
RecreateCanvas;
{$ELSE}
If (FCanvas <> Nil) And (ClientWidth > 0) And (ClientHeight > 0) Then
   Begin
   {$IFDEF IOS}
   FCanvas.SetSize(Round(Screen.Width * FScale), Round(Screen.Height * FScale));
   {$ELSE}
   FCanvas.SetSize(Round(ClientWidth * FScale), Round(ClientHeight * FScale));
   {$ENDIF}
   End;
{$ENDIF}
End;



Procedure TNeoCustomForm.DestroyHandle;
Begin
FreeAndNil(FCanvas);
Inherited;
End;



Procedure TNeoCustomForm.RecreateCanvas;
Begin
FreeAndNil(FCanvas);
If Handle <> Nil Then
   Begin
   {$IFDEF MSWINDOWS}
   FCanvas := TCanvasManager.CreateFromWindow(Handle, Round(ClientWidth), Round(ClientHeight), TCanvasQuality.HighPerformance);
   {$ELSE}
   {$IFDEF IOS}
   FCanvas := TCanvasManager.CreateFromWindow(Handle, Round(Screen.Width * FScale), Round(Screen.Height * FScale), TCanvasQuality.HighPerformance);
   {$ELSE}
   FCanvas := TCanvasManager.CreateFromWindow(Handle, Round(ClientWidth * FScale), Round(ClientHeight * FScale), TCanvasQuality.HighPerformance);
   {$ENDIF}
   {$ENDIF}
   End;
End;



Procedure TNeoCustomForm.PaintRects(const aUpdateRects : array of TRectF);
Var
   LSkCanvas    : ISkCanvas;
   Li           : Integer;
   LPathBuilder : ISkPathBuilder;
Begin
If FCanvas = Nil Then Exit;
If (csDesigning In ComponentState) And (FContainer <> Nil) And FContainer.NeedsLayout Then
   DoAlign;
If FCanvas.BeginScene(Nil, ContextHandle) Then
   Try
      FCanvas.Fill.Kind  := FFill.Kind;
      FCanvas.Fill.Color := FFill.Color;
      {$IFDEF IOS}
      FCanvas.FillRect(TRectF.Create(0, 0, Screen.Width * Fscale, Screen.Height * FScale), 0, 0, [], 1);
      {$ELSE}
         {$IFDEF ANDROID}
         FCanvas.FillRect(TRectF.Create(0, 0, Max(ClientWidth, Screen.Width), Max(ClientHeight, Screen.Height)+FStatusBarHeight), 0, 0, [], 1);
         {$ELSE}
         FCanvas.FillRect(TRectF.Create(0, 0, ClientWidth, ClientHeight), 0, 0, [], 1);
         {$ENDIF}
      {$ENDIF}
      {$IFDEF ANDROID}
      FCanvas.Fill.Kind  := TBrushKind.Solid;
      FCanvas.Fill.Color := FStatusBarColor;
      FCanvas.FillRect(FStatusBarRect, 0, 0, [], 1);
      FCanvas.Fill.Color := FNaviBarColor;
      FCanvas.FillRect(FNaviBarRect, 0, 0, [], 1);
      {$ENDIF}



      // Renderizar controles da camada BACK no Mobile
      {$IF Defined(Android) or Defined(iOS)}
      If Supports(FCanvas, ISkCanvas, LSkCanvas) Then
         Begin
         LSkCanvas.Save;
         LSkCanvas.Translate(FContainer.PropX, 0);
         FRender.CurrentLayerFilter := TNeoLayer.Back;
         FContainer.Paint(LSkCanvas);
         LSkCanvas.Restore;
         End;
      {$EndIf}
      {$IFDEF MSWINDOWS}
      If Supports(FCanvas, ISkCanvas, LSkCanvas) Then
         Begin
         If Length(aUpdateRects) > 0 Then
            Begin
            LPathBuilder := FClipBuilder;
            For Li := 0 To High(aUpdateRects) Do
               LPathBuilder.AddRect(aUpdateRects[Li]);
            LSkCanvas.Save;
            LSkCanvas.ClipPath(LPathBuilder.Detach);
            LSKCanvas.Translate(FContainer.PropX, FContainer.PropY);
            FRender.TestInvalidates(FContainer, RectF(0, 0, ClientWidth, ClientHeight));
            FContainer.Paint(LSkCanvas);
            LSkCanvas.Restore;
            End
         Else
            Begin
            FRender.TestInvalidates(FContainer, RectF(0, 0, ClientWidth, ClientHeight));
            LSKCanvas.Translate(FContainer.PropX, FContainer.PropY);
            FContainer.Paint(LSkCanvas);
            End;
         End;
      {$ENDIF}
   Finally
      FCanvas.EndScene;
      End;
End;



Function TNeoCustomForm.GetStatusBarHeight: Single;
{$IFDEF ANDROID}
Var
   LResId : Integer;
{$ENDIF}
Begin
Result := 0;
{$IFDEF ANDROID}
LResId := TAndroidHelper.Context.getResources.getIdentifier(StringToJString('status_bar_height'), StringToJString('dimen'), StringToJString('android'));
If LResId > 0 Then
   Result := TAndroidHelper.Context.getResources.getDimensionPixelSize(LResId)/FScale;
{$ENDIF}
{$IFDEF IOS}
Result := TUIApplication.Wrap(TUIApplication.OCClass.sharedApplication).statusBarFrame.size.height;
{$ENDIF}
End;



Function TNeoCustomForm.GetNaviBarHeight: Single;
{$IFDEF ANDROID}
Var
   LResId : Integer;
{$ENDIF}
Begin
Result := 0;
{$IFDEF ANDROID}
LResId := TAndroidHelper.Context.getResources.getIdentifier(StringToJString('navigation_bar_height'), StringToJString('dimen'), StringToJString('android'));
If LResId > 0 Then
   Result := TAndroidHelper.Context.getResources.getDimensionPixelSize(LResId)/FScale;
{$ENDIF}
End;



Function TNeoCustomForm.GetCanvas : TCanvas;
Begin
Result := FCanvas;
End;



Function TNeoCustomForm.GetUpdateRectsCount : Integer;
Begin
Result := 0;
End;



Function TNeoCustomForm.GetUpdateRect(const aIndex : Integer) : TRectF;
Begin
Result := TRectF.Empty;
End;



Function TNeoCustomForm.GetObject : TFmxObject;
Begin
Result := Self;
End;



function TNeoCustomForm.GetRender: TObject;
begin
Result := FRender;
end;



Function TNeoCustomForm.GetSceneScale : Single;
Begin
Result := FScale;
End;



Function TNeoCustomForm.LocalToScreen(const aScenePoint : TPointF) : TPointF;
Begin
Result := ClientToScreen(aScenePoint);
End;



Function TNeoCustomForm.ScreenToLocal(const aScreenPoint : TPointF) : TPointF;
Begin
Result := ScreenToClient(aScreenPoint);
End;



Procedure TNeoCustomForm.AddUpdateRect(const aR : TRectF);
Begin
InvalidateRect(aR);
End;



Procedure TNeoCustomForm.ChangeScrollingState(const aControl : TControl; const aActive : Boolean);
Begin
End;



Procedure TNeoCustomForm.DisableUpdating;
Begin
End;



Procedure TNeoCustomForm.EnableUpdating;
Begin
End;



{ TNeoOverlayForm }



Procedure TNeoOverlayForm.InternalDraw(const aCanvas : ISkCanvas; const aScale : Single);
Var
   LForm : TNeoCustomForm;
{$IFDEF DEBUG}
   LStopwatch : TStopwatch;
   LMicro1    : Double;
   LMicro2    : Double;
   LMicro3    : Double;
   LMicro4    : Double;
   LDSetup    : Double;
   LDTestInv  : Double;
   LDPaint    : Double;
   LRender    : TNeoCoreRender;
{$ENDIF}
Begin
if not (Owner is TNeoCustomForm) then Exit;
LForm := TNeoCustomForm(Owner);
{$IFDEF DEBUG}
LStopwatch := TStopwatch.StartNew;
{$ENDIF}
{$IF Defined(ANDROID) or Defined(IOS)}
{ Propaga o GrDirectContext GPU ativo para o render context (usado em RebuildBuffer GPU) }
If FNativeOverlay <> Nil Then
   LForm.FRender.GrContext := FNativeOverlay.GrContext;
{ Limpeza única a cada frame: necessário para buracos Clear de views nativas }
aCanvas.Clear(TAlphaColors.Null);
{$ELSE}
aCanvas.Clear(TAlphaColors.Null);
{$ENDIF}

aCanvas.Save;
Try
   {$IF Defined(MSWINDOWS)}
   aCanvas.Scale(1, 1);
   {$Else}
   aCanvas.Scale(aScale, aScale);
   {$EndIf}
   {$IFDEF DEBUG}
   LMicro1 := (LStopwatch.ElapsedTicks / TStopwatch.Frequency) * 1000000.0;
   {$ENDIF}
   LForm.FRender.CurrentLayerFilter := TNeoLayer.Top;
   LForm.FRender.TestInvalidates(LForm.FContainer, RectF(0, 0, LForm.ClientWidth, LForm.ClientHeight));
   {$IFDEF DEBUG}
   LMicro2 := (LStopwatch.ElapsedTicks / TStopwatch.Frequency) * 1000000.0;
   {$ENDIF}
   aCanvas.Translate(LForm.FContainer.PropX, LForm.FContainer.PropY);
   LForm.FContainer.Paint(aCanvas);
   {$IFDEF DEBUG}
   LMicro3 := (LStopwatch.ElapsedTicks / TStopwatch.Frequency) * 1000000.0;
   {$ENDIF}
   LForm.FIsDirty := False;
Finally
   aCanvas.Restore;
   End;
{$IFDEF DEBUG}
LStopwatch.Stop;
LMicro4 := (LStopwatch.ElapsedTicks / TStopwatch.Frequency) * 1000000.0;
LDSetup   := LMicro1;
LDTestInv := LMicro2 - LMicro1;
LDPaint   := LMicro3 - LMicro2;
LRender   := LForm.FRender;
//Log.d('* TNeoRender = ' +
//   Format('setup=%8.2f testInv=%8.2f paint=%8.2f total=%8.2f controls=%d painted=%d skipped=%d',
//      [LDSetup, LDTestInv, LDPaint, LMicro4,
//       LRender.ControlCount, LRender.PaintCallCount, LRender.PaintSkippedCount]) +
//   ' us *');
{$ENDIF}
End;



{$IFDEF MSWINDOWS}
Procedure TNeoOverlayForm.CreateHandle;
Var
   LHwnd    : HWND;
   LExStyle : DWORD;
Begin
Inherited;
If FClipBuilder = Nil Then
   FClipBuilder := TSkPathBuilder.Create;
LHwnd    := FmxHandleToHWND(Handle);
LExStyle := GetWindowLong(LHwnd, GWL_EXSTYLE);
SetWindowLong(LHwnd, GWL_EXSTYLE, LExStyle Or WS_EX_TRANSPARENT Or WS_EX_TOOLWINDOW);
FreeAndNil(FCanvas);
If Handle <> Nil Then
   Begin
//   FCanvas := TCanvasManager.CreateFromWindow(Handle, Round(ClientWidth * FScale), Round(ClientHeight * FScale), TCanvasQuality.SystemDefault);
   FCanvas := TCanvasManager.CreateFromWindow(Handle, Round(ClientWidth), Round(ClientHeight), TCanvasQuality.SystemDefault);
   End;
End;
{$ENDIF}



{$IFDEF MSWINDOWS}
Procedure TNeoOverlayForm.ResizeHandle;
Begin
Inherited;
If (FCanvas <> Nil) And (ClientWidth > 0) And (ClientHeight > 0) Then
   Begin
//   FCanvas.SetSize(Round(ClientWidth * FScale), Round(ClientHeight * FScale));
   FCanvas.SetSize(Round(ClientWidth), Round(ClientHeight));
   End;
End;
{$ENDIF}



{$IFDEF MSWINDOWS}
Procedure TNeoOverlayForm.DestroyHandle;
Begin
FreeAndNil(FCanvas);
Inherited;
End;



Procedure TNeoOverlayForm.RecreateCanvas;
Begin
FreeAndNil(FCanvas);
If Handle <> Nil Then
   Begin
   FCanvas := TCanvasManager.CreateFromWindow(Handle, Round(ClientWidth), Round(ClientHeight), TCanvasQuality.HighPerformance);
   End;
End;
{$ENDIF}



{$IFDEF MSWINDOWS}
Procedure TNeoOverlayForm.PaintRects(const aUpdateRects : array of TRectF);
Var
   LSkCanvas    : ISkCanvas;
   LForm        : TNeoCustomForm;
   LScale       : Single;
   Li           : Integer;
   LPathBuilder : ISkPathBuilder;
Begin
If FCanvas = Nil Then Exit;
If Not (Owner Is TNeoCustomForm) Then Exit;



If FCanvas.BeginScene(Nil, ContextHandle) Then
   Try
      If Supports(FCanvas, ISkCanvas, LSkCanvas) Then
         Begin
         LForm  := TNeoCustomForm(Owner);
         LScale := LForm.FScale;



         // Clipping para Dirty Rectangles (Performance Extrema no Windows)
         If Length(aUpdateRects) > 0 Then
            Begin
            LPathBuilder := FClipBuilder;
            For Li := 0 To High(aUpdateRects) Do
               LPathBuilder.AddRect(aUpdateRects[Li]);



            LSkCanvas.Save;
            LSkCanvas.ClipPath(LPathBuilder.Detach);



            // Clear apenas na �rea suja
            If Lform.IsDirty Then
               LSkCanvas.Clear(TAlphaColors.Null);
            InternalDraw(LSkCanvas, LScale);
            LSkCanvas.Restore;
            End
         Else
            Begin
            // Se n�o informou ret�ngulos, assume tudo (Fallback)
            InternalDraw(LSkCanvas, LScale);
            End;
         End;
   Finally
      FCanvas.EndScene;
      End;
End;
{$ENDIF}





{$IFDEF ANDROID}
Constructor TNeoOverlayForm.Create(AOwner: TComponent);
Begin
Inherited Create(AOwner);
FNativeOverlay := TNeoNativeOverlay.Create(Owner,
   Procedure(aCanvas : ISkCanvas)
   Var
      LForm : TNeoCustomForm;
   Begin
   LForm := TNeoCustomForm(Owner);
   If LForm <> Nil Then
      Begin
      InternalDraw(aCanvas, LForm.FScale);
      End;
   End);
End;



Destructor TNeoOverlayForm.Destroy;
Begin
If (Owner Is TNeoCustomForm) And (TNeoCustomForm(Owner).FRender <> Nil) Then
   TNeoCustomForm(Owner).FRender.GrContext := Nil;
FreeAndNil(FNativeOverlay);
Inherited Destroy;
End;



Procedure TNeoOverlayForm.Paint;
Begin
// N�o faz nada, renderiza��o nativa via JNI
End;



Procedure TNeoOverlayForm.DoNativeRender;
Begin
If FNativeOverlay <> Nil Then
   FNativeOverlay.Render;
End;



{$ENDIF}



{$IFDEF IOS}
Constructor TNeoOverlayForm.Create(AOwner: TComponent);
Begin
Inherited Create(AOwner);
FNativeOverlay := TNeoiOSOverlay.Create(Owner,
   Procedure(aCanvas : ISkCanvas)
   Var
      LForm : TNeoCustomForm;
   Begin
   LForm := TNeoCustomForm(Owner);
   If LForm <> Nil Then
      Begin
      InternalDraw(aCanvas, LForm.FScale);
      End;
   End);
End;



Destructor TNeoOverlayForm.Destroy;
Begin
If (Owner Is TNeoCustomForm) And (TNeoCustomForm(Owner).FRender <> Nil) Then
   TNeoCustomForm(Owner).FRender.GrContext := Nil;
FreeAndNil(FNativeOverlay);
Inherited Destroy;
End;



Procedure TNeoOverlayForm.Paint;
Begin
// N�o faz nada � renderiza��o nativa via Metal
End;



Procedure TNeoOverlayForm.DoNativeRender;
Begin
If FNativeOverlay <> Nil Then
   Begin
   FNativeOverlay.Render;
   End;
End;



Procedure TNeoOverlayForm.Resize;
Begin
Inherited;
{ Propaga o novo tamanho � CAMetalLayer para que o drawableSize seja atualizado }
If FNativeOverlay <> Nil Then
   FNativeOverlay.Resize;
End;



Procedure TNeoOverlayForm.NotifyNativeResize;
Begin
{ Ponto de entrada p�blico para for�ar sincroniza��o de tamanho fora do ciclo Resize }
If FNativeOverlay <> Nil Then
   FNativeOverlay.Resize;
End;
{$ENDIF}



Function TNeoOverlayForm.GetCanvas : TCanvas;
Begin
Result := FCanvas;
End;



Function TNeoOverlayForm.GetUpdateRectsCount : Integer;
Begin
Result := 0;
End;



Function TNeoOverlayForm.GetUpdateRect(const aIndex : Integer) : TRectF;
Begin
Result := TRectF.Empty;
End;



Function TNeoOverlayForm.GetObject : TFmxObject;
Begin
Result := Self;
End;



Function TNeoOverlayForm.GetSceneScale : Single;
Begin
If Owner Is TNeoCustomForm Then
   Result := TNeoCustomForm(Owner).FScale
Else
   Result := 1;
End;



Function TNeoOverlayForm.LocalToScreen(const aScenePoint : TPointF) : TPointF;
Begin
{$IFDEF MSWINDOWS}
Result := ClientToScreen(aScenePoint);
{$ELSE}
Result := TNeoCustomForm(Owner).ClientToScreen(aScenePoint);
{$ENDIF}
End;



Function TNeoOverlayForm.ScreenToLocal(const aScreenPoint : TPointF) : TPointF;
Begin
{$IFDEF MSWINDOWS}
Result := ScreenToClient(aScreenPoint);
{$ELSE}
Result := TNeoCustomForm(Owner).ScreenToClient(aScreenPoint);
{$ENDIF}
End;



Procedure TNeoOverlayForm.AddUpdateRect(const aR : TRectF);
Begin
InvalidateRect(aR);
End;



Procedure TNeoOverlayForm.ChangeScrollingState(const aControl : TControl; const aActive : Boolean);
Begin
End;



Procedure TNeoOverlayForm.DisableUpdating;
Begin
End;



Procedure TNeoOverlayForm.EnableUpdating;
Begin
End;





Initialization
GlobalUseSkia := True;
GlobalUseSkiaRasterWhenAvailable := False;



Finalization
End.

