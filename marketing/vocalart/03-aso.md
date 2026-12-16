# 03 — ASO: App Store + Google Play (TR + EN)

**Tarih:** 2026-12-05 · **Skill:** `aso` · **Durum:** yayın öncesi taslak.
Bu dosya `/marketing-vocalart aso` oturumunun çıktısıdır. Aynı anda çalışan
tam paket oturumunun ASO taslağı `03-aso-tam-paket-taslagi.md` olarak saklandı; hangisinin kalacağına kullanıcı karar
verir (farklar en altta).

Bu oturumda kullanıcının verdiği kararlar: TR + global **aynı gün** · birincil
kategori **Eğitim**, ikincil **Müzik** · koro modülü "davetle" anlatılır ·
satış kapalı, metinde fiyat/abonelik/"ücretsiz basamak" yok.

> **Sınır:** Arama hacmi ve sıralama verisi için ücretli araç kullanılmadı.
> Hacimler `[DOLDUR]`. Mağaza sayfası henüz canlı olmadığı için puanlı denetim
> yok; yayından 2–4 hafta sonra aynı skill'le yapılır.

---

## 0. Hangi set yayınlanır?

Kararı **cihaz doğruluk kapısı** verir (`GROWTH_ROADMAP.md`: fiziksel cihazda
pitch hatası ±20 cent, geçmezse yayın yok; `PRODUCT.md`: cihaz doğruluğu
doğrulanmadı, aralık testi gösterge; `COMPETITOR_RESEARCH.md`: ses puanlaması
açılmadan "ses koçu" diye pazarlanmaz).

| | **Set A — Aralık testi önde** | **Set B — Kulak eğitimi önde** |
|---|---|---|
| Ne zaman | iPhone + en az 2 Android'de pitch kapısı geçti; aralık testi ve kart yayında | Kapı geçmedi ya da ses ölçümü "gösterge" etiketinde kalıyor |
| Vaat | Ses aralığını ölç + kulağını çalıştır | Aralık, akor, ritim, dikte, solfej |
| İlk ekran görüntüsü | Aralık testi sonucu | Aralık/akor tanıma sorusu |
| "Voice Trainer / Ses Eğitimi" | Adda var | Adda yok |

Apple'da ad, alt başlık ve anahtar kelime yalnızca yeni sürümle değişir (PPO
ile test edilemez). Set B → A geçişi bir sürüm güncellemesine bağlanır.

---

## 1. Anahtar kelime stratejisi

| Küme | EN | TR | Neden | Set |
|---|---|---|---|---|
| Aralık testi (kanca) | vocal range test, voice range, singing test | ses aralığı testi | Paylaşılabilir giriş; UGC trafiğinin arayacağı ifade | A |
| Kulak eğitimi (çekirdek) | ear training, aural training | kulak eğitimi, müzik kulağı, işitme | Ürünün asıl işi | A + B |
| Beceri adları | interval, chord, rhythm, dictation, melody, scale | aralık, akor, ritim, dikte, ezgi, derece | Uzun kuyruk, uygulamada birebir karşılığı var | A + B |
| Solfej | solfège | solfej, nota | Hareketli do; TR sınav bağlamı | A + B |
| Sınav hazırlığı | conservatory, audition, exam | konservatuvar, konservatuar, özel yetenek sınavı, hazırlık | Türkçe + sınav odaklı mağaza uygulaması doğrulanamadı; mevsimsel (Ağu–Eyl) | A + B |
| Koro | choir | koro, korist | B2B farkı; davetle | A + B |

Hacimler: `[DOLDUR: TR ve US hacim + zorluk; "konservatuvar" vs "konservatuar"]`.

**Apple TR vitrini iki yerelleştirmeyi tarar:** Türkçe + **English (U.K.)**
(AppTweak, Mobile Action, AppFollow ortak; resmî Apple listesi bulunamadı,
App Store Connect'te doğrula). TR için 100 + 100 bayt alan var: en-GB'nin ad ve
alt başlığı İngilizce kalır, anahtar kelime alanı TR taşma kelimelerini taşır.

**Bilerek dışarıda:**

| Kelime | Neden |
|---|---|
| voice type test, ses tipi testi | `GROWTH_ROADMAP.md` öneriyor ama ürün ses tipi atamıyor; marka kuralı ve Apple 2.3.7 (sağlanmayan özellik) |
| sight singing/reading, deşifre | Deşifre egzersizi yok |
| perfect pitch, mutlak kulak | Vaat riski |
| AI coach, yapay zeka koç | AI sadece açıklıyor |
| detone | Kullanıcıyı etiketleyen, olumsuz kelime; ton kuralına aykırı |
| Rakip adları, best/#1/free/ücretsiz | Mağaza politikası |
| karaoke, song | Şarkı kataloğu yok |

---

## 2. Apple App Store

Sınırlar: ad 30, alt başlık 30 karakter; anahtar kelime 100 **bayt** (ş ı ğ ü ç ö
2 bayt); tanıtım metni 170 (aranmaz); açıklama aranmaz, dönüşümü etkiler.
Bir kelime üç alanda bir kez.

### 2.1 Set A

| Alan | English (U.S.) | Türkçe |
|---|---|---|
| Ad | `Vocalart: Ear & Voice Trainer` (29) | `Vocalart: Kulak ve Ses Eğitimi` (30) |
| Alt başlık | `Vocal Range Test & Solfège` (26) | `Ses Aralığı Testi ve Solfej` (27) |
| Anahtar kelime | `training,interval,chord,rhythm,pitch,singing,sing,aural,dictation,conservatory,audition,choir,exam` (98 B) | `konservatuvar,sınav,aralık,akor,ritim,dikte,şan,koro,nota,müzik,hazırlık,yetenek,kulağı` (95 B) |

**English (U.K.)** anahtar kelime (TR vitrini için ek alan):
`konservatuar,özel,sınavı,işitme,tanıma,ezgi,egzersiz,korist,söyleme,practice,melody,scale` (95 B)

TR alt başlıktaki "Ses" addakiyle tekrar ediyor; bilinçli, çünkü "ses aralığı
testi" aranan ifadenin kendisi. "Solfège" aksanlı; aksansız eşleşme doğrulanmadı.

### 2.2 Set B

| Alan | English (U.S.) | Türkçe |
|---|---|---|
| Ad | `Vocalart: Ear Training` (22) | `Vocalart: Kulak Eğitimi` (23) |
| Alt başlık | `Intervals, Chords & Dictation` (29) | `Aralık, Akor, Dikte ve Solfej` (29) |
| Anahtar kelime | `trainer,interval,chord,rhythm,solfege,aural,conservatory,audition,exam,choir,melody,scale,theory` (96 B) | `konservatuvar,sınav,ritim,ses,şan,koro,nota,müzik,hazırlık,yetenek,özel,ezgi,tanıma,kulağı` (99 B) |

### 2.3 Tanıtım metni

| | EN | TR |
|---|---|---|
| Set A | Measure your vocal range, then train your ear a little every day: intervals, chords, rhythm and dictation, with clear feedback on what to practise next. (152) | Ses aralığını ölç, sonra kulağını her gün biraz çalıştır: aralık, akor, ritim ve dikte. Her turda neyi tekrar edeceğini açıkça gör. (131) |
| Set B | Train your ear a little every day: intervals, chords, rhythm and dictation. Each round shows what you missed and what to practise next. (135) | Kulağını her gün biraz çalıştır: aralık, akor, ritim ve dikte. Her tur neyi kaçırdığını ve sıradaki adımı gösterir. (115) |
| Sınav dönemi | Preparing for a conservatory audition? Practise intervals, melodic dictation and rhythm every day, then try an unscored mock exam. | Konservatuvar özel yetenek sınavına mı hazırlanıyorsun? Her gün aralık, ezgi diktesi ve ritim çalış, sonra puansız bir deneme çöz. |

### 2.4 Açıklama — Türkçe

```
Kulağını ve sesini her gün biraz çalıştır. Vocalart bir notayı, aralığı, ritmi ya da ezgiyi çalar; sen tanırsın, söylersin ya da alkışlarsın. Ardından neyin kaçtığını (nota, oktav ya da zamanlama) görür, sıradaki alıştırmaya geçersin.

Test bankası değil, öğreten bir döngü: kısa bir anlatım, yönlendirilmiş dinleme, destekli deneme, ipucusuz hatırlama ve birkaç gün sonra kısa bir kontrol.

DÖRT BECERİ, AYRI AYRI
• Kulak: nota, aralık, akor, dizi ve akor yürüyüşü tanıma; derece modu
• Ritim: alkışla ritim, ritim yankısı, ritim diktesi
• Hafıza: ezgi yankısı ve ezgi diktesi
• Ses: tek ses söyleme, ses aralığı testi, nefes çalışması
Gelişimin dört ayrı eksende görünür; tek bir puana sıkıştırılmaz.

SES ARALIĞINI ÖLÇ
Kısa bir testle rahat söylediğin aralığı gör ve 9:16 kartını arkadaşlarınla paylaş. Sonuç bir göstergedir; ses tipi ya da yetenek etiketi değildir.

KONSERVATUVAR SINAVINA HAZIRLIK
Aralık, ezgi tekrarı, müzikal bellek ve ritim üzerine günlük çalışma; hareketli do ile solfej; puansız deneme sınavı. Okul sınavlarının yerine geçmez ve geçme garantisi vermez; her gün düzenli çalışmana yardım eder.

DÜRÜST ÖLÇÜM
Puanlar yapay zeka tahmininden değil, sabit kurallı analizden gelir. Ölçülemeyen değer "henüz ölçülmedi" olarak kalır, geçersiz deneme puan üretmez, yanlış oktav doğru sayılmaz.

HER GÜN BİRAZ
• Günlük plan ve hedef süre
• Aralıklı tekrar ve seviye yıldızları
• Günün meydan okuması, haftalık lig ve arkadaşlarla sıralama (isteğe bağlı)
• Hatırlatmalar ve seri, baskı yok

KORO (DAVETLE)
Şefin koroyu, partisyonları ve ödevleri kurar; sen kaydını gönderirsin, şef dinleyip yorum yazar. Kayıtlar koronun kendi Google Drive'ında durur.

Kulaklık önerilir. Mikrofon yalnızca söyleme, alkış ve aralık testinde kullanılır. Hesap açmadan başlayabilirsin.

Destek: destek@vocalart.app · Gizlilik: https://vocalart.app/gizlilik.html
```

### 2.5 Description — English

```
Train your ear and voice a little every day. Vocalart plays a note, interval, rhythm or melody; you name it, sing it or clap it back. Then you see exactly what slipped (the note, the octave or the timing) and move on to the next exercise.

Not a test bank but a teaching loop: a short explanation, guided listening, supported practice, recall without hints, and a quick check a few days later.

FOUR SKILLS, KEPT SEPARATE
• Ear: notes, intervals, chords, scales and progressions; scale-degree mode
• Rhythm: clap-back rhythm, rhythm echo, rhythmic dictation
• Memory: melody echo and melodic dictation
• Voice: single-pitch singing, vocal range test, breathing
Your progress shows on four axes. It is never squeezed into one number.

MEASURE YOUR VOCAL RANGE
Take a short test, see the range you sing comfortably, and share a 9:16 card with friends. The result is an indicator, not a voice type or a talent label.

PREPARE FOR A CONSERVATORY AUDITION
Daily work on intervals, melody repetition, musical memory and rhythm; movable-do solfège; an unscored mock exam. It doesn't replace a school's audition or guarantee a pass. It helps you practise steadily.

HONEST MEASUREMENT
Scores come from fixed-rule analysis, not AI guesses. Anything we can't measure stays "not measured yet", invalid attempts don't score, and a wrong octave never counts as correct.

A LITTLE EVERY DAY
• Daily plan and goal time
• Spaced review and level stars
• Daily challenge, weekly league and friend rankings (optional)
• Reminders and streaks, without pressure

CHOIR (BY INVITATION)
Your conductor sets up the choir, parts and assignments; you send your recording, and the conductor listens and writes feedback. Recordings stay in the choir's own Google Drive.

Headphones recommended. The microphone is used only for singing, clapping and the range test. Start without an account.

Support: destek@vocalart.app · Privacy: https://vocalart.app/privacy.html
```

Set B: "aralığını ölç" bloğunu kaldır. Yayından önce her özelliğin yayın
build'inde açık olduğunu kontrol et `[DOLDUR: yayın sürümü özellik listesi]`.

### 2.6 Diğer Apple alanları

| Alan | Öneri |
|---|---|
| Kategori | Eğitim / Müzik |
| Yaş derecelendirmesi | 4+ hedef. "Made for Kids" seçme: Kids kategorisinin SDK kuralları (Sentry, RevenueCat, Supabase auth) ayrı inceleme ister. `[DOLDUR: hukuk/veli onayı kararı]` |
| Gizlilik etiketi | Mikrofon cihazda işlenir; koro kaydı kullanıcı eylemiyle koronun Drive'ına; Sentry PII göndermez. `site/gizlilik.html` ile eşleştir. |
| IAP | Satış kapalı, listelenmez. Açılınca IAP adları aranır: "Vocalart Premium — Ear Training" gibi. |
| Uygulama içi etkinlik | Sadece gerçek olanlar: "Sınav Öncesi Hazırlık Haftası" (Tem–Ağu), "Günün Meydan Okuması: Aralıklar", lig açıksa "Haftalık Lig". |
| Özel ürün sayfaları | Konservatuvar (TR), Aralık testi (UGC; Set A), Koro (davet bağlantısı). |
| PPO | İlk test: ekran 1 = aralık testi vs aralık tanıma (Set A'da). |

---

## 3. Google Play

Başlık 30, kısa açıklama 80, tam açıklama 4.000 (aranır, doğal tekrar). Başlık
ve kısa açıklamada emoji, BÜYÜK HARF, best/#1/free, fiyat yok.

| Alan | EN | TR |
|---|---|---|
| Başlık A | `Vocalart: Ear & Voice Trainer` (29) | `Vocalart: Kulak ve Ses Eğitimi` (30) |
| Kısa A | `Vocal range test and ear training: intervals, chords, rhythm, dictation, solfège` (80) | `Ses aralığı testi ve kulak eğitimi: aralık, akor, ritim, dikte, solfej` (70) |
| Başlık B | `Vocalart: Ear Training` (22) | `Vocalart: Kulak Eğitimi` (23) |
| Kısa B | `Ear training: intervals, chords, rhythm, dictation and solfège, a little daily` (78) | `Kulak eğitimi: aralık, akor, ritim, dikte ve solfej. Her gün kısa çalış.` (72) |

Kategori: Eğitim; etiketler Play Console listesinden müzik/kulak eğitimine en yakın 5.

### 3.1 Tam açıklama — Türkçe

```
Vocalart ile kulak eğitimi ve ses çalışmasını her gün birkaç dakikalık bir alışkanlığa çevir. Uygulama bir nota, aralık, ritim ya da ezgi çalar; sen tanırsın, söylersin ya da alkışlarsın. Sonra neyin kaçtığını (nota, oktav ya da zamanlama) görür, sıradaki alıştırmaya geçersin.

Vocalart bir test bankası değil, öğreten bir kulak eğitimi döngüsüdür: kısa anlatım, yönlendirilmiş dinleme, destekli deneme, ipucusuz hatırlama ve birkaç gün sonra kısa bir kontrol.

KULAK EĞİTİMİ
• Nota tanıma ve aralık tanıma: çıkıcı, inici ve karışık yönlü aralıklar
• Akor tanıma ve akor niteliği; akor yürüyüşleri (progresyon)
• Dizi tanıma ve derece modu: tonik içinde her sesin yerini duy
• Hangi aralığı karıştırdığını gösteren sonuç ekranı

RİTİM
• Alkışla ritim: duyduğun ritmi geri alkışla
• Ritim yankısı ve ritim diktesi; aksak ritimler dahil

MÜZİKAL HAFIZA
• Ezgi yankısı: duyduğun ezgiyi tekrar et
• Ezgi diktesi: duyduğun ezgiyi notaya dök

SES
• Tek ses söyleme: doğru notayı doğru oktavda bul
• Ses aralığı testi: rahat söylediğin aralığı gör, 9:16 kartını paylaş. Ses aralığı testi bir göstergedir; ses tipi ya da yetenek etiketi vermez.
• Nefes çalışması

KONSERVATUVAR SINAVINA HAZIRLIK
Konservatuvar özel yetenek sınavlarında sık geçen aralık, ezgi tekrarı, müzikal bellek ve ritim becerilerini her gün çalış. Hareketli do ile solfej, ezgi ve ritim diktesi, puansız konservatuvar deneme sınavı. Vocalart okul sınavının yerine geçmez ve sınav sonucunu garanti etmez; düzenli çalışmana yardımcı olur.

DÜRÜST ÖLÇÜM
Puanlar yapay zeka tahmininden değil, sabit kurallı analizden gelir. Ölçülemeyen değer "henüz ölçülmedi" olarak kalır. Geçersiz deneme puan üretmez, yanlış oktav doğru sayılmaz. Kulak, ritim, hafıza ve ses gelişimi dört ayrı eksende görünür.

HER GÜN BİRAZ
• Günlük plan ve hedef süre
• Aralıklı tekrar ve seviye yıldızları: öğrendiğini unutmadan pekiştir
• Günün meydan okuması, haftalık lig, arkadaşlarla sıralama (isteğe bağlı)
• Hatırlatma ve seri, baskı ve utandırma yok

KORO (DAVETLE)
Koro şefleri koroyu, partisyonları, referans kayıtları ve ödevleri kurar. Koristler kaydını gönderir; şef dinler ve yorum yazar. Kayıtlar koronun kendi Google Drive hesabında durur. Koro modülü yalnızca davetle açılır; bireysel kulak eğitimini etkilemez.

KİMLER İÇİN
• Kendi kendine müzik ve kulak eğitimi öğrenenler
• Konservatuvar ve müzik bölümü sınavına hazırlanan öğrenciler
• Koro seçmelerine hazırlananlar, amatör şarkıcılar, koristler ve koro şefleri

Kulaklık önerilir. Mikrofon yalnızca söyleme, alkış ve ses aralığı testinde kullanılır. Hesap açmadan başlayabilirsin; 13–17 yaş hesap özellikleri için veli onayı gerekir.

Destek: destek@vocalart.app
Gizlilik politikası: https://vocalart.app/gizlilik.html
```

### 3.2 Full description — English

```
Vocalart turns ear training and voice practice into a habit of a few minutes a day. The app plays a note, interval, rhythm or melody; you name it, sing it or clap it back. Then you see exactly what slipped (the note, the octave or the timing) and move on to the next exercise.

Vocalart is not a test bank. It is an ear training loop that teaches: a short explanation, guided listening, supported practice, recall without hints, and a quick check a few days later.

EAR TRAINING
• Note and interval recognition: ascending, descending and mixed intervals
• Chord recognition and chord quality; chord progressions
• Scale recognition and scale-degree mode: hear where each note sits in the key
• Results that show which intervals you mixed up

RHYTHM
• Clap-back rhythm: clap back the rhythm you hear
• Rhythm echo and rhythmic dictation, odd metres included

MUSICAL MEMORY
• Melody echo: sing back the melody you hear
• Melodic dictation: write down the melody you hear

VOICE
• Single-pitch singing: find the right note in the right octave
• Vocal range test: see the range you sing comfortably and share a 9:16 card. The vocal range test is an indicator; it does not assign a voice type or rate talent.
• Breathing practice

CONSERVATORY AUDITION PREP
Practise the skills conservatory auditions often check: intervals, melody repetition, musical memory and rhythm. Movable-do solfège, melodic and rhythmic dictation, and an unscored conservatory mock exam. Vocalart doesn't replace a school's audition or guarantee a result; it helps you practise steadily.

HONEST MEASUREMENT
Scores come from fixed-rule analysis, not AI guesses. Anything that can't be measured stays "not measured yet". Invalid attempts don't score, and a wrong octave never counts as correct. Ear, rhythm, memory and voice progress show on four separate axes.

A LITTLE EVERY DAY
• Daily plan and goal time
• Spaced review and level stars, so what you learn sticks
• Daily challenge, weekly league and friend rankings (optional)
• Reminders and streaks, without pressure or guilt

CHOIR (BY INVITATION)
Choir conductors set up the choir, voice parts, reference audio and assignments. Choristers send their recordings; the conductor listens and writes feedback. Recordings stay in the choir's own Google Drive. The choir module opens by invitation only and never gets in the way of solo ear training.

WHO IT'S FOR
• Self-taught musicians who want ear training as a daily habit
• Students preparing for conservatory or music-school auditions
• Choir auditionees, amateur singers, choristers and choir conductors

Headphones recommended. The microphone is used only for singing, clapping and the vocal range test. Start without an account; ages 13–17 need parental consent for account features.

Support: destek@vocalart.app
Privacy policy: https://vocalart.app/privacy.html
```

### 3.3 Diğer Play alanları

| Alan | Öneri |
|---|---|
| Hedef kitle | **Karar gerekli.** 13 altını hedeflemek Aileler Politikası'nı tetikler (onaylı SDK, veri kısıtları). `[DOLDUR: hedef yaş + SDK uygunluk]` |
| Veri güvenliği | Mikrofon cihazda; kayıt kullanıcı eylemiyle koro Drive'ına; hesap e-posta/Google/Apple; Sentry PII yok; RevenueCat gözlemci. |
| Öne çıkan grafik | Maskot + "Kulağını her gün biraz çalıştır." / "Train your ear a little every day." (Set A: "Ses aralığını ölç, kulağını çalıştır.") |
| Mağaza denemesi | Kısa açıklama A vs B, 7+ gün. |
| Vitals | Çökme > %1,09 / ANR > %0,47 görünürlüğü düşürür. |

---

## 4. Ekran görüntüleri

**Kural:** Görüntüler gerçek yayın build'inden alınır. `design-exports/`
konsept ve örnek veri; yalnızca düzen referansı (Apple 2.3.3: görüntüler
uygulamayı gerçekte kullanırken göstermeli). Uydurma puan, yüzdelik, gerçek
kişi adı, yorum yok; lig karesinde test takma adları.

Apple: 10'a kadar, ilk 3 aramada görünür, 6,9" zorunlu, başlıklar taranıyor.
Play: en fazla 8.

### Set A

| # | Gerçek ekran | TR | EN | Düzen referansı |
|---|---|---|---|---|
| 1 | Aralık testi sonucu + kart | Ses aralığını ölç, kartını paylaş | Measure your vocal range, share your card | `ekranlar-2026-11-22/png/28_ex_10_ses_araligi_olc.png` |
| 2 | "Bu hangi aralık?" | Aralığı ve akoru kulaktan tanı | Ear training for intervals and chords | yeni çekim |
| 3 | Sonuç: nota/oktav/zaman | Neyin kaçtığını gör: nota, oktav, zaman | See what slipped: note, octave, timing | `21_ex_03_dinle_soyle.png` |
| 4 | Alkışla ritim | Duyduğun ritmi alkışla | Clap back the rhythm you hear | `24_ex_06_alkisla_ritim.png` |
| 5 | Ezgi diktesi | Ezgiyi duy, notaya dök | Hear a melody, write it down | `dikte-ekranlari-2026-12-04/` |
| 6 | Konservatuvar denemesi (puansız) | Konservatuvar sınavına deneme çöz | Practise for conservatory auditions | `29_ex_11_konservatuvar_denemesi.png` |
| 7 | Dört eksen gelişim | Kulak, ritim, hafıza, ses: ayrı ayrı | Ear, rhythm, memory, voice: tracked apart | `30_07_gelisim_ust.png` |
| 8 | Koro: şef dinleme | Koronla çalış: ödev, kayıt, şef yorumu | Work with your choir: parts, takes, feedback | `koro-ekranlari/17_sef_dinleme.png` |
| 9 (Apple) | Bugün planı / yıldızlar | Her gün birkaç dakika, kendi planınla | A few minutes a day, your own plan | `11_bugun_01_ust.png` |

Kare 7'de "GÖSTERGE · cihazda doğrulanmadı" etiketi görünüyorsa kırpılmaz.

**Set B:** 1 aralık tanıma ("Kulak eğitimi: aralık, akor, dizi") → 2 sonuç →
3 dikte → 4 deneme → 5 ritim → 6 dört eksen → 7 koro → 8 bugün. Aralık testi yok.

**Önizleme videosu (15–30 sn, sessiz):** aralık çalar → seçim → karışan aralık
gösterilir → doğru → 3 notalık dikte → dört eksen → maskot. Gerçek ekran kaydı.

---

## 5. "Yenilikler" şablonu

```
TR
Bu sürümde:
• [Yeni] {Kullanıcının gördüğü yenilik, tek cümle}
• [İyileştirme] {Hangi ekran, neden daha iyi}
• [Düzeltme] {Neyi düzelttik, sade dille}
Geri bildirim: destek@vocalart.app

EN
In this version:
• [New] {One sentence}
• [Improved] {Which screen, why it's better}
• [Fixed] {What we fixed, in plain words}
Feedback: destek@vocalart.app
```

İlk yayın: TR "Vocalart mağazada. Her gün birkaç dakika kulak eğitimi: aralık,
akor, ritim, dikte ve solfej; sonuç ekranı neyin kaçtığını ve sıradaki adımı
gösterir. Koro modülü davetle açılır." / EN "Vocalart is here. Ear training in
a few minutes a day: intervals, chords, rhythm, dictation and solfège, with
results that show what slipped and what to practise next. The choir module
opens by invitation."

---

## 6. Puan ve yorum planı

- İstek yalnızca olumlu andan sonra (günlük hedef, yıldız, 3. çalışma günü);
  başarısız turdan, paywall'dan, izin isteğinden sonra asla. iOS yılda 3 gösterim.
- Yorum karşılığı ödül/XP yok, "memnun musun?" filtresi yok.
- Pilot koristlerden yorum istenebilir, yazdırılamaz.
- 1–2 yıldızlı yorumlara 48 saat içinde, aynı dilde yanıt.

---

## 7. Öncelikli eylemler

| # | İş | Etki | Efor |
|---|---|---|---|
| 1 | Pitch kapısı → Set A mı B mi | Çok yüksek | Karar |
| 2 | Metinleri ASC (tr, en-US, en-GB) ve Play Console'a gir | Yüksek | 1 saat |
| 3 | Gerçek build'den 8–9 ekran + başlık | Çok yüksek | 1–2 gün |
| 4 | Açıklama ↔ yayın build özellik eşlemesi | Yüksek | 1 saat |
| 5 | Play hedef yaş/Aileler + gizlilik/veri güvenliği formları | Yüksek | Yarım gün |
| 6 | Öne çıkan grafik + önizleme videosu | Orta–yüksek | 1 gün |
| 7 | Arama hacmi çalışması | Orta | 2 saat |
| 8 | Yayın + 3 hafta: puanlı `aso` denetimi | Orta | 2 saat |

---

## `03-aso-tam-paket-taslagi.md` ile farklar

| Konu | Tam paket taslağı | Bu dosya | Neden önemli |
|---|---|---|---|
| Yayın sırası | TR önce, EN 4–6 hafta sonra | TR + global aynı gün | Kullanıcı bu oturumda "aynı gün" seçti |
| EN anahtar kelime | `sight,singing` ("sight singing") | Yok | Deşifre/deşifre-söyleme egzersizi yok |
| TR anahtar kelime | `detone` | Yok | Kullanıcıyı etiketleyen olumsuz kelime |
| Tanıtım metni | "Her becerinin ilk basamağı ücretsiz" | Fiyat/ücretsiz dili yok | Satış ve kilit kapalı; bugün her şey açık, metin yanıltıcı olur |
| "10 dakika" | Kısa açıklama ve tanıtımda | "birkaç dakika / kısa" | Günlük hedef 5/12/15 dk seçilebiliyor |
| Ekran görüntüleri | `design-exports/` örnek veri + "Örnek görünüm" etiketi | Gerçek build'den çekim | Apple 2.3.3 |
| Pitch kapısı | Tek set | Set A / Set B | Doğruluk doğrulanmadan "Voice Trainer" vaadi |
| TR vitrini en-GB alanı | Yok | Ek 100 bayt | TR'de ekstra kelime alanı |

## Kaynaklar

- TR vitrinde ek yerelleştirme: [AppTweak](https://www.apptweak.com/en/aso-blog/how-to-benefit-from-cross-localization-on-the-app-store),
  [Mobile Action](https://www.mobileaction.co/blog/app-store-cross-localization/),
  [AppFollow](https://appfollow.io/app-store-keywords-localizations);
  resmî: [App Store Connect Help](https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations).
- `~/.claude/skills/aso/references/apple-specs.md`, `google-play-specs.md`;
  `PRODUCT.md`, `COMPETITOR_RESEARCH.md`, `COMMERCIAL_BENCHMARK_2026-10.md`,
  `GROWTH_ROADMAP.md`, `lib/trainer/**` içindeki `tr()` metinleri.
