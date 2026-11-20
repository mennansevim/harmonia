// Satın alma doğrulama (PAY-02, Rotori `verify-subscription` uyarlaması).
// Uygulama bir satın almayı tamamladığında veya "geri yükle" dendiğinde:
//
//   POST /verify-subscription   Authorization: Bearer <kullanıcı JWT>
//     iOS:     {"transactionId": "<StoreKit işlem kimliği>"}
//     Android: {"platform": "android", "purchaseToken": "<token>",
//               "productId": "premium"}            (productId isteğe bağlı)
//   200 {isPremium, productId, status, expiresAt, autoRenew, environment}
//   hata {error: "<kod>"} — kod/durum tablosu: supabase/IAP_SETUP.md.
//
// İstemci yalnız opak bir kimlik gönderir; ürün, durum, bitiş, ortam mağazanın
// API'sinden bizim tarafımızdan çekilir. Yetki tablosuna yazan tek istemci
// yolu budur ve service_role ile yazar. `platform` alanı olmayan gövde Apple
// yolundan gider.
//
// Sahiplik: satın almada Supabase kullanıcı kimliği `applicationUserName`
// olarak verilmelidir (iOS → `appAccountToken`, Android →
// `obfuscatedExternalAccountId`). Kural `subscription_ownership.ts`'te.

import {
  AppStoreConfigError,
  AppStoreLookupError,
  type SubscriptionSnapshot,
  validateSnapshot,
} from "./app_store.ts";
import {
  PlayStoreConfigError,
  PlayStoreLookupError,
  type PlaySubscriptionSnapshot,
  validatePlaySnapshot,
} from "./play_store.ts";
import { canClaimSubscription } from "./subscription_ownership.ts";

export interface SubscriptionRow {
  user_id: string;
  store: "app_store" | "play_store";
  original_transaction_id: string;
  latest_transaction_id: string;
  product_id: string;
  status: string;
  expires_at: string | null;
  purchased_at: string | null;
  auto_renew: boolean;
  environment: string;
  raw_payload: Record<string, unknown>;
}

/// Veritabanı işlemleri. Hata fırlatan her çağrı 500 `storage_failed` olur.
export interface SubscriptionStore {
  /// original_transaction_id satırının sahibi; satır yoksa null.
  ownerOf(originalTransactionId: string): Promise<string | null>;
  /// Kullanıcı hâlâ var mı. Belirsiz hata → null (abonelik devredilmez).
  accountExists(userId: string): Promise<boolean | null>;
  /// Permanent Play refund/chargeback tombstone; survives account deletion.
  isPlayVoided(purchaseToken: string): Promise<boolean>;
  /// Deployment-wide entitlement environment. Production is the migration
  /// default; a dedicated sandbox project must opt in explicitly.
  isEnvironmentAllowed(environment: string): Promise<boolean>;
  /// Returns the persisted state. A database trigger may force a raced voided
  /// Play token to `revoked`, so callers must not trust the fetched snapshot.
  upsert(row: SubscriptionRow): Promise<{
    status: string;
    autoRenew: boolean;
  }>;
  /// Aynı kullanıcının eski Play satırını `upgraded` yapar (plan değişimi).
  markPlayUpgraded(purchaseToken: string, userId: string): Promise<void>;
}

export interface VerifyDeps {
  verifyUser(jwt: string): Promise<string | null>;
  /// `account_consent_ok(user)`: 18+ by declared birth year or a parent
  /// confirmed (CONSENT-01). Throwing → 500 storage_failed (fail closed).
  consentOk(userId: string): Promise<boolean>;
  fetchApple(transactionId: string): Promise<SubscriptionSnapshot>;
  fetchPlay(purchaseToken: string): Promise<PlaySubscriptionSnapshot>;
  acknowledgePlay(snapshot: PlaySubscriptionSnapshot): Promise<boolean>;
  store: SubscriptionStore;
}

interface VerifyRequest {
  transactionId?: unknown;
  platform?: unknown;
  purchaseToken?: unknown;
  productId?: unknown;
}

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers":
    "Authorization, Content-Type, apikey, x-client-info",
  "Access-Control-Max-Age": "86400",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

const text = (v: unknown) => typeof v === "string" ? v.trim() : "";

class StorageError extends Error {}

async function storage<T>(label: string, work: () => Promise<T>): Promise<T> {
  try {
    return await work();
  } catch (error) {
    console.error(label, error instanceof Error ? error.message : error);
    throw new StorageError(label);
  }
}

export function createVerifySubscriptionHandler(deps: VerifyDeps) {
  /// Token sahibi hesap hâlâ var mı. Token yoksa veya çağıransa true.
  async function tokenOwnerExists(
    tokenOwner: string | null,
    callerId: string,
  ): Promise<boolean | null> {
    if (!tokenOwner || tokenOwner === callerId.toLowerCase()) return true;
    return await storage(
      "token_owner_lookup_failed",
      () => deps.store.accountExists(tokenOwner),
    );
  }

  /// Sahiplik kontrolü; izin yoksa hata cevabı, varsa null.
  async function checkOwnership(
    userId: string,
    originalId: string,
    accountToken: string | null,
    requireAccountToken: boolean,
  ): Promise<Response | null> {
    const existingOwner = await storage(
      "subscription_lookup_failed",
      () => deps.store.ownerOf(originalId),
    );
    const tokenOwner = accountToken?.trim().toLowerCase() || null;
    if (
      !tokenOwner && requireAccountToken &&
      existingOwner?.toLowerCase() !== userId.toLowerCase()
    ) {
      // Apple işlem kimliği tahmin edilebilir: token'sız işlem ilk talep
      // edene bağlanmaz (uygulama dışı teklif kodu vb.).
      return json({ error: "transaction_missing_account_token" }, 403);
    }
    const exists = await tokenOwnerExists(tokenOwner, userId);
    if (exists === null) return json({ error: "storage_failed" }, 500);
    const allowed = canClaimSubscription({
      callerId: userId,
      tokenOwner,
      existingOwner,
      tokenOwnerExists: exists,
      requireAccountToken,
    });
    if (!allowed) {
      return json({ error: "transaction_belongs_to_another_account" }, 403);
    }
    if (tokenOwner && !exists) {
      console.log("subscription_transferred_from_deleted_account");
    }
    return null;
  }

  async function verifyApple(
    userId: string,
    payload: VerifyRequest,
  ): Promise<Response> {
    const transactionId = text(payload.transactionId);
    if (!transactionId) {
      return json({ error: "transaction_id_required" }, 400);
    }

    let snapshot: SubscriptionSnapshot;
    try {
      snapshot = await deps.fetchApple(transactionId);
    } catch (error) {
      if (error instanceof AppStoreConfigError) {
        console.error("apple_config_missing", error.message);
        return json({ error: "store_not_configured" }, 503);
      }
      if (error instanceof AppStoreLookupError) {
        // 404: işlem Apple'da yok. Apple'ın HTTP durumu koda eklenir
        // (_apple_401 = anahtar/izin, _apple_404 = işlem bulunamadı).
        console.error("apple_lookup_failed", error.message);
        return json(
          { error: `verification_failed_apple_${error.status}` },
          error.status === 404 ? 404 : 502,
        );
      }
      console.error("apple_unexpected", error);
      const kind = error instanceof DOMException || error instanceof TypeError
        ? "key"
        : "unexpected";
      return json({ error: `verification_failed_${kind}` }, 502);
    }

    // Bundle/ürün/ortam beyaz listesi — sahiplikten ve yazımdan ÖNCE.
    const validation = validateSnapshot(snapshot);
    if (!validation.ok) {
      console.error("subscription_rejected", validation.reason, {
        bundleId: snapshot.bundleId,
        productId: snapshot.productId,
        environment: snapshot.environment,
      });
      return json({ error: validation.reason ?? "rejected" }, 403);
    }
    const environmentAllowed = await storage(
      "subscription_environment_lookup_failed",
      () => deps.store.isEnvironmentAllowed(snapshot.environment),
    );
    if (!environmentAllowed) {
      return json({ error: "environment_not_enabled" }, 403);
    }

    const denied = await checkOwnership(
      userId,
      snapshot.originalTransactionId,
      snapshot.appAccountToken,
      true,
    );
    if (denied) return denied;

    const persisted = await storage(
      "subscription_upsert_failed",
      () =>
        deps.store.upsert({
          user_id: userId,
          store: "app_store",
          original_transaction_id: snapshot.originalTransactionId,
          latest_transaction_id: snapshot.latestTransactionId,
          product_id: snapshot.productId,
          status: snapshot.status,
          expires_at: snapshot.expiresAt,
          purchased_at: snapshot.purchasedAt,
          auto_renew: snapshot.autoRenew,
          environment: snapshot.environment,
          raw_payload: snapshot.raw,
        }),
    );

    return json(result({
      ...snapshot,
      status: persisted.status,
      autoRenew: persisted.autoRenew,
    }));
  }

  async function verifyPlay(
    userId: string,
    payload: VerifyRequest,
  ): Promise<Response> {
    const purchaseToken = text(payload.purchaseToken);
    if (!purchaseToken) {
      return json({ error: "purchase_token_required" }, 400);
    }
    const alreadyVoided = await storage(
      "play_voided_lookup_failed",
      () => deps.store.isPlayVoided(purchaseToken),
    );
    if (alreadyVoided) {
      return json({ error: "purchase_voided" }, 403);
    }

    let snapshot: PlaySubscriptionSnapshot;
    try {
      snapshot = await deps.fetchPlay(purchaseToken);
    } catch (error) {
      if (error instanceof PlayStoreConfigError) {
        console.error("play_config_missing", error.message);
        return json({ error: "store_not_configured" }, 503);
      }
      if (error instanceof PlayStoreLookupError) {
        // 404/410: token bu pakette yok. 401/403: servis hesabının izni yok.
        console.error("play_lookup_failed", error.message);
        return json(
          { error: `verification_failed_play_${error.status}` },
          error.status === 404 || error.status === 410 ? 404 : 502,
        );
      }
      console.error("play_unexpected", error);
      return json({ error: "verification_failed_unexpected" }, 502);
    }

    const validation = validatePlaySnapshot(snapshot, text(payload.productId));
    if (!validation.ok) {
      console.error("play_subscription_rejected", validation.reason, {
        productId: snapshot.playProductId,
        basePlanId: snapshot.basePlanId,
      });
      return json({ error: validation.reason ?? "rejected" }, 403);
    }
    const environmentAllowed = await storage(
      "subscription_environment_lookup_failed",
      () => deps.store.isEnvironmentAllowed(snapshot.environment),
    );
    if (!environmentAllowed) {
      return json({ error: "environment_not_enabled" }, 403);
    }

    // Bekleyen satın alma iptal edildi: hiç abonelik olmadı, satır yazılmaz.
    if (snapshot.status === null) {
      return json({ isPremium: false, status: "expired" });
    }
    const status = snapshot.status;

    const denied = await checkOwnership(
      userId,
      snapshot.purchaseToken,
      snapshot.accountId,
      false,
    );
    if (denied) return denied;

    const persisted = await storage(
      "subscription_upsert_failed",
      () =>
        deps.store.upsert({
          user_id: userId,
          store: "play_store",
          original_transaction_id: snapshot.purchaseToken,
          latest_transaction_id: snapshot.latestOrderId,
          product_id: snapshot.productId,
          status,
          expires_at: snapshot.expiresAt,
          purchased_at: snapshot.purchasedAt,
          auto_renew: snapshot.autoRenew,
          environment: snapshot.environment,
          raw_payload: snapshot.raw,
        }),
    );

    // Plan değişimi / yeniden abonelik: bu token öncekinin yerine geçti.
    if (snapshot.linkedPurchaseToken) {
      try {
        await deps.store.markPlayUpgraded(snapshot.linkedPurchaseToken, userId);
      } catch (error) {
        console.error("linked_subscription_update_failed", error);
      }
    }

    const out = result({
      ...snapshot,
      status: persisted.status,
      autoRenew: persisted.autoRenew,
    });
    // İstemci onaylamadan kapandıysa Play 3 gün sonra iade eder; ikinci emniyet.
    if (out.isPremium && !snapshot.acknowledged) {
      await deps.acknowledgePlay(snapshot);
    }
    return json(out);
  }

  return async (req: Request): Promise<Response> => {
    if (req.method === "OPTIONS") {
      return new Response("ok", { headers: corsHeaders });
    }
    if (req.method !== "POST") {
      return json({ error: "method_not_allowed" }, 405);
    }

    const authHeader = req.headers.get("Authorization") ?? "";
    if (!/^Bearer\s+\S/i.test(authHeader)) {
      return json({ error: "unauthorized" }, 401);
    }
    let userId: string | null;
    try {
      userId = await deps.verifyUser(authHeader.replace(/^Bearer\s+/i, ""));
    } catch {
      userId = null;
    }
    if (!userId) return json({ error: "unauthorized" }, 401);

    let payload: VerifyRequest;
    try {
      payload = await req.json();
      if (!payload || typeof payload !== "object") throw new Error();
    } catch {
      return json({ error: "invalid_json" }, 400);
    }

    try {
      // Minors wait for a parent's confirmation before any purchase is bound.
      const consent = await storage(
        "consent_lookup_failed",
        () => deps.consentOk(userId!),
      );
      if (!consent) return json({ error: "parental_consent_required" }, 403);
      return payload.platform === "android"
        ? await verifyPlay(userId, payload)
        : await verifyApple(userId, payload);
    } catch (error) {
      if (error instanceof StorageError) {
        return json({ error: "storage_failed" }, 500);
      }
      console.error("verify_unexpected", error);
      return json({ error: "verification_failed_unexpected" }, 502);
    }
  };
}

function result(s: {
  status: string;
  productId: string;
  expiresAt: string | null;
  autoRenew: boolean;
  environment: string;
}) {
  return {
    isPremium: s.status === "active" || s.status === "grace",
    productId: s.productId,
    status: s.status,
    expiresAt: s.expiresAt,
    autoRenew: s.autoRenew,
    environment: s.environment,
  };
}
