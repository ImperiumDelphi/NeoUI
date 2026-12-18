Unit NeoUI.Logs;

Interface

Uses
   System.Classes,
   System.SysUtils,
   System.DateUtils,
   System.IOUtils,
   System.Net.HttpClient,
   FMX.Types;

Type
   TNeoLogTarget = (ltFile, ltLogD, ltHttp);

   INeoLog = Interface
      ['{620F9EB1-3B3D-417F-99F9-76CA369F6E86}']
      Function &File(Const aFilePath: String) : INeoLog;
      Function LogD : INeoLog;
      Function Http(Const aIP, aPort: String) : INeoLog;
      Procedure Log(Const aValue: String);
   End;

   TNeoLog = Class(TInterfacedObject, INeoLog)
   Private
      FTarget   : TNeoLogTarget;
      FFilePath : String;
      FHttpIP   : String;
      FHttpPort : String;
      Procedure WriteToFile(Const aText: String);
      Procedure WriteToLogD(Const aText: String);
      Procedure WriteToHttp(Const aText: String);
   Public
      Constructor Create;
      Function &File(Const aFilePath: String) : INeoLog;
      Function LogD : INeoLog;
      Function Http(Const aIP, aPort: String) : INeoLog;
      Procedure Log(Const aValue: String);
   End;

Function ISLog: INeoLog;

Implementation

Var
   GLogInstance: INeoLog;

Function ISLog: INeoLog;
Begin
   Result := GLogInstance;
End;

{ TNeoLog }

Constructor TNeoLog.Create;
Begin
   Inherited Create;
   FTarget := ltLogD; // Default
End;

Function TNeoLog.&File(Const aFilePath: String): INeoLog;
Begin
   FTarget := ltFile;
   FFilePath := aFilePath;
   Result := Self;
End;

Function TNeoLog.Http(Const aIP, aPort: String): INeoLog;
Begin
   FTarget := ltHttp;
   FHttpIP := aIP;
   FHttpPort := aPort;
   Result := Self;
End;

Function TNeoLog.LogD: INeoLog;
Begin
   FTarget := ltLogD;
   Result := Self;
End;

Procedure TNeoLog.Log(Const aValue: String);
//Var
//   LFormattedMsg: String;
Begin
FMX.Types.Log.d(aValue);
//
//
//   LFormattedMsg := FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', Now) + ' - ' + aValue;
//
//   Case FTarget Of
//      ltFile: WriteToFile(LFormattedMsg);
//      ltLogD: WriteToLogD(LFormattedMsg);
//      ltHttp: WriteToHttp(LFormattedMsg);
//   End;
End;

Procedure TNeoLog.WriteToFile(Const aText: String);
Var
   LFile: TextFile;
   LDir: String;
Begin
   If FFilePath = '' Then Exit;

   LDir := ExtractFilePath(FFilePath);
   If (LDir <> '') And (Not DirectoryExists(LDir)) Then
      ForceDirectories(LDir);

   AssignFile(LFile, FFilePath);
   Try
      If System.SysUtils.FileExists(FFilePath) Then
         Append(LFile)
      Else
         Rewrite(LFile);
      WriteLn(LFile, aText);
   Finally
      CloseFile(LFile);
   End;
End;

Procedure TNeoLog.WriteToLogD(Const aText: String);
Begin
   FMX.Types.Log.d(aText);
End;

Procedure TNeoLog.WriteToHttp(Const aText: String);
Var
   LClient: THTTPClient;
   LUrl: String;
   LContent: TStringStream;
Begin
   If (FHttpIP = '') Or (FHttpPort = '') Then Exit;

   LClient := THTTPClient.Create;
   LContent := TStringStream.Create(aText, TEncoding.UTF8);
   Try
      LUrl := 'http://' + FHttpIP + ':' + FHttpPort;
      Try
         // Fire and forget POST request. 
         // O timeout pode ser ajustado se necessrio para no travar muito em caso de servidor offline.
         LClient.ConnectionTimeout := 1000;
         LClient.ResponseTimeout := 1000;
         LClient.Post(LUrl, LContent);
      Except
         // Silencia falhas de envio de log para no quebrar a aplicao principal
      End;
   Finally
      LContent.Free;
      LClient.Free;
   End;
End;

Initialization
   GLogInstance := TNeoLog.Create;

Finalization
try
  if GLogInstance <> Nil then
     GLogInstance.&File('c:\temp\NeoUIFMX_uninstall.log').Log('>> ENTER: NeoUI.Logs.finalization');
except
end;
   GLogInstance := Nil;

End.
