// App Store yardımcıları: JWS gövdesi çözümü ve bundle/ürün/ortam beyaz
// listesi. Ağ yok. Çalıştırma: cd supabase/functions && deno test -A tests/
import { assertEquals, assertThrows } from "jsr:@std/assert@1";
import {
  ALLOWED_PRODUCT_IDS,
  BUNDLE_ID,
  decodeJwsPayload,
  validateSnapshot,
} from "../_shared/app_store.ts";

function b64url(value: unknown): string {
  const bytes = new TextEncoder().encode(JSON.stringify(value));
  let binary = "";
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(
    /=+$/,
    "",
  );
}

Deno.test("varsayılan bundle ve ürünler Vocalart'ınki", () => {
  if (!Deno.env.get("APPLE_BUNDLE_ID")) {
    assertEquals(BUNDLE_ID, "com.mennansevim.vocalart");
  }
  assertEquals([...ALLOWED_PRODUCT_IDS].sort(), [
    "premium_monthly",
    "premium_yearly",
  ]);
});

Deno.test("JWS gövdesi imzasız çözülür (UTF-8 dahil)", () => {
  const jws = `${b64url({ alg: "ES256" })}.${
    b64url({ productId: "premium_yearly", note: "öğrenci" })
  }.imza`;
  assertEquals(decodeJwsPayload<{ productId: string; note: string }>(jws), {
    productId: "premium_yearly",
    note: "öğrenci",
  });
  assertThrows(() => decodeJwsPayload("iki.parca"));
});

const ok = {
  bundleId: "com.mennansevim.vocalart",
  productId: "premium_yearly",
  environment: "Sandbox",
};
const rules = {
  bundleId: "com.mennansevim.vocalart",
  productIds: ALLOWED_PRODUCT_IDS,
};

Deno.test("beyaz liste: bundle, ürün, ortam", () => {
  assertEquals(validateSnapshot(ok, rules).ok, true);
  assertEquals(
    validateSnapshot({
      ...ok,
      environment: "Production",
      productId: "premium_monthly",
    }, rules)
      .ok,
    true,
  );
  assertEquals(
    validateSnapshot({ ...ok, bundleId: "com.mennansevim.rotori" }, rules)
      .reason,
    "bundle_mismatch",
  );
  // Apple bundle id döndürmediyse güvensiz sayılır.
  assertEquals(
    validateSnapshot({ ...ok, bundleId: null }, rules).reason,
    "bundle_mismatch",
  );
  assertEquals(
    validateSnapshot({ ...ok, productId: "rotori_pro_yearly" }, rules).reason,
    "product_not_allowed",
  );
  // Play'in ham ürün adı App Store'da geçerli değildir.
  assertEquals(
    validateSnapshot({ ...ok, productId: "premium" }, rules).reason,
    "product_not_allowed",
  );
  assertEquals(
    validateSnapshot({ ...ok, environment: "Xcode" }, rules).reason,
    "environment_not_allowed",
  );
});
