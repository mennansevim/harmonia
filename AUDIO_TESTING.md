# Resonia — Ses testi ve kayıt prototipi devam notu

**Güncelleme:** 2026-10-11. Bu dosya uygulanmış altyapıyı ve henüz uygulanmamış cihaz işlerini ayırır.

**2026-12-23 — AUD-DEV-02:** Kayıt, iptal ve dinleme zaman aşımında
kapatma hatası oluştuğunda eski kayıt/kalibrasyon gösterilmemeli;
yeni mikrofon/oynatıcı açılmamalı. Fiziksel iOS/Android'de
kapatıp açınca kaynağın gerçekten serbest kaldığı kontrol edilmeli.
Faz bildirimi sırasında iptal sahte kaynakta sınandı.

**2026-12-22 — CONS-02f referans/cevap:** Onaylı özel piyano
paketiyle fiziksel cihazda referans sırasında ve cevap başlamadan
önce çıkışı değiştir. Farklı imza/okunamayan prob dinlemeyi
geçersiz kılmalı ve mikrofonu açmamalı. Başarısız kaynak
kapatmada yeni kalibrasyon veya kayıt olmamalı. Sahte olaylar
gerçek ses yolu veya piyano paketi kabulü yerine geçmez.

**2026-12-22 — SESSION-01 kayıt öncesi:** İzin diyaloğu sırasında
ve referans sonu–cevap başı arasında kulaklık/çıkış değiştir.
Bilinen ses yolu değişmişse veya prob artık okunamıyorsa cevap
mikrofonu açılmamalı, kalibrasyon geçersiz olmalı. Bildirimsiz
değişim sahte kaynakta sınanır; fiziksel cihaz kontrolü açık.


**2026-12-21 — SESSION-01:** Tek nota ve ezgi sırasında ses
kaynakları kapanamazsa puan/kanıt ve tekrar dinleme oluşmamalı;
aynı ekranda tekrar kayıt açılmamalı. Ekranı kapatıp açmanın
gerçek kaynakları serbest bıraktığı fiziksel iOS/Android'de
doğrulanmalı. Sahte kapatma hatası regresyonları geçti.

**2026-12-21 — MIC-01 arka planı:** Mikrofon açılışı, sessizlik ve
cevap sırasında arka plana geç. Dönüşte sonuç veya otomatik kayıt
olmamalı. İzin diyaloğu geçişini ayrı fiziksel cihazda doğrula.

**2026-12-21 — MIC-01:** Sessizlik ve cevap sırasında cihazın ses
yolunu değiştir; geçersiz ölçüm hazır görünmemeli. Bekleyen açılışta
iptal et ve mikrofonun gerçekten kapandığını kontrol et. Cihaz kabulü açık.

**2026-12-21 — Canlı PCM akışı:** Fiziksel cihazda kayıt kesintisi,
erken akış kapanışı ve uzun kayıt bütçesini ayrı ayrı dene. Eksik
dosya veya eski kayıt yeni denemenin sonucu olmamalı; mikrofon
kapanışı doğrulanmalı. Saf PCM bayt ve sahte kesinti testleri geçti.

**2026-12-21 — Aralık kayıt biçimi:** Sahte ardışık kayıtlarda hız ve
kaynak değişimi ile boş/geçersiz PCM reddedildi. Fiziksel cihazda
gerçek örnekleme hızı ve ardışık kayıt tutarlılığı doğrulanmalı.

**2026-12-20 — Aralık teknik hata:** İki kabul edilen hedeften
sonra kayıt/PCM okuma hatası oluşursa bütün tur sonuçsuz kalmalı.
Bu davranış sahte kaynakta doğrulandı; cihaz doğrulaması açık.

**2026-12-20 — Aralık kayıtları arası ses yolu:** İlk uygun kayıttan
sonra iki hedef nota arasında ses çıkışını değiştir. Farklı imza yeni
kaydı ve önceki yarım aralık sonucunu engellemeli; açık yeni deneme
yeni yolu kullanabilmeli. Fiziksel cihaz doğrulaması açık.

**2026-12-20 — Aralık kayıt sonu ses yolu:** Rahat nota veya hedef
cevap kaydı sırasında çıkışı değiştir. Yol imzası farklıysa ses
analizi ve aralık sonucu oluşmamalı. Aynı imza fiziksel sürekliliği
kanıtlamaz; cihaz doğrulaması açık.

**2026-12-20 — Aralık kesintisi:** Fiziksel iOS/Android'de rahat nota,
referans ve hedef cevap sırasında arka plana geç veya ses yolunu
değiştir. Yarım ölçüm kaydedilmemeli, mikrofon otomatik açılmamalı;
izin diyaloğunun geçici inactive geçişi ayrıca sınanmalı.

**2026-12-20 — Aralık kayıt temizliği:** Fiziksel cihazda açılış
beklerken ve cevap alınırken ekrandan çık. Mikrofonun kapanması ve
geçici kaydın temizlenmesi incelenmeli. Stop/read/temizlik hataları
sahte kaynakla sınandı; fiziksel doğrulama açık.

**2026-12-19 — Aralık referansı:** Fiziksel iOS ve Android'de hedef
notayı yarıda kes. Yarım deneme aralık/geçmiş sonucu üretmemeli ve
cevap mikrofonu açılmamalı. Normal bitişte gerçek ses ve cevap
kayıt zamanlaması ayrıca doğrulanmalı.

**2026-12-19 — İç tempo kesintisi:** Fiziksel iOS ve Android'de
tıklar, mikrofon açılışı ve sessiz cevap sırasında arka plan veya ses
yolu/odak değişimi oluştur. Yarım ölçüm sonucu olmayacak; dönüşte
mikrofon otomatik açılmayacak. Cihaz doğrulaması bekliyor.

**2026-12-19 — Koro iç tempo:** Fiziksel cihazda metronom tıklarını
yarıda kes ve normal sonuna kadar çal. İlkinde mikrofon açılmamalı,
ikincide ses sızıntısı ve gerçek açılış zamanı ayrıca ölçülmeli.
Mikrofon durdurma hatasında tempo sonucu gösterilmemeli; kod testleri
bu davranışı sahte kaynakla doğruladı.

**2026-12-19 — Alkış ses yolu ve odak:** Fiziksel iOS/Android'de
referans ve cevap sırasında ayrı ayrı kulaklık değişimi ve ses odağı
kesintisi üret. Bildirim ulaştığında tur sonuçsuz iptal edilmeli;
otomatik mikrofon açılışı olmamalı. Bildirim teslimi henüz doğrulanmadı.

**2026-12-18 — Alkış kapatma hatası:** Sahte kaynakla cevap bitiminde
ve arka plan temizliğinde mikrofon durdurma hatası üretildi. Sonuç ve
yeni tur açılmadı. Fiziksel cihazda ses kaynağının gerçekten kapanması,
ekrandan çıkış ve yeniden açılış ayrı kabul denemeleridir.

**2026-12-18 — Alkış arka planı:** Fiziksel cihazda referans,
sayma, mikrofon açılışı ve cevap sırasında ayrı ayrı arka plana geç.
Dönüşte otomatik devam veya yarım tur sonucu olmamalı; mikrofon
göstergesi ve yeni turun güvenle başlayabildiği ayrıca kontrol edilmeli.
İzin diyaloğunun geçici inactive durumunu ayrı dene.

**2026-12-18 — Tek ses oturumu sahibi (R12, cihaz kapısı açık):**
Platform ses oturumu artık yalnız `PlatformAudioSession` üzerinden açılıyor.
Alıştırma motoru, koro kayıt motoru, ısınma ve nabız ekranı aynı olayları
ve rotayı okuyor. Kategori ve Bluetooth politikası **değişmedi**: alıştırmalar
`music` ön ayarı ile kaydedicinin varsayılan iOS seçeneklerini kullanıyor;
bunlar HFP'ye izin veriyor. Koro kayıtları HFP'yi dışarıda bırakıyor.
Fiziksel iOS ve Android'de şunlar denenmeli:
1. Her motorda arama ya da başka bir uygulamanın sesi, kulaklığın çıkarılması
   ve Bluetooth bağlanıp kopması turu durdurmalı. Puan ve otomatik devam
   olmamalı.
2. Bluetooth kulaklıkla alıştırma kaydında mikrofonun HFP hattına düşüp
   düşmediği ve bunun örnekleme hızına ve gecikmeye etkisi ölçülmeli.
   Politikanın tekleştirilmesi bu ölçümden sonra karara bağlanır.
3. Isınmada rehber kesintiyle durmalı; dönüşte "Yeniden dene" görünmeli.


**2026-12-18 — Mikrofonlu alkış:** Fiziksel iOS ve Android'de ritim,
dört sayma sesi ve başlangıç işaretini ayrı ayrı kes. Cevap mikrofonu
açılmamalı ve yeni deneme sunulmalı. Tam akışta başlangıç işaretinin
ses sızıntısı ve gerçek algılama zamanlaması ayrıca doğrulanmalı.

**2026-12-17 — Koro ezgi diktesi:** iOS ve Android'de ilk referans
sırasında arka plana geç. Dönüşte nota girişi kapalı kalmalı; yeniden
dinlemenin doğal bitişinden sonra açılmalı. Yeni ezgi önceki dinlemeyi
devralmamalı. Fiziksel doğrulama bekliyor.

**2026-12-17 — Koro ritim diktesi:** Fiziksel iOS ve Android'de ilk
dinleme sırasında uygulamayı arka plana al. Dönüşte seçenekler kapalı,
yeniden dinleme mümkün olmalı. Tam dinlemeden sonra seçenekler açılmalı;
yeni soruda önceki dinleme kullanılmamalı. Fiziksel doğrulama bekliyor.

**2026-12-17 — Ritim taklidinde doğal bitiş:** iOS ve Android'de standart
ritim, eğitim adımı ve kısa düzeltme referansını ayrı ayrı yarıda kes.
İlk dinleme geçerli sayılmamalı; tam dinlemeden sonra yarıda kalan bir
tekrar önceki geçerli dinlemeyi silmemeli. Sahte oynatıcı testleri fiziksel
duyulabilirlik veya zamanlama kanıtı değildir.

**2026-12-17 — Eğitim rotasında tek nota:** Fiziksel iOS ve Android'de
nota söyleme adımının referansını yarıda kes. Cevap kaydı, analiz ve
tekrar dinlenebilir kayıt oluşmamalı. Yeni denemede referans tamamlandığında
normal cevap akışını doğrula; sahte oynatıcı duyulabilirlik kanıtı değildir.

**2026-12-15 — C4 referansında doğal bitiş:** Laboratuvar ve tek ses
ekranında C4 çalarken sesi yarıda kes. Tamamlanma sayılmamalı; tek ses
ekranında cevap mikrofonu açılmamalı. Yeni bir denemede referansı sonuna
kadar dinleyerek normal geçişi fiziksel iOS ve Android'de doğrula.
Yerel kaydın tekrar dinleme sözleşmesi değişmedi.

**2026-12-15 — Kısa ezgide doğal bitiş:** Fiziksel iOS/Android cihazda
referansı yarıda kes; dinleme sayısı artmamalı ve mikrofon açılmamalı.
Yeni denemede referansın sonuna kadar çaldığını ve cevabın ancak bundan
sonra açıldığını kontrol et. Sahte oynatıcı testi duyulabilirliği doğrulamaz.

**2026-12-15 — Tek ses referansında zaman aşımı:** Sahte oynatıcı
tutamacı döner ancak bitiş bildirmezse 15 sn sonra oynatma durur;
mikrofon ve analiz başlamaz. Eski bitiş yeni denemeye geçmez. Klip
hazırlanması ve fiziksel cihazda bitiş sinyalinin doğruluğu ayrı konulardır.

**2026-12-15 — Tek ses kalibrasyonu ve ses yolu bildirimi:** Fiziksel
iOS ve Android cihazlarda kalibrasyondan sonra boşta iken çıkışı değiştirip
eski çıkışa dön. Bildirim ulaştığında yeni deneme referansı çalmadan ve
cevap kaydını başlatmadan kalibrasyon istemeli. Cevap sırasında değişiklik
olduğunda puansız kesinti ve yeniden kalibrasyon beklenir. Bildirimin
ulaşması veya zamanlaması sahte cihazla doğrulanmış sayılmaz.

**2026-12-14 — Laboratuvar oynatma zaman aşımı:** Sahte oynatıcıda bitiş
sinyali gelmediğinde 15 sn sonra durdurma, yeniden oynatma ve eski hata
sinyalinin yeni denemeyi bozmaması sınandı. Bu süre oynatma tutamacı
döndüğünde başlar; yerel klip hazırlama süresini sınırlamaz. Fiziksel
cihazda normal referans/tekrar oynatma ve kesinti sonrası yeniden deneme açık.

**2026-12-14 — Laboratuvar ses yolu bildirimi:** Kalibrasyondan sonra,
laboratuvar boşta iken çıkışı değiştirip eski çıkışa dön. Bildirim
geldiğinde kalibrasyon kaybolmalı; sonraki analiz yeni ölçüm olmadan
SNR göstermemeli. Aynı denemeyi tamamlanmış bir kayıt varken yap:
kayıt dinlenebilmeli. Fiziksel cihazda bildirim teslimi doğrulanmadı.

**2026-12-14 — Laboratuvar kapanış denemesi:** Ortam ölçümü ve normal
kayıt sırasında ayrı ayrı ses çıkışını değiştir. Dosya analiz ve
tekrar dinlemeye açılmamalı. Sabit ses yoluyla yeniden ölçmeyi de dene.
Fiziksel cihaz doğrulaması açık.

**2026-12-14 — Tek ses kapanış denemesi:** Kalibrasyon ve cevap
kaydında ayrı ayrı çıkışı değiştir. Kalibrasyon veya perde sonucu
gösterilmemeli; sabit çıkışla yeniden ölçülebilmeli. Fiziksel cihaz
denemesi bekliyor.

**2026-12-14 — Akor kaydında ses yolu:** Onaylı referans ve fiziksel
cihazla, kalibrasyon ve cevap kaydı sırasında ayrı ayrı ses çıkışını
değiştir. Sonuç ve kalibrasyon kalmamalı. Değişmeyen giriş/çıkışla
normal akışı da dene. Aynı rota imzası aradaki kesintileri kanıtlamaz.

**2026-12-13 — Akor tanısı:** Onaylı WAV ve fiziksel cihaz hazır
olduğunda referansı yarıda kes; sırayla söyleme açılmamalı. Yeniden
dinle; yalnız tam referans ve hatırlama aralığı sonrasında yanıt açılmalı.
Sahte oynatıcı testi gerçek duyulabilirlik veya mikrofon kanıtı değildir.

**2026-12-13 — Dinle–seç doğal bitiş:** Fiziksel cihazda ilk
referansı yarıda kes; cevap açılmamalı. Ardından referansı sonuna
kadar çal ve cevap açıldıktan sonra bir tekrarı yarıda kes. Tamamlanan
ilk dinleme kaybolmamalı, tekrar sayılmamalı. Cihaz denemesi açık.

**2026-12-13 — Dinle–seç çıkış denemesi:** İlk ölçü tanıma sorusu
çalarken geri dön. Eski sesin devam etmediğini, geçici WAV'ın
silindiğini ve geçmişte yarım tur olmadığını cihazda doğrula.
Sahte oynatıcı yalnız kapatma çağrısını ve geçmiş davranışını doğruladı.

**2026-12-12 — Dinle–seç arka plan denemesi:** Programdaki ölçü
tanıma ve süreli dizi turunda ilk referans çalarken uygulamadan çıkıp
dön. Yarım referans cevapları açmamalı ve süreyi başlatmamalı.
Yeniden dinleme yalnız kullanıcı eylemiyle başlamalı. Cihaz denemesi açık.

**2026-12-12 — Dikte çıkış temizliği:** Cihazda bir referans çalarken
ezgi ve ritim diktesinden ayrı ayrı geri çık. Sonraki açılışta eski
sesin gelmediğini ve eski geçici klibin silindiğini doğrula.
Sahte oynatıcı yalnız kapatma çağrısını doğrular.

**2026-12-12 — Dikte arka plan denemesi:** Ezgi ve ritim diktelerinde
ilk klip sürerken uygulamadan çıkıp dön. Eski çalma duyulmamalı, cevap
açılmamalı ve sınırlı hakkın düşmemesi gerekir. Yeni tam çalma ile
cevabı aç. Fiziksel cihaz denemesi bekliyor.

**2026-12-12 — Ses hazırlanırken durdurma:** Cihazda bir referansı
başlatıp açılış sırasında hemen geri dön veya başka klip seç. Eski
klip sonradan duyulmamalı ve cevabı açmamalı. Bu cihaz denemesi
bekliyor; gecikmeli sahte işlem testi akustik kanıt değildir.

**2026-12-11 — Usta ritimleri:** Fiziksel cihazda seviye 15–17'nin
12/14/16 vuruşluk karma desenlerini dinle. Yanıtın tam oynatma sonrasında
açıldığını ve tamamlanan ilk dinlemeden sonra aynı turda tekrar
çalınamadığını doğrula. Yarım kalan oynatmayı ayrı dene. Eğitimci
desenleri ve tek dinleme kuralını incelemeli.

**2026-12-11 — Ölçü tanıma:** Seviye 6'da cihaz üzerinden 2/4 ve 3/4
örneklerinin tiz ölçü başlarını ayırt edilebilir ses düzeylerinde dinle.
Soruların aynı tempoda eşit uzunlukta olduğunu; yarım kalan ilk
oynatmanın cevap açmadığını doğrula. Eğitimci incelemesi bekliyor.

**2026-12-11 — Değişen ölçü:** Seviye 14 alıştırmasında cihazdan
2+3+2+3 dizisini dinle; tiz tıkların 1., 3., 6. ve 8. vuruşta
olduğunu ve toplamın 10 vuruş olduğunu doğrula. Eğitimci bu ayrımın
işitsel olarak anlaşılır olup olmadığını incelemeli.

**2026-12-11 — Dikte tonları:** Fiziksel cihazda Sol/Fa majör ve
doğal La minör örneklerinin giriş sesini, tek nota önizlemesini ve
yanlış nota karşılaştırmasını dinle. Fa majörde Si bemol ve Sol
majörde Fa diyez girişlerini dene. Eğitimci taslak dizileri ve
ses bölgelerini incelemeli. Widget testleri bu kabulün yerine geçmez.

**2026-12-10 — Bugün / Söyle:** Fiziksel cihazda kayıtlı ses aralığıyla
sınav veya uzun başlangıç/kulak planı aç. Ana günlük akış mikrofon istemeden
isteğe bağlı kartı geçmeli; kart açıkça seçilince seviyenin puansız
alıştırması açılmalı. Kartın açılması mikrofon veya öğrenme kanıtı değildir.

**2026-12-10 — Aksak hazırlık sayımı:** Cihazda 5/8, 7/8 ve 9/8
alıştırmalarında tiz hazırlık tıklarının grup başlarını ve örneğin
ayrı girişini duyurup duyurmadığını kontrol et. 7/8 seviye kontrolünde
hazırlık tıkları duyulmamalı. Yerel PCM ve widget testleri cihaz kanıtı değildir.

**2026-12-10 — Program ritim diktesi:** Fiziksel cihazda çizim seçme ve
ölçü kurma modlarında ilk çalmayı sayım sırasında ve ölçü sırasında
ayrı ayrı kes. Cevaplar kapalı kalmalı; tam çalan bir denemeden sonra
açılmalı. Bu cihaz denemesi bekliyor; sahte oynatıcı testi akustik
duyulabilirliği doğrulamaz.

**2026-12-09 — Program ezgi diktesi:** Fiziksel cihazda sınırlı dinleme
hakkı olan bir turda, ilk çalmayı bitmeden kesip cevapların kapalı ve
hakkın aynı kaldığını; sonra ezgiyi sonuna kadar çalıp cevapların
açıldığını ve bir hakkın düştüğünü doğrula. Bu cihaz denemesi bekliyor.

**2026-12-08 — AUD-DEV-04 sonuç sınırı:** Sahte işleyici ile PCM
kaynağı, örnekleme hızı ve örnek sayısı tek tek değiştirilerek tanının
gösterilmediği ve aynı kaydın yeniden analiz edilebildiği doğrulandı.
Bu kontrol sesin kaynağını bağımsız doğrulamaz; gerçek cihaz kanıtı değildir.

**2026-12-09 — SESSION-01 sonuç sınırı:** Tek ses oturumu da aynı üç
uyuşmazlıkta kalite raporunu koruyup tanı ve perde sapmasını göstermeden
yeniden deneme sunar. Bu, sahte kayıt/sentetik PCM regresyonudur.

**2026-12-07 — İsteğe bağlı ses ısınması:** Animasyon süresi,
oynatıcı bitişinin yerine geçmez. Cihazda kesip bitirince günlük adımın
sayılmadığını; yeniden açıp bir kalıbı tamamlayınca yalnız bir kez
sayıldığını doğrula. Duyulabilirlik ve eğitimci onayı açık.
Hiç kalıp sona ulaşmadıysa bitiş metni günlük adımın sayılmadığını
göstermeli; oynatılan kalıplar ses ölçümü olarak sunulmamalı.

**2026-12-08 — Fiziksel cihazda ısınma kesintisi (bekliyor):** iOS ve
Android'de, henüz sayılmamış bir günde rehber çalarken ses odağını kes;
ayrı denemelerde kulaklığı çıkar ve Bluetooth çıkışını değiştir. Rehberin
durduğunu, kendiliğinden başlamadığını ve kalıplar atlanınca adımın
sayılmadığını doğrula. Ardından Çal'a dokunup bir rehberi sonuna kadar
dinle ve bitir; adım bir kez sayılmalı. Sahte olay testi işletim sistemi
sinyalini veya duyulabilirliği kanıtlamaz.

Günlük rota üzerinden yapılan denemede “Isınma atlandı” sonucundaki
“Bitir” sıradaki adımı açmalı; ısınma yine tamamlandı görünmemeli.

**2026-12-05 — S8–S9 akor kayıt ön kontrolü:** Belgelenen 16 üç ses
dosyasını ayrı özel kökte `reviewed_chords.json` ve `3-notes/` ile
hazırla. `dart tool/benchmark/starter_triad_preflight.dart ÖZEL_KÖK`
dosya adı/MIDI, SHA-256 ve PCM16 mono 48 kHz başlık eşleşmesini
denetler. `catalog.json` yer tutucusu değişmez. Teknik başarı kaynağı,
perdeyi, çalım kalitesini, izni veya pedagojik onayı doğrulamaz.

`dart tool/benchmark/starter_triad_preflight.dart --fingerprint ÖZEL_KÖK`
teknik denetimden sonra, her WAV hash'ini içeren manifestin sıralamadan
bağımsız özetini verir. Kullanım/dağıtım izni ve eğitimci dinleme
beyanının ikisi de aynı özete bağlanır. Özet onay veya imza değildir.

Gerçek onayları ayrı yerde doğruladıktan sonra özel kökte
`starter_triad_approvals.json` içinde `schemaVersion: 1`, `distribution`
ve `educator` nesnelerini yaz. İki nesnede de yalnız
`packetFingerprint` (64 küçük hex karakter) ve `reference` (onay
belgesinin kimlik içermeyen kısa kodu) bulunur.
`dart tool/benchmark/starter_triad_preflight.dart --check-references ÖZEL_KÖK`
teknik denetimi tekrarlayıp iki özeti eşleştirir. Komut bu dosyayı
oluşturmaz, referansın gerçek yetkiyi veya eğitmen kararını temsil
ettiğini doğrulamaz.

Onaydan önce, `dart tool/benchmark/starter_triad_preflight.dart --inventory ÖZEL_KÖK`
komutuyla 16 beklenen yol için eksik/biçim/hata durumunu, gözlenen
başlığı ve SHA-256'yı raporla. Aynı içerik olan iki dosya işaretlenir.
Bu okuma yalnız teknik adayları sayar; MIDI alanı plandır, sesin
perdesinden çıkarılmaz. Çıktı manifest olarak kullanılamaz ve dosya yazmaz.

Özel test bağlantısı tur sorularını yalnız tam doğrulanmış K5
paketindeki WAV'lara bağlar. Taklit oynatıcıyla test edilen oturum açık
eylem ve oynatıcı tamamlanması ister; kesintiyi tamamlanma saymaz.
Sentetik yedek veya uygulama aktivasyonu yok; 2/3/4 ses bankası şartı
değişmedi. Oynatıcı tamamlanması cihazda duyulabilirlik kanıtı değildir.
Özel hedef `play()` dönüşüne ek olarak `ProcessingState.completed`
ister. Duraklatma veya durdurma cevabı açmamalıdır.
Ses odağı kesilince veya çıkış aygıtı değişince yeniden dinlemek
gerekir. Cihazda çağrı ve kulaklık ayrılması senaryolarını ayrıca dene;
testte gönderilen akış sinyali bunların fiziksel kanıtı değildir.

Bağımsız QA ekranı arka plana geçişte oturumu durdurur ve ekran
kapanınca oynatıcıyı kapatır. Normal uygulamada erişim verilmedi;
tam K5 kaydıyla fiziksel dinleme ve eğitimci kabulü açık.

**Ayrı cihaz test hedefi:** Yalnız ayrılmış test cihazı/kurulumu için
`flutter run --debug -t lib/main_starter_triad_qa.dart --dart-define=STARTER_TRIAD_DEVICE_QA=true`.
Normal uygulamanın üstüne kurma. Yetkili K5 paketini test uygulamasının
geçici dizininde `starter-triad-qa/` altına cihaz geliştirme araçlarıyla
manuel koy; paket derlemeye gömülmez. S8/S9 seçildikten sonra doğrulanır.
Eksik pakette hata beklenir, sentetik ses çalmaz. Tam pakette dinleme,
kesinti, yeniden dinleme ve çıkışı fiziksel olarak dene; sonuç yerelde
kalır. Geçici dizin işletim sistemi tarafından temizlenebilir.

**2026-12-03 — Aralık pilotu:** Yerel günlük aracı aralık ve puan
tekrarlanabilirliğini ayrı raporlar. Her katılımcı için aynı fiziksel
cihazla ≥24 saat aralıklı iki izinli deneme ve eğitimci ölçümü gerekli.

**2026-12-02 — Alkış kontrol günlüğü:** `--controls` yerel kayıttaki
tetiklenen olay oranını hesaplar. Her uyaran için izinli, fiziksel
cihazda en az 20 izole olay ve gerçek dedektör günlüğü bekleniyor.

**2026-12-02 — Alkış pilotu yerel günlük:** CSV raporu WAV açmaz veya
dedektör çalıştırmaz; sağlanan kural kararlarını ve tempo oranlarını
betimler. Fiziksel cihazda gerçek alkış ve yanlış tetikleme kontrolleri
ayrıca gerekli.

**2026-12-02 — BENCH-01 ön inceleme:** `--preflight` yalnız manifest ve
etiket dosyalarını okur, toplamları raporlar; WAV bütünlüğü, gerçek ses,
rıza ve etiket bağımsızlığı bu adımda doğrulanmaz.

**2026-12-02 — BENCH-01 etiket uyumu:** Kappa geliştirme ve insan holdout
için ayrı; tam iki beyanlı etiketten hesaplanır. Ek etiketli kayıtların
uyum hesabından dışlanması raporlanır. Gerçek bağımsız eğitimci etiketleri
ve kabul eşiği doğrulanmadı.

**2026-12-02 — BENCH-01:** Perde pilotunda eksik veya çoklu hedefli insan
holdout perde etiketleri WAV açılmadan reddedilir. Hedef gerektirmeyen
sessizlik etiketinde boş hedef geçerlidir. Bu yalnız yerel şema kontrolü.

**2026-12-01 — BENCH-01:** Perde pilotunun hüküm yolunda iki ayrı etiket
beyanı gerekir. Eksik veya oybirliğiyle çelişen nihai sınıflar tanısal
raporda kalır ama PASS/FAIL vermez. İzinli gerçek ses seti ve iki bağımsız
eğitimcinin etiketlemesi henüz çalıştırılmadı.

**2026-11-30 — BENCH-01 ölçüt dosyası:** Dondurulmuş dosyada geçerli UTC
günü (`YYYY-MM-DD`) ve onaylayan beyanı olmadan değerlendirme yürütülmez.
Rapor aynı dosyanın SHA-256 özetini gösterir; bu imza, zaman damgası veya
sentetik verinin fiziksel kayıt olduğuna dair kanıt değildir.

**2026-11-30 — BENCH-01:** Perde pilotu raporu 100 etiketli insan holdout
kaydından azıyla sonuç hükmü vermez. Wilson aralıkları kayıt başınadır;
katılımcı içi kümelenmeye göre düzeltilmemiştir. Sentetik test kayıtları
pilot veya fiziksel mikrofon kanıtı değildir.

**2026-11-30 — CAL-03b JSON tanı aracı:**
`dart run tool/benchmark/latency_observation_report.dart < observations.json`
yalnız yerel stdin/stdout kullanır. Kök alanları: `schemaVersion: 1`,
`measurementId`, `clockId`, `route` (`input/output/certainty`),
`sampleRateHz`, `measuredAtUtc` (ör. `2026-11-30T05:00:00.000Z`),
`method` (`loopback` veya `tapAlignment`), `source` ve `events`.
`pair` olayı `type/reference/response` alanlarını taşır; iki uçta
`kind/timestampUs/measurementId/clockId/route/sampleRateHz/clockBasis`
zorunludur. `context` olayı `clockId/route/sampleRateHz` taşır;
`interrupt` yalnız `type` taşır. İptal veya geçersiz giriş çıkış kodu
65 üretir. Kaynak ve gözlemler dışarıdan beyan edilir; araç fiziksel
damga üretmez, ses okumaz ve cihaz doğrulaması sayılmaz.

**2026-11-30 — CAL-03b tekrar farkı:** İki kapalı serinin tanı dağılımı
ayrı kalır. Her ikisi de kararlıysa mutlak medyan farkı raporlanır.
Ses yolu imzası aksesuarın veya telefonun kimliğini kanıtlamaz; fiziksel
raporda cihaz/düzenek, bağımsız yeniden kurulum ve saat eşleme
belirsizliği ayrıca kaydedilmelidir. Sentetik test cihaz ölçümü değildir.

**2026-11-29 — CAL-03b yerel sınır:** Çiftler harici düzenek tarafından
eşlenmelidir. Başlangıç ve bitiş aynı ölçüm kimliği, ortak monoton saat,
raporlanmış ses yolu ve örnekleme hızını taşımalıdır. Aradaki reset veya
kesinti seriyi iptal eder. Sentetik testteki "gözlenmiş" etiketi fiziksel
onset kanıtı değildir. Kalan: iOS/Android cihaz, harici referans/loopback
düzeneği, saat eşleme ve bağımsız tekrarın belirsizlik raporu. Ritim
yanıtı düzeltmesi ve count-in kapalı kalır.

**2026-11-29 — SESSION-01:** Sahte kesinti testlerinde oynatıcı temizliği
bekleyen deneme ses yolu değişiminden sonra başlamaz; tekrar dinlemede
ses odağı kaybolunca oynatıcı durur ve bellek kaydı yeniden açılamaz.
Fiziksel cihazdaki kesinti sırası ve gecikme ölçülmedi.

**2026-11-28 — SESSION-01 ders kaydı:** Yerel tekrar dinleme oynatıcı
komutlarıyla sıralanır. Sahte gecikme koşullarında iptalden sonra yeni
kayıt başlamaz; okuma sırasında kesilen yanıt tekrar dinlemeye açılmaz.
Fiziksel oynatıcı/route ve mikrofon kapanma süresi ölçülmedi.

**2026-11-28 — SESSION-01:** Durum/epoch kontrolü yerel medya komutlarını
iptal ve kapanışla sıralıyor. Sahte backend testlerinde geç başlayan kayıt
siliniyor, bekleyen okuma kapanışı sıralıyor ve eski PCM DSP'ye ulaşmıyor.
Bu, fiziksel cihazda mikrofonun kapanma süresi veya veri doğruluğu ölçümü
değildir.

**2026-11-26 — CONS-02f:** 2/3/4 ses sıralı yanıt analizinde iptal,
ses yolu kesintisi ve kapanış, medya temizliği gecikse de yerel worker'ı
durdurur. Sahte/üretilmiş testler geç sonuç ve yeniden denemeyi kapsar.
Canlı kayıt kalitesi, fiziksel iptal gecikmesi ve müzikal kabul ölçülmedi.

**2026-11-26 — SESSION-01:** Puan üretmeyen tek ses oturumu da iptal,
ses kesintisi ve kapanışta yerel analiz işini durduruyor. Sahte controller
testleri geç sonuç/hata üretilmediğini ve yeni denemeyi doğrular. Fiziksel
cihazda iptal gecikmesi, mikrofon/route ve gerçek ses doğrulanmadı.

**2026-11-25 — AUD-DEV-04:** Yerel kayıt laboratuvarında silme, route
kesintisi veya kapanış, bekleyen/çalışan native kayıt analizi işini iptal
eder. Sentetik native worker ve sahte controller testlerinde iptal sonucu
skor veya hata olarak yayınlanmaz; sonraki kayıt yeniden analiz edilebilir.
Dosya okuması hâlâ kaynak kuyruğunda ve epoch korumalıdır. Fiziksel cihazda
iptal süresi, mikrofon ve route davranışı ölçülmedi.

**2026-11-25 — AUDIO-03c lifecycle takibi:** Başlangıç el sıkışmasından önce
kapanış veya sıfırlama, bekleyen tanı frame'ini düşürüyor ve idle beklemesini
bitiriyor. Geç açılan worker kapanıyor. Tracker ve pitch kartında 10
hedefli test geçti; fiziksel performans veya mikrofon doğrulaması yok.

**2026-11-25 — AUDIO-03c:** Canlı recorder PCM'inden YIN pitch gösterimi
kalıcı worker isolate'ına taşındı. Bir aktif + en yeni bekleyen frame kuralı
yük altında kuyruğu sınırlıyor; epoch/reset/close eski sonuç ve worker
sızıntısını önlüyor. Üç ekran lifecycle sonunda tracker'ı kapatıyor. Hedefli
59 test ve analiz geçti. Tam koşu 2261 + 8 skip sonrasında bu değişiklikten
bağımsız online koro `invite_qr` beklentisinde tek hata verdi; hata tek başına
da tekrarlandı. Bu yalnız tanısal görüntüdür: skor/XP/ustalık üretmez ve
fiziksel cihaz FPS/CPU/gecikme, gerçek mikrofon/insan sesi, VAD ya da akustik
kabul kanıtı değildir.

**2026-11-24 — DESIGN-32d:** Deneysel tek ses oturumunun uzun açıklaması
kaydırılabilir bilgi sayfasına taşındı. Bilgi aktif referans, kalibrasyon veya
açık mikrofon sırasında açılırsa controller iptali bekleniyor; capture ve ses
modal arkasında sürmüyor. Boşta bilgi açmak backend çağrısı yapmıyor. Hedefli
14 test ve tam kapı 2261 + 8 skip geçti. Bu fiziksel cihazda izin diyaloğu,
route, mikrofon kapanma gecikmesi, gerçek ses doğruluğu veya insan benchmark'ı
değildir; oturum hâlâ puansız ve deneysel kalır.

**2026-11-24 — DESIGN-32c:** Mikrofonsuz ses ısınması ortak egzersiz
başlığına taşındı. Bilgi sayfası açılınca çalan rehber tonu durur; sayfa kısa
ekran ve büyük yazıda kaydırılabilir. Kalıp sesleri, kişisel aralığa yerleşim,
tekrar sayısı ve mikrofonsuz/puansız sözleşme değişmedi. 23 hedefli test ve
tam kapı 2256 + 8 skip geçti. Bu fiziksel cihaz hoparlör/route, duyulabilirlik,
ses sağlığı güvenliği veya eğitimci içerik kabulü değildir.

**2026-11-24 — DESIGN-32b:** Ezgi tekrarı ortak egzersiz başlığı ve tek
sahne kartına taşındı. Bilgi sayfası mikrofonun yalnız cevap sırasında
açıldığını, sıra karşılaştırmasının cihaz-doğrulanmamış gösterge olduğunu ve
genel puan/XP/ustalık üretmediğini açıkça söyler. Ses motoru, kayıt,
segment/alignment, tolerans ve provenance değişmedi. 11 hedefli test ile tam
kapı 2233 + 8 skip geçti. Bu fiziksel cihaz, gerçek insan sesi, mikrofon
doğruluğu veya eğitimci içerik kabulü değildir.

**2026-11-24 — DESIGN-32a:** Alkış egzersizi mikrofon iznini artık referans
ve dört vuruşluk saymadan önce çözer; bekleyen/ret izin durumunda player,
count-in ve kayıt başlamaz. Nefes bilgi sayfası da mikrofonsuz rehberi
duraklatır. 25 hedefli test ve 2234 + 10 skip tam kapı geçti. Bu fiziksel
cihaz izin diyaloğu, route veya gerçek alkış algılama kanıtı değildir.

**2026-11-23 — F1-RESULT-06:** Tek ses, perde karşılaştırma, tonik/derece ve
ritim taklidi sonuç üreticileri de gerçek codec'leriyle ortak geçerlilik,
0–100 ve provenance regresyon kapısına alındı. Tek ses tanı skoru
`mock`/`synthetic`/`unverified` kaynakta görünür kalabilir ama başarı/gelişim
üretemez; geçersiz dokunma denemeleri puansızdır. 44 hedefli test ve tam kapı
2232 + 10 skip ile geçti. Bu fiziksel cihaz veya gerçek mikrofon doğruluğu
kanıtı değildir.

**2026-11-23 — F1-RESULT-05:** Uygun aralık koşusu da ortak
`ExerciseResult` v2 ve yerel history'ye bağlandı. Analyzer sürümü
take/attempt/result boyunca korunur; karışık cohort elenir. Yalnız `accuracy`
eşleme göstergesi ölçülür; `overall` ölçülmez ve
`deviceAccuracyVerified: false` kalır. Hedefli 81 test ile format/analiz
geçti; DESIGN-31a sonrasında tam kapı da 2224 + 10 skip ile geçti. Bu fiziksel
cihaz, gerçek mikrofon doğruluğu veya eğitimci kabulü değildir.

**2026-11-22 — F1-RESULT-04:** Öğrenene ait melodi ve alkış mikrofon turları
ortak `ExerciseResult` v2 ve yerel history'ye bağlandı. Yalnız melodi
`memory` / alkış `timing` göstergesi ölçülür; `overall` ölçülmez ve
`deviceAccuracyVerified` false kalır. Mock/sentetik/unverified sonuç
history'ye giremez. Bu fiziksel cihaz doğruluğu kanıtı değildir; aralık
common-result adaptörü hâlâ açıktır.

**2026-11-22 — F1-RESULT-03:** Melodi yankısı ve alkış ritminde tanı sonucu
gösterilebilir; yalnız öğrenene ait kaynak seviye, seri, tur ve deneme sınavı
tamamlanması üretebilir. Fake'te `microphone` etiketi sözleşme testidir;
gerçek mikrofon doğruluğu veya cihaz doğrulaması değildir. Ortak
`ExerciseResult` dönüşümü hâlâ açıktır.

**2026-11-22 — F1-RESULT-02:** Aralık analyzer provenance'ı artık
`RangeTake`/`RangeAttempt` boyunca korunur. Yalnız öğrenene ait kaynak tüm
ölçülmüş denemelerde mevcutsa aralık puanı, register ve tamamlanma yerel
gelişime yazılır; mock/sentetik/unverified koşu tanı amaçlı kalır. Bu kod
kapısı gerçek mikrofon doğruluğu veya cihaz doğrulaması değildir.

## Şu an kodda olan

- `ExerciseProtocol`: nota onset/süreleri ve ritim onset'leri beat biriminde; BPM, ölçü pay/payda, 12TET/A4 bağlamı, birlikte/sıralı referans, exact/anyOrder cevap, bekleme, referans dinleme kotası, ipucu/transpozisyon/eşlik politikası. Beat birimi ölçünün paydasına karşılık gelir.
- `ConfiguredExercise`: yeni katalogda metadata/mod/skill/hedef ile protokol çelişkisini reddeder. Eski const `Exercise` demo için korunur; henüz ekran/katalog bu yeni sözleşmeyi kullanmaz.
- Protokol JSON sürümü **1**, sonuç JSON sürümü **2**: aynı sürüm sayacı değildir. Protokol round-trip testi var; katalog ve sonuç persistence/fromJson/migration henüz yok.
- Recall sınavında hedef gizlidir; ipucu/transpozisyon/eşlik reddedilir. Deşifrede hedef görünür. Eşlik koro moduna özgüdür; kulaklık/route koşulu session katmanında uygulanacaktır.
- `MeasurementProvenance`: unverified/mock/synthetic/microphone + analyzerVersion. Mock pitch'in bütün senaryoları etiketli; scorer etiketi korur. Kaynağı bilinmeyen eski sonuç mikrofon sayılmaz. Gelişim cohort'u kaynak/analyzer sürümünü de karşılaştırır.
- Sonucun hedef, ölçüm, hata ve nested evidence verileri defensive deep snapshot'tır. Non-finite ve JSON olmayan evidence reddedilir; scorer bozuk sayıyı önce null'a çevirir. Standalone legacy `ExerciseError` girdisi mutable kalabilir; **sonuca alınan snapshot immutable**.
- `Pcm16Wav`: RIFF/WAVE, mono PCM16 decode/encode; gerçek Hz header'dan okunur; kısmi/uyumsuz chunk, stereo/float codec ve hatalı format reddedilir. Başlangıç destek sınırı 8–192 kHz, 120 saniye. AAC/MP3/RF64/çok kanal/resampling yok.
- Sentetik sinüs üretimi deterministik, sınırları fade'li; referans/codec testi içindir. İnsan sesi veya pitch motoru doğruluk benchmark'ı değildir.
- `AudioFixture`: kaynak, signal türü, development/holdout, gerçek Hz/sampleCount, SHA-256 metni, A4, beklenen frekanslar, hak/consent referansı ve anonim subjectGroup. Metadata manifest doğrulaması duplicate id/hash ve kişi grubunun development/holdout'a sızmasını reddeder. Sentetik veriler gerçek holdout'a giremez. Metadata JSON round-trip eklendi.
- `AudioFixtureManifest` / `AudioFixtureEntry`: sürüm 1, `mono_pcm16_wav` codec, explicit göreli WAV path → metadata eşlemesi. Boş/1024'ten büyük manifest, case-insensitive duplicate path, absolute/URL/traversal/boş segment reddedilir. Bu şema exercise protocol v1 / sonuç v2 sürümleriyle karıştırılmaz.
- `AudioFixtureLoader`: seçilmiş yerel kök altında dosya varlığı/tür/path, byte bütçesi, SHA-256, mono PCM16 header, gerçek sample rate ve sample count doğrulaması. Symlink dosya/parent ve kökten çıkan yol reddedilir. Dataset read-only'dir; eksik/bozuk dosya sessiz atlanmaz. Hatalar tipli reason/id taşır; içeriği/absolute private path'i kendiliğinden loglamaz.

**Sınırlar:** tuning metadatası nota frekansını otomatik üretmez veya isim/frekans/A4 tutarlılığını doğrulamaz. İpucu/dinleme politikası yalnız tanımdır, session sırasında kullanımı henüz kaydedilmez. Loader byte/hash/header tutarlılığını doğrular; nota etiketi, consent/hak referansının gerçek geçerliliği ve pitch doğruluğu doğrulanmaz. Ritim/ezgi provenance entegrasyonu, tuning/hint cohort ve attempt dedup bekliyor. Referans onset'leri cevap timestamp'i değildir; birlikte duyulan akor için vokal segment/alignment daha sonra uygulanır.

## Fixture loader kullanımı ve tamamlanma sınırı

1. İzinli özel dataset kökü seçilir. JSON, `AudioFixtureManifest.fromJson` ile doğrulanır; her entry `path` ve `fixture` içerir. Fixture metadata'nın tüm alanları `AudioFixture.toJson` / `fromJson` sözleşmesindedir; kaynak/partition/consent eksikse gerçek olarak çıkarım yapılmaz.
2. `AudioFixtureLoader(root: Directory(...))` tek entry için `load`, manifest için `loadManifest` sağlar. Varsayılan dosya bütçesi **4.224.044 byte**; en çok **46.080.044** olarak explicit yapılandırılabilir. Bu bir toplam dataset bütçesi değildir.
3. Manifest sequential stream'dir; ilk bozuk entry'de hata verir. Önceden teslim edilmiş entry'ler, **bütün dataset geçti** anlamına gelmez. Stream sonuna ulaşılmadan dataset kabulü verilmez; PCM örnekleri bellekte topluca biriktirilmez.
4. `LoadedAudioFixture` immutable metadata ve decode edilmiş PCM taşır; hak/etiket doğrulaması yaptığını iddia etmez. Loader dosya yazmaz/silmez, upload/export yapmaz. Gerçek insan fixture'ı bu oturumda eklenmedi.

**Güvenlik sınırı:** Manifestlerin göreli ASCII path'leri ve mevcut symlink bileşenleri reddedilir; seçilen root canonicalize edilir. Dataset okunurken aynı dosya handle'ının uzunluğu/byte/hash'i kontrol edilir. Bu, dosyaları eşzamanlı değiştiren kötü niyetli yerel süreçlere karşı kernel-level sandbox veya tüm TOCTOU yarışlarını kapatma garantisi değildir. Güvenilen, değiştirilmeyen private dataset kullanılır; opaque fixture ID'lerine kişisel bilgi koyulmaz. Web/asset/remote loader ve büyük dataset importer henüz yok.

**2026-10-11 heartbeat doğrulaması:** manifest round-trip, malformed schema/source/numeric/consent, path/duplicate/bütçe, disk dosyası missing/hash/rate/count/truncated/stereo/symlink/nested/fail-fast kontrolleri eklendi. **123 test geçti (+23)**; analyze temiz. Test dosyaları geçici klasörde sentetik üretilir/temizlenir, öğrenci kaydı değildir. Bu tur iOS build veya gerçek mikrofon testi yapılmadı.

## Referans kayıt envanteri

Agora'nın `public/sounds/piano` klasöründe **41 WAV** bulundu. Örnek olarak incelenen **C4.wav ve A4.wav: mono, 16-bit PCM, 48.000 Hz**. Diğer 39 dosyanın header/hash/süre/pitch doğrulaması yapılmadı. Bunlar piyano referanslarıdır; insan sesindeki algılama başarısını kanıtlamaz.

Repo kökünde MIT lisansı var; piyano sample'larının özgün üretici/kaynak ve üçüncü taraf hak zinciri bu incelemede doğrulanmadı. Resonia'ya ses dosyası kopyalanmadı. Envanter loader'ı, tüm dosyaların hash/header/süre/nota etiketini ve kaynak/hak referansını kaydetmeli. Dağıtılabilirlik doğrulanana kadar yerel prototip sentetik referans kullanabilir.

Gerçek insan benchmark: hedef doğru/yanlış nota, +/- oktav, sessizlik, konuşma/gürültü, kararsızlık, kısa buffer, clipping, eşlik sızıntısı. Gerçek cihaz/model/route ve kayıt koşulları ayrı manifest alanlarıyla genişletilmeli. Eğitimci etiketleri ve izinli özel depolama kullanıcı koordinasyonu gerektirir; sahte katılımcı veya onay üretilmez.

## AUD-DEV-02 — Yerel kayıt laboratuvarı eklendi; cihaz kapısı bekliyor

Kullanıcının “şimdi başlat” isteğiyle dar prototip uygulandı. Ana demo ekranının sağ üstündeki mikrofon düğmesi **Ses laboratuvarı** ekranını açar. Ekrana girince izin istenmez/kayıt açılmaz. Sentetik C4 referansı → açık kullanıcı eylemiyle izin → en fazla 10 sn WAV kayıt → header doğrulama → metadata/kendi kaydını dinleme/silme. Bu ekran skor, pitch, AI veya upload üretmez; eski mock tek ses ekranı ayrı kalır.

`AudioCapture` / `ReferencePlayback` / `AudioLabBackend` domain arayüzleri; `AudioLabController` serialized komutlar ve iptal epoch'u; `PluginAudioLabBackend` yerel dosya/record/player adapter'ı eklendi. Sample rate stop'ta WAV header'dan alınır. UI'ya yalnız sample rate/count metadata gider; PCM listesi gelişim veya AI'ye taşınmaz. Playback bitişi komut kuyruğunu bloke etmez. Eski permission/start/stop/playback callback'leri iptal edilmiş oturumu diriltemez.

Arka plan/route/focus kesintisinde kayıt iptal edilir; **otomatik resume yok**. Ön plandaki OS izin diyaloğunun inactive geçişi, kullanıcının izin isteğini yanlışlıkla iptal etmez. Route/focus event'leri audio_session ve recorder pause event'lerinden alınır; gerçek Bluetooth/kulaklık desteği doğrulanmış değildir. Kalıcı izin reddi ayrı OS durum olarak sınıflandırılmaz; izin reddi açıklaması ve manuel ayar yönlendirmesi var.

Adapter yalnız iOS/Android içindir; web laboratuvarı desteklenmez. Her instance kendi benzersiz geçici klasöründe reference.wav/recording.wav üretir; dışarıdan dönen farklı path okunmaz. İptal/replacement/close kendi kayıt dosyasını temizler. Close, bir işlem hatalansa da diğer kaynakları/dosyaları kapatmayı dener; hata gizlenerek başarı sayılmaz. İşletim sistemi uygulamayı zorla öldürürse geçici dosya silinmesini garanti eden startup orphan cleanup henüz yok. Kayıt export/share/upload yok. iOS açıklaması ve Android RECORD_AUDIO izni eklendi.

**Doğrulama:** controller ve widget fake testleri, analiz ve iOS simulator debug build. Bunlar fiziksel telefonun mikrofon/latency/izin/route testini karşılamaz. Android ortamında cmdline-tools eksik, lisans durumu unknown; Android build bu oturumda denenmedi, lisans kabulü yapılmadı.

Resmî paket sayfalarında kontrol edilen adaylar:

- [record](https://pub.dev/packages/record): mikrofon dosya/stream; WAV/PCM16, izin kontrolü, stop/cancel. İnceleme anındaki sayfa 7.1.2 gösterdi. Kurulumda Flutter/platform uyumu tekrar çözülüp lockfile'a kaydedilecek.
- [just_audio](https://pub.dev/packages/just_audio): yerel dosya/referans çalma, stop/dispose, çalma bitişini bekleme. İnceleme anındaki sayfa 0.10.6 gösterdi.

Resonia lockfile'ında **record 7.1.2, just_audio 0.10.6, path_provider 2.1.6, audio_session 0.2.4** çözüldü. Paket varlığı; latency, route yönetimi veya DSP doğruluğu garantisi değildir. Cihazda kayıt henüz yapılmadı.

### Dar dilimin kabul matrisi / kalanlar

1. Ayrı, açıkça etiketli yerel **ses laboratuvarı** ekranı; mock sonuç ekranıyla karıştırma.
2. `AudioCapture` / `ReferencePlayback` arayüzleri, fake adaptör ve coordinator testleri. İlk akış: idle → referencePlaying → idle → recording → stopping → recorded; error/cancel ayrı.
3. Sentetik C4 referansı. Çalma bitmeden kayıt açılmasın; bu laboratuvar koro eşlik politikasını temsil etmez.
4. Kullanıcı basınca mikrofon izni; kısa açıklama; ret/kalıcı ret anlaşılır çıkış. Otomatik kayıt, upload, AI veya puanlama yok.
5. En fazla 10 sn geçici WAV kaydı; format/Hz istenen config'den tahmin edilmesin, header okunup doğrulansın. Unsupported format açık hata.
6. Kaydı dinle/sil/iptal; sadece oturumun ürettiği kesin dosyaları temizle. Uygulama arka plana giderken, route değişirken ve sayfadan çıkarken kaynaklar kapansın; async eski callback yeni oturuma sızmasın.
7. iOS mikrofon açıklaması / Android izin ve minimum platform uyumu; kaynak kod ve lockfile kontrolü. Web ayrı adaptör işidir.
8. Fake test → analyze → mobil build → gerçek iOS ve Android izin/route/iptal testi. Donanım yoksa cihaz kapısı açıkça beklesin.

Sonraki AUD-DEV-03: gerçek frame analyzer, RMS/VAD/oktav regresyonları. Bu dosyadaki codec veya sentetik tone testinin geçmesi o işi tamamlamaz. Aurora görseli gerçek enerji/cents/confidence akışı sonrası bağlanır.

**Otomatik devam sırası (güncel):** Aşağıdaki frame kod alt kapısı geçti. Bounded kayıt aggregation adapter'ı → laboratuvar PCM/worker/isolate/session bağlantısı → fiziksel iOS/Android QA. Fixture loader kod kapısı testli, gerçek dataset/etiket benchmark açık. Startup orphan cleanup, kapatma hatasının kullanıcıya aktarılması ve düşük cihaz performansı bekliyor; sentetik testle insan kapısını kapatma.

## AUD-DEV-03 — Deneysel frame kod alt paketi (08:41 UTC heartbeat)

`YinPitchFrameAnalyzer`: pure Dart, target-independent YIN-style çekirdek. `PitchFrameEstimate`: status, nullable Hz/RMS dB, periodicity. Yalnız **8–48 kHz**, en çok **8192 örnek**; unsupported rate/büyük/non-finite/[-1,1] dışı PCM → invalidInput. Kısa/boş → insufficientData; fallback/özyineleme yok. Minimum pencere üç en düşük-frekans periyodu + 2 örnek, önerilen power-of-two (48 kHz'de varsayılan 4096). Resampling yok; codec'in daha yüksek rate desteği detector desteği anlamına gelmez.

DC çıkarılmış RMS, finite **−120 dB** tabanı. Varsayılan sinyal kapıları: **50–2000 Hz**, **−50 dB** sessizlik, CMNDF **0.15**, |sample|≥0.999 örnek oranı **>%1** clipping. Bunlar constructor'da doğrulanan deneysel detector ayarları, öğrenci başarı toleransı değildir. İlk eşik altı yerel minimum/parabolic lag interpolation; hedefe göre frequency seçimi yok. Kabul edilemeyen/out-of-band aday → unreliable, Hz null ve periodicity 0. Band dışı fundamental'ın subharmonik olarak bulunmaması garanti edilmez.

**Periodicity:** seçilen integer lag'de **1−CMNDF**, [0,1] diagnostic. İnsan sesi, doğru nota veya başarı olasılığı; kayıt voiced ratio veya stability değildir. Elektronik ton/eşlik/konuşma ayırıcı VAD yok. Sadece clock doğruysa Hz anlamlı; yanlış ama desteklenen sample-rate PCM'den otomatik fark edilemez. Hiçbir frame score, source veya consent üretmez. Silence/clip/invalid/unreliable öğrenciye 0 puan değildir.

`PitchDeviation`, detector'dan sonra explicit Hz ile signed **absolute cents**, nearest-octave **octaveOffset**, **pitchClassCents** residual verir. Frequency folding yok; log farkı extreme finite Hz oran taşmasını önler. Yarım oktav bağları sıfırdan uzağa yuvarlanır; nota/set matcher değildir. Yanlış oktavı başarı saymayan scorer ve 50 cents/25 cents/0.6 toleransları değişmedi.

### Doğrulama / açık kapılar

- **184 test (+61)**, analyze temiz, format **50 dosya/0 değişiklik**. İlk koşuda zero RMS dB tabanının exact floating-point farkı düzeltildi; tam suite tekrar geçti.
- 8/16/44.1/48 kHz × 65.406/130.813/261.626/440/880/1200 Hz sentetik sinüs: determinism, nota/oktav ve <15 cents regression. Zayıf temel/kuvvetli 2./3. harmonik, gain/phase/DC, +/-oktav; silence/sub-gate/3 seeded noise/clip; kısa/NaN/Inf/out-of-range/oversized/unsupported/config/boundaries.
- PCM16 encode→decode→fade dışı frame dört rate'te <5 cents synthetic regression. Yanlış-clock testi caller'ın header/route doğrulamasını atlayamayacağını gösterir. Bunlar gerçek insan doğruluk oranları değil.
- Gerçek insan/mikrofon/eğitimci etiketi, mobil build, CPU/latency ve pedagojik pilot bu tur yapılmadı. Mock ekran ve laboratuvar korunuyor; canlı DSP bağlantısı yok.

**Sonraki paket:** bounded overlap/kayıt aggregation; valid-frame denominator, silence/clip/noise abstention, log-frequency stability/raw oktav, explicit source/version. **Tek frame'den voicedRatio=1/stability=0 uydurup scorer'a bağlama.** Periodic coverage ve insan sesi/VAD iddiasını ayır; sözleşme değişirse açık sürümle. Ardından lab-owned PCM yükleme + worker/isolate/cancel/session epoch; eski frame yeni denemeye sızmasın. Senkron çekirdeği UI isolate'ında sürekli çalıştırma.

Tam YIN/best-local-estimate/temporal tracking veya Agora McLeod port'u değil. Benchmark olmadan algoritma üstünlüğü/nihai seçimi iddia edilmez. AUD-DEV-03 sadece **frame kod alt kapısı**; VAD/kalibrasyon, gerçek holdout ve cihaz kapıları açık. Aurora alanı bu kayıt/kanıt hattından sonra; lisansı belirsiz ses dağıtımı yok.

## AUD-DEV-03 — Kayıt diagnostics ve native worker (kullanıcı devam paketi)

`RecordingPitchAnalyzer`: target bağımsız, sabit frame config; **8–48 kHz, en çok 10 sn/512 frame**. DSP öncesi tüm PCM finite/[-1,1] doğrulanır, bozuk tail temiz prefix'i geçerli yapamaz. Önerilen power-of-two pencere boyundan kısa kayıtta insufficientData, padding/uydurma sonuç yok. Regular half-hop full windows; son grid endpoint kaydın sonu değilse bir full-window end-anchor eklenir. Start indeksleri yinelenmez, sampleCount/startSample ile clock-derived konumlar korunur; bunlar gerçek cihaz latency ölçümü değildir.

`RecordingPitchEvidence`: immutable full frame listesi ve tüm status count'ları, explicit source (default **unverified**) + algoritma/default-config version; PCM içermez. JSON schema 1 local export sözleşmesi; importer/persistence/upload/AI entegrasyonu yok. Status invalidInput/insufficientData/noPeriodicSignal/periodicSignalObserved; none doğru/yanlış öğrenci kararı değildir.

- **PeriodicFrameRatio:** accepted periodic frame sayısı / tüm analyzed full frame sayısı; silence/clipped/unreliable denominator'da kalır. Hiç frame yoksa **null**, analiz edilmiş sessizlik/noise'da **0**. Count based, duration weighted değil; tail anchor farklı overlap taşıyabilir. Bu human voiced ratio veya confidence değildir.
- **RepresentativeFrequencyHz:** observed Hz'lerin lower median'ı; yalnız actual accepted candidate seçilir, iki oktavın ortasına yeni nota üretilmez. Kayıt gerçekten tek nota mı, öğrenci mi veya eşlik mi olduğunu kanıtlamaz. Trace ayrıca incelenir.
- **PitchDispersionCents:** accepted log2(Hz) ×1200 değerlerinin population std-dev'i (Welford). İkiden az accepted frame'de **null**, çok stable tone'da gerçek **0** olabilir. Oktav geçişi ~1200 cents fark olarak kalır, pitch-class'a katlanmaz. Voice stability/timing/memory skoru değildir; overlap'li frame'ler bağımsız deneme sayılmaz.

`RecordingPitchWorker` async domain sınırına native `IsolateRecordingPitchWorker` eklendi: budget dışı PCM kopyalanmaz; bounded valid-size PCM await öncesi immutable snapshot, tek active iş/instance, separate top-level scope ve `Isolate.run` DSP. Hata web/UI fallback ile gizlenmez, finally busy state'i açar. Native VM testte gerçek isolate çalıştırıldı; bu düşük cihaz jank/CPU/bellek/latency benchmark değildir. Snapshot/transfer maliyeti cihazda ölçülmedi. **Hard cancel yok**; worker henüz lab/controller'a bağlı değil. Sahip session epoch ile stale result'ı reddetmeli, iptalden sonra çalışan işi/yeni worker sayısını sınırlamalı.

**Doğrulama:** 205 test (+21: 17 recording + 4 worker), analyze temiz, format 54 dosya/0 değişiklik. Dört rate/determinism/source; denominator/silence/noise/clip-tail; endpoint/immutable/no-padding/late non-finite; octave trace+dispersion ve lower median; 10 sn yüksek-rate silence bütçesi; isolate/sync JSON eşitliği, pending-input mutation, concurrent request/busy reset ve invalid input. Tüm sesler sentetik; insan fixture, gerçek mikrofon veya pilot yok. Native mobil build bu tur tekrar yapılmadı.

**Sonraki paket:** lab-owned PCM güvenli okuma, ayrı “analiz et” diagnostic görünümü ve fake-worker coordinator testleri. load/analyze sırasında delete/cancel/background/route/close; eski worker result/hata yeni kayda sızmasın. UI hiçbir periodic oranı başarı/voice gibi sunmasın. Lab stop timer'ın overshoot kabulü ile analyzer'ın strict 10 sn bütçesi aynı değildir: sınır aşımını sessiz kesme/yanlış öğrenci puanı yapma; açık tekrar/bütçe durumu gerekir. VAD, kalibrasyon, gerçek kayıt+etiket benchmark ve cihaz profili öncesi score ekranı mock kalır. Startup orphan cleanup ve shutdown error görünürlüğü de açık.

## Piyano referans hazırlama — 2/3/4 ses kod alt kapısı

Kullanıcı referans çalgısını piyano seçti. [PIANO_REFERENCES.md](./PIANO_REFERENCES.md) domain MIDI/tuning hedefi, single-clock sample mix, source/hak ve format ayrımını tanımlar. **221 test (+16)**; analyze temiz; format **58 dosya/0 değişiklik**. 2/3/4 distinct hedef/protokol ve round-trip; same-sample contribution/coherent peaks≤0.8, fade/settle, bank ordering/determinism; missing/wrong/duplicate/short/silent/rate/tuning/origin/Nyquist/metadata kapıları testli. Sinüs ve worst-case constant sinyaller sadece test, piyano sample'ı gibi sunulmadı.

Gerçek piyano dosyası/etiket/lisans, import/player/capture ve sıralı öğrenci segment/alignment yok. Settle default 250 ms yankı/latency doğrulaması değildir; yeni chord session'da playback bitene kadar mikrofonun kapalı tutulması ayrıca fake/cihaz testi ister. Bu paragrafın eski biçim sorusu kullanıcı son açıklamasıyla çözüldü: hazır 2/3/4 sesli kayıtlar klasörden çalınacak. Renderer alternatif; ana akış mevcut WAV'ı oynatır. Monofonik record median/periodic ratio chord cevabını doğru saymak için kullanılamaz. Tek ses toleransları ve cihaz/öğretmen kabul kapıları değişmedi.

**Placeholder devam paketi:** 230 test (+9), analyze temiz, format 63 dosya/0 değişiklik. Üç reserved klasör, strict null-file/null-target katalog ve yalnız JSON asset; gerçek kayıt yok. Ana ekran route'undan disabled-action placeholder; bundled load, malformed/ready/path fail-closed, immutable list, narrow/large text, load error/retry/dispose testleri. UI ses çalmaz/mikrofon açmaz/skor üretmez. Kullanıcı dosyaları getirince birlikte QA, sonra reviewed manifest/player/session; sadece dosya varlığı veya placeholder status değişimi feature'ı açmaz. Gerçek ses/telefon/mobil build kapısı bu paketle geçilmedi.

## 13:44 UTC — Lab kayıt/worker diagnostic bağlantısı

`AudioRecordingReader` yalnız backend-owned tamamlanmış kayıt; immutable PCM
snapshot ve explicit source. Plugin gerçek header mono PCM16'yı `readLabWav`
ile okur: regular-file kontrolü, aynı handle length/read/length, 4,224,044 byte
bütçe, malformed/missing/symlink reddi. Private temp sahipliği varsayılır;
kernel sandbox, kötü niyetli eşzamanlı filesystem mutation veya içerik QA değil.
Decode ve snapshot ana isolate'da; cihaz performansı ölçülmedi.

Explicit analyze: controller metadata eşleşmesini ve 8–48 kHz/10 sn bütçesini
worker öncesi doğrular. Lab'ın stop overshoot (≤11 sn) kaydı replay için korur
ama strict 10 sn analiz bütçesini aşanı açıklayıcı hata ile reddeder; truncate yok.
File load kaynak kuyruğundadır, silme/close bounded read bitişini bekler; DSP
queue dışında olduğundan silme/close hesaplamayı beklemez. Epoch eski sonuç/hata
yayınını engeller; tek active iş, iptal edilen iş bitene kadar yeni analiz kapalı.
Hard cancel yok; PCM çalışan worker belleğinde bitişe kadar kalabilir, silme
dosya/UI sonucunu temizler, anlık bellek silme garantisi değildir.

Analysis failure kayıt/replay'i korur. Sonuç ekranı nullable frekans/dispersion
ve bütün full-frame periodic oranını gösterir, VAD/nota başarısı/skor yapmaz.
Source mock/synthetic/microphone korunur; microphone kökeni doğruluk kanıtı değil.
Ana mock scorer, toleranslar, piyano placeholder, AI/upload/progress değişmedi.

**Doğrulama:** 248 test (+18: 12 controller/PCM snapshot/native pipeline,
4 temporary synthetic file IO, 2 widget/lifecycle), analyze temiz; format 67
Dart dosyası/0 değişiklik. Duplicate analysis/load cancel, stale new recording,
worker/load/playback errors, route/background/close ve narrow 320px/1.8× text;
sentetik WAV→gerçek IsolateRecordingPitchWorker 440 Hz regresyonu geçti.
Gerçek mikrofon/insan kaydı/mobil build veya pedagojik pilot çalıştırılmadı.
Sonraki kalibrasyon/route sözleşmesi, VAD/cihaz benchmark, startup orphan cleanup
ve shutdown-error UI kapıları açık; üstteki “henüz bağlı değil” notları tarihsel.

## CAL-01 — Kalibrasyon ve kayıt kalite kapısı (2026-10-11)

**Kodda:** `lib/domain/audio/capture_quality.dart` — 20 ms çerçeve RMS (dBFS); noise-floor = medyan, burst = %90 persentil; 1,5–5 sn kalibrasyon. Kalite kapısı sırası: geçersiz/oran/süre → kısa → desteklenmeyen route → kalibrasyon gerekli → kırpılma → sessizlik → etkinlik yok → referans kuyruğu (yalnız `sequentialOnly`) → yetersiz etkinlik → düşük SNR → usable. Lab `calibrateNoiseFloor()` 2 sn sessizlik kaydeder, ölçer ve kaydı siler; cevap analizinde rapor `requireCalibration: false` ile hesaplanır ve ekranda “insan sesi tespiti değildir” uyarısıyla gösterilir. Route, kayıt başlangıcında alınır; probe hatası `unknown`/`unverified`.

**Testler (31 yeni):** 16 domain (route politikası, sentetik sessiz/gürültülü oda, konuşma burst'ü, kırpılma, kısa/NaN/aşırı uzun, route/rate/yaş geçersizliği, ton SNR'ı, eksik/bayat kalibrasyon, sessizlik/kısa blip/düşük SNR, hoparlörde erken enerji vs kulaklık, latency sözleşmesi), 4 route eşleme, 10 controller (kalibrasyon kaydının silinmesi, route bağlama, route değişimi/süre dolumu, probe hatası, kesinti iptali, izin reddi, metadata uyuşmazlığı, okuyucusuz backend), 1 widget (320px/1,8× kalibrasyon → kalite raporu), shell testleri ayrı. Hepsi sentetik/fake; oda akustiği, gerçek mikrofon AGC'si veya cihaz gecikmesi değildir.

**CAL-02 cihaz protokolü (yapılmadı):** Her cihaz × route (hoparlör, kablolu, Bluetooth, varsa USB) için: (1) sessiz oda 3 kalibrasyon, (2) TV/konuşma açıkken kalibrasyon → `tooNoisy`/`activityDetected` beklenir, (3) referans sonrası hemen ve 0,5 sn sonra söyleme, (4) yalnız referansı hoparlörden çalıp sessiz kalma → `usable` çıkmamalı, (5) fısıltı/kısa “a”/öksürük, (6) yüksek sesle kırpılma. Eşikler yukarıdaki ADR-021 değerleridir; sonuçlar raporlanır, eşik gevşetilmez. Android'de route `inferred` olduğundan kulaklık tespiti iddia edilmez. Bu protokol çalışmadan CAL-01 “cihazda doğrulandı” sayılmaz.

## CAL-03a — Gecikme diagnostic istatistiği (21:40 TRT heartbeat)

`LatencyEstimator` 8–64 explicit paired trial üzerinde çalışır; DSP/onset,
player veya dokunma capture başlatmaz. Reference/response ortak observed clock
token'ında ve strict kronolojik olmalı; saat reset/different clock/scheduled
playback, inferred/unknown route, değişen route/rate ve bozuk tail reddedilir.
Timestamp 0..2^53−1 µs, offset 0..500 ms; out-of-budget list traversal yok.

Stable diagnostic: raw MAD≤5 ms, interpolated raw P90−P10≤20 ms, retained≥8,
rejected≤%25; outlier distance max(10 ms, 3×1.4826×MAD). Median/MAD/spread,
rejected trial indeksleri, source/method ve binding immutable evidence'da
korunur. İstatistik hesaplanamıyorsa retained count ve estimate null; unstable
durumda retained median null. Threshold'lar ADR-023 hipotezi, cihaz kabulü değil.

**21 yeni test:** determinism/source/no-correction; empty/7/retained<8,
isolated outlier/çoklu outlier/bimodal/drift, mixed/reset/invalid/scheduled clock,
route/rate/inferred bağlamı, negative/oversize late offset, gerçek 0/500 ms,
timestamp sınırı/sıralama, pre-traversal budget, immutable sonuç ve tap bias.
Full suite 422 test geçti; format 122/0; analyze ilk iki brace uyarısı sonrası
düzeltilip temiz doğrulandı. Tüm trial'lar sentetik; gerçek
hardware delay, insan tap bias veya cihaz geçerliliği ölçülmedi. Build yapılmadı.

**CAL-03b gerçek protokol kapısı (yapılmadı):** aynı pipeline/route/sample rate
için bağımsız tekrar batch'leri, reference ve observed event'in aynı monoton
saatte fiziksel kaydı, clock mapping/reset ve onset belirsizliği; route değişimi,
kablosuz değişkenlik, cancellation ve geç callback testleri. Scheduled playback
timestamp'ini duyulmuş klik olarak kullanma. Loopback toplamı capture/yayılım
içerebilir; touch correction'a aktarma. Tap insan motor bias'ını ayrı raporla;
hardware offset diye kabul etme. Bu paket LatencyCalibration üretmez ve
correctionEnabled=false; CORE-02b count-in hâlâ kapalı. CAL-02/BENCH-01 açık.

## CORE-03a — Symbolic ezgi sıra kanıtı (2026-10-12 02:47 TRT)

`PitchSequenceAligner` kayıt çözümlemez: önceden segmentlenmiş frequency/onset/
duration olayları karşılaştırır. Reference boş/invalid ise ArgumentError;
response invalid ise alignment yok ve karar null. Cevap yoksa reference missing
adımları gösterilebilir ama öğrenciye ölçülmüş yanlış sıra/0 puan üretilmez.

DP 1:1 monotonic Levenshtein (substitution/missing/extra=1, correct=0); tie
correct count, sonra signed absolute-cents mutlak toplamıyla kırılır. Exact
sıra korunur, reference sıralanmaz ve response duplicate tekrar kullanılamaz.
Octave residual yakın ama raw cents uzaksa wrongOctave; tolerans içinde raw
Hz farkı correct. Varsayılan 50 cent mevcut rubriği değiştirmez. 64 olay ve
60 sn timeline; overlap/zero duration/nonfinite Hz/bozuk tail fail-closed.

**14 yeni test:** correct index/source, reversed same count, missing/extra,
duplicate response/repeated reference, +/-octave, substitution, no-response,
invalid tail, overlap/onset/duration, budget/reference/tolerance, 49/51 cent,
immutable ve tempo/onset'in pitch evidence ile karıştırılmaması. 480 full test,
analyze temiz, format 143/0. Symbolic/sentetik veri; gerçek segmentation,
memory veya timing ölçümü yok. Mock melody adapter/scorer/UI değişmedi.

CORE-03b PCM/frame→segment, VAD/insan ezgi etiketleri, timing/hint/recall
protokolü ve cihaz/öğretmen kapıları açık. Bu sınıf MelodyAnalyzer değildir;
wholeSequenceCorrect yalnız sağlanan event sırası/pitch karşılaştırmasıdır,
öğrencinin ezgi hafızası veya mikrofon doğruluğu kanıtı değildir.

## CORE-03b — Deneysel periodic pitch segmentleme (2026-10-12 07:51 TRT)

Önce tüm trace doğrulanır: 8–48 kHz/10 sn/512 frame, strict start+center order,
window recording içinde, pitched Hz 50–2000 finite; diğer status'ta Hz null.
Invalid tail bütün sonucu reddeder. Window-center midpoint partition; dış
sınırlar observed center'da kalır, gap üzerinden süre üretmez. Frame'lerin
örtüşen süreleri toplanmaz; bunlar bağımsız ses örneği değildir.

Run anchor ilk Hz; ≤35 cent (hipotez). Run≥3 frame ve center-based span≥200 ms
(hipotez), representative observed lower median. Yumuşak glissando komşu farkla
sonsuz chain yapılmaz; octave pitch-class'a katlanmaz. Silence/unreliable/clip
ve coverage gap hard boundary; kısa run/spike discarded indices, nonpitched
indices ayrıca korunur. Artifacts sonucunda gerçek nota bölünebilir; bu durum
VAD/insan benchmark olmadan başarı skoruna çevrilemez. Hızlı ezgiler bu defaults
ile kaçabilir. Onset/süreler fiziksel doğru kabul edilmez.

13 test: stable/source, changes/octave, tekrar+silence, uncertain/clip,
short spike/run, overlap denominator, gap duration, invalid tail/timeline,
anchor drift, immutable adapter ve sentetik iki ton PCM→gerçek DSP→segment→
symbolic alignment. İlk fixed 2Hz assertion 660Hz'de başarısız oldu; existing
frame synthetic regression'ın 15-cent bound'u kullanıldı (production eşik veya
öğrenci rubriği değişmedi). Gerçek waveform/insan/cihaz/pilot kanıtı değil.
Son tam suite/analyze/format sonucu IMPLEMENTATION_LOG'da; build yapılmadı.

## CORE-04a — Puansız ezgi koordinatörü (2026-10-12 13:13 TRT)

10 yeni fake/sentetik test: immutable/bounded 3–5 nota declaration,
kalibrasyonsuz kayıt/playback yok; reference tamamlanmadan capture yok; PCM
DSP'den önce silinir; üç ton aday/source korunur; tam sessizlik neutral retry;
pending permission sırasında restart kapalı; bitmemiş playback cancel sayılmaz;
geciken native start ardından discard; stop hatası sonrası cleanup queue canlı;
route kesintisinden sonra late worker publish yok; close sonrası notification yok.

SESSION-01 kalite/kalibrasyon yeniden kullanılır; segmentleme başarıya, VAD'a
veya nota sırası kararına çevrilmez. Tamamlanan player callback sayısı gerçek
duyma/recall ölçümü değil. İlk sessizlik assertion'ı `insufficientActivity` idi;
tam sıfır sinyalin mevcut doğru status'u `silent` olarak düzeltildi. Serial queue
eklendiğinde eski test pending izin tamamlanmadan cancel cleanup'ını bekleyip
timeout oldu; test iptali başlatıp izin callback'ini çözerek sonra cleanup'ı
bekler hale getirildi. Üretim kalite eşikleri/rubrik değişmedi. Hard cancel yok;
pending native callback bitişi cleanup için gerekebilir, bu fiziksel QA kapısıdır.

503 full test geçti (+10), format 147/0. Son analyze IMPLEMENTATION_LOG'da.
Ekran/home/gerçek reference adapter henüz yok; mobil build/cihaz/insan kaydı
yapılmadı. CORE-04b adapter + puansız ekran sırada; gerçek başarı/hafıza ve bölüm
döngüsü ayrı doğrulama kapıları. Piano placeholder'a dosya eklenmedi.

## CORE-04b1 — Sentetik ezgi reference binding (2026-10-12 18:20 TRT)

Yeni renderer+adapter regresyonları: 3/4/5 ton × 8/48 kHz, PCM16 round-trip,
örnek sayısı/ara sessizlik ve sırada ham Hz (<15 cent existing synthetic frame
bound), amplitüd≤0.25/determinism; unsupported rate; immutable WAV exact
reference; default C4'ü çağırmama ve playback completed bekleme; mock capture
PCM/source/route/replay/interruption forwarding; capability yoksa unverified;
play failure'da fallback yok; stop/close failure'da her iki kaynak cleanup ve
idempotent close; kapandıktan sonra yeni play/capture yok. Session+adapter fake
entegrasyonu reference bitmeden capture açmadığını, cancel'ın iki kaynağı
temizlediğini sınar. Kayıt/Hz ve player olaylarının tamamı fake/sentetik.

600/200/400 ms reference düzeni içerik/detector taslağıdır, eğitimci rubriği veya
fiziksel gecikme ölçümü değil. Capture kesintileri forwarded; gerçek native
audio focus/route/izin/close matrisi cihazda test edilmeli. Mobile factory'nin
varlığı native mic QA/build başarısı sayılmaz. UI/home henüz bağlı değil;
CORE-04b2 sırada. Son suite/format/analyze kanıtı IMPLEMENTATION_LOG'da.

## CORE-04b2 — Ezgi ekranı widget doğrulaması (2026-10-12 23:20 TRT)

8 test: girişte permission/capture yok, uncalibrated start nötr; permission
denial OS ayarı açıklaması; 320px/1.8× kalibrasyon→play→answer→detail ve mock
source; silent quality retry puansız; stuck playback cancel + background/resume
auto capture yok; dispose pending permission late UI/native work reddi; home
synthetic route; Android/iOS tap target, labeled target, text contrast guidelines.
Fake/synthetic testler gerçek mic/voice/reader/jank/pedagoji kanıtı değildir.

Dart pattern guard ve void lifecycle callback await düzeltildi. Pending
permission dispose kontrolünde pumpAndSettle native/stream cleanup'ı tek başına
drain etmedi; mevcut lab testi gibi runAsync içinde permission completion ve
event-loop tick bekletildi. Üretim scorer/quality eşikleri değişmedi. Son tam
suite/analyze/format IMPLEMENTATION_LOG'da. Bölüm loop/recall ve gerçek cihaz/
VAD/benchmark/eğitimci kapıları açık.

## REL-08 — Ortak yerel kod kapısı (2026-10-13 04:20 TRT)

`dart tool/quality_check.dart` format/analyze/full suite'i sequential fail-fast
çalıştırır. Script-root guard invoking cwd'ye dayanmaz; Agora'dan --plan çağrısı
yalnız Resonia komutlarını gösterir. 10 runner testi: CLI plan/unknown option,
default no-fetch plan, explicit lock fetch, immutable argv, sırayla success,
her adımda failure exit/short-circuit, missing executable, unexpected exception
ve yanlış repo adı. Bunlar test otomasyonu regresyonları, audio QA değil.
Fetch flag yerel CLI help ile doğrulandı, gerçek fetch uygulanmadı. Hosted CI
taslağı etkinleştirilmedi; external accounts/secrets/fixtures/upload yok.
Son suite/format/analyze IMPLEMENTATION_LOG'da. Gerçek mic/voice/device/pilot
ve iOS araç engeli ayrı kapı olarak kalır.

## LEARN-02a — Mikroders domain sözleşme testleri (2026-10-13 09:15 TRT)

9 yeni test: iki text draft graph/dimension/approval-gate; defensive snapshot;
tam faz sırası/missing/duplicate/shuffle; training-independent-delayed ID
sızıntısı; guided training leak; invalid/duplicate/oversize reference ve
malformed step; unknown skill/cross-route/wrong dimension; catalog immutable/
duplicate/128 budget; boş slot pending ve tüm ID'ler dolsa bile assessment/
approval kapalı. Örnekler sadece ID, waveform/telif/etiket/oynatma doğrulanmadı.

Tiz/pes ve puls açıklamaları developer draft; eğitimci onayı, 12 mikroünite,
görülmemiş ses bankası, UI veya pedagojik etki yok. Okumak/mastery kaydetmek
aynı şey değil; assessment/result/history bağlanmadı. Son runner suite/analyze/
format IMPLEMENTATION_LOG'da. BENCH/VAD/cihaz/eğitimci ve piyano kapıları açık.

## LEARN-02b — Draft reader/widget kapısı (2026-10-13 14:17 TRT)

6 test: draft/onay/dimension/no-mastery etiketi ve disabled phase actions;
skill-map→reader→back history boş/status değişmedi; puls üretim route;
custom graph unrelated default lesson yok; 320px/1.8× tüm fazlar overflow yok;
Android/iOS tap target, labeled target, text contrast guideline. Widget kod
kontrolü, gerçek ekran okuyucu/eğitimci/öğrenme etkisi veya cihaz QA değil.
Reader hiç audio/mic başlatmaz; örnek kimlikleri bağlı olsa bile play/assessment
yok. Son full runner test/analyze/format IMPLEMENTATION_LOG'da. Onaylı örnek
bankası ve EDU-01/pilot bekliyor; mastery sonuç kuralları değişmedi.

## LEARN-02c — Draft JSON codec testleri (2026-10-13 19:17 TRT)

11 test: deterministic round-trip/pending gates; exact int schema/kind;
unknown/missing keys her depth; imported approval reddi; invalid types/enums/
strings/refs; graph+duplicate guard; late invalid whole-catalog rejection;
phase/held-out separation; list/text/UTF8 budgets; immutable restore/export
snapshot; malformed parser error source null. Sahte onay/gerçek ses yok.
Standard JSON duplicate-key semantics, canonical/imza/hak/label/hash QA değil.
IO/asset/file import UI yok. Son tam suite ve önceki failures IMPLEMENTATION_LOG'da.
Code gate gerçek mic/cihaz/eğitimci/pedagoji kabulü değil.

## LEARN-03c — Günlük plan testleri (2026-10-13 20:45 TRT)

13 domain testi: yeni öğrenci (beceri başına bir yeni, iki tur, bütçe içi),
5/15 dk yeni sınırı, zayıf kardeş seviyeyi bekletir, dünkü ustalık → 1 günlük
tek tur kontrol, 1→3→7→14 kuyruk ve sonraki gün, başarısız kontrol → tekrar,
en gecikmiş önce + kontrol→tekrar→yeni sırası, gün içi sabit plan, yalnız
retention işaretli kontrol tamamlar, geçersiz tur ilerleme sayılmaz,
nothingDue/noMeasuredContent, immutable. 6 widget testi: bütçe değişimi,
dönüşte ilerleme, kontrol bayrağı, bozuk geçmiş, ölçülemeyen rota,
320px/1.8× + dört a11y kılavuzu; shell testi home kartından plan açar.
Süre/aralıklar öğrenci üzerinde ölçülmedi; pedagojik etki veya cihaz kanıtı değil.

## DATA-03a / LEARN-04a / SHELL-04a testleri (2026-10-13)

Export: 7 birim (round-trip/dakika/ses alanı yok, profilsiz, strict format/
sürüm/anahtar/tip/duplicate, geç bozuk kayıt tüm belgeyi reddeder, boyut
bütçesi, hata metni yankılamaz, import dedup/conflict/kapasite) + 4 widget
(panoya kopyala, onaylı import raporu, bozuk yapıştırma hiçbir şey eklemez,
320px/1.8× + a11y). Rapor: 5 birim + 2 widget (sayılar, bilinmeyen ≠ zayıf,
tekrar dinleme bağımsız saymaz, % yok, odak eylemi). Tercih: 3 birim + 1 widget.
Gerçek pano/cihaz arası taşıma ve dosya sistemi hataları cihazda denenmedi.

## SHELL-04b — Ortak durum testleri (2026-10-13 devam)

6 widget: loading/no retry, empty/no fake result, explicit error retry,
corrupt history→retry→empty, pending/no stale result, 320px/1.8× tap/label/
contrast. İki eski algı/aralık history testi notice sonrası scroll yapar,
result assertions korunur. Son runner 609 test; gerçek reader/cihaz/audio QA
değil. İlk koşudaki layout test failure ve onarım IMPLEMENTATION_LOG'da.

## SHELL-04c — Daily plan retry (2026-10-14 00:13 TRT)

3 new widgets: unavailable history/budget5/manual retry retains selection;
pending retry loading hides prior/error actions; dispose then late load no UI
update. Existing daily-plan duration/retention/budget persistence/narrow/a11y
tests also run. First regression exposed immediate failed future before next
FutureBuilder attaches after budget switch; eager error observer added, original
future retained for visible error. Not a timeout/tolerance relaxation. Final
runner evidence IMPLEMENTATION_LOG; code QA not physical audio/device/pilot.

## SHELL-04d — Skill-map availability/retry (2026-10-14 05:35 TRT)

4 widgets: history unavailable distinct from notMeasured/no report/focus;
explicit retry restores report + empty-history semantics; draft reading/back
no history reload/mastery; pending no stale state/dispose no late UI update.
Existing skill-map/report/microlesson/narrow guidelines also run. First new
reload lambda returned assigned Future to setState; changed to synchronous
block, no threshold or assertion relaxation. Final runner IMPLEMENTATION_LOG.
Fake code QA, not real microphone/evaluator/reader/device teaching evidence.

## REL-06a — Target label/frequency/A4 (2026-10-14 10:36 TRT)

10 new tests: tüm canonical MIDI0–127 formula, enharmonic octave carry,
iki ondalık rounding, wrong-note/octave rejection, A4 mismatch/retuned accept,
invalid scientific/solfege/whitespace/range labels, nonfinite/numeric bounds,
JSON reconstruction guard, invalid tail entire protocol, mevcut 400–480Hz piano
targets ve rhythm-only compatibility. Static metadata test, human benchmark değil.
0.005000001Hz rounding allowance student50cent/stability25cent toleransını
değiştirmez. Protocol guard her note; waveform/hak/clock/voice QA ayrı.
Legacy const Exercise/scorer ve fixtures aynı; schema1 stricter validation,
approval/real engine success yok. Final suite IMPLEMENTATION_LOG'da.

## UI-01 — A+C arayüz ve ses görselleri testleri (2026-10-14)

13 yeni test: seri hesabı (dün/boşluk/bugün), yol verisi (sonraki seviye,
ölçülemeyen beceri), WAV'dan görsel (zarfta tonlar arası sessizlik), oynatıcı
sarmalayıcı yayınla/temizle/durdur, dalganın klip süresinden sonra durması,
hareket azaltmada durağan çizim, kayıt şeridinin yalnız seviye gelince
hareket etmesi; açık/koyu Bugün/Pratik/Profil için Android/iOS dokunma,
etiket ve kontrast kılavuzları; 320 px/1,8× yol ve sekmeler; ölçülemeyen
düğüm açıklaması ve odak düğümünün egzersizi açması. Mevcut ekran testleri
yeni gezinmeye uyarlandı (assert ve eşikler gevşetilmedi). Simulator'da elle
gezinti yapıldı; ses görseli kareleri test görüntüsüyle incelendi.
Gerçek cihaz, ekran okuyucu ve kullanıcı testi yapılmadı.

## REL-06b — Protocol JSON decoder tests (2026-10-14 15:39 TRT)

10 tests: valid round-trip/aids; no schema double/string/bool coercion; exact
keys all depths; bool/int policy fields; unknown enums/mode; nonfinite/types;
both counts before malformed prefix; invalid tail/semantic tuning+recall;
snapshot immutability; no private value echo. Last full runner 636 tests,
186/0 format, analyze clean. Shape FormatException, existing semantic
ArgumentError unchanged. No actual audio/device/educator QA, text IO/import
UI/canonical duplicate-key guard or publication activated.

## REL-06c — Rhythm clock numerical preflight (2026-10-14)

10 new tests: tiny tempo/huge beat overflow, rounded-ms collisions, inclusive
30 s reference boundary, single reference, negative timestamps including one
tap, safe large epoch/unsafe integer rejection, backward vs duplicate taps,
replay quota, empty-answer neutrality, controller rejects before rendering.
Stimulus time budget comes from existing click renderer, not timing tolerance.
No response duration limit added. First-tap anchor and scoring unchanged;
tests are fake/touch numeric evidence, not microphone, latency or device QA.

## REL-06d — Learning comparison isolation (2026-10-15)

12 added tests: current rhythm (difficulty2), high/low and interval outcome
codec compatibility; each of eight cohort fields independently excludes
mismatches from learning and rhythm recommendations; invalid same-cohort
retry; sorted mixed history/current mastery; exam cannot advance today route
or fill a learning daily-plan block. Generated synthetic references/touch
answers only; no actual student/device/voice evidence. Existing rhythm policy
fixture now takes bound difficulty/mode (senkop is difficulty2, not default1).
No student score/tolerance change. Protocol fingerprints/hint authenticity and
real audio/educator acceptance are not established by these tests.

## SHELL-04e — Home recovery widgets (2026-10-15)

6 fake-repository widgets: explicit retry/no automatic reload/no writes or
private error text; pending reload removes stale action; late failure after
dispose; repository replacement rejects old completion; immediate failure on
exercise return; retry on 320px at 1.8× text. No mic/playback started, no learner
performance measured. Existing shell/accessibility/learning tests also rerun;
this is code QA, not physical-device/VoiceOver/TalkBack or teaching acceptance.

## CORE-04c1 — Selected melody reference rehearsal (2026-10-15)

8 new tests: original identity/range/order snapshot; invalid ranges not clamped;
repeat count1..3; single/last note; byte-equivalent full-range reference via
independently constructed original samples; repeat order/octave/frequency and
exact silence at8/16/48kHz; max13.8s/662400 samples at48kHz + determinism;
unsupported rate fails without resampling. Pitch checks use generated tones
and diagnostic YIN, NOT human voice holdout accuracy or real device timing.
16 targeted tests include unchanged synthetic backend/session lifecycle tests.
No piano recording added; no score, hint attribution, mic, UI or player started.

## UX-02b — Melody lesson UI migration (2026-10-15)

4 new fake widgets: no diagnostic progress/percentage + contextual action
tones through calibration/response; help policy opens without permission;
lesson close returns to source and asynchronously closes backend; 320px/1.8×
dark/reduced-motion help and neutral uncalibrated retry. Existing8 tests also
cover permission, quality, mock provenance/details, pending permission disposal,
background/cancel and tap-label-contrast guideline checks. UI evidence is not
physical device/VoiceOver/TalkBack or teaching acceptance. No real audio used.

## UX-02c — Micro-lesson reader UI (2026-10-15)

4 added widgets: five original phase instructions/no progress or completion;
explicit metadata disclosure cannot unlock practice; return leaves skill map
unmeasured/history empty; 320px/1.8× dark/reduced-motion expanded metadata and
all phases/back action usable. Existing6 tests keep draft/dimension/no-mastery,
disabled actions, map binding/no-write, narrow layout and tap/contrast checks.
Reader has no audio/permission or scorer capability; tests do not constitute
educator content sign-off, learner mastery or physical-device/reader QA.

## UX-02d — Chord placeholder UI/retry (2026-10-16)

5 added widgets: closed shell/no progress/help + all six actions disabled;
immediate retry failure visible/no auto retry/private diagnostics; pending
retry hides old error/cards and late failure after disposal; 320px/1.8× dark/
reduced-motion help with tap/label guidelines; close returns with one catalog
read. Existing5 tests retain bundled pending manifest, home navigation,
narrow layout, recovery and late success. No actual piano/voice/device,
content permission or educator claim; audio/mic/scoring remain absent.

## UX-02e — Local transfer UI/error ownership (2026-10-16)

6 added widgets: local shell/no progress/no automatic copy; clipboard failure
replaces success/no private text/retry; pending export locks input/actions and
rejects double invoke; leaving before load completes prevents clipboard write;
confirmation locks actions/double invoke and cancel preserves text/history;
320px/1.8× dark/reduced-motion malformed import stays neutral. Codec regression
rejects null/number/bool/list/object exportedAt via safe date reason. Existing
export/import/dedup/confirmation/invalid/narrow/guideline tests rerun. Targeted18
use fake storage/platform clipboard only, not real device migration or audio QA.

## UX-02f — Single-tone lesson UI (2026-10-16)

4 added fake widgets: diagnostic shell/no progress/automatic permission and
help disclosure; contextual calibration/start/finish/cancel with meter visible
only while capturing; dark/reduced-motion320px/1.8× permission denial neutral;
close during pending permission cannot start late capture and closes backend.
Existing2 full/uncalibrated session +2 meter +5 a11y tests also run (targeted13).
Reference/capture/quality/diagnostic pipeline remains unscored. Fake/synthetic
tests do not establish real mic, route, VoiceOver/TalkBack or educator acceptance.

## UX-02g — Daily plan A+C widgets (2026-10-16)

4 added widgets: draft shell/help/no skill percentage or history write;
completed retention offers neutral optional round with retention route intact;
320px/1.8× dark/reduced-motion budget15/help/start action usable; close preserves
budget5 preference and empty practice history. Existing7 plan+3 recovery tests
retain progress-on-return, due checks, free minutes, unknown/failed history,
budget restore, pending/disposal/retry and tap/contrast checks (targeted14).
Synthetic touch results/fake repositories only, not learner efficacy/device QA.

## UX-02h — History UI and truthful trends (2026-10-17)

6 added widget regressions: pitch cannot become zero rhythm errors; missing,
wrong-type/negative rhythm and incomplete/out-of-range perception counts stay
unknown without null/cast failure; different skills cannot merge a cohort;
immediate load failure/repeated manual retry has no unhandled error; 320px1.8×
dark/reduced-motion help/cancel/return preserves records; out-of-order dates
produce chronological trend without rewriting storage. Existing10 history/
content-state tests rerun, targeted16 passed. Fake repositories only; actual
user data was not deleted and no mic/voice/device/educator acceptance inferred.
Final quality runner exit0: full719 (+6), analysis clean (4.8s), format202/0;
git diff --check clean. No build, physical device or voice test in this package.

## UX-02i — Settings action safety and A+C widgets (2026-10-17)

7 added fake widgets: grouped/disclosed help does not mutate/copy; required
platform report copy handles success→error, missing handler and explicit retry
without private text; pending duplicate copy/late error after disposal safe;
profile delete confirmation/cancel/pending duplicate/failure/retry; leaving
unconfirmed dialog performs no delete; history/data-transfer routes remain
reachable; dark/reduced-motion320px1.8× help/account/about usable. Existing17
shell/error-log tests retain goal change/onboarding, cleanup warning visibility
and sanitized report format (targeted24 passed). No real profile/record deletion,
clipboard readback, microphone/device/VoiceOver/teaching acceptance inferred.
Final quality runner exit0: full726 (+7), analysis clean (4.5s), format203/0;
git diff --check clean. No build or physical device test in this package.

## UX-02j — Audio lab lesson presentation (2026-10-18)

5 added fake widgets: unscored/no-progress shell and help start no audio;
contextual controls/meter/capture→stop→discard; lesson close during pending
permission prevents late start and eventually closes backend; dark/reduced-
motion320px1.8× denied mic permits reference without another permission request;
explicit delete during analysis consumes late worker error with no stale result.
Existing6 lab +1 calibration +5 a11y tests rerun (targeted17 passed), retaining
background cancellation, inactive permission exception, quality/metadata/source
limits. Contrast guideline initially rejected coral (3.95); record/finish use
primary tone and guidelines pass. Fake/synthetic only; no actual mic/route/
speaker/headphone/voice holdout/VoiceOver/educator acceptance inferred.
Final quality runner exit0: full731 (+5), analysis clean (7.8s), format203/0;
git diff --check clean. No build or physical device test in this package.

## UX-02k — Mock single-tone gallery (2026-10-18)

5 added widgets: explicit simulation/help/no automatic analysis/no progress;
single-flight pending and stale-success reset on error with safe explicit retry;
close consumes late analyzer error; all7 mock outcomes fit dark/reduced-motion
320px1.8×, invalid uses neutral token/no numeric score; success/octave/invalid
meet tap/label/contrast guidelines in both themes. Existing6 gallery +13 shell
tests rerun (targeted24 passed), retaining octave warning and invalid≠zero.
Only canned mock results/control fakes; no audio, microphone, voice accuracy,
device/VoiceOver or teaching/release acceptance inferred. Scorer unchanged.
Final quality runner exit0: full736 (+5), analysis clean (4.3s), format203/0;
git diff --check clean. No build or physical device test in this package.

## CORE-04c2a — Exclusive reference-only playback (2026-10-19)

10 coordinator tests: no autoplay/busy exclusion, bound-reference rejection,
cancel queued start, stop pending native load then consume late handle error,
stop unending completion without resume, load failure cleanup/retry, completion
failure + failed cleanup locks restart, natural completion cleanup failure,
pending-start close/idempotency/no late notifications, failed close retained.
2 adapter tests verify exact c1 WAV/immutable bytes/stop/close and player load
failure without a single-tone fallback. Existing26 renderer/session/backend
tests rerun (targeted38 passed). All are fakes/synthetic PCM. The background
case invokes controller.stop, not a wired lifecycle event: c2b still must test
navigation/foreground-background/large text and separate capture ownership.
No microphone, physical speaker/device/latency, human voice or teaching proof.
Final quality runner exit0: full748 (+12), analysis clean (11.3s), format205/0;
git diff --check clean. No build or physical device test in this package.

## CORE-04c2b — Rehearsal widgets and route handoff (2026-10-19)

11 new widgets +17 existing melody/a11y tests (targeted28 passed). Explicit
range/repeat preserves Hz, no autoplay/progress/counters, controls lock during
play; lifecycle pause/resume + injected focus stop without resume; monitoring
stream failure fail-closed; pending load close/late completion error; system
back awaits close and failure holds route; safe retry; dark/reduced-motion
320px1.8× help/selectors/stop; parent close before fresh player/replacement,
parent close failure and dispose-before-close completion; two-theme tap/label/
contrast guidelines. Initial header overflow corrected with short Puansız
counter. Async native queue tests explicitly settle one event-loop turn.
Fake players/capture/event streams only: mobile AudioSession wiring is code,
not evidence of actual native focus/route delivery. No physical mic/device,
playback latency, human voice, VoiceOver or educator/learning acceptance.
Final quality runner exit0: full759 (+11), analysis clean (3.6s), format207/0;
git diff --check clean. No build or physical device test in this package.

## ONB-01 — Guest duration setup (2026-10-20)

9 added widgets: each budget/save-before-goal/noauto writes; skip preserves
prior budget; budget failure safely skips; partial profile failure retains
budget/retry no-resave; pending locks/double invoke/dispose no late profile;
system back preserves draft; actual app→daily plan selected5/empty history;
dark/reduced-motion320px1.8×; two-theme tap/label/contrast. Existing18 shell/
a11y passed. Selected AnswerOption opaque blend corrected transparent-fill
contrast failure. Fake/in-memory only, not real migration/device/VoiceOver/
learning evidence. Runner exit0 full768 (+9), analysis clean3.7s, format209/0,
git diff --check clean. No build/physical device test in this package.

## HOME-01 — Static home skeleton/current evidence (2026-10-20)

4 added widget tests: pending static semantics/no fake actions/no frame/no
writes; refresh hides old path through failure then explicit retry; replacement
repository cannot expose old loaded path; both themes320px1.8× reduced-motion
and safe late error after disposal. Targeted home recovery/tabs15 passed.
Full quality runner exit0:772 (+4), analysis clean5.2s, format209/0, diff check
clean. Fake/in-memory only; no audio algorithm changes, real recording,
physical device, native screen-reader or educator acceptance. Static feedback
uses apple-design readability/reduced-motion principles, not simulated progress.

## REVIEW-01a — Read-only answer comparison (2026-10-20)

5 new widget tests: correct/different/null-answer card disclosure and collapse;
both themes320px1.8× reduced-motion; wide side-by-side plus semantics labels.
Existing interval/high-low flow tests now assert eight cards mapped to selected
answers, correct/wrong distinctions, no player calls or history mutation on
opening a card, and retained history summary. Targeted7 passed. Initial expanded
card failed intrinsic measurement/overflow; Wrap plus natural result scrolling
fixed it. Full runner exit0:777 (+5), analyze clean3.5s, format211/0, diff clean.
Fakes/synthetic references only; no physical playback, native screen-reader,
microphone, voice or learning acceptance. REVIEW-01b comparative audio not enabled.

## GROW-01a — Local practice consistency (2026-10-20)

4 added data tests: unique days despite repeats/zero correct, local month/week
boundary and future timestamps, invalid/demo/unknown/old cohort exclusion, empty
custom catalog and HomeData projection. 2 added widgets: both themes320px1.8×,
reduced-motion, explicit activity-not-skill labels, date/status text, no scheduled
animation. Existing home pending test also asserts no recent_practice card.
Invalid fixture initially carried scored metrics; fixed fixture, not contract.
Full quality runner exit0:783 (+6), analyze clean12.8s, format213/0, diff clean.
No sound engine change or real device/learning/retention/revenue experiment.

## REVIEW-01b — Comparative result playback (2026-10-20)

4 coordinator tests cover explicit start only, loading→playing→idle, latest
request during a pending native load, recoverable stop/load failure, cancel,
close and detached callbacks. Interval/high-low controller tests confirm review
is unavailable before a finished outcome and cannot mutate outcome identity,
plays/retention evidence or the recorded history; lifecycle pause interrupts
audio while preserving the completed result. Existing two screen flows now
exercise reference/selected controls and history invariance. 2 route tests
cover active replay cleanup before pop and fail-closed player-close failure.

Targeted24 passed. Full runner exit0:791 (+8), analyze clean3.2s, format216/0,
diff clean. Playback bytes are synthetic and players are fakes; this proves
ordering/state/UI contracts, not that a physical device produced audible,
undistorted or correctly routed sound. iOS/Android speaker, headphones,
interruptions/audio focus, VoiceOver/TalkBack and educator acceptance remain
open device/human gates.

## GROW-01b — Local voluntary practice goal (2026-10-20)

No audio pipeline or scoring change. 2 storage tests cover independent field
preservation/disable and concurrent writes; strict codec test covers v1 budget
migration plus invalid v2 goal rejection. 2 home widget tests cover select,
change, disable, single-flight pending, failure rollback and private-error
redaction. Existing home/card/accessibility flows remain green. Full runner
exit0:795 (+4), analyze clean2.9s, format217/0, diff clean. This is local habit
UI evidence only, not real notification, retention, learning or revenue proof.

## RETRY-01a — Exact-mistake guided perception round (2026-10-20)

2 controller tests complete a full recorded round, derive the exact wrong-item
subset, finish the guided subset and verify history remains at one entry.
Retention is disabled and direct `toResult` conversion throws. Existing pitch
and interval screen tests at 320px/1.8× cover action, short counter and compact
label; pitch also completes all four misses and verifies no full-round threshold
or history write. Targeted15 and full797 pass; analyze/format/diff clean.
References remain synthetic and playback fake; no human learning/device proof.

## RETRY-01b — Guided rhythm excerpt (2026-10-20)

Two domain tests verify exact source-index/onset extraction around a missing
beat, no suggestion for a clean result, and fail-closed result conversion. One
controller test records the full attempt, renders the expected rebased excerpt,
finishes it and confirms history remains at one entry with no next-step. The
existing narrow/large-text widget test enters guided mode without overflow.
Full runner: 800 tests, analysis clean, format217/0. Synthetic click bytes and
fake players do not validate speaker timing, touch latency or teaching effect.

## REM-01a — Reminder boundary (2026-10-20)

This package does not touch audio. Seven coordinator tests cover explicit
permission, denied/unavailable abstention, schedule/cancel ordering, native and
storage failure, rollback, single-flight and unavailable production fallback.
One storage test covers independent reminder replacement/disable; codec tests
cover strict v1/v2→v3 migration and invalid/partial times. Full808 passes. No
real notification, OS permission prompt, alarm delivery or device QA occurred.

## REM-01b — Reminder settings shell (2026-10-21)

No audio path changed. Four widget tests cover honest unavailable production
state, explicit enable/disable with persisted time, denied permission without
false success, and dark 320px/1.8× layout. Full812 passes. Tests use an injected
fake scheduler; no OS prompt, delivered notification or physical device proof.

## HAPTIC-01 — Haptic preference gate (2026-10-21)

No audio path changed. Preference codec/storage and settings tests cover the
default-on value, v3→v4 migration and save-before-publish behavior. A mocked
Flutter platform channel verifies that disabled controls suppress the current
vibration request while preserving the action, and enabled controls request it
again. Full815 passes; analysis clean, format222/0. This is not proof of motor
behavior on a physical iOS/Android device and does not implement notifications.

## REM-01c — Native local reminder adapter (2026-10-21)

No audio path or score changed. Five new/expanded tests cover non-prompting
permission inspection, explicit denial, unavailable initialization,
schedule/cancel/settings delegation and next-day local wall-clock calculation.
Full820 passes; analysis clean, format224/0. Android debug and iOS simulator
debug builds pass. No physical device received a notification, so permission,
delivery timing, reboot/DST and OEM background behavior remain unverified.

## SHELL-02 — Microphone denial recovery (2026-10-21)

No analyzer, threshold, recording ownership or score changed. The three real
capture entry screens expose a shared app-settings action only after their
existing backend reports permission denial. Four widget tests cover no
automatic launch, explicit success, single-flight and false/exception failure;
screen regressions prove the action is present on denial. Full824 passes,
analysis clean, format228/0; Android debug and iOS simulator builds pass.
Simulator/fake coverage is not physical microphone permission QA: permanent
denial, OS settings navigation, resume and re-record must be checked on both
platforms.

## SHELL-03a — Starting check evidence boundary (2026-10-22)

No microphone, pitch engine or audio threshold changed. The starting check
reuses three existing touch-source measured exercises and their exact cohorts;
it does not convert synthetic playback into voice evidence. Invalid rounds are
retry states, not zero grades. Full832 passes, analysis clean, format233/0.
Voice range, melody memory and polyphonic hearing remain unknown until their
separate benchmark/device/content gates pass.

## SHELL-04f — Safe return without media restore (2026-10-22)

No audio engine, capture route, threshold or score changed. The home action is
derived only from completed local results matching a current cohort and opens a
fresh exercise route after an explicit tap. Tests assert stale/future evidence
cannot select it and empty history invents nothing. Player state, a partial
question, microphone ownership and recorded audio are never serialized or
restored. Full838 passes, analysis clean, format236/0; real offline/device
behavior remains an acceptance gate.

## F06a — Error-to-concept navigation (2026-10-22)

No audio renderer, score or capture path changed. Expanded pitch and rhythm
widget flows open the matching draft text lesson only after explicit user
action and assert the fake player receives no extra call. Pitch history retains
the exact recorded result object. Reading cannot create lesson completion or
mastery evidence. Full838 passes, analysis clean, format236/0. Approved
examples, real playback and teaching efficacy remain external F06 gates.

## F06b — Tonic/degree concept navigation (2026-10-22)

The interval result opens the new movable-do draft lesson only after an
explicit tap. Its widget flow asserts no additional fake-player call and the
exact history result remains unchanged after returning. Catalog/codec tests
keep the five ordered phases, draft approval state and empty audio-example
slots. No sound file, threshold or scorer changed. Full838 passes; approved
examples, terminology review and teaching pilot remain external gates.

## GROW-01c — Weekly practice report evidence boundary (2026-10-22)

No audio engine, detector, threshold, renderer or scorer changed. The weekly
report is a read-only projection over completed local results matching the
selected goal and each exercise's current measurement cohort. It uses the
current seven local calendar days and the preceding seven, excludes future and
stale evidence, and reports invalid current measurements separately from valid
round volume. It does not infer pitch, rhythm or melody improvement from
activity. Five domain tests and one widget test were added; full844 passes,
analysis is clean and format is 238/0. These tests are not physical-device,
microphone, learner-language or teaching-effect evidence.

## RETRY-01c — Diagnostic melody candidate review (2026-10-23)

Quality-gated diagnostic pitch segments now feed the existing exact-order
symbolic aligner using nominal event times; recorded segment boundaries do not
become timing evidence. A clean comparison or an extra-only response yields no
review target. The first non-correct step with a reference index may preselect
that note plus one adjacent reference for two unscored synthetic repetitions.
Playback starts only after an explicit tap and uses a fresh player after the
capture session closes.

No threshold, detector, VAD, score, history or mastery rule changed. Full848,
analysis clean, format238/0. Synthetic PCM, fake players and mock provenance do
not prove human-voice segmentation, audible device playback, memory learning or
teaching effect; BENCH/VAD/device/educator gates remain open.

## DATA-03b — Atomic local result batch (2026-10-23)

No audio file, capture, detector, threshold, score or playback path changed.
Audio-free clipboard result summaries now enter history through one planned
batch and one atomic file replacement. Existing attempt-id duplicate/conflict
and explicit-capacity rules remain unchanged; a storage write failure exposes
no imported prefix. Full852 passes, analysis is clean and format is 238/0.
This is local persistence evidence only, not real cross-device clipboard QA,
cloud synchronization, upload consent or recovery from physical storage loss.

## SHELL-04g — Today foreground refresh (2026-10-23)

Two widget tests verify that an `inactive` interruption does not reload, one
real background→foreground transition reloads exactly once, repeated `resumed`
is idempotent, and stale recommendation/actions disappear while the replacement
read is pending. Full854 passes, analysis clean, format238/0. No capture,
playback, score or auto-resume path changed. Physical iOS/Android lifecycle,
offline storage and interruption testing remain open.

## SHELL-04i — Dependency replacement fail-closed tests (2026-10-24)

Three widget tests replace the live history repository under daily plan, skill
map and history. Each screen immediately drops the old projection, exposes its
existing loading state and renders only the new repository result. Full860
passes, analysis clean, format239/0. No capture, playback, score, history write
or account synchronization path changed; physical lifecycle/offline acceptance
remains open.

## DATA-03c — Portable practice preferences (2026-10-24)

Export schema v2 adds only daily budget and weekly goal; schema v1 remains
readable. Reminder schedule/permission and haptics are intentionally absent and
a file-adapter test proves they survive an imported portable snapshot. One
widget test covers explicit confirmation and application. Full863 passes,
analysis clean, format239/0. No audio, capture, detector or score data is moved;
physical cross-device clipboard and cloud sync remain open.

## DATA-03d — Live portable-preference refresh (2026-10-25)

One widget regression changes portable preferences while the Practice tab is
selected, increments the app-scoped revision, and verifies that the tab remains
selected before Today exposes the new 15-minute budget and four-day goal. The
import regression also verifies one refresh notification after a successful
preference write. Full864 passes, analysis clean, format239/0. No capture,
playback, detector, score or audio file changed; physical cross-device and
background/lifecycle acceptance remain open.

## SHELL-04j — Today preference-source replacement (2026-10-25)

A widget test holds daily/weekly reads from the old preference store, replaces
the store at the same revision, observes the new 15-minute/four-day values, and
then completes the old reads. Generation gating keeps the new projection
unchanged. Full865 passes, analysis clean, format239/0. No audio path changed;
physical offline/lifecycle and account-sync acceptance remain open.

## SHELL-04k — Pending preference-write isolation (2026-10-25)

One adversarial widget test starts a weekly-goal save against the old store,
replaces the store, loads the new four-day goal, and then lets the old save
fail. The old completion cannot publish selection, pending state or error into
the new projection. Full866 passes, analysis clean, format239/0. No audio path
changed; physical offline/lifecycle and account-sync acceptance remain open.

## SHELL-04h — Shared local-view foreground boundary (2026-10-23)

Daily plan, skill map and history now share Today's lifecycle boundary. Three
new widget tests prove each consumer discards its stale projection and performs
one guarded local read after background→foreground; the two Today tests still
cover `inactive` and repeated-`resumed` idempotency. Full857 passes, analysis
clean, format239/0. The helper cannot start capture/playback, navigate or write
history. Physical-device lifecycle and offline-file acceptance remain open.

## SHELL-04l — Hide stale preferences while replacement reads (2026-10-25)

One adversarial widget test replaces a visible five-minute/two-day preference
store with a store whose reads are pending. Today immediately exposes the safe
12-minute/no-goal projection, then publishes the new 15-minute/four-day values
when both reads complete. Full867 passes, analysis clean, format239/0. No audio
path changed; physical offline/lifecycle and account-sync acceptance remain
open.

## SHELL-04m — Partial preference-read failure (2026-10-26)

One adversarial widget test replaces visible five-minute/two-day preferences,
resolves the new budget as 15 minutes and fails the new weekly-goal read. The
successful field publishes independently, the old goal stays hidden and no
async exception reaches the widget; a neutral safe-default warning is visible.
Full868 passes, analysis clean, format239/0. No audio path changed; physical
offline/lifecycle and account-sync acceptance remain open.

## SHELL-04n — Explicit preference-read retry (2026-10-26)

One widget test fails the first weekly-goal read on a replacement store,
verifies the visible manual retry, then returns the four-day goal on the second
read. The warning and retry disappear after recovery; no automatic retry or
cross-store write occurs. Targeted10 and full869 pass, analysis clean,
format239/0. No audio path changed; physical offline/lifecycle and account-sync
acceptance remain open.

## SHELL-04o — Preference read/write gate (2026-10-26)

The replacement-store widget regression now verifies that weekly-goal choices
are disabled and a loading status is visible while both preference reads are
pending. Controls reopen only after the new 15-minute/four-day values resolve.
Targeted10 and full869 pass, analysis clean, format239/0. No audio path changed;
physical offline/lifecycle and account-sync acceptance remain open.

## REL-08a — Bounded full-suite runner (2026-10-26)

The shared local quality command now invokes Flutter tests with explicit
concurrency 4 instead of inheriting a machine-dependent default. Runner tests
verify the printed plan and immutable argv; the complete command passed
format239/0, clean analysis and full869. No audio threshold, fixture, native
route or scoring behavior changed. This is automation stability, not physical
microphone/voice/device acceptance.

## UI-01b — iOS appearance icon assets (2026-10-26)

Four non-audio asset tests verify the three universal 1024 px AppIcon slots,
opaque default artwork, transparent dark/tinted backgrounds and grayscale-only
tinted artwork. Xcode 27 actool compiled the iPhone/iPad simulator catalog with
no warning. Full873 passes, analysis clean, format240/0. No audio source,
threshold, score, native route or recording behavior changed.

## CONS-01a — Reviewed chord manifest contract (2026-10-27)

Ten domain tests cover future prerecorded 2/3/4-note piano metadata: strict
version/kind/PCM16-WAV/user-recorded source, exact voice folder, ascending MIDI
targets, hash, sample-rate/channel/duration bounds, rights and independent
label-review references, immutable snapshots and duplicate rejection. No WAV
was added or read. Manifest declarations are not acoustic, license, device or
teacher verification and cannot enable the placeholder, playback or scoring.
Targeted10 and full883 pass; analysis clean, format242/0.

## CONS-01b — Read-only reviewed WAV loader (2026-10-27)

Twelve infrastructure tests use temporary synthetic zero-PCM files only.
They cover mono/stereo RIFF PCM16 header matching, hash, defensive bytes,
missing/unsafe paths, symlinks, byte budget, malformed/truncated format,
sequential fail-fast and private-path redaction. Targeted12/full895 pass;
analysis clean, format244/0. Header/hash success is not piano-note, tuning,
timbre, rights, device or teaching verification; no player/scorer/UI runs.

## CONS-01c — Chord reference session gate (2026-10-27)

Ten application tests use a fake clip player and controlled delay. They prove
no autoplay, full-playback plus recall gating, defensive byte ownership,
bounded inputs, duplicate-play suppression, cancellation before a queued native
start, route interruption without resume, cancellation during recall, redacted
retryable start failure, fail-closed cleanup and serialized idempotent close.
The tiny byte arrays are player test tokens, not WAVs or piano fixtures. No
microphone, pitch decision, score, history, real recording, physical route or
teaching outcome is exercised. Targeted10/full905 pass; analysis clean,
format246/0.

## CONS-02a — Sequential chord response diagnostic matcher (2026-10-27)

Ten domain tests feed controlled synthetic segmentation frames into reviewed
2/3/4-note targets. They cover exact order, the same absolute notes reversed,
missing, extra, repeated-with-observed-silence, wrong octave, neutral empty
response, invalid segmentation abstention, discarded-frame/provenance retention,
declared A4 tuning and tolerance bounds. Synthetic candidates are not piano or
human-voice fixtures. No microphone, VAD, timing, memory score, history or
mastery path runs; physical/device and labeled-human benchmark gates remain.
Targeted10/full915 pass; analysis clean, format248/0.

## CONS-02b — Any-order chord set comparison (2026-10-28)

Six additional matcher tests cover reverse-order acceptance only in any-order
mode, unrelated pitch as missing plus extra, wrong-octave consumption, duplicate
extra evidence, ambiguous adjacent targets without candidate reuse, and neutral
no-response target counts. Exact-order alignment remains visible in every valid
comparison. All inputs are controlled synthetic segment traces; no real voice,
microphone, piano, VAD, timing, memory, score or device behavior is validated.
Matcher suite16/full921 pass; analysis clean, format248/0.

## CONS-01d — Chord replay and recall policy (2026-10-28)

Three added application tests plus the existing reference-domain bounds verify
learning replay through exactly its completed-play quota, response-readiness
revocation during replay, recall-exam single listen and hidden target, invalid
mode/quota rejection, and no quota consumption for cancellation/start failure.
The fake player callback is not measured audibility. No real piano, microphone,
learner response, score, history, mastery or physical lifecycle is validated.
Targeted session+reference20/full924 pass; analysis clean, format248/0.

## CONS-01e — Reviewed recording/session composition (2026-10-28)

Five app-layer tests verify that one loaded recording's metadata and defensive
bytes reach one session without autoplay, recall-exam policy remains hidden and
single-listen, invalid policy allocates no player, construction failure creates
no session, and concurrent sessions own distinct players. Tiny byte tokens and
fake players are not WAV playback or device evidence. No production audio,
microphone, response, score, history, real piano or route behavior runs.
Targeted composer+session18/full929 pass; analysis clean, format250/0.

## CONS-02c — Sequential chord response capture gate (2026-10-28)

Ten application tests prove no automatic action, permission-before-reference,
permission denial, full playback/recall gating, immutable PCM snapshot plus
native discard, replay gate revocation, invalid metadata abstention, focus
interruption, pending-start cancellation serialization, cleanup fail-closed and
idempotent resource ownership. Inputs use fake players/backends and mock PCM;
they do not validate a microphone, voice, note, VAD, quality, route or learner.
No worker, matcher, score, history or mastery path runs. Full939 passes;
analysis clean, format252/0.

## CONS-02d — Quality-gated chord diagnostic pipeline (2026-10-28)

Seven application tests cover missing and wrong-route calibration before DSP,
usable synthetic exact comparison, reverse any-order comparison, silent neutral
rejection, worker failure and provenance-promotion rejection. Capture tests also
verify the snapshot records an explicit unknown route when no probe exists.
Synthetic tones/noise and fake workers are not human voice, VAD, physical route
or learning evidence. A candidate match is not persisted or scored. Full946
passes; analysis clean, format254/0.

## CONS-02e — Chord session room calibration (2026-10-29)

Six application tests cover an explicit permission→reported route→bounded room
capture→PCM snapshot→native discard calibration, noisy neutral retry,
permission denial, metadata mismatch, interruption without auto-resume and
permission/calibration reuse across reference playback. All PCM and routes are
fake-controlled; these tests do not establish microphone behavior, actual room
noise, piano audibility, human voice quality, VAD or teaching validity. Full984
passes with one opt-in screenshot tour skipped; analysis clean.

## CONS-02f — End-to-end chord attempt coordinator (2026-10-29)

Seven application tests cover calibration-gated reference playback, complete
stop→analysis candidate flow, silent neutral retry with zero worker calls,
worker-unavailable separation, pending-result invalidation on cancel, idempotent
close during analysis and tolerance preflight. The test path uses fake playback,
route and PCM plus synthetic tones; it is not physical-device, piano audibility,
human voice, VAD, memory or teaching evidence. Full991 passes with one opt-in
screenshot tour skipped; analysis and diff checks are clean.

## TRAINER-04a — Optional pitch “Söyle” session boundary (2026-10-29)

`TrainerPitchSingTarget` rejects non-pitch lessons, intro nodes, foreign items
and registers. It preserves the sounding MIDI/Hz after choir-part register
mapping and versions the local trainer synth/timbre. `TrainerPitchSingSession`
renders that one-note reference into immutable WAV bytes, plays it through a
dedicated owned player and delegates microphone capture to the existing
SESSION-01 calibration/quality/worker state machine. Capture provenance is
preserved; fake evidence is never promoted to microphone.

Seven tests cover target binding, lower-part mapping, invalid scope, dedicated
reference playback, diagnostic provenance/deviation, neutral silence retry,
cancelled playback and idempotent dual-resource close. Full suite: 1000 passed,
one opt-in screenshot tour skipped; static analysis, formatting and diff check
clean. This is not physical playback, human-voice/VAD, route, learning or score
evidence. No trainer UI/store/history/mastery wiring is enabled.

## TRAINER-04b — Pitch lesson diagnostic UI wiring (2026-10-29)

The pitch lesson exposes no microphone action on entry. Calibration and the
listen→respond attempt each require an explicit tap; the scored listening step
remains skippable throughout. UI states distinguish calibration, playback,
response, quality and analysis. Diagnostic output shows its actual provenance
and signed cents with explicit no-score language. It never writes the trainer
store, result history, mastery, lesson completion or unlock state.

Four widget tests cover no permission on entry, fake end-to-end calibration and
attempt, provenance text, zero progress mutation, `liveAudio=false`, neutral
factory failure and lifecycle pause cancellation without auto-resume. Together
with the session and trainer integration tests, 19 targeted tests pass. Full
suite: 1004 passed, one opt-in screenshot tour skipped; analysis, formatting
and diff checks clean. Fake PCM/player/route evidence is not physical playback,
human voice, VAD, audibility, device-route or teaching validation.

## IA-01b — Personal metin ve iddia düzeltmesi (2026-10-30)

Öğrenci arayüzündeki SATB seçimi “ses tipi” yerine “çalışma aralığı” olarak
adlandırıldı; gelecekteki çok ses içeriği “piyano kayıtları” diye düzeltildi.
Bu paket hiçbir audio adapter, synth, capture, worker, kalite eşiği, pitch
kararı veya skoru değiştirmez. Full1041 + 1 koşullu skip ve temiz analiz yalnız
kod doğrulamasıdır; gerçek ses aralığı/ses tipi, cihaz ve eğitimci kabulü
sağlamaz.

## AUDIO-01 — Referans motor fixture sözleşmesi (2026-10-30)

Yeni entegrasyon testi fixture manifesti ve loader üzerinden gerçek WAV
header saatini pitch frame çekirdeğine taşır. 256 örnekli sentetik A4
`insufficientData` döndürür ve Hz üretmez. Sentetik C4/C5 dosyaları kendi
hedeflerinde 5 sent içinde kalır; C5'in C4'e göre `octaveOffset` değeri +1 ve
mutlak farkı yaklaşık +1200 senttir. Full1043 + 1 koşullu skip; analyze/format
temiz. Sentetik tonlar gerçek piyano/insan sesi, VAD, mikrofon, cihaz veya
öğrenme doğrulaması değildir.

## Koro: tek telefonda eşlikli kayıt (CHOIR-A0)

Simülatör kanıtı: `integration_test/choir_journey_test.dart` gerçek eklentilerle çalma + kayıt + miks zincirini çalıştırır (önce `xcrun simctl privacy <id> grant microphone com.mennansevim.vocalart`). Simülatörde kulaklık ve gerçek akustik yol yoktur; gecikme, bleed veya ses kalitesi kanıtı değildir.

Gerçek cihazda bakılacaklar: kablolu kulaklıkla kayıt; eşlik mikrofona sızıyor mu; `_lagMs` tahmini kulakla ne kadar tutuyor, hizalama kaydırıcısı ne kadar gerekiyor; AirPods ile A2DP çıkış + telefon mikrofonu gerçekten açılıyor mu; kayıt sırasında kulaklık çıkınca kayıt iptal oluyor mu; arama gelince davranış; Android'de aynı anda çalma/kayıt ve ses odağı; 10 dakikalık kayıtta bellek.

## AUDIO-03a — Analiz sonrası VisualFeedbackFrame (2026-10-30)

Kalite kapısından geçen batch kayıt kanıtı, provenance korunarak
`VisualFeedbackFrame` üzerinden Aurora tanısal alanına bağlandı. Ham signed
cents puanlamadan ayrı tutulur; kayıt tepe seviyesi yalnız görsel büyüklüğü
sürer. Confidence/stability ölçülmediyse null kalır ve ekranda “ölçülmedi”
olarak görünür. Test kaynağı mikrofon diye sunulmaz. Reduced motion ve büyük
yazı eşdeğer bilgiyi korur.

Hedefli 9 test ve tam **1098 test** geçti; 1 opt-in ekran turu atlandı,
analyze/format temiz. Bu sonuç canlı pitch frame'i, VAD, başarı skoru, cihaz
performansı, gerçek telefon veya insan sesi doğrulaması değildir.

## AUDIO-03b — Canlı, yalnız enerji VisualFeedbackFrame (2026-10-30)

Recorder amplitude akışı provenance ile birlikte kalibrasyon ve cevap
fazlarındaki `VisualFeedbackFrame`'lere projekte edilir. Mapping -60..0 dBFS
gösterim aralığıyla sınırlıdır; cihazlar arası kalibrasyon değildir. NaN,
sonsuz ve pozitif dBFS olayları yok sayılır. Canlı frame'lerde signed cents,
confidence ve stability null kalır; pitch ekseni çizilmez ve UI açıkça perde
ölçülmediğini söyler. Mock akış “Test kaynağı” olarak kalır.

Hedefli 12 test ve tam **1102 test** geçti; 2 opt-in ekran turu atlandı,
analyze/format temiz. Bu sonuç gerçek cihaz frame hızı/jank, dBFS doğruluğu,
canlı pitch, VAD, insan sesi veya akustik performans doğrulaması değildir.

## AUDIO-04a — Reviewed chord deneme UI'sı (2026-10-30)

Reviewed referans ve coordinator enjekte edildiğinde ekran açık kalibrasyon,
tam playback, recall bekleme, tek sürekli sıralı cevap, kalite, worker,
segment ve matcher akışını yürütür. Learning hedefleri görünür; recall hedef
etiketleri gizlidir. Exact ve any-order kullanıcı yönergeleri ayrıdır. Canlı
alan yalnız recorder enerjisidir; pitch/sent anlamı taşımaz.

Sentetik PCM + fake player/backend ile tam 2 ses akışı, sessiz neutral retry ve
recall hedef gizleme test edildi. Tam **1109 test** geçti, 2 opt-in tur atlandı;
analyze/format temiz. Placeholder rota açılmadı. Bu; gerçek piyano duyulabilirliği,
etiket/hak onayı, insan sesi segmentasyonu, VAD, telefon veya öğrenme kanıtı
değildir.

## AUDIO-04b — Reviewed attempt composition (2026-10-31)

Reviewed loader'dan gelen immutable WAV/metadata; fresh reference player,
PCM-reader capture backend, worker, reference session, capture session,
diagnostic analyzer ve attempt coordinator'a tek composition sınırında bağlanır.
Kurulum permission istemez, oynatmaz, kayıt veya analiz başlatmaz. Geçersiz
politika native kaynak ayrılmadan; eksik PCM-reader/backend/worker hatası ise
ayrılmış kaynaklar kapatılarak reddedilir.

Beş fake-backed sahiplik testi ve tam **1114 test** geçti; 2 opt-in tur atlandı,
analyze/format temiz. Mobil adapter seçiminin derlenmesi gerçek eklenti veya
telefon doğrulaması değildir. Placeholder route kapalıdır; gerçek piyano
duyulabilirliği, hak/etiket kabulü, insan sesi segmentasyonu, VAD, cihaz route'u
ve öğrenme etkisi kanıtlanmadı.

## AUDIO-04c — Atomik reviewed chord bankası (2026-10-31)

Sabit manifest normal bir direct-child dosya olmalı; root/manifest symlink,
dizin, eksik dosya, aşırı boyut, malformed UTF-8/JSON ve desteklenmeyen schema
fail-closed kalır. Banka 2/3/4 kapsamının tamamını ve her WAV'ın ayrı
path/hash/header doğrulamasını bekler. Yükleme sırasında bir kayıt düşerse daha
önce doğrulanan prefix kullanıcıya hazır banka olarak verilmez.

Sekiz dosya sistemi testi ve tam **1122 test** geçti; 2 opt-in tur atlandı,
analyze/format temiz. Sentetik PCM yalnız loader regresyonudur. Nota/akort/tını,
hak sahipliği, duyulabilirlik, VAD, insan sesi, fiziksel route veya pedagojik
uygunluk kanıtlanmadı; kullanıcı rotası açılmadı.

## RETRY-01d — Ezgi aday karşılaştırma sunumu (2026-10-31)

CORE-03'ün sembolik alignment kanıtı, kısa ezgi sonucunda adım adım ve kaynak
sırası korunarak sunulur. Yakın aday, oktav farkı, farklı perde, eksik ve fazla
bölüm ayrı açıklanır. Bu yalnız mevcut frekans segmentlerinin karşılaştırmasıdır;
nota doğruluğu, şarkı söyleme kalitesi, zamanlama veya ezgi hafızası değildir.

İki widget testi ve tam **1124 test** geçti; 2 opt-in tur atlandı,
analyze/format temiz. İnsan sesi etiketleri, VAD/segment benchmark'ı, gerçek
telefon ve eğitimci gözlemi olmadan ürün skoru/history/mastery açılmayacaktır.

## REL-06e — Oturum yardım kanıtı (2026-11-01)

- Katı schema v1 round-trip, unknown/missing/wrong-type ve sınır dışı değerler
  test edildi.
- Protocol tekrar kotası ile perde ipucu, transpozisyon ve eşlik izinleri
  uygulanıyor; izinli yardım kanıtı dahi bağımsız mastery değildir.
- Ritim sonucu gözlenen referans çalma sayısını structured evidence'a yazar.
- Legacy sonuç okunur; nested/legacy çelişkisi ve bozuk nested kanıt fail-closed
  biçimde bağımsızlığı engeller.
- Tam kalite kapısı: **1131 test geçti**, 2 opt-in tur atlandı; analyze/format
  temiz. Bunlar kod testidir. Yapılandırılmış recall delay ölçülmüş latency
  değildir; gerçek playback, telefon, insan sesi/VAD ve eğitimci kabulü yoktur.

## REL-06f — Exact protokol parmak izi (2026-11-01)

- Strict protocol JSON → sürümlü SHA-256 kimlik round-trip kararlılığı testli.
- Ritim onset/tempo ve yardım/recall politikası değişiklikleri farklı kimlik
  üretir; eksik veya farklı kimlik mevcut katalog kohortuna girmez.
- Gerçek ritim outcome codec'i kimliği korur; mastery/next-step/report/resume
  tüketicileri aynı exact-match sınırını paylaşır.
- Eski kimliksiz ritim geçmişi okunabilir, fakat doğrulanamayan protokolü yeni
  mastery'ye taşımaz. Veri silme veya sessiz migration yapılmaz.
- Hedefli **105 test**, tam **1136 test** geçti; 2 opt-in tur atlandı,
  analyze/format temiz. Hash sesin kendisini, nota etiketini, telifi, insan
  cevabını veya cihaz davranışını doğrulamaz.

## REL-07e — Attempt/session history tekilliği (2026-11-01)

- Aynı attempt kimliği ve aynı session kimliği birbirinden bağımsız tekillik
  sınırlarıdır. Exact tekrar double-count edilmez; değişmiş aynı-session kanıtı
  mevcut sonucu overwrite etmez.
- Batch import duplicate/conflict kararını kapasiteden önce verir ve başarısız
  plan hiçbir prefix yazmaz. Diskte zaten yinelenen kimlik fail-closed corrupt
  olur; kaynak dosya korunur, sessiz repair/migration yapılmaz.
- Hedefli **41 test** ve tam **1141 test** geçti; 2 opt-in tur atlandı,
  analyze/format temiz. Bu testler mikrofon, kayıt doğruluğu, insan sesi, VAD,
  cihaz route'u veya pedagojik etki kanıtı değildir.

