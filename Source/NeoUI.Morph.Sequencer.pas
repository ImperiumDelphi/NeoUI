unit NeoUI.Morph.Sequencer;

interface

uses
   System.SysUtils, System.Classes, System.Generics.Collections,
   System.Skia,
   NeoUI.Ani,
   NeoUI.Shapes.Polygon,
   NeoUI.Morph;

type
   TNeoMorphFrame = record
   public
      Polygon       : TNeoRoundedPolygon;
      Duration      : Single;
      AnimationType : TNeoAnimationType;
      Interpolation : TNeoInterpolationType;
      Constructor Create(const aPolygon: TNeoRoundedPolygon; const aDuration: Single;
                         const aAnimationType: TNeoAnimationType = TNeoAnimationType.InOut;
                         const aInterpolation: TNeoInterpolationType = TNeoInterpolationType.Linear);
   end;

   TNeoMorphSequencer = class;

   TNeoMorphFrameBuilder = Class
   Private
      FOwner         : TNeoMorphSequencer;
      FPolygon       : TNeoRoundedPolygon;
      FDuration      : Single;
      FAnimationType : TNeoAnimationType;
      FInterpolation : TNeoInterpolationType;
   Public
      Constructor Create(aOwner : TNeoMorphSequencer; Const aPolygon : TNeoRoundedPolygon);
      Function Duration(Const aSeconds : Single) : TNeoMorphFrameBuilder;
      Function AniType : TNeoAniTypePicker<TNeoMorphFrameBuilder>;
      Function Interpolation : TNeoInterpolationPicker<TNeoMorphFrameBuilder>;
      Function Done : TNeoMorphSequencer;
   End;

   TNeoMorphSequencer = class
   private
      FFrames       : TList<TNeoMorphFrame>;
      FCurrentIndex : Integer;
      FLoop         : Boolean;
      FAutoReverse  : Boolean;
      FIsReversing  : Boolean;
      FIsPlaying    : Boolean;
      FCurrentAnimId: Integer;

      FOnProcess    : TNeoAniMorphProc;
      FOnFinish     : TProc;
      FOnFrameChange: TProc<Integer>;
      FEngines      : TObjectList<TNeoMorph>;

      Procedure PlayNextFrame;
      Procedure DoInternalFrameFinish;
      Procedure EnsureEngines;
   public
      Constructor Create;
      Destructor Destroy; Override;

      Procedure AddFrame(const aFrame: TNeoMorphFrame); Overload;
      Procedure AddFrame(const aPolygon: TNeoRoundedPolygon; const aDuration: Single = 0.3); Overload;
      Function  Frame(const aPolygon: TNeoRoundedPolygon) : TNeoMorphFrameBuilder;
      Procedure Clear;
      
      Procedure Play;
      Procedure Stop;

      Property Loop         : Boolean Read FLoop Write FLoop;
      Property AutoReverse  : Boolean Read FAutoReverse Write FAutoReverse;
      Property IsPlaying    : Boolean Read FIsPlaying;
      Property CurrentIndex : Integer Read FCurrentIndex;
      
      Property OnProcess    : TNeoAniMorphProc Read FOnProcess Write FOnProcess;
      Property OnFinish     : TProc Read FOnFinish Write FOnFinish;
      Property OnFrameChange: TProc<Integer> Read FOnFrameChange Write FOnFrameChange;
   end;

implementation

{ TNeoMorphFrame }

constructor TNeoMorphFrame.Create(const aPolygon: TNeoRoundedPolygon; const aDuration: Single;
  const aAnimationType: TNeoAnimationType; const aInterpolation: TNeoInterpolationType);
begin
Polygon       := aPolygon;
Duration      := aDuration;
AnimationType := aAnimationType;
Interpolation := aInterpolation;
end;

{ TNeoMorphSequencer }

constructor TNeoMorphSequencer.Create;
begin
Inherited Create;
FFrames        := TList<TNeoMorphFrame>.Create;
FCurrentIndex  := 0;
FLoop          := False;
FAutoReverse   := False;
FIsReversing   := False;
FIsPlaying     := False;
FCurrentAnimId := -1;
FEngines       := Nil;
end;

destructor TNeoMorphSequencer.Destroy;
begin
Stop;
Clear;
FreeAndNil(FFrames);
Inherited;
end;

procedure TNeoMorphSequencer.AddFrame(const aFrame: TNeoMorphFrame);
begin
FFrames.Add(aFrame);
end;

{ TNeoMorphFrameBuilder }

Constructor TNeoMorphFrameBuilder.Create(aOwner : TNeoMorphSequencer; Const aPolygon : TNeoRoundedPolygon);
Begin
Inherited Create;
FOwner         := aOwner;
FPolygon       := aPolygon;
FDuration      := 0.3;
FAnimationType := TNeoAnimationType.InOut;
FInterpolation := TNeoInterpolationType.Linear;
End;

Function TNeoMorphFrameBuilder.Duration(Const aSeconds : Single) : TNeoMorphFrameBuilder;
Begin
FDuration := aSeconds;
Result    := Self;
End;

Function TNeoMorphFrameBuilder.AniType : TNeoAniTypePicker<TNeoMorphFrameBuilder>;
Begin
Result := TNeoAniTypePicker<TNeoMorphFrameBuilder>.Create(
   Procedure(aValue : TNeoAnimationType)
   Begin
   FAnimationType := aValue;
   End, Self);
End;

Function TNeoMorphFrameBuilder.Interpolation : TNeoInterpolationPicker<TNeoMorphFrameBuilder>;
Begin
Result := TNeoInterpolationPicker<TNeoMorphFrameBuilder>.Create(
   Procedure(aValue : TNeoInterpolationType)
   Begin
   FInterpolation := aValue;
   End, Self);
End;

Function TNeoMorphFrameBuilder.Done : TNeoMorphSequencer;
Begin
Result := FOwner;
FOwner.AddFrame(TNeoMorphFrame.Create(FPolygon, FDuration, FAnimationType, FInterpolation));
Free;
End;

Procedure TNeoMorphSequencer.AddFrame(const aPolygon: TNeoRoundedPolygon; const aDuration: Single);
Begin
FFrames.Add(TNeoMorphFrame.Create(aPolygon, aDuration, TNeoAnimationType.InOut, TNeoInterpolationType.Linear));
End;

Function TNeoMorphSequencer.Frame(const aPolygon: TNeoRoundedPolygon) : TNeoMorphFrameBuilder;
Begin
Result := TNeoMorphFrameBuilder.Create(Self, aPolygon);
End;

procedure TNeoMorphSequencer.Clear;
Var
   I : Integer;
begin
Stop;
FreeAndNil(FEngines);
For I := 0 To FFrames.Count - 1 Do
   FFrames[I].Polygon.Free;
FFrames.Clear;
FCurrentIndex := 0;
end;

procedure TNeoMorphSequencer.EnsureEngines;
Var
   I : Integer;
   N : Integer;
begin
If FEngines <> Nil Then Exit;
N := FFrames.Count;
FEngines := TObjectList<TNeoMorph>.Create(True);
If N < 2 Then Exit;
For I := 0 To N - 2 Do
   FEngines.Add(TNeoMorph.Create(FFrames[I].Polygon, FFrames[I + 1].Polygon));
If FLoop Then
   FEngines.Add(TNeoMorph.Create(FFrames[N - 1].Polygon, FFrames[0].Polygon));
end;

procedure TNeoMorphSequencer.Stop;
begin
FIsPlaying := False;
If FCurrentAnimId <> -1 Then
   Begin
   TNeoAnimator.FreeAnimation(FCurrentAnimId);
   FCurrentAnimId := -1;
   End;
end;

procedure TNeoMorphSequencer.Play;
begin
If FFrames.Count < 2 Then Exit;

FIsReversing  := False;
FCurrentIndex := 0;
FIsPlaying    := True;
EnsureEngines;

PlayNextFrame;
end;

procedure TNeoMorphSequencer.DoInternalFrameFinish;
Var
   LNextHasFrame: Boolean;
begin
If Not FIsPlaying Then Exit;

LNextHasFrame := False;

If Not FIsReversing Then
   Begin
   // Indo para frente
   If FCurrentIndex < FFrames.Count - 1 Then
      Begin
      Inc(FCurrentIndex);
      LNextHasFrame := True;
      End
   Else
      Begin
      // Chegou no fim da fita
      If FAutoReverse Then
         Begin
         FIsReversing := True;
         LNextHasFrame := True;
         End
      Else If FLoop Then
         Begin
         FCurrentIndex := 0;
         LNextHasFrame := True;
         End;
      End;
   End
Else
   Begin
   // Voltando para tras
   If FCurrentIndex > 0 Then
      Begin
      Dec(FCurrentIndex);
      LNextHasFrame := True;
      End
   Else
      Begin
      // Terminou de voltar, chegou no zero
      FIsReversing := False;
      If FLoop Then
         Begin
         FCurrentIndex := 0; // Garante o reset para o início
         LNextHasFrame := True;
         End;
      End;
   End;

If LNextHasFrame Then
   Begin
   PlayNextFrame;
   End
Else
   Begin
   FIsPlaying := False;
   If Assigned(FOnFinish) Then FOnFinish();
   End;
end;

procedure TNeoMorphSequencer.PlayNextFrame;
Var
   LStartPoly, LEndPoly: TNeoRoundedPolygon;
   LTargetFrame: TNeoMorphFrame;
   LAnim: TNeoAnimation;
   LEngine: TNeoMorph;
   LOwns: Boolean;
begin
If Assigned(FOnFrameChange) Then FOnFrameChange(FCurrentIndex);

// Identificando de onde para onde vamos
If Not FIsReversing Then
   Begin
   LStartPoly   := FFrames[FCurrentIndex].Polygon;
   LEndPoly     := FFrames[(FCurrentIndex + 1) mod FFrames.Count].Polygon;
   LTargetFrame := FFrames[(FCurrentIndex + 1) mod FFrames.Count];
   End
Else
   Begin
   LStartPoly   := FFrames[(FCurrentIndex + 1) mod FFrames.Count].Polygon;
   LEndPoly     := FFrames[FCurrentIndex].Polygon;
   LTargetFrame := FFrames[FCurrentIndex];
   End;

LEngine := Nil;
LOwns   := True;
If (Not FIsReversing) And (FEngines <> Nil) And (FCurrentIndex >= 0) And (FCurrentIndex < FEngines.Count) Then
   Begin
   LEngine := FEngines[FCurrentIndex];
   LOwns   := False;
   End;
If LEngine = Nil Then
   LEngine := TNeoMorph.Create(LStartPoly, LEndPoly);

LAnim := TNeoAnimator.Setup;
LAnim.PropAniType       := LTargetFrame.AnimationType;
LAnim.PropInterpolation := LTargetFrame.Interpolation;
LAnim
   .Duration(LTargetFrame.Duration)
   .AnimateMorph(LEngine,
      procedure (aIteration: Integer; aPath: ISkPath)
      Begin
      If Assigned(FOnProcess) Then FOnProcess(aIteration, aPath);
      End, LOwns)
   .OnFinish(DoInternalFrameFinish);
FCurrentAnimId := LAnim.Start;
end;

end.
