Unit Androidapi.JNI.Billing;

{ Minimal JNI for Google Play Billing Library 6+/7+ (ProductDetails API).
  Include the billing AAR/JAR in the Android deployment (e.g. billing-7.1.1). }

Interface

{$IFDEF ANDROID}
Uses
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.App;

Type
   JBillingResult = Interface;
   JBillingClient = Interface;
   JBillingClient_Builder = Interface;
   JBillingClientStateListener = Interface;
   JPurchasesUpdatedListener = Interface;
   JProductDetails = Interface;
   JProductDetails_OneTimePurchaseOfferDetails = Interface;
   JProductDetails_SubscriptionOfferDetails = Interface;
   JProductDetails_PricingPhases = Interface;
   JProductDetails_PricingPhase = Interface;
   JPurchase = Interface;
   JBillingFlowParams = Interface;
   JBillingFlowParams_Builder = Interface;
   JBillingFlowParams_ProductDetailsParams = Interface;
   JBillingFlowParams_ProductDetailsParams_Builder = Interface;
   JQueryProductDetailsParams = Interface;
   JQueryProductDetailsParams_Builder = Interface;
   JQueryProductDetailsParams_Product = Interface;
   JQueryProductDetailsParams_Product_Builder = Interface;
   JProductDetailsResponseListener = Interface;
   JQueryPurchasesParams = Interface;
   JQueryPurchasesParams_Builder = Interface;
   JPurchasesResponseListener = Interface;
   JConsumeParams = Interface;
   JConsumeParams_Builder = Interface;
   JConsumeResponseListener = Interface;
   JAcknowledgePurchaseParams = Interface;
   JAcknowledgePurchaseParams_Builder = Interface;
   JAcknowledgePurchaseResponseListener = Interface;

   {---- BillingResult ----}
   JBillingResultClass = Interface(JObjectClass)
      ['{A11B0001-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/BillingResult')]
   JBillingResult = Interface(JObject)
      ['{A11B0001-B111-4C01-9E01-000000000002}']
      Function getResponseCode: Integer; CDecl;
      Function getDebugMessage: JString; CDecl;
   End;
   TJBillingResult = Class(TJavaGenericImport<JBillingResultClass, JBillingResult>) End;

   {---- PurchasesUpdatedListener ----}
   JPurchasesUpdatedListenerClass = Interface(IJavaClass)
      ['{A11B0002-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/PurchasesUpdatedListener')]
   JPurchasesUpdatedListener = Interface(IJavaInstance)
      ['{A11B0002-B111-4C01-9E01-000000000002}']
      Procedure onPurchasesUpdated(billingResult: JBillingResult; purchases: JList); CDecl;
   End;
   TJPurchasesUpdatedListener = Class(TJavaGenericImport<JPurchasesUpdatedListenerClass, JPurchasesUpdatedListener>) End;

   {---- BillingClientStateListener ----}
   JBillingClientStateListenerClass = Interface(IJavaClass)
      ['{A11B0003-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/BillingClientStateListener')]
   JBillingClientStateListener = Interface(IJavaInstance)
      ['{A11B0003-B111-4C01-9E01-000000000002}']
      Procedure onBillingSetupFinished(billingResult: JBillingResult); CDecl;
      Procedure onBillingServiceDisconnected; CDecl;
   End;
   TJBillingClientStateListener = Class(TJavaGenericImport<JBillingClientStateListenerClass, JBillingClientStateListener>) End;

   {---- ProductDetails nested ----}
   JProductDetails_PricingPhaseClass = Interface(JObjectClass)
      ['{A11B0010-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/ProductDetails$PricingPhase')]
   JProductDetails_PricingPhase = Interface(JObject)
      ['{A11B0010-B111-4C01-9E01-000000000002}']
      Function getFormattedPrice: JString; CDecl;
      Function getPriceAmountMicros: Int64; CDecl;
      Function getPriceCurrencyCode: JString; CDecl;
      Function getBillingPeriod: JString; CDecl;
   End;
   TJProductDetails_PricingPhase = Class(TJavaGenericImport<JProductDetails_PricingPhaseClass, JProductDetails_PricingPhase>) End;

   JProductDetails_PricingPhasesClass = Interface(JObjectClass)
      ['{A11B0011-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/ProductDetails$PricingPhases')]
   JProductDetails_PricingPhases = Interface(JObject)
      ['{A11B0011-B111-4C01-9E01-000000000002}']
      Function getPricingPhaseList: JList; CDecl;
   End;
   TJProductDetails_PricingPhases = Class(TJavaGenericImport<JProductDetails_PricingPhasesClass, JProductDetails_PricingPhases>) End;

   JProductDetails_OneTimePurchaseOfferDetailsClass = Interface(JObjectClass)
      ['{A11B0012-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/ProductDetails$OneTimePurchaseOfferDetails')]
   JProductDetails_OneTimePurchaseOfferDetails = Interface(JObject)
      ['{A11B0012-B111-4C01-9E01-000000000002}']
      Function getFormattedPrice: JString; CDecl;
      Function getPriceAmountMicros: Int64; CDecl;
      Function getPriceCurrencyCode: JString; CDecl;
   End;
   TJProductDetails_OneTimePurchaseOfferDetails = Class(
      TJavaGenericImport<JProductDetails_OneTimePurchaseOfferDetailsClass, JProductDetails_OneTimePurchaseOfferDetails>) End;

   JProductDetails_SubscriptionOfferDetailsClass = Interface(JObjectClass)
      ['{A11B0013-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/ProductDetails$SubscriptionOfferDetails')]
   JProductDetails_SubscriptionOfferDetails = Interface(JObject)
      ['{A11B0013-B111-4C01-9E01-000000000002}']
      Function getBasePlanId: JString; CDecl;
      Function getOfferId: JString; CDecl;
      Function getOfferToken: JString; CDecl;
      Function getPricingPhases: JProductDetails_PricingPhases; CDecl;
   End;
   TJProductDetails_SubscriptionOfferDetails = Class(
      TJavaGenericImport<JProductDetails_SubscriptionOfferDetailsClass, JProductDetails_SubscriptionOfferDetails>) End;

   JProductDetailsClass = Interface(JObjectClass)
      ['{A11B0014-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/ProductDetails')]
   JProductDetails = Interface(JObject)
      ['{A11B0014-B111-4C01-9E01-000000000002}']
      Function getProductId: JString; CDecl;
      Function getProductType: JString; CDecl;
      Function getTitle: JString; CDecl;
      Function getDescription: JString; CDecl;
      Function getName: JString; CDecl;
      Function getOneTimePurchaseOfferDetails: JProductDetails_OneTimePurchaseOfferDetails; CDecl;
      Function getSubscriptionOfferDetails: JList; CDecl;
   End;
   TJProductDetails = Class(TJavaGenericImport<JProductDetailsClass, JProductDetails>) End;

   {---- Purchase ----}
   JPurchaseClass = Interface(JObjectClass)
      ['{A11B0020-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/Purchase')]
   JPurchase = Interface(JObject)
      ['{A11B0020-B111-4C01-9E01-000000000002}']
      Function getProducts: JList; CDecl;
      Function getPurchaseToken: JString; CDecl;
      Function getOrderId: JString; CDecl;
      Function getPurchaseState: Integer; CDecl;
      Function getOriginalJson: JString; CDecl;
      Function getSignature: JString; CDecl;
      Function isAcknowledged: Boolean; CDecl;
      Function isAutoRenewing: Boolean; CDecl;
   End;
   TJPurchase = Class(TJavaGenericImport<JPurchaseClass, JPurchase>) End;

   {---- QueryProductDetailsParams.Product ----}
   JQueryProductDetailsParams_Product_BuilderClass = Interface(JObjectClass)
      ['{A11B0030-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/QueryProductDetailsParams$Product$Builder')]
   JQueryProductDetailsParams_Product_Builder = Interface(JObject)
      ['{A11B0030-B111-4C01-9E01-000000000002}']
      Function setProductId(productId: JString): JQueryProductDetailsParams_Product_Builder; CDecl;
      Function setProductType(productType: JString): JQueryProductDetailsParams_Product_Builder; CDecl;
      Function build: JQueryProductDetailsParams_Product; CDecl;
   End;
   TJQueryProductDetailsParams_Product_Builder = Class(
      TJavaGenericImport<JQueryProductDetailsParams_Product_BuilderClass, JQueryProductDetailsParams_Product_Builder>) End;

   JQueryProductDetailsParams_ProductClass = Interface(JObjectClass)
      ['{A11B0031-B111-4C01-9E01-000000000001}']
      Function newBuilder: JQueryProductDetailsParams_Product_Builder; CDecl;
   End;
   [JavaSignature('com/android/billingclient/api/QueryProductDetailsParams$Product')]
   JQueryProductDetailsParams_Product = Interface(JObject)
      ['{A11B0031-B111-4C01-9E01-000000000002}']
   End;
   TJQueryProductDetailsParams_Product = Class(
      TJavaGenericImport<JQueryProductDetailsParams_ProductClass, JQueryProductDetailsParams_Product>) End;

   JQueryProductDetailsParams_BuilderClass = Interface(JObjectClass)
      ['{A11B0032-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/QueryProductDetailsParams$Builder')]
   JQueryProductDetailsParams_Builder = Interface(JObject)
      ['{A11B0032-B111-4C01-9E01-000000000002}']
      Function setProductList(productList: JList): JQueryProductDetailsParams_Builder; CDecl;
      Function build: JQueryProductDetailsParams; CDecl;
   End;
   TJQueryProductDetailsParams_Builder = Class(
      TJavaGenericImport<JQueryProductDetailsParams_BuilderClass, JQueryProductDetailsParams_Builder>) End;

   JQueryProductDetailsParamsClass = Interface(JObjectClass)
      ['{A11B0033-B111-4C01-9E01-000000000001}']
      Function newBuilder: JQueryProductDetailsParams_Builder; CDecl;
   End;
   [JavaSignature('com/android/billingclient/api/QueryProductDetailsParams')]
   JQueryProductDetailsParams = Interface(JObject)
      ['{A11B0033-B111-4C01-9E01-000000000002}']
   End;
   TJQueryProductDetailsParams = Class(
      TJavaGenericImport<JQueryProductDetailsParamsClass, JQueryProductDetailsParams>) End;

   JProductDetailsResponseListenerClass = Interface(IJavaClass)
      ['{A11B0034-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/ProductDetailsResponseListener')]
   JProductDetailsResponseListener = Interface(IJavaInstance)
      ['{A11B0034-B111-4C01-9E01-000000000002}']
      Procedure onProductDetailsResponse(billingResult: JBillingResult; productDetailsList: JList); CDecl;
   End;
   TJProductDetailsResponseListener = Class(
      TJavaGenericImport<JProductDetailsResponseListenerClass, JProductDetailsResponseListener>) End;

   {---- QueryPurchasesParams ----}
   JQueryPurchasesParams_BuilderClass = Interface(JObjectClass)
      ['{A11B0040-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/QueryPurchasesParams$Builder')]
   JQueryPurchasesParams_Builder = Interface(JObject)
      ['{A11B0040-B111-4C01-9E01-000000000002}']
      Function setProductType(productType: JString): JQueryPurchasesParams_Builder; CDecl;
      Function build: JQueryPurchasesParams; CDecl;
   End;
   TJQueryPurchasesParams_Builder = Class(
      TJavaGenericImport<JQueryPurchasesParams_BuilderClass, JQueryPurchasesParams_Builder>) End;

   JQueryPurchasesParamsClass = Interface(JObjectClass)
      ['{A11B0041-B111-4C01-9E01-000000000001}']
      Function newBuilder: JQueryPurchasesParams_Builder; CDecl;
   End;
   [JavaSignature('com/android/billingclient/api/QueryPurchasesParams')]
   JQueryPurchasesParams = Interface(JObject)
      ['{A11B0041-B111-4C01-9E01-000000000002}']
   End;
   TJQueryPurchasesParams = Class(
      TJavaGenericImport<JQueryPurchasesParamsClass, JQueryPurchasesParams>) End;

   JPurchasesResponseListenerClass = Interface(IJavaClass)
      ['{A11B0042-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/PurchasesResponseListener')]
   JPurchasesResponseListener = Interface(IJavaInstance)
      ['{A11B0042-B111-4C01-9E01-000000000002}']
      Procedure onQueryPurchasesResponse(billingResult: JBillingResult; purchases: JList); CDecl;
   End;
   TJPurchasesResponseListener = Class(
      TJavaGenericImport<JPurchasesResponseListenerClass, JPurchasesResponseListener>) End;

   {---- BillingFlowParams ----}
   JBillingFlowParams_ProductDetailsParams_BuilderClass = Interface(JObjectClass)
      ['{A11B0050-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/BillingFlowParams$ProductDetailsParams$Builder')]
   JBillingFlowParams_ProductDetailsParams_Builder = Interface(JObject)
      ['{A11B0050-B111-4C01-9E01-000000000002}']
      Function setProductDetails(productDetails: JProductDetails): JBillingFlowParams_ProductDetailsParams_Builder; CDecl;
      Function setOfferToken(offerToken: JString): JBillingFlowParams_ProductDetailsParams_Builder; CDecl;
      Function build: JBillingFlowParams_ProductDetailsParams; CDecl;
   End;
   TJBillingFlowParams_ProductDetailsParams_Builder = Class(
      TJavaGenericImport<JBillingFlowParams_ProductDetailsParams_BuilderClass, JBillingFlowParams_ProductDetailsParams_Builder>) End;

   JBillingFlowParams_ProductDetailsParamsClass = Interface(JObjectClass)
      ['{A11B0051-B111-4C01-9E01-000000000001}']
      Function newBuilder: JBillingFlowParams_ProductDetailsParams_Builder; CDecl;
   End;
   [JavaSignature('com/android/billingclient/api/BillingFlowParams$ProductDetailsParams')]
   JBillingFlowParams_ProductDetailsParams = Interface(JObject)
      ['{A11B0051-B111-4C01-9E01-000000000002}']
   End;
   TJBillingFlowParams_ProductDetailsParams = Class(
      TJavaGenericImport<JBillingFlowParams_ProductDetailsParamsClass, JBillingFlowParams_ProductDetailsParams>) End;

   JBillingFlowParams_BuilderClass = Interface(JObjectClass)
      ['{A11B0052-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/BillingFlowParams$Builder')]
   JBillingFlowParams_Builder = Interface(JObject)
      ['{A11B0052-B111-4C01-9E01-000000000002}']
      Function setProductDetailsParamsList(productDetailsParamsList: JList): JBillingFlowParams_Builder; CDecl;
      Function setObfuscatedAccountId(obfuscatedAccountId: JString): JBillingFlowParams_Builder; CDecl;
      Function build: JBillingFlowParams; CDecl;
   End;
   TJBillingFlowParams_Builder = Class(
      TJavaGenericImport<JBillingFlowParams_BuilderClass, JBillingFlowParams_Builder>) End;

   JBillingFlowParamsClass = Interface(JObjectClass)
      ['{A11B0053-B111-4C01-9E01-000000000001}']
      Function newBuilder: JBillingFlowParams_Builder; CDecl;
   End;
   [JavaSignature('com/android/billingclient/api/BillingFlowParams')]
   JBillingFlowParams = Interface(JObject)
      ['{A11B0053-B111-4C01-9E01-000000000002}']
   End;
   TJBillingFlowParams = Class(TJavaGenericImport<JBillingFlowParamsClass, JBillingFlowParams>) End;

   {---- Consume / Acknowledge ----}
   JConsumeParams_BuilderClass = Interface(JObjectClass)
      ['{A11B0060-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/ConsumeParams$Builder')]
   JConsumeParams_Builder = Interface(JObject)
      ['{A11B0060-B111-4C01-9E01-000000000002}']
      Function setPurchaseToken(purchaseToken: JString): JConsumeParams_Builder; CDecl;
      Function build: JConsumeParams; CDecl;
   End;
   TJConsumeParams_Builder = Class(TJavaGenericImport<JConsumeParams_BuilderClass, JConsumeParams_Builder>) End;

   JConsumeParamsClass = Interface(JObjectClass)
      ['{A11B0061-B111-4C01-9E01-000000000001}']
      Function newBuilder: JConsumeParams_Builder; CDecl;
   End;
   [JavaSignature('com/android/billingclient/api/ConsumeParams')]
   JConsumeParams = Interface(JObject)
      ['{A11B0061-B111-4C01-9E01-000000000002}']
   End;
   TJConsumeParams = Class(TJavaGenericImport<JConsumeParamsClass, JConsumeParams>) End;

   JConsumeResponseListenerClass = Interface(IJavaClass)
      ['{A11B0062-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/ConsumeResponseListener')]
   JConsumeResponseListener = Interface(IJavaInstance)
      ['{A11B0062-B111-4C01-9E01-000000000002}']
      Procedure onConsumeResponse(billingResult: JBillingResult; purchaseToken: JString); CDecl;
   End;
   TJConsumeResponseListener = Class(
      TJavaGenericImport<JConsumeResponseListenerClass, JConsumeResponseListener>) End;

   JAcknowledgePurchaseParams_BuilderClass = Interface(JObjectClass)
      ['{A11B0063-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/AcknowledgePurchaseParams$Builder')]
   JAcknowledgePurchaseParams_Builder = Interface(JObject)
      ['{A11B0063-B111-4C01-9E01-000000000002}']
      Function setPurchaseToken(purchaseToken: JString): JAcknowledgePurchaseParams_Builder; CDecl;
      Function build: JAcknowledgePurchaseParams; CDecl;
   End;
   TJAcknowledgePurchaseParams_Builder = Class(
      TJavaGenericImport<JAcknowledgePurchaseParams_BuilderClass, JAcknowledgePurchaseParams_Builder>) End;

   JAcknowledgePurchaseParamsClass = Interface(JObjectClass)
      ['{A11B0064-B111-4C01-9E01-000000000001}']
      Function newBuilder: JAcknowledgePurchaseParams_Builder; CDecl;
   End;
   [JavaSignature('com/android/billingclient/api/AcknowledgePurchaseParams')]
   JAcknowledgePurchaseParams = Interface(JObject)
      ['{A11B0064-B111-4C01-9E01-000000000002}']
   End;
   TJAcknowledgePurchaseParams = Class(
      TJavaGenericImport<JAcknowledgePurchaseParamsClass, JAcknowledgePurchaseParams>) End;

   JAcknowledgePurchaseResponseListenerClass = Interface(IJavaClass)
      ['{A11B0065-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/AcknowledgePurchaseResponseListener')]
   JAcknowledgePurchaseResponseListener = Interface(IJavaInstance)
      ['{A11B0065-B111-4C01-9E01-000000000002}']
      Procedure onAcknowledgePurchaseResponse(billingResult: JBillingResult); CDecl;
   End;
   TJAcknowledgePurchaseResponseListener = Class(
      TJavaGenericImport<JAcknowledgePurchaseResponseListenerClass, JAcknowledgePurchaseResponseListener>) End;

   {---- BillingClient ----}
   JBillingClient_BuilderClass = Interface(JObjectClass)
      ['{A11B0070-B111-4C01-9E01-000000000001}']
   End;
   [JavaSignature('com/android/billingclient/api/BillingClient$Builder')]
   JBillingClient_Builder = Interface(JObject)
      ['{A11B0070-B111-4C01-9E01-000000000002}']
      Function setListener(listener: JPurchasesUpdatedListener): JBillingClient_Builder; CDecl;
      Function enablePendingPurchases: JBillingClient_Builder; CDecl;
      Function build: JBillingClient; CDecl;
   End;
   TJBillingClient_Builder = Class(TJavaGenericImport<JBillingClient_BuilderClass, JBillingClient_Builder>) End;

   JBillingClientClass = Interface(JObjectClass)
      ['{A11B0071-B111-4C01-9E01-000000000001}']
      Function newBuilder(context: JContext): JBillingClient_Builder; CDecl;
      {class const strings via fields — use literal 'inapp'/'subs' in Delphi }
   End;
   [JavaSignature('com/android/billingclient/api/BillingClient')]
   JBillingClient = Interface(JObject)
      ['{A11B0071-B111-4C01-9E01-000000000002}']
      Procedure startConnection(listener: JBillingClientStateListener); CDecl;
      Procedure endConnection; CDecl;
      Function isReady: Boolean; CDecl;
      Procedure queryProductDetailsAsync(params: JQueryProductDetailsParams; listener: JProductDetailsResponseListener); CDecl;
      Function launchBillingFlow(activity: JActivity; params: JBillingFlowParams): JBillingResult; CDecl;
      Procedure queryPurchasesAsync(params: JQueryPurchasesParams; listener: JPurchasesResponseListener); CDecl;
      Procedure consumeAsync(params: JConsumeParams; listener: JConsumeResponseListener); CDecl;
      Procedure acknowledgePurchase(params: JAcknowledgePurchaseParams; listener: JAcknowledgePurchaseResponseListener); CDecl;
   End;
   TJBillingClient = Class(TJavaGenericImport<JBillingClientClass, JBillingClient>) End;

Const
   BILLING_RESPONSE_OK            = 0;
   BILLING_RESPONSE_USER_CANCELED = 1;
   PURCHASE_STATE_UNSPECIFIED     = 0;
   PURCHASE_STATE_PURCHASED       = 1;
   PURCHASE_STATE_PENDING         = 2;
   PRODUCT_TYPE_INAPP             = 'inapp';
   PRODUCT_TYPE_SUBS              = 'subs';

{$ENDIF}

Implementation

End.
