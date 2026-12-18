unit NeoUI.AudioRecorder.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.Permissions,
   Androidapi.JNIBridge,
   Androidapi.JNI.Media,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.Os,
   Androidapi.Helpers,
   NeoUI.AudioRecorder.Provider;

type
   TNeoAndroidAudioRecorderProvider = class(TInterfacedObject, INeoAudioRecorderProvider)
   private
      FFileName        : string;
      FRecorder        : JMediaRecorder;
      FPermissionAudio : string;
      FIsRecording     : Boolean;
      procedure InternalStart;
   public
      constructor Create(aOwner : TObject);
      destructor  Destroy; override;
      { INeoAudioRecorderProvider }
      procedure SetOutputFile(const aFileName : string);
      procedure Start;
      procedure Stop;
      procedure Pause;
      procedure Resume;
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}

constructor TNeoAndroidAudioRecorderProvider.Create(aOwner : TObject);
begin
inherited Create;
FPermissionAudio := 'android.permission.RECORD_AUDIO';
FIsRecording     := False;
end;

destructor TNeoAndroidAudioRecorderProvider.Destroy;
begin
if FIsRecording then
   Stop;
inherited Destroy;
end;

procedure TNeoAndroidAudioRecorderProvider.SetOutputFile(const aFileName : string);
begin
FFileName := aFileName;
end;

procedure TNeoAndroidAudioRecorderProvider.Start;
begin
PermissionsService.RequestPermissions([FPermissionAudio],
   procedure(const APermissions : TClassicStringDynArray; const AGrantResults : TClassicPermissionStatusDynArray)
   begin
   if (Length(AGrantResults) > 0) and (AGrantResults[0] = TPermissionStatus.Granted) then
      begin
      InternalStart;
      end
   else
      begin
      raise Exception.Create('Audio record permission not granted');
      end;
   end);
end;

procedure TNeoAndroidAudioRecorderProvider.InternalStart;
begin
if FRecorder = nil then
   FRecorder := TJMediaRecorder.JavaClass.init;

FRecorder.setAudioSource(TJMediaRecorder_AudioSource.JavaClass.MIC);
FRecorder.setOutputFormat(TJMediaRecorder_OutputFormat.JavaClass.MPEG_4);
FRecorder.setAudioEncoder(TJMediaRecorder_AudioEncoder.JavaClass.AAC);
FRecorder.setOutputFile(StringToJString(FFileName));
FRecorder.prepare;
FRecorder.start;
FIsRecording := True;
end;

procedure TNeoAndroidAudioRecorderProvider.Stop;
begin
if FRecorder <> nil then
   begin
   try
      if FIsRecording then
         begin
         FRecorder.stop;
         FIsRecording := False;
         end;
   finally
      FRecorder.release;
      FRecorder := nil;
      end;
   end;
end;

procedure TNeoAndroidAudioRecorderProvider.Pause;
begin
if FRecorder <> nil then
   begin
   if TJBuild_VERSION.JavaClass.SDK_INT >= 24 then
      FRecorder.pause
   else
      raise Exception.Create('Pause is only supported on Android 7.0 (API 24) or higher');
   end;
end;

procedure TNeoAndroidAudioRecorderProvider.Resume;
begin
if FRecorder <> nil then
   begin
   if TJBuild_VERSION.JavaClass.SDK_INT >= 24 then
      FRecorder.resume
   else
      raise Exception.Create('Resume is only supported on Android 7.0 (API 24) or higher');
   end;
end;

{$ENDIF}

end.
