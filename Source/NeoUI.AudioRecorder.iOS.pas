unit NeoUI.AudioRecorder.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   iOSapi.Foundation,
   iOSapi.AVFoundation,
   iOSapi.Helpers,
   Macapi.ObjectiveC,
   NeoUI.AudioRecorder.Provider;

type
   TNeoiOSAudioRecorderProvider = class(TInterfacedObject, INeoAudioRecorderProvider)
   private
      FFileName : string;
      FRecorder : AVAudioRecorder;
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

{$IFDEF IOS}

constructor TNeoiOSAudioRecorderProvider.Create(aOwner : TObject);
begin
inherited Create;
end;

destructor TNeoiOSAudioRecorderProvider.Destroy;
begin
Stop;
inherited Destroy;
end;

procedure TNeoiOSAudioRecorderProvider.SetOutputFile(const aFileName : string);
begin
FFileName := aFileName;
end;

procedure TNeoiOSAudioRecorderProvider.Start;
var
   LSession  : AVAudioSession;
   LError    : NSError;
   LSettings : NSMutableDictionary;
   LURL      : NSURL;
   LFormat   : NSString;
   LRate     : NSString;
   LChan     : NSString;
begin
LSession := TAVAudioSession.OCClass.sharedInstance;
if not LSession.setCategory(AVAudioSessionCategoryRecord, LError) then
   raise Exception.Create('Failed to set iOS audio session category: ' + UTF8ToString(LError.localizedDescription.UTF8String));

if not LSession.setActive(True, LError) then
   raise Exception.Create('Failed to activate iOS audio session: ' + UTF8ToString(LError.localizedDescription.UTF8String));

LSettings := TNSMutableDictionary.Create;
{ Configurações básicas para gravação em formato AAC }
LFormat   := CocoaWithString('AVFormatIDKey');
LRate     := CocoaWithString('AVSampleRateKey');
LChan     := CocoaWithString('AVNumberOfChannelsKey');

LSettings.setValue(TNSNumber.OCClass.numberWithInt(kAudioFormatMPEG4AAC), (LFormat As ILocalObject).GetObjectID);
LSettings.setValue(TNSNumber.OCClass.numberWithFloat(44100.0), (LRate As ILocalObject).GetObjectID);
LSettings.setValue(TNSNumber.OCClass.numberWithInt(1), (LChan As ILocalObject).GetObjectID);

LURL := TNSURL.OCClass.fileURLWithPath(StringToID(FFileName));

FRecorder := TAVAudioRecorder.Alloc;
FRecorder := FRecorder.initWithURL(LURL, LSettings, LError);
if FRecorder = nil then
   raise Exception.Create('Failed to initialize iOS AVAudioRecorder: ' + UTF8ToString(LError.localizedDescription.UTF8String));

if not FRecorder.prepareToRecord then
   raise Exception.Create('Failed to prepare iOS AVAudioRecorder');

if not FRecorder.record_ then
   raise Exception.Create('Failed to start iOS recording');
end;

procedure TNeoiOSAudioRecorderProvider.Stop;
begin
if FRecorder <> nil then
   begin
   FRecorder.stop;
   FRecorder.release;
   FRecorder := nil;
   end;
end;

procedure TNeoiOSAudioRecorderProvider.Pause;
begin
if FRecorder <> nil then
   FRecorder.pause;
end;

procedure TNeoiOSAudioRecorderProvider.Resume;
begin
if FRecorder <> nil then
   FRecorder.record_;
end;

{$ENDIF}

end.
