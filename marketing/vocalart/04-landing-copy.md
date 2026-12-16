# 04 — vocalart.app landing metni ve CRO

Skill: copywriting, cro, marketing-psychology · **2026-12-05: `site/index.html` (TR) ve `site/en.html` (EN) bu metinle güncellendi; görsel, mağaza rozeti ve `/range` sayfası henüz yok. Site yayına alınmadı.**

## 1. Mevcut sayfa teşhisi (CRO)

Bugünkü `site/index.html`: başlık "Vocalart — koro ve ses çalışması", tek paragraf, üç madde, iletişim, gizlilik linki. Görsel, mağaza rozeti, CTA yok.

| # | Sorun | Etki | Düzeltme |
|---|---|---|---|
| 1 | Konum koro odaklı; ADR-047 sonrası ürün genel müzik eğitimi | Yanlış kitle, yanlış arama | Hero'yu 4 eksen + 10 dk rotaya çevir; koro ayrı bölüm |
| 2 | CTA yok (mağaza rozeti, bekleme listesi) | Ziyaret boşa gider | Yayından önce TestFlight/bekleme listesi formu, sonra mağaza rozetleri |
| 3 | Görsel yok | Ne olduğu anlaşılmıyor | Telefon çerçevesinde aralık kartı + dinle-söyle ekranı |
| 4 | Meta description koro odaklı | Arama snippet'i | Aşağıdaki meta |
| 5 | `lang="tr"` tek dil | EN mağaza trafiği | `/en/` ya da dil anahtarı; `hreflang` |
| 6 | `/range` paylaşım linki için sayfa yok | Kart linki QR'ı fail-closed; doğrulanınca iniş sayfası gerekir | `/range` sayfası (§9) |
| 7 | Veli ve konservatuvar sorusuna cevap yok | İki ödeyen kitle kaybolur | Ayrı bölümler + SSS |

**Hızlı kazanımlar:** meta + hero + rozet/bekleme listesi + iki ekran görseli. **Yüksek etki:** konservatuvar ve veli bölümleri, `/range` iniş sayfası. **Test fikri:** hero'da "10 dakika" vs. "hatanı gösterir" (trafik yeterli olunca; 13).

## 2. Meta

| | TR | EN |
|---|---|---|
| `<title>` | Vocalart: kulak eğitimi, solfej ve ses aralığı testi | Vocalart: ear training, solfège and a vocal range test |
| description | Her gün 10 dakikada kulağını, ritmini, müzikal hafızanı ve sesini çalıştır. Konservatuvar sınavına hazırlık ve koro ödevleri. | Train your ear, rhythm, musical memory and voice in 10 minutes a day. Exam-style practice and choir assignments. |

## 3. Hero

**TR**
- Başlık: **Kulağını ve sesini her gün 10 dakika çalıştır**
- Alt başlık: Bir nota, ritim ya da ezgi duy, cevapla ya da söyle. Vocalart neyin kaçtığını gösterir ve sıradaki çalışmayı kurar.
- Birincil CTA (yayın öncesi): **Beta listesine katıl** · (yayın sonrası) App Store / Google Play rozetleri
- İkincil CTA: Ses aralığını ölç (uygulamada)
- CTA altı (satış kapalıyken): Bugün tüm çalışmalar ücretsiz. Reklam yok. · (satış açılınca): Her becerinin ilk basamağı ücretsiz. Reklam yok.

**EN**
- Headline: **Train your ear and voice for 10 minutes a day**
- Subhead: Hear a note, rhythm or melody, then answer or sing it back. Vocalart shows what slipped and sets up your next exercise.
- Primary CTA: **Join the beta list** · (after launch) store badges
- Secondary: Measure your vocal range (in the app)
- Under CTA (sales off): All practice is free today. No ads. · (sales on): The first stage of every skill is free. No ads.

Hero görseli: sol telefon aralık kartı (örnek veri), sağ telefon "dinle-söyle" sonucu; maskot köşede.

Başlık alternatifleri (test için):
- TR: "Duyduğunu tanı, doğru oktavda söyle" / EN: "Hear it, name it, sing it in the right octave"
- TR: "Konservatuvar sınavına her gün 10 dakika" (konservatuvar CPP/reklam iniş sayfası için)

## 4. Dört eksen bloğu

Bölüm başlığı: **Dört beceri, ayrı ayrı takip** / **Four skills, tracked apart**

| Eksen | TR | EN |
|---|---|---|
| Kulak | Nota, aralık, akor, dizi ve akor yürüyüşünü tanı. | Recognise notes, intervals, chords, scales and progressions. |
| Ritim | Alkışla, yankıla, dikte et. | Clap it, echo it, write it down. |
| Hafıza | Ezgiyi bir kez duy, geri söyle ya da yaz. | Hear a melody once, sing or write it back. |
| Ses | Tek ses söyle, nefesini düzenle, aralığını ölç. | Sing a single pitch, pace your breath, measure your range. |

Alt not (küçük): Ritim ve hafıza mikrofon sonuçları şimdilik "gösterge" olarak işaretlenir. / Rhythm and memory mic results are marked "indicative" for now.

Kısa bir "nasıl çalışır" şeridi: **Kısa ders → dinle → dene → ipucusuz hatırla → birkaç gün sonra tekrar** / **Short lesson → listen → try → recall → review days later**.

Güven satırı: **Ölçemediğine puan vermez. Yanlış oktavı doğru saymaz.** / **No score for what it can't measure. A wrong octave never counts.**

## 5. Konservatuvar bölümü

- Başlık TR: **Özel yetenek sınavının işitme bölümüne evde hazırlan**
- Metin: Ezgi tekrarı, aralık, ritim ve müzikal bellek. Ders arasındaki günlerde kısa, düzenli çalışma; her hatada nota, oktav ya da vuruş açıklaması. Puansız deneme sınavıyla sınav biçimine alış.
- Dürüstlük satırı: Vocalart hocanın yerini tutmaz ve sınavı geçmeyi garanti etmez. Okulların güncel kılavuzunu takip et.
- CTA: Konservatuvar rotasını gör
- EN: **Prepare for the aural part of music-school entrance tests** · Melody echo, intervals, rhythm and musical memory, in short daily sessions between lessons. An unscored mock exam gets you used to the format. Vocalart doesn't replace your teacher or guarantee a result.

## 6. Koro bölümü

- Başlık TR: **Koristlerin provaya partisini bilerek gelsin**
- Metin: Şef partisyonları ve ödevi kurar. Korist evde kendi partisini çalışıp kaydını gönderir. Şef dinler, not yazar. Kayıtlar koronun kendi Google Drive'ında durur; kimin neyi dinleyeceğine uygulama karar verir.
- Etiket: Davetle · Pilot aşamasında
- CTA: **Koronla pilota katıl** (form: şef adı, koro, korist sayısı, şehir, e-posta)
- EN: **Singers arrive knowing their part** · The conductor sets up parts and assignments, singers practise and send a recording, the conductor listens and leaves notes. Recordings stay in your choir's own Google Drive. · By invitation, in pilot. · CTA: Apply for the choir pilot

## 7. Veli bölümü

- Başlık TR: **Veliler için: güvenli ve baskısız**
- Maddeler:
  - Reklam yok.
  - 13 yaş altı hesapsız kullanır; çalışma telefonda kalır.
  - 13–17 yaş: koro ve Premium için sizin e-posta onayınız gerekir.
  - Kayıtlar açık bir "gönder" eylemi olmadan hiçbir yere gitmez.
  - Ücretli içerikte geri sayım, "son şans" ya da sahte indirim yok.
- CTA: Veli onayı nasıl işler?
- EN: **For parents: safe and pressure-free** · No ads. Under-13s use it without an account. Ages 13–17 need your email consent for choir and Premium. Recordings go nowhere without an explicit send. No countdowns or fake discounts.

(marketing-psychology notu: veli için risk azaltma > kazanç vurgusu. Kaygıyı adlandırıp somut kontrolle cevaplamak; korku dili kullanmamak.)

## 8. SSS (TR + EN)

| Soru | Cevap |
|---|---|
| Ücretsiz mi? / Is it free? | Bugün tüm çalışmalar ücretsiz. Satış açılınca: serbest çalışma, günlük rota ve her becerinin ilk basamağı ücretsiz. Premium derslerin devamını açar. [DOLDUR: fiyatlar satış açılınca] / Free practice, the daily route and the first stage of every skill are free. Premium opens the rest. |
| Telefon mikrofonu yeterli mi? / Is a phone mic enough? | Kulaklık önerilir. Uygulama ölçemediği denemeye puan vermez. / Headphones help. No score for an attempt it can't measure. |
| Ses tipimi söyler mi? / Will it tell my voice type? | Hayır. Aralık testi ölçülen aralığı gösterir; parti seçimi bir eğitimciyle yapılmalı. / No. The range test shows your measured range; voice parts should be chosen with an educator. |
| Hocamın yerini tutar mı? / Does it replace my teacher? | Hayır. Ders arasındaki günleri doldurur. / No. It fills the days between lessons. |
| Sesim kaydediliyor mu? / Are my recordings stored? | Kişisel çalışma telefonda kalır. Koroda kayıt yalnız sen gönderince koronun Drive'ına gider. Sesin model eğitmek için kullanılmaz. / Personal practice stays on your phone. In a choir, a recording goes to the choir's Drive only when you send it. Your voice is not used to train models. |
| Hangi dillerde? / Which languages? | Türkçe ve İngilizce. / Turkish and English. |
| Plus nedir? / What is Plus? | Gerçek bir eğitimcinin kaydını dinleyip kendisinin yazdığı yorum. Hazırlanıyor; bekleme listesine katılabilirsin. / A real educator listens to your recording and writes feedback. Coming later; join the waitlist. |

## 9. `/range` iniş sayfası (kart QR'ı için)

Kart linki doğrulanınca (domain + AASA/assetlinks) açılır.

- TR: **Bu bir Vocalart ses aralığı kartı** · Kartta görünen, ölçülen aralıktır; ses tipi değildir. Kendi aralığını ölçmek için uygulamayı indir. [rozetler]
- EN: **This is a Vocalart vocal range card** · It shows a measured range, not a voice type. Download the app to measure yours.
- Sayfada kişisel veri yok; URL'de sonuç parametresi yok (privacy).

## 10. Yazım kontrolü

Başlık, CTA ve reklam satırlarında uzun tire yok. "X değil, Y" kalıbı yalnız ürünün kendi "ses tipi değildir" uyarısında. Rakip adı yok.
