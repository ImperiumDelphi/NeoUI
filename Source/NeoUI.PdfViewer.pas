(*******************************************************************************
  NeoUI.PdfViewer - Widget Visualizador de PDF Multiplataforma (Skia 60fps)
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  Renderiza qualquer arquivo PDF (File, Stream, Bytes, Base64, URL) no canvas
  Skia do NeoUI usando decodificadores nativos do SO (zero airspace):
  - Cache LRU de páginas (ISkImage)
  - Modos de visualização: ContinuousVertical, ContinuousHorizontal, SinglePage, TwoPages
  - Modos de ajuste: FitWidth, FitPage, ActualSize
  - Filtros de leitura GPU: Normal, Night (inversão inteligente), Sepia
  - Zoom, Pan/Scroll, Rotação 90/180/270, Senha via PopUp NeoUI e Share
*******************************************************************************)
Unit NeoUI.PdfViewer;

Interface

Uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Classes,
   System.Math,
   System.Generics.Collections,
   System.Skia,
   NeoUI.Interfaces,
   NeoUI.Theme,
   NeoUI.WidgetBase,
   NeoUI.TouchManager,
   NeoUI.PhysicalInertia,
   NeoUI.PdfViewer.Provider;

Type
   TNeoPdfViewer = Class;

   { Mini-DSLs Fluentes (Regra 13) }
   TNeoPdfViewModePicker = Class
   Private
      FOwner : TNeoPdfViewer;
   Public
      Constructor Create(Const aOwner : TNeoPdfViewer);
      Function ContinuousVertical   : TNeoPdfViewer;
      Function ContinuousHorizontal : TNeoPdfViewer;
      Function SinglePage           : TNeoPdfViewer;
      Function TwoPages             : TNeoPdfViewer;
   End;

   TNeoPdfFitModePicker = Class
   Private
      FOwner : TNeoPdfViewer;
   Public
      Constructor Create(Const aOwner : TNeoPdfViewer);
      Function FitWidth   : TNeoPdfViewer;
      Function FitPage    : TNeoPdfViewer;
      Function ActualSize : TNeoPdfViewer;
   End;

   TNeoPdfReadingModePicker = Class
   Private
      FOwner : TNeoPdfViewer;
   Public
      Constructor Create(Const aOwner : TNeoPdfViewer);
      Function Normal : TNeoPdfViewer;
      Function Night  : TNeoPdfViewer;
      Function Sepia  : TNeoPdfViewer;
   End;

   TNeoPdfCacheEntry = Record
      PageIndex : Integer;
      PixelW    : Integer;
      PixelH    : Integer;
      Rotation  : Integer;
      Image     : ISkImage;
      LastUse   : UInt64;
   End;

   TNeoPdfViewer = Class(TNeoClickableWidget, INeoPhysicalInertiaListener)
   Private
      FProvider          : TNeoPdfProvider;
      FState             : TNeoPdfLoadState;
      FViewMode          : TNeoPdfViewMode;
      FFitMode           : TNeoPdfFitMode;
      FReadingMode       : TNeoPdfReadingMode;
      FCurrentPage       : Integer;
      FZoom              : Single;
      FMinZoom           : Single;
      FMaxZoom           : Single;
      FRotationDeg       : Integer;
      FScrollX           : Single;
      FScrollY           : Single;
      FPageGap           : Single;
      FShowToolbar       : Boolean;
      FPanEnabled        : Boolean;
      FPinchZoomEnabled  : Boolean;
      FDeskColor         : TAlphaColor;
      FDeskPaint         : ISkPaint;
      FImgPaint          : ISkPaint;
      FShPaint           : ISkPaint;
      FBdPaint           : ISkPaint;
      FPillPaint         : ISkPaint;
      FPillFont          : ISkFont;
      FMaxCachePages     : Integer;
      FCache             : TList<TNeoPdfCacheEntry>;
      FCacheTick         : UInt64;
      FPageInfos         : TArray<TNeoPdfPageInfo>;
      FLastSourceFile    : String;
      FLastSourceBytes   : TBytes;
      FLastError         : String;
      FDragging          : Boolean;
      FInertia           : TNeoPhysicalInertia;
      FLastInertiaPos    : TPointF;
      FStartZoomDist     : Single;
      FStartZoom         : Single;
      FStartScrollX      : Single;
      FStartScrollY      : Single;
      FViewModePicker    : TNeoPdfViewModePicker;
      FFitModePicker     : TNeoPdfFitModePicker;
      FReadingModePicker : TNeoPdfReadingModePicker;
      FOnLoaded          : TProc<Integer>;
      FOnPageChanged     : TProc<Integer, Integer>;
      FOnZoomChanged     : TProc<Single>;
      FOnError           : TProc<String>;
      FOnPasswordReq     : TProc<TProc<String>>;
      Procedure EnsureProvider;
      Procedure ClearCache;
      Procedure CachePageInfos;
      Function  GetPageImage(Const aPageIdx, aPixW, aPixH : Integer) : ISkImage;
      Function  MakeReadingColorFilter : ISkColorFilter;
      Function  CalcPageDrawSize(Const aPageIdx : Integer) : TSizeF;
      Procedure ClampScroll;
      Procedure SyncCurrentPageFromScroll;
      Procedure NotifyPageChanged;
      Procedure PromptPasswordDialog;
      Function  FinishOpen(Const aOk : Boolean) : Boolean;
      { INeoPhysicalInertiaListener }
      Procedure OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
      Procedure OnPhysicalInertiaStopped;
   Protected
      Procedure ApplyThemeColors; Override;
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintMidground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      Function  TouchControl : TNeoTouchControl; Override;
      Procedure MouseEvent(aType : TNeoTouchType; aX, aY : Single); Override;

      { Mini-DSLs }
      Function ViewMode    : TNeoPdfViewModePicker;
      Function FitMode     : TNeoPdfFitModePicker;
      Function ReadingMode : TNeoPdfReadingModePicker;

      { Carregamento }
      Function LoadFile(Const aFilePath : String; Const aPassword : String = '') : TNeoPdfViewer;
      Function LoadStream(Const aStream : TStream; Const aPassword : String = '') : TNeoPdfViewer;
      Function LoadBytes(Const aBytes : TBytes; Const aPassword : String = '') : TNeoPdfViewer;
      Function LoadBase64(Const aBase64 : String; Const aPassword : String = '') : TNeoPdfViewer;
      Function LoadUrl(Const aUrl : String; Const aPassword : String = '') : TNeoPdfViewer;
      Function Unlock(Const aPassword : String) : TNeoPdfViewer;
      Function CloseDocument : TNeoPdfViewer;

      { Navegação & Controle Programático }
      Function GoToPage(Const aPageIndex : Integer) : TNeoPdfViewer;
      Function NextPage : TNeoPdfViewer;
      Function PrevPage : TNeoPdfViewer;
      Function Zoom(Const aFactor : Single) : TNeoPdfViewer;
      Function ZoomRange(Const aMin, aMax : Single) : TNeoPdfViewer;
      Function ZoomIn(Const aStep : Single = 0.25) : TNeoPdfViewer;
      Function ZoomOut(Const aStep : Single = 0.25) : TNeoPdfViewer;
      Function PanEnabled(Const aValue : Boolean = True) : TNeoPdfViewer;
      Function PinchZoom(Const aValue : Boolean = True) : TNeoPdfViewer;
      Function ResetView : TNeoPdfViewer;
      Function Rotation(Const aDegrees : Integer) : TNeoPdfViewer;
      Function RotateClockwise : TNeoPdfViewer;
      Function RotateCounterClockwise : TNeoPdfViewer;
      Function ShowToolbar(Const aValue : Boolean = True) : TNeoPdfViewer;
      Function MaxCachePages(Const aCount : Integer) : TNeoPdfViewer;
      Function PageGap(Const aPt : Single) : TNeoPdfViewer;

      { Exportação / Share }
      Function SaveToFile(Const aDestPath : String) : String;
      Function Share(Const aTitle : String = 'Documento PDF'; Const aFileName : String = '') : String;

      { Eventos Fluentes }
      Function OnLoaded(Const aProc : TProc<Integer>) : TNeoPdfViewer;
      Function OnPageChanged(Const aProc : TProc<Integer, Integer>) : TNeoPdfViewer;
      Function OnZoomChanged(Const aProc : TProc<Single>) : TNeoPdfViewer;
      Function OnError(Const aProc : TProc<String>) : TNeoPdfViewer;
      Function OnPasswordRequired(Const aProc : TProc<TProc<String>>) : TNeoPdfViewer;

      { Estado }
      Function PageCount : Integer;
      Property Provider    : TNeoPdfProvider  Read FProvider;
      Property LoadState   : TNeoPdfLoadState Read FState;
      Property CurrentPage : Integer          Read FCurrentPage;
      Property PropZoom    : Single           Read FZoom;
      Property PropRotation: Integer          Read FRotationDeg;
      Property LastError   : String           Read FLastError;
   End;

Implementation

Uses
   System.IOUtils,
   System.NetEncoding,
   System.Net.HttpClient,
   {$IFDEF MSWINDOWS}
   NeoUI.PdfViewer.Windows,
   {$ENDIF}
   {$IFDEF ANDROID}
   NeoUI.PdfViewer.Android,
   {$ENDIF}
   {$IF Defined(IOS) Or Defined(MACOS)}
   NeoUI.PdfViewer.Apple,
   {$ENDIF}
   NeoUI.Report.Engine,
   NeoUI.Dialogs,
   NeoUI.Dialogs.PopUp,
   NeoUI.Text,
   NeoUI.Edit,
   NeoUI.Buttons;

{ Mini-DSL Pickers }

Constructor TNeoPdfViewModePicker.Create(Const aOwner : TNeoPdfViewer);
Begin Inherited Create; FOwner := aOwner; End;

Function TNeoPdfViewModePicker.ContinuousVertical : TNeoPdfViewer;
Begin FOwner.FViewMode := pvmContinuousVertical; FOwner.ClampScroll; FOwner.InvalidateControl; Result := FOwner; End;

Function TNeoPdfViewModePicker.ContinuousHorizontal : TNeoPdfViewer;
Begin FOwner.FViewMode := pvmContinuousHorizontal; FOwner.ClampScroll; FOwner.InvalidateControl; Result := FOwner; End;

Function TNeoPdfViewModePicker.SinglePage : TNeoPdfViewer;
Begin FOwner.FViewMode := pvmSinglePage; FOwner.FScrollX := 0; FOwner.FScrollY := 0; FOwner.InvalidateControl; Result := FOwner; End;

Function TNeoPdfViewModePicker.TwoPages : TNeoPdfViewer;
Begin FOwner.FViewMode := pvmTwoPages; FOwner.FScrollX := 0; FOwner.FScrollY := 0; FOwner.InvalidateControl; Result := FOwner; End;

Constructor TNeoPdfFitModePicker.Create(Const aOwner : TNeoPdfViewer);
Begin Inherited Create; FOwner := aOwner; End;

Function TNeoPdfFitModePicker.FitWidth : TNeoPdfViewer;
Begin FOwner.FFitMode := pfmFitWidth; FOwner.ClearCache; FOwner.InvalidateControl; Result := FOwner; End;

Function TNeoPdfFitModePicker.FitPage : TNeoPdfViewer;
Begin FOwner.FFitMode := pfmFitPage; FOwner.ClearCache; FOwner.InvalidateControl; Result := FOwner; End;

Function TNeoPdfFitModePicker.ActualSize : TNeoPdfViewer;
Begin FOwner.FFitMode := pfmActualSize; FOwner.ClearCache; FOwner.InvalidateControl; Result := FOwner; End;

Constructor TNeoPdfReadingModePicker.Create(Const aOwner : TNeoPdfViewer);
Begin Inherited Create; FOwner := aOwner; End;

Function TNeoPdfReadingModePicker.Normal : TNeoPdfViewer;
Begin FOwner.FReadingMode := prmNormal; FOwner.InvalidateControl; Result := FOwner; End;

Function TNeoPdfReadingModePicker.Night : TNeoPdfViewer;
Begin FOwner.FReadingMode := prmNight; FOwner.InvalidateControl; Result := FOwner; End;

Function TNeoPdfReadingModePicker.Sepia : TNeoPdfViewer;
Begin FOwner.FReadingMode := prmSepia; FOwner.InvalidateControl; Result := FOwner; End;

{ TNeoPdfViewer }

Constructor TNeoPdfViewer.Create;
Begin
Inherited Create;
FState             := plsIdle;
FViewMode          := pvmContinuousVertical;
FFitMode           := pfmFitWidth;
FReadingMode       := prmNormal;
FCurrentPage       := 0;
FZoom              := 1.0;
FMinZoom           := 0.25;
FMaxZoom           := 5.0;
FRotationDeg       := 0;
FPageGap           := 14.0;
FShowToolbar       := False;
FPanEnabled        := True;
FPinchZoomEnabled  := True;
FMaxCachePages     := 8;
FCache             := TList<TNeoPdfCacheEntry>.Create;
FViewModePicker    := TNeoPdfViewModePicker.Create(Self);
FFitModePicker     := TNeoPdfFitModePicker.Create(Self);
FReadingModePicker := TNeoPdfReadingModePicker.Create(Self);
FDeskPaint         := TSkPaint.Create;
FImgPaint          := TSkPaint.Create;
FImgPaint.AntiAlias := True;
FShPaint           := TSkPaint.Create;
FShPaint.AntiAlias   := True;
FShPaint.Color       := $33000000;
FShPaint.ImageFilter := TSkImageFilter.MakeDropShadowOnly(0, 3, 7, 7, $33000000);
FBdPaint           := TSkPaint.Create;
FBdPaint.AntiAlias   := True;
FBdPaint.Style       := TSkPaintStyle.Stroke;
FBdPaint.Color       := $28000000;
FBdPaint.StrokeWidth := 0.75;
FPillPaint         := TSkPaint.Create;
FPillPaint.AntiAlias := True;
FPillFont          := TSkFont.Create(TSkTypeface.MakeDefault, 11.5);
FInertia           := TNeoPhysicalInertia.Create(Self).Friction(3.0);
ApplyThemeColors;
End;

Destructor TNeoPdfViewer.Destroy;
Begin
FreeAndNil(FInertia);
FReadingModePicker.Free;
FFitModePicker.Free;
FViewModePicker.Free;
FCache.Free;
FreeAndNil(FProvider);
Inherited Destroy;
End;

Procedure TNeoPdfViewer.EnsureProvider;
Begin
If FProvider = Nil Then
   FProvider := CreateNeoPdfProvider;
End;

Procedure TNeoPdfViewer.ClearCache;
Begin
If FCache <> Nil Then
   FCache.Clear;
End;

Procedure TNeoPdfViewer.CachePageInfos;
Var
   I : Integer;
Begin
If (FProvider = Nil) Or (Not FProvider.IsOpen) Then
   Begin
   SetLength(FPageInfos, 0);
   Exit;
   End;
SetLength(FPageInfos, FProvider.PageCount);
For I := 0 To FProvider.PageCount - 1 Do
   FPageInfos[I] := FProvider.GetPageInfo(I);
End;

Function TNeoPdfViewer.GetPageImage(Const aPageIdx, aPixW, aPixH : Integer) : ISkImage;
Var
   I         : Integer;
   LEntry    : TNeoPdfCacheEntry;
   LOldest   : Integer;
   LMinTick  : UInt64;
   LImg      : ISkImage;
Begin
Result := Nil;
If (FProvider = Nil) Or (Not FProvider.IsOpen) Or (aPageIdx < 0) Or (aPageIdx >= FProvider.PageCount) Then
   Exit;

Inc(FCacheTick);
For I := 0 To FCache.Count - 1 Do
   Begin
   LEntry := FCache[I];
   If (LEntry.PageIndex = aPageIdx) And (LEntry.Rotation = FRotationDeg) And
      (Abs(LEntry.PixelW - aPixW) <= 16) And (Abs(LEntry.PixelH - aPixH) <= 16) Then
      Begin
      LEntry.LastUse := FCacheTick;
      FCache[I] := LEntry;
      Exit(LEntry.Image);
      End;
   End;

LImg := FProvider.RenderPage(aPageIdx, aPixW, aPixH, FRotationDeg);
If LImg = Nil Then
   Exit;

If FCache.Count >= Max(2, FMaxCachePages) Then
   Begin
   LOldest  := 0;
   LMinTick := FCache[0].LastUse;
   For I := 1 To FCache.Count - 1 Do
      If FCache[I].LastUse < LMinTick Then
         Begin
         LMinTick := FCache[I].LastUse;
         LOldest  := I;
         End;
   FCache.Delete(LOldest);
   End;

LEntry.PageIndex := aPageIdx;
LEntry.PixelW    := aPixW;
LEntry.PixelH    := aPixH;
LEntry.Rotation  := FRotationDeg;
LEntry.Image     := LImg;
LEntry.LastUse   := FCacheTick;
FCache.Add(LEntry);
Result := LImg;
End;

Function TNeoPdfViewer.MakeReadingColorFilter : ISkColorFilter;
Var
   LM : TSkColorMatrix;
Begin
Result := Nil;
Case FReadingMode Of
   prmNight:
      Begin
      { Inversão suave de luminância para leitura noturna confortável }
      LM := TSkColorMatrix.Create(
         -0.86,  0.00,  0.00, 0, 0.92,
          0.00, -0.86,  0.00, 0, 0.92,
          0.00,  0.00, -0.84, 0, 0.95,
          0.00,  0.00,  0.00, 1, 0.00);
      Result := TSkColorFilter.MakeMatrix(LM);
      End;
   prmSepia:
      Begin
      LM := TSkColorMatrix.Create(
         0.96, 0.04, 0.00, 0, 0.02,
         0.02, 0.92, 0.02, 0, 0.01,
         0.00, 0.02, 0.80, 0, 0.00,
         0.00, 0.00, 0.00, 1, 0.00);
      Result := TSkColorFilter.MakeMatrix(LM);
      End;
   End;
End;

Function TNeoPdfViewer.CalcPageDrawSize(Const aPageIdx : Integer) : TSizeF;
Var
   LPtW, LPtH : Single;
   LAvailW    : Single;
   LAvailH    : Single;
   LScale     : Single;
   LTmp       : Single;
Begin
If (aPageIdx >= 0) And (aPageIdx <= High(FPageInfos)) Then
   Begin
   LPtW := Max(72.0, FPageInfos[aPageIdx].WidthPt);
   LPtH := Max(72.0, FPageInfos[aPageIdx].HeightPt);
   End
Else
   Begin
   LPtW := 595.28;
   LPtH := 841.89;
   End;

If ((FRotationDeg Mod 180) <> 0) Then
   Begin
   LTmp := LPtW;
   LPtW := LPtH;
   LPtH := LTmp;
   End;

LAvailW := Max(60.0, PropWidth - 2 * FPageGap);
LAvailH := Max(60.0, PropHeight - 2 * FPageGap);
If FViewMode = pvmTwoPages Then
   LAvailW := Max(60.0, (PropWidth - 3 * FPageGap) * 0.5);

Case FFitMode Of
   pfmFitPage:   LScale := Min(LAvailW / LPtW, LAvailH / LPtH) * FZoom;
   pfmActualSize:LScale := FZoom;
Else
   LScale := (LAvailW / LPtW) * FZoom;
   End;
LScale := Max(0.2, LScale);
Result := TSizeF.Create(LPtW * LScale, LPtH * LScale);
End;

Procedure TNeoPdfViewer.ClampScroll;
Var
   I       : Integer;
   LTotH   : Single;
   LTotW   : Single;
   LSz     : TSizeF;
   LMaxX   : Single;
   LMaxY   : Single;
Begin
If (FProvider = Nil) Or (Not FProvider.IsOpen) Or (FProvider.PageCount = 0) Then
   Begin
   FScrollX := 0;
   FScrollY := 0;
   Exit;
   End;

If FViewMode = pvmContinuousVertical Then
   Begin
   LTotH := FPageGap;
   LMaxX := 0;
   For I := 0 To FProvider.PageCount - 1 Do
      Begin
      LSz   := CalcPageDrawSize(I);
      LTotH := LTotH + LSz.Height + FPageGap;
      LMaxX := Max(LMaxX, LSz.Width + 2 * FPageGap - PropWidth);
      End;
   LMaxY    := Max(0.0, LTotH - PropHeight);
   FScrollY := EnsureRange(FScrollY, 0.0, LMaxY);
   FScrollX := EnsureRange(FScrollX, 0.0, Max(0.0, LMaxX));
   End
Else If FViewMode = pvmContinuousHorizontal Then
   Begin
   LTotW := FPageGap;
   LMaxY := 0;
   For I := 0 To FProvider.PageCount - 1 Do
      Begin
      LSz   := CalcPageDrawSize(I);
      LTotW := LTotW + LSz.Width + FPageGap;
      LMaxY := Max(LMaxY, LSz.Height + 2 * FPageGap - PropHeight);
      End;
   LMaxX    := Max(0.0, LTotW - PropWidth);
   FScrollX := EnsureRange(FScrollX, 0.0, LMaxX);
   FScrollY := EnsureRange(FScrollY, 0.0, Max(0.0, LMaxY));
   End
Else
   Begin
   LSz      := CalcPageDrawSize(FCurrentPage);
   FScrollX := EnsureRange(FScrollX, 0.0, Max(0.0, LSz.Width + 2 * FPageGap - PropWidth));
   FScrollY := EnsureRange(FScrollY, 0.0, Max(0.0, LSz.Height + 2 * FPageGap - PropHeight));
   End;
End;

Procedure TNeoPdfViewer.SyncCurrentPageFromScroll;
Var
   I      : Integer;
   LPos   : Single;
   LSz    : TSizeF;
   LNew   : Integer;
   LCent  : Single;
Begin
If (FProvider = Nil) Or (Not FProvider.IsOpen) Or (FProvider.PageCount = 0) Then
   Exit;
LNew := FCurrentPage;
If FViewMode = pvmContinuousVertical Then
   Begin
   LCent := FScrollY + PropHeight * 0.45;
   LPos  := FPageGap;
   For I := 0 To FProvider.PageCount - 1 Do
      Begin
      LSz := CalcPageDrawSize(I);
      If LCent <= LPos + LSz.Height + FPageGap * 0.5 Then
         Begin
         LNew := I;
         Break;
         End;
      LPos := LPos + LSz.Height + FPageGap;
      End;
   End
Else If FViewMode = pvmContinuousHorizontal Then
   Begin
   LCent := FScrollX + PropWidth * 0.45;
   LPos  := FPageGap;
   For I := 0 To FProvider.PageCount - 1 Do
      Begin
      LSz := CalcPageDrawSize(I);
      If LCent <= LPos + LSz.Width + FPageGap * 0.5 Then
         Begin
         LNew := I;
         Break;
         End;
      LPos := LPos + LSz.Width + FPageGap;
      End;
   End;
If LNew <> FCurrentPage Then
   Begin
   FCurrentPage := LNew;
   NotifyPageChanged;
   End;
End;

Procedure TNeoPdfViewer.NotifyPageChanged;
Begin
If Assigned(FOnPageChanged) Then
   FOnPageChanged(FCurrentPage + 1, PageCount);
End;

Procedure TNeoPdfViewer.PromptPasswordDialog;
Var
   LTit   : TNeoText;
   LEdit  : TNeoEdit;
   LBtnOk : TNeoTextButton;
   LBtnCn : TNeoTextButton;
   LRow   : TNeoWidget;
Begin
If Assigned(FOnPasswordReq) Then
   Begin
   FOnPasswordReq(Procedure(aPwd : String)
      Begin
      Unlock(aPwd);
      End);
   Exit;
   End;

LTit := TNeoText.Create;
LTit.Text.Font.Size(15).Weight.Bold.Done.Done.Caption('PDF protegido por senha').Align.Top.Height(28).Margins(16, 14, 16, 6);

LEdit := TNeoEdit.Create;
LEdit.TextPrompt('Digite a senha do documento').Password(True).Prompt.Inner.Align.Top.Height(48).Margins(16, 4, 16, 10);

LBtnCn := TNeoTextButton.Create;
LBtnCn.Caption('Cancelar').OnClick(Procedure Begin Dialogs.PopUp('PopNeoPdfPwd').Hide; End)
   .Role.Secondary.Align.Left.Width(100).Margins(0, 0, 8, 0);

LBtnOk := TNeoTextButton.Create;
LBtnOk.Caption('Abrir').OnClick(Procedure
   Var
      LPwd : String;
   Begin
   LPwd := LEdit.PropText;
   Dialogs.PopUp('PopNeoPdfPwd').Hide;
   Unlock(LPwd);
   End).Role.Accent.Align.Client;

LRow := TNeoWidget.Create;
LRow.Align.Top.Height(40).Margins(16, 0, 16, 14).Children([LBtnCn, LBtnOk]);

Dialogs.PopUp('PopNeoPdfPwd')
   .Presentation.AppBar(False).Radius(14).ScreenMargins(24).Center.Fade.DimmerFade.Done
   .AutoHeight
   .Children([LTit, LEdit, LRow])
   .Show;
End;

Function TNeoPdfViewer.FinishOpen(Const aOk : Boolean) : Boolean;
Begin
Result := aOk;
ClearCache;
FCurrentPage := 0;
FScrollX     := 0;
FScrollY     := 0;
If aOk Then
   Begin
   FState     := plsReady;
   FLastError := '';
   CachePageInfos;
   If Assigned(FOnLoaded) Then
      FOnLoaded(PageCount);
   NotifyPageChanged;
   End
Else If (FProvider <> Nil) And FProvider.NeedsPassword Then
   Begin
   FState     := plsPasswordRequired;
   FLastError := FProvider.LastError;
   PromptPasswordDialog;
   End
Else
   Begin
   FState := plsError;
   If FProvider <> Nil Then
      FLastError := FProvider.LastError
   Else
      FLastError := 'Erro ao abrir PDF.';
   If Assigned(FOnError) Then
      FOnError(FLastError);
   End;
InvalidateControl;
End;

Procedure TNeoPdfViewer.ApplyThemeColors;
Begin
Inherited ApplyThemeColors;
If NeoTheme.Mode = TNeoThemeMode.tmDark Then
   FDeskColor := $FF0F172A
Else
   FDeskColor := $FFE2E8F0;
InvalidateControl;
End;

Procedure TNeoPdfViewer.PaintBackground(Const aCanvas : ISkCanvas);
Var
   LPaint : ISkPaint;
Begin
LPaint := FDeskPaint;
LPaint.Color := FDeskColor;
aCanvas.DrawRect(TRectF.Create(0, 0, PropWidth, PropHeight), LPaint);
End;

Procedure TNeoPdfViewer.PaintMidground(Const aCanvas : ISkCanvas);
Var
   LFilter   : ISkColorFilter;
   LImgPaint : ISkPaint;
   LShPaint  : ISkPaint;
   LBdPaint  : ISkPaint;
   I         : Integer;
   LPos      : Single;
   LSz       : TSizeF;
   LRect     : TRectF;
   LImg      : ISkImage;
   LScaleDPI : Single;

   Procedure DrawSinglePageAt(Const aIdx : Integer; Const aTarget : TRectF);
   Var
      LPixW, LPixH : Integer;
   Begin
   aCanvas.DrawRoundRect(aTarget, 3, 3, LShPaint);
   LPixW := Min(2400, Max(64, Round(aTarget.Width * LScaleDPI)));
   LPixH := Min(3200, Max(64, Round(aTarget.Height * LScaleDPI)));
   LImg  := GetPageImage(aIdx, LPixW, LPixH);
   If LImg <> Nil Then
      aCanvas.DrawImageRect(LImg, TRectF.Create(0, 0, LImg.Width, LImg.Height), aTarget,
         TSkSamplingOptions.Medium, LImgPaint)
   Else
      Begin
      Var LWhite : ISkPaint := FDeskPaint;
      LWhite.Color := TAlphaColors.White;
      aCanvas.DrawRect(aTarget, LWhite);
      End;
   aCanvas.DrawRect(aTarget, LBdPaint);
   End;

Begin
If (FState <> plsReady) Or (FProvider = Nil) Or (FProvider.PageCount = 0) Then
   Exit;

LScaleDPI := 1.5;
If (PropScene <> Nil) And (PropScene.GetSceneScale > 0) Then
   LScaleDPI := Max(1.0, PropScene.GetSceneScale);

LFilter := MakeReadingColorFilter;
LImgPaint := FImgPaint;
LImgPaint.ColorFilter := Nil;
LImgPaint.AntiAlias := True;
If LFilter <> Nil Then
   LImgPaint.ColorFilter := LFilter;

LShPaint := FShPaint;
LBdPaint := FBdPaint;

aCanvas.Save;
Try
   aCanvas.ClipRect(TRectF.Create(0, 0, PropWidth, PropHeight));

   Case FViewMode Of
      pvmContinuousVertical:
         Begin
         LPos := FPageGap - FScrollY;
         For I := 0 To FProvider.PageCount - 1 Do
            Begin
            LSz := CalcPageDrawSize(I);
            If (LPos + LSz.Height >= -40) And (LPos <= PropHeight + 40) Then
               Begin
               LRect := TRectF.Create(
                  Max(FPageGap, (PropWidth - LSz.Width) * 0.5) - FScrollX,
                  LPos,
                  Max(FPageGap, (PropWidth - LSz.Width) * 0.5) - FScrollX + LSz.Width,
                  LPos + LSz.Height);
               DrawSinglePageAt(I, LRect);
               End;
            LPos := LPos + LSz.Height + FPageGap;
            End;
         End;

      pvmContinuousHorizontal:
         Begin
         LPos := FPageGap - FScrollX;
         For I := 0 To FProvider.PageCount - 1 Do
            Begin
            LSz := CalcPageDrawSize(I);
            If (LPos + LSz.Width >= -40) And (LPos <= PropWidth + 40) Then
               Begin
               LRect := TRectF.Create(
                  LPos,
                  Max(FPageGap, (PropHeight - LSz.Height) * 0.5) - FScrollY,
                  LPos + LSz.Width,
                  Max(FPageGap, (PropHeight - LSz.Height) * 0.5) - FScrollY + LSz.Height);
               DrawSinglePageAt(I, LRect);
               End;
            LPos := LPos + LSz.Width + FPageGap;
            End;
         End;

      pvmTwoPages:
         Begin
         LSz := CalcPageDrawSize(FCurrentPage);
         LRect := TRectF.Create(
            FPageGap - FScrollX,
            Max(FPageGap, (PropHeight - LSz.Height) * 0.5) - FScrollY,
            FPageGap - FScrollX + LSz.Width,
            Max(FPageGap, (PropHeight - LSz.Height) * 0.5) - FScrollY + LSz.Height);
         DrawSinglePageAt(FCurrentPage, LRect);
         If FCurrentPage + 1 < FProvider.PageCount Then
            Begin
            LRect.Offset(LSz.Width + FPageGap, 0);
            DrawSinglePageAt(FCurrentPage + 1, LRect);
            End;
         End;
   Else
      Begin
      LSz := CalcPageDrawSize(FCurrentPage);
      LRect := TRectF.Create(
         Max(FPageGap, (PropWidth - LSz.Width) * 0.5) - FScrollX,
         Max(FPageGap, (PropHeight - LSz.Height) * 0.5) - FScrollY,
         Max(FPageGap, (PropWidth - LSz.Width) * 0.5) - FScrollX + LSz.Width,
         Max(FPageGap, (PropHeight - LSz.Height) * 0.5) - FScrollY + LSz.Height);
      DrawSinglePageAt(FCurrentPage, LRect);
      End;
      End;
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoPdfViewer.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LPillR  : TRectF;
   LPaint  : ISkPaint;
   LFont   : ISkFont;
   LTxt    : String;
   LBounds : TRectF;
Begin
If (Not FShowToolbar) Or (FState <> plsReady) Or (PageCount <= 0) Then
   Exit;
LTxt   := Format('%d / %d  ·  %d%%', [FCurrentPage + 1, PageCount, Round(FZoom * 100)]);
LFont  := FPillFont;
LFont.MeasureText(LTxt, LBounds);
LPillR := TRectF.Create(
   (PropWidth - LBounds.Width - 24) * 0.5,
   PropHeight - 36,
   (PropWidth + LBounds.Width + 24) * 0.5,
   PropHeight - 10);

LPaint := FPillPaint;
LPaint.AntiAlias := True;
LPaint.Color     := $CC0F172A;
aCanvas.DrawRoundRect(LPillR, 13, 13, LPaint);

LPaint.Color := TAlphaColors.White;
aCanvas.DrawSimpleText(LTxt, LPillR.CenterPoint.X - LBounds.Width * 0.5,
   LPillR.CenterPoint.Y + LBounds.Height * 0.35, LFont, LPaint);
End;

Procedure TNeoPdfViewer.OnPhysicalInertiaChanged(Const aNewPosition : TPointF);
Var
   LDx, LDy     : Single;
   LOldX, LOldY : Single;
Begin
LDx             := aNewPosition.X - FLastInertiaPos.X;
LDy             := aNewPosition.Y - FLastInertiaPos.Y;
FLastInertiaPos := aNewPosition;
LOldX           := FScrollX;
LOldY           := FScrollY;
FScrollX        := FScrollX - LDx;
FScrollY        := FScrollY - LDy;
ClampScroll;
SyncCurrentPageFromScroll;
If (Not FDragging) And (FInertia <> Nil) And FInertia.Running And
   SameValue(FScrollX, LOldX, 0.01) And SameValue(FScrollY, LOldY, 0.01) Then
   FInertia.Stop;
InvalidateControl;
End;

Procedure TNeoPdfViewer.OnPhysicalInertiaStopped;
Begin
InvalidateControl;
End;

Function TNeoPdfViewer.TouchControl : TNeoTouchControl;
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

Procedure TNeoPdfViewer.MouseEvent(aType : TNeoTouchType; aX, aY : Single);
Var
   LDist    : Single;
   LNewZoom : Single;
   LRatio   : Single;
Begin
Inherited MouseEvent(aType, aX, aY);
If FState <> plsReady Then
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
      FStartScrollX  := FScrollX;
      FStartScrollY  := FScrollY;
      End;
   TNeoTouchType.ttZoom:
      Begin
      If (Not FPinchZoomEnabled) Or (FStartZoomDist <= 0) Then
         Exit;
      LDist := TouchManager.GetGlobalMousePos.X;
      If LDist > 0 Then
         Begin
         LNewZoom := EnsureRange(FStartZoom * (LDist / FStartZoomDist), FMinZoom, FMaxZoom);
         If Not SameValue(LNewZoom, FZoom, 0.0005) Then
            Begin
            LRatio   := LNewZoom / Max(0.01, FStartZoom);
            FZoom    := LNewZoom;
            FScrollX := (FStartScrollX + aX) * LRatio - aX;
            FScrollY := (FStartScrollY + aY) * LRatio - aY;
            ClampScroll;
            SyncCurrentPageFromScroll;
            If Assigned(FOnZoomChanged) Then
               FOnZoomChanged(FZoom);
            InvalidateControl;
            End;
         End;
      End;
   TNeoTouchType.ttEndZoom:
      Begin
      FStartZoomDist := 0;
      ClampScroll;
      SyncCurrentPageFromScroll;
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

{ Mini-DSL accessors }

Function TNeoPdfViewer.ViewMode : TNeoPdfViewModePicker;       Begin Result := FViewModePicker; End;
Function TNeoPdfViewer.FitMode : TNeoPdfFitModePicker;         Begin Result := FFitModePicker; End;
Function TNeoPdfViewer.ReadingMode : TNeoPdfReadingModePicker; Begin Result := FReadingModePicker; End;

{ Carregamento }

Function TNeoPdfViewer.LoadFile(Const aFilePath, aPassword : String) : TNeoPdfViewer;
Begin
Result := Self;
EnsureProvider;
FState           := plsLoading;
FLastSourceFile  := aFilePath;
FLastSourceBytes := Nil;
FinishOpen(FProvider.OpenFile(aFilePath, aPassword));
End;

Function TNeoPdfViewer.LoadStream(Const aStream : TStream; Const aPassword : String) : TNeoPdfViewer;
Var
   LBytes : TBytes;
Begin
Result := Self;
If aStream = Nil Then
   Exit;
SetLength(LBytes, aStream.Size);
If aStream.Size > 0 Then
   Begin
   aStream.Position := 0;
   aStream.ReadBuffer(LBytes[0], aStream.Size);
   End;
LoadBytes(LBytes, aPassword);
End;

Function TNeoPdfViewer.LoadBytes(Const aBytes : TBytes; Const aPassword : String) : TNeoPdfViewer;
Var
   LCopy : TBytes;
Begin
Result := Self;
EnsureProvider;
FState           := plsLoading;
FLastSourceFile  := '';
LCopy            := Copy(aBytes);
FLastSourceBytes := LCopy;
FinishOpen(FProvider.OpenBytes(FLastSourceBytes, aPassword));
End;

Function TNeoPdfViewer.LoadBase64(Const aBase64, aPassword : String) : TNeoPdfViewer;
Var
   LRaw   : String;
   LP     : Integer;
   LBytes : TBytes;
Begin
Result := Self;
LRaw   := Trim(aBase64);
LP     := System.Pos('base64,', LRaw);
If LP > 0 Then
   LRaw := Copy(LRaw, LP + 7, MaxInt);
LBytes := TNetEncoding.Base64.DecodeStringToBytes(LRaw);
LoadBytes(LBytes, aPassword);
End;

Function TNeoPdfViewer.LoadUrl(Const aUrl, aPassword : String) : TNeoPdfViewer;
Var
   LUrl : String;
   LPwd : String;
Begin
Result := Self;
LUrl   := Trim(aUrl);
LPwd   := aPassword;
If LUrl = '' Then
   Exit;
FState := plsLoading;
InvalidateControl;
TThread.CreateAnonymousThread(
   Procedure
   Var
      LHttp   : THTTPClient;
      LMem    : TMemoryStream;
      LResp   : IHTTPResponse;
      LBytes  : TBytes;
      LErr    : String;
   Begin
   LBytes := Nil;
   LErr   := '';
   LHttp  := THTTPClient.Create;
   LMem   := TMemoryStream.Create;
   Try
      Try
         LResp := LHttp.Get(LUrl, LMem);
         If (LResp <> Nil) And (LResp.StatusCode >= 200) And (LResp.StatusCode < 300) And (LMem.Size > 0) Then
            Begin
            SetLength(LBytes, LMem.Size);
            Move(LMem.Memory^, LBytes[0], LMem.Size);
            End
         Else
            LErr := 'Falha ao baixar PDF (HTTP ' + IntToStr(LResp.StatusCode) + ').';
      Except
         On E : Exception Do
            LErr := E.Message;
         End;
   Finally
      LMem.Free;
      LHttp.Free;
      End;

   TThread.Queue(Nil, TThreadProcedure(
      Procedure
      Begin
      If Length(LBytes) > 0 Then
         LoadBytes(LBytes, LPwd)
      Else
         Begin
         FState     := plsError;
         FLastError := LErr;
         If Assigned(FOnError) Then
            FOnError(FLastError);
         InvalidateControl;
         End;
      End));
   End).Start;
End;

Function TNeoPdfViewer.Unlock(Const aPassword : String) : TNeoPdfViewer;
Begin
Result := Self;
If FLastSourceFile <> '' Then
   LoadFile(FLastSourceFile, aPassword)
Else If Length(FLastSourceBytes) > 0 Then
   LoadBytes(FLastSourceBytes, aPassword);
End;

Function TNeoPdfViewer.CloseDocument : TNeoPdfViewer;
Begin
Result := Self;
If FInertia <> Nil Then
   FInertia.Stop;
ClearCache;
If FProvider <> Nil Then
   FProvider.Close;
SetLength(FPageInfos, 0);
FState       := plsIdle;
FCurrentPage := 0;
FScrollX     := 0;
FScrollY     := 0;
InvalidateControl;
End;

{ Navegação & Controle Programático }

Function TNeoPdfViewer.GoToPage(Const aPageIndex : Integer) : TNeoPdfViewer;
Var
   I    : Integer;
   LPos : Single;
Begin
Result := Self;
If PageCount = 0 Then
   Exit;
If FInertia <> Nil Then
   FInertia.Stop;
FCurrentPage := EnsureRange(aPageIndex, 0, PageCount - 1);
If FViewMode = pvmContinuousVertical Then
   Begin
   LPos := FPageGap;
   For I := 0 To FCurrentPage - 1 Do
      LPos := LPos + CalcPageDrawSize(I).Height + FPageGap;
   FScrollY := LPos - FPageGap;
   ClampScroll;
   End
Else If FViewMode = pvmContinuousHorizontal Then
   Begin
   LPos := FPageGap;
   For I := 0 To FCurrentPage - 1 Do
      LPos := LPos + CalcPageDrawSize(I).Width + FPageGap;
   FScrollX := LPos - FPageGap;
   ClampScroll;
   End
Else
   Begin
   FScrollX := 0;
   FScrollY := 0;
   End;
NotifyPageChanged;
InvalidateControl;
End;

Function TNeoPdfViewer.NextPage : TNeoPdfViewer;
Begin
If FViewMode = pvmTwoPages Then
   Result := GoToPage(FCurrentPage + 2)
Else
   Result := GoToPage(FCurrentPage + 1);
End;

Function TNeoPdfViewer.PrevPage : TNeoPdfViewer;
Begin
If FViewMode = pvmTwoPages Then
   Result := GoToPage(FCurrentPage - 2)
Else
   Result := GoToPage(FCurrentPage - 1);
End;

Function TNeoPdfViewer.Zoom(Const aFactor : Single) : TNeoPdfViewer;
Begin
FZoom := EnsureRange(aFactor, FMinZoom, FMaxZoom);
ClampScroll;
If Assigned(FOnZoomChanged) Then
   FOnZoomChanged(FZoom);
InvalidateControl;
Result := Self;
End;

Function TNeoPdfViewer.ZoomRange(Const aMin, aMax : Single) : TNeoPdfViewer;
Begin
FMinZoom := Max(0.2, aMin);
FMaxZoom := Max(FMinZoom, aMax);
FZoom    := EnsureRange(FZoom, FMinZoom, FMaxZoom);
ClampScroll;
InvalidateControl;
Result := Self;
End;

Function TNeoPdfViewer.ZoomIn(Const aStep : Single) : TNeoPdfViewer;
Begin Result := Zoom(FZoom + Abs(aStep)); End;

Function TNeoPdfViewer.ZoomOut(Const aStep : Single) : TNeoPdfViewer;
Begin Result := Zoom(FZoom - Abs(aStep)); End;

Function TNeoPdfViewer.PanEnabled(Const aValue : Boolean) : TNeoPdfViewer;
Begin
FPanEnabled := aValue;
Result := Self;
End;

Function TNeoPdfViewer.PinchZoom(Const aValue : Boolean) : TNeoPdfViewer;
Begin
FPinchZoomEnabled := aValue;
Result := Self;
End;

Function TNeoPdfViewer.ResetView : TNeoPdfViewer;
Begin
If FInertia <> Nil Then
   FInertia.Stop;
FZoom    := 1.0;
FScrollX := 0;
FScrollY := 0;
ClampScroll;
If Assigned(FOnZoomChanged) Then
   FOnZoomChanged(FZoom);
InvalidateControl;
Result := Self;
End;

Function TNeoPdfViewer.Rotation(Const aDegrees : Integer) : TNeoPdfViewer;
Begin
FRotationDeg := ((aDegrees Div 90) * 90 Mod 360 + 360) Mod 360;
ClearCache;
ClampScroll;
InvalidateControl;
Result := Self;
End;

Function TNeoPdfViewer.RotateClockwise : TNeoPdfViewer;
Begin Result := Rotation(FRotationDeg + 90); End;

Function TNeoPdfViewer.RotateCounterClockwise : TNeoPdfViewer;
Begin Result := Rotation(FRotationDeg - 90); End;

Function TNeoPdfViewer.ShowToolbar(Const aValue : Boolean) : TNeoPdfViewer;
Begin FShowToolbar := aValue; InvalidateControl; Result := Self; End;

Function TNeoPdfViewer.MaxCachePages(Const aCount : Integer) : TNeoPdfViewer;
Begin FMaxCachePages := Max(2, aCount); Result := Self; End;

Function TNeoPdfViewer.PageGap(Const aPt : Single) : TNeoPdfViewer;
Begin FPageGap := Max(0.0, aPt); ClampScroll; InvalidateControl; Result := Self; End;

Function TNeoPdfViewer.SaveToFile(Const aDestPath : String) : String;
Begin
Result := '';
If Length(FLastSourceBytes) > 0 Then
   Begin
   TFile.WriteAllBytes(aDestPath, FLastSourceBytes);
   Result := aDestPath;
   End
Else If (FLastSourceFile <> '') And TFile.Exists(FLastSourceFile) Then
   Begin
   TFile.Copy(FLastSourceFile, aDestPath, True);
   Result := aDestPath;
   End;
End;

Function TNeoPdfViewer.Share(Const aTitle, aFileName : String) : String;
Var
   LPath : String;
   LName : String;
Begin
Result := '';
If (FLastSourceFile <> '') And TFile.Exists(FLastSourceFile) Then
   LPath := FLastSourceFile
Else If Length(FLastSourceBytes) > 0 Then
   Begin
   LName := Trim(aFileName);
   If LName = '' Then
      LName := 'Documento_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.pdf';
   LPath := TPath.Combine(TPath.GetTempPath, LName);
   TFile.WriteAllBytes(LPath, FLastSourceBytes);
   End
Else
   Exit;
TNeoReportBuild.SharePdfFile(LPath, aTitle);
Result := LPath;
End;

{ Eventos Fluentes }

Function TNeoPdfViewer.OnLoaded(Const aProc : TProc<Integer>) : TNeoPdfViewer;
Begin FOnLoaded := aProc; Result := Self; End;

Function TNeoPdfViewer.OnPageChanged(Const aProc : TProc<Integer, Integer>) : TNeoPdfViewer;
Begin FOnPageChanged := aProc; Result := Self; End;

Function TNeoPdfViewer.OnZoomChanged(Const aProc : TProc<Single>) : TNeoPdfViewer;
Begin FOnZoomChanged := aProc; Result := Self; End;

Function TNeoPdfViewer.OnError(Const aProc : TProc<String>) : TNeoPdfViewer;
Begin FOnError := aProc; Result := Self; End;

Function TNeoPdfViewer.OnPasswordRequired(Const aProc : TProc<TProc<String>>) : TNeoPdfViewer;
Begin FOnPasswordReq := aProc; Result := Self; End;

Function TNeoPdfViewer.PageCount : Integer;
Begin
If (FProvider <> Nil) And FProvider.IsOpen Then
   Result := FProvider.PageCount
Else
   Result := 0;
End;

End.
