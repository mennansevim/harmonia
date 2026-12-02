// The coach gateway with fakes: no database, no network, no model. Run:
//   deno test -A supabase/functions/tests/coach_test.ts
import { assert, assertEquals } from "jsr:@std/assert@1";
import { CoachDeps, createCoachHandler, promptVersion } from "../_shared/coach_core.ts";

const input = {
  schemaVersion: 1,
  promptVersion,
  skill: "pitch",
  mode: "learning",
  measurementStatus: "valid",
  scores: { accuracy: { status: "measured", value: 72 }, timing: { status: "not_measured" } },
  counts: { matched: 3, missed: 1 },
  errors: ["wrongOctave"],
  allowedNextExercises: ["octave_matching", "interval_up"],
};

function deps(over: Partial<CoachDeps> = {}) {
  const calls: string[] = [];
  const quota = new Map<string, number>();
  const d: CoachDeps = {
    model: "test-model",
    dailyLimit: 2,
    verifyUser: (t) => Promise.resolve(t === "ok" ? "u1" : null),
    takeQuota: (u, lim) => {
      const n = (quota.get(u) ?? 0) + 1;
      if (n > lim) return Promise.resolve(false);
      quota.set(u, n);
      return Promise.resolve(true);
    },
    complete: (_s, user) => {
      calls.push(user);
      return Promise.resolve({
        schemaVersion: 1,
        summary: "Notayı bir oktav aşağı söyledin. Aynı notayı hedef oktavda dene.",
        nextExerciseId: "octave_matching",
      });
    },
    ...over,
  };
  return { d, calls };
}

const post = (body: unknown, token = "ok") =>
  new Request("http://local/coach", {
    method: "POST",
    headers: { authorization: `Bearer ${token}` },
    body: JSON.stringify(body),
  });

Deno.test("a valid request gets a checked reply", async () => {
  const { d, calls } = deps();
  const res = await createCoachHandler(d)(post({ input, locale: "tr" }));
  assertEquals(res.status, 200);
  const body = await res.json();
  assertEquals(body.reply.nextExerciseId, "octave_matching");
  // Only the contract's payload reaches the model.
  assertEquals(JSON.parse(calls[0]), input);
});

Deno.test("no model configured: 503 before anything else", async () => {
  const { d, calls } = deps({ model: null });
  const res = await createCoachHandler(d)(post({ input, locale: "tr" }));
  assertEquals(res.status, 503);
  assertEquals(calls.length, 0);
});

Deno.test("not signed in: 401", async () => {
  const { d } = deps();
  assertEquals((await createCoachHandler(d)(post({ input, locale: "tr" }, "bad"))).status, 401);
});

Deno.test("free text, extra keys or an unknown language are refused", async () => {
  const { d, calls } = deps();
  const h = createCoachHandler(d);
  for (const body of [
    { input: { ...input, note: "my name is Ayşe" }, locale: "tr" },
    { input: { ...input, errors: ["has spaces in it"] }, locale: "tr" },
    { input: { ...input, scores: { accuracy: { status: "measured", value: 140 } } }, locale: "tr" },
    { input, locale: "de" },
  ]) {
    assertEquals((await h(post(body))).status, 400);
  }
  assertEquals(calls.length, 0);
});

Deno.test("the daily limit holds", async () => {
  const { d } = deps();
  const h = createCoachHandler(d);
  assertEquals((await h(post({ input, locale: "tr" }))).status, 200);
  assertEquals((await h(post({ input, locale: "tr" }))).status, 200);
  assertEquals((await h(post({ input, locale: "tr" }))).status, 429);
});

Deno.test("a reply that breaks the rules is not passed on", async () => {
  for (const [reply, reason] of [
    [{ schemaVersion: 1, summary: "Skorun %72." }, "forbiddenClaim"],
    [{ schemaVersion: 1, summary: "ok", score: 72 }, "scoreField"],
    [{ schemaVersion: 1, summary: "ok", nextExerciseId: "made_up" }, "unknownExercise"],
    [{ schemaVersion: 1, summary: "x".repeat(281) }, "tooLong"],
    [{ summary: "ok" }, "malformed"],
  ] as const) {
    const { d } = deps({ complete: () => Promise.resolve(reply) });
    const res = await createCoachHandler(d)(post({ input, locale: "tr" }));
    assertEquals(res.status, 502);
    assertEquals((await res.json()).reason, reason);
  }
});

Deno.test("no praise for a take that could not be measured", async () => {
  const { d } = deps({
    complete: () => Promise.resolve({ schemaVersion: 1, summary: "Harika iş!" }),
  });
  const res = await createCoachHandler(d)(
    post({ input: { ...input, measurementStatus: "invalid" }, locale: "tr" }),
  );
  assertEquals((await res.json()).reason, "praiseOnInvalid");
});

Deno.test("a model failure is a 502, with no detail leaked", async () => {
  const { d } = deps({ complete: () => Promise.reject(new Error("key sk-123 invalid")) });
  const res = await createCoachHandler(d)(post({ input, locale: "en" }));
  assertEquals(res.status, 502);
  assert(!(await res.text()).includes("sk-123"));
});

Deno.test("the progress card summary passes the same contract", async () => {
  const progress = {
    schemaVersion: 1,
    promptVersion,
    skill: "interval",
    mode: "progress_summary",
    measurementStatus: "valid",
    scores: {
      timing: { status: "not_measured" },
      accuracy: { status: "measured", value: 60 },
      memory: { status: "not_measured" },
    },
    counts: { matched: 6, missed: 4 },
    errors: [],
    allowedNextExercises: ["chord", "interval", "pitch"],
  };
  const { d } = deps({
    complete: () =>
      Promise.resolve({
        schemaVersion: 1,
        summary: "Aralıklarda dörtlü ile beşliyi yan yana dinleyerek çalış.",
        nextExerciseId: "interval",
      }),
  });
  const res = await createCoachHandler(d)(post({ input: progress, locale: "tr" }));
  assertEquals(res.status, 200);
  assertEquals((await res.json()).reply.nextExerciseId, "interval");
});
