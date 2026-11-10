# Koro (ADR-041) — devam prompt'u

Aşağıdaki metni yeni bir oturuma olduğu gibi ver.

---

Resonia/Vocalart reposundayız (`/Users/sevimm/Documents/Projects/vocalart`). Önce `AGENTS.md`,
`MODEL_HANDOFF.md` (en üstteki CHOIR-B girdileri), `DECISIONS.md` ADR-041, `CURRENT_ROADMAP.md`
(en üst 4 girdi) ve `supabase/README.md`'yi oku. Commit, push, deploy ve hesap ayarı değişikliği
yalnız benim açık onayımla yapılır.

## Şu ana kadar yapılan (main'de, origin'e push'lu: `e7736ec`, merge `4b24b5c`)

- **Çevrimiçi koro (Faz 1–3)**: Supabase (Auth + Postgres RLS + Edge Functions) + koronun Google
  Drive'ı. Kod: `lib/choir/online/`, `lib/choir/data/choir_remote.dart`, `ChoirStore` aynası
  (`remote`, `onlineChoirIds`, `syncOnline`, `ensureMedia`, `leaderDecide`, `partTakes`, rol bilen
  `reviewQueue`), `lib/choir/domain/choir_access.dart` (yetki kuralı), `supabase/migrations/` (3
  dosya), `supabase/functions/` (`media`, `drive-oauth`, `_shared/`), testler `supabase/tests/`,
  `supabase/functions/tests/`, `test/choir/online_*`.
- Kararlar: Drive ana dosya deposu (koro hesabı `agoravoiceschoir@gmail.com`), kaydı aynı parti +
  partisyon şefi dinler, şef yalnız partisyon şefinin "Şefe gönder" dediğini görür, tek şef,
  giriş e-posta kodu (Apple/Google girişi sonra), pilot 35 kişilik kendi koromuz.
- **Google Cloud**: proje koro hesabında ("My First Project", `coral-environs-514320-a8`), Web
  OAuth istemcisi `Vocalart Supabase`, yönlendirme
  `http://127.0.0.1:54321/functions/v1/drive-oauth/callback`, kapsamlar `openid`,
  `userinfo.email`, `drive.file` (hassas/kısıtlı yok), uygulama **Testing**, koro hesabı test
  kullanıcısı. Sırlar yalnız `supabase/functions/.env.local` (git yok sayıyor).
- **Drive klasör yerleşimi gerçek Drive'da doğrulandı (2026-11-10)**: `_shared/layout.ts`,
  ADR-041 "Drive klasör yerleşimi", ağaç `supabase/README.md`'de. Yerel sunucu + gerçek Google:
  şef MIDI/nota (eser + Kaynaklar), korist kaydı, partisyon şefi sesli notu → 6/6 upload →
  finalize → GET aynı bayt. Dosyalar sentetik baytlardı (çalınabilir ses/nota değil).
- **Hesap silme (2026-11-11)**: koro sekmesinde "Hesabı sil"; `account/delete` Edge Function +
  `_delete_account`. Şef önce koroyu siler. Gerçek Google Drive'da silme henüz denenmedi;
  uzak projeye `account` fonksiyonu da deploy edilmeli.
- Koro Drive'ında iki deneme klasörü duruyor: eski `Vocalart · Drive Deneme` ve yeni
  `Vocalart/Drive Deneme Korosu`. Silmeyi bana sor.

## Sıradaki işler (sırayla)

1. Yerel stack kapalıysa `supabase start -x
   studio,imgproxy,realtime,storage-api,logflare,vector,supavisor,postgres-meta`; fonksiyonlar
   gerçek Google ile: `supabase functions serve --env-file supabase/functions/.env.local`.
   Drive izni Testing modunda 7 günde düşer; düştüyse uygulamadan yeniden bağla (izni ben veririm).
2. **Simülatörde uygulama akışı** (gerçek Drive): `flutter build ios --simulator --debug
   --dart-define=SUPABASE_URL=<yerel API_URL> --dart-define=SUPABASE_KEY=<PUBLISHABLE_KEY>`;
   giriş kodu Mailpit'ten (`MAILPIT_URL`). Şef: koro kur → Drive'ı bağla → ödev + MIDI;
   korist: katıl → kayıt gönder; partisyon şefi: Şefe gönder; şef: dinle/geri dön.
3. **Benim tarafımda bekleyenler (hatırlat, zorlama)**: uzak proje kuruldu (2026-11-11,
   `vocalart-koro`, Mumbai; DB, fonksiyonlar, sırlar, Google yönlendirme tamam); Resend SMTP
   kuruldu ve kod e-postası ulaştı (`mail.vocalart.app`, 6 hane/10 dk); eski not: + 6 haneli kod şablonları (ertelendi);
   Google uygulamasını yayına almak için ana sayfa + gizlilik politikası (KVKK metniyle birlikte);
   KVKK yurt dışı aktarım (veri Mumbai'de); auth ayarlarını uzak projeye aktarmak;
   `rotori-app/design/vocalartdata/client_secret_*.json` dosyasını repo dışına almak.
4. **Faz 4 adayları**: kayıt ekranında PDF nota (şef ölçü aralığına sayfa atar); AAC sıkıştırma
   (2 dk WAV ≈ 10 MB); kaldığı yerden yükleme + çevrimdışı kuyruk; push bildirim; koro/üye
   silinince Drive temizliği (hesap silmede kişinin dosyaları zaten siliniyor); davet universal link; Apple/Google girişi; gizlilik manifesti ve
   mağaza veri etiketleri (sunuculu derleme e-posta/kimlik/ad/ses topluyor).
5. **Commit**: yalnız ben istersem; push/deploy ayrıca onayımla.
