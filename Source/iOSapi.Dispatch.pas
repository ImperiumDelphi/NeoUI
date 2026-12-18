unit iOSapi.Dispatch;

interface

type
  dispatch_object_t   = NativeInt;
  dispatch_queue_t    = dispatch_object_t;
  dispatch_block_t    = Pointer;
  dispatch_function_t = procedure(context: Pointer); cdecl;

const
  libSystem   = '/usr/lib/libSystem.B.dylib';

  {$IFDEF UNDERSCOREIMPORTNAME}
  _PU = '_';
  {$ELSE}
  _PU = '';
  {$ENDIF}
  {$EXTERNALSYM _PU}


function dispatch_get_main_queue: dispatch_queue_t; cdecl;                                               external libSystem   name {_PU +} 'dispatch_get_main_queue';
procedure dispatch_async(queue: dispatch_queue_t; block: dispatch_block_t); cdecl;                       external libSystem   name _PU + 'dispatch_async';
procedure dispatch_async_f(queue: dispatch_queue_t; context: Pointer; work: dispatch_function_t); cdecl; external libSystem   name _PU + 'dispatch_async_f';

implementation

end.
