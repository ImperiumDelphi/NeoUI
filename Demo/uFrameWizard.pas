Unit uFrameWizard;

{ Vitrine Mobile-First do TNeoStepIndicator 2.0:
  4 Variantes (Circles, Dots, Segmented, Pills), 2 Orientações (Horizontal e
  Vertical), estados semânticos (Warning, Error, Completed), Trim Path no Check
  e transições direcionais suaves dos cartões de etapa! }

Interface

Uses
   NeoUI.FrameBase;

Type
   TFrameWizard = Class(TNeoFrameBase)
   Private
      FIsVertical : Boolean;
      Procedure ApplyOrientationLayout;
      Procedure RenderStepContent(Const aIndex : Integer);
      Procedure AnimateCardTransition(Const aForward : Boolean);
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.UITypes,
   NeoUI.Interfaces,
   NeoUI.Ani,
   NeoUI.Buttons,
   NeoUI.PillSelect,
   NeoUI.Widget,
   NeoUI.Dialogs,
   NeoUI.Dialogs.Default,
   NeoUI.FrameManager,
   uDemoHelpers;

Constructor TFrameWizard.Create;
Var
   LPrevIdx : Integer;
Begin
Inherited Create;
Role.Main;
FIsVertical := False;
LPrevIdx    := 0;

Children([
   MakeDemoHeader('StepIndicator 2.0', '4 variantes · Horizontal/Vertical · Validação'),
   { Controles ao vivo: Variante + Orientação }
   Widget.Layout.Simple
      .Align.Top.Height(62).Margins(12, 2, 12, 4)
      .Children([
         Widget.PillSelect
            .AddValue('c', 'Circles')
            .AddValue('d', 'Dots')
            .AddValue('s', 'Segment')
            .AddValue('p', 'Pills')
            .Index(0)
            .OnChange(Procedure(aSender : TObject)
               Var
                  LV : String;
               Begin
               LV := TNeoPillSelect(aSender).PropValue;
               If LV = 'd' Then Widget.StepIndicator('WizardStepper').Variant.Dots
               Else If LV = 's' Then Widget.StepIndicator('WizardStepper').Variant.Segmented
               Else If LV = 'p' Then Widget.StepIndicator('WizardStepper').Variant.Pills
               Else Widget.StepIndicator('WizardStepper').Variant.Circles;
               End)
            .Align.Client.Margins(0, 2, 6, 2),
         Widget.PillSelect
            .AddValue('h', 'Horiz')
            .AddValue('v', 'Vert')
            .Index(0)
            .OnChange(Procedure(aSender : TObject)
               Begin
               FIsVertical := (TNeoPillSelect(aSender).PropValue = 'v');
               ApplyOrientationLayout;
               End)
            .Align.Right.Width(116).Margins(0, 2, 0, 2)
      ]),
   { Área do Stepper + Conteúdo da Etapa }
   Widget.Layout.Simple
      .Align.Client
      .Margins(12, 4, 12, 6)
      .Children([
         Widget.StepIndicator('WizardStepper')
            .Variant.Circles
            .Orientation.Horizontal
            .LabelPos.Bottom
            .Navigation.Free
            .Step.Title('Dados')    .Subtitle('Pessoais')  .Icon('User') .Done
            .Step.Title('Endereço') .Subtitle('Entrega')   .Icon('Map')  .Done
            .Step.Title('Pagamento').Subtitle('Pix/Cartão').Icon('Star') .Done
            .Step.Title('Revisão')  .Subtitle('Confirmar') .Icon('Check').Done
            .OnChange(Procedure(aIdx : Integer)
               Var
                  LForward : Boolean;
               Begin
               LForward := aIdx >= LPrevIdx;
               LPrevIdx := aIdx;
               RenderStepContent(aIdx);
               AnimateCardTransition(LForward);
               End),
         Widget.Panel('WizardContentCard')
            .Role.Primary
            .Align.Client
            .Margins(0, 8, 0, 0)
            .Children([
               Widget.Text('WizardStepTitle')
                  .Text.Font.Size(17).Weight.Bold.Done.WordWrap.Done
                  .Caption('Etapa 1 · Dados Pessoais')
                  .AutoHeight.Align.Top.Margins(16, 16, 16, 6),
               Widget.Text('WizardStepDesc')
                  .Text.Font.Size(13).Done.WordWrap.Align.VerticalLeading.Done
                  .Caption('Preencha o campo abaixo ou tente avançar vazio para testar o estado StepError no StepIndicator.')
                  .AutoHeight.Align.Top.Margins(16, 0, 16, 10),
               Widget.Edit('WizardNomeEdit')
                  .TextPrompt('Seu nome (obrigatório na Etapa 1)')
                  .Text('Jaques Nascimento')
                  .Prompt.Inner
                  .Align.Top.Height(50).Margins(16, 4, 16, 8)
            ])
      ]),
   { Barra de Navegação do Wizard }
   Widget.Layout.Simple
      .Align.Bottom.Height(48).Margins(12, 4, 12, 10)
      .Children([
         Widget.TextButton
            .Caption('Anterior')
            .OnClick(Procedure Begin Widget.StepIndicator('WizardStepper').Previous; End)
            .Role.Primary
            .Align.Left.Width(94).Margins(0, 2, 6, 2),
         Widget.TextButton
            .Caption('Alerta')
            .OnClick(Procedure
               Begin
               Widget.StepIndicator('WizardStepper').StepWarning(Widget.StepIndicator('WizardStepper').PropCurrentIndex, 'Revisar');
               End)
            .Role.Secondary
            .Align.Left.Width(76).Margins(0, 2, 6, 2),
         Widget.TextButton
            .Caption('Reset')
            .OnClick(Procedure
               Begin
               Widget.StepIndicator('WizardStepper').Reset;
               RenderStepContent(0);
               End)
            .Role.Secondary
            .Align.Left.Width(70).Margins(0, 2, 6, 2),
         Widget.TextButton
            .Caption('Próximo')
            .OnClick(Procedure
               Begin
               If (Widget.StepIndicator('WizardStepper').PropCurrentIndex = 0) And
                  (Trim(Widget.Edit('WizardNomeEdit').PropText) = '') Then
                  Begin
                  Widget.StepIndicator('WizardStepper').StepError(0, 'Obrigatório');
                  Dialogs.Warning.Text('Informe seu nome antes de avançar!').Show;
                  Exit;
                  End;
               Widget.StepIndicator('WizardStepper').StepClearStatus(
                  Widget.StepIndicator('WizardStepper').PropCurrentIndex);
               Widget.StepIndicator('WizardStepper').Next;
               If Widget.StepIndicator('WizardStepper').PropAllCompleted Then
                  Dialogs.Success.Text('Fluxo concluído! Todos os passos marcados com Check animado.').Show;
               End)
            .Role.Accent
            .Align.Client.Margins(0, 2, 0, 2)
      ])
]);

ApplyOrientationLayout;
RenderStepContent(0);
End;

Procedure TFrameWizard.ApplyOrientationLayout;
Begin
If FIsVertical Then
   Begin
   Widget.StepIndicator('WizardStepper').Orientation.Vertical.Align.Left.Width(134).Margins(0, 0, 8, 0);
   Widget.Panel('WizardContentCard').Align.Client.Margins(0, 0, 0, 0);
   End
Else
   Begin
   Widget.StepIndicator('WizardStepper').Orientation.Horizontal.Align.Top.Height(84).Margins(0, 0, 0, 8);
   Widget.Panel('WizardContentCard').Align.Client.Margins(0, 0, 0, 0);
   End;
ForceAlign;
End;

Procedure TFrameWizard.RenderStepContent(Const aIndex : Integer);
Begin
Widget.Edit('WizardNomeEdit').Visible(aIndex = 0);
Case aIndex Of
   0:
      Begin
      Widget.Text('WizardStepTitle').Caption('Etapa 1 · Dados Pessoais');
      Widget.Text('WizardStepDesc').Caption('Limpe o nome abaixo e toque em "Próximo" para ver a validação com StepError ao vivo.');
      End;
   1:
      Begin
      Widget.Text('WizardStepTitle').Caption('Etapa 2 · Endereço de Entrega');
      Widget.Text('WizardStepDesc').Caption('Observe como a transição desliza Horizontalmente ou Verticalmente (cima/baixo) conforme a orientação escolhida.');
      End;
   2:
      Begin
      Widget.Text('WizardStepTitle').Caption('Etapa 3 · Forma de Pagamento');
      Widget.Text('WizardStepDesc').Caption('Você também pode vincular Frames reais em .Step.Title(...).Frame(''NomeDoFrame'').Done para transição automática via FrameManager.');
      End;
   3:
      Begin
      Widget.Text('WizardStepTitle').Caption('Etapa 4 · Revisão & Conclusão');
      Widget.Text('WizardStepDesc').Caption('Toque em "Próximo" para disparar .CompleteAll e ver a animação Trim Path do Check no passo final!');
      End;
   End;
Widget.Panel('WizardContentCard').ForceAlign;
End;

Procedure TFrameWizard.AnimateCardTransition(Const aForward : Boolean);
Var
   LStart : Single;
Begin
If aForward Then LStart := 28 Else LStart := -28;
TNeoAnimator.Setup
   .StartFrom(LStart)
   .FinishAt (0)
   .Duration (0.24)
   .AniType.EaseOut
   .Interpolation.Cubic
   .AnimateFloat(Procedure(aIdx : Integer; aVal : Single)
      Begin
      If FIsVertical Then
         Widget.Panel('WizardContentCard').Margins(0, aVal, 0, -aVal)
      Else
         Widget.Panel('WizardContentCard').Margins(aVal, 0, -aVal, 0);
      End)
   .Start;
End;

Initialization
TNeoFrameManager.Register('Wizard', TFrameWizard);

End.
