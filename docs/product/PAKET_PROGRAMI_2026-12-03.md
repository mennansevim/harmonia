# Vocalart paket programı — 6 paket, 17 seviye (taslak)

**Tarih:** 2026-12-03 · **Durum:** geliştirici taslağı, eğitimci onayı yok · **Kaynak veri:** `design-exports/paket-programi-2026-12-03/build_program.py` (belge, `program.json` ve ekran tasarımı aynı tablodan üretilir).

Görsel karşılığı: `design-exports/paket-programi-2026-12-03/index.html` (program haritası, paket detayı, paket bitti → sıradaki açıldı).

**Revizyon (aynı gün):** PKG-02 ürün incelemesinin önerileri işlendi: P2 ilk dersi aynı notadan iki örnekle açılır ve 50 cent isteğe bağlı ısınmadır; dikte pratiktir; P3 derece dilini kullanır; P4 yeni akorları önce aynı kökte karşılaştırır; P5'in son seviyesi hafifledi (melodik minör, blues, ♭6/♭2 ek pratiğe taşındı); P6 "Karma Prova" oldu, ilk karma tur süresiz, birleşik ritim satırları tek desene indi, "Kaç ses?" zorunlu sıradan çıktı.

**Tek merdiven (2026-12-04, kullanıcı kararı):** Seviyeler paket başına
1'den başlamaz; tüm program tek sıradır: Seviye 1–17. Paketler yalnız bölüm
adıdır. Uygulamada öğrencinin seviyesi geçtiği en yüksek kontrolün bir
üstüdür, hiç geri düşmez; paket bitince sıradaki paket kendiliğinden açılır.
Bugün kodda Seviye 1–3 var (P1 S1–S2, P2'nin ilk seviyesi); son açık seviye
geçilince "Seviye 4 hazırlanıyor" denir. Kayıtlı adım kimlikleri
(`steps-leaps.l1…`) değişmedi.

## 1. Neden

Bugün kodda tek paket var: **Müziğe Başlangıç** (2 seviye). İkisini geçen öğrenci "Paket tamamlandı" kartında kalıyor; sıradaki paket tanımlı olmadığı için açılacak bir şey yok. Bu belge, uygulamada zaten çalışan içerikten (aralık/derece/akor/dizi/yürüyüş merdivenleri, ritim merdiveni, dikteler) ses kaydı gerektirmeden kurulabilen, birbirini tekrar etmeyen ve kademeli zorlaşan bir program önerir.

## 2. Tasarım kuralları

1. **Bir adım, bir eksen.** Her adım tam olarak bir şeyi zorlaştırır: *Yeni öğe*, *Yeni görev türü*, *Uzunluk*, *İncelik (daha yakın sesler)*, *Yön*, *Bölge (pes/tiz)*, *Görsel yardım kalkar*, *Dinleme hakkı azalır*, *Süre sınırı*, *Karma havuz*, *Yeni ritim figürü*.
2. **Yeni öğe bir kez tanıtılır**; sonra yalnız başka bir eksende (yön, bölge, süre, dinleme hakkı) geri gelir. Aynı (tür, içerik) çifti programda iki kez yok.
3. **Havuz yalnız büyür.** Her becerinin cevap havuzu paketten pakete genişler, hiç daralmaz.
4. **Seviye biçimi:** P1'de 5 alıştırma + 1 kontrol. P2–P6'da **4 alıştırma + 1 kontrol**: yeni görev türleri (aralık, akor, dikte) tek tek daha uzun sürüyor; bir seviye ~20 dakikada kalsın diye.
5. **Kontrol iki bölüm**, ikisi de o seviyenin kendi adımlarından; başarısız bölüm ilgili adımı tekrar önerir (P1 kuralı). İki eksenli ritim adımı (11 vuruş, noktasız) ve kayıt bekleyen adımlar kontrole girmez.
6. **Geçme ölçütü yeni uydurulmaz.** Dinleme bölümleri: kullanıcı kararı **4'te 3**. Ritim: mevcut `RhythmNextStepPolicy.isClean`. Yeni görev türleri (aralık, derece, akor, dizi, yürüyüş, dikte) için ölçüt: **karar gerekli** (öneri: aynı 4'te 3; diktede nota başına eşleşme için ayrı karar).
7. **Mikrofon kontrollere girmez.** Söyleme adımları ayrı, isteğe bağlı şerittir (§6).
8. **Kontrol seviyenin yeni öğesini sorar.** Yeni öğe tanıtan her seviyede kontrolün en az bir bölümü o adımdan gelir; kontrol turunda yeni öğenin gerçekten sorulması ayrıca garanti edilmeli (soru seçimi yeni geliştirme).
9. **Dikte pratiktir.** "Duyduğun notaları klavyeden sırala" çalışmasıdır; kontrole girmez, yeterlik sayılmaz. Yeterlik olması için yeri ve ölçütü ayrıca kararlaştırılmalı.
10. **Derece dili.** Ton her soruda değiştiği için hedef "Do" değil "1. derece"dir (Sol majörde 1-3-5 = Sol–Si–Re).
11. **Yeni akor önce aynı kökte.** Yeni akor, tek sesi değişen eski akorla aynı kökte karşılaştırılır (Do ↔ Do7: +Si♭; Do maj7 ↔ Do7: Si ↔ Si♭); sonra önceki akorlar seçeneklere döner.
12. **Bir seviyede en fazla üç havuz büyür**; geri kalan adımlar önceki öğeleri yeni bir eksende yeniden duyurur.

## 2a. İlk pilot: P1 → P2 Seviye 1

- P1'in bitiş ekranında ana düğme **"Tam ses ve yarım sese başla"**; P1'i tekrar etme seçeneği kalır. Bugün ve Egzersizler aynı paket ve adımdan devam eder.
- P2 S1 ücretsiz deneme olarak açılır; mevcut dinleme (4'te 3) ve ritim (`isClean`) ölçütleri korunur.
- **Karar sorusu:** P1'i bitiren öğrenci P2'yi kendi başına buluyor mu, ve ertesi oturumda **farklı bir başlangıç notasından** çalınan tam ses ile yarım sesi ayırt edebiliyor mu?
- Gözlem: P1'den devamı bulanlar, ilk aralık sorusunda isteneni anlayanlar, oturum süresi. P2'nin kalanını açma kararı bu gözleme dayanır.
- Açık kararlar: aralık kontrolünün ölçütü, P2'nin kalıcı ücretsiz olup olmadığı.

## 3. Program özeti

| # | Paket | Seviyeler | Ne kazandırır | Süre (10 dk/gün) | Erişim |
|---|---|---|---|---|---|
| P1 | **Müziğe Başlangıç** *(kodda var)* | Yön ve vuruş → Kısa motifler | İki sesin yönünü ve düzenli vuruşu duyar, kısa bir motifin şeklini söylersin. | 1 hafta | Ücretsiz |
| P2 | **Adımlar ve Atlamalar** | Tam ses, yarım ses → Üçlüler → Beşli ve dörtlü | Tam ses ile yarım sesi, üçlüleri, dörtlü ve beşliyi ayırır; üç-dört notalık ezgiyi yazarsın. | 1–2 hafta | Ücretsiz (öneri) |
| P3 | **Tonal Merkez** | 1., 3. ve 5. derece → Dizinin basamakları → Yeden ses ve ilk akorlar | Kadanstan sonra tonun merkezini ve yedi derecesini bulur; aralıkları inerken de tanır, majör/minör akoru ayırırsın. | 2 hafta | Premium (öneri) |
| P4 | **Renkler** | Altılılar ve diziler → Gerilim → Yedililer | Altılı ve yedili aralıkları, yedili akorları ve ilk dizileri tanırsın; ritim merdivenini bitirirsin. | 2 hafta | Premium (öneri) |
| P5 | **Yürüyüşler ve Modlar** | Kadans → Pop yürüyüşleri → Minör renk | Pop ve klasik akor yürüyüşlerini, modları ve değiştirilmiş dereceleri tanırsın; ritmi tek dinlemede yakalarsın. | 2–3 hafta | Premium (öneri) |
| P6 | **Karma Prova** | Karışık havuz → Süreli → Karma işitme denemesi | Yeni öğe yok: öğrendiklerini önce süresiz, sonra süreli ve tek dinlemeyle karışık kullanırsın. | 2–3 hafta | Premium (öneri) |

Ücretsiz/Premium ayrımı **öneridir**, karar senin.

## 4. Becerilerin paketlere dağılımı

| Beceri | P1 | P2 | P3 | P4 | P5 | P6 |
|---|---|---|---|---|---|---|
| Sesin yönü | yeni görev türü; i̇ncelik | i̇ncelik | — | — | — | — |
| Ritim tekrarı | yeni görev türü; yeni ritim figürü; uzunluk; uzunluk; uzunluk; uzunluk | uzunluk; yeni ritim figürü; görsel yardım kalkar; uzunluk | uzunluk; uzunluk | uzunluk; uzunluk | dinleme hakkı azalır | uzunluk; uzunluk; uzunluk |
| Ezginin şekli | yeni görev türü; uzunluk | — | — | — | — | — |
| Aralık | — | +M2/m2; +M3/m3; +P5; +P4 | yön; +P8; yön | +M6/m6; bölge; +m7/M7 | +A4 | bölge; karma havuz; süre sınırı |
| Ezgi diktesi (pratik) | — | yeni görev türü; uzunluk | uzunluk; uzunluk | — | uzunluk | dinleme hakkı azalır |
| Ritim diktesi | — | yeni görev türü | uzunluk | yeni ritim figürü | — | uzunluk |
| Nota derecesi | — | — | +1/3/5; +2/4/6; +7 | — | +♭7/♯4/♭3; bölge | süre sınırı |
| Akor | — | — | +maj/min | +dom7; +dim/aug; +min7/maj7 | +hdim7/dim7 | bölge |
| Dizi | — | — | — | +major/natural_minor; +harmonic_minor; +pentatonic_major/pentatonic_minor | +dorian/mixolydian; +lydian/phrygian; bölge | süre sınırı |
| Yürüyüş | — | — | — | — | +I-IV-V-I/I-V-vi-IV; +I-vi-IV-V/I-iii-IV-V; +vi-IV-I-V/i-VI-III-VII | süre sınırı |

## 5. Paketler, seviyeler, adımlar

Durum: ✅ bugün paket adımı olarak oynatılabilir (`PackageTaskKind`: pitchPair, contour, rhythm) · 🔧 motor uygulamada var ama paket için **yeni görev türü** gerekir · ⛔ kayıt bekliyor, kapalı.

### P1 · Müziğe Başlangıç — kodda var, değişmez

*İki sesin yönünü ve düzenli vuruşu duyar, kısa bir motifin şeklini söylersin.* · 1 hafta · Ücretsiz · paket id `music-intro`

#### Seviye 1 — Yön ve vuruş

Amaç: İki sesin yönünü ve temel vuruşu kısa örnekte duymak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. İki sesin yönünü bul | Sesin yönü | `draft-perc-highlow-200` · 200 cent | Yeni görev türü | — | ✅ Bugün |
| 2. Daha yakın iki ses | Sesin yönü | `draft-perc-highlow-100` · 100 cent | İncelik (daha yakın sesler) | — | ✅ Bugün |
| 3. Vuruşu duy ve dokun | Ritim tekrarı | `draft-rhythm-quarters` · 4 vuruş | Yeni görev türü | — | ✅ Bugün |
| 4. Vuruşu sürdür | Ritim tekrarı | `draft-rhythm-eighths` · 5 vuruş | Yeni ritim figürü | — | ✅ Bugün |
| 5. Altı vuruşluk ritim | Ritim tekrarı | `ladder-rhythm-6` · 6 vuruş | Uzunluk | — | ✅ Bugün |

**Seviye 1 kontrolü:** Daha yakın iki ses (4'te 3) + Vuruşu sürdür (isClean). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 2 — Kısa motifler

Amaç: Yön ve vuruşu kısa bir motifte birlikte kullanmak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Üç notalık ezgi | Ezginin şekli | `draft-contour-3` · 3 nota | Yeni görev türü | — | ✅ Bugün |
| 2. Yedi vuruşluk ritim | Ritim tekrarı | `ladder-rhythm-7` · 7 vuruş | Uzunluk | — | ✅ Bugün |
| 3. Dört notalık ezgi | Ezginin şekli | `draft-contour-4` · 4 nota | Uzunluk | — | ✅ Bugün |
| 4. Sekiz vuruşluk ritim | Ritim tekrarı | `ladder-rhythm-8` · 8 vuruş | Uzunluk | — | ✅ Bugün |
| 5. Dokuz vuruşluk ritim | Ritim tekrarı | `ladder-rhythm-9` · 9 vuruş | Uzunluk | — | ✅ Bugün |

**Seviye 2 kontrolü:** Dört notalık ezgi (4'te 3) + Sekiz vuruşluk ritim (isClean). Geçemezsen ilgili adım tekrar önerilir.

### P2 · Adımlar ve Atlamalar

*Tam ses ile yarım sesi, üçlüleri, dörtlü ve beşliyi ayırır; üç-dört notalık ezgiyi yazarsın.* · 1–2 hafta · Ücretsiz (öneri) · paket id `steps-leaps`

#### Seviye 3 — Tam ses, yarım ses

Amaç: En küçük iki adımı ve çok yakın iki sesi ayırmak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Isınma: inceldi mi, kalınlaştı mı? | Sesin yönü | `draft-perc-highlow-50` · 50 cent | İncelik (daha yakın sesler) | — | ✅ Bugün · isteğe bağlı |
| 2. Yeni: tam ses ve yarım ses | Aralık | 2 aralık (M2, m2) · çıkan · orta bölge | Yeni görev türü | M2 (büyük 2'li), m2 (küçük 2'li) | 🔧 Yeni görev türü |
| 3. On vuruşluk ritim | Ritim tekrarı | `ladder-rhythm-10` · 10 vuruş | Uzunluk | — | ✅ Bugün |
| 4. İlk dikte: üç nota | Ezgi diktesi (pratik) | 3 nota, Do majör, Do'dan başlar | Yeni görev türü | — | 🔧 Yeni görev türü |
> **Isınma: inceldi mi, kalınlaştı mı?:** İsteğe bağlı ısınma; seviyeyi geçmek için gerekmez.
> **Yeni: tam ses ve yarım ses:** Önce aynı başlangıç notasından iki örnek: Do–Re♭ ve Do–Re. Sonra başlangıç notası değişir. Sabit başlangıç notası modu kodda doğrulanmadı (yeni geliştirme olabilir).
> **On vuruşluk ritim:** Merdivende noktalı yardımın son basamağı.

**Seviye 3 kontrolü:** Yeni: tam ses ve yarım ses (karar gerekli) + On vuruşluk ritim (isClean). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 4 — Üçlüler

Amaç: Majör ve minör renginin çekirdeğini, iki üçlüyü tanımak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yeni: büyük ve küçük 3'lü | Aralık | 4 aralık (M2, m2, M3, m3) · çıkan · orta bölge · 6 soru, taslak 6'da 5 | Yeni öğe | M3 (büyük 3'lü), m3 (küçük 3'lü) | ✅ Kodda (`draft-interval-thirds`) |
| 2. Vuruş arasına düşen giriş | Ritim tekrarı | `draft-rhythm-syncopation` · 4 vuruş | Yeni ritim figürü | — | ✅ Bugün |
| 3. Ritim diktesi: üç çizimden seç | Ritim diktesi | Basamak 1 | Yeni görev türü | — | 🔧 Yeni görev türü |
| 4. On bir vuruş, noktasız | Ritim tekrarı | `ladder-rhythm-11` · 11 vuruş | Görsel yardım kalkar | — | ✅ Bugün |
> **On bir vuruş, noktasız:** Merdivende 11 vuruşta nokta kalkar ve vuruş 1 artar: iki eksen. Bu yüzden ayrı adım ve kontrolde yok. Öneri: 10 vuruşun noktasız varyantı (yeni geliştirme).

**Seviye 4 kontrolü:** Yeni: büyük ve küçük 3'lü (karar gerekli) + Vuruş arasına düşen giriş (isClean). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 5 — Beşli ve dörtlü

Amaç: Ezgilerin en sık sıçramalarını tanımak ve dört notayı yazmak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yeni: tam 5'li | Aralık | 5 aralık (M2, m2, M3, m3, P5) · çıkan · orta bölge · 6'da 5 | Yeni öğe | P5 (tam 5'li) | ✅ Kodda (`draft-interval-fifth`) |
| 2. Yeni: tam 4'lü | Aralık | 6 aralık (M2, m2, M3, m3, P5, P4) · çıkan · orta bölge · 6'da 5 | Yeni öğe | P4 (tam 4'lü) | ✅ Kodda (`draft-interval-fourth`) |
| 3. Dikte: dört nota | Ezgi diktesi (pratik) | 4 nota, Do majör, Do'dan başlar | Uzunluk | — | 🔧 Yeni görev türü |
| 4. On iki vuruşluk ritim | Ritim tekrarı | `ladder-rhythm-12` · 12 vuruş | Uzunluk | — | ✅ Bugün |

**Seviye 5 kontrolü:** Yeni: tam 4'lü (karar gerekli) + On iki vuruşluk ritim (isClean). Geçemezsen ilgili adım tekrar önerilir.

### P3 · Tonal Merkez

*Kadanstan sonra tonun merkezini ve yedi derecesini bulur; aralıkları inerken de tanır, majör/minör akoru ayırırsın.* · 2 hafta · Premium (öneri) · paket id `tonal-centre`

#### Seviye 6 — 1., 3. ve 5. derece

Amaç: Tonal merkezi duyup üçlünün seslerini derece olarak bulmak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Tonun 1., 3. ve 5. derecesi | Nota derecesi | Kadans + 3 derece (1, 3, 5) · ton her soruda değişir | Yeni görev türü | 1, 3, 5 | 🔧 Yeni görev türü |
| 2. Altı aralık, bu kez inerek | Aralık | 6 aralık (M2, m2, M3, m3, P5, P4) · inen · orta bölge | Yön | — | 🔧 Yeni görev türü |
| 3. Dikte: beş nota | Ezgi diktesi (pratik) | 5 nota, Do majör, Do'dan başlar | Uzunluk | — | 🔧 Yeni görev türü |
| 4. On üç vuruşluk ritim | Ritim tekrarı | `ladder-rhythm-13` · 13 vuruş | Uzunluk | — | ✅ Bugün |
> **Tonun 1., 3. ve 5. derecesi:** Ton her soruda değişir: Sol majörde 1-3-5 = Sol–Si–Re. Uygulamadaki cevap etiketlerinin derece mi solfej mi gösterileceği ayrı karar.

**Seviye 6 kontrolü:** Tonun 1., 3. ve 5. derecesi (karar gerekli) + Altı aralık, bu kez inerek (karar gerekli). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 7 — Dizinin basamakları

Amaç: Majör dizinin altı basamağını ve oktavı tanımak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yeni dereceler: 2., 4. ve 6. | Nota derecesi | Kadans + 6 derece (1, 3, 5, 2, 4, 6) · ton her soruda değişir | Yeni öğe | 2, 4, 6 | 🔧 Yeni görev türü |
| 2. Yeni: oktav | Aralık | 7 aralık (M2, m2, M3, m3, P5, P4, P8) · çıkan · orta bölge | Yeni öğe | P8 (oktav) | 🔧 Yeni görev türü |
| 3. Ritim diktesi: daha yoğun | Ritim diktesi | Basamak 2 | Uzunluk | — | 🔧 Yeni görev türü |
| 4. On dört vuruşluk ritim | Ritim tekrarı | `ladder-rhythm-14` · 14 vuruş | Uzunluk | — | ✅ Bugün |

**Seviye 7 kontrolü:** Yeni dereceler: 2., 4. ve 6. (karar gerekli) + On dört vuruşluk ritim (isClean). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 8 — Yeden ses ve ilk akorlar

Amaç: Dizinin yedi derecesini tamamlamak, majörü minörden ayırmak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yeden ses: 7. derece | Nota derecesi | Kadans + 7 derece (1, 3, 5, 2, 4, 6, 7) · ton her soruda değişir | Yeni öğe | 7 | 🔧 Yeni görev türü |
| 2. Akor: majör mü minör mü? | Akor | 2 öğe (maj, min) | Yeni görev türü | maj, min | 🔧 Yeni görev türü |
| 3. Yedi aralık, yön karışık | Aralık | 7 aralık (M2, m2, M3, m3, P5, P4, P8) · yön karışık · orta bölge | Yön | — | 🔧 Yeni görev türü |
| 4. Dikte: altı nota | Ezgi diktesi (pratik) | 6 nota, Do majör, Do'dan başlar | Uzunluk | — | 🔧 Yeni görev türü |
> **Yedi aralık, yön karışık:** Kodda `mixed` her soruda rastgele yukarı/aşağı demek; armonik değil.

**Seviye 8 kontrolü:** Yeden ses: 7. derece (karar gerekli) + Akor: majör mü minör mü? (karar gerekli). Geçemezsen ilgili adım tekrar önerilir.

### P4 · Renkler

*Altılı ve yedili aralıkları, yedili akorları ve ilk dizileri tanırsın; ritim merdivenini bitirirsin.* · 2 hafta · Premium (öneri) · paket id `colours`

#### Seviye 9 — Altılılar ve diziler

Amaç: Geniş aralıkları ve majör/minör diziyi duymak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yeni: büyük ve küçük 6'lı | Aralık | 9 aralık (M2, m2, M3, m3, P5, P4, P8, M6, m6) · çıkan · orta bölge | Yeni öğe | M6 (büyük 6'lı), m6 (küçük 6'lı) | 🔧 Yeni görev türü |
| 2. Dizi: majör mü doğal minör mü? | Dizi | 2 öğe (major, natural_minor) | Yeni görev türü | major, natural_minor | 🔧 Yeni görev türü |
| 3. Yeni akor: dominant 7'li | Akor | 3 öğe (maj, min, dom7) | Yeni öğe | dom7 | 🔧 Yeni görev türü |
| 4. On beş vuruşluk ritim | Ritim tekrarı | `ladder-rhythm-15` · 15 vuruş | Uzunluk | — | ✅ Bugün |
> **Yeni akor: dominant 7'li:** Önce aynı kökte: Do majör (Do–Mi–Sol) ↔ Do7 (+Si♭). Farkı duyduktan sonra minör seçeneklere döner. Aynı kökte karşılaştırma yeni geliştirme.

**Seviye 9 kontrolü:** Yeni: büyük ve küçük 6'lı (karar gerekli) + Dizi: majör mü doğal minör mü? (karar gerekli). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 10 — Gerilim

Amaç: Simetrik akorları ve armonik minörün rengini tanımak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yeni akorlar: eksik ve artık | Akor | 5 öğe (maj, min, dom7, dim, aug) | Yeni öğe | dim, aug | 🔧 Yeni görev türü |
| 2. Yeni dizi: armonik minör | Dizi | 3 öğe (major, natural_minor, harmonic_minor) | Yeni öğe | harmonic_minor | 🔧 Yeni görev türü |
| 3. Dokuz aralık, pes ve tiz bölgede | Aralık | 9 aralık (M2, m2, M3, m3, P5, P4, P8, M6, m6) · çıkan · pes+tiz bölge | Bölge (pes/tiz) | — | 🔧 Yeni görev türü |
| 4. Ritim diktesi: senkoplu | Ritim diktesi | Basamak 3 | Yeni ritim figürü | — | 🔧 Yeni görev türü |
> **Yeni akorlar: eksik ve artık:** Önce aynı kökte: Do majör ↔ Do artık (Sol → Sol♯), Do minör ↔ Do eksik (Sol → Sol♭); sonra önceki akorlar geri gelir.

**Seviye 10 kontrolü:** Yeni akorlar: eksik ve artık (karar gerekli) + Yeni dizi: armonik minör (karar gerekli). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 11 — Yedililer

Amaç: Yedili aralık ve akorları, pentatonik dizileri tanımak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yeni: küçük ve büyük 7'li | Aralık | 11 aralık (M2, m2, M3, m3, P5, P4, P8, M6, m6, m7, M7) · çıkan · orta bölge | Yeni öğe | m7 (küçük 7'li), M7 (büyük 7'li) | 🔧 Yeni görev türü |
| 2. Yeni akorlar: minör 7 ve majör 7 | Akor | 7 öğe (maj, min, dom7, dim, aug, min7, maj7) | Yeni öğe | min7, maj7 | 🔧 Yeni görev türü |
| 3. Yeni diziler: iki pentatonik | Dizi | 5 öğe (major, natural_minor, harmonic_minor, pentatonic_major, pentatonic_minor) | Yeni öğe | pentatonic_major, pentatonic_minor | 🔧 Yeni görev türü |
| 4. On altı vuruş: merdivenin sonu | Ritim tekrarı | `ladder-rhythm-16` · 16 vuruş | Uzunluk | — | ✅ Bugün |
> **Yeni akorlar: minör 7 ve majör 7:** Önce aynı kökte: Do maj7 ↔ Do7 (yalnız Si ↔ Si♭), Do min7 ↔ Do7 (Mi ↔ Mi♭); sonra önceki akorlar seçeneklere döner.

**Seviye 11 kontrolü:** Yeni: küçük ve büyük 7'li (karar gerekli) + On altı vuruş: merdivenin sonu (isClean). Geçemezsen ilgili adım tekrar önerilir.

### P5 · Yürüyüşler ve Modlar

*Pop ve klasik akor yürüyüşlerini, modları ve değiştirilmiş dereceleri tanırsın; ritmi tek dinlemede yakalarsın.* · 2–3 hafta · Premium (öneri) · paket id `progressions-modes`

#### Seviye 12 — Kadans

Amaç: İki temel yürüyüşü ayırmak; aralıkları tamamlamak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yürüyüş: I-IV-V-I ve I-V-vi-IV | Yürüyüş | 2 öğe (I-IV-V-I, I-V-vi-IV) | Yeni görev türü | I-IV-V-I, I-V-vi-IV | 🔧 Yeni görev türü |
| 2. Yeni: triton, 12 aralık tamam | Aralık | 12 aralık (M2, m2, M3, m3, P5, P4, P8, M6, m6, m7, M7, A4) · çıkan · orta bölge | Yeni öğe | A4 (triton) | 🔧 Yeni görev türü |
| 3. Yeni modlar: Dor ve Miksolidya | Dizi | 7 öğe (major, natural_minor, harmonic_minor, pentatonic_major, pentatonic_minor, dorian, mixolydian) | Yeni öğe | dorian, mixolydian | 🔧 Yeni görev türü |
| 4. Dikte: yedi nota | Ezgi diktesi (pratik) | 7 nota, Do majör, Do'dan başlar | Uzunluk | — | 🔧 Yeni görev türü |
> **Dikte: yedi nota:** Dikte merdiveninin son basamağı.

**Seviye 12 kontrolü:** Yürüyüş: I-IV-V-I ve I-V-vi-IV (karar gerekli) + Yeni: triton, 12 aralık tamam (karar gerekli). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 13 — Pop yürüyüşleri

Amaç: Dört yürüyüşü, değiştirilmiş sesleri ve iki modu daha tanımak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yeni: I-vi-IV-V ve I-iii-IV-V | Yürüyüş | 4 öğe (I-IV-V-I, I-V-vi-IV, I-vi-IV-V, I-iii-IV-V) | Yeni öğe | I-vi-IV-V, I-iii-IV-V | 🔧 Yeni görev türü |
| 2. Değiştirilmiş dereceler: ♭7, ♯4, ♭3 | Nota derecesi | Kadans + 10 derece (1, 3, 5, 2, 4, 6, 7, ♭7, ♯4, ♭3) · ton her soruda değişir | Yeni öğe | ♭7, ♯4, ♭3 | 🔧 Yeni görev türü |
| 3. Yeni modlar: Lidya ve Frig | Dizi | 9 öğe (major, natural_minor, harmonic_minor, pentatonic_major, pentatonic_minor, dorian, mixolydian, lydian, phrygian) | Yeni öğe | lydian, phrygian | 🔧 Yeni görev türü |
| 4. Usta: on vuruş, tek dinleme | Ritim tekrarı | `ladder-rhythm-master-10` · 10 vuruş · tek dinleme | Dinleme hakkı azalır | — | ✅ Bugün |

**Seviye 13 kontrolü:** Yeni: I-vi-IV-V ve I-iii-IV-V (karar gerekli) + Usta: on vuruş, tek dinleme (isClean). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 14 — Minör renk

Amaç: İki minör yürüyüşü karşılaştırmak; önceki dereceleri ve dizileri yeni bölgelerde yeniden duymak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Yeni: vi-IV-I-V ve i-VI-III-VII | Yürüyüş | 6 öğe (I-IV-V-I, I-V-vi-IV, I-vi-IV-V, I-iii-IV-V, vi-IV-I-V, i-VI-III-VII) | Yeni öğe | vi-IV-I-V, i-VI-III-VII | 🔧 Yeni görev türü |
| 2. Minör renk akorları: yarım eksik ve eksik 7'li | Akor | 9 öğe (maj, min, dom7, dim, aug, min7, maj7, hdim7, dim7) | Yeni öğe | hdim7, dim7 | 🔧 Yeni görev türü |
| 3. On derece, pes ve tiz bölgede | Nota derecesi | Kadans + 10 derece (1, 3, 5, 2, 4, 6, 7, ♭7, ♯4, ♭3) · ton her soruda değişir · pes+tiz bölge | Bölge (pes/tiz) | — | 🔧 Yeni görev türü |
| 4. Dokuz dizi, pes ve tiz bölgede | Dizi | 9 öğe (major, natural_minor, harmonic_minor, pentatonic_major, pentatonic_minor, dorian, mixolydian, lydian, phrygian) · pes+tiz bölge | Bölge (pes/tiz) | — | 🔧 Yeni görev türü |
> **Yeni: vi-IV-I-V ve i-VI-III-VII:** Seviyenin merkezi: aynı akorlarla minörden başlayan iki yürüyüşü karşılaştır.
> **Minör renk akorları: yarım eksik ve eksik 7'li:** Önce aynı kökte: Do min7 ↔ Do ø7 (Sol → Sol♭) ↔ Do °7.

**Seviye 14 kontrolü:** Yeni: vi-IV-I-V ve i-VI-III-VII (karar gerekli) + Minör renk akorları: yarım eksik ve eksik 7'li (karar gerekli). Geçemezsen ilgili adım tekrar önerilir.

### P6 · Karma Prova

*Yeni öğe yok: öğrendiklerini önce süresiz, sonra süreli ve tek dinlemeyle karışık kullanırsın.* · 2–3 hafta · Premium (öneri) · paket id `mixed-rehearsal`

#### Seviye 15 — Karışık havuz

Amaç: Tüm aralık ve akorları her bölgede, karışık yönde, süresiz ayırmak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. 12 aralık, her bölgede | Aralık | 12 aralık (M2, m2, M3, m3, P5, P4, P8, M6, m6, m7, M7, A4) · yön karışık · tüm bölge | Bölge (pes/tiz) | — | 🔧 Yeni görev türü |
| 2. 9 akor, her bölgede | Akor | 9 öğe (maj, min, dom7, dim, aug, min7, maj7, hdim7, dim7) · tüm bölge | Bölge (pes/tiz) | — | 🔧 Yeni görev türü |
| 3. Usta: on bir vuruş | Ritim tekrarı | `ladder-rhythm-master-11` · 11 vuruş · tek dinleme | Uzunluk | — | ✅ Bugün |
| 4. Dikte: yedi nota, iki dinleme | Ezgi diktesi (pratik) | 7 nota, Do majör, Do'dan başlar · 2 dinleme | Dinleme hakkı azalır | — | 🔧 Yeni görev türü |
> **Dikte: yedi nota, iki dinleme:** Diktede dinleme sınırı kodda yok (yeni geliştirme).

**Seviye 15 kontrolü:** 12 aralık, her bölgede (karar gerekli) + 9 akor, her bölgede (karar gerekli). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 16 — Süreli

Amaç: Aynı havuzları her soru için 15 saniyede cevaplamak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. On derece, soru başı 15 sn | Nota derecesi | Kadans + 10 derece (1, 3, 5, 2, 4, 6, 7, ♭7, ♯4, ♭3) · ton her soruda değişir · 15 sn | Süre sınırı | — | 🔧 Yeni görev türü |
| 2. Dokuz dizi, soru başı 15 sn | Dizi | Tüm havuz (9) · 15 sn | Süre sınırı | — | 🔧 Yeni görev türü |
| 3. Altı yürüyüş, soru başı 15 sn | Yürüyüş | Tüm havuz (6) · 15 sn | Süre sınırı | — | 🔧 Yeni görev türü |
| 4. Usta: on üç vuruş | Ritim tekrarı | `ladder-rhythm-master-13` · 13 vuruş · tek dinleme | Uzunluk | — | ✅ Bugün |
> **On derece, soru başı 15 sn:** Sayaç ses bittikten sonra başlar. Bugün sesle birlikte başlıyor (quiz_view.dart `_startTimer`); yeni geliştirme.
> **Dokuz dizi, soru başı 15 sn:** Sayaç ses bittikten sonra başlar. Bugün sesle birlikte başlıyor (quiz_view.dart `_startTimer`); yeni geliştirme.
> **Altı yürüyüş, soru başı 15 sn:** Sayaç ses bittikten sonra başlar. Bugün sesle birlikte başlıyor (quiz_view.dart `_startTimer`); yeni geliştirme.

**Seviye 16 kontrolü:** On derece, soru başı 15 sn (karar gerekli) + Altı yürüyüş, soru başı 15 sn (karar gerekli). Geçemezsen ilgili adım tekrar önerilir.

#### Seviye 17 — Karma işitme denemesi

Amaç: Farklı becerileri tek turda, önce süresiz sonra süreli kullanmak.

| Adım | Tür | İçerik | Zorlaşan eksen | Yeni | Durum |
|---|---|---|---|---|---|
| 1. Karma tur: aralık + akor + dizi, süresiz | Aralık | 12 aralık + 9 akor + 9 dizi karışık · süresiz | Karma havuz | — | 🔧 Yeni görev türü |
| 2. Karma tur, soru başı 15 sn | Aralık | 12 aralık + 9 akor + 9 dizi karışık · 15 sn | Süre sınırı | — | 🔧 Yeni görev türü |
| 3. Usta: on altı vuruş | Ritim tekrarı | `ladder-rhythm-master-16` · 16 vuruş · tek dinleme | Uzunluk | — | ✅ Bugün |
| 4. Ritim diktesi: en üst basamak | Ritim diktesi | Basamak son | Uzunluk | — | 🔧 Yeni görev türü |
> **Karma tur: aralık + akor + dizi, süresiz:** Tek turda farklı beceri karışımı kodda yok (yeni geliştirme).
> **Karma tur, soru başı 15 sn:** Sayaç ses bittikten sonra başlar. Bugün sesle birlikte başlıyor (quiz_view.dart `_startTimer`); yeni geliştirme.

**Karma işitme denemesi:** Karma tur, soru başı 15 sn (karar gerekli) + Usta: on altı vuruş (isClean). Geçemezsen ilgili adım tekrar önerilir.

## 6. İsteğe bağlı söyleme şeridi (mikrofon, cihazda doğrulanmadı)

Paket ilerlemesini etkilemez, kontrollere girmez; ilgili paket açıldığında önerilir.

| Açıldığı yer | Çalışma | Motor |
|---|---|---|
| P2 sonrası | Tek notayı söyle | Tek ses istasyonu |
| P2 sonrası | Ezgi tekrarı 1–4 (3–4 nota) | Ezgi tekrarı merdiveni |
| P3 sonrası | Ezgi tekrarı 5–9 (5–6 nota) | Ezgi tekrarı merdiveni |
| P4 sonrası | Alkışla ritim (aksak dahil) | Alkış ritmi |
| P5 sonrası | Ezgi tekrarı 10–14 (7–8 nota) | Ezgi tekrarı merdiveni |
| P6 sonrası | Kaç ses? Hazır 2/3/4 sesli piyano kaydını dinle, sesleri alttan üste tek tek söyle — ⛔ Kayıtlar bekleniyor; kapalı (AGENTS.md). Zorunlu sırada değil. | Hazır piyano kayıtları |

### 6a. Ek pratik (zorunlu yolun dışında)

P5'in son seviyesini hafifletmek için buraya taşındı. Paket ilerlemesini etkilemez; P6 havuzları bunları içermez (9 dizi, 10 derece).

| Açıldığı yer | Çalışma | İçerik |
|---|---|---|
| P5 sonrası | Ek diziler: melodik minör ve blues | 11 dizi (9 + melodic_minor, blues) |
| P5 sonrası | Son iki kromatik derece: ♭6 ve ♭2 | Kadans + 12 derece |

## 7. Egzersizler'deki beceri yollarıyla ilişkisi

Egzersizler'deki beceri yolları (Aralık, Nota, Akor, Dizi, Yürüyüş: "Yeni: X → Karışık tekrar → Ara durak") aynı öğeleri kullanır. Aynı dersi iki isimle iki kez yapmamak için öneri:

- **Paketler ana yol**dur; Bugün ve Egzersizler'deki büyük kart paketten okur (bugün olduğu gibi).
- Beceri yolları **serbest pratik** olarak kalır. Paket adımı bir öğeyi tanıttığında, beceri yolundaki aynı "Yeni: X" dersi *"Pakette çalışıldı"* işaretiyle görünür; yine de açılabilir.
- Defterler ayrı kalır (PKG-01 kuralı): paket başarısı beceri yolunu, beceri yolu XP'si paketi geçirmez.

## 8. Yeni geliştirme listesi (program böyle yazıldığı için bugün kurulamayan kısımlar)

1. **Yeni `PackageTaskKind` türleri:** `interval`, `degree`, `chord`, `scale`, `progression` (mevcut quiz motoru, havuz + yön + bölge + süre parametresiyle), `melodicDictation`, `rhythmDictation`.
2. **Bu türlerin geçme ölçütü** (karar gerekli; öneri 4'te 3).
3. **Ritim merdiveninde 10 vuruşun noktasız varyantı** (11 vuruş adımı iki ekseni birden değiştiriyor).
4. **Diktede dinleme sınırı** (P6 S1).
5. **Karma beceri turu** (aralık + akor + dizi tek turda; P6 S3), önce süresiz sonra süreli.
6. **Sayaç ses bittikten sonra başlasın.** Bugün `quiz_view.dart` sayacı sesle birlikte başlatıyor.
7. **Aynı kökte akor karşılaştırması** (P4, P5 akor adımları).
8. **Sabit başlangıç notalı aralık girişi** (P2 S1: Do–Re♭ ↔ Do–Re); kodda doğrulanmadı.
9. **Kontrol turunda yeni öğenin sorulmasının garantisi.**
10. **Kaç ses?** — hazır 2/3/4 sesli piyano kayıtları gelene kadar kapalı ve zorunlu sırada değil.
11. **Bulgu:** beceri yolundaki "Birlikte çalınan" aralık dersi kodda `IntervalDirection.mixed` kullanıyor; bu her soruda rastgele yukarı/aşağı demek, iki ses aynı anda (armonik) çalınmıyor. Başlık yanıltıcı; armonik aralık modu da yok. Bu program armonik aralığı kullanmaz.

## 9. Mekanik kontrol sonucu

- 6 paket, 17 seviye, 70 çalışma adımı; 70 farklı içerik imzası.
- Bugün paket adımı olarak oynatılabilen: 23/70.
- Aynı (tür, içerik) çifti iki kez yok; her yeni öğe bir kez tanıtılıyor; aralık, derece, akor, dizi ve yürüyüş havuzları hiç küçülmüyor; her kontrol kendi seviyesinin iki adımından oluşuyor; kontrollerde iki eksenli, kapalı, isteğe bağlı veya dikte adımı yok; yeni öğe tanıtan her seviyenin kontrolü bir yeni öğe adımı içeriyor; hiçbir adım birden çok ritim deseni toplamıyor; hiçbir seviyede üçten fazla havuz büyümüyor.

## 10. Ekran tasarımı (Envato analizi)

Hesaptaki kitlerin yalnız önizlemelerine bakıldı, dosya indirilmedi:

- **Gamification level map** kitleri: kıvrımlı yol üzerinde düğümler, tamamlananlar işaretli, aktif düğüm büyük → *paket içi seviye haritası*.
- **Missions / görev listesi**: kart başına ilerleme çubuğu → *seviye adımları listesi*.
- **Online Course Apps / Course Detail**: numaralı ders listesi, süre ve kilit → *paket detayı*.
- Uygulamanın kendi dili korunur (mavi palet, beyaz kartlar, seviye yolu bileşeni).

Taslaktır; eğitimci incelemesi ve kullanıcı kararı olmadan uygulamaya geçmez.
