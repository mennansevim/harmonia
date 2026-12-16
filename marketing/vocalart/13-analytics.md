# 13 — Analitik, dönüşüm takibi, A/B testleri

Skill: analytics, conversion-tracking, ab-testing · Kaynak: GROWTH karar kapıları, PRODUCT_SPEC ANALYTICS-01, ADR-048, commit `37fb4ec`.

## 0. Bugün ne var

| Katman | Durum |
|---|---|
| Ürün analitiği sağlayıcısı (PostHog/Mixpanel) | **Yok** |
| Yerel olay çekirdeği | Opt-in, boş payload'lı "kart açıldı / paylaşım istendi"; gönderim yok |
| Satın alma analitiği | RevenueCat **observer** (işlemleri okur; hak kararı vermez) |
| Hata takibi | Sentry kodda; DSN yoksa no-op, PII yok |
| Mağaza analitiği | App Store Connect / Play Console (yayından sonra) |
| Web | Yok |

**Sonuç:** aşağıdaki funnel bugün ölçülemez. İlk iş sağlayıcı seçimi (Faz B kullanıcı kararı).

**Öneri:** PostHog (AB veri bölgesi, self-host seçeneği, feature flag + deney aynı yerde). Koşullar: açık analitik onayı (KVKK), 13 altı hesapsız kullanıcıda yalnız anonim ve onaylı, IDFA/ATT yok, ses/kayıt/serbest metin/ad olay içinde yok.

## 1. Funnel ve olaylar

| Adım | Olay adı | Özellikler (PII yok) |
|---|---|---|
| Install | `app_first_open` | platform, dil, store_country |
| Onboarding | `onboarding_step_viewed`, `onboarding_completed` | step, goal (enum), level (enum) |
| Aralık testi | `range_test_started`, `range_test_completed`, `range_test_invalid` | headphones (bool), duration_s, provenance (`microphone`) |
| Kart | `range_card_viewed` | has_link (bool) |
| Paylaşım | `range_card_share_requested` | variant |
| İlk ders | `lesson_completed` | skill, stage, valid (bool) |
| Aktivasyon | `activated_3days` (hesaplanan) | — |
| Paywall | `paywall_viewed`, `paywall_dismissed` | trigger (lock/menu), plan_shown |
| Deneme | `trial_started` | plan, store |
| Ödeme | `subscription_started`, `subscription_renewed`, `subscription_cancelled` | plan (RevenueCat webhook veya Supabase `subscriptions` tablosundan; istemci olayı değil) |
| Davet | `invite_sent`, `invite_accepted` | channel |
| Koro | `choir_joined`, `assignment_submitted` | role |

Kurallar: geçersiz/mock/synthetic deneme "completed" olarak sayılmaz (`valid=false` ayrı). Gelir olayları sunucu kaynağından (tek doğruluk).

## 2. KPI'lar ve karar kapıları (GROWTH ile eşleme)

| Metrik | Tanım | Hedef | Tutmazsa |
|---|---|---|---|
| Testi bitiren / install | `range_test_completed` (valid) / `app_first_open`, 1. gün | > %70 | Onboarding'i kısalt (06 §2) |
| Kartı paylaşan / test | `share_requested` / `range_test_completed` | > %10 | Kart tasarımı, metni (07) |
| Aktivasyon | 7 günde 3 geçerli çalışma günü / install | `[DOLDUR: ilk cohort sonrası hedef]` | Günlük rota, hatırlatma |
| Deneme / install | `trial_started` / install, 14 gün | > %8 | Paywall testi |
| Deneme → ödeme | ilk yenilemeye geçen / deneme | > %35 | Değer önerisi / fiyat |
| D7 retention | 7. gün geçerli çalışma | > %20 | Günlük plan |
| 90 günde MRR | Sunucu verisi | > $10K | Konumlandırma |
| **Kuzey yıldızı** | Haftalık yeni ödeyen abone | — | — |

Oranlar aynı kapanmış pencereden hesaplanır (ör. 1–7 Ocak install'ları için 14 günlük pencere tamamlandıktan sonra). Kısmi pencere tam dönem harcamasıyla bölünmez.

## 3. Dönüşüm/attribution

- UTM şeması: `utm_source` (tiktok, instagram, reddit, ph, email, teacher), `utm_medium` (organic, paid, affiliate, referral), `utm_campaign` (L-day, ugc-{üretici}, spark-{A|B|C}), `utm_content` (hook #).
- Mağaza: App Store Custom Product Pages + Play Custom Store Listings kanal başına; Apple'ın kampanya bağlantıları (`ct=`), Play referrer.
- Affiliate: offer code / custom listing başına hoca.
- Kart linki: `vocalart.app/range?utm_source=range_card` (sonuç parametresi yok).
- Paid ads: TikTok/Meta SDK **eklenmez** (çocuk kitlesi, gizlilik); SKAdNetwork / Play Install Referrer ile toplu ölçüm. Ücretli kanal ROI kararları bu sınırla verilir.

## 4. İlk 5 A/B testi

Önkoşul: sağlayıcı + feature flag + yeterli trafik. Her test için kol başı örneklem önceden hesaplanır (ab-testing hızlı tablo); erken durdurma yok; tek değişken.

| # | Hipotez | Kontrol | Varyant | Birincil metrik | Koruma metriği | Tahmini örneklem |
|---|---|---|---|---|---|---|
| 1 | Aralık testini onboarding'in 2. ekranına almak testi bitirme oranını artırır | Mevcut (test Hazır ekranında) | Hedef akış (06 §2) | Testi bitiren / install | Onboarding terk, D1 | Bazal %50 varsayımla +10 puan için kol başı ≈ 400 |
| 2 | Puan satırı olmayan kart daha çok paylaşılır | Kart + "eşleme göstergesi" | Kart, puansız | Paylaşım / test | Kart görüntüleme | Bazal %10, +3 puan için kol başı ≈ 1.800 |
| 3 | Paylaşım metni soru biçiminde ("Seninki ne?") daha çok tıklanır | Mevcut metin | Metin A (07) | Link tıklaması / paylaşım | — | Link doğrulanınca |
| 4 | Kilit sayfasında fayda sırası "gelişim panosu" önde deneme başlatmayı artırır | "Tüm ders basamakları" önde | Pano önde | Deneme / paywall görüntüleme | İade/iptal 30 gün | Satış açılınca |
| 5 | Mağaza 1. ekran görüntüsü: aralık kartı vs. dinle-söyle | Kart | Dinle-söyle | Ürün sayfası dönüşümü | — | Play Store Listing Experiments (mağaza içi) |

Fiyat testi bu listede yok: aynı ülkede iki fiyat göstermek güven ve mağaza kuralı riski taşır.

## 5. Raporlama ritmi

Haftalık 30 dk: funnel, kanal tablosu (UTM), en iyi 3 video, iptal nedenleri. Aylık: karar kapıları tablosu + `.agents/product-marketing.md` Learnings satırı önerisi (yalnız planlanan örnekleme ulaşmış sonuçlar).
