# 03 — ASO: App Store + Google Play (TR + EN)

Skill: aso · Sıra: **TR vitrin ilk yayında**, EN (US + global) 4–6 hafta sonra (00-varsayimlar).

## Kurallar (bu dosyadaki her satır bunlara uyar)

- Rakip marka adı metadata'da yok (Apple 2.3.7; Play politika). "Duolingo / EarMaster" iç sloganı mağazada **kullanılmaz**.
- "Voice type test / ses tipi testi" başlık, subtitle ve anahtar kelimede **yok**: uygulama kartı "ses tipi değildir" diyor, metadata çelişemez.
- Play başlığında "free / ücretsiz", "best", "#1", emoji, BÜYÜK HARF, CTA yok.
- Doğruluk oranı, kullanıcı sayısı, puan, "en iyi" yok. Ekran görüntüleri `design-exports/` **örnek veriyle**; gerçek kullanıcı sonucu gibi sunulmaz (ekranda küçük "Örnek görünüm / Sample view" etiketi).
- Apple kelime alanı 100 **byte** (ı ş ğ ü ö ç = 2 byte). Aşağıdaki sayımlar `python3` ile ölçüldü.
- Apple başlık + subtitle + kelime alanında aynı kelime bir kez.

## 1. App Store — Türkçe (TR vitrin)

| Alan | Metin | Uzunluk |
|---|---|---|
| Ad (30) | `Vocalart: Kulak ve Ses Eğitimi` | 30 karakter |
| Subtitle (30) | `Solfej, ritim ve aralık testi` | 29 karakter |
| Anahtar kelime (100 byte) | `konservatuvar,sınav,yetenek,nota,akor,dikte,koro,şan,müzik,teori,detone,perde,dizi,ezgi,günlük` | 99 byte |
| Promosyon metni (170, indekslenmez) | `Her gün 10 dakika: dinle, söyle, hatanı gör. Her becerinin ilk basamağı ücretsiz.` | |

Hedeflenen kombinasyonlar: "kulak eğitimi", "konservatuvar sınavı", "özel yetenek sınavı", "solfej", "ses aralığı testi", "nota tanıma", "akor tanıma", "ritim dikte", "ezgi dikte", "koro".

> Alternatif ad testi (Custom Product Page / ilk 4 hafta sonra): `Vocalart: Solfej ve Kulak` + subtitle `Konservatuvar sınavına hazırlık`. "Konservatuvar" arama hacmi `[DOLDUR: Apple Search Ads popularity]` ölçülünce karar.

## 2. App Store — English (US + global)

| Field | Text | Length |
|---|---|---|
| Name (30) | `Vocalart: Ear & Voice Training` | 30 chars |
| Subtitle (30) | `Vocal range test and solfège` | 28 chars |
| Keywords (100 bytes) | `interval,chord,rhythm,sight,singing,pitch,music,theory,choir,aural,dictation,scale,melody,daily` | 95 bytes |
| Promotional text | `10 minutes a day: listen, sing, see what slipped. The first stage of every skill is free.` | |

Target combos: "ear training", "vocal range test", "sight singing", "interval training", "chord recognition", "rhythm training", "aural skills", "music theory", "choir practice".

## 3. Google Play

| Alan | TR | EN |
|---|---|---|
| Başlık (30) | `Vocalart: Kulak ve Ses Eğitimi` (30) | `Vocalart: Ear & Voice Training` (30) |
| Kısa açıklama (80) | `Kulak eğitimi, solfej, ritim ve ses aralığı testi. Her gün 10 dakika.` (69) | `Ear training, solfège, rhythm and a vocal range test. 10 minutes a day.` (71) |

Play'de uzun açıklama indekslenir: anahtar kelimeler doğal cümle içinde, doldurma yok.

## 4. Uzun açıklama

### TR

```
Vocalart kulağını, ritmini, müzikal hafızanı ve sesini her gün yaklaşık 10 dakikada çalıştırır.

Bir nota, aralık, ritim ya da ezgi duyarsın; cevaplarsın ya da tekrar edersin. Vocalart neyin kaçtığını gösterir: hangi nota, hangi oktav, hangi vuruş. Sonra bir sonraki çalışmayı kendisi kurar.

NE ÇALIŞIRSIN
• Kulak eğitimi: nota, aralık, akor, dizi ve akor yürüyüşü tanıma
• Ritim: alkışla ritim, ritim yankısı, ritim diktesi
• Müzikal hafıza: ezgi yankısı, ezgi diktesi
• Ses: tek ses söyleme, nefes çalışması, ses aralığı testi
• Derece modu ve movable-do solfej
• Konservatuvar özel yetenek sınavı biçiminde puansız deneme

ÖĞRETİR, SADECE SORMAZ
Kısa ders, yönlendirmeli dinleme, destekli deneme, ipucusuz hatırlama ve birkaç gün sonra kontrol. Öğrendiklerin aralıklı tekrarla geri gelir.

DÜRÜST ÖLÇÜM
Ölçemediği bir denemeye puan vermez. Yanlış oktavı doğru saymaz. Ses aralığı sonucu bir göstergedir; ses tipi ya da yetenek etiketi değildir.

SES ARALIĞI KARTI
Aralığını ölç, 9:16 kartını paylaş. Kartta adın, hesabın ya da kaydın yoktur.

KORO (davetle)
Şef partisyon ve ödev kurar, korist kaydını gönderir, şef dinleyip yorum yazar. Kayıtlar koronun kendi Google Drive'ında durur.

GENÇ ÖĞRENCİLER VE VELİLER
Reklam yok. 13 yaş altı hesapsız kullanır. 13–17 yaş hesap özellikleri veli e-posta onayıyla açılır.

ÜYELİK
Serbest çalışma, günlük rota ve her becerinin ilk basamağı ücretsizdir. Premium derslerin devamını ve kişisel gelişim panosunu açar. [DOLDUR: satış açılınca fiyat, yenileme, deneme ve iptal metni; mağaza zorunlu abonelik açıklaması]

Gizlilik: https://vocalart.app/gizlilik.html
Kullanım koşulları: [DOLDUR: EULA linki]
```

### EN

```
Vocalart trains your ear, rhythm, musical memory and voice in about 10 minutes a day.

You hear a note, interval, rhythm or melody, then answer or sing it back. Vocalart shows what slipped (which note, which octave, which beat) and sets up your next exercise.

WHAT YOU PRACTISE
• Ear training: notes, intervals, chords, scales and progressions
• Rhythm: clap the rhythm, rhythm echo, rhythm dictation
• Musical memory: melody echo, melody dictation
• Voice: single-pitch singing, breathing, vocal range test
• Scale-degree mode and movable-do solfège
• An unscored mock exam in the style of music-school entrance tests

IT TEACHES
Short lesson, guided listening, supported attempt, recall without hints, then a check a few days later. Spaced review brings back what you learned.

HONEST MEASUREMENT
No score for an attempt it can't measure. A wrong octave never counts as right. Your range result is an indicator, not a voice type or a talent label.

YOUR RANGE CARD
Measure your range and share a 9:16 card. It carries no name, account or recording.

CHOIR (by invitation)
The conductor sets up parts and assignments, singers send recordings, the conductor listens and writes feedback. Recordings stay in the choir's own Google Drive.

YOUNG LEARNERS AND PARENTS
No ads. Under-13s use it without an account. Ages 13–17 need a parent's email consent for account features.

MEMBERSHIP
Free practice, the daily route and the first stage of every skill are free. Premium opens the rest of the lessons and your personal progress board. [FILL: price, renewal, trial and cancellation text when sales open]

Privacy: https://vocalart.app/privacy.html
Terms: [FILL: EULA link]
```

## 5. Ekran görüntüleri (Apple ilk 3 kritik; Play en fazla 8)

Kaynak: `design-exports/ekranlar-2026-11-22/png/` (örnek veri). Mağaza için 6.9" / 6.5" ve Play 1080×1920 yeniden render gerekir; başlıklar görselin üstünde, büyük ve tek satır.

| # | Görsel (kaynak dosya) | TR başlık | EN caption |
|---|---|---|---|
| 1 | `28_ex_10_ses_araligi_olc.png` + kart (range share ekranı) | Ses aralığını ölç, kartını paylaş | Measure your range, share your card |
| 2 | `21_ex_03_dinle_soyle.png` | Dinle, söyle, neyin kaçtığını gör | Listen, sing, see what slipped |
| 3 | `11_bugun_01_ust.png` | Her gün 10 dakikalık rota | A 10-minute route every day |
| 4 | `29_ex_11_konservatuvar_denemesi.png` | Konservatuvar sınavına evde hazırlan | Practise for music-school entrance tests |
| 5 | `24_ex_06_alkisla_ritim.png` | Alkışla ritim, ezgiyi hatırla | Clap the rhythm, recall the melody |
| 6 | `30_07_gelisim_ust.png` | Kulak, ritim, hafıza, ses: ayrı ayrı gelişim | Ear, rhythm, memory, voice: tracked apart |
| 7 | `design-exports/koro-ekranlari/05_korist_odev.png` | Koronla çalış: ödev, kayıt, yorum | Practise with your choir |
| 8 | `19_ex_00_nefes.png` + maskot | Reklam yok, baskı yok | No ads, no pressure |

Kontrol: 6. görselde Ritim/Hafıza "GÖSTERGE" etiketi görünür kalmalı. 1. görselde QR yalnız doğrulanmış link varsa. Gerçek cihazda alınmış ekranlarla değiştirilmesi önerilir (simülatör + örnek veri yerine).

**Önizleme videosu (15–25 sn, sessiz izlenebilir):** maskot "Hadi başlayalım" → aralık testi kadranı dolar → kart → dikte sorusunda yanlış oktav açıklaması → Bugün rotası. Altyazılı.

## 6. "Yenilikler" (What's New) şablonu

```
TR
• [Yeni özellik, kullanıcının fark edeceği dille, tek cümle]
• [İyileştirme]
• Hata düzeltmeleri.
Görüşün için: destek@vocalart.app

EN
• [New feature in one plain sentence]
• [Improvement]
• Bug fixes.
Tell us what you think: destek@vocalart.app
```

Örnek (b5353f0 için): "Bitirdiğin seviyeler artık 14, 30, 60 ve 120 gün sonra kısa tekrarla geri geliyor; her seviye en fazla 3 yıldız." / "Levels you finish now come back for a short review after 14, 30, 60 and 120 days, with up to 3 stars per level."

## 7. Uygulama içi etkinlikler ve özel ürün sayfaları

| Tür | Fikir | Zaman |
|---|---|---|
| In-App Event | "Kış kampı: 14 gün aralık çalışması" (TR) | Ocak, sömestr tatili |
| In-App Event | "Sınav öncesi 30 gün" | Temmuz |
| Custom Product Page | Konservatuvar sayfası (ss 4 → 2 → 6) | Konservatuvar içerikleri ve hoca linkleri için |
| Custom Product Page | Koro sayfası (koro ekranları önde) | Şef davet linki için |
| Custom Product Page | Veli sayfası (güvenlik mesajları önde) | Veli içerikleri için |

## 8. Puan isteme

`SKStoreReviewController` yılda en fazla 3 kez; yalnız olumlu anlarda (seviye yıldızı, 7. çalışma günü), **asla** başarısız tur veya paywall sonrası. 13 yaş altı hesapsız kullanıcıya puan isteği gösterilmesi gerekip gerekmediği `[hukuki teyit]`.

## 9. Ölçüm

İlk 4 hafta: arama gösterim → ürün sayfası dönüşümü (App Store Connect Analytics), Play Store Listing Experiments ile 1. ekran görüntüsü testi (aralık kartı vs. dinle-söyle). Rakip izleme 02 §6.
