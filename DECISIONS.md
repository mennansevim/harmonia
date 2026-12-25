# Resonia — Decisions

Bu dosya, ileride “neden böyle yaptık?” sorusunun cevabıdır. Büyük kararlar değişirse eski karar silinmez; yeni karar eklenir.

## ADR-001 — AI ölçüm motorunun yerine geçmeyecek

**Durum:** Kabul edildi  
**Tarih:** 2026-08-15

Pitch, ritim ve başarı hesabı deterministik ses işleme ile yapılacak. AI yalnızca ölçüm sonucunu yorumlayacak ve sonraki egzersizi önerecek.

**Neden:** Eğitim uygulamasında skorun tekrarlanabilir ve denetlenebilir olması gerekir.

## ADR-002 — İlk AI modeli `gpt-4o-mini`

**Durum:** Kabul edildi  
**Tarih:** 2026-08-15

İlk sürümde `gpt-4o-mini`, kısa koç mesajları, günlük planlar ve yapılandırılmış egzersiz önerileri için kullanılacak.

**Sınır:** Ham ses pitch analizi için kullanılmayacak.

## ADR-003 — Ham ses varsayılan olarak gönderilmeyecek

**Durum:** Kabul edildi  
**Tarih:** 2026-08-15

AI’ye frekans, cents, oktav, timing, stability ve hata türü gibi özet ölçümler gönderilecek. Ham kayıt yalnızca açık rıza ve ürün amacı varsa saklanacak.

## ADR-004 — Misafir başlangıç akışı olacak

**Durum:** Kabul edildi  
**Tarih:** 2026-08-15

Kullanıcı ilk egzersizi hesap açmadan deneyebilecek. Hesap, ilerlemeyi kaydetmek ve cihazlar arası senkronizasyon için istenecek.

## ADR-005 — Leaderboard varsayılan olarak kapalı olacak

**Durum:** Kabul edildi  
**Tarih:** 2026-08-15

Leaderboard takma adla ve açık rıza ile kullanılacak. İlk sürümde leaderboard geliştirmesi yapılmayacak.

## ADR-006 — Oktav hatası başarı sayılmayacak

**Durum:** Kabul edildi  
**Tarih:** 2026-08-15

Kullanıcı hedef nota ile aynı nota ailesini fakat yanlış oktavı söylerse bu durum öğretici hata olarak gösterilecek; ses aralığı ve sınav başarısına doğru cevap olarak eklenmeyecek.

## ADR-007 — Flutter UI ile ses motoru ayrılacak

**Durum:** Kabul edildi  
**Tarih:** 2026-08-15

Ses yakalama, frame analizi ve scoring UI’dan ayrılacak. Amaç düşük cihazlarda animasyonların ve ses analizinin birbirini etkilememesi.

## ADR-008 — İlk MVP’de içerik genişliği değil öğrenme döngüsü

**Durum:** Kabul edildi  
**Tarih:** 2026-08-15

İlk sürüm az sayıda egzersizi iyi geri bildirimle sunacak. Büyük şarkı kütüphanesi, sosyal ağ ve marketplace sonraya bırakılacak.

## ADR-009 — AI çıktısı serbest metin değil sözleşmeli JSON

**Durum:** Kabul edildi  
**Tarih:** 2026-08-15

Flutter ekranları AI’nin rastgele metin formatına bağlanmayacak. `coachMessage`, `errorType`, `nextExercise`, `encouragement` gibi alanlar schema ile doğrulanacak.

## ADR-010 — Çok sesli referans, sıralı vokal cevap

**Durum:** Önerildi; ürün/öğretmen doğrulaması bekleniyor  
**Tarih:** 2026-10-10

İlk 2/3/4 sesli sınavda piyano sesleri birlikte çalınacak, kullanıcı sesleri birer birer söyleyecek. Monofonik motor nota bölümlendirmesi ve eşleştirmeyle genişletilecek; eşzamanlı multipitch ayrı AR-GE. Sıra zorunluluğu egzersiz tanımında tutulacak.

## ADR-011 — Etkileyici ama ölçüme sadık görsel

**Durum:** Önerildi; tasarım seçimi bekleniyor  
**Tarih:** 2026-10-10

Enerji, signed cents, confidence ve kararlılık birbirinden ayrı görsel boyutlara bağlanacak. Oktav/gürültü başarı gibi görünmeyecek. Reduced motion, iptal/pause ve çalışma/sınav ayrımı temel kabul kriteri olacak. Aurora önerilen ana yön; henüz kabul edilmiş marka tasarımı değil.

## ADR-012 — Rakip kapsamı öncelikli backlog, otomatik MVP değil

**Durum:** Önerildi  
**Tarih:** 2026-10-10

Rakip özellikleri F01–F20 olarak izlendi. Yalnız ilk öğrenme döngüsünü güçlendiren işler MVP'de; katalog, marketplace, açık sosyal akış ve multipitch AR-GE'si kapılardan sonra. Ölçülmeyen metriğin 100 gösterilmesi kaldırılacak; bu model değişikliği henüz uygulanmadı.

## ADR-013 — Aurora markası, Konservatuvar sonuç açıklığı

**Durum:** Kullanıcının tercih ettiği yön; kullanılabilirlik doğrulaması bekleniyor  
**Tarih:** 2026-10-11

ADR-011'in tasarım belirsizliği için öncelikli yön hibrittir: Aurora'nın ses alanı ve marka hissi, Konservatuvar'ın açıklayıcı nota/vuruş sonuçları. Diğer konseptler silinmez. Marka görseli gerçek ölçümle bağlıdır; Flutter uygulaması henüz değiştirilmedi.

## ADR-014 — Plus değerlendirmesini gerçek eğitimci yapacak

**Durum:** Kullanıcının istediği ürün sınırı kabul edildi; kota/fiyat/teslim ve operasyon pilotta doğrulanacak  
**Tarih:** 2026-10-11

Gerçek eğitimci öğrencinin izinle paylaştığı kaydı dinler ve yazılı yorumunu kendisi üretir. AI yorumunu insan yorumu olarak gösterme veya eğitimci adına otomatik teslim yok. Coach ve eğitimci raporu ayrı varlıklar/etiketlerdir. İlk sürüm yönetilen küçük havuz; tam marketplace gerekmez. [Hizmet sözleşmesi](./HUMAN_REVIEW.md).

## ADR-015 — Ortak temel, iki hazırlık rotası

**Durum:** Önerildi; eğitimci/müfredat pilotu bekleniyor  
**Tarih:** 2026-10-11

Konservatuvar ve koro aynı core becerilerini paylaşır; sonra farklılaşır. Birlikte duyulan 3/4 sesi sırayla söylemek, başka partiler çalarken kendi partisini korumanın yerine geçmez. Öğrenme, sınav ve koro playback politikaları mod bazlıdır. Makam/usul/çalgı için yeterlilik iddiası ayrı kapsam/uzmanlık gerektirir.

## ADR-016 — Hazırlık puanı değil öğrenme kanıtı

**Durum:** Önerildi; mevcut skor/model henüz değiştirilmedi  
**Tarih:** 2026-10-11

Ölçülmeyen değer ve geçersiz kayıt öğrenci puanına katılmaz. Algı/üretim, ipucu, zorluk, görülmemiş soru, gecikmeli kontrol ve içerik sürümü ayrı tutulur. Evrensel konservatuvar/koro hazırlık yüzdesi, aralık genişliği yarışı veya otomatik kesin SATB ataması üretilmez. [İnceleme](./PRODUCT_AUDIT.md), [öğrenme modeli](./LEARNING_MODEL.md).

## ADR-017 — Güvenilirlik paketiyle uygulama başlangıcı

**Durum:** Kullanıcının başlama isteğiyle uygulandı; ses/pedagoji doğrulaması bekliyor  
**Tarih:** 2026-10-11

İlk paket REL-01–05: typed metrik durumları/sonuç v2, invalid kaydı puanlamama, metrik bazlı cohort gelişimi, monoton ritim event alignment ve ezgi placeholder'ı fail-closed. Pitch toleransları değiştirilmedi. JSON v2 şema sürümü açık; bu paket gerçek mikrofon/ezgi analizi veya canlı AI/ödeme/human review değildir. Tam provenance/sequence/mastery ve cihaz benchmark sonraki işler. [Uygulama kaydı](./IMPLEMENTATION_LOG.md).

## ADR-018 — Gerçek kaynak ayrımı ve dar ses formatı

**Durum:** İlk altyapı uygulandı; capture ve cihaz doğrulaması bekliyor  
**Tarih:** 2026-10-11

Protokol; birlikte referans/sıralı cevap ve recall/choir kurallarını ayrı taşır. Sonuç kanıtı deep snapshot'tır. Mock/synthetic/microphone/unverified ve analyzer sürümü gelişimde karıştırılmaz. Başlangıç formatı mono PCM16 WAV; sample rate header'dan doğrulanır. Sentetik tone gerçek insan holdout'unu karşılamaz. Referans piyano kayıtları kaynak/hak zinciri doğrulanmadan kopyalanmaz. Kayıt adaptörü için record/just_audio adaydır, henüz bağlanmadı. [Teknik durum](./AUDIO_TESTING.md).

## ADR-019 — Hedef bağımsız deneysel frame çekirdeği

**Durum:** Sentetik kod alt paketi uygulandı; algoritma seçimi gerçek benchmark ile doğrulanacak  
**Tarih:** 2026-10-11

İlk saf Dart çekirdeği YIN-style squared-difference, cumulative-mean normalization, ilk eşik altı yerel minimum ve parabolic lag interpolation kullanır. [YIN özgün makalesi](https://pubmed.ncbi.nlm.nih.gov/12002874/) kaynak referansıdır; tam makale PDF erişimi bu tur başarısız oldu. Tam YIN/best-local-estimate/temporal tracking eşdeğerliği veya yayımlanmış doğruluk sonucu iddia edilmez. Agora McLeod motorunun birebir port'u değildir; gerçek insan/cihaz benchmark'ında karşılaştırma bekler.

Detector hedef frekans almaz; oktav adayını hedefe yaklaştırıp başarı yaratmaz. Ayrı `PitchDeviation` raw Hz'yi değiştirmez. Periodicity, seçilen integer lag'deki 1−CMNDF'dir; insan sesi, doğruluk veya başarı olasılığı değildir. Sessizlik, clip, kısa/bozuk ve eşik altında aday bulunamayan veri puanlanmaz. 8–48 kHz ve en çok 8192 örnek pencere; unsupported rate resample edilmez. Eşikler deneysel sinyal kapılarıdır, mevcut pedagojik toleranslar değişmedi. Capture/VAD/aggregation/isolate ve source metadata caller'ın sonraki sorumluluklarıdır; mock ekran otomatik değiştirilmedi.

## ADR-020 — Kayıt diagnostics, voice/skor kanıtından ayrı

**Durum:** Kod/ünite/native isolate testli; VAD/cihaz ve session entegrasyonu bekliyor  
**Tarih:** 2026-10-11

`RecordingPitchEvidence` `PitchAnalysisResult` değildir: periodicFrameRatio tüm full-frame sayısını kullanır, elapsed-time coverage/human voiced ratio değildir. Hiç frame yoksa oran null, analiz edilmiş sessizlikte 0. Tek accepted frame'de dispersion null; ≥2'de population log-frequency std-dev, octave shifts korunur. Örtüşen pencereler bağımsız örnek/başarı denemesi sayılmaz. Representative lower median gerçek gözlenmiş Hz'dir; iki oktavın ortasına hayalî nota üretmez. Buna rağmen tek nota/ezgi segmentleme veya ses kimliği kanıtı değildir.

Kayıt bütçesi 8–48 kHz/10 sn/512 frame; target bağımsız detector defaults sabit, version config dahil. Regular half-hop + gerekirse tek end-anchor (tail sıfır doldurulmaz/atlanmaz); counts duration weighted değil. Native worker bounded snapshot/tek active iş; UI'da DSP fallback yok. [Dart Isolate.run resmi sözleşmesi](https://api.dart.dev/dart-isolate/Isolate/run.html) incelendi. Browser desteklenmez; worker hard cancel yok. Session owner eski sonuçları epoch ile reddetmeden capture/UI'ya bağlanmaz. Mevcut öğrenci başarı rubriği/toleransları değiştirilmedi.

**2026-11-25 ek notu:** Native worker artık tek işlik duraklatılmış isolate
başlatır ve isteğe bağlı hard cancel sunar. Yerel kayıt laboratuvarı bunu
silme, kesinti ve kapanışta kullanır; epoch koruması devam eder. Bu değişiklik
diğer oturumların yaşam döngüsü veya fiziksel cihaz performansı için kabul
kanıtı değildir.

**2026-11-26 ek notu:** Deneysel tek ses oturumu da sahip olduğu worker'ı
iptal, ses kesintisi ve kapanışta durdurur. Bu, puansız tanı sözleşmesini
ve kayıt silme sırasını değiştirmez.

## ADR-021 — Kalibrasyon ve kayıt kalite kapısı skordan önce

**Durum:** Kod/fake/widget testli (CAL-01); cihaz eşik doğrulaması (CAL-02) bekliyor  
**Tarih:** 2026-10-11

Ürün oturumunda her cevap kaydı pitch analizinden önce `CaptureQualityAssessor` kapısından geçer. Yalnız `usable` analiz edilebilir; sessizlik, kırpılma, düşük SNR, yetersiz etkinlik, referans kuyruğu şüphesi, geçersiz/kısa giriş ve eksik/bayat kalibrasyon **nötr yeniden deneme**dir, öğrenci hatası veya sıfır puan değildir. Kalibrasyon route imzası, sample rate ve yaşa (30 dk hipotezi) bağlıdır; biri değişince geçersizdir. iOS aktif route bildirir; Android yalnız mevcut cihaz listesini verdiği için route `inferred` olur ve politika `unverified` döner. Hoparlör+mikrofonda tek ses `sequentialOnly`: referans bitmeden cevap penceresi açılmaz ve ilk 150 ms içindeki enerji referans kuyruğu sayılır. Ritim her route'ta bağımsız ölçülmüş gecikme ister; ölçülmemiş gecikme sıfır kabul edilmez ve cevap otomatik kaydırılmaz. Hoparlörde rehberli koro partisi desteklenmez.

Eşikler (−45 dBFS taban, 12 dB burst yayılımı, 10 dB etkinlik marjı, 0,4 sn etkinlik, 15 dB SNR, %0,1 kırpılma, 150 ms tepki) **benchmark öncesi kayda geçirilmiş hipotezlerdir**; cihaz sonuçlarına bakılarak gevşetilmez, değişiklik gerekçeli ADR ister. Enerji etkinliği insan sesi tespiti değildir; VAD-01 ayrı iştir. Lab kalibrasyonsuz çalışabilir ama SNR/taban null ve etiketlidir.

## ADR-022 — Misafir-önce uygulama kabuğu ve yerel profil

**Durum:** Kod/widget testli (SHELL-01); kullanıcı testi (UXR-01) bekliyor  
**Tarih:** 2026-10-11

İlk değer için hesap yok (ADR-004 uygulaması): uygulama yükleniyor → hedef seçimi (konservatuvar/temel/koro) → home. Profil yalnız hedef ve oluşturma zamanını, uygulamaya özel dizinde atomik (temp + rename) JSON olarak tutar; e-posta, ses veya cihaz kimliği yok, sunucuya gitmez. Bozuk profil sessizce silinmez veya üzerine yazılmaz; yeniden dene ve açık “profili sil ve yeniden başla” sunulur. Home yalnız gerçekte var olanı gösterir: Deneysel (ses/ortam kontrolü), Simülasyon (tek ses sonuç örnekleri), Kayıt bekleniyor (2/3/4 piyano), Henüz yok (planlananlar). Ayarlar satın alma/abonelik/hesap olmadığını açıkça söyler. Sonuç renk token'larında yanlış oktav başarı rengi, geçersiz ölçüm hata kırmızısı değildir; 4,5:1 metin kontrastı birim testlidir. Tasarımın nihai kabulü kullanıcı testine bağlıdır.

**2026-10-20 ONB-01 eklemesi:** İlk hedef seçimi draft olarak günlük
5/12/15 dakika adımına gider; kaydet veya süreyi değiştirmeden devam ile home.
Süre mevcut ayrı preferences schema1'inde kalır; profil şeması değişmez.
Settings hedef değişimi ve eski profiller bu adıma zorlanmaz. Süre başarı/
garanti değil, değiştirilebilir planlama tercihidir; UXR-01 açık.

## ADR-023 — Gecikme tahmini diagnostic; düzeltme ayrı fiziksel kapı

**Durum:** CAL-03a sentetik kod-testli; CAL-03b/cihaz ölçümü bekliyor.
**Tarih:** 2026-10-11, 21:40 TRT

`LatencyEstimate` LatencyCalibration değildir; otomatik conversion, öğrenci
skoru veya count-in açma yolu yok. Gözlenmiş ortak monoton saat gereklidir;
play() çağrısı/scheduled timestamp fiziksel duyulma anı sayılmaz. Trial eşleme
adapter sorumluluğudur; estimator öğrenci cevaplarından eşleme/shift üretmez.
Tap alignment insan motor yanlılığını içerir. Loopback output+capture+fiziksel
yayılım toplamını ölçebilir; bu toplam output→touch pipeline düzeltmesi olarak
taşınmaz. Bağımsız fiziksel protokol, clock mapping ve ölçüm belirsizliği gerekir.

Kod bütçesi 8–64 trial, 0–500 ms offset, JS-safe mikrosecond timestamp ve
strict chronology. Hipotezler: raw MAD≤5 ms, interpolated P90−P10≤20 ms,
retained≥8, rejected≤%25. Outlier uzaklığı max(10 ms, 3×1.4826×MAD).
Ham dağılım trimming sonrası saklanır; bozuk/negatif/oversize tail tüm batch'i
reddeder. Bu değerler öğrenci rubriği değildir, cihaz kabulüyle doğrulanmamıştır;
sonuçlara bakılarak gevşetilmez. Kaynak korunur; correctionEnabled her zaman false.

## ADR-024 — Solfej yaklaşımı: hareketli do

**Durum:** Kullanıcı kararı (2026-10-11); kod INT-01a'da uygulandı, eğitimci terminoloji onayı bekliyor
**Tarih:** 2026-10-11

Derece/aralık çalışmalarında **hareketli do** kullanılır: “do” her zaman o anki tonun ilk sesidir; ton soru başına değişir, böylece mutlak nota adı ezberi yardım etmez. Cevaplar hece (re, mi, fa, sol, la, ti, do') ile, aralık adı (büyük 2'li … tam 8'li) ikincil etiket olarak verilir; iki terminoloji karıştırılmaz. Mutlak nota adları (C4, Do4) yalnız tek ses/oktav gibi mutlak yükseklik görevlerinde kalır. İleride sabit do kullanan kurum şablonu gerekirse ayrı içerik sürümü ve açık etiketle eklenir; mevcut sonuçlarla aynı cohort'ta karşılaştırılmaz.

## ADR-025 — 12TET hedef metadatasının tutarlılığı

**Tarih:** 2026-10-14. **Durum:** REL-06a kod/test; gerçek sample QA değil.

ExerciseProtocol'un 12TET beyanında her absolute target scientific C4/C#4/Db4
biçiminde olmalı (MIDI0–127). A4×2^((MIDI−69)/12) ile suppliedHz kontrol edilir;
absolute ≤0.005000001Hz yalnız iki ondalık yuvarlanmış metadata'yı korur.
Bu pay student/acoustic başarı rubriği değildir; 50cent/25cent/voiced gate aynı.
Enharmonic boundary octave carry uygulanır, wrong-octave folding yok. JSON v1
alanları değişmez, yeniden kuruluş aynı stricter guard'ı uygular. Legacy const
Exercise/mocked demo korunur; mevcut prototype metadata fallback üretilmez.
Movable-do cevap heceleri absolute target label yerine geçmez. Bu doğrulama
real sample tuning/clock/frequency, lisans, voice/device veya educator approval
kanıtı vermez; bu kapılar ayrı. Yeni reader'lar malformed hedefi sessiz düzeltmez.

## ADR-027 — Yerel günlük bildirim ve inexact Android zamanlama

**Tarih:** 2026-10-21. **Durum:** REM-01c kod/test/build; fiziksel cihaz QA bekliyor.

Günlük çalışma hatırlatması push veya sunucu yerine cihaz içi
`flutter_local_notifications` ile kurulur. Cihazın IANA bölgesi
`flutter_timezone`, DST güvenli takvim zamanı `timezone` ile belirlenir. Plugin
başlatılırken izin istenmez; yalnız kullanıcının saat seçip açması izin akışını
başlatır. Reddedilen izin sahte başarı üretmez ve OS bildirim ayarlarına açık
eylem sunar. Coordinator'ın native başarıdan sonra persist, persist hatasında
rollback ilkesi korunur.

Android'de dakikası dakikasına garanti gerektirmeyen çalışma alışkanlığı için
`inexactAllowWhileIdle` seçildi. Böylece `SCHEDULE_EXACT_ALARM`/
`USE_EXACT_ALARM` ve mağaza denetimli alarm yetkisi istenmez; OEM pil yönetimi
nedeniyle teslimat sapabileceği kullanıcı/QA sınırı olarak kalır. Tek kanal v1
ve tek sabit notification id kullanılır. Android reboot receiver ve iOS delegate
yerel yeniden zamanlama/sunum için bağlıdır. Build başarısı teslimat kanıtı
değildir; gerçek izin, saat, reboot, DST ve pil davranışı fiziksel iki platformda
geçilmeden özellik doğrulandı sayılmaz.

## Mevcut kararları değiştirme sınırı

Şu kararlar benchmark veya kullanıcı görüşmesi olmadan değiştirilmemeli:

- Pitch motorunun başarı toleransı.
- Ham ses saklama politikası.
- İlk hedef kullanıcı.
- Aboneliğin ücretsiz sınırı.
- Öğretmen ürününün MVP’ye girip girmemesi.

## ADR-026 — Arayüz yönü A+C (Yol + Atölye) ve gerçek veriye bağlı ses görselleri

**Tarih:** 2026-10-14 · **Karar veren:** kullanıcı (taslak seçimi)

Rakip kalıplarına dayanan üç taslaktan A (Duolingo Music / Simply Piano tipi
beceri yolu, kalın düğmeler, alttan açıklama paneli) ile C (EarMaster /
ToneGym tipi ince kartlar, veri etiketleri, kanıt odaklı sonuç ve rapor)
birleştirildi. Platform yazı tipleri (SF Pro / Roboto) kullanılır: Dynamic
Type, yerel işleme ve indirmesiz çevrimdışı çalışma için. Ses görselleri
yalnız gerçek veriye bağlanır: dinlemede çalınan WAV'ın kendi zarfı ve
örnekleri, kayıtta mikrofonun gerçek dBFS düzeyi. Görsel hiçbir zaman nota
doğruluğu veya puan ima etmez; hareket azaltma ayarında durağan gösterilir.
Sınırlı süreli animasyonlar (kare saatiyle), sonsuz döngü yok. Ölçüt,
tolerans ve skor kuralları değişmedi.

## ADR-028 — Mikrofon reddinde açık OS ayarları kurtarması

**Tarih:** 2026-10-21. **Durum:** SHELL-02 kod/test/build; fiziksel cihaz QA bekliyor.

Mikrofon izninin sahibi kayıt backend'i olarak kalır; ekran yüklenirken izin
istenmez. Tek ses, ezgi veya laboratuvar açık bir ret aldıktan sonra ortak kart
yalnız kullanıcının dokunuşuyla uygulama ayarlarını açar. Ayarların açılması izin
verildiği anlamına gelmez; kullanıcı döndüğünde kayıt eylemi izni yeniden
kontrol eder. Platform false/exception sonucu başarı gibi sunulmaz.

Adapter için MIT `permission_handler` 12.0.3 seçildi. 13.x compileSdk37 istediği
ve mevcut AGP9.0.1 en fazla36 önerdiği için platform araç zinciri yükseltilmeden
alınmadı. Android pasif status kalıcı reddi kesin ayıramadığından ürün sahte bir
kalıcı-ret sınıflaması üretmez; ayar eylemi gerçekleşmiş her ret sonrasında
güvenli çıkış olarak görünür. Fiziksel iki platform testi kabul kapısıdır.

## ADR-029 — Başlangıç kontrolü seviye üretmez

**Tarih:** 2026-10-22. **Durum:** SHELL-03a kod/test; SHELL-03b eğitimci/pilot bekliyor.

İlk kullanımda hızlı değer için yalnız mevcut güvenilir dokunma kaynaklı üç
egzersiz kullanılır: tiz/pes, düzenli puls ve ilk hareketli-do derece turu.
Mevcut scorer/cohort korunur; yeni eşik veya birleşik skor tanımlanmaz. Geçersiz
tur nötr yeniden denemedir, tek güçlü tur mastery değildir ve ölçülemeyen ses
üretimi/ezgi/çok sesli alanlar bilinmiyor kalır.

Eğitimci onaylı seviye bantları ve öğrenci kabul verisi olmadığı için domain'de
“başlangıç/orta/ileri”, konservatuvara hazır veya kabul puanı üreten bir alan
bulunmaz. UI yalnız üç turun durumu ile ilk çalışma odağını açıklar. Bu sınır,
SHELL-03b dış kapıları geçmeden gevşetilmemelidir.

## ADR-030 — “Devam et” tamamlanmış kanıttan yeni tur açar

**Tarih:** 2026-10-22. **Durum:** SHELL-04f kod/test; cihaz/offline kabulü açık.

“Kaldığın yerden devam” yalnız desteklenen güncel kohorttaki en son tamamlanmış
yerel denemeyi işaret eder. Kullanıcı dokunduğunda aynı egzersiz yeni bir turla
başlar. Yarım soru, rastgele tur durumu, player, ses buffer'ı, mikrofon route'u
ve izin durumu saklanmaz veya geri yüklenmez. Gelecek tarihli ve sürüm/provenans
eşleşmeyen kanıt fail-closed davranır. Böylece ürün devamlılık sunarken otomatik
ses/kayıt veya sahte ölçüm riski yaratmaz.

## ADR-031 — Yerel taşımada yalnız cihazdan bağımsız tercihler bulunur

**Tarih:** 2026-10-24. **Durum:** DATA-03c kod/test; gerçek iki cihaz QA açık.

Pano belgesi günlük çalışma süresi ve haftalık hedefi taşıyabilir. Hatırlatma
saati, notification izni/schedule ve titreşim yeni cihaza uygulanmaz; bunlar
platform izni, saat dilimi ve erişilebilirlik tercihine bağlıdır. V1 belgeleri
okunur, yeni belgeler strict v2 olarak yazılır.

Geçmiş ve tercih ayrı atomik dosyalardır. Sonuç batch'i önce uygulanır;
ardından tercih yazımı başarısız olursa bu kısmi durum kullanıcıya açıkça
bildirilir. Hesap/outbox/backend kararı olmadan cross-store transaction veya
bulut senkronu taklit edilmez.

DATA-03d ile yalnız başarılı tercih yazımı process-local revision artırır.
Bugün görünümü bu sinyalle cache'ini yeniler; Navigator/Home kimliği korunarak
seçili sekme sıfırlanmaz. Revision kalıcı senkron sürümü veya hesap revizyonu
değildir ve geç kalan eski async okumalar generation kapısıyla elenir.

## ADR-032 — Kulak eğitimi ikizi ana deneyim; Koro Atölyesi ayrı kategori

**Tarih:** 2026-10-29 · **Durum:** kısmen yerine geçti (ADR-033: tasarım ve akış farklılaştırıldı)

**Karar:** Uygulama girişi `TrainerApp` (5 dinleme eğitmeni: Öğren yolu + Pratik, istatistik, sıralama, ayarlar, kalıcı 30 adımlı onboarding). Resonia'nın mikrofon/perde çekirdeği ve deneysel tekrar ekranları “Koro Atölyesi” kategorisinde toplanır. Eski `ResoniaApp` kabuğu korunur ama açılışta kullanılmaz.

**Gerekçe:** Kullanıcı referans uygulamanın akışını birebir istedi; koro hazırlığı ayrı modül olarak eklenecekti.

**Sınırlar:** Marka/ad kopyalanmaz; ödeme, sahte yorum/istatistik, sahte lig oyuncusu yok. Dinleme quiz'leri yalnız dokunma cevabıdır (`touch`), mikrofon skoru değildir. Ses aralığı testi kalite kapısından geçmeyen kaydı “ölçülemedi” sayar; parti önerisi taslaktır. 2/3/4 sesli tekrar kayıtlar gelene kadar kapalı. Dinleme quiz sonuçları ayrı JSON'da tutulur, `ResultHistory`/mastery'ye yazılmaz (ritim ekranları kendi geçmişine yazmaya devam eder).

## ADR-033 — Referans uygulamadan farklılaşma: koro öncelikli Resonia deneyimi

**Tarih:** 2026-10-29 · **Durum:** kabul (kullanıcı isteği: "kopya ibarelerini değiştirelim, tasarımı ve özellikleri farklılaştıralım")

**Karar:** Eğitmen modülü referans uygulamanın görünümünü ve akışını taşımaz. Görsel kimlik Resonia A+C markasına geçti (indigo ana renk, güneş sarısı seri, beceri başına ayrı vurgu, alt kenarlı "chunky" buton, ince çizgili kartlar). Sekmeler Bugün / Koro / İlerleme / Ayarlar; Koro Atölyesi birinci sınıf sekme. 30 adımlı onboarding kaldırıldı; yerine 8 adımlı koro akışı (rol, parti, odak, nota adı, günlük süre, hatırlatma, plan). Sıralama/lig ekranı, istatistik kilidi, kullanıcı adı ve topluluk panosu kaldırıldı; yerine koro temalı yerel seviye kartı. Yeni özellik: seçilen parti (SATB) ders sesini öğrencinin aralığına taşır (tenor/bas bir oktav pes). Belirgin çeviri ifadeler Resonia diliyle yeniden yazıldı.

**Sınırlar:** Parti yalnız çalma register'ını değiştirir; skor/tolerans/rubrik değişmez. Ses aralığı testindeki parti önerisi taslaktır; "partim olarak kaydet" kullanıcının seçimidir. Ders/quiz mekaniği (öğren-pratik, tanı/evet-hayır/bul soru tipleri, kontrol noktası) türün yaygın kalıplarıdır ama hâlâ referansa işlevsel olarak yakındır; mağaza öncesi ek farklılaşma ve referans sahibinin onayı ayrıca değerlendirilmelidir. Hukuki uygunluk görüşü değildir.

## ADR-034 — Ders, quiz ve müfredatta referanstan tam ayrışma

**Tarih:** 2026-10-29 · **Durum:** kabul (kullanıcı: "arkadaşımla ileride sorun yaşarsak diye benzerlik olmasın")

**Karar:** ADR-033'te kalan işlevsel benzerlikler de değiştirildi. Müfredat el yazımı düğüm listeleri yerine Resonia'nın kendi koro odaklı sırasıyla üretilen "Basamak" merdiveni (her basamak bir yeni öğe + karışık tekrar, üç basamakta bir "Ara durak", bölge/yön çalışmaları, "Konser provası"). Şarkı kancaları ve öznel "his" metinleri kaldırıldı; yerlerine solfej örnekleri ve teori formülleri (yarım ses sayısı, T/Y adımları, akor yapısı) geldi. Ders akışı Dinle → Söyle (ölçülmez) → Ayırt et. Quiz: dinleme diski ve süre halkası, yalnız sorunun seçenekleri, soru başına kanıt şeridi, satır içi karşılaştırma; dalga animasyonu, kulak sıfırlama sesi, ekran çerçevesi geri bildirimi, ipucu gizleme sorusu kaldırıldı. Yol ekranı + Öğren/Pratik penceresi tek Beceri sayfasında birleşti. Oturum sonu tek kanıt kartı; seri kutlama penceresi yok. Beceri istatistiği ısı haritası/eğilim yerine zayıftan güçlüye tablo.

**Sınırlar:** Kulak eğitiminin genel türü (nota/aralık/akor/dizi/kadans tanıma, puan, seri) bu kategorideki tüm uygulamalarda ortaktır ve kimsenin özel ifadesi değildir; kod, metin, görsel düzen ve ders sırası artık Resonia'ya özgüdür. Hukuki görüş değildir.

## ADR-035 — Personal ana kimlik; Koro davetli ayrı modül

**Tarih:** 2026-10-30 · **Durum:** kabul (kullanıcı: "koro modülü ayrı, ses nefes eğitimi vs bunlar tüm kullanıcılar için olacak"); IA-01/ONB-03 ile uygulandı (2026-10-30): Ses sekmesi, kişisel onboarding, atlanabilir aralık; koro modülü henüz yok. ADR-033'ün koro öncelikli sekme/onboarding kararını kısmen yerine geçer.

**Karar:** Tek uygulama ve tek hesap. Resonia Personal (nefes, ses aralığı, kulak, ritim, ezgi, günlük rota, Free/Pro) herkes içindir. Resonia Choir ayrı modüldür: bir koroya davetle katılınca görünür; şef işleri web panelindedir. Bugünkü Koro Atölyesi araçları Personal'ın “Ses” bölümüne taşınır. Koro ödevindeki zorluk Personal egzersizine köprülenir; ilk sürümde şefin etiketiyle, otomatik tespitle değil.

**Sınırlar:** Choir C1 kayıtları puanlanmaz; otomatik değerlendirme BENCH-01/VAD-01/CHOIR-01 kapılarından önce açılmaz. Sunucu, hesap, upload, web yayını ve ödeme ayrı kullanıcı yetkisi ve ADR ister. Plan: [PRODUCT_PLAN_PERSONAL_CHOIR.md](./PRODUCT_PLAN_PERSONAL_CHOIR.md).

## ADR-036 — Koro modülü önce cihazda: sunucusuz çalışma ve tek telefonda eşlikli kayıt

**Tarih:** 2026-10-30 · **Durum:** kabul (kullanıcı: "bu geliştirmeyi de yap"; iş akışını anlattı). K2 backend kararının yerine geçmez, onu erteler.

**Bağlam:** Kullanıcının korosunda şef ölçü aralığı, solfej/sözlü, son gün ve eşlik isteğiyle ödev verir; bir ödevde birden çok eser olabilir. Bugün MIDI bir cihazda çalınır, ikinci cihazla üstüne kaydedilir; şef yazıyla yorum yapar, gerekirse kendi sesiyle söyler, nefes kaçaklarına bakar. Ders kayıtları gelemeyenler için saklanır. Sunucu, hesap ve kayıt yükleme için yetki yok (AGENTS, K2).

**Karar:** (1) Modül `ChoirStore` arkasında cihazda çalışır; şef ve korist `.resonia` zip paketleriyle konuşur (koro/ödev, kayıt, geri bildirim). Paketi yalnız kişi kendi paylaşım eylemiyle gönderir; WhatsApp gibi mevcut kanallar taşır. Sunucu eklenince ekranlar değil `ChoirPersistence` ve paket taşıması değişir. (2) İki cihaz sorunu tek telefonda çözülür: MIDI uygulamada ses olarak üretilir, kulaklıktan çalar, mikrofon yalnız sesi alır, sonra tek dosyada birleşir (`accompaniedMix`). İkinci cihazda alınmış kayıt da dosya olarak eklenebilir (`imported`). (3) Hoparlörde eşlikli kayıt kapalı kalır (ARCHITECTURE `choir_practice`). (4) Kayıt puanlanmaz; nefes kaçağı dahil tüm işaretler şefindir. (5) `lib/choir/app` metinleri TR/EN; Türkçe olmayan cihazda EN.

**Sınırlar:** Paketler imzalı değildir, şekil ve tutarlılık denetlenir; kimlik CHOIR-B1 ister. Hizalama yazılım tahmini + kulakla düzeltmedir, ölçülmüş gecikme değildir (CAL-03b). Sesler sentezdir, piyano kaydı değildir (MIDI-03). Korist listesi yalnız kayıt gönderenleri bilir. Küresel ölçek, davet linki, push ve şef web paneli sunucu kararından sonradır. Divisi (S1/S2) yok.

## ADR-037 — İfade tasarım dili

**Tarih:** 2026-10-30 · **Durum:** kabul (kullanıcı 10 yön arasından 4'ü seçti: "4 güzel"). ADR-026'nın A+C görsel dilini `lib/trainer` için yerine geçer; eski `lib/app/theme` kabuğu değişmedi.

**Karar:** Ortak marka: mor + limon, Bricolage + Figtree, hap düğme, organik limon şekil (kalan gün, kayıt). Her ekranda tek ana eylem; limon yalnız en önemli eylem veya uyarıda. Platforma özgü davranış (geri, geçiş, kaydırma) Flutter'a bırakılır. Hareket gerçek veriye bağlıdır, süs döngüsü yoktur.

**Güncelleme (DESIGN-06):** İkon seti Lucide'dır (`lucide_icons_flutter`, MIT, 300 çizgi kalınlığı). Figma ölçüleri esastır; gerçek veri veya işlev karşılığı olmayan öğeler (hesap avatarı, kayıt öncesi mikrofon göstergesi, Otomatik hizala, metin yapıştırma) eklenmez, muted metin okunabilirlik için koyu kalır.

**Güncelleme:** Ana tasarım kullanıcının 18 ekranlık çıktısıdır (`design-exports/uxpilot/resonia-zip/`); renk, yazı ve şekil kararlarının yerine geçer: krem zemin, patlıcan kart, Inter + Lora. Tasarımda olup gerçek verisi olmayan öğeler uydurulmaz.

**Sınırlar:** Limon üstünde beyaz yazı kullanılmaz. Yazı tipi eklerken lisans dosyası `assets/fonts` altında kalır.

## ADR-038 — Uygulama adı Resonia

**Tarih:** 2026-10-30 · **Durum:** kabul (kullanıcı: "uygulamanın adını her yerde Resonia olarak değiştir"). Görünen ad, Dart paketi, kod adları, paket uzantısı ve `com.resonia.resonia` kimliği değişti. Eski belgelerdeki tarihsel anlatım da yeni adı kullanır; proje klasörü yolu ve dış tasarım dosya adları istisnadır. Kimlik ilk mağaza yüklemesinden sonra değişmez.

## ADR-039 — Görünen ad Vocalart, mağaza kimliği com.mennansevim.vocalart

**Tarih:** 2026-11-02 · **Durum:** kabul; ADR-038'in görünen ad ve mağaza
kimliği kararını yerine geçirir.

**Karar:** Kullanıcının son ad seçimi `Vocalart`; iOS ve Android mağaza kimliği
`com.mennansevim.vocalart`tır. Dart paket adı, iç sınıf adları, yerel veri
biçimleri, `RESONIA_CHANNEL` ve `.resonia` dosya uzantısı migration riski
yaratmamak için değişmez. Platform kimliği, test hedefi kimliği, launcher adı
ve Kotlin package yolu otomatik regresyon testiyle birlikte tutulur.

**Sınırlar:** Test yalnız repo yapılandırmasının tutarlılığını kanıtlar. Apple
Team/provisioning, Android release keystore, ilk mağaza kaydı, imzalı arşiv ve
fiziksel cihaz kurulumu ayrı yayın kapılarıdır. Tarihsel dokümanlardaki Resonia
adı kod adı olarak korunabilir; güncel kullanıcı ve yayın yüzeyleri Vocalart
olmalıdır.


## ADR-040 — Koro modülü ayrı ürün; ses grubu sorulmaz, aralık dinle-tekrar et ile ölçülür

**Tarih:** 2026-11-03 · **Karar veren:** kullanıcı (Mennan Sevim)

- **Koro modülü ayrı satılır.** Premium/Plus'ın parçası değildir; ses, nefes,
  kulak çalışması onsuz açık kalır. Amaç koristi daha iyi korist yapmak:
  çok sesli kayıt üzerine eşlik ederek söyleme ana çalışma biçimidir.
  Üyelik ekranında "Koro · ayrı" kartı var; fiyat ve mağaza ürünü yok.
- **Eşlikle öğrenme basamakları** (`PartStep`): dinle → partin önde (%80
  hız, "u") → birlikte söyle → partin kısık → partin yok. Bu,
  LEARNING_MODEL "Koro" bölümündeki rehber-azaltma sırası ve yaygın
  learning-track rutinidir (tam mix → parti baskın → parti eksik). Puan yok.
- **"Hangi ses grubusun?" sorusu kaldırıldı.** Onboarding'deki parti seçimi
  yerine atlanabilir "Ses aralığını ölçelim" adımı; ana sayfadaki bağlantı da
  ölçüme gider. Ölçülen aralık yalnız çalışma register'ını seçer; ses tipi
  değildir. Ayarlar'dan elle değiştirme kalır.
- **Aralık algoritması kullanıcının Agora testinden** (`rangeMachine.ts`,
  `matchToTarget`): piyano notası çalınır, korist tekrar eder; doğal notalar
  E1–C7, nota başına 2 deneme, önce tize sonra pese, "sınırım bu" atlaması,
  100 sent pencere / 60 eşik (±40 sent). Vocalart farkları: yanlış oktav
  **başarı sayılmaz** (web sürümü cezayla sayıyordu), kalite kapısının
  reddettiği kayıt `unmeasured` olarak ayrı tutulur, cinsiyet yerine rahat bir
  "aa" ile başlangıç notası seçilir (ölçülemezse La3).
- **Piyano notaları**: `assets/audio/piano/notes/catalog.json`
  `rightsReference` dolu olmadan hiçbir kayıt çalınmaz; o zamana kadar sentez
  piyano. Agora'daki 41 WAV hak zinciri teyit edilmeden kopyalanmadı.
  *Güncelleme 2026-12-25:* kaynakta A5–C7 adlı dosyalar bir beyaz tuş tiz çalıyor; kullanıcı onayıyla
  çaldıkları notanın adıyla alındı (B5–C7). La5 kaydı yok, Si5'ten iki yarım ses indirilir.

## ADR-041 — Koro sunucusu: Supabase meta veri + koronun Google Drive'ı dosya deposu

**Tarih:** 2026-11-10 · **Durum:** kabul (kullanıcı: "drive ana depo, notalar pdf genelde, kayıtları sadece şefler ve ses gruplarındaki koristler dinleyebilir, partisyon şefi dinledikten sonra şefe gönder diyebilsin", "tek şef", giriş Apple + Google + e-posta linki, pilot 35 kişilik kendi korosu). ADR-036'nın sunucusuz taşımasını pilotta değiştirir; K2'yi karara bağlar.

**Karar:** (1) Kimlik, üyelik, davet, ödev, durum, geri bildirim ve yetki **Supabase** (Auth + Postgres RLS + Edge Functions; bölge: başta AB planlandı, kullanıcı 2026-11-11'de var olan **ap-south-1 / Mumbai** projesi `vocalart-koro`yu seçti — veriler Hindistan'da, KVKK yurt dışı aktarım açık rızası/aydınlatma metni gerekir; bölge sonradan değişmez, AB için yeni proje + veri taşıma gerekir). Drive yalnız byte deposu: MIDI, PDF nota, kayıt, sesli not. Drive "kim kimi dinler" kuralını taşıyamaz. (2) Drive koronun kendi Google hesabıdır; şef bir kez bağlar, refresh token sunucuda (Vault) şifreli durur, kapsam `drive.file`. Koristler Drive'a dokunmaz, dosyalar kimseyle paylaşılmaz; ses `can_listen()` kontrolünden sonra Edge Function ile akar. (3) Her satırda `choir_id`; okuma yalnız onaylı üyeye, **tablo yazımı kapalı**, tüm değişiklikler rol kontrolü yapan SECURITY DEFINER fonksiyonlarla. (4) Katılım: 8 karakterlik süreli/iptal edilebilir davet kodu + aynı kodlu QR → katılma isteği → şef onaylar ve partiyi kesinleştirir. Onaysız kişi koro adından başka bir şey görmez. (5) Partisyon şefi = `leadsPart` olan korist. Kayıt önce o partinin diğer koristlerine ve partisyon şefine açıktır; şef yalnız **şefe gönderilmiş** kaydı görür ve değerlendirir. Partisyon şefi yoksa ya da kayıt onun kendisininse doğrudan şefe gider. Partisyon şefi tekrar isterken not zorunlu. (6) Herkes kimin gönderdiğini görür (durum, ses değil); taslak yalnız sahibinde; geri bildirimi korist, partisyon şefi ve (kayıt ulaştıysa) şef okur.

**Drive klasör yerleşimi (kullanıcı kararı, 2026-11-10):** `Vocalart/<Koro>/Eserler/<Eser>/{MIDI ve nota, Kayıtlar/<Parti>}` ve `Vocalart/<Koro>/Kaynaklar/{Notalar, Prova kayıtları, Diğer}`. Önce eser: şef bir eserin tüm partilerini birlikte görür, partisyon şefi yalnız kendi parti klasörüne bakar. Dosya adı tarih · ad · ödev/deneme; sesli not kaydın yanında "… · Ad notu · Korist". Bu yerleşim Drive'da insanın gezinmesi içindir; yetki yine Supabase'tedir, Drive dosyaları kimseyle paylaşılmaz.

**Sınırlar:** Drive bağlantısı ve `media` fonksiyonu yalnız yerel sunucuda gerçek Google ile denendi (2026-11-10: izin → klasörler → 6 yükleme/okuma aynı baytlarla); uygulama ekranlarından gerçek Drive akışı, uzak proje ve `.resonia`'dan geçiş yok. `drive.file` hassas/kısıtlı kapsam değil (Google Cloud'da doğrulandı); OAuth uygulaması Testing'de, refresh token 7 günde düşer, yayına alma ana sayfa + gizlilik politikası ister. Hesap silmede kişinin kendi kayıt/sesli not dosyaları Drive'dan silinir; şef önce koroyu siler (2026-11-11). Koro silinince Drive dosyaları silinmez; eser adı değişirse eski klasör yerinde kalır. Supabase/Google hesapları, alan adı ve Apple Sign In yeteneği kullanıcı yetkisi ister. Kural kaynağı: `lib/choir/domain/choir_access.dart` ↔ `supabase/migrations/20261110120000_choir_core.sql`; ikisi ayrı testlerle kilitli, birbirine otomatik bağlı değil.

## ADR-042 — Premium derslerin devamıdır; her becerinin ilk basamağı ücretsiz

**Tarih:** 2026-11-16 · **Durum:** kabul, kapı kapalı (kullanıcı: "premiıum derslerin devamı olabilir belki. ne önerirsin", ardından "bunu impelemte et").

**Karar:** Beş beceri yolunun (nota, aralık, akor, dizi, akor yürüyüşü) ilk basamağı, yani ilk "Ara durak" dahil oraya kadar olan dersler ücretsizdir; sonraki basamaklar Premium'dur. Kural `lib/trainer/domain/pro_plan.dart` içinde `ProFeature.lessonPath` olarak durur; sınır yoldan türetilir (`ProPlan.lessonStage`), sabit dizin değildir. Kilit `LessonFlow` girişinde uygulanır (yerleştirme akışı dışındaki tüm ders girişleri buradan geçer) ve `ProLockScreen` üyelik sayfasına götürür. Tamamlanmış ders açık kalır; sonraki ara duraklar ve "Konser provası" da kilide dahildir (`isUnlocked`'ın "ara durak her zaman denenebilir" kuralından ayrı).

**2026-11-15 kararıyla ilişki:** O karar "genel kulak eğitimi ve günlük alışkanlık ücretsiz kalır" diyordu. Bu ADR onu yalnız ders yolları için daraltır: serbest çalışma, günlük rota ve ilk basamak ücretsiz kalır.

**Sınırlar:** `ProPlan.gateEnabled` kapalıdır; bugün kimse için hiçbir şey kilitli değildir. Satın alma, mağaza ürünü, fiyat ve doğrulanmış hak (PAY-01/02) yoktur; `hasPro` her zaman `false` döner ve cihazda saklanan bir bayrak değildir. Kapı, ödeme yolu kullanıcı yetkisiyle kurulmadan açılmamalıdır; açılırsa ilk basamaktan sonrası herkese kapanır. "Bir ücretsiz basamak" sınırını kullanıcı 2026-11-16'da onayladı ("Evet, kalsın"). Yerleştirme (placement) ile atlanan dersler tamamlanmış sayıldığı için açık kalır; bunun ücretli sınırla ilişkisi karara bağlanmadı. Kapı açıkken `nextNode` ücretli dersi de döndürür: ücretsiz basamağı bitiren kullanıcıda Bugün ve beceri sayfasındaki "sıradaki ders" eylemi kilit sayfasına çıkar; bu akış tasarlanmadı. Haftalık kişisel program bu kararın parçası değildir.

## ADR-043 — Premium aylık ₺99 ve yıllık ₺599,99; deneme yalnız yıllıkta; koro paketi koro başına

**Tarih:** 2026-11-16 · **Durum:** kabul (fiyat hedefi), satışta değil. İlk sürüm aylık ₺249,99 / yıllık ₺1.499,99 idi (commit `7cf521f`); kullanıcı aynı gün "aylık 99 lira olsun", "buradaki amaç biraz türkiye piyasasını düşük tutmak" dedi ve yıllık ₺599,99 ile koro başına paketi onayladı ("evet, ADR'yi güncelle").

**Karar — Premium (Türkiye):** iki otomatik yenilenen abonelik:

| Plan | Hedef fiyat | Aylık karşılığı | Deneme |
|---|---|---|---|
| Aylık | ₺99 | ₺99 | yok |
| Yıllık | ₺599,99 | ≈ ₺50 (aylığa göre ≈ %50 indirim) | 7 gün ücretsiz |

- Mağazada tek abonelik grubu/ürün: App Store'da bir abonelik grubu içinde `premium_monthly` ve `premium_yearly`; Play'de bir abonelik ürünü altında aylık ve yıllık temel plan. Plus ileride aynı grupta üst seviye olabilir.
- Fiyatlar mağazanın TRY fiyat basamaklarına en yakın değere yuvarlanır; basamaklar doğrulanmadı.
- Fiyatlar **Türkiye vitrini** içindir. Mağazalar ülke bazında fiyat verir; diğer ülkelerin fiyatı ayrı karar konusudur ve Türkiye fiyatına bağlı değildir.
- İlk satışta 3 aylık "sınav dönemi" paketi yok; sınav dönemi talebi ölçülünce yeniden değerlendirilir.
- Konservatuvar denemesi, akor kayıtları ve eğitimci onayı hazır olunca yeni kullanıcı fiyatı aylık ₺149–199 aralığına çıkarılabilir; mevcut aboneler eski fiyatta tutulabilir. Bu yalnız yön; karar değildir.

**Karar — Koro paketi:** Premium'dan ve Plus'tan ayrı kalır (ADR-040). **Koro başına** satılır ve şef (ya da kurum) öder; şefin onayladığı koristler o koronun koro özelliklerini ek ödeme olmadan kullanır. Korist başına abonelik yoktur. Koro paketi Premium'u içermez: koristin bireysel ders devamı Premium'dur. Koro fiyatı **belirlenmedi**; konuşulan hipotez ≈ ₺399/ay/koro (35 kişide kişi başı ≈ ₺11), pilot korodan (ADR-041) sonra karar verilir.

**Plus:** bu kararın dışında; eğitimci maliyeti (değerlendirme başına ≈ ₺400 varsayım) nedeniyle ₺99 düzeyine sığmaz, kaba yön ₺400–600; kota/fiyat/teslim HUM-07 pilotundan sonra.

**Gerekçe:** Türkiye pazarında düşük fiyatla ilk kullanıcıyı ve D30/haftalık çalışma verisini hızlı toplamak; bugünkü Premium değeri esas olarak "derslerin devamı" ve günlük çalışmadır, sınav içeriği henüz kayıt ve eğitimci onayı beklemektedir. Konservatuvar sınavı mevsimsel olduğundan yıllık, 4–6 ay aylık ödemekten ucuz olmalıdır. Deneme yalnız yıllıkta: aylık zaten düşük riskli. Koroda alıcı şeftir; korist başına ödeme 35 kişilik amatör koroda benimsemeyi kırar, koro maliyetini Premium'a gömmek de koroyu kullanmayan öğrenciye ödetir.

**Kaba net (varsayım):** KDV %20 ve küçük işletme komisyonu %15 ile aylık ≈ ₺70/ay, yıllık ≈ ₺425/yıl (≈ ₺35/ay) kalır; edinim, iade, destek, altyapı düşülmedi. Ücretli edinim (ör. kullanıcı başına ₺150) bu düzeyde katkıyı sıfıra yaklaştırır; düşük fiyat ağırlıkla organik büyümeyle sürdürülebilir. KDV/komisyon güncel mağaza ve vergi danışmanı doğrulaması ister. Gelir projeksiyonu değildir.

**Güncelleme 2026-11-16 (PAY-02a, CONSENT-01):** Sağlayıcı seçimi kullanıcı kararıyla yapıldı: "rotori uygulamasını incele, aynısını uygula". Rotori `main` modeli taşındı: istemcide `in_app_purchase` (StoreKit 2 + Play Billing), sunucuda Supabase `verify-subscription` (App Store Server API / Play Developer API) + `app-store-notifications` / `play-store-notifications`, `subscriptions` tablosu ve `my_entitlement()`. RevenueCat kullanılmadı. Satın alma Supabase hesabına bağlıdır (`appAccountToken` / obfuscated account id = kullanıcı kimliği); kullanıcı "Supabase hesabı açabiliriz" diyerek Premium için giriş zorunluluğunu kabul etti. Ürünler: iOS `premium_monthly`/`premium_yearly`, Play `premium` (temel planlar `monthly`/`yearly`). Hesap açılışında yaş/veli onayı (kullanıcı kararı): doğum yılı beyanı; 13 altı hesap yok; 13–17 için veli e-postasına onay linki, onaylanana kadar koro kurma/katılma ve Premium satın alma sunucuda ve arayüzde kapalı. `ProPlan.gateEnabled` kapalı kalır (kullanıcı kararı: ayrı karar). Hiçbir şey deploy edilmedi; mağaza ürünleri, anahtarlar ve sırlar `supabase/IAP_SETUP.md` ile `supabase/PARENTAL_CONSENT.md`'deki elle adımlardır.

**Uygulama sırası (her adım ayrı iş):**
1. Mağaza ürünleri (App Store Connect, Play Console) — kullanıcı yapar ya da açık yetki verir.
2. Satın alma ve hak doğrulama (PAY-02). Öneri RevenueCat (iki mağaza, makbuz doğrulama); alternatif mevcut Supabase'de Edge Function doğrulaması. **Seçim karara bağlanmadı.** Her durumda `hasPro` doğrulanmış haktan okunur, cihazda saklanan bir bayrak olmaz. Koro hakkı koro (`choir_id`) düzeyinde tutulur.
3. Üyelik ekranı: aylık/yıllık seçimi, yenileme tutarı, deneme bitişi, iptal yolu, "satın alımı geri yükle", gizlilik/koşullar bağlantıları; koro kartı şefe yönelik.
4. Kapı öncesi açıklar (ADR-042): ücretsiz basamağı bitirende "sıradaki ders" kilit sayfasına çıkıyor; yerleştirmeyle atlanan derslerin durumu.
5. Sandbox senaryoları geçince `ProPlan.gateEnabled` açılır. Canlı ödeme ve mağaza yayını ayrı kullanıcı yetkisi ister.

**Sınırlar:** Kodda fiyat, ürün kimliği, satın alma ya da hak yoktur; üyelik ekranı "Fiyat henüz belirlenmedi" ve kapalı düğmeyle kalır, kapı kapalıdır. Bu ADR satışa açma yetkisi vermez.

## ADR-044 — İlk kurulum sonrası birincil aralık kancası

**Tarih:** 2026-11-18 · **Durum:** GROW-03a kod/test tamam; doğrudan ilk
60 saniye ve cihaz kabulü açık.

**Karar:** Günlük hedef ve süre kurulumu korunur; Hazır ekranındaki tek
birincil eylem mevcut dinle-tekrar et aralık testini açar. Seviye testi, ilk
çalışma ve ana sayfa ikincil çıkışlardır. Onboarding tamamlanmadan route
açılmaz. Mikrofon izni route geçişinde değil, aralık ekranındaki açık `Başla`
eyleminde istenir. Kullanıcı geri dönerse Bugün ekranına gelir; tamamlanmamış
test aralık, ses tipi, puan veya ilerleme yazmaz.

**Gerekçe ve sınırlar:** Bu, GROWTH G1'e güvenli bir geçiş dilimidir ve
ADR-022/ONB-01'in hesap gerektirmeyen, izin-öncesi kurulumunu korur. Açılıştan
doğrudan aralık testine gitmez ve test 10 saniyelik değildir; “ilk 60 saniyede
aha” iddiası için ayrı ürün kararı, gerçek cihaz zamanlaması, mikrofon
doğruluğu ve kullanıcı ölçümü gerekir. Sonuç ses tipi veya sağlık ölçümü
değildir; ADR-040 ve cihaz/benchmark kapıları değişmez.

## ADR-045 — Aralık sonucu etiket değil ölçüm bağlamıdır

**Tarih:** 2026-11-18 · **Durum:** GROW-04a kod/test tamam; kullanıcı kabulü
açık.

**Karar:** Deterministik 0–100 değer “eşleme göstergesi” diye adlandırılır;
yetenek, başarı derecesi veya ses tipi değildir. Yayımlanmış aralık bantları
sonuç kartında kullanıcıyı “dar”, “ortalamanın altında/üstünde” diye
etiketlemez. Ana kart ölçülen yarım ses genişliğini ve koşulların sonucu
değiştirebileceğini anlatır. Araştırma bağlamı yalnız açıklama içinde,
hedef/sıralama olmadığı belirtilerek kalabilir. Oktav ve sent geri bildirimi
yargı yerine düzeltme yönünü ve denemenin aralığa eklenip eklenmediğini söyler.

**Gerekçe ve sınırlar:** Aralık tek oturum, cihaz ve ölçüm koşullarından
etkilenir; küçük araştırma örneklerini kişisel norm veya eğitim hedefi gibi
sunmak ürünü olduğundan kesin gösterir. Bu karar hesaplama formülünü, toleransı,
kişisel history'yi veya açıklanabilirliği değiştirmez. Kod testi metnin ekranda
olduğunu kanıtlar; motive edici algı, erişilebilir cihaz görünümü ve pedagojik
kabul için UXR-01 katılımcı çalışması gerekir. Ürün genelindeki skor dili bu
dilimle tamamlanmış sayılmaz.

## ADR-046 — Paylaşım linki association kanıtı olmadan yayınlanmaz

**Tarih:** 2026-11-19 · **Durum:** Yerel sözleşme ve adapter tamam; gerçek
domain/platform doğrulaması açık.

**Karar:** Aralık kartı yalnız HTTPS, exact `/range`, query/fragment/user-info
taşımayan ve AASA ile Android `assetlinks.json` doğrulamasına ait dolu operator
referansı bulunan URL'yi paylaşım metnine ve QR'a alır. Compile-time URL tek
başına yeterli değildir; verified bayrağı veya referans eksikse çıktı linksiz
kalır. URL'ye kişisel sonuç, skor, kullanıcı veya cihaz kimliği eklenmez.

**Gerekçe ve sınırlar:** QR üretmek kolay, Universal Link/App Link açılışını
kanıtlamak dış sistem işidir. Doğrulanmamış URL'yi karta basmak kırık edinim
döngüsü ve yanıltıcı kabul üretir. Yerel fixture yalnız render, fail-closed
sözleşme ve payload minimizasyonunu doğrular. Domain sahipliği, hosted dosyalar,
iOS entitlement, Android intent filter, mağaza kimliği, fiziksel tarama ve
uygulama açılışı ayrı kabul kapılarıdır; bunlar olmadan GROWTH G1 link maddesi
tamamlanmış sayılmaz.

## ADR-047 — 12 haftalık faz planı kararları: Vocalart, genel müzik eğitimi, 4 eksen özeti

**Tarih:** 2026-11-22 · **Durum:** kabul (kullanıcı soru kartında seçti);
yalnız ürün yönü, kod değişmedi.

**Kararlar:**

1. **İsim:** Vocalart kalır (ADR-039). Paylaşılan plandaki "Harmonia /
   Harmonia Pro" adları kullanılmaz; ücretli katman Premium adıyla kalır.
2. **Konum:** genel müzik eğitimi — "Duolingo kadar sürükleyici, EarMaster
   kadar profesyonel". Kulak, ritim, hafıza ve ses eşit ağırlıktadır.
   GROWTH_ROADMAP G0'daki dar niş konum ("Find your voice type & expand your
   range") ana vaat değildir; aralık testi ve paylaşım kartı edinim kancası
   olarak kalır.
3. **Premium:** iki değer birlikte — derslerin devamı (ADR-042 aynen) +
   kişisel koçluk (gelişim panosu, haftalık/aylık karşılaştırma, AI
   açıklamaları, haftalık kişisel program). Maskot karakterleri ayrı satılır
   (MASCOT-09), Premium açmaz.
4. **Deneme:** 7 gün, yalnız yıllıkta — ADR-043 ile aynı; GROWTH G1'deki
   "3 gün / haftalık $4.99" varsayımı geçersiz.
5. **Beceri ekseni:** kullanıcıya gelişim panosunda 4 eksen özeti
   gösterilir; kayıt ve müfredat yapısı değişmez. **Düzeltme (aynı gün):**
   ilk metin eşlemeyi eski `domain/models/exercise.dart` `Skill` listesinden
   yazmıştı; canlı uygulama `TrainerKind { pitch, interval, chord, scale,
   progression }` kullanır ve `TrainerKind.pitch` dokunmalı nota tanımadır
   (kulak), şarkı söyleme değildir. Gerçek veri durumu:
   - **Kulak:** beş eğitim (nota, aralık, akor, dizi, yürüyüş) — ölçülmüş
     doğruluk (`itemStats`, `days[*].byTrainer`).
   - **Ses:** yalnız aralık testi puanı (`rangeScores`, mikrofon) — ADR-045
     gereği gösterge, F0 cihaz doğruluğu kapısı açık.
   - **Ritim / Hafıza:** alkış, ritim yankısı, melodi yankısı yalnız
     basamak tutar (`clapLevel`, `rhythmEchoLevel`, `melodyEchoLevel`);
     tasarım gereği "pratik ilerlemesi", ölçüm değildir ve `passPercent`
     kullanıcıya göre değişir. Bu eksenler ölçüm kaydı eklenene kadar
     "henüz ölçülmüyor" gösterir.
   Kaynaklar (dokunma, mikrofon, pratik basamağı) tek sayıda birleştirilmez.

**Sınırlar ve riskler:** Genel konum Yousician, EarMaster, Simply Sing gibi
oturmuş rakiplerle doğrudan yarışır; GROWTH riskler bölümündeki "skor +
kimlik" farkı zayıflar, fark kişisel koçluk ve Türkçe/koro bağlamından
gelmelidir. 4 eksen özeti yalnız ölçülmüş, geçerli denemelerden hesaplanır;
bir eksenin alt becerisi ölçülmemişse eksen "bilinmiyor" kalır, iki alt
becerinin ortalaması tek başına doğrulanmış başarı sayılmaz. Eksen eşlemesi
eğitimci onayı almadı. AI açıklamaları backend üzerinden, ücretli API
kullanıcı yetkisiyle açılır.

## ADR-048 — Hata takibi Sentry; paywall menüde ve kilitli içerikte (Rotori düzeni)

**Tarih:** 2026-11-22 · **Durum:** kabul (kullanıcı: "sentry olsun, paywall
menüde olabilir ya da kilitli sesleri açmayı denerken", "karar verirken rotori
uygulamasının dinamiklerinden örnek al"). Kod tamam; DSN ve satış kapalı.

**Sentry:** Rotori `rotori-mobile` gibi: `SENTRY_DSN` verilmezse tamamen
no-op; verilirse `sendDefaultPii=false`, ekran görüntüsü, UI ağacı ve dokunma
breadcrumb'ları kapalı, `tracesSampleRate` build'den (varsayılan 0).
Rotori'den farkı: kullanıcı kimliği bağlanmaz (13 yaş altı hesapsız
kullanır), ağ breadcrumb'ları ve olaydaki `user`/`request` atılır. Ayar
anahtarı yok (Rotori'de de yok); gizlilik sayfaları ve iOS
`PrivacyInfo.xcprivacy` (CrashData, bağlı değil, izleme yok) güncellendi.

**Paywall:** Rotori'nin premium sheet'i gibi: kilitli özelliğe dokununca alt
sayfa; tek üyeliğin açtığı tüm avantajlar, dokunulan özellik en üstte;
"Planları gör" üyelik ekranına gider (satın alma, geri yükleme, "henüz
satışta değil" orada). Huni olayı `paywallViewed {feature, source}` (yerel,
opt-in araştırma günlüğü). Menü girişi Ayarlar → Premium ve Plus. Tetikler:
ders kilidi (`ProLockScreen`), koç kartı, melodi yankısında ücretsiz son
seviyeden sonrası, ritim yankısı başlangıç seviyesi, deneme sınavı. "Kilitli
sesler" bu kilitli içerik olarak yorumlandı.

**Sınırlar:** `ProPlan.gateEnabled` ve `salesEnabled` kapalı: bugün kimse
kilit veya paywall görmez. Ritim yankısı ekranı (eski `features/`) içinde
seviye seçimi ayrıca kilitlenmedi; yalnız açılış seviyesi sınırlı. Sentry
projesi/DSN kullanıcıda; gerçek olay gönderimi doğrulanmadı.

## ADR-049 — Ritim ve Hafıza turları ölçüm olarak kaydedilir

**Tarih:** 2026-11-22 · **Durum:** kabul (kullanıcı: "3 ok kaydedilsin").
Kod henüz yok; egzersiz ekranları refactor'u ile birlikte yapılacak.

Alkış ritmi, ritim yankısı (Ritim ekseni) ve melodi yankısı (Hafıza ekseni)
turları "yalnız pratik" olmaktan çıkar; tur sonucu ortak `ExerciseResult`
sözleşmesiyle, kaynağı `microphone` olarak kaydedilir ve Gelişim'deki 4 eksen
özetine girer. ADR-047'deki "Ritim/Hafıza henüz ölçülmüyor" durumu bu kod
gelince kalkar.

**Sınırlar:** Yalnız geçerli, öğrenene ait mikrofon kanıtı (F1-RESULT-01
kapısı) kayda girer; geçersiz/sessiz tur puan üretmez, null/status kalır.
Tolerans ve rubrik yeni değer uydurmaz: bugünkü tur doğru/eşleşme oranı
kullanılır, eşik değişikliği ayrı karar ister. Mikrofon onset/pitch doğruluğu
cihazda doğrulanana kadar eksen etiketi "GÖSTERGE · cihazda doğrulanmadı"
taşır; eksenler tek sayıda birleşmez.
