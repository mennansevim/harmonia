# Koro modu · Koristler için ses eğitimi egzersizleri (plan)

Tarih: 2026-12-09 · Durum: **plan, kod yok** · Kaynak: `reports/Bir yıllık koro eğitim planı.md` (b08e7c6)

Kapsam yalnız koristler (partisyon şefleri de korist sayılır). Şefin egzersiz ataması bu planın dışında, açık karar olarak duruyor.

## 1. Ekranın yeri

Bugün koro modunda korist çubuğu: **Koro · Ödevler · Takvim · Kütüphane**. Partisyon şefinde araya **Dinle** girer, böylece beş sekme dolu.

**Öneri:** Kütüphane sekmesi yerine **Egzersiz** sekmesi gelir. Kütüphane, şef düzeninde olduğu gibi koro ana sayfasındaki mevcut `choir_library` satırından bir dokunuşla açılır.

- Korist: Koro · Ödevler · **Egzersiz** · Takvim
- Partisyon şefi: Koro · Ödevler · Dinle · **Egzersiz** · Takvim

Ana sayfadaki "Koro kulağı" satırı Egzersiz sekmesine taşınır.

Alternatif: sekme eklemeden, koro ana sayfasında "Egzersizler" satırının arkasında kategorili bir sayfa. Daha az görünür ama çubuğa dokunmaz.

## 2. Egzersiz sekmesinin düzeni

1. **Üst kart · Hazır rutin:** "5 dk" ve "10 dk" ısınma rutinleri, tek dokunuşla sırayla akar. Bu bir zamanlama değil, hazır bir sıralama; günlük plan Bugün'de kalır.
2. **Parti kartı:** Kişinin ses grubuna (S/A/T/B) göre 2–3 egzersiz. Parti yoksa "Ses aralığını ölç" çağrısı.
3. **Yedi kategori:** Mevcut Egzersizler sekmesinin kare kategori seçicisi ve liste satırları (`ExerciseRow`) yeniden kullanılır.
4. **Koro düzeyi rozeti:** Her egzersizde "Koro düzeyi 1–5" rozeti. Bu ölçek, kulak eğitimindeki Seviye 1–17'den ve S1/S2 parti adlarından ayrıdır.

Sınıf: **A** telefonla ölçülür · **B** rehberli, ölçülmez · **C** şef ya da öz değerlendirme, asla otomatik puan almaz.

## 3. Kategoriler ve egzersizler

Kaynak sütunu: **Var** (mevcut ekran) · **Yeni** · **Kilitli** (kayıt veya cihaz doğrulaması bekliyor).

### 3.1 Beden ve nefes

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Duruş kontrolü (20–30 sn) | Yeni | B | TASLAK | 1+ |
| Omuz, boyun, omurga gevşetme (sakatlık sorusu ve atla seçeneğiyle) | Yeni | B | TASLAK | 1+ |
| Çene, dil, dudak, yumuşak damak | Yeni | B | TASLAK | 1+ |
| Nefes temposu "al 4 · tut 2 · ver 6" | Var · `BreathScreen` | B | TASLAK | 1+ |
| "sss / zzz" uzatma (süre ölçümü) | Yeni | A (yalnız süre) | DENEYSEL | 1+ |

### 3.2 Isınma (ses açma)

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Mırıldanma, dudak titretme, "mi-a" | Var · `WarmUpScreen` | B (perde takibi doğrulanana kadar) | TASLAK | 1+ |
| Pipet çalışması (SOVT) | Yeni | B | TASLAK | 1+ |
| Siren / glissando | Yeni | B | TASLAK | 1+ |
| Metronoma atak (ses başlangıcı) | Yeni | A (giriş zamanı) | DENEYSEL | 2+ |
| Nazal → ünlü, tek perdede ünlü dizisi | Yeni | A (perde) | DENEYSEL | 2+ |
| Beşli dizi, 1-3-5-8-5-3-1 arpej, parti oktavında | Yeni (`MelodyEcho` altyapısı) | A | DENEYSEL | 1–3 |
| Geçiş bölgesi kalıpları | Yeni | A | DENEYSEL | 3+ |

### 3.3 Partim (ses grubuna özel)

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Ses aralığı ve tesitür taraması | Var · `RangeTestScreen` | A | DENEYSEL | 1+ |
| Soprano · yüksek uzatmada eşit ünlü | Yeni | A (perde, kayma) + C (ünlü rengi) | DENEYSEL | 2+ |
| Alto, kadın tenor · üst aralık bakımı (inen beşli, siren) | Yeni | A | DENEYSEL | 1+ |
| Tenor · falsetodan aşağı karışım | Yeni | A (perde, oktav) | DENEYSEL | 2+ |
| Bas · basmadan pes notalar, sayarak söyleme | Yeni | A | DENEYSEL | 1+ |
| Bas · dem üstünde kök ve beşli | **Kilitli** (dem kaydı) | A | — | 2+ |

Daralan aralık gerileme olarak puanlanmaz. Sonuç tarihli ve betimleyici gösterilir, parti otomatik değişmez.

### 3.4 Kulak ve akort

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Ezgi tekrarı | Var · `MelodyEchoScreen` | A | DENEYSEL | 1+ |
| Kaç ses duyuyorsun? | Var · `VoiceCountScreen` | A | DİNLEME | 1+ |
| Ezgi diktesi | Var · `MelodicDictationScreen` | A | TASLAK | 2+ |
| Tonik kurma (her oturum başı) | Yeni | A | DENEYSEL | 1+ |
| Uzatmada sabit perde (cent sapması gösterimi) | Yeni | A | DENEYSEL | 1+ |
| 2/3/4 sesli dokuda kendi satırını tutma | **Kilitli** (piyano kayıtları) | A | — | 2+ |
| Topluluk akordu (akor içinde üçlü, beşli) | **Kilitli** (kayıtlar ve tolerans kararı) | A | — | 3+ |

### 3.5 Ritim ve aksak

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Ritim tekrarı | Var · `RhythmImitationScreen` | A | TASLAK | 1+ |
| Alkışla ritim (aksak dahil) | Var · `ClapRhythmScreen` | A | TASLAK | 1+ |
| Ritim diktesi | Var · `RhythmDictationScreen` | A | TASLAK | 2+ |
| Sayarak söyleme (notaları sayıyla söyle) | Yeni | A (giriş, tempo) | DENEYSEL | 1+ |
| Tıksız tempo kararlılığı | Yeni | A | DENEYSEL | 3+ |

### 3.6 Nota okuma ve solfej

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| Okuma merdiveni: basamaklı, sonra atlamalı kısa deşifre | Yeni (özgün içerik) | A | DENEYSEL | 1–5 |
| Derece numarasıyla söyleme (1-2-3…) | Yeni | A | DENEYSEL | 1+ |
| Ritim okuma (dokunarak) | Yeni (`clap_stage` altyapısı) | A | TASLAK | 1+ |

Etiketleme sabit Do adları, derece numaraları ve nötr hece üzerine kurulu (karar 7). Ölçü, tempo, tonlar ve atlama sınırları yalnız kamuya açık parametrelerden alınır. RSCM, ABRSM, UIL ve Kodály alıştırmaları kopyalanmaz.

### 3.7 Soğuma ve öz kontrol

| Egzersiz | Kaynak | Sınıf | Etiket | Düzey |
|---|---|---|---|---|
| 2–5 dk soğuma (inen siren, hafif mırıldanma) | Yeni | B | TASLAK | 1+ |
| Öz kontrol listesi: ünlü, diksiyon, dinamik | Yeni | C (öz) | — | 1+ |
| Ses sağlığı notu: ağrı, kısıklık ve ateşte dinlen, uzmana yönlendir | Yeni | — | — | 1+ |

C maddeleri üç durumdan birini taşır: **şef onayladı / öz değerlendirme / değerlendirilmedi**. Bu durumlardan puan üretilmez.

## 4. Ödevler sekmesine giden eksikler

Parti öğrenme egzersiz sekmesine değil, ödev akışına (`PartStep` merdiveni) aittir. Rapordaki BHS karşılaştırmasından çıkan eksikler:

| Eksik | Not |
|---|---|
| Yalnız kendi partisini dinle, zor yeri işaretle | `listen` adımının yanına |
| Sözleri ritimde sessizce dudakla | `lead` ile `together` arasına |
| Diğer partiyle düet | Kayıtlı partiler varsa |
| Eşliksiz solo kontrol | Puanlanabilecek tek ödev adımı (A); yankı sorunu yok |
| Kendini kaydet, dinle | Mevcut `take_screen` altyapısı |

Ayrı bir şarkı stüdyosu yoktur (2026-12-05 kararı).

## 5. İlerleme

Yeni kural eklenmez. İki gün kuralı, 7 günlük pekiştirme ve 14/30/60/120 günlük aralıklı tekrar aynen kullanılır. Koro düzeyi yerleştirmesi (CP0 bataryası) Faz 3'e kalır, o zamana kadar rozetler yalnız yönlendiricidir.

## 6. Fazlar

| Faz | İş | Çıktı |
|---|---|---|
| **1 · Var olanı göster** | Egzersiz sekmesi ve kategori iskeleti; mevcut ekranlar (Nefes, Isınma, Aralık, Ezgi tekrarı, Kaç ses, Dikteler, Ritim, Alkış) yeni kategorilerde; parti kartı aralık testine bağlı | Sekme, katalog, widget testleri |
| **2 · Raporun boşlukları** | Beden bloğu, pipet, siren, soğuma, hazır 5/10 dk rutin; metronoma atak, sayarak söyleme, okuma merdiveni; parti başına ev kartları; Ödevler'e dudaklama ve eşliksiz solo kontrol | Yeni ekranlar; mikrofonlu olanlar DENEYSEL |
| **3 · Kilitli** | Dem ve akor çalışmaları (kayıtlar gelince); dudak titretme ve pipette perde takibi (cihaz doğrulaması); Koro düzeyi yerleştirmesi; şef egzersiz ataması | Kullanıcı kayıtları, cihaz testi, benchmark |

## 7. Açık kararlar

Hiçbiri plana gömülmedi; her biri kullanıcı veya eğitimci kararı bekliyor.

1. **Sekme yeri:** Kütüphane yerine Egzersiz mi, yoksa ana sayfadan bir satır mı?
2. **Akorda perde toleransı:** Üçlü, altılı ve yedililer için en az ±20 c bant ya da puansız sapma gösterimi. Benchmark gerekli.
3. **Oktav politikası:** Isınmada kişinin bölgesi, partide tınlayan oktav, şef istisnası.
4. **Nefes taslağı:** "tut 2" kısa ve isteğe bağlı mı olsun, tutmasız bir seçenek mi eklensin?
5. **Aksak etiketleri:** 10/8 "aksak semai" etiketi eğitimci onayına kadar bekler mi?
6. **Giriş pencereleri:** ±50–70 ms'den dar değil; Bluetooth'ta "zamanlama doğrulanmadı" uyarısı.
7. **Solfej katmanları:** Gezici do isteğe bağlı mı; Do3/Do4 kuralı arayüzde nasıl yazılsın?
8. **Şef ataması:** Şef bir egzersizi ödev olarak atayabilsin mi? (Bu planın dışında.)
