# Ses eğitimi programı · revizyon planı

Tarih: 2026-12-09 · Durum: **plan, kod yok** · Taban: `design-exports/ilerleme-agaci-2026-12-09/index.html` (17 seviye) · Kanıt: `reports/Bir yıllık koro eğitim planı.md`

**Kapsam dışı:** Nefes rehberi ("al 4 · tut 2 · ver 6") ve ses ısınması olduğu gibi kalır (kullanıcı kararı, 2026-12-09). Akor adımları kayıt bekleme kuralıyla aynen sürer.

**Değişmeyenler:** 17 seviye, biriken havuz, iki gün kuralı, 7 günlük pekiştirme, 14/30/60/120 günlük tekrar, yıldızlar, en az iki alıştırma bitmeden kontrolün açılmaması ve dikte adımlarının kontrole girmemesi.

## 1. Yeni: Söyleme hattı

Her seviyeye, o seviyede dinlenen sesi **söyleten** bir adım eklenir. Mevcut ders içi "Söyle" kartı (`PitchSingCard`) kullanılır. Bu kart:

- puan vermez,
- hedef sesi öğrencinin ölçülmüş aralığına taşır,
- yalnız doğru oktavda ölçülen denemeyi kutlar.

**Kurallar**

| Konu | Kural |
|---|---|
| Seviyeye etkisi | İsteğe bağlı adım. Kontrolü açmaz, kapatmaz; kontrole girmez. |
| Ölçüm | Yalnız gösterim: cent sapması ve "doğru nota", "doğru nota, yanlış oktav" ya da "ölçülemedi" durumu. Puan, XP ve yıldız yok. |
| Oktav | Yanlış oktav başarı sayılmaz. Ölçülemeyen deneme boş kalır, başarısızlık da yazılmaz. |
| Ön koşul | Ses aralığı ölçülmediyse ilk Söyle adımı ses aralığı testidir. |
| Sayılma kapısı | Gerçek cihaz ve mikrofon benchmark'ı ile eğitimci onayı tamamlanınca Söyle adımı "öğrenildi" sayılabilir. O zamana kadar sayılmaz. |

**Seviye eşlemesi.** Tonal işlev bu hatta erkenden başlar (aşağıdaki 2. maddeye bakın).

| Seviye | Dinleme içeriği | Söyle adımı |
|---|---|---|
| 1 | Yön, vuruş | Tek sesi eşle ve 3 sn tut |
| 2 | 3–4 notalık ezgi şekli | 3 notalık çıkan ya da inen motifi yankıla |
| 3 | Tam ses, yarım ses | İki sesi söyle (1–2, 1–♭2) |
| 4 | Üçlüler | Tonik üçlüsü: 1-3-5, 5-3-1 |
| 5 | Beşli, dörtlü | 1-5-1, 1-4-1 ve 5-6-5 |
| 6 | Derece 1, 3, 5 | Ton kurulduktan sonra istenen dereceyi söyle (1, 3, 5) |
| 7 | Derece 2, 4, 6 ve ritim diktesi | Dereceyi söyle (2, 4, 6); ezgi diktesinden önce "önce söyle" |
| 8 | Yeden ses, oktav | 7-1 çözülmesi; 1-8 |
| 9 | 6'lılar; majör ya da doğal minör | Dizinin ilk beş sesi: 1-2-3-4-5 ve 1-2-♭3-4-5 |
| 10 | Armonik minör, iki yön | Aşağı aralıklar: 8-5, 5-3, 3-1 |
| 11 | 7'liler, pentatonik | Pentatonik motif: 1-2-3-5-6 |
| 12–14 | Triton, modlar, değiştirilmiş dereceler, pes ve tiz | Ezgi yankısı merdiveni (`MelodyEcho`): 5 notalık seviyeler |
| 15–17 | Karma | Ezgi yankısı 6–8 nota, başka tonda (transpoze) |

12. seviyeden sonrası mevcut ezgi yankısı basamaklarını yeniden kullanır. Makam renkli basamaklar (Hicaz, Kürdi, Nikriz) 12 eşit tamperamanla yaklaşık kalır ve ölçümde mikrotonları iddia etmez.

## 2. Ton merkezi daha erken

**Sorun.** 3–5. seviyedeki aralıklar tonsuz soruluyor; ton ancak 6. seviyede kuruluyor. Araştırma tonun önce geldiğini söylüyor: dinleyici ilk iş olarak toniği çıkarıyor.

**Öneri (hafif yol).** Seviye sırası değişmez.

- 3–5. seviyede her aralık turundan önce kısa bir ton kurma çalar: 1-3-5-8-5-3-1. Soru yine aralığı sorar.
- Tonal işlev Söyleme hattında 4. seviyeden başlar (1-3-5).
- Kısa maddeler tonu kendi başına kurmayabilir; ton genellikle 6–8. notada algılanır. Bu yüzden 6. seviyeden itibaren derece sorusundan önceki ezgisel bağlam korunur.

**Ağır yol** (önerilmiyor, eğitimciye sorulur): derece 1-3-5'i 4. seviyeye çekmek. Bu yol seviye kimliklerini ve onaylı 6–17 tasarımını değiştirir.

## 3. Ritim: uzunluk yerine kavram merdiveni

**Bugün.** Ritim seviye başına vuruş sayısıyla zorlaşıyor (4'ten 16'ya, sonra usta tur). Bu 2026-11-15 kullanıcı kararı; aşağıdaki öneri onu değiştirir, onay ister.

**Öneri.** Her seviyede bir ritim kavramı eklenir; uzunluk ikincil kalır ve 8–12 vuruşla sınırlanır. Mevcut veri modeli (vuruş zamanı listesi) bunları taşır. Aksak gruplama sesi "Alkışla ritim" çalışmasındaki aksak sayımından alınır.

| Seviye | Yeni ritim kavramı |
|---|---|
| 1 | Eşit dörtlükler, sekizlik çiftleri (bugünkü gibi) |
| 2 | Dörtlük sus |
| 3 | İkilik ve birlik (uzun değerler) |
| 4 | Vuruş arasına düşen giriş (bugünkü gibi) |
| 5 | Noktalı dörtlük ve sekizlik |
| 6 | 2/4 ile 3/4: vurgulu ölçü hissi; ölçü türünü tanıma |
| 7 | On altılık grupları |
| 8 | 6/8 (bileşik ölçü) |
| 9 | Senkop (aksatım) |
| 10 | Aksak 5/8 (2+3) |
| 11 | Aksak 7/8 (2+2+3 ve 3+2+2) |
| 12 | Aksak 9/8 (2+2+2+3) |
| 13 | Üçleme |
| 14 | Değişen ölçü |
| 15–17 | Usta tur: karışık kavramlar, nokta yok, tek dinleme, 12–16 vuruş |

Etiketlerde usul adı yerine "gruplama" yazılır (ör. "7/8 · 3+2+2"). 10/8 eğitimci onayına kadar programa girmez. Geçilmiş seviyeler geri alınmaz; değişen içerik yeni alıştırma kimliğiyle gelir.

## 4. Geçme ölçütü

| Seviye | Bugün | Öneri | Tahminle bir turu geçme |
|---|---|---|---|
| 1–2 (iki seçenek) | 4 soruda 3 doğru | 8 soruda 7 doğru (4 Aralık "iki seçenek = 8/7" kuralı) | %31 → %3,5 |
| 3 (tam mı yarım mı) | 4 soruda 3 doğru | Karar senin: 2026-12-04'te 3/4 bilinçli olarak tutuldu | %31 |

Diğer ölçütler (6'da 5, ritimde 80 ms, dikteler) değişmez.

## 5. Hedefe göre Bugün adımları

| Hedef | Bugün | Öneri |
|---|---|---|
| Sesimi hazırlamak | Aralık ölçüldükten sonra ses adımı "Kaç ses duyuyorsun?" | Ses adımı = o seviyenin **Söyle** adımı |
| Koro provasına hazırlanmak | Aynı | Söyle adımı; "Kaç ses" haftada bir dinleme adımı olarak kalır |
| Konservatuvar sınavı | Bir gün ezgi yankısı, ertesi gün alkış | Değişmez; Söyle adımı ders adımının yanında isteğe bağlı görünür |
| Müziğe başlangıç, kulak | Söyleme yok | Söyle adımı 8 dakikalık ve daha uzun günlerde isteğe bağlı görünür |
| Konuşma ve sahne | Yalnız nefes | Değişmez (kapsam dışı) |

## 6. Ezgi diktesi

| Bugün | Öneri | Seviye |
|---|---|---|
| Hep Do majör, Do'dan başlar | Önce Do majör; 10. seviyeden itibaren Sol ve Fa majör; 13. seviyeden itibaren la minör | 10+ |
| Yazmadan önce söyleme yok | Puansız "önce söyle" adımı: ezgiyi söyle, sonra klavyeden yaz | 6+ |
| Yalnız klavye | İkinci cevap biçimi: derece numaraları (1–7) | 8+ |

Tuş adları sabit Do adları olarak kalır (Do Re Mi).

## 7. Terim

Ekranlarda yalnız **tiz/pes** kullanılır. 1. seviyenin ilk örneğinde bir kez "(ince/kalın)" açıklaması görünür. Bu konuda araştırmada kaynak yok; bu bir ürün önerisi.

## 8. Eksiklerin sırası

1. **Ölçü türleri ve aksak:** 3. madde ile programa giriyor.
2. **Tonu değişen dikte:** 6. madde ile giriyor.
3. **Armonik (birlikte çalan) aralık:** İki sesin aynı anda çalınması akor kuralına tabi. Hazır iki sesli piyano kayıtları gelene kadar programa girmez; serbest pratikteki hali değişmez.
4. **Porte okuma ve deşifre:** Ayrı bir paket olarak sonraya kalır.

## 9. Fazlar

| Faz | İş | Kapı |
|---|---|---|
| **1** | Söyleme hattı (puansız, isteğe bağlı) 1–11. seviyelerde; hedef adımları (5. madde); tiz/pes terimi; 3–5. seviyede ton kurma | Kod ve test; seviyeyi etkilemez |
| **2** | Ritim kavram merdiveni ve aksak gruplamaları; dikte transpozesi, "önce söyle" ve derece cevabı; Söyleme hattı 12–17 | Ritim için kullanıcı onayı (2026-11-15 kararını değiştirir) |
| **3** | Söyle adımının sayılması; armonik aralık; porte okuma | Cihaz ve mikrofon benchmark'ı, eğitimci onayı, piyano kayıtları |

## 10. Karar bekleyenler

1. 1–2. seviye ölçütü 8'de 7 olsun mu? 3. seviyede 3/4 kalsın mı?
2. Ritim, uzunluk merdiveninden kavram merdivenine geçsin mi?
3. Ton merkezi: hafif yol mu (ton kurma ve Söyle hattı), ağır yol mu (dereceyi 4. seviyeye çekmek)?
4. Söyle adımı Bugün'de hangi hedeflerde varsayılan olsun?
5. Tiz/pes tek terim olsun mu?
6. İlerleme ağacı sayfası bu revizyonla güncellensin mi? Eğitimcilere yeni sorular eklenir.

## 11. Uygulama durumu (2026-12-09)

Kullanıcı "Faz 1-2-3'ü yap sırayla" dedi; 10. maddedeki öneriler onaylanmış sayıldı. Nefes rehberine ve ısınmaya dokunulmadı.

**Faz 1, yapıldı:**

- Her seviyede (1–17) isteğe bağlı, puansız bir **Söyle** adımı var (`<seviye>.sing`). Kontrole girmez, paket defterine sonuç yazmaz, beceri eksenini beslemez. Ezgi yankısı turu, her yankı turu gibi geçmişe cihazda doğrulanmamış, genel puansız bir gösterge olarak yazılır. Seviye 1 tek sesi tutar (nota istasyonu); diğerleri ezgi yankısı ekranında, öğrencinin aralığına yerleşen kısa ezgilerdir. 12–17'de mevcut yankı ezgileri kullanılır.
- Söyle adımı yalnız cihazda açılır; ses aralığı yoksa önce aralık testi gelir.
- Bugün'deki ses adımı:
  - Aralık bilinmiyorsa aralık testi.
  - Canlı ses varsa o seviyenin Söyle adımı.
  - Canlı ses yoksa ya da koro hedefinin haftalık dinleme günüyse (pazartesi) "Kaç ses duyuyorsun?".
- 1–2. seviyedeki iki seçenekli turlar 8 soru, 7 doğru. 3. seviye 4'te 3 olarak kaldı.
- 3–5. seviyedeki aralık sorularının önünde ton kuran bir arpej çalar (`contentVersion` draft-2).
- Ekranlarda yalnız tiz/pes var. "(ince/kalın)" açıklaması 1. seviyenin ilk örneğinde bir kez görünür.

**Faz 2, yapıldı:**

- Programın ritim adımları kavram merdivenine geçti (`concept-*` kimlikleri):
  - 2: sus
  - 3: ikilik ve birlik
  - 4: vuruş arası giriş
  - 5: noktalı dörtlük
  - 6: 3/4
  - 7: on altılık
  - 8: 6/8
  - 9: senkop
  - 10: 5/8
  - 11: 7/8
  - 12: 9/8
  - 13: üçleme
- 8, 10 ve 12. seviyelerde ritim adımı yoktu. Oraya eklenen ritim adımı isteğe bağlıdır; o seviyedeki öğrencinin gereklilikleri değişmedi.
- Serbest pratikteki uzunluk merdiveni değişmedi. Usta turlar (15–17) eski haliyle kaldı.
- Ezgi diktesinde "önce söyle" uyarısı var; yalnız metin, kayıt yok.
- 8. seviyeden itibaren cevap derece numarasıyla (1–7) da verilebilir. Saklanan cevap aynıdır, puanlama değişmedi.

**2026-12-10 ek:** 5/8, 7/8 ve 9/8 program alıştırmalarında, örnekten
önce bir ölçülük gruplu hazırlık tıkları var. Seviye kontrolü ve
puanlama değişmedi. Cihazda dinleme ve eğitimci onayı açık.

**2026-12-10 ek:** Sınav hedefinde ve 8 dakika veya daha uzun
başlangıç/kulak günlerinde isteğe bağlı Söyle kartı eklenir. Canlı ses
ve kayıtlı aralık gerektirir. Otomatik akış bu kartı açmaz; Faz 3 kapalıdır.

**2026-12-11 ek:** 10. seviyede Sol/Fa majör, sonraki dikte
seviyelerinde (14 ve 17) bunlara ek doğal La minör var. Her tur tek tonda;
ilgili siyah tuşlar açık, sonuç tonu saklanır ve içerik `draft-2`'dir.
Cihazda dinleme ve eğitimci onayı bekliyor.

**2026-12-11 ek:** Ölçü tanıma (6), isteğe bağlı 2/4–3/4 dinleme
turu olarak eklendi. Değişen ölçü (14) ayrı bir isteğe bağlı 2/4 → 3/4
ritim taklididir; o alıştırma ölçüyü tanımayı puanlamaz. Eğitimci ve cihaz
kabulü açık.

**2026-12-11 ek:** 15–17 karma usta turları 12/14/16 vuruş,
noktasız ve tek tamamlanan dinlemeli olarak kodlandı. Serbest pratik
merdiveni ve mevcut seviye kayıtları değişmedi. Cihaz/eğitimci kabulü açık.

**Yapılmadı, ertelendi:**

- **Ritim:**
  - 10/8 eklenmedi.

**Faz 3, kapalı:**

- Söyle adımının sayılması için gerçek cihaz/mikrofon benchmark'ı ve eğitimci onayı gerekir.
- Armonik aralık piyano kayıtlarını bekliyor.
- Porte okuma ayrı plan ister.

Hiçbiri sahte testle geçilmiş sayılmadı.

**Yan etkiler:**

- 1. seviyedeki yön turu artık serbest pratikle aynı 8 soru ve 7/8 ölçütünü kullanıyor; bu turlar serbest pratik beceri durumuna da sayılır. Eski 4 soruluk sonuçlar sayılmaz.
- Geçilmiş seviyelerin pekiştirme ve tekrarları yeni ritim içeriğiyle gelir. Tekrar kuralı gereği hiçbir seviye, adım ya da yıldız geri alınmaz.
- Eğitimcilere gönderilen ilerleme ağacı sayfası (34d4560) bu revizyondan önceki programı gösteriyor; güncellenmesi onay bekliyor.
