# Gerenciamento de Threads (TNeoThreads)

O `NeoUI` possui um gerenciador de *Thread Pool* embutido extremamente leve e otimizado (`TNeoThreads`). 
Ele substitui o uso manual de `TThread.CreateAnonymousThread` ou o `TTask` nativo do Delphi, trazendo suporte a filas nomeadas, callbacks estruturados (Action, Finally, Exception) e limites de concorrência por grupo.

> Fonte de verdade: `NeoUI.Threads.pas`. Use `Dialogs`/`Widget` para feedback (precisa de `NeoUI.Dialogs`/`NeoUI.Widget` no `uses`). Atualizações de UI sempre dentro de `TThread.Synchronize`.

## 1. Executando uma Tarefa em Background
Para executar processamentos pesados sem travar a interface visual (Main Thread), utilize o `TNeoThreads.AddTask`.

### Exemplo Básico (Ação + Finalização na UI)
```pascal
uses NeoUI.Threads;

// Adiciona uma tarefa na fila do Thread Pool
TNeoThreads.AddTask('CarregarDadosDB',
  // 1. Ação Pesada (Roda na Thread Secundária)
  procedure
  begin
    // Lógica pesada (Ex: Queries complexas, cálculos)
    Sleep(2000); 
  end,
  
  // 2. Finally (OPCIONAL - Roda ao terminar a Thread principal)
  // Útil para sincronizar o retorno visual
  procedure
  begin
    TThread.Synchronize(nil,
      procedure
      begin
        // Atualize a UI aqui (parar indicadores, mostrar mensagem, etc.)
        Widget.LoadingIndicator('Carregando').Stop;
        Dialogs.ShowMessage.Text('Dados carregados!').Show;
      end);
  end
);
```

> [!WARNING]
> Nunca altere componentes visuais (`Widget.Text`, etc) diretamente dentro da `Action` principal da Thread. Sempre envolva as atualizações visuais em um `TThread.Synchronize`.

## 2. Tratamento de Exceções em Background
As threads nativas frequentemente "engolem" as exceções. O `TNeoThreads` permite um callback específico para tratar erros sem derrubar o App.

```pascal
TNeoThreads.AddTask('ProcessarAPI',
  procedure
  begin
    // Código que pode falhar
    raise Exception.Create('Falha na conexão com a internet');
  end,
  
  procedure
  begin
    // Finally normal
  end,
  
  // 3. Callback de Exceção
  procedure(E: Exception)
  begin
    TThread.Synchronize(nil,
      procedure
      begin
        Dialogs.Error.Title('Erro').Text(E.Message).Show;
      end);
  end
);
```

## 3. Grupos de Concorrência Limitada (Limites)
Um recurso poderoso do NeoUI é a capacidade de limitar quantas threads de um tipo específico podem rodar ao mesmo tempo. Ideal para não estrangular conexões de rede baixando muitas imagens de uma vez.

```pascal
// No início do App, registra um grupo chamado 'Downloads' limitando a 3 threads simultâneas
TNeoThreads.RegisterGroup('Downloads', 3);

// Para agendar a tarefa, passe o nome do grupo como primeiro parâmetro:
TNeoThreads.AddTask('Downloads', 'BaixarFoto_1', 
  procedure
  begin
     // Download da foto 1
  end);

TNeoThreads.AddTask('Downloads', 'BaixarFoto_2', ...);
TNeoThreads.AddTask('Downloads', 'BaixarFoto_3', ...);
TNeoThreads.AddTask('Downloads', 'BaixarFoto_4', ...); // Esta ficará na fila esperando uma das 3 acabar!
```

## 4. Cancelamento / Remoção
Para remover uma tarefa da fila (caso ela ainda não tenha começado a rodar):
```pascal
TNeoThreads.RemoveTask('BaixarFoto_4');
```
