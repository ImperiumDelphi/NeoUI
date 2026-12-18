Unit NeoUI.Biometrics.iOS;

Interface

{$IFDEF IOS}
Uses
   System.SysUtils, System.Classes, Macapi.ObjectiveC, Macapi.CoreFoundation,
   iOSapi.Foundation, iOSapi.CocoaTypes, Macapi.Helpers, FMX.Helpers.iOS,
   NeoUI.Biometrics;

Const
   LAPolicyDeviceOwnerAuthenticationWithBiometrics = 1;
   LAPolicyDeviceOwnerAuthentication = 2; // Inclui fallback de senha

Type
   LAContextClass = interface(NSObjectClass)
      ['{3C6F7DC6-B4AA-4B9F-8CA1-123456789012}']
   end;
   
   LAContext = interface(NSObject)
      ['{9C5E47AE-F67A-4D3B-BA8F-8A9FCA89B5C1}']
      function canEvaluatePolicy(policy: NSInteger; error: PPointer): Boolean; cdecl;
      procedure evaluatePolicy(policy: NSInteger; localizedReason: NSString; reply: Pointer); cdecl;
   end;
   TLAContext = class(TOCGenericImport<LAContextClass, LAContext>) end;

   TNeoNativeBiometricsIOS = class(TNeoNativeBiometricsBase)
   public
      procedure Execute; override;
   end;

{$ENDIF}

Implementation

{$IFDEF IOS}

{ TNeoNativeBiometricsIOS }

procedure TNeoNativeBiometricsIOS.Execute;
var
   Context: LAContext;
   Reason: NSString;
   Error: Pointer;
   ReplyBlock: Pointer;
begin
Context := TLAContext.Wrap(TLAContext.Alloc.init);
Error := nil;

if Context.canEvaluatePolicy(LAPolicyDeviceOwnerAuthenticationWithBiometrics, @Error) then
   begin
   Reason := StrToNSStr(FReason);
   
   // No iOS, usamos impBlock para passar um método anônimo pro Objective-C
   ReplyBlock := impBlock(
      procedure(success: Boolean; error: Pointer)
      begin
         TThread.Queue(nil,
            procedure
            begin
               if success then
                  DoSuccess
               else
                  DoError('Biometria (FaceID/TouchID) não reconhecida ou cancelada.');
            end);
      end
   );
   
   Context.evaluatePolicy(LAPolicyDeviceOwnerAuthenticationWithBiometrics, Reason, ReplyBlock);
   end
else
   begin
   DoError('Biometria não disponível ou não configurada neste iPhone/iPad.');
   end;
end;

{$ENDIF}

End.
