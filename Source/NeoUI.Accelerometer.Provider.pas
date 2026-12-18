unit NeoUI.Accelerometer.Provider;

interface

uses
   NeoUI.Interfaces;

type
   INeoAccelerometerProvider = interface
      ['{F2C3D4E5-A6B7-C8D9-E0F1-0123456789AB}']
      procedure Start;
      procedure Stop;
      procedure SetRate(const aRate: TNeoSensorRate);
   end;

implementation

end.
