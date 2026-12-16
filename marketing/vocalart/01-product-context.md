# 01 — Ürün bağlamı, konumlandırma ve mesaj hiyerarşisi

Skill: product-marketing, customer-research · Kaynak: `PRODUCT.md`, ADR-042/043/047, `LEARNING_MODEL.md`, `HUMAN_REVIEW.md`, `PRODUCT_PLAN_PERSONAL_CHOIR.md`.
Diğer marketing skill'lerinin okuduğu kısa sürüm: `.agents/product-marketing.md`.

> **Müşteri dili uyarısı:** Repo'da gerçek kullanıcı görüşmesi, yorum veya anket yok. Aşağıdaki "müşteri dili" satırları **hipotezdir**; Agora Voice pilotu ve ilk 10 öğrenci görüşmesinden sonra gerçek cümlelerle değiştirilmeli (bkz. "Araştırma planı").

## 1. İddia durumu tablosu (bütün paketin omurgası)

Bir özellik bu tabloda "canlı" değilse ASO, landing, reklam, UGC brief veya e-postada **mevcut** gibi anlatılmaz.

| Konu | Bugünkü durum | Pazarlamada nasıl anılır |
|---|---|---|
| Kulak eğitimi (nota, aralık, akor, dizi, progresyon; dokunmalı) | Kodda, ölçülmüş doğruluk | Serbestçe |
| Ses aralığı testi + 9:16 kart | Kodda; mikrofon, **cihazda doğrulanmadı**, "gösterge" | "Aralığını ölç, kartını paylaş"; doğruluk oranı yok, ses tipi yok |
| Kartta app linki / QR | Fail-closed; domain + AASA/assetlinks bekliyor | Yayın öncesi "link yakında"; kart görsellerinde QR gösterme |
| Fiziksel cihazda pitch doğruluğu (±20 cent) | **Doğrulanmadı.** Yayın kapısı | Hiçbir sayı yok. "Hangi notada, hangi oktavda kaçtığını gösterir" (davranış) denebilir |
| Ritim / Hafıza mikrofon turları | Kayıtlı, **GÖSTERGE · cihazda doğrulanmadı** | "Alkışla ritim, ezgi yankısı çalışması"; ölçüm/puan vaadi yok |
| Ezgi/ritim dikte, derece modu, nefes, deneme sınavı | Kodda | Serbestçe; deneme sınavı "puansız" |
| Aralıklı tekrar + seviye yıldızları | Kodda (b5353f0) | Serbestçe |
| Günün meydan okuması, haftalık lig, arkadaşlar/sıralama | Kodda; RANK-01 sunucu canlı, **imzalı e2e test koşmadı** | Mağaza yayınından önce cihazda denenmeli; ilk ekran görüntülerinde öne çıkarma |
| Streak / hatırlatma | Kodda | Baskısız dil ile |
| Maskot "Vocalart" (muhabbet kuşu) | Ücretsiz, kodda | Serbestçe |
| Ek maskot karakterleri | Planlı; **onaylı çizimi olmayan satılmaz** | Yalnız onaylı çizimi olanlar; diğerleri "yakında" bile denmez |
| Koro modülü | Kodda, davetle; kullanıcı doğrulaması yok; pilot hazırlanıyor | "Koronla dene" + pilot başvurusu; fiyat yok |
| 2/3/4 sesli akor kayıtları | **Kapalı**, kayıt bekliyor | Anılmaz |
| AI açıklama (`gpt-4o-mini`) | Kod var, **deploy yok** | Anılmaz ya da "yakında" değil, hiç |
| Plus (gerçek eğitimci yorumu) | Önizleme; **fiyat, kota, eğitimci havuzu yok** | Yalnız bekleme listesi: "Gerçek eğitimci yorumu, hazırlanıyor" |
| Premium | Altyapı kodda, satış ve kilit kapalı | Yayın günü mağaza fiyatıyla; o güne kadar "şu an her şey ücretsiz" |
| Veli onayı (13–17) | Kodda + `site/veli-onayi.html`; deploy durumu ayrı | Veli bölümünde süreç anlatılır |
| Analitik funnel | Sağlayıcı yok | 13'te önkoşul |
| Kullanıcı sayısı, yorum, puan, basın, eğitimci onayı, yüzdelik | **Yok** | `[DOLDUR]` ya da hiç |

## 2. Konumlandırma

**Kategori (rafta nerede):** Kulak eğitimi ve solfej uygulaması (TR: "kulak eğitimi", "solfej", "konservatuvar hazırlık"; EN: "ear training", "aural skills", "solfège"; deşifre egzersizi olmadığı için "sight singing" kullanılmaz).

**Konum cümlesi (iç kullanım):**
> Müzik kulağını, ritmini, müzikal hafızasını ve sesini her gün 10 dakikada çalıştırmak isteyen öğrenciler için Vocalart, önce öğreten sonra ölçen bir kişisel koçtur. Test bankalarından farkı: her hatada neyin (nota, oktav, zamanlama) kaçtığını gösterir ve bir sonraki adımı kendisi kurar. Türkçe konservatuvar sınavı bağlamıyla ve koro modülüyle gelir.

**Üç ayak (dürüst ölçüm + öğreten döngü + koro):**

1. **Dürüst ölçüm.** Puanı yapay zekâ tahmin etmez; deterministik analiz verir. Ölçülemeyen "henüz ölçülmedi" kalır, yanlış oktav doğru sayılmaz, geçersiz deneme puan üretmez.
2. **Öğreten döngü.** Mikro ders → yönlendirilmiş dinleme → destekli üretim → ipucusuz hatırlama → transfer → gecikmeli kontrol. Ardından aralıklı tekrar (14/30/60/120 gün).
3. **Koro.** Şef partisyon ve ödev kurar, korist kaydını gönderir, şef dinleyip yorum yazar. Kayıtlar koronun kendi Google Drive'ında.

**İç slogan (dışarıda kullanılmaz, rakip adı içerir):** "Duolingo kadar sürükleyici, EarMaster kadar profesyonel."

## 3. Personalar

| # | Persona | Kim | Asıl iş (JTBD) | Gerilim | Vaadimiz | Kanal |
|---|---|---|---|---|---|---|
| P1 | **Kendi kendine öğrenen** | 16–40, enstrüman çalan ya da şarkı söyleyen, teori bilgisi dağınık | "Duyduğumu tanımak, kulaktan çalmak, detone olmadan söylemek istiyorum" | Teori kitabı sıkıcı, YouTube dağınık, nereden başlayacağını bilmiyor | Her gün 10 dk, kaldığı yerden devam eden bir rota; hata açıklaması | TikTok/Reels, mağaza araması, Reddit |
| P2 | **Konservatuvar / müzik sınavı adayı** | 13–18 (GSL, konservatuvar, müzik öğretmenliği), çoğu hocasız ya da haftada 1 ders | "Özel yetenek sınavındaki ezgi tekrarı, aralık, ritim ve müzikal bellek bölümlerine evde hazırlanmak" | Sınav kaygısı, kontenjan küçük, hocayla aradaki 6 gün boş | Sınav biçimine benzeyen çalışma + hata açıklaması + deneme sınavı (puansız) | Hocalar, YouTube "konservatuvar hazırlık", velier, Instagram |
| P3 | **Veli** | 35–55, çocuğu sınava hazırlanıyor ya da müzikle uğraşıyor | "Çocuğumun ders arası evde düzenli ve güvenli çalışmasını istiyorum" | Ders ücretleri yüksek, ekran süresi kaygısı, uygulamanın güvenliği | Reklamsız, baskısız, 13 yaş altı hesapsız, 13–17 veli onaylı; çalışma günleri görünür | Facebook/Instagram, veli WhatsApp grupları (hoca üzerinden), arama |
| P4 | **Şan / müzik / solfej hocası** | Özel ders veren ya da kursta çalışan | "Öğrencim derse hazırlıklı gelsin; ders arasında ne çalıştığını bileyim" | Öğrenci evde çalışmıyor, ödev takibi yok | Öğrencinin evde kullanacağı ücretsiz başlangıç + affiliate geliri; ileride öğretmen paneli (TEACH-01 yerel) | Doğrudan görüşme, LinkedIn, Instagram |
| P5 | **Koro şefi** (amatör/kurum koro) | 35–70, 20–60 kişilik amatör koro; koristlerin bir kısmı 55+ | "Koristler provaya partisini öğrenmiş gelsin; kimin hazır olduğunu göreyim" | WhatsApp'ta ses kaydı kaosu, prova süresi nota öğretmeye gidiyor | Partisyon + ödev + kayıt + yorum tek yerde, dosyalar koronun Drive'ında | Koro ağları, festival/dernek, şef tavsiyesi |

**Anti-persona:** profesyonel stüdyo vokalisti (canlı DAW, pitch correction arıyor); popüler şarkı söyleyip puan almak isteyen karaoke kullanıcısı (lisanslı katalog yok); "ses tipimi söyle" diye tek test isteyen (bunu yapmıyoruz).

### Ödeyen ↔ kullanan

| Kullanan | Ödeyen | Not |
|---|---|---|
| P1 | P1 | Bireysel Premium |
| P2 (13–17) | P3 (veli) | Premium satın alma veli onayından sonra açılır |
| P2 (18+) | P2 | |
| Hocanın öğrencisi | Öğrenci/veli; ileride kurum lisansı | REV-01 #1, henüz satış ürünü değil |
| Korist | Şef/kurum (Koro paketi) | Koro paketi Premium'u açmaz |

## 4. JTBD dört kuvvet

| Kuvvet | İçerik (hipotez) |
|---|---|
| **İtme** | Test bankası uygulamaları doğru/yanlış der, nedenini söylemez; İngilizce arayüz ve sabit-do terminolojisi; hoca dersi arası boşluk; koro kayıtları WhatsApp'ta kayboluyor |
| **Çekme** | Türkçe, movable-do; hata açıklaması; 10 dakikalık rota; ses aralığı kartı; koro ödevleri |
| **Alışkanlık** | YouTube videoları, eski PDF solfej kitapları, hoca kayıtları, ücretsiz İngilizce uygulamalar |
| **Kaygı** | "Mikrofon sesimi doğru duyuyor mu?", "Çocuğum için güvenli mi?", "Bir abonelik daha", "Sesim kayda geçip paylaşılır mı?" |

Kaygılara cevap: kulaklık önerisi ve "ölçülemediyse puan yok" kuralı; reklam yok, 13 altı hesapsız; ilk basamak ücretsiz; kayıt açık eylem olmadan hiçbir yere gitmez.

## 5. Değer önerisi

| Kitle | TR | EN |
|---|---|---|
| Genel | Kulağını, ritmini ve sesini her gün 10 dakikada çalıştır. Vocalart hatanı gösterir, sonraki adımı kurar. | Train your ear, rhythm and voice in 10 minutes a day. Vocalart shows what slipped and sets up your next step. |
| Konservatuvar | Özel yetenek sınavının işitme bölümlerine evde hazırlan: ezgi tekrarı, aralık, ritim, müzikal bellek. | Prepare for the aural part of music-school entrance exams at home: melody echo, intervals, rhythm and musical memory. |
| Veli | Ders arasında evde düzenli çalışma. Reklam yok, baskı yok, 13–17 yaş hesapları sizin onayınızla. | Steady practice at home between lessons. No ads, no pressure, and accounts for ages 13–17 need your consent. |
| Hoca | Öğrencin derse hazırlıklı gelsin. Evde çalışacağı Türkçe kulak eğitimi. | Students arrive ready. Ear training at home, in their language. |
| Şef | Partisyon, ödev, kayıt ve yorum tek yerde. Kayıtlar koronun kendi Drive'ında. | Parts, assignments, recordings and feedback in one place. Recordings stay in your choir's own Drive. |

## 6. Mesaj hiyerarşisi

1. **Ana mesaj:** Her gün 10 dakika; kulak, ritim, hafıza ve ses. / 10 minutes a day for your ear, rhythm, memory and voice.
2. **Kanıt mesajı (nasıl):** Hatanı gösterir: hangi nota, hangi oktav, hangi vuruş. / It shows what slipped: which note, which octave, which beat.
3. **Kanca mesajı (edinim):** Ses aralığını ölç, kartını paylaş. / Measure your vocal range and share your card.
4. **Güven mesajı:** Ölçemediği şeye puan vermez. / If it can't measure it, it doesn't score it.
5. **Segment mesajları:** konservatuvar hazırlık; veli güvencesi; koro.
6. **Teklif:** İlk basamak her beceride ücretsiz. Yıllık planda 7 gün ücretsiz deneme. (Satış açılınca.)

## 7. İtirazlar

| İtiraz | Cevap |
|---|---|
| "Telefon mikrofonu sesimi doğru duyar mı?" | Kulaklık önerilir; uygulama ölçemediği denemeye puan vermez. Cihaz doğruluk testi `[DOLDUR: F0 sonucu]` tamamlanmadan sayı verilmez. |
| "Ücretsiz uygulamalar var" | Kulak eğitimi ve günlük rota ücretsiz; her becerinin ilk basamağı ücretsiz. Premium derslerin devamıdır. |
| "Hocamın yerini tutar mı?" | Tutmaz, tutmayı iddia etmez. Ders arasını doldurur. |
| "Çocuğum için güvenli mi?" | Reklam yok, 13 altı hesapsız kullanır, 13–17 veli e-posta onayı, kayıt açık eylem olmadan gönderilmez. |
| "Koristlerim teknolojiyle aram iyi değil" | Pilot koroyla birlikte kurulum `[DOLDUR: pilot sonrası şef cümlesi]`. |

## 8. Ses ve kelime seçimi

| Nitelik | Anlamı | Anlamı değil | Uygulamadan gerçek satır |
|---|---|---|---|
| Sade | Tek cümle, tek eylem | Çocuksu | "Az ama her gün, çok ama seyrekten iyidir." |
| Cesaretlendirici | Çalışmayı takdir eder | Abartılı övgü | "Bildiklerini tekrar ettirmeyeyim; nereden başladığını söyle." |
| Dürüst | Bilmediğini söyler | Teknik özür | "Ölçülen aralık · ses tipi veya yetenek değil" |

**Kullan:** çalış, dinle, söyle, hatanı gör, ölç, aralık, kulak, ritim, hafıza, sıradaki adım, gösterge, karışanlar.
**Kullanma (neden):** "yetenek" ve "ses tipin" (tek testten etiket yok); "garanti", "kesin geçersin" (vaat yok); "%X kullanıcıdan iyi" (cohort yok); "AI koç seni dinliyor" (AI puan vermez); "son şans", "sadece bugün" (FOMO yok, kitlede reşit olmayanlar var); "hata/yanlışlar" sonuç ekranında ("karışanlar" ve "yeniden bakılacak" kullanılıyor); **Resonia** (iç kod adı).

**Sözlük:**

| Terim | Anlam |
|---|---|
| Gösterge / indicative | Ölçüldü ama cihaz doğruluğu doğrulanmadı |
| Movable-do | Göreli solfej; "do" tonun birinci derecesi |
| Ara durak | Beceri yolundaki kontrol dersi |
| Basamak | Beceri yolu seviyesi; ilki ücretsiz |
| Partisyon / parti | Korodaki ses grubu (S/A/T/B); aralık testinden atanmaz |

## 9. Araştırma planı (customer-research)

Gerçek müşteri dili olmadan copy hipotezdir. İlk 3 hafta:

1. **Agora Voice koristleri (≈35):** 8 kısa görüşme (15 dk). Sorular: "Partini evde nasıl çalışıyorsun?", "Son prova öncesi ne zorladı?", "Aralık kartını kime gösterirdin?" Kayıt değil not; izinle alıntı.
2. **Konservatuvar adayları:** 5 aday + 2 hoca. "Sınavın hangi bölümü en çok korkutuyor?", "Şu an evde ne kullanıyorsun?"
3. **Veliler:** 3 görüşme. "Bir müzik uygulamasına ödeme yapmadan önce neyi bilmek istersiniz?"
4. **Mağaza yorum madenciliği:** EarMaster TR, Perfect Ear, Complete Ear Trainer yorumlarında "Türkçe", "anlamadım", "neden yanlış" geçen satırlar. Örneklem ve tarih not edilir; alıntı pazarlamada kullanılmaz, yalnız dil kaynağı.

Çıktı: `.agents/product-marketing.md` "Customer Language" bölümü gerçek cümlelerle güncellenir (sürüm v2).
