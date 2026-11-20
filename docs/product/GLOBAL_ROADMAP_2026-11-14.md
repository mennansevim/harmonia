# Vocalart — Küresel yol haritası ve teknik analiz

**Tarih:** 14 Kasım 2026 · **Durum:** öneri, onay bekliyor. Kod, sunucu, ödeme ve tasarım değiştirilmedi.
**Kapsam:** dünya geneli, iOS ve Android. Bu belge aynı günkü Türkiye odaklı taslağın yerini alır ve tek başına okunur. Koro rakiplerinin ayrıntılı fiyat tablosu için `PRODUCT_STRATEGY_2026-11-12.md` §3.2'ye bakılabilir.

**Yöntem ve sınırlar**

- Kod incelemesi: `lib/trainer/`, `lib/choir/`, `lib/domain/audio/`, `lib/domain/coach/`, `supabase/migrations/`, `pubspec.yaml`, iOS ve Android proje ayarları.
- Web araştırması 14 Kasım 2026'da yapıldı; kaynaklar sonda.
- Masa başı araştırmadır. Hiçbir rakip ücretli hesapla denenmedi. İndirme ve kullanıcı sayıları üçüncü taraf tahminidir ve birbiriyle çelişir. Şarkı söyleme uygulamaları için ülke bazında pazar büyüklüğü verisi bulunamadı. Rakiplerin özellik bazında kullanım verisi yayımlanmıyor; "öne çıkan özellik" satırları çıkarımdır.
- Buradaki fiyat, süre, dil sırası ve hedeflerin hepsi sınanacak hipotezdir. Gerçek cihaz, eğitimci, hukuk ve pilot kapıları kodla kapanmaz.

---

## 0. Yönetici özeti

| # | Sonuç |
|---|---|
| 1 | **Uygulama iki moda ayrılır: Ses eğitimi ve Koro.** Her modun kendi ana ekranı ve alt çubuğu olur; üstte tek dokunuşluk geçiş düğmesi bulunur. |
| 2 | **Küresel yayının önündeki en büyük teknik engel dil altyapısıdır.** Arayüz metni 819 yerde `tr('Türkçe', 'English')` çağrısıyla iki dile gömülü. Üçüncü dil eklenemez. |
| 3 | **Kategorinin giriş bileti canlı perde geri bildirimidir.** Motor var, görünür değil. Android'de gecikme cihazdan cihaza çok değişir; kabul gerçek cihazla yapılır. |
| 4 | **Koristler arası ses aralığı sıralaması eklenir.** Mevcut eşleşme puanı (RANGE-04) üzerine kurulur; aralık genişliği, en tiz ve en pes nota ayrı sütunlar ve rozetler olarak gösterilir. Rızaya bağlıdır. |
| 5 | **Sunucu tek bölgede (Mumbai).** Avrupa ve Amerika kullanıcıları için gecikme ve veri yerleşimi (GDPR) kararı gerekir. |
| 6 | **AI koç:** sözleşme hazır; `gpt-4o-mini` OpenAI sayfasında "Deprecated". Model yeniden seçilmeli, yanıt dili kullanıcının diline göre üretilmeli. |
| 7 | **Topluluk:** rozetler, paylaşım kartları, koro içi ve korolar arası ligler, haftanın en iyileri. Açık küresel ligler hesap, yaş kapısı ve hile denetimi ister. |
| 8 | **Festival rehberi küresel olur:** bölge filtresi, başvuru son tarihi, resmî bağlantı, doğrulama tarihi. |
| 9 | **Fiyat üç ülke kademesiyle belirlenir.** Model aynı: koro başına Koro Pro, kişi başına Vocal Pro; korist ödev için ödemez. |
| 10 | **"Küresel ilk 10" garanti edilemez.** Ölçülebilir karşılığı: şarkı söyleme eğitimi uygulamaları arasında onuncu sıraya denk gelen yaklaşık 1 milyon kurulum eşiği (§1.3). |

---

## 1. Küresel pazar

### 1.1 Koro tarafı

| Bölge | Veri | Kaynak notu |
|---|---|---|
| Avrupa | Yaklaşık 37 milyon koro şarkıcısı, kıtada yaklaşık 1 milyon koro ya da topluluk; ülke nüfusunun %2,3–11'i | European Choral Association, "Singing Europe" pilot çalışması |
| ABD | 54 milyon (Chorus America); başka bir okuma 32,5 milyon yetişkin | 54 milyon rakamı tartışmalı; eleştiri, anketin koro üyesi olmayanları da saydığı yönünde |
| Birleşik Krallık | En az 40 bin koro, 2,14 milyon düzenli şarkıcı | Big Choral Census |
| Dünya toplamı | Güvenilir rakam bulunamadı | — |

Çıkarım: koro pazarı Avrupa ve Kuzey Amerika'da yoğun ve örgütlü. Koro başına ödeme alışkanlığı var (Chorilo €100/yıl, Choir Genius $264/yıl). Bir şef ortalama bir koroyu getirdiği için edinim maliyeti kişi başına düşer.

### 1.2 Bireysel ses eğitimi tarafı

| Ürün | Erişim (yaklaşık, üçüncü taraf) | Öne çıkan özellikler | Vocalart'ta |
|---|---|---|---|
| **Yousician** | Google Play 50M+; App Store 65–138 bin puan, 4,6 | Canlı perde ve zamanlama puanı, yapılandırılmış yol, haftalık meydan okuma, yavaşlat/döngü | Yol ve tekrar var; canlı puan ve sıralama yok |
| **Simply Sing** | Google Play 10M+; App Store 425–480 bin puan, 4,7 | Aralık testi → şarkıyı aralığa uyarlama, büyük katalog, kısa oturum | Aralık testi var; katalog yok |
| **Smule** | Tahminler 1,2–52 milyon aylık kullanıcı (güvenilmez); 10M+ şarkı | Düet, grup kaydı, paylaşım, topluluk | Koro içi eşlikli kayıt var; açık topluluk yok |
| **StarMaker** | Tahmini 32 milyon aylık kullanıcı | Sıralamalar, canlı odalar, günlük görev, hediye ekonomisi | Yok |
| **Sing Sharp** | Google Play 1M+; App Store ~14 bin puan, 4,3 | Canlı perde, altı program, nefes, koç videoları, AI mentor | Nefes ve program iskeleti var; video ve AI yok |

Genel mobil pazar bağlamı (Sensor Tower, State of Mobile 2026 özeti): 2025'te en yüksek uygulama geliri ABD'de ($59 milyar). Şarkı söyleme uygulamalarına özel ülke kırılımı bulunamadı.

### 1.3 "Küresel ilk 10" ne demek

- Eğitim odaklı şarkı söyleme uygulamalarında ilk sıralar 50M+ ve 10M+ kurulumda; Sing Sharp 1M+ ile üst grubun alt sınırında. Bu yüzden ilk 10'a girmek için kaba eşik **yaklaşık 1 milyon kurulum**dur. Bu, yukarıdaki rakamlardan yapılan çıkarımdır; yayın öncesi bir mağaza analitiği aracıyla doğrulanmalı.
- Mağaza "Müzik" kategorisinin genel ilk 10'u (Spotify, YouTube Music düzeyi) gerçekçi hedef değildir.
- Vocalart'ın küresel rakiplerde olmayan iki özelliği: koro yönetimi ile bireysel eğitimin tek uygulamada birleşmesi ve yapılandırılmış parti bağımsızlığı merdiveni.

### 1.4 Kategoride standart olanlar

| Özellik | Kimde | Vocalart | Karar |
|---|---|---|---|
| Canlı perde çizgisi | Yousician, Simply Sing, Sing Sharp | Yalnız aralık testinde | **Yap** |
| İlk dakikada kişisel sonuç | Simply, Yousician, Sing Sharp | Var | Koru, paylaşılabilir yap |
| Kısa günlük oturum + seri | Hepsi | Var | Koru |
| Sıralama, haftalık meydan okuma | Yousician, StarMaker, Smule | Yok | **Yap** |
| Paylaşılabilir çıktı | Smule, StarMaker | Yok | **Yap** |
| AI koç | Sing Sharp, Vocal Image, VocalCentric | Sözleşme var | **Yap** |
| Çok dilli arayüz | Büyük rakiplerin çoğu | TR + EN | **Yap** (§4) |
| Lisanslı şarkı kataloğu | Simply, Smule, StarMaker | Yok | **Yapma** (lisans maliyeti) |
| Koro + bireysel eğitim birlikte | VocalCentric, cori, Chorilo kısmen | Var | Ana fark |

---

## 2. Mevcut durum: teknik envanter

| Alan | Durum | Kanıt |
|---|---|---|
| Çatı | Flutter, Dart SDK 3.12; iOS hedefi 15.0; Android SDK sürümleri Flutter varsayılanı | `pubspec.yaml`, `ios/Runner.xcodeproj`, `android/app/build.gradle.kts` |
| Kabuk | Tek kabuk, `IndexedStack`: Bugün · Egzersizler · (Koro) · Gelişim | `lib/trainer/home/home_shell.dart:91` |
| Koro ekranları | Sekme bir liste; koro çalışma alanı tek uzun sayfa; takvim, kütüphane ve dinleme `push` ile açılır | `choir_tab.dart:183`, `choir_screen.dart:25` |
| Durum | `ChangeNotifier` depoları, yerel dosya kalıcılığı; kişisel ilerleme yalnız cihazda | `trainer_store.dart`, `choir_store.dart` |
| Dil | `tr(turkish, english)` ve tek bir `Lang.en` bayrağı; 819 çağrı; `supportedLocales` yalnız `en`, `tr` | `lib/domain/lang.dart`, `trainer_app.dart:250` |
| Ses yakalama | `record` paketi; analiz 16 kHz'e indirgenmiş karelerde YIN; kayıt sonrası analiz ayrı isolate'ta | `live_pitch_tracker.dart:33`, `isolate_recording_pitch_worker.dart` |
| Puanlama | Deterministik; yanlış oktav başarı değil; geçersiz ölçüm puan üretmez | `pitch_exercise_scorer.dart:115` |
| Aralık testi | Dinle-tekrarla merdiveni; sonuç `koroRange` ("alt-üst" MIDI) ve 0–100 eşleşme puanı olarak yalnız cihazda; sıralama yalnız kişinin kendi geçmişine göre | `range_test.dart:400`, `range_score.dart` |
| Sunucu | Supabase, tek bölge (Mumbai). Tablolar: `choirs`, `members`, `invites`, `join_requests`, `submissions`, `feedback`, `choir_items`, `media`, `choir_drive`, `event_rsvps`, `ready_marks`. Yazımlar rol denetimli fonksiyonlardan geçer | `supabase/migrations/` |
| Edge Functions | `account`, `drive-oauth`, `media` | `supabase/functions/` |
| Dosyalar | Koronun kendi Google Drive'ı; token sunucuda | ADR-041 |
| AI | Sözleşme, doğrulayıcı, 6 sn zaman aşımı, yedek metin; canlı çağrı yok | `coach_contract.dart`, `coach_service.dart` |
| Bildirim | Yalnız yerel; push yok | `reminder_planner.dart` |
| Ödeme, kalıcı analitik | Yok | — |
| Kalite | Format ve analyze temiz, 1714 test geçiyor, 6 opt-in atlanıyor; sürüm 1.0.26+26 | `CURRENT_ROADMAP.md` |

---

## 3. Bilgi mimarisi: iki mod

### 3.1 Bugünkü sorunlar

| # | Sorun |
|---|---|
| N1 | Koro, ses eğitimi çubuğundaki dört sekmeden biri; koristin acil işi kişisel rotayla yarışıyor |
| N2 | Koroya girince alt çubuk kayboluyor; ödev, takvim, kütüphane arası her seferinde geri dönüş |
| N3 | Koro çalışma alanı tek uzun liste; şef ve korist işleri karışık |
| N4 | Koroda olmayan kişi koro girişini Ayarlar'da arıyor |
| N5 | Giriş ekranında dört ayrı yol var |
| N6 | "Egzersizler" sekmesi (`KoroHub`) kişisel ve koro çalışmalarını birlikte taşıyor |

### 3.2 Öneri

```
┌──────────────────────────────────────┐   ┌──────────────────────────────────────┐
│ [ Ses eğitimi | Koro ]        (profil)│   │ [ Ses eğitimi | Koro ]        (profil)│
│                                      │   │ Koro adı ▾               ŞEF / KORİST │
│ ┌ SANA ÖZEL · BUGÜN ───────────────┐ │   │ ┌ SIRADAKİ PROVA ──────────────────┐ │
│ │ Nefes → Tekrar → Ders → Yankı    │ │   │ │ Perş 19:30 · Geliyorum / Belki   │ │
│ │ [ Çalışmaya başla ]              │ │   │ └──────────────────────────────────┘ │
│ └──────────────────────────────────┘ │   │ ┌ BU HAFTANIN ÖDEVİ ───────────────┐ │
│ Koro: Perş prova · ödev 2 gün  → Koro│   │ │ Basamak 3/5 · [ Partimi çalış ]  │ │
│ Hızlı egzersizler                    │   │ └──────────────────────────────────┘ │
│                                      │   │ Sıralama · Duyuru · Festivaller      │
├──────────────────────────────────────┤   ├──────────────────────────────────────┤
│ Bugün  Egzersizler  Gelişim  Topluluk│   │ Koro   Ödevler   Takvim   Kütüphane  │
└──────────────────────────────────────┘   └──────────────────────────────────────┘
```

| Mod | Rol | Alt çubuk |
|---|---|---|
| Ses eğitimi | herkes | Bugün · Egzersizler · Gelişim · Topluluk (Faz 5'te) |
| Koro | korist | Koro · Ödevler · Takvim · Kütüphane |
| Koro | şef | Koro · Ödevler · Dinleme (kuyruk rozetli) · Takvim · Üyeler |
| Koro | partisyon şefi | korist çubuğu + Dinleme |

- **Geçiş düğmesi:** iki modun ana ekranında sol üstte. Son mod hatırlanır. 48 saat içinde prova ya da son tarih varsa uygulama Koro modunda açılır.
- **Koro ana ekranı, korist:** sıradaki prova ve yanıt → haftanın ödevi ve basamak → şefin "Bunu çalış" etiketleri → ses aralığı sıralaması → duyuru → festivaller.
- **Koro ana ekranı, şef:** dinlenecek kayıtlar → parti bazında gönderdi / kabul / hazırım → sıradaki prova → "Yeni ödev".
- **Koro girişi:** tek ekran, iki düğme: **Davet kodum var** (kod ya da QR) ve **Koro kur**. Hesap girişi yalnız bu seçimden sonra. Davet bağlantısı doğrudan Koro modunu açar: giriş → katıl → parti → ilk ödev.
- **Ses egzersizleri:** kişisel çalışmalar Ses eğitimi › Egzersizler'de kalır. Parti basamakları, eşlikli kayıt ve "kaç ses" Koro modunda Ödevler altına taşınır.
- **Köprü:** Ses modunda Bugün'de tek satır koro özeti; Koro modunda şefin etiketi ilgili kişisel egzersizi açar ve bitince geri döner.

### 3.3 Teknik tasarım

| İş | Değişiklik | Efor | Risk |
|---|---|---|---|
| Mod durumu | `HomeShell`'e `AppMode { voice, choir }`; mod başına `_Destination` listesi; her mod kendi `IndexedStack`'i ve seçili sekmesi; mod `TrainerStore` belgesine yazılır (eski kayıt alanı yokken `voice`) | S–M | Düşük |
| Koro kabuğu | `ChoirScreen`'in gövdesi dört sekme gövdesine bölünür; `EventsScreen`, `LibraryScreen`, `ReviewScreen` `Scaffold`'dan ayrılıp gövde widget'ı olur; `ChoirPage` sarmalayıcısı sekme içinde başlıksız kullanılır | M | Orta: mevcut widget testlerindeki `Key`'ler korunmalı |
| Koro seçici | Seçili koro kimliği `ChoirStore`'da; çubuk ve rol ona göre kurulur | S | Düşük |
| Giriş ekranı | `ChoirTab` boş durumu iki düğmeye iner; `OnlineChoirSection` giriş adımı seçimin arkasına alınır | S–M | Düşük |
| Davet bağlantısı | iOS Universal Links (associated domains) ve Android App Links (`assetlinks.json`); alan adı ve imza parmak izi gerekir | M | Orta: alan adı yapılandırması dış iş |
| Egzersiz ayrımı | `KoroHub` → kişisel egzersiz kataloğu; koro kategorileri (`parts`) Koro moduna taşınır | S | Düşük |

Yetki kuralları, SQL, ses motoru, puanlama ve rubrikler bu işten etkilenmez.

---

## 4. Küreselleşme: dil ve müzik gösterimi

### 4.1 Sorun

`tr()` iki dizeyi kaynak koda gömüyor. Üçüncü dil eklemek 819 çağrının hepsini değiştirmek demek. Koro tarafındaki `CT` sınıfı da aynı iki dilli yapıda.

### 4.2 Öneri

| Adım | İçerik | Efor |
|---|---|---|
| L1 | Flutter `gen_l10n` + ARB dosyalarına geçiş. Önce `en` ve `tr` birebir taşınır; davranış değişmez | L (mekanik, 819 çağrı + `CT`; betikle taşınabilir, testler yeniden doğrulanır) |
| L2 | Alan katmanındaki metinler (ders verisi `Lang`'i `BuildContext`'siz okuyor) anahtar tabanlı hale gelir; metin arayüz katmanında çözülür | M |
| L3 | Çoğul ve sayı biçimleri ICU mesajlarına taşınır (bugün elle `days == 1 ? ...`) | S–M |
| L4 | Çeviri iş akışı: ARB → çeviri → anadili şarkıcı ya da eğitimci gözden geçirmesi. Müzik terimleri için dil başına sözlük | Dış iş |
| L5 | Mağaza metinleri ve ekran görüntüleri dil başına | Dış iş |

### 4.3 Dil sırası (hipotez)

| Dalga | Diller | Gerekçe |
|---|---|---|
| 1 | İngilizce, Türkçe | Mevcut |
| 2 | Almanca, İspanyolca, Fransızca | Avrupa koro yoğunluğu; İspanyolca ile Latin Amerika |
| 3 | Portekizce (Brezilya), İtalyanca, Japonca | Büyük uygulama pazarları ve koro geleneği |
| 4 | Korece, Endonezce, Lehçe, Felemenkçe | İlk iki dalganın verisine göre |

Sağdan sola diller (Arapça, İbranice) düzen denetimi ister; ilk dalgalarda yok.

### 4.4 Müzik gösterimi yerelleşmesi

| Konu | Farklılık | Yapılacak |
|---|---|---|
| Nota adları | Do-Re-Mi (Türkiye, Fransa, İtalya, İspanya, Latin Amerika) ↔ C-D-E (İngilizce) ↔ Almanca H/B | Nota adı gösterimi ayar olur; varsayılanı dile göre. Mevcut kodda hangi düzenin kullanıldığı ve tek noktadan üretilip üretilmediği doğrulanmalı |
| Solfej | Sabit do ↔ hareketli do | Ayar; müfredat metinleri ikisini de taşır |
| Parti adları | SATB evrensel; divisi ve SSAA/TTBB yaygın | `choir_part` enum'unun kapsamı doğrulanmalı |
| Ritim | Aksak ritim içeriği yerel güç | "Dünya ritimleri" başlığı altında küresel içerik olarak sunulur |
| Tarih, saat, hafta başı | Yerel | `intl` biçimleri; hafta başlangıcı yerel ayardan |

---

## 5. Ses algılama: teknik analiz

### 5.1 Bugünkü hat

```
Mikrofon ──► record (PCM akışı) ──► 16 kHz'e indirgeme ──► YIN kare analizi ──► LivePitchTracker
                                                                             └─► yakalama kalitesi denetimi
Kayıt (WAV) ──► isolate'ta kayıt analizi ──► deterministik puanlayıcı ──► sonuç (kaynak etiketli)
```

- Kaynaklar ayrı tutulur: mock, sentetik, mikrofon, doğrulanmamış.
- **Düzeltme (14 Kasım 2026, kod incelemesi):** canlı, puansız perde göstergesi aralık testinin yanında derslerdeki "Söyle" adımında (`SingLiveMeter`, hedefin üstü/altı ve oktav uyarısı) ve ezgi yankısında da var. Değerlendirme yine kaydın tamamından yapılır. Eksik olan arayüz değil, gerçek cihaz kabulüdür (3.1).
- Açık kapılar: gerçek cihaz/mikrofon kabulü, VAD, benchmark, insan holdout.

### 5.2 Küresel ölçekte riskler

| Risk | Açıklama | Önlem |
|---|---|---|
| Android gecikmesi | Google'ın kendi ölçümünde düşük gecikme modu istenirse gidiş-dönüş 20 ms, istenmezse 205 ms. Uyumluluk belgesi sürekli giriş gecikmesi için 30 ms, gidiş-dönüş için 50 ms **önerir**, zorunlu tutmaz | `record` paketinin Android'de hangi ses kaynağını ve performans modunu kullandığı ölçülmeli. Yetmezse Oboe/AAudio üzerinden yerel giriş (FFI ya da platform kanalı). Yeni bağımlılık kullanıcı kararıdır |
| Cihaz çeşitliliği | Küresel Android pazarında düşük donanımlı cihaz payı yüksek | Cihaz sınıfı başına kabul matrisi; gecikme tahmini (`latency_estimator.dart`) cihaz başına saklanır |
| Otomatik ses işleme | Üreticiye göre gürültü bastırma, AGC, yankı giderme perdeyi bozar | Ham ya da "unprocessed" ses kaynağı istenir; desteklemeyen cihaz "rehber modu"nda kalır |
| Hoparlör sızıntısı | Referans ses mikrofona geri girer | Kulaklık kapısı (koro kaydında var) canlı ölçümde de uygulanır |
| Bluetooth | Yüksek ve değişken gecikme | Bluetooth'ta canlı puan kapalı, görsel rehber açık; uyarı mevcut |
| Ses aralığı çeşitliliği | Çocuk, yaşlı, çok pes ve çok tiz sesler | YIN frekans sınırlarının ve holdout setinin bu grupları kapsadığı doğrulanmalı |

### 5.3 Basamaklar

| Basamak | Açılan | Kapı |
|---|---|---|
| A · Canlı görsel | Dinle-söyle ve ezgi yankısında hedef şeridi + canlı perde çizgisi. Puan yok; "rehber, ölçüm değil" etiketi | En az 8 gerçek cihaz: 3 iPhone (eski, orta, yeni), 5 Android (en az ikisi düşük donanımlı); kulaklıklı ve kulaklıksız |
| B · Ölçülen söyleme | Tek nota ve aralıkta doğruluk; oktav hatası ayrı | Etiketli insan sesi benchmark'ı + VAD + holdout. Mevcut rubrik ve toleranslar değişmez |
| C · Ezgi ve parti | Nota nota döküm; koro kaydında isteğe bağlı tanılayıcı özet | B + sızıntı testi + şef pilotu |

Ölçülmeyen değer `null`/durum olarak kalır. Sentetik ya da sahte testle hiçbir kapı geçmiş sayılmaz.

---

## 6. Ses aralığı testi ve koristler arası sıralama

### 6.1 Bugünkü durum

- Test dinle-tekrarla merdivenidir: uygulama notayı çalar, kullanıcı tekrarlar; oktav hatası, kaçırılan ve ölçülemeyen denemeler "ulaşıldı" sayılmaz.
- Sonuç iki parçadır: ulaşılan aralık (alt ve üst MIDI, yarım ton genişliği) ve **eşleşme puanı** (0–100; doğruluk 0,625 + ilk deneme 0,375). Genişlik puana girmez; kod bunu açıkça yazar: geniş aralık daha iyi ses demek değildir (`range_score.dart`, RANGE-04).
- Her şey cihazdadır. Sıralama yalnız kişinin kendi önceki testlerine göredir (`personalRank`).
- `members` tablosunda aralık alanı yok.

### 6.2 Tasarım

**Nerede görünür**

- Aralık testi sonuç ekranında yeni kart: "Koronda: partinde 3. / 9 · koroda 11. / 34".
- Koro modu › Koro ana ekranında "Ses aralığı sıralaması" satırı; şefte Üyeler sekmesinde tam tablo.

**Tablo**

| Sütun | Kaynak | Sıralanabilir |
|---|---|---|
| Sıra | seçili ölçüte göre | — |
| Korist, parti | `members` | parti filtresi |
| Eşleşme puanı (0–100) | RANGE-04, değişmeden | **varsayılan sıralama** |
| Aralık (ör. La2–Mi5) | alt ve üst MIDI | — |
| Genişlik (yarım ton) | üst − alt | evet |
| En tiz nota | üst MIDI | evet |
| En pes nota | alt MIDI | evet |
| Ölçüm tarihi | test anı | — |

**Rozetler (koro içinde, parti başına):** "En temiz eşleşme", "En geniş aralık", "En tiz soprano", "En pes bas" ve benzerleri (alto ve tenor için kendi yönlerinde). Haftalık değil, en son geçerli teste göre güncellenir.

**Kurallar**

1. **Rıza:** sonuç yalnız korist "koroyla paylaş" derse gönderilir; koro başına ayrı; geri alınca satır silinir. Aralık kişisel veridir.
2. **Kaynak:** yalnız mikrofon kaynaklı, geçerli testler paylaşılabilir. Mock, sentetik ve doğrulanmamış sonuç gönderilmez.
3. **Etiket:** cihaz kabul kapısı (§5.3 A) kapanana kadar tablo başlığında "taslak ölçüm" yazar. Sonuç ses tipi ya da yetenek belgesi değildir.
4. **Varsayılan ölçüt eşleşme puanıdır** (kullanıcı kararı, 14 Kasım 2026; §13, K4). RANGE-04 rubriği değişmez; genişlik puana katılmaz. Genişlik ve uç notalar ayrı sütun ve rozet olarak yine görünür.
5. **Zorlamayı azaltan önlemler:** sıralamaya günde bir test sayılır; merdivenin mevcut üst ve alt sınırları değişmez; sonuç ekranında "rahat ettiğin yerde dur" metni kalır; şef sıralamayı koro için kapatabilir.
6. **Görünürlük:** paylaşan koristler birbirini görür; şef hepsini görür; koro dışına çıkmaz.

**Şefe yararı:** parti yerleşimi ve divisi kararı için koronun gerçek aralık dağılımı tek tabloda.

### 6.3 Teknik tasarım

```sql
-- yeni migration (taslak)
create table range_results (
  choir_id uuid not null references choirs (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  low_midi smallint not null check (low_midi between 24 and 96),
  high_midi smallint not null check (high_midi between low_midi and 96),
  match_score smallint not null check (match_score between 0 and 100),
  model_version text not null,          -- 'match-1'; farklı sürümler karışmaz
  measured_at timestamptz not null,
  primary key (choir_id, user_id)       -- korist başına son paylaşılan sonuç
);
```

| Parça | İçerik |
|---|---|
| Yazım | Doğrudan tablo yazımı yok. `share_range(choir_id, low, high, score, model_version, measured_at)` ve `unshare_range(choir_id)` rol denetimli fonksiyonlar; yalnız çağıranın kendi satırı; günde bir güncelleme |
| Okuma (RLS) | Aynı koronun üyesi olan ve kendi sonucunu paylaşmış koristler + şef. Paylaşmayan korist tabloyu göremez (karşılıklılık) — bu kural kullanıcı kararıyla gevşetilebilir |
| Kural eşliği | `lib/choir/domain/choir_access.dart`, `FakeChoirRemote`, pgTAP ve Dart testleri SQL ile birlikte değişir (mevcut proje kuralı) |
| Hesap silme | `on delete cascade` var; `choir_account_test.sql` kapsamına eklenir |
| Sürüm | `model_version` uyuşmayan satırlar sıralamaya girmez |
| Eski sunucu | `SupabaseChoirRemote.pull` eksik tabloyu boş sayar (etkinliklerdeki mevcut desen) |
| İstemci | `RangeTestScreen._finish` sonrası paylaşım onayı; `ChoirStore`'da `rangeBoard(choirId)`; yeni `RangeBoardScreen` |
| Güven | Değerler cihazda üretilir, sunucu doğrulayamaz. Koro içinde kabul edilebilir; küresel aralık sıralaması için sunucuda yeniden hesaplanabilir kanıt gerekir, o yüzden kapsam dışıdır |

Efor: M (SQL + testler + iki ekran). Migration ve uzak deploy ayrı onay ister.

---

## 7. Eğitim ilerleme modeli

Korunacaklar: beceri bazlı merdivenler, %80 ustalık eşiği, aralıklı tekrar, yerleştirme testi, çoklu hedef, cezasız atlama.

| Eksik | Öneri | Bağımlılık |
|---|---|---|
| Uzun vadeli hedef görünmüyor | **Programlar:** beceri grafiğinden 4–6 haftalık sıralı yollar; Bugün kartı programı ve haftayı yazar | İçerik; ilk ikisi hazır |
| XP beceri gibi okunabiliyor | Seviye "pratik seviyesi" kalır; **kilometre taşları** kanıta dayanır | Eğitimci ifadeyi onaylar |
| Haftalık özet yok | Haftalık rapor: sayılar deterministik, anlatım AI | AI geçidi; yokken şablon |
| Ses tarafı ince | Eğitimci onaylı ısınma setleri (5/10/15 dk), güvenli çalışma metni | Eğitimci; dil başına gözden geçirme |
| İlerleme tek cihazda | Hesaba bağlı yedek ve eşitleme | Gizlilik etiketi; ligler için ön koşul |
| Küresel içerik | Müfredat dilden bağımsız (nota, aralık, akor); açıklama metinleri çevrilir; yerel repertuvar başlıkları ("Dünya ritimleri") eklenir | §4 |

Genel tek bir seviye eklenmez: bir öğrenci ritimde ileri, aralıkta başlangıç olabilir.

---

## 8. AI destekli eğitim (OpenAI)

### 8.1 Model

- `gpt-4o-mini` OpenAI model sayfasında **Deprecated** (14 Kasım 2026); kapanış tarihi ve halef yazmıyor. Listelenen fiyat 1M giriş $0,15, çıkış $0,60.
- Üçüncü taraf listelerde GPT-5 mini $0,25 / $2,00, GPT-5 nano $0,05 / $0,40. **Resmî sayfadan doğrulanmadı.**
- Model adı sunucu yapılandırması olur; karar çok dilli değerlendirme setinin sonucuna göre verilir (ücretli API onayı gerekir).

### 8.2 Mimari

```
Uygulama ──(CoachInput: ölçüm özeti + dil kodu; serbest metin ve ham ses yok)──► Edge Function "coach"
                                                    ├ kimlik, günlük kota, maliyet tavanı
                                                    ├ OpenAI (Structured Outputs)
                                                    ├ sunucu tarafı doğrulayıcı
                                                    └ hata imzası + dil başına önbellek
Uygulama ◄──(özet ≤280 karakter, sonraki egzersiz kimliği; etiket ai/fallback)──
```

| Konu | Küresel gereksinim |
|---|---|
| Dil | `CoachInput`'a `locale` eklenir; yanıt o dilde üretilir |
| Doğrulayıcı | `CoachReplyValidator` yasaklı ifadeleri (yüzde, garanti, sağlık, eğitimci taklidi) metin eşleştirmesiyle yakalıyor. Dil başına kalıp listesi gerekir; yoksa İngilizce ve Türkçe dışındaki dillerde AI çıktısı kapalı kalır, yedek metin gösterilir |
| Yedek metin | Deterministik yedekler ARB'ye taşınır, her dilde bulunur |
| Değerlendirme | Dil başına 10 durumluk set; anadili eğitimci beklenen hata ve öneriyi yazar |
| Bölge | Edge Function kullanıcıya en yakın bölgede çalışır; OpenAI çağrısının veri işleme bölgesi ve saklama koşulları gizlilik metnine yazılır |
| Yaş | 13 (ABD COPPA) ve 16 (AB'de ülkeye göre) sınırları için yaş kapısı; altındakilere AI kapalı |

### 8.3 Kullanım alanları

| Kullanım | Çıktı | Katman |
|---|---|---|
| Egzersiz sonu açıklama | Bir ana hata, bir öneri | Ücretsiz (günde 3), Pro'da geniş |
| Haftalık rapor | Sayılar uygulamadan, anlatım AI | Vocal Pro |
| "Koça sor" | Teori ve çalışma soruları; ilerlemeyi fonksiyon çağrısıyla okur | Vocal Pro |
| Şef için parti özeti taslağı | Gönderim durumlarından özet; şef düzenler ve kendi gönderir | Koro Pro |
| Festival alan çıkarma | Şartnameden tarih, ücret, koşul taslağı; insan onayı zorunlu | İç araç |

AI karar vermez: geçti/kaldı, puan, ses tipi, sıralama, sağlık. Plus yorumunu gerçek eğitimci kendi yazar.

### 8.4 Maliyet (aritmetik)

Çağrı başına 600 giriş + 150 çıkış token varsayımıyla: gpt-4o-mini ≈ $0,00018, GPT-5 mini ≈ $0,00045. Ayda 60 çağrı yapan kullanıcı ≈ $0,011–0,027. Asıl risk kötüye kullanım ve çok dilli kalite; kota ve doğrulayıcı zorunlu.

---

## 9. Topluluk ve rekabet

### 9.1 İlkeler

- Sıralama deterministik ölçümden gelir; AI sıralamaz.
- Katılım isteğe bağlı, takma adla; çıkış ve silme her zaman açık.
- Sahte kullanıcı, utandırma ve ücretli seri kurtarma yok.
- Küresel (koro dışı) sıralamalar yalnız sunucuda yeniden doğrulanabilen ölçülere dayanır.

### 9.2 Özellikler

| Özellik | Tanım | Sunucu | Faz |
|---|---|---|---|
| Rozetler | Kanıta dayalı: "7 gün", "ilk ustalık", "5. basamak" | Yok | 3 |
| Paylaşım kartı | Seri, haftalık özet, aralık sonucu; uygulama tasarımında görsel; ses ve kişisel veri içermez; dil başına | Yok (`share_plus` kurulu) | 3 |
| **Koro içi aralık sıralaması** | §6 | Var | 3 |
| Koro içi ortak hedef | "Bu hafta koro olarak 100 çalışma günü"; parti toplamları | Var | 5a |
| Partiler arası lig | Koro içinde parti ortalamaları; şef açar kapatır | Var | 5a |
| Haftanın en iyileri (koro içi) | "Haftanın sopranosu/altosu/tenoru/bası": en düzenli çalışma + dinleme doğruluğu | Var | 5a |
| Korolar arası lig | Üye başına ortalama çalışma günü; bölge ve dünya tabloları; "Haftanın korosu" | Yeni | 5b |
| Küresel haftalık lig | 30 kişilik gruplar, yükselme/düşme; saat dilimine göre hafta kapanışı | Hesap, hile denetimi, moderasyon | 5b |
| Ülke ve parti tabloları | "Bu hafta en çok çalışan sopranolar — dünya / ülke" | 5b üstüne | 5b |
| Mevsimlik etkinlik | Dünya Koro Günü haftası gibi ortak hedefler | 5b üstüne | sonra |
| Açık düet, kayıt paylaşımı | Koro dışı ses paylaşımı | Depolama, moderasyon, telif | önerilmiyor |

### 9.3 Küresel lig için teknik gereksinimler

| Konu | Tasarım |
|---|---|
| Kişisel ilerleme sunucuda yok | Lig için hesaba bağlı özet olay akışı: `practice_events(user_id, day, kind, valid, score_model)` — ham ses ya da ayrıntı yok |
| Hile | Puan cihazda üretiliyor. Lig puanı sunucuda özet olaylardan yeniden hesaplanır; imkânsız hızlar ve tekrarlar dışlanır; şüpheli hesap sıralamadan düşer |
| Saat dilimi | Haftalık kapanış kullanıcının yerel haftasına göre; grup eşleştirmesi yakın saat dilimleriyle |
| Ölçek | Sıralama okuması için materialized view ya da haftalık toplu hesap; tek bölgeli sunucuda okuma yükü için okuma kopyası (§10) |
| Moderasyon | Takma ad filtresi (dil başına), şikâyet yolu, engelleme |
| Yaş | Yaş kapısı; küçükler için açık sıralama kapalı |

---

## 10. Sunucu ve veri: küresel mimari

| Konu | Bugün | Küresel için |
|---|---|---|
| Bölge | Tek Supabase projesi, Mumbai | Avrupa ve Amerika'dan her istek Hindistan'a gider. Seçenekler: (a) okuma kopyaları ile en yakın kopyaya yönlendirme — yazımlar yine birincile gider, özellik Supabase'de sınırlamalarla sunuluyor; (b) birincil bölgenin AB'ye taşınması; (c) bölge başına ayrı proje (korolar bölgeye bağlı, korolar arası lig zorlaşır). **Öneri: (b) + ileride (a).** Taşıma bir kez yapılır, kullanıcı sayısı azken ucuzdur |
| Veri yerleşimi | KVKK yurt dışı aktarım dayanağı açık | AB kullanıcıları için GDPR; AB bölgesi birincil olursa en büyük pazar için aktarım sorusu sadeleşir. ABD için COPPA (13 yaş). Hukukçu onayı gerekir |
| Edge Functions | `account`, `drive-oauth`, `media` | Varsayılan olarak kullanıcıya en yakın bölgede çalışır; veritabanı çağrısı yine birincile gider |
| Medya | Koronun Google Drive'ı; akış Edge Function üzerinden | Bant genişliği maliyeti ölçülmedi. Google'ın kullanılamadığı ülkeler (ör. Çin) kapsam dışı kalır; alternatif depolama ayrı karar |
| Giriş | E-posta kodu, Apple, Google | Yeterli; e-posta gönderimi (Resend) için dil başına şablon |
| Push | Yok | APNs + FCM; etkinlik ve son tarih hatırlatmaları için gerekli; gizlilik etiketi değişir |
| Analitik | Yerel, gönderimsiz `ResearchLog` | Rızalı, anonim, bölgeye göre onay metni; D7/D30 bunsuz ölçülemez |
| Ödeme | Yok | StoreKit 2 + Google Play Billing; yetki (entitlement) sunucuda koroya ya da kişiye bağlı; mağaza sunucu bildirimleri Edge Function'a |
| Erişilebilirlik | Metin ölçeği 2× sınırlı; VoiceOver turu kayıtlı değil | VoiceOver ve TalkBack elle tur; AB Erişilebilirlik Yasası'nın uygulamaya etkisi hukukçuya sorulmalı |

---

## 11. Küresel festival rehberi

### 11.1 Ürün

Koro modu › "Festivaller": bölge, ülke ve aya göre filtrelenen çoksesli koro festivalleri ve yarışmaları. Kart: ad, şehir ve ülke, tarih, **başvuru son tarihi**, ücret, koşul özeti, resmî bağlantı, **son doğrulama tarihi**. Şef tek dokunuşla koro takvimine ekler; son tarihten 30 / 7 / 1 gün önce hatırlatma.

### 11.2 Teknik tasarım

| Parça | İçerik |
|---|---|
| Tablo | `festivals(id, name, city, country_code, region, starts_on, ends_on, apply_by, early_apply_by, fee_note, kind [festival/yarışma], summary jsonb {dil: metin}, official_url, verified_on, status)`; herkese açık okuma, yazım yalnız yönetici |
| Derleme | Elle. AI yalnız şartnameden alan çıkarma taslağı üretir; insan onayı olmadan yayımlanmaz |
| Kaynak izleme | Düzenleyici takvimleri (Interkultur, European Choral Association etkinlik takvimi, ulusal koro dernekleri) düzenli gözden geçirilir |
| Tazelik | 90 günden eski doğrulama "güncel olmayabilir" etiketi alır; son tarihi geçen kart arşive düşer |
| Telif | Şartname kopyalanmaz; özet + resmî bağlantı |
| Yakınlık | Konum izni yok; şefin seçtiği ülke ve bölge |
| Köprü | "Takvime ekle" mevcut `choir_items` 'event' satırını kullanır |

İncelenen koro uygulamalarında böyle bir rehber görülmedi.

### 11.3 Başlangıç verisi (14 Kasım 2026; yayımlamadan önce her satır resmî sayfadan doğrulanmalı)

| Etkinlik | Yer | Tarih | Başvuru |
|---|---|---|---|
| Gdańsk (Destinations Choeurs listesinden) | Polonya | 12–14 Mart 2027 | 15 Kasım 2026 |
| Budapest International Choral Competition | Macaristan | 21–25 Mart 2027 | 10 Aralık 2026 |
| Verona | İtalya | 15–18 Nisan 2027 | doğrulanmadı |
| International Choir Festival "Tallinn 2027" | Estonya | 22–25 Nisan 2027 | kapandı (1 Kasım 2026) |
| Chamber Choir Competition Marktoberdorf | Almanya | 14–18 Mayıs 2027 | kapandı (31 Ekim 2026) |
| Johannes Brahms Choir Festival | Wernigerode, Almanya | 19–23 Mayıs 2027 | 14 Aralık 2026 |
| Chorbiennale (bölge koroları) | Aachen, Almanya | Mayıs 2027 | Ocak 2027 |
| SOUND WAVES | Burgas, Bulgaristan | 2027 | 9 Aralık 2026 |
| Isola del Sole | Grado, İtalya | 2027 | 10 Mayıs 2027 (erken 22 Şubat) |
| SING FOR GOLD | Riga, Letonya | 2027 | 18 Mayıs 2027 (erken 8 Mart) |
| Canta al mar | Calella, İspanya | 2027 | 24 Mayıs 2027 (erken 15 Mart) |
| World Choir Games | Linz, Avusturya | 21–31 Temmuz 2027 | 20 Ocak 2027 |
| Floransa | İtalya | 27–31 Temmuz 2027 | doğrulanmadı |
| Prag Advent ve Noel yarışması | Çekya | 2–5 Aralık 2027 | 30 Ağustos 2027 |
| Türkiye Korolar Şenliği | Ankara | yayımlanmadı | 28. şenlik başvurusu kapalı; sahne süresi 10–20 dk; korolar yarışmaz |
| İstanbul Uluslararası Koro Festivali (İBB) | İstanbul | doğrulanmadı | bir şef bir koro; kontenjan, jüri |
| SANSEV Çoksesli Koro Festivali | İstanbul | doğrulanmadı | 11. dönem 15 Ocak 2026 idi; video, ücret |
| Akdeniz Üniversitesi Koro Festivali | Antalya | doğrulanmadı | 15–30 Eylül 2026; ücretsiz; en fazla 20 koro |
| İzmir Çoksesli Korolar Festivali (AASSM) | İzmir | doğrulanmadı | 5. dönem 22 Şubat idi |

Bulunamayan ve eklenmesi gereken büyük etkinlikler: Tolosa, Llangollen, Cork, Arezzo, Europa Cantat, World Symposium on Choral Music, Kuzey Amerika ve Asya festivalleri.

---

## 12. Küresel fiyat politikası

### 12.1 Model

- **Koro Pro:** koro başına; şef ya da koro öder; koristler tüm koro özelliklerini ücretsiz kullanır.
- **Vocal Pro:** kişi başına; yapı ve derinlik satar, temel çalışmayı kilitlemez.
- Topluluk, rozet, sıralama ve festival okuma ücretsizdir; değeri katılımla artar.

### 12.2 Paketler

| | Ücretsiz | Vocal Pro | Koro Ücretsiz | Koro Pro |
|---|---|---|---|---|
| Günlük rota, nefes, aralık testi, temel basamaklar, canlı perde görseli | ✅ | ✅ | — | — |
| İleri basamaklar, programlar, özel çalışma, tam geçmiş | — | ✅ | — | — |
| AI koç açıklaması | Günde 3 | Geniş kota | — | — |
| Haftalık AI raporu, "Koça sor" | — | ✅ | — | — |
| Rozet, paylaşım kartı, ligler | ✅ | ✅ | ✅ | ✅ |
| Koroya katılma, ödev, kayıt, geri bildirim | ✅ her zaman | ✅ | ✅ | ✅ |
| Koro boyutu | — | — | 12 üye | 40 / 80 / 150+ |
| Takvim, RSVP, duyuru, aralık sıralaması | — | — | ✅ | ✅ |
| Festival rehberi (okuma) | — | — | ✅ | ✅ |
| Festival son tarih hatırlatması, başvuru kontrol listesi | — | — | — | ✅ |
| Hazırlık panosu, yoklama geçmişi, parti hatırlatması, AI parti özeti | — | — | — | ✅ |

### 12.3 Ülke kademeleri (hipotez)

Fiyat kur çevirisiyle değil, mağaza vitrini başına belirlenir. Kademe ataması satın alma gücüne ve yerel rakip fiyatına göre yapılır.

| Kademe | Örnek ülkeler | Vocal Pro | Koro Pro ≤40 | Koro Pro ≤80 |
|---|---|---|---|---|
| A | ABD, Kanada, Birleşik Krallık, Almanya, Fransa, İskandinavya, Avustralya, Japonya | $9,99/ay · $59,99/yıl | $14,99/ay · $149/yıl | $24,99/ay · $249/yıl |
| B | Güney ve Doğu Avrupa, Güney Kore, Körfez ülkeleri | $6,99/ay · $39,99/yıl | $9,99/ay · $99/yıl | $16,99/ay · $169/yıl |
| C | Türkiye, Brezilya, Meksika, Hindistan, Endonezya, Filipinler | Türkiye: ₺149,99/ay · ₺899,99/yıl; diğerleri yerel eşdeğer | Türkiye: ₺599/ay · ₺5.999/yıl | Türkiye: ₺999/ay · ₺9.999/yıl |

Dayanaklar: Simply Sing ABD'de yaklaşık $59,99–89,99/yıl, Sing Sharp $99,99/yıl, Yousician Premium+ $139,99/yıl (üçüncü taraf); Chorilo €100/yıl koro başına, Choir Genius $264/yıl. Kademe A Vocal Pro fiyatı üç bireysel rakibin altında; Koro Pro Chorilo'nun üstünde, Choir Genius'un altında. 150 üyeden büyük korolar ve federasyonlar için teklif usulü.

### 12.4 Kurallar

1. İlk tamamlanan egzersizden önce paywall yok; aralık testi sonucu ücretsiz.
2. Yıllık plan öne çıkar; haftalık plan yok.
3. Deneme: Koro Pro 30 gün, ödeme yöntemi istemeden; Vocal Pro yalnız yıllıkta 7 gün; bitiş tarihi ve yenileme fiyatı satın almadan önce yazılır.
4. Koro Pro alan koronun şefi Vocal Pro'yu ücretsiz kullanır.
5. Kurucu koro fiyatı: ilk korolara kalıcı indirim; sahte geri sayım yok.
6. Fatura isteyen kurumlar (üniversite, belediye, kilise, federasyon) için web ödemesi; uygulama içinde yönlendirme kuralları vitrine göre değişir.
7. Android ve iOS aynı fiyat.

### 12.5 Doğrulanması gerekenler

- Google Play 2026'da ücret yapısını değiştirdi; kaynaklar abonelikte %10 hizmet ücreti + Google faturalandırması kullanılırsa %5 diyor ve ayrıntıda çelişiyor. Resmî sayfadan doğrulanmalı.
- Apple'ın uygulama dışı satın alma bağlantısı kuralları bölgeye göre farklı (bir kaynağa göre ABD'de mahkeme süreci sürüyor, AB ve Japonya'da ayrı oranlar). Bölge başına doğrulanmalı.
- Bir hesabın alıp tüm koronun yararlandığı aboneliğin App Review'dan geçeceği garanti değil.
- Ülke başına vergi (KDV/GST) mağaza tarafından tahsil edilse de net gelir hesabı ülkeye göre değişir.

---

## 13. Yol haritası

Efor tek geliştirici içindir: S ≤ 2 gün, M ≤ 1 hafta, L > 1 hafta. Dış kapılar takvimi belirler.

### Faz 0 — Kararlar (kod yok)

| # | Karar |
|---|---|
| K1 | İki modlu yapı ve §3.2 alt çubukları onaylanıyor mu? |
| K2 | Geçiş düğmesi koroda olmayan kullanıcıya da görünsün mü? (öneri: evet; önceki kararı değiştirir) |
| K3 | Canlı perde şeridi, ölçüm kapıları kapanmadan "rehber, ölçüm değil" etiketiyle açılsın mı? |
| K4 | ✅ **Karar verildi (14 Kasım 2026):** aralık sıralamasının varsayılan ölçütü eşleşme puanı kalır; RANGE-04 rubriği değişmez |
| K5 | Aralık tablosunu yalnız paylaşanlar mı görsün, tüm koro mu? |
| K6 | Birincil sunucu bölgesi AB'ye taşınsın mı? |
| K7 | AI modeli yeniden seçilsin mi; değerlendirme için ücretli API kullanımı onaylanıyor mu? |
| K8 | İkinci dalga diller (Almanca, İspanyolca, Fransızca) ve çeviri bütçesi |
| K9 | Küresel açık ligler ve yaş sınırı |
| K10 | Festival verisini kim, ne sıklıkla doğrulayacak? |
| K11 | §12.3 fiyat kademeleri şef görüşmelerine bu haliyle mi gitsin? |
| K12 | Android düşük gecikme için yerel ses girişi (yeni bağımlılık) gerekirse onay |

### Faz 1 — İki modlu kabuk ve koro girişi (2–3 hafta)

**Durum (14 Kasım 2026):** 1.1–1.4 ve 1.6 kodda ve testte; 1.5 (davet bağlantısı) alan adı yapılandırması bekliyor. Ayrıntı: `CURRENT_ROADMAP.md`.

| # | İş | Efor | Kabul |
|---|---|---|---|
| 1.1 | Mod durumu, geçiş düğmesi, kalıcılık | S–M | Tek dokunuş; yeniden açılışta mod korunur; TR/EN widget testleri |
| 1.2 | Koro kabuğu: korist ve şef çubukları | M | Ödev, takvim, kütüphane arası geri dönmeden geçiş; şefte kuyruk rozeti |
| 1.3 | Koro ana ekranı (korist, şef) | M | Üye olmayan hiçbir şey görmez |
| 1.4 | Giriş ekranı: iki düğme | S–M | Kodla katılma en fazla üç ekran |
| 1.5 | Davet bağlantısı (Universal Links, App Links) | M | Bağlantı → giriş → katıl → parti → ilk ödev; iki platform |
| 1.6 | Egzersiz ayrımı | S | Hiçbir egzersiz kaybolmaz |

### Faz 2 — Küresel temel (3–5 hafta, Faz 1 ile kısmen paralel)

**Durum (14 Kasım 2026):** 2.1 farklı yolla yapıldı: `gen_l10n` yerine İngilizce kaynak metni anahtar alan katalog (`tr()` çağrıları değişmedi) ve şablon aracı. Katalog yok. 2.3 zaten vardı. 2.2 (değişkenli metinler), 2.4–2.6 açık.

| # | İş | Efor | Kapı |
|---|---|---|---|
| 2.1 | `gen_l10n` + ARB geçişi (EN, TR birebir) | L | Tüm testler aynı sonuçla geçer |
| 2.2 | Alan katmanı metinlerinin anahtara taşınması; ICU çoğullar | M | — |
| 2.3 | Nota adı ve solfej ayarı | S–M | Kodda tek üretim noktası doğrulanır |
| 2.4 | Sunucu bölgesi kararı ve taşıma | M | K6; deploy onayı; hukuk |
| 2.5 | Rızalı analitik (bölgeye göre onay metni) | M | Gizlilik etiketi |
| 2.6 | Push altyapısı (APNs, FCM) | M | Kullanıcı yetkisi |

### Faz 3 — Görünür ses ve koro sıralaması (2–3 hafta + cihaz testi)

| # | İş | Efor | Kapı |
|---|---|---|---|
| 3.1 | Cihaz kabul turu: 8 gerçek cihaz, gecikme ve kararlılık | dış | Gerçek cihaz |
| 3.2 | ~~Dinle-söyle ve ezgi yankısında canlı perde şeridi (puansız)~~ **zaten kodda** (`SingLiveMeter`, ezgi yankısı izi) | — | yalnız 3.1 cihaz kabulü |
| 3.3 | **Koristler arası aralık sıralaması** (§6): migration, `share_range`, RLS, pgTAP + Dart testleri, sonuç kartı, tablo ekranı, rozetler | M | K5; migration ve deploy onayı |
| 3.4 | Rozetler ve paylaşım kartları | S–M | — |
| 3.5 | Android yerel düşük gecikmeli giriş (gerekirse) | L | 3.1 sonucu, K12 |

### Faz 4 — AI koç (1–2 hafta + onaylar)

| # | İş | Kapı |
|---|---|---|
| 4.1 | Model seçimi: çok dilli değerlendirme seti | K7 |
| 4.2 | Edge Function geçidi, kota, sunucu doğrulayıcı, `locale` | Deploy onayı |
| 4.3 | Egzersiz sonu açıklama (EN, TR) | Gizlilik metni, yaş kapısı |
| 4.4 | Haftalık rapor, "Koça sor", şef özeti | Vocal Pro / Koro Pro ile |
| 4.5 | Yeni diller için doğrulayıcı kalıpları ve değerlendirme | Dil başına eğitimci |

### Faz 5 — Topluluk

| # | İş | Kapı |
|---|---|---|
| 5a | Koro içi ortak hedef, partiler arası lig, haftanın en iyileri | Şef pilotu |
| 5b | Hesaba bağlı özet olaylar, küresel haftalık lig, korolar arası lig, ülke ve parti tabloları | K9; rıza metni, yaş kapısı, hile denetimi, moderasyon |

### Faz 6 — Festival rehberi (1 hafta + içerik)

| # | İş | Kapı |
|---|---|---|
| 6.1 | `festivals` tablosu, bölge filtreli ekran | Migration onayı |
| 6.2 | İlk 30–40 kaydın resmî kaynaklardan doğrulanması (Avrupa, Kuzey Amerika, Türkiye, Asya) | K10 |
| 6.3 | Takvime ekle, son tarih hatırlatması | 2.6 |

### Faz 7 — Gelir

| # | İş | Kapı |
|---|---|---|
| 7.1 | Şef görüşmeleri: en az üç ülkeden 6–10 şef, ödeme sorusuyla | Pilot |
| 7.2 | Koro Pro: sunucuda yetki, deneme, StoreKit 2 ve Play Billing | Hukuk, mağaza, canlı ödeme yetkisi |
| 7.3 | Vocal Pro | En az iki eğitimci onaylı program + ısınma seti |
| 7.4 | Ülke kademeleri ve vitrin fiyatları | 7.1 sonucu |

### Faz 8 — Küresel yayın

| # | İş |
|---|---|
| 8.1 | İkinci dalga diller: çeviri, anadili gözden geçirme, mağaza sayfaları |
| 8.2 | Kademeli yayın: önce İngilizce konuşulan bir küçük pazar ve Türkiye, sonra Almanya ve ABD |
| 8.3 | Mağaza analitiği ve ASO; erişilebilirlik turu |
| 8.4 | Ülke başına ikinci ve üçüncü pilot korolar |

### Önerilen sıra ve gerekçe

Faz 1 → Faz 2 (2.1–2.3) → Faz 3 → Faz 6 → Faz 2 (2.4–2.6) → Faz 4 → Faz 5a → Faz 7 → Faz 5b → Faz 8.

- Faz 1 ve 3 dış onaya en az bağlı olan ve kullanıcının hemen gördüğü işlerdir.
- Dil geçişi (2.1) ne kadar geç yapılırsa o kadar pahalılaşır: her yeni ekran 819'a ekleme yapar.
- Sunucu taşıması kullanıcı azken yapılmalıdır.
- AI, ödeme ve açık ligler onay, maliyet ve hukuk ister; sona yakındır.

### Kapanmadan "bitti" denmeyecek dış kapılar

Gerçek cihaz ve mikrofon kabulü · insan sesi benchmark'ı ve holdout · eğitimci onaylı içerik (dil başına) · KVKK/GDPR/COPPA hukuk onayı · gizlilik etiketleri · mağaza incelemesi · canlı ödeme · pilot korolar.

---

## Kaynaklar

**Pazar ve rakipler:** [Singing Carrots — learn to sing apps 2026](https://singingcarrots.com/blog/best-learn-to-sing-apps-2026/) · [Preply — singing learning apps](https://preply.com/en/blog/best-singing-learning-apps/) · [Simply Sing, App Store](https://apps.apple.com/us/app/simply-sing-my-singing-app/id1592900217) · [singwell.eu](https://singwell.eu/singing-apps/) · [vocalhabit — apps compared](https://vocalhabit.com/learn/singing-apps-compared) · [vocalrefresh — Sing Sharp](https://vocalrefresh.com/alternatives/sing-sharp) · [AppGoblin — StarMaker](https://appgoblin.info/apps/com.starmakerinteractive.starmaker) · [AppGoblin — Smule](https://appgoblin.info/apps/509993510) · [Sensor Tower State of Mobile 2026 özeti](https://gamedevreports.substack.com/p/sensor-tower-the-state-of-the-mobile)

**Koro istatistikleri:** [European Choral Association — Singing Europe](https://europeanchoralassociation.org/cooperation-projects/singing-europe/) · [Slippedisc — Chorus America rakamına eleştiri](https://slippedisc.com/2019/07/new-claim-1-in-6-americans-sings-in-a-chorus) · [Big Choral Census özeti](https://www.rayburntours.com/blog/2017/08/01/the-big-choral-census/)

**Oyunlaştırma:** [Deconstructor of Fun — Duolingo](https://www.deconstructoroffun.com/blog/2025/4/14/duolingo-how-the-15b-app-uses-gaming-principles-to-supercharge-dau-growth) · [dev.to — Duolingo gamification](https://dev.to/pocket_linguist/why-duolingos-gamification-works-and-when-it-doesnt-1d4) · [StriveCloud — Yousician](https://strivecloud.io/play/yousician-gamification-playbook)

**Ses ve altyapı:** [Android — Low latency audio (Oboe)](https://developer.android.com/games/sdk/oboe/low-latency-audio) · [Android CDD — Audio latency](https://android.googlesource.com/platform/compatibility/cdd/+/refs/tags/android-9.0.0_r30/5_multimedia/5_6_audio-latency.md) · [Supabase — regional invocations](https://supabase.com/docs/guides/functions/regional-invocation) · [Supabase — read replicas](https://supabase.com/features/read-replicas) · [Supabase — nearest read replica](https://supabase.com/blog/data-api-nearest-read-replica)

**OpenAI:** [GPT-4o mini model sayfası](https://developers.openai.com/api/docs/models/gpt-4o-mini) · [API Evangelist — fiyatlar, 6 Kasım 2026](https://apievangelist.com/2026/11/06/openai-api-pricing-what-every-model-costs-per-million-tokens/) · [computeprices — OpenAI](https://computeprices.com/providers/openai)

**Festivaller:** [World Choir Games Linz 2027](https://www.interkultur.com/events/world-choir-games/linz-2027) · [Wernigerode 2027](https://www.interkultur.com/events/2027/wernigerode) · [Burgas 2027](https://www.interkultur.com/events/2027/burgas) · [Grado 2027](https://www.interkultur.com/events/2027/grado) · [Riga 2027](https://www.interkultur.com/events/2027/riga) · [Calella 2027](https://www.interkultur.com/events/2027/calella) · [Marktoberdorf 2027](https://www.kammerchorwettbewerb.org/en/call-for-entries.html) · [Tallinn 2027](https://kooriyhing.ee/en/the-registration-deadline-for-the-international-choir-festival-tallinn-2027-is-approaching/) · [Destinations Choeurs — yarışmalar](https://destinations-choeurs.fr/en/competitions/) · [Chorbiennale 2027](https://www.chorbiennale-freunde.de/en/post/regional-choirs-at-the-chorbiennale-2027-apply-now) · [Türkiye Korolar Şenliği](https://turkiyekorolarsenligi.org/basvuru.html) · [İBB İstanbul Koro Festivali](https://orkestralar.ibb.istanbul/4-uluslararasi-istanbul-koro-festivali-4th-international-istanbul-choir-festival/) · [SANSEV şartname 2026](https://sansev.org/wp-content/uploads/2025/11/11.-SANSEV-Istanbul-Uluslararasi-Coksesli-Koro-Festivali-2026-Sartname.pdf) · [Akdeniz Üniversitesi Koro Festivali](https://www.akdenizkorofest.org/festivalsartlar) · [İzmir Çoksesli Korolar Festivali](https://www.yereliz.com/amp/haber/izmir-uluslararasi-coksesli-korolar-festivali-ne-basvurular-basladi/1211/)

**Mağaza ücretleri:** [Adapty — Google Play billing changes](https://adapty.io/blog/google-play-billing-changes-subscriptions-fees/) · [FoxData — Google Play external billing](https://foxdata.com/en/blogs/google-play-store-opens-external-billing-fees-drop-to-10-starting-june-30-2026/) · [playio — store fees 2026](https://blog.playio.co/app-store-fees-2026-games)
