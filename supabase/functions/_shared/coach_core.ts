// AI coach gateway (STRAT-03 Faz 4, AI-01). The app never holds an API key.
//
//   POST /coach  (signed in)  body: {input: CoachInput payload, locale}
//     200 {reply: {schemaVersion: 1, summary, nextExerciseId?}}
//     400 bad input · 401 not signed in · 429 daily limit
//     503 no model configured · 502 the model failed or broke the rules
//
// The payload is exactly what lib/domain/coach/coach_contract.dart builds:
// statuses, rounded measured values, counts, error codes and an allow-list
// of next exercises. No audio, no free text, no identity reaches the model.
// The reply is checked here with the same rules as the app's validator; the
// app checks it again and falls back to its own text on any failure. The
// model never sets a score, a pass, a voice type or a ranking.

export interface CoachDeps {
  /// The signed-in user's id for a bearer token, or null.
  verifyUser(token: string): Promise<string | null>;
  /// Takes one call from today's quota; false when it is used up.
  takeQuota(userId: string, limit: number): Promise<boolean>;
  /// One model call; returns the parsed JSON object it produced.
  complete(system: string, user: string): Promise<unknown>;
  /// Null when no model is configured (no key, or K7 not decided).
  model: string | null;
  dailyLimit: number;
}

export const promptVersion = "coach-prompt-2";
export const maxSummaryChars = 280;

const json = (body: unknown, status = 200) => Response.json(body, { status });

const payloadKeys = new Set([
  "schemaVersion",
  "promptVersion",
  "skill",
  "mode",
  "measurementStatus",
  "scores",
  "counts",
  "errors",
  "allowedNextExercises",
]);
const word = /^[A-Za-z0-9_.-]{1,60}$/;

/// The payload, if it has exactly the contract's shape; null otherwise.
export function checkInput(raw: unknown): Record<string, unknown> | null {
  if (typeof raw !== "object" || raw === null || Array.isArray(raw)) return null;
  const p = raw as Record<string, unknown>;
  for (const k of Object.keys(p)) if (!payloadKeys.has(k)) return null;
  if (p.schemaVersion !== 1 || p.promptVersion !== promptVersion) return null;
  for (const k of ["skill", "mode", "measurementStatus"]) {
    if (typeof p[k] !== "string" || !word.test(p[k] as string)) return null;
  }
  const scores = p.scores as Record<string, unknown> | undefined;
  if (typeof scores !== "object" || scores === null) return null;
  for (const [k, v] of Object.entries(scores)) {
    if (!["timing", "accuracy", "memory"].includes(k)) return null;
    const m = v as Record<string, unknown>;
    if (typeof m !== "object" || m === null) return null;
    if (m.status === "measured") {
      if (!Number.isInteger(m.value) || (m.value as number) < 0 ||
        (m.value as number) > 100 || Object.keys(m).length !== 2) return null;
    } else if (typeof m.status !== "string" || !word.test(m.status) ||
      Object.keys(m).length !== 1) return null;
  }
  const counts = p.counts as Record<string, unknown> | undefined;
  if (typeof counts !== "object" || counts === null) return null;
  for (const [k, v] of Object.entries(counts)) {
    if (!["matched", "missed", "extra", "early", "late"].includes(k)) return null;
    if (!Number.isInteger(v) || (v as number) < 0 || (v as number) > 10000) return null;
  }
  for (const k of ["errors", "allowedNextExercises"]) {
    const list = p[k];
    if (!Array.isArray(list) || list.length > 30) return null;
    if (!list.every((e) => typeof e === "string" && word.test(e))) return null;
  }
  return p;
}

// Claims the coach may never make, per language. A language without a list
// gets no AI text at all: the app shows its own fallback.
const forbidden: Record<string, RegExp> = {
  tr: /(%\s*\d|\d+\s*%|hazırsın|garanti|kesin kazan|eğitimci olarak|öğretmenin olarak|ses tel|nodül|hastalık|teşhis|doktor|puanın|skorun)/i,
  en: /(%\s*\d|\d+\s*%|you are ready|guarantee|as your (teacher|educator|coach)|vocal (cord|fold)|nodule|disease|diagnos|doctor|your score)/i,
};
const praise: Record<string, RegExp> = {
  tr: /(harika|mükemmel|doğru söyledin|başardın|tebrik)/i,
  en: /(great job|perfect|excellent|well done|you nailed|congrat)/i,
};

export const coachLocales = Object.keys(forbidden);

export type Rejection =
  | "malformed"
  | "scoreField"
  | "unknownExercise"
  | "tooLong"
  | "forbiddenClaim"
  | "praiseOnInvalid"
  | "language";

/// The same rules as CoachReplyValidator in the app.
export function checkReply(
  raw: unknown,
  input: Record<string, unknown>,
  locale: string,
): { reply: Record<string, unknown> } | { rejected: Rejection } {
  if (!forbidden[locale]) return { rejected: "language" };
  if (typeof raw !== "object" || raw === null || Array.isArray(raw)) {
    return { rejected: "malformed" };
  }
  const r = raw as Record<string, unknown>;
  if (r.schemaVersion !== 1) return { rejected: "malformed" };
  for (const k of Object.keys(r)) {
    if (/score|puan/i.test(k)) return { rejected: "scoreField" };
    if (!["schemaVersion", "summary", "nextExerciseId"].includes(k)) {
      return { rejected: "malformed" };
    }
  }
  const summary = r.summary;
  const next = r.nextExerciseId ?? null;
  if (typeof summary !== "string" || summary.trim() === "") return { rejected: "malformed" };
  if (next !== null && typeof next !== "string") return { rejected: "malformed" };
  if (summary.length > maxSummaryChars) return { rejected: "tooLong" };
  const allowed = input.allowedNextExercises as string[];
  if (next !== null && !allowed.includes(next)) return { rejected: "unknownExercise" };
  if (forbidden[locale].test(summary)) return { rejected: "forbiddenClaim" };
  const measured = input.measurementStatus === "valid";
  if (!measured && praise[locale].test(summary)) return { rejected: "praiseOnInvalid" };
  return {
    reply: {
      schemaVersion: 1,
      summary: summary.trim(),
      ...(next === null ? {} : { nextExerciseId: next }),
    },
  };
}

export function systemPrompt(locale: string): string {
  const language = locale === "tr" ? "Turkish" : "English";
  return [
    "You explain one finished ear-training or singing exercise to a learner.",
    "The measurement is done; you never change, invent or mention a score,",
    "a percentage, a pass or fail, a voice type, a ranking or readiness.",
    "Name at most one main error and at most one next exercise, chosen only",
    "from allowedNextExercises. Evidence first, then the suggestion.",
    "No medical or vocal-health claims. Never speak as a teacher or educator.",
    "If mode is 'progress_summary', the input is the learner's weakest",
    "listening skill so far (tap answers, first try), not one exercise:",
    "explain what to practise there and suggest one allowed exercise.",
    "If measurementStatus is not 'valid', say the take could not be measured",
    "and do not praise. Be kind, concrete and short (under 280 characters).",
    `Write in ${language}. Reply only with JSON: ` +
    '{"schemaVersion":1,"summary":"...","nextExerciseId":"..." or omitted}.',
  ].join(" ");
}

export function createCoachHandler(deps: CoachDeps) {
  return async (req: Request): Promise<Response> => {
    if (req.method !== "POST") return json({ error: "not found" }, 404);
    if (!deps.model) return json({ error: "coach unavailable" }, 503);
    const token = (req.headers.get("authorization") ?? "").replace(/^Bearer /i, "");
    const userId = token ? await deps.verifyUser(token) : null;
    if (!userId) return json({ error: "not signed in" }, 401);

    let body: Record<string, unknown>;
    try {
      body = await req.json();
    } catch {
      return json({ error: "bad input" }, 400);
    }
    const input = checkInput(body?.input);
    const locale = typeof body?.locale === "string" ? body.locale : "";
    if (!input || !coachLocales.includes(locale)) {
      return json({ error: "bad input" }, 400);
    }
    if (!(await deps.takeQuota(userId, deps.dailyLimit))) {
      return json({ error: "daily limit" }, 429);
    }
    let raw: unknown;
    try {
      raw = await deps.complete(systemPrompt(locale), JSON.stringify(input));
    } catch (e) {
      // Only our own status line is logged: an upstream message may echo a
      // key or the request.
      const m = e instanceof Error && /^model \d{3}$/.test(e.message)
        ? e.message
        : "error";
      console.error("coach model failed:", m);
      return json({ error: "model failed" }, 502);
    }
    const checked = checkReply(raw, input, locale);
    if ("rejected" in checked) {
      return json({ error: "reply rejected", reason: checked.rejected }, 502);
    }
    return json({ reply: checked.reply });
  };
}
