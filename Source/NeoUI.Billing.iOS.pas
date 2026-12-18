Unit NeoUI.Billing.iOS;

{ StoreKit (SKPaymentQueue / SKProductsRequest). StoreKit 2 é Swift-first;
  esta unidade usa a API Objective-C estável exposta pelo RTL Delphi. }

Interface

{$IFDEF IOS}
Uses
   System.SysUtils,
   System.Classes,
   System.Generics.Collections,
   System.NetEncoding,
   Macapi.ObjectiveC,
   Macapi.ObjCRuntime,
   Macapi.Helpers,
   iOSapi.Foundation,
   iOSapi.StoreKit,
   NeoUI.Billing;

Type
   TNeoNativeBillingIOS = Class;

   TNeoProductsRequestDelegate = Class(TOCLocal, SKProductsRequestDelegate, SKRequestDelegate)
   Private
      [Weak] FOwner: TNeoNativeBillingIOS;
   Public
      Constructor Create(aOwner: TNeoNativeBillingIOS);
      Procedure productsRequest(request: SKProductsRequest; didReceiveResponse: SKProductsResponse); CDecl;
      Procedure request(request: SKRequest; didFailWithError: NSError); CDecl;
      Procedure requestDidFinish(request: SKRequest); CDecl;
   End;

   TNeoPaymentObserver = Class(TOCLocal, SKPaymentTransactionObserver)
   Private
      [Weak] FOwner: TNeoNativeBillingIOS;
   Public
      Constructor Create(aOwner: TNeoNativeBillingIOS);
      Function paymentQueue(queue: SKPaymentQueue; shouldAddStorePayment: SKPayment; forProduct: SKProduct): Boolean; Overload; CDecl;
      Procedure paymentQueue(queue: SKPaymentQueue; restoreCompletedTransactionsFailedWithError: NSError); Overload; CDecl;
      Procedure paymentQueue(queue: SKPaymentQueue; updatedTransactions: NSArray); Overload; CDecl;
      Procedure paymentQueueDidChangeStorefront(queue: SKPaymentQueue); CDecl;
      Procedure paymentQueueDidRevokeEntitlementsForProductIdentifiers(queue: SKPaymentQueue; didRevokeEntitlementsForProductIdentifiers: NSArray); CDecl;
      Procedure paymentQueueRemovedTransactions(queue: SKPaymentQueue; removedTransactions: NSArray); CDecl;
      Procedure paymentQueueRestoreCompletedTransactionsFinished(queue: SKPaymentQueue); CDecl;
      Procedure paymentQueueUpdatedDownloads(queue: SKPaymentQueue; updatedDownloads: NSArray); CDecl;
   End;

   TNeoNativeBillingIOS = Class(TNeoNativeBillingBase)
   Private
      FProductsDelegate : TNeoProductsRequestDelegate;
      FPaymentObserver  : TNeoPaymentObserver;
      FProductsRequest  : SKProductsRequest;
      FNativeProducts   : TDictionary<String, SKProduct>;
      FPendingTx        : TDictionary<String, SKPaymentTransaction>;
      FKnownTxIds       : TDictionary<String, Boolean>;
      FObserverAdded    : Boolean;
      FRestoreMode      : Boolean;
      FRestoredItems    : TList<TNeoStorePurchase>;

      Procedure EnsureObserver;
      Function  MapProduct(aProduct: SKProduct): TNeoStoreProduct;
      Function  MapTransaction(aTx: SKPaymentTransaction; aIsRestore: Boolean): TNeoStorePurchase;
      Function  AppReceiptBase64: String;
      Procedure FinishNativeTransaction(Const aTransactionId: String);
   Protected
      Procedure HandleProducts(aResponse: SKProductsResponse);
      Procedure HandleProductsError(aError: NSError);
      Procedure HandleUpdatedTransactions(aTransactions: NSArray);
      Procedure HandleRestoreFinished;
      Procedure HandleRestoreFailed(aError: NSError);
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure QueryProducts; Override;
      Procedure Purchase(Const aProductId: String); Override;
      Procedure QueryEntitlements; Override;
      Procedure Restore; Override;
      Procedure Consume(Const aPurchase: TNeoStorePurchase); Override;
      Procedure Acknowledge(Const aPurchase: TNeoStorePurchase); Override;
   End;
{$ENDIF}

Implementation

{$IFDEF IOS}

Uses
   iOSapi.CocoaTypes;

Function NSStr(Const aValue: String): NSString;
Begin
Result := StrToNSStr(aValue);
End;

Function FromNS(aStr: NSString): String;
Begin
If aStr = Nil Then
   Result := ''
Else
   Result := NSStrToStr(aStr);
End;

{ TNeoProductsRequestDelegate }

Constructor TNeoProductsRequestDelegate.Create(aOwner: TNeoNativeBillingIOS);
Begin
Inherited Create;
FOwner := aOwner;
End;

Procedure TNeoProductsRequestDelegate.productsRequest(
   request: SKProductsRequest; didReceiveResponse: SKProductsResponse);
Begin
If Assigned(FOwner) Then
   FOwner.HandleProducts(didReceiveResponse);
End;

Procedure TNeoProductsRequestDelegate.request(request: SKRequest; didFailWithError: NSError);
Begin
If Assigned(FOwner) Then
   FOwner.HandleProductsError(didFailWithError);
End;

Procedure TNeoProductsRequestDelegate.requestDidFinish(request: SKRequest);
Begin
End;

{ TNeoPaymentObserver }

Constructor TNeoPaymentObserver.Create(aOwner: TNeoNativeBillingIOS);
Begin
Inherited Create;
FOwner := aOwner;
End;

Function TNeoPaymentObserver.paymentQueue(queue: SKPaymentQueue;
   shouldAddStorePayment: SKPayment; forProduct: SKProduct): Boolean;
Begin
Result := True;
End;

Procedure TNeoPaymentObserver.paymentQueue(queue: SKPaymentQueue;
   restoreCompletedTransactionsFailedWithError: NSError);
Begin
If Assigned(FOwner) Then
   FOwner.HandleRestoreFailed(restoreCompletedTransactionsFailedWithError);
End;

Procedure TNeoPaymentObserver.paymentQueue(queue: SKPaymentQueue; updatedTransactions: NSArray);
Begin
If Assigned(FOwner) Then
   FOwner.HandleUpdatedTransactions(updatedTransactions);
End;

Procedure TNeoPaymentObserver.paymentQueueDidChangeStorefront(queue: SKPaymentQueue);
Begin
End;

Procedure TNeoPaymentObserver.paymentQueueDidRevokeEntitlementsForProductIdentifiers(
   queue: SKPaymentQueue; didRevokeEntitlementsForProductIdentifiers: NSArray);
Begin
End;

Procedure TNeoPaymentObserver.paymentQueueRemovedTransactions(
   queue: SKPaymentQueue; removedTransactions: NSArray);
Begin
End;

Procedure TNeoPaymentObserver.paymentQueueRestoreCompletedTransactionsFinished(queue: SKPaymentQueue);
Begin
If Assigned(FOwner) Then
   FOwner.HandleRestoreFinished;
End;

Procedure TNeoPaymentObserver.paymentQueueUpdatedDownloads(
   queue: SKPaymentQueue; updatedDownloads: NSArray);
Begin
End;

{ TNeoNativeBillingIOS }

Constructor TNeoNativeBillingIOS.Create;
Begin
Inherited Create;
FProductsDelegate := TNeoProductsRequestDelegate.Create(Self);
FPaymentObserver  := TNeoPaymentObserver.Create(Self);
FNativeProducts   := TDictionary<String, SKProduct>.Create;
FPendingTx        := TDictionary<String, SKPaymentTransaction>.Create;
FKnownTxIds       := TDictionary<String, Boolean>.Create;
FRestoredItems    := TList<TNeoStorePurchase>.Create;
EnsureObserver;
End;

Destructor TNeoNativeBillingIOS.Destroy;
Var
   LQueue: SKPaymentQueue;
Begin
If FObserverAdded Then
   Begin
   LQueue := TSKPaymentQueue.Wrap(TSKPaymentQueue.OCClass.defaultQueue);
   LQueue.removeTransactionObserver((FPaymentObserver as ILocalObject).GetObjectID);
   End;
FRestoredItems.Free;
FKnownTxIds.Free;
FPendingTx.Free;
FNativeProducts.Free;
FPaymentObserver.Free;
FProductsDelegate.Free;
Inherited;
End;

Procedure TNeoNativeBillingIOS.EnsureObserver;
Var
   LQueue: SKPaymentQueue;
Begin
If FObserverAdded Then
   Exit;
LQueue := TSKPaymentQueue.Wrap(TSKPaymentQueue.OCClass.defaultQueue);
LQueue.addTransactionObserver((FPaymentObserver as ILocalObject).GetObjectID);
FObserverAdded := True;
End;

Function TNeoNativeBillingIOS.AppReceiptBase64: String;
Var
   LUrl: NSURL;
   LData: NSData;
   LBytes: TBytes;
   LLen: NSUInteger;
Begin
Result := '';
LUrl := TNSBundle.Wrap(TNSBundle.OCClass.mainBundle).appStoreReceiptURL;
If LUrl = Nil Then
   Exit;
LData := TNSData.Wrap(TNSData.OCClass.dataWithContentsOfURL(LUrl));
If LData = Nil Then
   Exit;
LLen := LData.length;
If LLen = 0 Then
   Exit;
SetLength(LBytes, LLen);
LData.getBytes(@LBytes[0], LLen);
Result := TNetEncoding.Base64.EncodeBytesToString(LBytes);
End;

Function TNeoNativeBillingIOS.MapProduct(aProduct: SKProduct): TNeoStoreProduct;
Var
   LPeriod: SKProductSubscriptionPeriod;
   LPrice: NSDecimalNumber;
   LLocale: NSLocale;
   LFormatter: NSNumberFormatter;
Begin
Result := Default(TNeoStoreProduct);
If aProduct = Nil Then
   Exit;

Result.ProductId    := FromNS(aProduct.productIdentifier);
Result.Title        := FromNS(aProduct.localizedTitle);
Result.Description  := FromNS(aProduct.localizedDescription);

LPeriod := aProduct.subscriptionPeriod;
If LPeriod <> Nil Then
   Begin
   Result.Kind := spkSubscription;
   Case LPeriod.&unit Of
      SKProductPeriodUnitDay:   Result.SubscriptionPeriod := 'P' + IntToStr(LPeriod.numberOfUnits) + 'D';
      SKProductPeriodUnitWeek:  Result.SubscriptionPeriod := 'P' + IntToStr(LPeriod.numberOfUnits) + 'W';
      SKProductPeriodUnitMonth: Result.SubscriptionPeriod := 'P' + IntToStr(LPeriod.numberOfUnits) + 'M';
      SKProductPeriodUnitYear:  Result.SubscriptionPeriod := 'P' + IntToStr(LPeriod.numberOfUnits) + 'Y';
   Else
      Result.SubscriptionPeriod := 'P1M';
   End;
   End
Else
   Result.Kind := spkConsumable;

LPrice  := aProduct.price;
LLocale := aProduct.priceLocale;
If LLocale <> Nil Then
   Result.CurrencyCode := FromNS(LLocale.currencyCode);

LFormatter := TNSNumberFormatter.Wrap(TNSNumberFormatter.Alloc.init);
Try
   LFormatter.setNumberStyle(NSNumberFormatterCurrencyStyle);
   If LLocale <> Nil Then
      LFormatter.setLocale(LLocale);
   Result.FormattedPrice := FromNS(LFormatter.stringFromNumber(LPrice));
Finally
   LFormatter.release;
   End;

If LPrice <> Nil Then
   Result.PriceMicros := Round(LPrice.doubleValue * 1000000);
End;

Function TNeoNativeBillingIOS.MapTransaction(
   aTx: SKPaymentTransaction; aIsRestore: Boolean): TNeoStorePurchase;
Var
   LCached: TNeoStoreProduct;
   LPayment: SKPayment;
   LOrig: SKPaymentTransaction;
Begin
Result := EmptyPurchase;
If aTx = Nil Then
   Exit;

LPayment := aTx.payment;
If LPayment <> Nil Then
   Result.ProductId := FromNS(LPayment.productIdentifier);

If FindCachedProduct(Result.ProductId, LCached) Then
   Result.Kind := LCached.Kind
Else If aIsRestore Then
   Result.Kind := spkSubscription
Else
   Result.Kind := spkConsumable;

Result.TransactionId := FromNS(aTx.transactionIdentifier);
LOrig := aTx.originalTransaction;
If LOrig <> Nil Then
   Result.OrderId := FromNS(LOrig.transactionIdentifier)
Else
   Result.OrderId := Result.TransactionId;

Result.PurchaseToken  := Result.TransactionId;
Result.PurchaseState  := spsPurchased;
Result.Platform       := sspIOS;
Result.IsAutoRenewing := Result.Kind = spkSubscription;
Result.JwsPayload     := AppReceiptBase64;
Result.RawPayload     := Result.JwsPayload;
Result.Acknowledged   := False;
End;

Procedure TNeoNativeBillingIOS.HandleProducts(aResponse: SKProductsResponse);
Var
   LArr: NSArray;
   I: Integer;
   LPtr: Pointer;
   LProduct: SKProduct;
   LList: TList<TNeoStoreProduct>;
   LMapped: TNeoStoreProduct;
   LId: String;
Begin
LList := TList<TNeoStoreProduct>.Create;
Try
   FNativeProducts.Clear;
   If aResponse = Nil Then
      Begin
      DoError('Resposta de produtos nula');
      Exit;
      End;
   LArr := aResponse.products;
   If LArr <> Nil Then
      For I := 0 To LArr.count - 1 Do
         Begin
         LPtr := LArr.objectAtIndex(I);
         LProduct := TSKProduct.Wrap(LPtr);
         LMapped := MapProduct(LProduct);
         LId := LMapped.ProductId;
         FNativeProducts.AddOrSetValue(LId, LProduct);
         LList.Add(LMapped);
         End;
   DoProducts(LList.ToArray);
Finally
   LList.Free;
   End;
End;

Procedure TNeoNativeBillingIOS.HandleProductsError(aError: NSError);
Begin
If aError <> Nil Then
   DoError('QueryProducts: ' + FromNS(aError.localizedDescription))
Else
   DoError('QueryProducts failed');
End;

Procedure TNeoNativeBillingIOS.HandleUpdatedTransactions(aTransactions: NSArray);
Var
   I: Integer;
   LPtr: Pointer;
   LTx: SKPaymentTransaction;
   LMapped: TNeoStorePurchase;
   LState: SKPaymentTransactionState;
   LWasKnown: Boolean;
   LQueue: SKPaymentQueue;
Begin
If aTransactions = Nil Then
   Exit;
LQueue := TSKPaymentQueue.Wrap(TSKPaymentQueue.OCClass.defaultQueue);

For I := 0 To aTransactions.count - 1 Do
   Begin
   LPtr := aTransactions.objectAtIndex(I);
   LTx  := TSKPaymentTransaction.Wrap(LPtr);
   LState := LTx.transactionState;

   Case LState Of
      SKPaymentTransactionStatePurchased,
      SKPaymentTransactionStateRestored:
         Begin
         LMapped := MapTransaction(LTx, LState = SKPaymentTransactionStateRestored);
         FPendingTx.AddOrSetValue(LMapped.TransactionId, LTx);

         LWasKnown := FKnownTxIds.ContainsKey(LMapped.TransactionId);
         FKnownTxIds.AddOrSetValue(LMapped.TransactionId, True);

         If FRestoreMode Or (LState = SKPaymentTransactionStateRestored) Then
            FRestoredItems.Add(LMapped)
         Else If (LMapped.Kind = spkSubscription) And LWasKnown Then
            DoRenewed(LMapped)
         Else
            DoPurchased(LMapped);
         { Não finish aqui — app chama Consume/Acknowledge após crédito no servidor. }
         End;

      SKPaymentTransactionStateFailed:
         Begin
         If (LTx.error <> Nil) And (LTx.error.code = SKErrorPaymentCancelled) Then
            DoError('Compra cancelada')
         Else If LTx.error <> Nil Then
            DoError('Purchase failed: ' + FromNS(LTx.error.localizedDescription))
         Else
            DoError('Purchase failed');
         LQueue.finishTransaction(LTx);
         End;

      SKPaymentTransactionStateDeferred:
         Begin
         LMapped := MapTransaction(LTx, False);
         LMapped.PurchaseState := spsPending;
         DoPurchased(LMapped);
         End;
   End;
   End;
End;

Procedure TNeoNativeBillingIOS.HandleRestoreFinished;
Begin
FRestoreMode := False;
DoEntitlements(FRestoredItems.ToArray);
End;

Procedure TNeoNativeBillingIOS.HandleRestoreFailed(aError: NSError);
Begin
FRestoreMode := False;
If aError <> Nil Then
   DoError('Restore failed: ' + FromNS(aError.localizedDescription))
Else
   DoError('Restore failed');
End;

Procedure TNeoNativeBillingIOS.QueryProducts;
Var
   LIds: NSMutableArray;
   LId: String;
   LSet: NSSet;
Begin
GActiveBilling := Self;
EnsureObserver;
If Length(FProductIds) = 0 Then
   Begin
   DoError('ProductIds vazio');
   Exit;
   End;

LIds := TNSMutableArray.Create;
Try
   For LId In FProductIds Do
      LIds.addObject((NSStr(LId) as ILocalObject).GetObjectID);
   LSet := TNSSet.Wrap(TNSSet.OCClass.setWithArray(LIds));
Finally
   LIds.release;
   End;

FProductsRequest := TSKProductsRequest.Wrap(
   TSKProductsRequest.Alloc.initWithProductIdentifiers(LSet));
FProductsRequest.setDelegate((FProductsDelegate as ILocalObject).GetObjectID);
FProductsRequest.start;
End;

Procedure TNeoNativeBillingIOS.Purchase(Const aProductId: String);
Var
   LProduct: SKProduct;
   LPayment: SKMutablePayment;
   LQueue: SKPaymentQueue;
Begin
GActiveBilling := Self;
EnsureObserver;

If Not TSKPaymentQueue.OCClass.canMakePayments Then
   Begin
   DoError('Pagamentos desabilitados neste dispositivo');
   Exit;
   End;

If Not FNativeProducts.TryGetValue(aProductId, LProduct) Then
   Begin
   DoError('Produto não carregado. Chame QueryProducts antes: ' + aProductId);
   Exit;
   End;

LPayment := TSKMutablePayment.Wrap(TSKMutablePayment.OCClass.paymentWithProduct(LProduct));
If FObfuscatedAccountId <> '' Then
   LPayment.setApplicationUsername(NSStr(FObfuscatedAccountId));

LQueue := TSKPaymentQueue.Wrap(TSKPaymentQueue.OCClass.defaultQueue);
LQueue.addPayment(LPayment);
End;

Procedure TNeoNativeBillingIOS.QueryEntitlements;
Var
   LQueue: SKPaymentQueue;
   LTxs: NSArray;
Begin
GActiveBilling := Self;
EnsureObserver;
{ Entitlements ativos no device: transactions pendentes na fila + restore. }
FRestoredItems.Clear;
FRestoreMode := True;
LQueue := TSKPaymentQueue.Wrap(TSKPaymentQueue.OCClass.defaultQueue);
LTxs := LQueue.transactions;
If LTxs <> Nil Then
   HandleUpdatedTransactions(LTxs);
LQueue.restoreCompletedTransactions;
End;

Procedure TNeoNativeBillingIOS.Restore;
Begin
QueryEntitlements;
End;

Procedure TNeoNativeBillingIOS.FinishNativeTransaction(Const aTransactionId: String);
Var
   LTx: SKPaymentTransaction;
   LQueue: SKPaymentQueue;
Begin
If (aTransactionId = '') Or Not FPendingTx.TryGetValue(aTransactionId, LTx) Then
   Exit;
LQueue := TSKPaymentQueue.Wrap(TSKPaymentQueue.OCClass.defaultQueue);
LQueue.finishTransaction(LTx);
FPendingTx.Remove(aTransactionId);
End;

Procedure TNeoNativeBillingIOS.Consume(Const aPurchase: TNeoStorePurchase);
Begin
GActiveBilling := Self;
{ Consumível e assinatura: finish após crédito no servidor. }
FinishNativeTransaction(aPurchase.TransactionId);
If aPurchase.TransactionId = '' Then
   FinishNativeTransaction(aPurchase.PurchaseToken);
End;

Procedure TNeoNativeBillingIOS.Acknowledge(Const aPurchase: TNeoStorePurchase);
Begin
{ No StoreKit, finish = acknowledge após entregar o conteúdo. }
Consume(aPurchase);
End;

{$ENDIF}

End.
