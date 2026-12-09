# Koro modu · Koristler için ses eğitimi egzersizleri (plan)

Tarih: 2026-12-09 · Durum: **Faz 1 (`4cbfab9`), Faz 2a (`f4571a6`) ve Faz 2b'nin tempo kısmı uygulandı, 8 karar verildi (§7); kalan Faz 2b maddeleri açık (§8)** · Kaynak: `reports/Bir yıllık koro eğitim planı.md` (b08e7c6)

Kapsam yalnız koristler (partisyon şefleri de korist sayılır). Şefin egzersiz ataması Faz 3'e kaldı (karar 8).

## 1. Ekranın yeri

Bugün koro modunda korist çubuğu: **Koro · Ödevler · Takvim · Kütüphane**. Partisyon şefinde araya **Dinle** girer, böylece beş sekme dolu.

**Öneri:** Kütüphane sekmesi yerine **Egzersiz** sekmesi gelir. Kütüphane, şef düzeninde olduğu gibi koro ana sayfasındaki mevcut `choir_library` satırından bir dokunuşla açılır.

- Korist: Koro · Ödevler · **Egzersiz** · Takvim
- Partisyon şefi: Koro · Ödevler · Dinle · **Egzersiz** · Takvim

Ana sayfadaki "Koro kulağı" satırı Egzersiz sekmesine taşınır.

Alternatif: sekme eklemeden, koro ana sayfasında "Egzersizler" satırının arkasında kategorili bir sayfa. Daha az görünür ama çubuğa dokunmaz.

## 2. Egzersiz sekmesinin düzeni

1. **Üst kart · Hazır rutin:** "5 dk" ve "10 dk" ısınma rutinleri, tek dokunuşla sırayla akar. Bu bir zamanlama değil, hazır bir sıralama; günlük plan Bugün'de kalır.
2. **Parti kartı:** Kişinin ses grubuna (S/A/T/B) göre 2–3 egzersiz. Parti yoksa "Ses aralığını ölç" çağrısı.
3. **Yedi kategori:** Mevcut Egzersizler sekmesinin kare kategori seçicisi ve liste satırları (`ExerciseRow`) yeniden kullanılır.
4. **Koro düzeyi rozeti:** Her egzersizde "Koro düzeyi 1–5" rozeti. Bu ölçek, kulak eğitimindeki Seviye 1–17'den ve S1/S2 parti adlarından ayrıdır.

Sınıf: **A** telefonla ölçülür · **B** rehberli, ölçülmez · **C** şef ya da öz değerlendirme, asla otomatik puan almaz.

## 3. Kategoriler ve egzersizler

Kaynak sütunu: **Var** (mevcut ekran) · **Yeni** · **Kilitli** (kayıt veya cihaz doğrulaması bekliyor).

### 3.1 Beden ve nefes

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Duruş kontrolü (20–30 sn) | Yeni | B | TASLAK | 1+ |
| Omuz, boyun, omurga gevşetme (sakatlık sorusu ve atla seçeneğiyle) | Yeni | B | TASLAK | 1+ |
| Çene, dil, dudak, yumuşak damak | Yeni | B | TASLAK | 1+ |
| Nefes temposu "al 4 · tut 2 · ver 6" | Var · `BreathScreen` | B | TASLAK | 1+ |
| "sss / zzz" uzatma (süre ölçümü) | Yeni | A (yalnız süre) | DENEYSEL | 1+ |

### 3.2 Isınma (ses açma)

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Mırıldanma, dudak titretme, "mi-a" | Var · `WarmUpScreen` | B (perde takibi doğrulanana kadar) | TASLAK | 1+ |
| Pipet çalışması (SOVT) | Yeni | B | TASLAK | 1+ |
| Siren / glissando | Yeni | B | TASLAK | 1+ |
| Metronoma atak (ses başlangıcı) | Yeni | A (giriş zamanı) | DENEYSEL | 2+ |
| Nazal → ünlü, tek perdede ünlü dizisi | Yeni | A (perde) | DENEYSEL | 2+ |
| Beşli dizi, 1-3-5-8-5-3-1 arpej, parti oktavında | Yeni (`MelodyEcho` altyapısı) | A | DENEYSEL | 1–3 |
| Geçiş bölgesi kalıpları | Yeni | A | DENEYSEL | 3+ |

### 3.3 Partim (ses grubuna özel)

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Ses aralığı ve tesitür taraması | Var · `RangeTestScreen` | A | DENEYSEL | 1+ |
| Soprano · yüksek uzatmada eşit ünlü | Yeni | A (perde, kayma) + C (ünlü rengi) | DENEYSEL | 2+ |
| Alto, kadın tenor · üst aralık bakımı (inen beşli, siren) | Yeni | A | DENEYSEL | 1+ |
| Tenor · falsetodan aşağı karışım | Yeni | A (perde, oktav) | DENEYSEL | 2+ |
| Bas · basmadan pes notalar, sayarak söyleme | Yeni | A | DENEYSEL | 1+ |
| Bas · dem üstünde kök ve beşli | **Kilitli** (dem kaydı) | A | — | 2+ |

Daralan aralık gerileme olarak puanlanmaz. Sonuç tarihli ve betimleyici gösterilir, parti otomatik değişmez.

### 3.4 Kulak ve akort

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Ezgi tekrarı | Var · `MelodyEchoScreen` | A | DENEYSEL | 1+ |
| Kaç ses duyuyorsun? | Var · `VoiceCountScreen` | A | DİNLEME | 1+ |
| Ezgi diktesi | Var · `MelodicDictationScreen` | A | TASLAK | 2+ |
| Tonik kurma (her oturum başı) | Yeni | A | DENEYSEL | 1+ |
| Uzatmada sabit perde (cent sapması gösterimi) | Yeni | A | DENEYSEL | 1+ |
| 2/3/4 sesli dokuda kendi satırını tutma | **Kilitli** (piyano kayıtları) | A | — | 2+ |
| Topluluk akordu (akor içinde üçlü, beşli) | **Kilitli** (kayıtlar ve tolerans kararı) | A | — | 3+ |

### 3.5 Ritim ve aksak

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Ritim tekrarı | Var · `RhythmImitationScreen` | A | TASLAK | 1+ |
| Alkışla ritim (aksak dahil) | Var · `ClapRhythmScreen` | A | TASLAK | 1+ |
| Ritim diktesi | Var · `RhythmDictationScreen` | A | TASLAK | 2+ |
| Sayarak söyleme (notaları sayıyla söyle) | Yeni | A (giriş, tempo) | DENEYSEL | 1+ |
| Tıksız tempo kararlılığı | Yeni | A | DENEYSEL | 3+ |

### 3.6 Nota okuma ve solfej

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Okuma merdiveni: basamaklı, sonra atlamalı kısa deşifre | Yeni (özgün içerik) | A | DENEYSEL | 1–5 |
| Derece numarasıyla söyleme (1-2-3…) | Yeni | A | DENEYSEL | 1+ |
| Ritim okuma (dokunarak) | Yeni (`clap_stage` altyapısı) | A | TASLAK | 1+ |

Etiketleme sabit Do adları, derece numaraları ve nötr hece üzerine kurulu (karar 7). Ölçü, tempo, tonlar ve atlama sınırları yalnız kamuya açık parametrelerden alınır. RSCM, ABRSM, UIL ve Kodály alıştırmaları kopyalanmaz.

### 3.7 Soğuma ve öz kontrol

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| 2–5 dk soğuma (inen siren, hafif mırıldanma) | Yeni | B | TASLAK | 1+ |
| Öz kontrol listesi: ünlü, diksiyon, dinamik | Yeni | C (öz) | — | 1+ |
| Ses sağlığı notu: ağrı, kısıklık ve ateşte dinlen, uzmana yönlendir | Yeni | — | — | 1+ |

C maddeleri üç durumdan birini taşır: **şef onayladı / öz değerlendirme / değerlendirilmedi**. Bu durumlardan puan üretilmez.

## 4. Ödevler sekmesine giden eksikler

Parti öğrenme egzersiz sekmesine değil, ödev akışına (`PartStep` merdiveni) aittir. Rapordaki BHS karşılaştırmasından çıkan eksikler:

| Eksik | Not |
|---|---|
| Yalnız kendi partisini dinle, zor yeri işaretle | `listen` adımının yanına |
| Sözleri ritimde sessizce dudakla | `lead` ile `together` arasına |
| Diğer partiyle düet | Kayıtlı partiler varsa |
| Eşliksiz solo kontrol | Puanlanabilecek tek ödev adımı (A); yankı sorunu yok |
| Kendini kaydet, dinle | Mevcut `take_screen` altyapısı |

Ayrı bir şarkı stüdyosu yoktur (2026-12-05 kararı).

## 5. İlerleme

Yeni kural eklenmez. İki gün kuralı, 7 günlük pekiştirme ve 14/30/60/120 günlük aralıklı tekrar aynen kullanılır. Koro düzeyi yerleştirmesi (CP0 bataryası) Faz 3'e kalır, o zamana kadar rozetler yalnız yönlendiricidir.

## 6. Fazlar

| Faz | İş | Çıktı |
|---|---|---|
| **1 · Var olanı göster** | Egzersiz sekmesi ve kategori iskeleti; mevcut ekranlar (Nefes, Isınma, Aralık, Ezgi tekrarı, Kaç ses, Dikteler, Ritim, Alkış) yeni kategorilerde; parti kartı aralık testine bağlı | Sekme, katalog, widget testleri |
| **2 · Raporun boşlukları** | Beden bloğu, pipet, siren, soğuma, hazır 5/10 dk rutin; metronoma atak, sayarak söyleme, okuma merdiveni; parti başına ev kartları; Ödevler'e dudaklama ve eşliksiz solo kontrol | Yeni ekranlar; mikrofonlu olanlar DENEYSEL |
| **3 · Kilitli** | Dem ve akor çalışmaları (kayıtlar gelince); dudak titretme ve pipette perde takibi (cihaz doğrulaması); Koro düzeyi yerleştirmesi; şef egzersiz ataması | Kullanıcı kayıtları, cihaz testi, benchmark |

## 7. Kararlar (2026-12-09)

Kullanıcı kararları Claude'a bıraktı. Eğitimci veya benchmark gerektiren maddelerde verilen karar yalnız ara dönem davranışıdır; sayı ya da etiket o kapı geçilmeden kesinleşmez.

| # | Konu | Karar | Neden | Kesinleşmesi için |
|---|---|---|---|---|
| 1 | Sekme yeri | **Kütüphane yerine Egzersiz sekmesi.** Kaynaklar koro ana sayfasından açılır. | Kullanıcı istedi; Faz 1'de uygulandı (`4cbfab9`). | — |
| 2 | Akorda perde toleransı | **Puan yok.** Kayıtlar gelince sapma cent olarak puansız gösterilir; ±20 c gibi bir bant yazılmaz. | Ölçüm deterministik olmalı; tolerans benchmark olmadan değiştirilmez. | Piyano kayıtları, cihaz ve mikrofon benchmark'ı, eğitimci onayı |
| 3 | Oktav politikası | **Isınma:** kişinin ölçülen rahat bölgesi. **Parti çalışması:** partinin tınlayan oktavı (sol anahtarında yazılan tenor partisi yazılandan bir oktav pes tınlar; bas, fa anahtarında yazıldığı gibi tınlar). **Yanlış oktav başarı sayılmaz.** Şef istisnası yok. | AGENTS kuralı; şef istisnası şef atamasıyla birlikte (karar 8) ele alınır. | Şef ataması geldiğinde istisna yeniden düşünülür |
| 4 | Nefes taslağı | **Değişmez:** "al 4 · tut 2 · ver 6" ve ısınma olduğu gibi kalır; tutmasız seçenek eklenmez. | Kullanıcı nefes kısmına dokunulmamasını istedi. | Eğitimci önerirse yeniden açılır |
| 5 | Aksak etiketleri | **Usul adı yok:** yalnız ölçü ve gruplama yazılır, örneğin "10/8 (3+2+2+3)". "Aksak semai" gibi adlar eğitimci onayından sonra eklenir. | Ad yanlışsa öğretim hatası olur; gruplama tarafsız ve doğrulanabilir. | Eğitimci onayı |
| 6 | Giriş pencereleri | **Yeni ritim egzersizleri mevcut ritim analizinin toleransını kullanır**; yeni sayı yazılmaz. Bluetooth'ta zamanlama sonucu puan üretmez ve beceri eksenine sayılmaz. **Bugün bu kural kodda yalnız koro kayıt ekranında var** (`RouteAdvice.bluetoothDelay`); ritim egzersizleri çıkış yolunu denetlemiyor. Faz 2b'deki her mikrofonlu ritim egzersizi bu denetimi kendisi eklemeli. | Tolerans benchmark olmadan değişmez; Bluetooth gecikmesi ölçülmüyor. | Cihaz benchmark'ı |
| 7 | Solfej katmanları | **Sabit Do adları ve derece numaraları (1–7).** Gezici do eklenmez; derece numarası aynı işi görür (dikte S8+ ile tutarlı). Arayüzde oktav numarası (Do3/Do4) yazılmaz; gerektiğinde mevcut aralık testi gösterimi kullanılır. | Tek ad sistemi korist için daha az kafa karıştırır. | Eğitimci gezici do isterse isteğe bağlı katman olur |
| 8 | Şef ataması | **Evet, ama Faz 3'te.** Atanan egzersiz ödev listesinde görünür, koro tarafında puan üretmez. | Ödev akışı ve şef kontrolleri ayrı bir iş; Faz 2'yi bekletmesin. | Faz 3 tasarımı |

## 8. Uygulama durumu

### Faz 1 · `4cbfab9`

Egzersiz sekmesi, mevcut ekranlar dört grupta, Kaynaklar koro ana sayfasında.

### Faz 2a · `f4571a6` (rehberli, mikrofonsuz, puansız)

- **Rehberli bloklar** (`lib/choir/domain/guided_blocks.dart`, `GuidedBlockScreen`):
  - Beden: duruş, omuz-boyun-omurga ("ağrın ya da sakatlığın varsa atla" notu, cevap sorulmaz ve saklanmaz), çene-dil-dudak.
  - Pipet, Siren, Soğuma. Siren ses çalmaz: uygulamanın ton modeli kayan perde üretmiyor, bu yüzden glissando yazıyla tarif ediliyor.
  - Her adımda önerilen süre ve isteğe bağlı sayaç var; adım atlanabilir.
  - Bitiş metni yalnız atlanan adım sayısını söyler ve "ölçüm yapılmadı" der. Sesin ısındığını ya da hazır olduğunu söylemez.
- **Öz kontrol** (soğumanın sonunda): üç madde, durum "öz değerlendirme" ya da "değerlendirilmedi". Puan üretmez, kaydedilmez. "Şef onayladı" durumu şef atamasıyla (Faz 3) gelir.
- **Hazır rutin:** 5 dk (Beden → Nefes 1 dk → Pipet), 10 dk (Beden → Nefes 2 dk → Pipet → Siren → Ses ısınması). Nefes ve ısınma ekranları değiştirilmeden, katalogla aynı biçimde açılır. Yalnız nefeste `lessonNext: false` verilir, çünkü sırada ders değil rutin var. Ekran kapandığında rutin sıradaki bölüme geçer; bu, iyi yapıldı iddiası değildir.
- **Parti kartı:** Ses aralığı satırının altında kişinin partisine göre bir rehberli blok gösterilir. Bloklar: Soprano tizde eşit ünlü, Alto üst bölgeyi koru, Tenor hafif başla aşağı taşı, Bas basmadan pes. Parti yoksa yönlendirme metni çıkar.
- **Ses sağlığı notu:** soğuma grubunun altında genel metin (dinlen, kısıklık geçmezse KBB uzmanı). Tanı dili yok.
- **Ödevler:** "Birlikte söyle" basamağının açıklamasına "ilk turda sözleri sessizce, ritimde dudakla" eklendi. Basamak eklenmedi, çünkü ulaşılan basamak cihazda sıra numarasıyla saklanıyor ve rozet son basamağa bakıyor.
- Bütün yeni bloklar TASLAK, eğitimci onayı (EDU-01) bekliyor. İçerik geliştirici taslağı, genel ses eğitimi diliyle yazıldı.

### Faz 2b · tempo çalışmaları (2026-12-09)

Ritim grubuna üç satır eklendi (`lib/choir/domain/pulse_measure.dart`, `ChoirPulseScreen`). Hepsi TASLAK; tempo seçenekleri 60, 72 ve 90 vuruş/dk.

- **Metronoma atak** · rehberli, mikrofon kapalı. 4 ölçü tık; her tıkla kısa bir "ta". Planda A sınıfıydı. Girişin tıka denk gelip gelmediğini ölçmek cihazın ses gecikmesini bilmeyi gerektiriyor; CAL-02 açık. Hoparlörde mikrofon tıkları da duyar ve egzersiz kendini doğru sayardı. Bu yüzden ölçülmüyor; CAL-02 ve ses yolu kapısı gelince yeniden ele alınır.
- **Sayarak söyle** · rehberli, mikrofon kapalı. Tıkla birlikte "bir, iki, üç, dört" ekranda yanar. Planda A sınıfıydı. Ünlüyle başlayan sayılar ("iki", "üç") enerjiyle bulunan ses başlangıcında kaçar ve yanlış "kaçırdın" üretirdi. Bu yüzden ölçülmüyor.
- **İç tempo (tıksız)** · DENEYSEL ölçüm, yalnız ekranda.
  - 2 ölçü tık çalar; kişi ikinci ölçüde katılır.
  - Tıklar susunca 8 vuruş daha devam eder.
  - Mikrofon son tıktan yarım vuruş sonra açılır; amaç tıkların mikrofona girmemesi. Süre, oynatmanın istendiği andan sayılıyor, hoparlörden çıktığı andan değil; cihazda doğrulanmadı. Cihaz gecikmesi sonuca girmez, çünkü yalnız vuruşlar arası süre okunur.
  - Okunan değerler: duyulan vuruş, boş vuruş, söylenen tempo (vuruşlardan geçen en küçük kareler çizgisi) ve vuruşların bu çizgiden uzaklığının karekök ortalaması (RMS, ms).
  - 4'ten az vuruşta sayı gösterilmez. Geçti/kaldı yok, puan yok. Geçmişe, beceri eksenine ya da seviyeye yazılmaz.
  - Vuruşları alkış için yazılmış `ClapOnsetDetector` buluyor; sesle ve cihazda doğrulanmadı. Ekranda bu yazıyor.
- **Bluetooth:** üç ekran da Bluetooth/AirPlay çıkışında not gösterir. İç tempoda gecikmenin sonuca girmediğini, rehberli çalışmalarda kablolu kulaklığın daha iyi olduğunu söyler. Karar 6'daki "Bluetooth'ta puan yok" kuralı korunuyor; zaten puan yok.

### Faz 2b · açık

- Metronoma atağın ve sayarak söylemenin ölçülen sürümü (CAL-02, ses yolu kapısı, sesle doğrulanmış başlangıç okuyucusu). "sss/zzz" süre ölçümü nefes kuralı gereği dışarıda.
- İç tempo için sesle başlangıç okuyucusu benchmark'ı (gerçek cihaz, gerçek koristler) ve hoparlörde son tıkın mikrofon açılmadan bittiğinin cihazda denetlenmesi.
- Okuma merdiveni ve derece numarasıyla söyleme: porte çizimi ve özgün içerik gerekiyor; ses eğitimi revizyonundaki porte okuma planıyla birlikte ele alınacak.
- Eşliksiz solo kontrolü (Ödevler): başlangıç perdesi ve kayıt akışı tasarlanmalı. Paylaşılan "hazırım" anahtarını açmamalı.
- Partiye özel ölçülen (A) sürümler. Bunlar giriş zamanı ölçerse Bluetooth denetimini (karar 6) kendileri eklemeli.

### Faz 3 · kilitli

Değişmedi: dem ve akor kayıtları, perde takibi cihaz doğrulaması, Koro düzeyi yerleştirmesi, şef ataması.
