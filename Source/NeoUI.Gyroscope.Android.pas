unit NeoUI.Gyroscope.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Hardware,
   Androidapi.JNIBridge,
   Androidapi.Helpers,
   NeoUI.Interfaces,
   NeoUI.Gyroscope.Provider;

type
   [JavaSignature('android/hardware/SensorEventListener')]
   TNeoGyroscopeListener = class(TJavaLocal, JSensorEventListener)
   private
      [Weak] FOwner : TObject;
   public
      constructor Create(aOwner : TObject);
      { JSensorEventListener }
      procedure onAccuracyChanged(sensor : JSensor; accuracy : Integer); cdecl;
      procedure onSensorChanged(event : JSensorEvent); cdecl;
   end;

   TNeoAndroidGyroscopeProvider = class(TInterfacedObject, INeoGyroscopeProvider)
   private
      [Weak] FOwner  : TObject;
      FSensorManager : JSensorManager;
      FGyroSensor    : JSensor;
      FListener      : JSensorEventListener;
   public
      constructor Create(aOwner : TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}
uses
   NeoUI.Gyroscope,
   Androidapi.JNI.JavaTypes;

type
   THackGyroscope = class(TNeoGyroscope);

{ TNeoGyroscopeListener }

constructor TNeoGyroscopeListener.Create(aOwner : TObject);
begin
   inherited Create;
   FOwner := aOwner;
end;

procedure TNeoGyroscopeListener.onAccuracyChanged(sensor : JSensor; accuracy : Integer);
begin
end;

procedure TNeoGyroscopeListener.onSensorChanged(event : JSensorEvent);
var
   LData   : TNeoGyroscopeData;
   LValues : TJavaArray<Single>;
   LSensor : JSensor;
begin
If (event = nil) Or (FOwner = nil) Then Exit;
LSensor := event.sensor;
If (LSensor = nil) Or (LSensor.getType <> TJSensor.JavaClass.TYPE_GYROSCOPE) Then Exit;

LValues := event.values;
If LValues = nil Then Exit;
try
   If LValues.Length < 3 Then Exit;
   LData.X := LValues.Items[0];
   LData.Y := LValues.Items[1];
   LData.Z := LValues.Items[2];
finally
   LValues.Free;
   end;

LData.Timestamp := Now;
THackGyroscope(FOwner).DoChanged(LData);
end;

{ TNeoAndroidGyroscopeProvider }

constructor TNeoAndroidGyroscopeProvider.Create(aOwner : TObject);
var
   LService : JObject;
begin
   inherited Create;
   FOwner := aOwner;
   LService := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.SENSOR_SERVICE);
   FSensorManager := TJSensorManager.Wrap((LService as ILocalObject).GetObjectID);
   FGyroSensor := FSensorManager.getDefaultSensor(TJSensor.JavaClass.TYPE_GYROSCOPE);
   FListener := TNeoGyroscopeListener.Create(FOwner);
end;

destructor TNeoAndroidGyroscopeProvider.Destroy;
begin
   Stop;
   inherited;
end;

procedure TNeoAndroidGyroscopeProvider.Start;
begin
   if FGyroSensor <> nil then
      FSensorManager.registerListener(FListener, FGyroSensor, TJSensorManager.JavaClass.SENSOR_DELAY_UI);
end;

procedure TNeoAndroidGyroscopeProvider.Stop;
begin
   if Assigned(FSensorManager) and (FListener <> nil) then
      FSensorManager.unregisterListener(FListener);
end;

{$ENDIF}

end.
