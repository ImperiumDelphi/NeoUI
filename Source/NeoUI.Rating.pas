unit NeoUI.Rating;

{ Nota de 0 a 5 em cinco estrelas, em passos de 0,5. O fundo permanece transparente. }

interface

uses
   System.SysUtils,
   System.Types,
   System.UITypes,
   System.Skia,
   NeoUI.CoreIcon,
   NeoUI.WidgetBase;

type
   TNeoRating = class;

   TNeoRatingStarKind = (srkFull, srkOutlined);

   TNeoRatingStyleBuilder<T> = class;

   TNeoRatingStarTypeBuilder<T> = class
   private
      FStyle: TNeoRatingStyleBuilder<T>;
   public
      constructor Create(aStyle: TNeoRatingStyleBuilder<T>);
      function Full: TNeoRatingStyleBuilder<T>;
      function Outlined: TNeoRatingStyleBuilder<T>;
   end;

   TNeoRatingStyleBuilder<T> = class
   private
      FRating: TNeoRating;
      FOwner: T;
      FStarType: TNeoRatingStarTypeBuilder<T>;
   public
      constructor Create(aRating: TNeoRating; aOwner: T);
      destructor Destroy; override;
      function InactiveColor(const aColor: TAlphaColor): TNeoRatingStyleBuilder<T>;
      function ActiveColor(const aColor: TAlphaColor): TNeoRatingStyleBuilder<T>;
      function StarSize(const aValue: Single): TNeoRatingStyleBuilder<T>;
      function StarType: TNeoRatingStarTypeBuilder<T>;
      function Done: T;
   end;

   TNeoRating = class(TNeoClickableWidget)
   private
      FRate: Single;
      FStarSize: Single;
      FStarKind: TNeoRatingStarKind;
      FActiveColor: TAlphaColor;
      FInactiveColor: TAlphaColor;
      FActiveLocked: Boolean;
      FInactiveLocked: Boolean;
      FIconDef: TNeoIconDefinitions;
      FOnChanged: TProc;
      procedure Changed;
      function ActivePaintColor: TAlphaColor;
      function InactivePaintColor: TAlphaColor;
      procedure DrawStar(const aCanvas: ISkCanvas; const aName: string;
         const aColor: TAlphaColor; const aRect: TRectF; const aIsActive: Boolean = False);
   public
      constructor Create; override;
      destructor Destroy; override;
      procedure PaintForeground(const aCanvas: ISkCanvas); override;
      procedure DrawStars(const aCanvas: ISkCanvas; const aRect: TRectF);
      procedure SetInactiveColor(const aColor: TAlphaColor);
      procedure SetActiveColor(const aColor: TAlphaColor);
      procedure SetStarSize(const aValue: Single);
      procedure SetStarKind(const aKind: TNeoRatingStarKind);
      procedure PutRate(const aValue: Single);
      function Rating: TNeoRatingStyleBuilder<TNeoRating>;
      function Rate(const aValue: Single): TNeoRating;
      property OnChanged: TProc read FOnChanged write FOnChanged;
   end;

implementation

uses
   System.Math,
   NeoUI.Interfaces,
   NeoUI.Theme,
   NeoUI.CoreShape,
   NeoUI.Style.Neumorphism;

{ TNeoRatingStarTypeBuilder<T> }

constructor TNeoRatingStarTypeBuilder<T>.Create(aStyle: TNeoRatingStyleBuilder<T>);
begin
FStyle := aStyle;
end;

function TNeoRatingStarTypeBuilder<T>.Full: TNeoRatingStyleBuilder<T>;
begin
FStyle.FRating.SetStarKind(srkFull);
Result := FStyle;
end;

function TNeoRatingStarTypeBuilder<T>.Outlined: TNeoRatingStyleBuilder<T>;
begin
FStyle.FRating.SetStarKind(srkOutlined);
Result := FStyle;
end;

{ TNeoRatingStyleBuilder<T> }

constructor TNeoRatingStyleBuilder<T>.Create(aRating: TNeoRating; aOwner: T);
begin
inherited Create;
FRating := aRating;
FOwner := aOwner;
FStarType := TNeoRatingStarTypeBuilder<T>.Create(Self);
end;

destructor TNeoRatingStyleBuilder<T>.Destroy;
begin
FStarType.Free;
inherited;
end;

function TNeoRatingStyleBuilder<T>.InactiveColor(const aColor: TAlphaColor): TNeoRatingStyleBuilder<T>;
begin
FRating.SetInactiveColor(aColor);
Result := Self;
end;

function TNeoRatingStyleBuilder<T>.ActiveColor(const aColor: TAlphaColor): TNeoRatingStyleBuilder<T>;
begin
FRating.SetActiveColor(aColor);
Result := Self;
end;

function TNeoRatingStyleBuilder<T>.StarSize(const aValue: Single): TNeoRatingStyleBuilder<T>;
begin
FRating.SetStarSize(aValue);
Result := Self;
end;

function TNeoRatingStyleBuilder<T>.StarType: TNeoRatingStarTypeBuilder<T>;
begin
Result := FStarType;
end;

function TNeoRatingStyleBuilder<T>.Done: T;
begin
Result := FOwner;
end;

{ TNeoRating }

constructor TNeoRating.Create;
begin
inherited Create;
FRate := 0;
FStarSize := 1;
FStarKind := srkFull;
FActiveLocked := False;
FInactiveLocked := False;
FIconDef := TNeoIconDefinitions.Create(Self);
FIconDef.Size(FStarSize);
PropWidth := 120;
PropHeight := 24;
PropBgColor := TAlphaColors.Null;
UseThemeBorder(False);
UseThemeShadows(False);
BorderSize(0);
end;

destructor TNeoRating.Destroy;
begin
FIconDef.Free;
inherited;
end;

procedure TNeoRating.Changed;
begin
MarkDirty;
if Assigned(FOnChanged) then
   FOnChanged();
end;

function TNeoRating.ActivePaintColor: TAlphaColor;
begin
if FActiveLocked then
   Result := FActiveColor
else
   Result := $FFF59E0B;
end;

function TNeoRating.InactivePaintColor: TAlphaColor;
begin
if FInactiveLocked then
   Exit(FInactiveColor);
if NeoTheme.Mode = TNeoThemeMode.tmDark then
   Result := $FF334155
else
   Result := $FFE2E8F0;
end;

procedure TNeoRating.SetInactiveColor(const aColor: TAlphaColor);
begin
FInactiveColor := aColor;
FInactiveLocked := True;
Changed;
end;

procedure TNeoRating.SetActiveColor(const aColor: TAlphaColor);
begin
FActiveColor := aColor;
FActiveLocked := True;
Changed;
end;

procedure TNeoRating.SetStarSize(const aValue: Single);
begin
FStarSize := EnsureRange(aValue, 0, 1);
FIconDef.Size(FStarSize);
Changed;
end;

procedure TNeoRating.SetStarKind(const aKind: TNeoRatingStarKind);
begin
FStarKind := aKind;
Changed;
end;

function TNeoRating.Rating: TNeoRatingStyleBuilder<TNeoRating>;
begin
Result := TNeoRatingStyleBuilder<TNeoRating>.Create(Self, Self);
end;

procedure TNeoRating.PutRate(const aValue: Single);
var
   LSteps: Integer;
   LValue: Single;
begin
LValue := EnsureRange(aValue, 0, 5);
LSteps := Floor(LValue * 2 + 0.5);
if LSteps > 10 then
   LSteps := 10;
FRate := LSteps / 2;
end;

function TNeoRating.Rate(const aValue: Single): TNeoRating;
var
   LBefore: Single;
begin
LBefore := FRate;
PutRate(aValue);
if FRate <> LBefore then
   Changed;
Result := Self;
end;

procedure TNeoRating.DrawStar(const aCanvas: ISkCanvas; const aName: string;
   const aColor: TAlphaColor; const aRect: TRectF; const aIsActive: Boolean);
var
   LPath: ISkPath;
   LAsset: ISkPath;
   LWellRect: TRectF;
begin
LPath := TNeoCoreIcon.GetIconPath(aName);
if LPath = nil then
   Exit;
if NeoTheme.Style = TNeoThemeStyle.tsNeumorphism then
   begin
   if aIsActive then
      begin
      LAsset := TNeoCoreIcon.GetAsset(FIconDef, aRect, LPath);
      if LAsset <> nil then
         TNeoNeu.DrawGradientShape(aCanvas, LAsset, aColor);
      end
   else
      begin
      { Molde entalhado inflado ao redor da estrela para servir de berço ao preenchimento }
      LWellRect := aRect;
      LWellRect.Inflate(3.0, 3.0);
      LAsset := TNeoCoreIcon.GetAsset(FIconDef, LWellRect, LPath);
      if LAsset <> nil then
         TNeoNeu.DrawEngravedShape(aCanvas, LAsset);
      end;
   Exit;
   end;
LAsset := TNeoCoreIcon.GetAsset(FIconDef, aRect, LPath);
if LAsset = nil then
   Exit;
TNeoCoreIcon.DrawIconPath(aCanvas, LAsset, aColor, 1, 0, TAlphaColors.Null);
end;

procedure TNeoRating.DrawStars(const aCanvas: ISkCanvas; const aRect: TRectF);
var
   LSlot, LLeft, LTop: Single;
   LFull, I: Integer;
   LHalf: Boolean;
   LBase, LActive: string;
   LStar, LClipHalf: TRectF;
begin
if (aRect.Width <= 0) or (aRect.Height <= 0) then
   Exit;
LSlot := Min(aRect.Height, aRect.Width / 5);
if LSlot <= 0 then
   Exit;
LLeft := aRect.Left + (aRect.Width - LSlot * 5) / 2;
LTop := aRect.Top + (aRect.Height - LSlot) / 2;
LFull := Trunc(FRate);
LHalf := (FRate - LFull) > 0.2;
if FStarKind = srkOutlined then
   begin
   LBase := 'StarOutline';
   LActive := 'StarOutline';
   end
else
   begin
   LBase := 'Star';
   LActive := 'Star';
   end;
for I := 0 to 4 do
   begin
   LStar := RectF(LLeft + I * LSlot, LTop, LLeft + (I + 1) * LSlot, LTop + LSlot);
   DrawStar(aCanvas, LBase, InactivePaintColor, LStar, False);
   end;
for I := 0 to LFull - 1 do
   begin
   LStar := RectF(LLeft + I * LSlot, LTop, LLeft + (I + 1) * LSlot, LTop + LSlot);
   DrawStar(aCanvas, LActive, ActivePaintColor, LStar, True);
   end;
if LHalf and (LFull < 5) then
   begin
   LStar := RectF(LLeft + LFull * LSlot, LTop, LLeft + (LFull + 1) * LSlot, LTop + LSlot);
   LClipHalf := RectF(LStar.Left, LStar.Top, LStar.Left + LStar.Width * 0.5, LStar.Bottom);
   aCanvas.Save;
   try
      aCanvas.ClipRect(LClipHalf);
      DrawStar(aCanvas, LActive, ActivePaintColor, LStar, True);
   finally
      aCanvas.Restore;
      end;
   end;
end;

procedure TNeoRating.PaintForeground(const aCanvas: ISkCanvas);
begin
DrawStars(aCanvas, RectF(0, 0, PropWidth, PropHeight));
end;

end.
