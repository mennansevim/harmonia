// App Store Server API istemcisi — abonelik durumunun doğrulanmış kaynağı.
//
// **Güven modeli (önemli):** İstemciden gelen hiçbir JSON'a inanmayız.
// İstemci yalnız opak bir `transactionId` verir; aboneliğe dair TÜM olgular
// (ürün, durum, bitiş tarihi, ortam) Apple'ın API'sinden TLS üzerinden bizim
// tarafımızdan çekilir. Böylece imzalı JWS yükünü ayrıca kriptografik olarak
// doğrulamak zorunda kalmayız: veriyi taşıyan bağlantının kendisi güven
// çıpasıdır. Aynı gerekçeyle Apple'ın sunucu bildirimlerine de doğrudan
// inanmayız — bildirimden yalnız işlem kimliğini alır, gerçeği yine buradan
// sorarız. Sahte bildirim en fazla gereksiz bir tazeleme tetikler.

const KEY_ID = Deno.env.get("APPLE_KEY_ID") ?? "";
const ISSUER_ID = Deno.env.get("APPLE_ISSUER_ID") ?? "";
const PRIVATE_KEY_P8 = Deno.env.get("APPLE_PRIVATE_KEY") ?? "";

/// Beklenen bundle id — Apple'ın döndüğü işlemin GERÇEKTEN Vocalart'a ait
/// olduğunu doğrulamak için kullanılır (bkz. [SubscriptionSnapshot.bundleId]
/// ve çağıranlardaki beyaz liste kontrolü).
export const BUNDLE_ID = Deno.env.get("APPLE_BUNDLE_ID") ||
  "com.mennansevim.vocalart";

/// App Store abonelik ürünleri (ADR-043: tek grup, aylık + yıllık). İstemcideki
/// ürün kimlikleriyle AYNI KALMALI — biri değişirse diğeri de güncellenmeli.
export const ALLOWED_PRODUCT_IDS: ReadonlySet<string> = new Set([
  "premium_monthly",
  "premium_yearly",
]);

/// Apple'ın döndüğü ortam değerleri. Başka bir değer görülmesi anomali
/// sayılır (bkz. beyaz liste kontrolü).
export const ALLOWED_ENVIRONMENTS: ReadonlySet<string> = new Set([
  "Sandbox",
  "Production",
]);

const PROD_HOST = "https://api.storekit.itunes.apple.com";
const SANDBOX_HOST = "https://api.storekit-sandbox.itunes.apple.com";

export class AppStoreConfigError extends Error {}
export class AppStoreLookupError extends Error {
  constructor(message: string, readonly status: number) {
    super(message);
  }
}

function base64UrlEncode(bytes: Uint8Array): string {
  let binary = "";
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(
    /=+$/,
    "",
  );
}

function base64UrlDecodeToString(segment: string): string {
  const padded = segment.replace(/-/g, "+").replace(/_/g, "/");
  const withPad = padded + "=".repeat((4 - (padded.length % 4)) % 4);
  const binary = atob(withPad);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return new TextDecoder().decode(bytes);
}

/// `.p8` (PKCS#8 PEM) anahtarını Web Crypto'ya alır.
async function importSigningKey(): Promise<CryptoKey> {
  if (!KEY_ID || !ISSUER_ID || !PRIVATE_KEY_P8) {
    throw new AppStoreConfigError(
      "APPLE_KEY_ID / APPLE_ISSUER_ID / APPLE_PRIVATE_KEY tanımlı değil.",
    );
  }
  // Ortam değişkeninde satır sonları "\n" olarak kaçmış gelebilir.
  const pem = PRIVATE_KEY_P8.replace(/\\n/g, "\n");
  const body = pem
    .replace(/-----BEGIN PRIVATE KEY-----/, "")
    .replace(/-----END PRIVATE KEY-----/, "")
    .replace(/\s+/g, "");
  const binary = atob(body);
  const der = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) der[i] = binary.charCodeAt(i);

  return await crypto.subtle.importKey(
    "pkcs8",
    der,
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["sign"],
  );
}

/// App Store Server API için ES256 JWT üretir (20 dk ömür).
async function appStoreJwt(bundleId: string = BUNDLE_ID): Promise<string> {
  const key = await importSigningKey();
  const now = Math.floor(Date.now() / 1000);

  const header = { alg: "ES256", kid: KEY_ID, typ: "JWT" };
  const payload = {
    iss: ISSUER_ID,
    iat: now,
    exp: now + 20 * 60,
    aud: "appstoreconnect-v1",
    bid: bundleId,
  };

  const enc = new TextEncoder();
  const signingInput = `${
    base64UrlEncode(enc.encode(JSON.stringify(header)))
  }.${base64UrlEncode(enc.encode(JSON.stringify(payload)))}`;

  // ECDSA imzası Web Crypto'da zaten ham r||s biçiminde döner — JWS ES256'nın
  // beklediği biçim budur, DER dönüşümü gerekmez.
  const signature = new Uint8Array(
    await crypto.subtle.sign(
      { name: "ECDSA", hash: "SHA-256" },
      key,
      enc.encode(signingInput),
    ),
  );

  return `${signingInput}.${base64UrlEncode(signature)}`;
}

/// İmzalı Apple yükünün gövdesini çözer. İmza DOĞRULANMAZ — bu fonksiyon
/// yalnız bizim TLS üzerinden Apple'dan çektiğimiz yanıtlarda ve sahteliği
/// zararsız olan bildirim yönlendirmesinde kullanılır (bkz. dosya başlığı).
export function decodeJwsPayload<T>(jws: string): T {
  const parts = jws.split(".");
  if (parts.length !== 3) throw new Error("Geçersiz JWS biçimi.");
  return JSON.parse(base64UrlDecodeToString(parts[1])) as T;
}

export interface AppleTransactionInfo {
  originalTransactionId: string;
  transactionId: string;
  productId: string;
  purchaseDate?: number;
  expiresDate?: number;
  environment?: string;
  appAccountToken?: string;
  revocationDate?: number;
  bundleId?: string;
}

export interface AppleRenewalInfo {
  autoRenewStatus?: number;
  autoRenewProductId?: string;
  expirationIntent?: number;
  gracePeriodExpiresDate?: number;
}

export interface SubscriptionSnapshot {
  originalTransactionId: string;
  latestTransactionId: string;
  productId: string;
  status: string;
  expiresAt: string | null;
  purchasedAt: string | null;
  autoRenew: boolean;
  environment: string;
  appAccountToken: string | null;
  /// Apple'ın imzalı işlem yükünden çözülen bundle id. `null` yalnız Apple
  /// bu alanı hiç döndürmediyse olur — çağıran taraf bunu da güvensiz
  /// saymalı (bkz. beyaz liste kontrolü).
  bundleId: string | null;
  raw: Record<string, unknown>;
}

/// Apple'ın `status` kodunu bizim yetki sözlüğümüze çevirir.
///
/// 1 active · 2 expired · 3 billing retry · 4 grace period · 5 revoked.
/// `grace` erişim VERİR (Apple ödemeyi yeniden deniyor ama kullanıcı hâlâ
/// abone); `billing_retry` vermez.
function mapStatus(
  appleStatus: number,
  txn: AppleTransactionInfo,
): string {
  if (txn.revocationDate) return "revoked";
  switch (appleStatus) {
    case 1:
      return "active";
    case 2:
      return "expired";
    case 3:
      return "billing_retry";
    case 4:
      return "grace";
    case 5:
      return "revoked";
    default:
      return "expired";
  }
}

function toIso(ms?: number): string | null {
  if (!ms || !Number.isFinite(ms)) return null;
  return new Date(ms).toISOString();
}

interface StatusResponse {
  environment?: string;
  bundleId?: string;
  data?: Array<{
    subscriptionGroupIdentifier?: string;
    lastTransactions?: Array<{
      originalTransactionId: string;
      status: number;
      signedTransactionInfo: string;
      signedRenewalInfo?: string;
    }>;
  }>;
}

async function fetchStatuses(
  host: string,
  transactionId: string,
  jwt: string,
): Promise<Response> {
  return await fetch(
    `${host}/inApps/v1/subscriptions/${encodeURIComponent(transactionId)}`,
    { headers: { Authorization: `Bearer ${jwt}` } },
  );
}

type StatusEntry = NonNullable<
  NonNullable<StatusResponse["data"]>[number]["lastTransactions"]
>[number];

/// Bir işlem kimliğinin ait olduğu orijinal işlem kimliğini Apple'dan çözer
/// (yenileme/geri yükleme işlem kimliği gelirse). Bulunamazsa null.
async function resolveOriginalTransactionId(
  host: string,
  transactionId: string,
  jwt: string,
): Promise<string | null> {
  try {
    const res = await fetch(
      `${host}/inApps/v1/transactions/${encodeURIComponent(transactionId)}`,
      { headers: { Authorization: `Bearer ${jwt}` } },
    );
    if (!res.ok) return null;
    const body = await res.json() as { signedTransactionInfo?: string };
    if (!body.signedTransactionInfo) return null;
    const txn = decodeJwsPayload<AppleTransactionInfo>(
      body.signedTransactionInfo,
    );
    return txn.originalTransactionId ?? null;
  } catch {
    return null;
  }
}

/// Yanıttaki TÜM abonelik gruplarında istenen işleme ait girdiyi bulur.
///
/// **Why:** Apple bu uçtan müşterinin uygulamadaki tüm aboneliklerini döner;
/// körü körüne `data[0].lastTransactions[0]` almak, birden çok grup/aile
/// varsa başka bir aboneliğin durumunu bu işleme yazabiliyordu.
async function findRequestedEntry(
  body: StatusResponse,
  transactionId: string,
  host: string,
  jwt: string,
): Promise<StatusEntry | null> {
  const entries = (body.data ?? []).flatMap((g) => g.lastTransactions ?? []);
  if (!transactionId) return entries[0] ?? null;

  const direct = entries.find((e) => e.originalTransactionId === transactionId);
  if (direct) return direct;

  // İstemci orijinal değil, son/yenileme işlem kimliğini göndermiş olabilir.
  const byDecoded = entries.find((e) => {
    try {
      const txn = decodeJwsPayload<AppleTransactionInfo>(
        e.signedTransactionInfo,
      );
      return txn.transactionId === transactionId ||
        txn.originalTransactionId === transactionId;
    } catch {
      return false;
    }
  });
  if (byDecoded) return byDecoded;

  // Daha eski bir yenileme kimliği: orijinali Apple'dan çözülüp eşleştirilir.
  const original = await resolveOriginalTransactionId(host, transactionId, jwt);
  if (!original) return null;
  return entries.find((e) => e.originalTransactionId === original) ?? null;
}

/// Verilen işlem kimliği için Apple'daki GÜNCEL abonelik durumunu getirir.
///
/// Üretim uç noktası sandbox işlemleri için 4040010 ile döner; Apple'ın
/// önerdiği davranış bu durumda sandbox'a düşmektir. TestFlight satın
/// almalarının tamamı sandbox olduğu için bu yol kritik.
///
/// Uygulama App Store'da henüz yayında değilken üretim ucu GEÇERLİ anahtara
/// bile boş gövdeli 401 döner (sandbox aynı anahtarı kabul eder). Bu yüzden
/// üretim 401'inde de sandbox denenir; anahtar gerçekten geçersizse sandbox
/// da 401 döner ve hata aynen yüzeye çıkar.
export async function fetchSubscriptionSnapshot(
  transactionId: string,
  bundleId: string = BUNDLE_ID,
): Promise<SubscriptionSnapshot> {
  const jwt = await appStoreJwt(bundleId);

  let response = await fetchStatuses(PROD_HOST, transactionId, jwt);
  let environmentHint = "Production";
  let host = PROD_HOST;

  let fallBackToSandbox = response.status === 401;
  if (response.status === 404) {
    const body = await response.clone().text();
    fallBackToSandbox = body.includes("4040010") ||
      body.includes("TransactionId not found");
  }
  if (fallBackToSandbox) {
    response = await fetchStatuses(SANDBOX_HOST, transactionId, jwt);
    environmentHint = "Sandbox";
    host = SANDBOX_HOST;
  }

  if (!response.ok) {
    throw new AppStoreLookupError(
      `App Store Server API ${response.status}: ${await response.text()}`,
      response.status,
    );
  }

  const body = (await response.json()) as StatusResponse;
  const latest = await findRequestedEntry(body, transactionId, host, jwt);
  if (!latest) {
    throw new AppStoreLookupError(
      "Apple bu işlem için abonelik döndürmedi.",
      404,
    );
  }

  const txn = decodeJwsPayload<AppleTransactionInfo>(
    latest.signedTransactionInfo,
  );
  const renewal = latest.signedRenewalInfo
    ? decodeJwsPayload<AppleRenewalInfo>(latest.signedRenewalInfo)
    : {};

  const status = mapStatus(latest.status, txn);

  // Grace period'da gerçek erişim sonu, yenileme bilgisindeki grace bitişidir.
  const expiresMs = status === "grace"
    ? (renewal.gracePeriodExpiresDate ?? txn.expiresDate)
    : txn.expiresDate;

  return {
    originalTransactionId: latest.originalTransactionId ??
      txn.originalTransactionId,
    latestTransactionId: txn.transactionId,
    productId: txn.productId,
    status,
    expiresAt: toIso(expiresMs),
    purchasedAt: toIso(txn.purchaseDate),
    autoRenew: renewal.autoRenewStatus === 1,
    environment: txn.environment ?? body.environment ?? environmentHint,
    appAccountToken: txn.appAccountToken ?? null,
    bundleId: txn.bundleId ?? null,
    raw: {
      appleStatus: latest.status,
      transaction: txn as unknown as Record<string, unknown>,
      renewal: renewal as unknown as Record<string, unknown>,
    },
  };
}

export type SnapshotRejectionReason =
  | "bundle_mismatch"
  | "product_not_allowed"
  | "environment_not_allowed";

export interface SnapshotValidation {
  ok: boolean;
  reason?: SnapshotRejectionReason;
}

/// Bundle id + product id + environment beyaz listesi (beyaz liste).
///
/// **Neden gerekli:** Apple'dan çözülen bir işlem her zaman BİZİM
/// uygulamamıza ve tanımlı ürünlerimize ait olduğu varsayılamaz — özellikle
/// ileride aynı Apple Developer hesabında başka bir uygulama/ürün eklenirse,
/// ya da bir işlem kimliği yanlışlıkla/kötü niyetle başka bir uygulamanınkiyle
/// karışırsa. Bu kontrol snapshot VERİTABANINA YAZILMADAN önce çağrılmalı;
/// aksi hâlde yanlış bir bundle/ürün için entitlement üretilebilir.
export function validateSnapshot(
  snapshot: Pick<
    SubscriptionSnapshot,
    "bundleId" | "productId" | "environment"
  >,
  rules: { bundleId: string; productIds: ReadonlySet<string> } = {
    bundleId: BUNDLE_ID,
    productIds: ALLOWED_PRODUCT_IDS,
  },
): SnapshotValidation {
  if (snapshot.bundleId !== rules.bundleId) {
    return { ok: false, reason: "bundle_mismatch" };
  }
  if (!rules.productIds.has(snapshot.productId)) {
    return { ok: false, reason: "product_not_allowed" };
  }
  if (!ALLOWED_ENVIRONMENTS.has(snapshot.environment)) {
    return { ok: false, reason: "environment_not_allowed" };
  }
  return { ok: true };
}
