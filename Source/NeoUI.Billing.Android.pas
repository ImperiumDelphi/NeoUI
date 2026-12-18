Unit NeoUI.Billing.Android;

Interface

{$IFDEF ANDROID}
Uses
   System.SysUtils,
   System.Classes,
   System.Generics.Collections,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.App,
   Androidapi.Helpers,
   Androidapi.JNI.Billing,
   NeoUI.Billing;

Type
   TNeoNativeBillingAndroid = Class;

   TNeoPurchasesUpdatedListener = Class(TJavaLocal, JPurchasesUpdatedListener)
   Private
      [Weak] FOwner: TNeoNativeBillingAndroid;
   Public
      Constructor Create(aOwner: TNeoNativeBillingAndroid);
      Procedure onPurchasesUpdated(billingResult: JBillingResult; purchases: JList); CDecl;
   End;

   TNeoBillingClientStateListener = Class(TJavaLocal, JBillingClientStateListener)
   Private
      [Weak] FOwner: TNeoNativeBillingAndroid;
   Public
      Constructor Create(aOwner: TNeoNativeBillingAndroid);
      Procedure onBillingSetupFinished(billingResult: JBillingResult); CDecl;
      Procedure onBillingServiceDisconnected; CDecl;
   End;

   TNeoProductDetailsResponseListener = Class(TJavaLocal, JProductDetailsResponseListener)
   Private
      [Weak] FOwner: TNeoNativeBillingAndroid;
      FProductType: String;
   Public
      Constructor Create(aOwner: TNeoNativeBillingAndroid; Const aProductType: String);
      Procedure onProductDetailsResponse(billingResult: JBillingResult; productDetailsList: JList); CDecl;
   End;

   TNeoPurchasesResponseListener = Class(TJavaLocal, JPurchasesResponseListener)
   Private
      [Weak] FOwner: TNeoNativeBillingAndroid;
      FProductType: String;
   Public
      Constructor Create(aOwner: TNeoNativeBillingAndroid; Const aProductType: String);
      Procedure onQueryPurchasesResponse(billingResult: JBillingResult; purchases: JList); CDecl;
   End;

   TNeoConsumeResponseListener = Class(TJavaLocal, JConsumeResponseListener)
   Private
      [Weak] FOwner: TNeoNativeBillingAndroid;
   Public
      Constructor Create(aOwner: TNeoNativeBillingAndroid);
      Procedure onConsumeResponse(billingResult: JBillingResult; purchaseToken: JString); CDecl;
   End;

   TNeoAcknowledgeResponseListener = Class(TJavaLocal, JAcknowledgePurchaseResponseListener)
   Private
      [Weak] FOwner: TNeoNativeBillingAndroid;
   Public
      Constructor Create(aOwner: TNeoNativeBillingAndroid);
      Procedure onAcknowledgePurchaseResponse(billingResult: JBillingResult); CDecl;
   End;

   TNeoNativeBillingAndroid = Class(TNeoNativeBillingBase)
   Private
      FClient              : JBillingClient;
      FPurchaseListener    : TNeoPurchasesUpdatedListener;
      FStateListener       : TNeoBillingClientStateListener;
      FConsumeListener     : TNeoConsumeResponseListener;
      FAckListener         : TNeoAcknowledgeResponseListener;
      FDetailsListenerInapp: TNeoProductDetailsResponseListener;
      FDetailsListenerSubs : TNeoProductDetailsResponseListener;
      FPurchasesListenerInapp: TNeoPurchasesResponseListener;
      FPurchasesListenerSubs : TNeoPurchasesResponseListener;
      FPendingProductQueries : Integer;
      FPendingPurchaseQueries: Integer;
      FEntitlementsAsRestore : Boolean;
      FConnected           : Boolean;
      FConnecting          : Boolean;
      FPendingAfterConnect : TProc;
      FJavaProducts        : TDictionary<String, JProductDetails>;
      FPendingProducts     : TList<TNeoStoreProduct>;
      FPendingPurchases    : TList<TNeoStorePurchase>;
      FKnownTokens         : TDictionary<String, Boolean>;

      Procedure EnsureClient;
      Procedure WhenConnected(Const aProc: TProc);
      Procedure RunQueryProducts;
      Procedure RunQueryEntitlements(aAsRestore: Boolean);
      Procedure MergeProductDetails(Const aProductType: String; aList: JList);
      Procedure FinishProductsQuery;
      Function  MapPurchase(aPurchase: JPurchase; Const aKindHint: TNeoStoreProductKind): TNeoStorePurchase;
      Procedure HandlePurchasesList(aList: JList; Const aKindHint: TNeoStoreProductKind; aFromUpdate: Boolean);
      Procedure AppendPurchases(Const aProductType: String; aList: JList);
      Procedure FinishEntitlementsQuery(aAsRestore: Boolean);
      Function  JListToString(aList: JList; aIndex: Integer): String;
   Protected
      Procedure HandleSetupFinished(aResult: JBillingResult);
      Procedure HandleDisconnected;
      Procedure HandlePurchasesUpdated(aResult: JBillingResult; aPurchases: JList);
      Procedure HandleProductDetails(Const aProductType: String; aResult: JBillingResult; aList: JList);
      Procedure HandleQueryPurchases(Const aProductType: String; aResult: JBillingResult; aList: JList);
      Procedure HandleConsume(aResult: JBillingResult);
      Procedure HandleAcknowledge(aResult: JBillingResult);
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

{$IFDEF ANDROID}

{ TNeoPurchasesUpdatedListener }

Constructor TNeoPurchasesUpdatedListener.Create(aOwner: TNeoNativeBillingAndroid);
Begin
Inherited Create;
FOwner := aOwner;
End;

Procedure TNeoPurchasesUpdatedListener.onPurchasesUpdated(billingResult: JBillingResult; purchases: JList);
Begin
If Assigned(FOwner) Then
   FOwner.HandlePurchasesUpdated(billingResult, purchases);
End;

{ TNeoBillingClientStateListener }

Constructor TNeoBillingClientStateListener.Create(aOwner: TNeoNativeBillingAndroid);
Begin
Inherited Create;
FOwner := aOwner;
End;

Procedure TNeoBillingClientStateListener.onBillingSetupFinished(billingResult: JBillingResult);
Begin
If Assigned(FOwner) Then
   FOwner.HandleSetupFinished(billingResult);
End;

Procedure TNeoBillingClientStateListener.onBillingServiceDisconnected;
Begin
If Assigned(FOwner) Then
   FOwner.HandleDisconnected;
End;

{ TNeoProductDetailsResponseListener }

Constructor TNeoProductDetailsResponseListener.Create(
   aOwner: TNeoNativeBillingAndroid; Const aProductType: String);
Begin
Inherited Create;
FOwner       := aOwner;
FProductType := aProductType;
End;

Procedure TNeoProductDetailsResponseListener.onProductDetailsResponse(
   billingResult: JBillingResult; productDetailsList: JList);
Begin
If Assigned(FOwner) Then
   FOwner.HandleProductDetails(FProductType, billingResult, productDetailsList);
End;

{ TNeoPurchasesResponseListener }

Constructor TNeoPurchasesResponseListener.Create(
   aOwner: TNeoNativeBillingAndroid; Const aProductType: String);
Begin
Inherited Create;
FOwner       := aOwner;
FProductType := aProductType;
End;

Procedure TNeoPurchasesResponseListener.onQueryPurchasesResponse(
   billingResult: JBillingResult; purchases: JList);
Begin
If Assigned(FOwner) Then
   FOwner.HandleQueryPurchases(FProductType, billingResult, purchases);
End;

{ TNeoConsumeResponseListener }

Constructor TNeoConsumeResponseListener.Create(aOwner: TNeoNativeBillingAndroid);
Begin
Inherited Create;
FOwner := aOwner;
End;

Procedure TNeoConsumeResponseListener.onConsumeResponse(
   billingResult: JBillingResult; purchaseToken: JString);
Begin
If Assigned(FOwner) Then
   FOwner.HandleConsume(billingResult);
End;

{ TNeoAcknowledgeResponseListener }

Constructor TNeoAcknowledgeResponseListener.Create(aOwner: TNeoNativeBillingAndroid);
Begin
Inherited Create;
FOwner := aOwner;
End;

Procedure TNeoAcknowledgeResponseListener.onAcknowledgePurchaseResponse(billingResult: JBillingResult);
Begin
If Assigned(FOwner) Then
   FOwner.HandleAcknowledge(billingResult);
End;

{ TNeoNativeBillingAndroid }

Constructor TNeoNativeBillingAndroid.Create;
Begin
Inherited Create;
FJavaProducts     := TDictionary<String, JProductDetails>.Create;
FPendingProducts  := TList<TNeoStoreProduct>.Create;
FPendingPurchases := TList<TNeoStorePurchase>.Create;
FKnownTokens      := TDictionary<String, Boolean>.Create;
FPurchaseListener := TNeoPurchasesUpdatedListener.Create(Self);
FStateListener    := TNeoBillingClientStateListener.Create(Self);
FConsumeListener  := TNeoConsumeResponseListener.Create(Self);
FAckListener      := TNeoAcknowledgeResponseListener.Create(Self);
End;

Destructor TNeoNativeBillingAndroid.Destroy;
Begin
Try
   If Assigned(FClient) And FConnected Then
      FClient.endConnection;
Except
End;
FAckListener.Free;
FConsumeListener.Free;
FStateListener.Free;
FPurchaseListener.Free;
FreeAndNil(FDetailsListenerInapp);
FreeAndNil(FDetailsListenerSubs);
FreeAndNil(FPurchasesListenerInapp);
FreeAndNil(FPurchasesListenerSubs);
FKnownTokens.Free;
FPendingPurchases.Free;
FPendingProducts.Free;
FJavaProducts.Free;
Inherited;
End;

Procedure TNeoNativeBillingAndroid.EnsureClient;
Var
   LBuilder: JBillingClient_Builder;
Begin
If Assigned(FClient) Then
   Exit;
LBuilder := TJBillingClient.JavaClass.newBuilder(TAndroidHelper.Context);
LBuilder := LBuilder.setListener(FPurchaseListener);
LBuilder := LBuilder.enablePendingPurchases;
FClient  := LBuilder.build;
End;

Procedure TNeoNativeBillingAndroid.WhenConnected(Const aProc: TProc);
Begin
EnsureClient;
If FConnected And FClient.isReady Then
   Begin
   aProc();
   Exit;
   End;
FPendingAfterConnect := aProc;
If FConnecting Then
   Exit;
FConnecting := True;
FClient.startConnection(FStateListener);
End;

Procedure TNeoNativeBillingAndroid.HandleSetupFinished(aResult: JBillingResult);
Begin
TThread.Queue(Nil,
   Procedure
   Var
      LProc: TProc;
   Begin
   FConnecting := False;
   If (aResult <> Nil) And (aResult.getResponseCode = BILLING_RESPONSE_OK) Then
      Begin
      FConnected := True;
      LProc := FPendingAfterConnect;
      FPendingAfterConnect := Nil;
      If Assigned(LProc) Then
         LProc();
      End
   Else
      Begin
      FConnected := False;
      If aResult <> Nil Then
         DoError('Billing setup failed: ' + JStringToString(aResult.getDebugMessage))
      Else
         DoError('Billing setup failed');
      End;
   End);
End;

Procedure TNeoNativeBillingAndroid.HandleDisconnected;
Begin
FConnected  := False;
FConnecting := False;
End;

Function TNeoNativeBillingAndroid.JListToString(aList: JList; aIndex: Integer): String;
Var
   LStr: JString;
Begin
Result := '';
If (aList = Nil) Or (aIndex < 0) Or (aIndex >= aList.size) Then
   Exit;
LStr := TJString.Wrap((aList.get(aIndex) as ILocalObject).GetObjectID);
If LStr <> Nil Then
   Result := JStringToString(LStr);
End;

Function TNeoNativeBillingAndroid.MapPurchase(
   aPurchase: JPurchase;
   Const aKindHint: TNeoStoreProductKind): TNeoStorePurchase;
Var
   LProducts: JList;
   LState: Integer;
   LKind: TNeoStoreProductKind;
   LCached: TNeoStoreProduct;
Begin
Result := EmptyPurchase;
If aPurchase = Nil Then
   Exit;

LProducts := aPurchase.getProducts;
If (LProducts <> Nil) And (LProducts.size > 0) Then
   Result.ProductId := JListToString(LProducts, 0);

LKind := aKindHint;
If FindCachedProduct(Result.ProductId, LCached) Then
   LKind := LCached.Kind
Else If aPurchase.isAutoRenewing Then
   LKind := spkSubscription;
Result.Kind := LKind;

Result.PurchaseToken := JStringToString(aPurchase.getPurchaseToken);
If aPurchase.getOrderId <> Nil Then
   Result.OrderId := JStringToString(aPurchase.getOrderId);
Result.TransactionId  := Result.PurchaseToken;
Result.IsAutoRenewing := aPurchase.isAutoRenewing;
Result.Acknowledged   := aPurchase.isAcknowledged;
Result.Platform       := sspAndroid;
If aPurchase.getOriginalJson <> Nil Then
   Result.RawPayload := JStringToString(aPurchase.getOriginalJson);

LState := aPurchase.getPurchaseState;
Case LState Of
   PURCHASE_STATE_PURCHASED: Result.PurchaseState := spsPurchased;
   PURCHASE_STATE_PENDING:   Result.PurchaseState := spsPending;
Else
   Result.PurchaseState := spsUnknown;
End;
End;

Procedure TNeoNativeBillingAndroid.HandlePurchasesList(
   aList: JList;
   Const aKindHint: TNeoStoreProductKind;
   aFromUpdate: Boolean);
Var
   I: Integer;
   LObj: JObject;
   LJPurchase: JPurchase;
   LMapped: TNeoStorePurchase;
   LWasKnown: Boolean;
Begin
If aList = Nil Then
   Exit;
For I := 0 To aList.size - 1 Do
   Begin
   LObj := TJObject.Wrap((aList.get(I) as ILocalObject).GetObjectID);
   LJPurchase := TJPurchase.Wrap((LObj as ILocalObject).GetObjectID);
   LMapped := MapPurchase(LJPurchase, aKindHint);
   If LMapped.PurchaseState <> spsPurchased Then
      Continue;

   LWasKnown := FKnownTokens.ContainsKey(LMapped.PurchaseToken);
   FKnownTokens.AddOrSetValue(LMapped.PurchaseToken, True);

   If aFromUpdate Then
      Begin
      If (LMapped.Kind = spkSubscription) And LWasKnown Then
         DoRenewed(LMapped)
      Else
         DoPurchased(LMapped);
      End;
   End;
End;

Procedure TNeoNativeBillingAndroid.HandlePurchasesUpdated(
   aResult: JBillingResult; aPurchases: JList);
Begin
TThread.Queue(Nil,
   Procedure
   Begin
   If aResult = Nil Then
      Begin
      DoError('Purchase update without result');
      Exit;
      End;
   If aResult.getResponseCode = BILLING_RESPONSE_USER_CANCELED Then
      Begin
      DoError('Compra cancelada');
      Exit;
      End;
   If aResult.getResponseCode <> BILLING_RESPONSE_OK Then
      Begin
      DoError('Purchase failed: ' + JStringToString(aResult.getDebugMessage));
      Exit;
      End;
   HandlePurchasesList(aPurchases, spkConsumable, True);
   End);
End;

Procedure TNeoNativeBillingAndroid.MergeProductDetails(Const aProductType: String; aList: JList);
Var
   I, J: Integer;
   LObj: JObject;
   LDetails: JProductDetails;
   LProd: TNeoStoreProduct;
   LOneTime: JProductDetails_OneTimePurchaseOfferDetails;
   LOffers: JList;
   LOfferObj: JObject;
   LOffer: JProductDetails_SubscriptionOfferDetails;
   LPhases: JProductDetails_PricingPhases;
   LPhaseList: JList;
   LPhase: JProductDetails_PricingPhase;
   LId: String;
Begin
If aList = Nil Then
   Exit;

For I := 0 To aList.size - 1 Do
   Begin
   LObj     := TJObject.Wrap((aList.get(I) as ILocalObject).GetObjectID);
   LDetails := TJProductDetails.Wrap((LObj as ILocalObject).GetObjectID);
   LId      := JStringToString(LDetails.getProductId);

   LProd := Default(TNeoStoreProduct);
   LProd.ProductId    := LId;
   LProd.Title        := JStringToString(LDetails.getTitle);
   LProd.Description  := JStringToString(LDetails.getDescription);

   If SameText(aProductType, PRODUCT_TYPE_SUBS) Then
      Begin
      LProd.Kind := spkSubscription;
      LOffers := LDetails.getSubscriptionOfferDetails;
      If (LOffers <> Nil) And (LOffers.size > 0) Then
         Begin
         LOfferObj := TJObject.Wrap((LOffers.get(0) as ILocalObject).GetObjectID);
         LOffer    := TJProductDetails_SubscriptionOfferDetails.Wrap(
            (LOfferObj as ILocalObject).GetObjectID);
         If LOffer.getBasePlanId <> Nil Then
            LProd.BasePlanId := JStringToString(LOffer.getBasePlanId);
         If LOffer.getOfferId <> Nil Then
            LProd.OfferId := JStringToString(LOffer.getOfferId);
         If LOffer.getOfferToken <> Nil Then
            LProd.OfferToken := JStringToString(LOffer.getOfferToken);
         LPhases := LOffer.getPricingPhases;
         If LPhases <> Nil Then
            Begin
            LPhaseList := LPhases.getPricingPhaseList;
            If (LPhaseList <> Nil) And (LPhaseList.size > 0) Then
               Begin
               LPhase := TJProductDetails_PricingPhase.Wrap(
                  (TJObject.Wrap((LPhaseList.get(0) as ILocalObject).GetObjectID)
                     as ILocalObject).GetObjectID);
               LProd.FormattedPrice     := JStringToString(LPhase.getFormattedPrice);
               LProd.PriceMicros        := LPhase.getPriceAmountMicros;
               LProd.CurrencyCode       := JStringToString(LPhase.getPriceCurrencyCode);
               LProd.SubscriptionPeriod := JStringToString(LPhase.getBillingPeriod);
               End;
            End;
         End;
      End
   Else
      Begin
      LProd.Kind := spkConsumable;
      LOneTime := LDetails.getOneTimePurchaseOfferDetails;
      If LOneTime <> Nil Then
         Begin
         LProd.FormattedPrice := JStringToString(LOneTime.getFormattedPrice);
         LProd.PriceMicros    := LOneTime.getPriceAmountMicros;
         LProd.CurrencyCode   := JStringToString(LOneTime.getPriceCurrencyCode);
         End;
      End;

   FJavaProducts.AddOrSetValue(LId, LDetails);
   { Evita duplicar se o mesmo ID aparecer em inapp e subs. }
   For J := 0 To FPendingProducts.Count - 1 Do
      If SameText(FPendingProducts[J].ProductId, LId) Then
         Begin
         FPendingProducts[J] := LProd;
         LProd.ProductId := '';
         Break;
         End;
   If LProd.ProductId <> '' Then
      FPendingProducts.Add(LProd);
   End;
End;

Procedure TNeoNativeBillingAndroid.FinishProductsQuery;
Begin
DoProducts(FPendingProducts.ToArray);
End;

Procedure TNeoNativeBillingAndroid.HandleProductDetails(
   Const aProductType: String;
   aResult: JBillingResult;
   aList: JList);
Begin
TThread.Queue(Nil,
   Procedure
   Begin
   If (aResult <> Nil) And (aResult.getResponseCode = BILLING_RESPONSE_OK) Then
      MergeProductDetails(aProductType, aList);
   Dec(FPendingProductQueries);
   If FPendingProductQueries <= 0 Then
      Begin
      FPendingProductQueries := 0;
      If FPendingProducts.Count > 0 Then
         FinishProductsQuery
      Else If (aResult <> Nil) And (aResult.getResponseCode <> BILLING_RESPONSE_OK) Then
         DoError('queryProductDetails: ' + JStringToString(aResult.getDebugMessage))
      Else
         FinishProductsQuery;
      End;
   End);
End;

Procedure TNeoNativeBillingAndroid.RunQueryProducts;
Var
   LInappList, LSubsList: JList;
   LId: String;
   LProduct: JQueryProductDetailsParams_Product;
   LParams: JQueryProductDetailsParams;
Begin
FPendingProducts.Clear;
FJavaProducts.Clear;
FreeAndNil(FDetailsListenerInapp);
FreeAndNil(FDetailsListenerSubs);
FPendingProductQueries := 2;

LInappList := TJList.Wrap(TJArrayList.Create);
LSubsList  := TJList.Wrap(TJArrayList.Create);
For LId In FProductIds Do
   Begin
   LProduct := TJQueryProductDetailsParams_Product.JavaClass.newBuilder
      .setProductId(StringToJString(LId))
      .setProductType(StringToJString(PRODUCT_TYPE_INAPP))
      .build;
   LInappList.add(LProduct);

   LProduct := TJQueryProductDetailsParams_Product.JavaClass.newBuilder
      .setProductId(StringToJString(LId))
      .setProductType(StringToJString(PRODUCT_TYPE_SUBS))
      .build;
   LSubsList.add(LProduct);
   End;

FDetailsListenerInapp := TNeoProductDetailsResponseListener.Create(Self, PRODUCT_TYPE_INAPP);
FDetailsListenerSubs  := TNeoProductDetailsResponseListener.Create(Self, PRODUCT_TYPE_SUBS);

LParams := TJQueryProductDetailsParams.JavaClass.newBuilder
   .setProductList(LInappList).build;
FClient.queryProductDetailsAsync(LParams, FDetailsListenerInapp);

LParams := TJQueryProductDetailsParams.JavaClass.newBuilder
   .setProductList(LSubsList).build;
FClient.queryProductDetailsAsync(LParams, FDetailsListenerSubs);
End;

Procedure TNeoNativeBillingAndroid.QueryProducts;
Begin
GActiveBilling := Self;
If Length(FProductIds) = 0 Then
   Begin
   DoError('ProductIds vazio');
   Exit;
   End;
WhenConnected(
   Procedure
   Begin
   RunQueryProducts;
   End);
End;

Procedure TNeoNativeBillingAndroid.Purchase(Const aProductId: String);
Begin
GActiveBilling := Self;
WhenConnected(
   Procedure
   Var
      LDetails: JProductDetails;
      LCached: TNeoStoreProduct;
      LParamsBuilder: JBillingFlowParams_ProductDetailsParams_Builder;
      LProdParams: JBillingFlowParams_ProductDetailsParams;
      LList: JList;
      LFlow: JBillingFlowParams;
      LFlowBuilder: JBillingFlowParams_Builder;
      LResult: JBillingResult;
   Begin
   If Not FJavaProducts.TryGetValue(aProductId, LDetails) Then
      Begin
      DoError('Produto não carregado. Chame QueryProducts antes: ' + aProductId);
      Exit;
      End;

   LParamsBuilder := TJBillingFlowParams_ProductDetailsParams.JavaClass.newBuilder
      .setProductDetails(LDetails);

   If FindCachedProduct(aProductId, LCached) And (LCached.Kind = spkSubscription) Then
      Begin
      If LCached.OfferToken = '' Then
         Begin
         DoError('Assinatura sem offer token: ' + aProductId);
         Exit;
         End;
      LParamsBuilder := LParamsBuilder.setOfferToken(StringToJString(LCached.OfferToken));
      End;

   LProdParams := LParamsBuilder.build;
   LList := TJList.Wrap(TJArrayList.Create);
   LList.add(LProdParams);

   LFlowBuilder := TJBillingFlowParams.JavaClass.newBuilder
      .setProductDetailsParamsList(LList);
   If FObfuscatedAccountId <> '' Then
      LFlowBuilder := LFlowBuilder.setObfuscatedAccountId(StringToJString(FObfuscatedAccountId));
   LFlow := LFlowBuilder.build;

   LResult := FClient.launchBillingFlow(TAndroidHelper.Activity, LFlow);
   If (LResult <> Nil) And (LResult.getResponseCode <> BILLING_RESPONSE_OK) Then
      DoError('launchBillingFlow: ' + JStringToString(LResult.getDebugMessage));
   End);
End;

Procedure TNeoNativeBillingAndroid.AppendPurchases(Const aProductType: String; aList: JList);
Var
   I: Integer;
   LObj: JObject;
   LJPurchase: JPurchase;
   LKind: TNeoStoreProductKind;
Begin
If aList = Nil Then
   Exit;
If SameText(aProductType, PRODUCT_TYPE_SUBS) Then
   LKind := spkSubscription
Else
   LKind := spkConsumable;

For I := 0 To aList.size - 1 Do
   Begin
   LObj := TJObject.Wrap((aList.get(I) as ILocalObject).GetObjectID);
   LJPurchase := TJPurchase.Wrap((LObj as ILocalObject).GetObjectID);
   FPendingPurchases.Add(MapPurchase(LJPurchase, LKind));
   End;
End;

Procedure TNeoNativeBillingAndroid.FinishEntitlementsQuery(aAsRestore: Boolean);
Var
   LItems: TArray<TNeoStorePurchase>;
   LItem: TNeoStorePurchase;
Begin
LItems := FPendingPurchases.ToArray;
DoEntitlements(LItems);
If aAsRestore Then
   For LItem In LItems Do
      If (LItem.Kind = spkSubscription) And (LItem.PurchaseState = spsPurchased) Then
         Begin
         If Not FKnownTokens.ContainsKey(LItem.PurchaseToken) Then
            Begin
            FKnownTokens.AddOrSetValue(LItem.PurchaseToken, True);
            DoRenewed(LItem);
            End
         Else
            FKnownTokens.AddOrSetValue(LItem.PurchaseToken, True);
         End
      Else
         FKnownTokens.AddOrSetValue(LItem.PurchaseToken, True);
End;

Procedure TNeoNativeBillingAndroid.HandleQueryPurchases(
   Const aProductType: String;
   aResult: JBillingResult;
   aList: JList);
Begin
TThread.Queue(Nil,
   TThreadProcedure(
   Procedure
   Begin
   If (aResult <> Nil) And (aResult.getResponseCode = BILLING_RESPONSE_OK) Then
      AppendPurchases(aProductType, aList);
   Dec(FPendingPurchaseQueries);
   If FPendingPurchaseQueries <= 0 Then
      Begin
      FPendingPurchaseQueries := 0;
      FinishEntitlementsQuery(FEntitlementsAsRestore);
      End;
   End));
End;

Procedure TNeoNativeBillingAndroid.RunQueryEntitlements(aAsRestore: Boolean);
Var
   LParams: JQueryPurchasesParams;
Begin
FPendingPurchases.Clear;
FreeAndNil(FPurchasesListenerInapp);
FreeAndNil(FPurchasesListenerSubs);
FEntitlementsAsRestore := aAsRestore;
FPendingPurchaseQueries := 2;
FPurchasesListenerInapp := TNeoPurchasesResponseListener.Create(Self, PRODUCT_TYPE_INAPP);
FPurchasesListenerSubs  := TNeoPurchasesResponseListener.Create(Self, PRODUCT_TYPE_SUBS);

LParams := TJQueryPurchasesParams.JavaClass.newBuilder
   .setProductType(StringToJString(PRODUCT_TYPE_INAPP)).build;
FClient.queryPurchasesAsync(LParams, FPurchasesListenerInapp);

LParams := TJQueryPurchasesParams.JavaClass.newBuilder
   .setProductType(StringToJString(PRODUCT_TYPE_SUBS)).build;
FClient.queryPurchasesAsync(LParams, FPurchasesListenerSubs);
End;

Procedure TNeoNativeBillingAndroid.QueryEntitlements;
Begin
GActiveBilling := Self;
WhenConnected(
   Procedure
   Begin
   RunQueryEntitlements(False);
   End);
End;

Procedure TNeoNativeBillingAndroid.Restore;
Begin
GActiveBilling := Self;
WhenConnected(
   Procedure
   Begin
   RunQueryEntitlements(True);
   End);
End;

Procedure TNeoNativeBillingAndroid.Consume(Const aPurchase: TNeoStorePurchase);
Begin
GActiveBilling := Self;
If aPurchase.Kind = spkSubscription Then
   Begin
   DoError('Consume não se aplica a assinaturas; use Acknowledge.');
   Exit;
   End;
WhenConnected(
   Procedure
   Var
      LParams: JConsumeParams;
   Begin
   LParams := TJConsumeParams.JavaClass.newBuilder
      .setPurchaseToken(StringToJString(aPurchase.PurchaseToken))
      .build;
   FClient.consumeAsync(LParams, FConsumeListener);
   End);
End;

Procedure TNeoNativeBillingAndroid.Acknowledge(Const aPurchase: TNeoStorePurchase);
Begin
GActiveBilling := Self;
WhenConnected(
   Procedure
   Var
      LParams: JAcknowledgePurchaseParams;
   Begin
   LParams := TJAcknowledgePurchaseParams.JavaClass.newBuilder
      .setPurchaseToken(StringToJString(aPurchase.PurchaseToken))
      .build;
   FClient.acknowledgePurchase(LParams, FAckListener);
   End);
End;

Procedure TNeoNativeBillingAndroid.HandleConsume(aResult: JBillingResult);
Begin
TThread.Queue(Nil,
   TThreadProcedure(
   Procedure
   Begin
   If (aResult = Nil) Or (aResult.getResponseCode <> BILLING_RESPONSE_OK) Then
      Begin
      If aResult <> Nil Then
         DoError('Consume failed: ' + JStringToString(aResult.getDebugMessage))
      Else
         DoError('Consume failed');
      End;
   End));
End;

Procedure TNeoNativeBillingAndroid.HandleAcknowledge(aResult: JBillingResult);
Begin
TThread.Queue(Nil,
   TThreadProcedure(
   Procedure
   Begin
   If (aResult = Nil) Or (aResult.getResponseCode <> BILLING_RESPONSE_OK) Then
      Begin
      If aResult <> Nil Then
         DoError('Acknowledge failed: ' + JStringToString(aResult.getDebugMessage))
      Else
         DoError('Acknowledge failed');
      End;
   End));
End;

{$ENDIF}

End.
