unit NeoUI.LoadingIndicator;

interface

uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   System.Generics.Collections,
   System.Skia, FMX.Skia,
   NeoUI.Core,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.CorePath,
   NeoUI.MorphWidget,
   NeoUI.Morph,
   NeoUI.Morph.Sequencer,
   NeoUI.Shapes.Polygon,
   NeoUI.Shapes.Material,
   NeoUI.Shapes.Math,
   NeoUI.Theme,
   NeoUI.Ani;

type
   TNeoLoadingIndicator = class;

   INeoDSLLoadingIndicator = interface
      ['{C0E10034-5A10-4E21-9B01-000000000034}']
      Function IndicatorColor(const aColor : TAlphaColor) : TNeoLoadingIndicator;
   End;

   TNeoLoadingIndicator = class(TNeoMorphWidget, INeoDSLLoadingIndicator)
   strict private
      FPolygons       : TObjectList<TNeoRoundedPolygon>;
      FSequencer      : TNeoMorphSequencer;
      FRotation       : Single;
      FRotAnimID      : Integer;
      Procedure CreatePolygons;
      Procedure CreateSequencer;
      Procedure DoSequencerProcess(aIteration: Integer; aPath: ISkPath);
   Protected
      Function  RequiresBuffer : Boolean; Override;
      Procedure ApplyThemeColors; Override;
   public
      Constructor Create; Override;
      Destructor  Destroy; override;
      Function Start : TNeoLoadingIndicator;
      Function Stop  : TNeoLoadingIndicator;
      Function Role  : TNeoRoleBuilder<TNeoLoadingIndicator>; Overload;
      Function IndicatorColor(const aColor : TAlphaColor) : TNeoLoadingIndicator;
   end;

implementation

Uses
   System.Math.Vectors;

{ TNeoLoadingIndicator }

constructor TNeoLoadingIndicator.Create;
begin
inherited Create;
FPolygons  := TObjectList<TNeoRoundedPolygon>.Create(True);
PropWidth  := 48;
PropHeight := 48;

CreatePolygons;
CreateSequencer;
FRotAnimID := 0;
UseThemeBorder(False);
BorderSize(0);
ApplyThemeColors;
end;

Function TNeoLoadingIndicator.RequiresBuffer : Boolean;
Begin
Result := False;
End;

Function TNeoLoadingIndicator.Role : TNeoRoleBuilder<TNeoLoadingIndicator>;
Begin
Result := TNeoRoleBuilder<TNeoLoadingIndicator>.Create(Self);
End;

Procedure TNeoLoadingIndicator.ApplyThemeColors;
Var
   LRoleDef : TNeoRoleDefinition;
Begin
Inherited ApplyThemeColors;
LRoleDef := NeoTheme.ActiveRole(FRole);
If Not FLockFill Then
   FBgColor := LRoleDef.Waits.PrimaryColor;
InvalidateControl;
End;

function TNeoLoadingIndicator.Start: TNeoLoadingIndicator;
begin
Result := Self;
If FRotAnimID <> 0 Then Exit;

FRotAnimID := TNeoAnimator.Setup
   .StartFrom(0.0)
   .FinishAt (360.0)
   .Duration (2.0)
   .Loop     (True)
   .AnimateFloat(
      Procedure(aIndex: Integer; aValue: Single)
      Begin
      FRotation := aValue;
      If Not IsDestroying Then InvalidateControl;
      End)
   .Build
   .Start;

If Assigned(FSequencer) Then FSequencer.Play;
end;

function TNeoLoadingIndicator.Stop: TNeoLoadingIndicator;
begin
Result := Self;
If FRotAnimID <> 0 Then
   Begin
   TNeoAnimator.FreeAnimation(FRotAnimID);
   FRotAnimID := 0;
   End;
If Assigned(FSequencer) Then FSequencer.Stop;
end;

destructor TNeoLoadingIndicator.Destroy;
begin
{ Para a animação do sequencer primeiro }
If Assigned(FSequencer) Then 
   Begin
   FSequencer.Stop;
   FreeAndNil(FSequencer);
   End;
   
{ Cancela a rotação persistente }
If FRotAnimID <> 0 Then
   Begin
   TNeoAnimator.FreeAnimation(FRotAnimID);
   FRotAnimID := 0;
   End;
   
{ FPolygons possui OwnsObjects = True, limpa os polígonos base }
FreeAndNil(FPolygons);
inherited;
end;

procedure TNeoLoadingIndicator.CreatePolygons;
begin
FPolygons.Add(TNeoMaterialShapes.Circle);
FPolygons.Add(TNeoMaterialShapes.SoftBurst);
FPolygons.Add(TNeoMaterialShapes.Clover8);
FPolygons.Add(TNeoMaterialShapes.Burst);
FPolygons.Add(TNeoMaterialShapes.Flower);
FPolygons.Add(TNeoMaterialShapes.Puffy);
end;

procedure TNeoLoadingIndicator.CreateSequencer;
Var
   LPoly : TNeoRoundedPolygon;
begin
If Assigned(FSequencer) Then FreeAndNil(FSequencer);

FSequencer := TNeoMorphSequencer.Create;
FSequencer.Loop      := True;
FSequencer.OnProcess := DoSequencerProcess;

For LPoly In FPolygons Do
   Begin
   { Normalized agora é otimizado, mas garantimos uma cópia para o Sequencer pois ele é dono dos frames }
   FSequencer.Frame(LPoly.Normalized).Duration(0.8).AniType.InOut.Interpolation.Quartic.Done;
   End;

// Fecha o ciclo voltando para o primeiro
FSequencer.Frame(FPolygons.First.Normalized).Duration(0.8).AniType.InOut.Interpolation.Quartic.Done;
end;

procedure TNeoLoadingIndicator.DoSequencerProcess(aIteration: Integer; aPath: ISkPath);
Var
   LScale  : Single;
   LMatrix : TMatrix;
begin
{ Aplica transformações (escala e rotação) }
LScale  := Min(PropWidth, PropHeight) * 0.65;

{ 
  O polígono normalizado está centralizado em (0.5, 0.5).
  Para rotacionar em seu próprio eixo:
  1. Translada o centro (0.5, 0.5) para a origem (0, 0)
  2. Aplica Escala e Rotação
  3. Translada para o centro do componente (PropWidth/2, PropHeight/2)
}
LMatrix := TMatrix.CreateTranslation(-0.5, -0.5) * 
           TMatrix.CreateScaling(LScale, LScale) *
           TMatrix.CreateRotation(DegToRad(FRotation)) *
           TMatrix.CreateTranslation(PropWidth / 2, PropHeight / 2);

FBuffer     := Nil;
FNeedUpdate := False;
FPathData   := aPath.Transform(LMatrix);
If Not IsDestroying Then InvalidateControl;
end;

function TNeoLoadingIndicator.IndicatorColor(const aColor : TAlphaColor) : TNeoLoadingIndicator;
begin
Result  := Self;
Bg(aColor);
end;

end.
