unit NeoUI.TextToSpeech;

interface

uses
   System.SysUtils,
   System.Classes,
   NeoUI.Interfaces,
   NeoUI.TextToSpeech.Provider;

type
   TNeoTextToSpeech = class(TInterfacedObject, INeoTextToSpeech)
   private
      FProvider : INeoTextToSpeechProvider;
      FLanguage : string;
      FRate     : Single;
      FPitch    : Single;
      FOnStart  : TProc;
      FOnDone   : TProc;
      FOnError  : TProc<string>;
      procedure CheckProvider;
   protected
      procedure DoStart;
      procedure DoDone;
      procedure DoError(const aErrorMsg: string);
   public
      constructor Create;
      destructor Destroy; override;

      { INeoTextToSpeech }
      function Language(const aLocale: string): INeoTextToSpeech;
      function Rate(const aValue: Single): INeoTextToSpeech;
      function Pitch(const aValue: Single): INeoTextToSpeech;
      function OnStart(const aProc: TProc): INeoTextToSpeech;
      function OnDone(const aProc: TProc): INeoTextToSpeech;
      function OnError(const aProc: TProc<string>): INeoTextToSpeech;
      procedure Speak(const aText: string);
      procedure Stop;
      function IsSpeaking: Boolean;
   end;

implementation

uses
   {$IFDEF ANDROID}
   NeoUI.TextToSpeech.Android,
   {$ENDIF}
   {$IFDEF IOS}
   NeoUI.TextToSpeech.iOS,
   {$ENDIF}
   {$IFDEF MSWINDOWS}
   NeoUI.TextToSpeech.Windows,
   {$ENDIF}
   System.Threading;

constructor TNeoTextToSpeech.Create;
begin
inherited Create;
FLanguage := 'pt-BR';
FRate     := 1.0;
FPitch    := 1.0;
FProvider := nil;

{$IFDEF ANDROID}
FProvider := TNeoTextToSpeechAndroid.Create(
   procedure begin Self.DoStart; end,
   procedure begin Self.DoDone; end,
   procedure(A: string) begin Self.DoError(A); end);
{$ENDIF}
{$IFDEF IOS}
FProvider := TNeoTextToSpeechIOS.Create(
   procedure begin Self.DoStart; end,
   procedure begin Self.DoDone; end,
   procedure(A: string) begin Self.DoError(A); end);
{$ENDIF}
{$IFDEF MSWINDOWS}
FProvider := TNeoTextToSpeechWindows.Create(
   procedure begin Self.DoStart; end,
   procedure begin Self.DoDone; end,
   procedure(A: string) begin Self.DoError(A); end);
{$ENDIF}

if FProvider <> nil then
   begin
   FProvider.SetLanguage(FLanguage);
   FProvider.SetRate(FRate);
   FProvider.SetPitch(FPitch);
   end;
end;

destructor TNeoTextToSpeech.Destroy;
begin
if (FProvider <> nil) and FProvider.IsSpeaking then
   Stop;
FProvider := nil;
inherited Destroy;
end;

procedure TNeoTextToSpeech.CheckProvider;
begin
if FProvider = nil then
   raise Exception.Create('TextToSpeech provider not supported on this platform.');
end;

procedure TNeoTextToSpeech.DoStart;
begin
if not Assigned(FOnStart) then
   Exit;
TThread.Queue(nil,
   procedure
   begin
   if Assigned(FOnStart) then
      FOnStart();
   end);
end;

procedure TNeoTextToSpeech.DoDone;
begin
if not Assigned(FOnDone) then
   Exit;
TThread.Queue(nil,
   procedure
   begin
   if Assigned(FOnDone) then
      FOnDone();
   end);
end;

procedure TNeoTextToSpeech.DoError(const aErrorMsg: string);
begin
if not Assigned(FOnError) then
   Exit;
TThread.Queue(nil,
   procedure
   begin
   if Assigned(FOnError) then
      FOnError(aErrorMsg);
   end);
end;

function TNeoTextToSpeech.Language(const aLocale: string): INeoTextToSpeech;
begin
FLanguage := aLocale;
if FProvider <> nil then
   FProvider.SetLanguage(FLanguage);
Result := Self;
end;

function TNeoTextToSpeech.Rate(const aValue: Single): INeoTextToSpeech;
begin
FRate := aValue;
if FProvider <> nil then
   FProvider.SetRate(FRate);
Result := Self;
end;

function TNeoTextToSpeech.Pitch(const aValue: Single): INeoTextToSpeech;
begin
FPitch := aValue;
if FProvider <> nil then
   FProvider.SetPitch(FPitch);
Result := Self;
end;

function TNeoTextToSpeech.OnStart(const aProc: TProc): INeoTextToSpeech;
begin
FOnStart := aProc;
Result := Self;
end;

function TNeoTextToSpeech.OnDone(const aProc: TProc): INeoTextToSpeech;
begin
FOnDone := aProc;
Result := Self;
end;

function TNeoTextToSpeech.OnError(const aProc: TProc<string>): INeoTextToSpeech;
begin
FOnError := aProc;
Result := Self;
end;

procedure TNeoTextToSpeech.Speak(const aText: string);
begin
CheckProvider;
try
   FProvider.Speak(aText);
except
   on E: Exception do
      DoError(E.Message);
end;
end;

procedure TNeoTextToSpeech.Stop;
begin
if FProvider = nil then
   Exit;
try
   FProvider.Stop;
except
   on E: Exception do
      DoError(E.Message);
end;
end;

function TNeoTextToSpeech.IsSpeaking: Boolean;
begin
Result := (FProvider <> nil) and FProvider.IsSpeaking;
end;

end.
