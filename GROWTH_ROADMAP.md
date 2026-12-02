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
  - [x] Tekrar kartı sonucu dilimi: zamanlama açıklaması kartı
        “kaçırılan/missed” diye etiketlemez; “yeniden bakılacak/revisit” der.
        Doğru sayısı ve HLR-lite zamanlaması değişmez; ürün geneli tarama ve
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

## 12 haftalık faz planı — açık kapı listesi (2026-11-22)

Kullanıcının paylaştığı 6 fazlı plan ("Duolingo kadar sürükleyici, EarMaster
kadar profesyonel, AI ile kişisel") mevcut kodla eşlendi. Fazların çoğu
sıfırdan özellik değil, **açık kapı kapatma** işidir. Sıra büyüme
kapılarına göre düzeltildi: doğruluk ve analitik başa alındı. `[x]` = kodda
var (cihaz/insan kabulü ayrıca açık olabilir), `[ ]` = açık.

**Kararlar (ADR-047, 2026-11-22):**

- **İsim:** Vocalart kalır; "Harmonia / Harmonia Pro" kullanılmaz.
- **Konum:** genel müzik eğitimi (kulak, ritim, hafıza, ses eşit). G0'daki
  dar niş konum ana vaat değil; aralık testi + kart edinim kancası olarak
  kalır.
- **Premium:** derslerin devamı (ADR-042) + kişisel koçluk (pano,
  karşılaştırma, AI açıklama, haftalık program).
- **Deneme:** 7 gün, yalnız yıllıkta (ADR-043 ile aynı; G1'deki 3 gün /
  $4.99 varsayımı geçersiz).
- **Beceri ekseni:** panoda 4 eksen özeti. Kulak = beş dokunmalı eğitim
  (ölçülmüş doğruluk); Ses = aralık testi göstergesi (mikrofon, cihazda
  doğrulanmadı); Ritim/Hafıza = bugün yalnız pratik basamağı, "henüz
  ölçülmüyor". Kaynaklar tek sayıda birleştirilmez.

### F0 — Doğruluk ve ölçüm temeli (hafta 1–2, planda 12. haftadaydı)

- [ ] Fiziksel cihazda (iPhone + en az 2 Android) pitch hatası ±20 cent
      (G1 doğruluk kapısı; geçmezse yayın yok).
- [ ] Analitik sağlayıcı (PostHog/Mixpanel) ve funnel: install → onboarding
      → aralık testi → kart → paylaşım → deneme → ödeme. Şu an yalnız opt-in
      yerel olay çekirdeği var, sağlayıcı/delivery yok.
- [x] Hata takibi: Sentry kodda (ADR-048); DSN/proje kullanıcıda.

### F1 — Eğitim ve ölçüm altyapısı (plan Faz 01)

- [x] Beceri haritası + 0–4 yol seviyesi (DESIGN-30; eşikler taslak).
- [x] Sonuç/gelişim geçmişi yerel kaydı (history store, DATA-03).
- [ ] "Standart 0–100" yalnız ölçülmüş, geçerli denemeden; ölçülmeyen beceri
      null/"bilinmiyor", mock/sentetik/diagnostic başarıya çevrilmez
      (AGENTS kuralı). Tek sayı kaynağı/durumu silmemeli.
  - [x] F1-RESULT-01 ortak model kapısı: yalnız `microphone`/`touch` öğrenen
        kanıtı başarı ve gelişim üretebilir; `mock`/`synthetic`/`unverified`
        tanı amaçlı kalır. Tüm sonuç üreticilerinin denetimi F1-RESULT-06 ile
        kapandı.
  - [x] F1-RESULT-02 aralık dilimi: provenance kayıt analyzer'ından geçmiş
        yazımına kadar korunur; yalnız öğrenen kanıtı aralık puanı/register/
        tamamlanma durumunu kalıcılaştırır.
  - [x] F1-RESULT-03 melodi/alkış dilimi: tanı sonucu gösterilebilir; yalnız
        öğrenen kaynağı seviye, seri, tur ve deneme sınavı ilerlemesi üretir.
        Ortak `ExerciseResult` dönüşümü ve tüm üretici denetimi açık.
  - [x] F1-RESULT-04 melodi/alkış ortak geçmişi: uygun mikrofon turları
        `ExerciseResult` v2 ile yerel history'ye yazılır; yalnız ilgili
        `memory`/`timing` ölçülür, `overall` ve cihaz doğruluğu ölçülmez.
  - [x] F1-RESULT-05 aralık ortak geçmişi: uygun mikrofon koşusu aynı
        `ExerciseResult` v2/history yoluna yazılır; eşleme yalnız `accuracy`
        göstergesidir, `overall` ve cihaz doğruluğu ölçülmez. Karışık
        kaynak/analyzer sürümü fail-closed.
  - [x] F1-RESULT-06 geniş üretici denetimi: tek ses, perde karşılaştırma,
        tonik/derece ve ritim taklidi gerçek codec'leri ortak 0–100,
        geçerlilik ve provenance kapısında regresyon testleriyle kilitlendi.
- [x] Alkış ritmi, melodi yankısı ve aralık üreticilerinin aynı sonuç
      sözleşmesine bağlandığının dar kapsamlı denetimi.
- [x] Uygulamadaki diğer sonuç üreticilerinin ortak sözleşme ve provenance
      bakımından geniş denetimi.

### F2 — Onboarding ve seviye belirleme (plan Faz 02)

- [x] Hedef seçimi, onboarding akışı, 3 dokunmalı yerleştirme turu
      (SHELL-03a).
- [x] Hazır ekranından aralık testine birincil yol (GROWTH-03a).
- [ ] Aralık testi onboarding'in ilk "aha" anı (G1; 60 sn kapısı açık).
- [ ] Eğitimci onaylı seviye tanımı (SHELL-03b).
- [x] İlk 7 günlük plan görünümü (taslak projeksiyon, Bugün'den).

### F3 — Günlük eğitim döngüsü (plan Faz 03)

- [x] Günlük XP hedefi, üç görev, seri sayfası, sessiz gün, rozetler
      (DESIGN-28/29).
- [x] Tekrar kartları HLR-lite, solma işareti (DESIGN-30).
- [x] Maskot konumu/cesaret pozları, alkış rig'i (DESIGN-27, MASCOT-08).
- [x] 3 / 8 / 15 dakikalık seans seçimi (yalnız bugünün rotası).
- [x] Zayıf beceriye göre egzersiz: derin seansta en zayıf ölçülmüş
      dinleme becerisi adımı, testli (kanıt yoksa adım yok).
- [ ] Bütün katmanın simülatör/cihaz ve 2.0x yazı turu.

### F4 — Gelişim takibi ve AI koç (plan Faz 04)

- [x] Dört eksen özeti Gelişim'de; Kulak için bu hafta / geçen hafta farkı
      (DESIGN-31). Ritim/Hafıza ölçüm kaydı yok, Ses gösterge.
- [x] Kulak için aylık karşılaştırma ve 8 haftalık trend grafiği.
- [ ] "30 günde +n yarım ton" aralık grafiği (aralık ölçümü cihazda
      doğrulanana kadar açık).
- [x] Ritim/hafıza turlarının doğru oranını mikrofon kaynağı olarak kaydetme
      (ADR-049; alkış → Ritim, melodi yankısı → Hafıza, GÖSTERGE etiketi;
      dokunmalı ritim yankısı ayrı kalır). Cihaz doğrulaması açık.
- [x] Güçlü/zayıf yön deterministik; AI yalnız açıklar, `coach` Edge
      Function üzerinden, onay kapılı (AI-03, kod). Secret, migration,
      deploy ve gerçek model cevabı kullanıcı yetkisiyle açık.
- [x] Haftalık yeniden test kartı "Sesin değişti mi?" (uygulama içi;
      push bildirimi yok).

### F5 — Premium ve gelir (plan Faz 05, G1 paywall ile birleşir)

- [x] Satın alma altyapısı: `in_app_purchase`, `verify-subscription`,
      `my_entitlement()`, Play void tombstone, ortam ayrımı (PAY-02a–e).
- [x] Premium ders kilidi kodu (ADR-042), `gateEnabled`/`salesEnabled`
      kapalı.
- [x] Fiyat ve deneme kararı: aylık ₺99, yıllık ₺599,99, 7 gün deneme
      yalnız yıllıkta (ADR-043, ADR-047). Global/USD fiyatı açık.
- [ ] Mağaza ürünlerinin App Store Connect / Play Console'da açılması.
- [ ] Kişisel koçluk katmanının Premium'a bağlanması (ADR-047): koç kartı
      `ProFeature.coach` olarak bağlı; pano ve haftalık program açık.
- [ ] Migration + pgTAP gerçek PostgreSQL'de, StoreKit/Play sandbox, deploy
      (kullanıcı yetkisi).
- [x] Paywall yerleşimi: menü + kilitli içerikte alt sayfa (ADR-048).
- [ ] Restore akışı ve paywall'ın cihazda denenmesi (satış/kapı açılınca).

### F6 — Kalite ve yayın (plan Faz 06)

- [ ] Paywall A/B altyapısı (F0 analitiği gerektirir).
- [ ] Onboarding/ders tamamlama funnel ölçümü (F0'a bağlı).
- [ ] Kademeli yayın (TestFlight → TR → global), mağaza görselleri ve ASO.
- [ ] Paylaşım kartına doğrulanmış link + QR (domain, AASA/assetlinks).

### Kalan işin yürütme fazları (2026-11-22)

**Faz A — hemen kodlanabilir: tamam (2026-11-22, cihazda görülmedi).**
1. 3 / 8 / 15 dk seans seçimi; 15 dk'da zayıf beceri adımı (F3).
2. İlk 7 günlük plan görünümü (F2).
3. Kulak için aylık karşılaştırma ve trend grafiği (F4).
4. Haftalık "Sesin değişti mi?" yeniden test hatırlatması (F4).

**Faz B — kod + kullanıcı kararı:**
- Analitik sağlayıcısı (PostHog/Mixpanel). Hata takibi: Sentry seçildi, kodda.
- Ritim/hafıza turlarını ölçüm olarak kaydetme: **karar verildi (ADR-049)**, kod egzersiz refactor'u ile.
- Tüm egzersizlerin ortak sonuç sözleşmesi denetimi (F1).
- Paywall yerleşimi: menü + kilitli içerik seçildi, kodda (ADR-048).

**Faz C — kullanıcı yetkisi / dış kapılar:**
- Cihazda ±20 cent doğruluk (iPhone + 2 Android), simülatör/cihaz turları.
- Mağaza ürünleri, StoreKit/Play sandbox, `verify-subscription` ve
  `parent-consent` deploy, site yayını, KVKK hukuki okuma.
- Eğitimci onayı (seviye tanımı, eksen eşlemesi), TestFlight, domain/AASA.

**Sonraki sürüm (2.0):** Konservatuvar akademisi, koro çalışma alanı 2.0,
AI vokal koç 2.0, eğitmen/kurum platformu — G4 ve R4 kapıları geçilmeden
başlamaz.

## Bir sonraki oturum

1. Simülatör/cihazda Gelişim panosu kontrolü; ritim/hafıza ölçüm kararı.
2. F0: cihaz doğruluk ölçümü ve analitik sağlayıcı seçimi.
3. Aralık testini onboarding'in ilk ekranına taşı.
4. Paylaşım kartına doğrulanmış link + QR.
