# Movimento Avançado (Spring Physics, Motion Tokens e Morphing)

Além do `TNeoAnimator` (ver `06_animations.md`), o NeoUI tem um motor de **física de mola** (M3 Expressive) usado internamente por botões, switches e cartões, além de **morphing de formas** e **tokens de movimento** vindos do tema.

> Fonte de verdade: `NeoUI.PhysicalMotion.pas`, `NeoUI.MotionScheme.pas`, `NeoUI.MorphWidget.pas`, `NeoUI.Theme.pas`.

## 1. Física de Mola (`INeoPhysicalMotion` / `TNeoSpringMotion`)
Usado para movimento natural (amortecimento harmônico). Você cria o motor passando um *listener* que recebe os valores a cada frame.

```pascal
uses NeoUI.PhysicalMotion;

type
   TMeuWidget = class(TNeoWidget, INeoPhysicalMotionListener)
   private
      FSpring : INeoPhysicalMotion;
      procedure OnSpringPhysicsChanged(const aValue: Single);
      procedure OnSpringPhysicsStopped;
   end;

// No Create:
FSpring := TNeoSpringMotion.Create(Self);
FSpring.Setup(400.0, 20.0, 1.0);   // Stiffness, Damping, Mass
FSpring.Reset(1.0);                // posição inicial

// Para animar até um alvo (ex.: ao pressionar):
FSpring.AnimateTo(0.92);

// O listener recebe cada frame:
procedure TMeuWidget.OnSpringPhysicsChanged(const aValue: Single);
begin
   Transform.Reset.Pivot(0.5, 0.5).Scale(aValue).Done;
   MarkDirty;
end;
```

`INeoPhysicalMotion`: `Setup(stiffness, damping, mass=1.0)`, `Reset(value)`, `AnimateTo(target)`.
`INeoPhysicalMotionListener`: `OnSpringPhysicsChanged(value)`, `OnSpringPhysicsStopped`.

## 2. Tokens de movimento do tema (`Motion`)
Em vez de chutar stiffness/damping, puxe os presets do tema (M3 Expressive):

```pascal
uses NeoUI.Theme;

var LSpec := TNeoThemeManager.Instance.Theme.Motion.Expressive.FastSpatial;
FSpring.Setup(LSpec.Stiffness, LSpec.Damping, 1.0);
```
`LSpec` é um `TNeoSpringSpec` (`Stiffness`, `Damping`). Há famílias de molas (ex.: `Expressive`) com variações (`FastSpatial`, etc.) — veja `NeoUI.MotionScheme.pas`.

## 3. Morphing de formas (`Widget.Morph`)
Anima a transição entre duas formas (polígonos arredondados).

```pascal
uses NeoUI.Widget;

Widget.Morph
   .From(LPoligonoInicial)      // TNeoRoundedPolygon
   .ToShape(LPoligonoFinal)
   .Duration(0.6)
   .Loop(True)
   .Reverse(True)
   .AutoRotate(True)
   .Start;                      // retorna o TNeoMorphWidget
```

## 4. Animação de propriedade ligada à mola
Combine com `TNeoAnimator` quando precisar de interpolação simples, e use a mola quando quiser sensação física (overshoot/bounce). Botões NeoUI já fazem isso: ao pressionar, animam a escala via mola e fazem morphing dos cantos.

## 5. Rotação visual (`RotationX` / `RotationY`)

Todo `TNeoCoreControl` gira na pintura, sem mudar o retângulo de layout.

- `RotationAngle(graus)` gira no plano, em torno de `RotationCenter(x, y)`.
- `RotationX(graus)` e `RotationY(graus)` tombam o controle no eixo (efeito de carta virando). O pivô é `RotationCenter3D(x, y)`, em fração da largura e da altura. O padrão é o centro (`0.5`, `0.5`).
- `Perspective(distancia)` abre o trapézio. `0` usa duas vezes e meia o maior lado do controle.

```pascal
Widget.Image
   .RotationCenter3D(0.5, 0.5)
   .RotationY(35);
```

## 6. Navegação por gesto / inércia
- `TNeoScroll` (ver `03_layout_and_navigation.md`) usa inércia física (`INeoPhysicalInertiaListener`).
- `NeoUI.PanNavigation.pas` provê navegação entre frames por gesto de arraste (pan).
- `Services.Kinetic` (`INeoKineticProvider`) fornece dados cinéticos para efeitos dependentes de movimento.

> Para a maioria dos casos de UI (fade, contadores, mover, cor), prefira o `TNeoAnimator` do doc 06. Use a física de mola quando estiver criando um componente novo com feedback tátil.
