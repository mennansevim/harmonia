# Vocalart — Tasarım, Premium ayrımı, müfredat derinliği ve eksikler analizi

**Tarih:** 2026-11-19 · **Durum:** öneri. Kod değişmedi; ADR-042/043 ve
`ProPlan` olduğu gibi duruyor. Fiyat, kapı ve ücretsiz sınırı ile ilgili her
madde **kullanıcı kararı** ister (§9).

**Kaynaklar:** 86 ekranlık yerel tur
(`flutter test test/trainer/screenshot_tour_test.dart --dart-define=TOUR_DIR=…`),
`curriculum.dart`/`pro_plan.dart` üzerinde sayım, mevcut belgeler
([COMPETITOR_RESEARCH](../../COMPETITOR_RESEARCH.md),
[ENGAGEMENT_RESEARCH](../../ENGAGEMENT_RESEARCH_2026-11.md),
[COMMERCIAL_BENCHMARK](../../COMMERCIAL_BENCHMARK_2026-10.md),
[FEATURE_BACKLOG](../../FEATURE_BACKLOG.md), [LEARNING_MODEL](../../LEARNING_MODEL.md),
[SINAV_2_3_4_SES_KATALOGU](./SINAV_2_3_4_SES_KATALOGU.md)) ve 2026-11-19 masa
başı web araştırması. Mevcut belgeleri tekrar etmez; yeni bulgu ve karar
noktalarına odaklanır.

> Kanıt sınırı: ekranlar test ortamında render edildi (gerçek cihaz değil).
> Rakip fiyatları mağaza/satıcı sayfalarından; dönem eşlemesi doğrulanmayanlar
> "doğrulanmadı" diye işaretli. Benchmark'lar ABD ağırlıklıdır, Türkiye için
> garanti değildir. Hiçbir rakip ekranı/metni kopyalanmaz.

---

## 1. Yönetici özeti

1. **Asıl sorun içerik uzunluğu.** Bugün 5 ders yolunda toplam **128 durak**
   var (her ders 8 soru → ≈1.000 soru), artı 20 ritim ve 14 ezgi seviyesi.
   Günde 2–4 durak çalışan bir öğrenci tüm ders yollarını **5–9 haftada**
   bitirir. Konservatuvar sınavı Ağustos–Eylül'de; bir öğrencinin 9–12 ay
   kalması gerekir. Yani "eğitim olabildiğince uzun sürsün" hedefinin önündeki
   engel tasarım değil, **müfredatın derinliği**.
2. **"İlk 5 ders ücretsiz" fikri zaten kodda var — beceri başına.** ADR-042'ye
   göre her becerinin 1. basamağı (Başlarken + 5 ders + Ara durak 1) ücretsiz:
   5 yolda 35 durak (%27), ritimde 7/20, ezgide 6/14. Toplamda "ilk 5 ders"
   (beceri başına değil) çok dar kalır: 1–2 günde biter, alışkanlık 7. güne
   ulaşmadan paywall'a çarpar. **Öneri: beceri başına sınırı koru**, paywall
   anını tasarla (§5).
3. **Zorluk artışı tek eksenli.** Her yeni öğe 1 ders + 1 karışık tekrar
   alıyor; tüm zorluk "havuza bir öğe daha ekle". Yön (aşağı) ancak aralık
   yolunun 24. dersinde, armonik 25.'de, bölge sonda geliyor. Rakiplerin
   ortak merdiveni (yukarı → aşağı → armonik → referanssız → söyle) her
   basamağa dağıtılmalı (§6).
4. **Tasarım dili tutarlı ve olgun** (Okyanus teması, maskot, kart destesi,
   net birincil eylem). Zayıflıklar: yeni kullanıcıya **sıfırlarla karşılama**,
   **uyarı/feragat yorgunluğu**, 32 satırlık aynı görünümlü kilit listesi,
   ana vaadin (konservatuvar) onboarding'de ekran altında kalması, "DENEYSEL"
   etiketlerinin çekirdek özelliklerde durması (§3).
5. **Türkiye'de sınav odaklı rakip uygulama bulunamadı.** En yakını BİLSEM
   müzik uygulaması (5. soruda abonelik istemi). Yabancı kulak eğitimi
   uygulamaları Türkçe sınav formatına uymuyor. Boşluk gerçek, ama
   kanıt masa başı (§4).
6. **İki karar çatışması açık:** (a) GROWTH_ROADMAP global/haftalık $4.99 +
   3 gün deneme + aralık kartından hemen sonra paywall diyor; ADR-043 TR
   ₺99/₺599,99 + yalnız yıllıkta 7 gün deneme diyor. (b) GROWTH koroyu
   bayrakla kapatmayı öneriyor; uygulama Koro'yu üst seviye sekmede gösteriyor.
   İkisi de kullanıcı kararı (§9).

---

## 2. Bugünkü yapı — sayılarla

`trainerPaths` üzerinde 2026-11-19 sayımı (geçici test, silindi):

| Yol | Durak | Ücretsiz (ADR-042) | Ara durak | Son havuz | Not |
|---|---|---|---|---|---|
| Nota | 28 | 7 | 3 + final | 12 nota | Pes/tiz yalnız son 2 derste |
| Aralık | 32 | 7 | 4 + final | 12 aralık | Aşağı: ders 24, armonik: ders 25 |
| Akor | 20 | 7 | 2 + final | 9 akor | Çevrim yok; bölge 1 derste |
| Dizi | 25 | 7 | 3 + final | 11 dizi | Başka başlangıç notası 1 derste |
| Akor yürüyüşü | 23 | 7 | 3 + final | 9 yürüyüş | Ton değişimi 1 derste |
| **Toplam** | **128** | **35 (%27)** | | | ≈1.000 soru |
| Ritim merdiveni | 20 seviye | 7 | — | 4–16 vuruş | Noktalı yardım 10 vuruşa kadar |
| Ezgi tekrarı | 14 seviye | 6 | — | 3–8 nota | 10 sn analiz sınırı |

**Süre tahmini (varsayım):** bir ders 8 soru ≈ 3–4 dk. Onboarding'deki
10 dk/gün hedefinde Bugün rotası 3 adım (nefes + ders + ses adımı) gösteriyor,
yani pratikte **günde ~1–2 ders durağı**.

| Senaryo | Ücretsiz kısmın bitişi | Tüm ders yollarının bitişi |
|---|---|---|
| Tek beceri (Bugün rotasının yaptığı) | 7 gün | Aralık yolu ≈ 4–5 hafta |
| 5 becerinin hepsi, günde 2 durak | ≈ 18 gün | ≈ 9 hafta |
| Hevesli öğrenci, günde 4 durak | ≈ 9 gün | ≈ 5 hafta |

Sonuç: Premium satın alan bir kullanıcı **2–3 ay içinde içeriği bitirip**
aboneliği iptal eder. Yıllık planın (₺599,99) değeri ancak 9–12 aylık içerikle
savunulur. RevenueCat 2026'ya göre yıllık abonelerin ≈%72'si ilk yıl içinde
iptal ediyor ([kaynak](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026.md));
içerik bitince bu oran büyür.

---

## 3. Uzman tasarımcı gözüyle ekran incelemesi

Dosya adları tur çıktısındaki ekranlardır. Önem: **Y** yüksek, **O** orta, **D** düşük.

### 3.1 Güçlü taraflar (korunmalı)

- **Tutarlı görsel dil:** koyu lacivert zemin, tek vurgu rengi (sun sarısı)
  yalnız birincil eylemde; her ekranda tek, alt kenara sabit büyük CTA.
  Bilişsel yük düşük, başparmak erişimi iyi.
- **Maskot** (kulaklıklı kuş) bağlama göre poz alıyor (okuyan, kupa tutan,
  mikrofonlu) — Duolingo örüntüsünün özgün ve sıcak bir uyarlaması.
- **Ders içi öğretim kalitesi:** `17_lesson_listen` (Büyük 2'li) piyano
  klavyesinde yarım sesleri numaralıyor, "Başka yerden" ile transpoze
  ediyor — rakiplerin çoğunda olmayan, iyi bir mikro-ders.
- **Hata geri bildirimi:** `24_quiz_feedback` "Senin cevabın / Doğrusu"
  ikilisini çalınabilir yapıyor. Kullanıcının istediği "hatayı anla" deneyimi
  burada zaten var.
- **Ritim sonucu** (`49_clap_result`): Dinle → Say → Alkışla adım rozetleri,
  zamanında/kaymış/eksik-fazla üçlüsü — net ve oyunsu.
- **Şeffaf üyelik** (`33_membership`): "Önce değeri gör" başlığı güven verici.

### 3.2 Sorunlar ve öneriler

| # | Ekran | Gözlem | Önem | Öneri |
|---|---|---|---|---|
| D1 | `04_ob_goal` | Hedef listesi 6 madde; ürünün Premium vaadi **"Konservatuvar sınavına çalışmak" ekranın altında, kesik**. | Y | Konservatuvarı 2. sıraya al ya da ilk ekranda 3 büyük kart: *Sınava hazırlanıyorum / Koroda söylüyorum / Kulağımı geliştiriyorum*. Sınav seçilirse **sınav tarihini** sor (geri sayım planı, §7). |
| D2 | `09_home` | Yeni kullanıcı ilk ana ekranda iki büyük **"0 gün seri / 0 gün bu hafta"** kartı görüyor. Boş durum motivasyonu düşürür. | Y | 0 iken bu kartları gizle; yerine "İlk günün: 3 adım, ~10 dk" ilerleme halkası. Seri 1 olunca kartlar gelsin (kutlamayla). |
| D3 | `09_home`, `26_progress`, `28_progress-3`, `20_session_end` | Feragat yorgunluğu: "Kayıtlar cihazdan çıkmaz. Mikrofon isteğe bağlı.", "XP … müzikal yetenek ölçümü değildir", "Rozetler … beceri ya da ses kalitesi ölçmez", "ÖLÇÜLMEDİ — Nefes … puan verilmez". Ölçüm dürüstlüğü doğru ilke (AGENTS.md), ama her ekranda kullanıcıya iç denetim dili gibi okunuyor. | Y | İlke korunsun, **dil değişsin**: ölçülmeyen değer yine gösterilmez, ama açıklama "i" ikonunun arkasına veya tek seferlik ipucuna taşınsın. "ÖLÇÜLDÜ/ÖLÇÜLMEDİ" başlıkları yerine "Bugün çalıştıkların / Gelişimin". Hiçbir yerde puan uydurulmaz. |
| D4 | `11_skill_interval`, `14_skill_interval-4` | 32 satırlık, hepsi aynı kilit ikonlu, "Önceki dersi tamamla" yazan liste. Ritim yok, hedef yok; ileride Premium kilidi de **aynı ikonla** gelecek. | Y | Duolingo tarzı dikey yol/harita ya da basamak başına daraltılmış kart: "Basamak 2 · 6 ders · Re, Fa, La". Sıra kilidi (gri, soluk) ile **Premium kilidi (taç/ yıldız, renkli)** görsel olarak ayrılsın. Ara durak ve Konser provası "kale/sahne" gibi kilometre taşı olsun. |
| D5 | `18_lesson_sing` | "Söyle" adımı: tek satır + büyük boş alan + "Bu adım puanlanmaz ve ilerlemeye yazılmaz". Kullanıcı neden söylediğini anlamıyor; ödül yok. | O | Pitch doğruluk kapısı açılana kadar: canlı perde çizgisi (puansız, "hedef bant" görseli) ya da "kendini kaydet ve referansla dinle". Kapı açılınca bu adım derse puanlı katılır. |
| D6 | `16_lesson_practice` | A/B/C tuşları ekranın ortasında; üstte 1/3 boşluk. Soru "Hangisi Büyük 2'li?" ama "Dinle: Büyük 2'li" düğmesi cevabın referansı olduğu için kafa karıştırabilir. | O | Tuşları başparmak bölgesine indir; referans düğmesini "Örneği dinle" diye adlandır. |
| D7a | `34_voice_hub` | "Ses aralığını ölç · DENEYSEL": ADR-044'ün birincil kancası olan aralık testi (Ses Akademisi'nde) "deneysel" etiketiyle güven kırıyor. | O | Gizlenmez; doğruluk kapısı geçince etiket kalkar. O zamana kadar "Gösterge" dili (ADR-045) yeterli, "DENEYSEL" rozeti yerine küçük bilgi ikonu. |
| D7b | `36_voice_hub-3` | "Laboratuvar · 5 egzersiz · sonuçları taslaktır" — Dinle-söyle, **Ezgi tekrarı** vb. | O | Mağaza sürümünde "Beta" diye tek yerde toplanır ya da gizlenir (K7). Not: Ezgi tekrarı Premium listesinde (§5.2); lab gizlenirse ezgi, doğruluk kapısı geçene kadar Premium vaadinin parçası olamaz. |
| D8 | Tüm sekmeler | Üstte **Ses eğitimi / Koro** segment + altta 3 sekmeli navigasyon = iki seviyeli navigasyon. Koro kullanmayan bireysel öğrenci için sürekli görünür yük. | O | Koro'yu yalnız koroya katılan/şef olan kullanıcıda göster (davet linki veya Ayarlar'dan). Bu GROWTH G0 ile de uyumlu; karar §9. |
| D9 | `08_ob_ready` | "Planın kuruldu" özeti iyi, ama 3 eşit ağırlıklı çıkış (Ses aralığını bul / İlk çalışmaya başla / Ana sayfaya git) ilk aha anını bölüyor. | O | Tek birincil eylem + küçük metin bağlantısı. Hangi eylemin birincil olacağı GROWTH (aralık kancası) ile ADR-044 kararına bağlı. |
| D10 | `22_practice_setup_pitch` | Test render'ında ♯/♭ işaretleri kutu (▯) görünüyor. Test fontu kaynaklı olabilir. | D (doğrula) | Gerçek cihazda nota adlarını kontrol et; değiştirilmiş seslerde font fallback'i. |
| D11 | `09_home` | "Ses aralığı testi · Ses · isteğe bağlı mikrofon, taslak …" satırı kesik. | D | Alt yazıyı kısalt: "Mikrofonla · 1 dk". |
| D12 | `26_progress` | "Pratik seviyesi 1 · Dinleyici · Çırak için 454 XP" — iyi kurgu, ama 46 XP'den 500'e uzun bir yol; ilk seviye atlaması günler sürüyor. | O | İlk 3 seviyeyi kısa tut (ilk gün içinde 1 seviye atlama), sonra uzat — erken kazanım. |

### 3.3 Paywall anı (henüz tasarlanmadı)

`ProLockScreen` bugün: başlık "Bu ders Premium'da", PREMIUM etiketi, "İlk
basamak ücretsiz…" metni, üyeliğe giden düğme. Kapı açılınca ADR-042'nin
kendi notundaki iki akış bozulur:

1. Ücretsiz basamağı bitiren kullanıcının Bugün kartındaki "sıradaki ders"
   doğrudan kilit sayfasına çıkar — kutlama anı yerine ret.
2. Yerleştirme (placement) ile ücretsiz basamağı atlayan kullanıcı ilk
   gün kilide çarpar ve ücretsiz değeri hiç görmez.

Öneri §5.3'te.

---

## 4. Rakip analizi — eğitim akışı ve ücret politikası

Önceki araştırma 10 ürünün özelliklerini kapsıyor. Bu bölüm yalnız **ücret
ayrımı, paywall zamanı ve zorluk merdiveni** ekler.

### 4.1 Ücretsiz/ücretli ayrım ve fiyat

| Ürün | Ücretsiz ne | Ücretli ne | Deneme / model | Fiyat (kaynak) |
|---|---|---|---|---|
| **Simply Sing** | Ses aralığı/ses tipi kontrolü, şarkı kataloğuna göz atma | Günlük ısınmalar ve şarkı söyleme | 7 gün, **yalnız yıllıkta**, Apple ID başına bir kez | TR mağazada ₺149,99–₺3.499,99 arası 10 IAP; dönem eşlemesi doğrulanmadı ([TR](https://apps.apple.com/tr/app/id1592900217), [yardım](https://sing-help.hellosimply.com/en/articles/11112159-subscribe-to-simply-sing)) |
| **Yousician** | Günlük süre sınırı + seçili ders/şarkı | Tam erişim | 7 gün | Premium+ $29.99/ay veya $139.99/yıl (ABD); bölgesel indirim büyük ([kaynak](https://yousician.com/lp/yousician-us)) |
| **Duolingo Music** | Kursun tamamı (reklamlı, enerji/kalp sınırı) | Super: reklamsız, sınırsız enerji | Deneme var (A/B) | TR Super ₺139,99–₺1.209,99 IAP'ler ([TR](https://apps.apple.com/tr/app/id570060128)) |
| **Complete Ear Trainer** | Her modun **ilk bölümü** | Tüm bölümler | Tek seferlik | **₺199,99** ([TR](https://apps.apple.com/tr/app/id1012455471)) |
| **EarMaster (mobil)** | Başlangıç kursunun **ilk 20+ dersi**, aralık/akor tanıma | Modül paketleri | Tek seferlik paket | ₺199,99–₺799,99 paketler ([TR](https://apps.apple.com/tr/app/id1105030163)) |
| **Perfect Ear** | Temel egzersizler | Paketler + Premium | Tek seferlik | Paket ₺49,99; Premium ₺799,99 ([TR](https://apps.apple.com/tr/app/id1440768353)) |
| **ToneGym** | 3 oyunluk günlük antrenman | 5 oyun, 17 oyunun tamamı, kişisel program | Abonelik | Fiyat girişte ([kaynak](https://tonegym.co/site/pro)) |
| **Singing Carrots** | Aralık testi, perde testi, perde monitörü (hesapsız) | Kurslar, koç | 30 gün iade | $19.99/ay veya $119.99/yıl ([kaynak](https://singingcarrots.com/blog/best-online-singing-courses-prices-2026-updated-guide/)) |
| **Bilsem Müzik** (TR) | Testin ilk 4 sorusu | 5. sorudan sonrası | 3 aylık otomatik yenilenen | Fiyat görünmedi ([kaynak](https://apps.apple.com/us/app/id6447810675)) |
| Modalissimo | Mod başına **günde 6 soru** | Sınırsız | — | ([kaynak](https://apps.apple.com/il/app/id6766067876)) |

Vanido'nun 2022 civarı çalışmayı bıraktığını bir rakibin (Singing Carrots)
blogu söylüyor ([kaynak](https://singingcarrots.com/blog/best-free-singing-apps/), bağımsız doğrulanmadı);
rakip sayılmamalı. SingTrue, Erol Singer's Studio, Solfeg.io, Vocal Image için
güncel veri bulunamadı.

**Örüntüler:**
1. Ses uygulamaları **ölçümü (aralık testi) bedava** verip **çalışmayı**
   satıyor. Vocalart'ta aralık testi bedava kalmalı (GROWTH ile uyumlu).
2. Saf kulak eğitimi uygulamaları **"her modun ilk bölümü bedava"** + ucuz
   tek seferlik kilit açma kullanıyor. ADR-042'nin "her becerinin ilk
   basamağı" kuralı tam bu örüntü.
3. Yalnız yıllıkta deneme (Simply Sing) = ADR-043 ile aynı.
4. Günlük kota (Yousician süre, ToneGym 3/5 oyun, Modalissimo 6 soru)
   alternatif bir ücretsiz model.

**Fiyat konumu:** ₺99/ay, Simply Sing ve Duolingo Super'in en düşük TR
IAP basamaklarının (₺149,99 / ₺139,99) altında; ama IAP'lerin dönem eşlemesi
doğrulanmadığı için **yıllık karşılaştırma yapılamıyor** (Simply Sing yıllığı
₺399–599 aralığındaysa ₺599,99 eşit ya da üstünde kalır). Tek seferlik
kulak eğitimi kilitlerinin (₺200–800) üstünde.
Türkiye'de özel konservatuvar hazırlık dersi fiyatları ilan edilmiyor
(Armut teklif usulü); ders başı fiyat doğrulanmadı — pazarlamada kullanmadan
önce 3–5 teklif toplanmalı.

### 4.2 Benchmark'lar (genel, ABD ağırlıklı)

- **Sert paywall vs freemium:** 35. günde indirme→ödeme medyanı %10,7 vs
  %2,1; yükleme başına 60 gün gelir $3,09 vs $0,38. Ama yıllık abonelerin
  1 yıl tutunması eşit (%27 vs %28)
  ([RevenueCat 2026](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026.md)).
  Uyarı: bazı özetler %10,7/%2,1'i deneme→ödeme diye aktarıyor; metrik
  etiketi belirsiz.
- **Eğitim kategorisi:** indirme→deneme %6,5; denemelerin %78,5'i **0. gün**
  başlıyor; denemelerin %50,3'ü 5–9 gün; medyan yıllık fiyat $44,99
  ([RevenueCat Education](https://www.revenuecat.com/state-of-subscription-apps-2026-education)).
- **Deneme süresi:** 17–32 günlük denemeler %42,5, 4 günden kısa olanlar
  %25,5 deneme→ödeme. 3 günlük denemelerde iptallerin %55,4'ü 0. gün.
- **Onboarding paywall'u + deneme**, uygulama içi paywall'dan daha iyi
  dönüşüyor (%1,35 vs %0,89 görüntüleme→ödeme; [Adapty 2026](https://adapty.io/state-of-in-app-subscriptions/)).

Çıkarım (hipotez): 7 günlük yıllık deneme eğitim normunda. Denemeyi
başlatmanın en güçlü anı 0. gün; bu yüzden onboarding sonunda **atlanabilir**
bir teklif ekranı değerlidir. Sert paywall daha çok gelir getiriyor ama
niş, ağızdan ağıza büyüyecek bir TR ürününde ve 13–17 yaş kitlede ücretsiz
basamak güven ve paylaşım için gerekli.

### 4.3 Rakiplerin zorluk artışı

- Complete Ear Trainer: 150+ alıştırma, 28 bölüm, 4 seviye; **bir bölümdeki
  her alıştırmada 3 yıldız** sonraki bölümü açar — ustalık kapısı.
- EarMaster ve Musical U: aralıklarda **yukarı → aşağı → armonik** sırası
  her seviyede tekrarlanır (sona bırakılmaz).
- Duolingo Music: bir ünitede 1–2 yeni nota, hemen klavye → porte aktarımı;
  okuma ile duyma birlikte ilerler.
- ToneGym: günlük paket (3/5 kısa oyun), seviyeye göre uyarlanan zorluk.
- Ortak şikâyetler: paywall'un erken ve her şeyi kapatması, otomatik yıllık
  ücretlendirme/iptal zorluğu, perde algılamanın yanlış negatifleri
  ([kaynak](https://americansongwriter.com/yousician-singing-review/)).
  "Tekrarlayan içerik / sıkıcılık" için doğrulanmış örneklem bulunamadı.

---

## 5. Premium ayrımı — öneri

### 5.1 Seçenekler

| Seçenek | Ücretsiz | Artı | Eksi |
|---|---|---|---|
| **A — Bugünkü ADR-042** (beceri başına 1. basamak) | 5 yolda Başlarken + 5 ders + Ara durak 1; ritim 7, ezgi 6 seviye; serbest çalışma, günlük rota, aralık testi | 2–3 hafta değer; "her modun ilk bölümü" sektör normu; kullanıcının "ilk 5 ders" fikriyle beceri başına aynı | Hevesli kullanıcı 1. haftada tüm ücretsizi bitirebilir |
| **B — Toplamda ilk 5 ders** | Yalnız ilk 5 ders (hangi beceri olursa) | Erken dönüşüm baskısı | 1–2 günde biter; 7. gün alışkanlığı oluşmadan kilit; genç kitlede ve ağızdan ağıza büyümede güven kaybı; rakiplerden cimri |
| **C — A + günlük kota** | A'nın tamamı + kilitli basamaklardan **günde 1 "tadımlık" ders** | Kilit sonrası da her gün değer; seri kopmaz; Premium'u hep gösterir | Kurgu karmaşık; seri baskısı yaratmamalı |

**Öneri: A'yı koru, kapı açılırken C'nin tadımlık dersini deney olarak ekle.**
Ücretsiz içerik ömrü ilk hafta değil, **ilk ara durak** ile ölçülsün:
öğrenci ilk basamağı geçince "kazandım" hisseder; bu an satış anıdır.

### 5.2 Ne Premium, ne ücretsiz (öneri tablosu)

| Ücretsiz (her zaman) | Premium |
|---|---|
| Aralık testi ve paylaşım kartı (viral kanca) | 2.+ basamaklar (5 yol) ve Konser provaları |
| Her becerinin 1. basamağı | Ritim 8–20, ezgi 7–14 seviyeleri |
| Günlük rota (ücretsiz içerikten), seri, rozetler | Sınav programı: geri sayım planı, konservatuvar denemesi, 2/3/4 ses (kayıtlar hazır olunca) |
| Tekrar kartları (öğrendiği öğelerde) | Ayrıntılı istatistik, haftalık rapor, zayıf öğe programı |
| Serbest çalışma — tamamı (2026-11-15 kararı ve ADR-042) | — (daraltmak ayrı karar: K10) |
| Koro: koristin koro özellikleri (şef paketi öder) | Plus (ayrı): gerçek eğitimci yorumu |

Not: "Tekrar kartları ücretsiz" önemli — öğrenilen bilgiyi unutturmak
ödeme baskısı yaratır ama güveni kırar; Duolingo da tekrarı kilitlemiyor.

### 5.3 Paywall anları (ADR-042 açıklarını kapatır)

1. **Onboarding sonu (0. gün), atlanabilir:** "Planın kuruldu" sonrası tek
   ekran: yıllık 7 gün deneme, "Önce ücretsiz basamağı dene" ikinci eylem.
   Eğitimde denemelerin %78,5'i 0. gün başlıyor. **Kapatma düğmesi gizlenmez.**
2. **Ara durak 1 geçildiğinde (kutlama anı):** kutlama ekranı → "Basamak 2
   seni bekliyor: Re, Fa, La" önizleme (ilk soru dinlenebilir) → teklif.
   Kilit sayfasına "çarpmak" yerine yolun devamı gösterilir.
3. **Bugün rotası:** ücretsiz basamağı biten beceri için rota kilitli derse
   değil **tekrar kartlarına / diğer becerilerin ücretsiz basamağına** yönlenir;
   "Premium" kartı rotanın sonunda ayrı ve sakin bir öneri olarak durur.
4. **Yerleştirme:** placement ile atlanan basamaklar "tamamlandı" sayılmaya
   devam etsin, ama kullanıcıya **ilk açık Premium basamağından 1 tadımlık
   ders** verilsin; ilk gün kilitle karşılaşmasın. (Karar gerekir.)
5. **Görsel:** Premium kilidi sıra kilidinden ayrı ikon ve renkte; satırda
   "Premium · 6 ders" etiketi.

### 5.4 Fiyat

ADR-043 değişmeden kalır. Gözlem: Eğitim kategorisinin medyan yıllık fiyatı
$44,99; ₺599,99 bu kitlede güçlü bir giriş fiyatı. Sınav mevsimselliği için
ADR-043'ün reddettiği "3 aylık sınav dönemi" paketi, Bilsem Müzik'in 3 aylık
modeli ışığında **Mayıs–Ağustos'ta deney** olarak yeniden değerlendirilebilir.

---

## 6. Müfredat — uzun, kademeli, sıkmayan

### 6.1 İlke: yeni kayıt değil, mod çarpanı

Bugün her öğe tek modda (tanıma) ilerliyor. Aynı öğe şu eksenlerde
basamaklanırsa içerik, yeni ses kaydı gerektirmeden 4–5 katına çıkar:

| Eksen | Kolay → zor |
|---|---|
| Görev | Karşılaştır (A/B) → Tanı (çoktan seçmeli) → Söyle → Yaz/dikte |
| Yön | Yukarı → aşağı → karışık → armonik (birlikte) |
| Bölge | Orta → pes/tiz → rastgele kök |
| Bağlam | Tonik/kadans ile → referanssız |
| Yardım | Klavye görseli + tekrar dinle → görsel yok → tek dinleme |
| Zaman | Süresiz → 15 sn → 5 sn |
| Havuz | 2–3 öğe → tüm öğeler → **karışık beceri** (aralık + akor aynı derste) |

Kural (LEARNING_MODEL ile uyumlu): **bir derste tek eksen zorlaşır**;
yeni öğe bloklu, tekrar karışık.

### 6.2 Önerilen yapı: Dönem → Ünite → Ders

Kaynak: LEARNING_MODEL basamakları 0–7 ve SINAV_2_3_4_SES_KATALOGU S1–S6.
Sayılar hedef, taslak; eğitimci onayı yok.

| Dönem | Süre (10 dk/gün) | İçerik | Ücret |
|---|---|---|---|
| 1 — Temeller | 2–3 hafta | Do-Mi-Sol, B2/k2/B3, majör/minör, I-IV-V; ritim 4–10 vuruş; ezgi 3–5 nota; tek ses söyleme | **Ücretsiz** (bugünkü 1. basamak) |
| 2 — Tonal merkez | 4–6 hafta | Tüm diyatonik notalar ve 8'li içi aralıklar **yukarı ve aşağı**; dereceler; 2/4–3/4 ritim; 2 ses S1–S2 | Premium |
| 3 — Renkler | 6–8 hafta | Değiştirilmiş sesler, 6'lı/7'liler, armonik aralık, çevrimler, 7'li akorlar; noktalı/sus; ezgi 6–8 nota; 2 ses S3, 3 ses S1–S2 | Premium |
| 4 — Modlar ve fonksiyon | 6–8 hafta | Modlar, melodik minör, ii-V-I, ton değişimi; 6/8; 3 ses S3–S4; ritim dikte | Premium |
| 5 — Çok ses ve hafıza | 6–8 hafta | 4 ses S1–S4, triton/eksik yapılar, 8'li aşan aralıklar; gecikmeli ezgi | Premium |
| 6 — Sınav dönemi | 6–8 hafta | Konservatuvar denemeleri, S5–S6, süreli karma setler, okul şablonları | Premium (sınav programı) |

**Toplam hedef: ≈ 30–40 hafta, ≈ 300–400 ders durağı** (bugün 128 + 34).
Dönem 2+ çok sesli kısmı, kullanıcının sağlayacağı **hazır 2/3/4 sesli
piyano kayıtlarına** bağlıdır (AGENTS.md); kayıt gelene kadar bu üniteler
kapalı/görünmez kalır. Canlı akor transkripsiyonu veya tekil sample mix
kullanılmaz.

### 6.3 Sıkmadan uzun tutmak (bağımlılık değil, alışkanlık)

- **Ders içi çeşitlilik:** 8 sorunun 2'si önceki ünitelerden (tekrar),
  1'i "bonus" farklı görev türü (ör. tanıma dersinde 1 söyleme).
- **Ünite sonu "konser":** 2–3 dk, karışık, süreli, maskotla sahne görseli;
  geçince ünite rozeti + paylaşılabilir kart.
- **Haftalık hedef + esnek seri:** mevcut GROW-01b haftalık gün hedefi ana
  metrik olsun; seri dondurma (haftada 1 ücretsiz). Genç kitle (13–17) için
  gece bildirimi yok, seri kaybında suçlayıcı dil yok.
- **Görünür uzun yol:** dönem haritasında "Sınava 142 gün · Dönem 3/6"
  — uzun müfredatı tehdit değil, plan gibi gösterir.
- **Zayıf öğe günü:** haftada bir gün rota, tekrar modelinin (`review_memory`)
  seçtiği en zayıf 10 öğeyle kurulur.
- **Kaçınılacaklar:** kalp/enerji ile öğrenmeyi cezalandırmak, kayıp
  korkusu bildirimleri, ölçülmeyen beceriye puan.

---

## 7. Eksikler — kapsamlı liste

"Var" diye işaretli olanlar kodda mevcut; burada **eksik kalan yönü**
yazılmıştır. F-numaraları FEATURE_BACKLOG'dandır.

### 7.1 Eğitim içeriği

| # | Eksik | Neden önemli | Bağ | Öncelik |
|---|---|---|---|---|
| E1 | **Müfredat derinliği** (§2, §6) | Yıllık abonelik ve sınav takvimi 9–12 ay ister | F22 | P0 |
| E2 | **Nota okuma, solfej, deşifre** — porte üzerinde nota hiç yok | Konservatuvar sınavının çekirdeği; Duolingo Music bile duyma + okumayı birlikte öğretiyor | F07, F10 | P0 |
| E3 | **Ritim/ezgi dikte** (duy → yaz) | Sınav ve teori derslerinde standart | F07 | P1 |
| E4 | **Puanlı söyleme** derslerde (`18_lesson_sing` puansız) | Ürünün "ses" vaadi; doğruluk kapısına bağlı | F03, GROWTH doğruluk kapısı | P0 (kapıdan sonra) |
| E5 | **2/3/4 ses ünitesi** (katalog hazır, kayıt yok) | Ana sınav farkı | F08, SINAV kataloğu | P0 (kayıt gelince) |
| E6 | **Fonksiyonel duyma / derece** (tonik kur → derece) | Aralık ezberinden kalıcı kulağa geçiş | F10 | P1 |
| E7 | **Makam/THM-TSM rotası** | TR konservatuvarlarında Türk müziği bölümleri; yabancı rakiplerde yok — güçlü fark. 12-TET dışı perde sözleşmesi ister | PRODUCT_AUDIT §3 | P2 (uzman gerekir) |
| E8 | **Isınma / ses sağlığı içeriği** (nefes var, vokal ısınma yok) | Günlük rotanın "ses" adımını doldurur | F20 | P1 |
| E9 | **Kısa video/eğitmen örnekleri** ("nasıl söylenir") | Güven ve öğretim; Sing Sharp/Yousician'da var | F06 | P2 |

### 7.2 Alışkanlık ve motivasyon

| # | Eksik | Öneri | Bağ |
|---|---|---|---|
| A1 | **Sınav geri sayımı ve kişisel plan** | Onboarding'de sınav tarihi → haftalık hedef ve dönem planı | Yeni |
| A2 | Kutlama anları zayıf (yalnız ders sonu) | Seri 3/7/30, ünite, basamak geçişi için tam ekran kutlama | ENGAGEMENT §4.5 |
| A3 | **Ana ekran widget'ı** | Seri + bugünkü adım; düşük maliyet, görünürlük | ENGAGEMENT |
| A4 | Seri dondurma / hafta sonu esnekliği | Haftalık hedefle birlikte | F27 |
| A5 | Arkadaş / sınıf ligi | İsteğe bağlı, takma adlı, beceri normalize; SOC-01a gateway kapalı | F15 |
| A6 | Haftalık "sesin değişti mi?" yeniden test | Aralık kartının tekrar paylaşımı | GROWTH G2 |
| A7 | Rozet sayısı az (11) | Ünite/dönem rozetleri müfredatla otomatik büyür | — |

### 7.3 Ürün / ticari

| # | Eksik | Not |
|---|---|---|
| T1 | Paywall anı ve deneme ekranı tasarımı | §5.3 |
| T2 | Premium kilidi ile sıra kilidinin ayrı görseli | D4 |
| T3 | Analitik funnel (sağlayıcı yok) | Karar kapıları ölçülemiyor; GROWTH G1 |
| T4 | Öğretmen/veli paneli | Okul/dershane B2B; TEACH-01 sözleşmeleri var, gateway kapalı (F17) |
| T5 | Aile/çoklu öğrenci planı | F28 |
| T6 | Mağaza ASO ve ekran görüntüleri | Mevcut tasarım güçlü; aralık kartı + yol haritası |
| T7 | İngilizce/global vitrin fiyatı | ADR-043 yalnız TR; GROWTH global ister |

### 7.4 Teknik / güven kapıları (değişmedi, hatırlatma)

Gerçek cihaz pitch doğruluğu, eğitimci onaylı içerik, akor kayıtları,
sandbox satın alma, migration/pgTAP — hepsi açık. Bunlar geçmeden kapı
açılmamalı; bu rapor hiçbirini geçmiş saymaz.

---

## 8. Önerilen sıra (90 gün, hipotez)

1. **Hafta 1–2:** Tasarım düzeltmeleri D1–D4, D7 (küçük, yüksek etkili);
   paywall/teklif ekranları tasarımı (§5.3) — kapı kapalı kalarak.
2. **Hafta 2–6:** Müfredat motorunu mod çarpanına aç (§6.1): mevcut öğelerle
   Dönem 1–2'yi ≈120 durağa çıkar; Premium sınırı yine "ilk basamak".
3. **Paralel:** nota okuma (porte) mikro-dersleri — Dönem 1'e 1 ünite (E2).
4. **Kayıtlar gelince:** 2/3/4 ses üniteleri (E5), kullanıcıyla birlikte
   inceleme.
5. **Doğruluk kapısı geçince:** puanlı söyleme (E4), aralık testinden
   "deneysel" etiketinin kalkması (D7).
6. **Satış yetkisi verilince:** `salesEnabled`/`gateEnabled`, 0. gün teklif +
   ara durak teklifi A/B.

---

## 9. Kullanıcı kararı gereken noktalar

| # | Karar | Seçenekler | Önerim |
|---|---|---|---|
| K1 | Ücretsiz sınır | A beceri başına 1. basamak (bugün) · B toplamda ilk 5 ders · C A + günlük tadımlık | A, sonra C deneyi |
| K2 | Pazar/fiyat çatışması | ADR-043 (TR ₺99/₺599,99, yıllıkta 7 gün) · GROWTH (global $4.99/hafta, $39.99/yıl, 3 gün) | TR'de ADR-043; global vitrin ayrı ADR |
| K3 | Onboarding paywall'u | Yok · Atlanabilir teklif (0. gün) · Aralık kartı arkasında (GROWTH) | Atlanabilir teklif, ilk değerden sonra |
| K4 | Koro görünürlüğü | Üst sekme (bugün) · Davet/ayarla açılır | Davet ile açılır |
| K5 | Yerleştirme + kilit | Atlanan ücretsiz basamak tamamlandı sayılsın mı; ilk gün tadımlık ders verilsin mi | Evet + tadımlık |
| K6 | Müfredat genişletme | Mod çarpanı ile 300+ durak · Yalnız yeni öğe ekleme | Mod çarpanı |
| K7 | Laboratuvar/deneysel özellikler mağazada | Görünsün · Gizlensin | Doğruluk kapısına kadar gizli |
| K8 | Sınav dönemi paketi | Yok (ADR-043) · 3 aylık deney | Mayıs–Ağustos deneyi |
| K9 | Makam/THM-TSM rotası | Kapsam dışı · Uzmanla ayrı rota | Uzman bulunursa P2 |
| K10 | Serbest çalışma | Tamamı ücretsiz (bugünkü karar) · Yalnız açılmış öğeler ücretsiz | Bugünkü kararı koru; daraltma ADR-042'yi değiştirir |

**K1 ile K6 etkileşimi:** `ProPlan.lessonStage` ara durakları sayar. Mod
çarpanıyla 1. basamağa ders eklenirse ücretsiz içerik kendiliğinden büyür
(ör. 5 → 15 ders). Kullanıcı karar verir: ücretsiz hacim müfredatla birlikte
mi büyüsün (sayı sabit "1 basamak"), yoksa sınır oransal kalacak şekilde
(ör. Dönem 1 = ilk 2–3 hafta) yeniden mi tanımlansın?
