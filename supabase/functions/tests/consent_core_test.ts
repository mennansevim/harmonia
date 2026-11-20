// Parental consent rules and the parent-consent handler with fakes. No
// network, no database. Run: cd supabase/functions && deno test -A tests/
import { assert, assertEquals, assertMatch } from "jsr:@std/assert@1";
import {
  ageBand,
  ageFromBirthYear,
  checkSendAllowed,
  cleanName,
  consentEmail,
  type ConsentMail,
  consentPage,
  type ConsentRow,
  createConsentHandler,
  escapeHtml,
  expiresAtFrom,
  hashToken,
  isExpired,
  isValidEmail,
  maskEmail,
  newToken,
  recipientRateLimitKey,
  type RecordResult,
  tokenLooksValid,
} from "../_shared/consent_core.ts";

const NOW = new Date("2026-11-16T12:00:00.000Z");

Deno.test("age band by calendar year; boundaries match SQL _age_of", () => {
  assertEquals(ageFromBirthYear(2010, NOW), 16);
  assertEquals(ageBand(2014, NOW), "under13"); // 12
  assertEquals(ageBand(2013, NOW), "minor"); // 13
  assertEquals(ageBand(2009, NOW), "minor"); // 17
  assertEquals(ageBand(2008, NOW), "adult"); // 18
  assertEquals(ageBand(1980, NOW), "adult");
  // A minor turns adult on 1 January, not on a stored flag.
  assertEquals(ageBand(2009, new Date("2027-01-01T00:00:00Z")), "adult");
});

Deno.test("token: 32 random bytes, only the SHA-256 hash is kept", async () => {
  const a = newToken();
  const b = newToken();
  assert(a !== b);
  assert(tokenLooksValid(a));
  assertEquals(a.length, 43);
  assertEquals(
    await hashToken("abc"),
    "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
  );
  assertMatch(await hashToken(a), /^[0-9a-f]{64}$/);
  assert(!tokenLooksValid("kisa"));
  assert(!tokenLooksValid(a + "<"));
});

Deno.test("recipient rate-limit key is normalized, keyed and stable", async () => {
  const a = await recipientRateLimitKey(
    " Veli@Gmail.com ",
    "test-secret",
    NOW,
  );
  const b = await recipientRateLimitKey("veli@gmail.com", "test-secret", NOW);
  const c = await recipientRateLimitKey(
    "veli@gmail.com",
    "other-secret",
    NOW,
  );
  const nextDay = await recipientRateLimitKey(
    "veli@gmail.com",
    "test-secret",
    new Date("2026-11-17T00:00:00Z"),
  );
  assertEquals(a, b);
  assert(a !== c);
  assert(a !== nextDay);
  assertEquals(a.length, 64);
  assert(!a.includes("veli"));
});

Deno.test("e-mail validation and masking", () => {
  assert(isValidEmail("veli@gmail.com"));
  assert(!isValidEmail("veli@gmail"));
  assert(!isValidEmail("a b@c.com"));
  assert(!isValidEmail("<x>@c.com"));
  assertEquals(maskEmail(" Veli.Ad@Gmail.com "), "v***@g***.com");
  assertEquals(maskEmail("a@okul.k12.tr"), "a***@o***.tr");
});

Deno.test("rate limit: 60 s cooldown, 3 sends per UTC day", () => {
  const fresh = { sendsDay: null, sendsToday: 0, lastSentAt: null };
  assertEquals(checkSendAllowed(fresh, NOW), { ok: true });
  assertEquals(
    checkSendAllowed({
      sendsDay: "2026-11-16",
      sendsToday: 1,
      lastSentAt: "2026-11-16T11:59:30.000Z",
    }, NOW),
    { ok: false, reason: "cooldown", retryAfterSeconds: 30 },
  );
  assertEquals(
    checkSendAllowed({
      sendsDay: "2026-11-16",
      sendsToday: 2,
      lastSentAt: "2026-11-16T11:58:00.000Z",
    }, NOW),
    { ok: true },
  );
  assertEquals(
    checkSendAllowed({
      sendsDay: "2026-11-16",
      sendsToday: 3,
      lastSentAt: "2026-11-16T10:00:00.000Z",
    }, NOW),
    { ok: false, reason: "daily_limit", retryAfterSeconds: 12 * 3600 },
  );
  // A new day resets the count.
  assertEquals(
    checkSendAllowed({
      sendsDay: "2026-11-15",
      sendsToday: 3,
      lastSentAt: "2026-11-15T23:00:00.000Z",
    }, NOW),
    { ok: true },
  );
});

Deno.test("expiry: 7 days", () => {
  const exp = expiresAtFrom(NOW);
  assertEquals(exp.toISOString(), "2026-11-23T12:00:00.000Z");
  assert(!isExpired(exp.toISOString(), NOW));
  assert(isExpired(exp.toISOString(), new Date("2026-11-23T12:00:00.000Z")));
  assert(isExpired(null, NOW));
});

Deno.test("HTML is escaped in the e-mail and the page", () => {
  assertEquals(
    escapeHtml(`<a href="x">'&`),
    "&lt;a href=&quot;x&quot;&gt;&#39;&amp;",
  );
  assertEquals(cleanName("  Ayşe\n<b>  "), "Ayşe <b>");
  assertEquals(cleanName("x".repeat(200)).length, 80);
  assertEquals(cleanName(42), "");
  const mail = consentEmail({
    parentName: "<script>",
    link: 'https://vocalart.app/veli-onayi.html#token=a"b',
    privacyUrl: "https://vocalart.app/gizlilik.html",
    expiresAt: expiresAtFrom(NOW),
  });
  assert(!mail.html.includes("<script>"));
  assert(mail.html.includes("&lt;script&gt;"));
  assert(mail.html.includes("token=a&quot;b"));
  assert(mail.text.includes("2026-11-23"));
  const page = consentPage("pending", {
    token: `"><img>`,
    confirmUrl: "/c",
    privacyUrl: "/p",
  });
  assert(!page.includes("<img>"));
  assert(page.includes('method="post"'));
  assert(
    !consentPage("expired", { confirmUrl: "/c", privacyUrl: "/p" }).includes(
      "<form",
    ),
  );
});

// ---------------------------------------------------------------- handler

const KID = "11111111-0000-0000-0000-000000000001";

function world(
  row: ConsentRow | null,
  opts: { mail?: boolean; mailFails?: boolean } = {},
) {
  const sent: Array<{ to: string; mail: ConsentMail }> = [];
  const hashes = new Map<string, string>(); // hash → state
  let recorded: { hash: string; masked: string } | null = null;
  let result: RecordResult = "ok";
  const handler = createConsentHandler({
    verifyUser: (jwt) =>
      Promise.resolve(jwt === "kid" ? { id: KID, email: "cocuk@t.com" } : null),
    row: () => Promise.resolve(row),
    recordSend: (_u, hash, _recipientKey, masked) => {
      recorded = { hash, masked };
      if (result === "ok") hashes.set(hash, "pending");
      return Promise.resolve(result);
    },
    recipientKey: (email, now) =>
      recipientRateLimitKey(email, "test-secret", now),
    lookup: (hash) =>
      Promise.resolve({
        state: hashes.get(hash) ?? "invalid",
        expiresAt: "2026-11-23T12:00:00.000Z",
      }),
    confirm: (hash) => {
      const s = hashes.get(hash);
      if (!s) return Promise.resolve("invalid");
      if (s === "confirmed") return Promise.resolve("already_confirmed");
      hashes.set(hash, "confirmed");
      return Promise.resolve("confirmed");
    },
    sendEmail: opts.mail === false ? null : (to, mail) => {
      if (opts.mailFails) return Promise.reject(new Error("resend 500"));
      sent.push({ to, mail });
      return Promise.resolve();
    },
    linkFor: (t) => `https://vocalart.app/veli-onayi.html#token=${t}`,
    confirmUrl: "http://local/parent-consent/confirm",
    privacyUrl: "https://vocalart.app/gizlilik.html",
    allowedOrigin: "https://vocalart.app",
    now: () => NOW,
  });
  return {
    handler,
    sent,
    get recorded() {
      return recorded;
    },
    setResult(r: RecordResult) {
      result = r;
    },
  };
}

const minor: ConsentRow = {
  birthYear: 2011,
  status: "pending",
  sendsDay: null,
  sendsToday: 0,
  lastSentAt: null,
};

async function send(
  h: (r: Request) => Promise<Response>,
  path: string,
  body: unknown,
  headers: Record<string, string> = {},
) {
  const res = await h(
    new Request(`http://local/parent-consent${path}`, {
      method: "POST",
      headers: { "Content-Type": "application/json", ...headers },
      body: typeof body === "string" ? body : JSON.stringify(body),
    }),
  );
  const type = res.headers.get("Content-Type") ?? "";
  return {
    status: res.status,
    body: type.includes("json") ? await res.json() : await res.text(),
  };
}

const kid = { Authorization: "Bearer kid" };

Deno.test("request: sends a link, stores only hash and masked address", async () => {
  const w = world(minor);
  const r = await send(w.handler, "", {
    parentEmail: "Veli@Gmail.com",
    parentName: "Ayşe",
  }, kid);
  assertEquals(r, {
    status: 200,
    body: {
      status: "pending",
      parentEmailMasked: "v***@g***.com",
      expiresAt: "2026-11-23T12:00:00.000Z",
    },
  });
  assertEquals(w.sent.length, 1);
  assertEquals(w.sent[0].to, "veli@gmail.com");
  const token = w.sent[0].mail.text.match(/#token=([A-Za-z0-9_-]{43})/)![1];
  assertEquals(w.recorded!.hash, await hashToken(token));
  assert(!JSON.stringify(w.recorded).includes("veli@gmail.com"));

  // The page link: status says pending, confirm is idempotent.
  assertEquals((await send(w.handler, "/status", { token })).body, {
    state: "pending",
    expiresAt: "2026-11-23T12:00:00.000Z",
  });
  assertEquals((await send(w.handler, "/confirm", { token })).body, {
    result: "confirmed",
  });
  assertEquals((await send(w.handler, "/confirm", { token })).body, {
    result: "already_confirmed",
  });
  assertEquals((await send(w.handler, "/status", { token: "x" })).body, {
    state: "invalid",
    expiresAt: null,
  });
});

Deno.test("request: error codes", async () => {
  assertEquals(
    await send(world(minor).handler, "", { parentEmail: "v@g.com" }),
    {
      status: 401,
      body: { error: "unauthorized" },
    },
  );
  assertEquals((await send(world(minor).handler, "", "{x", kid)).body, {
    error: "invalid_json",
  });
  assertEquals(
    (await send(world(minor).handler, "", { parentEmail: "yok" }, kid)).body,
    {
      error: "parent_email_invalid",
    },
  );
  assertEquals(
    (await send(world(minor).handler, "", { parentEmail: "COCUK@t.com" }, kid))
      .body,
    { error: "parent_email_same_as_account" },
  );
  assertEquals(
    await send(world(minor, { mail: false }).handler, "", {
      parentEmail: "v@g.com",
    }, kid),
    { status: 503, body: { error: "email_not_configured" } },
  );
  assertEquals(
    await send(world(null).handler, "", { parentEmail: "v@g.com" }, kid),
    {
      status: 409,
      body: { error: "birth_year_required" },
    },
  );
  assertEquals(
    (await send(world({ ...minor, birthYear: 2008 }).handler, "", {
      parentEmail: "v@g.com",
    }, kid))
      .body,
    { error: "consent_not_required" },
  );
  assertEquals(
    (await send(world({ ...minor, status: "confirmed" }).handler, "", {
      parentEmail: "v@g.com",
    }, kid))
      .body,
    { error: "already_confirmed" },
  );
  assertEquals(
    await send(
      world({
        ...minor,
        sendsDay: "2026-11-16",
        sendsToday: 1,
        lastSentAt: "2026-11-16T11:59:50Z",
      })
        .handler,
      "",
      { parentEmail: "v@g.com" },
      kid,
    ),
    {
      status: 429,
      body: {
        error: "rate_limited",
        reason: "cooldown",
        retryAfterSeconds: 50,
      },
    },
  );
  // The database lock is the final word on the limit.
  const raced = world(minor);
  raced.setResult("daily_limit");
  assertEquals(await send(raced.handler, "", { parentEmail: "v@g.com" }, kid), {
    status: 429,
    body: { error: "rate_limited", reason: "daily_limit" },
  });
  assertEquals(raced.sent.length, 0);
  const recipientLimited = world(minor);
  recipientLimited.setResult("recipient_daily_limit");
  assertEquals(
    await send(recipientLimited.handler, "", { parentEmail: "v@g.com" }, kid),
    {
      status: 429,
      body: { error: "rate_limited", reason: "recipient_daily_limit" },
    },
  );
  assertEquals(
    await send(world(minor, { mailFails: true }).handler, "", {
      parentEmail: "v@g.com",
    }, kid),
    { status: 502, body: { error: "email_send_failed" } },
  );
});

Deno.test("GET shows a page and never confirms; form POST confirms", async () => {
  const w = world(minor);
  await send(w.handler, "", { parentEmail: "v@g.com" }, kid);
  const token = w.sent[0].mail.text.match(/#token=([A-Za-z0-9_-]{43})/)![1];
  const page = await w.handler(
    new Request(`http://local/parent-consent?token=${token}`),
  );
  assertEquals(page.headers.get("Content-Type"), "text/html; charset=utf-8");
  assert((await page.text()).includes("<form"));
  assertEquals(
    (await send(w.handler, "/status", { token })).body.state,
    "pending",
  );

  const done = await send(w.handler, "/confirm", `token=${token}`, {
    "Content-Type": "application/x-www-form-urlencoded",
  });
  assert(String(done.body).includes("Onayınız kaydedildi"));
  const bad = await w.handler(
    new Request("http://local/parent-consent?token=%3Cx%3E"),
  );
  const text = await bad.text();
  assert(!text.includes("<form"));
  assert(!text.includes("<x>"));
});
