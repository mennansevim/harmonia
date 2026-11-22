# Maskot kadrosu — 30 öneri (MASCOT-09)

Durum: **öneri**. Kodda yalnız varsayılan kuş (Vocalart / LoveBird, ücretsiz)
kayıtlı. Aşağıdakilerin hiçbirinin çizimi yok; çizimi gelmeyen karakter
`mascotCharacters` listesine eklenmez (placeholder yok).

Kullanıcı tipine göre 10 karakterlik kadro (öğrenci, yetişkin, şef, komik)
ve her birinin duruşları: `MASCOT_PERSONAS.md`.

## Her karakter için gereken çizimler

`assets/mascot/characters/<id>/` altında, varsayılan kuşla aynı adlar:

| Tür | Dosyalar | Zorunlu mu |
|---|---|---|
| Duruş (PNG, şeffaf) | `sarki dinle sef kitap studyo kupa nefes kalp buyume` (9 adet) | Evet |
| Klip (animasyonlu WebP, 320 px) | `anim/01_off_pitch 02_good_pitch 03_your_turn 04_listen 05_hello 07_celebrate` | Hayır, eksik klip yerine duruş gösterilir |
| Alkış iskeleti | `clap/body.webp wing_l.webp wing_r.webp` + kanat pivotları | Hayır, yoksa alkış ekranında eller gösterilir |

Tasarım kuralları (Masko deneyiminden):

- Tam iki kol/kanat/pati. Mikrofon kulaklığın üstünde, elde değil
  (elde mikrofon = üçüncü uzuv hatası).
- Kanat/kol gövdenin önüne geçmesin; Masko orada uzvu ele çeviriyor.
- Hepsi özgün karakter olmalı. Bilinen bir çizgi film, oyun ya da marka
  karakterine benzememeli.
- Her karakterde bir müzik aksesuarı olsun (kulaklık, nota, enstrüman). Uygulamanın konusu böylece tek bakışta okunur.

## Öneriler

Kimlik (`id`) kalıcıdır, mağaza ürün kimliği `vocalart.mascot.<id>` olur.
Fiyat kademesi yalnız öneri: **S** basit, **M** standart, **L** özel/sezonluk.

### Kuşlar ve uçanlar

| # | id | Ad (TR / EN) | Görünüm ve müzik aksesuarı | Kişilik | Kademe |
|---|---|---|---|---|---|
| 1 | `owl` | Bilge / Sage | Toparlak baykuş, yuvarlak gözlük, kulaklık | Sakin öğretmen, solfej meraklısı | M |
| 2 | `canary` | Sarı / Sunny | Limon sarısı kanarya, minik kulaklık mikrofonu | Neşeli, hep mırıldanır | S |
| 3 | `penguin` | Frak / Tux | Penguen, papyon, şef çubuğu (kanatta değil, yanında) | Ciddi koro şefi, içten içe komik | M |
| 4 | `flamingo` | Pembe / Flamo | Tek ayak üstünde flamingo, kulaklık | Zarif, nefes egzersizi uzmanı | M |
| 5 | `parrot` | Tekrar / Echo | Rengarenk papağan | Duyduğunu tekrar eder, ekolama derslerinin yıldızı | M |
| 6 | `bat` | Yankı / Sonar | Mor yarasa, büyük kulaklar, kulaklık | Gece kuşu, kulağı çok keskin | M |
| 7 | `bee` | Vız / Buzz | Tombul arı, anteninde nota | Hep "mmm" diye hum yapar | S |

### Kara hayvanları

| # | id | Ad (TR / EN) | Görünüm ve müzik aksesuarı | Kişilik | Kademe |
|---|---|---|---|---|---|
| 8 | `fox` | Tilki / Foxy | Turuncu tilki, kulak üstü kulaklık | Kurnaz, ritim oyunlarını sever | M |
| 9 | `cat` | Mırnav / Purr | Gri kedi, kuyruğu sol anahtarı kıvrımında | Kendinden emin, mırlayarak ısınır | M |
| 10 | `bear` | Bas / Basso | Kahverengi ayı, kalın kaşlar | Kalın ses, bas partisinin dostu | M |
| 11 | `bunny` | Zıp / Hop | Beyaz tavşan, uzun kulaklara geçmiş kulaklık | Enerjik, tempo tutar | S |
| 12 | `hedgehog` | Diken / Spike | Kirpi, dikenleri saç gibi | Rock ruhlu ama yumuşak kalpli | M |
| 13 | `panda` | Pofuduk / Bamboo | Panda, bambudan flüt yanında | Yavaş ve sabırlı, nefes çalışmaları | M |
| 14 | `sloth` | Yavaş / Lento | Tembel hayvan, gülümseyen | "Acele etme" der, adagio uzmanı | S |
| 15 | `raccoon` | Rakun / Bandit | Göz bandı deseni, DJ kulaklığı | Gizli prova yapar, sürpriz sever | M |
| 16 | `elephant` | Hortum / Trumpet | Mini fil, hortumu trompet gibi | Güçlü ses, yüksek perdelere çıkar | L |
| 17 | `frog` | Vrak / Croak | Yeşil kurbağa, gırtlağı balon | Koro hâlinde vraklar, armoni sever | S |

### Deniz (okyanus temasına uyumlu)

| # | id | Ad (TR / EN) | Görünüm ve müzik aksesuarı | Kişilik | Kademe |
|---|---|---|---|---|---|
| 18 | `whale` | Mavi / Melo | Bebek balina, çıkardığı su notalara dönüşür | Uzun notaların ustası | L |
| 19 | `dolphin` | Fırfır / Flip | Yunus, kulaklık | Yüksek perde, oyunbaz | M |
| 20 | `octopus` | Ahtapot / Octo | Ahtapot, tek kolunda baget (8 kol değil, 2 kolu var gibi tasarlanmalı) | Çok yönlü, akor seslerini ayırır | L |
| 21 | `seal` | Fok / Sealy | Fok, burnunda nota dengeler | Alkış ve ritim uzmanı | M |
| 22 | `turtle` | Kaplum / Shelly | Kaplumbağa, kabuğu davul gibi | Sabır, düzenli çalışma | S |
| 23 | `jellyfish` | Işıl / Glow | Parlayan denizanası, şemsiye gövdesi | Hafif ve süzülen, legato | M |

### Hayal ürünü

| # | id | Ad (TR / EN) | Görünüm ve müzik aksesuarı | Kişilik | Kademe |
|---|---|---|---|---|---|
| 24 | `dragon` | Ejder / Ember | Minik ejderha, nefesi ateş değil nota | Güçlü nefes, cesaret verir | L |
| 25 | `robot` | Bip / Beep | Yuvarlak robot, ekranında dalga formu | Ölçüm meraklısı (ama skor vermez) | L |
| 26 | `cloud` | Pamuk / Puff | Bulut karakter, içinden nota yağmuru | Yumuşak ses, rahatlama | M |
| 27 | `star` | Yıldız / Twinkle | Beş köşeli yıldız, minik kollar | Sahne heyecanı, performans | M |
| 28 | `ghost` | Hayalet / Boo | Sevimli hayalet, ince kulaklık | Utangaç ama sesi güzel, çekingenlere eşlik | M |
| 29 | `mushroom` | Mantar / Shroom | Benekli mantar şapkası | Orman korosu, ekip çalışması | S |
| 30 | `yeti` | Kar / Yeti | Beyaz pofuduk yeti, atkı | Dağ yankısı, aralık çalışmaları | L |

Sezonluk dönüşüm olarak varsayılan kuşa kostüm de yapılabilir: yılbaşı atkısı,
yaz gözlüğü, bayram kıyafeti. Bunlar ayrı `id` ile ayrı karakter olarak kaydedilir.

## Kodda ne hazır, ne eksik

Hazır olanlar:

- `lib/trainer/ui/mascot_characters.dart`: karakter kaydı, `currentMascot`,
  sahip olunmayan ya da bilinmeyen seçimde varsayılana dönüş.
- `TrainerStore.mascotId` kaydedilir. Sahiplik (`attachMascotOwnership`)
  yalnız bellekte tutulur, sunucu doğrulamalı olmalıdır.
- Ayarlar → "Maskot karakteri" seçicisi. Kilitli karakter seçilemez.

Eksik olanlar (ayrı kullanıcı kararı ister):

- Mağazada karakter başına tek seferlik (non-consumable) ürün.
- Sunucu tarafında doğrulama: `verify-subscription` yalnız aboneliği doğrular.
  Karakter sahipliği için bir tablo ve `my_mascots()` gibi bir RPC gerekir.
- `MascotShop.salesEnabled = false`, yani hiçbir şey satılmıyor.

Karar (2026-11-20, kullanıcı): her karakter ayrı satılır, Premium
karakterleri açmaz.
