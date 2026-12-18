unit NeoUI.Hardware;

interface

uses
   NeoUI.Interfaces,
   NeoUI.Location,
   NeoUI.Magnetometer,
   NeoUI.Accelerometer,
   NeoUI.Gyroscope,
   NeoUI.ScreenRotation,
   NeoUI.CameraHeading,
   NeoUI.Internet,
   NeoUI.TrustedTime,
   NeoUI.Power,
   NeoUI.Display,
   NeoUI.Thermal,
   NeoUI.Bluetooth,
   NeoUI.KineticProvider,
   NeoUI.Location.Simulator,
   NeoUI.AudioRecorder,
   NeoUI.AudioPlayer,
   NeoUI.SpeechRecognizer,
   NeoUI.TextToSpeech,
   NeoUI.Haptics,
   NeoUI.SecureStorage;

type
   Hardware = class
   private
      class var FLocation          : TNeoLocation;
      class var FLocationSimulator : TNeoLocationSimulator;
      class var FMagnetometer      : INeoMagnetometer;
      class var FAccelerometer     : INeoAccelerometer;
      class var FGyroscope         : INeoGyroscope;
      class var FScreenRotation    : INeoScreenRotation;
      class var FCameraHeading     : INeoCameraHeading;
      class var FInternet          : INeoInternet;
      class var FTrustedTime       : INeoTrustedTime;
      class var FPower             : INeoPower;
      class var FDisplay           : INeoDisplay;
      class var FThermal           : INeoThermal;
      class var FBluetooth         : INeoBluetooth;
      class var FKinetic           : INeoKineticProvider;
      class var FHaptics           : TNeoHaptics;
      class var FSecureStorage     : TNeoSecureStorage;
   public
      class function Location          : TNeoLocation;
      class function LocationSimulator : TNeoLocationSimulator;
      class function Magnetometer      : INeoMagnetometer;
      class function Accelerometer     : INeoAccelerometer;
      class function Gyroscope         : INeoGyroscope;
      class function ScreenRotation    : INeoScreenRotation;
      class function CameraHeading     : INeoCameraHeading;
      class function Internet          : INeoInternet;
      class function TrustedTime       : INeoTrustedTime;
      class function Power             : INeoPower;
      class function Display           : INeoDisplay;
      class function Thermal           : INeoThermal;
      class function Bluetooth         : INeoBluetooth;
      class function Kinetic           : INeoKineticProvider;
      
      class function AudioRecorder     : INeoAudioRecorder;
      class function MediaPlayer       : INeoMediaPlayer;
      class function SpeechRecognizer  : INeoSpeechRecognizer;
      class function TextToSpeech      : INeoTextToSpeech;
      class function Haptics           : TNeoHaptics;
      class function SecureStorage     : TNeoSecureStorage;
   end;

implementation

{ Hardware }

class function Hardware.Location          : TNeoLocation;          begin if FLocation          = nil then FLocation          := TNeoLocation       .Create; Result := FLocation;      end;
class function Hardware.Magnetometer      : INeoMagnetometer;      begin if FMagnetometer      = nil then FMagnetometer      := TNeoMagnetometer   .Create; Result := FMagnetometer;  end;
class function Hardware.Accelerometer     : INeoAccelerometer;     begin if FAccelerometer     = nil then FAccelerometer     := TNeoAccelerometer  .Create; Result := FAccelerometer; end;
class function Hardware.Gyroscope         : INeoGyroscope;         begin if FGyroscope         = nil then FGyroscope         := TNeoGyroscope      .Create; Result := FGyroscope;     end;
class function Hardware.ScreenRotation    : INeoScreenRotation;
begin
if FScreenRotation = nil then
   FScreenRotation := TNeoScreenRotation.Create(Accelerometer);
Result := FScreenRotation;
end;
class function Hardware.CameraHeading     : INeoCameraHeading;
begin
if FCameraHeading = nil then
   FCameraHeading := TNeoCameraHeading.Create(Magnetometer, ScreenRotation);
Result := FCameraHeading;
end;
class function Hardware.Internet          : INeoInternet;
begin
if FInternet = nil then
   FInternet := TNeoInternet.Create;
Result := FInternet;
end;
class function Hardware.TrustedTime       : INeoTrustedTime;
begin
if FTrustedTime = nil then
   FTrustedTime := TNeoTrustedTime.Create;
Result := FTrustedTime;
end;
class function Hardware.Power             : INeoPower;
begin
if FPower = nil then
   FPower := TNeoPower.Create;
Result := FPower;
end;
class function Hardware.Display           : INeoDisplay;
begin
if FDisplay = nil then
   FDisplay := TNeoDisplay.Create;
Result := FDisplay;
end;
class function Hardware.Thermal           : INeoThermal;
begin
if FThermal = nil then
   FThermal := TNeoThermal.Create;
Result := FThermal;
end;
class function Hardware.Bluetooth         : INeoBluetooth;
begin
if FBluetooth = nil then
   FBluetooth := TNeoBluetooth.Create;
Result := FBluetooth;
end;
class function Hardware.Kinetic           : INeoKineticProvider;   begin if FKinetic           = nil then FKinetic           := TNeoKineticProvider.Create; Result := FKinetic;       end;
class function Hardware.LocationSimulator : TNeoLocationSimulator; begin if FLocationSimulator = nil then FLocationSimulator := TNeoLocationSimulator.Create; Result := FLocationSimulator; end;

class function Hardware.AudioRecorder     : INeoAudioRecorder;      begin Result := TNeoAudioRecorder.Create; end;
class function Hardware.MediaPlayer       : INeoMediaPlayer;        begin Result := TNeoMediaPlayerFacade.Create; end;
class function Hardware.SpeechRecognizer  : INeoSpeechRecognizer;   begin Result := TNeoSpeechRecognizer.Create; end;
class function Hardware.TextToSpeech      : INeoTextToSpeech;       begin Result := TNeoTextToSpeech.Create; end;
class function Hardware.Haptics           : TNeoHaptics;            begin if FHaptics = nil then FHaptics := TNeoHaptics.Create; Result := FHaptics; end;
class function Hardware.SecureStorage     : TNeoSecureStorage;      begin if FSecureStorage = nil then FSecureStorage := TNeoSecureStorage.Create; Result := FSecureStorage; end;

initialization

finalization
// O Delphi via ARC cuidará da liberação das interfaces globais automaticamente (Gyroscope, Accelerometer, Magnetometer, Kinetic).
if Hardware.FLocation          <> nil then Hardware.FLocation         .Free;
if Hardware.FLocationSimulator <> nil then Hardware.FLocationSimulator.Free;
if Hardware.FHaptics           <> nil then Hardware.FHaptics          .Free;
if Hardware.FSecureStorage     <> nil then Hardware.FSecureStorage    .Free;
// FKinetic  interface, libera sozinho ou via atribuição nil

end.
