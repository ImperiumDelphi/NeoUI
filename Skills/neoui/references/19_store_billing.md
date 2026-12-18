# Store Billing (Google Play / App Store)

O NeoUI expõe compras in-app e assinaturas via `NeoUI.Billing.pas`, no mesmo padrão do Auth: factory fluente, base compartilhada e unidades por plataforma.

> Fonte de verdade: `NeoUI.Billing.pas` (`INeoNativeBilling`, `TNeoBillingFactory`).

## 1. Modelo mental (créditos)

| Tipo | Exemplo | Na loja | No seu servidor |
|------|---------|---------|-----------------|
| **Consumível** | pacote `credits_15` | compra avulsa | credita N créditos uma vez |
| **Assinatura** | `sub_monthly` | cobrança recorrente | credita lote **a cada ciclo** (mais créditos/R$ que o avulso) |

A loja **não** conhece “créditos”. O mapping `productId → créditos` e o bônus da assinatura são regra do app/CGI.

## 2. Uso fluente

```pascal
uses NeoUI.Billing;

var
  FBilling: INeoNativeBilling;

procedure AbrirLojaDeCreditos;
begin
  FBilling := TNeoBillingFactory.CreateBilling
    .ProductIds(['credits_15', 'credits_50', 'sub_monthly'])
    .ObfuscatedAccountId(HashDoEmailDoUsuario) // Google: amarra compra ↔ conta
    .OnProducts(
      procedure(const aProducts: TArray<TNeoStoreProduct>)
      begin
        // popular UI com Title / FormattedPrice / Kind
      end)
    .OnPurchased(
      procedure(const aPurchase: TNeoStorePurchase)
      begin
        // 1) POST aPurchase.RawPayload / PurchaseToken ao CGI
        // 2) se OK: Consume (pack) ou Acknowledge (assinatura)
        if aPurchase.Kind = spkSubscription then
          FBilling.Acknowledge(aPurchase)
        else
          FBilling.Consume(aPurchase);
      end)
    .OnRenewed(
      procedure(const aPurchase: TNeoStorePurchase)
      begin
        // ciclo de assinatura detectado no device → CGI credita de novo
        FBilling.Acknowledge(aPurchase);
      end)
    .OnEntitlements(
      procedure(const aItems: TArray<TNeoStorePurchase>)
      begin
        // assinaturas / compras pendentes
      end)
    .OnError(
      procedure(const aMessage: String)
      begin
        // toast / dialog
      end);

  FBilling.QueryProducts;
end;

procedure Comprar(const aProductId: String);
begin
  FBilling.Purchase(aProductId);
end;
```

Guarde `FBilling` (`INeoNativeBilling`) enquanto a sessão de loja estiver ativa — callbacks assíncronos usam `GActiveBilling`.

## 3. API

| Método | Função |
|--------|--------|
| `ProductIds` | IDs cadastrados nas consoles (Google/Apple) |
| `ObfuscatedAccountId` | hash estável do usuário (Play Billing / `applicationUsername` iOS) |
| `QueryProducts` | carrega preços/títulos da loja |
| `Purchase` | abre UI nativa da loja |
| `QueryEntitlements` / `Restore` | compras/assinaturas ativas ou pendentes |
| `Consume` | consumível Google (`consumeAsync`) / finish iOS |
| `Acknowledge` | assinatura Google (`acknowledgePurchase`) / finish iOS |

Tipos: `TNeoStoreProduct`, `TNeoStorePurchase` (`PurchaseToken`, `TransactionId`, `JwsPayload`/`RawPayload`, `Kind`, `IsAutoRenewing`, …).

## 4. Plataformas

| Plataforma | Unidade | Comportamento |
|------------|---------|---------------|
| **Windows** | `NeoUI.Billing.Windows` | Stub: produtos fake + compra fake. `TNeoNativeBillingWindows(FBilling).SimulateRenewal` para testar renovação no desktop. |
| **Android** | `NeoUI.Billing.Android` + `Androidapi.JNI.Billing` | Play Billing Library 6+/7+ (`ProductDetails`, INAPP + SUBS, offer token). |
| **iOS** | `NeoUI.Billing.iOS` | StoreKit via `SKPaymentQueue` / `SKProductsRequest` (RTL). Receipt em Base64 no `RawPayload`. |

### Android — dependência

Inclua o AAR/JAR do Billing no projeto Android (ex.: `billing-7.1.1`). Sem o JAR, o JNI falha em runtime.

### iOS — Capability

Ative **In-App Purchase** no App ID / entitlements.

## 5. Fluxo recomendado (app + servidor)

```
Purchase → OnPurchased → CGI valida token/receipt → credita saldo → Consume/Acknowledge
```

Assinatura com app fechado: configure **webhooks** (fora do NeoUI):

- **Google:** Real-time developer notifications (RTDN) → Pub/Sub → CGI  
- **Apple:** App Store Server Notifications V2 → URL HTTPS do CGI  

Sem webhook, a renovação só aparece quando o app chama `QueryEntitlements` / observa a fila.

## 6. Checklist das consoles

1. Criar consumíveis (`credits_*`) e assinatura (`sub_monthly` + base plan / subscription group).
2. Alinhar product IDs (ou mapa Google↔Apple no app).
3. Contas sandbox (License testers / Sandbox Apple ID).
4. Definir no CGI a tabela créditos/R$ (assinatura com razão melhor).
5. (Produção) RTDN + ASN V2 para creditar renovação offline.

## 7. Arquivos

```
NeoUI.Billing.pas
NeoUI.Billing.Android.pas
NeoUI.Billing.iOS.pas
NeoUI.Billing.Windows.pas
Androidapi.JNI.Billing.pas
```
