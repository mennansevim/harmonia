// Google Cloud Pub/Sub authenticated push verifier.
//
// Pub/Sub sends a Google-signed OIDC JWT in `Authorization: Bearer`. The
// endpoint accepts it only when signature, issuer, audience, age and the exact
// user-managed service-account e-mail all match. A query-string secret is not
// an identity and is deliberately unsupported.

import {
  createRemoteJWKSet,
  jwtVerify,
  type JWTVerifyGetKey,
} from "npm:jose@6.1.2";

const GOOGLE_JWKS = createRemoteJWKSet(
  new URL("https://www.googleapis.com/oauth2/v3/certs"),
);
const GOOGLE_ISSUERS = ["accounts.google.com", "https://accounts.google.com"];

export interface GooglePushIdentity {
  audience: string;
  serviceAccountEmail: string;
}

export type GooglePushAuthResult =
  | { ok: true; subject: string }
  | { ok: false; reason: "not_configured" | "forbidden" };

export type GoogleTokenVerifier = (
  token: string,
  identity: GooglePushIdentity,
) => Promise<string>;

function configured(identity: GooglePushIdentity): boolean {
  return identity.audience.trim().length > 0 &&
    identity.serviceAccountEmail.trim().length > 0;
}

export async function verifyGooglePushToken(
  token: string,
  identity: GooglePushIdentity,
  keySet: JWTVerifyGetKey = GOOGLE_JWKS,
): Promise<string> {
  if (!configured(identity)) throw new Error("google_oidc_not_configured");
  const { payload } = await jwtVerify(token, keySet, {
    algorithms: ["RS256"],
    issuer: GOOGLE_ISSUERS,
    audience: identity.audience,
    // Pub/Sub documents that push tokens may be up to one hour old.
    maxTokenAge: "1h",
    clockTolerance: 60,
  });
  if (
    payload.email !== identity.serviceAccountEmail ||
    payload.email_verified !== true ||
    typeof payload.sub !== "string" || !payload.sub
  ) {
    throw new Error("google_oidc_claim_mismatch");
  }
  return payload.sub;
}

export async function authenticateGooglePushRequest(
  req: Request,
  identity: GooglePushIdentity,
  verify: GoogleTokenVerifier = verifyGooglePushToken,
): Promise<GooglePushAuthResult> {
  if (!configured(identity)) return { ok: false, reason: "not_configured" };
  const match = /^Bearer\s+(\S+)$/i.exec(
    req.headers.get("Authorization") ?? "",
  );
  if (!match) return { ok: false, reason: "forbidden" };
  try {
    const subject = await verify(match[1], identity);
    return { ok: true, subject };
  } catch {
    return { ok: false, reason: "forbidden" };
  }
}
