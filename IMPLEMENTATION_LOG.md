# Resonia — Uygulama kaydı

## 2026-12-26 — SITE-02 tanıtım sitesi yeniden tasarımı

- Ana sayfa, destek ve 404 tek iki dilli kaynaktan üretilir: `tool/site/*.html` → `tool/site/build.py`.
  Sayfada denenebilenler: yön, ritim, aralık, dikte, tek ses, nefes, seviye merdiveni, koro akoru. Ses
  tarayıcıda üretilir; kullanıcı kayıtları kullanılmadı, mikrofon açılmaz.
- `gizlilik.html` ve `privacy.html` migration'larla karşılaştırılarak güncellendi; hukuki inceleme değildir.
  "Sertifika yakında" bölümü, dayanağı bulunamadığı için kaldırıldı. `drive.html` ve `veli-onayi.html`
  betikleri ve kimlikleri değişmedi.
- Kontrol: dokuz sayfa 320–1440 px arasında 11 genişlikte tarandı. Türkçe başlığın 821–1100 px taşması,
  dar liste sütunu ve 320 px üst çubuğu düzeltildi; ana sayfalar 22 genişlikte yeniden ölçüldü. Yerel
  bağlantılar, konsol, oyunların doğru/yanlış akışı ve Drive sayfasının beş durumu geçti.
- `/range` (menzil kartı bağlantısı, yalnız pazarlama planında) `_redirects` ile ses aralığı bölümüne gider.
  `test/site` biçim ve analiz temiz, 4 test geçti; Dart'ta yalnız yorum satırı değiştiği için tam paket koşulmadı.
- Yapılmadı: gerçek telefon, kulakla dinleme, canlı veli onayı, azaltılmış hareket ayarı.
- Yayın: kullanıcının "Yayımla" onayıyla 2026-12-26'da Cloudflare Pages'e yüklendi (`d14148c3`); önceki
  sürüm `f57f0061`. Canlıda sayfalar, başlıklar, 404 ve `/range` yönlendirmesi doğrulandı. Cloudflare
  e-posta adreslerini gizler ve Web Analytics betiğini kendisi ekler.
- İkinci yayın (`3bf47ce1`, kullanıcı onaylı): "hiçbir şey kaydedilmez" cümlesi "Sesin kaydedilmez" oldu, gizlilik
  metinlerine ziyaret ölçümü eklendi. Betiğin gönderimi yerelde yakalandı: adresin `?` ve `#` sonrası
  gitmiyor, veli onayı kodu ölçüme sızmıyor. Eski görseller ile TTF yazı tipleri `site/` içinde kullanılmadan duruyor.

## 2026-12-25 · SINAV-JURI-01: jüri önünde sınav araştırması ve tıklanabilir prova (uygulama kodu yok)

- Kılavuzlar, sınav canlandırmaları, karakter üretim yolları ve benzer uygulamalar incelendi. Notlar:
  `docs/research/research_notes/Konservatuvar jüri sınavı simülasyonu/`; öneri:
  `docs/product/JURI_SINAVI_ONERI_2026-12-25.md`.
- Sınırlar: gerçek konservatuvar jürisi kaydı bulunamadı; videoların sesi duyulmadı; MEB 2026 ana GSL
  kılavuzu okunmadı. Jürinin eseri bir oktav alttan istediğine kaynak bulunamadı.
- Tıklanabilir prova (`design-exports/juri-sinavi-2026-12-25/`): kapıdan kapanışa dokuz bölüm, kullanıcının piyano
  kayıtları, yazılı jüri sözleri, çizim yer tutucular. `klipler/` klasörüne konan klip kendiliğinden oynar.
  `klipler.html`: 26 klip, iki hareketsiz görüntü ve hazır istemler. Tarayıcıda baştan sona geçildi, klip yuvası
  geçici deneme videosuyla sınandı; mikrofon ve ölçüm yok, ses kulakla dinlenmedi.
- `lib/`, test ve içerik değişmedi; medya üretilmedi, ücretli servis kullanılmadı, commit yok.

## 2026-12-25 · DERS-PIYANO-02: tiz piyano kayıtları doğru adlarıyla eklendi (cihaz ve kulak kontrolü açık)

- Kullanıcı onayı: "Adları düzelt". Kaynaktaki (`agoravoiceweb`, yalnız okundu) A5–B6 adlı dokuz dosya çaldıkları
  notanın adıyla `assets/audio/piano/notes/` altına kopyalandı: B5, C6, D6, E6, F6, G6, A6, B6, C7. İçerik bayt
  bayt aynı. Ölçülen sapma +2…+11 sent, kırpılma yok. Kaynaktaki `C7.wav` (gerçekte D7) alınmadı: hiçbir ekran
  o kadar tize çıkmıyor.
- **Gerçek La5 kaydı yok.** La5, Si5 kaydı iki yarım ses indirilerek çalar; bu kural yalnız iki yanı da kayıtlı
  bir boşlukta işler (`PianoSampler.sourceFor`).
- Programın bütün perdeli soruları ve bütün cevap seçenekleri artık kayıtlardan çalar; DERS-PIYANO-01'deki
  "tiz soru sentetikte" ayrımı koddan kalktı. Tek istisna yine çeyrek ton ısınması (sinüs).
- Yan etki: piyano tınısıyla çalan diğer tek nota sesleri ve ses aralığı testi de La5–Do7 arasında artık kayıt
  çalar. Koro alıştırmalarının üst sınırı (Sol♯5) ve yanlış nota oyununun aralığı bilerek değişmedi.
- Paket yaklaşık 2,3 MB büyür. Katalog: `heldBack` kalktı; `relabelled` (kaynak adları) ve `missing` (A5) geldi.
- Ölçüm: Re5'ten Re6'ya dizide nota yükseklikleri 1 dB içinde eşit, La5 dahil.
- Kontrol: format ve analyze temiz. Tam test iki parçada: 3561 geçti, 16 atlandı, 3 düştü (`works_screens_test`
  1, `range_result_share_test` 2: `pumpAndSettle` zaman aşımı; makinenin yük ortalaması ~180'di). İki dosya
  tek başına art arda üç kez koşuldu, üçünde de 17/17 geçti; paylaşım testi ses koduna dokunmaz.
- Denenmedi: simülatör, gerçek telefon, Android, kulakla dinleme, eğitimci. İndirilen La5'in tınısı özellikle
  dinlenmeli: `design-exports/ders-piyanosu-2026-12-25/` 5 ve 6 numaralı örnekler (git dışında).

## 2026-12-25 · DERS-PIYANO-01: dinleme soruları ve ezgi diktesi kayıtlı piyanoya geçti (cihaz ve kulak kontrolü açık)

- Kullanıcı isteği: "Piyanoya geçir". Ses yönü, melodi şekli, aralık, derece, dizi ve karışık turlar, bunların
  örnekleri ve cevap karşılaştırması, günün meydan okuması ve ezgi diktesi artık kullanıcının piyano
  kayıtlarını çalıyor. Ortak parça: `lib/trainer/audio/lesson_piano.dart` (`LessonPiano`), notalar
  `lib/infrastructure/audio/tone_clip.dart` (`ToneClip`).
- Değişmeyen: sorular, notaların başlangıcı ve uzunluğu, ölçütler, puanlama, `contentVersion`. Yalnız son
  notanın ardındaki sessizlik 0,1 sn'ye kadar kısaldı. Eski sonuçlar sinüsle, yenileri piyanoyla
  duyulmuş sorulardan gelir; geçmişte bu ayrım işaretlenmez.
- (Aynı gün DERS-PIYANO-02 ile kalktı.) Kayıtlar Sol5'in yarım ses üstüne kadar yeter. Daha tize çıkabilen sorular bütünüyle `TrainerSynth` piyanosuyla
  çalar: `draft-interval-twelve-mixed` %23, `draft-degree-register` %37, `draft-scale-register` %35, karışık
  turlar %7 (300 tohum). Bir ses içinde iki çalgı karışmaz. Karar sorunun en pes notası ile seviyenin en geniş
  cevabından verilir, doğru cevaptan değil; çalgı cevabı ele vermez (test var).
- Çeyrek ton ısınması (`draft-perc-highlow-50`, isteğe bağlı) sinüste kaldı: piyanoda o notalar yok.
- Kayıt yüklenemezse soru sessiz kalmaz: sentetik piyano, o da olmazsa eski sinüs çalar. Ses hazırlanırken
  uygulamadan çıkılır ya da soru geçilirse geç gelen ses başlamaz ve dinleme sayılmaz.
- Kapsam dışı (hâlâ sentetik): metre tıkları, ritim diktesi, "Söyle", ezgi yankısı, ilk açılıştaki iki nota,
  eski `lib/features/` ekranları. "Söyle" metni "Piyanodan" demeye devam ediyor.
- Ölçüm: her seviyenin farklı notaları çıktıda ölçüldü, hepsi 18 sent içinde ve zamanında. Re4 komşusuyla eşit
  yükseklikte (1,5 dB içinde). Yeni ses eskisinden ~3 dB yüksek. Hazırlama bu Mac'te ilk seferde en çok 71 ms.
- Dinleme örnekleri: `design-exports/ders-piyanosu-2026-12-25/` (eski sinüs dahil; git dışında).
- Kontrol: format ve analyze temiz. Tam test iki parçada: 3546 geçti, 16 atlandı, 1 düştü (`works_screens_test`,
  MIDI yükleme; makine yük altındaydı, tek başına yeniden koşulunca geçti). Sonra yalnız test eklendi: 18 yeni
  test (ekran bağlantısı, geç gelen ses) ve bulundukları dosyalar geçti.
- Denenmedi: simülatör, gerçek telefon, Android, kulakla dinleme, eğitimci. Dizide ve ton girişinde notalar
  0,03–0,05 sn arayla geldiği için 0,12 sn'lik sönüş sonrakine taşar; bunu kulakla dinlemek gerekir.

## 2026-12-25 · KARSILAMA-02: açılışta koro yerine özgün piyano ezgisi (cihaz ve kulak kontrolü açık)

- Kullanıcı iki adaydan "A · Sabah"ı seçti. `welcome.mp3` ve `welcome_short.mp3` değişti. Koro kaydının
  birebir aynı kopyası (SHA-256 eşit) `design-exports/karsilama-2026-12-23/koro-kayit/` altında, git dışında.
- `tool/welcome_gate`, testi, `pubspec` dönüştürücüsü ve `.gitignore` satırı kaldırıldı: koruduğu kayıt artık
  yok. Yerine `welcome_asset_test`: paketteki iki ses bu ezgi değilse test düşer. Ses artık Android ve App
  Store derlemelerinde de çalar; önceden oralarda dosya boştu.
- Ayar metni: "Uygulama açılırken kısa bir piyano ezgisi". Sahnenin zamanları değişmedi; kısa sahnede ışık ile
  nota girişleri arasında en çok yaklaşık 0,16 sn fark var.
- Kontrol: format ve analyze temiz. Yayın paketi içeriğinde iki yeni ses var, koro kaydı yok. Tam test üç
  parçada: 3533 geçti, 2 düştü (`works_screens_test` geçici klasör silme, `badges_test` rozet paylaşımı);
  makine yük altındaydı, ikisi de tek başına yeniden koşulunca geçti.
- Denenmedi: simülatör, gerçek telefon, Android, kulakla dinleme. IPA üretilmedi.

## 2026-12-25 · Açılış piyano melodisi ve genel inceleme (`lib/` ve `assets/` değişmedi)

- Melodi: iki aday, yalnız kullanıcının piyano kayıtlarından; `uret.py` + `EZGILER.md`. Her notanın perdesi
  çıktıda ölçüldü (±15 sent içinde), kırpılma yok, yaklaşık -20 LUFS. Kulakla ve telefonda denenmedi.
- Piyano kayıtları: Do4–Sol5 -3,5…+0,5 sent, baslarda en çok yaklaşık -11 sent; Re4 komşularından ~6 dB kısık.
- Programın dinle-seç turları ve ezgi diktesi bu kayıtları değil saf sinüs çalıyor (`renderToneSequence`);
  "Söyle" adımı "Piyanodan" diyor ama `TrainerSynth` çalıyor.
- Seviye simülasyonu güncel kodla yinelendi: Seviye 17'ye 146 gün (yalnız Bugün, hep temiz), 278 (%80, haftada
  5 gün), 89 (10 dk/gün, %80, haftada 5 gün). Öğrenci verisi değildir.
- Ekran turu: açık, koyu ve 320 px + 2× yazıda 0 taşma. Kusurlar: koyu temada "Kendin ayarla" seçili düğme
  yazısı 1,81 kontrast; soruda P4/P5/P8 kısaltması; `package_flow.dart:137,140` "(ince)/(kalın)".

## 2026-12-25 · 1.0.68 (68) TestFlight'a yüklendi

- Kullanıcı "1.0.68 ipa oluştur, T6 da olsun" ve "bitince TestFlight'a yükle" dedi. Kaynak `tema-01` dalı
  `0634779` (TEMA-01 T1–T6) + sürüm artışı, ayrı kopyada derlendi.
- Biçim ve analiz temiz. Beş test dosyası derlemeden önce koştu: 39 geçti. T6 oturumunda yük altında düşen
  `works_screens_test` ve `range_result_share_test` bunların içinde. Tam test paket için yeniden koşulmadı.
- `flutter build ipa --release`; define'lar 1.0.67'dekilerle aynı, geçici JSON silindi. `verify_ios_ipa.py`
  geçti, 1.0.68 / 68. İki koro kaydı pakette ve kaynakla aynı. `Vocalart.ipa` 53102302 bayt, SHA-256
  `873af9af7340de12d7996c33cb733d07331ee906fc27bc4e7275a42b9b1d6c88`; arşiviyle birlikte
  `build/ios/ipa-1.0.68+68/`.
- `xcodebuild -exportArchive` (`destination=upload`) 00:35'te "Upload succeeded"; App Store Connect'te
  işleniyor. **Bu paket App Store incelemesine gönderilmez** (koro kaydının yazılı izni yok). Fiziksel cihaz
  denemesi yok.

## 2026-12-24 — TEMA-01 T6: sonuç ve çerçeve (telefon, mikrofon ve eğitimci kontrolü açık)

- Yeni `lib/trainer/ui/result_stage.dart`: `ResultStage`, `StageMarks`, `StageCount`, `ResultBody`,
  `StageActions`, `ResultRule`. Sonuç beyaz yazıyla sahnede, işaretler bantta, ölçüt sayfada durur. Kaçan soru
  sahnede sönüktür, kırmızı değildir; her işaretin ayrı ikonu ve sözlü etiketi var.
- Buna geçenler: tur sonucu, ders sonu, iki dikte, yanlış nota, seviye kontrolü (giriş, yarım kalma, sonuç),
  program sonu, deneme sınavı ve eser istasyonu, düello. Ana düğmeler altta sabit.
- Koro: nabızda vuruş başına bir jöle (`PulseScene`); tıklar susunca jöleler gözünü kapatır ve kıpırdamaz, tempo
  belli olmaz. Rehberli blok ve prova ısınması T5 sahnelerini kullanır; büyük nota adı durur.
- Mikroders metni ortak başlık, yazı ve renge geçti. Testi yeni parça adlarına uyarlandı.
- Listeler: satır ikonu açtığı egzersizin ailesinin rengini alır (`familyTint`, `taskTone`, `axisTone`). Dönüşümlü
  ikon renklerinden kırmızı çıktı. Koro teslim tarihi ancak geçince kırmızı. "Tekrar zamanı" kırmızı noktası
  kaldı, metinde anlatılıyor.
- Taşmalar: `skill_radar`, `stats_tab` (7 gün grafiği), `skill_screen`, `GroupRow`; çizimde çıkan iki sınav
  taşması da kapandı (istasyon satırı ve eser işaret listesi).
- Metinlerin anlamı, soru, puan, ölçüt, ölçüm, izin ve kayıt değişmedi. Var olan anahtarlar durur.
- Kontrol: biçim ve analiz temiz. 367 test dosyası altı grupta: 3537 geçti, 16 atlandı. İki test yük altında
  düştü: `works_screens_test` (bekleme zaman aşımı; grubu yeniden koşunca geçti) ve `range_result_share_test`
  (grup içinde iki kez düştü, tek başına dört kez geçti; T5'te de yük altında düşebilenler listesindeydi). Son iki
  küçük düzeltmeden sonra yalnız ilgili testler ve çizimler yeniden koştu.
- Ekran turu 390 açık TR, 390 koyu EN, 320 2× TR ve EN: taşma 0. Koro turu 390 açık TR: 0. T6 ekranları ayrıca
  390 açık/koyu ve 320 1×/2× çizildi: 0. Yeni `test/trainer/result_stage_test.dart` (14 test).
- Yapılmadı: gerçek telefon, mikrofon, kulakla uyum, ekran okuyucuyla elle deneme, eğitimci kontrolü.

## 2026-12-25 · 1.0.67 (67) TestFlight'a yüklendi

- Kullanıcı "ipa" ve "TestFlight'a yükle" dedi. IPA 24 Aralık'ta oluşturuldu. Kaynak `tema-01` dalı `02252e2` (TEMA-01 T1–T5, tek seste noktalar) + sürüm
  artışı, ayrı kopyada derlendi. O sırada ana klasörde süren commit'siz T6 değişiklikleri pakette yok.
- Biçim ve analiz temiz. Tam test paket için yeniden koşulmadı; T5 oturumu 3523 geçti, 16 atlandı diye bildirdi.
- `flutter build ipa --release`; define'lar 1.0.66'dakilerle aynı kaynaktan, geçici JSON silindi.
  `verify_ios_ipa.py` geçti, 1.0.67 / 67. İki koro kaydı pakette ve kaynakla aynı. `Vocalart.ipa`
  53103195 bayt, SHA-256 `1a4dd222d97f84b80b706cf327977c7974c3abaa70fe1436aee29e569c22d793`;
  arşiviyle birlikte `build/ios/ipa-1.0.67+67/`.
- `xcodebuild -exportArchive` (`destination=upload`) 25 Aralık 00:23'te "Upload succeeded"; App Store
  Connect'te işleniyor. **Bu paket App Store incelemesine gönderilmez** (koro kaydının yazılı izni yok).
  Fiziksel cihaz denemesi yok.

## 2026-12-24 — TEMA-01 T5 eki: tek ses ekranında noktalar (telefon ve mikrofon kontrolü açık)

- Kullanıcının seçtiği "noktalar" çalışması tek ses ekranındaki halkanın yerine geçti. Karar başka bir oturumda
  alındı ve bu oturuma iletildi. Ders kartındaki halka, mikrofon testi ve ses aralığı değişmedi.
- Yeni `lib/trainer/sing/dot_sphere.dart` (`DotSphere`, `SingerNight`): 420 nokta düz ızgarada durur, piyano
  çalarken küreye toplanır, beklerken sahne kararır, söylerken küre döner ve ses düzeyiyle büyür, sonra 0,8 sn'de
  ızgaraya döner. Ortam ölçümünde küre oluşmaz.
- Toplanma süresi çalınan sesin gerçek süresidir: `TrainerPitchSingSession.referenceDuration` eklendi. Yalnız
  gösterim içindir; tur yine çaların bitmesini bekler.
- Sahne yalnız mikrofonun açık olduğunu ve ses düzeyini gösterir. Yanlış oktavda ve sayılmayan denemede düz ızgara
  kalır, onay işareti çıkmaz.
- Işık renkleri `stage_tone.dart` içinde (`SingerLight`). En güçlü ışıkta beyaz yazının kontrastı testte 4,5'in
  üstünde. "Hareketi azalt" açıkken dönme ve uçuşma yok; düzey üç basamakta görünür.
- Çalışmadan fark: küçük kürede noktalar biraz daha ince, 320 px'te nota adına değmesin diye.
- "Başlatılamadı" hâlinde jöle yerine duran ızgara var. `SingRing.staged` kullanılmadığı için kaldırıldı.
- Yeni `dot_sphere_test.dart` (4 test) ve tek ses testine tur boyunca sahnenin durumunu ve yerini izleyen 1 test.
- Kontrol: biçim ve analiz temiz. 366 test dosyası altı grupta koştu: 3523 geçti, 16 atlandı, düşen yok. Tek ses
  ekranının hâlleri 390 px'te açık ve koyu, 320 px'te 1× açık ve 2× koyu İngilizce çizildi; taşma yok. Ekran turunda
  yalnız T6'ya bırakılan üç eski taşma, koro turunda sorun yok.
- Yapılmadı: telefonda kare hızı, gerçek mikrofon, kulakla uyum, eğitimci kontrolü.

## 2026-12-24 — Sıra sende, 2. tur: üç tasarım yan yana (noktalar seçildi, uygulama kodu yok)

- `design-exports/sira-sende-isigi-2026-12-24/tur2.html`: kenar ışığı, tutulma, noktalar ve bugünkü ekran aynı
  anda oynar; açık ve koyu tema, 390 ve 320 px, azaltılmış hareket. İlk tur `index.html`'de durur.
- Kenar ışığında: halka tamamlanınca parlar, varınca ışık bir kez tutuşur, köşe kırıkları ve renk basamakları
  gitti. "İnce çizgi" ve "Aynı kalsın" seçenekleri çıktı (ikincisi açık temada yazıyı okutmuyordu).
- Üçünde de ışık yalnız mikrofonun açık olduğunu ve sesin gücünü gösterir; perde, doğru ya da yanlış göstermez.
- Tarayıcıda ölçülen en düşük beyaz yazı kontrastı (açık tema, en güçlü ses): kenar yumuşak 5,3, duman 4,7,
  tutulma 6,7, noktalar 5,6. Azaltılmış harekette ve sessizken üç çizim de kıpırdamıyor.
- Akıcılık ölçülemedi: bilgisayar başka işlerle doluydu. Telefon, kulak ve eğitimci kontrolü yapılmadı.

## 2026-12-24 — Sıra sende ışığı: tıklanabilir çalışma (seçim açık, uygulama kodu yok)

- `design-exports/sira-sende-isigi-2026-12-24/`: tek ses ekranı mürdüm sahnede, açık ve koyu tema yan yana,
  yanında bugünkü ekran. Üç ışık (ince çizgi, yumuşak, duman), sahnenin kararması, örnek ses gücü,
  azaltılmış hareket, 390 ve 320 px.
- Süreler uygulamadaki gibi: halkanın yolu notadan sonraki 0,5 sn'lik bekleyişe, ışık 4 sn'lik söylemeye denk.
  Işık yalnız mikrofonun açık olduğunu ve sesin gücünü gösterir; perde, doğru ya da yanlış göstermez.
  Ortam ölçümünde mikrofon açık olsa da kenar ışığı yanmaz, çünkü söyleme sırası değildir.
- Tarayıcıda ölçülen beyaz yazı kontrastı, en güçlü seste: sahne kararınca en düşük 4,9 (duman), yumuşakta 6,0;
  sahne aynı kalınca açık temada yumuşakta 3,6, dumanda 3,1 (4,5 sınırının altında).
- "Bugün" görüntüleri geçici bir testle gerçek koddan çizildi; test silindi. Sayfa kullanıcının piyano kaydını
  çaldığı için yayınlanmaz.
- Sayfada mikrofon ve ölçüm yok. Telefon, kulak ve eğitimci kontrolü yapılmadı.

## 2026-12-24 — TEMA-01 T5: ses ekranları sahnede (telefon ve mikrofon kontrolü açık)

- Beş ekran `ExercisePage` + `ExerciseHeader` + `JellyStage` düzenine geçti, `StageTone.voice` renginde:
  ses ısınması, tek ses, ses aralığı, mikrofon testi, kısa cümle. Nefes halkasına dokunulmadı.
- Yeni `lib/trainer/prepare/voice_scene.dart`: dinleyen jöle. Ağzı yalnız giriş seviyesiyle açılır; perde,
  doğru ya da yanlış göstermez. Ölçülemeyen sonuç kesik çizgili boş gövdedir, kutlama yoktur.
- `SungScene` koro klasöründen `lib/trainer/prepare/stair_scene.dart` içine taşındı; koro ısınması ve parti
  dersi aynı parçayı kullanıyor.
- Tek ses: hedef nota halkanın içinde. Canlı tahmin satırı yalnız mikrofon açıkken görünür. Halkanın kırmızıya
  dönen yayı kalktı. Aynı kart derslerde dersin aile renginde. Yanlış oktav onay işareti ve kutlama almaz.
- Ses aralığı: nota şeridi, zincir ve sonuç kadranı sahnede. Geri bildirimde yargılanan nota gösterilir; ıska
  zincirde renkten başka çarpıyla da işaretlenir.
- `first_time_tip.dart:75` taşması (T6'ya bırakılmıştı) düzeldi.
- `AudioReactiveOrb` artık hiçbir ekranda kullanılmıyor; dosya ve testleri silinmedi.
- Mikrofon yakalama, ölçüm, izin akışı, eşikler, puan ve kayıt biçimi değişmedi. Var olan anahtarlar korundu.
- "Sıra sende" için seçilen noktalar sonradan eklendi; yukarıdaki ek maddeye bak.
- Testler: yeni `voice_stage_test.dart` (5 test: hareket yalnız sırasında, durunca ve "Hareketi azalt"ta kare
  yok). Isınma, tek ses, mikrofon ve ses aralığı testlerine "durum değişince sahne yerinden oynamaz"
  kontrolleri eklendi; mikrofonda yalnız "hazır" sonucun dolu gövdeyle çizildiği sınanıyor. Kısa cümle
  testleri kaydırmaya, ses aralığı testi hareketli maskota göre uyarlandı.
- Kontrol: biçim ve analiz temiz. 365 test dosyası altı grupta koştu: 3517 geçti, 16 atlandı, 1 düştü
  (`range_result_share_test`, `pumpAndSettle` zaman aşımı; T4'te de düşmüştü). Dosya tek başına 5/5 geçti.
  Bütün takım tek koşuda hatasız görülmedi.
- Ekran turu: 390 koyu İngilizce'de taşma yok; 320 px, 2× yazıda yalnız T6'ya bırakılan üç eski taşma
  (`skill_radar`, `stats_tab`, `skill_screen`). Koro turu geçti.
- `integration_test/app_journeys_test.dart` cihazda koşulmadı.
- Yapılmadı: gerçek iPhone ve Android, gerçek mikrofon, kulakla ses-hareket uyumu, eğitimci kontrolü.

## 2026-12-24 — TEMA-01 T4: ezgi diktesi, yanlış nota ve kaç ses sahnede (telefon kontrolü açık)

- `StageTone.writing` (kil) eklendi; çalışmadaki değerler kontrast testini olduğu gibi geçti.
- Yeni `lib/trainer/ui/bead_scene.dart` ipte boncukları çizer; her boncuk ayrı bir ekran okuyucu
  düğmesidir. Fenerle ortak hareket ve saat `lib/trainer/ui/note_motion.dart` içine ayrıldı.
- Yeni `lib/trainer/learn/dictation_board.dart`: program ve koro ezgi diktesinin tek görünümü. Çalma,
  yazma, kontrol ve kayıt iki ekranın kendi kodunda kaldı.
- **Cevap sızmaz:** kontrole kadar boncuklar aynı boyda ve düz ipte durur; "Kaç ses" tek fener gösterir.
- Yanlış notada cevaptan sonra değişen boncuk işaretlenir; "Hatalı hâli" ve "Doğrusu" çalınınca boncuk
  o sesin yerine gider, öbür yer boş halkayla görünür.
- Davranışta değişenler: "Kaç ses" 1,1 saniye sonra kendiliğinden geçmiyor, "Sonraki" bekliyor. Koro
  diktesine "Senin yazdığın / Doğrusu" karşılaştırması ve boncuğa dokunup duyma geldi. Program
  diktesinde kontrolden sonraki "yeniden dinle" doğru ezgiyi çalar, dinleme hakkına sayılmaz.
- Yol üstünde düzelen: "Hareketi azalt" açıkken yanlış nota oyununda ezginin saati kısalıyor, ezgi
  bitmeden "dinlendi" sayılabiliyordu.
- Soru üretimi, sesler, puan, geçme ölçütü ve kayıt biçimi değişmedi. Anahtarlar korundu; yenileri
  `wrong_note_listen`, `wrong_note_line`, `voices_next`, `dictation_key`, `dictation_listens`.
- Yeni `bead_stage_test.dart` (11 test): farklı ezgi, farklı hatalı nota ve farklı ses sayısında cevap
  öncesi sayfa pikseli pikseline aynı; boncuk notasının anında yanıyor; oyundaki boncukların dokunma
  alanı 320 px'te de en az 46 pt; cevap gelince sahne boyu ve alt düğme değişmiyor; durunca kare yok.
  Test, boncuklar bilerek 1 pt kaydırılınca düştü.
- Dikte boncukları 320 px'te 7 nota için yaklaşık 40 pt genişlikte; cevap klavyeyle verildiği için
  kabul edildi, boncuk yalnız yeniden duymak içindir.
- Kontrol: biçim ve analiz temiz. 364 test dosyası altı grupta koştu: 3510 geçti, 16 atlandı, 3 düştü
  (`audio_lab_calibration_test`, `single_tone_session_test`, `range_result_share_test`). Üç dosya tek başına
  koşunca 57/57 geçti. Bütün takım tek koşuda hatasız görülmedi.
- Ekran turu: 390 açık Türkçe ve 390 koyu İngilizce 118'er kare, taşma yok; 320 px, 2× yazıda yalnız
  T6'ya bırakılan dört eski taşma. Koro turu 47 kare, taşma yok. T4 ekranlarının bütün hâlleri ayrıca
  320 px 1× ve 2×, 390 px açık ve koyu çizildi; taşma yok.
- `integration_test/app_journeys_test.dart` yeni düğmeye uyarlandı, cihazda koşulmadı.
- Yapılmadı: gerçek telefon, Android, kulakla ses-hareket uyumu, eğitimci kontrolü.

## 2026-12-24 — TEMA-01 T3: soru ekranı ve ders anlatımı sahnede (telefon kontrolü açık)

- `quiz_view.dart` ortak iskelete geçti (1787 satırdan 1404'e). Yeni `lib/trainer/quiz/sound_scene.dart`
  sesin gerçek başlama anını izler ve fenerleri `SoundSpec` zamanlarıyla yakar; süre ölçmez, puan vermez.
- **Cevap sızmaz:** aralık iki, öbür beceriler tek kapalı fener bekler; nota, ses ve akor sayısı
  cevaptan önce görünmez. "Hangisi" sorusunda A, B, C aynı yükseklikte durur.
- Cevaptan sonra fenerler gerçek perdesine çıkar, başlık doğrusunu söyler, açıklama altına gelir.
  "Farkı dinle" sahnenin zemininde; çalınan taraf sahnede çizilir.
- Süre halkası yerine zeminde süre çubuğu. "+1" ilerleme çubuğunun ucuna gider.
- Ders: tanışma, yan yana dinleme ve söyleme sayfaları sahnede; Anlat ve Söyle başlıkta etiket;
  örnek sesler zeminde. Çok sesli derslerde (12'ye kadar) örnekler eşit sütunlu satırlara bölünür.
- Şıklar ortak `lib/trainer/ui/answer_tiles.dart` parçasında; dinle-seç ekranı da onu kullanıyor.
- Büyük yazıda (1,3 katın üstü) sonuç için boş yer tutulmaz: tutulunca soru ekrandan çıkıyordu.
- Yol üstünde düzelenler: evet/hayır karşılaştırmasında etiketler ters duruyordu, artık "Sorulan" ve
  "Duyduğun"; koyu temada açık siyah piyano tuşları beyaza yakındı ve nota adları soluktu.
- Soru üretimi, sesler, puan, geçme ölçütü, süre ve kayıt biçimi değişmedi. Anahtarlar korundu;
  yenileri `quiz_play`, `quiz_next`, `quiz_option_*`, `quiz_yes`, `quiz_no`, `quiz_clock`.
- Yeni `quiz_stage_test.dart` (18 test): sayfa farklı doğru cevaplarda pikseli pikseline aynı;
  fener notanın anında yanıyor; yanlış cevapta sahne, şıklar ve düğme oynamıyor; durunca kare yok;
  çıkış sorusunda süre duruyor; en kalabalık dersler 320 px ve 2× yazıda sığıyor.
- Kontrol: biçim ve analiz temiz. 363 test dosyası altı grupta koştu: 3498 geçti, 16 atlandı, 2 düştü.
  Düşen ikisi (`range_ladder_test`, `range_result_share_test`) `pumpAndSettle` zaman aşımı verdi; dosyaları
  tek başına üç kez koşunca üçünde de 27/27 geçti. Bütün takım tek koşuda hatasız görülmedi.
- Ekran turu: 390 açık Türkçe ve 390 koyu İngilizce 118'er kare, taşma yok; 320 px, 2× yazıda T6'ya
  bırakılan dört eski taşma dışında taşma yok. Koro turu 47 kare, taşma yok.
- Görülen, dokunulmayan: aralık dersindeki "Birlikte çalınan" adımı `IntervalDirection.mixed` kullanıyor;
  iki sesi aynı anda değil sırayla çalıyor. Metin ile ses uyuşmuyor, içerik kararı ister.
- Yapılmadı: gerçek telefon, Android, kulakla ses-hareket uyumu, eğitimci kontrolü.

## 2026-12-24 — TEMA-01 T2: dinle-seç turları ve ritim diktesi sahnede (telefon kontrolü açık)

- Karar: "renkler güzel, ikinci adıma başla". Petrol ve menekşe `StageTone`'a eklendi.
- `lib/trainer/ui/note_scene.dart` balon ve feneri çizer; `lib/trainer/learn/listen_stage.dart` hangi
  soruda hangi sahnenin görüneceğini tutar. `listen_choice_screen.dart` ortak iskelete geçti.
- **Cevap sızmaz:** cevaptan önce nesneler aynı boyda ve aynı yükseklikte bekler. Dizi (5 ya da 7
  nota) ve derece tek fener, ölçü ve ritim tek kapalı jöle olarak bekler.
- Cevaptan sonra notalar gerçek yüksekliğine çıkar. Aralıkta aradaki yarım ses sayısı yazılır,
  derecede bütün basamaklar, ölçüde 1 2 3 sayıları görünür. Ritimde sus boşluk olarak kalır.
- Alttaki tek düğme: Dinle, Tekrar dinle, Sonraki. Küçük ekranda ses çalarken şıklar kendiliğinden
  görünür yere kayar; ölçü kurmada cevapla birlikte sonuca geri dönülür.
- "Otomatik çal" bilgi sayfasına taşındı; ilk cevapta bir kez hatırlatılır (`listenAutoPlayTold`).
- `ListenChoiceRound` artık notaların başlama anını da verir (`onsetsAs`). Yalnız çizim kullanır;
  soru üretimi, ses, puan, cevap süresi, dinleme sayısı ve kayıt biçimi değişmedi.
- Yeni `listen_stage_test.dart`: farklı doğru cevaplarda bekleyen ve çalan sahne pikseli pikseline
  aynı; çizimin zamanı üretilen sesle eşleşiyor; hareket bitince kare istenmiyor.
  `answer_layout_test.dart`: cevap gelince sahne, şıklar ve alt düğme yerinden oynamıyor.
- Kontrol: biçim ve analiz temiz; bütün takım üç parça halinde koştu, 3482 test geçti, 16 atlandı.
  Ekran turu 390 açık ve koyu 118'er kare, taşma yok. 320 px, 2× yazıda bu ekranlarda taşma yok;
  başka ekranlarda Türkçede dört, İngilizcede beş taşma duruyor (T6). Dördünden biri yeni görüldü:
  ses aralığı girişindeki ilk bilgi kartı (`first_time_tip.dart`, bu işte değişmedi).
- Yapılmadı: gerçek telefon, Android, kulakla ses-hareket uyumu, eğitimci kontrolü.

## 2026-12-24 — TEMA-01 T1: aile renkleri ve ortak egzersiz sayfası (telefon kontrolü açık)

- Karar: tema uygun, "sadece mavi renk hâkim olmasın"; renk sonradan değişebilir. Taslakta seçili
  ayarlar: Yumuşak mavi, çalma düğmesi altta.
- `lib/app/ui/stage_tone.dart`: `StageTone` (ritim mavi, söyleme mürdüm; açık ve koyu değerler) ve
  sayfaya dağıtan `StageTheme`. Sahne, ana düğme, ilerleme, etiket ve bilgi ikonu tonu buradan alır.
- `lib/trainer/ui/exercise_page.dart`: ortak iskelet. Ritim tekrarı, alkış, ritim diktesi, koro
  ısınması ve parti dersi buna geçti; ritim tekrarı kendi sahne kopyasını bırakıp `JellyStage`
  kullanıyor. Dokunma zamanı, ölçüm, puan, geçme ölçütü ve anahtarlar değişmedi.
- Mavi: dolgu `#3A6CC4`, yazı `#2A5BB2`, koyu temada dolgu `#2F5AA6`. Büyük yüzeyler için
  `TC.block` ayrıldı. Egzersizler'deki şimdiki seviye kartı açık zemine geçti. Sahnedeki küçük
  yazı beyaz. "Mavi alana dokun" metni "renkli alana" oldu.
- Taslağa "Aile renkleri / Hep mavi" seçeneği eklendi; petrol, menekşe ve kil yalnız taslakta.
- Kontrol: `dart tool/quality_check.dart` geçti: biçim ve analiz temiz, 3440 test geçti, 16 atlandı.
  Yeni `stage_tone_test.dart` her tonun kontrastını iki temada sınar. Ekran turu 390
  açık ve koyu: 120'şer kare, taşma yok; koro turu 47 kare. Isınma ve parti dersi ayrıca
  390 açık/koyu ve 320'de çizildi. 320 px, 2×, İngilizce turda beş taşma var; değişiklikten
  önceki kodda da aynı beşi çıktı (`skill_radar`, `kit` satırı, `stats_tab`, `skill_screen`).
- Yapılmadı: gerçek telefon, Android, eğitimci kontrolü.

## 2026-12-24 — TEMA-01: tek tema çalışması ve refactor planı (kod değişmedi)

- İstek: alkış ve ritim ekranlarının tasarım bütünlüğü bütün egzersizlere yayılsın, mavi biraz
  yumuşasın, refactor planı çıksın.
- Ekranlar geçici kopyada çizildi: 390 px açık tur, 320 px tur, koyu ritim turu ve turda olmayan
  43 kare (açık ve koyu). Bulgular ve envanter `docs/product/TEMA_BUTUNLUGU_PLANI_2026-12-24.md`.
- Önerilen mavi (`#3A6CC4`) kopyada denendi: ekran turu geçti; sahnedeki buz rengi küçük yazı
  4,16'ya düşüp erişilebilirlik testini kırdı, beyaz yapılınca o test geçti (5/5). Tam test
  koşulmadı; ana klasörde `lib/` ve `test/` değişmedi.
- Prototip `design-exports/tema-butunluk-2026-12-24/`: sekiz ekran, dört mavi, 390/320, açık/koyu.
  Tarayıcıda dinle-cevap-sonuç akışı denendi. Ses kulakla, hareket telefonda denenmedi.

## 2026-12-24 · 1.0.66 (66) TestFlight'a yüklendi

- Kullanıcı "1.0.66'yı yükle" dedi. Kaynak `138898b` (RITIM-JOLE-02 ve AUD-DEV-02) +
  sürüm artışı, geçici kopyada derlendi.
- Biçim ve analiz temiz. Değişen ekranların testleri (31 dosya): 325 geçti, 1 atlandı. Tam
  test paket için yeniden koşulmadı; derlemeyi yapan oturum aynı kodun 11:46'daki tam
  koşusunu 3433 geçti, 16 atlandı, 1 düştü diye bildirdi (düşen dosya tek başına 12/12).
- `verify_ios_ipa.py` geçti, 1.0.66 / 66. İki koro kaydı pakette ve kaynakla aynı.
  `Vocalart.ipa` 53053685 bayt, SHA-256
  `452eeb95fc87bf7e550beeb5a0271520b57e3fb5f567d9d58557ecd3d1cba4f0`; kopyası
  `build/ios/ipa-1.0.66+66/`.
- İlk yükleme 12:53'te dosya gönderilmeden kesildi. Aynı arşivle ikinci deneme
  (`xcodebuild -exportArchive`, `destination=upload`) 13:34'te "Upload succeeded"; App
  Store Connect'te işleniyor. **Bu paket App Store incelemesine gönderilmez** (koro
  kaydının yazılı izni yok). Fiziksel cihaz denemesi yok.

## 2026-12-24 — RITIM-JOLE-02: alkış ve ritim diktesi jöle sahnesinde (cihaz ve kulak açık)

- İstek: iki ekran ritim ekranının tasarımına uysun, işleyişleri de yeniden düzenlensin.
- Ortak parçalar: `lib/trainer/ui/jelly_stage.dart` (`JellyStage`, `StagePage`,
  `ListenAgainButton`; koro ekranları da bunu kullanır) ve `beat_counts.dart` (sonuç
  sayıları ve işaretleri; ritim tekrarı da bunu kullanır).
- Alkışla ritim: Dinle → Hazırlan (kısa piyano notası) → Sıra sende. "Say" adımı kalktı:
  ölçümde yeri yoktu, mikrofon ondan sonra açıldığı için hemen gelen ilk alkış kaybolabiliyordu.
  Eller ve 10'lu görünüm seçici ekrandan çıktı; `ClapStage` ve seçici kodda duruyor.
  Eller için kullanıcı görüntüleri görünce "Elsiz kalsın" dedi. "Say" adımının kalkması
  geliştirici kararıdır; kullanıcıya bildirildi, ayrıca yanıtlamadı.
  Mikrofon durumu tur boyunca sahnede yazar. Açılmış ritimlere başlıktan dönülür. Kaçan
  turda tek cümle nedenini söyler, sayılar "Ölçüm ayrıntısı" altında.
- Ritim diktesi: cevaba kadar tek jöle durur, ritim yalnız sestedir. Şıklar jöle bloklarıdır;
  cevaptan sonra her şık dinlenip karşılaştırılır. Üst üste sayısı ve açılan seviye yazılır.
  Kayıtlı alkış sesi kullanılır.
- Değişmeyen: ilk alkış başlangıç, ±120 ms eşleşme, tempo eşitleme, geçme yüzdesi, ritim
  merdiveni, geçmiş kaydı. "Zamanında/kaymış" sayısı artık sahnedeki işaretle aynı sınırı
  (60 ms) kullanır; yalnız gösterimdir.
- Kod: 2107 satırlık `clap_rhythm.dart` bölündü (`clap_ladder`, `clap_sound`,
  `clap_listener`, `clap_round`, ekran); dikte iki dosyaya ayrıldı.
- Kontrol: biçim ve analiz temiz. Tam test: 3433 geçti, 16 atlandı, 1 düştü
  (`works_screens_test`, "hard spot loops": testin geçici klasörü koşu sırasında kayboldu,
  kimin sildiği doğrulanmadı); dosya tek başına 12/12 geçti.
- Test ortamında çizilen ekran görüntüleri incelendi: 390 ve 320 px, 2 kat yazı. Koyu tema
  ve İngilizce, son küçük yerleşim düzeltmelerinden önceki hâliyle görüldü. Bu incelemede
  320 px'te dikte sonucunun yazısının kaydığı görüldü ve giderildi.
- Yapılmadı: simülatör (kullanıcı "gerek yok" dedi) ve gerçek telefon.
- Açık: gerçek telefonda alkış algılama ve top/ses uyumu, kulakla dinleme, Android,
  eğitimci onayı (ritimler ve geçme ölçütü taslak).

## 2026-12-24 · 1.0.65 (65) TestFlight'a yüklendi

- Kullanıcı "IPA'yı hazırla ve TestFlight'a yükle" dedi. Kaynak `61a886e`
  (KORO-JOLE-01 J1) + sürüm artışı, geçici kopyada. Commit'siz AUD-DEV-02 pakette yok.
- Biçim ve analiz temiz. Tam test iki parçada: 1801 ve 1625 geçti, 15 atlandı, 2 düştü
  (`rhythm_imitation_controller_test`, 60 ms'lik gerçek bekleme; `range_ladder_test`,
  paylaşım kartını beklerken). Bilgisayarın yükü o sırada 160–200'dü; iki dosya
  sonra ayrıca çalıştırılınca 38/38 geçti.
- `flutter build ipa --release`; define'lar 1.0.64'tekilerle aynı, geçici JSON silindi.
  `verify_ios_ipa.py` geçti, 1.0.65 / 65. İki koro kaydı pakette ve kaynakla aynı.
  `Vocalart.ipa` 53094929 bayt, SHA-256
  `6d49569e6f1b2c8ce6df817e7ee36e6f1425fa04a299d7a468242c564ebf8eab`; kopyası
  `build/ios/ipa-1.0.65+65/`.
- `xcodebuild -exportArchive` (`destination=upload`) 10:22'de "Upload succeeded"; App
  Store Connect'te işleniyor. **Bu paket App Store incelemesine gönderilmez** (koro
  kaydının yazılı izni yok). Fiziksel cihaz denemesi yok.

## 2026-12-24 — KORO-JOLE-01 J1: jöle ses açma ve sesli parti dersleri (cihaz ve kulak açık)

- Kullanıcı "İlk dilime başla" dedi. Kural: dolu jöle ve top piyanodur, boş jöle ve halka
  koristindir. Sıra koristteyken piyano kendiliğinden çalmaz (dokunulan jöle kendi notasını verir), bütün jöleler boştur.
- Ortak çizim `lib/app/ui/jelly.dart`: ritim ekranının renkleri, fiziği ve gövdesi buraya
  ayrıldı. Ritim sahnesi önce ve sonra 192 karede piksel piksel aynı.
- `lib/trainer/prepare/stair_scene.dart`: yükseklik ses, genişlik süre; ağız heceyi izler.
  Siren tek tepedir, piyano yalnız başlangıç notasını verir (`SungPattern.glide`).
- Sesli ısınma (`choir_warm_up_screen.dart`) bu sahneyi kullanır; nefes ekranı ve şefin prova
  ekranı aynı. Piyano ile korist arasına 0,6 sn eklendi; 5 ve 10 dakikalık sıralar
  süresinin içinde (test).
- Parti dersleri: `part_lesson_screen.dart`, `part_lessons.dart`. Her adım iki tonda; tonlar
  partinin aralığında ve piyano kayıtlarının içinde. Ölçülmüş ses aralığı yalnız kendi
  partinde kullanılır. Dört adımın metni önce örneği söyletecek şekilde değişti. "HAZIRLA"
  başlığı hatası giderildi. Eser içinden yer seçme bu dilimde yok.
- `PatternGuide`: konum artık ses hazırlanırken değil, çalmaya başlayınca sayılıyor (kişisel
  ısınma ve prova ekranı da). Cihazın çıkış gecikmesi ölçülmedi; top 60 ms payla iner.
- Kontrol: biçim ve analiz temiz; ısınma, parti dersi ve sahne testleri (72) son kodla geçti.
  Tam testin sonucu 1.0.65 kaydında. Ekran görüntüleri
  390 ve 320 px, büyük yazı, açık ve koyu temada incelendi.
- Açık: gerçek telefonda görüntü ve top/ses uyumu, kulakla dinleme, Android, eğitimci onayı
  (kalıplar geliştirici taslağıdır; iki tonla yetinme ve tenorun tiz başlangıcı dahil).

## 2026-12-24 — KORO-JOLE-01: koro modülü analizi ve jöle tasarımı

- İstek: koro modülünü yeniden tasarla; ses açma, ezgi tekrarı, parti dersleri ve nota/MIDI
  takibini ayrıntılı incele, eksik çalışma öner. **Uygulama kodu değişmedi.**
- Belge `docs/product/KORO_JOLE_TASARIM_2026-12-24.md`; çalışma
  `design-exports/koro-jole-2026-12-24/` (yedi ekran, kullanıcının piyano kayıtları).
- Bulgular: MIDI notaları okunuyor ama ekranda yok; parti derslerinin on iki adımı sessiz;
  ezgi tekrarının örnek sesi sinüs; Egzersiz sekmesinde 48 satır. `partBlock` alan bilgisi
  vermediği için başlık "PARTİM" yerine "HAZIRLA" yazıyor (düzeltilmedi, J1'e yazıldı).
- Kontrol (yalnız tarayıcı): 21 akış sessiz saatle hatasız yürüdü (10 dk ısınma son adımına kadar
  izlendi), bir kısmı ses açıkken de denendi; açık/koyu tema, küçük telefon + büyük yazı, hareketi azalt ve 375 px genişlik
  görüldü. Ses kulakla dinlenmedi, gerçek telefon denemesi yok, sayfada ölçüm yok. Voice
  Foundation özeti ve MEB ünitesi okundu; PubMed ve JRME sayfaları açılmadı. İçerik eğitimci onayı bekliyor.

## 2026-12-24 · 1.0.64 (64) TestFlight'a yüklendi

- Kullanıcı "Commit et ve yükle" dedi. Kaynak `7664fbc` (ACILIS-01, KARSILAMA-01,
  RITIM-JOLE-01) + sürüm artışı, geçici kopyada. Commit'siz AUD-DEV-02 pakette yok.
- Biçim ve analiz temiz. Tam test iki parçada: 1712 ve 1692 geçti, 15 atlandı, 1 düştü
  (`works_screens_test`, "a MIDI uploaded with an assignment", ekranın durulmasını
  beklerken); dosya tek başına dört kez 12/12 geçti. Bu dosyada bugün yük altında
  ikinci farklı düşüş; testin kendisi ele alınmalı.
- `flutter build ipa --release`; define'lar 1.0.63'tekilerle aynı, geçici JSON silindi.
  `verify_ios_ipa.py` geçti: Apple Distribution L3Z9U2B39K, yetkiler, 25 gizlilik
  manifesti, 1.0.64 / 64. İki koro kaydı pakette ve kaynakla aynı. `Vocalart.ipa`
  53039776 bayt, SHA-256
  `a278939c1d4e74825accb58d8d9b8a79b2c1a222b8ba802aa6dc7ba527a4945c`; kopyası
  `build/ios/ipa-1.0.64+64/`.
- `xcodebuild -exportArchive` (`destination=upload`) 08:32'de "Upload succeeded"; App
  Store Connect'te işleniyor. **Bu paket App Store incelemesine gönderilmez** (koro
  kaydının yazılı izni yok). Fiziksel cihaz denemesi yok.

## 2026-12-24 — ACILIS-01: açılış sahnesi uygulamada (cihaz ve kulak kontrolü açık)

- Kullanıcı 17. turdaki önerilen seçimleri korudu: Baştan mavi, Uzun + Kısa, koro ve piyano.
- `lib/trainer/ui/launch_scene.dart`, `shaders/launch_score.frag`, `assets/launch/`
  (dört doku, yaklaşık 265 KB; `kaynak/pisir.html` ile üretildi). Sahne uygulamanın
  üstünde durur, ana ekran altında hazırlanır.
- Kural: günün ilk açılışında uzun sahne ve 9 sn kayıt; aynı gün sonraki soğuk
  açılışlarda kısa sahne ve `welcome_short.mp3` (3,5 sn). Ses çalmayacaksa (kapalı, pakette
  yok, başka uygulama çalıyor) kısa sahne sessiz oynar. Arka plandan dönüşte oynamaz.
- Dokunma sahneyi ve sesi bitirir; sayfa açılması ve uygulamadan çıkma da. Yeni gelen,
  okunamayan kayıt ve ekran okuyucuda sahne yok; hareketi azaltta duran resim (0,9 sn).
  Ses ya da görsel 0,7 sn'de hazır değilse uygulama bekletilmez.
- Tasarımdan fark: uzun sürümün başı aydınlatıldı; açık renkli iOS ilk ekranından
  sonra kararma gibi duruyordu.
- Simülatör (iPhone 17, debug): uzun ve kısa sahne baştan sona kaydedildi, tasarımla uyumlu.
- Açık: (1) uygulama arka planda kapanmışsa iOS önce son ekranın resmini gösteriyor;
  `ignoreSnapshotOnNextApplicationLaunch` denendi, etkisi olmadı, geri alındı. (2) Debug
  açılışında sahneden önce kısa gri/siyah kare iki kez görüldü; nedeni bilinmiyor, yayın
  derlemesinde bakılacak. (3) Gerçek telefonda akıcılık, ses ve Android denenmedi.
- Kontrol: format ve analyze temiz. Son tam turda 3410 test geçti, 1 test düştü
  (`works_screens_test`, geçici klasör silinmişti; makine aşırı yüklüydü), tek başına
  yeniden çalıştırıldı ve geçti.
- Yazılı izin kapısı kısa ses için de geçerli.

## 2026-12-24 — Açılış logosu, 17. tur (ışık maviye bağlandı; seçim açık, commit yok)

- Kullanıcı introyu çok sarı, mavi ekrana geçişi uyumsuz buldu.
- `design-exports/acilis-logo-2026-12-24/tur17.html`: duvar, geçiş anında Bugün
  ekranının zemin mavisine varıyor. İki çeşit: "Baştan mavi", "Güneşten maviye".
  Logo ve yazı renkleri değişmedi. Telefonda ve kulakla denenmedi; `lib/` değişmedi.

## 2026-12-24 — Açılış logosu, 16. tur (beyaz duvar kaldırıldı; uygulamaya aktarma onayı açık, commit yok)

- Kullanıcı, sonda beyaz zemine dönmeden geçilmesini istedi.
- `design-exports/acilis-logo-2026-12-24/tur16.html`: güneşli partisyondan uygulamaya,
  sol üstten yayılan yumuşak kenarlı ışıkla geçiş. Uzun 4,8 sn, Kısa 1,9 sn, En kısa 1,3 sn.
- Masaüstünde ses kapalı oynatıldı, kare ortancası 16,7 ms. Bir ölçümde 1 sn'lik
  duraklama görüldü, yinelemede yok; nedeni kesin değil. Telefonda ve kulakla
  denenmedi; `lib/` değişmedi.

## 2026-12-24 — Açılış logosu, 15. tur (tasarım kilitlendi; kısa sürüm seçimi açık, commit yok)

- Kullanıcı kilitledi: Partisyon, Comfortaa, üstten alta bal → kehribar, Belirgin
  derinlik. İlk açılışta uzun gösterim; sonrakilerde hızlı geçiş ve yalnız "uzak" sesi.
- Kayıtta "uzak" iki kez geçiyor (tiz "z" izleri 0,7 ve 3,4 sn). Kısa ses ikincisi:
  ham kayıttan 2,65 sn'den itibaren 3,5 sn, sönerek biter. İki çeşit:
  `koro-kayit/kisa-koro-piyano.*`, `kisa-koro.*` (git dışında; yaklaşık -19,6 LUFS, uzunla eşit).
- `design-exports/acilis-logo-2026-12-24/tur15.html`: Uzun 5,5 sn, Kısa 2,4 sn, En kısa
  1,5 sn. Kısa sürümlerde ses uygulama açıldıktan sonra sönerek sürer.
- Kontrol: üçü masaüstünde ses kapalı oynatıldı, kare ortancası 16,7 ms. Kulakla ve
  telefonda denenmedi; `lib/` ve `assets/` değişmedi. Yazılı izin kapısı kısa ses için de geçerli.

## 2026-12-24 — Açılış logosu, 14. tur (kehribar + bal; birleşim seçimi açık, commit yok)

- Kullanıcı kehribar ile balın birlikte denenmesini istedi.
- `design-exports/acilis-logo-2026-12-24/tur14.html`: iki bölünmüş, iki geçişli
  birleşim ve karşılaştırma için iki tek renk. Tavsiye: üstten alta (üst bal, alt kehribar).
- Telefonda ve kulakla denenmedi; `lib/` değişmedi.

## 2026-12-24 — Açılış logosu, 13. tur (renk yeniden açık, commit yok)

- Kullanıcı bal renginden emin olamadı; daha çok renk ve tavsiye istedi.
- `design-exports/acilis-logo-2026-12-24/tur13.html`: 3B Comfortaa için 18 tek, 2
  iki renkli seçenek. Tavsiye: Denim, sonra Petrol, Kiremit, Kehribar.
- Telefonda ve kulakla denenmedi; `lib/` değişmedi.

## 2026-12-24 — Açılış logosu, 12. tur (Partisyon + bal rengi Comfortaa; derinlik onayı açık, commit yok)

- Kullanıcı bal rengini seçti ve yazının biraz 3B olmasını istedi.
- `design-exports/acilis-logo-2026-12-24/tur12.html`: üç derinlik (Hafif, Belirgin,
  Dolgun), üç bal tonu; yazı ekran genişliğinin %60'ı.
- Telefonda ve kulakla denenmedi; `lib/` değişmedi. Sonraki adım Flutter.

## 2026-12-24 — Açılış logosu, 11. tur (Partisyon + Comfortaa seçildi; renk ve boy açık, commit yok)

- Kullanıcı 10. turdan "Partisyon"u ve Comfortaa'yı seçti; yazının daha açık,
  daha küçük olmasını ve renk çeşidi istedi.
- `design-exports/acilis-logo-2026-12-24/tur11.html`: 12 açık renk, üç boy (ekran
  genişliğinin %50/%58/%66'sı; önceki %80). Harf gölgesi yumuşatıldı, güneş
  ışığında rengin kayması azaltıldı.
- Partisyondaki notalar temsili. Telefonda ve kulakla denenmedi; `lib/` değişmedi.

## 2026-12-24 — Açılış logosu, 10. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı 9. turdan "Yaprak" ve "Bulut"u seçti; yaprak yerine SATB notalarının
  gölgesini, dört sesin hissedilmesini istedi.
- `design-exports/acilis-logo-2026-12-24/tur10.html`: Nota dalı, Mobil, Partisyon,
  Bulut, Işık notalar, Yaprak dökümü. Soprano küçük/net/üstte, bas büyük/yumuşak/
  altta; partisyonda S ve T sapı yukarı, A ve B sapı aşağı. Partisyondaki notalar
  temsili bir I–IV–I dizisidir, kaydın notaya dökümü değildir.
- Sesler 0,80 / 1,28 / 1,76 / 2,77'de girer (bas→soprano; eşleme bizim, kayıtta
  sesler ayrı girmiyor). Telefonda ve kulakla denenmedi; `lib/` değişmedi.

## 2026-12-24 — Açılış logosu, 9. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı 8. turun yazılarını sevmedi; ilk "Gün ışığı" ve "Huzme"yi beğendi,
  dört rengin şart olmadığını söyledi, karma 10 deneme ve font araştırması istedi.
- `design-exports/acilis-logo-2026-12-24/tur9.html`: Pencere, Kapı, Huzme, Kemer,
  Jaluzi, Yaprak, Kolaj, Çapraz, Bulut, Vitray. Yazı artık sahnenin içinde bir
  nesne: ışık alır, gölge düşürür (kabartma, nota sarısı, kreşendo, oyma, bant
  etiketi, fırça, dolgun, nota başı, ince, mine; kullanıcı isteğiyle Comfortaa
  sarı ve lacivert). Işık ve yazı ayrı seçilir.
- Masaüstü tarayıcıda (404 px) ortanca kare 16,7 ms. Telefonda ve kulakla
  denenmedi; `lib/` değişmedi. Font lisansı seçimden sonra denetlenecek.

## 2026-12-24 — Açılış logosu, 8. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı bölünen ışıkları beğendi; biraz daha loş ışık, daha çok yazı çeşidi
  ve altı sanatsal örnek istedi.
- `design-exports/acilis-logo-2026-12-24/tur8.html`: Sütun, Çeyrek, Huzme, Eğik,
  Dalga, Girdap; her birinin kendi paleti ve eşleşen yazısı var, 12 yazı ayrıca
  seçilir. Aday havuzu `yazi-adaylari-2.html` (36 yazı).
- Masaüstü tarayıcıda ortanca kare 16,7 ms. Telefonda ve kulakla denenmedi;
  `lib/` değişmedi. Font lisansı seçimden sonra denetlenecek.

## 2026-12-24 — Açılış logosu, 7. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı 6. turdan "Dört ışık"ı seçti; ekranın dört eşit parçaya bölünüp
  birleşmesini ve "Vocalart" yazısının logo gibi durmasını istedi.
- `design-exports/acilis-logo-2026-12-24/tur7.html`: ışık "Sütun", "Çeyrek",
  "Huzme", "Eğik"; yazı Gloock, Bodoni Moda, Fraunces, Yeseva One, Shrikhand ve
  bantlı Gloock. Işık ve yazı ayrı ayrı seçilir. Adaylar: `yazi-adaylari.html`.
- Masaüstü tarayıcıda ortanca kare 16,7 ms. Telefonda ve kulakla denenmedi;
  `lib/` değişmedi. Yazılar çalışmada Google Fonts'tan yüklenir; seçilen font
  lisansı denetlenip pakete eklenecek.

## 2026-12-24 — Açılış logosu, 6. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı 5. turdan "Gün ışığı" ve "Stüdyo ışığı"nı seçti; dört sesin gölgede
  ya da yansımada temsil edilmesini istedi.
- `design-exports/acilis-logo-2026-12-24/tur6.html`: "Dört cam", "Dört gölge"
  (gün ışığı); "Dört ışık", "Dört yansıma" (stüdyo). Girişler 0,80 / 1,28 / 1,76 /
  2,77; birleşme 3,54 Mi majör; uygulama 5,0–5,5 sn. Son kare özgün logodur.
- `lib/` değişmedi. Telefonda ve kulakla denenmedi.

## 2026-12-24 — Açılış logosu, 5. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı 4. turu fazla basit buldu; farklı, profesyonel tasarım ve araştırma
  istedi. Bulgu: Apple TV (gerçek cam) ve HBO (pirinç) açılışlarında logo değil
  ışık ve kamera hareket ediyor.
- `design-exports/acilis-logo-2026-12-24/tur5.html`: "Stüdyo ışığı", "Gün
  ışığı", "Bant", "Odak". Özgün görüntü, çıkarılan yükseklik haritasıyla
  (`kaynak/derinlik.js`) ışıklandırılır; son kare `logo_master.webp`'dir. Yalnız
  "Bant" hareket sırasında ayrılmış nota ve bant katmanlarını kullanır.
- Logo 3,54 Mi majörde tamam, uygulama 4,85–5,35 sn. Masaüstü tarayıcıda 538 px
  genişlikte ortanca kare 16,7 ms. Telefonda ve kulakla denenmedi; `lib/`
  değişmedi.

## 2026-12-24 — Açılış logosu, 4. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı 3. turun hiçbirini beğenmedi: çoğunda logo özgün değildi ve fazla
  süslüydü. Uygulama örnekleri incelendi (düz zemin, ortada logo, kısa süre).
- `design-exports/acilis-logo-2026-12-24/tur4.html`: "Yalnız logo", "Logo ve
  isim", "Simgeden açılış". Logo, `logo_master.webp` dosyasının birebir
  kopyasıdır. Uygulama 2,25. saniyede tam görünür, ses altta sürer.
- `lib/` değişmedi. Telefonda ve kulakla denenmedi.

## 2026-12-24 — Açılış logosu, 3. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı yönü: koronun dört sesi taklit edilsin, animasyon az ve sakin olsun,
  sanatsal bir eda taşısın; birbirinden farklı on çalışma.
  `design-exports/acilis-logo-2026-12-24/tur3.html`: Ebru, Kâğıt oyma, Titreşen
  kum, Mürekkep, Dört tel, Bakış açısı, Dört şarkıcı, Gün doğumu, Denge, Dört
  baskı.
- Girişler bas 0,80, tenor 1,28, alto 1,76, soprano 2,77; logo 3,54 Mi majörde,
  uygulama 5,00–5,85 sn arasında görünür. Kayıtta sesler ayrı ayrı girmez; sıra,
  kayıttaki dört belirgin ana oturtulan bir yorumdur.
- Hepsi 2B tuval yolu ve zamana bağlıdır (Flutter CustomPainter'a taşınabilir).
  Masaüstü tarayıcıda ses kapalı oynatıldı: ortanca kare 16,7 ms. "Mürekkep"
  takılıyordu, biten darbeler saklanınca düzeldi (%95: 17,4 ms). Telefonda ve
  kulakla denenmedi. `lib/` değişmedi.

## 2026-12-24 — Açılış logosu, 2. tur (yalnız tasarım; onay açık, commit yok)

- Kullanıcı 1. turu yetersiz buldu ("daha iyisini yapabilirsin").
  `design-exports/acilis-logo-2026-12-24/tur2.html`: tek çalışma, "Sesler
  birleşir, nota doğar". Jöle damla her girişte bölünür (1–6), 3,54 Mi majörde
  notaya akar ve ekran aydınlanır; 4,02 bant; 4,98 nota "Hemen çalış" düğmesine
  atlar, "Bugün" oradan açılır.
- Damlaların titreşimi ve zemindeki halkalar kaydın ölçülen ses düzeyinden gelir.
  Biçim, notanın uzaklık haritasıyla parça gölgelendiricide çizilir
  (`kaynak/uzaklik.js`).
- Masaüstü tarayıcıda ses kapalı sonuna kadar oynadı: ortanca kare 16,7 ms, en
  uzun 17,7 ms, ses–görüntü farkı en çok 0,03 sn. Telefonda ve kulakla
  denenmedi. `lib/` değişmedi.

## 2026-12-24 — Açılış logosu, 1. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı isteği: ses uygulama açılırken çalsın, logo gösterme animasyonu
  birlikte çalışılsın. `design-exports/acilis-logo-2026-12-24/index.html`: "Bant
  tutuyor", "Dört ses, bir nota", "Harfler söylüyor".
- Hareketler kaydın akorlarına oturur (0,80 Fa; 2,77 Sol; 3,54 Mi majör);
  uygulama 4,75–5,30 sn arasında görünür, ses altta sürer. Çizim yalnız zamana
  bağlıdır. Uygulama simgesi nota ve bant katmanlarına ayrıldı (`kaynak/katman.js`).
- `lib/` değişmedi. Üç çalışma tarayıcıda ses kapalı sonuna kadar oynadı; kareler
  görüntüyle denetlendi. Telefonda ve kulakla denenmedi.

## 2026-12-23 — KARSILAMA-01: karşılama sesi uygulamada (hak izni açık)

- Kullanıcı kararı: ses eklensin, TestFlight sürümünde bulunsun; izinleri kendisi
  alacak. Ses: önce "Koro ve Dönüş", 2026-12-24'te kullanıcının isteğiyle **"Koro ve
  piyano"**, 9 sn (`assets/audio/welcome/welcome.mp3`, git dışında).
- `lib/infrastructure/audio/welcome_sound.dart`, `trainer_app.dart`: günün ilk
  soğuk açılışında, kayıt bittikten sonra ana ekranla birlikte başlar; hiçbir şeyi
  bekletmez. Tanıtımda, okunamayan kayıtta ve başka ses çalarken susar. Yeni sayfa,
  ders sesi ya da uygulamadan çıkış sesi kısarak durdurur. Uygulamanın ses oturumu
  değiştirilmez, böylece çalışma sesleri etkilenmez.
- Ayarlar > Uygulama > Karşılama sesi. Ses pakette yoksa anahtar görünmez. Yeni
  kayıt alanları: `prefs.welcomeSound`, `welcomeDay`.
- Kilit: `tool/welcome_gate` sesi yalnız debug derlemesine ve iOS beta kanalına
  (`RESONIA_CHANNEL=beta`) koyar; öbür yayın derlemelerinde dosya boştur.
  **Beta paketi App Store incelemesine gönderilmez.** Kural ve izin adımı:
  `assets/audio/welcome/README.md`.
- Kontrol: format ve analyze temiz. Tüm testler üç parçada: 1146 ve 1126 geçti;
  üçüncüde 1145 geçti, `works_screens_test` "fits a small phone with large text"
  yük altında bir kez düştü, tek başına iki kez geçti. Yeni testler:
  `welcome_sound_test`, `welcome_gate_test`.
- İmzasız iki iOS yayın derlemesi: `RESONIA_CHANNEL=beta` paketinde ses 290106
  bayt, kanalsız pakette 0 bayt. IPA üretilmedi, TestFlight'a yükleme yapılmadı.
- iPhone 17 simülatörü: ses 9 sn çaldı ve temizlendi; aynı gün ikinci açılışta
  çalmadı; derse girince durdu; ardından ders sesi çaldı; ayar göründü.
- 2026-12-24: piyanolu ses konduktan sonra simülatör derlemesinde dosya özeti
  kaynakla aynı; ses baştan sona çaldı. Yayın derlemesi yinelenmedi (kilit aynı).
- Denenmedi: gerçek telefon, sessiz anahtarı, Bluetooth, başka uygulamada müzik
  çalarken açılış, Android, kulakla dinleme.

## 2026-12-23 — Karşılama sesi, 6. tur (uzun çeşit seçildi; hak izni açık, commit yok)

- Kullanıcı kendi koro kaydından 7,8 saniyelik "uzak" kesitini verdi ve süslenmesini
  istedi. `design-exports/karsilama-2026-12-23/tur6.html`, `tur6.js`. Kayıt
  `koro-kayit/` altında ve `.gitignore` ile git dışında; dış hizmete yüklenmedi.
- Ölçüm: Fa majör yedili (0,80 sn), Sol (2,77), Mi majör (3,54); akort +9 sent.
- Üç kısa (6,4 sn), iki uzun (9 sn) düzen ve dokunulmamış hali. Eklenenler: kullanıcının
  piyano kayıtları, ElevenLabs arşivindeki çan sesiyle "Dönüş" (Mi majörde), salon
  yankısı (yapay efekt).
- Açık kapı: önceki mesajdaki "Güzelleme" (Hasan Uçarsu) ise besteci, söz yazarı
  tarafı, koro/şef ve kaydı yapan için yazılı izin gerekir. İzin netleşmeden
  uygulamaya girmez. `lib/` ve `assets/` değişmedi.
- Seçim: kullanıcı uzun, kaydın tamamını istedi ("Koro ve Dönüş", 9 sn). Dosya:
  `koro-kayit/karsilama-uzun.wav` ve `.mp3` (git dışında).
- Kontrol: çan notaları, düzeyler ve kırpılma ölçüldü; altı düğme ses kapalı sonuna
  kadar çaldı (son düzey ayarından önce). Kulakla dinlenmedi.

## 2026-12-23 — Karşılama sesi, 5. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı serbest kullanılabilen, dört ya da altı sesin tınladığı kısa bir an
  istedi. Kaynak: United States Army Chorus, "Silent Night", 2010
  (commons.wikimedia.org/wiki/File:Silent_Night_(choral).ogg). Commons etiketi:
  PD-USGov-Military-Army (kayıt), PD-old-100 (eser). Kamu malı dayanağı ABD federal
  eser kuralı; ABD dışı için ayrıca hukuki doğrulama yapılmadı.
- `design-exports/karsilama-2026-12-23/tur5.html`, `tur5.js`: üç an (141,35; 17,75;
  57,85. saniyeler) ve "Dönüş" ile dört düzen. Koro Re majör; koroya dokunulmadı,
  "Dönüş" 2,42 yarım ses yukarı taşındı.
- Dosya indirilmedi, `lib/` ve `assets/` değişmedi. Commons art arda isteği
  sınırladı; aynı topluluğun öbür kayıtları taranamadı.
- Kontrol: akor ve bitişler ölçüldü, yedi düğme ses kapalı sonuna kadar çaldı.
  Kulakla dinlenmedi. Kullanıcının kendi koro kaydı seçeneği de açık.

## 2026-12-23 — Karşılama sesi, 4. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı en çok "Dönüş"ü (Mi Sol La Do) beğendi, hazır koro sesi istedi.
  `design-exports/karsilama-2026-12-23/tur4.html`, `tur4.js`: aynı ezgi beş koro
  düzeniyle. `lib/` ve `assets/` değişmedi, dosya indirilmedi, kredi harcanmadı.
- Mixkit 655 "Bless choir", 656 "Choir bell bless", 663 "Cinematic angelical
  choir": üçü de Do'da, perde kaydırılmadı. Mixkit Sound Effects Free License:
  ticari projede ücretsiz, atıf istemiyor; tek başına dağıtılamaz. Seslerin
  gerçek koro kaydı olduğu sitede yazmıyor.
- Gerçek şarkıcı seçeneği: github.com/thepok/epic-choir (VocalSet'in 20
  şarkıcısı, CC BY 4.0, atıf zorunlu). Sayfada yalnız örneği çalar. Dönüş'ü
  söyletmek için örnek dosyaları indirmek gerekir; kullanıcı izni bekliyor.
- Freesound robots.txt otomatik erişimi yasakladığı için kullanılmadı.
- Kontrol: akor ve nota uyumu spektrumdan, altı düğme ses kapalı sonuna kadar.
  Örnek yalnız hazırlanma ve başlangıç açısından denendi. Kulakla dinlenmedi.

## 2026-12-23 — Karşılama sesi, 3. tur (yalnız tasarım; seçim açık, commit yok)

- Kullanıcı ikinci turdan "Piyano ve koro"yu çeşitlendirmemi, "Dört nota"nın
  ezgisini değiştirmemi istedi. `design-exports/karsilama-2026-12-23/tur3.html`,
  `tur3.js`; `kaynak/piyano.js` dört yeni piyano ezgisi yazar. `lib/` değişmedi.
- Piyano ve koro: Soru ve cevap, Büyük giriş, Önce koro, Sakin (ilk hali de var).
  Piyano kullanıcının kaydı; Sakin'de koro iki, Büyük giriş'te bir yarım ses indi.
- Dört nota: Dönüş (Mi Sol La Do), Kayan (La Mi Re Do), Merdiven (Sol La Re Do),
  Kapanış (Mi Re Sol Do). Kaydın kendi iki vuruşu ayrılıp en çok yedi yarım ses
  kaydırıldı; yeni ton üretilmedi.
- ElevenLabs kayıtları tarayıcıda kaynağından okunur, projeye yazılmadı. Yeni
  kredi harcanmadı.
- Kontrol: nota sıraları spektrumdan doğrulandı, on düğme ses kapalı sonuna kadar
  çaldı, kırpılma yok. Kulakla dinlenmedi.

## 2026-12-23 — Karşılama sesi, 2. tur (yalnız tasarım; seçim açık, commit yok)

- Kapsam: `design-exports/karsilama-2026-12-23/` (`index.html`, `sesler/`,
  `kaynak/piyano.js`). `lib/`, `assets/` ve `pubspec.yaml` değişmedi.
- ElevenLabs'ta 18 kredi kalmıştı; `eleven_text_to_sound_v3` ile üç ses üretildi
  (6 + 5 + 5 kredi): Üç ses, Marimba, Islık. Yenilenme: 12 Ocak 2027. Müzik modeli
  tahmini: 3 sn 37,5, 6 sn 75 kredi.
- Kullanıcının kendi piyano kayıtlarından yeni ezgi: `cagri.wav` (Do),
  `cagri-re.wav` (Re, koronun altına). Sentez ve perde kaydırma yok.
- ElevenLabs hazır arşivinden iki koro ve bir cıngıl sayfada kaynağından çalar;
  projeye indirilmedi. Adresler `index.html` içinde. Site koşullarına göre ücretli
  planda ticari uygulama içinde kullanılabilir, tek başına dosya olarak
  dağıtılamaz, lisans münhasır değildir. Hesap: starter.
- Kontrol: sekiz düğme de tarayıcıda hatasız sonuna kadar çaldı (ses kapalı);
  başlangıç/bitiş ve yükseklik ölçüldü. Kulakla dinlenmedi: ezginin güzelliği,
  sözlerin anlaşılırlığı ve yapaylık hissi kullanıcı kararı.
- Rakipler: beş mağaza tanıtımının ilk ~5 saniyesi ve Rotori karşılaması ölçüldü.
  Bunlar uygulama açılış sesi değildir. Duolingo, Yousician, Simply Piano/Sing için
  tanıtım sesi bulunamadı; Duolingo bilgisi ses tasarımcısının kendi sayfasından
  (ambroseyu.com/work/duolingo-sonic-identity).

## 2026-12-23 — RITIM-JOLE-01: jöle, dokunarak ritim ekranında

Kullanıcı jöle için "dolgun" piyano sesini seçti; yalnız `RhythmImitationScreen`.

- Yeni `jelly_scene.dart`: vuruş başına bir jöle, genişlik = bekleme. Yalnız
  gösterir. Kulakla seviyelerde sonuç gelene kadar tek jöle. Az hareket: top
  uçmaz. Her şey durunca çizim de durur.
- Mavi sahnenin tamamı dokunma alanı (eski yuvarlak düğme kalktı). Zaman yine
  pointer-down motor damgası; skor, tolerans, geçme ölçütü değişmedi.
- `assets/audio/jelly/`: 4 nota + 2 sonuç sesi, kullanıcının kendi piyano
  kaydından. Dosya okunamazsa eski tık. Referans ve dokunuş aynı notayı çalar.
- Aksak ve değişen ölçü ezgisiz, tek nota; tiz ölçü başı yalnız program
  çalışmasında (kontrolde yok). Metinde "tiz tık" → "tiz ses".
- Sonuç sesi yalnız ölçülmüş, puanlanan turda. Top, oynatıcı klibi alınca
  başlar (`referenceStarted`).
- Kontrol: format ve analyze temiz; tüm testler parça parça koştu.
  `range_ladder_test` "play-and-listen run…" yük altında bir kez zaman aşımı
  verdi, tek başına 22/22 geçti. 11 yeni test. iPhone 17 simülatöründe tam tur.
- Son düzeltme (tam koşudan sonra): son notanın kuyruğu tempoya bağlandı
  (400–600 ms); 5/8 ve 7/8'de vuruş 545 ms, sabit 600 ms erken ilk dokunuşu
  yutardı. "Noktasız" → "yalnız kulağınla". Sonra format, analyze ve ilgili 278
  test yeniden koştu; tam paket yeniden koşmadı.
- Sınır: ses kulakla dinlenmedi; ses–görüntü gecikmesi ve dokunuş sesi gerçek
  cihazda ölçülmedi; ezginin ritim öğrenmeye etkisi eğitimci onayı bekliyor.

## 2026-12-23 — Jöle: sentez yerine gerçek piyano kaydı

- Kullanıcı kararı: zemin jöle; ses yapay (AI) hissi vermemeli.
- `design-exports/jole-2026-12-23/`: Dolgun (öneri), Kısa, Yumuşak. Vuruş,
  sayım, başardın ve olmadı sesleri `assets/audio/piano/notes` kayıtlarından
  (hak: `cleared_partial`, sahibi onaylı); perde kaydırma, yankı, sentez yok.
- Kullanıcı "İndir ve ekle" dedi: `kaynak/vsco2-ce/` altında 8 `VlnEns_Pizz`
  kaydı ve CC0 metni; depo özetleriyle birebir. Dosya adları gerçek perdenin
  bir oktav altında. Pizzicato = keman + bir oktav pes kısık piyano; la ve do
  komşu notadan iki yarım ses kaydırıldı.
- `clap.wav` lisansı teyit bekliyor, prototipe alınmadı. Alkış ekranında
  sıra öğrencideyken ses çalmaz. `lib/` değişmedi, Flutter kontrolleri
  çalıştırılmadı; kulak ve cihaz onayı yok.

## 2026-12-23 — Sekme animasyonu, 2. tur

- Kullanıcı kararı: sekme fikri ve şimdiki mavi palet kalır; ilk animasyon
  beğenilmedi, ses efektli özgün animasyon istendi.
- `design-exports/sekme-2026-12-23/`: jöle (öneri), su, gergin tel. Sesler
  kodla üretilir, dış ses yok. Fizik 60/30/7 karede karşılaştırıldı.
- Alkış ekranında sıra öğrencideyken efekt çalmaz; mikrofona karışma etkisi
  cihazda ölçülmedi. `lib/` değişmedi, Flutter kontrolleri çalıştırılmadı.

## 2026-12-23 — Alkış/ritim, mavi ve karşılama müziği tasarım çalışmaları

- Kullanıcı isteğiyle 33 uygulamanın mağaza görselleri ve açıklamaları
  incelendi; uygulamalar elde denenmedi.
- `design-exports/ritim-alkis-ses-2026-12-23/`: üç yön, üç ekran, dört palet
  (biri şimdiki). Öneri: Sekiş + Kobalt + Yankı. **Seçim kullanıcıda.**
- Karşılama sesleri kullanıcının piyano kayıtlarından, koro sentez. Tek
  ElevenLabs denemesinin dağıtım hakkı doğrulanmadı. Sesli karşılama
  onaylanırsa 20 Kasım'daki sessiz karşılama kararının yerine geçer.
- Prototip tarayıcıda denendi. `lib/` değişmedi; format, analyze ve test
  çalıştırılmadı. Mikrofonla alkış ve fiziksel cihaz denenmedi.

## 2026-12-23 — AUD-DEV-02 laboratuvar temizlik kapısı

- Kapatma hatası (kayıt temizliği, iptal, oynatma zaman aşımı)
  oturumu yeniden kullanıma kapatır; kayıt/kalibrasyon/tanı
  kanıtı kaldırılır, ikinci iptal hata durumunu silmez.
  Kapatıp açma yönlendirmesi görünür; yeni medya düğmeleri yok.
- Faz bildiriminde eşzamanlı iptalde izin/oynatma/okuma/durdurma
  komutu veya geç zamanlayıcı açılmaz. Kapanış backend'i
  yine serbest bırakmayı dener.
- 6 yeni regresyon ve mevcut temizlik testinin genişletilmesiyle
  125 hedefli test geçti. İlk koşuda fake-async kapanış sinyali
  beklentisi başarısız oldu; gerçek async kapanış testi ve fake
  görünür faz kontrolü ayrıldı. Biçim kontrolü ve hedefli analiz temiz.
  Eşzamanlı koro düzenlemeleri nedeniyle tam test yeniden koşulmadı.
  Fiziksel ses kaynağı kapatma/açma doğrulaması açık.

## 2026-12-23 · 1.0.63 (63) TestFlight'a yüklendi

- Kullanıcı "ipa testflight" ve "girdim, TestFlight'a yükle" dedi. Kaynak
  `acaeea8` (KORO-GIRIS-01/02, CONS-02f dahil) + sürüm artışı, geçici kopyada.
  Ana klasördeki commit'siz AUD-DEV-02 işi pakette yok.
- `flutter build ipa --release`; define'lar 1.0.62'dekilerle aynı, geçici JSON
  silindi. İlk dışa aktarma "No Accounts" ile düştü; kullanıcı Xcode'da Apple
  hesabına girdikten sonra aynı arşivden dışa aktarıldı.
- `verify_ios_ipa.py` geçti: Apple Distribution L3Z9U2B39K, yetkiler, 25
  gizlilik manifesti, 1.0.63 / 63. `Vocalart.ipa` 51916876 bayt, SHA-256
  `ec56fe8f033fe30b7ea68690b5ce8950cd960ca248f4cfcca9b7b161195583cc`;
  kopyası `build/ios/ipa-1.0.63+63/`.
- `xcodebuild -exportArchive` (`destination=upload`) 17:06'da "Upload
  succeeded"; App Store Connect'te işleniyor. Fiziksel cihaz denemesi yok.

## 2026-12-23 — KORO-GIRIS-02 koro kendi ana sayfasına açılır

- Bulgu (KORO-GIRIS-01 simülatör denemesi, sahte sunucu): bekleme ekranı "koro
  burada açılır" diyordu, onaydan sonra liste geliyor, satır da üye listesini
  açıyordu. Ana sayfa listenin en altındaki "Ödevler ve kayıtlar"daydı.
  Davranış yeniden tasarımdan eskidir. Kullanıcı: "Düzeltmeleri yap".
- Koristin tek korosu, onaydan ya da yeni telefonda girişten sonra kendiliğinden
  okunur ve ana sayfası açılır. Açık yaş/veli sorusu, bekleyen başka istek veya
  birden çok koro varsa liste kalır. Okuma başarısızsa neden söylenir, liste
  kalır, dokunuş yeniden dener.
- Listede koroya dokunmak ana sayfayı açar. Drive'ı bağlı olmayan şefte önce
  kurulum (üye) sayfası açılır. "Koro ekle ya da katıl"dan seçilen koro da
  koro modunun sekmelerinde açılır.
- Koristin ana sayfasına "Üyeler" satırı eklendi (liste ve korodan ayrılma
  orada). Oradan gelen koriste takvim ve ödev satırları yinelenmez.
- Prova yanıtından sonra "Yanıtını yalnız sen ve şef görür." yerinde kalır;
  alttaki kart kaymaz. Ad ve koro adı alanları büyük harfle başlar.
- Sunucu, şema ve paketler değişmedi.
- Yeni test: `test/choir/choir_open_test.dart` (5 test).
- Doğrulama: biçim ve tam analiz temiz; tam test üç parçada 3375 geçti, 15
  atlandı. İlk koşuda `range_ladder_test` paylaşım adımı (sabit 150 ms
  bekleme) yük altında bir kez düştü; tek başına 5/5, parçanın yeniden
  koşusunda da geçti.
- Sınır: yeni akış yalnız widget testinde gerçek `HomeShell` ve sahte sunucuyla
  denendi. Simülatör derlemesi makine yükü nedeniyle durduruldu. Gerçek
  telefon ve girişli gerçek sunucu denemesi açık.

## 2026-12-23 — KORO-GIRIS-01 koro girişi baştan tasarlandı

- Kullanıcı isteği: "koro modülünün girişini tasarımını baştan yap." "Giriş"
  hem korosu olmayanın kapısı (`ChoirTab`) hem koronun ana sayfası
  (`ChoirScreen`) olarak alındı. Palet, yazı, kit ve diğer ekranlar aynı.
- Yeni: `choir_arc.dart` (Koro yayı), `choir_entry.dart` (kapı),
  `choir_home_cards.dart` (başlık, etkinlik, sıradaki ödev), `home_text.dart`.
- Kapı: oturumsuz, korosuz, onay bekleyen, çevrimdışı, liste ve sunucusuz
  durumların her birinde tek ana düğme. Hesap satırları sayfanın altında.
- Ana sayfa: koro adı aynı zamanda koro seçici. Koristte sıradaki etkinlik
  (yanıt yerinde verilir, eski not korunur) ve sıradaki tek ödev; şefte önce
  dinleme sırası, sonra etkinlik ve ödevler. Korist yoksa önce davet.
- Yay, 6 ve üstü koristte şefe gerçek yanıtları gösterir; yanıt vermeyen
  ayrı görünür, uydurulmaz. Yanıtı yalnız kendisi ve şef görür.
- Yenileme başarısızsa uyarı sayfanın başında; normal zaman satırı altta.
- Kullanılmayan 19 metin kaldırıldı. Sunucu, şema ve paketler değişmedi.
- Doğrulama: biçim ve tam statik analiz temiz; tam test 3 parçada 3370 geçti,
  15 atlandı (14'ü eskiden, 1'i görüntü turu). Görüntü turu 33 ekran: açık,
  koyu, İngilizce, 320 px × 1,8 yazı; taşma yok.
- Tam koşudan sonra yalnız koro dosyalarında iki düzeltme: korist yokken yay
  boş yerleri gösterir; "yanıt yok" tek tondadır. Ardından koro testleri,
  biçim ve tam analiz yeniden geçti.
- Sınır: görüntüler widget testinden; simülatör, gerçek telefon, girişli
  gerçek sunucu ve gerçek şef/korist denemesi yapılmadı. Yayımlanmadı.

## 2026-12-22 · 1.0.62 (62) TestFlight'a yüklendi

- Kullanıcı "IPA'yı hazırla" ve "IPA hazır olunca TestFlight'a yükle" dedi.
  Kaynak `323ec96` (KORO-REF-01 F0–F2, SESSION-01) + sürüm artışı, geçici
  kopyada; ana klasörde o sırada süren commit'siz işler pakette yok.
- Aynı kaynak kodun tam testi commit'ten önce geçti: 3354 geçti, 14 atlandı.
- `flutter build ipa --release`; define'lar 1.0.61'dekilerle aynı, geçici
  JSON silindi. `verify_ios_ipa.py` geçti: Apple Distribution L3Z9U2B39K,
  yetkiler, 25 gizlilik manifesti, 1.0.62 / 62. `Vocalart.ipa` 51880310
  bayt, SHA-256
  `32f257f79f753c46e44dcfc9f80ec95fc923f2776cd18bc86ddc3b378da1f55c`;
  kopyası `build/ios/ipa-1.0.62+62/`.
- `xcodebuild -exportArchive` (`destination=upload`) 19:44'te "Upload
  succeeded"; App Store Connect'te işleniyor. Fiziksel cihaz denemesi yok.

## 2026-12-22 — CONS-02f referans/cevap ses yolu

- Sıralı 2/3/4 ses oturumunda referans öncesi ve doğal bitiş/hatırlama
  gecikmesi sonrasında yol probu okunur. Cevap öncesi aynı imza
  aranır. Bildirimsiz değişim veya bilinen yol bilgisinin kaybı
  dinleme hakkını geri vermeden cevap açılışını reddeder;
  kalibrasyon geçersizleşir.
- Kayıt/oynatıcı temizliği başarısızsa aynı oturumda kalibrasyon,
  referans ve cevap yeniden açılamaz; tekrar iptal hatayı silmez.
  Eski epoch tamamlanınca yeni işlemin meşguliyetini temizlemez;
  iptal sonrası geç başlatma/okuma komutları engellenir.
- 4 yeni regresyon dahil 66 hedefli test, 855 dosyalık biçim
  kontrolü (0 değişiklik) ve tam statik analiz geçti.
  Tam Flutter koşusu: 3358 başarılı, 14 atlanan, 0 başarısız
  (10 dk 11 sn).
  Sahte kaynak ve tanı testleri; lisanslı gerçek piyano bankası,
  fiziksel iOS/Android ve eğitimci doğrulaması yok.

## 2026-12-22 · KORO-REF-01 F2: migration canlıda

- Kullanıcı onayı ("F2 migration'larını canlıya al"). Proje
  `vocalart-koro`; `supabase db push --dry-run` yalnız `20261222120000` ve
  `20261222120100` dosyalarını listeledi, `supabase db push` ikisini uyguladı.
- Önce: değişecek üç fonksiyon canlıda repodakiyle aynıydı; canlıda koro,
  ödev ve kayıt yoktu.
- Sonra, salt okunur: fonksiyonlar, yetkiler, tetikleyiciler, satır güvenliği
  ve türler yerelde sınananla aynı (21/21). Girişsiz kullanıcı yeni tabloyu
  okuyamaz, değiştiren fonksiyonları çalıştıramaz.
- Canlı API'ye girişsiz üç çağrı 42501 ile reddedildi.
- Yapılmadı: girişli uçtan uca deneme, pgTAP'in canlıda koşması.

## 2026-12-22 · KORO-REF-01 F2: eserler ve zor yer

- Kullanıcı "F2'ye başla" dedi. Migration yazıldı; canlıya alma ayrı izin.
- **Eser:** `work.dart`, `work_repo.dart`, `works_screen.dart`. MIDI, nota,
  kayıt ve ödevler tek sayfada; ödev parçası esere `workId` ile bağlanır.
  Seçilen eserin dosyası yeniden yüklenmez.
- **Geçiş:** `work_suggestions_screen.dart` eski ödevlerden öneri çıkarır;
  şef birleştirir, ayırır, onaylar. Yarıda kalan kayıt yeniden denenince
  eser ikilenmez.
- **Basamak:** eser ve ölçü aralığına bağlı; ikinci ödevde korunur.
- **Zor yer:** çalışma ekranında 2–4 ölçü döngüsü, basamağı ilerletmez;
  döngüden önce başlayıp süren nota da duyulur.
- **Eşitleme:** koro başına sürüm sayacı; değişmediyse veri çekilmez.
- **Sunucu:** `20261222120000` ve `20261222120100`. Migration canlıda
  değilken çevrimiçi koroda Eserler görünmez.
- **pgTAP (izinle indirildi: PGlite, projenin dışında):** yerel Postgres
  17.5'te Supabase rolleri, varsayılan yetkiler, `auth` ve `vault` taklit
  edildi. İlk koşu gerçek bir hata buldu: `_breaks_takes` eski ödevi
  kendisiyle karşılaştırıyor, kayıt gelmiş parçayı korumuyordu (`p` adı
  ilk alt sorgunun sütununa bağlanıyordu). Düzeltildi, dört kontrol
  eklendi. Son durum: `choir_works_test` 42/42; 14 dosyanın 13'ü geçti.
  Migration, içinde koro, ödev ve kayıt olan veritabanına da uygulandı.
- Bulundu, dokunulmadı: `melody_duels_test` 7. kontrol, F2'den önce de
  kalıyor. Erişim doğru reddediliyor (42501); test, açıklamayı hata metni
  sanıyor.
- **Eski sürüm:** 1.0.61 kodu yeni satırları, paketi ve yerel belgeyi geçici
  bir kopyada hatasız okudu. Bu deneme repoda kalıcı test değildir.
- Eski çalıcı satırı 320 piksel genişlikte taşıyordu; düzeltildi.
- Kontrol: `1747bee` + F2, eşzamanlı SESSION-01 değişiklikleri **olmadan**,
  ayrı kopyada. Format ve analyze temiz; tam test (iki parça) 3349 geçti,
  14 atlandı, **1 başarısız**: `range_ladder_test` "play-and-listen run"
  (`pumpAndSettle` zaman aşımı, yüksek yük). Tek başına üç koşuda 22/22
  geçti. Mevcut koro beklentileri değişmedi; `supabase_choir_remote_test`
  ve `fake_choir_remote` genişledi. Görüntüler:
  `design-exports/koro-f2-2026-12-22/`.
- SESSION-01 ile birlikte tam test: 3354 geçti, 14 atlandı, hata yok;
  format ve analyze temiz.
- Sınır: yerel Postgres gerçek Supabase değildir; gerçek telefon, gerçek
  sunucu ve kulakla dinleme yapılmadı. Push ve yayın yok.

## 2026-12-22 — SESSION-01 izin ve kayıt öncesi ses yolu

- Tek nota/ezgi ortak oturumu izin sonrasında referans veya mikrofon
  açmadan önce, cevap için de referans tamamlandığında ses yolu
  imzasını tekrar okur. Farklı imza veya bilinen probun kaybında
  nötr kesinti; kayıt, DSP ve sonuç yok; kalibrasyon sıfırlanır.
- İzin sırasında kalibrasyon ve cevap, referans sonrası farklı
  çıkış ve prob kaybı için dört yeni sahte kaynak regresyonu.
- Önceki F1 tam koşusunda kararsız kalan laboratuvar kalibrasyonu
  ve ders PCM okuma testleri aşama/okuma sinyaliyle bekler.
  İlk hedefli koşuda dört ezgi testi sabit süre beklentisinde
  başarısız oldu; bunlar da aşama/sinyal beklemesine geçirildi.
- Son hedefli koşu: 141 başarılı, 0 hata. Altı dosyanın biçim
  kontrolü ve hedefli statik analiz temiz. Tam statik analizde
  eşzamanlı koro çalışmasının `test/choir/works_screens_test.dart`
  dosyasında kullanılmayan import uyarısı vardı; bu dosyaya
  dokunulmadı. Tam test paketi yeniden çalıştırılmadı.
- Fiziksel iOS/Android cihaz, izin ve gerçek ses yolu QA açık.

## 2026-12-22 · KORO-REF-01 F1: sesli ısınma

- Kullanıcı "Ortak çalıcıyla başla" dedi (karar 7). Sunucu ve paketler
  değişmedi.
- **Ortak kod:** `WarmUpPattern` → `SungPattern` (`sung_pattern.dart`);
  çalma, durma ve kesilme `pattern_guide.dart`; kontur çizimi
  `pattern_contour.dart`. Kişisel ısınma bunları kullanır, ekranı ve üç
  kalıbı aynı.
- **Korist:** `choir_warm_up_screen.dart`, 5 ve 10 dakika. Dinle, söyle,
  yarım ses yürü; ses yoksa ilerlemez, dokunuşu bekler. Nefes rehberi kendi
  ekranında açılır. Dört yeni kalıp: "ng" → a, mi-me-ma-mo-mu, kesik beş
  nota, sessiz sayı.
- **Şef:** `rehearsal_warm_up_screen.dart`, 7 adım; ½ pes, tekrar, ½ tiz,
  sessiz mod, isteğe bağlı kendiliğinden yürüyen ton.
- **Ekran açık:** küçük platform kodu (`vocalart/keep_awake`), indirme yok.
- **Öteki ses grupları:** Egzersiz sekmesinden açılır.
- Eğitimci inceleme listesine üç ısınma eklendi.
- Kontrol: format ve analyze temiz; tam testte (iki eş zamanlı parça, 349
  dosya) 3316 geçti, 14 atlandı, **2 başarısız**: `trainer_pitch_sing_session`
  (route interruption during PCM read) ve `audio_lab_calibration` (expired
  calibration). İkisi milisaniyelik gerçek süre kullanır; ayrı koşuda 10/10
  geçti, doğrudan kullandıkları kod bu işte değişmedi. Yük altında kararsız
  sayıldı, düzeltilmedi. Mevcut testlerin hiçbiri değişmedi. Test edilen: her kalıp ve ton kayıttan çalar, sınır
  aşılmaz, arama iki ton arasında da durdurur, 320×568 ve 2× yazıda yeni
  ekranlar taşmaz. iOS simülatör derlemesi geçti. Android'de Gradle
  derlemesi **koşmadı**: çevrimdışı önbellekte bir Gradle eklentisi yok.
  Kotlin dosyaları yerel derleyiciyle, lifecycle taslağıyla derlendi.
  Görüntüler: `design-exports/koro-f1-2026-12-22/`.
- Bulundu, dokunulmadı: nefes ekranı 320×568 ve 2× yazıda taşıyor.
- Koro ısınması, Ayarlar'da başka ses rengi seçili olsa da piyano kayıtlarını
  çalar. Kişisel ısınma eskisi gibi ayara uyar.
- Sınır: ses gerçek telefonda ve prova odasında dinlenmedi; hece ışığının
  sesle eşzamanı ve ekranın açık kalması cihazda denenmedi; içerik taslak,
  eğitimci görmedi. Push ve yayın yok.

## 2026-12-22 · KORO-REF-01 F0: güncel koro ve düzeltilebilir ödev

- Kullanıcı "F0'a başla" dedi. Sunucu, migration ve paket biçimi değişmedi.
- **Yenileme:** `choir_sync.dart` ayrıldı. Çevrimiçi koro açılınca, sekme
  değişince ve uygulama öne gelince okunur; en sık dakikada bir. Kayıt,
  çalışma ve dinleme ekranında bekler, kapanınca bir kez okur. Okuma
  sürerken yapılan değişiklik eski bilgiyle ezilmez. Son yenileme saati ve
  bağlantı sorunu görünür. Yenileme koroların sırasını artık değiştirmez.
- **Ödev:** Şef düzenler, kapatır, yeniden açar; çevrimiçi ve kayıt
  gelmemişse siler. Kayıt gelen parçanın ölçüsü, dosyası ve ses grubu
  korunur. Kapatma `closedAt` isteğe bağlı alanıdır; eski sürüm ödevi açık
  görür. Yüklü MIDI yeniden seçilir. Ödevi değişen taslaklar koristte
  "Gönderilemeyen kayıtların" altında kalır.
- **Ses grubu:** Koro ısınması ve melodi tekrarı korodaki ses grubunu
  kullanır; ölçülmüş aralık yine önce gelir.
- **Ana sayfa:** Sekmelerde olan satırlar kalktı; ses aralığı, lig ve
  festivaller **Diğer** altında.
- Testler bir hatayı yayımlanmadan yakaladı: yenileme kendini bekleyip
  hiç bitmiyordu; düzeltildi.
- Kontrol: format ve analyze temiz; tam test 3292 geçti, 14 atlandı (iki
  parça hâlinde, 347 dosyanın hepsi). Mevcut test beklentileri değişmedi;
  `fake_choir_remote.dart` genişledi, üç yeni test dosyası ve bir silme
  çağrısı testi eklendi. Görüntüler: `design-exports/koro-f0-2026-12-22/`.
- Sınır: gerçek sunucu, iki gerçek telefon ve şef/korist denemesi
  yapılmadı. Push ve yayın yok.

## 2026-12-22 · KORO-REF-01 koro refactor planı (yalnız plan)

- Kullanıcı koro modülünün baştan tasarlanmasını, ses açma çalışmalarının
  YouTube videolarından incelenmesini ve kapsamlı bir refactor planı istedi.
- Koro kodu, sunucu şeması ve önceki koro planları okundu. Videoların
  altyazıları ve bazı görüntüleri incelendi; ses duyulmadı, dosya indirilmedi.
- `docs/product/KORO_REFACTOR_PLANI_2026-12-22.md` yazıldı. Görsel dil
  değişmiyor; akış, veri ve kod düzeni yeniden tasarlanıyor.
- Uygulama kodu, test ve sunucu değişmedi; test koşulmadı. Fazlar kullanıcı
  onayı, içerik ise eğitimci/şef onayı bekliyor.

## 2026-12-22 · 1.0.61 (61) IPA oluşturuldu

- Kullanıcı "ipa oluştur" dedi. Kaynak `main` (`fb70627`) + sürüm artışı;
  uygulama kodu 1.0.60 ile aynı, bu yüzden testler yeniden koşulmadı.
- `flutter build ipa --release`; define'lar 1.0.60'takilerle aynı, geçici
  JSON silindi. `verify_ios_ipa.py` geçti: Apple Distribution L3Z9U2B39K,
  yetkiler, 25 gizlilik manifesti, 1.0.61 / 61. `Vocalart.ipa` 51709816
  bayt, SHA-256
  `506303da02c378a566ea051b04ef856780223ebdac5289f5aa5cfebee6b169d9`;
  kopyası `build/ios/ipa-1.0.61+61/`.
- TestFlight'a yüklenmedi; fiziksel cihaz denemesi yok.

## 2026-12-22 · 1.0.60 (60) TestFlight'a yüklendi

- Kullanıcı "bekleyen commit varsa maine at", "ipa oluştur" ve "testler
  geçince TestFlight'a yükle" dedi. Yerel `main` `9903e8c`'ye ileri sarıldı.
  Sonra kullanıcı "Main'e al ve push'la" dedi: birleşim commit'lenip `main`'e
  alındı ve GitHub'a gönderildi.
- Kaynak (kullanıcı kararı): ana klasörün commit'siz hâli +
  `feat/astra-yenileme` (`5cceac6`; R1, R11, R12), geçici worktree'de
  birleşti. Birleşim `main`'de; ana klasör de aynı gün `main` dalına
  geçirildi.
- Çakışmalar: alkış ekranı ve testinde ana klasörün hâli; ses sürücüsünde
  yalnız import'lar; ekran turunda astra'nın yapısı + `ob_listen` adımı (tur
  isteğe bağlı, koşulmadı). `trainer_store_v1.json` örneğine
  `wrongNoteLevel` eklendi.
- Doğrulama: biçim ve analiz temiz. Tam paket üç parçada koştu, 5 test düştü:
  2'si eksik `wrongNoteLevel`, 3'ü yük altında (yük ortalaması ~35) sabit
  süre bekleyen testler (`melody_session`, `audio_lab_calibration`,
  `range_result_share`). Örnek düzeltildikten sonra bu dört dosya art arda üç
  kez 36/36 geçti; tam paket baştan koşulmadı.
- `flutter build ipa --release`; define'lar (RESONIA_CHANNEL=beta, Supabase
  URL ve publishable key) 1.0.59'un derleme ayarından geçici JSON'a alındı,
  sonra silindi. `verify_ios_ipa.py` geçti: Apple Distribution L3Z9U2B39K,
  yetkiler, 25 gizlilik manifesti, 1.0.60 / 60. `Vocalart.ipa` 51710593 bayt,
  SHA-256 `ccbb5a59763fc351cedb558d37cd4dc3f45ce468c4e305be015a75188bf2af9d`.
- `xcodebuild -exportArchive` (`destination=upload`) 11:42'de "Upload
  succeeded"; App Store Connect'te işleniyor. Fiziksel cihaz denemesi yok.

## 2026-12-22 — KULLANIM-01: ilk açılış, Bugün, tur sonucu, koro uyarısı

- Kullanıcı kararı: puan merdiveni Bugün'den çıksın, "Taslak" uyarıları
  toplansın, ilk açılışta önce ses olsun. Renk, yazı, deste ve kuş aynı.
- İlk açılış: `Ob.listen` adımı isimden önce. İki nota yalnız dokununca
  çalar, cevaplar dinleyince açılır, atlanabilir; XP, seri ve kayıt yazmaz.
- Bugün: "Bugünün sırası" listesi ve üç kutu (`today_tile.dart`). XP
  merdiveni Gelişim'in seviye kartında, "Hazırlanıyor" notu Profil'de.
  Günlük XP hedefi seri ekranında ve oturum sonunda duruyor.
- Yarın: `TrainerStore.tomorrowCursor` programı yarının tarihiyle okur;
  kart, Yarın sekmesi ve 7 günlük plan aynı dersi söyler.
- Tur sonucu (`listen_result.dart`): büyük puan, soru başına işaret, "1. gün
  tamam", kaçan sorularda iki sesi dinleme (`compareMiss`; sayılmaz).
  Gün kartı yalnız kaydedilen temiz program turunda çıkar; seviye
  kontrolünde ve meydan okumada çıkmaz. Sıralama kartı tek satıra iner,
  kayıt aynı. Düğmeler hep ekranda.
- Koro Egzersiz: satırlardaki TASLAK etiketi yerine üstte tek uyarı;
  DENEYSEL etiketleri ve sağlık notu duruyor. Mavi kutulardaki yazı rengi
  zemine göre seçiliyor (`TC.contrastOn`).
- Söyle adımının başlığı, sınav hedefinin hazır olmayanlar cümlesi ve
  serbest aralık çalışmasının tam adları düzeltildi.
- "(ince)/(kalın)" 1. seviyenin ilk örneğinde duruyor: onaylı ses planı böyle.
- Açık: ritim ve dikte sonuçları, Program ve Gelişim düzeni, soru
  ekranları. Gerçek telefonda denenmedi, eğitimci görmedi.
- Serbest aralık sorusunun cevap düğmelerinde P4/P5 kısaltmaları duruyor;
  soru ekranı işine kaldı.
- Doğrulama: biçim ve statik analiz temiz. Tam paket üç grupta 3227 geçti,
  10 atlandı, 2 zaman aşımı (`range_ladder`, `range_result_share`; yük
  altında, tek başına 27/27 geçti). Paketten sonraki son iki düzeltme
  (dikte ekranlarına taslak notu, büyük yazıda alt alta dinleme düğmeleri)
  ilgili 292 testle denendi. `integration_test/app_journeys_test.dart`
  güncellendi, yalnız analiz edildi, çalıştırılmadı. Test çiziminde açık ve
  koyu tema, 320 px ve 1,6× yazı ile koro ekranları görüldü.

## 2026-12-22 — KORO-YIL-01 adım 3: "Bu hafta" kartı (ilk sürüm)

- `lib/choir/domain/year_program.dart` ve üretilen `year_program_data.dart`
  (52 hafta, TR/EN; kaynak `app_data.py`). Ekranı olmayan işler ve 10/8
  karta girmez.
- `ChoirWeekCard`: hafta seçimi `TrainerStore.answers['choirWeek']` içinde,
  koro başına; her pazartesi ilerler, 52. haftadan sonra yeniden sorulur.
  Ölçüm, puan ve "yapıldı" işareti yok. Ses dinlenmesi haftalarında (40, 41)
  ve boş haftada (47) söyleme işi yok.
- `ChoirExercisesTab`: satırlar tek çözücüden (`rowOf`) geliyor; kart ve
  gruplar aynı ekranları açıyor. Eser işleri Ödevler sayfasını açar.
- Doğrulama: koro ve öğretmen panosu testleri 251 geçti, 5 atlandı; koro
  analizi ve biçimi temiz. Tam paket çalıştırılmadı. Test çiziminde
  (gerçek yazı tipleri) seçimsiz, 9. ve 41. hafta ile seçim sayfası görüldü.
  Cihaz denemesi ve eğitimci onayı yok. İngilizce metinler gözden geçirilmedi.

## 2026-12-22 — KORO-YIL-01 adım 2: üç egzersiz koro sekmesine bağlandı

- `ChoirExercisesTab`: Tek ses eşleme (`SingNoteStationScreen`, deneysel ve
  puansız), Yanlış notayı bul (ortak katalogdan), Senkop
  (`RhythmImitationScreen`, yalnız `concept-syncopation`).
- `SingNoteStationScreen.category` eklendi; varsayılan "Deneme sınavı" kaldı.
- Rehberli blokların giriş ve adım sayfası panoda (web) gözle görüldü;
  yalnız bir blok açıldı. Koro sekmesinin kendisine ekranda bakılmadı.
- Doğrulama: koro, öğretmen panosu, sınav ve söyleme testleri geçti; analiz
  ve biçim temiz. Tam paket adım 2'den sonra yinelenmedi. Cihaz denemesi yok.

## 2026-12-22 — KARSILASTIR-01: yanlış cevapta iki sesi dinleme

- Programın bütün dinle-seç soruları (yön, ezgi şekli, aralık, derece,
  dizi, ölçü, karma tur) ile ezgi ve ritim diktesinde yanlış cevaptan sonra
  "Senin seçtiğin / Doğrusu" düğmeleri çıkar. Diktede "Senin yazdığın".
- Seçilen cevap aynı başlangıç notası, ton, yön ve tempoyla üretilir
  (`wavAs`). Yalnız pes bölgede 80 Hz altına inecek aralıkta ikinci nota
  sabit kalır.
- Dinleme sayısına, puana, hakka ve kayda girmez. Süre dolduysa seçim
  olmadığı için düğme çıkmaz. Sonraki soru ve arka plan sesi keser.
- Doğrulama: biçim ve statik analiz temiz; dinleme, dikte, paket ve ekran
  düzeni testleri geçti (320 px ve 2× yazı dahil). Disk azlığı nedeniyle
  ilgisiz test dosyaları bu değişiklikten sonra yeniden koşulmadı.
- Gerçek cihazda dinlenmedi.

## 2026-12-22 — KORO-YIL-01 adım 1: 22 rehberli metin

- `lib/choir/domain/guided_practice_blocks.dart`: 22 `GuidedBlock`, TR ve EN.
  `BlockArea` hem sekmedeki grubu hem sayfa başlığını belirler.
- Bloklar ses çalmadığı için aksak adımlama "dinle" yerine sayarak yapılır;
  "Hangi harfi kaçırdım?" telefonun kendi ses kaydedicisini kullandırır.
- Aksakta yalnız ölçü ve gruplama var; 10/8 ve usul adı yok (test denetler).
- Geçiş bölgesi ve adımlama "ağrın varsa atla" notunu gösterir.
- Öğretmen panosu 30 rehberli bloğu listeler; hariç tutulanlar notu düzeltildi.
- Doğrulama: koro, öğretmen panosu ve `single_tone_session` testleri 276
  geçti, 5 atlandı; analiz ve biçim temiz. Kalan bütün test
  klasörleri küçük parçalarla çalıştırıldı: 2951 geçti, 5 atlandı, hata yok.
  Yoğun yükte `single_tone_session_test` içinde bir zamanlama testi bir kez
  düştü, tek başına geçti. Cihaz denemesi yok.

## 2026-12-22 — KORO-YIL-01: koro için 52 haftalık program (yalnız belge)

- `docs/product/KORO_YILLIK_PROGRAM_2026-12-22.md` ve kaynağı
  `design-exports/koro-yillik-program-2026-12-22/` (`build_program.py`,
  `program.template.md`, `program.json`) eklendi. Üretici 52 haftanın ve
  28 haftalık S/A/T/B tablosunun tam olduğunu, her egzersizin katalogda
  bulunduğunu, konser ve festival haftalarında yeni egzersiz açılmadığını
  ve ses dinlenmesi haftalarında şarkı olmadığını denetler.
- 70 egzersiz: 26'sının koro modunda ekranı var, 3'ü bağlanacak, 22'sinin
  metni yazılacak, 10'u kodlanacak, 2'si kilitli, 7'si yalnız provada.
- Kodla karşılaştırmada bulunan sınır: Alkışla ritim, ritim diktesi ve
  ezgi tekrarı kendi seviye sırasıyla ilerliyor; haftanın kalıbı doğrudan
  seçilemiyor. Alkış ekranında `lessonRhythmId` bunun için kullanılabilir.
- Karar 5'e uymayan bir ad bulundu, değiştirilmedi: `clap_rhythm.dart`
  içindeki 4/4 kalıbın başlığı "Sofyan".
- `lib/` ve `test/` değişmedi; format, analiz ve test çalıştırılmadı.
  Program eğitimci, şef ve korist denemesinden geçmedi; geçme sınırı
  yazılmadı.

## 2026-12-22 — OYUN-HATA-01, SERBEST-01 ve derin inceleme

- Oyun: tanıdık ezgide tek nota değişir, öğrenci kaçıncı ses olduğunu bulur;
  sonra hatalı ve doğru hâli dinler. Kaynak sayfa ve sürümü her ezginin
  yanında. Yalnız zorluk (`wrongNoteLevel`) ve çalışma günü saklanır.
- Serbest çalışma: oyun, dört iş kartı, son açılanlar, en altta tam liste ve
  arama. Koro ödevi doğrudan serbest tarafı açar.
- Piyano kayıtlarında şiddet dengeleme (`evenLevels`) yalnız oyunda açık;
  öteki çalışmaların sesi değişmedi.
- Düzeltmeler: seviye 15 kontrol metni (on iki vuruş), "Ritim tekrarı" koyu
  temada, dar ekran ve 2× yazıda seviye kartı taşması.
- Doğrulama: biçim ve statik analiz temiz. Testler gruplar hâlinde koşuldu; bir
  tanesi dışında hepsi geçti. `range_result_share_test.dart` içindeki
  "unverified link…" toplu koşuda iki kez zaman aşımına uğradı, tek başına
  geçti: resim çizimi için sabit 150 ms bekliyor, yük altında yetmiyor.
- Simülatörde (iPhone 17) yeni sekme, oyunun ilk sorusu ve koyu tema denendi.
- Yapılmadı: gerçek cihazda ses, eğitimci dinlemesi. `integration_test/app_journeys_test.dart` güncellendi, koşulmadı.
  `feat/astra-yenileme` ile birleştirmede `wrongNoteLevel` o daldaki kayıt
  belgesi testine eklenmeli.

## 2026-12-21 — SESSION-01 temizlik güvenliği

- İptal, kesinti ve kayıt hatasında medya temizliği başarısızsa
  oturum kalıcı olarak yeniden başlatmaya kapanır; kalibrasyon ve
  tanı kanıtı bırakılmaz. Ezgi sarmalayıcısı tekrar iptalde
  hata durumunu silmez. Ders/deneme ekranları kapatıp açmayı söyler.
- 123 hedefli test (5 yeni regresyon dahil), 801 dosyalık biçim
  kontrolü (0 değişiklik) ve statik analiz geçti. Kaynaklar sahte ve
  sentetik; cihazda kapanış ve yeniden açılış henüz doğrulanmadı.
- İlk tam koşu ara sürümde bir ezgi regresyonunda başarısız oldu.
  Yeni testlerde süre beklemek yerine faz bildirimi kullanıldı;
  son sabit sürümde tam Flutter paketi 3142 başarılı, 10 atlanan,
  0 başarısız (3 dk 16 sn).

## 2026-12-21 — MIC-01 arka plan kesintisi

- Mikrofon testi ekranı arka plan/odak kaybında aktif kontrolü
  iptal eder ve dönüşte otomatik kayıt açmaz. İzin diyaloğu
  sırasında geçici inactive geçişi korunur; gerçek paused iptal eder.
- 23 hedefli test, Dart biçimi ve statik analiz geçti. Sahte geç
  mikrofon açılışı ve izin diyaloğu senaryosu sınandı; fiziksel
  iOS/Android doğrulaması açık.

## 2026-12-21 — MIC-01 kayıt ve ses yolu güvenliği

- Mikrofon kontrolünde native komutlar sıralandı; bekleyen açılış
  iptalden sonra temizlenmeden yeni test başlayamaz. Sessizlik ve
  cevap kaydı sonunda ses yolu kontrol edilir; adımlar arası değişimde
  cevap mikrofonu açılmaz. Temizlik hatası yeni denemeyi engeller.
- 21 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel
  mikrofon/izin/route doğrulaması açık.

## 2026-12-21 — Canlı PCM akış bütünlüğü

- PCM16 biriktirici bölünmüş örnekleri birleştirir; akış hatası,
  bayt bütçesi aşımı, boş veya yarım örnekli veri WAV'a çevrilmez.
  Beklenmeyen akış kapanışı veya hata aktif oturuma kesinti bildirir.
  Başarılı stop olmadan eski kayıt okunamaz/çalınamaz.
- 109 hedefli test, Dart biçimi ve statik analiz geçti. Bayt dizileri
  sentetik, kesinti olayları sahte; fiziksel record akışı doğrulanmadı.

## 2026-12-21 — Aralık kayıt biçimi ve kanıt kaynağı

- Örnekleme hızı ve PCM kaynağı ilk kabul edilen kayda bağlanır.
  Hız değişimi, örnek sayısı yetersizliği, desteklenmeyen hız ve
  geçersiz PCM değerleri teknik hata olarak reddedilir. Dokunma kanıtı
  ses kaydı olarak kabul edilmez. Yeni oturum bağı sıfırlar.
- 51 hedefli test, Dart biçimi ve statik analiz geçti. Ses örnekleri
  sentetik/sahte; fiziksel kayıt ve eğitimci kabulü açık.

## 2026-12-20 — Aralıkta teknik kayıt hatası

- Kayıt/okuma/analiz istisnası, normal ölçülemeyen perde sonucundan
  ayrılır; merdiven nötr olarak iptal edilir. İki geçerli hedef
  notadan sonra sahte PCM hatasında aralık, skor ve geçmiş yazılmadı.
  Mevcut perde eşikleri ve puan formülü değiştirilmedi.
- 44 hedefli test, Dart biçimi ve statik analiz geçti.
  Fiziksel mikrofon ve insan sesi doğrulaması açık.

## 2026-12-20 — Ses aralığında kayıtlar arası ses yolu

- Tek aralık merdiveninin kayıtları ilk kabul edilen ses yolu imzasına
  bağlıdır. Sonraki kayıt başlamadan farklı imza görülürse tur iptal
  edilir. Yeni açık izin/başlatma veya iptal bağı sıfırlar.
- Sentetik sessizlik ile değişim ve yeni tur testi çalıştırıldı.
  28 hedefli test, Dart biçimi ve statik analiz geçti. Aynı imza
  veya sentetik kayıt gerçek mikrofon doğrulaması değildir.

## 2026-12-20 — Ses aralığında kapanış ses yolu

- Her rahat nota veya hedef kayıt öncesi ve sonu ses yolu probu okunur.
  Bildirimsiz imza değişimi veya bilinen yol bilgisinin kaybolması
  PCM okumasından önce kaydı reddeder; merdiven ve geçmiş sonuçsuz kalır.
  Aynı imza kesintisiz fiziksel kayıt kanıtı değildir.
- 27 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel
  ses yolu, mikrofon ve insan sesi kabulü açık.

## 2026-12-20 — Ses aralığında kesinti

- Aktif aralık turu arka plana geçildiğinde veya ses yolu/odak
  bildirildiğinde iptal edilir. Kayıt ve referans durdurma, izin/açılış
  ve temizlik tamamlanana kadar yeni turu engeller. Geç sonuç ve
  referans bitişi ölçüm/geçmiş üretmez.
- 24 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel
  yol/odak bildirimi, izin diyaloğu ve mikrofon kabulü açık.

## 2026-12-20 — Ses aralığı kayıt temizliği

- Kayıt ve kapanış sıralandı; iptal kayıt zamanlayıcısını uyandırır,
  geç açılışın ardından yerel kayıt temizlenir. Stop/read hataları ve
  PCM boyut uyuşmazlığında da temizleme denenir. PCM dosyası DSP'den
  önce silinir. Geç analiz sonucu iptal edilen turdan dönmez.
- Temizleme hatasında yeni mikrofon ve aralık sonucu engellenir.
  Ekrandan çıkışta kaynak kapatma denenir.
- 21 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel
  mikrofon/yerel dosya doğrulaması açık.

## 2026-12-19 — Ses aralığı referans bitişi

- Aralık merdiveni mevcut ses üretimini kullanır, ancak kendi
  oynatıcısında doğal bitiş ister. Yarım referans cevap mikrofonunu
  açmaz; önceki adımlardan aralık sonucu yazılmaz. Oynatıcı kapatma
  hatasında tekrar yerine ekranı kapatma sunulur.
- 18 hedefli test, Dart biçimi ve statik analiz geçti. Sahte oynatıcı
  kesintisi ve önceki aralık regresyonları doğrulandı; cihaz ve insan
  sesi doğrulaması açık.

## 2026-12-19 — Koro iç tempoda kesinti temizliği

- Mikrofon izin/açılış/durdurma/kapama komutları sıralanır.
  Arka plan ile bildirilen yol/odak değişimi yarım turu iptal eder.
  Mikrofon açılışı bitene ve temizlik tamamlanana kadar yeni tur yoktur;
  geç callback'ler tempo sonucu üretemez.
- 43 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel
  cihazda bildirim teslimi, mikrofon ve gerçek ses zamanlaması açık.

## 2026-12-19 — Koro iç tempoda oynatma ve kayıt kapısı

- Tık animasyonu kendi zamanında ilerler ancak mikrofon için doğal
  oynatma bitişi de gerekir. Yarım referans tekrar denemeye döner.
  Ölçüm sonucu yalnız mikrofon durdurma başarılıysa gösterilir.
  Bluetooth notu doğrulanmamış fiziksel gecikmeyi garanti etmez.
- 17 hedefli test, Dart biçimi ve statik analiz geçti. Sahte geç
  bitiş, oynatma hatası ve durdurma hatası sınandı; gerçek ses,
  gecikme ve fiziksel mikrofon kabulü açık.

## 2026-12-19 — Mikrofonlu alkışta ses yolu ve odak bildirimi

- Mobil alkış dinleyicisi ses bağdaştırıcısının kesinti bildirimlerini
  ekrana iletir. Yol/odak değişimi veya bildirim hatası aktif turu
  iptal eder; eski alkış ve oynatma callback'leri sonuç üretemez.
- Sahte yol/odak değişimi cevap sırasında, yol değişimi referans
  sırasında sınandı. 52 hedefli test, Dart biçimi ve statik analiz geçti.
  Fiziksel bildirim teslimi ve mikrofon zamanlaması açık.

## 2026-12-18 — Mikrofonlu alkışta kapatma hatası

- Durdurma çağrıları tek bekleyen işlemde birleşir; izin/açılış
  tamamlanmadan kapatma denenmez. Cevap değerlendirmesinde veya arka
  plan temizliğinde durdurma hatası oluşursa yeni tur ve sonuç engellenir.
  Ekrandan çıkış yine kaynakları kapatmayı dener.
- Sahte mikrofon durdurma hatası iki ayrı senaryoda sınandı.
  38 hedefli test, Dart biçimi ve statik analiz geçti.
  Fiziksel cihazda kapatma ve kurtarma doğrulaması bekliyor.

## 2026-12-18 — Mikrofonlu alkışta arka plan temizliği

- Arka plan kesintisi referans animasyonunu ve cevap süresini keser,
  eski callback'leri geçersiz kılar. Mikrofonun geç açılması halinde
  durdurma açılışın arkasından yapılır; temizlik bitene kadar yeni tur
  başlatılmaz. Aynı cevap için ikinci değerlendirme engellendi.
- Aktif kayıt ve bekleyen mikrofon açılışı sahte kaynaklarla sınandı.
  36 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel
  iOS/Android kaynak temizliği ve izin diyaloğu kabulü açık.

## 2026-12-18 · 1.0.59 (59) TestFlight'a yüklendi

- Kaynak: `feat/astra-yenileme` dalı (`618fda7` + sürüm artışı). İçerik:
  ana klasördeki çalışma (baseline ve alkış düzeltmesi) ile R11, R1, R12.
  Görünüm değişmedi. Kalite kapısı aynı kod üzerinde geçti (3107 test).
- `pubspec.yaml` 1.0.58+58 → 1.0.59+59. `flutter build ipa --release`;
  define'lar (RESONIA_CHANNEL=beta, Supabase URL ve publishable key)
  1.0.58'in derleme ayarından geçici JSON'a alındı, sonra silindi.
  ExportOptions 1.0.58'inki. `SENTRY_DSN` önceki derlemelerde olduğu gibi
  yok; R1'in yazma hatası raporu bu derlemede bir şey göndermez.
- `verify_ios_ipa.py` geçti: Apple Distribution L3Z9U2B39K, yetkiler, 25
  gizlilik manifesti, 1.0.59 / 59. `Vocalart.ipa` 51560875 bayt, SHA-256
  `f17c80702035509222f6e51be982707917e24a1340fd18e6e2d97d24e440dbdd`;
  kopyası `../vocalart-astra/build/ios/ipa-1.0.59+59/`.
- Kullanıcı "Evet, yükle" dedi: `xcodebuild -exportArchive
  -allowProvisioningUpdates` (`destination=upload`, 1.0.58'in ExportOptions'ı)
  19:42'de "Upload succeeded". App Store Connect'te işleniyor.
- Fiziksel cihaz denemesi yapılmadı.

## 2026-12-18 — Ana klasördeki alkış değişikliği dala alındı

- `3fb8dcd baseline`'dan sonra ana klasörde yalnız `lib/trainer/koro/clap_rhythm.dart`
  ve `test/trainer/clap_and_language_test.dart` değişmişti. İkisi de olduğu
  gibi kopyalandı; worktree bu iki dosyaya dokunmamıştı, çakışma yok.
  Değişiklik: uygulama arka plana geçince alkış turu durur ve izin istemi
  sırasındaki kısa "inactive" geçişi turu kesmez. Ana klasöre dokunulmadı.
- Kalite kapısı yeşil: 3107 test geçti, 14 atlandı. Gerçek cihazda denenmedi.

## 2026-12-18 — R12: tek ses oturumu sahibi (davranış ve görünüm değişmedi)

- `AudioSessionPort` (`lib/domain/audio/audio_session_port.dart`) ve tek
  uyarlayıcı `PlatformAudioSession` (`lib/infrastructure/audio/`) eklendi.
  Port kesinti başlangıcını, kulaklık çıkarılmasını ve cihaz değişikliğini
  bildiriyor; rotayı ve alıştırma ön ayarını da veriyor.
- Porta taşınanlar: `PluginAudioLabBackend`, `PluginTakeCapture`, nabız
  ekranının rota sorgusu ve ısınma ekranı. Isınma portu
  `TrainerScope.audioSession` üzerinden alıyor, artık eklentiyi doğrudan
  içe aktarmıyor.
- Olayların her motordaki anlamı korundu. Alıştırma motoru cihaz
  değişikliğine yalnız cihaz eklenip çıkınca tepki veriyor; diğerleri her
  bildirime. iOS kategori ve Bluetooth/HFP farkı bilerek bırakıldı;
  tekleştirme cihaz ölçümünü bekliyor (`AUDIO_TESTING.md`).
- Testler: ısınmada üç olay türü rehberi durduruyor; port yokken ya da
  açılamazken rehber başlamıyor. Eklentiyi yalnız izinli dosyaların içe
  aktarmasını sınayan koruma testi eklendi. Ulaşılmayan
  `melody_practice_screen` ve QA girişi dokunulmadan izinli listede.
- Kalite kapısı yeşil: biçim ve analiz temiz, 3105 test geçti, 14 atlandı.
  Gerçek cihazda denenmedi.

## 2026-12-18 — R1: kayıt güvencesi (görünüm değişmedi)

- Altın belge: `test/trainer/fixtures/trainer_store_v1.json`, `TrainerStore`'un
  yazdığı bütün anahtarları gerçekçi ve varsayılandan farklı değerlerle
  taşıyor (paket defteri, adım tekrarları, gün kayıtları, hafıza, aralık
  testleri, hatırlatma planı...). `store_golden_document_test.dart` belgeyi
  okuyup aynen geri yazdığını, yeni ya da adı değişen anahtarın belgeye
  eklenmesi gerektiğini ve öğrencinin gördüğü değerleri sınıyor. Okumada iki
  anahtar adı geçici olarak bozulunca test kırıldı.
- `version` okunuyor. Daha yeni bir sürümün belgesi okunmuyor ve üzerine
  yazılmıyor (`loadFailed`, mevcut kurtarma ekranı). Sürümsüz belge 1 sayılıyor.
- Yazma hatası artık sessiz değil. Hata zinciri boyunca bir kez
  `CrashReporting.capture`'a gidiyor; rapor yalnız hatanın türünü taşıyor
  (`TrainerSaveFailure`), belge içeriği ya da dosya yolu yok. `saveFailed`
  tutuluyor ve sonraki başarılı yazmada temizleniyor. Arayüz eklenmedi.
- `delete_data_coverage_test.dart`: lib'deki 9 `JsonFileStore` belgesinin
  her birinin "Verilerimi sil" içinde bir silme adımı var. Yeni belge
  eklenirse silme kararı verilene kadar test kırılıyor.
- Sınırlar: gerçek `ear_trainer.json` boyutu ölçülmedi. Mağaza
  güncellemesiyle gerçek cihazda denenmedi.
- Kalite kapısı yeşil: biçim ve analiz temiz, 3099 test geçti, 14 atlandı.

## 2026-12-18 — R11: "Verilerimi sil" sıralama kaydını da siliyor

- Kullanıcı kararı: tasarım aynı kalıyor (ASTRA A/B/C uygulanmayacak).
- `RankingController.forget()` yerel `ranking.json`'u siler ve bellekteki takma
  adı, arkadaş kodunu, en iyi skorları ve günün denemelerini temizler. Sunucuya
  istek göndermez. Ayarlar'daki silme akışı bu metodu çağırıyor.
- Sıralama kayıtları artık sırayla yazılıyor. Önceden eşzamanlı yazmalar aynı
  geçici dosyayı paylaşıyordu; ayrıca yazılmakta olan bir kayıt silmeden sonra
  dosyayı geri getirebiliyordu.
- Testler: `ranking_controller_test` 2 yeni, `trainer_app_test` 1 yeni.
  Uygulama düzeyindeki test düzeltme çıkarılınca kırılıyor.
  Kalite kapısı yeşil: biçim ve analiz temiz, 3091 test geçti, 14 atlandı.
- Görünüm değişmedi. Sunucudaki sıralama ve düello verilerinin hesap
  silmeyle temizlenmesi incelenmedi. Gerçek cihazda denenmedi.
- Arşivlenen iki kanıt betiğine `avoid_print` susturması eklendi; önceki
  commit analiz kapısını bozmuştu.

## 2026-12-18 — ASTRA-01 mimari ikinci geçiş (belge, kod değişmedi)

- `/tmp` altındaki ölçüm raporları ve betikler `docs/product/astra-kanit/`
  altına taşındı; analizdeki atıflar düzeltildi.
- R1/R2/R8 iddiaları kaynaktan okundu. R1 düzeltmesi: yazma atomik, asıl
  risk 1 MB aşımında sessiz kalıcı yazma hatası ve göç noktasının yokluğu.
- Yeni: "Verilerimi sil" `ranking.json`'u (takma ad, arkadaş kodu, skorlar)
  silmiyor; `RankingPersistence.delete()` çağrılmıyor (R11). Ses oturumunun
  tek sahibi yok: iki kayıt motoru farklı iOS/Bluetooth ayarıyla, kesinti
  kodu en az dört yerde (R12, cihaz testi gerekir).
- Ana klasörde baseline'dan sonra `clap_rhythm.dart` + testi değişti; Bölüm 2
  öncesi worktree'ye alınmalı. Test çalıştırılmadı (yalnız belge).

## 2026-12-18 — ASTRA-01 Bölüm 1: analiz, ekran turu, tasarım yönleri

- Ana klasördeki 13 kirli izlenen dosya `../vocalart-astra` worktree'sine
  taşındı (`3fb8dcd baseline`); ana klasöre dokunulmadı. Başlangıç kalite
  kapısı: biçim ve analiz temiz, 3088 test geçti, 10 atlandı.
- `test/trainer/screenshot_tour_test.dart` yeniden yazıldı: ilk açılıştan
  ilk derse, Bugün, program, her alıştırma türü, alkış, Gelişim, Profil,
  üyelik ve kataloğa ulaşıyor; eksik hedef ya da aynı kare turu düşürüyor.
  Matris: 390/320 × 1/2 yazı × açık/koyu × TR/EN; 320 px + 2× yazıda 5
  üretim taşması bulundu (raporda dosya:satır). Taban görüntüler
  `design-exports/astra-yonler/once/`.
- Üç tasarım yönü `test/astra/` altında prototip (lib'e bağlı değil), aynı
  program verisi ve örnek senaryoyla, açık ve koyu; 320 px + 2× yazıda 0
  taşma. Görüntüler `design-exports/astra-yonler/{A,B,C}`.
- `COMPETITOR_RESEARCH.md` başına 2026-12-18 mağaza güncellemesi eklendi.
- Üretim kodu, puan, ölçüt, tolerans, fiyat ve satış değişmedi. Görüntüler
  test ortamında; cihaz, mikrofon, eğitimci ve kullanıcı kapıları açık.


## 2026-12-18 — Mikrofonlu alkışta ses bitiş kapısı

- Referans ve sayma animasyonu tek başına cevap kaydını açmaz;
  oynatıcı doğal bitişi bildirmeli. Başlangıç işareti de bitmeli.
  Üç sesin her birinin kesilmesi sahte oynatıcıyla ayrı ayrı sınandı;
  tamamlanmayan aşamada mikrofon açılmaz ve yeniden deneme sunulur.
- 37 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel
  zamanlama, mikrofon ve ses sızıntısı kabulü açık.

## 2026-12-17 — Koro ezgi diktesinde dinleme kapısı

- Sesli modda ilk referans doğal bitişe ulaşmadan klavye ve kontrol
  açılmaz. Ekran kendi referans oynatıcısını kapatır; arka plan
  kesintisinden gelen geç bitişi yok sayar. Sessiz önizleme değişmedi.
- 23 hedefli test, Dart biçim kontrolü ve statik analiz geçti.
  Fiziksel iOS ve Android doğrulaması bekliyor.

## 2026-12-17 — Koro ritim diktesinde dinleme kapısı

- Sesli modda ilk doğal bitiş gelene kadar seçenekler kapalı kalır.
  Hata veya arka plan geçişi yarım dinlemeyi geçersiz kılar; yeni soru
  önceki dinlemeyi devralmaz. Sessiz önizleme davranışı değişmedi.
- 22 hedefli test, Dart biçim kontrolü ve statik analiz geçti.
  Fiziksel iOS ve Android'de kesinti ve yeniden deneme doğrulanmadı.

## 2026-12-17 — Ritim taklidinde doğal oynatma bitişi

- Doğal bitiş koşulu tüm ritim taklidi desenlerine uygulandı. Uzun
  referanslar için ritim oynatıcısına ayrı üst süre verildi. Başarısız
  oynatma durdurulur; ilk dinlemede vuruşlar kilitli kalır, başarısız
  tekrarda önceki geçerli dinleme korunur.
- 26 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel iOS ve
  Android'de referans bitişi ve kesinti doğrulanmadı.

## 2026-12-17 — Eğitim rotasında nota söyleme referansının bitişi

- Mobil oynatıcı tamamlanma sinyali ister. Yarıda kalan referans nötr
  yeniden deneme verir; cevap kaydı, analiz ve tekrar dinleme açılmaz.
- 30 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel iOS ve
  Android'de normal bitiş ve kesinti denemesi yapılmadı.

## 2026-12-15 — REVIEW-01 öğretmen inceleme panosu (Flutter web)

- `web/` platformu eklendi (yalnız `web/`; `flutter create` kilit dosyasını
  yükseltmişti, geri alındı). Yeni doğrudan bağımlılıklar kilitteki sürümle:
  `shared_preferences` 2.5.6, `web` 1.1.1 (geçişliydi).
- `lib/teacher_review/`: katalog uygulamanın kendi verisinden türetilir
  (`learningPackages`, `consolidationOf`, `trainerPaths`, `echoLevels`,
  `rhythmLadderPatterns`, `clapLadder`, `phraseLessons`); 355 satır, her
  kontrolün bölümleri ayrı açılır. Kayıtlı akor, koro modu, düello/günlük
  meydan okuma, tekrar kartları ve tanıtım akışı gerekçesiyle listelenip
  dışarıda bırakıldı. Ekranlar sağdaki 390×844 çerçevede, uygulamanın tek
  `Navigator`'ında açılır; seviye kilidi uygulanmaz. İlerleme ve sonuçlar
  bellekte (yenileyince sıfır); kayıt/yükleme yok.
- Öğretmen önerisi (`ReviewNotes`): adım kimliğine bağlı durum (Bakılmadı/
  Uygun/Değişmeli/Çıkarılmalı) + not + sıra; müfredatı değiştirmez. Taşınan
  adım en uzun sıralı alt dizi dışı olarak işaretlenir. localStorage'da
  saklanır; Markdown rapor ve JSON yedek indirilir, yedek içe alınır.
- Web ses yolu (mobil yollar aynı): `JustAudioClipPlayer`, `UiSounds`,
  `JustAudioTapSound`, `PluginAudioLabBackend` web'de dosya yerine `data:`
  URI çalar; arka uç web'de her zaman PCM akışıyla kaydeder, WAV'ı bellekte
  tutar, `AudioSession` atlanır (record_web PCM'i 48 kHz'e dönüştürür).
  `platformRecordingPitchWorker()` web'de aynı `RecordingPitchAnalyzer`'ı
  ana iş parçacığında açıkça çalıştırır (isolate yok); sessiz geri düşüş değil.
- Doğrulama: tarayıcıda oynatma (`data:audio/wav`, 1,7 sn, hatasız);
  panel mikrofonu engellediği için `getUserMedia` sentetik tonla değiştirildi:
  mikrofon kontrolü uçtan uca, "Söyle: tek sesi tut" Do4 için "0 sent".
  Not/durum/sıra yenilemede korundu, rapor indirildi. 19 hedefli test (her
  satır ve kontrol bölümü ekranı hatasız kurulur, kimlik tekliği, sıra/not
  gidiş-dönüş). Gerçek insan sesi, tarayıcı gecikmesinin ritim ölçümüne
  etkisi, Safari/Firefox ve öğretmen kullanımı doğrulanmadı; tolerans
  değiştirilmedi. Mikrofon için localhost ya da HTTPS gerekir; barındırma yok.

## 2026-12-15 — Yerel C4 referansında doğal oynatma bitişi

- Laboratuvar bağdaştırıcısı C4 referansını, oynatıcının doğal bitiş
  durumuyla tamamlar. Durma veya duraklama normal tamamlanma yerine
  geçmez; tek ses oturumunda mikrofon ve analiz açılmaz. Tamamlanmış
  kaydın tekrar dinleme davranışı değiştirilmedi.
- 57 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel
  iOS ve Android cihazlarda ses ve kesinti doğrulaması açık.

## 2026-12-15 — Kısa ezgi referansında doğal oynatma bitişi

- Mobil ezgi oynatıcısı, durma veya duraklamayı referansın sonu
  saymayan bitiş kontrolünü kullanır. Tamamlanmayan referans dinleme
  sayısını artırmaz; cevap kaydı ve analiz başlamaz.
- 39 hedefli test, Dart biçimi ve statik analiz geçti. Fiziksel cihazda
  duyulabilirlik ve kesintiden sonra yeniden deneme doğrulanmadı.

## 2026-12-15 — Tek ses referansında zaman aşımı

- Oynatma tutamacı döndükten sonra 15 sn içinde bitiş bildirilmezse
  oynatma durdurulur ve puansız yeniden deneme sunulur. Mikrofon ve
  analiz açılmaz. Eski bitiş yeni denemeyi ilerletmez.
- 53 hedefli test, Dart biçim kontrolü ve statik analiz geçti.
  Fiziksel bitiş ve kesinti doğrulaması açık.

## 2026-12-15 — Tek ses kalibrasyonunda ses yolu bildirimi

- Yol değişikliği bildirimi boşta da eski kalibrasyonu temizler.
  Sonraki denemede eski imza geri gelse bile referans ve cevap kaydı
  açılmaz. Aktif cevap kesilirse kalibrasyon da geçersiz olur.
- Sahte cihazla bu iki durum doğrulandı; 50 hedefli test, Dart biçimi
  ve statik analiz geçti. Fiziksel bildirim teslimi açık.

## 2026-12-14 — Yerel ses laboratuvarında dinleme zaman aşımı

- Referans ve kendi kaydını dinlemede oynatma tutamacı döndükten sonra
  15 sn içinde bitiş gelmezse oynatıcı durdurulur. Klip silinmez;
  yeniden oynatma sunulur. Zaman aşımına uğrayan denemenin geç yanıtı
  yeni denemeye yazılmaz.
- 60 hedefli test, Dart biçim kontrolü ve statik analiz geçti.
  Fiziksel cihazda duyulabilirlik ve kesinti doğrulaması açık.

## 2026-12-14 — Yerel ses laboratuvarında ses yolu bildirimi

- Yol değişikliği bildirimi, yol imzası eski değerine dönse bile ortam
  kalibrasyonunu temizler; yeni analiz eski ölçümle SNR hesaplamaz.
- Aktif işlem için mevcut iptal davranışı sürer; tamamlanmış yerel
  kayıt silinmez. Cihazın bildirimi teslim etmesi henüz doğrulanmadı.
- 58 hedefli test, Dart biçim kontrolü ve statik analiz geçti.

## 2026-12-14 — Yerel ses laboratuvarında kayıt sonu ses yolu

- Kayıt ve ortam ölçümü kapanırken ses yolu yeniden okunur.
  Başlangıçla uyuşmazsa klip saklanmaz, kalibrasyon geçersiz
  sayılır ve yeniden deneme mesajı gösterilir.
- Sahte cihazla bildirimsiz çıkış değişimi ve kapanışta yol bilgisinin
  kaybolması test edildi. Aynı imza kesintisiz kayıt veya cihaz kanıtı değildir.
- 56 hedefli test, Dart biçim kontrolü ve statik analiz geçti.

## 2026-12-14 — Tek ses oturumunda kapanış ses yolu kontrolü

- Tek ses kalibrasyonu ve cevabı kapanırken ses yolu tekrar okunur.
  Bildirimsiz uyuşmazlıkta kayıt silinir; kalibrasyon sıfırlanır ve
  puansız kesinti sonucu döner. Analiz işleyicisine örnek geçmez.
- Sahte cihazda farklı yol ve bitişte kaybolan yol bilgisi doğrulandı.
  Aynı imza kesintisiz fiziksel kayıt veya doğrulanmış ses yolu değildir.
- 52 hedefli test, Dart biçimi, statik analiz ve Git boşluk kontrolü geçti.

## 2026-12-14 — Akor kaydında kapanış ses yolu kontrolü

- Kalibrasyon ve sırayla söyleme kaydı kapanırken ses yolu imzası
  yeniden okunur. Başlangıçtan farklıysa, kesinti bildirimi gelmemiş
  olsa bile dosya silinir; analiz için PCM kopyası oluşturulmaz.
- Sahte cihazda bildirimsiz değişim, dosya silme ve önceden geçerli
  kalibrasyonun iptali doğrulandı. 49 hedefli test, biçim ve statik
  analiz geçti. Eşleşme fiziksel yol veya kesintisiz kayıt kanıtı değildir.

## 2026-12-13 — Akor referans bitişi ve yeniden dinleme

- Mobil akor tanısı oynatıcısı doğal bitiş sinyali ister. Oynatma
  tutamacından 15 saniye içinde bitiş gelmezse durdurulur; hak
  tüketilmez, yanıt açılmaz. Eski bitiş yeni denemeye aktarılamaz.
- Sentetik/sahte oynatıcıyla süre sınırı ve geç bitiş denetlendi.
  Gerçek 2/3/4 sesli kayıtlar, haklar, cihaz ve eğitimci kabulü açık.
- 50 hedefli test, Dart biçimi ve statik analiz geçti.

## 2026-12-13 — Dinle–seçte doğal oynatma bitişi

- Program ve karma dinleme turlarının yerel oynatıcısı doğal bitiş
  sinyali ister. Dinleme sayısı ancak kabul edilen bitişte artar;
  yükleme hatası, durdurma ve yarım tekrar sayılmaz.
- Sahte oynatıcıyla ilk hata, geçerli yeniden deneme ve yarım tekrar
  doğrulandı. Önceki geçerli dinleme korunur. Cihazda duyulabilirlik
  ve ses oturumu kesintileri doğrulanmadı.
- 114 hedefli test, Dart biçimi ve statik analiz geçti.

## 2026-12-13 — Dinle–seç oynatıcısının sahipliği

- Program ve karma dinle–seç turları kendileri için oluşturulan
  oynatıcıyı çıkışta kapatır. Ödünç oynatıcı ve arka plan geçişi
  kapatma yerine durdurma sözleşmesini korur.
- Ölçü tanıma sorusu oynarken çıkış, geç tamamlanma ve boş geçmiş
  sahte oynatıcı ile kontrol edildi. Cihazda geçici WAV temizliği açık.
- 106 hedefli test, Dart biçimi ve statik analiz geçti.

## 2026-12-12 — Dinle–seç turunda kesilen referans

- Programın dinle–seç ekranı, uygulama etkinliği kaybolunca referansı
  ve puansız örneği durdurur. Kesilen referans sayılmaz ve geç bitiş
  yeni soruyu ya da cevabı açmaz; dönüşte kendiliğinden çalmaz.
- Önceden bitmiş dinlemeler ve verilmiş cevaplar korunur. Sahte
  oynatıcıyla geç olay ve yeniden çalma doğrulandı; cihaz kabulü açık.
- 104 hedefli test, biçim ve statik analiz geçti.

## 2026-12-12 — Program diktesinde oynatıcı sahipliği

- Program için oluşturulan ezgi ve ritim diktesi oynatıcıları sayfa
  çıkışında kapatılır. Alttaki adaptör kendi geçici WAV ve dizinini
  siler. Arka plana geçiş ve dışarıdan ödünç alınan oynatıcı yalnız durur.
- Sahte oynatıcıyla etkin dinleme sırasında çıkış, geç tamamlanmanın
  atılması ve yarım turun geçmişe yazılmaması denetlendi.
  280 hedefli test, Dart biçimi ve statik analiz geçti.
  İşletim sistemi dosya temizliği cihazda doğrulanmadı.

## 2026-12-12 — Ezgi ve ritim diktesinde arka plan kesintisi

- İki program diktesi ortak bir oynatma yaşam döngüsü kullanır.
  Etkinlik kaybında ses durdurulur; eski tamamlanma olayı cevapları
  açmaz ve dinleme sayılmaz. Kullanıcı döndüğünde yeniden başlatabilir.
- Sahte oynatıcıyla geç tamamlanmanın yeni oynatmaya karışmadığı
  doğrulandı. 261 hedefli test, Dart biçimi ve statik analiz geçti.
  Bu testler işletim sistemi ses davranışını doğrulamaz.

## 2026-12-12 — Referans oynatma ve temizlik sırası

- Yerel oynatıcı WAV yazma ve yüklemeyi durdurma/kapanış ile aynı
  sırada işletiyor. Geçersizleşen istek her beklemeden sonra yeniden
  kontrol edilir; eski yükleme tamamlanınca ses başlamaz. Doğal bitiş
  gereken akışlarda eski isteğin sonucu da geçersizdir.
- Geciktirilmiş sahte işlemlerle durdurma, kapatma, değiştirme ve
  yeniden deneme doğrulandı. Fiziksel oynatma ve ses kesintisi kabulü açık.
- 51 hedefli test, Dart biçimi, statik analiz ve Git boşluk kontrolü geçti.

## 2026-12-11 — Karma usta ritimleri

- Seviye 15–17, mevcut adım ve kontrol kimliklerini koruyarak yeni
  12/14/16 vuruşluk taslak ritim kimliklerine bağlandı. Eski serbest
  pratik merdiveni ve puan ölçütü değişmedi.
- Yeni desenler noktasız ve tek dinlemeli. Doğal oynatma bitişi istenir;
  oynatma hatası dinleme hakkını geri verir. Eğitimci ve cihaz kabulü açık.
- 121 hedefli test, Dart biçimi ve statik analiz geçti.

## 2026-12-11 — Seviye 6 ölçü tanıma

- İsteğe bağlı 2/4–3/4 dinleme turu, eşit toplam vuruş sayısı ve
  eşleştirilmiş dört tempoda sekiz sentetik örnek kullanır. Doğru cevap
  tekrar eden tiz ölçü başından anlaşılır, uzunluktan veya tempodan değil.
- İki öğretici örnek tur dışında kalır. Alıştırma ses kaydı veya dokunuş
  gecikmesi ölçmez; taslak ölçüt 7/8. Seviye kontrolü ve gereklilikler
  değişmedi. Cihaz ve eğitimci kabulü açık.
- 100 hedefli test, Dart biçimi ve statik analiz geçti.

## 2026-12-11 — Seviye 14 değişen ölçü alıştırması

- Yeni taslak kimlikle 2/4 → 3/4 → 2/4 → 3/4, on vuruşluk
  isteğe bağlı pratik eklendi. Yerel sentetik ses yalnız ölçü başlarında
  tizleşir, referans dokunuş zamanları değişmez.
- Vurgu, ölçü tanıma veya eğitimci kabulü ölçülmez; seviye kontrolüne
  yeni gereklilik eklenmedi.
- 119 hedefli test, Dart biçimi, statik analiz ve Git boşluk kontrolü
  geçti. Fiziksel duyulabilirlik ve eğitimci incelemesi açık.

## 2026-12-11 — Program ezgi diktesinde ton çeşitliliği

- Seviye 10 Sol/Fa majör; 14 ve 17 Sol/Fa majör veya doğal La minör
  kullanır. Ton tur boyunca sabittir; tonik ilk nota olarak verilir.
  Tuş ve derece eşleşmeleri, dinleme ve geri bildirim aynı tona bağlıdır.
- Etkilenen üç egzersiz `draft-2` oldu. Sonuç hedefinde `G`, `F`
  veya `Am` saklanır; eski Do majör içerik ve geçme eşiği değişmedi.
- Fa majörde gerçek widget dokunuşu ile Si bemol ve derece cevapları,
  ton kaydı ve deterministik kapsam doğrulandı. 295 hedefli test,
  Dart biçimi ve statik analiz geçti. Eğitimci ve cihaz kabulü açık.

## 2026-12-10 — Bugün planına isteğe bağlı Söyle kartı

- Sınav ile 8 dakika veya daha uzun başlangıç/kulak günlerine, mevcut
  seviyenin puansız Söyle kartı eklendi. Canlı ses ve kayıtlı ses aralığı
  gerekir; aralık yoksa bu kart görünmez ve otomatik ölçüm başlamaz.
- Otomatik rota kartı atlar; kullanıcı kartı kendisi açabilir. Haftalık
  plan adımı koşullu gösterir. 66 hedefli test geçti; cihaz/mikrofon
  ve eğitimci kabulü açık.

## 2026-12-10 — Aksak alıştırmalarında gruplu hazırlık sayımı

- Program pratiğinde 5/8 (2+3), 7/8 (2+2+3) ve 9/8 (2+2+2+3)
  örneklerinin önüne bir ölçü sentetik grup tıkları eklendi. 7/8
  örneğinin sonraki 3+2+2 ölçüsü değişmedi.
- Seviye kontrolü, kalıcılık kontrolü ve yönlendirilmiş kısa tekrar
  önceki sesi kullanır. Hazırlık tıkları cevap veya puanlamaya girmez.
- PCM karşılaştırması ve sahte oynatıcı dahil 29 hedefli test, Dart
  biçimi ve statik analiz geçti. Cihaz ve eğitimci doğrulaması yapılmadı.

## 2026-12-10 — Program ritim diktesinde oynatma tamamlanması

- Çizim seçme ve ölçü kurma modları, cevapları açmadan önce sayım
  ve ölçünün tamamını çalan oynatıcıdan doğal bitiş sinyali ister.
- Başarısız oynatma sayılmaz ve yeniden denenebilir. Çalma sürerken
  ikinci dinleme, cevap girişi ve sonraki soruya geçiş kapalıdır.
- Sahte oynatıcıyla iki cevap modu doğrulandı. 259 hedefli test, Dart
  biçimi ve statik analiz geçti. Ritim içeriği, puanlama
  ve eğitimci onayı değişmedi; cihazda duyulabilirlik doğrulanmadı.

## 2026-12-09 — Program ezgi diktesinde oynatma tamamlanması

- Nota ve derece cevapları ilk tamamlanan çalmaya kadar kapalıdır.
  Çalma sürerken ikinci dinleme ve cevap girişi engellenir; oynatıcı
  hata verirse dinleme hakkı düşmez ve yeniden denenebilir.
- Sahte oynatıcıda bekleme, hata ve başarılı yeniden deneme doğrulandı.
  257 hedefli test, Dart biçimi ve statik analiz geçti. Ölçüt, puan,
  ezgiler ve kayıt sözleşmesi değişmedi. Bu test fiziksel
  cihazda duyulabilirliği veya eğitimci kabulünü doğrulamaz.

## 2026-12-09 · 1.0.58 (58) TestFlight'a yüklendi

- Kullanıcı "mevcut için ipa oluştur" dedi. `pubspec.yaml` 1.0.57+57 →
  1.0.58+58 (commit'siz; 1.0.57 IPA'sı yüklenmemişti, numara yine de
  atlandı). İçerik: commit'lenmemiş çalışma ağacının tamamı (HOME-DECK-01
  Bugün destesi ve XP merdiveni, Codex'in eklediği `assets/today/` kart
  görselleri, koro ve ses eğitimi değişiklikleri). Tam kapı aynı gün,
  görseller gelmeden önce geçti (3020); görsellerden sonra Bugün testleri
  (168) geçti.
- `flutter build ipa --release`; dart define'lar (RESONIA_CHANNEL=beta,
  Supabase URL ve publishable key) 1.0.57 arşivinden geçici JSON'a alındı,
  sonra silindi. ExportOptions 1.0.57'ninki. `verify_ios_ipa.py` geçti
  (Apple Distribution L3Z9U2B39K, yetkiler, 25 gizlilik manifesti), sürüm
  1.0.58 / 58. `Vocalart.ipa` 51530005 bayt, SHA-256
  `bab754b4bba9fa2984b27b76938cbb51186381ac5e01de5d58be1acd627dfd14`;
  kopyası `build/ios/ipa-1.0.58+58/`.
- Kullanıcı "Evet, yükle" dedi: `xcodebuild -exportArchive
  -allowProvisioningUpdates` (`destination=upload`) 21:42'de "Upload
  succeeded"; App Store Connect'te işleniyor.
- Açık: `assets/today/` görsellerinin kaynağı/lisansı doğrulanmadı;
  cihaz denemesi yapılmadı.

## 2026-12-09 — Bugün kartlarının görselleri

- `assets/today/` altında dört şeffaf WebP var (toplam 252 KiB). ImageGen
  için ortak brief, mobil kartta yumuşak ışıklı 3B obje ve şeffaf zemindi.
  Ders için piyano ve nota, Nefes için turkuaz hava şeridi, Isınma için
  sıcak tonlu ses çubukları, Ses aralığı testi için mavi mikrofon üretildi.
- Çizimler kartın etiket ve başlık arasındaki boşluğunu kullanıyor. Açık
  kartın maskotu ayara bağlı. Büyük yazıda dekoratif görseller gizleniyor.
  Mikrofon görseli aralık ve söyleme adımlarında gösteriliyor.
- Görsel kontrol, açık ve koyu 390 dp ile dar 320 dp Flutter önizlemelerinde
  yapıldı. 320 dp'de 2× yazı ve maskotu kapalı görünüm de kontrol edildi.
  Fiziksel cihaz kontrolü yapılmadı.
- `dart tool/quality_check.dart` geçti (784 dosya formatı, temiz analiz,
  3020 başarılı test, 10 atlanan test).

## 2026-12-09 — HOME-DECK-01 Bugün ekranı: yatay deste ve XP merdiveni

- Kaynak: kullanıcı Bugün ekranını kalabalık buldu; tasarım tuvalinde
  (claude.ai artifact, 5 yön → C kart destesi → C1 yatay deste → 6 XP
  seçeneği) "C1 · Son hali"ni seçti: üstte halkalı profil, altta merdiven.
- `home_shell.dart`: `_TodayGreeting`, `_TodayHeadline`, `_TodayHero`,
  `_LevelStrip`, `_StepTiles`/`_StepTile`, `_SmallTile` yerine
  `_TodayHeader` (plan, `_StreakPill`, `_GoalRingProfile`), `_TodayDeck`
  (tüm kartlar kurulur, `_DeckPhysics` kart kart oturtur, `route_<id>`
  anahtarları korunur), `_StepCard`/`_DoneCard`/`_DeckStart` ve
  `_XpLadder`/`_LadderTrack` geldi. `todayPlanLabel` yerine
  `todaySummaryLine` ("3 adım, yaklaşık 10 dk"). Kartlar adımın açıklamasını
  (taslak/puansız/isteğe bağlı) her zaman gösterir. Büyük yazıda kartlar
  sabit yükseklik yerine içerikle büyür.
- XP merdiveni `store.xp` ve `practiceLevels` eşiklerini okur; ses
  ölçümü değildir, tıklayınca Gelişim sekmesi. Halka `todayXp/dailyXpGoal`.
- Testler yeni yapıya göre güncellendi (özet metni, seviye şeridi yerine
  merdiven, görünüm düğmesi Ayarlar'dan, adım sayacı nokta anlamı).
- Görsel kontrol: `mobile_hierarchy_test` çekim modunda 390×844 ve
  320×640, yazı 1.0/2.0; taşma yok. Gerçek cihaz kontrolü yapılmadı.
- `dart tool/quality_check.dart`: format, analyze ve 3020 test geçti
  (10 atlanan). Cihaz, ses, eğitimci ve yayın kapıları ayrı ve açık.

## 2026-12-09 — SESSION-01 işleyici sonucu doğrulaması

- Tek ses oturumu, PCM ile kaynak, örnekleme hızı veya örnek sayısı
  uyuşmayan işleyici sonucunu reddeder. Kalite raporu korunur; tanı ve
  sapma gösterilmez, yeniden deneme mümkündür.
- Üç uyuşmazlık ve her birinden sonra başarılı yeniden deneme, sahte
  kayıt ve sentetik örneklerle doğrulandı. 58 hedefli test, Dart biçimi
  ve statik analiz geçti. Puanlama, cihaz ve benchmark kapıları değişmedi.

## 2026-12-09 — Ses eğitimi revizyonu Faz 1–2

- **Söyle hattı:**
  - `PackageTaskKind.sing` eklendi. Her seviyede `<seviye>.sing` adımı var; isteğe bağlı ve puansız.
  - `practice` ve `required` listelerine girmez, kontrole girmez, paket defterine yazmaz.
  - Ezgi yankısı bu adımda Hafıza eksenini beslemez (`feedsSkillAxis: false`).
  - Adım yalnız canlı seste açılır; aralık yoksa önce aralık testi gelir.
- **Bugün'deki ses adımı:**
  - Aralık yoksa aralık testi.
  - Canlı ses varsa seviyenin Söyle adımı.
  - Canlı ses yoksa ya da koro hedefinde pazartesiyse "Kaç ses duyuyorsun?".
- **Ölçüt:**
  - `PitchPairRound.items` ve iki şekilli ezgi şekli artık 8 soru.
  - Kontrol metinleri gerçek soru sayısını yazıyor.
  - Bu yüzden paket yön turları serbest pratikle aynı ölçütte ve beceri durumuna sayılıyor. Eski 4 soruluk sonuçlar sayılmıyor.
- **Ton kurma:** 3–5. seviyedeki dört aralık düzeyinde `tonicContext` açık (draft-2).
- **Terim:** Ekranlarda tiz/pes. "(ince/kalın)" yalnız 1. seviyenin ilk örneğinde.
- **Ritim:**
  - `rhythm_concepts.dart`: 14 kavram deseni, ölçü bilgisiyle.
  - Programın 2–13. seviyelerindeki ritim adımları ve kontrol parçaları bu desenlere geçti.
  - 8, 10 ve 12. seviyeye isteğe bağlı `.rhythm` adımı eklendi.
  - Tempo etiketi sekizlik desenlerde dörtlük karşılığını kullanıyor.
  - Serbest pratik merdiveni ve usta turlar değişmedi.
  - Geçilmiş seviyelerin tekrarları yeni içerikle gelir; tekrar kuralı hiçbir şeyi geri almaz.
- **Dikte:**
  - "Önce söyle" metni eklendi; kayıt yok.
  - 5 ve daha fazla notalı düzeylerde derece (1–7) cevabı var.
  - Saklanan cevap ve içerik sürümü değişmedi.
- **Yapılmadı:**
  - Dikte transpozesi.
  - Aksak sayımı, ölçü tanıma, değişen ölçü, 10/8.
  - Sınav, başlangıç ve kulak hedeflerinin Bugün kuralları.
  - Faz 3; kapıları açık.
- **Testler:** `sing_line_test` ve `rhythm_concepts_test` yeni. Paket, dikte ve kısa tur testleri güncellendi.
- **Doğrulama:** `quality_check` geçti: biçim, analiz ve 3000 test. Yeni ekranların görüntüsü test ortamında alındı. Cihaz, mikrofon, eğitimci kabulü ve ekran turu cihazda yapılmadı.

## 2026-12-09 — KORO-EX-01 Faz 2b: koro tempo çalışmaları

- Yeni dosyalar: `lib/choir/domain/pulse_measure.dart`, `lib/choir/app/pulse_screen.dart`, `test/choir/choir_pulse_test.dart`.
- Egzersiz sekmesinin ritim grubuna `PulseDrill` satırları eklendi: atak, sayma, iç tempo. Tempo seçenekleri 60/72/90.
- Metronoma atak ve Sayarak söyle yalnız tık çalar; mikrofon açılmaz, bitişte "ölçüm yapılmadı" yazar. Planda A sınıfıydılar. Atak için CAL-02 açık; hoparlörde mikrofon tıkları da duyacağı için sahte başarı riski var. Sayma için ünlüyle başlayan sayılar enerji okuyucusunda kaçar.
- İç tempo:
  - 8 tık, son tıktan yarım vuruş sonra mikrofon (`MicClapListener`) açılır, 8 vuruşluk pencere okunur. Süre oynatmanın istendiği andan sayılıyor; hoparlörde tıkın mikrofona girmediği cihazda doğrulanmadı, testler yalnız mikrofonun tıklar sırasında açılmadığını gösteriyor.
  - `readInnerPulse` her aralığı hedef vuruşa bölüp yuvarlayarak vuruş numarası verir (boş vuruş iki sayılır), en küçük kareler çizgisiyle söylenen tempo ve dağılmayı (RMS) bulur.
  - 4'ten az başlangıçta null. Geçti/kaldı eşiği, yeni tolerans, kayıt, geçmiş, `recordMicRound`, seviye yok.
  - Başlangıç okuyucusu `ClapOnsetDetector`; sesle ve cihazda doğrulanmadı, ekranda yazıyor.
- Ses yolu `audio_session` + `routeFromDevices` ile okunuyor; Bluetooth/AirPlay'de not çıkıyor. Native dosyaya dokunulmadı.
- Testler: `choir_pulse_test` (11) ölçüm fonksiyonu, mikrofonsuz rehberli akış, tık sırasında gelen seslerin okunmaması, az vuruşta sayı olmaması, izin yokluğu, Bluetooth notu ve mağazaya hiçbir şey yazılmamasını kapsıyor. `choir_screens_test` yeni satırları arıyor. Koro testleri 213 geçti; `quality_check` (biçim, analiz, 3017 test) geçti. Test ortamındaki ekran görüntülerinde yalnız düzen incelendi (gövde yazı tipi yüklenmedi, metin kutu olarak çıktı).
- Açık: gerçek cihaz ve gerçek seste iç tempo denemesi, hoparlörde tık sızıntısı denetimi, ölçülen atak/sayma, okuma merdiveni, eşliksiz solo, eğitimci onayı.

## 2026-12-09 — KORO-EX-01 Faz 2a: rehberli koro egzersizleri

- Kullanıcı plandaki 8 kararı Claude'a bıraktı; kararlar `docs/product/KORO_EGZERSIZ_PLANI_2026-12-09.md` §7'de. Karar 6 düzeltildi: Bluetooth denetimi bugün yalnız koro kayıt ekranında var.
- Yeni dosyalar: `lib/choir/domain/guided_blocks.dart`, `lib/choir/app/guided_block_screen.dart`, `lib/choir/app/choir_routine_screen.dart`.
- Egzersiz sekmesinde şunlar var:
  - hazır rutinler
  - Beden, Pipet, Siren ve Soğuma blokları
  - partiye özel blok
  - ses sağlığı notu
- Ses çalınmaz, mikrofon açılmaz, puan ve kayıt yok. Siren tonla çalınmıyor, çünkü ton modeli kayan perde üretmiyor.
- `BreathScreen` ve `WarmUpScreen` değişmedi. Rutin onları katalogdaki gibi açıyor; yalnız nefeste `lessonNext: false`.
- `PartStep` değişmedi; dudaklama "Birlikte söyle" açıklamasında ipucu. Sıra numarasıyla saklanan basamaklar ve rozet bozulmasın diye basamak eklenmedi.
- Testler: yeni `test/choir/choir_guided_test.dart` ve genişletilen `choir_screens_test`. Koro testleri geçti (202). `quality_check` (biçim, analiz, 3006 test) geçti. Ekran turu görüntüleri elle incelendi.
- Açık: Faz 2b'deki mikrofonlu egzersizler, okuma merdiveni ve eşliksiz solo. Eğitimci içerik onayı, cihaz denemesi.

## 2026-12-09 — KORO-EX-01 Faz 1: korist Egzersiz sekmesi

- Koro modunda koristin Kütüphane sekmesi yerine Egzersiz sekmesi geldi
  (Koro · Ödevler · [Dinleme] · Egzersiz · Takvim). Kaynaklar sayfası
  herkes için koro ana sayfasındaki satırdan açılıyor; ana sayfadaki
  "Koro kulağı" satırı sekmeye taşındı. Şefin çubuğu değişmedi.
- Sekme yeni egzersiz yazmıyor: ortak katalogdaki mevcut ekranları dört
  grupta gösteriyor (Nefes ve ısınma, Partim, Kulak ve akort, Ritim ve
  aksak). Durum etiketleri katalogdan geliyor; koro tarafında puan yok.
  Plan: `docs/product/KORO_EGZERSIZ_PLANI_2026-12-09.md`.
- `choir_screens_test` sekmeyi ve grupları doğruluyor. Bozuk koro ekran
  turu onarıldı (Bugün'de mod düğmesi yok; şef modu ana sekmeden
  değiştiriyor) ve sekmenin görüntüsünü alıyor. `quality_check`: biçim,
  analiz ve 2983 test geçti. Cihaz, mikrofon ve eğitimci kabulü yapılmadı.

## 2026-12-08 — AUD-DEV-04 işleyici sonucunda kaynak kontrolü

- Yerel laboratuvar tanı sonucunu ancak kaynağı, örnekleme hızı ve
  örnek sayısı işleyiciye verilen PCM ile eşleşirse gösterir. Uyuşmazlık
  kaydı silmez, puan üretmez ve yeniden analize engel olmaz.
- Sahte işleyiciyle üç ayrı uyuşmazlık ve başarılı yeniden deneme
  doğrulandı. 54 hedefli test, Dart biçimi ve statik analiz geçti.
  Gerçek mikrofon, cihaz kalibrasyonu ve insan kayıt benchmark'ı açık.

## 2026-12-08 — Isınma atlandığında günlük rotaya devam

- Sonuç ekranındaki “Bitir”, günlük rota içindeyken ilerleme sinyali
  verir. Tamamlanma sinyali bundan ayrı kalır; atlanan ısınma adımı
  işaretlemez ve XP üretmez. Bağımsız egzersizde “Bitir” ekranı kapatır.
- Gerçek günlük rota bileşenleriyle widget regresyonu ve toplam 44
  hedefli test geçti; Dart biçimi ve statik analiz temiz. Bu doğrulama
  fiziksel cihaz, duyulabilirlik veya EDU-01 kabulü değildir.

## 2026-12-08 — Isınma rehberinde ses oturumu kesintisi

- Mobil ses oturumu kesinti başlangıcı, kulaklık çıkarma ve cihaz
  değişimi sinyalleri etkin rehberi durdurur. Kesilen oynatma
  günlük adıma yazılmaz; yeni oynatma kullanıcı dokunuşu ister.
- Sahte oynatıcı ile kesilme, yeniden başlatmama, doğal bitişten sonra
  adımı bir kez sayma ve dinleyici temizliği doğrulandı. 36 hedefli
  test, Dart biçim ve statik analiz kontrolleri geçti. Fiziksel cihaz
  doğrulaması ve eğitimci onayı yapılmadı.

## 2026-12-07 — Taslak ısınma sonuç metni

- Sonuç bitmiş rehber kalıp sayısını gösterir; tüm kalıplar atlanırsa
  veya hiçbir ses sona ulaşmazsa günlük adımın sayılmadığı açıklanır.
- Mikrofon kapalıyken sesin ısındığı veya kişinin hazır olduğu iddiası
  kaldırıldı. Eğitimci onayı, cihazda duyulabilirlik ve günlük kural değişmedi.
- 36 hedefli test, Dart formatı, değişen dosyaların statik analizi ve
  Git boşluk kontrolü geçti.

## 2026-12-07 — İsteğe bağlı ısınma oynatma kanıtı

- Nota animasyonu artık günlük ısınmayı tamamlamaz; doğal oynatma sonu
  gerekir. Kesilen, başarısız veya sessiz oynatma yeni tamamlanma yazmaz.
- Arka plana/etkin olmayan duruma geçişte ses durur. Mikrofon, ölçüm,
  skor ve eğitimci onayı değişmedi; doğrulama taklit oynatıcıyla yapıldı.
- 31 hedefli test, Dart formatı, değişen dosyaların statik analizi ve
  Git boşluk kontrolü geçti.

## 2026-12-07 · 1.0.57 (57) IPA oluşturuldu

- Kullanıcı "hazır mı, ipa oluştur" dedi. `pubspec.yaml` 1.0.56+56 →
  1.0.57+57 (commit'siz). İçerik: commit'lenmemiş çalışma ağacının tamamı
  (dogfood düzeltmeleri, isteğe bağlı taslak ısınma, soru ekranı
  yerleşimi, Bugün seviye şeridi, Maestro Şapka, S8–S9 debug araçları).
  Tam kapı aynı gün geçti (2978 geçti, 10 atlandı).
- `flutter build ipa --release`; dart define'lar (beta, Supabase URL ve
  publishable key) 1.0.56 ikilisinden geçici bir JSON'a alındı, sonra
  silindi. `build/ios/archive/Runner.xcarchive` 1.0.57 (57) oluştu,
  `codesign --verify --deep --strict` geçti.
- Dışa aktarma iki kez de "No Accounts" ve "No signing certificate 'iOS
  Distribution'" hatasıyla durdu (`-allowProvisioningUpdates` ile de).
  Makinede yalnız Apple Development kimliği var; Xcode'da oturum açık
  hesap yok.
- Kullanıcı "tekrar dene" dedi (15:41). Aynı arşiv yeniden derlenmeden
  `xcodebuild -exportArchive -allowProvisioningUpdates` ile dışa aktarıldı:
  "EXPORT SUCCEEDED", bulut imzası Apple Distribution: L3Z9U2B39K.
  `verify_ios_ipa.py` geçti (imza, yetkiler, 25 gizlilik manifesti),
  sürüm 1.0.57 / 57. `Vocalart.ipa` 51194799 bayt, SHA-256
  `b5f84fe58c20d3f6b7dd8376a755536a59dcdab8ba9e2d5d9650bd6284dae18f`;
  kopyası `build/ios/ipa-1.0.57+57/`. Yükleme ve cihaz denemesi yapılmadı.

## 2026-12-07 — Taslak ses ısınması rotada (isteğe bağlı), hedef kartı rolü

- Kullanıcı kararı (2026-12-07, "şimdi ekleyelim"): "Sesimi hazırlamak"
  rotasına 3 dk'dan uzun günlerde nefesten hemen sonra taslak ses ısınması
  (`WarmUpScreen`, EDU-01 onayı bekliyor) eklendi. Adım isteğe bağlı
  (`TodayStep.optional`): plan onsuz tamamlanır, ana düğme onu atlar
  (`nextRequiredStep`), "0/3" sayacına ve noktalara girmez. Başlık "Bugün 3
  adım · 1 isteğe bağlı". Rota yürüyüşü yine de adımı sırasında açar;
  şeritteki "Atla" ile geçilebilir. Kartta, plan özetinde ve 7 günlük
  planda "İsteğe bağlı · taslak, eğitimci onayı bekliyor" yazıyor.
- ✓ yalnızca en az bir kalıp sonuna kadar çalınıp bitiş sayfasına
  ulaşılınca konuyor (`warmUpDay`, `markWarmUpDone`). Hepsi atlanırsa ✓
  konmuyor. Ölçüm, puan, XP ve ustalık yok; mikrofon kapalı. Koro hedefine
  eklenmedi.
- Hedef `pendingContent` metni güncellendi: "Rotadaki ses ısınması taslak:
  eğitimci onayı bekliyor. İsteğe bağlı; plan onsuz da tamamlanır."
- Hedef ve koro kartları `checked` yerine `button` + `selected` kullanıyor
  (grup değil, çoklu seçim). Flutter iOS'ta `checked` düğümü switch olarak
  bildiriliyordu.
- VoiceOver kontrol listesi: `docs/qa/voiceover-dogfood-2026-12-07.md`.
  Gerçek cihaz denemesi henüz yapılmadı.

## 2026-12-07 — Dogfood (1.0.52) bulgularının düzeltmesi

Kaynak: `vocalart-fresh` simülatör incelemesi (5 bulgu). Claude Code
başladı, limit dolunca Copilot devam etti.

- **Nefes "Erken bitir":** süre artık toplam süreye atlamıyor. Ayrı
  `_endedEarly` bayrağı var: saat çalışılan süreyi, halka/döngü gerçek
  sayıyı gösteriyor, başlık "Erken bitirildi". Kullanıcı kararı
  (2026-12-07): erken bitirilen nefes bugünün adımı **sayılmaz**
  (`markBreathDone` yok). Cümle dersinde de adım yapılmadı kalır; rota
  "devam" düğmesiyle sıradaki adıma geçer.
- **Gelişim/Kulak satırı:** paket dersleri bilerek kulak ölçümüne
  yazılmıyor (`_creditPackageRound`); bu değişmedi. Ders cevabı varken
  satır "Ders soruların haftaya sayıldı · kulak ölçümü dinleme
  alıştırmalarından gelir", etiket "ÖLÇÜM YOK"; yüzde üretilmez. "Bu hafta"
  kutusu önceden tüm zamanların toplamını gösteriyordu; artık son 7 gün
  (`questionsInLastDays`, `activeDaysInLast`).
- **Erişilebilirlik ağacı:** hedef ve koro kartları `enabled` (iOS
  "switch, disabled" okumuyor); seviye kartları seçilebilir düğme.
  Egzersizler'deki 17 seviyeli tek etiket kaldırıldı: "Seviyeler"
  ayarlanabilir kontrol (yukarı/aşağı kaydırınca "Seviye N/17: durum"),
  gösterilen kart kendi düğmesi.
- **Dokunma eylemi olmayan düğmeler:** `Semantics(button: true,
  excludeSemantics: true)` içteki `InkWell` dokunmasını da düşürüyordu;
  VoiceOver çift dokunması hiçbir şey yapmıyordu. Ana sayfa kısayolları,
  alt sekmeler, "Hemen çalış", mod çubuğu, rota adımları, seçim çipleri,
  quiz seçenekleri, rozetler, radar kartları vb. ~30 yerde dış düğüme
  `onTap` eklendi. Yeni denetim kuralı `ActionableButtonGuideline`
  (`test/support/actionable_buttons.dart`) etkin her düğmede dokunma
  eylemi ister. "Hızlı pratik" etiketi artık iki kez okunmuyor.
- Eylem görünür olunca Android 48 dp denetimi iki 44 pt hedefi yakaladı:
  mod çubuğu segmenti 48'e çıktı; "Plan ve çalışma düzeni" yuvarlak
  düğmesi 44 pt daire olarak kaldı, çevresinde 48 pt dokunma alanı var.
- **"Sesimi hazırlamak" kapsamı:** hedef seçilince kartın içinde
  "Eğitimci onaylı ses ısınma rutinleri henüz hazır değil" notu görünüyor
  (önceden yalnız plan ve ana sayfada). Taslak ısınma rotaya eklenmedi:
  EDU-01 onayı yok, kullanıcı kararı bekliyor. Ses adımının sonrası
  incelendi: aralık sonucu ölçüleni ve "ses tipi kararı değildir"
  notunu, rota şeridi "Sırada: …"/"Bitir"i zaten gösteriyor; değişiklik
  yapılmadı.
- Test dosyalarındaki eski semantics API'leri (`hasFlag`,
  `pipelineOwner`) `flagsCollection` ve düğümün `owner`'ı ile değişti.
- Ölçüm, puan, rubrik, tolerans değişmedi. VoiceOver ve gerçek cihaz
  denemesi yapılmadı.
- Doğrulama: `dart tool/quality_check.dart` geçti (format, analyze temiz;
  2976 test geçti, 10 atlandı). Erişilebilirlik denetimi 12 varyantta
  temiz.
- Simülatörde yeniden deneme (iPhone 17 Pro, iOS 26.5, debug derleme,
  temiz kurulum, agent-device): hedef kartları artık "disabled" değil ve
  seçilen "Sesimi hazırlamak" kartında not görünüyor. iOS checkbox
  durumunu hâlâ "switch" rolüyle raporluyor; VoiceOver'ın ne okuduğu
  cihazda bakılmalı. Erken bitirilen nefes "Erken bitirildi", 00:17 ve
  1 döngü gösterdi; ana sayfada nefes adımı yapılmamış kaldı. Ders
  sonrası Kulak satırı yeni metni ve "ÖLÇÜM YOK" etiketini gösterdi.
  Egzersizler'de "Seviyeler" değeri "Seviye 1/17: Şu an"; seviye kartı
  ayrı bir düğme. Bugün ve Egzersizler audit'inde küçük dokunma alanı
  uyarısı yok; tek uyarı Flutter kaydırma kapsayıcısının açıklaması.

## 2026-12-07 — S8–S9 yerel onay referansı okuyucusu

- Salt okunur `--check-references`, teknik kontrol sonrası özel
  beyan dosyasını sınırlı ve katı şemayla okur. Eksik, bozuk, bağlantı
  veya eski özete bağlı beyan görevleri açmaz.
- Çıktı belge kodlarını yazmaz. Gerçek insan onayı, yayın ayarı,
  hak belgesi ve cihaz denemesi bu komutun kapsamında değildir.
- 16 hedefli test, format, değişen Dart dosyalarının statik analizi ve
  Git boşluk kontrolü geçti. Yer tutucu gerçek paket olmadığı için
  `missingManifest` döndürdü.

## 2026-12-07 — S8–S9 yayın kapısı hazırlığı

- Dağıtım ve eğitimci beyanları teknik olarak doğrulanmış aynı K5
  paketinin özetine bağlanır. Satır sırası özeti değiştirmez; paket
  metadatası veya WAV hash'i değişirse önceki beyanlar geçersizdir.
- K2a hazırlığı: gerekli çalışma yalnız yeni profil ve geçilmemiş
  seviyede; eski profiller ve geçilmiş seviyelerde isteğe bağlı.
  Beyanların doğruluğu uygulama dışında denetlenir. Ürün bağlantısı,
  gerçek kayıt ve gerçek kabul yok.
- 14 hedefli test, format ve değişen Dart dosyalarının statik analizi
  geçti. Depo geneli analiz başka dosyalarda 12 bilgi düzeyi uyarı verdi;
  o dosyalar değiştirilmedi. Yer tutucu paket özet üretmedi.

## 2026-12-07 — Soru ekranlarında taşma ve zıplama denetimi

- Kullanıcı ekran görüntüsü: "Yeni: Büyük ve küçük 3'lü" dersinde yanıt
  sonrası "Sonraki" düğmesinin yarısı ekran dışındaydı. Ölçüm (320×640,
  1.0): seçenekler yanıtla 65 px aşağı kayıyordu, düğmenin altı 917 px'teydi.
  Kök neden: `FitOrScroll` (IntrinsicHeight) diski hiç küçültmüyor, yalnız
  kaydırıyordu; ezgi çizgisi ve "Diske dokun" satırı yanıtla ekleniyordu.
- Yeni `lib/trainer/ui/shrink_or_scroll.dart`: `ShrinkOrScroll` (üst ve
  alt doğal boyda, orta kalan yeri alır ve `minMiddle`'a kadar küçülür,
  ancak sonra kaydırır) ve `HeldRoom` (gizliyken yer tutar;
  `Visibility.maintain`'den farklı olarak dokunulamaz, ekran okuyucuya
  görünmez).
- `ListenChoiceScreen` (tüm paket dinle-seç görevleri, S17 karışık dahil):
  yalnız disk `discSize` ile küçülür; ipucu ve alt yazılar kullanıcının
  yazı boyunda kalır (alt sınır, metnin gerçek genişlikte ölçülen
  yüksekliğinden). Kilit ipucu ile ezgi çizgisi diskin altında aynı sabit
  yuvayı paylaşır. "Sonraki" ve "Otomatik çal" kaydırmanın dışında sabit
  çubukta. 720 pt'den kısa ekranda seçenek kartları daha basık (min 72 pt).
  Kartta şekil ile yanıt simgesi aynı kutuda; ezgi şekli örnek hapları
  büyük yazıda küçülür (önceden 7–36 px yatay taşma vardı).
- Kullanıcı kararı (2026-12-07): örnek kartlarının yeri yalnız ilk soru
  boyunca tutulur; 2. sorudan itibaren disk o yeri alır (geçiş anında,
  yanıt anında değil). Önceki "tüm tur boyunca tut" kararının yerini aldı.
- Durum satırı ("Doğrusu: …", süreli turda "Süre doldu. Doğrusu: …")
  için yer, harf sayısına göre en uzun etiketle değil, her seçeneğin
  satırı ölçülerek ayrılır; gizli kopyalar Scaffold altındaki yazı
  stiliyle ölçülür (önceden bazı turlarda yanıtla bir satır, 21–42 px,
  kayma vardı; yalnız rastgele bazı sorularda görünüyordu).
- `ListenDisc`: alt yazı dar ekranda büyük yazıda satır kaydırır.
- Dikte sayfaları (`dictation_pages.dart`, ezgi + ritim) ve koro diktesi
  (`koro/dictation.dart`): birincil düğme sabit alt çubukta (yüksekliği
  sabit); geri bildirim ve "doğrusu" satırlarının yeri baştan tutuluyor;
  kilit simgesi kutu yüksekliğini değiştirmiyor; koro ritim kartları hep
  1,5 kenarlıklı.
- `QuizView`: başlık olası metinlerin en uzunu kadar yer tutar (gizli
  kopyalar `RichText`, bulucularla çakışmaz). "Farkı dinle" kartı ayrılmış
  yuvaya sabit; içi kayar, düğmesi dipte kalır; yuva en az 150 pt.
  320×640 @2.0'daki 73 px (tanı) ve 44 px (evet/hayır) taşma giderildi.
- Kodda incelenip değişmeyenler: deneme sınavı istasyon listesi, tekrar
  kartları, ısınma, ezgi yankısı, alkış ritmi (düğmeler zaten kaydırma
  dışında). Son ikisi mikrofonlu; çalışma anında ölçülmedi.
- Regresyon: `test/trainer/answer_layout_test.dart` (243 test): 320×640,
  375×667, 390×844 × yazı 1.0/1.3/2.0; dinle-seç 6 görev türü (normal ve
  kontrol), 4 dikte sayfası, quiz tanı/süreli/evet-hayır/bul. Hata yok;
  yanıtta disk/seçenek/klavye kaymıyor; ipucu yazısı küçülmüyor; sonraki
  düğmesi ekranda; S17'de 2. soruya geçiş temiz. Dinle-seç turları
  sabit tohumla (1, 2, 7) çizilir; ayrıca bir kez 12 tohumla (648 test)
  denendi. Kaydırmasız sığma
  (1.0): 390×844'te 4 seçeneğe kadar, 375×667'de 2 seçenek. Daha küçük
  ekran, büyük yazı ve 6–12 seçenekli görevlerde orta kısım kayar (yedek).
  Önceki kayıtta "takılıyor" denen `answer_layout_test` bu oturumun ilk
  taslağıydı; düzeltildi.
- Ölçüm, puan, rubrik, tolerans değişmedi. Yalnız widget testi ve test
  içi ekran görüntüsü; gerçek cihazda bakılmadı.
- Format ve analiz temiz; tam takım 2969 geçti, 10 atlandı, hata yok.

## 2026-12-07 — Bugün ekranında seviye şeridi

- Kullanıcı geri bildirimi: Bugün ekranında seviye görünmüyor, bilgiler
  anlaşılır değil. Ana karta `_LevelStrip` eklendi: program merdiveninden
  (aralıklı tekrarın eski seviyesi değil) seviye adı, öğrenilen zorunlu
  adım/(adım+kontrol) çubuğu ve "x/y adım öğrenildi", "Sırada seviye
  kontrolü" veya K9 bekleme satırı. Dokununca `PackageLevelsScreen`.
- Gün bitince devre dışı "Bugünlük plan tamam" butonu kaldırıldı; paket
  turu bittiyse alt satır "Yarın: ‹adım›", tek eylem "Planı gör".
- Sınav hedefinde tarih, alan ve yeterli dinleme verisi yokken
  `ExamFocusCard` yerine tek satırlık plan girişi (`exam_focus_start`).
- Seviye/kontrol kuralları, puanlama ve rubrik değişmedi. İlgili testler
  güncellendi, seviye şeridi testi eklendi. Gerçek cihazda bakılmadı.
- Format ve analiz temiz. Tam takım: 2718 geçti, 10 atlandı, 2 dosya
  kırık. `starter_triad_preflight_test` koşu sırasında (23:54) eşzamanlı
  düzenlendiği için yüklenemedi; tek başına 9/9 geçiyor. `answer_layout_test`
  Codex'in o an sürdürdüğü izlenmeyen yerleşim işinin parçası (`quiz_view`,
  `dictation_pages`, `shrink_or_scroll`); dokunulmadı, iş bitince yeniden
  koşulmalı. Bugün ekranı kodunu kullanmıyor.

## 2026-12-06 — S8–S9 özel testte ses odağı ve çıkış kesintisi

- Debug hedefi odak kesintisi başlangıcını, kulaklık ayrılmasını ve
  cihaz kümesi değişikliğini dinler. Çalan veya cevap bekleyen öğe
  durdurulur; ses kendiliğinden yeniden başlamaz.
- İzleyiciler hazır değilse veya hata verirse oynatma ve cevap
  kapanır. Ekrandan çıkarken abonelikler iptal edilir. Ürün rotası,
  gerçek cihaz ve kayıt kabulü değişmedi.
- 13 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti. Kesinti sinyalleri sentetik akışlardan geldi.

## 2026-12-06 — Maestro Şapka

- Yerleştirme sonunda becerinin kayıtlı yol seviyesi ve bu oturumdaki tamamlanmış turların doğru cevap sayısı görünür. İlk tur yarım kalırsa önceki yerleştirme korunur. Program kontrolü aynı şapkayla kendi geçiş, pekiştirme veya tekrar sonucunu açıklar.
- Plak siperlikli şapka Flutter'da çizilir. Hareket azaltıldığında sonuç hemen görünür. Sesli arayüz açıkken desteklenen cihaz sesi sonucu okur. Müzik profili, kayıtlı ilk deneme yanıtlarını ve deneysel ses aralığı testinin alt/üst notalarını gösterir.
- Format ve statik analiz temiz. 2725 Flutter testi geçti, 10 test atlandı. iOS simülatör derlemesi ve Android debug Kotlin derlemesi geçti. Sesin fiziksel cihazdaki duyulabilirliği henüz denenmedi.
- Örnek seviye duyurusunun uygulamadan alınan hareketli önizlemesi `design-exports/maestro-sapka/seviye-2.gif` dosyasındadır.

## 2026-12-06 — S8–S9 doğal oynatma sonu

- Kilitli just_audio 0.10.6'da `play()` duraklatma/durdurmada da
  dönebilir. Özel debug akışı ayrıca `ProcessingState.completed`
  bekler; sinyal gelmezse cevap açılmaz. Genel oynatma davranışı değişmedi.
- Sinyal sırası ve kesinti taklit akışlarla sınandı. Gerçek cihazda
  dinleme, odak kaybı ve kayıt kabulü açık.
- 17 hedefli test, Dart formatı, statik analiz ve Git boşluk kontrolü geçti.

## 2026-12-06 · 1.0.56 (56) TestFlight'a yüklendi

- Kullanıcı "ipa oluştur, pushla" dedi. İçerik: 1.0.55 + DUEL-01 ezgi
  düellosu (`5984505`, sunucu açık).
- `flutter build ipa --release`, dart define'lar (beta, Supabase URL /
  publishable key) geçici JSON'dan, sonra silindi. `verify_ios_ipa.py`
  passed (imza, yetkiler, 25 gizlilik manifesti), sürüm 1.0.56 / 56.
  `Vocalart.ipa` 51150697 bayt, SHA-256
  `ba33ebc498726ab652c9af0af30f688ce7fe4cbc65f2fe08d972f9b0e5cb151e`;
  kopyası `build/ios/ipa-1.0.56+56/`.
- Kullanıcı "yükle" dedi: `xcodebuild -exportArchive
  -allowProvisioningUpdates` (`destination=upload`) 17:52'de "Upload
  succeeded"; App Store Connect'te işleniyor. Cihazda denenmedi.

## 2026-12-06 · 1.0.55 (55) TestFlight'a yüklendi

- Kullanıcı "ipa", "yükle" dedi. 1.0.54'teki sınav içinde prova paketi
  (4e2a243) kullanıcı kararıyla bu dala birleşti (`e797ef9`); çakışmalar
  nefes ekranı ve trainer_app'te çözüldü, cümle dersinde atlanan nefes
  "yapıldı" sayılmıyor. İçerik: profil toparlama, Halka/Hikâye ses kasları,
  aralık sonucu kartları, S8–S9 QA hattı, kullanılabilirlik düzeltmeleri.
- Ana checkout'ta başka bir ajanın yarım "melodi düellosu" işi vardı
  (ranking, melody_echo, trainer_app, yeni duel dosyaları); IPA'ya girmesin
  diye derleme `e797ef9` üzerinde temiz geçici worktree'de yapıldı.
- Worktree'de `dart tool/quality_check.dart` geçti. Dart define'lar (beta,
  Supabase URL / publishable key) 1.0.54 worktree'sinin
  `Generated.xcconfig`'inden geçici JSON'a, sonra silindi.
- `verify_ios_ipa.py` passed (imza, yetkiler, 25 gizlilik manifesti),
  sürüm 1.0.55 / 55. `Vocalart.ipa` 51134875 bayt, SHA-256
  `4efcfb39f9a0375dce9e2971cb72bf120061f41983f562d03b17bd5e915a5638`;
  kopyası `build/ios/ipa-1.0.55+55/`.
- `xcodebuild -exportArchive` (`destination=upload`) 17:32'de "Upload
  succeeded"; App Store Connect'te işleniyor.
- Sınır: cihazda denenmedi; App Privacy etiketleri güncellenmedi; push yok.

## 2026-12-06 · DUEL-01 migration uzakta, bayrak varsayılan açık

- Kullanıcı onayı ("Evet, uygula"). `supabase db push --dry-run` yalnız
  `20261206120000_melody_duels.sql` listeledi; `supabase db push`
  "Applying migration ... Finished". `config push` çalıştırılmadı.
- Anon duman testi (publishable anahtar, PostgREST): `duel_list`,
  `duel_create`, `duel_answer`, `duel_decline` ve `melody_duels` tablosu →
  42501 "permission denied".
- `DUEL_SERVER` varsayılanı true; kapatmak için
  `--dart-define=DUEL_SERVER=false`. Test buna göre güncellendi; tam kalite
  kontrolü geçti (2719 test).
- Açık: pgTAP, iki girişli hesapla cihazda oluştur → cevapla → sonuç, IPA/
  TestFlight. `site/gizlilik.html` ve `privacy.html` sıralama ve düello
  skor paylaşımını anmıyor (RANK-01'den beri); site değiştirilmedi.
- Commit yok, push yok.

## 2026-12-06 — DUEL-01 ezgi düellosu (sesiz, sıralı)

- Kullanıcı isteği: kısa bir parçayı uygulama çalsın, öğrenci söylesin,
  arkadaşına meydan okusun. Seçim: ses yüklemeden, sıralı düello.
- Akış: Sıralama → "Ezgi düellosu" → arkadaşa "Söyle ve gönder". Ezgi,
  meydan okuyanın açık yankı seviyesinden rastgele seçilir; iki taraf da
  `MelodyEchoScreen(duelMelodyId:)` ile ezgiyi kendi aralığında (shift 0)
  söyler. İlk hizalanmış, ölçülen **mikrofon** denemesi (sentetik/mock
  sayılmaz; ezgi kimliği düellonunkiyle aynı olmalı) `onDuelScored(right, steps)` ile
  bildirilir; sonra yalnız "Düelloya dön" kalır. Yavaş dinleme ve iki nota
  provası düelloda gizli; seviye açılmaz. Tur geçmişe choirPractice olarak
  yazılmaya devam eder (Hafıza ekseni dahil).
- Skor: doğru nota / hizalama adımı (yanlış oktav, eksik ve fazla nota
  aleyhte). Süre eşitlik bozucu yok. `rank_scores`'a girmez (orası yalnız
  dokunma turları); yalnız düellonun iki tarafı görür.
- Sunucu: `supabase/migrations/20261206120000_melody_duels.sql`
  (`melody_duels`, RLS açık, doğrudan erişim yok; `duel_create/answer/
  decline/list`, yalnız arkadaşlar, tek cevap, 7 gün, arkadaşa en çok 3
  açık ve günde 20 düello; `rank_leave` ve `rank_remove_friend` düelloları
  da siler). **Uygulanmadı.** İstemci `DUEL_SERVER` dart-define'ı ile
  kapalı (varsayılan false). pgTAP `supabase/tests/melody_duels_test.sql`
  yazıldı, yerel Postgres olmadığı için çalıştırılmadı.
- Kod: `lib/domain/ranking/melody_duel.dart`,
  `lib/infrastructure/ranking/supabase_duel_backend.dart`,
  `lib/trainer/ranking/duel_screen.dart`, `RankingController.duels`.
- Testler: alan modeli, düello ekranı (gönder, ölçüm yoksa gönderme, gelen
  düello, geç, bu sürümde olmayan ezgi, kapalı durum), yankı ekranı düello
  modu. `dart tool/quality_check.dart` geçti (2718 test; mikrofon dışı kaynak
  testiyle 2719). Gerçek mikrofon,
  iki hesapla uçtan uca ve bildirim yok.

## 2026-12-06 — Profil sekmesi toparlandı

- Kullanıcı: "profil çok karışık". Eski sayfa tek "Tercihler" kartında 15
  satır, aynı sıfırlamayı yapan iki satır ("Baştan başla", "Verilerimi sil")
  ve "Ayarlar" başlığıyla "Profil" sekmesi arasında ad karmaşası taşıyordu.
- Yeni sıra: başlık "Profil"; profil kartı (dolu mavi avatar, ad, tek satır
  "Bas · Sol2 – Si3", cihazda saklama notu); Uygulama modu; SESİN (mikrofon
  testi, çalışma aralığı, ses aralığı); ÇALIŞMA PLANI (hedef, seviye,
  seviyemi bul, günlük süre, XP hedefi, akşam hatırlatması); UYGULAMA
  (görünüm, dil, nota adları, maskot, maskot karakteri, Egzersiz ayarları);
  ÜYELİK; en altta "Yardım ve gizlilik" + tek "Verilerimi sil".
- Az değişen ayarlar bir alt sayfaya indi: "Egzersiz ayarları" (enstrüman
  sesi, başarı ölçüsü, transpozisyon, cevap ipuçları, klavye, arayüz
  sesleri) ve "Yardım ve gizlilik" (nasıl çalışır, gizlilik, koşullar,
  teşekkürler; varsa ARAŞTIRMA altında araştırma ölçümü ve tekrar kartı
  pilotu). Ayar değerleri, anahtarlar ve davranış değişmedi; yalnız yer.
- Yalnız değer gösteren satırda ("Ses aralığım") ok yok.
- Testler alt sayfaya giden yola göre güncellendi; tam kalite kontrolü
  geçti. Simülatör görüntüleri `design-exports/kullanilabilirlik-2026-12-06/`
  20–22. Gerçek kullanıcıyla anlaşılırlık testi yapılmadı.

## 2026-12-06 — Ses kasları "Halka", ses aralığı sonucu "Hikâye" kartları, aralık puanı, "yaa"

- Kullanıcı seçimi (5 HTML maketten B ve E; `design-exports/ses-kaslari-5-tasarim-2026-12-06/`):
  Ses kasları kartı kısaltıldı. Kas başına bir sayfa (halka + en fazla üç
  sayı), sonraki sayfa kenardan görünür; son sayfa tek "Genel yorum"
  (`overallReading`, sabit kural, en fazla üç cümle, AI çağrısı yok).
  Kas başına "Kısa yorum", sekmeler, oklar ve özet ızgarası kaldırıldı.
  Sonra (kullanıcı kararı): dış çerçeve E "Hikâye" (mavi kart, üstte
  hikâye çizgileri, "Sağa kaydır"), iç sayfalar B "Halka" kartları; kenar
  önizlemesi yerine tam genişlik sayfa.
  Veri yetersizse "Yeterli veri yok" + kaç cevap/tur kaldığı; sıfır yok.
- Ses aralığı sonucu kısaltıldı: küçük maskot, 210 px kadran, ardından
  sağa kaydırılan mavi "Hikâye" kartı (Aralık puanı → Sıralama → Yorum →
  Çalışma aralığı). Klavye ve ses grupları "Ayrıntılar" altına alındı;
  uzun eşleme/genişlik dipnotları ve karşılaştırma paragrafı kaldırıldı.
- Kullanıcı kararı (aralık puanı): kendi testlerin sıralaması artık
  `rangePoints` = yarısı genişlik (36 yarım ses = tam), yarısı eşleme
  puanı. Saklanmaz, kayıtlı genişlik + eşlemeden türetilir; RANGE-04
  eşleme puanı ve model sürümü değişmedi. Koro tablosu (başka kişiler)
  K4 kararıyla yalnız eşleme puanına göre kalır.
- Kadın/erkek ayrı kullanıcı sıralaması YAPILMADI: uygulama cinsiyet
  sormuyor, herkese açık aralık tablosu yok ve 24 Kasım kararı yüzdelik /
  Türkiye-dünya iddiasını yasaklıyor. Genişlik cinsiyete pek bağlı değil
  (yalnız aralığın konumu bağlı), bu yüzden puan cinsiyetsiz. Gerçek
  kullanıcı sıralaması sunucu tablosu + isteğe bağlı profil alanı +
  gizlilik metni + canlıya alma onayı ister.
- Kullanıcı isteği: aralık testi ve mikrofon kontrolündeki "aa/aaa"
  yönergeleri "yaa" (EN "yah") oldu. Ölçüm/tolerans değişmedi; ünsüz
  girişin algılamaya etkisi gerçek cihazda denenmedi.
- Sınırlar: yalnız birim/widget testleri ve simülatör görüntüsü; gerçek
  cihaz ve kullanıcı testi yok. Commit yok.

## 2026-12-06 — Egzersizler: kaydırılabilir seviyeler, yüzdeli çalışma listesi, ses kasları kutucukları

- Kullanıcı kararı: Egzersizler'de tüm seviyeler sağa kaydırılarak görülür
  (`pkg_levels_pager`; şimdiki seviye ilk açılır, kilitli seviyelerin
  çalışmaları görünür ama açılmaz). "Bu seviyedeki N çalışmayı ve kontrolü
  gör", "Serbest pratik" satırları ve "Sonraki: Seviye…" satırı kaldırıldı;
  yerine seçili seviyenin çalışma listesi (`pkg_ex_<adım>`) geldi.
- Çalışma yüzdesi deterministik ve iki gün kuralına bağlı (`stepPercent`):
  bir temiz gün %50, ikinci temiz gün %100; kontrol geçilince %100; temiz
  olmayan deneme %0 ("Denendi"). Seviye yüzdesi zorunlu adımlar + kontrolün
  ortalaması (`levelPercent`). Rubrik/tolerans değişmedi.
- Kullanıcı kararı: dinleme ekranındaki "Taslak içerik: sorular ve ölçüt
  eğitimci onayı bekliyor." dipnotu kaldırıldı. İçerik hâlâ taslaktır;
  eğitimci onayı kapısı açık değil, yalnız ekranda gösterilmiyor.
- Ses kasları analizi (kullanıcı isteği): kart yatay kaydırılır (ayrıca
  sekme çipleri ve ok düğmeleri): Özet → Kulak → Ritim → Hafıza → Ses.
  Her sayfa: kaynak satırı, değer, grafik (Kulak 8 hafta; Ritim/Hafıza
  ay/bu hafta/geçen hafta ya da basamaklar; Ses iki oktavlık kılavuzda
  aralık), metrik satırları (cevap/tur sayısı, haftalık ve aylık değişim)
  ve "Kısa yorum". Veri yetersizse sarı "Yeterli veri yok" kutusu ve
  kaç cevap/tur kaldığı. Kısa yorum `axisReading` sabit kurallıdır; AI
  çağrısı yok (mobilde API anahtarı yok, AGENTS). Not: günlük paket
  tiz/pes soruları Kulak eksenine sayılmıyor; yorum bunu yanlış ima
  etmeyecek şekilde ders yollarını adlandırır.
- Erişilebilirlik: seviye kaydırıcısında kenardan görünen komşu kart
  dokunma/semantik dışı (48 pt denetimi).
- Ses kasları özet sayfası: boş halka/lif çizimi yerine 2×2 renkli kutucuk (Envato
  English Learning / Routine Tracker küçük resimlerinden: renkli yüz, büyük
  değer, ince çubuk). Değeri olmayan eksen "ölçülmedi" + hangi çalışmayla
  açılacağını söyler; 10 cevap altı "4/10 cevap · ölçüme az kaldı" (puan
  değil). Bileşik skor yok; mikrofon göstergesi sarı kalır.
- Serbest pratik kataloğu (KoroHub freePractice) Bugün ve hafta planından
  açılmaya devam ediyor; Egzersizler sekmesinden giriş yok.
- Kontrol: format/analyze temiz; learning_package, skill_radar,
  range_ladder testleri geçti; tam suite sonucu aşağıda. Simülatörde
  (iPhone 17 Pro) kaydırma, kilitli seviye listesi ve Gelişim kartı
  görüldü. Gerçek cihaz/kullanıcı testi yapılmadı.

## 2026-12-06 — S8–S9 bağımsız cihaz testi hedefi

- Özel debug giriş noktası yalnız açık `STARTER_TRIAD_DEVICE_QA`
  bayrağıyla çalışır. Geçici uygulama dizinindeki K5 paketini S8/S9
  seçilince doğrular; başarısız doğrulamada oynatıcı kurulmaz.
- Normal rotaya, yayın varlıklarına ve ilerleme kaydına dokunulmadı.
  Fiziksel kurulum, ses doğrulaması ve gerçek kayıt kabulü yapılmadı.
- 14 hedefli test (sentetik WAV/taklit oynatıcı), Dart formatı, statik
  analiz ve Git boşluk kontrolü geçti.

## 2026-12-06 — S8–S9 bağımsız özel test ekranı

- Dinleme, cevap ve sonuç akışı doğrulanmış özel oturuma bağlandı.
  Arka plana geçiş sesi durdurur; geç tamamlanma cevabı açmaz.
  Ekrandan çıkış oynatıcıyı kapatır. Uygulama rotası ve ilerleme yok.
- 13 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti. Ekran testi sentetik WAV ve taklit oynatıcı kullandı.

## 2026-12-06 — S8–S9 özel test oynatma ve cevap oturumu

- Açık eylemle ilgili WAV çalar; oynatıcı tamamlanmadan cevap alınmaz.
  Çift dokunma, geç tamamlanma ve kesinti cevap hakkı vermez. Durdurma
  başarısızsa temizleme yeniden başarılı olana kadar yeni ses açılmaz.
- Her soruya tek cevap; puan yalnız tamamlanan pratik turunda. Mikrofon,
  uygulama rotası, ilerleme kaydı ve gerçek cihaz doğrulaması yok.
- 12 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti. WAV dosyaları sentetik, oynatıcı taklitliydi.

## 2026-12-05 — S8–S9 özel testte soru ve WAV eşleştirmesi

- Özel QA adaptörü tüm K5 paketini doğrulamadan tur kuramaz. Her soru
  ilgili dosyanın değiştirilemeyen iç kopyasından bir kopya alır;
  eksik dosya veya geçersiz sıra başka bir sesle doldurulmaz.
- Uygulamaya, oynatıcıya veya ilerlemeye bağlanmadı. Gerçek kayıtlar,
  kullanım/dağıtım izni ve eğitimci dinleme onayı bekleniyor.
- 30 hedefli test, format, statik analiz ve Git boşluk kontrolü geçti.
  Dosya eşleme ve bütünlük testleri sentetik WAV ile yapıldı.

## 2026-12-05 — S8–S9 incelenmemiş kayıt teslim envanteri

- `--inventory` beklenen 16 yolu özel kökten okur. Eksik veya geçersiz
  dosya, gözlenen WAV başlığı/hash ve tekrar eden içerik ayrı raporlanır.
- Yol ve dosya boyutu denetimi için aynı sınırlı okuyucu kullanılır; araç
  ham ses döndürmez, hak/etiket onayı üretmez ve uygulamayı açmaz.
- 28 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti. Yer tutucu kökte 16/16 dosya eksik; incelenmiş gerçek
  kayıt yok. WAV testleri sentetikti.

## 2026-12-05 — S8–S9 kayıtlı akor alıştırması tur çekirdeği

- Tam K5 metadatası gerekir. S8 dört majör + dört minör (7/8);
  S9 dört kaliteyi 2+2+1+1 dağıtır (5/6); fazladan sorulan kaliteler
  tohumla değişir. Tek turda aynı kayıt kullanılmaz.
- Eksik yanıt puan üretmez; bu yalnız pratik hesabı, seviye kontrolü
  veya ilerleme yazımı değil. Uygulama bağlantısı, gerçek kayıtlar,
  kullanım/dağıtım izni ve eğitimci dinlemesi açık.
- 15 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti. Tur testlerinin metadatası sentetikti.

## 2026-12-05 — S8–S9 üç ses kayıt paketi ön kontrolü

- K5 listesindeki 16 kök konumun dosya yolu ve MIDI hedefi ayrı plan
  olarak kodlandı. Yerel araç manifest kapsamını, 48 kHz mono formatı,
  dosya bütünlüğünü ve mevcut hak/etiket referansı biçimini denetler.
- Üç sesli hazırlık paketi tam 2/3/4 ses bankası olarak yüklenemez.
  Uygulamaya kayıt eklenmedi; gerçek dosya, kullanım/dağıtım izni,
  dinleme ve eğitimci incelemesi açık.
- 33 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti. Yer tutucu dizine karşı CLI `missingManifest` döndürdü.
  Test WAV'ları müzik kaydı değil, geçici sentetik başlık/hash örnekleri.

## 2026-12-05 — Tekrar kartı pilotu grup analizi

- Çevrimdışı `--cohort` en çok 64 açıkça verilen JSON dosyasını okur,
  yinelenen katılımcı kodunda durur ve rapora kod ya da dosya adı yazmaz.
- Yedinci gün doğruluğunda kart ve katılımcı ağırlıklı paydalar ayrıdır.
  Eksik pencereler, uygun ama yanıtsız kartlar ve kısmi gün tekrarları
  ayrıca gösterilir. 28 günün dolması kullanım veya kabul kanıtı değildir.
- 14 hedefli sentetik test, Dart formatı, Flutter statik analizi ve
  Git boşluk kontrolü geçti. Gerçek katılımcı verisi okunmadı.

## 2026-12-05 · 1.0.54 (54) TestFlight'a yüklendi (sınav içinde prova)

- Kullanıcı "ipa hazırla yükle" dedi. Kaynak `4e2a243`
  (`claude/mystifying-wescoff-ab5d28`, PR mennansevim/harmonia#1; main'e
  birleşmedi), sürüm 1.0.54+54. Dart define'lar (beta, Supabase URL /
  publishable key) ana checkout `Generated.xcconfig`'ten geçici JSON'a;
  dışa aktarma ayarları 1.0.53 ile aynı.
- `verify_ios_ipa.py` passed (imza, yetkiler, 25 gizlilik manifesti).
- `build/ios/ipa/Vocalart.ipa` 51116735 bayt, SHA-256
  `20602e80cc349d2a572b34dfac1ce020c9620ebd4dbe2eac711a07498bae6241`;
  kopyası ana checkout `build/ios/ipa-1.0.54+54/`.
- `xcodebuild -exportArchive` (`destination=upload`) 22:40'ta "Upload
  succeeded"; App Store Connect'te işleniyor.
- Sınır: cihazda denenmedi (kayıt saklama native kanalı, sınav planı ilk kez
  TestFlight'ta); App Privacy etiketleri ve site gizlilik metni cihazda ses
  saklamayı henüz anlatmıyor.

## 2026-12-05 — Sınav içinde prova: P2 öneri, P3 iki kayıt, P4 dersler, P5 plan

- P2: `koro/transition_drill.dart` → `TransitionNote`, `suggestTransition`,
  `transitionSuggestionEnabled = false`; sayfaya `suggested` ipucu.
  `MelodyEchoScreen._transitionNotes` hizalamayı yalnız `aligned` ve
  yeniden deneme yokken eşler.
- P3: `domain/kept_takes.dart` (`KeptTake`, `planKeep`, `KeptTakeStore`
  ChangeNotifier, `InMemoryKeptTakeStore`),
  `infrastructure/storage/file_kept_takes.dart` (destek klasörü, index +
  WAV, seri işlemler, yarım kayıt bırakmaz, id yol denetimi),
  `koro/kept_takes_view.dart` (`KeepTakeSheet`, `TwoTakesCard`).
  `TrainerScope.keptTakes`, `TrainerApp.keptTakes` (canlı seste dosya
  deposu). `TrainerAudio.playRecording`. Ezgi tekrarı: `again`,
  `echoContentVersion`, `_keepLink` (yalnız mikrofon kaynağı, sınavda yok).
  Ayarlar silme akışı kayıtları da siler.
- P4: `domain/phrase_lessons.dart`, `learn/phrase_lesson_screen.dart`,
  katalog girişi `lib_phrase_lessons`. Ezgi: `lessonMelodyId`,
  `drillFirst`, ders modunda seviye yok, "Derse dön". Alkış:
  `lessonRhythmId`. Nefes: `countsForToday` (dersde atla = false döner).
- P5: `domain/exam_plan.dart` (`ExamFocus`, `pickWeeklyExamFocus`,
  `weeklyExamFocus` haftalık sabit), `exam/exam_plan_view.dart`
  (`ExamFocusCard`, `showExamPlanSheet`, `MockExamAfterLinks`). Bugün'de
  kahraman kartın altına; Ayarlar hedef sayfasına bağlantı; deneme sonu.
- Testler: `transition_drill_test` (7), `kept_takes_test` (17),
  `phrase_lessons_test` (8), `exam_plan_test` (11), `melody_echo_test`
  ders/kayıt eklemeleri, veri silme kayıtları da siler, büyük yazı
  320×568 sonuç ekranı. `dart tool/quality_check.dart` temiz:
  2674 test + 10 skip. Tümü sahte arka uç/sentetik ses; cihaz yok.
- Gözden geçirme düzeltmeleri: kayıt klasörü yerel yedek dışı kanal
  (`getKeptTakesDirectory`, AppDelegate.swift + MainActivity.kt), geri
  dönüş yok; `EchoPlacement` + `onPlaced` ile deneme ezgisi provaya taşınır;
  ders 1'e "Tepe" turu eklendi (`returnStep` 4); ders 3 ezgi adımı metni
  zamanlama iddiasından arındırıldı; eylem sütunu kaydırılabilir.
- P0 ve ilk P2 bu çalışma kopyasında birleşik; commit yok.

## 2026-12-05 — Ezgi tekrarı: iki notalık geçiş provası

- Karar: bağımsız Şarkı Stüdyosu yok; dış öneriden yalnız “iki notayı
  çalış” sınav hazırlığı içinde, Ezgi tekrarının alıştırma rotasına girdi.
- `koro/transition_drill.dart`: `TransitionDrillSheet` komşu nota
  çiftlerini `ChoiceTile` satırları olarak sunar; seçim yavaş çalar.
  `transitionEchoSpec` iki notayı normal ya da `echoSlowFactor` hızında
  üretir. Ses, “Yavaş dinle” ile aynı oynatıcıda (`_slowAudio`) çalar;
  sayfa kapanması, ekrandan çıkış ve arka plan onu durdurur.
- Ölçüm yok: mikrofon oturumu açılmaz, geçmiş/XP/seviye/tekrar yazılmaz.
  `examMode`'da bağlantı gösterilmez. Çalışma yardımları tek `Wrap`
  satırına alındı; eylem sütunu kısaldı.
- 4 yeni test (spec, alıştırma/sınav görünürlüğü, kayıt yazılmaması ve
  ezgiye dönüş, sayfa kapanınca sesin durması). `dart tool/quality_check.dart`
  temiz: 2633 test + 10 skip. Gerçek cihaz ve öğrenci denemesi yapılmadı;
  testler sahte arka uçla.

## 2026-12-05 · Bugün kartı: plan süresi ve adım süresi ayrımı

- Sorun: `_TodayHero` çipi `store.sessionMinutes` değerini "Sıradaki
  çalışma · ~N dk" olarak yazıyordu. Toplam plan süresi, sıradaki adımın
  süresi gibi okunuyordu.
- `TodayStep` iki yeni alan aldı:
  - `startWith`: adım başına elle yazılmış TR/EN ifade. Türkçe ekler `short`
    alanından türetilmiyor.
  - `duration`: süre bilinmiyorsa null. Yalnız nefeste dolu, değeri
    `route.breathSeconds`.
- Biçimlendirme `stepDurationLabel`'da: saniyeler yuvarlanmıyor.
- Nefes satırının alt metni de aynı alandan üretiliyor.
- `todayPlanLabel` ve `todayNextLine` (home_shell) satırı gerçek sıradan
  kuruyor; `current`, düğmenin açtığı indeksle aynı.
- Paket adımının ifadesi imleçten seçiliyor, şu öncelikle: consolidation,
  spaced, review, check.
- Yeni anahtarlar: `today_plan_total`, `today_next_step`.
- Testler:
  - Yeni `today_plan_time_test.dart` (6 test): 10 dk plan / 2 dk nefes aynı
    ekranda, kısmi gün (süre yok, düğme dersi açar), 3 dk (nefessiz) gün,
    tamamlanmış gün (düğme kapalı), 320×640 ve 2.0 yazı ölçeği, EN.
  - `learning_package_test.dart`: pekiştirme günü ve aralıklı tekrar günü.
  - `trainer_route_test.dart`: eski çip metni güncellendi.
- `dart tool/quality_check.dart`: format/analyze temiz, 2616 test geçti,
  10 atlandı.
- Sınırlar:
  - Gerçek cihaz denemesi yok.
  - Tekrar kartı alt metnindeki kart başı 15 sn tahmini olduğu gibi kaldı.
  - Commit yok.

## 2026-12-05 · 1.0.53 (53) TestFlight'a yüklendi (RevenueCat + birleşme)

- RevenueCat commit'leri (37fb4ec, a0234cb) main'e cherry-pick edildi,
  `pubspec.lock` (purchases_flutter 12.1.0), sürüm 1.0.53+53; ardından
  kullanıcı talebiyle `feat/revenuecat-observer` (RANK-01, Seviye 6–17,
  kalıcı tekrar) main'e birleşti: `151badf`.
- `dart tool/quality_check.dart`: format/analyze temiz, 2609 test geçti +
  10 skip. (Cherry-pick aşamasındaki ilk koşuda `range_result_share_test`
  bir kez pumpAndSettle zaman aşımı verdi; bilinen kararsız test, tekrar
  koşu temiz.)
- IPA geçici worktree'de derlendi; dart define'lar (beta, Supabase URL /
  publishable key) önceki `Generated.xcconfig`'ten geçici JSON'a, sonra
  silindi. SPM RevenueCat'i ekledi (`Package.resolved` ikisi de).
- `verify_ios_ipa.py` ilk koşuda RevenueCat manifest'i yüzünden durdu
  (tracking domain anahtarı yok, PurchaseHistory topluyor). Kullanıcı kararıyla
  manifest yalnız kendi paket yolunda birebir kabul edildi; test eklendi
  (19 test geçti). Sonra doğrulama passed, 25 manifest.
- `build/ios/ipa/Vocalart.ipa` 51050683 bayt, SHA-256
  `fa933a37f8d74907592554cb80a5d1d75c279f48b1ed01f1b4ef7e9fb3bb6005`;
  kopyası ana checkout `build/ios/ipa-1.0.53+53/`.
- `xcodebuild -exportArchive` (`destination=upload`) 01:51'de "Upload
  succeeded"; App Store Connect'te işleniyor.
- Sınır: cihazda denenmedi; App Privacy etiketleri güncellenmedi; push yok.

## 2026-12-05 · Kalıcı tekrar ve seviye yıldızları

- Önce simülasyon (geçici klasörde, repoda değil). 4 profil × 300 sentetik
  öğrenci; ilerleme gerçek `PackageLedger` ve `programmeCursor` ile.
  Bulgu: program bitince günlük iş ~4 dk'ya iniyordu (yalnız meydan
  okuma). Kullanıcı "kalıcı tekrar + yıldız" ve "program sürerken de, günde
  en çok 1" seçeneklerini seçti.
- Simülasyon ikinci bir sorun gösterdi. Tekrar günün tek dersi
  sayıldığında, günde 1 tur yapan öğrenci 640 günde bitiremiyordu (S12'ye
  192 yerine 344. gün). "Tekrar + 1 yeni tur" ile 310 gün (tekrarsız 308,
  80 koşu). Kullanıcı bunu seçti. Mağazadaki son kural (aşağıda, geri
  dönmeyen işaret) ile yeniden koşu: 277 gün, 150 koşu.
  Simülasyon defteri: bitiş günü yeni durma kuralında yazılmıyordu
  (bitirmemiş görünüyordu); düzeltildi.
- `lib/trainer/domain/step_review.dart` (yeni):
  - Sabitler: `spacedIntervals` [14, 30, 60, 120], `spacedPerDayInProgramme`
    1, `spacedPerDayAfterProgramme` 3, `starLateDays` 30, `fillRestDays` 3,
    `weakWindow` 6.
  - `StepReviewState`: box, due, relearn, lastReview, lastClean, lapses.
  - `StepReviews`: `record`, `doneOn`, JSON.
  - Yardımcılar: `spacedEntryDay`, `nextSpacedStep`, `weakestStep`,
    `levelStars`, `programmeStars`, `addDays`.
- `learning_package.dart`:
  - `programmeCursor(..., reviews:)` isteğe bağlı; verilmezse imleç eskisi
    gibi.
  - `PackageCursor.spaced` (due/weakest) ve `programmeDone` eklendi.
  - `PackageLedger.roundsOn` eklendi.
  - 20 işaret kırpması (`_trim`): adımın ilk iki temiz gününün ilk temiz
    işaretleri korunur.
- `trainer_store.dart`:
  - `stepReviews` alanı; `stepReviews` anahtarıyla kaydet/oku (yoksa boş);
    sıfırlamada temizlenir.
  - `packageCursor` tekrarları geçiriyor; `recordPackagePractice` turu
    tekrar olarak işliyor.
  - `packageDoneToday`, program sürerken: günün tekrarı bekliyorsa
    (`nextSpacedStep`, imleç onu iki gün tekrarının arkasında gizlese
    bile) tamam değil; yoksa "bugünkü tur sayısı > sayılan tekrar".
  - Program bitince: günün 3 turu bitince ya da bugün bir kontrol (son
    seviye veya pekiştirme) bitince tamam.
  - İşaret gün içinde true'dan false'a dönmez; tur tur oynayan iki test
    var.
- `package_flow.dart`:
  - Kart: "Seviye n · tekrar", `spacedLine` metni, "Günün tekrarı k/3".
  - Program bitince yıldız satırı ve meydan okuma düğmesi; tekrar varken
    "kontrole geç" kısayolu gizli.
  - `LevelStars` Seviyeler listesinde ve program sonu ekranında.
  - Kartın seviye yolu merdiven imlecini okuyor.
- `home_shell.dart`: Bugün ders satırında "Tekrar: …", "aralıklı tekrar,
  sonra yeni adım", "günün tekrarı k/3" ve "Bugünkü tekrar tamam".
- `daily_challenge_view.dart` (`challengeTierOf`) ve `onboarding_flow.dart`
  (ders satırı): merdiven seviyesi.
- Testler:
  - `test/trainer/step_review_test.dart`: takvim, sayaç, JSON, yıldızlar,
    imleç sırası, program sonrası 3 tur, en zayıf adım dönüşü, 20 işaret
    kırpması.
  - `learning_package_test.dart`: kayıt/geri okuma, tekrar + 1 yeni tur,
    program sonrası 3 tur, kart ekranları; pekiştirme günü yol ve kademe
    regresyonu (eski kodda kırıldığı doğrulandı). Merdiveni okuyan 3 eski
    test `programmeCursor(ledgerOf)`'a geçirildi; uçtaki ekran testi önce
    günün 3 turunu yapıyor.
- `dart tool/quality_check.dart`: format, analyze, 2615 test geçti,
  10 atlandı.
- Sınırlar:
  - Cihaz denemesi yok; süreler sentetik.
  - Aralıklar ve tur sayısı taslak.
  - Hatırlatma metni değişmedi.
- Commit yok, push yok.

## 2026-12-04 · RANK-01 migration uzakta, bayrak varsayılan açık

- Uzak proje `vocalart-koro`: `supabase migration list` yalnız
  `20261204120000_rankings.sql` bekliyordu; `supabase db push --dry-run`
  yalnız onu listeledi; `supabase db push` "Applying migration
  20261204120000_rankings.sql... Finished". Uzak listede var.
  `supabase config push` çalıştırılmadı (auth ayarlarına dokunulmadı).
- Anon duman testi (publishable anahtar, PostgREST): `rank_me`,
  `rank_friend_list`, `rank_leave`, `rank_board`, `_rank_ready` → 42501
  "permission denied for function"; `rank_profiles`, `rank_scores`,
  `rank_weeks`, `rank_friends` → 42501. İlk denemede parametresiz
  fonksiyonlara `{"b":…}` gönderildiği için PGRST202 alındı; `{}` ile
  tekrarında hepsi 42501 — deploy hatası değil, test hatasıydı.
- `lib/application/ranking/ranking_backend.dart`:
  `bool.fromEnvironment('RANKINGS_SERVER', defaultValue: true)`; yorum
  güncellendi. `trainer_app.dart` kapısı aynı: backend yalnız
  `widget.store == null && OnlineConfig.enabled && rankingsServerEnabled`.
- `test/trainer/ranking_screens_test.dart`: bayrağın varsayılan açık
  olduğu ayrı test; "backend yok" widget testi artık bayrağa değil
  backend'siz denetleyiciye bakıyor.
- `dart tool/quality_check.dart`: format, analyze, 2591 test geçti,
  10 atlandı.
- Doğrulanmayan: pgTAP (yerelde Postgres/Supabase yok), giriş yapmış
  hesapla uçtan uca RPC akışı, cihaz. IPA üretilmedi/yüklenmedi; commit
  yok, push yok.

## 2026-12-04 · RANK-01 sıralama, günün meydan okuması, arkadaşlar

- `ListenChoiceController`: `answerMs` (soru başına) ve
  `totalAnswerMs`; süre ilk dinleme bitince başlar (uzun dizi sesi kısa
  aralığa göre cezalanmaz), tekrar dinleme sıfırlamaz, cevapla durur,
  süre dolunca limit. Ölçülmemiş turda süre yazılmaz.
- `lib/domain/ranking/`: `SeededRandom` (mulberry32, referans değer
  testli), `RankedAttempt` + `compareAttempts` (doğruluk çapraz çarpım,
  süre, zaman; yalnız geçerli touch sonucu), `exerciseBoard`,
  `daily_challenge.dart` (kademe, `challengeId` = `daily:YYYY-MM-DD:
  <kademe>:v1`, tohum tamsayıdan, `String.hashCode` yok).
  `MixedLevel` `kinds` ve `challengeId` aldı; S17 karma turunun RNG
  tüketimi değişmedi.
- `lib/application/ranking/`: `RankingBackend` arayüzü, `RankingController`
  (cihazda en iyi + günün ilk denemesi, 60 gün; çevrimdışı kuyruk yok;
  katılınca günün ilk denemesi sonradan gönderilir), hata kodları.
  `SupabaseRankingBackend` `rank_*` RPC'leri; `FileRankingPersistence`.
- Sunucu taslağı: `rank_profiles`, `rank_scores` (ex: en iyi, daily: ilk,
  ±1 gün penceresi, soru başına ≥300 ms), `rank_weeks` (bu/geçen hafta),
  `rank_friends` (karşılıklı). Tablolar doğrudan okunmaz; RPC'ler
  `security definer`, `account_consent_ok` ve katılım şartı, yalnız takma
  ad + skor döner. Yerelde Supabase imajı/Postgres sunucusu olmadığı için
  pgTAP çalıştırılmadı; uzak projeye uygulanmadı.
- UI: `RankResultCard` her dinleme turu sonunda (kapsam yoksa görünmez),
  `DailyChallengePage/Card` (Bugün + program sonu), `RankingScreen`
  (Gelişim sekmesi). `mixedChoiceScreen` paket akışından ayrıldı.
  `TrainerStore.recordChallengeRound` günü sayar (oturum başına bir kez).
- Paket kontrolü artık parça başına değil kontrol başına 1 oturum sayar;
  geçmiş içe aktarmanın bugünün XP'sine yazmadığı testli.
- Testler: `test/domain/ranking_test.dart`,
  `test/application/ranking_controller_test.dart`,
  `test/trainer/ranking_screens_test.dart`, cevap süresi testleri,
  Bugün kartı, günlük soruların sabit tarih altın testi (havuz değişirse
  sürüm artmalı), haftalık XP'nin her sıralı turda bildirilmesi.
- `rankingsServerEnabled` (`RANKINGS_SERVER`, varsayılan kapalı): uzak
  projede migration yokken istemci `rank_*` çağırmaz; bayrak kapalıyken
  katıl düğmesi olmadığı testli. quality_check: 2590 geçti, 10 atlandı.

## 2026-12-04 · Paket turları günün istatistiğine yazılıyor

- `TrainerStore._creditPackageRound`: `recordPackagePractice` (yalnız
  yeni deneme) ve `recordPackageCheck` (her parça) geçerli sonucun
  `total`/`correct` değerini günün `questions`/`correct` alanına,
  `sessions`'a ve `xp`'ye yazar; sayısı olmayan tur (ritim yankısı) 1
  soru, temizse doğru. `byTrainer`, `memory`, `stats`, düğümler değişmez.
- Eski test "erken geçilen kontrol XP vermez" beklentisi kullanıcı
  kararıyla (2026-12-04, "bağla") "XP = bugünkü XP" oldu.
- 4 yeni test (`learning_package_test.dart`); quality_check 2563 geçti.

## 2026-12-04 — Tekrar kartı pilotu kesintili silme

- Geri çekme önce kimliksiz işaret yazar, en son işareti siler. İşaret
  varken eski günlük hâlâ diskte olsa bile toplama, dışa aktarma ve
  yeniden katılım engellenir; Ayarlar'da silme yeniden denenebilir.
- İşaret yazıldıktan sonraki hatayı test geçici dizinde taklit eder.
  Bir iPhone algılandı, Android cihaz listesi boştu. Veri taşıyan
  kurulumun üzerine yükleme veya yedekten geri yükleme yapılmadı.
- 22 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti.

## 2026-12-04 · Seviye 16–17: süre sayacı ve karma tur

- `ListenChoiceRound.answerTime` (null = süresiz) ve `toResult(timedOut:)`.
  Controller sayacı ilk dinleme bitince başlatır; cevap, sonraki soru,
  yeniden başlatma ve kapanış durdurur. Süre dolunca çalan ses kesilir,
  soru geri bildirime geçer, cevap kapanır.
- `ScaleDegreeLevel`/`ScaleChoiceLevel.secondsPerItem`; outcome'lar
  `timedOut` alır: yalnız süreli seviyede ve cevapsız soruda izinli;
  `measured` = her soru cevaplandı ya da süresi doldu. Hedefte
  `secondsPerItem`, ölçümde `timedOut` sayısı.
- `mixed_round.dart`: `MixedLevel` (aralık/derece/dizi havuzları, 6 soru),
  `MixedRound` türleri `drawBalanced` ile dengeler, her türün soruları
  kendi üreticisinden; `MixedOutcome` seçenek indeksi tutar
  (`mixed-round-1`). `MixedMeasuredExercise` = `PerceptionCriterion.met`.
- `learning_package.dart`: `PackageSkill.mixed`, `PackageTaskKind.mixed`,
  Karma Prova l2 (Süreli) ve l3 (Karma işitme denemesi);
  `moreLevelsLater` kalktı; `programmeComplete`, bitiş metinleri.
  Ekranda `_AnswerClock` (dolu bekler, ses bitince akar) ve
  `listen_timeout` satırı.
- Testler: `test/domain/timed_mixed_round_test.dart`,
  `test/application/listen_choice_timer_test.dart`, paket testleri 17
  seviyeye. `dart tool/quality_check.dart`: 2557 geçti, 10 atlandı.
- Sınır: 15 sn tasarım belgesinden; gerçek öğrenci/cihaz denemesi yok.

## 2026-12-04 — Tekrar kartı pilotu izin ve yerel JSON ekranı

- Mobil debug + `REVIEW_PILOT_DEVICE_QA=true` olmadan bağlantı kurulmaz.
  Ayarlar ekranı ve olay kaydı aynı özel dizin adaptörünü kullanır.
- Katılım, JSON gösterimi ve izni geri çekip silme ayrı ayrı onaylanır.
  JSON yalnız ekranda seçilebilir; uygulama otomatik kopyalama, dosya
  yazma veya gönderme yapmaz. Süresi dolmuş günlük gösterilebilir ama
  yeni olay kabul etmez. Gerçek cihaz ve katılımcı verisi kullanılmadı.
- 29 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti.

## 2026-12-04 · Seviye 6–15 kodu ve K9 kontrol kapısı

- K9 (`learning_package.dart`): `levelCheckOpen` = kontrol daha önce
  geçildiyse ya da zorunlu adımların en az `min(2, n)` tanesi `mastered`.
  `PackageCursor.checkOpen` / `checkWaiting`; bekleme durumunda `step`
  null olmaz (null = bitti). Kahraman kartı, seviye listesi (kilit ikonu,
  dokunma kapalı) ve Bugün satırı kapıyı okuyor. Mağaza katmanı kontrol
  kaydını hâlâ kabul ediyor; kapı arayüzde. Pekiştirme (`.firm`) kapısız.
- `step_size.dart`: +P8, m6, M6, m7, M7, A4; `StepDirection`
  (up/down/mixed), `StepRegister` (middle/low/high/lowAndHigh/all).
  PKG-02 seviyeleri `'direction': 'up'` yazmaya ve aynı tohumla aynı
  soruları üretmeye devam ediyor (testli). Kısa turda yeni aralık hep
  soruluyor (`balanced_draw.dart`).
- Yeni alan dosyaları: `scale_degree.dart`, `scale_choice.dart`,
  `melodic_dictation.dart` (LCS hizalama, tasarım belgesi örneği testli),
  `rhythm_dictation.dart` (sürekli tonlu ölçü + 4 tık sayım; ikilik ile
  dörtlük+sus ayrı duyulur). Hepsi `PerceptionCriterion.met` (total−1).
- Ekranlar: derece ve dizi `ListenChoiceScreen` ile;
  `lib/trainer/learn/dictation_pages.dart` ezgi ve ritim diktesi.
- Paket verisi Seviye 6–15; S16–17 süre sayacı ve karma tur gerektirdiği
  için yazılmadı (`mixed-rehearsal` `moreLevelsLater`).
- Testler: `test/domain/seviye_6_17_perception_test.dart`,
  `test/trainer/package_seviye_6_17_test.dart`,
  `test/trainer/dictation_pages_test.dart`; K9 testleri
  `package_mastery_test.dart`; S6–S15 her zorunlu adımın mağaza yolundan
  geçtiği ve sonuçların JSON gidiş-dönüşü `learning_package_test.dart`.
  Eski testlerdeki tek günlük kontrol yolları
  iki günlük işaretle güncellendi; seviye sayısı 5→15.
- `dart tool/quality_check.dart`: format, analyze temiz; 2541 test geçti.
- Sınırlar: sesler sentetik sinüs; cihazda ve kulakla denenmedi; eğitimci
  incelemesi yok; kayıtlı akor görevleri başlamadı. Yerel commit,
  push yok.

## 2026-12-04 · Seviye 6–17 araştırma ve tasarım belgesi (kod yok)

- Belge: `docs/product/SEVIYE_6_17_ARASTIRMA_TASARIM_2026-12-04.md`;
  mockup: `design-exports/dikte-ekranlari-2026-12-04/index.html`.
- Kod incelemesi: `interval_identification` derece turu Do→X ezgisel
  aralık çalıyor, cevaplarda 1 yok; `step_size` yalnız çıkan
  (`'direction': 'up'` sabit); `dictationMarks` konuma göre işaretliyor;
  ritim diktesi havuzu 2 basamak veriyor; Seviye 3–5'te dikte adımı yok.
- Web araştırması: Auralia, EarMaster, GoodEar, Complete Ear Trainer,
  Perfect Ear, Teoria, Tenuto, Melodics, Yousician, eğitim kaynakları.
  EarMaster özellik sayfası 404, ToneDear TLS, iki ders kitabı 403;
  geçme eşikleri ve FET derece sırası doğrulanamadı.
- Test çalıştırılmadı (kod değişmedi). Commit yok.

## 2026-12-04 · 1.0.52 (52) TestFlight'a yüklendi (seviye işi dahil)

- Kaynak `8b6440a`: iki gün kuralı, 7 günlük pekiştirme, Seviye 4–5,
  tekrar kartı pilot bağlantısı ve `goal_onboarding_test` düzeltmesi
  (onboarding planı artık "Seviye 1 · Yön ve vuruş" yazıyor). Tam test
  takımı geçti (2491).
- IPA geçici worktree'de derlendi; dart define'lar (beta kanalı, Supabase
  URL/publishable key) geçici JSON'dan, sonra silindi.
- SHA-256 `d10443cfbd9b10e962811fbcc407e3173616f03f5d397a12df43c8cdce7cbb03`
  (44609472 bayt), `verify_ios_ipa.py` passed; kopyası
  `build/ios/ipa-1.0.52+52/`.
- `xcodebuild -exportArchive` (`destination=upload`) 11:51'de "Upload
  succeeded"; App Store Connect'te işleniyor.
- Sınır: cihazda kurulup denenmedi; dış test incelemesi gönderilmedi.

## 2026-12-04 — Tekrar kartı pilotu ilk ders sunumu

- Yalnız yeni olarak işaretli ders öğesinin kullanıcı tarafından açıkça
  başlatılan demosu, oynatıcı tamamlandığında ilk sunum adayıdır. Zaman
  başlatmadan alınır; izin öncesi istek sonradan yazılmaz. Önceden
  yanıtlanmış, yinelenen, kesilen ve sessiz önizleme olayları dışarıda.
- İlk sunum ve sonraki tekrar aynı kart kodunu kullanır. Uygulama pilot
  bağlantısını hâlâ varsayılan olarak oluşturmuyor; gerçek cihaz veya
  katılımcı doğrulaması yok.
- 30 hedefli test (oynatıcı taklitli), Dart formatı, Flutter statik
  analizi ve Git boşluk kontrolü geçti.

## 2026-12-04 · İki gün kuralı, pekiştirme kontrolü, Seviye 4–5

- Kullanıcı: "Seviyeler çok hızlı geçiyor; öğrenci aylarca kullanmalı."
  Kararlar: iki gün kuralı kodlansın; yeni aralık görevlerinde taslak ölçüt
  6'da 5; iş ayrı worktree'de (`../vocalart-seviyeler`, dal
  `seviye-icerigi`), çünkü ana checkout'ta paket dosyaları başka bir
  oturumda düzenleniyordu.
- `PackageLedger`: `cleanDays`, `mastered` (iki ayrı günde temiz),
  `reviewDue`, `passedOn`. `passed` aynı kaldı (öğrenildi = sonraki adıma
  geçmeye yeter).
- `PackageCursor.of(today:)`: sıra kontrol sonrası tekrar → vadesi gelen
  pekiştirme → dünden kalan tekrar (`dueReview`) → yeni adım → kontrol.
  `today` verilmezse eski davranış. `TrainerStore.packageCursor` bugünü
  verir.
- Pekiştirme: `consolidationOf(level)` kontrolün aynı bölümleri,
  kimlik `<check>.firm`; geçilen kontrolden `consolidationDays = 7` gün
  sonra (tekrar kartı pilotunun 168 saati). Geçince "Seviye N pekişti";
  kalınırsa bölümün çalışması önce, yeniden deneme ertesi gün. Seviyenin
  geçilmiş olmasını değiştirmez. `programmeCursor` önce paketlerdeki vadesi
  gelen pekiştirmeye bakar.
- `programmeCursor` merdivende geri düşmüyordu ama paket içinde ilk
  geçilmemiş seviyeye dönüyordu (çok seviyeli pakette görünür oldu);
  `PackageCursor.of(skip:)` ile düzeltildi.
- Aralık seçimi: `StepSize` küçük/büyük 3'lü, tam 4'lü, tam 5'li ile
  genişledi; `StepSizeLevel.items` (6) ve `newSteps` (yalnız yeni
  aralıkların puansız örnekleri). Ortak ölçüt "toplam−1" olduğu için 6'da 5.
  Seviye 3 (4'te 3) değişmedi.
- Seviye 4 Üçlüler: 3'lüler, vuruş arasına düşen giriş, on bir vuruş
  (kontrolde yok); kontrol 3'lüler + senkop. Seviye 5 Beşli ve dörtlü: tam
  5'li, tam 4'lü (altı aralık), on iki vuruş; kontrol altı aralık + on iki
  vuruş. Dikte adımları yeni görev türü beklediği için yok.
- Arayüz: hero "Bugünün tekrarı" ve pekiştirme metni; tekrar sırasında
  "biliyorum, kontrole geç" gizli; seviye listesinde "Öğrenildi"/"Bitti";
  6 seçenekli aralık ekranı.
- Testler: `package_mastery_test.dart` (13), `package_intervals_test.dart`
  (5), `learning_package_test.dart` seviye sayısı varsayımları bilerek
  güncellendi + 6 soruluk ekran testi.
- Sınır: cihazda ve gerçek sesle denenmedi; içerik ve ölçüt taslak,
  eğitimci incelemesi yok; `goal_onboarding_test` "a beginner starts Müziğe
  Başlangıç" ana checkout'ta da düşüyor (başka oturumun yarım işi).

## 2026-12-04 — Tekrar ve kapı olayları için isteğe bağlı pilot bağlantısı

- Tekrar ekranı ilk cevap yolunu işaretler; yalnız mevcut kart hafızası
  varsa önceki ve sonraki yarı ömür pilot hedefe iletilir. Ölçülmüş kapı
  sayıları mevcut pekişme kararıyla iletilir. Veri silme, bağlı pilot
  dosyasını da kaldırır; hata varsa silme tamamlanmış sayılmaz.
- Normal uygulama pilot hedefini oluşturmuyor. İlk gösterim geçmişten
  türetilmedi; izin/dışa aktarma ekranı ve bu gerçek olay bağlantısı açık.
- 44 hedefli test, format, statik analiz ve Git boşluk kontrolü geçti.
  Entegrasyon testleri sentetik olayları geçici dizine yazdı.

## 2026-12-04 · Tek seviye merdiveni

- Kullanıcı: "Seviye 2'yi geçtim, 1'e döndü; seviyeler sürekli artsın."
  Sebep: her paket kendi seviyelerini 1'den sayıyordu (Adımlar ve
  Atlamalar "Seviye 1"); ayrıca yarım paket "Paket tamamlandı" diyordu.
- `PackageLevel.number` artık program boyunca sürekli (paketler sırayla
  kurulurken başlangıç numarası verilir); kontrol başlıkları numaradan
  üretilir. `programmeLevels`, `packageOfLevel`, `programmeCursor`,
  `comingLevelNumber` eklendi. `programmeCursor` geçilen en yüksek
  kontrolün bir üstünü seçer (geri düşmez); `TrainerStore.activePackage`
  ve `packageCursor` bunu okur, paket bitince sonraki paket kendiliğinden
  açılır. `startNextPackage` ve paket sonu "başla" düğmesi kaldırıldı.
- Ekranlar: seviye yolu programdan en çok 5 durak + "hazırlanıyor"
  durağı gösterir; Seviyeler listesi tüm paketleri tek listede gösterir;
  kart/Bugün "Seviye N · başlık" der; son açık seviye geçilince
  "Seviye 4 hazırlanıyor". Ledger kimlikleri değişmedi.
- Testler bilerek güncellendi (+4 yeni: sürekli numara, 2→3 geçiş, bitiş,
  geri düşmeme). `dart tool/quality_check.dart`: 2467 geçti, 10 atlandı.
- Sınır: cihazda denenmedi. Seviye 4+ içeriği yazılmadı: aralık/derece
  görev türleri ve ölçütleri karar bekliyor (PAKET_PROGRAMI).

## 2026-12-04 · Dinle-seç ekranı: kayma ve örnek satırı

- Cevaptan sonra "Doğrusu: …" (title, bazen iki satır) durum satırını
  büyütüp disk/şekil/cevapları kaydırıyordu. Durum satırı artık en uzun
  "Doğrusu: <seçenek>" metninin görünmez kopyasıyla sabit yükseklik ayırıyor.
- İlk sorudaki dört "Örnek: …" hapı cevap kartlarını tekrar edip ekranı
  taşırıyordu. Örnekler tek satır, eşit genişlikli kutulara indi: şekil
  örnekleri yalnız glif + oynat işareti, diğerleri kısa metin; tam etiket
  erişilebilirlik etiketinde. Test semantics etiketine göre güncellendi.
- `flutter analyze` temiz, tam `flutter test` geçti. Sınır: cihazda
  görsel olarak doğrulanmadı.

## 2026-12-04 · 1.0.51 (51) TestFlight'a yüklendi (PKG-03 dahil)

- Kullanıcı "main'e merge et, ipa oluştur" ve "TestFlight'a yükle" dedi.
  `uygulama-paketi-orbs` main'e ileri sarıldı (`040c000`, push yok).
  IPA `040c000` üzerinden geçici worktree'de derlendi; dart define'lar
  (beta kanalı, Supabase URL/publishable key) geçici JSON'dan, sonra silindi.
- SHA-256 `173c169ef0afb724aa65d1180a825bba64df332d4993c48a8ce2568f43f3b6cf`
  (44601162 bayt), `verify_ios_ipa.py` passed; kopyası
  `build/ios/ipa-1.0.51+51/`.
- `xcodebuild -exportArchive` (`destination=upload`) 01:13'te "Upload
  succeeded"; App Store Connect'te işleniyor.
- Sınır: cihazda kurulup denenmedi; dış test incelemesi gönderilmedi; push yok.

## 2026-12-04 — Tekrar kartı pilotu çevrimdışı özet

- Yerel CLI tek katılımcı JSON v1'i doğrular. ≥168 saat sonrası ilk yanıt,
  uygun ama yanıtsız ve henüz uygun olmayan kartlar ayrı. Kayıtlı günlük
  yük, son gözlenen yarı ömürler, yanlış yanıtta azalma ve kapı denemeleri
  raporlanır; katılımcı, kart ve kapı kodları çıktıya girmez.
- Uygulama akışına dokunulmadı; veri toplanmadı ve gerçek öğretim kabulü
  verilmedi.
- 14 hedefli test, sentetik CLI denemesi, Dart formatı, Flutter statik
  analizi ve Git boşluk kontrolü geçti.

## 2026-12-04 · PKG-03: paket herkesin günlük dersi

- Kullanıcı ekranda seviyeler yerine normal ses eğitimi adımını gördü;
  neden kuraldı: paket yalnız "yeni başlayan" hedefli ve dersi olmayan
  kullanıcıya otomatik geliyordu. Kullanıcı "herkese gelsin" dedi.
- `TrainerStore.activePackage` seçim yoksa her zaman Müziğe Başlangıç;
  `packageInToday` = aktif paket + rotada ders günü. `packageOfferDue`,
  `offersPackageStart` ve ana ekrandaki teklif kartı kaldırıldı; Egzersizler
  başlangıç kartı yalnız paketten çıkana görünür.
- Testler: paket dışı akışları sınayan testlerin deposu varsayılan olarak
  "paketi bırakmış" (`memoryStore`); paket davranışı `packageStore` ile.
  `dart tool/quality_check.dart` geçti (2464 test).
- Sınır: cihazda denenmedi; paketi daha önce bırakmış kayıt `none` olarak
  kalır (otomatik geri gelmez).

## 2026-12-04 · 1.0.50 (50) TestFlight'ta (PKG-02 pilotu dahil)

- Kullanıcı "IPA oluştur ve TestFlight'a yükle" dedi. Kaynak `f733d3e`,
  sürüm 1.0.50+50 (`fd1c3e5`); geçici worktree'de derlendi. SHA-256
  `45e86d9502f7ed12396df34b33f5738a0bd7cd261e6f3e8dba7600f79253d9c3`
  (44595389 bayt), `verify_ios_ipa.py` passed; kopyası
  `build/ios/ipa-1.0.50+50/`.
- `xcodebuild -exportArchive` (`destination=upload`) 21:53'te "Upload
  succeeded". TestFlight: Version 1.0.50 / build 50, "Ready to Submit",
  dahili grup (IN).
- Sınır: cihazda kurulup denenmedi; dış test incelemesi gönderilmedi.

## 2026-12-03 · PKG-02 pilot: P1 → P2 Seviye 1 kodda

- Kullanıcı "Evet, koda geçir" dedi. Yeni algı alıştırması
  `lib/domain/perception/step_size.dart` (`draft-step-size-12`): iki ses,
  ikincisi yukarıda; öğrenci "tam ses mi, yarım ses mi?" seçer. Turda her
  adım eşit sayıda, başlangıç notası soruya göre değişir (La3–Sol4); yalnız
  puansız örnekler Do'dan başlar (Do–Re♭, Do–Re). Sonuç `Skill.interval`,
  analizör `step-size-1`; `StepSizeMeasuredExercise` ortak ölçütü kullanır
  (paket turunda 4'te 3), serbest pratik kataloğuna girmez.
- `PackageTaskKind.stepSize`, `PackageSkill.interval`, isteğe bağlı adım
  (`PackageStep.optional`; imleç beklemez, `PackageLevel.required`),
  `LearningPackage.startLabel` / `moreLevelsLater`, `nextPackageAfter`.
- "Adımlar ve Atlamalar" (`steps-leaps`, ücretsiz) yalnız Seviye 1: isteğe
  bağlı 50 cent ısınma, tam ses / yarım ses, 10 vuruşluk ritim; kontrol =
  tam ses / yarım ses + 10 vuruş. Ezgi diktesi kendi görev türü olmadığı
  için bu dilimde yok (programdaki S1.4).
- P1 bitince: Egzersizler kartının ana düğmesi ve paket sonu ekranı "Tam ses
  ve yarım sese başla" (paketi seçer, ilk adımı açar); "Paket sonunu gör"
  ve "Müziğe Başlangıç paketini tekrar et" kalır. Bugün'deki bitmiş paket
  satırı artık paket sonunu açar. P2 Seviye 1 bitince "Seviye 1 tamamlandı",
  paket tamamlandı denmez.
- Testler: 7 yeni (içerik, imleç, tur dengesi/başlangıç notası/örnekler,
  4'te 3 ölçütü ve geçersiz tur, P1 → P2 ekran akışı, pilot sonu); paket
  sonu testi yeni düğmeye göre güncellendi. `dart tool/quality_check.dart`:
  biçim ve analiz temiz, 2461 test geçti, 10 atlandı.
- Sınır: cihazda ve öğrenciyle denenmedi; 4'te 3 ölçütü aralık için
  kullanıcı/eğitimci kararı bekliyor; P2'nin kalıcı ücretsiz erişimi açık.
  Commit yok.

## 2026-12-03 · PKG-02 inceleme önerileri programa işlendi

- Kullanıcı "Evet, işle" dedi. Değişiklikler tek veri kaynağında
  (`build_program.py`); belge, `program.json` ve `index.html` yeniden üretildi.
- P2: S1 aynı başlangıç notasından Do–Re♭ / Do–Re ile açılır (sabit kök modu
  kodda doğrulanmadı); 50 cent isteğe bağlı ısınma, kontrole girmez. Dikte
  her yerde "klavyeden sıralama" pratiği, kontrole girmez.
- P3: derece dili (1-3-5, ton her soruda değişir; `quiz.dart` `_questionKey`).
- P4/P5 akor adımları: yeni akor önce aynı kökte karşılaştırılır (yeni geliştirme).
- P5 S3 "Minör renk": iki minör yürüyüş + ø7/°7; dereceler ve 9 dizi pes/tiz
  bölgede tekrar. Melodik minör, blues ve ♭6/♭2 zorunlu yoldan ek pratiğe
  taşındı; P6 havuzları 9 dizi / 10 derece.
- P6 "Karma Prova" (id `mixed-rehearsal`): S3 "Karma işitme denemesi", ilk
  karma tur süresiz, sonra 15 sn; süreli adımlara "sayaç ses bitince başlar"
  notu (bugün `quiz_view.dart` sesle birlikte başlatıyor). Birleşik ritim
  satırları tek desene indi (`master-11`, `master-13`, `master-16`). "Kaç
  ses?" zorunlu sıradan çıktı, söyleme şeridinde kayıt bekliyor.
- P1 → P2 pilotu belgede ve ekranda: bitiş düğmesi "Tam ses ve yarım sese
  başla", P1'i tekrar etme seçeneği.
- Betiğe yeni kontroller: isteğe bağlı/dikte adımı kontrolde olamaz, yeni öğe
  tanıtan seviyenin kontrolü bir yeni öğe adımı içerir, adım başına tek ritim
  deseni, seviyede en fazla üç havuz büyür. Hatalı veriyle denendi, yakalıyor.
  Sonuç: 70 adım, 70 farklı imza, 23/70 bugün oynatılabilir (artık hepsi tek
  alıştırma kimliği); kontroller geçti. Ekran tarayıcıda açıldı, konsol hatası yok.
- Sınır: uygulama kodu değişmedi; eğitimci onayı, geçme ölçütü ve P2 erişim
  kararı açık.

## 2026-12-03 · PKG-02 paket incelemesi ve pilot önerisi

Ürün incelemesi. Aşağıdaki öneriler müfredat, erişim ve geçme kuralı için
karar taslağıdır.

- **P1.** Son kontrolden sonra P2'nin ilk oynanabilir seviyesine doğrudan
  giriş öner. Öğrenci isterse P1'i tekrar açabilsin. Bugün ve Egzersizler
  aynı paket ve adımdan devam etsin. Mevcut bitiş ekranında seviye tekrarı
  ve serbest pratik var.
- **P2.** İlk oturumu aynı başlangıç notasından iki örnekle (Do–Re♭ ve
  Do–Re) aç. 50 centlik yön sorusunu isteğe bağlı ısınmaya al. Üç kontrol
  de aralık ve ritim üzerine. Dikte için ilk pilotta “duyduğun ezginin
  notalarını klavyeden sırala” çalışma hedefini kullan. Dikteyi yeterlik
  olarak sunmak için önce son kontrolde yerini ve ölçütünü belirle.
- **P3.** Kadans sorusunda ton değiştiğinden “Do–Mi–Sol” hedefini “1., 3.
  ve 5. dereceyi duy” olarak anlat. Örneğin Sol majörde beklenen üç ses
  Sol–Si–Re. Bu ayrım P2'nin sabit Do'dan başlayan diktesinden geçerken önemli.
- **P4–P5.** P4'te altılı/yedili aralık, akor ve diziler için, P5'te yürüyüş,
  mod ve kromatik dereceler için önce o seviyenin hedef seslerini karşılaştır.
  Önceki öğeleri kısa bir karma turda yeniden sor. P5'in son seviyesindeki
  dört ayrı havuz genişlemesinin bir kısmını bu tekrara ayır. Kontrolde
  hedeflenen yeni öğenin gerçekten sorulduğunu doğrula.
- **P6.** İlk karma turu süresiz tanıt. Süreli turda sayacı ses bittikten
  sonra başlat. Kayıt bekleyen 2/3/4 sesi zorunlu sıradan çıkar. Hazır piyano
  kayıtları geldiğinde söyleme şeridinde öğrenci sesleri alttan üste tek tek
  tekrar eder. Kuruma özgü format doğrulanana kadar “karma işitme denemesi”
  adını kullan.
- **Uygulanabilirlik.** Üretici betiğinin salt okunur kontrolü 6 paket, 17
  seviye ve 70 benzersiz çalışma satırı saydı. 23 satırı yalnız türüne göre
  hazır sayıyor. Paket yürütücüsü tek kimlik alırken P6'daki iki satır
  `ladder-rhythm-master-12/13` ve `ladder-rhythm-master-14/15/16` kullanıyor.
  Böylece 10 adım P1'de, 11 ek satır mevcut tekil içerikle eşleşiyor.
  P6 için birer gerçek desen seçilmeli veya çok desenli görevin tamamlama
  kuralı tanımlanmalı.
- **Pilot.** İlk dilim için P2 S1'i ücretsiz deneme önerisiyle ele al.
  Mevcut dinleme ve ritim ölçütlerini koru. Yeni türlerde geçme ve
  Ücretsiz/Premium sınırı ayrı kararlar. Pilot sırasında P1'den devam etmeyi
  bulanları, ilk aralık sorusunda isteneni anlayanları ve oturum süresini
  gözle. Öğrenmeyi sonraki oturumda yeni ses örnekleriyle ayrıca incele.
- **Yerel kontrol.** `dart tool/quality_check.dart` ile 694 dosyanın biçimi
  ve statik analiz temiz, 2455 test geçti, 10 test atlandı. Bu incelemede
  uygulama kodu değişmedi. Öğrenci pilotu ve eğitimci incelemesi açık.

## 2026-12-03 · PKG-02 taslağı: 6 paket, 17 seviye programı

- Kullanıcı "Paket tamamlandı" kartından sonra açılacak paket olmadığını
  sordu; kodda tek paket var (Müziğe Başlangıç, 2 seviye). Profesyonel,
  kademeli bir program istendi.
- Tek veri kaynağı: `design-exports/paket-programi-2026-12-03/build_program.py`.
  Aynı tablodan `program.json`, `index.html` içine gömülü veri ve
  `docs/product/PAKET_PROGRAMI_2026-12-03.md` üretiliyor.
- P1 kodla birebir aynı (id'ler, adımlar ve kontrol bölümleri
  `learning_package.dart` ile karşılaştırıldı). P2 Adımlar ve Atlamalar,
  P3 Tonal Merkez, P4 Renkler, P5 Yürüyüşler ve Modlar, P6 Sınav Provası:
  her biri 3 seviye, seviye başına 4 adım + 2 bölümlü kontrol.
- Mekanik kontrol (betikte): 70 adım, 70 farklı (tür, içerik) imzası;
  her yeni öğe bir kez tanıtılıyor; aralık/derece/akor/dizi/yürüyüş
  havuzları hiç küçülmüyor; kontrollerde kapalı veya iki eksenli adım yok.
  Geçti.
- Bugün paket adımı olarak oynatılabilen 23/70. Diğerleri için yeni
  `PackageTaskKind` türleri (aralık, derece, akor, dizi, yürüyüş, ezgi ve
  ritim diktesi) ve geçme ölçütü kararı gerekli. "Kaç ses?" kayıt bekliyor,
  kapalı. Söyleme adımları isteğe bağlı şerit, kontrole girmez.
- Bulgu: beceri yolundaki "Birlikte çalınan" aralık dersi
  `IntervalDirection.mixed` kullanıyor (rastgele yukarı/aşağı); armonik
  değil.
- Ekran tasarımı Envato kitlerinin önizlemelerinden uyarlandı (indirme yok):
  program listesi, kıvrımlı seviye yolu, seviye adımları, paket bitti →
  sıradaki açıldı. Açık/koyu temada tarayıcıda kontrol edildi; konsol hatası
  yok.
- Sınır: geliştirici taslağı; eğitimci onayı, Ücretsiz/Premium kararı ve
  kod yok.

## 2026-12-03 · 1.0.49 (49) TestFlight'ta

- Kullanıcı "Evet, yükle" dedi. 48 numarası App Store Connect'te daha önce
  kullanılmıştı (yükleme reddedildi); sürüm 1.0.49+49 (`3aa9f20`). IPA,
  Codex'in commit'lenmemiş pilot depolama değişiklikleri karışmasın diye
  `e15e7b6` üzerinden geçici worktree'de derlendi. SHA-256
  `e36090ab82e307944837b5369b8170601386df81a1245a66d2996a7b3ea96a11`,
  `verify_ios_ipa.py` passed; kopyası `build/ios/ipa-1.0.49+49/`.
- `xcodebuild -exportArchive` (`destination=upload`) 20:15'te "Upload
  succeeded". App Store Connect TestFlight: Version 1.0.49 / build 49,
  durum "Ready to Submit", dahili grup (IN) atanmış, 1 davet.
- Sınır: cihazda kurulup denenmedi; dış test incelemesi gönderilmedi.

## 2026-12-03 — Tekrar kartı pilotu için özel mobil dizin

- Android pilot alt dizinini `noBackupFilesDir` altında oluşturur. iOS
  uygulama desteği altında yalnız pilot dizinini işaretler ve değeri
  kontrol eder. Başarısızlıkta Dart başka bir dizine yazmaz.
- İzin/olay/silme ve dışa aktarma akışı uygulamaya bağlanmadı. Cihaz
  yedekleme/geri yükleme kontrolü ve gerçek pilot henüz yok.
- 31 hedefli Flutter testi (platform kanalı taklitli), Dart formatı,
  statik analiz ve Git boşluk kontrolü geçti. Swift dosyası ayrıştırıldı;
  dizin yordamı iOS simülatör SDK'sıyla tür denetiminden geçti. Android
  `:app:compileDebugKotlin` geçti. Tam iOS derlemesi ve cihaz denemesi
  yapılmadı.

## 2026-12-03 · IPA 1.0.48+48 (yankı halkalı dinleme diski)

- Kaynak `92dcb3d`. Sürüm 1.0.47+47 → 1.0.48+48 (1.0.47 yalnız yerelde
  derlenmişti, yüklenmedi; `build/ios/ipa-1.0.47+47/` altında).
- Dart define'ları (beta kanalı, SUPABASE_URL, publishable key) önceki
  `Generated.xcconfig`'ten geçici JSON'a alındı, derleme sonrası silindi;
  ExportOptions 1.0.47'den.
- `build/ios/ipa/Vocalart.ipa` 44589326 bayt, SHA-256
  `9152c90a2c394edd3b7555a8474942333dac60f71b36bed9d5777ceff05e8cf2`.
  `verify_ios_ipa.py` passed (Apple Distribution, profil 2027-09-25'e kadar,
  24 privacy manifest, minimumOS 15.0).
- Sınır: upload/TestFlight yapılmadı, fiziksel cihazda denenmedi.

## 2026-12-03 — DESIGN-25: ListenDisc “yankı halkaları” uygulandı

- Kullanıcı `play-tusu-2026-12-03` seçenek 04'ü seçti. `lib/trainer/quiz/listen_disc.dart`:
  cam kabarcık, cam küre ve ışık boyacısı kaldırıldı; 108 pt düz renkli disk
  (gölge, ikon play → ses çizgileri → tik). Çalarken `_EchoPainter` üç halkayı
  1800 ms döngüde 1.0 → 1.72× büyütüp söndürür. İlk dokunuştan önce halo 3
  nefes alır ve durur (sonsuz döngü yok). Çalma uzunluğuyla dolan halka
  kaldırıldı; `playLength` parametresi çağıranlar için duruyor ama okunmuyor.
  Süreli soruda 4 pt süre halkası, doğru cevapta yeşil kapanış, pop ve
  kıvılcım aynı. Azaltılmış harekette halo/halka çizilmez. Kutu 164 pt
  kaldı; yerleşim kaymaz.
- `test/trainer/yes_no_disc_test.dart`: süresiz soruda halka yok, çalarken
  halkalar var/bitince yok, nefes kendiliğinden durur testleri.

## 2026-12-03 — Dinleme ekranı: Apple sadeliğinde 10 düzen (yalnız HTML)

- `design-exports/dinleme-sade-2026-12-03/index.html`: play efekti zorunlu
  değil; iOS başlık düzeni (sola yaslı büyük başlık, ince ilerleme) ve beyaz
  hücre seçeneklerle: yalnız dalga simgesi, halka içinde hoparlör, renkli
  kapsül, dinamik ada, etkinlik halkası, gruplu liste, büyük yazı, halka
  içinde nabız, Sesli Notlar araç çubuğu, Kontrol Merkezi kutusu + bildirim.
- Apple'a benzeyen öğeler (ada, Kontrol Merkezi) uygulama içi çizimdir;
  sistem API'si değildir. Flutter kodu değişmedi; seçim bekleniyor.

## 2026-12-03 — Söyle kartı: tek halka buton

- Kullanıcı isteği: Dinle/Bekle/Söyle adımları ve buton tek butonda; Voice
  Recorder kitindeki zamanlayıcı halkası; bildirimler halkanın ortasında.
- `pitch_sing_card.dart`: `_Hero`, `_Disc`, `SingStepper` yerine `SingRing`
  (beyaz disk, ince iz, renk→mercan gradyan yay, 4 adım noktası; parıltı
  yalnız mikrofon dinlerken giriş seviyesiyle büyür) ve `SingRingAction`
  (`forState`: Durdur / Ortamı ölç / Dinle ve söyle / Tekrar dene). Ortada
  ikon, hedef nota, durum metni (canlı bölge semantiği) ve eylem hapı.
  Kutlamada ortadaki ikon tik rozetine döner; ölçüm/skor/oturum aynı.
- `lesson_flow.dart` ve `sing_note_station_screen.dart` aynı eylemi kullanır;
  test anahtarları (`sing_start`, `sing_calibrate`, `sing_cancel`,
  `sing_step_N_current`, `sing_orb`, `sing_done_badge`, `sing_target`) korundu.
- Önizleme PNG'leri: `design-exports/halka-buton-2026-12-03/` (test
  çiziminde gölge bulanıklığı görünmez).
- `dart tool/quality_check.dart`: format, analyze ve 2451 test geçti.
  Cihaz denemesi ve kullanıcı kabulü yok.

## 2026-12-03 — Dinleme ekranı: 10 yeni düzen, tam ekran (yalnız HTML)

- Kullanıcı isteği: tuş play olmak zorunda değil; Envato UX kalıplarıyla 10
  yeni seçenek, hepsi ekranın içinde. `design-exports/dinleme-ekrani-2026-12-03/`:
  ses kartı, alt dock, kayan zaman çizgisi, kadran, dalga yayı, nota
  boncukları, bölüm kartı (seçenekler çizili eğri), mini oynatıcı, maskot
  dinletir, önce dinle sonra seç (alttan sayfa). Kaynak kitler sayfada
  yazılı (Language Learning, müzik quiz, Voice Recorder, Podcast, Music App);
  yalnız önizlemelere bakıldı, indirme yok. Maskot görselleri `img/` altına
  kopyalandı (uygulamanın kendi varlıkları).
- Önceki 12 tuş sayfasına “Hepsi ekranda” görünümü eklendi (`?ekran=1`).
- Flutter kodu değişmedi; seçim bekleniyor.

## 2026-12-03 — Dinle tuşu (ListenDisc) için 12 seçenek (yalnız HTML)

- `design-exports/play-tusu-2026-12-03/index.html`: mevcut cam küre + 11
  alternatif (sade: düz mavi, beyaz halka, yumuşak kare, kapsül + dalga,
  basık tuş, nokta halkası; animasyonlu: yankı halkaları, dalga halkası,
  dolan su, plak, nefes alan küre). Her biri bekliyor / çalıyor / doğru
  durumunda; açık/koyu tema; telefonda “Seviye 2 kontrolü” ekranında dene.
- Envato hesabında “play button / audio wave” aramasında uygun hazır tuş
  bulunmadı (statik ikon setleri), indirme yapılmadı. Yerel Music App UI
  kitindeki çalınan/çalınmayan dalga çubukları 05 ve 09'a uyarlandı.
- Flutter kodu ve testler değişmedi; seçim bekleniyor.

## 2026-12-03 — Alt bar B seçeneği (Envato Fundexa kalıbı)

- Kullanıcı kararı: yüzen kapsül + cam küre yerine B. `_NavBar` artık ekran
  genişliğinde düz bar (`TC.navBar`, üstte `TC.line`), sekmeler ikon üstte +
  etiket; ses modunda barın tam ortasında 24 pt yükselen düz mavi oynat
  butonu (`Key('nav_orb')`, aynı `_practiseNow` davranışı). Ortalamak için
  sağa "Profil" (`Key('nav_profile')`) eklendi; avatar gibi Ayarlar'ı açar,
  sekme değildir. Butonun tamamı
  dokunulabilir alan içinde. Koro modunda buton yok.
- `GlassOrb` alt barda artık kullanılmıyor. Seçenek karşılaştırması
  `design-exports/alt-bar-2026-12-03/`.
- Format, analyze ve tam test paketi (2451) geçti; 390/320 pt ve 2× yazı
  boyutunda test görüntüsüyle bakıldı. Cihazda doğrulanmadı.

## 2026-12-03 — Tekrar kartı pilotu oturumlar arası yerel saklama

- `FileReviewPilotLog` açık izinle başlar, olayları sırayla atomik dosyaya
  yazar ve aynı başlangıçla geri yükler. Bozuk veya uyumsuz geçmişi sessizce
  sıfırlamaz. İzin geri çekilince ana ve geçici dosyaları siler.
- Mutlak izin anı yalnız özel kontrol noktasında bulunur. Katılımcı JSON'u
  ayrı onay ve göreli süre kullanır. Uygulamada toplama açılmadı; önce
  yedekleme dışı cihaz dizini, izin/silme arayüzü ve olay bağlantısı gerekli.
- 28 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti. Dosya testleri sentetik olaylarla geçici dizinde çalıştı.

## 2026-12-03 — Bugün adımlarında ikon güncellemesi; Envato palet araştırması

- 5 konseptin hiçbiri seçilmedi; mevcut tasarım korunuyor.
- Bugün adım ikonları (Tabler): Nefes `wind` → `lungs` (katalog, karşılama,
  haftalık planda da), tekrar kartları `repeat` → `cards`, paket dersi
  `music` → `notes`, melodi yankısı `music` → `repeat_once`, ses aralığı testi
  `microphone` → `microphone_2`, kaç ses duyuyorsun `stack_2` → `stack_3`.
  Yeni adlar `Ic` içinde; beceri ikonları (`trainerIcon`) değişmedi.
- `design-exports/ux-palet-2026-12-03/index.html`: Envato popüler mobil UI
  kitlerinden çıkarılan paletler. Sonuç: mevcut mavi palet popüler
  “lacivert + mavi” ailesiyle örtüşüyor; renk değişikliği yapılmadı.

## 2026-12-03 — Yeniden tasarım: 5 konsept (yalnız HTML prototip)

- `design-exports/bes-konsept-2026-12-03/index.html`: Bugün, Egzersizler ve egzersiz anı,
  5 görsel dünyada (Kaset, Plak Kapağı, Ses Adası Haritası, Sıcak Koç,
  Konservatuvar Biletleri) ve rakip tablosu (Simply Sing, Yousician, Melodics,
  Riyaz, Perfect Ear, EarMaster, Tone; ABD puanları). Kullanıcı kararı: maskot ve mavi dahil kimlik serbest; oyunlaştırma
  düzeyi konsepte göre değişiyor.
- Envato: müzik eğitimi kiti bulunmadı; Beatly Music Player Figma kitinin
  yalnız önizlemelerine bakıldı, paket indirilmedi.
- Değerler örnek veridir. Flutter kodu, DESIGN.md ve testler değişmedi;
  yön seçimi bekleniyor.

## 2026-12-03 — Bugün adımları liste; ses aralığı işareti ve kayma

- Bugün: 3 dar sütunlu adım kartları (üstü çizili 3 satır başlık, yeşil
  paragraf) tek kartta satır listesine döndü: ikon, tek satır başlık + alt
  satır, sağda tik / "Şimdi" / ok. Metinler ve anahtarlar aynı.
- Ses aralığı: canlı işaret izden ayrıldı. İz 150 noktada durunca
  `pitchSerial` artmıyor, işaret nota tutulurken sönüyordu; artık her tahmin
  işareti besler, iz sınırı yalnız izi keser.
- Kayma: akış + zincir/zamanlayıcı toplam yüksekliği sabit (230+106), başlık
  yuvası en az 84 px; "Dinle" ↔ "Şimdi sen söyle" geçişi sayfayı oynatmıyor.
- İlgili testler, format ve analyze geçti; tam pakette `range_ladder_test`
  bir kez zaman aşımıyla düştü, tek başına geçti. Cihazda doğrulanmadı;
  işaret için regresyon testi yok.

## 2026-12-03 — TestFlight yüklemesi 1.0.46 (46)

- `xcodebuild -exportArchive -allowProvisioningUpdates`, ExportOptions kopyasında
  `destination=upload`; EXPORT SUCCEEDED. API anahtarı/Issuer ID gerekmedi.
- Yüklenen paket aynı arşivden yeniden dışa aktarıldı; doğrulanan yerel IPA ile
  byte düzeyinde karşılaştırılmadı.
- İşleme sonucu, test grubu ve cihaz doğrulanmadı.

## 2026-12-03 — iOS IPA 1.0.46+46

- Kullanıcı: "Evet, derle". Kaynak `8380124`; derleme sırasında commit'siz
  `review_pilot_log.dart` vardı, hiçbir yerden içe aktarılmadığı için pakete girmez.
- Tanımlar 1.0.44 `Generated.xcconfig`'inden (beta, SUPABASE_URL, publishable
  key); geçici JSON silindi. ExportOptions 1.0.44'ünkü.
- 44582672 byte, SHA-256
  80049dcf5a3fe434cb1782f755e21f0321097211dd3dd8c655a4f73249e7ab8a;
  `verify_ios_ipa.py` passed, codesign geçti.
- Eski 1.0.44 IPA'sı `build/ios/ipa-1.0.44/` altında. Upload/cihaz yok.

## 2026-12-03 — Tekrar kartı pilotu yerel günlük sözleşmesi

- İzin anından başlayan 28 günlük, en çok 4096 olaylık bellek içi günlük
  eklendi. İlk görülme, ilk deneme ve önceki/sonraki yarı ömür, kapı sayıları
  ayrı taşınır. Sıra geriye gitmez; kaydedilmemiş ilk görülme türetilmez.
- JSON v1 ayrı onay ister; mutlak saat içermez. İzin geri çekilince günlük
  temizlenir ve yeniden kullanılamaz. Uygulama olayları/izin ekranı,
  oturumlar arası saklama ve gerçek pilot henüz bağlı değil.
- 25 hedefli test, Dart formatı, Flutter statik analizi ve Git boşluk
  kontrolü geçti; gerçek katılımcı verisi kullanılmadı.

## 2026-12-03 — Aralık pilotu test–tekrar günlüğü

- Yerel CSV aracı aynı cihaz kodu ve ≥24 saat aralığını doğrular.
  Eksik, farklı cihazlı ve erken/ters denemeler ayrı sayılır. Aralık
  farkları, `match-1` puan farkı ve beyan edilen eğitimci sınırlarıyla
  farklar ayrı paydalarla raporlanır. Puan hesaplanmaz veya uydurulmaz.
- Sentetik kod testi gerçek kayıt, cihaz veya pedagojik kabul değildir.
- 26 hedefli test, format ve statik analiz geçti.

## 2026-12-02 — Alkış yanlış tetikleme kontrol raporu

- `clap_pilot_analysis.dart --controls` dört kontrol uyaranını ayrı
  raporlar. Tetiklenen olay oranı ve toplam onset sayısı ayrıdır.
  Gözlenmeyen sınıfa oran verilmez; 20 olay kapsamı yalnız gösterilir.
- Sıfır onset açıkça `none` olmalı; boş, tekrarlı ve sırası bozuk veri
  reddedilir. Sentetik günlük gerçek fiziksel kontrol değildir.
- 23 hedefli test geçti; statik analiz, format ve Git diff kontrolü temiz.

## 2026-12-03 — Paket dalı birleştirmesi (1.0.46+46)

- Çakışmalar: `pubspec.yaml` (1.0.46+46), `verify_ios_ipa.py` (paket dalının
  sürümü + GoogleSignIn beklentisi), iki doküman (iki taraf da korundu).
- `test_verify_ios_ipa.py`: `minos 100.0` istisna testi ve yinelenen Sentry
  testi çıktı; GoogleSignIn testi korundu. 18/18.
- `dart tool/quality_check.dart`: 2428 + 10 skip, 0 düşen.
- IPA/simülatör/cihaz yok; push yok.

## 2026-12-02 — iOS IPA 1.0.44+44

- Kullanıcı: "et ipa", ardından "versiyonu arttır". İlk derleme 1.0.43+43:
  Xcode `manageAppVersionAndBuildNumber` ile numarayı 44 yaptı; kapatılıp
  yeniden derlendi. Kullanıcı isteğiyle sürüm 1.0.44+44'e çıkarıldı; arşiv
  `build/ios/archive/Runner.xcarchive` (44). İlk dışa aktarma “No Accounts”
  ile durdu; kullanıcı Xcode'a Apple hesabını ekledi, aynı arşivden
  `-allowProvisioningUpdates` ile dışa aktarıldı.
- `build/ios/ipa/Vocalart.ipa` 44463032 byte, SHA-256
  defade82b6ad3790b02f6032757ab6b4032dee039dda850875578371aa20a359.
- `verify_ios_ipa.py` en son 2026-11-22 öncesi IPA'larda koşmuştu; üç eski
  beklenti düzeltildi, her biri yalnız ilgili paket için ve birebir:
  - kök beyan: Sentry CrashData (bağlantısız) başa eklendi;
  - `Sentry.framework` beyanı: tracking anahtarlarını içermiyor (Apple'da
    “yok” = takip yok), CrashData/PerformanceData/OtherDiagnosticData,
    bağlantısız, yalnız uygulama işlevi;
  - `GoogleSignIn` beyanı (LOGIN-03 SDK'sı): ad, e-posta, telefon, diğer
    veri, yaklaşık konum, kullanıcı kimliği, cihaz kimliği, kullanım verisi;
    bağlantılı, takip yok, bir kısmı “Analytics” amaçlı. Kullanıcı
    2026-12-02'de kabul etti. App Store Connect gizlilik etiketlerinin buna
    göre gözden geçirilmesi gerekir (yapılmadı).
  19 araç testi geçti (başka pakette aynı izinlerin reddi dahil).
- Gömülü `Sentry.framework` 49 KB'lık bir taslak; Info.plist ve
  LC_BUILD_VERSION minimum OS `100.0` (Sentry 9.35.0 statik xcframework'ü;
  Runner bu çerçeveye bağlanmıyor). Aynı durum 1.0.42 IPA'sında da var.
  Kullanıcı Xcode Organizer “Validate App” (App Store Connect) çalıştırdı:
  doğrulama geçti. Bu kanıtla doğrulayıcı yalnız
  (`Frameworks/Sentry.framework`, `100.0`) çiftini kabul ediyor; başka
  çerçeve ya da başka sürüm yine reddediliyor. 20 araç testi geçti;
  `verify_ios_ipa.py` bu IPA için `passed`.
- Tanımlar: kanal beta, SUPABASE_URL + publishable key (scratchpad, git dışı).
  Upload/TestFlight/cihaz denemesi yok.

## 2026-12-02 — Alkış pilotu deneme günlüğü

- Yerel CSV aracı yönerge bazında mevcut kural kabul oranlarını, normal
  denemelerde tempo dağılımını ve %5/%10/%15 aşımını raporlar. Eksik oran
  sıfıra çevrilmez. 20 denemeden az gözlenen koşullar sayılır; gözlenmeyen
  koşullar doğrulanmış sayılmaz.
- Sentetik günlük testleri fiziksel alkış veya yanlış tetikleme kanıtı
  değildir; eşik, puan ve dedektör değişmedi.
- 21 hedefli test, sentetik CLI denemesi, format ve statik analiz geçti.

## 2026-12-02 — LOGIN-05 Google girişi geliştirici hesabının projesine taşındı

- Google Cloud (mennansevim@gmail.com, proje `vocalart`): Auth Platform
  kuruldu (External, üretimde, vocalart.app alanı ve gizlilik bağlantısı).
  İstemciler: `Vocalart Web (Supabase)`, `Vocalart iOS`
  (com.mennansevim.vocalart, L3Z9U2B39K), `Vocalart Android (debug)`.
- Supabase Google sağlayıcısı: Client IDs = yeni web, yeni iOS; sır yeni web
  istemcisinin (kullanıcı yapıştırdı). İlk Client IDs düzenlemesi panelde
  karıştı, `form_input` ile düzeltildi; sunucu yeni web istemcisine yönleniyor.
- `GoogleClients` varsayılanları ve Info.plist ters şeması yeni istemcilerde.
- Simülatör: uygulama içi pencere → hesap seçimi → izin (kullanıcı onayladı)
  → kurulum ad adımı; Supabase son giriş 2026-12-02 16:33.
- `dart tool/quality_check.dart` geçti.
- Koro projesindeki eski `Vocalart iOS` istemcisi kullanıcı onayıyla silindi
  (Google 30 gün geri yüklemeye izin veriyor).
- `****X6b_` kapatıldı ve silindi (yalnız `****y3qW` kaldı). Tarayıcı yedeği
  `--dart-define=GOOGLE_IOS_CLIENT_ID=` derlemesiyle simülatörde denendi:
  Safari → hesap seçimi → “Vocalart'ta aç” → kurulum ad adımı; sunucu kodu
  yeni sırla takas etti. Tarayıcı akışında Google hâlâ Supabase alan adını
  gösteriyor (uygulama içi akışta “Vocalart”). Simülatöre normal derleme geri
  kuruldu.
- Açık: Android denemesi ve yayın/Play istemcileri.

## 2026-12-02 — LOGIN-04 Android uygulama içi Google (kod)

- `_nativeGoogle`: iOS → `GoogleClients.ios`, Android → `GoogleClients.web`
  dolu ise. Android'de `initialize(clientId: null, serverClientId: web)`.
  Pencere başlatılamazsa (iptal/kesinti dışı hata) tarayıcı yedeği.
- Android istemcisi Google Cloud'da açılmadı: tarayıcı panelindeki Google
  hesapları oturumu kapanmıştı. Debug SHA-1 hazır (bkz. roadmap); yayın
  anahtarı ve Play imzası yok.
- Yerel `vocalart_test` AVD'si (android-35 Play Store görüntüsü, indirmesiz)
  oluşturuldu; deneme kullanıcı isteğiyle ertelendi.
- `dart tool/quality_check.dart` geçti. Cihaz kanıtı yok.

## 2026-12-02 — LOGIN-03 uygulama içi Google girişi (iOS, Rotori deseni)

- `google_sign_in: ^7.2.0`. `SupabaseChoirBackend.signInWithGoogle()` artık
  `GoogleSignInOutcome` döner: iOS'ta `GoogleSignIn.authenticate` →
  `signInWithIdToken(google, nonce: ham)`; Google'a nonce'un SHA-256'sı
  (`initialize` süreç başına bir kez). Access token bilerek gönderilmez
  (at_hash). İptal → `canceled` (tarayıcı açılmaz); başlatılamazsa tarayıcı
  (`browser`/`notOpened`). Çıkışta `GoogleSignIn.signOut` (hesap seçimi
  yeniden gelsin).
- `GoogleClients` (choir_backend.dart): iOS ve web istemci kimlikleri
  varsayılan; `GOOGLE_IOS_CLIENT_ID`/`GOOGLE_SERVER_CLIENT_ID` ile ezilebilir.
  Android bilerek tarayıcıda.
- Google Cloud (koro hesabı, kullanıcı onayıyla): `Vocalart iOS` istemcisi
  oluşturuldu; Supabase Google Client IDs = web,iOS. Info.plist'e
  `com.googleusercontent.apps.440396180639-nvpnael…` şeması.
- Testler: uygulama içi giriş kuruluma geçirir; pencereyi kapatmak sessiz
  kalır; açılamazsa uyarı. Simülatör: uygulama içi Google penceresi →
  giriş → ad adımı; Supabase son giriş 2026-12-02 15:44, “email, google”.
- `dart tool/quality_check.dart`: ilk koşuda `range_ladder_test` “play-and-
  listen run saves the range…” tam takım yükü altında bir kez kaldı (tek başına
  3/3 geçti, ikinci tam koşu geçti) — zamanlamaya bağlı kararsız test, ayrıca
  bakılmalı. İkinci koşu: format, analiz, tüm testler geçti.
- Açık: Android istemcisi (SHA-1), gerçek cihaz, Apple'ın Apple hesabıyla
  denenmesi, Apple penceresi kapatılınca çıkan genel hata mesajı.

## 2026-12-02 — LOGIN-02 Google girişi tarayıcı + dönüş bağlantısı

- `ChoirBackend.signInWithGoogle()`: Supabase `signInWithOAuth(google)`,
  `redirectTo: googleReturnLink`, sistem tarayıcısı (`externalApplication`).
  Tarayıcı açılmazsa false; oturum `userChanges` üzerinden gelir.
- `SignInMethod.google`: doğum yılı → KVKK onayı → “Google ile devam et”.
  Tarayıcı açıkken metin “Girişi tarayıcıda tamamla” olur; dönüşte
  `_afterSignIn` (veli/yaş adımı veya kapanış). Welcome'daki `ob_google`
  sunucusuz derlemede hâlâ “yakında” der.
- iOS Info.plist URL şeması + `FlutterDeepLinkingEnabled=false`; Android
  manifest intent-filter + `flutter_deeplinking_enabled=false`; yerel
  `supabase/config.toml` yönlendirme listesine dönüş adresi eklendi.
- Testler: yaş/onay olmadan tarayıcı açılmaz, dönüş bağlantısı kuruluma
  geçirir, tarayıcı açılmazsa uyarı. `dart tool/quality_check.dart` geçti.
- Uzak yapılandırma (kullanıcı onayıyla): Supabase Redirect URLs'e
  `com.mennansevim.vocalart://login-callback`; Google sağlayıcısı açık, istemci
  `Vocalart Supabase` (koro hesabı, `coral-environs-514320-a8`), sırrı kullanıcı
  girdi; Google istemcisine `https://wyzbfossrdvnocgsnfuw.supabase.co/auth/v1/callback`
  eklendi. Duman: `/auth/v1/authorize?provider=google` → 302 accounts.google.com.
- Uzak Apple sağlayıcısı kapalı bulundu, kullanıcı onayıyla açıldı: Client
  IDs `com.mennansevim.vocalart` (native ID token); web OAuth sırrı yok.
  Kontrol: `authorize?provider=apple` artık “not enabled” değil “missing OAuth
  secret” diyor (native yol için beklenen).
- Simülatör (iPhone 17 Pro, debug, uzak sunucu): Google uçtan uca geçti —
  doğum yılı → KVKK → Safari'de Google → dönüş bağlantısı uygulamayı açtı →
  kurulumun ad adımı. Sunucuda kullanıcı “email, google” (aynı Gmail'li eski
  e-posta hesabına bağlandı). Google sayfası uygulama adı yerine
  `wyzbfossrdvnocgsnfuw.supabase.co` gösteriyor.
- Apple: yerel pencere açıldı ama simülatörde Apple hesabı yok; uçtan uca
  denenemedi. Pencere kapatılınca “Bir şey ters gitti” çıkıyor (iptal gibi
  sessiz kalmalı ya da Apple hesabı yok demeli).
- Açık: Apple'ın Apple hesabı olan cihazda denenmesi, Google'ın uygulama
  içinde (Rotori gibi) açılması, resmi Google işareti.

## 2026-12-02 — BENCH-01 metaveri ön inceleme komutu

- `pilot_analysis.dart --root <klasör> --preflight`, tam analizle
  aynı manifest ve etiket doğrulamasını kullanır. Holdout etiket
  sınıflarını (boş olanlar dahil), grup ve eksik inceleme sayılarını
  stdout'a verir; WAV, ölçüt veya DSP çalıştırmaz.
- Sentetik şema testi bozuk WAV'ın ön incelemeyi engellemediğini ama
  tam analizin reddettiğini doğrular. İzinli ses ve eğitimci kaydı gelmedi.
- 33 hedefli test geçti; format, statik analiz ve Git diff kontrolü temiz.

## 2026-12-02 — Sentry.framework minos 100 düzeltmesi, IPA 1.0.45+45

Kullanıcı: "Evet, düzelt".

- Tespit: IPA'daki `Frameworks/Sentry.framework/Sentry` 49 KB, sembolsüz, yalnız
  libSystem; Runner/App/Flutter/objective_c hiçbiri ona bağlanmıyor. Kaynak:
  `sentry-apple-binaries` 9.35.0 `Sentry-Static` xcframework'ü
  (Info.plist MinimumOSVersion 100.0).
- `project.pbxproj`: "Drop Sentry Static Stub" PBXShellScriptBuildPhase
  (Thin Binary'den sonra; otool ile bağlayan yoksa kabuğu siler).
- `ios/Runner/PrivacyInfo.xcprivacy`: Sentry'nin PerformanceData,
  OtherDiagnosticData (bağlantısız) ve UserDefaults CA92.1, SystemBootTime
  35F9.1 beyanları uygulama manifestine eklendi (kabukla birlikte gidiyordu).
- `verify_ios_ipa.py`: `EXPECTED_COLLECTED_DATA` (3 tanılama + 5 hesap),
  `EXPECTED_ACCESSED_APIS`; test yardımcısı bunları kullanıyor. 17 test geçti.
- Sürüm 1.0.45+45. IPA doğrulaması passed; simülatör açılışı sorunsuz.

## 2026-12-02 — verify_ios_ipa.py Sentry gizlilik beyanı

Kullanıcı: "Betiği beyana uydur".

- `_collected(kind, linked=True)`; `EXPECTED_COLLECTED_DATA` başına
  bağlantısız CrashData; `SENTRY_COLLECTED_DATA` (CrashData, PerformanceData,
  OtherDiagnosticData, bağlantısız) yalnız `.../Sentry.framework/PrivacyInfo
  .xcprivacy` için; Sentry'de eksik tracking anahtarı = false/[].
- `test_verify_ios_ipa.py`: Sentry kabul, fazladan tür ret, başka eklentide
  eksik tracking ret. 17 test geçti.
- 1.0.44 IPA'sı: gizlilik geçti; sonraki kural düştü — Sentry.framework
  minos/MinimumOSVersion 100.0 (1.0.42'de de). Düzeltilmedi.

## 2026-12-02 — iOS IPA 1.0.44+44

Kaynak `3323c05`. Tam kapı 2424 + 10 skip geçti. `flutter build ipa
--release` exit 0; 43866921 byte, SHA-256
8381ff46ae93e017f91bd2180a4a8f742577cf5a4e171486c44d7d6fb93451e8; 1.0.44 (44),
L3Z9U2B39K, codesign doğrulandı. `verify_ios_ipa.py`: failed (uygulama
gizlilik manifestindeki Sentry çökme/performans beyanı betiğin beklediği
listede yok; orbs `cf39ff8`'den). Betik ve beyan değiştirilmedi. Upload yok.

## 2026-12-02 — Orbs birleşmesi ve mod anahtarının taşınması

Kullanıcı: "birleştir"; mod anahtarı için "ekranın en tepesinde kalmasın".

- Ana checkout `uygulama-paketi-orbs`: 132 değişmiş + 36 yeni kaynak/test
  dosyası `e664d84` ile commit'lendi (design-exports, temp, build, node_modules,
  .mcp.json, .agents/.claude/.github, png/pdf/svg hariç).
- Paket dalına `git merge uygulama-paketi-orbs`: çakışmalar — belgeler (iki
  taraf), pubspec (1.0.44+44), ritim ekranı (orbs sahnesi + tek desen/tempo),
  onboarding (orbs tek ana düğme + paket öğrencisine ilk çalışma), home_shell
  (orbs `_TodayBoard` + paket adımı, "Başla", `_PackageOffer`), koro_hub
  (orbs dosyası + `freePractice`, `_PackageHome`, `PackageStartCard`),
  `launch_splash.dart` orbs'ta silindiği için silindi. `Ic`'ye trendingDown,
  arrowDownRight, circleX; `tapHaptic(context)`.
- `home_shell.dart`: `showModeBar = choirMode`. `settings_tab.dart`:
  `_ModeSwitch` ("Uygulama modu", `mode_voice`/`mode_choir`, seçince Ayarlar
  kapanır). Testler (choir_screens, english_ui, accessibility_audit,
  goal_onboarding) anahtarı Ayarlar'dan açacak şekilde güncellendi.
- `onboarding_flow.dart`: dinleme hedeflerinde/paket gününde ders satırı önce,
  nefes "Sonra".
- Tam kapı 2424 + 10 skip, 0 düşen. Simülatör kontrolü yapıldı.

## 2026-12-02 — iOS IPA 1.0.43+43 (music-intro-package dalı)

Kullanıcı: "ipa"; kaynak sorusunda "Bu daldan 1.0.43" seçti.

- Sürüm 1.0.34+34 → 1.0.43+43 (son IPA ana checkout'ta 1.0.42+42).
- İçerik: `54d00b8` + commit'siz PKG-01, 01b, 01c, 01d. `uygulama-paketi-orbs`
  dalındaki 12 commit ve commit'siz değişiklikler dahil değil.
- Tanımlar 1.0.42'nin `ios/Flutter/Generated.xcconfig` DART_DEFINES'ından
  (RESONIA_CHANNEL=beta, SUPABASE_URL, SUPABASE_KEY); geçici JSON silindi.
- ExportOptions: 1.0.42 IPA'sınınki (app-store-connect, otomatik imza).
- `build/ios/ipa/Vocalart.ipa` 42371039 byte, SHA-256
  5a1acbd01432d3ed70547436a1273f48d2e10eb206519cd6f6f389a1933605ef;
  `verify_ios_ipa.py`: passed, 1.0.43 (43), ekip L3Z9U2B39K.
- Upload/TestFlight/cihaz yok; commit yok.

## 2026-12-02 — PKG-01d dinleme ekranı yeniden düzenlendi

Kullanıcı: ekran görüntüsü + "bu tasarımı iyileştirebilirsin".

- `listen_choice_screen.dart`: `FitOrScroll` yerleşimi; `ListenDisc`
  (`listen_play` anahtarı korunur; `celebrate` doğru cevapta); `_status`
  satırı (`listen_feedback`, ilk dinlemede `listen_volume_hint`); `_Answers`
  / `_AnswerTile` büyük kartlar (`listen_option_i`); `_Shape` çizimi
  (`listen_shape`); örnekler `ActionChip` (`listen_example_i`); sabit
  yükseklikli "Sonraki" alanı.
- `listen_choice_controller.dart`: `ListenChoiceRound.notesOf`,
  `lastSoundLength` (disk halkası için).
- Testler güncellendi (43). Tam kapı 2192 + 10 skip, 1 düşen (önceden var).
  Simülatörde soru, dinleme ve geri bildirim hâlleri görüldü. Commit yok.

## 2026-12-02 — PKG-01c P2 erişilebilirlik düzeltmeleri

Kullanıcı: "P2'ye geç".

- `home_shell.dart`: `_DailyRoute` büyük yazıda (`textScaler` > 1.3) ana
  düğmeyi listeden önce koyar; `_AgendaRow` açıklaması büyük yazıda 3 satır.
- `stats_tab.dart` `tabHeader`: başlık `FittedBox` ile tek satır.
- `launch_splash.dart` `_FactCard`: `MediaQuery.withClampedTextScaling(1.3)`.
- `listen_choice_screen.dart`: ilk dinleme öncesi ses ipucu
  (`listen_volume_hint`), "Taslak içerik" dipnotu (`listen_draft_note`),
  ikonlar `textScaler` ile.
- Testler: büyük yazıda düğme listenin üstünde + başlık tek satır; ses ipucu
  ilk dinlemeden sonra kaybolur ve taslak dipnotu. Tam kapı 2192 + 10 skip,
  1 düşen (önceden var). Simülatör a11y XL kontrolü yapıldı. Commit yok.

## 2026-12-02 — PKG-01b UX benchmark: P0 + P1 düzeltmeleri

Kullanıcı: "P0 + P1 birlikte" (benchmark raporundaki 1–8).

- `listen_choice_controller.dart`: yön çifti seçenek sırası 0 = inceldi,
  1 = kalınlaştı (sonuç yine `PitchComparisonOutcome`); `playExample`,
  `replayAfterAnswer` (`extraPlaying`; `plays`'e ve sonuca girmez).
- `listen_choice_screen.dart`: `examples` paneli (ilk sorudan önce),
  geri bildirimde "Bir daha dinle", ölçüt altı sonuçta ana eylem "Bir tur
  daha" + "Şimdilik bitir"; temiz turda "Devam et".
- `melodic_contour.dart`: `contourExample`. `package_flow.dart`: İnceldi /
  Kalınlaştı etiketleri, kontur etiketleri "İnceliyor (çıkıyor)" vb., örnekler
  (kontrolde yok), `packageRandomOverride` test kancası, başlatma onayı.
- `learning_package.dart`: `PackageLedger.passed` (temiz deneme);
  `PackageCursor` sıradaki adımı `passed` ile seçer. Seviye listesi "Denendi ·
  geçmek için ölçütü bir turda karşıla".
- `trainer_store.dart`: `choosePackage(everyDay:)` + `answers.packageEveryDay`,
  `offersPackageStart` (level some/experienced değil), `packageInToday` bilinçli
  seçimi her güne uygular.
- `onboarding_flow.dart`: plan ekranında tek ana düğme (`_ObMain`), anahtarlar
  korunarak diğerleri bağlantı.
- `home_shell.dart`: beginner/ear/paket gününde ders adımı ilk sırada; nefes
  "ADIM 2/n" ve "derse geç" yerine bitiş.
- `rhythm_imitation_screen.dart`: tek desende seviye etiketi ve seçici yok;
  BPM yerine tempo sözcüğü (tüm ritim tekrarı).
- Testler: `learning_package_test.dart` 41 (yeni: ölçüt altı tur adımı
  geçmez, cevap sonrası sayılmayan dinleme, onaylı başlatma + Bugün,
  deneyimliye kart yok, ritim adımında seviye/BPM yok; 10 dk testinde ders
  önce). Tam kapı 2190 + 10 skip, 1 düşen (`online_choir_test`, önceden var).
- Simülatör: yeni yön ekranı ve örnek paneli görüldü (örnek çalarken kilit,
  "Dinle" sayılmadı). P2 yapılmadı; commit yok.

## 2026-12-02 — PKG-01 "Müziğe Başlangıç" seviyeli paketi

Kullanıcı: "Model 1 ile devam et, uygula" (önce yön ve vuruş ayrı, sonra
kontrol; paket ücretsiz; ritim kontrolünde öğrencinin ayarladığı geçme
yüzdesi değil uygulamanın kendi kuralı; eski beginner öğrenciye tek seferlik
teklif).

- `trainer/domain/learning_package.dart`: `LearningPackage`, `PackageLevel`,
  `PackageStep` (practice/check, kararlı id `music-intro.l1.s1` …),
  `PackageTask` (pitchPair/contour/rhythm + mevcut `MeasuredExercise`
  cohort'u ve clean ölçütü), `CheckPart` (ölçtüğü beceri + tekrar adımı),
  `PackageLedger` (attemptId ile idempotent, JSON), saf `PackageCursor`
  (açık seviye, sıradaki adım, tekrar önerisi, bitiş). Boş paket listelenmez.
- Seviye 1: s1 `draft-perc-highlow-200`, s2 `draft-perc-highlow-100`,
  s3 `draft-rhythm-quarters`, s4 `draft-rhythm-eighths`, s5
  `ladder-rhythm-6`; kontrol = s2 içeriği (yön) + s4 içeriği (vuruş).
  Seviye 2: s1 `draft-contour-3`, s2 `ladder-rhythm-7`, s3
  `draft-contour-4`, s4 `ladder-rhythm-8`, s5 `ladder-rhythm-9`; kontrol =
  `draft-contour-4` + `ladder-rhythm-8`.
- `domain/perception/melodic_contour.dart` (yeni, taslak): 8 soruluk dengeli
  kontur turu (3 nota: çıkan/inen; 4 nota: + tepe/çukur), komşu adımlar en az
  tam ses; `ContourMeasuredExercise` ortak ≥7/8 ölçütü; varsayılan katalogda
  değil.
- `application/listen_choice_controller.dart` + `trainer/learn/
  listen_choice_screen.dart`: TR/EN trainer görünümlü dinle-seç ekranı; yön
  çiftleri `PitchComparisonOutcome.toResult` ile kaydedilir (PERC-01 cohort'u
  korunur). Dinlemeden cevap yok; yarıda çıkış kayıt üretmez.
- `trainer/learn/package_flow.dart`: `PackageHistoryTap` (yalnız paket
  sayfası defteri yazar), pratik sayfası, kontrol akışı (her bölümün ilk
  geçerli turu; eksik bölüm = kayıt yok), seviye listesi ("Bu konuyu
  biliyorum", kilitli seviye tek satır, "Paketi bırak"), paket bitiş ekranı,
  `PackageHero`, `PackageStartCard`. Ritim adımı `RhythmImitationScreen
  (patterns: [p])`, merdiven modu ve `onLevelPassed` yok.
- `TrainerStore`: `packageChoice`, `packageLedgers`, `activePackage`
  (beginner + ders ilerlemesi yok → otomatik, ilk kayıtta sabitlenir),
  `packageOfferDue`, `packageInToday`, `packageDoneToday`,
  `recordPackagePractice`, `recordPackageCheck`, tek seferlik
  `importPackageHistory` (aynı cohort'un geçerli pratik sonuçları; kontrol
  asla içe aktarılmaz). `TrainerApp` açılışta geçmişi bir kez okur.
- `home_shell.dart`: beginner gününde ders adımı paketin sıradaki adımı (id
  `lesson`, düğme "Başla"); eski beginner'a `_PackageOffer`. `koro_hub.dart`:
  aktif paket varsa Egzersizler önce `PackageHero`; katalog `KoroHub
  (freePractice: true)` içinde; paketsiz öğrenciye başlat kartı.
- Danışman incelemesi sonrası: `startTodaySession` paket gününde paket
  adımını açar (yerleştirme sonrası eski nota dersine gitmez); tikli Bugün
  satırı "Bugünkü paket çalışması tamam / Sıradaki: …"; içe aktarılan
  işaretler `imported` taşır ve günün ders adımını tiklemez; Egzersizler
  kartına "Bu konuyu biliyorum · kontrole geç".
- Simülatör (iPhone 17 Pro, iOS 26.5, temiz kurulum, debug): kurulum →
  nefes atla → yön turu oynandı (ses ve cevap kilidi çalışıyor) → Bugün tikli
  satır ve "Sıradaki" → Egzersizler aynı adım, seviye listesi, ritim adımı
  tek desen, kontrol tanıtımı ve yarıda çıkış. Düzeltilen: kontrol etiketi
  `trCaps` (SESİN), kurulum özetinde paket adı ve paket öğrencisinde ana
  düğme "İlk çalışmaya başla" (ses aralığı bağlantıya indi), beginner hedef
  açıklaması; `goal_onboarding_test` buna göre güncellendi. Ritim turu ve
  kontrolün geçilmesi simülatörde oynanmadı.
- Testler: `test/trainer/learning_package_test.dart` (36: içerik/kimlik,
  normal sıra, idempotentlik, geçersiz/ilgisiz sonuç, erken geçiş,
  Seviye 2'nin erken açılmaması, başarısız kontrol → tekrar → yeniden
  deneme, eksik kontrol, bitiş, yeniden başlatma, eski kayıt/içe aktarma,
  otomatik seçimin korunması, beş diğer hedefin rotası, ProPlan
  anahtarları, Bugün↔Egzersizler senkronu, serbest pratik, seviye listesi,
  bitiş ekranı, koro öğrencisi, İngilizce, kontur dengesi, 10 dk
  varsayılanında nefes → paket adımı, yerleştirme sonrası paket adımı,
  karttaki "Bu konuyu biliyorum").
- Kontrol: `dart format` temiz, `flutter analyze` temiz, tam test
  **2185 geçti, 10 skip, 1 düştü**: `online_choir_test` "conductor sets up a
  choir and gets an invite code" (`invite_qr` yok). Aynı test temiz HEAD'de
  geçici worktree'de de düşüyor; bu değişiklikle ilgisiz. `dart tool/
  quality_check.dart` aynı tek test yüzünden başarısız döner.
- Sınırlar: simülatör/cihazda ses ve dokunma görülmedi; kontur içeriği ve
  sıralama eğitimci onaysız taslak; Model 1'in "karışık" adımı için
  oynanabilir karışık egzersiz yok; Bugün'deki "Kaldığın yerden" kartı
  beceri yolunu göstermeye devam eder; ilk açılışta geçmiş okunamaz ve
  öğrenci kontrolü yarıda bırakırsa, kontrolün geçerli ilk bölüm sonucu
  sonraki açılışta pratik olarak içe aktarılabilir (düşük risk); commit yok.
## 2026-12-02 — BENCH-01 etiket uyumu ayrımı

- İnsan geliştirme ve karar kümelerinin etiket uyumu artık karışmıyor.
  Tam iki etiketi olan kayıtlar etiketleyici ikilisine göre raporlanıyor;
  ikilisi belirlenmemiş ek etiketli kayıtların sayısı ayrıca gösteriliyor.
  Kayıtlar diğer tanılardan çıkarılmıyor. Taslak κ eşiği uygulanmadı.
- 32 hedefli pilot/fixture testi geçti; format ve statik analiz temiz.

## 2026-12-02 — BENCH-01 hedef metaverisi ön kontrolü

- Fixture ve yan etiket dosyasının bire bir eşleşmesi, WAV okunmadan
  denetleniyor. İnsan holdout'ta perde etiketlerinin tek hedefi olmalı;
  çoklu hedef hiçbir holdout sınıfında ilk notaya indirgenmiyor.
  Hedef gerektirmeyen sessizlik tanısal olarak kabul edilir.
- Bu, eksik hedefli satırların sayılıp perde ölçütü paydasından sessizce
  düşmesini engeller. Sentetik test gerçek kayıt ya da etiket kanıtı değil.
- 32 hedefli test geçti. Eksik yerel paketler kilit dosyası korunarak
  geri yüklendi; format ve proje geneli statik analiz temiz.

## 2026-12-01 — BENCH-01 etiket kontrolü

- İnsan holdout kayıtlarında eksik ikili etiketleme veya oybirliğini
  bozan nihai sınıf, dondurulmuş ölçütlerin PASS/FAIL sonucunu engeller.
  Kayıtlar sessizce dışlanmaz; tanısal ölçümler ve eksik sayı raporlanır.
  Farklı etiketlerde nihai sınıf, beyan edilen uzlaşı olarak kalır.
- Etiket kimlikleri biçim ve küçük/büyük harf çakışmasına karşı
  denetlenir; etiket haritası değiştirilemez. Sentetik test, gerçek
  eğitimci bağımsızlığını, onayı veya cihaz kabulünü kanıtlamaz.
- 30 hedefli pilot/fixture testi geçti; format ve statik analiz temiz.

## 2026-12-01 — "Planın kuruldu" ekranı tek ana eyleme indi

- Önce: büyük "Ses aralığını bul" (mikrofon) + "Önce kısa seviye testi" +
  "İlk çalışmaya başla" + "Ana sayfaya git" — dört eylem; ana buton plandaki
  "İlk adım: Nefes rehberi, mikrofonsuz" satırıyla da çelişiyordu.
- Şimdi: tek büyük buton planın ilk adımı — "İlk çalışmaya başla"
  (deneyimli seviyede "Seviyemi bul"), altında yalnız "Ana sayfaya git".
  Aralık testi rotanın ses adımında, seviye testi ana sayfada duruyor.
- `ObExit.range` ve `trainer_app` dalı kaldırıldı. Testler güncellendi
  (`goal_onboarding_test`, `placement_test`). Tam pakette paralel yükte
  `range_ladder`, `range_result_share`, `warm_up` testleri düştü; tek tek /
  `-j 1` ile geçiyor, bu değişiklikle ilgisiz zamanlama kararsızlığı. Cihazda
  görülmedi.

## 2026-12-01 — Tek ses ekranı: lab girdisi kalktı, sınav istasyonu yenilendi

- `exercise_catalog.dart`: `koro_single_tone` girdisi silindi (ders "Söyle"
  adımıyla aynı işti); `strategy_batch_test` satırı kaldırıldı.
- `lesson_flow.dart`: `singPhaseLabel`, `singOutcomeLabel`,
  `singSourceLabel`, `singAttemptActive`, `singResultView` sınıf dışına
  alındı (davranış aynı), yeni istasyonla paylaşılıyor.
- `TrainerPitchSingTarget.standalone`: derssiz tek nota; aralık kuralı
  `forNode` ile aynı (yalnız oktav taşınır, `octaveShift` söyler).
- Yeni `lib/trainer/sing/sing_note_station_screen.dart`: `ExerciseHeader` +
  `PitchSingCard`, Do4 referansı, `onRoundFinished` ilk `finished`'te bir kez
  (tekrar gereken sonuç dahil). Yaşam döngüsü `inactive`'i yok sayar (iOS
  izin diyaloğu), arka plana geçince iptal eder. `mock_exam_screen.dart`
  artık bunu açıyor; `ResoniaTheme.light()` sarmalı kalktı.
- Test: `test/trainer/sing_note_station_screen_test.dart` (hedef, tek tur,
  XP yok, kurulamama nötr). Sınır: cihaz/mikrofon doğrulaması yok, puan
  kapalı. Not: ders akışındaki "Söyle" adımı `inactive`'de de iptal ediyor;
  iOS izin diyaloğunda denemeyi kesebilir (bu işte değiştirilmedi).

## 2026-12-01 — Hatırlatıcı iOS'ta hiç kurulamıyordu (düzeltme)

- Neden: `flutter_local_notifications` iOS eklentisi, izin istenmeden
  çağrılan `initialize`'a kendi izin isteğinin sonucunu döndürüyor; hiç
  izin istenmediğinde her zaman `false`. `FlutterLocalNotificationDriver`
  bunu "adaptör kullanılamıyor" sayıyor, `permission()` `unavailable`
  dönüyor ve "Hatırlat" / Ayarlar anahtarı her seferinde "Hatırlatıcı şu an
  ayarlanamadı." gösteriyordu; izin diyaloğu hiç açılmıyordu.
- Düzeltme: iOS'ta hata fırlatmayan `initialize` hazır sayılır; izin ayrı
  okunur ve yalnız kullanıcı dokununca istenir. Android yolu değişmedi.
- Test: gerçek sürücü + iOS kanal sahtesiyle `initialize → false` durumunda
  izin `unknown` (soru sorulabilir) kalıyor; düzeltme olmadan test kırılıyor.
  Format/analiz temiz; `test/infrastructure` ve `test/application` içinde
  yalnız ilgisiz, commit'lenmemiş `single_tone_session_test` vakası kırık.
- Gerçek iPhone'da izin diyaloğu ve 19:00 bildiriminin gelmesi doğrulanmadı.

## 2026-12-01 — DESIGN-47 yumuşak cam deneme

- Yeni `lib/trainer/ui/glass.dart`: `SoftHaze`, `ArcGauge` (değer null ise
  boş halka), `GlassOrb`. `Ic.clock` eklendi.
- `home_shell.dart`: `_NavBar` hap + yuvarlak düğme düzeni, dar ekranda
  seçili sekme yalnız ikon; ses modunda `GlassOrb` → `_practiseNow`.
  `_TodayHeadline`, yeniden çizilen `_TodayHero` ve `_GhostPill`
  (`today_plan`), `_SmallTile` yay göstergeli. Anahtarlar ve metinler
  (`today_begin` BigButton, "n/m tamamlandı") korundu; `_Disc` kaldırıldı.
- `stats_tab.dart` SoftHaze içinde. Egzersizler'de SoftHaze denenip
  geri alındı: radyal gradyan `VisibleTextContrastGuideline`'ı iki metinde
  1.04'e düşürdü.
- Önizleme testi `test/trainer/today_glass_preview_test.dart` (TOUR_DIR
  yoksa atlanır); ekran görüntüleri `docs/design/previews/`.
- Format temiz, analiz temiz, tam test 2372 geçti (10 atlandı). Gerçek
  cihazda gölge/blur ve orb görünümü doğrulanmadı.

## 2026-11-30 — BENCH-01 dondurulmuş ölçüt dosyasının izi

- Dondurulmuş ölçütler geçerli `frozenOn` UTC günü ve boş olmayan
  `frozenBy` beyanı ister. Hatalı tarih, yinelenen/bozuk kimlik,
  bilinmeyen metrik ve boyutu aşan dosya reddedilir. Taslak ölçütler
  hüküm üretmez. Rapor aynı okunan baytların SHA-256 özetini taşır;
  onaylayan metni rapora kopyalanmaz.
- Dosya özeti onayın doğruluğunu veya veriden önce gerçekleştiğini
  kanıtlamaz. Gerçek pilot ve kullanıcı/eğitimci onayı bekliyor.
- 29 hedefli pilot ve fixture testi geçti; format, statik analiz ve
  `git diff --check` temiz.

## 2026-11-30 — Dar ekran düzeltmesi + iOS IPA 1.0.41+41

- Kullanıcı 320 genişlikte Egzersizler alanlarının iki satıra düştüğünü
  (Sınav tek başına) ve avatarın başlıktan ayrıldığını gösterdi. Alanlar
  artık her zaman 4'lü tek satır (yalnız büyük yazı + dar ekranda 2×2);
  alan adı sığdırılıyor. Egzersizler başlığında avatar 240 px'e kadar
  başlığın yanında; Bugün selamlama satırı 270 px'e kadar tek satır.
  320/390 × 1×/2× render kontrol edildi.
- **Tam kalite:** exit 0; **2371 geçti, 9 atlandı**; format/analiz temiz.
- IPA: 1.0.40+40 → 1.0.41+41 (ilk 1.0.41 derlemesi bu düzeltme için
  durduruldu). Tanımlar aynı yoldan (beta, SUPABASE_URL + publishable key;
  Sentry DSN yok), geçici dosya silindi. `build/ios/ipa/Vocalart.ipa`
  43734774 byte, SHA-256 3db2352a…61df, Apple Distribution (L3Z9U2B39K),
  `codesign --verify --deep --strict` geçti, 1.0.41 (41). Upload yok
  (kullanıcı kararı bekleniyor), cihaz denemesi yok, commit yok.

## 2026-11-30 — ENVATO-ADAPT-02 sade plan sayfası

- **Son tam kalite:** `dart tool/quality_check.dart` exit 0; **2371 test
  geçti, 9 atlandı**; format/analiz temiz. Commit ve yeni IPA yok.
- İstek: "plan ve çalışma düzeni daha modern, daha minimal; Envato'dan
  referans bul, indir". Kullanıcı onayıyla Visualabs "Routine Tracker
  Mobile App" (.fig, 160 KB) indirildi; abonelikle otomatik lisanslandı.
  Dosya kullanıcının Envato klasöründe:
  `~/Documents/envato-designs/routine-tracker-mobile-app-…utc.zip`
  (repo dışında; projeye kopyalanmadı). Kitten görsel,
  ikon veya dosya kopyalanmadı; yalnız düzen alındı (iç önizleme +
  Envato galerisi).
- Plan sayfası kartsız düz zemin: köşede tek yumuşak daire, tarih, büyük iki
  satırlık başlık (sekmeye göre "Bugünkü planın" / "Yarınki planın" /
  "Bu haftanın planı"; büyük yazıda sığdırılır), alt çizgili metin
  sekmeleri (`plan_tabs`), tek satırlık seans seçimi (`session_*`), ince
  dikey zaman çizgisi: noktalar (bitti/şimdi/sırada), şimdiki adım açık
  mavi kartta "Şimdi" ile, diğerleri düz metin (`route_<id>`), soluk
  "Yarın" satırı, tek `today_begin`. "Çalışma düzenin" ayar listesi gibi
  sade satırlar: Seri (`streak_badge`), Bu hafta (`week_chip`), 7 günlük
  plan (`week_plan_link`), sonra günlük hedef kartı. Önceki yol çizimi,
  maskot, kart çerçevesi ve StatTile çipleri kaldırıldı.
- Ölçüm/rota/puan mantığı aynı. Render:
  `design-exports/plan-referans-2026-11-30/flutter/`.

## 2026-11-30 — Plan yolu (ENVATO-ADAPT-01b) + iOS IPA 1.0.40+40

- Plan sayfasının "Bugün" sekmesi duraklı yol oldu: seans süresi, "Bugün N
  adım · ~M dk", adımlar sağa-sola dizilmiş kartlar (anahtarlar
  `route_<id>`, aynı adımı açar), soluk "Yarın · N adım · taslak plan"
  durağı, kartları birleştiren açık mavi yol ve kesikli orta çizgi, yolun
  boş tarafında kuş, tek `today_begin` düğmesi ve 7 günlük plan bağlantısı.
  Büyük yazıda / dar ekranda düz sütuna geçer. Eski `_DailyRoute`,
  `_AgendaRow`, `_DayProgress` kaldırıldı. Ölçüm/rota mantığı aynı.
- İlk tam koşuda 5 test sabit yükseklikli durak kartının 3 satırlık notla
  taşmasıyla düştü; yolda not 2, düz sütunda 4 satıra çekildi.
- **Son tam kalite:** `dart tool/quality_check.dart` exit 0; **2371 test
  geçti, 9 atlandı**; format/analiz temiz.
- IPA: sürüm 1.0.39+39 → 1.0.40+40; tanımlar 1.0.39 ile aynı yoldan (beta
  kanal, SUPABASE_URL + publishable key; Sentry DSN yok), geçici dosya
  silindi. `build/ios/ipa/Vocalart.ipa` 43733219 byte, SHA-256
  321c4be5…c94d, Apple Distribution imzalı (L3Z9U2B39K), `codesign
  --verify --deep --strict` geçti, 1.0.40 (40). Upload, TestFlight ve
  fiziksel cihaz denemesi yok. Commit yok.

## 2026-11-30 — iOS IPA 1.0.39+39

Kullanıcı: "ipa". Sürüm 1.0.38+38 → 1.0.39+39. Kaynak: HEAD `68ee043` +
commit'lenmemiş çalışma ağacı (ENVATO-ADAPT-01 dahil; plan sayfasındaki
duraklı yol çizimi henüz yok). Tanımlar önceki `Generated.xcconfig`
kaydından geçici JSON'a (kanal beta, SUPABASE_URL + publishable key;
FLUTTER_* ayrıldı; Sentry DSN yok), derlemeden sonra silindi.
`build/ios/ipa/Vocalart.ipa` 43732913 byte, SHA-256 62e4c15f…2e82, Apple
Distribution imzalı (L3Z9U2B39K), `codesign --verify --deep --strict` geçti,
1.0.39 (39). Tam kapı aynı kaynakta 2371 test geçti + 9 skip. Upload,
TestFlight ve fiziksel cihaz denemesi yok.

## 2026-11-30 — ENVATO-ADAPT-01 Bugün / Egzersizler sade düzen

- **Son tam kalite:** `dart tool/quality_check.dart` exit 0; **2371 test
  geçti, 9 atlandı**; 671 dosya format temiz; analiz temiz. Çıktı:
  `design-exports/envato-uyarlama-2026-11-30/quality-check.txt`. (İki eski
  "kaldığın yer" testi tek teste indirildiği için sayı bir eksik.)
- Kullanıcı Envato'daki "Language Learning Mobile Apps" (kohtjefi) Figma
  kitinin düzenini seçti; yalnız yerleşim uyarlandı. Kitten görsel, ikon
  veya dosya indirilmedi/kopyalanmadı. Renk, maskot ve metin Vocalart'ın.
  HTML taslak: `design-exports/envato-uyarlama-2026-11-30/index.html`.
- **Bugün:** açık mavi sahne; avatar + selamlama + tarih/süre, açık/koyu
  düğmesi (DESIGN-22 korunuyor) ve tek takvim düğmesi (`today_details`).
  Mavi "Sıradaki çalışma" kartı: adım adı, `x/y tamamlandı`, adıma göre kuş
  ve tek `today_begin` düğmesi. Adımlar 3'lü (dar/büyük yazıda 2'li) kutu;
  her kutu kendi alt yazısını (taslak ölçüm, "Bugün yapıldı" vb.) taşır,
  anahtarlar `route_<id>`. Altında Seri ve Hızlı pratik (`today_see_all`)
  kutuları. Ses eğitimi/Koro anahtarı aynı yerde, kart görünümünde.
- **Plan sayfası:** tek kapı. Bugün/Yarın/Hafta, seans süresi, 7 günlük
  plan bağlantısı, seri/hafta/günlük hedef. "Kaldığın yerden" ve 5 hızlı
  egzersiz kartı kaldırıldı (Bugün kartı ve katalogla aynıydı).
- **Egzersizler:** açık başlık + arama (`lib_search`, ad ve alan adında,
  Türkçe büyük/küçük harf duyarsız) + Kulak/Ses/Ritim/Sınav yuvarlakları
  (`cat_<alan>`, sayılı; varsayılan Kulak). Alan içinde Ders yolları →
  Alıştırmalar → Laboratuvar (DENEYSEL/TASLAK, etiketler ve not görünür).
  Ayrı "KALDIĞIN YER" satırı kalktı; Today'in seçtiği beceri yolunda
  "Sıradaki: <ders>" yazar. Ders yolları ilerleme çubuğu gösterir.
  "Hepsi" filtresi yerine arama. Sınav alanı: deneme (Premium kilidi
  aynı) + 2/3/4 sesli YAKINDA (açılmıyor).
- Ölçüm/skor/tolerans/rota/kayıt/izin mantığına dokunulmadı; `todaySteps`,
  `beginTodayRoute`, katalog hedefleri aynı.
- Testler yeni düzene uyarlandı (kategori/arama, kaldırılan satırlar, plan
  bağlantısı, deneme sınavı alanı, tur adımları). Tek ekran testi
  (`mobile_hierarchy_test`) görüntüden önce görselleri önbelleğe alıyor.
  320/390 genişlik, 1×/2× yazı render'ı:
  `design-exports/envato-uyarlama-2026-11-30/flutter/`. Büyük yazıda
  selamlama ve başlık satırı düğmeleri üst satıra alıyor; tek kelimelik
  başlık sığdırılıyor. Koyu mod yalnız HTML taslakta görüldü.
- Fiziksel cihaz, VoiceOver/TalkBack ve kullanıcı pilotu yapılmadı.
  Commit/push yok. `.claude/launch.json`'a taslak önizleme sunucusu eklendi.

## 2026-11-30 — MOBILE-IA-01 Bugün / Egzersizler bilgi hiyerarşisi

- **Son tam kalite:** `dart tool/quality_check.dart` başarılı (exit 0).
  Mevcut checkout'ta **2372 test geçti, 9 atlandı**; 671 dosya read-only
  format kontrolünde değişiklik yok; `flutter analyze --no-pub` temiz.
  `git diff --check` temiz. Son komut çıktısı görsel kanıt klasöründeki
  `quality-check.txt` dosyasında.
- Ekran/yol envanteri ve tekrarlanan girişler:
  `docs/product/MOBILE_HIERARCHY_2026-11-30.md`.
- `StudyPageHeader` / `StudyDetailLink` ortak bileşenleri. Bugün'de sıradaki
  çalışma, ilerleme ve başlat düğmesi listeden önce. Plan zaman sekmeleri,
  seans seçimi, kaldığın yer/hızlı egzersizler ve rutin ayrı detay ekranında;
  store değişiklikleri orada da izleniyor. Haftalık plan bağlantısı korunuyor.
- Egzersizler'in yinelenen büyük selamlama/takvimi kaldırıldı; mevcut
  kategoriler, katalog, tekrar, aralık testi, deneme ve kapalı kayıt durumu
  korundu. Üç alt sekme ve mavi kimlik aynı. Büyük yazıda zaman seçenekleri,
  ikincil bağlantılar ve kabuk navigasyon metinleri sarılıyor.
- Bugün maskotu küçük avatar; mevcut aç/kapat tercihi korunuyor.
  Gelişim ekranının içeriği ve koro davranışları değiştirilmedi.
- Ölçüm/skor/tolerans/recording/izin mantığına değişiklik yok; akor
  placeholder kapısı açılmadı. Commit/push/deploy yapılmadı.
- Yeni `mobile_hierarchy_test.dart`: 390×844 / 320×640, 1× / 2× yazıyla
  Bugün, ayrıntı ve kataloğun baştan sona kaydırılması; boş geçmiş ve bitmiş
  hazırlıkta yönlendirme/disabled CTA/puan üretmeme. Gerçek fontlarla
  render; örnek veri + sessiz adapter, fiziksel cihaz kanıtı değildir.
- 16 hedefli plan/seans/layout testi; son avatar/layout/paylaşım regresyon
  koşusunda 15 test geçti. İlk tam koşu sırasında eski/yeni metin beklentisi
  uyuşmazlığı ve maskotun kaldırılması yakalandı; düzeltildi. Paylaşım
  testindeki zaman aşımı tekrar koşusunda geçti; paylaşım kodu değiştirilmedi.
  Eski “SANA ÖZEL” başlığını bekleyen rota testi yeni metne uyarlandı;
  ilgili dosyadaki 10 test yeniden geçti.
- Önce/sonra PNG ve yan yana karşılaştırmalar:
  `design-exports/mobile-hierarchy-2026-11-30/`. Önceki 320/2 Bugün kontrolü,
  düğme henüz oluşturulmuş alanda olmadığı için durdu; taşma değildir.
  O kombinasyonun önceki Egzersizler PNG'si yoktur; karşılaştırma 390/1'dir.
- Fiziksel iOS/Android, gerçek mikrofon, VoiceOver/TalkBack ve kullanıcı
  pilotu yapılmadı. Bu sonuçlar öğrenme/ölçüm doğruluğu veya yayın kabulü değil.

## 2026-11-30 — BENCH-01 rapor kapısı

- Protokoldeki 100 insan holdout kaydı alt sınırı karar yoluna taşındı:
  daha az örnekte dondurulmuş ölçütün Wilson aralığı güçlü görünse de
  PASS/FAIL yok. Development, sentetik ve enstrüman kayıtları bu
  sayıya eklenmez. Rapor ayrı holdout grup sayısını gösterir ve Wilson
  aralıklarının katılımcı içi kümelenmeye göre düzeltilmediğini belirtir.
- Testler kod yolu için sentetik örnek kullanır. Gerçek kayıtlar,
  rıza/etiket doğrulaması ve kullanıcı-eğitimci ölçüt dondurma kararı yok.
- Pilot ve fixture için 41 hedefli test geçti; statik analiz, format ve
  `git diff --check` temiz.

## 2026-11-30 — CAL-03b gözlem dosyası için yerel araç

- `tool/benchmark/latency_observation_report.dart` stdin üzerinden en
  çok 128 KiB UTF-8 JSON okuyor; 192 olay sınırı ve CAL-03a'nın 64 çift
  sınırı korunuyor. Çift, bağlam ve kesinti olayları sırasıyla işleniyor.
  Yanlış alan/tip/sürüm ya da geçersiz tarih tanı üretmiyor; anlamsal
  iptal tanısız neden kodu döndürüyor. Rapor ham olay veya ses taşımıyor.
- `deviceVerified: false` ve `correctionEnabled: false` sabit.
  Fiziksel sağlayıcı, gerçek ölçüm, zaman eşleme ve cihaz kabulü yok.
- 45 hedefli test geçti; statik analiz ve format temiz. Yerel komut
  denemesinde boş sentetik seri yetersiz örnek olarak raporlandı.

## 2026-11-30 — CAL-03b tekrar farkı

- `LatencyRepeatComparison` açık, iptal edilmiş, yinelenen kimlikli,
  kronolojisi bozuk veya yöntem/kaynak/route/rate uyumsuz serileri ayırıyor.
  Ayrı monoton saat kimlikleri olabilir: zaman damgaları seriler arasında
  çıkarılmıyor. Kararlı çiftte yalnız medyan farkı veriliyor; yetersiz
  veya kararsız çiftte tanılar korunuyor, fark yayınlanmıyor.
- Sentetik doğrulama; fiziksel bağımsızlık, aynı cihaz/kurulum ve saat
  belirsizliğini kanıtlamaz. Count-in ve ritim düzeltmesi kapalı.
- 5 yeni, toplam 40 hedefli test geçti; statik analiz, format ve
  `git diff --check` temiz.

## 2026-11-29 — CAL-03b yerel gözlem oturumu

- `LatencyMeasurementSession`, ölçüm kimliğini ve ortak saat/route/rate
  bağlamını her gözlemde doğruluyor; dokunma ile loopback gözlemlerini
  karıştırmıyor. Çakışan, yanlış saatli, planlanan veya bütçeyi aşan olay
  temiz başlangıcı kurtarmıyor; seri iptal ediliyor. Geçerli oturum
  CAL-03a tanı istatistiğiyle kapanıyor ve ham çiftleri bırakıyor.
- 14 yeni sentetik test, estimator ile toplam 35 hedefli test geçti;
  statik analiz, hedefli format ve Git diff kontrolü temiz.
  Fiziksel zaman damgası sağlayıcısı, bağımsız tekrar, belirsizlik ve cihaz
  raporu yok; ritim düzeltmesi ve count-in kapısı değişmedi.

## 2026-11-29 — SESSION-01 tekrar dinlemede ses kesintisi

- Ders sarmalayıcısı tek kesinti akışı üzerinden kendi oynatıcı hazırlığını
  geçersiz kılıyor. Tekrar dinleme sırasında ses odağı kaybolursa oynatıcı
  duruyor, bellek kaydı ve bekleyen tekrar dinleme komutları iptal oluyor.
  Aktif kayıt ve analiz kesintisini iç koordinatör yönetmeye devam ediyor.
- Geciken oynatıcıda ses yolu değişimi ve tamamlanmamış tekrar dinlemede
  ses odağı kaybı için iki regresyon. Tanı sonucu, skor ve ağ davranışı
  değişmedi; fiziksel cihaz doğrulaması yapılmadı.
- Tek ses controller ve ders widget'ları dahil 57 hedefli test geçti;
  `flutter analyze --no-pub`, hedefli format ve `git diff --check` temiz.

## 2026-11-28 — RANGE-MARKER canlı takip noktası köprüleme

- Kullanıcı: ses aralığı testinde ses çıksa da küçük takip noktası bazen
  görünmüyor. Neden: nokta yalnız son 120 ms içinde perdeli YIN tahmini
  ve ~-51 dBFS üstü seviye varken çiziliyordu; 150 ms boşlukta takip
  sıfırlanıyordu. Nefesli/ünsüz geçişler ve iOS ses işleme kesintileri
  noktayı söndürüyordu.
- `particle_flow.dart`: `liveMarkerPresence` (1 = taze tahmin, 0.55 =
  350 ms'ye kadar köprülenen boşluk, 0 = yok); köprüde nokta son
  konumunda soluk kalır, hareket/kilit/tutma yalnız taze tahminde ilerler.
  Sıfırlama 0.15 → 0.45 s. Görüntü amaçlı; kayıt analizi, eşleşme, puan
  ve rubrik değişmedi.
- `particle_flow_test.dart`: 3 yeni birim testi. Tam
  `dart tool/quality_check.dart`: format temiz, analiz temiz, **2341
  geçti, 9 atlandı**. Fiziksel cihaz/mikrofon doğrulaması yok.

## 2026-11-28 — SESSION-01 ders kaydı tekrar dinleme yaşam döngüsü

- Trainer tek ses sarmalayıcısında tekrar dinleme, referans, stop ve close
  oynatıcı komutları sıralandı; sesin tamamlanması kuyruğa alınmıyor.
  İptal, yeni denemenin hazırlığını geçersizleştirir ve bellekteki tekrar
  dinleme kaydını kaldırır. Kapanıştan dönen PCM yeniden tutulmaz.
- Sahte geciken oynatıcı ve PCM okuması regresyonları: hazırlık iptali
  sonrası mikrofon açılmaz; okuma sırasında route kesintisinde analiz veya
  tekrar dinleme oluşmaz. 55 hedefli test geçti. Skor, history ve upload
  değişmedi; fiziksel oynatıcı/mikrofon doğrulanmadı.
- Tam `dart tool/quality_check.dart`: 663 dosyada format değişmedi,
  statik analiz temiz, **2338 geçti, 9 atlandı**.

## 2026-11-28 — iOS IPA 1.0.38+38

Kullanıcı: "ipa oluştur testflight için". Sürüm 1.0.38+38 (pubspec'te hazırdı).
Kaynak: HEAD `68ee043` + commit'lenmemiş çalışma ağacı. Tanımlar önceki
`Generated.xcconfig` kaydından geçici JSON'a (kanal beta, SUPABASE_URL +
publishable key; FLUTTER_* ayrıldı; Sentry DSN yok), sonra silindi. İlk
export Xcode hesabı/Distribution sertifikası olmadığı için düştü; kullanıcı
Xcode'a giriş yaptıktan sonra `xcodebuild -exportArchive
-allowProvisioningUpdates` ile aynı arşivden alındı.
`build/ios/ipa/Vocalart.ipa` 43731375 byte, SHA-256 af37f659…fbca, Apple
Distribution imzalı (L3Z9U2B39K), `codesign --verify --deep --strict` geçti,
1.0.38 (38). Tam kapı aynı kaynakta 2337 test geçti + 9 skip. Upload,
TestFlight ve fiziksel cihaz denemesi yok.

## 2026-11-28 — DESIGN-46 Ders sonu kartı

- İstek: kullanıcının referans görseli (lacivert çerçevede beyaz kart, kupalı
  maskot, "doğru / yakın / yanlış" kutuları, Devam, "Hatalara bak").
- `session_end.dart`: üstteki başlık + skor halkası yerine `_ResultCard`:
  lacivert çerçeve (koyu paletin `heroFrom/heroTo`, iki temada da), beyaz kart,
  maskot (132), hüküm, ders adı, not, üç sayı kutusu, "%X ilk denemede doğru"
  satırı ve "Hatalara bak" (`session_mistakes`, ilk denemede kaçan sesleri alt
  sayfada listeler). `_ScoreRing` kaldırıldı. Kanıt kartı, sonraki adım,
  günlük hedef, ayrıntılar ve alt butonlar aynı kaldı.
- "Yakın" eklenmedi: dinleme soruları ikili (ilk deneme doğru/yanlış) ve
  rubrik kullanıcı kararı olmadan değişmez. Ortadaki kutu **"2. denemede"**:
  `AnswerRecord.recovered` (yalnız görüntü), `QuizView._right` ilk denemesi
  kaçan soruda sonradan doğru bulunca işaretler. `correct` false kalır; puan,
  istatistik, XP ve ilerleme yine yalnız ilk denemeyi sayar.
- Testler: `result_language_test` (üç sayı, Hatalara bak sayfası, 2. denemede
  ilk deneme oranını yükseltmez), `trainer_route_test` güncellendi.
- Görsel: ekran turu PNG'si (`screenshot_tour_test`) incelendi. Simülatör,
  fiziksel cihaz ve koyu tema görsel kontrolü yapılmadı.
- Kalite: `dart tool/quality_check.dart` geçti (2337 test + 9 skip).
- Tasarım dili uyum turu (`docs/DESIGN_LANGUAGE.md` §2–3): sonuç kartının
  bulanık gölgesi kalktı (durum kartı gölgesiz); "yanlış" kutusu kırmızı
  yerine mercan (`coralDeep`/`coralSoft`, yanlışın rengi); alt başlık
  referanstaki gibi `muted`. Dokunulabilen "Sonraki adım" artık `DeckCard`
  (sert kenar), bilgi veren hali düz `AppCard`; anahtarlar (`session_next`,
  `retry_missed`) korundu. Kanıt ve günlük hedef kartları Bugün ile aynı
  (radius 20, çizgisiz); bloklar arası boşluk eşitlendi. Ekran turu PNG'leri
  yeniden incelendi; kalite kontrolü yine geçti (2337 test + 9 skip).
  Simülatör, cihaz ve koyu tema görsel kontrolü yok.

## 2026-11-28 — DESIGN-EX10b Bugün ekranı Egzersizler diliyle

- İstek: Bugün ekranı Egzersizler sekmesini referans alsın (tasarım bütünlüğü).
- `home_shell.dart`: ses modunda ilk sekmede mod çubuğu (wordmark + Ses/Koro)
  mavi sahnede (`_StageBehind`, açık durum çubuğu); `_ModeBar.onStage` açık
  wordmark, yarı saydam ray, kart rengi başparmak. `VocalartWordmark.color`.
- `PlayTab`: `PageGlow` yerine mavi sahne + mercan daire; tarih, selam,
  maskot, görünüm/profil düğmeleri. Plan (`_PlanTabs`) tek beyaz kartta,
  mavinin alt kenarına biner (Transform değil: kartın arkasında 44 px mavi
  şerit; Transform kartın üstünü dokunulamaz yapıyordu, DESIGN-44 testi
  yakaladı). `HeroCard` kalktı; adım satırları kanvas/`primarySoft` + mavi
  kenar; ilerleme rayı `line`.
- "Kaldığın yerden" `ExerciseRow`; "Hızlı egzersizler" `StageSquare`
  (Egzersizler kareleriyle aynı yüzler: primary, coralDeep, green, warn,
  magenta). Anahtarlar (`quick_*`, `quick_share_*`, `today_resume`,
  `route_*`, `plan_*`, `today_begin`) korunur.
- Simülatörde (iPhone 17 Pro, İngilizce) görüldü: başlık, Yarın sekmesi
  dokunuşu, satırlar ve kareler. Ardından günlük hedef ve hatırlatma
  kartları da çerçevesiz (`AppCard.hairline: false`, radius 20; diğer
  `AppCard` kullanımları değişmedi), simülatörde görüldü. Mod çubuğu kaydırmada
  sabit kalır. Fiziksel cihaz ve koyu tema görsel kontrolü yok (koyu tema
  erişilebilirlik denetiminden geçti).
- Kalite: `dart tool/quality_check.dart` geçti (2336 test + 9 skip).

## 2026-11-28 — DESIGN-EX10 Egzersizler sayfası: 10 tasarım çalışması

- Kaynak: kullanıcının `~/Documents/envato-designs` kitleri (Music Education,
  Tech Education & Learning, Click Learning, Geniuses, Music App). .fig/.sketch
  önizlemeleri ve SVG'ler yalnız referans olarak incelendi; kit görseli, fontu
  veya ikonu kopyalanmadı. Özgün yorum, `TC`/`TT` tokenları ve Manrope/Inter.
- `koro/exercise_catalog.dart`: `KoroHub`'ın egzersiz listesi, `_push`
  (canlı ses/cihaz kapısı), deneme sınavı Premium kilidi, ses aralığı, tekrar
  ve "kaldığın yer" verisi ortak dosyaya çıkarıldı (`ExerciseArea`,
  `ExerciseEntry`, `exerciseEntries`, `ContinueInfo`, `rangeLabel`). `KoroHub`
  görünümü ve anahtarları değişmedi; mevcut 42 sekme testi geçti.
- `koro/exercise_designs/`: 10 çalışma (Vitrin, Çalma listesi, Pano,
  Görevler, Pastel deste, Konular, Mavi sahne, Haftalık şerit, Göz at,
  Kompakt liste) + `ExerciseDesignGallery` seçicisi. Hepsi gerçek kataloğu
  okur, üretim anahtarlarını (`skill_*`, `koro_*`, `lib_*`, `cat_*`) korur.
  Kitlerdeki fiyat/puan/sıralama/süre grafikleri yerine yalnız kayıtlı
  değerler (biten ders, `mastery`, `dueReview`, `koroRange`); DENEYSEL/TASLAK/
  DİNLEME etiketleri, taslak notu ve tıklanmaz "2/3/4 sesli tekrar · YAKINDA"
  her çalışmada var. Haftalık şerit yalnız `days[].sessions` olan güne nokta koyar.
- `lib/exercise_gallery.dart`: bağımsız giriş (`flutter run -t
  lib/exercise_gallery.dart`), bellek store'u + örnek ilerleme (birkaç ders,
  ses aralığı); kaydetmez, ses/mikrofon yok. Üretim sekmesine bağlı değil.
- `test/trainer/exercise_designs_test.dart`: 10 × (açık, koyu, 320 px/2×
  yazı) hatasız; yol açma, aralık + deneme sınavı görünürlüğü, seçici;
  `EXERCISE_DESIGNS` ile PNG dışa aktarımı.
- Çıktı: `design-exports/egzersizler-10-2026-11-28/` (20 PNG açık/koyu,
  `index.html` karşılaştırma). Örnek veridir, cihaz görüntüsü değildir.
- Kalite: `dart tool/quality_check.dart` geçti; 2331 test + 9 skip, format ve
  analiz temiz. Fiziksel cihaz, ekran okuyucu ve kullanıcı seçimi açık;
  commit yok.

- **Seçim (aynı gün):** kullanıcı 08'in başlığını (mavi selam + haftalık
  şerit kartı) ve 07'nin alt kısmını (Kategori kareleri + liste satırları)
  istedi. `koro/exercise_tab_parts.dart`: `WeekHeader`, `CategorySquare`,
  `ExerciseRow`. `KoroHub` artık bunlarla çiziliyor: Kulak/Ritim/Ses/Hepsi
  kareleri (`cat_*`, sınav karesi yok), alan blokları (`area_*`), "Kaldığın
  yer" (`lib_continue_go`), tekrar, ses aralığı ve deneme sınavı satırları,
  YAKINDA ve taslak notu korunur. Kare renkleri kontrast için `primary`,
  `coralDeep`, `green`, `warn` (çalışma 07'deki teal/amber 3:1 altındaydı).
  Maskotlu menzil/sınav kartları satıra dönüştü. Haftanın günü noktası yalnız
  `days[].sessions > 0`. Tam kapı: 2331 geçti, 9 atlandı; erişilebilirlik
  denetimi açık/koyu geçti. Simülatörde (iPhone 17 Pro, İngilizce) görüldü:
  sekme, başlık, Ritim filtresi; mavi başlıkta durum çubuğu siyah kalıyordu,
  `WeekHeader` `AnnotatedRegion` ile açık stile çevrildi. Fiziksel cihaz yok.

## 2026-11-28 — DESIGN-45 saat ekranı kalıpları

- `ui/audio_reactive_orb.dart`: `OrbStyle { rings, dots }` ve
  `_DotHaloPainter` (nokta halkaları, düz çekirdek, `travel` saatine bağlı
  dışa dalga, seviye halkayı genişletir). Faz renkleri, EMA ve Reduce Motion
  yolu aynı. `pitch_sing_card` ve `range_test` `OrbStyle.dots` kullanır.
- `stats/streak_screen.dart`: hero'da 56 pt sayı + "gün" birimi;
  `StreakMatrix` (son 28 gün, `xpOn`/`dailyXpGoal` payıyla 3 ton,
  sessiz gün `primarySoft`, boş gün halka, bugün `ink` halka). Ay takvimi
  korunur.
- `ui/dissolve_on_done.dart` (yeni): `done` false→true geçişinde bir kez,
  rota öndeyken ~0.9 sn noktalara dağılma; ilk build/Reduce Motion'da yok.
  `home_shell` `_AgendaRow` bununla sarıldı.
- Test: `dissolve_on_done_test` (4), `daily_goals_test` matris + ton testi.
  Tam kapı: 2336 geçti, 9 atlandı.
- Sınır: görsel kanıt yalnız test render'ı (maskot görseli testte boş);
  simülatör ve fiziksel cihaz yok. Kopyalanan görsel/asset yok.

## 2026-11-28 — DESIGN-44 zaman sekmeli plan (U1)

- `home/home_shell.dart`: `PlayTab` içinde `_DailyRoute` yerine `_PlanTabs`;
  `Segmented<int>` (`plan_tabs`): Bugün · n (canlı `todaySteps`), Yarın · n
  (`weekPlan` taslağının 2. günü, `WeekPlanScreen.stepNames`), Bu hafta.
  Bugün = mevcut kart aynen; Yarın = `plan_tomorrow` kartı (gün, hedef,
  adımlar, "Taslak plan" satırı); Bu hafta = `plan_week` + `WeekPlanList`.
  Seçim kalıcı değil.
- `home/week_plan_screen.dart`: 7 günlük liste `WeekPlanList` olarak ayrıldı
  (ekran ve sekme ortak); `weekday` herkese açık.
- Test: `week_plan_and_retest_test` sekme geçişi testi. Tam kod kapısı:
  2289 geçti, 8 atlandı (bu koşuda `range_ladder_test` de geçti).
- Simülatör: üç sekme görüldü. Not: Bugün sayısı canlı adımlar, Yarın sayısı
  taslak adım adları (zayıf beceri adımı "veri varsa" olarak sayılır).
- Kalıcı uyarı: `range_ladder_test` "play-and-listen" tam koşularda 3 kez
  düştü, tek başına geçiyor; bu işlerle ilgisiz, ayrıca bakılmalı.

## 2026-11-28 — DESIGN-43 alkışta maskot yok + Tech Education UX örnekleri

- `koro/clap_rhythm.dart`: dinleme adımındaki `ClapBird` dalı, `_birdClock`,
  `_played` ve maskot importları kaldırıldı; referansı `ClapStage` elleri
  alkışlar. Hazır ipucu tek: "Eller alkışlar, sonra sıra sende."
  `clapLeadInMs` (oynatma öncesi sessizlik) korunur. `ClapBird` yalnız
  `dev/mascot_preview.dart` ve kendi testinde.
- `test/trainer/clap_streak_test.dart`: kuş testi "eller, kuş değil" testiyle
  değişti.
- Tasarım: tuvalde "UX örnekleri" sayfası, Tech Education kitinden 6 kalıp
  (zaman sekmeli plan, düşüşte nazik dürtme, bu/geçen hafta grafiği, seviye
  filtresi + halkalı ilerleme, koro mini görselli özet, dönem sekmeli
  sıralama) ve her biri için açıklama notu. Koda uygulanmadı.

## 2026-11-28 — DESIGN-42 ritim ve alkış ekranları

- Tasarım: claude.ai Design tuvali, "Ritim & Alkış" sayfası R01–R11 (özel).
- `koro/clap_rhythm.dart`: `_PhaseStrip` üç eşit hap (şimdi `TC.sun`,
  biten `TC.navPill` + tik, gelecek beyaz); sahne `Container`
  (`clap_stage`, `TC.deckTints[0]`, 28 radius) içinde `ClapStage`/`ClapBird`/
  `ApplauseBurst` ve stil çipi; yeni `clap_rail` kartı başlık + alkış/BPM +
  vuruşlar/karşılaştırma/sayım; `clap_status` TT.h2; hazırda `clap_mic_note`
  (bilgi sayfasındaki cümle); `_ClapMetrics` beyaz, `_MetricCount` nötr
  kutucuk + renk noktası. Tüm eski anahtarlar korunur; `ExerciseHeader` aynı.
- `koro/dictation.dart`: talimat paragrafı yerine TT.h3 soru; seçenek harf
  rozeti, doğru/yanlış kenar + rozet ikon (yeşil/mercan, tek anlam).
- `features/rhythm_imitation/rhythm_imitation_screen.dart`: `_TapPad`
  yuvarlak disk (`TC.deckTints[1]`), ikon beyaz diskte, metin daire içinde
  içerden boşluklu; `Listener` tüm satırı kapsar (dokunma alanı küçülmedi).
- `koro/koro_hub.dart`: `_PracticeTile` `TC.deckTints` + `IconDisc`, 22 radius.
- Belgeler: `DESIGN.md` Rhythm Stage, `docs/DESIGN_LANGUAGE.md` DESIGN-42.
- Kontrol: hedefli testler (clap_stage, clap_streak, clap_and_language,
  accessibility_guidelines, dictation, rhythm_imitation_screen) geçti. İlk tam
  koşuda `range_ladder_test` "play-and-listen" bir kez düştü; tek başına 3/3
  geçti (ritimle ilgisiz, yük altında kararsız).
- Sınır: alkışın canlı adımları ve sonuç simülatörde görülmedi; koyu mod
  görülmedi; "Farkı dinle" ve yeni ipucu metinleri yapılmadı.
- Tam kod kapısı (ikinci koşu): 2286 geçti, 8 atlandı.

## 2026-11-28 — SESSION-01 bekleyen ses komutları ve iptal

- Tek ses koordinatörü native medya komutlarını sıralıyor; izin diyaloğu,
  playback bitişi ve DSP kuyruğu tutmuyor. İptal bekleyen kayıt başlangıcı
  tamamlanınca siliyor. Kapanış okuma bitmeden kaynağı kapatmıyor, tekrarlanan
  kapanış çağrıları aynı işi bekliyor. Geç PCM ve hatalar epoch ile eleniyor.
- Dört regresyon: geciken başlangıçta iptal, okuma sırasında kapanış,
  playback fazı bildirimi içinde iptal ve boşta temizlik sırasında yeni
  denemenin engellenmesi. Ezgi ve ders tek ses akışları da hedefli koşuda.
- 70 hedefli test geçti. Tam `dart tool/quality_check.dart`: 643 dosyada
  format değişmedi, statik analiz temiz; **2286 geçti, 8 atlandı**.

## 2026-11-28 — DESIGN-41 karma sentez

- Kaynak: 5 Envato kiti (müzik eğitimi, müzik çalar, İngilizce öğrenme, Geniuses,
  Click Learning) → claude.ai Design tuvalinde 10 karma maket (özel). Kullanıcı
  "ortak sentez"i seçti.
- `TrainerPalette.deckTints` (açık: #DDEEFF, #ECE6FA, #DDF1F5, #F5EDE2; koyu:
  #1A3A66, #2C2D5A, #163E4A, #3A3328), `TC.deckTints`. Nane/şeftali/gül yok.
- Kit: `IconDisc` (beyaz disk ikon), `StatTile(pastel:)` kompakt pastel yüz.
- `mascot_catalog.dart`: `MascotAvatar` (44 pt, navPill disk, `MascotState.welcome`).
- `home_shell.dart`: `_QuickCard` pastel + `IconDisc`; `_StreakChip`/`_WeekChip`
  pastel; Bugün başlığında avatar (`today_avatar`, maskot kapalıysa boşluksuz);
  `_DailyRoute` hero maskotu kaldırıldı; `_NavBar` yüzen hap (12 px yan, 8 px alt,
  26 px radius, hairline, gölgesiz; `bottomNavigationBar` yuvasında).
- `stats_tab.dart` `_WeekChart`: 60 px soluk ray + 10 px yuvarlak çubuk, bugün
  sayısı ink hapta. Hâlâ soru sayısı; süre ölçülmediği için gösterilmez.
- Belgeler: `DESIGN.md` (token, Deck Tints, nav, maskot anı), `docs/DESIGN_LANGUAGE.md`
  DESIGN-41.
- Kontrol: `dart tool/quality_check.dart` → 2282 geçti, 8 atlandı.
- Sınır: cihaz/ekran turu yok; 04 çalar, koro şefi, quiz, ders detayı ve giriş
  maketleri uygulanmadı.

## 2026-11-28 — DESIGN-ALT ekran alternatifleri (yalnız maket)

- 11 ekran ailesi için üç yön maketlendi: A Porte (nota kâğıdı, Newsreader + Figtree),
  B Akort (akort cihazı paneli, Archivo), C Sahne (çivit sahne bandı + sarı eylem,
  Unbounded + Onest). Her aile mevcut tur kareleriyle yan yana; claude.ai Design
  tuvalinde, özel. Flutter koduna uygulanmadı; seçim bekliyor.
- Korunan kurallar: renklerin tek anlamı, quizde nota rengi yok, "ölçülmedi"/taslak/
  mikrofon/gizlilik satırları görünür, sahte veri yok.
- Tur notu: `choir_screenshot_tour_test` 30 kareyi ürettikten sonra sonda hata veriyor;
  bireysel tur `lesson_next` anahtarında erken bitiyor. İkisi de ayrıca bakılacak.

## 2026-11-28 — UX-MOTION-03 tek hareket token seti ve UX-PRESS-01 Pressable

- Tek token kaynağı `ResoniaMotion` (`lib/app/theme/resonia_theme.dart`):
  `press 120`, `quick 180`, `enter 240`, `step 260`, `medium 280`,
  `slow 420`, `celebrate 400`, `typing 250` ms; `stagger`/`maxStagger`,
  `curve` (easeOutCubic), `spring`, `pressScale 0.97`, `delayFor()`,
  `of(context, d)` (azaltılmış harekette sıfır). `trainer/ui/motion.dart`
  içindeki ayrı `Motion` sınıfı silindi; 16 kullanım taşındı.
- Yeniden ayar (sık görülen hareket 300 ms altında):
  - Giriş 360 → 240, adım geçişi 380 → 260, rehber "yazıyor" 420 → 250 ms.
  - `PopIn`: `elasticOut` ile 0.2'den 520 ms yerine `spring` ile 0.9'dan 280 ms.
  - `Bump` 420 → 240 ms; konuşan maskot geçişi 320 → 280, satır 200 → 180 ms.
  - Şarkı kutlaması: `elasticOut` 0.4 → `easeOutBack` 0.85, 400 ms.
- Yeni `Pressable` (`lib/app/ui/pressable.dart`): parmak takibi, `squeeze`
  / `sink` / `none` hissi, yalnız transform (düzen kaymaz), haptik ayarına
  bağlı `pressHaptic` (selectionClick), azaltılmış harekette anında.
  `PressSink` bir parçayı ayrı batırmak için.
- Taşınanlar: `BigButton` (squeeze; eğrisiz linear 90 ms yerine
  easeOut 120 ms), `DeckCard` (sink), `ChunkyButton` (sink; `margin`
  animasyonu kalktı, basılıyken 4 px düzen sıçraması gitti), beceri yolu
  düğümü (yalnız disk batıyor; `Stack` yüksekliği artık sabit).
- Davranış farkı: trainer `BigButton`/`DeckCard` haptiği artık Ayarlar'daki
  haptik tercihine uyuyor (önce `tapHaptic()` koşulsuzdu). Eski ağaçta
  `lightImpact` yerine `selectionClick`.
- `tapHaptic(context)` artık `pressHaptic`'e gidiyor: trainer'daki 19
  çağrının hepsi (ayarlar, ana kabuk, ders, quiz, koro, pratik) haptik
  tercihine uyuyor. `pressHaptic` ayarı abone olmadan okuyor (dokunma
  işleyicisinde rebuild bağımlılığı kaydetmez).
- UI geçiş süreleri token'a taşındı (30 yer, 15 dosya): renk/durum
  değişimleri `quick`, öğe ve vurgu `enter`, panel boyu/kaydırma/cevap
  açılışı/sallanma `medium`, ilerleme dolumu `slow`, şarkı kutlaması
  `celebrate`, alkış sayacı `press`. Belirgin hızlananlar: quiz cevap
  açılışı 420 → 280, `Shake` 360 → 280, rehber köşesi 380 → 260, günlük
  hedef dolumu 500 → 420 ms. Bilerek dokunulmayanlar: zamanlayıcılar ve
  `Future.delayed` akış beklemeleri, ritim/ses senkron süreleri (dokunma
  pedi nabzı dahil), sonsuz döngü periyotları, maskot klip uzunlukları,
  canlı ölçüm takibi (perde işaretçisi, seviye ölçer, nefes küresi) ve
  nadir orkestra anları (podyum, seans sonu, radar, aralık testi flaşı,
  kutlama katmanları).
- Reduced-motion okuması tek yolda: 16 dosyadaki 19 doğrudan okuma
  (`MediaQuery.disableAnimationsOf`, `maybeDisableAnimationsOf ?? false`,
  `maybeOf(context)?.disableAnimations`) `ResoniaMotion.reduced(context)`
  oldu. Liderlik tablosu ve podyum artık tüm MediaQuery'ye değil yalnız bu
  ayara abone (klavye/döndürmede gereksiz rebuild yok); MediaQuery'siz
  bağlamda atmak yerine `false` döner.
- Testler: yeni `test/app/pressable_test.dart` (6). `deck_card_test`
  kart konumunu widget alanı yerine ekrandaki konumdan ölçüyor.
- DESIGN.md hareket ve basma kuralı güncellendi.
- Tam koşu (token + Pressable + haptik + süre + reduced-motion sonrası): format ve analiz temiz, **2282 geçti + 8 skip**. Simülatörde (iPhone 17 Pro, iOS 26.5) derlenip açıldı. Yalnız test ortamı; cihazda hissedilmedi.

## 2026-11-27 — DESIGN-40 alkış/ritim animasyonları ve öğrenim ekranları

- Alkış ekranı (`clap_rhythm.dart`, `clap_stage.dart`):
  - Sahne yüksekliği sabit (`w*0.56`).
  - Painter sahneye kırpılıyor.
  - Boş halkanın yerinde zemin gölgesi ve yalnız vuruş anında parlama var.
  - Ses halkaları ellerin arkasında, daha küçük.
  - Ellerin dinlenme aralığı daraldı.
  - `_PhaseChip` dolgu ve yazı rengini birlikte değiştiriyor.
  - Sayımda başlık "Hazır ol" (test güncellendi).
  - Stil çipi yalnız hazırlık adımında; sonuç düğmenin üstüne sığıyor.
  - Vuruş noktası vurulunca büyüyüp oturuyor.
- `ApplauseBurst` yeni parametreler aldı: `showBadge`, `scale`, `onClap`. Alkış ekranı rozetsiz, `scale: 0.42` ve `ClipRect` ile kullanıyor; her alkışta eller vuruyor.
- `RhythmTrack` artık durumlu: değerlendirilen çiftler 650 ms içinde soldan sağa çiziliyor; azaltılmış harekette anında.
- Beceri yolu (`skill_screen.dart`) `_Rail` ve `_Marker` kullanıyor; yalnız sıradaki ders `AppCard`. Anahtarlar ve semantik etiketler aynı kaldı.
- Giriş slaytı ve `LessonHero` kartsız ve açık düzende.
- Testler:
  - `path_celebration_test`: kilitli satır `ensureVisible` ile tam görünür yapılıyor.
  - `progress_cues_test`: yeni etiket metni.
  - Ekran turu artık "Anlat" ve "Söyle" sayfalarını da çekiyor.
- Tam `dart tool/quality_check.dart`: **2276 geçti + 8 skip**.
- 1,3× tur: yalnız önceden var olan radar etiketi taşması.
- Yalnız test ortamı; cihazda görülmedi.

## 2026-11-27 — DESIGN-39b az yazı ikinci tur

- Egzersizler: dokuz kart alt yazısı kısaldı (ör. "2 dk · mikrofonsuz",
  "Aksak ritimler dahil"), tek satır. Ders "Önce sesi dinle" ikinci satırı
  ve alkış hazırlığındaki "dört sayarım" kalktı.
- Koro: Ses aralığı sıralaması, Haftalık koro ligi, Festivaller,
  Kaynaklar ve koro kulağı satırlarının alt yazıları; kaynak türü
  ipuçları ve `libraryHint` kalktı (getter'lar silindi). Durum taşıyan
  alt satırlar (etkinlik sayısı, bekleyen kayıt) kaldı. Paket paylaşma
  satırı, "Tek telefon yeter" ve "Eşlikle öğrenme" kısaldı.
- Ölçüm/DENEYSEL/TASLAK etiketleri ve Sınav bölümündeki "puan değil"
  dipnotu korundu.
- Tam `dart tool/quality_check.dart`: format ve analiz temiz,
  **2276 geçti + 8 skip**. Önce/sonra kareleri
  `design-exports/az-yazi-2026-11-27/`; yalnız test ortamı.

## 2026-11-27 — DESIGN-39 az yazı temizliği

- Kaldırılanlar: Egzersizler/Gelişim/Ayarlar başlık alt satırları, Bugün
  selamlama alt cümlesi, Egzersizler alan açıklamaları (`about` silindi),
  sırayla kilitli ders satırı alt yazısı, beceri yolu "Ara duraklar" dipnotu,
  Müzikal profil ve Ders yolları açıklamaları, rozet dipnotu, kanıt yokken
  koç dipnotu; Ayarlar'da Mikrofon testi, Ses aralığım, Arayüz sesleri,
  Maskotu göster, Cevap ipuçları, Koro modülü, Premium alt satırları.
- Kısalanlar: açılış hedef/seviye alt başlıkları, radar boş durum cümlesi,
  ses aralığı giriş metni, Nefes kanıt satırı, Ses ekseni "Aralık testi
  yapılmadı", Ses aralığı kartı "Deneysel test". Ritim/Hafıza basamak
  satırı basamak varken "puan değil" der, yokken yalnız "Henüz basamak
  açılmadı" (yanında ÖLÇÜLMÜYOR çipi).
- Koro: boş durum "Nasıl çalışır?", Kaynaklar paragrafı, ödev "Çalış,
  kaydet ve gönder", kayıt "Hazır olduğunda … kayda geç" satırları kalktı.
- Korunanlar: ölçüm/durum çipleri, AI açıklaması, gizlilik, mikrofon izni,
  yanlış oktav, üyelik satış açıklaması, Baştan başla uyarısı.
- `trainer_app_test` Kulak açıklama beklentisi `findsNothing` oldu. Format
  ve analiz temiz; tam koşu 2275 geçti + 8 skip + 1 kalıcı olmayan hata
  (`range_ladder_test` tek başına 14/14). Önceki koşuda da
  `synthetic_melody_backend_test` aynı şekilde tek başına geçti. Choir
  ekran turu bu değişiklikten önce de hata veriyordu. Önce/sonra kareleri
  yalnız test ortamı; cihaz yok.

## 2026-11-26 — CONS-02f sıralı yanıt analiz iptali

- 2/3/4 ses koordinatörü iptal, route kesintisi ve kapanışta kendi
  iptal edilebilir pitch worker'ını durduruyor. Capture snapshot'ı
  kesintide medya temizliği tamamlanmadan geçersizleşiyor. Faz
  bildirimi sırasında iptal olursa DSP çağrılmıyor.
- Dört yeni regresyon: üç çıkış yolu geciktirilmiş medya temizliğiyle,
  ayrıca analiz bildirimi içinde eşzamanlı iptal. İptalden sonra yeni
  kalibrasyon ve deneme testli; 47 hedefli test geçti. Ezgi oturumu
  bu desteği mevcut SESSION-01 delegasyonu üzerinden alıyor.
- Segment eşleştirme, skorsuz tanı sözleşmesi ve kapalı katalog
  değişmedi. Testler fake/sentetik; gerçek cihaz veya kayıt doğrulaması yok.
- Tam `dart tool/quality_check.dart`: 641 dosya format değişikliği yok,
  statik analiz temiz; **2276 geçti, 8 atlandı**.

## 2026-11-26 — SESSION-01 tek ses analiz iptali

- Deneysel tek ses koordinatörü, laboratuvarın iptal edilebilir yerel
  worker sözleşmesini kullanıcı iptali, ses kesintisi ve kapanışta kullanıyor.
  Epoch önce geçersizleştiriliyor; iptal eski denemenin sonucunu veya analiz
  hatasını yayınlamıyor. İptali desteklemeyen worker için eski epoch koruması
  sürüyor. Analiz fazı bildirimi sırasında iptal, işin başlamasını engelliyor.
- Dört yeni controller regresyonu: iptal, kesinti, kapanış ve faz bildiriminde
  iptal; iptal/kesintiden sonra aynı worker'la yeni deneme. Skor, eşikler ve
  yerel kaydı analizden önce silme sırası değişmedi.
- 31 hedefli test geçti. Tam `dart tool/quality_check.dart`: 641 dosyada
  format değişmedi, statik analiz temiz, **2272 geçti + 8 skip**.

## 2026-11-25 — AUD-DEV-04 yerel laboratuvarda DSP iptali

- Native kayıt analiz worker'ı her iş için duraklatılmış isolate açıyor.
  İş iptal edilmediyse isolate başlıyor; iptal başlangıçla yarışırsa
  geç dönen isolate çalıştırılmadan sonlandırılıyor. Çalışan isolate'a
  doğrudan kill gönderiliyor, sonuç portu kapanıyor ve bekleyen çağrı
  tipli iptal hatası ile tamamlanıyor.
- Laboratuvar silme, route kesintisi ve kapanışta isteğe bağlı iptal
  sözleşmesini çağırıyor. Epoch eskimiş sonuç/hata yayımını engellemeye
  devam ediyor; yeni iş eskisinin cleanup'ından etkilenmiyor.
- 63 hedefli test: native başlangıç yarışı ve hemen yeniden kullanım,
  controller çıkışları, laboratuvar ekranı ve diğer worker kullanıcıları.
  Skor, ölçüm kaynağı ve eşikler değişmedi; fiziksel iOS/Android ve gerçek
  insan sesi/VAD kapıları açık.
- Tam `dart tool/quality_check.dart`: 641 dosyada format değişmedi,
  analiz temiz, **2268 test geçti + 8 skip**.

## 2026-11-25 — Koro davet testinin saat bağımlılığı giderildi

- Sahte sunucu 10 Kasım 18:00 UTC'de 14 günlük davet üretiyordu; ekran
  gerçek saate göre daveti 24 Kasım 18:00 UTC'den itibaren süresi dolmuş
  sayıyordu. `OnlineChoirController` artık saat alabiliyor; üretimde
  varsayılan `DateTime.now`, widget testinde sahte sunucu saati.
- Davet oluşturma ve yenileme regresyonu tekrar geçiyor; ek widget testi
  bitiş anında eski kodun gösterilmediğini, yeni kod ve QR'ın çıktığını
  doğruluyor. Hedefli **14 test geçti**. Canlı bağlantı, QR tarama ve
  fiziksel cihaz testi yok.

## 2026-11-25 — AUDIO-03c erken kapanış ve sıfırlama

- İlk isolate mesajından önce kapatıldığında handshake beklemesi tamamlanıyor;
  spawn daha sonra dönerse worker hemen sonlandırılıyor. Kapanış sonrası
  PCM işlenmiyor. Worker boşken reset, düşürülen frame'in idle beklemesini
  bitiriyor.
- Tracker ve pitch kartı hedefli **10 test geçti**. Sentetik/yerel kod
  doğrulaması; fiziksel performans ve gerçek mikrofon kabulü açık.
- İki düzeltmeyle son `dart tool/quality_check.dart`: 641 dosyada format
  değişikliği yok, analiz temiz, **2264 test geçti + 8 skip**.

## 2026-11-25 — AUDIO-03c canlı pitch analizi worker isolate'ı

- `LivePitchTracker`, downsample edilmiş PCM frame'inde YIN'i artık UI
  isolate'ında çalıştırmıyor; oturum boyunca yaşayan adlandırılmış worker
  isolate'ına iş gönderiyor.
- Backpressure sınırlı: worker'da bir aktif frame varken yalnız en yeni frame
  bekliyor. Epoch reset'i önceki attempt sonucunu düşürüyor; close pending işi,
  callback'leri, receive port'u ve worker'ı kapatıyor. Worker hazır olmadan
  close yarışına da regresyon testi eklendi.
- Pitch söyleme kartı, aralık probu ve ezgi yankısı dispose/close sırasında
  tracker'ı kapatıyor. Gösterge tanısal kalıyor; bütün kayıt analiziyle üretilen
  sonuç ve progression sınırı değişmedi.
- Doğrulama: tracker + pitch kartı **9 test**, ilgili aralık/ezgi/pitch
  regresyonları **50 test**, `flutter analyze` temiz. Tam
  `dart tool/quality_check.dart` format/analizi geçti ve **2261 test + 8
  skip** çalıştırdı; mevcut `online_choir_test` içindeki `invite_qr` beklentisi
  tek hata verdi ve tek başına da tekrarlandı. Bu paket fiziksel cihaz
  performansı, gerçek mikrofon/insan sesi, VAD veya akustik kabul değildir;
  Agora kaynakları, commit/push/deploy yok.

## 2026-11-24 — ICONS-TABLER-2 Eski ekranlarda Material → Tabler

- `lib/` altındaki 30 dosyada kalan bütün Material `Icons.*` (yaklaşık 80
  ad, 117 kullanım) ortak `Ic` adlarına çevrildi. `app_icons.dart`'a 23 yeni
  Tabler eşlemesi eklendi (ör. `circleCheckFilled`, `undo`, `ruler`,
  `flask`, `history`, `apple`, `network`). Dolu Material ikonlar (başarı
  tiki, iptal, bilgi, yıldız) Tabler'ın dolu sürümlerine gitti.
- `test/features/transient_alignment_test.dart` ve `test/widget_test.dart`
  `find.byIcon` beklentileri `Ic.*` adlarına geçti. `lib/` içinde Material
  `Icons.*` kalmadı; `audio_reactive_orb_test` hâlâ Material tik
  olmadığını doğruluyor.
- `dart tool/quality_check.dart`: **format/analiz temiz, 2261 test geçti +
  8 skip**. Eski ekranların görsel kontrolü yapılmadı; cihaz/kullanıcı
  kabulü yok; commit yok.

## 2026-11-24 — iOS IPA 1.0.37+37

Kullanıcı: "ipa al". Sürüm 1.0.36+36 → 1.0.37+37. Kaynak: commit `549730a`
(PROGRESS-RADAR-2 + ICONS-TABLER) ile aynı çalışma ağacı. Tanımlar önceki
derlemenin `Generated.xcconfig` kaydından geçici JSON'a (kanal beta,
SUPABASE_URL + publishable key; Sentry DSN yok), derlemeden sonra silindi.
`build/ios/ipa/Vocalart.ipa` 43713751 byte, SHA-256 75c54f0f…9d41, Apple
Distribution imzalı (L3Z9U2B39K), `codesign --verify --deep --strict` geçti,
1.0.37 (37). Tam kapı aynı kaynakta 2261 test geçti + 8 skip. Upload,
TestFlight ve fiziksel cihaz denemesi yok.

## 2026-11-24 — PROGRESS-RADAR-2 Ses kasları kartı yeniden tasarımı

Kullanıcı: "frontend-design skill'ini kullanarak bu ekranı yeniden tasarla".
- Eleştiri (önce): genel radar görünümü, merkez %50 odak satırını tekrarlıyor,
  odakta mercan (One Meaning Rule ihlali), lejant ve büyük harf etiket
  kalabalığı, iki değerli eksende uçurtma şekli.
- `skill_radar.dart`: dairesel çeyrek halkalar; her eksen merkezden çıkan
  mercek biçimli lif (cubic path), uzunluk = kendi 0–1 değeri (en az %6
  görsel). Ölçülen dolu mavi, gösterge kesikli amber, değersiz kesikli
  soluk "hayalet" lif dış halkaya (sıfır değil). Odak lifinin ucundan dış
  halkaya kesikli çizgi + 0,3 rad yay (büyüme payı). Boncuklar 28 pt çizim,
  44 pt dokunma alanı. Başlık `TT.display` "Ses kasların", altında tek
  cümle (`radar_focus`); lejant kaldırıldı, gösterge notu koşullu.
- Hareket: 1400 ms tek giriş (lifler easeOutBack, ardından büyüme payı
  çizilir), sonra tüm liflerin birlikte 6 × 4 s nefesi; azaltılmış
  harekette durağan. Yalnız `TC`/`TT` tokenları.
- `skill_radar_test.dart` yeni metinlere göre güncellendi (bileşik %65 yok,
  değersiz eksen "ölçülmedi", tek eksende karşılaştırma yok).
- Görsel kontrol: `loadTourFonts` ile gerçek font, açık/koyu × karma/tek/boş
  PNG (scratchpad). `dart tool/quality_check.dart`: **format/analiz temiz,
  2261 test geçti + 8 skip**. Gerçek cihaz yok.

## 2026-11-24 — DESIGN-32d Tek ses bilgi sayfası ve aktif oturum iptali

- `SingleToneSessionScreen` içindeki uzun açılır yardım alanı kaldırıldı;
  açıklamalar kaydırılabilir bilgi sayfasına taşındı. Ana ekranda `Deneysel`
  rozeti ve `Puansız` sayacı görünür kalıyor.
- Bilgi sayfası; 2 sn ortam ölçümü, referans sonrası mikrofon sırası, 4 sn
  cevap sınırı, yerel kayıt silme ve puan/doğru-yanlış/XP/ustalık üretmeme
  sınırlarını açıkça yazıyor.
- Bilgi düğmesi aktif referans, bekleme, kalibrasyon veya cevap sırasında
  önce `session.cancel()` bekliyor; ses, mikrofon ve geç callback yeni modalın
  arkasında sürmüyor. Boşta bilgi açmak backend'e çağrı yapmıyor.
- Widget regresyonu açık mikrofon sırasında bilgi açılınca capture'ın kapandığını,
  canlı göstergenin temizlendiğini ve bilgi sayfasının geldiğini doğruluyor.
  Dar 320 px / 1,8× yazı, koyu tema, izin reddi ve mevcut tam akış korundu.
- Doğrulama: hedefli **14 test**, ardından `dart tool/quality_check.dart`:
  **641 dosya / 0 format değişikliği, analiz temiz, 2261 test geçti + 8
  koşullu skip**. Fiziksel cihaz/route/mikrofon, gerçek insan benchmark'ı ve
  kullanıcı kabulü yapılmadı; Agora kaynakları, commit/push/deploy yok.

## 2026-11-24 — PROGRESS-RADAR Ses kasları radarı (Gelişim en üst)

Kullanıcı: 60fps.design'daki uyku radarı efekti; "gelişim ekranı en üstte,
geliştirmesi gereken kasları temsil etsin puan".
- Yeni `lib/trainer/stats/skill_radar.dart`: `SkillRadarCard` (HeroCard),
  `SkillRadar` (CustomPainter halka/kol/değer şekli + Positioned düğümler),
  `radarValue` ve `radarFocus`. `StatsTab` boş değilse kart ilk sırada,
  "Sana önerilen"in üstünde. Kulak düğümü `EarTrendScreen`, Ses düğümü
  `RangeTestScreen` açar (mevcut satır yönleriyle aynı).
- Değer: Kulak yalnız `measured` doğruluk; Ritim/Hafıza yalnız tur tabanı
  geçen mikrofon eşleşmesi (gösterge). Ses `rangeSemitones` 0–1'e
  çevrilmedi; yeni rubrik yok. Değersiz eksen dış halkada boş düğüm; şekil
  ona kesikli kenarla gider, iç dolgu taban halkasına iner.
- Merkez: bileşik puan yok; en düşük kendi değerinin yüzdesi ve ekseni.
  Odak satırı kaynağı yazar (dokunmalı / mikrofon göstergesi, cihazda
  doğrulanmadı).
- Hareket: 1100 ms easeOutBack giriş, ardından 8 × 3,2 s sonlu süzülme
  (tam periyotta durur, `pumpAndSettle` takılmaz); `disableAnimations`
  açıksa durağan.
- `test/trainer/skill_radar_test.dart`: değer/odak kuralları, karma durum
  kartı (bileşik %65 yok), sekmede ilk sıra ve yerleşme.
- `dart tool/quality_check.dart`: format/analiz temiz; 2259 testten tek hata
  `synthetic_melody_backend_test` (yük altında; tek başına 11/11 geçti,
  bu değişiklikle ilgisiz). Test ortamı PNG'siyle (Ahem font) yerleşim
  kontrol edildi; gerçek cihaz, koyu tema ve tasarım kabulü yok. Commit yok.

## 2026-11-24 — ICONS-TABLER Lucide → Tabler Icons

- `flutter_tabler_icons` 1.43.0 (MIT) eklendi; `lucide_icons_flutter`
  kaldırıldı (artık kullanılmıyor).
- Yeni `lib/trainer/ui/app_icons.dart`: `abstract final class Ic`, eski
  Lucide adlarıyla 117 sabit → TablerIcons karşılığı. `kit.dart` eski
  `typedef Ic = LucideIcons300` yerine bunu import/export ediyor; 58
  dosyadaki 476 `Ic.*` çağrısı değişmedi. `applause_burst.dart` doğrudan
  `LucideIcons.partyPopper` yerine `Ic.partyPopper`.
- Görsel fark: Lucide 300 ince çizgiydi, Tabler fontu sabit 2 px çizgi;
  ikonlar biraz daha kalın. Eski `features/` ekranlarındaki Material
  `Icons.*` (30 dosya) değişmedi.
- `test/support/tour_fonts.dart` Tabler fontunu yüklüyor; screenshot tour
  (TOUR_DIR) render'ı temiz.
- `dart tool/quality_check.dart`: **format/analiz temiz, 2260 test geçti +
  8 skip**; tek hata koşu sırasında başka bir çalışmanın silinen geçici
  dosyası `test/zz_tmp_radar_shot_test.dart` (yükleme hatası, bu
  değişiklikle ilgisiz). Cihaz/kullanıcı kabulü yok; commit yok.

## 2026-11-24 — iOS IPA 1.0.36+36

Kullanıcı: "ipa". Sürüm 1.0.35+35 → 1.0.36+36. Kaynak `uygulama-paketi-orbs`
(d2b0a03 DESIGN-38) + commit'lenmemiş DESIGN-32c ses ısınması değişiklikleri.
Tanımlar geçici JSON'da (kanal beta, SUPABASE_URL + publishable key; Sentry
DSN yok), derlemeden sonra silindi. `build/ios/ipa/Vocalart.ipa` 44834594
byte, SHA-256 f5d6629b…fb7e, Apple Distribution imzalı (L3Z9U2B39K),
1.0.36 (36). Son tam kapı aynı kaynakta 2256 test geçti. Upload, TestFlight
ve fiziksel cihaz denemesi yok.

## 2026-11-24 — DESIGN-38 Liderlik tablosu yeniden tasarımı

- `range_podium.dart`: `RangePodium` heroFrom→heroTo açık kart + 5 portre
  çizgisi (`_StaffPainter`); basamaklar `_Key` fildişi tuş (ivory→ivoryEdge,
  5 pt metal kapak, Manrope rakam); yükseklik 96/128/72; avatar metal-fildişi
  karışımı, ben turuncu; puan hap yerine düz metin (ben `orangeDeep`).
  `#N` şeridi kart rengi `_Banner`. Örnek etiketi "Örnek isimler". Tek
  yükselme animasyonu korunuyor, azaltılmış harekette kapalı.
- `range_leaderboard_view.dart`: ekran başlıkları `TT.section` cümle düzeni
  ("… podyumu", "Koro tablon", "Kendi testlerin" + test sayısı); koro satırı
  ikon kutusu + "Tüm koronun sıralaması"; açıklama `_HowRanked` açılır
  bölümünde (metin değişmedi). `_TestRow` yeni `_RangeBar` (ortak eksen,
  rekor ucu altın); `RangeMedalChip` nötr kart + `pillLine`.
- Anahtarlar ve sıralama/madalya mantığı aynı; mevcut range testleri
  değişmeden geçti. `dart tool/quality_check.dart`: **format/analiz temiz,
  2256 test geçti + 8 skip**. Görsel kontrol widget render'ı (temp/shots);
  cihaz/kullanıcı kabulü yok; commit yok.

## 2026-11-24 — DESIGN-32c Ses ısınması ortak egzersiz düzeni

- `WarmUpScreen`, ortak `ExerciseHeader` yapısına geçti: kategori ve başlıkla
  birlikte görünür “Taslak, ölçüm yok”, “Mikrofon kapalı” ve “3 kalıp”
  çipleri var. Kalıpların içerik kartları ve tek tek çal/durdur kontrolleri
  korunuyor; gövde yalnız kısa güvenlik satırı taşıyor.
- Uzun içerik/ölçüm/sağlık sınırları bilgi sayfasına taşındı. Bilgi düğmesi
  önce rehber sesini durduruyor; ses modal arkasında sürmüyor. Geri çıkış da
  stop isteği veriyor. Ortak bilgi sayfası `SingleChildScrollView` ile kısa
  ekran ve büyük yazıda taşmıyor.
- `warm_up_test` başlık/çip/sınır metni, bilgi sayfasının sesi durdurması ve
  ekrandan çıkış cleanup'ını mevcut gerçek akışta doğruluyor. Kalıp aralık ve
  yarım ses tekrar testleri değişmeden geçti. İlgili nefes/alkış/ezgi bilgi
  sayfası regresyonları da geçti.
- `dart tool/quality_check.dart`: **638 dosya / 0 format değişikliği, analiz
  temiz, 2256 test geçti + 8 koşullu skip**. Bu koşu önceki
  RANGE-LEADER-PODIUM değişikliğinin yarıda kalan tam kalite kontrolünü de
  güncel kaynakta tamamladı. Fiziksel cihaz ses/route, büyük yazı/ekran
  okuyucu, kullanıcı ve eğitimci kabulü yapılmadı; commit/push/deploy yok.

## 2026-11-24 — RANGE-LEADER-PODIUM İlk 3 podyum ve örnek isimler

- `lib/trainer/koro/range_podium.dart` (yeni): `RangePodium` (gümüş sol,
  altın orta, bronz sağ; yükseklik 98/132/74; baş harf avatarı, isim, puan
  hapı, taç, `SEN` rozeti, isteğe bağlı `#N` şeridi), `choirPodiumSlots`,
  `choirPodiumBanner`, `rangePodiumSamples` (3 dummy, yalnız `ÖRNEK`
  etiketiyle ve gerçek veri yokken).
- `RangeBoardScreen`: eşleşme sırası + tüm partilerde listenin üstünde
  podyum. `RangeLeaderboardScreen`: paylaşılan koro podyumu, yoksa örnek.
- Testler: örnek podyum (etiket, isimler, sıra, şerit yok), koro podyumu
  (gerçek isimler, 4. dışarıda, `#2`, yüzdelik yok). Simülatör: iPhone 17
  Pro, geçici önizleme girişiyle (silindi). İlk sürümde 2./3. basamakta
  rakam gölgesi hayalet bıraktı; gölge kaldırıldı. DESIGN-32c sonrasındaki
  güncel tam QC 2256 + 8 skip ile geçti.

## 2026-11-24 — RANGE-LEADER Ses aralığı liderlik tablosu, madalya ve derece ödülü

- Karar (kullanıcı, bu oturum): liderlik verisi **koro + cihaz**. Koroda
  mevcut `range_results` (yalnız kullanıcı "Koronla paylaş"a dokununca);
  koroda değilken yalnız cihazdaki kendi testleri. Herkese açık tablo,
  yeni migration, upload veya deploy yok.
- `lib/trainer/domain/range_leaderboard.dart` (yeni, saf): `RangeLeaderboard`
  eşleşme puanına göre sıralar (eşitlik 1,1,3), `RangePlace` altın/gümüş/
  bronz yalnız ≥3 kayıtta, `RangeMedal` en tiz/en pes ≥2 kayıtta, eşitlikte
  tüm sahipler. Genişlik/nota sırası podyum vermez (K4).
- `TrainerStore`: `addRangeScore(points, {lowMidi, highMidi})` aynı çağrıda
  `rangeTests` (low/high/points/day, son 50) yazar — yalnız `_finish`'in
  mevcut progress-eligible kapısının arkasında. Formül sürümü farklıysa
  düşürülür; bozuk satır tahmin edilmez, atılır; sıfırlamada temizlenir.
  `rangeBestPlace` (1–3) ve `rangeNoteMedal` rozet kanıtı; `recordRangeAward`
  en iyiyi tutar, geri gitmez.
- Rozetler: `PracticeBadge.rangePodium` ("Koro aralık tablosunda ilk 3") ve
  `rangeNoteMedal` ("Korunun en tiz ya da en pes sesi"). Yalnız koro
  tablosundan; cihaz tablosu rozet vermez (ilk test hep birinci olurdu).
- Koro: `rangeLeaderboardOf` (range_result.dart), `range_awards.dart`
  (yerim/madalyam; kayıt build içinde değil, paylaşım başarılı olunca ve
  tablo açılınca). `RangeBoardScreen`: eşleşme sırası + tüm partilerde
  podyum madalyası, "Koro madalyaları" bölümü (parti rozetleri aynen).
  `RangeShareCard`: paylaşımdan sonra derece ve madalya. Koro yeri yalnız
  paylaşılan sonuçtan; paylaşılmamış yerel puandan hesaplanmaz.
- `range_leaderboard_view.dart` (yeni): sonuç ekranı kartı ("Bu test",
  başlık cümlesi, ilk 3 + gerekiyorsa benim satırım), tam ekran
  `RangeLeaderboardScreen` (tüm testler, madalyalar, paylaşılan koro
  tablolarına bağlantı). `range_test.dart`'ta yalnız import, `addRangeScore`
  çağrısı ve `_ScoreCard` altına tek kart satırı değişti; ölçüm mantığı yok.
- Testler: `test/trainer/range_leaderboard_test.dart` (13: sıralama/eşitlik,
  podyum ve madalya alt sınırları, kayıt/yeniden yükleme/formül/bozuk satır,
  ödül en iyiyi tutar, rozetler, kart ve ekran); `range_board_test` (+3:
  koro podyumu/madalya, ekranda madalyalar ve rozet kaydı, paylaşım kartında
  altın + madalya); `range_ladder_test` uçtan uca: yanlış oktav notası üst
  sınır olmaz (53–69), doğrulanmamış koşu tabloya girmez.
- Kalite: `dart tool/quality_check.dart` geçti: format/analiz temiz,
  2256 test geçti + 8 skip. (İlk koşuda 2 kırmızı `melody_session_test`
  vardı; tek başına 10/10 ve ikinci tam koşuda geçti — yük altında zamanlama.) Simülatör: iPhone 17 Pro'da
  geçici `temp/range_leader_preview.dart` (tohumlanmış veri, mikrofonsuz;
  görüldükten sonra silindi) ile sonuç kartı, paylaşım sonrası "Gümüş · 2.",
  koro tablosunda altın/gümüş/bronz + "Koro madalyaları" (En tiz Do6 / En
  pes Mi2) ve tam liderlik ekranı görüldü. Önizlemede dil ayarı olmadığından
  koro metinleri İngilizce çıktı (uygulamada Türkçe). Gerçek mikrofon/cihaz
  kapısı geçmiş sayılmaz. Commit yok.

## 2026-11-24 — DICT-LISTEN Ritim diktesinde dinleme diski

- `dictation.dart`: ritim diktesi ekranına açıklamanın altına `ListenDisc`
  (`rhythm_dictation_play`, 112 pt, koro rengi) eklendi; alttaki “Ritmi
  dinle” metin bağlantısı kaldırıldı. Ritim çalarken halka WAV uzunluğu
  boyunca dolar (`PlaybackHandle.completed` ile kapanır), doğru cevapta yeşil
  tik. Ses yoksa disk sessizce durur.
- Kalite: `dictation_test` + `practice_screens_layout_test` geçti; analyze
  bu dosyada temiz. Tam takımda 2 hata `range_insight_test` ve
  `range_ladder_test`'te (süren aralık değişiklikleri, bu işle ilgisiz);
  format 5 range dosyasında başarısız. Cihazda gözle görülmedi.

## 2026-11-24 — RANGE-INSIGHT Aralık sonucunda referans + gelişim tahmini

- Kullanıcı isteği: TR/dünya yüzdeliği, övgü, oktav, egzersizle artış.
  Kullanıcı kararı (soru kartı): uydurma/şişirilmiş yüzdelik yerine dürüst
  referans + her zaman olumlu dil; sayısal yüzdelik ve ülke iddiası yok.
- `lib/trainer/koro/range_insight.dart`: `RangeInsight` (headline, octaveLine,
  comparison, growthLine, disclaimer) ve `estimatedGrowth` (dar 4–7, tipik 3–5,
  geniş 2–4, şarkıcı 1–3 yarım ses). Bantlar `range_score.dart`
  `rangeBandOf` (JSHR 1972, Berkowska 2013 ort. ~18,5) — yeni eşik yok.
- `range_test.dart`: `_InsightCard` yalnız `_score != null &&
  RangeScore.isProgressEligible` iken; paylaşım kartı/koro panosu taşımaz.
- Testler: `range_insight_test.dart` (bant sınırları 11/12, 18/19, 22/23;
  %/Türkiye/“altında” yok; tahmin etiketi) + akış testinde mikrofon sonucu
  kartı gösterir, unverified göstermez. 320 px/1,8× taşma kontrolü geçti.
- `dart tool/quality_check.dart`: format/analyze temiz, 2255 geçti + 8 skip,
  1 hata `melody_session_test` (ilgisiz; tek başına 10/10 geçti).
- Sınırlar: gelişim aralığı ürün sezgisi, doğrulanmadı; gerçek cihaz,
  kullanıcı algısı, mağaza metin incelemesi yapılmadı.

## 2026-11-24 — PREP-BREATH-DOTS Nefeste erken bitir ve nokta bulutu

- `breath_screen.dart`: Duraklat'ın soluna `SoftButton` “Erken bitir”
  (`breath_finish_early`); saati sona çeker, günün nefes adımını işaretler
  (`markBreathDone`) ve “Tamamlandı / Derse geç” durumunu gösterir. “Nefesi
  atla” bağlantısı duruyor (adımı işaretlemeden çıkar).
- `breath_flow.dart`: yeni `ParticleBreathFlow` — giriş ekranındaki yumuşak
  parlak nokta sprite'ıyla 520 noktalı halka bulutu; nefes alırken açılıp
  dış kenarda parlak halkaya toplanır, tutarken hafif titrer, verirken gevşeyip
  içe çekilir; renk yeşilden maviye. Azaltılmış harekette sürüklenme/parıltı
  yok. Sprite `toImageSync` ile; olmazsa düz daire. Ekran artık
  `OrbBreathFlow` yerine bunu kullanıyor (eski sınıf silinmedi).
- Test: `trainer_route_test` — erken bitir adımı işaretler, devam düğmesi
  çıkar, saat 00:00.
- Kalite: analiz temiz; tam test 2251 geçti + 8 skip, 3 hata yalnız eşzamanlı değişen ses aralığı dosyalarında (`range_insight` RangeBand çakışması, `range_ladder`, `range_result_share`); bu işle ilgisiz. `dart format` bu işin dosyalarında temiz, 5 ilgisiz dosya (range_* vb.) formatsız. Simülatörde/cihazda gözle görülmedi. Commit yok.

## 2026-11-24 — PITCH-MPM-01 Ses aralığı Agora web pitch çekirdeğiyle

- Neden: eski kapı tüm periyodik karelerin ham cent std'sini 80 ile
  kesiyordu; tek oktav kaymış kare ~250 cent'e çıkarıp tutulan tiz notayı
  "dalgalandı" diye reddediyordu. YIN ilk-çukur seçimi ve sabit
  4096/50–2000 Hz pencere pes notada oktav hatasına açıktı. Mikrofonda
  yankı/gürültü bastırma kapalıydı (web'de açık).
- `lib/domain/audio/mpm_pitch_detector.dart`: pitchy 4.1.0 `findPitch`
  satır satır port (FFT otokorelasyon, NSDF, key maxima, k=0.9, parabol;
  `minVolumeDecibels` pitchy'deki `10**(db/10)` eşlemesiyle).
- `lib/domain/audio/target_pitch_analyzer.dart`: `analyzeBuffer` portu
  (hedefe göre 2048–16384 pencere, yarı hop, ±2 oktav bant, clarity ≥ 0.85,
  ≥3 kare, medyan, dağılım rapor). Geçersiz örnek → pitch yok.
- `range_test.dart`: `RangeProbe.record(duration, {targetHz})`; merdiven
  turunda hedef nota verilir, rahat "aa" hedefsiz. `evaluateRangeEvidence`
  yerine `evaluateRangeTake`; analiz `Isolate.run`'da.
- `plugin_audio_lab_backend.dart`: `voiceProcessing` bayrağı (echoCancel +
  noiseSuppress açık, autoGain kapalı); yalnız `MicRangeProbe` açar.
- Testler: `trainer_domain_test` range grubu yeniden yazıldı (82–1046 Hz
  harmonikli ton, kısa oktav kayması, NaN, kısa kayıt, pitchy saf ton);
  sahte probe imzaları güncellendi. Analiz temiz; range/domain/layout
  testleri 45/45. Tam paket: tek kırmızı `range_ladder_test` "73" iki kez —
  paralel liderlik oturumunun `RangeLeaderboardCard`'ı, bu işle ilgisiz.
  `quality_check` format adımı aynı oturumun `range_leaderboard.dart`
  dosyasında durdu. iOS simülatör derlemesi geçti.
- Açık: gerçek cihazda gerçek sesle pes/tiz doğrulaması, iOS ses işleme
  modunun hoparlör/piyano seviyesine etkisi, Android, kullanıcı kabulü.
  Commit yok.

## 2026-11-24 — RANGE-MASCOT-OFF Ölçüm sırasında maskot yok

- `range_test.dart`: playing/listening/feedback/turn aşamalarındaki
  `MascotView` katmanı ve `_mascotState` kaldırıldı; giriş ve sonuç kaldı.
- Kalite: `dart tool/quality_check.dart` → 2234 geçti + 8 skip. Simülatör
  ve gerçek cihazda gözle görülmedi. Commit yok.

## 2026-11-24 — ONBOARD-ARC-02 Dakika çarkının soluna detay paneli

- `onboarding_flow.dart`: `_MinutesLayout` (çark 204 pt sağda, detay solda;
  yazı ölçeği >1.15 veya genişlik <334 ise çark tam genişlik, detay altında)
  ve `_MinutesDetail` (ad + `xpGoalForMinutes` XP + haftalık dk + ≥15 dk'da
  zayıf beceri ek pratiği; `AnimatedSwitcher`, azaltılmış harekette anında).
- `arc_picker.dart`: etiket `FittedBox(scaleDown)` ile dar alanda küçülür;
  eğilme payı (`_leanRoom`, ≤40 pt) çarkın içinde tutulur, kenar satırlar
  kesilmez. `itemExtent` dakika adımında 72.
- Test: `goal_onboarding_test` — 10 dk → 15 dk detay değişimi. İlk denemede
  1.6x/2x yazı ve test fontunda taşma yakalandı, düzen bunun için uyarlandı.
- Kalite: `dart tool/quality_check.dart` → analiz temiz, 2234 geçti + 8 skip.
- Simülatör (iPhone 17 Pro, TR): 10 ve 20 dk görüldü. Açık: gerçek cihaz,
  koyu tema, İngilizce ekranın gözle kontrolü, kullanıcı kabulü. Commit yok.

## 2026-11-24 — INTRO-03 Maskotlu açılış ekranı kaldırıldı

- Kullanıcı isteği: ilk açılıştaki maskot sayfası kalksın, uygulama doğrudan
  yazı efektiyle başlasın.
- Silindi: `lib/trainer/app/launch_splash.dart` (DESIGN-25 kuş + “Biliyor
  muydun?”), `test/trainer/launch_splash_test.dart`,
  `test/trainer/launch_splash_frames_test.dart`. `TrainerApp.launchSplash`
  ve `_splash` kalktı; `!_store.loaded` beklemesi düz `TC.canvas` Scaffold.
- iOS `LaunchScreen.storyboard`: kuş `imageView` ve kısıtları kaldırıldı,
  yalnız `LaunchBackground` zemini. `LaunchImage.imageset` dosyaları duruyor
  (referans yok). Android değişmedi (uygulama ikonu, maskot değil).
- `release_identity_test`: iOS açılış ekranının `imageView`/`LaunchImage`
  içermediği ve zemin renklerinin korunduğu doğrulanıyor.
- `did_you_know.dart` ve `assets/mascot/launch_hello.png` artık kullanılmıyor;
  silinmedi.
- iPhone 17 Pro simülatöründe uygulama kaldırılıp yeniden kurularak soğuk
  açılış görüldü: düz zemin → kelime döngüsü. Kalite kapısı: **629 dosya / 0 format değişikliği, analiz temiz, 2233 test geçti + 8 skip** (silinen splash testleri dahil düşüş).

## 2026-11-24 — INTRO-02 Karşılama: kelime döngüsü → logo → giriş

- Kullanıcı isteği: INTRO-01 tasarımı kalsın, ilk ekran tamamen animasyonlu
  kelimeler olsun (10 kelime), altta tek “Hadi başlayalım” butonu; basınca
  yazı logoya dönüşsün, sonra giriş seçenekleri gelsin.
- `particle_intro.dart` yeniden yazıldı: sabit 12 sn zaman çizelgesi yerine
  `Ticker` + segment modeli. Kelimeler `toLogo` true olana dek döngüde
  (morph 1.0 sn + bekleme 1.4 sn). `toLogo` gelince noktaların anlık
  konumları snapshot alınıp final şekle (altın nota + wordmark) 1.3 sn'de
  uçuyor, 0.7 sn'de gerçek ikon/wordmark beliriyor, `onRevealed` tetikleniyor.
  Eski şeklin dolgusu yeni morph'un ilk %30'unda sönüyor. Sahne ilk kelime +
  final ile başlıyor, diğer kelimeler arka planda çiziliyor; hazır olmayan
  kelimede mevcut kelime biraz daha bekliyor. Dil/boyut değişince sahne
  yeniden çiziliyor; uçuş sırasında boyut değişirse son hâle atlanıyor.
  Dokunarak atlama kaldırıldı. Reduced motion / çizim hatası: kelimeler düz
  metin cross-fade (`intro_word`), `toLogo` anında son hâl. ♪/♫ ara şekilleri
  kaldırıldı (yalnız finaldeki ikon notası kaldı). `_MinIntrinsicHeight`
  ile intro `FitOrScroll` içinde güvenle ölçülüyor. Nokta sayısı 1700.
- Welcome (`onboarding_flow.dart`): `_WelcomeStage` words → logo → login.
  Hero `Expanded`; panel `AnimatedSize` ile buton → giriş grubuna büyüyor,
  uçuş sırasında buton solup yerini koruyor (hero boyutu sabit). Slogan giriş
  grubunun başında. Hesapla girilmişse ikinci buton “Devam” (`get_started`).
  Kullanılmayan, sürekli dönen `_float` denetleyicisi kaldırıldı.
- Testler: `particle_intro_test` (reduced cross-fade + anında logo, çizim
  hazır değilken anında logo, gerçek çizimle döngü + uçuş); ortak
  `passWelcomeWords` yardımcısı `trainer_app_test`'te, `tapKey` hedef yoksa
  önce `ob_lets_go`'ya basıyor. Doğrudan bakan testler (sign-in, note names,
  ui motion, goal, english, accessibility audit + `karsilama_giris`,
  screenshot tour + `welcome_login`) güncellendi. Tam
  `dart tool/quality_check.dart`: **630 dosya / 0 format değişikliği, analiz
  temiz, 2234 test geçti + 10 skip**.
- iPhone 17 Pro simülatöründe (iOS 26.5, debug, açık tema) EN döngü, Türkçe'ye
  geçişte yeniden çizim, morph dalgası, buton → logo → giriş paneli görüldü.
  Gerçek cihaz performansı, koyu tema ve kullanıcı kabulü yapılmadı.
  Commit/push/deploy yok.

## 2026-11-24 — ONBOARD-ARC-01 Günlük dakika yay seçicisi

- Yeni `lib/trainer/ui/arc_picker.dart`: `ListWheelScrollView` (neredeyse düz,
  `FixedExtentScrollPhysics`) üzerinde her satır kaydırma konumuna göre
  boyut/kalınlık/renk alıyor ve yarıçapı 4.2 satır olan bir yay boyunca sağa
  kayıyor; `_ArcPainter` noktalı yayı ve ortadaki hapı çiziyor. Dokunma
  `animateToItem` (azaltılmış harekette `jumpToItem`). Satırlar
  `Semantics(button, selected, inMutuallyExclusiveGroup)`.
- `onboarding_flow.dart`: `Ob.minutes` adımı `Wrap`+`ChoiceChip` yerine
  `ArcPicker`; anahtarlar (`minutes_N`) korundu, ikonlar zap/coffee/timer/
  flame/trophy. Mağaza değeri değişince nota sesi + kayıt.
- İlk denemede erişilebilirlik denetimi soluk satır metinlerinde kontrast
  hatası verdi (1.47–2.23); metin rengi `TC.body`→`TC.ink` aralığına çekildi,
  opaklık yalnız ikon kutusunda.
- Yeni `test/trainer/arc_picker_test.dart` (sürükleme bir satır, dokunma seçer).
  `dart tool/quality_check.dart`: analiz temiz, 2233 test geçti + 8 skip.
  Ekran turu PNG'si (test fontlarıyla) incelendi; simülatör/cihazda
  denenmedi. Commit/push yok.

## 2026-11-24 — DESIGN-37 Egzersizler menüsü, mod çubuğu, karşılaştırma taşmaları

- `home_shell.dart`: `_ModeBar` yalnız seçili sekme her modun ilk sekmesiyse
  (veya koro boşsa) çiziliyor. Column sabit kalıyor (`shell_body` anahtarlı
  Expanded), üst boşluk çubuk yokken SafeArea'ya bırakılıyor; sekmelerin
  IndexedStack durumu korunuyor. Koro modunun diğer sekmelerinde anahtarsız
  kompakt satır (koro adı + seçici + ProfileButton) kalıyor; ekranda koro
  modu görülmedi, yalnız kod + `choir_screens_test` ile doğrulandı.
  Ritim diktesi kendi ikonunu (`Ic.penLine`) aldı.
- `koro_hub.dart`: `_Category.rhythm` + `cat_rhythm` çipi; ritim çalışmaları
  Kulak'tan Ritim alanına taşındı. `lab` alanı ve `lib_lab_toggle` kaldırıldı;
  her çalışma kendi alanında `_TileGrid` (iki sütun, satır yüksekliği eşit;
  metin ölçeği >1.4 veya genişlik <330 → tek sütun) içinde. Taslaklar
  `_PracticeTile`, dersler `_SkillTile`; etiket karoda görünür. Alt not
  `lib_draft_note`. Akor yer tutucusu `_SoonRow` (`lib_soon_chords`),
  tıklanmaz; `ChordPlaceholderScreen` hub'dan açılmıyor. `_push` legacy /
  deviceOnly bayrakları ve ritim tekrarı seviye bağlantısı aynen kaldı.
  Yeni anahtarlar: `koro_single_tone`, `koro_melody_echo`, `koro_rhythm_echo`.
- `listen_disc.dart`: isteğe bağlı `discSize`; yalnız disk ölçekleniyor.
  `quiz_view.dart` karşılaştırma referansı `FittedBox` yerine bunu kullanıyor
  (altyazı artık %57'ye küçülmüyor). `_findScroll` + `_revealReview`: ilk
  yanlıştan sonra review kartı ve Sonraki soru görünür alana kayıyor
  (azaltılmış harekette atlama).
- Testler: `strategy_batch_test` laboratuvar testi alan/etiket/ritim çipi
  testine çevrildi; `trainer_app_test`, `english_ui_test`,
  `accessibility_audit_test`, `choir_screens_test` mod anahtarına önce ilk
  sekmeye dönerek ulaşıyor; `find_keys_test` küçük telefon + 1.3 yazıda review
  düğmesinin ekran içine kaydığını doğruluyor. Tam koşu: **2234 geçti + 10
  skip**, analiz/format temiz. Önceki iki tam koşuda her seferinde farklı 2
  test (clap_and_language, trainer_route, range_ladder,
  range_result_share) düştü ve tek başına geçti: sıraya/yüke bağlı
  kararsızlık, bu değişiklikle ilgisi görülmedi; ayrıca izlenmeli.
- Simülatör (iPhone 17, debug): Egzersizler/Ritim çipi, Ritim tekrarı ekranı,
  Akorlar 1. ders Karşılaştır adımı görüldü. Kullanıcı ekran görüntüsündeki
  diskin üstündeki soluk ▷ birebir yeniden üretilemedi (en olası: kaydırılan
  diskin lead satırının altından görünmesi). Fiziksel cihaz kabulü yok.
  Commit/push yok.

## 2026-11-24 — DESIGN-32a nefes/alkış akış kesintileri

- `BreathScreen` bilgi sayfasını açmadan önce çalışan rehberi duraklatıyor.
  Sayfa kapanınca yalnız önce elle duraklatılmamışsa ve uygulama ön plandaysa
  otomatik devam ediyor; arka plan geçişi otomatik resume üretmiyor.
- `ClapRhythmScreen` mikrofon iznini referans çalmadan ve sayma başlamadan
  önce çözüyor. İzin beklerken ses/sayma başlamıyor; ret veya hata doğrudan
  mevcut nötr izin durumuna gidiyor. Ölçüm, tolerans, provenance ve sonuç
  kuralları değişmedi.
- Regresyonlar bilgi sayfası açıkken saatin sabit kalıp kapanınca ilerlemesini
  ve gecikmiş izin tamamlanmadan player/count-in çağrılmamasını doğruluyor.
  Hedefli nefes/alkış paketi **25 geçti**. Tam
  `dart tool/quality_check.dart`: **630 dosya / 0 format değişikliği, analiz
  temiz, 2234 test geçti + 10 skip**.
- Kod testi fiziksel cihaz izin diyaloğu, route, gerçek alkış veya mikrofon
  zamanlaması kanıtı değildir. Commit/push/deploy yok; Agora kaynaklarına
  dokunulmadı.

## 2026-11-23 — DESIGN-36 HTML ekran vitrini

- `design-exports/vitrin-2026-11-23/index.html`: DESIGN.md "The Sound Deck"
  belirteçleriyle beş tıklanabilir telefon (Bugün, Egzersizler, ders sorusu,
  Sonuç, Gelişim); açık/koyu ve azaltılmış hareket anahtarı. Ders sorusunda
  önce dinle → disk üste → Ses A/B/C → onay → doğru/yanlış; üst üste ikinci
  yanlışta maskotlu "Sorun değil, farkı dinle". Gelişim'de 4 eksen ayrı,
  Ritim/Ses "Gösterge", Hafıza "Ölçülmedi".
- Sesler tarayıcıda WebAudio ile üretilen sentetik tonlar; mikrofon, ölçüm,
  kayıt yok. Veriler örnek. `?demo=asked|picked|right|miss2&theme=dark` yalnız
  inceleme karesi içindir.
- Tarayıcıda açık/koyu ve doğru/ikinci yanlış durumları görüntülendi.
  Flutter kodu değişmedi; Flutter çiziminin web yaklaşığıdır, cihaz kanıtı değil.

## 2026-11-23 — DESIGN-35 DESIGN.md (impeccable document)

- Kökte `DESIGN.md` (DESIGN.md spec: YAML belirteçler + 8 bölüm) ve
  `.impeccable/design.json` yan dosyası (ton rampaları, gölge/hareket,
  8 bileşen HTML/CSS önizlemesi) `kit.dart` açık/koyu paletinden,
  `TT` yazı ölçeğinden, `BigButton`/`DeckCard`/`HeroCard`/`OptionChip`/
  giriş alanı/alt gezinme ve `ListenDisc`'ten çıkarıldı.
- Kullanıcı kararları: kuzey yıldızı "The Sound Deck"; his "hassas,
  profesyonel" (ifade yalnız çizili enstrümanlarda); `DESIGN.md` normatif,
  `docs/DESIGN_LANGUAGE.md` Türkçe karar geçmişi olarak kalır (başına not).
- Yalnız doküman; kod değişmedi, kalite kapısı gerekmedi. Önizleme CSS'i
  Flutter çiziminin yaklaşığıdır, cihaz görüntüsü değildir.

## 2026-11-23 — DESIGN-34 PRODUCT.md (impeccable init)

- Kök dizinde `PRODUCT.md` yazıldı: yalnız ürün gerçeği (kullanıcı, amaç,
  konum, kısıtlar, ilkeler, erişilebilirlik); görsel karar içermez.
- Kullanıcı kararları: birincil kullanıcı genel öğrenen ve konservatuvar
  adayı **eşit ağırlıkta**; Koro davetli ayrı modül (ADR-035/040);
  platform tek marka arayüzü iOS+Android (`adaptive`, OS başına
  Cupertino/Material yok, yerel affordance'lar korunur).
- Yalnız doküman; kod/test değişmedi, kalite kapısı gerekmedi. DESIGN.md yok;
  mevcut görsel dil `docs/DESIGN_LANGUAGE.md`'de.

## 2026-11-23 — DESIGN-33 Figma kataloğundan üç dummy yön

- Katalog tarayıcıda incelendi; kaynaklar: Apple iOS/iPadOS 26
  (`1527721578857867021`), Dynamic Layer (`1226993304994576514`),
  Spotify Mobile UI Kit / Momitha Yepuri (`1052832340031141040`).
- Kaynakların katalog önizleme/açıklamaları üzerinden özgün görsel yorum;
  native Figma katman eşlemesi veya birebir kit implementasyonu değildir.
  Ücretli varlık veya kit bileşeni kopyalanmadı.
- `design-exports/uc-konsept-2026-11-23/index.html`: Gök, Atölye, Stüdyo.
  Yerel mevcut Inter/Manrope fontları. Ekran seçici ve her telefonda bağımsız
  gezinme; dinle → A/B/C seç → onay, puansız son durum; egzersiz taslakları
  ve boş gelişim. Ses, mikrofon, backend, ödeme, history bağlantısı yok.
- `bugun.jpg`, `egzersizler.jpg`, `dinleme.jpg`: tarayıcıdan tam sayfa
  karşılaştırmalar. Üç konseptte seçim/onay etkileşimi kontrol edildi.
- Flutter üretim dosyaları değiştirilmedi; mevcut kullanıcı değişiklikleri
  korundu. Commit/push/deploy yok. Fiziksel cihaz ve kullanıcı kabulü açık.
- Kalite: `dart tool/quality_check.dart` başarılı; 630 dosyada 0 format
  değişikliği, analiz temiz, 2232 test geçti + 10 skip. Kod kapısıdır;
  fiziksel cihaz veya eğitimci doğrulaması değildir.

## 2026-11-23 — DESIGN-32 Nefes ve Alkışla ritim: tek egzersiz düzeni

- Kaynak: kullanıcı bizdeki egzersiz görünümünü beğenmedi; rakiplerin ses,
  nefes, ritim/alkış ekranları toplandı (`design-exports/rakip-egzersiz-2026-11-23/`,
  20 uygulama, 153 App Store görseli; yalnız iç referans, dağıtılmaz). Ortak
  kalıp: tek büyük görsel, az yazı, tek eylem. Kullanıcı nefes ve ritimle
  devam etmeyi seçti.
- `ExerciseHeader`: başlık satırına isteğe bağlı `trailing` (info düğmesinden
  önce). Diğer kullanımlar değişmedi.
- `BreathScreen`: `ExerciseHeader` (göz başlığı “HAZIRLA · ADIM …” aynen,
  ilerleme = geçen süre, sağda maskot + `breath_clock`). Çipler: “Taslak,
  ölçüm yok” (warn), “Mikrofon kapalı”, “n döngü”. Küre
  `min(genişlik−56, yükseklik×0,42)` 200–320 pt; sayı 64 pt, fiil `TT.h3`.
  Aşama hapları yerine `_PhaseTrack` (süreye oranlı üç ince çubuk). Uzun
  taslak/tıbbi açıklama bilgi sayfasına; “Zorlanırsan ya da başın dönerse dur”
  ekranda kaldı. İki mini kart kaldırıldı; atlama `SoftButton` → `TextLink`
  (aynı anahtar ve davranış).
- `ClapRhythmScreen`: `TopBar` + `Tag` yerine `ExerciseHeader` (Seviye, Batı/Türk
  müziği, yeni görünür “Taslak” çipi — ritimler eğitimci onaylı değil, seri
  hapı). Ritim adı, BPM, aşama şeridi, eller/kuş ve vuruş satırı tek sahne
  kartında. “Biliyor musunuz?” kutusu (`FirstTimeTip` 'clap') kaldırıldı;
  yönerge her zaman küçük satır ve bilgi sayfasında. Aşama şeridi kart içinde
  başlıkla birleşmesin diye kendi semantik düğümünü aldı.
- `ClapStage` ressamı 240×170 tasarım kutusunu verilen alana orantılı
  büyütür (k ≥ 1; varsayılan boyutta çizim aynı). Alkış sahnesi en çok
  300 pt genişlik.
- Değişmeyenler: ölçüm, ±tolerans, ilk alkış çapası, kaynak/provenance,
  geçiş eşiği, seviye atlama, geçmiş kaydı, düğme önceliği.
- Doğrulama: hedefli nefes (70) ve alkış (42) testleri; tam
  `dart tool/quality_check.dart` geçti: format değişikliği yok, analiz temiz,
  **2232 test geçti + 10 skip**. Ekran turu önce/sonra kareleri
  `design-exports/egzersiz-nefes-ritim-2026-11-23/` (fake/sessiz ses, örnek
  veri).
- Simülatör (iPhone 17, iOS 27, debug, sunucusuz, Maestro ile gezildi):
  nefes koşusu (küre 320×320 pt), bilgi sayfası, bitiş; alkış hazır, dinle
  (kuş), mikrofon izni, sıra sende, sonuç. Bulgu: “sıra sende”de karşılaştırma
  şeridi kartı uzatıp `YourTurnCue`'yu düğmenin altına itiyordu. Düzeltme:
  sahne yüksekliği sıra sende/sonuçta genişliğin 0,42'si (diğer aşamalarda
  0,7); `ClapStage` ölçeği artık iki yönlü (k = min(w/240, h/170); 240×170'te
  aynı). Düzeltmeden sonra hedefli 42 test ve tam kapı yine geçti (2232 + 10
  skip). Kareler `design-exports/egzersiz-nefes-ritim-2026-11-23/simulator/`.
- Bu iki akış bulgusu DESIGN-32a ile kapandı: izin referans/saymadan önce,
  bilgi sayfası ise nefes rehberini duraklatarak açılıyor. Simülatör mikrofonu
  gerçek alkış değildi; fiziksel cihaz, gerçek mikrofon ve kullanıcı kabulü yok.
  Commit/push/deploy yok; Agora kaynaklarına dokunulmadı.

## 2026-11-23 — F1-RESULT-06 sonuç üreticileri geniş denetimi

- Uygulamadaki kalan ortak sonuç üreticileri statik olarak tarandı: tek ses
  `PitchExerciseScorer`, perde karşılaştırma, tonik/derece ve ritim taklidi.
  Koro melodi/alkış ve aralık köprüleri F1-RESULT-04/05 kapsamında kalıyor.
- Yeni üretici sözleşmesi regresyonu gerçek codec'leri çağırıyor: tamamlanmış
  dokunma sonuçlarında 0–100 `overall` + learner-source gelişim uygunluğu;
  eksik/geçersiz sonuçlarda sıfır ölçülmüş metrik; tek seste mikrofon kanıtı
  başarıya uygunken `mock`/`synthetic`/`unverified` görünür tanı puanına rağmen
  başarı ve gelişime kapalı.
- Üretim kodunda yeni bypass bulunmadı; ortak `isProgressEligible` /
  `isSuccess` kapısı korundu. Hedefli üretici paketi **44 geçti**. Tam
  `dart tool/quality_check.dart`: **630 dosya / 0 format değişikliği, analiz
  temiz, 2232 test geçti + 10 skip**.
- Bu denetim kod sözleşmesini kanıtlar; fiziksel cihaz, gerçek mikrofon
  doğruluğu veya eğitimci kabulü değildir. Commit/push/deploy yok; Agora
  kaynaklarına dokunulmadı.

## 2026-11-23 — LOGIN-01 Welcome giriş sayfası, intro butonlarla birlikte

- Kullanıcı kararı: efekt, alttaki butonlar görünürken oynasın; ilk ekran giriş
  sayfası olsun, arka uç sonra bağlanacak. INTRO-01'deki `_AfterIntro`
  bekletmesi kaldırıldı; slogan ve aksiyonlar `Entrance` ile hemen geliyor.
- Giriş: Apple (iOS), yeni `GoogleSignInButton` (kit; `BigButton`'a `leading`
  eklendi), e-posta, “veya”, `get_started` key'li “Hesapsız başla” bağlantısı.
  Sunucusuz derlemede Apple/e-posta, her derlemede Google `_soon()`
  snackbar'ı açar; sunucu varsa Apple/e-posta eskisi gibi `SignInScreen`
  (yaş + KVKK) akışına gider. Hesapla girilmişse “Başlayalım” butonu kalıyor.
- Testler: sunucusuz giriş sayfası + “yakında” + hesapsız başlama, Google
  yer tutucusu; note_names/english_ui metin beklentisi “Hesapsız başla”.
  Tam `dart tool/quality_check.dart`: **629 dosya / 0 format değişikliği, analiz temiz, 2228 test geçti + 10 skip**.
- iPhone 17 simülatöründe (iOS 26.5, debug, sunucusuz, açık tema) intro
  butonların üstünde oynadı, Google snackbar'ı ve son ikon+wordmark görüldü.
  Google OAuth, resmi Google işareti, koyu tema ve gerçek cihaz turu açık.
  Commit/push/deploy yok; Agora kaynaklarına dokunulmadı.

## 2026-11-23 — INTRO-01 Welcome parçacık girişi

- Referans: kullanıcının paylaştığı Unicell onboarding videosundaki parçacık
  morph'u (logo → nokta bulutu → "Hello" → "Hola" → küre). Önce HTML
  prototipi yapıldı (`design-exports/particle-intro-2026-11-23/`), kullanıcı
  ana logonun son sayfaya konmasını ve yazıların daha okunur olmasını istedi.
- `lib/trainer/ui/particle_intro.dart`: 1800 nokta; her şekil offscreen
  çizilip (`toImage`/`toByteData`) dolu pikselleri hedef olur, hedefler x'e
  göre sıralı (soldan sağa dalga). Geçiş: saçılan kontrol noktalı quadratic
  eğri + easeInOutCubic; oturunca şeklin hafif dolgusu (ghost) okunurluk için
  altta. Çizim tek `drawRawAtlas` çağrısı (yumuşak nokta sprite'ı, nokta başı
  renk/opaklık). Renkler tema token'larından; nota altını ikonun sarısı.
- Welcome: `_EraOrbit` ve ayrı wordmark kaldırıldı; `ParticleIntro` aynı
  `ob_welcome_hero` key'i ve `Vocalart` semantics etiketiyle geliyor. Slogan ve
  aksiyonlar `_AfterIntro` ile intro inince belirir; intro hiç oynamadıysa
  (reduced motion / çizim hazır değil) bekletmeden, animasyonsuz görünür.
  Boyut değişirse intro son hâle atlar. Welcome yine sessiz.
- Uygulama ikonu 512 px olarak `assets/brand/app_icon.png` asset'i oldu.
- Testler: `test/trainer/particle_intro_test.dart` (reduced motion, çizim
  yedeği, gerçek çizimle oynatma + dokunarak atlama). İlk tam koşuda
  erişilebilirlik denetimi yarı saydam slogan/buton yüzünden kontrast hatası
  verdi; yedek yolda anında gösterim ile kapandı. Tam
  `dart tool/quality_check.dart`: **629 dosya / 0 format değişikliği, analiz temiz, 2227 test geçti + 10 skip**.
- iPhone 17 simülatöründe (iOS 26.5, debug, açık tema) akış baştan sona
  görüldü; yıldız tozu dikdörtgenden yuvarlak buluta çevrildi, hero 280 pt'ye
  indi. Gerçek cihazda kare hızı, koyu tema görsel turu ve kullanıcı kabulü
  yapılmadı. Commit/push/deploy yok; Agora kaynaklarına dokunulmadı.

## 2026-11-23 — DESIGN-31a listen-first regresyon kapısı

- DESIGN-31'in “önce dinle” aşaması ürün davranışı olarak korundu; testler
  gizli `lead_sing`/`lesson_lead` düğmelerine doğrudan erişmek yerine referans
  diskini açıkça dinleyip sonra açıklama/söyleme sayfalarına geçiyor.
- İngilizce uçtan uca tur listen-first → Explain → Sing sırasını ve her
  aşamadaki İngilizce metni doğruluyor. Intro'dan ilk derse geçiş de yardım
  çiplerinin ilk dinlemeden önce gizli, sonra görünür olduğunu denetliyor.
- Bugün ekranındaki seri/hafta kartları DESIGN-30 yerleşimindeki lazy-list
  konumuna kaydırılarak bulunuyor; hiç pratik yapmayan için sıfır kartı hâlâ
  yok. Ürün kodu geri alınmadı.
- Önceki 16 hata kapandı. Tam `dart tool/quality_check.dart`: **627/0 format,
  analiz temiz, 2224 geçti + 10 skip**. Cihaz/ses/eğitimci/release kapıları
  ayrı ve açık; commit/push/deploy yapılmadı, Agora kaynaklarına dokunulmadı.

## 2026-11-23 — F1-RESULT-05 aralık ortak sonuç geçmişi

- Aralık merdiveni analyzer sürümünü kaynakla birlikte `RangeTake` →
  `RangeAttempt` → ortak sonuç zincirinde koruyor. Tek koşuda kaynak veya
  analyzer sürümü karışırsa provenance `unverified/mixed` olup history yazımı
  kapanıyor.
- `RangeScore.toResult` ölçülen aralığı ve hata sayımlarını ortak
  `ExerciseResult` v2'ye taşıyor. Deterministik `match-1` puanı yalnız
  `accuracy`; `overall` ölçülmüyor, cihaz doğruluğu false ve genel başarı
  oluşmuyor.
- Gerçek aralık ekranı uygun learner-source koşusunu yerel ortak history'ye
  ekliyor. İkincil history yazım hatası tamamlanan turu çökertmiyor; mock,
  sentetik ve unverified kanıt eleniyor.
- Hedefli range/domain/melodi/alkış paketi **81 geçti**; format 627/0 ve analiz
  temiz. DESIGN-31a test uyarlamalarından sonra tam kalite kapısı **2224 geçti
  + 10 skip**. Fiziksel cihaz/mikrofon veya eğitimci doğrulaması yapılmadı.
  Commit/push/deploy yok; Agora kaynaklarına dokunulmadı.

## 2026-11-22 — F1-RESULT-04 melodi/alkış ortak sonuç geçmişi

- `KoroRoundResult` melodi hizalamasını `Skill.melody` / ölçülmüş `memory`,
  alkış analizini `Skill.rhythm` / ölçülmüş `timing` alanına deterministik
  çeviriyor. Ham sayımlar, provenance, içerik/zorluk ve
  `deviceAccuracyVerified: false` korunuyor.
- ADR-049 sınırı korunuyor: `overall` ölçülmüyor; bu göstergeler ortak
  history'ye girebilir ama başarı, XP veya mastery değildir.
- `recordKoroRound` yalnız `ExerciseResult.isProgressEligible` sonucu yerel
  `ResultHistoryRepository`'ye alıyor; mock/sentetik/unverified sonuç sessizce
  dışarıda kalıyor. Melodi ve alkış ekranlarının gerçek tur yolları bridge'i
  kullanıyor.
- Hedefli domain/controller/widget paketi **54 geçti**. Tam kalite kapısı:
  format 627 dosya / 0 değişiklik, analiz temiz, **2218 geçti + 10 skip**.
- Sınır: testteki `microphone` kaynağı sözleşme fake'idir; cihaz kanıtı
  değildir. Aralık için ortak `ExerciseResult` adaptörü ve son üretici denetimi
  açık. Commit/push/deploy yapılmadı; Agora kaynaklarına dokunulmadı.

## 2026-11-22 — Rakip analizi sonrası uygulama içi paket (A–D) ve ThinkingOrbs

Kullanıcı: rakip analizinden çıkan uygulama içi fazları "hepsini sırayla yap
ama (2/3/4 ses) henüz hazır değil"; ardından "nefes alma ve ilgili diğer
işlemler için [ThinkingOrbs] efektlerini kullan".

Önce kod taraması yapıldı; listedeki bazı maddeler zaten vardı (tek ses
kartında kendini dinle + perde izi, aralıkta ısınma, melodide yavaş dinleme
ve oktav taşıma, nota başı cent etiketi, alkış/melodi seviyeleri) ve yeniden
yazılmadı. Yapılanlar:

- **A2 cent geri bildirimi:** `singFeedbackText` tek ses kartında hedef notayı
  ve yarım ses içindeki sapmayı yazar ("La4 notasının 18 sent altındaydın").
  Yarım sesten uzakta sayı verilmez; eşik/rubrik değişmedi.
- **A1 melodi yankısında "Kaydını dinle":** `ReplayableTakeSource`
  (`SyntheticMelodyBackend`) son okunan kaydı tutar; kalibrasyon okuması
  atılır, sınav yolunda bağlantı yok. Analiz/puan/saklama yok.
- **A5 derece (fonksiyonel kulak) modu:** serbest çalışmada Nota Eğitimi
  "Referans nota" çipi Yok → Do → Kadans (derece). Her soruda rastgele
  tonda I–IV–V–I kadansı, cevaplar hareketli-do derece etiketi ("3 · Mi");
  bul sorusunun tüm sesleri aynı tonda. Ders müfredatına bağlanmadı;
  sabit/hareketli do kararı eğitimci kabulü bekliyor (F10).
- **A6 / ADR-049:** alkış ritmi (Ritim) ve melodi yankısı (Hafıza) turları,
  yalnız öğrenene ait uygun mikrofon turunda, gün başına eşleşme toplamı ve
  tur sayısı olarak `DayActivity.byRound` (`r`) altında saklanır. Eksen
  tur varken `GÖSTERGE · cihazda doğrulanmadı`; görüntü tabanı 3 tur
  (`axisRoundFloor`, rubrik değil). Dokunmalı ritim yankısı mikrofon sayısına
  karışmaz, basamak olarak kalır. Bozuk/şişik kayıt yüklemede düşer.
- **B2/B3 dikte:** `MelodicDictationScreen` (Do ile başlayan 3–7 notalık
  diyatonik ezgi, tek oktav piyano ile sırayla cevap) ve
  `RhythmDictationScreen` (alkış listesinden yakın zorlukta üç çizimden
  seçim). Dokunmalı pratik, puan değil; yerel basamak `answers` altında.
  Egzersizler'e TASLAK etiketiyle eklendi.
- **Haftalık aralık testi hatırlatıcısı:** `ReminderKind.rangeRetest`, son
  testten 7 gün sonra "Sesin değişti mi?" (ADR-027 kuralları, izin değişmedi).
- **Rozet:** `days100` (100 çalışma günü).
- **Haftalık özet:** Gelişim'de "BU HAFTA" kartı, her eksen kendi kaynağıyla
  ayrı satır (`weeklyReport`); tek sayı yok.
- **ThinkingOrbs (MIT):** breathing/listening/working tasarımları Dart'a
  çevrildi (`lib/trainer/ui/thinking_orb.dart`); orijinal golden vektörlerle
  12 karede nokta nokta eşleşme testi var. Nefes ekranı `OrbBreathFlow`
  (halka nefesle açılıp kapanır, yeşil→mor); mikrofon kontrolünde hazırlan =
  breathing, kayıt = listening, kontrol = working; ısınmada çalarken küçük
  breathing. MIT bildirimi `THIRD_PARTY_NOTICES.md` ve uygulama içi
  `LicenseRegistry` ile taşınır. Eski `BreathFlow` widget'ı ve testi duruyor.

Yapılmadı / karar bekliyor: aralık söyleme (B1) ve uzun ses sabitliği (B4)
ölçüm kapıları (ADR-016, F20); siren/glide (B5) segmentasyon işi; porte ile
deşifre (B6) yeni çizici; şarkı cümlesi kataloğu (C1, lisans); önce/sonra
kayıt saklama (C3, korumalı ses saklama kararı); meydan okumalar (D1/D2,
DESIGN-29 kullanıcı kararı + ADR-005); öğretmen ödevi (E5, korumalı karar);
2/3/4 ses (kullanıcı: hazır değil). Melodi döngüsü (A3) yavaş dinleme
varken düşük değerli bulundu.

Tam kalite kapısı (`dart tool/quality_check.dart`): format 623 dosya / 0
değişiklik, analiz temiz, **2215 geçti + 10 skip**. Cihaz/simülatörde
görülmedi; commit yok.

## 2026-11-22 — F1-RESULT-03 melodi/alkış provenance kapısı

- `MelodySessionOutcome.isProgressEligible`, geçerli hizalamaya ek olarak
  öğrenene ait ölçüm kaynağını şart koşuyor. Melodi ekranı yalnız bu kapıda
  seri/tur, seviye ve deneme sınavı tamamlanması yazıyor.
- `ClapListener.source` açık sözleşme oldu; gerçek listener `microphone`, test
  doubles kaynağını açıkça bildiriyor. Alkış ekranı yalnız öğrenen kaynağında
  seri, tur ve seviye ilerletiyor.
- Fake audio laboratuvarının varsayılanı `mock`; ilerleme testleri gerektiğinde
  `microphone` etiketini açıkça veriyor. Bu etiket gerçek mikrofon/cihaz QA
  kanıtı değildir.
- Hedefli melodi/alkış paketi **51 geçti**. Tam kalite kapısı: format
  salt-okunur temiz, `flutter analyze` temiz, **2182 geçti + 10 skip**.
- Sınır: tanı sonucu ekranda kalabilir ama gelişim değildir. Melodi/alkış hâlâ
  practice-only modeller kullanıyor; ortak `ExerciseResult` dönüşümü ve tüm
  üretici denetimi açık. Commit/push/deploy yapılmadı; Agora kaynaklarına
  dokunulmadı.

## 2026-11-22 — iOS IPA 1.0.35+35

Kullanıcı: "ipa derle yaptıklarına bakayım". Sürüm 1.0.35+35; tanımlar
1.0.34 arşivindeki App.framework'ten (URL + publishable key) geçici JSON'a
alındı, derlemeden sonra silindi; kanal beta; Sentry DSN yok. IPA 44455767
byte, SHA-256 c662ecc9…d233, Apple Distribution imzalı. Upload yok.

## 2026-11-22 — ADR-048 Sentry ve paywall

Kullanıcı: "sentry olsun, paywall menüde olabilir ya da kilitli sesleri
açmayı denerken"; çalışma sırasında "karar verirken rotori uygulamasının
dinamiklerinden örnek al". Rotori `rotori-mobile` salt okunur incelendi:
`main.dart` Sentry init, `docs/OBSERVABILITY_SETUP.md`,
`features/shared/rotori_premium_sheet.dart`.

- `flutter pub add sentry_flutter` (10.6.0; pubspec/lock değişti).
- `infrastructure/crash/crash_reporting.dart`, `main.dart` `CrashReporting.run`.
- `domain/analytics/product_event.dart`: `paywallViewed`.
- `trainer/settings/premium_sheet.dart`: avantaj listesi, sheet, plan açıcı.
- Store: `isFeatureLocked`, `playableMelodyLevel`, `playableRhythmLevel`.
- Tetikler: `pro_lock_screen.dart`, `settings_tab.dart`, `melody_echo.dart`,
  `koro_hub.dart` (ritim başlangıcı + deneme sınavı), `stats_tab.dart`.
- `site/gizlilik.html`, `site/privacy.html`, `ios/Runner/PrivacyInfo.xcprivacy`.
- Test: `paywall_and_crash_test.dart` (8). Tam kapı 2181 + 10 skip.
  `flutter build ios --simulator --debug` başarılı (Sentry SPM paketi çekildi).
- Sınırlar: DSN yok → Sentry kapalı; gate/sales kapalı; commit yok.

## 2026-11-22 — F1-RESULT-02 aralık geçmişi provenance kapısı

- `RangeTake` ve `RangeAttempt` ölçüm kaynağını kaybetmeden taşıyor;
  `evaluateRangeEvidence` kayıt analyzer provenance'ını koruyor.
- `RangeScore.isProgressEligible` bütün ölçülmüş denemelerin öğrenene ait
  kaynak olmasını şart koşuyor.
- Aralık ekranı yalnız uygun kanıtta `koroRange`, pratik register'ı, tamamlanma
  ve 0–100 yerel geçmiş yazıyor. Tanı/script/sentetik koşu sonucu ekranda
  incelenebilir ancak gelişim değildir.
- Hedefli range/domain paketi **51 geçti**. Tam kalite kapısı: format
  salt-okunur temiz, `flutter analyze` temiz, **2173 geçti + 10 skip**.
- Sınır: testte microphone etiketi yalnız sözleşme fake'idir; gerçek mikrofon
  doğruluğu/cihaz QA değildir. Alkış ve melodi yankısı practice-only kalıyor;
  tüm üreticilerin ortak sözleşme denetimi açık. Commit/push/deploy yapılmadı;
  Agora kaynaklarına dokunulmadı.

## 2026-11-22 — F1-RESULT-01 öğrenen kanıtı kapısı

- `MeasurementSourceEvidence.isLearnerMeasurement`: yalnız `microphone` ve
  `touch` öğrenen ölçümü; `mock`/`synthetic`/`unverified` tanı amaçlı.
- `ExerciseResult.isProgressEligible`: geçerli + ölçülmüş + öğrenen kaynağı.
  `isSuccess` bu kapıyı zorunlu tutuyor.
- `SkillProgress.withResult` uygun olmayan sonucu gelişime yazmıyor.
- Tek ses ekranında temiz mock skor artık başarı kartı değil, "Örnek eşleşti"
  tanı kartı gösteriyor ve bunun kullanıcının başarısı/gelişimi olmadığını
  söylüyor.
- Hedefli domain/widget paketi: **65 geçti**. Tam kalite kapısı: format
  salt-okunur temiz, `flutter analyze` temiz, **2172 geçti + 10 skip**.
- Sınır: tüm egzersiz üreticilerinin ortak sözleşme denetimi, gerçek mikrofon/
  cihaz doğruluğu ve eğitimci kabulü açık. Mock/sentetik test bunların kanıtı
  değildir. Commit/push/deploy yapılmadı; Agora kaynaklarına dokunulmadı.

## 2026-11-22 — Faz A: seans seçimi, 7 günlük plan, Kulak trendi, yeniden test

Kullanıcı: "buradaki işleyişte neleri yaptık geri kalanı fazlara böl ve
başla", sonra "ben yatıyorum. fazların hepsini tamamla en son kontrol
edeceğim". Faz B (karar ister) ve Faz C (yetki ister) dokunulmadı.

- `GROWTH_ROADMAP.md`: "Kalan işin yürütme fazları" (A kod, B karar, C dış).
- A1 `daily_route.dart`: `sessionChoices [3, 8, 15]`, `deepSessionMinutes`,
  `defaultSessionFor`, `DailyRoute.weakStep`. Store: `sessionDay`,
  `sessionPick`, `sessionMinutes` (seçim yoksa `dailyMinutes`),
  `sessionChoice`, `pickSession`, `weakPracticeTrainer`, `answersToday`.
  `home_shell.dart`: `SessionPicker`, `weak` adımı (`weakStepAnswers = 10`).
- A2 `weekPlan(...)` + `home/week_plan_screen.dart`, Bugün'de bağlantı.
- A3 `skill_axes.dart`: `thisMonth/lastMonth/monthDelta`, 8 haftalık `weeks`,
  store 60 gün okur; `EarTrendScreen`, Kulak satırı dokunulabilir.
- A4 store `lastRangeDay`, `daysSinceRangeTest`, `rangeRetestDue` (7 gün);
  `_RetestCard`.
- Testler: `session_length_test.dart` (5), `week_plan_and_retest_test.dart`
  (5), `skill_axes_test.dart` +2. Erişilebilirlik denetimi ilk koşuda seans
  çipleri (compact, <48 px) için 12 vakada düştü; `padded` ile düzeldi.
  Tam kapı 2170 + 10 skip.
- Sınırlar: cihaz/simülatör yok; push hatırlatma yok; commit yok.

## 2026-11-22 — Uzak Supabase: 6 migration ve coach deploy (kullanıcı)

Kullanıcı kendi terminalinde `supabase db push` ve
`supabase functions deploy coach` çalıştırdı (proje Mumbai).

- Uygulanan migration'lar: range_results, festivals, coach_quota,
  choir_league, subscriptions, parental_consent (yalnız coach_quota değil;
  hepsi bekleyen yerel migration'lardı). Hata yok.
- Etki: `create_choir` ve `request_join` artık `account_consent_ok` ister;
  doğum yılı bildirmemiş hesap yeni koro kuramaz/katılamaz (mevcut üyelik
  sürer). 13–17 veli e-postası için `parent-consent` fonksiyonu deploy
  edilmedi.
- `coach` deploy edildi; `supabase secrets list` (yalnız ad/özet) gösteriyor
  ki `OPENAI_API_KEY` ve `COACH_MODEL` yok → fonksiyon 503, uygulama kendi
  metnini gösterir.
- Aynı gün kullanıcı secret'ları girdi: `OPENAI_API_KEY`, `COACH_MODEL`,
  `COACH_DAILY_LIMIT` (00:35 UTC, yalnız adlar doğrulandı). Gerçek model
  cevabı uygulamadan henüz görülmedi.

## 2026-11-22 — AI-03 Gelişim koç kartı

Kullanıcı: "openai verebilirim", ardından "Evet, kur". Anahtar sohbete
yazılmadı; secret ve deploy kullanıcıda.

- `trainer/domain/progress_insight.dart`: `ProgressInsight.from`, en zayıf /
  en güçlü (≥10 cevap, ilk deneme), `fallbackText`, `coachInput()`.
- `domain/coach/coach_contract.dart`: `CoachInput.progressSummary`
  (mode `progress_summary`, timing/memory `not_measured`); promptVersion
  `coach-prompt-2`. `coach_core.ts` aynı sürüm + `progress_summary` cümlesi.
- `application/coach_service.dart`: `cacheKey` bellek önbelleği (yalnız AI
  cevabı), `GatedCoachGateway`. `HttpCoachGateway` isteğe bağlı `apikey`.
- `TrainerApp`/`TrainerScope`: `coach` servisi; gerçek uygulamada
  `OnlineConfig` + oturum token'ı + `ConsentGate.allowed` şartı.
- `stats_tab.dart`: `ProgressCoachCard`; `ProFeature.coach` (Premium).
- `site/gizlilik.html`, `site/privacy.html`: OpenAI veri işleyen maddesi.
- Testler: `progress_coach_test.dart` (8), Deno `coach_test.ts` +1 (9/9).
  Tam kapı 2158 + 10 skip.
- Sınırlar: gerçek OpenAI çağrısı yapılmadı; secret/migration/deploy/site
  yayını yok; önbellek uygulama yeniden açılınca sıfırlanır (sunucu kotası
  korur); commit yok.

## 2026-11-22 — DESIGN-31 dört eksen özeti (ADR-047)

Kullanıcı: "Evet, başla"; eksen eşlemesi düzeltmesinden sonra "Şimdi kur,
dürüst durum".

- ADR-047 madde 5 düzeltildi: eşleme eski `domain/models/exercise.dart`
  `Skill` listesinden yazılmıştı; canlı uygulama `TrainerKind` kullanır,
  `TrainerKind.pitch` dokunmalı nota tanımadır (Kulak).
- `domain/skill_axes.dart`: `SkillAxis`, `AxisSource` (tap, microphone,
  practiceLadder), `AxisStatus` (measured, notEnoughData, indicator,
  practiceOnly, none), saf `skillAxes(...)`. Kaynaklar birleştirilmez;
  ölçülmeyen değer null.
- `TrainerStore.skillAxisSummary`: tüm `itemStats` + son 14 günün
  `byTrainer` toplamı, `koroRange`, `clapLevel`, `rhythmEchoLevel`,
  `melodyEchoLevel`.
- `stats_tab.dart`: `_AxisSummary` rozet rafı ile beceri haritası arasında;
  `axisLine`, `axisStatusLabel` test için görünür.
- Testler: `skill_axes_test.dart` (7: boş durum, 10 cevap eşiği, hafta
  karşılaştırması eşiği, aralık Kulak'a karışmaz, ritim/hafıza puansız,
  store okuması, Gelişim sekmesi render). Tam kapı 2150 + 10 skip.
- Sınırlar: `online_work_test` ilk tam koşuda bir kez düştü (ilgisiz, yük
  altında kırılgan); cihazda görülmedi; commit yok.

## 2026-11-22 — ADR-047 faz planı kararları

Kullanıcı soru kartlarında seçti: "Vocalart kalsın", "Genel müzik eğitimi",
"İkisi birden" (Premium), "7 gün, yıllıkta", "4 eksen, üstte özet".

- `DECISIONS.md`: ADR-047 (beş karar, eksen eşlemesi, null kuralı, rekabet
  riski).
- `GROWTH_ROADMAP.md`: "Plandan ayrılan noktalar" → "Kararlar"; F5 fiyat/
  deneme maddesi `[x]` (ADR-043 zaten 7 gün yıllık deneme diyordu), koçluk
  ve mağaza ürünü maddeleri ayrıldı; bir sonraki oturum güncellendi.
- Not: önceki PLAN-01 kaydında "ProPlan'da fiyat yok" doğruydu ama ADR-043
  fiyat/deneme kararını zaten içeriyordu.
- Yalnız doküman; test çalıştırılmadı, commit yok.

## 2026-11-22 — PLAN-01 12 haftalık faz planı roadmap'e işlendi

Kullanıcı: 6 fazlı "Harmonia" planını paylaştı, değerlendirme sonrası
"Evet, işle".

- `GROWTH_ROADMAP.md`: F0–F6 açık kapı listesi; her madde mevcut iş ID'siyle
  (DESIGN-27–30, SHELL-03a, GROWTH-03a, PAY-02a–e, ADR-042) `[x]`/`[ ]`.
- Sıra değişikliği: cihaz pitch doğruluğu (±20 cent), analitik sağlayıcı ve
  hata takibi planın 12. haftasından F0'a (hafta 1–2) alındı.
- Kontrol: kodda analitik/hata takibi bağımlılığı yok; `ProPlan`'da fiyat
  veya deneme süresi yok; beceri enum'u
  `pitch, interval, chord, rhythm, melody, range`.
- Açık kararlar: isim, konum, Premium tanımı, deneme süresi, beceri ekseni.
- Yalnız doküman; kod/test çalıştırılmadı, commit yok.

## 2026-11-22 — DESIGN-30 motivasyon P2: yol seviyesi ve solma işareti

Kullanıcı: "P2'ye geç".

- `domain/skill_level.dart`: `pathLevel` (0–4: başlanmadı, ilk düğüm,
  yolun yarısı, tüm yol, final iki ayrı günde doğrulandı), `pathLevelName`.
  "Ustalık" denmez; eğitimci onaylı yeterlik ölçüsü değildir.
- `TrainerStore.pathLevelOf` (tamamlanan düğümler + final sınavı
  `GateEvidence.consolidated`; düşmez), `dueCountOf` (becerinin zamanı
  gelen tekrar kartları, mevcut HLR-lite).
- Gelişim › beceri haritası: her satırda `PathLevelBadge` (sayı + 4 çizgi,
  tekrar zamanı gelince mercan nokta), alt satıra "n kart tekrar bekliyor",
  başta seviyenin ne olduğunu söyleyen tek cümle.
- Koro içi meydan okuma yapılmadı (DESIGN-29: sosyal kıyas yok).
- Testler: `skill_level_test.dart` (4). `dart tool/quality_check.dart`
  geçti (2143 + 10 skip).
- Sınırlar: seviye eşikleri taslak (eğitimci onayı yok); simülatör/cihazda
  görülmedi; rozetten tekrar turuna doğrudan geçiş yok. Commit yok.

## 2026-11-22 — DESIGN-29 kullanıcı kararları: sessiz gün, sosyal kıyas yok

Kullanıcı kararları: seri kalkanı "haftada 1, kullanıcı seçer"; kalkanlı gün
seri rozetini sayar, çalışma günü rozetini saymaz; sosyal kıyas şimdilik
yok; hedef varsayılanları (10 dk → 50 XP) kalsın.

- `TrainerStore`: `quietDays` (kalıcı, sıfırlamada temizlenir), `quietOn`,
  `quietToday`, `quietDayThisWeek`, `canTakeQuietDay` (bugün çalışılmadı,
  seri > 0, bu hafta kullanılmadı), `takeQuietDay`, `undoQuietDay`.
  `streak` sessiz günü köprüler ama saymaz; `bestStreak` köprülü koşudaki
  aktif günleri sayar (`bestStreakOf(bridges:)`). `activeDayCount`
  değişmedi, çalışma günü rozetleri sessiz günü saymaz.
- Seri sayfası: "Sessiz gün" kartı (al / geri al / bu hafta kullanıldı /
  seri yok durumları), takvimde kalkan simgesi, alt başlık.
- Bugün'deki seri uyarısı ve `reminder_context` bildirimi sessiz günde
  susar.
- Testler: `daily_goals_test.dart` +6 (köprü, haftalık sınır, geri alma,
  çalışılan gün, rozet sayımı, kalıcılık, seri sayfası akışı).
  `dart tool/quality_check.dart` geçti (2139 + 10 skip).
- Sınırlar: oturum sonundaki hafta noktaları sessiz günü ayrıca göstermez;
  geçmiş bir gün için kalkan alınamaz (yalnız bugün); simülatör/cihazda
  görülmedi. Commit yok.

## 2026-11-22 — DESIGN-28 motivasyon P1: günlük hedef, görevler, seri sayfası

Kullanıcı: "P1'e geç" (öneri sayfası P1 satırları).

- `domain/daily_goals.dart`: `xpFor`, `xpGoalForMinutes` (3→20, 5→30,
  10→50, 15→80, 20→100; ders 5–8 soru ≈ 40–80 XP), `dailyXpGoalChoices`,
  `DailyQuest`, sabit üç görev (hedef, bir tur, 10 doğru). Görevler XP /
  seri / rozet vermez.
- `TrainerStore`: `dailyXpGoalOverride` (kalıcı `dailyXpGoal`, sıfırlamada
  null), `dailyXpGoal`, `xpOn`, `todayXp`, `todayQuests`, `bestStreak`;
  `weeklyXp` aynı kuralı `xpOn` üzerinden okur. `recordAnswer` günlük
  soru/doğrunun tek yazarı (doğrulandı), `recordSession` tur bitince.
- Bugün: rota kartının altında `DailyGoalCard` (halka, görevler, "Seri
  takvimini aç"); D2 gereği ilk çalışma gününden önce yok.
- `stats/streak_screen.dart`: seri hero + maskot, ay takvimi, rozet zinciri,
  sıradakine kalan gün. Seri kalkanı yok (karar bekliyor).
- Rozetler: `streak14`, `streak100`; `badge_shelf` en uzun seriyi
  `store.bestStreak`'ten okur.
- Oturum sonu (yalnız ölçülmüş tur): sıradaki adım kartının altında
  `_DayGoal` (hedef çubuğu, "Günlük hedef tamam!" yalnız çizgiyi geçen
  turda, haftanın 7 günü). İlk yerleşimde kanıt kartlarını ekran dışına
  ittiği için 3 sonuç testi düştü; kutu aşağı alındı. Turun XP'si WIDE-03
  gereği ayrıntıda kaldı.
- Ayarlar: "Günlük XP hedefi" satırı (`settings_xp_goal`).
- Testler: `daily_goals_test.dart` (12). `dart tool/quality_check.dart`
  geçti (2133 + 10 skip).
- Sınırlar: simülatör/cihazda görülmedi; ekran turunun 2.0x yazı taşma
  turu bu oturumda ayrıca çalıştırılmadı; hedef değerleri kullanıcı/eğitimci
  onayı bekleyen varsayılanlar. Commit yok.

## 2026-11-22 — DESIGN-27 motivasyon P0: konum ve cesaret maskotu

Kullanıcı: Duolingo tarzı ilerleme/teşvik önerisi istedi (öneri sayfası:
claude.ai artifact "Vocalart Motivasyon Tasarımı"), sonra "P0'ı yap".

- Önerideki P0'ın bir kısmı zaten vardı ve dokunulmadı: soru şeridi
  (`_EvidenceStrip`), "n / N" sayacı, `StreakChip`, doğru cevap disk
  kutlaması ve "+1". Önerideki "Dinle → Ayırt et → Tekrarla aşama sekmesi"
  gerçek akışa uymuyor (ders doğrudan soruyla açılır, Anlat/Söyle isteğe
  bağlı); yapılmadı.
- `curriculum.dart`: `TrainerPath.stageOf` / `stageNodes`; `lesson_flow`
  `_overview` aynı hesabı bunlardan okur.
- `lesson_flow.dart`: ders sorusunun üst satırı "Ayırt et" yerine
  `shortTitle · node.title`; kapılar kendi adını korur.
- `quiz_view.dart`: ilk denemede üst üste yanlış sayacı (`_missRun`, yalnız
  bellekte; XP/seri/ustalığa gitmez). Derste (`forceHints`) ikinci ardışık
  yanlıştan itibaren "Farkı dinle" kartında `MascotState.encourage` ve
  "Sorun değil, farkı dinle" (`quiz_review_cheer`). Kart başlık satırı derste
  44 pt sabit, gizli boyut kopyası da aynı: disk yerinde kalır. `_findTitle`
  üstündeki eski maskot yorumu silindi.
- `skill_screen.dart`: ana kart göz başlığı "SIRADAKİ DERS · BASAMAK n ·
  x / y DERS" (`skill_stage_line`); sıradaki satırın üstünde maskot +
  "BURADASIN" (`path_here`). Otomatik kaydırma eklenmedi (ana kart ve
  `skill_next` görünür kalsın).
- `docs/DESIGN_LANGUAGE.md` DESIGN-27 (§8 genişlemesi).
- Testler: `progress_cues_test.dart` (7): basamak hesabı, ikinci yanlışta
  maskot, disk konumu sabit, maskot kapalıyken yok, ders dışında yok,
  BURADASIN + basamak satırı. `dart tool/quality_check.dart` geçti
  (2121 + 10 skip).
- Ölçüm, puan, tolerans, geçme barı değişmedi. Sınır: simülatörde/cihazda
  görsel kontrol yapılmadı; büyük yazı boyutunda başlık satırı denenmedi.
  Commit yok.

## 2026-11-22 — AUTH-01 karşılamada Apple / e-posta girişi

Kullanıcı: Gizmo ekranı örneği; "başlarken kullanıcı girişi isteyelim, mail
ile ya da apple ile; maskotu güzel kullan".

- `onboarding_flow.dart` `_Welcome`: özellik kartları kaldırıldı; 210 px
  `MascotView` süzülme + gölge (azaltılmış harekette durur), giriş sonrası
  `MascotState.celebrate` 900 ms, sonra kurulum devam. `OnlineChoirScope`
  yoksa ya da giriş yapılmışsa `get_started` = "Başlayalım"; yoksa
  `ob_apple` (iOS), `ob_email`, `get_started` = "Hesapsız başla".
- `online_section.dart`: `SignInMethod { email, apple }`, `SignInScreen`
  Apple sayfası; rıza kutusu ortak `_consentBox`. Yaş kapısı iki yolda da önce.
- `ChoirBackend.signInWithApple()`; Supabase: rastgele nonce, sha256 Apple'a,
  ham nonce `signInWithIdToken`'a; iptal → null. Fake backend `appleAnswer`.
- `kit.dart`: `BigButton.foreground`, `AppleSignInButton` (Apple kuralı:
  açıkta siyah, koyuda beyaz).
- iOS: `ios/Runner/Runner.entitlements`, 3 Runner yapılandırmasında
  `CODE_SIGN_ENTITLEMENTS`. `pubspec`: `sign_in_with_apple ^8.2.0`.
- Testler: `welcome_sign_in_test.dart` (sunucusuz, Android, iOS Apple akışı,
  iptal; `TOUR_DIR` ile görseller), `goal_onboarding_test` yeni slogan.
  `dart tool/quality_check.dart` geçti.
- Sınırlar: Apple Developer yeteneği ve Supabase Apple sağlayıcısı
  açılmadı (kullanıcı yetkisi); gerçek Apple/e-posta girişi bu turda
  denenmedi; simülatör verisi onboarding'i geçmiş olduğundan karşılama
  test görselleriyle kontrol edildi.

## 2026-11-22 — DESIGN-26 ders sorusu üst ve cevap butonları

Kullanıcı: "Ayırt et" sorusundaki üst (ses/Anlat/Söyle) ve alt cevap
butonları kötü görünüyor; 4'e kadar çıkabiliyor.

- `lesson_flow.dart`: `_lead` artık `Wrap` değil. Yeni `LeadSounds`
  (eşit `Expanded` segmentler, ayraçlı, renkli şerit; 3+ segmentte ikon
  üstte); tek seste `LeadChip`. Anlat/Söyle `quiet` `LeadChip` artık
  çerçevesiz (minHeight 40), ortada ince ayraç. Anahtarlar
  (`lead_play_*`, `lead_learn`, `lead_sing`, `lesson_lead`) korunuyor.
- `quiz_view.dart` `_Options`: `WrapAlignment.center`; 3 seçenek
  `TextPainter` ölçümüyle sığarsa 3 sütun; metin stili
  `_OptionButton.textStyle` olarak paylaşıldı.
- `screenshot_tour_test.dart`: gam yolunda yeni öğe ve tekrar dersi kareleri.
- Not: aynı anda başka bir oturum `quiz_view.dart`'ta `_answerSlot`
  değişikliği yapıyordu; ara koşuda 800×600 testinde taşma görüldü (benim
  değişikliğimden önce de vardı), son tam koşu temiz: 2110 + 9 skip.
  Cihaz/büyük yazı denemesi yok.

## 2026-11-22 — GROW-04c tekrar kartı sonucu dil güvenliği

- `ReviewEnd` zamanlama açıklamasındaki “kaçırdığın/missed ones” yargısı,
  “yeniden bakacağın/cards to revisit” gözlem diline çevrildi.
- Hatırlanan kart sayısı, kayıtların doğru/yanlış değeri, HLR-lite güncellemesi
  ve sonraki gösterim tarihleri değiştirilmedi.
- `review_cards_test.dart` TR/EN nötr metnin görünmesini ve eski etiketin
  görünmemesini doğruluyor; hedefli paket **20/20** geçti, format ve analyze
  temiz. Kod testi motive edici algı veya pedagojik kabul kanıtı değildir;
  gerçek kullanıcı UXR-01 kapısı açıktır.

## 2026-11-20 — iOS IPA 1.0.34+34

- `pubspec.yaml` 1.0.33+33 → 1.0.34+34 (commit'siz). Kaynak `35c6a45` +
  çalışma ağacı (MASCOT-09, DESIGN-25). Tam kapı aynı gün geçti (2107 + 9 skip).
- `flutter build ipa --release --dart-define-from-file=<geçici: beta +
  SUPABASE_URL/KEY publishable, 1.0.33 arşivinden> --export-options-plist=
  build/ios/ExportOptions-1.0.34.plist`: exit 0. Tanım dosyası silindi.
- `build/ios/ipa/Vocalart.ipa` 42161786 byte, SHA-256 `318c3c64…a9d72`;
  1.0.34 (34), Apple Distribution: L3Z9U2B39K, `codesign --verify --deep
  --strict` geçti. Upload/TestFlight/cihaz yok.

## 2026-11-20 — MASCOT-09 değiştirilebilir, ücretli maskot

Kullanıcı: maskot Ayarlar'dan değiştirilebilsin, her karakter ücretli
olsun, 30 öneri. Commit yok.

- `ui/mascot_characters.dart`: `MascotCharacter` (id, ad, kök klasör,
  `paid`, klip seti, isteğe bağlı `ClapRig`), `mascotCharacters` (yalnız
  `standard`), `resolveMascot`/`currentMascot`, `MascotShop.salesEnabled =
  false`.
- `Mascot`, `MascotView`, `AnimatedMascot`, `MascotClipView` (önbellek artık
  dosya yoluna göre) ve `ClapBird` (katmanlar rig başına) seçili karakteri
  çiziyor. Karakterin klibi yoksa duruş, alkış iskeleti yoksa eller
  gösteriliyor; resim eksikse varsayılan kuşa düşüyor. Açılış ekranı ve logo
  marka kuşu olarak kalıyor.
- `TrainerStore.mascotId` kaydediliyor; `attachMascotOwnership` sahipliği
  bellekte tutuyor, kaydetmiyor (PAY-02 kuralı). Kaynağı henüz yok.
- `settings/mascot_picker_screen.dart` + Ayarlar satırı (maskot açıkken).
  Kilitli karakter seçilemiyor, satın alma başlatmıyor, "yakında" diyor.
- `test/trainer/mascot_character_test.dart`: 7 test (varsayılan yollar,
  kayıtlı her karakterin dosyaları, sahiplik çözümü, kayıt/sahiplik ayrımı,
  dinleyici, seçici kilit/seçim).
- `docs/MASCOT_ROSTER.md`: 30 karakter önerisi ve çizim gereksinimi.
- Tam kapı: format 0 değişiklik, analyze temiz, 2107 test + 9 skip.
- Kullanıcı kararı: karakterler ayrı satılır, Premium açmaz (kodda
  `MascotShop` notu; sahiplik `hasPro`'ya bağlanmaz).

## 2026-11-20 — DESIGN-25 maskotlu açılış ekranı

- `ios/Runner/Base.lproj/LaunchScreen.storyboard`: yazı + çizgi yerine
  ortalanmış 200 pt `LaunchImage` (clap_pose'dan, hello klibinin ilk
  karesindeki konuma oturtuldu; 1x/2x/3x). `LaunchBackground` açık #F5F9FC,
  koyu #0E1B33. Android `launch_background` #F5F9FC / gece #0E1B33.
- `assets/mascot/launch_hello.png`: aynı karenin durağanı.
- `launch_splash.dart` yeniden yazıldı (2,8 sn, dokununca geçer): hello klibi,
  3 ses halkası, 4 nota, kuşun 96 px yükselişi, `vocalart.` + söz, bilgi kartı
  ve bekleme çubuğu. `deferFirstFrame` + `precacheImage` (600 ms sigorta) boş
  kareyi önler; sayaç ilk kareden sonra başlar. Stack `StackFit.expand`
  (boş halka/nota `SizedBox.shrink` Stack'i sıfıra çekiyordu).
- `MascotClipView.placeholder`: ilk kare çözülene kadar gösterilen widget.
- Testler: azaltılmış hareket testi; `launch_splash_frames_test.dart`
  (TOUR_DIR ile iki temada kare PNG'leri); `release_identity_test` yeni yerel
  ekrana göre güncellendi. Simülatör kaydı: kuş → halkalar → yazı → kart →
  Bugün kesintisiz. Commit yok.

## 2026-11-20 — MASCOT-08 iki kanatlı ana poz, katmanlı ClapBird

Kullanıcı: "iki eli mi var? animasyon kötü"; "mikrofon tuttuğunda da aynı
hata". Commit yok.

- **Teşhis:** `06_clap` kare 5–9'da kanatlar başparmaklı ele dönüşüyor,
  solda üçüncü kanat. Kök neden ana resim `vocalart-maskot.png`: mikrofonu
  parmaklı el tutuyor + iki kanat. Mikrofonlu 03/05 klipleri aynı hatada.
- **Masko (onaylı):** mikrofonsuz pozdan alkış tekrarı $0,50 (yine el,
  iki çarpma); "Headset singer" 2 aday $0,25 (kullanıcı A'yı seçti:
  `anim_src/clap_pose.png`); A'dan hello/your turn/clap $2,00. Hello temiz
  (73 kare) → `05_hello.webp` (37 kare, 401 KB). Your turn kare ~13–20 ve
  clap yine üçüncü kanat/el → kullanılmadı. Kalan $3,50.
- **Katmanlı alkış:** `tool/mascot_clap_rig.py` (Pillow+numpy) pozu elle
  yerleştirilmiş dikiş poligonlarıyla gövde + iki kanada ayırır, kanat
  altını gövde çerçevesi içinde difüzyonla doldurur, klip ölçeğinde 512 px
  tuvale koyar → `assets/mascot/clap/{body,wing_l,wing_r}.webp` (42 KB).
  `ClapBird` `CustomPaint` ile çizer: kanat omuz etrafında yatay aynalanır
  (1 → -1) ve döner (+12° / -32°), t² hızlanma, temasta ayaklardan %3
  ezilme. `clapTiming` 29 adım @48/sn (windup/release ≈292 ms, öncekiyle
  aynı; `clapLeadInMs` değişmedi). `06_clap.webp` (anim + anim_src) silindi.
- **Test:** `clap_bird_test`: katmanlar tuvale sığar, kanatlar dinlenmede
  ayrı, temasta ortayı geçip örtüşür; saat/ticker/yeniden ebeveynleme/
  Hareketi Azalt testleri aynı. `clap_streak_test` katmanları önceden açar.
  Flutter çizimi geçici testle PNG'ye alınıp gözle kontrol edildi.
  `dart tool/quality_check.dart`: 2099 geçti, 7 atlandı.
- **03 sıra sende (onaylı, $0,75, kalan $2,75):** kanat yalnız yana/yukarı
  açılır, gövde önüne hiç geçmez diye istendi; 73 kare koyu zeminde
  incelendi, hepsi iki kanat → `03_your_turn.webp` (37 kare, 402 KB).
- **Sınır:** gerçek cihaz yok; kanat kökü kesiği yakından bakınca
  görünebilir; 01, 02, 04, 07 klipleri ve still PNG'ler eski poz.

## 2026-11-20 — Islıksız maskot, gerçek piyano tuşları, cam dinleme düğmesi (DESIGN-24)

Kullanıcı: "ıslık sesi olmasın maskottaki"; "tuş aralıkları net belli
olmuyor, gerçek piyano görüntüsü ver"; dinleme düğmesini "ilk gönderdiğim
tasarımdaki gibi liquid glass yapalım". Commit yok.

- Islık: karşılamadaki `UiCue.hello` ve köşe rehberinin `UiCue.whistle`
  çağrıları kaldırıldı (kuş sessiz); diğer arayüz sesleri aynı. Cue
  tanımları sentez kütüphanesinde duruyor, hiçbir ekran çalmıyor.
  `ui_motion_test`/`guide_corner_test` ıslık olmamasını bekliyor.
- "Hangisi?" tuşları (`quiz_view.dart` `_PianoCase`, `_SoundKey`): lake
  koyu gövde, tuşların asıldığı kırmızı keçe, beyaz tuşlar arası 3 px koyu
  boşluk, her aralıkta dekoratif siyah tuş (dokunuşu altındaki beyaz tuşa
  geçirir), tuş üstü klavye kapağı gölgesi, sağ kenar gölgesi, ön dudak.
  Cevap renklerinde harf/ikon kontrastı parlaklığa göre (koyu yeşilde
  beyaz). Piyano renkleri çizim: iki temada aynı.
- `ListenDisc` sıvı cam: şeffaf dış kabarcık (beyaz kenar, renkli gölge),
  renkli cam küre (sol üstten ışık, speküler parlama, sağ altta kostik,
  gökkuşağı kenar), glif koyu tonda beyaz/açık tonda koyu (açık temada mavi
  üstünde koyu ikon hatası düzeldi). Önizleme: `temp/listen-disc-glass-*.png`.
- `dart tool/quality_check.dart`: 2098 geçti, 7 atlandı.
- Simülatör: piyano tuşları (boş, seçili, cevap sonrası) görüldü; cam
  düğme widget görüntüsüyle iki temada görüldü, simülatörde o soru tipine
  gidilmedi. Gerçek cihazda görülmedi.

## 2026-11-20 — MASCOT-07 onboarding'de konuşan maskot (Gizmo deseni)

Kullanıcı: Gizmo: AI Tutor onboarding videosunu gösterdi, "maskotu bu
şekilde yerleştir". Commit yok.

- `motion.dart`: `GuideBubble` yerine `MascotSpeaker` — 64 px maskot
  (soft hale), adı "Vocalart" ve altında söylediği satır (yazma vuruşu,
  sonra metin). Poz değişince yaylı ölçek + solma; `react` değişince tek
  `Bump`. Azaltılmış harekette poz/metin anında; maskot kapalıyken yalnız ad
  ve satır. Semantics: "Vocalart: <satır>", liveRegion.
- `onboarding_flow.dart`: soru adımlarında (ad, hedef, seviye, dakika)
  geri + ilerleme (`_ObHeader`) ve konuşmacı sayfa geçişinin **dışında**,
  sabit; yalnız soru sayfası kayar. Poz: ad → selam klibi, hedef →
  stüdyo, seviye → dinleme klibi, dakika → kalp. Seçim (hedef/seviye/
  dakika) maskotu zıplatır. Rehber cümleleri aynı metin, akışta tek yerde.
  İlerleme çubuğu limon (`TC.sun`). Dakika adımında konuşmacıyla aynı
  şeyi söyleyen alt başlık kaldırıldı.
- Karşılama: maskot açıkken nota küresi yerine 170 px el sallayan maskot
  (selam klibi); kapalıyken küre. Hazır ekranı: üstte ortalı 112 px
  "büyüme" pozu (ölçüm yok, kupa değil), başlıklar ortalı.
- Test: `ui_motion_test` "the bird asks every question from one persistent
  header" (aynı element, poz sırası, maskot kapalıyken yok);
  `note_names_test` karşılamada küre yerine maskot bekler.
- `dart tool/quality_check.dart`: 2098 geçti, 7 atlandı.
- Simülatör: uygulama verisi yedeklenip geçici olarak ilk açılışa ve maskot
  açık duruma alındı; karşılama, hedef, seviye, dakika ve hazır ekranları
  görüldü; veri yedekten geri yüklendi (`cmp` ile aynı).
- Maskotun adı: kullanıcı kararı "Vocalart kalsın" (ayrı isim yok).
- Sınır: gerçek cihazda klip akıcılığı ölçülmedi.

## 2026-11-20 — DESIGN-22b koyu mod limon vurgu

Kullanıcı: "Evet, limona geçir". Commit yok.

- `TrainerPalette.dark`: `primary`, `sun`, `sunInk` #FFC96B → #D4F36A;
  `primaryDeep` #E6F8A8, `onSun` #1E2A0A, `limeShadow` #A9C94A, `limeDeep`
  #DDF58C. Lacivert yüzeyler aynı; `warn`/`amber`/`streak`/`onStreak`
  (uyarı ve seri) altın kaldı.
- `dart tool/quality_check.dart`: 2097 geçti, 7 atlandı (iki paletli
  erişilebilirlik denetimi dahil).
- Simülatör: Bugün koyu modda limon vurguyla görüldü.
- Sınır: koro, sınav ve çizimli ekranlar koyu-limonda tek tek görülmedi.

## 2026-11-20 — DESIGN-22 açık "gök" teması ve koyu mod

Kullanıcı: tasarım taslağını (Design canvas "Vocalart açık tema taslak")
onayladı; "açık renk olsun", "mevcut mimariyi çalışır şekilde aktar",
"dark mode butonu ve tasarımı da olmalı". Commit yok.

- `kit.dart`: `TrainerPalette` (light/dark) + `TrainerBrightness`; `TC`
  belirteçleri ve `TT` stilleri `const` değil, etkin paleti okuyan getter.
  `dark` = DESIGN-18/19 Okyanus değerleri birebir; `light` = taslağın
  paleti (kanvas #F5F9FC, kart beyaz, hero #DDEDFB→#D2E7F9, yazı #14213D,
  CTA limon #D4F36A + `onSun` #1E2A0A, `primary` #2A5FAE).
- Yeni belirteçler: `sunInk` (sun'ın yazı/ikon/çizgi hali), `onHero`,
  `heroGlass`. 27 ön plan `TC.sun` → `sunInk`; hero'daki ~30 elle
  `Colors.white` → `onHero`; seçili çip/geçiş dolgusu `primary` → `sun`;
  `BigButton` varsayılanı her yerde `sun` (`_OnHero` kaldırıldı); alt menü
  seçili rengi açıkta ink + limon hap.
- `const` temizliği analizörle otomatik (yalnız `const` anahtar kelimesi
  kaldırıldı / `const x = TC…` → getter); renk varsayılanlı opsiyonel
  parametreler `this._x` + getter fallback'e çevrildi (`AppCard`,
  `DeckCard`, `ProgressBar`, `TopBar`, `ChoiceTile`, `Segmented`,
  `TiltTag`, `ChoirWave`, `ChoirRow`, klavyeler, ayar satırı).
  Kullanıcının commit'lenmemiş dosyalarında (`mascot_clip`, `session_end`,
  `onboarding_flow`, `range_test` …) yalnız bu tür mekanik değişiklik var.
- `TrainerStore.darkMode` (kalıcı, varsayılan false, sıfırlamada false).
  `TrainerApp` açılışta `TC.use`, değişince tüm elementleri yeniden kurar ve
  tüm render nesnelerini boyar; rota ve durum korunur. Durum çubuğu
  `AnnotatedRegion` ile palete uyar; tema `brightness` paletten.
- Düğme: Bugün başlığında `AppearanceButton` (ay/güneş) + Ayarlar › Görünüm.
- Durum çubuğu `trainerStatusBar()`: yalnız status bar alanları (Android
  gezinme çubuğu siyaha boyanmaz).
- Tamamlanma yüzdesi (kullanıcı isteği): `lessonShare` = bitirilen ders /
  yoldaki ders; Bugün hızlı kartları, "Kaldığın yerden" ve Egzersizler
  beceri kutuları/“Kaldığın yer” kartında. Koro/yankı/taslak ölçümlere yüzde
  eklenmedi.
- Test: `trainer_app_test` "appearance is restored and toggles in place"
  (kayıtlı koyu açılışta uygulanır, düğme yerinde çevirir ve kaydeder);
  `accessibility_audit_test` iki paleti de denetler (12 senaryo);
  açık palette Ses/Koro geçişindeki 2.41 kontrast hatası bulunup düzeltildi.
- `dart tool/quality_check.dart`: 2097 geçti, 7 atlandı.
- Simülatör (iPhone 17 Pro, debug): Bugün açık/koyu, düğmeyle yerinde geçiş
  (durum çubuğu dahil), uygulama kapatılıp açılınca koyu korunuyor;
  Egzersizler ve bir ders sorusu açık temada görüldü.
- Sınır: tüm ekranlar (koro, sınav, paylaşım kartı, çizim/painter
  ekranları) iki temada tek tek gözle denetlenmedi; gerçek cihazda
  görülmedi. Taslaktaki ortadaki mikrofon sekmesi ve ayrı kayıt ekranı
  ürün kararı olduğu için eklenmedi; taslaktaki uydurma yüzdeler yerine
  yalnız gerçek ders/ustalık verisi gösterilir.

## 2026-11-20 — MASCOT-06 ClapBird Alkışla ritim ekranında

Kullanıcı: "Evet, bağla". Commit yok.

- `clap_rhythm.dart`: `clapLeadInMs = clapTiming.windupMs.ceil()`; `_go`
  çalınan onset'leri bu kadar kaydırır (`renderClapTrack` başta sessizlik),
  ticker `_birdClock`'u günceller; `_Step.listening` + maskot açık + hareket
  serbestken `ClapStage` yerine 240×170 kutuda `ClapBird(clock:)`.
  `_judge` ve `normalizeClapTempo` değişmedi (ritmin kendi onset'leri).
  Hazır ipucu maskota göre "Kuş alkışlar…" / "Eller alkışlar…".
- Testler: `clap_streak_test`, `clap_and_language_test`,
  `screenshot_tour_test` dinleme beklemelerine `clapLeadInMs` eklendi; yeni
  "the bird claps the reference on the beat, then hands return".
- `dart tool/quality_check.dart`: 2090 geçti, 7 atlandı.
- Simülatör: kullanıcının `showMascot:false` ayarı geçici açıldı, Alkışla
  ritim → Dinle'de kuşun 3. vuruşta birleşik, arada açık kanatları görüldü;
  ayar yeniden kapatıldı (`ear_trainer.json` ile doğrulandı).
- Sınır: gerçek cihazda oynatıcı başlangıç gecikmesi ve ses–görüntü
  senkronu ölçülmedi.

## 2026-11-20 — MASCOT-05 Masko klip seti ve ClapBird

Kullanıcı: "kredi yükledim, başla; alkışı iyi düşün". Commit yok.

- **Masko (onaylı, $4,375):** mikrofonsuz poz `Ready stance`
  (transparent 2d6bca50…); klipler: Single clap 2 sn döngü, Listening,
  Your turn (mikrofonlu pozdan), Great job, Try again, Celebrate (3 sn,
  tek sefer). Kalan bakiye $6,25.
- **Kontrol:** her klip koyu zemin üstünde kontak sayfasıyla incelendi;
  "sıra sende"deki beyaz kutu yalnız alfa=0 altındaki RGB idi (alfa temiz).
  Kutlama `mascot_clips.sh` zoom uyarısı x1,065.
- **Alkış:** bbox genişliği kanatlar gövde önündeyken temas göstermez;
  kareler gözle incelendi: Masko 11–23 arası birden çok çarpma yapmış.
  12↔23 birleştirme PSNR 21,8 dB (kafa 7 px kayıyor) → reddedildi. Kare
  5–12 + 11–5 ayna dizisi → `anim_src/06_clap.webp` → `mascot_clips.sh
  --fps 24` → `anim/06_clap.webp` (15 kare, 155 KB).
- **Kod:** `clap_timeline.dart` (`ClapTiming`, `ClapTimeline`,
  `onsetsFromGaps`; kısmi açılmada span eşleşmesi), `clap_bird.dart`
  (paylaşılan kare önbelleği, ref sayımıyla serbest bırakma, iç ticker
  veya dış `clock`, `clap-frame-N` anahtarı). `MascotClip.celebrate`,
  katalog, `session_end` ve `range_test` sonuç maskotunda `playClip`.
  `mascot_preview` tüm Masko klipleri + 4 alkış ritmi.
- **Test:** `clap_timeline_test` (13: 60/120/180 bpm, sekizlikler, düzensiz,
  0'da onset, tek onset, hatalı girdi), `clap_bird_test` (asset ayna ve
  temas, saat takibi, fromGaps ticker'ı durur, yeniden ebeveynlemede ritim sürer, Hareketi Azalt).
  `dart tool/quality_check.dart`: 2089 geçti, 7 atlandı. Bağımlılık
  değişiminde ritmin baştan başlaması düzeltildi (regresyon testi var);
  `warmUp` kareleri uygulama boyunca tutar.
- **Sınır:** ClapBird Alkışla ritim ekranına bağlanmadı (ürün kararı);
  still PNG'ler eski karakter; gerçek cihaz/insan kontrolü yok.

## 2026-11-20 — MASCOT-04 Masko "merhaba" klibi (welcome)

Görev: düzeltilmiş maskot Masko ile el sallasın, karşılama durumuna eklensin.
Commit yok.

- **Masko:** maskot `LoveBird` (45b04677…, `vocalart-maskot.png`'den);
  eski `lovebird` (kapalı göz, mor kulaklık) kullanılmadı. `animate_mascot`
  kaynak = maskotun şeffaf referans görseli, 3 sn, `loop: false`, hareket:
  bir kanatla selam, hafif zıplama, mikrofon diğer kanatta, süs yok.
  Ücret $0,75 kullanıcı onayıyla; kalan bakiye $0,25 (yeni Standard klip
  için yetmez).
- **Dönüşüm:** şeffaf VP9 WebM (720 px, 24 fps, alpha_mode 1) `libvpx-vp9`
  ile RGBA karelere → `img2webp` q90 kaynak `assets/mascot/anim_src/05_hello.webp`
  (2,9 MB, bundle dışı) → `tool/mascot_clips.sh` → `assets/mascot/anim/05_hello.webp`
  (320 px, 37 kare × 83 ms, 399 KB, zoom uyarısı yok). Kontak sayfası: doğru
  karakter, el sallıyor, şeffaf, süs yok.
- **Kod:** `MascotClip.hello`; `mascotCatalog[MascotState.welcome]` =
  `sarki` + `clip: hello`; `onboarding_flow.dart` hazır sayfası
  `playClip: true` (öncesi `still: true`); `mascot_preview.dart`'a
  "05 Masko hello" hücresi. Hareketi Azalt / maskot kapalı / yükleme hatası
  yolları değişmedi (still poz → çizim yedeği).
- **Kontrol:** `dart tool/quality_check.dart` geçti: format, analyze,
  2070 test + 7 atlandı; `mascot_clip_test` yeni klibi de şeffaf ve >20 kare
  olarak doğrular.
- **Sınır:** cihaz/simülatörde oynatma ve önizleme ekranı gözle denenmedi.
  Masko linkleri özel ve geçici; kopya repoda.

## 2026-11-20 — LISTEN-01 kaydını dinle, WARMUP-01 ısınma, DUET-D1 kendinle düet

Kullanıcı: "kaydı dinle olsun, vokal ısınma olabilir, koro düeti ok
fazlandır, dış kapılar ok". Commit yok.

- **LISTEN-01:** `_TrainerPitchBackend.readRecording` son PCM'i
  `lastRead`'te tutar; `TrainerPitchSingSession` kalibrasyon okumasını atar,
  biten denemenin PCM'ini `_take` olarak bellekte saklar. `listenBack()`
  `Pcm16Wav` ile referans oynatıcıdan çalar; `startAttempt`/`calibrate` önce
  oynatmayı durdurur ve take'i atar; `close` siler. Kart: `sing_listen_back`
  + not. Metinler "cihazda geçici" der (bellek + oynatıcının geçici
  `clip.wav`'ı); çökmede `resonia-clip-` klasörü açılıştaki
  `OrphanAudioCleaner` ile silinir. `SingleToneSessionController`'ın analizden önce dosyayı silmesi
  değişmedi; take bellekte tutulur, oynatıcı WAV'ı geçici `clip.wav`'a yazar,
  oturum kapanınca silinir.
- **Gizlilik metni:** eski beta sayfası "analizden sonra silinir" → "cihazda
  işlenir… son deneme bellekte, ekrandan çıkınca silinir"; trainer
  Ayarlar › Gizlilik'e son deneme cümlesi. Web gizlilik sayfaları
  ("telefonunda işlenir") doğru kaldığı için değişmedi.
- **WARMUP-01:** `prepare/warm_up_screen.dart`: mırıldanma, dudak titretme,
  beş nota "mi-a"; her tekrar yarım ses yukarı; `echoRange` aralığında,
  kenarlardan 2 yarım ses içeride, dar aralıkta tekrar sayısı azalır.
  Mikrofon yok, puan/kayıt yok, çıkışta ve arka planda ses durur. TASLAK
  etiketi ve zorlanma/tıbbi değil uyarısı. Egzersizler › Lab'da `lib_warmup`
  (Lab sayısı 5 → 6, `strategy_batch_test` güncellendi). Bugün rotasına
  eklenmedi.
- **DUET-D1:** `layerVocal` (wav_io): ilk kaydın sesi, `mixTake` ile aynı
  saatle, count-in temiz, eşliğe eklenir. `TakeController.duetAccompaniment`.
  `TakeScreen`: eşlikli kayıt incelemesinde `take_duet`; düet alt klasörde,
  `take_keep` gizli (gönderilemez), `take_duet_back` ilk kayda döner;
  hoparlörde başlamaz. Kesinti/hata/izin reddinde kurulum sayfasında da
  `take_duet_back` görünür; ilk (gönderilmemiş) kayıt kaybolmaz. Düet fazları belgesi eklendi. TakeScreen akışı için
  widget testi yok (gerçek kayıt motoru gerekiyor); controller ve karışım
  birim testli.
- **Testler:** take dinleme (bellek, sıra, kapanış), UI'da dinleme düğmesi,
  ısınma yerleşimi (4 parti + dar aralıklar) ve çıkışta durma, düet katmanı
  ve karışım sınırı. Tam kapı: format/analyze temiz, 2069 test + 7 skip.
- Açık: cihazda dinleme/düet gecikmesi; ısınma ve düet ses dengesi kulakla
  ayarlanmadı; ısınma içeriği eğitimci onayı bekliyor.

## 2026-11-20 — Gece paketi: ana ekran, plan, perde izi, yavaş dinleme

Kullanıcı "tüm işleri fazlara ayır, testleri sona bırak" dedi; kararı veya dış
kapıyı gerektirmeyen kod işleri yapıldı. Commit yok.

- **PERF-02 (Faz 1):** `_TodayTab._load` tek `defaultMeasuredCatalog()`'u
  dört görünüme verir. `SkillStatusEvaluator.memoState` + `stateOf(memo:)` +
  `TodayPlanner.recommend(memo:)`; `HomeData.build` her alıştırmanın durumunu
  bir kez hesaplar (eskiden yol + düğüm + öneri için ayrı ayrı). Saf
  fonksiyon; puanlama/kural değişmedi. Ölçülmüş hız kazancı yok (profil
  alınmadı).
- **KEY-01 (Faz 2):** `SkillPath` satırları `('node', id)`, aşama başlıkları
  ilk düğüm id'siyle anahtarlı; `_StartingCheckCard`/`_ResumePracticeCard`
  anahtarı listelendikleri yere taşındı (test anahtarları aynı).
- **PLAN-01 (Faz 3):** `DailyPlanScreen.onBudgetChanged`; Bugün süreyi bellekte
  alır, plan kapanınca dosyadan yeniden okumaz (bekleyen kayıt yarışı kapandı).
- **TRACE-01 (Faz 4):** `singTracePoints` + `SingTraceChart`: "Söyle"
  sonucunda pitched karelerin hedefe göre cent izi, ±600 sınır; oktav hatası
  kenarda boş nokta, hedefe yakın görünmez. Tolerans bandı/hüküm yok, saklanmaz.
  "Kaydını dinle" **yapılmadı**: oturum kaydı analizden önce siliyor ve
  uygulama bunu kullanıcıya vaat ediyor; değiştirmek kullanıcı kararı.
- **ECHO-SLOW-01 (Faz 5):** `slowEchoSpec` (aynı notalar, 2× yavaş) ve
  `echo_slow` bağlantısı; ölçülen tur/pencere/seviye normal hızda. Tur
  başlarken `TrainerAudio.stop()`; `MelodyEchoScreen(examMode:)` sınavda gizler
  (Bugün rotası `onRoundFinished` kullandığı için ayrı bayrak).
  Ekrandan çıkınca ve uygulama arka plana geçince yavaş çalma durur
  (`_stopSlow`); yoksa ~13 sn'lik çalma sonraki ekranın ortam ölçümüne
  karışabilirdi. Testi düzeltme olmadan kırmızı, düzeltmeyle yeşil.
- İz başlığı "Algılanan perde": periyodik sinyal öğrencinin sesi diye
  sunulmaz.
- **Ürün sorusu:** "Yavaş dinle" normal hızdaki ve seviye açabilen turdan önce
  kullanılabiliyor; yardımlı dinlemenin seviye açmaya sayılması kullanıcı
  kararı, değiştirilmedi.
- **Testler (Faz 6):** memo eşitliği, SkillPath anahtarları, kaydı bitmeyen
  tercih ile plan süresi, iz noktaları (hedef/oktav/sessizlik), UI'da iz
  görünürlüğü, yavaş dinleme süresi ve sınavda gizlenmesi. Tam kapı:
  format/analyze temiz, 2042 test + 7 skip geçti.
- Yapılmayan (karar/dış kapı): vokal ısınma (eğitimci içeriği), koro düeti,
  sınav ezgi transpozu kararı, iskelet kuralı, fiyat, cihaz doğruluğu,
  akor kayıtları, yayın.

## 2026-11-20 — RANGE-01 "Söyle" hedefi ölçülen aralığa oturtuldu

- Tespit: ezgi tekrarı (`echoRange`) ve dersin genel bölgesi (`suggestPart`
  → `voicePart` → `fit`) zaten aralık testini kullanıyordu. STRAT-05
  belgesindeki "sonuç dersleri etkilemiyor" satırı düzeltildi.
- Boşluk: `TrainerPitchSingTarget` hedefi `register.rootC + perde sınıfı`;
  10 örnek aralıkla hesapta dar seslerde orta bölgede 12 hedefin 2–4'ü, pes/tiz
  bölge alıştırmalarında 12'ye kadarı ölçülen aralığın dışındaydı.
- `music.dart`: `measuredRange(koroRange)` (≥9 yarım ses, yoksa null);
  `echoRange` bunu kullanır (davranış aynı).
- `TrainerPitchSingTarget.forNode(measuredRange:)` + `singableMidi`: aynı
  perde sınıfının, önce kenarlardan 2 yarım ses içeride, yoksa aralık içinde
  en yakın oktavı; sığmazsa ders notası. `octaveShift` alanı.
- `PitchSingCard(octaveShift:)`: sıfır değilse `sing_octave_note` satırı;
  hedefin sessizce kaymaması kuralına uygun. `LessonFlow` bağlar.
- Değişmeyen: kart puansız, ilerleme/geçmiş/tolerans aynı; dinleme demosu,
  quiz bölgeleri, sınav, aralık testi yoksa hedef (mevcut 64/60 testleri).
- Testler: 9 birim (`trainer_pitch_sing_session_test`), 2 arayüz
  (`trainer_pitch_sing_ui_test`). Tam kapı: format/analyze temiz, 2033 test +
  7 skip geçti. Gerçek mikrofon/cihaz denemesi yok.
- Açık karar: sınav yolundaki ezgi adımı `MelodyEchoScreen` üzerinden
  öğrencinin aralığına kaydırılıyor; dokunulmadı.

## 2026-11-20 — STRAT-05 gelir sıralı rakip ve özellik analizi (kod yok)

- Web araması: Smule, Moises, StarMaker, Vocal Image, Simply Sing ~1 M$/ay
  bandında (tahminler çelişkili, sıra kesin değil); Appcompanist, Vocalista,
  Sing Sharp, Riyaz, Erol küçük. Yousician şirket toplamı referans olarak
  ayrı. Singing Carrots için gelir verisi yok.
- En yaygın özellikler: canlı pitch, her denemede puan, aralık testi →
  kişiselleştirme, şarkı kataloğu, günlük plan + seri, ısınma.
- Vocalart karşılaştırması kod okumasıyla yapıldı (`range_test`,
  `live_pitch_tracker`, `breath_screen`, koro, paylaşım kartı mevcut).
  Cihazda veya uygulamalar indirilerek denenmedi.
- Belge: `docs/product/RAKIP_GELIR_OZELLIK_ANALIZI_2026-11-20.md`.

## 2026-11-20 — PERF-01 ana ekran sekme yenilemesi ve bütçe çift yüklemesi

- `HomeScreen`: `_refresh` sayacı `_TodayTab`/`SkillMapScreen` anahtarındaydı;
  Bugün veya Gelişim'e her dokunuş iki sekmeyi de yok edip yeniden kuruyordu
  (görünmeyen sekme dahil çift geçmiş okuması, tercihlerin yeniden okunması,
  kaydırma ve kayıt durumunun kaybı). Yerine sekme başına `refreshToken`;
  `didUpdateWidget` yalnız seçilen sekmenin verisini yeniler, durum korunur.
  Aynı sekmeye yeniden dokunmak hâlâ yeniler (önceki davranış).
- `_TodayTab`: kayıtlı günlük süre 12 değilse ilk yükleme 12 ile yapılıp süre
  gelince ikinci kez okunuyordu (iskelet → içerik → iskelet). Süre artık geçmiş
  okunduktan sonra okunur; yükleme beklerken gelen süre aynı yüklemede
  kullanılır. Bitmiş veri farklı süreyle kurulduysa yeniden yüklenir
  (`_dataBudget`). Tercih okuması ekranı hiç bloklamaz; zaman aşımı yok.
- `DailyPlanScreen` kapanınca tercihler yeniden okunur: planda seçilen süre
  önceden Bugün'e ancak sekme sıfırlamasıyla yansıyordu. Not: plan ekranı
  `saveDailyBudget`'i beklemeden kapanabilir; dosya kaydı okumadan yavaşsa eski
  süre görünebilir (cihazda doğrulanmadı).
- Küçük: `todayStepText` tek sefer; Pratik/Profil sekme widget'ları girdileri
  değişmedikçe yeniden kullanılır.
- `test/features/home_tab_refresh_test.dart` (3 test): sekme başına okuma
  sayısı, kayıtlı süreyle tek okuma, plan sonrası süre. Üçü de eski kodda
  kırmızı, yeni kodda yeşil. Mevcut ana ekran/haftalık hedef/kabuk testleri
  (38) geçti.
- Tam kapı: ilk koşuda 3 trainer testi, o sırada yarım olan STRAT-04c
  değişikliği yüzünden kırmızıydı (bu düzeltme geri alınınca da kırmızı).
  STRAT-04c tamamlanınca `dart tool/quality_check.dart` geçti: format/analyze
  temiz, 2022 test + 7 skip.
- Yapılmayan (inceleme bulguları): yeniden yüklemede iskeletin içeriği ve
  kaydırmayı sıfırlaması (bayat veri kuralı, ürün kararı); `HomeData.build` ve
  planlayıcılarda katalog/durum hesaplarının tekrarı ve `retained` ikili
  döngüsü; `SkillPath` satırlarında ve koşullu kartlarda liste anahtarları.

## 2026-11-20 — STRAT-04c Egzersizler ekranı: tasarım 2 (hero + renkli ızgara)

- Kullanıcı 5 tasarım önerisinden 2'yi seçti ("2 olsun").
- `koro_hub.dart`: Kulak ve Solfej bölümü sekmenin başına alındı (kategori
  sırası Tümü · Kulak ve Solfej · Ses Akademisi · Sınav Hazırlık). Başta
  "KALDIĞIN YER" hero kartı (`lib_continue`): Bugün rotasının seçtiği beceri
  (`focusTrainer`), sıradaki ders, ders sayısı, basamak, altın ilerleme ve
  "Derse devam et" (`lib_continue_go` → `LessonFlow`).
- Beş ders yolu 2 sütunlu renkli karolar (`skill_<id>` anahtarları korundu):
  renkli simge çipi, ders sayısı, ustalık çubuğu. Renkler mevcut belirteçlerden
  `skillTone(kind)` (kit.dart). Vadesi gelen tekrar kartları altın kenarlı
  "Tekrar" karosu (`lib_review` → `ReviewSession`); tek kalan karo tam genişlik.
- Testler: yeni `exercise_library_design_test.dart` (hero, karolar, ders açma,
  tekrar karosu); kütüphane sırasını varsayan 3 test ve ekran turu kaydırmalı
  hâle getirildi. Tam kapı: format/analyze temiz, 2022 test + 7 skip geçti.
  Gerçek cihazda görülmedi.

## 2026-11-19 — iOS arşiv 1.0.33+33 (IPA dışa aktarımı bekliyor)

- `pubspec.yaml` 1.0.32+32 → 1.0.33+33 (commit'siz). Kaynak `df87ecb`;
  tam kod kapısı aynı gün geçti (2015 test + 7 skip).
- `flutter build ipa --release --dart-define-from-file=<geçici: beta +
  SUPABASE_URL/KEY publishable, 1.0.32 arşivinden> --export-options-plist=
  build/ios/ExportOptions-1.0.33.plist`: Xcode arşivi tamam
  (`build/ios/archive/Runner.xcarchive`, CFBundleVersion 33, 210,9 MB).
  Geçici tanım dosyası silindi.
- **Dışa aktarım başarısız:** "No Accounts" ve "No iOS Distribution signing
  certificate (L3Z9U2B39K)". Anahtarlıkta yalnız Apple Development sertifikası
  var; Xcode'da oturum açık hesap yok. IPA üretilmedi; upload/TestFlight yok.

## 2026-11-19 — STRAT-04b erişilebilirlik kontrast denetimi yanlış alarmı

- `accessibility_audit_test` "standart" kırmızısı (Gelişim "Rozetler", 1.77)
  gerçek kontrast sorunu değildi: başlık gövde viewport'unun alt kenarına
  2 px uzaklıktaydı; Flutter'ın stok kontrolü metin kutusunu 4 px büyütüp
  örneklediği için alttaki sekme çubuğunun `TC.line` kenarlığını metin rengi
  sandı. Metin beyaz (`TC.ink`) ve tamamen görünür (yakalanan ekranla doğrulandı).
- `test/support/visible_text_contrast.dart`: kaydırma görünümünün iç kenarına
  4 px içinde duran metin, kesik metin gibi stok sonuçtan düşülür; ekran
  kenarıyla çakışan kenar düşülmez. Uygulama kodu değişmedi.
- 2 yeni yardımcı testi: sekme çubuğundan uzak soluk metin hâlâ kalır;
  çubuğa bitişik net metin geçer. Eski "görünür soluk metin kalır" ve "kesik
  metin düşülür" testleri korunur.
- Tam kapı: format temiz, analyze temiz, 2015 test + 7 skip, **geçti**.
  `range_result_share_test` ve `choir_screens_test` tam koşuda birer kez
  kararsız düştü, tek başına ve sonraki tam koşuda geçti.

## 2026-11-19 — STRAT-04a tasarım düzeltmeleri D1–D4 ve kilit sayfası

- D1: `practiceGoalChoices` görünüm sırası; "Konservatuvar sınavına çalışmak"
  onboarding ve Ayarlar'da 2. sırada. Enum sırası (kayıt/gün döngüsü) aynı.
- D2: Hiç çalışmamış kullanıcıda Bugün'deki "0 gün seri / 0 gün bu hafta"
  kartları gizli; ilk cevapla gelir. Kopan seride "0" gösterimi değişmedi.
- D3: Ders sonu durum etiketleri ÖLÇÜLDÜ/ÖLÇÜLMEDİ → BU TURDA/PUANSIZ;
  XP ve rozet feragatleri kısaldı; Bugün'deki tekrar eden gizlilik satırı
  kaldırıldı (onboarding ve mikrofon kontrolünde duruyor). Ölçülmeyen değer
  hâlâ puan üretmez; DENEYSEL etiketi korundu.
- D4: Beceri sayfasında basamak başlığı yeni öğeleri sayar; kapı açıkken
  ücretli basamakta PREMIUM etiketi ve satırda taç ikonu (gri sıra kilidinden
  ayrı). Sıra kilitli satır "Önceki dersi tamamla" yerine dersin konusunu yazar.
- `ProLockScreen` "Yolun devam ediyor": basamak no, ders sayısı, yeni öğeler,
  ücretsiz kalanlar. Satın alma yok; `gateEnabled`/`salesEnabled` kapalı.
- 4 yeni test (kilit önizlemesi, basamak etiketi kapı kapalı/açık, sıfır
  kartlar). Format temiz, analyze temiz, 2012 test + 7 skip; 1 kırmızı:
  `accessibility_audit_test` "standart" (Gelişim'de "Rozetler" başlığı kontrast
  1.77) — commit'li HEAD'de de düşüyor, bu dilimden bağımsız. `choir_screens_test`
  ilk tam koşuda bir kez düştü, tek başına geçiyor (kararsız). Cihazda görülmedi.

## 2026-11-19 — STRAT-04 tasarım, Premium ayrımı ve müfredat analizi (yalnız belge)

- [UX_PREMIUM_MUFREDAT_ANALIZI_2026-11-19.md](./docs/product/UX_PREMIUM_MUFREDAT_ANALIZI_2026-11-19.md):
  86 ekranlık yerel tur üzerinden tasarım incelemesi (D1–D12), rakip ücret/
  paywall/zorluk araştırması, Premium ayrımı seçenekleri, dönemli müfredat
  önerisi, eksikler listesi ve 10 kullanıcı kararı (K1–K10).
- Sayım: 5 ders yolu 128 durak (ücretsiz 35), ritim 20/7, ezgi 14/6.
- Kod, ADR-042/043, `ProPlan` ve fiyat değişmedi. Ekranlar test render'ı,
  cihaz değil; rakip verisi masa başı, bir kısmı doğrulanmadı.

## 2026-11-19 — GROW-04b çekirdek ders sonucu dil güvenliği

- `SessionEnd` çoklu karışıklığı artık “toplam N seste ayrım karıştı” /
  “N sound distinctions mixed up” diye açıklar; “hata/mistake” yargısı
  kaldırıldı.
- Kısa, kayıtsız tekrar eyleminin semantics etiketi “Karışanları tekrar et” /
  “Retry the mix-ups” oldu. Görsel başlık zaten karışan sesleri söylüyordu;
  erişilebilir eylem metni aynı dile getirildi.
- `result_language_test.dart` iki farklı sesin karıştığı deterministik sonucu,
  yargılayıcı eski metnin yokluğunu ve yeni erişilebilir eylem etiketini kapsar.
  İlk hedefli koşuda semantics-tree finder birleşmiş düğümü bulamadı; ürün kodu
  değiştirilmeden doğrudan `Semantics` widget sözleşmesi denetlendi. Sonuç dili
  **8/8**, route/gate/celebration dahil hedefli paket **49/49** geçti;
  `flutter analyze` ve diff temiz.
- Puan, doğruluk, %80 ara-durak eşiği, kayıt/ilerleme ve deneme seçimi
  değişmedi. Kod testi öğrenci algısı değildir; gerçek kullanıcı/eğitimci
  UXR-01 ve diğer sonuç yüzeylerinin dil taraması açık. Commit/push/deploy yok;
  Agora değiştirilmedi.

## 2026-11-19 — CHOIR-B9a AAC yalnız gerçek küçülmede seçilir

- Mevcut CHOIR-B9 hattı incelendi: koro WAV'ları yükleme öncesinde yerel
  iOS/Android codec ile AAC-LC/M4A'ya çevriliyor; analiz/kayıt PCM/WAV hattı
  değiştirilmedi.
- `_compressed`, codec'in yalnız başarı/boş-olmayan çıktı sinyaline güvenmek
  yerine kaynak ve hedef byte boyutlarını karşılaştırıyor. Hedef küçük değilse
  M4A siliniyor ve WAV yükleme fallback'i kullanılıyor; kayıt kaybedilmiyor.
- Fake codec artık gerçek küçülen çıktı üretir; ayrıca daha büyük çıktı dönen
  codec regresyonu WAV'ın korunduğunu ve artık M4A bırakılmadığını doğrular.
- `test/choir/online_work_test.dart` **14/14**, tam Flutter **2008 geçti + 7
  opt-in atlandı**; `flutter analyze` ve `git diff --check` geçti. Fiziksel
  Android codec/kalite, gerçek kayıt ve
  gerçek Drive aktarımı çalıştırılmadı; önceki iOS simülatör/Android compile
  kanıtının ötesinde cihaz iddiası yok. Commit/push/deploy yok; Agora
  değiştirilmedi.

## 2026-11-19 — GROW-02c doğrulanmış app-link/QR kapısı

- `RangeAppLinkEvidence`, URL'yi yalnız `verified` association kanıtıyla
  yayınlar. HTTPS, exact `/range`, boş user-info/query/fragment ve dolu
  AASA+assetlinks referansı zorunlu; diğer durumlarda `publishableUri=null`.
- Compile-time adapter `RANGE_APP_LINK`,
  `RANGE_APP_LINK_ASSOCIATION_VERIFIED` ve
  `RANGE_APP_LINK_ASSOCIATION_REFERENCE` değerlerini fail-closed çözüyor.
  Eksik/bozuk yapılandırma paylaşım kartına link taşımaz. Bugünkü üretim
  yapılandırmasında domain kanıtı yok; QR/link görünmez ve paylaşım metni
  önceki gizlilik-minimumlu içerikte kalır.
- Doğrulanmış fixture'da 9:16 karta QR ve erişilebilir görsel etiketi eklenir,
  paylaşım metnine aynı URL girer. İlk 142 px kadranlı deneme 47 px taştı;
  linkli varyant 96 px kadran + 42 px QR ile düzeltilip testle kilitlendi.
- Tam koşunun ilk denemesi dört eşzamanlı UI flake'i verdi; somut GuideCorner
  dosyası izole **6/6** geçti. İkinci tam machine koşusu **0 hata** verdi
  (2261 success event, 7 skip; hidden harness olayları dahil). Son environment
  wiring'inden sonra range/share/ladder/ListenDisc hedefli **25/25** ve
  `flutter analyze` geçti; ilgili dosyalar format açısından temiz.
- Ayrı kalite bulgusu: ilk karede `playing=true` olan `ListenDisc`, inherited
  motion ayarını `initState` içinde okuyordu. İlk iş `didChangeDependencies`e
  taşındı ve doğrudan regresyon eklendi; görsel/süre davranışı değişmedi.
- Gerçek domain seçimi, hosted AASA/assetlinks, Associated Domains/Android
  intent filter, cihazda uygulama açılışı, QR tarama ve mağaza kurulumu
  yapılmadı. Commit/push/deploy yok; Agora değiştirilmedi.

## 2026-11-19 — MASCOT-02 merkezi maskot kataloğu ve "Maskotu göster" ayarı

- Yeni `lib/trainer/ui/mascot_catalog.dart`: ekranlar poz/klip adı istemez,
  anlamlı `MascotState` ister (welcome, reading, lessonStart, examStart,
  listening, yourTurn, correct, tryAgain, celebrate, progress, choir, breath,
  breathDone, encourage, quiet). `mascotCatalog` durum → (`MascotPose` still,
  isteğe bağlı `MascotClip`, `MascotMotion`) eşler; tek düzenleme noktası.
  Yedek sırası: klip (yalnız hareket izinliyse) → still PNG → eski çizilmiş kuş.
  Hareketi azalt'ta klip yerine still poz. Logo/`LaunchSplash` marka işaretidir,
  maskot değil; ayardan etkilenmez.
- `TrainerStore.showMascot` (varsayılan true; kayıtta yoksa true) +
  Ayarlar'da `mascot_toggle`. `mascotEnabled(context)` rebuild bağımlılığı
  kaydeder; açık ekranlar anında izler. Kapalıyken `MascotView` hiçbir şey
  çizmez; boşluklar çağıran yerde maskotla birlikte kalkar (LessonHero,
  Bugün, Gelişim, Koro, ders/aralık sonucu, nefes, onboarding, GuideBubble).
  GuideCorner kapalıyken yalnız mesaj balonu kalır. Kapalıyken klip warm-up,
  GuideBubble nefes animasyonu çalışmaz. `pitch_sing_card`: dinleme anında
  klip yerine mevcut orb + hoparlör ikonu; doğru nota işareti tek başına tik.
- Hata düzeltmesi: `MascotClipView`, önbellekte ilk kare varken Hareketi Azalt
  ayarı bilinmeden başlıyor ve klibi oynatıyordu; yükleme artık ilk
  `didChangeDependencies`'te.
- Test: `mascot_setting_test.dart` (varsayılan/kalıcılık, canlı aç-kapa ve
  boşluk, hareketi azalt, Ayarlar→Bugün), `guide_corner_test.dart` güncellendi.
  iOS simülatörü (iPhone 17 Pro, sürüm debug): mevcut kurulumda varsayılan açık,
  Ayarlar'dan kapatma, Bugün kartında kuş ve boşluğun kalkması, uygulamanın
  yeniden başlatılmasında tercihin korunması elle görüldü.
- Kalite kapısı (`dart tool/quality_check.dart`): format 583/0, analyze temiz,
  2007 test geçti + 7 atlandı. İlk koşuda `range_result_share_test` yükleme
  aşamasında düştü (aynı anda başka test süreci vardı); ikinci koşuda geçti.
- Sınırlar: gerçek cihaz, VoiceOver, büyük yazı ve Hareketi Azalt simülatörde
  denenmedi (Hareketi Azalt yalnız widget testi). Ders akışının tamamı kapalı
  maskotla simülatörde baştan sona gezilmedi; ses oynarken gösterge ve hızlı
  çift dokunuş simülatörde doğrulanmadı. Gözlem (düzeltilmedi): ana kabuktaki
  rehber balonu 7 sn boyunca alt eylem düğmesini örtüyor.

## 2026-11-19 — DESIGN-23b seri çipi her yerde (kullanıcı kararı)

- Ezgi tekrarı (seviye etiketinin yanında, `echo_streak`) ve ses sayısı
  (başlığın yanında, `voices_streak`) büyük seri afişi yerine `StreakChip`
  kullanır. Ses sayısında doğru cevapta dinleme halkası da yeşil onayla
  kapanır (`celebrate`). Kullanılmayan `StreakBanner` ve `scorePraise`
  kaldırıldı; teşvik cümlesi (`streakMessage`) çipin ekran okuyucu
  etiketinde kaldı.
- Tam kapı geçti, 2007 test + 7 atlandı; 2.0x tur 0 taşma. Ezgi tekrarı
  çipinin otomatik testi yok (mikrofon oturumu gerekir). Commit yok.

## 2026-11-19 — DESIGN-23 doğru cevap efekti, üst üste seri, alkış ritmi deneyimi

- Soru başlığının yanındaki tepki maskotu kaldırıldı (kullanıcı kararı).
- Doğru cevap (kullanıcı seçimi: seçenek 2): `ListenDisc` ayrı dosyaya
  taşındı (`quiz/listen_disc.dart`, `quiz_view.dart` dışa aktarır). Doğru
  cevapta halka yeşile döner ve kapanır, daire yeşil onaya dönüşür, sekiz
  küçük kıvılcım saçılır; "Tekrar dinle" yazısı yer tutarak gizlenir.
  Hareket azaltmada anında son hal.
- Üst üste seri (kullanıcı seçimi: seçenek 5): sınavda ilk denemede
  doğrular `RoundStreak` ile sayılır (yalnız bellekte; XP/günlük seriye
  gitmez). Başlık satırında ortak `StreakChip` ("🔥 2 üst üste"), "+1"
  yeşile dönen şerit bölümüne uçar, bölümde parlama geçer.
- Alkışla ritim: ellerin arkasındaki gri dolu daire yerine alkışta parlayan
  ince halka; Dinle → Say → Alkışla adım şeridi (`clap_phases`, ekran
  okuyucuya "Adım n / 3"); sayımda dört büyük nokta (`clap_count_pips`);
  geçişte yeşil onay (`clap_pass_tick`); seri afişi yerine seviye etiketinin
  yanında `StreakChip` (`clap_streak`, "2 üst üste · %100"). Hazır metni
  kısaldı. Ölçüm/eşik/tolerans, ilk alkış çapası, tempo normalizasyonu ve
  geçme barı değişmedi. Dosya bölünmedi (görünür deneyim öncelikli).
- Testler: `yes_no_disc_test` +2 (kutlama, seri), `clap_streak_test` çip
  olarak güncellendi, `clap_and_language_test` adım/sayım kontrolleri. Tur
  alkış hazır/sayım/sonuç adımlarıyla genişledi; 1.0x ve 2.0x 0 taşma.
- **Sınır:** Simülatörde mikrofon alkış algısı doğrulanamaz; sıra sende ve
  sonuç ekranları sahte dinleyiciyle test edildi. Ezgi tekrarı ve ses
  sayısı ekranları hâlâ büyük seri afişini kullanır. Commit yok.

## 2026-11-19 — DESIGN-22 üst geçiş tek iOS tarzı toggle, egzersiz araması kaldırıldı

- `home_shell.dart` `_ModeBar`: "Ses eğitimi / Koro" iki ayrı düğme yerine
  tek ray (kart + çizgi) içinde kayan sarı başparmak; hareket azaltmada
  anında. Anahtarlar (`mode_voice`, `mode_choir`) ve anlamlar aynı.
- `koro_hub.dart`: "Egzersiz ara" alanı, sorgu durumu ve katlama yardımcısı
  kaldırıldı (kullanıcı kararı: gereksiz). Kategori çipleri kaldı; boş
  durum metni "Başka bir kategori seç." oldu.
- Tam kapı geçti, 1996 test + 7 atlandı; tur 1.0x/2.0x 0 taşma. Commit yok.

## 2026-11-19 — DESIGN-21 dinleme düğmesi: ilerleme halkalı daire (kullanıcı seçimi: seçenek 5)

- `ListenDisc` yeniden: eğik kart destesi/şekil bozan "blob" kaldırıldı;
  koyu kart dairesi içinde sarı düğme (boşta `play`, çalarken dalga ikonu).
  Dış halka sesin süresince dolar (`TrainerAudio.playLength`, `play` ve
  `playNote` ayarlar); süreli soruda halka kalan süreyi gösterir. Hareket
  azaltma açıkken halka çalarken dolu durur, ölçek animasyonu yok.
- Bütün soru tiplerinde başlık ortalı (`_statusText` → `_findTitle`; tepki
  maskotu yanda, başlık ortada kalır).
- Evet/hayır sorusunda, yalnız `forceHints` olan derste, hedef çipi
  dokununca o sesi çalar (`quiz_target_play`, "Do'yu dinle" etiketi); ara
  durak/sınavda düz etiket. Ders üst satırındaki nota çipleri artık yalnız
  "tanı" sorusunda; hangisi ve evet/hayır sorularında satır Anlat/Söyle
  olarak sabit kalır. Zorluk/puan değişmedi (aynı ses önceden üst çipte de
  çalınabiliyordu).
- Yeni test `test/trainer/yes_no_disc_test.dart` (3). Tur 1.0x/1.6x/2.0x 0
  taşma; tam kapı geçti. Cihazda yalnız simülatörde bakıldı; commit yok.

## 2026-11-19 — DESIGN-20b gövde yazısı 15 pt (kullanıcı kararı)

- `TT.body` 13 → 15 pt (satır yüksekliği 1.45); `choir_tab` ve ses aralığı
  sayfasındaki 14 pt elle ezmeler kaldırıldı. `TT.small` (12 pt) değişmedi.
- Tur 1.0x, 1.6x, 2.0x yazıda 0 taşma; tam kapı geçti, 1993 test + 7
  atlandı. Cihazda denenmedi; commit yok.

## 2026-11-18 — DESIGN-20 "Hangisi Do?" tuş ekranı, zengin giriş sayfası, maskot yerleşimi, yaşa göre metin

- `quiz_view.dart`: "hangisi" sorusu kullanıcının verdiği görsele göre:
  ortalı "Hangisi Do?" (hedef soruda), çerçeveli "Do'yu dinle" hapı
  (`quiz_find_reference`, yalnız `forceHints` olan derste; ara durak/sınavda
  yok, zorluk değişmedi), "Tuşlara dokun, sesleri karşılaştır.", tek panelde
  fildişi piyano tuşları A/B/C (`_SoundKey`: seçili tuş basılı + altın çizgi,
  yanlış mercan + sarsıntı, doğru yeşil + tik; `Ses A` semantiği korundu),
  düğme "Bir tuş seç" → "B'yi seç" (`quiz_find_submit`). Tepki maskotu
  başlığı kaydırmadan sağda açılır. İlerleme şeridinde şimdiki soru altın.
- `lesson_flow.dart`: üst satır ortalı; "hangisi" sorusunda yalnız
  Anlat/Söyle, diğerlerinde ses çipleri de. `QuizView.lead` artık soru başına
  kurulur. Başlık yalnız "AYIRT ET". Başlarken sayfası: `PageDots`, maskotlu
  hero kart, renkli simgeli madde kartları (nota sayfasında numaralı üç adım
  + açıklama satırı), `TipRow`. Aynı `LessonHero` başlığı Anlat (dinle),
  yan yana ve ara durak/konser provası sayfalarında da; ders içi bilgi
  sayfaları tek aile.
- `domain/turkish_suffix.dart`: "Do'yu", "Sol'u", "B'yi"; ek almayan adlar
  ("Büyük 2'li") "Dinle: …" olur. Birim testli.
- Maskot: `MascotBadge` (hale + `LiveMascot`) Bugün, Gelişim, Başlarken,
  Egzersizler kartlarında tek ölçüyle; kart içinde metne yapışmıyor.
- Ses aralığı girişi: tek paragraf yerine 3 adım kartı + 2 kural satırı
  (yanlış oktav sayılmaz, kayıt cihazda kalır, ses tipi değildir korundu).
- Yaşa göre metin (sezgisel persona incelemesi, **gerçek kullanıcı testi
  değil**): çocuk/yeni başlayan için "tanısal", "kanıt", "yönlendirmeli",
  "dokunma yanıtlarından ölçüldü", "kalite puanı üretilmedi" Türkçede sade
  karşılıklarla değişti; ölçüldü/ölçülmedi durum etiketleri aynı. İngilizce
  kaynak metinler değiştirilmedi (`lib/l10n/catalogs.dart` bugün boş,
  çeviri kaybı yok).
- Büyük yazı (60+): tura `TOUR_TEXT_SCALE` eklendi; 2.0x'te 4 taşma
  (7 gün grafiği, ses tuşu, ders sonu skor halkası) bulundu ve giderildi,
  1.6x ve 2.0x'te 0 taşma. Tura nota girişi ve "Hangisi Do?" (boş, seçili,
  yanlış + karşılaştır) adımları eklendi; 375×667 + 1.3x yazıda karşılaştırma
  kartı taşmıyor (`find_keys_test`).
- Tam kapı: `dart tool/quality_check.dart` geçti; son tam koşu 1993 test +
  7 atlandı, analyze temiz.
  **Sınır:** cihazda/VoiceOver'da denenmedi; gerçek çocuk/yaşlı kullanıcı
  testi yapılmadı; yeni metinlerin
  diğer dillerde çevirisi yok (İngilizceye düşer); commit yok.

## 2026-11-18 — DESIGN-19b UX düzeltme notları (Bugün, Gelişim, rozet, maskot)

- `home_shell.dart`: `_DailyRoute` tek kart; adım satırları kartın içinde
  (`route_*`, `daily_plan`, `today_begin`, `Şimdi` korundu); tamamlanan adım
  teal tik + üstü çizili. `StatTile(compact: true)` seri/hafta.
- `stats_tab.dart`: sıra seviye → 3 özet → 7 gün → rozet → beceri haritası →
  öneri. `_SkillMap` (`skill_map`, `stats_<id>`), `_skillFloor = 10`.
  `_FigureLine`, `_Unlocked`, `_TrainerList`, `_bestLine` kaldırıldı.
- `badge_shelf.dart`: özet satırları + `BadgeCollectionScreen` (56 px kompakt
  rozetler, kilitli soluk). `badges_all` anahtarı.
- `quiz_view.dart`: cevap sonrası `LiveMascot` (sarki/bounce, kalp/heartbeat).
- `ProfileButton`: dolgu `TC.ink` (beyaza yakın) üstünde beyaz harf görünmüyordu;
  mavi degrade + altın çerçeve, harf `TC.ink`. Simülatörde doğrulandı.
- Tam kapı: format 0 değişiklik, analyze temiz, 1986 geçti + 7 atlandı.
  Cihaz/VoiceOver denenmedi; commit yok.

## 2026-11-18 — DESIGN-19 Figma "soft-wink" ilk dilim ve MASCOT-02 klipler

- Kaynak: kullanıcının verdiği Figma Make sitesi (Karşılama, Bugün, Egzersiz,
  Koro, Gelişim). Hesaplanmış stiller tarayıcıdan okundu: Manrope, kanvas
  #0E1B33, kart #16294A / çizgi #2A4470, göz başlığı #4DA3FF 10/800 1.5,
  hero 120° #18365F→#214E8C çizgi #3866A3 18 köşe.
- `lib/trainer/ui/kit.dart`: belirteçler güncellendi, `TC.eyebrow/heroFrom/
  heroTo/heroLine/glow/mascotGlow/bar/tints` eklendi; `HeroCard` yeni yüzey;
  `StatTile`, `RowGroup`, `GroupRow`, `TintIcon`, `SectionHead`, `PageGlow`.
- `home_shell.dart`: alt çubuk seçili sekme altın hap; Bugün başlığı tarih +
  selam, `streak_badge`/`week_chip` artık istatistik kutusu (anahtarlar ve
  semantik etiketler korundu), hero içinde `today_begin`, adımlar `RowGroup`.
- `stats_tab.dart`/`badge_shelf.dart`: son 7 gün soru grafiği (`week_chart`),
  seri/aktif gün kutuları, yuvarlak rozetler (anahtarlar korundu).
- MASCOT-02: `assets/mascot/anim/02_good_pitch.webp`, `04_listen.webp`
  (Harmonia prototip v0.1, kullanıcı sağladı). `MascotClip.goodPitch/listen`;
  `range_test.dart` playing→listen, matched→goodPitch; `pitch_sing_card.dart`
  referencePlaying→listen, hedef oktavda ölçüm→goodPitch (+tik).
  `before_listen` (sus işareti) ve `wrong_pitch_square` kullanılmadı.
- Test: `trainer_route_test` dakika etiketi yeni metne güncellendi. Format 0
  değişiklik, analyze temiz, tam test 1986 geçti + 7 opt-in atlandı. Ekran
  turu önce/sonra scratchpad'de karşılaştırıldı. Cihaz, VoiceOver, gerçek
  mikrofonla klip zamanlaması denenmedi. Commit yok.

## 2026-11-18 — GROW-04a aralık sonucu motive edici dil dilimi

- Aralık sonucunun `EŞLEME` başlığı `EŞLEME GÖSTERGESİ` oldu. 0–100 formülü,
  nota toleransı, kişisel geçmiş ve persistence değişmedi; yeni metin sonucu
  yetenek/başarı derecesi gibi sunmuyor.
- Sonuç kartındaki araştırma bandı etiketleri kaldırıldı. Ana kart yalnız bu
  testte ölçülen yarım ses genişliğini ve gün/ortam/ses rahatlığı bağlamını
  gösteriyor. Araştırma sayıları açıklama diyaloğunda hedef veya etiket
  olmadıkları açıkça belirtilerek kaldı.
- Kişisel sıra yalnız aynı cihazdaki önceki ölçümlerle karşılaştırma diye
  adlandırıldı. Paylaşım kartı `eşleme göstergesi` ve `ses tipi veya yetenek
  değil` sınırını taşıyor. Oktav/sent geri bildirimi denemeyi yargılamadan
  düzeltme yönünü ve aralığa eklenmediğini açıklıyor.
- Range/share, TR/EN ve erişilebilirlik dahil hedefli **26/26** geçti;
  `flutter analyze` ve ilgili dört dosyanın formatı temiz. Tam Flutter machine
  paketi **2234 geçti, 7 opt-in atlandı, 0 hata**. Bunlar gerçek öğrenci algısı,
  cihaz görünümü veya pedagojik kabul değildir; UXR-01 ve ürün genelindeki dil
  taraması açık. Commit/push/deploy yok; Agora değiştirilmedi.

## 2026-11-18 — MASCOT-01 ilk maskot animasyonları (prototip)

- Kling 4.0 (Weave, kullanıcı onaylı 2 × 40 kredi) ile `dinle` pozundan yeşil
  perdede iki video üretildi; ffmpeg chromakey + despill ile şeffaf animasyonlu
  WebP'ye çevrildi: `assets/mascot/anim/01_off_pitch.webp` (kulaklığı kaldırıp
  geri takar) ve `03_your_turn.webp` (bakar, kanatla "sıra sende" der). Her biri
  400 px, 20 fps, ~5 sn, ~1,4 MB. Ham video ve kareler `temp/mascot_gen/`.
- `MascotClipView` (`lib/trainer/ui/mascot_clip.dart`) klibi bir kez oynatır,
  son kareyi tutar; kareleri birer önden çözer, reduced-motion'da ilk kareyi
  sabit gösterir, yüklenemezse boş kalır. Yalnız gösterim.
- `RangeTestScreen` merdiveninde sağ üstte 84 px: `listening` evresinde
  `yourTurn`, `feedback` evresinde yalnız `RangeMatch.missed` ise `offPitch`.
  Eşleşen, yanlış oktav veya ölçülemeyen denemede oynamaz; puan/yargı
  değişmedi. Stack her evrede korunuyor (ilk denemede evre geçişinde merdiven
  durumu sıfırlanıp `pulse_chain` testi kırılmıştı, düzeltildi).
- Yerel `MascotReaction` (transform tabanlı 4 hareket,
  `lib/trainer/ui/mascot_motion.dart`) ve geliştirici galerisi
  `lib/dev/mascot_preview.dart` eklendi; ad çakışması yüzünden mevcut
  `MascotMotion` enum'u ile karışmasın diye `MascotReaction` adını aldı.
- Format/analyze temiz; tam Flutter **1983 geçti + 7 opt-in atlandı**; yeni
  klip testleri (çözülme, >20 kare, şeffaf köşe, mount/dispose, ısınmış ilk
  kare) **4/4**.
- Sınırlar: 02 (huzurlu dinleme) ve 04 (şşşt) AI ile üretilmedi; Weave ücretsiz
  hakkı bitti, ücretli plan gerekiyor. Simülatör bu oturumda açılışta zaman
  aşımına uğradı; CoreSimulator yeniden başlatılınca galeri iPhone 17 Pro
  simülatöründe açıldı ve ekran kaydıyla 01'in kulaklığı kaldırdığı, 03'ün son
  karede durduğu, arka planın şeffaf olduğu görüldü. İlk sürümde yeniden
  oynatmada klip çözülene kadar ~0,7 sn boş kalıyordu; klip baytları ve çözülmüş
  ilk kare artık uygulama ömrü boyunca önbellekte (~2,8 MB bayt + ~1,2 MB
  piksel), `RangeTestScreen` açılışta `MascotClipView.warmUp()` çağırıyor. Yeni
  kayıtta yeniden oynatma boş kare olmadan başladı; ısınmış önbellekle ilk
  çizimde görüntü olduğunu doğrulayan test eklendi (klip testleri 4/4). Aralık
  testi ekranının kendisi mikrofon gerektirdiği için simülatörde canlı
  görülmedi. 01'in "art arda sapma" eşiği yok:
  tek bir kaçırılmış 3 sn denemede oynuyor. Durum makinesi, iOS gerçek cihaz QA
  ve küçük boyut okunabilirliği açık. Commit/push yok.

## 2026-11-18 — GROW-03a onboarding sonrası aralık kancası

- `ObExit.range` ve uygulama kökündeki güvenli route ile Hazır ekranının
  birincil eylemi mevcut `RangeTestScreen`e bağlandı. Onboarding verisi önce
  kaydediliyor; aralık sayfasından geri dönünce Bugün ekranı hazır.
- Mikrofon istemi route açılışında çalışmıyor; yalnız aralık ekranındaki açık
  `Başla` eyleminde kalıyor. Test başlamaz veya tamamlanmazsa `koroRange`, ses
  bölgesi ya da başarı kanıtı yazılmıyor. Seviye testi, ilk çalışma ve ana
  sayfa çıkışları ikincil bağlantılar olarak korunuyor.
- Hazır ekranın uzamasıyla ekran dışında kalan İngilizce `Go to home` testi
  görünür alana kaydırılarak gerçek kullanıcı davranışına uyarlandı. Yeni
  dekoratif `LiveMascot` tekrar-oynatma jesti işlevsel eylem olmadığı için
  etiketsiz düğme gibi sunulmayacak biçimde semantik ağaçtan çıkarıldı; hareket
  ve dokunma görselde korunuyor.
- Onboarding/range/placement/TR-EN/6 erişilebilirlik profili dahil hedefli
  **71/71**, `flutter analyze` temiz; tam Flutter paketi **1979 geçti, 7
  opt-in atlandı**. İlk 60 saniye hedefi, gerçek cihaz izin/ret turu, mikrofon
  pitch doğruluğu ve kullanıcı dönüşüm ölçümü doğrulanmadı. Commit/push/deploy
  yok; Agora değiştirilmedi.

## 2026-11-18 — GROW-02b opt-in yerel paylaşım funnel çekirdeği

- `ProductEvent` sözleşmesine `rangeShareCardOpened` ve
  `rangeShareRequested` eklendi. Her ikisi de yalnız boş property map kabul
  eder; sonuç/not/puan/kimlik/kayıt/serbest metin eklenmesi fail-closed
  reddedilir.
- Aralık sonucu ekranı kart açılışını, paylaşım sheet'i ise yalnız kullanıcının
  açık düğme basışını kaydeder. `ResearchLog` izni yoksa hiçbir olay tutulmaz;
  izin varsa olay cihazda kalır. Düğme olayı teslim/yayın başarısı değildir ve
  gerçek OS paylaşımı testte fake olarak tutuldu.
- Ana Bugün kartındaki kalıcı maskot nedeniyle tüm `GuideBird` örneklerini
  geçici rehber sanan eski test, tasarımı silmeden yalnız `GuideCorner`
  altındaki kuşa bakacak şekilde düzeltildi.
- Şema, izin/persistence, önizlemede sessizlik, açık paylaşım niyeti ve gerçek
  aralık akışı dahil hedefli **37/37**; `flutter analyze` temiz; tam Flutter
  paketi **1974 geçti, 7 opt-in atlandı**; `git diff --check` temiz. Harici
  PostHog/Mixpanel kurulmadı, ağ gönderimi yok, delivery ölçülmedi. App linki,
  QR, fiziksel cihaz share-sheet/PNG QA ve install→ödeme funnelı açık. Commit,
  push veya deploy yapılmadı; Agora değiştirilmedi.

## 2026-11-18 — GROW-02a güvenli aralık paylaşım kartı

- `range_result_share.dart`, doğrulanmış yerel aralık sonucundan 9:16
  `RangeDial` kartı üretir; PNG alınamazsa sınırlı metin paylaşılır. Sonuç
  ekranına açık `Sonuç kartını paylaş` eylemiyle bağlandı; ekranı görmek tek
  başına OS paylaşımını açmaz.
- Snapshot yalnız sıralı MIDI sınırları ve 0–100 eşleme puanı kabul eder. Kart
  düşük/yüksek nota, yarım ses ve eşleme puanı taşır; ad, hesap, kayıt, ses
  tipi, percentile veya kişisel rank taşımaz. Karşılaştırılabilir gerçek cohort
  olmadan yüzde uydurulmadığı önizlemede de açıklanır.
- 3 yeni snapshot/metin/widget testi ile mevcut aralık akışı ve regresyonları
  hedefli **32/32** geçti. `flutter analyze` temiz; tüm Flutter paketi **1972
  geçti, 7 opt-in atlandı**. `git diff --check` temiz.
- `quality_check` bu paket dışındaki mevcut üç dosyanın format farkında durdu:
  `range_board_screen.dart`, `onboarding_flow.dart`, `kit.dart`. Kullanıcı
  değişikliklerini korumak için otomatik biçimlendirilmedi. Fiziksel cihazda
  PNG/OS share sheet, app linki/QR, gerçek cohort yüzdeliği ve funnel telemetrisi
  doğrulanmadı. Dış paylaşım çağrısı testte fake; gerçek gönderim yapılmadı.

## 2026-11-18 — PAY-02f Play RTDN OIDC kimliği

- `play-store-notifications` artık query-string sırrı kabul etmiyor.
  `PLAY_RTDN_AUDIENCE` ve `PLAY_RTDN_SERVICE_ACCOUNT` zorunlu; eksikse 503,
  Bearer veya doğrulanmış kimlik uyuşmazsa 403.
- Yeni `google_oidc.ts`, `jose` + Google remote JWKS ile yalnız RS256; iki
  Google issuer'ı; exact audience; `exp` ve en çok 1 saatlik `iat`; exact push
  servis hesabı e-postası; `email_verified=true` ve dolu `sub` denetliyor.
  Eski sabit-zamanlı URL secret helper/testi kaldırıldı.
- `IAP_SETUP.md`, anahtarsız ayrı push servis hesabı, Pub/Sub service-agent
  Token Creator bağı, operator `actAs`, authenticated subscription ve exact
  audience komutlarıyla güncellendi. Bu komutlar çalıştırılmadı; sır/deploy/
  IAM/Pub/Sub değişikliği yapılmadı.
- Ağsız kriptografik OIDC **5/5**, tüm ağsız Edge **61/61**; Deno fmt/check ve
  `git diff --check` temiz. RSA/JWKS fixture testi gerçek Google teslimi,
  hosted JWKS erişimi veya Play test bildirimi değildir. Flutter kaynağı
  değişmedi; son tam kapı **1969 test + 7 skip** olarak geçerli. Commit/push
  yok, Agora değiştirilmedi.

## 2026-11-17 — PAY-02e Sandbox/canlı Premium ayrımı

- `subscription_runtime_config` deployment başına yalnız `Sandbox` veya
  `Production` kabul eder; migration güvenli biçimde `Production` başlar,
  tablo ve helper yalnız service-role erişimlidir.
- `verify-subscription`, Apple/Play snapshot ortamını sahiplik ve upsert'ten
  önce bu ayarla karşılaştırır; uyuşmazlık 403 `environment_not_enabled`.
  `is_premium` aynı helper'ı tekrar kullanır; eski/bildirim/race satırları Edge
  kontrolünü atlasa bile başka ortamdan yetki veremez.
- Ayrı sandbox projesi açıkça `Sandbox` yapılabilir; bu durumda Production
  satırları da yetki vermez. Üyelik ekranı test satın alımının canlı Premium
  açamayacağını TR/EN açıklar.
- Core **17/17**, üyelik+contract **15/15**, tüm ağsız Edge **57/57**. Tam
  kalite kapısı format **569/0**, analyze temiz, **1969 test geçti ve 7 opt-in
  test atlandı**. Yerel stack migration'lardan temiz kuruldu; subscriptions
  pgTAP **37/37**, tüm pgTAP **221/221** ve stack gerektiren Edge **7/7**
  geçti. Ayrı Supabase sandbox projesi, gerçek StoreKit/Play sandbox, deploy ve
  cihaz doğrulaması açık. Commit/push yok, Agora değiştirilmedi. Kalan düşük
  ödeme bulgusu: Play RTDN `?secret=` yerine OIDC kimliği.

## 2026-11-17 — PAY-02d Play voided restore kapısı

- `play_voided_purchases`, iade/chargeback token'ının yalnız SHA-256 özetini
  hesap ve subscription satırından bağımsız tutar. `_void_play_purchase`
  tombstone ile mevcut satırın `revoked` geçişini tek transaction'da yapar;
  ham Pub/Sub/RTDN payload'ı saklanmaz.
- `verify-subscription`, Play API çağrısından önce tombstone'u fail-closed
  kontrol eder ve 403 `purchase_voided` döner. Eşzamanlı RTDN upsert'ten önce
  gelirse DB trigger'ı kalıcı durumu `revoked`/`auto_renew=false` yapar; Edge
  snapshot yerine upsert'in döndürdüğü satırı esas alır ve acknowledge etmez.
- Üyelik ekranı `purchase_voided` için genel restore hatası yerine iade/geri
  çekilme nedeniyle Premium'un açılamayacağını TR/EN açıklar.
- Testler: subscription core **16/16** (önceden voided + yarış), migration
  contract + üyelik hedefli **13/13**, tüm ağsız Edge **56/56**. Tam kalite
  kapısı format **569/0**, analyze temiz, **1967 test geçti ve 7 opt-in test
  atlandı**.
  pgTAP planı 31 ve restore trigger senaryosu eklendi; Docker kapalı olduğu
  için gerçek PostgreSQL'de yürütülmedi.
- Play RTDN/restore sandbox, deploy, cihaz ve retention/hukuk doğrulaması açık;
  commit/push yok, Agora değiştirilmedi. Kalan düşük ödeme bulguları: RTDN
  `?secret=` yerine OIDC kimliği ve sandbox→canlı Premium ayrımı.

## 2026-11-17 — CONSENT-01b alıcı bazlı e-posta sınırı

- `_consent_record_send`, hesap başına 3/gün ve 60 sn sınırına ek olarak aynı
  alıcı için hesaplar toplamında 6/gün ve 60 sn sınırını satır kilidi altında
  uygular. Sonuçlar `recipient_cooldown` ve `recipient_daily_limit`.
- Tam adres veya düz adres özeti saklanmaz. Edge Function gün + normalize adresi
  yeni zorunlu `CONSENT_RATE_LIMIT_SECRET` ile HMAC-SHA256 yapar; günlük anahtar
  günler arası bağlanamaz. İki günden eski sayaçlar yeni isteklerde fırsatçı
  temizlenir; üretim için ayrıca süreli temizlik işi gerekir.
- Deno işleyici/HMAC testleri **10/10**, Flutter migration grant/sözleşme
  testleri **2/2** geçti. Tüm ağsız Edge paketi **54/54**; tam kalite kapısı
  format **569/0**, analyze temiz, **1965 test geçti ve 7 opt-in test
  atlandı**. pgTAP dosyası iki hesaplı alıcı yarışlarını kapsıyor ancak Docker
  kapalı olduğundan gerçek PostgreSQL'de çalıştırılmadı.
- Resend/hosted function/gerçek hesap doğrulanmadı; migration, sır girişi,
  deploy, commit/push yok. Agora değiştirilmedi. Kalan düşük ödeme bulguları:
  Play RTDN kimliği, voided sonrası restore, sandbox→canlı Premium ayrımı.

## 2026-11-17 — PAY-02c Premium helper yetki daraltması

- `public.is_premium(uuid)` direct execute grant'i authenticated rolden
  kaldırıldı; yalnız service_role kaldı. Authenticated istemci yalnız
  `my_entitlement()` ile kendi `auth.uid()` kapsamını okuyabilir.
- `subscriptions_test.sql` planı 25'e çıktı; giriş yapmış kullanıcının başka
  UUID ile helper çağrısı 42501 olmalı. Yerel Flutter migration contract testi
  revoke/grant yüzeyini kilitliyor.
- **45 hedefli Dart + 20 Deno test geçti**. Tam `quality_check`: format
  **568/0**, analyze temiz, **1964 test geçti ve 7 opt-in test atlandı**.
- Docker kapalı olduğu için pgTAP/migration gerçek PostgreSQL'de çalışmadı.
  StoreKit/Play sandbox, deploy ve cihaz kapıları açık; commit/push yok, Agora
  değiştirilmedi.

## 2026-11-17 — PAY-02b abonelik sahipliği ve onay sonrası bağlama

- İnceleme bulgusu (orta): `appAccountToken` taşımayan Apple işlemi, sayısal
  işlem kimliğini bilen ilk hesaba bağlanabiliyordu. `verify-subscription`
  artık Apple'da token'sız işlemi yalnız satırın mevcut sahibine yeniletiyor;
  ilk bağlama 403 `transaction_missing_account_token`. Play değişmedi (token
  gizli). Sonuç: uygulama dışı teklif kodu bir hesaba bağlanmaz (satış kapalı,
  eski satın alma yok); açmak için JWS zincir doğrulaması gerekir.
- İnceleme bulgusu (orta): veli onayı/doğum yılı olmadan mağaza akışından gelen
  işlem 403 alıp bitiriliyor ve bir daha denenmiyordu. Sunucu kapısı aynı
  kaldı. `PurchaseService.listen(onConsentRequired)` onayı yeniletir;
  `PurchaseService.syncOwned()` (pencere açmadan) ve
  `PremiumEntitlement.consentAllowed()` kapı engelliden `allowed`'a geçince
  `TrainerApp` tarafından bir kez çağrılır. `completePurchase` davranışı
  değişmedi.
- Testler: Deno ownership + core yeni senaryolar; `deno test -A` 53 geçti,
  `account_test`/`media_test` yerel Supabase olmadan yüklenemiyor (önceden de).
  Dart: PurchaseService 4, PremiumEntitlement 2, TrainerApp 1 yeni test.
  Tam `quality_check`: format 567/0, analyze temiz, **1963 test geçti, 7
  opt-in atlandı**.
- Doğrulanmayan: SQL/pgTAP, StoreKit/Play sandbox, gerçek cihaz. Düşük
  bulgular (`is_premium(uuid)` grant'i, Play RTDN yalnız `?secret=`, voided
  sonrası restore, sandbox'ın canlıda Premium vermesi, alıcı başına e-posta
  sınırı yok) açık. Deploy/commit yok.

## 2026-11-16 — CONSENT-01a hesap değişimi yarış kapısı

- `AccountConsentController` auth sahibi değişimini monoton revision ile
  izliyor. Aynı revision'da concurrent refresh paylaşılır; yeni hesap eski
  hesabın bekleyen refresh future'ını devralmaz.
- Refresh ve veli e-postası başarıları owner+revision hâlâ exact eşleşiyorsa
  uygulanır. Eski hesabın geç yanıtı yeni hesaba consent, maskeli veli adresi
  veya cooldown yazamaz; state değiştiren hata sonrası refresh de aynı sınırda.
- 2 yeni hesap-geçişi regresyonu; consent, Premium entitlement ve koro consent
  akışlarıyla **32 hedefli test geçti**. Tam `quality_check`: format **567/0**,
  analyze temiz, **1956 test geçti ve 7 opt-in test atlandı**.
- Bu fake/in-memory doğrulama gerçek Supabase migration/pgTAP, Resend teslimi,
  hosted function, StoreKit/Play sandbox, cihaz veya hukuki onay değildir.
  Deploy/sır/mağaza ürünü/commit/push yok; Agora değiştirilmedi.

## 2026-11-16 — CI-01, PAY-02a ödeme altyapısı, CONSENT-01 veli onayı

- Diamond-dogs taraması: `docs/diamond-dogs/2026-11-16-scan-vocalart.md`,
  `SCORECARD.md`. Dal `origin/ios-kalite-denetimi`'ye push'landı.
- CI: `.github/workflows/quality.yml`; Flutter 3.44.4 stable (Dart 3.12.2)
  release feed'de doğrulandı. Commit'siz, hosted run yok.
- Ödeme (Rotori `main` taşıması): `lib/infrastructure/purchases/`,
  `lib/application/premium_entitlement.dart`, `membership_screen.dart`,
  `ios/Runner/Configuration.storekit` + scheme; `supabase/migrations/
  20261116120000_subscriptions.sql`, `functions/verify-subscription`,
  `app-store-notifications`, `play-store-notifications`, `_shared/
  {app_store,play_store,subscription_ownership,subscription_core}.ts`,
  `supabase/IAP_SETUP.md`. Giriş yapmamış kullanıcı mevcut e-posta kodu
  girişine yönlenir. Fiyat kodda yok (yalnız StoreKit test dosyasında).
- Veli onayı: `20261116130000_parental_consent.sql` (`account_age`,
  `declare_birth_year`, `my_account_consent`, choir create/join kontrolü),
  `functions/parent-consent`, `_shared/consent_core.ts`,
  `site/veli-onayi.html`, `supabase/PARENTAL_CONSENT.md`; istemci
  `lib/domain/account_consent.dart`, `account_consent_controller.dart`,
  `supabase_consent_backend.dart`, `choir/online/consent_screens.dart`.
  Veli e-postası maskeli, link token'ı yalnız hash; GET onay vermez.
  İnceleme düzeltmesi: 13 altı yıl seçilen mevcut hesap silinmez, yalnız
  çıkış yapılır (yanlış dokunuş koro verisini silmesin).
- Doğrulama: `dart tool/quality_check.dart` geçti (1954 test, 7 skip);
  `deno test -A` 51 geçti. Çalıştırılmayanlar: migration + pgTAP (Docker
  kapalı), `account_test.ts`/`media_test.ts` (yerel stack), opt-in
  entegrasyon testi, StoreKit/Play sandbox, Resend, cihaz.
- İnceleme: `ProPlan.salesEnabled=false` eklendi; mağaza ürün döndürse de
  üyelik ekranı satmaz (testli). Koro RPC farkı elle karşılaştırıldı: yalnız
  onay satırı; ikisi de security definer.
- Sınırlar: `gateEnabled` kapalı; iOS deneme süresi sabit 7; Play plan
  değişikliği yok; açılışta otomatik restore yok; 13 altı engeli yalnız
  oturum boyunca; veli onayını geri çekme akışı yok; `is_premium(uuid)`
  giriş yapmış herkese açık (Rotori'deki gibi). Deploy/sır/mağaza ürünü yok.

## 2026-11-16 — iOS IPA 1.0.30+30

- `pubspec.yaml` 1.0.29+29 → 1.0.30+30 (commit'siz); önceki IPA
  `build/ios/ipa-1.0.29+29/`. Kaynak: `74330c8` + commit'lenmemiş REV-01
  belgeleri ve başka oturumun SOC-01a dosyaları (`lib/domain/social/`).
- Derlemeden önce `dart tool/quality_check.dart` geçti (1860 test, 7 skip).
- `flutter build ipa --release --dart-define-from-file=<…>
  --export-options-plist=build/ios/ExportOptions-1.0.30.plist` exit 0;
  tanımlar `Generated.xcconfig`'ten (beta + SUPABASE_URL/KEY publishable),
  geçici dosya silindi.
- `build/ios/ipa/Vocalart.ipa` 36950063 byte, SHA-256 `114f4346…7b9c9f`;
  `verify_ios_ipa.py` geçti. Upload/TestFlight/cihaz denemesi yok.

## 2026-11-16 — REV-01: ek gelir paketleri (belge)

- Kullanıcı isteğiyle `PRODUCT_SPEC.md`'ye "Ek gelir paketleri (REV-01)"
  bölümü: Türkiye 4, dünya 3 paket öncelik sırasıyla ve yapılmayacaklar.
- Yalnız `PRODUCT_SPEC.md`, `CURRENT_ROADMAP.md` ve bu kayıt; kod, test,
  mağaza ürünü, fiyat yok.
- Sınır: pazar/talep ölçülmedi; Apple 3.1.3(c) ve Play kurumsal satış
  kuralları doğrulanmadı; uluslararası sınav paketleri hukuk kontrolü ister.

## 2026-11-16 — PRICE-01b: Premium ₺99 / ₺599,99, koro başına paket (belge)

- Kullanıcı: "aylık 99 lira olsun", amaç Türkiye fiyatını düşük tutmak.
  ADR-043 yeniden yazıldı: aylık ₺99, yıllık ₺599,99 (eski ₺1.499,99 aylık
  ₺99'un 12 katından pahalı kalıyordu), deneme yalnız yıllıkta, fiyatlar
  Türkiye vitrini için. Koro paketi koro başına, şef öder; fiyat açık.
- Yalnız `DECISIONS.md`, `CURRENT_ROADMAP.md`, `PRODUCT_SPEC.md` ve bu kayıt;
  kod, test, mağaza ürünü, ödeme yok.
- Sınır: TRY basamakları, KDV/komisyon doğrulanmadı; satın alma altyapısı
  seçimi açık; koro fiyatı pilot sonrası.

## 2026-11-16 — PRICE-01: Premium aylık/yıllık fiyat kararı (belge)

- Kullanıcı kararı (ADR-043): aylık ₺249,99, yıllık ₺1.499,99, deneme 7 gün
  yalnız yıllıkta; App Store tek abonelik grubu (`premium_monthly`,
  `premium_yearly`), Play'de iki temel plan. 3 aylık paket yok, Plus ayrı.
- Yalnız `DECISIONS.md`, `CURRENT_ROADMAP.md`, `PRODUCT_SPEC.md` ve bu kayıt
  değişti; kod, test, mağaza ürünü, ödeme yok.
- Sınır: TRY fiyat basamakları, KDV ve komisyon oranları doğrulanmadı;
  satın alma altyapısı seçimi açık; ADR-042'deki "sıradaki ders" ve
  yerleştirme açıkları kapı açılmadan çözülmeli. Commit yok.

## 2026-11-16 — PRO-LESSON-01: Premium = derslerin devamı (kapı kapalı)

- Kullanıcı kararı (ADR-042): her becerinin ilk basamağı ücretsiz, sonraki
  basamaklar Premium. `pro_plan.dart`: `ProFeature.lessonPath`,
  `freeLessonStages = 1`, `lessonStage`, `isProLesson`; `isLocked` test için
  `gate` parametresi alır. `ProPlan.gateEnabled` **kapalı kaldı**.
- `trainer_store.dart`: `isProLocked(node)`, `hasPro` (her zaman `false`,
  saklanmaz), `proGate` (yalnız test için, saklanmaz). Tamamlanmış ders açık
  kalır; sonraki ara duraklar ve final kilide dahildir.
- `lesson_flow.dart` girişte kilidi uygular (tüm ders girişleri buradan
  geçer); yeni `pro_lock_screen.dart` üyelik sayfasına götürür.
  `skill_screen.dart` ders listesinde "Premium ile açılır" satırı.
  `membership_screen.dart` Premium maddelerine "Derslerin devamı" eklendi;
  düğme hâlâ kapalı.
- Test: yeni `pro_lesson_lock_test.dart` 13 test (sınır 5 beceride, kapı
  kapalıyken kilit yok, kapı açıkken kilit/ekran/liste, kayda yazılmaz). Tam
  kapı: format 548/0, analyze temiz, 1850 test geçti + 7 opt-in atlandı.
- Sınır: satın alma, fiyat, mağaza ürünü, doğrulanmış hak yok; kapı ödeme
  yolu kurulmadan açılmamalı. Kilitli ekranlar yalnız testte görüldü, cihazda
  ya da gözle incelenmedi. Haftalık kişisel program yapılmadı. "Bir ücretsiz
  basamak" sınırını kullanıcı onayladı. Commit yok.

## 2026-11-16 — CLAP-MERGE-01: aksak ritim alkışla ritime birleşti

- Kullanıcı kararı: yalnız "Alkışla ritim" kalsın. `koro_hub.dart`:
  `koro_aksak` kartı kaldırıldı (aksak 5/8–10/8 kalıpları zaten alkış
  merdiveninde, "Türk müziği" ailesi); alt başlık aksakları anıyor.
  `RhythmImitationScreen` ve `draftAksakPatterns` kodu yerinde (alkış
  merdiveni kullanıyor); laboratuvar 6 → 5 egzersiz.
- `clap_rhythm.dart` sonuç kartı `_ClapMetrics`: aksak/ritim tekrarı
  ekranının metrikleri — zamanında / kaymış / eksik-fazla sayımı, "Ritmin
  %X kadarını yakaladın · geçmek için %Y", eşleşme özeti (eksik, fazla,
  erken, geç) ve "Ölçüm ayrıntısı": alkış alkış sapma, deneysel zamanlama
  puanı, ortalama mutlak sapma, ortalama eğilim, referans dinleme sayısı.
  Değerler aynı `EventRhythmAnalyzer` sonucundan (ilk alkış çapa, tempo
  normalizasyonu sonrası); ölçülmeyen değer "Ölçülmedi". Rubrik/tolerans
  değişmedi (±120 ms eşleşme, ±10 ms "zamanında" bandı — mikrofon
  alkışında dar; eğitimci/benchmark kararı bekliyor).
- Sıra sende ekranına "Bir kez daha dinle" (`clap_relisten`): mikrofon
  kapanır, tur puanlanmadan düşer (alkışlar atılır, tur raporlanmaz),
  ritim yeniden çalar ve sayım baştan başlar.
- Test: `clap_and_language_test` +1 (yeniden dinleme) ve metrik/ayrıntı
  kontrolleri; `clap_streak_test` ve `strategy_batch_test`,
  `trainer_app_test` yeni duruma göre güncellendi.
- Sınır: gerçek cihaz/mikrofonla denenmedi; commit yok.

## 2026-11-16 — iOS IPA 1.0.29+29

- `pubspec.yaml` 1.0.28+28 → 1.0.29+29 (commit'siz); önceki IPA
  `build/ios/ipa-1.0.28+28/`. Kaynak: `3269767` + commit'lenmemiş
  DESIGN-17/17b.
- `flutter build ipa --release --dart-define-from-file=<…>
  --export-options-plist=build/ios/ExportOptions-1.0.29.plist` exit 0.
- `build/ios/ipa/Vocalart.ipa` 36953413 byte, SHA-256 `1af3378f…6273a3`;
  `verify_ios_ipa.py` geçti. Upload/TestFlight/cihaz denemesi yok.

## 2026-11-16 — DESIGN-17b: dokunulabilen AppCard → DeckCard

- `kit.dart`: `AppCard.onTap` varken (ve `lift` true iken) `DeckCard`
  döner; yeni `lift` parametresi; `DeckCard` anlamsalı kapsayıcı düğüm.
- `lift: false`: `onboarding_flow` (hedef, koro, seviye), `voice_count`
  cevap kartı, `quiz_view` A/B/C ses seçeneği.
- Test: `deck_card_test` +2 (iç `BigButton` ayrı düğüm; `AppCard` devri ve
  `lift: false`).
- Doğrulama: kalite kapısı temiz; çalışma ağacında 1817 test + 7 opt-in skip;
  kişisel + koro turu gözle incelendi.

## 2026-11-16 — DESIGN-17: tasarım dili belgesi, DeckCard, nota renkleri

- `docs/DESIGN_LANGUAGE.md`: kurallar + §9 bugün uymayan yerler.
- `kit.dart`: `DeckCard` (basılınca 5 dp iner, `ResoniaMotion.reduced`'a
  uyar, `MergeSemantics` ile tek düğme), `TC.notes`, `AppCard` gölgesi `_shade` ile (eski sabitler gitti),
  açıklamalar yeni dile göre; `resonia_theme.dart` içe aktarıldı.
- `motion.dart`: `noteTileColors = TC.notes`.
- `onboarding_flow.dart`: karşılama başlığı `TT.serifTitle` (32).
- Test: `deck_card_test.dart` (5), `design_language_sheet_test.dart`
  (`TOUR_DIR` yoksa atlanır).
- Doğrulama: kalite kapısı temiz; çalışma ağacında 1815 test + 7 opt-in skip
  (başka oturumun 21 testi dahil).
- Karar (kullanıcı): sert gölge yalnız basılabilen kartta; durum kartı düz.
- Sınır: `DeckCard` ekranlara bağlanmadı; nota renkleri derste yok.

## 2026-11-16 — DESIGN-16: kart destesi paleti

- `kit.dart`: TC paleti (krem zemin, mor #6C3BFF, sarı `sun`, turuncu ilerleme,
  `cardShadow` kum gölgesi), Manrope ExtraBold başlıklar, `ProgressBar`,
  `AppCard`; yeni `TC.deckFills` ve `TC.greenSoft`; baştaki açıklama yeni
  görsel dili anlatıyor.
- `quiz_view.dart`: deste üstünde ses kartı, turuncu ilerleme şeridi,
  seçenek düğmeleri; `home_shell.dart`, `settings_tab.dart` palete uyarlandı.
- Bugün üst geçişi `[TC.canvas, TC.canvas]`: `accessibility_audit_test`
  "yatay" profilinde alt başlık kontrastı 1.01 idi.
- Elle renkler belirtece: `koro_hub`, `stats_tab`, `skill_screen`,
  `home_shell`, `settings_tab`, `quiz_view`, `range_test`, koro
  `choir_screen`/`choir_mode`/`take_screen`. Çizim renkleri (maskot, küre,
  alkış, dalga) korundu.
- Doğrulama: kalite kapısı format/analyze temiz, 1789 test + 6 opt-in skip (commit içeriği tek başına; başka oturumun commit'lenmemiş testleriyle 1810); ekran
  turu 78 kare, gözle bakıldı.
- Sınır: cihazda denenmedi; karanlık mod/büyük yazı/İngilizce ve şef ekranları
  görsel olarak bakılmadı; eğitimci onayı yok.

## 2026-11-15 — LESSON-FLOW-02: doğrudan soru, 8/6/5, yeni soru ekranı

- `lesson_flow.dart`: ders `_Step.practice` ile açılır; `_lead()` çipleri
  (`lead_play_<id>`, `lead_learn`, `lead_sing`), Dinle/Söyle turun üstünde
  (`Offstage` ile tur canlı kalır); `LeadChip`; faz noktaları kalktı.
- `placement.dart`: `lessonRoundLength` (8/6/5); `QuizConfig.forNode(length:)`.
- `quiz_view.dart`: `lead` yuvası, renk geçişli zemin, yeni `ListenDisc`,
  seçenek gölgesi, "Farkı dinle" kartı.
- Test: `lesson_round_length_test.dart`; `trainer_app_test`,
  `trainer_pitch_sing_ui_test`, `pitch_sing_card_test`, ekran turu güncellendi.
- Doğrulama: kalite kapısı format/analyze temiz, 1802 test + 6 opt-in skip.
- Sınır: cihazda denenmedi; taslak içerik.

## 2026-11-15 — iOS IPA 1.0.28+28

- `pubspec.yaml` 1.0.27+27 → 1.0.28+28; commit `f59acde`.
- `flutter build ipa --release --dart-define-from-file=<…>
  --export-options-plist=build/ios/ExportOptions-1.0.28.plist` exit 0.
- `build/ios/ipa/Vocalart.ipa` 36943680 byte, SHA-256 `2b38650d…f450b`;
  `verify_ios_ipa.py` geçti. Upload/TestFlight/cihaz denemesi yok.

## 2026-11-15 — PRO-01: ücretsiz/Pro sınırı (kapalı)

- `trainer/domain/pro_plan.dart`: `ProFeature`, `ProPlan.isPro/isLocked`,
  `gateEnabled = false`; ekranlara bağlı değil, satın alma yok.
- Test: `test/trainer/pro_plan_test.dart` (sınır + kapı kapalıyken kilit yok).
- Doğrulama: kalite kapısı format/analyze temiz, 1787 test + 6 opt-in skip.
- Sınır: yalnız ürün kuralı; ödeme, fiyat, mağaza, kilit arayüzü yok.

## 2026-11-15 — MEL-LADDER-02: ezgi 6–8 nota

- `melody_session.dart`: `DiagnosticMelodyReference.maxNotes = 8` (eski 5).
- `melody_echo_levels.dart`: seviye 11–14 (6, 6, 7, 8 nota), toplam 14.
- `melody_echo.dart`: `_windowFor` — 5 notaya kadar 8 sn, üstü 9 sn.
- Test: `melody_session_test.dart` (8 kabul, 9 ret), `melody_echo_test.dart`
  (14 seviye, 3–8 nota, en üst seviye açılışı).
- Doğrulama: kalite kapısı format/analyze temiz, 1785 test + 6 opt-in skip.
- Sınır: gerçek mikrofonla denenmedi; görsel kontrol yok; taslak içerik.

## 2026-11-15 — RHY-LADDER-02: ritim usta turu

- `rhythm_patterns.dart`: `_masterBeats` (7 desen, `ladder-rhythm-master-N`),
  `_draft(maxReferencePlays:)`; merdiven 20 seviye.
- Test: `rhythm_ladder_test.dart` (sayılar, tek dinleme, desenler benzersiz),
  ritim ekranı seviye sayısı.
- Doğrulama: kalite kapısı format/analyze temiz, 1784 test + 6 opt-in skip.
- Sınır: cihazda denenmedi; taslak içerik.

## 2026-11-15 — NAV-AREAS-01: Egzersizler üç ana alan

- `koro_hub.dart`: `_Category` → `all, voice, ear, exam` (etiket + açıklama);
  "Tümü" alan bloklarıyla (`area_voice`, `area_ear`, `area_exam`), aralık
  kartı Ses Akademisi'nde, deneme kartı Sınav Hazırlık'ta; Laboratuvar aynı.
- Çip anahtarları: `cat_all`, `cat_voice`, `cat_ear`, `cat_exam`
  (`cat_warmup`, `cat_rhythm`, `cat_parts` kalktı).
- Test: `trainer_app_test.dart` (filtre + liste), `strategy_batch_test.dart`.
- Doğrulama: kalite kapısı format/analyze temiz, 1784 test + 6 opt-in skip.
- Sınır: görsel/cihaz kontrolü yok; diğer sekmeler aynı.

## 2026-11-15 — RHY-LADDER-01: ritim merdiveni, ezgi seviyeleri, açılış bilgisi

- `rhythm_patterns.dart`: `RhythmPattern.showsBeats`, `rhythmLadderPatterns`
  (4–16 vuruş, 13 seviye; ilk ikisi mevcut taslaklar),
  `rhythmLadderLastGuidedBeats` (10).
- `rhythm_imitation.dart`: `blindMatchToleranceMs` 180 / `blindOnTimeToleranceMs`
  65, `evaluate(blind:)`, `caughtRatio`, sonuçta `beatsHidden` + pencereler.
  Analyzer sürümü değişmedi; pencere desen kimliğine bağlıdır.
- `rhythm_imitation_controller.dart`: merdiven modu (`ladderPassPercent`,
  `passPercent`, `passed`, `advanceAndListen`, `onLevelPassed`); bu modda
  iki-temiz-deneme önerisi hesaplanmaz.
- `rhythm_imitation_screen.dart`: yüzde satırı, "Sonraki seviye" düğmesi,
  noktasız seviyede boş alan ve canlı sapma çipi yok.
- `koro_hub.dart` + `trainer_store.dart`: `rhythmEchoLevel` saklanır/okunur.
- `melody_echo_levels.dart`: 4 yeni seviye (toplam 10).
- `trainer/content/did_you_know.dart`, `trainer/app/launch_splash.dart`,
  `trainer_app.dart` (`launchSplash`).
- `next_step_text.dart`: taslak ölçüt notu 60 → 80 ms (kodla aynı).
- Test: `rhythm_ladder_test.dart`, `rhythm_ladder_controller_test.dart`,
  `launch_splash_test.dart`, ritim ekranına merdiven testi, ezgi seviye sayısı.
- Doğrulama: kalite kapısı format/analyze temiz, 1784 test + 6 opt-in skip.
- Sınır: cihazda denenmedi; içerik taslak, eğitimci onayı yok; pencere ve
  yüzde değerleri benchmark'sız kullanıcı kararı.

## 2026-11-15 — EXAM-SIM-01: konservatuvar denemesi alanı

- `lib/trainer/exam/mock_exam.dart`: `ExamStation` (7 istasyon, jüri sırası),
  `ExamStationState`, `MockExamSitting` (yalnız durum, puan yok; 2/3/4 ses
  `awaitsRecordings` ile yapılamaz/atlanamaz).
- `lib/trainer/exam/mock_exam_screen.dart`: `MockExamScreen`,
  `PieceStationScreen` (süre + öz gözlem, kayıt/ölçüm yok).
- `koro_hub.dart`: `lib_mock_exam` kartı (Tümü, arama boşken).
- `single_tone_session_screen.dart`: isteğe bağlı `onRoundFinished`.
- `docs/product/AKOR_KAYIT_LISTESI_2026-11-15.md`: 20 + 20 + 18 kayıt önerisi.
- Test: `test/trainer/mock_exam_test.dart` (3 model + 1 widget).
- Doğrulama: kalite kapısı format/analyze temiz, 1770 test + 6 opt-in skip.
- Sınır: cihaz/mikrofon istasyonları denenmedi; akor kayıtları ve eğitimci
  onayı yok; puanlama kararı kullanıcıda.

## 2026-11-14 — STRAT-03 Faz 6.3: festival son tarihi hatırlatması

- `reminder_planner.dart`: `ReminderKind.festival`, `festivalDeadlines`,
  `festivalLeadDays` (30/7/1), `maxFestivalReminders` (6), `festivalReminders`;
  `planReminders` aynı güne ikinci mesaj koymaz.
- `choir_store.dart`: `watchedFestivals` (kalıcı), `watchFestival`,
  `festivalDeadlines`; `reminder_context.dart` bağlar; `festivals_screen.dart`
  açık çağrıda anahtar.
- Test: `test/application/festival_reminder_test.dart` (4).
- Doğrulama: kalite kapısı 523/0, analyze temiz, 1759 test + 6 opt-in skip.
- Döngü durdu; açık dış kapılar `CURRENT_ROADMAP.md` 2026-11-14 notunda.

## 2026-11-14 — STRAT-03 Faz 5a: haftalık koro ligi

- `lib/choir/domain/league.dart` (yeni): `ChoirLeague`, `PracticeWeek`,
  `weekStartOf`, `weekEvidence`, `partLeague`, `weekBest`, `choirDays`.
- `choir_access.dart`: `canSetLeague`, `canReportWeek`, `canSeeWeek`.
- Uzak/sahte sunucu ve `choir_store.dart`: `setLeague`, `reportWeek`,
  `leaveLeague`, `visibleWeeks`, `myWeek`, `inLeague` (kalıcı).
- `lib/choir/app/league_screen.dart` (yeni); koro sayfasında `choir_league`;
  `TrainerScope.maybeRead`.
- `supabase/migrations/20261114120300_choir_league.sql`, `supabase/tests/choir_league_test.sql` (12).
- Test: `test/choir/league_test.dart` (6).
- Doğrulama: pgTAP 146/146; kalite kapısı 522/0, analyze temiz, 1755 test + 6 opt-in skip.

## 2026-11-14 — STRAT-03 Faz 4: AI koç geçidi (yerel)

- `supabase/functions/_shared/coach_core.ts`, `supabase/functions/coach/index.ts`
  (yeni): oturum, girdi şekli, kota, model çağrısı, yanıt denetimi, sızdırmayan günlük.
- `supabase/migrations/20261114120200_coach_quota.sql`, `supabase/tests/coach_quota_test.sql` (5).
- `supabase/functions/tests/coach_test.ts` (8, ağsız).
- `coach_contract.dart`: dile duyarlı kurallar, `CoachRejection.language`;
  `coach_service.dart`: `locale`; `lib/infrastructure/coach/http_coach_gateway.dart` (yeni).
- Test: `test/infrastructure/http_coach_gateway_test.dart` (3); eval testi
  yeni imzaya güncellendi.
- Doğrulama: Deno 8/8, pgTAP 134/134, kalite kapısı 519/0, analyze temiz,
  1749 test + 6 opt-in skip.
- Sınırlar: deploy/anahtar/gerçek model yok; UI bağlantısı yok.

## 2026-11-14 — STRAT-03 Faz 6: festival rehberi

- `lib/choir/domain/festival.dart` (yeni): `Festival` (https, tarih sırası,
  UTC günler), `FestivalRegion/Kind/Check`, `isOpen`, `daysToApply`,
  `isStale` (90 gün), `festivalGuide`, `mergeFestivals`.
- `lib/choir/data/festival_seed.dart` (yeni): 13 kayıt, hepsi `webSearch`.
- `choir_backend.dart` `festivals()`; Supabase (eksik tablo → boş) ve sahte uygulama.
- `lib/choir/app/festivals_screen.dart` (yeni); koro sayfasında `choir_festivals`.
- `supabase/migrations/20261114120100_festivals.sql`, `supabase/tests/festivals_test.sql` (5).
- Test: `test/choir/festivals_test.dart` (7).
- Doğrulama: yerel pgTAP 129/129; kalite kapısı format 517/0, analyze temiz,
  1746 test + 6 opt-in skip.
- 3.2: canlı perde göstergesi zaten vardı (`pitch_sing_card.dart`
  `SingLiveMeter`, `melody_echo.dart`); belge düzeltildi, kod eklenmedi.

## 2026-11-14 — STRAT-03 Faz 3.4: rozetler ve paylaşım kartı

- `lib/trainer/domain/badges.dart` (yeni): `PracticeBadge` (11), `BadgeEvidence`,
  `practiceBadges`, `bestStreakOf`.
- `lib/trainer/stats/badge_shelf.dart` (yeni): `badgeEvidenceOf(store)`,
  `BadgeShelf`, paylaşım sayfası (RepaintBoundary → PNG → `share_plus`;
  `debugCardSharer` test kancası). `stats_tab.dart` vitrini gösterir.
- Test: `test/trainer/badges_test.dart` (4).
- Doğrulama: `dart tool/quality_check.dart` format 513/0, analyze temiz,
  1739 test + 6 opt-in skip.
- Sınırlar: kazanma tarihi yok; cihazda paylaşım denenmedi.

## 2026-11-14 — STRAT-03 Faz 3.3: koristler arası ses aralığı sıralaması

- `lib/choir/domain/range_result.dart` (yeni): `SharedRange`, `RangeSort`,
  `rangeBoard` (yarışma sıralaması 1,1,3; sürüm ve mevcut korist süzgeci),
  `RangeBadge`, `rangeBadges` (partide en az 2 kişi).
- `choir_access.dart`: `canShareRange`, `canSeeRange(viewerShared:)`.
- `choir_remote.dart` + `supabase_choir_remote.dart`: `shareRange`,
  `unshareRange`, `OnlineSnapshot.ranges` (eksik tablo boş okunur).
- `choir_store.dart`: `ranges` (kalıcı), `rangeChoirs`, `myRange`,
  `shareRange`, `unshareRange`, `rangeBoardOf`.
- `range_board_screen.dart`, `range_share_card.dart` (yeni); koro sayfasında
  `choir_range_board` satırı; `range_test.dart` sonuçta paylaşım kartı
  (`measuredByMicrophone`, varsayılan: prob mikrofon mu).
- `supabase/migrations/20261114120000_range_results.sql`,
  `supabase/tests/range_results_test.sql` (14 pgTAP).
- `test/support/fake_choir_remote.dart`: paylaşım, 20 saat kuralı, görünürlük.
- Doğrulama: yerel `supabase test db` 124/124; `dart tool/quality_check.dart`
  format 510/0, analyze temiz, 1735 test + 6 opt-in skip.
- Sınırlar: uzak migration yok; cihaz/mikrofon kabulü yok; sunucu değerleri
  yeniden hesaplamaz.

## 2026-11-14 — STRAT-03 Faz 2.1: çok dilli metin altyapısı

- `lib/domain/lang.dart`: `Lang.use`, `Lang.code`, `Lang.supported`,
  `Lang.catalogs` (testte değiştirilebilir), `translateEnglish`, `languageName`.
- `lib/l10n/catalogs.dart` (yeni, boş): İngilizce kaynak → çeviri.
- `choir_text.dart`: `CT(en, language)`; `_()` katalogdan okur.
- `trainer_app.dart`: `supportedLocales` ve yerel ayar çözümü `Lang.supported`;
  `settings_tab.dart` dil listesi; `trainer_store.dart` dil doğrulaması.
- Önbellekler (`curriculum`, `rhythm_patterns`, `draft_micro_lessons`,
  `aksak_patterns`) bool yerine dil koduyla.
- `tool/extract_strings.dart` (yeni): salt okunur sayım, `--write` ile JSON şablon.
- Testler: `test/domain/lang_catalog_test.dart` (5), `test/tool/extract_strings_test.dart` (4).
- Doğrulama: `dart tool/quality_check.dart` geçti (format 506/0, analyze temiz).
- Sınırlar: hiç çeviri yok; 255 değişkenli metin katalog anahtarı olamaz; çeviri
  kaçış dizileri (`\n`) ham yazılır; Almanca H/B nota adı yok.

## 2026-11-14 — STRAT-03 Faz 1: iki modlu kabuk ve koro girişi

**Kullanıcı isteği:** Küresel yol haritasının fazlarına sırayla başla; testlerle
çalışana kadar devam et (`/loop`). Commit, push, deploy, ödeme yapılmadı.

### Uygulananlar

- `lib/trainer/home/home_shell.dart`: `_ModeBar` (Ses eğitimi | Koro), mod başına
  sekme listesi ve seçili sekme, koro modunda yalnız koro çubuğu; rehber kuş
  yalnız ses modunda. `choirIsPressing`: 48 saat içinde etkinlik ya da son
  tarih varsa koro modu açılır. `IndexedStack` sayfa anahtarları `page_<sekme>`.
- `lib/choir/app/choir_mode.dart` (yeni): `ShellTab`, `choirTabs` (rol başına
  çubuk), `ChoirWorkTab`, `ChoirListenTab`, `ChoirMembersTab`, `showChoirPicker`.
- `lib/choir/app/choir_scope.dart`: `ChoirTabFrame`; `ChoirPage` sekmede geri
  okunu göstermez.
- `choir_screen.dart`, `online_choir_screen.dart`: sekmedeyken ayrılma/silme
  sonrası `pop` yok; ana sayfaya sıradaki etkinlik ve Koro kulağı satırları.
- `choir_tab.dart`, `online_section.dart`: koro yokken iki düğmeli giriş.
- `trainer_store.dart`: `appMode`, `choirModeId` (kayıt/okuma/sıfırlama).
- `choir_text.dart`: mod, sekme ve giriş metinleri (TR/EN).

### Doğrulama

- `dart tool/quality_check.dart`: format 502 dosya / 0 değişiklik, analyze
  temiz, **1716 test geçti, 6 opt-in skip**.
- Yeni testler: şef çubuğu (5 sekme, geri oku yok, dinleme boş metni, üyeler,
  yeni ödev), iki koroda seçici. Güncellenen: solo kullanıcı geçişi, korist
  çubuğu ve 48 saat kuralı, İngilizce tur, erişilebilirlik turu, ekran turu,
  çevrimiçi giriş metni, onboarding, Laboratuvar sayacı.

### Sınırlar

Davet bağlantısı (1.5) yapılmadı: alan adı, `apple-app-site-association` ve
`assetlinks.json` ister. Giriş sonrası otomatik katılma adımı yok. Çevrimiçi koro
cihaza aynalanmadan koro çubuğunda görünmez. Simülatör/gerçek cihaz denemesi yok.

## 2026-10-11 — İlk güvenilirlik paketi, REL-01–05

**Kullanıcı isteği:** Ayrıntılı roadmap ve uygulamaya başlama. Çalışma Resonia klasöründe yapıldı; Agora kaynakları değiştirilmedi. Git commit/push/PR, dış yayın, ödeme veya canlı API bağlantısı yapılmadı.

### Uygulananlar

- `lib/domain/models/score_metric.dart`: measured/not_measured/not_applicable; yalnız measured sonlu 0–100 değer taşır. Null, öğrenci başarısızlığı veya 100 değildir.
- `exercise_result.dart`: sonuç v2 JSON, valid/invalid, mode/difficulty/content/scoring sürümü; geçersiz sonuç sayısal skor taşıyamaz. Boş hata listesi, ölçüm yokken başarı sayılmaz.
- `exercise.dart`: learning/recall_exam/sight_reading/choir_practice ve içerik sürümü. Tam nota/onset/tuning/hint sözleşmesi henüz yok.
- `pitch_exercise_scorer.dart`: tek seste timing/memory uygulanamaz; gürültü/sessizlik/non-finite veri puanlanmaz. Nota/oktav/kararlılık kuralları ve toleransları korunur. Geçersiz hedef runtime'da reddedilir.
- `skill_progress.dart`: her metriğin kendi örnek sayısı; veri yoksa ortalama null. Invalid ve ölçümsüz sonuçlar dışlanır; farklı skill/difficulty/mode/content/scoring cohort'ları reddedilir.
- `event_rhythm_analyzer.dart`: monoton birebir event alignment, eksik/fazla vuruş cezası, bağımsız latency düzeltmesi, signed bias + mutlak sapma, deadband ve sınırlı event bütçesi. Demo ritim adapter'ı bu motoru kullanır.
- `mock_melody_analyzer.dart`: eşit nota sayısından sıra/timing/memory başarısı çıkarımı kaldırıldı. Gerçek analyzer olmadığı için skorlar ve sıra ölçülmedi, nedeni açık. **Gerçek ezgi algılama uygulanmadı.**
- Tek ses sonuç ekranı: invalid durumda nötr “Ölçüm Alınamadı”; puan/gelişim cezası yok. Uzun başlık dar ekran/büyük yazıda sarılır. Ana tasarım hâlâ mevcut demo; Aurora görseli henüz bağlı değil.
- Ayrıntılı iş, bağımlılık, kabul kapısı ve sprint planı: [IMPLEMENTATION_ROADMAP.md](./IMPLEMENTATION_ROADMAP.md).

### Doğrulama

- `flutter test --no-pub`: **58 test geçti** (önceki 26 testten sonra +32 yeni test).
- `flutter analyze --no-pub`: **sorun bulunmadı**; son kod değişiklikleriyle tekrar çalıştırıldı.
- `dart format --output=none --set-exit-if-changed lib test`: **25 dosya, değişiklik yok**.
- 16 kök Markdown dosyasında yerel bağlantı/fence/son satır kontrolleri: sorun yok.
- Yeni kontroller: measured zero/null/status JSON; invalid numerical evidence; NaN güvenli export; cohort ve denominator; ekstra/mükerrer ritim, greedy tuzak, karşıt sapmalar, latency/zero tolerance/empty input; placeholder'ın ölçmediğini iddia etmemesi; 320 px ve 1.8× yazıda invalid sonuçta overflow olmaması.

Widget/domain testleri gerçek telefon, gerçek mikrofon veya pedagojik etkililik testi değildir. Ritim formülü bir öğretmen sınav rubriği gibi pazarlanmaz; kalibrasyon ve pilot gerekir.

### Kalanlar ve sonraki paket

1. REL-06/07: sequence/tuning/hint/gecikme/response-order sözleşmesi, provenance ve immutable veri/fixture kontrolleri.
2. AUD-DEV-01: kayıt/fixture formatı ve lisans envanteri; sentetik ile gerçek holdout ayrımı.
3. AUD-DEV-02: capture/playback adaptör araştırması, gerçek sample rate, izin/iptal/route prototipi.
4. AUD-DEV-03/04/05: gerçek frame motoru ve session koordinasyonu; cihaz benchmark.
5. CORE-03: gerçek nota segmenti ve ezgi sıra/süre alignment. Placeholder geçici olarak güvenle ölçümsüz kalır.

Persistence/fromJson/migration adapter, kullanıcı sonuç dedup, hint/tuning cohort, tam mastery, AI ve insan hizmeti bu pakette yok. Sonuç JSON'u v2 olarak değişti; gelecekte v1 veri varsa açık migration gerekir. Gerçek ses başarı hedefleri henüz karşılanmış sayılmaz.

## 2026-10-11 — Devam: protokol, kaynak kanıtı ve ses dosyası temeli

**Uygulanan:** `ExerciseProtocol` / `NoteEvent` / `ConfiguredExercise`; öğrenme/recall/deşifre/koro politikaları, birlikte/sıralı referans, exact/anyOrder cevap, beat/tempo/ölçü, A4 bağlamı ve JSON round-trip. Sonuç evidence nested defensive snapshot. Pitch sonuçlarında unverified/mock/synthetic/microphone provenance; mock'ın yedi senaryosunda kaynak/version korunur. Gelişimde kaynak/analyzer cohort ayrımı. `Pcm16Wav` codec, bounded deterministic sentetik tone, `AudioFixture` metadata ve duplicate/subject partition kapısı.

**Doğrulama:** 82 test geçti (**+24**); static analysis temiz; format **34 dosya, değişiklik yok**. Yeni testler: protocol round-trip ve mod/skill çelişkileri, immutable nested evidence/non-JSON rejection, mock provenance ve gerçek cohort'tan dışlama; farklı sample rate, signed PCM, bozuk/truncated WAV, deterministik fade'li tone; consent/holdout leakage/duplicate metadata. Bunlar telefon/mikrofon veya eğitim başarı testleri değildir.

**Araştırma:** Agora'da 41 piyano WAV; C4/A4 örnek header'ları mono PCM16 48 kHz. Repo MIT; sample'ların özgün kaynak/hak zinciri ayrıca doğrulanmalı. Dosyalar kopyalanmadı, Agora kaynakları değişmedi. Resmî record/just_audio sayfaları kontrol edildi; adaylar henüz bağımlılık olarak eklenmedi. API, hesap, ödeme, upload, commit/push ve yayın yok.

**Tamamlanmış sayılmayan:** REL-06/07 ve AUD-DEV-01 kısmi. Yeni protokol demo ekranına/session'a bağlanmadı; tuning isim/frekans tutarlılığı ve gerçek hint kullanım kanıtı, katalog/sonuç persistence, fixture dosya/hash/header loader, diğer analyzer provenance, dedup, gerçek kayıt seti bekliyor. AUD-DEV-02 yalnız araştırma, kayıt/çalma prototipi yok. Canlı DSP, Aurora ses görseli ve cihaz benchmark henüz yok.

**Doğrudan sonraki iş:** [AUDIO_TESTING.md](./AUDIO_TESTING.md) içindeki AUD-DEV-02 dilimi: ayrı yerel kayıt laboratuvarı, capture/playback arayüz ve fake-testli coordinator, sentetik referans → açık izinle kısa WAV kayıt → header doğrulama → dinle/sil; cancel/background/route yarışları. Sonra gerçek frame analyzer. İnsan benchmark toplama/etiketleme kullanıcı koordinasyonuyla yapılır.

## 2026-10-11 — “Şimdi başlat”: AUD-DEV-02 dar laboratuvar

Saatlik takip kurulduktan sonra kullanıcı geliştirmeyi şimdi başlatmayı istedi. Bu oturumda kod uygulandı; takip bir sonraki pakete güncel roadmap üzerinden devam edebilir. Otomasyon ayarı tekrar oluşturulmadı.

### Eklenenler

- Domain `AudioCapture`, `ReferencePlayback`, `AudioLabBackend`, `PlaybackHandle`, `CapturedAudio` metadata sözleşmeleri. Domain layer codec/plugin/Flutter UI implementasyonuna bağımlı değil.
- `AudioLabController`: serialized native kaynak komutları, cancel epoch, geciken permission/start/stop/playback callback koruması; referans ve kayıt birbirini bloke eder; playback completion komut kuyruğunu bloke etmez. 10 sn stop timer, invalid dosyada nötr hata ve cleanup; kaynak/focus değişiminde iptal, otomatik resume yok.
- `PluginAudioLabBackend`: record **7.1.2**, just_audio **0.10.6**, path_provider **2.1.6**, audio_session **0.2.4** lockfile ile çözüldü. İzin explicit start'ta; mono WAV config istenir, çıktı format/Hz header'dan doğrulanır. Dosya/read bütçesi; recorder'ın farklı path'i okunmaz. Kendi benzersiz temp klasörünün sadece ürettiği reference/recording dosyaları temizlenir, recursive silme yok. Close işlemi bir hata olsa da diğer temizleme adımlarını dener.
- Ayrı “Ses laboratuvarı” ekranı; ana mock ekranın app bar mikrofon düğmesinden ulaşılır. Sentetik C4 dinle, kaydı başlat/bitir, gerçek dosya metadata, kaydını dinle/sil. Ekrana girişte mikrofon veya izin yok; puan, gerçek pitch, AI, paylaşım ve upload yok.
- iOS NSMicrophoneUsageDescription; Android RECORD_AUDIO. OS izin diyaloğundaki geçici inactive, isteği iptal etmez; paused/background iptal eder. Fiziksel route davranışı henüz doğrulanmadı.

### Son doğrulama

- `flutter test --no-pub --reporter expanded`: **100 test geçti (+18)**.
- `flutter analyze --no-pub`: **sorun yok**.
- Format: **41 dosya, değişiklik yok**.
- `flutter build ios --simulator --debug --no-pub`: **başarılı**, `build/ios/iphonesimulator/Runner.app`. Simülatörde mikrofon kaydı yapılmadı; fiziksel telefona kurulum/yayın yapılmadı.
- Fake kontroller: otomatik izin/kayıt olmaması, izin reddi, double start/stop, permission/start/stop/load sırasında iptal, gecikmiş playback hata/bitişi, route/focus ve arka plan iptali, boş/bozuk/uzun kayıt, cleanup error, shutdown idempotency, süre sınırı. Widget: giriş/kayıt/metadata/dispose, 320px 1.8× yazıda ret, izin diyaloğu inactive ve arka plan.

İlk test çalıştırmasındaki disposal/lifecycle fake-clock kontrolleri düzeltildi; son tam suite geçti. Statik lint mekanik düzeltmeleri yapıldı. Son kaynak durumuyla test/analyze/build tekrarlandı. Mock/codec testleri fiziksel ses başarısı değildir.

### Devam / dış kapılar

AUD-DEV-02 **kod alt paketi** var; fiziksel iOS/Android permission/kalıcı ret/kayıt/kulaklık/Bluetooth/çağrı ve tam session QA kabul kapısı geçmedi. Kesintide pause-resume yerine güvenli cancel var. Android doctor: cmdline-tools eksik, lisans unknown; Android build denenmedi, lisans kabulü veya SDK kurulumu yapılmadı. Xcode/simulator build kapısı geçti.

Startup orphan temp temizliği, kapatma hatasının UI'ya aktarılması ve isolate/performance kontrolü bekliyor. Dosyayı OS crash/kill durumunda mutlaka silme garantisi verilmez. `CapturedAudio` yalnız metadata; frame analyzer için PCM yükleme/stream adapter henüz yok. Sıradaki otomatik paket: fixture loader hash/header/varlık eşleşmesi → AUD-DEV-03 deterministik gerçek frame motorunun sentetik short-buffer/oktav/noise testleri → capture-analysis bağlantısı. Gerçek etiketli veri ve cihaz benchmark kullanıcı koordinasyonuyla ayrıca doğrulanır. Agora, canlı API/AI/ödeme, commit/push ve dış yayın değişmedi.

## 2026-10-11 — İlk heartbeat: AUD-DEV-01 fixture loader kod kapısı

**Uygulama:** `AudioFixture.toJson/fromJson`; `AudioFixtureEntry` ve `AudioFixtureManifest` v1/mono_pcm16_wav, strict sürüm/alan/kaynak ve 1–1024 entry; immutable snapshot, duplicate path (case-insensitive), id/hash/group checks. Read-only `AudioFixtureLoader`: explicit root, göreli path, dosya/symlink türü, byte bütçesi, aynı handle üzerinden byte okuma, SHA-256 ve codec/header Hz/sample-count eşleşmesi. Eksik/bozuk dosya typed failure verir; sequential stream fail-fast. `LoadedAudioFixture` metadata/PCM'i birlikte taşır; nota etiketinin doğru olduğunu veya izin/lisansın gerçek olduğunu çıkarmaz.

**Bağımlılıklar:** mevcut transitive crypto **3.0.7** ve path **1.9.1** direct yapıldı/lockfile çözüldü; native plugin eklenmedi. Loader varsayılan 4.224.044-byte dosya bütçesi, en çok 46.080.044 explicit override. Büyük dataset importer/web/asset/remote adapter ve total-memory/performance raporu yok. Symlink/path koruması hostile yerel süreçlere karşı kernel sandbox/TOCTOU garantisi değildir; private immutable dataset varsayılır.

**Doğrulama:** **123 test geçti (+23)**; analyze temiz; format **45 dosya, değişiklik yok**. Sekiz manifest testi: round-trip, schema/codec/type/source/consent/holdout, path traversal/URL/alias, duplicate ve kapasite. On beş loader testi: hash/header/rate/count eşleşmesi, eksik/yanlış root, bozuk/truncated/stereo, bütçe, symlink file/parent/internal alias, yanlış dosya türü, nested file, manifest fail-fast ve private path'i hata mesajına koymama. Gerçek disk fixture'ları testte benzersiz temp klasörde sentetik üretilip yalnız kendi test klasörü temizlendi. Domain/widget eski regresyonları korundu.

**Sınırlar ve devam:** Gerçek insan/piyano dosyası kopyalanmadı veya benchmark'a eklenmedi. Fiziksel cihaz/mikrofon/iOS build/Android build bu tur çalıştırılmadı; önceki iOS simulator build tarihsel doğrulama. API/AI/ödeme/upload/yayın/git push yok; Agora değiştirilmedi. AUD-DEV-01'in loader kod kapısı geçti, bütün gerçek veri/lisans/label benchmark işi bitmedi. Sonraki heartbeat **AUD-DEV-03 frame analyzer**, kısa buffer/sessizlik/noise/oktav/confidence testleri; sonra güvenli capture-analysis ve isolate/device/performance. Başarı toleransları değiştirilmedi; bütün ürün tamamlanmadı, takip açık kalır.

## 2026-10-11 — 08:41 UTC heartbeat: AUD-DEV-03 frame çekirdeği

**Uygulanan:** target-independent pure Dart `YinPitchFrameAnalyzer`, bounded sample-rate/pencere/config/input; DC/RMS, CMNDF ilk eşik altı minimum ve lag interpolation; sessizlik/clip/kısa/invalid/unreliable abstention. Hz/RMS/periodicity diagnostic, score/voice probability değil. Ayrı `PitchDeviation` signed absolute/pitch-class cents/octave offset, hedefe folding yok. Scorer/mocks/lab, başarı toleransları ve kullanıcı dosyaları korunuyor. Yeni paket/native bağımlılık yok.

**Doğrulama:** **184 test geçti (+61)**; `flutter analyze --no-pub` temiz; `dart format --output=none --set-exit-if-changed lib test`: **50 dosya, 0 değişiklik**. 24 sample-rate×nota senaryosu, determinism, zayıf fundamental/kuvvetli harmonikler, phase/gain/DC/oktav; short-buffer/NaN/Inf/clip/noise, config/bounds, extreme comparison; dört rate'te sentetik WAV decode→frame ve yanlış-clock sınırı. İlk koşuda silence dB tabanı exactness farkı düzeltildi; son tam suite geçti. Sentetik/ünite regresyonları gerçek öğrenci/cihaz/öğretim doğruluğu değil. Mobil build tekrar yapılmadı.

**Karar/sınırlar:** deneysel YIN-style çekirdek; Agora McLeod port'u değil, tam YIN/best-local-estimate/temporal tracking yok. Özgün yayın referansı araştırıldı; PDF fetch başarısız, yayımlanmış doğruluk değerleri aktarılmadı. ADR-019 ve teknik dokümanlar güncellendi. 8–48 kHz/8192 örnek; senkron bounded core, isolate yok. Periodic source/konuşma/eşlik ayırıcı gerçek VAD değil. Skor ekranı mock; kayıt aggregation/coverage/stability, capture/session/provenance ve Aurora görseli bekliyor. Frame kod kapısını AUD-DEV-03/R1 veya benchmark tamamlanması sayma.

**Sonraki paket:** bounded overlapping kayıt analiz adapter'ı; periodic evidence ile gerçek voice iddiasını ayıran sözleşme, source/version, kararlılık/oktav kanıtı → lab-owned PCM/worker/isolate/cancel. İnsan holdout/eğitimci/consent/etiket ve fiziksel iOS/Android/düşük cihaz performansı dış kapıları açık. Agora kaynakları, API/AI/ödeme/upload, git push ve dış yayın değiştirilmedi. Tamamlanma kapıları geçmediği için otomasyon kapatılmadı.

## 2026-10-11 — Kullanıcı devam isteği: kayıt evidence + native isolate

**Uygulanan:** `RecordingPitchAnalyzer`/`RecordingPitchEvidence`/`RecordingPitchFrame`; strict rate/duration/full-input preflight; regular half-hop + end-anchor, immutable frame trace/status counts. Tüm denominator'ları koruyan periodicFrameRatio (empty=null), observed lower median Hz, raw oktavı koruyan log-frequency population dispersion (tek frame=null). Explicit source/default unverified, version config dahil; PCM/result score yok. `RecordingPitchWorker` async boundary ve native `IsolateRecordingPitchWorker`: bounded immutable input snapshot/tek active request/finally reset/separate closure scope, off-isolate DSP. Yeni paket/plugin eklenmedi.

**Doğrulama:** `flutter test --no-pub --reporter expanded`: **205 test (+21)**; `flutter analyze --no-pub` temiz; format **54 dosya/0 değişiklik**. Yeni 17 diagnostic + 4 native worker testi: dört rate/raw frequency, determinism, provenance, complete-tail/grid, silence/noise/clipping denominator, octaves/dispersion/observed median, short/invalid/oversized/max-duration, immutable JSON; gerçek native isolate'ta sync parity/pending mutation/busy reset/invalid input. Sonuçlar sentetik/VM kod testidir; fiziksel cihaz/öğrenci/pedagoji veya performans kanıtı değil. Mobil build tekrarlanmadı.

**Karar/sınırlar:** ADR-020 diagnostic evidence voice/scoring'den ayrıldı. Dart resmi Isolate.run sözleşmesi incelendi. Worker hard cancel/owner epoch, lab-owned PCM adapter/UI ve VAD henüz yok; web fallback yok. Strict 10 sn analyzer bütçesi ile timer-overshoot lab kabul sınırı bağlantıda açıkça ele alınmalı, sessiz truncate yapılmamalı. Mock skor ekranı/toleranslar aynen korundu. AI/ödeme/upload/push/yayın ve Agora kaynakları değiştirilmedi.

**Bir sonraki iş:** güvenli lab PCM read + worker üzerinden ayrı diagnostic UI; load/analyze cancel/delete/background/route/close ve stale-result regresyonları. Voice probability/başarı skoru üretme; gerçek VAD/benchmark/cihaz/öğretmen kapıları hâlâ açık. Geliştirme tamamlandı denmedi, takip kapatılmadı.

## 2026-10-11 — 2/3/4 referans için piyano altyapısı

**Kullanıcı yönü:** 2/3/4 sesli örnekler piyanodan gelecek. Tekil nota/hazır akor/canlı fiziksel piyano biçimi soruldu, henüz yanıt yok. Bilinen hedefleri ortak tanımlamak ve tekil sample mix kolunu güvenle hazırlamak uygulandı; bilinmeyen canlı akor transkripsiyonu eklenmedi.

**Kod:** `PianoChordReference` runtime 2/3/4 distinct MIDI key, sorted immutable response targets, A4→isim/frekans tek kaynağı, learning/recall/exact/anyOrder ve existing simultaneous `ConfiguredExercise`. `PianoNoteSample` declared key/tuning/origin/rights reference + bounded mono PCM; `PianoChordRenderer` same actual rate/tuning/origin, exact sample-per-key, sample-zero single WAV, 0.8/n headroom, 2/12 ms fades ve settle silence. Missing/short/silent/key/rate/tuning/Nyquist mismatch fail-closed; resampling/pitch shift/sine fallback yok. Dosya/piyano bankası kopyalanmadı, native paket eklenmedi.

**Doğrulama:** **221 test (+16)**; analyze temiz; format **58 dosya/0 değişiklik**. Yedi domain (2/3/4 binding/round-trip, tuning, recall/set policy, immutable keys, limits) ve dokuz renderer (2/3/4 simultaneity/worst-case peaks, sample order/contribution, clock/tuning/origin/key/missing/short/silent/Nyquist/metadata) regresyonu. Test sesleri sentetik/constant peak; gerçek piyano tınısı, etiket/lisans, fiziksel mikrofon/player veya pedagojik doğrulama değil. Mobil build yapılmadı.

**Devam:** [PIANO_REFERENCES.md](./PIANO_REFERENCES.md) sample hazırlama/format/ürün sınırlarıyla eklendi; roadmap/mimari/motor/testing güncellendi. Bank/import adapter, prepared-reference/player, fake-testli playback→settle/recall→response coordinator; öğrenci segment/alignment, VAD/device/öğretmen kapıları açık. Renderer sadece preparation, worker/capture/UI bağlanmadı. Existing single-tone lab/mock/toleranslar ve Agora korunuyor; AI/ödeme/upload/push/deploy yok. Bilinen piyano chord referansı mevcut monofonik motorun multipitch motoruna dönüştüğü anlamına gelmez.

## 2026-10-11 — Hazır akor klasörleri ve placeholder

**Netleşen kullanıcı isteği:** Tek ses dosyaları gibi klasörden 2/3/4 sesli hazır piyano kayıtları çalınacak, öğrenci tekrar edecek. Sesler gelince birlikte incelenecek; şimdi yalnız placeholder. Önceki live/mix varsayımı ana akıştan çıkarıldı; mix kodu alternatif olarak korundu.

**İnceleme:** Agora `src/PitchTest/lib/audioPlayer.ts` `/sounds/piano/{noteName}.wav` fetch/decode/cache yapıyor. Preload hatayı yutuyor, play missing file'da throw; Resonia placeholder'da eksik kaynak başarıya dönüşmüyor. Agora kaynakları/41 WAV değiştirilmedi/kopyalanmadı. Resonia tek ses ekranı mock, lab C4 sentetik olarak ayrı kaldı.

**Uygulama:** assets/audio/piano/chords/{2,3,4}-notes README klasörleri; bundled catalog.json üç null-file/null-target/null-rights awaiting_recording slot'u. Strict immutable domain catalog, asset repository, loading/error/retry/disposal-safe `ChordPlaceholderScreen`; home app bar entry, dinle/tekrar disabled. Permission/player/capture/scorer yok; boş/sentetik WAV yaratılmadı. Pubspec yalnız JSON asset içerir. Ready/path/etiket ekleyerek bu placeholder schema sessiz açılmaz; reviewed içerik şeması sonraki iş.

**Doğrulama:** **230 test (+9)**; analyze temiz; format **63 dosya/0 değişiklik**. Catalog schema/null/path/cardinality/duplicates ve immutable kontrol; gerçek bundled manifest load/home route, disabled actions, 320px 1.8× text, error/retry ve late completion. İlk koşuda fixture null-list type ve fake-clock asset wait düzeltildi; UI retry setState closure'ın Future dönüşü düzeltildi; tam suite geçti. Gerçek piyano/player/telefon/pedagoji veya mobil build değil.

**Devam:** Kayıtlar gelince birlikte hak/nota/oktav/akort/format/süre QA + reviewed asset/player/session. Placeholder'ı uydurma ses/hedef/skorla doldurma; live multipitch başlatma. Bağımsız lab diagnostics/cancel ve roadmap işleri sürebilir. AI/ödeme/upload/push/deploy yok; takip tamamlandı denmedi.

## 2026-10-11 — Yerel commit ve başka modele devir

Kullanıcı çalışmanın commit edilmesini ve genel işleyiş notu istedi.
Repo main henüz commitsizdi; Flutter/platform kaynakları, ürün/teknik
dokümanlar, ses/sözleşme/fixture/worker/lab ve hazır chord placeholder
geliştirmeleri ilk yerel snapshot'a hazırlanıyor. Build/cache/native üretilmiş
artefact'lar ignore dışında commit kapsamına alınmadı; WAV/öğrenci kaydı yok.

`MODEL_HANDOFF.md` ürün yönü, son prerecorded piyano açıklaması, kod/ekran
haritası, DSP vs scorer vs VAD ayrımı, 10 sn/overshoot/cancel sınırları,
önerilmiş fakat kaydedilmemiş 9 piyano örneği, test/cihaz kapıları ve en yakın
lab PCM→diagnostic worker işini anlatır. `AGENTS.md` sonraki modellerin repo
kurallarını ve okuma sırasını verir; README/CURRENT_ROADMAP bağlantıları eklendi.

Teslim öncesi yeniden **230 test geçti**, analyze temiz, format **63 dosya,
0 değişiklik**. Bu oturum doküman/devir paketi; yeni ses özelliği, fiziksel
test veya mobile build yok. Basit kaynak secret-pattern taramasında eşleşme
bulunmadı; kapsamlı security audit iddiası değil. Agora git durumu temiz kaldı.
Commit kullanıcı talebiyle yerel yapılacak; git push/ödeme/API/upload/deployment
yetkisi verilmedi ve uygulanmadı. Commit kimliği `git log`/teslim yanıtından
alınır; bu dosya kendi commit hash'ini gömmez.

## 2026-10-11 13:44 UTC — Yerel kayıt → deneysel analiz

AGENTS/devir/roadmap ve ilgili ses sözleşmeleri okundu; başlangıç git temiz.
Optional AudioRecordingReader + immutable source/PCM DTO; Plugin backend fixed
owned WAV'ını bounded same-handle regular-file/header reader ile yükler.
Controller açık analyze eylemini native worker'a bağlar. File load serialized,
DSP queue dışında; epoch cancel/route/background/close eski sonucu reddeder.
Eski worker bitmeden yeni analiz yok, yeni kayıt/replay mümkün. Analiz hatası
kayıt dosyasını korur; metadata mismatch/48 kHz üstü/10 sn aşımı explicit hata.
UI frekans/periodic pencere/dispersion diagnostic gösterir; ses kimliği veya
öğrenci başarı kararı vermez. Mock scorer ve 2/3/4 piyano placeholder değişmedi.

248 test (+18), analyze temiz, format 67 dosya/0 değişiklik. Native worker
sentetik 440 Hz WAV ile controller üzerinden çalıştırıldı; gerçek mikrofon
veya fiziksel cihaz doğrulaması değil. Mobil build/pilot yok. Decode/snapshot
UI isolate maliyeti, hard cancel, VAD/noise-floor/latency, orphan cleanup ve
shutdown error görünürlüğü açık. Dosya silme worker belleğini anında silmez.
Roadmap/testing/mimari/devir/README güncellendi. Önceki yerel commit 85f301b
korundu; yeni commit/push/deployment/API/upload yapılmadı. Agora değiştirilmedi.

## 2026-10-11 — Modül envanteri, CAL-01 kalibrasyon ve SHELL-01 misafir kabuğu

**Kullanıcı isteği:** Projeyi incele, A–Q eksik modül envanteri ve yayın roadmap'i çıkar, onay gerektirmeyen en öncelikli paketleri uygula. Başlangıçta 248 test/analyze/format (67/0) yeniden doğrulandı; önceki commit'lenmemiş lab→worker değişiklikleri korundu. Agora değiştirilmedi.

**Roadmap:** CURRENT_ROADMAP'e A–Q modül/kanıt tablosu, üç teslim kapsamı, mermaid kritik yol ve 30/60/90 planı; IMPLEMENTATION_ROADMAP §11'e yeni ID'ler (SHELL-01–04, UXR-01, CAL-01–03, SESSION-01/02, VAD-01, BENCH-01, CORE-05/HIST-01, RANGE-01, INT-01, ANALYTICS-01, ECON-01) ve mevcut ID eşlemesi. COMPETITOR_RESEARCH 2026-10-10 tarihli resmî kaynak incelemesi bir gün önce yapıldığı için bu turda yenilenmedi; uygulamalı rakip testi hâlâ yok.

**CAL-01 (AUD-DEV-05 kod alt paketi):** `capture_quality.dart` — route politikası (hoparlörde tek ses sıralı, ritim her zaman ölçülmüş gecikme, hoparlörde rehberli koro yok, inferred/unknown route doğrulanmamış), kalibrasyonun route/rate/yaş bağlaması, noise-floor (medyan/burst), kayıt kalite kapısı ve `LatencyCalibration.notMeasured()` varsayılanı. `AudioRouteProbe` + audio_session eşlemesi (iOS reported, Android inferred; deneysel API). Lab: “Ortam sessizliğini ölç (2 sn)”, kalibrasyon klibi silinir; cevap analizinde kalite raporu + route açıklaması. Eşikler ADR-021'de benchmark öncesi hipotez olarak kayıtlı.

**SHELL-01:** Aurora tema token'ları ve `ResoniaResultColors` (yanlış oktav ≠ başarı rengi, geçersiz = nötr; kontrast testli), light/dark. `AppShellController` + `ProfileRepository` + atomik `JsonFileStore`/`FileProfileRepository`. Hedef seçimi (hesap yok), home (Deneysel/Simülasyon/Kayıt bekleniyor/Henüz yok etiketleri), ayarlar: hedef değiştir, mikrofon yardımı, gizlilik, “satın alma yok” abonelik metni, misafir hesap ve onaylı yerel profil silme; bozuk profil için yeniden dene/açık yeniden başla. Simülasyon tek ses ekranındaki kısayollar home'a taşındı; ekranın kendisi değişmedi.

**Doğrulama:** `flutter test --no-pub`: **299 test geçti (+51: CAL-01 31, SHELL-01 20)**. `flutter analyze --no-pub` temiz. Format **85 dosya/0 değişiklik**. `flutter build ios --simulator --debug --no-pub` başarılı. Eski app testleri yeni kabuğa göre güncellendi (tek ses demo ekranı doğrudan; piyano placeholder home'dan). Testler sentetik/fake/widget; fiziksel mikrofon/route, Android build, ekran okuyucu ve kullanıcı testi yapılmadı.

**Sınırlar:** Enerji etkinliği VAD değildir; kalite `usable` doğru nota demek değildir. Android route çıkarımı aktif route değildir. Profil deposu tek cihaz/yerel; hesap, sync, export yok. Kalıcı izin reddinde OS ayarına derin bağlantı yok (SHELL-02). Mock başarı ekranı gerçek motora bağlanmadı; toleranslar değişmedi. Commit/push/deployment/ödeme/API/upload yapılmadı.

**Sonraki:** SESSION-01 tek ses ürün oturum koordinatörü (puansız), CORE-05 yerel geçmiş, CORE-02 tap ritim; dış kapılar CAL-02 cihaz protokolü, BENCH-01, UXR-01.

## 2026-10-11 — SESSION-01 tek ses oturumu ve CORE-02a ritim taklidi

**SESSION-01:** `SingleToneSessionController` — kalibrasyon (2 sn sessizlik, klip silinir), route/yaş kontrolü, izin referanstan önce, referans → bekleme → cevap penceresi (en çok 4 sn, “Bitirdim”) → stop/read → **ham cevap analizden önce silinir** → kalite kapısı (`requireCalibration: true`) → worker → `PitchDeviation` (oktav korunur). `scoringEnabled = false`: VAD-01/BENCH-01 olmadan doğru/yanlış/puan yok. Kesinti/iptal epoch ile eski sonucu reddeder; worker bitene kadar yeni deneme kapalı. Ekran: adım kartları, nötr yeniden deneme metinleri, isteğe bağlı ölçüm ayrıntısı (etiketli). Home'a “Deneysel” kart.

**Hata düzeltmesi:** just_audio `play()` tamamlanmış oynatmadan sonra `playing=true` kaldığı için sonraki çağrıda hemen dönebiliyordu (resmî API notu). Lab backend ve yeni clip player her oynatmadan önce `stop()` çağırıyor; aksi halde oturum ikinci denemede mikrofonu referans çalarken açabilirdi. Cihazda ayrıca doğrulanmalı.

**CORE-02a:** `EventRhythmAnalyzer` artık kronolojik vuruş hizalaması (`RhythmEventMatch`) döndürür; rubrik/toleranslar değişmedi. `RhythmImitationEvaluator`: dinle→tekrar modunda ortak saat olmadığı için ilk dokunuş ilk referans vuruşuna **tanım gereği** eşlenir; bu çapa gösterilir ama zamanlanmaz/puanlanmaz, gecikme uygulanmaz/çıkarılmaz. Kalan vuruşlar referans tempoda eşleşir; eksik/fazla/erken/geç zaman çizelgesi, span oranıyla tempo ipucu (%15 hipotez). `RhythmImitationController`: pointer `event.timeStamp` (monoton engine zamanı), referans çalarken dokunuşlar yalnız sayılır, dinleme kotası (taslakta 3), ilk dokunuştan sonra tekrar dinleme yok, 2,5 sn hareketsizlikte bitiş. Sentetik 1 kHz klik referansı (`click_track.dart`), `ReferenceClipPlayer`/`JustAudioClipPlayer`. Üç **taslak** desen (eğitimci onayı bekliyor; sınav modunda kullanılamaz). `toResult` geçerli ölçümde yalnız timing/overall ölçülü, memory ölçülmedi, accuracy uygulanamaz; çapa `anchorTimingMeasured: false`.

**Doğrulama:** **338 test (+39: SESSION-01 17, CORE-02a 22)**; analyze temiz; format 100 dosya/0. iOS simulator build geçti; iPhone 17 Pro simülatöründe onboarding (gerçek dosya profili yeniden açılışta korundu), home, kalibrasyonsuz oturumun izin istemeden yönlendirmesi ve ritimde gerçek just_audio oynatma tamamlanması → dokunma alanı → açıklamalı sonuç elle denendi. Simülatör mikrofonu kullanılmadı; fiziksel dokunma örnekleme gecikmesi, cihaz ses çıkışı ve kullanıcı testi yapılmadı.

**Sınırlar:** Ekran okuyucuda dokunma zamanlaması değişebilir (ipucu metni var, alternatif giriş yok). Count-in ritim (CORE-02b) CAL-03 gerektirir. Tek ses oturumu doğru/yanlış göstermez. Sonuçlar henüz kalıcı değil (CORE-05 sıradaki iş). Commit/push/ödeme/API/upload yok.

## 2026-10-11 — CORE-05 yerel geçmiş ve SESSION-02 yetim ses temizliği

**CORE-05:** `ExerciseResult`/`ExerciseScores`/`ExerciseError`/`ScoreMetric`/`MeasurementProvenance` için katı `fromJson` (bilinmeyen enum/kaynak, eksik alan, ölçülmüş metrikte değer yokluğu, ölçülmemişte değer, invalid+skor ve sözleşme ihlalleri `FormatException`). `MeasurementSource.touch` eklendi (ritim dokunuşları; ses değil). `ResultHistoryRepository` + `classifyRecord` kuralı: aynı attempt ID ve aynı içerik → duplicate (çift sayım yok), farklı içerik → conflict (üzerine yazılmaz), kapasite → storageFull (sessiz budama yok). `FileResultHistory`: tek atomik JSON (`JsonFileStore`), işlemler seri, bozuk dosya raporlanır ve yeniden yazılmaz (yalnız açık “tümünü sil” ile). Ritim controller her denemeye tek ID verir (tekrar dinleme aynı deneme), bitişte bir kez kaydeder; kayıt hatası sonucu kaybettirmez. `AppServices` (InheritedWidget) navigator üstünde. Geçmiş ekranı: boş/hata/bozuk durumları, en yeni üstte, kaynak etiketi, cohort (egzersiz/zorluk/mod/içerik/puanlama/kaynak/analyzer sürümü) içinde ≥3 geçerli deneme yoksa “gelişim bilinmiyor”, varsa son üç denemede eksik+fazla vuruş dizisi; tek ve onaylı toplu silme. Home app bar ve ayarlardan erişim.

**Hata düzeltmesi:** geçmiş ekranında `setState(() => _entries = …)` Future döndürüyordu; widget testi yakaladı, blok gövdeye çevrildi.

**SESSION-02:** `OrphanAudioCleaner` açılışta, ses ekranları oluşmadan çalışır; temp kökünde yalnız `resonia-audio-lab-*`/`resonia-clip-*` dizinleri, içlerinde yalnız `recording.wav`/`reference.wav`/`clip.wav` silinir, dizin boşsa kaldırılır; symlink izlenmez, beklenmeyen içerik korunup raporlanır. Başarısızlık ayarlarda anlaşılır uyarı olarak görünür.

**Doğrulama:** **363 test (+25: CORE-05 19, SESSION-02 6)**; analyze temiz; format 109/0. Gerçek cihazda kill sonrası temizlik ve büyük geçmiş dosyası performansı ölçülmedi. Export ve hesap/sync yok. Commit/push/ödeme/API/upload yok.

## 2026-10-11 — LEARN-03a sonuçtan tek somut sonraki adım

`RhythmNextStepPolicy` (deterministik, AI yok): yalnız karşılaştırılabilir sonuçlar (touch kaynağı, güncel analyzer ve içerik sürümü). Öncelik: vadesi gelen kalıcılık kontrolü (taslak ölçüte ulaşılan günden sonraki bir takvim günü, tek dinleme, sonuçta `retentionCheck: true`) → az önce çalışılan desen ustalaşılmadıysa onun tekrarı (son denemenin baskın hatası: eksik > fazla > geç > erken) veya ölçülemeyen denemenin yeniden denenmesi → ilk ustalaşılmamış desen → bitti. Taslak ölçüt: art arda iki geçerli deneme eksik/fazla vuruşsuz ve ortalama mutlak sapma ≤ 60 ms; ekranda “eğitimci onayı bekliyor” notuyla görünür. Tek temiz deneme, seri, süre veya aynı soruyu tekrarlamak tek başına ustalık sayılmaz. Home'da “Bugünkü öneri” kartı (geçmişten hesaplanır, dönüşte yenilenir, hata durumunda açıklama), ritim sonucunda “Sonraki adım” kartı ve tek dokunuşla uygulama.

**Doğrulama:** **377 test (+14)**; analyze temiz; format 112/0. Uygulama testlerine bellek içi geçmiş/temizlik enjekte edildi (FakeAsync içinde gerçek dosya IO'su tamamlanmadığı için). Öğrenme etkisi, eşiklerin pedagojik uygunluğu ve kullanıcı anlayışı test edilmedi.

## 2026-10-11 — QA-01a erişilebilirlik kılavuzları ve UX-03a canlı giriş seviyesi

**QA-01a:** `meetsGuideline` ile Android/iOS dokunma hedefi, etiketli dokunma hedefi ve metin kontrastı; onboarding ve home açık/koyu tema, ayrıca tek ses oturumu, ritim, laboratuvar ve geçmiş ekranları. İlk çalıştırmada değişiklik gerekmedi. Otomatik kılavuzlar VoiceOver/TalkBack ile manuel testin yerini tutmaz; ritimde ekran okuyucu dokunma zamanlamasını değiştirir (ipucu metni var, alternatif giriş yok).

**UX-03a:** `InputLevelSource` (opsiyonel yetkinlik); `PluginAudioLabBackend` kayıt sırasında `record` eklentisinin `onAmplitudeChanged(100 ms)` akışını dBFS olarak yayınlar, stop/discard/close'da abonelik kapanır. `InputLevelMeter`: bekleniyor/uygun/çok düşük (< −50)/çok yüksek (≥ −3) etiketleri, yalnız çizimde 3 dB tepe-tutma azalması, “notanın doğru olduğunu göstermez” notu; oturumda kalibrasyon/cevap, laboratuvarda kayıt/kalibrasyon sırasında görünür. Ölçüm, kalite kapısı veya skor bu akışı kullanmaz. Eklenti genliğinin cihazlar arası dBFS doğruluğu doğrulanmadı.

**Doğrulama:** **384 test (+7)**; analyze temiz; format 115/0; iOS simulator build geçti.

## 2026-10-11 — ANALYTICS-01 sözleşmesi, ECON-01 modeli, UXR-01 protokolü, UX akış/durumları

**ANALYTICS-01 (kod):** `product_event.dart` — 11 izinli olay, olay başına izinli anahtarlar ve değer doğrulayıcıları (enum/bool/0–1000 tamsayı/içerik kimliği/token); bilinmeyen anahtar, serbest metin, ses dizisi, kişisel/kalıcı kimlik reddedilir; oturum kimliği rastgele hex; zaman dakika hassasiyeti; sınırlı bellek içi kayıt. Ağ gönderimi ve UI bağlantısı yok (sağlayıcı/rıza kararı gerekir). Metrik eşlemesi PRODUCT_SPEC'te.

**ECON-01 (doküman):** formül ve düşük/orta/yüksek × %15/%30 komisyon tablosu PRODUCT_SPEC'te; tüm girdiler doğrulanacak varsayım. Örnek varsayımlarda Premium katkısını en çok edinim ve komisyon belirliyor; Plus örnek fiyatı eğitimci kullanımı %70'te zarar ediyor → fiyat/kota pilot sonrası.

**UXR-01 / UX:** DESIGN_QA'ya üretim Flutter akış diyagramı, ekran × durum matrisi ve önceden kayıtlı eşikli kullanıcı testi protokolü eklendi (yürütülmedi; katılımcı daveti kullanıcıda).

**Doğrulama:** **389 test (+5)**; analyze temiz.

## 2026-10-11 — AI-02a koç sözleşmesi ve yerel eval (canlı API yok)

`CoachInput` (izinli, yuvarlanmış, metinsiz yük; mock/sentetik/doğrulanmamış kaynak reddi), `CoachReplyValidator` (skor alanı, olmayan egzersiz, yüzde/hazırlık/garanti, eğitimci taklidi, sağlık teşhisi, geçersiz ölçümde övgü, uzunluk, bozuk/enjekte metin reddi), `CoachService` (zaman aşımı, etiketli yedek). 12 eval testi. UI'ya bağlanmadı; sunucu gateway ve ücretli çağrı onay bekliyor. Model durumu web aramasıyla kontrol edildi (AI_COACH.md).

**Oturum sonu doğrulaması:** **401 test**, `flutter analyze` temiz, format 120 dosya/0 değişiklik, `flutter build ios --simulator --debug` başarılı. Android: SDK 36 var, cmdline-tools eksik, lisanslar kabul edilmemiş — build denenmedi (lisans kabulü kullanıcı kararı). Fiziksel iPhone'lar ağda görünüyor, bağlı/Developer Mode değil. Hiçbir commit/push/ödeme/API/upload/deployment yapılmadı; Agora değiştirilmedi.

## 2026-10-11 21:40 TRT — CAL-03a gecikme diagnostic tahmincisi

Devralınan 401-test paketinin kalibrasyon, kabuk, oturum, ritim, geçmiş,
öğrenme ve AI değişiklikleri korundu; dirty tree reset/commit yapılmadı.
Güncel handoff hazır sıradaki iş olarak CAL-03a'yı gösterdiği için uygulandı.

Domain `latency_estimator.dart`: bounded 8–64 paired trial, ortak observed
clock/chronology ve route/rate binding; medyan/MAD/ham P90–P10, rejected indeksleri,
minimum retained ve hipotez spread sınırları. Bozuk tail/mixed clock/scheduled
playback/inferred route fail-closed. Immutable source/method/evidence; invalid
istatistik null, unstable retained estimate null. Diagnostic ayrı tip,
LatencyCalibration bridge/scoring/count-in açma yok; correctionEnabled=false.
Tap bias veya loopback toplamı hardware/touch correction olarak sunulmadı.

**Doğrulama:** 422 test (+21), format 122/0, son analyze temiz. İlk koşudaki
iki brace uyarısı düzeltildi. Sentetik trial
testleri fiziksel gecikme/cihaz/öğretim kanıtı değil. Mobil build, mic, upload,
API, ödeme, commit/push/deployment yok; Agora temiz ve değiştirilmedi.
ADR-023, roadmap, testing ve handoff güncellendi. Sonraki bağımsız paket
LEARN-01 beceri grafiği; CAL-03b fiziksel clock/pipeline protokolü ve cihaz
girdisi ister. CORE-02b, VAD/BENCH, eğitimci ve piyano kapıları açık.

Git whitespace kontrolünde devralınan ADR-021/022 satırlarındaki iki Markdown
hard-break trailing-space uyarısı sürüyor; kullanıcıya ait satırlar değiştirilmedi.

## 2026-10-11 — LEARN-01a taslak beceri grafiği ve beceri haritası

Kullanıcı gecikme işini diğer ajana bıraktı (CAL-03a dosyaları o ajana ait; bu oturum dokunmadı ve `f4dfe51` commit'ine almadı). Bu paket: `skill_graph.dart` — LEARNING_MODEL basamaklarından 15 düğümlük **taslak** grafik (temel + konservatuvar + koro, aktarım düğümleri eğitimci gözlemli). Doğrulama: tekil kimlik, bilinen önkoşul, rota-arası önkoşul yasağı (rota düğümü yalnız temel veya kendi rotasına dayanır), döngü reddi, `measuredInApp` ⇔ bağlı egzersiz. `SkillStatusEvaluator`: yalnız ölçülen düğümler (puls → dört dörtlük; ritim tekrarı → sekizlik + senkop) kanıtla ilerler; son iki geçerli deneme taslak ölçütü karşılamazsa “çalışılıyor”, karşılarsa tekrar dinlemeyle “destekle”, tek dinlemeyle “bağımsız”, daha sonraki bir günde temiz kalıcılık kontrolüyle “korundu”; denenmemiş bağlı egzersiz düğümü “çalışılıyor”da tutar; farklı analyzer/içerik sürümü sayılmaz. Ses motoru/içerik/eğitimci gerektiren düğümler geçmiş ne olursa olsun “henüz ölçülmedi”. `RhythmNextStepPolicy` ölçüt yardımcıları paylaşıma açıldı (davranış değişmedi). Beceri haritası ekranı: hedefe göre rota, önerilen sıra, kilit yok, algı/üretim etiketi, ölçüm desteği açıklaması, geçmiş hatasında durum gösterilmez. Home app bar'dan erişim.

**Doğrulama:** 436 test (bu paketin 14'ü + diğer ajanın CAL-03a 21 testi dahil); analyze temiz; format 126/0. Mikroders içeriği, günlük süre planı ve eğitimci onayı yok.

## 2026-10-11 — PERC-01 tiz/pes algı çalışması

`lib/domain/perception/pitch_comparison.dart`: 80–1200 Hz ton çiftleri, 3 taslak seviye (200/100/50 cent), tur başına 8 öğe, tam yarısında ikinci ses tiz (sabit cevap %50 alır), tohumlu rastgele. `PitchComparisonOutcome.toResult`: `Skill.pitch`, `dimension: perception`, doğru sayısı, `referencePlays` (çiftlerin en çok dinlenme sayısı), accuracy/overall ölçülü, diğerleri uygulanamaz; eksik tur geçersiz ve puansız. Üretim (söyleme) bu sonuçtan çıkarılmaz. `MeasuredExercise` arayüzü + ritim/algı uyarlayıcıları; `SkillStatusEvaluator` bunu kullanır, “Tiz / pes ayırt etme” düğümü 200+100 cent seviyelerine bağlandı (taslak ölçüt ≥7/8, art arda iki tur; P(≥7/8 | tahmin) ≈ %3,5). `PitchComparisonController`: çift bir kez çalınmadan cevap yok, tekrar dinleme sayılır, anında öğrenme geri bildirimi, tur bitince bir kez geçmişe kayıt, iptal/eksik tur kaydedilmez. **Test yakaladı:** tur ortasında seviye değişimi cevapları sessizce siliyordu; artık yalnız ilk cevaptan önce veya tur sonunda. Ekran + home kartı + geçmiş metni; erişilebilirlik kılavuz testine eklendi.

**Doğrulama:** 448 test (bu paket 12; diğer ajanın CAL-03a testleri dahil); analyze temiz; format temiz. iOS simulator build `debug_unpack_ios` adımında araç hatası verdi (Flutter.framework x86_64+arm64 içeriyor; motor önbelleği derleme sırasında yeniden yazılmış; başka ajanın `flutter_tester` süreci açık). `flutter clean` diğer ajanın sürecini bozabileceği için yapılmadı; simülatörde elle deneme bu paket için yapılamadı.

## 2026-10-11 — LEARN-03b rota genelinde günlük öneri; iOS build araç engeli teşhisi

`TodayPlanner`: hedefin rotasındaki ölçülen düğümlerin egzersizleri üzerinde vadesi gelen kalıcılık kontrolü → ilk tamamlanmamış (başla/yeniden dene/tekrar/sıradaki) → tamam; ölçülemeyen önkoşullar engellemez. `MeasuredExercise.title`, `SkillStatusEvaluator.exerciseState` açıldı. Algı controller'ında `retentionCheck` (çift başına tek dinleme, sonuçta işaret). Home kartı egzersiz türüne göre algı veya ritim ekranını önerilen seviye/desenle açar; metinler son kanıtı alıntılar (son turda X/8; son denemede N eksik vuruş). PERC-01 commit'i `44d8d82`.

**Doğrulama:** 454 test (+6), analyze/format temiz. **iOS simulator build:** Xcode 26.6 `lipo` çoklu mimari `-verify_arch` çağrısını reddediyor; Flutter 3.44.4 `debug_unpack_ios` bu çağrıyı yapıyor. Tek mimarili doğrulama geçiyor. Temiz `build/ios` ile de tekrarlandı. Sahipsiz kalmış bir `flutter_tester` süreci (üst süreç launchd, 22:33) görüldü; dokunulmadı.

## 2026-10-11 — INT-01a hareketli do derece duyma (ADR-024)

Kullanıcı hareketli do'yu seçti (ADR-024). `interval_identification.dart`: `SolfegeDegree` (re…do', majör dizide yarım ton, hece, Türkçe aralık adı), 3 taslak seviye (re·mi·sol; re→la; re→do'), 8 soruluk tur — seçenekler eşit dağıtılır ve karıştırılır, tonik her soruda A3–G4 arasından seçilir. Ses: do–mi–sol bağlamı, duraklama, do → hedef (sentetik ton dizisi, `renderToneSequence`). `IntervalOutcome`: doğru sayısı, şans yüzdesi, “duyulan→seçilen” karışma sayıları, `Skill.interval`, `solfege: movable_do`, algı boyutu, eksik tur geçersiz. `IntervalController` PERC-01 kurallarıyla (dinlemeden/seçenek dışı cevap yok, tur ortası seviye kilidi, iptal kaydetmez, kalıcılık kontrolünde tek dinleme). `PerceptionCriterion.minCorrect = 7` paylaşıldı; “Tonik ve dereceler” düğümü ilk iki seviyeye bağlandı; günlük öneri ve home kartı aralık ekranını açabiliyor; geçmiş algı metnini kullanıyor.

**Doğrulama:** 466 test (+12), analyze/format temiz. Simülatörde deneme yok (Xcode lipo engeli). Aralık söyleme (üretim) ses motoru kapısına bağlı; inen/harmonik aralıklar ve minör bağlam sonraki içerik.

## 2026-10-12 02:47 TRT — CORE-03a symbolic pitch sequence alignment

Dirty tree'deki INT-01a, beceri grafiği/günlük plan ve diğer kullanıcı/ajan
değişiklikleri korundu. LEARN-01 zaten uygulanmış olduğundan tekrar yapılmadı;
CAL-03b fiziksel kapısına atlamadan bağımsız CORE-03a uygulandı.

Yeni `pitch_sequence_alignment.dart`: segmented monophonic event DTO ve
immutable source/evidence; 64 event/60 sn, finite positive Hz/non-overlap/süre
doğrulaması. Exact-order 1:1 DP: edit cost→correct count→absolute cents tie.
Yanlış pitch/oktav/eksik/fazla ayrımı; ham octave fold yok. Boş/invalid cevap
wholeSequenceCorrect=null; invalid tail clean prefix'i güvenilir yapmaz.
Timing, memory, VAD, PCM segmentation ve ExerciseResult/scorer bridge yok.

**Doğrulama:** 480 test (+14), analyze temiz, format 143 dosya/0 değişiklik.
İlk targeted koşudaki iki num→double test type ve bir braces uyarısı düzeltildi;
targeted 14 ve full suite geçti. Testler sentetik Hz/event listeleridir; gerçek
ezgi kaydı/öğrenci/cihaz/pedagoji kanıtı değil. Bu tur build yapılmadı; önceki
Xcode lipo engeli çözülmüş sayılmadı. Agora değiştirilmedi; commit/push/ödeme/
API/upload/deployment yok. CURRENT/roadmap/testing/mimari/handoff güncellendi.

## 2026-10-12 07:51 TRT — CORE-03b diagnostic pitch segmentation

Mevcut dirty INT-01a/grafik/günlük öneri ve diğer kullanıcı/ajan değişiklikleri
korundu. `pitch_segmenter.dart` ve 13 regresyon testi eklendi. RecordingPitchEvidence
frame'lerinden hedef bağımsız periodic pitch adayları; bounded/strict input,
ham oktav, ilk frekansa bağlı 35 cent run, en az 3 frame ve 200 ms center-clock
span. Sessizlik/unreliable/clip/kapsanmayan boşluk hard boundary; kısa run ve
spike indeksleri discarded evidence'da. Immutable provenance ve frame indeksleri
korunur. Bozuk tail tüm girdiyi reddeder; overlap sayısı süreyi şişirmez.

Sınırlar window-center tahminidir: gerçek onset/duration, VAD veya insan nota
kimliği değildir. Hızlı notalar elenebilir, artefaktlar run'ı bölebilir; defaults
detector hipotezi, öğrenci başarı rubriği değil. Ürün analyzer/scorer/ExerciseResult
ve UI bağlantısı eklenmedi. Sentetik iki ton PCM→gerçek DSP→segment→symbolic
alignment yalnız testte açıkça bağlandı; insan ezgi başarısı olarak sunulmadı.

**Doğrulama:** full suite 493 test geçti (+13); son `flutter analyze --no-pub`
temiz (4.3 sn), format 145 dosya/0 değişiklik. İlk e2e koşusundaki 2 Hz test
varsayımı başarısızdı (660 Hz aday ≈662.25 Hz); assertion mevcut frame regression
15 cent sınırına alındı. Üretim eşikleri ve scorer toleransı değiştirilmedi.
İlk brace lint'leri düzeltildi. Son whitespace kontrolü paket dosyalarında temiz.

CURRENT/IMPLEMENTATION_ROADMAP/ARCHITECTURE/AUDIO_TESTING/MODEL_HANDOFF
güncellendi. Agora git durumu temiz; değiştirilmedi. Mobil build, fiziksel mic,
API, upload, ödeme, commit/push veya deployment yok. Xcode lipo ortam engeli,
insan VAD/ezgi benchmark, cihaz/eğitimci ve piyano kayıt kapıları açık.
Sıradaki bağımsız paket CORE-04 puansız response session + fake lifecycle;
gerçek doğrulama olmadan memory/timing/başarı kararı bağlama.

## 2026-10-12 13:13 TRT — CORE-04a puansız ezgi koordinatörü

Önce güncel roadmap/log/testing/mimari/kararlar ve dirty kod okundu; kullanıcı/
diğer ajan INT/grafik/home değişiklikleri korunarak iki yeni dosya eklendi:
`lib/application/melody_session.dart`, `test/application/melody_session_test.dart`.

Immutable 3–5 nota reference declaration + typed backend binding; SESSION-01
kalibrasyon/kalite/capture/epoch akışının private kompozisyonu. Tek ses deviation
sonuca verilmez; yalnız diagnostic segment/quality/retry ve completed reference
callback sayısı. Skor/sequence başarı/hafıza/timing/ExerciseResult/history bağlantısı
yok. Player declaration gerçek content/hak veya duyma doğrulaması değildir;
production reference adapter/ekran CORE-04b'de hâlâ bekliyor.

Private native queue mutation/read/route çağrılarını sıralar; delayed capture
start→cancel→discard sırası ve failed-command recovery testli. Callback/worker
kuyruğu bloklamaz, facade eski işlem settle olmadan restart vermez. İzin/native
callback cleanup'ı geciktirebilir; hard cancel yok. Close eski DSP sonucunu ve
notification'ı reddeder. Placeholder ve mevcut scorer toleransları değişmedi.

**Doğrulama:** 10 targeted ve full suite **503 test** geçti (+10);
format **147 dosya/0 değişiklik**; son analyze **temiz** (2.4 sn).
İlk targeted koşuda tam sıfır sinyalin status assertion'ı `silent` olarak
düzeltildi (üretim kalite davranışı değişmedi). Serialization sonrası pending
permission testinin yanlış await sırası timeout oldu; callback çözülüp cleanup
beklenecek biçimde düzeltilerek suite tekrar geçti. Son analyze'daki bir
unnecessary-underscores info'su düzeltildi; final analyze temiz.

CURRENT/IMPLEMENTATION_ROADMAP/AUDIO_TESTING/ARCHITECTURE/MODEL_HANDOFF
güncellendi. Agora read-only git kontrolü temiz; kaynaklarına dokunulmadı.
Bu tur mobil build, gerçek mic/insan/cihaz/pilot, dış sistem, API, ödeme, upload,
commit/push/deployment yok. Gerçek VAD/benchmark/cihaz/öğretim kapıları ve
önceki iOS lipo araç engeli açık. Sıradaki bağımsız iş CORE-04b reference'e bağlı
yerel sentetik player adapter ve puansız ezgi ekranı/home bağlantısı.

## 2026-10-12 18:20 TRT — CORE-04b1 bağlı sentetik ezgi oynatıcısı

Güncel git/roadmap/log/testing/devir/mimari/kararlar ve mevcut session/player/
capture kodu incelendi. Dirty INT/grafik/home ve diğer kullanıcı/ajan değişiklikleri
korundu; bu paket yalnız yeni infrastructure renderer+backend ve test dosyasını
ekler, mevcut home/UI kodunu değiştirmez.

`SyntheticMelodyBackend`: immutable typed reference → mono PCM16 sine WAV,
3–5 sıralı ton, 600 ms tone/200 ms gap/400 ms final silence, bounded 8–48 kHz.
Tek doğru frequency kaynağı reference; encoded bytes immutable. Ayrı clip
player bu WAV'ı çalar, capture default C4 reference'e fallback yapmaz. Capture
PCM/source/route/interruption/replay forwarded; unknown route unverified kalır.
Mobile factory mevcut PluginAudioLabBackend/JustAudioClipPlayer'ı lazy bağlar.
Stop/close hata halinde diğer kaynağı yine kapatır; close future idempotent ve
ilk hata korunur. Closed backend yeni play/capture reddeder. Session native
serialization/epoch sahibi; adapter dışarıda concurrent kullanılmamalı.

**Doğrulama:** 8 yeni fake/sentetik test dahil **511 full test geçti**;
format **149 dosya/0 değişiklik**, son analyze **temiz** (7.1 sn).
3/4/5 × 8/48 kHz render/codec/raw Hz (<15 cent existing synthetic bound)/gap/
amplitude/determinism; exact WAV/binding/completion, forwarding/unknown route,
failure/no fallback/close-idempotence; session+adapter capture only after clip
completion/cancel-cleanup. İlk test compile'da List<int>→List<double> literal
tipi ve unused import düzeltildi; initializing-formal lint düzeltildi. Üretim
rubriği veya kalite eşikleri değiştirilmedi. Nihai full suite sonrası analyze
temiz; önceki 510-test koşusu entegrasyon testi eklenmeden tarihsel kontrol.

Bu kod-test alt paketi: ekran/home, gerçek duyulma/latency, fiziksel native
focus/route/mikrofon QA ve eğitimci içerik onayı yok. Sine WAV piyano kaydı
değil. Skor/başarı/hafıza/history/AI/abonelik bağlantısı açılmadı. Piano placeholder
değişmedi; lisansı belirsiz ses eklenmedi. Agora git durumu temiz, kaynakları
değiştirilmedi. Build/cihaz/insan/pilot/API/upload/ödeme/commit/push/deployment
yok; iOS lipo ortam engeli hâlâ açık. Roadmap/testing/mimari/handoff güncellendi.
Sıradaki hazır iş CORE-04b2 puansız ezgi ekranı + home + fake widget/lifecycle QA.

## 2026-10-12 23:20 TRT — CORE-04b2 puansız ezgi ekranı/home

Güncel git, roadmap/log/testing/devir/mimari/kararlar ve session/adapter/widget
kodları okundu. Kullanıcı/ajan INT/grafik/learning değişiklikleri korundu;
home'a yalnız yeni Deneysel ezgi route eklendi, eski disabled ezgi satırı kaldırıldı.
Yeni MelodySessionScreen, üç sentetik C4/E4/G4 reference (synthetic-1) ve native
worker: açık kalibrasyon/başlat/bitir/iptal, phase live region, nötr quality/
permission/error retry, isteğe bağlı candidate Hz/source ve reference callback
sayısı. Piyano/başarı/VAD/hafıza iddiası yok; history/mastery/AI/scorer bağlanmadı.
Girişte izin/capture yok, background cancel, permission inactive istisnası,
dispose owned resource close. Mevcut theme token'ları; fake success animation yok.

**Doğrulama:** 8 targeted widget ve full suite **519 test geçti** (+8),
format **151 dosya/0 değişiklik**, son analyze **temiz** (3.0 sn).
Giriş/kalibrasyon eksikliği, izin reddi, 320px/1.8× tam flow+mock source,
sessizlik, stuck playback cancel/background/no autoresume, pending permission
dispose, home default synthetic route ve tap/label/contrast guideline testleri.
İlk Dart pattern guard syntax ve void lifecycle await düzeltildi. İlk dispose
assertion (targeted + erken full suite) native permission/stream cleanup'ı fake
frame pump ile bekliyordu; mevcut audio-lab testleri gibi runAsync completion/
event-loop tick ile düzeltildi, targeted ve full suite tekrar geçti. Üretim
quality/scorer eşikleri değiştirilmedi. Native cleanup anlık/bellek erase garantisi
değil; fiziksel test yapılmadı. Widget screenshot/native görsel QA yok.

Roadmap/testing/mimari/handoff güncellendi. Agora git durumu temiz; değiştirilmedi.
Mobil build, gerçek mic/insan/cihaz/eğitimci pilotu, API/upload/ödeme/commit/push/
deployment yok; piano placeholder aynı. Xcode lipo engeli çözülmüş sayılmadı.
CORE-04 tamamı değil: gerçek segment/voice/benchmark, recall protokolü ve
güvenilir hata bölüm loop hâlâ açık. Sıradaki bağımsız hazır iş REL-08 local QA
runner/CI taslağı (dış CI etkinleştirme değil); ardından LEARN-02 mikroders şeması.

## 2026-10-13 04:20 TRT — REL-08 yerel ortak kalite runner

Git/roadmap/log/testing/devir/mimari/kararlar ve pubspec/analysis ayarları
okundu; mevcut kullanıcı/ajan dirty değişiklikleri korundu. Yeni standalone
tool/quality_check.dart + 10 test + docs/ci/README.md; AGENTS ortak komutu aldı.
Runner script root Resonia guard ile cwd'den bağımsız; immutable argv/process
spawn (shell string yok), read-only lib/test/tool format → no-pub analyze →
full test. İlk tool exit aynen korunur; ProcessException 127, otomatik SDK kurma
yok. --plan hiçbir step çalıştırmaz; --fetch explicit pub get --enforce-lockfile.
Flag yerel help ile kontrol edildi, fetch uygulanmadı. Doğrudan dart giriş
implicit pub/build hooks başlamasını önler; dart run tavsiye edilmez.

**Doğrulama:** Son gerçek `dart tool/quality_check.dart` pipeline exit 0:
**529 test geçti (+10)**, analyze temiz (2.8 sn), **153 dosya/0 format değişikliği**.
CLI plan alternatif temp cwd'de ve read-only Agora cwd'de Resonia'ya bağlı;
unknown option, plan/no-fetch/locked-fetch, immutable snapshots, sequential
success, her stepte fail-fast exit, missing executable, unexpected failure
ve yanlış repo adı testli. İlk koşuda CLI testi Platform.resolvedExecutable'ı
Dart sandı; Flutter test host'unda flutter_tester döndüğü için iki alt süreç
bekledi. Yalnız bu testin gözlenen child PID'leri sonlandırıldı, eski/başka
ajan süreçlerine dokunulmadı; CLI testleri açık `dart` ile düzeltildi ve tüm
pipeline tekrar geçti. Üretim ses/scorer eşikleri veya SDK değiştirilmedi.

CI sağlayıcı-bağımsız taslağı etkinleştirilmedi; secrets/private audio/fixture
upload yok. Hard subprocess timeout yok; hosted job timeout ayrı ayarlanmalı.
Hosted CI/diğer OS/mobil build/gerçek mic/cihaz/insan/pedagoji doğrulaması değil.
Piano placeholder/scorer kapıları aynı; iOS lipo araç engeli açık. Agora kaynakları
değiştirilmedi. API/ödeme/upload/commit/push/deploy yok. Roadmap/testing/mimari/
devir/AGENTS güncellendi. Sıradaki LEARN-02 mikroders şeması: taslak ile gerçek
eğitimci onayını ayrı tut; BENCH/VAD/cihaz kapılarını sentetik testle kapatma.

## 2026-10-13 09:15 TRT — LEARN-02a draft mikroders sözleşmesi

Git/roadmap/log/testing/devir/mimari/kararlar, LEARNING_MODEL ve skill graph/
measured catalog okundu. Kullanıcı/ajan dirty değişiklikleri korunarak üç yeni
dosya: domain/learning/micro_lesson.dart, content/draft_micro_lessons.dart,
test/domain/learning/micro_lesson_test.dart.

Immutable/bounded draft LessonStep/MicroLesson/Catalog, tam sıralı beş faz;
graph known skillId/route/dimension doğrulaması; training/guided vs independent
vs delayed ID partition sızıntı reddi. Kimlik ayrımı waveform novelty/consent/
telif/etiket/çalıştırılabilir exercise kabulü değildir. Boş örnek slotu pending;
educatorApproved/assessmentEnabled false. İki text draft tiz/pes algı ve puls
üretim; no audio, UI, JSON importer/onay flow, ExerciseResult/mastery bridge.
Okuma completion beceri kanıtı sayılmaz. 12/120 içerik hedefi tamamlanmadı.

**Doğrulama:** Ortak `dart tool/quality_check.dart` exit 0; **538 full test
geçti (+9)**, analyze temiz (2.6 sn), **156 dosya/0 format değişikliği**.
Draft gate/binding, immutable snapshot, missing/duplicate/shuffled phases,
train-independent-delayed/guided leak, malformed/budget reference/text,
unknown skill/route/dimension, duplicate/128 catalog budget, pending vs bound
ids ama approval/assessment kapalı regresyonları. Üretim scorer eşikleri,
skill mastery ve mevcut UI değiştirilmedi. Gerçek ses/cihaz/pedagoji onayı yok.

Roadmap/testing/mimari/devir/LEARNING_MODEL güncellendi. Agora read-only git
kontrolü temiz; değiştirilmedi. Build/mic/insan/eğitimci pilotu/API/upload/ödeme/
commit/push/deployment yok; piano placeholder aynı, iOS lipo engeli açık.
Sıradaki LEARN-02b draft okuma ekranı + skill-map erişimi, görünür içerik/onay
bekleme ve completion'dan mastery üretmeme widget testleri. EDU-01 gerçek
eğitimci, izinli örnek bankası ve yeni/gecikmeli öğrenme pilotu kapıları açık.

## 2026-10-13 14:17 TRT — LEARN-02b salt metin mikroders ekranı

Git/roadmap/log/testing/devir/mimari/kararlar ve mevcut skill-map/mikroders
kodları okundu; dirty kullanıcı/ajan değişiklikleri korundu. Yeni stateless
MicroLessonScreen ve 6 widget test; skill_map_screen'e ders katalog injection/
button navigation eklendi. Default graph iki text draft alır, custom graph
implicit unrelated ders almaz; skillId/route/dimension filtrelenir.

Reader: görünür metin taslağı/eğitimci onayı bekliyor; algı/üretim, content
version/goal, beş faz/semantic headings. Bekleyen örnekler ve disabled practice,
bound ID varsa bile play/assessment yok. Audio/mic/repository/completion marker
dependency yok; okuma history/SkillStatusEvaluator'a dönüşmez. Back dönünce
mevcut history ve mastery state korunur. Mevcut theme/scrollable layout kullanıldı.

**Doğrulama:** İlk ortak runner koşusu exit 0: **544 full test geçti (+6)**,
analyze temiz (8.3 sn), **158 dosya/0 format değişikliği**. Draft/disabled phase,
skill-map→reader→back history boş + state unchanged, puls üretim route, custom
graph, 320px/1.8× tüm fazlar ve Android/iOS target/label/contrast guideline.
Widget testleri gerçek device/reader/visual/performance/pedagogy kabulü değil.
Yeni failure veya eşik değişimi yok; gerçek reviewed ses bankası/onay eklenmedi.

Roadmap/testing/mimari/devir güncellendi. Agora read-only git temiz; kaynakları
değiştirilmedi. Build/mic/cihaz/insan/eğitimci pilot/API/upload/ödeme/commit/push/
deploy yok. Piano placeholder ve scorer kapıları aynı; Xcode lipo engeli açık.
Sıradaki LEARN-02c strict versioned JSON draft catalog round-trip/import guard;
EDU-01 kayıt/hak/etiket/onay ve öğretim pilotu ayrı kapı. Okuma completion'dan
mastery veya exam eligibility çıkarma.

## 2026-10-13 19:17 TRT — LEARN-02c draft katalog JSON codec

Git/roadmap/log/testing/devir/mimari/kararlar ve mikroders kodu okundu; mevcut
kullanıcı/ajan dirty değişiklikleri korundu. Yeni MicroLessonCodec + 11 test:
schema1/draft kind/review only; exact root/lesson/step keys/types/enums,
1MiB UTF8 ve lesson/step/ID/text bütçeleri, constructor + graph + held-out
partition guard. Geç bozuk lesson whole-catalog reject, restore immutable,
fresh export maps; malformed parser errors source temizlenir. IO/file/asset
ve mobile import UI eklenmedi. Approval/assessment/mastery/scorer açılmadı.
Standard jsonDecode duplicate keys çözümler; signed/canonical belge veya
hak/hash/etiket/acoustic novelty doğrulaması değildir.

**Doğrulama:** 11 targeted test geçti; son ortak runner exit 0 **555 full
test geçti (+11)**, analyze temiz (3.1 sn), **160 dosya/0 format değişikliği**.
Round-trip/draft gate, strict version/kind/key/type/enum, graph/duplicate,
invalid tail, phase/control leak, UTF8/text/list budget, immutable input/export
ve sanitized error testli. İlk analyze'da 3 braces info + 3 unnecessary cast
düzeltildi. İlk tam suite'de mevcut `melody_session_test.dart: late worker
after route interruption cannot publish candidates` başarısız oldu; bu test/
üretim session kodu değiştirilmedi. Tekrar full suite tamamen geçti. Bu tur
tekil failure'ın kök nedeni teşhis edilmedi; async test timing riski gizlenmedi,
yeniden tekrarlanırsa state-based wait teşhisi gerekir. Codec rubriği gevşetilmedi.

Roadmap/testing/mimari/devir güncellendi; Agora git read-only kontrolü temiz,
kaynakları değiştirilmedi.
Build/gerçek mic/voice/cihaz/eğitimci pilotu/API/upload/ödeme/commit/push/deploy
yok. Piano placeholder, real success kapıları ve iOS lipo araç engeli aynı.
Sıradaki LEARN-03 süreli günlük 5/12/15dk plan; taslak süreleri, gerçek içerik/
eğitimci onayı ve öğrenme etkisi pilotunu ayrı tut.

## 2026-10-13 20:45 TRT — LEARN-03c süreli günlük plan (5/12/15 dk)

Kullanıcı isteğiyle LEARN-03 uygulandı. Yeni `lib/domain/learning/daily_plan.dart`
(DailyBudget/PlanBlock/DailyPlan/DailyPlanner), `lib/features/daily_plan/
daily_plan_screen.dart`, ortak `lib/features/learning/exercise_launcher.dart`;
`MeasuredExercise.draftMinutes` eklendi; `lastResultReason` next_step_text'ten
ayrıldı. Home'daki "Günlük çalışma rotası" planlanan karttan Deneysel karta
dönüştü (geçmiş servisi varsa); "Planlanan çalışmalar" bölümü boşaldığı için kalktı.

Kurallar: plan gece yarısından önceki sonuçlardan kurulur ve gün boyu sabit
kalır; bugünkü geçerli turlar ilerleme işaretler. Öncelik: en gecikmiş kontrol
→ ilk zayıf → yeni(ler) → diğer kontroller → diğer zayıflar; açgözlü bütçe,
sonra tekrar/yeni bloklara ikinci tur (ölçüt art arda iki temiz tur). Kontrol
tek tur, retentionCheck bayrağıyla açılır. Kuyruk 1/3/7/14 gün; günde ≤1 (5 dk)
/≤2 yeni. Boş süre "planlanmadı" diye yazılır, sahte blokla doldurulmaz.
Mastery eşikleri, skor kuralları ve beceri durum merdiveni değiştirilmedi.

**Doğrulama:** `dart tool/quality_check.dart` exit 0: **574 test geçti (+19)**,
analyze temiz, **165 dosya/0 format değişikliği**. Önceki tekil ezgi testi
kararsızlığı bu koşuda görülmedi. Build/cihaz/insan testi yapılmadı.

**Sınırlar:** Süreler (2/2/3 dk), 1/3/7/14 aralıkları ve yeni sınırları
geliştirici hipotezi; eğitimci onayı ve öğrenme pilotu (EDU-01, LAUNCH öncesi)
bekliyor. Bütçe seçimi kalıcı değil. Mikroders okuma, ezgi/tek ses (puansız)
modülleri plana girmez; yalnız ölçülen dokunma egzersizleri planlanır.

## 2026-10-13 21:30 TRT — DATA-03a, LEARN-04a, SHELL-04a (kod-yalnız eksikler)

Kullanıcı "tüm eksikleri tamamla" dedi; dış kapı gerektirmeyen işler yapıldı.
- **DATA-03a yerel taşıma:** `LocalDataExport` + Ayarlar → "Verilerini taşı".
  Ses içermeyen sürümlü JSON panoya; yapıştırılan belge önce tamamen doğrulanır,
  sonra mevcut geçmiş kurallarıyla eklenir (aynı deneme tekrar sayılmaz, çakışan
  korunur, kapasite aşılmaz). Upload/consent/signed URL kısmı backend'e bağlı, açık.
- **LEARN-04a beceri raporu:** `SkillReport` + beceri haritası rapor kartı:
  ölçülebilen/ölçülemeyen sayıları, durum dağılımı, tek hedef ve eylem. Yüzde yok;
  ölçülemeyen beceri "bilinmiyor", zayıf değil.
- **SHELL-04a tercih:** günlük plan bütçesi cihazda hatırlanır (bozuk → varsayılan).
  Ortak durum bileşenleri ve offline göstergesi (uygulama zaten tamamen offline) ayrı.

**Doğrulama:** `dart tool/quality_check.dart` exit 0: **596 test geçti (+22)**,
analyze temiz, **174 dosya/0 format değişikliği**. `flutter doctor`: Xcode artık
27.0; Android cmdline-tools eksik ve lisans durumu bilinmiyor (değişmedi).
Gerçek cihaz/pano/insan testi yapılmadı.

**iOS simulator build (21:40 TRT):** `flutter build ios --simulator --debug`
Xcode 27.0 ile de düştü: `debug_unpack_ios` "Flutter.framework does not contain
architectures arm64 x86_64" diyor, oysa `lipo -info` x86_64+arm64 gösteriyor.
Aynı Flutter 3.44.4 lipo uyumsuzluğu; kod kaynaklı değil. Çözüm Flutter
güncellemesi (kullanıcının global SDK'sını değiştirir → kullanıcı onayı gerekir).

**2026-10-13 22:10 TRT — Flutter güncellemesi (kullanıcı onayıyla):** Flutter
3.44.4 → **3.47.7** (Dart 3.13.5). `flutter build ios --simulator --debug`
Xcode 27.0 ile **başarılı** (Runner.app); lipo engeli kapandı. Upgrade iOS
minimum hedefini 13.0 → 15.0 yaptı, analysis_options build/android/ios'u
dışladı, pubspec.lock'ta yalnız SDK'ya bağlı test paketleri değişti. Quality
check yeni SDK'da exit 0: 596 test, analyze temiz, 174/0 format. Simulator'da
elle gezinti/gerçek cihaz/mikrofon testi yapılmadı. Android cmdline-tools/lisans
hâlâ eksik.

## 2026-10-13 devam — SHELL-04b ortak içerik durumları

Güncel git/docs/kod okundu: günlük plan/export/rapor zaten diğer oturumda
uygulanmıştı; tekrar edilmedi. Devralınan dirty release/channel/privacy/error-
log/manifest/SDK işleri korunarak bağımsız common state işi seçildi.
Yeni ContentStatusPanel loading/empty/error, explicit retry/no auto reset;
History/chord consumer ve history LocalOnlyNotice (connectivity/sync değil).
Corrupt dosya açıklaması ve store davranışı aynı, skor/data mutation yok.

**Doğrulama:** Son ortak runner exit 0 **609 test geçti**, analyze temiz
(3.1 sn), **181 dosya/0 format değişikliği**. Bizim paket 6 yeni widget test,
toplam ayrıca devralınan app-channel/error-log testlerini içeriyor. Loading/
empty/manual retry/corrupt-recovery/pending/narrow-a11y matrix. İlk analyze
test brace lint düzeltildi. İlk full+targeted aralık ve algı history UI testleri
yeni local notice nedeniyle sonuç kartı viewport altına kaydığı için başarısızdı;
iki testi scrollUntilVisible ile gerçek akışa uydurduk, sonuç assertions korunur.
Son full suite geçti. Bu testlerde skor/ölçüm veya tolerans değiştirilmedi.

Roadmap/mimari/testing/handoff güncellendi. Bu tur build/gerçek mic/cihaz/insan/
eğitimci pilotu/API/ödeme/upload/commit/push/deploy yok. Önceki başarılı simulator
build ve kullanıcı onaylı SDK update kaydı korunur; bu tur tekrar yapılmadı.
SHELL-04 tam resume/tüm ekran migration değil; dış BENCH/VAD/CAL/EDU/mağaza/
backend kapıları açık. Agora read-only kontrolü temiz, kaynakları değiştirilmedi.

## 2026-10-14 00:13 TRT — SHELL-04c günlük plan hata kurtarma

Git/roadmap/log/testing/devir/mimari/kararlar ve DailyPlanScreen/tests okundu.
Dirty yayın/channel/privacy/error-log/platform işleri korundu. Günlük plan
loading/error/no-content/nothing-due ortak ContentStatusPanel'a taşındı;
explicit retry, bütçe korunur, pending stale plan görünmez, mounted reload guard.
Planner selection/mastery/retention/scorer davranışı değiştirilmedi.

3 yeni widget test: unavailable history→budget5→manual retry, pending/no
duplicate action/stale plan, dispose→late response. İlk full+targeted testte
budget switch esnasında immediate failed Future, yeni FutureBuilder frame'i
subscribe olmadan hata verdi. _loadForView immediate error observer (ignore)
ile aralık kapandı; original Future UI'ya verilerek gerçek hata görünür kaldı.
Empty/fake successful plan ile hata gizlenmedi, data reset veya tolerance
gevşetme yok. Observer teknik amaçlıdır, UI hata açıklaması korunur.

**Doğrulama:** Son ortak runner exit 0: **612 test geçti (+3)**, analyze
temiz (3.1 sn), **182 dosya/0 format değişikliği**. Eski günlük budget/retention/
persistence/narrow/a11y testleri de geçti. İlk failed test logu korunur; sorun
üretim UI async ownership düzeltmesiyle kapandı. Widget tests gerçek reader/
device/network/audio/pedagoji kabulü değildir.

Roadmap/testing/mimari/devir güncellendi. Agora read-only git kontrolü temiz,
kaynakları değiştirilmedi. Build/mic/insan/cihaz/eğitimci pilotu/API/upload/ödeme/
commit/push/deploy yok; önceki simulator/SDK onay kaydı korunur. SHELL-04 tam
session resume/tüm consumer kabulü değil; BENCH/VAD/CAL/EDU/mağaza/backend
gibi dış kapılar ve piano kayıtları açık. Otomatik takip tamamlandı sayılmadı.

## 2026-10-14 05:35 TRT — SHELL-04d beceri haritası hata kurtarma

Git/docs/kararlar ve mevcut skill-map/report/tests okundu. Dirty kullanıcı/
ajan release/channel/privacy/error-log/platform değişiklikleri korundu.
Skill-map shared loading/error panel + manual retry; history unavailable
null view state/Durum alınamadı, NOT domain MasteryState.notMeasured. Report/
focus hata sırasında gösterilmez; metin dersleri açık, history/mastery write
yok. Immediate Future error observer, original future UI failure korur;
mounted reload ve exercise dönüşünde güvenli refresh. Score/rubric aynı.

4 yeni widget: unavailable vs unattempted, explicit retry→report/empty,
draft/back no invented progress, pending/dispose no stale/late UI. İlk full/
targeted iki yeni testte assignment arrow closure setState'a Future döndürdü;
synchronous block closure ile düzeltildi, assertion/eşik gevşetilmedi.
**Son ortak runner exit 0: 616 full test geçti (+4), analyze temiz (5.2 sn),
183 dosya/0 format değişikliği.** Eski skill map/report/microlesson/narrow/a11y
testleri de geçti. Widget tests gerçek reader/device/voice/eğitim kabulü değil.

Roadmap/testing/mimari/devir güncellendi. Agora read-only git temiz, kaynakları
değiştirilmedi. Build/gerçek mic/cihaz/insan/eğitimci pilot/API/upload/ödeme/
commit/push/deploy yok; önceki simulator SDK kaydı korundu. SHELL-04 tüm
consumer/session resume değil; gerçek BENCH/VAD/CAL/EDU/piyano ve hesap/mağaza
kapıları açık. Otomatik takip tamamlandı sayılmadı.

## 2026-10-14 10:36 TRT — REL-06a hedef tuning metadatası

Git/docs/kararlar ve HUMAN_REVIEW/REL-06 açıkları ile mevcut protocol/piano
kodları okundu. Dış kapı gerektirmeyen daha öncelikli metadata tutarlılığı
seçildi; dirty kullanıcı/ajan yayın/platform/channel/privacy/error-log işi
korundu. Pure TargetNoteTuning scientific note→MIDI0–127/frequencyFor(A4)
ve validate, ExerciseProtocol constructor'da her note için uygulanır; JSON
reconstruction aynı invariant'e tabi. Wrong label/octave/A4 fail-closed;
enharmonic octave carry ve finite positive numeric checks. 0.005000001Hz
yalnız 2-decimal metadata rounding; öğrenci50cent/stability25cent/voice gate
değişmedi. Const legacy TargetNote/Exercise/scorer ve waveform pipeline aynı.
Schema1 alanları aynı, stricter validation ADR-025'e yazıldı.

**Doğrulama:** Son ortak runner exit 0: **626 full test geçti (+10)**,
analyze temiz (3.1 sn), **185 dosya/0 format değişikliği**. Canonical MIDI
range formula/aliases/octave carry/rounding, mismatch+retuned target, malformed
label/range/whitespace/nonfinite/overflow, JSON reconstruction, invalid tail,
400–480Hz piano target generator ve rhythm-only compatibility testli. İlk
analyze'daki iki braces info düzeltildi; strict match-end guard trailing newline
reddini explicit yaptı. Eşikler test sonuçlarıyla gevşetilmedi.

Bu target metadata QA, gerçek recording/audio/etiket/hak/clock/voice/device
kanıtı değil. REL-06 session/hint/tuning cohort ve gerçek ses benchmark kapıları
tamamlanmadı. Roadmap/testing/mimari/ADR/devir güncellendi. Build/mic/cihaz/
insan/eğitimci pilot/API/upload/ödeme/commit/push/deploy yok. Agora read-only
kontrolü temiz, kaynakları değiştirilmedi. Piano placeholders/success gate aynı;
önceki simulator/SDK kaydı korunur. Otomatik takip tamamlandı sayılmadı.

## 2026-10-14 11:55 TRT — REL-09 yayın hijyeni + OPS-01a yerel hata günlüğü

Kullanıcı "canlıya çıkış için geliştirme açıkları" sordu; dış kapısız işler
uygulandı ve RELEASE_READINESS.md yazıldı (iç beta / Core / ücretli yayın
açıkları, tür: kod/karar/dış). Bu oturum yeniden başlarken otomatik ajanın
SHELL-04b/c/d ve REL-06a işleri ağaçta bulundu, korundu.
- **REL-09:** `lib/app/app_channel.dart` (`--dart-define=RESONIA_CHANNEL=dev|beta`,
  bilinmeyen değer hata); beta'da ses laboratuvarı, simülasyon ve piyano
  placeholder gizli; Ayarlar → Hakkında kanal. Android label/iOS CFBundleName
  "Resonia"; release imzalama `android/key.properties` (yoksa uyarı + debug,
  mağazaya yüklenemez); keystore dosyaları gitignore. iOS
  `PrivacyInfo.xcprivacy` (tracking yok, toplanan veri yok, FileTimestamp
  C617.1) Xcode projesine eklendi ve paket içinde doğrulandı. pubspec açıklaması.
- **OPS-01a:** `LocalErrorLog` (bellekte ≤50, mesaj metni tutulmaz; tür + ilk
  `package:resonia` konumu, dakika hassasiyeti) + `installGlobalErrorHandlers`
  (FlutterError/PlatformDispatcher; release'te sakin placeholder). Ayarlar →
  "Uygulama hataları" yalnız hata varsa; rapor panoya kopyalanır, gönderim yok.

**Doğrulama:** ortak runner exit 0: **626 test**, analyze temiz, 185/0 format
(otomatik ajanın paketleri dahil; bu paket 7 test ekledi: kanal 3, hata 4).
`flutter build ios --simulator --debug --dart-define=RESONIA_CHANNEL=beta`
başarılı, PrivacyInfo paket içinde, CFBundleName Resonia. `flutter build apk
--debug` başarılı (Gradle CMake 3.22.1 kurdu). Gerçek cihaz/emülatör çalıştırma,
release imzalı build, mağaza yüklemesi yapılmadı. Commit yok.

## 2026-10-14 — UI-01 A+C tasarımının uygulanması

Kullanıcı A+C yönünü seçti ve gerçekçi ses animasyonları istedi. Çalışma
`design/a-c` dalında ayrı worktree'de yapıldı (otomatik ajanla çakışmamak için).
- Tema ve bileşenler (ADR-026), alt sekmeli kabuk: Bugün (öneri kartı, günlük
  plan kartı, beceri yolu, seri rozeti), Pratik (modül kartları; geliştirici
  araçları yalnız dev kanalında), Gelişim (beceri haritası + C tarzı rapor),
  Profil (geçmiş, beceri haritası, ayarlar).
- Tiz/pes, derece ve ritim ekranları: ilerleme çubuğu, büyük cevap kartları,
  alttan açıklama paneli, C tarzı özet kutuları; seviye çipleri dinleme
  sırasında pasif kalır (sayfa zıplamaz).
- Ses görselleri gerçek veriye bağlı: dinlemede çalınan WAV'ın zarfı, çalma
  başı ve osiloskobu; kayıtta mikrofon seviyesine bağlı ses şeridi. Ritim
  dokunma alanında dokunuş halkası ve dokunsal geri bildirim (zaman ölçümü
  pointer-down zaman damgasından, değişmedi).
- Hedef seçimi yenilendi; Türkçe büyük harf hatasını önlemek için etiketler
  programla büyütülmüyor. iOS/Android ikon seti ve açılış ekranı renkleri.
- Simulator'da bulunan ve düzeltilen hatalar: kart gölgesinin içi gri
  doldurması, yol bağlantı noktalarının metnin üstünden geçmesi, BAŞLA
  balonunun bölüm başlığına binmesi, setState'e Future döndürülmesi.

**Doğrulama:** `dart tool/quality_check.dart` exit 0 (worktree): 639+ test,
analyze temiz, format 0 değişiklik. iOS simulator build ve elle gezinti
(açık/koyu). Gerçek cihaz, Android çalıştırma, ekran okuyucu ve kullanıcı
testi yapılmadı. Ölçüt/skor/tolerans değişmedi.

## 2026-10-15 — UX-02 sadeleştirme (rakip sistem incelemesi sonrası)

Kullanıcı ekranları karmaşık buldu. Duolingo Music, Simply Piano/Sing,
Yousician, EarMaster, ToneGym, Perfect Ear, Complete/Functional Ear Trainer,
Tenuto, MyEarTraining, Singing Carrots ve Apple HIG / Material 3 / NN/g
rehberleri üç araştırma ajanıyla incelendi (kaynaklar ikincil ağırlıklı;
uygulamalar elle denenmedi). Uygulanan ilkeler: ekran başına tek birincil
eylem, tek satırlık yönerge, ayarlar bir kademe derinde, uyarılar tek yerde.
- Bugün: üç başlatma noktası teke indi (Sıradaki kartı + dakika halkası +
  yol). Günlük plan kartı kaldırıldı; halka planı açar. Tüm taslak/ölçüm
  notları başlıktaki "Beta" sayfasında. Yol balonu kartın fiiliyle aynı.
- Ders modu (`LessonScaffold`): başlık çubuğu yok; kapat + ilerleme + sayaç.
  Seviye çipleri `LevelPicker` sayfasına taşındı; cevaplar ve geri bildirim
  ekranın altında (başparmak bölgesi), kısa ekranda kaydırılır.
- Pratik: iki sütunlu eşit yükseklikte kutucuklar, kısa başlıklar; kart başı
  rozetler kaldırıldı, "Söyle" grubunda tek "Puan yok" rozeti.
- Gelişim: kısa giriş, kart başına başlık+durum, meta tek satır.
- Ana sayfa yüklemesi tercih dosyasını beklemez (yavaş IO'da takılma
  giderildi); dakika halkası büyük yazıda taşmaz.
Doğrulama: 639 test, analyze/format temiz; simulator'da elle gezinti.
Gerçek kullanıcı testi yapılmadı; kanıt yok sayılmalı, UXR-01 açık.

## 2026-10-14 15:39 TRT — REL-06b protokol JSON preflight

Git/docs/kararlar ve protocol kodu okundu; girişte ağaç temizdi (önceki kullanıcı/
ajan paketleri commit edilmişti). ExerciseProtocol.fromJson strict exact root/
tuning/event/target fields; integer schema1, enum-safe mode/presentation/order,
finite numeric, integer policy/bool flags. Both event counts≤256 before note
traversal; malformed shape FormatException safe fixed text, no value/source
echo. Existing constructor semantic ArgumentError/tuning/recall constraints
unchanged; valid JSON output same. No partial catalog/protocol delivered.

**Doğrulama:** İlk ortak runner exit 0, **636 full test geçti (+10)**;
analyze temiz (3.8 sn), **186 dosya/0 format değişikliği**. Round-trip/aids,
schema coercion, keys all depths, flags/int, enums/mode, numeric/type, budgets/
malformed prefix, late invalid+semantic rules, snapshot/no text echo tests.
Üretim öğrenci/rubrik eşikleri değişmedi; fixture/scorer compatibility geçti.

Roadmap/testing/mimari/devir güncellendi. JSON decoded-map boundary only:
raw text size/duplicate-key canonicalization, authenticity/rights/waveform
etiket veya actual voice/device/teaching doğrulaması değildir. REL-06 session
hint/metadata cohort ve dış acceptance kapıları açık. Build/mic/cihaz/insan/
pilot/API/upload/ödeme/commit/push/deploy yok. Agora git read-only temiz,
kaynakları değiştirilmedi. Önceki kullanıcı build kayıtları korunur; otomatik
takip tamamlandı sayılmadı.

## 2026-10-14 20:42 TRT — REL-06c ritim referans saatini güvenli bağla

RhythmImitationEvaluator daha önce finite pozitif ama çok küçük tempo veya
büyük beat değerinde round() hatası, çok büyük tempoda ms çakışması sonrası
analyzer hatası üretebiliyordu. Negatif ilk tap hizalamayla gizlenebiliyordu.
RhythmReferenceClock artık controller/evaluator ortak preflight; renderClickTrack
aynı 30000 ms sabitini kullanır. Referans taşması/çakışması puansız invalidInput;
controller renderer/player öncesinde playbackFailed ile idle'a döner.
Timestamps 0..9007199254740991 microseconds, kronolojik; replay kota kontrolü.
Eşit tap extra, ilk tap anchor, toleranslar/skor formülü değişmedi. Yeni cevap
süresi sınırı veya latency düzeltmesi yok. Mevcut dirty REL-06b işleri korundu.

Doğrulama: hedefli 32 test geçti; ortak runner exit 0, 646 full test (+10),
188 dosya/0 format değişikliği, analyze temiz. Fake/numeric tests only; build,
cihaz/mic, insan sesi, eğitimci/pilot, API, upload, ödeme, commit/push/deploy yok.
Agora read-only git status temiz; kaynakları değiştirilmedi. Dış kabul kapıları
açık; otomatik takip tamamlandı sayılmadı.

## 2026-10-15 02:06 TRT — REL-06d öğrenmede karşılaştırılabilir kanıt

Measured catalog ve RhythmNextStepPolicy filtreleri önceden yalnız ID/content/
source/analyzer eşliyordu; farklı mode/difficulty/scoring/skill sonuçları aynı
ilerleme zincirine girebiliyordu. Yeni immutable ResultCohort sekiz alanı eşler.
Üç measured adapter beklenen cohort'u bildirir; skill-map/report/today/daily
plan ortak filtre üzerinden korunur. Invalid aynı-cohort deneme retry içindir,
mastery sayılmaz; eski/farklı koşuldaki geçmiş dosyadan silinmez/yazılmaz.
Senkop policy test fixture'ı bound difficulty2/mode'u kullanacak şekilde düzeldi;
üretim tanımını veya skor rubriğini gevşetmedim. Önceki dirty paketler korundu.

12 yeni regresyon: üç gerçek outcome-codec yolu (sentetik referans + touch,
gerçek öğrenci kaydı değil), sekiz alanın tek tek izolasyonu, invalid/retry,
chronological mixed history ve exam→today/daily learning leakage. Hedefli
öğrenme katmanı 76 test geçti; ortak runner exit0, full658 (+12), analyze temiz,
format190/0. git diff --check temiz. Bu paket protocol fingerprint/tuning/hint
doğrulaması değildir; tam REL-06 session context ve dış acceptance kapıları açık.
Build/mic/cihaz/pilot/API/upload/ödeme/commit/push/deploy yapılmadı. Agora
kaynakları değiştirilmedi; otomatik takip tamamlandı sayılmadı.

## 2026-10-15 08:44 TRT — SHELL-04e ana ekran önerisi recovery

Home TodayCard geçmiş hatasında yalnız başka ekrana yönlendiriyordu; shared
ContentStatusPanel loading/error + manual retry eklendi. _loadForView eager
error observer orijinal Future'ı FutureBuilder'a verir: setState→next-frame
hata aralığı kapanır, UI hata durumunu göstermeye devam eder. _reload mounted;
exercise dönüşü aynı yol; goal/history değişiminde fresh Future. Pending yükte
eski öneri/aksiyon gizli. Boş geçmişe çevirme, auto retry, veri yazma/silme yok.

6 yeni fake-repository widget: retry/no writes/private error text, pending,
disposal late failure, repository swap, immediate failure on exercise return,
320px/1.8×. İlk full koşuda yeni narrow test offscreen retry nedeniyle düştü;
scroll layout pump/hitTestable eklendi. İkinci full test eski sürümü yürütürken
sonuç kartı lazy list viewport dışında kaldı; test header'a geri kaydırarak
sonucu assert eder. Assertion/eşik gevşetilmedi. Son hedefli6 geçti; son ortak
runner exit0: full664 (+6), analyze temiz (2.9sn), format191/0; diff check temiz.
Önceki dirty REL-06b/c/d korundu. Build/cihaz/mic/voice/pilot/API/upload/ödeme/
commit/push/deploy yok. Agora read-only status temiz, kaynakları değişmedi.
SHELL-04 tüm consumer/session resume ve dış acceptance kapıları açık;
otomatik takip tamamlandı sayılmadı.

## 2026-10-15 13:47 TRT — CORE-04c1 seçili ezgi tekrarı ses hazırlama

Yeni DiagnosticMelodyPractice orijinal immutable reference'e bağlı 1–5 ardışık
nota seçimi ve1–3 tekrar taşır; invalid range clamp/reorder edilmez. Renderer
600ms ton,200ms iç gap,1000ms tekrar sessizliği,400ms final tail ile yerel
mono PCM/WAV üretir; max5×3=13.8s/662400 samples48kHz. Raw Hz/oktav/sıra
aynı, tempo/transpozisyon/mix yok. renderDiagnosticMelody full-range single
repeat üzerinden aynı eski samples üretir. Hazırlama yalnız bellekte, player/
file/izin/mic/history/scorer bağlantısı yok; kullanıcı otomatik hata bölümü veya
başarı görmez. Sonraki c2 ayrı owned playback/stop/close/background ve UI işi.

İlk hedefli koşuda yeni testte inferred List<int>→List<double> compile hatası
vardı; typed literal düzeltildi. Hedefli16 geçti (8yeni+8backend). İlk runner
yalnız son test düzenlemesinin formatını işaretledi; format sonrası son runner
exit0: full672 (+8), analyze temiz3.0sn, format193/0. Generated tone/pitch/
rest/PCM codec testleri fiziksel ses, insan holdout veya öğretim pilotu değil.
Piyano dosyası/lisans taşınmadı; 2/3/4 placeholder aynı. Önceki dirty işler
korundu, Agora read-only status/diff temiz; kaynakları değişmedi. Build/device/
API/upload/ödeme/commit/push/deploy yok. CORE-04 ve dış acceptance bitmedi;
otomatik takip tamamlandı sayılmadı.

## 2026-10-15 — Birleştirme ve kalan işler listesi

Otomatik ajanın commit'siz paketleri 83cf533, A+C/UX-02 9bbf15b olarak
commit'lendi; 0875983 ile birleştirildi (home_screen'de SHELL-04e hata
kurtarma yeni Bugün sekmesine taşındı, sekmeler ilk ziyarette kuruluyor).
685 test, analyze/format temiz. Kalan işler CURRENT_ROADMAP'e tek liste
olarak eklendi. Push/deploy yok.

## 2026-10-15 18:45 TRT — UX-02b A+C ezgi ekranı migration

Devralırken git clean, 447c268/0875983 birleşimi ve yeni tek kalan-iş listesi
görüldü. Önceden planlanan CORE-04c2 yerine yeni UI önceliği izlendi; home/
tasarım dalı/diğer ekranlar yeniden yazılmadı. MelodySessionScreen ortak
LessonScaffold/ChunkyButton/StatusPill kullanır. Sentetik/puan yok ve mikrofon
durumu görünür; uzun privacy/8sn/yeniden kalibrasyon bilgisi açık yardımda.
Primary eylem ortam ölçümünden dinle-söyle'ye geçer; finish/cancel yalnız ilgili
phase'te. Controller/DSP/quality/provenance/history değişmedi.

LessonScaffold null progress diagnostic'lerde bar/percent üretmez; natural
scroll column büyük yazıda expanding help/result'ı taşır. Mevcut numeric
lessons aynı pinned/intrinsic layout'ta. apple-design readability/agency/
reduced-motion kontrolüyle mevcut bileşenler yeniden kullanıldı; animasyon
veya bağımlılık eklenmedi. İlk narrow test intrinsic-height taşmasını buldu,
diagnostic doğal scroll ile çözüldü. Yeni testte dark() çağrısı düzeltildi;
close testi asynchronous native/stream cleanup için gerçek-zone microtask'i
bekler, cleanup assertion korunur.

Hedefli12 (8mevcut+4yeni) ve son ortak runner exit0: full689 (+4), analyze
temiz6.7sn, format202/0; diff check temiz. Testler fake/sentetik, fiziksel
voice/device/UXR kabulü değil. CORE-04c2 hâlâ açık, kalan UI migration listesi
güncellendi. Agora read-only status temiz; kaynakları değişmedi. Commit/build/
API/upload/ödeme/push/deploy yok. Tüm dış kabul kapıları geçilmedi; otomatik
takip tamamlandı sayılmadı.

## 2026-10-15 23:45 TRT — UX-02c A+C mikroders okuyucu migration

Mevcut dirty UX-02b korunarak yeni kalan-UI listesi izlendi. MicroLessonScreen
null-progress LessonScaffold/StatusPill/ChunkyButton kullanır; objective,
algı/üretim ve no-mastery görünür; sürüm ve onay sınırı açılır Ders bilgisi'nde.
Beş faz/özgün instruction metinleri aynı; dört practice disabled, alt Geri dön
yalnız route'u kapatır. Player/mic/score/history/completion eklenmedi. apple-design
okunabilirlik/agency/dynamic-type ilkeleri mevcut bileşenlerle uygulandı.

İlk targeted koşularda uzun header320px/1.8× yatay taşma yaptı; kısa Taslak
etiketiyle düzeltildi. AppBar back yerine lesson_close kullanan test navigasyonu
güncellendi (reader+map recovery), disabled/no-write assertions korunur.
Hedefli10 (6mevcut+4yeni) geçti; son ortak runner exit0 full693 (+4), analyze
temiz5.5sn, format202/0; diff check temiz. Yeni testler metin/faz koruma,
metadata/no-unlock, alt dönüş/no mastery ve dark/reduced-motion büyük yazı.
Önceki ezgi migration testleri de full suite'te geçti. Gerçek VoiceOver/TalkBack,
cihaz, eğitimci içerik onayı ve öğretim etkisi doğrulanmadı. Agora read-only
status temiz; kaynakları değişmedi. Build/API/upload/ödeme/commit/push/deploy
yok. Kalan migration/CORE-04c2 ve dış kapılar açık; otomatik takip bitmedi.

## 2026-10-16 05:23 TRT — UX-02d A+C piyano placeholder migration

Mevcut dirty UX-02b/c korunarak kalan migration listesinden ChordPlaceholder
taşındı: null-progress LessonScaffold, Kapalı header, StatusPill, kısa no-audio/
mic/score notice, açılır prerecorded→birer birer response akışı. 2/3/4 kartlarda
altı neutral ChunkyButton onPressed:null; path/nota/rights uydurulmadı.
Katalog _loadForView eager observer aynı Future'ı UI'ya döndürür; loading
error/data'dan önce kontrol edilir, pending retry'da eski hata/düğme yok.
Mounted reload, disposal late failure gözlemi. Katalog schema/import ve
ürün kapıları değişmedi, player/capture/scorer yok.

apple-design readability/control-state/dynamic-type kontrolüyle mevcut
bileşenler kullanıldı; yeni motion/dependency yok. İlk targeted compile
ChunkyButton icon'a eski Icon widget'ını geçirmeyi yakaladı, IconData düzeldi.
Son hedefli10 (5mevcut+5yeni), full698 (+5), runner exit0; analyze temiz9.6sn,
format202/0, diff check temiz. Yeni testler closed shell/help/all disabled,
fast retry/noauto, pending/disposal failure, dark/reduced-motion320px1.8× ve
tap/label guideline, close/no reload. Fake/asset-metadata testleri gerçek
piyano/insan sesi/cihaz veya eğitimci kabulü değildir. Agora read-only status
temiz; kaynakları değişmedi. Build/API/upload/ödeme/commit/push/deploy yok.
Kalan UI, chord içerik/engine/device/EDU/yayın kapıları açık; takip bitmedi.

## 2026-10-16 10:24 TRT — UX-02e A+C yerel veri taşıma

DataTransferScreen null-progress LessonScaffold/StatusPill/ChunkyButton ve
live status'a taşındı. Busy guard export load+clipboard ve import confirmation+
write süresini kapsar; input/iki eylem kilitli. Yeni deneme eski ilgili status'u
temizler; confirmation cancel input/history'yi korur. Platform/MissingPlugin
pano hataları safe mesajdır, false success/private text yok. Export load
bittiğinde disposed ise clipboard yazılmaz. Önceden onaylanmış import leaving
sonrası repository'de bitebilir; cancellation/rollback garantisi verilmez.
LocalDataExport non-string exportedAt önce safe date error verir, cast crash
yok. Schema1, full validation, consent, profile/dedup/conflict/capacity değişmez.

apple-design agency/readability ile ortak UI kullanıldı. İlk targeted compile
Semantics const ve test import sırasını yakaladı; düzeltildi. Hedefli18 geçti
(6yeniwidget+1codec dahil); ilk runner yeni mock testin if braces lint'inde
durdu; düzeltme sonrası runner exit0 full705 (+7), analyze temiz4.4sn,
format202/0, diff check temiz. Pending/double action, pano failure/retry,
late dispose/no clipboard, consent cancel/no write, dark/reduced-motion320px
ve date types regressions. Mock clipboard/storage yalnız kod QA; gerçek
cihazlar arası veri/pano, voice/device/EDU/pilot/yayın kabulü değil. Önceki dirty
işler korundu; Agora read-only status temiz, kaynakları değiştirilmedi.
Build/API/upload/ödeme/commit/push/deploy yok; otomatik takip bitmedi.

## 2026-10-16 16:07 TRT — UX-02f A+C tek ses diagnostic oturumu

Önceki dirty UX-02b/c/d/e korunarak kalan migration listesi izlendi.
SingleToneSessionScreen null-progress LessonScaffold/StatusPill/ChunkyButton;
kısa sentetik/puansız C4 ve canlı phase/kalibrasyon görünür; uzun4sn/privacy
yönergesi açılır yardımda. Calibrate→listen/sing primary yönlendirme; aktif
fazda yeni attempt gizli, responding finish ve aktif cancel korunur. InputLevelMeter
yalnız calibrating/responding + InputLevelSource koşulunda. Yeni attempt
detail expansion'ı temizler. _Step eski görsel kartı kaldırıldı; controller,
quality/route/DSP/diagnostic/scorer toleransı değişmedi. Yeni verdict/puan/
history/mastery/progress yok.

apple-design agency/readability/dynamic-type ilkeleriyle mevcut kontroller
yeniden kullanıldı; yeni motion/dependency yok. İlk mevcut9 hedefli test geçti;
4 regression eklenince targeted13 geçti. Yeni testler noauto permission/help/
noprogress, contextual controls+capture meter+cancel, dark/reduced-motion320px
1.8× permission denial, lesson close pending permission late capture engeli.
Son ortak runner exit0 full709 (+4), analyze temiz6.9sn, format202/0,
diff check temiz. Testler fake/sentetik, fiziksel ses/route/cihaz/öğretim pilotu
kanıtı değildir. Agora read-only status temiz; kaynakları değişmedi. Build,
API/upload/ödeme/commit/push/deploy yok. Kalan UI/CORE-04c2 ve gerçek BENCH/
device/EDU/yayın kapıları açık; otomatik takip tamamlandı sayılmadı.

## 2026-10-16 21:07 TRT — UX-02g A+C günlük plan

Kalan UI migration listesine göre DailyPlanScreen null-progress LessonScaffold,
StatusPill/ChunkyButton'a taşındı. Kısa visible taslak uyarısı + plan_help;
5/12/15 budget selector, restore/save, gerçek valid round counts/free minutes
aynı. Done blok Bir tur daha neutral, pending primary; retention routing ve
exercise dönüşünde refresh/recovery korunur. DailyPlanner/cohort/mastery/
skor rubriği değiştirilmedi; view/close practice history yazmaz, readiness
percentage üretilmez. Shell navigation test AppBar back yerine lesson_close.

apple-design readability/agency/dynamic-type kontrolüyle mevcut bileşenler
yeniden kullanıldı, yeni motion/dependency yok. Mevcut10 plan/recovery testi
geçti; yeni4 ile targeted14 geçti. Yeni testler shell/help/no-mastery-write,
completed retention optional neutral action, dark/reduced-motion320px1.8×
budget15/help/action, close/budget5 preservation. Son runner exit0 full713
(+4), analyze temiz5.3sn, format202/0, diff check temiz. Fake touch/history
testleri gerçek cihaz/öğretim pilotu değildir. Önceki dirty işler korundu;
Agora read-only status temiz, kaynakları değişmedi. Build/API/upload/ödeme/
commit/push/deploy yok. Kalan UI/CORE-04c2 ve dış acceptance kapıları açık;
otomatik takip tamamlandı sayılmadı.

## 2026-10-17 02:18 TRT — UX-02h A+C çalışma geçmişi

Kalan UI listesine göre HistoryScreen kartları StatusPill/DataLabel ve neutral
ChunkyButton ile düzenlendi. Uzun kayıt listesi için lazy ListView/AppBar
korundu; LessonScaffold'a zorlanmadı. Karşılaştırma yardımı açılır, yerel veri
uyarısı ve açık silme onayı aynı. apple-design okunabilirlik/agency/büyük yazı
ilkeleriyle mevcut bileşenler kullanıldı; yeni hareket/dependency yok.

Sunumdaki iki güvenilirlik açığı kapatıldı: beceri artık çakışmasız record cohort
anahtarında; son3 sonuç createdAt sırasından seçilir, depo sırası yeniden
yazılmaz. Perception correct/total ve rhythm missed/extra tür/aralık kontrolü
olmadan trend üretilmez. Desteklenmeyen beceri eksik ritim alanlarından sahte
0→0→0 üretmez; kart detayı da null/bozuk sayaç göstermez. Fast retry Future
hatası erken gözlenir; dispose sonrası clear başlatılmaz. Skorer/rubrik ve
depo şeması aynı; yeni puan/mastery/readiness yok.

Yeni6 regresyon ile hedefli16 geçti: pitch≠rhythm, bozuk/eksik alanlar,
farklı beceri cohort'u, hızlı tekrar hata, dark/reduced-motion320px1.8× yardım/
cancel/geri dön ve kronolojik trend/depo sırası. İlk dar ekran testinde lazy
kartın scroll/layout beklemesi düzeltildi; son hedefli koşum temiz.
Testler yalnız fake depolarda; gerçek kullanıcı kaydı silinmedi. Son runner
exit0 full719 (+6), analyze temiz4.8sn, format202/0, diff check temiz.
Önceki dirty işler korundu; Agora read-only status temiz.
Build/API/upload/ödeme/commit/push/deploy yok. Kalan UI/CORE-04c2 ve dış
kabul kapıları açık; otomatik takip tamamlandı sayılmadı.

## 2026-10-17 13:10 TRT — UX-02i A+C ayarlar ve yerel işlem güvenliği

SettingsScreen aynı Scaffold/AppBar/lazy ListView üzerinde A+C kartları,
StatusPill ve neutral ChunkyButton kullanır. Başlıklar semantic header;
kısa görünür misafir/gizlilik/mikrofon bilgisi, açılır izin-kulaklık ve saklama
rehberleri. Startup cleanup uyarısı açılır alanın dışında görünür. Hedef seçme,
geçmiş/veri taşıma, misafir/abonelik yok ve kanal açıklamaları korundu. Profil
silme yalnız hedef profilini siler, geçmişi değil; hem rehberde hem onayda açık.
apple-design okunabilirlik/agency/büyük yazı ilkeleri mevcut bileşenlerin
kullanımına yön verdi; yeni animasyon/dependency/tema ayarı eklenmedi.

Stateful ekran onay dahil profil silmeyi tek işlemle sınırlar; pending sırada
hedef değiştirme/silme disabled, hata sonrası retry açık. Kopyalama da busy
guard kullanır, önce eski başarı temizlenir ve live status gösterilir. Flutter
OptionalMethodChannel Clipboard.setData eksik platformu sessiz kabul ettiği
için aynı kanal adı ve JSON codec ile required MethodChannel çağrısı yapıldı.
PlatformException/MissingPluginException sabit güvenli metin; rapor içeriği
önceki sanitized LocalErrorLog formatında. Platform yanıtı gerçek pano readback
veya fiziksel cihaz kabulü değildir. Kopya/silme başlamışsa ekranı terk etme
işlemi geri almaz; geç tamamlanmada mounted kontrolü UI erişimini engeller.

Yeni7 widget + mevcut17 shell/error-log testleri hedefli24 geçti. Rehberlerin
salt okunur olması, hata/success/retry, eksik platform, pending double-copy/
dispose, onay/pending delete/failure retry/cancel, route'lar ve dark/reduced-
motion320px1.8× doğrulandı. İlk derlemedeki Semantics const ve kanal testindeki
codec/optional davranışı düzeltildi; son hedefli koşum temiz. Testler fake
depo/platform; gerçek kullanıcı verisi silinmedi. Son runner exit0 full726
(+7), analyze temiz4.5sn, format203/0, diff check temiz. Önceki dirty işler korundu; Agora
read-only status temiz. Build/API/upload/ödeme/commit/push/deploy yok.
Sıradaki UI Ses laboratuvarı ve Tek ses sonuç örnekleri; CORE-04c2 ve gerçek
BENCH/device/EDU/yayın kapıları açık, otomatik takip bitmiş sayılmadı.

## 2026-10-18 19:10 TRT — UX-02j A+C ses laboratuvarı

17 Ekim 18:41 TRT heartbeat'i işlendi; çalışma zamanı clock ile 18 Ekim
olarak doğrulandı. AudioLabScreen null-progress LessonScaffold/StatusPill/
ChunkyButton'a taşındı. Görünür deneysel/puansız ve sentetik C4 açıklaması,
açılır kayıt/gizlilik rehberi; kayıt kalitesi ve deneysel frekans kanıtı ayrı
kartlarda. DataLabel gerçek kayıt metadata'sını gösterir. Active fazlarda
başlat/referans/kalibrasyon gizli; kayıt bitir ve iptal korunur. InputLevelMeter
yalnız recording/calibrating + InputLevelSource, nota/puan anlamı yüklenmez.
Kalibrasyonun mevcut geçici kaydı sildiği, yeni kaydın eskisini değiştirdiği
açık; mikrofon hem kayıt hem ortam ölçümüyle açılır bilgisi düzeltildi.

apple-design okunabilirlik/agency/büyük yazı ilkeleri mevcut bileşenleri
yönlendirdi, yeni animasyon/dependency yok. A11y kılavuzu mercan record tone
üzerinde 3.95 kontrast buldu; yalnız bu ekranın başlat/bitir düğmeleri primary
tona alındı, kontrast kontrolü geçti. Controller/backend/worker, noise/quality/
route/rubrik, iptal epoch ve kalibrasyon politikası aynı. Yeni puan/nota
kararı/history/mastery yok; gerçek cihaz/insan sesi doğrulaması yapılmadı.

Yeni5 + mevcut12 hedefli17 geçti: noauto/help/noprogress, phase/meter/discard,
close sırasında pending izin→late capture yok, dark/reduced-motion320px1.8×
izin reddi→mikrofonsuz referans ve explicit silme→geç worker hatası nötr.
Close testinde asenkron shutdown kuyruğu bir event-loop turu bekletildi.
Testler fake backend/sentetik kaynak, gerçek kullanıcı verisi silinmedi.
Son kalite runner exit0 full731 (+5), analyze temiz7.8sn, format203/0,
diff check temiz. Önceki dirty işler korundu; Agora read-only
status temiz. Build/API/upload/ödeme/commit/push/deploy yok. Kalan UI Tek ses
sonuç örnekleri; ardından CORE-04c2. BENCH/device/EDU/yayın kapıları açık;
otomatik takip tamamlandı sayılmadı.

## 2026-10-18 19:13 TRT — UX-02k A+C tek ses sonuç örnekleri

SingleToneExerciseScreen null-progress LessonScaffold/StatusPill/ChunkyButton
ve DataLabel kullanır. Örnek hedef/yönerge ve sonuçlar açıkça simülasyon;
mikrofon kapalı, kişisel başarı/geçmiş/gelişim değildir. Açılır rehber ses
çalınmadığını/kayıt alınmadığını ve gerçek oturumun ayrı olduğunu açıklar.
Doğru Söyle düğmesi Doğru ses örneği oldu; puanlar örnek etiketiyle kalır.
Invalid metni örnek puanlanmadı, nötr notMeasured; yanlış oktav wrongOctave,
başarı correct ve diğer uyarılar nearMiss tema token'ları. Sabit green/amber
ve renkli zemin kaldırıldı; iki temada kılavuz kontrastı doğrulandı.

_runScenario single-flight guard eski sonucu/hata durumunu temizler; await
sonrası mounted kontrolü, sabit nötr hata ve finally unlock sağlar. Geç hata
UI'ya erişmez; tekrar deneme mümkündür. Skorer/tolerans/senaryo verisi aynı,
gerçek oturum/capture/quality/worker/depo değişmez. apple-design okunabilirlik/
agency/büyük yazı ilkeleri mevcut A+C bileşenlerine yön verdi; yeni hareket
veya dependency yok. Mock test başarısı insan sesi benchmark'ı değildir.

Yeni5 + mevcut19 hedefli24 geçti: noauto/help/noprogress, duplicate pending/
eski success→error→retry, pending close/late error, tüm7 senaryo dark/reduced-
motion320px1.8×, iki temada success/octave/invalid için tap/label/contrast.
Eski noisy/silence testleri büyük düğmelere scroll eder; ilk Semantics const
ve test sonu handle temizliği düzeltildi. Son runner exit0 full736 (+5),
analyze temiz4.3sn, format203/0, diff check temiz. Agora read-only status
temiz, kaynakları değişmedi. Önceki
dirty işler korundu; build/cihaz/API/upload/ödeme/commit/push/deploy yok.
Adı listelenen ekran migration'ları tamamlandı; sırada CORE-04c2. Diğer UX
backlog'u, gerçek BENCH/device/EDU/yayın kapıları açık; otomatik takip bitmedi.

## 2026-10-19 10:12 TRT — CORE-04c2a seçili ezgi oynatma altyapısı

CORE-04c2 önce exclusive player alt paketine ayrıldı; UI c2b'ye kaldı.
DiagnosticMelodyPracticePlayer sadece play/stop/close sunar, capture/permission
API'si yok. MelodyPracticePlayback tek bound reference instance'ını kabul eder;
native mutation kuyruğu hatadan sonra da cleanup'ı çalıştırır. Idle/loading/
playing/stopping/failed/closed, single-flight, epoch ve completion wake ile
pending start/stop/close yarışları korunur. Stop completion callback'ini
beklemez; native start sürüyorsa onun ardından cleanup yapar. Queue başlamadan
iptal play'i atlar. Eski handle hataları gözlenir, geç callback sonuç yayınlamaz.
Cleanup hatası sticky fail-closed; yalnız close kaynağı bırakmayı deneyebilir.

SyntheticMelodyPracticePlayer c1 renderer WAV'ını immutable bytes olarak ayrı
ReferenceClipPlayer'a verir. Capture backend/player paylaşılmaz; existing
SyntheticMelodyBackend ve MelodySession davranışı değişmez. Completion
duyma/hafıza/başarı kanıtı veya attempt sayacı değildir. Skor/history/mastery,
API, kullanıcı kaydı veya yeni ses kaynağı yok. Sınırlı aralık/1–3 tekrar ve
orijinal frekans/sıra/tempo c1 sözleşmesinde. UI, background/focus handler ve
route ownership bağlantısı henüz yapılmadı; bu paket mikrofon oturumuyla
eşzamanlı kullanımın cihazda doğrulandığı iddiası değildir.

Yeni10 coordinator +2 adapter testi ve mevcut26 renderer/session/backend
regresyonu hedefli38 geçti. Noauto, foreign reference, duplicate, queued/pending
start stop, completion late error, playback failure/retry, cleanup fail-closed,
close idempotency ve exact excerpt WAV/immutable bytes testli. Testlerdeki
background senaryosu UI lifecycle olayı değil controller.stop çağrısıdır.
Son runner exit0 full748 (+12), analyze temiz11.3sn, format205/0, diff check
temiz. Önceki dirty işler korundu; Agora read-only status
temiz. Build/cihaz/API/upload/ödeme/commit/push/deploy yok. Sıradaki hazır iş
CORE-04c2b ekran/navigation/lifecycle ve büyük yazı testleri. Gerçek BENCH/
device/EDU/yayın kapıları açık; otomatik takip bitmiş sayılmadı.

## 2026-10-19 15:15 TRT — CORE-04c2b seçili ezgi ekranı ve güvenli devir

MelodyPracticeScreen null-progress A+C shell: başlangıç/bitiş dahil aralığı,
1–3 tekrar, orijinal sıra/Hz görünümü ve açık manual/sentetik/puansız metin.
Kayıt/izin/assessment/repository bağı yok, otomatik play yok. Playback sürerken
seçiciler kilitli; stop/retry ve yardım açık. apple-design okunabilirlik,
agency ve büyük yazı ilkeleri mevcut bileşenleri yönlendirdi. Header büyük
yazıda taşıdığı için kısa Puansız etiketi; dropdown'lar genişliğe uyarlanır.

MelodySessionScreen yalnız canStart ve yeni handoff guard ile geçiş açar.
Session.close tamamlanmadan factory/native child player oluşturulmaz; parent
route pushReplacement ile kaldırılır. Bu kasıtlıdır: dinlemeden dönüş home/
önceki sayfayadır, eski kayıt oturumu devam etmez; metin bunu açıklar. Close
hatası veya pending devirde eski başlat/back devre dışı; stale dispose hiçbir
yeni player/route oluşturmaz. Child route PopScope hem close hem sistem geri
için playback.close'u bekler. Pending native load sonrası close tamamlanana
kadar route bırakılmaz; cleanup hatasında yeniden başlat uyarısı/fail-closed.

WidgetsBinding lifecycle inactive/background durdurur, resume autoplay yapmaz.
Mobilde AudioSession interruption-begin, becomingNoisy ve devicesChanged
dinlenir; monitoring hazır olmadan play kapalıdır. Stream hatası monitoring'i
fail-closed kapatır. Test injection ayrı fake olay stream/player kullanır;
gerçek plugin/route/focus/cihaz doğrulaması değildir. C1/c2a renderer/queue,
mevcut ölçüm rubriği, referencePlays, skor/history/mastery değişmedi. Başarı/
hatalı bölge çıkarımı veya duyma/hafıza kanıtı üretilmez.

Yeni11 + mevcut17 hedefli28 geçti: explicit selection, noauto, locked controls,
lifecycle/focus/monitoring error, pending native start close/late error, system
back/failure lock, safe retry, dark/reduced-motion320px1.8×, parent close before
factory/replacement/failure/disposal ve iki tema a11y. Fake close kuyruğu event
loop bekletilerek test edilir. Son runner exit0 full759 (+11), analyze temiz
3.6sn, format207/0, diff check temiz. Önceki dirty işler
korundu; Agora read-only status temiz. Build/cihaz/API/upload/ödeme/commit/
push/deploy yok. c2 kod/ekran bağlantısı hazır, gerçek playback/device/EDU
ve ürün/yayın kabulü açık. Sıradaki onboarding günlük süre seçimi; otomatik
takip tamamlandı sayılmadı.

## 2026-10-20 — ONB-01 başlangıçta günlük süre seçimi

19 Ekim20:56 TRT heartbeat'i işlendi. GuestOnboardingScreen hedefi draft
tutar; sonra mevcut DailyBudget 5/12/15 seçeneklerini gösterir. Açık kaydet
önce preferences schema1'i, sonra chooseGoal profilini yazar. Süreyi
değiştirmeden devam bütçeyi yazmaz: eski tercih korunur, yoksa mevcut plan
default12. Settings hedef değişimi ve returning profile aynı; yeni şema,
hesap/izin/ses/skor/history/mastery yok. Geri dönüş draft süreyi korur;
yalnız görüntüleme/seçim repository'ye yazmaz.

İki dosya transaction değildir: budget-success/profile-failure halinde süre
kalır ve mesaj bunu açıklar; retry aynı bütçeyi resave etmez. Busy guard iki
continue/back/seçicileri kilitler. Budget await sonrası dispose olmuşsa
profile save başlatılmaz; başlamış dosya yazımı rollback sayılmaz. Hatalar
fixed/safe, skip de hedef kaydı için retry sunar. apple-design agency/
readability/büyük yazı ilkeleri mevcut A+C bileşenlerini yönlendirdi. Selected
AnswerOption fill opaque alphaBlend(theme surface) oldu; diğer state/layout
aynı, iki tema kontrast kılavuzu geçti. Yeni motion/dependency yok.

Yeni9 widget: üç bütçe save-before-goal, skip-preserve, budget failure→skip,
partial profile failure→retry/no-resave, pending double/dispose, system back,
app→gerçek günlük plan seçili5, dark/reduced-motion320px1.8× ve iki tema
a11y. Mevcut18 shell/a11y de doğrulandı; iki eski onboarding testi yeni
confirm/skip adımına uyarlandı, Settings testi aynı. İlk lazy-list testinde
scroll/tall viewport düzeltildi. Son runner exit0 full768 (+9), analyze
temiz3.7sn, format209/0, diff check temiz. Önceki dirty işler korundu;
Agora read-only status temiz. Build/cihaz/API/upload/ödeme/commit/push/deploy
yok. Sıradaki ana sayfa yükleme iskeleti. Gerçek BENCH/device/EDU/yayın
kapıları açık; otomatik takip tamamlandı sayılmadı.

## 2026-10-20 — HOME-01 ana sayfa yükleme ve eski veri koruması

19 Ekim22:59 UTC heartbeat. Home recommendation/path beklerken durağan
iskelet, tek live-region etiketi; dekoratif şekiller semantics dışında.
apple-design okunabilirlik/hareket azaltma ilkeleriyle mevcut tema tokenları
kullanıldı; shimmer, sahte yüzde/seri/süre/skor veya otomatik işlem yok.
FutureBuilder eski veriyi tutabildiğinden d yalnız done/no-error halinde
kullanılır: pending/error sırasında eski seri, beceri yolu ve öneri gizlenir.
Hata açık retry ile toparlanır; repository/planner/skor/yazma aynı.

Yeni4 widget testi: statik semantik/no-write/no-frame; exercise-return refresh
pending→error→retry; repository replacement; iki tema320px1.8× reduced-motion
ve dispose sonrası late error. Hedefli15 geçti. Tam runner exit0 full772
(+4), analyze temiz5.2sn, format209/0; diff check temiz. Önceki dirty işler
korundu. Agora mevcut dirty değişikliklerine dokunulmadı. Build/gerçek cihaz/
API/upload/ödeme/commit/push/deploy yok. Sonraki güvenli iş algı turunda cevap
karşılaştırması ve tekrar dinleme. Gerçek voice/BENCH/device/EDU/yayın
kapıları açık; otomatik takip tamamlandı sayılmadı.

## 2026-10-20 — REVIEW-01a algı sonuçlarında soru bazlı karşılaştırma

Kullanıcının devam talebiyle iki mevcut algı modülüne salt-okunur sekiz
soruluk cevap dökümü eklendi. AnswerComparisonCard başlangıçta kapalı;
bilinen sentetik örnek, seçilen dokunma cevabı ve doğru cevap gösterir.
Doğru/farklı seçim/cevap yok metinle ayrılır. Bu öğrencinin içsel ne duyduğu
veya söylediği hakkında çıkarım değildir; ses kaydı değildir. Ayrıntılar
yalnız mevcut oturumda; schema/controller/skor/retention/history aynı.
Yeni tur eylemi dökümün önünde tutuldu. Yeni ses/autoplay/dependency yok.

apple-design readability/agency/reduced-motion ilkeleri: tema tokenları,
isteğe bağlı disclosure, dar/büyük yazıda alt alta; genişte yan yana.
İlk testte LayoutBuilder intrinsic ölçümü engelledi; Wrap ile değiştirildi.
Shell'de bottom boş olduğunda IntrinsicHeight gerekmiyordu ve açılır içerikte
overflow üretiyordu: bu durumda doğal scroll layout kullanılıyor. Bottom
eylemli soru düzeni ve diagnostic sözleşmesi korundu. Beş yeni widget testi
ve genişletilen iki gerçek ekran akışı hedefli7 geçti; açma/kapama player
çağrısı veya history değişimi üretmiyor. Full runner exit0:777 (+5), analyze
temiz3.5sn, format211/0; diff check temiz. Kod/widget kanıtı, cihaz QA değil.
Önceki dirty işler korundu; Agora kaynaklarına dokunulmadı. Build/cihaz/API/
upload/ödeme/commit/push/deploy yok. REVIEW-01b karşılaştırmalı ses için pending-
load/stop/close/lifecycle güvenceleri sıradaki iş; ana madde açık. Gerçek
voice/BENCH/device/EDU/yayın kapıları açık; tüm geliştirme bitti denmedi.

## 2026-10-20 — GROW-01a, ticari üç referans ve plan eşlemesi

Kullanıcı ticari başarılı üç uygulamanın öne çıkan özelliklerini istedi.
Simply Piano/Simply, Yousician ve Duolingo Music resmî ürün/yardım sayfaları
araştırıldı. Finansal kanıt kapsamı ayrıldı: Simply2020 tarihsel şirket geliri
ikincil haber, Yousician2025 şirket ciro/faaliyet kârı finansal sağlayıcı,
Duolingo2025 SEC toplam gelir/ücretli abone. Bunlar app/modül gelir sıralaması
veya hangi özelliğin daha çok para kazandırdığının kanıtı değil. Kaynak/tarih,
hipotez ve kabul kapıları COMMERCIAL_BENCHMARK_2026-10.md'de. F27/F28 eklendi;
diğer bulgular mevcut backlog işlerine bağlandı, yinelenen modül açılmadı.

Kod: HomeData son7 yerel takvim gününü valid/current-catalog cohort'lardan
üretir; aynı gün tek, düşük doğru da çalışma. Future timestamp (bugünün ilerisi
dahil), invalid/mock/synthetic/unverified/eski/unknown cohort dışarıda. Immutable
gün listesi; RecentPracticeCard tarih+durum metni, tema/Wrap/büyük yazı,
animasyon yok; d yalnız başarılı read'de gösterilir. apple-design readability/
reduced-motion ilkeleri kullanıldı. Veri sayacı aktivite, öğrenme başarısı değil;
streak/planner/scorer/storage/izin/telemetry yok veya aynı.

Yeni4 veri testi +2 iki tema320px1.8× reduced-motion widget; pending regression
genişletildi. İlk invalid fixture puan taşıdığı için sözleşme reddetti; scores
notMeasured yapılarak fixture düzeltildi (ürün guard gevşetilmedi). Full runner
exit0:783 (+6), analyze clean12.8sn, format213/0, diff check clean. Fake/local
kanıt, cihaz/öğrenme/gelir kabulü değil. Agora değiştirilmedi, önceki dirty
işler korundu; build/API/ödeme/upload/commit/push/deploy yok. REVIEW-01b sıradaki
ses işi; GROW-01b hedef/bildirim ve F28 aile işi açık. Tüm ürün bitti denmedi.

## 2026-10-20 — REVIEW-01b karşılaştırmalı sonuç sesi

İki algı sonucu kartında kullanıcı başlatmalı dinle/durdur eklendi; autoplay
yok. Ortak ReviewPlaybackCoordinator stop→load→play kuyruğu, stale pending
başlatmayı geçersiz kılma, son istek kazanır, hata sonrası yeniden deneme ve
close sırasını yönetiyor. Aralık ekranı referans ile dokunarak seçilen dereceyi,
tiz/pes ekranı referans çiftini sentetik üreticiden çalıyor. Review yalnız
bitmiş immutable outcome'u okuyor; skor, plays/retention, history ve mastery
yazmıyor. Arka plan sesi durdurup sonucu koruyor. Route, player close bitmeden
çıkmıyor; close hatası fail-closed açıklamayla ekranda kalıyor.

apple-design kullanıcı iradesi/okunabilirlik ilkeleri: açık eylem, etkin ses
üzerinde Durdur, başka örneğe kesilebilir geçiş, metin durumları; yeni dekoratif
animasyon yok. Yeni4 coordinator +2 route-gate testi; controller ve iki ekran
akışı genişletildi. Hedefli24 ve full791 (+8) geçti; analyze temiz3.2sn,
format216/0, diff check temiz. Fake/sentetik kanıt; gerçek hoparlör/audio-focus,
fiziksel cihaz, VoiceOver/TalkBack ve eğitimci kabulü değil. Agora değişmedi;
build/API/upload/ödeme/commit/push/deploy yok. Sıradaki güvenli iş GROW-01b;
bildirim izni/plugin/cihaz kapıları ve tüm yayın kapıları açık.

## 2026-10-20 — GROW-01b gönüllü son 7 gün hedefi

Ana sayfadaki son7 gün kartına hedef yok veya 2/3/4/5 çalışma günü seçimi
eklendi. İlerleme GROW-01a'nın aynı geçerli/desteklenen cohort günlerinden gelir;
düşük doğru çalışmadır, demo/invalid/future/unknown değildir. Metin hedefin seri,
beceri puanı veya sınav sonucu olmadığını, ceza olmadığını ve her an kapatılıp
değiştirilebildiğini açıklar. Save single-flight; hata önceki hedefi korur ve
özel hata ayrıntısı göstermez.

Yerel tercih schema v2 günlük süre + nullable hedef taşır; strict v1 günlük
süre migration'ı var. Günlük süre/hedef bağımsız ve eşzamanlı kayıtlarda
serialized read-modify-write ile birbirini ezmez. Yeni2 storage +2 widget testi;
hedefli24 ve full795 (+4) geçti, analyze temiz2.9sn, format217/0, diff temiz.
Bildirim/izin/plugin/network/hesap/telemetry/ödül/ödeme eklenmedi; native
hatırlatma ve cihaz QA açık. Agora değişmedi; build/commit/push/deploy yok.

## 2026-10-20 — RETRY-01a yanlışlara hedefli kısa tur

Tiz/pes ve hareketli-do sonuçlarına “Hataları hedefli çalış” eylemi eklendi.
Yalnız önceki tam turdaki yanlış maddeler, aynı frekans/tonik ve sırayla kısa
rehberli tura taşınır; normal dinle→cevap→anlık açıklama kullanılır. Kullanıcı
başlatır, yeni tam tur ayrıca kalır. Ekran Tekrar etiketi ve bunun geçmiş,
beceri/ustalık veya sınav sonucu olmadığını açıkça gösterir; kısa turda 7/8
ölçütü gibi anlamsız tam-tur metni gösterilmez.

Controller guided turda retention'ı kapatır ve history yazmaz. Domain round
`guided` işaretlidir; `toResult` StateError ile fail-closed, böylece ilerideki
bir caller bu turu kanıta çeviremez. Yeni2 controller testi; iki dar/büyük-yazı
ekran akışı genişletildi, pitch hedefli tur uçtan uca tamamlandı. Hedefli15,
full797 (+2), analyze/format ve diff temiz. Sentetik/fake kanıt; cihaz/EDU değil.
Agora değişmedi; build/commit/push/deploy yok. Sırada ritim/ezgi segment bağı.

## 2026-10-20 — RETRY-01b ritim hata kesiti

Ritim sonucunda erken/geç/eksik/fazla olay varsa “Zor bölümü çalış” eylemi
sunulur. İlk hata, özgün desendeki komşu referans vuruşlarıyla kısa kesite
dönüşür; fazla dokunuş bir sonraki beklenen vuruşa bağlanır. Yerel saat sıfıra
alınır, aralık ve sıra değişmez. Kesit “Hedefli tekrar” ve puansız olarak
gösterilir; tam desene dönüş açıktır. Guided sonuç history/next-step'e yazılmaz,
`toResult` da fail-closed reddeder. Yeni2 domain +1 controller testi, mevcut
320px/1.8× ekran yolu genişletildi. Full800, analyze/format/diff temiz.
Sentetik klik/fake player; fiziksel zamanlama, öğrenme ve EDU kanıtı değildir.
Ezgi segmenti açık; Agora değişmedi, commit/push/deploy yok.

## 2026-10-20 — REM-01a hatırlatma sözleşmesi

Günlük saat modeli ve uygulama katmanı izin/schedule/cancel portu eklendi.
Coordinator explicit opt-in dışında izin istemez, aynı anda tek işlem yürütür,
native schedule/cancel doğrulanmadan tercihi değiştirmez. Depolama yazımı native
işlemden sonra düşerse önceki planı yeniden kurmayı veya yeni planı iptal etmeyi
dener; hiçbir durumda sahte başarı dönmez. Tercih belgesi v3'e çıktı, exact v1
ve v2 migration korundu; bütçe/hedef/hatırlatma bağımsız ve seri yazılır.
Üretim fallback unavailable: plugin/izin/UI/alarm yok. Yeni7 coordinator +1
storage; full808, analyze temiz, format219/0, diff temiz. Agora değişmedi;
commit/push/deploy yok.

## 2026-10-21 — REM-01b hatırlatma ayarları kabuğu

Ayarlar ekranına çalışma hatırlatması kartı eklendi. Adapter varsa kullanıcı
saat seçip açıkça etkinleştirir, değiştirebilir veya kapatabilir; izin reddi,
pending ve hata durumları başarıdan ayrıdır. Üretimde REM-01a unavailable
adapter kullanıldığı için kart “Kullanılamıyor” der, izin istemez ve eylem
göstermez. Fake adapter ile enable/disable/denied ve koyu 320px/1.8× testlendi.
Yeni4; full812, analyze temiz, format221/0, diff temiz. Gerçek plugin/alarm/
izin/cihaz doğrulaması ve titreşim ayarı açık; Agora/commit/push/deploy yok.

## 2026-10-21 — HAPTIC-01 dokunuş geri bildirimi tercihi

Ayarlar ekranına varsayılan açık, yerel saklanan “Dokunuş geri bildirimi”
anahtarı eklendi. Tercih belgesi v4'e çıktı; exact v3 migration yeni alanı açık
başlatır. Ortak inherited notifier mevcut `HapticFeedback` kullanan genel
buton, cevap seçeneği, beceri yolu ve ritim dokunma yollarını kapatabilir.
Değişiklik önce diske yazılır, sonra uygulama geneline yayınlanır; yazma
hatasında önceki değer korunur ve hata görünür. Platform kanal testi kapalıyken
vibration çağrısı olmadığını, açıkken geri geldiğini doğrular. Yeni3; full815,
analyze temiz, format222/0, diff temiz. Bu fiziksel cihaz titreşim testi değildir;
native hatırlatma plugin/alarm/izin/teslimat kapısı açık. Agora/commit/push/
deploy yok.

## 2026-10-21 — REM-01c native günlük hatırlatma adapter'ı

REM-01a/b sözleşmesi gerçek Android/iOS yerel bildirim adapter'ına bağlandı.
`flutter_local_notifications` 22.3.2, `flutter_timezone` 5.1.1 ve `timezone`
0.11.2 sabitlendi. Başlatma izin istemez; yalnız kullanıcının “Saat seç ve aç”
eylemi Android 13+/iOS iznini ister. Cihaz IANA bölgesiyle bir sonraki yerel
saat hesaplanır ve günlük tekrar kurulur. Android exact-alarm izni istenmez;
`inexactAllowWhileIdle`, reboot receiver, desugaring ve tek beyaz durum ikonu
kullanılır. iOS bildirim merkezi delegate'i bağlıdır. Ret halinde kullanıcı
uygulamanın bildirim ayarlarını doğrudan açabilir. Coordinator'ın native işlem
sonrası persist/rollback sınırı değişmedi.

Yeni4 driver/zaman testi +1 coordinator recovery testi; ret widget akışı
ayarlar eylemiyle genişletildi. Full820, analyze temiz, format224/0, diff temiz.
Android debug APK 236,7 sn ve iOS simulator debug build 26,2 sn içinde geçti.
Simulator/build gerçek bildirim teslimatı değildir: fiziksel izin ekranı,
seçilen saatte teslimat, reboot/DST ve OEM pil kısıtı iOS/Android cihazda açık.
Push/sunucu/telemetry eklenmedi; Agora/commit/push/deploy yok.

## 2026-10-21 — SHELL-02 mikrofon izin kurtarma

Tek ses, kısa ezgi ve ses laboratuvarında gerçek izin reddi görüldüğünde ortak
“Mikrofon ayarlarını aç” kartı bağlandı. Kart ekran girişinde izin istemez veya
ayar açmaz; eylem kullanıcı dokunuşuyla çalışır, eşzamanlı ikinci çağrıyı
engeller ve platform false/exception sonucunu dürüst hata metnine çevirir.
Kayıt izni hâlâ mevcut record backend tarafından, yalnız kayıt/kalibrasyon
eyleminde istenir. Android pasif status okuması bütün kalıcı retleri güvenilir
ayıramadığı için ayar kurtarması yalnız gerçekleşmiş ret sonrasında sunulur.

MIT `permission_handler` 12.0.3 eklendi. 13.0.2 Android compileSdk37 istediği,
proje compileSdk36 ve AGP9.0.1 kullandığı için build ile uyumlu 12.0.3'e
sabitlendi; iOS SPM mikrofon anahtarını mevcut `Info.plist`ten algılar. Yeni4
widget testi; üç ekranın ret regresyonları genişletildi. Full824, analyze temiz,
format228/0; Android debug APK ve iOS simulator debug build başarılı. Fiziksel
izin diyaloğu, kalıcı ret, OS ayar açılışı ve uygulamaya dönüş test edilmedi.
Agora/commit/push/deploy yok; kirli çalışma ağacı korundu.

## 2026-10-22 — SHELL-03a dürüst başlangıç kontrolü

Yeni öğrencinin Bugün ekranına isteğe bağlı “Başlangıç kontrolü” kartı eklendi.
Akış yalnız mevcut deterministik/dokunma kanıtlı üç turu kullanır: 200 cent
tiz/pes, düzenli dörtlük puls ve ilk hareketli-do derece turu. Her tur mevcut
egzersiz ekranını ve yerel history kaydını kullanır; dönüşte durum yeniden
okunur. Geçersiz kanıt önce yeniden denenir, denenmemiş tur sonra gelir; üçü de
geçerliyse ilk zayıf tur pratik odağı olur. Güçlü tek tur mastery veya kalıcılık
sayılmaz.

Ses üretimi, ezgi, çok sesli duyma ve eğitimci gözlemi gerektiren tüm rota
becerileri “henüz ölçülemiyor” sayılır. Akış toplu yüzde, başlangıç seviyesi,
konservatuvar kabulü veya sınava hazır oluş üretmez. History hatasında eski
öneri gösterilmez; açık retry vardır. Yeni4 domain +3 ekran +1 home entegrasyon
testi; full832, analyze temiz, format233/0. Fiziksel cihaz/öğrenci testi ve
eğitimci seviye bantları yapılmadı. Agora/commit/push/deploy yok.

## 2026-10-22 — SHELL-04f güvenli çalışmaya dönüş

Bugün ekranı desteklenen güncel kohortlardan en son tamamlanmış yerel denemeyi
bulup “Son çalışmaya dön” kartında gösterir. Açık eylem aynı egzersizin yeni
turunu açar; yarım soru, player, ses veya mikrofon oturumu restore edilmez ve
otomatik başlatılmaz. Geçersiz güncel sonuç yeniden denenebilir; gelecek tarih,
eski içerik ve bilinmeyen analizör kanıtı hedef olamaz. Boş geçmişte kart yoktur.

Yeni4 domain +2 home entegrasyon testi; `dart tool/quality_check.dart` exit0:
full838, analyze temiz, format236/0. Native/audio bağımlılığı değişmediğinden
build tekrarlanmadı; fiziksel cihaz/offline acceptance açık. Agora/commit/push/
deploy yok; kirli kullanıcı/ajan ağacı korundu.

## 2026-10-22 — F06a hata sonrası isteğe bağlı kavram tekrarı

Tiz/pes ve ritim sonuçlarında hata varsa kullanıcı ilgili mevcut mikroders metin
taslağını açabilir. Eylem sonucu değiştirmez, otomatik ses/mikrofon başlatmaz ve
ders okuması history, skor, mastery veya sonraki adıma yazılmaz. Tiz/pes akışı
aynı kayıt nesnesini koruduğunu ve player çağrısı eklemediğini; ritim akışı da
ders girişinde playback olmadığını doğrular.

Mevcut iki widget akışı genişletildi; `dart tool/quality_check.dart` exit0:
full838, analyze temiz, format236/0. Bu F06'nın yalnız güvenli bağlantı alt
paketidir: metinler geliştirici taslağı, onaylı ses/eğitmen örneği ve öğretim
pilot ölçümü yok. Native/audio bağımlılığı değişmedi; build tekrarlanmadı.
Agora/commit/push/deploy yok.

## 2026-10-22 — F06b tonik/derece kavram tekrarı

Mevcut mikroders kataloğuna hareketli-do “Tonik ve derece” metin taslağı,
eksiksiz beş faz ve bilinçli boş örnek yuvalarıyla eklendi. Hatalı derece turu
isteğe bağlı olarak bu okuyucuyu açar. Aynı `ExerciseResult` ve player çağrı
sayısı korunur; okuma skor/mastery/history veya sonraki adım değildir.

Catalog ve strict codec regresyonlarıyla interval uçtan uca akışı geçti;
`dart tool/quality_check.dart` exit0: full838, analyze temiz, format236/0.
Metin eğitimci onaylı değildir; ses örnekleri, gerçek öğretim etkisi ve öğrenci
pilot kapıları açıktır. Native/audio bağımlılığı değişmedi, build tekrarlanmadı;
Agora/commit/push/deploy yok.

## 2026-10-22 — GROW-01c haftalık çalışma özeti

Gelişim ekranına seçili hedef rotası ve güncel ölçüm kohortlarıyla sınırlı,
yerel takvim günlerine göre hesaplanan haftalık çalışma özeti eklendi. Son yedi
gün; önceki yedi günle yalnız geçerli tur hacmi açısından karşılaştırılır.
Çalışılan gün, egzersiz bazlı geçerli tur ve tamamlanmamış ölçüm ayrı gösterilir;
gelecek tarihli, eski kohortlu veya bilinmeyen kanıt yok sayılır. Boş geçmişte
ilerleme uydurulmaz. Arayüz bunun beceri artışı, hazır oluş veya sınav başarısı
puanı olmadığını açıkça söyler.

Yeni5 domain +1 widget testi eklendi. `dart tool/quality_check.dart` exit0:
full844, analyze temiz, format238/0. Native/audio bağımlılığı değişmediğinden
build tekrarlanmadı. Gerçek cihaz, kullanıcı dili kabulü ve öğretim etkisi
doğrulaması açıktır. Agora/commit/push/deploy yok; kirli kullanıcı/ajan ağacı
korundu.

## 2026-10-23 — RETRY-01c deneysel ezgi aday bölümü

Puansız kısa ezgi oturumu, kalite kapısından geçen diagnostic frekans
segmentlerini mevcut sıralı pitch aligner ile referans frekanslarına bağladı.
İlk farklı referans için önceki bağlamı koruyan iki seslik sentetik dinleme
seçimi üretilir. Kullanıcı eylemiyle kayıt oturumu güvenle kapanır, ayrı player
açılır ve seçim iki tekrar olarak önceden doldurulur; otomatik oynatma yoktur.
Temiz veya yalnız ekstra aday içeren karşılaştırma hedef uydurmaz.

Bu akış skor, ExerciseResult, history, mastery, retention veya hafıza sonucu
üretmez. Segment/VAD ve insan sesi doğrulanmadığından arayüz “hata” yerine
“deneysel aday bölüm” der. Yeni2 suggestion +1 practice widget +1 uçtan uca
session→practice testi; mevcut session testi alignment sınırını da doğrular.
`dart tool/quality_check.dart` exit0: full848, analyze temiz, format238/0.
Native bağımlılık değişmedi; build tekrarlanmadı. Gerçek cihaz playback,
BENCH/VAD ve eğitimci kabulü açık. Agora/commit/push/deploy yok.

## 2026-10-23 — DATA-03b atomik toplu sonuç içe aktarma

`ResultHistoryRepository` ortak `recordAll` sözleşmesi kazandı. Bellek ve dosya
adapter'ları bütün giriş grubunu aynı attempt-id duplicate/conflict/kapasite
kurallarıyla önce planlar. Dosya adapter'ı kaydedilecek sonuçları tek
`JsonFileStore` temp+rename işlemiyle uygular; depolama yazımı başarısızsa eski
belge korunur ve batch'in kısmi öneki görünmez. Kapasiteye sığmayan öğeler yine
açık `storageFull` sayılır; sessiz silme yapılmaz.

Pano içe aktarma artık bu batch yolunu kullanır. UI depolama hatasında önceki
“eklenenler korunur” belirsizliği yerine bu gruptan hiçbir sonucun eklenmediğini
söyler. Yeni2 memory/file parametrik batch +1 file failure +1 widget failure
testi; mevcut import raporu regresyonu geçti. `dart tool/quality_check.dart`
exit0: full852, analyze temiz, format238/0. Ses/native bağımlılığı değişmedi,
build tekrarlanmadı. Gerçek cihaz panosu, hesap/outbox/backend/senkron ve consent
açıktır; Agora/commit/push/deploy yok.

## 2026-10-23 — SHELL-04g ana ekran ön plan yenilemesi

Today consumer'ı Flutter lifecycle gözlemcisine bağlandı. Yalnız
`paused`/`hidden`/`detached` sonrasındaki ilk `resumed` yerel geçmişi yeniden
okur; izin paneli gibi `inactive` kesintisi ve ardışık `resumed` olayları yeni
okuma üretmez. Yenileme beklerken önceki öneri ve beceri yolu gizlenir; hiçbir
egzersiz, player veya mikrofon otomatik başlatılmaz.

İki widget testi tek-yenileme/idempotency ile stale önerinin bekleme boyunca
gizlenmesini doğruladı. `dart tool/quality_check.dart` exit0: full854, analyze
temiz, format238/0. Native/audio bağımlılığı değişmedi; build tekrarlanmadı.
Fiziksel iOS/Android lifecycle/offline kabulü açıktır; commit/push/deploy yok.

## 2026-10-23 — SHELL-04h ortak yerel consumer yenilemesi

SHELL-04g lifecycle sınırı ortak `ForegroundRefreshState` tabanına taşındı ve
Today'e ek olarak günlük plan, beceri haritası ve çalışma geçmişine uygulandı.
Yardımcı yalnız gerçek arka plan işaretinden sonraki ilk `resumed` olayında
ekranın yerel read future'ını değiştirir; `inactive`, yinelenen `resumed`, rota,
yazma, player ve mikrofon davranışı üretmez. Her consumer kendi mevcut
fail-closed loading görünümünü kullanır; stale plan/rapor/geçmiş eyleme açık
kalmaz.

Plan, harita ve geçmiş için üç yeni widget regresyonu eklendi; Today'in iki
önceki lifecycle testi ortak tabanı doğrulamaya devam ediyor.
`dart tool/quality_check.dart` exit0: full857, analyze temiz, format239/0.
Native/audio bağımlılığı değişmedi; build tekrarlanmadı. Fiziksel cihaz ve
offline depolama kabulü açık; commit/push/deploy yok.

## 2026-10-24 — SHELL-04i bağımlılık değişimi güvenliği

Günlük plan, beceri haritası ve çalışma geçmişi `didUpdateWidget` sınırında
repository/hedef/tercih değişimini algılıyor. Yeni dependency verildiğinde eski
projection görünür tutulmadan mevcut fail-closed loading future'ı kurulur.
Plan tercih repository'si değişirse önceki cihaz bütçesi taşınmaz; varsayılan
değerden yeni repository tercihi yeniden okunur. Yazma, silme, rota veya medya
başlatma eklenmedi.

Üç widget testi, yüklemesi bekleyen yeni repository karşısında eski plan,
beceri raporu ve denemelerin görünmediğini doğruladı.
`dart tool/quality_check.dart` exit0: full860, analyze temiz, format239/0.
Native/audio bağımlılığı değişmedi; build tekrarlanmadı. Bu hesap/sync kanıtı
değildir; fiziksel cihaz/offline kabulü açık, commit/push/deploy yok.

## 2026-10-24 — DATA-03c taşınabilir çalışma tercihleri

Yerel pano export şeması v2 oldu. Günlük çalışma süresi ve gönüllü haftalık
hedef, strict `PortablePracticePreferences` alanıyla dışa/içe aktarılır; v1
belgeleri preferences olmadan okunmaya devam eder. Hatırlatma saati/bildirim
izni ve titreşim cihaz bağlamına ait olduğundan belgeye girmez. File preference
adapter'ı iki taşınabilir alanı tek atomik update ile uygular ve cihaz-özel
alanları korur.

Sonuç batch'i önce mevcut DATA-03b atomik sınırından geçer, ardından tercihler
ayrı store'a yazılır. İkinci yazım düşerse UI sonuçların işlendiğini ama
tercihlerin kaydedilemediğini açıkça söyler; tüm belge için sahte atomiklik
iddiası yoktur. Yeni1 codec/migration +1 file preservation +1 widget uçtan uca
testi; `dart tool/quality_check.dart` exit0: full863, analyze temiz,
format239/0. Ses/native bağımlılığı değişmedi, build tekrarlanmadı. Gerçek iki
cihaz pano, hesap/outbox/backend/sync açık; commit/push/deploy yok.

## 2026-10-25 — DATA-03d çalışan görünümde tercih yenilemesi

Başarılı taşınabilir tercih yazımı artık app-scope revision sinyali yayınlıyor.
Bugün consumer'ı günlük süre ve haftalık hedefi yeniden okuyor; Home widget'ı,
Navigator ve seçili alt sekme değiştirilmediği için kullanıcı bağlamı korunuyor.
Her okuma generation ile kapılı: import öncesi başlamış yavaş bir okuma yeni
değerleri sonradan ezemez. Başarısız tercih yazımı revision yayınlamaz.

Mevcut import testi callback'in tam bir kez çalıştığını doğruluyor; yeni widget
testi 5→15 dakika ve 2→4 gün değişimini, Pratik sekmesinin import revision'ında
seçili kalmasını kapsıyor. `dart tool/quality_check.dart` exit0: full864,
analyze temiz, format239/0. Native/audio bağımlılığı değişmedi, build
tekrarlanmadı. Gerçek iki cihaz pano, fiziksel lifecycle, hesap/backend/sync
açık; commit/push/deploy yok.

## 2026-10-25 — SHELL-04j Today tercih kaynağı değişimi

Today yalnız revision sayısını değil `PracticePreferencesRepository` kimliğini
de dependency olarak izliyor. AppServices altında store aynı revision ile
değiştirildiğinde günlük süre ve haftalık hedef yeni kaynaktan yeniden okunur.
Kaynak kaldırılırsa güvenli 12 dakika/null hedef varsayılanına döner. Her kaynak
değişimi generation artırdığı için eski store'un geç daily/weekly future'ları
yeni projection'ı değiştiremez.

Yeni widget testi eski store okumalarını bekletiyor, yeni store'u bağlıyor ve
15 dakika/4 gün görünümünü doğruladıktan sonra eski 5 dakika/2 gün sonuçlarını
tamamlayarak görünümün geri düşmediğini kanıtlıyor. `dart tool/quality_check.dart`
exit0: full865, analyze temiz, format239/0. Native/audio değişmedi; gerçek
cihaz/offline, hesap/sync kabulü açık; commit/push/deploy yok.

## 2026-10-25 — SHELL-04k bekleyen tercih yazımı izolasyonu

Haftalık hedef kaydı artık başladığı preference store ve load generation ile
bağlıdır. Store değiştiğinde eski pending göstergesi/hata temizlenir ve yeni
kaynak okunur. Eski save daha sonra başarıyla veya hatayla tamamlansa bile yeni
store'un seçimini, loading durumunu ya da hata metnini yayınlayamaz; depolar
arasında iptal/senkron taklidi yapılmaz.

Yeni adversarial widget testi eski store save'ini bekletip yeni store'un 4 gün
hedefini bağlar, ardından eski save'i kontrollü hatayla tamamlar; yeni seçim ve
nötr hata durumu korunur. Disk alanı sınırı nedeniyle yalnız üretilmiş Flutter
build/cache çıktıları `flutter clean` ile temizlendi ve kilitli bağımlılıklar
yeniden kuruldu; kaynak/kullanıcı dosyası silinmedi. `dart tool/quality_check.dart`
exit0: full866, analyze temiz, format239/0. Gerçek cihaz/offline ve hesap/sync
kabulü açık; commit/push/deploy yok.

## 2026-10-25 — SHELL-04l yeni tercih kaynağı bekleme sınırı

Today, `PracticePreferencesRepository` kimliği değiştiği anda önceki kaynağın
günlük bütçesini ve haftalık hedefini artık yeni kullanıcı/projection verisi
gibi göstermiyor. Yeni store okumaları tamamlanana kadar güvenli 12 dakika ve
hedefsiz yerel varsayılan kullanılıyor; aynı store içindeki revision yenilemesi
bu sıfırlamayı yapmadığı için import sırasında gereksiz titreşim oluşmuyor.

Yeni adversarial widget testi önce 5 dakika/2 gün değerlerini gösteriyor, sonra
okumaları bekleyen yeni store'u bağlayıp eski değerlerin hemen kaybolduğunu ve
yeni 15 dakika/4 gün tamamlandığında yayınlandığını kanıtlıyor. Geç eski okumalar
generation kapısında kalmaya devam ediyor. Hedefli 6 test ve sınırlı
paralellikle tam 867 test geçti; analyze temiz, format239/0. Varsayılan yüksek
paralellikteki ilk full-suite koşusu kaynak baskısı altında var olan zamanlama
testlerini düşürdü; `--concurrency=4` tam suite exit0 verdi. Gerçek
cihaz/offline ve hesap/sync kabulü açık; commit/push/deploy yok.

## 2026-10-26 — SHELL-04m tercih okuma hatası kabul matrisi

Yeni preference store bağlandıktan sonra alan okumalarının birbirinden bağımsız
ve fail-closed kaldığı adversarial widget testiyle sabitlendi. Eski store önce
5 dakika/2 gün gösteriyor; yeni store'da günlük bütçe 15 dakika olarak gelirken
haftalık hedef okuması kontrollü hata veriyor. UI 15 dakikayı yayınlıyor, eski
2 günlük hedefi geri getirmiyor, yeni bir hedef uydurmuyor ve async hatayı
widget katmanına sızdırmadan nötr “güvenli varsayılanlar kullanılıyor” uyarısı
gösteriyor. Uyarı yalnız güncel load generation'ından yayınlanabiliyor.

Hedefli 7 test ve sınırlı paralellikle tam 868 test geçti; analyze temiz,
format239/0. Audio/native bağımlılığı eklenmedi; mevcut fail-closed sözleşmenin
hata kolu görünür ve testli hale getirildi. Gerçek
cihaz/offline ve hesap/sync kabulü açık; commit/push/deploy yok.

## 2026-10-26 — SHELL-04n tercih okuma retry recovery

Today'deki güncel tercih okuma uyarısı artık açık “Tercihleri yeniden yükle”
eylemi sunuyor. Otomatik ağ/arka plan retry yapılmıyor. Kullanıcı eylemi bağlı
repository için yeni load generation başlatıyor; eski değerleri geri getirmiyor
ve başka store'a yazmıyor. Başarılı tekrar okumada yeni haftalık hedef görünür,
uyarı ve retry eylemi kalkar. Haftalık hedef save hatası aynı görünür hata
alanını kullanmaya devam eder ancak read-retry eylemi sunmaz.

Yeni widget testi ilk yeni-store hedef okumasını düşürüp retry eylemini
doğruluyor; ikinci okumada 4 günlük hedefin yayınlandığını ve uyarının
temizlendiğini kanıtlıyor. Hedefli 10 test ve sınırlı paralellikle tam 869 test
geçti; analyze temiz, format239/0. Audio/native bağımlılığı değişmedi. Gerçek
cihaz/offline ve hesap/sync kabulü açık; commit/push/deploy yok.

## 2026-10-26 — SHELL-04o tercih yükleme/yazma kapısı

Today preference okumaları artık ortak ve generation-bound bir pending durumu
taşıyor. Yeni repository veya açık retry iki bağımsız alan okumasını başlatıyor;
ikisi de tamamlanana kadar haftalık hedef chip'leri pasif ve “Haftalık hedef
yükleniyor…” durumu görünür. `_setWeeklyGoal` da UI dışı çağrı ihtimaline karşı
aynı kapıyı denetliyor. Okumalar başarı veya görünür hata ile sonuçlanınca kapı
açılıyor; eski generation tamamlamaları yeni görünümü değiştiremiyor.

Mevcut replacement-store testi pending durumda chip'in kapalı olduğunu ve yeni
15 dakika/4 gün değerleri geldikten sonra tekrar açıldığını doğrulayacak biçimde
güçlendirildi. Hedefli 10 ve tam 869 test geçti; analyze temiz, format239/0.
Audio/native bağımlılığı değişmedi. Gerçek cihaz/offline ve hesap/sync kabulü
açık; commit/push/deploy yok.

## 2026-10-26 — REL-08a sınırlı paralel ortak kalite kapısı

Önceki tam suite koşularında makinenin varsayılan yüksek paralelliği altında
var olan zamanlama testleri kaynak baskısıyla kararsızlaşabildiği için ortak
`dart tool/quality_check.dart` test adımı artık açıkça `--concurrency 4`
kullanıyor. CLI planı ve varsayılan argv testi bu sınırı doğruluyor; fetch,
build, upload, deploy veya hosted CI davranışı eklenmedi.

Hedefli runner testleri 10/10 geçti. Ardından ortak kalite komutu baştan sona
exit0 verdi: format239/0, analyze temiz, full869. Bu yalnız yerel kod kapısıdır;
gerçek cihaz, mikrofon/insan sesi, eğitimci pilotu ve mağaza kabulü açık.
Commit/push/deploy yok.

## 2026-10-26 — UI-01b iOS koyu ve renklendirilmiş ikon varyantları

Mevcut Resonia nota/dalga işareti değiştirilmeden ikon üreticisi iOS modern
tek-boyut asset catalog'una geçirildi. Varsayılan 1024 px kaynak opak; koyu
varyant Apple'ın sistem arka planı için saydam ve marka sarısı vurgulu;
renklendirilmiş varyant saydam gri tonlu işaret olarak üretiliyor. Artık
atanmayan eski iPhone/iPad boyut dosyaları kaldırıldı; Xcode bunları 1024 px
kaynaktan üretir. Silinen dosyalar üretilmiş eski varyantlardı, git geçmişinden
geri alınabilir.

Dört asset testi catalog slotlarını/dosyalarını, boyutları, varsayılan alfa,
koyu/tinted saydamlığını ve tinted gri ton sözleşmesini doğruluyor. Xcode 27
`actool` iPhone+iPad simulator catalog'unu uyarısız derledi. Ortak kalite
kapısı exit0: full873, analyze temiz, format240/0. Tam simulator build bilinen
Flutter `debug_unpack_ios` lipo yanlış-negatifiyle ikon derlemesinden önce
durdu; fiziksel iOS, sistem tint görünümü ve mağaza tasarım kabulü açık.
Commit/push/deploy yok.

## 2026-10-27 — CONS-01a incelenmiş piyano kayıt manifesti

Kullanıcının ileride ekleyeceği hazır 2/3/4 sesli gerçek piyano WAV'ları için
uygulama akışından bağımsız strict domain manifesti eklendi. Sözleşme exact
schema/kind/codec/source alanları; 2/3/4 ile eşleşen tek klasörlü portable yol;
aynı sayıda farklı ve alttan üste MIDI hedefi; SHA-256; mono/stereo, 8–48 kHz,
100 ms–10 sn metadata bütçesi; hak ve ayrı nota etiketi inceleme referansı
zorunlu tutuyor. Kimlik/yol/hash tekrarları ve bilinmeyen alan/tip coercion
reddediliyor. Liste ve nota hedefleri immutable snapshot.

10 yeni test round-trip, immutability, cardinality/range/order, traversal ve
yanlış klasör, hash/review alanları, audio bounds, duplicate, exact schema ve
bozuk tip/boş-aşırı manifest kollarını kapsıyor. Hedefli test ve analyze temiz.
Gerçek WAV, byte/header/hash adapter'ı, akort/nota/hak doğrulaması, player,
mikrofon, skor ve UI açılmadı; placeholder kapalı. Ortak kalite kapısı exit0:
full883, analyze temiz, format242/0. Commit/push/deploy yok.

## 2026-10-27 — CONS-01b salt-okunur piyano WAV loader

CONS-01a manifest girişlerini açıkça seçilmiş yerel kökten okuyan güvenli
adapter eklendi. Kök/yol tipi, ara ve final symlink, kök dışına kaçış, byte
bütçesi ve okuma boyunca uzunluk değişimi fail-closed. Hash eşleşmesinden sonra
bounded RIFF chunk parser yalnız PCM16 mono/stereo kabul ediyor; gerçek sample
rate, channel ve frame sayısı manifestle exact karşılaştırılıyor. Sonuç daha
sonraki player için defensive byte kopyası sunuyor, kendisi oynatma yapmıyor.

12 yeni test mono/stereo başarı, defensive copy, eksik kök/dosya, hash,
header metadata mismatch, bozuk RIFF/format/truncation, byte budget, symlink,
directory masquerade, sequential manifest failure ve özel path sızıntısını
kapsıyor. Hedefli12/full895 geçti; analyze temiz, format244/0. Tüm WAV'lar test
tarafından sentetik sıfır PCM olarak geçici klasörde üretildi; gerçek piyano,
nota/tını/hak, cihaz/player/UI/skor kanıtı değildir. Commit/push/deploy yok.

## 2026-10-27 — CONS-01c piyano referans oturum kapısı

Bir reviewed 2/3/4 ses kaydı ve loader'dan gelecek defensive WAV snapshot'ı
için `ChordReferenceSession` eklendi. Otomatik çalma yok; explicit referans
isteği native olarak tamamen bitip player stop ve bounded recall delay
tamamlanmadan sıralı öğrenci cevabı hazır olmaz. Duplicate play bastırılıyor;
stop, background ve route/focus kesintisi epoch'u iptal ederek geç completion'ı
etkisiz bırakıyor ve otomatik resume yapmıyor. Cleanup hatası fail-closed;
close stop/release sırasını tek kez serialize ediyor.

10 fake-player testi autoplay yokluğu ve phase kapısı, defensive byte, input
bounds, duplicate, queued-start cancel, route kesintisi, recall cancel,
retryable start error, cleanup fail-closed ve pending-start close yarışlarını
kapsıyor. Koordinatör mikrofon, capture, segment/alignment, skor, history veya
mastery sahibi değil; placeholder'a bağlanmadı. Gerçek piyano QA, production
player/UI ve CONS-02 açık. Ortak kalite kapısı exit0: full905, analyze temiz,
format246/0. Commit/push/deploy yok.

## 2026-10-27 — CONS-02a sıralı akor cevap diagnostic matcher

Reviewed 2/3/4 piyano kaydındaki MIDI+A4 hedeflerini mevcut target-independent
monofonik segment kanıtıyla exact low→high sırada karşılaştıran saf domain
adapter eklendi. Existing bounded sequence alignment eksik, fazla/mükerrer,
yanlış pitch ve yanlış oktavı koruyor; aynı mutlak hedef notaları farklı sırada
gözlenirse ayrıca `reorderedTargetCandidates` veriliyor. Segment zamanları
nominal sıraya çevrildiği için timing veya akustik onset iddiası yok.

10 sentetik frame testi 2/3/4 exact, reverse order, missing, extra/duplicate,
octave, no-response, invalid, discarded/provenance, A4 tuning ve tolerance
kapılarını kapsıyor. Sonuç yalnız `diagnosticCandidateMatch`; ExerciseResult,
skor/history/mastery/hafıza değildir. Production capture/UI, gerçek insan sesi,
VAD/BENCH, any-order ve cihaz QA açık. Ortak kalite kapısı exit0: full915,
analyze temiz, format248/0. Commit/push/deploy yok.

## 2026-10-28 — CONS-02b any-order akor set matcher

`ChordResponseMatcher` protokolün explicit `ResponseOrder` değerini taşır ve
`anyOrder` için immutable set özeti üretir. En fazla dört reviewed hedefte 2^N
state DP her adayı yalnız bir hedefe atayabilir; exact mutlak pitch öncelikli,
aynı pitch-class yanlış oktav ikinci kanıttır. Kalan hedef/adayı eksik/fazla
olarak bırakır; ilgisiz pitch keyfî substitution yapılmaz. Exact sıra alignment
ve reorder açıklaması her valid karşılaştırmada korunur.

6 ek test reverse any-order, unrelated missing+extra, wrong octave, duplicate,
iki komşu hedefte tek adayın yeniden kullanımını engelleme ve no-response set
sayımını kapsıyor; matcher suite16. Bu da yalnız diagnostic kanıttır; gerçek
capture, VAD/BENCH, skor/history/mastery ve cihaz QA açık. Ortak kalite kapısı
exit0: full921, analyze temiz, format248/0. Commit/push/deploy yok.

## 2026-10-28 — CONS-01d piyano replay ve recall sınav politikası

`ChordReferenceSession` artık `ExerciseMode.learning/recallExam`, completed
playback sayacı ve explicit replay kotası taşıyor. Sayaç yalnız native playback
callback'i başarıyla tamamlanınca artıyor; queued cancel, route/background veya
start failure kota tüketmiyor. Replay başladığında önceki response-ready durumu
kapanıyor; yeni playback+stop+recall tamamlanmadan geri açılmıyor. Learning
1–10 limit, recall exam tek dinleme ve gizli hedef. `PianoChordReference` aynı
recall invariant'ını protocol oluşmadan doğruluyor.

3 yeni session testiyle session suite13; session+reference hedefli20 geçti.
Sayaç duyma/öğrenme kanıtı, skor/history/mastery değil. Gerçek player/UI/event,
piyano QA ve cihaz lifecycle açık. Ortak kalite kapısı exit0: full924, analyze
temiz, format248/0. Commit/push/deploy yok.

## 2026-10-28 — CONS-01e loader→oturum composition sınırı

`ChordReferenceSessionComposer`, tek `LoadedChordRecording` içindeki reviewed
metadata ve defensive WAV snapshot'ını fresh `ReferenceClipPlayer` ile tek
`ChordReferenceSession`'a bağlar. Mode/recall/replay inputları player tahsisinden
önce ortak validation'dan geçer. Her create bağımsız player ister; başarıdan
sonra stop/close sahipliği session'dadır. Oluşturma autoplay, mikrofon, skor,
history/mastery veya placeholder availability başlatmaz.

5 test metadata+byte binding/autoplay yokluğu, recall tek dinleme+hedef gizleme,
invalid policy'de sıfır player tahsisi, factory failure ve iki session'ın ayrı
kaynak sahipliğini kapsıyor. Byte tokenları/fake player gerçek WAV, piyano veya
cihaz kanıtı değildir. Production player/UI/capture, gerçek kayıt QA ve
BENCH/VAD/route kapıları açık. Ortak kalite kapısı exit0: full929, analyze
temiz, format250/0. Commit/push/deploy yok.

## 2026-10-28 — CONS-02c referans→sıralı cevap capture kapısı

`ChordResponseCaptureSession`, reviewed referans playback'i ile öğrencinin tek
sürekli monofonik cevap kaydını aynı yaşam döngüsünde kapıladı. Mikrofon izni
ilk referanstan önce istenir; tam playback+stop+recall tamamlanmadan capture
başlamaz. Replay readiness'i geri kapatır. Stop sonrası metadata ve PCM exact
eşleşir; backend-owned kayıt silinip yalnız immutable ephemeral snapshot kalır.

10 fake test autoplay/auto-capture yokluğu, permission-first/denial, readiness,
snapshot+discard, replay, invalid metadata, interruption, pending start cancel,
cleanup fail-closed ve idempotent ownership'i kapsıyor. Worker/quality/matcher,
nota kararı, skor/history/mastery ve UI bağlanmadı. Mock PCM gerçek mikrofon,
insan sesi veya cihaz kanıtı değildir. Ortak kalite kapısı exit0: full939,
analyze temiz, format252/0. Commit/push/deploy yok.

## 2026-10-28 — CONS-02d kalite kapılı cevap diagnostic zinciri

`ChordResponseCapture` reviewed kayıt metadata'sı ve capture öncesi route
snapshot'ını taşıyor. Yeni `ChordResponseDiagnosticAnalyzer`, mevcut
`CaptureQualityAssessor` ile aynı route/sample-rate'e bağlı noise-floor
kalibrasyonunu zorunlu kılıyor. Yalnız usable kalite bounded worker →
target-independent segmenter → exact/any-order matcher zincirine giriyor.
Worker'ın sample metadata veya provenance kaynağını değiştirmesi fail-closed.

7 test missing/wrong-route calibration, exact ve reverse any-order sentetik
cevap, sessizlik, worker failure ve provenance promotion kollarını kapsıyor.
Mock/sentetik tonlar insan sesi, VAD, cihaz route'u veya öğrenme kanıtı değil;
candidate match skor/history/mastery/AI girdisi yapılmıyor. Ortak kalite kapısı
exit0: full946, analyze temiz, format254/0. Commit/push/deploy yok.

## 2026-10-29 — TRAINER-01 kulak eğitimi ikizi + Koro Atölyesi (yeni giriş noktası)

**Kullanıcı isteği:** Arkadaşın yaptığı kulak eğitimi uygulamasının ekran kaydı (7 dk) incelenip aynı özellik/sayfa/akışla ikizinin kurulması; tek sesli ve 2/3/4 sesli koro eğitimi için ayrı kategori (ses aralığı testi Resonia çekirdek perde tespitiyle, ritim/ezgi tekrarı, aksak ritim). iOS hedefli. Kullanıcı uyurken açık sorular için “en makul cevabı seç” yetkisi verdi.

### Uygulananlar (`lib/trainer/`)

- **Giriş:** `lib/main.dart` artık `TrainerApp`'i açar. Eski `ResoniaApp` ve tüm testleri dokunulmadan duruyor; koro ekranları eski modülleri yeniden kullanıyor.
- **Alan modeli:** `domain/music.dart` (12 perde, solfej/harf, 12 aralık + şarkı kancası, 9 akor, 11 dizi, 9 yürüyüş), `domain/trainers.dart` (5 eğitmen, `SoundFactory`: nota/aralık [çıkan/inen/karışık]/akor/dizi/yürüyüş [kök/çevrim], kulak sıfırlama kümesi), `domain/curriculum.dart` (videodaki yapı: giriş → dersler → kontrol noktaları → final; akor 26, dizi 25, aralık 42, nota 32, yürüyüş 17 düğüm — taslak, eğitimci onaysız).
- **Ses:** `audio/synth.dart` additive sentez (piyano/gitar/çello/klarnet/trompet/sinüs), 22.05 kHz mono PCM16, tepe 0.8; lisanslı/kayıtlı örnek yok. `audio/trainer_audio.dart` `JustAudioClipPlayer` üzerinden çalar; hata quiz'i kırmaz.
- **Quiz motoru:** `quiz/quiz.dart` (tanı / evet-hayır / “bunu bul” soru tipleri, tek öğeli havuzda tanı sorusu üretmez), `quiz/quiz_view.dart` (dinle → cevapla → yeşil/kırmızı çerçeve → “Kulağın sıfırlanıyor…”, süre sınırı, ilk deneme puanlanır, ipucu karşılaştırma kartı, “İpuçları gizlensin mi?”, çıkış onayı, isteğe bağlı piyano klavyesiyle cevap).
- **Öğren yolu:** `learn/path_screen.dart` (zaman çizelgesi, kilit/başla/yıldız/TEKRAR, kontrol noktasıyla test olup atlama), `learn/lesson_flow.dart` (giriş slaytları, kavram/duy [her notadan]/kanca kartları, hızlı kontrol, “Kilitlendi”, ders tamamlandı, pratik, sonuç), `learn/session_end.dart` (doğruluk halkası, oturum kartı, öğe kırılımı, XP, günlük seri kutlaması).
- **Pratik:** `practice/practice_setup.dart` eğitmen başına ayar (öğe seçimi, dizi ön ayarları, yön, kök/çevrim, oktav, süre sınırı, referans Do) cihazda hatırlanır.
- **Sekmeler:** Oyna (selamlama, seri, hafta şeridi, bugünün oturumu, kaldığın yerden devam, beceri ızgarası + Koro kartı, Öğren/Pratik alt sayfası), İstatistik (3 adımda açılır; 7 gün grafiği, eğitmen listesi, öğe ısı haritası, eğilim, en güçlü/çalışılmalı), Sıralama (haftalık XP ve seviye; sahte oyuncu listesi yok), Ayarlar (gösterim, transpozisyon, ses, klavye, ipuçları, bildirim 19:00, bilgi sayfaları, veriyi sil).
- **Onboarding (30 adım, adım kalıcı):** karşılama, 3 tanıtım, anket (enstrüman/seviye/hedef/deneyim/odak/engel/dakika/hedefler), 5 örnek deneme (ipucu ve “dert etme” sayfaları), plan oluşturma animasyonu, kişisel plan (en zayıf alan örnek cevaplardan), kayıt ekranı, ücretsiz beta ekranı, 6 adımlı kurulum (gösterim, ses tercihleri, seviye kontrolü → ilk kontrol noktası testleriyle atlama), bugünkü oturum.
- **Koro Atölyesi (`koro/`):** ses aralığı testi (`range_test.dart`: `PluginAudioLabBackend` + `IsolateRecordingPitchWorker`; kalite kapısı: periodik sinyal, periodicFrameRatio ≥ 0.35, dağılım ≤ 80 cent, aksi hâlde “ölçülemedi” — değer uydurulmaz; tiz ≤ pes ise sonuç kaydedilmez; olası parti yalnız taslak öneri), dinle-söyle / ezgi / ritim tekrarı (mevcut deneysel ekranlar), aksak ritim (5/8, 7/8×2, 9/8, 10/8 taslak desenleri mevcut ritim taklidi motorunda), “Kaç ses duyuyorsun?” 2/3/4 ses algı alıştırması, 2/3/4 sesli piyano tekrarı **kapalı** (kayıt bekleniyor).
- **Kalıcılık:** `state/trainer_store.dart` tek JSON (`ear_trainer`), seri yazma kuyruğu, bozuk alanlarda varsayılana dönüş, tümünü sil.

### Videodan bilinçli sapmalar

- Ad/marka Resonia kaldı (başka bir yayındaki uygulamanın adı/ikonu kopyalanmadı); arayüz Türkçe.
- Abonelik/ödeme ekranları yerine “Beta boyunca ücretsiz” ekranı: ödeme alınmaz, StoreKit yok (AGENTS: canlı ödeme ayrı yetki).
- Uydurma kullanıcı yorumu, “200k+” ve “4.8 yıldız” gibi doğrulanamayan iddialar konmadı; tanıtım grafikleri “gösterim amaçlı” etiketli.
- Apple/Google/e-posta girişi sunucu olmadığı için “yakında” sayfası açar; misafir olarak devam edilir. ATT (izleme) istemi yok.
- Ligler: sunucu yokken yalnız kendi haftalık XP'n ve seviye; başka oyuncu gösterilmez.

### Doğrulama

- Yeni testler: `test/trainer/trainer_domain_test.dart`, `trainer_store_test.dart`, `trainer_app_test.dart` (tam onboarding yürüyüşü, adım kalıcılığı, alt sayfa → yol/pratik, pratik quiz → sonuç → seri, giriş dersi, koro, sıfırlama; her adımda layout/build hatası testi düşürür). Tam paket: **978 geçti, 1 atlandı** (`screenshot_tour_test.dart` yalnız `--dart-define=TOUR_DIR=...` ile 43 ekranın PNG turunu üretir). `flutter analyze` temiz, format 0 değişiklik.
- iOS: `xcodebuild … -sdk iphonesimulator ARCHS=arm64 ONLY_ACTIVE_ARCH=YES` **BUILD SUCCEEDED**. `flutter build ios --simulator` bu makinede eski lipo kontrolüyle düşüyor: Homebrew Flutter yeniden **3.44.4** (log'daki 3.47.7 değil). Simülatör açılamadı: CoreSimulatorService `loadAllBundles` assert'iyle her boot'ta çöküyor, Simulator.app bulunamıyor, disk %98 dolu. Bu yüzden **simülatörde/cihazda elle gezinti, ses çıkışı ve mikrofonla ses aralığı ölçümü yapılmadı**; görsel kontrol gerçek fontlu widget render'ıyla yapıldı.

### Açık kalanlar

- Cihazda ses kalitesi/gecikme, mikrofon ses aralığı eşiklerinin insan sesiyle benchmark'ı, eğitimci içerik onayı (dersler, şarkı kancaları, aksak desenler), hesap/senkron, gerçek abonelik, canlı ligler.
- 2/3/4 sesli tekrar kullanıcı piyano kayıtları gelene kadar kapalı.

## 2026-10-29 — CONS-02e akor oturumu ortam kalibrasyonu

`ChordResponseCaptureSession` artık açık kullanıcı eylemiyle ortam sessizliği
kalibrasyonu yapıyor. Aynı serialized backend kuyruğunda önce eski kayıt
siliniyor; izin alınarak route snapshot'ı tutuluyor; 1.5–5 saniyelik capture
sonrası metadata/PCM exact eşleşmesi doğrulanıyor; native kayıt silindikten
sonra yalnız bellekte `NoiseFloorCalibration` üretiliyor. Gürültü/aktivite,
izin reddi, metadata uyumsuzluğu ve interruption skor değil tarafsız retry.
Başarılı kalibrasyon referans playback boyunca korunuyor; cancel,
interruption ve close ile siliniyor. Diagnostic analyzer route/rate/age'i yine
bağımsız doğruluyor.

6 yeni fake test eklendi. Tam paket 984 geçti, opt-in ekran turu 1 atlandı;
`flutter analyze` temiz, format temiz. Fake PCM/route gerçek mikrofon, oda,
piyano audibility, insan sesi, VAD veya öğretim kanıtı değildir. Placeholder
kapalı; gerçek kayıt QA, production UI/player ve cihaz benchmark kapıları açık.
Commit/push/deploy yapılmadı.

## 2026-10-29 — CONS-02f uçtan uca akor deneme coordinator'ı

Yeni `ChordResponseAttemptCoordinator`, tek reviewed akor denemesinin
kalibrasyon→referans→sıralı monofonik cevap→quality/worker/segment/matcher
akışını birleştiriyor. Ürün seviyesinde usable kalibrasyon olmadan referans veya
cevap açılamıyor. Stop yalnız tam immutable capture oluştuysa analize geçiyor.
Sessiz/güvensiz kalite `qualityRetry`, worker sorunu `analysisUnavailable`,
geçerli karşılaştırma `diagnosticAvailable`; hiçbiri otomatik skor/history/
mastery/AI yan etkisi üretmiyor. Capture identity+epoch sayesinde pending
worker sonucu cancel, replay, interruption veya close sonrasında yayımlanmıyor.
Coordinator session kaynaklarının idempotent kapanışını sahipleniyor.

7 yeni fake/sentetik test eklendi. Tam paket 991 geçti, opt-in ekran turu 1
atlandı; `flutter analyze`, format ve `git diff --check` temiz. Bunlar gerçek
mikrofon, piyano audibility, insan sesi, VAD, hafıza veya öğretim kanıtı değil.
Placeholder kapalı; gerçek kayıt QA, production player/UI/result copy ve cihaz
benchmark kapıları açık. Commit/push/deploy yapılmadı.

### 2026-10-29 sabah — simülatör onarımı ve cihaz doğrulaması (TRAINER-01b)

- **Ortam:** CoreSimulatorService çökmesi (`loadAllBundles` içinde plist okunamıyor) disk boş alanı 8,5 → 19 GB çıkınca kendiliğinden geçti; Xcode 27 kurulumu imza doğrulamasından geçti (Simulator.app yerine `DeviceHub.app`). Kullanıcı onayıyla Homebrew Flutter 3.44.4 → **3.47.8**; `flutter pub get` pubspec.lock'u güncelledi. `flutter run` iPhone 18 Pro (iOS 27) simülatöründe derlenip çalıştı; lipo engeli kapandı.
- **Simülatörde elle doğrulanan:** karşılama + ilk anket adımları, onboarding adımının cihazdaki JSON'a kalıcı yazılması, ana sayfa, eğitmen alt sayfası, pratik ayarı, aralık quiz'i (süre sayacı, dalga animasyonu ses çalarken hareket ediyor, ipucu karşılaştırma sayfası, çıkış onayı), Koro Atölyesi, ses aralığı testi: iOS mikrofon izni (Türkçe açıklama) → 3 sn kayıt → izolatta çekirdek analiz → kalite kapısı “Ölçülemedi — sonuç sayılmadı” (odada şarkı söyleyen yoktu; değer uydurulmadı). Sentezlenen klip cihazda 22,05 kHz mono PCM16, beklenen sürede (aralık 2,15 sn) üretiliyor ve oynatıcıya veriliyor.
- **Düzeltmeler:** (1) Çıkış onay penceresi açıkken soru süresi işliyordu → sayaç duraklıyor, “Devam et” ile kaldığı yerden sürüyor (regresyon testi eklendi). (2) InkSparkle dokunma efekti gradyan butonları pasif gibi soldururdu → InkRipple + beyaz/yumuşak splash.
- **Sınırlar:** Ses çıkışı kulakla dinlenmedi (oturum sesi duyamaz; yalnız dosya/oynatıcı yolu doğrulandı). Giriş seviyesi çubuğu kayıt sırasında hareket etmedi — sessiz oda mı, simülatörde amplitude akışı mı belirsiz; gerçek cihazda bakılmalı. Analiz aşaması simülatörde ~5–6 sn sürdü. Gerçek iPhone, insan sesiyle ses aralığı ölçümü ve onboarding'in tamamının cihazda elle gezilmesi yapılmadı (onboarding'in tamamı widget testiyle doğrulanıyor).
- **Doğrulama:** `dart tool/quality_check.dart` → format/analyze temiz, **992 test geçti, 1 atlandı**.

## 2026-10-29 — TRAINER-02 referans uygulamadan farklılaşma (ADR-033)

**Kullanıcı isteği:** Kopya ifadelerini değiştirmek, tasarımı ve özellikleri farklılaştırmak (mağaza/kopya riski).

**Kod:**
- `ui/kit.dart`: renk token'ları anlamsal adlara geçti (`TC.primary`, `koro`, `sun`, `coral`, `teal`, `magenta`, `amber`, `sky`); Resonia indigo paleti, lavanta zemin, yeni beceri ikonları; `BigButton` alt kenarlı basılan buton; `AppCard` gölge yerine ince çizgi.
- `home/home_shell.dart`: sekmeler Bugün / Koro / İlerleme / Ayarlar; yeni Bugün sayfası (tarih başlığı, güneş seri çipi, parti çipi, haftalık çubuk, iki adımlı "Günün planı" = kulak dersi + koro adımı, ilerleme çubuklu beceri listesi); `showVoicePartSheet`.
- `onboarding/onboarding_flow.dart`: 8 adımlı yeni akış; `samples.dart` ve `level_check.dart` kaldırıldı. Adım kalıcılığı korunuyor.
- `stats/stats_tab.dart`: İlerleme sekmesi; kilit kaldırıldı; koro temalı seviye kartı (Dinleyici → Maestro, yalnız yerel XP). `stats/ranks_tab.dart` silindi; store'da `leagueJoined` yerine `voicePart`.
- `domain/music.dart`: `VoicePart` (SATB aralıkları, `fit(Register)`); `QuizConfig.forNode(voice:)`; dersler seçilen partinin aralığında çalar. Ses aralığı sonucu "X partisinde çalış" ile kaydedilebilir; Ayarlar'da Koro grubu (Partim, Ses aralığım).
- `koro/koro_hub.dart`: sekme modu (`asTab`).
- Belirgin çeviri ifadeler yeniden yazıldı (ör. "Kilitlendi" → "Yerine oturdu", "Harika kulak!" → "Tam isabet!", "N günlük seri!" → "N gün üst üste!").

**Test:** onboarding, sekme, ayarlar testleri yeni akışa göre güncellendi; parti→register ve parti kalıcılığı testleri eklendi; ekran turu yeniden üretildi ve ana ekranlar gözle incelendi. `dart tool/quality_check.dart`: format+analyze temiz, 993 test geçti, 1 atlandı (ekran turu).

**Sınırlar:** Ders/quiz mekaniği tür standardı olsa da işlevsel olarak referansa yakın kalıyor. Cihazda elle inceleme, gerçek iPhone ve insan sesiyle ölçüm hâlâ yapılmadı. Hukuki görüş değildir; yayın öncesi referans sahibinin onayı önerilir.

## 2026-10-29 — TRAINER-03 ders/quiz/müfredatta tam ayrışma (ADR-034)

**Kullanıcı isteği:** Arkadaşın uygulamasıyla ileride sorun yaşamamak için benzerlik kalmasın.

**Kod:**
- `domain/curriculum.dart` baştan yazıldı: `_ladder` üreticisi; beş beceri için Resonia sırası (ör. aralıklar M2 → m2 → M3 → m3 → P5 → P4 → P8 …), kendi tanıtım metinleri. Ders sayıları artık 20–32.
- `domain/music.dart`: aralık `hook` → `anchor` (solfej örneği); tüm açıklamalar teori formülü.
- `learn/lesson_flow.dart` baştan: Dinle (öğe kartı, Çal / Başka yerden, partiye göre bölge) → Söyle (kayıt/puan yok) → Ayırt et. Hızlı kontrol/kilitlendi ekranları kaldırıldı.
- `quiz/quiz_view.dart` baştan: `ListenDisc`, kanıt şeridi, iki sütun seçenek butonları, A/B/C ses satırları, satır içi karşılaştırma; `QuizGenerator.lessonPractice` yeni karışım (çoğunlukla adlandırma, her üçüncü soru "hangisi").
- `learn/skill_screen.dart` (yeni) — `path_screen.dart` ve `home/trainer_sheet.dart` silindi.
- `learn/session_end.dart` tek kart; `maybeCelebrateStreak` kaldırıldı. `practice/practice_setup.dart` "Serbest çalışma" başlığı. İstatistik: beceri listesi çubuklu, beceri ekranı tablo. `kit.dart`: `WaveView`, `FeedbackFrame` silindi; `TrainerBadge` düz.

**Test:** uygulama/domain/tur testleri yeni akışa göre güncellendi; `dart tool/quality_check.dart`: format+analyze temiz, 993 test geçti, 1 atlandı. Ekran turu yeniden üretilip gözle incelendi.

**Sınırlar:** Simülatörde elle gezinti bu tur yapılmadı. Hukuki görüş değildir.

## 2026-10-29 — TRAINER-04a puansız pitch “Söyle” session composition

Yeni `TrainerPitchSingTarget`, yalnız pitch lesson içindeki item/register
çiftini kabul ediyor; seçili tenor/bas partisini sounding register'a indiriyor
ve MIDI/Hz/tını sürümünü immutable tutuyor. `TrainerPitchSingSession`, Resonia
trainer synth referansını mikrofon backend'inden ayrı owned player ile çalıyor;
cevabı mevcut `SingleToneSessionController` kalibrasyon, route, capture quality,
worker ve stale-result kapılarından geçiriyor. Fake kaynağı microphone'a
yükseltmiyor. Cancel/close kaynakları güvenle kapatıyor; close idempotent.

Bu sınıf TrainerStore'a erişmiyor ve score, accuracy, pass, lesson completion,
history, mastery veya unlock üretmiyor. 7 yeni test; ilgili hedefli 22 ve tam
1000 test geçti, 1 opt-in ekran turu atlandı. `flutter analyze --no-pub`, format
ve `git diff --check` temiz. Testlerdeki sentetik/fake PCM gerçek insan sesi,
VAD, fiziksel route, audibility veya öğretim kanıtı değildir. UI bağlantısı
TRAINER-04b olarak açık. Commit/push/deploy yapılmadı.

## 2026-10-29 — TRAINER-04b isteğe bağlı pitch “Söyle” UI

`LessonFlow` pitch derslerinde TRAINER-04a session'ını compose ediyor. Sayfaya
girmek mikrofon izni, playback veya capture başlatmıyor. “Ortamı ölç ve hazırla”
ve “Dinle ve söyle” ayrı açık eylemler; ana “Ayırt etmeye geç” eylemi her zaman
erişilebilir. UI kalibrasyon, referans, hazırlık, cevap, kalite ve analiz
durumlarını ayrı gösteriyor. Çıktı kaynak etiketi ve signed sent farkı taşıyor,
“puan değil” diyor; başarı/başarısızlık üretmiyor.

Production composition `PluginAudioLabBackend` + ayrı `JustAudioClipPlayer` +
`IsolateRecordingPitchWorker`; construction hiçbir native işlem başlatmıyor.
Background/çıkış denemeyi cancel/close ediyor, resume autoplay yapmıyor. Session
factory hatası nötr unavailable metniyle atlanabiliyor. Diğer trainer türleri ve
`liveAudio=false` test/preview bu kontrolü göstermiyor. TrainerStore/history/
mastery/completion/unlock yazımı yok. Ders playback register'ı da node'un gerçek
register'ı ve seçili koro partisiyle aynı sounding hedefe getirildi.

Apple-design ilkeleri doğrultusunda kullanıcı ajansı, anlık/durum bazlı geri
bildirim, özgül eylem adları ve hareket yerine sakin state değişimi korundu.
4 widget testi girişte izin olmaması, uçtan uca fake diagnostic, kaynak etiketi,
puansızlık, liveAudio kapısı, factory failure ve background cancel/no-resume'u
doğruluyor. İlgili 19 test ve tam 1004 test geçti; 1 opt-in ekran turu atlandı.
`flutter analyze --no-pub`, format ve `git diff --check` temiz. Fake/sentetik
kanıt gerçek telefon, insan sesi, audibility, VAD/BENCH veya öğretim kabulü
değildir. Commit/push/deploy yapılmadı.

## 2026-10-29 — E2E-01 simülatörde uçtan uca kullanıcı yolculukları

**Kullanıcı isteği:** Uygulamayı gerçek kullanıcı kullanıyormuş gibi test etmek;
seçenekler arasından otomatik E2E kurulumu seçildi.

`integration_test` (SDK) dev dependency eklendi. `integration_test/app_journeys_test.dart`
`TrainerApp()`'i `main()` ile aynı varsayılanlarla açar (`FileTrainerPersistence`,
`FileResultHistory`, gerçek `TrainerAudio`, gerçek hatırlatma platformu,
`liveAudio: true`). Her test önce uygulama destek dizinindeki `.json` depolarını
siler; soğuk yeniden başlatma yeni anahtarlı `TrainerApp` ile modellenir ve
durum diskten yeniden okunur. Bekleme gerçek zamanlıdır, her adımda framework
istisnası testi düşürür.

Yolculuklar: (1) yeni koro üyesi 8 adımlı onboarding'i bitirir, Bugün/Koro/
İlerleme/Ayarlar sekmelerini gezer, yeniden açılışta karşılama yerine ana
sayfaya gelir; (2) onboarding ortasında çıkan kullanıcı aynı adıma döner;
(3) bugünkü ders tanıtımı tamamlanır, ilerleme diskte kalır; (4) serbest perde
pratiği gerçek ses çalarak 8 soruyu bitirir, tekrar sayısı ve seri diskte;
(5) Koro'da aralık testi girişi (başlatılmadan) ve kaç ses alıştırması;
(6) verileri sil karşılamaya döner ve yeniden açılışta da öyle kalır.

`tool/quality_check.dart` format adımı `integration_test`'i de okur (test
güncellendi); E2E koşusu cihaz gerektirdiği için runner'a eklenmedi.
`docs/ci/README.md` E2E-01 bölümü komutu ve sınırları anlatır.

### Doğrulama

- `flutter test integration_test -d <iPhone 17 Pro, iOS 27 simülatörü>`: **6/6 geçti** (1 dk 22 sn).
- `dart tool/quality_check.dart`: format/analyze temiz, **1004 test geçti**, 1 opt-in ekran turu atlandı.

### Sınırlar

Mikrofon açılmaz (aralık testi/“Söyle” başlatılmaz), bildirim izni sistem
penceresine dokunulmaz (hatırlatma atlanır), çalan ses kulakla doğrulanmaz,
quiz cevapları sabit stratejiyle verilir. Simülatör testi gerçek telefon,
insan sesi, öğretim veya kullanıcı pilotu kapısı değildir.

Ortam notu: `/opt/homebrew/Caskroom/flutter/3.47.8/flutter` sembolik bağı
3.44.4 SDK checkout'una gidiyor; `flutter pub get` `integration_test`'in SDK
sabitlemeleri yüzünden `matcher`/`meta`/`test_api`/`vm_service` lock
sürümlerini bir alt sürüme indirdi. Commit/push/deploy yapılmadı.

## 2026-10-29 — Dış ürün önerisi değerlendirmesi (plan)

**Kullanıcı isteği:** Başka bir LLM'in rakip/konumlandırma/gelir önerisini
değerlendirip yol haritası çıkarmak. Kod değişmedi; test çalıştırılmadı.

- Yeni belge: [PRODUCT_ROADMAP_90D.md](./PRODUCT_ROADMAP_90D.md) — iddiaların
  repo ile karşılaştırması, kabul/uyarla/ertele/reddet listesi, KDV dahil
  düzeltilmiş katkı hesabı (~126 TL/abone; 50–60 bin TL için ~400–475 ödeyen)
  ve Faz 0–4 planı.
- Repo kontrolü: Bugün sekmesinde tek “Günün planı” kartı zaten var; seçilen
  günlük süre (`dailyMinutes`) planı değiştirmiyor; trainer ikizinde
  karışan-çift kısa tekrarı ve nefes adımı yok.
- Sınır: rakip fiyat/özellik iddiaları bu oturumda yeniden doğrulanmadı;
  pazar büyüklüğü varsayımı doğrulanmadı. Commit/push yapılmadı.

## 2026-10-30 — DESIGN-02: tasarım devri (Bugün rotası, Nefes, sonuç, üyelik)

**Kullanıcı isteği:** `design-exports/harmonia-design-handoff.zip` içindeki
taslağa göre tasarımı revize etmek. Taslak HTML ürün kodu sayılmadı; Flutter
trainer bileşenleri (`TC`/`TT`, `AppCard`, `BigButton`) kullanıldı. Mevcut
Bugün/Koro/İlerleme/Ayarlar sekmeleri korundu (devir notu bunu istiyor).

### Uygulananlar

- `lib/trainer/home/daily_route.dart` (HOME-02): `dailyMinutes` artık planı
  belirliyor. ≤3 dk yalnız ders; ≤5 dk 1 dk nefes + ders; daha uzun 2 dk
  nefes + ders + Koro adımı. Deterministik, içerik üretmez.
- `home_shell.dart` Bugün: gradyan rota kartı (“{Parti} için günlük rota”,
  ~N DAKİKA), numaralı adımlar ve “ŞİMDİ” etiketi, tek ana düğme, “kayıtlar
  cihazdan çıkmaz” notu. Parti seçilmemişse kart içinde “Partini seç”.
  Beceri listesi “TÜM BECERİLER” başlığıyla aşağıda.
- `lib/trainer/prepare/breath_screen.dart` (PREP-01): halka + faz kutuları,
  kalan süre, döngü sayısı, “Sessiz mod · mikrofon kapalı”, Duraklat/Devam,
  “Nefesi atla”. Arka plana geçince durur, kendiliğinden devam etmez.
  Bitince yalnız `TrainerStore.breathDay` yazılır; seri, XP, istatistik ve
  ders ilerlemesi değişmez. 4/2/6 düzeni taslaktır, eğitimci onayı yok.
- `session_end.dart` (RESULT-02 + RETRY-02a): skor kartı (ilk deneme
  doğruları, dokunma kaynağı), ÖLÇÜLDÜ (en çok karışan ses), DENEYSEL
  (pitch dersinde Söyle adımı puansız), ÖLÇÜLMEDİ (bugün nefes yapıldıysa),
  sıradaki ders ve açılır soru bazında ayrıntı. “Yanlışları tekrar et”
  karışan seslerden 3 yeni örnekli soru açar; `QuizView(record: false)`.
  Ertesi gün kalıcılık kontrolü bu pakette yok.
- `settings/membership_screen.dart`: Premium/Plus önizlemesi; fiyat
  “henüz belirlenmedi”, düğme kapalı, Plus'ın gerçek eğitimci olduğu ve AI
  metninin eğitimci yorumu sayılmadığı yazılı. Taslaktaki 249/799 TL ve
  “7 gün dene” kullanılmadı (onaylı fiyat/mağaza ürünü yok).
- `kit.dart`: `SoftButton`, `HeroCard`, `HeroPill`.

### Doğrulama

- `dart tool/quality_check.dart`: format/analyze temiz, **1012 test geçti**,
  1 opt-in ekran turu atlandı. Yeni `test/trainer/trainer_route_test.dart`
  (8 test): rota boyutları, breathDay kalıcılığı/sıfırlama ve kanıt dışı
  kalması, 3/10 dk ana sayfa, nefesin bitip derse geçmesi, duraklatma ve
  geri, sonuç kanıt kartları + kaydedilmeyen tekrar, fiyatsız üyelik.
- Mevcut “bugünkü ders” widget ve E2E testleri nefes adımını atlayacak
  şekilde güncellendi; `flutter test integration_test` iOS 26.5 iPhone 17 Pro
  simülatöründe **6/6 geçti** (1 dk 24 sn).
- Ekran turu (`screenshot_tour_test`) Bugün beceri listesi kaydırma, nefes,
  sonuç ve üyelik görüntüleriyle genişletildi ve üretildi.
- iOS 26.5 iPhone 17 Pro simülatöründe (xcodebuild arm64 yedeği; `flutter
  build ios --simulator` bu oturumda Xcode “cancelled” ile düştü) Bugün ve
  Nefes ekranları elle açıldı.

### Sınırlar

Gerçek telefon, haptik his, ekran okuyucu, öğrenci/eğitimci kabulü yapılmadı.
Nefes metni ve ritmi EDU-01 onayı bekliyor. Commit/push yapılmadı.

## 2026-10-30 — Personal + Choir ürün planı (plan)

**Kullanıcı isteği:** Dış LLM'in Personal/Choir önerisi ve “koro ayrı, ses/nefes herkes için” kararıyla geliştirme planı.

- Yeni [PRODUCT_PLAN_PERSONAL_CHOIR.md](./PRODUCT_PLAN_PERSONAL_CHOIR.md): iddia-repo karşılaştırması, ürün yapısı, K1–K6 kullanıcı kararları, Personal kolu (IA-01, ONB-03, PREP-02) ve Choir kolu C0–C3 (CHOIR-D0/ADR/M1, B1–B2, W1–W4, A1–A2, N1, LEGAL-C1, MIDI-01–05, CHOIR-01, CAL-03b, E1–E2, BRIDGE-01/02), KDV/kanal düzeltmeli gelir tablosu, şef iş yükü riski, takvim.
- ADR-035 eklendi; CURRENT_ROADMAP'e özet girdi.
- Kod, test, sunucu, hesap veya dış iletişim değişmedi. `choir_practice` bugün yalnız mod değeri ve mimari kural; koro sunucusu/upload/web paneli/MIDI okuyucu yok.

## 2026-10-30 — IA-01 + ONB-03: Ses sekmesi ve kişisel onboarding (ADR-035)

**Kullanıcı isteği:** Plan §9'daki ilk işi başlatmak.

### Uygulananlar

- `home_shell.dart`: sekme “Koro” → “Ses” (graphic_eq ikonu); rota adımı `route_voice`, alt metinler “Ses ·”; parti sayfası metni Ses sekmesine yönlendirir.
- `daily_route.dart`: `choirStep` → `voiceStep` (davranış aynı).
- `koro_hub.dart`: başlık “Ses Atölyesi”, kahraman etiketi “SES ÇALIŞMASI”, parti seçiliyse “<Parti> aralığında çalışma”. Çalışmalar, etiketler ve anahtarlar (`koro_range`, `koro_voices`) aynı.
- `onboarding_flow.dart`: karşılama “Sesini ve kulağını her gün geliştir”; rol sırası ve dürüst alt metin; aralık adımı `optional` — seçim yokken düğme “Atla”, seçili aralığa yeniden dokunmak temizler, “Bilmiyorum” seçeneği ve `partAsked` yazımı kaldırıldı; odak `koro` → `voice`; Hazır ekranı “Aralık” satırı, ses adımı satırı `DailyRoute` ile tutarlı, korist/şef için “Koro modülü henüz yok”.
- `settings_tab.dart`: Koro Atölyesi atıfları Ses.
- Testler: onboarding/sekme/rota/E2E/ekran turu yeni metin ve anahtarlarla; yeni test “a solo learner can skip the vocal range step”; ilk onboarding testi Koro sekmesi olmadığını ve korist için dürüst satırı doğrular.

### Doğrulama

- `dart tool/quality_check.dart`: format → analyze → **1013 test geçti**, 1 opt-in atlandı. `integration_test` formatı temiz.
- Ekran turu (`TOUR_DIR`) üretildi; rol, hazır ve Ses Atölyesi görüntüleri elle incelendi.
- `flutter test integration_test -d <iPhone 17 Pro, iOS 26.5>`: **6/6 geçti** (~1 dk 23 sn). Bir test adı “voice tab …” olarak düzeltildi.

### Sınırlar

Rol yalnız kaydedilir, içerik/akış değiştirmez. Koro modülü, sunucu, davet ve şef paneli yok. Store şeması değişmedi; eski `focus: ["koro"]` zararsızca yok sayılır. Gerçek cihaz ve kullanıcı kabulü açık.

## 2026-10-30 — CHOIR-M1 koro domain + MIDI-01 SMF okuyucu

**Kullanıcı isteği:** “Bitene kadar devam et” — plan §9'daki kararsız kod işleri.

### Uygulananlar

- `lib/choir/domain/choir_json.dart`: katı okuyucular (eksik/yanlış tip/boş id/UTC olmayan zaman/bilinmeyen enum → `FormatException`).
- `choir.dart`: `Choir`, `ChoirRole`, `ChoirPart` (SATB; divisi yok), `ChoirMember` (şef partisiz, `withPart`), `Invite` (≥6 karakter, mutlaka süreli, `maxUses` null = ortak kod; `check` önceliği iptal → süre → kota; `redeem`/`revoke`).
- `assignment.dart`: `ReferenceAsset` (audio/midi, parti veya tüm koro, `RightsDeclaration`; `unknown` paylaşılamaz), `Assignment` (parti tekilleştirme + SATB sırası, tekil referans, son tarih > oluşturma, kayıt sınırı 10–600 sn; `publishProblems` eksik/başka koro/hak beyansız dosyayı adlandırır; `isLate`).
- `submission.dart`: `SubmissionStatus` durum makinesi, `Submission.start` (yalnız atanmış partideki aynı koro koristi), `attachRecording` (sınır kontrolü), `clearRecording`, `submit`, idempotent `markListened`, `review` (dinlemeyi içerir; metin veya etiket zorunlu; yalnız aynı koronun şefi), `retake` (deneme +1, eski geri bildirim korunur, kayıt referansı düşer). Puan alanı yok. `FeedbackTag.personalArea` BRIDGE-01 için şef etiketi → Personal alanı. `assignmentProgress`: parti başına koristi, gönderilmedi, değerlendirme bekliyor, kabul, tekrar; taslak gönderilmedi sayılır.
- `lib/choir/midi/smf_reader.dart`: `readSmf` + `SmfLimits` (4 MB, 64 track, 200k olay). Tip 0/1, PPQ; tip 2 ve SMPTE reddedilir. Running status, vel-0 note-off, FIFO eşleştirme, başıboş note-off yok sayılır, asılı notalar track sonunda kapatılıp sayılır. Tempo/ölçü işareti normalize (tick 0 varsayılanları, aynı tick'te son kazanır). `secondsAt`, `lengthSeconds`, `measureStarts` (ara değişim yeni ölçü başlatır; en çok 10.000), `measureAt`. Track adı UTF-8.

### Doğrulama

- `test/choir/choir_domain_test.dart` 16 test, `test/choir/smf_reader_test.dart` 10 test (fixture baytları test içinde yazılıyor; üçüncü taraf MIDI kopyalanmadı).
- `dart tool/quality_check.dart`: format → analyze → **1039 test geçti**, 1 opt-in atlandı.

### Sınırlar

Hiçbiri UI'ya, depolamaya veya sunucuya bağlı değil. Gerçek koro MIDI dosyası, notasyon yazılımı çıktıları (Sibelius/MuseScore/Finale) ve seslendirme denenmedi. Divisi, MusicXML, tip 2 ve SMPTE yok. Davet kodu üretimi/güvenliği ve yetki kuralları sunucu ADR'sine kalır.

## 2026-10-30 — IA-01b Personal dil ve iddia tutarlılığı

- `stats_tab.dart`: `choirLevels` → `practiceLevels`, adlar Dinleyici/Çırak/Kalfa/Usta/Üstat/Maestro (XP eşikleri değişmedi); 7 gün etiketleri `Pt Sa Ça Pe Cu Ct Pz`.
- `settings_tab.dart`: profil “Çalışma aralığı: <aralık>”, bölüm “SES”, satır “Çalışma aralığım”, “Solfej (Do Re Mi)”. SATB seçimi bir ses tipi ölçümü gibi sunulmuyor.
- `membership_screen.dart`: Premium maddesi “Konservatuvar hazırlık programları” (koro ayrı modül, ADR-035).
- `home_shell.dart`: seçim sayfası “Sesin hangi aralığa yakın?”, bağlantı “Ses aralığını seç”; `range_test.dart` eğitmen/şefin ses tipi kararının yerini almadığını açık tutuyor.
- `curriculum.dart`: Personal pitch/aralık/akor/yürüyüş açıklamaları koro üyeliği veya parti seçimi varsaymıyor. `voice_count.dart` beklenen içeriği doğru biçimde çok sesli piyano kaydı olarak adlandırıyor.
- Yeni widget testi İlerleme/Ayarlar dilini; yeni domain testi tüm Personal ders düğümü ve giriş metinlerinde koro/parti varsayımının geri gelmemesini doğruluyor. `dart tool/quality_check.dart` → **1041 test geçti**, 1 opt-in atlandı; analyze/format temiz. Ekran turu önceki dilim kapsamında elle incelendi. Bu paket ses motoru, skor, depolama veya rota davranışını değiştirmez; gerçek cihaz/eğitimci kabulü yok.

## 2026-10-30 — AUDIO-01 referans motor fixture sözleşmesi

- `reference_engine_contract_test.dart`: sentetik WAV önce gerçek fixture
  manifesti, SHA-256, RIFF/PCM16 header, sample-rate ve sample-count kapılarından
  geçiyor; doğrudan test çekirdeğine enjekte edilmiyor.
- 256 örnekli A4 fixture dosya doğrulamasını geçse bile frame motorunda
  `insufficientData` kalıyor; frekans veya başarı uydurmuyor.
- C4 ve C5 fixture'ları aynı header saatinden analiz ediliyor. Her biri kendi
  mutlak hedefinde 5 sent içinde kalırken C5, C4'e karşı +1 oktav ve yaklaşık
  +1200 sent olarak korunuyor; hedefe octave-fold yapılmıyor.
- `dart tool/quality_check.dart`: format/analyze temiz, **1043 test geçti**,
  1 opt-in ekran turu atlandı. Fixture'lar testte üretilen sentetik tonlardır;
  gerçek insan sesi, VAD, mikrofon, cihaz, lisans veya pedagojik başarı kanıtı
  değildir. BENCH-01/CAL-02/VAD-01 kapıları açık.

## 2026-10-30 — CHOIR-A0 koro modülü (ADR-036)

- Domain: `AssignmentPiece` (solfej/sözlü, ölçü aralığı, yazılı bölüm, eşlik), `ReferenceAsset.trackParts`, `Submission.pieceId/takeKind/sentLate`, `Feedback.marks/voiceNoteId`, `FeedbackTag.breathLeak`, `ChoirResource`.
- MIDI: `midi_section.dart` (parti adı önerisi, ölçü penceresi), `part_renderer.dart` (tek saatli parti miksi, tempo yeniden render, ön sayım, metronom; dalga tablosu sentezi, örnek ses yok).
- Ses: `take_engine.dart`, `plugin_take_engine.dart` (kayıt + eşlik aynı anda; iOS'ta A2DP, hands-free kapalı), `take_controller.dart`, `wav_io.dart`.
- Veri: `choir_store.dart` (cihazda JSON + medya, okunamayan veriyi ezmez), `choir_bundle.dart` (`.resonia` zip; manifest, hash, kimlik deseni, aşamalı kurulum).
- Arayüz: `lib/choir/app/`; sekme (rol korist/şef ya da koro varsa), Ayarlar girişi, Bugün son tarih kartı, Verilerimi sil koroyu da siler. TR/EN.
- Simülatörde yakalanan hata: `Isolate.run` closure'ı store'u yakalıyordu, kayıt başlamıyordu; işler üst düzey fonksiyonlara alındı, regresyon testi eklendi. Birim testleri bunu fake render yüzünden görmemişti.
- Gözden geçirmede düzeltildi: tekrar kaydedilen kaydın eski dosyası iki tarafta da siliniyor.
- Doğrulama: `flutter test` 1095 geçti + 1 atlandı, analyze/format temiz, simülatör `choir_journey_test` ve `app_journeys_test` 6/6 geçti. Bir `quality_check` koşusu disk neredeyse doluyken sıfır CPU ile takıldı; öldürülüp aynı adımlar tek tek çalıştırıldı ve geçti, kök neden doğrulanmadı.
- Fiziksel cihaz, kulaklık, Bluetooth, gecikme, bleed, Android ve insan pilotu yapılmadı. `flutter build ios --simulator` bu makinede Xcode 255 ile düşüyor (bilinen lipo sorunu); `flutter run/test -d` çalışıyor.

## 2026-10-30 — AUDIO-03a analiz sonrası tanısal ses alanı

- `visual_feedback_frame.dart`: phase, seviye, ham signed cents, nullable confidence/stability, aktif/tamamlanan notalar, hata ve provenance için tek yönlü UI sözleşmesi. Görsel konum ±1'e sıkıştırılırken ham sent değeri korunuyor.
- `pitch_feedback_field.dart`: Aurora `CustomPainter` alanı; sent konumu, kayıt tepe seviyesi küre boyutunu sürüyor. Başarı rengi/skoru yok; kaynak, ölçülmeyen güven/kararlılık ve “puan değil” metni açık.
- Tek ses oturumu yalnız başarılı kalite + analiz sonucunu eşliyor. Mock kanıt `test` kalıyor; periodic-frame ratio confidence'a, pitch dispersion stability'ye dönüştürülmüyor.
- Domain/widget/akış regresyonlarıyla hedefli **9 test**, tam pakette **1098 test** geçti; 1 opt-in ekran turu atlandı, analyze/format temiz.
- Canlı frame, VAD, puan, cihaz FPS'i, gerçek telefon ve insan sesi doğrulanmadı.

## 2026-10-30 — AUDIO-03b canlı, yalnız enerji görsel frame'i

- `InputLevelSource.inputLevelProvenance`: plugin `microphone`, test backend'i `mock`; kaynak UI'da korunuyor ve yükseltilmiyor.
- `LiveVisualFeedbackProjector`: sonlu ve ≤0 dBFS olaylarını -60..0 gösterim aralığına sınırlar; kalibrasyon/cevap frame'i üretir. Pitch, confidence, stability ve skor üretmez; invalid olayda null döner.
- `LivePitchFeedbackField`: bounded stream aboneliği; tek ses ekranında yalnız mikrofon açıkken görünür. Kalibrasyon ve cevap başlıkları ayrıdır.
- `PitchFeedbackField`: pitch ölçülmeyen canlı fazda tuning ekseni/merkez anlamı çizmez; enerji halkası, kaynak ve “perde ölçülmüyor / cihazlar arası kalibre değil / puan değildir” açıklaması gösterir.
- Eski tek ses canlı-meter regresyonu yeni sözleşmeye taşındı. Hedefli **12 test**, tam **1102 test** geçti; 2 opt-in ekran turu atlandı, analyze/format temiz.
- Gerçek cihaz, FPS/jank, dBFS tutarlılığı, canlı pitch/sent, VAD, insan sesi ve akustik kabul yapılmadı.

## 2026-10-30 — AUDIO-04a reviewed 2/3/4 ses deneme UI'sı

- `ChordDiagnosticScreen`: mevcut `ChordResponseAttemptCoordinator` için calibration → reference → sequential response → quality/analysis durumlarını ve açık iptal/lifecycle davranışını kullanıcıya bağlar.
- Learning modunda reviewed nota/oktav etiketleri görünür; recall modunda hedefler “Ses” olarak gizlenir. Exact ve any-order ayrı yönergelidir.
- Recorder canlı alanı yalnız enerji/provenance gösterir. Sonuçlar aday eşleşmesi, oktav, farklı perde, eksik/fazla ve reordering açıklamasıdır; yüzde/başarı/puan yoktur.
- Silent kayıt tarafsız kalite tekrarıdır ve worker çalışmaz. Placeholder rota ve disabled butonlar değiştirilmedi; ekran yalnız doğrulanmış coordinator injection ile kurulabilir.
- 3 yeni widget testi; tam **1109 test geçti**, 2 opt-in tur atlandı; analyze/format temiz.
- Kullanıcının gerçek piyano kayıtları, reviewed manifest/rights QA, insan sesi/VAD, fiziksel cihaz ve eğitimci kabulü yapılmadı.

## 2026-10-30 — DESIGN-03 İfade tasarım dili (ADR-037)

- `lib/trainer/ui/kit.dart`: mor + limon renkler, Bricolage + Figtree, hap düğme, düz `HeroCard`, tonal alt menü (`home_shell.dart`).
- `assets/fonts`: Google Fonts değişken kaynaklarından statik kesimler, SIL OFL lisans dosyalarıyla. Türkçe karakterler kontrol edildi.
- Koro: `assignment_screen.dart` öne çıkan tek eser ve üstte geri bildirim balonu; `take_screen.dart` koyu kayıt ekranı, şekil gerçek mikrofon seviyesine bağlı; `review_screen.dart` tekrar eden etiketler kaldırıldı; `DueShape`.
- Türkçe büyük harf hatası `CT.caps` ile düzeltildi; `choir_screenshot_tour_test.dart` opt-in görsel tur.
- Doğrulama: birlikte çalışma alanında 1102 geçti + 2 atlandı, analyze/format temiz; simülatörde yazı tipleri görüldü. Kayıt mantığı değişmedi; gerçek cihaz yapılmadı.

## 2026-10-30 — DESIGN-04 UX Pilot akışı

- 8 ekran kullanıcının PDF'inden uygulandı; `piece_screen.dart` yeni, `assignment_screen.dart` eser listesine indi, `practice_screen.dart` ve `review_screen.dart` yeniden yazıldı, `home_shell.dart` Bugün ekranı değişti.
- `wavePeaks` gerçek örneklerden yükseklik çıkarır; kalite yorumu değildir.
- Gerçek veri olmayan öğeler (söz satırı, foto, arkadaş sayısı, BPM, üç nokta) eklenmedi.
- Üretim sırasında disk bir kez doldu (ENOSPC) ve kendiliğinden açıldı; proje dosyası kaybı görülmedi.

## 2026-10-30 — DESIGN-05 ana tasarım

- `Harmonia.zip` 18 ekranı uygulandı; tema `kit.dart`, tüm `lib/choir/app`, Bugün ve alt menü değişti. Yazı tipleri Inter + Lora Latin alt kümesi; renk ve ölçüler Figma dosyasından (SuYUG25GKXgGN4WjbIn1n6) okundu.
- `AssignmentPiece.voicing` eklendi (eski kayıt okunurken SATB varsayılır). `TakeController.recentLevels` canlı dalgayı besler.
- Doğrulama: tam paket, analyze ve simülatörde şef ekranı; gerçek WAV dalgası ve Inter ve serif başlık görüldü. Kayıt zinciri bu turda gerçek eklentiyle yeniden koşulmadı, gerçek cihaz yapılmadı.

## 2026-10-30 — DESIGN-06 Figma karşılaştırması

- Daha önce 4 ekranın ayrıntısı okunmuştu; kalan 14 ekran `get_design_context` ile okundu ve kodla karşılaştırıldı.
- `lucide_icons_flutter` 4.0.1 (MIT) eklendi. `kit.dart` içindeki `Ic` takma adı `LucideIcons300`; `lib/choir` ve `lib/trainer` içinde Material ikon kalmadı. Paket 7 yazı tipi kaydeder; debug pakette 3,8 MB tutar, release boyutu ölçülmedi.
- Yeni: `OptionChip`, `_ThumbDot`, `TiltTag.color`, `ChoirWave.marks`, `review_restart`, `workHint`, `measureFrom`, `measureTo`. `TT.caps` ve `TT.crumb` 10 pt, alt menü etiketi 9 pt, son tarih kutusu 27/9 pt oldu.
- Geri bildirimde işaret kartları metin alanının altına indi (Figma sırası); ekran dar olunca eklenen işaret kaydırma gerektirir, dalga üzerindeki nokta anında görünür.
- `OptionChip` yüksekliği Figma gereği yaklaşık 34 pt; 44 pt dokunma hedefinin altındadır, gerçek cihazda bakılmalı.
- Testler: `test/choir/choir_design_widgets_test.dart` (dar ekranda satır kırma, seçili durum semantiği, işaret sayısı) eklendi; uzayan sayfalar için iki test ve ekran turu kaydırma ile güncellendi, tur Lucide yazı tipini yükler.
- Doğrulama: `dart tool/quality_check.dart` geçti (1106 geçti, 2 atlandı, diğer oturumun AUDIO-03 dosyaları çalışma ağacındayken). Simülatörde uygulama açıldı, Lucide ikonu görüldü. `integration_test/choir_journey_test.dart` bu turda çalıştırılmadı.

## 2026-10-31 — AUDIO-04b reviewed attempt composition

- `ChordDiagnosticAttemptComposer`: reviewed loader çıktısından fresh player + PCM reader backend + worker + reference/capture/analyzer/coordinator zinciri kurar; hiçbir IO eylemini otomatik başlatmaz.
- `createMobileChordDiagnosticAttempt`: `JustAudioClipPlayer`, `PluginAudioLabBackend` ve `IsolateRecordingPitchWorker` seçimini tek mobil adapter sınırında yapar.
- Geçersiz policy/tolerans/süre kaynak ayırmadan reddedilir. Backend factory, eksik PCM-reader ve worker factory hatalarında player/backend sahipliği kapatılır; kurulum hatası cleanup hatasıyla değiştirilmez.
- 5 yeni test; tam **1114 test geçti**, 2 opt-in tur atlandı; analyze/format temiz.
- Placeholder rota açılmadı. Gerçek piyano manifest/hak/etiket QA, insan sesi/VAD, fiziksel cihaz ve eğitimci kabulü yapılmadı.

## 2026-10-31 — AUDIO-04c atomik reviewed chord bankası

- `ReviewedChordBankLoader`: sabit `reviewed_chords.json` için root/type/symlink/byte/UTF-8/strict schema kapısı; 2/3/4 ses kapsamı zorunlu.
- Manifestteki bütün WAV kayıtları path/hash/header loader'ından geçmeden immutable `LoadedChordBank` dönmez; tek missing/corrupt kayıt partial availability üretmez.
- Hata nesnesi yalnız bounded failure + kayıt kimliği/kodunu taşır, özel absolute root'u sızdırmaz. Loader hiçbir player, permission, capture veya analyzer başlatmaz.
- 8 yeni test; tam **1122 test geçti**, 2 opt-in tur atlandı; analyze/format temiz.
- Gerçek piyano nota/oktav/akort/tını/seviye/hak/eğitimci QA, insan sesi/VAD ve fiziksel cihaz yapılmadı; placeholder rota kapalı.

## 2026-10-31 — DESIGN-07 kişisel ekranlar koro diliyle

- `kit.dart`: `CrumbBar`, `PageTitle`, `TT.heroCaps`, `trCaps`; `BackSquare` yalın ok (tooltip'li `IconButton`); `TopBar` başlığı yol etiketi, `titleIcon`/`shadow` kaldırıldı; `ProgressBar.track`; `trainerColor` her beceri için `TC.primary`.
- `ChoirPage` üst satırı `CrumbBar` kullanıyor; koro ekranlarının görüntüsü değişmedi (tur karşılaştırıldı).
- Beceri ekranı: yol etiketi + başlık + patlıcan hero ("Sıradaki ders", Lora ders adı, beyaz "Derse başla", limon "Serbest çalışma"). İlerleme seviye kartı ve Ses Atölyesi kartı hero oldu. Sekme başlıklarına yol etiketi eklendi, kenar boşlukları 24.
- Serbest çalışma, beceri istatistiği, üyelik, ders, quiz, ses aralığı testi ve çok seslilik başlıkları yol etiketi düzeninde. Ses aralığı testinde emoji yerine limon kutuda Lucide ikon, Lora başlık.
- Testler: `test/support/tour_fonts.dart` iki turda ortak; kişisel tur gerçek yazı tipleriyle çalışıyor. İki test beklentisi yeni metne göre güncellendi. Tam **1122 test geçti**, 2 opt-in atlandı; analyze/format temiz.
- Açık: onboarding/nefes/oturum sonu/quiz gövdeleri yalnız renk ve başlık aldı; ♭/♯ Inter alt kümesinde yok (testte kutu, cihaz kontrol edilmedi); simülatör ve gerçek telefon görülmedi. Commit yalnız bu işin dosyalarını içerir; o hâlin testleri disk dolu olduğu için ayrıca çalışmadı (analyze temiz).


## 2026-10-31 — Legato ve isim araştırması (uygulama değişikliği yok)

Kullanıcı isteğiyle güncel Trainer/Choir kaynakları Legato'nun resmi mağaza ve ürün sayfalarıyla karşılaştırıldı. Rapor: [Legato ve isim araştırması](docs/research/2026-10-31-legato-and-naming.md). Seçili isimler için TR/US Apple Search API sonuçları aynı klasörde JSON olarak saklandı. Canlı perde/insan sesi doğrulaması, eser bazlı süre günlüğü ve cihazlar arası devamlılık öncelik önerileridir; uygulanmış özellik veya kabul edilmiş yeni kapsam değildir. Uygulama kodu, skor kapıları ve mevcut kullanıcı değişiklikleri değiştirilmedi. Bu araştırmada uygulama kurulmadı, cihaz testi veya test paketi çalıştırılmadı.

## 2026-10-31 — NAME-01 görünen ad Sinyorina

**Kullanıcı isteği:** "sinyorina olacak yeni ad. bunu her yerde kullan tasarımda." (resonia.app başka yerlerde kullanılıyor.)

- Kullanıcıya görünen metinlerde `Resonia` → `Sinyorina`: `ios/Runner/Info.plist` (CFBundleDisplayName, CFBundleName, NSMicrophoneUsageDescription), `AndroidManifest.xml` etiketi, `MaterialApp.title` (iki kabuk), karşılama markası, ayarlar, hatırlatma, izin kurtarma, veri aktarımı, koro dosyası hatası, ses aralığı testi ve onboarding metinleri. Türkçe ekler (’ya, ’nın, ’yı) aynı ünlü uyumuyla kaldı.
- Bilerek değişmedi: paket/sınıf/dosya adları, `RESONIA_CHANNEL`, `.resonia` uzantısı, kod yorumları, dokümanlar, bundle ID.
- Kontrol: `dart tool/quality_check.dart` → 1124 geçti, 2 atlandı. Cihaz/simülatör görünümü, marka ve App Store ad uygunluğu kontrol edilmedi. Commit yok.

## 2026-10-31 — RETRY-01d açıklayıcı ezgi aday sonucu

- `MelodyCandidateComparisonCard`, CORE-03 hizalamasındaki her sembolik adımı
  referans/aday sıra numarasıyla gösterir: toleransa yakın, oktav farkı, farklı
  perde, eşleşmeyen referans veya eşleşmeyen cevap.
- Kart neden hedefli bölüm önerildiğini görünür kılar; bunun nota doğruluğu,
  doğrulanmış hata veya ezgi hafızası puanı olmadığını ve history/mastery/
  sıralamaya yazılmadığını açıklar.
- Beş aday türü, karşılaştırılamayan cevap ve mevcut session akışı widget
  regresyonlarıyla doğrulandı. Tam **1124 test geçti**, 2 opt-in tur atlandı;
  analyze/format temiz.
- Mock/sentetik kanıt gerçek insan sesi, VAD, fiziksel cihaz veya eğitimci
  kabulü değildir; bu kapılar açık, commit/push/deploy yapılmadı.

## 2026-11-01 — REL-06e yapılandırılmış yardım kanıtı

- `AttemptAssistanceEvidence` için schema v1 eklendi: gerçekleşen referans
  çalma sayısı, perde ipucu, transpozisyon, eşlik ve yapılandırılmış hatırlama
  gecikmesi katı tür/alan/sınır doğrulamasıyla taşınıyor.
- `ExerciseProtocol` tekrar ve gecikme üst sınırlarını doğruluyor; izin verilmeyen
  yardım kullanımı sonuç kanıtı üretmeden reddediliyor.
- Ritim sonucu, protocol ile bağlı gerçek `referencePlays` sayacını nested
  `assistance` kanıtına yazıyor. Legacy alan göç uyumluluğu için korunuyor.
- Beceri grafiği yalnız tek dinleme ve yardımsız kanıtı bağımsız sayıyor.
  Malformed/çelişkili/new-assisted sonuçlar destekli kalıyor; eski sonuçlar
  önceki tek-dinleme kuralıyla okunuyor.
- Hedefli 100 test ve tam kalite kapısı geçti: **1131 test başarılı**, 2 opt-in
  tur atlandı; analyze/format temiz. `configuredRecallDelayMs` ölçülmüş latency
  veya hafıza değildir. Puan eşikleri, AI ve ses motoru değişmedi. Gerçek
  cihaz/insan sesi/eğitimci/pilot/yayın kapıları açık; commit/push/deploy yok.

## 2026-11-01 — REL-06f protokol parmak izi ve kohort izolasyonu

- Yeni `ExerciseProtocolFingerprint`, strict `ExerciseProtocol.toJson()`
  çıktısını `exercise-protocol-v1-sha256:<64 hex>` kimliğine dönüştürüyor.
- Nota/ritim, presentation/order, 12TET+A4, tempo/ölçü, recall/tekrar ve üç
  yardım politikası aynı kimliğe bağlı; JSON round-trip aynı değeri üretir.
- `RhythmImitationOutcome.toResult` kimliği immutable measurements'a yazar.
- `ResultCohort.forConfiguredExercise`, `RhythmMeasuredExercise` ve
  `RhythmNextStepPolicy` exact kimlik ister. Eksik/farklı/bozuk kimlik fail-closed
  kalır; geçmiş kayıt silinmez veya dönüştürülmez.
- Beceri haritası, günlük plan, starting check, haftalık rapor ve kaldığın yer
  fixture'ları yeni sözleşmeyle doğrulandı. Algı kohortları etkilenmedi.
- Hedefli 105 ve tam **1136 test geçti**, 2 opt-in tur atlandı; analyze/format
  temiz. İlk kalite denemesi yalnız 6 null-aware test lint'i nedeniyle durdu,
  fixture stili düzeltilip kapı yeniden başarıyla çalıştırıldı. Cihaz/voice/VAD/
  eğitimci/yayın kanıtı yok; commit/push/deploy yapılmadı.

## 2026-11-01 — REL-07e yerel history session dedup

- `classifyRecord`, aynı `sessionId` altındaki birebir aynı sonucu yeni bir
  `attemptId` ile gelse bile duplicate; farklı sonucu conflict sayıyor. İki
  durumda da history ve kapasite değişmiyor.
- `planBatchRecords` aynı kuralı gelen batch'in kendi içinde ve mevcut history'ye
  karşı atomik uygular; kapasite yalnız gerçekten yeni kimliklere harcanır.
- Dosya adapter'ı load sırasında tekrar eden attempt veya session kimliğini
  corrupt sayar ve dosyayı silmez/yeniden yazmaz. Import parse katmanı aynı
  session kayıtlarını okuyabilse de repository sonuç raporunda duplicate/conflict
  olarak çözer; partial write yoktur.
- Gerçekten farklı günlük-plan turlarının test fixture'ları artık zamandan türeyen
  farklı session kimlikleri taşır. İlk tam koşuda bu eski fixture varsayımı iki
  daily-plan testini düşürdü; fixture düzeltildikten sonra hedefli **41 test** ve
  tam kalite kapısı **1141 test + 2 opt-in skip** ile geçti. Analyze/format temiz.
- Skor, AI, ses motoru veya kullanıcı verisi migration'ı değişmedi. Fiziksel
  cihaz/insan sesi/eğitimci/pilot/yayın kapıları açık; commit/push/deploy yok.

## 2026-11-02 — SHELL-04p başlangıç kontrolü foreground/dependency yenileme

- `StartingCheckScreen`, read-only projection'lar için mevcut
  `ForegroundRefreshState` sınırına alındı. `paused/hidden/detached → resumed`
  bir read yapıyor; `inactive → resumed` ve ek `resumed` olayları yapmıyor.
- History repository, çalışma hedefi veya katalog kimliği değişince önceki özet
  yeni kaynağa taşınmıyor; ekran loading gösterip yalnız yeni future sonucunu
  yayımlıyor. Launcher değişimi gereksiz history reload'u üretmiyor.
- Foreground read yalnız özeti yeniliyor. Egzersiz route'u açma, local history
  yazma, playback/capture başlatma veya yarım oturum restore etme yolu yok.
- Ortak consumer regresyonlarıyla hedefli **41 test**, tam kalite kapısında
  **1143 test + 2 opt-in skip** geçti; analyze/format temiz.
- Bu kod testi fiziksel iOS/Android lifecycle, internetsiz kullanım, process
  death veya pedagojik kabul değildir. Commit/push/deploy yapılmadı.

## 2026-11-02 — DATA-03e veri taşıma async kaynak izolasyonu

- Export başlangıcında history/profile/preferences/clock snapshot'lanıyor.
  Kaynak değişirse generation kapısı eski load sonucunu encode/pano aşamasından
  önce durduruyor; stale status yeni ekrana yayınlanmıyor.
- Import başlangıcında history ve preference hedefleri snapshot'lanıyor. Açık
  onay sırasında dependency replacement olursa eski onay hiçbir repository'ye
  uygulanmıyor. Yazma başlamışsa işlem başladığı eski hedefte tamamlanabilir,
  fakat yeni kaynağa dönemez ve stale callback/status yayınlayamaz.
- Dependency replacement bekleyen UI kilidini yeni kaynak için kaldırıyor;
  input korunuyor. Onay metni attempt ve session kimliği tekilliğini açıklıyor.
- İlk hedefli komutta yanlış preference-test yolu nedeniyle yalnız runner load
  hatası oluştu; doğru dosyayla tekrarlandı. Başarılı hedefli koşular toplam
  **48 test**, tam kalite kapısı **1145 test + 2 opt-in skip**; analyze/format
  temiz.
- Hesap/sync/backend, gerçek iki cihaz panosu, process kill ve cross-file
  transaction yok. Commit/push/deploy yapılmadı.

## 2026-11-02 — DATA-03f export preference-read fail-closed

- Export önce history'yi, ardından aynı snapshot'taki taşınabilir tercihleri
  okuyor. Preference adapter'ı hata verirse belge encode edilmiyor ve
  `Clipboard.setData` hiç çağrılmıyor.
- Ekran yalnız bounded kullanıcı mesajı gösteriyor; exception metni veya özel
  path sızmıyor. Busy kilidi finally ile açılıyor ve açık retry mümkün.
- Bu karar sonuç-only belgeyi sessiz başarı saymıyor; profil/sonuç/tercih export
  sözleşmesinin tamamı tek kullanıcı eylemi için eksiksiz kalıyor.
- Hedefli **49 test**, tam kalite kapısında **1146 test + 2 opt-in skip** geçti;
  analyze/format temiz. Gerçek cihaz clipboard, hesap/sync/backend ve iki cihaz
  kabulü yok. Commit/push/deploy yapılmadı.

## 2026-11-02 — DATA-03g bounded export üretimi

- `LocalDataExport.encode`, JSON üretiminden önce `maxEntries=5000` sınırını,
  üretimden sonra clipboard'dan önce `maxUtf8Bytes=4 MiB` sınırını uyguluyor.
  Limitler decoder ile aynı sabitleri kullanıyor.
- Limit aşımı reason-only `LocalDataFormatException('too_large')`; payload veya
  özel içerik exception metnine girmiyor.
- Veri taşıma ekranı bu durumu yakalayıp panoya hiçbir şey yazmadan bounded
  4 MB mesajı gösteriyor ve işlem kilidini açıyor.
- Entry preflight, büyük hedef payload'ı ve widget clipboard guard testleriyle
  hedefli **51 test**, tam **1148 test + 2 opt-in skip** geçti; analyze/format
  temiz. Gerçek cihaz pano kapasitesi/süre davranışı denenmedi; hesap/sync yok.
  Commit/push/deploy yapılmadı.

## 2026-11-02 — NAME-02 görünen ad Vocalart

**Kullanıcı isteği:** İsim aramasından sonra "Vocalart" (alan adı şart değil, vocalartmusic alınabilir).

- NAME-01'deki 32 görünen metin, iOS `Info.plist` (ad, mikrofon izni), Android etiketi ve test beklentileri `Sinyorina` → `Vocalart`. Ekler: ’ya→’a, ’nın→’ın, ’yı→’ı.
- Ad taraması: App Store ABD/İngiltere temiz; WIPO Global Brand Database'de kayıt yok; vocalart.com kayıtlı, vocalart.app, vocalartmusic.com ve vocalartmusic.app boş (registry RDAP/Verisign whois). Diğer mağazalar ve TÜRKPATENT doğrulanmadı.
- Değişmeyenler: bundle ID, paket/sınıf/dosya adları, `RESONIA_CHANNEL`, `.resonia`, kod yorumları, dokümanların geri kalanı.
- Kontrol: `dart tool/quality_check.dart` → commit'e giren hâlde 1100 geçti, 2 atlandı (çalışma alanındaki diğer işlerle 1146).
- Uygulama kimliği `com.resonia.resonia` → `com.mennansevim.vocalart` (iOS pbxproj, Android gradle namespace/applicationId, MainActivity paketi taşındı). `xcodebuild -showBuildSettings` yeni kimliği gösteriyor.
- iOS simülatör derlemesi başarısız: Flutter 3.44.4 `debug_unpack_ios`, Xcode 27.0 `lipo -verify_arch` çoklu mimari argümanını kabul etmiyor ("requires exactly one input file"); tek mimariyle `lipo -verify_arch arm64` geçiyor. Araç zinciri sorunu; TestFlight öncesi çözülmeli. Android derlenmedi.
- Çözüm: `ios/Flutter/{Debug,Release}.xcconfig` → `ARCHS[sdk=iphonesimulator*]=arm64` (önce `EXCLUDED_ARCHS` denendi, Flutter `ARCHS` ortam değişkenine baktığı için işe yaramadı). Simülatör derlemesi geçti (`com.mennansevim.vocalart`, `Vocalart`), uygulama simülatörde açıldı; imzasız cihaz release derlemesi geçti. Intel simülatör desteği düştü.

## 2026-11-02 — LAUNCH-AUDIT canlıya çıkış ve rakip incelemesi

**Kullanıcı isteği:** Canlıya çıkıştaki engelleri araştır, piyasadaki rakiplerle karşılaştır. Uygulama kodu değişmedi.

- Çalıştırıldı: `dart tool/quality_check.dart` (1148 geçti, 2 atlandı), `flutter build appbundle --release --dart-define=RESONIA_CHANNEL=beta` (AAB üretildi, debug imzalı). `--no-pub` ile derleme stale registrant nedeniyle düştü; `pubspec.lock` değişmedi.
- Bulunan hata: Verilerimi sil, sonuç geçmişi, çalışma tercihleri ve zamanlanmış hatırlatmayı kapsamıyor. Kod okumasıyla bulundu, çalıştırılmadı, düzeltilmedi.
- Kaynaklar: Apple upcoming requirements, Google Play Console yardım sayfaları, App Store listeleri (cori, VocalCentric, Legato), Chorilo sitesi. Fiyatlar ABD listesi veya üçüncü taraf; Türkiye fiyatı değil. Rakip uygulamalar kurulup denenmedi.
- Flutter 3.47+ gereği yalnız üçüncü taraf (Mixpanel) sürüm notundan geliyor; Flutter resmî notu doğrulanmadı.

## 2026-11-02 — PRIV-01 Verilerimi sil kapsamı

**Kullanıcı isteği:** LAUNCH-AUDIT'te bulunan silme hatasını düzelt.

- `PracticePreferencesRepository.clear()`, `FilePracticePreferences.clear()` (yazma kuyruğunda), `PracticeReminderCoordinator.wipe()` eklendi.
- `settings_tab.dart`: sıra hatırlatma ve tercihler → sonuç geçmişi → koro → `TrainerStore`. Hata mesajı Ayarlar'da gösterilir, adımlar tekrar edilebilir.
- Widget testlerinde koro deposu sahte: gerçek dosya IO'su sahte saatte tamamlanmıyor. Gerçek dosya yolu integration test ile doğrulandı.
- Doğrulama: `quality_check` 1154 geçti, 2 atlandı. `app_journeys_test` iPhone 17 simülatöründe 6/6. iPhone 17 Pro simülatörüne yeni debug derleme yüklendi.
- Kapsam dışı kalanlar: kilitlenmeden kalan koro geçici dizinleri, gerçek bildirimle iptal denemesi.

## 2026-11-02 — REL-09b yayın kimliği tutarlılık kapısı

- `test/tool/release_identity_test.dart`, Android namespace/applicationId,
  launcher etiketi ve tek `MainActivity` package yolunu; iOS ana/test target
  bundle kimliklerini ve display/bundle adını birlikte doğruluyor.
- Platform yayın dosyalarında emekliye ayrılan `com.resonia.resonia` kimliği
  bulunursa test düşüyor. Bu kontrol tarihsel dokümanları veya migration riski
  nedeniyle korunan iç Dart/data adlarını yeniden adlandırmıyor.
- Android release uyarısı, `pubspec` açıklaması, README başlığı,
  `RELEASE_READINESS.md` kimlik satırı ve AUDIO_TESTING simülatör izin komutu
  Vocalart / `com.mennansevim.vocalart` ile eşlendi. ADR-039, ADR-038'in ad ve
  mağaza kimliği bölümünü açıkça yerine geçiriyor.
- Hedefli `release_identity` + `quality_check` koşusunda **13 test**, tam
  `dart tool/quality_check.dart` koşusunda **1174 test + 2 opt-in skip** geçti;
  format 351/0 ve analyze temiz.
- Test repo yapılandırmasıdır; Apple Team/provisioning, Android keystore,
  mağaza kaydı, imzalı arşiv, gerçek kurulum veya mağaza kabulü değildir.
  Commit/push/deploy yapılmadı.

## 2026-11-03 — QA-iOS-01 simülatör QA turu

**Kullanıcı isteği:** Otonom iOS QA, görsel denetim, doğrulanan hataları düzeltme ve izlenebilir dashboard.

- Kurulum: Homebrew ile Maestro 2.12.1. Patrol ve golden eklenmedi (gerekçe `QA_PLAN.md`).
- Düzeltmeler ve regresyon testleri: QA-DEF-001…011, `qa/defects.json` ve `QA_DEFECTS.md`.
- QA-DEF-010: `TrainerScope` store'u bildirmiyordu, `const` sekmeler bayat kalıyordu. Yeni test düzeltmeden önce düştü.
- QA-DEF-001: `kit_semantics_test` düzeltmeden önce düştü.
- Doğrulama: 1182 test geçti, 2 atlandı; analyze/format temiz; integration 7/7; Maestro 81 koşu, son durum 27/27 kombinasyon (4'ü önceki derleme).
- Çözülemeyen gözlem: `code_gate` matris yükü altında bir kez exit 1 verdi (0 test hatası), tekrar etmedi, adım kaydedilmedi.
- Sınırlar: gerçek cihaz, VoiceOver elle turu, gerçek ses/bildirim, performans, iOS 15–26.4 yok. Commit/push/deploy yapılmadı.

## 2026-11-03 — REL-08b QA kapısı arıza kanıtı

- `scripts/qa/code_gate.py` format/analyze/test süreçlerinin exit code ve
  sürelerini, ilk düşen adımı, en çok 10 başarısız testin bounded ad/hata
  özetini ve tool crash için en çok 12 satırlık diagnostic tail'i kaydediyor.
  Repo kökü kalıcı rapora yazılmadan `<repo>` ile maskeleniyor.
- Flutter test çağrısı canonical `quality_check` ile aynı `--concurrency 4`
  sınırına alındı. Başarısız process, test sayacı sıfır olsa da `status=failed`
  ve `failedStep` ile görünür; dashboard bu adımı gösteriyor.
- `scripts/qa/test_code_gate.py` altında count/skip/hidden ayrımı, test hata
  çıkarımı, bozuk machine satırından toparlanma ve bounded path-redaction için
  **3 Python testi** geçti; py_compile ve dashboard üretimi temiz.
- Gerçek `python3 -I scripts/qa/code_gate.py` koşusu: format exit0/1,29 sn,
  analyze exit0/3,93 sn, tests exit0/79,5 sn; **1182 geçti, 0 başarısız,
  2 opt-in atlandı**. Dashboard yeni JSON'dan yeniden üretildi.
- Önceki tekil exit 1'in nedeni eski koşuda kanıt tutulmadığı için belirlenmedi;
  bu paket geriye dönük neden uydurmaz. Cihaz/ses/pilot/hosted-CI/yayın kanıtı
  değildir. Commit/push/deploy yapılmadı.

## 2026-11-03 — I18N-01 tam İngilizce (QA-DEF-009)

- Karar: kullanıcı "Tam İngilizce ekle" dedi. Kural koro modülüyle aynı: ilk cihaz dili Türkçe ise Türkçe, değilse İngilizce.
- Altyapı: `lib/domain/lang.dart` (`Lang.en`, `tr`, `percent`); `TrainerApp.localeResolutionCallback`; `trCaps` dile duyarlı. `trainerPaths`, `draftAksakPatterns`, `draftRhythmPatterns`, `draftMicroLessons` dile göre önbellekli getter. `IntervalType`, `ChordQuality`, `ScaleType`, `Progression`, `VoicePart`, `BreathPhase` İngilizce alan taşır.
- Çevrilen: `lib/trainer` tüm ekranlar ve domain; Ses Atölyesi'nden açılan `features/` ekranları (tek ses, ezgi + bölüm dinleme, ritim, piyano yer tutucusu, mikroders, sonraki adım metinleri, ortak bileşenler); hatırlatma bildirimi; `AppErrorPlaceholder`; iOS `NSMicrophoneUsageDescription` (`ios/Runner/{en,tr}.lproj/InfoPlist.strings`, `CFBundleLocalizations`, `knownRegions`).
- Düzeltme: Ayarlar `_Item` değeri `Flexible`; İngilizcede "Solfège (Do Re Mi)" satırı 12 px taşıyordu.
- Testler: `test/flutter_test_config.dart` testleri Türkçe cihazda koşturur ve `Lang.en`'i sıfırlar. `trainer_app_test` içindeki "Koro sekmesi yok" beklentisi yalnız İngilizce locale yüzünden geçiyordu; koro üyesi için sekme görünür olarak düzeltildi. Yeni `test/trainer/english_ui_test.dart`: İngilizce cihazda kurulum, tüm sekmeler, beş eğitmenin beceri/pratik/istatistik/ders ekranları, nefes, üyelik, aralık testi, kaç ses; Türkçe harf/kelime veya taşma bulursa düşer.
- Sonuç: format/analyze temiz, **1185 geçti**, 0 başarısız, 2 opt-in atlandı. Maestro `11_english_tour` iPhone Air iOS 27 EN geçti (görüntüler `qa/artifacts/evidence/en/`); Türkçe `01`, `05`, `10` iPhone 17 iOS 27 üzerinde aynı derlemeyle geçti.
- Sınırlar: çeviri kalitesi anadili İngilizce bir eğitimci/editörce gözden geçirilmedi; eski, erişilemeyen `features/` ekranları ve `skill_graph` başlıkları Türkçe; mağaza metinleri yok; gerçek cihaz yok; nota gösterimi varsayılanı İngilizcede de solfej.

## 2026-11-03 — LAUNCH-AUDIT-02 canlıya hazırlık ve pazar araştırması

- Kullanıcı isteği: "uygulama canlıya hazır mı, piyasa araştırması yap". Kod değişmedi.
- Doğrulama: `dart tool/quality_check.dart` exit 0; **1185 geçti**, 0 başarısız, 2 opt-in atlandı.
- Sonuç: açık yayın hazır değil; iç beta açıkları `RELEASE_READINESS.md` §2 ile aynı (imzalama, Apple dağıtım, gizlilik politikası, mağaza formları, gerçek cihaz). Ses puanlaması (`scoringEnabled=false`) açılmadan Core beta yok.
- Pazar: web masa başı arama; bulgular ve kaynaklar `COMPETITOR_RESEARCH.md` 3 Kasım ekinde. Pazar büyüklüğü rakamları rapor firmalarına ait, yöntem görülmedi; fiyatlar satıcı kaynaklı.
- Sınırlar: mağaza içi Türkiye araması elle yapılmadı, rakip uygulamalar indirilip denenmedi, ulusal aday sayısı yok, kullanıcı görüşmesi yok. Commit/push yok.

## 2026-11-03 — REL-10 TestFlight hazırlık kontrolü

- Kullanıcı isteği: "TestFlight'a yüklemeye hazır mı"; ardından şifreleme beyanının eklenmesi onaylandı.
- Kontrol: `flutter build ipa --release --no-codesign --dart-define=RESONIA_CHANNEL=beta` → `build/ios/archive/Runner.xcarchive` (188,6 MB), sürüm 1.0.0+1, iOS 15.0. `assetutil` ile 1024 ana ikon opak. Team `L3Z9U2B39K` (ücretli bireysel); Vocalart için provisioning profile yok; yerelde yalnız Apple Development sertifikası.
- Değişiklik: `ios/Runner/Info.plist` içine `ITSAppUsesNonExemptEncryption=false` (ağ veya özel şifreleme yok). `test/tool/release_identity_test.dart` anahtarı doğruluyor. `plutil -lint` OK.
- Doğrulama: `dart tool/quality_check.dart` exit 0; **1185 geçti**, 0 başarısız, 2 opt-in atlandı.
- Sınırlar: imzalı IPA üretilmedi, App Store Connect kaydı doğrulanmadı, yükleme yapılmadı; ileride ağ/HTTPS eklenirse beyan yeniden değerlendirilmeli. Gerçek cihaz yok. Commit yok.


## 2026-11-03 — CHOIR-SEP-01 / RANGE-02 / IA-02: Koro ayrı ürün, dinle-tekrar et aralık testi, ses grubu sorusu kaldırıldı

**Kullanıcı isteği:** Koro modülü korist için ayrı satılmalı; çok sesli kayıt
üzerine eşlik ederek söyleme düşünülmeli. "Hangi ses grubusunuz" sorusu
yersiz; Agora'daki kendi tek ses aralığı algoritmasını piyano sesleriyle
"play and listen" olarak kullan, kullanıcı geçebilsin. 2/3/4 ses yakında;
ses tespiti için ayrı ekran. Eğitim modelini ve benzer örnekleri araştır.

### Uygulananlar

- `lib/trainer/koro/range_ladder.dart` (saf Dart): Agora `rangeMachine.ts` +
  `matchToTarget` portu. Doğal notalar E1–C7 (41), 2 deneme, yukarı→aşağı,
  `skipDirection`, ±40 sent eşik. Yanlış oktav `octaveOff` (asla ulaşılmış
  değil), kalite kapısı reddi `unmeasured` (perde/yakınlık null). Aralık için
  en az iki ulaşılmış nota; tek nota sonuç değildir.
- `lib/trainer/koro/range_test.dart`: ekran baştan yazıldı — tanıtım (Şimdi
  değil) → izin → rahat "aa" ile başlangıç (ya da La3) → nota çal / söyle /
  geri bildirim döngüsü, yön değişimi, "Tizde/Peste sınırım bu" → sonuç
  (aralık, yarım ses/oktav, nota merdiveni, çalışma aralığı). Sonuç
  `koroRange` ve `voicePart` (çalışma register'ı) olarak kaydedilir; puan,
  history veya ses tipi üretilmez. Kayıt piyano bittikten sonra başlar.
- `lib/trainer/audio/piano_notes.dart` + `assets/audio/piano/notes/catalog.json`:
  kayıtlı piyano notası bankası; `rightsReference` boşken tüm katalog yok
  sayılır, sentez piyanoya düşer. `TrainerAudio.playNote` nota bitene kadar
  bekler.
- Onboarding `Ob.part`: SATB seçimi yerine atlanabilir "Ses aralığını
  ölçelim" adımı (`ob_measure_range`); kalıcı adım adı uyumluluk için `part`.
  Hazır sayfası "Ölçülmedi · Ses sekmesinde ölç". Bugün kartındaki bağlantı
  "Ses aralığını ölç" olup teste gider; dokunma hedefi 44→48 px (erişilebilirlik
  denetimi yakaladı).
- Ses sekmesi: "SES TESPİTİ" bölümü; 2/3/4 sesli tekrar "YAKINDA".
- Koro: `lib/choir/domain/part_ladder.dart` `PartStep` (dinle, partin önde,
  birlikte, partin kısık, partin yok) ve `PracticeScreen` üstünde basamak
  kartı; varsayılan "Dinle" (eşit mix). Elle kaydırıcı "Kendi ayarın" olur.
- Üyelik ekranına üçüncü sekme "Koro · ayrı" (planlanıyor, satış yok).
- ADR-040.

### Araştırma özeti

- Benzer uygulamalar (Choir Player, Choral Practice, Track Tutor,
  ChorusClass, Resonance Link, Soundslice) parti sessize alma/öne alma, hız ve
  döngü sunuyor; bizdeki fark aşamalı destek azaltma ve şef ödeviyle bağ.
- Learning-track rutini (Barbershop Harmony Society): tam mix → kendi parti
  → "u" sonra sözler → parti eksik mix. Kontrollü karşılaştırma bulunamadı;
  bir 2026 yüksek lisans tezi kayda aşırı bağımlılığın içselleştirme yerine
  taklide kaydırabileceğini uyarıyor — bu yüzden son basamak "partin yok".
- Aralık testi güvenilirliği için hakemli test-tekrar verisi bulunamadı;
  eşikler kullanıcının Agora parametreleridir, insan benchmark'ı yoktur.

### Doğrulama

- `test/trainer/range_ladder_test.dart` 13 test (domain, hak kapısı, ekran
  akışı, atlama); `choir_screens_test` +2 (basamak domain/ekran, dar ekran);
  onboarding/İngilizce/erişilebilirlik/tur testleri yeni adıma uyarlandı.
- `dart tool/quality_check.dart`: format/analyze temiz, **1201 test geçti**,
  2 opt-in atlandı.

### Sınırlar

- Gerçek cihazda/mikrofonda denenmedi; hoparlör→mikrofon geçişi (iOS ses
  oturumu) ve 2 sn kayıtla kalite kapısı gerçek seste doğrulanmadı.
- Piyano WAV'ları kopyalanmadı (hak teyidi bekliyor); şimdilik sentez.
- Maestro `01_onboarding_fresh` metni güncellendi ama simülatörde koşulmadı;
  `integration_test` güncellendi, koşulmadı.
- Koro modülünün satış/entitlement altyapısı, yeni örnek eserler ve şef
  tarafı yok. Commit yok.

### 2026-11-03 ek — Piyano notaları (sahibinin onayı)

Kullanıcı Agora'daki 41 WAV'ın kendi kaydı olduğunu onayladı. Perde kontrolü
(harmonik tarak + YIN): **A5–C7 arası 10 dosya adındaki notadan bir beyaz tuş
tiz çalıyor** (A5.wav≈B5 … C7.wav≈D7); Agora web testini de etkiler. Doğrulanan
31 dosya (E1–G5, 9,1 MB) `assets/audio/piano/notes/` altına kopyalandı ve
katalog `rightsReference` ile açıldı; 10 dosya `heldBack`, onlar için sentez
çalar. `test/trainer/piano_notes_bank_test.dart` her kaydın etiketini doğrular;
kaymış 10 Agora dosyasının hepsini yakaladığı ayrıca denendi. Tam kapı:
1203 test geçti, 2 opt-in atlandı (bir koşuda bilinen kararsız test bir kez
düştü, tekrarında geçti). Gerçek cihazda çalınmadı. Commit yok.

## 2026-11-03 — I18N-02 dil ayarı, RHYTHM-CLAP-01 senkron alkış

**Kullanıcı isteği:** Dil Ayarlar'dan değişebilsin; ritim/ezgi tekrarı var mı;
alkış animasyonu Batı ve Türk müziği ritimlerinden rastgele, senkron çalsın.

- Ritim tekrarı ve ezgi tekrarı zaten vardı (Ses sekmesi → TEK SESLİ;
  `RhythmImitationScreen` taslak, `MelodySessionScreen` deneysel). Değişmedi.
- `TrainerStore.language` ('tr'/'en'/null=cihaz); Ayarlar > Tercihler > Dil.
  `TrainerApp` yalnız dil değişince yeniden kurar, `MaterialApp.locale` ve
  `Lang.en` birlikte ayarlanır (cihaz diline dönüşte WidgetsApp callback'i
  çağırmadığı için `Lang.en` elle ayarlanıyor). "Verilerimi sil" dili sıfırlar.
- `lib/trainer/koro/clap_rhythm.dart`: Batı (ritim taslakları + tresillo,
  son clave, vals) ve Türk (aksak taslakları + sofyan) havuzu; art arda aynı
  ritim gelmez. Alkış sesi sentez (üç kısa gürültü patlaması, kayıt yok).
  Eller ve vuruş noktaları sesle aynı onset listesinden Ticker ile sürülür.
  Ses sekmesinde "Alkışla ritim" (TASLAK). Ritimler eğitimci onaylı değil.
- Testler: `test/trainer/clap_and_language_test.dart` (havuz, tekrar etmeme,
  alkışın onset'te başlaması, animasyon sırası, dil değişimi ve geri dönüş).
  Tam kapı: **1208 test geçti**, 2 opt-in atlandı, analyze/format temiz.
- Sınırlar: cihaz çıkış gecikmesi ölçülmedi, görüntü sesten biraz önde
  olabilir; gerçek cihazda denenmedi. Usul/aksak doğruluğu eğitimci onayı
  bekler. Commit yok.

## 2026-11-03 — DESIGN-08 ton düzeltmesi, karşılama ekranı

**Kullanıcı isteği:** Arka plan çok açık; tonları gözden geçir. Karşılama
ekranı kullanışlı mı; giriş ve sekmeleri gözden geçir.

- `TC` (kit.dart): zemin #F8F7F3 → #EDE6DA (sıcak kum; beyaz kartlar artık
  ayrışıyor), primary #7040E8 → #6536D8, primaryDeep/primarySoft/navPill
  birlikte koyulaştı, body/muted/faint/line metin ve çizgi kontrastı için
  koyulaştı. Figma krem zemin yönü korunur, yalnız ton derinleşti.
- Karşılama: SATB çubukları (uygulamayı yalnız koro gibi gösteriyordu) ve
  "Ölçemediğimiz şeyi puanlamayız" (iç ilke) kaldırıldı; yerine Kulak / Ses /
  Koro üç somut satır ve "Bugün sekmesi ne yapacağını söyler" cümlesi.
- Bugün: rota zaten ses aralığı adımını gösteriyorsa kahraman kartındaki
  yinelenen "Ses aralığını ölç" bağlantısı gizlenir.
- Ekran turu testi (`screenshot_tour_test`) ekran dışı öğeye sürükleyerek
  ulaşacak şekilde düzeltildi (yeni ölçüm bağlantısı sonrası düşüyordu).
- Tam kapı: **1208 test geçti**, 2 opt-in atlandı; analyze/format temiz.
  Simülatör/Maestro görsel turu koşulmadı; renkler gerçek ekranda ve koyu
  ortamda denenmedi. Commit yok.

## 2026-11-03 — IA-03 giriş 5 adım: nota gösterimi sorusu kaldırıldı

Kullanıcı onayıyla onboarding'den "Notaları nasıl yazalım?" adımı çıktı.
"Başlayalım"da nota gösterimi dile göre atanır (Türkçe solfej, İngilizce
harf); Ayarlar'dan değişir. Eski kayıtlı `obStep: notation` dakika adımından
devam eder. Adım sayacı 5. Testler, ekran turu, integration ve Maestro 01/11
akışları güncellendi (Maestro/integration koşulmadı). Tam kapı: **1209 test
geçti**, 2 opt-in atlandı. Commit yok.

## 2026-11-03 — REVIEW-02 tekrar kartları (aralıklı tekrar, HLR-lite)

**Kullanıcı isteği:** Araştırmadaki ilk öneri; tekrar kartlarıyla başla.

- `lib/trainer/domain/review_memory.dart` (saf Dart, `hlr-lite-1`):
  `p = 2^(−Δ/h)`; kart `p < 0,85` olunca vadesi gelir. Doğru cevap yarı
  ömrü yalnız gerçek bir aradan sonra (≥ h/2) ikiye katlar — aynı dakikada
  tekrar "yığma çalışma" sayılır, aralık kazandırmaz; yanlış her zaman
  yarıya indirir. Sınırlar 0,5–60 gün, başlangıç 1 gün (yanlışsa 0,5).
  `dueCards` en çok unutulanı önce, en fazla 8 kart, eğitim türlerini
  karıştırarak sıralar.
- `TrainerStore.memory` + `reviewDay`; `recordAnswer` her ilk denemede
  hafızayı günceller; JSON `memoryModel` sürümü uyuşmazsa hafıza yeniden
  yorumlanmaz, sıfırdan başlar. "Verilerimi sil" hafızayı da siler.
  Eski `ItemStat` geçmişine zaman bilgisi olmadığı için kart üretilmez.
- `lib/trainer/learn/review_cards.dart`: her kart için soru; seçenekler
  yalnız öğrencinin daha önce karşılaştığı öğelerden (tek öğe varsa
  "sesi bul" sorusu). Oturum ders tamamlandı sayılmaz; `markReviewDone`.
  Sonuç ekranı her kartın sonraki tekrarını gösterir ("yarın", "3 gün
  sonra").
- Bugün rotası: vadesi gelen kart varken "Tekrar kartları · N kart · ~dk ·
  karışık" adımı; bitince "Bugünlük tamam".
- Testler: `test/trainer/review_cards_test.dart` 12 test (model matematiği,
  aralık kuralı, JSON sınırları, karışık sıra, kalıcılık, sürüm uyuşmazlığı,
  yalnız görülen öğeler, Bugün adımı, sonuç ekranı). Tam kapı: **1221 test
  geçti**, 2 opt-in atlandı; analyze/format temiz.
- Sınırlar: parametreler taslak; öğrenci verisiyle ayar ve 7 gün sonra
  gecikmeli doğruluk ölçümü yapılmadı. Söyleme/mikrofon öğeleri kart olmaz.
  Hatırlatma bildirimi henüz kartları bilmiyor (§4.2). Gerçek cihazda
  denenmedi. Commit yok.

## 2026-11-03 — REM-02 akıllı yerel hatırlatma

**Kullanıcı isteği:** Tekrar kartlarından sonra kartlara bağlı hatırlatma.

- `lib/application/reminder_planner.dart` (saf Dart, sunucusuz, kural
  tabanlı; Duolingo KDD 2020'nin uygunluk + tazelik fikri):
  - Uygunluk: koro teslimi ≤2 gün, vadesi gelen kart ≥3, korunabilir seri
    (≥3 gün ve dün çalışılmış), 3+ gün ara, ölçülmemiş aralık (≥3 aktif gün),
    her zaman "rutin".
  - Tazelik: bugün/dün planlanan tür neredeyse susar (×0,1), sonra bir
    haftada tam ağırlığa döner; ardışık günler farklı metin alır.
  - Saat: son 14 çalışma başlangıcının medyanından 30 dk önce (08:00–21:30);
    5 örnekten azsa kullanıcının seçtiği saat.
  - Takvim: 7 gün günlük, sonra 2 haftalık "haftada bir" mesajı; uygulama
    açılmazsa günlük hatırlatma kendiliğinden durur.
  - Metinler suçluluk/kayıp dili içermez; gelecekteki kart sayısı yazılmaz.
- `PlannedReminderPlatform` / `PlannedNotificationDriver` ayrı arayüzler
  (eski sahte sınıflar bozulmadı). Üretim sürücüsü 1701–1716 id'leriyle
  tek seferlik bildirimler kurar; günlük kurulum ve iptal tüm id'leri temizler.
- `PracticeReminderCoordinator.replan` yalnız hatırlatma açık ve izin varken
  çalışır. `TrainerApp` uygulama arka plana geçince (`paused`) planı yeniden
  kurar. `TrainerStore.practiceMinutes` (son 30 çalışma saati) ve
  `reminderPlan` (geçmişi tazelik için) kalıcı; "Verilerimi sil" ikisini de
  siler. `lib/trainer/app/reminder_context.dart` bağlamı yerel veriden kurar.
- Testler: `test/application/reminder_planner_test.dart` 12 test. Tam kapı:
  **1233 test geçti**, 2 opt-in atlandı; analyze/format temiz.
- Sınırlar: gerçek cihazda bildirim teslimi, iOS arka plan zamanlaması,
  saat dilimi değişimi ve Android tam zamanlı alarm davranışı denenmedi.
  Etki (bildirim → 2 saatte çalışma) ölçülmedi. Commit yok.

## 2026-11-03 — REL-11 imzalı App Store IPA

`flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
--export-method app-store` (commit 8139a96 üzerinde) geçti:
`build/ios/ipa/Vocalart.ipa` 33,4 MB; arşiv 198,3 MB. İmza "Apple
Distribution: MENNAN SEVIM (L3Z9U2B39K)" (Xcode bulut yönetimli dağıtım
sertifikası), App Store profili `com.mennansevim.vocalart`. Sürüm 1.0.0;
Xcode `manageAppVersionAndBuildNumber` ile IPA build numarasını 2 yaptı
(arşiv ve pubspec 1). IPA'da 31 piyano WAV + katalog var;
`ITSAppUsesNonExemptEncryption=false`. Uyarı: açılış görseli Flutter
varsayılanı. Yükleme yapılmadı (ayrı kullanıcı yetkisi). Gerçek cihazda
çalıştırılmadı.

## 2026-11-04 — DESIGN-09 Figma Make teması

Rakip incelemesi (`docs/research/2026-11-04-voice-coach-screen-template.md`)
→ Figma AI promptu (`docs/design/figma-ai-prompt-2026-11-04.md`) → yayınlanan
Make prototipi (<https://outer-cane-45483491.figma.site/>; MCP dosyayı
yetki yüzünden okuyamadı, ekranlar tarayıcıda gezildi) → inceleme ve plan
(`docs/design/figma-make-review-2026-11-04.md`).

- `lib/trainer/ui/kit.dart` `TC`: canvas F7F8FA, ink/hero 222539, body
  45485A, muted 6B6E80, line E6E8EF, primary 6A56E0 (primarySoft üstünde
  4,54:1), primaryDeep 5844C9, primarySoft/navPill F0EDFF, sun F2B96D,
  teal 45B4AC (yalnız dolgu), green 2F7F7A (4,73:1 metin).
- `TT.display` Lora → Inter 22/700 (kart başlığı, sayfa başlığından küçük);
  h1 28/700, h2 22/700. `AppCard` köşe 18 ve beyaz kartta 1px `TC.line`;
  `BigButton` köşe 14, pasif dolgu E4E6ED. `ChoirWave` rest 4A4D66.
- `test/support/visible_text_contrast.dart`: `textContrastGuideline`
  başarısızlıklarından yalnız boya kutusu semantik düğümünü aşan (yani
  kaydırma alanınca kesilen) metinleri düşürür. `accessibility_audit_test`
  bunu kullanıyor; `visible_text_contrast_test` tam görünen soluk metnin
  hâlâ kaldığını ve kesik metnin atlandığını sınar. Sebep: yatay ve 2.0
  ölçekte alt menünün kestiği satırlar zemin + menü çizgisiyle ölçülüp
  1,15 bulunuyordu; renkler değil geometri.
- Kontrol: `dart tool/quality_check.dart` → **1235 test geçti**, 2 opt-in
  atlandı; analyze/format temiz. Bugün, Ses, Koro, İlerleme, Ayarlar test
  görüntüleri `design-exports/tema-2026-11-04/` (gözle kontrol edildi).
- Sınırlar: yerleşim değişmedi (sekme yapısı, Bugün, kütüphane sonraki
  adımlar). Simülatör ve gerçek cihazda bakılmadı. Commit yok.

## 2026-11-04 — NAV-02 dört sekmeli alt menü

- `lib/trainer/home/home_shell.dart`: sekmeler `tab_0` Bugün (ev ikonu),
  `tab_1` Egzersizler (ızgara; gövde hâlâ `KoroHub`), `tab_koro` Koro (rol
  veya koro varsa), `tab_2` Gelişim. `tab_3` Ayarlar kalktı.
- `lib/trainer/settings/settings_tab.dart`: `ProfileButton` (48px dokunma
  alanı, 40px koyu daire, "Ayarlar" semantik etiketi, `open_settings`) ve
  `SettingsScreen` (geri oklu `CrumbBar` + mevcut `SettingsTab`). Veri
  silme başarılı olunca `popUntil(isFirst)` ile girişe dönülür; başarısız
  olunca sayfa ve uyarı kalır.
- Profil düğmesi: Bugün (seri çipinin yanında), Egzersizler ve Gelişim
  (`tabHeader`/`_Header` yeni `trailing` yuvası), Koro (`ChoirTab.trailing`).
  Egzersizler başlığı "Keşfet / Egzersizler", Gelişim "Yolculuğun / Gelişim".
- Metinler: "Ses sekmesi" → "Egzersizler sekmesi", "İlerleme sekmesi" →
  "Gelişim sekmesi" (onboarding, ayarlar, ses parçası seçici, oturum sonu).
- Testler: `tab_3` dokunuşları `open_settings` oldu; İngilizce turu ve dil
  testi ayarlar sayfası alt menüyü örttüğü için kontrolleri yeniden sıraladı.
  `dart tool/quality_check.dart` → **1235 test geçti**, 2 opt-in atlandı;
  analyze/format temiz. Görüntüler `design-exports/menu-2026-11-04/` (gözle
  kontrol edildi).
- Sınırlar: Egzersizler içeriği ve Bugün yerleşimi değişmedi. Simülatör ve
  gerçek cihazda bakılmadı. Commit yok.

## 2026-11-04 — REL-11a iOS artifact doğrulama kapısı

- `scripts/release/verify_ios_ipa.py`: IPA'yı çıkarmadan bounded ZIP olarak
  denetler; traversal/symlink/toplam boyut, tek ana app, bundle adı/kimliği,
  sürüm/build/minimum OS, `ITSAppUsesNonExemptEncryption=false`, executable,
  CodeResources ve embedded profile zorunlu.
- `security cms` ile profile decode edilir; application-identifier,
  `get-task-allow=false`, cihaz/ad-hoc/enterprise işaretlerinin yokluğu ve
  son kullanma tarihi fail-closed kontrol edilir.
- `python3 -I scripts/release/test_verify_ios_ipa.py`: **3 test geçti**;
  yanlış bundle/şifreleme beyanı, development ve süresi dolmuş profile
  senaryoları reddedildi. `py_compile` temiz.
- Gerçek `build/ios/ipa/Vocalart.ipa` exit 0: Vocalart,
  `com.mennansevim.vocalart`, 1.0.0 build 2, minimum iOS 15.0, App Store
  profile 2027-09-25'e kadar geçerli.
- `dart tool/quality_check.dart` exit 0: **1235 test geçti**, 2 opt-in
  atlandı; analyze/format temiz.
- Sınırlar: upload/App Store sunucu kabulü, tüm codesign kriptografik zinciri,
  kurulum ve fiziksel cihaz çalışması doğrulanmadı. Yükleme/push/deploy yok.

## 2026-11-04 — REL-11b iOS sürüm tek kaynağı

- Bulguda arşiv/pubspec `1.0.0+1`, export edilen imzalı IPA `1.0.0+2` idi;
  Xcode export build numarasını sessiz artırmıştı.
- `pubspec.yaml` imzalı artifact ile `1.0.0+2` olarak hizalandı.
  `verify_ios_ipa.py` strict pubspec `semver+build` okur ve IPA marketing/build
  değerlerini exact-match ister; eski veya otomatik değiştirilmiş artifact
  fail-closed reddedilir.
- `python3 -I scripts/release/test_verify_ios_ipa.py`: **5 test geçti**;
  sürüm ayrışması ve bozuk pubspec de kapsandı. Gerçek IPA 1.0.0+2 ile geçti.
- `dart tool/quality_check.dart` exit 0: **1235 test geçti**, 2 opt-in
  atlandı; analyze/format temiz.
- Upload, mağaza işlemi, push/deploy veya cihaz kurulumu yapılmadı.

## 2026-11-04 — REL-11c iOS codesign kapısı

- IPA archive duplicate path'leri artık fail-closed reddediliyor.
- Önceki path/symlink/count/byte bütçelerinden geçen archive geçici klasöre
  açılıyor; `/usr/bin/codesign --verify --deep --strict --verbose=2` ana app
  ve nested imza zincirini doğrulamadan rapor başarı vermiyor.
- `python3 -I scripts/release/test_verify_ios_ipa.py`: **7 test geçti**;
  imza doğrulayıcı hatası ve duplicate archive path regresyonları eklendi.
  `py_compile` temiz.
- Gerçek `build/ios/ipa/Vocalart.ipa`: codesign exit 0 ve önceki kimlik,
  sürüm, profile, şifreleme kapılarının tamamı geçti.
- `dart tool/quality_check.dart` exit 0: **1236 test geçti**, 2 opt-in
  atlandı; analyze/format temiz.
- Apple sunucu kabulü, upload/TestFlight dağıtımı veya fiziksel cihaz kurulumu
  değildir. Upload/push/deploy yapılmadı.

## 2026-11-04 — REL-11d Apple sahiplik zinciri

- Profile `application-identifier` artık suffix değil exact
  `L3Z9U2B39K.com.mennansevim.vocalart`; profile `TeamIdentifier` listesi ve
  `com.apple.developer.team-identifier` entitlement'ı da exact eşleşir.
- `codesign -dv --verbose=4` çıktısında exact bundle ID, Team ID ve ilk
  authority'nin `Apple Distribution:` olması zorunlu; farklı sahibin geçerli
  imzası kabul edilmez.
- Python paketi **9 test**; yanlış profile team ve yanlış signature team
  regresyonları eklendi. Güncel gerçek 1.0.0 build 3 IPA; team
  `L3Z9U2B39K`, Vocalart app id ve Apple Distribution authority ile geçti.
- `dart tool/quality_check.dart` exit 0: **1259 test geçti**, 2 opt-in
  atlandı; analyze/format temiz.
- Upload, App Store sunucu kabulü, cihaz kurulumu, push/deploy yapılmadı.

## 2026-11-04 — DESIGN-10 Bugün yerleşimi

- `PlayTab` (`lib/trainer/home/home_shell.dart`): başlıkta büyük harf tarih,
  seri çipi, profil düğmesi; "Merhaba[, ad]" ve "Bu hafta N gün çalıştın"
  (pazartesiden bugüne soru çözülen günler; tahmini dakika gösterilmez).
- `_DailyRoute`: koyu plan kartı; `_PlanBar` parça sayısı o günkü rota
  adımlarından gelir (sabit 4 değil), tamamlanan adımlar teal. `today_begin`
  kartın içinde; ses aralığı bağlantısı (ADR-040) korunur. Adım kartları ve
  gizlilik notu kart altında.
- Yeni: `_QuickCard` (`quick_<beceri>`) yatay satır, `_ResumeCard`
  (`today_resume`) yalnız son çalışılan beceri varsa, tamamlanan/toplam ders
  ve ilerleme çubuğu.
- Beceri ızgarası `KoroHub` başına "Kulak eğitimi" olarak taşındı
  (`skill_<beceri>` anahtarları aynı).
- `VisibleTextContrastGuideline`: boya kutusu düğümü herhangi bir kenardan
  aşan metin kesik sayılır (yatay satırdaki ekran dışı kart).
- Testler: Bugün'den beceri açan testler `quick_*` ya da önce `tab_1`
  kullanıyor; Egzersizler testi aralık testine kaydırıyor.
- `dart tool/quality_check.dart` exit 0: **1235 test geçti**, 2 opt-in
  atlandı; format/analyze temiz.
- Ekranlar: `design-exports/bugun-2026-11-04/`. Simülatör/cihazda
  bakılmadı; commit yok.

## 2026-11-04 — DESIGN-11 Egzersizler kütüphanesi

- `KoroHub` (`lib/trainer/koro/koro_hub.dart`) StatefulWidget oldu;
  `_Category` filtresi (Tümü, Isınma, Kulak, Ses, Ritim, Çok sesli) ve
  `_Exercise` listesi. "Tümü" kategorileri başlıklı bölümler halinde,
  tek kategori yalnız kendi ızgarasını gösterir.
- `_CategoryChip`: 38 dp hap, 48 dp dokunma alanı, seçili `TC.ink`; çip
  satırı liste dışında, kenardan kenara yatay kayar (`lib_categories`).
- `_RangeCard` (`koro_range`) Tümü ve Ses'te; DENEYSEL etiketi, son ölçüm
  "taslak" ibaresiyle.
- `_ExerciseCard`: ikon, başlık, açıklama; altta yalnız kulak yollarında
  ölçülen ders ilerlemesi, diğerlerinde durum etiketi. Süre/seviye/üye
  gibi ölçülmeyen alanlar eklenmedi (prototip hata 4–7 ilkesi).
- Yeni test: kategori filtresi (Ritim'de 3 TASLAK, Kulak'ta DENEYSEL yok,
  ders sayısı metni, Ses'te aralık kartı). Egzersizler ve tur testleri
  dikey listeyi açıkça seçiyor (yatay çip satırı ikinci Scrollable).
- `dart tool/quality_check.dart` exit 0: **1236 test geçti**, 2 opt-in
  atlandı; format/analyze temiz. Opt-in ekran turu (`TOUR_DIR`) da geçti.
- Ekranlar: `design-exports/egzersizler-2026-11-04/`. Simülatör/cihazda
  bakılmadı; commit yok.

## 2026-11-04 — DESIGN-12 detay → canlı → sonuç

- `skill_screen.dart` `_Summary`: güneş renkli beceri ikonu, başlık 26,
  koyu iz üstünde teal ustalık çubuğu.
- `lesson_flow.dart` isteğe bağlı ses kontrolü:
  - `sing_target` hedef nota; `SingSteps` faz çubuğu (referencePlaying →
    waiting → responding → assessing/analyzing), sözlü durum satırı aynı.
  - `SingDeviationScale` (`sing_scale`): dikey ölçek, tiz yukarıda; yalnız
    `octaveOffset == 0` iken ±100 sentle sınırlı nötr (ink) işaret.
    Yanlış oktavda işaret yok, "Bir oktav tiz/pes söylendi".
  - `_singOutcomeLabel` yanlış oktavda "oktav tiz/pes, hedef perde değil"
    ekler. `SingNotCounted` (`sing_not_counted`): retry ya da kararlı aday
    yoksa renksiz "Ses ölçülemedi · bu deneme sayılmadı".
  - Gerçek zamanlı perde çizgisi eklenmedi: SESSION-01 kaydı sonradan
    analiz eder; canlı akış yok. Skor kapalı (`scoringEnabled=false`).
- `session_end.dart`: koyu kartta `_ScoreRing` (ilk deneme oranı), ölçüm
  kaynağı satırı, `_Stat` çipleri (% ilk deneme, +XP). Kanıt kartları aynı.
- Testler: aynı oktavda ölçek + "Hedef perde"; oktav tiz denemesinde metin,
  "Hedef perde" yok; sessizlikte `sing_not_counted`, ölçek ve fark yok.
  Fake backend/sentetik sinyal — cihaz/insan sesi kanıtı değildir.
- `dart tool/quality_check.dart` exit 0: **1238 test geçti**, 2 opt-in
  atlandı. Ekranlar: `design-exports/detay-canli-2026-11-04/`. Commit yok.

## 2026-11-04 — DESIGN-13 Gelişim ve Koro

- `stats_tab.dart`:
  - `_LevelCard`: başlık 26, teal ilerleme; `_HeroFigure` üçlüsü
    (`totalQuestions`, `activeDayCount`, `streak`). Çalışma süresi
    ölçülmediği için dakika gösterilmez (prototip hata 4).
  - Son 7 gün çubukları: bugün teal, diğerleri açık mor.
  - `_RangeCard` (`stats_range`): `koroRange` yoksa "Ölçülmedi" + aralık
    testine bağlantı; varsa Do2–Do6 şeridi, "TASLAK ÖLÇÜM" etiketi ve
    "doğrulanmış ses aralığı değildir" notu (hata 5).
  - `_suggestion` + `_SuggestionCard` (`stats_suggest`): ≥10 cevaplı
    beceriler arasında en düşük ilk deneme doğruluğu; deterministik, yoksa
    gizli.
- `choir_tab.dart` `_ChoirCard`: güneş ikon kutusu, 26 pt koro adı. Üye
  sayısı, besteci gibi veride olmayan alanlar eklenmedi (hata 7).
- Testler: 9 cevapta öneri yok + "Ölçülmedi"; ölçülmüş aralıkta "TASLAK
  ÖLÇÜM" ve %50 öneri.
- `dart tool/quality_check.dart` exit 0: **1240 test geçti**, 2 opt-in
  atlandı. Ekranlar: `design-exports/gelisim-koro-2026-11-04/`. Commit yok.

## 2026-11-04 — REL-12 tasarım IPA'sı (1.0.0+3)

- Kaynak: commit 4e7591e (tasarım) + çalışma ağacındaki REL-11 değişiklikleri.
- `pubspec.yaml` 1.0.0+2 → 1.0.0+3 (build 2 daha önce export edilmişti).
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<önceki ExportOptions, manageAppVersionAndBuildNumber=false>`
  exit 0; `build/ios/ipa/Vocalart.ipa` 33,2 MB. Uyarı: açılış görseli
  Flutter varsayılanı.
- `python3 -I scripts/release/test_verify_ios_ipa.py`: 7/7.
  `verify_ios_ipa.py` gerçek IPA: passed — com.mennansevim.vocalart,
  Vocalart, 1.0.0 (3), iOS 15.0, codesign doğrulandı, App Store profile
  2027-09-25'e kadar.
- Önceki 1.0.0 (2) IPA `build/ios/ipa-1.0.0+2/` altına taşındı.
- Upload, TestFlight, cihaz kurulumu yapılmadı (ayrı kullanıcı yetkisi).

## 2026-11-05 — REL-11i tüm privacy manifest zinciri

- `verify_all_privacy_manifests`, ana app altındaki tüm app/framework/plugin
  `PrivacyInfo.xcprivacy` dosyalarını bounded plist olarak okuyor (en çok 100).
- Her manifest `tracking=false`, boş tracking-domain ve collected-data listesi
  taşımalı; required-reason API girdilerinde non-empty kategori ve neden listesi
  zorunlu. App-owned exact FileTimestamp/C617.1 kapısı ayrıca korunuyor.
- Embedded tracking ve bozuk required-reason beyanı testleriyle Python paketi
  14/14; pycompile ve diff check temiz.
- Gerçek 1.0.0 (6) IPA'da app manifesti, Flutter framework ve 6 plugin bundle
  olmak üzere 8 privacy manifest geçti.
- Mağaza gizlilik formu, hukuk incelemesi, upload ve cihaz kabulü yapılmadı.

## 2026-11-05 — REL-11h device platform/minimum OS kapısı

- `verify_device_platforms`, ana app ve embedded framework executable'larının
  `LC_BUILD_VERSION` bilgisini `/usr/bin/xcrun vtool -show-build` ile okuyor.
- Exact `IOS` dışında platform reddedilir; böylece `lipo`da arm64 görünen Apple
  Silicon simulator slice'ı da geçemez.
- Ana Mach-O minimum OS app Info.plist ile exact-match; embedded framework
  minimum OS değeri uygulamanınkinden büyük olamaz.
- Simulator ve uyumsuz framework senaryolarıyla Python paketi 13/13;
  pycompile temiz. Gerçek 1.0.0 (6) IPA'da Runner 15.0, App/Flutter/objective_c
  framework'leri IOS 13.0 — 4 bundle geçti.
- Upload, App Store sunucu kabulü, fiziksel cihaz çalışma/performance kanıtı
  değildir.

## 2026-11-04 — MIC-01 mikrofon testi (tanışma + Ayarlar)

- `lib/domain/audio/mic_check.dart`: `MicCheckStatus` (ready, noisyRoom,
  tooQuiet, tooLoud, permissionDenied, notMeasured) + `MicCheckGap`.
  `afterSilence` / `afterVoice` yalnız mevcut `NoiseFloorStatus` ve
  `CaptureQualityStatus` değerlerini eşler; yeni eşik/tolerans yok.
  lowSignalToNoise taban geçtikten sonra geldiği için "kısık" sayılır.
  `scoringEnabled = false`.
- `lib/application/mic_check_session.dart`: `MicCheckController` — izin →
  sessizlik kaydı → hazırlan → ses kaydı → değerlendirme. Her klip bir kez
  okunur ve silinir; ses yolu iki adım arasında tekrar okunur (değişirse
  kalibrasyon geçersiz → "Ölçülemedi"). Kesinti/iptal geç sonuç yayınlamaz.
  Giriş seviyesi yalnız gösterge. Kapanışta önce mikrofon bırakılır.
- `lib/trainer/prepare/mic_check_screen.dart`: adımlar, faz kartı, seviye
  çubuğu, sonuç kartı (öneriler + ham dBFS/ayrışma "cihaza göre
  ayarlanmamış"), izin yoksa "Ayarları aç". Canlı ses yoksa nötr
  "başlatılamadı". Ekran son durumu döndürür.
- Tanışma: `Ob.mic` adımı (Atla/Devam), sayaç 5 → 6; kalıcı adım adları
  uyumlu. Ayarlar: `settings_mic_check`. Mevcut onboarding testleri,
  integration journey ve `.maestro/01_onboarding_fresh.yaml` yeni adım için
  güncellendi (Maestro/integration bu oturumda çalıştırılmadı).
- Testler: `test/application/mic_check_session_test.dart` (7),
  `test/trainer/mic_check_screen_test.dart` (10, a11y/kontrast dahil),
  `trainer_app_test.dart` +2 (tanışma adımı, Ayarlar girişi). Hepsi fake
  backend + sentetik sinyal; cihaz/insan sesi kanıtı değildir.
- `dart tool/quality_check.dart` exit 0: **1259 test geçti**, 2 opt-in
  atlandı. Gerçek cihaz/mikrofon doğrulaması yapılmadı. Commit yok.
- Not: ortak `TopBar`/`BackSquare` 44 pt; Android 48 dp tap hedefine uymuyor
  (kit genelinde ayrı iş).

## 2026-11-04 — DESIGN-14, yeni Figma Make şablonu

**Kullanıcı isteği:** `https://outer-cane-45483491.figma.site/` şablonunu
birebir uygulamak; kararsız noktalarda inisiyatif.

### Uygulananlar

- Kaynak: sitenin derlenmiş `App.tsx`/CSS paketi okundu (indirme yalnız
  scratchpad'e, çalıştırılmadı). Son CSS katmanı esas alındı.
- `lib/trainer/ui/kit.dart`: yeni `TC` paleti, `toneAt`/`ToneIcon` (lavanta,
  mercan, lime döngüsü), `TT.section`, mercan eyebrow, 29 pt w800 başlık.
  `BigButton` varsayılanı lime + koyu "ledge" gölge (basınca iner);
  `AppCard` sert alt gölge, 20 radius; `HeroCard` aubergine, lavanta gölge,
  `HeroOrbs.plan/level` halkaları; `BackSquare` 48 dp hedefli yuvarlak kart.
- `home_shell.dart`: Bugün başlığı, seri çipi, `_WeekChip`, orb'lu plan kartı
  ve etiketli `_PlanBar`, `_SectionHeading` + "Tümünü gör", hızlı/kaldığın
  yerden kartları, koro satırı, alt menü (aktif `#432A72`, pill `#E8DDFF`).
- `settings_tab.dart` `ProfileButton`: baş harf, lime nokta, gölge.
- `koro_hub.dart`: arama (Türkçe I/İ katlamalı), boş durum, mercan aralık
  kartı, tek "Tüm egzersizler" başlığı ve sayaç.
- `stats_tab.dart`: "Sesinin haritası", seviye kartı halkası, lime ilerleme,
  mor çubuklar, cümle düzeni başlıklar.
- Ders, pratik, aralık testi, kaç ses ve koro hero düğmeleri lime; "Hayır"
  düğmesi `coralDeep` (beyaz metin kontrastı).

### Kararlar / sapmalar

- Ölçülmeyen değer üretilmedi: kartlardaki "2 dk", seviye, "%80", "+40 XP"
  gibi örnek veriler yerine gerçek ders/soru/gün sayıları.
- Haftalık hedef store'da yok; çip 7 gün noktası ve gerçek aktif gün sayısı
  gösterir.
- Plan kartının altındaki rota adımları korundu (tekrar kartları ve ses adımı
  başka yerden açılmıyor).
- Kullanıcı onayıyla Manrope eklendi: resmî `googlefonts/manrope` deposundan
  Regular/Medium/SemiBold/Bold/ExtraBold statik TTF ve Google Fonts
  `OFL.txt` (`assets/fonts/OFL-Manrope.txt`). Tema ve ekran turu yükleyicisi
  Manrope kullanıyor; Inter dosyaları pubspec'te duruyor ama trainer teması
  artık kullanmıyor (kaldırma ayrı karar).
- Gerçek font ile kontrast denetimi 12 pt muted metni 3.88, 11 pt menü
  etiketini 3.09 ölçtü: `TT.small` w500, pasif menü etiketi `TC.body` w600
  yapıldı; denetim yeniden geçti.

### Doğrulama

- `dart tool/quality_check.dart`: format → analyze → **1259 test + 2 skip**
  geçti. Değişen testler: rota "~3 DK" metni, aralık kartı başlığı, sonuç
  ekranında kanıt kartına kaydırma.
- Ekran turu: `design-exports/figma-yeni-sablon-2026-11-04/`.
- Simülatör, fiziksel cihaz ve gerçek kullanıcı görsel kabulü yapılmadı.

## 2026-11-04 — RANGE-03, aralık testi algılama incelemesi ve çekim süresi

**Kullanıcı isteği:** Ses algılama "verdiğim Python koduyla" düzgün mü;
algılamada sorun var gibi. Sonra: çekimi 3 sn yap, baştaki sessizliği kırp.

### Bulgular

- Repoda/oturumlarda tek Python adayı `../voice-recognizer/main.py`
  (1024 örnek FFT argmax). Uygulama onu kullanmıyor; aralık testi
  `RecordingPitchAnalyzer` + `YinPitchFrameAnalyzer` (48 kHz, efektsiz kayıt)
  ve Agora `matchToTarget` portu (±40 sent, yanlış oktav ulaşılmadı).
- Geçici sentetik deney (silindi): YIN 14 senaryonun 12'sinde doğru; oktav
  kayması doğru biçimde reddedildi; 1,4 sn geç başlayan doğru ses 2 sn
  çekimde reddedildi. Python yöntemi E2→F2, C6→E11, zayıf temelde oktav
  hatası ve spektrum aynasından "F11" üretti.

### Uygulananlar

- `range_test.dart`: `_takeLength` 3 sn; metinler "3 saniye", düğme
  "Söyle (3 sn)". `evaluateRangeEvidence`: `minVoicedSeconds = 0.7`
  (eski miktarla aynı), `minVoicedContinuity = 0.35` ilk–son periyodik
  çerçeve aralığında; yeni nötr mesajlar ("Ses çok kısa duyuldu", "Ses sık
  sık kesildi"). Dağılım ve oktav kuralları değişmedi.
- Testler: geç başlama/sonda sessizlik kabul, 0,4 sn kısa ses, kesik ses ve
  oktav sıçraması reddi.

### Doğrulama ve sınırlar

- `dart tool/quality_check.dart`: **1263 test + 2 skip**, analyze/format temiz.
- Sentetik sinyal; mikrofon açılma gecikmesi, gerçek insan sesi ve cihaz
  benchmark'ı ölçülmedi. 0,7 sn/0,35 taslak hipotez olarak kalır.

## 2026-11-04 — REL-13 IPA 1.0.0+4

- Kaynak: commit edilmemiş çalışma ağacı (DESIGN-14, Manrope, RANGE-03 ve
  önceki MIC-01/REL-11 değişiklikleri).
- `pubspec.yaml` 1.0.0+3 → 1.0.0+4; önceki IPA `build/ios/ipa-1.0.0+3/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<REL-12 ExportOptions, manageAppVersionAndBuildNumber=false>`
  exit 0; `build/ios/ipa/Vocalart.ipa` 33,5 MB. Uyarı: açılış görseli
  Flutter varsayılanı.
- `python3 -I scripts/release/test_verify_ios_ipa.py`: 9/9.
  `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (4), iOS 15.0,
  codesign doğrulandı, Apple Distribution L3Z9U2B39K, profile 2027-09-25.
- Upload, TestFlight, cihaz kurulumu yapılmadı (ayrı kullanıcı yetkisi).

## 2026-11-04 — REL-11e imzalı entitlement zinciri

- `verify_codesign`, strict bundle/nested imza doğrulamasından sonra ana app'in
  imzalı entitlement plist'ini `codesign -d --entitlements` ile okuyor; komut
  hatası, bozuk plist veya sözlük dışı sonuç fail-closed.
- IPA kapısı imzalı `application-identifier` değerini profile ile, imzalı team
  kimliğini beklenen `L3Z9U2B39K` ile exact-match karşılaştırıyor ve
  `get-task-allow=false` istiyor.
- Test fake imzası gerçek kanıt biçimine taşındı; başka team/application
  entitlement'ı reddi kapsandı. Paket 9/9 ve pycompile temiz; tam kalite
  kapısı 1269 test + 2 opt-in skip, analyze/format temiz geçti.
- Gerçek `build/ios/ipa/Vocalart.ipa` geçti: 1.0.0 (4), Apple Distribution,
  profile 2027-09-25, imzalı production entitlement zinciri doğrulandı.
- Upload, TestFlight/App Store sunucu kabulü veya fiziksel cihaz kurulumu
  yapılmadı.

## 2026-11-04 — FX-01 Hayalet Şerit ve Transient Hizalama

**Kullanıcı isteği:** Rakip araştırması ve 5 animasyonlu konseptten
(`design-exports/yanki-efektleri/index.html`) önerilen 1 ve 4'ü uygulamaya
taşı.

- `lib/features/melody/ghost_ribbon.dart`: `GhostRibbonData.build/fromEvidence`
  yalnız `aligned` hizalama ve `candidatesObserved` bölümlemede veri üretir.
  Bant zamanı bölümün pencere tahminidir (ölçülmüş onset değil). Kare tonu
  ham `1200·log2(f/f_ref)`; `wrongOctave` adımı ayrı renk, başarı sayılmaz.
  Çizim 1,2–3,2 sn; azaltılmış hareket ayarında anında tam.
- `MelodySessionOutcome.recording`: şerit için analiz kareleri (PCM yok).
- `lib/features/rhythm_imitation/transient_alignment.dart` ve `_Result`
  kartı: zaman çizelgesi girdilerinden bağlar; anchor ilk dokunuş.
- `RhythmImitationOutcome.referenceOnsetsMs/userOnsetsMs` (yalnız measured),
  `matchToleranceMs/onTimeToleranceMs` = `RhythmAnalysisDefaults` (120/10,
  değer değişmedi).
- Testler: `test/features/ghost_ribbon_test.dart` (3),
  `test/features/transient_alignment_test.dart` (3). 320 px/1.8× melodi
  akışında lejant taşması bulundu ve düzeltildi.

### Doğrulama ve sınırlar

- `dart tool/quality_check.dart`: **1269 test + 2 skip**, analyze/format temiz.
- Ekranlar simülatör/cihazda açılıp görülmedi; gerçek ses ve mikrofonla
  denenmedi. Konsept sayfasındaki ±25 sent iç bant ve ±30/±70 ms örnek
  eşikleri koda alınmadı; mevcut toleranslar kullanıldı.

## 2026-11-04 — REL-14 IPA 1.0.0+5

- Kaynak: commit edilmemiş çalışma ağacı (REL-13 içeriği + FX-01).
- `pubspec.yaml` 1.0.0+4 → 1.0.0+5; önceki IPA `build/ios/ipa-1.0.0+4/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<REL-13 ExportOptions, destination=export,
  manageAppVersionAndBuildNumber=false>` exit 0; `build/ios/ipa/Vocalart.ipa`
  33,5 MB. Uyarı: açılış görseli Flutter varsayılanı.
- `python3 -I scripts/release/test_verify_ios_ipa.py`: 9/9.
  `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (5), iOS 15.0,
  codesign ve imzalı entitlement doğrulandı, Apple Distribution L3Z9U2B39K,
  profile 2027-09-25.
- Upload, TestFlight, cihaz kurulumu yapılmadı (ayrı kullanıcı yetkisi).


## 2026-11-05 — RHY-UX-01 ritim tekrarı sadeleştirme

**Kullanıcı geri bildirimi (TestFlight):** hedefli tekrar sonrası çok fazla
buton/çip, sıradaki adım belirsiz; desenler kolaydan zora değil; vuruş alanı
çok büyük, altı görünmüyor; bitişi anlamak için ~3 sn beklemek gerekiyor.

- `lib/domain/content/rhythm_patterns.dart`: `RhythmPatternDifficulty` ve
  `orderedEasyToHard` — yalnız desen verisinden: yazılı zorluk, senkop
  (vuruşu boş ara giriş), ara vuruş sayısı, en kısa aralık (ms), vuruş
  sayısı; eşitlikte katalog sırası. İçerik sıralama sezgisidir, ölçüm değil.
  Ekran her kataloğu bu sırayla kullanır. Gönderilen `draftRhythmPatterns`
  ve `draftAksakPatterns` zaten bu sıradaydı (testle sabitlendi).
- `RhythmImitationController`: `followingPattern`/`advancePattern` (gezinme,
  kayıt yok), `retry()` (bitmiş denemeden aynı desen/bölümde yeni dinleme
  kotasıyla yeni deneme), `expectedTaps`, `finishWait`: tüm beklenen vuruşlar
  alınınca sessizlik süresi = en uzun referans aralığı + ±120 ms (en az
  600 ms, en çok `idleTimeout`). Eksik vuruşta 2,5 sn aynen.
- Ekran: cevap sırasında dinle kartı (dalga 96 → 64 px) + 136 px vuruş alanı +
  durum `n/N vuruş…` + `Bitirdim`. Sonuçta dinle kartı ve vuruş alanı gizlenir.
  Puanlı sonuç: özet + hizalama grafiği, tek birincil eylem (sonraki adım
  kartı ya da `Tekrar dene`), ikincil `Zor bölümü çalış`, metin bağlantıları
  (sonraki desen, puls kavramı, ölçüm ayrıntısı); vuruş çipleri ayrıntıda
  (grafik yoksa kartta kalır). Hedefli tekrar sonucu: kart içindeki yinelenen
  “Hedefli tekrar — puanlanmadı” öneki, çipler, `Tam zamanında hâlini
  göster` (`TransientAlignmentView.showSnapToggle`) ve ölçüm ayrıntısı kalktı;
  `Devam: tam deseni çal` + `Bu bölümü tekrar et` + `Sonraki desene geç`.
- Testler: `test/domain/content/rhythm_pattern_order_test.dart` (3),
  denetleyici `finishWait`/`retry`/`advancePattern` (2), ekran hedefli tekrar
  akışı (1); mevcut ekran testi yeni yerleşime uyarlandı.

### Doğrulama ve sınırlar

- `dart format --output=none --set-exit-if-changed lib test`: 376 dosya, değişiklik yok.
- `flutter analyze --no-pub`: sorun yok. `flutter test --no-pub`: **1276 geçti, 2 skip**.
- Rubrik, ±120 ms eşleşme/on-time pencereleri ve ustalık ölçütü değişmedi.
  Yakalama penceresi değişti: tam cevaptan sonra en uzun aralık + 120 ms'den
  geç gelen fazladan vuruş artık değerlendirmeye girmez (önceden “fazla”
  sayılırdı). Simülatör/cihazda görülmedi, TestFlight build alınmadı.


## 2026-11-05 — MEL-ECHO-01 ezgi tekrarı yeniden ve alkış çizimi

**Kullanıcı isteği (TestFlight):** “Ezgi tekrarı kısmını baştan yarat: önce
referans, sonra dinle, bitince desenleri karşılaştır ve kullanıcı görsün;
başarılıysa daha zor ezgilere geçsin; ezgileri çeşitlendir.” Ayrıca alkışla
ritim ekranındaki el görseli çok kötü bulundu.

### Uygulananlar

- `lib/trainer/koro/melody_echo_levels.dart`: 6 seviye × 5 ezgi (3–5 nota,
  en fazla bir oktav), `placeMelody` (aralık içine ±2 yarım ses kaydırmalı
  yerleşim, E2–C6), `echoRange` (ölçülen `koroRange` → koro partisi →
  53–69), `pickEchoMelody` (aynı ezgi arka arkaya gelmez).
- `lib/trainer/koro/melody_echo.dart`: `MelodySessionController` üstünde
  trainer görünümlü akış. Ortam ölçümü gerekiyorsa otomatik, sonra referans
  (600 ms ton + 200 ms boşluk zamanlamasıyla nota hapları yanar), 8 sn cevap,
  karşılaştırma (nota başına durum + `GhostRibbonView`, fazladan ses notu).
  Geçme = `wholeSequenceCorrect == true` ve yeniden deneme nedeni yok;
  `melodyEchoLevel` bir artar ve kaydedilir.
- `TrainerStore.melodyEchoLevel` (kayıt/okuma/sıfırlama). `koro_hub.dart`
  yeni ekranı açar (`deviceOnly`; widget testlerinde mikrofon açılmaz).
- `clap_rhythm.dart`: `_Hands` artık `_ClapPainter` — dört parmak +
  başparmaklı tek siluet avuçlar, mor manşet, bilekten dönme, temasta
  kıvılcım çizgileri.
- Test: `test/trainer/melody_echo_test.dart` (seviye kuralları, tüm
  partilerde aralık/80–1200 Hz, aralık önceliği, tekrar etmeyen seçim, sahte
  mikrofonla dinle→söyle→karşılaştır→seviye açıldı akışı, kalıcılık).

### Doğrulama ve sınırlar

- `dart tool/quality_check.dart`: format/analyze temiz, **1281 test geçti,
  2 skip**.
- Ekran görüntüleri yalnız widget testi render'ı; cihazda/TestFlight'ta
  denenmedi. Akış testi sentetik sinüsle geçti; insan sesiyle (vibrato,
  kayma) `wholeSequenceCorrect` kapısının ne kadar sıkı olduğu ölçülmedi.
- Referans sentetik ton; piyano kayıtları ve eğitimci içerik onayı açık.
- Test fontunda ♭ glifi yok (yalnız test görüntüsünde kutu); cihazda sistem
  fontu düşmesiyle görünmesi beklenir, doğrulanmadı.

## 2026-11-05 — RANGE-VIS-01 aralık testi ışık izi ve klavye haritası

**Kullanıcı isteği:** Animasyon araştırmasındaki B (ışık izi) + C (klavye
haritası) seçeneklerini ses aralığı testine uygula.

### Uygulananlar

- `lib/domain/audio/live_pitch_tracker.dart`: halka tampon, 16 kHz'e ortalama
  ile indirme, 1024 örneklik pencere, 320 örnek adım; yalnız gösterim.
- `PluginAudioLabBackend(livePcm: true)`: `startStream` (pcm16, 48 kHz),
  parçalara bölünmüş baytları taşır, RMS dBFS seviye, `liveSamples`; durdurunca
  aynı sahipli `recording.wav` dosyasını yazar (bütçe `readLabWav` ile aynı).
  Varsayılan (`false`) yol değişmedi.
- `range_test.dart`: `LivePitchProbe` arayüzü, `MicRangeProbe` canlı perde
  akışı; ekran izi tutar (deneme başına en fazla 150 nokta), eşleşmede 0,9 sn
  parlama. `range_visuals.dart`: `PitchTrail`, `KeyboardMap`.
  `_Staircase` kalktı.
- Test: `test/domain/live_pitch_tracker_test.dart` (220 Hz ±10 sent, sessizlik,
  sıfırlama).

### Doğrulama ve sınırlar

- `dart tool/quality_check.dart`: **1283 test geçti, 2 skip**; format/analyze
  temiz. Görünüm yalnız widget testi render'ıyla kontrol edildi.
- Cihazda/TestFlight'ta denenmedi; PCM akış kaydı ile eski dosya kaydının
  aynı analiz sonucunu verdiği gerçek mikrofonla karşılaştırılmadı.

## 2026-11-05 — ECHO-TRAIN-01 alkış eğitimi, canlı ezgi grafiği, dokunma sesi

**Kullanıcı isteği (simülatör):** Ezgi söylerken ses ve olması gereken
grafik aynı anda çizilsin; alkış sesi düzgün olsun, alkıştan sonra "sıra
sende" denip kullanıcı tekrar etsin; alkış ve ritim tekrarı eğitim modülü
olsun; ritim tekrarında dokundukça "tak" sesi çıksın; sıra kullanıcıya
geçince açık bir işaret verilsin.

### Uygulananlar

- `LiveSampleSource` (audio_capture), `PluginAudioLabBackend` ve
  `SyntheticMelodyBackend` uygular; ezgi kaydı `livePcm: true`.
- `melody_echo.dart`: `_EchoGraph` (referans bantları + canlı iz, örnek
  sayımıyla 20 ms zaman), oktav uyarlama (`_octaveAway`, ±350 sent içinde
  tam oktav), "çok pes/tiz" etiketi, `GhostRibbonView` kaldırıldı.
- `clap_onset_detector.dart`, `clap_rhythm.dart` (yeni sentez, sayım,
  `ClapListener`/`MicClapListener`, `clapRhythmsEasyToHard`, karşılaştırma
  çizimi, seviye), `your_turn.dart` (`YourTurnCue`, `renderGoCue`),
  `tap_sound.dart` (+ `RhythmImitationScreen.tapSound`).
- Testler: dedektör (sentetik alkış ±10 ms, ısınma, sessizlik/uğultu),
  alkış akışı (dinle→sayım→sıra sende→alkış→seviye), zorluk sırası.

### Doğrulama ve sınırlar

- `dart tool/quality_check.dart`: **1287 test geçti, 2 skip**.
- Simülatörde alkış ekranı, sayım ve "Sıra sende" bandı görüldü; ilk
  denemede mikrofon açılışı 1 sahte alkış saydı → 150 ms ısınma eklendi
  (cihazda doğrulanmadı). Gerçek el alkışı, hoparlör sızıntısı, kulaklık ve
  farklı odalarda dedektör eşikleri ölçülmedi; ritim tekrarı dokunma sesinin
  gecikmesi ölçülmedi.


## 2026-11-05 — FX-02 alkış kutlaması (etkileşim 1/3)

**Kullanıcı isteği:** Ses/aralık uygulamalarında top 5 tasarım incelemesi ve
göz dolduran animasyon seçenekleri; ardından alkış kutlaması, seviye
görselleştirici ve gerçek alkış algılamanın birer birer yapılması. İstenen
"Flutter Animations" skill'i makinede kurulu değildi; yerleşik Flutter
API'leri kullanıldı.

### Uygulananlar

- `docs/design/motion_lab.html`: Yousician, Simply Sing, Smule, Singing
  Carrots, Vanido incelemesi; 6 canlı prototip (kuyruklu yıldız şeridi,
  kilitlenen halka, ışık sütunlu klavye, nefes alan dinleme, kroma çarkı,
  aralık sonucu), katman/araç tablosu ve hareket token'ları. Ses simüle.
- `lib/trainer/ui/applause_burst.dart`: `ApplauseBurst(shot:, child:)`;
  `shot` artınca bir kez çalar, aynı değerle yeniden çizimde tekrar etmez.
  Yay rozeti, 3 dalga halka + konfeti (`ApplausePiece`, sabit tohum),
  dokunsal, azaltılmış hareket yolu, `RepaintBoundary` + `IgnorePointer`,
  semantik dışı (ekranın canlı bölge metni duyurulur).
- `lib/trainer/koro/clap_rhythm.dart`: `_cheers` sayacı yalnız
  `_passed(result)` doğruyken artar; `_Hands` `ApplauseBurst` içine alındı.
- `test/trainer/applause_burst_test.dart`: gizli başlangıç, tek oynatma ve
  temizlenme, yay aşımı, dokunsal sırası, iki dokunsal kapısı, azaltılmış
  hareket, konfeti tekrarlanabilirliği/yerçekimi.

### Değerlendirme

- Lottie: tasarımcı dosyası ve paket gerekir, veri bağlama yok. Rive: data
  binding güçlü ama `.riv` varlığı ve paket gerekir. Yerel `CustomPainter`
  + `SpringSimulation` en basit, test edilebilir ve bağımlılıksız.

### Doğrulama ve sınırlar

- `dart tool/quality_check.dart`: **1299 test + 2 skip temiz (format, analyze, test)**.
- Fiziksel iPhone'da görülmedi; dokunsal his, 120 Hz kare süresi ve gerçek
  alkışla tetiklenme kanıtsız. Alkış algılama hâlâ enerji onseti
  (`ClapOnsetDetector`); bu genlik eşiği alkış sınıflandırması değildir.

## 2026-11-05 — FX-03 Shazam tarzı dinleme küresi (aralık testi)

**Kullanıcı isteği:** Ses aralığı testinin dinleme kısmında Shazam benzeri,
yumuşak ve gerçekçi, mikrofon genliğine tepki veren dinleme animasyonu.
ShazamKit/müzik tanıma yok. Commit yapılmadı.

### Uygulananlar

- `lib/trainer/ui/audio_reactive_orb.dart`: `AudioReactiveOrb`
  (`phase`, `levelDb`, `size`, `rings` 4–6, `icon`, `onTap`,
  `semanticLabel`, `detectDb`), `OrbPhase`, saf `orbAmplitude` (dBFS → 0–1)
  ve `emaStep` (dt tabanlı, asimetrik zaman sabiti). Halkalar faz
  entegrasyonuyla akar, hız genlikle değişse de sıçramaz; renkler ~0,25 sn'de
  fazlar arası geçer. Durum `ChangeNotifier` modelinde; çizim
  `CustomPainter(repaint:)`, glif `AnimatedBuilder` ile ölçeklenir.
- `lib/trainer/koro/range_test.dart`: rahat ses sayfası ve dinleme sayfası
  küreyi gösterir (aynı konumda, geçiş yumuşak); merdivende 22 px ikon
  yerine 136 px küre (çalarken idle + hoparlör, dinlerken listening, tutunca
  completed, dönüşte ok). Seviye mevcut `RangeProbe.levelDb` akışı.
- `test/trainer/audio_reactive_orb_test.dart`: genlik eşlemesi, kare
  hızından bağımsız EMA, hızlı yükseliş/yavaş bırakış, animasyon + temiz
  dispose, azaltılmış harekette saat durması, etiketli düğme.
- `test/trainer/range_ladder_test.dart`: rahat ses sayfasında
  `pumpAndSettle` yerine sabit pump (idle küre sürekli nefes alır).

### Doğrulama ve sınırlar

- `flutter analyze --no-pub`: sorun yok. `flutter test --no-pub`:
  **1298 geçti, 2 skip, 1 hata** — hata eşzamanlı FX-02 oturumunun
  `applause_burst_test.dart` testi; `dart tool/quality_check.dart` formatı
  da yalnız o oturumun `applause_burst.dart` dosyasında durdu.
- Test içinde PNG'ye çizilip dört durum gözle kontrol edildi.
- Fiziksel iPhone'da görülmedi: kare süresi, gerçek sesle tepki ve
  `detectDb` (−38 dBFS) eşiği kanıtsız; seviye cihazlar arası kalibre değil.

- Fiziksel iPhone (kablosuz, iOS 27.2) için yerel release build kuruldu
  (1.0.0 build 5). İlk deneme Xcode build veritabanı disk I/O hatasıyla
  düştü; `flutter install` bu sırada eski uygulamayı kaldırdı, yerel veri
  kaybolmuş olabilir. Proje DerivedData önbelleği temizlenip yeniden
  build edildi. Kurulum cihaz kabulü değildir; his/dokunsal kullanıcı
  denemesini bekliyor.

## 2026-11-05 — FX-04 ses dalgaları, aralık testi dinleme anı

**Kullanıcı isteği:** Dinleme anında efekt notayla paralel hareket etsin;
"ucube" küre yerine profesyonel tasarım. 15 canlı taslak üretildi, kullanıcı
"ses dalgaları"nı seçti ve daha akışkan/etkili olmasını istedi. Commit yok.

### Uygulananlar

- `docs/design/range_listening_lab.html`: A–O, J+/O+, O1–O3 ve seçilen
  "son hâl" taslakları; ortak simüle ses, elle perde/güç sürgüleri, krem ve
  mor sahne zemini. Taslak sayfası olarak yayınlandı (özel bağlantı).
- `lib/trainer/koro/voice_waves.dart`: `OneEuroFilter`, `WaveSample`,
  `WaveTrack` (120 Hz sabit örnek, kare arası enterpolasyon, 6 sn pencere),
  `waveLock`/`waveColor` (ton üzerinden renk karışımı), `VoiceWaves`
  (`AnimationController` saati, `CustomPainter(repaint:)`,
  `RepaintBoundary`, azaltılmış harekette faz sabit).
- `lib/trainer/koro/range_test.dart`: merdivende küre kaldırıldı, ikon +
  başlık satırı geri geldi; `PitchTrail` yerine `VoiceWaves` (çalarken
  `reference`, dinlerken canlı perde + seviye, eşleşmede `flash`).
- `lib/trainer/koro/range_visuals.dart`: kullanılmayan `PitchTrail`
  silindi; `KeyboardMap` ve `rangeTracePoints` duruyor.
- `test/trainer/voice_waves_test.dart`: titreme bastırma, kayma takibi,
  reset, kare hızından bağımsız örnek sayısı, enterpolasyon/pencere,
  "notada" eşiğinin gerçek `judgeRangeTake` ile uyumu, widget yaşam döngüsü.

### Doğrulama ve sınırlar

- `flutter analyze --no-pub` temiz; `dart format` temiz; tam test
  **1306 geçti, 2 skip**.
- 1€ parametreleri sentetik ±6 sent titremeyle ayarlandı (gerçek perde
  izleyicisinin gürültüsüyle değil).
- Simülatörde piyano dalgası görüldü; ses dalgası test içi PNG ile kontrol
  edildi. Gerçek iPhone, gerçek ses ve 120 Hz his doğrulanmadı.

## 2026-11-05 — FX-05 nabız dizisi, aralık testi nota haritası

**Kullanıcı isteği:** Merdivendeki klavyeyi değiştir; notalar tize ve pese
giderken işaretlensin; estetik ve profesyonel. 20 canlı taslak üretildi
(`docs/design/range_map_lab.html`), kullanıcı 15 "Nabız dizisi"ni seçti.
Commit yok.

### Uygulananlar

- `lib/trainer/koro/pulse_chain.dart`: `ChainMark`, `ChainPhase`,
  `chainMarks(log)` (tutturulan kalır; yoksa son kaçırma/yanlış oktav),
  `PulseChain` (AnimationController saati, yay fiziği, efekt listesi,
  `RepaintBoundary`, azaltılmış harekette dalga/nabız/efekt yok).
- `lib/trainer/koro/range_test.dart`: `_LadderKeys` yerine `_LadderChain`;
  geri bildirimde hedef `last.targetMidi` (hem zincir hem dalgalar).
- `test/trainer/pulse_chain_test.dart`: işaret kuralları; tüm aşamalarda
  çizim ve temiz dispose.

### Doğrulama ve sınırlar

- `flutter analyze --no-pub` temiz; `dart format` temiz; tam test
  **1308 geçti, 2 skip**.
- Simülatörde piyano aşaması, dönüş ve kaçırma işareti görüldü; simülatör
  mikrofonu sessiz olduğundan tutturma görünümü test içi PNG ile kontrol
  edildi. Gerçek cihaz ve sesle doğrulanmadı.

## 2026-11-05 — REL-11f paketlenmiş privacy manifest kapısı

- `verify_app_privacy_manifest`, ana app'in `PrivacyInfo.xcprivacy` dosyasını
  bounded IPA girdisinden plist olarak okuyor; eksik/bozuk dosya reddediliyor.
- Ürün sözleşmesi artifact seviyesinde exact: `NSPrivacyTracking=false`, boş
  tracking-domain ve collected-data listeleri, yalnız FileTimestamp /
  `C617.1` required-reason API beyanı.
- Eksik manifest, tracking, toplanan veri ve yanlış reason senaryoları eklendi;
  Python doğrulayıcı paketi 11/11 ve pycompile temiz. Tam kalite kapısı 1308
  test + 2 opt-in skip, analyze/format temiz geçti.
- Gerçek `build/ios/ipa/Vocalart.ipa` geçti: 1.0.0 (5), App Store imzası,
  entitlement zinciri ve paketlenmiş privacy manifest doğrulandı.
- Bu kapı mağaza gizlilik formunu, hukuk incelemesini, upload'ı veya cihaz
  kabulünü tamamlamaz.

## 2026-11-05 — REL-11g device mimarisi kapısı

- `verify_device_architectures`, bounded extraction sonrasında ana app ve
  doğrudan gömülü `.framework` bundle'larının Info.plist/executable bağını
  doğrulayıp `lipo -archs` çalıştırıyor.
- Her executable exact `arm64` olmalı; eksik/bozuk bundle, x86_64 simulator
  slice veya universal/karışık architecture fail-closed.
- Eksik ve simulator architecture kanıtı testleriyle Python paketi 12/12;
  pycompile ve `git diff --check` temiz.
- Gerçek 1.0.0 (5) IPA geçti: Runner, App.framework, Flutter.framework ve
  objective_c.framework — toplam 4 Mach-O bundle yalnız arm64.
- Bu yerel artifact kapısı App Store sunucu kabulü, upload veya fiziksel cihaz
  çalışma/performance kanıtı değildir.

## 2026-11-06 — FX-06 "sıra sende" sahnesi, aralık testi

**Kullanıcı isteği:** "Şimdi sen söyle" anlaşılır değil; ekran büyüsün,
söylerken ses dalgası belirginleşsin, ilerleme söyleme bitince görünsün.
5 animasyonlu akış taslağı üretildi; kullanıcı 01 "Sahne büyür"ü seçti.
Commit yok.

### Uygulananlar

- `lib/trainer/koro/range_test.dart`: `_LadderView` içeriği
  `TweenAnimationBuilder` ile dinleme aşamasına göre canlanır (azaltılmış
  harekette anında); `_TurnCue` (mercan çip + açıklama, `range_title`
  anahtarı) ve `_TakeTimer` (yalnız gösterge geri sayım); dizi ve sayaç
  aynı yuvayı paylaşır, ekran zıplamaz.
- `lib/trainer/koro/voice_waves.dart`: 7 örnekten kısa parçalar çizilmez.
- `test/trainer/range_ladder_test.dart`: söyleme anında ipucu ve
  açıklama görünür, dizi gizli; sonuçta dizi geri gelir.
- `docs/design/range_scene_lab.html`: 5 akış taslağı.

### Doğrulama ve sınırlar

- Analyze ve format temiz; tam test **1309 geçti, 2 skip**.
- Simülatörde piyano, sıra sende ve geri sayım görüldü. Gerçek ses ve
  cihazla doğrulanmadı.

## 2026-11-06 — REL-15 IPA 1.0.0+6

- Kaynak: commit 915049b (FX-06 dahil). Çalışma ağacında başka oturumun
  commit edilmemiş doğrulayıcı/belge değişiklikleri vardı; uygulama kodu
  commit ile aynı.
- `pubspec.yaml` 1.0.0+5 → 1.0.0+6; önceki IPA `build/ios/ipa-1.0.0+5/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=build/ios/ipa-1.0.0+5/ExportOptions.plist` exit 0;
  `build/ios/ipa/Vocalart.ipa` 33,2 MB. Uyarı: açılış görseli varsayılan.
- `python3 -I scripts/release/test_verify_ios_ipa.py`: 12/12.
  `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (6), iOS 15.0,
  imza, imzalı entitlement, privacy manifest, cihaz mimarisi; Apple
  Distribution L3Z9U2B39K, profile 2027-09-25.
- Upload, TestFlight, cihaz kurulumu yapılmadı (ayrı kullanıcı yetkisi).

## 2026-11-05 — ONB-ROLE-02 çoklu rol seçimi

- Onboarding rol adımı `multi: true`; seçimler `answers['role']` listesinde.
- `TrainerStore.roles` eski tek-string kaydı da okur; `inChoir` Koro sekmesi
  (`home_shell.dart`) ve Hazır özetinde kullanılır.
- Rol eğitim paketini/rotayı değiştirmez; odak (`focus`) ilk trainer'ı seçer.
- `dart tool/quality_check.dart`: format/analyze temiz, 1309 test geçti, 2 skip.
- Açık: cihazda MIC-01 sessiz odada −18 dBFS "ortam gürültülü" raporu
  (kullanıcı gözlemi); eşik değiştirilmedi.

## 2026-11-05 — MIC-02 gürültü tabanı tanı değerleri

- Kullanıcı gerçek iPhone'da sessiz odada "Ortam gürültülü, −18 dBFS" gördü.
  WAV okuma (`Pcm16Wav.decode`) ve 20 ms RMS yolu incelendi, hata bulunmadı.
- `NoiseFloorCalibration` artık yalnız tanı amaçlı `dcOffset`, `peakDb`,
  `centredFloorDb` (DC çıkarılmış medyan) taşır; `toJson`'a eklendi. Status,
  eşikler (−45 dBFS, 12 dB burst) ve skor **değişmedi**.
- Mikrofon testi sonuç kartında ikinci satır: DC · tepe · DC'siz taban ·
  giriş › çıkış route.
- Testler: sabit ofsetli sentetik sessizlik tooNoisy kalır ama DC'siz taban
  ≈ −60 dBFS görünür; analiz edilmeyen girdide tanı null. Tam kapı 1311 test
  geçti, 2 skip; format/analyze temiz.
- Açık: kök neden cihazda tekrar ölçümle belirlenecek (DC mi, hoparlörden çalan
  ses mi, gerçek gürültü mü). Sentetik test cihaz kapısını geçmez.

## 2026-11-05 — REL-16 IPA 1.0.0+7

- Kaynak: commit 915049b + commit edilmemiş ONB-ROLE-02 (çoklu rol) ve MIC-02
  (mikrofon testi tanı satırı). Commit oluşturulmadı.
- `pubspec.yaml` 1.0.0+6 → 1.0.0+7; önceki IPA `build/ios/ipa-1.0.0+6/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=build/ios/ipa-1.0.0+6/ExportOptions.plist` exit 0;
  `build/ios/ipa/Vocalart.ipa` 33,5 MB. Uyarı: açılış görseli varsayılan.
- `python3 -I scripts/release/test_verify_ios_ipa.py`: 14/14.
  `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (7), iOS 15.0,
  imza, entitlement, privacy manifest, cihaz mimarisi; Apple Distribution
  L3Z9U2B39K, profile 2027-09-25.
- Yüklenmedi; TestFlight/cihaz kurulumu kullanıcıda. Yerel artifact kapısı
  cihaz veya mikrofon kanıtı değildir.

## 2026-11-05 — FX-07 ses dalgası kararlılığı + aralık sıralaması araştırması

- Sorun (kullanıcı, cihaz): ses verilince dalganın sol (geçmiş) tarafı
  titriyor. Neden: painter geçmişi her karede sabit 4 px ekran adımlarında
  yeniden örnekliyordu; şekil ve cümle kenarları ±4 px "sürünüyordu".
- `WaveTrack` artık örneklere kaymayan id verir (`newestId`, `byId`,
  `ageOf`); painter geçmişi her 6. örneğe (id ile, ≈3 px) sabitler, her nokta
  kendi anıyla sola kayar. Kısa cümle eşiği nokta sayısı yerine 24 px iz.
- Altı dalga katmanı artık hep sağdan sola, izin hızına yakın (0,85–1,30×
  parallax) akar; önceden tek/çift katmanlar ters yönlere gidiyordu.
- Test: id'ler pencere düşerken kaymaz, yaş düzenli artar. Tam kapı 1312
  test + 2 skip, analyze/format temiz. Akıcılık cihazda görülmedi.
- Sıralama/puan: araştırma yapıldı, kod yok. Rubrik ve "sıralama"
  karşılaştırma tabanı kullanıcı kararı bekliyor (kişisel geçmiş / literatür
  bandı / gerçek kullanıcılar — sonuncusu sunucu + izin gerektirir).
  Referans: eğitimsiz yetişkin şarkı aralığı ≈12–18 yarım ton; 1972 ASHA
  çalışmasında şarkıcı olmayanlar ≈18, şarkıcılar ≈23 yarım ton (modal).

## 2026-11-05 — RANGE-04 aralık puanı, kişisel sıralama, bilgi penceresi

- Kullanıcı kararı: "optimum şekilde hesapla" + nasıl hesaplandığı bilgi
  butonuyla popup'ta. Seçilen: puan + kişisel sıralama + araştırma bandı;
  başka kullanıcılarla sıralama yok (sunucu/izin yok).
- `lib/trainer/koro/range_score.dart`: puan = 0,60·genişlik + 0,25·isabet +
  0,15·ilk deneme (her biri 0–100). Genişlik = yarım ses / 36 (3 oktavda
  tavan). İsabet = eşleşen alımların ortalama `closeness` değeri. İlk deneme =
  öncesinde ölçülmüş ıskalama olmadan eşleşen nota oranı; `unmeasured` aleyhe
  sayılmaz. Octave-off/missed/unmeasured hiç eşleşme sayılmaz. Merdiven eşiği
  ve toleranslar değişmedi.
- Araştırma bandı (sıralama değil): <12 dar, 12–18 eğitimsiz yetişkin için
  tipik, 19–22 tipikten geniş, ≥23 şarkıcı ortalaması (JSHR 1972: şarkıcı
  olmayan ≈18, şarkıcı ≈23; örneklem küçük).
- `TrainerStore.rangeScores` (son 50, 0–100, kalıcı); `personalRank` eşitlikte
  daha iyi sırayı verir.
- Sonuç ekranı: "ARALIK PUANI" kartı (puan/100, üç çubuk, kişisel sıra, bant)
  ve ⓘ butonu → hesaplamayı bu testin sayılarıyla açıklayan AlertDialog.
- Testler: `range_score_test.dart` (ağırlıklar, parçalar, unmeasured, sıra,
  kalıcılık) + akış testinde puan 62, popup açılıp kapanıyor. Tam kapı 1321
  test + 2 skip, format/analyze temiz.
- Sınırlar: ağırlıklar ve 36 yarım ton tavanı benchmark değil, ürün kararı;
  insan/eğitmen holdout ile doğrulanmadı. Cihazda görülmedi.

## 2026-11-05 — REL-17 IPA 1.0.0+8

- Kaynak: commit 915049b + commit edilmemiş ONB-ROLE-02, MIC-02, FX-07
  (dalga kararlılığı) ve RANGE-04 (aralık puanı/sıra/bilgi penceresi).
- `pubspec.yaml` 1.0.0+7 → 1.0.0+8; önceki IPA `build/ios/ipa-1.0.0+7/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=build/ios/ipa-1.0.0+7/ExportOptions.plist` exit 0;
  `build/ios/ipa/Vocalart.ipa` 33,5 MB.
- `test_verify_ios_ipa.py` OK; `verify_ios_ipa.py --pubspec pubspec.yaml`:
  passed — 1.0.0 (8), iOS 15.0, imza, entitlement, privacy manifest, cihaz
  mimarisi; Apple Distribution L3Z9U2B39K, profile 2027-09-25.
- Yüklenmedi; cihaz/mikrofon kanıtı değildir.

## 2026-11-06 — REL-11j iOS izin/ürün beyanı kapısı

- `verify_ios_product_contract`, paketlenmiş ana Info.plist'i iPhoneOS device
  platformu/SDK, `LSRequiresIPhoneOS`, arm64 capability ve exact en+tr
  localization sözleşmesine bağlıyor.
- Beklenmeyen `UIBackgroundModes` ve `NSAllowsArbitraryLoads=true` reddedilir.
- Root, `en.lproj` ve `tr.lproj` InfoPlist metinlerindeki mikrofon açıklaması
  yalnız kullanıcı kayıt başlatınca cihazda kayıt/dinletme ürün beyanıyla exact
  eşleşir; eksik veya generic metin fail-closed.
- Simulator platformu, background audio, eksik localization ve değişmiş izin
  metni testleriyle Python paketi 16/16; pycompile temiz.
- Gerçek 1.0.0 (8) IPA izin/ürün kapısından geçti. Fiziksel izin diyaloğu,
  kalıcı ret → Ayarlar dönüşü, upload ve App Store kabulü yapılmadı.

## 2026-11-06 — FX-08 parçacık akışı, aralık testi

**Kullanıcı isteği:** Ses aralığı ekranındaki ses dalgasını sakin bir
"Parçacık akışı" ile değiştir; ekran düzeni, nota çizgileri, hedef bandı ve
test akışı korunsun; önizlemede hedefin altından A3'e yaklaşıp 3 sn kalan
demo, gerçek mikrofon verisinden ayrı. Commit yok.

### Uygulananlar

- `lib/trainer/koro/particle_flow.dart`: `ParticleFlow` (VoiceWaves ile aynı
  girdiler + `pitchSerial`, `holdSeconds`). 1024'lük sabit havuz, tek
  `drawVertices` çağrısı (yumuşak kenarlı altıgen parçacık), kare başına
  ayırma yok. `PitchSpikeGate` (≥150 sent sıçrama 3 tahminle onaylanır),
  1€ filtresi, `waveLock` ve `voiceWavesOnNoteCents` `voice_waves.dart`'tan
  paylaşılır. `flowColor`: mor → yumuşak yeşil (TC.teal) ton rampası.
  Ses şiddeti yalnız yayım hızı/yayılma; dikey konum yalnız perde. Ses yokken
  yayım yok, filtre 0,15 sn sonra sıfırlanır, her şey söndüğünde ticker durur.
  ✓ yalnız `flash` (kaydın gerçek yargısı) ile; halka hedefteki süreyi
  gösterir, başarı değildir. Azaltılmış harekette parçacık/hale çizilmez.
- `lib/trainer/koro/range_test.dart`: `VoiceWaves` → `ParticleFlow`;
  `pitchSerial: trace.length`, `holdSeconds` = `_takeLength`.
- `lib/trainer/koro/particle_flow_demo.dart`: `ParticleFlowDemoScript`
  (0,4 sn sessizlik, 1,8 sn A3'ün 2,6 yarım ton altından yükseliş, 3 sn
  tutuş, 1,6 sn dinlenme; döngü), `ParticleFlowDemo` ("DEMO · ÖRNEK VERİ"),
  `@Preview`. Uygulama tarafından içe aktarılmaz.
- `test/trainer/particle_flow_test.dart`: sıçrama kapısı, renk uçları, demo
  senaryosu (3 sn pencere içinde, ✓ tutuş bitmeden yok), widget çizimi ve
  sessizlikte ticker'ın durması, azaltılmış hareket, demo önizlemesi.

### Doğrulama ve sınırlar

- `dart tool/quality_check.dart`: format/analyze temiz, **1329 geçti, 2 skip**.
- Demo kareleri (1,7 / 4,0 / 5,4 sn) test ortamında PNG olarak render edilip
  incelendi: mor başlangıç, A3'te yeşil dengelenme, ✓ yalnız tutuş sonrası.
- Gerçek ses, mikrofon, cihaz performansı ve ekran okuyucu ile
  doğrulanmadı. Sıçrama kapısı eşikleri insan sesi benchmark'ı değildir.
- `voice_waves.dart` içindeki `VoiceWaves` widget'ı artık ekranda
  kullanılmıyor; filtre/kural kaynağı ve mevcut testleri için yerinde
  bırakıldı.

## 2026-11-06 — REL-18 IPA 1.0.0+9

- Kaynak: commit 915049b + commit edilmemiş çalışma ağacı (FX-08 parçacık
  akışı dahil). Öncesinde tam kalite kapısı 1329 geçti, 2 skip.
- `pubspec.yaml` 1.0.0+8 → 1.0.0+9; önceki IPA `build/ios/ipa-1.0.0+8/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=build/ios/ipa-1.0.0+8/ExportOptions.plist` başarılı;
  `build/ios/ipa/Vocalart.ipa` 33,2 MB. Uyarı: açılış görseli varsayılan.
- `test_verify_ios_ipa.py` 16/16; `verify_ios_ipa.py --pubspec pubspec.yaml`:
  passed — 1.0.0 (9), iOS 15.0, imza, entitlement, izin beyanı, 8 privacy
  manifest, 4 Mach-O bundle; Apple Distribution L3Z9U2B39K, profile
  2027-09-25.
- Aynı kaynak release olarak iPhone'a (kablosuz) kurulup açıldı; parçacık
  akışı gerçek sesle henüz değerlendirilmedi. Yüklenmedi, TestFlight yok.

## 2026-11-06 — UI-01c markalı iOS açılış ekranı

- `ios/Runner/Base.lproj/LaunchScreen.storyboard`: varsayılan Flutter
  `LaunchImage` kaldırıldı; native, ortalanmış sistem yazısıyla patlıcan
  `Vocalart`, lime vurgu çizgisi ve krem `LaunchBackground` eklendi.
- `LaunchBackground.colorset` açık tema rengi `#F8F5EF` olarak marka
  paletiyle eşlendi. Kullanılmayan eski LaunchImage asset dosyaları silinmedi;
  storyboard artık onları referanslamıyor.
- `release_identity_test.dart` marka metnini, renkleri, named background'u ve
  `LaunchImage` referansı bulunmadığını fail-closed denetliyor.
- Doğrulama: `ibtool` hata/uyarı/notices vermeden derledi; `flutter build ios
  --simulator --debug --no-codesign --no-pub` başarılı; `flutter analyze
  --no-pub` temiz; hedef test 4/4. Tam `dart tool/quality_check.dart`: **1330
  geçti, 2 opt-in skip**, format/analyze temiz.
- Fiziksel cihazda yeni launch görünümü izlenmedi. REL-18 imzalı 1.0.0+9 IPA
  bu değişiklikten önce üretildi; UI-01c'yi içermez. Yeni imzalı artifact,
  upload veya TestFlight yapılmadı.

## 2026-11-06 — UI-01d Android launch eşitliği ve iOS koyu tema kontrastı

- Android 11 ve öncesi `launch_background.xml` dosyaları artık marka
  foreground simgesini yoğunluğa duyarlı olarak merkezliyor; Android 12+
  açık/koyu `LaunchTheme`, `windowSplashScreenAnimatedIcon` ve icon background
  rengini explicit tanımlıyor. Açık launch rengi `#F8F5EF` ile iOS krem
  yüzeyine eşlendi; gece rengi mevcut `#0F1022` olarak kaldı.
- iOS storyboard sabit metin/vurgu RGB'leri yerine `LaunchBrand` ve
  `LaunchAccent` named color asset'lerini kullanıyor. `LaunchBrand` koyu
  görünümde krem olduğundan patlıcan metin koyu zeminde kaybolmuyor.
- `release_identity_test.dart` iOS dynamic renk sözleşmesini, Android legacy
  simge katmanlarını ve Android 12+ explicit splash özniteliklerini doğruluyor:
  5/5 hedef test geçti. `ibtool` hata/uyarı/notices yok; analyze temiz.
- İlk debug APK denemesi kaynak hatası olmadan disk doluluğunda durdu. İmzalı
  IPA klasörlerine dokunulmadan yalnız yeniden üretilebilir
  `.dart_tool/flutter_build`, `build/test_cache` ve Android intermediates
  temizlendi; ikinci derleme başarılı: `build/app/outputs/flutter-apk/app-debug.apk`.
  `aapt2 dump resources`, krem/koyu launch renklerini, foreground kaynaklarını
  ve v31/v31-night splash özniteliklerini paket içinde doğruladı.
- Tam `dart tool/quality_check.dart`: format/analyze temiz, **1331 geçti,
  2 opt-in skip**. Fiziksel Android/iOS açık-koyu görünümü, imzalı release
  APK/AAB, UI-01c/d içeren yeni IPA ve mağaza kabulü yapılmadı.

## 2026-11-06 — REL-19 yerel Android beta release APK ve izin daraltma

- `ORG_GRADLE_PROJECT_allowDebugReleaseSigning=true flutter build apk
  --release --dart-define=RESONIA_CHANNEL=beta --no-pub` ile yerel release
  varyantı üretildi. Bu explicit istisna olmadan gerçek keystore yoksa Gradle
  fail-closed kalıyor.
- İlk artifact denetimi, ana manifestte istenmeyen fakat `open_filex` ve
  Media3'ten birleşen READ_EXTERNAL_STORAGE, READ_MEDIA_IMAGES/VIDEO/AUDIO ve
  ACCESS_NETWORK_STATE izinlerini buldu. Koro dosya seçimi seçilen girdiyi
  `ChoirStore.addMedia` ile app-owned alana kopyaladığı, oynatma/açma bu kopyayı
  kullandığı için geniş medya izinleri gerekmiyor. Main manifest bunları
  `tools:node="remove"` ile çıkarıyor; mikrofon, reboot, titreşim ve bildirim
  izinleri korunuyor.
- Yeniden üretilen `build/app/outputs/flutter-apk/app-release.apk`:
  76.452.708 byte; SHA-256
  `cd937d250d113b26a52df1747016e8ed0a3daa0bc7ceb377b8629204108ead12`.
  `aapt`: `com.mennansevim.vocalart`, 1.0.0+9, minSdk24/targetSdk36 ve exact
  izin listesi. `apksigner`: tek signer, v2 doğrulandı, sertifika
  `C=US, O=Android, CN=Android Debug`. `aapt2`: UI-01d açık/koyu splash
  renkleri ve v31 icon öznitelikleri artifact içinde.
- Kaynak sözleşmesi 5/5, analyze temiz; tam `quality_check`: **1331 geçti,
  2 opt-in skip**, format/analyze temiz. Debug sertifikalı APK mağazaya
  yüklenemez. Gerçek keystore ile AAB, Play kabulü, fiziksel dosya seç/aç,
  bildirim/reboot/mikrofon ve launch QA yapılmadı.

## 2026-11-06 — FX-09 nefes akışı, nefes egzersizi

**Kullanıcı isteği:** Nefes egzersizi için derin nefes al · tut · bırak
animasyonu; aralık testindeki parçacık akışı kalitesinde ve uygulamanın
çekirdek efektlerinden biri olsun. Commit yok.

### Uygulananlar

- `lib/trainer/ui/breath_flow.dart`: `BreathKind`, `BreathStep`, saf
  `breathAt` (adım, adım içi ilerleme, sinüs eğrili doluluk; tut önceki
  adımın doluluğunu korur) ve `BreathFlow` widget'ı. Rehberin 100 ms'lik
  saati ile arasında ≤0,12 sn önde akan pürüzsüz iç saat; 0,3 sn'den büyük
  farkta senkron. Al/tut/ver için ayrı parçacık davranışı, `flowColor` ile
  mor → mavi-yeşil → yumuşak yeşil, ince adım halkası, `@Preview`.
- `lib/trainer/prepare/breath_screen.dart`: `BreathPhase.kind`; `_RingPainter`
  yerine `BreathFlow` (sayı ve fiil kürenin ortasında, semantik etiket aynı).
  Zamanlayıcı, haptik, duraklatma ve tamamlama mantığı değişmedi.
- `test/trainer/breath_flow_test.dart`: doluluk eğrisi, sıçramasızlık, döngü,
  boş tutma; çalışırken animasyon, duraklat/bitti/azaltılmış harekette
  ticker'ın durması.

### Doğrulama ve sınırlar

- `dart format --output=none --set-exit-if-changed lib test` temiz; tam test
  **1337 geçti, 2 skip**. `flutter analyze` ve `quality_check` format adımı
  yalnız bu işe ait olmayan commit edilmemiş
  `tool/brand/render_icons_test.dart` için uyarı veriyor; dokunulmadı.
- Al/tut/ver kareleri test ortamında render edilip incelendi. Cihazda,
  gerçek kare hızında ve eğitimci onaylı nefes deseniyle görülmedi.


## 2026-11-06 — FX-10 noktalı nefes halkaları

**Kullanıcı isteği:** Nefes egzersizi animasyonu, ses analizindeki halka
efekti kalitesinde yuvarlak halkalar kullansın; Apple Watch tarzı noktalardan
oluşan halka olabilir. Commit yok.

### Uygulananlar

- `lib/trainer/ui/breath_flow.dart`: parçacık havuzu ve `drawVertices`
  kaldırıldı. Yeni çizim: yumuşak parıltı, sayının okunduğu açık orta disk,
  60 noktalı adım kadranı (ilerleme noktaları renge döner, öndeki büyür),
  her biri 44 noktalı 4 akan halka (yolun ortasında en parlak, uçlarda
  söner; komşu halkalar ters yönde yavaş döner, nokta boyunda dalga).
  Akış hızı al −0,32, tut 0,03, ver 0,26 (yol payı/sn), EMA ile değişir;
  `motion` duraklatınca 0'a iner, `settled` ile ticker durur. Kamu API'si
  (`BreathFlow`, `breathAt`, `BreathKind`, `BreathStep`) aynı.
- `test/trainer/breath_flow_test.dart`: duraklatma testinin adı yeni
  davranışa göre güncellendi; 6 test geçti.

### Doğrulama ve sınırlar

- Format temiz; tam test **1337 geçti, 2 skip**. `flutter analyze` yalnız
  bu işe ait olmayan `tool/brand/render_icons_test.dart` bilgisini veriyor.
- 2,0 / 3,9 / 5,0 / 8,0 / 11,5 sn kareleri test ortamında render edilip
  incelendi. Cihazda, gerçek kare hızında görülmedi.

## 2026-11-06 — REL-20 IPA 1.0.0+10

- Kaynak: commit 915049b + commit edilmemiş çalışma ağacı (FX-09 nefes akışı
  dahil). `breath_flow.dart` ve testi derleme sırasında başka bir el
  tarafından güncellendi; IPA güncel kaynaktan (19:27 dosyası) yeniden
  üretildi. Öncesinde analyze (ilgili dosyalar) temiz, tam test 1337 geçti,
  2 skip.
- `pubspec.yaml` 1.0.0+9 → 1.0.0+10; önceki IPA `build/ios/ipa-1.0.0+9/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=build/ios/ipa-1.0.0+9/ExportOptions.plist` başarılı;
  `build/ios/ipa/Vocalart.ipa` 33.737.813 byte, SHA-256
  `0df00194785cc05043c89b64da6cac5ff7f6c9f3875001473185fe8b023db607`.
  Uyarı: Flutter launch image uyarısı (native storyboard UI-01c ile değişti).
- `test_verify_ios_ipa.py` 16/16; `verify_ios_ipa.py --pubspec pubspec.yaml`:
  passed — 1.0.0 (10), iOS 15.0, imza, entitlement, izin beyanı, 8 privacy
  manifest, 4 Mach-O bundle; Apple Distribution L3Z9U2B39K, profile
  2027-09-25.
- Yüklenmedi, TestFlight ve cihaz kurulumu yok.


## 2026-11-06 — IPA 1.0.0+11 (FX-10 noktalı nefes halkaları)

- Kaynak: commit edilmemiş çalışma ağacı (FX-10 dahil).
- `pubspec.yaml` 1.0.0+10 → 1.0.0+11; 19:32'de üretilmiş önceki IPA
  `build/ios/ipa-1.0.0+10/` altına taşındı.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<aynı ExportOptions, manageAppVersionAndBuildNumber=false>`
  exit 0; `build/ios/ipa/Vocalart.ipa` 34,0 MB. Uyarı: açılış görseli
  Flutter varsayılanı.
- `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (11), iOS 15.0,
  codesign doğrulandı, Apple Distribution L3Z9U2B39K, profile 2027-09-25.
- Upload, TestFlight, cihaz kurulumu yapılmadı (ayrı kullanıcı yetkisi).

## 2026-11-06 — BRAND-02 fotogerçekçi uygulama ikonu + IPA 1.0.0+12

- İkon kaynağı vektör çizimden kullanıcının fotogerçekçi render'ına geçti
  (`tool/brand/source/logo_master.webp`, "krem orta" kırpım). Commit
  `0a4b796`: iOS normal (alfasız RGB PNG), koyu ve tinted; Android legacy,
  adaptive ön katman, monochrome; adaptive arka plan `#F7E8D8`.
  Üretim: `flutter test tool/brand/render_icons_test.dart`.
- Kalite kapısı: `dart tool/quality_check.dart` temiz (1337 geçti, 2 skip).
- `pubspec.yaml` 1.0.0+11 → 1.0.0+12; önceki IPA `build/ios/ipa-1.0.0+11/`.
  `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<REL-12 ExportOptions>` exit 0, 35,9 MB.
  `verify_ios_ipa.py`: passed — 1.0.0 (12), Apple Distribution
  L3Z9U2B39K. Pakette 120 px ikon alfasız ve yeni logo.
- Sınır: koyu iOS görünümünde nota alt kenarında hafif krem iz; upload,
  TestFlight ve fiziksel cihaz görünümü yapılmadı.

## 2026-11-07 — REL-21 Android APK fail-closed doğrulama kapısı

- `scripts/release/verify_android_apk.py`: bounded ZIP güvenliği, pubspec
  sürüm/build exact-match, uygulama kimliği, min/target SDK, exact izin kümesi,
  Flutter `libapp.so`, legacy/Android 12+ launch kaynakları ve imza sertifikası
  doğrulaması eklendi. Debug imza yalnız explicit `--allow-debug-signing` ile;
  production imza yalnız beklenen SHA-256 digest ile kabul edilir.
- `scripts/release/test_verify_android_apk.py`: geçerli yerel debug paketi,
  stale sürüm/ek izin, debug flag/production digest, güvensiz ZIP/eksik launch
  ve strict pubspec için 5 adversarial test geçti.
- Önceki 1.0.0+9 APK, güncel 1.0.0+12 pubspec karşısında doğru biçimde
  reddedildi. `RESONIA_CHANNEL=beta` ve explicit yerel debug-signing override
  ile güncel APK yeniden üretildi: 76.780.216 byte, SHA-256
  `43b2a698733ca606d7dd7f2285b2db8c5f4a6366fec76e2a32cb8592fbc8363d`.
  Doğrulayıcı passed: `com.mennansevim.vocalart`, 1.0.0+12, min24/target36,
  exact 5 izin, launch kaynakları ve `Android Debug` sertifikası.
- Proje kalite kapısı temiz: format 408 dosya/0 değişiklik, analyze 0 sorun,
  1337 test geçti ve 2 opt-in test skip edildi.
- Sınır: bu yerel-debug imzalı APK mağaza artifact'ı değildir. Gerçek
  keystore/AAB, Play sunucu kabulü ve fiziksel Android kabul testleri yapılmadı.

## 2026-11-07 — REL-22 Android AAB fail-closed doğrulama kapısı

- `scripts/release/verify_android_aab.py`: AAB bounded ZIP/JAR yapısı,
  bundletool validate, pubspec sürüm/build exact-match, app id, min/target SDK,
  exact izinler, Flutter `libapp.so`, launch renk/stil/ikon kaynakları ve tek
  signer sertifikası için fail-closed kapı eklendi. Bundletool 1.18.3 binary
  SHA-256 ile pinlidir; debug imza explicit yerel flag, production imza ise
  beklenen sertifika SHA-256 gerektirir.
- `scripts/release/test_verify_android_aab.py`: geçerli yerel-debug bundle,
  stale sürüm/ek izin, debug flag/production digest, güvensiz ZIP/eksik launch
  ve bundletool binary bütünlüğü için 5 adversarial test geçti; `py_compile`
  temiz.
- Önceki 1.0.0+1 AAB güncel 1.0.0+12 pubspec karşısında reddedildi. Explicit
  yerel debug-signing override ile güncel AAB üretildi: 73.853.941 byte,
  SHA-256
  `41a4ca46461021e32a36e39adaa6edb77c866ff8748dfc89eb4a0ae9b77b51ee`.
  Bundletool ve doğrulayıcı passed: 1.0.0+12, min24/target36, exact 5 izin,
  markalı launch kaynakları, tek `Android Debug` sertifikası.
- Sınır: yükleme yapılmadı. Gerçek release keystore/digest, Play Console
  sunucu kabulü ve fiziksel Android akışları ayrı kapıdır.

## 2026-11-07 — REL-23 AAB→universal APK teslimat parity kapısı

- `scripts/release/verify_android_delivery.py`: doğrulanmış AAB'den pinli
  bundletool ile geçici, yerel-debug universal APK üretir. APKS ZIP yapısını
  bounded/path-safe doğrular, yalnız `universal.apk` girdisini stream ederek
  geçici dizine çıkarır ve REL-21 APK doğrulayıcısını çalıştırır.
- AAB ve materialize APK arasında app id, version/build, min/target SDK, exact
  izin kümesi, signer DN/digest/modu ve launch kaynak sonucu birebir eşleşmek
  zorundadır. Sonuç `installed:false`, `uploaded:false` taşır; temp çıktılar
  işlem sonunda silinir.
- `scripts/release/test_verify_android_delivery.py`: bounded extraction,
  traversal/eksik arşiv, exact parity, permission/certificate drift ve başarısız
  alt kapılar için 5 adversarial test geçti; `py_compile` temiz.
- Gerçek 1.0.0+12 AAB'den APKS 76.817.920 byte ve universal APK 76.817.611
  byte üretildi; kimlik, +12 sürüm, min24/target36, exact 5 izin, Android Debug
  sertifikası ve launch kaynakları parity kapısından geçti.
- Sınır: Play'e yükleme, Play App Signing, cihaz-özel split, kurulum ve fiziksel
  Android davranışı doğrulanmadı.

## 2026-11-07 — HUM-02a güvenli yerel eğitimci yorumu önizlemesi

- `HumanReviewDraft` hedef, tek soru, seçili gelişim özeti, yerel kayıt belirteci
  ve sürümlü amaç onayını bounded/fail-closed doğruluyor. Yerel tamlık backend
  kabulü veya hak rezervasyonu değildir.
- `HumanReviewGateway` dış portu ve `UnavailableHumanReviewGateway`, backend,
  auth/entitlement, storage, kapasite, hukuk/onay ve credit kapıları hazır değilken
  gönderimi reddediyor.
- Üyelikte Plus “Akışı incele” ile yerel önizlemeyi açıyor. Hedef/soru/özet
  seçimleri çalışıyor; kayıt, onay ve gönderim kapalı. Persist, upload, ağ, hak,
  ödeme, mikrofon ve AI çağrısı yok. Ekran gerçek eğitimcinin kendi yazdığı
  yorum ile AI koçunu açıkça ayırıyor.
- Doğrulama: 5 domain + 3 widget testi; ilgili üyelik/rota regresyonları geçti.
  Tam kalite kapısı format 412/0, analyze temiz, 1345 test geçti ve 2 opt-in
  test skip edildi. 320×720, 1,6× metin ölçeği widget testiyle kapsandı.
- Açık kapılar: hukukça onaylı amaç/saklama/alıcı metni, gerçek eğitimci havuzu
  ve kapasitesi, backend/auth/entitlement, private upload/storage, idempotent
  hak ledger, ödeme ve izinli pilot. Gerçek cihaz/pilot yapılmadı; Agora
  kaynakları değiştirilmedi, commit/push/deploy yok.

## 2026-11-08 — HUM-03a idempotent yerel hak ledger çekirdeği

- `HumanReviewCreditGrant` bounded unit ve UTC geçerlilik aralığı taşır.
  `HumanReviewCreditLedger`, aktif ve en erken sona erecek grant'ten reserve;
  ardından consume veya restore geçişlerini uygular.
- Request token ikinci rezervasyonu engeller. Idempotency key exact komut
  tekrarında aynı sonucu event eklemeden döndürür; başka komutta kullanılırsa
  reddedilir. Süresi geçmiş/tükenmiş grant, geriye giden zaman, restore sonrası
  consume ve çift restore fail-closed.
- Audit event ve reservation snapshot listeleri dışarıdan değiştirilemez.
  Restore unit'i tam bir kez bakiyeye döndürür; aynı request yeniden açılamaz.
- 8 adversarial domain testi ve HUM-02a regresyonları geçti. Tam kalite kapısı
  format 414/0, analyze temiz, 1353 test geçti ve 2 opt-in test skip edildi.
  Bu in-memory aggregate canlı entitlement, ödeme, mağaza iadesi, persist
  edilmiş finansal ledger veya kullanıcıya verilmiş gerçek hak değildir.
- HUM-03b açık: atomik backend transaction/idempotency storage, auth,
  entitlement/purchase/refund kaynağı, kapasite ve hukuk/pilot. Agora
  kaynakları değiştirilmedi; ödeme/API/commit/push/deploy yok.

## 2026-11-08 — HUM-04a eğitimci atama/yorum domain sözleşmesi

- `HumanReviewAssignment`, request/eğitimci/qualification token kapsamını UTC
  access başlangıç-bitişi ve optional revocation ile sınırlar. Yanlış eğitimci,
  expired veya revoked atama feedback kuramaz.
- `HumanReviewWrittenFeedback`: kayıt süresi içindeki evidence offset'leri,
  observation'dan ayrı possible explanation, 1–3 strength, en fazla 2 priority,
  tam 3 benzersiz katalog practice task, follow-up goal ve rubric version.
  Task tekrar/süre ve tüm metin/token alanları bounded; listeler immutable.
- `UnavailableHumanReviewFeedbackGateway`, authenticated backend assignment,
  RBAC/private playback/audit yokken teslimi fail-closed reddeder. AI author veya
  auto-fill alanı yoktur; token eşleşmesi insan yazarlığı/uzmanlık kanıtı değildir.
- 8 adversarial domain testi; HUM-02a/HUM-03a regresyonları geçti. Tam kalite
  format 416/0, analyze temiz, 1361 test geçti ve 2 opt-in test skip edildi.
  Gerçek eğitimci, panel, playback, backend, upload veya pilot yok.
- HUM-04b dış kapıları: kimlik ve uzmanlık doğrulama, atama bazlı API/storage
  yetkisi, kısa ömürlü recording erişimi, teslim idempotency/audit ve gerçek
  eğitimci QA. Agora kaynakları değiştirilmedi; API/ödeme/commit/push/deploy yok.

## 2026-11-09 — HUM-05a güvenli öğrenci teslim sözleşmesi

- `HumanReviewEducatorDelivery` ile `HumanReviewAiCoachCard` ayrı content kind;
  AI kartında educator assignment/qualification/evidence alanı yok. Delivery
  authored zamandan önce kurulamaz.
- `HumanReviewClarificationThread` tek soru için immutable
  available→submitted→answered→closed zinciri. İkinci soru, adım atlama, yanlış
  educator, expired submit penceresi ve geriye giden zaman fail-closed.
- `HumanReviewNotificationEnvelope` exact schema/event/opaque-token payload'ı
  üretir; yorum/soru/cevap/ses/skor/eğitimci içeriği için alan yok.
  `HumanReviewTaskSelection` yalnız feedback'te sunulan benzersiz task subset'ini
  kabul eder ve mastery/history yazmaz.
- `UnavailableHumanReviewStudentGateway` backend yokken teslim veya açıklama
  göndermez. 9 adversarial domain testi; HUM-02a/03a/04a regresyonları ve
  hedefli analiz temiz. Tam kalite kapısı format 418/0, analyze temiz, 1370 test
  geçti ve 2 opt-in test skip edildi.
- Açık kapılar: authenticated delivery API, push provider ve izin, deep-link
  authorization, plan persistence, outbox/idempotency, gerçek eğitimci/öğrenci
  pilotu. Agora kaynakları değiştirilmedi; dış bildirim/API/ödeme/commit/push/
  deploy yok.

## 2026-11-09 — HUM-06a güvenli hizmet operasyonları sözleşmesi

- `HumanReviewServiceCase`; triage/assigned/reviewing/delivered ana yolunu,
  rerecord/reassign/waitlist/delay/withdraw/cancel yan yollarını immutable UTC
  geçişlerle sınırlar. Yanlış educator, geriye zaman, aynı educator'a reassign ve
  geriye deadline fail-closed.
- Rerecord aktif educator/due bilgisini temizler; yeni recording token'ı doğrulanıp
  revision artırılarak triage'a döner. Bu işlem yeni hak tüketmez.
- İlk 20 kabul edilmiş pilot ordinal'ı `qaRequired` politika bayrağı üretir; güvenilir
  backend sırası veya QA tamamlanma kanıtı değildir. `HumanReviewQualityCheck`
  teslim sonrası permission reference ve farklı reviewer zorunlu tutar.
- `HumanReviewAppeal` yalnız teslim sonrası pencere içinde açılır ve bir kez
  çözülür. Replacement review/service-credit yalnız öneridir; hak ledger veya
  finansal iade değişmez. Operations gateway backend yokken fail-closed.
- 11 yeni adversarial test ve HUM-02a/03a/04a/05a regresyonları geçti. Tam kalite
  kapısı format 420/0, analyze temiz, 1381 test geçti ve 2 opt-in test skip edildi.
- Açık kapılar: authenticated workflow/RBAC, gerçek storage revoke/delete,
  persistent audit/outbox, credit transaction, hukukça onaylı itiraz/iade
  politikası ve ilk 20 izinli gerçek ikinci eğitimci QA'sı. Agora değiştirilmedi;
  dış bildirim/API/ödeme/commit/push/deploy yok.


## 2026-11-09 — WIDE-AUDIT-01 geniş kitle ürün incelemesi (yalnız belge)

- Kullanıcı talebi: müzik meraklıları, koristler, ses/tiyatro sanatçıları,
  konuşmacılar ve konservatuvar adayları için eksikler, kullanılabilirlik,
  farklı yaşlarla test edilebilir otomasyon hedefi ve ayrıntılı prompt.
- Aktif main → TrainerApp → HomeShell, onboarding, DailyRoute, katalog,
  nefes, aralık/live görsel bağlantısı, gelişim, analitik ve mevcut QA incelendi.
  Tarihsel belgeler güncel kodla karşılaştırıldı; canlı görsel iz ile puan ve
  sentez akor quiz'i ile kayıt temelli 2/3/4 tekrar ayrımı korundu.
- docs/product/VOCALART_GROWTH_AUDIT_2026-11-09.md: kanıtlı envanter,
  hedef kitle rotaları, WIDE-01–11 backlog, bağımlılık/kabul, 12 haftalık
  öneri ve korunan ses kapsamı. EarMaster/Vocal Tools resmî sayfalarıyla
  sınırlı rekabet taraması; pazar liderliği iddiası yok.
- docs/product/VOCALART_USABILITY_PROTOCOL_2026-11-09.md: iki yetişkin
  turu, dört yaş dilimi, görevler/paydalı hedefler, çocuk/ergen için ayrı
  hazırlık kapısı; kod/simülatör/cihaz/insan/eğitimci kanıtlarını ayıran
  otomasyon tasarımı. Yeni runner veya gerçek katılımcı testi yapılmadı.
- docs/product/VOCALART_IMPLEMENTATION_PROMPT_2026-11-09.md: ilk dar
  WIDE-01/02 uygulama dilimi, kullanıcı değişikliklerini koruma, ses motoru
  dondurma, veri uyumu, test ve teslim talimatları. Bu oturumda yürütülmedi.
- Güncel doğrulama: dart tool/quality_check.dart exit 0; 420 dosya format
  kontrolü/0 değişiklik, analyze 0 sorun, 1381 test geçti, 2 opt-in skip.
  İnceleme sırasında lib/test/tool hash envanteri alındı; son karşılaştırma
  sıfır fark. Uygulama/ses/test kodu değiştirilmedi.
- Sınırlar: yalnız analiz ve belge. Gerçek cihaz, mikrofon benchmark,
  yaş grubu testi, eğitimci içerik onayı, yeni otomasyon/hosted CI, dış mesaj,
  upload, ödeme, commit, push veya deployment yok. Bu kayıt ürün geliştirmesi
  ya da kabul kapılarının tamamlandığı anlamına gelmez.

## 2026-11-09 — BRAND-02 logo renk ve desen varyantları

- tool/brand/logo_variants_test.dart: logo_master.webp'den 30 keşif ikonu
  (10 nota rengi düz zeminde, sarı nota 10 desende, 10 renk+desen karışımı)
  ve dört karşılaştırma tablosu; çıktı yalnız build/logo_variants/. Nota HSV
  ton kaydırmasıyla boyanır, parlama ve bant korunur; alt kenardaki krem
  yansıma da notanın rengine çekilir.
- Bulgu: decodeImageFromPixels rgba8888'i premultiplied okuyor, photo_key
  düz alfa üretiyor; yarı saydam kenar yeşilimsi/açık çıkıyor. Yeni betikte
  premultiply ile giderildi; ardından düzeltme photo_key.imageFromPixels'e
  taşındı (girdi düz alfa, içeride premultiply), tüm betikler yararlanıyor.
- İkonlar yeniden üretildi: iOS koyu + renklendirilmiş 1024 ve Android
  ic_launcher_foreground (5 yoğunluk) değişti; mağaza ikonu, eski launcher,
  monokrom ve adaptive arka plan rengi bayt düzeyinde aynı kaldı. Koyu
  ikonun alt kenarındaki açık/yeşilimsi saçak gitti (9x yakın çekimle bakıldı).
- tool/brand/phone_preview_test.dart: 393x852 pt telefon ana ekranı çizimi;
  iOS açık/koyu/renklendirilmiş ve Android dairesel maske (modlar.png),
  varyantların ana ekranda yan yana görünümü (varyantlar.png), koyu ikon
  yakın çekimi. Çıktı build/phone_preview/. Bu bir çizimdir; iOS'un gerçek
  koyu/tint işleme mantığı yaklaşık, simülatör veya cihaz görüntüsü değil.
- Doğrulama: tool/brand analyze temiz. dart tool/quality_check.dart:
  format/analyze geçti, 1394 test geçti, 2 opt-in skip, 1 başarısız
  (test/choir/take_controller_test.dart "the piece ending stops the take");
  tek başına 3/3 geçti, ilgili koda dokunulmadı, tam paket yükünde zamanlama
  oynaklığı olarak not edildi, çözülmedi. Simülatör/cihazda ikon
  görülmedi; commit yok.

## 2026-11-09 — WIDE-01/02 ilk dilim: hedef → süre → ilk çalışma

**Kullanıcı isteği:** WIDE-AUDIT-01 promptunun ilk dar dilimi (hedef seçimi,
hedefe ve hazır içeriğe göre günlük rota, eski veri uyumu, izin/geri dönüş/
erişilebilirlik regresyonları, ses motoru koruma kontrolü).

### Değişen davranış

- `lib/trainer/home/daily_route.dart`: `PracticeGoal` (yeni başlayan, kulak,
  ses hazırlığı, koro provası, konuşma/sahne, konservatuvar) ve
  `DailyRoute.plan`. Hedef yoksa rota `forMinutes` ile birebir aynı (eski
  kayıtlar). Dinleme hedefleri mikrofon adımı içermez; ses/koro hedefleri
  her zaman nefesle başlar, 5 dk+ isteğe bağlı ses adımı ekler. Konuşma/sahne
  için hazır ders olmadığından ders adımı yok; sessiz aralık-dersi fallback'i
  kaldırıldı. Hazır olmayan içerik (artikülasyon/metin, porte/dikte, onaylı
  ses ısınma) adım olarak değil “Hazırlanıyor” notu olarak gösterilir.
  Yaş sorulmaz; hedef ses tipi, tolerans veya kolay mod türetmez.
- `onboarding_flow.dart`: 8 durumlu akış `karşılama → hedef → süre → hazır`
  oldu (ilk çalışmaya 3 karar). Koro üyeliği hedeften bağımsız bir onay
  kutusu; “Koro provası” seçilince işaretlenir, kaldırılabilir. Mikrofon
  testi, aralık ölçümü ve hatırlatma onboarding'den çıktı (Ayarlar/
  Egzersizler/Bugün'de ilk ihtiyaçta). Eski `obStep` değerleri
  `resumeStep` ile en yakın yeni adıma eşlenir; rol/odak/aralık/süre korunur.
  Hedef kartları seçili/tekli grup, koro kutusu checked semantics taşır.
- “İlk çalışmaya başla” artık `beginTodayRoute` ile Bugün rotasını izler
  (nefes rehberi → hedef dersi). Nefes ekranı ders yoksa “Bitir / Şimdilik
  bitir” der. Atlamak nefes adımını tamamlanmış saymaz; XP/seri yazmaz.
- Bugün: hatırlatma, ilk nefes/ders sonrasında tek seferlik ikincil kart
  (`reminderAsked=false` yalnız yeni kurulumda yazılır; eski kullanıcılara
  tekrar sorulmaz). Ana eylem rotanın tek butonu olarak kalır.
- Ayarlar: “Çalışma hedefi” ve “Günlük süre” sonradan değiştirilebilir
  (daha önce günlük süre onboarding sonrası değiştirilemiyordu).
- Testler: yeni `test/trainer/goal_onboarding_test.dart` (rota birim
  testleri, yeni akış, geri dönüş, koro kutusu, konuşma rotası, eski kayıt
  ve yarım kurulum devamı, hatırlatma, ayarlar). Eski adımları izleyen
  trainer/English/a11y/screenshot/integration testleri ve Maestro 01,
  subflows/onboard_quick, 11 yeni akışa uyarlandı. Ses testlerinin beklenen
  sonuçlarına dokunulmadı.

### Doğrulama ve sınırlar

- `dart tool/quality_check.dart`: format 423/0, analyze temiz,
  **1395 test geçti, 2 opt-in skip**.
- Başlangıç lib/test/tool hash envanteriyle karşılaştırma: değişen yalnız
  trainer_app, daily_route, home_shell, onboarding_flow, breath_screen
  (yalnız çıkış etiketleri), settings_tab ve dört test dosyası + yeni test.
  `lib/domain/audio`, `domain/scoring`, `infrastructure/audio`,
  `trainer/audio`, `trainer/sing`, `range_*`, mic check/capture dosyaları ve
  native izin ayarları değişmedi. Aynı sürede başka bir oturumun
  `tool/brand/*` ve ikon PNG değişiklikleri görüldü; bu işe ait değil.
- Maestro akışları güncellendi ama çalıştırılmadı (simülatör/cihaz turu
  yok). VoiceOver/TalkBack elle denenmedi; yaş grubu kullanılabilirlik
  testi, eğitimci içerik onayı yapılmadı: ilgili kapılar `not_run`.
  Integration test dosyası güncellendi, cihazda koşulmadı; dosyadaki
  `tab_3`/“Ses Atölyesi” beklentileri bu işten önce de güncel değildi.
- Commit, push, upload, ödeme, dış mesaj yok.

## 2026-11-09 — WIDE-03 sade sonuç ve tek sonraki adım

**Kullanıcı isteği:** WIDE-01/02'den sonra WIDE-03: “ölçülmedi ≠ yanlış”,
“tamamlandı ≠ beceri gelişti”, XP ≠ beceri; skor/eşik değişmeden.

### Değişen davranış

- `lib/trainer/learn/session_end.dart` (ders/ara durak/serbest çalışma sonu):
  - Başlık olgu söyler: her biten ders “Ders tamamlandı” (kayıt zaten her
    durumda tamamlanıyordu); düşük doğrulukta eski “Bu ders bir tur daha
    istiyor” yerine not “Sıradaki ders açıldı. Bu turda karışan sesler oldu;
    önce kısa bir tekrar iyi gelebilir.” Ara durak %80 metni aynı.
  - Yanıt yoksa (`total == 0`): “Bu turda yanıt kaydedilmedi”, puan halkası
    yok, kanıt kartı ÖLÇÜLMEDİ ve “doğru ya da yanlış sayılmadı”; sonraki adım
    önerilmez.
  - Başlık kartındaki XP, soru sayısıyla değişti; XP yalnız ayrıntıda
    “+N XP · pratik puanı, beceri ölçümü değil”.
  - Tek “SONRAKİ ADIM” kartı: karışan varsa kaydedilmeyen kısa tekrar
    (`retry_missed`), yoksa sıradaki ders; başarısız ara durakta öneri yok.
    Ekranda tek ana buton (Bitti) kalır.
  - İstatistik satırı `Wrap` oldu (tam doğrulukta dar genişlikte 6.8 px
    taşma görüldü ve giderildi).
- `lib/trainer/stats/stats_tab.dart`: “SEVİYE” → “PRATİK SEVİYESİ”; kartta
  “Ne kadar çalıştığını gösterir; ses ya da kulak becerisi ölçümü değildir.”
  “Beceriler” başlığı “Dinleme çalışmaları” oldu. Seviye adları ve XP
  formülü değişmedi (adların algısı insan testinde ölçülecek).
- Testler: yeni `test/trainer/result_language_test.dart` (7 test);
  `practice_screens_layout_test` metin beklentisi güncellendi. Mevcut
  `retry_missed` kaydedilmeyen tekrar testi değişmeden geçti.

### Doğrulama ve sınırlar

- `dart tool/quality_check.dart`: format 424/0, analyze temiz,
  **1402 test geçti, 2 opt-in skip**.
- Hash: WIDE-03 başlangıcına göre yalnız session_end, stats_tab, bir test
  ve yeni test değişti; ses kapsamı oturum başındaki envanterle aynı.
  Skor, doğruluk, yıldız, %80/%70 eşikleri ve XP hesabı değişmedi.
- Kapsam dışı kaldı: mikrofonlu egzersiz sonuçları (range test, ezgi
  tekrarı, alkış, dinle-söyle) ses dosyalarıyla iç içe; bu dilimde
  dokunulmadı. Gelişim başlığındaki “Sesinin haritası” ifadesi aynı kaldı.
- Gerçek cihaz, VoiceOver/TalkBack, yaş grubu ve eğitimci değerlendirmesi
  yapılmadı (`not_run`). Commit, push, upload yok.

## 2026-11-09 — iOS IPA 1.0.0+13 (WIDE-01…03 dahil)

- `pubspec.yaml` 1.0.0+12 → 1.0.0+13; önceki IPA `build/ios/ipa-1.0.0+12/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<+12 ExportOptions, destination=export>` exit 0.
  `build/ios/ipa/Vocalart.ipa` 35.680.940 byte, SHA-256
  `7c5ba8b40035fdfb9c8549cbb62f912085c0300fb2b10637ea8fc9f8dcd5650e`.
- `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (13), Apple
  Distribution L3Z9U2B39K, 4 Mach-O bundle, 8 privacy manifest; doğrulayıcı
  testleri 16/16. Flutter'ın varsayılan LaunchImage uyarısı önceki
  build'lerdeki gibi sürüyor (launch ekranı storyboard ile çiziliyor).
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı.

## 2026-11-09 — BRAND-03 katmanlı 3D ikon konseptleri

- Araştırma: Apple HIG App icons (katmanlı ikon: arka plan + birkaç dolu
  ön katman, net kenar, foto yerine illüstrasyon, cam/gölge/specular'ı
  sistem ekler; default/dark/clear/tinted), iOS 27 çok katmanlı cam (MacRumors),
  Android adaptive (108 dp katman, 66 dp güvenli alan, monochrome katman).
  Sonuç: fotogerçekçi master Liquid Glass katman modeline uymuyor.
- tool/brand/icon_3d_test.dart: nota ve bant vektör olarak yeniden çizildi
  (Path + aynı geometriden SVG). Üç konsept: Cam Bant (mor, buzlu cam bant),
  Yumuşak 3D (patlıcan + spot, hacimli nota, kumaş bant), Yankı (krem +
  yarı saydam halkalar). Her biri için iOS default/dark/tinted 1024, Icon
  Composer'a düz SVG katmanlar + spec.json, Android fg/bg/mono 432, patlatılmış
  katman görünümü ve sunum tablosu; çıktı build/icon_3d/.
- phone_preview_test.dart: konseptleri dört modda telefon ana ekranında
  gösterir (build/phone_preview/konsept_*.png, konseptler.png).
- Doğrulama: tool/brand analyze temiz, betikler çalıştı, görüntüler gözle
  rafine edildi (figür ölçeği, bant konumu/açısı, bayrak, sap-baş birleşimi).
  Önizlemelerdeki cam/gölge efektleri yaklaşık; Icon Composer'da, simülatörde
  veya cihazda görülmedi. Uygulama ikonu değişmedi; commit yok.

## 2026-11-09 — PATH-01 ders yolu, "Devam et" ve kademeli kutlama

- `lib/trainer/ui/celebration.dart`: `celebrationFor` yalnız oturumun
  kurduğu olaydan kademe seçer: ölçülmüş ders tamamı → küçük patlama;
  geçilen ara durak (%80, mevcut eşik) → 3 havai fişek + bayrak; geçilen
  final ya da biten beceri → 7 havai fişek + kupa. Serbest çalışma, intro,
  yanıtsız oturum ve geçilemeyen kapı kutlanmaz. Kapalı formlu, deterministik
  painter; dokunma ve semantik yok; hareket azaltmada kıvılcım yok, kapılarda
  durağan rozet; haptik ayarına uyar. Yeni bağımlılık/lisanslı animasyon yok.
- `SessionEnd`: kutlama katmanı; geçilen düğümden sonra beceride sıradaki
  düğüm varsa "Devam et: <ders>" + "Şimdilik bitir". `LessonFlow` sıradakini
  `pushReplacement` ile açar. Final için "Final sınavı geçildi", beceri
  bitince "Bu becerinin tüm dersleri tamamlandı." Skor, eşik, XP, yıldız ve
  ilerleme formülleri değişmedi.
- `SkillScreen`: liste yerine zikzak yol (`pathX`, 8 düğümde tekrar), noktalı
  patika (biten kısım yeşil), sıradaki düğümde "BAŞLA", kilitli gri, yıldızlar
  dolu + tekrar önerisi simgesi; her düğüm "başlık, durum" semantik etiketi.
- Test: `test/trainer/path_celebration_test.dart` 14 test. Tam kalite kapısı
  format 427/0, analyze temiz, **1416 test + 2 opt-in skip** (sonrasında
  eklenen final testiyle). Görsel: gerçek fontlu widget render'ında yol,
  ders/ara durak/final kutlaması gözle incelendi; rozet ikon fontu ve kıvılcım
  boyutu buna göre düzeltildi. iOS 26.5 simülatöründe debug build açıldı ama
  oturum sırasında simülatör kapandı; uçtan uca simülatör/cihaz turu,
  VoiceOver ve gerçek kullanıcı algısı doğrulanmadı.

## 2026-11-09 — UX-MOTION-01 rehberli, müzikal ilk açılış ve ortak hareket dili

**Kullanıcı isteği:** Paylaşılan bir onboarding videosunun (X gönderisi,
başka bir ürün) ses ve geçiş hissini Resonia girişine uyarlamak ve bunu
uygulamanın genel animasyon davranışı yapmak. Video kare kare ve ses
spektrogramıyla incelendi: yumuşak "tık"lar, harf belirdikçe yükselen kısa
nota merdivenleri, karakter "cıvıltısı", kademeli girişler, sonda akor +
konfeti. O ürünün karakterleri, metni ve görselleri kopyalanmadı; desen
Resonia'nın kendi diline (nota karoları, mor ses küresi, pentatonik notalar)
çevrildi.

- `lib/trainer/audio/ui_sounds.dart`: `UiCue` (tap/select/deselect/advance/
  back/chatter/hello/success + 10 pentatonik nota) ve deterministik
  `UiCueRenderer` (marimba benzeri toplamalı sentez, seviye ≤ 0,34, uçlarda
  tık yok). `UiSounds` referans sesten ayrı 3 oyunculu havuz; audio session'ı
  aktive etmez (iOS'ta mevcut kategori ve sessiz anahtarı geçerli). Dosyalar
  sabit `resonia-ui-cues` geçici klasörüne bir kez yazılır. Kayıtlı/lisanslı
  ses yok. Sesler hiçbir zaman ölçüm referansı veya skor işareti değildir.
- `TrainerAudio.ui`; `TrainerStore.uiSounds` (varsayılan açık, prefs'te,
  reset'te açık); Ayarlar'da "Arayüz sesleri" anahtarı.
- `lib/trainer/ui/motion.dart`: `Motion` token'ları, `uiCue`/`uiFeedback`
  (ses + haptik ayarına uyar), `Entrance` (kademeli giriş, ≤220 ms gecikme),
  `PopIn`, `Bump`, `GuideBubble` (420 ms "yazıyor" → satır + cıvıltı; ekran
  okuyucuya satır anında), `GuideOrb`, `NoteTile`, `LetterTiles`,
  `FloatingNotes`, `StepSwitcher` (yönlü yatay kayma). Gecikmeler timer değil
  AnimationController ile; hareket azaltmada içerik anında ve durağan.
- Onboarding: `karşılama → isim → hedef → süre → hazır`. Karşılamada Do–Si
  (EN: C–B) karoları kürenin çevresinde belirir ("hello" koşusu). İsim
  isteğe bağlı ("Şimdilik atla"), 24 karakter, yalnız cihazda
  (`username`); her yeni harf bir karo + sıradaki pentatonik nota. Rehber
  sonraki adımda isimle selamlar. Hedef seçimi select, koro kutusu
  select/deselect, dakika seçimi yükselen nota. Hazır ekranında "HAZIRSIN,
  <AD>!", mevcut `Celebration` lesson patlaması ve arpej — kurulumun gerçekten
  bittiği an. Eski kayıtların adım eşlemesi değişmedi; yeni `name` adımı.
- Testler: yeni `test/trainer/ui_motion_test.dart` (8 test: sentez seviyesi/
  determinizm/tıksız uçlar, benzersiz id, pentatonik eşleme, harf→nota akışı,
  atlama, sesler kapalıyken sessizlik, hareket azaltma, tercih kalıcılığı).
  Onboarding süren testler isim adımını geçecek şekilde güncellendi; büyük
  yazı denetiminde karo taşması ve hazır ekranında bağlantının ekran dışına
  itilmesi bulunup düzeltildi. Tam kalite kapısı: format 430/0, analyze
  temiz, **1424 test + 2 opt-in skip**. Ekran görüntüsü turuyla (gerçek
  font) karşılama/isim/hedef/hazır gözle incelendi.
- Sınırlar: Seslerin gerçek hoparlörde duyulması, gecikme, sessiz anahtar ve
  mikrofonlu ekranlarla etkileşim cihazda denenmedi; simülatör/cihaz,
  VoiceOver/TalkBack ve kullanıcı algısı doğrulanmadı. Hareket dili şimdilik
  yalnız onboarding'e bağlı; diğer ekranlara yayılması ayrı dilim.
  `integration_test` içindeki eski `opt_singer` yolculuğu zaten günceldışıydı,
  dokunulmadı.

## 2026-11-09 — UX-MOTION-02 hareket dilinin uygulamaya yayılması

**Kullanıcı isteği:** UX-MOTION-01 hareket dilini sayfa geçişlerine ve
ders/sonuç ekranlarına yaymak.

- Ses kuralı (pedagojik): kulak eğitimi soru ve karşılaştırma ekranlarında
  arayüz notası **çalınmaz**; araya giren tonal ses öğrencinin tuttuğu perdeyi
  bozar. Orada yalnız hareket + mevcut haptik. Ayrıca `uiCue` merkezi
  olarak `TrainerAudio.playing` sürerken susar.
- Sayfa geçişi: `trainerTheme` → `resoniaPageTransitions`. Android/masaüstü
  için `ResoniaPageTransitionsBuilder` (yeni sayfa sağdan hafif kayıp
  belirir, alttaki sola çekilip kararır); iOS/macOS'ta yerel Cupertino
  korunur (kenardan geri kaydırma). Hareket azaltmada geçiş yok.
- Soru ekranı (`quiz_view.dart`): seçenek düğmeleri ve A/B/C ses satırları
  doğruda `Bump`, yanlışta `Shake`. Skor/kayıt/ipucu akışı değişmedi.
- Ders sonu (`session_end.dart`): karar, not ve skor kartı kademeli girer;
  skor halkası 0'dan sonuca dolar (sayı ve semantik etiket anında doğru).
  `Celebration(sound: true)`: ders → `success`, ara durak/final → yeni
  `fanfare` (1,58 sn). Kutlama yoksa (serbest çalışma, geçilemeyen kapı,
  yanıtsız oturum) ses de yok.
- Ders yolu (`skill_screen.dart`): düğümler ilk görünüşte sırayla yükselir.
- `Bump` artık yalnız yeni pozitif tetikte zıplar (seçim kaldırılınca
  durağan); yeni `Shake`.
- Testler: `ui_motion_test.dart` +3 (referans çalarken sessizlik, tema
  geçişleri/iOS yerel, Bump/Shake tetik kuralları); `path_celebration_test`
  kutlama seslerini doğrular (success/fanfare/sessiz). Tam kalite kapısı:
  format 430/0, analyze temiz, **1427 test + 2 opt-in skip**. Ekran görüntüsü
  turu yeni geçişlerle geçti; yol, ders sonu, karşılaştırma ve ayarlar gözle
  incelendi.
- Sınırlar: mikrofon kaydı sırasında arayüz sesi yalnız kurgu gereği yok
  (kayıt ekranlarında `uiCue` çağrısı yok); kayıt durumuna bağlı ayrı bir
  susturma kapısı eklenmedi. Gerçek cihazda ses/gecikme/sessiz anahtar,
  geçiş akıcılığı, VoiceOver/TalkBack ve kullanıcı algısı doğrulanmadı. Ana
  sekme içerikleri (Bugün, Gelişim) ve mikrofonlu egzersiz ekranları bu
  dilimde ele alınmadı.

## 2026-11-09 — iOS IPA 1.0.0+14 (UX-MOTION-01/02 dahil)

- `pubspec.yaml` 1.0.0+13 → 1.0.0+14; önceki IPA `build/ios/ipa-1.0.0+13/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<+13 ExportOptions, destination=export>` exit 0.
  `build/ios/ipa/Vocalart.ipa` 35.734.119 byte, SHA-256
  `cac34fd49745325fbd1fbd6b8ffbc3d2237a6f51658ebeed78acdd307dec5f0a`.
- `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (14), Apple
  Distribution L3Z9U2B39K, 4 Mach-O bundle, 8 privacy manifest, profil
  2027-09-25'e kadar geçerli. Flutter'ın LaunchImage uyarısı önceki
  build'lerdeki gibi (launch ekranı storyboard ile çiziliyor).
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı.

## 2026-11-09 — QA-NOTE-01 tek nota adlandırması, açılışta dil, nötr evet/hayır

**Kullanıcı bildirimi (TestFlight 1.0.0+14):** "Do ve Mi soruyorsun, C/E
seçtiriyorsun"; "doğru bildiğim halde başka şık yeşil yanıyor"; açılışta dil
seçeneği isteği; gerçek piyano sesi sorusu.

- Kök neden 1: `itemLabel` notasyon verilmezse solfej varsayıyordu;
  `curriculum.dart` ders başlıklarını notasyonsuz üretiyor ve yollar yalnız
  dile göre önbellekleniyordu. İngilizce cihazda notasyon harf (C–E) iken
  ders adı "New: Do and Mi" çıkıyordu. Ayrıca pitch açıklamaları ("Do'ya
  çeken yeden ses", mod/aralık/akor örnekleri) solfej sabitiydi.
  Düzeltme: `NoteNames.current` (Lang.en gibi uygulama geneli),
  `TrainerStore.notation` setter'ı ile senkron; `itemLabel` varsayılanı
  öğrencinin adlandırması; yol önbelleği dil+notasyon anahtarlı; Türkçe
  açıklamalar `NoteNames.of` ile ek gerektirmeyen kalıpta ("C sesine
  göre"); veri metinlerindeki "Do-Mi-Sol" örnekleri harf modunda "C-E-G",
  İngilizce "C-E-G"/"E → F" dizileri solfej modunda çevrilir (tek "A" gibi
  sözcüklere dokunulmaz).
- Kök neden 2 (olası): seçmeli/"hangi ses"/evet-hayır sorularında doğru
  cevap için yalnız seçilen şıkkın yeşil olduğu 6 tohumlu probla doğrulandı;
  mantık hatası bulunamadı. Evet/hayır sorusunda "Evet, bu" düğmesi cevaptan
  önce de yeşil boyalıydı; "Hayır" doğruyken yeşil başka şık gibi okunuyordu.
  İki düğme nötr kart rengi + ✓/✕ ikonu oldu. Kullanıcının gördüğü ekran
  kesinleşmedi; ekran görüntüsü istenecek.
- Karşılama ekranında Türkçe/English seçimi (Ayarlar'daki aynı `language`
  ayarı); "Başlayalım"daki notasyon varsayılanı seçilen dile uyar. Kahraman
  küre 210→190 px (test fontunda CTA kaydırma gerektiriyordu).
- Testler: yeni `test/trainer/note_names_test.dart` (7 test: iki dilde harf
  modunda pitch yolu/ipuçları/aralık/akor metinlerinde solfej kalmaması,
  solfej modunda İngilizce, metin dönüşüm sınırları, store senkronu, dil
  seçimi ↔ notasyon, nötr evet/hayır). İngilizce denetimi dil adını
  ("Türkçe") istisna sayar. Tam kalite kapısı: format 431/0, analyze temiz,
  **1434 test + 2 opt-in skip**. Karşılama gerçek fontla gözle incelendi.
- Piyano: `assets/audio/piano/notes` içinde kullanıcının kendi kaydı (izin
  2026-11-03, `cleared_partial`) E1–G5 beyaz tuşlar var; bugün yalnız ses
  aralığı testi kullanıyor, sorular sentez. Siyah tuşlar ve G5 üstü yok;
  akorlar için AGENTS kararı hazır 2/3/4 sesli kayıtlar (tekil mix ana yol
  değil). Refactor kullanıcı onayı bekliyor; bu dilimde yapılmadı.
- Sınırlar: cihazda doğrulanmadı; IPA yeniden üretilmedi.

## 2026-11-09 — AUDIO-PIANO-01 tek nota seslerinde kayıtlı piyano

**Kullanıcı isteği:** "Çaldığın nota gerçek piyano sesi olmalı" — onaylandı.

- `lib/trainer/audio/piano_sampler.dart`: kullanıcının izinli kaydı
  (`assets/audio/piano/notes`, E1–G5 beyaz tuşlar, `cleared_partial`;
  ADR-040 ile tutulan A5+ hariç) üzerinden render. Kural: bir `SoundSpec`
  yalnız **her olayı tek nota** ve her nota kayıtla karşılanabiliyorsa
  kayıttan çalar; aksi halde tamamı sentezde kalır (tek seste iki tını
  karışmaz). Siyah tuş: üstteki beyaz tuştan bir yarım ses aşağı, yoksa
  alttakinden yukarı (lineer interpolasyon, ±1 yarım ses). Kayıt başındaki
  0–0,4 sn sessizlik kırpılır (%5 tepe eşiği, 5 ms ön pay); nota yazılı
  süresinde 120 ms sönümle kesilir; tepe 0,8'e normalize (synth ile aynı).
  Akor ve eşzamanlı aralıklar tekil kayıtlardan kurulmaz; AGENTS gereği
  hazır 2/3/4 sesli kayıtlar beklenir.
- `TrainerAudio.render`/`play`: piyano tınısında önce kayıt, olmazsa synth;
  diğer tınılar synth. Kayıt yüklenirken yeni ses/stop gelirse eski ses
  çalınmaz.
- Bilerek değiştirilmeyen: `TrainerPitchSingSession` (mikrofonlu tanı)
  referansı synth'te kaldı; yanıt penceresi/kalibrasyon 1,3 sn synth'e göre
  ve kaydın sönümünün mikrofona sızması ölçülmeden değiştirilmemeli.
- Ayarlar teşekkür metni: piyano notaları Vocalart için kaydedildi; akorlar
  ve diğer enstrümanlar sentez; üçüncü taraf lisanslı kayıt yok.
- Testler: `test/trainer/piano_sampler_test.dart` 4 test — 8 nota (4 beyaz,
  4 kaydırılmış siyah, G♯5 dahil) kendi perdesinde ve komşusunun 2 katı
  üstünde; akor/menzil dışı/boş synth'te; A1'in geç başlangıcı kırpılıp
  melodi zamanlaması ve sönüm sonrası sessizlik korunuyor; TrainerAudio
  tını kuralı. Tam kalite kapısı: format 433/0, analyze temiz, **1438 test
  + 2 opt-in skip**. Dinleme örneği üretildi; cihaz hoparlöründe, gecikme ve
  dosya yükleme süresi ölçülmedi. Tiz bölgede A5 ve üstü synth'te; siyah
  tuşlar ve A5+ kaydedilirse kaydırma ve synth geri dönüşü azalır.

## 2026-11-09 — iOS IPA 1.0.0+15 (QA-NOTE-01, AUDIO-PIANO-01 dahil)

- `pubspec.yaml` 1.0.0+14 → 1.0.0+15; önceki IPA `build/ios/ipa-1.0.0+14/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<+14 ExportOptions>` exit 0.
  `build/ios/ipa/Vocalart.ipa` 35.743.849 byte, SHA-256
  `499fabc9a46ce8e4baa36b62d1ba25714d2e19ae6f1b5e56684e511b657b1542`;
  pakette 31 piyano nota WAV'ı.
- `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (15), Apple
  Distribution L3Z9U2B39K, 4 Mach-O bundle, 8 privacy manifest.
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı.

## 2026-11-09 — AUDIO-PIANO-02 notalarda patlama (tık) giderildi

**Kullanıcı bildirimi (1.0.0+15):** "Notalarda patlamalar var."

- Ölçüm: bazı kayıtlar vuruşun ortasından başlıyor (dosyanın ilk örneği
  yüksek). Örnek dizide en büyük örnekler arası sıçrama 0,277 (E4 başı) ve
  0,155 (La başı) idi; sessizlikten tek örnekte bu sıçrama hoparlörde
  patlama olarak duyulur. Kayıtların DC kayması ihmal edilebilir (≤0,02).
- `PianoSampler.mix`: her notaya 5 ms yükseltilmiş kosinüs girişi; sönüm
  doğrusal yerine kosinüs; nota kaydın sonuna ulaşacaksa sönüm kayıt içinde
  biter (kesilme yok). Düzeltmeden sonra başlangıçlardaki en büyük sıçrama
  0,06; kalan en büyükler (0,075) nota içi ve ham kayıtların doğal düzeyi.
- `TrainerAudio.playNote` (ses aralığı testi) ham dosyayı değil örnekleyiciyi
  kullanır; aynı patlama orada da vardı.
- `JustAudioClipPlayer(fadeOnInterrupt:)`: hâlâ çalan klibi yeni ses veya
  stop öncesi ~30 ms'de kısar. Yalnız `TrainerAudio` açar; ölçüm yapan
  akışlar (mikrofonlu tanı, koro, aralık/ritim ekranları) varsayılan
  kapalıyla tam başlangıç zamanlamasını korur.
- Testler: `piano_sampler_test` +2 — E1–G♯5 her erişilebilir nota sessizlikten
  başlar/sessizliğe döner, ilk 2 ms ve son 100 ms'de sıçrama < 0,04 (eski
  kodda E4'te 0,277 ile düşerdi); yazılı süreden kısa, yüksek genlikli
  yapay kayıt kesilmeden söner. Tam kalite kapısı: format 433/0, analyze
  temiz, **1440 test + 2 opt-in skip**.
- Sınırlar: hoparlörde dinlenerek doğrulanmadı; just_audio'nun platform
  tarafı başlatma/durdurma davranışı ve iOS ses oturumu kaynaklı olası tık
  bu testlerin dışında. IPA yeniden üretilmedi.

## 2026-11-09 — iOS IPA 1.0.0+16 (AUDIO-PIANO-02 dahil)

- `pubspec.yaml` 1.0.0+15 → 1.0.0+16; önceki IPA `build/ios/ipa-1.0.0+15/`.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<+15 ExportOptions>` exit 0.
  `build/ios/ipa/Vocalart.ipa` 35744747 byte, SHA-256
  `fa315d46e069008b8ada37edcfeba93da8355c2d3215ed4d8a8fdf2ad5dda44b`.
- `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (16), Apple
  Distribution L3Z9U2B39K, 4 Mach-O bundle, 8 privacy manifest.
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı.

## 2026-11-09 — QA-INT-01 aralık adlarının yeni başlayana anlatılması

**Kullanıcı bildirimi:** "Küçük 2'li nedir? m2 / M2 bu değerlere hakim
değilim; bunları girişte anlat."

- Aralık açıklamaları (TR/EN, 12 aralık) jargonsuz yeniden yazıldı:
  "dominant/tonik/çevrim" yerine tuş sayısı ve duyuluş ("En küçük adım:
  klavyede hemen yan yana iki tuş"). Öznel duyuluş sözcükleri ("koyu",
  "parlak", "gergin") yaygın eğitim dili; eğitimci onayı alınmadı.
- Aralık "Başlarken"e yeni slayt "Aralık adları nasıl okunur?":
  sayı = kapsanan nota adı (iki uç dahil), yarım ses = yan yana iki tuş,
  küçük/büyük = aynı sayının iki boyu (m/M), tam (P4/P5/P8), artık (A4).
  Metin `intervalNamingRules()` (domain) ile ortak; nota adları ayardan.
- `IntervalKeyboard`: iki oktavlık sessiz klavye; örneğin iki notası dolu,
  kökten itibaren her tuşta yarım ses sayısı. Her yeni aralığın "Dinle"
  sayfasında; "Kısa adı" satırı (m2) ve "Solfej örneği" → "Örnek".
- Soru ekranı (yalnız aralık): seçenekler kısaltmaysa "Bu adlar ne
  demek?", hedef ad gösteriliyorsa "?" → alt sayfa: her kısaltma + tam ad +
  açıklama, tek hedefte klavye, okuma kuralları. Ses çalmaz (cevabı ele
  vermez); açıkken süre durur.
- Nota "Dinle" sayfasındaki "C'ya göre" eki "C sesinden" kalıbına çevrildi.
- Testler: `test/trainer/interval_help_test.dart` 7 test (örnek köklerin
  klavyeye sığması, jargonsuz açıklama, adlandırma slaytı, klavye tuş
  sayımı ve semantik, sessiz yardım sayfası, hedef "?" + klavye, nota
  sorularında yardım yok). Tam kalite kapısı: format 435/0, analyze temiz,
  **1447 test + 2 opt-in skip**. Soru, yardım sayfası ve m2/M2/P5 klavyesi
  gerçek fontla gözle incelendi.
- Sınırlar: cihazda ve gerçek yeni başlayanla denenmedi; akor/dizi adları
  için benzer yardım bu dilimde yok. IPA yeniden üretilmedi.

## 2026-11-09 — BENCH-MODEL-01 ses eğitimi modeli: benchmark, ağırlık ve yük incelemesi

**Kullanıcı isteği:** "Ses eğitimi için model uygun mu? Benchmark et, ağırlık ve
yük dağılımı uygun mu, derin araştır." Uygulama kodu, rubrik, tolerans ve sabitler
**değiştirilmedi**; commit/push/deploy yok.

- Eklenenler: `tool/benchmark/detector_benchmark.dart` (sentetik ses benzeri
  sinyal + gerçek piyano kayıtlarında `YinPitchFrameAnalyzer`/
  `RecordingPitchAnalyzer` ve iki alternatif algoritma),
  `model_benchmark.dart` (skor ağırlıkları, kapı/yıldız istatistiği, müfredat
  maruziyeti, tekrar kartı), `timing_benchmark.dart` (hesap yükü),
  `review_threshold_whatif.dart` (büyüme eşiği ne-olursa). Rapor:
  `docs/research/VOCAL_MODEL_BENCHMARK_2026-11-09.md` (dış kanıt bölümüyle).
- Bulgular (ayrıntı raporda): sentetik seste YIN C2–C6 boyunca ±2 c, SNR ≥10 dB
  sağlam, 5 dB'de çöküş (MPM dayanıklı; kalite kapısı 15 dB); tek ses
  skorunda 50→50,5 c için 45 puan uçurum, vibrato extent >±35 c "kararsız"
  (bu skor aktif TrainerApp'te yok); `RangeScore` genişlik ağırlığı .60 ve
  ölçüm eşleme gürültüsüne duyarlı; ara durak (12 soru, %80) ayırt edici değil;
  1310 puanlı sorunun tamamı algı; son öğeler ilk öğeden 4–9× az çalışılıyor;
  `ItemMemory.answered` büyüme koşulu (h/2) vade eşiğinden (0,234h) büyük →
  günlük kullanıcıda kart 90 günde 90 kez tekrar.
- Ek (aynı gün, kullanıcı onayıyla): `tool/benchmark/rhythm_benchmark.dart`
  — gerçek `EventRhythmAnalyzer`/`ClapOnsetDetector` ve 12 ritimle: mükemmel
  bilen simüle performansçı geçme oranı yetenekli %85/tipik %65/acemi %41;
  ritim süresiyle korelasyon −0,99, uygulamanın seviye sırasıyla −0,06;
  tempo normalize alternatifi %85→%100 ve yanlış ritmi kabul %18→%8 (uygulamada
  yok); detektör tespit−gerçek zaman SD 1,5 ms, hassasiyet tepe −24 dBFS'e
  kadar sessiz odada, enerji başlangıcı olduğundan öksürük/ünsüz de tetikliyor.
  İlk koşuda detektör gecikmesi 0,0 ms çıktı (sentetik alkışlar 5 ms adım
  ızgarasına hizalıydı); rastgele alt-adım fazıyla düzeltildi.
- Rapor §6b: repodaki rakip analizleri + web taraması (ajan): Türk
  konservatuvar kılavuzları (OMÜ, Ankara HBV, Selçuk [P]) tekrar tabanlı;
  melodi+ritim payı %40–80; ABRSM/RCM üretim ağırlıklı; Zarate 2010
  yalnız dinleme eğitiminin şarkıya aktarılmadığını gösteriyor (küçük örnek).
  Rakiplerin soru sayısı/geçme oranı yayımlanmamış. İTÜ/İstanbul/MSGSÜ cevap
  biçimi doğrulanamadı; kaynakların hepsini birincil açmadım.
- Doğrulama: `dart tool/quality_check.dart` format+analyze temiz, **1452 test
  + 2 opt-in skip** (ritim betiği dahil son koşu; ilk koşuda 1447 idi, fark
  çalışma ağacındaki diğer değişikliklerden). `model_benchmark` iki koşuda
  aynı çıktıyı verdi.
- Sınırlar: tüm ses sentetik veya piyano; simüle şarkıcı/öğrenen; yankı, eşlik
  sızıntısı, mikrofon AGC'si, gerçek insan sesi, telefon CPU süresi ve öğrenme
  etkisi ölçülmedi. Dış kanıt ikinci el/özet düzeyinde olanlar raporda
  işaretli. Rubrik/tolerans/ağırlık değişiklikleri kullanıcı/eğitimci kararı
  bekliyor (AGENTS.md).

## 2026-11-09 — QA-INT-02 akor ve dizi adlarının anlatılması

**Kullanıcı isteği:** QA-INT-01'deki yardımı akor ve dizilere de eklemek.

- Akor (9) ve dizi (11) açıklamaları TR/EN jargonsuz yeniden yazıldı (kökten
  yarım ses, "ortadaki nota bir tuş aşağıda", T/Y adımları açıklamalı).
  Eski dizi metinlerindeki "Do'dan" kalıbı harf modunda "C'dan" oluyordu;
  yeni metinler "C sesinden" kalıbında. Her akor/dizi için `exampleRoot`.
- `NotesKeyboard` (sessiz): akor — notalar tuşlarında adıyla, "Do + Mi +
  Sol birlikte · aralar 4 + 3 yarım ses"; dizi — oktava kadar notalar ve
  "Adımlar: T T Y T T T Y · T = 2 tuş, Y = 1 tuş" (EN W/H).
- "Başlarken"e "Akor adları nasıl okunur?" ve "Dizi adları nasıl
  okunur?" slaytları (`chordNamingRules`/`scaleNamingRules`, domain).
- "Dinle" tanış sayfası: akorda klavye + "Kısa adı" (maj), dizide merdivenin
  altında klavye.
- Soru ekranı yardımı aralık + akor + dizi için: "kısa · tam ad" (aynıysa
  tek ad), açıklama, tek hedefte uygun klavye, türe göre okuma kuralları;
  ses çalmaz, süre durur.
- Testler: `interval_help_test.dart` +5 (örneklerin klavyeye sığması ve
  harf modunda ek kalmaması, iki yeni slayt, akor notaları/dizi adımları,
  akor kısaltma yardımı, dizi hedefi klavyesi). Tam kalite kapısı: format
  440/0, analyze temiz, **1452 test + 2 opt-in skip**. Akor yardımı ve
  maj/dom7/majör/Dorian klavyeleri gerçek fontla gözle incelendi.
- Sınırlar: duyuluş sözcükleri eğitimci onaylı değil; akor dizisi
  (progression) adları kapsanmadı; artık üçlüde Sol♯ klavyede La♭ adıyla
  görünür (enharmonik, tek ad tablosu). Cihazda denenmedi, IPA yok.

## 2026-11-09 — PLACE-01 hedef parkuru, seviye sorusu ve yerleştirme testi

**Kullanıcı isteği:** Eğitim modeli esnek olsun; girişte yeni başlayan /
tecrübeli ayrımı, test uzunluğu tecrübeye göre optimize. BENCH-MODEL-01
oturumuyla iş bölümü yapıldı; sayı/yıldız düzeltmeleri oradan geldi.

- Hedef artık tek ders değil, sıralı bir **parkur** (`PracticeGoal.track`,
  taslak, eğitimci onaysız): beginner Nota→Aralık→Akor; ear
  Aralık→Akor→Dizi→Yürüyüş; exam Aralık→Nota→Akor→Dizi→Yürüyüş; choir
  Aralık→Nota→Akor; voice Nota→Aralık; stage boş. `lesson` = parkurun ilki
  (eski davranış aynı). `focusTrainer` hedef varsa parkurdaki ilk bitmemiş
  yolu seçer; hedefsiz eski kayıtlar eski kuralla. Akor/Dizi/Yürüyüş ilk kez
  rotaya giriyor. Ezgi/ritim/çok sesli lab'da, rota ve ustalık dışında.
- Onboarding: hedef → **seviye** (yeni / biraz biliyorum / tecrübeli) →
  dakika. `answers['level']`; Ayarlar'dan değişir. Hedef ve seviye bağımsız;
  ikisi de tolerans, eşik veya içerik değiştirmez.
- **Yerleştirme** (`placement.dart`, `placement_flow.dart`): parkurun ilk
  yolunun kendi kapıları, `QuizConfig.forNode` uzunluğuyla (12 / final 20).
  Erken bitirme `GateStop`: ceil(0,8·L) doğru = geçti, L−ihtiyaç+1 yanlış =
  kaldı (12'de 10/3, 20'de 16/5); karar tam testle birebir aynı (tüm
  doğru/yanlış sıralarıyla test edildi). Store'a doğruluk tam L'ye bölünerek
  yazılır (10/12 = 0,83 → 2★; erken bitirme 3★ şişirmez). Başlangıç:
  biraz → AD1'den yukarı, ilk kalışta durur; tecrübeli → sondan bir önceki
  ara durak, geçerse final dahil yukarı, kalırsa geçene dek birer aşağı.
  Sonuç mevcut `completeNode` kapı kuralıyla yazılır; `answers['placed']`.
  Her turdan sonra "Burada durayım"; sonuç ekranda "yaklaşık".
- `QuizView.stopWhen` (isteğe bağlı; null = eski davranış).
- Ayarlar: Seviye ve "Seviyemi bul" (parkurdaki güncel yol).
- Testler: `placement_test.dart` +18; 6 onboarding yürüyüşüne seviye adımı.
  Tam kalite kapısı: format+analyze temiz, **1470 test + 2 opt-in skip**.
- Sınırlar: 12 soruluk kapı düşük ayırt edici (BENCH-MODEL-01: %85'lik
  öğrenci %74 geçer), yerleştirme ±1 durak yanılabilir; eşik değişmedi.
  Geçen kapı önceki düğümleri stars:1 ile tamamlar ve atlanan öğelere tekrar
  kartı oluşmaz (mevcut kural). Parkur sırası ve seviye metinleri eğitimci
  onaysız; `exam` için ezgi/ritim tekrarı slotu kullanıcı kararı. Eski
  `lib/domain/models/learner_profile.dart` `PracticeGoal`'u ayrı eski
  katmanda (20+ dosya) kullanıldığı için kapsam dışı. Cihazda, gerçek
  öğrenciyle denenmedi; IPA yok.

### 2026-11-09 — P0 tekrar kartı büyüme eşiği
- `lib/trainer/domain/review_memory.dart`: `dueFraction` (= −ln(reviewTarget)/ln2)
  eklendi; `answered` içinde `spaced` koşulu `Δ ≥ h·dueFraction`; sürüm
  `hlr-lite-2`. `trainer_store.dart` değişmedi (sürüm farkında kartları zaten
  sıfırlıyor).
- Testler (`test/trainer/review_cards_test.dart`): vade anında ×2, vadeden
  önce büyümez/reps artmaz, `dueFraction`↔`reviewTarget`, yanlış cevap h/2
  (alt sınır 0,5), 90 günlük ziyaret simülasyonları (günlük ≤12 ve h=60,
  haftalık ≤8, %85 doğrulukta <40), `hlr-lite-1` kaydı sıfırlanır ve xp
  korunur. Eski 0,5 kuralına geri alınınca 4 yeni test başarısız oluyor.
- Kalite kapısı: format+analyze+test temiz, 1477 test + 2 skip.
- Etki: mevcut kullanıcıların tekrar kartları sıfırlanır.
- Sınırlar: katsayı/eşik değerleri taslak, pilot verisiyle ayarlanacak;
  simülasyon sentetik; cihazda ve gerçek öğrenciyle denenmedi.

### 2026-11-09 — P1 Alkışla ritim tempo normalize kuralı ve seviye sırası
- `lib/trainer/koro/clap_rhythm.dart`: `normalizeClapTempo` (sayı eşitse
  ilk→son süreyi referansa ölçekler; eşit değilse, tek alkışta veya sıfır
  sürede ölçeklemez), `clapSpanRatio`, `clapTempoNote` (eşik
  `RhythmImitationOutcome.tempoHintThreshold` = %15; TR/EN). `_judge` normalize
  edilmiş onsetleri analizöre verir; sonuç ipucuna tempo notu eklenir, geçme
  kararı/skor/XP değişmez. `clapRhythmsEasyToHard` anahtarı: senkop, vuruş
  dışı, süre ms, en kısa aralık, vuruş sayısı, katalog.
- `tool/benchmark/rhythm_benchmark.dart` sıra kopyası güncellendi; yeniden
  çalıştırıldı: corr(geçme, seviye) −0,37. Belge §5.5'e "Sonrası" eklendi.
- Testler: %5/%10 yavaş-hızlı mükemmel echo yalnız normalizeyle geçer (eski
  mutlak kural %10 yavaşta başarısız); 150 ms kaydırılmış alkış, eksik ve fazla
  alkış hâlâ geçmez; eşit olmayan sayıda ölçekleme yok; tek alkış/sıfır süre
  güvenli; tempo notu eşiği ve TR/EN; yeni sıra pairwise sabit; ekranda yavaş
  ama doğru echo geçip "Tempo ≈ %30 yavaştı" der.
- Kalite kapısı: format+analyze+test temiz, 1484 test + 2 skip.
- Sınırlar: ±120/10 ms, EventRhythmAnalyzer, ClapOnsetDetector,
  RhythmImitationEvaluator değişmedi. Simülasyon yeni kuralın geçme oranlarını
  yeniden ölçmedi; gerçek insan alkışı ve cihaz denenmedi; dokunmatik Ritim
  tekrarı drift açısından ayrıca doğrulanmadı. Mevcut clapLevel değerleri yeni
  sırada farklı ritme denk gelebilir.

### 2026-11-09 — P2 aralık skorundan genişlik çıkarıldı (`match-1`)
- `lib/trainer/koro/range_score.dart`: `total` = 0,625·doğruluk + 0,375·ilk
  deneme; genişlik ağırlığı kaldırıldı (`semitones`, `width`, `band`
  betimleyici). Doğruluk = (ort. closeness − 60)/40·100 (0..100, yalnız
  eşleşen takeler). `rangeScoreModelVersion = 'match-1'`.
- `lib/trainer/state/trainer_store.dart`: yalnız `rangeScoreModel` anahtarı
  (encode/decode); farklı/yok sürümde `rangeScores` yok sayılır. `resetAll`
  zaten temizliyor; `koroRange` ayrı, dokunulmadı.
- `lib/trainer/koro/range_test.dart`: kart başlığı "EŞLEME", genişlik çubuğu
  yok, not "ses tipi veya yetenek değil", sıra metni "kendi önceki
  denemelerine göre", açıklama diyaloğu yeni formüle göre; puan satırı Row →
  Wrap (320 px / 1,8× yazıda 5,5 px taşıyordu).
- Testler: genişlik puanı değiştirmez; 36 yarım ses gevşek 0, 14 temiz 100;
  doğruluk 0/20/39 cent → 100/50/2,5; ölçülmemiş/ıskalanmış take aralık/skor
  üretmez; eski/başka sürüm skorları silinir (xp, koroRange korunur); ekran
  testi 73 puan, 320 px + 1,8× taşmaz; english_ui_test geçer.
- `tool/benchmark/model_benchmark.dart` §B yeni formüle göre; çıktı belge
  §4.2'ye işlendi: puan↔gerçek aralık 0,52 → −0,01.
- Kalite kapısı: format+analyze+test temiz, 1488 test + 2 skip.
- Sınırlar: kullanıcıların eski aralık skorları silinir; `range_ladder.dart`,
  40 c / 2 deneme ve kalite kapısı değişmedi; ölçülen aralığın gürültülü
  şarkıcıda düşük çıkması ve %11–20 skor-yok oranı sürüyor; gerçek şarkıcı ve
  cihazda denenmedi; "Eşleme" metinleri eğitimci onaysız.

### 2026-11-09 — P3 yıldız eşiği, kapı kanıtı ve başarısız kapı önerisi
- `trainer_store.dart`: `starsFor` 3★ ≥%90 (`threeStarAccuracy`), 2★ ≥%80;
  gerekçe/"pratik göstergesi" notu kodda. `completeNode(node, accuracy,
  {correct, total})`: kapı denemesi günlüğü (`gateAttempts`, son 3, başarısız
  denemeler dahil, ders yazılmaz), `gateEvidence` → `GateEvidence.consolidated`
  (≥2 gün, ≥36 soru, ≥%80 birleşik). Şema geriye uyumlu: yeni anahtar,
  bozuk girişler atlanır, `resetAll` temizler. %80 geçme, kilitler, ders kuralı
  değişmedi.
- `lesson_flow.dart`/`placement_flow.dart`: sorulan soru sayısı ve doğru
  sayısı günlüğe gider; `GateStop` ve yerleştirme algoritması değişmedi
  (erken bitirme yine tam uzunluğa bölünür).
- `session_end.dart`: başarısız kapıda "Önceki dersi tekrar et" önerisi +
  "Yeniden dene" (+ "Şimdilik bitir"); `lesson_flow.dart` önceki dersi veya
  kapıyı yerinde açar.
- `skill_screen.dart`: kapı düğümünde "iki ayrı günde doğrulandı" rozeti
  (ikon + tooltip/semantik; ek satır 132 px düğüm yüksekliğini aştığı için
  metin satırı yerine ikon).
- Testler (`test/trainer/gate_evidence_test.dart`, `placement_test.dart`):
  starsFor sınırları (0,79/0,80/0,89/0,90/0,94/0,95), 9/10 – 11/12 – 18/20,
  10/12 = 2★ ve 11/12 = 3★, kapı 0,79 kalır/0,80 geçer, ders her zaman
  tamam, kilit mantığı, günlük ≤3 ve eski veri, bozuk giriş, pekişti sınırları
  (36 soru, %80, 2 gün), aynı gün konsolide olmaz, kilit/yıldız değişmez,
  başarısız kapı önerisi TR/EN, rozet.
- `tool/benchmark/model_benchmark.dart` §C yeni eşiğe göre; belge §4.3'e
  P(3★) eski/yeni: gerçek %90'da ders %35→%74.
- Kalite kapısı: format+analyze+test temiz, 1507 test + 2 skip.
- Sınırlar: günlükte yerleştirme için sorulan soru sayısı tutulur (erken
  geçiş yukarı yanlı doğruluk verebilir; sınır 36 soru); pekişti eşikleri
  taslak, pilot/eğitimci onayı yok; 3★ daha ulaşılır (gerçek %70'lik öğrenci
  derste %15 3★); ders yolu düğümlerinde 1,8× yazıda eskiden beri 6 px taşma
  ve 320 px'te 1,3 px taşma (bu değişiklikten bağımsız) düzeltilmedi; cihazda
  denenmedi.

### 2026-11-09 — P4 exam rotası tekrar alıştırması
- `daily_route.dart`: `EchoStep {melody, clap}` (+`other`, `fromId`),
  `echoStepMinMinutes = 5`; `DailyRoute.plan/routeFor` `lastEcho` ve
  `echoDoneToday` alır; yalnız `exam` ve dakika >5 iken `echoStep`; `stepCount`
  sayar. `pendingContent` (exam) mevcut metni korur ve "Makam melodileri,
  solfej ve dikte henüz hazır değil; 2/3/4 sesli tekrar kayıt bekliyor."
  ekler (TR/EN).
- `trainer_store.dart`: `echoLast`/`echoDay` (encode/decode/resetAll, eski
  kayıtta null, bilinmeyen tür yok sayılır), `echoedToday`, `markEchoDone`
  (yalnız bunları yazar; XP/seri/gün/düğüm/hafıza/lab seviyesi dokunulmaz),
  `route` getter (`routeFor` + echo geçmişi).
- `home_shell.dart`: `route_echo` adımı "Tekrar alıştırması · melodi
  yankısı/alkışla ritim", alt başlık "taslak ölçüm · mikrofon isteğe bağlı",
  yapılınca "Bugün yapıldı". Mevcut `MelodyEchoScreen`/`ClapRhythmScreen`
  açılır; melodi yankısı canlı ses yoksa Koro'daki gibi "yalnız cihazda" uyarır.
  `beginTodayRoute` ve onboarding özeti `store.route` kullanır (özette echo
  satırı).
- `melody_echo.dart`/`clap_rhythm.dart`: isteğe bağlı `onRoundFinished`
  (melodi: ölçüm alındı ve yeniden deneme gerekmedi; alkış: alkış duyuldu;
  tur başına bir kez). Ölçüm/eşik kodu değişmedi.
- Testler (`exam_echo_route_test.dart`, melody/clap testlerine sayaç): 3/5/10
  dk adım kümeleri, dönüşümlü tür, diğer hedefler ve hedefsiz kayıt aynı, XP/
  seri/ustalık değişmez, tek başına echo pratik günü değil, kalıcılık ve eski
  kayıt, kart TR/EN, 5 dk'da yok, hazır olmayan 2/3/4 önerilmez.
- Kalite kapısı: format+analyze+test temiz, 1525 test + 2 skip.
- Sınırlar: cihazda ve gerçek mikrofonla denenmedi; lab ekranlarının ölçümü
  taslak; yeni adım metinleri eğitimci onaysız; "~N dk" kullanıcı ayarı,
  rotadan hesaplanan süre değil; İTÜ/İstanbul/MSGSÜ cevap biçimi doğrulanmadı
  (rapor); Koro'da melodi "Ezgi tekrarı" diye geçiyor, rota prompt'taki
  "melodi yankısı" adını kullanıyor (ad tutarlılığı kararı açık).

### 2026-11-10 — P5 doğrulama pilotu: protokol, araç, şablonlar
- Belgeler: `docs/research/PILOT_PROTOCOL_2026-11.md`;
  `docs/research/pilot/{RECORDING_GUIDE.md, CONSENT_DRAFT.md,
  manifest_template.json, pilot_meta_template.json, criteria_template.json}`.
  Ölçütler taslaktır ve veriye bakılmadan kullanıcı/eğitimci tarafından
  dondurulur; hukuk metni TASLAKTIR (incelenmedi); çocuk/ergen kapsam dışı.
- `tool/benchmark/pilot_analysis.dart` (+ `detector_benchmark.dart`'tan
  `runAll`/`algs` yeniden kullanımı): `AudioFixtureManifest` v1 + sidecar
  `pilot_meta.json` (labelClass, device, route, room, labels, gateResult).
  Veri yok/şablon/özet uyuşmazlığı/meta eksik → `PilotInputError`, çıkış 2;
  sentetik veya enstrüman satırı karar tablosuna girmez; hüküm yalnız
  `frozen: true` ölçüt dosyasıyla ve Wilson aralığına göre (PASS / FAIL /
  inconclusive).
- Testler (`test/tool/pilot_analysis_test.dart`): Wilson, outcome (doğru/
  oktav/yanlış/çekimser), kappa, hüküm mantığı, eksik veri hatası, şablonların
  reddi, eksik meta, bozuk etiket/route, değiştirilmiş dosya (hash), sentetik
  satırların karar setine girmemesi, taslak ölçütle hüküm yok. Bir test
  sentetik tonu YALNIZ kod yolunu denemek için "human holdout" ilan eder
  (yorumla işaretli, sayılar sonuç değil).
- Kalite kapısı: format+analyze+test temiz, 1538 test + 2 skip.
- Sınırlar: gerçek katılımcı/rıza/kayıt/eğitimci yok; HİÇBİR sonuç üretilmedi
  veya uydurulmadı; ölçüt sayıları öneri; alkış, aralık ve kart analizleri
  için betik ve uygulama içi izinli günlük dışa aktarma YAZILMADI; telefon
  CPU/frame süresi ölçülmedi; hukuk incelemesi ve eğitimci rubrik onayı yok.

### 2026-11-10 — Alkışla ritim: 10 el alkışı animasyonu + kayıtlı alkış sesi yuvası
- `lib/trainer/koro/clap_stage.dart` (yeni): `ClapStage` + `ClapCue` +
  `ClapStagePainter`. Ortak hareket modeli: dinleme sırasında eller bir
  sonraki vuruşa önceden kapanır (`expect`, en fazla 180 ms / aralığın %60'ı,
  hızlanan yaklaşma), temasta avuç basılır, parmaklar geri esner, avuç
  kızarır, 1.6 px sarsıntı; ardından kritik sönümlü geri açılma. Öğrencinin
  alkışında (önceden bilinmez) eller anında kapanıp açılır. 3/4 görünüm:
  ön-yüz el, yaklaşırken birbirine döner (x daralması), temasta biri öne biner.
  Ticker yalnız hareket varken çalışır; azaltılmış harekette yalnız kısa temas.
- 10 stil (`ClapStyle`): Klasik, Ses halkası, Kıvılcım, Hız izi, Tebeşir tozu,
  Palmas (flamenko, parmaklar avuca), Kapalı avuç (boğuk, hava cebi), Işık,
  Dalga formu, Notalar. Seçim alttaki çipten açılan sayfada (hepsi aynı ritmi
  döngüde çalar); `TrainerStore.clapStyle` (geriye uyumlu, varsayılan Klasik).
- Ses: kullanıcının verdiği `assets/audio/post-punk-clap.wav` (stereo 44.1 kHz,
  0.39 s) `afconvert` ile mono PCM16 48 kHz `assets/audio/clap/clap.wav`'a
  çevrildi ve pubspec'e eklendi. `loadClapSample`/`prepareClapSample`:
  yeniden örnekleme, baştaki sessizliği kırpma, 400 ms, tepe 0.9; okunamazsa
  sentez `renderClap` çalar. Lisans/kaynak kullanıcıdan teyit bekliyor.
  Mikrofon alkış algılayıcısı (`ClapOnsetDetector`) bu sesle yeniden
  ayarlanmadı; dinleme sesi hoparlörden gelir, öğrenci turunda çalmaz.
- Testler `test/trainer/clap_stage_test.dart`: 10 stil × 5 faz × reduced boyama,
  önceden kapanma ve durulma, örnek kırpma/normalizasyon, seçim + kalıcılık.
- Kalite kapısı: format+analyze+test temiz, 1544 test + 2 skip.
- Sınırlar: gerçek cihazda kare süresi/akıcılık ölçülmedi; kayıtlı sesin
  lisansı teyit edilmedi; ses ile görsel temasın cihazdaki gecikme hizası denenmedi.

### 2026-11-10 — Kayıtlı alkışta art arda çalışta patlama önlemi
- Sorun: hızlı ritimde bir alkışın ~300 ms kuyruğu sonrakine biniyordu; toplam
  1'i aşınca sert kırpma (çıtırtı) oluyordu; iz son alkıştan 300 ms sonra
  kesiliyordu.
- `renderClapTrack`: davul makinesi "choke" grubu gibi her yeni alkış
  öncekinin kuyruğunu 6 ms'de söndürür (en çok 2 ses, yalnız 6 ms); iz son
  alkış tamamen sönene kadar sürer; tepe >0.95 ise tüm iz ölçeklenir, asla
  kırpılmaz. `prepareClapSample`: DC giderme, 0.5 ms fade-in, tepe 0.8
  (`clapSamplePeak`) headroom.
- Ölçüm (gerçek kayıtla, 16 alkış, 60/90/136/273 ms aralık): tepe 0.80,
  tam ölçek örnek 0, iz 0 ile biter, örnekler arası en büyük sıçrama tek
  alkışın kendi atağını aşmaz. Testle sabitlendi. Kalite kapısı: 1545 test
  + 2 skip. Cihaz hoparlöründe dinleme denenmedi.

### 2026-11-10 — Sonuç ekranı (SessionEnd) sadeleştirme + HeroCard genişlik hatası
- Hata: `HeroCard` içindeki `Stack` varsayılan gevşek fit ile içeriği en geniş
  satırına daraltıp sola yaslıyordu; ortalanmış skor halkası ve çipler kartın
  solunda kalıyor, sağ taraf boş görünüyordu. `StackFit.passthrough` ile içerik
  kartın tüm genişliğini alır (tüm HeroCard kullanımları için geçerli).
- `lib/trainer/learn/session_end.dart` (tüm ders/ara durak/serbest çalışma
  sonuçları): başlık-hüküm-not ortalandı; halka büyütüldü; halkayı tekrar eden
  "%90 ilk deneme" / "10 soru" çipleri yerine tek özet satırı
  ("%90 ilk denemede doğru") + ölçüm kaynağı satırı. Sarı seri bandı ince tek
  satıra indi. Ölçüldü/Ölçülmedi/Deneysel kartları tek kartta satırlara
  birleşti (durum etiketleri ve metinler aynı). "Sonraki adım" iç içe buton
  yerine tek dokunulabilir satır (`retry_missed` satırın kendisi). XP ve soru
  bazlı ayrıntı açılır bölümde kaldı. Ölçüm, skor, eşik ve kayıt mantığı
  değişmedi.
- Rakip inceleme: `design-exports/rakip-vokal-kocu` (Simply Sing sonuç ekranı:
  ortalı başlık, tek skor görseli, kısa metrik satırı, tek ana aksiyon).
- Test: `result_language_test` "soru" çipi beklentisi özet satırına güncellendi.
  `test/trainer` 344 test geçti; format temiz; analyze yalnız bu işe ait
  olmayan `lib/trainer/ui/rhythm_track.dart` 2 bulgusunu gösteriyor. Tam
  koşuda `rhythm_imitation_screen_test` bir kez düştü, tek başına iki kez geçti
  (yük altında zamanlama; bu değişiklikle ilgisiz).
- Sınırlar: gerçek cihazda görsel kontrol yapılmadı (yalnız test render'ı ile
  halka merkezi doğrulandı).

### 2026-11-10 — Ses aralığı testi sonucu aynı sade düzene taşındı
- `lib/trainer/koro/range_test.dart` sonuç aşaması: ortalı "SES ARALIĞI /
  Test tamamlandı" başlığı; aralık (Fa3 – La4) ve yarım ses/oktav/nota satırı
  mor HeroCard içinde; ardından eşleme puanı kartı, klavye haritası (kartta),
  çalışma aralığı tek yumuşak kutu (ses tipi değildir uyarısı aynen); ses
  grupları grafiği açılır "Ses gruplarıyla karşılaştır" bölümüne alındı;
  "Bitti" + "Testi tekrarla" kaydırmanın altına sabitlendi. Puan, bant ve
  kayıt mantığı değişmedi.
- Test: `range_ladder_test` 320 px/1.8× kontrolünde bilgi düğmesine
  `ensureVisible` yerine `scrollUntilVisible` ile gidiyor (tembel liste).
- Kalite kapısı: format + analyze temiz, **1548 test + 2 skip** geçti.
- Kapsam dışı: `rhythm_imitation_screen.dart` aynı anda başka bir yazıcı
  tarafından değiştiriliyordu, çakışmamak için dokunulmadı.
  `ChordDiagnosticScreen` uygulamada hiçbir yerden açılmıyor ve akor yolu
  AGENTS kararıyla beklemede; taşınmadı. Cihazda görsel kontrol yapılmadı.

### 2026-11-10 — Ritim tekrarı: daha kolay kabul + canlı vuruş noktalarıyla yeniden tasarım
- **Kullanıcı kararı:** "Ritim tekrarı zor; kabul derecesini düşür." Yalnız bu
  alıştırma (dokunarak tekrar, Aksak ritim dahil) için:
  - zamanında penceresi ±10 → **±50 ms**, aynı vuruş penceresi ±120 → **±160 ms**
    (`RhythmImitationOutcome.onTimeToleranceMs/matchToleranceMs`; global
    `RhythmAnalysisDefaults` ve Alkışla ritim değişmedi);
  - tüm vuruşlar varsa ve genel hız referansın 0.8–1.25 katıysa dokunuşlar
    önce referans süresine ölçeklenir (sabit ama biraz yavaş/hızlı tekrar
    "hepsi geç" sayılmaz); hız uyarısı yine gösterilir, sonuçta
    `tempoFitted` saklanır;
  - ustalık ölçütü ortalama |sapma| 60 → **80 ms** (`RhythmNextStepPolicy`).
  - Analizör sürümü `rhythm-imitation-2/first-tap-anchor-tempo-fit`: v1
    sonuçları ayrı kohort; "sonraki adım" ilerlemesi v2 denemeleriyle yeniden
    birikir. Eğitimci kalibrasyonu yok; değerler kullanıcı tercihidir.
- **Ekran yeniden tasarımı** (`rhythm_imitation_screen.dart`, trainer kiti):
  üst çubuk + ilerleme, seviye etiketi ve seçici, vuruş/BPM; ortak
  `lib/trainer/ui/rhythm_track.dart` (`RhythmTrack`): üstte referans, altta
  dokunuşlar. Dinlerken referans vuruşları zamanında yanar; dokunurken her
  nokta anında belirir ve en yakın vuruşa uzaklığına göre renklenir (yeşil
  ≤50, sarı ≤160, mercan dışı), sıradaki vuruşun yeri halka; "70 ms erken"
  rozeti. Sonuçta eşleşen çiftler çizgiyle bağlı, ms etiketi, eksik halka,
  fazla mercan; zamanında/kaymış/eksik-fazla sayaç kartı. Dokunma alanı ve
  Dinle/Bitirdim altta sabit. Geçiş grafiği ve vuruş çipleri "Ölçüm
  ayrıntısı"na taşındı. Alkışla ritim karşılaştırması da `RhythmTrack`'e
  geçti (alkışlar canlı renkli). `TopBar` satırı 44→48 px (dokunma hedefi).
- Kontrolcü: salt-okunur `referenceOnsetsMs`, `liveTapsMs` (yalnız çizim).
- Testler güncellendi/eklendi: v2 pencereleri, tempo uyarlaması (1.2 → uyar,
  1.4 → uyarlama yok), tek düzensiz vuruş geç, ekran akışı yeni düzenle,
  a11y (kontrast, 48 px).
- Kalite kapısı: format+analyze+test temiz, 1548 test + 2 skip. Gerçek
  cihazda dokunma gecikmesi ve yeni eşiklerle öğrenci başarısı ölçülmedi.

### 2026-11-10 — Ritim tekrarı sonucu aynı sade düzene taşındı
- `lib/features/rhythm_imitation/rhythm_imitation_screen.dart` (bitmiş aşama):
  tek birincil eylem kaydırmanın altına sabitlendi (sonraki adım eylemi →
  `rhythm_apply_next`, yoksa `rhythm_retry`; hedefli tekrarda
  `_GuidedActions`). "Sonraki adım" kartı içindeki BigButton kaldırıldı, kart
  yalnız bilgi (ikon + başlık + gerekçe + taslak ölçüt notu). Alt alta duran
  SoftButton + 3 TextLink tek kartta ikonlu satır listesine dönüştü (zor bölüm,
  sonraki desen, puls kavramı, ölçüm ayrıntısı). Sayım kartı, özet, tempo
  ipucu, ölçüm/kayıt/sonraki adım mantığı değişmedi.
- Kalite kapısı: format + analyze temiz, **1548 test + 2 skip**.
- Sınır: cihazda görsel kontrol yapılmadı.

### 2026-11-10 — Alkışla ritim: süre ilk alkışla başlar
- `lib/trainer/koro/clap_rhythm.dart`: "Sıra sende" anında artık 6 sn'lik
  bekleme sayacı kurulmaz; tur öğrencinin ilk alkışını bekler ve otomatik
  bitirme sayacı ilk alkışla başlar (sonrası aynı: eksikte 2,5 sn, tamamda en
  uzun aralık + ±120 ms pencere, en az 600 ms). Alkış gelmeden "Bitirdim"
  turu yine bitirir ("Alkış duyamadım"). İlk alkış öncesi ipucu: "Hazır olunca
  başla; süre ilk alkışınla başlar · mikrofon açık". Eşleştirme, tolerans ve
  geçme kuralı değişmedi (ilk alkış zaten çapaydı).
- Test: 30 sn sessizlikte tur sürer, mikrofon kapanmaz; sonra yapılan temiz
  tekrar geçer (`clap_and_language_test.dart`).
- Kalite kapısı (`dart tool/quality_check.dart`): format + analyze temiz,
  **1563 test + 2 skip**.
- Sınır: gerçek cihazda denenmedi; mikrofon ilk alkışa kadar açık kalır,
  ortam gürültüsünün yanlışlıkla "ilk alkış" sayılması gerçek odada ölçülmedi.

## 2026-11-10 — CHOIR-B1a koro sunucusu: yetki kuralı ve Supabase şeması

**Kullanıcı isteği:** Koro bölümünü plan modunda konuşmak; şef koro kurar,
koristler QR/link ile katılır, ses grupları, Drive'da repertuvar ve kayıtlar,
ödev, kimin gönderdiği, şefin dinleyip yorum bırakması. Kararlar ADR-041.

### Uygulananlar
- `lib/choir/domain/choir.dart`: `ChoirMember.leadsPart` (partisyon şefi;
  parti değişince düşer), `leads()`, `withLeading()`, `isConductor`. JSON'da
  yalnız true iken yazılır; eski veriler okunur.
- `lib/choir/domain/submission.dart`: `SubmissionStatus.forwarded`,
  `forwardedAt`, `forward` (not isteğe bağlı), `requestRetake` (not zorunlu),
  `markListened` partisyon şefini de kabul eder, `PartProgress.forwarded`.
- `lib/choir/domain/choir_access.dart`: kim durum görür, kim dinler, kim geri
  bildirim okur, kim karar verir. Sunucu RLS'si ile aynı kural.
- `supabase/`: `config.toml` (project_id resonia), migration (choirs, members,
  invites, join_requests, submissions, feedback; RLS okuma; tablo yazımı
  kapalı; `create_choir`, `create_invite`, `preview_invite`, `request_join`,
  `decide_join`, `set_member_part`, `set_section_leader`, `remove_member`,
  `submit_take`, `mark_listened`, `leader_decide`, `conductor_review`,
  `can_listen`, `can_read_feedback`; anonim çağrı yok).
- Testler: `test/choir/choir_access_test.dart`, `supabase/tests/choir_isolation_test.sql`.

### Doğrulama
- `supabase test db`: 33/33 (yerel Docker veritabanı).
- `dart tool/quality_check.dart`: format + analyze temiz, **1563 test + 2 skip**.

### Sınırlar
- Uzak Supabase projesi, Google Cloud OAuth, Drive Edge Functions, uygulamada
  giriş/katılım ekranları, uzak depo ve `.resonia` geçişi yok. Uygulama hâlâ
  cihazda çalışıyor; partisyon şefi yerel akışta atanamıyor.
- Dart kuralı ile SQL kuralı ayrı testlerle kilitli; ortak test vektörü yok.
- Gerçek cihaz, gerçek Drive hesabı ve pilot koro doğrulaması yapılmadı.

## 2026-11-10 — Ezgi tekrarı: söyleyiş bitince dinleme kapanır

**Kullanıcı geri bildirimi:** Ezgi bitse de mikrofon dinlemeye devam ediyor.
Neden: cevap penceresi sabit 8 sn idi; erken bitiş yalnız "Bitirdim" ile.

### Uygulananlar
- `lib/trainer/koro/echo_end_detector.dart`: 20 ms'lik canlı perde
  tahminlerinden ses/sessizlik ve nota parçası (≥100 ms, 0,8 yarım ton
  sapma ya da 60 ms boşlukla ayrılır) sayar. ≥200 ms ses sonrası; tüm notalar
  duyulduysa 700 ms, değilse 1,5 sn sessizlikte bir kez bitiş verir.
- `melody_echo.dart`: her cevapta yeni dedektör; bitişte `finishResponse`.
  Bant metni "Aynı sırayla · susunca kendiliğinden biter".
- Puan/hizalama/tolerans değişmedi; karar tüm kayıt analizinde kalır.
- Test: `test/trainer/echo_end_detector_test.dart` (5 test).

### Doğrulama
- `dart tool/quality_check.dart`: format + analyze temiz, **1568 test + 2 skip**.

### Sınırlar
- Eşikler gerçek cihaz/insan sesiyle ayarlanmadı; gürültülü ortamda YIN
  sesli kare üretirse 8 sn yedek pencere devrede kalır.

### Ek: canlı iz notalarla hizalı
- `lib/trainer/koro/echo_trace_layout.dart`: `echoSegments` izi tutulan
  notalara böler (dedektörle aynı kurallar); `echoTraceX` k'inci notayı
  k'inci bandın içine yerleştirir, aradaki boşlukları band sınırına sıkıştırır.
  Canlıyken son nota 600 ms'de bandını doldurur. Nota sayısı ezgiyi aşarsa
  düz zaman ölçeği. `_EchoPainter` bunu kullanır; renk/isabet aynı.
- Test: `test/trainer/echo_trace_layout_test.dart` (5 test).
- Doğrulama: format temiz; koro/trainer analyze temiz; tam test **1575 + 2
  skip** geçti (bir koşuda iki zamanlamaya bağlı features testi yük altında
  düştü, tek başına ve tekrar koşuda geçti). `dart tool/quality_check.dart`
  bu sırada eşzamanlı düzenlenen `stats_tab.dart`'taki 2 kullanılmayan alan
  uyarısında durur; o dosyaya bu işte dokunulmadı.
- Sınır: gürültü kısa nota parçası üretirse iz bir banda kayabilir;
  simülatör/cihazda görsel olarak doğrulanmadı.

## 2026-11-10 — Varsayılan alkış stili Ses halkası + iOS IPA 1.0.0+20

- Kullanıcı isteği: varsayılan alkış görünümü "Ses halkası". Seçim yeni,
  boş bırakılabilir `TrainerStore.clapLook` (stil adı) anahtarında; seçim
  yoksa `ClapStyle.fallback = rings`. Build 19'un `clapStyle` int alanı
  seçmeyenler için de 0 yazdığından okunmuyor (19'da Klasik seçenler bir kez
  yeniden seçer). Testler: varsayılan rings, seçim + yeniden yükleme.
- `pubspec.yaml` 1.0.0+19 → 1.0.0+20; önceki IPA `build/ios/ipa-1.0.0+19/`.
- IPA, ana ağaçtaki commit'lenmemiş başka koro (`lib/choir/…`) işlerini
  içermesin diye HEAD (`ded6b36`) + bu değişiklik + sürüm artışıyla ayrı
  worktree'de üretildi. O ağaçta kalite kapısı: format/analyze temiz; iki
  koro testi eşzamanlı ikinci test turu altında zamanlamadan düştü, tek
  başına geçti. Ana ağaçta tam tur: 1562 test + 2 skip geçti.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<+19 ExportOptions>` exit 0.
  `build/ios/ipa/Vocalart.ipa` 35858310 byte, SHA-256
  `1e4674139ce51716d857db6cfff9cf60942f1639bde6fd302455ac61214f97f4`.
- `verify_ios_ipa.py --pubspec pubspec.yaml`: passed — 1.0.0 (20), Apple
  Distribution L3Z9U2B39K, 4 Mach-O bundle, 8 privacy manifest.
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı.

## 2026-11-10 — Ses aralığı dairesel kadranla gösterilir

- Kullanıcı isteği: ses aralığı, paylaşılan örnekteki gibi daire şeklinde.
  Yeni `lib/trainer/ui/range_dial.dart` (`RangeDial`): 270° kadran, yarım ses
  çentikleri, C notaları kenarda adlı; ölçülen aralık kalın yay + yarım ses
  başına ışınlı yelpaze, iki uç nota halkanın dışında. Varsayılan açıklık
  C2–C6, aralık dışına taşarsa tam oktavlarla genişler. Yalnız kayıtlı
  ölçümün resmidir; yeni değerlendirme/eşik eklemez.
- Aralık testi sonucu: HeroCard'da kadran (koyu tema), ortada aralık metni
  (`range_result`) ve çalışma partisi. Gelişim sekmesi `stats_range` kartında
  düz çubuk yerine kadran, ortada yarım ses sayısı. "TASLAK ÖLÇÜM" etiketi ve
  doğrulanmamış uyarısı korundu.
- Testler: `range_dial_test.dart` (açıklık/genişleme, render). Kadran ilk
  ekranı doldurduğu için `range_ladder_test` skor kartına kaydırarak bakıyor.
- Doğrulama: format temiz; `quality_check` tam turu 1575 test geçti. Son
  analyze turunda tek bulgu bu işin dışında, eşzamanlı yazılan
  `lib/choir/online/online_choir_controller.dart:8` doc yorumu. Görünüm
  yalnız test render'ında (Ahem fontu) kontrol edildi; gerçek cihazda
  bakılmadı.

## 2026-11-10 — CHOIR-B1b Faz 1: çevrimiçi koro ekranları

**Kullanıcı isteği:** "Faz 1 ekranlarına geç" (ADR-041 planı).

### Uygulananlar
- `lib/choir/online/`: `ChoirBackend` arayüzü + `ChoirBackendException`
  (sunucu mesajı → `BackendProblem`), `SupabaseChoirBackend` (yalnız RPC +
  RLS'li okuma), `OnlineChoirController`/`OnlineChoirScope`, `OnlineConfig`
  (`SUPABASE_URL`, `SUPABASE_KEY` dart-define), `invite_code.dart`
  (8 karakter, 0/O/1/I yok; QR `vocalart://join/KOD`), ekranlar
  `online_section.dart` (giriş, koro kur), `online_join.dart` (kod/QR, istek,
  `mobile_scanner`), `online_choir_screen.dart` (üyeler, istek onayı, parti,
  partisyon şefi, çıkarma, ayrılma, silme; davet QR `qr_flutter`).
- `choir_tab.dart`: sunuculu derlemede çevrimiçi bölüm başta, cihazdaki
  korolar ve paket açma altında. `trainer_app.dart`/`main.dart`: yapılandırma
  varsa `Supabase.initialize` ve denetleyici.
- `supabase/migrations/20261110150000_choir_join_extras.sql`,
  `supabase/tests/choir_join_test.sql`, `supabase/templates/sign_in_code.html`,
  `config.toml` (kod şablonu, OTP 10 dk), `supabase/README.md`.
- iOS `NSCameraUsageDescription` (TR/EN); Android INTERNET + CAMERA;
  `scripts/release/verify_android_apk.py` beklenen izinler.
- Testler: `test/choir/online_choir_test.dart` (kod ayrıştırma + 5 ekran
  akışı, `support/fake_choir_backend.dart`), `online_backend_integration_test.dart`
  (isteğe bağlı, gerçek yerel Supabase).

### Doğrulama
- `supabase test db`: 42/42. Entegrasyon (yerel Supabase + Mailpit): 2/2.
- Release doğrulayıcı Python testleri: 4 dosya OK.
- `dart tool/quality_check.dart`: temiz, **1584 test + 4 skip**.
- `flutter build ios --simulator --debug` sunucu ayarıyla geçti; simülatörde
  koro kartı ve giriş ekranı görüldü.

### Sınırlar
- Apple/Google girişi yok (hesap/kimlik bilgisi gerekir); yalnız e-posta kodu.
- Gizlilik manifesti ve mağaza veri etiketleri güncellenmedi: sunuculu derleme
  mağazaya çıkmadan önce e-posta/kullanıcı kimliği/ad beyan edilmeli.
- Simülatörde uçtan uca akış ve gerçek cihazda QR okuma denenmedi.
- Ödev, repertuvar ve kayıtlar çevrimiçi değil (Faz 2–3).

## 2026-11-10 — CHOIR-B2/B3: Drive, repertuvar, ödev, kayıt, partisyon süzgeci

**Kullanıcı isteği:** "diğer fazlara geç".

### Uygulananlar
- Sunucu: `supabase/migrations/20261110180000_choir_drive_media.sql` — `media`
  (Drive dosya id'si istemciye kolon izniyle kapalı), `choir_items`
  (ReferenceAsset/ChoirResource/Assignment JSON'u, yalnız şef yazar, ödev
  yalnız korosunun repertuvarını gösterebilir), `choir_drive` + Vault
  (`_store_drive`, `_drive_token`, yalnız service role), `can_upload_media`,
  `can_read_media`, `drive_status`, `submit_take` v2 (kendi hazır kaydı +
  var olan ödev, `take_kind`), `_add_feedback` sesli not sahipliği.
- Edge Functions (`supabase/functions/`): `drive-oauth` (imzalı 10 dk state,
  yalnız şef, kod → Vault, klasörler), `media` (upload/finalize/GET; finalize
  Drive dosyasının appProperties.mediaId + boyut eşleşmesini ister), Google
  Drive istemcisi, yalnız yerel adreste açılan disk-Drive.
- Uygulama: `lib/choir/data/choir_remote.dart`, `ChoirStore` (remote,
  `onlineChoirIds`, `meId`, `ensureMedia`, `applyOnline/syncOnline/forgetOnline`,
  `leaderDecide`, `partTakes`, rol bilen `reviewQueue`, `canDecide`),
  `lib/choir/online/supabase_choir_remote.dart`, `OnlineMirrorSync`,
  çevrimiçi koro sayfasında Drive satırı + "Ödevler ve kayıtlar"; ekranlarda
  çevrimiçi korolarda paylaşım sayfası yok, hata mesajları, partisyon şefi
  kararları (`review_screen`), "Partimden kayıtlar" (`assignment_screen`),
  lider kuyruğu (`choir_screen`). Paketler: `http`, `url_launcher`.
- Testler: `supabase/tests/choir_media_test.sql`, `supabase/functions/tests/
  media_test.ts`, `test/choir/online_work_test.dart`,
  `online_work_screens_test.dart`, entegrasyon testine uçtan uca senaryo,
  `support/fake_choir_remote.dart`.

### Doğrulama
- pgTAP 70/70; Deno 4/4; entegrasyon 3/3 (yerel Supabase + functions serve +
  disk-Drive); `dart tool/quality_check.dart` temiz, **1594 test + 5 skip**.
- Bulunan ve düzeltilen: Edge Function'da çift Authorization başlığı auth
  sunucusunca reddediliyordu; supabase-dart `order()` varsayılanı azalan
  olduğu için yorumlar ters sıradaydı.

### Sınırlar
- Gerçek Google Drive/OAuth ile denenmedi; uzak Supabase projesi ve Google
  Cloud istemcisi yok. Drive'daki dosyalar koro/üye silinince kalır.
- Kayıtlar sıkıştırılmadan WAV; büyük dosyada yükleme tek PUT (kaldığı yerden
  devam yok); çevrimdışı yükleme kuyruğu yok, hata mesajı gösterilir.
- Simülatör/cihazda denenmedi; PDF nota kayıt ekranında, push bildirim yok.

## 2026-11-10 — CHOIR-B2 gerçek Google Drive ile yerel doğrulama

- Google Cloud (koro hesabı, "My First Project"): kapsamlar `openid`,
  `userinfo.email`, `drive.file` (hassas/kısıtlı kapsam yok); test kullanıcısı
  koro hesabı; Web istemcisi `Vocalart Supabase`, yönlendirme
  `http://127.0.0.1:54321/functions/v1/drive-oauth/callback`.
- Sırlar yalnız `supabase/functions/.env.local` içinde (git yok sayıyor, 600).
- Sonuç: izin → refresh token Vault'ta → klasörler oluştu → repertuvar dosyası
  yüklendi, doğrulandı, aynı baytlarla okundu.
- Açık: yayına alma (ana sayfa + gizlilik politikası), uzak proje yönlendirme
  adresi, uygulama ekranlarıyla gerçek Drive denemesi, deneme koro klasörünün
  Drive'dan silinmesi.

## 2026-11-10 — CHOIR-B2 Drive klasör yerleşimi ve gerçek Drive denemesi

- Kullanıcı kararı: önce eser, sonra parti. `supabase/functions/_shared/layout.ts`
  (`choirRoot` choirId app property ile koro klasörünü bulur, `ensurePath` yol
  anahtarıyla `choir_drive.folders` önbelleği); `media_core.ts` `placeOf`:
  repertuvar `Eserler/<Eser>/MIDI ve nota` veya `Kaynaklar/<raf>`, kayıt ve
  sesli not `Eserler/<Eser>/Kayıtlar/<Parti>`. Korist kaydının partisi sunucudaki
  üyelikten gelir. Uygulama `work` (parça başlığı), `shelf`, `part` gönderir.
- Gerçek Google (yerel Edge Functions, `.env.local`): yeni test korosu, koro
  hesabı izni panede verdi → "Drive bağlandı". 6 yükleme (şef: eser MIDI, eser
  PDF, Notalar PDF, Prova kaydı; korist: kayıt; partisyon şefi: sesli not) →
  hepsi PUT 200, finalize 200, GET aynı bayt. Drive API ağacı:
  `Vocalart/Drive Deneme Korosu/Eserler/Gloria/{Kayıtlar/Soprano, MIDI ve nota}`,
  `Kaynaklar/{Notalar, Prova kayıtları}`, adlar beklendiği gibi
  ("2026-11-10 · Elif Yılmaz · Gloria 1–24 · deneme 1.wav").
- Doğrulama: `supabase test db` 70/70, Deno 5/5, `dart tool/quality_check.dart`
  1594 test + 5 skip, format/analyze temiz.
- Sınırlar: dosyalar sentetik bayt; uygulama ekranlarından gerçek Drive akışı
  yok; elle silinen Drive klasörü önbellekte kalır; eser adı değişirse eski klasör
  kalır; koro silinince Drive temizlenmez; OAuth Testing'de (7 gün). Koro
  Drive'ında `Vocalart · Drive Deneme` ve `Vocalart/Drive Deneme Korosu` deneme
  klasörleri duruyor (silme kullanıcı kararı). Betikler repoya eklenmedi.

## 2026-11-10 — iOS IPA 1.0.0+21

- `pubspec.yaml` 1.0.0+20 → 1.0.0+21; önceki IPA `build/ios/ipa-1.0.0+20/`.
  Kaynak: `main` (`4b24b5c`, koro çevrimiçi + ses aralığı kadranı + ezgi tekrarı)
  + yalnız doküman değişiklikleri; kalite kapısı 1594 test + 5 skip.
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --export-options-plist=<+20 ExportOptions>` exit 0. `SUPABASE_URL` verilmedi:
  çevrimiçi koro bu derlemede kapalı, koro modülü cihaz içi çalışır.
- `build/ios/ipa/Vocalart.ipa` 36601399 byte, SHA-256
  `17311abb7f23120d816def6c65678a46d0a17aa5b9510fef2ca239047eadd449`.
  `verify_ios_ipa.py`: passed — 1.0.0 (21), Apple Distribution L3Z9U2B39K,
  4 Mach-O bundle, 12 privacy manifest.
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı. Sürüm artışı commit'siz.

## 2026-11-11 — CHOIR-B4 hesap silme

- Neden: hesap açan uygulamada App Store uygulama içi hesap silme ister
  (5.1.1(v)); çevrimiçi koroda yalnız "Çıkış yap" vardı.
- Karar (bu oturumda, tersine çevrilebilir): şef korosu dururken hesabını
  silemez, önce koroyu siler (tek şef, devretme yok; koroyu silmek 35 kişinin
  işini silerdi). Lider notları (yazdığı geri bildirim) hesapla birlikte silinir.
- Sunucu: `supabase/migrations/20261111090000_delete_account.sql`
  (`_delete_account(u)`, service role); `supabase/functions/account`
  (`_shared/account_core.ts`): token → şef mi (409) → kişinin `media`
  dosyalarını koro Drive'ından `deleteFile` (kalıcı, 404 sorun değil; hata →
  502, hesap kalır) → `_delete_account`. `DriveApi.deleteFile` (Google DELETE,
  DiskDrive). `config.toml` `[functions.account] verify_jwt = false` (token
  fonksiyonda doğrulanır, media gibi).
- Uygulama: `ChoirBackend.deleteAccount`, `BackendProblem.conductsChoir`,
  `OnlineChoirController.deleteAccount`, koro sekmesinde kırmızı "Hesabı sil"
  + onay penceresi + "Hesabın silindi." Silince yerel oturum kapanır;
  `OnlineMirrorSync` çevrimiçi koroları cihazdan siler.
- Testler: `supabase/tests/choir_account_test.sql` (14), Deno
  `tests/account_test.ts`, `online_choir_test.dart` (2 ekran + hata eşleme),
  `online_backend_integration_test.dart` (gerçek yerel sunucu).
- Doğrulama: pgTAP 84/84, Deno 7/7, entegrasyon 4/4 (disk-Drive ile; gerçek
  Google sunucusuyla Drive uçtan uca testi beklendiği gibi düşer), kalite
  kapısı 1596 test + 6 skip, format/analyze temiz.
- Sınırlar: gerçek Google Drive'da silme denenmedi; uzak deploy yok; şefin
  repertuvarı Drive'da koro silinince kalır; mağaza incelemesi yapılmadı.

## 2026-11-11 — CHOIR-B5 uzak Supabase kurulumu

- Kullanıcı yetkisi: "supabase'i sen onayla"; bölge sorusunda var olan Mumbai
  projesi, kapsamda DB + fonksiyonlar + sırlar; Google yönlendirme adresini
  ekleyip kaydetme ayrıca onaylandı. SMTP ertelenmiş kalıyor.
- `supabase link --project-ref wyzbfossrdvnocgsnfuw`; `db push --dry-run`
  sonra `db push`: 4 migration uygulandı.
- `supabase secrets set` (değerler yazdırılmadan, geçici dosya silindi):
  GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET (yerel `.env.local`'daki istemci),
  yeni `DRIVE_STATE_SECRET` (openssl rand), FUNCTIONS_PUBLIC_URL.
- `functions deploy media drive-oauth account --use-api`: üçü ACTIVE,
  verify_jwt false. Duman: giriş yokken 401 ×3, bozuk callback 400.
- Google Cloud `Vocalart Supabase` istemcisi: yönlendirmeler yerel + uzak,
  kaydedildi ve yeniden açınca doğrulandı.
- Sınırlar: uzak projede gerçek giriş, Drive bağlama, yükleme ve hesap silme
  denenmedi; SMTP yok; `config.toml` auth ayarları uzağa aktarılmadı; veri
  Mumbai'de (KVKK aydınlatma/açık rıza gerekiyor).

## 2026-11-11 — CHOIR-B6 Resend SMTP ve kod şablonları (uzak)

- Kullanıcı: `vocalart.app` (Cloudflare, otomatik yenileme kapalı), Resend'de
  `mail.vocalart.app` (Cloudflare domain connect ile 2 CNAME + DKIM TXT,
  Verified), Sending access API anahtarı, Supabase SMTP Settings (anahtarı
  kullanıcı girdi).
- Panede (kullanıcı oturumu): şablonlar `supabase/templates/sign_in_code.html`
  ile; konu "Vocalart giriş kodu / sign-in code"; Email provider
  `MAILER_OTP_LENGTH` 8 → 6, `MAILER_OTP_EXP` 3600 → 600 (ilk kaydetme
  tutmadı, ikinci kaydetme yeniden açınca doğrulandı). Rate limits zaten
  e-posta 30/saat, SMTP max frequency 60 sn; değiştirilmedi.
- Deneme: publishable key ile `POST /auth/v1/otp` → 200; kullanıcı kod
  e-postasının geldiğini doğruladı. Kodla doğrulama (verify) ve uygulama içi
  giriş henüz denenmedi.
- Not: e-posta adresleri Resend Tokyo bölgesinden, veriler Supabase Mumbai'de;
  KVKK aydınlatma metnine ikisi de girmeli.

## 2026-11-11 — CHOIR-B7 uzak deneme, KVKK onayı, gizlilik manifesti, site

- Simülatör (`flutter build ios --simulator --debug` + uzak SUPABASE_URL ve
  publishable key): giriş ekranında yeni KVKK açık rıza kutusu → kod istendi →
  kullanıcı kodu verdi → giriş; "Vocalart Test" korosu kuruldu; Drive kartı
  Safari'de Google iznini açtı, kullanıcı koro hesabıyla onayladı, uzak
  `choir_drive` satırı ve kök klasör oluştu, uygulama bağlı gösterdi; koro
  silindi; hesap silindi (uygulama giriş ekranına döndü). Uzak DB sorgusu:
  kullanıcı 0, koro 0, choir_drive 0, Vault'ta `drive-%` 1 → açık bulundu.
- `20261111120000_drive_secret_cleanup.sql`: choir_drive silinince Vault
  anahtarı da silinir; sahipsiz anahtarlar temizlenir. pgTAP +2 (86/86).
  Kullanıcı onayıyla uzak projeye uygulandı: tetikleyici var, sahipsiz anahtar 0.
- Uygulama: `SignInScreen` `_consent` kutusu (`sign_in_consent`), gizlilik
  bağlantısı (`CT.privacyUrl`, TR gizlilik.html / EN privacy.html); test
  güncellendi (onaysız kod gitmez, bağlantı doğru adresi açar).
- `ios/Runner/PrivacyInfo.xcprivacy`: EmailAddress, Name, UserID, AudioData,
  OtherUserContent (linked, tracking yok, AppFunctionality);
  `scripts/release/verify_ios_ipa.py` `EXPECTED_COLLECTED_DATA`, eklenti
  manifestleri hâlâ boş olmalı; Python testleri 16/16.
- `site/`: index.html, gizlilik.html (KVKK aydınlatma), privacy.html,
  style.css. Yayında değil; veri sorumlusu ve iletişim adresi kullanıcı
  onayı bekliyor; hukuki dayanak hukukçu kontrolü bekliyor.
- Kalite kapısı 1596 test + 6 skip. Simülatörde iOS metin enjeksiyonunda "@"
  karakteri önceki metni seçip siliyordu (araç sorunu; uygulama değil).

## 2026-11-11 — CHOIR-B8 site yayını ve Google OAuth üretim

- Cloudflare: `npx wrangler@3.90.0 login` (kullanıcı tarayıcıda onayladı;
  kapsam account/user read, pages write, zone read), `pages project create
  vocalart`, `pages deploy site` (4 dosya). Panede (kullanıcı oturumu)
  Custom domains → `vocalart.app` → CNAME (proxied) → Activate. Panede
  `https://vocalart.app/`, `/gizlilik`, `/privacy` açıldı. Bu makineden
  curl `*.pages.dev`'e bağlanamadı (ağ), doğrulama tarayıcı panesinde.
- Google Auth Platform (koro hesabı): Branding'e ana sayfa ve gizlilik
  bağlantısı, izinli alan adı `vocalart.app`; kaydedildi ve yeniden açınca
  doğrulandı. Audience → Publish app → Confirm → "In production".
- Kullanıcı gizlilik metnindeki veri sorumlusu ve iletişim adresini onayladı.

- Kullanıcı `vocalart.app` otomatik yenilemesini açtı (2026-11-11).

## 2026-11-11 — iOS IPA 1.0.22+22 (çevrimiçi koro açık)

- `pubspec.yaml` 1.0.0+21 → 1.0.22+22 (kullanıcı kararı: sürüm adı build numarasını izler, 1.0.<build>); önceki IPA `build/ios/ipa-1.0.0+21/`.
  Kaynak: `main` `c76fcbc` (hesap silme, KVKK onayı, gizlilik manifesti).
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta
  --dart-define=SUPABASE_URL=https://wyzbfossrdvnocgsnfuw.supabase.co
  --dart-define=SUPABASE_KEY=<publishable>`: çevrimiçi koro bu derlemede açık
  (uzak `vocalart-koro`, Mumbai). Uygulamada yalnız publishable anahtar var.
- `build/ios/ipa/Vocalart.ipa` 36614699 byte, SHA-256
  `9bda68b777fe0ccd4b387f0bb3792a07100ceeda6638adc4672f9577f7a83138`.
  `verify_ios_ipa.py`: passed — 1.0.22 (22), Apple Distribution L3Z9U2B39K,
  12 privacy manifest (uygulama manifesti beklenen veri türlerini beyan ediyor).
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı. Sürüm artışı commit'siz.
  App Store Connect'te gizlilik etiketleri (e-posta, ad, kullanıcı kimliği,
  ses, kullanıcı içeriği; hesaba bağlı, takip yok) ve gizlilik politikası
  adresi `https://vocalart.app/privacy.html` girilmeli.

## 2026-11-11 — CHOIR-B9 Drive'a sıkıştırılmış kayıt (AAC/M4A)

Neden: kayıtlar sıkıştırılmamış WAV (≈5,3 MB/dk); 30 kişilik bir koroda
sezonluk ≈900 kayıt ≈14 GB eder, koronun ücretsiz 15 GB kotasını doldurur.
Kullanıcı kararı: sıkıştıralım.

- `lib/choir/audio/audio_codec.dart`: `AudioCodec` (compress, decodeToWav) ve
  `PlatformAudioCodec` (MethodChannel `vocalart/audio_codec`; boş çıktı hata).
- `ChoirStore.codec`; `_uploadLocal` WAV'ı M4A'ya çevirip yükler, M4A'yı
  sunucu kimliğiyle tutar, WAV'ı siler. Kodlayıcı hatası → WAV gönderilir;
  yükleme hatası → M4A silinir, WAV kalır. Uygulama yalnız gerçek uygulamada
  `PlatformAudioCodec` takar (testler/enjekte depo: null).
- `peaksOfFile(..., codec:)`: WAV olmayan dosyayı geçici WAV'a açıp dalgayı
  çıkarır; dinleme ekranı `store.codec` verir.
- iOS `ios/Runner/AudioCodec.swift` (AVAudioFile; AAC 96 kbps/kanal; decode
  kanalları ortalar) — `AppDelegate` kaydeder, Xcode projesine eklendi.
- Android `AudioCodec.kt` (PCM16 WAV okur, MediaCodec AAC-LC + MediaMuxer
  MPEG-4; decode MediaExtractor + MediaCodec, mono ortalama) — `MainActivity`.
- Testler: `test/choir/online_work_test.dart` +5;
  `integration_test/audio_codec_test.dart` iOS 26.5 simülatör: geçti
  (WAV 1764044 B → M4A 158775 B, 20 sn ton). Android: `./gradlew app:assembleDebug` geçti (Kotlin derleniyor);
  emülatörde test başka bir Flutter işleminin kilidi yüzünden koşmadı,
  kullanıcı kararıyla geçildi — Android kodlayıcısı doğrulanmadı.
- `dart tool/quality_check.dart`: format, analyze, **1601 test + 6 skip** geçti.
- Sınırlar: gerçek cihaz ve gerçek şarkı kaydıyla dinleme kalitesi ve
  gerçek Drive'a M4A yüklemesi denenmedi. Eski WAV kayıtları dönüştürülmez.
  Sürüm/commit yok.

## 2026-11-11 — HUM-07a kapasite ve birim maliyet stres kapısı

- `HumanReviewCapacityAssumptions/Report`; aktif Plus abonesi, hak ve kullanım
  baz puanından talebi yukarı yuvarlar. Review+clarification ve QA dakika bütçesi,
  educator count × aylık dakika kapasitesiyle karşılaştırılır.
- `HumanReviewEconomicsAssumptions/Report`; brüt fiyat, KDV, mağaza komisyonu,
  iade rezervi, dijital/destek/edinim/içerik ve educator+QA maliyetlerini yalnız
  integer kuruş/baz puanla hesaplar; yüksek kullanımda negatif katkıyı gizlemez.
- `HumanReviewPilotEvidence/OfferAssessment`; 20 vaka/3 educator tabanı,
  on-time/quality eşikleri, high-use kapasite ve katkı blocker'larını açık tutar.
  Yerel analiz güçlü olsa dahi external pricing/legal onayı zorunlu ve
  `paidOfferAuthorized=false`.
- Unavailable evidence gateway backend yokken fail-closed. 11 yeni adversarial
  test ve HUM-06a regresyonları hedefli geçti. Tam kalite kapısı format 477/0,
  analyze temiz, **1612 test geçti ve 6 opt-in test skip edildi**.
- Gerçek pilot, kapasite, ücret, talep, güncel mağaza/vergi, ödeme isteği,
  hukuk/fiyat onayı yoktur. Agora değiştirilmedi; API/ödeme/commit/push/deploy yok.

## 2026-11-11 — Koro: başarı ölçüsü, seri modu, alkış ritmi uzunluğu

- `lib/trainer/ui/round_streak.dart`: `roundRatio` (doğru ÷ beklenen+fazla),
  `meetsPassBar`, `passPercentChoices` [60,70,80,90,100], ekran içi
  `RoundStreak` (2 üst üste ile açılır) ve `StreakBanner`.
- `TrainerStore.passPercent` (varsayılan 100; listede olmayan değer 100'e
  döner). Ayarlar > "Başarı ölçüsü" seçicisi.
- Alkışla ritim: beklenen sayıda alkış gelince mikrofon kapanır ve hemen
  değerlendirilir (sondaki ses fazla sayılmaz). `clapLadder`: kolaydan zora
  sıra korunur; `ClapRhythm.extendedTo` tam ölçü ekler, aksakta kapanış
  vuruşunu korur, ölçüye göre tekrarlamayan ritme dokunmaz. Seviye başına en az
  `4 + seviye ~/ 2` alkış ve öncekinden az değil: 4,6,7,7,7,9,9,9,10,12,15,15.
  `clapDotsHiddenFrom` = merdivenin yarısı (seviye 7+): nokta/izler gizli.
  `clapLevel` sırası değişmedi.
- Ezgi tekrarı: doğru nota ÷ hizalama adımları (yanlış oktav ve fazla nota
  aleyhte). Ses sayma: soru başına seri, sonuçta yüzde ve başarı ölçüsü.
- Testler: `test/trainer/clap_streak_test.dart` (yeni), `melody_echo_test.dart`
  +1. Tam kalite kapısı: format 481/0, analyze temiz, **1631 test + 6 skip**
  geçti (aynı klasördeki Bugün ekranı oturumunun değişiklikleri dahil; ilk
  koşuda goal_onboarding testi bir kez düştü, tek başına ve tekrar koşuda geçti).
- Sınırlar: gerçek cihaz/mikrofon denemesi yok; eşik ve uzunluklar benchmark
  değil. `RhythmImitationScreen` (ritim tekrarı/aksak) ve Dinle ve söyle bu
  ölçü ve seriyi kullanmıyor. Commit yok.

## 2026-11-11 — Bugün kartı yeniden tasarım ve adım atlama

- İstek: bugün hangi egzersizlerin/derslerin yapılacağı belli olsun; ders
  başladıktan sonra egzersizler arasında "bu dersi atla" denebilsin; tasarım
  iyileşsin.
- `lib/trainer/home/today_steps.dart`: `TodayStep` (ad, açıklama, ikon, bugün
  yapıldı mı, sayfası), `walkToday` (ilk açık adımdan ya da dokunulan adımdan
  sırayla yürür) ve `TodayStepFrame` (sayfanın altında "ADIM n/N · Sırada: X"
  şeridi ve "Atla"/"Sıradaki"/"Bitir" düğmesi). Geri/kapat yürüyüşü bitirir;
  adım o arada yapıldıysa ya da sayfa "devam" (true) dediyse sıradakine geçer.
- `home_shell.dart`: `todaySteps` rotanın adımlarını tek listede kurar; kart
  bu listeyi numaralı satırlar, "Şimdi" işareti, ince ilerleme çubuğu ve tek
  ana düğmeyle gösterir ("Devam et · Ses" gibi). Halka süsleri metnin üstüne
  bindiği için kaldırıldı; ayrı adım kartları kaldırıldı (`route_*` anahtarları
  satırlarda duruyor).
- `LessonFlow`: yürüyüş içindeyken "Devam et"/kapı tekrarı sayfayı yerinde
  değiştirir (`TodayStepFrame.swap`), böylece yürüyüş adımını kaybetmez.
- `ReviewSession`: tekrar kartları tek sayfada (kartlar → özet), yürüyüş onu
  bekleyebilir. `startReview` aynı sayfayı açar.
- `TrainerStore.voiceDay/voicedToday/markVoiceDone`: "Kaç ses" turunun sonu ve
  ölçülmüş ses aralığı ses adımını bugün için tamamlar (ölçüm değil, işaret).
- Testler: `test/trainer/today_steps_test.dart` (adlar ve "Şimdi", atla ile
  üç adımı gezip hiçbir şeyi işaretlememe, dokunulan adımdan başlama, nefes
  bitince "Derse başla", `voiceDay` kalıcılığı). Nefes duraklatma testi küçük
  test ekranında saati geri kaydırır (şerit yüksekliği yüzünden).
- Kalite kapısı: format temiz, analyze temiz, 1631 test geçti, 6 atlandı
  (aynı klasördeki koro egzersizi oturumunun o anki değişiklikleri dahil).
- Sınırlar: gerçek cihazda denenmedi. İsteğe bağlı `screenshot_tour_test`
  ders tanıtımında takılıyor; bu değişiklikten önceki ders akışı
  değişikliklerine göre güncellenmemiş, bu işte düzeltilmedi. Commit yok.

### 2026-11-11 · Nota eğitimi "Söyle" kartı canlandırıldı (PitchSingCard)
- Yeni `lib/trainer/learn/pitch_sing_card.dart`: ikonlu Dinle→Bekle→Söyle→Kontrol çubuğu (aktif adım büyür/renklenir), dinleme/söyleme boyunca `AudioReactiveOrb` canlı seviye, Söyle aşamasında `LivePitchTracker` ile canlı Pes–Tiz göstergesi (yalnız görüntü; eşiksiz, yanlış oktavda işaret yok), aynı oktavda ölçülen denemede küçük kutlama + yön geri bildirimi; "İstersen dene, istersen atla" ve PUANSIZ etiketi.
- Ölçüm/puan değişmedi: sonuç hâlâ tüm kayıt analizinden, `scoringEnabled=false`, ilerlemeye yazılmaz. Kutlama başarı değil "ses ölçüldü" anlamında; yanlış oktav/ölçülemeyen denemede yok. Reduced motion: orb durur, geçişler anında.
- Mobil kompozisyon `PluginAudioLabBackend(livePcm: true)` oldu (canlı ipucu için; WAV/analiz aynı).
- Testler: `test/trainer/pitch_sing_card_test.dart` (4), mevcut sing UI testleri `ensureVisible` ile uyarlandı. `dart tool/quality_check.dart` geçti (1635 test).
- Sınır: gerçek cihazda/mikrofonla doğrulanmadı; livePcm yolunun bu ekranda gerçek cihaz davranışı ve canlı YIN ipucunun doğruluğu bekliyor.

## 2026-11-11 — iOS IPA 1.0.23+23

- `pubspec.yaml` 1.0.22+22 → 1.0.23+23; önceki IPA `build/ios/ipa-1.0.22+22/`.
  Kaynak: commit edilmemiş çalışma ağacı (Söyle kartı PitchSingCard, Bugün ekranı ve koro alıştırma değişiklikleri dahil).
- `flutter build ipa --release --dart-define=RESONIA_CHANNEL=beta --dart-define=SUPABASE_URL=… --dart-define=SUPABASE_KEY=<publishable>`
  (`manageAppVersionAndBuildNumber=false`) exit 0.
- `build/ios/ipa/Vocalart.ipa` 36656298 byte, SHA-256 `3acc353cc6b7a060cf3d13470c5ec9954c013c6605cc4798b19689ead49c4f78`.
  `verify_ios_ipa.py`: passed — 1.0.23 (23), Apple Distribution L3Z9U2B39K, 12 privacy manifest.
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı. Sürüm artışı commit'siz.

## 2026-11-12 — Drive bağlama callback'i ham HTML gösteriyordu

- Gerçek cihaz (iPhone, 1.0.23) raporu: Drive bağlandıktan sonra tarayıcı
  `…supabase.co/functions/v1/drive-oauth/callback` sayfasını kaynak metin olarak
  gösterdi ve `callback.txt` indirmeyi önerdi. Sebep: barındırılan Supabase,
  Edge Function'ın `text/html` yanıtını `text/plain` olarak sunuyor; yerel
  yığında görünmüyordu.
- Düzeltme: `oauth_core.ts` `resultUrl` verilince callback sonucu 303 ile
  statik sayfaya yollar (`?durum=ok|sure|yetki|izin|hata`; URL'de koro adı ve
  e-posta yok). `env.ts`: varsayılan `https://vocalart.app/drive.html`,
  `DRIVE_RESULT_URL` ile değişir; yerel dev-drive yığını satır içi sayfada
  kalır. Yeni `site/drive.html` (TR/EN, noindex).
- Kontrol: `deno check` temiz. `media_test.ts`'e yönlendirme senaryoları
  eklendi ama ÇALIŞTIRILMADI (Docker/yerel Supabase kapalı). Dart kodu
  değişmedi.
- Sınır: canlıda değil — `drive-oauth` fonksiyon deploy'u ve `site/` Cloudflare
  Pages yayını kullanıcı yetkisi bekliyor; sıra önce site, sonra fonksiyon.
  Ekran görüntüsündeki denemenin Drive'ı gerçekten bağlayıp bağlamadığı
  doğrulanmadı (uygulamadaki Drive satırından bakılmalı). Commit yok.

## 2026-11-12 — HUM-01a eğitimci uzmanlığı doğrulama sınırı

- `HumanReviewEducatorQualification`; educator/qualification, exact specialty,
  opaque verifier/evidence, rubrik sürümü, UTC validity ve revocation taşır.
- `permits` hedef/eğitimci/zamanı exact değerlendirir. Konservatuvar işitme,
  koro, şan ve çalgı uzmanlığı birbirine otomatik yetki vermez.
- `HumanReviewQualificationAssessment`, HUM-04 atamasında qualification ve
  educator eşleşmesi, doğrulama sonrası başlangıç, expiry/revocation ve erişim
  penceresini fail-closed denetler; blocker kümesi immutable'dır.
- Unavailable gateway backend yokken qualification döndürmez. 8 yeni
  adversarial test + HUM-04a regresyonları olmak üzere hedefli 16 test geçti;
  tam kalite kapısı format 485/0, analyze temiz, **1643 test geçti ve 6 opt-in
  test skip edildi**.
- Bu yerel sözleşme gerçek kimlik, belge, pedagojik yetkinlik veya insan
  yazarlığı kanıtı değildir. Gerçek doğrulayıcı/eğitimci, evidence storage,
  RBAC/audit, sözleşme/ücret ve pilot dış kapıları açık. API/ödeme/commit/push/
  deploy yok; Agora değiştirilmedi.

## 2026-11-12 — AUDIT-01–06 iOS kalite denetimi: veri koruma, seri, gün dönümü, çevrimiçi hata yolları

**Kullanıcı isteği:** Uygulamanın uçtan uca denetimi ve en yüksek etkili
düzeltmelerin küçük, test edilmiş dilimlerle uygulanması. Önce baseline alındı
(format 485/0, analyze temiz, 1643 test + 6 skip). Düzenlemeden önce çalışma
ağacı dal/commit geçmişine dokunmadan `refs/checkpoints/pre-ios-audit` altına
anlık görüntü olarak kaydedildi (`git diff refs/checkpoints/pre-ios-audit`
bu turun değişikliklerini gösterir). Commit/push/deploy yok.

### Bulunan ve düzeltilen hatalar (hepsi önce başarısız testle kanıtlandı)

- **AUDIT-01 (P0, veri kaybı):** `TrainerStore.load()` hata verince
  (`FormatException`, IO hatası) `loadFailed` set ediliyor ama hiçbir yerde
  okunmuyordu; uygulama ilk açılış gibi onboarding gösteriyor ve ilk `save()`
  okunamayan `ear_trainer.json` dosyasının üzerine boş ilerleme yazıyordu.
  Koro deposu aynı durumu zaten koruyordu ("Never wipe unreadable data").
  Düzeltme: `loadFailed` iken hiçbir yazım yapılmaz; uygulama onboarding
  yerine `StoreRecoveryScreen` gösterir ("Yeniden dene" / onaylı "Sıfırdan
  başla"). Sıfırdan başlamak dosyayı silmez, `ear_trainer.unreadable.json`
  olarak kenara alır (`JsonFileStore.setAside`); "verilerimi sil" bu kopyayı
  da siler. `TrainerPersistence` arayüzüne `setAside()` eklendi.
- **AUDIT-02 (P1):** Günlük seri, bugünün kaydı soru içermeden var olduğunda
  (ör. biten "Kaç ses" turu `recordSession()` çağırır) dünü saymıyor, 0
  gösteriyordu. `streak` artık bugünün *etkin* olup olmadığına bakar.
- **AUDIT-03 (P1):** Uygulama arka planda geceyi geçirince Bugün sekmesi
  (seri, günün adımları, tekrar kartları) bir sonraki kayda kadar dünü
  gösteriyordu. `resumed` olayında gün anahtarı değiştiyse
  `TrainerStore.clockMoved()` dinleyicileri uyarır.
- **AUDIT-04 (P1):** `SupabaseChoirRemote._post` JSON olmayan gövdede (geçit
  hata sayfası, dizi, düz metin) `FormatException`/`TypeError` fırlatıyor,
  isteklerde zaman aşımı yoktu; `runOnline` yalnız `ChoirBackendException`
  yakaladığı için çağıran ekranın meşgul durumu açık kalıyordu. Artık gövde
  güvenli çözülür, kısa JSON isteklerinde 30 sn zaman aşımı "bağlantı yok"a
  döner ve `runOnline` beklenmeyen hatayı raporlayıp (`FlutterError`) genel
  mesajla `false` döner. Dosya baytları (yükleme/indirme) zaman aşımına
  bağlanmadı.
- **AUDIT-05 (P1, sertleştirme):** `Supabase.initialize` hata verirse `main()`
  `runApp`'ten önce bitiyordu. Artık hata yerel günlüğe yazılır,
  `OnlineConfig.startFailed` çevrimiçi koroyu o açılış için kapatır, kişisel
  çalışma açılır. Kod okumasıyla bulundu; gerçek bir başlatma hatası
  üretilerek denenmedi.
- **Dispose sonrası setState:** `review_screen` (sesli not durdurma),
  `library_screen` (dosya/tarih seçimi), `assignment_editor` (saat/parça)
  await sonrası `mounted` kontrolü aldı.

### Deneyim cilası

- **AUDIT-06:** Giriş ekranında klavyenin return tuşu kodu gönderir/doğrular
  (KVKK onayı olmadan göndermez); kod alanı ekrana gelince odaklıdır ve yalnız
  rakam alır. Koro kurma formunda adlar büyük harfle başlar, return ilerletir.
- Açılış: yükleme ekranı beyaz yerine native açılış ekranıyla aynı krem
  (`TC.canvas`); krem → beyaz → krem geçişi kalktı.

### Testler

- Yeni: `test/trainer/store_recovery_test.dart` (6),
  `test/trainer/day_rollover_test.dart` (1),
  `test/choir/supabase_choir_remote_test.dart` (4); eklenen:
  `trainer_store_test` (seri), `file_profile_repository_test` (kenara alma),
  `online_choir_test` (klavye, beklenmeyen hata),
  `integration_test/app_journeys_test.dart` (gerçek dosya sisteminde
  okunamayan ilerleme).

### Doğrulama

- `dart tool/quality_check.dart`: format 489/0, analyze temiz, **1658 test
  geçti, 6 opt-in skip** (baseline 1643). `integration_test` dahil format ve
  analyze ayrıca temiz.
- iOS 26.5 simülatör (iPhone 17 Pro): `flutter build ios --simulator --debug`
  başarılı; `integration_test/app_journeys_test.dart` **7/7 geçti** (gerçek
  dosya sistemi ve gerçek ses eklentileri; mikrofon açılmaz). Uygulama
  açılıp karşılama ekranı görüldü.
- Yolculuk testleri bu turdan önce bayattı: ilk koşuda 7'den 2'si geçti.
  Kaldırılmış `tab_3`/`opt_singer` anahtarları, Egzersizler sekmesine taşınan
  beceriler ve İngilizce simülatörde Türkçe metin beklentisi düzeltildi
  (test yereli Türkçe'ye sabitlendi). Uygulama kodu bunun için değişmedi.

### Sınırlar ve açık bulgular (kod değişmedi)

- Gerçek cihaz, VoiceOver, mikrofon ve performans profili (soğuk açılış, kare
  süresi) ölçülmedi; bu turda performans iddiası yok.
- AUDIT-05 ve gerçek ağ zaman aşımı yalnız kod okuması/sahte istemciyle.
- Güvenlik: Supabase oturumu varsayılan depoda (Keychain değil); yeni paket
  kararı ister. Yükleme tüm dosyayı belleğe okur (büyük prova kaydı/PDF).
- iPad hedef ailesinde, iPad düzeni denetlenmedi. `.maestro` akışları ve
  `choir_journey_test` bu turda koşulmadı.
- Commit/push/deploy yok; Agora değiştirilmedi.

## 2026-11-12 — STRAT-01 ürün stratejisi önerisi (yalnız belge)

**Kullanıcı isteği:** Vokal koçluğu + koro yönetimi için depo denetimi, rakip
araştırması, öğrenme modeli, koro iş akışı, paketleme/fiyat ve 30/60/90 günlük
yol haritası; onaydan önce kod değişikliği yok.

- Yeni belge: `docs/product/PRODUCT_STRATEGY_2026-11-12.md` (İngilizce; istek
  İngilizceydi).
- Kaynak: `lib/trainer`, `lib/choir`, `supabase`, tasarım çıktıları, önceki
  ürün belgeleri; rakipler için 12 Kasım 2026'da okunan resmî site ve App
  Store sayfaları (ülke/para birimi belgede yazılı).
- Sınırlar: masa başı araştırma; rakip uygulama kurulmadı, ücretli hesap
  denenmedi; Vocalart ekranları cihazda yeniden gezilmedi. cori ve Choirhub
  fiyatı, Türkiye mağazasında dış ödeme bağlantısı hakkı ve Türkiye'ye özgü
  dijital vergiler doğrulanmadı. Fiyat senaryoları hipotezdir, gelir tahmini
  yoktur. Apple 3.1.3 yolu hukukçu/Apple teyidi ister.
- Kod, abonelik yapılandırması, tasarım ve ses motoru değişmedi; kalite kapısı
  koşulmadı (kod değişikliği yok). Commit/push/deploy yok; Agora değiştirilmedi.

## 2026-11-12 — HUM-04a2 qualification bağlı yorum yetkisi

- `HumanReviewAuthorizedFeedback`, HUM-04 yapılandırılmış yorum, review goal ve
  HUM-01a qualification kaydını tek local authorization envelope'a bağlar.
- Exact specialty, educator/qualification token, assignment validity window ve
  authored time birlikte geçmeden envelope kurulmaz. Expiry/revocation sınırını
  aşan assignment reddedilir.
- Yeni `HumanReviewAuthorizedFeedbackGateway` yalnız authorized envelope kabul
  eder; unavailable adapter backend yokken teslim üretmez.
- 6 yeni adversarial test; qualification ve feedback regresyonlarıyla hedefli
  22 test geçti. Tam kalite kapısı format 497/0, analyze temiz, **1697 test
  geçti ve 6 opt-in test skip edildi**.
- Bu kod gerçek identity/credential lookup, insan yazarlığı, private playback,
  backend RBAC/audit veya teslim kanıtı değildir. API/ödeme/commit/push/deploy
  yok; Agora değiştirilmedi.

## 2026-11-12 — STRAT-02 ilk paket B1–B6

**Kullanıcı isteği:** Strateji belgesindeki ilk paketi (ödeme işi olmadan) uygula.

### Uygulananlar

- **B1 takvim ve katılım:** `lib/choir/domain/event.dart` (`ChoirEvent`,
  `EventRsvp`, `ReadyMark`, `readyCount`); `ChoirAccess` yeni kurallar;
  `ChoirRemote` + `SupabaseChoirRemote` + `FakeChoirRemote`; `ChoirStore`
  (etkinlik, yanıt, `nextEvent`); `lib/choir/app/events_screen.dart` (liste,
  ayrıntı, düzenleme); koro paketine `events` (eski paketler okunur).
- **B2:** `home_shell.dart` `_ChoirEvent` satırı (7 gün içi en yakın etkinlik).
- **B3:** `ChoirStore.ladder` (yalnız cihaz), `reachStep`, `setReady`,
  `readyIn`; `practice_screen.dart` "Provaya hazırım" kartı; korist eser
  kartında en ileri basamak; şef özetinde parti başına hazır sayısı.
- **B4:** `koro_hub.dart` Laboratuvar başlığı.
- **B6:** `lib/application/research_log.dart`, iki yeni olay adı, Ayarlar
  satırı, "Verilerimi sil" kaydı da siler.
- **Sunucu:** `supabase/migrations/20261112120000_choir_event_kind.sql`,
  `20261112120100_choir_events.sql`; `supabase/tests/choir_events_test.sql`.
- **Değişmeyen:** B5 ve "pratik seviyesi" açıklaması zaten vardı.

### Kanıt

- `supabase test db` (yerel, Podman): 5 dosya, 110/110; yeni 24.
- `dart tool/quality_check.dart`: format 497/0, analyze temiz, testler geçti.
  `flutter test --no-pub`: 1697 geçti, 6 opt-in skip.
- Yeni testler: `test/choir/choir_events_test.dart` (23),
  `test/application/research_log_test.dart` (8),
  `test/trainer/strategy_batch_test.dart` (2).

### Sınırlar

- Uzak Supabase'e migration uygulanmadı; deploy yok. Gerçek cihaz, gerçek
  koro ve gerçek sunucuyla denenmedi.
- Push bildirimi, yoklama işaretleme, ICS dışa aktarma, etkinlik hatırlatması
  ve yönetici rolü yok. Şef yanıt vermez.
- "Hazırım" öz beyandır; hiçbir ölçüme bağlı değildir.
- Araştırma kaydı gönderilmez; D7/D30 hesaplanmaz.
- Maestro akışları ve `integration_test` bu turda koşulmadı; Egzersizler'de
  sıra değiştiği için `.maestro/10` ve `/11` akışları cihazda doğrulanmalı.
- Ses motoru, puanlama, eşik ve rubrik değişmedi. Commit/push yok; Agora
  değiştirilmedi.

### Ek — uzak migration (2026-11-12)

Kullanıcı onayıyla `supabase db push --linked`: `20261112120000_choir_event_kind`
ve `20261112120100_choir_events` uzak `vocalart-koro`ya uygulandı (önce
`--dry-run` yalnız bu ikisini gösterdi). Salt okunur doğrulama: migration
listesi 7/7 eşleşiyor; `event_rsvps` ve `ready_marks` var, ikisinde RLS açık;
`set_rsvp`, `set_ready` var; `item_kind` içinde 'event' var. Sınır: uzakta
pgTAP koşmadı, uygulamadan uzak sunucuya etkinlik akışı denenmedi; fonksiyon
deploy'u, config push ve sır değişikliği yapılmadı.

### Ek — simülatörde uzak sunucu denemesi (2026-11-12)

`flutter build ios --simulator --debug` (+ `SUPABASE_URL`/`SUPABASE_KEY`
dart-define), iPhone 17 Pro simülatörü; girişi kullanıcı yaptı. Kullanıcı
onayıyla Agora Voice korosunda (tek üye, Drive bağlı) şef yolu:

- Etkinlik ekleme: uzak `choir_items` içinde `kind='event'` satırı oluştu,
  19:00 yerel → `16:00Z`.
- Düzenleme (prova → konser): satırda `kind='concert'`.
- Ayrıntı ekranı: "In 2 days", yanıt özeti `0/0/0/0`.
- Bugün: `today_choir_event` satırı göründü, dokununca etkinlik açıldı.
- Silme: satır ve Bugün satırı gitti; uzakta `choir_items`, `event_rsvps`,
  `ready_marks` 0.

Denenmedi: korist yanıtı (`set_rsvp`) ve "hazırım" (`set_ready`) uzakta;
ikinci hesap, parti, Drive'da eser ve ödev ister. Bulgu: takvim satırı
`ChoirScreen` içinde, o da `open_online_work` ile yalnız Drive bağlıyken
açılıyor; Drive'sız koro takvimi kullanamıyor (düzeltilmedi). Simülatörde
donanım klavyesi TR düzeninde `i`/`@`/`.` bozuyor; Maestro `inputText`
doğru yazıyor. `STRAT02 Deneme` test korosu kullanıcı onayıyla uygulamadan silindi;
uzakta yalnız Agora Voice kaldı. Maestro 10/11 akışları koşulmadı.

## 2026-11-12 — HUM-05a2 yetkili öğrenci teslim zinciri

- `HumanReviewEducatorDelivery` raw `HumanReviewWrittenFeedback` yerine
  `HumanReviewAuthorizedFeedback` zorunlu alır; `feedback` yalnız bu zarftan
  read-only projection'dır.
- `specialtyLabel` serbest metni kaldırıldı; specialty qualification kaydından
  türetilir. Educator display adı bounded kalır ve gerçek kimlik kanıtı değildir.
- `HumanReviewClarificationThread.available` delivery nesnesinden delivery ve
  educator token'ını bağlar. `HumanReviewTaskSelection` yalnız aynı delivery'nin
  offered task kümesini kabul eder.
- Güncellenen 9 delivery testi; authorization/qualification/feedback ile
  hedefli 31 test geçti. Tam kalite kapısı format 497/0, analyze temiz,
  **1697 test geçti ve 6 opt-in test skip edildi**.
- Backend fetch/auth/RBAC/storage/audit, gerçek credential ve insan yazarlığı,
  push transport/izin, persistence ve pilot açık. API/ödeme/commit/push/deploy
  yok; Agora değiştirilmedi.

### Ek — takvim Drive şartından ayrıldı (2026-11-12)

`lib/choir/online/online_choir_screen.dart`: `open_online_events` satırı
("Provalar ve konserler") çalışma alanı satırının üstünde; `_openEvents`
koroyu eşitler ve `EventsScreen`'i açar, Drive durumuna bakmaz. Çalışma
alanındaki `choir_events` satırı yerinde. Test:
`online_work_screens_test.dart` Drive bağlanmadan takvimin açıldığını
doğrular. Kalite kapısı: format/analyze temiz, 1697 geçti, 6 opt-in skip.
Simülatör (uzak sunucu): Agora Voice'ta satır göründü ve takvim açıldı.
Sınır: Drive'sız koro uzak sunucuda denenmedi (yalnız widget testi);
sunucu tarafı değişmedi, yeni migration yok.

## 2026-11-12 — HUM-06a2 yetkili teslim bağlı operasyon/QA/itiraz

- `HumanReviewServiceCase.triage` request token'ını zorunlu alır. Delivery
  geçişi serbest educator token/zaman yerine `HumanReviewEducatorDelivery`
  alır; request, atanmış educator, delivery token ve deliveredAt eşleşmeden
  vaka teslim edilemez.
- `HumanReviewQualityCheck` ve `HumanReviewAppeal.open` aynı yetkili delivery
  nesnesini zorunlu alır. Başka request, educator veya delivery token'ıyla QA
  ya da itiraz kurulamaz; appeal delivery token'ını kalıcı değerinde taşır.
- Operasyon testleri 11'den 12'ye çıktı; delivery ve authorization
  regresyonlarıyla hedefli **28 test geçti**. Tam kalite kapısı format 497/0,
  analyze temiz, **1698 test geçti ve 6 opt-in test skip edildi**.
- Bu yalnız yerel immutable domain bağıdır. Auth/RBAC, storage revoke/delete,
  kalıcı workflow/audit/outbox, ledger/iade transaction'ı, hukuk politikası ve
  gerçek ilk-20 bağımsız eğitimci QA'sı açık. API/ödeme/commit/push/deploy yok;
  Agora kaynakları değiştirilmedi.

## 2026-11-12 — iOS IPA 1.0.24+24 (archive var, export bekliyor)

- `pubspec.yaml` 1.0.23+23 → 1.0.24+24; önceki IPA `build/ios/ipa-1.0.23+23/`.
  Kaynak: commit edilmemiş çalışma ağacı (son iyileştirmeler: koro etkinlikleri,
  eğitimci yorumu yetkisi, araştırma günlüğü, strateji partisi vb.).
- `dart tool/quality_check.dart` geçti (1697 test, 6 skip).
- `flutter build ipa --release --dart-define-from-file=<beta + SUPABASE_URL/KEY publishable>
  --export-options-plist=<manageAppVersionAndBuildNumber=false>`:
  `build/ios/archive/Runner.xcarchive` oluştu, 1.0.24 (24), Supabase ayarı gömülü.
- IPA export BAŞARISIZ: `exportArchive No Accounts` / `No signing certificate "iOS Distribution"`.
  Xcode'da Apple hesabı oturumu yok; anahtar zincirinde yalnız Apple Development sertifikası var.
  Çözüm kullanıcıda: Xcode > Settings > Accounts ile giriş, sonra export tekrar
  (ya da Organizer'dan archive'ı dağıtmak). Upload/TestFlight yapılmadı. Sürüm artışı commit'siz.
- Tekrar (kullanıcı Xcode girişi sonrası): `xcodebuild -exportArchive -allowProvisioningUpdates`
  hem ajan kabuğunda hem kullanıcının terminalinde aynı hatayı verdi (`No Accounts`).
  `xcode-select` tek Xcode'u gösteriyor. Komut satırı Xcode hesabını görmüyor; Organizer'dan dağıtım öneriliyor.

## 2026-11-12 — UX-GUIDE-01 rehber kuş (gök mavisi kanarya), ıslık ve köşe bildirimi

- Kullanıcı kararı: maskot gök mavisi kulaklıklı kanarya, ses ıslık; maskot
  uygulamanın köşesinde dursun, bildirim vereceği zaman çıksın.
- `lib/trainer/ui/motion.dart`: `GuideOrb`/`_OrbFace` kaldırıldı, yerine
  `GuideBird`/`_BirdPainter` (72 birimlik ızgarada kodla çizim; konuşurken gaga
  açılır). `GuideBubble`, hazır ekranı ve `FloatingNotes` kuşu kullanır.
- `lib/trainer/audio/ui_sounds.dart`: `UiTimbre {mallet, whistle}` ve
  `UiBlip.toMidi` (nota boyunca perde kayması). Islık tek saf ses, hafif
  vibrato, hızlı bırakma. `hello` ıslığa çevrildi; `whistle`, `peep` eklendi.
  Tüm sesler hâlâ sentez; kayıtlı/lisanslı ses yok.
- `lib/trainer/ui/guide_corner.dart` (yeni): `GuideNotice` + `GuideCorner`.
  Dinlenirken alt çubuğun arkasına yarı gizli; bildirimde zıplar, ıslık çalar,
  balon gösterir, 7 sn sonra çekilir. Balona/kuşa dokunmak kapatır; dinlenen
  kuşa dokunmak son satırı (yoksa "Buradayım…") yineler. Azaltılmış harekette
  animasyonsuz. Zamanlayıcı yerine AnimationController (bekleyen Timer yok).
- `lib/trainer/home/home_shell.dart`: kabuk gövdesi Stack; `_guideNotice`
  deterministik olarak store'dan okur: vadesi gelen tekrar kartı (bugün tekrar
  yapılmadıysa), yoksa korunacak seri (bugün çalışılmadıysa). Kimlik gün
  anahtarlıdır; aynı olgu oturumda bir kez duyurulur.
- Test: `test/trainer/guide_corner_test.dart` (4 yeni): ıslık tınısı ve perde
  kayması, bildirimsiz dinlenme + dokunma, seri bildirimi bir kez + otomatik
  çekilme + yineleme, sesler kapalıyken ıslıksız. `UiCue.named` üzerinden yeni
  cue'lar kısa/sessiz/klipsiz kapısından geçer.
- `dart tool/quality_check.dart`: format temiz, analyze temiz, **1702 test
  geçti, 6 opt-in skip**. Geçici bir widget testiyle ana ekranın bildirimli ve
  dinlenen hâli PNG olarak üretilip gözle kontrol edildi (test dosyası silindi).
- Sınırlar: cihazda dinlenmedi (ıslık yalnız deterministik render testinden
  geçti); VoiceOver/TalkBack denenmedi; kuş yalnız ana kabuk sekmelerinde var,
  itilen ekranlarda yok; küçük ekranlarda sağ alt içerikle çakışma ölçülmedi;
  kuşu gizleme ayarı yok; onboarding adım balonları sessiz bırakıldı (mevcut
  test kararı). Commit/push/deploy yok; Agora kaynakları değiştirilmedi.

### Ek — kuş her zaman görünmesin (2026-11-12)

- Kullanıcı düzeltmesi: "her zaman görünmesin". `GuideCorner` bildirim yokken
  hiçbir şey çizmez (`SizedBox.shrink`, dokunma alanı da yok); bildirimde alt
  çubuğun arkasından yükselir, 7 sn sonra ya da kuşa/balona dokununca çıkar.
  Dinlenen kuşa dokunup son satırı yineleme ve "Buradayım…" satırı kaldırıldı.
- Hata bulundu ve giderildi: gizli kuş controller'larını hiç kurmadığı için
  `late final` alanlar ilk kez `dispose()` içinde oluşuyor, "deactivated
  widget's ancestor" assertion'ı atıyordu; ikisi de `initState`'te kurulur.
- `guide_corner_test.dart` 5 teste çıktı (bildirimsiz ekranda kuş yok; bir kez
  çıkar/ıslık/çekilir; kuşa ve balona dokunma gönderir; sessizde ıslıksız).
  `dart tool/quality_check.dart`: **1703 test geçti, 6 opt-in skip**.

## 2026-11-12 — iOS IPA 1.0.25+25

- `pubspec.yaml` 1.0.24+24 → 1.0.25+25. 1.0.24 için IPA klasörü yok (export
  hesap hatasıyla kalmıştı); çakışma riskine karşı numara artırıldı. Kaynak:
  commit edilmemiş çalışma ağacı (UX-GUIDE-01 rehber kuş dahil).
- Derleme tanımları önceki derlemenin `ios/Flutter/Generated.xcconfig`
  `DART_DEFINES` değerinden alındı (beta kanal + SUPABASE_URL + publishable
  key); anahtar depoya yazılmadı.
- `flutter build ipa --release --dart-define-from-file=<…>
  --export-options-plist=build/ios/ExportOptions-1.0.25.plist` exit 0. Bu kez
  export hesap hatası vermedi.
- `build/ios/ipa/Vocalart.ipa` 36730172 byte, SHA-256
  `0264d886b6a229f2d79fac2e09f0e307c38015cfef2b39879f7ba7bb749e18ec`.
  `verify_ios_ipa.py`: passed — 1.0.25 (25), Apple Distribution L3Z9U2B39K,
  12 privacy manifest, profil 2027-09-25'e kadar.
- Flutter uyarısı: launch image hâlâ varsayılan yer tutucu.
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı. Sürüm artışı
  commit'siz.
- Yükleme denemesi (kullanıcı onayıyla): `xcrun altool --validate-app` yalnız API anahtarıyla
  çalışmadı; anahtar Issuer ID istiyor ve depoda/kayıtlarda yok. Hiçbir şey yüklenmedi.
  Kullanıcıdan Issuer ID bekleniyor ya da Transporter ile elle yükleme.

## 2026-11-12 — GOAL-MULTI-01 çoklu hedef, gün payı ağırlığı

- Kullanıcı kararı: hedef adımı çoklu seçim olsun, ağırlık seçime göre verilsin.
- `lib/trainer/home/daily_route.dart`: `goalsFrom` (sıralı `answers['goals']`,
  yoksa eski tek `goal`; bilinmeyen/tekrarlı id düşer), `writeGoals` (`goals`,
  ana hedef için `goal`, sayım başlangıcı `goalsDay`), `goalCycle` (ağırlık
  n…1, smooth weighted round-robin), `goalOfDay`. `routeFor(..., today:)`
  günün hedefiyle `DailyRoute.plan` çağırır; `DailyRoute.goals` tüm seçimi taşır.
  Tek hedefte davranış aynen korunur.
- `trainer_store.dart`: `route` bugünün tarihini verir. `home_shell.dart`
  `focusTrainer`: önce günün hedefinin parkuru, bitmişse diğer seçili hedefler.
- `onboarding_flow.dart`: hedef kartları çoklu; seçilenlerde "Ana"/2/3 rozeti,
  dokununca ekler ya da çıkarır (çıkınca sıradaki ana olur), hiç seçim yokken
  Devam kapalı. Erişilebilirlik: checked + "Ana hedef"/"N. hedef" ipucu.
  Hazır ekranı tüm hedefleri sırayla listeler.
- `settings_tab.dart`: hedef seçici çoklu sayfa + "Tamam"; son hedef
  kaldırılamaz; değer "Ana hedef +N" olarak görünür.
- Test: `goal_onboarding_test.dart` 4 yeni (döngü/ağırlık sayımı, eski kayıt
  okuma, gün gün rota, onboarding çoklu seçim) + 2 güncellenen (geri dönüşte
  semantik, Ayarlar). `dart tool/quality_check.dart`: **1707 test geçti, 6
  opt-in skip**. Hedef ekranı geçici widget testiyle PNG'ye alınıp gözle
  kontrol edildi (dosya silindi).
- Sınırlar: gün payı kuralı taslak ürün kuralı, eğitimci onaylı değil; rubrik,
  tolerans ve puanlama değişmedi. Bugün kartında günün hedefi yazmıyor. Sıra
  sürüklemeyle değiştirilemiyor. 1.0.25+25 IPA bu değişiklikten önce üretildi.
  Cihazda denenmedi; commit/push/deploy yok.

## 2026-11-12 — iOS IPA 1.0.26+26

- `pubspec.yaml` 1.0.25+25 → 1.0.26+26; önceki IPA `build/ios/ipa-1.0.25+25/`
  (yüklenmedi). Kaynak: commit edilmemiş çalışma ağacı (UX-GUIDE-01 rehber kuş
  ve GOAL-MULTI-01 çoklu hedef dahil). Derlemeden önce
  `dart tool/quality_check.dart` geçti (1707 test, 6 skip).
- `flutter build ipa --release --dart-define-from-file=<beta + SUPABASE_URL/KEY
  publishable> --export-options-plist=build/ios/ExportOptions-1.0.26.plist`
  exit 0.
- `build/ios/ipa/Vocalart.ipa` 36740182 byte, SHA-256
  `e17949766dad685ac50577c60a359a2cb2617a9f06544139b336b894eb72141c`.
  `verify_ios_ipa.py`: passed — 1.0.26 (26), Apple Distribution L3Z9U2B39K.
- Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı (kullanıcı
  Transporter ile yükleyecek). Sürüm artışı commit'siz.

## 2026-11-14 — HUM-03a2 taslak–hak–triage bağı

- Yeni `human_review_request_binding.dart`: `HumanReviewBoundRequest`, yerel
  tam draft'ı ledger'ın ürettiği reservation ile exact request/goal/recording
  kapsamında bağlar. Eksik onay, 30–120 sn hipotezi dışındaki kayıt, draft'tan
  eski reservation ve restored credit fail-closed.
- `HumanReviewCreditReservation` constructor ve state-copy artık library-private;
  dış kod consumed reservation üretemez. Reserve/consume/restore davranışı
  değişmedi.
- `HumanReviewServiceCase.triage`, serbest request token yerine bound request
  alır; consumed credit ve consumption sonrası vaka zamanı zorunludur. Vaka
  request token ve goal'ü bağdan türetir.
- 5 yeni request-binding testi, 13 operasyon testi ve draft/ledger
  regresyonlarıyla hedefli **31 test geçti**. Tam kalite kapısı format 501/0,
  analyze temiz, **1713 test geçti ve 6 opt-in test skip edildi**.
- Gerçek auth/entitlement, kayıt upload/storage, atomik kalıcı transaction,
  ödeme, kapasite ve backend kabulü açık. API/ödeme/commit/push/deploy yok;
  Agora kaynakları değiştirilmedi.

## 2026-11-14 — HUM-06a3 başvuru hedefi sürekliliği

- `HumanReviewServiceCase.deliver`, bound request taslağından taşınan vaka
  hedefi ile `HumanReviewEducatorDelivery.authorization.goal` birebir
  eşleşmeden teslimi reddeder. Request ve educator token eşleşmesi tek başına
  yeterli değildir.
- `HumanReviewQualityCheck` ve `HumanReviewAppeal.open` hedef eşleşmesini
  yeniden doğrular. Böylece aynı request/educator/delivery/zaman alanlarıyla
  farklı hedefte yetkilendirilmiş bir delivery nesnesi QA veya itiraz sınırında
  yer değiştiremez.
- Operasyon test yardımcıları dört hedefe uygun qualification üretir;
  voice/conservatoryEar karşıtları teslim, QA ve itirazda fail-closed çalışır.
  Operations/request-binding/authorization/delivery hedefli **33 test geçti**.
  Tam kalite kapısı format 501/0, analyze temiz, **1713 test geçti ve 6 opt-in
  test skip edildi**.
- Bu yerel enum ve nesne bağı gerçek identity/credential, insan yazarlığı,
  backend persistence, bağımsız eğitimci QA'sı veya pedagojik uygunluk kanıtı
  değildir. API/ödeme/upload/commit/push/deploy yok; Agora değiştirilmedi.

## 2026-11-14 — HUM-06a4 vaka–atama sürekliliği

- `HumanReviewServiceCase.assign/reassign` artık serbest educator + transition
  zamanı yerine `HumanReviewAssignment` alır. Vaka exact assignment id,
  qualification token, assignedAt, accessUntil ve revokedAt snapshot'ını
  saklar; request uyuşmazlığı veya etkin erişim penceresi olmayan atama
  fail-closed olur.
- Review accessUntil/revokedAt dışında başlayamaz. İlk deadline, uzatma ve
  yeniden atama deadline'ı assignment erişimini aşamaz. Rerecord, withdrawal
  ve cancel educator ile birlikte bütün assignment bağını temizler.
- Delivery, bağımsız QA ve itiraz; request/educator/hedef/delivery alanlarına
  ek olarak exact assignment alanlarını yeniden doğrular. Aynı educator ve
  request'e ait farklı assignment id veya erişim penceresi zincire giremez.
- 14 operasyon testi; request-binding/authorization/delivery regresyonlarıyla
  hedefli **34 test geçti**. Tam kalite kapısı format 501/0, analyze temiz,
  **1714 test geçti ve 6 opt-in test skip edildi**.
- Bu immutable local snapshot gerçek assignment, revocation propagation,
  auth/RBAC, credential, storage/audit veya insan yazarlığı kanıtı değildir.
  API/ödeme/upload/commit/push/deploy yok; Agora kaynakları değiştirilmedi.

## 2026-11-14 — HUM-06a5 kayıt–atama sürekliliği

- `HumanReviewServiceCase.triage`, bound request'ten exact kayıt token'ını
  saklar. `submitRerecord` yalnız revision artırmaz; yeni doğrulanmış token'ı
  vakaya yazar ve eski assignment snapshot'ını taşımadan triage'a döner.
- `HumanReviewAssignment` kayıt token'ını zorunlu taşır. İlk atama ve yeniden
  atama vaka kaydıyla eşleşmezse reddedilir; snapshot assignment kayıt
  token'ını da içerir.
- Delivery, bağımsız QA ve itiraz exact assignment denetiminde hem güncel vaka
  kaydını hem assignment kayıt snapshot'ını doğrular. Eski kayıtla hazırlanmış
  yorum yeni revizyona, paralel kayıt nesnesi de mevcut teslim zincirine
  giremez.
- Feedback, qualification, authorization, delivery, request-binding ve
  operations hedefli **50 test geçti**. Yanlış/eski kayıt için atama, teslim,
  QA ve appeal adversarial denetimleri eklendi.
- Depo kapısında format **523/0** ve static analysis temiz geçti. Tam Flutter
  turu aynı çalışma ağacında başlayan ikinci bir kalite süreciyle eşzamanlı
  kalıp 1349 test + 6 opt-in skip sonrasında ilerlemedi; yalnız bu turun
  süreci sonlandırıldı. Bu nedenle bu paket için yeni bir tam-suite başarı
  sayısı beyan edilmedi; hedefli 50 test tam-suite yerine sayılmadı.
- Bu yerel opaque token content hash, gerçek audio object/version, upload,
  private playback auth, storage revoke/delete, insan yazarlığı veya eğitimci
  pilotu kanıtı değildir. API/ödeme/upload/commit/push/deploy yok; Agora
  kaynakları değiştirilmedi.

**2026-11-15 DESIGN-15 (Figma Vocalart Mobil UI kiti, file uNqyclQ9yDhYSVBeUIjkle):** `TC` renkleri kit'ten alındı (bg #F9F8F5, ink #211C32, purple #7151D7, dark #35205E, lime #D9F776, line #E8E4ED, lav #EEE8FC, green #3D714E, muted #736D80, white kart). Gövde yazı tipi Manrope'dan Inter'e geçti (`kit.dart` tema ve buton stilleri). Başlık fontu DM Serif Display paketlenmedi (yerelde yok; TTF bekleniyor). Ekran eşlemesi ve kapsam kararları (lig/sıralama, festival, üyeler, premium) kullanıcı onayı bekliyor. Doğrulama: `dart format` temiz, `flutter analyze` kit.dart temiz, `flutter test test/trainer` 403 geçti; ekran görsel karşılaştırması ve tüm test seti yapılmadı.

**2026-11-15 DESIGN-15b:** DM Serif Display Regular (OFL, google/fonts) `assets/fonts/DMSerifDisplay-Regular.ttf` + `OFL-DMSerifDisplay.txt` eklendi; `pubspec.yaml` ailesi `DMSerifDisplay`. `TT.h1` sayfa başlıkları bu fontu kullanıyor. `flutter test test/trainer` 403 geçti. Kart başlıkları (`TT.display`) ve ekran düzeni henüz levhaya göre değişmedi.

**2026-11-15 DESIGN-15c (Figma Vocalart, Bugün + ortak bileşenler):** `BigButton` 56 dp/r18, düz lime; mor birincil r19 + yumuşak mor gölge; sert "ledge" kalktı. `AppCard` düz beyaz, r18; `HeroCard` r28 + 105° #35205E→#4D317B gradyan; `TT.display` DM Serif Display (hero/eser başlıkları), `TT.h1` Inter SemiBold 30 (sayfa başlıkları). Bugün: mod anahtarı ayrı hap (aktif mor, pasif beyaz), başlık tam genişlik, üst renk geçişi, adım kutuları 36 dp pastel, "Çalışmaya başla" mor birincil olarak kartın dışında, alt gezinme pil'siz mor seçili. Karşılama başlığı DM Serif Display. Alt başlık Bugün'de `muted` yerine `body` (lavanta zeminde 4,3:1 < 4,5:1 denetim kuralı). Doğrulama: format/analyze temiz, tam `flutter test` 1759 geçti (6 atlandı); `choir_screens_test` kaydırmayla güncellendi (56 dp buton). Ekran turu 09/01 Figma ile görsel karşılaştırıldı; diğer 97 kare karşılaştırılmadı. Lig/sıralama, festival, üyeler, Premium atlandı (kullanıcı kararı bekliyor).

**2026-11-15 DESIGN-15d (Figma Egzersizler 35-37, Gelişim 27-29):** Egzersizler: arama düz beyaz r18, filtre çipleri dikdörtgen r16 (seçili mor), "Ses aralığını ölç" kartı lavanta + mor çerçeve + sağda beyaz mikrofon kutusu, egzersiz ızgarası tek sütun pastel satırlara (sağda beyaz ikon kutusu; ilerleme çubuğu kalktı, ders sayısı alt satırda). `TT.crumb` mor. Gelişim: seviye kartında turuncu halka yok, soru/aktif gün/seri sayıları kartın altında mor tek satır; rozetler beyaz kart yerine başlık + tam genişlik satırlar (kazanıldı: lavanta + mor çerçeve); "Dinleme çalışmaları" pastel satırlar (yüzde + tekrar tek satırda, ilerleme çubuğu kalktı). `badges_test` yeni satır metnine göre güncellendi. Doğrulama: format/analyze temiz, tam test geçti; ekran turu 44-45, 35-37 Figma ile görsel karşılaştırıldı. Figma 28/29'daki ayrıntılı "devam" kareleri (kalan rozet listesi) tek tek karşılaştırılmadı.

**2026-11-15 DESIGN-15e (Figma ders akışı 11-25):** `BigButton` rengi artık bağlama göre: koyu `HeroCard` içinde lime, diğer yerde mor birincil (Figma: "Derse başla" lime, "İleri/Tamam/Başlat" mor); Karşılama'daki "Başlayalım" açıkça lime. Beceri yolu (`skill_screen.dart`): dolambaçlı yol + kesik iz kalktı, her ders tam genişlik satır (şimdiki: lavanta + mor çerçeve + "Şimdi başla"; tamam: yeşil tik + yıldızlar; kilitli: "Önceki dersi tamamla"; ara durak/final: bayrak/kupa "Açık"); hero'dan simge kutusu ve "Serbest çalışma" bağlantısı çıktı, serbest çalışma altta sabit lavanta `SoftButton`; "Basamak N" başlığı çizgisiz. Sınav sorusu (`quiz_view.dart`) DM Serif sol başlık. Serbest çalışma çipleri lavanta dikdörtgen. `path_celebration_test` "BAŞLA" yerine "Şimdi başla" bekliyor (`pathX` testi için korundu). Doğrulama: format/analyze temiz, tam test geçti, ekran turu 11, 15-16, 25-27 Figma ile karşılaştırıldı. Not: Figma'daki "Ders · dinle/söyle" kareleri (16-20) beceri yolu ekranının kaydırılmış halleri; gerçek ders içi dinle/söyle ekranları (lesson_flow, pitch_sing_card) Figma'da yok, dokunulmadı. Nefes ve oturum sonu yalnız buton/renk mirası aldı; Figma'daki serif "7 / 8" ve eşmerkezli nefes halkaları uygulanmadı (mevcut halka/parçacık animasyonu korundu).

**2026-11-15 DESIGN-15f (Figma Onboarding 02-08, Ayarlar 31-33):** Onboarding soru başlıkları DM Serif Display 32 (`onboarding_flow.dart`); butonlar önceki adımdan mor. Ayarlar satır okları sağda 28 dp lavanta kutuda mor chevron. Uygulanmadı (bilinçli): Figma'daki üç alt sayfalı Ayarlar yapısı (Sesin ve hedefin / Tercihler / Gizlilik) — uygulamada tek uzun sayfa ve satır içi değerler/anahtarlar korundu; Figma'da kaldırılmış rehber kuş konuşma balonu ve çoklu seçim kutuları korundu (işlev); "Planın kuruldu" hero kartı ve açıklama satırları yeniden düzenlenmedi. Üyelik (34) atlandı (karar bekliyor). Doğrulama: format/analyze temiz, tam test geçti; ekran turu 04 ve 35 Figma ile karşılaştırıldı.

**2026-11-15 DESIGN-15g (Figma Koro 58-88):** Koro ekranları çoğunlukla ortak bileşenlerden (buton, kart, hero, başlık fontları) uyum kazandı; ek olarak: açık zeminde "Kaydı başlat" (take_start, piece_record) mor birincil (koyu kayıt ekranında ve şef karar sayfasında "Kabul et" lime kaldı), kablolu kulaklık bandı yumuşak yeşil + yeşil metin. Koro ekran turu 04-06, 08, 11, 13, 20 Figma ile karşılaştırıldı. Uygulanmadı: ödev hero'sundaki lime "Ödevi aç"ın kartın dışına mor birincil olarak alınması, "Tek telefon yeter." hero başlığının serif yapılması, ikincil (beyaz) butonların lavanta doldurulması (lavanta zeminde görünmez olurdu), kayıt ekranındaki dalga formu/lime disk farkı (Figma düz dalga; uygulamada çalışan disk korunur). Atlandı (karar bekliyor): Üyeler (86-87), Ses aralığı sıralaması/rozetleri (89-92), Haftalık koro ligi (93-94), Festivaller (95-99); bu ekranlar kodda ayrıca var, değiştirilmedi. Doğrulama: format/analyze temiz, tam test geçti.

**2026-11-15 DESIGN-15h (Figma Premium/Üyeler/Sıralama/Lig/Festival, yalnız görsel):** `OptionChip` seçili mor, yuvarlak dikdörtgen r16 (tik korundu); `Segmented` seçilmeyende çerçeve yok, 48 dp; `ChoirRow` düz satır köşe 18; Üyelik'te plan adı DM Serif. İşlev ve metin değişmedi. Uygulanmadı: Üyeler pastel satırlar, Lig "27 / 40" hero kartı, sıralama satırında serif sıra numarası/sağ skor. Ekran görüntüsü karşılaştırması bu değişiklikler sonrası yapılmadı.

**2026-11-15 DESIGN-15i:** Lig haftalık hedef kartı koyu `HeroCard` (lime serif "27 / 40", lime ilerleme çubuğu); `league_test` kaydırmayla güncellendi. Tam test geçti, ekran turu 37 Figma 93 ile karşılaştırıldı. Hâlâ uygulanmadı: Üyeler pastel satırlar, sıralama satırında serif sıra/sağ skor, lig parti satırlarında chevron kutusu.

**2026-11-15 DESIGN-15j:** `ChoirRow` yeni `tint` parametresi (pastel satır, ikon kutusuz): Üyeler/Koristler listesi #E3E6FA; düz `ChoirRow` okları 28 dp lavanta kutuda mor chevron (lig parti satırları dahil). Tam test geçti; ekran turu 29 Figma 86 ile karşılaştırıldı. Bilerek uygulanmadı: sıralama satırında serif sıra/sağ skor (başlık "1. Ece" metnine bağlı testler var, metin değişmez kuralı), ödev hero'sunda "Ödevi aç"ın kart dışına alınması, beyaz ikincil butonların lavanta yapılması.

**2026-11-15 DESIGN-15k tasarım sonrası ekran denetimi (kod + test):** İki ekran turu (kişisel 79, koro 45 kare) güncel kodla üretildi ve her kare tek tek gözle incelendi. Giderilenler: (1) Ayarlar satırlarında değer metni gevşek flex olduğu için başlık sıkışıyor ("Çalışma aralığım", "Premium ve Plus", "Araştırma ölçümü" iki satıra kırılıyordu) ve ok kutusu sağ kenara yaslanmıyordu; değer artık 150 dp ile sınırlı, ok sağda hizalı. (2) `OptionChip` seçilmemiş hâli beyaz kart üstünde görünmüyordu (şef "Bu ana geri bildirim ekle" sayfası); ince çerçeve eklendi. (3) Ses aralığı sıralaması ve Festivaller filtre çipleri eski hap/patlıcan stilindeydi; tema `chipTheme` yeni mor r16 stile alındı. (4) Material `Switch` seçili rengi yeşildi (Lig, festival hatırlatması, metronom), Ayarlar'daki mor anahtarla aynı oldu. (5) Festival kartında "Resmî sayfayı aç" soluk metin bağlantısıydı; lavanta `SoftButton` oldu. (6) Beceri istatistiğinde etiket sütunu dardı ("Dominant 7'li" çubuğa değiyor, "Yarım eksik 7'li" kırılıyordu); 96 → 124 dp. (7) Kayıt hazırlığı hero başlığı "Tek telefon yeter." diğer hero başlıkları gibi DM Serif. (8) Kişisel ekran turu bayattı: tanıtım üç slayt olduğu ve sekme dokunuşu sayfayı kaydırdığı için ders içi ekranlar ve Ayarlar seçim sayfaları hiç yakalanmıyordu (10 adım atlanıyordu); tur onarıldı, 0 atlanan adım, bu kareler de incelendi. Doğrulama: `dart tool/quality_check.dart` format/analyze temiz, **1759 test geçti, 6 opt-in atlandı**; düzeltilen ekranlar yeniden üretilen tur karelerinde görüldü. Sınırlar: denetim test ortamı karelerinde yapıldı (♭/♯ kutu görünümü test fontu kaynaklı, bilinen); simülatör/gerçek cihaz, karanlık mod, büyük yazı ve İngilizce düzen bu turda bakılmadı; Figma kareleriyle yeniden piksel karşılaştırması yapılmadı. Bilerek dokunulmadı: Kaynaklar arama kutusunun çerçevesiz oluşu, "Planın kuruldu" ve ders tanıtım başlıklarının sans kalması, Lig hero'sunda "27 / 40 gün" tekrarı, sıralama satırında serif sıra/sağ skor (önceki karar). Commit/push/deploy yok.

**2026-11-15 DESIGN-15l denetimde ertelenen üç görsel fark (kod + test):** Kullanıcı isteğiyle DESIGN-15k'da bilerek bırakılanlar giderildi. (1) Kaynaklar arama kutusu diğer koro alanları gibi ince çerçeveli (çerçevesiz geçersiz kılma kaldırıldı). (2) Yeni `TT.serifTitle` (DM Serif 30): onboarding sonucu "Planın kuruldu" ve ders akışı başlıkları (tanıtım slaytı, ders özeti, dinle, söyle; `lesson_flow.dart` 5 başlık) sınav sorusu ve onboarding sorularıyla aynı serif. (3) Lig hedef kartında büyük "27 / 40"ın altındaki "27 / 40 gün" tekrarı kaldırıldı; kullanılmayan `leagueProgress` metni silindi, `league_test` büyük sayıyı bekliyor. Doğrulama: `dart tool/quality_check.dart` format/analyze temiz, **1759 test geçti, 6 opt-in atlandı**; ekran turu yeniden üretildi (0 atlanan adım) ve değişen 7 kare gözle görüldü. Sınırlar DESIGN-15k ile aynı: simülatör/gerçek cihaz, karanlık mod, büyük yazı, İngilizce düzen bakılmadı. Hâlâ dokunulmadı: sıralama satırında serif sıra/sağ skor (başlık metnine bağlı testler). Push/deploy yok.

**2026-11-15 DESIGN-15m sıralama satırı (kod + test):** Kullanıcı isteğiyle Ses aralığı sıralaması satırı Figma 89'a göre düzenlendi: solda DM Serif sıra numarası (birinci mor), ortada ad ve parti · aralık · yarım ses, sağda serif eşleşme puanı ve altında "Eşleşme" etiketi. `ChoirRow` yeni `leading` parametresi aldı; başlık artık "1. Ece" değil yalnız ad, puan alt satırdan sağa taşındı; kullanılmayan `rangeScoreLabel` silindi. `range_board_test` sıra numarasını satır içinde ayrı metin olarak bekliyor. Doğrulama: `dart tool/quality_check.dart` format/analyze temiz, **1759 test geçti, 6 opt-in atlandı**; koro ekran turu 33, 35, 36 gözle görüldü. Sınır: sağdaki değer her sıralamada eşleşme puanıdır; "Genişlik / En tiz / En pes" sıralamasında sıralama ölçütü alt satırda kalır. Simülatör/gerçek cihaz, karanlık mod, büyük yazı, İngilizce düzen bakılmadı. Push/deploy yok.

**2026-11-15 DESIGN-15n sıralama satırında sağdaki değer seçili sıralamayı izler (kod + test):** Ses aralığı sıralamasında sağdaki serif değer ve altındaki etiket artık seçili sıralamaya göre değişir: Eşleşme → puan, Genişlik → yarım ses sayısı, En tiz → en tiz nota, En pes → en pes nota. Sağda gösterilen bilgi alt satırdan çıkar; eşleşme dışı sıralamalarda "Eşleşme N" alt satıra geri gelir (`rangeScoreLabel` geri eklendi). `range_board_test` sağdaki değeri iki sıralamada doğruluyor. Doğrulama: `dart tool/quality_check.dart` format/analyze temiz, **1759 test geçti, 6 opt-in atlandı**; koro turu 33 ve 35 gözle görüldü. Sınırlar DESIGN-15k ile aynı (cihaz, karanlık mod, büyük yazı, İngilizce bakılmadı).

**2026-11-15 iOS IPA 1.0.27+27:** `pubspec.yaml` 1.0.26+26 → 1.0.27+27; önceki IPA `build/ios/ipa-1.0.26+26/`. Kaynak: `ios-kalite-denetimi` dalı (DESIGN-15k–15n dahil). Derlemeden önce `dart tool/quality_check.dart` geçti (1759 test, 6 skip). `flutter build ipa --release --dart-define-from-file=<beta + SUPABASE_URL/KEY publishable> --export-options-plist=build/ios/ExportOptions-1.0.27.plist` exit 0; tanım dosyası geçiciydi ve derlemeden sonra silindi. `build/ios/ipa/Vocalart.ipa` 36907187 byte, SHA-256 `c9b149ddac99711692d6f47ddefc5c565233b5f76bc749524b5009f3e6bf1614`. `verify_ios_ipa.py`: geçti — 1.0.27 (27), imza doğrulandı, ekip L3Z9U2B39K. Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı.
## 2026-11-15 — HUM-06a6 strict vaka snapshot/restore sınırı

- Yeni `human_review_case_codec.dart`: schema v1, sabit kind/exact key seti,
  16 KiB UTF-8 bütçesi, strict scalar/enum/UTC ve generic-redacted parse hatası.
- `HumanReviewServiceCase.restore`, snapshot'ı private state'e doğrudan kabul
  etmez; token/revision/kronoloji, status'a göre assignment completeness,
  assignment-recording continuity, access içi deadline, terminal reason ve
  delivery evidence invariant'larını yeniden doğrular.
- Triage/assigned exact round-trip, rerecord yeni token + temiz assignment,
  schema/kind/unknown/type, eksik/paralel assignment, eski tarih, terminal
  reason, izinsiz delivery, UTC offset, malformed/oversize redaction ve kapalı
  gateway kapsandı. Codec 7 + operasyon 14 = hedefli **21 test geçti**.
- Tam kalite kapısı: format **525/0**, static analysis temiz, **1766 test
  geçti ve 6 opt-in test atlandı**. Kod testi cihaz/insan/pilot kanıtı değildir.
- Codec şifreleme, imza/content hash, gerçek persistence, auth/RBAC, private
  playback, audit/outbox, storage revoke/delete veya insan yazarlığı kanıtı
  değildir. Ağ/upload/ödeme/commit/push/deploy yok; Agora değiştirilmedi.

## 2026-11-15 — HUM-06a7 teslim erişim sürekliliği

- `HumanReviewServiceCase.deliver`, exact assignment eşleşmesinden sonra teslim
  anının assignment başlangıcından önce olmadığını, `accessUntil` değerinden
  önce ve varsa `revokedAt` değerinden önce kaldığını yeniden doğrular.
- `HumanReviewServiceCase.restore`, delivered snapshot için aynı erişim
  invariant'ını uygular; erişim sonrası üretilmiş kalıcı durum fail-closed.
- Erişim sonu ve iptal sonrası teslim ile erişim dışı delivered snapshot
  regresyonları eklendi. Hedefli operasyon+codec **23 test geçti**.
- Tam `dart tool/quality_check.dart`: format **528/0**, analyze temiz,
  **1772 test geçti ve 6 opt-in test atlandı**. Kod testi gerçek cihaz,
  eğitimci, teslim, revocation propagation veya pilot kanıtı değildir.
- Ağ/upload/ödeme/commit/push/deploy yok; Agora kaynakları değiştirilmedi.

## 2026-11-15 — HUM-06a8 revision/idempotency kontrollü yerel vaka store'u

- Yeni `human_review_case_store.dart`: bounded `LocalHumanReviewCaseSnapshotStore`,
  store-local monoton revision ve `expectedRevision` compare-and-swap sınırı.
- Exact idempotency replay ilk sonucu döndürür ve latest state'i değiştirmez;
  farklı payload/vaka için anahtar tekrarı reddedilir. Aynı payload fresh
  anahtarla revision artırmayan semantic no-op'tur.
- Vaka/request/createdAt/goal/QA kimliği immutable; değişen payload ileri
  transition zamanı ve gerilemeyen recording revision ister. Case/command
  kapasitesi eviction yapmadan fail-closed; replay kapasite doluyken de çalışır.
- **8 yeni store testi**; codec+operasyonla hedefli **31 test geçti**. Tam
  `dart tool/quality_check.dart`: format **537/0**, analyze temiz, **1795 test
  geçti ve 6 opt-in test atlandı**.
- Bu adapter durable/encrypted/multi-process safe/authenticated değildir; gerçek
  backend transaction, audit/outbox, backup/migration ve RBAC açık HUM-06b
  kapısıdır. Ağ/upload/ödeme/commit/push/deploy yok; Agora değiştirilmedi.

## 2026-11-15 — HUM-06a9 yerel vaka geçiş sürekliliği

- Store'a ilk snapshot yalnız başlangıç triage'ı, recording revision 1 ve vaka
  creation zamanıyla eşleşen transition zamanı olduğunda kabul edilir.
- Sonraki snapshot status'u yalnız domain operasyonlarının izin verdiği tek
  adımı izleyebilir. Terminal delivered/access-withdrawn/cancelled vakalar
  yeniden açılamaz; ara assigned/reviewing gibi durumlar atlanamaz.
- Recording token/revision yalnız requested-rerecord → triage akışında ve
  revision tam bir artarak değişebilir. Active assignment/reviewing içindeki
  meşru same-state deadline güncellemesi korunur.
- **5 yeni test** ile store **13**, human-review hedefli **36** test geçti.
  Tam `dart tool/quality_check.dart`: format **537/0**, analyze temiz, **1800
  test geçti ve 6 opt-in test atlandı**.
- Bu local continuity authenticated event/audit history, backend revocation,
  gerçek eğitimci işlemi veya kalıcı transaction değildir. Ağ/upload/ödeme/
  commit/push/deploy yok; Agora değiştirilmedi.
## 2026-11-15 — TEACH-01a izinli özel sınıf domain sınırı

- Yeni `lib/domain/teaching/classroom_contract.dart`, opaque üyelik token'ını
  exact class/educator/learner, consent sürümü ve UTC erişim penceresine bağlar;
  revoke terminaldir ve görev görünürlüğünü hemen kapatır.
- `PrivateClassAssignment` yalnız aktif exact bağlantıda tek öğrenci ve mevcut
  egzersiz ID'si taşır. Due date erişim dışına çıkamaz; ses, puan, teşhis,
  serbest metin veya sınıf listesi yoktur.
- `ClassWeeklyReportSnapshot`, mevcut yerel haftalık aktivite raporundan yalnız
  bounded sayımlar, karşılaştırma ve egzersiz ID/tur sayısını immutable kopyalar;
  öğrenciye görünen başlık, attempt, score, hata ve timestamp paylaşılmaz.
- `UnavailableClassroomGateway`, authenticated hesap/RBAC/consent audit ve
  backend kurulana kadar görev/rapor yayınını fail-closed tutar.
- **8 yeni sözleşme + 5 haftalık rapor regresyonu = 13 hedefli test geçti**.
  Tam `dart tool/quality_check.dart`: format **540/0**, analyze temiz, **1810
  test geçti ve 6 opt-in test atlandı**. Gerçek öğretmen/öğrenci, panel,
  bildirim, ağ, upload, ödeme, commit, push veya deploy yok; Agora
  değiştirilmedi.

## 2026-11-16 — TEACH-01a2 strict sınıf sözleşmesi codec'i

- Yeni `classroom_contract_codec.dart`, private assignment ve küçültülmüş
  weekly report'u üyelik/consent/revocation snapshot'ıyla strict şema v1 olarak
  round-trip eder; farklı üyeliğe bağlı payload encode edilmez.
- Exact root/nested alanlar, UTC zamanlar, enum/token/count doğrulaması ve 24
  KiB bütçe var. Decode domain factory'lerini yeniden çalıştırır; assignment
  veya report'tan önceki revoke, duplicate aktivite ve erişim dışı zaman
  fail-closed olur. Bilinmeyen şema implicit migrate edilmez.
- Codec başlık, free text, score, hata, attempt, bireysel timestamp veya ham
  ses taşımaz. Parse hatası özel token'ı mesajına yansıtmaz.
- **9 yeni codec + 13 sözleşme/haftalık rapor regresyonu = 22 hedefli test
  geçti**. Tam `dart tool/quality_check.dart`: format **544/0**, analyze temiz,
  **1827 test geçti ve 7 opt-in test atlandı**. Bu auth,
  encryption/signature, trusted storage, backend publication veya gerçek
  öğretmen teslimi değildir. Ağ/upload/ödeme/commit/push/deploy yok; Agora
  değiştirilmedi.

## 2026-11-16 — TEACH-01a3 bounded yerel sınıf taslak store'u

- Yeni `classroom_draft_store.dart`, assignment/report codec payload'larını
  bounded bellekte tutar. Exact idempotency replay no-op; key/payload/kind veya
  immutable draft token conflict fail-closed; kapasite dolunca eviction yok.
- Read raw payload açmaz; güncel exact membership ve UTC zamanı ister. Revoke,
  expiry veya foreign membership draft görünürlüğünü kapatır. Clear yalnız
  membership token'ına değil class/educator/learner/consent/access dahil exact
  kimliğe bağlıdır; draft ve command state'ini birlikte kaldırır.
- **10 yeni store + 17 contract/codec regresyonu = 27 hedefli test geçti**;
  tam `dart tool/quality_check.dart`: format **546/0**, analyze temiz, **1837
  test geçti ve 7 opt-in test atlandı**. Adapter in-memory'dir; durable/
  encrypted/authenticated storage, publication outbox, backend teslimi veya
  gerçek erişim iptali değildir. Ağ/upload/ödeme/commit/push/deploy yok;
  Agora değiştirilmedi.

## 2026-11-16 — SOC-01a opt-in exact cohort karşılaştırma sınırı

- Yeni `social/peer_comparison.dart`, explicit opt-in consent ve güvenli alias
  ile result'tan session/target/measurement/error/time/raw-audio taşımayan,
  integer basis-point skorlu contribution üretir.
- Cohort exercise/skill/mode/difficulty/content/scoring/source/analyzer exact.
  Invalid/unmeasured, mock/synthetic/unverified ve `Skill.range` fail-closed.
- Board minimum 10 distinct participant+alias altındayken entry açmaz; üstünde
  deterministic score/alias sırası ve tie rank üretir. Duplicate/mixed cohort
  reddedilir; gateway gerçek backend yokken kapalıdır.
- **10 yeni + 13 result/cohort regresyonu = 23 hedefli test geçti**; analyze
  temiz. Tam `dart tool/quality_check.dart`: format **550/0**, analyze temiz,
  **1860 test geçti ve 7 opt-in test atlandı**. Bu gerçek leaderboard, hesap,
  moderasyon, anti-cheat, adil ranking, topluluk veya öğrenme etkisi değildir.
  Ağ/upload/ödeme/commit/push/deploy yok; Agora değiştirilmedi.

## 2026-11-18 — DESIGN-18 Okyanus teması ve pozlu maskot

- Dal `yeni-karakter-okyanus`. `TC` değerleri Okyanus paletine çevrildi
  (adlar/görevler aynı); `trainerTheme` koyu (`Brightness.dark`), chip/switch
  ve düğme yazısı altın üstünde `TC.onSun`. Elle yazılmış beyaz/lavanta
  yüzeyler (`Colors.white`, `0xFFE9DFFF` vb.) `TC.card`/`TC.navPill`e,
  seçili dolgu üstü beyaz yazılar `TC.onSun`a alındı; orb paleti mavi/altın.
- `MascotPose` (9 poz) + `GuideBird(pose:)`; varlıklar `assets/mascot/` (420 px
  yükseklik, ~1,7 MB). Poz kesimi aracı depoda değil; kaynak kesimler
  `design-exports/yeni-karakter/poz/`.
- Yerleşim: Bugün hero, oturum sonu, ses aralığı giriş ve sonuç, rehber köşesi.
- Ekran turu testi mascot görsellerinin çözülmesi için gerçek I/O bekler.
- Doğrulama: analyze temiz, format 0 değişiklik, tam `flutter test`: **1974 test geçti, 7 opt-in test atlandı**. Cihaz/VoiceOver/kontrast ölçümü yok; ağ/ödeme/commit/push yok.

### DESIGN-18b — Nefes ve Gelişim pozları (2026-11-18)

- `prepare/breath_screen.dart`: başlık satırında `Mascot(48)` — nefes
  sürerken `nefes`, bitince `kupa`. Kart içine konunca "Devam et" düğmesi
  test görünüm alanının dışına itildi (4 test düştü), bu yüzden başlıkta.
- `stats/stats_tab.dart`: seviye kartında `Mascot(64, buyume)`.
- Sonuç: `flutter analyze` temiz, `test/trainer` geçti. Tam suite ve cihaz
  görsel kontrolü bu adımda yeniden koşulmadı.

### DESIGN-18c — Koro merkezi pozları ve LiveMascot hareketi (2026-11-18)

- `ui/motion.dart`: `LiveMascot` + `MascotMotion {bounce, sway, heartbeat}`.
  Hareket sonlu (~1,8 sn, sona doğru söner), açılışta bir kez oynar, dokununca
  tekrar; `ResoniaMotion.reduced` açıkken oynamaz. Sonsuz döngü olmadığı için
  `pumpAndSettle` takılmaz.
- Koro merkezi: ses aralığı kartı `studyo`+sway, deneme sınavı `sef`+bounce,
  boş arama `dinle`. Bugün hero (kitap/sway), oturum sonu ve aralık sonucu
  (kupa/bounce), Gelişim (buyume/bounce), Nefes başlığı (heartbeat) hareketli.
- Sonuç: format ve analyze temiz, tam `flutter test` geçti. Süre/genlik
  gözle ayarlanmadı, cihaz kontrolü yok; `lib/choir` çevrimiçi koro
  ekranları değişmedi.

## 2026-11-18 — iOS IPA 1.0.31+31

- `pubspec.yaml` 1.0.30+30 → 1.0.31+31 (commit'siz); önceki IPA
  `build/ios/ipa-1.0.30+30/`. Kaynak: `aaedc7b` (DESIGN-18b/c) + commit'lenmemiş
  diğer çalışma ağacı değişiklikleri (IAP bağımlılıkları, range paylaşım kartı).
- Bu derlemeden önce `quality_check.dart` yeniden koşulmadı; aynı oturumda
  tam `flutter test` 1974 geçti, analyze/format temiz.
- `flutter build ipa --release --dart-define-from-file=<geçici>
  --export-options-plist=build/ios/ExportOptions-1.0.31.plist` exit 0; tanımlar
  `Generated.xcconfig`'ten (beta + SUPABASE_URL/KEY publishable), geçici dosya
  silindi.
- `build/ios/ipa/Vocalart.ipa` 39071833 byte, SHA-256 `b3578cbd…2a9fe`;
  `verify_ios_ipa.py` geçti (imza, gizlilik manifesti, entitlement).
  Upload/TestFlight/cihaz denemesi yok.

### MASCOT-03 — Maskot klip dönüştürme hattı (2026-11-19)

- Sorun: 4 AI klibi (Kling) farklı tuvallerdeydi (400×366 / 420×420), kuş
  farklı ofsetlerde, 20 ve 13,3 fps, toplam 4,49 MB; klipler arası geçişte
  kuş zıplıyor/boyut değiştiriyordu.
- `tool/mascot_clips.sh`: ffmpeg ile kareleri hedef fps'te çözer, alfa
  `bbox` ile ilk kare (dinlenme pozu) ve tüm karelerin birleşik kutusunu
  bulur; ilk kareye göre ölçekler (kuş boyu = 0,80 × tuval), yatay ortalar,
  ayakları 0,97'ye oturtur; bir kare taşarsa yalnız o klibi gereken kadar
  uzaklaştırır ve >%3 ise uyarır. `img2webp -lossy -q 70 -m 6` ile yazar.
  Kuş yeniden çizilmez, yalnız yeniden örneklenir.
- Sonuç (320 px, 12 fps, 83 ms/kare): 01 61 kare 573 KB, 02 25 kare 372 KB,
  03 61 kare 591 KB, 04 25 kare 303 KB (toplam 1,83 MB). Orijinaller
  `assets/mascot/anim_src/` (pubspec'te listelenmez, bundle'a girmez).
  Denemeler: 288/q60 ve 256/q65 02'de yalnız %20–32 küçültür; boyutun ana
  belirleyicisi kare sayısı.
- Kontrol: kontak sayfasında dört klipte boy/taban hizası tutarlı, açık zemin
  üstünde koyu kenar yok; `mascot_clip_test` 6/6, analyze/format temiz.
  Cihazda oynatma, tam `flutter test` ve hedeflenen 150–300 KB/klip hedefi
  (01/03 için) karşılanmadı.


## 2026-11-22 — Sabit dinleme diski ve tek seferlik “Biliyor musunuz?” kutusu

- Kullanıcı bildirimi: ders sorusunda alt “Farkı dinle” kartı çıkınca ortadaki
  oynat diski kayıyordu (ekran görüntüsünde geçiş sırasında ikinci bir oynat
  üçgeni de görünüyordu); aynı açıklamalar her egzersiz başında tekrar
  ediyordu.
- `quiz_view.dart`: `_answerSlot` cevap kontrollerini ve review kartını tek
  `Stack`'te tutar; görünmeyen taraf `Visibility(maintainSize)` ile yer kaplar.
  Gizli boyut kopyası (anahtarsız, butonsuz; 56 px boşluk) en uzun
  `itemFeel` + en uzun adla kurulur. `_withSlot` + `_CappedHeight` bu ayrılan
  yüksekliği diske/klavyeye yer kalacak kadarla sınırlar (ilk denemede küçük
  ve yatay ekranlarda taşma testleri kırılmıştı; sınırla düzeldi).
- `ui/first_time_tip.dart`: `FirstTimeTip` ilk açılışta karar verir, kaydı
  kare sonrası yazar (build sırasında `notifyListeners` yok). Store'a
  `tipSeen`/`markTipSeen` eklendi; mevcut kalıcı `seenTrainerSheets`
  kullanılır. Uygulandığı yerler: range intro adımları, alkış hazır ipucu,
  melodi yankısı boşta ipucu. Gizlilik, oktav/ses tipi kuralı, nefes güvenlik
  notu ve canlı faz metinleri her seferinde kalır.
- Testler: `quiz_stable_disc_test`, `first_time_tip_test`. Tam kalite kapısı
  geçti (2110 + 9 skip). Fiziksel cihazda görsel doğrulama yapılmadı;
  `lib/features/*` altındaki eski ekranlar değiştirilmedi.

## 2026-11-22 — Ses aralığı “Başla” doğrudan dinlemeye geçer

- Kullanıcı: “Başla”dan sonra ikinci bir sayfada yeniden basmak gerekiyordu.
  Karar (kullanıcı): Başla hemen rahat “aa” dinlesin.
- `range_test.dart`: `_start` izin sonrası `_comfort()` çağırır; `_restart`
  de öyle. `_Stage.comfort` ve onun sayfası kaldırıldı; La3'ten başlama
  seçeneği `comfortFailed` sayfasında kaldı. Giriş/dinleme metni güncellendi.
- `range_ladder_test`: ara sayfa adımları kaldırıldı; tutulan şarkıcı testinde
  rahat ses bırakılarak merdiven başlatılıyor. Tam kapı geçti (2110 + 9 skip).
  Cihazda mikrofonla denenmedi.

## 2026-11-22 — DESIGN-19a Ritim tekrarı: ortak egzersiz iskeleti

- Kaynak: `design-exports/egitim-oneri-2026-11-22/` tuvali; kullanıcı yalnız
  “0 · Ortak iskelet”, “1a · Ritim tekrarı — sıra sende”, “1b · sonuç”
  tasarımlarını onayladı. Diğer öneriler (alkış, dikte, C+A akışı) uygulanmadı.
- `lib/trainer/ui/exercise_header.dart` (yeni): `ExerciseHeader`,
  `ExerciseChip` (warn/warnSoft ve primaryDeep/primarySoft; ilk denemede
  amber `Tag` 3.28:1 ile a11y testini kırdı), `showExerciseInfoSheet`.
  `TopBar` değiştirilmedi; iskelet şimdilik yalnız `RhythmImitationScreen`'de.
- Taslak uyarısı: proje kuralı gereği görünür kaldı (“Taslak, eğitimci onayı
  bekliyor” çipi, `rhythm_draft_label`); desen açıklaması sahne kartında
  ayrı satır. Bilgi sayfası ek açıklamaları taşır, zorunlu durumu gizlemez.
- `RhythmTrack.beatMs` (isteğe bağlı): referans 0 ms'de vuruş 0 iken
  vuruş çizgileri ve dönüşümlü gölge; ≤4 vuruşta 1–4 numarası. Hedefli
  segmentte (yeniden tabanlı) çizilmez. Yargılamaya katılmaz; alkış ekranı
  parametresiz kullanmaya devam eder.
- Dokunma alanı: beyaz, aktifken limon çerçeve, yükseklik ekranın %17'si
  (132–176; simülatörde %22 canlı sapma çipini kesti, düşürüldü). `Listener.onPointerDown` → `registerTap(timeStamp)`, opaque
  hit test, anahtar ve Semantics ipucu aynen. Canlı sayaç alana taşındı;
  dokunurken başlık “Sıra sende”.
- Sonuç: sayaçlarda daire/elmas/halka şekli; `_BeatList` (“Vuruş vuruş”)
  analizcinin verdict'lerinden erken/geç/eksik/fazla satırları ve zamanında
  vuruşların tek satırı. Eşikler, özet metni, birincil eylem önceliği
  (sonraki seviye → sonraki adım → tekrar) değişmedi.
- Bilinçli olarak eklenmeyenler: Yavaş/Normal tempo (ms toleransının anlamını
  değiştirir), “4/4” ölçü etiketi (desende ölçü alanı yok), tur çubuğu
  (denetleyicide tur kavramı yok), ilk açılışta kendiliğinden açılan sayfa.
- Testler: `rhythm_imitation_screen_test` seviye metni “SEVİYE” → “Seviye”
  (yalnız kopya). Tam kalite kapısı geçti (2215 + 10 skip); yükseklik
  düzeltmesinden sonra format/analiz temiz, hedefli 9 test geçti.
- Simülatör (iPhone 17, iOS 27, debug): başlık, taslak çipi, numaralı
  ızgara, dinleme sırasında yanan vuruşlar, dokunma durumu (canlı sapma),
  sonuç (şekilli sayaçlar, “Vuruş vuruş”) ve bilgi sayfası görüldü. Araç
  dokunuşları gerçek ritim değildi; fiziksel cihaz, ses gecikmesi ve insan
  zamanlaması denenmedi.
- Disk dolu (ENOSPC) olduğu için `build/` silindi; 1.0.35+35
  `build/ios/ipa/Vocalart.ipa` taşınamadan silindi (yüklenmemişti, SHA-256
  yukarıdaki IPA kaydında). Gerekirse yeniden derlenmeli.


## DESIGN-30 — İki açık mavi referansın uygulamaya giydirilmesi (2026-11-22)

Kullanıcı, karşılama/hedef/plan/Bugün ile Gelişim/Koro/Üyelik görsellerinin
harmanlanmasını ve orijinal efektlerin korunmasını istedi. Ortak kitin
paleti açık gök/beyaz/lacivert/mavi olarak güncellendi. Koyu modda okyanus
yüzeyleri ve okunur açık mavi metin vurgusu var; ana eylem iki modda mavi.
Ana düğmede hafif gradyan/gölge ve mevcut basılma tepkisi; reduced motion
tercihinde anında geçiş. Ortak kart köşesi 18 pt. Mod anahtarı kayarak açık
mavi seçime geçer; üstünde küçük Vocalart imzası. Süre seçenekleri Bugün
kartının tam genişliğinde, ad/dakika iki satır. Onboarding süre/dil,
OptionChip ve varsayılan Segmented seçimleri açık mavi. Koro form alanları
16 pt köşe ve kalıcı etiket kullanır.

DeckCard derinliği ve basılma hareketi, sayfa spring/geçişleri, haptik,
maskot animasyonu, cam/specular disk, gerçekçi piyano, ThinkingOrbs,
dalga/partikül/kutlama mekanikleri korunur. Açık cam/fildişi ve keyfi
renk dolguları CTA'nın beyaz yazısını varsaymaz; yüzeye uygun mürekkep seçer.
Ölçüm, kaynak/provenance, tolerans, puan, müfredat veya satış kapısı değişmedi.

Doğrulama: ilk hedefli UI/erişilebilirlik/hareket paketi 47 geçti; son
kaynakta `dart tool/quality_check.dart` geçti: **627 dosya / 0 format
değişikliği, analiz temiz, 2218 başarılı + 10 koşullu skip**. Son küçük
koro simge/föy düzenlemesi sonrası ayrıca read-only format ve analiz temiz;
45 koro kare + iki tasarım föyünün opt-in testi de geçti. Bireysel tur
son görünümle 87 kare üretti, atlanan adım yok. Görseller örnek veri ve
fake/sessiz ses kullanır; fiziksel cihaz, gerçek mikrofon veya eğitimci
kabulü değildir. Export: `design-exports/blue-harmony-2026-11-22/`.


## DESIGN-30a — Başlangıçta davet eden yol etiketi (2026-11-23)

Kullanıcı, yeni başlanırken “Buradasın” yerine “Hadi başlayalım” istedi.
SkillScreen, o becerinin tamamlanan ders sayısı sıfırsa mevcut yol
etiketinde “HADİ BAŞLAYALIM” / “LET’S GET STARTED”; ders tamamlandıktan sonra
“BURADASIN” / “YOU ARE HERE” gösterir. Diğer becerilerdeki ilerleme yeni
becerinin başlangıç durumunu değiştirmez. Maskot ve etiketin efektleri korunur.
Mevcut progress_cues testi yeni ve devam eden durumları kapsayacak biçimde
güncellendi: 8 hedefli test geçti. Simülatöre hot reload gönderildi.
Tam kalite kapısı geçti: **627/0 format, analiz temiz, 2219 test + 10
koşullu skip**. Bu metin değişikliği cihaz/mikrofon/eğitimci kabulü sağlamaz.


## DESIGN-31 — Dinlemeyle açılan “Hangisi?” ekranı (2026-11-23)

Kullanıcı, başlangıçta ortada standart liquid-glass Dinle düğmesi; dokunuştan
sonra yukarı taşınan soru düzeni ve altında piyano gibi görünmeyen seçenekler
istedi. Dersin find sorusu ilk açılışta hedef/Anlat/Söyle/seçenek/onay yerine
ortada ListenDisc ve iki kısa yönerge gösterir. Dokunuş mevcut referans çalma
yolunu çağırır; 420 ms easeInOutCubic ile disk küçülüp yukarı taşınır, soru
ve eş görünümlü bağımsız ses kartları görünür. Eski lacquer/felt/ivory A/B/C
piyano bileşenleri yalnız bu soru türünden kaldırıldı; gerçek nota klavyeleri
ve eğitim diyagramları korunur. ListenDisc'e isteğe bağlı caption/semantics
etiketi eklendi; mevcut cam çizimi, çalma halkası ve doğru tepkisi aynı.

Ses kartı dokununca çalar ve seçilir; ancak bundan sonra altta sabit onay
çıkar. Dinleme/seçme kendi başına cevap veya puan yazmaz. Yanlış karşılaştırması,
retry, ilk deneme puanı, süre ve referansın derslere özgü sınırı korunur.
Her soru yeniden dinleme aşamasıyla başlar; replay seçimi sıfırlamaz.
Referansın playing notifier'ı ayrıdır: bir seçenek çalınırken referans
halkası o sesmiş gibi hareket etmez.
Reduced motion sıfır süre, dar/büyük yazı düzeni scroll, sabit onay ile işler.
Provenance, tolerans, ses motoru ve satış kapısında değişiklik yoktur.

Doğrulama: yeni/devam eden başlangıç etiketi de bu paketle korunur.
30 hedefli test geçti (ilk açık dinleme, puansız audition, sonraki soruda
sıfırlama, ders dışı yardım sınırı, reduced motion ve küçük ekran dahil).
Nihai tam kalite sonucu aşağıya işlenecek. Görsel tur örnek
veri/fake-sessiz sesle widget render'ıdır; simülatör hot reload fiziksel
mikrofon, gerçek duyulabilirlik veya eğitimci kabulü değildir.


## 2026-11-23 — Egzersizler / Gelişim sadeleştirme (kod + test)

Kullanıcı isteğiyle Egzersizler ve Gelişim sekmesi akış incelemesinin
tavsiyeleri uygulandı. **Egzersizler:** çip ve başlık adları tek isim (Kulak,
Ses, Sınav; ayrıntı başlık altındaki satırda); Sınav çipi kalktı (tek hazır
kart, "Tümü" görünümünde); Laboratuvar varsayılan kapalı, "N çalışmayı göster"
düğmesiyle açılır; sayfa altındaki uyarı Laboratuvar açıklamasına taşındı;
9 pt kart etiketleri 11 pt. **Gelişim:** hiç çalışma/ölçüm yokken tek davet
kartı (`stats_empty`, Egzersizlere git); doluyken sıra: Sana önerilen → Bu hafta
→ Müzikal profil + Ders yolları → AI koçu → Seviye ve rozetler; iki uzun
açıklama paragrafı "Bu nasıl hesaplanır?" düğmesinin arkasında; Ses ekseni
satırı aralık testini açar; ölçülmeyen etiket rengi TC.body. Puan, tolerans,
rubrik ve ölçüm kuralları değişmedi.

Doğrulama: format ve analyze temiz; trainer_app, strategy_batch, skill_level
testleri güncellendi ve geçti. Tam testte 15 başarısız test kaldı
(lesson_flow `lead_sing`/`lesson_lead`, Bugün `streak_badge`, pitch_sing UI);
bunlar bu değişikliğin dokunmadığı alanlarda, çalışma ağacındaki diğer
değişikliklerle ilgili görünüyor; temiz tabanla karşılaştırılmadı. Bakılmadı:
simülatör/cihaz, büyük yazı, ekran okuyucu, İngilizce düzen, kontrast ölçümü.
Yapılmadı: Ritim egzersizlerini ayrı alana taşıma (ders yolu "Ritim" ile
birlikte karar ister).


## 2026-11-24 — DESIGN-32b Ezgi tekrarı ortak egzersiz düzeni

`MelodyEchoScreen`, nefes ve alkışla başlayan ortak egzersiz düzenine
taşındı. `ExerciseHeader` artık kategori, 14 seviyelik ilerleme, seviye adı,
TASLAK etiketi ve varsa seri bilgisini taşır. Ezgi adı, referans/cevap grafiği,
canlı aşama ve cevap süresi tek `AppCard` sahnesinde tutuldu. Açılıştaki
tek-seferlik `FirstTimeTip` kaldırıldı; bilgi sayfası eğitimci onayı, açık
dinle→söyle sırası, mikrofon zamanı ve cihaz-doğrulanmamış sonucun genel
puan/XP/ustalık olmadığı sınırlarını kalıcı olarak erişilebilir kılar.

Ölçüm algoritması, kayıt/playback, hizalama, tolerans, seviye/seri ve ortak
history yazımı değiştirilmedi. `melody_echo_test` başlık, sahne, taslak etiketi
ve dürüst bilgi sayfasını mevcut uçtan uca tur içinde doğruluyor; 11 hedefli
test geçti. `dart tool/quality_check.dart`: **629 dosya / 0 format
değişikliği, analiz temiz, 2233 test geçti + 8 koşullu skip**. Gerçek cihaz,
insan sesi/mikrofon doğruluğu, büyük yazı/ekran okuyucu turu, kullanıcı ve
eğitimci kabulü yapılmadı.


## 2026-11-28 — On alkış animasyonu için karşılaştırma vitrini

Frontend-design skill uygulandı. Mevcut `ClapStyle` çizimleri yeniden
yazılmadan bağımsız `lib/clap_gallery.dart` girişinde bir araya getirildi:
Klasik, Ses halkası, Kıvılcım, Hız izi, Tebeşir tozu, Palmas, Kapalı avuç,
Işık, Dalga formu, Notalar. Ortak cue ile eşzamanlı önizleme, 60–160 BPM,
oynat/durdur, tek alkış, seçili stilin büyük sahnesi. Başlangıçta otomatik
hareket yok; arka plana geçiş oynatmayı durdurur. Ses veya mikrofon açılmaz.
Mevcut egzersiz, skor, tolerans ve kayıt yolu değiştirilmedi.

Çalıştırma: `flutter run -t lib/clap_gallery.dart`. Görsel çıktı:
`design-exports/clap-gallery-2026-11-28/preview.png`. Gerçek fontlarla widget
render incelendi. 2 widget testi geçti; ortak vuruş, durdurma, stil seçimi,
320 px genişlikte 2× yazı ve azaltılmış hareket. Format ve hedefli analiz
temiz. Tam kalite kontrolü sürüyor. Cihaz/mikrofon/eğitimci kabulü değildir.


## 2026-12-01 — DESIGN-47 Ses ısınması yeniden tasarım

Kullanıcı tek sayfalık ısınma ekranını yetersiz buldu; çok sayfalı akışa
geçildi (`lib/trainer/prepare/warm_up_screen.dart`). Giriş sayfası kalıpları
numaralı listeyle, hecesi, yaklaşık süresi ve mini nota şekliyle gösterir.
Her kalıp kendi sayfasında: büyük hece, `_ContourPainter` nota çizgisi
(`warmUpNoteAt` ile rehber zamanına bağlı, çalan nota parlar, söylenenler
dolar), tekrar göstergesi, ipucu satırı. Oynatma bitince "Sonraki adım" ana
eylem olur. Bitiş sayfası `MascotState.progress` (ölçülmediği için kupa yok).
`PopScope` ile geri bir adım geri gider. Ses üretimi, aralık yerleşimi,
tekrar sayısı, bilgi sayfası ve mikrofon kapalı sınırı değişmedi; rehber
uygulama arka plana geçince, bilgi sayfası açılınca ve çıkışta durur.

Testler: `warm_up_test` 25 test geçti (yeni: giriş→adımlar→bitiş akışı, nota
indeksi zamanlaması). Hedefli format/analiz temiz. Tam `quality_check`:
2374 geçti, 1 düştü (`flutter_practice_reminder_platform_test` iOS
initialize; tek başına geçiyor, ısınmayla ilgisiz). Gerçek fontlarla widget
render görüntüleri incelendi; gerçek cihaz/ses senkronu, büyük yazı, ekran
okuyucu, kullanıcı ve eğitimci kabulü yapılmadı.

Simülatör (iPhone 17 Pro, iOS 26.5, debug): giriş → adım 1 oynatma (nota
çizgisi ve tekrar noktaları rehberle ilerliyor) → "Sonraki adım" → atla →
bitiş sayfası elle gezildi. Oynatma başlayınca alt alandaki "Bu adımı atla"
satırı kaybolup sayfanın kaymasına yol açıyordu; satır artık her durumda
yerini koruyor (görünmez, dokunulamaz). Gerçek cihaz hoparlörü/ses senkronu
ve kullanıcı/eğitimci kabulü hâlâ açık.


## 2026-12-01 — iOS IPA 1.0.42+42

Kullanıcı: "ipa". Sürüm 1.0.41+41 → 1.0.42+42; önceki IPA
`build/ios/ipa-1.0.41+41/`. Kaynak: commit'lenmemiş çalışma ağacı
(DESIGN-47 ses ısınması akışı dahil). Simülatör debug derlemesi
`Generated.xcconfig` tanımlarını sildiği için tanımlar önceki IPA'nın
derlenmiş içeriğinden alındı (kanal beta, SUPABASE_URL + publishable key;
Sentry DSN yok); geçici JSON derlemeden sonra silindi.
`build/ios/ipa/Vocalart.ipa` 43741711 byte, SHA-256 d80ab1ad…fd5f, 1.0.42
(42), ekip L3Z9U2B39K, `codesign --verify --deep --strict` geçti. Derleme
öncesi tam kapı: 2374 test geçti, 1 test (`flutter_practice_reminder_platform_test`
iOS initialize) paket koşusunda düştü, tek başına geçiyor. Upload, TestFlight
ve fiziksel cihaz denemesi yok.


## 2026-12-03 — Paket dinleme turu, otomatik çal, seviye yolu

- `ListenChoiceRound.items = 4`; `PerceptionCriterion.met`: doğru ≥ toplam−1
  (toplam ≥ 4). Kullanıcı 4'te 3'ü seçti.
- `comparableResults` 8'den kısa ses yönü turlarını beceri kanıtından çıkarır.
- "Otomatik çal": `next(autoPlay:)`; sayılan bir dinleme olur, ilk soruda ve
  tur sonunda çalmaz; süren sayılmayan tekrar yeni sesi engellemez.
- `RhythmImitationScreen(packageStep, inCheck)`: bitince "Devam et" (geçmiş
  yazılmadan açılmaz); kontrolde tekrar, hedefli tekrar ve "sonraki adım" yok.
- `ContourGlyph`, `LevelPath`; seviye listesinde durum etiketi ve kilit.
- Kanıt: `dart tool/quality_check.dart` exit 0, 2448 test geçti (10 atlanan);
  geçici widget render görüntüleri (402×874, güvenli alan boşluksuz) incelendi.
  Simülatör/cihaz, gerçek ses ve ekran okuyucu denemesi yapılmadı.

- Alt çubuktaki "Hemen çalış" orb'unda mikrofon yerine oynat (▶) ikonu
  (kullanıcı onayı): açılan adım çoğu zaman mikrofon istemiyor.
  Kalite kontrolü 2447 geçti, 1 düştü (range_ladder "play-and-listen run";
  dosyaları ayrıca çalıştırınca geçmişti). O sırada bu işe ait olmayan
  `range_test.dart` değişikliği checkout'ta sürüyordu. Cihazda denenmedi.

## 2026-12-03 · IPA 1.0.47+47 (ortada oynat butonlu alt bar)

- Sürüm 1.0.46+46 → 1.0.47+47. Dart define'ları (beta kanalı, SUPABASE_URL, publishable key) 1.0.46 `Generated.xcconfig`'ten geçici JSON'a alındı, derleme sonrası silindi; ExportOptions 1.0.46'dan.
- Çıktı `build/ios/ipa/Vocalart.ipa` (44,596,553 bayt), SHA-256 `bf4ec9ec076b208c6799d396ddc81a80cfa764d78616eb7901e2b8ce16b5bd90`. Önceki IPA `build/ios/ipa-1.0.46+46/`.
- `verify_ios_ipa.py` passed (Apple Distribution, App Store profili 2027-09-25'e kadar, 24 privacy manifest); `codesign --verify --deep --strict` geçti.
- Sınır: upload/TestFlight yapılmadı, fiziksel cihazda denenmedi.

## 2026-12-05 — Marketing paketi (yalnız doküman)

- `marketing/vocalart/` 00–13 + 99 + README ve `.agents/product-marketing.md` (v1) yazıldı; 00 ve 03 ayrı ASO oturumundan. Yayın sırası: TR + global aynı gün.
- Kod, site, mağaza kaydı değişmedi; test/analyze çalıştırılmadı (kod değişikliği yok). Dış temas, yayın, commit yok.
- Sınır: müşteri dili hipotez; cihaz doğruluğu, analitik sağlayıcı, kart link/QR açık kapılar olarak pakette işaretli.
- Site: kullanıcı onayıyla `npx wrangler@3.90.0 pages deploy site --project-name vocalart --branch main --commit-dirty=true` (deployment `86ec034e`, Production). Yeni TR/EN landing (`index.html`, `en.html`, `icon.png`, `style.css`) vocalart.app'te tarayıcıda doğrulandı. Site dosyaları commit edilmedi.

### 2026-12-05 — vocalart.app yeni tasarıma yaratıcı katman (yerel, yayında değil)
- `site/index.html` + `site/landing.css`: başlıkta el çizimi dalga çizgisi, telefon arkasında nabız halkaları, maskottan yükselen notalar, Web Audio ile çalınabilir 8 tuşlu piyano şeridi, 3 turluk "Kulağını dene" mini oyunu (tiz/pes, majör/minör, aralık; hiçbir şey kaydedilmez), aralık kadranının dolma animasyonu, hero'da porte dokusu. Reduce Motion'da hareketler kapalı.
- Tarayıcıda masaüstü + 375px kontrol edildi, oyun akışı uçtan uca oynandı, konsol hatası yok. Ses çıkışı kulakla denenmedi. Deploy edilmedi (ayrı onay gerekir).
- Hero telefonu uygulamanın güncel "Bugün" ekranına (home_shell.dart, DESIGN-47) göre yeniden çizildi: "Sesin bugün çalışmaya hazır." başlığı, nefes maskotlu sıradaki çalışma kartı, "Bugün 3 adım" listesi, ortada play düğmeli alt çubuk. Metinler uygulamanın TR/EN dizeleri. Mobilde dış maskot ve notalar gizli. `site/img/nefes.png` (240px) eklendi.
- Hero telefonundaki HTML taklit kaldırıldı; yerine uygulamanın gerçek Flutter render'ı kondu (`site/img/app/today_tr.jpg`, `today_en.jpg`, 780×1688). Üretici: `test/site/site_shots_test.dart` (`--dart-define=SITE_SHOTS=<klasör>` verilmezse yalnız ekranı açıp doğrular). Test saati sabit olduğu için ekranda "29 Ekim · Perşembe" yazar.
- 2026-12-05: yeni tasarım kullanıcı onayıyla Cloudflare Pages'e yayınlandı (deployment `1e9dc98b`, branch main). vocalart.app, /en, /gizlilik, landing.css ve iki ekran görüntüsü 200 döndü; canlı sayfada konsol hatası yok. Commit yok.
- 2026-12-05: site odak güncellemesi (yerel, yayında değil). Hero "Herkes için · müzik bilgisi gerekmez"; yeni "Dört odak" kartları (konservatuvara hazırlık, ses aralığı tespiti, nefes egzersizleri, sertifika programları), "Sadece müzisyenler için değil" şeridi, sitede denenebilir 4·2·6 nefes rehberi (#nefes; uygulamadaki taslak düzenle aynı, tıbbi tavsiye değil notu), seviyeli program bölümü (#program). Uygulamada sertifika özelliği yok; kullanıcı kararıyla "yakında" etiketi ve "resmi/akredite değil, kabul kararının yerine geçmez" notu konuldu. SSS'ye 2 soru eklendi; TR/EN başlık ve açıklama güncellendi. Masaüstü + 375px kontrol edildi, konsol temiz.
- 2026-12-05: site ses demoları güçlendirildi (yerel, yayında değil). Ses motoru: 6 kısmi sesli, hafif detune'lu piyano benzeri ton + çekiç tıkı, üretilmiş oda yankısı, kompresör, iOS ses kilidi açma; "iPhone'da sessiz mod" ipucu. Piyano şeridi art arda iki tuşta aralığın adını ve yarım ses sayısını gösterir; masaüstünde A–K tuşlarıyla çalınır. Kulak oyunu: çalan notaları yakan mini klavye, yanıttan sonra seçeneklere dokunarak karşılaştırma, kusursuz turdan sonra açılan zorlaşan seviye (yakın aralıklar, daha çok aralık seçeneği), majör/minör açıklamasına "aydınlık/hüzünlü" ipucu. Aralık bölümündeki HTML kart yerine uygulamanın gerçek 9:16 paylaşım kartı (RangeResultShareSheet render'ı, `site/img/app/range_card_{tr,en}.png`, örnek değer La2–Mi4, 82/100) konuldu. `RangeDial` etiketlerine `fontFamily: 'Inter'` verildi (önce sistem fontuyla çiziliyordu; test render'ında kutucuk çıkıyordu). format + analyze + tam test (2628 geçti, 10 atlandı) temiz. Ses çıkışı kulakla dinlenmedi; seviye atlama yalnız kod okumasıyla doğrulandı.
- 2026-12-05: odak + ses demoları + gerçek aralık kartı kullanıcı onayıyla yayında (deployment `2e70dd56`). Eski `landing.css` tarayıcıda 4 saat önbellekte kaldığı için yeni bölümler stilsiz görünüyordu; `landing.css?v=20261205c` ile sürümlendi. Sonraki CSS değişikliklerinde `v=` değeri artırılmalı. Canlı kontrol: sayfalar ve görseller 200, konsol temiz.
- 2026-12-05: kulak oyunu kutusu sabit yuvalı grid'e alındı (soru, oynat, mini klavye, seçenekler, mesaj, düğme); yanıt/sonuç gelince yükseklik değişmiyor (ölçüm: 1280'de her adımda 615 px, 375'te 698 px). Seçeneklerdeki "Dinle" tooltip'i kaldırıldı, `button.btn` gri kenarlığı giderildi. Nefes rehberi yeniden tasarlandı: faz rengine göre dolan ilerleme halkası (al turkuaz, tut altın, ver mavi), katmanlı dönen küre, verirken dalgalar, 4·2·6 segment zaman çizgisi; requestAnimationFrame ile. CSS `?v=20261205d`. Yerel, yayında değil.
- 2026-12-05: sabit oyun kutusu + yeni nefes animasyonu kullanıcı onayıyla yayında (deployment `d30f3d76`, CSS `v=20261205d`); canlıda nefes rehberi çalıştı, konsol temiz.
- 2026-12-05: sitedeki nefes rehberi uygulamanın nefes ekranına uyarlandı: `ParticleBreathFlow` (lib/trainer/ui/breath_flow.dart) canvas portu (520 parlak nokta, breathAt sinüs yumuşatması, emaStep, yeşil→mavi, tutarken titreme, bekleme halinde yavaş sürüklenme), ortada büyük sayaç + fiil, "Al 4 · Tut 2 · Ver 6" faz çubukları, "Taslak, ölçüm yok / Mikrofon kapalı / 2 döngü" etiketleri, uygulamadaki güvenlik cümlesi, Başlat/Duraklat/Devam et. Ekran dışındayken çizim durur. CSS `v=20261205f`. Yerel, yayında değil.
- 2026-12-05: nefes rehberi yayında (deployment ilk `f6872f9d`); canlıda kare hızı düşünce sayaç yavaşlıyordu, saat `performance.now()` duvar saatine bağlandı (duraklatma süresi düşülür) ve yeniden yayınlandı.

## 2026-12-06 — Son kullanıcı anlaşılırlık incelemesi (yalnız doküman)

- iPhone 17 Pro simülatöründe temiz kurulumla tüm ana akış yüründü (onboarding → ilk ders → Nefes → sekmeler → ses aralığı → Koro). Rapor: `docs/research/KULLANILABILIRLIK_TESTI_2026-12-06.md` (Nielsen 26/40, P1–P3 bulgular).
- Öne çıkan P1'ler: başarısız turdan sonra "Bugünkü paket çalışması tamam ✓" metni; "Şimdilik bitir" düğmesinin sonraki adıma geçmesi; ilk sonuç ekranının soğuk tonu; Nefes'in kendiliğinden başlaması ve 5 ayrı çıkış kontrolü.
- Kod değişmedi; test/analyze çalıştırılmadı. Sınır: simülatörde sezgisel inceleme, ses duyulmadı/zorluk yargılanmadı; gerçek kullanıcı, cihaz, mikrofon ve pilot kapıları açık.
- Aynı gün, kullanıcı kararıyla P1 düzeltmeleri (ölçüt/eşik ve Taslak etiketleri değişmedi):
  - "Şimdilik bitir" artık günün yürüyüşünü durduruyor (`todayStop` / `stopForNow`, `today_steps.dart`); yürüyüş dışında eskisi gibi sayfayı kapatıyor.
  - Ana ekran satırı "Bugünkü tur yapıldı · Yarın: …" oldu (eski: "Bugünkü paket çalışması tamam · Sıradaki: …"); günde bir tur mantığı aynı.
  - Dinleme ve dikte sonucunda "ölçüt karşılanmadı" yerine teşvik eden metin; ölçüt satırı aynen duruyor.
  - Nefes ekranı "Başla" ile başlıyor; çalışırken yalnız Erken bitir + Duraklat (ek "Şimdilik bitir/Nefesi atla" bağlantısı yalnız başlamadan önce).
  - `dart tool/quality_check.dart`: format + analyze + tam test geçti (2635 geçti, 10 atlandı). Simülatörde ana ekran metni ve Nefes başla/çalışma durumları görüldü; "Şimdilik bitir" yürüyüş durdurma yalnız widget testiyle doğrulandı (bugünün turu simülatörde zaten yapılmıştı).
- Aynı gün, P2 (karar gerektirmeyenler) + kullanıcı isteği:
  - Koro boş ekran düğmesi "Davet dosyasını aç" (dosya seçici açıyor; çevrimiçi bölümdeki "Davet kodum var" aynı kaldı).
  - Paket akışında "Bu seviyedeki 5 çalışmayı ve kontrolü gör" (yol kartındaki 0/5 ile aynı sayım).
  - Profil gerçek bir sekme (alt çubuk kalıyor, geri oku yok); kartta kullanıcının adı, yoksa "Profilin".
  - Onboarding: "Müziğe yeni başlıyorum" hedefi seviye adımını "Yeni başlıyorum" seçili açıyor (değiştirilebilir); hedef rozetinden önce boşluk.
  - İlk ders: başlığın altında yalnız soru (yardım satırları kaldırıldı; geri bildirim/hata satırı duruyor); örnekler disk üstünde açık mavi "Örnek: …" hapları; ses/kilit ipucu cevapların üstünde. Kullanıcı kararıyla soru "İkinci nota daha tiz mi, daha pes mi?", cevaplar "Daha tiz / Daha pes" (eski: inceldi/kalınlaştı). Ölçüt ve eşik aynı.
  - Büyük yazıda Bugün satırları iki satıra kırılıyor; Seri ve Egzersiz seç kartları alt alta.
  - `dart tool/quality_check.dart`: geçti (2636 geçti, 10 atlandı). Simülatörde onboarding rozeti, seviye ön seçimi ve yeni ders ekranı görüldü; büyük yazı ve Profil sekmesi yalnız testle/kodla doğrulandı.
