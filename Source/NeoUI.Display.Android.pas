unit NeoUI.Display.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   FMX.Types,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.Os,
   Androidapi.Helpers,
   NeoUI.Display.Provider;

type
   TNeoAndroidDisplayProvider = class(TInterfacedObject, INeoDisplayProvider)
   private
      [Weak] FOwner : TObject;
      FTimer        : TTimer;
      FPowerMgr     : JPowerManager;
      procedure OnPoll(Sender: TObject);
   public
      constructor Create(aOwner: TObject);
      destructor  Destroy; override;
      procedure Start;
      procedure Stop;
      function  QueryIsScreenOn: Boolean;
   end;
{$ENDIF}

implementation

{$IFDEF ANDROID}
uses
   NeoUI.Display;

type
   THackDisplay = class(TNeoDisplay);

{ TNeoAndroidDisplayProvider }

constructor TNeoAndroidDisplayProvider.Create(aOwner: TObject);
var
   LService : JObject;
begin
inherited Create;
FOwner := aOwner;
LService := TAndroidHelper.Context.getSystemService(TJContext.JavaClass.POWER_SERVICE);
if LService <> nil then
   FPowerMgr := TJPowerManager.Wrap((LService as ILocalObject).GetObjectID);
FTimer := TTimer.Create(nil);
FTimer.Enabled := False;
FTimer.Interval := 1000;
FTimer.OnTimer := OnPoll;
end;

destructor TNeoAndroidDisplayProvider.Destroy;
begin
Stop;
FreeAndNil(FTimer);
inherited;
end;

procedure TNeoAndroidDisplayProvider.OnPoll(Sender: TObject);
begin
if FOwner <> nil then
   THackDisplay(FOwner).DoDisplayChanged;
end;

function TNeoAndroidDisplayProvider.QueryIsScreenOn: Boolean;
begin
Result := True;
if FPowerMgr = nil then
   Exit;
try
   Result := FPowerMgr.isInteractive;
except
   try
      Result := FPowerMgr.isScreenOn;
   except
      Result := True;
   end;
end;
end;

procedure TNeoAndroidDisplayProvider.Start;
begin
if FTimer <> nil then
   FTimer.Enabled := True;
end;

procedure TNeoAndroidDisplayProvider.Stop;
begin
if FTimer <> nil then
   FTimer.Enabled := False;
end;

{$ENDIF}

end.
