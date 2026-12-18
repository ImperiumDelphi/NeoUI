unit NeoUI.SpeechRecognizer.Provider;

interface

uses
   System.SysUtils;

type
   INeoSpeechRecognizerProvider = interface
      ['{C4E8A1B2-7D3F-4A9E-B6C1-5F2D8E0A4B7C}']
      procedure SetLanguage(const aLocale: string);
      procedure SetContinuous(const aValue: Boolean);
      procedure Start;
      procedure Stop;
      procedure Cancel;
      procedure Pause;
      procedure Resume;
      function IsListening: Boolean;
   end;

implementation

end.
