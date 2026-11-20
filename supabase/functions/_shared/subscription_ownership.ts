/**
 * Bir mağaza aboneliğinin çağıran Vocalart hesabına yazılıp yazılamayacağı
 * (Apple `appAccountToken`, Play `obfuscatedExternalAccountId`).
 *
 * Satın alma anında `appAccountToken` alıcının kullanıcı kimliğine set
 * edilir; varsa bağlayıcıdır. Tek istisna: o hesap silinmişse. Apple
 * aboneliği Apple kimliğine bağlıdır ve hesap silinse de faturalanmaya
 * devam eder; aynı Apple kimliğiyle açılan yeni hesap satın alma ya da geri
 * yüklemede Apple'dan bu işlemi geri alır. Reddetmek, kullanıcının ödediği
 * aboneliği kullanamaması demekti (Rotori sandbox, 2026-10-20). Sahibi silinmiş
 * aboneliği ilk talep eden hesap alır; sonra başka bir hesaba geçmez.
 */
export interface OwnershipInput {
  /** Doğrulamayı çağıran kullanıcının kimliği. */
  callerId: string;
  /** İşlemdeki `appAccountToken`; eski satın almalarda yok. */
  tokenOwner: string | null;
  /** `subscriptions` tablosundaki mevcut satırın sahibi; satır yoksa null. */
  existingOwner: string | null;
  /** Token sahibi hesap hâlâ var mı; token yoksa veya çağıransa önemsiz. */
  tokenOwnerExists: boolean;
  /**
   * Apple: token yoksa ilk bağlama yok, yalnız çağıranın kendi satırı
   * yenilenir. Apple işlem kimlikleri sayısal ve tahmin edilebilir; token
   * taşımayan bir işlem (uygulama dışında kullanılan teklif kodu gibi) onu
   * bilen ilk hesaba geçerdi. Play purchase token'ı gizli olduğu için false.
   */
  requireAccountToken?: boolean;
}

export function canClaimSubscription(input: OwnershipInput): boolean {
  const caller = input.callerId.toLowerCase();
  const token = input.tokenOwner?.toLowerCase() ?? null;
  const existing = input.existingOwner?.toLowerCase() ?? null;

  if (token && token !== caller) {
    if (input.tokenOwnerExists) return false;
    // Silinmiş hesabın aboneliğini başka bir yeni hesap zaten devraldıysa
    // ikinci bir hesap onu elinden alamaz.
    return existing === null || existing === caller;
  }
  if (!token && existing !== null && existing !== caller) return false;
  if (!token && input.requireAccountToken && existing !== caller) return false;
  return true;
}
