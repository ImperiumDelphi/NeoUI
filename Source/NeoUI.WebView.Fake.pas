{*******************************************************************************
  NeoUI - Provedor Fake/Simulado para TNeoWebView (testes unitários e fallback)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1
*******************************************************************************}
Unit NeoUI.WebView.Fake;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.Generics.Collections,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.WebView.Provider;

Type
   TNeoWebViewFakeProvider = Class(TNeoWebViewProvider)
   Private
      FHistory    : TList<String>;
      FHistIndex  : Integer;
      FLastHtml   : String;
      FCookies    : TList<TNeoWebCookie>;
      FHostHandle : Pointer;
      Procedure UpdateNavFlags;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Procedure AttachToHost(Const aHostHandle : Pointer; Const aBounds : TRectF; Const aScale : Single); Override;
      Procedure DetachFromHost; Override;
      Procedure UpdateBounds(Const aBounds : TRectF; Const aScale : Single); Override;
      Procedure SetVisible(Const aVisible : Boolean); Override;

      Procedure LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders = Nil); Override;
      Procedure LoadHtml(Const aHtml : String; Const aBaseUrl : String = ''); Override;
      Procedure GoBack; Override;
      Procedure GoForward; Override;
      Procedure Reload; Override;
      Procedure Stop; Override;

      Procedure EvalJS(Const aScript : String; Const aCallback : TProc<String> = Nil); Override;
      Procedure SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie); Override;
      Procedure GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>); Override;
      Procedure ClearCookies; Override;
      Procedure ClearCache; Override;
      Procedure ClearStorage; Override;
      Procedure SimulateJsMessage(Const aChannel, aPayload : String);

      Property LastHtml : String Read FLastHtml;
   End;

Implementation

Uses
   System.JSON;

Constructor TNeoWebViewFakeProvider.Create;
Begin
Inherited Create;
FHistory   := TList<String>.Create;
FCookies   := TList<TNeoWebCookie>.Create;
FHistIndex := -1;
End;

Destructor TNeoWebViewFakeProvider.Destroy;
Begin
FCookies.Free;
FHistory.Free;
Inherited Destroy;
End;

Procedure TNeoWebViewFakeProvider.UpdateNavFlags;
Begin
FCanGoBack    := FHistIndex > 0;
FCanGoForward := (FHistIndex >= 0) And (FHistIndex < FHistory.Count - 1);
End;

Procedure TNeoWebViewFakeProvider.AttachToHost(Const aHostHandle : Pointer; Const aBounds : TRectF; Const aScale : Single);
Begin
FHostHandle := aHostHandle;
FBounds     := aBounds;
FScale      := aScale;
End;

Procedure TNeoWebViewFakeProvider.DetachFromHost;
Begin
FHostHandle := Nil;
FVisible    := False;
End;

Procedure TNeoWebViewFakeProvider.UpdateBounds(Const aBounds : TRectF; Const aScale : Single);
Begin
FBounds := aBounds;
FScale  := aScale;
End;

Procedure TNeoWebViewFakeProvider.SetVisible(Const aVisible : Boolean);
Begin
FVisible := aVisible;
End;

Procedure TNeoWebViewFakeProvider.LoadUrl(Const aUrl : String; Const aHeaders : TNeoWebHeaders);
Var
   LReq    : TNeoWebNavRequest;
   LAction : TNeoWebNavAction;
Begin
LReq.Url           := aUrl;
LReq.IsMainFrame   := True;
LReq.IsRedirect    := False;
LReq.IsUserGesture := True;
LAction := CheckNavigationPolicy(LReq);
If LAction <> TNeoWebNavAction.wnaAllow Then
   Exit;

FIsLoading  := True;
FProgress   := 0.1;
FCurrentUrl := aUrl;
FPageTitle  := aUrl;

If FHistIndex < FHistory.Count - 1 Then
   FHistory.DeleteRange(FHistIndex + 1, FHistory.Count - FHistIndex - 1);
FHistory.Add(aUrl);
FHistIndex := FHistory.Count - 1;
UpdateNavFlags;

If Assigned(FCallbacks.OnLoadStart) Then FCallbacks.OnLoadStart(aUrl);
If Assigned(FCallbacks.OnUrlChanged) Then FCallbacks.OnUrlChanged(aUrl);
If Assigned(FCallbacks.OnProgress) Then FCallbacks.OnProgress(0.5);
If Assigned(FCallbacks.OnTitleChanged) Then FCallbacks.OnTitleChanged(FPageTitle);
FProgress  := 1.0;
FIsLoading := False;
If Assigned(FCallbacks.OnProgress) Then FCallbacks.OnProgress(1.0);
If Assigned(FCallbacks.OnLoadFinish) Then FCallbacks.OnLoadFinish(aUrl);
End;

Procedure TNeoWebViewFakeProvider.LoadHtml(Const aHtml : String; Const aBaseUrl : String);
Var
   LLower : String;
   LP1    : Integer;
   LP2    : Integer;
Begin
FLastHtml   := aHtml;
FCurrentUrl := aBaseUrl;
If FCurrentUrl = '' Then
   FCurrentUrl := 'about:blank';
LLower := LowerCase(aHtml);
LP1    := Pos('<title>', LLower);
LP2    := Pos('</title>', LLower);
If (LP1 > 0) And (LP2 > LP1 + 7) Then
   FPageTitle := Trim(Copy(aHtml, LP1 + 7, LP2 - (LP1 + 7)))
Else
   FPageTitle := 'HTML';
FProgress  := 1.0;
FIsLoading := False;
If Assigned(FCallbacks.OnLoadStart) Then FCallbacks.OnLoadStart(FCurrentUrl);
If Assigned(FCallbacks.OnTitleChanged) Then FCallbacks.OnTitleChanged(FPageTitle);
If Assigned(FCallbacks.OnProgress) Then FCallbacks.OnProgress(1.0);
If Assigned(FCallbacks.OnLoadFinish) Then FCallbacks.OnLoadFinish(FCurrentUrl);
End;

Procedure TNeoWebViewFakeProvider.GoBack;
Begin
If FHistIndex <= 0 Then
   Exit;
Dec(FHistIndex);
FCurrentUrl := FHistory[FHistIndex];
FPageTitle  := FCurrentUrl;
UpdateNavFlags;
If Assigned(FCallbacks.OnUrlChanged) Then FCallbacks.OnUrlChanged(FCurrentUrl);
If Assigned(FCallbacks.OnLoadFinish) Then FCallbacks.OnLoadFinish(FCurrentUrl);
End;

Procedure TNeoWebViewFakeProvider.GoForward;
Begin
If (FHistIndex < 0) Or (FHistIndex >= FHistory.Count - 1) Then
   Exit;
Inc(FHistIndex);
FCurrentUrl := FHistory[FHistIndex];
FPageTitle  := FCurrentUrl;
UpdateNavFlags;
If Assigned(FCallbacks.OnUrlChanged) Then FCallbacks.OnUrlChanged(FCurrentUrl);
If Assigned(FCallbacks.OnLoadFinish) Then FCallbacks.OnLoadFinish(FCurrentUrl);
End;

Procedure TNeoWebViewFakeProvider.Reload;
Begin
If FCurrentUrl <> '' Then
   Begin
   If Assigned(FCallbacks.OnLoadStart) Then FCallbacks.OnLoadStart(FCurrentUrl);
   If Assigned(FCallbacks.OnLoadFinish) Then FCallbacks.OnLoadFinish(FCurrentUrl);
   End;
End;

Procedure TNeoWebViewFakeProvider.Stop;
Begin
FIsLoading := False;
End;

Procedure TNeoWebViewFakeProvider.EvalJS(Const aScript : String; Const aCallback : TProc<String>);
Begin
If Assigned(aCallback) Then
   Begin
   If SameText(Trim(aScript), 'document.title') Then
      aCallback(FPageTitle)
   Else
      aCallback('ok:' + aScript);
   End;
End;

Procedure TNeoWebViewFakeProvider.SetCookie(Const aUrl : String; Const aCookie : TNeoWebCookie);
Var
   I : Integer;
Begin
For I := 0 To FCookies.Count - 1 Do
   If SameText(FCookies[I].Name, aCookie.Name) And SameText(FCookies[I].Domain, aCookie.Domain) Then
      Begin
      FCookies[I] := aCookie;
      Exit;
      End;
FCookies.Add(aCookie);
End;

Procedure TNeoWebViewFakeProvider.GetCookies(Const aUrl : String; Const aCallback : TProc<TNeoWebCookies>);
Begin
If Assigned(aCallback) Then
   aCallback(FCookies.ToArray);
End;

Procedure TNeoWebViewFakeProvider.ClearCookies;
Begin
FCookies.Clear;
End;

Procedure TNeoWebViewFakeProvider.ClearCache;
Begin
End;

Procedure TNeoWebViewFakeProvider.ClearStorage;
Begin
End;

Procedure TNeoWebViewFakeProvider.SimulateJsMessage(Const aChannel, aPayload : String);
Var
   LObj : TJSONObject;
Begin
LObj := TJSONObject.Create;
Try
   LObj.AddPair('c', aChannel);
   LObj.AddPair('p', aPayload);
   DispatchJsBridgePayload(LObj.ToJSON);
Finally
   LObj.Free;
   End;
End;

Initialization
RegisterNeoWebViewProvider(TNeoWebViewFakeProvider, -100);

End.
