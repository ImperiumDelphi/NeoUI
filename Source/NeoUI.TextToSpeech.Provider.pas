unit NeoUI.TextToSpeech.Provider;

interface

uses
   System.SysUtils;

type
   INeoTextToSpeechProvider = interface
      ['{E2F9B4C1-8A7D-4E6F-9B3C-1D5A0E8F2C7A}']
      procedure SetLanguage(const aLocale: string);
      procedure SetRate(const aValue: Single);
      procedure SetPitch(const aValue: Single);
      procedure Speak(const aText: string);
      procedure Stop;
      function IsSpeaking: Boolean;
   end;

implementation

end.
