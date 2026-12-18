# Vocalart eğitim modeli — koddan kanıtlı değerlendirme

Tarih: 2026-12-18 · İnceleyen: müzik eğitimi + kod okuma ajanı · Kaynak: `/Users/sevimm/Documents/Projects/vocalart-astra` (worktree, HEAD `3fb8dcd baseline`, çalışma ağacı temiz).
Dosya yolları repo köküne göredir. Repo dosyalarının hiçbiri değiştirilmedi. flutter test ve build çalıştırılmadı.

**Yöntem.** Önce beş belge okundu. Sonra paket/seviye tanımları, imleç, iki gün kuralı, pekiştirme, aralıklı tekrar, ölçütler, Bugün destesi, karşılama, Gelişim, dikte, ritim ve söyleme ekranları satır satır okundu. İki salt-okur Dart betiği (`/tmp/astra-edu/inventory.dart`, `/tmp/astra-edu/sim.dart`), uygulamanın kendi alan kodunu (`programmeCursor`, `PackageLedger`, `StepReviews`) Dart VM ile çalıştırdı (`dart --packages=<worktree>/.dart_tool/package_config.json`). Çıktılar `/tmp/astra-edu/inv_out.txt` ve `/tmp/astra-edu/sim_out.txt` dosyalarında. Simülasyon öğrenci verisi değildir, kuralların sonucudur (§4.2).

**Sınırlar.** Uygulama cihazda veya simülatörde açılmadı. Ses, süre ve dokunuş sayıları koddan çıkarıldı. Gerçek öğrenci, eğitimci veya cihaz verisi yok.

---

## 0. En önemli 12 bulgu (ayrıntılar aşağıda)

1. **Ana yol öğretmekten çok sınıyor.** Programda 63 alıştırma adımı var. Bunların 24'ünde yalnız ilk soruya kadar görünen "Örnek" düğmeleri var; 39'unda hiç öğretim yok. Toplam 97 puanlanan tur ve 414 puanlanan madde var. Kavram anlatım ekranı, işlenmiş örnek ve kademeli ipucu yok.
2. **Yanlış cevaptan sonra programda yalnız "Doğrusu: X" yazıyor** ve aynı madde yeniden dinlenebiliyor. Seçilen yanlış cevap çalınmıyor, karşılaştırma yapılmıyor (`listen_choice_screen.dart:235-237, 441-443`; `listen_choice_controller.dart:578-582`). "Farkı dinle" karşılaştırması ve "Bu ne demek?" açıklamaları kodda var. Ama yalnız serbest pratik quizinde var (`quiz_view.dart:268-282, 1106-1160, 543-550`) ve program açıkken o bölüme girilemiyor (`koro_hub.dart:155-157`).
3. **Bugün yalnız 1 program turu veriyor.** Günlük süre 3 de olsa 20 de olsa aynı. Tek tur (temiz olmasa bile) günün dersini "yapıldı" sayıyor ve kart "Yarın: …" diyor (`trainer_store.dart:467-485`; `home_shell.dart:1115, 1130, 1787`). Bu yüzden ilk hafta çoğunlukla aynı iki dinleme adımının tekrarıyla geçiyor.
4. **İki gün kuralının etkisi büyük.** Yalnız Bugün'ü izleyen öğrencide her adım 2 gün sürüyor. Seviye 1 (5 zorunlu adım) ancak 11. günde geçiliyor (simülasyon).
5. **Programda yerleştirme yok.** Karşılama "Tecrübeliyim: kısa test bildiklerini atlatır" diye söz veriyor (`placement.dart:40`; `onboarding_flow.dart:1222`). Ama program açıkken "Seviyemi bul" düğmesi çıkmıyor (`onboarding_flow.dart:1348-1349`). Yerleştirme yalnız eski beceri yolunu etkiliyor (`placement_flow.dart:1-4, 48`). Sınav adayı da Seviye 1'de 200 cent'lik "tiz mi pes mi" sorusuyla başlıyor.
6. **Gelişim ekranı ana yolu göstermiyor.** Program turları Kulak eksenini beslemiyor (`trainer_store.dart:539-540`; `stats_tab.dart:1065-1075`), Ritim ekseni de program ritimlerini saymıyor. Haftalarca program yapan öğrenci Ses/Ritim/Hafıza'da "VERİ YOK", Kulak'ta "ÖLÇÜM YOK" görüyor. Seviye, yıldız ve adım ilerlemesi yalnız Egzersizler sekmesinde.
7. **Sınavın ana istasyonları puanlanan omurgada yok.** Uygulamanın kendi sınav denemesi jüri sırasını şöyle sayıyor: tek ses, 2/3/4 ses, ezgi tekrarı, ritim tekrarı, eser (`mock_exam.dart:3-4`). Programda güçlü olan yalnız ritim tekrarı (dokunarak) ve dinleme tanıma. Söyleme isteğe bağlı ve puansız. 2/3/4 ses kayıt beklediği için kapalı (9 akor/yürüyüş yuvası boş). Porte okuma, deşifre ve eser hiç yok.
8. **Süre.** Bugün'ü izleyen ve hep temiz yapan öğrenci Seviye 17'yi yaklaşık 146 günde, %80 temiz ve haftada 5 gün çalışan yaklaşık 278 günde bitiriyor. Günde 10 dakika gönüllü çalışan 45–89 günde bitiriyor. Sonrasında yeni içerik yok (`learning_package.dart:393, 412-420`). Süre 9–12 ayı doldurabilir, içerik dolduramaz.
9. **Zorluk boşlukları var.** Seviye 9–12'de hiç derece çalışması yok, 13'te üç kromatik derece birden geliyor. Seviye 6 dört yeni şeyi aynı anda açıyor. Dikte 10. ve 14. seviyede iki ekseni birlikte değiştiriyor (nota sayısı + ton). 7/8, isteğe bağlı 5/8'i atlayan öğrenciye ilk kez kontrol bölümü olarak gelebiliyor (Seviye 11).
10. **Kanallar ayrı adalar halinde.** Her seviyedeki "Söyle" adımı o seviyenin dinleme malzemesini söyletiyor, iyi tasarlanmış. Ama isteğe bağlı, yalnız cihazda açılıyor ve ses aralığı testi istiyor. Melodi yankısı, alkış, katalog ve deneme sınavı programdan kopuk.
11. **İç dil sızıyor.** "Paket adımıyla başla", her program ritim ekranındaki "Taslak, eğitimci onayı bekliyor" etiketi, "Ölçüt (taslak)", "80 ms", "sent", "temiz tur" gibi ifadeler öğrenciye görünüyor. Ritim ekranından açılan "Puls" mikrodersi geliştirici notu içeriyor ("Mevcut taklit motorunda ilk dokunuş çapa olur…"). Ayrıca bir metin hatası var: Seviye 15 kontrolü "on bir vuruşluk" diyor, ama içerik ve adım başlığı 12 vuruş (`learning_package.dart:1657, 1691`).
12. **Adlandırma iki sistemli.** Program "Büyük 3'lü" diyor (`package_flow.dart:496-509`), serbest pratik `m2/M3/P5` (`trainers.dart:301`; `music.dart:702-735`). Derece etiketlerinde İngilizce kromatik hareketli-do heceleri var ("♭3 · Me", "♯4 · Fi", "♭7 · Te"; `trainers.dart:310-340`), diktede sabit Do adları. `LEARNING_MODEL.md` "karışık terminoloji kullanılmaz" diyor.

---

## 1. Uygulama öğretiyor mu, sınıyor mu?

### 1.1 Kavram anlatımı: ne zaman, kaç cümle, sesli mi?

Program adımlarında:

| Unsur | Nerede, ne zaman | Uzunluk / ses | Kanıt |
|---|---|---|---|
| Adım alt başlığı | Egzersizler kahraman kartı ve seviye listesi. **Bugün kartında görünmüyor:** orada alt satır seviye adı | 1 cümle, sessiz | `learning_package.dart` (her `subtitle`); `package_flow.dart:1521, 1155`; Bugün: `home_shell.dart:1133-1157` |
| Alıştırma sayfası | Başlık + tek soru cümlesi. Alt başlık sayfaya hiç geçmiyor | 1 cümle | `package_flow.dart:635-642` (yalnız `title`), `110-113, 193-211, 253-258` |
| "Örnek" düğmeleri | Yalnız alıştırmada, yalnız 1. maddenin cevabından önce. Kontrolde yok | Ses örneği. 2–6 sinüs klibi, Seviye 3–5 aralıklarında önce tonik arpeji | `listen_choice_screen.dart:282-283, 332-345`; `package_flow.dart:118-141, 217-238`; tonik: `step_size.dart:94-97` |
| "(ince)/(kalın)" açıklaması | Yalnız Seviye 1'in ilk adımında, bir kez | 2 sözcük | `package_flow.dart:103, 123-131` |
| Ritim deseni açıklaması | Ritim ekranında desen altında | 1 cümle. Referans 3 kez dinlenir (ustada 1), ilk seviyelerde vuruş noktaları görünür | `rhythm_imitation_screen.dart:335-339`; `rhythm_concepts.dart:9-38`; `rhythm_patterns.dart:118-120` |
| Dikte yönergesi | Dikte sayfası | 2 cümle + "Önce ezgiyi kendi sesinle söyle, sonra yaz" | `dictation_pages.dart:445-465` |
| Kontrol girişi | Kontrol başında | 2 cümle (ne ölçüldüğü) + bölüm ölçütleri | `package_flow.dart:742-806` |

Ses kaynağı: programdaki tüm melodik dinleme maddeleri ve örnekleri **saf sinüs** (`click_track.dart:78-131` → `pcm16_wav.dart:105-138`; `listen_choice_controller.dart:101, 153, 193-229, 262-284, 313-333, 368-373`). İzinli piyano notaları eski ders yolunda kullanılıyor (ORTAK_PLAN 2.2).

**Sonuç.** Programda "kavram ekranı" yok. Yeni bir kavram en fazla bir cümle ve birkaç sesli örnekle tanıtılıyor. Bu örnekler de ilk cevaptan sonra kayboluyor. Eski ders yolundaki tanıtım slaytları (`lesson_flow.dart:92-116, 578`), karşılaştırma sayfası (`lesson_flow.dart:840-848`) ve aralık adlandırma kuralları (`music.dart:702-735`) programda kullanılmıyor.

### 1.2 Yanlış cevaptan sonra ne oluyor?

- **Dinleme turları (yön, kontur, aralık, derece, dizi, karma):**
  - Durum satırında "Doğrusu: X" yazıyor. Doğru seçenek yeşile, seçilen kırmızıya dönüyor (`listen_choice_screen.dart:232-241, 507-516`).
  - Maddenin notaları küçük bir çizimle gösteriliyor (`470-474`).
  - Diske dokununca **aynı madde** yeniden çalıyor, sayılmıyor (`441-443`; `listen_choice_controller.dart:578-582`).
  - **Seçilen yanlış cevabın sesi çalınmıyor**, doğru/yanlış karşılaştırması ve ipucu yok. Örnek düğmeleri 1. maddeden sonra gizli.
  - Süreli turda "Süre doldu. Doğrusu: X" yazıyor (`218-230`).
- **Tur sonu (ölçüt altında):** "Bu turda ölçüte ulaşmadın. İlk turlarda bu çok olağan…", ana düğme "Bir tur daha" (`listen_choice_screen.dart:576-626`). Hedefli bir mini tur yok. `PitchComparisonRound.guided` diye bir yapı var (`pitch_comparison.dart:93-110`) ama programda kullanılmıyor.
- **Ezgi diktesi:** "Kontrol et" sonrası kutular yeşil/kırmızı, doğru nota kutunun altında. Yanlış kutuya dokununca önce doğru, sonra öğrencinin notası çalıyor (`dictation_pages.dart:644-661`). Bu gerçek bir karşılaştırmalı dinletme. Ama ekranda söylenmiyor (yalnız "Doğrusu kutuların altında", `518-538`). Kontrolden sonra bütün ezgi yeniden dinlenemiyor ("Ezgiyi dinle" düğmesi gizleniyor, `592-640`).
- **Ritim tekrarı:** Her dokunuş için "Tam zamanında / X ms geç / X ms erken / Vuruşu kaçırdın" yazıyor (`rhythm_imitation_screen.dart:723-728`). Başarısız alıştırmadan sonra "Zor bölümü çalış" ile puansız hedefli tekrar açılıyor (`590-605`; `rhythm_imitation_controller.dart:116, 171`). Programdaki tek kademeli destek bu.
- **Seviye kontrolü:** "Seviye N · Biraz daha çalışalım", bölüm bazında "geçti / tekrar gerekli", "Önerilen tekrar: <adım>" (`package_flow.dart:879-982`). İmleç, kalan bölümün tekrar adımını öne alıyor (`learning_package.dart:2242-2259`).
- **Söyle adımı (puansız):** Yukarıda/aşağıda okları ve "N sent üstündeydin" yazıyor. Yanlış oktav "hedef perde değil" diye gösteriliyor (`pitch_sing_card.dart:744-757, 870-889`).

### 1.3 İşlenmiş örnek ve kademeli ipucu

| Öğe | Programda | Kanıt |
|---|---|---|
| İşlenmiş örnek (çözümü adım adım gösterme) | Yok | — |
| Kademeli ipucu | Yalnız ritim: "Zor bölümü çalış" + vuruş noktaları (ilk seviyeler) | `rhythm_imitation_screen.dart:597-605`; `rhythm_patterns.dart:93-96` |
| Seçilen ile doğru cevabı ardışık dinletme | Yalnız ezgi diktesi (kutuya dokununca) | `dictation_pages.dart:651-660` |
| Aynı kökte karşılaştırma | Aralık örnekleri Do'dan çalıyor (Do–Mi♭ / Do–Mi) | `step_size.dart:288-298`; `package_flow.dart:527-536` |
| Rehberli yanlışlar turu | Yok. Kodda var ama programda değil | `pitch_comparison.dart:93-110` |

### 1.4 Yeni bir kavram ilk kez nasıl tanıtılıyor? (iki örnek)

**Seviye 4 · "Yeni: büyük ve küçük 3'lü"** (`learning_package.dart:782-795`):

1. Bugün kartı: başlık "Yeni: büyük ve küçük 3'lü", alt satır "Seviye 4 · Üçlüler", çağrı "Paket adımıyla başla" (`home_shell.dart:1111, 1133-1157`).
2. Sayfa: "İkinci ses ne kadar yukarıda?" ve iki düğme, "Örnek: Do–Mi♭ (küçük 3'lü)" / "Örnek: Do–Mi (büyük 3'lü)". Her biri tonik arpeji + iki sinüs sesi çalıyor (`package_flow.dart:188-247`).
3. 6 madde, 4 seçenek (k2, B2, k3, B3), ölçüt 5/6 (`step_size.dart:133-146`).

"3'lü" nedir, kaç yarım ses, majör/minör ile ilgisi, şarkı çapası: hiçbiri anlatılmıyor. Kodda Türkçe açıklama aslında hazır ("Dört yarım ses. Majör (daha parlak duyulan) akorun ilk iki notası arası", `music.dart:244-252`) ama programa bağlı değil.

**Seviye 6 · "Yeni: derece 1, 3, 5"** (`learning_package.dart:1018-1028`). Soru cümlesi: "Önce ton kurulur, kısa bir sessizlikten sonra tek bir nota çalar. O nota tonun kaçıncı derecesi?" (`package_flow.dart:253-258`). Üç örnek Do'da. Seçenekler "1 · Do", "3 · Mi", "5 · Sol" (hareketli-do). Ton her soruda değişiyor (`scale_degree.dart:11-20`). "Derece" ve "ton merkezi" kavramı açıklanmıyor. Kodda bir "tonik-derece" mikrodersi var (`draft_micro_lessons.dart`, `lesson-tonic-degree`) ama bağlı değil, içinde geliştirici notları var.

### 1.5 Öğretme / sınama oranı (içerikten sayım)

`inventory.dart` sonucu (`inv_out.txt`). Kontur-4 düzeltmesi: 4 madde (`listen_choice_controller.dart:129-130`).

| Ölçü | Sayı |
|---|---|
| Alıştırma adımı (zorunlu + isteğe bağlı) | 57 + 6 = 63 |
| Örnek düğmesi olan adım | 24 (toplam 52 örnek klibi) |
| Hiç örnek/açıklama ekranı olmayan adım | 39 (tüm dikte, ritim diktesi, karma, kayıtlı-yön, bölge, süreli turlar) |
| Puanlanan tur (alıştırma + 17 kontrolün 34 bölümü) | 97 |
| Puanlanan madde | 414 (ritim turu 1 madde sayıldı) |
| Puansız öğrenme anı | 52 örnek klibi + 17 isteğe bağlı Söyle adımı + ritimdeki hedefli tekrar |

Oran kabaca: **öğretim paneli : puanlanan tur ≈ 24 : 97 (1:4)**, **örnek klibi : puanlanan madde ≈ 52 : 414 (1:8)**. Her alıştırma turu ilerleme defterine yazılıyor; puansız bir "öğren" turu yok (`PackageHistoryTap`, `package_flow.dart:57-81, 635-642`).

### 1.6 Kodda var ama ana yolda kullanılmayan öğretim parçaları

- Eski quiz: "Farkı dinle" karşılaştırması (`quiz_view.dart:268-282, 1106-1160`), "Bu adlar ne demek?" (`quiz_view.dart:543-550`).
- Tanıtım slaytları ve karşılaştırma sayfası (`lesson_flow.dart:455-462, 578, 840-848`).
- Aralık, akor ve dizi adlandırma kuralları (`music.dart:702-760`).
- Mikroders sözleşmesi: açıklama → karşılaştırma → rehberli → bağımsız → gecikmeli (`draft_micro_lessons.dart`). Programdan yalnız ritim ekranındaki "Puls" bağlantısı ile açılıyor (`rhythm_imitation_screen.dart:611-625`).

Program açıkken Egzersizler sekmesi yalnız programı gösteriyor, katalog açılmıyor (`koro_hub.dart:155-157, 456-490`). Kataloğa yalnız "Programı bırak" veya Seviye 17 bitişi üzerinden giriliyor (`package_flow.dart:1026-1033, 1403-1410`).

---

## 2. Sıra ve zorluk artışı

### 2.1 Envanter (koddan; `inventory.dart`)

Ölçüt kısaltmaları: "7/8" = 8 maddede en az 7 doğru. Ritim temiz = eksik/fazla dokunuş yok ve ortalama mutlak kayma ≤ 80 ms. Tüm sesler sinüs, ritim klik.

| Sv | Başlık (paket) | Zorunlu adımlar (tür · içerik · madde · ölçüt) | İsteğe bağlı | Söyle (puansız) | Kontrol | Kapalı yuva |
|---|---|---|---|---|---|---|
| 1 | Yön ve vuruş (Müziğe Başlangıç) | Yön 200 cent · 8 · 7/8 · 2 örnek; Yön 100 cent · 8 · 7/8; Ritim 4 dokunuş 80 bpm; Ritim 5 (sekizlik çifti); Ritim 6 | — | Tek sesi tut | Yön 100 + Ritim 5 | — |
| 2 | Kısa motifler | Kontur 3 nota · 2 seçenek · 8 · 7/8; Ritim dörtlük sus 7; Kontur 4 nota · 4 seçenek · **4 · 3/4**; Ritim susla başlayan 8; Ritim sus+sekizlik 9 | — | Do Re Mi | Kontur 4 + Sus 8 | — |
| 3 | Tam ses, yarım ses (Adımlar ve Atlamalar) | Aralık k2/B2 · çıkan · tonik arpeji · **4 · 3/4**; Ritim ikilik/birlik 8 | Yön 50 cent | Do Re Do Re♭ Do | k2/B2 (4 madde) + İkilik/birlik | — |
| 4 | Üçlüler | Aralık 4 (k2 B2 k3 B3) · 6 · 5/6; Ritim kısa senkop 4; Ritim vuruş arası giriş 10 | — | 1-3-5-3-1 | Üçlüler + Senkop 4 | — |
| 5 | Beşli ve dörtlü | Aralık 5 (+T5) · 6; Aralık 6 (+T4) · 6; Ritim noktalı dörtlük 9 | — | 1-5-1-4-1 | 6 aralık + Noktalı | — |
| 6 | Tonun 1-3-5 (Tonal Merkez) | **Derece 1/3/5** · ezgisel bağlam · ton her soruda değişir · 6 · 5/6; Aralık 6 **inen** · 6; **Ezgi diktesi 3 nota** Do majör · 4 ezgi · 3 tam; Ritim **3/4** 10 | Ölçü tanıma 2/4–3/4 · 8 · 7/8 | 1-5-3-1 | Derece 135 + İnen 6 | — |
| 7 | Dizinin basamakları | Derece 6 seçenek · 6; **Ritim diktesi B1** (3 çizimden seç) · 6 · 5/6; Ezgi diktesi 4 nota; Ritim on altılık 12 dokunuş 70 bpm | — | 1…6-5 | Derece 6 + On altılık | — |
| 8 | Yeden ses ve oktav | Derece 7 · 6; Aralık 7 (+8'li) çıkan · 6; Ezgi diktesi 5 (derece cevabı açılır) | 6/8 (11 dokunuş) | 8-7-8-5-1 | Derece 7 + Oktav | Akor rengi (maj/min) |
| 9 | Altılılar ve ilk diziler (Renkler) | Aralık 9 (+k6 B6) · 6; **Dizi** majör/doğal minör · 8 · 7/8; Ritim senkop 11 **noktasız** | — | 1-2-♭3-4-5 | 9 aralık + 2 dizi | Akor (+dim/aug) |
| 10 | Armonik minör, iki yön | Dizi 3 · 6; Aralık 9 **yön karışık** · 6 (örnek yok); Ezgi diktesi **6 nota + Sol/Fa majör** | 5/8 (220 bpm sekizlik) | 8-5-3-1 | 3 dizi + 9 karışık | Majör çevrimleri |
| 11 | Yedililer | Aralık 11 (+k7 B7) · 6; Dizi 5 (+2 pentatonik) · 6; Ritim **7/8** 10 dokunuş 220 bpm | — | 1-2-3-5-6 | 11 aralık + **7/8** | Dom7 |
| 12 | Triton ve iki mod (Yürüyüşler ve Modlar) | Aralık 12 (+A4) çıkan · 6; Dizi 7 (+Dor, Miksolidya) · 6; Ritim diktesi B2 (kutulardan kur) · 4 · 3/4 | 9/8 | 6 notalık dalga | 12 aralık + 7 dizi | Yürüyüş |
| 13 | Değiştirilmiş dereceler | Derece 10 (**+♭3 ♯4 ♭7**) · 6; Dizi 9 (+Lidya, Frig) · 6; Ritim üçleme 11, 72 bpm | — | 1-2-♭3-4-5-♭6 | 10 derece + Üçleme | maj7/min7 |
| 14 | Pes ve tiz | Derece 10 pes+tiz · 6 (örnek yok); Dizi 9 pes+tiz · 6 (örnek yok); Ezgi diktesi **7 nota + La minör** | Değişen ölçü 2/4→3/4 | Çanak (6 nota) | Derece bölge + Dizi bölge | ø7/°7 |
| 15 | Karışık havuz (Karma Prova) | Aralık 12 karışık yön, **tüm bölgeler** · 6; Usta ritim 12, tek dinleme; Ritim diktesi B3 (+noktalı, senkop) · 4 | — | 7 nota | 12 aralık + Usta 12 (metin hatası, §7.3) | Karma akor |
| 16 | Süreli | Derece 10 · 15 sn · 6; Dizi 9 · 15 sn · 6; Usta ritim 14 | — | 1-3-5-6-5-3-1 | Süreli derece + Süreli dizi | Süreli yürüyüş |
| 17 | Karma işitme denemesi | Karma (aralık+derece+dizi) süresiz · 6; Karma süreli · 6; Usta ritim 16; Ezgi diktesi 7 nota, **2 dinleme** | — | Majör gam | Süreli karma + Usta 16 | — |

Kaynaklar: seviyeler `learning_package.dart:503-1845`; aralık seviyeleri `step_size.dart:126-271`; derece `scale_degree.dart:53-105`; dizi `scale_choice.dart:95-170`; dikte `melodic_dictation.dart:47-80, 105-109`; ritim diktesi `rhythm_dictation.dart:104-139`; karma `mixed_round.dart:62-79`; ritim desenleri `rhythm_patterns.dart:72-170`, `rhythm_concepts.dart:73-295`; kapalı yuvalar `learning_package.dart:1184, 1260, 1321, 1386, 1454, 1522, 1585, 1654, 1731`.

Toplam: 57 zorunlu adım, 6 isteğe bağlı adım, 17 Söyle adımı, 17 kontrol, 9 kapalı akor/yürüyüş yuvası.

### 2.2 Eksen eksen ilerleme

- **Aralık (hep ardışık; armonik aralık yok):** 2 (Sv3) → 4 (Sv4) → 5/6 (Sv5) → 6 inen (Sv6) → 7 (Sv8) → 9 (Sv9) → 9 karışık (Sv10) → 11 (Sv11) → 12 (Sv12) → 12 karışık + tüm bölgeler (Sv15). Düzgün bir artış. Sv13–14'te aralık yok.
- **Derece:** 3 (Sv6) → 6 (Sv7) → 7 (Sv8) → **Sv9–12 boşluk** → 10 (Sv13; üç kromatik derece birden) → bölge (Sv14) → süreli (Sv16).
- **Dizi:** 2 (Sv9) → 3 → 5 → 7 → 9 (Sv13) → bölge → süreli.
- **Ezgi diktesi:** yok (Sv1–5) → 3 → 4 → 5 (Sv6–8, Do majör) → 6 nota + yeni tonlar (Sv10) → 7 nota + La minör (Sv14) → 2 dinleme (Sv17). Her zaman 4 ezgi, 3'ü tam doğru.
- **Ritim:** Sv1–8 80 bpm (on altılık 70, 6/8 176 sekizlik/dk), noktalı yardım Sv1–8. Sv9'dan sonra noktasız; aksak 5/8, 7/8, 9/8 için 220 sekizlik/dk. Usta ritimler (12/14/16 dokunuş) tek dinleme.
- **Ezgi biçimi / hafıza:** yalnız Sv2 (kontur 3–4 nota). Söyleyerek ezgi hafızası zorunlu yolda yok.

### 2.3 Sıçramalar ve boşluklar

1. **Sv6 aşırı yüklü:** yeni görev türü olarak derece ve dikte, yeni eksen olarak inen yön, yeni ritim olarak 3/4, ayrıca isteğe bağlı ölçü tanıma (`learning_package.dart:1017-1089`). Paket kuralı 12 "bir seviyede en fazla üç havuz büyür" diyor (PAKET §2).
2. **Sv7:** iki yeni görev türü (ritim diktesi, 4 notalık dikte) + on altılık.
3. **Derece boşluğu:** Sv9–12'de derece adımı yok. Sv13'te ♭3/♯4/♭7 birlikte geliyor. Aralıklı tekrar ancak pekiştirmeden 14 gün sonra başlıyor (`step_review.dart:21`), yani Sv8 dereceleri geçişten ~21 gün sonra dönüyor.
4. **Dikte iki eksen birden:** Sv10'da 5→6 nota ile birlikte Do→Sol/Fa majör; Sv14'te 6→7 nota ile birlikte La minör (`melodic_dictation.dart:58-71`). PAKET §2 kuralı 1 "bir adım, bir eksen" ile çelişiyor.
5. **Sv9 senkop:** yeni figür ve noktaların kalkması aynı anda (`rhythm_concepts.dart` senkop: `showsBeats: false`).
6. **Aksak:** 5/8 (Sv10) ve 9/8 (Sv12) isteğe bağlı; 7/8 Sv11'de hem zorunlu hem kontrol bölümü. İsteğe bağlıları atlayan öğrenci aksakla ilk kez kontrol hazırlığında karşılaşıyor.
7. **Sv15 aralık:** 2 seviye aralıksız geçtikten sonra 12 aralık, karışık yön ve üç bölge birlikte geliyor. k7/B7/A4 daha önce hiç inen yönde sorulmadı.
8. **Zayıf kapı:** Sv3 kontrolündeki k2/B2 bölümü 4 madde ve 3/4; tahminle geçme olasılığı ~%31 (`measured_exercise.dart:167-170`). Belgede bilinçli karar olarak geçiyor (SES_EGITIM §4).
9. **Ritim "vuruş" adlandırması:** "Altı vuruşluk ritim" aslında 6 dokunuş/ses (`rhythm_patterns.dart:107-121`). Müzikte "vuruş" ölçüdeki zamanı anlatır. Eğitimci görmeli.

### 2.4 Kanallar birbirini besliyor mu?

- **Beslenen yer: Söyle hattı.** Sv3 tam/yarım sesi, Sv4 tonik üçlüsünü, Sv5 beşli/dörtlüyü, Sv6 dereceleri, Sv8 yeden sesi söyletiyor (`learning_package.dart:744-751, 814-821, 882-889, 1069-1076, 1201-1208`). Aynı kavramın dinleme ve üretim kanalında tekrarı doğru tasarım. Ancak:
  - isteğe bağlı (`learning_package.dart:956-969`),
  - yalnız cihazda ve ses aralığı ölçülmüşse açılıyor (`package_flow.dart:586-605`; `home_shell.dart:824-826`),
  - Bugün'de `manualOnly`, otomatik akışa girmiyor (`home_shell.dart:940-955`).
- **Dikte ↔ derece:** Sv6'da 3 notalık Do-diktesi ile 1-3-5 derecesi aynı seviyede. Uyumlu.
- **Ritim kavramları ↔ ritim diktesi:** B1 (Sv7) dörtlük/sekizlik/ikilik kullanıyor (Sv1–3'te çalışıldı), B2 susu (Sv2), B3 noktalı ve senkopu (Sv5, Sv9) ekliyor. Uyumlu ama geriden geliyor.
- **Paralel adalar:**
  - melodi yankısı (14 basamak, 3→8 nota; `melody_echo_levels.dart:28-189`) ve alkış ritmi yalnız sınav hedefinin Bugün rotasında, günaşırı (`daily_route.dart:276-292`; `home_shell.dart:983-1026`). Seviye içeriğine bağlı değiller.
  - serbest pratik beceri yolları ayrı defterde ve program açıkken erişilemiyor.
  - Gelişim eksenleri programdan beslenmiyor (§3).
  - Her seviyedeki ritim adımı, aynı seviyenin perde içeriğiyle ilişkisiz.

---

## 3. İlerlemenin kanıtı

### 3.1 Öğrenci ilerlemesini nerede görüyor?

| Gösterge | Yer | Ne ölçülüyor | Kanıt |
|---|---|---|---|
| Seviye kartları, % ve "x/y çalışma bitti" | Egzersizler (program) | Adım başına temiz gün sayısı (0/50/100) + kontrol | `package_flow.dart:1677-2003`; `level_path.dart:280-290` |
| Yıldız (3) | Egzersizler, seviye listesi, bitiş ekranı | 1 = kontrol geçildi; 2 = pekiştirme geçildi; 3 = tüm zorunlu adımlar kontrolden ≥30 gün sonra bir tekrarda temiz | `step_review.dart:282-296`; `package_flow.dart:1104-1110, 1272-1300` |
| Adım durumu ("Denendi", "Öğrenildi · başka bir gün…", "Bitti · iki ayrı günde temiz") | Seviye listesi | Ledger | `package_flow.dart:1133-1155` |
| "Seviye N geçildi / açıldı" kutlaması | Kontrol sonu | Kontrol işareti | `package_flow.dart:867-948` |
| Pratik seviyesi (Dinleyici → Maestro), XP | Bugün üstü, Gelişim | Çalışma miktarı. "XP çalıştığın kadar artar." | `stats_tab.dart:299-397`; `home_shell.dart:2250-2258` |
| Seri, soru (7 gün), aktif gün, haftalık grafik | Gelişim | Tur katkısı (program turları sayılıyor) | `stats_tab.dart:96-133`; `trainer_store.dart:533-560, 1235-1322` |
| 4 eksen (Ses / Ritim / Kulak / Hafıza) | Gelişim | Kulak: yalnız serbest pratik quiz cevapları; Ritim/Hafıza: mikrofonlu alkış/melodi yankısı turları veya katalog basamağı; Ses: aralık testi | `skill_axes.dart:3-20, 131-289`; `trainer_store.dart:983-1013` |

**Gelişim sekmesi programı içermiyor:** seviye, yıldız ve adım burada yok. `_creditPackageRound` "per-trainer stats"e dokunmuyor (`trainer_store.dart:539-540`). Kulak satırı bunu açıkça söylüyor: "Ders soruların haftaya sayıldı · kulak ölçümü dinleme alıştırmalarından gelir" (`stats_tab.dart:1069-1075`). Program ritim turları da Ritim eksenini yükseltmiyor; `rhythmEchoLevel`'i yalnız katalog ayarlıyor (`exercise_catalog.dart:209`). Zayıf beceri adımı da serbest pratik verisi istediği için program öğrencisinde çıkmıyor (`trainer_store.dart:688-692`; `home_shell.dart:958-979`).

### 3.2 Yeni kullanıcıda Gelişim

- **Hiç çalışma yokken:** tek kart çıkıyor, "İlk dersini bitir, profilin burada görünür" + "Ölçülmeyen bir şey puan gibi gösterilmez." + "Egzersizlere git" (`stats_tab.dart:36-41, 253-293`).
- **İlk program turundan sonra** (soru sayısı > 0 olduğu için boş durum kalkıyor):

| Eksen | Etiket | Satır | Üreten kod |
|---|---|---|---|
| Ses | VERİ YOK | "Aralık testi yapılmadı" | `stats_tab.dart:1061, 1133`; `skill_axes.dart:240-255` |
| Ritim | VERİ YOK (katalog basamağı varsa ÖLÇÜLMÜYOR) | "Henüz basamak açılmadı" | `stats_tab.dart:1055-1061, 1136-1150`; `skill_axes.dart:257-265` |
| Kulak | ÖLÇÜM YOK | "Ders soruların haftaya sayıldı · kulak ölçümü…" | `stats_tab.dart:1059-1060, 1069-1075` |
| Hafıza | VERİ YOK | "Henüz basamak açılmadı" | aynı |
| Kulak ölçülmüş ama 10 cevabın altında | AZ VERİ | "Yeterli veri yok · n/10 cevap" | `stats_tab.dart:1053, 1086-1090`; `skill_axes.dart:45` |
| Mikrofon turu var | GÖSTERGE | "… · gösterge, cihazda doğrulanmadı" | `stats_tab.dart:1054, 1115-1131` |

Radar kartı "ölçülmedi" yazıyor (`skill_radar.dart:646`). Etiketler deterministik ve dürüst; sorun içerikte değil, ana yolun bu ekrana hiç bağlanmamasında.

### 3.3 Adlandırma çakışması

"Seviye 1 · Yön ve vuruş" (program) ile "PRATİK SEVİYESİ 1 · Dinleyici" (XP) aynı Bugün ekranında görünüyor (`home_shell.dart:1086-1089, 2250-2258`; `stats_tab.dart:336-340`). Serbest pratik ritim merdiveni de "Seviye 1/16" diyor (`rhythm_imitation_screen.dart:246-250`). Üç ayrı "seviye" var.

---

## 4. Süre

### 4.1 Kodda bir seans

- **Günlük süre seçenekleri** 3/5/10/15/20 dk (`daily_route.dart:371`), bugünkü seans 3/8/15 dk (`daily_route.dart:376`). Süre yalnız rotadaki adımları belirliyor:
  - nefes 0/60/120 sn (`daily_route.dart:285-288`),
  - sınav hedefinde 5 dk'nın üstünde yankı adımı (`daily_route.dart:276-279`),
  - sınav hedefinde veya ≥8 dk'da isteğe bağlı Söyle (`daily_route.dart:292`),
  - ≥15 dk'da zayıf beceri adımı (`daily_route.dart:281, 379`).
- **Program dersi her sürede 1 tur.** Bugün'ün ders adımı, bir yeni tur (varsa önce o günün aralıklı tekrarı) bitince "yapıldı" sayılıyor (`trainer_store.dart:455-485`; tekrar varsa tekrar + 1 yeni tur, `step_review.dart:12-16`). Tur temiz olmasa da sayılıyor.
- **Bir tur:** 4–8 madde (ritimde tek desen; dikte 4 ezgi). Taslak süre tahmini 2–4 dk; kodda "öğrencide ölçülmedi" diye geçiyor (`measured_exercise.dart:26-28`, tür bazında `:54, 101, 226, 245, 285, 304, 323`).
- **Sınav hedefi, 10 dk:** program turu (ilk sırada) + 2 dk nefes (zorunlu) + melodi yankısı/alkış (günaşırı; melodi yalnız cihazda) + isteğe bağlı Söyle (ses aralığı varsa, elle açılıyor) (`home_shell.dart:818-1079`).

### 4.2 Simülasyon (uygulamanın kendi imleç ve defter kodu)

Varsayımlar:
- Her tur, kontrol bölümü ve tekrar bağımsız olarak p olasılıkla temiz.
- Süre `draftMinutes` ile hesaplandı.
- "Bugün" modu = `packageDoneToday` kuralı (günde 1 program turu).
- "Bütçe" modu = Egzersizler'den "Devam et"e basarak X dakika; kontrol başka günü beklediğinde duruyor; aynı adımı en çok 3 kez deniyor.
- Pazartesi başlangıç; haftada 5 gün = hafta içi.
- Bu bir **kural simülasyonudur, öğrenci verisi değil.**

| Senaryo | Sv5 geçildi (gün) | Sv8 | Sv11 | Sv14 | **Sv17** |
|---|---|---|---|---|---|
| Bugün, p=1.0, her gün | 44 | 72 | 96 | 120 | **146 (≈21 hf)** |
| Bugün, p=1.0, 5 gün/hf | 61 | 101 | 135 | 169 | **205 (≈29 hf)** |
| Bugün, p=0.8, her gün | 70 | 104 | 137 | 168 | **201 (≈29 hf)** |
| Bugün, p=0.8, 5 gün/hf | 95 | 144 | 186 | 228 | **278 (≈40 hf ≈ 9 ay)** |
| Bugün, p=0.6, 5 gün/hf | 165 | 222 | 278 | 359 | **408 (≈13 ay)** |
| 10 dk bütçe, p=1.0, her gün | 11 | 19 | 25 | 35 | **45** |
| 10 dk bütçe, p=0.8, her gün | 16 | 28 | 40 | 51 | **67** |
| 10 dk bütçe, p=0.8, 5 gün/hf | 23 | 38 | 58 | 73 | **89 (≈13 hf)** |
| 20 dk bütçe, p=0.8, her gün | 9 | 15 | 21 | 27 | **33** |

Ayrıntı (Bugün, p=1, her gün): Sv1 11. gün, Sv2 23, Sv3 28, Sv4 36, Sv5 44, … Sv17 146. Sv1–2'nin 5'er zorunlu adımı en uzun süren kısım.

- PAKET belgesinin "10 dk/gün ile 10–13 hafta" tahmini (PAKET_PROGRAMI:46-53) yalnız **Egzersizler'den gönüllü devam eden** öğrenciyle tutuyor. Bugün'ü izleyen öğrenci için 2–4 kat uzun.
- SEVIYE §5.4'teki "S6–S17 2–3 ay" bütçe modunda yaklaşık doğru.

### 4.3 Bir sınav adayını 9–12 ay taşır mı?

**Süre olarak:** Bugün ritminde %80 temiz ve haftada 5 gün çalışan öğrenci yaklaşık 9 ayda Sv17'ye geliyor. Seviye 17'den sonra program "bitti" sayılıyor: günde 3 tekrar turu + günün meydan okuması (`learning_package.dart:393, 412-420`; `step_review.dart:24-26`; `package_flow.dart:1478-1557`).

**İçerik olarak taşımaz.** Uygulamanın kendi deneme sınavındaki jüri sırasıyla karşılaştırma (`mock_exam.dart:3-4`; ayrıca `SINAV_2_3_4_SES_KATALOGU.md`, `daily_route.dart:117-121`):

| Sınav becerisi | Programda (puanlanan omurga) | Başka yerde | Durum |
|---|---|---|---|
| Tek ses tekrarı (söyle) | Yok (Sv1 Söyle: isteğe bağlı, puansız) | Nota istasyonu, eski ders yolu Söyle kartı | Cihaz benchmark'ı ve eğitimci onayı beklendiği için sayılmıyor |
| 2/3/4 ses tekrarı | **Yok, kapalı** (9 yuva) | Deneme sınavında da kapalı (`mock_exam.dart:73-76`). "Kaç ses?" yalnız sentetik sayma (`voice_count.dart:25-26`) | Kayıt bekliyor (AGENTS.md) |
| Ezgi tekrarı (söyle) | Yok. Algı vekilleri var: kontur (Sv2), dikte (Sv6+) | Melodi yankısı yalnız sınav hedefinin rotasında, günaşırı, "taslak ölçüm" | Cihaz doğrulaması açık |
| Ritim tekrarı | **Var, güçlü:** her seviyede dokunarak; aksak 5/8, 7/8, 9/8; usta tek dinleme | Alkış (mikrofon) sınav rotasında | Dokunma ≠ alkış; cihaz gecikmesi doğrulanmadı |
| Aralık tanıma | Var (12, çıkan/inen/karışık, bölgeler), ardışık | — | Armonik aralık yok |
| Akor tanıma | Yok (kapalı) | Serbest pratik akor quizi tekil örnekleri üst üste çalıyor, program açıkken erişilemiyor | Kayıt bekliyor |
| Dizi / mod | Var (9 dizi) | — | — |
| Derece (fonksiyonel) | Var (Sv6–8, 13–16) | — | Kadans kaydı yok, ezgisel bağlam kullanılıyor |
| Ezgi diktesi | Var (3→7 nota, Do/Sol/Fa/La minör) | — | Kontrole girmiyor (D3) |
| Ritim diktesi | Var (B1–B3, tek ölçü) | — | Tek ölçü, ölçü türü yok |
| Deşifre, solfej, porte okuma | Yok | — | "henüz hazır değil" (`daily_route.dart:120-121`) |
| Eser seslendirme | Yok | Deneme sınavında öğrencinin kendi yürüttüğü istasyon | — |
| Kadans / yürüyüş | Yok (kapalı) | Serbest pratik yürüyüş quizi | Kayıt bekliyor |

Not: sınav hedefinin alt başlığı "Aralık dersiyle başla; porte ve dikte hazırlanıyor" (`daily_route.dart:68`), eksik içerik metni "…solfej ve dikte henüz hazır değil" (`daily_route.dart:120-121`) diyor. Oysa dikte Sv6'dan beri var ve program yön/vuruşla başlıyor (§8).

---

## 5. İlk 3 dakika, ilk gün, ilk hafta

### 5.1 Ekran ekran (hesapsız yol)

1. **Karşılama:** sessiz parçacık sözcük animasyonu ("Dinle, Hisset…") → "Hadi başlayalım" (`onboarding_flow.dart:568, 610-651, 784-790`).
2. **Giriş paneli:** Apple, Google, E-posta düğmeleri. Altta metin bağlantısı "Hesapsız başla" ve "Pratik hesapsız da çalışır; koro ve Premium hesap ister." (`onboarding_flow.dart:678-741`). Hesap açarken doğum yılı soruluyor, 13 yaş altına hesap açılmıyor, 13–17 için koro ve Premium veli onayı istiyor (`consent_screens.dart:55-60, 107-118`).
3. **Ad:** "Sana nasıl seslenelim?", "Şimdilik atla" (`onboarding_flow.dart:930-932`).
4. **Hedef:** çoklu seçim + "Bir korodayım…" (`:1016-1175`). "Müziğe yeni başlıyorum" seçilirse düzey otomatik "Yeni başlıyorum" oluyor (`:115-119`).
5. **Düzey:** "Müzikte neredesin? Biliyorsan kısa bir testle ileri atla." (`:1220-1224`).
6. **Dakika:** yay seçici, varsayılan 10 (`:300-341`; `trainer_store.dart:190`).
7. **Hazır:** "Planın kuruldu". Satırlar: Ders "Seviye 1 · Yön ve vuruş", nefes, (ses hedefinde) "Isınma · İsteğe bağlı · taslak, eğitimci onayı bekliyor", (sınavda) "…taslak ölçüm". Altta "Mikrofon izni yalnız sesli bir adımı açınca istenir." Düğme "İlk çalışmaya başla" (`:1331-1528`). "Seviyemi bul" yalnız program yoksa ve "Tecrübeliyim" seçildiyse çıkıyor; program herkese otomatik açık olduğu için pratikte hiç çıkmıyor (`:1348-1349`; `trainer_store.dart:413-423`).
8. **Bugün yürüyüşü:** dinleme hedeflerinde ders önce (`home_shell.dart:837-842, 1074-1077`). Sayfa: "İki sesin yönünü bul", "İkinci nota daha tiz mi, daha pes mi?", "Örnek: daha tiz (ince) / daha pes (kalın)", disk ve "Sesin açık olsun · dinleyince cevaplar açılır" (`package_flow.dart:99-150`; `listen_choice_screen.dart:350-353`).

**İlk derse kaç dokunuş:**
- "Yeni başlıyorum": Hadi başlayalım → Hesapsız başla → Şimdilik atla → hedef → Devam → Devam (düzey hazır) → Devam (dakika) → İlk çalışmaya başla = **8 dokunuşta** alıştırma ekranı, **9.'da** ilk ses.
- Sınav hedefi: düzey elle seçildiği için **9 / 10**.
- Mikrofon izni: Sv1 hiç istemiyor. İlk kez melodi yankısı/alkış (sınav rotası), Söyle adımı veya ses aralığı testi açılınca isteniyor (`onboarding_flow.dart:31-35, 1505`).

**İlk 3 dakika:** karşılama + 4 soru ekranı + plan, ardından 8 maddelik sinüs "tiz mi pes mi" (200 cent). Ölçüt 7/8; ekranda "Ölçüt (taslak): 8 sorudan en az 7 doğru." yazıyor (`package_flow.dart:148, 479-482`). Sonra sıralama kartı "Doğruluk ve süre · Sıralamaya katıl" (`rank_result_card.dart:82-156`).

**İlk gün:** 1 program turu + 2 dk nefes. Nefes zorunlu adım; ekranda "Taslak yönlendirme… eğitimci onayı bekliyor" (`breath_screen.dart:184`). Sınavda ayrıca yankı. Sonra Bugün kartı "Bugünkü tur yapıldı · Yarın: <adım>" diyor (`home_shell.dart:1115, 1130`). Bitti kartı da "Yarın: …" (`:1787`). Hatırlatıcı ilk çalışmadan sonra öneriliyor (`onboarding_flow.dart:166-167`).

**İkinci gün:**
- 1. gün temizse, iki gün kuralı aynı adımı öne alıyor (`learning_package.dart:2260-2265`). Bugün kartında yine "Paket adımıyla başla" + "İki sesin yönünü bul" çıkıyor. Kahraman kartında "Bugünün tekrarı: bunu önceki bir gün öğrendin. Bugün de temiz yaparsan bitmiş sayılır." (`package_flow.dart:1505-1511`).
- 1. gün temiz değilse, aynı adım yeni adım olarak yine geliyor.

**İlk hafta (yalnız Bugün, hep temiz):** G1 yön 200, G2 yön 200, G3 yön 100, G4 yön 100, G5 4 dokunuş, G6 4 dokunuş, G7 sekizlik çifti. Yani ilk haftada iki yön adımı ve iki basit ritim. İlk seviye geçişi 11. gün (`sim_out.txt`).

### 5.2 Kilitli ve bekleme durumları ("yarın gel")

- Kontrol, en az iki zorunlu adım iki ayrı günde temiz olmadan açılmıyor (K9) (`learning_package.dart:2114-2129`). Metinler:
  - "İki çalışma bitince açılır" (`package_flow.dart:1827`),
  - "En az iki çalışma ikinci bir günde de temiz olunca açılır." (`:1205`),
  - "Kontrol… Bugün istersen bunu yeniden yap; yarın tekrarla." (`:1211-1215`),
  - Bugün'de "kontrol başka bir gün açılır" (`home_shell.dart:1153`).
- "Bir gün daha temiz yap" (%50) (`package_flow.dart:1836`), "Öğrenildi · başka bir gün tekrar yap, bitsin" (`:1152`).
- Başarısız pekiştirme kontrolü, tekrarı yapılsa bile ertesi güne kalıyor (`learning_package.dart:2322-2323`).
- Bugün tek tur sonrası "Yarın: …" diyor, oysa aynı gün yapılabilecek yeni adım olabilir (`home_shell.dart:1130, 1787`).
- Ölçüt altı tur: "İstersen şimdi bir tur daha dene, istersen yarın devam et." (`listen_choice_screen.dart:613-616`). İkinci gün gerektiğini söylemiyor (ORTAK_PLAN 2.6).
- Kilitli seviyeler "Seviye N kontrolünü geçince açılır" (`package_flow.dart:1218-1228`).
- "Bu konuyu biliyorum · kontrole geç" yalnız kontrol zaten açıkken çıkıyor (`package_flow.dart:1184-1197, 1559-1583`). Bilen öğrenciyi hızlandırmıyor.

### 5.3 Bırakma riski en yüksek noktalar (sıralı)

1. **İlk sesten önce 7 ekran** ve en üstte üç giriş düğmesi (`onboarding_flow.dart:678-741`).
2. **Sınav adayı ve tecrübeli kullanıcı için ilk ders fazla kolay ve sinüs sesli,** "kısa test" sözü de yerine gelmiyor (§0.5).
3. **İlk tur 7/8 ölçütü + "taslak" etiketleri:** yeni başlayan 2 hata yapınca "ölçüte ulaşmadın" görüyor, güven sarsılıyor (`listen_choice_screen.dart:576-581`).
4. **2. gün aynı egzersiz, ilk hafta yeni içerik yok denecek kadar az.**
5. **"Yarın: …" mesajı** gönüllü devamı kesiyor; daha fazlası için Egzersizler sekmesini bulmak gerekiyor.
6. **Dinleme hedefinde zorunlu 2 dk nefes** ve taslak uyarısı.
7. **Gelişim'de haftalarca "VERİ YOK / ÖLÇÜM YOK".**
8. **İlk seviye geçişi 11. günde** (Bugün ritmi). İlk somut başarı geç geliyor.
9. **Sv6 sıçraması:** Bugün ritminde ~7–8. hafta.
10. **7. gün pekiştirmesi** yeni işi bir gün durduruyor. Başarısızsa ertesi güne kalıyor.
11. **Sv17 sonrası yeni içerik yok;** akor kayıtları gelmeden "renk" vaadi boş kalıyor.

---

## 6. Aralıklı tekrar ve seviye geçişi: kodda tam kurallar

**Gün anahtarı ve saat dilimi.**
- `dayKey` cihazın **yerel** tarihi `yyyy-mm-dd` (`trainer_store.dart:149-150`), saat `DateTime.now` (`:157`).
- Gün farkı, anahtarlar UTC tarihine çevrilip takvim günü olarak hesaplanıyor (`learning_package.dart:477-486`). `addDays` aynı (`step_review.dart:42-48`).
- Sonuç: gün sınırı yerel gece yarısı. 23:55 ve 00:05 "iki ayrı gün" sayılıyor, en az saat farkı yok. Saat dilimi veya cihaz saati değişirse gün kayabiliyor.

**Tur ölçütü ("temiz"):**
- Dinleme turları: geçerli ve `doğru ≥ toplam − 1`, toplam ≥ 4. Yani 3/4, 5/6, 7/8 (`measured_exercise.dart:56-67`). Madde sayıları:
  - yön 8 (`listen_choice_controller.dart:87-88`),
  - kontur 3-nota 8, 4-nota 4 (`:129-130`),
  - k2/B2 4,
  - diğer aralık, derece, dizi, karma 6; iki seçenekli dizi 8 (`step_size.dart`, `scale_degree.dart`, `scale_choice.dart:95-100`),
  - ölçü tanıma 8 (`package_flow.dart:394-397`).
- Ezgi diktesi: 4 ezgide 3 tam doğru. Gösterimdeki nota bazlı puan ölçütü etkilemiyor (`melodic_dictation.dart:9-15`).
- Ritim diktesi: B1 5/6, B2/B3 3/4.
- Ritim tekrarı: eksik ve fazla dokunuş 0, ortalama mutlak kayma ≤ 80 ms (`rhythm_next_step.dart:52-78`).
- Süreli turlarda süre dolarsa madde yanlış sayılıyor. Sayaç cevaplar açıldığında, yani ses bittiğinde başlıyor (`listen_choice_controller.dart:430-472`).

**Adım durumları:**
- **Öğrenildi** = en az bir temiz tur. Sıradaki adıma geçmek için yeter (`learning_package.dart:2019-2024`).
- **Bitti (iki gün kuralı)** = iki farklı günde temiz (`:2035-2037`).
- **Tekrar zamanı** = yalnız bir temiz günü var ve o gün bugünden önce (`:2039-2043`).
- Adım başına en çok 20 işaret tutuluyor; ilk iki temiz günün işaretleri hiç silinmiyor (`:1944, 1973-1987`).

**İmleç önceliği (her gün):**
1. Herhangi bir pakette vadesi gelmiş pekiştirme kontrolü (`learning_package.dart:448-454`).
2. Başarısız kontrolün tekrar adımı, kontrolden daha yeni bir tur yapılana kadar (`:2250-2259`).
3. İki gün tekrarı (`:2260-2265`).
4. Öğrenilmemiş ilk zorunlu adım.
5. Kontrol kapalıysa bitmemiş ilk adım (`checkWaiting`).
6. Kontrol (`:2273`).

İsteğe bağlı ısınma ve Söyle asla "sıradaki" olmuyor (`:2196-2201`).

**Kontrol:**
- Açılması için en az **2** zorunlu adım bitmiş olmalı; zorunlu adım 2'den azsa hepsi (`learning_package.dart:2118-2129`).
- Her bölümün ilk geçerli turu sayılıyor. Yarıda bırakılırsa hiçbir şey yazılmıyor (`package_flow.dart:671-715`).
- Seviye, bütün bölümleri aynı denemede temiz olunca geçiliyor (`learning_package.dart:1910`). Sonraki seviye hemen açılıyor; merdiven hiç geri düşmüyor (`:433-475`).
- Mikrofon, dikte, ölçü tanıma ve Söyle kontrole girmiyor (`:84-89`).

**Pekiştirme:**
- Kontrol geçişinden **7 takvim günü** sonra aynı bölümler `…check.firm` kimliğiyle tekrar soruluyor (`learning_package.dart:246-265, 2291-2335`).
- Başarısız bölüm → tekrar adımı → yeniden kontrol, ama aynı gün değil (`:2322-2323`).
- Pekiştirme hiçbir seviyeyi geri almıyor.

**Aralıklı tekrar:**
- Bir seviyenin zorunlu adımları **pekiştirmenin geçildiği gün** tekrara giriyor (`step_review.dart:230-237`). İlk tekrar +14 gün.
- Temiz tekrar sonraki kutuya geçiriyor: +30, +60, +120 (sonra 120'de kalıyor) (`:21, 141-149`).
- Kaçan tekrar bir kutu geri düşürüyor, ertesi güne alıyor; sonraki temiz tur kutuyu koruyor (`:150-155`).
- Gün içinde adım başına bir kez sayılıyor (`:139`).
- Program sürerken günde en çok 1 tekrar, yeni işten önce; o gün ders = tekrar + 1 yeni tur (`:23`; `trainer_store.dart:480-485`).
- Program bitince günde 3 tekrar turu; vadesi gelen yoksa "en zayıf adım" seçiliyor (son 6 turdaki hata oranı, 3 gün dinlenme) (`step_review.dart:24-37, 239-280`).
- Tekrarlar hiçbir adımı, seviyeyi veya yıldızı geri almıyor (`:18-19`).

**Yıldız:** 1 = kontrol geçildi, 2 = pekiştirme geçildi, 3 = tüm zorunlu adımlar kontrolden ≥30 gün sonra bir tekrarda temiz. Hiç düşmüyor (`step_review.dart:282-296`).

---

## 7. Öğrenci ekranına sızan iç dil

### 7.1 Süreç ve geliştirici terimleri (TR / EN)

| Yer | Metin | Sorun |
|---|---|---|
| `home_shell.dart:1111` | "Paket adımıyla başla" / "Start with the package step" | İç ad; öğrenci "paket" diye bir şey bilmiyor |
| `home_shell.dart:1153` | "… · kontrol başka bir gün açılır" | Kuralı gerekçesiz söylüyor |
| `koro_hub.dart:478` | Egzersizler alt başlığı "Programın" | Yarım cümle |
| `package_flow.dart:480-482` | "Ölçüt (taslak): N sorudan en az N−1 doğru." / "Criterion (draft)" | "taslak" ve "ölçüt" |
| `package_flow.dart:394-397` | "Taslak ölçüt: 8 soruda 7 doğru." | aynı |
| `package_flow.dart:755-757, 795-806` | "her bölümün ilk geçerli turu sayılır…", "ortalama kayma en çok 80 ms (taslak ölçüt)" / "draft criterion" | Teknik birim ve süreç dili |
| `package_flow.dart:1141, 1152` | "Denendi · geçmek için ölçütü bir turda karşıla", "Öğrenildi · başka bir gün tekrar yap, bitsin" | Jargon |
| `listen_choice_screen.dart:573` | "Temiz tur: ölçüt karşılandı." | "Temiz tur" iç terim |
| `learning_package.dart:1060` | "Tiz tıklar arasındaki vuruşları say. İsteğe bağlı, taslak." / "Optional draft." | "taslak" |
| `rhythm_imitation_screen.dart:254-258` | Her program ritim adımında uyarı etiketi "Taslak, eğitimci onayı bekliyor" / "Draft, awaiting educator approval" | En görünür sızıntı |
| `rhythm_imitation_screen.dart:617-625` + `draft_micro_lessons.dart` (puls) | "Puls kavramı (isteğe bağlı taslak metin)". Açılan derste: "Mevcut taklit motorunda ilk dokunuş çapa olur ve ilk giriş zamanı ölçülmez. Ders örnekleri henüz bağlı değil.", "Onaylı karşılaştırma sesleri bekleniyor", "ders takvimi henüz bağlı değil" | Geliştirici notu öğrenci metninde |
| `rhythm_imitation_screen.dart:726-727, 1218-1223, 1381-1388, 1440` | "X ms geç/erken", "Ortalama mutlak sapma" | Teknik birim (çocuklar dahil) |
| `dictation_pages.dart:409, 577, 1015` | "Ölçüt (taslak)…", "Taslak içerik: ezgiler ve ölçüt eğitimci onayı bekliyor." | Süreç dili |
| `pitch_sing_card.dart:883-889`; `melody_echo.dart:1270-1274`; `lesson_flow.dart:1169-1176` | "N sent üstündeydin", "N sent tiz", "Tanısal fark: … sent" / "c sharp" | Teknik birim ("sent" Türkçede yaygın değil) |
| `breath_screen.dart:184, 269`; `warm_up_screen.dart:355, 411` | "Taslak yönlendirme… eğitimci onayı bekliyor", "Taslak, ölçüm yok" | Süreç dili, zorunlu nefes adımında |
| `home_shell.dart:878`; `onboarding_flow.dart:1344` | "İsteğe bağlı · taslak, eğitimci onayı bekliyor" | aynı |
| `onboarding_flow.dart:1385`; `home_shell.dart:1004, 1039` | "…taslak ölçüm", "Ses · isteğe bağlı mikrofon, taslak ölçüm" | aynı |
| `home_shell.dart:2816, 3014`; `week_plan_screen.dart:33, 63` | "taslak plan", "Isınma (isteğe bağlı, taslak)" | aynı |
| `stats_tab.dart:455, 1110, 1128`; `skill_axes.dart:283` | "TASLAK ÖLÇÜM", "deneysel, cihazda doğrulanmadı", "gösterge" | Dürüst ama teknik |
| `daily_route.dart:117-121, 128` | Sınav: "Makam melodileri, solfej ve dikte henüz hazır değil…" | Dikte var; metin eskimiş |
| `stats_tab.dart:336-340`; `home_shell.dart:2250-2258` | "PRATİK SEVİYESİ 1 · Dinleyici" | Program "Seviye"si ile karışıyor |

"Taslak" ve "eğitimci onayı bekliyor" uyarılarının kaldırılması **önerilmiyor**; dürüstlük kuralı gereği kalmalı. Öneri, bunları tek yerde ve öğrenci diliyle toplamak (§9).

### 7.2 Kısaltmalar ve iki adlandırma sistemi

- **Programdaki dinleme dersleri:** `_stepLabel` "Yarım ses / Tam ses / Küçük 3'lü / Büyük 3'lü / Tam 4'lü / Tam 5'li / Triton / … / Oktav" (`package_flow.dart:496-509`). Örnekler "Örnek: Do–Mi (büyük 3'lü)" (`:527-536`).
- **Serbest pratik (Türkçe arayüz):**
  - aralık seçenekleri kısa kimlikle: `itemLabel(..., long:false)` → `m2, M2, m3, M3, P4, A4, P5, …` (`trainers.dart:301`; kimlikler `music.dart:212-290`; `quiz_view.dart:368-377`),
  - yardım sayfası bunları öğretiyor: "Kısaltma: küçük = m, büyük = M (m2 = küçük 2'li…)", "(P4, P5, P8)… artık 4'lüdür (A4)" (`music.dart:702-735`),
  - akorlar `maj/min/dim/aug/dom7` (`music.dart` `chordNamingRules`).
  - Repo'nun kendi sınav kataloğu Türkçe kısaltmayı kullanıyor: "k2/B7" (`SINAV_2_3_4_SES_KATALOGU.md:22`).
- **Derece etiketleri:** "1 · Do", "♭3 · Me", "♯4 · Fi", "♭7 · Te", "♭2 · Ra", "♭6 · Le" (`trainers.dart:310-340`). Programda Sv6'dan itibaren seçenek olarak kullanılıyor (`package_flow.dart:259-262, 433-436`). Bunlar İngilizce kromatik hareketli-do heceleri. Ton her soruda değiştiği için "3 · Mi" Sol majörde aslında Si demek.
- **Dikte:** sabit Do adları ("Tuş adları sabit Do adları olarak kalır", SES_EGITIM §6; `dictation_pages.dart:445-453`).
- Sonuç: sabit-do ile hareketli-do aynı programda açıklanmadan karışıyor; `LEARNING_MODEL.md` "karışık terminoloji kullanılmaz" diyor. **Eğitimci kararı gerekir.**

### 7.3 Metin hatası

Seviye 15 kontrol alt başlığı "İki bölüm: on iki aralık, ardından **on bir** vuruşluk usta ritim." / EN "eleven-beat" (`learning_package.dart:1691-1693`). Oysa bölüm `masterConcept12` (12 dokunuş: `rhythm_concepts.dart` `_master(masterConcept12, …)`) ve adım başlığı "Usta ritim: on iki vuruş" (`learning_package.dart:1657`).

---

## 8. Belge ↔ kod çelişkileri (kod esas alındı)

| Belge | Belgede | Kodda |
|---|---|---|
| PAKET_PROGRAMI:13 | "Bugün kodda Seviye 1–3 var" | 17 seviye (`learning_package.dart:371-379`) |
| PAKET_PROGRAMI §2 kural 4, §5 | P2–P6'da "4 alıştırma + 1 kontrol" | 2–4 zorunlu + isteğe bağlı + Söyle (`inv_out.txt`) |
| PAKET_PROGRAMI §5 Sv2 | ladder-rhythm 7/8/9 | concept-rest-a/b/c (`learning_package.dart:617-653`) |
| PAKET_PROGRAMI §2 kural 1 | "Bir adım, bir eksen" | Dikte Sv10 ve Sv14'te iki eksen (`melodic_dictation.dart:58-71`) |
| PAKET_PROGRAMI §3 | 10 dk/gün ile 10–13 hafta | Bugün ritminde 21–40 hafta; yalnız gönüllü 10 dk ile 9–13 hafta (§4.2) |
| SEVIYE_6_17 §5.4, §8.2 | "hızlı bir öğrenci bir seviyeyi tek günde geçebilir", "sıradaki adım ve kontrol ilk temiz denemede açılır" | K9: kontrol için 2 adım iki ayrı günde (`learning_package.dart:2114-2129`). Aynı belgenin §7'si K9'u onaylıyor, ama bu paragraflar eskimiş |
| SEVIYE_6_17 §5.2 Sv14 | "Minör renk" | "Pes ve tiz" (`learning_package.dart:1556-1560`) |
| LEARNING_MODEL "12 dakikalık günlük çalışma" | 2 dk mikroders, geri çağırma, aktarım, özet | Bugün'de mikroders yok; ders 1 tur (`trainer_store.dart:467-485`) |
| LEARNING_MODEL "1/3/7/14 gün tekrar kuyruğu" | Hipotez | 7 gün pekiştirme + 14/30/60/120 (`step_review.dart:21`). Sonradan alınmış karar, belge güncellenmemiş |
| LEARNING_MODEL "Fixed-do/movable-do… karışık terminoloji kullanılmaz" | — | Derece hareketli-do, dikte sabit-do (§7.2) |
| PAKET §8.6, §5 Sv16 notları | "Sayaç sesle birlikte başlıyor (quiz_view)" | Program sayacı ses bitince başlıyor (`listen_choice_controller.dart:430-453`); belge eskimiş |
| `koro_hub.dart:462-465` (kod içi belge) | "the catalog sits behind 'Serbest pratik'" | Program ekranında bu bağlantı yok (`koro_hub.dart:466-490`) |
| `placement.dart:40`; `onboarding_flow.dart:1222` | "kısa test bildiklerini atlatır" | Program yerleştirmesi yok (`onboarding_flow.dart:1348-1349`; `placement_flow.dart:1-4`) |
| `daily_route.dart:68, 117-121` | Sınav: "porte ve dikte hazırlanıyor", "dikte henüz hazır değil" | Dikte Sv6'dan beri var |
| `week_plan_screen.dart:34-40`; `daily_route.dart:419-443` | 7 günlük planda "Aralık dersi" gibi beceri yolu adları | Bugün'de ders program adımı. Plan ile gerçek ders farklı |
| ORTAK_PLAN §1, 2.1, 2.2, 2.6 | — | Kodla doğrulandı: ilk ders hatada öğretmiyor; katalog girişi yok; sinüs ses; sonuç metni ikinci günü söylemiyor |

---

## 9. Öneriler (uygulanmadı)

İşaretler: **[K]** kullanıcı kararı · **[E]** eğitimci onayı · **[C]** gerçek cihaz/mikrofon testi · **[B]** ölçüt ya da tolerans değişikliği, benchmark ve eğitimci onayı gerekir. Hiçbir öneri mevcut puanlamayı veya toleransı değiştirmiyor; değiştirme fikri olanlar **[B]** ile işaretli.

### 9.1 Günlük seans yapısı

1. **Ders miktarını süreye bağla** **[K]**. Ölçütler aynı kalsın; yalnız Bugün'deki program turu sayısı süreye göre değişsin:
   - 3 dk = 1 tur,
   - 8 dk = vadesi gelen tekrar + 1 yeni tur + seviyenin ritim adımı,
   - 15 dk = bunlara ek dikte veya Söyle.
   Bugün `packageDoneToday` tek tur sayıyor (`trainer_store.dart:467-485`).
2. **Yeni kavram için 30–60 sn'lik giriş kartı** **[E]**. Mevcut Türkçe açıklamaları kullan (`music.dart:212-290, 702-760`). Kart: 2–3 cümle + aynı kökte iki örnek (var) + bir "çapa". Çapa (bilinen ezgi veya solfej kalıbı) lisanslı ya da özgün olmalı ve eğitimci seçmeli. Kart yalnız `newSteps / newDegrees / newScales` olan adımlarda (24 adım) görünsün. Puansız, deftere yazılmaz.
3. **Hata anında karşılaştırma** **[E]**. "Doğrusu: X"ten sonra "Senin cevabın: Y" ile "Doğrusu: X" ardışık çalınsın. Quizdeki "Farkı dinle" bileşeni hazır (`quiz_view.dart:1106-1160`). Puanı değiştirmez (ORTAK_PLAN dilim 2b ile aynı yön).
4. **İlk soruya kadar görünen örnekler** tur boyunca küçük bir "Örnekleri dinle" düğmesiyle açılabilsin. Puansız, sayılmaz. Sınırsız açmanın öğrenmeye etkisi eğitimciyle tartışılmalı **[E]**.
5. **Kapanış satırı:** "Bugün: X'i öğrendin. Yarın: Y." Ama aynı gün yapılabilecek adım varken "Yarın" yerine "İstersen bir adım daha var" denmeli (`home_shell.dart:1130, 1787`) **[K]**.
6. **Dinleme hedeflerinde nefes adımı isteğe bağlı olsun** ya da sona alınsın **[K]**. Nefes rehberinin içeriği kapsam dışı (kullanıcı kararı 2026-12-09); öneri yalnız sırası ve zorunluluğu hakkında.

### 9.2 Haftalık ritim

- 5 öğrenme günü (yeni + tekrar) + 1 **"karma gün"** + 1 serbest gün.
  - Karma gün: o güne kadar açılan havuzlardan süresiz karma tur. Karma tur motoru hazır (`mixed_round.dart`), Sv17'ye kadar beklemesine gerek yok **[E][K]**.
  - Serbest gün: seri kırılmasın; "dinlenme günü" tanımı **[K]**.
- **Sınav hedefi için haftalık "istasyon günü":** tek ses + ezgi tekrarı + alkış. Puansız, durum gösterimli. 2/3/4 ses kayıtlar gelince eklenir **[C][E]**, AGENTS.md'deki kayıt kuralı aynen geçerli.

### 9.3 Seviye geçişi

1. **Programa yerleştirme** **[K]**. "Tecrübeliyim" veya sınav hedefi seçen kullanıcıya Sv1–Sv5 kontrollerini doğrudan denetme yolu açılsın. Mevcut kontroller ve ölçütleri aynen kullanılsın; geçilen kontrol seviyeyi açsın, adımlar "öğrenildi" sayılmasın. Bu K9'a bilinçli bir istisna olduğu için kullanıcı kararı gerekir. Ölçüt değişmez.
2. **Sv6 yükünü azalt:** 3/4 ritmi Sv5'e, ilk dikteyi Sv7'ye kaydır **[E][K]**.
3. **Derece boşluğunu kapat:** Sv9–12'ye birer derece pekiştirme adımı ekle. Bu yeni adım kimliği gerektirir, eski kayıtlar korunur **[E][K]**.
4. **Dikte eksenlerini ayır:** önce Do'da 6 nota, sonra 6 notada Sol/Fa majör **[E]**.
5. **5/8'i 7/8'den önce zorunlu yap** ya da 7/8 kontrolünden önce kısa bir aksak giriş kartı koy **[E][K]**.
6. **Sv3 kontrolü:** 4 madde ve 3/4 ölçütünün tahminle geçilme olasılığı ~%31. 8 madde ve 7/8 seçeneği ancak benchmark ve eğitimci kararıyla değişebilir **[B]**.

### 9.4 Tekrar

- İki gün kuralı ve 14/30/60/120 aralıkları kalsın. İkinci gün tekrarı **aynı adımın yeni turu yerine** aynı havuzdan kısa (4 maddelik) karma bir tur olsun **[E][K]**. Ölçüt değişirse **[B]**.
- Tekrar günü "tekrar + yeni" bütün süreye yayılsın (§9.1-1).
- Pekiştirme başarısızsa aynı gün yeniden deneme hakkı ver; şu an ertesi güne kalıyor (`learning_package.dart:2322-2323`) **[K]**.

### 9.5 Söylemenin yeri

- Söyle adımı **sınav hedefinde varsayılan olarak** dinleme adımının hemen ardından açılsın (şu an `manualOnly`, `home_shell.dart:940-955`). Puansız ve isteğe bağlı kalsın.
- Sınavın ana istasyonları programın Söyle hattıyla eşleşsin: tek ses (Sv1), ezgi tekrarı (Sv2+), 2/3/4 ses (kayıtlar gelince).
- **Sayılması** (kontrol, yıldız, seviye) ancak gerçek cihaz/mikrofon benchmark'ı ve eğitimci onayıyla olabilir **[C][E][B]**. Yanlış oktav başarı sayılmaz (zaten öyle, `pitch_sing_card.dart:71-80, 748`).

### 9.6 Başarı ölçüleri (öğrenciye ve ürüne)

- **Gelişim'e "Program" kartı ekle** **[K]**: geçilen seviye, yıldız, biten adım sayısı, son kontrol bölümleri (geçti / tekrar gerekli). Kaynak etiketi "dokunarak cevap" olsun. Kulak eksenine **karıştırılmasın**; program turlarının Kulak'a girmemesi bilinçli bir karar (`trainer_store.dart:539-540`).
- **Kalıcılık göstergeleri** (veri zaten tutuluyor): pekiştirme geçme oranı, tekrar temiz oranı, düşme sayısı (`StepReviewState.lapses`, `step_review.dart:57-85`). Etiket "puan değil" olsun.
- **Ürün ölçüleri** (ORTAK_PLAN dilim 6): adım başına bırakma, ilk gün ikinci tur oranı, Sv1 geçiş günü, D1/D7. Onaylı ve isimsiz toplama **[K]**.
- **Öğrenmenin işe yaradığını sınamak:** görülmemiş madde ile gecikmeli kontrol, eğitimcinin aynı rubrikle bağımsız değerlendirmesi (LEARNING_MODEL "Öğrenmenin işe yaradığını…"). Bunlar sahte veya sentetik testle geçilmiş sayılmaz **[E][C]**.

### 9.7 Dil düzeltmeleri **[K]**, terim seçimi **[E]**

- "Paket adımıyla başla" → adımın kendi adıyla başla ("Tiz mi pes mi ile başla"). "Programın" → "Programın: Seviye N".
- "Ölçüt (taslak): 6 sorudan en az 5 doğru" → "Geçmek için: 6 sorudan 5 doğru". "Taslak" uyarısı her ekran yerine Ayarlar'daki beta notunda tek yerde dursun (`settings_tab.dart:691`). Dürüstlük kuralı gereği uyarının **kaldırılması değil, toplanması** öneriliyor **[K]**.
- "ms" ve "sent" yerine "biraz erken / biraz geç / tam zamanında", "biraz tiz / biraz pes". Sayısal ayrıntı "Ölçüm ayrıntısı" altında kalsın.
- Puls mikrodersindeki geliştirici cümleleri öğrenci metninden çıkarılsın (`draft_micro_lessons.dart`).
- Aralık kısaltmaları Türkçede tek sisteme insin ("küçük 3'lü", gerekiyorsa "k3/B3"). Derece etiketleri sabit-do mu, hareketli-do mu, numara mı: **[E]**.
- `learning_package.dart:1691` "on bir" → "on iki" (EN "eleven" → "twelve").
- "vuruş" ile "dokunuş/ses" ayrımı **[E]**.

### 9.8 Reşit olmayan kullanıcılar

- Hesapsız pratikte yaş sorulmuyor. Hesap 13+, 13–17 için koro ve Premium veli onayı istiyor (`consent_screens.dart:55-60, 107-118`).
- Her tur sonundaki "Sıralamaya katıl" kartı ilk turlarda ve ölçüt altı turlarda gizlensin (ORTAK_PLAN karar 2). Sıralamanın küçükler için varsayılan kapalı olması düşünülsün **[K]**.
- Seri baskısı sınırlı kalsın ve gece hatırlatması olmasın **[K]**.
- "Sınav garantisi" veya "9–12 ay kurs" vaadi verilmesin (ORTAK_PLAN §6; `settings_tab.dart:691`).

---

## 10. Doğrulanmayanlar

- Cihazda ses, dokunma gecikmesi, mikrofon, Söyle, melodi yankısı ve alkış hiç denenmedi. Ritim ölçütündeki 80 ms'nin cihaz karşılığı bilinmiyor **[C]**.
- Süreler `draftMinutes` taslak tahminlerinden geliyor (`measured_exercise.dart:26-28`). Gerçek tur süreleri ölçülmedi.
- Simülasyondaki p (temiz olma olasılığı) varsayım. Zorluk arttıkça p'nin düşmesi modellenmedi; gerçek süreler daha uzun olabilir.
- Türkiye'deki sınav biçimleri uygulamanın kendi deneme sınavı ve repo belgelerinden alındı (`mock_exam.dart:3-4`, `SINAV_2_3_4_SES_KATALOGU.md`). Okul bazında doğrulanmadı **[E]**.
- Hiçbir içerik eğitimci onaylı değil (kod içinde de böyle işaretli). Bu rapor eğitimci değerlendirmesinin yerine geçmez.
