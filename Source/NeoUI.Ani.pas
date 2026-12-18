unit NeoUI.Ani;

interface

uses
   System.Types, System.UITypes, System.Classes, System.SysUtils, System.Math,
   System.Generics.Collections,
   System.SyncObjs,
   System.Skia,
   FMX.Skia,
   FMX.Types,
   NeoUI.VSync,
   NeoUI.Interfaces,
   NeoUI.CoreControl;

type
   TNeoAnimationType    = (&In, &Out, InOut);
   TNeoInterpolationType = (Linear, Quadratic, Cubic, Quartic, Quintic, Sinusoidal, Exponential, Circular, Elastic, Back, Bounce);

   TNeoAniTypePicker<T> = Record
   Private
      FApply : TProc<TNeoAnimationType>;
      FBack  : T;
      Function Pick(Const aValue : TNeoAnimationType) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoAnimationType>; Const aBack : T) : TNeoAniTypePicker<T>; Static;
      Function EaseIn    : T;
      Function EaseOut   : T;
      Function EaseInOut : T;
      Function InOut     : T;
   End;

   TNeoInterpolationPicker<T> = Record
   Private
      FApply : TProc<TNeoInterpolationType>;
      FBack  : T;
      Function Pick(Const aValue : TNeoInterpolationType) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoInterpolationType>; Const aBack : T) : TNeoInterpolationPicker<T>; Static;
      Function Linear      : T;
      Function Quadratic   : T;
      Function Cubic       : T;
      Function Quartic     : T;
      Function Quintic     : T;
      Function Sinusoidal  : T;
      Function Exponential : T;
      Function Circular    : T;
      Function Elastic     : T;
      Function Back        : T;
      Function Bounce      : T;
   End;

   { Callback para atualização de propriedade sem RTTI }
   TNeoAniProc          = TProc<Integer, Single>;
   TNeoAniColorProc     = TProc<Integer, TAlphaColor>;
   TNeoAniPointProc     = TProc<Integer, TPointF>;
   TNeoAniRectProc      = TProc<Integer, TRectF>;
   TNeoAniIntProc       = TProc<Integer, Integer>;
   TNeoAniCoordinateProc= TProc<Integer, Single, TNeoMapCoordinate>;
   TNeoAniPathProc      = TProc<Integer, TPointF>;          // posição no caminho
   TNeoAniPathTanProc   = TProc<Integer, TPointF, TPointF>; // posição + tangente
   TNeoAniPathAngleProc = TProc<Integer, TPointF, Single>;  // posição + ângulo em graus (pré-calculado)
   TNeoAniMorphProc     = TProc<Integer, ISkPath>;          // Frame call para Morphing de Polígonos

   TNeoAnimation = class(TObject, IInterface, INeoVSync)
   private
      { IInterface }
      Function  QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
      Function  _AddRef : Integer; stdcall;
      Function  _Release: Integer; stdcall;
   private
      FID                 : Integer;
      FDuration           : Single;
      FDelay              : Single;
      FTime               : Single;
      FRunning            : Boolean;
      FReverse            : Boolean;
      FLoop               : Boolean;
      FPersistent         : Boolean;
      FIsReversed         : Boolean;
      FPaused             : Boolean;
      FReverseDelay       : Single;
      FLoopDelay          : Single;
      FCurrentLoop        : Integer;
      FCurrentReverse     : Integer;
      FLoopCount          : Integer;
      FReverseCount       : Integer;
      FAnimationType      : TNeoAnimationType;
      FInterpolation      : TNeoInterpolationType;
      FNextAnimation      : TNeoAnimation;
      FPrevAnimation      : TNeoAnimation;
      FParallelAnimations : TObjectList<TNeoAnimation>;
      FOwner              : TNeoAnimation; // O pai deste braço paralelo
      FOnFinishProc       : TProc;
      // Callbacks específicos
      FOnProcessFloat     : TNeoAniProc;
      FOnProcessColor     : TNeoAniColorProc;
      FOnProcessPoint     : TNeoAniPointProc;
      FOnProcessRect      : TNeoAniRectProc;
      FOnProcessInt       : TNeoAniIntProc;
      FOnProcessCoordinate: TNeoAniCoordinateProc;
      FOnProcessPath      : TNeoAniPathProc;
      FOnProcessPathTan   : TNeoAniPathTanProc;
      FOnProcessPathAngle : TNeoAniPathAngleProc;  // posição + ângulo pré-calculado
      FOnProcessMorph     : TNeoAniMorphProc;
      FCurrentProgress    : Single;            // Armazena o progresso interpolado atual
      FMorphEngine        : TObject;           // TNeoMorph (Armazenado como TObject para evitar colisão inicial)
      FOwnsMorphEngine    : Boolean;
      FMorphBuilder       : ISkPathBuilder;
      FPathBounds         : TRectF;            // Rect de destino na tela
      FHasPathBounds      : Boolean;           // Flag: se o rect de destino foi definido
      FPathMeasure        : ISkPathMeasure;    // Medidor de comprimento do path compilado
      FPathLength         : Single;            // Comprimento total do path (cacheado)
      // Valores de range
      FSVGPath                  : String;
      FStartFloat, FFinishFloat : Single;
      FStartInt,   FFinishInt   : Integer;
      FStartColor, FFinishColor : TAlphaColor;
      FStartPoint, FFinishPoint : TPointF;
      FStartRect,  FFinishRect  : TRectF;
      FStartCoordinate, FFinishCoordinate : TNeoMapCoordinate;
      // Funções dinâmicas para Range Customizados baseados na iteração
      FStartFuncFloat, FFinishFuncFloat : TFunc<Integer, Single>;
      FStartFuncInt,   FFinishFuncInt   : TFunc<Integer, Integer>;
      FStartFuncColor, FFinishFuncColor : TFunc<Integer, TAlphaColor>;
      FStartFuncPoint, FFinishFuncPoint : TFunc<Integer, TPointF>;
      FStartFuncRect,  FFinishFuncRect  : TFunc<Integer, TRectF>;
      FStartFuncCoordinate, FFinishFuncCoordinate : TFunc<Integer, TNeoMapCoordinate>;
      FDurationFunc                     : TFunc<Integer, Single>;
      Function CalculateInterpolation(const aTime, aStart, aChange, aDuration : Single) : Single;
      Procedure InternalUpdateStartFinish(const aIteration : Integer);
   protected
      Procedure VSync(const aTime, aDeltaTime : Double); virtual;
      Function  InternalStart : Integer;
   public
      Constructor Create;
      Destructor  Destroy; Override;

      Function StartFrom    (const aValue : Single)      : TNeoAnimation; Overload;
      Function StartFrom    (const aValue : TAlphaColor) : TNeoAnimation; Overload;
      Function StartFrom    (const aValue : TPointF)     : TNeoAnimation; Overload;
      Function StartFrom    (const aValue : TRectF)      : TNeoAnimation; Overload;
      Function StartFrom    (const aValue : TNeoMapCoordinate) : TNeoAnimation; Overload;

      Function StartFrom    (const aFunc  : TFunc<Integer, Single>)      : TNeoAnimation; Overload;
      Function StartFrom    (const aFunc  : TFunc<Integer, TAlphaColor>) : TNeoAnimation; Overload;
      Function StartFrom    (const aFunc  : TFunc<Integer, TPointF>)     : TNeoAnimation; Overload;
      Function StartFrom    (const aFunc  : TFunc<Integer, TRectF>)      : TNeoAnimation; Overload;
      Function StartFrom    (const aFunc  : TFunc<Integer, TNeoMapCoordinate>) : TNeoAnimation; Overload;

      Function FinishAt     (const aValue : Single)     : TNeoAnimation; Overload;
      Function FinishAt     (const aValue : TAlphaColor) : TNeoAnimation; Overload;
      Function FinishAt     (const aValue : TPointF)     : TNeoAnimation; Overload;
      Function FinishAt     (const aValue : TRectF)      : TNeoAnimation; Overload;
      Function FinishAt     (const aValue : TNeoMapCoordinate) : TNeoAnimation; Overload;

      Function FinishAt     (const aFunc  : TFunc<Integer, Single>)      : TNeoAnimation; Overload;
      Function FinishAt     (const aFunc  : TFunc<Integer, TAlphaColor>) : TNeoAnimation; Overload;
      Function FinishAt     (const aFunc  : TFunc<Integer, TPointF>)     : TNeoAnimation; Overload;
      Function FinishAt     (const aFunc  : TFunc<Integer, TRectF>)      : TNeoAnimation; Overload;
      Function FinishAt     (const aFunc  : TFunc<Integer, TNeoMapCoordinate>) : TNeoAnimation; Overload;

      Function Duration     (const aValue : Single)                 : TNeoAnimation; Overload;
      Function Duration     (const aFunc  : TFunc<Integer, Single>) : TNeoAnimation; Overload;
      Function StartDelay   (const aValue : Single)                 : TNeoAnimation;
      Function AniType                                               : TNeoAniTypePicker<TNeoAnimation>;
      Function Interpolation                                         : TNeoInterpolationPicker<TNeoAnimation>;
      Function OnFinish     (const aProc  : TProc)                : TNeoAnimation;
      Function Loop         (const aValue : Boolean = True; const aLoopCount : Integer = -1)    : TNeoAnimation;
      Function LoopDelay    (const aValue : Single)                                             : TNeoAnimation;
      Function Reverse      (const aValue : Boolean = True; const aReverseCount : Integer = -1) : TNeoAnimation;
      Function ReverseDelay (const aValue : Single)                                             : TNeoAnimation;

      Function NextAnim     : TNeoAnimation;
      Function Parallel     : TNeoAnimation;
      Function Together     : TNeoAnimation;

      Function AnimateFloat (const aProc        : TNeoAniProc)                                 : TNeoAnimation;
      Function AnimateInt   (const aProc        : TNeoAniIntProc)                              : TNeoAnimation;
      Function AnimateColor (const aProc        : TNeoAniColorProc)                            : TNeoAnimation;
      Function AnimatePoint (const aProc        : TNeoAniPointProc)                            : TNeoAnimation;
      Function AnimateRect  (const aProc        : TNeoAniRectProc)                             : TNeoAnimation;
      Function AnimateCoordinate (const aProc   : TNeoAniCoordinateProc)                       : TNeoAnimation;
      Function AnimatePath  (const aSVGPath     : String;  const aProc : TNeoAniPathProc)      : TNeoAnimation; Overload;
      Function AnimatePath  (const aSVGPath     : String;  const aProc : TNeoAniPathTanProc)   : TNeoAnimation; Overload;
      Function AnimatePath  (const aSVGPath     : String;  const aProc : TNeoAniPathAngleProc) : TNeoAnimation; Overload;
      Function AnimateMorph (const aMorphEngine : TObject; const aProc : TNeoAniMorphProc; const aOwnsEngine : Boolean = True) : TNeoAnimation;

      Function PathBounds   (const aRect  : TRectF) : TNeoAnimation;
      Function Start                                : Integer;
      Function Build                                : TNeoAnimation;
      Procedure Stop;
      Procedure Pause;
      Procedure Resume;

      Property PropRunning       : Boolean               Read FRunning;
      Property PropProgress      : Single                Read FCurrentProgress;
      Property PropID            : Integer               Read FID;
      Property PropAniType       : TNeoAnimationType     Read FAnimationType Write FAnimationType;
      Property PropInterpolation : TNeoInterpolationType Read FInterpolation Write FInterpolation;

      Procedure CheckSequence;
   End;

   TNeoAnimator = Class
   private
      Class Var FNextID     : Integer;
      Class Var FLock       : TCriticalSection;
      Class Var FAnimations : TDictionary<Integer, TNeoAnimation>;
      Class Function GetNextID : Integer;
   public
      Class Destructor Destroy;
      Class Function  Setup : TNeoAnimation;
      Class Procedure CancelAnimation(const aID : Integer);
      { Libera animação imediatamente — usar em destructors (evita leak se PostTask não rodar) }
      Class Procedure FreeAnimation(const aID : Integer);
      Class Procedure RemoveAnimation(const aID : Integer);
      Class Procedure FreeAllAnimations;
      Class Function  HasRunningAnimations : Boolean;

      Class Procedure AnimateFloat(const aStart, aStop : Single; const aDuration : Single; aOnProcess : TNeoAniProc; aOnFinish : TProc = Nil);
      Class Procedure AnimateColor(const aStart, aStop : TAlphaColor; const aDuration : Single; aOnProcess : TNeoAniColorProc; aOnFinish : TProc = Nil);
      Class Procedure AnimatePoint(const aStart, aStop : TPointF; const aDuration : Single; aOnProcess : TNeoAniPointProc; aOnFinish : TProc = Nil);
      Class Procedure AnimateCoordinate(const aStart, aStop : TNeoMapCoordinate; const aDuration : Single; aOnProcess : TNeoAniCoordinateProc; aOnFinish : TProc = Nil);
      Class Procedure FadeIn  (aTarget   : TNeoCoreControl; aTime     : Single = 0.3; aOnFinish : TProc = Nil);
      Class Procedure FadeOut (aTarget   : TNeoCoreControl; aTime     : Single = 0.3; aOnFinish : TProc = Nil);
      Class Procedure MoveTo  (aTarget   : TNeoCoreControl; aX, aY    : Single; aTime : Single = 0.3; aOnFinish : TProc = Nil);
      Class Procedure Morph   (aPolyStart, aPolyEnd: TObject;
                               const aDuration: Single;
                               aOnProcess: TNeoAniMorphProc;
                               aOnFinish : TProc = Nil);
      Class Procedure MorphTo  (aTarget   : TNeoCoreControl;
                                aDestRect : TRectF;
                                aTime     : Single = 0.3;
                                aOnFinish : TProc = Nil);
      Class Procedure Inflate  (aTarget   : TNeoCoreControl;
                                aRadiusX  : Single;
                                aRadiusY  : Single;
                                aTime     : Single = 0.3;
                                aOnFinish : TProc = Nil);
      Class Procedure Pulse    (aTarget   : TNeoCoreControl;
                                aRadiusX  : Single;
                                aRadiusY  : Single;
                                aTime     : Single = 0.2;
                                aCount    : Integer = 1;
                                aOnFinish : TProc = Nil);
   end;

   // Funções globais de interpolação (Penner)
   Function InterpolateLinear (Const t, b, c, d : Single) : Single;
   Function InterpolateQuad   (Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
   Function InterpolateCubic  (Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
   Function InterpolateQuart  (Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
   Function InterpolateQuint  (Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
   Function InterpolateSine   (Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
   Function InterpolateExpo   (Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
   Function InterpolateCirc   (Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
   Function InterpolateElastic(Const t, b, c, d, a, p : Single; Const aType : TNeoAnimationType) : Single;
   Function InterpolateBack   (Const t, b, c, d, s : Single; Const aType : TNeoAnimationType) : Single;
   Function InterpolateBounce (Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;

implementation

Uses
   System.Math.Vectors,
   NeoUI.Shapes.Math,
   NeoUI.Shapes.Polygon,
   NeoUI.Morph;

{ Funções Auxiliares de Interpolação }

Function BounceOut(Const at, ab, ac, ad : Single) : Single;
Var
   LLt : Single;
Begin
LLt := at / ad;
If LLt < (1 / 2.75) Then Result := ac * (7.5625 * LLt * LLt) + ab
Else If LLt < (2 / 2.75) Then
   Begin
   LLt := LLt - (1.5 / 2.75);
   Result := ac * (7.5625 * LLt * LLt + 0.75) + ab;
   End
Else If LLt < (2.5 / 2.75) Then
   Begin
   LLt := LLt - (2.25 / 2.75);
   Result := ac * (7.5625 * LLt * LLt + 0.9375) + ab;
   End
Else
   Begin
   LLt := LLt - (2.625 / 2.75);
   Result := ac * (7.5625 * LLt * LLt + 0.984375) + ab;
   End;
End;

{ Funções Globais de Interpolação }

Function InterpolateLinear(Const t, b, c, d : Single) : Single;
Begin
Result := c * t / d + b;
End;

Function InterpolateQuad(Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
Var
   LLt : Single;
Begin
LLt := t / d;
If aType = TNeoAnimationType.In Then
   Result := c * LLt * LLt + b
Else If aType = TNeoAnimationType.Out Then
   Result := -c * LLt * (LLt - 2) + b
Else
   Begin
   LLt := LLt * 2;
   If LLt < 1 Then Result := c / 2 * LLt * LLt + b
   Else
      Begin
      LLt := LLt - 1;
      Result := -c / 2 * (LLt * (LLt - 2) - 1) + b;
      End;
   End;
End;

Function InterpolateCubic(Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
Var
   LLt : Single;
Begin
LLt := t / d;
If aType = TNeoAnimationType.In Then
   Result := c * LLt * LLt * LLt + b
Else If aType = TNeoAnimationType.Out Then
   Begin
   LLt := LLt - 1;
   Result := c * (LLt * LLt * LLt + 1) + b;
   End
Else
   Begin
   LLt := LLt * 2;
   If LLt < 1 Then Result := c / 2 * LLt * LLt * LLt + b
   Else
      Begin
      LLt := LLt - 2;
      Result := c / 2 * (LLt * LLt * LLt + 2) + b;
      End;
   End;
End;

Function InterpolateQuart(Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
Var
   LLt : Single;
Begin
LLt := t / d;
If aType = TNeoAnimationType.In Then
   Result := c * LLt * LLt * LLt * LLt + b
Else If aType = TNeoAnimationType.Out Then
   Begin
   LLt := LLt - 1;
   Result := -c * (LLt * LLt * LLt * LLt - 1) + b;
   End
Else
   Begin
   LLt := LLt * 2;
   If LLt < 1 Then Result := c / 2 * LLt * LLt * LLt * LLt + b
   Else
      Begin
      LLt := LLt - 2;
      Result := -c / 2 * (LLt * LLt * LLt * LLt - 2) + b;
      End;
   End;
End;

Function InterpolateQuint(Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
Var
   LLt : Single;
Begin
LLt := t / d;
If aType = TNeoAnimationType.In Then
   Result := c * LLt * LLt * LLt * LLt * LLt + b
Else If aType = TNeoAnimationType.Out Then
   Begin
   LLt := LLt - 1;
   Result := c * (LLt * LLt * LLt * LLt * LLt + 1) + b;
   End
Else
   Begin
   LLt := LLt * 2;
   If LLt < 1 Then Result := c / 2 * LLt * LLt * LLt * LLt * LLt + b
   Else
      Begin
      LLt := LLt - 2;
      Result := c / 2 * (LLt * LLt * LLt * LLt * LLt + 2) + b;
      End;
   End;
End;

Function InterpolateSine(Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
Begin
If aType = TNeoAnimationType.In Then
   Result := -c * Cos(t / d * (Pi / 2)) + c + b
Else If aType = TNeoAnimationType.Out Then
   Result := c * Sin(t / d * (Pi / 2)) + b
Else
   Result := -c / 2 * (Cos(Pi * t / d) - 1) + b;
End;

Function InterpolateExpo(Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
Var
   LLt : Single;
Begin
If aType = TNeoAnimationType.In Then
   Begin
   If t = 0 Then Result := b Else Result := c * Power(2, 10 * (t / d - 1)) + b;
   End
Else If aType = TNeoAnimationType.Out Then
   Begin
   If t = d Then Result := b + c Else Result := c * (-Power(2, -10 * t / d) + 1) + b;
   End
Else
   Begin
   If t = 0 Then Exit(b);
   If t = d Then Exit(b + c);
   LLt := t / (d / 2);
   If LLt < 1 Then Result := c / 2 * Power(2, 10 * (LLt - 1)) + b
   Else Result := c / 2 * (-Power(2, -10 * (LLt - 1)) + 2) + b;
   End;
End;

Function InterpolateCirc(Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
Var
   LLt : Single;
Begin
LLt := t / d;
If aType = TNeoAnimationType.In Then
   Result := -c * (Sqrt(1 - LLt * LLt) - 1) + b
Else If aType = TNeoAnimationType.Out Then
   Begin
   LLt := LLt - 1;
   Result := c * Sqrt(1 - LLt * LLt) + b;
   End
Else
   Begin
   LLt := LLt * 2;
   If LLt < 1 Then Result := -c / 2 * (Sqrt(1 - LLt * LLt) - 1) + b
   Else
      Begin
      LLt := LLt - 2;
      Result := c / 2 * (Sqrt(1 - LLt * LLt) + 1) + b;
      End;
   End;
End;

Function InterpolateElastic(Const t, b, c, d, a, p : Single; Const aType : TNeoAnimationType) : Single;
Var
   LLt : Single;
Begin
If t = 0 Then Exit(b);
LLt := t / d;
If LLt = 1 Then Exit(b + c);
If aType = TNeoAnimationType.In Then
   Begin
   LLt := LLt - 1;
   Result := -(c * Power(2, 10 * LLt) * Sin((LLt * d - (d * 0.3 / 4)) * (2 * Pi) / (d * 0.3))) + b;
   End
Else If aType = TNeoAnimationType.Out Then
   Result := c * Power(2, -10 * LLt) * Sin((LLt * d - (d * 0.3 / 4)) * (2 * Pi) / (d * 0.3)) + c + b
Else
   Begin
   LLt := LLt * 2;
   LLt := LLt - 1;
   If LLt < 0 Then Result := -0.5 * (c * Power(2, 10 * LLt) * Sin((LLt * d - (d * 0.45 / 4)) * (2 * Pi) / (d * 0.45))) + b
   Else Result := c * Power(2, -10 * LLt) * Sin((LLt * d - (d * 0.45 / 4)) * (2 * Pi) / (d * 0.45)) * 0.5 + c + b;
   End;
End;

Function InterpolateBack(Const t, b, c, d, s : Single; Const aType : TNeoAnimationType) : Single;
Var
   LLt : Single;
Begin
LLt := t / d;
If aType = TNeoAnimationType.In Then
   Result := c * LLt * LLt * ((1.70158 + 1) * LLt - 1.70158) + b
Else If aType = TNeoAnimationType.Out Then
   Begin
   LLt := LLt - 1;
   Result := c * (LLt * LLt * ((1.70158 + 1) * LLt + 1.70158) + 1) + b;
   End
Else
   Begin
   LLt := LLt * 2;
   If LLt < 1 Then
      Begin
      Result := c / 2 * (LLt * LLt * (((1.70158 * 1.525) + 1) * LLt - (1.70158 * 1.525))) + b;
      End
   Else
      Begin
      LLt := LLt - 2;
      Result := c / 2 * (LLt * LLt * (((1.70158 * 1.525) + 1) * LLt + (1.70158 * 1.525)) + 2) + b;
      End;
   End;
End;

Function InterpolateBounce(Const t, b, c, d : Single; Const aType : TNeoAnimationType) : Single;
Begin
If aType = TNeoAnimationType.In Then
   Result := c - BounceOut(d - t, 0, c, d) + b
Else If aType = TNeoAnimationType.Out Then
   Result := BounceOut(t, b, c, d)
Else
   Begin
   If t < d / 2 Then Result := (c - BounceOut(d - (t * 2), 0, c, d)) * 0.5 + b
   Else Result := BounceOut(t * 2 - d, 0, c, d) * 0.5 + c * 0.5 + b;
   End;
End;

{ TNeoAnimation }

constructor TNeoAnimation.Create;
begin
Inherited Create;
FParallelAnimations := TObjectList<TNeoAnimation>.Create(True);
FLoop          := False;
FReverse       := False;
FLoopCount     := -1;
FReverseCount  := -1;
FCurrentLoop   := 0;
FCurrentReverse:= 0;
FPersistent    := False;
FIsReversed    := False;
FPaused        := False;
FNextAnimation := Nil;
FPrevAnimation := Nil;
FDuration      := 0.2;
FDelay         := 0.0;
FReverseDelay  := 0.0;
FLoopDelay     := 0.0;
FAnimationType := TNeoAnimationType.In;
FInterpolation := TNeoInterpolationType.Linear;

{ Defaults de Range — permite uso como progresso 0..1 sem Setup explícito }
FStartFloat  := 0.0;
FFinishFloat := 1.0;
FStartInt    := 0;
FFinishInt   := 1;
FStartColor  := $00000000;
FFinishColor := $FF000000;
FStartPoint  := TPointF.Create(0, 0);
FFinishPoint := TPointF.Create(1, 1);
FStartRect        := TRectF.Create(0, 0, 0, 0);
FFinishRect       := TRectF.Create(0, 0, 1, 1);
FOwnsMorphEngine  := True;
end;

destructor TNeoAnimation.Destroy;
begin
Stop;
If Assigned(FNextAnimation) Then
   Begin
   FreeAndNil(FNextAnimation);
   End;
If FOwnsMorphEngine And Assigned(FMorphEngine) Then FreeAndNil(FMorphEngine);
FMorphEngine  := Nil;
FMorphBuilder := Nil;
FreeAndNil(FParallelAnimations);
Inherited;
End;

function TNeoAnimation.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
if GetInterface(IID, Obj) then Result := S_OK else Result := E_NOINTERFACE;
end;

function TNeoAnimation._AddRef: Integer;
begin
Result := -1;
end;

function TNeoAnimation._Release: Integer;
begin
Result := -1;
end;

function TNeoAnimation.StartFrom(const aValue: Single): TNeoAnimation;
begin
FStartFloat := aValue;
FStartInt   := Trunc(aValue);
Result      := Self;
end;

function TNeoAnimation.StartFrom(const aValue: TAlphaColor): TNeoAnimation;
begin
FStartFloat := aValue;
FStartColor := aValue;
Result      := Self;
end;

function TNeoAnimation.StartFrom(const aValue: TPointF): TNeoAnimation;
begin
FStartPoint := aValue;
Result      := Self;
end;

function TNeoAnimation.StartFrom(const aValue: TRectF): TNeoAnimation;
begin
FStartRect := aValue;
Result     := Self;
end;

function TNeoAnimation.StartFrom(const aValue: TNeoMapCoordinate): TNeoAnimation;
begin
FStartCoordinate := aValue;
Result           := Self;
end;

function TNeoAnimation.StartFrom(const aFunc: TFunc<Integer, Single>): TNeoAnimation;
begin
FStartFuncFloat := aFunc;
Result          := Self;
end;

function TNeoAnimation.StartFrom(const aFunc: TFunc<Integer, TAlphaColor>): TNeoAnimation;
begin
FStartFuncColor := aFunc;
Result          := Self;
end;

function TNeoAnimation.StartFrom(const aFunc: TFunc<Integer, TPointF>): TNeoAnimation;
begin
FStartFuncPoint := aFunc;
Result          := Self;
end;

function TNeoAnimation.StartFrom(const aFunc: TFunc<Integer, TRectF>): TNeoAnimation;
begin
FStartFuncRect := aFunc;
Result         := Self;
end;

function TNeoAnimation.StartFrom(const aFunc: TFunc<Integer, TNeoMapCoordinate>): TNeoAnimation;
begin
FStartFuncCoordinate := aFunc;
Result               := Self;
end;

function TNeoAnimation.FinishAt(const aValue: Single): TNeoAnimation;
begin
FFinishFloat := aValue;
FFinishInt   := Trunc(aValue);
Result       := Self;
end;

function TNeoAnimation.FinishAt(const aValue: TAlphaColor): TNeoAnimation;
begin
FFinishFloat := aValue;
FFinishColor := aValue;
Result       := Self;
end;

function TNeoAnimation.FinishAt(const aValue: TPointF): TNeoAnimation;
begin
FFinishPoint := aValue;
Result       := Self;
end;

function TNeoAnimation.FinishAt(const aValue: TRectF): TNeoAnimation;
begin
FFinishRect := aValue;
Result      := Self;
end;

function TNeoAnimation.FinishAt(const aValue: TNeoMapCoordinate): TNeoAnimation;
begin
FFinishCoordinate := aValue;
Result            := Self;
end;

function TNeoAnimation.FinishAt(const aFunc: TFunc<Integer, Single>): TNeoAnimation;
begin
FFinishFuncFloat := aFunc;
Result           := Self;
end;

function TNeoAnimation.FinishAt(const aFunc: TFunc<Integer, TAlphaColor>): TNeoAnimation;
begin
FFinishFuncColor := aFunc;
Result           := Self;
end;

function TNeoAnimation.FinishAt(const aFunc: TFunc<Integer, TPointF>): TNeoAnimation;
begin
FFinishFuncPoint := aFunc;
Result           := Self;
end;

function TNeoAnimation.FinishAt(const aFunc: TFunc<Integer, TRectF>): TNeoAnimation;
begin
FFinishFuncRect := aFunc;
Result          := Self;
end;

function TNeoAnimation.FinishAt(const aFunc: TFunc<Integer, TNeoMapCoordinate>): TNeoAnimation;
begin
FFinishFuncCoordinate := aFunc;
Result                := Self;
end;

function TNeoAnimation.Duration(const aValue: Single): TNeoAnimation;
begin
FDuration := aValue;
Result    := Self;
end;

function TNeoAnimation.Duration(const aFunc: TFunc<Integer, Single>): TNeoAnimation;
begin
FDurationFunc := aFunc;
Result        := Self;
end;

function TNeoAnimation.StartDelay(const aValue: Single): TNeoAnimation;
begin
FDelay := aValue;
Result := Self;
end;

{ TNeoAniTypePicker<T> }

Class Function TNeoAniTypePicker<T>.Create(Const aApply : TProc<TNeoAnimationType>; Const aBack : T) : TNeoAniTypePicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoAniTypePicker<T>.Pick(Const aValue : TNeoAnimationType) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoAniTypePicker<T>.EaseIn    : T; Begin Result := Pick(TNeoAnimationType.&In);   End;
Function TNeoAniTypePicker<T>.EaseOut   : T; Begin Result := Pick(TNeoAnimationType.&Out);  End;
Function TNeoAniTypePicker<T>.EaseInOut : T; Begin Result := Pick(TNeoAnimationType.InOut); End;
Function TNeoAniTypePicker<T>.InOut     : T; Begin Result := Pick(TNeoAnimationType.InOut); End;

{ TNeoInterpolationPicker<T> }

Class Function TNeoInterpolationPicker<T>.Create(Const aApply : TProc<TNeoInterpolationType>; Const aBack : T) : TNeoInterpolationPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoInterpolationPicker<T>.Pick(Const aValue : TNeoInterpolationType) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoInterpolationPicker<T>.Linear      : T; Begin Result := Pick(TNeoInterpolationType.Linear);      End;
Function TNeoInterpolationPicker<T>.Quadratic   : T; Begin Result := Pick(TNeoInterpolationType.Quadratic);   End;
Function TNeoInterpolationPicker<T>.Cubic       : T; Begin Result := Pick(TNeoInterpolationType.Cubic);       End;
Function TNeoInterpolationPicker<T>.Quartic     : T; Begin Result := Pick(TNeoInterpolationType.Quartic);     End;
Function TNeoInterpolationPicker<T>.Quintic     : T; Begin Result := Pick(TNeoInterpolationType.Quintic);     End;
Function TNeoInterpolationPicker<T>.Sinusoidal  : T; Begin Result := Pick(TNeoInterpolationType.Sinusoidal);  End;
Function TNeoInterpolationPicker<T>.Exponential : T; Begin Result := Pick(TNeoInterpolationType.Exponential); End;
Function TNeoInterpolationPicker<T>.Circular    : T; Begin Result := Pick(TNeoInterpolationType.Circular);    End;
Function TNeoInterpolationPicker<T>.Elastic     : T; Begin Result := Pick(TNeoInterpolationType.Elastic);     End;
Function TNeoInterpolationPicker<T>.Back        : T; Begin Result := Pick(TNeoInterpolationType.Back);        End;
Function TNeoInterpolationPicker<T>.Bounce      : T; Begin Result := Pick(TNeoInterpolationType.Bounce);      End;

Function TNeoAnimation.AniType : TNeoAniTypePicker<TNeoAnimation>;
Begin
Result := TNeoAniTypePicker<TNeoAnimation>.Create(
   Procedure(aValue : TNeoAnimationType)
   Begin
   FAnimationType := aValue;
   End, Self);
End;

Function TNeoAnimation.Interpolation : TNeoInterpolationPicker<TNeoAnimation>;
Begin
Result := TNeoInterpolationPicker<TNeoAnimation>.Create(
   Procedure(aValue : TNeoInterpolationType)
   Begin
   FInterpolation := aValue;
   End, Self);
End;

function TNeoAnimation.OnFinish(const aProc: TProc): TNeoAnimation;
begin
FOnFinishProc := aProc;
Result        := Self;
end;

function TNeoAnimation.Loop(const aValue: Boolean; const aLoopCount: Integer): TNeoAnimation;
begin
FLoop      := aValue;
FLoopCount := aLoopCount;
Result     := Self;
end;

function TNeoAnimation.Reverse(const aValue: Boolean; const aReverseCount: Integer): TNeoAnimation;
begin
FReverse      := aValue;
FReverseCount := aReverseCount;
Result        := Self;
end;

function TNeoAnimation.NextAnim: TNeoAnimation;
begin
FNextAnimation := TNeoAnimator.Setup;
FNextAnimation.FPrevAnimation := Self;
Result         := FNextAnimation;
end;

function TNeoAnimation.ReverseDelay(const aValue: Single): TNeoAnimation;
begin
FReverseDelay := aValue;
Result        := Self;
end;

function TNeoAnimation.LoopDelay(const aValue: Single): TNeoAnimation;
begin
FLoopDelay := aValue;
Result     := Self;
end;

function TNeoAnimation.Build: TNeoAnimation;
begin
FPersistent := True;
Result      := Self;
end;

function TNeoAnimation.AnimateFloat(const aProc: TNeoAniProc): TNeoAnimation;
begin
FOnProcessFloat := aProc;
Result          := Self;
end;

function TNeoAnimation.AnimateInt(const aProc: TNeoAniIntProc): TNeoAnimation;
begin
FOnProcessInt := aProc;
Result        := Self;
end;

function TNeoAnimation.AnimateColor(const aProc: TNeoAniColorProc): TNeoAnimation;
begin
FOnProcessColor := aProc;
Result          := Self;
end;

function TNeoAnimation.AnimatePoint(const aProc: TNeoAniPointProc): TNeoAnimation;
begin
FOnProcessPoint := aProc;
Result          := Self;
end;

function TNeoAnimation.AnimateRect(const aProc: TNeoAniRectProc): TNeoAnimation;
begin
FOnProcessRect := aProc;
Result         := Self;
end;

function TNeoAnimation.AnimateCoordinate(const aProc: TNeoAniCoordinateProc): TNeoAnimation;
begin
FOnProcessCoordinate := aProc;
Result               := Self;
end;

function TNeoAnimation.AnimatePath(const aSVGPath : String; const aProc : TNeoAniPathProc): TNeoAnimation;
begin
FSVGPath        := aSVGPath;
FOnProcessPath  := aProc;
Result          := Self;
end;

function TNeoAnimation.AnimatePath(const aSVGPath : String; const aProc : TNeoAniPathTanProc): TNeoAnimation;
begin
FSVGPath           := aSVGPath;
FOnProcessPathTan  := aProc;
Result             := Self;
end;

function TNeoAnimation.AnimatePath(const aSVGPath : String; const aProc : TNeoAniPathAngleProc): TNeoAnimation;
begin
FSVGPath             := aSVGPath;
FOnProcessPathAngle  := aProc;
Result               := Self;
end;

function TNeoAnimation.AnimateMorph(const aMorphEngine : TObject; const aProc : TNeoAniMorphProc; const aOwnsEngine : Boolean): TNeoAnimation;
begin
If FOwnsMorphEngine And Assigned(FMorphEngine) And (FMorphEngine <> aMorphEngine) Then
   FreeAndNil(FMorphEngine);
FMorphEngine     := aMorphEngine;
FOwnsMorphEngine := aOwnsEngine;
FOnProcessMorph  := aProc;
Result           := Self;
end;

function TNeoAnimation.PathBounds(const aRect : TRectF): TNeoAnimation;
begin
FPathBounds    := aRect;
FHasPathBounds := True;
Result         := Self;
end;

function TNeoAnimation.Start: Integer;
Var
   LRoot : TNeoAnimation;
begin
LRoot := Self;
While Assigned(LRoot.FPrevAnimation) Do
   Begin
   LRoot := LRoot.FPrevAnimation;
   End;
Result := LRoot.InternalStart;
end;

function TNeoAnimation.Parallel: TNeoAnimation;
begin
Result := TNeoAnimator.Setup;
Result.FOwner := Self; // Define quem é o dono deste braço
FParallelAnimations.Add(Result);
end;

function TNeoAnimation.Together: TNeoAnimation;
begin
Result := Parallel;
end;

function TNeoAnimation.InternalStart: Integer;
Var
   LPara     : TNeoAnimation;
   LPath     : ISkPath;
   LSrcRect  : TRectF;
   LScaleX   : Single;
   LScaleY   : Single;
   LOffsetX  : Single;
   LOffsetY  : Single;
   LMatrix   : TMatrix;
begin
FTime           := 0;
FIsReversed     := False;
FCurrentLoop    := 0;
FCurrentReverse := 0;
FRunning        := True;
FPaused         := False;
InternalUpdateStartFinish(0);
{ Compila o path SVG e armazena o PathMeasure se houver AnimatePath }
FPathMeasure := Nil;
FPathLength  := 0;
If FSVGPath <> '' Then
   Begin
   { TSkPath.Create(String) parseia o SVG path e devolve ISkPath }
   LPath := TSkPath.Create(FSVGPath);
   If LPath <> Nil Then
      Begin
      LSrcRect := LPath.Bounds;
      If FHasPathBounds And (LSrcRect.Width > 0) And (LSrcRect.Height > 0) Then
         Begin
         { Calcula matriz de escala + translacão para mapear src -> dst }
         LScaleX     := FPathBounds.Width  / LSrcRect.Width;
         LScaleY     := FPathBounds.Height / LSrcRect.Height;
         LOffsetX    := FPathBounds.Left   - LSrcRect.Left * LScaleX;
         LOffsetY    := FPathBounds.Top    - LSrcRect.Top  * LScaleY;
         LMatrix     := TMatrix.CreateScaling(LScaleX, LScaleY);
         LMatrix.m31 := LOffsetX;
         LMatrix.m32 := LOffsetY;
         LPath       := LPath.Transform(LMatrix);
         End;
      FPathMeasure := TSkPathMeasure.Create(LPath);
      FPathLength  := FPathMeasure.Length;
      End;
   End;
{ Dispara as animações paralelas vinculadas }
For LPara In FParallelAnimations Do
   Begin
   LPara.InternalStart;
   End;
TNeoVSyncManager.GetInstance.Register(Self);
Result := FID;
end;

procedure TNeoAnimation.Stop;
Var
   LPara : TNeoAnimation;
begin
FRunning := False;
FPaused  := False;

{ Para as paralelas também }
For LPara In FParallelAnimations Do
   Begin
   LPara.Stop;
   End;

TNeoVSyncManager.GetInstance.UnRegister(Self);
end;

procedure TNeoAnimation.Pause;
begin
If FRunning Then FPaused := True;
end;

procedure TNeoAnimation.Resume;
begin
If FRunning And FPaused Then
   Begin
   FPaused := False;
   End
Else If Not FRunning Then
   Begin
   // Se mandou continuar uma que parou por completo de rodar, reinicia
   Start;
   End;
end;

procedure TNeoAnimation.VSync(const aTime, aDeltaTime: Double);
Var
   LProgress   : Single;
   LValue      : Single;
   LLocalTime  : Single;
   LInt        : Integer;
   LColor      : TAlphaColor;
   LPoint      : TPointF;
   LRect       : TRectF;
   LPathPos    : TPointF;
   LPathTan    : TPointF;
   LA, LR, LG, LB : Byte;
   LCanReverse : Boolean;
   LIteration  : Integer;
   LSkPath     : ISkPathBuilder;
   LFirst      : Boolean;
begin
If Not FRunning Then Exit;
If FPaused      Then Exit;
FTime := FTime + aDeltaTime;
// 1. Initial Start Delay
If FTime < FDelay Then Exit;

LLocalTime := FTime - FDelay;

// 2. Main Logic c/ Overshoot Checking
If LLocalTime >= FDuration Then
   Begin
   LCanReverse := FReverse And (Not FIsReversed) And ((FReverseCount = -1) Or (FCurrentReverse < FReverseCount));

   If LCanReverse Then
      Begin
      // Congela na Borda final esperando o ReverseDelay
      LProgress := 1.0;

      If LLocalTime >= (FDuration + FReverseDelay) Then
         Begin
         Inc(FCurrentReverse);
         FIsReversed := True;
         // Retira apenas o tempo consumido pelo Reverse e seu descanso
         FTime       := FDelay + (LLocalTime - (FDuration + FReverseDelay));
         End;
      End
   Else
      Begin
      If FLoop Then
         Begin
         If (FLoopCount = -1) Or (FCurrentLoop < FLoopCount) Then
            Begin
            // Congela na borda 0.0 ou 1.0 aguardando o LoopDelay
            If FIsReversed Then LProgress := 0.0 Else LProgress := 1.0;

            If LLocalTime >= (FDuration + FLoopDelay) Then
               Begin
               Inc(FCurrentLoop);
               FIsReversed := False;
               // Preserva sobra do tickrate subtraindo apenas o bloco consumido (Duração + Delay loop)
               FTime       := FDelay + (LLocalTime - (FDuration + FLoopDelay));
               LProgress   := 0.0;
               InternalUpdateStartFinish(FCurrentLoop + FCurrentReverse);
               End;
            End
         Else
            Begin
            If FIsReversed Then LProgress := 0.0 Else LProgress := 1.0;
            Stop;
            End;
         End
      Else
         Begin
         If FIsReversed Then LProgress := 0.0 Else LProgress := 1.0;
         Stop;
         End;
      End;
   End
Else
   Begin
   If FIsReversed Then LProgress := CalculateInterpolation(LLocalTime, 1, -1, FDuration)
   Else                LProgress := CalculateInterpolation(LLocalTime, 0, 1, FDuration);
   End;

FCurrentProgress := LProgress;

// Dispara Callbacks conforme o tipo configurado
Try
   LIteration := FCurrentLoop + FCurrentReverse;

   If Assigned(FOnProcessFloat) Then
      Begin
      LValue := FStartFloat + (FFinishFloat - FStartFloat) * LProgress;
      FOnProcessFloat(LIteration, LValue);
      End;

   If Assigned(FOnProcessInt)   Then
      Begin
      LInt := Round(FStartInt + (FFinishInt - FStartInt) * LProgress);
      FOnProcessInt(LIteration, LInt);
      End;

   If Assigned(FOnProcessColor) Then
      Begin
      LA     := Round(TAlphaColorRec(FStartColor).A + (TAlphaColorRec(FFinishColor).A - TAlphaColorRec(FStartColor).A) * LProgress);
      LR     := Round(TAlphaColorRec(FStartColor).R + (TAlphaColorRec(FFinishColor).R - TAlphaColorRec(FStartColor).R) * LProgress);
      LG     := Round(TAlphaColorRec(FStartColor).G + (TAlphaColorRec(FFinishColor).G - TAlphaColorRec(FStartColor).G) * LProgress);
      LB     := Round(TAlphaColorRec(FStartColor).B + (TAlphaColorRec(FFinishColor).B - TAlphaColorRec(FStartColor).B) * LProgress);
      LColor := (LA shl 24) or (LR shl 16) or (LG shl 8) or LB;
      FOnProcessColor(LIteration, LColor);
      End;

   If Assigned(FOnProcessPoint) Then
      Begin
      LPoint.X := FStartPoint.X + (FFinishPoint.X - FStartPoint.X) * LProgress;
      LPoint.Y := FStartPoint.Y + (FFinishPoint.Y - FStartPoint.Y) * LProgress;
      FOnProcessPoint(LIteration, LPoint);
      End;

   If Assigned(FOnProcessCoordinate) Then
      Begin
      Var LCoord: TNeoMapCoordinate;
      LCoord.Latitude  := FStartCoordinate.Latitude  + (FFinishCoordinate.Latitude  - FStartCoordinate.Latitude)  * LProgress;
      LCoord.Longitude := FStartCoordinate.Longitude + (FFinishCoordinate.Longitude - FStartCoordinate.Longitude) * LProgress;
      FOnProcessCoordinate(LIteration, LProgress, LCoord);
      End;

   If Assigned(FOnProcessRect)  Then
      Begin
      LRect.Left   := FStartRect.Left   + (FFinishRect.Left   - FStartRect.Left)   * LProgress;
      LRect.Top    := FStartRect.Top    + (FFinishRect.Top    - FStartRect.Top)    * LProgress;
      LRect.Right  := FStartRect.Right  + (FFinishRect.Right  - FStartRect.Right)  * LProgress;
      LRect.Bottom := FStartRect.Bottom + (FFinishRect.Bottom - FStartRect.Bottom) * LProgress;
      FOnProcessRect(LIteration, LRect);
      End;

   { Path SVG: usa LProgress (0.0-1.0) como percurso relativo na curva }
   If Assigned(FPathMeasure) Then
      Begin
      FPathMeasure.GetPositionAndTangent(FPathLength * LProgress, LPathPos, LPathTan);
      If Assigned(FOnProcessPath)      Then FOnProcessPath   (LIteration, LPathPos);
      If Assigned(FOnProcessPathTan)   Then FOnProcessPathTan(LIteration, LPathPos, LPathTan);
      If Assigned(FOnProcessPathAngle) Then
         FOnProcessPathAngle(LIteration, LPathPos, ArcTan2(LPathTan.Y, LPathTan.X) * (180 / Pi));
      End;

   If Assigned(FMorphEngine) And Assigned(FOnProcessMorph) Then
      Begin
      If FMorphBuilder = Nil Then
         FMorphBuilder := TSkPathBuilder.Create;
      LSkPath := FMorphBuilder;
      LFirst  := True;
      TNeoMorph(FMorphEngine).ForEachCubic(LProgress, Procedure(aCubic: TNeoMutableCubic)
         Begin
         If LFirst Then
            Begin
            LSkPath.MoveTo(aCubic.Anchor0X, aCubic.Anchor0Y);
            LFirst := False;
            End;
         LSkPath.CubicTo(aCubic.Control0X, aCubic.Control0Y,
                         aCubic.Control1X, aCubic.Control1Y,
                         aCubic.Anchor1X, aCubic.Anchor1Y);
         End);
      LSkPath.Close;
      FOnProcessMorph(LIteration, LSkPath.Detach);
      End;

Except
   Stop;
   FNextAnimation := Nil;
   FOnFinishProc  := Nil;
   End;

If Not FRunning Then
   Begin
   If Assigned(FOnFinishProc) Then
      Try
         FOnFinishProc();
      Except
      End;
   
   { Tenta disparar a sequência ou notifica o dono/anterior para limpeza }
   CheckSequence;
   End;

   // Se não for persistente e já tiver parado (Root cuidará do Release total)
   // O TDictionary agora serve apenas para CancealAnimation via ID
End;

procedure TNeoAnimation.CheckSequence;
Var
   LPara        : TNeoAnimation;
   LAllFinished : Boolean;
begin
{ Se este nó ainda estiver rodando, ele ainda não pode disparar o próximo }
If FRunning Then Exit;

{ Se houver braços paralelos, todos devem estar parados }
LAllFinished := True;
For LPara In FParallelAnimations Do
   Begin
   If LPara.PropRunning Then
      Begin
      LAllFinished := False;
      Break;
      End;
   End;

If LAllFinished Then
   Begin
   If Assigned(FNextAnimation) Then
      Begin
      FNextAnimation.InternalStart;
      End
   Else
      Begin
      { Eu terminei (e meus paralelos também). Propago para cima até o Root }
      If Assigned(FOwner) Then
         Begin
         FOwner.CheckSequence;
         Exit;
         End
      Else If Assigned(FPrevAnimation) Then
         Begin
         FPrevAnimation.CheckSequence;
         Exit;
         End
      Else If Not FPersistent Then
         Begin
         { Eu sou o Root e tudo acabou. Cancelamento via ID para garantir limpeza segura no PostTask }
         TNeoAnimator.CancelAnimation(FID);
         Exit;
         End;
      End;
   End;
end;

procedure TNeoAnimation.InternalUpdateStartFinish(const aIteration: Integer);
begin
If Assigned(FStartFuncFloat)  Then
   Begin
   FStartFloat  := FStartFuncFloat(aIteration);
   FStartInt    := 0;
   End;
If Assigned(FFinishFuncFloat) Then
   Begin
   FFinishFloat := FFinishFuncFloat(aIteration);
   FFinishInt   := 0;
   End;
If Assigned(FStartFuncInt)  Then
   Begin
   FStartFloat  := 0;
   FStartInt    := FStartFuncInt(aIteration);
   End;
If Assigned(FFinishFuncInt) Then
   Begin
   FFinishFloat := 0;
   FFinishInt   := FStartFuncInt(aIteration);
   End;
If Assigned(FStartFuncColor)  Then FStartColor  := FStartFuncColor (aIteration);
If Assigned(FFinishFuncColor) Then FFinishColor := FFinishFuncColor(aIteration);
If Assigned(FStartFuncPoint)  Then FStartPoint  := FStartFuncPoint (aIteration);
If Assigned(FFinishFuncPoint) Then FFinishPoint := FFinishFuncPoint(aIteration);
If Assigned(FStartFuncRect)   Then FStartRect   := FStartFuncRect  (aIteration);
If Assigned(FFinishFuncRect)  Then FFinishRect  := FFinishFuncRect (aIteration);
If Assigned(FDurationFunc)    Then FDuration    := FDurationFunc   (aIteration);
end;

function TNeoAnimation.CalculateInterpolation(const aTime, aStart, aChange, aDuration: Single): Single;
Begin
Case FInterpolation Of
   TNeoInterpolationType.Linear      : Result := InterpolateLinear (aTime, aStart, aChange, aDuration);
   TNeoInterpolationType.Quadratic   : Result := InterpolateQuad   (aTime, aStart, aChange, aDuration, FAnimationType);
   TNeoInterpolationType.Cubic       : Result := InterpolateCubic  (aTime, aStart, aChange, aDuration, FAnimationType);
   TNeoInterpolationType.Quartic     : Result := InterpolateQuart  (aTime, aStart, aChange, aDuration, FAnimationType);
   TNeoInterpolationType.Quintic     : Result := InterpolateQuint  (aTime, aStart, aChange, aDuration, FAnimationType);
   TNeoInterpolationType.Sinusoidal  : Result := InterpolateSine   (aTime, aStart, aChange, aDuration, FAnimationType);
   TNeoInterpolationType.Exponential : Result := InterpolateExpo   (aTime, aStart, aChange, aDuration, FAnimationType);
   TNeoInterpolationType.Circular    : Result := InterpolateCirc   (aTime, aStart, aChange, aDuration, FAnimationType);
   TNeoInterpolationType.Elastic     : Result := InterpolateElastic(aTime, aStart, aChange, aDuration, 0, 0, FAnimationType);
   TNeoInterpolationType.Back        : Result := InterpolateBack   (aTime, aStart, aChange, aDuration, 0, FAnimationType);
   TNeoInterpolationType.Bounce      : Result := InterpolateBounce (aTime, aStart, aChange, aDuration, FAnimationType);
Else
   Result := aStart + aChange;
   End;
End;

{ TNeoAnimator }

class function TNeoAnimator.GetNextID: Integer;
begin
Result := TInterlocked.Increment(FNextID);
end;

class function TNeoAnimator.Setup: TNeoAnimation;
Var
   LAni : TNeoAnimation;
begin
FLock.Enter;
Try
   If FAnimations = Nil Then
      FAnimations := TDictionary<Integer, TNeoAnimation>.Create;

   LAni     := TNeoAnimation.Create;
   LAni.FID := GetNextID;
   FAnimations.Add(LAni.FID, LAni);
   Result := LAni;
Finally
   FLock.Leave;
   End;
end;

class procedure TNeoAnimator.CancelAnimation(const aID: Integer);
Var
   LAni : TNeoAnimation;
begin
If FLock = Nil Then Exit;
LAni := Nil;

FLock.Enter;
Try
   { Mantém no dicionário até o Free — se PostTask não rodar (shutdown), finalization libera }
   If (FAnimations <> Nil) And FAnimations.TryGetValue(aID, LAni) Then;
Finally
   FLock.Leave;
   End;
If LAni <> Nil Then
   Begin
   LAni.Stop;
   { Liberação síncrona: PostTask não roda no shutdown e deixava animações órfãs no dicionário }
   FreeAnimation(aID);
   End;
end;

class procedure TNeoAnimator.FreeAnimation(const aID: Integer);
Var
   LAni : TNeoAnimation;
begin
If (FLock = Nil) Or (aID = 0) Then Exit;
LAni := Nil;

FLock.Enter;
Try
   If (FAnimations <> Nil) And FAnimations.TryGetValue(aID, LAni) Then
      Begin
      FAnimations.Remove(aID);
      End;
Finally
   FLock.Leave;
   End;
If LAni <> Nil Then
   Begin
   LAni.Stop;
   LAni.Free;
   End;
end;

class procedure TNeoAnimator.FreeAllAnimations;
Var
   LAni       : TNeoAnimation;
   LToRelease : TList<TNeoAnimation>;
begin
If FLock = Nil Then Exit;

LToRelease := TList<TNeoAnimation>.Create;
try
   FLock.Enter;
   Try
      If FAnimations <> Nil Then
         Begin
         For LAni In FAnimations.Values Do
            LToRelease.Add(LAni);
         FAnimations.Clear;
         End;
   Finally
      FLock.Leave;
      End;
   for LAni in LToRelease do
      begin
      LAni.Stop;
      LAni.Free;
      end;
finally
   LToRelease.Free;
   end;
end;

class function TNeoAnimator.HasRunningAnimations : Boolean;
var
   LAni : TNeoAnimation;
begin
Result := False;
If (FLock = Nil) Or (FAnimations = Nil) Then Exit;
FLock.Enter;
Try
   For LAni In FAnimations.Values Do
      If LAni.PropRunning Then
         Exit(True);
Finally
   FLock.Leave;
   End;
end;

class procedure TNeoAnimator.RemoveAnimation(const aID: Integer);
begin
If FLock <> Nil Then
   Begin
   FLock.Enter;
   Try
      If (FAnimations <> Nil) And FAnimations.ContainsKey(aID) Then
         Begin
         FAnimations.Remove(aID);
         End;
   Finally
      FLock.Leave;
      End;
   End;
end;

class destructor TNeoAnimator.Destroy;
begin
FreeAllAnimations;
If FLock <> Nil Then
   FreeAndNil(FLock);
end;

class procedure TNeoAnimator.AnimateFloat(const aStart, aStop, aDuration: Single; aOnProcess: TNeoAniProc; aOnFinish: TProc);
begin
Setup.StartFrom(aStart).FinishAt(aStop).Duration(aDuration).AnimateFloat(aOnProcess).OnFinish(aOnFinish).Start;
end;

class procedure TNeoAnimator.AnimateColor(const aStart, aStop: TAlphaColor; const aDuration: Single; aOnProcess: TNeoAniColorProc; aOnFinish: TProc);
begin
Setup.StartFrom(aStart).FinishAt(aStop).Duration(aDuration).AnimateColor(aOnProcess).OnFinish(aOnFinish).Start;
end;

class procedure TNeoAnimator.AnimatePoint(const aStart, aStop: TPointF; const aDuration: Single; aOnProcess: TNeoAniPointProc; aOnFinish: TProc);
begin
Setup.StartFrom(aStart).FinishAt(aStop).Duration(aDuration).AnimatePoint(aOnProcess).OnFinish(aOnFinish).Start;
end;

class procedure TNeoAnimator.AnimateCoordinate(const aStart, aStop: TNeoMapCoordinate; const aDuration: Single; aOnProcess: TNeoAniCoordinateProc; aOnFinish: TProc);
begin
Setup.StartFrom(aStart).FinishAt(aStop).Duration(aDuration).AnimateCoordinate(aOnProcess).OnFinish(aOnFinish).Start;
end;

Class Procedure TNeoAnimator.FadeIn(aTarget : TNeoCoreControl; aTime : Single; aOnFinish : TProc);
Begin
If aTarget = Nil Then Exit;
Setup
   .StartFrom(aTarget.PropOpacity)
   .FinishAt  (1.0)
   .Duration  (aTime)
   .AnimateFloat(Procedure(aI : Integer; aV : Single) Begin aTarget.Opacity(aV); End)
   .OnFinish  (aOnFinish)
   .Start;
End;

Class Procedure TNeoAnimator.FadeOut(aTarget : TNeoCoreControl; aTime : Single; aOnFinish : TProc);
Begin
If aTarget = Nil Then Exit;
Setup
   .StartFrom(aTarget.PropOpacity)
   .FinishAt  (0.0)
   .Duration  (aTime)
   .AnimateFloat(Procedure(aI : Integer; aV : Single) Begin aTarget.Opacity(aV); End)
   .OnFinish  (aOnFinish)
   .Start;
End;

Class Procedure TNeoAnimator.MoveTo(aTarget : TNeoCoreControl; aX, aY : Single; aTime : Single; aOnFinish : TProc);
Begin
If aTarget = Nil Then Exit;
Setup
   .StartFrom(PointF(aTarget.PropX, aTarget.PropY))
   .FinishAt  (PointF(aX, aY))
   .Duration  (aTime)
   .AnimatePoint(Procedure(aI : Integer; aV : TPointF) Begin aTarget.X(aV.X); aTarget.Y(aV.Y); End)
   .OnFinish  (aOnFinish)
   .Start;
End;

Class Procedure TNeoAnimator.MorphTo(aTarget   : TNeoCoreControl;
                                    aDestRect : TRectF;
                                    aTime     : Single;
                                    aOnFinish : TProc);
Begin
If aTarget = Nil Then Exit;
Setup
   .StartFrom(RectF(aTarget.PropX, aTarget.PropY, aTarget.PropX + aTarget.PropWidth, aTarget.PropY + aTarget.PropHeight))
   .FinishAt  (aDestRect)
   .Duration  (aTime)
   .AnimateRect(Procedure(aI : Integer; aV : TRectF)
      Begin
      aTarget
         .X     (aV.Left)
         .Y     (aV.Top)
         .Width (aV.Width)
         .Height(aV.Height);
      End)
   .OnFinish  (aOnFinish)
   .Start;
End;

Class Procedure TNeoAnimator.Inflate(aTarget   : TNeoCoreControl;
                                    aRadiusX  : Single;
                                    aRadiusY  : Single;
                                    aTime     : Single;
                                    aOnFinish : TProc);
Var
   LDest : TRectF;
Begin
If aTarget = Nil Then Exit;
LDest := RectF(aTarget.PropX - aRadiusX,
               aTarget.PropY - aRadiusY,
               aTarget.PropX + aTarget.PropWidth  + aRadiusX,
               aTarget.PropY + aTarget.PropHeight + aRadiusY);
MorphTo(aTarget, LDest, aTime, aOnFinish);
End;

Class Procedure TNeoAnimator.Pulse(aTarget   : TNeoCoreControl;
                                  aRadiusX  : Single;
                                  aRadiusY  : Single;
                                  aTime     : Single;
                                  aCount    : Integer;
                                  aOnFinish : TProc);
Var
   LOrigin : TRectF;
   LDest   : TRectF;
Begin
If aTarget = Nil Then Exit;
LOrigin := RectF(aTarget.PropX,
                 aTarget.PropY,
                 aTarget.PropX + aTarget.PropWidth,
                 aTarget.PropY + aTarget.PropHeight);
LDest   := RectF(aTarget.PropX - aRadiusX,
                 aTarget.PropY - aRadiusY,
                 aTarget.PropX + aTarget.PropWidth  + aRadiusX,
                 aTarget.PropY + aTarget.PropHeight + aRadiusY);
Setup
   .StartFrom(LOrigin)
   .FinishAt  (LDest)
   .Duration  (aTime)
   .Reverse   (True, aCount)
   .Loop      (aCount > 1, aCount - 1)
   .AnimateRect(Procedure(aI : Integer; aV : TRectF)
      Begin
      aTarget
         .X(aV.Left)
         .Y(aV.Top)
         .Width(aV.Width)
         .Height(aV.Height);
      End)
   .OnFinish  (aOnFinish)
   .Start;
End;
class procedure TNeoAnimator.Morph(aPolyStart, aPolyEnd: TObject; const aDuration: Single; aOnProcess: TNeoAniMorphProc; aOnFinish: TProc);
Var
   LMorphEngine : TNeoMorph;
Begin
If (aPolyStart = Nil) Or (aPolyEnd = Nil) Then Exit;

// O Animation vai possuir o LMorphEngine e cuidar de seu Free.
LMorphEngine := TNeoMorph.Create(TNeoRoundedPolygon(aPolyStart), TNeoRoundedPolygon(aPolyEnd));

Setup
   .StartFrom(0.0)
   .FinishAt (1.0)
   .Duration (aDuration)
   .AnimateMorph(LMorphEngine, aOnProcess)
   .OnFinish (aOnFinish)
   .Start;
End;

initialization
TNeoAnimator.FNextID := 0;
TNeoAnimator.FLock   := TCriticalSection.Create;

finalization
TNeoAnimator.FreeAllAnimations;
If TNeoAnimator.FAnimations <> Nil Then
   FreeAndNil(TNeoAnimator.FAnimations);
If TNeoAnimator.FLock <> Nil Then
   FreeAndNil(TNeoAnimator.FLock);
end.
