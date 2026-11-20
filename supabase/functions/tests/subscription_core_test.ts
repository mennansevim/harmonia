// verify-subscription HTTP sözleşmesi, sahte mağaza ve bellek içi depo ile.
// Ağ ve veritabanı yok. Çalıştırma: cd supabase/functions && deno test -A tests/
import { assertEquals } from "jsr:@std/assert@1";
import {
  AppStoreConfigError,
  AppStoreLookupError,
  type SubscriptionSnapshot,
} from "../_shared/app_store.ts";
import {
  buildPlaySnapshot,
  PlayStoreLookupError,
  type PlaySubscriptionPurchaseV2,
} from "../_shared/play_store.ts";
import {
  createVerifySubscriptionHandler,
  type SubscriptionRow,
} from "../_shared/subscription_core.ts";

const A = "aaaaaaaa-0000-0000-0000-000000000001";
const B = "bbbbbbbb-0000-0000-0000-000000000002";
const C = "cccccccc-0000-0000-0000-000000000003";

function apple(over: Partial<SubscriptionSnapshot> = {}): SubscriptionSnapshot {
  return {
    originalTransactionId: "2000000111",
    latestTransactionId: "2000000222",
    productId: "premium_yearly",
    status: "active",
    expiresAt: "2026-11-23T10:00:00.000Z",
    purchasedAt: "2026-11-16T10:00:00.000Z",
    autoRenew: true,
    environment: "Sandbox",
    appAccountToken: A,
    bundleId: "com.mennansevim.vocalart",
    raw: {},
    ...over,
  };
}

function play(over: Partial<PlaySubscriptionPurchaseV2> = {}, account = A) {
  return buildPlaySnapshot("tok-1", {
    subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
    startTime: "2026-11-16T10:00:00.000Z",
    acknowledgementState: "ACKNOWLEDGEMENT_STATE_PENDING",
    testPurchase: {},
    externalAccountIdentifiers: { obfuscatedExternalAccountId: account },
    lineItems: [{
      productId: "premium",
      expiryTime: "2026-12-16T10:00:00.000Z",
      latestSuccessfulOrderId: "GPA.1",
      autoRenewingPlan: { autoRenewEnabled: true },
      offerDetails: { basePlanId: "monthly" },
    }],
    ...over,
  });
}

interface World {
  rows: Map<string, SubscriptionRow>;
  users: Set<string>;
  acked: string[];
  upgraded: Array<[string, string]>;
  voided: Set<string>;
  voidedOnUpsert?: Set<string>;
  allowedEnvironment?: "Sandbox" | "Production";
  appleFails?: Error;
  playFails?: Error;
  storeFails?: boolean;
  minors?: Set<string>;
}

function setup(
  appleSnap: SubscriptionSnapshot | null,
  playSnap: ReturnType<typeof play> | null,
  world: Partial<World> = {},
) {
  const w: World = {
    rows: new Map(),
    users: new Set([A, B, C]),
    acked: [],
    upgraded: [],
    voided: new Set(),
    allowedEnvironment: "Sandbox",
    ...world,
  };
  const handler = createVerifySubscriptionHandler({
    consentOk: (id) => Promise.resolve(!w.minors?.has(id)),
    verifyUser: (jwt) =>
      Promise.resolve([A, B, C].find((u) => jwt === `jwt-${u}`) ?? null),
    fetchApple: () =>
      w.appleFails ? Promise.reject(w.appleFails) : Promise.resolve(appleSnap!),
    fetchPlay: () =>
      w.playFails ? Promise.reject(w.playFails) : Promise.resolve(playSnap!),
    acknowledgePlay: (s) => {
      w.acked.push(s.playProductId);
      return Promise.resolve(true);
    },
    store: {
      ownerOf: (id) => {
        if (w.storeFails) return Promise.reject(new Error("db down"));
        return Promise.resolve(w.rows.get(id)?.user_id ?? null);
      },
      accountExists: (id) => Promise.resolve(w.users.has(id)),
      isPlayVoided: (token) => Promise.resolve(w.voided.has(token)),
      isEnvironmentAllowed: (environment) =>
        Promise.resolve(environment === w.allowedEnvironment),
      upsert: (row) => {
        if (
          row.store === "play_store" &&
          (w.voided.has(row.original_transaction_id) ||
            w.voidedOnUpsert?.has(row.original_transaction_id))
        ) {
          row = { ...row, status: "revoked", auto_renew: false };
        }
        w.rows.set(row.original_transaction_id, row);
        return Promise.resolve({
          status: row.status,
          autoRenew: row.auto_renew,
        });
      },
      markPlayUpgraded: (tok, user) => {
        w.upgraded.push([tok, user]);
        return Promise.resolve();
      },
    },
  });
  return { w, handler };
}

async function call(
  handler: (r: Request) => Promise<Response>,
  user: string | null,
  body: unknown,
  method = "POST",
) {
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
  };
  if (user) headers.Authorization = `Bearer jwt-${user}`;
  const res = await handler(
    new Request("http://local/verify-subscription", {
      method,
      headers,
      body: method === "POST"
        ? (typeof body === "string" ? body : JSON.stringify(body))
        : undefined,
    }),
  );
  return { status: res.status, body: await res.json().catch(() => null) };
}

Deno.test("iOS satın alma doğrulanır ve satır yazılır", async () => {
  const { w, handler } = setup(apple(), null);
  const r = await call(handler, A, { transactionId: " 2000000222 " });
  assertEquals(r.status, 200);
  assertEquals(r.body, {
    isPremium: true,
    productId: "premium_yearly",
    status: "active",
    expiresAt: "2026-11-23T10:00:00.000Z",
    autoRenew: true,
    environment: "Sandbox",
  });
  const row = w.rows.get("2000000111")!;
  assertEquals(row.user_id, A);
  assertEquals(row.store, "app_store");
  assertEquals(row.latest_transaction_id, "2000000222");
});

Deno.test("kimlik, yöntem ve gövde hataları", async () => {
  const { handler } = setup(apple(), null);
  assertEquals((await call(handler, null, {})).status, 401);
  assertEquals((await call(handler, "yok", {})).body, {
    error: "unauthorized",
  });
  assertEquals((await call(handler, A, null, "GET")).status, 405);
  assertEquals(await call(handler, A, "{bozuk"), {
    status: 400,
    body: { error: "invalid_json" },
  });
  assertEquals(await call(handler, A, {}), {
    status: 400,
    body: { error: "transaction_id_required" },
  });
  assertEquals(await call(handler, A, { platform: "android" }), {
    status: 400,
    body: { error: "purchase_token_required" },
  });
});

Deno.test("Apple hataları sözleşmedeki kodlara çevrilir", async () => {
  const cases: Array<[Error, number, string]> = [
    [new AppStoreConfigError("x"), 503, "store_not_configured"],
    [new AppStoreLookupError("x", 404), 404, "verification_failed_apple_404"],
    [new AppStoreLookupError("x", 401), 502, "verification_failed_apple_401"],
    [new TypeError("x"), 502, "verification_failed_key"],
    [new Error("x"), 502, "verification_failed_unexpected"],
  ];
  for (const [err, status, code] of cases) {
    const { handler } = setup(null, null, { appleFails: err });
    assertEquals(await call(handler, A, { transactionId: "1" }), {
      status,
      body: { error: code },
    });
  }
});

Deno.test("beyaz liste yazımdan önce reddeder", async () => {
  for (
    const [over, code] of [
      [{ bundleId: "com.mennansevim.rotori" }, "bundle_mismatch"],
      [{ productId: "rotori_pro_yearly" }, "product_not_allowed"],
      [{ environment: "Xcode" }, "environment_not_allowed"],
    ] as Array<[Partial<SubscriptionSnapshot>, string]>
  ) {
    const { w, handler } = setup(apple(over), null);
    assertEquals(await call(handler, A, { transactionId: "1" }), {
      status: 403,
      body: { error: code },
    });
    assertEquals(w.rows.size, 0);
  }
});

Deno.test("deployment ortamı Sandbox ve Production yetkilerini ayırır", async () => {
  let { w, handler } = setup(apple(), null, {
    allowedEnvironment: "Production",
  });
  assertEquals(await call(handler, A, { transactionId: "1" }), {
    status: 403,
    body: { error: "environment_not_enabled" },
  });
  assertEquals(w.rows.size, 0);

  ({ w, handler } = setup(null, play(), {
    allowedEnvironment: "Production",
  }));
  assertEquals(
    await call(handler, A, { platform: "android", purchaseToken: "tok-1" }),
    { status: 403, body: { error: "environment_not_enabled" } },
  );
  assertEquals(w.rows.size, 0);
  assertEquals(w.acked, []);

  ({ w, handler } = setup(
    apple({ environment: "Production" }),
    null,
    { allowedEnvironment: "Production" },
  ));
  assertEquals((await call(handler, A, { transactionId: "1" })).status, 200);
  assertEquals(w.rows.get("2000000111")!.environment, "Production");
});

Deno.test("başka hesabın aboneliği alınamaz; silinmiş hesabınki devralınır", async () => {
  // Token sahibi A duruyor: B alamaz.
  let { w, handler } = setup(apple(), null);
  assertEquals(await call(handler, B, { transactionId: "1" }), {
    status: 403,
    body: { error: "transaction_belongs_to_another_account" },
  });
  assertEquals(w.rows.size, 0);

  // A silindi (satır cascade ile gitti): aynı Apple kimliğiyle B devralır.
  ({ w, handler } = setup(apple(), null, { users: new Set([B, C]) }));
  assertEquals((await call(handler, B, { transactionId: "1" })).status, 200);
  assertEquals(w.rows.get("2000000111")!.user_id, B);
  // Sonra üçüncü bir hesap alamaz.
  assertEquals((await call(handler, C, { transactionId: "1" })).status, 403);
  assertEquals(w.rows.get("2000000111")!.user_id, B);
});

Deno.test("süresi dolmuş abonelik yazılır ama premium vermez", async () => {
  const { w, handler } = setup(
    apple({ status: "expired", autoRenew: false }),
    null,
  );
  const r = await call(handler, A, { transactionId: "1" });
  assertEquals(r.status, 200);
  assertEquals(r.body.isPremium, false);
  assertEquals(w.rows.get("2000000111")!.status, "expired");
});

Deno.test("veritabanı hatası 500 storage_failed", async () => {
  const { handler } = setup(apple(), null, { storeFails: true });
  assertEquals(await call(handler, A, { transactionId: "1" }), {
    status: 500,
    body: { error: "storage_failed" },
  });
});

Deno.test("Android: aylık plan doğrulanır, onaylanır, ürün adı çevrilir", async () => {
  const { w, handler } = setup(null, play());
  const r = await call(handler, A, {
    platform: "android",
    purchaseToken: "tok-1",
    productId: "premium",
  });
  assertEquals(r.status, 200);
  assertEquals(r.body, {
    isPremium: true,
    productId: "premium_monthly",
    status: "active",
    expiresAt: "2026-12-16T10:00:00.000Z",
    autoRenew: true,
    environment: "Sandbox",
  });
  const row = w.rows.get("tok-1")!;
  assertEquals(row.store, "play_store");
  assertEquals(row.product_id, "premium_monthly");
  assertEquals(row.latest_transaction_id, "GPA.1");
  assertEquals(w.acked, ["premium"]);
});

Deno.test("Android: ürün iddiası, beyaz liste ve sahiplik", async () => {
  let { handler } = setup(null, play());
  assertEquals(
    await call(handler, A, {
      platform: "android",
      purchaseToken: "tok-1",
      productId: "premium_yearly",
    }),
    { status: 403, body: { error: "product_mismatch" } },
  );
  ({ handler } = setup(null, play({ lineItems: [{ productId: "baska" }] })));
  assertEquals(
    await call(handler, A, { platform: "android", purchaseToken: "tok-1" }),
    { status: 403, body: { error: "product_not_allowed" } },
  );
  ({ handler } = setup(null, play()));
  assertEquals(
    await call(handler, B, { platform: "android", purchaseToken: "tok-1" }),
    { status: 403, body: { error: "transaction_belongs_to_another_account" } },
  );
});

Deno.test("Android: plan değişiminde eski token upgraded olur", async () => {
  const { w, handler } = setup(null, play({ linkedPurchaseToken: "tok-eski" }));
  assertEquals(
    (await call(handler, A, { platform: "android", purchaseToken: "tok-1" }))
      .status,
    200,
  );
  assertEquals(w.upgraded, [["tok-eski", A]]);
});

Deno.test("Android: iptal edilen bekleyen satın alma yazılmaz", async () => {
  const { w, handler } = setup(
    null,
    play({ subscriptionState: "SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED" }),
  );
  assertEquals(
    await call(handler, A, { platform: "android", purchaseToken: "tok-1" }),
    {
      status: 200,
      body: { isPremium: false, status: "expired" },
    },
  );
  assertEquals(w.rows.size, 0);
});

Deno.test("Android: voided token restore ile yeniden Premium olamaz", async () => {
  const { w, handler } = setup(null, play(), {
    voided: new Set(["tok-1"]),
  });
  assertEquals(
    await call(handler, A, { platform: "android", purchaseToken: "tok-1" }),
    { status: 403, body: { error: "purchase_voided" } },
  );
  assertEquals(w.rows.size, 0);
  assertEquals(w.acked, []);
});

Deno.test("Android: voided yarışı kalıcı revoked durumuyla fail-closed", async () => {
  // First lookup is clean; the tombstone appears before the database upsert,
  // matching the migration trigger's race guard.
  const { w, handler } = setup(null, play(), {
    voidedOnUpsert: new Set(["tok-1"]),
  });
  const response = await call(handler, A, {
    platform: "android",
    purchaseToken: "tok-1",
  });
  assertEquals(response.status, 200);
  assertEquals(response.body.isPremium, false);
  assertEquals(response.body.status, "revoked");
  assertEquals(response.body.autoRenew, false);
  assertEquals(w.rows.get("tok-1")!.status, "revoked");
  assertEquals(w.acked, []);
});

Deno.test("Android: Play hataları", async () => {
  const cases: Array<[number, number]> = [[404, 404], [410, 404], [403, 502]];
  for (const [play, status] of cases) {
    const { handler } = setup(null, null, {
      playFails: new PlayStoreLookupError("x", play),
    });
    assertEquals(
      await call(handler, A, { platform: "android", purchaseToken: "t" }),
      {
        status,
        body: { error: `verification_failed_play_${play}` },
      },
    );
  }
});

Deno.test("veli onayı bekleyen reşit olmayan satın alamaz", async () => {
  for (
    const body of [{ transactionId: "1" }, {
      platform: "android",
      purchaseToken: "tok-1",
    }]
  ) {
    const { w, handler } = setup(apple(), play(), { minors: new Set([A]) });
    assertEquals(await call(handler, A, body), {
      status: 403,
      body: { error: "parental_consent_required" },
    });
    assertEquals(w.rows.size, 0);
  }
});

Deno.test("Apple: token'sız işlem bağlanmaz; Play token'sız bağlanır", async () => {
  // Uygulama dışı teklif kodu gibi token'sız işlem: kimliği bilen alamaz.
  let { w, handler } = setup(apple({ appAccountToken: null }), null);
  assertEquals(await call(handler, B, { transactionId: "2000000222" }), {
    status: 403,
    body: { error: "transaction_missing_account_token" },
  });
  assertEquals(w.rows.size, 0);

  // Satır zaten çağıranınsa (eski bağlama) yenilenir; başkası yine alamaz.
  ({ w, handler } = setup(apple({ appAccountToken: null }), null));
  w.rows.set("2000000111", { user_id: A } as SubscriptionRow);
  assertEquals((await call(handler, A, { transactionId: "1" })).status, 200);
  assertEquals(w.rows.get("2000000111")!.status, "active");
  assertEquals((await call(handler, B, { transactionId: "1" })).status, 403);
  assertEquals(w.rows.get("2000000111")!.user_id, A);

  // Play purchase token'ı gizli: hesap kimliği yoksa da ilk bağlama olur.
  const p = setup(null, play({ externalAccountIdentifiers: {} }));
  assertEquals(
    (await call(p.handler, A, { platform: "android", purchaseToken: "tok-1" }))
      .status,
    200,
  );
  assertEquals(p.w.rows.get("tok-1")!.user_id, A);
});
