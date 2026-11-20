// Google Play gerçek zamanlı geliştirici bildirimleri (RTDN) alıcısı.
//
// Akış: Play → Cloud Pub/Sub konusu → push aboneliği → bu uç nokta
// (`…/play-store-notifications`) with authenticated push enabled.
//
// **Neden şart:** Yenileme, iptal, askıya alma ve iade uygulama çalışmadan
// olur. Yalnız satın alma anında doğrulama yapan bir sistem, süresi dolmuş
// aboneliği aylarca premium sayar (app-store-notifications ile aynı gerekçe).
//
// **Güven modeli:** Bildirimdeki token yalnız ipucudur; gerçek durum Play
// Developer API'den taze çekilir (bkz. _shared/play_store.ts). Sahte bir
// bildirim en fazla gereksiz bir tazeleme tetikler, uydurma bir durum
// veritabanına yazılamaz. Google-signed OIDC JWT; exact audience and the
// configured push service-account identity prevent arbitrary quota triggers.
//
// Bildirimde kullanıcı kimliği yok: yalnız MEVCUT satırlar güncellenir,
// satır ilk kez `verify-subscription`'da sahiplik kontrolüyle yaratılır.

import {
  decodePlayNotification,
  fetchPlaySubscription,
  PACKAGE_NAME,
  PlayStoreConfigError,
  PlayStoreLookupError,
  validatePlaySnapshot,
} from "../_shared/play_store.ts";
import { authenticateGooglePushRequest } from "../_shared/google_oidc.ts";
import { admin } from "../_shared/env.ts";

const RTDN_IDENTITY = {
  audience: Deno.env.get("PLAY_RTDN_AUDIENCE") ?? "",
  serviceAccountEmail: Deno.env.get("PLAY_RTDN_SERVICE_ACCOUNT") ?? "",
};

// Pub/Sub 2xx dışındaki her cevabı yeniden dener. Tekrar denemenin
// düzeltemeyeceği durumlarda (bozuk yük, başka paket) 200 döneriz.
const ok = () => new Response("ok", { status: 200 });

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== "POST") {
    return new Response("method_not_allowed", { status: 405 });
  }

  const auth = await authenticateGooglePushRequest(req, RTDN_IDENTITY);
  if (!auth.ok) {
    return new Response(auth.reason, {
      status: auth.reason === "not_configured" ? 503 : 403,
    });
  }

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return ok();
  }

  const notification = decodePlayNotification(body);
  if (notification.kind === "test") {
    console.log("rtdn_test_notification");
    return ok();
  }
  if (
    notification.packageName && notification.packageName !== PACKAGE_NAME
  ) {
    console.warn("rtdn_other_package", notification.packageName);
    return ok();
  }
  const token = notification.purchaseToken;
  if (!token) {
    console.warn("rtdn_without_token", notification.kind);
    return ok();
  }

  // İade/geri ödeme: Play bu satın almayı geçersiz kıldı. API'de token
  // hâlâ "süresi dolmuş" görünebilir. Kalıcı tombstone, restore/sync'in
  // token'ı yeniden active yazmasını da engeller.
  if (notification.kind === "voided") {
    const { data, error } = await admin.rpc("_void_play_purchase", {
      purchase_token: token,
    });
    if (error) {
      console.error("rtdn_voided_update_failed", error.message);
      return new Response("retry", { status: 500 });
    }
    console.log("rtdn_voided_applied", data ?? 0);
    return ok();
  }

  let snapshot;
  try {
    snapshot = await fetchPlaySubscription(token);
  } catch (error) {
    if (error instanceof PlayStoreConfigError) {
      console.error("play_config_missing", error.message);
      return new Response("not_configured", { status: 503 });
    }
    if (
      error instanceof PlayStoreLookupError &&
      (error.status === 404 || error.status === 410)
    ) {
      // Token bilinmiyor; tekrar denemek düzeltmez.
      console.warn("rtdn_token_not_found", error.status);
      return ok();
    }
    // Geçici hata: 5xx ile Pub/Sub'ın yeniden göndermesini sağla.
    console.error("play_lookup_failed", error);
    return new Response("retry", { status: 500 });
  }

  const validation = validatePlaySnapshot(snapshot);
  if (!validation.ok || snapshot.status === null) {
    console.warn("rtdn_snapshot_skipped", validation.reason ?? "no_status");
    return ok();
  }

  const { data: updated, error } = await admin
    .from("subscriptions")
    .update({
      latest_transaction_id: snapshot.latestOrderId,
      product_id: snapshot.productId,
      status: snapshot.status,
      expires_at: snapshot.expiresAt,
      purchased_at: snapshot.purchasedAt,
      auto_renew: snapshot.autoRenew,
      environment: snapshot.environment,
      raw_payload: snapshot.raw,
    })
    .eq("original_transaction_id", snapshot.purchaseToken)
    .eq("store", "play_store")
    .select("user_id");
  if (error) {
    console.error("subscription_update_failed", error.message);
    return new Response("retry", { status: 500 });
  }

  // Yeni token öncekinin yerine geçtiyse ve yeni satır zaten yazıldıysa
  // eski satır kapanır. Yeni satır henüz yoksa (istemci doğrulamadı) eski
  // satıra dokunulmaz: onu Play zaten süresi dolmuş gösterecek.
  const owner = updated?.[0]?.user_id as string | undefined;
  if (snapshot.linkedPurchaseToken && owner) {
    const { error: linkError } = await admin
      .from("subscriptions")
      .update({ status: "upgraded", auto_renew: false })
      .eq("original_transaction_id", snapshot.linkedPurchaseToken)
      .eq("store", "play_store")
      .eq("user_id", owner);
    if (linkError) {
      console.error("linked_subscription_update_failed", linkError.message);
    }
  }

  console.log(
    "rtdn_applied",
    notification.notificationType,
    snapshot.status,
    updated?.length ?? 0,
  );
  return ok();
});
