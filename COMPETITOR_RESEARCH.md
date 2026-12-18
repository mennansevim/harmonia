# Resonia — 10 rakip ve ürün çıkarımları

## 2026-12-18 güncellemesi

**Tür:** masa başı mağaza verisi taraması · **Tarih:** 2026-12-18 · **Kod değişikliği:** yok.
Uygulamalar kurulmadı/denenmedi. **[D]** = mağazadan veya mağaza API'sinden o gün
okunan değer (kaynak satırda). **[Y]** = bizim yorumumuz/çıkarımımız. Ham veri
repoda değil, `/tmp/astra-market/` altında (JSON/HTML); rakip metni, görseli
veya sesi repoya kopyalanmadı. Üçüncü taraf gelir/indirme tahmini toplanmadı.

**Kaynaklar (hepsi 2026-12-18):**
- iTunes Lookup API: `https://itunes.apple.com/lookup?id=<ID>&country=tr|us`
  (puan, puan sayısı, fiyat, sürüm, tarih, tür, dil kodları).
- App Store sayfası: `https://apps.apple.com/tr|us/app/id<ID>` (uygulama içi
  satın alma listesi, dil listesi, yaş, varsa "Chart" rozeti).
- iTunes Search API: `https://itunes.apple.com/search?term=<terim>&country=tr&entity=software&limit=25`.
- Google Play: `https://play.google.com/store/apps/details?id=<paket>&hl=tr&gl=TR`
  ve `https://play.google.com/store/search?q=<terim>&c=apps&hl=tr&gl=TR`.
- Yorum RSS: `https://itunes.apple.com/tr|us/rss/customerreviews/page=1..3/id=<ID>/sortby=mostrecent/json|xml`.

### Özet

1. **[D] Türkiye'de Türkçe konservatuvar/BİLSEM/GSL hazırlık uygulamaları artık
   çok.** App Store TR'de en az 10 doğrudan rakip var (ör. KulakApp, Müzik Dersim,
   Akoria, Müzik Prova, Müzik 101, Ear Training for Auditions, Train Ear Bilsem
   Müzik, Duy, Solfexa, Bilsem Müzik). Google Play'de bunlara ek olarak Roj Music'in
   "Konservatuvara Hazırlık" uygulaması var. Çoğu 2026'da yayımlandı. Hepsinin puan
   sayısı küçük (App Store TR'de en fazla 18). Bu yüzden önceki belgelerdeki
   "Türkçe konservatuvar uygulaması bulunamadı" iddiası yanlış (aşağıda listelendi).
2. **[D] Birkaç yerel rakip Vocalart'ın ana vaatlerini mağaza metninde zaten
   söylüyor.** Örnekler: hatayı sent/milisaniye olarak göstermek, oktavdan bağımsız
   puanlama, 1–4 sesi tek tek söyleme, dikte ve öğretmen ödevi.
3. **[D] Rakip yorumlarındaki en sık şikâyet ödeme duvarı.** Simply Sing'in ≤3★
   yorumlarında TR'de 53/68, US'de 78/104. Bunu "doğru söyledim/çaldım ama yanlış
   dedi" (algılama), fiyat, beklenmedik ücret/iptal ve çökme izliyor.
4. **[Y] ASO:** "konservatuvar hazırlık" (TR'de yalnız 2 sonuç), "kulak eğitimi",
   "müzik teorisi", "ses aralığı", "ses eğitimi" ve "şan" aramalarında ilk 10'daki
   uygulamaların puan sayısı düşük. Bu yüzden ilk 3 gerçekçi görünüyor.
   "ear training" ve "solfege" aramalarını yerleşik global uygulamalar tutuyor.
5. **[Y] Fiyat:** Vocalart'ın hedef fiyatı aylık ₺99 / yıllık ₺599,99 (ADR-043).
   Müzik Dersim aynı yıllık fiyatı ve daha düşük bir aylık fiyatı (₺79,99) mağazada
   listeliyor. Bu yüzden "orta fiyat bandı boş" iddiası artık geçerli değil.

### 1. Ana rakipler — App Store (TR ve US)

[D] Kaynak: iTunes Lookup API (country=tr/us) ve App Store sayfaları, 2026-12-18.
Puan = ortalama / puan sayısı. Uygulama içi satın almalar (IAP) mağaza sayfasında
**en fazla 10 kalem** olarak gösteriliyor, bu yüzden liste eksik olabilir. "Sıra"
ancak sayfada "Chart" rozeti varsa yazıldı. Rozet yoksa uygulama o kategorinin
listesinde görünmüyor ya da sayfa sırayı göstermiyor demektir. Bütün uygulamaların
indirmesi ücretsiz.

| Uygulama (App Store ID) | TR puan / sayı | US puan / sayı | TR IAP (₺) | US IAP ($) | Türkçe | Son sürüm · tarih | Kategori · sıra | Yaş |
|---|---|---|---|---|---|---|---|---|
| Duolingo (570060128); Music kursu ana uygulamada | 4,72 / 523.141 | 4,72 / 5.700.842 | Super ₺139,99–1.209,99; Aile ₺1.439,99 | Super 9,99–119,99; elmas 0,99–19,99 | Var | 7.152.1 · 2026-12-17 | Eğitim · TR #3, US #1 | 4+, reklam içerir |
| EarMaster (1105030163) | 4,78 / 41 | 4,57 / 434 | ₺499,99–1.999,99 (Beginner's Course ₺499,99; Solfege Fundamentals ₺599,99; Vocal Trainer ₺999,99; Melodia, RCM Voice, UK Grades ₺1.999,99) | 1,99–14,99 | Var | 7.10.2 · 2026-10-20 | Müzik · rozet yok | 4+ |
| Simply Sing (1592900217) | 4,46 / 2.497 | 4,67 / 511.386 | Premium ₺149,99–3.499,99 (8 kalem) | 4,99–89,99 | Yok (yalnız İngilizce) | 3.3.2 · 2026-12-15 | Müzik · TR #15, US #16 | 4+ |
| Yousician (959883039) | 4,65 / 2.054 | 4,61 / 139.924 | One Instrument ₺17,99–329,99; Premium+ haftalık ₺33,99, aylık ₺279,99, 3 ay ₺549,99, yıllık ₺629,99–1.299,99 | One Instrument 19,99/ay–119,99/yıl; Premium+ 29,99/ay–179,99/yıl | Yok | 5.45.1 · 2026-12-09 | Eğitim · US #157, TR rozet yok | 4+, reklam içerir |
| Perfect Ear (1440768353) | 4,70 / 123 | 4,69 / 1.965 | Paketler ₺59,99; Full Exercise Pack ₺299,99; Premium ₺999,99; "Christmas Sale" ₺599,99 | 0,99–14,99 | Yok | 3.0.9 · 2026-11-12 | Eğitim · rozet yok | 4+ |
| Complete Ear Trainer (1012455471) | 5,0 / 10 | 4,73 / 203 | Full Version ₺199,99; bulut ₺14,99 / ₺199,99 | 6,99; bulut 0,99 / 9,99 | Yok | 2.9.11 · 2026-11-20 | Müzik · rozet yok | 4+ |
| Functional Ear Trainer (1088761926)¹ | 4,86 / 81 | 4,88 / 3.909 | Plus ₺1.299,99 | 19,99 | Yok | 3.32.15 · 2026-09-02 | Müzik · rozet yok | 4+ |
| Singing Carrots AI Vocal Coach (6776270059)² | – / 0 | 3,08 / 13 | IAP listelenmemiş | IAP listelenmemiş | Yok | 1.4.0 · 2026-12-10 (ilk yayın 2026-06-17) | Eğitim · rozet yok | 13+ |
| Sing Sharp (772052329) | 4,51 / 151 | 4,33 / 13.839 | Üyelik 1 ay ₺999,99; 3 ay ₺399,99 / ₺899,99; 6 ay ₺499,99 / ₺1.299,99; 1 yıl ₺1.999,99 / ₺2.299,99; egzersiz paketi ₺59,99 | 19,99/ay; 39,99/3 ay; 29,99–99,99/yıl; reklam kaldırma 2,99 | Var (63 dil listesinde) | 15.2 · 2026-08-31 | Müzik · rozet yok | 4+, reklam içerir |
| Modalissimo (6766067876) | – / 0 | 5,0 / 1 | ₺399,99/ay; ₺1.199,99/yıl; ₺1.999,99 ömür boyu | 6,99/ay; 22,99/yıl; 34,99 ömür boyu | Yok | 1.2.32 · 2026-12-10 | Eğitim · rozet yok | 4+ |
| VocalCentric (6739209305), koro | – / 0 | – / 0 | Kişisel ₺109,00/ay; yıllık ₺1.069,99; 10–100 koltuk ₺1.999,99–19.999,99; "Premium Choir 35" ₺7.999,99 | Koltuk 39,99–339,99; yıllık 99,99 | Yok | 1.66.0 · 2026-12-13 | Müzik · rozet yok | 13+ |

¹ [D] iOS geliştiricisi Serhii Korchan, Android geliştiricisi Kaizen9 Apps.
Yöntemin sahibi miles.be bu iki mobil sürüme bağlantı veriyor
([miles.be](https://www.miles.be/software/ear-training-on-your-iphone-ipad-and-android/)).
² [D] Mağaza açıklamasına göre "üyeler için eşlik uygulaması"; hesap
singingcarrots.com'da açılıyor. Abonelik fiyatı mağazada görünmüyor.

**Google Play (hl=tr, gl=TR)** [D]. Puan sayısı sayfadaki yapılandırılmış veriden
(JSON-LD) alındı. Play'in gösterdiği puan ülkeye/cihaza göre değişebilir.

| Uygulama (paket) | Puan / sayı | İndirme | IAP aralığı ("öğe başına") | Son güncelleme |
|---|---|---|---|---|
| Duolingo (com.duolingo) | 4,77 / 52.828.054 | 1.000.000.000+ | ₺7,39–3.599,99 | 15 Ara 2026 |
| EarMaster (com.earmaster.android) | 4,72 / 1.560 | 100.000+ | ₺50,99–1.189,99 | 19 Eki 2026 |
| Simply Sing (com.hellosimply.simplysingdroid) | 3,92 / 296.859 | 10.000.000+ | ₺289,99–3.679,99 | 29 Eyl 2026 |
| Yousician (com.yousician.yousician) | 4,54 / 528.369 | 50.000.000+ | ₺26,99–1.299,99 | 16 Ara 2026 |
| Perfect Ear (com.evilduck.musiciankit) | 4,65 / 86.561 | 5.000.000+ | ₺28,99–599,99 | 10 Ara 2026 |
| Complete Ear Trainer (com.binaryguilt.completeeartrainer) | 4,67 / 7.229 | 1.000.000+ | ₺19,99–199,99 | 19 Kas 2026 |
| Functional Ear Trainer (com.kaizen9.fet.android) | 4,79 / 23.245 | 1.000.000+ | ₺19,99–839,99 | 6 Ara 2026 |
| Sing Sharp (com.harmonynetwork.singsharp; TR başlığı "Şarkı Söylemeyi Öğrenin") | 4,57 / 87.701 | 1.000.000+ | ₺2,77–2.049,99 | 9 Eyl 2026 |
| Singing Carrots AI Vocal Coach (com.singingcarrots.vocalcoach) | puan yok | 5.000+ | gösterilmiyor | 10 Ara 2026 |

[D] Duolingo'nun Play TR kısa açıklamasında "… Satranç, Matematik, Müzik ve daha
fazlasını öğren." yazıyor. App Store açıklamasında da Music kursu ekran klavyesiyle
nota okuma ve şarkı çalma olarak geçiyor. Music kursunun Türkçe arayüzle açılıp
açılmadığı **doğrulanamadı**.

### 2. Türkiye'deki yerel ve Türkçe rakipler (yeni)

[D] Kaynaklar: iTunes Lookup API (country=tr), App Store TR sayfaları ve Google Play
(hl=tr, gl=TR), 2026-12-18. "Odak" sütunu mağaza açıklamasının kendi cümlemizle
özeti. Uygulamalar denenmedi; bu yüzden iddiaların doğru olup olmadığı bilinmiyor.

| Uygulama (App Store ID) | Geliştirici | İlk yayın → son sürüm | TR puan / sayı | TR IAP | Google Play | Odak (açıklamadan) |
|---|---|---|---|---|---|---|
| Ear Training for Auditions (6814007853) | KUZEY VIP PROMOSYON BİLİŞİM | 2026-09-23 → 2026-10-17 | – / 0 | ₺49,99/ay | Aramada bulunamadı | Müzik lisesi/konservatuvar 1. aşama: tek ses, aralık, akor, ezgi ve ritim belleği; 70 konu; hatayı sent ve ms olarak gösteriyor; perde izi hedef bandının üstünde; 3 seviye, 15 ünite; 22 dil, Türkçe dahil |
| KulakApp (6761266705) | Melih Zengin (Play: Zengin Medya) | 2026-04-07 → 2026-12-09 | 4,0 / 15 | Premium ₺299,99/ay, ₺1.499,99/yıl | com.codefastapp.kulak: 4,74 / 32; 1.000+; ₺299,99–1.499,99 | Konservatuvar, GSL ve müzik öğretmenliği sınavları; 480 soru; 1–4 sesi "na" ile söyleme, mikrofonla anlık yakınlık; reklam içeriyor |
| Müzik Dersim (6761864079) | Ertunç İlbeyli | 2026-04-28 → 2026-12-11 | 4,82 / 17 | Aylık ₺79,99; 6 ay ₺390,00; yıllık ₺599,99; 2–3 öğrenci paketleri ₺139,99–1.429,99; 50 öğrencilik kurum ₺2.500,00 | com.muzikegitim.app: puan yok; 500+; ₺79,99–10.000,00 | 1–4 ses, aralık, akor; ses ve ezgi tekrarı mikrofonla puanlı; ritim tekrarı; tek ve iki sesli dikte; öğretmen ödev verip takip ediyor |
| Akoria (6754243945) | Recep Kaan Çağlar (Play: Kaan Çağlar) | 2026-01-19 → 2026-12-12 | 4,35 / 17 | 30 gün ₺149,99; 90 gün ₺349,99; 180 gün ₺599,99; sınırsız ₺999,99 | com.akoria: 4,56 / 9; 1.000+; ₺149,99–999,99. Aynı geliştiricinin "Earmonia" uygulaması: 100+; ₺69,99–499,99 | Tek sesten dört sesli akora kadar ses tekrarı ve perde geri bildirimi; aralık, akor ve septakor tanıma; öğretmenle kullanım |
| Müzik Prova (6793330523) | Melih Hakan Pektaş | 2026-11-01 → 2026-11-11 | 5,0 / 1 | ₺199,99/ay; ₺499,99/3 ay; ₺1.499,99/yıl | com.melihhakanpektas.muzikprova: 100+; ₺199,99–1.499,99 | BİLSEM, GSL, müzik öğretmenliği ve konservatuvar sınavlarının biçimi; sent/ms açıklaması; "oktavdan bağımsız puanlama". Aynı geliştiricinin Play'de "Nota Okuma Eğitmeni" uygulaması da var |
| Müzik 101 (6819754452) | Mehmet Çakır (Play: MC Stud.io) | 2026-11-03 → 2026-11-21 | 5,0 / 2 | Listelenmemiş | com.mcstudio.muzik101: 100+; IAP yok | Bilsem, konservatuvar ve GSL; 8 çalışma türü, 3 seviye; deneme sınavı; oyun ve yarışma; "Yetkinlik Radarı"; ezgi tekrarında perde ve ritim ayrı puanlanıyor |
| Train Ear Bilsem Müzik (6781029329) | Burak Sarıca | 2026-11-24 → 2026-11-29 | 5,0 / 1 | Tam sürüm ₺149,99 (3 gün deneme) | Aramada bulunamadı | Ezgi, ritim ve 1–3 sesi mırıldanarak tekrar; mikrofonla anlık geri bildirim; her seferinde yeni üretilen ezgi |
| Duy (6804042622) | Eylül Şirin (Play: Niris Labs) | 2026-09-10 → 2026-11-24 | 5,0 / 3 | Pro ₺199,99/ay, ₺1.499,99/yıl; Metronom Pro ₺99,99 | com.duyapp.mobile: 50+; ₺99,99–1.499,99 | 70'ten fazla teori dersi; ses, ezgi ve ritim tekrarı (ses ve ritim puanı ayrı); Pro'da dikte ve deşifre; yalnız Türkçe |
| Solfexa (6785537671) | ALKAMANAS Bilişim | 2026-08-19 | 5,0 / 3 | Premium ₺1.999,99/ay, ₺19.999,99/yıl; Pro ₺2.499,99 / ₺24.999,99 (mağazada böyle) | com.solfexa.app: 50+; ₺1.999,99–24.549,99 | Kulak, solfej, bona, ritim ve teori; öğretmen, veli ve kurum hesapları; seri ve günlük hedef |
| Bilsem Müzik (6447810675) | Serhad Eke | 2023-04-19 → 2026-12-17 | 3,61 / 18 | Tam sürüm ₺299,99 (tek seferlik) | com.bilsemmuziksinavi: 3,26 / 81; 5.000+; ₺27,99–299,00 | Bilsem müzik sınavı biçimi; günde 5 soru ücretsiz |
| Musical Ear Training & Test (882702108) | Yaşar Bozdağ | 2014-06-04 → 2019-01-03 | 4,15 / 81 | Yok | – | Çalınan sesi sesle veya çalgıyla tekrar edip puan alma; 2019'dan beri güncellenmemiş |
| Yalnız Play'de | Roj Music; Türker Aktaş; Akınol Bilişim | – | – | – | "Konservatuvara Hazırlık" (app.konservatuvarahazrlk.android): 4,91 / 54; 1.000+; IAP yok. Pro sürümü: 10+; ₺99,99–399,99 · "Kulak Eğitimi — Yetenek Sınavı" (com.caliptic.perde): 10+; ₺57,99 · "BİLSEM Müzik Sınavı Hazırlık" (com.mobilhaber.bilsem): 500+; IAP yok | Konservatuvar, yetenek sınavı ve BİLSEM hazırlığı |

[D] Yakın kategorilerdeki Türkçe uygulamalar:
- **Korio** (6798276199, Pm Bilişim; 2026-09-28 → 2026-12-13; 5,0 / 7; IAP yok;
  Türkçe dahil 4 dil): koro uygulaması. Partisyon sesi ve nota birlikte; prova
  takvimi, QR ile yoklama, sahne planı.
- **Koro Yıldızı** (App Store 6822254052; FUTURECODE Teknoloji; 2026-11-03,
  sürüm 1.0; 0 puan; IAP listelenmemiş; Türkçe dahil 5 dil. Play:
  tr.com.futurecode.koroyildizi, 10+ indirme): koristin kendi partisini evde
  çalışması için. Partiyi ayrı dinleme, diğer seslerle birlikte söyleme,
  mikrofonla anlık perde izleme, ölçü ölçü puan. Şef kodu/QR ile koroya katılma,
  ödev, prova takvimi; MusicXML/PDF yükleme. Vocalart'ın koro alıştırma fikrine
  en yakın yerel ürün.
- Play'de ayrıca "Koro: Konser Eşlikçisi" (com.nextapps.koro; 5+; ₺79,99) ve
  "Koro" (com.karegraf.koro; koro yoklama; 1+) var.
- **Lalami** (6833916042, Uğur Uçar; 2026-11-20 → 2026-12-17; 5,0 / 1;
  ₺129,99/hafta, ₺1.299,99/yıl; Türkçe): şarkı söyleme koçu. Yaklaşık bir dakikada
  aralık ve ses tipi buluyor; canlı perde şeridi; 130'dan fazla ders.
- **Clefstep** (6818256578, Kemal Çetinkaya; 2026-11-27 → 2026-12-16; ₺149,99/ay,
  ₺999,99/yıl, ₺2.499,99 ömür boyu; 29 dil, Türkçe dahil; reklam içeriyor): nota
  okuma, teori ve kulak eğitimi tek yolda.
- **Ritim Ser** (6779242237; TR 4,32 / 50. Play: com.ritimser.app 3,92 / 121;
  10.000+; ₺499,99–2.499,99) ve **Velvele: Türk Müziği Metronomu** (6761484290;
  indirmesi ₺299,99; 4,43 / 7): Türk halk ve sanat müziği usul ritimleri. Biri
  eşlik/ritim kütüphanesi, öbürü usul metronomu.
- **Nota Eğitmeni** (6760197797; 4,88 / 16) ve **TAPS – Kulak Antrenmanı**
  (6796031733; 5,0 / 1; mikrofon kullanmıyor): nota okuma ve işitsel algı alıştırmaları.

### 3. Anahtar kelime görünürlüğü (Türkiye)

[D] App Store sonuçları iTunes Search API'den (country=tr, limit=25), Play sonuçları
Play arama sayfasından (hl=tr, gl=TR), 2026-12-18. **Yaklaşık gösterge:** API'nin
sıralaması App Store'daki gerçek arama sıralamasıyla aynı değil. Gerçek sıralama
başlık, alt başlık, anahtar kelime alanı, indirme ve dönüşüm gibi etkenlere de
bağlı. Play araması konuma veya kişiye göre değişebilir ve arama listesinde puan
sayısı görünmüyor. Arama hacmi bilinmiyor.

| Terim | App Store sonuç sayısı | İlk 10'daki en yüksek puan sayısı | App Store ilk 3 (puan sayısı) | İlk 10'daki yerel rakipler | Rekabet [Y] | İlk 3 gerçekçi mi? [Y] |
|---|---|---|---|---|---|---|
| konservatuvar hazırlık | 2 | 2 | Müzik 101 (2), Müzik Prova (1) | 2 | Çok zayıf. Play'de 1. sırada Roj Music (4,91 / 54) | **Evet.** Hacim düşük olabilir |
| kulak eğitimi | 23 | 39 | Ear Training for Auditions (0), Piano Ear Training (22), KulakApp (15) | Ear Training for Auditions, KulakApp, Müzik Dersim | Puan sayıları düşük, ama 3 doğrudan yerel rakip var. Play'de ilk 4 sonucun hepsi yerel | **Evet**, ifade başlıkta veya anahtar kelimede olursa; çekişmeli |
| müzik teorisi | 25 | 24 | Clefstep (1), Be Maestro (5), Music Theory Lessons (0) | Clefstep, Be Maestro, Nota Eğitmeni | Çok zayıf | **Evet**, ama teori içeriği az olursa niyetle uyuşmaz |
| ses aralığı | 25 | 8.858 (StarMaker, 5. sırada) | Vocal Range Finder (2), Sung (0), Vocal Range Voice Check (0) | – | Zayıf | **Evet** |
| ses eğitimi | 20 | 151 | Sing Sharp (151), Voice Coach (4), Sung (0) | Lalami, Ses Perdesi | Zayıf | **Evet** (2.–3. sıra) |
| şan | 22 | 8.214 (alakasız) | Sung (0), Sing Sharp (151), Learn to Sing (1) | – | Sonuçlar "SAN" ve "SANAYİ" eşleşmeleriyle kirli | **Evet** |
| kulak | 25 | 39 | KulakApp (15), Ear training notes/chords (39), Hearing Aid (28) | KulakApp, TAPS | Alakasız sonuçlar (işitme cihazı, piercing oyunu) | **Evet**, ama arama niyeti karışık |
| koro | 23 | 29.990 (Quizlet, alakasız) | Koro AI (1), Korio (7), KORO (0) | Korio | Alakasız; başlığında "koro" geçen uygulamalar önde | **Evet**, adında "koro" geçmeden zor |
| aralık | 24 | 7 | Üçü de interval zamanlayıcı | – | Alakasız (HIIT zamanlayıcıları) | Kolay ama değeri düşük; aranan şey müzik değil |
| solfej | 25 | 1.068 | Solfa (1.068), Music Notes & Ear Training (13), Notes Teacher (231) | Solfexa (5. sıra) | Orta; 1. sıradaki uygulama güçlü | 2.–3. sıra olası; 1. sıra zor |
| nota okuma | 16 | 40.317 (alakasız oyun) | DoReMi Trainer (43), Solfa (1.068), Read Notes (1) | – | Orta | Olası |
| ritim | 24 | 3.642 | Ritim Ser (50), Metronome ∞ (1.019), Beat Clash (1) | Ritim Ser, BağlamaApp | Metronom uygulamaları güçlü | **Zor** |
| ear training | 21 | 307 | Perfect Ear (123), MyEarTraining (52), Tone (307) | Train Ear Bilsem (9. sıra) | Yerleşik global uygulamalar | **Kısa vadede gerçekçi değil** |
| solfege | 25 | 1.068 | Singalong Solfege (3), Perfect Ear (123), Notes Teacher (231) | – | Yerleşik uygulamalar | Zor/orta |

**[Y] Zayıf rekabet:** "konservatuvar hazırlık" (az sonuç), "aralık", "kulak", "şan"
ve "koro" (alakasız sonuçlar), "müzik teorisi", "ses aralığı" ve "ses eğitimi"
(düşük puan sayısı). Bu terimler kolay görünse de arama hacmi bilinmiyor. "aralık"
ve "koro" aramalarında kullanıcılar büyük olasılıkla başka bir şey arıyor.

<details><summary>İlk 10 sonuç (ham liste, 2026-12-18)</summary>


#### App Store TR — ilk 10 (ad — geliştirici — puan/puan sayısı)

- **"kulak eğitimi"** (23 sonuç): 1. Ear Training for Auditions — KUZEY VIP PROMOSYON BI — –/0 · 2. Piano Ear Training — Learn To Master Ltd — 4,5/22 · 3. KulakApp: Ear Training — Melih Zengin — 4,0/15 · 4. Ear training: notes and chords — Alexey Ovod — 4,2/39 · 5. Ear Training University — Sean Thomas — 5,0/1 · 6. Müzik Dersim: Ear Training — ERTUNC ILBEYLI — 4,8/17 · 7. Ear Trainer by Songsterr — Guitar Tabs LLC — 2,0/1 · 8. Piano Ear Training Pro — Learn To Master Ltd — 5,0/2 · 9. Ear Training Master for Kids — 韧 郭 — 5,0/1 · 10. Onkan - Ear Training Quiz — BYNET CO., LTD. — –/0
- **"solfej"** (25 sonuç): 1. Solfa: learn musical notes. — Alexey Ovod — 4,6/1.068 · 2. Music Notes & Ear Training — JCOM LLC — 4,5/13 · 3. Notes Teacher — Yannis RICHARD — 4,8/231 · 4. Singalong Solfege — YASUHIRO SEKINE — 4,3/3 · 5. Solfexa — ALKAMANAS BILISIM TEKN — 5,0/3 · 6. Ear training: notes and chords — Alexey Ovod — 4,2/39 · 7. Learn to Sing & Voice Training — JCOM LLC — 5,0/1 · 8. Sight Singing Pro - Solfege — Deeryard LLC — 4,9/11 · 9. Read Notes: Sight Reading — minjae Lee — 5,0/1 · 10. Note Trainer: Sight Reading — Matt Jones — –/0
- **"konservatuvar hazırlık"** (2 sonuç): 1. Müzik 101: Sınavlara Hazırlık — Mehmet Cakir — 5,0/2 · 2. Müzik Prova: Music Exam Prep — Melih Hakan Pektas — 5,0/1
- **"ses aralığı"** (25 sonuç): 1. Vocal Range Finder — heekyung moon — 1,0/2 · 2. Sung: Vocal Training & Warm Up — Prioton LLC — –/0 · 3. Vocal Range Voice Check — MIZOU, CO., LTD. — –/0 · 4. Vocal Range Test — Jelmer van Nuss — –/0 · 5. StarMaker-Sing Karaoke Songs — SKYWORK AI PTE LTD — 4,4/8.858 · 6. Sing Whiz-Voice Pitch Analyzer — European apps solution — 5,0/1 · 7. Range Vocal Trainer — Karol Jaworski — –/0 · 8. Tuner T1 — Bijoy Thangaraj — 4,6/940 · 9. Tuner Lite by Piascore — Piascore, Inc. — 4,3/925 · 10. Vocal Range - Pitch Detector — Boris Shestakov — 4,5/8
- **"kulak"** (25 sonuç): 1. KulakApp: Ear Training — Melih Zengin — 4,0/15 · 2. Ear training: notes and chords — Alexey Ovod — 4,2/39 · 3. Hearing Aid・Live Listen・Heared — Kaan Atakan Aray — 4,0/28 · 4. Ear Piercing & Tattoo Games — Shoukat Rahman — –/0 · 5. Super Ear: Sound Amplifier — Cherrysoft limited — 4,2/30 · 6. Onkan - Ear Training Quiz — BYNET CO., LTD. — –/0 · 7. Giant Ear - Tiny Hearing Aid — Yasar Bozdag — 4,3/38 · 8. TAPS - Kulak Antrenmanı — Ahmet Refet YILMAZ — 5,0/1 · 9. Mic2Money — Mic2Money,LLC — –/0 · 10. HearingTestApp (62e395) — Ilkay Ayas — –/0
- **"nota okuma"** (16 sonuç): 1. DoReMi Trainer - FindDoReMi — iDigiFun Inc. — 4,7/43 · 2. Solfa: learn musical notes. — Alexey Ovod — 4,6/1.068 · 3. Read Notes: Sight Reading — minjae Lee — 5,0/1 · 4. Music Tutor (Sight-reading) — Bijoy Thangaraj — 4,6/77 · 5. Rhythm: metronome tempo tutor — Alexey Ovod — 4,5/29 · 6. Metronaut Sheet Music — Antescofo — 4,4/173 · 7. MONOPOLY GO! — Scopely, Inc. — 4,7/40.317 · 8. Kawaii Planet Craft — PANGO GAMES MOBIL UYGU — 4,5/6.777 · 9. Piano: Learn Keyboard & Songs — MWM — 4,6/16.732 · 10. Keynote: Design Presentations — Apple Distribution Int — 4,4/5.721
- **"şan"** (22 sonuç): 1. Sung: Vocal Training & Warm Up — Prioton LLC — –/0 · 2. Sing Sharp - Singing Lessons — Sing Sharp Limited — 4,5/151 · 3. Learn to Sing & Voice Training — JCOM LLC — 5,0/1 · 4. Learn to sing with Vocaberry — Boris Shestakov — –/0 · 5. OK or NOT? Couples & Friends — DMN MOBILYA INSAAT TAA — 3,9/31 · 6. 开嗓练声-学声乐唱歌练习伴奏软件 — Beijing Laiyin Innovat — 5,0/1 · 7. Woody Block : Wooden Puzzle — ADIOS YAZILIM BILISIM  — 4,4/1.405 · 8. İmsakiye: Ramazan 2025 — MAVIAY YAZILIM DONANIM — 4,7/8.214 · 9. VocalTuner - Pitch Training — Kiichi Ito — 4,9/10 · 10. My Contacts Backup Pro — GLOBILE BILISIM BILGIS — 4,7/3.173
- **"ses eğitimi"** (20 sonuç): 1. Sing Sharp - Singing Lessons — Sing Sharp Limited — 4,5/151 · 2. Voice Coach & Vocal Training — APPNOX LTD — 3,5/4 · 3. Sung: Vocal Training & Warm Up — Prioton LLC — –/0 · 4. Lalami: Singing Lessons, Coach — UGUR UCAR — 5,0/1 · 5. Ses Perdesi — Furkan Aktakka — 5,0/1 · 6. Learn to sing with Vocaberry — Boris Shestakov — –/0 · 7. Hafız: Kur'an Ezber — Muhammet VAROL — 5,0/3 · 8. Cadency: Speech Coach — Kampbu Kamp ve Doga Tu — 4,3/125 · 9. Voice Training - Learn to Sing — Learn To Master Ltd — 3,7/14 · 10. PodMind - AI Audio Learning — TOLGA CELIK — 2,8/6
- **"ritim"** (24 sonuç): 1. Ritim Ser — murat erol — 4,3/50 · 2. Metronome ∞ — Panoramic Software Inc — 4,6/1.019 · 3. Beat Clash — MOBIRIX — 5,0/1 · 4. Rhythm: metronome tempo tutor — Alexey Ovod — 4,5/29 · 5. Drum Loops & Metronome — Learn To Master Ltd — 3,9/16 · 6. Metronome - Rhythm & Tap Tempo — Gismart Ltd — 4,1/3.642 · 7. BağlamaApp — UMUT DOGAN — 5,0/7 · 8. Smart Metronome & Tuner — Ihara Products Co., Lt — 4,7/827 · 9. Rhythm Trainer: Rhythm Bench — Francisco Ferreira Pam — –/0 · 10. Rhythm Learning — Jumpei Adachi — 4,7/3
- **"müzik teorisi"** (25 sonuç): 1. Clefstep: Music Theory — kemal cetinkaya — 5,0/1 · 2. Be Maestro — Onur Bıcak — 3,8/5 · 3. Music Theory Lessons — Criston Jackson — –/0 · 4. TONALY: Songs, Scales & Theory — Christian Hengst Danie — 4,4/24 · 5. Music Theory & Ear Training — Charlie Sendrowski — –/0 · 6. Cadence: Guitar Theory — Antoine Pizon — –/0 · 7. Nhạc Lý 247 — HA LONG CROWN TRADE &  — –/0 · 8. Ear Gym: Ear Training & Theory — Francisco Ferreira Pam — –/0 · 9. MusicTT: Learn Music — Jianfeng Wu — 4,7/18 · 10. Nota Eğitmeni: Nota Öğren — Eren AYYILDIZ — 4,9/16
- **"koro"** (23 sonuç): 1. Koro AI - Study Notes & Prep — Koro AI — 5,0/1 · 2. Korio — Pm Bilisim Teknolojile — 5,0/7 · 3. KORO — YAP INTERNATIONAL COMP — –/0 · 4. Koro Voices: Text to speech — Emanuele Delirio — 1,0/1 · 5. Koro Turca — iizisoftware yazilim a — 5,0/8 · 6. Picnic: Supermarket & Recipes — Picnic B.V. — 3,7/39 · 7. Koloro: Presets & HD Enhancer — 亚玲 查 — 4,3/128 · 8. Quizlet: AI-powered flashcards — Quizlet Inc — 4,8/29.990 · 9. Сити Лавка: Доставка фруктов — Mikayil hasanov — 1,0/1 · 10. KoroCRM — Korotek Uluslararasi B — 5,0/1
- **"ear training"** (21 sonuç): 1. Perfect Ear: Music & Rhythm — Crazy Ootka Software A — 4,7/123 · 2. MyEarTraining - Ear Trainer — myrApps s.r.o. — 4,8/52 · 3. Tone - Learn Perfect Pitch! — Coda Labs Incorporated — 4,6/307 · 4. Functional Ear Trainer — Serhii Korchan — 4,9/81 · 5. Ear training: notes and chords — Alexey Ovod — 4,2/39 · 6. Pitch Trainer - Ear Training — Ear & Pitch Training S — 3,8/38 · 7. Sine: Ear Training Games — Ethan Liao — 4,9/14 · 8. Pitch Master - Ear Training — Namu — 5,0/2 · 9. Train Ear Bilsem Müzik — Burak SARICA — 5,0/1 · 10. Ear Training: Aural Practice — YOU SEUNGMIN — –/0
- **"solfege"** (25 sonuç): 1. Singalong Solfege — YASUHIRO SEKINE — 4,3/3 · 2. Perfect Ear: Music & Rhythm — Crazy Ootka Software A — 4,7/123 · 3. Notes Teacher — Yannis RICHARD — 4,8/231 · 4. Sight Singing Pro - Solfege — Deeryard LLC — 4,9/11 · 5. Notaforte: Sight Reading Tutor — Bravenbird — 5,0/5 · 6. Hearing: ear training. Piano. — Alexey Ovod — 4,5/75 · 7. Solfa: learn musical notes. — Alexey Ovod — 4,6/1.068 · 8. Relative - Absolute Solfege Ear Tr — Richard Foo — 5,0/3 · 9. Rhythm: metronome tempo tutor — Alexey Ovod — 4,5/29 · 10. Note Trainer Lite — thoor software AB — 4,6/72
- **"aralık"** (24 sonuç): 1. Chronometer - interval workout — Sergio Musoles Tornado — –/0 · 2. Interval Timer · Tabata & HIIT — jean-baptiste delcros — 5,0/2 · 3. Interval Timer for Tasks — Foobar Creative — 5,0/5 · 4. HIIT Workout: Interval Timer — SHPAVDA, TOO — 5,0/6 · 5. Interval Timer Sec+Sec — SHIGETO TAKAGI — 5,0/3 · 6. Intervals: ear training tutor — Dmitry Zaika — 5,0/7 · 7. Interval Timer for HIIT / Cero — Flawless Studio LLC — 5,0/3 · 8. Interval Timer Alarm — SHIGETO TAKAGI — 5,0/1 · 9. Interval Timer: HIIT Workouts. — Lori Nguyen — 5,0/1 · 10. Kronset: Interval Timer — Ibrahim KAYA — 5,0/2

#### Google Play TR — ilk 10 (ad — geliştirici — puan; arama listesinde puan sayısı gösterilmiyor)

- **"kulak eğitimi"**: 1. KulakApp: Müzik Kulağı Eğitimi — Zengin Medya — 4,7 · 2. Kulak Eğitimi — Yetenek Sınavı — Türker Aktaş — – · 3. Earmonia: Kulak Eğitimi — Kaan Çağlar — – · 4. Müzik Dersim: Kulak Eğitimi — Ertunç İlbeyli — – · 5. Müzik Kulağı Eğitimi: Ear Gym — Francisco Pampulha — 4,7 · 6. Perfect Ear: Music & Rhythm — Crazy Ootka Software A — 4,7 · 7. ChordProg Kulak Eğiticisi — DevDa AS — – · 8. Müzik Teorisi ve Kulak Eğitimi — Quiz Tarot — – · 9. Functional Ear Trainer — Kaizen9 Apps — 4,8 · 10. Complete Ear Trainer — Binary Guilt Software — 4,7
- **"solfej"**: 1. Solfa: Müzik Notaları. — Alexey Ovod — 4,5 · 2. Sight Singing Pro - Solfege — Deeryard LLC — 4,5 · 3. 852Hz: Solfeggio ve Binaural — CEY Studio — 4,8 · 4. Solfeggio Frequencies — Clement Ochieng — – · 5. Solfejo: Leia partituras — Tuxon — – · 6. ChordIQ: Nota öğren — Songtive — 3,7 · 7. Solfege Practice — Xell — – · 8. Solfeador - Music reading — Hoardings Inc. — 4,1 · 9. Nota Okuma Oyunu — MinLeeJae — 4,9 · 10. Solfege.de — Ralf Peters — –
- **"konservatuvar hazırlık"**: 1. Konservatuvara Hazırlık — Roj Music — 4,9 · 2. Konservatuvara Hazırlık Pro — Roj Music — – · 3. Mentor: YKS Sosyal — MSAC — 4,4 · 4. Hedefle: YKS TYT AYT Hazırlık — Mebiasoft — – · 5. Cep Dershanesi: YKS TYT AYT — antiteam — 4,5 · 6. Hazırlan – TUS Hazırlık — Abdurrezak Efe — 3,2 · 7. SPLPrep — SPL Prep — 4,5 · 8. Çalışma Programı & Pomodoro — OnayTech — 4,4 · 9. Müzik 101: Sınavlara Hazırlık — MC Stud.io — – · 10. Bobo - YKS Hazırlık — Efe Çalış — 4,7
- **"ses aralığı"**: 1. Vokal Aralığı Vocaberry — boris-dev — 4,1 · 2. Moises: Müzisyen Uyg — Moises Systems — 4,5 · 3. Nail the Pitch - Vocal Monitor — Autumn Rock Software D — 4,2 · 4. SUS4 Ses Aralığı: Şan Testi — 4ChordsStudios — – · 5. Dolby On: Record Audio & Music — Dolby Laboratories Inc — 3,9 · 6. Ses Kaydedici ve Sesli Notlar — Dairy App & Notes & Au — 4,6 · 7. Voloco: Vokal Kayıt Stüdyosu — Resonant Cavity Inc. — 4,0 · 8. Ses Yükseltici — Google LLC — 3,7 · 9. Vocal Remover - Musiclab — EaseUS — 4,1 · 10. Perfect Ear: Music & Rhythm — Crazy Ootka Software A — 4,7
- **"kulak"**: 1. KulakApp: Müzik Kulağı Eğitimi — Zengin Medya — 4,7 · 2. ChordProg Kulak Eğiticisi — DevDa AS — – · 3. Kulak Ver — T.C. Cumhurbaşkanlığı  — – · 4. earpick — 智能生活 — 3,5 · 5. Functional Ear Trainer — Kaizen9 Apps — 4,8 · 6. piyano kulak eğitimi pro — Learn To Master — – · 7. Perfect Ear: Music & Rhythm — Crazy Ootka Software A — 4,7 · 8. Earmonia: Kulak Eğitimi — Kaan Çağlar — – · 9. Müzik Dersim: Kulak Eğitimi — Ertunç İlbeyli — – · 10. SUS4 Ear Daily: Kulak Eğitimi — 4ChordsStudios — –
- **"nota okuma"**: 1. Nota Okuma Oyunu — MinLeeJae — 4,9 · 2. Simply Read Notes — Fredo Games — 3,6 · 3. Nota Okuma Eğitmeni — Melih Hakan Pektaş — 4,7 · 4. Complete Music Reading Trainer — Binary Guilt Software — 4,8 · 5. NoteRider – Nota okuma öğrenme — UrionSoft — – · 6. Nota Oyunları Okuma / Deşifre — Oğuzhan Abalı — – · 7. Solfa: Müzik Notaları. — Alexey Ovod — 4,5 · 8. Nota Oku Öğren — Atakan ARSLAN — 3,8 · 9. Sight Reader: Nota Okuma — td.ai — – · 10. Music Notes - Sight Reading — BobGuitar808 — –
- **"şan"**: 1. Şarkı Söylemeyi Öğrenin — Music Education- Learn — 4,6 · 2. Snapchat — Snap Inc — 4,2 · 3. Instagram — Instagram — 4,2 · 4. X (Eski Twitter) — X Corp. — 4,6 · 5. Life360: Canlı Konum Paylaşımı — Life360 — 4,8 · 6. Strava: Koş, Sür, Yürü — Strava Inc. — 3,6 · 7. Grand Theft Auto: San Andreas — Rockstar Games — 4,5 · 8. ClassDojo: Sınıf ve Ev — ClassDojo — 4,6 · 9. Dropbox: Files & Cloud Storage — Dropbox, Inc. — 4,2 · 10. Webex — Cisco Systems, Inc. — 4,3
- **"ses eğitimi"**: 1. Şarkı Söylemeyi Öğrenin — Music Education- Learn — 4,6 · 2. Vocal Image: Speaking Coach — Vocal Image — 3,5 · 3. Şarkı söyleme: Ses eğitimi — JCOM LLC — – · 4. BoldVoice Amerikan İngilizcesi — BoldVoice — 4,6 · 5. Müzik Kulağı Eğitimi: Ear Gym — Francisco Pampulha — 4,7 · 6. Sonofield Ear Trainer — Sonofield — 4,4 · 7. VocalUp : Vocal Training Coach — dodotdo — 4,5 · 8. Functional Ear Trainer — Kaizen9 Apps — 4,8 · 9. Müzikle dil öğrenin — LingoClip — 4,7 · 10. Perfect Ear: Music & Rhythm — Crazy Ootka Software A — 4,7
- **"ritim"**: 1. Ritim Ser — Ritim Ser — 3,9 · 2. Rhythm Trainer — Demax — 4,2 · 3. Pro Metronome — Yuan Zhou — 4,2 · 4. Ritim ve solfej: Rhythm Bench — Francisco Pampulha — – · 5. Rhythm Hive — DRIMAGE Co., Ltd — 4,1 · 6. Coryvo: Ritim Deşifre — Nitzan Ravhon — – · 7. Complete Rhythm Trainer — Binary Guilt Software — 4,7 · 8. KALPA - Original Rhythm Game — QueseraGames — 2,8 · 9. RhythmBot: Rhythmic Trainer — JP Bouvet Method — – · 10. Metronome Pro - Beat & Tempo — MWM - AI Music and Cre — 4,7
- **"müzik teorisi"**: 1. Müzik Teorisi — arel10 — – · 2. Music Theory Companion — PG App Studio — 4,4 · 3. Müzik Teorisi ve Kulak Eğitimi — Quiz Tarot — – · 4. Music Theory by Justin Guitar — Musopia — – · 5. Müzik Kulağı Eğitimi: Ear Gym — Francisco Pampulha — 4,7 · 6. Music Theory and Ear Training — Nathan Zhao — – · 7. Müzik Teorisi Lab: Akorlar — Coddykit — – · 8. play music theory : Linesong — PFP APP — – · 9. Perfect Ear: Music & Rhythm — Crazy Ootka Software A — 4,7 · 10. ABRSM Music Theory Trainer — ABRSM Publishing Ltd — –
- **"koro"**: 1. Koro — Technical Hub Private  — – · 2. Koro: Konser Eşlikçisi — Next-Apps — – · 3. Koro Yıldızı — FUTURECODE TEKNOLOJİ İ — – · 4. Koro — Karegraf Yazılım — – · 5. Business Koro: Reseller App — Md Abu Talha — – · 6. Korokoro — Xcel Conglomerate — – · 7. KoroAI — KoroWorks — – · 8. cori - Die App für Chöre — cori Tech — – · 9. Koro Dojo: guía y simulador — Mendone — – · 10. Koro Pinball — Tieu Game Creator — –
- **"ear training"**: 1. Perfect Ear: Music & Rhythm — Crazy Ootka Software A — 4,7 · 2. Functional Ear Trainer — Kaizen9 Apps — 4,8 · 3. Müzik Kulağı Eğitimi: Ear Gym — Francisco Pampulha — 4,7 · 4. EarMaster - Ear Training — EarMaster — 4,7 · 5. Complete Ear Trainer — Binary Guilt Software — 4,7 · 6. MyEarTraining - Ear Training — myrApps s.r.o. — 4,9 · 7. Ear Training - ToneSeed — ToneSeed — – · 8. ChordProg Kulak Eğiticisi — DevDa AS — – · 9. Sonofield Ear Trainer — Sonofield — 4,4 · 10. Still Ears: Ear Training — Sokay Audio — –
- **"solfege"**: 1. Sight Singing Pro - Solfege — Deeryard LLC — 4,5 · 2. Solfege Practice — Xell — – · 3. Solfege.de — Ralf Peters — – · 4. Solfa: Müzik Notaları. — Alexey Ovod — 4,5 · 5. Solfeggio Frequencies — Clement Ochieng — – · 6. Solfiano: Solfege Training — AiCodePsyche — – · 7. Solfegio: Ukulele Piano Guitar — Solfeg.io — – · 8. Solfeador - Music reading — Hoardings Inc. — 4,1 · 9. Perfect Ear: Music & Rhythm — Crazy Ootka Software A — 4,7 · 10. EarMaster - Ear Training — EarMaster — 4,7
- **"aralık"**: 1. ARALIK — Arrange Point Studio — – · 2. Honey Timer: Aralık ve Çoklu — Wow Techs — – · 3. Emlakjet: Emlak Ara & İlan Ver — Emlakjet — 4,5 · 4. PembePanjur Evlilik ve Arkadaş — Panjur Bilişim ve Danı — 4,5 · 5. obilet: Otel Uçak Otobüs Araç — obilet.com — 4,5 · 6. Aralık Antrenman Zamanlayıcı — Kynest Studio — – · 7. PokerRank: Ranked Hold'em — PokerRank LLC — – · 8. Gönülden Sevenler Evlilik — Gonulden Sevenler — 4,4 · 9. Aker:Kadın Giyim & Şal & Eşarp — Akerler Tekstil — 4,2 · 10. Interval Calculator & Quiz — HEE GWANG KIM — –

</details>

### 4. Kullanıcı şikâyetleri (App Store yorumları)

[D] Kaynak: App Store yorum RSS'i, en yeniler, sayfa 1–3 (mağaza başına en fazla
150 yorum), 2026-12-18. **Yöntem:** Yalnız ≤3★ yorumlar sayıldı. Her hücre
"temayı içeren ≤3★ yorum sayısı". Önce anahtar kelimeyle (TR ve EN) eşleştirildi,
sonra okunarak elle düzeltildi; hücrelerde ±1–2 hata payı var. Bir yorum birden
çok temaya girebilir. RSS en yeni yorumları verdiği için örneklem, uygulamanın
yorum alma hızına göre farklı tarih aralıklarını kapsıyor.

**Örneklem:**

| Kısaltma | Uygulama · mağaza | Yorum (n) | ≤3★ | Tarih aralığı | Örneklem ort. ★ |
|---|---|---|---|---|---|
| SS-TR | Simply Sing · TR | 89 | 68 | 2022-11 → 2026-12 | 1,98 |
| SS-US | Simply Sing · US | 150 | 104 | 2026-12-05 → 2026-12-16 | 2,52 |
| YO-TR | Yousician · TR | 150 | 59 | 2018-07 → 2026-11 | 3,57 |
| YO-US | Yousician · US | 150 | 90 | 2026-07 → 2026-12 | 2,87 |
| EM-US | EarMaster · US | 90 | 24 | 2016-06 → 2026-09 | 4,04 |
| PE-US | Perfect Ear · US | 145 | 66 | 2019-03 → 2026-11 | 3,43 |
| CET-US | Complete Ear Trainer · US | 39 | 11 | 2016-05 → 2026-10 | 4,05 |
| FET-US | Functional Ear Trainer · US | 150 | 11 | 2024-08 → 2026-12 | 4,71 |
| SSh-US | Sing Sharp · US | 100 | 23 | 2023-08 → 2026-12 | 4,23 |
| SC-US | Singing Carrots · US | 9 | 6 | 2026-07 → 2026-12 | 2,56 |
| Yerel | KulakApp 7, Akoria 8, Bilsem Müzik 10, Müzik Dersim 3, Musical Ear Training & Test 6 (TR) | 34 | 13 | 2018-01 → 2026-12 | – |

[D] Yetersiz örneklemler (tabloya alınmadı): EarMaster TR (13 yorum; 1 tanesi ≤3★),
Perfect Ear TR (15; 3), Complete Ear Trainer TR (1), Functional Ear Trainer TR (13; 0),
Sing Sharp TR (17; 4). Ear Training for Auditions, Singing Carrots TR ve
Modalissimo'nun yorumu yok. Müzik Prova (1), Müzik 101 (2), Duy (1) ve Solfexa
(1) yorumlarının hepsi 5★. Duolingo için TR+US 250 güncel yorumda (2026-12-12 →
2026-12-16) müzikten söz eden 5 yorum var ve hepsi 5★. Bu yüzden Music kursuna
özel şikâyet çıkarılamadı.

| Tema | SS-TR | SS-US | YO-TR | YO-US | EM-US | PE-US | CET-US | FET-US | SSh-US | SC-US | Yerel |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Ücretsiz kısım yok veya çok az, hemen ödeme duvarı | **53** | **78** | 10 | **31** | 0 | 0 | 0 | 2 | 2 | 4 | 0 |
| Reklamda "ücretsiz" denip uygulamada ödeme istenmesi | 10 | 8 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 0 |
| Abonelik/fiyat pahalı, zam | 9 | 15 | 12 | 14 | 2 | 0 | 0 | 2 | 3 | 2 | 0 |
| Beklenmedik ücret, otomatik yenileme, iptal/iade, satın almanın tanınmaması | 3 | 3 | 5 | 11 | 0 | 0 | 1 | 0 | 2 | 1 | 2 |
| Mikrofon/perde/çalma algılama yanlış ("doğru yaptım, yanlış dedi") | 1 | 3 | 4 | **18** | 4 | 8 | 0 | 0 | 2 | 1 | 3 |
| Ses tipi/aralık yanlış (ör. soprano iken mezzo) | 4 | 3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Çökme, donma, hata | 3 | 6 | 6 | 4 | 6 | **48**³ | 3 | 0 | 7 | 1 | 3 |
| Talimat/açıklama yok, "öğretmiyor, sadece test ediyor" | 0 | 2 | 0 | 4 | 2 | 4 | 0 | 1 | 0 | 0 | 0 |
| İçerik/şarkı az ya da kaldırıldı | 4 | 3 | 3 | 8 | 0 | 0 | 0 | 0 | 0 | 0 | 2 |
| Türkçe dil desteği yok | 3 | – | 4 | – | – | – | – | – | – | – | – |
| İlerleme kaydedilmedi, satın alım yeniden istendi | 0 | 0 | 0 | 1 | 0 | 4 | 0 | 0 | 0 | 0 | 1 |
| Zorluk eğrisi çok dik | 0 | 0 | 0 | 1 | 0 | 1 | 2 | 0 | 2 | 0 | 0 |
| Çalınan ses/tını yapay veya kötü | 0 | 0 | 0 | 0 | 0 | 1 | 3 | 0 | 0 | 0 | 1 |
| Tekrarlayıcı/sıkıcı | 1 | 0 | 1 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
| Gecikme (latency) | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | 0 |
| Oktav/harmonik hatası (açıkça yazılmış) | 0 | 0 | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 |
| Uygulama içi reklam rahatsız ediyor | 0 | 0 | 1 | 1 | 0 | 0 | 0 | 0 | 1 | 0 | 0⁴ |

³ [D] Perfect Ear'daki çökme şikâyetlerinin 33'ü 2023 yılında (çoğu Ekim–Aralık).
Tek bir sürüm sorununa işaret ediyor; bugünkü durumu göstermez.
⁴ KulakApp'te 4★ bir yorum "sürekli reklam izlemek" zorunda kalmaktan yakınıyor.
4★ olduğu için sayıya girmedi.

[D] Diğer tekil şikâyetler: Yousician'da akort uyarısıyla tel koptu (US 3, TR 1);
Sing Sharp'ta şarkı alıştırmaları için Apple Music zorunluluğu (US 3); EarMaster'da
yalnız yatay ekran ve VoiceOver erişilebilirliği (birer).

**Kısa alıntılar** (en fazla 10 kelime, [D]):
- Simply Sing TR: "ücretsiz yapabildiğiniz tek şey vocal range ölçümü".
- Yousician US: "play the note perfectly but it won't pick it up".
- EarMaster US: "pitch recognition for lower voices blows". Bir başka yorum,
  harmoniklerin söylenen perde sanıldığını yazıyor (kendi özetimiz).
- Akoria TR: "Doğru verilen çoğu sese yanlış diyor özellikle 3,4 seste".
- Yousician TR: "the app doesn't support Turkish".
- Functional Ear Trainer US: "No explanation of how it works".
- Singing Carrots US: "No demo or trial?".

**En sık tekrar eden 5 şikâyet (rakipler arası):** [D] sayılar yukarıdaki tablodan.
1. **Ödeme duvarı / ücretsiz kısmın yok denecek kadar az olması.** Simply Sing
   (53/68 TR, 78/104 US), Yousician (31/90 US, 10/59 TR), Singing Carrots (4/6),
   Sing Sharp, FET.
2. **Algılama: doğru söylenen ya da çalınan nota yanlış sayılıyor.** Yousician
   (18/90 US), Perfect Ear (8/66), EarMaster (4/24; 3'ü pes/bariton ses), Akoria,
   Simply Sing, Musical Ear Training & Test.
3. **Fiyat yüksek ya da zam yapılmış.** Simply Sing (9 + 15), Yousician (12 + 14),
   Sing Sharp, Singing Carrots, FET, EarMaster.
4. **Beklenmedik ücret, otomatik yenileme, zor iptal.** Yousician (11 US, 5 TR),
   Simply Sing (3 + 3), Sing Sharp, Bilsem Müzik, Singing Carrots.
5. **Çökme/donma.** Perfect Ear (48; 2023 yoğunlaşması), Sing Sharp (7),
   EarMaster (6), Yousician, Simply Sing, Complete Ear Trainer.

Yakın takipte: reklamda "ücretsiz" deyip ödeme istemek (Simply Sing 10 + 8);
Simply Sing'de ses tipinin yanlış çıkması (4 + 3); şarkı kataloğunun daralması
(Yousician US 8). "Tekrarlayıcı", "oktav hatası", "gecikme" ve "akor/aralık sesi
yapay" bu örneklemde seyrek çıktı (her biri en fazla 3).

### 5. Vocalart için fırsatlar [Y]

Bu bölümün tamamı yorumdur. Ölçülmüş bir talep ya da dönüşüm verisi değildir.

1. **Ücretsiz değer ve şeffaf ödeme.** En büyük şikâyet, aralık testinden hemen
   sonra gelen ödeme duvarı. ADR-042'deki "her becerinin ilk basamağı ücretsiz"
   yaklaşımı bu şikâyete karşı doğru yönde. Reklamlarda "ücretsiz" yazılacaksa
   ücretsiz kısım gerçekten kullanılabilir olmalı. Deneme bitmeden hatırlatma
   göstermek ve iptal yolunu açıkça anlatmak, Yousician/Simply'deki fatura
   şikâyetlerinin karşılığı olur.
2. **Algılama güveni gerçek fark olabilir, ama kanıtla.** "Doğru söyledim, yanlış
   dedi" şikâyeti büyük rakiplerde de var (EarMaster pes sesler, Akoria 3–4 ses,
   Perfect Ear söyleme). Vocalart'ın ölçülmeyeni null bırakması, geçersiz ölçüme
   puan vermemesi ve yanlış oktavı başarı saymaması buna denk düşüyor. Ancak Müzik
   Prova ve Ear Training for Auditions sent/ms açıklamasını zaten mağaza metninde
   söylüyor; Müzik Prova ayrıca "oktavdan bağımsız puanlama" diyor. Yani bunu
   metinde yazmak tek başına fark yaratmaz. Fark ancak gerçek cihaz doğruluk kapısıyla gösterilebilir.
   Özellikle pes/bariton erkek sesleri ve 3–4 sesli sıralı söyleme test kümesine
   girmeli.
3. **Türkçe artık tek başına fark değil.** En az 10 Türkçe sınav hazırlık
   uygulaması var. Ama hiçbirinde birikmiş kullanıcı kanıtı yok (2014'ten kalan
   Musical Ear Training & Test dışında App Store TR'de en fazla 18 puan, Play'de
   en fazla 81). Pazarda lider yok. Ayrım için aday alanlar:
   eğitimcinin kendi yazdığı yorum (Plus), koro bağlamı, kayıtlı piyano akorları,
   günlük döngü, ölçüm dürüstlüğü. Hepsi kullanıcı ve eğitimci testiyle
   doğrulanmalı.
4. **Fiyat konumu.** Vocalart'ın ₺99/ay ve ₺599,99/yıl fiyatı yerel bandın alt
   ucunda. Karşılaştırma: Müzik Dersim ₺79,99/ay ve ₺599,99/yıl; Akoria 180 gün
   ₺599,99; Train Ear ₺149,99 ve Bilsem Müzik ₺299,99 tek seferlik; KulakApp, Müzik
   Prova ve Duy ₺1.499,99/yıl. "En ucuz" iddiası kurulamaz. Tek seferlik ödeme
   seçenekleri karşısında aboneliğin değeri anlatılmalı.
5. **ASO.** "konservatuvar hazırlık", "kulak eğitimi", "müzik teorisi", "ses
   aralığı", "ses eğitimi" ve "şan" aramalarında erken bir ilk 3 olası görünüyor.
   "ear training" ve "solfege" için önce puan birikimi gerekiyor. Arama hacmi
   ölçülmeden başlık ve alt başlık kararı verilmemeli.
6. **Koro farkı daraldı.** Korio (Türkçe; koro yönetimi ve partisyon sesi),
   VocalCentric (koro, ödev ve geri bildirim) ve Koro Yıldızı (Türkçe; korist
   partisini diğer seslerle söylüyor, mikrofonla perde izleniyor, şef ödev veriyor)
   var. Koro Yıldızı yeni (2026-11) ve henüz puanı yok. Vocalart'ın koro tarafında
   "partiyi birlikte söyle + ölçüm" artık tek başına fark değil. Fark ölçüm
   dürüstlüğü, kulak eğitimiyle bağ ve eğitimci yorumu gibi alanlarda aranmalı;
   bunlar da kullanıcıyla doğrulanmalı.
7. **Türk müziği.** Usul ritimleri eşlik ve metronom olarak (Ritim Ser, Velvele)
   piyasada var. Aksak ritmi taklit/kulak alıştırması olarak sunan bir uygulama bu
   taramada görülmedi. Ancak uygulamalar denenmediği için bu bir "yok" kanıtı
   değildir.
8. **Duolingo Music izlenmeli.** Music kursu TR mağaza metninde geçiyor ve güncel
   yorumlarda az ama olumlu anılıyor. Türkçe arayüz durumu doğrulanmalı.

### 6. Eskimiş veya düzeltilen iddialar

| Eski iddia (belge) | 2026-12-18 mağaza verisi [D] | Durum |
|---|---|---|
| "Türkçe arayüzlü ve konservatuvar özel yetenek sınavına odaklı bir mağaza uygulaması doğrulanamadı" (bu belge, 3 Kasım). "Türkçe solfej/konservatuvar: doğrulanmış uygulama bulunamadı"; boşluk #1 ve #3 (2026-11-22 rakip analizi) | App Store TR'de en az 10 uygulama var (§2). Akoria 2026-01-19'dan, KulakApp 2026-04-07'den, Müzik Dersim 2026-04-28'den, Bilsem Müzik 2023'ten, Musical Ear Training & Test 2014'ten beri mağazada | **Yanlış.** Bu uygulamaların bir kısmı iddianın yazıldığı tarihte de mağazadaydı |
| Vocalart artıları: "Konservatuvar ve koro: Türkiye sınavı için rakip yok" (2026-11-22) | Aynı uygulamalar; koro için Korio ve Koro Yıldızı | **Yanlış/eskimiş** |
| "EarMaster dışında hiçbirinde Türkçe yok" (2026-11-22, artılar tablosu) | Sing Sharp'ın dil listesinde Türkçe var; Duolingo'da var; Clefstep, Lalami ve yerel rakiplerin hepsinde var | **Eskimiş** |
| "Koro çalışma alanı rakiplerde görülmedi (VocalCentric hariç)" (2026-11-22) | Korio (6798276199): Türkçe koro uygulaması, 2026-09-28'den beri. Koro Yıldızı (6822254052): korist partisi çalışması, 2026-11-03'ten beri | **Eskimiş** |
| "Türk müziği / aksak: taranan hiçbir rakipte 5/8–10/8 yok" (2026-11-22) | Ritim Ser ve Velvele usul ritmi sunuyor (eşlik ve metronom olarak) | **Kısmen eskimiş.** Alıştırma olarak sunan uygulama görülmedi [Y] |
| "Orta fiyat bandı (Türkçe, ₺600/yıl civarı) boş" (2026-11-22) | Müzik Dersim ₺599,99/yıl; Akoria ₺599,99 (180 gün); KulakApp, Müzik Prova ve Duy ₺1.499,99/yıl | **Eskimiş** |
| EarMaster: TR "4,8 / 40", US "~4,6", "Paketler ₺49,99–799,99" (2026-11-22) | TR 4,78 / 41; US 4,57 / 434. App Store TR'de listelenen IAP'ler ₺499,99–1.999,99; Play'de ₺50,99–1.189,99 | **Fiyat aralığı eskimiş** (üst sınır 1.999,99). Puan aynı |
| Simply Sing: "4,5 / 2,3 bin · 4,7 / 171 bin" (2026-11-22) | TR 4,46 / 2.497; US 4,67 / 511.386 | **US puan sayısı yanlış/eskimiş.** Fiyat aralığı (₺149,99–3.499,99) aynı |
| Functional Ear Trainer: "Plus ₺999,99" (2026-11-22) | Plus ₺1.299,99 (US $19,99); TR 4,86 / 81, US 4,88 / 3.909 | **Fiyat eskimiş** |
| Perfect Ear: "Premium ₺799,99"; "mikrofon kısmen (doğrulanmadı)" (2026-11-22) | Premium ₺999,99. Mağaza açıklamasında "Sing it" (perde ve nota söyleme) var; yorumlarda mikrofonla söyleme alıştırmasından söz ediliyor | **Fiyat eskimiş.** Mikrofonla söyleme özelliği açıklamada geçiyor |
| Duolingo: TR "4,7 / 510 bin", Super ₺139,99–1.439,99; "Music Türkçe doğrulanmadı" (2026-11-22) | 4,72 / 523.141; Super ₺139,99–1.209,99, Aile ₺1.439,99. Play TR açıklamasında "Müzik" geçiyor | Güncellendi. Türkçe Music arayüzü **hâlâ doğrulanmadı** |
| Yousician: "Yıllık ₺329,99–1.299,99" (2026-11-22) | Bu aralık hâlâ doğru. Ek olarak haftalık ₺33,99, aylık ₺279,99 ve 3 aylık ₺549,99 var | Eksikti, tamamlandı |
| Modalissimo: "Yeni", US $22,99/yıl, $34,99 ömür boyu (2026-11-22) | Ek olarak $6,99/ay. TR fiyatları ₺399,99 / ₺1.199,99 / ₺1.999,99. TR 0 puan, US 5,0 / 1 | Doğru, tamamlandı |
| VocalCentric "koltuk paketi 39,99–199,99 $" (bu belge, 3 Kasım) | US'de koltuk paketleri $39,99–339,99, yıllık $99,99. TR'de ₺1.999,99–19.999,99 | **Eskimiş** |
| Singing Carrots: "Veri bulunamayan"; fiyat yalnız satıcı blogundan (2026-11-20 ve 3 Kasım) | iOS uygulaması 2026-06-17'de çıktı; US 3,08 / 13; mağazada IAP yok (hesap web'de). Play'de 5.000+ indirme | **Eskimiş.** Satıcı fiyatı hâlâ bağımsız olarak doğrulanmadı |
| "Simply Sing yorumlarında algılama doğruluğu ve erken paywall şikâyeti var" (2026-11-22) | Ödeme duvarı baskın (53/68 TR, 78/104 US). Algılama 1 + 3, ses tipi yanlışlığı 4 + 3 | **Kısmen doğru.** Algılama şikâyeti küçük |
| "EarMaster … TR yorumlarında Türkçe talebi" (bu belge, 3 Kasım) | EarMaster'ın dil listesinde Türkçe var. 13 TR yorumunun hiçbirinde Türkçe talebi yok | **Eskimiş** |
| Sing Sharp "≈20 bin $/ay (Sensor Tower)" (2026-11-20) | Yeniden doğrulanmadı (üçüncü taraf). Mağaza: US 4,33 / 13.839; Play 1.000.000+ | Doğrulanamadı |

Önceki belgelerdeki BAU öğrencisinin uygulamasının adı ve mağaza sayfası bu
taramada da **belirlenemedi**.

### 7. Yöntem ve sınırlar

- **Mağaza verisi anlık.** Puan, fiyat ve sıra her gün değişebilir. TR mağaza
  sayfaları İngilizce arayüzle geldi; fiyatlar TL. IAP listesi sayfada en fazla 10
  kalemle sınırlı. Aynı adlı farklı fiyatlar (ör. Simply Sing Premium) farklı
  süreler, teklifler veya bölgesel fiyatlar olabilir; türleri sayfada yazmıyor.
- **Kategori sırası** yalnız Duolingo, Simply Sing ve Yousician (US) sayfalarında
  "Chart" rozeti olarak vardı. Ötekiler için sıra **alınamadı**. Top Charts
  listesi ayrıca çekilmedi.
- **Arama sırası:** iTunes Search API ve Play arama sayfası mağaza içi arama
  sıralamasıyla aynı değil. Kişiselleştirme ve konum etkisi var. Arama hacmi
  **alınamadı**.
- **Yorum RSS'i kararsız.** Aynı adres çoğu zaman boş döndü (kabaca 6 denemede 1
  dolu sonuç). Önbellek kırıcı parametre ve tekrar denemelerle toplandı.
  Uygulamaların bir kısmında 150'den az yorum geldi. Örneklemler en yeni yorumlara
  dayanıyor ve uygulamalar arasında tarih aralıkları çok farklı (Simply Sing US
  11 gün, Yousician TR 8 yıl). Oranlar uygulamalar arasında doğrudan
  karşılaştırılmamalı.
- **Sınıflandırma** anahtar kelime ve elle okumayla yapıldı. Sayılar ±1–2 hatalı
  olabilir ve yalnız ≤3★ yorumları kapsıyor. Google Play yorumları
  **toplanmadı**.
- **Alınamayanlar:** Duolingo Music'e özel puan/yorum (Music ayrı bir uygulama
  değil). Duolingo Music'in Türkçe arayüzü. Singing Carrots abonelik fiyatı
  (mağazada yok). Ear Training for Auditions ve Train Ear Bilsem Müzik'in Play
  kaydı (aramada bulunamadı). Play arama listesinde puan sayısı. Üçüncü taraf
  gelir/indirme tahminleri (toplanmadı).
- Uygulamalar kurulmadı. Özellik iddiaları mağaza metninden alındı ve doğruluğu
  bilinmiyor. Rakiplerin ekran görüntüsü, metni veya sesi repoya kopyalanmadı.

---

**4 Kasım 2026 ekran şablonu incelemesi:** Simply Sing, Vocal Image,
Vocalista ve diğerlerinin ortak onboarding → aralık testi → paywall →
Bugün/egzersiz döngüsü ağacı ve ekran bağlantıları
[docs/research/2026-11-04-voice-coach-screen-template.md](./docs/research/2026-11-04-voice-coach-screen-template.md).
Masa başı; uygulamalar denenmedi, kod değişmedi.

**20 Ekim 2026 ticari ek inceleme:** Simply/Simply Piano, Yousician ve
Duolingo Music için finansal kanıt, özellik örüntüleri, mevcut kod farkları
ve kabul kriterleri [ticari benchmark](./COMMERCIAL_BENCHMARK_2026-10.md)
belgesinde. Şirket geliri ile uygulama/modül geliri ayrıldı; “en çok kazanan
ilk üç” veya özellik bazlı gelir sıralaması iddiası yok. Son7 gün çalışma
kartı GROW-01a kodlandı; diğer eksikler mevcut backlog'a bağlandı.

**3 Kasım 2026 pazar ve fiyat ek incelemesi (masa başı, kod değişmedi):**
- *Pazar büyüklüğü:* Kulak eğitimi uygulaması pazarı için yayımlanan tahmin
  2025'te ≈ 488 M$, 2035'e ≈ 1,5 Mr$ (%11,8 YBBO; [WiseGuy](https://www.wiseguyreports.com/reports/ear-training-app-market)).
  Yöntem görülmedi; iş planı girdisi sayılmaz. Tekil uygulama gelir
  tahminleri (AppGoblin) küçük; niş pazar.
- *Fiyat örnekleri (satıcı kaynakları, bağımsız doğrulanmadı):* Singing
  Carrots aylık 19,99/39,99/79,99 $ ([kaynak](https://singingcarrots.com/blog/best-online-singing-courses-prices-2026-updated-guide/));
  Chorilo topluluk başına 10 €/ay veya 100 €/yıl, 60 gün deneme
  ([kaynak](https://www.chorilo.com/en/features)); VocalCentric koltuk paketi
  39,99–199,99 $ ([App Store](https://apps.apple.com/app/id6739209305), veri eski olabilir);
  EarMaster temel ücretsiz + IAP, TR yorumlarında Türkçe talebi
  ([App Store TR](https://apps.apple.com/tr/app/id1105030163)).
- *Türkiye boşluğu:* Türkçe arayüzlü ve konservatuvar özel yetenek sınavına
  odaklı bir mağaza uygulaması doğrulanamadı. Sınavlar ezgi tekrarı, aralık,
  müzikal bellek ve ritim ölçüyor ([Nişantaşı](https://www.nisantasi.edu.tr/Uploads/ozel-yetenek/2025_2026_Sahne_Sanatlar%C4%B1_%C3%96zel_Y.pdf),
  [Sakarya](https://studyatsau.sakarya.edu.tr/wp-content/uploads/2024/07/2024-DEVLET-KONSERVATUARI-OZEL-YETENEK-SINAV-KLAVUZU-TR.pdf)).
  Aynı eksikliği gören bir BAU öğrencisi uygulama geliştirdi
  ([DHA](https://www.dha.com.tr/egitim/baulu-ogrenciden-muzik-pratigini-kolaylastiran-mobil-uygulama-2917846));
  adı/mağazası doğrulanmadı — boşluk kapanabilir.
- *Talep sınırları:* Ulusal aday sayısı bulunamadı (ÖSYM/MEB'den alınmalı);
  bölüm kontenjanları ≈ 20. Sınavlar Ağustos–Eylül ([AKÜ 2026-27](https://konservatuvar.aku.edu.tr/wp-content/uploads/sites/126/2026/07/2026-2027-Akademik-Yili-Ozel-Yetenek-Sinavi-Kilavuzu.pdf));
  talep mevsimsel varsayılmalı.
- *Çıkarım (hipotez):* Fark Türkçe + sınav odağı; koro tarafında VocalCentric
  güçlü. Ses puanlaması açılmadan "ses koçu" diye pazarlanmamalı.

**İnceleme:** 2026-10-10 · **Kapsam:** konservatuvar hazırlığı, kulak eğitimi, ritim ve vokal geri bildirim.

Bu liste indirme/gelir verisine dayalı bir “dünyanın en iyi 10'u” sıralaması değildir. Resonia'nın dört temel becerisine en ilgili 10 karşılaştırma ürünüdür. Resmî ürün sayfaları ve yardım belgeleri üzerinden masa başı araştırması yapıldı; ücretli hesapla derslerin uygulamalı testi veya 10 ürünün tamamında ekran ekran görsel denetim yapılmadı. Doğrulanan özellikler ile aşağıdaki UX yorumları birbirinden ayrıdır. Fiyatlar ülkeye ve mağazaya göre değişebildiği için fiyat karşılaştırması yapılmadı. Pazarlama doğruluk/öğrenme/gelir iddiaları bağımsız kanıt kabul edilmedi.

## Karşılaştırma ve plana aktarım

| Ürün / birincil kaynak | Resmî olarak görülen özellik | Resonia için UX çıkarımı (bizim yorumumuz) | Plandaki karşılığı |
|---|---|---|---|
| [EarMaster](https://www.earmaster.com/products/ear-training-sight-singing/earmaster-software.html) | Mikrofondan söyleme/alkış, canlı pitch eğrisi, deşifre, ezgi/ritim tekrarı ve dikte; akor çevrimleri; özel süreli egzersizler ve sınav kursları | Cevabı yalnızca doğru/yanlış değil, hangi nota/vuruşta hata olduğunu göstererek açıklamak; öğrenme ile sınav görünümünü ayırmak | F03, F04, F07, F08, F13, F17 |
| [Perfect Ear](https://perfectear.app/) | Aralık karşılaştırma/tanıma/okuma; dizi ve akor tanıma, çevrim/progresyon; söyleme; ritim okuma/tıklama/taklit; deşifre ve teori | Aynı becerinin duyma, okuma ve söyleme biçimleri arasında köprü; ilk ekranda bütün kataloğu göstermemek | F03, F06, F07, F08, F10 |
| [Complete Ear Trainer](https://completeeartrainer.com/) | Kolay/klasik mod, ustalıkla bölüm açma, arcade, teori kartları, özel egzersiz/program, özel liderlik tablosu, kayıtlı enstrüman bankaları | Başlangıç düzeyini seçmek; hata sonrası ilgili teori kartı; sınıf rekabetini genel sıralamadan ayırmak | F02, F06, F09, F11, F15, F17, F18 |
| [Functional Ear Trainer / Miles.be](https://www.miles.be/software/functional-ear-trainer-v2/) · [mobil bağlantıları](https://www.miles.be/software/ear-training-on-your-iphone-ipad-and-android/) | Majör/minör tonal bağlamda ses tanıma; öğrenme ve özelleştirilebilir çalışma laboratuvarı. Mobil sürümlerin bağlantıları ayrıca yayımlanmış | Salt “hangi nota?” yerine tonik/derece ilişkisi öğretmek. Masaüstü v2'nin özelliklerini mobil sürümde otomatik var saymamak | F10 |
| [MyEarTraining](https://www.myeartraining.net/) · [okullar](https://www.myeartraining.net/schools) | Aralık, akor, dizi, progresyon, solfej, ritim ve söyleme; özel egzersizler; gün/hafta/ay raporu; cihazlar arası senkronizasyon; öğretmen ödevleri | Zayıf beceriden doğrudan egzersize gitmek; öğretmen için tek bakışta takip; çevrimdışı çalışma sonrası senkronizasyon | F05, F10, F11, F14, F17 |
| [ToneGym](https://www.tonegym.co/) | Beş kısa oyunlu günlük çalışma; düzeye uyarlanan oyunlar; aralık/akor/dizi/ritim/ezgi/deşifre; performans endeksi, haftalık yarışmalar; Pro plan | Karar yorgunluğunu azaltan günlük paket; tek genel skor yerine beceri odaklı gelişim; isteğe bağlı haftalık lig | F02, F05, F12, F15 |
| [Singing Carrots](https://singingcarrots.com/) | Ses aralığı ve pitch testleri, canlı pitch monitorü, MIDI özel ezgileri, sustain/nefes çalışması; aralığa uygun şarkı bulma; gelişim ve ligler; AI koç ve okul paketleri | Ses aralığını bir kişiselleştirme girdisi olarak kullanmak; ilk kısa testi uzun ankete tercih etmek; katalog telifini ayrı ele almak | F01, F05, F12, F15, F17, F19, F20 |
| [Yousician Singing](https://yousician.com/singing) · [resmî başlangıç rehberi](https://support.yousician.com/hc/en-us/articles/360000538749-Get-started-with-Yousician-for-Singers) | Mikrofonla anlık pitch/zaman geri bildirimi; öğretmenlerin hazırladığı yol; parça yavaşlatma, zor kısmı tekrar etme | Çalışma sırasında bütün ekranda tek görev; zor bölüm için döngü ve tempo kontrolü; şarkı kataloğunu MVP'ye taşımamak | F03, F04, F09, F19 |
| [Sing Sharp](https://www.singsharp.com/en/features) | Gerçek zamanlı pitch; göreli kulak eğitimi; kişiye göre vokal egzersizleri; nefes egzersizleri; eğitmen video gösterimleri | “Nasıl yapacağım?” için kısa örnek; görsel efektin yanında anlaşılır yönlendirme. Nefes/teknik teşhisini ölçüm kanıtı olmadan kopyalamamak | F01, F06, F12, F20 |
| [Complete Rhythm Trainer](https://completerhythmtrainer.com/) | Ritim taklidi, okuma, dikte; iki sesli ritim; poliritim; özel program; farklı enstrümanlar; arcade ve özel liderlik tabloları | Ritim için ses testinden farklı, başparmakla erişilebilir çalışma alanı; ileri ritimleri temelden ayrı paketlemek | F04, F07, F09, F11, F15, F17, F18 |

## Rakiplerin ortak güçlü tarafları

- Kısa bir çalışma → belirli hata → hedefli tekrar → gelişim görünümü.
- Başlangıç/ileri düzey ayrımı; teori ile uygulamanın birleşmesi.
- Görsel pitch geri bildirimi ve nota/vuruş düzeyinde hata açıklaması.
- Özelleştirilebilir egzersiz ve öğretmen programı.
- Kısa günlük görevler, ustalık kilitleri ve isteğe bağlı yarışma.

## Resonia'nın konumlandırması — doğrulanacak hipotez

**“Türkçe konservatuvar hazırlığı: duyduğun sesi ayır, doğru oktavda söyle, hatanı gör, her gün zayıf becerini çalış.”**

Farkımız yalnızca AI veya daha parlak bir orb olmayacak. Üç/dört sesli duyma-sıralı söyleme, yerel sınav şablonları, güvenilir oktav değerlendirmesi ve öğretmen tarafından anlaşılabilen rapor aynı döngüde birleşecek. İncelenen 10 üründe benzer alt özellikler var; “piyasada hiç yok” iddiası yapılmamalı. Türkiye'deki sınav formatları öğretmenler ve güncel resmî sınav belgeleriyle ayrıca doğrulanmalı; şimdilik okul adıyla resmî eşdeğerlik vaat edilmez.

## Kopyalanmayacak / erken yapılmayacak

- Kısa sürede kesin başarı, ses genişlemesi veya para kazanma garantileri.
- Gerçek ölçüm olmayan “AI nefes kalitesi” / “ses türü teşhisi”.
- Geniş ticari şarkı kataloğu; telif ve lisans çözülmeden ses/notasyon aktarımı.
- Ses aralığını genişletmeye zorlayan genel sıralama; kişisel aralık ve normalize beceri ligleri ayrılır.
- Rakiplerin ekranlarını, marka öğelerini, egzersiz metinlerini veya kayıtlarını aynen kopyalamak. İşlev örüntüleri özgün tasarımla uygulanır.

## Araştırmanın devamı

- [ ] Bu 10 üründe cihaz üzerinde onboarding → ilk egzersiz → sonuç → ödeme akışını süre tutarak dene.
- [ ] Erişilebilirlik, izin reddi, offline, gürültü ve Bluetooth durumlarını karşılaştır.
- [ ] 10 öğrenci + 3 öğretmenle beş Resonia tasarımını kör test et.
- [ ] Mağaza yorumları için ayrı, örneklem/tarih belirtilen çalışma yap; buradaki ürün iddialarıyla karıştırma.

Özelliklerin uygulama durumu ve kabul kriterleri: [FEATURE_BACKLOG.md](./FEATURE_BACKLOG.md). Tasarımlar: [DESIGN_STUDIES.md](./DESIGN_STUDIES.md).
