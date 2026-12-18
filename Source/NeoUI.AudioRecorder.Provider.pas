unit NeoUI.AudioRecorder.Provider;

interface

type
   INeoAudioRecorderProvider = interface
      ['{B01D5C92-CE24-429E-A2E4-BE540306F74D}']
      procedure SetOutputFile(const aFileName: string);
      procedure Start;
      procedure Stop;
      procedure Pause;
      procedure Resume;
   end;

implementation

end.
