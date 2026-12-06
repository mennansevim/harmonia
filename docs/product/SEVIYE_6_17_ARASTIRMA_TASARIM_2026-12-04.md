# Vocalart Seviye 6–17: rakip araştırması ve eğitim tasarımı

**Tarih:** 2026-12-04 · **Durum:** kullanıcı D1–D4 ve K1–K9 önerilerini onayladı (2026-12-04); eğitimci onayı yok, kod yok.
**Kaynak program:** `docs/product/PAKET_PROGRAMI_2026-12-03.md` (6 paket, 17 seviye).
**Görsel:** `design-exports/dikte-ekranlari-2026-12-04/index.html` (dikte ve kayıtlı akor ekranları).

Bu belge üç konuyu araştırır (dikte, akorlu seviyeler, derece duyma) ve
bunlara dayanarak Seviye 6–17 için seviye seviye bir öneri çıkarır. Program
belgesinin iskeleti (P3–P6, 4 alıştırma + 1 kontrol, bir adım bir eksen,
havuz yalnız büyür) korunur. Program belgesinden **ayrıldığım yerler** §5.3'te
tek tek yazıldı ve hepsi kullanıcı kararına bağlıdır (§7).

---

## 0. Bugünkü durum (koddan)

| Konu | Kodda ne var | Dosya |
|---|---|---|
| Paket seviyeleri | Seviye 1–5 var. Seviye 3–5'te **dikte adımı yok**: dikte görev türü olmadığı için çıkarıldı. Seviye 4'teki "ritim diktesi: üç çizimden seç" adımı da yok. | `lib/trainer/domain/learning_package.dart:498-672` |
| Aralık seçimi | `StepSize`: m2, M2, m3, M3, P4, P5. **Yalnız çıkan**; sonuç hedefinde `'direction': 'up'` sabit. P8, 6'lılar, 7'liler, triton yok. | `lib/domain/perception/step_size.dart:19`, `:206` |
| Ortak ölçüt | Tek hata hakkı: `correct >= total - 1` (8'de 7, 6'da 5, 4'te 3). | `lib/domain/learning/measured_exercise.dart:56-64` |
| Movable-do derece | 8 soruluk tur, ton her soruda değişir, karışıklık sayımı ve rehberli tekrar var. Ses: Do–Mi–Sol arpeji, Do, sonra hedef (**kadans değil**, "Do'dan X'e" ezgisel aralık). Cevaplarda **1 (Do) yok**, değiştirilmiş derece yok. | `lib/domain/perception/interval_identification.dart:13`, `:106`; `lib/features/interval/interval_screen.dart:24-33` |
| Kadans + tek nota | I–IV–V–I kadansı, ardından tek nota; 12 derecelik etiket (`3 · Mi`, `♭7 · Te`). Quiz motorunda (Egzersizler), paket sonucu üretmiyor. Akorlar tekil piyano örneklerinin üst üste çalınmasıyla kuruluyor. | `lib/trainer/domain/trainers.dart:132`, `:310` |
| Akor sesi | `SoundFactory.chord` tekil örnekleri üst üste çalar (AGENTS.md: ana yol değil). | `lib/trainer/domain/trainers.dart:196` |
| Ezgi diktesi | Do majör, Do'dan başlar, 3→7 nota merdiveni, bir oktavlık klavyeden dokunarak girilir. Değerlendirme **konuma göre**: ortada bir nota atlanırsa sonraki her nota yanlış görünür. Sonuç/XP yazmaz. | `lib/trainer/koro/dictation.dart:22`, `:59` |
| Ritim diktesi | Üç ritimden çalınanı seç. Havuz küçük alkış listesi (aksak taslaklar + sofyan); 5'lik pencere mantığıyla yalnız birkaç basamak çıkıyor. | `lib/trainer/koro/dictation.dart:75-100`, `lib/trainer/koro/clap_rhythm.dart:184` |
| Kayıtlı akorlar | `assets/audio/piano/chords/{2,3,4}-notes/` boş; `catalog.json` üç yuva `awaiting_recording`. 58 kayıtlık öneri: `docs/product/AKOR_KAYIT_LISTESI_2026-11-15.md`. | |

Sonuç: Seviye 6 açıldığında öğrenci **hiç dikte yapmamış** olacak. Program
belgesindeki dikte merdiveni (S3'te 3 nota, S5'te 4 nota) uygulanmadı; bu
öneri merdiveni Seviye 6'da 3 notadan başlatır (karar D1).

---

## 1. Araştırma: rakipler ne yapıyor

**Kaynak güveni:** [R] resmi ürün sayfası · [M] mağaza listesi (üretici
metni) · [F] forum, tek kullanıcı veya moderatör · [E] eğitim kaynağı
(üniversite ders kitabı, eğitim sitesi) · [—] bulunamadı.

Bulamadıklarım: EarMaster özellik sayfası 404 verdi; ToneDear TLS hatası
verdi; iki açık ders kitabı bölümü 403 verdi (o kaynaklardan aktarılanlar
arama özetidir). EarMaster'ın geçme yüzdesi ve kısmi kredi kuralı,
Benbassat yönteminin derece sırası, Yousician yıldız eşikleri
**bulunamadı**; bu belgede bunlar için sayı uydurulmadı. **Araştırılmadı:**
Simply Piano ve Musition'ın dikte/akor içeriği.

### 1.1 Ezgi ve ritim diktesi

| Uygulama | Ne soruyor / nasıl cevaplanıyor | Güven |
|---|---|---|
| **Auralia** | Ezgi diktesi: "çalınan ezgiyi portede gir"; sol/fa anahtarı, ek çizgi, değiştirici. Ritim diktesi: portede gir; 32'liklere kadar, 2/4…7/8, triole ve senkop. Ayrıca **"Pulse Tapping": çalınan ritmi dokunarak geri ver**. "Pitch Dictation": her nota için **derece seç**. İki sesli ve atonal dikte ayrı konu. 59 konu, "derecelendirilmiş seviyeler". | [R] [Auralia konular](https://risingsoftware.com/auralia/topics) |
| **EarMaster** | Cevap girişi seçilebilir: porte, piyano, gitar, **derece**, solfej veya **çoktan seçmeli düğmeler**. Ezgi yalnız ya da akor eşliğiyle çalınabilir. Varsayılan: doğru cevaptan sonra yeni soruya geçer. Bir kullanıcıya göre "doğru nota sayısı" ayarıyla yarı doğru cevap da geçebiliyor; bir öğretmen, doğru bir ölçünün yanlış sayıldığını bildirmiş (ölçü/nota bazlı işaretleme izlenimi). Şarkı söyleyerek veya **alkışlayarak cevap** da var. | [M] [EarMaster App Store](https://apps.apple.com/app/id1492991594), [R] [earmaster.com](https://www.earmaster.com/), [F] [forum 4097](https://earmaster.com/forum/viewtopic.php?p=4097), [F] [forum 6273](https://www.earmaster.com/forum/viewtopic.php?p=6273) |
| **GoodEar Pro** | Ezgi diktesi 3–11 nota, diyatonik veya kromatik, üç zorluk, isteğe bağlı akor eşliği. | [M] [GoodEar Pro](https://apps.apple.com/us/app/goodear-pro/id564470291) |
| **Complete Ear Trainer** | 4 seviye / 28 bölümde 150+ alıştırma; "her öğeyi ustalaşmadan sonrakine geçirmez", oyun gibi kilitli. Ezgi diktesi içeriyor; nasıl cevaplandığı listede yok. | [M] [Complete Ear Trainer](https://apps.apple.com/app/id1012455471) |
| **Perfect Ear** | Ritim: okuma, **dokunma ve taklit**. Akor: tanıma, **çevrim**, yürüyüş. | [R] [perfectear.app](https://www.perfectear.app/) |
| **Teoria** | "Kalıplarla ritim diktesi", dört ses diktesi, soprano + bas yazımı. Cevap biçimi sayfada yok. | [R] [teoria.com alıştırmalar](https://www.teoria.com/en/exercises/) |
| **Sight Singing Pro** | Başarı testlerinde dikte; **notaya dokunarak tek notayı dinleme**. | [M] [Sight Singing Pro](https://apps.apple.com/us/app/id1631774557) |
| **musictheory.net / Tenuto** | Kulak eğitimi: nota, aralık, dizi, akor. **Dikte yok.** Tenuto: 24 özelleştirilebilir alıştırma; "Challenge Mode" süre veya soru sınırı ekler. | [R] [musictheory.net](https://www.musictheory.net/exercises), [R] [Tenuto özellikler](https://www.musictheory.net/products/tenuto/features) |
| **Melodics** | Ders puanı zamanlama ve seriye bağlı; eski destek sayfasında yıldız eşikleri %50 / %75 / %90, %100 hafıza modunu açar. Yeni sistemde puan derse özgü. | [R] [Melodics puanlama](https://www.melodics.com/support-articles/support-scoring), [R] [ders puanı](https://support.melodics.com/en/articles/15092017-lesson-scoring) |
| **Yousician** | Bölüm başına 1 gümüş → 3 altın yıldız; altın için "her şey doğru ve zamanında". Yüzde eşik bulunamadı. | [R] [Yousician puan](https://support.yousician.com/hc/en-us/articles/208014795-How-song-score-is-calculated) |

**Eğitim kaynaklarından (dikte süreci ve puanlama):**

- Ezgi genelde **3–4 kez** çalınır; uzunluk 2–8 ölçü. Önce perdeler, sonra
  ritim; bir dinlemede bir boyuta odaklan. Ezgiler çoğunlukla tonik üçlüsünden
  bir notada biter. [E] [Krueger, *Dictation* bölüm 1 (OUP)](https://learninglink.oup.com/protected/files/content/file/1654760440201-krueger4e_dictation_partIch1.pdf)
- Ritim diktesi: 1. dinlemede kısaltma ile vuruşları işaretle, 2.'de
  boşlukları doldur, 3.'de kontrol et. Öncesinde kalıpları **yankı ile
  tekrar**. [E] aynı kaynak
- Ders sırası: önce **adım adım** ezgiler, sonra tonik üçlüsü içinde
  sıçramalar, sonra minör. [E] [Auralia üniversite müfredatı](https://risingsoftware.com/auralia/curriculum) ve [UNCG ileri işitme](https://syllabus.uncg.edu/MUS-305-Topics-in-Music-Theory-I-Advanced-Aural-Skills-01-Fall-2026)
- Puanlama: hocaların yaygın yolu **nota başına puan**, kromatik nota çift;
  bir kısmı bütüncül puanlıyor. AP Music Theory **bölüm (yarım ölçü) bazlı**
  kredi veriyor ve iki rehberden yüksek olanı alıyor. Nota bazlı ile bölüm
  bazlı puanlamayı karşılaştıran deneysel çalışma bulamadım.
  [E] Gillespie 2001, *Melodic Dictation Scoring Methods*, JMTP (arama özeti; makale okunmadı), [E] [SMT tartışması](https://discuss.societymusictheory.org/discussion/comment/1565/), [E] [AP 2024 Q2 rehberi](https://apcentral.collegeboard.org/media/pdf/ap24-apc-music-theory-q2.pdf)

**Vocalart için çıkarım:**

1. **Cevap girişi:** mobil rakiplerin ortak paydası porte değil; klavye,
   derece/solfej düğmeleri veya çoktan seçme. Vocalart'ın bugünkü bir oktavlık
   klavyesi yeterli; porte yazımı hedef kitleye (koro, amatör) ağır.
2. **Ritim için iki giriş var:** seçenekten seçme (Teoria kalıpları,
   bizdeki "üç çizimden seç") ve **dokunarak geri verme** (Auralia Pulse
   Tapping, Perfect Ear). Dokunarak geri vermeyi Vocalart zaten "ritim
   tekrarı" olarak yapıyor; dikte yalnız **görsel yazımı** eklemeli: kutulardan
   kurma.
3. **Kısmi kredi:** gösterimde nota nota işaretle, geçmede **tam doğru
   ezgi** say. Konuma göre işaretleme atlanan notada adil değil; hizalamalı
   işaretleme gerekir (§4.3).
4. **Dinleme hakkı:** eğitimde 3–4 dinleme standart. Başta sınırsız,
   merdivenin sonunda 2 dinleme (P6) programla uyumlu.
5. **Uzunluk:** rakipler 3 notadan 11 notaya / 8 ölçüye kadar gidiyor.
   Vocalart'ın 3→7 nota merdiveni ilk yıl için makul; 8+ nota ek pratik.

### 1.2 Akorlar: kalite ve çevrim

| Kaynak | Bulgu | Güven |
|---|---|---|
| EarMaster "Chord Inversions" | Soru aynı akorun konumu değil: duyduğun ses dizilişi majör kök mü, 1. çevrim mi, 2. çevrim mi? Akorlar tanımayı kolaylaştırmasın diye **mümkün olduğunca sık (yakın) dizilir**. | [F] moderatör, [forum 11053](https://www.earmaster.com/forum/viewtopic.php?p=11053), [F] [açık diziliş sorusu](https://www.earmaster.com/forum/viewtopic.php?p=5277) |
| EarMaster wiki | Çevrim bas sesiyle tanımlanır: kök = Do altta, 1. çevrim Mi–Sol–Do, 2. çevrim Sol–Do–Mi. | [R] [EarMaster wiki](https://www.earmaster.com/wiki/music-memos/what-are-chords-in-music.html) |
| Musical U | Öğretim sırası: (1) kök ve 1. çevrimi arpej olarak söyle, (2) karışık dizide kök mü 1. çevrim mi ayır, aralık boyutundan (üçlü+üçlü / üçlü+dörtlü), önce arpej sonra blok, akorlar arasında durarak, (3) kaliteyi ekle (majör 1. çevrim: küçük 3'lü + tam 4'lü), (4) 2. çevrim. | [E] [Musical U](https://www.musical-u.com/learn/inversions-of-major-and-minor-triads/) |
| Univ. of Idaho, Iowa State | Kalite sırası **majör, minör, eksik, artık**; artık üçlü diyatonik müzikte az kullanılır. Ayırt etme ipucu: majör/minörde tam 4'lü, eksikte artık 4'lü var. Çevrim en pes sesle belirlenir; alıştırmalar kalite + çevrimi birlikte etiketletir. | [E] [Idaho: Pekiştirme](https://uidaho.pressbooks.pub/auralskills/?p=98), [E] [Iowa State 5.1](https://iastate.pressbooks.pub/comprehensivemusicianship/chapter/5-1-triads-and-inversions-aural-training-exercises/) (ikisi de arama özeti; Iowa sayfası 403) |
| MyEarTraining | Ayrı alıştırma: bilinen bir akorun çevrimini tanı. | [M] [MyEarTraining](https://apps.apple.com/app/id885622580) |
| Perfect Ear, Complete Ear Trainer | Akor tanıma + çevrim + yürüyüş ayrı bölümler; CET'te 36 akor türü. | [R]/[M] yukarıdaki bağlantılar |
| Tenuto | Yalnız akor kalitesi; kullanıcılar tam akoru (Do majör) tanıma istiyor. | [M] [Tenuto](https://apps.apple.com/us/app/tenuto/id459313476) |
| Auralia | Kalite ve konum 4 sesli yürüyüş içinde soruluyor ("akor, kalite ve konum"). | [R] [Auralia konular](https://risingsoftware.com/auralia/topics) |

**Vocalart için çıkarım:**

1. Sıra: **majör/minör (kök) → eksik/artık → majör çevrimleri → yedili
   akorlar**. Eğitim kaynaklarının ortak sırası bu.
2. Çevrim sorusu **tek kalitede** başlar (yalnız majör), sonra minör girer
   (Musical U, EarMaster).
3. Bir kalite için **tek kayıt yetmez**: öğrenci dosyayı ezberler. Her cevap
   için birden çok kök ve bölge gerekir (§3).
4. Kayıtlar yakın diziliş; geniş diziliş ayrı ve sonra.
5. Kullanıcının kararıyla (AGENTS.md) Vocalart'ın ayırt edici yanı:
   kaydı dinledikten sonra **sesleri alttan üste tek tek söyleme**. Rakiplerde
   bu yok (EarMaster söyleyerek cevabı genel olarak destekliyor). Bu adım
   mikrofon kullanır, cihazda doğrulanmadı; kontrole girmez (program kural 7).

### 1.3 Derece duyma (fonksiyonel kulak eğitimi)

| Kaynak | Bulgu | Güven |
|---|---|---|
| Functional Ear Trainer (Alain Benbassat) | "Tonları majör ve minör bağlamda tanıma" dersi; öğrenme ve pratik modu; özelleştirilebilir alıştırmalar. Kadans → nota → Do'ya çözülme sırası ve derece sırası resmi sayfada **yok** (doğrulanmadı). | [R] [miles.be FET v2](https://www.miles.be/software/functional-ear-trainer-v2), [M] [App Store](https://apps.apple.com/app/id1088761926) |
| Functional Ear Training (başka uygulama) | Her alıştırmadan önce I–IV–V–I kadansı. | [M] [App Store](https://apps.apple.com/app/id6766067876) |
| Movable-do web eğitmenleri | Kısa kadans, hedef notayı dinle, heceyi seç. | [E] [solfege-ear-training](https://solfege-ear-training.vercel.app/movable-do-ear-training) |
| EarMaster | "Fonksiyonel kulak eğitimi: tonları dizi bağlamında ve toniğe göre tanı." Cevap: harf, derece, sabit Do veya **hareketli Do**. | [R] [earmaster.com](https://www.earmaster.com/), [M] App Store |
| Wikipedia "Ear training" | Fonksiyonel perde tanıma, notayı kurulmuş toniğe göre rolüyle tanır; aynı işlevli perdeler aynı etiketi alır (1 veya Do). Tonik yoksa yöntem çalışmaz. | [E] [Wikipedia](https://en.wikipedia.org/wiki/Ear_training) |

**Vocalart için çıkarım:** Programın P3 dili (derece, ton her soruda değişir)
rakiplerle uyumlu. Kadans bağlamı standart. Fark: kadans **akor** çalar ve
bugün tekil örneklerin üst üste çalınmasıyla kuruluyor (AGENTS.md: ana yol
değil). Öneri: kayıt gelene kadar bağlamı **ezgisel** kur (Do–Mi–Sol–Do arpeji
ve kısa dizi; akor yok), kayıtlı kadans gelince ona geç (karar K3).
**Sınır:** ezgisel bağlam Do ile biter; öğrenci hedefi "son Do'dan aralık"
olarak çözebilir. Bunu azaltmak için bağlamdan sonra ~1 sn sessizlik ve
bağlamın son notasının her soruda 1, 3 veya 5 arasında değişmesi önerilir;
yine de tam çözüm kayıtlı kadanstır.

---

## 2. Derece altyapısı: mevcut kod kullanılabilir mi?

**`interval_identification.dart` (INT-01a):**

- Kullanılabilir: tur yapısı, her soruda ton değişimi, karışıklık sayımı
  (`sol→fa`), rehberli tekrar (yanlışlardan puansız tur), `retentionCheck`,
  `toResult` (algı, dokunma kaynağı, skor). Paket ölçütüne bağlanması
  `StepSize` ile aynı yoldan olur (`PerceptionCriterion`).
- Uymayan: (1) ses Do–Mi–Sol + **Do + hedef**; hedefin hemen önünde Do
  çaldığı için soru "Do'dan X'e aralık" olarak da çözülebilir (ezgisel
  bağlamda da risk var, §1.3 sınırı); asıl engeller şunlar: (2) `SolfegeDegree`'de
  **1 (Do) yok**; S6 cevapları 1/3/5; (3) değiştirilmiş derece yok (S13);
  (4) tur uzunluğu sabit 8; (5) yalnız çıkan.
- **Öneri:** yeni bir `ScaleDegree` turu, aynı dosyanın kalıbını kopyalar
  (Level/Item/Round/Outcome), cevap kümesi 12 kromatik derece (`degreeLabel`
  ile aynı etiket), soru sayısı seviyeden gelir, bağlam seçenekli: `melodic`
  (kayıtsız) / `recordedCadence`. Bağlamdan sonra **hedef nota tek başına**
  çalar. Mevcut INT-01a seviyeleri dokunulmadan kalır.

**`step_size.dart`:**

- Kullanılabilir: aralık seçimi, eşit dağıtılmış cevaplar, 6 soru ve 5/6
  ölçütü, örnek çiftleri. S6–S12'nin aralık adımları **bununla** kurulur.
- Gerekenler: enum'a P8, m6, M6, m7, M7, A4 (tam 12); seviyeye `direction`
  (`up`, `down`, `mixed`) ve sonucun `target.direction` alanının buna göre
  yazılması (bugün `'up'` sabit; cohort ayrımı için gerekli); `bases`
  listesine bölge (pes/tiz) seçeneği (S10, S15); 12'li yayılımda üst sınır
  1200 Hz kontrolü geniş aralıklarda gözden geçirilmeli.

**`trainers.dart`:** kadans + nota sesi ve `degreeLabel` zaten var; paket
sonucu üretmez ve akorları tekil örneklerle karıştırır. Etiket fonksiyonu
yeniden kullanılır, ses kurgusu kullanılmaz (K3).

---

## 3. Kayıtlı akorlar: tasarım ve kayıt listesi

### 3.1 Kayıt kullanan görev türleri

| Görev | Ne yapar | Cevap | Kontrole girer mi |
|---|---|---|---|
| **Akor rengi** (`recordedChord`) | Kayıtlı akoru dinle, kalitesini seç | Dokunma | Bu öneride hayır; onaydan sonra karar K2b |
| **Akorun konumu** | Kayıtlı majör/minör üçlüsünde bas hangi ses: kök, 3'lü, 5'li | Dokunma | Aynı (K2b) |
| **Aynı kökte karşılaştır** | Önce iki kaydı yan yana çal (Do ↔ Do7), puansız | — | Hayır (örnek) |
| **Kaç ses?** | 2/3/4 sesli kaydı dinle, ses sayısını seç | Dokunma | Hayır (isteğe bağlı) |
| **Sesleri tek tek söyle** | Kaydı dinle, sesleri alttan üste tek tek söyle | Mikrofon | Hayır (program kural 7; cihazda doğrulanmadı) |

Kural: kayıt yoksa adım **kapalı**, yer tutucu çalmaz, sentetik yedek yok
(AGENTS.md). Bir kayıt dosyası eklenmesi tek başına adımı açmaz; kullanıcı
ile birlikte dinlenip `catalog.json`'da onaylanması gerekir.

### 3.2 Kaç kayıt gerekiyor

Bir cevap için tek dosya olursa öğrenci kaliteyi değil dosyayı tanır.
Kural önerisi: **her cevap için en az 3, tercihen 4 farklı kök**; aynı
turda aynı dosya en fazla iki kez.

| Seviye | Adım | Cevaplar | Kök × konum | Gerekli dosya |
|---|---|---|---|---|
| S8 | Majör mü minör mü (kök) | maj, min | 4 × 1 | 8 |
| S9 | Eksik ve artık | maj, min, dim, aug | 4 × 1 (+ Do eksik aynı kök) | 16 |
| S10 | Majörün üç konumu | kök, 1. çevrim, 2. çevrim | 3 × 3 | 9 (kök konumlar S8'den) |
| S11 | Dominant 7'li | maj, min, dom7 | dom7 için 3 | +3 |
| S13 | Majör 7 ve minör 7 | + maj7, min7 | her biri 3 | +6 |
| S14 | Yarım eksik 7 ve eksik 7 | + ø7, °7 | her biri 3 (Do kökü dahil) | +6 |
| S15 | Minör konumlar dahil karma | konum × kalite | minör 1./2. çevrim × 3 | +6 |

### 3.3 Kayıt listesi (58'e eklenecekler)

Kayıt koşulları, klasörler ve dosya adı kuralı
`AKOR_KAYIT_LISTESI_2026-11-15.md` ile aynı (mono 48 kHz 16 bit WAV, blok,
pedalsız, ~3 sn, kalından inceye ad: `C4-Eb4-Gb4.wav`).

**58'in seviyelere dağılımı:** 3 sesli 1–8 → S8 (maj ×4, min ×4); 9–14 →
S10/S15 çevrimler; 15–18 → S9 (eksik ×2, artık ×2); 19–20 geniş pozisyon →
P6 bölge adımı. 4 sesli 1–5 (katlı) → Kaç ses?; 6–8 → S11 dom7 ×3; 9–10 →
S13 maj7 ×2; 11–12 → S13 min7 ×2; 13–15 → Sol7 çevrimleri, ek pratik; 16–17
→ S14; 18 → S14. 2 sesli 20 kayıt → Kaç ses? ve ek pratik (armonik aralık).

**Eklenecek 15 kayıt (eksik olan aynı kök çiftleri ve 3. kökler):**

| # | Ses | Akor | Notalar (kalından inceye) | Neden |
|---|---|---|---|---|
| 1 | 3 | Do eksik | Do4 – Mi♭4 – Sol♭4 | Do minör ↔ Do eksik aynı kök (program kural 11) |
| 2 | 3 | Mi eksik | Mi4 – Sol4 – Si♭4 | Eksik için 4. kök |
| 3 | 3 | Sol artık | Sol3 – Si3 – Re♯4 | Artık için 3. kök |
| 4 | 3 | Re artık | Re4 – Fa♯4 – La♯4 | Artık için 4. kök |
| 5 | 3 | Sol majör, 1. çevrim | Si3 – Re4 – Sol4 | Majör 1. çevrim 3. kök |
| 6 | 3 | Fa majör, 2. çevrim | Do4 – Fa4 – La4 | Majör 2. çevrim 3. kök |
| 7 | 3 | Re minör, 1. çevrim | Fa4 – La4 – Re5 | Minör 1. çevrim 2. kök |
| 8 | 3 | Mi minör, 1. çevrim | Sol3 – Si3 – Mi4 | Minör 1. çevrim 3. kök |
| 9 | 3 | Re minör, 2. çevrim | La3 – Re4 – Fa4 | Minör 2. çevrim 2. kök |
| 10 | 3 | Mi minör, 2. çevrim | Si3 – Mi4 – Sol4 | Minör 2. çevrim 3. kök |
| 11 | 4 | Sol majör 7 | Sol3 – Si3 – Re4 – Fa♯4 | Maj7 için 3. kök |
| 12 | 4 | Do minör 7 | Do4 – Mi♭4 – Sol4 – Si♭4 | Do min7 ↔ Do7 aynı kök; min7 3. kök |
| 13 | 4 | Do yarım eksik 7 | Do4 – Mi♭4 – Sol♭4 – Si♭4 | Do min7 ↔ Do ø7 aynı kök |
| 14 | 4 | Mi yarım eksik 7 | Mi4 – Sol4 – Si♭4 – Re5 | ø7 için 3. kök |
| 15 | 4 | Do eksik 7 | Do4 – Mi♭4 – Sol♭4 – La4 | Do ø7 ↔ Do °7 aynı kök |

Toplam **73 kayıt** (58 + 15). Eksik 7 (°7) simetriktir; on iki tonda
yalnız üç farklı °7 ses kümesi vardır. Si °7, Do♯ °7 ve Do °7 bu üç kümenin
her birinden birer tanedir; böylece °7 havuzu tam kapsanır.

**Yürüyüş ve kadans kayıtları (K3, K4 kararına bağlı):** kadans bağlamı
kayda dayanacaksa I–IV–V–I, 7 tonda (Do, Re, Mi, Fa, Sol, La, Si♭) = 7
dosya. Yürüyüş adımları (S12, S16) için 2 yürüyüş × 3 ton = 6 dosya;
P5'in tam yürüyüş havuzu (6 yürüyüş) ek pratikte 18 dosya.

---

## 4. Dikte görev türleri: tasarım

Görsel: `design-exports/dikte-ekranlari-2026-12-04/index.html`.

### 4.1 Ezgi diktesi (`melodicDictation`)

- **Soru:** Do majör, Do'dan başlayan ezgi (mevcut üreteç). İlk nota ekranda
  verilir ve kilitlidir. Ses: tek tek piyano notaları (akor yok, kayıt
  gerekmez).
- **Tur:** 4 ezgi. Bir ezgi, **bütün notaları doğruysa** doğru sayılır.
- **Ölçüt önerisi:** ortak kural, 4 ezgide 3 tam doğru. Tahminle geçme
  olasılığı ihmal edilebilir.
- **Giriş:** bir oktavlık klavye (bugünkü), tuşlarda nota adı (Do Re Mi).
  Yazılan notalar üstte kutucuklar halinde; "Son notayı sil" ve kutuya dokununca
  o notayı yeniden çalma.
- **Dinleme:** başta sınırsız; P6'da 2 dinleme (program). Dinleme sayısı
  sonuca yazılır (`referencePlays`, mevcut kalıp).
- **Geri bildirim:** "Kontrol et" sonrası kutular yeşil/kırmızı; yanlış
  kutunun altında doğru nota. Kutuya dokununca doğru ve senin notan ardışık
  çalar (Sight Singing Pro'daki tek nota dinleme).
- **Kısmi kredi:** gösterimde nota sayısı ("5 notadan 4'ü doğru"); geçmede
  yalnız tam ezgi.
- **Merdiven:** S6 3 nota → S7 4 → S8 5 → S10 6 → S14 7 → S17 7 nota, 2 dinleme.

### 4.2 Ritim diktesi (`rhythmDictation`)

İki basamak türü:

1. **Üç çizimden seç** (bugünkü ekran): 6 soru, 3 seçenek, 5/6. Tahminle
   geçme olasılığı ~%1,8.
2. **Kutulardan kur** (yeni): bir ölçülük ızgara (4 vuruş); alttaki
   kutulardan dokunarak yerleştir: dörtlük, iki sekizlik, ikilik, dörtlük
   sus, noktalı dörtlük + sekizlik, senkop (sekizlik–dörtlük–sekizlik).
   Kutu ızgarayı aşarsa yerleşmez. 4 soru, tam doğru ölçü sayılır, 3/4.

Basamaklar: B1 (S7) üç çizimden seç, kolay alkış ritimleri; B2 (S12)
kutulardan kur, dörtlük/sekizlik/ikilik/sus; B3 (S15) kutulardan kur +
senkop ve noktalı. Bugünkü havuz (8 alkış ritmi) B1 için yeter; B2–B3 için
`draftRhythmPatterns` ve ritim merdiveni desenlerinden ölçü kesitleri
gerekir (içerik geliştirmesi).

### 4.3 Hizalamalı işaretleme (geliştirme notu)

Bugünkü `dictationMarks` konuma göre karşılaştırır: hedef Do-Mi-Sol-Fa-Mi,
cevap Do-Sol-Fa-Mi ise (Mi atlandı) son üç nota da yanlış görünür. Öneri:
gösterim için en uzun ortak alt dizi ile hizala ("bir nota eksik, 4'ü
doğru"); geçme kararı yine **tam eşleşme**. Böylece geri bildirim adil olur,
ölçüt gevşemez (K6).

---

## 5. Seviye 6–17 önerisi

### 5.1 Ortak kurallar

- Seviye biçimi: **4 alıştırma + 1 kontrol** (program kural 4). İki gün
  kuralı her adıma ve kontrole uygulanır; geçilen seviyenin kontrolü 7 gün
  sonra pekiştirme olarak döner (2026-12-04 kararları).
- **Soru sayısı ve ölçüt** (hepsi ortak tek hata hakkı kuralı):
  - 3 veya daha fazla seçenek → **6 soru, 5/6** (tahminle geçme ≤ %1,8).
  - **2 seçenek → 8 soru, 7/8.** 6 soruda 5/6 iki seçenekte tahminle %10,9
    geçer; 8'de 7 ile %3,5 (bugünkü yön ölçütü). Bu bir öneri; ortak kural
    değişmiyor, yalnız soru sayısı seçeneğe göre (K1).
  - **Bulgu (değişiklik önerilmiyor):** yayımlanmış Seviye 3 kontrolündeki
    `draft-step-size-12` 2 seçenek, 4 soru, 3/4; tahminle geçme %31 (5/16).
  - Ezgi diktesi: 4 ezgi, 3 tam doğru. Ritim diktesi: §4.2.
  - Ritim tekrarı: mevcut `isClean`.
- **Kontrol yalnız kayıtsız oynayabilen adımlardan** kurulur. Kayıtlı akor
  adımı kayıtlar onaylanana kadar kapalıdır ve seviye onu beklemez (K2a).
  Onaydan sonra kontrole girip girmeyeceği ayrı karar (K2b).
- Dikte kontrole girmez (program kural 9); ritim diktesi B1 de girmez.

Lejant: ✅ bugün oynar · 🔧 yeni görev türü/geliştirme, kayıt gerekmez ·
⛔ kayıt bekler, kapalı.

### 5.2 Seviye seviye

#### P3 · Tonal Merkez

**Seviye 6 — Tonun 1., 3. ve 5. derecesi**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Derece (yeni tür) | Bağlam + tek nota; 1, 3, 5; ton her soruda değişir | 6 soru, 5/6 | 🔧 |
| 2 | Aralık, inerek | 6 aralık (m2…P5) · inen | 6, 5/6 | 🔧 (`direction`) |
| 3 | Ezgi diktesi (yeni tür) | 3 nota, Do'dan | 4 ezgi, 3 tam | 🔧 |
| 4 | Ritim tekrarı | `ladder-rhythm-13` | isClean | ✅ |

Kontrol: derece 1/3/5 + aralık inen.

**Seviye 7 — Dizinin basamakları**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Derece | + 2, 4, 6 (6 cevap) | 6, 5/6 | 🔧 |
| 2 | Ritim diktesi B1 (yeni tür) | Üç çizimden seç | 6, 5/6 | 🔧 |
| 3 | Ezgi diktesi | 4 nota | 4 ezgi, 3 tam | 🔧 |
| 4 | Ritim tekrarı | `ladder-rhythm-14` | isClean | ✅ |

Kontrol: derece 6'lı + ritim 14.

**Seviye 8 — Yeden ses, oktav, ilk akor rengi**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Derece | + 7 (7 cevap) | 6, 5/6 | 🔧 |
| 2 | Aralık | + P8 (7 cevap) · çıkan | 6, 5/6 | 🔧 |
| 3 | Akor rengi (kayıtlı) | maj, min · kök · 8 dosya | 8, 7/8 | ⛔ |
| 4 | Ezgi diktesi | 5 nota | 4 ezgi, 3 tam | 🔧 |

Kontrol: derece 7'li + oktav. İsteğe bağlı: "Kaç ses?" (kayıtlı, ⛔).

#### P4 · Renkler

**Seviye 9 — Altılılar, ilk diziler, eksik ve artık**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Aralık | + M6, m6 (9) | 6, 5/6 | 🔧 |
| 2 | Dizi | majör / doğal minör | 8, 7/8 | 🔧 |
| 3 | Akor rengi (kayıtlı) | + eksik, artık; önce Do minör ↔ Do eksik, Do majör ↔ Do artık | 6, 5/6 | ⛔ |
| 4 | Ritim tekrarı | `ladder-rhythm-15` | isClean | ✅ |

Kontrol: altılılar + dizi.

**Seviye 10 — Armonik minör ve majörün konumları**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Dizi | + armonik minör (3) | 6, 5/6 | 🔧 |
| 2 | Aralık, yön karışık | 9 aralık · her soruda yukarı/aşağı | 6, 5/6 | 🔧 |
| 3 | Akorun konumu (kayıtlı) | majör: kök / 1. çevrim / 2. çevrim; bas hangi ses | 6, 5/6 | ⛔ |
| 4 | Ezgi diktesi | 6 nota | 4 ezgi, 3 tam | 🔧 |

Kontrol: armonik minör + yön karışık.

**Seviye 11 — Yedililer**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Aralık | + m7, M7 (11) | 6, 5/6 | 🔧 |
| 2 | Dizi | + majör ve minör pentatonik (5) | 6, 5/6 | 🔧 |
| 3 | Akor rengi (kayıtlı) | + dominant 7; önce Do ↔ Do7 | 6, 5/6 | ⛔ |
| 4 | Ritim tekrarı | `ladder-rhythm-16` (merdivenin sonu) | isClean | ✅ |

Kontrol: yedili aralıklar + ritim 16.

#### P5 · Yürüyüşler ve Modlar

**Seviye 12 — Triton ve iki mod**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Aralık | + A4, 12 tamam | 6, 5/6 | 🔧 |
| 2 | Dizi | + Dor, Miksolidya (7) | 6, 5/6 | 🔧 |
| 3 | Yürüyüş (kayıtlı) | I-IV-V-I / I-V-vi-IV | 8, 7/8 | ⛔ |
| 4 | Ritim diktesi B2 | Kutulardan kur | 4 ölçü, 3 tam | 🔧 |

Kontrol: triton + modlar.

**Seviye 13 — Değiştirilmiş dereceler**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Derece | + ♭7, ♯4, ♭3 (10) | 6, 5/6 | 🔧 |
| 2 | Dizi | + Lidya, Frig (9) | 6, 5/6 | 🔧 |
| 3 | Akor rengi (kayıtlı) | + maj7, min7; önce Do maj7 ↔ Do7, Do min7 ↔ Do7 | 6, 5/6 | ⛔ |
| 4 | Ritim tekrarı, usta | `ladder-rhythm-master-10`, tek dinleme | isClean | ✅ |

Kontrol: değiştirilmiş dereceler + usta ritim 10.

**Seviye 14 — Minör renk, pes ve tiz**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Derece, bölge | 10 derece · pes + tiz | 6, 5/6 | 🔧 |
| 2 | Dizi, bölge | 9 dizi · pes + tiz | 6, 5/6 | 🔧 |
| 3 | Akor rengi (kayıtlı) | + ø7, °7; önce Do min7 ↔ Do ø7 ↔ Do °7 | 6, 5/6 | ⛔ |
| 4 | Ezgi diktesi | 7 nota | 4 ezgi, 3 tam | 🔧 |

Kontrol: derece bölge + dizi bölge.

#### P6 · Karma Prova (yeni öğe yok)

**Seviye 15 — Karışık havuz**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Aralık | 12 · yön karışık · tüm bölge | 6, 5/6 | 🔧 |
| 2 | Akor, karma (kayıtlı) | tüm kaliteler + majör/minör konumları | 6, 5/6 | ⛔ |
| 3 | Ritim tekrarı, usta | `ladder-rhythm-master-11` | isClean | ✅ |
| 4 | Ritim diktesi B3 | Kutulardan kur + senkop, noktalı | 4 ölçü, 3 tam | 🔧 |

Kontrol: 12 aralık + usta ritim 11.

**Seviye 16 — Süreli**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Derece, süreli | 10 derece · soru başı 15 sn (ses bittikten sonra) | 6, 5/6 | 🔧 |
| 2 | Dizi, süreli | 9 dizi · 15 sn | 6, 5/6 | 🔧 |
| 3 | Yürüyüş, süreli (kayıtlı) | 2 yürüyüş · 15 sn | 8, 7/8 | ⛔ |
| 4 | Ritim tekrarı, usta | `ladder-rhythm-master-13` | isClean | ✅ |

Kontrol: derece süreli + dizi süreli.

**Seviye 17 — Karma işitme denemesi**

| Adım | Görev | İçerik | Soru / ölçüt | Durum |
|---|---|---|---|---|
| 1 | Karma tur, süresiz | aralık + derece + dizi (akor, kayıtlar onaylıysa) | 6, 5/6 | 🔧 |
| 2 | Karma tur, süreli | aynı, 15 sn | 6, 5/6 | 🔧 |
| 3 | Ritim tekrarı, usta | `ladder-rhythm-master-16` | isClean | ✅ |
| 4 | Ezgi diktesi | 7 nota, 2 dinleme | 4 ezgi, 3 tam | 🔧 |

Kontrol: karma süreli + usta ritim 16.

### 5.3 Program belgesinden ayrılan yerler

1. **Dikte merdiveni S6'da 3 notadan başlar** (S3–S5'te dikte yok).
   Alternatif: S3–S5'e dikte adımı geri eklemek; yayımlanmış seviyeleri
   değiştirir (D1).
2. **Akor sırası değişti:** program maj/min → dom7 → dim/aug → min7/maj7 →
   ø7/°7 idi. Öneri: maj/min (S8) → **dim/aug (S9)** → **majörün konumları
   (S10, yeni)** → dom7 (S11) → maj7/min7 (S13) → ø7/°7 (S14) → konumlar
   karma (S15). Gerekçe: eğitim kaynaklarının üçlü kalite sırası ve
   çevrimlerin yedililerden önce gelmesi.
3. **Hiçbir kontrolde akor veya yürüyüş yok** (program S8, S10, S12, S13,
   S14, S15, S16 kontrollerinde vardı). Kayıtlar gelmezse merdiven
   durmasın diye.
4. **Yürüyüş havuzu 2'de kaldı;** diğer 4 yürüyüş (I-vi-IV-V, I-iii-IV-V,
   vi-IV-I-V, i-VI-III-VII) kayıtlarla ek pratiğe.
5. **Oktav S7'den S8'e, yön karışık S8'den S10'a** kaydı; S7'ye ritim
   diktesi B1 ve 4 nota dikte girdi.
6. **2 seçenekli adımlar 8 soru** (6 değil).
7. Ritim diktesinin "en üst basamağı" (program S17) yerine B3 S15'te;
   S17'de 7 notalık 2 dinlemeli ezgi diktesi.

### 5.4 Süre tahmini

Koda göre (`learning_package.dart:940-951`) sıradaki adım ve kontrol ilk
temiz denemede açılır; iki gün kuralı yalnız sonraki günlerde tekrarı öne
alır, kontrolü bekletmez. Yani **hızlı bir öğrenci bir seviyeyi tek günde
geçebilir**; süreyi kural değil içeriğin zorluğu belirler. Günde 10–15
dakikayla ortalama öğrenci için tahmin seviye başına **4–8 gün**, S6–S17
için **2–3 ay**; 7 günlük pekiştirmeler ve kayıtlarla eklenecek 9 akor
adımı bunu uzatır. "Seviyeler hızlı bitmesin" hedefi için kontrolün en az
bir adımın ikinci günü tamamlanmasını beklemesi düşünülebilir (karar K9).
Tahmin pilot verisiyle ölçülmeli.

---

## 6. Yeni geliştirme listesi (kod yazılmadı)

1. `ScaleDegree` turu: bağlam (ezgisel / kayıtlı kadans), 12 kromatik
   cevap, seviyeye göre soru sayısı, bölge ve süre parametresi.
2. `StepSize` genişletmesi: 12 aralık, `direction`, bölge.
3. Dizi adımı için ölçülü tur (bugünkü quiz motoru paket sonucu yazmıyor).
4. `melodicDictation` paket görev türü: 4 ezgilik tur, tam ezgi ölçütü,
   dinleme sayısı, hizalamalı gösterim.
5. `rhythmDictation`: B1 (mevcut ekran, ölçülü sonuç) ve "kutulardan kur"
   ekranı; B2–B3 içerik kesitleri.
6. Kayıtlı akor/konum/yürüyüş görev türleri: `catalog.json` şemasının tek
   yuvadan çok dosyaya genişlemesi (dosya başına kalite, kök, konum, hak
   referansı, inceleme durumu).
7. Sayaç ses bittikten sonra başlasın (S16–S17; program §8.6).
8. Karma tur (S17).

---

## 7. Kullanıcı kararı gerekenler

| # | Karar | Öneri |
|---|---|---|
| **D1** | Dikte merdiveni: S6'da 3 notadan mı başlasın, yoksa S3–S5'e dikte adımı mı geri eklensin? | S6'dan başlasın; yayımlanmış seviyeler değişmez. |
| **D2** | Ezgi diktesi ölçütü: 4 ezgide 3'ü tam doğru. Nota bazlı kısmi kredi yalnız gösterimde. | Evet. |
| **D3** | Dikte kontrollere girsin mi? | Hayır, şimdilik pratik (program kural 9). Pilot sonrası yeniden. |
| **D4** | Diktede nota etiketleri: Do Re Mi mi, derece (1 2 3) mi? | P3'te Do Re Mi (ton Do sabit); derece etiketi tonu değişen dikte gelince. |
| **K1** | 2 seçenekli adımlar 8 soru (7/8), diğerleri 6 soru (5/6). | Evet. |
| **K2a** | Kayıtlı akor adımları kayıtlar gelene kadar kapalı ve seviye onları beklemesin mi; onaydan sonra zorunlu alıştırma olsun mu? | Kapalı + beklemesin; onaydan sonra **yeni** kullanıcılar için zorunlu alıştırma, geçmiş seviyeler yeniden kilitlenmesin. |
| **K2b** | Onaylı kayıtlı akor adımları seviye kontrolüne girsin mi? | Önce hayır; kayıtlarla bir pilot turundan sonra yeniden. |
| **K3** | Derece bağlamı: ezgisel (arpej + dizi) mi, bugünkü örnek karışımı kadans mı, kayıtlı kadans mı? | Ezgisel başla, kayıtlı kadans gelince geç. |
| **K4** | Akor sırasındaki değişiklik (§5.3 madde 2) ve çevrimlerin eklenmesi. | Evet, eğitimci incelemesiyle. |
| **K5** | Kayıt listesi 58 + 15 = 73; yürüyüş/kadans kayıtları (7 + 6) ayrıca. | Önce 3 sesli 1–8 ve 15–18 ile ekler 1–4: S8–S9'u açar. |
| **K6** | Hizalamalı dikte gösterimi (geçme kararı değişmeden). | Evet. |
| **K7** | Program belgesinden ayrılan diğer maddeler (§5.3: 3–7). | Toplu onay ya da madde madde. |
| **K9** | Seviye kontrolü, adımların ikinci gün tekrarı bitmeden açılsın mı? Bugün açılıyor. | Kontrol en az iki adımın "bitti" olmasını beklesin; tek günde seviye geçilmesin. |
| **K8** | Kayıtlı akorlarda ana görev hangisi? AGENTS.md yönü "kayıt çalar, öğrenci sesleri tek tek söyler". Bu öneri dokunarak tanımayı ana görev, söylemeyi isteğe bağlı şerit yapıyor. Mikrofon görevleri kontrole girmediği için söyleme ana görev olursa akor hiçbir zaman ilerlemeye sayılmaz. | Dokunarak tanıma ana görev; söyleme her akor adımının sonunda önerilen şerit. **Kullanıcı kararı şart.** |

**Kullanıcı kararı (2026-12-04):** D1–D4, K1, K2a, K2b, K3–K9'un hepsi
tablodaki öneri yönünde onaylandı. Özetle: dikte S6'da 3 notadan; 2
seçenekte 8 soru 7/8; akor adımları kayıt yokken seviyeyi bekletmez,
onaydan sonra zorunlu alıştırma olur ama kontrole girmez; derece bağlamı
ezgisel başlar, kayıtlı kadans gelince geçilir; kayıtlı akorda ana görev
dokunarak tanıma, söyleme isteğe bağlı şerit; kontrol en az iki adım
"bitti" olunca açılır; ezgi diktesi 4 ezgide 3 tam doğru, kontrole girmez,
tuşlar Do Re Mi, hizalamalı gösterim; yeni akor sırası (konumlar dahil);
kayıtlara S8–S9 paketiyle (16 dosya) başlanır; §5.3 sapmaları onaylı.
Eğitimci incelemesi hâlâ açık.

**K5 yerel ön kontrol:** `dart tool/benchmark/starter_triad_preflight.dart ÖZEL_KÖK`.
Girdi, özel bir klasörde `reviewed_chords.json` ve K5'teki 16 WAV'dır.
Yalnız teknik uyumu doğrular; hak ve etiket referanslarının varlığı
gerçek iznin veya dinleme onayının yerine geçmez. Yayın varlığı eklemez
ve `catalog.json` yer tutucusunu değiştirmez.

**S8–S9 tur çekirdeği:** Tam K5 manifestiyle S8 4+4, S9 2+2+1+1
soru seçer. Aynı dosya turda bir kez kullanılır. Pratik ölçütleri
sırasıyla 7/8 ve 5/6; eksik tur puanlanmaz. Bu kod ses çalmaz,
ilerleme yazmaz ve seviye kontrolüne bağlı değildir.

**Sonraki kodlama adımını bekleten (artık kararlı):** D1, K1, K2a/K2b, K3, K8, K9.
**Eğitimci incelemesini bekleyebilen:** D2–D4, K4–K7.

Eğitimci incelemesi bu belgenin tamamı için açık. Rakip uygulamaların
geçme eşikleri doğrulanmadığı için hiçbir ölçüt rakip sayısına dayanmıyor;
hepsi Vocalart'ın mevcut ortak kuralından türetildi.

---

## 8. Kullanıcıyı tutma: rakipler ne yapıyor, paket/seviye yapısı zorlaştırır mı

### 8.1 Bulunanlar

| Uygulama | Tutma aracı | Güven |
|---|---|---|
| Complete Ear Trainer | "Oyun gibi": 4 seviye / 28 bölüm sırayla açılır, öğeyi ustalaşmadan geçirmez; kolay mod ayrı. Kullanıcı yorumu: seviyeleri açmadan uygulamayı tam kullanamıyorsun. | [M] [App Store](https://apps.apple.com/app/id1012455471), [E] [alıcı rehberi](https://musiciangoods.com/blogs/music-theory/best-ear-training-apps) |
| EarMaster | Kurslar ve atölyeler (2500+ ders) ile tempo; performansa göre uyarlanan sorular. Günlük antrenman/seri özelliği bulunamadı. | [M] [EarMaster](https://apps.apple.com/app/id1105030163) |
| Simply Piano | Seri (streak) resmi olarak alışkanlık ve motivasyon aracı. Bir inceleme: yenilik geçince öğrenme platoya giriyor. | [R] [Simply Piano yardım](https://piano-help.hellosimply.com/en/articles/15496066-how-do-streaks-work-in-simply-piano), [E] [Stuff.tv](https://www.stuff.tv/?p=989306) |
| Yousician | Yıldızlar, ücretsiz sürümde günlük pratik süresi sınırı, sade akış. Somut tutma verisi bulunamadı. | [E] [Melodics vs Yousician](https://melodics.com/blog/melodics-vs-yousician), [E] [StriveCloud](https://strivecloud.io/play/yousician-gamification-playbook) |
| Melodics | Yıldız eşikleri; %100'de hafıza modu açılır: aynı derse geri dönmek için yeni hedef. | [R] [Melodics puanlama](https://www.melodics.com/support-articles/support-scoring) |
| Seri tasarımı (genel) | Somut günlük hedef (15–30 dk) belirsiz hedeften iyi; büyüyen seri sayısı baskı yaratır; alışkanlık oturunca baskıyı azalt, kaçırılan günde toparlanma yolu ver. | [E] [Mind the Product](https://mindtheproduct.com/designing-streaks-for-long-term-user-growth), [E] [Yu-kai Chou](https://yukaichou.com/gamification-analysis/recovery-first-streak-design/) |

Hiçbir rakipten birinci elden tutma verisi (ör. 30. gün) bulunamadı.

### 8.2 Paket/seviye yapısı Vocalart'ı zorlar mı

Yapının kendisi rakiplerle aynı türden (CET bölümleri, EarMaster kursları).
Risk yapıda değil, **dört yerde**:

1. **Duvar etkisi.** CET'e gelen şikâyet: kilitli bölüm açılmadan
   uygulama kullanılamıyor. Vocalart'ta bu risk bugün küçük: koda göre
   (`learning_package.dart:940-951`) sıradaki adım ilk temiz denemeyle
   **aynı gün açılır**; iki gün kuralı yalnız sonraki günlerde tekrarı
   öne alır. Korunması gereken: bu davranış ve Egzersizler'de her zaman açık
   serbest pratik. Asıl yavaşlık 7 günlük pekiştirme ve kontrol tekrarında.
2. **Tek tür tekrarı.** S6–S17'de aralık/derece/dizi adımları aynı ekran
   biçiminde (seçenekten seç). Dikte, ritim kurma ve kayıtlı akor bu yüzden
   önemli: §5.2'de her seviyede en az bir farklı etkileşim var.
3. **Başarısız kontrol.** "İlgili adımı tekrar et" doğru; ama aynı gün
   yeniden deneme açık olmalı, yoksa gün boş geçer.
4. **Kayıt bekleyen boşluk.** Akor adımları kapalı kalırsa P4–P5 "renk"
   vaadini tutmaz. K2a (seviye beklemesin) bu yüzden önemli; kayıtlar
   önceliklendirilmeli (K5).

**Uzun süre kullanım için alınabilecek üç şey:**

- **Günlük oturum:** her gün "bugünün 10 dakikası" = bir yeni adım + bir
  eski adım tekrarı + varsa pekiştirme kontrolü.
- **Ustalık sonrası yeni hedef** (Melodics hafıza modu gibi): geçilmiş
  adıma "tek dinleme" veya "süreli" rozeti; ilerlemeyi bekletmez, geri
  dönme sebebi verir.
- **Seri baskısını sınırla:** kaçırılan gün için toparlanma; seri sayısını
  ana ekranda büyütme.

Bunlar ölçülmüş tutma kanıtı değil; pilot verisiyle (adım başına bırakma,
aynı gün ikinci oturum oranı) doğrulanmalı.
