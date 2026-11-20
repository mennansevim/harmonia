import { assert, assertEquals, assertThrows } from "jsr:@std/assert@1";
import {
  buildPlaySnapshot,
  decodePlayNotification,
  mapPlayState,
  normalizePlayProductId,
  parseServiceAccount,
  PlayStoreConfigError,
  signServiceAccountJwt,
  validatePlaySnapshot,
} from "../_shared/play_store.ts";

const USER = "11111111-2222-3333-4444-555555555555";

const activeYearly = {
  subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
  startTime: "2026-11-09T10:00:00.000Z",
  latestOrderId: "GPA.1111-2222-3333-44444",
  acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
  externalAccountIdentifiers: { obfuscatedExternalAccountId: USER },
  lineItems: [
    {
      productId: "premium",
      expiryTime: "2026-11-16T10:00:00.000Z",
      latestSuccessfulOrderId: "GPA.1111-2222-3333-44444",
      autoRenewingPlan: { autoRenewEnabled: true },
      offerDetails: { basePlanId: "yearly", offerId: "deneme-7-gun" },
    },
  ],
};

Deno.test("durum eşlemesi Rotori ANDROID_PLAN bölüm 2.6 ile aynı", () => {
  assertEquals(mapPlayState("SUBSCRIPTION_STATE_ACTIVE"), "active");
  assertEquals(mapPlayState("SUBSCRIPTION_STATE_CANCELED"), "active");
  assertEquals(mapPlayState("SUBSCRIPTION_STATE_IN_GRACE_PERIOD"), "grace");
  assertEquals(mapPlayState("SUBSCRIPTION_STATE_ON_HOLD"), "billing_retry");
  assertEquals(mapPlayState("SUBSCRIPTION_STATE_PAUSED"), "expired");
  assertEquals(mapPlayState("SUBSCRIPTION_STATE_EXPIRED"), "expired");
  assertEquals(
    mapPlayState("SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED"),
    null,
  );
  // Ödenmemiş bekleyen satın alma erişim vermez.
  assertEquals(mapPlayState("SUBSCRIPTION_STATE_PENDING"), "billing_retry");
  assertEquals(mapPlayState(undefined), "expired");
});

Deno.test("etkin yıllık deneme: ürün, bitiş, hesap ve ortam okunur", () => {
  const s = buildPlaySnapshot("tok-1", activeYearly);

  assertEquals(s.purchaseToken, "tok-1");
  assertEquals(s.productId, "premium_yearly");
  assertEquals(s.playProductId, "premium");
  assertEquals(s.basePlanId, "yearly");
  assertEquals(s.status, "active");
  assertEquals(s.expiresAt, "2026-11-16T10:00:00.000Z");
  assertEquals(s.purchasedAt, "2026-11-09T10:00:00.000Z");
  assertEquals(s.autoRenew, true);
  assertEquals(s.environment, "Production");
  assertEquals(s.accountId, USER);
  assertEquals(s.latestOrderId, "GPA.1111-2222-3333-44444");
  assertEquals(s.linkedPurchaseToken, null);
  assertEquals(s.acknowledged, true);
});

Deno.test("iptal edilmiş abonelik süre sonuna kadar etkin, yenilenmez", () => {
  const s = buildPlaySnapshot("tok-2", {
    ...activeYearly,
    subscriptionState: "SUBSCRIPTION_STATE_CANCELED",
  });

  assertEquals(s.status, "active");
  assertEquals(s.autoRenew, false);
});

Deno.test("test satın alması Sandbox, plan değişimi eski token'ı taşır", () => {
  const s = buildPlaySnapshot("tok-3", {
    ...activeYearly,
    testPurchase: {},
    linkedPurchaseToken: "tok-old",
    acknowledgementState: "ACKNOWLEDGEMENT_STATE_PENDING",
  });

  assertEquals(s.environment, "Sandbox");
  assertEquals(s.linkedPurchaseToken, "tok-old");
  assertEquals(s.acknowledged, false);
});

Deno.test("hesap kimliği ve sipariş yoksa güvenli varsayılanlar", () => {
  const s = buildPlaySnapshot("tok-4", {
    subscriptionState: "SUBSCRIPTION_STATE_EXPIRED",
    lineItems: [{ productId: "premium" }],
  });

  // Temel plan okunamazsa ham ürün korunur, satın alma reddedilmez.
  assertEquals(s.productId, "premium");
  assertEquals(s.basePlanId, null);

  assertEquals(s.accountId, null);
  assertEquals(s.latestOrderId, "tok-4");
  assertEquals(s.expiresAt, null);
  assertEquals(s.autoRenew, false);
});

Deno.test("Play temel planı App Store ürün adına çevrilir", () => {
  assertEquals(normalizePlayProductId("premium", "monthly"), "premium_monthly");
  assertEquals(normalizePlayProductId("premium", "yearly"), "premium_yearly");
  assertEquals(normalizePlayProductId("premium", null), "premium");
  assertEquals(
    normalizePlayProductId("premium", "haftalik"),
    "premium:haftalik",
  );
  assertEquals(normalizePlayProductId("baska", "monthly"), "baska");
  assertEquals(
    normalizePlayProductId("premium", "constructor"),
    "premium:constructor",
  );
});

function snap(playProductId: string, basePlanId: string | null) {
  return {
    playProductId,
    basePlanId,
    productId: normalizePlayProductId(playProductId, basePlanId),
  };
}

Deno.test("ürün beyaz listesi ve istemci iddiası tutarlılığı", () => {
  assertEquals(validatePlaySnapshot(snap("premium", "yearly")).ok, true);
  assertEquals(validatePlaySnapshot(snap("premium", "monthly")).ok, true);
  assertEquals(validatePlaySnapshot(snap("premium", null)).ok, true);
  assertEquals(
    validatePlaySnapshot(snap("baska_uygulama_pro", "yearly")).reason,
    "product_not_allowed",
  );
  assertEquals(
    validatePlaySnapshot(snap("premium", "haftalik")).reason,
    "product_not_allowed",
  );
  // iOS ürün adı Play'de geçerli bir abonelik ürünü değildir.
  assertEquals(
    validatePlaySnapshot(snap("premium_yearly", null)).reason,
    "product_not_allowed",
  );
  // İstemci ham ürünü (premium) ya da çevrilmiş adı gönderebilir.
  assertEquals(
    validatePlaySnapshot(snap("premium", "yearly"), "premium").ok,
    true,
  );
  assertEquals(
    validatePlaySnapshot(snap("premium", "yearly"), "premium_yearly").ok,
    true,
  );
  assertEquals(
    validatePlaySnapshot(snap("premium", "yearly"), "premium_monthly").reason,
    "product_mismatch",
  );
  // İddia verilmemişse yalnız beyaz liste bakılır.
  assertEquals(validatePlaySnapshot(snap("premium", "monthly"), null).ok, true);
  assertEquals(validatePlaySnapshot(snap("premium", "monthly"), "").ok, true);
});

Deno.test("servis hesabı JSON'u eksik veya bozuksa yapılandırma hatası", () => {
  assertThrows(() => parseServiceAccount(""), PlayStoreConfigError);
  assertThrows(() => parseServiceAccount("{bozuk"), PlayStoreConfigError);
  assertThrows(
    () => parseServiceAccount('{"client_email":"a@b"}'),
    PlayStoreConfigError,
  );
});

function toPem(der: ArrayBuffer): string {
  let binary = "";
  for (const b of new Uint8Array(der)) binary += String.fromCharCode(b);
  const body = btoa(binary).match(/.{1,64}/g)?.join("\n") ?? "";
  return `-----BEGIN PRIVATE KEY-----\n${body}\n-----END PRIVATE KEY-----\n`;
}

function fromBase64Url(segment: string): Uint8Array<ArrayBuffer> {
  const padded = segment.replace(/-/g, "+").replace(/_/g, "/");
  const binary = atob(padded + "=".repeat((4 - (padded.length % 4)) % 4));
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

Deno.test("JWT RS256 ile imzalanır ve androidpublisher kapsamını taşır", async () => {
  const pair = await crypto.subtle.generateKey(
    {
      name: "RSASSA-PKCS1-v1_5",
      modulusLength: 2048,
      publicExponent: new Uint8Array([1, 0, 1]),
      hash: "SHA-256",
    },
    true,
    ["sign", "verify"],
  );
  const pem = toPem(await crypto.subtle.exportKey("pkcs8", pair.privateKey));
  // Ortam değişkenindeki gibi satır sonları kaçışlı gelse de çalışmalı.
  const account = parseServiceAccount(JSON.stringify({
    client_email: "vocalart-play@proje.iam.gserviceaccount.com",
    private_key: pem.replace(/\n/g, "\\n"),
  }));

  const jwt = await signServiceAccountJwt(account, 1_762_000_000);
  const [header, claims, signature] = jwt.split(".");

  const valid = await crypto.subtle.verify(
    "RSASSA-PKCS1-v1_5",
    pair.publicKey,
    fromBase64Url(signature),
    new TextEncoder().encode(`${header}.${claims}`),
  );
  assert(valid);
  const payload = JSON.parse(new TextDecoder().decode(fromBase64Url(claims)));
  assertEquals(payload.iss, "vocalart-play@proje.iam.gserviceaccount.com");
  assertEquals(
    payload.scope,
    "https://www.googleapis.com/auth/androidpublisher",
  );
  assertEquals(payload.aud, "https://oauth2.googleapis.com/token");
  assertEquals(payload.exp - payload.iat, 3600);
});

function pushBody(data: unknown): unknown {
  return {
    message: { data: btoa(JSON.stringify(data)), messageId: "1" },
    subscription: "projects/p/subscriptions/vocalart-rtdn",
  };
}

Deno.test("RTDN abonelik bildirimi token ve türü verir", () => {
  const n = decodePlayNotification(pushBody({
    packageName: "com.mennansevim.vocalart",
    subscriptionNotification: {
      notificationType: 4,
      purchaseToken: "tok-rtdn",
      subscriptionId: "premium",
    },
  }));

  assertEquals(n.kind, "subscription");
  assertEquals(n.purchaseToken, "tok-rtdn");
  assertEquals(n.notificationType, 4);
  assertEquals(n.packageName, "com.mennansevim.vocalart");
});

Deno.test("RTDN iade bildirimi voided olarak çözülür", () => {
  const n = decodePlayNotification(pushBody({
    packageName: "com.mennansevim.vocalart",
    voidedPurchaseNotification: { purchaseToken: "tok-iade", refundType: 1 },
  }));

  assertEquals(n.kind, "voided");
  assertEquals(n.purchaseToken, "tok-iade");
});

Deno.test("RTDN test bildirimi ve bozuk gövde güvenle çözülür", () => {
  assertEquals(
    decodePlayNotification(pushBody({ testNotification: { version: "1" } }))
      .kind,
    "test",
  );
  assertEquals(decodePlayNotification({}).kind, "unknown");
  assertEquals(
    decodePlayNotification({ message: { data: "%%%" } }).kind,
    "unknown",
  );
});
