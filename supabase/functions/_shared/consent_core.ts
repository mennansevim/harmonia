// Parental consent (CONSENT-01). Pure rules + the parent-consent handler.
// No env/network here; index.ts wires Supabase and Resend.
//
//   POST /parent-consent            (Authorization: Bearer <user JWT>)
//        {"parentEmail": "...", "parentName"?: "..."}
//        200 {status:"pending", parentEmailMasked, expiresAt}
//   POST /parent-consent/status     {"token": "..."} → 200 {state, expiresAt}
//   POST /parent-consent/confirm    {"token": "..."} → 200 {result}
//        (form-urlencoded token=... → HTML result page, local stack)
//   GET  /parent-consent?token=...  HTML page with a Confirm button (local
//        stack; hosted Supabase does not serve HTML, the e-mail then links to
//        site/veli-onayi.html#token=..., which calls status/confirm).
//
// Nothing is confirmed on GET: mail scanners prefetch links.

export const CONSENT_VERSION = "2026-11-16";
export const TOKEN_TTL_DAYS = 7;
export const MAX_SENDS_PER_DAY = 3;
export const MAX_SENDS_PER_RECIPIENT_DAY = 6;
export const COOLDOWN_SECONDS = 60;
export const MIN_AGE = 13;
export const ADULT_AGE = 18;
const NAME_MAX = 80;

// ------------------------------------------------------------------ rules

export type AgeBand = "under13" | "minor" | "adult";

/// Calendar-year difference in UTC; the same rule as SQL `_age_of`.
export function ageFromBirthYear(birthYear: number, now: Date): number {
  return now.getUTCFullYear() - birthYear;
}

export function ageBand(birthYear: number, now: Date): AgeBand {
  const age = ageFromBirthYear(birthYear, now);
  if (age < MIN_AGE) return "under13";
  return age >= ADULT_AGE ? "adult" : "minor";
}

function toBase64Url(bytes: Uint8Array): string {
  let binary = "";
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(
    /=+$/,
    "",
  );
}

/// 32 random bytes, URL-safe. Only its hash is stored.
export function newToken(): string {
  return toBase64Url(crypto.getRandomValues(new Uint8Array(32)));
}

export async function hashToken(token: string): Promise<string> {
  const digest = await crypto.subtle.digest(
    "SHA-256",
    new TextEncoder().encode(token),
  );
  return [...new Uint8Array(digest)]
    .map((b) => b.toString(16).padStart(2, "0")).join("");
}

/// Stable, non-reversible recipient key for cross-account delivery limits.
/// A dedicated server secret prevents offline guessing of common addresses.
export async function recipientRateLimitKey(
  email: string,
  secret: string,
  day: Date,
): Promise<string> {
  if (!secret) throw new Error("recipient_rate_limit_secret_missing");
  const key = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    "HMAC",
    key,
    new TextEncoder().encode(
      `${day.toISOString().slice(0, 10)}|${normalizeEmail(email)}`,
    ),
  );
  return [...new Uint8Array(signature)]
    .map((b) => b.toString(16).padStart(2, "0")).join("");
}

/// Plausible token shape; anything else is "invalid" without a DB call.
export function tokenLooksValid(token: string): boolean {
  return /^[A-Za-z0-9_-]{43}$/.test(token);
}

export function normalizeEmail(email: string): string {
  return email.trim().toLowerCase();
}

export function isValidEmail(email: string): boolean {
  return email.length <= 254 &&
    /^[^\s@<>()"',;:]+@[^\s@<>()"',;:]+\.[a-z]{2,}$/i.test(email);
}

/// "veli@gmail.com" → "v***@g***.com". Kept for the child's screen; the full
/// address is not stored.
export function maskEmail(email: string): string {
  const [local, domain = ""] = normalizeEmail(email).split("@");
  const dot = domain.lastIndexOf(".");
  const host = dot > 0 ? domain.slice(0, dot) : domain;
  const tld = dot > 0 ? domain.slice(dot) : "";
  return `${local.slice(0, 1)}***@${host.slice(0, 1)}***${tld}`;
}

export interface SendState {
  sendsDay: string | null; // YYYY-MM-DD (UTC)
  sendsToday: number;
  lastSentAt: string | null;
}

export type SendCheck =
  | { ok: true }
  | {
    ok: false;
    reason: "cooldown" | "daily_limit";
    retryAfterSeconds: number;
  };

/// Pre-check of the rate limit (SQL `_consent_record_send` enforces the same
/// rule under a row lock).
export function checkSendAllowed(
  s: SendState,
  now: Date,
  maxPerDay = MAX_SENDS_PER_DAY,
  cooldownSeconds = COOLDOWN_SECONDS,
): SendCheck {
  if (s.lastSentAt) {
    const since = (now.getTime() - Date.parse(s.lastSentAt)) / 1000;
    if (since < cooldownSeconds) {
      return {
        ok: false,
        reason: "cooldown",
        retryAfterSeconds: Math.ceil(cooldownSeconds - since),
      };
    }
  }
  const today = now.toISOString().slice(0, 10);
  if (s.sendsDay === today && s.sendsToday >= maxPerDay) {
    const midnight = Date.UTC(
      now.getUTCFullYear(),
      now.getUTCMonth(),
      now.getUTCDate() + 1,
    );
    return {
      ok: false,
      reason: "daily_limit",
      retryAfterSeconds: Math.ceil((midnight - now.getTime()) / 1000),
    };
  }
  return { ok: true };
}

export function expiresAtFrom(now: Date, days = TOKEN_TTL_DAYS): Date {
  return new Date(now.getTime() + days * 24 * 3600 * 1000);
}

export function isExpired(expiresAt: string | null, now: Date): boolean {
  return !expiresAt || Date.parse(expiresAt) <= now.getTime();
}

export function escapeHtml(value: string): string {
  return value.replace(/&/g, "&amp;").replace(/</g, "&lt;")
    .replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}

export function cleanName(name: unknown): string {
  if (typeof name !== "string") return "";
  // deno-lint-ignore no-control-regex
  return name.replace(/[\u0000-\u001f\u007f]/g, " ").trim().slice(0, NAME_MAX);
}

// ------------------------------------------------------------------ texts

export interface ConsentMail {
  subject: string;
  html: string;
  text: string;
}

export function consentEmail(
  opts: {
    parentName: string;
    link: string;
    privacyUrl: string;
    expiresAt: Date;
  },
): ConsentMail {
  const date = opts.expiresAt.toISOString().slice(0, 10);
  const hi = opts.parentName ? `Merhaba ${opts.parentName},` : "Merhaba,";
  const hiEn = opts.parentName ? `Hello ${opts.parentName},` : "Hello,";
  const tr = [
    hi,
    "Çocuğunuz Vocalart'ta (şan ve koro çalışma uygulaması) bir hesap açtı ve sizi veli olarak gösterdi. Hesapla çevrimiçi koroya katılabilir ve Premium aboneliği alabilir; bu özellikler sizin onayınızı bekliyor.",
    "Hesap e-posta adresini, koroda görünen adı, partiyi, koroya gönderilen kayıtları ve yazılı geri bildirimleri, doğum yılını ve abonelik durumunu işler. Hesapsız çalışma telefonda kalır.",
    `Onaylamak için bağlantıyı açıp "Onaylıyorum" düğmesine basın (${date} tarihine kadar geçerli): ${opts.link}`,
    `Gizlilik: ${opts.privacyUrl} · Bu isteği siz yapmadıysanız e-postayı yok sayın; onay verilmez.`,
  ];
  const en = [
    hiEn,
    "Your child created an account in Vocalart (a singing and choir practice app) and named you as their parent. The account lets them join an online choir and buy Premium; these features wait for your confirmation.",
    "The account processes the e-mail address, the name shown in the choir, the voice part, recordings and written feedback sent to the choir, the birth year and subscription status. Practice without an account stays on the phone.",
    `To confirm, open the link and press "I confirm" (valid until ${date}): ${opts.link}`,
    `Privacy: ${opts.privacyUrl} · If you did not expect this, ignore the e-mail; nothing is confirmed.`,
  ];
  const p = (s: string) => `<p>${escapeHtml(s)}</p>`;
  const button = `<p><a href="${
    escapeHtml(opts.link)
  }">Onay sayfasını aç / Open the confirmation page</a></p>`;
  return {
    subject: "Vocalart: veli onayı / parental consent",
    text: [...tr, "", "---", "", ...en].join("\n\n"),
    html: `<div lang="tr">${
      tr.map(p).join("")
    }${button}</div><hr><div lang="en">${en.map(p).join("")}</div>`,
  };
}

export type PageState =
  | "pending"
  | "confirmed"
  | "already_confirmed"
  | "expired"
  | "revoked"
  | "invalid";

const PAGE_TEXT: Record<PageState, [string, string]> = {
  pending: [
    "Çocuğunuz Vocalart'ta hesap açtı. Onayınızla çevrimiçi koroya katılabilir ve Premium alabilir. Hesap e-posta adresini, koroda görünen adı, partiyi, koroya gönderilen kayıtları ve geri bildirimleri, doğum yılını ve abonelik durumunu işler.",
    "Your child created a Vocalart account. With your confirmation they can join an online choir and buy Premium. The account processes the e-mail address, choir display name, voice part, recordings and feedback sent to the choir, birth year and subscription status.",
  ],
  confirmed: [
    "Onayınız kaydedildi. Teşekkürler.",
    "Your consent is recorded. Thank you.",
  ],
  already_confirmed: [
    "Bu hesap zaten onaylanmış.",
    "This account is already confirmed.",
  ],
  expired: [
    "Bağlantının süresi dolmuş. Çocuğunuz uygulamadan yeni bağlantı isteyebilir.",
    "This link has expired. Your child can ask for a new one in the app.",
  ],
  revoked: ["Bu onay geri alınmış.", "This consent was withdrawn."],
  invalid: [
    "Bağlantı geçersiz ya da yenisi gönderilmiş. En son gelen e-postadaki bağlantıyı kullanın.",
    "This link is not valid or a newer one was sent. Use the link in the latest e-mail.",
  ],
};

export function consentPage(
  state: PageState,
  opts: { token?: string; confirmUrl: string; privacyUrl: string },
): string {
  const [tr, en] = PAGE_TEXT[state];
  const form = state === "pending" && opts.token
    ? `<form method="post" action="${escapeHtml(opts.confirmUrl)}">
<input type="hidden" name="token" value="${escapeHtml(opts.token)}">
<button type="submit">Onaylıyorum / I confirm</button></form>`
    : "";
  return `<!doctype html><html lang="tr"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1"><meta name="robots" content="noindex">
<title>Vocalart — Veli onayı</title></head><body><main>
<h1>Vocalart — Veli onayı / Parental consent</h1>
<p>${escapeHtml(tr)}</p><p lang="en">${escapeHtml(en)}</p>${form}
<p><a href="${escapeHtml(opts.privacyUrl)}">Gizlilik / Privacy</a></p>
</main></body></html>`;
}

// ---------------------------------------------------------------- handler

export interface ConsentRow {
  birthYear: number;
  status: "not_required" | "pending" | "confirmed" | "revoked";
  sendsDay: string | null;
  sendsToday: number;
  lastSentAt: string | null;
}

export type RecordResult =
  | "ok"
  | "undeclared"
  | "not_required"
  | "already_confirmed"
  | "revoked"
  | "cooldown"
  | "daily_limit"
  | "recipient_cooldown"
  | "recipient_daily_limit";

export interface ConsentDeps {
  verifyUser(jwt: string): Promise<{ id: string; email: string | null } | null>;
  row(userId: string): Promise<ConsentRow | null>;
  recordSend(
    userId: string,
    hash: string,
    recipientKey: string,
    masked: string,
    version: string,
    ttlDays: number,
  ): Promise<RecordResult>;
  recipientKey(email: string, now: Date): Promise<string>;
  lookup(hash: string): Promise<{ state: string; expiresAt: string | null }>;
  confirm(hash: string): Promise<string>;
  /// null when e-mail delivery or its keyed recipient limiter is unconfigured.
  sendEmail: ((to: string, mail: ConsentMail) => Promise<void>) | null;
  /// Link base the token is appended to: `<base>#token=` for a site page,
  /// `<base>?token=` for the function itself.
  linkFor(token: string): string;
  confirmUrl: string;
  privacyUrl: string;
  allowedOrigin: string;
  now(): Date;
}

export function createConsentHandler(deps: ConsentDeps) {
  const cors = {
    "Access-Control-Allow-Origin": deps.allowedOrigin,
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    "Access-Control-Allow-Headers":
      "Authorization, Content-Type, apikey, x-client-info",
    "Vary": "Origin",
  };
  const json = (body: unknown, status = 200) =>
    new Response(JSON.stringify(body), {
      status,
      headers: { ...cors, "Content-Type": "application/json" },
    });
  const html = (body: string, status = 200) =>
    new Response(body, {
      status,
      headers: {
        "Content-Type": "text/html; charset=utf-8",
        "Cache-Control": "no-store",
        "Referrer-Policy": "no-referrer",
      },
    });

  const toRecordError: Record<Exclude<RecordResult, "ok">, [string, number]> = {
    undeclared: ["birth_year_required", 409],
    not_required: ["consent_not_required", 409],
    already_confirmed: ["already_confirmed", 409],
    revoked: ["consent_revoked", 409],
    cooldown: ["rate_limited", 429],
    daily_limit: ["rate_limited", 429],
    recipient_cooldown: ["rate_limited", 429],
    recipient_daily_limit: ["rate_limited", 429],
  };

  async function request(req: Request): Promise<Response> {
    const auth = req.headers.get("Authorization") ?? "";
    if (!/^Bearer\s+\S/i.test(auth)) {
      return json({ error: "unauthorized" }, 401);
    }
    const user = await deps.verifyUser(auth.replace(/^Bearer\s+/i, ""))
      .catch(() => null);
    if (!user) return json({ error: "unauthorized" }, 401);

    let body: Record<string, unknown>;
    try {
      body = await req.json();
      if (!body || typeof body !== "object") throw new Error();
    } catch {
      return json({ error: "invalid_json" }, 400);
    }
    const email = normalizeEmail(
      typeof body.parentEmail === "string" ? body.parentEmail : "",
    );
    if (!isValidEmail(email)) {
      return json({ error: "parent_email_invalid" }, 400);
    }
    if (user.email && normalizeEmail(user.email) === email) {
      return json({ error: "parent_email_same_as_account" }, 400);
    }
    if (!deps.sendEmail) return json({ error: "email_not_configured" }, 503);

    const now = deps.now();
    const row = await deps.row(user.id);
    if (!row) return json({ error: "birth_year_required" }, 409);
    if (ageBand(row.birthYear, now) === "adult") {
      return json({ error: "consent_not_required" }, 409);
    }
    if (row.status === "confirmed") {
      return json({ error: "already_confirmed" }, 409);
    }
    if (row.status === "revoked") {
      return json({ error: "consent_revoked" }, 409);
    }
    const check = checkSendAllowed(row, now);
    if (!check.ok) {
      return json({
        error: "rate_limited",
        reason: check.reason,
        retryAfterSeconds: check.retryAfterSeconds,
      }, 429);
    }

    const token = newToken();
    const masked = maskEmail(email);
    const result = await deps.recordSend(
      user.id,
      await hashToken(token),
      await deps.recipientKey(email, now),
      masked,
      CONSENT_VERSION,
      TOKEN_TTL_DAYS,
    );
    if (result !== "ok") {
      const [code, status] = toRecordError[result];
      return json(
        status === 429 ? { error: code, reason: result } : { error: code },
        status,
      );
    }
    const expiresAt = expiresAtFrom(now);
    try {
      await deps.sendEmail(
        email,
        consentEmail({
          parentName: cleanName(body.parentName),
          link: deps.linkFor(token),
          privacyUrl: deps.privacyUrl,
          expiresAt,
        }),
      );
    } catch (e) {
      console.error("consent_email_failed", e instanceof Error ? e.message : e);
      return json({ error: "email_send_failed" }, 502);
    }
    return json({
      status: "pending",
      parentEmailMasked: masked,
      expiresAt: expiresAt.toISOString(),
    });
  }

  async function tokenFrom(req: Request): Promise<string> {
    const type = req.headers.get("Content-Type") ?? "";
    if (type.includes("application/x-www-form-urlencoded")) {
      return String(new URLSearchParams(await req.text()).get("token") ?? "");
    }
    const body = await req.json().catch(() => null);
    return typeof body?.token === "string" ? body.token : "";
  }

  async function stateOf(token: string) {
    if (!tokenLooksValid(token)) return { state: "invalid", expiresAt: null };
    const r = await deps.lookup(await hashToken(token));
    return {
      state: r.state,
      expiresAt: r.state === "pending" ? r.expiresAt : null,
    };
  }

  async function confirmToken(token: string): Promise<PageState> {
    if (!tokenLooksValid(token)) return "invalid";
    const r = await deps.confirm(await hashToken(token));
    return (r in PAGE_TEXT ? r : "invalid") as PageState;
  }

  return async (req: Request): Promise<Response> => {
    const url = new URL(req.url);
    const path = url.pathname.replace(/^.*\/parent-consent/, "").replace(
      /\/$/,
      "",
    );
    const isForm = (req.headers.get("Content-Type") ?? "")
      .includes("application/x-www-form-urlencoded");
    try {
      if (req.method === "OPTIONS") {
        return new Response("ok", { headers: cors });
      }
      if (req.method === "GET" && path === "") {
        const token = url.searchParams.get("token") ?? "";
        const { state } = await stateOf(token);
        return html(consentPage(state as PageState, {
          token,
          confirmUrl: deps.confirmUrl,
          privacyUrl: deps.privacyUrl,
        }));
      }
      if (req.method !== "POST") {
        return json({ error: "method_not_allowed" }, 405);
      }
      if (path === "") return await request(req);
      if (path === "/status") return json(await stateOf(await tokenFrom(req)));
      if (path === "/confirm") {
        const result = await confirmToken(await tokenFrom(req));
        return isForm
          ? html(consentPage(result, {
            confirmUrl: deps.confirmUrl,
            privacyUrl: deps.privacyUrl,
          }))
          : json({ result });
      }
      return json({ error: "not_found" }, 404);
    } catch (e) {
      console.error("consent_unexpected", e instanceof Error ? e.message : e);
      return json({ error: "storage_failed" }, 500);
    }
  };
}
