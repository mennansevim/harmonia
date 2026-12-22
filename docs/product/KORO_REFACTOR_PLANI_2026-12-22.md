# Koro modülü refactor planı

**Tarih:** 2026-12-22 · **Kod:** KORO-REF-01 · **Durum:** F0, F1 ve F2 kodlandı (kullanıcı onayı 2026-12-22). F2'nin sunucu değişikliği 2026-12-22'de kullanıcı onayıyla **canlıya alındı**; uygulama tarafı TestFlight 1.0.62'de. Üçünün de gerçek cihaz denemesi, F1'in prova odası ve eğitimci kapısı açık. F3–F5 öneri, onaylanmadı.

**Not:** §1–§5 ve kod satırı bağlantıları F0 ve F1 öncesini anlatır.

**Dayanak:** koro kodunun ve sunucu şemasının okunması (`fb70627`), önceki koro planları ve YouTube'daki koro ısınma/prova videoları.

## 1. Kısa özet

Kurduğun mimari sağlam ve kalıyor. Ödev → kayıt → partisyon şefi → şef akışı, yetki kuralları ve koronun kendi Drive'ı bu planın temeli. Eksik olan, bunun çevresindeki **düzenli koro hayatı**: prova, ortak eser listesi, sezon, yoklama ve duyuru. Bir de şefin elinde hiç araç yok; ısınmalar da neredeyse tamamen sessiz metin.

Plan dört şeyi değiştirir:

1. **Bilgi güncel kalır.** Bugün koro verisi çoğu sekmede kendiliğinden yenilenmiyor.
2. **Ses açma gerçekten ses çıkarır.** Piyano kalıbı çalar, yarım ses yukarı taşır, koro tekrar eder. Korist evde tek başına, şef provada bütün koroyla kullanır.
3. **Modül prova etrafında toplanır.** Eserler, prova planı, ödev ve ısınma birbirine bağlanır.
4. **Büyük dosyalar parçalanır**, ama davranış değişmeden ve adım adım.

**Önerilen ilk iş:** F0 (güncel veri ve ödev düzeltme), hemen ardından F1 (sesli ısınma). İkisi de sunucu değişikliği istemez. (İkisi de 2026-12-22'de kodlandı.)

"Baştan tasarla" isteğini **akışın ve ekran düzeninin** yeniden tasarımı olarak ele aldım. Renk, yazı tipi, kart dili, küre ve kuş, 12-18 tarihli "tasarım aynı kalsın" kararına uygun olarak değişmiyor.

## 2. Bugünkü mimaride korunanlar

| Parça | Neden kalıyor |
|---|---|
| Kayıt akışı: korist → partisyon şefi → şef | Şefin dinleme yükünü azaltıyor; kuralları testli. |
| Yetki: `choir_access.dart` ile sunucudaki RLS | Aynı kural iki yerde, ayrı testlerle kilitli. Her yeni veri ikisine de eklenir. |
| Supabase + koronun kendi Drive'ı (ADR-041) | Dosyalar koroda kalıyor. Drive klasörleri zaten `Eserler/<Eser>` düzeninde. |
| Önce cihaz + `.resonia` paketi (ADR-036) | Sunucusuz koro da çalışıyor. |
| Genel `choir_items` tablosu | Yeni tür eklemek kolay; eski sürümler tanımadığı türü atlıyor. |
| Ölçüm sınıfları A/B/C, puansız rehberli bloklar | Yanlış puan üretmiyor. |
| 52 haftalık program | İçerik kaynağı. Bu plan onu şefin takvimine bağlar. |
| Mevcut ısınma ve "al 4 · tut 2 · ver 6" | Nefes ekranına dokunulmaz. Isınmanın içeriği ve kişisel taraftaki davranışı değişmez; koro aynı kalıpları kullanır. |

## 3. İhtiyaçlar ve eksikler

### Şef

| İhtiyaç | Bugün | Eksik | Faz |
|---|---|---|---|
| Koroyu ısıtmak | Şefin sekmelerinde Egzersiz yok ([choir_mode.dart:38](../../lib/choir/app/choir_mode.dart)) | Prova ısınması, hazır sıra, ton taşıma | F1 |
| Ödevi düzeltmek | Yalnız yeni ödev açılıyor | Düzenleme, kapatma, silme | F0 |
| Aynı eseri yeniden vermek | MIDI her seferinde yeniden seçiliyor ([assignment_editor.dart:210](../../lib/choir/app/assignment_editor.dart)) | Yüklü MIDI'yi seçme (F0), Eser kaydı (F2) | F0, F2 |
| Repertuarı görmek | Eser adı ödevin içinde serbest metin | Nota, MIDI, kayıt ve ödevi toplayan eser sayfası | F2 |
| Sezonu planlamak | Konser yalnız takvimde tek etkinlik | Sezon başı, konserler, ortak program haftası | F3 |
| Provayı planlamak | Etkinlikte ad, saat, yer, not var ([event.dart:9](../../lib/choir/domain/event.dart)) | Süreli plan, bitiş saati, tekrar, bölüm provası | F3 |
| Kimin geldiğini bilmek | "Geliyorum" cevabı var, yoklama yok | Gerçek katılım | F4 |
| Koroya haber vermek | Yok | Duyuru | F4 |

### Korist ve partisyon şefi

| İhtiyaç | Bugün | Eksik | Faz |
|---|---|---|---|
| Güncel bilgi | F0 öncesi: tam eşitleme koro modu ilk açılınca bir kez (Takvim sekmesi arkada kurulurken), çevrimiçi koro sayfasından geçince ve bazı yazmalardan sonra oluyordu; uygulama öne gelince ya da sekme değişince olmuyordu ([events_screen.dart:35](../../lib/choir/app/events_screen.dart)) | Uygulama öne gelince ve sekme açılınca yenileme | F0 |
| Provadan önce ne çalışacağını bilmek | Ana sayfa son ödevi gösteriyor | "Provaya kadar" listesi | F2, F3 |
| Evde sesini açmak | Üç sesli kalıp; diğer koro ısınmaları yalnız metin | Çalan, kesintisiz ısınma | F1 |
| Zor yeri çalışmak | Döngü seçilen bölümün tamamını döndürüyor ([practice_screen.dart:323](../../lib/choir/app/practice_screen.dart)) | 2–4 ölçü döngüsü | F2 |
| Kendi sesine uygun ton | Isınma kişisel ses grubunu okuyor, korodakini değil ([warm_up_screen.dart:287](../../lib/trainer/prepare/warm_up_screen.dart)) | Koroda tek kaynak | F0 |
| Çok sesli duymak | Yok | Armoni ısınmaları | F5 |
| Hatırlatma | Koroda yalnız festival için | Prova ve ödev hatırlatması | F4 |
| Bölüm provası yapmak (partisyon şefi) | Dinleme sırası var | Kendi grubunun provası ve yoklaması | F3, F4 |

### Kod

- [choir_store.dart](../../lib/choir/data/choir_store.dart) 1.350 satır; veri, dosya, eşitleme, inceleme ve lig aynı sınıfta. `choir_text.dart` 1.391 satır. `lib/choir` toplamı 17.153 satır.
- Her eşitleme koronun bütün verisini baştan çekiyor. Çevrimdışı yapılan işlem için bekleme sırası yok.
- `EventKind` veya `ChoirPart` listesine **yeni değer eklemek eski sürümlerde bütün eşitlemeyi bozar**, çünkü `reqEnum` tanımadığı değerde hata veriyor ([choir_json.dart:42](../../lib/choir/domain/choir_json.dart)).

## 4. Videolardan çıkanlar

**Nasıl incelendi:** altyazılar okundu, bazı bölümlerin görüntüsüne bakıldı. **Ses duyulmadı.** Bu yüzden aşağısı egzersizin *yapısını* anlatır; tını ve doğruluk hakkında hüküm değildir. Bir eğitimci ya da şef onaylamalı.

### Ortak sıra

Okunan koro ısınmaları büyük ölçüde aynı yolu izliyor:

> beden → nefes → dudak titretme/mırıltı → piyanoyla yarım ses yürüyen kalıp → ünlü birliği → **çok sesli akor** → esere köprü

Bugün uygulamada beden basamağı metin, nefes basamağı hazır bir rehber. Yarım ses yürüyen kalıp üç taneyle sınırlı. Akor basamağı ve şefin yönettiği kullanım hiç yok.

### Egzersiz egzersiz karşılığı

| Videoda | Kaynak | Uygulamadaki karşılığı | Faz |
|---|---|---|---|
| Piyano eşliğinde dudak titretme, yukarıdan aşağı | [Roger Hale, ısınma 1](https://www.youtube.com/watch?v=tnJW-8a26OA) | Piyano kalıbı çalar, koro tekrarlar, ton yarım ses yürür | F1 |
| "brrr" zor gelirse "rrr" ya da "zzz" | [Kovankaya, İKSV Koro Atölyesi 3:48](https://www.youtube.com/watch?v=Gho0_H8ouLc&t=228s) | Her kalıpta "zor gelirse" seçeneği | F1 |
| Ünlüden önce "ng", sonra ünlüleri tek çizgide bağlama | [James Davey](https://www.youtube.com/watch?v=2fr5FgkUQRs) | "ng" → a kalıbı | F1 |
| Mi-me-ma-mo-mu dizisi | [Roger Hale](https://www.youtube.com/watch?v=tnJW-8a26OA&t=459s) (akor üstünde) | Ünlü halkası: tek nota çalar, heceler sırayla görünür | F1 |
| Konuşmadan şarkıya geçiş | [Tony Leach](https://www.youtube.com/watch?v=4Yu5uJ-1oIM) | Esere köprü: önce ritimle söyle, sonra tek notada | F1, F2 |
| Diziyi sayıyla söyle, bazı sayıları içinden geçir | [Nathan Dame 14:13](https://www.youtube.com/watch?v=yj9zS6smWZI&t=853s) | "Sessiz sayı": seçilen derece çalmaz ve söylenmez | F1 |
| Her tekrarda yalnız bir şeyi değiştir | [Nathan Dame](https://www.youtube.com/watch?v=yj9zS6smWZI) | Şefin kartında her tekrar için tek odak | F1 |
| Aynı ses sürerken altındaki armoni değişir | [Kovankaya 6:23](https://www.youtube.com/watch?v=Gho0_H8ouLc&t=383s) | "Notanı tut": altta akor değişir, sen aynı notada kalırsın | F5 |
| Birlikte başla; biri beşliye, biri üçlüye gider, bas kalır | [VOCES8](https://www.youtube.com/watch?v=NMxDpUvKpc4) | "Akor kur": partiler sırayla girer | F5 |
| Akorda partiler sırayla yarım ses kayar | [Hale 7:39](https://www.youtube.com/watch?v=tnJW-8a26OA&t=459s), [Music Ministry 101](https://www.youtube.com/watch?v=8AzVuOWF0IM) | "Sırayla kay": sırası gelen parti ekranda işaretlenir | F5 |
| Birlikte in, kendi notanda dur, akor oluşsun | [Leach 11:13](https://www.youtube.com/watch?v=4Yu5uJ-1oIM&t=673s) | "Durağında kal" | F5 |
| Üç sesli kanon | [Kovankaya](https://www.youtube.com/watch?v=Gho0_H8ouLc), [Voices in Harmony](https://www.youtube.com/watch?v=FgUtOHSZJFU) | Kanon: giriş sırası ekranda | F5 |
| Akoru yavaşça açıp kısma | [Hale, dinamik](https://www.youtube.com/watch?v=wXqV47Fsxg0) | Şefin kartında sayılı büyüt–kıs çizgisi | F5 |
| Partiler farklı ritim katmanı alır | [Hale, çok katmanlı](https://www.youtube.com/watch?v=websKwSLxSk) | Prova kartı; ekran yalnız vuruşu gösterir | F5 |
| Partiler tek tek, sonra birlikte | [Gospel SATB](https://www.youtube.com/watch?v=J5Zn4ki_wBo) | Prova planında "partiler → birlikte" adımı | F3 |

### Bilerek almadıklarım

- **"Majör üçlüyü tiz tut" tavsiyesi** ([Hale](https://www.youtube.com/watch?v=436vvPSssoE)). Saf akortta majör üçlü piyanodakinden daha **pestir**. Uygulama bu konuda yön göstermez, şefe bırakır.
- **Aralığı uçlara genişletme.** Leach'te var; evde tek başına riskli. Korist sürümüne girmez.
- **Mikrofonla koro değerlendirmesi.** Aynı anda söyleyen partileri ayırma bu ürünün işi değil.

Koro için Türkçe ısınma videosu, yaptığım aramalarda çok az çıktı; sonuçların çoğu solo şan dersiydi. Bu bir fırsat işareti, pazar ölçümü değil.

## 5. Yeni düzen

Sekme sayısı artmaz. Herkeste en çok beş sekme kalır.

| Rol | Bugün | Önerilen |
|---|---|---|
| Korist | Koro · Ödevler · Egzersiz · Takvim | Aynı sekmeler, yeni Koro ve Egzersiz düzeni |
| Partisyon şefi | + Dinle | Aynı |
| Şef | Koro · Ödevler · Dinle · Takvim · Üyeler | Koro · Ödevler · Dinle · **Prova** · Üyeler |

Şefin **Prova** sekmesi takvimi içine alır; ısınma, plan ve yoklama oradan açılır.

### Koro ana sayfası

Bugün bu sayfa takvimi ve şefte üye listesini sekmelerle birlikte ikinci kez gösteriyor. Yenisi tek soruya cevap verir: **sıradaki prova ne, ona kadar ne yapmalıyım?**

```text
KORİST                              ŞEF
┌──────────────────────────────┐    ┌──────────────────────────────┐
│ Salı 19.30 · Prova           │    │ Salı 19.30 · Prova           │
│ Geliyorum | Belki | Gelemem  │    │ 24 geliyor · 3 belki         │
├──────────────────────────────┤    │ [ Provayı aç ]               │
│ PROVAYA KADAR                │    ├──────────────────────────────┤
│ ○ Gloria, ölçü 12–28         │    │ DİNLEME SIRASI · 6 kayıt     │
│ ○ 5 dakikalık ısınma         │    ├──────────────────────────────┤
│ [ Başla ]                    │    │ BU HAFTANIN ÖDEVLERİ         │
├──────────────────────────────┤    │ Gloria · 14/30 gönderdi      │
│ Duyuru: Salon değişti        │    │ [ Yeni ödev ]                │
├──────────────────────────────┤    ├──────────────────────────────┤
│ Eserler · Kaynaklar · Diğer  │    │ Eserler · Kaynaklar · Diğer  │
└──────────────────────────────┘    └──────────────────────────────┘
```

Ses aralığı tablosu, lig ve festivaller **Diğer** altına iner. Hiçbiri kaldırılmaz. Duyuru, Eserler ve "provaya kadar" kendi fazlarında gelir; boş yerleri gösterilmez.

### Prova ekranı (şef)

```text
┌──────────────────────────────┐
│ Prova · Salı 19.30–21.30     │
│ 10 dk  Isınma          [ ▶ ] │
│ 25 dk  Gloria, ölçü 12–28    │
│        partiler → birlikte   │
│ 15 dk  Ara                   │
│ 40 dk  Yeni eser, okuma      │
│ [ + Adım ]   [ Yoklama ]     │
└──────────────────────────────┘
```

### Prova ısınması (şef, telefon piyanonun üstünde)

```text
┌──────────────────────────────┐
│ Isınma 2/6 · Dudak titretme  │
│                              │
│           Re                 │
│   kadın ve erkek aynı kalıp  │
│                              │
│   [ ½ pes ] [ Tekrar ] [ ½ tiz ]
│ Odak: çene serbest           │
│ [ Sıradaki ]                 │
└──────────────────────────────┘
```

Dört büyük düğme, uzaktan okunur nota adı, otomatik ilerleme isteğe bağlı. Şef piyanoyu kendi çalacaksa **ses kapalı** kullanır ve yalnız sırayı görür. Ekranın kapanmaması gerekir; bunun için paket ya da küçük bir platform kodu eklenir (bugün projede yok).

### Egzersiz sekmesi (korist)

Uzun liste ikiye ayrılır: üstte **Bu hafta** ve **Isınmaya başla**, altta kapalı gruplar hâlinde bütün egzersizler. Var olan hiçbir egzersiz silinmez.

## 6. Isınma motoru

### Kişisel tarafla ortak

Yıllık programdaki kural geçerli: nefes ve ses ısınmasının koro kopyası yapılmaz. Bu yüzden kalıp modeli ve çalıcı **ortak koddur** ve bugünkü üç kalıp (mırıltı, dudak titretme, beş nota) yeniden yazılmaz, aynen kullanılır. Koro yalnız olmayanı ekler: yeni kalıplar, şefin elinde ton değiştirme ve kesintisiz akış. Bu sınırı onaylaman gerekiyor (karar 7).

Mevcut ısınma ekranı koro içinden açıldığında isteğe bağlı bir ses grubu bilgisi alır. Kişisel taraftan açıldığında bugünkü gibi çalışır.

### Ses kaynağı: ilk sürüm için hazırız

Kendi piyano kayıtların `assets/audio/piano/notes` içinde, kullanım iznin kayıtlı. Mevcut çalıcı siyah tuşları komşu kayıttan **yarım ses** kaydırarak üretiyor ([piano_sampler.dart:31](../../lib/trainer/audio/piano_sampler.dart)). Kayıtlar Mi1–Sol5 arasında; bu, yarım ses yürüyen **tek sesli** kalıplar için yeterli.

**Akorlar farklı.** Çalıcı, tek kayıtlardan akor kurmayı bilerek reddediyor ve bütün sesi yapay tona çeviriyor ([piano_sampler.dart:75](../../lib/trainer/audio/piano_sampler.dart)). Bu, "akorlar hazır piyano kayıtlarından çalınır" kararına uygun. Sonuçları:

- **F1** yalnız tek sesli kalıp içerir. Altına akor konmaz, böylece gerçek piyanoyla çalar.
- **F5** akor ister ve senin kararını bekler (karar 1).

### Veri modeli

```dart
// Bugünkü WarmUpPattern bu modele taşınır; ikinci bir model açılmaz.
class SungPattern {
  final String id;
  final WarmUpStage stage;      // beden, nefes, titretme, kalıp, ünlü, armoni, köprü
  final List<PatternNote> notes; // kökten yarım ses uzaklığı + süre; sessiz nota olabilir
  final List<String> syllables; // "mi me ma mo mu"
  final KeyPath path;           // başlangıç, adım (±1), dönüş noktası
  final Map<ChoirPart, List<PatternNote>>? voices; // yalnız F5
  final String focusTr, focusEn, easierTr, easierEn;
  final ReviewState review;     // eğitimci onayına kadar taslak
}
```

`stage` ve `review` yalnız uygulama içindeki içerikte durur, sunucuya yazılmaz; bu yüzden §3'teki eski sürüm sorununu doğurmaz.

### Hangi tondan

- **Korist, evde:** koro içinde ses grubu `ChoirMember.part`'tan gelir. Geçerli ölçülmüş aralık varsa kalıp onun içinde kalır. Ölçülmüş aralık başka ses grubunun aralığıyla değiştirilmez.
- **Şef, provada:** kadın ve erkek bir oktav arayla söyler. Uygulamadaki ses grubu sınırlarına göre beş notalı kalıbın kökü Do4–Sol4, erkeklerde Do3–Sol3 arasında bütün partilere sığar. Bu bir hesap; doğru sınırı şef belirler ve ekranda değiştirebilir.
- Ton kendiliğinden bu sınırın dışına çıkmaz. Korist sürümünde "acı ya da zorlanma varsa dur" notu durur.

### Kesintisiz akış

Bugün rutin her adımı ayrı ekranda açıyor, kişi her seferinde listeye dönüp "Sıradaki"ye basıyor. Yeni oynatıcı adımları tek ekranda sırayla sürdürür. Nefes rehberi ile mevcut ısınma **kendi ekranlarında ve değişmeden** açılır; kapanınca sıradaki adım kısa bir geçişle başlar.

Hiçbir ısınma mikrofon açmaz, puan ya da kayıt üretmez. "Bitti" yalnız adımın geçildiğini söyler.

### F1 içeriği

| Sıra | Egzersiz | Durum |
|---|---|---|
| 1 | Omuz, boyun, çene | Metin var, akışa bağlanır |
| 2 | Nefes rehberi | Var, değişmez |
| 3 | Dudak titretme | Kalıp var; ton yürütme eklenir |
| 4 | Mırıltıdan ünlüye ("ng" → a) | Yeni ses |
| 5 | Mi-me-ma-mo-mu, tek nota | Yeni ses |
| 6 | Beş notalı kalıp | Bağlısı var; kesik söyleyiş ve ton yürütme eklenir |
| 7 | Sessiz sayı | Yeni ses |
| 8 | Eserden bir kalıp: sözü ritimle, sonra tek notada | Metin var; eser bağı F2'de |

Hazır sıralar: korist 5 ve 10 dakika, şef 10–12 dakika. Programdaki prova ısınması da 10–12 dakika.

## 7. Yeni veriler

Uyum kuralı: **yeni bilgi ya isteğe bağlı alan ya da yeni `choir_items` türü olur; var olan listelere yeni değer eklenmez.** Yerel dosya `schema: 1` kalır, yeni listeler mevcut `late()` yöntemiyle eklenir. `.resonia` paketinde yeni anahtarlar isteğe bağlıdır.

| Veri | İçerik | Yazan | Gören | Sunucu |
|---|---|---|---|---|
| **Eser** | ad, besteci, ses dizilişi, MIDI'ler, nota, Drive klasör adı | Şef | Üyeler | Yeni tür `work` |
| **Sezon** | başlangıç, bitiş, konserler, tatil haftaları, programın kaçıncı haftasından başladığı | Şef | Üyeler | Yeni tür `season` |
| **Prova planı** | etkinliğe bağlı süreli adımlar | Şef; bölüm provasında öneri partisyon şefinden | Üyeler | Yeni tür `plan` |
| **Duyuru** | başlık, metin, bitiş tarihi | Şef | Üyeler | Yeni tür `announcement` |
| **Yoklama** | geldi, geç, izinli, gelmedi | Şef; partisyon şefi yalnız kendi grubunda | Kişi kendini, şef herkesi, partisyon şefi grubunu | Yeni tablo + RLS |
| **Etkinlik ekleri** | bitiş saati, ses grupları, seri kimliği | Şef | Üyeler | İsteğe bağlı alan |
| **Ödev ekleri** | `workId`, `closedAt` | Şef | Üyeler | İsteğe bağlı alan |

Dikkat edilecekler:

- `choir_items` satırlarını **bütün üyeler okuyabiliyor**. Prova planına şefin özel notu yazılmaz; özel not cihazda kalır.
- `item_kind` bir Postgres listesi. Dört yeni tür ayrı bir migration ister; kontroller ikinci migration'a yazılır (etkinlikte de böyle yapılmıştı).
- Eski sürüm yeni alanları tanımaz. Eski sürümdeki korist kapatılmış ödevi açık görmeye devam eder; eski sürümdeki şef bir ödevi ya da etkinliği kaydederse yeni alanlar silinir. Bu yüzden F0'dan itibaren şefin uygulaması güncel olmalı.
- Yoklama kişisel veridir. Lig ve sıralamaya girmez, sezon bitince silinir, üye ayrılınca silinir. KVKK metni güncellenmeden açılmaz.
- "Geliyorum" cevabı yoklama sayılmaz; ikisi ayrı gösterilir.

### Ödev düzenleme kuralları

Bugün sunucu, şefin ödevi değiştirmesine de silmesine de izin veriyor. Silinen ödeve gönderilmiş kayıtlar ise öksüz kalır. O yüzden kural uygulamada net olmalı:

Kural ödevin tamamına değil, **kayıt gelen parçaya ve ses grubuna** bakar: kayıt gelmemiş parça, aynı ödevin başka parçasına kayıt gelse de değişebilir ya da çıkarılabilir.

| Değişiklik | Kayıt gelmemişse | Kayıt gelmişse |
|---|---|---|
| Başlık, not, son tarih | Olur | Olur |
| Kayıt süresi sınırı | Olur | Yalnız uzatılır |
| Ses grubu ya da parça ekleme | Olur | Olur |
| Parçanın adı, ses dizilişi etiketi | Olur | Olur |
| Ölçü aralığı, bölüm notu, MIDI, eşlik, söyleyiş (solfej/söz) | Olur; parça yeni kimlik alır, eski "hazırım" işareti ve çalışma basamağı ona sayılmaz | Olmaz; yeni parça eklenir |
| Parça ya da ses grubu çıkarma | Olur | Olmaz; ödev kapatılır |
| Silme | Olur, onayla | Olmaz; **kapatılır**, kayıtlar durur |

Şef kimin gönderdiğini, kaydı henüz dinleyemese de görüyor; kural bu bilgiye dayanır. Sunucusuz koroda ise yalnız şefe ulaşan kayıt dosyaları bilinir; orada silme yerine kapatma kullanılır. Değişiklik koristlere şef koro paketini yeniden paylaşınca gider; silinen ödev ise onların telefonunda kalır, çünkü paket yalnız ekler ve günceller. Uygulama değişiklikten hemen önce eşitler. Sunucu ise F2 migration'ına kadar yalnız ödevin var olduğuna bakar; kapatılmış ödeve eski sürümden kayıt gelebilir. Böyle bir kayıt gizlenmez, dinleme sırasında görünür. Gönderilmemiş taslaklar şefe görünmez. Ödevi ya da parçası değişen taslak silinmez; koristin Ödevler sekmesinde "Gönderilemeyen kayıtların" altında durur, dinlenip silinebilir.

### Eserlere geçiş

1. Uygulama var olan ödev parçalarını ada göre gruplar ve şefe önerir: "5 eser bulundu."
2. Şef birleştirir ya da ayırır, onaylar. **Kendiliğinden birleştirme yok.**
3. Drive klasör adı eserde sabit saklanır. Eser adı değişince yeni klasör açılması sorunu böyle biter.
4. Koristin çalışma basamağı `ödev/parça` yerine `eser + ölçü aralığı` ile tutulur. Eski kayıt okunmaya devam eder, ilerleme kaybolmaz.
5. "Hazırım" işareti ödeve bağlı kalır, çünkü o ödev için verilmiş bir sözdür.

## 8. Kod düzeni

Kural: önce davranış aynı kalarak taşı, mevcut testler **değişmeden** geçsin, sonra yeni özellik ekle.

| Sıra | Parça | Görevi |
|---|---|---|
| 1 | `choir_sync.dart` | Ne zaman çekilir, tek seferde tek istek, hata durumu, son yenileme saati |
| 2 | `choir_media.dart` | Dosya ekleme, indirme, silme |
| 3 | `choir_document.dart` | Yerel belge okuma/yazma |
| 4 | `rehearsal_repo`, `work_repo`, `review_repo`, `community_repo` | Prova; eser ve ödev; kayıt inceleme; lig, aralık, festival |

`ChoirStore` dışa bakan yüz olarak kalır; ekranlar tek seferde değiştirilmez. `choir_text.dart` özellik başına dosyaya bölünür. Her parça, onu kullanan fazda taşınır; ayrı bir "büyük temizlik" fazı yoktur.

**Yenileme kuralı:** koro açılınca, uygulama öne gelince ve sekme değişince; son yenilemenin üstünden 60 saniye geçtiyse. Kayıt alırken ya da parti çalarken yenileme yapılmaz.

**Trafik:** satır satır fark çekmek için silinen kayıtların izi gerekiyor, bugün tutulmuyor. Daha basit yol: koro başına bir **sürüm sayacı**. Sayaç değişmediyse hiçbir şey çekilmez. F2 migration'ına girer.

## 9. Fazlar

Her faz tek başına yayımlanabilir.

### F0 · Güncel ve düzeltilebilir — pilottan önce, sunucu değişikliği yok

- Yukarıdaki yenileme kuralı; "son yenileme" ve çevrimdışı durumu görünür.
- Ödev düzenleme, kapatma, silme; yüklü MIDI'yi yeniden seçme.
- Koro içinde ses grubu tek kaynaktan.
- Ana sayfada yinelenen satırların kaldırılması ve **Diğer** grubu.
- `choir_sync.dart` ayrılması.

**Durum (2026-12-22):** kodlandı, kabul maddeleri testle doğrulandı. Gerçek iki telefon ve gerçek sunucu denemesi açık. Yenileme en sık dakikada birdir; kayıt, çalışma ve şefin dinleme ekranında bekler, ekran kapanınca bir kez okunur. Eşitleme sürerken yapılan değişiklik eski bilgiyle ezilmez.

**Kabul:** başka telefonda açılan ödev, uygulama öne gelince takvime girmeden görünür. Kayıt gelmiş ödev silinemez. Kayıt sırasında yenileme olmaz. Mevcut koro testleri değişmeden geçer.

### F1 · Sesli ısınma — pilottan önce, sunucu değişikliği yok

- Isınma motoru, §6'daki içerik, kesintisiz korist rutini.
- Şefin prova ısınması; Takvim'deki prova kartından ve ana sayfadan açılır.
- Ekranın açık kalması; arama ya da kulaklık değişince durma.

**Kabul:** bütün F1 kalıpları ve tonları gerçek piyano kayıtlarıyla çalar, hiçbiri yapay tona düşmez (test). Tonlar sınır dışına çıkmaz (test). Nefes ekranı ve kişisel taraftaki ısınma aynı davranır; mevcut ısınma testleri değişmeden geçer. **Kapı:** gerçek telefon ve gerçek prova odasında dinleme, şef ya da eğitimci onayı.

**Durum (2026-12-22):** kodlandı, kabul maddeleri testle doğrulandı; kapı açık. Plandan farklar:

- Model `SungPattern` adını aldı ve kişisel ısınmadan taşındı (`sung_pattern.dart`), çalıcı ortak (`pattern_guide.dart`). `stage` ve `review` alanı eklenmedi: içeriğin hepsi taslak ve ekranda öyle yazıyor. `voices` F5'e kaldı. Ton yolu alan değil, `sungKeys` hesabı.
- Korist 5 dakika: beden, nefes, dudak titretme, beş nota. 10 dakika: bunlara "ng" → a, mi-me-ma-mo-mu, kesik beş nota ve sessiz sayı eklenir. Esere köprü süreye sığmadığı için yalnız şefin sırasında; koristte Egzersiz'deki metin olarak durur.
- Şefin sırası 7 adım. Nefes rehberi yok, nefesi şef yaptırır. Kesik söyleyiş ayrı adım değil, beş nota adımında seçenek.
- Piyano tek oktav çalar (iki nota birden kayıttan çalınamaz). Şef kadın ya da erkek oktavını seçer.
- Ton kendiliğinden yürürken Do'dan Sol'e çıkar ve durur; üst sınır ekranda değişir. Şef elle sınırı geçebilir, ama kayıtların bittiği yeri geçemez.
- Eski 5 ve 10 dakikalık metinli rutinler olduğu gibi duruyor.

### F2 · Eserler ve zor yer — pilottan önce; migration senin iznini ister

- Eser kaydı, geçiş önerisi, eser sayfası, ödevde eser seçimi.
- 2–4 ölçü döngüsü. `MidiSection.of` ölçü aralığını zaten destekliyor ([midi_section.dart:75](../../lib/choir/midi/midi_section.dart)).
- Sürüm sayacı ve kayıt gelmiş ödevi sunucuda koruma. Dört yeni tür bu migration'da birlikte açılır.

**Kabul:** aynı eser ikinci ödevde dosya yüklemeden kullanılır, çalışma basamağı korunur. Eski uygulama sürümü yeni verilerle hatasız eşitler (test). pgTAP yetki testleri geçer.

**Durum (2026-12-22):** uygulama tarafı kodlandı ve testle doğrulandı. Migration'lar yerel Postgres 17'de (PGlite, Supabase rolleri ve şemaları taklit) boş ve dolu veritabanına uygulandı; `choir_works_test.sql` 42/42, izolasyon ve medya testleri değişmeden geçti. Aynı gün canlıya alındı; canlı şema yerelde sınananla aynı. Eserler 1.0.62 ve sonrasında görünür. Plandan farklar:

- Eser bağı ödevde değil, ödevin parçasında (`workId`); bir ödevde birkaç eser olabilir.
- `season`, `plan` ve `announcement` türleri açılır ama sunucu bunları kendi fazlarına kadar kabul etmez.
- Çalışma basamağı eserin **ölçülerine** bağlanır. Yalnız bölüm notu olan parçada eskisi gibi ödeve bağlı kalır. "Hazırım" işareti her ödevde ayrıdır.
- Eserin Drive klasörü oluşturulurken sabitlenir; ad sonra değişse de klasör aynı kalır.
- Öneriler yalnız ad benzerliğine bakar, hiçbirini kendiliğinden birleştirmez. Türkçe i/ı/İ farkı ayrı eser sayılmaz.
- Zor yer döngüsü bölümün basamağını ilerletmez. Döngü uzun bir notanın ortasında başlıyorsa o nota da duyulur.
- Migration'dan sonra sunucu, kapatılmış ödeve ve sonradan çıkarılmış parçaya kayıt kabul etmez.

### F0–F2 için dosyalar, testler ve izinler

| Faz | Ana dosyalar | Testler | Ayrı izin |
|---|---|---|---|
| F0 | `choir_store.dart`, yeni `choir_sync.dart`, `choir_mode.dart`, `choir_screen.dart`, `assignment_editor.dart`, `assignment_screen.dart`, `assignment.dart`, `warm_up_screen.dart` (isteğe bağlı ses grubu) | Aynı kalır: `choir_store_test`, `online_work_test`, `choir_screens_test`, `warm_up_test`. Yeni: yenileme aralığı, kayıt sırasında yenilememe, düzenleme tablosunun her satırı, `closedAt` olmayan eski veri | Yok |
| F1 | Ortak kalıp modeli ve çalıcı, `choir_routine_screen.dart`, `guided_blocks.dart`, `choir_exercises_tab.dart`, `events_screen.dart`, yeni prova ısınması ekranı | Aynı kalır: `choir_guided_test`, `warm_up_test`. Yeni: her ton kayıttan çalar, sınır aşılmaz, kesilince durur, küçük ekran ve büyük yazı | Ekranı açık tutan paket eklenirse indirme |
| F2 | Yeni `work.dart` ve `work_repo.dart`, `practice_screen.dart`, `supabase_choir_remote.dart`, `choir_bundle.dart`, iki migration | Aynı kalır: `choir_isolation_test.sql`, `choir_media_test.sql`, `online_work_test`. Yeni: eser yetkisi (pgTAP), eski sürümle eşitleme, çalışma basamağının taşınması, 2–4 ölçü döngüsü | **Canlıya alma** |

Her fazda ayrıca `dart tool/quality_check.dart` çalışır.

### Pilot kapısı

Ürün planındaki C1 kapısı geçerli: **gerçek bir koro 4 hafta kullanacak.** F3 ve sonrası, pilotta görülen ihtiyaca göre yeniden sıralanır.

### F3 · Sezon ve prova — pilot sırasında ya da sonra

- Sezon; program haftasının koro için ortak olması. Korist kendi haftasını yine değiştirebilir.
- Prova sekmesi, süreli plan, haftalık tekrar, bölüm provası.
- Programın "Provada" sütunu hazır plan önerisi olur. Bu bilgi bugün belgede var, uygulama verisinde yok; üreteç betiğine eklenir.

**Kabul:** şef sezonu bir kez girince her korist aynı haftayı görür. Tekrarlı provada tek tarih değiştirilebilir.

### F4 · Yoklama, duyuru, hatırlatma — pilottan sonra

- Yoklama, duyuru, telefonda kurulan prova ve ödev hatırlatması.
- "Geliyorum" ve "Hazırım" için çevrimdışı bekleme sırası.
- Anlık bildirim (push) bu faza dahil değil. Ayrı altyapı ve izin ister.

**Kabul:** korist başkasının yoklamasını göremez (pgTAP). İptal edilen provanın hatırlatması bir sonraki yenilemede silinir; telefon hiç açılmazsa eski hatırlatma gelebilir ve bu sınır ekranda yazılır.

### F5 · Çok sesli ısınma — ses kaynağı kararından sonra

- Notanı tut, akor kur, sırayla kay, durağında kal, kanon, büyüt–kıs.
- Koristte: kendi partin duyulur ya da susar. Şefte: sıra ekranda, akoru piyano ya da telefon verir.
- Hepsi puansız ve mikrofonsuz.

**Kabul:** partiler kendi ses aralığında kalır (test). Ses kaynağı ekranda açıkça yazar. **Kapı:** eğitimci onayı ve gerçek odada deneme.

## 10. Önceki planlarla ilişki

| Önceki iş | Bu plandaki yeri |
|---|---|
| Yıllık program §10/3, şefin sezon tarihi | F3 |
| §10/4, öteki ses gruplarının kartları | F1, Egzersiz sekmesinde |
| §10/5, CP0–CP4 kaydı | Ayrı; kimin göreceği kararı bekliyor |
| §10/6, zor yer | F2 |
| §10/7 okuma basamakları, §10/8 ölçülen çalışmalar | Değişmedi, bu planın dışında |
| §10/9, kilitli akor çalışmaları | Kilitli. F5 bunları açmaz; F5 puansız ısınmadır |
| Yalnız provada yapılan 7 egzersiz | F1 (ünlü halkası), F3 ve F5 |
| KORO-EX-01 Faz 3, şefin egzersiz ataması | **Kilitli kalır.** Şefin prova ısınması kendi aracıdır; ortak program haftası öneridir. İkisi de atama değildir |
| Düet D2, şefin parti kayıtları | F2'den sonra; kayıtlar esere bağlanır |
| Düet D3 ve D4 | Değişmedi; rıza ve hukuk kararı ister |

## 11. Senden gereken kararlar

| # | Karar | Önerim |
|---|---|---|
| 1 | Çok sesli ısınmada ses | "Yapay ton" etiketiyle başla, piyano akor kayıtların gelince değiştir. Bu, akorlar için hazır kayıt kuralına yalnız puansız ısınmada istisna olur |
| 2 | F2 sunucu değişikliği | Yazılıp yerelde test edilsin; canlıya almak için ayrıca sorarım |
| 3 | Şefte Takvim sekmesinin adı | "Prova" |
| 4 | Yoklamayı kim görür | Kişi kendini, şef herkesi, partisyon şefi grubunu |
| 5 | Şefin egzersiz ataması | Pilottan sonraya kalsın |
| 6 | Bölünmüş partiler (Soprano 1/2) | Şimdilik yok; pilot korosu isterse isteğe bağlı alan |
| 7 | F1'in ortak ısınmayla ilişkisi | Kalıp modeli ve çalıcı ortak; koro yalnız yeni kalıpları, ton değiştirmeyi ve kesintisiz akışı ekler |

Karar 7 onaylandı (2026-12-22). F0, F1 ve F2 kodlandı. Karar 2'de öneri uygulandı: migration yazıldı, yerelde test edildi ve kullanıcı onayıyla canlıya alındı (2026-12-22).

## 12. Kapsam dışı

Aidat, bilet, oturma düzeni, sohbet, herkese açık repertuar kütüphanesi, canlı akor tanıma, koro sesini puanlama ve çocuk korosu programı.

## 13. Sınırlar

- Plan yazılırken uygulama çalıştırılmadı; tespitler kod okumasına dayanıyor. F0 ve F1'in testleri `IMPLEMENTATION_LOG.md`'de.
- Videoların sesi duyulmadı; altyazısı olmayanlardan yalnız görüntü ve açıklama kullanıldı.
- Hiçbir şef, eğitimci ya da korist bu planı görmedi. En değerli sonraki adım, F1'i bir provada denemek ve 3–5 şefle konuşmak.
- Piyano kayıtlarının uzun nota ve oda hoparlöründeki sesi dinlenmedi. F1 kapısında bakılır.
