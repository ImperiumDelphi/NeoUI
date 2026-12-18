Unit uMainNaviBar;

{ Frame principal Mobile-First do NeoUI Showcase: 5 abas na NaviBar inferior. }

Interface

Uses
   NeoUI.NaviBarFrame;

Type
   TMainNaviBar = Class(TNeoNaviBarFrame)
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   NeoUI.FrameManager;

Constructor TMainNaviBar.Create;
Begin
Inherited Create;
BeginConfig
   .Bottom
   .StartIndex(0)
   .BackBehavior.BackToFirst
//   .FloatingButtons
   .NaviBar
      .AddButton.Icon.Name('Home')           .Done.Text.Value('Charts') .Done.Frame('Dashboard').Done
      .AddButton.Icon.Name('ListgridOutline').Done.Text.Value('Tabela') .Done.Frame('DataTable').Done
      .AddButton.Icon.Name('Tune')           .Done.Text.Value('Widgets').Done.Frame('Componentes').Done
      .AddButton.Icon.Name('Check')          .Done.Text.Value('Wizard') .Done.Frame('Wizard').Done
      .AddButton.Icon.Name('Star')           .Done.Text.Value('Lab')    .Done.Frame('Lab').Done
      .Done
   .Done;
End;

Initialization
TNeoFrameManager.Register('MainNaviBar', TMainNaviBar);

End.
