// Google Play Developer API istemcisi — Android aboneliklerinin doğrulanmış
// kaynağı.
//
// **Güven modeli:** app_store.ts ile aynı. İstemci yalnız opak bir purchase
// token (ve ürün kimliği ipucu) verir; aboneliğe dair TÜM olgular (ürün,
// durum, bitiş, hesap bağlantısı, test satın alması mı) Google'ın
// `purchases.subscriptionsv2.get` cevabından TLS üzerinden bizim tarafımızdan
// çekilir. Play'in gerçek zamanlı bildirimlerine (RTDN) de inanmayız:
// bildirimden yalnız token alınır, gerçek yine buradan sorulur.
//
// Kimlik: Play Console'da bu uygulamaya erişim verilmiş bir Google Cloud
// servis hesabı. JSON anahtarı `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` sırrında
// durur; ondan RS256 imzalı bir JWT ile OAuth erişim jetonu alınır.

const SERVICE_ACCOUNT_JSON = Deno.env.get("GOOGLE_PLAY_SERVICE_ACCOUNT_JSON") ??
  "";

/// Beklenen paket adı. Sorgu bu paketle yapıldığı için Google başka bir
/// uygulamanın token'ını zaten bulamaz; yine de yanlış yapılandırmayı açık
/// göstermek için tek yerde tanımlı.
export const PACKAGE_NAME = Deno.env.get("GOOGLE_PLAY_PACKAGE_NAME") ||
  "com.mennansevim.vocalart";

/// Play'de tek abonelik ürünü, altında iki temel plan (ADR-043). Satır ve
/// istemci cevabındaki `productId`, App Store ile aynı sözlüğe çevrilir:
/// `premium` + `monthly` → `premium_monthly`, `yearly` → `premium_yearly`.
export const PLAY_PRODUCT_IDS: ReadonlySet<string> = new Set(["premium"]);
export const PLAY_BASE_PLANS: Readonly<Record<string, string>> = {
  monthly: "premium_monthly",
  yearly: "premium_yearly",
};

const SCOPE = "https://www.googleapis.com/auth/androidpublisher";
const DEFAULT_TOKEN_URI = "https://oauth2.googleapis.com/token";
const API_BASE =
  "https://androidpublisher.googleapis.com/androidpublisher/v3/applications";

export class PlayStoreConfigError extends Error {}
export class PlayStoreLookupError extends Error {
  constructor(message: string, readonly status: number) {
    super(message);
  }
}

interface ServiceAccount {
  client_email: string;
  private_key: string;
  token_uri?: string;
}

/// `subscriptionsv2.get` cevabının kullandığımız alanları.
export interface PlaySubscriptionPurchaseV2 {
  subscriptionState?: string;
  startTime?: string;
  latestOrderId?: string;
  linkedPurchaseToken?: string;
  acknowledgementState?: string;
  testPurchase?: Record<string, unknown>;
  externalAccountIdentifiers?: {
    obfuscatedExternalAccountId?: string;
  };
  lineItems?: Array<{
    productId?: string;
    expiryTime?: string;
    latestSuccessfulOrderId?: string;
    autoRenewingPlan?: { autoRenewEnabled?: boolean };
    offerDetails?: { basePlanId?: string; offerId?: string };
  }>;
}

export interface PlaySubscriptionSnapshot {
  /// Satırın kimliği: aboneliğin purchase token'ı.
  purchaseToken: string;
  /// Son başarılı siparişin kimliği (GPA.…); yoksa token.
  latestOrderId: string;
  /// Satıra ve istemciye giden ürün: `premium_monthly` | `premium_yearly`;
  /// temel plan cevapta yoksa ham Play ürünü (`premium`).
  productId: string;
  /// Google'ın döndürdüğü ham abonelik ürünü (`premium`); onay (acknowledge)
  /// adresi ve istemci iddiası karşılaştırması bunu kullanır.
  playProductId: string;
  /// Temel plan (`monthly` | `yearly`); cevapta yoksa null.
  basePlanId: string | null;
  /// `subscriptions.status` sözlüğü; `null` = yazılmamalı (bekleyen satın
  /// alma iptal edildi — hiç abonelik olmadı).
  status: string | null;
  expiresAt: string | null;
  purchasedAt: string | null;
  autoRenew: boolean;
  environment: "Sandbox" | "Production";
  /// Satın almada `obfuscatedExternalAccountId` olarak verilen Supabase
  /// kullanıcı kimliği; eski/eksik satın almalarda null.
  accountId: string | null;
  /// Bu token bir önceki aboneliğin yerine geçtiyse onun token'ı.
  linkedPurchaseToken: string | null;
  acknowledged: boolean;
  raw: Record<string, unknown>;
}

/// Google'ın `subscriptionState` değerini yetki sözlüğümüze çevirir
/// (Rotori ANDROID_PLAN.md bölüm 2.6 ile aynı). İptal edilmiş ama süresi dolmamış abonelik
/// erişimi korur: `active` + `auto_renew=false`; bitiş anında `is_premium()`
/// `expires_at` ile kapatır.
export function mapPlayState(state: string | undefined): string | null {
  switch (state) {
    case "SUBSCRIPTION_STATE_ACTIVE":
    case "SUBSCRIPTION_STATE_CANCELED":
      return "active";
    case "SUBSCRIPTION_STATE_IN_GRACE_PERIOD":
      return "grace";
    case "SUBSCRIPTION_STATE_ON_HOLD":
      return "billing_retry";
    case "SUBSCRIPTION_STATE_PAUSED":
    case "SUBSCRIPTION_STATE_EXPIRED":
      return "expired";
    case "SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED":
      return null;
    // Ödemesi henüz alınmamış (nakit/havale) satın alma erişim vermez.
    case "SUBSCRIPTION_STATE_PENDING":
      return "billing_retry";
    default:
      return "expired";
  }
}

/// Ham API cevabını satıra yazılacak biçime çevirir. Ağ yok; test edilebilir.
export function buildPlaySnapshot(
  purchaseToken: string,
  raw: PlaySubscriptionPurchaseV2,
): PlaySubscriptionSnapshot {
  const item = raw.lineItems?.[0];
  const state = raw.subscriptionState;
  const accountId = raw.externalAccountIdentifiers?.obfuscatedExternalAccountId
    ?.trim();
  const playProductId = item?.productId ?? "";
  const basePlanId = item?.offerDetails?.basePlanId?.trim() || null;
  return {
    purchaseToken,
    latestOrderId: item?.latestSuccessfulOrderId ?? raw.latestOrderId ??
      purchaseToken,
    productId: normalizePlayProductId(playProductId, basePlanId),
    playProductId,
    basePlanId,
    status: mapPlayState(state),
    expiresAt: toIso(item?.expiryTime),
    purchasedAt: toIso(raw.startTime),
    autoRenew: state === "SUBSCRIPTION_STATE_CANCELED"
      ? false
      : item?.autoRenewingPlan?.autoRenewEnabled ?? false,
    environment: raw.testPurchase ? "Sandbox" : "Production",
    accountId: accountId ? accountId : null,
    linkedPurchaseToken: raw.linkedPurchaseToken ?? null,
    acknowledged:
      raw.acknowledgementState === "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
    raw: raw as Record<string, unknown>,
  };
}

/// `premium` + temel plan → App Store ile aynı ürün adı. Temel plan yoksa
/// (alan adı/şekli beklenenden farklıysa) ham ürün korunur: yanlış okunan bir
/// alan bütün Android satın almalarını reddetmesin. Bilinmeyen plan aynen
/// bırakılır; `validatePlaySnapshot` onu reddeder.
export function normalizePlayProductId(
  playProductId: string,
  basePlanId: string | null,
): string {
  if (!PLAY_PRODUCT_IDS.has(playProductId) || !basePlanId) return playProductId;
  return Object.hasOwn(PLAY_BASE_PLANS, basePlanId)
    ? PLAY_BASE_PLANS[basePlanId]
    : `${playProductId}:${basePlanId}`;
}

export type PlaySnapshotRejectionReason =
  | "product_not_allowed"
  | "product_mismatch";

export interface PlaySnapshotValidation {
  ok: boolean;
  reason?: PlaySnapshotRejectionReason;
}

/// Ürün + temel plan beyaz listesi — veritabanına yazmadan ÖNCE (app_store.ts
/// `validateSnapshot` ile aynı amaç). İstemcinin söylediği ürün yalnız
/// tutarlılık kontrolüdür; yetki Google'ın döndürdüğü üründen çıkar. İddia
/// ham Play ürünü (`premium`) ya da çevrilmiş ad (`premium_yearly`) olabilir.
export function validatePlaySnapshot(
  snapshot: Pick<
    PlaySubscriptionSnapshot,
    "productId" | "playProductId" | "basePlanId"
  >,
  claimedProductId?: string | null,
): PlaySnapshotValidation {
  if (!PLAY_PRODUCT_IDS.has(snapshot.playProductId)) {
    return { ok: false, reason: "product_not_allowed" };
  }
  if (
    snapshot.basePlanId && !Object.hasOwn(PLAY_BASE_PLANS, snapshot.basePlanId)
  ) {
    return { ok: false, reason: "product_not_allowed" };
  }
  const claimed = claimedProductId?.trim();
  if (
    claimed && claimed !== snapshot.playProductId &&
    claimed !== snapshot.productId
  ) {
    return { ok: false, reason: "product_mismatch" };
  }
  return { ok: true };
}

function toIso(value?: string): string | null {
  if (!value) return null;
  const ms = Date.parse(value);
  return Number.isFinite(ms) ? new Date(ms).toISOString() : null;
}

function base64UrlEncode(bytes: Uint8Array): string {
  let binary = "";
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(
    /=+$/,
    "",
  );
}

function base64UrlJson(value: unknown): string {
  return base64UrlEncode(new TextEncoder().encode(JSON.stringify(value)));
}

/// Servis hesabı JSON'unu okur; eksikse yapılandırma hatası.
export function parseServiceAccount(json: string): ServiceAccount {
  if (!json.trim()) {
    throw new PlayStoreConfigError(
      "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON tanımlı değil.",
    );
  }
  let parsed: Partial<ServiceAccount>;
  try {
    parsed = JSON.parse(json);
  } catch {
    throw new PlayStoreConfigError(
      "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON geçerli JSON değil.",
    );
  }
  if (!parsed.client_email || !parsed.private_key) {
    throw new PlayStoreConfigError(
      "Servis hesabı JSON'unda client_email / private_key yok.",
    );
  }
  return {
    client_email: parsed.client_email,
    private_key: parsed.private_key,
    token_uri: parsed.token_uri,
  };
}

async function importRsaKey(pem: string): Promise<CryptoKey> {
  const body = pem
    .replace(/\\n/g, "\n")
    .replace(/-----BEGIN PRIVATE KEY-----/, "")
    .replace(/-----END PRIVATE KEY-----/, "")
    .replace(/\s+/g, "");
  const binary = atob(body);
  const der = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) der[i] = binary.charCodeAt(i);
  return await crypto.subtle.importKey(
    "pkcs8",
    der,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
}

/// OAuth "JWT bearer" iddiası (RFC 7523). Saniye cinsinden [nowSeconds].
export async function signServiceAccountJwt(
  account: ServiceAccount,
  nowSeconds: number,
): Promise<string> {
  const header = base64UrlJson({ alg: "RS256", typ: "JWT" });
  const claims = base64UrlJson({
    iss: account.client_email,
    scope: SCOPE,
    aud: account.token_uri ?? DEFAULT_TOKEN_URI,
    iat: nowSeconds,
    exp: nowSeconds + 3600,
  });
  const input = `${header}.${claims}`;
  let key: CryptoKey;
  try {
    key = await importRsaKey(account.private_key);
  } catch {
    throw new PlayStoreConfigError("Servis hesabı özel anahtarı okunamadı.");
  }
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(input),
  );
  return `${input}.${base64UrlEncode(new Uint8Array(signature))}`;
}

/// Edge örneği yaşadığı sürece jeton yeniden kullanılır (1 saat geçerli).
let cachedToken: { value: string; expiresAt: number } | null = null;

async function accessToken(): Promise<string> {
  const now = Date.now();
  if (cachedToken && cachedToken.expiresAt - 60_000 > now) {
    return cachedToken.value;
  }
  const account = parseServiceAccount(SERVICE_ACCOUNT_JSON);
  const assertion = await signServiceAccountJwt(
    account,
    Math.floor(now / 1000),
  );
  const response = await fetch(account.token_uri ?? DEFAULT_TOKEN_URI, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });
  if (!response.ok) {
    // 400/401: anahtar iptal edilmiş veya JSON yanlış — yapılandırma sorunu.
    throw new PlayStoreLookupError(
      `Google OAuth ${response.status}: ${await response.text()}`,
      response.status,
    );
  }
  const body = await response.json() as {
    access_token?: string;
    expires_in?: number;
  };
  if (!body.access_token) {
    throw new PlayStoreLookupError("Google OAuth cevabında jeton yok.", 502);
  }
  cachedToken = {
    value: body.access_token,
    expiresAt: now + (body.expires_in ?? 3600) * 1000,
  };
  return body.access_token;
}

/// Token'ın güncel abonelik durumunu Google'dan çeker.
///
/// 404/410: token bu pakette yok ya da çok eski — istemci uydurmuş olabilir.
/// 401/403: servis hesabının Play Console'da bu uygulamaya izni yok.
export async function fetchPlaySubscription(
  purchaseToken: string,
): Promise<PlaySubscriptionSnapshot> {
  const token = await accessToken();
  const url = `${API_BASE}/${encodeURIComponent(PACKAGE_NAME)}` +
    `/purchases/subscriptionsv2/tokens/${encodeURIComponent(purchaseToken)}`;
  const response = await fetch(url, {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (!response.ok) {
    throw new PlayStoreLookupError(
      `Play Developer API ${response.status}: ${await response.text()}`,
      response.status,
    );
  }
  const raw = await response.json() as PlaySubscriptionPurchaseV2;
  return buildPlaySnapshot(purchaseToken, raw);
}

/// Satın almayı sunucudan onaylar. İstemci zaten onaylar; bu yalnız
/// istemci onaylamadan kapandıysa Play'in 3 gün sonra iade etmesini önleyen
/// ikinci emniyettir. Hata fırlatmaz — doğrulama sonucunu etkilemez.
export async function acknowledgePlaySubscription(
  snapshot: Pick<PlaySubscriptionSnapshot, "purchaseToken" | "playProductId">,
): Promise<boolean> {
  try {
    const token = await accessToken();
    const url = `${API_BASE}/${encodeURIComponent(PACKAGE_NAME)}` +
      `/purchases/subscriptions/${encodeURIComponent(snapshot.playProductId)}` +
      `/tokens/${encodeURIComponent(snapshot.purchaseToken)}:acknowledge`;
    const response = await fetch(url, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${token}`,
        "Content-Type": "application/json",
      },
      body: "{}",
    });
    if (!response.ok) {
      console.warn("play_acknowledge_failed", response.status);
      return false;
    }
    return true;
  } catch (error) {
    console.warn("play_acknowledge_error", error);
    return false;
  }
}

/// RTDN (Pub/Sub push) gövdesinden yalnız token ve tür çıkarılır.
export interface PlayNotification {
  kind: "subscription" | "voided" | "test" | "unknown";
  purchaseToken: string | null;
  notificationType: number | null;
  packageName: string | null;
}

export function decodePlayNotification(body: unknown): PlayNotification {
  const empty: PlayNotification = {
    kind: "unknown",
    purchaseToken: null,
    notificationType: null,
    packageName: null,
  };
  const data = (body as { message?: { data?: unknown } })?.message?.data;
  if (typeof data !== "string" || !data) return empty;
  let decoded: {
    packageName?: string;
    subscriptionNotification?: {
      notificationType?: number;
      purchaseToken?: string;
    };
    voidedPurchaseNotification?: { purchaseToken?: string };
    testNotification?: unknown;
  };
  try {
    const binary = atob(data);
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
    decoded = JSON.parse(new TextDecoder().decode(bytes));
  } catch {
    return empty;
  }
  const packageName = decoded.packageName ?? null;
  if (decoded.subscriptionNotification?.purchaseToken) {
    return {
      kind: "subscription",
      purchaseToken: decoded.subscriptionNotification.purchaseToken,
      notificationType: decoded.subscriptionNotification.notificationType ??
        null,
      packageName,
    };
  }
  if (decoded.voidedPurchaseNotification?.purchaseToken) {
    return {
      kind: "voided",
      purchaseToken: decoded.voidedPurchaseNotification.purchaseToken,
      notificationType: null,
      packageName,
    };
  }
  if (decoded.testNotification) {
    return { ...empty, kind: "test", packageName };
  }
  return { ...empty, packageName };
}
