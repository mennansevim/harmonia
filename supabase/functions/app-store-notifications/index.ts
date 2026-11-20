// App Store Server Notifications V2 alıcısı.
//
// **Neden şart:** Yenileme, iptal, iade ve ödeme başarısızlığı uygulama
// çalışmadan olur. Yalnız satın alma anında doğrulama yapan bir sistem,
// süresi dolmuş aboneliği aylarca premium sayar.
//
// **Neden yükü doğrulamıyoruz:** Bildirim internetten gelir, yani sahte
// olabilir. Apple'ın imza zincirini burada doğrulamak yerine, yükten SADECE
// işlem kimliğini alıp gerçeği Apple'ın API'sinden kendimiz soruyoruz
// (bkz. _shared/app_store.ts güven modeli). Sahte bir bildirim en fazla
// gerçek bir aboneliğin gereksiz tazelenmesine yol açar; uydurma bir durum
// asla veritabanına yazılamaz.

import {
  AppStoreConfigError,
  decodeJwsPayload,
  fetchSubscriptionSnapshot,
  validateSnapshot,
} from "../_shared/app_store.ts";
import { admin } from "../_shared/env.ts";

interface NotificationBody {
  signedPayload?: string;
}

interface NotificationPayload {
  notificationType?: string;
  subtype?: string;
  data?: {
    signedTransactionInfo?: string;
    signedRenewalInfo?: string;
    environment?: string;
  };
}

interface MinimalTransaction {
  originalTransactionId?: string;
  transactionId?: string;
}

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== "POST") {
    return new Response("method_not_allowed", { status: 405 });
  }

  let body: NotificationBody;
  try {
    body = await req.json();
  } catch {
    return new Response("invalid_json", { status: 400 });
  }
  if (!body.signedPayload) {
    return new Response("missing_payload", { status: 400 });
  }

  let transactionId: string | undefined;
  let notificationType = "unknown";
  try {
    const payload = decodeJwsPayload<NotificationPayload>(body.signedPayload);
    notificationType = `${payload.notificationType ?? "unknown"}${
      payload.subtype ? `/${payload.subtype}` : ""
    }`;
    const signedTxn = payload.data?.signedTransactionInfo;
    if (signedTxn) {
      const txn = decodeJwsPayload<MinimalTransaction>(signedTxn);
      transactionId = txn.originalTransactionId ?? txn.transactionId;
    }
  } catch (error) {
    console.error("notification_decode_failed", error);
    // Çözülemeyen yük için 200 dönmek Apple'ı yeniden denemekten alıkoyar;
    // burada hata bizde değil, yükte. Tekrar denemesi de düzeltmez.
    return new Response("ok", { status: 200 });
  }

  if (!transactionId) {
    console.warn("notification_without_transaction", notificationType);
    return new Response("ok", { status: 200 });
  }

  // Gerçeği Apple'dan sor.
  let snapshot;
  try {
    snapshot = await fetchSubscriptionSnapshot(transactionId);
  } catch (error) {
    if (error instanceof AppStoreConfigError) {
      console.error("apple_config_missing", error.message);
      return new Response("not_configured", { status: 503 });
    }
    // 5xx döndürmek Apple'ın bildirimi yeniden göndermesini sağlar —
    // geçici bir kesintide durumu kaybetmemek için istediğimiz davranış.
    console.error("apple_lookup_failed", error);
    return new Response("retry", { status: 500 });
  }

  // Bundle/ürün/ortam beyaz listesi — güncelleme öncesi savunma
  // derinliği. Bu uç nokta yalnız MEVCUT satırları günceller (aşağıda);
  // satır ilk kez `verify-subscription`'da, aynı kontrolden geçerek
  // yaratılmış olur. Yine de aynı transaction için Apple'dan gelen veri
  // beklenmedik bir bundle/ürün gösteriyorsa güncellemeyi burada da durdur.
  const validation = validateSnapshot(snapshot);
  if (!validation.ok) {
    console.error("notification_rejected", validation.reason, {
      bundleId: snapshot.bundleId,
      productId: snapshot.productId,
      environment: snapshot.environment,
    });
    return new Response("ok", { status: 200 }); // Apple'ı tekrar denetmeye itme.
  }

  // Bildirimde kullanıcı kimliği yok; satırı yalnız GÜNCELLERİZ. Bilinmeyen
  // bir abonelik için satır yaratmak user_id'siz kayıt demekti — o kayıt
  // kimsenin işine yaramaz, ilk `verify-subscription` çağrısında zaten oluşur.
  const { data: updated, error } = await admin
    .from("subscriptions")
    .update({
      latest_transaction_id: snapshot.latestTransactionId,
      product_id: snapshot.productId,
      status: snapshot.status,
      expires_at: snapshot.expiresAt,
      purchased_at: snapshot.purchasedAt,
      auto_renew: snapshot.autoRenew,
      environment: snapshot.environment,
      raw_payload: snapshot.raw,
    })
    .eq("original_transaction_id", snapshot.originalTransactionId)
    .eq("store", "app_store")
    .select("id");

  if (error) {
    console.error("subscription_update_failed", error.message);
    return new Response("retry", { status: 500 });
  }

  console.log(
    "notification_applied",
    notificationType,
    snapshot.status,
    updated?.length ?? 0,
  );

  return new Response("ok", { status: 200 });
});
