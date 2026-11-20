# Veli onayı (CONSENT-01) — sunucu

Kullanıcı kararı 2026-11-16: hesap açarken doğum yılı beyanı + velinin
e-postasındaki bağlantıyla onay. Sunucu kodu yazıldı; **hiçbir şey deploy
edilmedi, migration uzak projeye uygulanmadı, sır girilmedi, e-posta
gönderilmedi.**

> **Deploy sırası önemli.** Bu migration uygulandığı anda doğum yılı beyan
> etmemiş **her mevcut hesap** koro kuramaz, koroya katılma isteği gönderemez
> ve Premium satın alamaz (`parental_consent_required`). Mevcut üyelikler
> etkilenmez. Önce doğum yılı akışı olan istemci yayına çıkmalı; mevcut
> hesapları toptan "yetişkin" saymak (grandfathering) bilinçli olarak
> yapılmadı, ayrı karardır.

**Bu bir kimlik ya da yaş doğrulaması değildir.** Yaş kullanıcının beyanıdır;
veli onayı yalnız "verilen e-posta adresine erişimi olan biri onay düğmesine
bastı" demektir. KVKK / hukuk incelemesi henüz yapılmadı; gizlilik metni
(site/privacy.html, gizlilik.html) doğum yılı, veli e-postası ve abonelik
işlenmesini henüz anlatmıyor — yayından önce güncellenmeli.

## Kurallar

| Yaş (bu yıl − doğum yılı, UTC) | Sonuç |
|---|---|
| < 13 | Hesap yok: `declare_birth_year` `under_minimum_age` hatası verir, hiçbir şey saklanmaz. İstemci hesabı silmeli; hesapsız çalışma serbest. |
| 13–17 | Hesap var; koro kurma/katılma ve Premium satın alma veli onayına kadar kapalı. |
| 18+ | Onay gerekmez. 17 yaşındaki kullanıcı yeni yılda kendiliğinden açılır. |

- Yaş yalnız yıl farkıdır (doğum günü sorulmaz): yıl içinde 13'üne girecek
  biri o yılın başından itibaren 13 sayılır.
- Doğum yılı bir kez beyan edilince kullanıcı değiştiremez
  (`birth_year_already_set`); yalnız service role (destek) düzeltir.
- Bilinen açık: 13 yaş altı bir çocuk hata aldıktan sonra yeni hesapla farklı
  yıl beyan edebilir. Ret anında hiçbir şey saklanmadığı için sunucu bunu
  engelleyemez; istemci aynı cihazda yeniden denemeyi zorlaştırabilir.

## Saklanan veri (en az)

`public.account_age` (kullanıcı başına bir satır, hesapla birlikte silinir):
doğum yılı, durum (`not_required|pending|confirmed|revoked`), onay metni
sürümü, **maskeli** veli e-postası (`v***@g***.com`), bağlantı belirtecinin
**SHA-256 özeti** (ham belirteç asla), istek/bitiş/onay zamanları, günlük
gönderim sayacı. Velinin tam adresi yalnız gönderim isteği sırasında bellekte
durur ve Resend'e iletilir; veritabanına yazılmaz. Hukuk incelemesi onayın
kanıtı olarak tam adresin saklanmasını isterse bu karar değişir.

`public.consent_recipient_limit`, farklı çocuk hesaplarının aynı adrese
bildirim yağdırmasını engellemek için yalnız gün + normalize adresin
`CONSENT_RATE_LIMIT_SECRET` ile HMAC-SHA256 anahtarını ve sayacı tutar. Düz
adres özeti tutulmaz; anahtar ertesi gün değişir. İki günden eski satırlar yeni
gönderimlerde fırsatçı olarak temizlenir; üretimde ayrıca süreli temizlik işi
kurulması gerekir.

## İstemci sözleşmesi

- **Onay sonrası bağlama (PAY-02b):** satın al / geri yükle önce
  `consentAllows` ile doğum yılı veya veli adımını açar. Yine de mağaza
  akışından (bekleyen onay, açılışta yeniden teslim) gelen bir işlem 403
  `parental_consent_required` alırsa uygulama onay durumunu yeniler; kapı
  `needsBirthYear`/`needsParent`'tan `allowed`'a geçince
  `PurchaseService.syncOwned()` mağaza penceresi açmadan etkin işlemi bir kez
  doğrular. Sunucudaki kapı gevşetilmedi.

RPC (giriş yapmış kullanıcı):

- `declare_birth_year(y int) → jsonb` (aşağıdaki `my_account_consent` şekli).
  Hatalar (mesaj): `not signed in`, `birth_year_invalid`, `under_minimum_age`,
  `birth_year_already_set`.
- `my_account_consent() → jsonb`:
  `{ageBand: "adult"|"minor"|null, birthYear, status: "undeclared"|"not_required"|"pending"|"confirmed"|"revoked", consentRequired: bool, parentEmailMasked, requestedAt, expiresAt, lastSentAt}`
- `create_choir`, `request_join`: onay yoksa `parental_consent_required`
  mesajlı hata (PostgREST'te HTTP 400; istemci mesajı eşleştirmeli).
- `verify-subscription`: 403 `{"error":"parental_consent_required"}`.

Edge Function `parent-consent` (`verify_jwt = false`, kimliği kendisi
doğrular):

| İstek | Cevap |
|---|---|
| `POST /functions/v1/parent-consent` + `Authorization: Bearer <JWT>`, `{"parentEmail": "...", "parentName"?: "..."}` | 200 `{status:"pending", parentEmailMasked, expiresAt}` |
| `POST /parent-consent/status` `{"token"}` | 200 `{state: pending\|confirmed\|expired\|revoked\|invalid, expiresAt}` |
| `POST /parent-consent/confirm` `{"token"}` | 200 `{result: confirmed\|already_confirmed\|expired\|revoked\|invalid}` (form gönderimi → HTML) |
| `GET /parent-consent?token=` | Onay düğmeli HTML (yalnız yerel; GET onay vermez) |

İstek hataları `{"error": kod}`: 401 `unauthorized`, 400 `invalid_json`,
400 `parent_email_invalid`, 400 `parent_email_same_as_account`,
503 `email_not_configured`, 409 `birth_year_required`,
409 `consent_not_required`, 409 `already_confirmed`, 409 `consent_revoked`,
429 `rate_limited` (+ `reason: cooldown|daily_limit|recipient_cooldown|recipient_daily_limit`, ön kontrolde
`retryAfterSeconds`), 502 `email_send_failed`, 500 `storage_failed`.

Sınırlar: hesap başına 60 sn bekleme ve UTC günü başına 3 gönderim; aynı alıcı
için hesaplar toplamında 60 sn bekleme ve UTC günü başına 6 gönderim
(veritabanında satır kilidiyle). Bağlantı 7 gün geçerli, yeni gönderim eski
bağlantıyı geçersiz kılar. Gönderim hakkı e-posta denenmeden önce sayılır;
Resend hatası hakkı geri vermez.

## Onay sayfası

Barındırılan Supabase fonksiyonları HTML sunmaz (`env.ts`, Drive akışı gibi).
E-postadaki bağlantı `https://vocalart.app/veli-onayi.html#token=...`'dir
(belirteç URL parçasında, sunuculara ve günlüklere gitmez). Sayfa
(`site/veli-onayi.html`) `status`'u sorar, açıklamayı gösterir ve yalnız
**"Onaylıyorum"** düğmesiyle `confirm` çağırır; e-posta tarayıcılarının bağlantıyı
önceden açması onay vermez. Sayfadaki fonksiyon adresi `vocalart-koro`
projesine sabittir.

## Sırlar ve deploy (kullanıcı çalıştırır)

```bash
REF=wyzbfossrdvnocgsnfuw
# Önce yerelde: supabase start … && supabase test db && (cd supabase/functions && deno test -A tests/)
supabase secrets set --project-ref $REF RESEND_API_KEY=re_xxx
supabase secrets set --project-ref $REF CONSENT_FROM_EMAIL="Vocalart <koro@mail.vocalart.app>"
supabase secrets set --project-ref $REF CONSENT_RATE_LIMIT_SECRET="$(openssl rand -hex 32)"
# İsteğe bağlı: CONSENT_PAGE_URL (varsayılan site sayfası; yerelde "function"),
# CONSENT_ALLOWED_ORIGIN (varsayılan https://vocalart.app), PRIVACY_URL.
# FUNCTIONS_PUBLIC_URL zaten girili.

supabase migration list --linked      # db push bekleyen TÜM migration'ları uygular
supabase db push --linked
supabase functions deploy parent-consent verify-subscription --project-ref $REF --use-api
npx wrangler pages deploy site --project-name vocalart   # veli-onayi.html
```

`parent-consent` `config.toml`'da `verify_jwt = false`; veli oturumsuz açar,
istek yolu çocuğun JWT'sini kendisi doğrular. Resend alan adı
(`mail.vocalart.app`) giriş kodu için zaten doğrulanmış; aynı göndericiyi
kullanmak önerilir (doğrulanmadı).

## Testler

- Deno (ağsız): `tests/consent_core_test.ts` (yaş bandı sınırları 12/13/17/18,
  belirteç özeti, günlük HMAC alıcı anahtarı, maskeleme, hız sınırı, süre,
  HTML kaçışı, işleyici kodları).
- pgTAP: `tests/parental_consent_test.sql`. Mevcut koro pgTAP dosyaları ve
  `functions/tests/{account,media}_test.ts` yetişkin beyanı eklenerek
  güncellendi.
- Flutter migration sözleşmesi:
  `test/tool/parental_consent_migration_contract_test.dart`.
- Dart `test/choir/online_backend_integration_test.dart` (istemci tarafı) koro
  kurmadan önce `declare_birth_year` çağırmazsa bu migration'dan sonra kırılır.

## Açık işler

- Veli onayını geri alma (`revoked`) için kullanıcı akışı yok; yalnız service
  role elle yapabilir.
- Gizlilik politikası ve KVKK aydınlatma metni güncellemesi, hukuk incelemesi.
- Gerçek Resend gönderimi ve site sayfası canlıda denenmedi.
