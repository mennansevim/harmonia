# Vocalart Premium — Abonelik (IAP) sunucu kurulumu

Sunucu kodu yazıldı (PAY-02, Rotori'nin `verify-subscription` /
`app-store-notifications` / `play-store-notifications` hattından uyarlandı).
**Hiçbir şey deploy edilmedi, migration uzak projeye uygulanmadı, sır
girilmedi.** Aşağıdaki mağaza ve Supabase adımlarını kullanıcı yapar; canlı
ödeme, mağaza yayını ve deploy ayrı kullanıcı yetkisi ister (AGENTS.md).

Fiyat ve ürün kararı: DECISIONS.md ADR-043 (aylık ₺99, yıllık ₺599,99,
7 gün deneme yalnız yıllıkta).

## Kod haritası

| Katman | Dosya |
|---|---|
| Şema, RLS, `is_premium`, `my_entitlement` | `migrations/20261116120000_subscriptions.sql` |
| Satın alma doğrulama (HTTP sözleşmesi) | `functions/_shared/subscription_core.ts`, `functions/verify-subscription/` |
| Apple yenileme/iptal/iade | `functions/app-store-notifications/` |
| Play yenileme/iptal/iade (RTDN) | `functions/play-store-notifications/` |
| Apple API istemcisi | `functions/_shared/app_store.ts` |
| Play API istemcisi | `functions/_shared/play_store.ts` |
| Sahiplik kuralı | `functions/_shared/subscription_ownership.ts` |
| Testler | `functions/tests/{app_store,play_store,subscription_core,subscription_ownership}_test.ts`, `tests/subscriptions_test.sql` |

## Güven modeli (değiştirmeden önce oku)

- İstemci **yalnız opak bir kimlik** gönderir: iOS'ta `transactionId`,
  Android'de `purchaseToken`. Ürün, durum, bitiş, ortam ve hesap bağlantısı
  mağazanın sunucu API'sinden **TLS üzerinden bizim tarafımızdan** çekilir.
  İmzalı JWS yükü bu yüzden ayrıca kriptografik olarak doğrulanmaz.
- Mağaza bildirimlerine doğrudan inanılmaz: bildirimden yalnız işlem
  kimliği/token alınır, gerçek yine API'den sorulur. Sahte bildirim en fazla
  gereksiz bir tazeleme tetikler. Bildirimler yalnız **mevcut** satırları
  günceller; satır ilk kez `verify-subscription`'da sahiplik kontrolüyle
  yaratılır.
- `public.subscriptions`'a istemci yazamaz (RLS: yalnız kendi satırını okur);
  yazan yalnız service_role ile çalışan bu üç fonksiyondur.
- **Sahiplik:** satın almada Supabase kullanıcı kimliği
  `applicationUserName` olarak verilmelidir. StoreKit 2 bunu
  `appAccountToken`'a, Play `obfuscatedExternalAccountId`'ye yazar;
  `verify-subscription` çağıranla karşılaştırır. Token başka, hâlâ var olan bir
  hesabınsa 403 `transaction_belongs_to_another_account`.
- **Token'sız Apple işlemi (PAY-02b):** Apple işlem kimlikleri sayısal ve
  tahmin edilebilir; `appAccountToken` taşımayan işlem (uygulama dışında
  kullanılan teklif kodu, App Store'dan başlatılan satın alma) ilk talep eden
  hesaba **bağlanmaz**: 403 `transaction_missing_account_token`. Yalnız satırı
  zaten çağırana ait olan işlem yenilenir. Play purchase token'ı gizli olduğu
  için Play'de bu kural yok. Teklif kodu satılacaksa önce JWS sertifika
  zinciri doğrulaması (cihazdan gelen imzalı işlem) gerekir.
- **Hesap silme:** `_delete_account` kullanıcıyı siler, abonelik satırı
  cascade ile gider. Mağaza aboneliği Apple/Google kimliğine bağlı kalır ve
  faturalanmaya devam eder (iptal kullanıcının mağaza ayarlarındadır). Aynı
  Apple/Google kimliğiyle açılan yeni hesap satın al / geri yükle ile aboneliği
  devralır; sonra üçüncü bir hesap alamaz.
- **Play iadesi kalıcıdır (PAY-02d):** voided RTDN, purchase token'ın yalnız
  SHA-256 özetini `play_voided_purchases` tombstone tablosuna yazar ve mevcut
  satırı atomik olarak `revoked` yapar. Hesap/abonelik satırı silinse bile
  restore/sync 403 `purchase_voided` alır. RTDN ile doğrulama yarışırsa
  veritabanı trigger'ı upsert'i `revoked` tutar; Edge yanıtı mağaza snapshot'ı
  yerine kalıcı satır durumunu kullanır. Ham RTDN gövdesi saklanmaz.
- **Sandbox canlı yetki vermez (PAY-02e):** Her Supabase deployment'ı
  `subscription_runtime_config.allowed_environment` ile tam bir mağaza ortamı
  kabul eder. Migration'ın güvenli varsayılanı `Production`'dır. Edge ortamı
  sahiplik/yazımdan önce denetler; `is_premium` aynı koşulu tekrar uygular.
  Böylece eski, bildirimle gelen veya yarışan `Sandbox` satırı canlı Premium
  açamaz. Sandbox denemesi yalnız gerçek kullanıcı taşımayan ayrı bir Supabase
  projesinde ayar `Sandbox` yapılarak yürütülür; iki ortam aynı veritabanında
  birlikte yetki vermez.
- `is_premium(uuid)`: aktif/grace ve süresi dolmamış abonelik **veya**
  yalnız service_role'ün yazabildiği `raw_app_meta_data.premium` (destek /
  komplimenter erişim). Bu UUID alan iç helper'ı doğrudan yalnız service_role
  çalıştırır; authenticated istemci yalnız kendi `auth.uid()` değerini kullanan
  `my_entitlement()` çağrısını yapar. Kullanıcının kendi yazabildiği
  `raw_user_meta_data` okunmaz.

## İstemci sözleşmesi (özet)

`POST <SUPABASE_URL>/functions/v1/verify-subscription`, başlık
`Authorization: Bearer <kullanıcı access token>`:

- iOS: `{"transactionId": "<işlem kimliği>"}`
- Android: `{"platform": "android", "purchaseToken": "<token>", "productId": "premium"}`

Başarı (200): `{isPremium, productId, status, expiresAt, autoRenew, environment}`.
`productId` iki mağazada da `premium_monthly` | `premium_yearly` (Play temel
planı okunamazsa `premium`). Android `productId` alanı isteğe bağlıdır;
`premium` ya da `premium_monthly`/`premium_yearly` olabilir. Android'de
bekleyen satın alma iptal edildiyse 200 `{"isPremium": false, "status": "expired"}`
(yalnız bu iki alan, satır yazılmaz).

Hata gövdesi her zaman `{"error": "<kod>"}`:

| HTTP | Kod | Platform | Anlam |
|---|---|---|---|
| 401 | `unauthorized` | ikisi | Bearer yok / geçersiz oturum |
| 405 | `method_not_allowed` | ikisi | POST dışı (OPTIONS 200 CORS) |
| 400 | `invalid_json` | ikisi | gövde JSON nesnesi değil |
| 400 | `transaction_id_required` | iOS | `transactionId` boş |
| 400 | `purchase_token_required` | Android | `purchaseToken` boş |
| 403 | `bundle_mismatch` / `product_not_allowed` / `environment_not_allowed` | iOS | Apple'ın döndürdüğü işlem beyaz listede değil |
| 403 | `product_not_allowed` / `product_mismatch` | Android | ürün/temel plan izinli değil, ya da istemcinin `productId`'si Play'in döndürdüğüyle uyuşmuyor |
| 403 | `parental_consent_required` | ikisi | 13–17 yaş veli onayı bekliyor ya da doğum yılı beyan edilmemiş (`PARENTAL_CONSENT.md`); mağaza sorgulanmadan döner |
| 403 | `transaction_belongs_to_another_account` | ikisi | abonelik var olan başka bir hesaba ait |
| 403 | `transaction_missing_account_token` | iOS | işlemde `appAccountToken` yok ve satır çağırana ait değil (uygulama dışı satın alma) |
| 403 | `purchase_voided` | Android | token daha önce Play iade/chargeback RTDN'iyle kalıcı olarak geçersiz kılındı |
| 403 | `environment_not_enabled` | ikisi | satın alma bu deployment'ın etkin mağaza ortamına ait değil; Sandbox canlı Premium açmaz |
| 404 | `verification_failed_apple_404` | iOS | işlem Apple'da yok |
| 404 | `verification_failed_play_404` / `_410` | Android | token bu pakette yok |
| 502 | `verification_failed_apple_<http>` / `verification_failed_play_<http>` | — | mağaza API'si başka hata verdi (401/403: anahtar/izin) |
| 502 | `verification_failed_key` / `verification_failed_unexpected` | — | anahtar okunamadı / beklenmeyen hata |
| 503 | `store_not_configured` | ikisi | mağaza sırları eksik |
| 500 | `storage_failed` | ikisi | veritabanı hatası |

Yetki okuma: `rpc('my_entitlement')` →
`{isPremium, productId, status, expiresAt, autoRenew, environment, store}`.

## 1. App Store Connect — abonelik ürünleri

1. **Uygulama → Abonelikler** → yeni **Abonelik Grubu** (ör. `Vocalart Premium`).
   Aylık ve yıllık aynı grupta olmalı; yoksa kullanıcı ikisine birden abone
   olabilir ve yükseltme/düşürme çalışmaz.
2. Grup içinde iki otomatik yenilenen abonelik — kimlikler sunucudaki
   `ALLOWED_PRODUCT_IDS` ve istemci sabitleriyle **birebir** aynı:
   - `premium_monthly` — 1 ay, Türkiye ₺99 basamağına en yakın
   - `premium_yearly` — 1 yıl, Türkiye ₺599,99 basamağına en yakın
3. **Introductory Offer:** yalnız `premium_yearly` üzerinde **7 gün ücretsiz**
   (Free trial, 1 hafta). Aylıkta deneme yok (ADR-043).
4. Her ürün için yerelleştirilmiş ad/açıklama ve **inceleme ekran görüntüsü**.
   Eksikse ürün "Missing Metadata" kalır ve mağaza listesi boş döner.
5. **Paid Applications Agreement** imzalı, banka/vergi bilgileri tamam olmalı;
   değilse ürünler sandbox'ta bile gelmez.

## 2. Apple — App Store Server API anahtarı

1. **Users and Access → Integrations → In-App Purchase** → anahtar oluştur
   (App Store Connect API anahtarından ayrı bölüm).
2. `.p8` dosyasını indir (bir kez), **Key ID** ve **Issuer ID**'yi not al.

## 3. Google Play Console — abonelik ürünü

1. **Para kazanma → Ürünler → Abonelikler** → ürün kimliği **`premium`**.
2. İki **temel plan** (base plan), otomatik yenilenen:
   - `monthly` — 1 ay, ₺99
   - `yearly` — 1 yıl, ₺599,99; bu plana **7 günlük ücretsiz deneme**
     teklifi (yalnız yeni aboneler için)
   Kimlikler `PLAY_PRODUCT_IDS` / `PLAY_BASE_PLANS` ile birebir aynı olmalı;
   sunucu `premium`+`monthly` → `premium_monthly`, `premium`+`yearly` →
   `premium_yearly` olarak yazar. Başka bir temel plan 403
   `product_not_allowed` alır.
3. Lisans test hesapları: **Ayarlar → Lisans testi** (test satın almaları
   `environment = 'Sandbox'` yazılır).

## 4. Google Cloud — servis hesapları ve OIDC kimlikli RTDN

1. Play Console'un bağlı olduğu Google Cloud projesinde **Google Play Android
   Developer API**'yi etkinleştir.
2. Play Developer API için servis hesabı oluştur, **JSON anahtarı** indir.
3. Play Console → **Kullanıcılar ve izinler** → bu API servis hesabını davet et;
   uygulama için finansal veri ve sipariş/abonelik yönetimi izinleri (etiket
   adlarını konsolda doğrula).
4. Cloud **Pub/Sub** konusu oluştur (ör. `vocalart-play-rtdn`);
   `google-play-developer-notifications@system.gserviceaccount.com` hesabına
   bu konuda **Pub/Sub Publisher** rolü ver.
5. Yalnız push kimliği için ayrı, anahtarsız bir kullanıcı-yönetimli servis
   hesabı oluştur (ör. `vocalart-rtdn-push@<PROJECT_ID>.iam.gserviceaccount.com`).
   Bu hesabın Play/DB yetkisine ihtiyacı yoktur; JWT'deki exact `email` claim'i
   olarak kullanılır.
6. Pub/Sub service agent'a bu push hesabı üzerinde
   `roles/iam.serviceAccountTokenCreator` ver. Push aboneliğini authentication
   açık, bu servis hesabı ve exact audience ile yapılandır:

   ```bash
   ENDPOINT="https://<PROJE-REF>.supabase.co/functions/v1/play-store-notifications"
   PUSH_SA="vocalart-rtdn-push@<PROJECT_ID>.iam.gserviceaccount.com"
   PROJECT_NUMBER="$(gcloud projects describe <PROJECT_ID> --format='value(projectNumber)')"

   gcloud iam service-accounts add-iam-policy-binding "$PUSH_SA" \
     --member="serviceAccount:service-${PROJECT_NUMBER}@gcp-sa-pubsub.iam.gserviceaccount.com" \
     --role="roles/iam.serviceAccountTokenCreator"

   gcloud pubsub subscriptions update <PUSH_SUBSCRIPTION> \
     --push-endpoint="$ENDPOINT" \
     --push-auth-service-account="$PUSH_SA" \
     --push-auth-token-audience="$ENDPOINT"
   ```

   İşlemi yapan operatörün push hesabında `iam.serviceAccounts.actAs` izni de
   olmalı. Ayrıntılar: [Google Cloud authenticated push](https://cloud.google.com/pubsub/docs/authenticate-push-subscriptions).
7. Play Console → **Para kazanma kurulumu → Gerçek zamanlı geliştirici
   bildirimleri** → konu adını gir, "Test bildirimi gönder" ile dene
   (fonksiyon `rtdn_test_notification` loglar).

## 5. Supabase — sırlar ve deploy (kullanıcı çalıştırır)

```bash
REF=wyzbfossrdvnocgsnfuw   # vocalart-koro

supabase secrets set --project-ref $REF APPLE_KEY_ID=XXXXXXXXXX
supabase secrets set --project-ref $REF APPLE_ISSUER_ID=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
supabase secrets set --project-ref $REF APPLE_BUNDLE_ID=com.mennansevim.vocalart
supabase secrets set --project-ref $REF APPLE_PRIVATE_KEY="$(cat AuthKey_XXXXXXXXXX.p8)"
supabase secrets set --project-ref $REF GOOGLE_PLAY_PACKAGE_NAME=com.mennansevim.vocalart
supabase secrets set --project-ref $REF GOOGLE_PLAY_SERVICE_ACCOUNT_JSON="$(cat play-service-account.json)"
supabase secrets set --project-ref $REF \
  PLAY_RTDN_AUDIENCE="https://$REF.supabase.co/functions/v1/play-store-notifications"
supabase secrets set --project-ref $REF \
  PLAY_RTDN_SERVICE_ACCOUNT="vocalart-rtdn-push@<PROJECT_ID>.iam.gserviceaccount.com"

# Önce yerelde: migration + pgTAP + Deno testleri (Docker gerekir)
supabase start -x studio,imgproxy,realtime,storage-api,logflare,vector,supavisor,postgres-meta
supabase test db
(cd supabase/functions && deno test -A tests/app_store_test.ts tests/play_store_test.ts \
  tests/google_oidc_test.ts tests/subscription_core_test.ts \
  tests/subscription_ownership_test.ts)

supabase migration list --linked
supabase db push --linked
supabase functions deploy verify-subscription --project-ref $REF --use-api
supabase functions deploy app-store-notifications play-store-notifications \
  --project-ref $REF --use-api --no-verify-jwt
```

Migration sonrası canlı projede ek işlem gerekmez: ortam varsayılanı
`Production`'dır. Yalnız ayrı ve gerçek kullanıcı içermeyen sandbox projesinde,
service-role/SQL yönetim kanalıyla bir kez:

```sql
update public.subscription_runtime_config
set allowed_environment = 'Sandbox'
where singleton;
```

Canlı projede bu güncellemeyi yapma. Ortam değişikliği mevcut diğer ortam
satırlarının yetkisini anında kapatır; bu yüzden shared staging/production
veritabanı desteklenmez.

- `supabase db push` **bekleyen tüm migration'ları** uygular, yalnız bu
  dosyayı değil. Önce `supabase migration list --linked` ile farkı gör.
- `--no-verify-jwt` **yalnız iki bildirim fonksiyonu** içindir (isteği Apple /
  Pub/Sub gönderir, kullanıcı JWT'si yok; `config.toml`'da da
  `verify_jwt = false`). `verify-subscription` JWT doğrulamalı kalır —
  çağıranın kimliği sahiplik kontrolünün temeli.
- Play bildirim ucu URL sırrı kabul etmez. `PLAY_RTDN_AUDIENCE` veya
  `PLAY_RTDN_SERVICE_ACCOUNT` eksikse 503 ile kapalıdır; Bearer yoksa ya da
  Google imzası, issuer, exact audience, en çok 1 saatlik yaş, exact servis
  hesabı e-postası veya `email_verified` uyuşmazsa 403 döner. Google anahtarları
  dönebildiği için doğrulayıcı JWKS kullanır; servis hesabı özel anahtarı
  Supabase'e konmaz.
- Sırlar eksikse `verify-subscription` 503 `store_not_configured` döner.
- `verify-subscription` gateway JWT kontrolüyle deploy edilir; bu projede
  diğer fonksiyonlar `verify_jwt = false` ile çalışıyor. Gateway geçerli
  kullanıcı oturumuna 401 verirse `--no-verify-jwt` güvenlidir: fonksiyon
  çağıranı kendisi doğrular (`unauthorized`).

## 6. App Store Connect — sunucu bildirimleri

**Uygulama → Uygulama Bilgileri → App Store Server Notifications**:

- Sürüm: **Version 2**
- Production ve Sandbox URL:
  `https://<PROJE-REF>.supabase.co/functions/v1/app-store-notifications`

Atlanırsa satın alma çalışır ama yenileme, iptal ve iade **hiç işlenmez**.

## 7. Sandbox test listesi

TestFlight satın almaları her zaman Sandbox'tır; üretim ucu 4040010 veya
(uygulama henüz yayında değilken) 401 dönerse sunucu sandbox'a düşer. Sandbox'ta
1 ay ≈ 5 dk, 1 yıl ≈ 1 saat (deneme süresinin hızlandırmasını App Store Connect sandbox belgesinden doğrula).

- [ ] Paywall aylık + yıllık fiyatı mağazadan çekilmiş gösteriyor; deneme
      yalnız yıllıkta görünüyor
- [ ] iOS satın alma → `public.subscriptions`'ta satır, `store = 'app_store'`,
      `status = 'active'`, `environment = 'Sandbox'`
- [ ] `rpc('my_entitlement')` → `isPremium: true`
- [ ] Sandbox'ta iptal/yenileme → bildirim geliyor, `status`/`expires_at`
      değişiyor; süre bitince `isPremium: false`
- [ ] Farklı bir Vocalart hesabıyla "geri yükle" → 403
      `transaction_belongs_to_another_account`
- [ ] Hesabı sil → aynı Apple kimliğiyle yeni hesap → geri yükle → abonelik yeni
      hesaba geçer; üçüncü bir hesap 403 alır
- [ ] Android lisans testi: satın alma → `store = 'play_store'`,
      `product_id = 'premium_monthly'|'premium_yearly'`, `environment = 'Sandbox'`
- [ ] Android aylık → yıllık geçiş: yeni token satırı `active`, eski satır `upgraded`
- [ ] Play Console'dan iade → RTDN → satır `revoked`; restore/sync → 403
      `purchase_voided`; hesap silip yeniden açmak tombstone'u kaldırmıyor
- [ ] Yerelde: `supabase test db` (pgTAP `subscriptions_test.sql`) ve
      `cd supabase/functions && deno test -A tests/` yeşil

Bu liste geçmeden Premium kapısı (`ProPlan.gateEnabled`) açılmaz (ADR-043
uygulama sırası 5).
