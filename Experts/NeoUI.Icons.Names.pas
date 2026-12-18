unit NeoUI.Icons.Names;

interface

{$SCOPEDENUMS ON}

type
   { Record de auxílio para autocomplete de ícones no framework NeoUI.
     Fornece constantes para os ícones padrão do framework. }
   ISIconName = Record
   Public
      { Ícones de Navegação e Sistema }
      Const Prev          = 'Prev';
      Const Menu          = 'Menu';
      Const Search        = 'Search';
      Const Add           = 'Add';
      Const Save          = 'Save';
      Const Delete        = 'Delete';
      Const Cancel        = 'Cancel';
      Const Check         = 'Check';
      Const ArrowLeft     = 'ArrowLeft';
      Const ArrowRight    = 'ArrowRight';
      Const ArrowUp       = 'ArrowUp';
      Const ArrowDown     = 'ArrowDown';
      
      { Ícones de Status e UI }
      Const Info          = 'Info';
      Const Alert         = 'Alert';
      Const Config        = 'Config';
      Const MoreV         = 'MoreV';
      Const Person        = 'Person';
      Const Home          = 'Home';
      Const Refresh       = 'Refresh';
      Const Filter        = 'Filter';
      Const Share         = 'Share';
   End;

implementation

end.
