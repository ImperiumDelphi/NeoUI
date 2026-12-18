Unit NeoUI.Billing;

Interface

Uses
   System.Classes;

Type
   TNeoStoreProductKind = (spkConsumable, spkNonConsumable, spkSubscription);

   TNeoStorePurchaseState = (
      spsUnknown,
      spsPurchased,
      spsPending,
      spsCanceled,
      spsFailed
   );

   TNeoStorePlatform = (sspUnknown, sspAndroid, sspIOS, sspWindows);

   TNeoStoreProduct = Record
      ProductId          : String;
      Title              : String;
      Description        : String;
      FormattedPrice     : String;
      CurrencyCode       : String;
      PriceMicros        : Int64;
      Kind               : TNeoStoreProductKind;
      BasePlanId         : String;
      OfferId            : String;
      OfferToken         : String;
      SubscriptionPeriod : String;
   End;

   TNeoStorePurchase = Record
      ProductId       : String;
      Kind            : TNeoStoreProductKind;
      PurchaseToken   : String;
      TransactionId   : String;
      OrderId         : String;
      JwsPayload      : String;
      PurchaseState   : TNeoStorePurchaseState;
      IsAutoRenewing  : Boolean;
      ExpiryAt        : TDateTime;
      Platform        : TNeoStorePlatform;
      RawPayload      : String;
      Acknowledged    : Boolean;
   End;

   TNeoStoreProductsProc     = Reference To Procedure(Const aProducts: TArray<TNeoStoreProduct>);
   TNeoStorePurchaseProc     = Reference To Procedure(Const aPurchase: TNeoStorePurchase);
   TNeoStoreEntitlementsProc = Reference To Procedure(Const aItems: TArray<TNeoStorePurchase>);
   TNeoStoreErrorProc        = Reference To Procedure(Const aMessage: String);

   INeoNativeBilling = Interface
      ['{B7E4A91C-3D52-4F8E-9C01-6A2B8D4E5F70}']
      Function ProductIds(Const aIds: TArray<String>): INeoNativeBilling;
      Function ObfuscatedAccountId(Const aAccountId: String): INeoNativeBilling;
      Function OnProducts(Const aProc: TNeoStoreProductsProc): INeoNativeBilling;
      Function OnPurchased(Const aProc: TNeoStorePurchaseProc): INeoNativeBilling;
      Function OnRenewed(Const aProc: TNeoStorePurchaseProc): INeoNativeBilling;
      Function OnEntitlements(Const aProc: TNeoStoreEntitlementsProc): INeoNativeBilling;
      Function OnError(Const aProc: TNeoStoreErrorProc): INeoNativeBilling;

      Procedure QueryProducts;
      Procedure Purchase(Const aProductId: String);
      Procedure QueryEntitlements;
      Procedure Restore;
      Procedure Consume(Const aPurchase: TNeoStorePurchase);
      Procedure Acknowledge(Const aPurchase: TNeoStorePurchase);
   End;

   TNeoNativeBillingBase = Class(TInterfacedObject, INeoNativeBilling)
   Protected
      FProductIds          : TArray<String>;
      FObfuscatedAccountId : String;
      FOnProducts          : TNeoStoreProductsProc;
      FOnPurchased         : TNeoStorePurchaseProc;
      FOnRenewed           : TNeoStorePurchaseProc;
      FOnEntitlements      : TNeoStoreEntitlementsProc;
      FOnError             : TNeoStoreErrorProc;
      FCachedProducts      : TArray<TNeoStoreProduct>;

      Procedure DoProducts(Const aProducts: TArray<TNeoStoreProduct>);
      Procedure DoPurchased(Const aPurchase: TNeoStorePurchase);
      Procedure DoRenewed(Const aPurchase: TNeoStorePurchase);
      Procedure DoEntitlements(Const aItems: TArray<TNeoStorePurchase>);
      Procedure DoError(Const aMessage: String);

      Function FindCachedProduct(Const aProductId: String; Out aProduct: TNeoStoreProduct): Boolean;
      Function EmptyPurchase: TNeoStorePurchase;
   Public
      Function ProductIds(Const aIds: TArray<String>): INeoNativeBilling;
      Function ObfuscatedAccountId(Const aAccountId: String): INeoNativeBilling;
      Function OnProducts(Const aProc: TNeoStoreProductsProc): INeoNativeBilling;
      Function OnPurchased(Const aProc: TNeoStorePurchaseProc): INeoNativeBilling;
      Function OnRenewed(Const aProc: TNeoStorePurchaseProc): INeoNativeBilling;
      Function OnEntitlements(Const aProc: TNeoStoreEntitlementsProc): INeoNativeBilling;
      Function OnError(Const aProc: TNeoStoreErrorProc): INeoNativeBilling;

      Procedure QueryProducts; Virtual; Abstract;
      Procedure Purchase(Const aProductId: String); Virtual; Abstract;
      Procedure QueryEntitlements; Virtual; Abstract;
      Procedure Restore; Virtual; Abstract;
      Procedure Consume(Const aPurchase: TNeoStorePurchase); Virtual; Abstract;
      Procedure Acknowledge(Const aPurchase: TNeoStorePurchase); Virtual; Abstract;
   End;

   TNeoBillingFactory = Class
   Public
      Class Function CreateBilling: INeoNativeBilling;
   End;

Var
   GActiveBilling: INeoNativeBilling;

Implementation

Uses
{$IFDEF ANDROID}
   NeoUI.Billing.Android,
{$ENDIF}
{$IFDEF IOS}
   NeoUI.Billing.iOS,
{$ENDIF}
{$IFDEF MSWINDOWS}
   NeoUI.Billing.Windows,
{$ENDIF}
   System.SysUtils;

{ TNeoNativeBillingBase }

Function TNeoNativeBillingBase.ProductIds(Const aIds: TArray<String>): INeoNativeBilling;
Begin
FProductIds := Copy(aIds);
Result := Self;
End;

Function TNeoNativeBillingBase.ObfuscatedAccountId(Const aAccountId: String): INeoNativeBilling;
Begin
FObfuscatedAccountId := aAccountId;
Result := Self;
End;

Function TNeoNativeBillingBase.OnProducts(Const aProc: TNeoStoreProductsProc): INeoNativeBilling;
Begin
FOnProducts := aProc;
Result := Self;
End;

Function TNeoNativeBillingBase.OnPurchased(Const aProc: TNeoStorePurchaseProc): INeoNativeBilling;
Begin
FOnPurchased := aProc;
Result := Self;
End;

Function TNeoNativeBillingBase.OnRenewed(Const aProc: TNeoStorePurchaseProc): INeoNativeBilling;
Begin
FOnRenewed := aProc;
Result := Self;
End;

Function TNeoNativeBillingBase.OnEntitlements(Const aProc: TNeoStoreEntitlementsProc): INeoNativeBilling;
Begin
FOnEntitlements := aProc;
Result := Self;
End;

Function TNeoNativeBillingBase.OnError(Const aProc: TNeoStoreErrorProc): INeoNativeBilling;
Begin
FOnError := aProc;
Result := Self;
End;

Procedure TNeoNativeBillingBase.DoProducts(Const aProducts: TArray<TNeoStoreProduct>);
Begin
FCachedProducts := Copy(aProducts);
If Assigned(FOnProducts) Then
   FOnProducts(aProducts);
End;

Procedure TNeoNativeBillingBase.DoPurchased(Const aPurchase: TNeoStorePurchase);
Begin
If Assigned(FOnPurchased) Then
   FOnPurchased(aPurchase);
End;

Procedure TNeoNativeBillingBase.DoRenewed(Const aPurchase: TNeoStorePurchase);
Begin
If Assigned(FOnRenewed) Then
   FOnRenewed(aPurchase);
End;

Procedure TNeoNativeBillingBase.DoEntitlements(Const aItems: TArray<TNeoStorePurchase>);
Begin
If Assigned(FOnEntitlements) Then
   FOnEntitlements(aItems);
End;

Procedure TNeoNativeBillingBase.DoError(Const aMessage: String);
Begin
If Assigned(FOnError) Then
   FOnError(aMessage);
End;

Function TNeoNativeBillingBase.FindCachedProduct(
   Const aProductId: String;
   Out aProduct: TNeoStoreProduct): Boolean;
Var
   I: Integer;
Begin
Result := False;
aProduct := Default(TNeoStoreProduct);
For I := 0 To High(FCachedProducts) Do
   If SameText(FCachedProducts[I].ProductId, aProductId) Then
      Begin
      aProduct := FCachedProducts[I];
      Exit(True);
      End;
End;

Function TNeoNativeBillingBase.EmptyPurchase: TNeoStorePurchase;
Begin
Result := Default(TNeoStorePurchase);
Result.PurchaseState := spsUnknown;
Result.Platform      := sspUnknown;
End;

{ TNeoBillingFactory }

Class Function TNeoBillingFactory.CreateBilling: INeoNativeBilling;
Begin
{$IFDEF ANDROID}
Result := TNeoNativeBillingAndroid.Create;
{$ENDIF}
{$IFDEF IOS}
Result := TNeoNativeBillingIOS.Create;
{$ENDIF}
{$IFDEF MSWINDOWS}
Result := TNeoNativeBillingWindows.Create;
{$ENDIF}
{$IFNDEF ANDROID}{$IFNDEF IOS}{$IFNDEF MSWINDOWS}
Result := Nil;
{$ENDIF}{$ENDIF}{$ENDIF}

GActiveBilling := Result;
End;

End.
