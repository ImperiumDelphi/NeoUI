unit NeoUI.AudioRecorder.Windows;

interface

uses
   System.SysUtils,
   Winapi.MMSystem,
   NeoUI.AudioRecorder.Provider;

type
   TNeoWindowsAudioRecorderProvider = class(TInterfacedObject, INeoAudioRecorderProvider)
   private
      FFileName : string;
      procedure SendMCI(const aCommand : string);
   public
      constructor Create(aOwner : TObject);
      { INeoAudioRecorderProvider }
      procedure SetOutputFile(const aFileName : string);
      procedure Start;
      procedure Stop;
      procedure Pause;
      procedure Resume;
   end;

implementation

constructor TNeoWindowsAudioRecorderProvider.Create(aOwner : TObject);
begin
inherited Create;
end;

procedure TNeoWindowsAudioRecorderProvider.SetOutputFile(const aFileName : string);
begin
FFileName := aFileName;
end;

procedure TNeoWindowsAudioRecorderProvider.SendMCI(const aCommand : string);
var
   LErrorCode : MMRESULT;
   LErrorBuf  : array[0..255] of Char;
begin
LErrorCode := mciSendString(PChar(aCommand), nil, 0, 0);
if LErrorCode <> 0 then
   begin
   mciGetErrorString(LErrorCode, LErrorBuf, Length(LErrorBuf));
   raise Exception.Create('MCI Error: ' + StrPas(LErrorBuf));
   end;
end;

procedure TNeoWindowsAudioRecorderProvider.Start;
begin
{ Garante que está fechado antes }
mciSendString('close gravador', nil, 0, 0);
SendMCI('open new type waveaudio alias gravador');
SendMCI('record gravador');
end;

procedure TNeoWindowsAudioRecorderProvider.Stop;
begin
try
   if FFileName <> '' then
      SendMCI('save gravador "' + FFileName + '"');
finally
   mciSendString('close gravador', nil, 0, 0);
   end;
end;

procedure TNeoWindowsAudioRecorderProvider.Pause;
begin
SendMCI('pause gravador');
end;

procedure TNeoWindowsAudioRecorderProvider.Resume;
begin
SendMCI('resume gravador');
end;

end.
