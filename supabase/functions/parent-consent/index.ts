// Deployed wiring of parental consent (CONSENT-01). Contract:
// ../_shared/consent_core.ts and ../../PARENTAL_CONSENT.md.
// Env: RESEND_API_KEY, CONSENT_FROM_EMAIL, CONSENT_RATE_LIMIT_SECRET (all
// required to send; otherwise POST answers 503 email_not_configured),
// FUNCTIONS_PUBLIC_URL (already set),
// CONSENT_PAGE_URL (optional; default https://vocalart.app/veli-onayi.html —
// hosted functions do not serve HTML; set it to "function" to link to this
// function's own page on a local stack), CONSENT_ALLOWED_ORIGIN (optional,
// default https://vocalart.app), PRIVACY_URL (optional).
import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import {
  type ConsentRow,
  createConsentHandler,
  recipientRateLimitKey,
} from "../_shared/consent_core.ts";
import { admin, anonKey, publicUrl, supabaseUrl } from "../_shared/env.ts";

const env = (k: string) => Deno.env.get(k) ?? "";
const resendKey = env("RESEND_API_KEY");
const from = env("CONSENT_FROM_EMAIL");
const rateLimitSecret = env("CONSENT_RATE_LIMIT_SECRET");
const pageUrl = env("CONSENT_PAGE_URL") ||
  "https://vocalart.app/veli-onayi.html";
const functionUrl = `${publicUrl}/parent-consent`;

const verifier = createClient(supabaseUrl, anonKey, {
  auth: { persistSession: false, autoRefreshToken: false },
});

Deno.serve(createConsentHandler({
  async verifyUser(jwt) {
    const { data } = await verifier.auth.getUser(jwt);
    return data.user
      ? { id: data.user.id, email: data.user.email ?? null }
      : null;
  },
  async row(userId) {
    const { data, error } = await admin.from("account_age")
      .select("birth_year, status, sends_day, sends_today, last_sent_at")
      .eq("user_id", userId).maybeSingle();
    if (error) throw error;
    if (!data) return null;
    return {
      birthYear: data.birth_year,
      status: data.status,
      sendsDay: data.sends_day,
      sendsToday: data.sends_today,
      lastSentAt: data.last_sent_at,
    } as ConsentRow;
  },
  async recordSend(userId, hash, recipientKey, masked, version, ttlDays) {
    const { data, error } = await admin.rpc("_consent_record_send", {
      u: userId,
      hash,
      recipient_key_arg: recipientKey,
      masked,
      version,
      ttl: `${ttlDays} days`,
      max_per_day: 3,
      max_per_recipient_day: 6,
      cooldown_s: 60,
    });
    if (error) throw error;
    return data;
  },
  recipientKey: (email, now) =>
    recipientRateLimitKey(email, rateLimitSecret, now),
  async lookup(hash) {
    const { data, error } = await admin.rpc("_consent_lookup", { hash });
    if (error) throw error;
    const r = (data as Array<{ state: string; expires_at: string | null }>)[0];
    return { state: r?.state ?? "invalid", expiresAt: r?.expires_at ?? null };
  },
  async confirm(hash) {
    const { data, error } = await admin.rpc("_consent_confirm", { hash });
    if (error) throw error;
    return data as string;
  },
  sendEmail: resendKey && from && rateLimitSecret
    ? async (to, mail) => {
      const res = await fetch("https://api.resend.com/emails", {
        method: "POST",
        headers: {
          Authorization: `Bearer ${resendKey}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ from, to: [to], ...mail }),
      });
      if (!res.ok) throw new Error(`resend ${res.status}`);
    }
    : null,
  linkFor: (token) =>
    pageUrl === "function"
      ? `${functionUrl}?token=${encodeURIComponent(token)}`
      : `${pageUrl}#token=${encodeURIComponent(token)}`,
  confirmUrl: `${functionUrl}/confirm`,
  privacyUrl: env("PRIVACY_URL") || "https://vocalart.app/gizlilik.html",
  allowedOrigin: env("CONSENT_ALLOWED_ORIGIN") || "https://vocalart.app",
  now: () => new Date(),
}));
