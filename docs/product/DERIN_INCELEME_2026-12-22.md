# Vocalart derin inceleme — 22 Aralık 2026

İki gözle bakıldı: **ses mühendisi** (kullanıcı ne duyuyor, ölçüm neye dayanıyor)
ve **mobil mühendisi** (ekran akışı, hız, veri güvenliği, bakım).
Eğitim modeli, 17 seviye, serbest çalışma ve rakipler ayrı bölümlerde.

Bulguların durumu şöyle işaretli:

- **Yapıldı**: bu turda kodda değişti.
- **Düzelt**: küçük, sınırları belli iş.
- **Yeniden yaz**: bugünkü hâli yamayla düzelmez.
- **Karar**: eğitimcinin ya da ürün sahibinin seçmesi gerekir.

## 1. Kısa sonuç

1. En büyük sorun içerik azlığı değil, **içeriğe ulaşamamaktı**. Programı olan
   kullanıcı (yani neredeyse herkes) Egzersizler sekmesinden serbest çalışmaya ve
   deneme sınavına gidemiyordu. **Yapıldı.**
2. Uygulama **öğretmekten çok sınıyor**. Yanlış cevapta yalnız doğru yanıtın adı
   yazılıyordu; seçilen ile doğrusu dinlenemiyordu. **Yapıldı.**
3. Programın ezgileri düz bilgisayar tonuyla çalınıyor, oysa uygulamada
   31 gerçek piyano kaydı var.
4. Eğlence tarafı zayıftı: tanıdık müzik neredeyse hiç yoktu.
   **"Yanlış notayı bul"** oyunu 34 bilinen ezgiyle eklendi. **Yapıldı.**
5. 17. seviyeden sonra yalnız tekrar ve günün meydan okuması kalıyor.

## 2. Bu turda yapılanlar

| Ne | Nerede |
|---|---|
| "Yanlış notayı bul": 34 ezgi, 4 zorluk, 6 soruluk tur | `lib/domain/perception/famous_tunes.dart`, `wrong_note.dart`, `lib/trainer/koro/wrong_note_screen.dart` |
| Serbest çalışma baştan kuruldu; programla yan yana iki sekme | `lib/trainer/koro/koro_hub.dart` |
| Ses şiddeti dengeleme (yalnız bu oyunda açık) | `lib/trainer/audio/piano_sampler.dart` |
| "Serbest pratik / Serbest çalışma" tek ada indi; konu içindeki ayar ekranı "Kendin ayarla" oldu | sekme, haftalık plan, paket ekranları |
| Seviye 15 kontrolünde "on bir vuruş" yazıyordu, çalan ritim on iki vuruş | `learning_package.dart` |
| "Ritim tekrarı" artık koyu temada koyu açılıyor | `exercise_catalog.dart` |
| Küçük ekran + çok büyük yazıda taşan seviye kartı | `package_flow.dart` |
| Oyun, öğretmen inceleme panosuna eklendi | `lib/teacher_review/review_catalog.dart` |

## 3. Eğitim modeli ve müfredat

### Güçlü yanlar (dokunma)

- İki ayrı günde temiz tur, 7 gün sonra pekiştirme ve 14/30/60/120 gün tekrar
  aralıkları sağlam bir öğrenme düzeni. Rakiplerin çoğunda yalnız günlük seri var.
- Ölçülmeyen şeye puan verilmiyor; söyleme isteğe bağlı ve puansız.
- Ritim, aralık, derece, dizi ve dikte aynı seviyede birlikte ilerliyor.

### Düzelt / yeniden yaz

| Öncelik | Bulgu | Öneri | Tür |
|---|---|---|---|
| Yüksek | Yanlıştan sonra karşılaştırma yoktu | Yanlışta iki düğme: **Senin seçtiğin** / **Doğrusu**; diktede **Senin yazdığın** / **Doğrusu** | **Yapıldı** |
| Yüksek | Program ezgileri saf sinüs tonu (`click_track.dart`) | Tek sesli sorularda onaylı piyano kayıtları. Saf ton yalnız ince perde ayrımı sorularında kalsın | Düzelt |
| Yüksek | Yeni kavram önce sınanıyor, sonra anlatılıyor | Her "Yeni:" adımının başına 20–30 sn puansız tanıtım: dinle, adını gör, bir kez dene | Yeniden yaz |
| Yüksek | Seviye 6 çok dolu: derece, inen aralık, dikte ve 3/4 aynı anda başlıyor | İkiye böl: 6A derece + dikte, 6B inen aralık + 3/4 | Karar |
| Orta | Yeni derece seviye 8'den sonra ilk kez 13'te geliyor | 10. ve 12. seviyelere kısa derece tekrarı koy | Karar |
| Orta | Dikte seviye 10'da hem 5'ten 6 notaya çıkıyor hem yeni ton ekliyor; 14'te aynısı 7 notayla | Bir seferde tek zorluk: önce ton, sonra uzunluk | Düzelt |
| Orta | İki seçenekli dört soruda üç doğru yetiyor; yalnız tahminle bir turu geçme olasılığı %31 | İki seçenekli kontrollerde 8 soru / 7 doğru (seviye 1–2'de zaten böyle) | Karar |
| Orta | 1. günün sonunda adım "%50" görünüyor | "1. gün tamam, yarın bir kez daha" yaz; yüzdeyi kaldır | Düzelt |
| Orta | Program dışında ayrıca 128 adımlı beş ders yolu var; ilerlemeleri ayrı | Yolları "konu kütüphanesi" yap, programdaki adımdan ilgili derse bağla | Karar |
| Orta | 17. seviyeden sonra yeni içerik yok | Aylık repertuvar paketi: 10 yeni ezgi × 4 oyun türü | Yeniden yaz |
| Düşük | Seviyedeki "Söyle" ekranının başlığı "Deneme sınavı" (`sing_note_station_screen.dart:153`) | Açıldığı yere göre başlık. Dosyada bitmemiş başka değişiklik olduğu için dokunulmadı | Düzelt |

**Yeterli mi?** Temel kulak eğitimi için evet: 17 seviye, iki gün kuralıyla aylar
sürer. Eksik kalan üç şey: anlatım, tanıdık repertuvar ve çok sesli çalışma.
Sonuncusu hazır 2/3/4 sesli piyano kayıtlarını bekliyor; o karar değişmedi.

### Ses eğitimi ve deneme dersleri

- Nefes ve ısınma iyi durumda, dokunulmadı.
- Kısa cümle dersleri yalnız 3 tane. Repertuvar büyüdüğünde ilk genişletilecek yer.
- Konservatuvar denemesi artık iki dokunuşta açılıyor; çok sesli istasyonları
  kayıt gelene kadar kapalı ve bu açıkça yazıyor.

## 4. Ses mühendisinin gözünden

| No | Bulgu | Kanıt | Öneri |
|---|---|---|---|
| S1 | Piyano kayıtlarının şiddeti eşit değil. Re4, komşularından 5–8 dB kısık. Ezgide kısık nota "yanlış nota" gibi duyulur | 31 kaydın ilk yarım saniyesi ölçüldü: Re4 −17,6 dBFS; Do4 −12,3; Mi4 −11,2; Fa4 −9,2 | Oyunda dengeleme açık, **yapıldı**. Öteki ezgi çalışmalarında açmak için kulakla kontrol gerekir |
| S2 | Akort temiz: Do3–Sol5 arası 0 ile −8 sent | Aynı ölçüm | Bir şey yapma |
| S3 | La5 ve üstü kayıtlar yanlış adlandırılmış, kapalı tutuluyor | `piano_sampler_test` | Yeniden adlandır, dinle, aç |
| S4 | Ses aralığı testinin sessizlik eşiği fiilen kapalı: −50 dB yazıyor ama hesap `10^(dB/10)`, yani genlik olarak **−100 dBFS** | `mpm_pitch_detector.dart:36`, `target_pitch_analyzer.dart:49` | Kod bunu web sürümüyle aynı kalsın diye bilerek yapıyor. Çok sessiz ama düzenli bir uğultu kabul edilebilir; gerçek cihazda oda gürültüsüyle ölç, sonra karar ver |
| S5 | Canlı çizgi 48 kHz'ten 16 kHz'e üç örneğin ortalamasıyla iniyor; "s, ş" sesleri çizgiyi oynatabilir | `live_pitch_tracker.dart` | Yalnız gösterim, puana girmiyor. Düşük öncelik; kısa bir alçak geçiren süzgeç yeter |
| S6 | Alkış algılama yalnız ses enerjisindeki ani artışa bakıyor; konuşma ya da masaya vurma da alkış sayılabilir | `clap_onset_detector.dart` | İnsan alkışı, konuşma ve masa sesinden etiketli küçük bir küme; eşikleri onunla belirle |
| S7 | Bluetooth kulaklıkta mikrofon açılınca ses kalitesi düşebilir ve gecikme değişir | Kayıt ve çalma aynı oturumu paylaşıyor | Söyleme ve ritimde Bluetooth uyarısı; ölçümü telefonun mikrofonundan al |
| S8 | Sessiz anahtarı açıkken de ses çalıyor | `audio_session` varsayılanı "music" | Sorun yok |

Hiçbir mikrofon eşiği bu turda değiştirilmedi. S4–S7 gerçek cihazda doğrulanmadı.

## 5. Mobil mühendisinin gözünden

| No | Bulgu | Etki | Öneri |
|---|---|---|---|
| M1 | Ses çözme, karıştırma ve WAV yazma ana iş parçacığında; örnekler kutulanmış `List<double>` | Eski telefonlarda takılma | `Float32List` + arka plan iş parçacığı; hazır notaları önbellekte tut |
| M2 | `TrainerStore` tek nesne: 1.735 satır. Her `save()` tüm dinleyicileri uyandırıyor ve tüm belgeyi baştan yazıyor | Gereksiz çizim; tek dosya bozulursa her şey etkilenir | İlerleme, ayar ve oyun durumunu ayır. Önce ölç |
| M3 | Dev dosyalar: `home_shell` 3.626, `kit` 2.448, `learning_package` 2.384 satır | Her değişiklikte çakışma riski | Ekran başına bölme; davranış değişmeden, tek başına bir iş olarak |
| M4 | Her ekran kendi arka plan/kesinti kodunu yazıyor (en az 8 yerde) | Bir ekranda düzeltilen hata ötekinde kalıyor | Ortak "ses oturumu" katmanı. `vocalart-astra` dalında bir sürümü var |
| M5 | Çalışma başladı/bitti ölçümü yok; araştırma kaydı isteğe bağlı ve kapalı | Kullanıcının nerede bıraktığı bilinmiyor; "daha çok kullanıcı tutmak" ölçülemez | Rotori'deki düzenle dört olay: açıldı, ilk ses, tur bitti, ertesi gün dönüş. Gizlilik metniyle birlikte karar |
| M6 | "Ritim tekrarı" serbest çalışmadan açılınca zorla açık temaya sarılıyordu; programdan açılınca sarılmıyordu | Koyu temada beyaz ekran | **Yapıldı**; sarma kaldırıldı |
| M7 | Son düzeltmelerin bir kısmı yalnız `feat/astra-yenileme` dalında | İki dal ayrışıyor | Yeni `wrongNoteLevel` alanı birleştirmede o dalın kayıt testine de eklenmeli |
| M8 | 320 px ekran ve 2× yazıda taşmalar | Büyük yazı kullananlar | Seviye kartı düzeldi; serbest çalışma ve oyun ekranları bu ölçüde test ediliyor |

## 6. Serbest çalışma: eski hâl, rakipler, yeni tasarım

### Eskisinin eksikleri

- Programı olan kullanıcı oraya sekmeden ulaşamıyordu.
- İlk ekran bir katalogdu: arama, dört daire, alt başlıklar, uzun liste. Ne
  yapacağına karar vermeden hiçbir şey başlamıyordu.
- Oyun yoktu; "Laboratuvar" gibi iç dil vardı.
- Ezgi tekrarı söyleme işi olduğu hâlde "Kulak" altındaydı.
- Son açılan çalışmaya dönüş yoktu.
- İki ayrı ad kullanılıyordu.

### Rakiplerden ne aldık, neyi almadık

22 Aralık 2026'da herkese açık sayfalardan okundu; uygulamalar satın alınıp denenmedi.
Fiyatlar listeleme sayfasındaki hâlleridir.

| Kaynak | Yaptığı | Bizdeki karşılığı |
|---|---|---|
| [ToneGym](https://www.tonegym.co/exercise/) | Alıştırmaları ve oyunları ayrı tutuyor, 14 oyun, günlük çalışma. [Mağaza sayfası](https://apps.apple.com/app/id6748112656) ayda 13,95 $ ya da yılda 74,99 $ gösteriyor | Oyunlar artık her listede ilk sırada |
| [Foxtune](https://apps.apple.com/app/id6839033226) | Kuş ezgi söylüyor, yanlışlar aralıklı tekrara giriyor | Yanlış yapılan ezgiyi sonraki turda geri getirmek (öneri) |
| [EarMaster](https://apps.apple.com/th/app/id1105030163) | Çok geniş katalog; **ritim** hatası bulma var | Ritim hatası türü (öneri) |
| Simply Sing ([inceleme](https://americansongwriter.com/simply-sing-review/)) | Şarkıdan başlıyor | Tanıdık ezgiyle başlayan ilk ekran |
| Singing Carrots, Yousician ([satıcının kendi blogu](https://singingcarrots.com/blog/yousician-vs-singing-carrots/)) | Şarkı ve ders yolu; iddialar satıcıya ait | Doğrudan alınmadı |

**Birebir "bilinen ezgide hatalı notayı bul" oyunu sunan bir uygulama bulamadım.**
Bu, olmadığını kanıtlamaz. Yakın örnekler:

- [NIDCD Distorted Tunes Test](https://www.nidcd.nih.gov/tunestest/take-distorted-tunes-test):
  26 bilinen ezginin doğru çalınıp çalınmadığını sorar. Kullanıcıların
  [şikâyeti](https://metafilter.com/153003/Test-Your-Sense-of-Pitch) ezgiyi
  tanımayınca testin haksızlaşması. Bizde bu yüzden "Doğrusunu dinle" var.
- [Baylor kulak eğitimi kitabı](https://openbooks.library.baylor.edu/eartraining/?p=735)
  hata bulmayı ders yöntemi olarak kullanıyor.
- [1998 tarihli bir çalışma](https://journals.sagepub.com/doi/abs/10.2307/3345550)
  hata bulma çalışmasının kısa vadede geliştirdiğini, ritim hatalarının perde
  hatalarından kolay bulunduğunu bildiriyor.

### Yeni ekran

1. Üstte **Programım | Serbest çalışma**. Varsayılan Programım; program kaybolmaz.
2. **Hemen oyna**: Yanlış notayı bul.
3. **Ne yapmak istersin?** Dört kart: Dinle ve bul · Ritim tut · Sesini çalıştır ·
   Sınava hazırlan. Her kart kısa bir listeye gider: önce oyunlar, en sonda
   "Deneme aşamasında" olanlar.
4. Varsa bekleyen tekrar ve son açılan üç çalışma.
5. Arama en altta, "Tüm egzersizler" içinde.

Mevcut renkler, yazı ve kart düzeni korundu.

## 7. "Yanlış notayı bul" nasıl çalışıyor

- Ezgi çalar, numaralı notalar sırayla yanar. **Tek** nota değişmiştir; ilk nota
  ve çok kısa notalar hiç değişmez.
- Cevap ezgi sonuna kadar duyulunca açılır. Notalar cevaptan önce birbirinin
  aynısı görünür; renk ya da yükseklik ipucu vermez.
- Cevaptan sonra "10. ses hatalıydı, Re yerine Re♭ çalındı: yarım ses pes" yazar,
  ezginin çizgisi görünür, iki hâli de dinlenir.
- Doğrusunu önceden dinleyen cevap "yardımlı" sayılır.
- Zorluk: 1 belirgin sapma, 2 yakın sapma, 3 tona uyan hata, 4 uzun ezgi ve ince
  hata. Yardımsız 5/6 sonraki zorluğu açar (**taslak ölçüt, eğitimci bakmalı**).
- Aynı ezgi her seferinde başka notadan, başka tonda gelir.
- Puana, seriye ya da program ilerlemesine karışmaz; yalnız çalışma günü sayılır.

**Ezgiler ve haklar.** 34 ezginin her biri herkese açık bir nota sayfasından elle
yazıldı, sayfa ve sürüm numarası kodda duruyor. Hepsi geleneksel ya da bestecisi
1946'da veya daha önce ölmüş eserler. Hazır kayıt, düzenleme veya söz kullanılmadı. Millî marşlar bilerek dışarıda.
Bir müzisyen henüz dinlemedi.

**Eksik: Türk ezgileri.** Üsküdar'a Gider İken ve benzerleri için güvenilir,
herkese açık nota bulamadım; hafızadan yazmak "hatalı doğru" ezgi riski taşır.
Eğitimcinin 10 türkü/çocuk şarkısı yazması en değerli sonraki içerik.

### Aynı ezgi listesiyle yapılabilecek oyunlar

| Oyun | Kullanıcı ne yapar | İş |
|---|---|---|
| Ritmi bozuk nota | Uzunluğu değişen notayı bulur | Küçük |
| Hangi ezgi? | İlk 3–5 notadan tanır | Küçük |
| Eksik nota | Susan yere gelen notayı üç seçenekten seçer | Orta |
| Ezgiyi sırala | Karışık parçaları sıraya dizer | Orta |
| Aynı mı, farklı mı? | İki çalışı karşılaştırır; en kolay giriş | Küçük |
| Arkadaşa sor | Aynı soruyu arkadaşına gönderir; mevcut düello altyapısı | Orta |

## 8. Önerilen sıra

1. Oyunu ve yeni ekranı telefonda dene; eğitimci 34 ezgiyi dinlesin.
2. ~~Yanlış cevapta "Senin seçtiğin / Doğrusu" karşılaştırması~~ (yapıldı).
3. Program ezgilerinde piyano sesi.
4. "Yeni:" adımlarına kısa tanıtım.
5. Dört olaylık kullanım ölçümü (karar ve gizlilik metni gerekir). Bu olmadan
   kullanıcı tutma etkisi bilinemez.
6. 10 Türk ezgisi ve "ritmi bozuk nota".
7. Seviye 6'yı bölme, derece tekrarları, seviye 17 sonrası paket.
8. Ses işlerini arka plana taşıma ve büyük dosyaları bölme.

## 9. Doğrulanmayanlar

- Gerçek telefonda ses, gecikme ve Bluetooth denenmedi.
- Simülatörde (iPhone 17) yeni sekme, oyunun ilk sorusu ve koyu temada "Ritim
  tekrarı" denendi. Turun tamamı ve öteki ekranlar yalnız testte görüldü; ses
  kulakla dinlenmedi.
- Zorluk sıralaması ve 5/6 ölçütü gerçek öğrenciyle sınanmadı.
- Kullanıcı tutma etkisi ölçülmedi; öneriler gerekçeli tahmindir.
