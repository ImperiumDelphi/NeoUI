Unit NeoUI.Billing.Windows;

Interface

{$IFDEF MSWINDOWS}
Uses
   System.SysUtils,
   System.Classes,
   System.DateUtils,
   System.Generics.Collections,
   NeoUI.Billing;

Type
   TNeoNativeBillingWindows = Class(TNeoNativeBillingBase)
   Private
      FFakeEntitlements : TList<TNeoStorePurchase>;
      Function MakeFakeProducts: TArray<TNeoStoreProduct>;
      Function NewToken(Const aPrefix: String): String;
   Public
      Constructor Create;
      Destructor Destroy; Override;
      Procedure QueryProducts; Override;
      Procedure Purchase(Const aProductId: String); Override;
      Procedure QueryEntitlements; Override;
      Procedure Restore; Override;
      Procedure Consume(Const aPurchase: TNeoStorePurchase); Override;
      Procedure Acknowledge(Const aPurchase: TNeoStorePurchase); Override;
      { Simula renovação mensal no desktop (debug). }
      Procedure SimulateRenewal(Const aProductId: String = 'sub_monthly');
   End;
{$ENDIF}

Implementation

{$IFDEF MSWINDOWS}

Uses
   System.Threading,
   System.Hash,
   System.StrUtils;

{ TNeoNativeBillingWindows }

Constructor TNeoNativeBillingWindows.Create;
Begin
Inherited Create;
FFakeEntitlements := TList<TNeoStorePurchase>.Create;
End;

Destructor TNeoNativeBillingWindows.Destroy;
Begin
FFakeEntitlements.Free;
Inherited;
End;

Function TNeoNativeBillingWindows.NewToken(Const aPrefix: String): String;
Begin
Result := aPrefix + '-' +
   THashMD5.GetHashString(FormatDateTime('yyyymmddhhnnsszzz', Now) + IntToStr(Random(MaxInt)));
End;

Function TNeoNativeBillingWindows.MakeFakeProducts: TArray<TNeoStoreProduct>;
Var
   LIds   : TArray<String>;
   LList  : TList<TNeoStoreProduct>;
   LId    : String;
   LProd  : TNeoStoreProduct;
Begin
If Length(FProductIds) > 0 Then
   LIds := FProductIds
Else
   LIds := TArray<String>.Create('credits_15', 'credits_50', 'credits_100', 'sub_monthly');

LList := TList<TNeoStoreProduct>.Create;
Try
   For LId In LIds Do
      Begin
      LProd := Default(TNeoStoreProduct);
      LProd.ProductId := LId;
      If StartsText('sub_', LId) Or ContainsText(LId, 'subscription') Or ContainsText(LId, 'sub_') Then
         Begin
         LProd.Kind               := spkSubscription;
         LProd.Title              := 'Assinatura mensal (fake)';
         LProd.Description        := 'Mais créditos por real — stub Windows';
         LProd.FormattedPrice     := 'R$ 29,90';
         LProd.CurrencyCode       := 'BRL';
         LProd.PriceMicros        := 29900000;
         LProd.BasePlanId         := 'monthly';
         LProd.OfferId            := 'default';
         LProd.OfferToken         := 'fake-offer-token';
         LProd.SubscriptionPeriod := 'P1M';
         End
      Else If SameText(LId, 'credits_15') Then
         Begin
         LProd.Kind           := spkConsumable;
         LProd.Title          := '15 créditos (fake)';
         LProd.Description    := 'Pacote avulso';
         LProd.FormattedPrice := 'R$ 17,65';
         LProd.CurrencyCode   := 'BRL';
         LProd.PriceMicros    := 17650000;
         End
      Else If SameText(LId, 'credits_50') Then
         Begin
         LProd.Kind           := spkConsumable;
         LProd.Title          := '50 créditos (fake)';
         LProd.Description    := 'Pacote avulso';
         LProd.FormattedPrice := 'R$ 49,90';
         LProd.CurrencyCode   := 'BRL';
         LProd.PriceMicros    := 49900000;
         End
      Else If SameText(LId, 'credits_100') Then
         Begin
         LProd.Kind           := spkConsumable;
         LProd.Title          := '100 créditos (fake)';
         LProd.Description    := 'Pacote avulso';
         LProd.FormattedPrice := 'R$ 89,90';
         LProd.CurrencyCode   := 'BRL';
         LProd.PriceMicros    := 89900000;
         End
      Else
         Begin
         LProd.Kind           := spkConsumable;
         LProd.Title          := LId + ' (fake)';
         LProd.Description    := 'Produto stub Windows';
         LProd.FormattedPrice := 'R$ 9,90';
         LProd.CurrencyCode   := 'BRL';
         LProd.PriceMicros    := 9900000;
         End;
      LList.Add(LProd);
      End;
   Result := LList.ToArray;
Finally
   LList.Free;
   End;
End;

Procedure TNeoNativeBillingWindows.QueryProducts;
Begin
GActiveBilling := Self;
TTask.Run(
   Procedure
   Var
      LProducts: TArray<TNeoStoreProduct>;
   Begin
   Sleep(150);
   LProducts := MakeFakeProducts;
   TThread.Queue(Nil,
      Procedure
      Begin
      DoProducts(LProducts);
      End);
   End);
End;

Procedure TNeoNativeBillingWindows.Purchase(Const aProductId: String);
Begin
GActiveBilling := Self;
TTask.Run(
   Procedure
   Var
      LCached  : TNeoStoreProduct;
      LBuy     : TNeoStorePurchase;
      LFound   : Boolean;
      LProducts: TArray<TNeoStoreProduct>;
   Begin
   Sleep(200);
   LFound := FindCachedProduct(aProductId, LCached);
   If Not LFound Then
      Begin
      LProducts := MakeFakeProducts;
      TThread.Synchronize(Nil,
         Procedure
         Begin
         FCachedProducts := Copy(LProducts);
         End);
      LFound := FindCachedProduct(aProductId, LCached);
      End;

   If Not LFound Then
      Begin
      TThread.Queue(Nil,
         Procedure
         Begin
         DoError('Produto não encontrado: ' + aProductId);
         End);
      Exit;
      End;

   LBuy                := EmptyPurchase;
   LBuy.ProductId      := LCached.ProductId;
   LBuy.Kind           := LCached.Kind;
   LBuy.PurchaseToken  := NewToken('win-token');
   LBuy.TransactionId  := NewToken('win-tx');
   LBuy.OrderId        := NewToken('win-order');
   LBuy.PurchaseState  := spsPurchased;
   LBuy.Platform       := sspWindows;
   LBuy.Acknowledged   := False;
   LBuy.IsAutoRenewing := LCached.Kind = spkSubscription;
   If LBuy.IsAutoRenewing Then
      LBuy.ExpiryAt := IncMonth(Now, 1);
   LBuy.RawPayload :=
      '{"platform":"windows","productId":"' + LBuy.ProductId +
      '","purchaseToken":"' + LBuy.PurchaseToken +
      '","kind":' + IntToStr(Ord(LBuy.Kind)) + '}';

   TThread.Queue(Nil,
      Procedure
      Begin
      If LBuy.Kind = spkSubscription Then
         FFakeEntitlements.Add(LBuy);
      DoPurchased(LBuy);
      End);
   End);
End;

Procedure TNeoNativeBillingWindows.QueryEntitlements;
Begin
GActiveBilling := Self;
TThread.Queue(Nil,
   Procedure
   Begin
   DoEntitlements(FFakeEntitlements.ToArray);
   End);
End;

Procedure TNeoNativeBillingWindows.Restore;
Begin
QueryEntitlements;
End;

Procedure TNeoNativeBillingWindows.Consume(Const aPurchase: TNeoStorePurchase);
Begin
GActiveBilling := Self;
If aPurchase.Kind = spkSubscription Then
   Begin
   DoError('Consume não se aplica a assinaturas; use Acknowledge.');
   Exit;
   End;
{ Stub: nada a consumir na loja fake. }
End;

Procedure TNeoNativeBillingWindows.Acknowledge(Const aPurchase: TNeoStorePurchase);
Var
   I: Integer;
   LItem: TNeoStorePurchase;
Begin
GActiveBilling := Self;
For I := 0 To FFakeEntitlements.Count - 1 Do
   If SameText(FFakeEntitlements[I].PurchaseToken, aPurchase.PurchaseToken) Then
      Begin
      LItem := FFakeEntitlements[I];
      LItem.Acknowledged := True;
      FFakeEntitlements[I] := LItem;
      Exit;
      End;
End;

Procedure TNeoNativeBillingWindows.SimulateRenewal(Const aProductId: String);
Var
   LBuy: TNeoStorePurchase;
   I: Integer;
   LBase: TNeoStorePurchase;
   LFound: Boolean;
Begin
GActiveBilling := Self;
LFound := False;
LBase := EmptyPurchase;
For I := 0 To FFakeEntitlements.Count - 1 Do
   If SameText(FFakeEntitlements[I].ProductId, aProductId) Then
      Begin
      LBase  := FFakeEntitlements[I];
      LFound := True;
      Break;
      End;

If Not LFound Then
   Begin
   DoError('Nenhuma assinatura fake ativa para renovar: ' + aProductId);
   Exit;
   End;

LBuy                := LBase;
LBuy.PurchaseToken  := NewToken('win-renew');
LBuy.TransactionId  := NewToken('win-tx-renew');
LBuy.OrderId        := NewToken('win-order-renew');
LBuy.PurchaseState  := spsPurchased;
LBuy.ExpiryAt       := IncMonth(Now, 1);
LBuy.Acknowledged   := False;
LBuy.RawPayload     :=
   '{"platform":"windows","event":"renewed","productId":"' + LBuy.ProductId +
   '","purchaseToken":"' + LBuy.PurchaseToken + '"}';

FFakeEntitlements.Clear;
FFakeEntitlements.Add(LBuy);
DoRenewed(LBuy);
End;

{$ENDIF}

End.
