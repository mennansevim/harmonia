import { assertEquals } from "jsr:@std/assert@1";
import {
  createLocalJWKSet,
  exportJWK,
  generateKeyPair,
  SignJWT,
} from "npm:jose@6.1.2";
import {
  authenticateGooglePushRequest,
  type GooglePushIdentity,
  verifyGooglePushToken,
} from "../_shared/google_oidc.ts";

const identity: GooglePushIdentity = {
  audience: "https://project.supabase.co/functions/v1/play-store-notifications",
  serviceAccountEmail: "rtdn-push@example.iam.gserviceaccount.com",
};

async function fixture(overrides: Record<string, unknown> = {}) {
  const { publicKey, privateKey } = await generateKeyPair("RS256");
  const jwk = await exportJWK(publicKey);
  jwk.kid = "fixture-key";
  const now = Math.floor(Date.now() / 1000);
  const claims = {
    iss: "https://accounts.google.com",
    aud: identity.audience,
    sub: "1234567890",
    email: identity.serviceAccountEmail,
    email_verified: true,
    iat: now - 10,
    exp: now + 300,
    ...overrides,
  };
  const token = await new SignJWT(claims)
    .setProtectedHeader({ alg: "RS256", kid: jwk.kid })
    .sign(privateKey);
  return { token, keys: createLocalJWKSet({ keys: [jwk] }) };
}

Deno.test("Google-signed exact Pub/Sub identity is accepted", async () => {
  const { token, keys } = await fixture();
  assertEquals(
    await verifyGooglePushToken(token, identity, keys),
    "1234567890",
  );
});

Deno.test("signature, audience, issuer, e-mail and verification are exact", async () => {
  for (
    const over of [
      { aud: "https://attacker.example" },
      { iss: "https://attacker.example" },
      { email: "other@example.iam.gserviceaccount.com" },
      { email_verified: false },
      { exp: Math.floor(Date.now() / 1000) - 120 },
      { iat: Math.floor(Date.now() / 1000) - 3700 },
      { iat: undefined },
    ]
  ) {
    const { token, keys } = await fixture(over);
    let rejected = false;
    try {
      await verifyGooglePushToken(token, identity, keys);
    } catch {
      rejected = true;
    }
    assertEquals(rejected, true);
  }
});

Deno.test("a token signed by another key is rejected", async () => {
  const trusted = await fixture();
  const attacker = await fixture();
  let rejected = false;
  try {
    await verifyGooglePushToken(attacker.token, identity, trusted.keys);
  } catch {
    rejected = true;
  }
  assertEquals(rejected, true);
});

Deno.test("request auth is fail-closed and never accepts query secrets", async () => {
  const noHeader = new Request(
    "https://local/play-store-notifications?secret=legacy",
  );
  assertEquals(await authenticateGooglePushRequest(noHeader, identity), {
    ok: false,
    reason: "forbidden",
  });
  assertEquals(
    await authenticateGooglePushRequest(
      new Request("https://local", {
        headers: { Authorization: "Bearer any" },
      }),
      { audience: "", serviceAccountEmail: "" },
    ),
    { ok: false, reason: "not_configured" },
  );
});

Deno.test("request passes the exact bearer and identity to verifier", async () => {
  let seen: unknown;
  const result = await authenticateGooglePushRequest(
    new Request("https://local", {
      headers: { Authorization: "Bearer signed-token" },
    }),
    identity,
    (token, expected) => {
      seen = { token, expected };
      return Promise.resolve("subject");
    },
  );
  assertEquals(result, { ok: true, subject: "subject" });
  assertEquals(seen, { token: "signed-token", expected: identity });
});
