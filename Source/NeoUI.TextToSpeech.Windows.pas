unit NeoUI.TextToSpeech.Windows;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.TextToSpeech.Provider;

type
   TNeoTextToSpeechWindows = class(TInterfacedObject, INeoTextToSpeechProvider)
   private
      FLanguage  : string;
      FRate      : Single;
      FPitch     : Single;
      FSpeaking  : Boolean;
      FOnStart   : TProc;
      FOnDone    : TProc;
      FOnError   : TProc<string>;
   public
      constructor Create(const aOnStart, aOnDone: TProc; const aOnError: TProc<string>);
      destructor Destroy; override;

      procedure SetLanguage(const aLocale: string);
      procedure SetRate(const aValue: Single);
      procedure SetPitch(const aValue: Single);
      procedure Speak(const aText: string);
      procedure Stop;
      function IsSpeaking: Boolean;
   end;

implementation

{ TNeoTextToSpeechWindows }

constructor TNeoTextToSpeechWindows.Create(const aOnStart, aOnDone: TProc; const aOnError: TProc<string>);
begin
inherited Create;
FOnStart  := aOnStart;
FOnDone   := aOnDone;
FOnError  := aOnError;
FLanguage := 'pt-BR';
FRate     := 1.0;
FPitch    := 1.0;
FSpeaking := False;
end;

destructor TNeoTextToSpeechWindows.Destroy;
begin
Stop;
inherited;
end;

procedure TNeoTextToSpeechWindows.SetLanguage(const aLocale: string);
begin
FLanguage := aLocale;
end;

procedure TNeoTextToSpeechWindows.SetRate(const aValue: Single);
begin
FRate := aValue;
end;

procedure TNeoTextToSpeechWindows.SetPitch(const aValue: Single);
begin
FPitch := aValue;
end;

procedure TNeoTextToSpeechWindows.Speak(const aText: string);
begin
{ Desktop stub: fire OnStart then OnDone so app flows compile/test. }
if aText = '' then
   begin
   if Assigned(FOnError) then
      FOnError('TextToSpeech: empty text');
   Exit;
   end;

FSpeaking := True;
if Assigned(FOnStart) then
   FOnStart();

TThread.Queue(nil,
   procedure
   begin
   FSpeaking := False;
   if Assigned(FOnDone) then
      FOnDone();
   end);
end;

procedure TNeoTextToSpeechWindows.Stop;
begin
FSpeaking := False;
end;

function TNeoTextToSpeechWindows.IsSpeaking: Boolean;
begin
Result := FSpeaking;
end;

end.
