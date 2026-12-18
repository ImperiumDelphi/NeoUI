# Logging (`ISLog` / `INeoLog`)

O NeoUI tem um logger fluente acessado pela função global **`ISLog`** (`uses NeoUI.Logs`). Ele escolhe o destino e então grava.

> Fonte de verdade: `NeoUI.Logs.pas`.

## API
```pascal
INeoLog = interface
   Function  &File(Const aFilePath: String) : INeoLog;   // destino: arquivo
   Function  LogD                            : INeoLog;   // destino: console/LogD (logcat/OutputDebugString)
   Function  Http (Const aIP, aPort: String) : INeoLog;   // destino: servidor HTTP
   Procedure Log  (Const aValue: String);                 // grava no destino escolhido
end;

Function ISLog: INeoLog;
```

## Uso
```pascal
uses NeoUI.Logs;

// Console de debug
ISLog.LogD.Log('Frame ' + Self.ClassName + ' iniciado');

// Arquivo
ISLog.&File('C:\temp\neoroute.log').Log('Rota recalculada');

// Servidor HTTP (telemetria remota)
ISLog.Http('192.168.0.10', '9000').Log('GPS fix perdido');
```

Notas:
- `&File` usa `&` porque `File` é palavra reservada; chame como `ISLog.&File(...)`.
- Selecione o destino (`LogD` / `&File` / `Http`) imediatamente antes de `Log(...)`.
- Use para diagnóstico em desenvolvimento e para enviar eventos a um coletor em produção. Para feedback ao usuário, use `Dialogs` (ver `04_dialogs_and_feedback.md`), não o log.
