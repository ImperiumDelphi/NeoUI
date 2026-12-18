unit NeoUI.NativeLayer;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces
   {$IFDEF ANDROID}
   , Androidapi.JNIBridge
   , Androidapi.JNI.GraphicsContentViewText
   , Androidapi.JNI.Widget
   , Androidapi.Helpers
   , FMX.Platform.Android
   {$ENDIF}
   {$IFDEF IOS}
   , iOSapi.UIKit
   , iOSapi.Helpers
   , Macapi.Helpers
   {$ENDIF};

type
   TNeoNativeLayerManager = class
   private
      {$IFDEF ANDROID}
      class var
         FOverlayView : JView;
         FFocusedEditView : JView;
      class function GetDecorView : JViewGroup; static;
      {$ENDIF}
      {$IFDEF IOS}
      class var
         FOverlayView     : UIView;
         FFocusedEditView : UIView;
      class function GetRootView : UIView; static;
      {$ENDIF}
   public
      {$IF Defined(ANDROID) or Defined(IOS)}
      class procedure RegisterOverlayView(const aView : Pointer);
      class procedure AttachBackgroundView(const aView : Pointer; aRecreateParams : Boolean = True);
      class procedure AttachFocusedEditView(const aView : Pointer);
      class procedure EnsureBackgroundAttachment(const aView : Pointer);
      class procedure BringBackgroundToFront(const aView : Pointer);
      class procedure SendBackgroundToBack(const aView : Pointer);
      class procedure EnforceBackgroundTier(const aView : Pointer);
      class procedure EnforceOverlayTier;
      class procedure EnforceFocusedEditTier(const aView : Pointer);
      class procedure ClearFocusedEditTier;
      class function  HasFocusedEditActive : Boolean;
      {$ENDIF}
   end;

implementation

{$IFDEF ANDROID}

class function TNeoNativeLayerManager.GetDecorView : JViewGroup;
begin
   Result := TJViewGroup.Wrap(TAndroidHelper.Activity.getWindow.getDecorView);
end;

class procedure TNeoNativeLayerManager.RegisterOverlayView(const aView : Pointer);
var
   LView  : JView;
   LDecor : JViewGroup;
   LPar   : JViewGroup_MarginLayoutParams;
begin
   if aView = nil then
      Exit;
   LView := JView(aView);
   FOverlayView := LView;
   LDecor := GetDecorView;
   if LView.getParent <> nil then
      TJViewGroup.Wrap(LView.getParent).removeView(LView);
   LPar := TJViewGroup_MarginLayoutParams.JavaClass.init(
      TJViewGroup_LayoutParams.JavaClass.MATCH_PARENT,
      TJViewGroup_LayoutParams.JavaClass.MATCH_PARENT);
   LPar.setMargins(0, 0, 0, 0);
   LDecor.addView(LView, LPar);
   EnforceOverlayTier;
end;

class procedure TNeoNativeLayerManager.AttachBackgroundView(const aView : Pointer; aRecreateParams : Boolean);
var
   LView : JView;
   LPar  : JViewGroup_LayoutParams;
begin
   if aView = nil then
      Exit;
   LView := JView(aView);
   if LView.getParent <> nil then
      TJViewGroup.Wrap(LView.getParent).removeView(LView);
   if aRecreateParams then
      LPar := TJViewGroup_LayoutParams.JavaClass.init(0, 0)
   else
      LPar := LView.getLayoutParams;
   if LPar = nil then
      LPar := TJViewGroup_LayoutParams.JavaClass.init(0, 0);
   { addContentView: acima do GL FMX, abaixo do overlay no DecorView }
   TAndroidHelper.Activity.addContentView(LView, LPar);
   EnforceOverlayTier;
   if HasFocusedEditActive then
      EnforceFocusedEditTier(Pointer(FFocusedEditView));
end;

class procedure TNeoNativeLayerManager.AttachFocusedEditView(const aView : Pointer);
var
   LView : JView;
   LPar  : JViewGroup_LayoutParams;
begin
   if aView = nil then
      Exit;
   LView := JView(aView);
   if LView.getParent <> nil then
      TJViewGroup.Wrap(LView.getParent).removeView(LView);
   LPar := TJViewGroup_LayoutParams.JavaClass.init(0, 0);
   { Content frame (Tier 2): abaixo do TextureView; visível pelo buraco no overlay Skia }
   TAndroidHelper.Activity.addContentView(LView, LPar);
end;

class procedure TNeoNativeLayerManager.EnsureBackgroundAttachment(const aView : Pointer);
var
   LView   : JView;
   LDecor  : JViewGroup;
   LParent : JViewGroup;
   LPar    : JViewGroup_LayoutParams;
begin
   if aView = nil then
      Exit;
   LView := JView(aView);
   LDecor := GetDecorView;
   LParent := TJViewGroup.Wrap(LView.getParent);
   if LParent = LDecor then
      begin
      LPar := LView.getLayoutParams;
      LDecor.removeView(LView);
      if LPar = nil then
         LPar := TJViewGroup_LayoutParams.JavaClass.init(0, 0);
      TAndroidHelper.Activity.addContentView(LView, LPar);
      end;
end;

class procedure TNeoNativeLayerManager.BringBackgroundToFront(const aView : Pointer);
var
   LView   : JView;
   LParent : JViewGroup;
begin
   if aView = nil then
      Exit;
   EnsureBackgroundAttachment(aView);
   LView := JView(aView);
   LParent := TJViewGroup.Wrap(LView.getParent);
   if LParent <> nil then
      LParent.bringChildToFront(LView);
   EnforceOverlayTier;
   if HasFocusedEditActive then
      EnforceFocusedEditTier(Pointer(FFocusedEditView));
end;

class procedure TNeoNativeLayerManager.SendBackgroundToBack(const aView : Pointer);
var
   LView   : JView;
   LParent : JViewGroup;
   LIndex  : Integer;
   LPar    : JViewGroup_LayoutParams;
begin
   if aView = nil then
      Exit;
   EnsureBackgroundAttachment(aView);
   LView := JView(aView);
   LParent := TJViewGroup.Wrap(LView.getParent);
   if LParent = nil then
      Exit;
   LIndex := LParent.indexOfChild(LView);
   if LIndex > 0 then
      begin
      LPar := LView.getLayoutParams;
      LParent.removeViewAt(LIndex);
      if LPar <> nil then
         LParent.addView(LView, 0, LPar)
      else
         LParent.addView(LView, 0);
      end;
   EnforceOverlayTier;
end;

class procedure TNeoNativeLayerManager.EnforceBackgroundTier(const aView : Pointer);
begin
   BringBackgroundToFront(aView);
end;

class procedure TNeoNativeLayerManager.EnforceOverlayTier;
begin
   if FOverlayView <> nil then
      if FOverlayView.getParent <> nil then
         FOverlayView.bringToFront;
end;

class procedure TNeoNativeLayerManager.EnforceFocusedEditTier(const aView : Pointer);
var
   LView   : JView;
   LDecor  : JViewGroup;
   LParent : JViewGroup;
   LPar    : JViewGroup_LayoutParams;
begin
   if aView = nil then
      Exit;
   LView := JView(aView);
   FFocusedEditView := LView;
   LDecor  := GetDecorView;
   LParent := TJViewGroup.Wrap(LView.getParent);
   { Edit no DecorView nunca fica acima do TextureView+EGL — repor no content frame }
   if LParent = LDecor then
      begin
      LPar := LView.getLayoutParams;
      LDecor.removeView(LView);
      if LPar = nil then
         LPar := TJViewGroup_LayoutParams.JavaClass.init(0, 0);
      TAndroidHelper.Activity.addContentView(LView, LPar);
      LParent := TJViewGroup.Wrap(LView.getParent);
      end
   else if LParent = nil then
      begin
      AttachFocusedEditView(aView);
      LParent := TJViewGroup.Wrap(LView.getParent);
      end;
   if LParent <> nil then
      LParent.bringChildToFront(LView);
   EnforceOverlayTier;
end;

class procedure TNeoNativeLayerManager.ClearFocusedEditTier;
begin
   FFocusedEditView := nil;
   EnforceOverlayTier;
end;

class function TNeoNativeLayerManager.HasFocusedEditActive : Boolean;
begin
   Result := FFocusedEditView <> nil;
end;

{$ENDIF}

{$IFDEF IOS}

class function TNeoNativeLayerManager.GetRootView : UIView;
var
   LWindow : UIWindow;
begin
   Result := nil;
   LWindow := TiOSHelper.SharedApplication.keyWindow;
   if LWindow = nil then
      Exit;
   Result := LWindow.rootViewController.view;
   if Result = nil then
      Result := LWindow;
end;

class procedure TNeoNativeLayerManager.RegisterOverlayView(const aView : Pointer);
var
   LView : UIView;
   LRoot : UIView;
begin
   if aView = nil then
      Exit;
   LView := UIView(aView);
   FOverlayView := LView;
   LRoot := GetRootView;
   if LRoot = nil then
      Exit;
   if LView.superview <> nil then
      LView.removeFromSuperview;
   LRoot.addSubview(LView);
   EnforceOverlayTier;
end;

class procedure TNeoNativeLayerManager.AttachBackgroundView(const aView : Pointer; aRecreateParams : Boolean);
var
   LView : UIView;
   LRoot : UIView;
begin
   if aView = nil then
      Exit;
   LView := UIView(aView);
   LRoot := GetRootView;
   if LRoot = nil then
      Exit;
   if LView.superview <> nil then
      LView.removeFromSuperview;
   LRoot.insertSubview(LView, 0);
   EnforceOverlayTier;
end;

class procedure TNeoNativeLayerManager.AttachFocusedEditView(const aView : Pointer);
var
   LView : UIView;
   LRoot : UIView;
begin
   if aView = nil then
      Exit;
   LView := UIView(aView);
   LRoot := GetRootView;
   if LRoot = nil then
      Exit;
   if LView.superview <> nil then
      LView.removeFromSuperview;
   LRoot.addSubview(LView);
   { edit oculto — não reordenar overlay aqui }
end;

class procedure TNeoNativeLayerManager.EnsureBackgroundAttachment(const aView : Pointer);
var
   LView : UIView;
   LRoot : UIView;
begin
   if aView = nil then
      Exit;
   LView := UIView(aView);
   LRoot := GetRootView;
   if LRoot = nil then
      Exit;
   if LView.superview <> LRoot then
      begin
      if LView.superview <> nil then
         LView.removeFromSuperview;
      LRoot.insertSubview(LView, 0);
      end;
end;

class procedure TNeoNativeLayerManager.BringBackgroundToFront(const aView : Pointer);
var
   LView : UIView;
   LRoot : UIView;
begin
   if aView = nil then
      Exit;
   EnsureBackgroundAttachment(aView);
   LView := UIView(aView);
   LRoot := LView.superview;
   if LRoot <> nil then
      LRoot.bringSubviewToFront(LView);
   EnforceOverlayTier;
   if HasFocusedEditActive then
      EnforceFocusedEditTier(Pointer(FFocusedEditView));
end;

class procedure TNeoNativeLayerManager.SendBackgroundToBack(const aView : Pointer);
var
   LView : UIView;
   LRoot : UIView;
begin
   if aView = nil then
      Exit;
   EnsureBackgroundAttachment(aView);
   LView := UIView(aView);
   LRoot := LView.superview;
   if LRoot <> nil then
      LRoot.sendSubviewToBack(LView);
   EnforceOverlayTier;
end;

class procedure TNeoNativeLayerManager.EnforceBackgroundTier(const aView : Pointer);
begin
   BringBackgroundToFront(aView);
end;

class procedure TNeoNativeLayerManager.EnforceOverlayTier;
var
   LRoot : UIView;
begin
   if FOverlayView <> nil then
      begin
      LRoot := FOverlayView.superview;
      if LRoot <> nil then
         LRoot.bringSubviewToFront(FOverlayView);
      end;
   if FFocusedEditView <> nil then
      begin
      LRoot := FFocusedEditView.superview;
      if LRoot <> nil then
         LRoot.bringSubviewToFront(FFocusedEditView);
      end;
end;

class procedure TNeoNativeLayerManager.EnforceFocusedEditTier(const aView : Pointer);
var
   LView : UIView;
   LRoot : UIView;
begin
   if aView = nil then
      Exit;
   LView := UIView(aView);
   LRoot := LView.superview;
   if LRoot = nil then
      begin
      AttachFocusedEditView(aView);
      LRoot := LView.superview;
      end;
   if LRoot = nil then
      Exit;
   FFocusedEditView := LView;
   LRoot.bringSubviewToFront(LView);
   EnforceOverlayTier;
end;

class procedure TNeoNativeLayerManager.ClearFocusedEditTier;
begin
   FFocusedEditView := nil;
end;

class function TNeoNativeLayerManager.HasFocusedEditActive : Boolean;
begin
   Result := FFocusedEditView <> nil;
end;

{$ENDIF}

end.
