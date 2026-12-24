# Tek tema: bütün egzersizler için refactor planı (TEMA-01)

24 Aralık 2026. Durum: **tema ve renkler onaylandı, T1–T6 kodlandı.** Telefon, mikrofon ve eğitimci kontrolleri açık. Kullanıcı: "seçtiğim ayarlar
güzel. sadece mavi renk hâkim olmasın genel olarak. sonra değişebiliriz rengi ama tema uygun".
Tıklanabilir çalışma: [design-exports/tema-butunluk-2026-12-24](../../design-exports/tema-butunluk-2026-12-24/index.html)
(ses için `design-exports` sunucusuyla açılır; kullanıcının piyano kayıtlarını içerdiği için yayınlanmaz).

## 1. Özet

Ritim ailesi mavi sahnede çalışıyor; öbür egzersizlerin çoğu boş beyaz sayfada ayrı ayrı
çizilmiş. Öneri tek cümle:

> **Sahne aynı, nesne farklı.** Başlık, mavi sahne, yazının yeri, şıklar ve alt düğme her
> egzersizde aynıdır. Sahnenin içinde her aile kendi nesnesini taşır.

Taramada (390 ve 320 px, açık ve koyu tema) çıkan ana farklar:

1. **Üç ayrı başlık var.** `ExerciseHeader`, `TopBar` ve soru ekranının noktalı başlığı.
2. **Dinlemek için beş ayrı düğme var:** alttaki büyük düğme, ortadaki büyük disk, aynı diskin
   küçülmüş hâli, sayfanın üstündeki düğme ve düz yazı ("Ezgiyi dinle").
3. **Aynı egzersizin iki tasarımı var.** Ritim diktesi Egzersizler'den açılınca jöle sahnesinde,
   programdan açılınca eski çizgili ekranda. Ezgi diktesi de iki ayrı kodla yaşıyor.
4. **Dolu ekranlar sığmıyor.** Son seviyenin karma turunda on şık var; 390 px'te bile kaydırmak
   gerekiyor. 320 px'te "tam ses mi, yarım ses mi" şıkları kesik başlıyor.
5. **Doğru ve yanlış üç dille anlatılıyor:** sahnede renk ve işaret, soruda kırmızı-yeşil kart,
   ezgi tekrarında yalnız yazı.
6. **Koyu temada sahne açık temadaki mavinin aynısı.** Koyu sayfada fazla parlak duruyor.

## 2. Mavi

| | Bugün | Önerilen "Yumuşak" | Koyu temada |
|---|---|---|---|
| Sahne ve ana düğme | `#2458BB` | `#3A6CC4` | `#2F5AA6` |
| Sahnenin zemini | `#17449B` | `#2C59A8` | `#234784` |
| Açık daire, uyuyan nesne | `#5C86D6` | `#7CA0E2` | `#6488CB` |
| Mavi yazı ve ince çizgi | `#2458BB` | `#2A5BB2` | `#9CC2FF` (aynı) |

Kontrast (4,5 ve üstü geçer): beyaz yazı sahnede 5,1, açık dairenin üstünde 4,6; mavi yazı açık
mavi zeminde 5,3. Açık dairenin saydamlığı 0,22'den 0,16'ya iner.

- Bu mavi gerçek ekranlarda, geçici kopyada ve **yalnız açık temada** denendi. Koyu tema sahnesi
  şimdilik yalnız tıklanabilir çalışmada var. Sahnedeki **buz rengi küçük yazı 4,2'ye
  düştü ve erişilebilirlik testi kırıldı**; yazı beyaz yapılınca test geçti. Yani renk ve bu
  yazı birlikte değişmeli.
- Yalnız iki sabiti değiştirmek yetmiyor: Bugün kartı, Gelişim kartı ve ortadaki çal düğmesi
  rengini "yazı mavisi"nden alıyor ve koyu kalıyor. T1'de dolgu ve yazı rolleri ayrılır.
- Toplu bul-değiştir yapılmaz: La notasının rengi de `#2458BB` ve o değişmez.
- `DESIGN.md` aynı dilimde güncellenir. Tanıtım sitesi ayrı iştir, bu plana girmez.

### Aile renkleri (kullanıcı kararı: mavi hâkim olmasın)

Sahne, ana düğme, ilerleme çubuğu ve etiketler ailenin tonunu alır. Açıklık ve doygunluk
maviye yakındır, yalnız ton değişir. Yeşil, sarı ve kırmızı aile rengi olmaz; onlar sonucu anlatır.

| Aile | Sahne (açık / koyu) | Durum |
|---|---|---|
| Ritim, alkış, ritim diktesi, ölçü | Mavi `#3A6CC4` / `#2F5AA6` | T1, uygulamada |
| Söyleme, ısınma, parti dersi, ses aralığı, mikrofon testi, kısa cümle | Mürdüm `#925483` / `#77446B` | T1 ve T5, uygulamada |
| Yön, ezgi çizgisi | Petrol `#227486` / `#1F6373` | T2, uygulamada |
| Aralık, akor, dizi, derece | Menekşe `#6D60B8` / `#574C9A` | T2, uygulamada; akor T3'te |
| Ezgi diktesi, yanlış nota | Kil `#92614A` / `#7A4F3B` | T4, uygulamada |

Renkler sonradan değişebilir: hepsi `lib/app/ui/stage_tone.dart` içinde, tek yerde durur.
Egzersiz dışındaki ekranlarda bir ekranda en çok bir büyük mavi yüzey olur.

## 3. Ortak dil

**Ekranın sırası hep aynı:** başlık (geri, tür, ad, bilgi) → ilerleme → durum etiketleri →
sahne → şıklar ya da klavye → tek ana düğme.

- **Soru sahnenin içinde**, üstte ve beyaz. Altında en çok bir kısa satır.
- **Alt düğme durumu söyler:** Dinle → Çalıyor… → Tekrar dinle → Sonraki. Cevaptan sonra solda
  küçük "yeniden dinle" karesi durur. Ritim diktesi bugün böyle çalışıyor.
- **Şıklar:** sütun sayısını şık sayısı ve en uzun ad birlikte belirler. Kısa adlı on şık (derece)
  beş sütun, iki satır olur. "Doğal minör" gibi uzun adlar iki sütunda kalır. Serbest çalışmada
  12 aralık seçilebiliyor; orada bugünkü üç sütun korunur. Yazı 2× iken sütun azalır, sayfa
  kayar, ana düğme altta sabit kalır. Hepsinde aynı olan nota ikonu kalkar.
- **Sonuç:** nane + onay işareti doğru, bal + yön oku kaymış, sönük + kapalı ağız kaçmış. Yanlış
  şıkkın kartı kırmızı kalır, sahnede kırmızı kullanılmaz. Renk hiçbir yerde tek başına kalmaz.
- **Ortak malzeme:** beyaz ve buz gövde, solda ışık, küçük yüz, koyu zemin, açık yarım daire.

**Bugünkü düğmeler kaybolmaz:**

| Bugün | Yeni yeri |
|---|---|
| "Otomatik çal" | Başlıktaki bilgi sayfasında ayar; ilk turda sahnede bir kez hatırlatılır |
| Rota çubuğu ("Adım 1/3 · Sırada: Nefes · Atla") | Ana düğmenin altında aynen kalır |
| "Bu adlar ne demek?" | Sorunun altındaki kısa satırın yerinde, sahnede bağlantı |
| "Senin seçtiğin / Doğrusu" | Yanlış cevapta sahnenin koyu zemininde iki düğme (örneklerin yeri) |
| "Örnek" düğmeleri | İlk cevaptan önce aynı koyu zeminde |

Bunlardan yalnız örnek düğmeleri tıklanabilir çalışmada çizildi; öbürleri T2'de doğrudan uygulamada çizildi.

| Aile | Nesne | Çalarken | Cevaptan sonra |
|---|---|---|---|
| Ritim, alkış, ritim diktesi, ölçü | Jöle ve top (var) | Top seker | Renk ve işaret |
| Yön, ezgi çizgisi, tam/yarım ses | Balon | Çalan balon titreşir | Gerçek perdesine çıkar |
| Nota, aralık, akor, dizi, yürüyüş, derece, kaç ses | Fener | Çalan fener yanar | Perdesine asılır, aradaki mesafe sayılır |
| Ezgi diktesi, yanlış nota | İpte boncuk | Boncuk zıplar | İp ezginin şeklini alır |
| Söyleme, ısınma, ezgi tekrarı | Jöle basamak (koroda var) | Dolu: piyano | Boş: sıra sende |
| Nefes | Bugünkü halka | Değişmez | Değişmez |

**Cevabı ele vermeme kuralı.** Cevaptan önce bütün nesneler aynı boyda ve aynı yükseklikte
durur. "Kaç ses" ve akorda tek kapalı fener yanar, çünkü sayı cevabın kendisidir. Ölçü sorusunda
güçlü vuruş işaretlenmez. Seviye kontrolü, deneme sınavı ve düelloda sahne yeni ipucu eklemez.

## 4. Envanter

| Egzersiz | Dosya | Bugün | Hedef | Dilim |
|---|---|---|---|---|
| Ritim tekrarı | `features/rhythm_imitation/rhythm_imitation_screen.dart` | Sahne, kendi kopyası | Ortak sahne | T1 |
| Alkışla ritim | `trainer/koro/clap_rhythm.dart` | Sahne | Renk | T1 |
| Ritim diktesi | `trainer/koro/rhythm_dictation_screen.dart` | Sahne | Renk | T1 |
| Koro ısınması, parti dersleri | `choir/app/choir_warm_up_screen.dart`, `part_lesson_screen.dart` | Sahne | Renk | T1 |
| Ritim diktesi (program) | `trainer/learn/dictation_pages.dart` | Eski çizim, düğme üstte | Jöle, aynı ekran parçaları | T2 |
| Yön, üç notalık ezgi, tam/yarım ses | `trainer/learn/listen_choice_screen.dart` | Disk, boş sayfa | Balon | T2 |
| Derece, dizi seçimi, karma tur | aynı dosya | Disk küçülüyor, şıklar taşıyor | Fener, on şık iki satırda | T2 |
| Ölçüyü tanı | aynı dosya | Disk | Jöle | T2 |
| Nota, aralık, akor, dizi, yürüyüş (ders, serbest, tekrar, seviye testi) | `trainer/quiz/quiz_view.dart` | Noktalı başlık, disk, süre halkası | Fener; süre sahnenin zemininde | T3 |
| Ders anlatımı | `trainer/learn/lesson_flow.dart` | Kart ve maskot | Ortak başlık, örnek sesler sahnede | T3 |
| Ezgi diktesi (iki ekran) | `trainer/learn/dictation_pages.dart`, `trainer/koro/dictation.dart` | İki ayrı kod | Boncuk, tek görünüm | T4 |
| Yanlış notayı bul | `trainer/koro/wrong_note_screen.dart` | Disk + numara düğmeleri | Boncuklar sahnede, dokunulur | T4 |
| Kaç ses | `trainer/koro/voice_count.dart` | Disk | Fener | T4 |
| Ses ısınması | `trainer/prepare/warm_up_screen.dart` | Çizgi grafik | Jöle basamak | T5 |
| Tek ses | `trainer/sing/sing_note_station_screen.dart`, `trainer/learn/pitch_sing_card.dart` | Beyaz kartta halka | Noktalar sahnede (kullanıcı seçti) | T5 |
| Ses aralığı | `trainer/koro/range_test.dart` | Kendi düzeni | Ortak başlık ve sahne | T5 |
| Nefes | `trainer/prepare/breath_screen.dart` | Ortak başlık, parçacık halkası | Yalnız renk | T1 |
| Mikrofon testi, kısa cümle | `trainer/prepare/mic_check_screen.dart`, `trainer/learn/phrase_lesson_screen.dart` | Boş sayfa | Ortak başlık ve yerleşim | T5 |
| Ezgi tekrarı | `trainer/koro/melody_echo.dart` | Beyaz grafik, sinüs örnek | Koro planındaki **J2** | J2 |
| Koro nabzı, rehberli blok, prova ısınması | `choir/app/pulse_screen.dart`, `guided_block_screen.dart`, `rehearsal_warm_up_screen.dart` | Metin ve sayaç | Ortak sahne | T6 |
| Eser takibi, kayıt | `choir/app/practice_screen.dart`, `take_screen.dart` | Ayrı düzen | Koro planındaki **J3** | J3 |
| Tur sonucu, seviye kontrolü, sınav, düello | `trainer/learn/listen_result.dart`, `session_end.dart`, `package_flow.dart`, `trainer/exam/`, `trainer/ranking/duel_screen.dart` | Kart yığını | Ortak sonuç düzeni | T6 |
| Bugün, Egzersizler, Gelişim | `trainer/home/home_shell.dart`, `trainer/koro/koro_hub.dart`, `trainer/stats/` | Kart düzeni iyi | Renk (T1); listede anlamsız kırmızı ikonlar kalkar | T6 |

`lib/main.dart`'tan içe aktarma zinciri izlendi. `lib/features` altından yalnız ritim ekranı ve
onun açtığı kısa kavram metni (`learning/micro_lesson_screen.dart`, "Puls kavramı") uygulamaya
giriyor; kavram metni T6'da ortak yazı ve renge geçti. Eski mor ana sayfa, aralık, ezgi ve beceri
haritası ekranları zincirde yok ve plan dışında. Silmek ayrı karar ister.

## 5. Dilimler

Her dilim tek başına yayınlanabilir. Ölçüm, soru üretimi, puan, geçme ölçütü ve kayıt biçimi
hiçbirinde değişmez.

| Dilim | İçerik | Asıl risk |
|---|---|---|
| **T1 Renk ve iskelet** | Yeni mavi, dolgu/yazı ayrımı, koyu tema sahnesi, ortak ekran iskeleti; sahneli beş ekran buna geçer | Renk bütün uygulamaya değer |
| **T2 Dinle ve seç** | Programın yedi tur türü + eski ritim diktesi; balon ve fener çizimi | En çok kullanılan ekran; uzun soru ve on şık |
| **T3 Soru ekranı (kodlandı)** | Beş beceri, ders, serbest çalışma, tekrar, seviye testi | Büyük dosya (1787 satır), süreli soru, klavyeli cevap |
| **T4 Dikte ve oyun (kodlandı)** | Ezgi diktesi, yanlış nota, kaç ses; boncuk | Sahnede dokunulan boncuk ekran okuyucuya düğme olarak görünmeli |
| **T5 Ses (kodlandı)** | Isınma, tek ses, ses aralığı, mikrofon testi, kısa cümle | Mikrofonlu ekranlar gerçek telefonda denenmeli |
| **T6 Sonuç ve çerçeve (kodlandı)** | Tur sonucu, kontrol, sınav, düello, koro nabzı, listeler | Sonuç metinlerinin anlamı korunmalı |

**Sıranın gerekçesi:** T1 her şeyin zemini. T2 tek dosyayla yedi egzersizi değiştiriyor, en büyük
görünür kazanç orada. Koronun J2–J5 dilimleri ayrı onayını korur; T1 onlara da zemin olur.

**Kod tarafı:** `JellyColors` açık ve koyu değerleri olan sahne renklerine dönüşür; `JellyStage`
ortak kalır. Üstüne başlık, sahne, şık ve alt düğmeyi dizen tek iskelet gelir. Her nesne ayrı bir
çizim dosyasıdır; yalnız gösterir, süre ölçmez, karar vermez. Hareket durunca çizim de durur.

**Her dilimin kabul ölçütü:**

- 320 ve 390 px, yazı 1× ve 2×, açık ve koyu, Türkçe ve İngilizce ekran turu; taşma yok. T2 için en
  dar durum: 320 px'te rota çubuğu, örnek düğmeleri ve uzun soru birlikte.
- Cevaptan önceki görüntü farklı doğru cevaplarda aynı (yeni test: cevap sızmaz).
- Kontrast testleri geçer; hareketi azalt açıkken zıplama ve salınım yok.
- Var olan düğme anahtarları korunur; format, analiz ve bütün testler temiz.
- Telefonda kare hızı ve ses-hareket uyumu ayrıca denenir; test bunun yerine geçmez.

## 6. Kararlar

1. **Mavi: "Yumuşak"** ve aile renkleri. Karar verildi, renk sonradan değişebilir.
2. **Çalma düğmesi: altta** (sayfada seçili ayar onaylandı). Gerekçe: 3 Aralık'ta ortadaki diski sen seçmiştin. Altta olması seçildi, çünkü
   beğendiğin ritim ekranları böyle çalışıyor ve bütünlüğü bozan şeylerden biri bu fark. Disk
   sahnenin koyu zemininde de iyi duruyor, ama nesneye daha az yer bırakıyor. Sayfada
   iki hâli de var.
3. **Nesneler:** balon, fener ve boncuk temayla birlikte onaylandı ("tema uygun").

## 7. Sınırlar

- "Bugün" görüntüleri gerçek koddan test ortamında çizildi; telefon görüntüsü değildir.
- Sınav, düello, seviye testi ve mikrofon testinin yalnız ilk ekranı görüldü; sonuç adımları
  koddan okundu.
- Görüntülerde ♭ ve ♯ yerine kutu çıkıyor: uygulamanın yazı tiplerinde bu işaretler yok, telefon
  kendi yazı tipinden tamamlar. Telefonda hata olduğu görülmedi.
- Çalışmadaki sesler kulakla kontrol edilmedi. Yeni nesnelerin öğrenmeye etkisi ölçülmedi.
