# Vocalart yenileme analizi (ASTRA-01, Bölüm 1)

18 Aralık 2026 · dal `feat/astra-yenileme` (worktree `../vocalart-astra`) · Durum: **karar bekliyor**. Üretim kodu (`lib/`) değişmedi.

Bu belge dört soruya cevap verir: uygulama, eğitim modeli ve pazar birlikte nerede duruyor; kullanım ve görünüm nerede aksıyor; kod nasıl ve hangi sırayla toparlanmalı; üç tasarım yönünden hangisi seçilmeli. Sonda en etkili 10 iş ve senin vermen gereken kararlar var.

İşaretler: **[D]** doğrulanmış (kod, test, ekran ya da mağaza verisi) · **[Y]** yorum ya da tahmin · **[E]** eğitimci onayı gerekir · **[C]** gerçek cihaz/mikrofon testi gerekir · **[K]** senin kararın · **[B]** ölçüt/tolerans değişikliği, benchmark ve eğitimci onayı olmadan yapılmaz.

## 0. Özet

**En önemli 5 bulgu**

1. **Uygulama öğretmekten çok sınıyor.** Programda öğretim paneli : puanlanan tur ≈ 1 : 4; yanlış cevapta seçilen cevap çalınmıyor, karşılaştırma yok; programdaki bütün melodik sesler sinüs; "Farkı dinle", kavram açıklamaları ve rehberli tur kodda var ama ana yola bağlı değil (§4.1).
2. **Pazar değişti.** App Store TR'de en az 10 Türkçe sınav hazırlık uygulaması var; bazıları bizim ana vaatlerimizi (hatayı sent/ms açıklama, oktavdan bağımsız puan, 1–4 ses tekrarı, dikte) mağaza metninde söylüyor, biri aynı yıllık fiyatta. Ama hepsi küçük (TR'de ≤18 puan): "kulak eğitimi" ve "konservatuvar hazırlık" aramalarında ilk 3, herkese açık çıkıştan sonra gerçekçi (§2–3).
3. **Egzersizler beş ayrı uygulama gibi.** Beş başlık/oynat/ilerleme düzeni, 12 farklı alt çubuk, iki arayüz kiti; renklerin anlamı bozuk (mercan "Aralık/Ritim", yeşil "Ses"); öğrenciye iç dil sızıyor ("Paket adımıyla başla", "Ölçüt (taslak)", her ritim ekranında "Taslak"); 320 px + 2× yazıda 5 taşma ve ekranın ana eylemi (dinleme diski) en küçük öğeye iniyor (§5).
4. **İlerleme yanlış yerde ve yavaş.** Gelişim programı hiç göstermiyor (haftalarca "VERİ YOK"); Bugün her sürede tek tur veriyor; yalnız Bugün'ü izleyen Seviye 1'i 11. günde geçiyor; içerik süre olarak 9 ayı doldurabiliyor ama sınavın ana istasyonları (2/3/4 ses, puanlı söyleme, deşifre) yok ve Seviye 17'den sonra yeni içerik yok (§4.3–4.4).
5. **Yeniden yapılanmadan önce veri ve ölçüm güvencesi şart.** İlerleme tek JSON belgesinde; `version` hiç okunmuyor, gidiş-dönüş testi 52 anahtarın ≈12'sini sınıyor, yazma hatası yutuluyor; D1/D7/D30 ölçülemiyor (§6 R1, R6).

**Önerdiğim tasarım yönü: B · Şerit.** Her ekranın tek nesnesi bir zaman şeridi; "doğrusu" ile "seninki" her tür turda aynı şeritte üst üste duruyor. Bu, bir numaralı eğitim sorununun (hatadan öğretmeme) görsel cevabı; beş düzeni bire indiriyor ve ritim, dikte, söyleme izi dahil bütün egzersizlere uyuyor; uygulamayı oyun görünümlü rakiplerden ayıran, sesle çalışan bir cihaz hissi veriyor. Temayı değiştirmek istemezsen A (Deste) kazancın çoğunu daha az riskle verir (§7).

**Etkisi en yüksek 10 iş:** §8. **Kararların:** §9.


---

## 1. Çalışma tabanı ve doğrulama

### 1.1 Worktree ve kalite kapısı

- Ana klasörde HEAD `9903e8c` üstünde **13 izlenen dosya** kirliydi (6'sı `lib/`). Brief'teki "58 lib dosyası" bilgisi eskimiş: o işin çoğu `c170ffc` ve `d7459d1` ile commit edilmiş. `lib/test/tool/integration_test/web` altında izlenmeyen yeni dosya yoktu. Fark `../vocalart-astra` worktree'sine taşındı, ilk commit `3fb8dcd baseline`. Ana klasöre dokunulmadı, stash kullanılmadı. [D]
- Başlangıç kalite kapısı (`dart tool/quality_check.dart --fetch`): biçim 801 dosya temiz, analiz temiz, **3088 test geçti, 10 atlandı, 0 hata** (6 dk 20 sn). 9 Aralık'taki 3020'den 68 fazla. [D]

### 1.2 Ekran turu onarıldı (`test/trainer/screenshot_tour_test.dart`, commit `b6449dd`)

| | Eski tur | Yeni tur |
|---|---|---|
| Atlanan adım | 17 (sessizce) | 0; bulunmayan hedef turu düşürür |
| Aynı kareyi tekrar çeken | 11 kare (atlanan adımlar yüzünden aynı ekran) | 0; aynı kare turu düşürür (kaydırılmış sayfa parçaları hariç) |
| Kapsam | Eski beceri yolu ekranları; programın hiçbir alıştırma ekranı yoktu | İlk açılış, ilk ders (doğru ve yanlış cevap, sonuç), nefes, Bugün ve planı, seri, program, seviye kontrolü, programdaki **her alıştırma türü** (ritim, kontur, aralık, derece, ezgi diktesi, ölçü, ritim diktesi, dizi, karma), alkış, ses aralığı girişi, Söyle adımı, Gelişim (ilk gün ve sonrası), Profil, üyelik, katalog, serbest çalışma |
| Matris | Yalnız yazı ölçeği | `TOUR_WIDTH` (320/390), `TOUR_TEXT_SCALE`, `TOUR_DARK`, `TOUR_LANG` |

Matris sonuçları (18.12, test ortamı, sessiz ses, sahte alkış dinleyicisi) [D]:

| Varyant | Kare | Eksik | Taşma |
|---|---:|---:|---:|
| 390 px · 1× · açık · TR (taban, `design-exports/astra-yonler/once/`) | 71 | 0 | 0 |
| 390 · 1× · açık · EN | 71 | 0 | 0 |
| 390 · 1× · koyu · TR / EN | 71 / 71 | 0 | 0 |
| 320 · 1× · açık · TR | 93 | 0 | 0 |
| 390 · 2× · açık · TR | 104 | 0 | 0 |
| 320 · 2× · açık · TR | 135 | 0 | **5** |

320 px + 2× yazıdaki taşmalar: `package_flow.dart:1922` (seviye kartı satırı, 21 px), `first_time_tip.dart:75` (32 px), `skill_radar.dart:241` (3,6 px), `stats_tab.dart:669` (haftalık grafik, 19 px), `skill_screen.dart:514` (52 px). Bu turun hiçbir karesi cihaz, ses veya mikrofon kanıtı değildir.

### 1.3 16 Aralık analizi ve bu çalışma

Aynı görev 16 Aralık'ta ChatGPT ile yapıldı (`~/Downloads/VOCALART_YENILEME_ANALIZI.md`, repoda yok). O analizin A Deste / B Stüdyo (kadran) / C Prova defteri yönlerini reddettin; ardından `docs/product/ORTAK_PLAN_2026-12-16.md` yazıldı ("yeni tasarım yok"). Bu brief tasarımı yeniden açtığı için üç yeni yön çizdim; kadran ve defter/porte fikrini bilerek kullanmadım. ChatGPT'nin doğru tespitlerini koddan yeniden doğruladım ve kaynak gösterdim, doğrulayamadıklarımı almadım.

### 1.4 Belge ile kod çelişkileri (kod esas alındı)

| Belge | Belgede | Kodda [D] |
|---|---|---|
| `docs/DESIGN_LANGUAGE.md` §2–§6 | Mor #6C3BFF, sarı #FFE14D, krem zemin, gövde 13 pt | Gök/beyaz/lacivert, eylem #2458BB, gövde 15 pt (`kit.dart`, `DESIGN.md`). Başta DESIGN-35 notu var ama tablo güncellenmemiş |
| `PAKET_PROGRAMI_2026-12-03.md:13`, §3 | "Kodda Seviye 1–3 var", "10 dk/gün ile 10–13 hafta" | 17 seviye (`learning_package.dart:371-379`); Bugün ritminde 21–40 hafta (§4.4) |
| `LEARNING_MODEL.md` | 12 dk'lık seansta 2 dk mikroders; 1/3/7/14 gün tekrar; "karışık terminoloji kullanılmaz" | Mikroders yok; 7 gün pekiştirme + 14/30/60/120; derece hareketli-do, dikte sabit-do (`trainers.dart:310-340`) |
| `daily_route.dart:68, 117-121` (öğrenciye görünen) | Sınav hedefi: "porte ve dikte hazırlanıyor", "dikte henüz hazır değil" (aynı cümle iki kez) | Ezgi diktesi Seviye 6'dan beri var |
| `placement.dart:40`, `onboarding_flow.dart:1222` | "Kısa test bildiklerini atlatır" | Program açıkken yerleştirme düğmesi çıkmıyor (`onboarding_flow.dart:1348-1349`) |
| `learning_package.dart:1691` | Seviye 15 kontrolü "on bir vuruşluk" | Bölüm ve adım 12 vuruş (`:1657`) |
| `sing_note_station_screen.dart:153` | Seviye 1 "Söyle: tek sesi tut" adımı | Açılan sayfanın üst satırı "Deneme sınavı · Tek ses" (tur karesi 045) |
| `PRODUCT.md` "teaching loop, not a test bank" | mikroders → rehberli algı → … | Programda öğretim paneli : puanlanan tur ≈ 1 : 4 (§4.1) |
| `COMPETITOR_RESEARCH.md`, rakip analizi 22.11 | "Türkçe sınav uygulaması bulunamadı" | Mağazada var (§2) |

---

## 2. Pazar (güncelleme)

Ayrıntı, kaynaklar ve ham ilk-10 listeleri: `COMPETITOR_RESEARCH.md` › "2026-12-18 güncellemesi" (eski içerik silinmedi). Kaynaklar o günün iTunes Lookup/Search API'si, App Store TR/US sayfaları, Google Play TR sayfaları ve App Store yorum RSS'i. Uygulamalar kurulmadı, denenmedi.

### 2.1 En önemli değişiklik: alan artık boş değil

- **[D]** App Store TR'de en az **10 Türkçe sınav hazırlık uygulaması** var: KulakApp, Müzik Dersim, Akoria, Müzik Prova, Müzik 101, Ear Training for Auditions, Train Ear Bilsem Müzik, Duy, Solfexa, Bilsem Müzik; Play'de ayrıca Roj Music "Konservatuvara Hazırlık" (4,91 / 54). Çoğu 2026'da çıktı; App Store TR'de hiçbirinin 18'den fazla puanı yok, Play'de en fazla 81.
- **[D]** Birkaçı Vocalart'ın vaatlerini mağaza metninde zaten söylüyor: hatayı sent/ms olarak açıklama ve "oktavdan bağımsız puanlama" (Müzik Prova), 1–4 sesi tek tek söyleme ve mikrofonla geri bildirim (KulakApp, Akoria, Müzik Dersim, Train Ear), dikte ve öğretmen ödevi (Müzik Dersim), Türkçe koro alıştırması (Koro Yıldızı, Kasım 2026). Bunlar geliştirici beyanı; doğruluğu bilinmiyor.
- **[D]** Müzik Dersim yıllık ₺599,99 (Vocalart'ın ADR-043 hedefiyle aynı) ve aylık ₺79,99 listeliyor. "Orta fiyat bandı boş" iddiası geçersiz.
- **[Y]** Sonuç: "Türkçe tek kulak eğitimi" artık fark değil. Fark, **hatadan öğreten, iki gün kuralı ve aralıklı tekrarla kalıcılığı izleyen, ölçümde dürüst** bir program; aksak ritim ve koro bunun yanında. 2/3/4 ses bölümü kapalıyken sınav adayının beklentisinde en az beş yerel rakibin gerisindeyiz (kayıt kuralı aynen geçerli).

### 2.2 Global rakipler (18.12.2026, [D])

| Uygulama | TR puan / sayı | US puan / sayı | TR fiyat | Türkçe |
|---|---|---|---|---|
| Duolingo (Music ana uygulamada) | 4,72 / 523.141 | 4,72 / 5,7 Mn | Super ₺139,99–1.209,99 | Var (Music doğrulanmadı) |
| EarMaster | 4,78 / 41 | 4,57 / 434 | ₺499,99–1.999,99 paketler | Var |
| Simply Sing | 4,46 / 2.497 | 4,67 / 511.386 | ₺149,99–3.499,99 | Yok |
| Yousician | 4,65 / 2.054 | 4,61 / 139.924 | ₺17,99–1.299,99 | Yok |
| Perfect Ear | 4,70 / 123 | 4,69 / 1.965 | ₺59,99–999,99 | Yok |
| Complete Ear Trainer | 5,0 / 10 | 4,73 / 203 | ₺199,99 tek seferlik | Yok |
| Functional Ear Trainer | 4,86 / 81 | 4,88 / 3.909 | Plus ₺1.299,99 | Yok |
| Singing Carrots (iOS, Haziran 2026) | – / 0 | 3,08 / 13 | mağazada satın alma yok | Yok |
| Sing Sharp | 4,51 / 151 | 4,33 / 13.839 | ₺59,99–2.299,99 | Var |

### 2.3 Rakip kullanıcılarının tekrar tekrar şikâyet ettikleri

Yalnız ≤3★ yorumlar, App Store RSS, mağaza başına en çok 150 yorum; ±1–2 hata payı [D].

| Şikâyet | Nerede | Vocalart için [Y] |
|---|---|---|
| Ücretsiz kısım yok, hemen ödeme duvarı | Simply Sing TR 53/68, US 78/104; Yousician US 31/90 | ADR-042'nin "her becerinin ilk basamağı ücretsiz" kuralı doğru; satış açıldığında ilk değerden önce teklif yok |
| "Doğru söyledim/çaldım, yanlış dedi" | Yousician US 18/90, Perfect Ear 8/66, EarMaster 4/24 (pes sesler), yerel 3 | Mikrofon sonucu cihazda doğrulanana kadar "gösterge" kalır; "ölçülemedi" ile "yanlış" ayrımı korunur |
| Pahalı, zam | Simply Sing, Yousician (9–15) | Fiyat açık ve sabit; reşit olmayanlara baskı yok |
| Beklenmedik ücret, otomatik yenileme, iptal | Yousician US 11 | Satış ekranında yenileme ve iptal satın almadan önce (zaten metinde var) |
| Çökme | Perfect Ear 48 (33'ü 2023'te tek sürümde), Sing Sharp 7, EarMaster 6 | Sentry ve kesinti güvenliği; cihaz günü |

"Öğretmiyor, sadece test ediyor" teması seyrek ama var (Yousician US 4, Perfect Ear 4, EarMaster 2); oktav, gecikme ve yapay ses şikâyetleri her biri en çok 3.

### 2.4 Eskimiş iddialar (düzeltildi)

"Türkçe konservatuvar uygulaması yok" ve "Türkiye sınavı için rakip yok" yanlış (Akoria Ocak, KulakApp ve Müzik Dersim Nisan 2026'dan beri mağazada); "EarMaster dışında Türkçe yok", "koro rakipte yok", "₺600/yıl bandı boş" eskimiş; aksak ritim kısmen (Ritim Ser ve Velvele usul ritmini eşlik/metronom olarak sunuyor, alıştırma olarak değil); EarMaster, FET ve Perfect Ear fiyatları yükselmiş; Simply Sing US puan sayısı 171 bin değil 511.386.


---

## 3. "İlk 3" hedefi

### 3.1 Önerilen ölçülebilir tanım

**Herkese açık iOS çıkışından sonraki 90 gün içinde, App Store Türkiye'de (iPhone, Türkçe vitrin) "kulak eğitimi" ve "konservatuvar hazırlık" aramalarında, son 28 günün en az 21'inde organik ilk 3.** İkinci aşama: Google Play TR'de aynı iki arama.

Ölçüm protokolü: her gün aynı saatte, aynı cihaz, hesap ve dil ayarıyla tam ifadeyi ara; reklam ve editoryal kartları sayma; sırayı, ekran görüntüsünü ve tarihi sakla; bakılmayan gün "eksik", başarı sayılmaz; haftada bir ikinci cihazla kontrol. Sıralama garanti edilemez: Apple metin ilgisi, indirme, puan ve yorumları etken sayıyor, ağırlıklarını açıklamıyor.

### 3.2 Başlangıç önerindeki dört terim

| Terim | Önerim | Neden [D]/[Y] |
|---|---|---|
| kulak eğitimi | **Hedef (birincil)** | 23 sonuç; ilk 10'da en çok 39 puan; ama 3 yerel rakip (KulakApp, Müzik Dersim, Ear Training for Auditions) ve Play'de ilk 4'ün hepsi yerel. Çekişmeli ama ulaşılabilir; ürünün çalışan çekirdeğiyle örtüşüyor |
| konservatuvar hazırlık | **Hedef** (+ "konservatuvara hazırlık" ayrı izlenir) | Yalnız 2 sonuç (Müzik 101, Müzik Prova; 2 ve 1 puan). Kolay; arama hacmi bilinmiyor. Niyet yüksek, ama 2/3/4 ses kapalıyken beklenti farkı var |
| solfej | **Şimdi değil** | 1. sırada 1.068 puanlı Solfa; niyet nota okuma, bizde porte/deşifre yok. İlk 3'e girse de yanlış kullanıcı gelir ve puan düşer |
| ses aralığı | **Şimdi değil** | Rekabet zayıf (ilk 3'ün puanı 0–2) ama niyet hızlı aralık ölçümü; aralık testinin cihaz doğruluğu doğrulanmadı. Cihaz kapısı geçince ikincil terim olur |

Yanlış hedef olabilecek kısım: kategori sıralaması (Eğitim/Müzik ilk 3) bu ölçekte gerçekçi değil ve bu tanıma girmemeli. Ayrıca bir aramada ilk 3 olmak tek başına başarı değil: aynı dönemde arama kaynaklı ürün sayfası görüntüleme → indirme dönüşümü ve D7 birlikte raporlanmalı. Aday ek terimler ("müzik teorisi", "yetenek sınavı müzik") önce hacim ve niyet kontrolüyle izlenir; "müzik teorisi" rekabeti çok zayıf ama içeriğimiz teori değil.

### 3.3 Hangi koşullarda mümkün

- Uygulama herkese açık yayında olmalı: bugün TestFlight'ta, hiçbir aramada yok.
- Başlık, alt başlık ve 100 karakterlik anahtar kelime alanında iki terim; açıklamada yalnız çalışan özellikler (2/3/4 ses, porte, sınav garantisi yok).
- Puan sayısı ve ortalama: yerel rakipler 0–18 puanda. Gerçek kullanıcıdan, baskısız, uygulama içi standart istemle birkaç düzine puan farkı yaratır [Y]; uydurma ya da teşvikli puan yok.
- Çıkış haftalarında indirme hızı ve ürün sayfası dönüşümü (ekran görüntüleri ilk dersin "hatadan öğrenme" anını göstermeli).
- Çökmesiz ilk hafta ve ilk turu bitiren kullanıcı oranı.

### 3.4 Öncü metrikler (haftalık)

Arama terimine göre gösterim, ürün sayfası görüntüleme ve dönüşüm (App Store Connect); günlük sıra; indirme; puan sayısı ve ortalama; çökmesiz oturum; ilk turu bitiren oran; D1/D7 (bugün ölçülemiyor, §6 R6); Seviye 1 geçiş günü.

### 3.5 Bugün bizi en çok engelleyen

1. Mağazada yokuz (TestFlight).
2. Ölçemiyoruz: D1/D7/D30 merkezi ölçülemiyor; olayların çoğu üretilmiyor.
3. Sınav adayının ilk beklediği 2/3/4 ses kapalı; en az beş yerel rakip bunu vaat ediyor.
4. Mikrofon özellikleri (söyleme, alkış, aralık testi) gerçek cihazda doğrulanmadı; pazarlamada kullanılamaz.
5. İlk değer geç geliyor ve ilk ders öğretmiyor (§4–5): aramadan gelen kişiyi tutacak an zayıf.


---

## 4. Eğitim modeli

Kanıt: kodun satır satır okunması ve uygulamanın kendi imleç ve defter kodunu Dart VM'de çalıştıran iki salt-okur betik (`docs/product/astra-kanit/egitim/inventory.dart`, `sim.dart`; ayrıntı `docs/product/astra-kanit/egitim/RAPOR.md`). Simülasyon öğrenci verisi değildir, kuralların sonucudur.

### 4.1 Uygulama öğretiyor mu, sınıyor mu?

**Çoğunlukla sınıyor.** [D]

- Programda 63 alıştırma adımı, 97 puanlanan tur ve 414 puanlanan madde var. Öğretim paneli olan adım 24 (yalnız ilk sorudan önce görünen "Örnek" düğmeleri, 52 kısa sinüs klibi). 39 adımda hiç örnek ya da açıklama yok. Öğretim paneli : puanlanan tur ≈ **1 : 4**.
- Kavram ekranı, işlenmiş örnek ve kademeli ipucu yok. Adımın açıklama cümlesi alıştırma sayfasına hiç geçmiyor (`package_flow.dart:635-642`). "Büyük 3'lü" ilk geldiğinde ne olduğu, kaç yarım ses olduğu anlatılmıyor; oysa Türkçe açıklama kodda hazır (`music.dart:244-252`).
- Yanlış cevaptan sonra "Doğrusu: X" yazıyor ve aynı madde yeniden çalınabiliyor; **seçilen yanlış cevap hiç çalınmıyor**, karşılaştırma yok (`listen_choice_screen.dart:232-241, 441-443`). Tur karesi 015'te doğru yönün çizgisi mercan renkte (mercan = yanlış) çiziliyor.
- Öğretim parçaları kodda var ama ana yola bağlı değil: "Farkı dinle" (`quiz_view.dart:1106-1160`), "Bu adlar ne demek?" (`:543-550`), tanıtım slaytları (`lesson_flow.dart:578`), adlandırma kuralları (`music.dart:702-760`), rehberli tur (`pitch_comparison.dart:93-110`). Program açıkken bunlara ulaşılamıyor (`koro_hub.dart:155-157`).
- Programdaki bütün melodik sesler saf sinüs (`pcm16_wav.dart:105-138`); izinli piyano notaları (31 nota) yalnız eski ders yolunda.
- İyi olan: ezgi diktesinde yanlış kutuya dokununca doğru ve seçilen nota arka arkaya çalıyor (`dictation_pages.dart:644-661`; ekran bunu söylemiyor) ve ritimde "Zor bölümü çalış" puansız hedefli tekrar açıyor (`rhythm_imitation_screen.dart:590-605`).

### 4.2 Sıra ve zorluk artışı doğru mu? Kanallar birbirini besliyor mu?

**Omurga sağlam, dört boşluk var.** [D]

- Aralık ekseni düzenli büyüyor (2 → 4 → 6 → 7 → 9 → 11 → 12, sonra karışık yön ve bölge). Ritim Seviye 2–14'te kavram merdiveni (sus, ikilik, senkop, noktalı, 3/4, on altılık, 6/8, 5/8, 7/8, 9/8, üçleme).
- **Seviye 6 aşırı yüklü:** derece ve dikte (iki yeni görev türü), inen yön ve 3/4 aynı seviyede (`learning_package.dart:1017-1089`). Paket kuralı "bir seviyede en fazla üç havuz büyür" ile çelişiyor.
- **Derece boşluğu:** Seviye 9–12'de derece yok, 13'te ♭3/♯4/♭7 birlikte geliyor.
- **Dikte iki ekseni birden değiştiriyor:** Seviye 10'da 5→6 nota ve yeni tonlar, 14'te 6→7 nota ve La minör (`melodic_dictation.dart:58-71`).
- **7/8** Seviye 11'de kontrol bölümü; 5/8 ve 9/8 isteğe bağlı olduğu için atlayan öğrenci aksakla ilk kez kontrolde karşılaşabilir. Seviye 3 kontrolündeki k2/B2 bölümü 4 madde 3/4: tahminle geçme olasılığı ≈ %31 (bilinçli karar, SES_EGITIM §4).
- **Kanallar:** Söyle hattı her seviyenin dinleme malzemesini söyletiyor; doğru tasarım. Ama isteğe bağlı, yalnız cihazda, ses aralığı testi istiyor ve Bugün'de elle açılıyor (`home_shell.dart:940-955`). Ezgi yankısı ve alkış seviye içeriğine bağlı değil (yalnız sınav hedefinin rotasında günaşırı). Gelişim'in dört ekseni programdan beslenmiyor (§4.3). Sonuç: dinleme ve dokunarak ritim birbirini besliyor; söyleme ve hafıza yan adalar.

### 4.3 Öğrenci ilerlediğini nasıl anlıyor?

**Yalnız Egzersizler sekmesinde.** [D]

- Program ilerlemesi (seviye, gün işaretleri, yıldız) yalnız Egzersizler'de. Gelişim sekmesi programı hiç göstermiyor: program turları Kulak eksenine yazılmıyor (`trainer_store.dart:539-540`, bilinçli), Ritim ekseni de program ritimlerini saymıyor. Haftalarca program yapan öğrenci Gelişim'de "VERİ YOK / ÖLÇÜLMÜYOR / ÖLÇÜM YOK" görüyor (tur kareleri 046–047; etiketler `stats_tab.dart:1050-1061`). Dürüst ama yanlış yerde.
- Üç ayrı "seviye" var: program seviyesi ("Seviye 1 · Yön ve vuruş"), XP seviyesi ("Dinleyici 72/500 XP", Bugün'de büyük kart, tur karesi 019) ve serbest ritim merdiveni ("Seviye 1/16").
- Egzersizler'de aynı ilerleme üç sayıyla: "%8" seviye, "0/5 çalışma bitti" ve adımda "%50" (iki günden biri temiz; doğruluk sanılıyor). İngilizcede "%8" yazıyor (`package_flow.dart:1858, 1977`).

### 4.4 İçerik bir sınav adayını 9–12 ay taşır mı?

**Süre olarak belki, içerik olarak hayır.** [D] + [Y]

| Senaryo (uygulamanın kendi kuralları, öğrenci verisi değil) | Seviye 17'ye varış |
|---|---|
| Yalnız Bugün'ü izleyen, her tur temiz, her gün | ≈ 146 gün |
| Yalnız Bugün, %80 temiz, haftada 5 gün | ≈ 278 gün (≈ 9 ay) |
| Egzersizler'den gönüllü 10 dk/gün, %80 temiz, haftada 5 gün | ≈ 89 gün |

- Bugün **günlük süre ne olursa olsun tek program turu** veriyor; tur temiz olmasa da gün "yapıldı" sayılıyor (`trainer_store.dart:467-485`). İki gün kuralıyla Seviye 1 ancak **11. günde** geçiliyor.
- Seviye 17'den sonra yeni içerik yok; yalnız tekrar ve günün meydan okuması.
- Sınavın ana istasyonları puanlanan omurgada yok: tek ses tekrarı (yalnız isteğe bağlı, puansız Söyle), **2/3/4 ses** (kayıt bekliyor, 9 yuva kapalı), ezgi tekrarı (yalnız sınav rotasında, "taslak ölçüm"), deşifre/porte/eser (hiç yok). Güçlü olanlar: dokunarak ritim tekrarı, aralık/derece/dizi tanıma, ezgi ve ritim diktesi.
- Bugün kartı sınav hedefinde "dikte henüz hazır değil" diyor, oysa dikte var (`daily_route.dart:117-121`).

### 4.5 İlk 3 dakika, ilk gün, ilk hafta

| An | Ne oluyor [D] | Bırakma riski [Y] |
|---|---|---|
| 0–60 sn | Parçacık "Dinle…" → giriş paneli (fayda cümlesi "Kulağını ve sesini her gün geliştir" burada, ilk karede değil) → ad → hedef → düzey → dakika → "Planın kuruldu". İlk sese **8–9 dokunuş** | İlk sesten önce 7 ekran |
| 1–3 dk | 8 maddelik sinüs "tiz mi pes mi" (200 cent). "Ölçüt (taslak): 8 sorudan en az 7 doğru." Sonuç: "Temiz tur: ölçüt karşılandı" ya da "ölçüte ulaşmadın"; ikinci günün gerektiği söylenmiyor | Sınav adayı için fazla kolay; "taslak" dili güven sarsıyor |
| İlk gün | Ders + zorunlu 2 dk nefes (+ sınavda yankı). Sonra kart "Bugünkü tur yapıldı · Yarın: Daha yakın iki ses" | "Yarın" gönüllü devamı kesiyor |
| İkinci gün | İki gün kuralı aynı adımı yeniden öne alıyor | "Aynı şeyi mi yapıyorum?" |
| İlk hafta | Yalnız Bugün'ü izleyen için iki yön adımı ve iki basit ritim; Seviye 1 geçişi 11. gün; Gelişim "veri yok" | İlk somut başarı geç geliyor |

Programda yerleştirme yok: karşılama "kısa test bildiklerini atlatır" diyor, ama program açıkken "Seviyemi bul" çıkmıyor (`onboarding_flow.dart:1348-1349`).

### 4.6 Önerdiğim model

Puanlama ölçütleri, toleranslar, iki gün kuralı, 7 gün pekiştirme ve 14/30/60/120 tekrar **değişmez**. Değişen: günün yapısı, öğretimin yeri ve ilerlemenin nerede görüldüğü.

**Günlük seans (seçilen süreye göre):**

| Blok | Süre | İçerik | Puan |
|---|---|---|---|
| 1. Hatırla | ≈1 dk | Vadesi gelen tekrar ya da dünkü adımdan 4 madde | Mevcut tekrar kuralı |
| 2. Tanış (yalnız yeni öğede) | ≤1 dk | 2–3 cümle + aynı kökte A/B örneği + "neye kulak ver" ipucu. Metinler kodda hazır (`music.dart`) **[E]** | Puansız |
| 3. Tur | 3–4 dk | Adımın turu, bugünkü ölçütle | Bugünkü gibi |
| 4. Onar | ≈1 dk | Yanlış maddeler "seçtiğin → doğrusu" çifti olarak arka arkaya **[E]** | Puansız |
| 5. Aktar | ≈2 dk | Aynı kavram başka kanalda: dokunarak ritim, puansız Söyle ya da dikte | Söyle puansız kalır |
| 6. Kapanış | 30 sn | "Bugün: X. İkinci temiz gün: yarın. Kontrole: 1 adım." | — |

3 dk = 1+3; 8 dk = 1+2+3+4; 15 dk = hepsi + ikinci adım. Bugün **[K]**: süreye göre program turu sayısı (şu an hep 1).

**Haftalık ritim [K][E]:** 5 öğrenme günü; 1 karma gün (açılmış havuzlardan süresiz karma tur, motor hazır: `mixed_round.dart`); 1 serbest gün (sessiz gün kuralıyla, seri kırılmaz). Sınav hedefinde haftada bir "istasyon günü": tek ses + ezgi tekrarı + alkış, puansız gösterge; 2/3/4 ses kayıtlar gelince **[C][E]**.

**Seviye geçişi:** iki gün kuralı ve kontrol aynen. Ek: tecrübeli ve sınav hedefli öğrenciye Seviye 1–5 kontrollerini doğrudan deneme yolu (mevcut kontrol ve ölçütle; geçilen kontrol seviyeyi açar, adımlar "öğrenildi" sayılmaz) **[K]**. Seviye 6 yükünü dağıtmak, derece boşluğunu kapatmak, dikte eksenlerini ayırmak **[E][K]**; yeni adım kimliği gerekir, eski kayıtlar korunur.

**Tekrar:** kurallar aynen. İkinci gün tekrarı aynı adımın aynı turu yerine aynı havuzdan karma bir tur olabilir **[E][K]**; madde sayısı değişirse **[B]**.

**Söylemenin yeri:** Söyle adımı sınav ve ses hedeflerinde dinleme turunun hemen ardından varsayılan olarak görünür, puansız ve atlanabilir kalır. Sayılması (kontrol, yıldız) ancak gerçek cihaz/mikrofon benchmark'ı ve eğitimci onayıyla **[C][E][B]**. Yanlış oktav zaten başarı sayılmıyor (`pitch_sing_card.dart:71-80`).

**Başarı ölçüleri:**
- Öğrenciye: Gelişim'in başında "Program" kartı (seviye, iki gün işaretli adımlar, yıldız, son kontrol bölümleri; kaynak "dokunarak cevap"). Dört eksen ayrı ve dürüst kalır; program turları Kulak eksenine karışmaz.
- Kalıcılık: pekiştirme geçme oranı, tekrar temiz oranı (veri zaten tutuluyor: `step_review.dart:57-85`), "puan değil" etiketiyle.
- Ürün: D1/D7/D30, ilk tur bitirme, Seviye 1 geçiş günü, adım başına bırakma (bugün ölçülemiyor, §6 R6).
- Öğrenme: görülmemiş maddelerle gecikmeli kontrol ve eğitimcinin aynı rubrikle bağımsız değerlendirmesi **[E][C]**. Sahte ya da sentetik testle geçilmiş sayılmaz.

**Eğitimci onayı ya da cihaz testi gerektirenler (ayrı liste):** tanış kartı metinleri ve çapalar [E]; onar bloğu [E]; sinüs → piyano geçişi [E] (öğretmen notu: "örnekler biraz hızlı, aralık farkı daha belirgin olmalı", inceleme dosyasında 355 adımın 354'üne bakılmamış [D]); hareketli-do / sabit-do / numara seçimi [E]; Seviye 6, derece ve dikte düzenlemesi [E]; istasyon günü ve Söyle'nin sayılması [C][E]; alkış ve ritim gecikmesi [C]; sıralama kartının reşit olmayanlarda varsayılanı [K].


---

## 5. Kullanım ve görsel inceleme

Kanıt: `design-exports/astra-yonler/once/` (390 px, TR, açık; dosya adındaki numara) ve matris varyantları (§1.2). P0 güven/ölçüm, P1 ana görevde sürtünme, P2 okunabilirlik ve tutarlılık. Düzeltmeler ölçüt, tolerans ve puanı değiştirmez.

### 5.1 6 Aralık raporunun P1 maddeleri koddan kontrol edildi

| 6 Aralık P1 | Bugün [D] |
|---|---|
| "Paket çalışması tamam" yanlış başarı hissi | Düzeldi: "Bugünkü tur yapıldı" (`home_shell.dart:1115`) |
| "Şimdilik bitir" bitirmiyor | Düzeldi: `stopForNow` yürüyüşü bitiriyor (`today_steps.dart:95-104`) |
| İlk sonuç ekranı cezalandırıcı | Düzeldi: destekleyici metin (`listen_choice_screen.dart:577`) |
| Nefes kendiliğinden başlıyor | Düzeldi: "Hazır olunca başla" + Başla (`breath_screen.dart:110`; kare 017) |
| Profil sekmesi alt barı gizliyor | Düzeldi: sekme (`home_shell.dart:170-174`; kare 055) |

### 5.2 Bulgular

| # | Önem | Ekran / kanıt | Bulgu | Düzeltme |
|---|---|---|---|---|
| 1 | P1 | Dinleme 011–016, ritim 030, dikte 034, alkış 040, serbest 071 | **Beş farklı egzersiz düzeni.** Başlık üç biçimde (CrumbBar büyük harf / iki satırlı ExerciseHeader / X + nokta şeridi), oynat beş biçimde (orta disk, alt "Dinle (0/3)", "Dinle ve başla", "Ezgiyi dinle", halka), ilerleme dört biçimde; 12 farklı alt çubuk boşluğu (`docs/product/astra-kanit/mimari/RAPOR.md` §7) | Tek egzersiz iskeleti: üstte geri + başlık + tek sayaç; ortada sahne; altta sabit cevap bölgesi ve tek ana eylem |
| 2 | P1 | Dinleme 015 | Yanlışta yalnız "Doğrusu: Daha pes"; seçilen cevap çalınmıyor; doğru yönün çizgisi **mercan** | "▶ Seçtiğin / ▶ Doğrusu" puansız çift; doğru çizgi yeşil ya da nötr |
| 3 | P1 | Sonuç 016 | "Temiz tur: ölçüt karşılandı", "Ölçüt (taslak)", "0 sn" süre, sıralama kartı; ikinci günün gerektiği ve sıradaki adım yok; hangi maddenin yanlış olduğu yok | Büyük 7/8 → "İlk temiz gün · yarın bir tur daha" → hatalı madde listesi → tek eylem "Sıradaki: Nefes" |
| 4 | P1 | Egzersizler 025–026 | Satır ikonları sıraya göre mavi/mercan, çoğu aynı nota simgesi; mercan "Aralık/Ritim" anlamında (`exercise_tab_parts.dart:373-376`, `kit.dart:502-505`), Ses yeşil. DESIGN.md mercanı kendi içinde de iki farklı tanımlıyor (:253-255 ve :295-297) | Simge = eylem (dinle, dokun, söyle, yaz, kontrol), nötr renk. DESIGN.md'de mercan tek anlama insin |
| 5 | P1 | Egzersizler 025 | "%8", "0/5 çalışma bitti", adımda "%50" (iki günden biri) aynı ekranda; EN'de "%8" | Gün noktaları "●○ 1/2 gün"; seviye "1/5 adım"; yüzde yok |
| 6 | P1 | Egzersizler 025, katalog 063 | Program açıkken katalog ve Konservatuvar denemesi kapalı; tek yol "Programı bırak" (`koro_hub.dart:155-157`). ORTAK_PLAN karar 1 hâlâ açık | Egzersizler'de "Programım · Serbest çalışma" ayrımı; program seçimi değişmez |
| 7 | P1 | Bugün 019–020 | Bugün altı blok: deste, XP merdiveni ("Dinleyici 72/500 XP"), "Sınava hazırlanıyor musun?", meydan okuma, ses aralığı bağlantısı, "Hazırlanıyor" notu (aynı cümle iki kez), hatırlatma kartı. Bitmiş kart destenin önünde, sıradaki sağda yarım | Destenin önünde her zaman sıradaki iş; XP ve meydan okuma ikinci planda; bekleyen içerik notu tek yerde (Profil/Hakkında) |
| 8 | P1 | Plan 021 | Günlük hedef 10 dk, seans "Normal · 8 dk", toplam "~10 dk": üç süre adı | "Günlük hedefin 10 dk · bugünkü oturum ~9 dk" tek satır; seçenekler ve hesap değişmez |
| 9 | P1 | Karşılama 001–003 | İlk 3–4 sn parçacık sözcükleri; fayda cümlesi ikinci panelde; ilk sese 8–9 dokunuş (ORTAK_PLAN karar 3 açık) | İlk karede fayda + "İki sesi dinle" puansız örnek; sorular ilk geri bildirimden sonra **[K]** |
| 10 | P1 | Sınav hedefi 006, 010, 020 | Bekleyen içerik notu "dikte henüz hazır değil" (dikte var) ve aynı cümle iki kez (`daily_route.dart:117-121`) | Doğru ve tek cümle: "Porte okuma ve 2/3/4 ses henüz yok; 2/3/4 ses kayıt bekliyor." |
| 11 | P1 | Söyle 045 | Seviye 1 "Söyle: tek sesi tut" sayfasının üst satırı **"Deneme sınavı"** (`sing_note_station_screen.dart:153`) | Bağlama göre kategori: "Seviye 1 · Söyle" |
| 12 | P1 | Bugün kartı (`home_shell.dart:1111`) | "Paket adımıyla başla", "Programın", "Temiz tur", "Ölçüt (taslak)", "80 ms", "sent", her ritim ekranında "Taslak, eğitimci onayı bekliyor" etiketi (030) | Öğrenci dili; "taslak" uyarıları kaldırılmaz, tek yerde toplanır (Profil › Hakkında ve egzersizin "i" sayfası) **[K]** |
| 13 | P1 | Gelişim 046–047 | İlk günden sonra "Ses kasların" karuseli (Kulak dahil), dört farklı durum çipi (VERİ YOK, ÖLÇÜLMÜYOR, ÖLÇÜM YOK, AZ VERİ), "Ders yolları" 0'lar; program yok. Alışkanlık ikonları mavi/mercan/yeşil | Program kartı başta; eksenlerde tek dil: "Ölçülmedi · neden"; ikonlar nötr |
| 14 | P1 | Serbest çalışma 070–071 | Türkçe arayüzde "m2, M3, P5"; derste "Büyük 3'lü"; derecelerde İngilizce "♭3 · Me / ♯4 · Fi" (`trainers.dart:301, 310-340`). Aralık adları üç tabloda | Türkçede tam ad + kısaltma ikinci satırda ("Büyük 3'lü · B3"); tek tablo; derece adlandırması **[E]** |
| 15 | P1 | Ses aralığı/sınav | Mikrofonla perde ve alkış doğruluğu gerçek cihazda doğrulanmadı | Ölçüm dili değişmez; cihaz günü (§8 iş 10) |
| 16 | P2 | 320 px + 2× | 5 taşma (§1.2). Giriş panelinde "vocalart" yazısı fayda cümlesiyle üst üste biniyor; ad adımında başlık kelime ortasından bölünüyor ("sesl/enelim") ve ad alanı ekran dışında; dinleme diski en küçük boyuta (≈40 px) iniyor, ekranın en önemli eylemi en küçük öğe oluyor | Başlıklar sarılsın, disk sabit en az 88 px, sahne kaydırılabilir |
| 17 | P2 | Dinleme 011 | "Tekrar dinle" ilk dinlemeden önce görünüyor; üstte "1/8" ilerleme, altta "ADIM 1/3" iki sayaç | İlk dinlemeden sonra "Tekrar dinle"; adım sayacı tek satırda |
| 18 | P2 | Aralık turu 032 | "Re♭" test fontunda kutu (▯); cihazda doğrulanmalı | Font yedeği ya da "Re bemol" metni **[C]** |
| 19 | P2 | Üyelik 062 | "Fiyat henüz belirlenmedi" + "PLANLANIYOR" + "Henüz satışta değil". ADR-043 hedef fiyatı var, satış kapalı | "Test sürümünde satış kapalı; bugün her şey ücretsiz." Hedef fiyat canlı fiyat gibi yazılmaz |
| 20 | P2 | Level 15 kontrolü | "on bir vuruşluk" metin hatası (`learning_package.dart:1691`) | "on iki" |

### 5.3 Korunacaklar

Gök/lacivert palet ve koyu okyanus teması; kart destesi; ortadaki oynat; kuş (tek, belirli anlarda); dinleme diski ve "önce dinle" kuralı; puansız Söyle ve "PUANSIZ" etiketi; mikrofon reddi ve "Ölçülemedi" kurtarma ekranları; ölçülmeyen değerin sayı olmaması; nefes rehberinin hareketi ve elle başlatma; alkış sahnesindeki eller; ritim tekrarındaki "Zor bölümü çalış"; dikte kutularındaki karşılaştırmalı dinletme; 13 yaş altı hesapsız kullanım.


---

## 6. Mimari ve refactor

Kanıt: `docs/product/astra-kanit/mimari/RAPOR.md` (betiklerle ölçüm, dosya:satır). Kullanıcının verdiği sayılar doğrulandı: `home_shell.dart` 3.626, `kit.dart` 2.448, `learning_package.dart` 2.384, `package_flow.dart` 2.035 satır; üretimde 246 sayısal `fontSize` (34 farklı değer, 125 kullanım DESIGN ölçeği dışında), 26 farklı köşe yarıçapı; `TrainerStore` **186 üye** (77 alan, 41 getter, 66 metot; "156" değil); altı giriş noktasından ulaşılmayan **98 dosya / 20.878 satır** (85'i yalnız testlerden, 9'u `tool/benchmark`'tan, 4'ü hiçbir yerden). [D]

Durum: harici durum kütüphanesi yok (`ChangeNotifier` + `InheritedNotifier`), ve **yenisini önermiyorum**: sorun kütüphane değil, yazma yollarının dağınıklığı. ARB'ye geçişi de şimdi önermiyorum: `tr('TR','EN')` 3.259 çağrıda tutarlı çalışıyor.

Sıra kullanıcıya etkisine, riske ve büyüklüğe göre (S küçük, M orta, L büyük). Her iş tek başına çalışan dilim; her dilimden sonra kalite kapısı.

| # | İş | Kullanıcıya etkisi | Risk | Boyut |
|---|---|---|---|---|
| R1 | Kayıt güvencesi | İlerleme, seri, sonuç kaybolmaz | Düşük | S–M |
| R2 | Tema belirteçleri ve tek arayüz kiti | Tutarlı görünüm, koyu tema doğru | Orta | M |
| R3 | Ortak egzersiz iskeleti | Her turda aynı yer, aynı eylem | Yüksek | L |
| R4 | Bugün mantığını kabuktan ayır | Bugün yenilenebilir, deste ile oynat aynı kaynaktan | Düşük–orta | M |
| R5 | Program akışını böl, aralık adları tek kaynak | Tek adlandırma, Egzersizler yenilenebilir | Düşük | M |
| R6 | Ürün olayları | D1/D7/D30 ölçülebilir | Düşük (yerel) | S–M |
| R7 | İçerik verisini paketlere böl | Eğitimci incelemesi ve içerik işi hızlanır | Orta (kimlikler) | M |
| R8 | `TrainerStore` yazma yollarını topla | Ayar ve ilerleme hataları azalır | Yüksek | L |
| R9 | Ulaşılmayan kodu aşamalı sil | Dolaylı (bakım) | Düşük, aşamalıysa | M |
| R10 | Katman ihlallerini dokunulan dosyada düzelt | Dolaylı | Düşük | S/dosya |

**R1 · Kayıt güvencesi (her şeyden önce).**
- Sorun: ilerleme tek JSON belgesinde (`ear_trainer.json`, 52 anahtar). `version` yazılıyor ama hiç okunmuyor; okuma hoşgörülü, yeniden adlandırılan anahtar sessizce varsayılana döner; alan adı ile anahtar dört yerde farklı (`packageLedgers` ↔ `'packages'` vb.); 1 MB sınırı aşılınca yazma hatası yutuluyor ve `days`/`stats`/`memory` hiç budanmıyor (`trainer_store.dart:728-760, 1383-1687`; `json_file_store.dart:9`). Gidiş-dönüş testi 52 anahtarın ≈12'sini sınıyor.
- Hedef: gerçekçi tam bir v1 belgesini sabit olarak okuyan "altın belge" testi (bütün anahtarlar, paket defteri, adım tekrarları, seri, sessiz günler, sonuç geçmişi içe aktarımı); `version` okunur, göç adımı için yer açılır; yazma hatası kullanıcıya ya da Sentry'ye (PII'siz) görünür.
- Dosyalar: `lib/trainer/state/trainer_store.dart`, `lib/infrastructure/storage/json_file_store.dart`, `test/trainer/trainer_store_test.dart`.
- Geçiş: önce yalnız test; belge biçimi değişmez. Brief'teki "kayıtlı ilerleme güncellemeden sonra korunur" kanıtı bu testtir.

**R2 · Tema belirteçleri ve tek kit.**
- Sorun: renk paleti `kit.dart` içinde, boşluk/köşe/yazı belirteci kodda yok (DESIGN.md'de var); eski `resonia_ui.dart` üretimde yalnız 2 dosyada yaşıyor (canlı ritim ekranının `LevelPicker`'ı ve `MicroLessonScreen`); katalog ritim ekranını eski `ResoniaTheme.light()` ile sarıyor, yani koyu temada eski açık Material tema ile koyu `TC` karışıyor (`exercise_catalog.dart:110, 214`); `StatTile` iki kitte aynı adla var.
- Hedef: `lib/trainer/ui/tokens/` altında renk, yazı (`TT` ölçeği), boşluk ve köşe; `kit.dart` barrel olarak kalır ve yeni dosyaları dışa aktarır (121 import satırı değişmez). Eski kitin son iki kullanıcısı taşınınca `resonia_ui.dart` ve `ResoniaTheme` üretimden kalkar.
- Dosyalar: `lib/trainer/ui/kit.dart`, `lib/features/common/ui/resonia_ui.dart`, `lib/app/theme/resonia_theme.dart`, `lib/features/rhythm_imitation/rhythm_imitation_screen.dart`, `lib/features/learning/micro_lesson_screen.dart`, `lib/trainer/koro/exercise_catalog.dart`.
- Geçiş: önce iki paletin rol testi (açık/koyu, 4.5:1 kontrast), sonra belirteçler eklenir, sonra ekran ekran elle yazılmış değerler belirtece döner. Global `TC` değiştirilebilir palet olarak kalır (çalışma anında tema değişimi buna dayanıyor); `ThemeExtension`'a geçiş ayrı ve sonraki bir karar.

**R3 · Ortak egzersiz iskeleti.**
- Sorun: `Scaffold > SafeArea > Column` 30 dosyada elle; 12 farklı alt çubuk boşluğu; üç cevap kutucuğu uygulaması; iki dinleme motoru (`QuizView`, `ListenChoiceScreen`) ve iki dikte ailesi; tur sonu kartı iki yerde kopya (`listen_choice_screen.dart:551-650`, `dictation_pages.dart:134-215`).
- Hedef: `ExerciseFrame` (başlık + sahne + sabit eylem çubuğu yuvaları), `ExerciseActionBar`, `PlayControl` (`ListenDisc` tabanlı), `AnswerTile`, `RoundResultCard`. Yalnız sunum: oynatıcı, ses odağı, zamanlama ve puanlama kontrolcülerde kalır.
- Dosyalar: yeni `lib/trainer/ui/exercise_frame.dart`; sırayla `listen_choice_screen.dart`, `dictation_pages.dart`, `rhythm_imitation_screen.dart`, `clap_rhythm.dart`, `melody_echo.dart`, `sing_note_station_screen.dart`, `quiz_view.dart`.
- Geçiş: her ekran ayrı commit; önce o ekranın davranış testleri (dinlemeden cevap yok, sayaç ses bitince başlar, geçersiz deneme puan üretmez, yanlış oktav başarı değil, mikrofon izni reddi) sabitlenir. Motorları ve dikte ailelerini birleştirmek bu işin parçası değil.

**R4 · Bugün mantığını kabuktan ayır.**
- Sorun: `home_shell.dart` 63 bildirim; `todaySteps` (262 satır saf mantık) kabuğun içinde; deste, başlık, XP merdiveni, plan ayrıntısı, hatırlatma ve koro kartları aynı dosyada.
- Hedef: `today_plan.dart` (saf mantık, 4 testiyle), `today_deck.dart`, `today_header.dart`, `today_details.dart`, `home_nav_bar.dart`; `home_shell.dart` barrel.
- Geçiş: önce taşıma (davranış aynı), sonra Bugün yeniden tasarımı aynı dilimde. Deste ve ortadaki oynat aynı `nextRequiredStep` sonucunu okur.

**R5 · Program akışını böl, aralık adlarını tek kaynağa bağla.**
- Sorun: `package_flow.dart` yönlendirici, etiketler, kontrol akışı, seviye ekranları ve seviye tarayıcısını taşıyor. Aralık adları üç tabloda (`music.dart:213-330`, `package_flow.dart:496-509`, eski ekran); yüzde biçimi elle (`'%$pct'`).
- Hedef: `package_exercise_router.dart`, `step_labels.dart` (`Intervals.all`'a bağlı), `package_check_flow.dart`, `package_levels_screen.dart`, `level_browser.dart`; yüzde ve sayılar dil kuralıyla.
- Geçiş: taşıma + barrel; ad birleştirme yalnız ekrandaki metni değiştirir, kayıt anahtarı (`M3`) aynı kalır.

**R6 · Ürün olayları.**
- Sorun: 16 olaydan 6'sı üretiliyor, yalnız izinle cihazdaki `ResearchLog`'a; `exerciseStarted/Finished` tanımlı ama çağrılmıyor. D1/D7/D30 merkezi ölçülemiyor.
- Hedef: tur başlangıç/bitiş, adım tamam, seviye geçişi, oturum sonu olayları yerel ve izinli; dışa aktarım pilot için. Merkezi gönderim (Rotori'deki gibi kendi Supabase'in, onaylı, ses/isim/serbest metin yok) **[K]** ve canlı veritabanı izni ayrı.
- Dosyalar: `lib/application/research_log.dart`, `lib/domain/analytics/*`, egzersiz ekranlarının bitiş noktaları.

**R7 · İçerik verisini paketlere böl.**
- Sorun: `learning_package.dart` model, katalog, 6 paketin içeriği (≈1.350 satır), defter ve imleci birlikte tutuyor.
- Hedef: `learning_package_model.dart`, `programme.dart`, `packages/content/<paket>.dart`, `package_ledger.dart`, `package_cursor.dart`.
- Geçiş: önce bütün adım kimliklerini ve defter JSON'unu sabitleyen test; kimlik string'leri değişmez.

**R8 · `TrainerStore` yazma yollarını topla.**
- Sorun: 49 public değiştirilebilir alan; arayüz bunlara 41 kez doğrudan yazıyor ve `save()`'i 15 dosyadan 34 kez çağırıyor; her `save()` bütün `TrainerScope.of` kullanıcılarını yeniden kuruyor.
- Hedef: küme başına amaçlı metotlar (`setGoals`, `setDailyMinutes`, …), sonra aynı belgenin alt anahtarlarını okuyan alt nesneler (tercihler, ilerleme, paketler, aralık/koro, günlük rota). Yeni paket yok.
- Geçiş: yalnız R1'den sonra; anahtarlar ve biçim aynı kalır.

**R9 · Ulaşılmayan kodu aşamalı sil.** Toplu silme yok. Sıra: (1) hiç kullanılmayan 3 dosya (`domain/models/user.dart`, `exercise_attempt.dart`, `trainer/content/did_you_know.dart`); (2) üretim dosyalarındaki ≈700 satır ölü widget (`HeroPill`, `BulletCard`, `PageGlow`, `StageSquare`…); (3) yalnız kendi testi olan ölü kod; (4) eski `ResoniaApp` kabuğu (48 dosya / 12.211 satır) yapraktan köke, önce onu kullanan 4 karışık test üretim ekranları üzerinden yeniden yazılarak. Dokunulmaz: **akor dosyaları (16 + 9)**, `tool/benchmark`'ın kullandığı ses dosyaları, test mock'ları, insan inceleme/öğretim alan modelleri (ürün kararı). `data_export` yalnız eski kabukta: silmek ürün kararı **[K]**. `piano_chord_renderer.dart` tekil sample karışımı yapıyor; akor kayıtları incelenirken ayrıca konuşulmalı.

**R10 · Katman ihlalleri.** `trainer_store.dart:29` yalnız `passPercentChoices` için arayüz kitine bağlanıyor; `daily_route.dart` ve `range_score.dart` saf mantık olduğu hâlde arayüz klasörlerinde; 15 üretim arayüz dosyası altyapıyı doğrudan import ediyor. Ayrı iş olarak değil, o dosyaya dokunulan dilimde düzeltilir.

### 6.1 İkinci geçiş (18 Aralık akşamı): doğrulama ve yeni bulgular

Bu geçiş yalnız okuma ve belge işidir. `lib/` değişmedi. Önceki ölçüm ad eşleşmesiyle yapılmıştı. Sıranın dayandığı iddialar bu kez satır satır kaynaktan okundu.

**Doğrulananlar**
- R1 [D]: `version` yalnız yazılıyor (`trainer_store.dart:1384`); okuyan kod yok. Yazma hatası `_flush` içinde yakalanıp bırakılıyor (`:755-760`), sonraki kayıtta yeniden deneniyor. `JsonFileStore.write` geçici dosyaya yazıp yeniden adlandırıyor (`json_file_store.dart:35-43`), yani yarım yazılmış belge kalmıyor. Okunamayan belgenin üzerine yazılmıyor; kenara alınıyor (`:747`, `:776-780`). **Düzeltme:** asıl risk "yazma hatası yutuluyor" değil. Belge 1 MB'ı aşarsa her yazma aynı hatayla düşer ve kullanıcı bunu hiç görmez. `days` günde bir kayıt büyüyor ve hiç budanmıyor, ama bu yolla 1 MB'a yıllar içinde ulaşılır **[Y]**; gerçek belge boyutu ölçülmedi. R1'in ilk sırada olmasının gerekçesi boyut değil, göç noktası ve tam gidiş-dönüş testinin eksikliği. Sıra değişmedi.
  - **Durum (18.12 akşam): R1 yapıldı.**
    - `test/trainer/fixtures/trainer_store_v1.json` bütün anahtarları gerçekçi ve varsayılandan farklı değerlerle taşıyor. Tek istisna üç sabit sürüm alanı ve tek maskot kimliği.
    - `store_golden_document_test.dart` bu belgeyi okuyup aynen geri yazıyor. Okumada bir anahtar adı bozulunca test kırılıyor; bu denendi.
    - `version` artık okunuyor. Daha yeni bir sürümün belgesi (uygulama eski sürüme döndürülünce) okunmuyor ve üzerine yazılmıyor; uygulama mevcut kurtarma ekranını gösteriyor.
    - Yazma hatası bir kez Sentry'ye gidiyor. Raporda yalnız hatanın türü var, belge içeriği ya da dosya yolu yok. `saveFailed` alanı tutuluyor. Görünüm değişmedi.
    - `delete_data_coverage_test.dart` lib'deki 9 JSON belgesinin her birinin bir silme adımı olduğunu sınıyor.
- R2 [D, statik]: `exercise_catalog.dart:110` ritim ekranını yalnız katalogdan açılınca `Theme(data: ResoniaTheme.light())` ile sarıyor. Program yolu (`package_flow.dart:403`) sarmıyor. Yani aynı ekran girişe göre iki farklı temayla açılıyor. Ekran `resonia_ui.dart`'tan `LevelPicker` kullanıyor, o da `Theme.of(context).colorScheme` okuyor (`resonia_ui.dart:645-647`). Koyu temada katalogdan açılınca açık Material renkleri koyu `TC` zemine düşer. Bu statik çıkarım; ekran turu katalog yolunu çekmiyor, görüntüyle doğrulanmadı.
- R8 [D, yaklaşık]: `TrainerScope.of(` 101 çağrıda kullanılıyor. `save()` her çağrıda `notifyListeners()` yapıyor (`:744-745`), dolayısıyla her kayıt bütün bağımlıları yeniden kuruyor. Arayüzden mağaza alanlarına doğrudan yazma ve `save()` sayıları ad eşleşmesiyle önceki ölçümle aynı büyüklükte (36 yazma, 43 `save` çağrısı; başka mağazaları da sayan geniş arama).

**Ana klasörde baseline'dan sonra değişenler.** `3fb8dcd`'den sonra ana klasörde `lib/trainer/koro/clap_rhythm.dart` ve `test/trainer/clap_and_language_test.dart` değişti (18.12 17:00). Alkış ekranına uygulama arka plana geçince turu durduran yaşam döngüsü kodu eklenmiş (`WidgetsBindingObserver`, `_permissionPending`, `_interruptCleanup`). Diğer 8 kod/test dosyası baseline ile aynı. Bu worktree'deki ölçümler o dosya için eski. Bölüm 2'ye başlamadan önce o değişiklik buraya alınmalı (`../vocalart`'tan worktree'ye geçici kopya, ana klasöre dokunmadan). **18.12 akşam: alındı** (iki dosya olduğu gibi kopyalandı, kalite kapısı yeşil).

**Yeni bulgular (önceki ölçümde yoktu)**

**R11 · "Verilerimi sil" sıralama kaydını silmiyor [D, statik] — öncelik yüksek.**
- Sorun: Ayarlar'daki silme (`settings_tab.dart:781-795`) hatırlatıcıyı, sonuç geçmişini, araştırma günlüğünü, koroyu, saklanan kayıtları, geçici sesi ve `TrainerStore`'u siliyor. `ranking.json` silinmiyor. Bu belgede takma ad, arkadaş kodu, en iyi skorlar ve günün ilk denemeleri duruyor (`ranking_controller.dart:98-129, 140-150`). `RankingPersistence.delete()` tanımlı (`file_ranking_persistence.dart:15`), ama `lib` ve `test` içinde hiçbir yerden çağrılmıyor. Hesap ve onay silme yolları da sıralamaya dokunmuyor. Denetleyici uygulama açılışında bir kez kuruluyor (`trainer_app.dart:171`, `late final`) ve silme onu yenilemiyor. Bu yüzden bellekteki takma ad uygulama yeniden açılana kadar kalıyor. Kullanıcıların bir kısmı reşit değil, bu yüzden önemli.
- Hedef: `RankingController`'a yeni bir `forget()` metodu eklenir. Bu metot dosyayı siler ve bellekteki profili, skorları temizler. Silme listesi bu metodu çağırır. Yeni bir test bütün `JsonFileStore` adlarını listeler (`ear_trainer`, `ranking`, choir, results, research, kept takes, review pilot, practice prefs) ve silmeden sonra hiçbirinin kalmadığını sınar. Böylece ileride eklenen bir belge de unutulmaz.
- Sınır: sunucudaki sıralama ve düello kayıtlarının hesap silmeyle temizlenip temizlenmediği bu geçişte incelenmedi.
- Boyut S, risk düşük. **R1 ile aynı dilimde yapılmasını öneriyorum.**
- **Durum (18.12 akşam): düzeltildi.** `RankingController.forget()` eklendi ve silme listesine bağlandı (`settings_tab.dart`). Kayıtlar artık sırayla yazılıyor, böylece yazılmakta olan bir kayıt silmeden sonra dosyayı geri getiremiyor. Üç yeni test var: denetleyicide iki, uygulama düzeyinde bir. Uygulama düzeyindeki test, düzeltme çıkarılınca kırılıyor. Silme ekranının görünümü ve metni değişmedi. Bütün `JsonFileStore` belgelerini listeleyip sınayan genel test henüz yazılmadı; R1 ile birlikte yazılacak.

**R12 · Ses oturumunun tek sahibi yok [D, statik; davranış [C]].**
- Sorun: iki ayrı kayıt motoru var: `infrastructure/audio/plugin_audio_lab_backend.dart` (alıştırmalar) ve `choir/audio/plugin_take_engine.dart` (koro). Ayarları farklı:
  - Alıştırma motoru önce `AudioSessionConfiguration.music()` kuruyor (`:110`), sonra `record`'u iOS ayarı vermeden başlatıyor. Kilitli `record_platform_interface` 2.1.0'ın varsayılanı `allowBluetooth`'u da içeriyor, yani mikrofon Bluetooth kulaklığın düşük kaliteli HFP hattına düşebilir **[C]**.
  - Koro motoru HFP'yi dışarıda bırakıyor (`:60-73`).
  
  Kesinti/rota dinleme kodu en az dört yerde ayrı ayrı yazılmış (iki motor, `warm_up_screen.dart:206-215`, `melody_practice_screen.dart:78-90`). Ana uygulamadan ulaşılan en az 11 ekranın kendi `WidgetsBindingObserver`'ı var. Dinleme, dikte (2), ders, ezgi tekrarı, nefes, ısınma, nota söyleme, koro kayıt ve pratik ekranları ile eski ritim ekranı bunlara örnek. Ana klasördeki son değişiklik alkış ekranına bir kopya daha ekledi.
- Neden önemli: mikrofonlu perde ve alkış doğruluğu cihazda doğrulanmadı. Oturum kategorisi, rota ve kesinti davranışı ekrandan ekrana değişirse cihaz testindeki bir hatanın kaynağı bulunamaz.
- Hedef: `domain/audio` altında tek bir `AudioSessionPort`, `infrastructure` altında tek bir uyarlayıcı. Kategori, Bluetooth politikası, rota ve kesinti olaylarını bu ikisi yönetir. Ekran ve kontrolcüler yalnız olay akışına abone olur. Egzersizin arka plana geçme ve kesinti politikası (turu durdur, puan üretme, "Tekrar dene") R3'teki iskeletin kontrolcü tarafına girer; her ekran kendi kopyasını yazmaz. Yeni paket gerekmez.
- Geçiş: önce bugünkü davranışı sabitleyen sahte oturum testleri, sonra motor motor taşıma. Bluetooth politikasının seçimi ve sonuç **gerçek cihazda** doğrulanmalı **[C]**.
- Boyut M, risk orta. R3'ten önce ya da onunla birlikte yapılmalı. Cihaz günü listesine eklenmeli.
- **Durum (18.12 akşam): ortak oturum yapıldı, politika değişmedi.**
  - `domain/audio/audio_session_port.dart` (port) ve `infrastructure/audio/platform_audio_session.dart` (tek uyarlayıcı) eklendi.
  - Alıştırma motoru, koro kayıt motoru, ısınma ekranı ve nabız ekranının rota sorgusu porta taşındı. Isınma ekranı portu `TrainerScope.audioSession` üzerinden alıyor.
  - Olayların davranışı korundu. Alıştırma motoru cihaz değişikliğine yalnız cihaz eklenip çıkınca tepki veriyor; koro motoru ve ısınma her bildirime tepki veriyor.
  - Yeni testler: ısınmada üç olay türü, port yokken ve port açılamazken. Ayrıca eklentiyi yalnız izinli dosyaların içe aktarmasını sınayan koruma testi var.
  - Kategori ve Bluetooth (HFP) farkı bilerek bırakıldı. Tekleştirme cihaz ölçümünden sonra yapılacak (`AUDIO_TESTING.md`) **[C]**.
  - Ekranların kendi yaşam döngüsü kodu henüz ortak iskelete alınmadı; bu iş R3'ün parçası.

**Güncellenmiş sıra:**
1. R1 + R11 (kayıt güvencesi ve eksiksiz silme)
2. R2
3. R12 + R3 (ses oturumu ve iskelet)
4. R4
5. R5
6. R6
7. R7
8. R8
9. R9
10. R10 (dokunulan dosyada)

**Hâlâ ölçülmeyenler:**
- çalışma zamanı davranışı ve cihazda ses rotası
- gerçek `ear_trainer.json` boyutu
- test kapsamı (coverage)
- analyzer düzeyinde ölü semboller (önceki sayım ad eşleşmesiyle yapıldı)
- sunucu tarafı silme
- uygulama boyutu

Kanıt arşivi: `docs/product/astra-kanit/` (önceden `/tmp` altındaydı).


---

## 7. Üç tasarım yönü

![Üç yön, açık tema, aynı altı ekran](../../design-exports/astra-yonler/karsilastirma.png)

Her yön için açık ve koyu pano: [A](../../design-exports/astra-yonler/A/pano.png) · [B](../../design-exports/astra-yonler/B/pano.png) · [C](../../design-exports/astra-yonler/C/pano.png). Tek tek ekranlar `design-exports/astra-yonler/<A|B|C>/<n>-<ekran>[-koyu].png`. Bugünkü hâl: `design-exports/astra-yonler/once/`.

**Nasıl çizildi.** Gerçek Flutter widget'ları, uygulamanın kendi fontlarıyla, 390 × 844 telefonda (`test/astra/astra_directions_test.dart`; prototip kodu `test/astra/`, `lib/`'den hiçbir şey onu import etmiyor). Üç yön de **aynı içeriği** çizer (`test/astra/astra_scene.dart`): programın kendi verisi (`programmeLevels`, Seviye 1 adımları, dinleme sorusunun cümlesi, ilk alkış ritmi "Dört dörtlük, 80 BPM") ve tek bir örnek senaryo: sınav hedefli yeni öğrencinin ikinci günü; dün ilk ders 7/8, bugün aynı adımın ikinci günü, 4. soruda yanlış, sonuç yine 7/8 ve adım tamam. Bu senaryo öğrenci verisi değildir; alkıştaki iki "duyulan" alkış ve söyleme ekranındaki "30 sent pes" örnek gösterimdir ve ekranda öyle yazar. Her yön 320 px + 2× yazıda da çizildi: **üçünde de 0 taşma**. Prototipler yalnız Türkçe; İngilizce uygulama sırasında eklenecek.

**Üçünde de korunanlar (verilmiş kararlar):** kart destesi, alt bardaki ortadaki oynat, kuş (ekranda en çok bir; soru ekranında ve doğru cevapta yok), puansız ve isteğe bağlı Söyle, 6 paket / 17 seviye, iki gün kuralı. Hiçbiri sessizce değiştirilmedi. Üçünde de yeni olanlar: Egzersizler'de "Programım · Serbest çalışma", yüzde yerine gün işaretleri, yanlışta puansız "Doğrusu / Seçtiğin" karşılaştırması, sonuçta ikinci günün ve sıradaki adımın söylenmesi, Gelişim'in başında Program kartı, eksenlerde sayı yerine "Ölçülmedi · neden".

### A · Deste (mevcut dili olgunlaştırır)

Gök/beyaz/lacivert, Manrope + Inter, mavi ana eylem kalır. Fikir düzende: Bugün'de deste gerçekten deste (öndeki kart + arkada iki kartın kenarı) ve altında "Bugünün sırası"; her egzersiz aynı iskelet (üstte geri + başlık + tek sayaç ve turuncu segmentler; ortada sahne; altta sabit cevap bölgesi ve tek ana eylem); ilerleme gün noktalarıyla.

- Bugün: ön kart "İki sesin yönünü bul · İkinci gün · ●○ 1/2 gün" ve tek "Başla"; XP merdiveni, meydan okuma, bekleyen içerik ve hatırlatma kartı ilk ekrandan iner.
- Dinleme: bugünkü cam disk ve iki seçenek, yanlışta "Doğrusu: Daha pes" ve iki puansız dinleme düğmesi.
- Alkış: Dinle/Say/Alkışla hapları, örnek ve senin şeridin, mikrofon kartı.
- Kazanç: en düşük geçiş riski, öğrenilmiş görünüm kalır, iş çoğunlukla iskelet ve metin. Bedel: görünüm "iyi yapılmış mavi uygulama" olarak kalır; egzersiz türleri birbirinden büyük ölçüde simge ve metinle ayrılır; kart ile ortadaki oynat aynı işi yapar (verilmiş karar).

### B · Şerit (temayı ve düzeni baştan kurar: zaman ekseni)

Notasyonun yatay ekseni zamandır. Uygulamanın tek çizilen nesnesi **şerit**: ince bir iz, vuruş çizgileri, ses noktaları ve kehribar bir çalma çizgisi. Yeni tema "stüdyo kâğıdı": kâğıt zemin, mürekkep siyahı tek ana eylem (lake piyano gibi), kehribar yalnız zamandaki konum; koyuda kömür zemin ve kâğıt rengi eylem.

- Bugün: "Bugünkü oturum · 9 dk" şeridi süreye orantılı (Ders 4 | Nefes 2 | Ritim 3) ve altında "Günlük hedefin 10 dk; bu oturum 9 dk" tek cümle. Deste: ön kartta egzersizin mini şeridi (iki nota **aynı yükseklikte**, cevabı vermez). Ortadaki oynat oturum halkasını taşır.
- Egzersizler: 17 seviyelik bant; her adımın solunda sesinin tipini gösteren mini şerit (iki nota, dört vuruş, ezgi, mikrofon); sağda iki gün hücresi.
- Dinleme: cevaptan sonra aynı şeritte doğrusu (yeşil, aşağı) ve seçtiğin (mercan halka, yukarı) üst üste; cevaplar uzamsal (tiz üstte, pes altta).
- Alkış: "Örnek" ve "Sen" iki paralel şerit, aynı ızgara, çalma çizgisi 3. vuruşta; sapmalar gerçek ölçekte.
- Sonuç: sekiz maddenin sekiz mini şeridi (gerçek yönler), 4. madde "▶ Karşılaştır".
- Gelişim: program bandı, hafta hücreleri; dört eksen kesikli boş şerit ve gerekçe.
- Kazanç: tek nesne bütün egzersiz türlerine uyuyor (perde, ritim, dikte, ezgi yankısı ve söyleme izi hepsi zamanda akar); "senin / doğrusu" karşılaştırması bütün turlarda aynı yerde ve aynı biçimde; uygulama bir kayıt cihazı gibi hisseder, genel uygulama görünümünden en uzak olan bu. Bedel: tema değişir (renk, yazı ağırlığı, eylem rengi), bütün ekranlar yeniden boyanır; şerit ölçüm grafiği sanılabilir; kehribar ilerleme çubuğu gibi okunabilir; tiz/pes'in dikey çizilmesi eğitimciye sorulmalı **[E]**.

### C · Merdiven (temayı ve düzeni baştan kurar: perde ekseni)

Notasyonun dikey ekseni perdedir. Omurga bir solfej merdiveni: ilerlemek basamak tırmanmak; dinleme sorusunda üst yarı "Daha tiz", alt yarı "Daha pes" büyük cevap alanları; söyleme adımında merdiven puansız bir akort göstergesi. Yeni tema "konservatuvar": fildişi zemin, derin menekşe eylem, başlıklar ve solfej heceleri DM Serif Display (repoda var, bugün hiçbir ekranda kullanılmıyor).

- Bugün: adımlar alttan üste; deste en altta, başparmağın yanında; tepede "Bugün tamam".
- Egzersizler: program merdiveni, Seviye 1 en altta açık, adımlar alttan kontrole doğru.
- Dinleme: iki büyük yarı; yanlışta seçilen yarı mercan, doğru yarı yeşil, ikinci nota basamağına yerleşir.
- Söyleme: hedef "Do · 4. oktav", "Sen" işareti "30 sent pes · doğru oktav", "Puansız · ilerlemeye yazılmaz".
- Kazanç: arayüz tiz/pes kavramını kendisi öğretiyor; söyleme için en güçlü yön; sınav ciddiyeti yazı tipiyle geliyor. Bedel: alttan üste okuma liste alışkanlığına ters; ritim ve dikte merdivene oturmuyor (yatay kalmak zorunda); Egzersizler'de ters sıralı liste kafa karıştırabilir.

### Karşılaştırma ve önerim

| Ölçüt [Y] | A Deste | B Şerit | C Merdiven |
|---|---|---|---|
| Her turda aynı yer ve aynı eylem | iyi | **çok iyi** | iyi (perde turlarında) |
| Hatayı öğretme (seninki/doğrusu) | metin + iki düğme | **aynı şeritte üst üste** | iki yarı + basamak |
| Ritim, alkış, dikte uyumu | orta | **doğal** | zayıf |
| Söyleme uyumu | orta | iyi (iz zamanda) | **çok iyi** |
| Enstrüman hissi, genel görünümden uzaklık | düşük | **yüksek** | yüksek |
| Geçiş riski ve iş miktarı | **en düşük** | yüksek (tema) | yüksek (tema + okuma yönü) |
| Eğitimci onayı gerektiren | — | dikey tiz/pes çizimi | dikey tiz/pes, solfej adları |

**Önerim B · Şerit.** Üç nedenle: (1) Eğitim incelemesinin bir numaralı bulgusu, uygulamanın hatadan öğretmemesi. B'de "doğrusu" ile "seninki" her tür turda aynı şeritte üst üste duruyor; bu, kararın görsel karşılığı. (2) Beş farklı egzersiz düzenini tek bir nesneye indiriyor ve bu nesne ritim, dikte ve söyleme izine de uyuyor; C yalnız perdede, A yalnız düzende bunu sağlıyor. (3) Sesle çalışan bir enstrüman gibi hissettiren, rakiplerin parlak oyun görünümünden ayrışan tek yön bu.

Koşullarım: şerit yalnız gerçekten çalınan ya da cevaplanan şeyi çizer; ölçülmemiş bir şey şeritte veri gibi görünmez; cihazda doğrulanmamış mikrofon sonuçları "örnek/gösterge" etiketini taşır; kehribar yalnız konum için kullanılır. Temayı değiştirmek istemezsen **A**'yı seç: ortak iskelet, gün işaretleri ve karşılaştırma A'da da var, kazancın çoğu yine gelir. C'den alınabilecek tek parça, söyleme adımının basamaklı akort göstergesi; B'nin içine yerleşir.

**Kullanıcı testi önerisi [K]:** aynı 5–6 kişiye (2 aday, 2 kendi öğrenen, 1–2 koro üyesi) üç yönü farklı sırayla göster; "ilk turunu bul", "bu yanlış neden yanlış, dinle", "alkış sırası sende mi?", "adım neden bitmedi?" görevlerinde ilk doğru dokunuşu ve açıklama doğruluğunu karşılaştır. Statik görüntüyle yalnız niyet ölçülür. B daha iyi anlaşılmazsa A.


---

## 8. Etkisi en yüksek 10 iş (Bölüm 2 sırası önerisi)

Her biri tek başına çalışan dilim; her dilimde kalite kapısı, 320/390 × 1/2 × açık/koyu × TR/EN görüntüleri, ekran okuyucu ve hareket azaltma kontrolü, öncesi/sonrası ve commit. Puan, ölçüt ve tolerans hiçbirinde değişmez.

| # | İş | Neden | Bağlı |
|---|---|---|---|
| 1 | **Kayıt güvencesi:** altın belge testi, `version` okuma, yutulan yazma hatası | Her yeniden yapılanmadan önce ilerleme, seri ve sonuçların korunduğunu kanıtlar | R1 |
| 2 | **Ortak temel:** seçilen yönün belirteçleri (renk, yazı, boşluk, köşe; açık + koyu), tek kit, `ExerciseFrame` + `ActionBar` + `PlayControl` + `AnswerTile` + `RoundResultCard` | Beş düzeni bire indirmenin zemini; eski kitin son iki kullanıcısı taşınır | R2, R3 |
| 3 | **İlk ders:** dinleme turu yeni iskelette; yanlışta puansız "seçtiğin → doğrusu"; sonuçta ikinci gün, hatalı madde ve "Sıradaki"; iç dil temizliği | Öğretmeme sorununun ilk ve en görünür yeri | §4.1, §5 #2–3 |
| 4 | **İlk açılış:** fayda ilk karede, 320/2× taşmaları; (karar 4'e göre) ilk ses sorulardan önce | İlk sese 8–9 dokunuş | §4.5 |
| 5 | **Bugün:** mantık kabuktan ayrılır; destenin önünde hep sıradaki; tek süre cümlesi; ikinci plan blokları iner | Ana ekran kalabalık, "Paket adımıyla başla" | R4, §5 #7–8 |
| 6 | **Egzersiz turları:** ritim, alkış, dikte, Söyle ve serbest quiz iskelete; "Deneme sınavı" etiketi, Seviye 15 metni | Kas hafızası; eski tema sarmalayıcısı kalkar | R3, §5 #1, #11, #20 |
| 7 | **Egzersizler:** Programım · Serbest çalışma; eylem simgeleri; gün işaretleri; aralık adları tek kaynak; EN yüzde | Katalog ve deneme sınavı geri gelir, renkler tek anlamlı | R5, §5 #4–6, #14 |
| 8 | **Gelişim:** Program kartı başta; eksenlerde tek "Ölçülmedi · neden" dili | Ana yol ilerlemesi görünür olur | §4.3 |
| 9 | **Profil ve üyelik:** "Test sürümünde satış kapalı"; taslak/bekleyen içerik notları tek yerde | Güven ve dürüst dil | §5 #12, #19 |
| 10 | **Ölçüm ve kanıt (kod dışı işlerle paralel):** ürün olayları (yerel, izinli); cihaz günü listesi; öğretmen dinleme paketi (ilk ders bugünkü / piyanolu / daha yavaş) | D1/D7 bugün ölçülemiyor; cihaz ve eğitimci kapıları açık | R6, ORTAK_PLAN dilim 3 ve 5 |


---

## 9. Vermen gereken kararlar

> **18.12 akşam kararı:** tasarım aynı kalıyor. A/B/C yönlerinin hiçbiri uygulanmayacak. Bundan sonraki işler görünümü değiştirmeyen kod, veri ve gizlilik işleri (R1, R11, R12 ve benzerleri). Aşağıdaki yön ve kapsam maddeleri bu kararla kapandı.

1. **Tasarım yönü:** A Deste · B Şerit (önerim) · C Merdiven.
2. **Bölüm 2 kapsamı:** §8'deki işlerin hangileri. Önerim ilk onayda 1–7; 8–10 aynı onaya da girebilir.
3. **İlk açılışta ses önce mi?** Önerim: iki puansız örnek ilk karede, ad/hedef/düzey ilk geri bildirimden sonra (ORTAK_PLAN karar 3).
4. **"Taslak · eğitimci onayı bekliyor" uyarıları** her ekrandan kalkıp egzersizin "i" sayfasında ve Profil › Hakkında'da tek yerde toplansın mı? Uyarı silinmez, yeri değişir.
5. **Bugün'de program turu sayısı süreye bağlansın mı?** (bugün her sürede 1). Eğitim kararı; ölçüt değişmez.
6. **Ürün olayları nereye?** Şimdilik yerel ve izinli; merkezi gönderim (kendi Supabase'in, onaylı) ayrı izin ve yeni tablo ister.
7. Sonraya bırakılabilir: programa yerleştirme (kontrolleri doğrudan deneme), sıralama kartının ilk turlarda ve reşit olmayanlarda gizlenmesi, sinüsten piyanoya geçiş (öğretmen onayıyla), 2/3/4 ses kayıtlarının zamanı.


---

## 10. Sınırlar

- Uygulama gerçek cihazda veya simülatörde açılmadı. Bütün ekran kanıtları `flutter test` ortamında, sessiz sesle, sahte alkış dinleyicisiyle ve mikrofonsuz çizildi. Perde, alkış, gecikme ve ses kalitesi hakkında hiçbir şey kanıtlamaz.
- Gerçek kullanıcı, eğitimci ya da pilot verisi yok. Süreler uygulamanın kendi kurallarının simülasyonu ve taslak tahminlerdir (`docs/product/astra-kanit/egitim/sim.dart`, `measured_exercise.dart:26-28`).
- Mağaza verisi 18.12.2026'da okunan anlık görüntüdür; arama sırası API sırasıyla yaklaşık gösterilir, telefondaki sıra değildir.
- Tasarım yönleri statik prototiptir: gezinme, ses motoru, ölçüm yok; sayılar örnek senaryodur.
- Hiçbir cihaz, mikrofon, eğitimci veya insan kapısı bu çalışmayla geçilmiş sayılmaz.
