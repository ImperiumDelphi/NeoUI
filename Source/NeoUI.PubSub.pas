Unit NeoUI.PubSub;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Rtti,
   System.Generics.Collections,
   System.SyncObjs,
   NeoUI.Interfaces;

Type
   TNeoMessage = Class(TInterfacedObject, INeoMessage)
   Private
      FCommand : String;
      FPayload : TValue;
      Function  GetCommand : String;
      Function  GetPayload : TValue;
   Public
      Constructor Create(aCommand : String;
                         aPayload : TValue);
      Property  Command    : String Read GetCommand;
      Property  Payload    : TValue Read GetPayload;
   End;

   TNeoMessageHandler = Reference To Procedure(aMessage : INeoMessage);

   TNeoMessageBus = Class
   Private
      FLock        : TCriticalSection;
      FSubscribers : TDictionary<String, TDictionary<TObject, TNeoMessageHandler>>;
   Public
      Constructor Create;
      Destructor  Destroy; Override;
      Procedure Subscribe   (const aCommand : String;
                             aSubscriber    : TObject;
                             aHandler       : TNeoMessageHandler);
      Procedure Unsubscribe (const aCommand : String;
                             aSubscriber    : TObject); Overload;
      Procedure Unsubscribe (aSubscriber    : TObject); Overload;
      Procedure Publish     (const aCommand : String;
                             const aPayload : TValue);
      Class Function Current: TNeoMessageBus;
   End;

Implementation

Var
   GMessageBus : TNeoMessageBus;

{ TNeoMessage }

Constructor TNeoMessage.Create(aCommand : String;
                              aPayload : TValue);
Begin
FCommand := aCommand;
FPayload := aPayload;
End;

Function TNeoMessage.GetCommand : String;
Begin
Result := FCommand;
End;

Function TNeoMessage.GetPayload : TValue;
Begin
Result := FPayload;
End;

{ TNeoMessageBus }

Constructor TNeoMessageBus.Create;
Begin
Inherited Create;
FLock := TCriticalSection.Create;
FSubscribers := TDictionary<String, TDictionary<TObject, TNeoMessageHandler>>.Create;
End;

Destructor TNeoMessageBus.Destroy;
Var
   LDict : TDictionary<TObject, TNeoMessageHandler>;
Begin
For LDict In FSubscribers.Values Do
   Begin
   LDict.Free;
   End;
FSubscribers.Free;
FLock.Free;
Inherited Destroy;
End;

Class Function TNeoMessageBus.Current : TNeoMessageBus;
Begin
If Not Assigned(GMessageBus) Then
   Begin
   GMessageBus := TNeoMessageBus.Create;
   End;
Result := GMessageBus;
End;

Procedure TNeoMessageBus.Subscribe(const aCommand : String;
                                  aSubscriber    : TObject;
                                  aHandler       : TNeoMessageHandler);
Var
   LDict : TDictionary<TObject, TNeoMessageHandler>;
Begin
FLock.Enter;
Try
   If Not FSubscribers.TryGetValue(aCommand, LDict) Then
      Begin
      LDict := TDictionary<TObject, TNeoMessageHandler>.Create;
      FSubscribers.Add(aCommand, LDict);
      End;
   LDict.AddOrSetValue(aSubscriber, aHandler);
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoMessageBus.Unsubscribe(const aCommand : String;
                                    aSubscriber    : TObject);
Var
   LDict : TDictionary<TObject, TNeoMessageHandler>;
Begin
FLock.Enter;
Try
   If FSubscribers.TryGetValue(aCommand, LDict) Then
      Begin
      LDict.Remove(aSubscriber);
      End;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoMessageBus.Unsubscribe(aSubscriber : TObject);
Var
   LDict : TDictionary<TObject, TNeoMessageHandler>;
Begin
FLock.Enter;
Try
   For LDict In FSubscribers.Values Do
      Begin
      LDict.Remove(aSubscriber);
      End;
Finally
   FLock.Leave;
   End;
End;

Procedure TNeoMessageBus.Publish(const aCommand : String;
                                const aPayload : TValue);
Var
   LDict           : TDictionary<TObject, TNeoMessageHandler>;
   LMessage        : INeoMessage;
   LHandlersToCall : TArray<TNeoMessageHandler>;
   LHandler        : TNeoMessageHandler;
Begin
LMessage := TNeoMessage.Create(aCommand, aPayload);

FLock.Enter;
Try
   SetLength(LHandlersToCall, 0);

   If FSubscribers.TryGetValue(aCommand, LDict) Then
      LHandlersToCall := LHandlersToCall + LDict.Values.ToArray;

   If aCommand <> '*' Then
      Begin
      If FSubscribers.TryGetValue('*', LDict) Then
         LHandlersToCall := LHandlersToCall + LDict.Values.ToArray;
      End;
Finally
   FLock.Leave;
   End;

For LHandler In LHandlersToCall Do
   Begin
   If Assigned(LHandler) Then
      LHandler(LMessage);
   End;
End;

Initialization

Finalization
If Assigned(GMessageBus) Then GMessageBus.Free;

End.
