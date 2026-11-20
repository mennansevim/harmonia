# Vocalart — Growth Roadmap

**2026-11-17 — İlk sürüm.** Hedef: 12 ayda $100K MRR alan consumer uygulamalarla
(Cal AI, Umax, Rizz, Quittr vb.) aynı oyun kitabıyla yarışmak. Ortak formül:
**duygusal/acil problem + dar niş + görsel/paylaşılabilir çıktı + baştan
planlanmış dağıtım kanalı.** Bu doküman ürün/teknik roadmap'in
([`CURRENT_ROADMAP.md`](./CURRENT_ROADMAP.md),
[`IMPLEMENTATION_ROADMAP.md`](./IMPLEMENTATION_ROADMAP.md)) üstünde büyüme
önceliklerini belirler; çakışmada büyüme kapıları önce gelir. Sayılar
varsayımdır, ilk ölçümlerle güncellenir.

## Hedeften geriye hesap

- Ödeyen kullanıcı başına ortalama gelir ≈ $5/ay (yıllık $39.99 ağırlıklı)
  → **~20.000 aktif abone**.
- Install → ödeme dönüşümü %3–4 → **12 ayda ~500–700K install**.
- Türkiye ARPU'su tek başına yetmez: **İngilizce + global mağaza zorunlu**,
  Türkçe ikinci dil.

## Mevcut durum (2026-11-10 itibarıyla)

| Alan | Durum |
|---|---|
| Ses aralığı testi + `RangeDial` | Var — viral kanca adayı, onboarding'de değil |
| Tek ses / ritim / ezgi egzersizleri | Var — puanlama ekranı kısmen mock |
| Koro modülü (Supabase + Drive) | İleri seviye — kullanıcı doğrulaması yok |
| Gerçek cihaz pitch doğruluğu | **Doğrulanmadı** |
| Paylaşım kartı | Yerel 9:16 çekirdek var; app linki/QR ve cihaz QA açık |
| Abonelik / paywall | Yok |
| Analitik funnel | Opt-in yerel kart-açıldı/paylaşım-istendi var; sağlayıcı ve delivery yok |
| İsim | Üç parça: repo `harmonia`, marka Vocalart, kod Resonia |

## Faz G0 — Odak (1 hafta)

- [ ] Tek isim seç; mağaza adı, paket adı, domain aynı.
- [ ] Konumlandırma: **"Find your voice type & expand your range"**.
      Konservatuvar rotası ileride premium program.
- [ ] Koro modülü feature flag ile kapalı (kod kalır).
- [ ] Kuzey yıldızı metriği: **haftalık yeni ödeyen abone**.
- [ ] Karar `DECISIONS.md`'ye ADR olarak eklenir.

## Faz G1 — Viral MVP (3 hafta)

- [ ] **Onboarding = aralık testi:** aç → mikrofon izni → 10 sn söyle →
      `RangeDial` sonucu. İlk 60 saniyede "aha" anı.
- [x] **Onboarding sonrası güvenli aralık kancası:** Hazır ekranının birincil
      eylemi mevcut aralık testini açar; izin yalnız testteki açık Başla
      eyleminde istenir. Doğrudan açılış ve 60 saniye kapısı tamamlanmış
      sayılmaz.
- [x] **Paylaşım kartı çekirdeği:** 9:16 Story; ölçülen aralık, kadran ve
      eşleme puanı. Ad/hesap/kayıt yok; testin ölçmediği ses tipi veya gerçek
      cohort olmadan yüzdelik uydurulmaz.
- [ ] Paylaşım kartına doğrulanmış app linki + QR ekle; yüzdelik ancak
      karşılaştırılabilir, izinli gerçek cohort oluşursa ayrı kapıyla açılır.
  - [x] Fail-closed yerel link/QR adapter'ı: yalnız association kanıtlı HTTPS
        `/range` yayınlanır; unverified/bozuk yapılandırma görünmez. Gerçek
        domain, AASA/assetlinks ve cihaz açılışı tamamlanmadığı için ana madde açık.
- [ ] **Paywall:** RevenueCat + Superwall (A/B). Haftalık $4.99,
      yıllık $39.99, 3 gün deneme. Paywall kartın hemen arkasında.
- [ ] **Analitik:** PostHog veya Mixpanel; funnel: install → test → kart →
      paylaşım → deneme → ödeme.
- [x] **Yerel paylaşım niyeti çekirdeği:** yalnız araştırma izniyle, boş
      payload'lı kart-açıldı ve paylaşım-istendi olayları. Ağ gönderimi ve
      teslim iddiası yok; sağlayıcı funnelı tamamlanmış sayılmaz.
- [ ] **Doğruluk kapısı:** fiziksel cihazda (iPhone + en az 2 Android)
      pitch hatası ±20 cent içinde. Geçmezse yayın yok.
- [x] AAC kayıt sıkıştırma: online koro WAV'ları yerel AAC-LC/M4A'ya çevrilir;
      yalnız çıktı kaynak WAV'dan küçükse kullanılır, aksi durumda M4A silinir
      ve kayıpsız WAV fallback'i korunur. iOS simülatör codec entegrasyonu ve
      Android derlemesi kanıtlıdır; Android gerçek cihaz/kalite, gerçek şarkı,
      gerçek Drive aktarımı ve eski WAV migration'ı ayrı açık QA kapılarıdır.
- [ ] Mağaza: kanca ekran görüntüleri; ASO anahtar kelimeleri
      "vocal range test", "voice type test", "singing test".
- [ ] Skor dili motive edici; sonuç kırıcı olmamalı.
  - [x] Aralık sonucu dilimi: eşleme “gösterge” olarak adlandırılır; ana kart
        araştırma bandıyla dar/altında etiketi vermez, paylaşım ses tipi veya
        yetenek iddiası taşımaz. Ürün geneli dil ve gerçek kullanıcı kabulü açık.
  - [x] Ders sonucu dilimi: çoklu karışıklık “hata/mistake” değil gözlenen ses
        ayrımı olarak anlatılır; kısa tekrar eylemi “yanlışlar/misses” yerine
        “karışanlar/mix-ups” der. Puan/eşik değişmez; ürün geneli tarama ve
        gerçek öğrenci/eğitimci kabulü açık.

## Faz G2 — Elde tutma (4–6 hafta)

- [ ] Ses tipine özel **günlük 5 dakikalık plan** (ısınma + aralık + tek ses;
      mevcut egzersizler).
- [ ] İlerleme: **"30 günde +3 yarım ton"** grafiği; aralık genişledikçe yeni
      kart → yeniden paylaşım.
- [ ] Streak + günlük push hatırlatma.
- [ ] Haftalık yeniden test: "Sesin değişti mi?" (viral döngüyü yeniden tetikler).

## Faz G3 — Dağıtım (G1 ile paralel başlar)

- [ ] **Tohum:** Agora Voice koristleri (≈35 kişi) gerçek cihaz testi + ilk
      UGC videoları ("koromuzun ses tipleri").
- [ ] **UGC programı:** 20–30 mikro içerik üreticisi; video başına sabit ücret
      + performans bonusu.
- [ ] Formatlar: "sesimi test ettim", tepki videosu,
      "bariton sanıyordum tenor çıktım", duet challenge.
- [ ] Kendi TikTok/Instagram hesapları: günde 1–3 video.
- [ ] Affiliate: şan hocaları ve koro şefleri, öğrenci başına komisyon.
- [ ] Founder içeriği: X / LinkedIn build-in-public.

## Faz G4 — Ölçekleme (3. aydan sonra)

- [ ] Paid UA yalnızca **LTV/CAC > 1.5** olduktan sonra; önce TikTok Spark Ads
      ile en iyi organik videolar.
- [ ] Lokalizasyon: İngilizce → İspanyolca, Portekizce (BR), Almanca.
- [ ] Upsell: konservatuvar programı + AI koç premium katman.
- [ ] Koro modülü şef başına B2B abonelik olarak geri döner.

## Karar kapıları

| Metrik | Hedef | Tutmazsa |
|---|---|---|
| Testi bitiren / install | > %70 | Onboarding'i kısalt |
| Kartı paylaşan / test | > %10 | Kart tasarımı ve skor dili |
| Deneme başlatan / install | > %8 | Paywall A/B testi |
| Deneme → ödeme | > %35 | Değer önerisi / fiyat |
| D7 retention | > %20 | Günlük planı güçlendir |
| 90 günde MRR | > $10K | Konumlandırmayı yeniden düşün |

## Zaman çizelgesi

| Dönem | İş |
|---|---|
| Hafta 1 | G0 + UGC hesaplarının açılması |
| Hafta 2–4 | G1 build, koro pilotu, TestFlight |
| Hafta 5 | Mağaza yayını (TR + global) |
| Hafta 5–10 | G2 + günlük içerik |
| Ay 3+ | Metrikler tutuyorsa G4 |

## Riskler

- **Pitch doğruluğu:** yanlış sonuç ne paylaşılır ne ödeme getirir. G1
  doğruluk kapısı pazarlıksız.
- **Skor dili:** kırıcı sonuç viral döngüyü ters çevirir.
- **Kapsam kayması:** büyüme kapıları geçilmeden koro/B2B işine dönülmez.
- **Rakipler:** Yousician, Vanido, Singing Carrots vb. "ders" konumunda;
  fark "skor + kimlik" konumlanması (bkz. [`COMPETITOR_RESEARCH.md`](./COMPETITOR_RESEARCH.md)).

## Bir sonraki oturum

1. G0 isim ve konumlandırma kararı → `DECISIONS.md`.
2. Aralık testini onboarding'in ilk ekranına taşı.
3. Paylaşım kartı (`RangeDial` tabanlı) prototipi.
