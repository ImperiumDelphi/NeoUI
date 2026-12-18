(*******************************************************************************
  NeoUI.Report.Preview - Widget Visualizador Interativo de Relatórios PDF (Skia)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Renderiza qualquer TNeoReportBuild / TNeoReport diretamente no ISkCanvas do
  NeoUI usando o mesmo motor vetorial da exportação PDF, com paginação,
  zoom, sombra de folha de papel e atalhos SaveToFile / Share.
*******************************************************************************)
Unit NeoUI.Report.Preview;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Theme,
   NeoUI.WidgetBase,
   NeoUI.TouchManager,
   NeoUI.PhysicalInertia,
   NeoUI.Report.Engine,
   NeoUI.Report;

Type
   TNeoReportPreview = Class(TNeoClickableWidget, INeoPhysicalInertiaListener)
   Private
      FBuild            : TNeoReportBuild;
      FOwnsBuild        : Boolean;
      FCurrentPage      : Integer;
      FZoom             : Single;
      FMinZoom          : Single;
      FMaxZoom          : Single;
      FFitWidth         : Boolean;
      FPanEnabled       : Boolean;
      FPinchZoomEnabled : Boolean;
      FPanX             : Single;
      FPanY             : Single;
      FDragging         : Boolean;
      FInertia          : TNeoPhysicalInertia;
      FLastInertiaPos   : TPointF;
      FStartZoomDist    : Single;
      FStartZoom        : Single;
      FStartPanX        : Single;
      FStartPanY        : Single;
      FDeskColor        : TAlphaColor;
      FDeskPaint        : ISkPaint;
      FImgPaint         : ISkPaint;
      FShPaint          : ISkPaint;
      FBdPaint          : ISkPaint;
      FPageCache        : ISkImage;
      FCachePage        : Integer;
      FCachePixW        : Integer;
      FCachePixH        : Integer;
      FOnPageChange     : TProc<Integer, Integer>;
      FOnZoomChange     : TProc<Single>;
      Procedure ClearBuild;
      Procedure InvalidatePageCache;
      Procedure EnsurePageCache(Const aPageSz : TSizeF; Const aScale : Single);
      Procedure NotifyPageChanged;
      Procedure NotifyZoomChanged;
      Function  CalcBaseScale(Const aPageSz : TSizeF) : Single;
      Procedure ClampPan;
      Procedure ApplyZoomAt(Const aNewZoom : Single; Const aAnchor : TPointF);
      { INeoPhysicalInertiaListener }
      Procedure OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
      Procedure OnPhysicalInertiaStopped;
   Protected
      Procedure ApplyThemeColors; Override;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function  TouchControl : TNeoTouchControl; Override;
      Procedure MouseEvent(aType : TNeoTouchType; aX, aY : Single); Override;

      Function LoadBuild(Const aBuild : TNeoReportBuild; Const aOwns : Boolean = True) : TNeoReportPreview;
      Function LoadReport(Const aReport : TNeoReport) : TNeoReportPreview;
      Function GoToPage(Const aPageIndex : Integer) : TNeoReportPreview;
      Function NextPage : TNeoReportPreview;
      Function PrevPage : TNeoReportPreview;
      Function Zoom(Const aFactor : Single) : TNeoReportPreview;
      Function ZoomRange(Const aMin, aMax : Single) : TNeoReportPreview;
      Function FitWidth(Const aValue : Boolean = True) : TNeoReportPreview;
      Function PanEnabled(Const aValue : Boolean = True) : TNeoReportPreview;
      Function PinchZoom(Const aValue : Boolean = True) : TNeoReportPreview;
      Function ResetView : TNeoReportPreview;
      Function OnPageChanged(Const aProc : TProc<Integer, Integer>) : TNeoReportPreview;
      Function OnZoomChanged(Const aProc : TProc<Single>) : TNeoReportPreview;

      Function SaveToFile(Const aFilePath : String) : String;
      Function Share(Const aTitle : String = 'Relatório PDF'; Const aFileName : String = '') : String;

      Function PageCount : Integer;
      Property CurrentPage : Integer Read FCurrentPage;
      Property PropZoom    : Single  Read FZoom;
      Property Build       : TNeoReportBuild Read FBuild;
   End;

Implementation

{ TNeoReportPreview }

Constructor TNeoReportPreview.Create;
Begin
Inherited Create;
FZoom             := 1.0;
FMinZoom          := 0.5;
FMaxZoom          := 4.0;
FFitWidth         := True;
FPanEnabled       := True;
FPinchZoomEnabled := True;
FCurrentPage      := 0;
FCachePage        := -1;
FDeskColor        := $FFE2E8F0;
FDeskPaint        := TSkPaint.Create;
FImgPaint         := TSkPaint.Create;
FImgPaint.AntiAlias := True;
FShPaint          := TSkPaint.Create;
FShPaint.AntiAlias   := True;
FShPaint.Color       := $38000000;
FShPaint.ImageFilter := TSkImageFilter.MakeDropShadowOnly(0, 4, 8, 8, $38000000);
FBdPaint          := TSkPaint.Create;
FBdPaint.AntiAlias   := True;
FBdPaint.Style       := TSkPaintStyle.Stroke;
FBdPaint.Color       := $33000000;
FBdPaint.StrokeWidth := 0.75;
FInertia             := TNeoPhysicalInertia.Create(Self).Friction(3.0);
ApplyThemeColors;
End;

Destructor TNeoReportPreview.Destroy;
Begin
FreeAndNil(FInertia);
ClearBuild;
Inherited Destroy;
End;

Procedure TNeoReportPreview.InvalidatePageCache;
Begin
FPageCache := Nil;
FCachePage := -1;
FCachePixW := 0;
FCachePixH := 0;
End;

Procedure TNeoReportPreview.EnsurePageCache(Const aPageSz : TSizeF; Const aScale : Single);
Const
   CMaxCacheDim = 2048.0;
Var
   LSceneScale : Single;
   LRatio      : Single;
   LPixW       : Integer;
   LPixH       : Integer;
   LInfo       : TSkImageInfo;
   LRender     : TNeoCoreRender;
   LGrContext  : IGrDirectContext;
   LSurf       : ISkSurface;
Begin
If (FBuild = Nil) Or (aPageSz.Width <= 0) Or (aPageSz.Height <= 0) Then
   Exit;

{ Durante pinça ativa reutiliza a textura GPU em cache a 120Hz; re-rasteriza ao soltar os dedos }
If (FStartZoomDist > 0) And (FPageCache <> Nil) And (FCachePage = FCurrentPage) Then
   Exit;

LSceneScale := 1.5;
If (PropScene <> Nil) And (PropScene.GetSceneScale > 0) Then
   LSceneScale := Max(1.0, PropScene.GetSceneScale);

LRatio := Min(aScale * LSceneScale,
   Min(CMaxCacheDim / aPageSz.Width, CMaxCacheDim / aPageSz.Height));
LPixW := Max(64, Round(aPageSz.Width  * LRatio));
LPixH := Max(64, Round(aPageSz.Height * LRatio));

If (FPageCache <> Nil) And (FCachePage = FCurrentPage) And
   (Abs(FCachePixW - LPixW) <= 24) And (Abs(FCachePixH - LPixH) <= 24) Then
   Exit;

FPageCache := Nil;
LInfo      := TSkImageInfo.Create(LPixW, LPixH);
LSurf      := Nil;
LGrContext := Nil;
LRender    := GetRenderContext;
If LRender <> Nil Then
   LGrContext := LRender.GrContext;
If LGrContext <> Nil Then
   LSurf := TSkSurface.MakeRenderTarget(LGrContext, True, LInfo);
If LSurf = Nil Then
   LSurf := TSkSurface.MakeRaster(LInfo);
If LSurf = Nil Then
   Exit;
LSurf.Canvas.Clear(TAlphaColors.White);
LSurf.Canvas.Scale(LPixW / aPageSz.Width, LPixH / aPageSz.Height);
FBuild.RenderPageToCanvas(FCurrentPage, LSurf.Canvas);
FPageCache := LSurf.MakeImageSnapshot;
FCachePage := FCurrentPage;
FCachePixW := LPixW;
FCachePixH := LPixH;
End;

Procedure TNeoReportPreview.ClearBuild;
Begin
InvalidatePageCache;
If FOwnsBuild And (FBuild <> Nil) Then
   FreeAndNil(FBuild)
Else
   FBuild := Nil;
FOwnsBuild := False;
End;

Procedure TNeoReportPreview.NotifyPageChanged;
Begin
If Assigned(FOnPageChange) Then
   FOnPageChange(FCurrentPage + 1, PageCount);
End;

Procedure TNeoReportPreview.NotifyZoomChanged;
Begin
If Assigned(FOnZoomChange) Then
   FOnZoomChange(FZoom);
End;

Function TNeoReportPreview.CalcBaseScale(Const aPageSz : TSizeF) : Single;
Const
   CPad = 16.0;
Var
   LAvailW : Single;
   LAvailH : Single;
Begin
LAvailW := Max(40.0, PropWidth - 2 * CPad);
LAvailH := Max(40.0, PropHeight - 2 * CPad);
If FFitWidth Then
   Result := Min(LAvailW / aPageSz.Width, LAvailH / aPageSz.Height)
Else
   Result := 1.0;
End;

Procedure TNeoReportPreview.ClampPan;
Const
   CPad = 16.0;
Var
   LPageSz : TSizeF;
   LScale  : Single;
   LDrawW  : Single;
   LDrawH  : Single;
   LMaxX   : Single;
   LMaxY   : Single;
Begin
If (FBuild = Nil) Or (FBuild.PageCount = 0) Then
   Begin
   FPanX := 0;
   FPanY := 0;
   Exit;
   End;
FCurrentPage := EnsureRange(FCurrentPage, 0, FBuild.PageCount - 1);
LPageSz := FBuild.PageSizePt(FCurrentPage);
If (LPageSz.Width <= 0) Or (LPageSz.Height <= 0) Then
   Begin
   FPanX := 0;
   FPanY := 0;
   Exit;
   End;
LScale := Max(0.2, CalcBaseScale(LPageSz) * FZoom);
LDrawW := LPageSz.Width * LScale;
LDrawH := LPageSz.Height * LScale;

If LDrawW + 2 * CPad <= PropWidth Then
   FPanX := 0
Else
   Begin
   LMaxX := (LDrawW - PropWidth) * 0.5 + CPad;
   FPanX := EnsureRange(FPanX, -LMaxX, LMaxX);
   End;

If LDrawH + 2 * CPad <= PropHeight Then
   FPanY := 0
Else
   Begin
   LMaxY := (LDrawH - PropHeight) * 0.5 + CPad;
   FPanY := EnsureRange(FPanY, -LMaxY, LMaxY);
   End;
End;

Procedure TNeoReportPreview.ApplyZoomAt(Const aNewZoom : Single; Const aAnchor : TPointF);
Var
   LPageSz  : TSizeF;
   LBase    : Single;
   LOldW    : Single;
   LOldH    : Single;
   LNewW    : Single;
   LNewH    : Single;
   LOldX    : Single;
   LOldY    : Single;
   LU, LV   : Single;
   LZoom    : Single;
Begin
LZoom := EnsureRange(aNewZoom, FMinZoom, FMaxZoom);
If SameValue(LZoom, FZoom, 0.0005) Then
   Exit;
If (FBuild = Nil) Or (FBuild.PageCount = 0) Then
   Begin
   FZoom := LZoom;
   NotifyZoomChanged;
   Exit;
   End;
LPageSz := FBuild.PageSizePt(EnsureRange(FCurrentPage, 0, FBuild.PageCount - 1));
If (LPageSz.Width <= 0) Or (LPageSz.Height <= 0) Then
   Begin
   FZoom := LZoom;
   ClampPan;
   NotifyZoomChanged;
   Exit;
   End;

LBase := CalcBaseScale(LPageSz);
LOldW := LPageSz.Width  * Max(0.2, LBase * FZoom);
LOldH := LPageSz.Height * Max(0.2, LBase * FZoom);
LOldX := (PropWidth  - LOldW) * 0.5 + FPanX;
LOldY := (PropHeight - LOldH) * 0.5 + FPanY;
LU    := (aAnchor.X - LOldX) / Max(1.0, LOldW);
LV    := (aAnchor.Y - LOldY) / Max(1.0, LOldH);

FZoom := LZoom;
LNewW := LPageSz.Width  * Max(0.2, LBase * FZoom);
LNewH := LPageSz.Height * Max(0.2, LBase * FZoom);
FPanX := aAnchor.X - (LU * LNewW) - (PropWidth  - LNewW) * 0.5;
FPanY := aAnchor.Y - (LV * LNewH) - (PropHeight - LNewH) * 0.5;
ClampPan;
NotifyZoomChanged;
End;

Procedure TNeoReportPreview.OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
Var
   LDx, LDy     : Single;
   LOldX, LOldY : Single;
Begin
LDx             := aNewPosition.X - FLastInertiaPos.X;
LDy             := aNewPosition.Y - FLastInertiaPos.Y;
FLastInertiaPos := aNewPosition;
LOldX           := FPanX;
LOldY           := FPanY;
FPanX           := FPanX + LDx;
FPanY           := FPanY + LDy;
ClampPan;
If (Not FDragging) And (FInertia <> Nil) And FInertia.Running And
   SameValue(FPanX, LOldX, 0.01) And SameValue(FPanY, LOldY, 0.01) Then
   FInertia.Stop;
InvalidateControl;
End;

Procedure TNeoReportPreview.OnPhysicalInertiaStopped;
Begin
InvalidateControl;
End;

Function TNeoReportPreview.TouchControl : TNeoTouchControl;
Begin
If FPanEnabled And FPinchZoomEnabled Then
   Result := TNeoTouchControl.tcScrollZoom
Else If FPanEnabled Then
   Result := TNeoTouchControl.tcScroll
Else If FPinchZoomEnabled Then
   Result := TNeoTouchControl.tcZoom
Else
   Result := TNeoTouchControl.tcClick;
End;

Procedure TNeoReportPreview.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
Var
   LDist : Single;
Begin
Inherited MouseEvent(aType, aX, aY);
If (FBuild = Nil) Or (FBuild.PageCount = 0) Then
   Exit;

Case aType Of
   TNeoTouchType.ttStartZoom:
      Begin
      If Not FPinchZoomEnabled Then
         Exit;
      FDragging := False;
      If FInertia <> Nil Then
         FInertia.Stop;
      TouchManager.ReleaseTouchCapture(Self);
      FStartZoomDist := TouchManager.GetGlobalMousePos.X;
      FStartZoom     := FZoom;
      FStartPanX     := FPanX;
      FStartPanY     := FPanY;
      End;

   TNeoTouchType.ttZoom:
      Begin
      If (Not FPinchZoomEnabled) Or (FStartZoomDist <= 0) Then
         Exit;
      LDist := TouchManager.GetGlobalMousePos.X;
      If LDist > 0 Then
         Begin
         FZoom := FStartZoom;
         FPanX := FStartPanX;
         FPanY := FStartPanY;
         ApplyZoomAt(FStartZoom * (LDist / FStartZoomDist), PointF(aX, aY));
         InvalidateControl;
         End;
      End;

   TNeoTouchType.ttEndZoom:
      Begin
      FStartZoomDist := 0;
      ClampPan;
      InvalidateControl;
      End;

   TNeoTouchType.ttDown:
      Begin
      If Not FPanEnabled Then
         Exit;
      FDragging       := True;
      FLastInertiaPos := PointF(aX, aY);
      If FInertia <> Nil Then
         FInertia.MouseDown(FLastInertiaPos);
      End;

   TNeoTouchType.ttMove:
      Begin
      If FPanEnabled And FDragging And (FInertia <> Nil) Then
         FInertia.MouseMove(PointF(aX, aY));
      End;

   TNeoTouchType.ttUp:
      Begin
      If FDragging Then
         Begin
         FDragging := False;
         If FInertia <> Nil Then
            FInertia.MouseUp(PointF(aX, aY));
         End;
      FStartZoomDist := 0;
      End;

   TNeoTouchType.ttCancel:
      Begin
      FDragging      := False;
      FStartZoomDist := 0;
      If FInertia <> Nil Then
         FInertia.Stop;
      End;
   End;
End;

Procedure TNeoReportPreview.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
If NeoTheme.Mode = TNeoThemeMode.tmDark Then
   FDeskColor := $FF0F172A
Else
   FDeskColor := $FFE2E8F0;
InvalidateControl;
End;

Procedure TNeoReportPreview.PaintBackground(Const aCanvas : ISkCanvas);
Var
   LPaint : ISkPaint;
Begin
LPaint := FDeskPaint;
LPaint.Color := FDeskColor;
aCanvas.DrawRect(TRectF.Create(0, 0, PropWidth, PropHeight), LPaint);
End;

Procedure TNeoReportPreview.PaintMidground(Const aCanvas : ISkCanvas);
Var
   LPageSz  : TSizeF;
   LScale   : Single;
   LDrawW   : Single;
   LDrawH   : Single;
   LOx, LOy : Single;
   LPaperR  : TRectF;
   LViewR   : TRectF;
Begin
If (FBuild = Nil) Or (FBuild.PageCount = 0) Then
   Exit;
FCurrentPage := EnsureRange(FCurrentPage, 0, FBuild.PageCount - 1);
LPageSz := FBuild.PageSizePt(FCurrentPage);
If (LPageSz.Width <= 0) Or (LPageSz.Height <= 0) Then
   Exit;

ClampPan;
LScale := Max(0.2, CalcBaseScale(LPageSz) * FZoom);
LDrawW := LPageSz.Width * LScale;
LDrawH := LPageSz.Height * LScale;
LOx    := (PropWidth  - LDrawW) * 0.5 + FPanX;
LOy    := (PropHeight - LDrawH) * 0.5 + FPanY;
LPaperR := TRectF.Create(LOx, LOy, LOx + LDrawW, LOy + LDrawH);
LViewR  := TRectF.Create(0, 0, PropWidth, PropHeight);

EnsurePageCache(LPageSz, LScale);

{ Recorta estritamente na área de apresentação do widget para nunca invadir toolbars/botões }
aCanvas.Save;
Try
   aCanvas.ClipRect(LViewR);

   { Sombra com blur apenas em repouso (durante pan/inércia/pinça evita passe Gaussian GPU) }
   If (Not FDragging) And (FStartZoomDist = 0) And
      ((FInertia = Nil) Or (Not FInertia.Running)) And
      ((LPaperR.Left > 0) Or (LPaperR.Top > 0) Or
       (LPaperR.Right < PropWidth) Or (LPaperR.Bottom < PropHeight)) Then
      aCanvas.DrawRoundRect(LPaperR, 3, 3, FShPaint);

   { Desenha a textura GPU em cache em 1 único draw call (120fps no pan/inércia/pinça) }
   If FPageCache <> Nil Then
      aCanvas.DrawImageRect(FPageCache, TRectF.Create(0, 0, FPageCache.Width, FPageCache.Height),
         LPaperR, TSkSamplingOptions.Medium, FImgPaint)
   Else
      Begin
      aCanvas.Save;
      Try
         aCanvas.ClipRect(LPaperR);
         aCanvas.Translate(LOx, LOy);
         aCanvas.Scale(LScale, LScale);
         FBuild.RenderPageToCanvas(FCurrentPage, aCanvas);
      Finally
         aCanvas.Restore;
         End;
      End;

   aCanvas.DrawRect(LPaperR, FBdPaint);
Finally
   aCanvas.Restore;
   End;
End;

Function TNeoReportPreview.LoadBuild(Const aBuild : TNeoReportBuild; Const aOwns : Boolean) : TNeoReportPreview;
Begin
If FInertia <> Nil Then
   FInertia.Stop;
ClearBuild;
FBuild       := aBuild;
FOwnsBuild   := aOwns;
FCurrentPage := 0;
FPanX        := 0;
FPanY        := 0;
InvalidateControl;
NotifyPageChanged;
Result := Self;
End;

Function TNeoReportPreview.LoadReport(Const aReport : TNeoReport) : TNeoReportPreview;
Begin
Result := Self;
If aReport <> Nil Then
   LoadBuild(aReport.Build, True);
End;

Function TNeoReportPreview.GoToPage(Const aPageIndex : Integer) : TNeoReportPreview;
Begin
Result := Self;
If (FBuild = Nil) Or (FBuild.PageCount = 0) Then
   Exit;
If FInertia <> Nil Then
   FInertia.Stop;
FCurrentPage := EnsureRange(aPageIndex, 0, FBuild.PageCount - 1);
FPanX        := 0;
FPanY        := 0;
ClampPan;
InvalidateControl;
NotifyPageChanged;
End;

Function TNeoReportPreview.NextPage : TNeoReportPreview;
Begin
Result := GoToPage(FCurrentPage + 1);
End;

Function TNeoReportPreview.PrevPage : TNeoReportPreview;
Begin
Result := GoToPage(FCurrentPage - 1);
End;

Function TNeoReportPreview.Zoom(Const aFactor : Single) : TNeoReportPreview;
Begin
FZoom := EnsureRange(aFactor, FMinZoom, FMaxZoom);
ClampPan;
InvalidateControl;
NotifyZoomChanged;
Result := Self;
End;

Function TNeoReportPreview.ZoomRange(Const aMin, aMax : Single) : TNeoReportPreview;
Begin
FMinZoom := Max(0.2, aMin);
FMaxZoom := Max(FMinZoom, aMax);
FZoom    := EnsureRange(FZoom, FMinZoom, FMaxZoom);
ClampPan;
InvalidateControl;
Result := Self;
End;

Function TNeoReportPreview.FitWidth(Const aValue : Boolean) : TNeoReportPreview;
Begin
FFitWidth := aValue;
ClampPan;
InvalidateControl;
Result := Self;
End;

Function TNeoReportPreview.PanEnabled(Const aValue : Boolean) : TNeoReportPreview;
Begin
FPanEnabled := aValue;
Result := Self;
End;

Function TNeoReportPreview.PinchZoom(Const aValue : Boolean) : TNeoReportPreview;
Begin
FPinchZoomEnabled := aValue;
Result := Self;
End;

Function TNeoReportPreview.ResetView : TNeoReportPreview;
Begin
If FInertia <> Nil Then
   FInertia.Stop;
FZoom := 1.0;
FPanX := 0;
FPanY := 0;
ClampPan;
InvalidateControl;
NotifyZoomChanged;
Result := Self;
End;

Function TNeoReportPreview.OnPageChanged(Const aProc : TProc<Integer, Integer>) : TNeoReportPreview;
Begin
FOnPageChange := aProc;
Result := Self;
End;

Function TNeoReportPreview.OnZoomChanged(Const aProc : TProc<Single>) : TNeoReportPreview;
Begin
FOnZoomChange := aProc;
Result := Self;
End;

Function TNeoReportPreview.PageCount : Integer;
Begin
If FBuild <> Nil Then
   Result := FBuild.PageCount
Else
   Result := 0;
End;

Function TNeoReportPreview.SaveToFile(Const aFilePath : String) : String;
Begin
If FBuild <> Nil Then
   Result := FBuild.SaveToFile(aFilePath)
Else
   Result := '';
End;

Function TNeoReportPreview.Share(Const aTitle, aFileName : String) : String;
Begin
If FBuild <> Nil Then
   Result := FBuild.Share(aTitle, aFileName)
Else
   Result := '';
End;

End.
