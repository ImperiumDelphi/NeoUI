unit NeoUI.MotionScheme;

interface

type
   { TNeoSpringSpec: Guarda as propriedades de Tensão e Amortecimento da Mola }
   TNeoSpringSpec = record
      Stiffness: Single;
      Damping: Single;
      constructor Create(const aStiffness, aDamping: Single);
   end;

   { TNeoMotionVariant: Agrupa todos os arquétipos espaciais e de efeitos de um MotionScheme }
   TNeoMotionVariant = record
      DefaultSpatial : TNeoSpringSpec;
      FastSpatial    : TNeoSpringSpec;
      SlowSpatial    : TNeoSpringSpec;

      DefaultEffects : TNeoSpringSpec;
      FastEffects    : TNeoSpringSpec;
      SlowEffects    : TNeoSpringSpec;
   end;

   { TNeoMotionScheme: Fornece os esquemas globais do tema (Standard vs Expressive) }
   TNeoMotionScheme = class
   private
      FStandard   : TNeoMotionVariant;
      FExpressive : TNeoMotionVariant;
      procedure InitializeM3Standard;
      procedure InitializeM3Expressive;
   public
      constructor Create;
      property Standard   : TNeoMotionVariant Read FStandard;
      property Expressive : TNeoMotionVariant Read FExpressive;
   end;

implementation

{ TNeoSpringSpec }

constructor TNeoSpringSpec.Create(const aStiffness, aDamping: Single);
begin
Stiffness := aStiffness;
Damping   := aDamping;
end;

{ TNeoMotionScheme }

constructor TNeoMotionScheme.Create;
begin
InitializeM3Standard;
InitializeM3Expressive;
end;

procedure TNeoMotionScheme.InitializeM3Standard;
begin
// Standard = Movimentos utilitários, dia a dia. Menos elástico (Damping alto), muito direto.
// Equivalente ao Material 3 Standard Motion Tokens.
FStandard.DefaultSpatial := TNeoSpringSpec.Create(300.0, 30.0);
FStandard.FastSpatial    := TNeoSpringSpec.Create(500.0, 35.0);
FStandard.SlowSpatial    := TNeoSpringSpec.Create(150.0, 20.0);

FStandard.DefaultEffects := TNeoSpringSpec.Create(300.0, 30.0);
FStandard.FastEffects    := TNeoSpringSpec.Create(500.0, 35.0);
FStandard.SlowEffects    := TNeoSpringSpec.Create(150.0, 20.0);
end;

procedure TNeoMotionScheme.InitializeM3Expressive;
begin
// Expressive = Hero Interactions. Alta tensão e baixo atrito, mola super bouncyl.
// Os valores de Damping são menores criando curvas elásticas.
FExpressive.DefaultSpatial := TNeoSpringSpec.Create(350.0, 22.0);
FExpressive.FastSpatial    := TNeoSpringSpec.Create(500.0, 25.0);
FExpressive.SlowSpatial    := TNeoSpringSpec.Create(200.0, 15.0);

FExpressive.DefaultEffects := TNeoSpringSpec.Create(350.0, 22.0);
FExpressive.FastEffects    := TNeoSpringSpec.Create(500.0, 25.0);
FExpressive.SlowEffects    := TNeoSpringSpec.Create(200.0, 15.0);
end;

end.
