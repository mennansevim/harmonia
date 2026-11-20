import { assertEquals } from "jsr:@std/assert@1";
import { canClaimSubscription } from "../_shared/subscription_ownership.ts";

const A = "aaaaaaaa-0000-0000-0000-000000000001";
const B = "bbbbbbbb-0000-0000-0000-000000000002";
const C = "cccccccc-0000-0000-0000-000000000003";

Deno.test("token çağıranınsa abonelik onundur", () => {
  assertEquals(
    canClaimSubscription({
      callerId: A,
      tokenOwner: A.toUpperCase(),
      existingOwner: null,
      tokenOwnerExists: true,
    }),
    true,
  );
});

Deno.test("token sahibi hesap duruyorsa başka hesap alamaz", () => {
  assertEquals(
    canClaimSubscription({
      callerId: B,
      tokenOwner: A,
      existingOwner: A,
      tokenOwnerExists: true,
    }),
    false,
  );
});

Deno.test("token sahibi silinmişse abonelik yeni hesaba geçer", () => {
  // Hesap silinince satır cascade ile gider: mevcut satır yok.
  assertEquals(
    canClaimSubscription({
      callerId: B,
      tokenOwner: A,
      existingOwner: null,
      tokenOwnerExists: false,
    }),
    true,
  );
  // Devraldıktan sonraki doğrulamalar (yenileme, geri yükleme) da geçer.
  assertEquals(
    canClaimSubscription({
      callerId: B,
      tokenOwner: A,
      existingOwner: B,
      tokenOwnerExists: false,
    }),
    true,
  );
});

Deno.test("devralınmış aboneliği üçüncü bir hesap alamaz", () => {
  assertEquals(
    canClaimSubscription({
      callerId: C,
      tokenOwner: A,
      existingOwner: B,
      tokenOwnerExists: false,
    }),
    false,
  );
});

Deno.test("tokensız eski satın almada yalnız sahipsiz veya kendi satırı", () => {
  assertEquals(
    canClaimSubscription({
      callerId: A,
      tokenOwner: null,
      existingOwner: null,
      tokenOwnerExists: false,
    }),
    true,
  );
  assertEquals(
    canClaimSubscription({
      callerId: A,
      tokenOwner: null,
      existingOwner: A,
      tokenOwnerExists: false,
    }),
    true,
  );
  assertEquals(
    canClaimSubscription({
      callerId: B,
      tokenOwner: null,
      existingOwner: A,
      tokenOwnerExists: false,
    }),
    false,
  );
});

Deno.test("Apple: token'sız işlem ilk talep edene bağlanmaz, sahibi yeniler", () => {
  const base = { tokenOwner: null, tokenOwnerExists: false } as const;
  // Satır yok: işlem kimliğini bilen ilk hesap alamaz.
  assertEquals(
    canClaimSubscription({
      ...base,
      callerId: A,
      existingOwner: null,
      requireAccountToken: true,
    }),
    false,
  );
  // Kendi satırı: yenileme sürer.
  assertEquals(
    canClaimSubscription({
      ...base,
      callerId: A,
      existingOwner: A,
      requireAccountToken: true,
    }),
    true,
  );
  // Play token'ı gizli: kural yalnız Apple'da.
  assertEquals(
    canClaimSubscription({
      ...base,
      callerId: A,
      existingOwner: null,
      requireAccountToken: false,
    }),
    true,
  );
});
