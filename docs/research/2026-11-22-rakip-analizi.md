# Vocalart — rakip analizi ve artı/eksi (2026-11-22)

Masa başı araştırma (App Store TR/US sayfaları, basın, yardım sayfaları).
Uygulamalar cihazda denenmedi; Play Store puanları ikincil kaynaktan, fiyatlar
anlık görüntü. "Doğrulanmadı" yazan iddialar kanıtsızdır. Önceki çalışmalar:
[`COMPETITOR_RESEARCH.md`](../../COMPETITOR_RESEARCH.md),
[`COMMERCIAL_BENCHMARK_2026-10.md`](../../COMMERCIAL_BENCHMARK_2026-10.md).
Konum ADR-047: genel müzik eğitimi, 4 eksen (Kulak, Ses, Ritim, Hafıza).

## 1. Rakip özeti

| Uygulama | Odak | Türkçe | Mikrofon | Oyunlaştırma | Puan (TR / US) | TR fiyatı |
|---|---|---|---|---|---|---|
| Duolingo Music | Piyano temelli müzik okuryazarlığı | Ana uygulama var, Music doğrulanmadı | Yok | Seri, XP, lig, maskot | Ana uygulama 4,7 / 510 bin | Super ₺139,99–1.439,99, 14 gün deneme |
| EarMaster | Kapsamlı kulak + solfej + sınav (ABRSM/RCM) | **Var** | Var (söyleme, alkış, MIDI) | Zayıf | 4,8 / 40 · US ~4,6 | Paketler ₺49,99–799,99 |
| Simply Sing | Şarkıyla vokal | Yok | Var | Kilit açma | 4,5 / 2,3 bin · 4,7 / 171 bin | ₺149,99–3.499,99 |
| Yousician | Enstrüman + şarkı | Yok | Var, olgun | Yol, görevler | 4,6 / ~2 bin | Yıllık ₺329,99–1.299,99 |
| Complete Ear Trainer | Kulak, 150+ egzersiz | Yok | Yok | Yıldız, başarı, liderlik | 5,0 / 10 · 4,7 / 203 | Tek seferlik ₺199,99 |
| Functional Ear Trainer | Tonal derece tanıma | Yok | Yok | Hatırlatıcı | 4,9 / 80 · 4,9 / 3,4 bin | Plus ₺999,99 (tür doğrulanmadı) |
| Perfect Ear | Geniş kulak + ritim + teori | Yok | Kısmen (doğrulanmadı) | Yok | 4,7 / 122 | Premium ₺799,99 |
| Modalissimo (yeni) | Kulak + mikrofon perde/ritim | Yok | Var | Doğrulanmadı | Yeni | US $22,99/yıl, $34,99 ömür boyu |
| Türkçe solfej/konservatuvar | — | — | — | — | Doğrulanmış uygulama bulunamadı | — |

### Kısa değerlendirmeler

- **Duolingo Music** — en büyük tehdit. Alışkanlık motoru ve marka var, ama
  içerik yüzeysel bulunuyor (inceleme: 4 ay ≈ ders kitabının iki sayfası);
  aralık/akor/dizi ve şarkı söyleme yok görünüyor. Genişlerse rekabet sertleşir.
- **EarMaster** — içerik derinliğinde referans; Türkçe tek ciddi rakip. Eski,
  araç gibi hissettiriyor, paket paket fiyat karmaşık, Türk müziği yok,
  günlük döngü yok.
- **Simply Sing / Yousician** — mikrofon algılama ve şarkı kataloğu güçlü,
  pahalı, Türkçe yok, kulak eğitimi yok/sınırlı. Simply Sing yorumlarında
  algılama doğruluğu ve erken paywall şikayeti var.
- **Complete Ear Trainer / Perfect Ear / FET** — ucuz, tek seferlik, kapsamlı
  dokunmalı kulak eğitimi; görsel olarak eski, mikrofon/ritim/maskot zayıf.
  Fiyat algısını aşağı çekiyorlar (₺199,99 ömür boyu).

## 2. Fiyat konumu

Vocalart planı: aylık ₺99, yıllık ₺599,99, 7 gün deneme yalnız yıllıkta
(ADR-043/047). Yousician Premium+ yıllığın yarısından az; Simply Sing ve
Super Duolingo üst noktalarının altında; tek seferlik kulak uygulamalarının
(₺199,99–999,99) üstünde. Abonelik gerekçesi içerik akışı, günlük döngü ve
kişisel koçluk olmalı; "daha fazla egzersiz" tek seferlik rakiplerle kaybeder.

## 3. Pazar boşlukları

1. **Türkçe + günlük döngü + kulak eğitimi** — Türkçe arayüzlü oyunlaştırılmış
   kulak eğitimi bulunamadı (kanıt değil, "bulunamadı" düzeyi).
2. **Türk müziği / aksak ritim** — taranan hiçbir rakipte 5/8–10/8 yok.
3. **Konservatuvar özel yetenek sınavı** — EarMaster ABRSM/RCM yapıyor; Türkiye
   sınavı için uygulama bulunamadı (talep mevsimsel, Ağustos–Eylül).
4. **Dört eksen birleşimi** — vokal uygulamalarında kulak yok, kulak
   uygulamalarında mikrofon/döngü yok; EarMaster ve Modalissimo birleştiriyor
   ama Duolingo tarzı döngüden yoksun.
5. **Koro** — koro çalışma alanı (kayıt, Drive) rakiplerde görülmedi
   (VocalCentric hariç, bkz. önceki araştırma).
6. **Orta fiyat bandı** — Türkçe, oyunlaştırılmış, ₺600/yıl civarı boş görünüyor.

## 4. Vocalart artıları

| Artı | Kanıt (kod/belge) | Rakibe göre |
|---|---|---|
| Türkçe-önce, iki dilli arayüz | `tr()` her metinde, TR/EN | EarMaster dışında hiçbirinde Türkçe yok |
| Türk müziği: aksak 5/8–10/8 alkış ritmi | `aksak_patterns.dart`, `clap_rhythm.dart` | Rakiplerde bulunamadı |
| Dört eksen tek uygulamada | 5 kulak eğitimi, aralık testi, tek ses, ezgi tekrarı, alkış | Vokal ve kulak uygulamaları ayrı ayrı |
| Tam motivasyon katmanı | XP hedefi, görevler, seri, sessiz gün, rozet, HLR-lite tekrar, yol seviyesi, 3/8/15 dk seans | EarMaster/CET/Perfect Ear'da zayıf |
| Ölçüm dürüstlüğü | Provenance kapısı (F1-RESULT-01/02), deterministik skor, ölçülmeyen null | Yanlış algılama şikayeti alan Simply Sing'e karşı güven farkı |
| Konservatuvar ve koro | Deneme sınavı, koro Supabase + Drive + AAC | Türkiye sınavı için rakip yok |
| Kişisel koç | 4 eksen profili, Kulak trendi, AI açıklama (onaylı, deterministik hesap) | Rakiplerde istatistik var, açıklayan koç yok |
| Çocuk güvenliği | 13 yaş altı hesapsız, ebeveyn onayı fonksiyonu, PII'siz Sentry | Rakiplerde ayrı konumlanma yok |
| Teknik altyapı hazır | Satın alma + doğrulama, Sentry, 2181 test, imzalı IPA 1.0.35 | — |
| Fiyat | ₺99 / ₺599,99 | Abonelikli rakiplerin altında |

## 5. Vocalart eksileri

| Eksi | Etki | Rakipte durum |
|---|---|---|
| Cihazda pitch/alkış doğruluğu doğrulanmadı (±20 cent kapısı) | Yayın engeli; yanlış sonuç güveni ve paylaşımı öldürür | Yousician/EarMaster olgun |
| Egzersiz deneyimi dağınık: 3 tasarım dili, eski `features/` ekranları, alkışta kuş↔el geçişi, iki ayrı ritim kartı | Profesyonel his zayıf, öğrenme yolu belirsiz | Duolingo tek şablon, EarMaster tip başına tutarlı |
| Ritim ve Hafıza henüz ölçülmüyor (ADR-049 kodu yok) | 4 eksenin ikisi boş görünüyor | EarMaster ritim/melodi puanlıyor |
| Nota okuma, deşifre, dikte yok | Konservatuvar sınavının ağırlıklı kısmı eksik | EarMaster, Perfect Ear, CET'de var |
| Şarkı/repertuvar yok | Vokal kullanıcı için eğlence ve hedef zayıf | Simply Sing, Yousician, Duolingo şarkı temalı |
| Analitik yok | Funnel, A/B, retention ölçülemiyor | — |
| Yayında değil: mağaza ürünleri, TestFlight, gerçek kullanıcı yok | Pazar kanıtı sıfır | Rakipler milyonlarca kullanıcıda |
| Eğitimci onayı yok (seviye, eksen eşlemesi) | "Profesyonel" iddiası savunmasız | EarMaster sınav kurumlarıyla hizalı |
| Konum değişti (dar niş → genel müzik) | Dev rakiplerle doğrudan yarış; fark Türkçe/Türk müziği/koro'dan gelmeli | — |
| Kapsam geniş, ekip küçük | Koro, sınav, AI, maskot, kulak aynı anda; derinlik dağılıyor | — |
| İsim parçalı (repo Resonia, marka Vocalart) | İç karışıklık, düşük risk | — |

## 6. Çıkarımlar

1. **Fark cümlesi:** "Türkçe, Türk müziğini de bilen, her gün 5–15 dakikalık
   müzik koçu" — Duolingo'nun döngüsü + EarMaster'ın derinliği + aksak ritim
   ve konservatuvar/koro bağlamı.
2. **Önce güven:** cihaz doğruluk kapısı ve egzersiz refactor'u (tek tutarlı
   ders ağacı, ADR-049 ölçümü) pazarlamadan önce gelir.
3. **Abonelik değeri:** içerik derinliği (dikte/deşifre, ileri basamaklar) ve
   kişisel koçluk; tek seferlik rakiplere "daha çok egzersiz" ile değil
   "programın devamı ve koç" ile karşı durulur.
4. **Duolingo izlenmeli:** Music Türkçe genişlerse günlük döngü avantajı
   kapanır; o zaman fark tamamen Türk müziği, vokal ve sınav olur.

## Kaynaklar

TR App Store: [Duolingo](https://apps.apple.com/tr/app/id570060128),
[EarMaster](https://apps.apple.com/tr/app/id1105030163),
[Simply Sing](https://apps.apple.com/tr/app/id1592900217),
[Yousician](https://apps.apple.com/tr/app/id959883039),
[Functional Ear Trainer](https://apps.apple.com/tr/app/id1088761926),
[Perfect Ear](https://apps.apple.com/tr/app/id1440768353) ·
[Complete Ear Trainer US](https://apps.apple.com/us/app/id1012455471) ·
[Modalissimo](https://apps.apple.com/app/id6766067876) ·
[Duolingo blog](https://blog.duolingo.com/duolingo-music/) ·
[TechRadar](https://techradar.com/computing/software/duolingos-new-music-platform-will-teach-you-the-basics-of-playing-tunes) ·
[EarMaster destek](https://www.earmaster.com/22-support/cloud-teacher-support.html) ·
[American Songwriter: Simply Sing](https://americansongwriter.com/simply-sing-review/) ·
[Common Sense Media: Yousician](https://www.commonsensemedia.org/app-reviews/yousician-your-personal-music-teacher) ·
[İdil Dergisi](https://www.idildergisi.com/makale/pdf/1624448978.pdf).
