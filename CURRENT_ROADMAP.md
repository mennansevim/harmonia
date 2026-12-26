# Resonia — Current Roadmap

**2026-12-26 — SITE-02 (tanıtım sitesi baştan tasarlandı; vocalart.app'te yayında):**
`site/` uygulamanın TEMA-01 görünümüne geçti: her çalışma ailesi kendi renginde, sayfada denenebilen
bir sahne. İngilizce ana sayfa, destek/hesap silme ve 404 sayfaları eklendi; gizlilik metinleri
hesap, sıralama, düello ve velilik akışına göre güncellendi. Açık: gizlilik metninin hukuki
incelemesi, gerçek telefon ve kulak kontrolü. Kaynak: `tool/site/README.md`.

**2026-12-25 — SINAV-JURI-01 (araştırma, öneri ve tıklanabilir prova; uygulama kodu yok):** İki kişilik jüri önünde
sınav canlandırması için gerçek sınavlar, videolar, karakter üretimi ve rakipler araştırıldı. Öneri:
`docs/product/JURI_SINAVI_ONERI_2026-12-25.md`. Tıklanabilir prova:
`design-exports/juri-sinavi-2026-12-25/index.html`; jüri yerinde yer tutucu var, klipleri kullanıcı yapay
zekâyla üretecek. `lib/` değişmedi. Kadraj kararı: ikisi yan yana, hep karşıda. Jüri sözleri onaylandı (`metin.js`). Açık: sınav türü ve tekrar hakkı kararı, uygulamaya aktarma (kullanıcı "beklet" dedi; devir notu: `docs/product/JURI_SINAVI_DEVIR_2026-12-25.md`), eğitimci görüşü, 2/3/4 ses kayıtları.

**2026-12-25 — DERS-PIYANO-01/02 (kod tamam; telefon, kulak, Android ve eğitimci kontrolü açık):**
Programın dinleme soruları, örnekleri ve ezgi diktesi saf sinüs yerine kayıtlı piyanoyu çalıyor. Tiz
kayıtlar doğru adlarıyla eklendi (Si5–Do7); La5'in kaydı yok, Si5'ten indirilerek çalıyor. Çeyrek ton
ısınması sinüste. Sorular, süreler ve ölçütler aynı. "Söyle", ezgi yankısı ve ritim diktesi kapsam dışı.

**2026-12-25 — KARSILAMA-02 (kod tamam; telefon, kulak ve Android kontrolü açık):** Açılıştaki koro
kaydı çıktı; yerine özgün piyano ezgisi "A · Sabah" kondu (uzun 9 sn, kısa 3,5 sn). İzin kilidi
kaldırıldı; ses bütün derlemelerde çalar. 1.0.68 ve öncesi hâlâ koro kaydını taşır ve App Store
incelemesine gönderilmez. Yeni paket üretilmedi.

**2026-12-25 — 1.0.68 (68) TestFlight'a yüklendi:** `0634779`'dan derlendi (TEMA-01 T1–T6). Telefon denemesi
açık. App Store incelemesine gönderilmez (koro kaydı izni yok).

**2026-12-24 — TEMA-01 T6 (kod tamam, commit edilmedi; telefon, mikrofon ve eğitimci kontrolü açık):**
Tur sonucu, ders sonu, dikte ve yanlış nota sonucu, seviye kontrolü, deneme sınavı, düello, koro nabzı,
rehberli blok ve prova ısınması ortak sahnede; mikroders ortak yazı ve renkte. Listelerdeki anlamsız kırmızı
ikonlar kalktı. Bilinen dört eski taşma kapandı. Puan, ölçüt, ölçüm ve kayıt değişmedi. TEMA-01'in T1–T6
dilimleri kodlandı; koronun J2–J5 dilimleri ayrı onay bekliyor.

**2026-12-25 — 1.0.67 (67) TestFlight'a yüklendi:** `02252e2`'den derlendi (TEMA-01 T1–T5, tek seste
noktalar). `build/ios/ipa-1.0.67+67/`. App Store incelemesine gönderilmez (koro kaydı izni yok).

**2026-12-24 — Sıra sende, 2. tur (yalnız tasarım; noktalar seçildi):** İyileştirilen kenar ışığı, tutulma ve
noktalar aynı tek ses ekranında yan yana: `design-exports/sira-sende-isigi-2026-12-24/tur2.html`.
Kullanıcı **noktalar**ı seçti; tek ses ekranına aktarıldı (T5 maddesi). Öbür ses ekranları için karar yok.

**2026-12-24 — Sıra sende ışığı (yalnız tasarım; seçim açık):** Tek ses ekranı için tıklanabilir
çalışma: `design-exports/sira-sende-isigi-2026-12-24/index.html`. Piyano çalarken halka çizilir, nota
bitince sahnenin kenarına gider ve mikrofon açıkken ışık olarak kalır. Öneri: "Yumuşak" + "Kararsın".
Onaylanırsa **T5**'e girer. `lib/` değişmedi.

**2026-12-24 — TEMA-01 T5 (kod tamam; telefon, mikrofon, kulak ve eğitimci kontrolü açık):**
Ses ısınması, tek ses, ses aralığı, mikrofon testi ve kısa cümle ortak başlıkla mürdüm sahnede. Isınmada
jöle basamak, tek seste noktalar (piyano çalarken küreye toplanır, sıra gelince sahne kararır, küre ses
düzeyiyle büyür), mikrofon testinde dinleyen jöle var; orada ölçülemeyen sonuç kesik çizgili boş gövdeyle
görünür. Mikrofon, ölçüm, izin, puan ve kayıt değişmedi. Sıradaki dilim **T6** (sonuç ve çerçeve).

**2026-12-24 — TEMA-01 T4 (kod tamam; telefon, kulak ve eğitimci kontrolü açık):**
Ezgi diktesinin iki ekranı (program ve koro) tek görünümde: notalar ipte boncuk, kontrolden sonra ip
ezginin şeklini alır. "Yanlış notayı bul"da boncuklara sahnede dokunulur. İkisi kil renginde. "Kaç ses"
menekşe sahnede; cevaba kadar tek fener. Sorular, ses, puan ve geçme ölçütü değişmedi. "Kaç ses"
artık kendiliğinden geçmez, "Sonraki" düğmesi bekler. Sıradaki dilim **T5** (ses ekranları).

**2026-12-24 — TEMA-01 T3 (kod tamam; telefon, kulak ve eğitimci kontrolü açık):**
Nota, aralık, akor, dizi ve yürüyüş soruları (ders, serbest çalışma, tekrar, seviye testi) ve ders
anlatımı fenerli menekşe sahnede. Orta disk ve noktalı başlık kalktı; süre sahnenin zemininde,
çalma düğmesi altta. Sorular, ses, puan ve süre değişmedi.
Not: aralık dersindeki "Birlikte çalınan" adımı iki sesi birlikte değil sırayla çalıyor (eski
davranış, dokunulmadı); karar bekliyor.

**2026-12-24 — TEMA-01 T2 (kod tamam; telefon, kulak ve eğitimci kontrolü açık):**
Renkler onaylandı. Programın yedi dinle-seç turu ve ritim diktesi ortak sahnede: yön, ezgi şekli,
tam/yarım ses balonla (petrol); aralık, derece, dizi, karma tur fenerle (menekşe); ölçü ve ritim
diktesi jöleyle (mavi). Orta disk kalktı, çalma düğmesi altta. "Otomatik çal" bilgi düğmesinde.
Sorular, puan ve geçme ölçütü değişmedi. Sıradaki dilim **T3** (soru ekranı).

**2026-12-24 — TEMA-01 T1 (kod tamam; telefon ve göz kontrolü açık):** Tema
onaylandı; kullanıcı kararı: mavi her yere hâkim olmasın. Ritim ailesi yumuşak mavi, söyleme
(koro ısınması, parti dersleri) mürdüm. Renkler tek yerde: `lib/app/ui/stage_tone.dart`. Beş
sahneli ekran ortak `ExercisePage` iskeletinde. Sıradaki dilim **T2** (dinle-seç turları,
petrol ve menekşe; çalma düğmesi altta). Plan: `docs/product/TEMA_BUTUNLUGU_PLANI_2026-12-24.md`.
T1'in notu, T6 için: 320 px, 2× yazı, İngilizcede Gelişim ve beceri ekranlarında beş eski taşma var. Türkçede ses
aralığı girişindeki ilk bilgi kartı da taşıyor.

**2026-12-24 — 1.0.66 (66) TestFlight'a yüklendi:** `138898b`'den derlendi; jöle sahnesinde
alkış ve ritim diktesi (RITIM-JOLE-02) ile AUD-DEV-02 içinde. App Store Connect işliyor.
Yazılı izin gelene kadar App Store incelemesine gönderilmez. Açık: gerçek telefonda alkış
algılama, top/ses uyumu.

**2026-12-24 — RITIM-JOLE-02 (kod tamam; telefon, kulak, Android ve eğitimci kontrolü
açık):** Alkışla ritim ve Ritim diktesi ritim ekranının mavi jöle sahnesine taşındı,
akışları sadeleşti. Ölçüm, pencere, geçme ölçütü ve merdiven aynı. Alkış ekranı
elsiz (kullanıcı kararı); "Say" adımı da yok (geliştirici kararı, bildirildi). Açık:
gerçek telefonda alkış algılama, top/ses uyumu. Simülatörde de denenmedi.

**2026-12-24 — 1.0.65 (65) TestFlight'a yüklendi:** `61a886e`'den derlendi; jöle ses açma
ve sesli parti dersleri içinde. App Store Connect işliyor. Yazılı izin gelene kadar App
Store incelemesine gönderilmez. Açık: gerçek telefonda görüntü, ses ve top uyumu.

**2026-12-24 — KORO-JOLE-01 J1 (kod tamam; telefon, kulak, Android ve eğitimci
kontrolü açık):** Sesli ısınma jöle sahnesinde; dört partinin on iki adımı artık piyanolu
"Dinle → Şimdi sen söyle". Mikrofon ve ölçüm yok. Sıradaki dilim J2, onay bekliyor.

**2026-12-24 — KORO-JOLE-01 (analiz ve tasarım):**
Koro çalışmaları ritim ekranının jöle sahnesine taşınıyor: "dolu olan çalar, boş olan
senindir". Belge: `docs/product/KORO_JOLE_TASARIM_2026-12-24.md`, tıklanabilir çalışma:
`design-exports/koro-jole-2026-12-24/index.html`. Önerilen ilk dilim J1 (ses açma + sesli
parti dersleri). Açık: tasarım onayı, MIDI eşlik sesi (J3), kulak ve eğitimci kontrolü.

**2026-12-24 — 1.0.64 (64) TestFlight'a yüklendi:** `7664fbc`'den derlendi; açılış
sahnesi, koro sesi ve jöle ritim ekranı içinde. App Store Connect işliyor. Yazılı izin
gelene kadar App Store incelemesine gönderilmez. Açık: gerçek telefonda açılış ve ses.

**2026-12-24 — ACILIS-01 (kod tamam; gerçek telefon, kulak ve Android kontrolü açık):**
Açılış sahnesi uygulamada: günün ilk açılışında uzun (4,8 sn), sonrakilerde kısa (1,9 sn)
ve yalnız "uzak" sesi. Açık noktalar `IMPLEMENTATION_LOG.md` ACILIS-01 kaydında.

**2026-12-24 — Açılış logosu, 17. tur (Baştan mavi seçildi):** Duvar
uygulamanın mavisine bağlandı: `design-exports/acilis-logo-2026-12-24/tur17.html`.

**2026-12-24 — Açılış logosu, 16. tur (uygulamaya aktarma onayı açık):** Beyaz duvar
yok, güneşli sahneden doğrudan uygulamaya: `design-exports/acilis-logo-2026-12-24/tur16.html`.

**2026-12-24 — Açılış logosu, 15. tur (tasarım kilitlendi; kısa sürüm seçimi açık):**
İlk açılışta uzun, sonrakilerde kısa sürüm ve yalnız "uzak" sesi:
`design-exports/acilis-logo-2026-12-24/tur15.html`. Sonraki adım Flutter.

**2026-12-24 — Açılış logosu, 14. tur (yalnız tasarım; üstten alta seçildi):**
Kehribar + bal 3B yazı: `design-exports/acilis-logo-2026-12-24/tur14.html`.

**2026-12-24 — Açılış logosu, 13. tur (yalnız tasarım; renk açık):** 3B yazı için
20 renk ve tavsiyeler: `design-exports/acilis-logo-2026-12-24/tur13.html`.

**2026-12-24 — Açılış logosu, 12. tur (yalnız tasarım; renk yeniden açıldı):**
Bal rengi 3B Comfortaa: `design-exports/acilis-logo-2026-12-24/tur12.html`.

**2026-12-24 — Açılış logosu, 11. tur (yalnız tasarım; bal rengi seçildi):**
"Partisyon" + Comfortaa seçildi; 12 açık renk ve üç küçük boy:
`design-exports/acilis-logo-2026-12-24/tur11.html`. Sonraki adım Flutter'a aktarma.

**2026-12-24 — Açılış logosu, 10. tur (yalnız tasarım; "Partisyon" seçildi):** Yaprak ve
bulut ışığında SATB nota gölgeleri, altı deneme:
`design-exports/acilis-logo-2026-12-24/tur10.html`.

**2026-12-24 — Açılış logosu, 9. tur (yalnız tasarım; "Yaprak" ve "Bulut" seçildi):** Gün ışığı
ve huzme karması 10 açılış, duvarın parçası olan 12 yazı (Comfortaa dahil):
`design-exports/acilis-logo-2026-12-24/tur9.html`.

**2026-12-24 — Açılış logosu, 8. tur (yalnız tasarım; yazılar beğenilmedi):** Daha loş
altı sanatsal örnek ve 12 yazı:
`design-exports/acilis-logo-2026-12-24/tur8.html`.

**2026-12-24 — Açılış logosu, 7. tur (yalnız tasarım; ışıklar beğenildi, daha loş istendi):** Ekranı
dört eşit ışığa bölüp birleştiren dört çalışma ve altı yazı seçeneği:
`design-exports/acilis-logo-2026-12-24/tur7.html`.

**2026-12-24 — Açılış logosu, 6. tur (yalnız tasarım; "Dört ışık" seçildi):** Beğenilen
gün ışığı ve stüdyo ışığına dört koro sesi eklendi:
`design-exports/acilis-logo-2026-12-24/tur6.html`.

**2026-12-24 — Açılış logosu, 5. tur (yalnız tasarım; gün ışığı ve stüdyo ışığı seçildi):** Özgün
logoyu gerçek ışık, gölge ve kamerayla açan dört sinematik çalışma
`design-exports/acilis-logo-2026-12-24/tur5.html` sayfasında.

**2026-12-24 — Açılış logosu, 4. tur (yalnız tasarım; beğenilmedi):** Özgün
logoyla üç sade, yaklaşık 2 saniyelik açılış
`design-exports/acilis-logo-2026-12-24/tur4.html` sayfasında.

**2026-12-24 — Açılış logosu, 3. tur (yalnız tasarım; beğenilmedi):** Dört koro
sesini anlatan on sakin, sanatsal çalışma
`design-exports/acilis-logo-2026-12-24/tur3.html` sayfasında. Seçilen uygulamaya
yazılacak; telefonda kare hızı o zaman ölçülecek.

**2026-12-24 — Açılış logosu, 2. tur (yalnız tasarım; 3. tur istendi):** 1. tur
yetersiz bulundu. Yeni çalışma `design-exports/acilis-logo-2026-12-24/tur2.html`:
jöle damlalar kaydın akorlarıyla çoğalır, notaya birleşir. Onaydan sonra
uygulamaya yazılacak; telefonda kare hızı o zaman ölçülecek.

**2026-12-24 — Açılış logosu, 1. tur (yalnız tasarım; beğenilmedi):** Karşılama
sesine eş üç logo açılışı `design-exports/acilis-logo-2026-12-24/index.html`
sayfasında. Seçilince uygulamaya yazılacak.

**2026-12-23 — KARSILAMA-01 (kod hazır; hak izni ve cihaz kontrolü açık):** Koro
karşılaması günün ilk açılışında çalar, Ayarlar'dan kapanır. TestFlight (iOS beta)
paketinde var; öbür yayın derlemelerinde yazılı izin gelene kadar boş. Beta paketi
App Store incelemesine gönderilmez.

**2026-12-23 — Karşılama sesi, 6. tur (uzun "Koro ve Dönüş" seçildi; hak izni açık):**
Kullanıcının koro kaydı "Dönüş" ile süslendi, 9 sn:
`design-exports/karsilama-2026-12-23/tur6.html`. Yayından önce eser ve icra için
yazılı izin gerekir. `lib/` değişmedi.

**2026-12-23 — Karşılama sesi, 5. tur (yalnız tasarım; seçim açık):** Kamu malı
bir koro kaydından üç akor anı ve "Dönüş" ile dört düzen
`design-exports/karsilama-2026-12-23/tur5.html` sayfasında. Kullanıcının kendi
koro kaydı da seçenek. `lib/` değişmedi.

**2026-12-23 — Karşılama sesi, 4. tur (yalnız tasarım; seçim açık):** En
beğenilen ezgi "Dönüş". Hazır korolarla beş düzen
`design-exports/karsilama-2026-12-23/tur4.html` sayfasında. `lib/` değişmedi.

**2026-12-23 — Karşılama sesi, 3. tur (yalnız tasarım; seçim açık):** Kullanıcı
"Piyano ve koro" ile "Dört nota"yı seçip çeşit istedi; dörder yeni çeşit
`design-exports/karsilama-2026-12-23/tur3.html` sayfasında. `lib/` değişmedi.

**2026-12-23 — Karşılama sesi, 2. tur (yalnız tasarım; seçim açık):** Kullanıcı
ilk turdaki karşılama seslerini beğenmedi, akılda kalan alternatif ve etkileyici
bir koro istedi. Sekiz aday `design-exports/karsilama-2026-12-23/` sayfasında.
ElevenLabs üretim kotası 12 Ocak 2027'ye kadar dolu. `lib/` değişmedi.

**2026-12-23 — RITIM-JOLE-01 dokunarak ritim ekranı jöleyle (kullanıcı isteği;
commit yok):** `RhythmImitationScreen` jöle sahnesi ve kullanıcının kendi piyano
kaydından "Dolgun" sesle çalışıyor; ölçüm ve ölçüt aynı. Format, analyze, testler
ve simülatör turu tamam. **Açık:** gerçek cihazda ses/gecikme, eğitimci onayı,
alkış ekranı ve karşılama müziği kararı.

**2026-12-23 — Jöle seçildi, sesi gerçek kayda geçti (yalnız tasarım; çalış
seçimi açık):** Kullanıcı jöleyi beğendi, sentez sesi yapay buldu. Yeni
prototip `design-exports/jole-2026-12-23/`; bütün sesler kullanıcının izinli
piyano kayıtlarından kesildi, sentez yok. Kullanıcı onayıyla 8 CC0 keman
pizzicato kaydı (VSCO 2 CE) dördüncü ses olarak eklendi. Üretim kodu değişmedi.

**2026-12-23 — Sekme animasyonu, 2. tur (yalnız tasarım; jöle seçildi):**
Kullanıcı sekme fikrini ve **şimdiki mavi paleti** seçti, ilk animasyonu
beğenmedi. Üç yeni zemin (jöle, su, gergin tel), her biri kendi fiziği ve ses
efektiyle `design-exports/sekme-2026-12-23/` içinde. Üretim kodu değişmedi.

**2026-12-23 — Alkış/ritim ekranı, mavi ve karşılama müziği çalışmaları
(yalnız tasarım; seçim açık):** Üç yön (Sekiş, Dev eller, Atışma), üç yeni
mavi palet ve dört karşılama sesi `design-exports/ritim-alkis-ses-2026-12-23/`
içinde çalışan prototip olarak duruyor. Üretim kodu değişmedi. Alkış
dokunuşla temsil ediliyor; mikrofon, cihaz ve kulak onayı yok.

**2026-12-23 — AUD-DEV-02 laboratuvar temizlik kapısı:** Başarısız
ses kaynağı kapatmada geçici kayıt/kalibrasyon ve tanı görünümü
kaldırılır, aynı oturumda yeni kayıt, dinleme ve ortam ölçümü
engellenir. İptal bildirimi sonrası geç native açılış engellenir.
125 hedefli test geçti; fiziksel cihaz kabulü açık.

**2026-12-23 — 1.0.63 (63) TestFlight'a yüklendi:** `acaeea8`'den derlendi;
yeni koro girişi (KORO-GIRIS-01/02) içinde. App Store Connect işliyor. Açık:
gerçek telefonda onay → koro ana sayfası ve iki telefonda şef–korist denemesi.

**2026-12-23 — KORO-GIRIS-02 koro kendi ana sayfasına açılır (kullanıcı isteği;
yayımlanmadı):** Onaylanan korist ek dokunuş olmadan koro ana sayfasına
gelir; listeden dokunmak da orayı açar, üye listesi ana sayfadaki "Üyeler"
satırındadır. Drive'sız şefte önce kurulum açılır. Prova yanıtı kartı
kaydırmaz. Tam koşu: 3375 geçti, 15 atlandı. Açık: simülatör,
gerçek telefon ve girişli sunucu denemesi.

**2026-12-23 — KORO-GIRIS-01 koro girişi baştan tasarlandı (kullanıcı isteği;
yayımlanmadı):** Korosu olmayanın gördüğü kapı ve koronun ana
sayfası yeniden kuruldu. İmza çizim **Koro yayı**: kapıda boş yer, onay
beklerken noktalı yer, şefin prova kartında gerçek yanıtlar. Her durumda tek
ana düğme. Korist provaya ana sayfadan yanıt verir. Palet, yazı ve kit aynı;
sunucu ve paket değişmedi. Tam koşu: 3370 geçti, 15 atlandı. Açık: simülatör,
gerçek telefon ve girişli sunucu denemesi. Görseller:
`design-exports/koro-giris-2026-12-23/`.

**2026-12-22 — 1.0.62 (62) TestFlight'a yüklendi:** `323ec96`'dan derlendi;
koro F0–F2 ve SESSION-01 içinde. App Store Connect işliyor. Açık: iki
telefonda şef–korist denemesi (eser, ödev, zor yer, kayıt gönderme).

**2026-12-22 — CONS-02f referans/cevap ses yolu güvenliği:** Akor
referansının başı, doğal bitişi ve cevap kaydı öncesindeki ses yolu
imzaları eşleşmezse dinleme geçersizleşir, mikrofon açılmaz.
Temizlik başarısızlığında kalibrasyon ve yeni denemeler kilitlenir.
66 hedefli test, biçim ve statik analiz geçti. Gerçek piyano bankası,
eğitimci ve fiziksel cihaz kabulü açık.
Tam Flutter koşusu: 3358 başarılı, 14 atlanan, 0 başarısız.

**2026-12-22 — SESSION-01 kayıt öncesi ses yolu:** Tek nota ve
kısa ezgide izin sonrası, referans öncesi ve cevap mikrofonu
açılmadan önce ses yolu yeniden kontrol edilir. Bildirimsiz değişim
veya bilinen yol bilgisinin kaybolması ölçümü iptal eder, kalibrasyonu
geçersiz kılar. Fiziksel cihaz kabulü açık.

**2026-12-22 — KORO-REF-01 F2 eserler ve zor yer kodlandı (kullanıcı onaylı;
sunucu değişikliği canlıda, uygulama TestFlight 1.0.62'de):** Eserin MIDI'si, notası,
kayıtları ve ödevleri tek sayfada. Şef ödevde eser seçer, dosya yeniden
yüklenmez; aynı ölçülerde koristin basamağı korunur. Eski ödevlerden eser
önerisi çıkar, şef birleştirir, ayırır, onaylar. Çalışma ekranında **Zor
yer**: 2–4 ölçü döngüsü. Eşitleme koro başına sürüm sayacına bakar. Açık:
gerçek telefon ve girişli sunucu denemesi.

**2026-12-22 — KORO-REF-01 F1 sesli ısınma kodlandı (kullanıcı onaylı;
yayımlanmadı):** Koro Egzersiz'de **Isınmaya başla** (5 ve 10 dakika):
piyano kalıbı çalar, korist söyler, ton yarım ses yürür, adımlar kendiliğinden
ilerler. Şefte **Prova ısınması**, prova kartından ve koro ana sayfasından
açılır; tonu şef yürütür, ses kapatılabilir. Ekran açık kalır; arama ya da
kulaklık değişince durur. Kalıp modeli ve çalıcı kişisel ısınmayla ortak.
Sunucu değişmedi, paket eklenmedi. Açık: gerçek telefonda ve prova odasında
dinleme, şef ya da eğitimci onayı, tam Android derlemesi.

**2026-12-22 — KORO-REF-01 F0 kodlandı (kullanıcı onaylı; yayımlanmadı):**
Çevrimiçi koro, uygulama öne gelince ve sekme değişince yenilenir (en sık
dakikada bir; kayıt, çalışma ve dinleme sırasında bekler). Son yenileme
saati ve bağlantı sorunu görünür. Şef ödevi düzenler, kapatır, yeniden açar;
kayıt gelmemişse siler; yüklü MIDI'yi yeniden seçer. Koro ısınması ve melodi
tekrarı korodaki ses grubunu kullanır. Koro ana sayfası kısaldı, seyrek
işler **Diğer** altında. Sunucu değişmedi. Açık: gerçek sunucuyla iki
telefon denemesi.

**2026-12-22 — KORO-REF-01 koro refactor planı (F3–F5 onay
bekliyor):** Şefin aracı, prova, eser kaydı ve sesli ısınma eksikleri
çıkarıldı; altı faz yazıldı. Önerilen ilk işler F0 (güncel veri, ödev
düzenleme) ve F1 (piyanoyla sesli ısınma), ikisi de sunucu değişikliği
istemez. F2 migration'ı ve canlıya alma ayrı izin ister. Pilot kapısı F2'den
sonra. Belge: `docs/product/KORO_REFACTOR_PLANI_2026-12-22.md`.

**2026-12-22 — 1.0.61 (61) IPA hazır, yüklenmedi:** `main`'den derlendi;
uygulama kodu TestFlight'taki 1.0.60 ile aynı.

**2026-12-22 — 1.0.60 (60) TestFlight'a yüklendi:** Ana klasörün
commit'siz işleri ile `feat/astra-yenileme`'nin düzeltmeleri (R1, R11, R12)
geçici bir worktree'de birleşip derlendi ve `main`'e alındı. Ana klasör
artık `main` dalında; sonraki işler ve sürüm oradan ilerler. Cihaz denemesi açık.

**2026-12-22 — KULLANIM-01, kullanım önerisinin ilk paketi (kullanıcı
onaylı):** İlk açılış sorulardan önce iki nota dinletir (ilk ses 3.
dokunuşta). Bugün'de sıradaki iş ve günün sırası önde; puan merdiveni
Gelişim'de. Dinleme turunun sonucu puanı, gün durumunu ve kaçan soruları
gösterir. Koro Egzersiz'de taslak uyarısı bir kez, en üstte. Yarın sözü
programdan okunur. Ölçüt ve toleranslar değişmedi. Ritim ve dikte
sonuçları eski düzende. Cihaz denemesi ve eğitimci onayı açık.

**2026-12-22 — KARSILASTIR-01:** Programda yanlış cevaptan sonra
"Senin seçtiğin / Doğrusu" dinlenir; diktede "Senin yazdığın". Puana ve
kayda girmez. Cihazda dinleme açık.

**2026-12-22 — KORO-YIL-01 adım 3, "Bu hafta" kartı (ilk sürüm):** Koro
Egzersiz sekmesinin başında haftanın işleri, günlük açılış ve ses grubu işi
tek kartta. Korist haftasını kendisi seçer, hafta her pazartesi ilerler,
seçim telefonda kalır. Şefin sezon tarihi (sunucu), cihaz denemesi ve
eğitimci onayı açık.

**2026-12-22 — KORO-YIL-01 adım 2, bağlantılar:** Tek ses eşleme
(deneysel, puansız), Yanlış notayı bul ve Senkop koro Egzersiz
sekmesinden açılıyor; ekranlar kişisel tarafla ortak. Cihaz denemesi açık.

**2026-12-22 — KORO-YIL-01 adım 1, rehberli metinler:** Programın 22
egzersizi TR/EN metniyle koro Egzersiz sekmesine eklendi (yeni gruplar:
Ses kalitesi, Söz ve artikülasyon). Ses çalmaz, kayıt ve puan yok, hepsi
TASLAK. 30 rehberli blok öğretmen inceleme panosunda da listeleniyor.
Eğitimci onayı ve cihaz denemesi açık.

**2026-12-22 — KORO-YIL-01 koro yıllık programı (yalnız plan):**
52 haftanın her biri için ses, kulak-okuma, ritim-aksak, parti ve prova
işi yazıldı; 28 öğrenme haftası için S/A/T/B'ye ayrı iş, okuma ve aksak
basamakları ve CP0–CP4 eklendi. Kod değişmedi. Haftalık tablolarda evde
yapılacak işlerin %76'sının koro modunda (adım 2 sonrası)
ekranı var; kalanı yeni ekran ya da piyano kaydı
bekliyor. Şef ve eğitimci onayı yok, kimse denemedi. Önerilen sıra §10:
`docs/product/KORO_YILLIK_PROGRAM_2026-12-22.md`.

**2026-12-22 — OYUN-HATA-01 ve SERBEST-01:** "Yanlış notayı bul"
oyunu 34 bilinen ezgi ve 4 zorlukla eklendi; Egzersizler sekmesi
"Programım | Serbest çalışma" olarak ikiye ayrıldı ve program sürerken de
açık. Ezgiler ve 5/6 geçiş ölçütü taslak, eğitimci onayı bekliyor.
Simülatörde kısa deneme yapıldı; gerçek cihazda ses denenmedi. İnceleme ve öncelik
listesi: `docs/product/DERIN_INCELEME_2026-12-22.md`.

**2026-12-21 — SESSION-01 temizlik güvenliği:** Tek nota ve kısa ezgi
oturumunda kapatma/temizleme başarısızsa sonuç puansız kalır,
kalibrasyon geçersizleşir ve aynı oturumda yeni kayıt açılmaz.
Tekrar dinleme ve yeniden deneme kapalı; ekranı kapatıp açma
yönlendirmesi görünür. Fiziksel kabul açık.
Son sabit sürümde 3142 test geçti, 10 test atlandı; biçim ve
statik analiz temiz.

**2026-12-21 — MIC-01 arka plan kesintisi:** Mikrofon testi arka
planda iptal edilir; geç açılış temizlenir, otomatik devam yoktur.
Geçici izin diyaloğu inactive geçişi ayrı tutulur. Cihaz kabulü açık.

**2026-12-21 — MIC-01 kayıt ve ses yolu güvenliği:** İzin/açılış,
kayıt sonu ve temizlik sıralanır. Sessizlik veya cevapta ses yolu
değişirse ölçüm reddedilir; kapatma hatasında yeni test engellenir.
Fiziksel kabul açık.

**2026-12-21 — Canlı PCM bütünlüğü:** Akış hatası, erken kapanma veya
boyut sınırı aşımı aktif turu keser; eksik PCM geçerli WAV olmaz.
Başarısız kayıttan sonra eski kayıt okunamaz. Cihaz kabulü açık.

**2026-12-21 — Ses aralığında kayıt biçimi:** Tek merdivende örnekleme
hızı ve kanıt kaynağı değişemez. Boş, bozuk veya desteklenmeyen PCM
teknik hata sayılır; kayıt ve sonuç reddedilir. Cihaz kabulü açık.

**2026-12-20 — Ses aralığında kayıt hatası:** Teknik kayıt/okuma
hatası nota kaçırma olarak sayılmaz; önceki başarılı notalardan
yarım aralık sonucu veya geçmiş kaydı üretilmez. Cihaz kabulü açık.

**2026-12-20 — Ses aralığında kayıtlar arası ses yolu:** İlk kabul
edilen kaydın ses yolu sonraki hedef kayıtlarına bağlanır. Bildirimsiz
değişimde yeni mikrofon açılmaz; yeni tur yeni yol oluşturabilir.
Fiziksel doğrulama açık.

**2026-12-20 — Ses aralığında kapanış ses yolu:** Kayıt başı ve
sonu ses yolu imzaları uyuşmazsa PCM analiz edilmeden silinir,
aralık turu sonuçsuz iptal edilir. Cihaz kabulü açık.

**2026-12-20 — Ses aralığında kesinti:** Arka plan veya bildirilen ses
yolu/odak değişimi ölçümü sonuçsuz iptal eder. Temizlik bitmeden yeni
deneme başlatılmaz. Cihaz kabulü açık.

**2026-12-20 — Ses aralığı kayıt temizliği:** Ekran kapanınca
bekleyen kayıt iptal edilir, geç açılış sonrası kaynak temizlenir.
Başarısız dosya temizliği yeni ölçümü ve aralık sonucunu engeller.
Fiziksel cihaz kabulü açık.

**2026-12-19 — Ses aralığı referans bitişi:** Hedef nota doğal bitiş
bildirmeden cevap kaydı açılmaz. Kesilen referans aralık ölçümünü
sonuçsuz bitirir; fiziksel cihaz kabulü açık.

**2026-12-19 — Koro iç tempoda kesinti temizliği:** Arka plan, ses yolu
ve odak bildirimi yarım ölçümü iptal eder. Bekleyen mikrofon açılışı
tamamlanınca durdurulur; sonuç oluşmaz. Cihaz kabulü açık.

**2026-12-19 — Koro iç tempo referans bitişi:** Tıkların doğal bitiş
bildirimi olmadan mikrofon açılmaz. Mikrofon durdurma hatasında tempo
sonucu gösterilmez ve yeni deneme engellenir. Cihaz kabulü açık.

**2026-12-19 — Mikrofonlu alkışta ses yolu/odak kesintisi:** Ses
bağdaştırıcısının değişiklik bildirimi aktif turu iptal eder ve
yarım cevap değerlendirilmez. Cihaz bildirim doğrulaması açık.

**2026-12-18 — Mikrofonlu alkışta kapatma hatası:** Ses kaynaklarının
durdurulması başarısızsa sonuç verilmez ve yeni tur kilitlenir. Kullanıcı
ekranı kapatıp açmaya yönlendirilir. Cihaz kabulü açık.

**2026-12-18 — Mikrofonlu alkışta arka plan kesintisi:** Aktif tur
arka plana geçince sonuç yazmadan iptal edilir. Bekleyen mikrofon
açılışı tamamlanınca durdurulur; temizlik sırasında yeni tur açılmaz.
Fiziksel cihaz kabulü açık.

**2026-12-18 akşam — R12 tek ses oturumu sahibi:** platform ses oturumu yalnız
`PlatformAudioSession`'dan açılıyor. Alıştırma ve koro kayıt motorları, ısınma ve
nabız aynı portu kullanıyor. Kategori ve Bluetooth politikası değişmedi; HFP
farkı ve kesinti davranışı cihaz günü listesinde (`AUDIO_TESTING.md`).

**2026-12-18 akşam — R1 kayıt güvencesi:** altın belge testi (bütün anahtarlar),
`version` okuma (daha yeni belgenin üzerine yazılmıyor), yazma hatası Sentry'ye
yalnız türüyle bir kez, 9 kayıt belgesi için silme koruması. Görünüm değişmedi.
Sırada R12 (ses oturumu; cihaz testi gerekir).

**2026-12-18 akşam — tasarım aynı kalıyor; R11 düzeltildi:** ASTRA A/B/C
uygulanmayacak. "Verilerimi sil" artık yerel sıralama kaydını (takma ad, arkadaş
kodu, skorlar) da siliyor. Sırada görünümü değiştirmeyen işler var: R1 (kayıt
güvencesi ve bütün belgeleri sınayan silme testi) ve R12 (ses oturumu; cihaz testi
gerekir).

**2026-12-18 akşam — ASTRA-01 mimari ikinci geçiş:** kanıt `docs/product/astra-kanit/`
altına alındı; yeni R11 (silme `ranking.json`'u atlıyor, R1 ile birlikte) ve R12
(tek ses oturumu sahibi, cihaz testi gerekir). Karar hâlâ bekliyor: yön, kapsam.

**2026-12-18 — ASTRA-01 yenileme analizi (Bölüm 1, karar bekliyor):**
Worktree `../vocalart-astra`, dal `feat/astra-yenileme`. Ekran turu onarıldı
(17 atlanan adım ve 11 tekrar kare → 0; 320/390, büyük yazı, koyu, EN
seçenekleri). `docs/product/VOCALART_YENILEME_ANALIZI.md`: pazar güncellemesi
(App Store TR'de ≥10 Türkçe sınav hazırlık uygulaması), ölçülebilir "ilk 3"
hedefi, eğitim modeli, kullanım bulguları, sıralı refactor (önce kayıt
güvencesi) ve üç tasarım yönü (A Deste, B Şerit önerilen, C Merdiven;
`design-exports/astra-yonler/`). Üretim kodu değişmedi; cihaz, eğitimci ve
kullanıcı kapıları açık. Bölüm 2 yön ve kapsam kararını bekliyor.


**2026-12-18 — Mikrofonlu alkışta ses bitiş kapısı:** Referans, dört
sayma sesi ve başlangıç işareti tamamlanmadan cevap mikrofonu açılmaz.
Yarıda kesilen ses sonrası yeniden deneme sunulur. Cihaz kabulü açık.

**2026-12-17 — Koro ezgi diktesinde dinleme kapısı:** Sesli modda
klavye ilk referans bitmeden açılmaz. Arka plandan gelen gecikmiş
bitiş dinleme sayılmaz; kullanıcı yeniden dinleyebilir. Cihaz kabulü açık.

**2026-12-17 — Koro ritim diktesinde dinleme kapısı:** Sesli modda
ilk referans tamamlanmadan seçenekler açılmaz. Kesinti sonrası yeniden
dinlenebilir. Cihaz kabulü açık.

**2026-12-17 — Ritim taklidinde doğal bitiş:** İlk referans yarıda
kalırsa vuruş girişi açılmaz ve dinleme hakkı harcanmaz. Kesilen bir
tekrar, daha önce tamamlanmış dinlemenin hakkını silmez. Cihaz kabulü açık.

**2026-12-17 — Eğitim rotasında tek nota referansı:** Mobil nota söyleme
adımı artık referans yarıda kesilirse cevap mikrofonunu açmaz. Fiziksel
cihaz kabulü açık.

**2026-12-15 — REVIEW-01 öğretmen inceleme panosu (web):**
`lib/main_teacher_dashboard.dart` tüm eğitim ekranlarını tek düz listede
(355 satır: hazırlık, 6 paket/seviye/adım + kontrol + pekiştirme, 5 beceri
yolu, ezgi tekrarı, ritim/alkış merdivenleri, kütüphane) gerçek ekranla
açar. Öğretmen sırayı değiştirir, durum/not girer; tarayıcıda saklanır,
Markdown/JSON indirilir. Web için ses: `data:` URI oynatma, bellekte PCM
kayıt, ana iş parçacığında perde analizi. Sentetik tonla 0 sent doğrulandı;
gerçek insan sesi/öğretmen kullanımı ve barındırma (HTTPS) açık.

**2026-12-15 — Tek ses ve laboratuvar referansında doğal bitiş:**
Yerel C4 referansı, durma veya duraklamayla tamamlanmış sayılmaz.
Tek ses oturumu bu durumda cevap mikrofonunu açmaz. Cihaz kabulü açık.

**2026-12-15 — Kısa ezgide doğal oynatma bitişi:** Mobil ezgi
alıştırması, referans tamamlanmadan dinlemeyi saymaz veya cevap
mikrofonunu açmaz. Fiziksel cihaz kabulü açık.

**2026-12-15 — Tek ses referansında zaman aşımı:** Oynatma tutamacı
döndükten sonra 15 saniye içinde bitiş gelmezse referans durdurulur.
Mikrofon açılmaz; kullanıcı puansız olarak yeniden deneyebilir.
Fiziksel cihaz kabulü açık.

**2026-12-15 — Tek ses kalibrasyonu ve ses yolu bildirimi:** Yol
değişikliği bildirimi ortam ölçümünü sıfırlar; cihaz önceki çıkışa
dönmüş olsa bile yeni deneme önce kalibrasyon ister. Cihaz kabulü açık.

**2026-12-14 — Laboratuvarda dinleme zaman aşımı:** Oynatma başladıktan
sonra 15 saniye içinde bitiş gelmezse oynatıcı durdurulur ve yeniden
deneme sunulur; varsa tamamlanmış kayıt korunur. Cihaz kabulü açık.

**2026-12-14 — Laboratuvarda ses yolu bildirimi:** Ses yolu değişikliği
bildirimi, laboratuvar boşta olsa veya yol eski haline dönse bile ortam
kalibrasyonunu sıfırlar. Tamamlanmış kayıt silinmez. Cihaz kabulü açık.

**2026-12-14 — Laboratuvarda kapanış ses yolu kontrolü:** Kayıt
veya kalibrasyon sırasında bildirimsiz ses yolu değişirse dosya
silinir ve kullanıcıya yeniden deneme sunulur. Cihaz kabulü açık.

**2026-12-14 — Tek ses kaydında ses yolu kontrolü:** Başlangıç ve
bitiş bilgileri farklıysa kalibrasyon ve cevap kaydı analiz için
alınmaz. Cihaz doğrulaması açık.

**2026-12-14 — Akor kaydında ses yolu kontrolü:** Başlangıç ve
bitişteki giriş/çıkış bilgileri uyuşmazsa kayıt analizciye gönderilmez,
kalibrasyon geçersiz sayılır. Fiziksel cihaz doğrulaması açık.

**2026-12-13 — Akor referansında bitiş kapısı:** Mobil akor tanısı
doğal oynatma bitişi olmadan sırayla söyleme adımını açmaz. Bitiş
gelmezse yeniden dinleme sunulur. Kayıt, eğitimci ve cihaz kabulü açık.

**2026-12-13 — Dinle–seç dinleme sayısı:** Program ve karma dinleme
turlarında yalnız oynatıcıda sonuna ulaşan referans sayılır ve ilk
cevabı açar. Başarısız tekrar önceki geçerli dinlemeyi silmez.
Cihazda duyulabilirlik ve ses kesintisi kabulü açık.

**2026-12-13 — Dinle–seç çıkış temizliği:** Programın dinleme
turundan çıkıldığında ekrana ait oynatıcı kapatılır. Yarım tur
geçmişe yazılmaz. Geçici dosya temizliği fiziksel cihazda doğrulanmadı.

**2026-12-12 — Dinle–seç turunda arka plan kesintisi:** Bir soru
çalmaya devam ederken uygulama etkinliğini kaybederse eski oynatma
cevabı açmaz ve dinleme sayısına yazılmaz. Cihaz doğrulaması açık.

**2026-12-12 — Program diktesi çıkış temizliği:** Ezgi ve ritim
diktesinden çıkıldığında sayfaya ait oynatıcı kapatılır ve adaptör
kendi geçici WAV'ını temizler. Fiziksel cihaz doğrulaması açık.

**2026-12-12 — Diktede arka plan kesintisi:** Programın ezgi ve ritim
dikteleri uygulama etkinliğini kaybedince çalmayı durdurur. Yarım kalan
deneme sayılmaz ve dönüşte otomatik başlamaz. Cihaz kabulü açık.

**2026-12-12 — Ses oynatıcısında geç başlayan klip engeli:** WAV
hazırlanırken gelen durdurma, kapanış veya yeni istek eski klibin
başlamasını engeller. Başlatma ve temizlik sıraya alınır; oynatmanın
bitmesi beklenmeden durdurma istenebilir. Fiziksel cihaz kabulü açık.

**2026-12-11 — Seviye 15–17 usta ritimleri:** Programda 12, 14 ve
16 vuruşluk karma desenler var; vuruş noktaları kapalı ve bir tam
dinleme hakkı var. Serbest pratik ve geçmiş seviye geçişleri değişmedi.
Fiziksel cihaz ve eğitimci kabulü açık.

**2026-12-11 — Seviye 6'da ölçüyü tanı:** İsteğe bağlı 2/4–3/4
dinleme turu, aynı tempo ve uzunluktaki örnekleri grup başı tıklarıyla
ayırt ettirir. Sonuç yalnız dokunarak verilen cevabı değerlendirir.
Seviye kontrolü değişmedi; cihaz ve eğitimci kabulü açık.

**2026-12-11 — Seviye 14'te değişen ölçü:** İsteğe bağlı ritim
alıştırmasında 2/4 ve 3/4 dönüşümlü; tiz tıklar ölçü başlarını duyurur.
Sonuç yalnız dokunuş zamanını değerlendirir, ölçüyü tanıdığını değil.
Seviye kontrolü değişmedi; cihaz ve eğitimci kabulü açık.

**2026-12-11 — Program ezgi diktesinde yeni tonlar:** Seviye 10'da
Sol/Fa majör; 14 ve 17'de bunlara ek olarak doğal La minör turları var.
Nota ve derece girişleri aynı ezgiyi değerlendirir; sonuç tonu ve içerik
sürümünü saklar. Cihazda dinleme ve eğitimci onayı açık.

**2026-12-10 — Bugün'ün isteğe bağlı Söyle kartı:** Sınav hedefinde ve
8 dakika veya daha uzun başlangıç/kulak günlerinde, canlı ses ve kayıtlı
ses aralığı varsa görünür. Kart yalnız seçildiğinde açılır; günlük
planı, sınav yankısı sırasını veya ustalık koşullarını değiştirmez.

**2026-12-10 — Programda aksak hazırlık sayımı:** 5/8, 7/8 ve 9/8
alıştırmalarında örnekten önce grup başlarına bir ölçülük tiz tıklar
eklendi. Seviye kontrolü, değerlendirilen vuruşlar ve puanlama değişmedi.
Cihazda duyulabilirlik ve eğitimci onayı açık.

**2026-12-10 — Program ritim diktesinde tam dinleme:** Çizim seçme ve
ölçü kurma cevapları ilk tamamlanan oynatmadan sonra açılır. Başarısız
oynatma dinleme sayısına yazılmaz. Fiziksel cihaz ve eğitimci kabulü açık.

**2026-12-09 — Program ezgi diktesinde dinleme hakkı:** Cevaplar ilk
tamamlanan çalmadan sonra açılır. Tamamlanmayan deneme dinleme hakkı
tüketmez. Cihazda duyulabilirlik ve eğitimci kabulü açık.

**2026-12-09 — Bugün kartlarının görselleri:** Ders, Nefes, Ses ısınması ve
Ses aralığı testi kartlarına renkleriyle uyumlu, yumuşak 3B görseller eklendi.
Açık kart maskot tercihine uyar. Büyük yazıda dekoratif görseller gizlenir.
390 ve 320 dp Flutter önizlemeleri incelendi. Format, analiz ve 3020 test
geçti (10 atlandı). Fiziksel cihaz kontrolü açık.

**2026-12-09 — HOME-DECK-01 Bugün ekranı sadeleştirildi (kullanıcı seçimi "C1 · Son hali"):**
- **Başlık:** "Bugün", altında "N adım, yaklaşık M dk"; sağda plan (takvim), seri (alev + gün) ve günlük XP hedef halkası içinde profil. Selamlama, tarih satırı, büyük iki renkli başlık ve Bugün'deki koyu/açık düğmesi kalktı (görünüm Ayarlar'da).
- **Yatay deste:** Günün adımları yan yana kartlar; açık adım önde mavi kart (kuş, adım açıklaması, sıradaki satırı, Başla). Diğer kartlar açık renk, kendi adımını açar; biten "Tamam" der. Gün bitince öne "Bugünlük tamam" kartı ve Planı gör gelir. Noktalar desteyi izler.
- **XP merdiveni:** Toplam XP ve altı pratik seviyesi (Dinleyici 0 … Maestro 15000); dokununca Gelişim. Ses başarısı değil, pratik XP'si.
- **Kalkanlar:** İkinci "0/3" sayacı (seviye adımları), "Planı gör" düğmesi, adım listesi, Seri/Egzersiz seç kutucukları. Programın seviye ekranı paket akışından açılıyor. Sınav odağı ve günün sorusu ilk ekranın altında kaldı.
- **Karar (kullanıcı, 2026-12-09):** Alt bardaki ortadaki oynat düğmesi kalıyor; kartın başlat düğmesiyle birlikte iki başlatıcı bilerek var.
- **Açık:** Gerçek cihazda görsel ve dokunma kontrolü, destenin kaydırma hissi.

**2026-12-09 — SESSION-01 tek ses tanısı:** Kayıtla kaynak, örnekleme
hızı veya örnek sayısı uyuşmayan sonuç artık perde sapması göstermez;
yeniden deneme sunar. Fiziksel mikrofon ve benchmark kapıları açık.

**2026-12-09 — Ses eğitimi revizyonu Faz 1–2:**
- **Söyle adımı:** Her seviyede isteğe bağlı, puansız bir Söyle adımı var. Bugün'deki ses adımı, aralık ölçüldükten sonra bu adım oluyor.
- **Ölçüt:** 1–2. seviyedeki iki seçenekli turlar 8 soruda 7 doğru.
- **Ton kurma:** 3–5. seviyede aralık sorularından önce bir arpej çalıyor.
- **Terim:** Ekranlarda yalnız tiz/pes var.
- **Ritim:** Programdaki ritim adımları kavram merdiveninde: sus, uzun değerler, noktalı, 3/4, on altılık, 6/8, senkop, 5/8, 7/8, 9/8, üçleme.
- **Dikte:** "Önce söyle" uyarısı eklendi; 8. seviyeden itibaren derece cevabı var.
- **Açık:**
  - Faz 3'ün kapıları: cihaz ve mikrofon benchmark'ı, eğitimci onayı, piyano kayıtları.
- **Ayrıntı:** `docs/product/SES_EGITIM_PLANI_REVIZYON_2026-12-09.md` §11.

**2026-12-09 — KORO-EX-01 Faz 2b, tempo çalışmaları:**
- Koro Egzersiz sekmesinin ritim grubunda üç yeni satır: Metronoma atak, Sayarak söyle, İç tempo (tıksız).
- Metronoma atak ve Sayarak söyle mikrofonsuz. Giriş zamanı için cihaz gecikmesi (CAL-02) gerekiyor; ünlüyle başlayan sayılar enerjiyle güvenilir bulunmuyor.
- İç tempo deneysel ölçüm: mikrofon tıklar susunca açılır (tıkların girmemesi cihazda doğrulanmadı), yalnız vuruş aralıkları okunur. Söylenen tempo ve dağılma yalnız ekranda; puan, geçmiş, beceri ekseni yok.
- Vuruşları alkış okuyucusu buluyor; sesle ve cihazda doğrulanmadı. Bluetooth çıkışında not gösteriliyor.
- Açık: ölçülen atak/sayma, sesle başlangıç benchmark'ı, okuma merdiveni, eşliksiz solo. Ayrıntı: plan §8.

**2026-12-09 — KORO-EX-01 Faz 2a, rehberli koro egzersizleri:**
- Egzersiz sekmesinde 5 ve 10 dakikalık hazır rutin; Beden, Pipet, Siren ve Soğuma blokları.
- Partiye göre rehberli blok, soğumada öz kontrol, ses sağlığı notu.
- Hepsi mikrofonsuz ve puansız; TASLAK, eğitimci onayı bekliyor. Nefes ve ısınma değişmedi.
- Ödevler'de dudaklama yalnız ipucu; basamak eklenmedi.
- Açık (Faz 2b): metronoma atak, sayarak söyleme, okuma merdiveni, eşliksiz solo ve ritimde Bluetooth denetimi. Ayrıntı: plan §8.

**2026-12-09 — KORO-EX-01 Faz 1 korist Egzersiz sekmesi:** Koro modunda
Kütüphane sekmesinin yerini mevcut egzersizleri dört grupta gösteren
Egzersiz sekmesi aldı; Kaynaklar koro ana sayfasından açılıyor. Faz 2
(beden bloğu, pipet, siren, soğuma, okuma merdiveni, parti kartları) ve
Faz 3 (dem/akor kayıtları, cihaz doğrulaması) açık. 8 karar 2026-12-09'da
verildi (`docs/product/KORO_EGZERSIZ_PLANI_2026-12-09.md` §7); tolerans,
aksak adları ve şef ataması eğitimci/benchmark kapısını bekliyor.

**2026-12-08 — AUD-DEV-04 tanı sonucu kayıtla eşleşmeli:** Laboratuvar,
PCM kaynağı, örnekleme hızı veya örnek sayısı farklı olan işleyici
sonucunu göstermez. Kayıt korunur ve analiz yeniden denenebilir.
Fiziksel mikrofon, CAL-02 ve gerçek kayıt benchmark'ı açık.

**2026-12-08 — İsteğe bağlı ısınma günlük dersi kesmez:** Bütün
kalıplar atlanırsa sonuçtaki “Bitir” günlük rotada sıradaki dersi açar.
Isınma tamamlanmış sayılmaz; bağımsız açıldığında ekran yalnız kapanır.

**2026-12-08 — Isınma rehberi ses kesintisinde durur:** iOS ve
Android'de ses odağı kaybı veya ses çıkışı değiştiğinde çalan kalıp
tamamlandı sayılmaz ve kendiliğinden yeniden başlamaz. Sahte oynatıcı
regresyonu yeşil; fiziksel iOS/Android ve EDU-01 kabulü açık.

**2026-12-07 — Isınma sonucu ölçüm iddiası taşımıyor:** Bitiş ekranı
tamamlanan rehber kalıp sayısını veya atlandığını gösterir. Sesin
ısındığını ya da öğrencinin hazır olduğunu söylemez.

**2026-12-07 — 1.0.57 (57) IPA hazır:** Dogfood düzeltmeleri, isteğe
bağlı taslak ısınma ve bugüne kadarki commit'lenmemiş işler içinde. IPA
doğrulaması geçti (`build/ios/ipa-1.0.57+57/`). Yüklenmedi; açık olanlar
TestFlight yüklemesi ve iPhone'da VoiceOver denemesi.

**2026-12-07 — Taslak ısınmada doğru tamamlanma:** Günlük isteğe bağlı
adım yalnız ses rehberi oynatıcıda sonuna ulaşırsa sayılır. Animasyonun
bitmesi, kesinti veya sessiz önizleme yeterli değil. Eğitimci ve cihaz
kabulü açık.

**2026-12-07 — Dogfood 1.0.52 düzeltmeleri:** Erken bitirilen nefes gerçek
süre/döngüyü gösteriyor ve bugün sayılmıyor. Kulak satırı ders cevaplarını
"ölçüm yok" diye açıklıyor; "Bu hafta" son 7 gün. Seviye tarayıcısı
ayarlanabilir kontrol; hedef/seviye kartları etkin. ~30 düğme ekran
okuyucuda artık dokunulabiliyor (yeni denetim kuralı). "Sesimi hazırlamak"
seçilince kartta notu görünüyor. Taslak ses ısınması bu hedefin rotasına
isteğe bağlı, "eğitimci onayı bekliyor" etiketli bir adım olarak eklendi;
plan onsuz da tamamlanır. Hedef kartları iOS'ta artık switch değil, seçili
düğme. Açık: EDU-01 ısınma onayı ve iPhone'da VoiceOver denemesi
(`docs/qa/voiceover-dogfood-2026-12-07.md`).

**2026-12-07 — S8–S9 yerel onay referansı denetimi:** Ayrı özel dosyada
dağıtım ve eğitimci referanslarının iki özetinin de doğrulanan kayıt
paketiyle eşleştiği denetlenir. Araç insan onayını doğrulamaz ve ürün
rotasını açmaz.

**2026-12-07 — S8–S9 yayın kapısı hazırlığı:** Kullanım/dağıtım
izni ve eğitimci dinleme beyanı aynı doğrulanmış K5 paketine bağlanıyor.
Geçilmiş seviyeler yeniden kilitlenmez. Kapı ürün rotasına bağlı değil.

**2026-12-07 — Soru ekranları taşmıyor, zıplamıyor:** Dinle-seç dersleri,
dikteler ve quiz'de yanıt gelince disk/seçenek/klavye yerinde kalıyor;
"Sonraki" kaydırmanın dışında, hep ekranda. Kısa ekranda önce yalnız disk
küçülüyor (yazılar küçülmez), sonra orta kısım kayıyor. 3 boyut × 3 yazı
ölçeğinde 243 widget testi var; gerçek cihazda bakılmadı. Kullanıcı onayıyla örnek kartlarının yeri
yalnız ilk soruda tutuluyor.

**2026-12-07 — Bugün ekranında seviye:** Ana kartta "Seviye N · başlık",
seviyenin öğrenilen zorunlu adımları + kontrol için ilerleme çubuğu ve
durum satırı var; dokununca Seviyeler açılır. Gün bitince gri "tamam"
butonu yok, yerine "Yarın: ‹adım›" ve yalnız "Planı gör". Sınav hedefinde
tarih/alan/veri yokken odak kartı yerine tek satırlık "Sınava hazırlanıyor
musun?" girişi. Kural, puan, rubrik değişmedi; cihazda bakılmadı.

**2026-12-06 — S8–S9 ses kesintisi kapısı:** Özel testte odak kaybı
veya ses çıkışı değişirse cevap için yeniden dinlemek gerekir.
Kesinti izleyicisi çalışmazsa test cevap almaz; cihaz kabulü açık.

**2026-12-06 — Maestro Şapka:** Yerleştirme testi ve program seviye kontrollerinin sonucunda özgün müzik şapkası animasyonu var. Yerleştirmede becerinin yol seviyesi, programda ilgili kontrolün sonucu açıklanıyor. Profil, kayıtlı dinleme yanıtları ve deneysel ses aralığı testinden besleniyor. Fiziksel cihazda sesli duyuru kontrolü açık.

**2026-12-06 — S8–S9 gerçek oynatıcı sinyali:** Özel test,
`play()` dönüşünü tek başına yeterli saymaz; oynatıcı “tamamlandı”
durumunu da bildirmelidir. Fiziksel doğrulama açık.

**2026-12-06 — 1.0.55 (55) TestFlight'ta:** Profil toparlama, Halka/Hikâye
ses kasları ve aralık kartları; 1.0.54'teki sınav içinde prova paketi bu
dala birleşti. IPA doğrulandı, 17:32'de yüklendi. Açık: cihazda deneme,
App Privacy.

**2026-12-06 — DUEL-01 ezgi düellosu (sesiz, sıralı):** İki arkadaş aynı
yankı ezgisini kendi ses aralığında söyler; ilk ölçülen deneme sayılır,
yalnız "doğru nota/adım" paylaşılır, ses cihazdan çıkmaz. Sıralama,
seviye, XP'ye girmez; cihazda doğrulanmamış gösterge. Migration
`20261206120000_melody_duels.sql` kullanıcı onayıyla uzak projeye
uygulandı (anon → 42501); `DUEL_SERVER` varsayılanı açık. 1.0.56 (56)
TestFlight'a yüklendi.
Sitedeki gizlilik metni sıralama/düelloyu henüz anmıyor. pgTAP çalıştırılmadı;
gerçek cihaz/iki hesap uçtan uca test yok. Ezgiler 3–8 notalık taslak yankı
ezgileri (≤6,4 sn), eğitimci onayı bekliyor; telifli eser parçası yok.

**2026-12-06 — Profil toparlandı:** 15 satırlık tek liste beş kısa gruba
ayrıldı; az değişen ayarlar "Egzersiz ayarları" ve "Yardım ve gizlilik" alt
sayfalarında, yinelenen sıfırlama satırı kaldırıldı. Davranış değişmedi;
kullanıcı testi yok.

**2026-12-06 — Ses kasları Halka + aralık sonucu Hikâye kartları:** Kısa,
sağa kaydırmalı kartlar; tek genel yorum (kural tabanlı). Kendi testlerin
"aralık puanı" (yarı genişlik, yarı eşleme) ile sıralanır. Kadın/erkek
kullanıcı sıralaması için sunucu, profil alanı ve onay gerekiyor; açık.
Aralık yönergesi "yaa". Gerçek cihaz/kullanıcı testi yok.

**2026-12-06 — Egzersizler seviye kaydırıcı ve Ses kasları analizi:**
Egzersizler sekmesinde seviyeler sağa kaydırılır; her çalışma %'siyle
listelenir (iki temiz gün kuralı: 1 gün %50, 2 gün %100). Ses kasları
kartı Özet + Kulak/Ritim/Hafıza/Ses analiz sayfalarına kaydırılır; veri
yetersizse açıkça yazılır. "Kısa yorum" kural tabanlıdır, AI çağrısı yok.
Taslak notu kaldırıldı ama içerik hâlâ eğitimci onayı bekliyor. Yalnız
simülatörde bakıldı; cihaz ve kullanıcı testi açık.

**2026-12-06 — S8–S9 cihaz testi giriş noktası:** Ayrı debug hedefi,
açık bayrak ve kullanıcı eylemiyle aygıta konmuş özel K5 paketini açar.
Normal uygulamaya bağlanmadı; kurulum ve fiziksel dinleme yapılmadı.

**2026-12-06 — S8–S9 yerel QA ekranı:** Özel oturuma dinleme,
yanıt ve sonuç ekranı eklendi. Arka plandan dönünce kesilmiş kayıt
yeniden başlatılmalı. Ekran kullanıcı rotasına bağlı değil.

**2026-12-06 — S8–S9 özel test oturumu:** Yalnız tamamlanan oynatma
cevabı açar. Kesinti ya da temizleme hatası puan üretmez; uygulama
rotası ve gerçek cihaz/kayıt kabulü açık.

**2026-12-05 — S8–S9 özel test ses bağlantısı:** Soru planı yalnız
teknik denetimden geçen tam paketteki ilgili WAV ile eşleştiriliyor.
Eksik kayıtta tur kurulmaz; sentetik sesle devam edilmez. Kullanıcı
arayüzü, gerçek kayıt ve dinleme onayı açık.

**2026-12-05 — S8–S9 kayıt teslim envanteri:** Henüz incelenmemiş özel
WAV klasöründen eksik dosya, biçim ve aynı içerikli kopya raporu alınabilir.
Araç onay manifesti yazmaz; gerçek kayıtlar ve onaylar bekleniyor.

**2026-12-05 — S8–S9 akor turu çekirdeği:** K5 kayıt metadatasından
dosya tekrar etmeyen dengeli turlar ve tamamlanmış yanıtların puanı
hesaplanabiliyor. Uygulamaya bağlanmadı; ses kayıtları ve onaylar açık.

**2026-12-05 — S8–S9 akor kayıt kabul hazırlığı:** Onaylı 16 voicing için
yerel teknik ön kontrol eklendi. Dosya adı, MIDI bildirimi, hash ve
48 kHz mono WAV eşleşmesi denetlenir. Kayıt veya hak onayı eklenmedi;
paket ve 2/3/4 ses görevleri bu kontrolle açılmaz.

**2026-12-05 — Tekrar kartı pilotu grup raporu:** Yerel araç katılımcı
kodlarını yazmadan tekil dışa aktarımları birleştirir. Kart ve katılımcı
ağırlıklı doğruluk ayrı; eksik süre ve yanıtsız kartlar görünür.
Gerçek cihaz ve dört haftalık katılımcı kapıları açık.

**2026-12-05 — 1.0.54 (54) TestFlight'ta:** Sınav içinde prova paketi
(PR #1, `4e2a243`, o gün main'de değildi; 1.0.55 ile girdi) dahil. IPA doğrulaması geçti, yükleme
22:40'ta tamamlandı. Açık: cihazda deneme (kayıt saklama, iki notayı çalış,
sınav planı), App Privacy ve site gizlilik metni.

**2026-12-05 — Sınav içinde prova paketi: P2 öneri kuralı, P3 iki kayıt,
P4 kısa cümle dersleri, P5 sınav planı (kod + test):** Kullanıcı "tüm işleri
eksiksiz yap" dedi; kapsam önceki karara göre (bağımsız Şarkı Stüdyosu/P1
yok). Kalite kapısı temiz: **2674 test + 10 skip**. Hepsi sahte arka uç ve
sentetik sesle sınandı; gerçek cihaz, gerçek mikrofon, eğitimci ve kullanıcı
denemesi yapılmadı.
- **P2 otomatik öneri: yazıldı, kapalı.** `suggestTransition` yalnız
  perdesi kaçan notadan (tiz/pes) öneri üretir; oktav farkı, duyulmayan nota
  ya da yeniden deneme varsa öneri yok. `transitionSuggestionEnabled = false`:
  gerçek mikrofonla doğrulanana kadar açılmaz. Açılınca yalnız ipucu
  gösterir, seçimi öğrenci yapar.
- **P3 "İki kaydı dinle".** Ezgi tekrarında mikrofonla ölçülmüş bir turdan
  sonra "Bu denemeyi cihazımda sakla" çıkar (sınav istasyonunda yok). Onay
  sayfası kaydın yalnız cihazda kaldığını söyler. En çok iki kayıt: ilk kayıt
  sabit, yenisi son kaydın yerini alır. İki kayıt aynı ezgi, aynı içerik
  sürümü ve aynı yerleşik notalar olmalı; başka ezgi saklanırsa eskiler önce
  sorulup sonra silinir. Eski kayıt ancak yenisi yazıldıktan sonra silinir.
  Gelişim'deki kart ilk/son kaydı tarihleriyle, arka arkaya (0,8 sn ara)
  çalar, "Aynı ezgiyi yeniden söyle" aynı notaları açar, silme onay ister.
  Puan ya da yüzde yok; koşullar farklıysa yazar. Dosyalar uygulama destek
  klasöründe (`kept_takes/`), geçici klasörde değil; "Verilerimi sil" de
  siler. Kayıt klasörü yedek dışı: iOS'ta Application Support altında
  `isExcludedFromBackup` (pilot klasörüyle aynı kanal), Android'de
  `noBackupFilesDir`; yerel klasör kurulamazsa kayıt saklanmaz (yedeğe
  düşen klasöre geri dönüş yok). Yerel Swift/Kotlin değişikliği cihazda
  derlenip denenmedi. **Açık:** gizlilik metni (`site/index.html`, ana checkout'ta
  kullanıcının commit'lenmemiş değişikliği var) yerel ses saklamayı
  anlatmıyor; yayından önce güncellenmeli. 13–17 yaş için ayrı onay
  gerekip gerekmediği karar bekliyor. Gerçek cihazda kayıt/çalma ve depolama
  doluluğu denenmedi.
- **P4 üç kısa cümle dersi (taslak).** Egzersizler > Sınav > Laboratuvar'da
  "Kısa cümle dersleri": Çıkış ve iniş (iki adımlık ezgi, geçiş provası,
  cümleye dönüş), Cümle sonunda nefes (1 dk nefes + 6 ve 7 notalı ezgi),
  Ritmi gruplamak (5/8, 7/8 alkış + ezgi + ritme dönüş). Yalnız mevcut
  içerik: echo ezgileri, nefes rehberi, aksak taslakları; yeni ses/söz yok.
  Adım "yapıldı" = bir tur bitti, puan değil. Ders içinden açılan ezgi ve
  alkış seviyeyi ilerletmez; nefes rehberi günün nefes adımını işaretlemez,
  atlanan rehber "yapıldı" sayılmaz. Ezgiler ölçülmüş aralığa yerleşir;
  aralık yoksa varsayılan ton ve oktav taşıma. Günlük rotaya eklenmedi.
  **Öneri (karar değil):** pilot sonrası, bir ders haftada bir kez sınav
  hedefli rotada "derin oturum" (≥15 dk) günlerine konabilir. **Açık:**
  eğitimci onayı, elle ton seçimi, eşlikle söyleme.
- **P5 sınav yolu.** Sınav hedefi seçili öğrencinin Bugün ekranında
  "Bu haftanın odağı" kartı: isteğe bağlı sınav tarihi ve çalışma alanı
  (Ayarlar > hedef sayfası ya da karttan). Odak sırası: sınava ≤7 gün →
  deneme sınavı (kilitliyse önerilmez); seçilen alan; ilk deneme doğruluğu
  en düşük dinleme becerisi (`ProgressInsight`, ≥10 cevap); veri yoksa ezgi
  tekrarı. Odak hafta boyunca sabit kalır, yeni hafta ya da plan değişince
  yeniden seçilir. Rota ve günün tamamlanma kuralı değişmedi. Deneme sınavı
  bitince "Şimdi çalış": denemede söylenen ezginin kendisinde zor geçiş
  (istasyon atlandıysa önce normal tur), ritim, en zayıf kulak becerisi
  (yardımlar açık; deneme yardımsız kalır). "Zor geçişler" odağı ders 1'i
  açar. Koro yolu ertelendi.
  **Açık:** gerçek sınav öğrencisiyle deneme.
- Ezgi tekrarının eylem alanı büyük yazıda kaydırılabilir oldu (320×568,
  2× yazıda sonuç düğmeleri erişilebilir). Ekrana geçişin ilk karelerinde
  bu boyutta 1–2 px'lik geçici taşma görüldü; oturmuş ekran sığıyor.
  Kaynağı bulunmadı.

**2026-12-05 — Ezgi tekrarında “İki notayı çalış” (kod + test):** Alıştırma
rotasında yeni bağlantı, ezginin her komşu nota çiftini büyük satırlar
olarak listeler. Seçilen çift hemen yavaş çalar (2×); normal hızda ve
yeniden yavaş dinlenebilir. Mikrofon açılmaz; puan, seviye, geçmiş veya
tekrar kaydı yazılmaz. “Bütün ezgiye dön” normal turu başlatır. Sayfa
kapanınca, ekrandan çıkınca ya da uygulama arka plana geçince ses durur.
Sınav istasyonunda (`examMode`) gizli. Seçim elle; hizalamadan öneri yok.
Kalite kapısı temiz: **2633 test + 10 skip**. Açık: gerçek cihazda dinleme,
kullanılabilirlik denemesi (öğrenci zorlandığı geçişi kendisi buluyor mu).

**2026-12-05 — Şarkı Stüdyosu önerisi: sınav içinde prova (karar):** Dış prototip (`Codex/2026-12-05/pi/outputs/vocalart-sarki-studyosu.html`,
24 sn özgün nakarat, eşlikle söyleme, "iki notayı çalış") değerlendirildi.
Kullanıcı kararı: bağımsız bir Şarkı Stüdyosu açılmaz; PRO-01 konumlandırması
(sınav hazırlığı) korunur. "İki notalık geçiş provası" Ezgi tekrarının
alıştırma rotasına prova yardımı olarak girer. Mevcut 6–8 notalı ezgiler
içerik olarak kullanılır; şarkı, söz ve hece hattı yok. Mevcut yardımlar
(`Yavaş dinle`, `Kaydını dinle`) gibi sınav istasyonunda (`examMode`)
gizlenir. XP, seviye kontrolü ve tekrar kaydını etkilemez. İlk sürümde
geçiş elle seçilir. Notaya göre hizalamanın önerdiği geçiş, gerçek
mikrofonla doğrulanana kadar sunulmaz. Ayrı ve bağımsız iş: Bugün kartında
toplam plan süresi ile sıradaki adımın süresinin ayrımı (`DailyRoute`
zaten dakika ve nefes saniyesi taşıyor). Rakip taraması (Simply Sing,
Yousician, Riyaz, Sing Sharp, Vocal Image) yayıncı görsellerine dayanıyor;
sayılar tek kaynaklı ve doğrulanmadı. Açık: kullanılabilirlik denemesi,
gerçek cihaz.

**2026-12-05 — Bugün kartında plan süresi ve sıradaki adımın süresi
ayrıldı:** Önceden kartın çipi "Sıradaki çalışma · ~10 dk" diyordu. Oysa 10
dk günün toplam seans süresiydi, sıradaki adımın süresi değildi. Artık çip
her durumda "Bugünkü plan · yaklaşık N dk" diyor (`store.sessionMinutes`,
rotanın kurulduğu süre). Başlığın altında sıradaki adım için ayrı bir satır
var:
- Başlangıç: "Nefesle başla · 2 dk".
- Kısmen tamamlanmış gün: "Sırada: Ders · 2 adım kaldı".
- Tamamlanmış gün: "3 adımın hepsi bitti".
Süre yalnız kendi süresi belli olan adımda yazıyor: nefes rehberi
(`route.breathSeconds`). Ders, paket, yankı, ses ve zayıf beceri adımlarına
süre tahmini yazılmıyor. Paket satırının başlangıç ifadesi gerçek imleçten
geliyor: "Pekiştirmeyle başla", "Aralıklı tekrarla başla", kontrol tekrarı
ya da seviye kontrolü. Birincil düğme satırın adlandırdığı adımı açıyor
(bugün yapılmamış ilk adım). Dizeler TR ve EN; büyük yazıda satır kesilmeden
sarılıyor. Testler `test/trainer/today_plan_time_test.dart` ve
`learning_package_test.dart` içinde. Kalite kontrolü: 2616 test geçti, 10 atlandı.
**Açık:**
- Gerçek cihazda denenmedi.
- Tekrar kartı satırındaki "~N dk" (kart başına 15 sn) hâlâ ölçülmemiş bir
  tahmin. Kart değişikliği bu işin kapsamı dışında kaldı, ama hero satırı
  bu tahmini kullanmıyor.
- Selamlama satırı da toplam süreyi ("~N dk") gösteriyor; tekrar ediyor
  ama çelişmiyor.

**2026-12-05 — 1.0.53 (53) TestFlight'a yüklendi (RevenueCat gözlemci,
RANK-01, Seviye 6–17, kalıcı tekrar):** Kaynak `151badf`
(`feat/revenuecat-observer` main'e birleşti). RevenueCat yalnız gözlemci;
yetki hâlâ Supabase. `verify_ios_ipa.py` RevenueCat manifest'ini (satın alma
geçmişi, bağlı değil, tracking yok) kullanıcı kararıyla birebir kabul ediyor.
**Açık:** App Store Connect App Privacy'ye satın alma geçmişi (RevenueCat
kullanıcı kimliği = Supabase id olduğundan bağlı), işlenme sonrası cihaz
denemesi, dış test incelemesi, Android RevenueCat (Play Console bekliyor).

**2026-12-05 — Kalıcı tekrar ve seviye yıldızları (program sonrası içerik):**
Kullanıcı kararı (2026-12-05). Pekiştirmesi geçilen seviyenin zorunlu
adımları aralıklı tekrara girer: 14 → 30 → 60 → 120 gün. Temiz tekrar bir
sonraki aralığa geçirir; kaçırılan tekrar bir aralık geri düşer ve ertesi
gün yeniden gelir, oradan temiz yapılınca aralık yükselmez. Program
sürerken günde en çok 1 tekrar sunulur. Sıra: pekiştirme, kontrol sonrası
tekrar ve iki gün tekrarı önce gelir, yeni işten önce tekrar. Tekrar
günlerinde Bugün dersi "tekrar + 1 yeni tur" olunca tamam sayılır; tekrar
yeni işin yerini almaz (ikinci karar). Bugün'deki "tamam" işareti gün
içinde geri dönmez: son seviyenin ya da bitiş sonrası pekiştirmenin
kontrolü o günün dersi sayılır. Program bitince Bugün dersi
"Günün tekrarı" olur: 3 tur. Sırası gelen tekrar yoksa en zayıf adım
gelir (son 6 turdaki kaçırma oranı); son 3 günde çalışılan adım sona
bırakılır. Günün meydan okuması aynen kalır.
Seviye başına 3 yıldız: geçti, pekiştirdi, geçişten en az 30 gün sonra
tekrarda tüm adımlar temiz. Yıldız düşmez. Yıldızlar Seviyeler listesinde,
program sonu ekranında ve kartta görünür.
Düzeltmeler: Egzersizler'deki seviye yolu ve meydan okuma kademesi artık
öğrencinin merdivendeki seviyesini okuyor. Önceden pekiştirme günü üst
seviyeler "kilitli" görünüyor, kademe düşüyordu; regresyon testi var.
Kayıt defterindeki adım başına 20 işaret sınırı artık "öğrenildi/bitti"
işaretlerini silmiyor.
Sentetik simülasyon (gerçek kullanıcı verisi değil; gerçek merdiven
kuralları, varsayımsal doğruluk modeli; kanıt değil):
- Program bitişi, düzenli 15 dk öğrenci: 64 → 71 gün.
- Program bitişi, dağınık 10 dk öğrenci: 150 → 178 gün.
- Program bitişi, günde 1 tur yapan öğrenci: 308 → 277 gün (150 koşu;
  tekrar günlerinde 2+ tur yapıyor, günde ort. 7,0 → 8,4 dk).
- Bitiş sonrası günlük süre ~4 dk'dan ~11,7 dk'ya çıkıyor.
Ölçüt, tolerans ve seviye geçiş kuralları değişmedi. Tekrar seviye, adım
veya kontrolü asla geri almıyor.
Kalite kontrolü: 2615 test geçti, 10 atlandı.
Mevcut kayıtlarda pekiştirmesi geçilmiş seviyelerin adımları ilk gün
hemen "sırası gelmiş" olur (birikmiş tekrar: program sürerken günde 1,
bitince günde 3 eriyerek gider).
**Açık:**
- Cihazda deneme ve gerçek öğrenciyle süre ölçümü yok.
- Aralıklar (14/30/60/120) ve 3 tur taslak; eğitmen ve pilot görmedi.
- Bildirim/hatırlatma metni "tekrarın var" demiyor.
- Simülasyonda unutma modellenmedi.

**2026-12-04 — RANK-01 sunucusu canlıda, bayrak açık:** Kullanıcı izniyle
`supabase/migrations/20261204120000_rankings.sql` uzak projeye
(`vocalart-koro`, Mumbai) uygulandı: kuru koşu yalnız bu dosyayı
listeledi, `supabase db push` bitti, uzak migration listesinde
20261204120000 var. Anonim duman testi: `rank_me`, `rank_board`,
`rank_friend_list`, `rank_leave`, iç `_rank_ready` ve `rank_profiles`,
`rank_scores`, `rank_weeks`, `rank_friends` tabloları anon anahtarla
42501 (yetki yok) döndü; fonksiyonlar var, yalnız giriş yapmış hesaba
açık. `rankingsServerEnabled` artık varsayılan açık
(`RANKINGS_SERVER` tanımsızsa true): sunucu tanımlı sonraki derlemede
giriş yapmış ve onay kapısından geçen hesaba paylaşılan tahta, katıl
düğmesi, haftalık lig ve arkadaşlar görünür; migration'sız bir sunucuya
giden derleme `--dart-define=RANKINGS_SERVER=false` ile kapatır. Yeni
IPA/TestFlight yüklenmedi; mevcut 1.0.52 tahtaları göstermez. Kalite
kontrolü: 2591 test geçti, 10 atlandı. **Hâlâ doğrulanmadı:** pgTAP
(`supabase/tests/rankings_test.sql`, 32 test) hiç koşmadı; giriş yapmış
gerçek hesapla uçtan uca (katıl, gönder, tahta, arkadaş, ayrıl) denenmedi;
cihaz denemesi yok. Açık maddeler aynı: takma ad moderasyonu,
KVKK/aydınlatma metni, 30 kişilik lig grupları.

**2026-12-04 — RANK-01 sıralama, günün meydan okuması, arkadaşlar
(istemci hazır, sunucu deploy edilmedi):** Her dinleme turu (aralık,
derece, dizi, karma, yükseklik, kontur) bitişte doğruluk ve toplam cevap
süresiyle ölçülür: süre, cevaplar açıldığı andan (ses bitince) cevaba
kadar, süre dolan soru tam limit. Sonuç kartı "Bu tur / En iyin" ve
katılan için "Deneyenler arasında 4. · 27 kişi" + arkadaşlar arasındaki
yeri gösterir. Sıra: önce doğruluk, eşitlikte süre, sonra erken gönderen.
Günün meydan okuması: 8 soru, aynı UTC gününde aynı kademedeki herkese
aynı sorular (sabit mulberry32 tohumu, sürüm numaralı), kademe seviyeden
(S1–5 aralık, S6–11 ve S12+ karma); ilk deneme sıralanır, tekrar
pratik. Bugün ekranında ve program sonu kartında. Turları seri/XP'ye
sayılır, paket defterine yazılmaz; geçti/kaldı satırı yok. Gelişim
sekmesinde "Sıralama ve arkadaşlar": takma adla katılım (paylaşılan ve
paylaşılmayan önce yazılı), arkadaş kodu, haftalık XP ligi
(herkes/arkadaşlar), ayrılınca sunucudan her şey silinir. Hesap +
onay kapısı (18 altı veli onayı) olmadan paylaşılan tahta yok; cihazdaki
en iyiler her zaman. Sunucu: `supabase/migrations/20261204120000_rankings.sql`
+ pgTAP `supabase/tests/rankings_test.sql` (32 test) — **çalıştırılmadı**
(yerelde Supabase/Postgres yok) ve **uzak projeye uygulanmadı** (ayrı
izin). Paylaşılan tahta derleme bayrağıyla kapalı
(`--dart-define=RANKINGS_SERVER=true` olmadan istemci sunucuya hiç
sormaz): migration'sız canlı sunucuda "katıl" düğmesi görünmez, yalnız
cihazdaki en iyiler. Bayrak, deploy ile aynı onaylı adımda açılır. Bilinen
sınırlar: meydan okuma günü UTC (Türkiye'de 03:00'te yenilenir), seri
yerel gün; uygulama arka plandayken cevap kronometresi işler (1 saati
aşan tur sunucuda sıralanmaz). Ölçüt, tolerans, adım ve seviye mantığı
değişmedi. Kalite kontrolü: 2590 test geçti, 10 atlandı. **Açık:** migration deploy izni, pgTAP
koşusu, takma ad moderasyonu, KVKK/aydınlatma metni, Duolingo tarzı
30 kişilik lig grupları/terfi (şimdi tek genel haftalık liste), cihaz
denemesi.

**2026-12-04 — Paket turları seriye ve XP'ye sayılıyor:** Seviye
adımları ve kontrolleri artık günün sorusu olarak yazılıyor: seri, günlük
XP hedefi, günün görevleri ve "serini koru" bildirimi ana yolu görüyor
(önce yalnız quiz cevapları sayılıyordu; S1–17'de çalışan öğrencinin
serisi düşüyordu). XP kuralı aynı (+10 doğru, +2 denendi); ritim yankısı
turu 1 soru. Eğitmen bazlı istatistik, tekrar hafızası, ustalık ve
tolerans değişmedi. Kalite kontrolü: 2563 test geçti, 10 atlandı.

**2026-12-04 — Tekrar kartı pilotu silme güvenliği:** İzin geri çekme
işareti yazıldıktan sonra silme yarıda kalırsa günlük yeniden açılışta
kayıt ve JSON dışa aktarmayı engeller; ekranda silme yeniden denenebilir.
Fiziksel cihaz kapısı açık.

**2026-12-04 — Seviye 16–17: süre sayacı ve karma tur:** Program 17
seviyede tamam (`programmeComplete`); "Seviye 16 hazırlanıyor" yerine
"Bütün seviyeleri geçtin / Programın sonu". S16 "Süreli": derece (10) ve
dizi (9) sorularında soru başına 15 sn; sayaç ses bittikten sonra başlar,
süre dolunca "Süre doldu. Doğrusu: X", soru yanlış sayılır ama tur geçerli
ölçüm kalır (`timedOut` ölçümde). Süreli seviyeler ayrı egzersiz kimliği
(`draft-degree-timed`, `draft-scale-timed`), ayrı kohort; tolerans aynı
(5/6). S17 "Karma işitme denemesi": aralık + derece + dizi tek turda (her
türden 2, kendi seçenekleriyle), önce süresiz sonra 15 sn süreli; ritim
ustalık 16 ve 7 notalı 2 dinlemeli dikte. Kontroller: S16 süreli derece +
süreli dizi, S17 süreli karma + ritim. Kayıtlı akor/yürüyüş adımları yine
yok. Kalite kontrolü: 2557 test geçti, 10 atlandı. **Açık:** kayıtlı akor
görevleri (kayıt bekliyor); 15 sn'nin gerçek öğrenciyle denenmesi; cihaz ve
kulak denemesi; eğitimci incelemesi; push.

**2026-12-04 — Tekrar kartı pilotu cihaz QA ekranı:** Yalnız açık bayraklı
mobil debug derlemesinde Ayarlar'dan izin verilebilir, ayrı onayla JSON
görüntülenebilir ve yerel günlük silinebilir. Normal ve dağıtım derlemeleri
kapalı; gerçek cihaz doğrulaması ve katılımcı pilotu yapılmadı.

**2026-12-04 — Seviye 6–15 kodlandı, K9 kontrol kapısı:**
K9: seviye kontrolü en az iki zorunlu adım "bitti" (ikinci ayrı günde temiz)
olunca açılır; tek adımlı seviye o adımı bekler. Bütün adımlar öğrenilip
kontrol beklerken imleç bitmemiş bir adımı ve "kontrol başka bir gün açılır"
satırını gösterir. "Bu konuyu biliyorum · kontrole geç" bağlantıları ve
seviye listesindeki kontrol satırı kapı kapalıyken gizli/kilitli (artık tek
günde seviye geçilemez). Yeni görev türleri: aralık seçimi 12 aralık, yön
(inen/karışık) ve bölge (pes/tiz/hepsi); derece turu (ezgisel bağlam
1-3-5-8-5-3, son nota 1/3/5 sırayla, ~1 sn sessizlik, sonra tek nota; 12
kromatik etiket); dizi turu (9 dizi); ezgi diktesi (4 ezgi, ilk nota
kilitli, tuşlar Do Re Mi, hizalamalı işaretleme, geçme tam eşleşme 3/4,
dinleme sayısı sonuçta, S17 için 2 dinleme sınırı hazır); ritim diktesi B1
(üç çizimden seç, 6 soru 5/6) ve B2–B3 (kutulardan kur, 4 ölçü 3/4).
Paketler: Tonal Merkez (S6–8), Renkler (S9–11), Yürüyüşler ve Modlar
(S12–14), Karma Prova (S15). Kayıtlı akor/yürüyüş adımları seviyelerde
yok (adım kimliği boş bırakıldı); hiçbir kontrolde dikte/akor yok.
Serbest pratikteki ezgi diktesi de hizalamalı işaretliyor. Kalite kontrolü:
2541 test geçti, 10 atlandı. **Açık:** S16–17 (süre sayacı, karma tur);
kayıtlı akor görevleri ve `catalog.json` şeması (kayıt bekliyor); premium
bayrağı (program "öneri" diyor, `false` bırakıldı); cihaz ve kulak denemesi
(sentetik sinüs sesler, B1 çizimleri yeni şerit görünümünde, eski alkış
havuzu değil); eğitimci incelemesi; push.

**2026-12-04 — Seviye 6–17 araştırma ve tasarım (yalnız belge, kod yok):**
`docs/product/SEVIYE_6_17_ARASTIRMA_TASARIM_2026-12-04.md` rakip dikte,
akor ve derece eğitimini kaynaklı özetler; Seviye 6–17'yi seviye seviye
önerir (dikte S6'da 3 notadan; 2 seçenekli adım 8 soru 7/8, diğerleri 6
soru 5/6; kontrollerde kayıtlı akor/yürüyüş yok). Akor kayıt listesine
15 ek (toplam 73). Mockup: `design-exports/dikte-ekranlari-2026-12-04/`.
Kullanıcı D1–D4 ve K1–K9 önerilerinin hepsini onayladı (K9: kontrol en az iki adım "bitti" olunca açılır; bugün tek günde açılıyor). Tutma analizi §8.
**Açık:** eğitimci incelemesi; S8–S9 kayıt paketi (16 dosya); kod; rakip eşikleri
doğrulanamadı (EarMaster/FET kaynakları açılmadı).

**2026-12-04 — 1.0.52 (52) TestFlight'a yüklendi (iki gün kuralı,
pekiştirme, Seviye 4–5):** Kaynak `8b6440a`. **Açık:** işlenme sonrası cihaz
denemesi, dış test incelemesi.

**2026-12-04 — Tekrar kartı pilotu ilk sunum bağlantısı:** Yeni ders
öğesinin açıkça başlatılıp oynatıcı tarafından tamamlanan örneği,
isteğe bağlı pilot günlüğüne bağlandı. Geçmişten olay üretilmiyor.
İzin/dışa aktarma ekranları ve fiziksel cihaz doğrulaması açık.

**2026-12-04 — İki gün kuralı, pekiştirme, Seviye 4–5 (kullanıcı kararları, `seviye-icerigi` dalı/worktree):**
Bir çalışma ilk temiz denemede "öğrenildi", başka bir günde ikinci temiz
denemeyle "bitti" olur; ertesi gün öğrenilen ama bitmemiş adım yeni işten
önce gelir. Geçilen seviyeye 7 gün sonra aynı iki bölümlük "pekiştirme"
kontrolü gelir (ayrı defter kimliği `….check.firm`; seviyenin geçilmiş
olmasını değiştirmez); kalınan bölümün çalışması önce, yeniden deneme ertesi
gün. Seviye 4 (Üçlüler) ve 5 (Beşli ve dörtlü) yazıldı: aralık seçimi mevcut
tam/yarım ses görevinin genişlemesi, 6 soru, taslak ölçüt 6'da 5. Ritim ve
ezgi diktesi adımları yeni görev türü beklediği için seviyelerde yok.
Merdivenin paket içinde geri düşmesi düzeltildi. **Açık:** cihaz denemesi,
eğitimci incelemesi, dikte görev türleri, Seviye 6–17 (akor içeren
seviyeler kullanıcı piyano kayıtlarını bekliyor), commit. Ana checkout'a 2026-12-04'te
üç yollu birleştirildi (commit yok).

**2026-12-04 — Tekrar kartı pilotu olay bağlantısı:** İsteğe bağlı yerel
bağlantı, tekrar turundaki bilinen kartın ilk yanıtını ve ölçülen kapı
denemesini aktarır. Normal uygulama bu bağlantıyı kullanmıyor. İzin ve
dışa aktarma ekranı, ilk gösterim olayı, cihaz kontrolü ve pilot açık.

**2026-12-04 — Tek seviye merdiveni (kullanıcı kararı):** Seviyeler artık
paket başına 1'den başlamıyor: Müziğe Başlangıç = Seviye 1–2, Adımlar ve
Atlamalar'ın ilk seviyesi = Seviye 3; program belgesi Seviye 1–17 olarak
numaralandı. Öğrencinin seviyesi geçtiği en yüksek kontrolün bir üstüdür,
geri düşmez; paket sonunda "sıradaki pakete başla" adımı yok, sonraki
seviye kendiliğinden açılır. Son açık seviyeden sonra "Seviye 4
hazırlanıyor" (hiçbir yerde "Paket tamamlandı" yok). Ledger kimlikleri
değişmedi, göç yok. Kalite kontrolü: 2467 test geçti, 10 atlandı.
**Açık:** cihaz denemesi; Seviye 4 (üçlüler) için aralık görev türü ve
geçme ölçütü kararı; Seviye 4–17 içeriği yok.

**2026-12-04 — 1.0.51 (51) TestFlight'a yüklendi (PKG-03 dahil):** Kaynak
`040c000`, main ileri sarıldı. **Açık:** işlenme sonrası cihaz denemesi,
dış test incelemesi, push.

**2026-12-04 — Tekrar kartı pilotu yerel raporu:** İzinli JSON biçiminden
168 saat ve sonrasındaki ilk yanıtı, günlük tekrar sayısını, yarı ömür
değişimini ve kapı denemelerini kimlik kodlarını yazmadan raporlayan araç
eklendi. Uygulamada veri toplama kapalı; gerçek pilot yapılmadı.

**2026-12-04 — PKG-03 paket herkese:** Kullanıcı kararı:
"Müziğe Başlangıç" hedef/seviye fark etmeksizin herkesin günlük dersi; yalnız
paketten çıkan (`packageChoice = none`) normal derse döner. Teklif kartı ve
"müzik bilen başlatamaz" kısıtı kaldırıldı. **Açık:** cihaz denemesi, yeni
IPA; önceden paketi bırakmış hesapta paket otomatik geri gelmez.

**2026-12-04 — 1.0.50 (50) TestFlight'ta (PKG-02 pilotu dahil):** Kaynak
`fd1c3e5`; dahili grupta, "Ready to Submit". **Açık:** cihaz denemesi, dış
test incelemesi, push.

**2026-12-03 — PKG-02 pilotu kodda (P1 → P2 Seviye 1):** Yeni "tam ses mi,
yarım ses mi?" alıştırması (başlangıç notası değişir, örnekler Do'dan),
"Adımlar ve Atlamalar" yalnız Seviye 1, P1 sonunda "Tam ses ve yarım sese
başla". Kalite kontrolü: 2461 test geçti, 10 atlandı. **Açık:** commit, cihaz
denemesi, öğrenci pilotu, aralık ölçütü ve P2 erişim kararı, dikte görev türü.

**2026-12-03 — PKG-02 öneriler programa işlendi:** Belge ve ekran güncel
(P6 "Karma Prova", P3 derece dili, P5 son seviye hafif, P1 → P2 pilotu).
23/70 adım tek mevcut alıştırmayla oynatılabilir. **Açık:** P2 S1 için aralık
görev türü ve sabit kök kontrolü, geçme ölçütü, P2 erişimi, eğitimci incelemesi.

**2026-12-03 — PKG-02 paket incelemesi.** Uygulamada P1'in 10 çalışma
adımı ve iki kontrolü var. Taslaktaki 23 adayın 21'i tek mevcut alıştırma
kimliğine karşılık geliyor. P6'daki iki birleşik ritim satırı ayrıca tasarım
gerektiriyor. Önerilen ilk pilot P1 sonundan P2'nin ilk seviyesine geçiş.
Aralık kontrolünün ölçütü, diktenin rolü ve P2 erişimi karar bekliyor.
Ayrıntı ve diğer paket önerileri IMPLEMENTATION_LOG.md'deki PKG-02 incelemesinde.
Yerel kalite kontrolünde biçim ve analiz temiz, 2455 test geçti, 10 test atlandı.

**2026-12-03 — PKG-02 paket programı taslağı (6 paket, 17 seviye):**
`docs/product/PAKET_PROGRAMI_2026-12-03.md` ve
`design-exports/paket-programi-2026-12-03/index.html`. Tekrar yok, havuzlar
yalnız büyüyor (betik kontrolü geçti); 23/70 adım bugünkü motorla
oynatılabilir. **Açık:** yeni görev türleri, geçme ölçütü kararı, eğitimci
incelemesi, Ücretsiz/Premium kararı, uygulama.

**2026-12-03 — 1.0.49 (49) TestFlight'ta (DESIGN-25 yankı halkaları dahil):**
Kaynak `3aa9f20`; dahili grupta, "Ready to Submit". **Açık:** cihaz denemesi,
dış test incelemesi.

**2026-12-03 — Tekrar kartı pilotu cihaz dizini:** Android yedekleme dışı
özel dizini ve iOS yedekleme hariç tutma işareti için platform adaptörü
koda eklendi. İzin/olay/silme ekranı bağlantısı ve gerçek cihazda
yedekleme/geri yükleme kontrolü açık; veri toplama kapalı.

**2026-12-03 — iOS IPA 1.0.48+48 (DESIGN-25 yankı halkaları dahil):** Kaynak
`92dcb3d`; `verify_ios_ipa.py` **passed**, SHA-256 `9152c90a…8cf2`.
**Açık:** App Store Connect'e yükleme, TestFlight ve cihaz denemesi yok.

**2026-12-03 — DESIGN-25 dinleme diski “yankı halkaları” (kullanıcı seçimi):**
`ListenDisc` cam küre yerine düz renkli disk: çalarken diskten 3 halka dışa
yayılır, ilk dinlemeden önce 3 kez yumuşak nefes alır (sonra durur), çalma
süresince dolan halka kaldırıldı. Süreli soruda ince süre halkası ve doğru
cevaptaki yeşil kapanış + tik + kıvılcım korundu; azaltılmış harekette
halkalar yok. Taslaklar `design-exports/play-tusu-2026-12-03` (seçenek 04).
**Açık:** commit, cihaz denemesi ve kullanıcı kabulü yok.

**2026-12-03 — Söyle kartı tek halka butona toplandı (kullanıcı isteği):**
Ders "Söyle" adımı ve Deneme sınavı · Tek ses kartında maskot/orb, Dinle ·
Bekle · Söyle · Kontrol adım çubuğu ve ayrı başlat/durdur butonu kaldırıldı;
yerine referans görseldeki gibi tek `SingRing` var: gradyan yay adımı
gösterir, bildirim (durum metni) halkanın ortasında, eylem (Ortamı ölç /
Dinle ve söyle / Durdur / Tekrar dene) ortadaki hapta; halkaya dokunmak o
eylemi yapar. Ölçüm, skor ve oturum akışı değişmedi.
**Açık:** commit, cihaz denemesi ve kullanıcı kabulü yok.

**2026-12-03 — Paket dinleme turu ve seviye akışı (kullanıcı isteği):**
Paket dinleme turu 8 yerine **4 soru**, ölçüt **4'te 3** (kullanıcı kararı;
iki seçenekte rastgele geçme ≈%31, 8'de 7'de ≈%3,5 idi). Serbest pratik 8
soru kaldı. 4'lük ses yönü turu paket adımını geçirir ama serbest pratiğin
beceri durumu/günlük plan kanıtına sayılmaz (`comparableResults`). "Sonraki"de **Otomatik çal** işareti
(varsayılan kapalı, cihazda saklanır). Ritim adımı/kontrolü bitince "Devam
et"; kontrolde tekrar butonu yok. Ezgi ikonları şekli çiziyor. Egzersizler'de
seviye yolu, adım çubuğu ve "kontrol geçildi · seviye açıldı" satırı.
**Açık:** commit, cihaz denemesi, kullanıcı ve eğitimci kabulü yok; 4 soruluk
ölçüt pilotla doğrulanmadı.

**2026-12-03 — 1.0.46 (46) App Store Connect'e yüklendi:** Kullanıcı "Evet,
yükle" dedi. `build/ios/archive/Runner.xcarchive`'dan `xcodebuild
-exportArchive` (`destination=upload`, Xcode hesabı); 10:27'de "Upload
succeeded", Apple tarafında işleniyor. **Açık:** işlemenin bittiği, TestFlight
grubuna dağıtım, cihaz denemesi ve gizlilik etiketleri doğrulanmadı.

**2026-12-03 — iOS IPA 1.0.46+46 (paket + Google ile giriş):** Kaynak
`8380124`. `flutter build ipa --release` exit 0; `build/ios/ipa/Vocalart.ipa`
44582672 byte, SHA-256 `80049dcf…ab8a`. `verify_ios_ipa.py` **passed**
(1.0.46 (46), minimumOS 15.0, 24 gizlilik manifesti, Apple Distribution
L3Z9U2B39K). Pakette boş `Sentry.framework` yok. **Açık:** upload, TestFlight,
simülatör ve cihaz denemesi yok; App Store Connect gizlilik etiketleri
GoogleSignIn beyanına göre gözden geçirilmedi; Sentry DSN bu derlemede yok.

**2026-12-03 — Tekrar kartı pilotu:** Dört haftalık olay günlüğü, ayrı
onaylı JSON ve oturumlar arası yerel dosya adaptörü kodda. Uygulama
bağlantısı (izin ve silme dahil), yedekleme dışı cihaz dizini ve en az 8
izinli katılımcıyla dört haftalık gözlem açık.

**2026-12-03 — Aralık pilotu yerel karşılaştırma:** Aynı cihaz koduyla
en az 24 saat arayla yapılan iki denemenin alt/üst sınır ve genişlik
farkları raporlanır. `match-1` puanları ayrı karşılaştırılır. İzinli
fiziksel tekrarlar ve eğitimci ölçümleri henüz yok.

**2026-12-02 — Alkış yanlış tetikleme günlüğü:** Konuşma, öksürük, masa
vuruşu ve ayak sesi ayrı raporlanır. Bir kontrol olayı birden çok onset
üretse de oran payına bir kez girer; eksik gözlem sıfır sayılmaz.
Bu yerel günlük analizi gerçek cihaz testi değildir.

**2026-12-02 — Alkış pilotu yerel analiz:** Pilot deneme günlüğü artık
çevrimdışı raporlanabiliyor. Yönergeli yanlış ritimlerin kural kabul oranı
ve normal denemelerin tempo sapması ayrı. Gerçek alkış ve yanlış
tetikleme ölçümü yapılmadı.

**2026-12-03 — Paket dalı `uygulama-paketi-orbs`'a birleşti (1.0.46+46):**
Kullanıcı "birleştir" dedi. `claude/music-intro-package-64268f` (`2f99f8d`:
Müziğe Başlangıç, mod anahtarı Ayarlar'da, Sentry stub'ını derlemeden çıkarma)
Google ile giriş penceresiyle aynı dalda. Sentry için paket dalının çözümü
tutuldu; `minos 100.0` istisnası ve testi doğrulama betiğinden kalktı,
GoogleSignIn beyanı korundu. Kalite kapısı **2428 + 10 skip, 0 düşen**;
doğrulama betiği testi 18/18. **Açık:** birleşik kaynaktan iOS derlemesi/IPA
alınmadı (iki Sentry/Google beyanı gerçek pakette birlikte doğrulanmadı),
simülatör ve cihaz denemesi yok. Paket klasöründeki commit'siz 9 dosya
birleşmeye girmedi. Push yok.

**2026-12-02 — LOGIN-05 Google girişi koro hesabından ayrıldı:** Kullanıcı
kararı: Vocalart'ın Google girişi koro hesabıyla ilişkili olmamalı, geliştirici
hesabına (mennansevim@gmail.com) bağlı olmalı. Bu hesapta yeni Google Cloud
projesi `vocalart` açıldı; giriş ekranı “Vocalart”, ana sayfa vocalart.app,
gizlilik vocalart.app/privacy.html, yetkili alan vocalart.app, üretimde.
İstemciler: web `225197160538-4i2r…` (Supabase dönüşü), iOS `…-2bn8…`,
Android debug `…-om17…` (debug SHA-1). Supabase Google: Client IDs = yeni
web + iOS, yeni web sırrını kullanıcı girdi; `authorize?provider=google` yeni
istemciye yönleniyor. Kod (`GoogleClients`) ve Info.plist şeması yeni iOS
istemcisinde. Simülatörde uçtan uca geçti (“Vocalart uygulamasında oturum
açın”, son giriş 16:33). Kalite kapısı geçti. Koro Drive bağlantısı koro
hesabının `Vocalart Supabase` istemcisinde kaldı (dokunulmadı). Koro projesindeki artık kullanılmayan `Vocalart iOS`
istemcisi kullanıcı onayıyla silindi (30 gün geri alınabilir); orada yalnız
Drive'ın `Vocalart Supabase` istemcisi kaldı. Yeni web istemcisindeki görülmemiş ilk sır
(`****X6b_`) kapatılıp silindi; yalnız Supabase'deki `****y3qW` kaldı.
Tarayıcı yedeği yeni sırla simülatörde geçti (iOS istemcisi boş derleme →
Safari → hesap seçimi → uygulamaya dönüş → kurulum). **Açık:** Android
emülatör denemesi; yayın ve Play
SHA-1'leri için Android istemcileri.

**2026-12-02 — LOGIN-04 Android uygulama içi Google (kod, denenmedi):**
Android de artık önce Google'ın uygulama içi penceresini (Credential Manager,
`serverClientId` = web istemcisi) dener; başlatamazsa tarayıcı yedeğine düşer.
Bunun çalışması için koro hesabının Google projesinde paket
`com.mennansevim.vocalart` + imza SHA-1'iyle Android istemcisi gerekir. Şu an
yalnız bu Mac'in debug anahtarı var (SHA-1 `27:A9:54:2D:DA:75:99:DD:12:3C:C9:E0:
B1:19:01:33:AF:77:2D:94`); `android/key.properties` yok, Play imzası yok.
Android istemcisi henüz açılmadı (tarayıcı panelinde Google oturumu kapanmıştı)
ve kullanıcı isteğiyle emülatör denemesi sonraya kaldı. Kalite kapısı geçti.
**Açık:** debug + yükleme + Play SHA-1'leri için Android istemcileri,
istemcisiz durumda tarayıcı yedeğinin gerçekten devreye girdiğinin cihazda
doğrulanması, emülatör/cihaz denemesi.

**2026-12-02 — LOGIN-03 uygulama içi Google girişi (iOS):** Rotori deseni:
`google_sign_in` 7.2 ile Google'ın kendi penceresi uygulamanın içinde açılır,
ID token ham nonce ile `signInWithIdToken`'a gider (Google'a SHA-256 özeti).
Pencere açılamazsa tarayıcı + dönüş bağlantısı yedek; kapatmak sessizdir.
Koro hesabının Google Cloud projesinde `Vocalart iOS` istemcisi
(`com.mennansevim.vocalart`, ekip L3Z9U2B39K) açıldı, Supabase Google
Client IDs'e eklendi, Info.plist'e ters istemci şeması girdi. Simülatörde
uçtan uca geçti: pencere “to continue to Vocalart” diyor, giriş sonrası
kurulum ad adımı; sunucuda son giriş 15:44. **Açık:** Android (imza anahtarı
SHA-1'leriyle Android istemcisi gerekir; o zamana kadar tarayıcı), gerçek
iPhone denemesi, Apple girişinin Apple hesabı olan cihazda denenmesi.

**2026-12-02 — LOGIN-02 Google girişi (kod):** Welcome'daki Google düğmesi
sunucusu olan derlemede artık “yakında” demiyor; Apple/e-postayla aynı
`SignInScreen` kapısından geçer: önce doğum yılı (CONSENT-01), sonra KVKK açık
rızası, ardından Google sayfası sistem tarayıcısında açılır (PKCE,
`prompt=select_account`). Dönüş bağlantısı
`com.mennansevim.vocalart://login-callback` uygulamayı açar, supabase_flutter
oturumu tamamlar, ekran yaş/veli adımına ya da kuruluma devam eder. iOS
`CFBundleURLTypes`, Android `VIEW/BROWSABLE` intent-filter eklendi, Flutter'ın
kendi deep link işleyicisi kapatıldı (app_links ile çakışmasın). Kalite kapısı:
format 0 değişiklik, analiz temiz, tüm testler geçti. Uzak yapılandırma
(kullanıcı onayıyla, 2026-12-02): Supabase Redirect URLs'e dönüş bağlantısı,
Google sağlayıcısı açık (koro hesabının `Vocalart Supabase` Web istemcisi;
sırrı kullanıcı girdi), Google istemcisine `…supabase.co/auth/v1/callback`
yönlendirmesi eklendi. `auth/v1/authorize?provider=google` artık 302 ile
accounts.google.com'a gidiyor. **Açık:** gerçek cihaz/simülatörde uçtan uca
giriş denenmedi; Google onay ekranı Drive uygulamasıyla aynı (“Vocalart”);
resmi Google “G” asset'i. Uzak Supabase'de kapalı bulunan Apple sağlayıcısı
da açıldı (Client IDs: `com.mennansevim.vocalart`; yalnız native ID token,
web OAuth sırrı yok — `authorize?provider=apple` bu yüzden “missing OAuth
secret” der, beklenen). Simülatörde Google uçtan uca geçti (tarayıcı → dönüş
bağlantısı → kurulum; sunucuda “email, google”). Apple: pencere açılıyor ama
simülatörde Apple hesabı olmadığı için tamamlanamadı; kapatınca genel hata
mesajı çıkıyor.

**2026-12-02 — BENCH-01 WAV'sız ön inceleme:** Pilot aracı
`--preflight` ile bildirilen holdout sınıf sayılarını, katılımcı grubu
sayısını ve eksik etiketleri WAV açmadan listeler. Bu envanter, kayıt
bütünlüğü veya pilot kabulü değildir.

**2026-12-02 — Sentry iOS 100 düzeltmesi + IPA 1.0.45+45:** Neden:
`sentry_flutter` SPM ile `Sentry-Static` (statik) bağlanıyor, ama Xcode
xcframework'ün `Sentry.framework` kabuğunu da gömüyordu (49 KB, yalnız
libSystem'e bağlı, kod yok; `MinimumOSVersion`/`minos` 100.0 — Sentry'nin
statik dağıtımının bilinçli işareti). Hiçbir ikili ona bağlanmıyor. Çözüm:
Runner'a "Drop Sentry Static Stub" derleme adımı (yalnız hiçbir ikili
`Sentry.framework/Sentry`'ye bağlanmıyorsa kabuğu siler). Sentry'nin beyanları
uygulama manifestine taşındı: Performance + OtherDiagnostic (bağlantısız) ve
UserDefaults CA92.1 / SystemBootTime 35F9.1; doğrulama betiği buna göre
güncellendi (17 test). **`verify_ios_ipa.py` geçti:** 1.0.45 (45), minimumOS
15.0, Apple Distribution L3Z9U2B39K; 43859960 byte, SHA-256 `b705676b…6d6f`.
Simülatör derlemesi kabuksuz açıldı. **Açık:** Sentry çökme raporlarının
gerçek cihazda gittiği doğrulanmadı (DSN tanımı bu derlemede yok); upload yok.

**2026-12-02 — IPA doğrulama betiği Sentry beyanına uyduruldu:** Kullanıcı
kararı ("Betiği beyana uydur"). `verify_ios_ipa.py`: uygulama manifesti
beklentisi = bağlantısız CrashData + mevcut 5 tür (sırası
`ios/Runner/PrivacyInfo.xcprivacy` ile aynı); yalnız
`Sentry.framework` manifesti CrashData/PerformanceData/OtherDiagnosticData
(bağlantısız) beyan edebilir ve tracking anahtarlarını atlayabilir (Apple'da
yok = takip yok). Diğer tüm eklentiler hâlâ veri toplamaz ve `NSPrivacyTracking
= false` beyan etmek zorunda. Betik testi 17/17. 1.0.44 IPA'sında gizlilik
kontrolleri geçti; **betik yine başarısız:** `Sentry.framework` `minos 100.0`
(Info.plist MinimumOSVersion 100.0) ile paketlenmiş, uygulama 15.0. 1.0.42
IPA'sında da aynı. App Store'da geçersiz paket olarak reddedilme riski var;
düzeltilmedi, kullanıcı kararı bekliyor.

**2026-12-02 — iOS IPA 1.0.44+44 (orbs + paket birleşik):** Kaynak `3323c05`
(orbs işleri + Müziğe Başlangıç + mod anahtarı Ayarlar'da). Derleme öncesi
tam kapı 2424 + 10 skip, 0 düşen. Tanımlar 1.0.42 `Generated.xcconfig`'inden
(beta, SUPABASE_URL + publishable key); geçici JSON silindi.
`build/ios/ipa/Vocalart.ipa` 43866921 byte, SHA-256 `8381ff46…51e8`; 1.0.44
(44), ekip L3Z9U2B39K, `codesign --verify --deep --strict` geçti.
**`verify_ios_ipa.py` başarısız:** "privacy manifest veri toplama beyanını
ihlal ediyor" — orbs `cf39ff8` uygulama `PrivacyInfo.xcprivacy`'ye Sentry için
çökme/performans verisi beyanı ekledi, betiğin `EXPECTED_COLLECTED_DATA` listesi
güncellenmedi. Beyan/betik uyumu kullanıcı kararı; değiştirilmedi. Upload,
TestFlight ve cihaz denemesi yok.

**2026-12-02 — Orbs + paket birleşmesi, mod anahtarı Ayarlar'da (1.0.44+44):**
Kullanıcı "birleştir" dedi. `uygulama-paketi-orbs` dalındaki commit'siz iş
(`e664d84`, kaynak/test/doküman; tasarım dışa aktarımları ve geçici klasörler
hariç) commit'lendi ve paket dalına birleştirildi (`214439f`). Orbs tasarımı
esas alındı (Bugün panosu, Egzersizler alanları/arama, ritim sahnesi, yeni
açılış, plan ekranında tek ana düğme); paket parçaları üstüne eklendi (Bugün
"Başla" + teklif kartı, Egzersizler paket kartı / serbest pratik / başlatma
kartı, ritimde tek desen + tempo sözcüğü). Ses eğitimi/Koro anahtarı ses
modunda üstte görünmez; Ayarlar → "Uygulama modu"nda (kullanıcı isteği). Koro
modunda üst çubuk kalır (koro seçici ve dönüş). Plan ekranında ders nefesten
önce yazılır. Tam kapı **2424 + 10 skip, 0 düşen** (birleşme sonrası).
Simülatörde kurulum → Bugün → Ayarlar → Koro geçişi görüldü. **Açık:**
eski açılış kartı düzeltmesi orbs'un yeni açılışıyla düştü (yeni açılış büyük
yazıda kontrol edilmedi); cihaz/sessiz mod/VoiceOver kontrolü yok.

**2026-12-02 — iOS IPA 1.0.43+43 (paket dalı):** Kullanıcı "ipa" dedi ve
kaynak olarak bu dalı seçti. `pubspec.yaml` 1.0.34+34 → 1.0.43+43 (ana
checkout'taki `uygulama-paketi-orbs` 1.0.42+42'de). Kaynak `54d00b8` +
commit'siz PKG-01…01d; `uygulama-paketi-orbs`'taki 12 commit ve oradaki
commit'siz işler (DESIGN-46/47 vb.) bu IPA'da **yok**. Tanımlar 1.0.42
derlemesinin `Generated.xcconfig`'inden (kanal beta, SUPABASE_URL +
publishable key); geçici JSON silindi. `flutter build ipa --release` exit 0;
`build/ios/ipa/Vocalart.ipa` 42371039 byte, SHA-256 `5a1acbd0…05ef`;
`verify_ios_ipa.py` geçti (1.0.43 (43), Apple Distribution L3Z9U2B39K).
Derleme öncesi son tam kapı 2192 + 10 skip, 1 düşen (`online_choir_test`,
önceden var). Upload, TestFlight ve fiziksel cihaz denemesi yok. **Dikkat:**
ana checkout'tan alınacak bir sonraki IPA 1.0.44+44 olmalı.

**2026-12-02 — PKG-01d dinleme ekranı tasarımı:** Kullanıcı ekran
görüntüsüyle istedi. Soru ekranı ders sorularının diline taşındı: üstte soru
ve tek durum satırı (ne yapılacağı / Doğru! / Doğrusu: …), ortada derslerdeki
`ListenDisc` (dinlerken halka dolar, doğruda yeşil tik), başparmak bölgesinde
büyük cevap kartları (2 seçenek yan yana, 4 seçenek 2×2), aynı yükseklikte
"Sonraki" alanı (zıplama yok). Cevaptan sonra sesin şekli noktalarla çizilir
(inen/çıkan/tepe/çukur) ve diske dokunmak sayılmadan tekrar çalar. Örnekler
diskin altında küçük çipler; ses ipucu ilk durum satırında; taslak dipnotu
altta. Ölçüm, sonuç ve kayıt değişmedi. 43 paket testi; tam kapı 2192 + 10
skip, 1 düşen (aynı `online_choir_test`). Simülatörde görüldü.

**2026-12-02 — PKG-01c erişilebilirlik (P2):** Büyük yazıda (a11y XL)
Bugün'ün ana düğmesi adım listesinin üstüne alınır ve kat altına düşmez; adım
açıklamaları kesilmek yerine 3 satıra kadar sarar; sekme başlığı tek satırda
sığdırılır ("Egzersizle / r" bölünmesi yok); açılıştaki bilgi kartı yazısı 1.3x
ile sınırlanır (logonun üstüne binmiyordu). Dinleme ekranında ilk dinlemeden
önce "Sesin açık olsun; mümkünse kulaklık tak." ipucu; "Taslak içerik" etiketi
dipnota indi (dürüstlük korunur); cevap ve örnek ikonları yazıyla büyür.
2 yeni test (43 paket testi); tam kapı **2192 + 10 skip, 1 düşen** (aynı
`online_choir_test`). Simülatörde a11y XL ile Bugün, Egzersizler ve dinleme
ekranı görüldü. **Açık:** iOS sessiz modunda sesin çalıp çalmadığı gerçek
cihazda doğrulanmadı (ipucu yalnız hatırlatır); VoiceOver turu yapılmadı.

**2026-12-02 — PKG-01b UX benchmark düzeltmeleri (P0 + P1):** Üç persona
(yeni başlayan çocuk/yetişkin, deneyimli müzisyen, büyük yazılı yaşlı kullanıcı)
simülatörde denendi; kullanıcı P0+P1'i onayladı. Yön sorusu "İnceldi /
Kalınlaştı" (günlük dilde "yükseldi" = sesi açıldı karışıklığı); her pratik
turunun başında puanlanmayan "Önce örnekleri dinle" paneli (kontrolde yok);
cevaptan sonra "Bir daha dinle" (sayılmaz, sonuçta yok). **Kural değişikliği
(kullanıcı kararı):** pratik adımı yalnız kendi ölçütünü karşılayan bir turla
geçilir (dinleme ≥7/8, ritim `isClean`); altında kalan tur denendi olarak
yazılır, günün dersini tikler, ama sıradaki adım aynı kalır ve sonuçta ana
eylem "Bir tur daha". Başlatma kartı yalnız "Biraz biliyorum/Tecrübeliyim"
demeyenlere görünür, onay ister ve bilinçli seçimde paket her gün Bugün'ün
dersi olur ("Paketi bırak" geri alır). Plan ekranında tek ana düğme: paket →
ilk çalışma, bilen → seviye testi, ses/koro → ses aralığı, diğerleri → ilk
ders. Yeni başlayan, kulak ve paket günlerinde ders nefesten önce gelir. Ritim
ekranında tek desende seviye etiketi/seçici yok; BPM yerine "yavaş/orta/hızlı
tempo". 41 paket testi; tam kapı **2190 + 10 skip, 1 düşen** (aynı
`online_choir_test`, temiz HEAD'de de düşüyor). Simülatörde örnek paneli ve
yeni etiketler görüldü. **Açık:** P2 (büyük yazıda Bugün düğmesinin kat altına
düşmesi, "Egzersizle-r" bölünmesi, ses kapalı ipucu, "Taslak" etiketinin
dipnota taşınması); gerçek cihazda ses/dokunma; ritim ölçütü yeni başlayan
için katı olabilir, cihazda gözlenmeli.

**2026-12-02 — PKG-01 seviyeli paketler: "Müziğe Başlangıç" iki seviye
(Model 1):** Kullanıcı Model 1'i seçti: önce tek beceri, sonra karışık, en
sonda kontrol. Paket ücretsiz; Premium yetkisi seviye açılışından ayrı.
Paket ilerlemesi `TrainerStore`'da kendi defterinde (`packages`, `package`
anahtarları) tutulur; `nodes`/`completeNode`, XP ve toplam doğru sayısı
paket başarısına dönüşmez. Bugün'deki ders adımı (beginner günü) ve
Egzersizler kartı aynı `PackageCursor`'dan okur. Seviye 1: iki sesin yönü
(PERC-01 200 ve 100 cent), dört eşit vuruş, sekizlik çifti, 6 vuruşluk
ritim; kontrol = 100 cent yön + sekizlik çifti ritmi. Seviye 2: 3 notalık
kontur (yeni, taslak), 7 vuruş, 4 notalık kontur (yeni, taslak), 8 vuruş,
9 vuruş; kontrol = 4 notalık kontur + 8 vuruş. Geçiş: kontrolün iki bölümü
de aynı akışta geçerli bir turla bitmeli ve her biri mevcut ölçütünü
karşılamalı (dinleme ≥7/8, ritim `RhythmNextStepPolicy.isClean`). Erken
geçiş yapılmayan çalışmaları işaretlemez; başarısız kontrol ilgili tekrarı
önerir; yarıda kalan kontrol hiçbir şey yazmaz. Ayarlanabilir geçme
yüzdesi ve ritim merdiveni seviyesi kullanılmaz/değişmez. Yerleştirme
sonrası paket gününde paket adımı açılır; tikli Bugün satırı "Bugünkü paket
çalışması tamam · Sıradaki: …" der; içe aktarılan eski sonuçlar günü
tiklemez. 36 yeni test; tam kapı **2185 + 10 skip, 1 düşen** (`online_choir_test` davet QR testi,
temiz HEAD'de de düşüyor; bu değişiklikle ilgisiz). Format ve analyze
temiz. iPhone 17 Pro simülatöründe (iOS 26.5) yeni kurulumla denendi:
kurulum → nefes → "İki sesin yönünü bul" turu (ses çalıyor, cevap dinledikten
sonra açılıyor, 8 soru, sonuç) → Bugün satırı tikli + "Sıradaki: Daha yakın
iki ses" → Egzersizler aynı adım → seviye listesi → ritim adımı tek desen
→ kontrol tanıtımı → ilk bölümden çıkış "ne başarı ne başarısızlık". Bulunan
üç küçük sorun düzeltildi: Türkçe büyük harf ("SESİN"), plan özetindeki
"Nota Eğitimi" → paket adı ve ana düğme "İlk çalışmaya başla", beginner hedef
açıklaması. **Açık:** gerçek cihazda ses/dokunma doğrulaması yok (ritim turu
simülatörde oynanmadı); kontur içeriği ve
seviye sırası eğitimci onaysız; Model 1'deki "karışık" adım için oynanabilir
karışık egzersiz olmadığından beşinci adımlar tek beceri; koro/sınav
öğrencisi paketi seçerse Bugün'deki ders adımı yine kendi rotasından gelir;
Bugün'deki "Kaldığın yerden" kartı hâlâ beceri yolu dersini gösterebilir;
beginner hedefinde "Biraz biliyorum/Tecrübeliyim" yerleştirmesi nota yolunu
doldurmaya devam eder (paketi açmaz); kontrol ritim bölümü tek temiz deneme
ister (ustalık serisi 2 değil).
**2026-12-02 — BENCH-01 etiket uyumu:** Cohen κ ayrı ayrı insan
holdout ve geliştirme kayıtları için raporlanıyor. Birincil ikilisi
belirtilmeyen üç veya daha çok etiketli kayıtlar uyum hesabına alınmıyor;
dışlanan sayı görünür. Gerçek etiketler ve onaylı kabul eşiği bekliyor.

**2026-12-02 — BENCH-01 perde hedefi ön kontrolü:** Perde etiketli insan
holdout kayıtlarında tek bir istenen nota zorunlu. Eksik veya çoklu hedef
analizden önce reddedilir; hedef gerektirmeyen sessizlik raporlanabilir.
İzinli ve bağımsız etiketlenmiş gerçek kayıtlar bekliyor.

**2026-12-01 — BENCH-01 etiket kontrolü:** Ayrılmış insan kayıtlarının
her birinde en az iki ayrı etiket beyanı olmadan perde pilotu geçti/kaldı
kararı vermiyor. İki veya daha fazla etiket oybirliğiyle aynıysa nihai
etiket bununla çelişemez. Gerçek eğitimci etiketlemesi ve izinli kayıtlar
bekliyor; araç beyanı denetler, doğruluğunu doğrulamaz.

**2026-12-01 — Tek ses ekranı sadeleşti (kullanıcı isteği):** Eski "Tek
ses: dinle ve söyle" ekranı (eski Resonia teması, sabit Do4, ham "1210 sent
pes") Vocalart'ta artık açılmıyor. Kütüphanedeki "Dinle ve söyle" lab
girdisi kalktı; aynı iş ses dersinin "Söyle" adımında tasarım diliyle
yapılıyor. Deneme sınavının "Tek ses" istasyonu yeni
`SingNoteStationScreen`: ders kartı (`PitchSingCard`), piyano tınısı, ölçülen
aralığa göre oktav taşıma, yanlış oktav "hedef perde değil" diye yazılır.
Puan/doğru-yanlış yine kapalı. Yalnız widget testi var; gerçek cihaz ve
mikrofonla deneme bekliyor. Eski ekran yalnız eski `ResoniaApp` için kaldı.

**2026-12-01 — Hatırlatıcı iOS düzeltmesi:** iOS'ta "Hatırlat" her zaman
"Hatırlatıcı şu an ayarlanamadı." veriyordu: bildirim eklentisi izin
istenmeden yapılan kurulumda `false` döndürüyor, uygulama bunu "kullanılamaz"
sayıyordu. Artık kurulum hazır sayılıyor, izin dokununca soruluyor. Birim
testi var; gerçek cihazda izin diyaloğu ve bildirimin gelmesi bekliyor.

**2026-12-01 — DESIGN-47 yumuşak cam deneme (kullanıcı isteği):** Bir
referans ekrandan (mor AI asistanı) yalnız kalıplar alındı, mavi palet ve Tek
Anlam korundu. Alt menü: seçili sekme etiketli hap, diğerleri yuvarlak düğme;
ses modunda yanında cam orb (`nav_orb`, "Hemen çalış": bugünün sıradaki
adımı, gün bittiyse Egzersizler). Bugün: iki tonlu başlık, açık cam gradyanlı
"Sıradaki" kartı (zaman hapı, adım noktaları, Başlat + "Planı gör"), Seri yay
göstergeli kutucuk (7 gün = dolu halka, seri yoksa boş) ve Egzersiz seç
kutucuğu. Bugün ve Gelişim arkasında yumuşak köşe ışığı (`SoftHaze`);
Egzersizler'de erişilebilirlik kontrast denetimini bozduğu için yok. Ölçüm,
puan, metin anahtarları değişmedi. Deneme: kullanıcı onayı, gerçek cihaz
görünümü ve koro modu (orb yok) incelemesi bekliyor.

**2026-11-30 — BENCH-01 ölçüt izlenebilirliği:** Perde pilotu aracı
`frozen: true` dosyalarında tarih ve onaylayan beyanını, tekil ölçüt
kimliklerini ve bilinen metrikleri zorunlu tutuyor. Rapor, değerlendirilen
dosyanın SHA-256 özetini ve beyan tarihini gösterir. Özet imza değildir;
kullanıcı/eğitimci onayı ve gerçek izinli pilot verisi bekliyor.

**2026-11-30 — ENVATO-ADAPT-01 sade Bugün/Egzersizler:** Envato
"Language Learning" kitinin düzeni uyarlandı. Bugün: tek maskotlu
"Sıradaki" kartı, yan yana adım kutuları, Seri/Hızlı pratik; plan tek
takvim düğmesinde; plan sayfası ENVATO-ADAPT-02 ile kartsız, zaman çizgili ve minimal. Egzersizler: arama, 4 alan yuvarlağı, alan içinde Ders
yolları → Alıştırmalar → Laboratuvar. Tekrar eden "kaldığın yer", hızlı
egzersiz kartları ve fazladan plan bağlantıları kalktı. Ölçüm/rota mantığı
aynı. Tam kalite: **2371 geçti, 9 atlandı; format/analiz temiz**.
Render: `design-exports/envato-uyarlama-2026-11-30/flutter/`. Cihaz,
ekran okuyucu ve kullanıcı denemesi bekliyor.

**2026-11-30 — MOBILE-IA-01 mobil ilk dilim:** Bugün sıradaki çalışmaya,
Egzersizler katalogdan seçime odaklandı. Ortak kompakt mavi başlık ve saran
ikincil bağlantılar; plan, seans, hızlı yollar ve rutin ayrı detay ekranında.
Üç sekme, maskot tercihi, ölçüm/kayıt/izin ve kapalı içerik kapıları korundu.
320/390 genişlik ve 1×/2× yazı render/kaydırma kontrolleri ile boş geçmiş ve
bitmiş hazırlık günü geçişleri geçti. Önce/sonra:
`design-exports/mobile-hierarchy-2026-11-30/`. Son tam kalite kapısı:
**2372 geçti, 9 atlandı; 671 dosya format temiz, analiz temiz**.
Fiziksel cihaz/VoiceOver/TalkBack/kullanıcı pilotu yapılmadı.

**2026-11-30 — BENCH-01 asgari holdout kapısı:** Perde pilotu raporu,
100 etiketli insan holdout kaydından az varsa dondurulmuş ölçütlerle bile
PASS/FAIL vermiyor. Tanısal oranlar ve katılımcı grubu sayısı görüntülenir.
Gerçek, izinli ve eğitimci etiketli kayıt paketi ile ölçüt onayı bekliyor.

**2026-11-30 — CAL-03b yerel JSON raporu:** Harici düzeneğin gözlem
dosyasını çevrimdışı doğrulayıp ham olayları içermeyen tanı özeti üreten
komut eklendi. Kesinti, bağlam değişimi ve planlanan zaman damgası tanı
üretmez. Fiziksel cihaz/düzenek ve saat eşleme doğrulaması açık; ritim
düzeltmesi kapalı.

**2026-11-30 — CAL-03b tanısal tekrar karşılaştırması:** Ayrı kimlikli,
ardışık iki kapatılmış seri aynı yöntem, kaynak, ses yolu sınıfı ve
örnekleme hızındaysa sonuçları yan yana tutuluyor. İki seri de kararlıysa
medyan farkı veriliyor; denemeler birleştirilmiyor. Fark, güven aralığı
veya düzeltme değildir. Fiziksel bağımsızlık ve ölçüm belirsizliği açık.

**2026-11-29 — CAL-03b yerel gözlem oturumu:** Harici düzeneğin eşlediği
gecikme gözlemleri ölçüm kimliği, ortak saat, ses yolu ve örnekleme hızına
bağlanıyor. Kesinti, bağlam değişimi veya bozuk olay tüm seriyi iptal ediyor.
Loopback ile dokunma ayrık; öğrenci yanıtı kaydırılmıyor. 35 sentetik/yerel
test geçti. Fiziksel düzenek, saat bağlama, bağımsız tekrar ve belirsizlik
doğrulaması bekliyor.

**2026-11-29 — SESSION-01 ders ses kesintisi:** Ses yolu/odak kesintisi
tekrar dinlemeyi durduruyor, bellekteki kaydı kaldırıyor ve oynatıcı
temizliğini bekleyen yeni denemeyi geçersiz kılıyor. Bitmiş tanı yeniden
puanlanmıyor. 57 hedefli test geçti; format ve statik analiz temiz.
Fiziksel oynatıcı ve mikrofon doğrulaması açık.

**2026-11-28 — RANGE-MARKER Ses aralığı testinde canlı nokta:** Sesli
söylerken birkaç perdesiz kare (nefes, ünsüz, titreşim) noktayı
söndürüyordu. Artık 120 ms'den eski tahminde nokta son yerinde soluk
kalıyor (350 ms'ye kadar), takip 450 ms'lik sessizlikte sıfırlanıyor.
Yalnız görüntü; çekim kararı, puan ve tolerans değişmedi. Tam kontrol:
**2341 geçti, 9 atlandı**. Fiziksel cihazda/mikrofonda denenmedi.

**2026-11-28 — SESSION-01 ders içi tekrar dinleme:** Yerel kaydı dinleme,
referans hazırlığı ve oynatıcı temizliği aynı sırada. Oynatıcı hazırlanırken
iptal edilen tur sonradan mikrofonu açmıyor; iptal veya kayıt okumasındaki
kesinti tekrar dinlenebilir bir kayıt bırakmıyor. 55 hedefli test geçti; tam
kontrolde **2338 geçti, 9 atlandı**, format ve statik analiz temiz. Fiziksel
ses yolu ve mikrofon kabulü açık.

**2026-11-28 — DESIGN-46 Ders sonu kartı:** Lacivert çerçevede beyaz sonuç
kartı; maskot, hüküm, "doğru / 2. denemede / yanlış" kutuları ve "Hatalara
bak". "2. denemede" yalnız görüntü (`AnswerRecord.recovered`); puan ilk
denemede kalır. Tasarım dili turu: durum kartı gölgesiz, yanlış mercan,
dokunulan sonraki adım `DeckCard`. "Yakın" kategorisi rubrik kararı bekler.
Simülatör/cihaz ve koyu tema görsel kontrolü yok.

**2026-11-28 — DESIGN-EX10b Bugün ekranı:** Egzersizler diliyle: mavi sahne
(mod çubuğu dahil), beyaz plan kartı, liste satırı ve renkli kareler.
Günlük hedef/hatırlatma kartları da çerçevesiz. Simülatörde görüldü.
Tam kapı geçti.

**2026-11-28 — DESIGN-EX10 Egzersizler 10 tasarım:** Envato kitlerinden
10 özgün Egzersizler düzeni, ortak gerçek katalog üzerinde
(`koro/exercise_designs/`, giriş `lib/exercise_gallery.dart`). PNG'ler ve
karşılaştırma `design-exports/egzersizler-10-2026-11-28/`. Üretim sekmesi
değişti: kullanıcı 08 başlığı + 07 alt kısmını seçti, Egzersizler sekmesi
bu düzende (`koro/exercise_tab_parts.dart`). Tam kapı: 2331 geçti, 9
atlandı. Simülatörde görüldü; fiziksel cihazda görülmedi.

**2026-11-28 — DESIGN-45 saat ekranı kalıpları:** X'teki iki paylaşımdan
yalnız kalıplar mavi palete uyarlandı: nokta halkalı dinleme
(`OrbStyle.dots`, şarkı kartı + ses aralığı testi), seri hero'sunda büyük
sayı + 28 günlük nokta matrisi, Bugün planında tamamlanan adımın noktalara
dağılması. Tam kod kapısı: 2336 geçti, 9 atlandı. Görsel kanıt test
render'ı; simülatör/fiziksel cihazda görülmedi. Sesli okuma ilerlemesi ve
genel `StatTile` büyük sayı düzeni uygulanmadı.

**2026-11-28 — Alkış animasyon vitrini:** `lib/clap_gallery.dart`, mevcut
10 `ClapStyle` çizimini aynı vuruşla karşılaştıran bağımsız Flutter girişi.
60–160 BPM, oynat/durdur, tek alkış ve büyük seçili önizleme; ses/mikrofon
yok. İki widget testi geçti (ortak cue, durdurma, seçim, 320 px/2× yazı,
azaltılmış hareket). Format ve hedefli analiz temiz. Tam kalite sonucu
IMPLEMENTATION_LOG kaydına işlenecek; fiziksel cihaz testi yapılmadı.

**2026-11-28 — DESIGN-44 zaman sekmeli plan (U1):** Bugün ekranında plan
kartının üstünde Bugün / Yarın / Bu hafta sekmesi. Yarın ve hafta 7 günlük
taslaktan, "taslak" etiketiyle. Simülatörde üç sekme görüldü. Diğer UX
örnekleri (U2–U6) uygulanmadı. Tam kod kapısı: 2289 geçti, 8 atlandı. Açık iş: `range_ladder_test` yük altında
kararsız (tam koşuda ara ara düşüyor, tek başına geçiyor).

**2026-11-28 — DESIGN-43 alkışta maskot yok:** Alkışla ekranında referansı
artık eller alkışlıyor; kuş efekti kaldırıldı. Tech Education kitinden 6 UX
kalıbı tuvalde örneklendi (koda uygulanmadı, seçim bekliyor). DESIGN-42 tam
kapısı: 2286 geçti, 8 atlandı.

**2026-11-28 — DESIGN-42 ritim ve alkış ekranları:** Tuvaldeki "Ritim &
Alkış" sayfası (R01–R11) onaylandı ve düzen olarak uygulandı. Mantık,
ölçüm, eşikler ve metinler değişmedi.
- Alkışla: adım hap'ları sahnenin üstünde; eller pastel gök sahnede (sabit
  yükseklik); ritim adı/BPM ve vuruşlar beyaz ray kartında; sonuç sayıları
  nötr kutucuklarda; hazır adımında mikrofon cümlesi.
- Ritim diktesi: soru başlığı, harf rozetli seçenekler; cevap kenar ve
  rozetle.
- Ritim tekrarı: vuruş alanı yuvarlak lila disk.
- Egzersizler pratik kutucukları pastel deste tonlarında.

Simülatörde görüldü: Egzersizler > Ritim, alkış hazır, dikte (cevaplı),
ritim tekrarı (pasif/aktif). Görülmedi: alkışta dinle/say/sıra sende/sonuç
(simülatörde "Dinle ve başla" ilerlemedi; mikrofon/ses kurulumu), mikrofon
reddi, koyu mod. "Farkı dinle" kartı ve yeni ipucu metinleri yapılmadı.

**2026-11-28 — SESSION-01 yerel ses sıralaması:** Tek ses koordinatörü
kayıt başlatma, durdurma/okuma, silme ve kapanışı sıraya alıyor. İptal,
bekleyen komuttan sonra temizliği yapıyor; eski PCM analize girmiyor.
İptal temizliği sırasında yeni deneme açılmıyor. Puan ve ölçüm eşikleri
değişmedi. Format ve statik analiz temiz; 70 hedefli test geçti,
tam koşuda **2286 geçti, 8 atlandı**. Cihazda mikrofon, ses yolu ve
gecikme doğrulaması açık.

**2026-11-28 — DESIGN-41 karma sentez (Bugün, alt menü, Gelişim):**
Beş UI kitinden yapılan 10 tasarımlık karma tuvalden "ortak sentez" seçildi.
Mavi palet korundu; kitlerden yalnız bileşen dili alındı:
- Hızlı egzersiz kartları ve seri/hafta kutuları pastel deste tonlarında
  (`TC.deckTints`); ikonlar beyaz diskte.
- Alt menü yüzen beyaz hap oldu.
- Maskot Bugün selamının yanında 44 pt avatar; hero'daki ikinci kuş kalktı.
- Son 7 gün grafiğinde çubuklar soluk rayda, bugünün sayısı hapta.

Format ve analiz temiz, **2282 geçti, 8 atlandı**. Çalar düzeni (04), koro,
quiz, ders detayı ve giriş ekranlarına uygulanmadı. Cihazda ve ekran
turunda görülmedi; koyu mod tonları yalnız kodda.

**2026-11-28 — UX-MOTION-03 / UX-PRESS-01 hareket token'ları ve Pressable:**
İki ayrı süre seti (`ResoniaMotion`, `Motion`) tek `ResoniaMotion`'da
birleşti; sık görülen geçişler 300 ms altına indi (giriş 240, adım 260,
basma 120 ms), `PopIn` artık 0.9'dan yay eğrisiyle geliyor. Dört ayrı
basma kopyası (`BigButton`, `DeckCard`, `ChunkyButton`, yol düğümü) ortak
`Pressable` kullanıyor: yalnız transform, düzen kaymaz, haptik ayara bağlı.
Tüm `tapHaptic` çağrıları (19) de artık haptik ayarına uyuyor. 30 UI
geçiş süresi de token'a taşındı; kalan elle yazılmış süreler bilerek
bırakılan zamanlayıcı, ritim/ses, döngü ve orkestra süreleri.
Reduced-motion 19 yerde tek `ResoniaMotion.reduced` yolundan okunuyor. Format ve analiz temiz, **2282 geçti, 8 atlandı**. Cihazda hissedilmedi.

**2026-11-27 — DESIGN-40 alkış/ritim hareketi ve öğrenim ekranları:**
Kare kare çekimle bulunan alkış hataları düzeltildi.
- Eller her adımda aynı boyutta kalıyor; önceden senin sırada %40 küçülüyordu.
- Ses halkaları sahneye kırpılıyor ve ellerin arkasında açılıyor.
- Eller arasındaki boş halka kalktı.
- Aşama çiplerinin yazısı geçişte kaybolmuyor.
- Sayımda büyük rakam yerine "Hazır ol" yazıyor; rakamı yalnız pipler gösteriyor.
- Başarıda rozet yerine eller üç kez alkışlıyor ve konfeti sahnede kalıyor.
- Vuruş noktası vurulunca büyüyüp oturuyor; eşleşme çizgileri sırayla çiziliyor.
- Azaltılmış harekette tüm bunlar anında görünür.

Öğrenim ekranları da yenilendi.
- Beceri yolu kart yığını yerine tek ray üzerinde düğümler; yalnız sıradaki ders kart.
- Giriş slaytı ve `LessonHero` kartsız, açık düzende.
- Üst karttaki etiket "BASAMAK n · x / y DERS" oldu.

Tam kod kapısı temiz: **2276 geçti, 8 atlandı**. 1,3× yazı turunda yeni
taşma yok; Gelişim radar etiketindeki 5 px taşma daha önceden vardı.
Cihazda görülmedi.

**2026-11-27 — DESIGN-39 metin temizliği:** Kullanıcı "çok fazla yazı var"
dedi. Bireysel ve Koro ekranlarında başlığı tekrar eden alt satırlar,
bölüm açıklamaları, kilitli ders alt yazıları, dipnotlar ve açıklama
taşıyan Ayarlar alt satırları kaldırıldı; açılış, ses aralığı girişi ve
seans sonu kısaldı. Ölçüm çipleri, "puan değil", gizlilik/mikrofon/oktav,
AI ve üyelik açıklamaları korunur (kural `DESIGN.md`). Format ve analiz
temiz; tam koşuda 2275 geçti, 8 atlandı, 1 kalıcı olmayan hata
(`range_ladder_test`, tek başına 14/14 geçiyor). Choir ekran turu
değişiklikten önce de hata veriyordu. Cihazda görülmedi.

**2026-11-27 — DESIGN-39b ikinci tur:** Egzersiz kartı alt yazıları tek
satırlık kısa bilgiye indi; "Önce sesi dinle" altındaki ikinci cümle,
alkış hazırlık ipucundaki "dört sayarım" kalktı. Koro menü satırlarının
açıklayıcı alt yazıları (sıralama, lig, festival, kaynaklar, kulak),
kaynak türü ipuçları ve kayıtlar dipnotu kalktı; "Tek telefon yeter" ve
"Eşlikle öğrenme" metinleri tek cümleye indi. Tam kod kapısı temiz:
**2276 geçti, 8 atlandı**. Cihazda görülmedi.

**2026-11-26 — CONS-02f çok sesli referans / sıralı yanıt analiz iptali:**
Kullanıcı iptali, ses yolu kesintisi ve oturum kapanışı, 2/3/4 ses
egzersizinin yerel analizini medya temizliğinin bitmesini beklemeden durdurur.
İptal edilen yanıt sonuç veya hata yayınlamaz; yeni deneme açık kullanıcı
eylemi ve yeniden kalibrasyon gerektirir. 47 hedefli test geçti; tam
kontrolde 2276 test geçti, 8 atlandı, format ve statik analiz temiz.
Fiziksel ses yolu, etiketli insan sesi, onaylı piyano seti ve eğitimci
kabulü açık.

**2026-11-26 — SESSION-01 tek ses analiz iptali:** İptal, ses yolu/odak
kesintisi ve ekran kapanışı artık yerel tek ses analiz işini durdurur.
Analiz aşamasına geçişte eşzamanlı iptal olursa worker hiç başlatılmaz.
Yeni deneme iptal edilmiş işi beklemez; geç sonuç/hata epoch kontrolünden
geçemez. 31 hedefli test ve tam kod kapısında **2272 geçti, 8 atlandı**;
format ve statik analiz temiz. Sonuç puansız; fiziksel cihaz, gerçek insan
sesi ve VAD kabulü açık.

**2026-11-25 — AUD-DEV-04 laboratuvar DSP iptali:** Kaydı silme,
route kesintisi ve laboratuvarı kapatma artık analiz isolate'ını sonlandırır.
Başlangıç sırasında iptal edilen iş DSP'ye girmeden kapanır; yeni analiz eski
işin sonucunu beklemez. Epoch koruması ve iptal desteklemeyen test adapter'larının
mevcut davranışı korunur. Hedefli 63 test; tam kod kapısında **2268 geçti,
8 atlandı**, format ve analiz temiz. Diğer oturumlarda hard cancel, fiziksel
cihaz ve gerçek ses kabulü açık.

**2026-11-25 — Koro davet regresyonu:** AUDIO-03c tam koşusunu durduran
QR testi, sabit tarihli sahte sunucu ile ekranın sistem saati arasındaki farktan
kaynaklanıyordu. Widget testi ve sahte sunucu artık aynı saati kullanıyor;
üretim varsayılanı sistem saati. Davet oluşturma, yenileme ve tam bitiş anında
süresi dolan davet yerine yeni kod ve QR gösterimi testli. İki düzeltmeyle
tam kod kapısı: **2264 geçti + 8 skip**; format ve analiz temiz. Canlı davet,
fiziksel QR tarama ve cihaz kabulü bu koşuda yapılmadı.

**2026-11-25 — AUDIO-03c başlangıç yarışı:** Worker hazır olmadan kapanış
artık el sıkışmasını bekleyen işi serbest bırakıp geç açılan isolate'ı
kapatıyor. Erken sıfırlama, bekleyen frame'i ve idle beklemesini temizliyor.
Kapanış ve sıfırlama regresyonları dahil 10 hedefli test geçti.

**2026-11-25 — AUDIO-03c canlı pitch worker kod alt kapısı:** Recorder PCM'i
üzerindeki canlı YIN analizi UI isolate'ından kalıcı `resonia-live-pitch`
worker isolate'ına taşındı. Kuyruk sınırsız büyümüyor: bir aktif iş ve yalnız
en yeni bekleyen frame tutuluyor; ara frame'ler yük altında birleştiriliyor.
Attempt epoch'i eski sonuçları reddediyor; `reset`/`close` ve erken kapanış
worker/callback sızıntısını kesiyor. Üç canlı gösterge kullanıcısı tracker'ı
lifecycle sonunda kapatıyor. Bu akış yalnız tanısal ekran göstergesi; skor,
XP, ustalık veya ilerleme üretmiyor. Hedefli **59 test** ve analiz geçti;
tam kalite koşusu format/analizi geçti, **2261 test + 8 skip** sonrasında bu
paketten bağımsız mevcut online koro QR beklentisinde 1 hata verdi (tek başına
da tekrarlandı). Fiziksel cihaz FPS/CPU/gecikme, gerçek mikrofon/insan sesi,
VAD ve akustik kabul açık.

**2026-11-24 — ICONS-TABLER-2:** Eski `features/` ekranlarındaki Material
ikonları da Tabler'a geçti. Artık `lib/` içinde tek ikon kaynağı `Ic`
(`lib/trainer/ui/app_icons.dart`). Dolu Material ikonlar Tabler'ın dolu
sürümlerine eşlendi. Kapı: **format/analiz temiz, 2261 test geçti + 8 skip**.
Eski ekranların görsel kontrolü, gerçek cihaz ve tasarım kabulü açık.

**2026-11-24 — PROGRESS-RADAR-2 Ses kasları yeniden tasarımı:** Radar
kartı köşeli elmastan dairesel ses halkaları üzerinde ayrı **kas liflerine**
geçti. Her lif kendi değeri kadar uzar; eksenleri birleştiren şekil yok,
merkezde sayı yok. En düşük lifin ucundan dış halkaya kesikli "büyüme payı"
ve halkada kısa mavi yay. Mercan (yalnız yanlış/mikrofon anlamı) kaldırıldı,
odak action blue. Açıklama kutucukları yerine başlık altında tek cümle;
gösterge notu yalnız gösterge varken. Tek ölçülen eksende "en çok" yerine
"Şimdilik yalnız … ölçüldü". Açık/koyu ve boş/tek/karma durumlar gerçek
fontla görüntülendi. Kapı: **format/analiz temiz, 2261 test geçti + 8
skip**. Gerçek cihaz ve tasarım kabulü açık.

**2026-11-24 — DESIGN-32d Tek ses bilgi ve kaynak güvenliği:** Deneysel tek
ses oturumunun uzun "Nasıl çalışır?" açılır alanı, egzersizlerin ortak bilgi
sayfası düzenine taşındı. Deneysel ve puansız durumları ana ekranda görünür;
yerel kayıt/silme, sentetik referans, puan/XP/ustalık üretmeme ve gerçek cihaz
kapıları bilgi sayfasında açıklanır. Bilgi düğmesi referans, bekleme,
kalibrasyon veya açık mikrofon sırasında kullanılırsa oturumu önce iptal edip
ses/kaydı kapatır; boşta bilgi açmak mikrofon veya sesi başlatmaz. Dar ekran ve
1,8× yazı regresyonu dahil hedefli 14 test geçti; tam kapı **641 dosya / 0
format değişikliği, analiz temiz, 2261 test geçti + 8 skip**. Fiziksel cihaz
izin/route/mikrofon, gerçek insan sesi benchmark'ı ve kullanıcı kabulü açık.

**2026-11-24 — PROGRESS-RADAR Ses kasları radarı:** Gelişim sekmesinin en
üstünde yeni kart (`lib/trainer/stats/skill_radar.dart`). ADR-047'nin dört
ekseni (Ses, Ritim, Kulak, Hafıza) bir elmas üzerinde; her düğümün merkeze
uzaklığı o eksenin kendi 0–1 değeri, merkezde ortalama değil en düşük
eksenin kendi değeri ve adı ("Odak: Ritim"). Kaynaklar karışmıyor: ölçülen
dolu, mikrofon göstergesi sarı halka, değeri olmayan eksen dış halkada gri
halka ("—"), sıfıra çekilmiyor. Ses yarım ses aralığı 0–1'e çevrilmedi
(ölçek kullanıcı kararı); düğümü dış halkada, kenarları kesikli. Giriş
animasyonu + 8 turluk sonlu süzülme; azaltılmış harekette durağan.
Kapı: format/analiz temiz, 2259 test (tek oynak hata
`synthetic_melody_backend_test`, tek başına 11/11 geçti). Gerçek cihaz,
koyu tema ekran görüntüsü ve tasarım kabulü açık.

**2026-11-24 — ICONS-TABLER:** Uygulamanın çizgi ikonları Lucide yerine
Tabler Icons (MIT, `flutter_tabler_icons` 1.43.0). Tüm ekranlar ortak `Ic`
adlarını kullandığı için yalnız `lib/trainer/ui/app_icons.dart` eşlemesi
değişti; Lucide paketi kaldırıldı. Çizgi kalınlığı Lucide 300'den biraz
daha kalın. Eski `features/` ekranlarındaki Material ikonları kapsam dışı.
Kapı: **format/analiz temiz, 2260 test geçti + 8 skip** (tek hata başka
çalışmanın silinen geçici test dosyası). Gerçek cihaz ve tasarım kabulü açık.

**2026-11-24 — DESIGN-38 Liderlik tablosu yeniden tasarımı:** Podyum
mor gradyan + somon şerit yerine uygulamanın kendi malzemesine geçti: açık
hero kartında beş portre çizgisi, basamaklar metal kapaklı fildişi piyano
tuşları; `#N` sıra şeridi beyaz kartta turuncu rakam + tek cümle; `SEN`
rozeti mürekkep rengi. Koyu temada TC token'larıyla çalışır. Ekranda büyük
harfli etiketler yerine cümle düzeninde başlıklar; uzun sıralama açıklaması
alttaki açılır "Sıralama nasıl belirlenir?" bölümüne taşındı (metin aynen).
Test satırlarına ortak perde ekseninde aralık çubuğu eklendi (rekor ucu altın
nokta); madalya çipi mercan yerine nötr (kart + çizgi). Sıralama, puan,
madalya mantığı ve test anahtarları değişmedi. Tam kapı: **format temiz,
analiz temiz, 2256 test geçti + 8 skip**; açık/koyu ekran görüntüsü yalnız
widget render'ı (gerçek fontlar). Gerçek cihaz, büyük yazı/ekran okuyucu ve
kullanıcı kabulü açık.

**2026-12-01 — DESIGN-47 Ses ısınması adım adım akış:** Tek sayfalık üç kart
listesi kaldırıldı. Yeni akış: giriş (kalıplar, hece, yaklaşık süre, mini nota
şekli, güvenlik notu, "Isınmaya başla") → her kalıp için tek odaklı adım
sayfası (büyük hece, rehber çalarken notası yanan nota çizgisi, tekrar
noktaları, ipucu; "Çal ve söyle" → bittiğinde "Tekrar çal" + "Sonraki adım",
"Bu adımı atla") → maskotlu sakin bitiş (kupa yok, ölçüm yok). Geri tuşu bir
adım geri gider. Kalıp sesleri, aralık yerleşimi, tekrar sayısı, mikrofon
kapalı ve taslak sınırları değişmedi. 25 ısınma testi geçti (akış ve nota
zamanlaması yeni); hedefli format/analiz temiz. Tam kalite koşusunda 2374 test
geçti, 1 test (`flutter_practice_reminder_platform_test` iOS initialize)
paket koşusunda düştü, tek başına geçiyor — bu değişiklikle ilgisiz, ayrıca
bakılmalı. Görsel kontrol yalnız widget render'ı; gerçek cihaz, büyük yazı,
ekran okuyucu, kullanıcı ve eğitimci kabulü açık.

**2026-11-24 — DESIGN-32c Ses ısınması ortak egzersiz düzeninde:** Ses
ısınması `ExerciseHeader` iskeletine geçti. Görünür üst çipler TASLAK/ölçüm
yok, mikrofon kapalı ve 3 kalıp sınırını taşır; üç kişiselleştirilmiş kalıp
tek kart düzeninde kalır. Uzun açıklamalar bilgi sayfasına taşındı; sayfa
açılırken rehber tonları durur ve modal arkasında çalmaz. Bilgi sayfası artık
kısa ekran/büyük yazıda kaydırılabilir. Kalıp sesleri, aralık yerleşimi ve
tekrar sayısı değişmedi. 23 ısınma testi ve ilgili egzersiz regresyonları
geçti; tam kapı: **638 dosya / 0 format değişikliği, analiz temiz, 2256 test
geçti + 8 skip**. Bu tam koşu RANGE-LEADER-PODIUM'un yarıda kalan kalite
kapısını da güncel kaynakta kapattı. Fiziksel cihazda ses/route, büyük yazı ve
ekran okuyucu turu, kullanıcı ve eğitimci kabulü açık.

**2026-11-24 — RANGE-LEADER-PODIUM:** Liderlikte ilk 3 artık podyum:
koyu mavi kartta gümüş · altın · bronz basamaklar (büyük rakam, metal kenar,
yükselme animasyonu; azaltılmış harekette yok), üstte avatar baş harfi, isim
ve puan hapı; altında taç; "SEN" rozeti ve turuncu "#N … sıradasın" şeridi
(yalnız görünen tabloda sıra, yüzdelik yok). Koro tablosunda gerçek
isimlerle (eşleşme sırası, tüm partiler); paylaşılmış koro yoksa liderlik
ekranında "ÖRNEK" etiketli 3 dummy (Elif 92, Deniz 85, Mert 78) — kullanıcı
kararı: kullanıcı bunlarla sıralanmaz, saklanmaz, gönderilmez. Referans:
kullanıcının paylaştığı leaderboard görseli (yüzdelik ifadesi alınmadı).
Hedefli 26 test geçti; iPhone 17 Pro simülatöründe örnek ve gerçek isimli
podyum görüldü. DESIGN-32c sonrasındaki güncel tam QC koşusu da **2256 + 8
skip** ile geçti.

**2026-11-24 — RANGE-LEADER ses aralığı liderlik tablosu ve madalyalar:**
Kullanıcı isteği: aralık testinde liderlik ekranı, en tiz ve en pes sese
madalya, ilk 3'e derece ödülü. Veri yeri kullanıcı kararı: **koro + cihaz**
(yeni yükleme/migration yok). Sıra yalnız RANGE-04 eşleşme puanı (K4);
genişlik ve nota sırası derece vermez, en tiz/en pes ayrı madalya. Girdiler
yalnız aynı oktavda tutturulan notalar (`ladder.bounds`) ve progress-eligible
mikrofon sonuçları; yanlış oktav/kaçan/ölçülmeyen deneme ve scripted/
doğrulanmamış koşu tabloya girmez. Podyum (altın/gümüş/bronz) en az 3 kayıt,
madalya en az 2 kayıt ister; eşitlikte herkes alır. Sonuç ekranında "Liderlik
· kendi testlerin" kartı + tam ekran tablo; koro tablosunda (paylaşılan
sonuçlar, karşılıklılık kuralı aynen) podyum madalyaları ve koro geneli en
tiz/en pes madalyası; paylaşım kartı yerimi ve madalyamı gösterir. Koro
podyumu ve koro nota madalyası iki yeni rozet (cihaz tablosu rozet vermez).
Kalite kapısı: `dart tool/quality_check.dart` geçti — format/analiz temiz,
**2256 test geçti + 8 skip** (ilk koşudaki 2 kırmızı `melody_session_test`
yük altında zamanlamaydı; tekrar koşuda ve tek başına geçti). Hedefli: liderlik 13, koro tablosu 13 (+3), rozet/skor/merdiven
testleri geçti. Simülatörde (iPhone 17 Pro) tohumlanmış veriyle görüldü: sonuç kartı,
paylaşım sonrası gümüş derece, koro tablosunda podyum ve koro madalyaları,
tam liderlik ekranı. Açık: gerçek mikrofonla koşu, koro ekranında gerçek çok kişili veri, kullanıcı kabulü.

**2026-11-24 — RANGE-INSIGHT ses aralığı sonucunda cesaretlendirici referans:**
Geçerli, öğrenci-mikrofon kaynaklı aralık sonucunda (mock/unverified'da yok)
yeni kart: olumlu başlık, “Yaklaşık X oktavlık bir sesin var”, mevcut kaynaklı
`rangeBandOf` bantlarına göre karşılaştırma (dar → tutturulan nota ile övgü;
12–18 eğitimsiz yetişkinlerin çoğuyla aynı seviye; 19–22 ortalamanın üzerinde;
≥23 şarkıcı ortalamasına ulaşıyor) ve “tahminen +N–M yarım ses / 8–12 hafta”
gelişim tahmini. Kullanıcı kararı: Türkiye/dünya yüzdeliği gösterilmez (gerçek
dağılım verisi yok); “altında” dili yok. Kısmen GROW-04a'yı geri açar (ana
kartta referans dili). Skor, tolerans, kayıt, paylaşım kartı değişmedi. Hedefli
17/17; tam kapı 2255 geçti + 8 skip, 1 ilgisiz yük-zamanlama hatası
(`melody_session_test`, tek başına 10/10 geçti). Gelişim aralıkları ürün
sezgisi, benchmark değil; gerçek cihaz/kullanıcı algısı görülmedi.

**2026-11-24 — PREP-BREATH-DOTS:** Nefes ekranına “Erken bitir” düğmesi
eklendi (adımı tamamlanmış sayar, derse geçişi açar). Nefes halkası giriş
ekranındaki gibi parlak noktalardan oluşan bir buluta çevrildi; ölçüm yok,
yalnız saate göre açılıp kapanır. Analiz temiz; 2251 test geçti + 8 skip, 3 hata ayrı süren ses aralığı işinde. Simülatör/cihazda
görülmedi; kullanıcı kabulü açık.

**2026-11-24 — DESIGN-32b Ezgi tekrarı ortak egzersiz düzeninde:** Ezgi
tekrarı da `ExerciseHeader` iskeletine geçti: seviye ilerlemesi ve görünür
TASLAK durumu üstte, ezgi/grafik/canlı aşama tek sahne kartında. Tek seferlik
“Biliyor muydun?” kutusu kaldırıldı; bilgi sayfası dinle→söyle sırasını,
mikrofonun yalnız cevapta açıldığını, eğitimci onayı bekleyen içeriği ve
sonucun genel puan/XP/ustalık üretmeyen cihaz-doğrulanmamış gösterge olduğunu
açıklar. Ses motoru, sıra hizalaması, tolerans, seviye ve sonuç yazımı
değişmedi. 11 ezgi hedefli testi ve tam kalite kapısı geçti: **629 dosya / 0
format değişikliği, analiz temiz, 2233 test geçti + 8 skip**. Fiziksel cihaz,
gerçek mikrofon doğruluğu, büyük yazı/ekran okuyucu turu, kullanıcı ve
eğitimci kabulü açık.

**2026-11-24 — PITCH-MPM-01 ses aralığı Agora web çekirdeğine taşındı:**
Kullanıcı tiz notada çizgi üstündeyken "fazla dalgalandı" reddi ve pes
notaların tutmaması bildirdi. Aralık testi artık Agora Voice web
(`agoravoiceweb/src/PitchTest/lib/pitchDetector.ts`) ile aynı yolu izliyor:
pitchy 4.1.0 McLeod (MPM) Dart portu (`mpm_pitch_detector.dart`, MIT atıf),
hedefe göre pencere (4 periyot) ve ±2 oktav bant, clarity ≥ 0.85, en az 3
net kare, medyan; dağılım yalnız rapor, red sebebi değil. Aralık testi
mikrofonunda yankı engelleme + gürültü bastırma açık, otomatik kazanç
kapalı (yalnız bu test; diğer ölçümler değişmedi). Karar toleransı
(100 cent / 60 puan) zaten web ile aynıydı, değişmedi. Web'den bilerek
alınmayan: yanlış oktav başarı sayılmaz (Resonia kuralı). Canlı çizgi hâlâ
YIN izleyicisi (yalnız gösterim). Kod: analiz temiz; 45 hedefli test geçti
(82–1046 Hz sentetik ses tonları, kısa oktav kayması kabul). Tam pakette tek
kırmızı test paralel liderlik oturumunun sonuç kartından (bu işle ilgisiz).
Açık: gerçek cihaz/mikrofon ve gerçek ses (pes/tiz) doğrulaması, iOS ses
işleme modunun piyano çalımına etkisi, kullanıcı kabulü.

**2026-11-24 — RANGE-MASCOT-OFF:** Ses aralığı ölçümü sırasında (piyano,
"Şimdi sen söyle", geri bildirim) sağ üstteki maskot kaldırıldı; nota
şeridinden dikkati dağıtıyordu. Giriş ve sonuç ekranındaki maskot duruyor.
Kalite kapısı: analiz temiz, 2234 test + 8 skip. Simülatörde görülmedi.

**2026-11-24 — ONBOARD-ARC-02 dakika seçiminde sol detay:** Kurulumun
dakika adımında çarkın solu boştu; artık seçilen süreye göre bir ad (Hızlı
ısınma … Tam antrenman), gerçek kurallardan günlük XP hedefi
(`xpGoalForMinutes`), haftalık toplam dakika ve 15 dk'dan itibaren zayıf
beceri ek pratiği (`deepSessionMinutes`) gösteriliyor. Büyük yazıda (>1.15x)
veya dar ekranda detay çarkın altına geçiyor; çark etiketi dar alanda
taşmak yerine küçülüyor, eğilen satırların kutuları artık kenarda
kesilmiyor. Kalite kapısı: **analiz temiz, 2234 test geçti + 8 skip**.
iPhone 17 Pro simülatöründe 10 ve 20 dk görüldü. Gerçek cihaz, koyu tema
ve kullanıcı kabulü açık.

**2026-11-24 — INTRO-03 maskotlu açılış kaldırıldı:** Uygulama artık
doğrudan karşılamanın kelime efektiyle açılıyor. Flutter `LaunchSplash`
(el sallayan kuş + “Biliyor muydun?”) ve testleri silindi; `TrainerApp`'in
`launchSplash` parametresi kalktı; store yüklenirken kuş yerine düz zemin
çiziliyor. iOS `LaunchScreen.storyboard` yalnız `LaunchBackground` rengi
(kuş görseli kaldırıldı; `LaunchImage` asset'i kullanılmıyor ama duruyor).
Android açılışı zaten uygulama ikonuydu, değişmedi. `did_you_know.dart`
içeriği artık hiçbir ekranda gösterilmiyor. `release_identity_test` maskotsuz
açılışı doğruluyor. Bu değişiklik dönen kullanıcılar için de geçerli (Ana
sayfa da splash'sız açılır). iPhone 17 Pro simülatöründe temiz kurulumla
soğuk açılış görüldü: düz zemin → kelime döngüsü. Kalite kapısı: **629 dosya / 0 format değişikliği, analiz temiz, 2233 test geçti + 8 skip** (silinen splash testleri dahil düşüş).

**2026-11-24 — INTRO-02 karşılama: kelime döngüsü → logo → giriş:** İlk
ekranın tamamı parçacık yazıları: Dinle · Hisset · Keşfet · Mırıldan · Nefes ·
Armoni · Ritim · Melodi · Tını · Yankı (EN: Listen · Feel · Discover · Hum ·
Breathe · Harmony · Rhythm · Melody · Timbre · Echo) buton basılana dek
döngüde. Altta tek buton “Hadi başlayalım” (`ob_lets_go`); basınca noktalar
bulundukları yerden altın nota + `vocalart.`'a uçar, gerçek ikon ve wordmark
yerine oturur, sonra slogan + Apple/Google/e-posta/“Hesapsız başla” alttan
büyür ve logo yukarı kayar. İyileştirmeler: eski dolgu bir sonraki morph'ta
sönerek kaybolur (pop yok), ilk kelime + final hazır olunca oynar, kalan
kelimeler arka planda çizilir, dil değişince yeni kelimeler yeniden çizilir.
Reduced motion veya çizim hatasında kelimeler düz metin olarak cross-fade olur,
buton logoyu anında gösterir. Kalite kapısı: **630 dosya / 0 format değişikliği,
analiz temiz, 2234 test geçti + 10 skip**. iPhone 17 Pro simülatöründe (açık
tema, debug) EN/TR döngü, dil değişimi, buton → logo → giriş görüldü. **Açık:**
gerçek cihaz kare hızı ve 12 şeklin çizim süresi, koyu tema turu, kullanıcı
kabulü.

**2026-11-24 — ONBOARD-ARC-01 Günlük dakika yay seçicisi:** Kurulumun 4/4
adımındaki 3/5/10/15/20 dk çipleri, Letterly örneğindeki gibi yay üzerinde
dikey bir tekerleğe dönüştü (`ArcPicker`): ortadaki satır seçim (büyük, koyu,
mavi ikon kutusu), diğerleri küçülüp sağdaki noktalı yaya doğru kayıyor; yayın
ortasında hap işaretçi. Sürükleme satıra oturuyor, dokunma satırı seçiyor, her
adımda nota sesi. Soluk satırlarda metin WCAG 4.5:1 kontrastta kalıyor, yalnız
ikon kutusu soluyor. Kalite kapısı: **analiz temiz, 2233 test geçti + 8 skip**.
**Açık:** simülatör/gerçek cihazda sürükleme hissi ve kullanıcı kabulü.

**2026-11-24 — DESIGN-37 Egzersizler menüsü, mod çubuğu, karşılaştırma taşmaları:**
Ses eğitimi/Koro anahtarı artık yalnız her modun ilk sekmesinde (Bugün /
koro ana sekmesi); diğer sekmelerde tekrar etmiyor, sekme durumu korunuyor.
Koro modunun diğer sekmelerinde yalnız koro adı/seçici ve profil kalıyor.
Egzersizler'de katlanır Laboratuvar kaldırıldı: taslak/deneysel çalışmalar
derslerle aynı iki sütunlu karo düzeninde kendi alanlarında, TASLAK/DENEYSEL
etiketi karonun üstünde ve tek satır dürüstlük notuyla. Yeni **Ritim** çipi
(Ritim tekrarı, Alkışla ritim, Ritim diktesi). Akor 2/3/4 yer tutucusu
tıklanamaz "YAKINDA" satırı (AGENTS: kapalı kalsın). Büyük yazı/dar ekranda
tek sütun. Karşılaştır sorusunda referans diskin altyazısı artık küçülmüyor;
yanlış cevap sonrası "Farkı dinle" kartı ve Sonraki soru otomatik görünür
alana kayıyor. Simülatörde (iPhone 17) menü, Ritim tekrarı ve karşılaştırma
ekranı görüldü; tam paket **2234 test geçti + 10 skip**, analiz/format
temiz. Fiziksel cihaz ve kullanıcı kabulü açık; ekran görüntüsündeki diskin
üstündeki soluk ▷ birebir yeniden üretilemedi.

**2026-11-24 — DESIGN-32a nefes/alkış akış kesintileri:** Nefes bilgi
sayfası açılırken sayaç ve küre artık duraklıyor; sayfa kapanınca yalnız
uygulama ön plandaysa ve kullanıcı daha önce elle duraklatmadıysa devam
ediyor. Alkışta mikrofon izni referans ve dört vuruşluk sayma başlamadan önce
isteniyor; bekleyen izin diyaloğu ritmi ortadan bölmüyor, ret durumunda ses
ve sayma hiç başlamıyor. 25 hedefli test ve tam kalite kapısı geçti:
**630 dosya / 0 format değişikliği, analiz temiz, 2234 test geçti + 10
skip**. Fiziksel cihaz izin/route/mikrofon zamanlaması ve kullanıcı kabulü
açık.

**2026-11-23 — DESIGN-36 HTML vitrin:** `design-exports/vitrin-2026-11-23/`
beş tıklanabilir ekran (DESIGN.md uygulanmış, sentetik ses, örnek veri).
Yalnız tasarım çıktısı; Flutter değişmedi, kullanıcı kabulü açık.

**2026-11-23 — DESIGN-35 DESIGN.md:** Mevcut görsel sistem kök `DESIGN.md`
+ `.impeccable/design.json` olarak belgelendi ("The Sound Deck"; hassas,
profesyonel). Artık normatif kaynak `DESIGN.md`; `docs/DESIGN_LANGUAGE.md`
karar geçmişi. Yalnız doküman, kod değişmedi.

**2026-11-23 — DESIGN-34 PRODUCT.md:** Impeccable tasarım akışı için kök
`PRODUCT.md` yazıldı (ürün gerçeği; görsel karar yok). Birincil kullanıcı:
genel öğrenen + konservatuvar adayı eşit; Koro davetli ayrı modül; tek marka
arayüzü iOS+Android. Yalnız doküman, kod değişmedi.

**2026-11-23 — DESIGN-33 üç dummy tasarım yönü:** Kullanıcının Figma iPhone
UI kit kataloğu incelendi. Apple iOS/iPadOS 26, Dynamic Layer ve Momitha
Yepuri Spotify Mobile UI Kit katalog önizlemelerinden esinlenen Gök /
Atölye / Stüdyo konseptleri `design-exports/uc-konsept-2026-11-23/index.html`
altında bağımsız yerel HTML olarak hazırlandı. Bugün, Egzersizler, dinleme
ve boş Gelişim ekranları gezilebilir; üç tasarımda dinle → seç → onay
akışı tarayıcıda kontrol edildi. Kaynak kit bileşenleri aktarılmadı;
ücretli varlık alınmadı. Ses/mikrofon/skor/history yok, akor yolu kapalı.
Üretim Flutter tasarımı değiştirilmedi. Kullanıcı seçimi ve cihaz kabulü açık.
Kalite kapısı sonucu IMPLEMENTATION_LOG DESIGN-33 kaydında.

**2026-11-23 — DESIGN-32 Nefes ve Alkışla ritim tek egzersiz düzeninde:**
Rakip incelemesinden (`design-exports/rakip-egzersiz-2026-11-23/`, 20
uygulama, App Store görselleri) sonra kullanıcı nefes ve ritimle devam etmeyi
seçti. İki ekran DESIGN-19a `ExerciseHeader` iskeletine geçti: ortada tek büyük
görsel, açıklamalar “i” sayfasında, tek ana eylem. Nefes: büyük küre (en çok
320 pt), aşama şeridi, kısa güvenlik satırı; “Taslak, ölçüm yok” / “Mikrofon
kapalı” / döngü çipleri görünür. Alkış: sahne kartında ritim adı, aşama
şeridi, ölçeklenen eller ve vuruşlar; görünür “Taslak” çipi eklendi.
Ölçüm, tolerans, akış, düğme sırası değişmedi. Tam kapı: format değişikliği
yok, analiz temiz, **2232 test geçti + 10 skip**. Önce/sonra kareleri
`design-exports/egzersiz-nefes-ritim-2026-11-23/` (fake/sessiz ses).
iPhone 17 simülatöründe (iOS 27, debug, sunucusuz) nefes (koşu, bilgi
sayfası, bitiş) ve alkış (hazır, dinle, sıra sende, sonuç) görüldü; “sıra
sende” yönergesi düğmenin altında kesiliyordu, sahne o aşamada alçaltıldı.
Kareler `…/simulator/`. **DESIGN-32a ile kapandı:** mikrofon izninin saymayı
bölmesi ve bilgi sayfası açıkken nefes sayacının sürmesi. **Açık:** fiziksel
cihaz ve kullanıcı kabulü. Ezgi tekrarı DESIGN-32b, ses ısınması DESIGN-32c,
deneysel tek ses bilgi/iptal düzeni DESIGN-32d ile taşındı.

**2026-11-23 — F1-RESULT-06 sonuç üreticileri geniş sözleşme denetimi:**
Ortak sonuç üreten kalan tek ses, perde karşılaştırma, tonik/derece ve ritim
taklidi yolları gerçek üretici codec'leri üzerinden tek regresyon kapısında
kilitlendi. Tamamlanmış dokunma sonuçları 0–100 `overall` ve learner-source
kanıtıyla gelişime uygun; eksik/geçersiz denemeler puansız. Tek ses motorunda
görünür tanı puanı korunurken `mock`/`synthetic`/`unverified` hiçbir zaman
başarı veya gelişim sayılmıyor. Önceki melodi/alkış/aralık denetimiyle birlikte
uygulamadaki `ExerciseResult` üreticilerinin geniş kod sözleşmesi tamamlandı.
44 hedefli test ve tam kalite kapısı geçti: **630 dosya / 0 format değişikliği,
analiz temiz, 2232 test geçti + 10 skip**. Bu kod kanıtıdır; fiziksel cihaz,
gerçek mikrofon doğruluğu ve eğitimci kabulü açık.

**2026-11-23 — LOGIN-01 Welcome = giriş sayfası:** Parçacık girişi artık
butonlar görünürken oynuyor (bekletme yok). İlk ekran her derlemede giriş
sayfası: Apple (yalnız iOS), Google, e-posta, “veya” → “Hesapsız başla”.
Sunucusu olan derlemede Apple/e-posta mevcut `SignInScreen`'e gider; sunucusuz
derlemede ve Google'da her zaman “Hesapla giriş yakında” snackbar'ı çıkar.
Google'ın “G” işareti geçici; resmi asset ve OAuth bağlantısı backend ile
gelecek. Kalite kapısı: **629 dosya / 0 format değişikliği, analiz temiz, 2228 test geçti + 10 skip**. iPhone 17 simülatöründe (sunucusuz, açık
tema) görüldü. **Açık:** Google OAuth, sunucusuz derlemede gerçek giriş,
koyu tema ve gerçek cihaz turu.

**2026-11-23 — INTRO-01 parçacık girişi (Welcome):** İlk ekranın orbit
hero'su yerine tek bir nokta bulutu geldi: yıldız tozu → ♪ → `vocalart.` →
Müzik/Koro/Ses (EN: Music/Choir/Voice) → ♫ → altın nota + wordmark, sonra
gerçek uygulama ikonu (`assets/brand/app_icon.png`) ve wordmark yerine oturur;
slogan ve butonlar ancak o zaman belirir. ~12 sn, dokunuş sona atlar. Reduced
motion'da veya offscreen çizim 400 ms'de hazır değilse son hâl animasyonsuz
gelir. HTML prototipi `design-exports/particle-intro-2026-11-23/`. Kalite
kapısı: **629 dosya / 0 format değişikliği, analiz temiz, 2227 test geçti + 10 skip**. iPhone 17 simülatöründe (açık tema, debug) uçtan uca
görüldü; gerçek cihaz performansı, koyu tema görsel turu ve kullanıcı kabulü
açık.

**2026-11-23 — DESIGN-31a kalite kapısı onarımı:** Listen-first değişikliğiyle
bilinçli olarak ilk dinlemeye kadar gizlenen ders yardımcıları için İngilizce,
tek ses söyleme, intro→ilk ders ve canlı perde testleri yeni aşamayı açıkça
geçiyor. Bugün'de aşağı taşınan “Çalışma düzenin” seri/hafta kartları lazy-list
konumunda doğrulanıyor. Önceki 16 UI regresyonu kapandı. Tam kalite kapısı:
**627 dosya / 0 format değişikliği, analiz temiz, 2224 test geçti + 10
koşullu skip**. Bu kod/görsel-akış testidir; fiziksel cihaz, gerçek mikrofon
ve eğitimci kabulü değildir.

**2026-11-23 — F1-RESULT-05 aralık ortak sonuç geçmişi:** Öğrenene ait
uygun aralık koşusu artık melodi ve alkışla aynı `ExerciseResult` v2 / yerel
`ResultHistoryRepository` yoluna yazılıyor. Analyzer sürümü take → attempt →
sonuç boyunca korunuyor; karışık kaynak veya sürüm fail-closed. Aralık eşleme
puanı yalnız `accuracy` göstergesidir; `overall` ölçülmez,
`deviceAccuracyVerified` false kalır ve başarı/XP/mastery üretilmez. 81 hedefli
test geçti; 627 dosyada format değişikliği yok, analiz temiz. DESIGN-31a
regresyon onarımı sonrasında tam kapı da geçti (**2224 + 10 skip**).
**Açık:** daha geniş sonuç üreticisi denetimi, fiziksel cihaz/mikrofon ve
eğitimci kabulü.

**2026-11-23 — DESIGN-31 önce dinle, sonra karşılaştır:** Dersin “Hangisi?”
sorusunda başlangıçta yalnız ortada ortak liquid-glass `ListenDisc` ve kısa
yönerge görünür; açık dokunuş referansı çalar, disk 420 ms'de küçülerek yukarı
taşınır ve soru + bağımsız Ses A/B/C kartları açılır. Piyano görünümü kaldırıldı.
Onay ancak bir ses seçildiğinde altta sabit görünür; yanlışta karşılaştırma
kartı korunur. Her soru yeni dinleme aşamasıyla başlar. Reduced motion anında,
kısa/büyük yazılı ekranlar kaydırılabilir. Ders dışına referans yardımı eklenmedi.
Kalite ve görsel tur sonucu IMPLEMENTATION_LOG DESIGN-31 kaydına işlenir.

**2026-11-23 — DESIGN-30a başlangıç etiketi:** Henüz o beceride ders
bitirmemiş kullanıcıya yol işareti “HADİ BAŞLAYALIM”; ilerleyen kullanıcıya
“BURADASIN” gösterilir. İngilizce eşleri de güncellendi. Yeni/devam eden
akışları içeren 8 hedefli test ve tam kalite kapısı geçti: **2219 + 10 skip**,
627/0 format, analiz temiz. Simülatöre hot reload gönderildi.

**2026-11-22 — DESIGN-30 iki referansın ortak uygulama görünümü:**
Açık gök kanvas, beyaz kart, lacivert yazı, mavi gradyanlı CTA ve açık
mavi seçimler ortak `TrainerPalette`/kit üzerinden uygulandı; koyu mod
okyanus yüzeylerini korur. Mod geçişinin üzerinde Vocalart imzası,
Bugün'de maskottan bağımsız süre seçimi, koro alanlarında kalıcı etiketler.
DeckCard basılma hareketi, cam disk, piyano materyali, maskot, ThinkingOrbs
ve diğer efektlerin çizim/animasyon yolları korunur. Görsel turlar:
`design-exports/blue-harmony-2026-11-22/` (87 bireysel + 45 koro kare;
örnek veri ve fake/sessiz ses, cihaz kanıtı değil).
Tam kalite kapısı: **627 dosya / 0 format değişikliği, analiz temiz,
2218 test geçti + 10 koşullu skip**. Son format/analiz ve görsel turlar da geçti.
**Açık:** fiziksel cihazda görünüm/akış kabulü; ses ve eğitimci kapıları sürer.

**2026-11-22 — F1-RESULT-04 melodi/alkış ortak sonuç geçmişi:** Uygun
mikrofon melodi ve alkış turları artık `ExerciseResult` v2 üzerinden aynı
yerel `ResultHistoryRepository`'ye yazılıyor. Melodi `memory`, alkış `timing`
ölçüsünü taşıyor; cihaz doğruluğu doğrulanmadığı için `overall` özellikle
ölçülmüyor ve sonuçlar başarı/XP/mastery sayılmıyor. Mock/sentetik/unverified
sonuç history'ye giremiyor. 54 hedefli test ve tam kalite kapısı geçti
(**2218 + 10 skip**); 627 dosyada format değişikliği yok, analiz temiz.
**Açık:** aralık akışının ortak `ExerciseResult` adaptörü, bütün üreticilerin
son denetimi, fiziksel cihaz/mikrofon doğruluğu ve eğitimci kabulü.

**2026-11-23 — Egzersizler/Gelişim sadeleştirme (kod + test):** Egzersizler'de tek kategori adı, Sınav çipi yok, Laboratuvar kapalı başlar; Gelişim'de boş durum kartı, yeni bölüm sırası, katlanan açıklama, Ses satırı aralık testine gider. Tam testte 15 ilgisiz görünen hata var (lesson_flow, Bugün streak_badge, pitch_sing); cihaz/büyük yazı/kontrast bakılmadı. Ayrıntı IMPLEMENTATION_LOG.md.

**2026-11-22 — DESIGN-19a Ritim tekrarı yeni iskelet (onaylı tasarım 0+1a+1b):**
`ExerciseHeader` (geri, kategori + ad, “i” bilgi sayfası, seviye çubuğu,
kontrastı geçen durum çipleri); taslak uyarısı görünür çipte kaldı, uzun
açıklama sayfada. Sahne kartı + `RhythmTrack.beatMs` ile vuruş ızgarası
(≤4 vuruşta numaralı; yalnız görüntü). Büyük dokunma alanı (ölçüm yolu
değişmedi), sonuçta şekilli sayaçlar ve “Vuruş vuruş” listesi. Tolerans,
birincil eylem sırası, dinleme sayacı değişmedi. Tam kapı **2215 + 10 skip**;
simülatörde (iPhone 17, iOS 27) dinle/dokun/sonuç/bilgi sayfası görüldü.
Not: disk doluluğu yüzünden 1.0.35 IPA dosyası silindi (yüklenmemişti).
**Açık:** fiziksel cihaz ve gerçek ritim zamanlaması; iskeletin diğer egzersizlere taşınması;
tasarımdaki tempo (Yavaş/Normal), ölçü etiketi ve tur çubuğu bilinçli olarak
eklenmedi (ürün/rubrik kararı gerekir).

**2026-11-22 — Uygulama içi paket (A–D) + ThinkingOrbs:** tek ses kartında
cent'li geri bildirim; melodi yankısında "Kaydını dinle"; Nota Eğitimi serbest
çalışmasında kadanslı derece modu; ADR-049 kodu (alkış → Ritim, melodi →
Hafıza mikrofon turları, GÖSTERGE); ezgi ve ritim diktesi (dokunmalı, TASLAK);
haftalık aralık testi hatırlatıcısı; 100 çalışma günü rozeti; Gelişim'de
"Bu hafta" kartı; nefes/mikrofon kontrolü/ısınmada ThinkingOrbs (MIT, golden
testli Dart çevirisi). Tam kapı: format/analiz temiz, **2215 + 10 skip**.
**Açık:** cihaz/simülatör görünümü, eğitimci kabulü (derece etiketleri,
dikte içeriği), B1/B4/B5/B6/C1/C3/D1–D2/E5 kararları, 2/3/4 ses kayıtları.

**2026-11-22 — F1-RESULT-03 melodi/alkış provenance kapısı:** Melodi yankısı
ve alkış ritmi tanı sonucunu göstermeye devam edebilir; ancak yalnız öğrenene
ait `microphone`/`touch` kaynağı seviye, seri, tur kaydı ve deneme sınavı
tamamlanması üretebilir. Fake audio laboratuvarının varsayılan kaynağı `mock`;
testte `microphone` etiketi yalnız sözleşme fake'idir, gerçek cihaz kanıtı
değildir. 51 hedefli test ve tam kalite kapısı geçti (**2182 + 10 skip**);
format ve analiz temiz. **Açık:** melodi/alkışın ortak `ExerciseResult`
sözleşmesine taşınması ve tüm üreticilerin denetimi, gerçek mikrofon/cihaz
doğruluğu ve eğitimci kabulü.

**2026-11-22 — iOS IPA 1.0.35+35:** `pubspec.yaml` 1.0.34+34 → 1.0.35+35.
Kaynak: `54d00b8` + commit'siz çalışma ağacı (AI-03 koç kartı, Faz A,
ADR-048 Sentry/paywall). Aynı gün tam kapı geçti (2181 + 10 skip). Tanımlar:
`RESONIA_CHANNEL=beta`, SUPABASE_URL/KEY publishable (1.0.34 arşivinden;
geçici dosya silindi); `SENTRY_DSN` verilmedi → Sentry kapalı.
`flutter build ipa --release --export-options-plist=build/ios/ExportOptions-1.0.35.plist`
exit 0. `build/ios/ipa/Vocalart.ipa` 44455767 byte, SHA-256
`c662ecc9da23b7225ee1ef1d20d16d30d666f5bdda2b8e4bc585161ec856d233`; 1.0.35 (35),
`com.mennansevim.vocalart`, Apple Distribution (L3Z9U2B39K), Sentry.framework
içinde. Upload, TestFlight ve cihaz denemesi yapılmadı.

**2026-11-22 — ADR-048 Sentry ve paywall (Rotori düzeni):** `sentry_flutter
10.6.0`; `CrashReporting` DSN yoksa no-op, PII/ekran görüntüsü/UI ağacı/dokunma
breadcrumb'ı kapalı, kullanıcı kimliği yok, ağ breadcrumb'ı ve olay
`user`/`request` atılır; yerel hata günlüğü korunur, Sentry onun üstüne
zincirlenir. Paywall: `showPremiumSheet` (tüm avantajlar, tetikleyen en
üstte, "Planları gör"), `openMembership`, `paywallViewed` olayı;
`TrainerStore.isFeatureLocked`, `playableMelodyLevel/RhythmLevel`. Tetikler:
ders kilidi, koç kartı, melodi yankısı ileri seviye, ritim yankısı başlangıcı,
deneme sınavı; menü Ayarlar → Premium ve Plus. Gizlilik sayfaları + iOS
privacy manifest (CrashData). 8 yeni test; tam kapı geçti (**2181 + 10
skip**); iOS simülatör debug derlemesi başarılı. **Açık:** Sentry projesi ve
`SENTRY_DSN` (kullanıcı), gerçek olay doğrulaması, kapı/satış kapalı
olduğundan paywall cihazda görülmedi, eski ritim ekranında seviye seçimi
kilidi.

**2026-11-22 — F1-RESULT-02 aralık geçmişi provenance kapısı:** Ses aralığı
akışında kayıt kaynağı artık `RecordingPitchEvidence` → `RangeTake` →
`RangeAttempt` boyunca korunuyor. Yalnız bütün ölçülmüş denemeleri öğrenene ait
`microphone`/`touch` kaynağı taşıyan koşu yerel aralık geçmişine, pratik
register'ına ve tamamlanma durumuna yazılabiliyor. Unverified/mock/sentetik
koşu tanı sonucunu gösterebilir ama gelişim üretmiyor. 51 hedefli test ve tam
kalite kapısı geçti (**2173 + 10 skip**); format ve analiz temiz. **Açık:**
alkış ritmi ve melodi yankısı bugün açıkça "practice only" ayrı modeller;
ortak sonuç sözleşmesine geçiş denetimi, gerçek cihaz/mikrofon doğruluğu ve
eğitimci kabulü tamamlanmadı.

**2026-11-22 — F1-RESULT-01 öğrenen kanıtı kapısı:** Ortak
`ExerciseResult` başarı ve `SkillProgress` gelişim yazımı artık yalnız geçerli,
ölçülmüş ve öğrenene ait `microphone`/`touch` kanıtını kabul ediyor.
`mock`, `synthetic` ve `unverified` kaynaklar 0–100 ölçüm taşısalar bile tanı
amaçlı kalıyor; başarı veya gelişim üretmiyor. Tek ses laboratuvarı bu durumda
"Örnek eşleşti" diyerek simülasyonu açıkça ayırıyor. 65 hedefli test ve tam
kalite kapısı geçti (**2172 + 10 skip**); format ve analiz temiz. **Açık:** tüm
egzersiz üreticilerinin ortak sonuç sözleşmesi denetimi, gerçek mikrofon/cihaz
doğruluğu ve eğitimci kabulü. Kod testi bunların kanıtı değildir.

**2026-11-22 — Faz A tamam (kod): seans, 7 günlük plan, Kulak trendi,
yeniden test kartı:** (1) Bugün kartında "Kısa 3 / Normal 8 / Derin 15 dk"
seçimi; yalnız bugünün rotasını değiştirir (günlük ayar ve XP hedefi aynı;
seçim yapılmayan gün eski rota). Derin seans, bugünkü dersten farklı en zayıf
ölçülmüş dinleme becerisine 10 soruluk serbest pratik adımı ekler; kanıt yoksa
adım yok. (2) "7 günlük planı gör": hedef döngüsü, adımlar ve hedefin ilk
bitmemiş dersiyle taslak projeksiyon. (3) Kulak satırı → "Kulak gelişimi":
8 haftalık ilk deneme grafiği, hafta ve son 30 gün / önceki 30 farkı (her
pencere ≥10 cevap, azsa boş). (4) Son aralık testinden 7 gün sonra Bugün'de
"Sesin değişti mi?" kartı (`lastRangeDay`; gösterge dili). 4 yeni test
dosyası/ek; erişilebilirlik denetimi seans çiplerinde 48 px dokunma alanı
istedi, düzeltildi. Tam kapı geçti (**2170 + 10 skip**). **Açık:**
simülatör/cihazda görülmedi; yeniden test bildirimi (push) yok, yalnız kart;
eski kayıtlarda `lastRangeDay` yok, kart ilk yeni testten sonra çalışır.

**2026-11-22 — AI-03 Gelişim koç kartı (F4, ADR-047):** Dört eksenin
altında "Güçlü ve zayıf yönler". Hesap deterministik: beş dinleme eğitiminde
≥10 cevaplı becerilerin ilk deneme doğruluğu; en zayıf ve (ikinci ölçülmüş
beceri varsa) en güçlü. Önce uygulamanın kendi metni; sunucu + hesap +
`ConsentGate.allowed` varsa mevcut `coach` Edge Function'ına
`progress_summary` özeti gider (beceri adı, doğruluk, doğru/yanlış sayısı,
izinli egzersizler; ses/ad/kimlik yok), cevap iki tarafta doğrulanır ve
"AI AÇIKLAMASI" etiketiyle gösterilir. Gün + kanıt başına tek çağrı (bellek
önbelleği). `ProFeature.coach` Premium; kapı kapalıyken açık. Prompt sürümü
`coach-prompt-2` (iki taraf). Gizlilik sayfalarına OpenAI eklendi. 8 Dart +
1 Deno testi; tam kapı geçti (**2158 + 10 skip**), Deno coach 9/9.
**Açık (kullanıcı yetkisi):** `OPENAI_API_KEY`/`COACH_MODEL` secret, kota
migration'ı, `coach` deploy, site yayını, KVKK metninin hukuki gözden
geçirmesi; gerçek model cevabı hiç görülmedi; cihazda denenmedi.

**2026-11-22 — DESIGN-31 Gelişim'de dört eksen özeti (ADR-047):** Beceri
haritasının üstünde "Müzikal profil": Ses, Ritim, Kulak, Hafıza; her satır
kendi kaynağını ve durum etiketini taşır, eksenler tek puanda birleşmez.
Kulak = beş dinleme eğitiminin ilk deneme doğruluğu (≥10 cevap) + bu hafta /
geçen hafta farkı (her hafta ≥10 cevap). Ses = son aralık testinin yarım ses
genişliği, "GÖSTERGE", cihazda doğrulanmadı. Ritim (alkış, ritim yankısı) ve
Hafıza (melodi yankısı) = açılan basamak, "ÖLÇÜLMÜYOR · puan değil".
Puan/tolerans/rubrik değişmedi. 7 yeni test; tam kapı geçti
(**2150 + 10 skip**; ilk koşuda `online_work_test` yük altında bir kez
düştü, tek başına 3/3 ve ikinci tam koşu geçti). **Açık:** ritim/hafıza
ölçüm kaydı yok; eksen eşlemesi eğitimci onaysız; simülatör/cihazda
görülmedi; aylık karşılaştırma ve AI açıklaması yok.

**2026-11-22 — ADR-047 faz planı kararları:** Kullanıcı seçti: ad Vocalart
kalır; konum genel müzik eğitimi (G0 dar niş konumun yerine, aralık testi
edinim kancası olarak kalır); Premium = derslerin devamı + kişisel koçluk;
deneme 7 gün yalnız yıllıkta (ADR-043 ile aynı); panoda 4 eksen özeti (Ses, Ritim,
Kulak, Hafıza); düzeltme: yalnız Kulak ölçülmüş veriye sahip, Ses gösterge,
Ritim/Hafıza bugün yalnız pratik basamağı. Yalnız doküman; kod değişmedi.
**Açık:** 4 eksen modeli/pano, F0 cihaz doğruluğu ve analitik.

**2026-11-22 — PLAN-01 12 haftalık faz planı açık kapı listesine işlendi:**
Kullanıcının 6 fazlı planı (ölçüm, onboarding, günlük döngü, gelişim/AI koç,
Premium, yayın) `GROWTH_ROADMAP.md` "12 haftalık faz planı" bölümünde mevcut
kodla eşlendi: motivasyon katmanı, beceri haritası, yerleştirme ve satın alma
altyapısı `[x]`; cihaz doğruluğu ve analitik F0 olarak başa alındı. Beş karar
kullanıcıda: isim (plan "Harmonia", ADR-039 Vocalart), konum, Premium tanımı
(ADR-042 ile çelişki), deneme süresi (7 / 3 gün), beceri ekseni. Yalnız
doküman; kod ve test değişmedi.

**2026-11-22 — DESIGN-30 motivasyon P2: yol seviyesi ve solma işareti:**
Gelişim'deki beceri haritasında her becerinin yanında 0–4 yol seviyesi
(4 = final sınavı iki ayrı günde doğrulandı); seviye düşmez. Tekrar kartı
zamanı gelen becerinin rozetinde mercan nokta ve "n kart tekrar bekliyor".
Seviye eğitimci onaylı yeterlik değil, ders yolundaki ilerlemedir. Koro içi
meydan okuma DESIGN-29 kararıyla yapılmadı. 4 yeni test; tam kapı geçti
(**2143 + 10 skip**). **Açık:** eşikler taslak; simülatör/cihaz kontrolü
P0–P2 için yapılmadı; motivasyon planındaki tüm adımlar kodda, cihazda
doğrulanmadı.

**2026-11-22 — DESIGN-29 sessiz gün ve motivasyon kararları:** Seri
sayfasında haftada bir, ücretsiz "Bugünü sessiz gün yap" (yalnız bugün,
yalnız korunacak seri varken, o gün çalışılmadıkça geri alınabilir).
Sessiz gün seriyi köprüler ama sayıyı artırmaz; seri rozetleri köprülü
koşuyu sayar, çalışma günü rozetleri saymaz; o gün seri hatırlatması
gelmez. Sosyal kıyas eklenmedi (kullanıcı kararı); hedef varsayılanları
onaylandı. 6 yeni test; tam kapı geçti (**2139 + 10 skip**). **Açık:**
simülatör/cihaz kontrolü; geçmiş gün için kalkan yok; P2 (beceri
ustalığı/solma).

**2026-11-22 — DESIGN-28 motivasyon P1: günlük hedef, görevler, seri
sayfası:** Bugün'de rota kartının altında günlük XP halkası, üç sabit görev
(hedefe ulaş, bir tur bitir, 10 doğru) ve seri takvimi bağlantısı. Hedef
varsayılanı günlük dakikadan gelir (10 dk → 50 XP), Ayarlar'dan değişir.
Yeni seri sayfası: seri, en uzun seri, ay takvimi, 3/7/14/30/100 rozetleri
(14 ve 100 yeni). Ölçülmüş tur sonunda hedef çubuğu ve hafta noktaları;
"hedef tamam" yalnız çizgiyi geçen turda. Görevler XP/seri/rozet vermez;
puan, tolerans, geçme barı değişmedi. 12 yeni test; tam kapı geçti
(**2133 + 10 skip**). **Açık:** seri kalkanı ve sosyal kıyas kararı
kullanıcıda; hedef değerleri varsayılan; simülatör/cihaz ve 2.0x yazı
taşma turu yapılmadı; P2 (beceri ustalığı/solma, koro meydan okuması).

**2026-11-22 — DESIGN-27 motivasyon P0: konum ve cesaret maskotu:** Beceri
sayfasında sıradaki dersin üstünde maskot + "BURADASIN"; ana kartın göz
başlığı "SIRADAKİ DERS · BASAMAK n · x / y DERS". Ders sorusunun üst satırı
"Ayırt et" yerine "Beceri · Ders adı". Derste ilk denemede üst üste ikinci
yanlıştan itibaren "Farkı dinle" kartında kalp pozlu maskot ve "Sorun değil,
farkı dinle"; disk kaymaz, "Maskotu göster" kapalıysa yok, ara durak /
yerleştirme / serbest çalışmada yok. Doğru cevapta maskot yok (19 Kasım
kararı). Soru şeridi, sayaç ve seri çipi zaten vardı; aşama sekmesi gerçek
akışa uymadığı için yapılmadı. Ölçüm/puan/tolerans değişmedi. 7 yeni test;
`dart tool/quality_check.dart` geçti (**2121 + 10 skip**). **Açık:**
simülatör/cihazda görsel kontrol yok; P1 (günlük XP hedefi, görevler, seri
sayfası) ve seri kalkanı / sosyal kıyas kararları kullanıcıda.

**2026-11-22 — AUTH-01 karşılamada hesap: Apple + e-posta, maskot önde:**
İlk ekran Gizmo düzeninde: büyük maskot (süzülür, ayak gölgesi; girişten sonra
sevinç pozu), splash ile aynı "vocalart." yazısı, tek satır slogan. Sunuculu
yapıda imzasızken "Apple ile devam et" (yalnız iOS), "E-postayla devam et",
"veya" ve "Hesapsız başla". Hesap zorunlu değil (App Store 5.1.1(v), 13 yaş
altı yalnız hesapsız pratik). İki yol da mevcut `SignInScreen`'den geçer:
önce doğum yılı (CONSENT-01), sonra KVKK açık rıza kutusu, sonra kod/Apple.
Apple: `sign_in_with_apple` + nonce (sha256) → `signInWithIdToken`;
sayfa kapatılırsa sessizce kalır; Apple'ın verdiği ad boşsa isim adımına
yazılır. `Runner.entitlements` (Sign in with Apple) eklendi. Sunucusuz
yapıda eski tek "Başlayalım". 4 yeni test + 1 opt-in görsel; tam kapı geçti.
**Açık:** Apple Developer'da App ID için Sign in with Apple, Supabase
panelinde Apple sağlayıcısı (client ID `com.mennansevim.vocalart`) — ikisi de
kullanıcı yetkisi; gerçek Apple girişi cihazda/simülatörde denenmedi. KVKK
metni hâlâ "çevrimiçi koro" diyor, hukuki gözden geçirme gerekir. Yerel
ilerleme hesaba senkronlanmaz.

**2026-11-22 — Ses aralığı testinde “Başla” hemen başlar:** “Başla” artık
mikrofon izninden sonra ara “Önce rahat bir ses” sayfasını açmıyor; doğrudan
rahat “aa” dinlemesine geçiyor (başlangıç notası yine bundan seçilir).
“Tekrar” da aynı yoldan başlar. Sabit La3 başlangıcı ölçüm alınamazsa çıkan
sayfada duruyor. Giriş ve dinleme metni “Başla'ya basınca hemen rahat bir
"aa" söyle” diye güncellendi. Range testleri buna göre düzenlendi; tam kalite
kapısı geçti (**2110 + 9 skip**). Cihazda denenmedi.

**2026-11-22 — Sabit dinleme diski ve tek seferlik “Biliyor musunuz?”:**
Ders sorusunda “Farkı dinle” kartı gelince dinleme diski artık yukarı kaymıyor:
cevap butonları ve kart aynı yuvayı paylaşıyor; yuvanın yüksekliği gizli bir
kart kopyasıyla (en uzun açıklama + en uzun ad) tutuluyor, kısa/yatay ekranda
diske 200 px kalacak şekilde sınırlanıyor. Tanıma, evet/hayır ve “Hangisi?”
sorularının üçü de aynı yuvayı kullanıyor; aynı öğelerdeki sıradaki soruda disk
yerinde kalıyor. Ses aralığı testinin 3 adımlı nasıl-yapılır kartları, alkış
ritminin hazır ipucu ve melodi yankısının başlangıç ipucu ilk açılışta bir
“Biliyor musunuz?” kutusunda gösteriliyor, sonra gelmiyor (`seenSheets`'e
`tip:range|clap|echo` yazılır, sıfırlamada silinir). Gizlilik/oktav/ses tipi
kuralları ve nefes güvenlik notu her seferinde kalıyor; beceri giriş slaytları
zaten tek seferlik. Yeni testler: disk konumu (yanlış cevap + sonraki soru) ve
range kutusunun ikinci açılışta gelmemesi. `dart tool/quality_check.dart`
geçti (**2110 + 9 skip**). Cihazda görsel kontrol yapılmadı.

**2026-11-22 — DESIGN-26 ders sorusu üst ve cevap butonları:** Ders
sorusunun üstündeki dinleme çipleri artık düzensiz kaydırılan haplar değil:
tek ses ortalı hap; 2 ses eşit segmentli tek şerit (ikon yanda); 3–4 ses aynı
şeritte ikon üstte, ad altta (en çok 2 satır). Anlat/Söyle çerçevesiz ikincil
bağlantılar olarak altında, ince ayraçla. Cevap ızgarasında tek kalan buton
sola yapışmıyor: 3 seçenek sığarsa tek satırda üçlü, sığmazsa son buton ortalı.
Ekran turuna `lesson_lead_new` ve `lesson_lead_review` kareleri eklendi
(393×844 görünüm, iki kare incelendi). Format, analyze ve tam paket
(**2110 + 9 skip**) geçti. Fiziksel cihaz ve büyük yazı boyutu denemesi
yapılmadı.

**2026-11-22 — GROW-04c tekrar kartı sonucu yargısız dil dilimi:** Tekrar
özetindeki zamanlama açıklaması artık kartı “kaçırılan/missed” diye
etiketlemiyor; hatırlanan kartın daha seyrek, yeniden bakılacak kartın daha sık
geleceğini TR/EN nötr dille anlatıyor. Doğru sayısı, kart kayıtları ve HLR-lite
zamanlaması değişmedi. TR/EN hedefli widget paketi **20/20** geçti; format ve
statik analiz temiz. Bu kod kapısı gerçek öğrenci/eğitimci algısını kanıtlamaz;
UXR-01 ve ürün genelindeki kalan sonuç yüzeyleri açıktır.

**2026-11-20 — iOS IPA 1.0.34+34:** `pubspec.yaml` 1.0.33+33 → 1.0.34+34
(1.0.33 arşivi dağıtım sertifikası olmadığı için IPA'ya dönüşmemişti).
Kaynak `35c6a45` + commit'siz çalışma ağacı (MASCOT-09, DESIGN-25 açılış).
Aynı gün tam kapı geçti (2107 test + 9 skip). Tanımlar beta +
SUPABASE_URL/KEY publishable (1.0.33 arşivinden; geçici dosya silindi).
`flutter build ipa --release --export-options-plist=build/ios/ExportOptions-1.0.34.plist`
exit 0. `build/ios/ipa/Vocalart.ipa` 42161786 byte, SHA-256
`318c3c64bc67c2cde8d92be625faa99c0a74d1c7e663b4fe74b032b67caa9d72`; 1.0.34 (34),
Apple Distribution imzası (L3Z9U2B39K) doğrulandı. Upload, TestFlight ve
fiziksel cihaz denemesi yapılmadı.

**2026-11-20 — MASCOT-09 değiştirilebilir, ücretli maskot altyapısı:**
Maskot karakteri artık Ayarlar → "Maskot karakteri"nden seçiliyor.
Çizimler karakter klasöründen geliyor
(`assets/mascot/characters/<id>/`, varsayılan kuşun yolu değişmedi).
Varsayılan kuş (Vocalart) ücretsiz; her yeni karakter ücretli
(`vocalart.mascot.<id>`). Sahiplik yalnız sunucu doğrulamalı kaynaktan,
bellekte (`attachMascotOwnership`), kaydedilmiyor. Sahip olunmayan veya
bilinmeyen seçimde varsayılan kuş çizilir. Kayıtta yalnız varsayılan kuş
var; 30 karakter önerisi `docs/MASCOT_ROSTER.md`'de, hiçbirinin çizimi yok.
Tam kapı geçti (2107 test + 9 skip); cihazda görülmedi. **Açık:**
`MascotShop.salesEnabled` kapalı; mağaza ürünü, tek seferlik satın alma
doğrulaması (sunucu tablosu/RPC) yok. Kullanıcı kararı: her karakter
ayrı satılır, Premium karakterleri açmaz.

**2026-11-20 — MASCOT-08 iki kanatlı kuş, kodla alkış:** Ana karakter
resminde mikrofonu tutan parmaklı bir el + iki kanat vardı (üç uzuv);
Masko klipleri bunu taşıyordu ve alkışta kanatlar ele dönüşüyordu. Yeni
ana poz (Masko "Headset singer"): tam iki kanat, mikrofon kulaklığa bağlı.
"Merhaba" klibi bu pozdan yeniden yapıldı. Alkış artık video değil: poz
gövde + iki kanat katmanına ayrıldı, `ClapBird` kanatları kodla çevirip
her vuruşta göbek önünde buluşturuyor (her tempoda iki kanat garanti).
Masko'da üç alkış denemesi ve "sıra sende" yine el/üçüncü kanat ürettiği
için kullanılmadı ($3,25 harcandı, kalan $3,50). Tam kapı geçti (2099 test
+ 7 skip); gerçek cihazda görülmedi. **Açık:** 01–04 ve 07 klipleri hâlâ
eski poz (kulaklıkta mikrofon yok). 03 "sıra sende" sonradan yeni pozdan
yeniden yapıldı (kanat yana açılır, gövde önüne geçmez; $0,75, kalan
$2,75).

**2026-11-20 — DESIGN-24 ıslıksız maskot, piyano tuşları, cam dinleme
düğmesi:** Maskot artık ıslık çalmıyor. "Hangisi?" sorusunun tuşları gerçek
piyano (gövde, keçe, siyah tuşlar, net aralıklar). Dinleme düğmesi sıvı cam
küre. Tam kapı geçti (2098 test + 7 skip); gerçek cihazda görülmedi.

**2026-11-20 — MASCOT-07 onboarding'de konuşan maskot:** Gizmo
örneğindeki gibi soru adımlarında maskot üstte sabit duruyor, adı ve
cümlesiyle soruyu o soruyor; sayfalar altında kayıyor, pozu adıma göre
değişiyor, seçime zıplayarak tepki veriyor. Karşılamada büyük el sallayan
maskot, hazır ekranında büyüme pozu. Tam kapı geçti (2098 test + 7 skip);
simülatörde görüldü, gerçek cihazda görülmedi. Maskotun adı kullanıcı
kararıyla "Vocalart" kaldı.

**2026-11-20 — DESIGN-25 maskotlu açılış (kod + test, simülatörde
görüldü):** Kullanıcı isteği. iOS yerel açılış: temanın zemini (açık
#F5F9FC, sistem koyu modunda #0E1B33) ve ortada 200 pt kuş (`LaunchImage`,
hello klibinin ilk karesiyle aynı poz/konum); Android zemin rengi aynı.
Flutter `LaunchSplash`: kuş aynı yerde el sallar (`MascotClip.hello`), ses
halkaları ve notalar yayılır, kuş yükselir, `vocalart.` yazısı, tek satır
söz ve "Biliyor muydunuz?" kartı (ince bekleme çubuğu) gelir; dokununca geçer,
azaltılmış harekette durağan. İlk kare durağan görsel çözülene kadar
bekletilir (en çok 600 ms), süre ilk kareden sonra başlar. Tam kapı: format
0, analyze temiz, tam test geçti. **Sınır:** yerel ekran uygulamanın tema
tercihini değil sistemin görünümünü izler; Android 12+ sistem açılış ikonu
değişmedi; akıcılık yalnız debug simülatörde görüldü (ara kareler düşüyor),
gerçek cihazda release ile bakılmalı.

**2026-11-20 — DESIGN-22 açık tema + koyu mod (kullanıcı kararı):**
Uygulama artık varsayılan olarak açık "gök" paletinde (taslaktaki açık mavi
zemin, beyaz kartlar, limon ana eylem); koyu mod eski "Okyanus" lacivert
yüzeylerini korur, vurgusu kullanıcı kararıyla altından limona geçti. Bugün başlığındaki ay/güneş düğmesi ve Ayarlar ›
Görünüm ile geçilir, tercih kalıcıdır. Renk belirteçleri tek palete bağlı;
ayrıntı `docs/DESIGN_LANGUAGE.md` DESIGN-22. Tam kapı geçti (2097 test +
7 skip), erişilebilirlik denetimi iki paleti de çalıştırıyor. Simülatörde
Bugün/Egzersizler/ders görüldü; koro, sınav ve çizimli ekranlar iki temada
tek tek denetlenmedi; gerçek cihazda görülmedi. **Karar bekliyor:**
taslaktaki ortadaki mikrofon sekmesi ve ayrı kayıt ekranı.

**2026-11-20 — LISTEN-01, WARMUP-01, DUET-D1 (kullanıcı kararı):**
"Söyle" kartında **Kaydını dinle**: son deneme cihazda geçici tutulur, yeni denemede
ve dersten çıkınca silinir; gizlilik metinleri buna göre güncellendi.
**Ses ısınması** (taslak içerik, eğitimci onayı bekliyor): 3 kalıp öğrencinin
aralığında, mikrofonsuz, Lab'da. **Kendinle düet**: eşlikli koro kaydının
üstüne ikinci parti; yalnız cihazda, gönderilemez. Düet fazları:
[KORO_DUET_FAZLARI_2026-11-20.md](./docs/product/KORO_DUET_FAZLARI_2026-11-20.md)
(D2 şef kayıtları, D3 üye kayıtları — rıza/hukuk kararı, D4 sanal koro —
yayın kararı). Tam kapı geçti (2069 test + 7 skip). Cihazda görülmedi.

**2026-11-20 — Gece paketi (PERF-02, KEY-01, PLAN-01, TRACE-01, ECHO-SLOW-01):**
Ana ekran hesapları katalog paylaşımı + alıştırma durumu memo'su (aynı
sonuç); SkillPath ve koşullu kartlar anahtarlı; plan ekranında seçilen süre
kaydı beklemeden Bugün'e geçer; "Söyle" sonucunda puansız perde izi (ses
saklanmaz); ezgi tekrarında yarım hızda "Yavaş dinle" (yalnız dinleme, sınavda
gizli, tur başlarken ve ekrandan çıkınca durur). Tam kapı geçti (2042 test + 7 skip). Cihazda
görülmedi. "Kaydını dinle" kullanıcı kararıyla aynı gün LISTEN-01 olarak
yapıldı (yukarıda).

**2026-11-20 — RANGE-01 "Söyle" kartı ölçülen aralıkta:** Derslerdeki
puansız söyleme kartının hedefi artık aralık testinin sonucuna göre tam
oktavla kayar (nota aynı); kartta "Aralığına göre bir oktav aşağıda" yazar.
Aralık testi yoksa davranış değişmez; dinleme soruları ve pes/tiz bölge
alıştırmalarının çalınan sesleri değişmez. Ezgi tekrarı zaten ölçülen aralığı
kullanıyordu. Tam kapı geçti (2033 test + 7 skip). Cihazda görülmedi.
**Karar bekliyor:** sınavdaki ezgi adımı da öğrencinin aralığına kaydırılıyor;
"sınavda transpoze yardımı yok" ilkesiyle çelişiyor.

**2026-11-20 — STRAT-05 gelir sıralı rakip analizi (yalnız belge):** Tahmini
gelire göre 10 ses/vokal uygulaması ve ortak özellikleri
[RAKIP_GELIR_OZELLIK_ANALIZI_2026-11-20.md](./docs/product/RAKIP_GELIR_OZELLIK_ANALIZI_2026-11-20.md)'de.
Gerçek MRR yayımlanmıyor; rakamlar tahmin aracı/şirket beyanı. Önerilen sıra:
aralık testi → kişiselleştirme, ders sonu kaydını dinleme, vokal ısınma,
ezgide yavaşlatma, uzun vadede koro düeti. Kod değişmedi; kullanıcı kararı bekliyor.

**2026-11-20 — PERF-01 Bugün/Gelişim sekme yenilemesi:** Sekme seçimi artık
değişen anahtarla iki sekmeyi baştan kurmuyor; yalnız seçilen sekme geçmişi
yeniden okur, durumunu korur. Kayıtlı günlük süre ilk yüklemeye girer (ikinci
okuma yok); plan ekranında seçilen süre kapanınca Bugün'e yansır (önceden
eski süre kalıyordu). 3 yeni test eski kodda kırmızı, yeni kodda yeşil.
STRAT-04c ile birlikte tam kapı geçti (2022 test + 7 skip). Açık: yeniden yüklemede iskelet/kaydırma sıfırlanması (ürün kararı),
ağır domain hesaplarının tekrarı, liste anahtarları.

**2026-11-20 — STRAT-04c:** Egzersizler sekmesi tasarım 2: başta
"Kaldığın yer" hero kartı, ders yolları renkli 2 sütunlu ızgara, vadesi gelen
tekrar kartları ayrı altın karo; Kulak ve Solfej en üstte. Tam kod kapısı
geçti (2022 test + 7 skip); cihazda görülmedi.

**2026-11-19 — STRAT-04b:** Erişilebilirlik denetimindeki Gelişim
"Rozetler" kontrast kırmızısı, stok kontrolün 4 px'lik örneğinin sekme çubuğu
kenarlığına taşmasıydı; test yardımcısı düzeltildi, uygulama değişmedi. Tam
kod kapısı geçiyor (2015 test + 7 skip); cihaz/ses/eğitim kapıları ayrı.

**2026-11-19 — STRAT-04a tasarım düzeltmeleri:** Konservatuvar hedefi
onboarding'de 2. sırada; yeni kullanıcıya sıfır seri kartı yok; ders sonu
"BU TURDA/PUANSIZ" dili; beceri sayfasında basamak içeriği ve ayrı Premium
işareti; kilit sayfası basamak önizlemesi. Kapı ve satış kapalı. Tam kapıda
önceden var olan erişilebilirlik kontrast kırmızısı açık (Gelişim "Rozetler").

**2026-11-19 — STRAT-04 analiz (yalnız belge):** Tasarım, Premium ayrımı,
müfredat derinliği ve eksikler
[UX_PREMIUM_MUFREDAT_ANALIZI_2026-11-19.md](./docs/product/UX_PREMIUM_MUFREDAT_ANALIZI_2026-11-19.md)'de.
Ana bulgu: 128 ders durağı 5–9 haftada biter; 9–12 aylık sınav hazırlığı için
mod çarpanıyla ≈300–400 durak öneriliyor. K1–K10 kararları kullanıcıda; kod,
kapı ve fiyat değişmedi.

**2026-11-19 — GROW-04b ders sonucu yargısız dil dilimi:** Çekirdek ders
sonucunda çoklu karışıklık artık “hata/mistake” diye etiketlenmiyor; kaç ses
ayrımının karıştığını gözleme dayalı biçimde söylüyor. Kısa tekrar eyleminin
erişilebilir etiketi de “yanlışlar/misses” yerine “karışanlar/mix-ups” oldu.
Deterministik doğru sayısı, yüzde, %80 ara-durak kapısı, kayıt ve ilerleme
kuralları değişmedi. Yeni çoklu-karışıklık ve eylem etiketi regresyonlarıyla
sonuç dili **8/8**, route/gate/celebration dahil hedefli paket **49/49** geçti.
İlk koşudaki tek test hatası ürün davranışı değil, erişilebilir etiketi birleşmiş
semantics ağacında arayan test yöntemiydi; doğrudan widget sözleşmesine
daraltıldı. Analyze ve diff temiz. Bu kod kapısı motive edici algıyı veya
pedagojik kabulü kanıtlamaz: gerçek öğrenci/eğitimci UXR-01 ve ürün genelindeki
kalan yüzey taraması açıktır.

**2026-11-19 — CHOIR-B9a AAC küçülme kapısı:** Mevcut yerel
AAC-LC/M4A hattı artık yalnız çıktı WAV kaynağından gerçekten küçükse M4A'yı
yükleme ve cihazda tutma yoluna alıyor. Platform codec'i başarı dönse bile boş,
eşit veya daha büyük çıktı “sıkıştırma” sayılmıyor; geçici M4A silinip kayıpsız
WAV fallback korunuyor. Yeni fake-codec regresyonuyla hedefli koro paketi
**14/14**, tam Flutter **2008 geçti + 7 opt-in atlandı**; analyze ve diff
temiz. GROWTH_ROADMAP'teki AAC kod maddesi,
daha önceki CHOIR-B9 iOS simülatör entegrasyonu ve Android derleme kanıtıyla
eşlendi. Android gerçek cihaz codec/kalite, gerçek şarkı, gerçek Drive yüklemesi
ve eski WAV migration'ı hâlâ dış QA kapılarıdır; bunlar tamamlanmış sayılmadı.

**2026-11-19 — GROW-02c doğrulanmış app-link/QR kapısı:** Paylaşım kartına
link ve QR üretme yolu eklendi ancak fail-closed: yalnız HTTPS `/range`,
query/fragment/user-info taşımayan ve AASA + `assetlinks.json` doğrulama
referansı bulunan yapılandırma yayınlanabiliyor. Eksik, bozuk veya yalnız URL
verilmiş yapılandırma kartta, QR'da ve paylaşım metninde görünmüyor. Üretimde
henüz doğrulanmış domain olmadığı için varsayılan davranış linksiz; sahte link
eklenmedi. Linkli 9:16 kart taşma vermeyecek boyuta indirildi ve QR erişilebilir
görsel etiketi taşıyor. Aynı turda ilk karede zaten çalan `ListenDisc`in
`MediaQuery`yi `initState` sırasında okuma hatası kapatıldı. Final hedefli
**25/25**, analyze/format temiz. Tam Flutter ikinci koşu 0 hata verdi
(machine: hidden harness olayları dahil 2261 success, 7 opt-in skip); son
environment wiring'i ayrıca hedefli pakette geçti. Gerçek domain, AASA,
assetlinks, iOS/Android açılışı ve fiziksel QR taraması dış kapı; GROWTH link
maddesi tamamlanmadı.

**2026-11-20 — MASCOT-06 Alkışla ritimde alkışlayan kuş:** "Dinle"
adımında eller yerine `ClapBird` referansı çalar (kanatlar her onset'te
birleşir); sıra öğrenciye geçince eller döner. Saat: `_go` ticker'ı
`ValueNotifier<Duration>` ile besler. Referans sesin başına `clapLeadInMs`
(~292 ms, bir tam kanat hazırlığı) sessizlik eklendi; puanlama ritmin kendi
onset'leriyle aynı (yalnız çalma kayması). Maskot kapalı veya Hareketi
Azalt'ta eller kalır; hazır ipucu "Kuş alkışlar…" olur. Testler lead-in'e
göre güncellendi, yeni entegrasyon testi ilk üç onset'te temas karesini
doğrular. `quality_check` 2090 geçti, 7 atlandı. Simülatörde maskot
geçici açılıp gerçek ekranda alkış gözle görüldü, sonra ayar eski haline
(kapalı) döndü. **Sınır:** gerçek cihazda ses–görüntü senkronu ve
oynatıcı gecikmesi ölçülmedi.

**2026-11-20 — MASCOT-05 Masko klip seti + tekrar kullanılabilir alkış:**
Kullanıcı onayıyla Masko'da $4,375 (kalan $6,25): mikrofonsuz poz
("Ready stance") + 6 klip. Eski Kling klipleri (01–04, oturan eski kuş)
aynı dosya adlarıyla yenisiyle değişti: tekrar dene, doğru, sıra sende
(mikrofonu uzatır), dinliyor; yeni `07_celebrate` oturum sonu ve ses
aralığı sonucunda `playClip: true` ile oynar (yalnız ölçülmüş sonuçta;
ölçümsüz `progress` değişmedi). Kutlama klibi zıplama yüzünden %6,5 küçük
(script uyarısı). **Alkış:** Masko tek alkış istenmesine rağmen 3–4 küçük
çarpma üretti; temiz kapanış (kare 5–12) ileri+geri oynatılarak tek temaslı
`06_clap.webp` (24 fps, 15 kare, temas = 7, ilk = son poz) yapıldı.
`ClapTimeline` (saf, test edilmiş) her onset'te temas karesini gösterir,
yavaş tempoda dinlenir, hızlıda kanatları kısmen açar, ilk vuruşu asla
geciktirmez. `ClapBird(onsetsMs:, clock:)` / `ClapBird.fromGaps([...])`
ses saatine bağlanabilir; Maskot kapalıysa yok, Hareketi Azalt'ta sabit.
`mascot_preview`'da 4 ritim. `quality_check` geçti (2089 test, 7 atlandı);
simülatörde önizleme gözle kontrol edildi. **Sınır:** still poz PNG'leri (sarki/dinle/kupa)
hâlâ eski oturan kuş, Hareketi Azalt'ta fark görünür; gerçek cihaz yok.

**2026-11-20 — MASCOT-04 Masko "merhaba" klibi:** Kullanıcının düzeltilmiş
maskotu (Masko'da yeni "LoveBird", mikrofonlu; eski yanlış "lovebird"
kullanılmadı) Masko MCP ile 3 sn, tek seferlik, şeffaf "Wave hello" klibi
oldu (kullanıcı onayıyla $0,75; hesapta $0,25 kaldı, bir sonraki klip için
kredi gerekir). Şeffaf WebM → kareler → `assets/mascot/anim_src/05_hello.webp`
→ `tool/mascot_clips.sh` → `assets/mascot/anim/05_hello.webp` (37 kare,
12 fps, 399 KB, zoom uyarısı yok). `MascotClip.hello`,
`MascotState.welcome` artık bu klibi taşır; giriş "hazır" sayfası
(`onboarding_flow.dart`) `still: true` yerine `playClip: true` ile klibi
bir kez oynatır, Hareketi Azalt'ta still `sarki` pozu kalır. Sohbet balonu
ve halka gibi `phase` kullanan welcome yerleri değişmedi. Masko player
Flutter'da yok, eklenmedi. `dart tool/quality_check.dart` geçti (2070 test,
7 atlandı). **Sınır:** cihazda/simülatörde oynatma ve `mascot_preview`
gözle kontrolü yapılmadı; kontak sayfası gözle kontrol edildi. Masko
dosyaları özel; kalıcı link/yayın yok.

**2026-11-19 — MASCOT-03 maskot klip dönüştürme hattı:** `tool/mascot_clips.sh`
(ffmpeg + img2webp) AI kliplerini tek formata getirir: 320 px kare tuval, ilk
kare dinlenme pozuna göre aynı kuş boyu (%80) ve aynı ayak taban çizgisi
(%97), 12 fps, lossy q70. Dört klip 4,49 MB → 1,83 MB; orijinaller
`assets/mascot/anim_src/` (bundle'a girmez). Kontak sayfası ve açık zemin
üstünde kenar gözle kontrol edildi; `mascot_clip_test` geçti. Cihazda oynatma
ve tam suite bu adımda koşulmadı.

**2026-11-19 — MASCOT-02 merkezi maskot kataloğu + "Maskotu göster":**
Maskot artık `mascot_catalog.dart` içindeki durum→görsel tablosundan geliyor;
Ayarlar'da `Maskotu göster` anahtarı (varsayılan açık, eski kayıtlar açık)
tüm ekranlarda canlı etkili, kapalıyken yer/animasyon/semantik bırakmıyor.
Hareketi Azalt ayrı tercih (still poz). `MascotClipView` Hareketi Azalt hatası
düzeltildi. Tam kapı geçti (format/analyze temiz, 2007 test + 7 atlandı); kalan sınırlar IMPLEMENTATION_LOG.md'de:
gerçek cihaz, VoiceOver, büyük yazı ve tüm dersin maskotsuz gezilmesi açık.

**2026-11-18 — GROW-04a aralık sonucu motive edici dil dilimi:** Aralık
sonucundaki eşleme değeri artık `Eşleme göstergesi` olarak adlandırılıyor;
kartın ana yüzünden “tipik”, “dar”, “ortalamanın altında/üstünde” etiketleri
kaldırıldı. Yerine ölçülen yarım ses genişliği ile gün, ortam ve ses rahatlığı
bağlamı gösteriliyor. Kişisel karşılaştırma yalnız cihazdaki önceki ölçümler
olarak açıklanıyor; paylaşım kartı göstergenin ses tipi veya yetenek olmadığını
açıkça söylüyor. Yanlış oktav ve sent sapması geri bildirimi de yargı yerine
denemenin aralığa eklenmediğini ve düzeltme yönünü anlatıyor. Deterministik
hesap, tolerans, kayıt ve başarı yazımı değişmedi. Hedefli **26/26**, tam
Flutter machine sonucu **2234 geçti + 7 opt-in atlandı**; analyze ve format
temiz. Fiziksel cihaz/öğrenci algısı ve ürün genelindeki bütün skor dili için
UXR-01 kabulü açık; G1 skor dili bütünü tamamlanmadı.

**2026-11-18 — MASCOT-01 ilk maskot animasyonları (prototip):** Aralık
testinde maskot artık sıra şarkıcıya geçince Kling ile üretilmiş şeffaf
"sıra sende" klibini, açık bir kaçırmadan sonra (yalnız `RangeMatch.missed`)
"kulaklığı kaldırma" klibini bir kez oynatıyor; puan ve yargı değişmedi. Klip
testleri **4/4**, tam Flutter **1983 geçti + 7 opt-in atlandı**, analyze
temiz. Klipler simülatör galerisinde şeffaf ve doğru oynuyor; ilk kare
önbelleği sayesinde yeniden oynatmada boşluk kalmadı. Aralık ekranı canlı
görülmedi. 02/04 AI klipleri
üretilmedi (Weave ücretli plan gerekiyor); durum makinesi ve gerçek cihaz QA
açık.

**2026-11-18 — GROW-03a onboarding sonrası aralık kancası:** İlk kurulumun
Hazır ekranında birincil eylem artık `Ses aralığını bul`; kurulum güvenle
tamamlandıktan sonra mevcut `RangeTestScreen` açılıyor. Mikrofon izni bu
geçişte istenmiyor, yalnız test içindeki açık `Başla` eyleminde isteniyor;
geri dönüş Bugün ekranına gidiyor ve test tamamlanmadıysa aralık/başarı
yazılmıyor. Seviye testi, ilk çalışma ve ana sayfa ikincil çıkışları korundu.
Yeni kanca, TR/EN görünürlük, erişilebilirlik profilleri ve aralık regresyonu
dahil hedefli **71/71**; tam Flutter **1979 geçti + 7 opt-in atlandı**;
analyze temiz. Dekoratif `LiveMascot` dokunma alanı görseli bozmadan semantik
ağaçtan çıkarıldı. Bu paket açılıştan doğrudan 60 saniyelik sonuç akışı,
fiziksel cihaz mikrofon doğruluğu, gerçek süre ölçümü veya onboarding dönüşüm
kanıtı değildir; GROW-03 bütünü açık.

**2026-11-18 — GROW-02b opt-in yerel paylaşım funnel çekirdeği:** Aralık sonuç
kartının açılması ve açık paylaş düğmesine basılması, yalnız araştırma izni
verilmişse yerel `ResearchLog` içinde iki ayrı, özelliksiz olay olarak
kaydediliyor. Olaylar sonuç, nota, puan, kimlik, kayıt veya serbest metin
taşımıyor; `shareRequested` yalnız niyettir, OS paylaşımının teslim edildiği
iddiası değildir. Şema/izin/persistence ve gerçek aralık akışı testli. Ana
karttaki kalıcı maskotu geçici rehber kuşu sanan eski test de kullanıcı
tasarımı korunarak `GuideCorner` kapsamına daraltıldı. Hedefli **37/37**, tam
Flutter **1974 geçti + 7 opt-in atlandı**, analyze ve diff temiz. Harici
analitik sağlayıcı, install→ödeme funnelı, gerçek paylaşım teslimi, app
linki/QR ve fiziksel cihaz QA açık; GROW-02 bütünü tamamlanmadı.

**2026-11-18 — GROW-02a güvenli aralık paylaşım kartı:** Aralık sonucu artık
9:16 yerel kart önizlemesi ve yalnız açık düğmeyle OS paylaşım yüzeyi sunuyor.
Kart yalnız düşük/yüksek nota, yarım ses ve deterministik eşleme puanını taşır;
ad, hesap, kayıt, ses tipi veya doğrulanmamış kullanıcı yüzdeliği taşımaz.
Rasterizasyon başarısızsa aynı sınırlı metne düşer. Snapshot sınırları,
claim-minimizasyonu, 9:16 oranı, paylaşmadan gönderim olmaması ve gerçek sonuç
ekranı bağlantısı testli; hedefli **32/32**, tam Flutter **1972 geçti + 7
opt-in atlandı**, analyze ve bu paketin formatı temiz. Tam kalite komutu bu
paket dışındaki mevcut `range_board_screen.dart`, `onboarding_flow.dart` ve
`kit.dart` format farkında durdu; kullanıcı değişiklikleri korunarak bunlar
yeniden biçimlendirilmedi. App linki/QR, doğrulanmış cohort yüzdeliği, fiziksel
cihaz PNG/share-sheet QA ve paylaşım funnel analitiği açık; kart bunları
tamamlanmış göstermez.

**2026-11-18 — PAY-02f Play RTDN OIDC kimliği:** Pub/Sub push URL'sindeki
paylaşılan `?secret=` kaldırıldı. Uç artık Google JWKS ile RS256 imzayı,
Google issuer'ını, exact audience'ı, en çok 1 saatlik token yaşını, exact
kullanıcı-yönetimli push servis hesabı e-postasını ve `email_verified=true`
claim'ini doğruluyor; eksik yapılandırma 503, kimlik uyuşmazlığı 403 ile
fail-closed. Özel anahtar Supabase'e girmez. Gerçek/lokal RSA imza, yanlış
anahtar/audience/issuer/e-posta/süre ve legacy query-secret senaryoları dahil
OIDC **5/5**, tüm ağsız Edge **61/61** geçti; Deno fmt/check ve diff temiz.
Google Cloud IAM/Pub/Sub yapılandırması, hosted JWKS erişimi, test bildirimi ve
deploy kullanıcı yetkisi gerektiren dış kapılardır; gerçek RTDN teslimi henüz
kanıtlanmadı.

**2026-11-17 — PAY-02e Sandbox/canlı yetki ayrımı:** Abonelik deployment'ı
artık tek bir mağaza ortamı kabul ediyor; migration varsayılanı fail-closed
`Production`. `verify-subscription` ortamı sahiplik/yazımdan önce reddediyor,
`is_premium` aynı ayarı yeniden denetlediği için eski, bildirimle gelen veya
yarışan Sandbox satırı canlı Premium açamıyor. Ayrı test projesi açıkça
`Sandbox` yapılabilir; iki ortam aynı anda yetki vermez. Üyelik ekranı ortam
uyuşmazlığını TR/EN açıklıyor. Core **17/17**, üyelik+contract **15/15**, tüm
ağsız Edge **57/57**, yerel-stack Edge **7/7**; kalite kapısı format **569/0**,
analyze temiz, **1969 test geçti ve 7 opt-in test atlandı**. Yerel veritabanı
migration'lardan sıfırlandı; subscriptions pgTAP **37/37**, tüm pgTAP
**221/221** geçti. Bunlar ayrı Supabase sandbox projesi, gerçek StoreKit/Play
sandbox, deploy veya cihaz kanıtı değildir; ödeme kod bulgusu kalmadı,
mağaza/deploy/cihaz/hukuk dış kapıları açık.

**2026-11-17 — GROWTH-00 büyüme roadmap'i eklendi:** [`GROWTH_ROADMAP.md`](./GROWTH_ROADMAP.md)
12 ayda $100K MRR hedefiyle G0 (odak) → G1 (viral MVP: onboarding = aralık
testi, paylaşım kartı, paywall, analitik, ±20 cent doğruluk kapısı) → G2
(elde tutma) → G3 (dağıtım) → G4 (ölçekleme) fazlarını ve karar kapılarını
tanımlar; çakışmada büyüme kapıları bu dokümanın önüne geçer. Yalnız plan;
kod değişikliği yok, sayılar varsayım.

**2026-11-17 — PAY-02d Play voided restore kapısı:** Play iade/chargeback
RTDN'i artık yalnız mevcut aboneliği `revoked` yapmıyor; yüksek entropili
purchase token'ın SHA-256 özetini kullanıcı hesabından bağımsız kalıcı
`play_voided_purchases` tombstone'una atomik yazar. Restore/sync ön kontrolü
403 `purchase_voided`; RTDN ile doğrulama yarışırsa DB trigger'ı upsert'i
`revoked` tutar ve Edge kalıcı satır durumunu döndürür. Ham RTDN gövdesi
saklanmaz; iade edilmiş restore için üyelik ekranı TR/EN açıklama gösterir.
Hedefli subscription core **16/16**, üyelik+contract **13/13**; tüm ağsız
Edge **56/56**; kalite kapısı format **569/0**, analyze temiz, **1967 test
geçti ve 7 opt-in test atlandı**. pgTAP planı 31'e çıkarıldı ama
Docker kapalı olduğundan gerçek PostgreSQL'de çalışmadı; RTDN/Play sandbox,
deploy ve cihaz kapıları açık.

**2026-11-17 — CONSENT-01b alıcı bazlı e-posta kötüye kullanım sınırı:**
Veli onayı gönderimi artık hesap başına 3/gün sınırına ek olarak aynı alıcıya
farklı hesaplardan toplam **6/gün** ve 60 sn bekleme uygular. Adres veritabanına
yazılmaz: gün + normalize adres, ayrı `CONSENT_RATE_LIMIT_SECRET` ile
HMAC-SHA256 yapılır; günlük anahtar ertesi gün değişir ve eski sayaçlar
fırsatçı temizlenir. SQL satır kilidi yarışları kapatır; Edge hata sözleşmesi
`recipient_cooldown`/`recipient_daily_limit` içerir. Hedefli **10 Deno + 2
Dart test geçti**; tüm ağsız Edge paketi **54/54**, kalite kapısı format
**569/0**, analyze temiz, **1965 test geçti ve 7 opt-in test atlandı**.
Migration/pgTAP Docker kapalı olduğundan gerçek PostgreSQL'de, Resend teslimi
ve hosted function canlıda doğrulanmadı; deploy/sır girişi yok.

**2026-11-17 — PAY-02c Premium helper yetki daraltması:**
`is_premium(uuid)` doğrudan RPC yürütmesi authenticated rolden kaldırıldı;
yalnız service_role çağırabilir. Mobil istemcinin tek yüzeyi olan
`my_entitlement()` kendi `auth.uid()` değeri için açık kalır ve security-definer
içinden helper'ı kullanır. pgTAP planına başka hesabın UUID'sini sorgulama
reddi, Flutter'a migration grant sözleşme testi eklendi. Hedefli **45 Dart +
20 Deno test geçti**; tam kapı format **568/0**, analyze temiz, **1964 test
geçti ve 7 opt-in test atlandı**. Docker kapalı olduğundan yeni pgTAP testi
gerçek PostgreSQL'de çalıştırılmadı; migration/deploy/sandbox/cihaz açık.

**2026-11-17 — PAY-02b abonelik sahipliği ve onay sonrası bağlama:** İki orta
inceleme bulgusu kapandı. Token'sız Apple işlemi artık ilk talep edene
bağlanmıyor (`transaction_missing_account_token`; yalnız mevcut sahip
yeniler, Play değişmedi). Veli onayı/doğum yılı yüzünden reddedilen mağaza
işlemi, kapı açılınca `syncOwned()` ile pencere açmadan bir kez bağlanıyor;
sunucu onay kapısı gevşetilmedi. Deno 53 geçti; tam kapı format 567/0,
analyze temiz, **1963 test geçti** (7 opt-in atlandı).
Açık: düşük bulgular, pgTAP, StoreKit/Play sandbox, cihaz; migration canlıya
yalnız onay akışlı sürümden sonra (`PARENTAL_CONSENT.md`).

**2026-11-16 — CONSENT-01a hesap değişimi yarış kapısı:**
`AccountConsentController` yenileme ve veli e-postası yanıtlarını artık exact
hesap revizyonuna bağlıyor. Eski hesabın bekleyen yenilemesi yeni hesabın ilk
yenilemesini bloke etmiyor; eski hesaptan geç dönen veli e-postası sonucu,
maskeli adresi veya cooldown'ı yeni hesaba yazamıyor. İki hesap-geçişi
regresyonu eklendi; consent + Premium + koro akışlarında hedefli **32 test
geçti**. Tam kapı format **567/0**, analyze temiz, **1956 test geçti ve 7
opt-in test atlandı**. Bu gerçek Supabase/Resend, migration, sandbox veya cihaz
doğrulaması değildir; dış kapılar açık.

**2026-11-16 — CI-01 + PAY-02a + CONSENT-01 (diamond-dogs tarama kararları):**
Tarama karnesi `docs/diamond-dogs/` (5 kırmızı alan). Kararlar: ilk kullanıcı
kendi koro, davetli kapalı beta, opt-in telemetri + crash, Apple/Google girişi,
push + CI, domain işi donduruldu. Yapılan: dal `origin/ios-kalite-denetimi`'ye
push'landı (upstream ayarlı). `.github/workflows/quality.yml` (macOS, Flutter
3.44.4, `quality_check --fetch`) yazıldı; commit'lenmediği için henüz hosted
run yok. Ödeme Rotori `main`'den taşındı: `in_app_purchase` 3.3.0, iOS
`premium_monthly`/`premium_yearly`, Play `premium`; `TrainerStore.hasPro`
yalnız sunucuda doğrulanmış `my_entitlement()`'tan, bellekte. Supabase:
`20261116120000_subscriptions.sql`, `verify-subscription`, iki bildirim
fonksiyonu. Veli onayı: `20261116130000_parental_consent.sql`,
`parent-consent` fonksiyonu, `site/veli-onayi.html`, istemcide yıl seçici /
13 altı engel / veli e-postası / bekleme ekranı; koro ve satın alma kapıları.
Kalite kapısı geçti: 1954 test + 7 skip; Deno 51 geçti. **Doğrulanmadı:**
SQL migration ve pgTAP hiç çalıştırılmadı (Docker kapalı), StoreKit/Play
sandbox, Resend e-postası, hosted fonksiyonlar, cihaz. Deploy, sır, mağaza
ürünü yok. `ProPlan.salesEnabled` (yeni, üyelik ekranı satmaz) ve `gateEnabled` kapalı. Migration push'lanınca doğum yılı
beyan etmemiş mevcut hesaplar koro kuramaz/katılamaz: önce bu istemci
yayınlanmalı. Gizlilik politikası doğum yılı/veli e-postası/abonelik için
güncellenmedi; KVKK hukuk görüşü bekliyor. Commit yok.

**2026-11-16 — iOS IPA 1.0.30+30:** `pubspec.yaml` 1.0.29+29 → 1.0.30+30;
önceki IPA `build/ios/ipa-1.0.29+29/`. Kaynak `74330c8` (PRO-LESSON-01,
CLAP-MERGE-01, HUM-06a8/a9, ADR-043) + commit'lenmemiş REV-01 belgeleri ve
SOC-01a dosyaları. Kalite kapısı geçti (1860 test, 7 skip). `flutter build
ipa --release` exit 0; `build/ios/ipa/Vocalart.ipa` 36950063 byte, SHA-256
`114f43466fd577b9c6f6d1eba5017921da2eb04e0b4378f4ddafc21cc97b9c9f`.
`verify_ios_ipa.py` geçti (1.0.30 / 30, imza doğrulandı, ekip L3Z9U2B39K).
Premium kapısı kapalı. Upload, TestFlight ve fiziksel cihaz denemesi
yapılmadı; commit/push yok.

**2026-11-16 — REV-01 ek gelir paketleri (yalnız belge):** `PRODUCT_SPEC.md`
"Ek gelir paketleri" bölümü: Türkiye — (1) kurum lisansı (kurs/dershane/
güzel sanatlar lisesi, öğrenci başına yıllık, TEACH-01 temeli), (2) yenilenmeyen
sınav dönemi paketi, (3) Plus tek seferlik eğitimci değerlendirmesi, (4)
makam/usul paketi; Dünya — (5) ABRSM/Trinity/RCM formatına uygun kulak
paketleri (marka/içerik kullanmadan, hukuk kontrolü), (6) uluslararası koro
paketi, (7) aksak ritim paketi. Reklam, ömür boyu satın alma ve lisanslı şarkı
önerilmedi. Yön ve öncelik; fiyat/ürün/satış kararı değil, talep ölçülmedi.
Ön koşul PAY-02. Kod değişmedi. Commit yok.

**2026-11-16 — PRICE-01b Premium ₺99 / ₺599,99 ve koro başına paket (yalnız
belge):** Kullanıcı kararıyla ADR-043 güncellendi: Türkiye vitrininde aylık
**₺99**, yıllık **₺599,99** (≈ ₺50/ay), 7 gün deneme yalnız yıllıkta. Koro
paketi Premium'dan ayrı, **koro başına**, şef öder; onaylı koristler ek
ödemesiz; fiyat pilot sonrası (≈ ₺399/ay/koro yalnız hipotez). Kaba net aylık
≈ ₺70; ücretli edinimde katkı sıfıra yaklaşır. Kod değişmedi, kapı kapalı,
mağaza/ödeme yok; TRY basamakları ve vergi doğrulanmadı.

**2026-11-16 — SOC-01a opt-in exact cohort karşılaştırma sınırı:** Yeni
`peer_comparison.dart`, açık rıza sürümü + UTC karar zamanı + güvenli takma ad
ile tek bir gerçek ölçümü küçültülmüş contribution'a çevirir. Contribution
session/target/measurements/errors/timestamp/raw audio taşımaz; skor integer
baz puana yuvarlanır. Cohort exercise/skill/mod/zorluk/content/scoring/source/
analyzer alanlarında exact eşleşir. Mock, sentetik, unverified, geçersiz veya
ölçülmemiş sonuçlar ve **ses aralığı sıralaması** kesin reddedilir. En az 10
farklı participant+alias yoksa board hiçbir entry açmaz; hazır board skor ve
alias ile deterministik sıralanır, eşitlik aynı rank'i paylaşır. Gateway gerçek
hesap/moderasyon/backend yokken fail-closed. **10 yeni test**, result/cohort
regresyonlarıyla hedefli **23 test geçti**; analyze temiz. Bu yerel preview
gerçek leaderboard, adil ranking, anti-cheat, kimlik veya yayın kanıtı değildir.
Tam kapı format **550/0**, analyze temiz, **1860 test geçti ve 7 opt-in test
atlandı**.

**2026-11-16 — PRICE-01 Premium aylık/yıllık fiyat kararı (yalnız belge):**
ADR-043: Premium aylık **₺249,99**, yıllık **₺1.499,99** (≈ ₺125/ay, ≈ %50
indirim), 7 gün ücretsiz deneme yalnız yıllıkta; 3 aylık sınav paketi ilk
satışta yok, Plus ayrı ve pilot sonrası. Fiyatlar mağaza TRY basamaklarına
yuvarlanacak (doğrulanmadı); KDV/komisyon varsayımı vergi/mağaza doğrulaması
ister. Satın alma altyapısı (RevenueCat önerisi vs Supabase doğrulama) karara
bağlanmadı. Kod değişmedi: fiyat, ürün kimliği, satın alma, hak yok;
`gateEnabled` kapalı. Sıra: mağaza ürünleri → PAY-02 → üyelik ekranı →
ADR-042 açıkları → sandbox → kapı. Commit yok.

**2026-11-16 — PRO-LESSON-01 Premium = derslerin devamı (kod + test, kapı
kapalı):** ADR-042 ile her becerinin ilk basamağı ücretsiz, sonrası Premium.
Kural `ProPlan`'da (`ProFeature.lessonPath`), kilit `LessonFlow` girişinde,
açıklama `ProLockScreen`'de; ders listesi ve üyelik sayfası metni güncellendi.
`ProPlan.gateEnabled = false` değişmedi: **bugün hiçbir şey kilitli değil**.
13 yeni test; tam kapı format **548/0**, analyze temiz, **1850 test geçti ve
7 opt-in test atlandı**. Satın alma/fiyat/hak doğrulaması (PAY-01/02) yok;
kapı onlarsız açılmamalı. Kilitli ekranlar cihazda görülmedi, haftalık kişisel
program yapılmadı; ücretsiz sınırı kullanıcı onayladı. Commit yok.

**2026-11-16 — TEACH-01a3 bounded yerel sınıf taslak store'u:** Yeni
`classroom_draft_store.dart`, TEACH-01 görev ve küçültülmüş haftalık rapor
codec payload'larını yalnız cihaz içi bounded bellekte tutar. Exact
idempotency replay aynı sonucu verir; aynı anahtarın farklı draft/payload için
kullanımı ve aynı assignment/report token'ının değiştirilmesi fail-closed.
Draft/command kapasitesi dolunca eviction yapılmaz. Okuma, çağıranın güncel
exact membership snapshot'ını ve UTC zamanı ister; sonradan revoke edilmiş,
süresi bitmiş veya başka üyeliğe ait draft görünmez. Temizleme token'a değil
class/educator/learner/consent/access dahil exact üyelik kimliğine bağlıdır ve
draftlarla replay kayıtlarını birlikte kaldırır. **10 yeni store testi**,
contract+codec regresyonlarıyla hedefli **27 test geçti**; analyze temiz. Bu
in-memory store için tam kapı format **546/0**, analyze temiz, **1837 test
geçti ve 7 opt-in test atlandı**. Store durable/encrypted/authenticated
değildir, publication outbox veya öğretmene teslim kanıtı değildir;
TEACH-01b dış kapıları açık.

**2026-11-16 — TEACH-01a2 strict sınıf sözleşmesi codec'i:** Yeni
`classroom_contract_codec.dart`, özel görevi ve privacy-minimized haftalık
raporu üyelik/izin snapshot'ıyla birlikte şema v1 olarak kodlar. Exact root,
nested üyelik, payload ve aktivite alanları; UTC kronolojisi; 24 KiB bütçe;
token, sayaç ve enum doğrulaması restore sırasında fail-closed uygulanır.
Revocation restore edilir ve görev/rapor anından önceyse payload reddedilir;
başka üyeliğe bağlı nesne encode edilemez. Başlık, serbest metin, score, hata,
attempt, timestamp listesi veya ham ses codec sınırını geçmez. Bilinmeyen/eski
şema sessiz migrate edilmez; hata mesajı kaynak token'ı yansıtmaz. **9 yeni
codec testi**, sözleşme ve haftalık rapor regresyonlarıyla hedefli **22 test
geçti**; analyze temiz. Tam kapı format **544/0**, analyze temiz, **1827 test
geçti ve 7 opt-in test atlandı**. Bu codec authenticated kimlik, şifreleme,
imza, kalıcı storage, yayın veya teslim kanıtı değildir; TEACH-01b dış kapıları
açık.

**2026-11-16 — CLAP-MERGE-01 aksak ritim alkışla ritime birleşti (kod +
test):** Kullanıcı kararıyla Egzersizler'de yalnız "Alkışla ritim" var;
"Aksak ritim" kartı kaldırıldı (aksak kalıplar alkış merdiveninde). Alkış
sonucu artık ritim tekrarı/aksak metriklerini gösteriyor (zamanında/kaymış/
eksik-fazla, yakalama yüzdesi, ölçüm ayrıntısı: sapmalar, deneysel puan,
dinleme sayısı). Sıra sende ekranına "Bir kez daha dinle" eklendi (tur
puanlanmadan düşer). Rubrik ve tolerans değişmedi; ±10 ms "zamanında" bandı
mikrofon alkışı için dar, karar bekliyor. Gerçek cihazda denenmedi; commit yok.

**2026-11-16 — iOS IPA 1.0.29+29:** `pubspec.yaml` 1.0.28+28 → 1.0.29+29;
önceki IPA `build/ios/ipa-1.0.28+28/`. Kaynak: `ios-kalite-denetimi` dalı
`3269767` (LESSON-FLOW-02, DESIGN-16) + commit'lenmemiş DESIGN-17/17b
(tasarım dili, `DeckCard`, nota renkleri, basılabilen kartlar). Derlemeden önce
kalite kapısı geçti (çalışma ağacında 1817 test, 7 skip). Tanımlar önceki
derlemenin `Generated.xcconfig` değerinden (beta + SUPABASE_URL/KEY
publishable); geçici dosya derlemeden sonra silindi. `flutter build ipa
--release --dart-define-from-file=<…>
--export-options-plist=build/ios/ExportOptions-1.0.29.plist` exit 0.
`build/ios/ipa/Vocalart.ipa` 36953413 byte, SHA-256
`1af3378f6fbac0da509ea26976d58c96e73a545b7cbd5d3576ce1538af6273a3`.
`verify_ios_ipa.py` geçti (1.0.29 / 29, imza doğrulandı, ekip L3Z9U2B39K).
Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı; commit/push yok.

**2026-11-18 — DESIGN-20 "Hangisi Do?" tuş ekranı + giriş sayfası + maskot
yerleşimi (kod + test, cihazda denenmedi):** Kullanıcının görseline göre
"hangisi" sorusu ortalı hedefli başlık, "Do'yu dinle" hapı (yalnız derste),
fildişi A/B/C tuş paneli ve "B'yi seç" düğmesiyle yenilendi. Başlarken
sayfaları maskotlu hero kart, simgeli kartlar ve ipucu satırı aldı; maskot
`MascotBadge` ile tek ölçüde. Ses aralığı girişi adım kartlarına bölündü;
çocuk/yaşlı için ağır Türkçe terimler sadeleşti (sezgisel inceleme, gerçek
kullanıcı testi değil). Ders içi bilgi sayfaları (Anlat, yan yana, ara
durak) aynı `LessonHero` başlığını kullanır. 1.6x/2.0x yazıda 0 taşma. Tam
kapı geçti, 1993 test + 7 atlandı. 2026-11-19 (DESIGN-20b, kullanıcı kararı): gövde yazısı
`TT.body` 13 → 15 pt; 1.0x/1.6x/2.0x turda 0 taşma. DESIGN-21 (kullanıcı seçimi): dinleme düğmesi ilerleme halkalı sarı daire, tüm soru başlıkları ortalı, evet/hayır dersinde hedef çipi sesi çalar ve üst çip satırı sabit. DESIGN-22: üst mod geçişi tek iOS tarzı toggle, Egzersizler araması kaldırıldı; tam kapı 1996 test + 7 atlandı. DESIGN-23: soru başlığında maskot yok; doğru cevapta halka kapanır ve yeşil onay + kıvılcım; ilk denemede üst üste doğrular `StreakChip` ve şeride uçan +1 ile; Alkışla ritimde Dinle → Say → Alkışla şeridi, dört sayım noktası, geçişte yeşil onay ve seri çipi (ölçüm değişmedi; mikrofon algısı cihazda doğrulanmadı). DESIGN-23b: ezgi tekrarı ve ses sayısı da aynı seri çipini kullanır; eski afiş kaldırıldı. **Sınır:** cihaz/VoiceOver,
gerçek yaş grubu testi ve yeni metinlerin diğer dil çevirileri açık.

**2026-11-18 — DESIGN-19b UX düzeltme notları (kod + test, cihazda
denenmedi):** Kullanıcının "Harmonia UI/UX düzeltme notları"na göre. Bugün:
"Bugün N adım" ve adımlar tek çalışma kartında (maskot, süre, adımlar,
tamamlanma, tek altın düğme); ayrı adım listesi kalktı; seri/hafta kutuları
tek satır; açıklamalar kısaldı. Gelişim: üstte seviye kartı (seviye, toplam
XP, kalan XP, maskot, 10 px çubuk, "XP çalışma miktarı, müzikal yetenek
ölçümü değil"), altında soru/seri/aktif gün, sade 7 gün grafiği, rozet özeti
(bir kazanılan + sıradaki hedef; kazanma tarihi tutulmadığı için "son" denmez)
ve `BadgeCollectionScreen`. Yeni "Müzikal beceri haritası": dinleme
becerilerinde ilk deneme doğruluğu, en az 10 cevap yoksa "Yeterli veri yok"
(öneri kartıyla aynı eşik; rubrik değişmedi) + taslak ses aralığı. Soru
ekranında cevaptan sonra küçük maskot: doğruda şarkı, yanlışta kalp. Tam
kapı: format 0, analyze temiz, 1986 test + 7 atlandı. **Sınır:** notlardaki
beceri listesi kesik geldi; ritim/ezgi beceri olarak eklenmedi, rozet kazanma
ve seviye atlama maskot animasyonu eklenmedi, diğer ekranlar sırada.

**2026-11-18 — DESIGN-19 Figma "soft-wink" ilk dilim + MASCOT-02 klipler
(kod + test, cihazda denenmedi):** Kullanıcı `soft-wink-67389707.figma.site`
tasarımını istedi, önce birkaç sayfa. Ortak: `TC` kanvas #0E1B33, kart
#16294A, çizgi #2A4470; göz başlığı (`TT.crumb`, `TT.heroCaps`) mavi #4DA3FF;
`HeroCard` 120° lacivert→mavi, ince mavi çizgi, 18 köşe; alt çubukta seçili
sekme altın %12 hap. Yeni kit parçaları `StatTile`, `RowGroup`/`GroupRow`,
`TintIcon`, `SectionHead`, `PageGlow`. Bugün: tarih + "Merhaba, ad", seri ve
bu hafta kutuları, maskotlu hero içinde altın ana düğme, "Bugünün adımları"
gruplu listesi. Gelişim: son 7 gün soru grafiği (dakika ölçülmediği için soru),
seri/aktif gün kutuları, yuvarlak rozet rafı; "ölçüm değildir" uyarıları
korundu. MASCOT-02: Harmonia prototip paketinden `02_good_pitch` ve
`04_listen` eklendi; ses aralığı testinde piyano çalarken dinleme, sırada
şarkı, eşleşen notada huzurlu dinleme, kaçan notada yüz buruşturma; tek nota
kartında referans çalarken dinleme, hedef oktavda ölçülünce huzurlu klip.
Klip yalnız görüntü, skora girmez. Format 0 değişiklik, analyze temiz, tam test
1986 geçti + 7 atlandı. **Sınır:** Egzersizler, Koro, karşılama ve diğer
ekranlar henüz Figma'ya çevrilmedi; `DeckCard` sert gölgesi (DESIGN-17 kararı)
değişmedi; 4 sekmeli gezinme (Koro altta) uygulanmadı; klipler prototip
(alfa kenarları cihazda denetlenmeli). Commit yok.

**2026-11-18 — DESIGN-18 Okyanus teması + pozlu maskot (kod + test, cihazda
denenmedi):** Kullanıcı Okyanus paletini ve verdiği 9 pozlu mavi kuşu seçti.
`TC` belirteçleri koyu laciverte çevrildi, ad ve görevler korundu; altın
dolgu üstü yazı `TC.onSun`. `GuideBird` pozlu görsel oldu (`MascotPose`,
`assets/mascot/`), eski çizim yedek. Pozlar: karşılama/Bugün hero (kitap),
oturum sonu ve ses aralığı sonucu (kupa), ses aralığı girişi (dinleyen),
rehber köşesi (kalp). Mevcut animasyonlar (alkış, kutlama, nefes, orb, dalga,
parçacık, açılış) **silinmedi**; yalnız orb ve ışımalar yeni renklere
uyarlandı. `dart format` 0 değişiklik, analyze temiz; ekran turu 79 kare.
**Sınır:** Yalnız `trainer` tarafı ve ortak kit elden geçirildi; `lib/features`
altındaki eski ekranlar ve koro ekranlarının tek tek görsel denetimi yapılmadı,
elle yazılmış açık renkler kalmış olabilir. Açık tema yok. Pozlar tek üretimden
kesildi (kenar kalıntısı olabilir; "defter" pozu temiz kesilemediği için
kullanılmadı). Maskotun nefes, koro ve gelişim ekranlarındaki pozları ve
Flutter animasyonları (zıplama, sallanma, kalp atışı) **henüz yok**; HTML
denemesi `design-exports/yeni-karakter/`. Cihaz, VoiceOver ve kontrast ölçümü
yapılmadı.
  Ek (DESIGN-18b): Nefes başlığına `nefes`/`kupa`, Gelişim seviye kartına
  `buyume` pozu eklendi; analyze temiz, `test/trainer` geçti. Koro ekranları
  ve Flutter hareketleri hâlâ yok.
  Ek (DESIGN-18c): `LiveMascot` sonlu zıplama/sallanma/kalp atışı; Koro
  merkezi kartları poz aldı. Tam test geçti; cihaz/görsel ayar yok,
  `lib/choir` ekranları değişmedi.

**2026-11-16 — DESIGN-17b dokunulabilen kartlar deste kartı (kod + test):**
Kullanıcı kararıyla (sert gölge yalnız basılabilen kartta) `onTap` verilen
`AppCard` artık `DeckCard` çiziyor: Egzersizler ve Gelişim kategori satırları,
Hızlı egzersizler, beceri yolunda açık dersler ve ara duraklar, koro
satırları, ders içi çalma kartları gölgeli ve basılınca iniyor; kilitli
dersler ve durum kartları düz. Seçim satırları ve cevap seçenekleri
(onboarding hedef/koro/seviye, "Kaç ses duyuyorsun?", sesle tanıma A/B/C)
`lift: false` ile düz kaldı. `DeckCard` anlamsal düğümü `AppCard` kalıbına
çekildi (`MergeSemantics` yerine kapsayıcı düğüm): kart metniyle tek düğme,
içindeki `BigButton` ayrı düğüm. `deck_card_test` 5 → 7. Doğrulama:
`dart tool/quality_check.dart` format/analyze temiz; çalışma ağacında
**1817 test geçti, 7 opt-in atlandı** (başka oturumun commit'lenmemiş 21
testi dahil). Kişisel tur (78 kare) ve ilk kez koro turu (45 kare) gözle
incelendi; palet kalıntısı ya da okunmayan yazı yok. Açık: hızlı dokunuşta
iniş görünmeyebilir ve InkWell dalgası kalktı (cihazda denenecek); Ayarlar
satırları gölgesiz (ayrı karar). Commit/push yok.

**2026-11-16 — DESIGN-17 tasarım dili belgesi ve kit eklemeleri (kod + test):**
Kullanıcı isteğiyle "kart destesi" dili `docs/DESIGN_LANGUAGE.md` olarak
yazıldı: tek metafor (her ses bir kart), renk görevleri tablosu, durum kartı /
deste kartı ayrımı, liste kuralı, yazı, düğmeler, nota renkleri, beş ekran
kalıbı ve bugün kurala uymayan yerlerin ayrı listesi. Kit: yeni `DeckCard`
(sert kum gölgesi üstünde, basılıyken gölgesine iner; kutu yüksekliği
değişmez; azaltılmış harekette anlık; ekran okuyucuda metniyle tek düğme;
eylemsizken buton değil) ve `TC.notes`
(Do–Si yedi renk; karşılamadaki `noteTileColors` artık buradan okur). Nota
renkleri soru seçeneklerine ve soru klavyesine bağlanmadı; belgeye yasak
olarak yazıldı. `AppCard` renkli kart gölgelerindeki eski palet sabitleri
kaldırıldı; kit'teki DM Serif/Inter/lime/Figma açıklamaları düzeltildi.
Karşılama başlığı elle yazılmış DM Serif yerine `TT.serifTitle` (Manrope).
`DeckCard` henüz hiçbir ekranda kullanılmıyor. Kullanıcı kararı (2026-11-16):
sert gölge yalnız basılabilen kartta, durum kartı gölgesiz; DESIGN-16'daki
"gölgeli beyaz kartlar" ifadesinin yerine geçer. Dokunulabilen satırların
`DeckCard`'a taşınması sıradaki iş (belge §9). Yeni testler:
`deck_card_test` (5; ekran okuyucuda tek düğme dahil) ve `TOUR_DIR` ile kapılı `design_language_sheet_test`
(iki PNG vitrin). Doğrulama: `dart tool/quality_check.dart` format/analyze
temiz; çalışma ağacında **1815 test geçti, 7 opt-in atlandı** (başka oturumun
commit'lenmemiş 21 testi dahil). Ekran turunda yalnız karşılama karesi
değişti; 23/25/27/28/48 iki aynı kod koşusunda da farklı çıkıyor (zaman ya da
animasyon kaynaklı, bu işle ilgisiz). Referans tuvali bu oturumdan
okunamadı; belge kod ve turdan türetildi. Cihaz, karanlık mod, büyük yazı,
İngilizce bakılmadı. Commit/push yok.

**2026-11-16 — DESIGN-16 "kart destesi" görsel dili (kod + test):** Kullanıcı
kararıyla (tasarım 3 · Kart destesi) tüm uygulama yeni palete geçti: krem
zemin (#FFF6E5), canlı mor (#6C3BFF) hero ve birincil düğmeler, sarı çağrı
düğmesi (#FFE14D, mürekkep yazı), turuncu tur ilerlemesi, kum rengi sert
gölgeli beyaz kartlar, başlıklarda Manrope ExtraBold. `kit.dart` (TC renkleri,
TT başlıkları, ProgressBar, AppCard), soru ekranı (dinleme düğmesi deste
üstünde ses kartı, turuncu ilerleme şeridi, seçenek düğmeleri), Bugün ve
Ayarlar yenilendi. Bugün üst geçişi krem → sarı yerine düz krem: "yatay"
erişilebilirlik profilinde alt başlık kontrastı 1.01'e düşüyordu. `lib/trainer`
ve `lib/choir` içindeki eski pastel elle renkler belirtece bağlandı: yeni
`TC.deckFills` (lavanta/mercan/sarı) Egzersizler, Gelişim ve Bugün adım
kutularında; yeni `TC.greenSoft` tamamlanan ders ve hazır kayıt bandında;
`TC.heroMuted`, `TC.coralSoft`, `TC.line`, `TC.ink`, `TC.teal`, `TC.primarySoft`
diğer yerlerde. Maskot, küre, alkış sahnesi gibi çizim renklerine dokunulmadı.
Doğrulama: `dart tool/quality_check.dart` format/analyze temiz, **1789 test geçti, 6 opt-in atlandı** (commit içeriği tek başına; çalışma ağacında başka oturumun commit'lenmemiş 21 testiyle 1810);
ekran turu (78 kare, 0 atlanan adım) üretildi ve gözle bakıldı. Açık: cihazda
denenmedi; karanlık mod, büyük yazı ve İngilizce düzen bakılmadı; koro (şef)
ekranları turda yok, yalnız testleri geçti; eğitimci/kullanıcı onayı yok.
Ölçüm, tolerans ve `ProPlan.gateEnabled` değişmedi. Commit/push yok.

**2026-11-15 — TEACH-01a izinli özel sınıf sözleşmesi:** Yeni
`classroom_contract.dart`, sınıf/öğretmen/öğrenci bağını açık consent sürümü ve
zaman sınırlı erişimle kurar. Görev yalnız exact aktif üyelikte tek öğrenci +
tek mevcut egzersiz ID'sine bağlanır; serbest metin, puan veya ses taşımaz.
Haftalık sınıf snapshot'ı mevcut yerel aktivite raporundan yalnız aktif gün,
geçerli/eksik tur, önceki hafta karşılaştırması ve egzersiz ID/tur sayısını
alır; başlık, attempt, skor, hata, timestamp ve ham ses paylaşmaz. Revocation
görev görünürlüğünü ve yeni raporu kapatır; gateway gerçek auth/RBAC, consent
audit ve backend yokken fail-closed. **8 yeni sözleşme testi**, haftalık rapor
regresyonlarıyla hedefli **13 test geçti**; analyze temiz. Bu sınıf kodu,
hesap, yayın veya gerçek öğretmen paneli değildir. Tam kapı format **540/0**,
analyze temiz, **1810 test geçti ve 6 opt-in test atlandı**; pilot ve backend
kapıları açıktır.

**2026-11-15 — LESSON-FLOW-02 ders girişi sadeleşti, soru ekranı yenilendi
(kod + test):** Kullanıcı kararıyla kulak derslerinde (nota, aralık, akor,
dizi, akor yürüyüşü) özet → Dinle → Söyle ekranları kalktı; ders doğrudan
ilk soruyla açılır. Sorunun üstünde dersin sesleri "dokun, dinle" çipleri
olarak durur; "Anlat" (eski Dinle sayfaları) ve "Söyle" (isteğe bağlı,
puansız ses kontrolü) çipleri tur çalışırken üstte açılır, "Sorulara dön"
ile kapanır ve tur kaldığı yerden sürer. Tanıtım düğümü (slaytlar) ve
kapıların tek özet ekranı (12/20 soru, %80) aynı kaldı. Ders turu 10 →
**8 / 6 / 5 soru** (yeni başlayan / biraz biliyorum / deneyimli; seviye
belirtilmemişse 8); ara durak 12 ve final 20 değişmedi. Soru ekranı: derinlikli
dinleme küresi ve haleler, alta doğru renk geçişi, yumuşak gölgeli seçenekler,
yanlışta "Farkı dinle" kartı (kıyas zaten vardı, görünümü yenilendi). Kalite
kapısı format/analyze temiz, **1802 test geçti, 6 opt-in atlandı**; ekran
turu görüntüleriyle bakıldı. Açık: cihazda denenmedi; derste çiplerle sesleri
dinleyebilmek ilk-deneme kanıtını kolaylaştırır (yardım olarak ayrı
işaretlenmiyor); 5 soruda tek yanlış %80 sınırındadır; eğitimci onayı yok.
Commit/push yok.

**2026-11-15 — HUM-06a9 yerel vaka geçiş sürekliliği:** Snapshot store artık
boş yerel geçmişi yalnız ilk triage snapshot'ıyla başlatır ve sonraki yazılarda
domain durum makinesinin izin verdiği tek adımlı geçişleri zorunlu tutar.
Restore edilmiş fakat ara durumu atlayan snapshot'lar, terminal vakayı yeniden
açma ve rerecord isteği dışında kayıt token/revision değiştirme fail-closed;
meşru rerecord ve aynı durumdaki deadline uzatma korunur. Store testleri **8 →
13**, human-review hedefli testler **31 → 36**. Tam kapı format **537/0**,
analyze temiz, **1800 test geçti ve 6 opt-in test atlandı**. Bu local geçmiş
doğrulaması authenticated audit trail veya backend revocation değildir;
HUM-06b açık.

**2026-11-15 — HUM-06a8 revision/idempotency kontrollü yerel vaka store'u:**
Yeni `LocalHumanReviewCaseSnapshotStore`, strict codec snapshot'larını bounded
bellekte tutar. İlk yazma revision 0 bekler; güncelleme mevcut revision'ı exact
eşleştirir, böylece eski yazar yeni vakayı ezemez. Exact idempotency replay ilk
sonucunu döndürür ve son durumu geri almaz; aynı anahtarın başka payload/vaka
için kullanımı, kimlik değişimi, gerileyen kayıt revision'ı/zaman ve kapasite
aşımı fail-closed. **8 yeni store testi**, human-review hedefli **31 test**
geçti. Tam kapı format **537/0**, analyze temiz, **1795 test geçti ve 6 opt-in
test atlandı**. Store kalıcı, şifreli, çok süreçli veya authenticated değildir;
gerçek transaction/audit/RBAC backend'i HUM-06b kapısıdır.

**2026-11-15 — iOS IPA 1.0.28+28:** `pubspec.yaml` 1.0.27+27 → 1.0.28+28;
önceki IPA `build/ios/ipa-1.0.27+27/`. Kaynak: `ios-kalite-denetimi` dalı,
commit `f59acde` (RHY-LADDER-01/02, MEL-LADDER-02, NAV-AREAS-01, PRO-01
kapalı, açılış bilgisi). Derlemeden önce kalite kapısı geçti (1787 test, 6
skip). `flutter build ipa --release --dart-define-from-file=<beta +
SUPABASE_URL/KEY publishable> --export-options-plist=build/ios/ExportOptions-1.0.28.plist`
exit 0; tanım dosyası geçiciydi ve derlemeden sonra silindi.
`build/ios/ipa/Vocalart.ipa` 36943680 byte, SHA-256
`2b38650d0c3217dc18704812fc6bca847b97c17295dd8eded7d016961c8f450b`.
`verify_ios_ipa.py` geçti. Upload, TestFlight ve fiziksel cihaz denemesi
yapılmadı; push yok.

**2026-11-15 — PRO-01 konumlandırma kararı ve ücretsiz/Pro sınırı (karar +
kapalı kod):** Kullanıcı kararı: ürün genel "şarkı söyleme uygulaması" değil
**konservatuvar/yetenek sınavına hazırlık** olarak konumlanır; Pro bu içerik
etrafında kurulur, genel kulak eğitimi ve günlük alışkanlık ücretsiz kalır,
koro ayrı (koro başına) paket olur. Gerekçe aynı günkü rakip taraması:
Simply/Yousician lisanslı şarkı kütüphanesi satıyor, kulak uygulamaları
ücretsiz ya da birkaç dolarlık tek ödeme, Türkiye sınav formatına birebir
uyan mağaza uygulaması aramada çıkmadı (tek arama; fiyatlar çoğunlukla
üçüncü taraf kaynak, TR mağaza fiyatları doğrulanmadı). Sınır
`lib/trainer/domain/pro_plan.dart` içinde: ücretsiz ritim 1–7 (noktalı),
ezgi 1–6; Pro ritim 8–20, ezgi 7–14, konservatuvar denemesi, 2/3/4 sesli
tekrar, ayrıntılı gelişim. `ProPlan.gateEnabled = false`: **hiçbir şey
kilitli değil**, ekranlara bağlanmadı. Kalite kapısı temiz, **1787 test
geçti, 6 opt-in atlandı**. Sıra: (1) akor kayıtları + reviewed manifest,
(2) eğitimci onayı, (3) kullanıcı yetkisiyle ödeme/mağaza ürünü, (4) kilit
arayüzü. Açık: fiyat (konuşulan aralık yıllık ₺1.200–1.500, aylık ₺199–249,
olası 3 aylık sınav paketi — karar değil), satın alma altyapısı, hukuk/vergi,
koro paketi fiyatı. Canlı ödeme ve mağaza işlemi ayrı kullanıcı yetkisi ister.

**2026-11-15 — MEL-LADDER-02 ezgi 6–8 nota (kod + test):** Kullanıcı kararıyla
`DiagnosticMelodyReference` sınırı 3–5 → **3–8 nota**
(`maxNotes = 8`). Ezgi tekrarı 10 → **14 seviye**: altı ses adım adım, altı
ses atlamalı, yedi ses, sekiz ses (majör/minör gam ve cümleler; hepsi ≤ 1
oktav). 6–8 notalı ezgide dinleme penceresi 8 → 9 sn (referans en çok 6,4 sn;
analizörün 10 sn kayıt sınırının altında). Hizalama, tolerans ve geçme
çizgisi değişmedi. Kalite kapısı format/analyze temiz, **1785 test geçti, 6
opt-in atlandı**. Açık: 6–8 notalı ezgi gerçek mikrofon/insan sesiyle
denenmedi (segmentleme uzun cümlede sınanmadı, 9 sn yeter mi bilinmiyor);
8 notalı grafikte nota etiketlerinin sıkışması görsel kontrol edilmedi;
taslak içerik, eğitimci onayı yok. Commit/push yok.

**2026-11-15 — RHY-LADDER-02 usta turu (kod + test):** Ritim merdiveni 13 →
**20 seviye**. 16 vuruşluk seviyeden sonra 7 "Usta" seviyesi gelir: yine
10 → 16 vuruş, daha çok senkoplu giriş, noktasız ve **tek dinleme**
(`maxReferencePlays: 1`). Ölçüm, pencereler ve geçme çizgisi noktasız
seviyelerle aynıdır. Ezgi tekrarı 10 seviyede kaldı: ölçüm altyapısı 3–5
nota kabul ediyor; 6–8 notalı ezgiler bu sınırı değiştirmeyi gerektirir
(kullanıcı kararı bekliyor). Kalite kapısı format/analyze temiz, **1784 test
geçti, 6 opt-in atlandı**. Açık: cihaz denemesi ve eğitimci onayı yok;
Pro/ücretli katman için yalnız öneri konuşuldu, kod, fiyat ya da ödeme yok.

**2026-11-15 — NAV-AREAS-01 Egzersizler ana alanları (kod + test):** Kullanıcı
kararıyla Egzersizler sekmesindeki altı filtre (Isınma/Kulak/Ses/Ritim/Çok
sesli) üç ana alana indirildi: **Ses Akademisi** (nefes, ses aralığı testi,
dinle ve söyle), **Kulak ve Solfej** (nota/aralık/akor/dizi/akor yürüyüşü
dersleri, kaç ses, ezgi tekrarı, ritim/alkış/aksak) ve **Sınav Hazırlık**
(konservatuvar denemesi, 2/3/4 sesli tekrar). "Tümü" görünümü artık alan
başlıklarıyla bloklara ayrılır; bitmemiş çalışmalar yine en altta
Laboratuvar'dadır. Koro kendi uygulama modunda kalır, bu ekranda listelenmez.
Yalnız gruplama değişti; hiçbir egzersiz, ölçüm ya da etiket değişmedi.
Kalite kapısı format/analyze temiz, **1784 test geçti, 6 opt-in atlandı**.
Açık: cihazda/ekran görüntüsünde görsel kontrol yapılmadı (uzun çip
etiketleri, İngilizce, büyük yazı); Ana sayfa ve Gelişim sekmeleri bu
alanlara göre yeniden düzenlenmedi. Commit/push yok.

**2026-11-15 — RHY-LADDER-01 ritim merdiveni, ezgi seviyeleri, açılış ekranı
(kod + test):** Kullanıcı kararıyla "Ritim tekrarı" (Egzersizler → Ritim)
artık `rhythmLadderPatterns` ile 13 seviyedir: her seviyede bir vuruş artar,
4 → 16 vuruş, hepsi 80 BPM. İlk 7 seviyede (≤ 10 vuruş) noktalar görünür;
11–16 vuruşta dinlerken/dokunurken ekran boştur, sonuçta karşılaştırma yine
çizilir. Noktasız seviyelerde pencereler biraz geniştir (eşleşme 160 → 180
ms, zamanında 50 → 65 ms; sonuçta `beatsHidden` + kullanılan pencereler
saklanır). Geçiş ölçütü yüzde: yakalanan vuruş / (referans + fazla vuruş);
çizgi Ayarlar'daki başarı çizgisidir (`passPercent`), noktasız seviyede 10
puan düşük (en az %60). Tek geçen deneme sonraki seviyeyi açar; alttaki
düğme "Sonraki seviye" olur ve basınca yeni referans kendiliğinden çalar
(eski hata: son desende yalnız "Tekrar dinle ve dene" kalıyordu). Ulaşılan
seviye `TrainerStore.rhythmEchoLevel` ile saklanır. Aksak ritim ve eski
uygulama yolu (iki temiz deneme ölçütü) değişmedi. "Ezgi tekrarı" 6 → 10
seviye (kromatik, makam rengi, uzak atlama, yön değiştiren; hepsi 5 nota,
≤ 1 oktav). Gerçek uygulamada açılışta `LaunchSplash`: 28 maddelik
"Biliyor muydunuz?" listesinden bir bilgi, ~2,8 sn, dokununca geçer (test
enjekte edilen store'da kapalı). `dart tool/quality_check.dart`
format/analyze temiz, **1784 test geçti, 6 opt-in atlandı**. Açık: cihazda
deneme yapılmadı (dokunma zamanlaması, 16 vuruşun süresi, açılış ekranı
görünümü); yeni desenler ve ezgiler taslaktır, eğitimci onayı yok; noktasız
pencereler ve %10 indirim kullanıcı isteğiyle seçilmiş başlangıç değerleridir,
benchmark yok; bilgi maddeleri eğitimci/editör gözünden geçmedi. Commit/push
yok.

**2026-11-15 — HUM-06a7 teslim erişim sürekliliği:** Yetkili yorumun
`authoredAt` zamanı erişim içindeyken teslimin daha sonra yapılabildiği boşluk
kapatıldı. `HumanReviewServiceCase.deliver`, teslim anında atamanın başlamış,
henüz sona ermemiş ve iptal edilmemiş olmasını zorunlu tutar; strict snapshot
restore da erişim sonu/iptal sonrası teslim kanıtını reddeder. Erişim sonu,
iptal ve bozuk delivered snapshot senaryolarıyla hedefli **23 test geçti**.
Tam kapı format **528/0**, analyze temiz, **1772 test geçti ve 6 opt-in test
atlandı**. Bu yerel zaman bağı backend revocation propagation, auth/RBAC,
trusted persistence, gerçek teslim veya insan yazarlığı kanıtı değildir.

**2026-11-15 — EXAM-SIM-01 konservatuvar denemesi (kod + test) ve akor kayıt
listesi:** Egzersizler sekmesine `lib_mock_exam` kartı ve
`lib/trainer/exam/` eklendi. `MockExamScreen` jüri sırasıyla 7 istasyon
gösterir: tek ses, iki/üç/dört ses, ezgi tekrarı, ritim tekrarı, eser
seslendirme. Tek ses, ezgi ve ritim mevcut ekranları açar
(`onRoundFinished`; `SingleToneSessionScreen`'e aynı kanca eklendi). Eser
istasyonu süre tutar ve öz gözlem işaretletir; kayıt/ölçüm yok. İki/üç/dört
ses istasyonları "KAYIT BEKLENİYOR" ile kapalıdır; sentetik yedek yok. Deneme
**not/puan vermez**, yalnız "yapıldı/atlandı" durumu tutar; sonuç saklanmaz,
XP/seri/ustalık/history'ye yazılmaz. Kaydedilecek 58 akorun önerisi:
`docs/product/AKOR_KAYIT_LISTESI_2026-11-15.md`. `dart tool/quality_check.dart`
format/analyze temiz, **1770 test geçti, 6 opt-in atlandı**. Açık: kullanıcı
piyano kayıtları ve reviewed manifest, eğitimci onayı (liste ve istasyon
sırası), jüri rubriği/puanlama kararı, tek ses ve ezgi istasyonlarının
cihazda denenmesi (testte yalnız eser istasyonu ve kapalı istasyonlar
yüründü), İngilizce/karanlık mod/büyük yazı görsel kontrolü. Commit/push yok.

**2026-11-15 — HUM-06a6 strict vaka snapshot sınırı:**
`HumanReviewServiceCaseCodec`, vaka durumunu sürümlü ve 16 KiB sınırında JSON
olarak taşır; unknown/eksik alan, yanlış scalar/enum/UTC, bozuk kronoloji,
status ile uyuşmayan atama/teslim/reason ve kayıt token'ı kopukluğu fail-closed
reddedilir. Restore işlemi domain invariant'larını yeniden kurar; parse
hataları öğrenci/kayıt içeriğini hata metnine taşımaz. Storage gateway'i
trusted backend yokken kapalıdır. Codec + operasyon hedefli **21 test geçti**;
tam kapı format **525/0**, analyze temiz, **1766 test geçti ve 6 opt-in test
atlandı**.
Bu paket şifreleme, imza/content hash, auth/RBAC, gerçek persistence/audit,
storage revoke/delete veya insan yazarlığı kanıtı değildir.

**2026-11-15 — iOS IPA 1.0.27+27:** `pubspec.yaml` 1.0.26+26 → 1.0.27+27; önceki IPA `build/ios/ipa-1.0.26+26/`. Kaynak: `ios-kalite-denetimi` dalı (DESIGN-15k–15n dahil). Derlemeden önce `dart tool/quality_check.dart` geçti (1759 test, 6 skip). `flutter build ipa --release --dart-define-from-file=<beta + SUPABASE_URL/KEY publishable> --export-options-plist=build/ios/ExportOptions-1.0.27.plist` exit 0; tanım dosyası geçiciydi ve derlemeden sonra silindi. `build/ios/ipa/Vocalart.ipa` 36907187 byte, SHA-256 `c9b149ddac99711692d6f47ddefc5c565233b5f76bc749524b5009f3e6bf1614`. `verify_ios_ipa.py`: geçti — 1.0.27 (27), imza doğrulandı, ekip L3Z9U2B39K. Upload, TestFlight ve fiziksel cihaz denemesi yapılmadı.

**2026-11-15 — DESIGN-15n sıralama satırında sağdaki değer seçili sıralamayı izler (kod + test):** Ses aralığı sıralamasında sağdaki serif değer ve altındaki etiket artık seçili sıralamaya göre değişir: Eşleşme → puan, Genişlik → yarım ses sayısı, En tiz → en tiz nota, En pes → en pes nota. Sağda gösterilen bilgi alt satırdan çıkar; eşleşme dışı sıralamalarda "Eşleşme N" alt satıra geri gelir (`rangeScoreLabel` geri eklendi). `range_board_test` sağdaki değeri iki sıralamada doğruluyor. Doğrulama: `dart tool/quality_check.dart` format/analyze temiz, **1759 test geçti, 6 opt-in atlandı**; koro turu 33 ve 35 gözle görüldü. Sınırlar DESIGN-15k ile aynı (cihaz, karanlık mod, büyük yazı, İngilizce bakılmadı).

**2026-11-15 — DESIGN-15m sıralama satırı (kod + test):** Kullanıcı isteğiyle Ses aralığı sıralaması satırı Figma 89'a göre düzenlendi: solda DM Serif sıra numarası (birinci mor), ortada ad ve parti · aralık · yarım ses, sağda serif eşleşme puanı ve altında "Eşleşme" etiketi. `ChoirRow` yeni `leading` parametresi aldı; başlık artık "1. Ece" değil yalnız ad, puan alt satırdan sağa taşındı; kullanılmayan `rangeScoreLabel` silindi. `range_board_test` sıra numarasını satır içinde ayrı metin olarak bekliyor. Doğrulama: `dart tool/quality_check.dart` format/analyze temiz, **1759 test geçti, 6 opt-in atlandı**; koro ekran turu 33, 35, 36 gözle görüldü. Sınır: sağdaki değer her sıralamada eşleşme puanıdır; "Genişlik / En tiz / En pes" sıralamasında sıralama ölçütü alt satırda kalır. Simülatör/gerçek cihaz, karanlık mod, büyük yazı, İngilizce düzen bakılmadı. Push/deploy yok.

**2026-11-15 — DESIGN-15l denetimde ertelenen üç görsel fark (kod + test):** Kullanıcı isteğiyle DESIGN-15k'da bilerek bırakılanlar giderildi. (1) Kaynaklar arama kutusu diğer koro alanları gibi ince çerçeveli (çerçevesiz geçersiz kılma kaldırıldı). (2) Yeni `TT.serifTitle` (DM Serif 30): onboarding sonucu "Planın kuruldu" ve ders akışı başlıkları (tanıtım slaytı, ders özeti, dinle, söyle; `lesson_flow.dart` 5 başlık) sınav sorusu ve onboarding sorularıyla aynı serif. (3) Lig hedef kartında büyük "27 / 40"ın altındaki "27 / 40 gün" tekrarı kaldırıldı; kullanılmayan `leagueProgress` metni silindi, `league_test` büyük sayıyı bekliyor. Doğrulama: `dart tool/quality_check.dart` format/analyze temiz, **1759 test geçti, 6 opt-in atlandı**; ekran turu yeniden üretildi (0 atlanan adım) ve değişen 7 kare gözle görüldü. Sınırlar DESIGN-15k ile aynı: simülatör/gerçek cihaz, karanlık mod, büyük yazı, İngilizce düzen bakılmadı. Hâlâ dokunulmadı: sıralama satırında serif sıra/sağ skor (başlık metnine bağlı testler). Push/deploy yok.

**2026-11-15 — DESIGN-15k tasarım sonrası ekran denetimi (kod + test):** İki ekran turu (kişisel 79, koro 45 kare) güncel kodla üretildi ve her kare tek tek gözle incelendi. Giderilenler: (1) Ayarlar satırlarında değer metni gevşek flex olduğu için başlık sıkışıyor ("Çalışma aralığım", "Premium ve Plus", "Araştırma ölçümü" iki satıra kırılıyordu) ve ok kutusu sağ kenara yaslanmıyordu; değer artık 150 dp ile sınırlı, ok sağda hizalı. (2) `OptionChip` seçilmemiş hâli beyaz kart üstünde görünmüyordu (şef "Bu ana geri bildirim ekle" sayfası); ince çerçeve eklendi. (3) Ses aralığı sıralaması ve Festivaller filtre çipleri eski hap/patlıcan stilindeydi; tema `chipTheme` yeni mor r16 stile alındı. (4) Material `Switch` seçili rengi yeşildi (Lig, festival hatırlatması, metronom), Ayarlar'daki mor anahtarla aynı oldu. (5) Festival kartında "Resmî sayfayı aç" soluk metin bağlantısıydı; lavanta `SoftButton` oldu. (6) Beceri istatistiğinde etiket sütunu dardı ("Dominant 7'li" çubuğa değiyor, "Yarım eksik 7'li" kırılıyordu); 96 → 124 dp. (7) Kayıt hazırlığı hero başlığı "Tek telefon yeter." diğer hero başlıkları gibi DM Serif. (8) Kişisel ekran turu bayattı: tanıtım üç slayt olduğu ve sekme dokunuşu sayfayı kaydırdığı için ders içi ekranlar ve Ayarlar seçim sayfaları hiç yakalanmıyordu (10 adım atlanıyordu); tur onarıldı, 0 atlanan adım, bu kareler de incelendi. Doğrulama: `dart tool/quality_check.dart` format/analyze temiz, **1759 test geçti, 6 opt-in atlandı**; düzeltilen ekranlar yeniden üretilen tur karelerinde görüldü. Sınırlar: denetim test ortamı karelerinde yapıldı (♭/♯ kutu görünümü test fontu kaynaklı, bilinen); simülatör/gerçek cihaz, karanlık mod, büyük yazı ve İngilizce düzen bu turda bakılmadı; Figma kareleriyle yeniden piksel karşılaştırması yapılmadı. Bilerek dokunulmadı: Kaynaklar arama kutusunun çerçevesiz oluşu, "Planın kuruldu" ve ders tanıtım başlıklarının sans kalması, Lig hero'sunda "27 / 40 gün" tekrarı, sıralama satırında serif sıra/sağ skor (önceki karar). Commit/push/deploy yok.

**2026-11-14 — STRAT-03 Faz 6.3 festival son tarihi hatırlatması (kod + test) ve döngü sonu:**
Festival kartında başvurusu açık çağrılar için "Hatırlatma" anahtarı: açıkken
son tarihten 30, 7 ve 1 gün önce, kullanıcının hatırlatma saatinde yerel
bildirim planlanır (`ReminderKind.festival`, `festivalReminders`). Aynı gün iki
bildirim gitmez (festival o günün diğer mesajının yerine geçer), en fazla 6
festival hatırlatması (platform sınırı 16). İzlenenler yalnız cihazda
(`ChoirStore.watchedFestivals`); plan uygulama arka plana geçince kurulur ve
yalnız Ayarlar'da bildirimler açıksa çalışır. Push, yeni izin ya da sunucu yok.
Kalite kapısı: format 523/0, analyze temiz, **1759 test geçti, 6 opt-in skip**
(4 yeni). Gerçek cihazda bildirim denenmedi.
**STRAT-03 döngüsü burada durdu: kodla yapılabilecek işler bitti.** Açık
kalanlar dış yetki/karar ister: 1.5 davet bağlantısı (alan adı, AASA,
assetlinks); 2.2 değişkenli metinler (çeviri kararı K8 ile anlamlı); 2.4
sunucu bölgesi (K6); 2.5 analitik yüklemesi; 2.6 push (APNs/FCM); 3.1 gerçek
cihaz kabulü; dört yeni migration'ın (`range_results`, `festivals`,
`coach_quota`, `choir_league`) ve `coach` fonksiyonunun uzağa deploy'u; 4.1
model seçimi ve ücretli değerlendirme (K7); 4.3 koçun ekrana bağlanması (deploy
sonrası); 5b küresel lig (K9, yaş kapısı, moderasyon); festival kayıtlarının
resmî sayfadan doğrulanması (K10); Faz 7 ödeme (yeni bağımlılık, hukuk, canlı
ödeme yetkisi, K11); Faz 8 çeviri ve yayın. Commit yok.

**2026-11-14 — STRAT-03 Faz 5a haftalık koro ligi (kod + test; migration yalnız yerelde):**
Koro sayfasında "Haftalık koro ligi". Şef ligi açar/kapatır ve haftalık ortak
hedefi (çalışma günü, 10'ar adım) belirler. Korist, cihazındaki kayıttan
hesaplanan haftasını görür ("Bu hafta 4 gün çalıştın · ilk deneme doğruluğu
75/100") ve isterse "Haftamı koroyla paylaş" der; çalışma günü = o gün en az
bir egzersiz cevaplanmış gün, doğruluk = haftanın dinleme sorularında ilk
deneme oranı. Ekranda: ortak hedef ilerleme çubuğu, partiler arası lig
(paylaşanların ortalama günü), "Haftanın sopranosu/altosu/tenoru/bası" (en çok
gün, eşitlikte doğruluk; partide en az iki paylaşan ve en az bir gün gerekir).
Görünürlük aralık sıralamasıyla aynı: şef hepsini, korist kendi haftasını
paylaşınca diğerlerini görür; "Ligden çık" raporları siler; sunucu yalnız bu
ve geçen haftayı kabul eder. Sunucu: `20261114120300_choir_league.sql`
(`choir_league`, `practice_weeks`, `set_league`, `report_week`,
`leave_league`, üyelikte temizlik). Kanıt: yerel pgTAP **146/146** (12 yeni);
kalite kapısı format 522/0, analyze temiz, **1755 test geçti, 6 opt-in skip**
(6 yeni). Sınırlar: migration **uzağa uygulanmadı**; rapor elle gönderilir
(otomatik haftalık gönderim yok); değerler cihazda hesaplanır, sunucu
doğrulayamaz; cihazdaki koroda yalnız kişi görür; ses kalitesi ölçmez.
Faz 5b (küresel lig) K9 kararı, hesap/yaş kapısı/moderasyon bekliyor. Commit yok.

**2026-11-14 — STRAT-03 Faz 4 AI koç geçidi (kod + test; deploy ve ücretli çağrı yok):**
Yeni Edge Function `coach` (`supabase/functions/coach`, çekirdek
`_shared/coach_core.ts`): oturum zorunlu; girdi yalnız `CoachInput` yükünün
tam şekli (serbest metin, fazla alan, 0–100 dışı değer → 400); günlük kota
(`coach_usage` + yalnız service role'ün çağırabildiği `_coach_take`,
varsayılan 3); model yanıtı uygulamadaki doğrulayıcıyla aynı kurallarla
denetlenir (skor alanı, izinsiz egzersiz, 280+ karakter, yüzde/hazırlık/
garanti/sağlık/eğitimci taklidi, geçersiz ölçümde övgü → 502). Günlüğe
yalnız kendi durum satırımız yazılır (anahtar sızmaz). `OPENAI_API_KEY` ya da
`COACH_MODEL` yoksa fonksiyon 503 döner ve modele hiçbir şey gitmez; model
adı kodda sabit değil (K7: `gpt-4o-mini` OpenAI sayfasında Deprecated).
Uygulama: `CoachReplyValidator` dile duyarlı (TR + EN kural listeleri;
listesi olmayan dilde AI metni yok), `CoachGateway.complete(locale:)`,
`HttpCoachGateway` (yalnız `{input, locale}` gönderir; 200 dışı her yanıtta
uygulamanın kendi metni). Kanıt: Deno **8/8** (sahte bağımlılıklar), yerel
pgTAP **134/134** (5 yeni kota testi), kalite kapısı format 519/0, analyze
temiz, **1749 test geçti, 6 opt-in skip** (3 yeni). Sınırlar: fonksiyon ve
migration **deploy edilmedi**, anahtar yok, gerçek modelle hiç çağrı
yapılmadı; Türkçe/İngilizce değerlendirme seti gerçek modelde koşulmadı (4.1);
koç henüz hiçbir ekrana bağlı değil (egzersiz sonu açıklama 4.3 bekliyor);
yaş kapısı ve gizlilik metni yok. Commit yok.

**2026-11-14 — STRAT-03 Faz 6 festival rehberi (kod + test; tablo yalnız yerelde) ve 3.2 düzeltmesi:**
Koro sayfasında "Festivaller": başvurusu açık olanlar en yakın son tarihe göre
önde, sonra başlangıç tarihine göre; bölge süzgeci (Türkiye, Avrupa, Asya…),
"Başvuruya N gün" / "Başvuru kapalı" / "açıklanmadı", erken kayıt, kısa özet,
"Resmî sayfayı aç" ve her kartta son kontrol tarihi ile yöntemi. Uygulamayla
gelen 13 kayıt (`festival_seed.dart`: Linz WCG, Wernigerode, Burgas, Hull,
Grado, Riga, Calella, Marktoberdorf, Tallinn, Hội An, Türkiye Korolar Şenliği,
İBB İstanbul, Akdeniz Ü.) 14 Kasım web aramasından; hepsi "arama sonuçlarından,
resmî sayfada doğrulanmadı" diye gösterilir, 90 günü geçen kayıt "güncel
olmayabilir" uyarısı alır. Sunucu: `20261114120100_festivals.sql` (yalnız
`published` satırlar herkese okunur, API'den yazım yok, https ve tarih
denetimleri); sunucudaki kayıt aynı kimlikli paketli kaydın yerine geçer,
tablo yoksa paketli liste kalır. Kanıt: yerel pgTAP **129/129** (5 yeni);
kalite kapısı format 517/0, analyze temiz, **1746 test geçti, 6 opt-in skip**
(7 yeni). Sınırlar: migration **uzağa uygulanmadı**; kayıtların resmî sayfadan
insan doğrulaması yapılmadı (K10: kim, ne sıklıkla); "takvime ekle" ve son
tarih hatırlatması (6.3) push/hatırlatma işine bağlı, yapılmadı; Tolosa,
Llangollen, Cork, Arezzo, Europa Cantat, Kuzey Amerika kayıtları yok.
**3.2 düzeltmesi:** canlı, puansız perde göstergesi zaten Söyle adımında
(`SingLiveMeter`) ve ezgi yankısında vardı; analizdeki "yalnız aralık
testinde" ifadesi yanlıştı ve yol haritasında düzeltildi. Kalan iş cihaz
kabulü (3.1). Commit yok.

**2026-11-14 — STRAT-03 Faz 3.4 rozetler ve paylaşım kartı (kod + test):**
Gelişim sekmesinde seviye kartının altında "Rozetler": 11 rozet (3/7/30 gün üst
üste, 10/50 çalışma günü, ilk ders, 10 ders, aralığını ölçtün, ezgi yankısı 3.
seviye, alkış ritmi 3. seviye, koristlerde "partini tek başına çalıştın" = son
parti basamağı). Hepsi yalnız cihazdaki kayıttan deterministik okunur
(`lib/trainer/domain/badges.dart`, en uzun seri takvim günüyle); kazanılmamış
rozet ilerlemesiyle (3/7) görünür. Kartta "Yaptığın çalışmayı sayar; beceri ya
da ses kalitesi ölçmez" yazar. Kazanılmış rozete dokununca önizlemeli paylaşım
kartı açılır; "Paylaş" kartı PNG olarak çizip metinle birlikte mevcut
`share_plus` ile gönderir (çizim olmazsa yalnız metin). Paylaşılan içerikte ad,
ses, puan ya da kişisel veri yok; sunucu yok. Kalite kapısı: format 513/0,
analyze temiz, **1739 test geçti, 6 opt-in skip** (4 yeni). Sınırlar: kazanma
tarihi tutulmuyor (rozet, kayıt silinirse kaybolur); gerçek paylaşım sayfası
ve PNG cihazda denenmedi; seri/aralık paylaşım kartı yalnız rozet üzerinden.
Commit yok.

**2026-11-14 — STRAT-03 Faz 3.3 koristler arası ses aralığı sıralaması (kod + test; migration yalnız yerelde):**
Korist mikrofonla bitirdiği aralık testini seçtiği koroyla paylaşabilir
(sonuç ekranında "Koronla paylaş"; dokunmadan hiçbir şey gitmez) ve partindeki
ile korodaki yerini görür. Koro sayfasında "Ses aralığı sıralaması": varsayılan
sıra RANGE-04 eşleşme puanı (K4 kullanıcı kararı; rubrik değişmedi), ayrıca
genişlik / en tiz / en pes sırası ve parti süzgeci; parti başına rozetler (en
temiz eşleşme, en geniş aralık, sopranoda/tenorda en tiz, altoda/basta en pes;
partide en az iki paylaşan gerekir). "Taslak ölçüm; ses tipi ya da yetenek
belgesi değil" etiketi sayfanın başında. Görünürlük (K5 açık, öneri
uygulandı): şef hepsini, korist kendisininkini ve ancak kendi sonucunu
paylaştıktan sonra diğerlerini görür; paylaşımı kaldırmak satırı siler; 20 saat
içinde ikinci paylaşım reddedilir; farklı puan sürümü karışmaz. Sunucu:
`20261114120000_range_results.sql` (`range_results`, RLS, `_shared_range`
yardımcı, `share_range`, `unshare_range`, üyelik silinince temizlik). Kural
eşliği `ChoirAccess.canShareRange/canSeeRange` ↔ SQL ↔ `FakeChoirRemote`.
Kanıt: yerel Supabase'de pgTAP **124/124** (14 yeni); kalite kapısı format
510/0, analyze temiz, **1735 test geçti, 6 opt-in skip** (yeni
`test/choir/range_board_test.dart` 10 test + aralık testinde betikli probun
paylaşım kartı göstermediği denetimi). Sınırlar: migration **uzak
`vocalart-koro`ya uygulanmadı** (deploy onayı gerekir; uzak sunucuda tablo
yokken uygulama boş liste okur); değerler cihazda üretilir, sunucu yeniden
hesaplayamaz (bu yüzden yalnız koro içi); cihazdaki (paketli) koroda sonucu
yalnız kişi görür; gerçek mikrofon ve cihazda denenmedi; cihaz kabul kapısı
(3.1) kapanmadığı için "taslak" etiketi kalıyor. Commit yok.

**2026-11-14 — STRAT-03 Faz 2.1 çok dilli metin altyapısı (kod + test):**
819 `tr()` çağrısını tek tek değiştirmeden üçüncü dil eklenebilir hale geldi:
İngilizce kaynak metin anahtardır (`lib/l10n/catalogs.dart`), `tr()` ve koro
`CT._()` Türkçe dışındaki dillerde önce katalogdan okur, eksikte İngilizceye
düşer. `Lang.use(code)` / `Lang.code`; ders, ritim ve aksak önbellekleri artık
dil koduna göre ayrılıyor. Desteklenen diller ve Ayarlar › Dil listesi
katalogdan türetiliyor; kayıtlı dil bu listeye göre doğrulanıyor.
`dart tool/extract_strings.dart [--write dosya]` çevirmen şablonunu çıkarır:
1520 benzersiz düz metin (1753 çağrı), 255 değişkenli (`$n gün`) ve 48 düz
olmayan çağrı. **Hiç katalog yok:** çeviri ve anadili gözden geçirme dış kapı
(K8); değişkenli metinler çevrilemez, Faz 2.2'de yer tutucuya taşınmalı.
Faz 2.3 nota adı (Harf / Solfej) ayarı zaten vardı; Almanca H/B gösterimi
yok. 2.4 sunucu bölgesi, 2.5 analitik yüklemesi ve 2.6 push ayrı yetki
bekliyor, yapılmadı. Kalite kapısı: format 506/0, analyze temiz, tüm testler
geçti (9 yeni: katalog geri düşüşü, CT, önbellek kodu, araç ayrıştırıcısı ve
CLI), 6 opt-in skip. Commit yok.

**2026-11-14 — STRAT-03 Faz 1 iki modlu kabuk ve koro girişi (kod + test):**
Kullanıcı "tümüne sırayla başla" dedi; [küresel yol haritası](docs/product/GLOBAL_ROADMAP_2026-11-14.md)
§13 Faz 1. K1 (iki mod) ve K2 (geçiş herkese görünür) önerilen haliyle
uygulandı. Kabuğun üstünde `Ses eğitimi | Koro` geçişi (`mode_voice`,
`mode_choir`); seçim `TrainerStore.appMode` olarak saklanır, eski kayıt
`voice` açılır. Ses eğitimi çubuğu Bugün · Egzersizler · Gelişim (eski
`tab_koro` sekmesi kalktı). Koro modu kendi çubuğunu taşır: korist Koro ·
Ödevler · Takvim · Kütüphane; partisyon şefi + Dinleme; şef Koro · Ödevler ·
Dinleme (bekleyen sayısıyla) · Takvim · Üyeler (çevrimiçi koroda sunucunun üye
sayfası, cihazdaki koroda koristler + paket paylaşımı). Sekme olarak gösterilen
koro sayfasında geri oku yok (`ChoirTabFrame`); koro silme/ayrılma sekmeyi
kapatmaya çalışmıyor. Birden çok koroda başlıktaki ad seçiciyi açar
(`choirModeId` saklanır). 48 saat içinde prova/konser ya da ödev son tarihi
varsa uygulama koro modunda açılır. Koro ana sayfasında sıradaki etkinlik
satırı ve koristler için "Koro kulağı" (Kaç ses?) satırı. Koro yokken giriş iki
düğme: "Davet kodum var" ve "Koro kur" (çevrimiçi derlemede ikisi de önce
girişe götürür). Kalite kapısı: format 502/0, analyze temiz, **1716 test geçti,
6 opt-in skip** (yeni: şef çubuğu/geri oku yok, koro seçici; güncellenen: kabuk,
İngilizce tur, erişilebilirlik turu, ekran turu, çevrimiçi giriş, onboarding,
Laboratuvar testleri). Sınırlar: davet bağlantısı (Universal/App Links, 1.5)
alan adı ve imza yapılandırması ister, yapılmadı; giriş sonrası otomatik "kodla
katıl" adımı yok; `KoroHub` sınıf adı değişmedi; çevrimiçi korolar cihaza
aynalanmadan (Drive ya da takvim açılmadan) koro çubuğunda görünmez; simülatör
ve gerçek cihazda denenmedi. Ses motoru, puanlama, SQL ve yetki kuralları
değişmedi. Commit yok.

**2026-11-14 — STRAT-03 küresel analiz ve yol haritası (yalnız belge, kod yok):**
[docs/product/GLOBAL_ROADMAP_2026-11-14.md](docs/product/GLOBAL_ROADMAP_2026-11-14.md)
tek dosyada: iki modlu kabuk (Ses eğitimi / Koro, ayrı alt çubuklar, geçiş
düğmesi), koro girişi, `gen_l10n` geçişi (819 `tr()` çağrısı üçüncü dili
engelliyor), canlı perde basamakları ve Android gecikme riski, koristler arası
ses aralığı sıralaması (RANGE-04 eşleşme puanı varsayılan ölçüt; genişlik ve uç
notalar ayrı sütun), sunucu bölgesi, AI koç geçidi, ligler, küresel festival
rehberi ve ülke kademeli fiyat. Masa başı araştırmadır; rakip sayıları üçüncü
taraf tahminidir. `gpt-4o-mini` OpenAI model sayfasında Deprecated görünüyor.
Hiçbir iş başlamadı. K4 kararı verildi (2026-11-14): aralık sıralamasında
varsayılan ölçüt eşleşme puanı, RANGE-04 rubriği değişmez. Kalan 11 karar
(K1–K3, K5–K12) bekleniyor.

**2026-11-14 — HUM-06a5 kayıt–atama sürekliliği:** Triage vakası artık bağlı
başvurunun kayıt token'ını taşır; yeniden kayıt yeni token'ı saklayıp revizyonu
artırır. `HumanReviewAssignment` exact kayıt token'ı olmadan kurulamaz; ilk
atama ve yeniden atama vaka kaydıyla eşleşmeden kabul edilmez. Delivery,
bağımsız QA ve itiraz aynı kayıt–atama bağını tekrar doğruladığı için eski
kayda ya da paralel kayda yazılmış yorum yeni revizyona sokulamaz. Hedefli
human-review paketinde **50 test geçti**. Bu token bağı ses içeriğinin hash'i,
upload/storage bütünlüğü, gerçek erişim iptali, kimlik veya insan yazarlığı
kanıtı değildir; fiziksel cihaz/eğitimci/pilot kapıları açıktır.

**2026-11-14 — HUM-06a4 vaka–atama sürekliliği:** Servis vakası artık yalnız
educator token saklamıyor; exact `HumanReviewAssignment` kimliği, qualification
token'ı, atama anı, erişim sonu ve varsa geri çekme anını taşıyor. İlk atama ve
yeniden atama request'i vakayla eşleşmeden kurulamaz; review erişim dışında
başlayamaz ve deadline erişim penceresini aşamaz. Delivery, bağımsız QA ve
itiraz aynı atama alanlarını tekrar doğruladığı için paralel bir atama nesnesi
aynı educator/request/hedef üzerinden zincire sokulamıyor. 14 operasyon testi
ve request-binding/authorization/delivery regresyonlarıyla hedefli **34 test
geçti**. Tam kalite kapısı format 501/0, analyze temiz, **1714 test geçti ve 6
opt-in test skip edildi**. Bu yerel bağ gerçek atama, auth/RBAC, credential,
storage/audit veya insan yazarlığı kanıtı değildir.

**2026-11-14 — HUM-06a3 başvuru hedefi sürekliliği:** Triage vakasının
tamamlanmış taslaktan türettiği hedef artık teslim yetkilendirmesinin hedefiyle
birebir eşleşmeden `delivered` durumuna geçemiyor. Aynı denetim bağımsız QA ve
itiraz sınırında da yeniden yapılıyor; aynı request/educator/delivery/zaman
belirteçleriyle farklı hedefte yetkilendirilmiş bir yorum nesnesi yer
değiştiremiyor. Operasyon testleri voice/conservatoryEar karşıt örnekleriyle
teslim, QA ve itirazı kapsıyor; authorization/request-binding/delivery ile
hedefli **33 test geçti**. Tam kalite kapısı format 501/0, analyze temiz,
**1713 test geçti ve 6 opt-in test skip edildi**. Bu yerel hedef bağı gerçek
kimlik, uzmanlık kanıtı, insan yazarlığı, backend kaydı veya bağımsız eğitimci
QA'sı değildir.

**2026-11-14 — HUM-03a2 taslak–hak–triage bağı:** Yerel olarak tamamlanmış
Plus başvuru taslağı artık hak rezervasyonundan kopuk biçimde servis vakasına
dönüşemiyor. Yeni `HumanReviewBoundRequest`; sürümlü onay, 30–120 sn kayıt
hipotezi, request token ve ledger rezervasyonunu bağlar. Yalnız ledger'ın
tükettiği, geri yüklenmemiş ve taslaktan önce oluşturulmamış rezervasyon
triage'a girebilir; vaka hedefi ve request token'ı bu bağdan türetilir. Hak
rezervasyonu kurucusu ve durum kopyası dışarıdan üretilemez. 5 yeni bağ testi
ve güncellenen 13 operasyon testi; draft/ledger regresyonlarıyla hedefli 31
test geçti. Tam kalite kapısı format 501/0, analyze temiz, **1713 test geçti ve
6 opt-in test skip edildi**. Bu yerel bağ gerçek entitlement, ödeme, upload, backend kabulü,
kimlik veya atomik sunucu transaction'ı değildir.

**2026-11-12 — GOAL-MULTI-01 çoklu hedef ve gün payı ağırlığı (kod + test):**
Kullanıcı kararıyla "Ne için çalışıyorsun?" adımı ve Ayarlar › Çalışma hedefi
çoklu seçim oldu. Seçim sırası ağırlıktır: ilk seçilen **ana hedef**. Ağırlık
gün payı olarak uygulanır: n hedefte ilki n, sonraki n-1 … son 1 gün alır ve
günler eşit yayılır (iki hedef: A B A; üç hedef: A B A C B A). Her gün rotayı
o günün hedefi, mevcut tek hedefli kuralla kurar; bu yüzden günlük süre sözü
ve hedefe özel adımlar (ses adımı, sınav tekrarı, hazırlanan içerik notu)
değişmez. Sayım hedeflerin seçildiği günden başlar (o gün ana hedefin).
Günün hedefinin parkuru bittiyse ders diğer seçili hedeflerden gelir. Eski
tek `goal` kaydı tek hedefli liste olarak okunur; `goal` ana hedefi tutmaya
devam eder (yerleştirme, araştırma günlüğü aynı). Tam kalite kapısı format
temiz, analyze temiz, **1707 test geçti ve 6 opt-in test skip edildi**. Açık:
ağırlık kuralı taslak ürün kuralıdır, eğitimci onayı yok; Bugün kartı günün
hangi hedefe ait olduğunu yazmıyor; sıra yalnız seçip kaldırarak değişiyor
(sürükleme yok); cihazda denenmedi. iOS IPA **1.0.26+26** bu değişiklikle
yerelde üretildi ve doğrulandı; upload/TestFlight yapılmadı.

**2026-11-12 — UX-GUIDE-01 rehber kuş ve köşe bildirimi (kod + test):**
Kullanıcı seçimiyle rehber karakteri mor küreden **gök mavisi, kulaklıklı
kanaryaya** döndü (`GuideBird`, kodla çizilir; görsel/lisanslı varlık yok).
Rehberin sesi **ıslık**: sentezleyiciye kayan perdeli `UiTimbre.whistle`
eklendi; karşılama `hello` cue'su ıslık oldu, `whistle` ve `peep` yeni.
Kuş her zaman görünmez (kullanıcı düzeltmesi): yalnız söyleyecek bir şeyi
olunca ana kabuğun sağ alt köşesinde alt çubuğun arkasından çıkar
(`GuideCorner`), ıslık çalar, balonda söyler ve 7 sn sonra ekrandan çıkar;
kuşa ya da balona dokunmak hemen gönderir. Şimdilik iki gerçek bildirim var, ikisi de
öğrencinin kendi kaydından okunur: bugün vadesi gelen tekrar kartları ve
bugünkü çalışmayla korunacak seri. Her olgu günde bir kez duyurulur. Arayüz sesleri kapalıysa ıslık çalmaz. Kuş yalnız
konuşur; puan, ölçüm veya karar üretmez. Tam kalite kapısı format temiz,
analyze temiz, **1703 test geçti ve 6 opt-in test skip edildi**. iOS IPA
**1.0.25+25** yerelde üretildi ve doğrulandı; upload/TestFlight yapılmadı.
Açık: gerçek cihazda ıslığın tınısı/seviyesi ve hareket akıcılığı, VoiceOver/TalkBack,
balonun alt köşedeki içerikle çakışması (küçük ekranlar), kabuk dışındaki ekranlarda
(ders, mikrofonlu çalışma, koro) görünmemesi, bildirim kaynaklarının
genişletilmesi ve onboarding adım balonlarının sessiz kalması kullanıcı kararı
bekler.

**2026-11-12 — HUM-06a2 yetkili teslim bağlı operasyon/QA/itiraz zinciri:**
Hizmet vakası artık başvuru token'ını taşır ve `delivered` durumuna serbest
educator token'ıyla değil, HUM-05a2 `HumanReviewEducatorDelivery` ile geçer.
Başvuru, atanmış eğitimci, teslim token'ı ve teslim zamanı vaka kaydına
bağlanır. Bağımsız QA ve itiraz aynı gerçek delivery nesnesini zorunlu alır;
başka başvuru/eğitimci/teslim token'ı üzerinden vaka atlanamaz. Operasyon testi
11'den 12'ye çıkarıldı; authorization/delivery regresyonlarıyla hedefli 28 test
geçti. Tam kalite kapısı format 497/0, analyze temiz, **1698 test geçti ve 6
opt-in test skip edildi**. Bu yerel zincir gerçek auth/RBAC, storage revoke/delete, audit/outbox,
kalıcı transaction, hukuk politikası veya gerçek ikinci eğitimci QA'sı değildir.

**2026-11-12 — HUM-05a2 yetkili öğrenci teslim zinciri:** Öğrenciye gösterilen
eğitimci teslimi artık ham `HumanReviewWrittenFeedback` kabul etmiyor;
HUM-04a2 authorization zarfı zorunlu. Uzmanlık etiketi serbest metin değil,
qualification specialty'sinden türetiliyor. Açıklama thread'i delivery ve
educator token'ını aynı teslimden alıyor; ödev seçimi de yalnız aynı teslimdeki
üç görevden yapılabiliyor. AI koç türü ayrı, push payload içeriksiz ve gateway
backend yokken kapalı kalıyor. Güncellenen 9 teslim testi; authorization,
qualification ve feedback regresyonlarıyla hedefli 31 test geçti, scoped analyze
temiz. Tam kalite kapısı format 497/0, analyze temiz, **1697 test geçti ve 6
opt-in test skip edildi**. Bu zincir gerçek teslim, kimlik, uzmanlık, insan yazarlığı veya push
transport kanıtı değildir.

**2026-11-12 — STRAT-02 ilk paket B1–B6 (kod + test; migration uzakta uygulandı):**
Kullanıcı onayıyla ([strateji](docs/product/PRODUCT_STRATEGY_2026-11-12.md)).
**B1 takvim:** şef prova/konser ekler, düzenler, siler (Koro › "Provalar ve
konserler"); korist "Geliyorum / Belki / Gelemiyorum" yanıtı ve isteğe bağlı not
verir, aynı yanıta dokununca geri alır. Yanıtı yalnız kendisi ve şef görür;
yanıtsız korist "yok" diye değil "yanıt yok" diye listelenir. **B2:** Bugün'de
7 gün içindeki en yakın etkinlik satırı (mevcut ödev son tarihi satırının
yanında). **B3:** parti basamaklarında çalışılan en ileri basamak cihazda
saklanır (sunucuya gitmez); son basamak çalışıldıktan sonra "Provaya hazırım"
açılır, şefin ödev özetinde parti başına "N/M hazırım dedi" görünür ve bunun
koristin kendi beyanı olduğu, ölçüm olmadığı yazılır. **B4:** Egzersizler'de
DENEYSEL/TASLAK/YAKINDA çalışmalar hazır olanların altında "Laboratuvar"
başlığında; hiçbiri gizlenmedi. **B6:** Ayarlar › "Araştırma ölçümü" varsayılan
kapalı; açılınca günün biten adımları dakikasıyla ve rastgele bir kodla yalnız
cihazda tutulur, hiçbir şey gönderilmez, kapatınca ya da "Verilerimi sil" ile
silinir. **B5 ve "pratik seviyesi" etiketi zaten koddaydı** (onboarding
"İlk çalışmaya başla" ile bitiyor; `level_scope` metni var): değişiklik yok.
Sunucu: `20261112120000_choir_event_kind.sql` + `20261112120100_choir_events.sql`
(etkinlik = `choir_items` 'event'; `event_rsvps`, `ready_marks`, `set_rsvp`,
`set_ready`, temizlik tetikleyicileri). Kanıt: yerel Supabase'de pgTAP
**110/110** (24 yeni); kalite kapısı format 497/0, analyze temiz, **1697 test
geçti, 6 opt-in skip**. İki migration kullanıcı onayıyla **uzak `vocalart-koro`ya
uygulandı** (2026-11-12, `supabase db push --linked`; uzakta 7/7 migration,
iki tablo RLS açık, `set_rsvp`/`set_ready` ve `item_kind` 'event' var).
Simülatörde (iPhone 17 Pro, uzak sunucuya bağlı debug derleme) şef yolu
denendi: etkinlik ekleme, düzenleme, Bugün satırı ve silme çalıştı, her adım
uzak DB'de doğrulandı; deneme etkinliği silindi. Sınırlar: korist yanıtı ve
"hazırım" uzakta denenmedi (parti atanmış ikinci hesap, "hazırım" için ayrıca
Drive'da eser + ödev gerekir); pgTAP yalnız yerelde koştu; gerçek cihaz yok.
Takvim artık Drive şartı olmadan açılıyor: çevrimiçi koro ekranında
`open_online_events` satırı (widget testi Drive'sız koroda geçiyor;
simülatörde Drive'lı Agora Voice'ta satır ve açılış görüldü, Drive'sız koro
uzakta denenmedi). `STRAT02 Deneme` test korosu kullanıcı
onayıyla silindi; uzakta yalnız Agora Voice var.
Gerçek cihazda denenmedi; push bildirimi, yoklama işaretleme, takvim dışa
aktarma ve etkinlik hatırlatması yok. Cihazdaki (paketli) koroda yanıt şefe
gitmez, ekranda yazıyor. Araştırma kaydı D7/D30 üretmez; yalnız ham yerel
olaydır. Ses motoru, puanlama ve eşikler değişmedi. Commit yok.

**2026-11-12 — HUM-04a2 qualification bağlı yorum yetkisi:** HUM-04'ün
yapılandırılmış eğitimci yorumunu HUM-01a qualification kaydına bağlayan yerel
authorization envelope eklendi. Hedef uzmanlığı, educator ve qualification
token'ı, atama erişim penceresi, expiry/revocation ve yorum yazım zamanı birlikte
uyuşmadan güvenli delivery gateway tipine girilemiyor. Gateway backend yokken
fail-closed. 6 yeni adversarial test; qualification ve feedback regresyonlarıyla
hedefli 22 test geçti. Tam kalite kapısı format 497/0, analyze temiz, **1697
test geçti ve 6 opt-in test skip edildi**. Bu zarf gerçek kimlik, belge,
insan yazarlığı, backend yetkisi veya teslim kanıtı değildir.

**2026-11-12 — STRAT-01 ürün stratejisi önerisi (yalnız belge; onay bekliyor):**
[docs/product/PRODUCT_STRATEGY_2026-11-12.md](docs/product/PRODUCT_STRATEGY_2026-11-12.md)
depo denetimi + rakip/fiyat taraması (resmî site ve App Store sayfaları,
12 Kasım 2026) ile hazırlandı. Öneri: önce koro, koro başına merkezi ödeme,
korist ödev için ödemez; kişisel Vocal Pro eğitimci onaylı içerikten sonra.
İlk paket önerisi B1–B6 (prova/konser etkinliği + katılım yanıtı, Bugün'de
koro kartı, kalıcı basamak + "hazırım" panosu, Egzersizler'de Laboratuvar
grubu, onboarding'in ilk çalışmayla bitmesi, izinli analitik). Sınırlar: masa
başı; rakip uygulamalar denenmedi, ekranlar koddan ve tasarım çıktılarından
değerlendirildi, tüm fiyatlar hipotez. Kod, abonelik ayarı ve tasarım
değişmedi; test koşulmadı (kod değişikliği yok). Commit yok.

**2026-11-12 — AUDIT-01–06 iOS kalite denetimi (kod + test):** Uçtan uca
denetimde bulunan hatalar önce başarısız testle kanıtlanıp düzeltildi.
**Veri koruma:** kişisel ilerleme dosyası okunamazsa uygulama artık ilk açılış
gibi davranıp üzerine yazmıyor; "Kayıtlı ilerlemen okunamadı" ekranı yeniden
denemeyi veya onaylı sıfırdan başlamayı sunar, okunamayan dosya silinmez
(`ear_trainer.unreadable.json`). **Seri:** soru içermeyen bir oturum (Kaç ses)
dünkü seriyi 0'a düşürmüyor. **Gün dönümü:** arka planda geceyi geçiren
uygulama dönünce Bugün sekmesini yeniler. **Çevrimiçi koro:** JSON olmayan
sunucu yanıtı ve asılı kalan istek ekranı meşgul bırakmıyor; `runOnline` hiçbir
hatayı dışarı fırlatmıyor; sunucu istemcisi başlatılamazsa kişisel çalışma yine
açılır. **Cila:** giriş ekranında klavye return'ü çalışır, kod alanı odaklı ve
yalnız rakam; açılışta beyaz parlama yok. Kalite kapısı format 489/0, analyze
temiz, **1658 test geçti ve 6 opt-in test skip edildi** (baseline 1643).
Sınırlar: gerçek cihazda denenmedi; `Supabase.initialize` hatası ve gerçek
sunucu zaman aşımı üretilerek denenmedi (yalnız sahte istemci). Açık bulgular
(kod değişmedi, karar/dış kaynak ister): Supabase oturumu Keychain yerine
varsayılan depoda; yükleme tüm dosyayı belleğe okuyor; iPad hedef ailesinde ama
iPad düzeni denetlenmedi; `integration_test` yolculuklarının ikisi kaldırılmış
`tab_3` anahtarını arıyor. Ayrıntı ve kanıt: IMPLEMENTATION_LOG "AUDIT-01–06".
Commit yok.

**2026-11-12 — HUM-01a eğitimci uzmanlığı doğrulama sınırı:** Eğitimciyi
yalnız istemci token'ı veya kendi beyanıyla “doğrulanmış” saymayan saf domain
sözleşmesi eklendi. Opaque kanıt/verifier/rubrik referansı, UTC doğrulama ve
geçerlilik penceresi ile geri çekme sınırı taşınır; konservatuvar işitme, koro,
şan ve çalgı uzmanlıkları birbirine sessizce yetki vermez. Atama; eğitimci ve
qualification token'ına, hedef uzmanlığa ve doğrulama penceresine birebir
uymalı; erişim qualification süresi veya geri çekme anını aşamaz. Backend
yokken gateway fail-closed. 8 yeni adversarial test ve HUM-04a regresyonları
hedefli geçti. Tam kalite kapısı format 485/0, analyze temiz, **1643 test
geçti ve 6 opt-in test skip edildi**. Bu kod kimliği, diplomayı, öğretme
yetkinliğini veya insan yazarlığını doğrulamaz; gerçek doğrulayıcı, kanıt,
RBAC/audit ve eğitimci pilotu dış kapıdır.

**2026-11-12 — Drive bağlama sonuç sayfası (kod; canlıda değil):** Gerçek
cihazda Drive bağlama sonrası tarayıcı callback'in HTML kaynağını metin olarak
gösterdi (barındırılan Supabase fonksiyon HTML'ini `text/plain` sunuyor).
Callback artık sonucu `https://vocalart.app/drive.html?durum=…` statik
sayfasına 303 ile yollar; yeni `site/drive.html`. Sınır: `deno check` temiz,
fonksiyon testleri çalıştırılmadı (yerel Supabase kapalı); site yayını ve
`drive-oauth` deploy'u kullanıcı yetkisi bekliyor. Commit yok.

**2026-11-11 — Bugün kartı: adımlar adıyla, adım atlama (kod + test):**
Bugün kartı günün bütün adımlarını numaralı ve gerçek adıyla listeler (ör.
"Nota: Başlarken", "Ses aralığı testi"); sıradaki adım "Şimdi" ile işaretli,
ilerleme "1/3 tamamlandı" ile gösterilir, eski ayrı adım kartları kaldırıldı.
"Çalışmaya başla" artık rotanın bütün adımlarını (nefes → tekrar kartları →
ders → yankı → ses) sırayla açar; her adımın altında "ADIM 2/3 · Sırada: Ses"
şeridi ve "Atla" vardır. Herhangi bir açık adıma dokununca akış oradan başlar.
Atlamak yapmak sayılmaz (iz, XP, seri yazılmaz). Ses adımı artık tam bir
"Kaç ses" turu veya ölçülmüş aralıkla `voiceDay` olarak tamamlanır. Sınır:
gerçek cihazda denenmedi; mikrofonlu adımlar kendi başlangıç ekranında açılır,
mikrofon kendiliğinden açılmaz. Commit yok.

**2026-11-11 — Koro egzersizleri: başarı ölçüsü, seri, uzayan alkış ritmi (kod + test):**
Alkışla ritim, ritmin alkış sayısına ulaşınca hemen değerlendirir; sondan gelen
yankı/fazla alkış artık "fazla" sayılmaz. Ayarlar'a **Başarı ölçüsü** (%60–100)
eklendi; doğru oranı = doğru olay ÷ (beklenen + fazla). Alkışla ritim, ezgi
tekrarı (yanlış oktav hâlâ doğru sayılmaz) ve ses sayma bu ölçüyü kullanır.
Varsayılan %100 eski "hepsi doğru" kuralıdır; ölçüyü kullanıcı seçer.
Merdivenin ikinci yarısında (seviye 7+) nokta/izler gizlenir, yalnız kulakla
çalışılır. Ritimler tam ölçü eklenerek uzar (4→15 alkış, azalmadan). Üst üste
2+ başarıda ekranda seri bandı açılır: seri sayısı, teşvik mesajı ve turun
yüzdesi. Seri yalnız ekran içi bellektir; günlük seri/XP/ustalık değişmez.
Sınırlar: gerçek cihaz ve mikrofonla denenmedi. Eşik ve uzunluk değerleri
benchmark değil, ürün tercihi. Eski ritim tekrarı/aksak ekranı
(`RhythmImitationScreen`) ve Dinle ve söyle bu ölçüyü kullanmıyor.

**2026-11-11 — HUM-07a kapasite ve birim maliyet stres kapısı:** Plus'ın
“ayda 1 hak / 3 iş günü” hipotezini satış vaadine çevirmeden değerlendiren saf
domain modeli eklendi. Talep; aktif abone, hak ve kullanım baz puanından yukarı
yuvarlanır; değerlendirme, açıklama ve bağımsız QA dakikaları eğitimci aylık
kapasitesiyle karşılaştırılır. Para hesabı yalnız tam sayı kuruş ve baz puanla;
KDV, mağaza komisyonu, iade rezervi, dijital/destek/edinim/içerik ve insan hizmeti
maliyetleri ayrı görünür. Yüksek kullanımda kapasite veya katkı negatifse teklif
bloklanır. En az 20 tamamlanmış vaka/3 eğitimci, zamanında teslim ve kalite eşiği
pilot kanıtı olarak modellenir; güçlü yerel sonuçta bile hukuk/fiyat onayı dış
kapı kalır ve `paidOfferAuthorized` daima false'dur. 11 adversarial test geçti.
Tam kalite kapısı format 477/0, analyze temiz, **1612 test geçti ve 6 opt-in
test skip edildi**.
Bu model gerçek eğitimci kapasitesi, fiyat, teslim süresi, talep veya kârlılık
kanıtı değildir.

**2026-11-11 — CHOIR-B9 kayıtlar Drive'a sıkıştırılmış gider:** Kayıtlar
44,1 kHz mono WAV (≈5,3 MB/dk); ücretsiz 15 GB Drive kotası aktif bir koroda
bir sezonda dolabilirdi. Artık her WAV yüklemesi (deneme kaydı, sesli not,
şefin WAV prova kaydı) önce AAC-LC 96 kbps M4A'ya çevrilir (≈0,7 MB/dk);
cihazda da M4A kalır, WAV silinir. Kodlayıcı yerel: iOS `AudioCodec.swift`
(AVAudioFile), Android `AudioCodec.kt` (MediaCodec/MediaMuxer), kanal
`vocalart/audio_codec`. Kodlayıcı hata verirse WAV olduğu gibi gönderilir;
yükleme düşerse WAV kalır, M4A silinir. Dinleme ekranının dalga görüntüsü
M4A'yı aynı kodlayıcıyla mono PCM16'ya açar. Kayıt, hizalama ve miks WAV'da
kalır; ölçüm/puan yok, değişmedi. Sunucu M4A'yı zaten kabul ediyordu (MIME
`audio/mp4`). Kanıt: birim 5 yeni test (sıkıştırma, sesli not, kodlayıcı
hatası, yükleme hatası, M4A dalgası); `integration_test/audio_codec_test.dart`
iOS 26.5 simülatörde geçti (20 sn sentetik ton: WAV 1764044 B → M4A
158775 B, `ftyp` başlığı, just_audio süresi ±200 ms, geri açılan WAV ve
sessiz/yüksek dalga doğru). Android: `AudioCodec.kt` `app:assembleDebug` ile derlendi; emülatör/cihazda
çalıştırılmadı (doğrulanmadı). Kalite kapısı **1601 test + 6 skip**.
Açık: fiziksel cihazda gerçek şarkı kaydıyla dinleme kalitesi, gerçek
Drive'a M4A yüklemesi ve eski WAV kayıtlarının dönüştürülmesi (yapılmıyor;
eskiler WAV kalır).

**2026-11-11 — CHOIR-B8 site yayında, Google uygulaması üretimde:** `site/`
Cloudflare Pages projesi `vocalart`a yüklendi (wrangler, kullanıcı OAuth
onayıyla), `vocalart.app` özel alan adı bağlandı; ana sayfa, `/gizlilik`,
`/privacy` panede açıldı. Kullanıcı veri sorumlusu (Mennan Sevim) ve iletişim
adresini (agoravoiceschoir@gmail.com) onayladı. Google Auth Platform: ana
sayfa `https://vocalart.app`, gizlilik `https://vocalart.app/privacy.html`,
izinli alan adı `vocalart.app` kaydedildi; yayın durumu **In production**
(logo yok, yalnız `drive.file` → doğrulama gerekmedi). Bundan sonra Drive
izni 7 günde düşmez; Testing'de verilmiş eski izinler bir kez yeniden
bağlanmalı. Açık: site güncellemesi elle `wrangler pages deploy site
--project-name vocalart`; KVKK metninin hukukçu kontrolü (alan adı otomatik
yenileme açık).

**2026-11-11 — CHOIR-B7 uzak sunucuda uygulama denemesi, KVKK onayı,
gizlilik sayfaları:** Simülatör derlemesi uzak `vocalart-koro`ya bağlı:
e-posta kodu ile giriş (kod Gmail'e geldi), koro kurma, koronun Drive'ını
bağlama (Safari'de koro hesabı izni, uygulama "Connected · agoravoiceschoir"),
koroyu silme ve hesabı silme uygulamadan çalıştı; uzak DB'de kullanıcı/koro/
Drive satırı 0. Bulunan açık: koro silinince Google yenileme anahtarı Vault'ta
kalıyordu → `20261111120000_drive_secret_cleanup.sql` (tetikleyici + sahipsiz
anahtar temizliği), yerelde pgTAP 86/86, **uzak projeye uygulandı** (sahipsiz anahtar 0).
Yeni: giriş ekranında KVKK açık rıza kutusu + gizlilik bağlantısı (kutu
işaretlenmeden kod gitmez); iOS gizlilik manifesti e-posta, ad, kullanıcı
kimliği, ses ve kullanıcı içeriği beyan ediyor (hesaba bağlı, yalnız işlev,
takip yok), `verify_ios_ipa.py` bu listeyi şart koşuyor (16/16); `site/`
altında ana sayfa, Türkçe gizlilik+KVKK, İngilizce gizlilik (yayında değil).
Kalite kapısı **1596 test + 6 skip**. Açık: simülatörde dosya olmadığından
uygulamadan uzak yükleme denenmedi (sunucu yolu gerçek Drive'da yerelde
doğrulanmıştı); siteyi `vocalart.app`'te yayınlama; Google uygulamasını
yayına alma; KVKK metninin hukukçu kontrolü (yurt dışı aktarım dayanağı:
açık rıza mı standart sözleşme mi); alan adı otomatik yenileme.

**2026-11-11 — CHOIR-B6 giriş e-postası (Resend SMTP):** Kullanıcı
`vocalart.app` alan adını Cloudflare'de aldı, `mail.vocalart.app` Resend'de
doğrulandı (bölge ap-northeast-1), Supabase özel SMTP'si açıldı (gönderen
`koro@mail.vocalart.app`). "Magic link or OTP" ve "Confirm sign up"
şablonları 6 haneli kod şablonu; uzak projede kod uzunluğu 8'den **6**'ya
(uygulama 6 bekliyor), süre 3600'den 600 sn'ye indirildi; e-posta sınırı
30/saat, aynı adrese 60 sn. Gerçek deneme: `auth/v1/otp` 200, kod e-postası
kullanıcının Gmail'ine ulaştı. Açık: uygulama içinden kodla giriş ve tüm koro
akışı uzak sunucuda denenmedi; test kullanıcısı (kullanıcının Gmail'i) uzak
projede duruyor; alan adında otomatik yenileme kapalı (kullanıcıda).

**2026-11-11 — CHOIR-B5 uzak Supabase kuruldu (Mumbai):** Kullanıcı var olan
`vocalart-koro` projesini (ap-south-1) seçti; ADR-041'deki AB bölgesi kararı
buna göre güncellendi (KVKK yurt dışı aktarım açık). `db push` 4 migration,
`media`/`drive-oauth`/`account` deploy (verify_jwt kapalı, token fonksiyonda),
sırlar (Google istemcisi, yeni `DRIVE_STATE_SECRET`, `FUNCTIONS_PUBLIC_URL`),
Google OAuth istemcisine uzak yönlendirme adresi eklendi. Duman testi: üç
fonksiyon giriş yokken 401, bozuk callback 400. Açık: SMTP (Resend) + 6 haneli
kod şablonu (kayıtlı olmayanlara giriş e-postası gitmez), auth ayarlarının
uzak projeye aktarılması, uzak sunucuyla uygulama derlemesi ve uçtan uca
deneme, Google uygulamasının yayına alınması, KVKK metni.

**2026-11-11 — CHOIR-B4 hesap silme (App Store 5.1.1(v), ADR-041):**
Çevrimiçi koroda giriş yapan herkes koro sekmesinden **Hesabı sil** der, onay
penceresinde ne silineceğini görür. Sunucu: Edge Function `account/delete`
(şef koro sahibi olduğu sürece 409, kişinin kendi kayıt/sesli not dosyaları
koronun Drive'ından kalıcı silinir, Drive hata verirse hesap kalır) ve
`_delete_account` (yalnız service role; yazdığı geri bildirimler + kullanıcı;
üyelik, istek, kayıt, medya satırı cascade). Şef önce koroyu siler. Silinince
cihaz çıkış yapar, çevrimiçi korolar cihazdan kalkar. **pgTAP 84/84** (+14),
**Deno 7/7** (+2: şef reddi, Drive hatasında hesap kalır, dosya Drive'dan
kalkar, liderin notu kalır), entegrasyon **4/4** (gerçek yerel Supabase +
Edge Functions, disk-Drive), ekran testleri 2 yeni, kalite kapısı **1596 test
+ 6 skip**. Açık: gerçek Google Drive'da silme denenmedi; şefin repertuvar
dosyaları ve koro silinince Drive temizliği hâlâ yok; uzak projede
`account` fonksiyonu deploy edilmedi; hesap silmenin mağaza incelemesi
yapılmadı.

**2026-11-10 — CHOIR-B2 Drive klasör yerleşimi, gerçek Drive'da doğrulandı
(ADR-041):** Koro dosyaları koro hesabının Drive'ında
`Vocalart/<Koro>/Eserler/<Eser>/{MIDI ve nota, Kayıtlar/<Parti>}` ve
`Vocalart/<Koro>/Kaynaklar/{Notalar, Prova kayıtları, Diğer}` altında;
dosya adı "tarih · ad · ödev · deneme N", sesli not kaydın yanında
(`_shared/layout.ts`, `media/upload` `work`/`shelf`/`part` alır, klasör id'leri
önbellekte). Yerel sunucu + gerçek Google: koro hesabı izni verdi; şef MIDI ve
nota (eser + Kaynaklar), soprano korist kaydı, soprano partisyon şefinin sesli
notu → **6/6 upload → finalize → GET aynı bayt**, Drive API ile listelenen ağaç
tasarımla birebir. Dosyalar sentetik baytlardı (çalınabilir ses/nota değil).
**pgTAP 70/70, Deno 5/5, kalite kapısı 1594 test + 5 skip.** Açık: uygulama
ekranlarıyla (simülatör/cihaz) gerçek Drive akışı, uzak proje, Drive'da elle
silinen klasörün önbellekte kalması, eser adı değişince eski klasör, koro
silinince Drive temizliği; iki deneme klasörü koro Drive'ında duruyor.

**2026-11-10 — CHOIR-B2 gerçek Google Drive denemesi (yerel sunucu):** Koro
hesabının (agoravoiceschoir@gmail.com) Google Cloud projesinde Web OAuth
istemcisi oluşturuldu; uygulama "Testing" durumunda, koro hesabı test
kullanıcısı (yayına alma için ana sayfa + gizlilik politikası adresi gerekiyor;
Testing'de Drive izni 7 günde düşer). Yerel Edge Functions gerçek Google ile:
izin sayfası → "Drive bağlandı", `Vocalart · Drive Deneme` klasörü
(Kayıtlar/Repertuvar/Sesli notlar) koro Drive'ında oluştu, `media/upload` →
Google'a doğrudan PUT → `finalize` → `GET` aynı baytları döndü. Uygulama
ekranlarıyla (simülatör/cihaz) gerçek Drive akışı henüz denenmedi; uzak
Supabase projesi ve SMTP ayarı yok.

**2026-11-10 — CHOIR-B2/B3 Drive, repertuvar, ödev, kayıt ve partisyon
süzgeci (ADR-041):** Çevrimiçi koronun ödev/kayıt ekranları mevcut koro
ekranlarıdır; `ChoirStore` sunucudaki koroyu aynalar (`ChoirRemote`,
`syncOnline`), değişiklik önce sunucuya gider, dosyalar ilk kullanımda iner
(`ensureMedia`). Şef: koro sayfasından Drive'ı tarayıcıda bağlar (koro hesabı,
`drive.file`); MIDI/nota/prova kaydı ve ödev sunucuya ve Drive'a gider. Korist:
kaydı paylaşım sayfası yerine yükler; aynı partideki gönderilmiş kayıtları
dinler. Partisyon şefi: "Partimin kayıtları" kuyruğu, dinle → **Şefe gönder**
(not isteğe bağlı) / **Tekrar iste** (not zorunlu), sesli not. Şef kuyruğu
yalnız ulaşan kayıtlar. Cihazdan çıkma: ayrılma/çıkarılma/silme/çıkışta koro
cihazdan silinir. Sunucu: `20261110180000_choir_drive_media.sql` (media,
choir_items, choir_drive + Vault, `can_upload_media`, `can_read_media`,
`put_item`, kayıt sahiplik kontrolü), Edge Functions `drive-oauth` + `media`.
**pgTAP 70/70, Deno 4/4, entegrasyon 3/3** (gerçek yerel Supabase + Edge
Functions + disk-Drive: bağlama, MIDI, ödev, kayıt, başka parti reddi, şef
bekler, lider sesli notla gönderir, şef dinler ve geri döner), uçtan uca
sahte sunucu testleri 8/8, ekran testleri 2/2, kalite kapısı **1594 test +
5 skip**. Açık: gerçek Google Drive ile hiç denenmedi (Google Cloud OAuth
istemcisi ve uzak proje kullanıcıda), Drive'daki dosyalar koro silinince
silinmiyor, PDF nota kayıt ekranında görünmüyor (Faz 4), AAC sıkıştırma yok
(2 dk WAV ≈ 10 MB), push bildirim yok, cihaz/pilot denemesi yok.

**2026-11-10 — CHOIR-B1b Faz 1 ekranları (çevrimiçi koro, ADR-041):**
Yalnız `--dart-define=SUPABASE_URL/SUPABASE_KEY` verilen derlemede açılır;
verilmezse koro modülü eskisi gibi cihazda. Koro sekmesinde: e-posta + 6 haneli
kodla giriş, koro kur, davet kodu + QR (paylaş, yeni kod eskisini iptal eder,
iptal), kodu yaz/QR okut → koro adı → ad + parti → katılma isteği (bekleyen
istek görünür, geri alınabilir), şef: istekleri onayla/reddet + partiyi
belirle, üyeleri partiye göre listele, parti değiştir, partisyon şefi yap,
çıkar, koroyu sil; korist: partisi, üyeler, ayrıl. Ödev/kayıt hâlâ cihazda;
çevrimiçi koroda "Drive bağlanınca" notu. Yeni SQL: `my_join_requests`,
`cancel_join_request`, `delete_choir`; giriş kodu e-posta şablonu. İzinler:
iOS kamera açıklaması (TR/EN), Android INTERNET + CAMERA (APK doğrulayıcı
listesi güncellendi). **pgTAP 42/42**, gerçek yerel Supabase'e karşı
entegrasyon testi 2/2 (katılım→onay→parti→partisyon şefi→başka koro reddi→
ayrılma→silme; Mailpit'ten kodla giriş), ekran testleri 9/9, kalite kapısı
**1584 test + 4 skip** (2'si isteğe bağlı entegrasyon). iOS simülatör derlemesi
geçti; simülatörde koro kartı ve giriş ekranı açıldı, uçtan uca simülatör akışı
tamamlanmadı. Açık: uzak Supabase projesi, Apple/Google girişi, gizlilik
manifesti/mağaza etiketleri (sunuculu derleme e-posta/kimlik toplar),
gerçek cihaz QR okuma, Faz 2 Drive.

**2026-11-10 — Ses aralığı dairesel kadran:** `RangeDial` (270° kadran,
ölçülen aralık yay + yelpaze, uç notalar dışta) aralık testi sonucunda ve
Gelişim kartında düz çubuğun yerini aldı. 1575 test geçti; gerçek cihazda
görsel kontrol yapılmadı.

**2026-11-10 — CHOIR-B1a koro sunucusu: yetki kuralı + şema (ADR-041):**
Kullanıcı kararları: Drive ana dosya deposu (koro adına hesap), PDF nota,
kaydı aynı parti + partisyon şefi dinler, şef yalnız partisyon şefinin
"şefe gönder" dediğini görür, tek şef, Apple/Google/e-posta girişi, pilot
35 kişilik kendi koro. Kod: `ChoirMember.leadsPart`, `SubmissionStatus.forwarded`
+ `forward`/`requestRetake`, saf Dart `ChoirAccess`; `supabase/` (config +
`20261110120000_choir_core.sql`: tablolar, RLS, katılım/parti/partisyon
şefi/kayıt/değerlendirme fonksiyonları). **pgTAP 33/33** (yerel Supabase:
korolar arası izolasyon, onaysız kişi, parti bazlı dinleme, şefe gönderilmeden
görmeme, doğrudan yazım reddi, çıkarılan üye, iptal edilen davet, anonim).
Kalite kapısı temiz: **1563 test + 2 skip**. Açık: Supabase/Google Cloud
hesapları (kullanıcı yetkisi), Drive Edge Functions, uygulamada giriş/katılım/
QR ekranları, uzak depo, PDF nota görüntüleme; gerçek cihaz ve pilot yok.
Plan: Faz 1 hesap+katılım → Faz 2 Drive+repertuvar → Faz 3 kayıt+süzgeç →
Faz 4 PDF nota, push, AAC, universal link.

**2026-11-10 — Sonuç ekranı sadeleşti + HeroCard sağ boşluk hatası giderildi:**
`HeroCard` içeriği artık kartın tüm genişliğini alır (skor halkası ortada).
`SessionEnd`: ortalı başlık, tek özet satırı, ince seri satırı, kanıtlar tek
kartta, sonraki adım tek dokunulabilir satır. Ölçüm/skor mantığı değişmedi.
Ses aralığı testi sonucu da aynı düzene taşındı (HeroCard'da aralık, puan
kartı, klavye, açılır ses grubu grafiği, sabit alt butonlar). Kalite kapısı
temiz: **1548 test + 2 skip**. Ritim tekrarı sonucu da taşındı (sabit tek
birincil buton, bilgi kartı, seçenek listesi). Cihazda görsel kontrol
yapılmadı; kullanılmayan akor tanı ekranı taşınmadı.

**2026-11-10 — Ritim tekrarı: kabul gevşetildi + canlı noktalı yeni ekran
(kullanıcı kararı; kod + test):** Zamanında ±10→±50 ms, eşleşme ±120→±160 ms,
0.8–1.25× sabit tempo sapması uyarlanır (uyarı kalır), ustalık |sapma| 60→80 ms;
analizör v2, v1 kohortu ayrı. Ekran trainer diliyle yeniden tasarlandı: dinlerken
vuruşlar yanar, dokunurken her nokta anında renkli belirir, sonuçta bağlı çiftler
ve sayaçlar. Ortak `RhythmTrack` Alkışla ritim'de de kullanılıyor. Kayıtlı alkış
sesinde art arda çalışta kırpma/çıtırtı giderildi (choke + headroom). Kalite
kapısı temiz: **1548 test + 2 skip**. Eğitimci kalibrasyonu ve cihazda dokunma
gecikmesi ölçümü yok.

**2026-11-10 — Alkışla ritim: 10 el alkışı animasyonu (kod + test):** Yeni
`ClapStage`: eller dinleme sırasında vuruşa önceden kapanır, temasta basılma/
esneme/sarsıntı, sönümlü geri açılma; 3/4 görünüm el çizimi. 10 stil seçilebilir
(Klasik, Ses halkası, Kıvılcım, Hız izi, Tebeşir tozu, Palmas, Kapalı avuç, Işık,
Dalga formu, Notalar), seçim kalıcı. Dinleme turunda artık kullanıcının verdiği
kayıtlı alkış çalar (`post-punk-clap.wav` → mono 48 kHz `assets/audio/clap/
clap.wav`; okunamazsa sentez). Lisansı teyit bekliyor. Kalite kapısı temiz:
**1544 test + 2 skip**. Cihazda akıcılık ve ses–
görüntü hizası denenmedi.

**2026-11-10 — P5 doğrulama pilotu hazırlığı (belge + araç; veri YOK):**
`docs/research/PILOT_PROTOCOL_2026-11.md` (perde ≥100 etiketli holdout, alkış,
aralık test–tekrar, 4 haftalık kart; önceden kayıtlı ölçüt yordamı; rıza/hak/
silme taslağı; ikili etiketleme; karar kapıları tablosu) ve `docs/research/pilot/`
(kayıt rehberi, manifest ve meta şablonları, taslak ölçüt dosyası, rıza TASLAĞI).
`tool/benchmark/pilot_analysis.dart`: manifest + WAV'ları `AudioFixtureLoader`
ile okur, `app-yin`/`yin+fallback`/`mpm` için sınıf×sonuç, ±50/±40 c, oktav,
çekimserlik, yanlış-başarı, cihaz/route/oda kırılımı, Wilson aralıkları ve
Cohen kappa üretir; veri yoksa açık hata (çıkış 2); yalnız humanRecording +
holdout karar tablosuna girer; hüküm yalnız dondurulmuş ölçüt dosyasıyla.
Kalite kapısı temiz: **1538 test + 2 skip**. **Hiçbir pilot sonucu yok;
BENCH-01/VAD-01/CAL-02 açık.** Yazılmadı: alkış/aralık/kart analiz betikleri,
izinli yerel günlük dışa aktarma (kart verisi bunsuz toplanamaz), CPU/frame
ölçümü. Katılımcı, rıza, hukuk incelemesi, eğitimci etiketi ve ölçüt
dondurma sizde.

**2026-11-09 — P4 `exam` rotasına tekrar alıştırması (kod + test):** Yalnız
`exam` hedefi ve günlük süre >5 dk iken rotada bir "Tekrar alıştırması" adımı:
melodi yankısı ve alkışla ritim dönüşümlü (son türün tersi; ilk kez melodi;
bugün yapıldıysa bugünün türü). Adım mevcut ekranları açar; bir tur bitince
"yapıldı" olarak işaretlenir (`echoLast`/`echoDay`, geriye uyumlu) — XP, seri,
ustalık, geçmiş ve lab seviyeleri DEĞİŞMEZ. Rota `stepCount` yeni adımı sayar
(10 dk: nefes + ders + tekrar); diğer hedeflerin ve hedefsiz eski kayıtların
rotası aynı. `pendingContent` (exam) 2/3/4 sesli tekrarın kayıt beklediğini
söylüyor; 2/3/4 sesli placeholder kapalı. Kalite kapısı temiz: **1525 test +
2 skip**. Cihazda denenmedi; melodi yankısı yalnız canlı ses olan cihazda
açılır (testte açılmıyor, uyarı gösteriyor); adım metinleri eğitimci onaysız;
ekrandaki "~N dk" ayarı rotadan hesaplanmıyor (kullanıcı seçimi), bu yüzden
süre hesabı değişmedi.

**2026-11-09 — P3 yıldız eşiği, kapı kanıtı ve başarısız kapı önerisi (kod +
test):** 3★ eşiği ≥%90 (2★ ≥%80, %80 geçme, 12/20 soru, ders=her zaman tamam ve
kilit mantığı aynı); yıldız "pratik göstergesi, ustalık değil". Kapı başına son 3
deneme günlüğü (`gateAttempts`: doğru, sorulan, gün; yerleştirme durakları dahil,
eski kayıt boş yüklenir) ve **yalnız gösterge** "pekişti" (≥2 gün, ≥36 soru,
birleşik ≥%80): ders yolunda kapı düğümünde küçük rozet ("iki ayrı günde
doğrulandı"), kilit/rota/yıldızı etkilemez. Başarısız kapıda tek öneri "Önceki
dersi tekrar et" + "Yeniden dene". Simülasyon: gerçek %90'da 3★ ders %35→%74.
Kalite kapısı temiz: **1507 test + 2 skip**. Eşikler taslak; pilot, cihaz ve eğitimci
onayı yok. Açık: 1,8× yazıda ders yolu düğümlerinde (eski) 6 px taşma.

**2026-11-09 — P2 aralık skorundan genişlik çıkarıldı (kod + test):** Puan =
%62,5 doğruluk + %37,5 ilk deneme (`rangeScoreModelVersion` `match-1`);
doğruluk 40 cent kenarından tam isabete 0–100 yayıldı. Genişlik/bant
betimleyici: sonuç ekranı önce "E3–B4 · N yarım ses", sonra "Eşleme", sade not
("ses tipi veya yetenek değil"), sıra metni "kendi önceki denemelerine göre".
**Eski aralık skorları silinir** (`rangeScoreModel` anahtarı; koroRange ve
diğer veriler korunur). `range_ladder.dart` ve 40 c/2 deneme kuralı değişmedi.
Kalite kapısı temiz: **1488 test + 2 skip**. Gerçek şarkıcı/cihazda denenmedi; ölçülen
aralığın düşük gürültülü şarkıcıda eksik çıkması sürüyor.

**2026-11-09 — P1 Alkışla ritim tempo normalize kuralı (kod + test):** İlk alkış
hâlâ çapa; alkış sayısı ritimle eşitse ilk→son alkış süresi referans süreye
ölçekleniyor (`normalizeClapTempo`), sonra aynı ±120 ms ve 0 eksik/0 fazla.
%15'ten fazla tempo sapmasında sonuçta sessiz not ("Tempo ≈ %N hızlıydı/yavaştı");
geçme/skor/XP etkilenmez. Seviye sırasına ritim süresi eklendi (senkop, vuruş
dışı, süre, en kısa aralık, vuruş sayısı); **mevcut `clapLevel` değerleri yeni
sıraya göre farklı ritme denk gelebilir**. Simülasyonda corr(geçme, seviye)
−0,06 → −0,37. Kalite kapısı temiz: **1484 test + 2 skip**. Gerçek insan alkışı ve cihaz
denenmedi; dokunmatik "Ritim tekrarı" ayrıca doğrulanmadı.

**2026-11-09 — P0 tekrar kartı büyüme eşiği (kod + test):** Doğru cevap yarı
ömrü artık kart vadesi gelince (Δ ≥ `dueFraction`·h, `dueFraction` =
log2(1/reviewTarget) ≈ 0,234) iki katına çıkarır; eskiden h/2 gerekiyordu ve
yarı ömür tavanı ≈ 4× ziyaret aralığında kalıyordu. `memoryModelVersion`
`hlr-lite-2`: **kullanıcıların mevcut tekrar kartları sıfırlanır** (xp, düğüm,
gün korunur). ×2/÷2, 0,5–60 sınırı, `reviewTarget`, tur boyu, `dueCards`
değişmedi. Simülasyon (sentetik, pilot verisi değil): günlük gelen 90 günde
≤12 tekrar ve h=60; haftalık ≤8; %85 doğrulukta <40. Kalite kapısı
temiz: **1477 test + 2 skip**. Cihazda/öğrenciyle denenmedi.

**2026-11-09 — PLACE-01 hedef parkuru, seviye ve yerleştirme (kod + test):**
Hedef sıralı bir parkur seçiyor (Akor/Dizi/Yürüyüş ilk kez rotada); girişte
ayrı seviye adımı (yeni / biraz / tecrübeli). Yerleştirme yolun kendi
kapılarıyla, %80 kuralı aynı, sonuç belli olunca erken biter (12'de 10
doğru / 3 yanlış); tecrübeli sondan bir önceki ara duraktan başlar, kalırsa
iner. Doğruluk tam uzunluğa bölünür (yıldız şişmez). Ayarlar'dan seviye ve
"Seviyemi bul". **1470 test + 2 opt-in skip**. Açık: parkur sırası ve
metinler eğitimci onayı, kapı ayırt ediciliği (±1 durak), `exam` için
tekrar slotu kararı, cihaz/öğrenci denemesi.

**2026-11-09 — BENCH-MODEL-01 model/ağırlık/yük incelemesi (ölçüm + belge,
uygulama kodu değişmedi):** `tool/benchmark/` (4 betik) ve
[rapor](docs/research/VOCAL_MODEL_BENCHMARK_2026-11-09.md). Sentetik ses
benzeri sinyallerde YIN çekirdeği C2–C6'da ±2 c, SNR ≥10 dB'de sağlam, 5 dB'de
çöküyor (kalite kapısı 15 dB); MPM dayanıklı. Skor: tek ses skorunda 50→50,5 c
için 45 puan uçurum ve vibrato "kararsız" (aktif uygulamada bağlı değil);
aralık skorunda genişlik %60 ve ölçüm eşleme doğruluğuna duyarlı; 12 soruluk
kapı düşük ayırt edici (%85'lik öğrenci %74 geçer). Müfredat: 1310 puanlı
sorunun tamamı algı, ses üretimi ölçülmüyor; zor öğeler 4–9× az çalışılıyor.
Tekrar kartında büyüme eşiği hatası: günlük kullanıcıda 90 günde 90 tekrar
(tek sabitle ~10). Tüm veri sentetik/simülasyon; kalite kapısı format+analyze
temiz, **1452 test + 2 opt-in skip** (ritim betiği dahil son koşu).
Ek: alkışla ritim ölçüldü (`rhythm_benchmark.dart`): mükemmel bilen
performansçının geçme oranı ritim süresiyle −0,99, seviye sırasıyla −0,06
(mutlak ±120 ms kuralı); detektör jitter'ı ~1,5 ms. Rakip/eğitim mimarisi
karşılaştırması (rapor §6b): açılan Türk konservatuvar kılavuzlarında cevap
biçimi tekrar (şarkı/alkış/kalem), çoktan seçmeli işitme maddesi bulunamadı;
uygulamada ezgi/ritim tekrarı var ama rota ve ilerleme dışında; `exam` hedefi
adlandırma yoluna bağlı. Hedefe göre hüküm: kulak eğitimi evet, sınav bugünkü
hâliyle hayır, şan/ses hazırlık katmanı. Açık: gerçek insan/yankı/cihaz
benchmark'ı (BENCH-01), eğitimci kararı (aralık skoru, kapı, tolerans, `exam`
rotası, ritim kuralı), HLR kalibrasyonu. Hiçbir rubrik/tolerans/sabit
değiştirilmedi.

**2026-11-09 — QA-INT-02 akor ve dizi adları anlatımı (kod + test):** Akor
ve dizi açıklamaları jargonsuz; iki yeni "nasıl okunur?" slaytı; tanış
sayfasında notaları adıyla gösteren klavye (akor) ve adım kalıbı (dizi);
soru ekranı yardımı akor ve dizilere genişledi. **1452 test + 2 opt-in
skip**. Açık: eğitimci onayı, akor dizisi adları, cihaz denemesi.

**2026-11-09 — QA-INT-01 aralık adları anlatımı (kod + test):** Aralık
açıklamaları jargonsuz; "Başlarken"de "Aralık adları nasıl okunur?"
(sayı, yarım ses, küçük/büyük = m/M, tam/artık); her yeni aralıkta tuş sayan
klavye; soru ekranında sessiz "Bu adlar ne demek?" / "?" yardımı.
**1447 test + 2 opt-in skip**. Açık: cihaz/yeni başlayan denemesi, eğitimci
onayı, akor ve dizi adları için benzer yardım.

**2026-11-09 — AUDIO-PIANO-02 patlama düzeltmesi (kod + test):** Vuruş
ortasından başlayan kayıtlar sessizlikten tek örnekte 0,28'e sıçrıyordu.
Notalara 5 ms kosinüs giriş/kosinüs sönüm, kayıt sonunda kesilme yerine
sönüm; ses aralığı testi de örnekleyiciden; eğitim sesleri yarıda
kesilirken ~30 ms kısılır (ölçüm akışları hariç). **1440 test + 2 opt-in
skip**. Açık: hoparlörde dinleme ve yeni IPA.

**2026-11-09 — AUDIO-PIANO-01 kayıtlı piyano (kod + test):** Piyano
tınısında tek nota sesleri (nota, ardışık aralık, dizi, ezgi) kullanıcının
izinli kaydından çalar; siyah tuşlar ±1 yarım ses kaydırma, kayıt başı
sessizliği kırpılır. Akor/eşzamanlı aralık ve A5+ notalar bütünüyle synth'te
(tek seste tını karışmaz); mikrofonlu tanı referansı bilerek synth.
**1438 test + 2 opt-in skip**. Açık: cihazda dinleme/gecikme, siyah tuş ve
A5+ kayıtları, hazır akor kayıtları.

**2026-11-09 — QA-NOTE-01 tek nota adlandırması + açılışta dil (kod + test):**
TestFlight bildirimi: ders adı "Do ve Mi" derken şıklar "C/E" idi. Ders
başlıkları, ipuçları ve örnekler artık öğrencinin notasyonunu izliyor
(`NoteNames`). Evet/hayır düğmeleri cevaptan önce nötr (önceden "Evet" hep
yeşildi). Karşılamada Türkçe/English seçimi. **1434 test + 2 opt-in skip**.
Açık: "başka şık yeşil" bildiriminin ekranı kesinleşmedi; kayıtlı piyano
(E1–G5 beyaz tuşlar, izinli) ile soru seslerinin refactor'u onay bekliyor.

**2026-11-09 — UX-MOTION-02 hareket dili uygulamaya yayıldı (kod + test):**
Ortak sayfa geçişi (Android'de yükselip belirme, iOS'ta yerel Cupertino),
soru ekranında doğruya zıplama / yanlışa sallanma, ders sonunda kademeli
giriş + dolan skor halkası + kazanılmış kutlamaya ses (ders → başarı,
ara durak/final → fanfar), ders yolunda düğümlerin sırayla belirmesi. Kural:
kulak eğitimi soru/karşılaştırma ekranlarında ve referans ses çalarken arayüz
notası yok. Kalite kapısı temiz, **1427 test + 2 opt-in skip**. Açık: cihazda
ses/akıcılık, VoiceOver/TalkBack, Bugün/Gelişim sekmeleri ve mikrofonlu
ekranlarda hareket dili.

**2026-11-09 — UX-MOTION-01 rehberli, müzikal ilk açılış (kod + test):**
Onboarding `karşılama → isim → hedef → süre → hazır` oldu. Mor ses küresi
rehber olarak "yazıyor…" balonuyla konuşur; isim isteğe bağlı ve her harf
pentatonik bir notayla karo olarak belirir; seçimler ve adımlar kısa
sentezlenmiş notalarla yanıt verir, sonda akor + küçük patlama. Ortak hareket
dili `lib/trainer/ui/motion.dart`, sesler `lib/trainer/audio/ui_sounds.dart`
(lisanslı ses yok, Ayarlar'da kapatılabilir, hareket azaltmaya uyar). Kalite
kapısı temiz, **1424 test + 2 opt-in skip**. Açık: cihazda ses/gecikme/sessiz
anahtar, VoiceOver, kullanıcı algısı; hareket dilinin diğer ekranlara
yayılması (sayfa geçişleri, ders/sonuç ekranları) sonraki dilim.

**2026-11-09 — PATH-01 ders yolu ve kutlama (kod + test):** Beceri ekranı
zikzak ders yoluna döndü; geçilen düğümden sonra "Devam et" sıradaki dersi
açar. Kutlama kademeli ve yalnız kurulan olaya bağlı: ders → küçük patlama,
ara durak → havai fişek, final/beceri sonu → kupa. Serbest çalışma, yanıtsız
oturum ve geçilemeyen kapı kutlanmaz; skor/eşik/XP değişmedi. Kalite kapısı
temiz, 1416 test + 2 opt-in skip. Açık: simülatör/cihaz uçtan uca turu,
VoiceOver, hareket/haptik kullanıcı algısı. Sıradaki önerilen dilim:
dürüst karşılaştırma mesajları (kendi geçmişi + yayımlanmış aralık normları);
"%x kullanıcıdan iyi" sunucu ve onaylı toplu veri olmadan gösterilmez.

**2026-11-09 — WIDE-03 sade sonuç (kod + test):** Ders sonu artık
“tamamlandı” ile doğruluğu ayırır; yanıt yoksa “ölçülmedi” der, puan
göstermez. XP başlıktan çıktı ve “pratik puanı, beceri ölçümü değil” diye
etiketlendi; Gelişim'de “Pratik seviyesi” aynı açıklamayı taşır. Tek
“Sonraki adım” kartı: karışanların kaydedilmeyen kısa tekrarı ya da sıradaki
ders. Skor/eşik/XP formülü değişmedi. Kalite kapısı format 424/0, analyze
temiz, **1402 test + 2 opt-in skip**; ses kapsamı hash ile aynı. Mikrofonlu
egzersiz sonuçları bu dilimde ele alınmadı. Sonraki dilim: WIDE-04 insan ve
erişilebilirlik pilotu (gerçek katılımcı/cihaz gerekir) veya WIDE-05.

**2026-11-09 — WIDE-01/02 ilk dilim (kod + test):** Onboarding
`karşılama → hedef → süre → hazır` oldu; mikrofon, aralık ve hatırlatma ilk
ihtiyaç anına taşındı. Altı hedef (`PracticeGoal`) günlük rotayı yalnız hazır
içerikten kurar; konuşma/sahne sessizce aralık dersine düşmez, hazır olmayan
içerik “Hazırlanıyor” notuyla görünür. Hedefi olmayan eski kayıtların rotası
birebir korunur; yarım kurulum yeni adıma eşlenir. Ayarlar'da hedef ve günlük
süre değiştirilebilir. Tam kalite kapısı format 423/0, analyze temiz,
**1395 test geçti, 2 opt-in skip**; ses kapsamı hash ile değişmedi. Açık:
Maestro/simülatör ve cihaz turu, VoiceOver/TalkBack, 18–29/30–44/45–59/60+
insan turu (`not_run`), eğitimci onaylı ses hazırlığı/konuşma içeriği.
Sonraki dilim: WIDE-03 sade sonuç ve sonraki adım.

**2026-11-09 — WIDE-AUDIT-01 ürün incelemesi (yalnız belge):** Kullanıcının
geniş kitle hedefi için güncel aktif TrainerApp akışı incelendi. Hedef bazlı
kısa onboarding/günlük rota, eğitimci onaylı ses hazırlığı, porte ve
konuşma/sahne içerikleri önceliklendirildi. Ayrıntılar:
[ürün incelemesi](docs/product/VOCALART_GROWTH_AUDIT_2026-11-09.md),
[yaş grupları ve otomasyon protokolü](docs/product/VOCALART_USABILITY_PROTOCOL_2026-11-09.md),
[uygulama promptu](docs/product/VOCALART_IMPLEMENTATION_PROMPT_2026-11-09.md).
WIDE-01–11 öneridir; uygulama veya yeni otomasyon geliştirilmiş sayılmaz.
Bu oturumda `dart tool/quality_check.dart`: format 420/0, analyze temiz,
1381 test geçti, 2 opt-in skip. İnceleme sırasında alınan lib/test/tool
hash envanteriyle son karşılaştırmada fark yok; ses algoritması değiştirilmedi.
Gerçek yaş grubu/cihaz/eğitimci pilotu yapılmadı; mevcut kullanıcı değişiklikleri
korundu. Sonraki önerilen dilim WIDE-01/02; mevcut dış kabul kapıları açık.

**Tarih:** 2026-11-09 (son güncelleme: QA-INT-02 akor ve dizi adları)
**Durum:** Faz 1 — güvenilirlik sözleşmeleri, yerel kayıt laboratuvarı, deneysel DSP/worker, kalibrasyon/kalite kapısı ve misafir uygulama kabuğu kod-test seviyesinde. Tek ses skor ekranı hâlâ simülasyon; fiziksel cihaz, insan sesi benchmark'ı, eğitimci içerik onayı ve öğretim pilotu kapıları açık. **Hiçbir modül cihazda/pilotta doğrulanmış veya yayında değil.**
**Sahip:** Mennan Sevim  
**Platform:** Flutter mobil uygulama; ileride web ve öğretmen paneli

**2026-11-09 — HUM-06a güvenli hizmet operasyonları sözleşmesi:** İlk 20
kabul edilmiş pilot kaydı için bağımsız QA gereksinimini yalnız politika bayrağı
olarak taşıyan; atama, yeniden kayıt, eğitimci değişimi, bekleme, ileri tarihli
gecikme, erişim geri çekme, iptal ve teslim geçişlerini UTC kronolojiyle
sınırlayan saf domain çekirdeği eklendi. Yeniden kayıt eski eğitimci erişimini
ve deadline'ı temizler; yeni kayıt revision artırarak triage'a döner. QA kaydı
teslimden sonra, izin referansıyla ve teslim eğitimcisinden farklı reviewer ile
kurulur. İtiraz yalnız teslim sonrası süre içinde açılır ve bir kez çözülür;
ikinci değerlendirme veya hizmet hakkı yalnız önerilir, ledger/ödeme/iade
değiştirilmez. 11 adversarial test ve HUM-02a–05a regresyonları geçti. Gateway
backend yokken fail-closed. Tam kalite kapısı format 420/0, analyze temiz,
**1381 test geçti ve 2 opt-in test skip edildi**. Bu kod gerçek erişim iptali,
silme, QA, bildirim, hak iadesi veya finansal iade değildir.

**2026-11-09 — HUM-05a güvenli öğrenci teslim sözleşmesi:** Eğitimci yorumu
ile AI koçunu aynı içerik türü gibi göstermeyen öğrenci domain sınırı eklendi.
Eğitimci teslimi authored/delivered kronolojisini korur; AI kartında eğitimci
kimliği, atama ve kanıt alanları yoktur. Dahil tek açıklama sorusu yalnız
`available → submitted → answered → closed` ilerler; tekrar soru, adım atlama,
yanlış eğitimci, süresi geçmiş pencere ve geriye giden zaman reddedilir. Push
payload exact schema/event/opaque-token dışında soru, cevap, ses, skor veya
eğitimci içeriği taşıyamaz. Öğrenci yalnız teslimdeki benzersiz ödevleri
seçebilir; bu seçim mastery değildir. Gateway canlı backend yokken fail-closed.
9 adversarial test geçti; tam kalite kapısı format 418/0, analyze temiz,
**1370 test geçti ve 2 opt-in test skip edildi**. Bu kod gerçek yorum, push,
bildirim izni, günlük plan yazımı veya açıklama teslimi değildir.

**2026-11-08 — HUM-04a eğitimci atama/yorum domain sözleşmesi:** Gerçek
eğitimci paneli veya teslim varmış gibi davranmadan önce güvenli saf domain
sınırı eklendi. Atama; request, eğitimci ve qualification token'larını UTC
erişim aralığı ve iptal zamanı ile sınırlar. Yazılı geri bildirim yalnız aktif
atamadaki eğitimci token'ıyla kurulabilir; kayıt süresini aşmayan zaman kanıtı,
gözlemden ayrı olası açıklama, 1–3 güçlü yön, en fazla 2 öncelik, tam 3 benzersiz
katalog ödevi ve takip hedefi zorunludur. Koleksiyonlar immutable; teslim
gateway'i backend kimlik/audit yokken fail-closed. 8 adversarial test geçti;
tam kalite kapısı format 416/0, analyze temiz, **1361 test geçti ve 2 opt-in
test skip edildi**. Token eşleşmesi insan kimliğini, uzmanlığı veya yorumun
gerçekten insan tarafından yazıldığını kanıtlamaz; bunlar backend ve pilot dış
kapılarıdır.

**2026-11-08 — HUM-03a idempotent yerel hak ledger çekirdeği:** Plus insan
hizmeti için ödeme/entitlement iddiası taşımayan saf domain aggregate eklendi.
Süreli ve sınırlı grant'ler en erken sona eren aktif haktan rezervasyon yapar;
reserve/consume/restore geçişleri explicit UTC zaman, request token ve
idempotency key ister. Aynı isteğin ya da ağ tekrarının ikinci hak tüketmesi,
idempotency key'in başka komutta kullanılması, restore sonrası tüketim, çift
restore, süresi geçmiş ve tükenmiş grant fail-closed reddedilir. Audit event
ve snapshot'lar dışarıya değiştirilemez görünümle verilir. 8 adversarial domain
testi geçti. Tam kalite kapısı: format 414/0, analyze temiz, **1353 test geçti
ve 2 opt-in test skip edildi**. Bu in-memory sözleşme gerçek abonelik, ödeme,
sunucu transaction'ı, kalıcı ledger veya kullanıcı hakkı değildir.

**2026-11-07 — HUM-02a güvenli yerel eğitimci yorumu önizlemesi:** Plus
üyelik kartındaki akış önizlemesi artık hedef, tek soru ve paylaşılacak gelişim
özeti seçimlerini gösteriyor. `HumanReviewDraft`, kayıt seçimi ve sürümlü amaç
onayını bounded/fail-closed doğruluyor; `HumanReviewGateway` kapalı adapter'ı
backend, yetki, kapasite, hukuk, hak ve kayıt kapılarını açıkça bildiriyor.
Kayıt seçme, onay ve gönderim kasıtlı olarak kapalı: seçimler saklanmıyor,
dosya alınmıyor, hak tüketilmiyor ve dışarı veri gönderilmiyor. Gerçek
eğitimcinin kendi yazdığı yorum ile AI koçu ayrıştıran metin korundu. 5 domain
+ 3 widget testi ve ilgili rota regresyonları geçti; 320×720 ve 1,6× metin
ölçeği kapsandı. Tam kalite kapısı: format 412/0, analyze temiz, **1345 test
geçti ve 2 opt-in test skip edildi**. Bu servis/pilot/yükleme/ödeme kanıtı
değildir.

**2026-11-07 — REL-23 AAB→universal APK teslimat parity kapısı:**
`scripts/release/verify_android_delivery.py`, doğrulanmış AAB'den bundletool
ile geçici universal APK üretip bu APK'yı bağımsız REL-21 kapısından geçiriyor;
kimlik, sürüm/build, SDK, exact izinler, sertifika ve launch kaynaklarının AAB
ile birebir eşleşmesini zorunlu tutuyor. APKS arşivi bounded/path-safe okunuyor,
yalnız `universal.apk` çıkarılıyor; geçici dizin işlem sonunda siliniyor. Beş
adversarial test geçti. Güncel 1.0.0+12 AAB'den 76.817.611 byte universal APK
üretildi ve parity geçti. Sonuç açıkça `installed:false`, `uploaded:false`;
bu Play'in cihaz split üretimi, kurulum veya fiziksel çalışma kanıtı değildir.

**2026-11-07 — REL-22 Android AAB fail-closed doğrulama kapısı:** Play
teslim formatı için `scripts/release/verify_android_aab.py` eklendi. Bounded
ZIP/JAR yapısı, Google bundletool doğrulaması, pubspec sürüm/build exact-match,
kimlik, min24/target36, exact izin kümesi, Flutter `libapp.so`, markalı launch
renk/stil/ikon kaynakları ve tek imza sertifikası birlikte denetleniyor.
Bundletool 1.18.3 SHA-256 ile pinli; debug sertifikası yalnız explicit yerel
flag ile, üretim sertifikası yalnız beklenen SHA-256 ile kabul ediliyor. Beş
adversarial test geçti. Eski 1.0.0+1 AAB güncel +12 kaynakta reddedildi;
yeniden üretilen 1.0.0+12 yerel beta AAB (73.853.941 byte, SHA-256
`41a4ca46461021e32a36e39adaa6edb77c866ff8748dfc89eb4a0ae9b77b51ee`)
kapıdan geçti. İmza `Android Debug`; Play yüklemesi, gerçek keystore ve
fiziksel Android kabulü yapılmadı.

**2026-11-07 — REL-21 Android APK fail-closed doğrulama kapısı:**
`scripts/release/verify_android_apk.py`, APK'yı bounded ZIP olarak denetliyor;
pubspec sürüm/build exact-match, `com.mennansevim.vocalart`, min 24/target 36,
exact izin kümesi, Flutter `libapp.so`, Android 11-/12+ markalı launch
kaynakları ve imza sertifikası birlikte doğrulanıyor. Debug sertifikası yalnız
`--allow-debug-signing` ile yerel kanıt olarak kabul ediliyor; üretim imzası
beklenen SHA-256 verilmeden kabul edilmiyor. Beş adversarial Python testi
geçti. Eski 1.0.0+9 APK güncel pubspec 1.0.0+12 karşısında doğru biçimde
reddedildi; yeniden üretilen 1.0.0+12 yerel beta APK (76.780.216 byte,
SHA-256 `43b2a698733ca606d7dd7f2285b2db8c5f4a6366fec76e2a32cb8592fbc8363d`)
kapıdan geçti. Sertifika hâlâ `Android Debug`; mağaza AAB'si, Play kabulü ve
fiziksel Android QA yapılmadı. Proje kalite kapısı temiz: format 408/0,
analyze 0 sorun, **1337 test geçti ve 2 opt-in test skip edildi**.

**2026-11-06 — FX-10 noktalı nefes halkaları:** Kullanıcı isteğiyle
`BreathFlow` parçacıklı küreden, ses analizindeki halka efektine benzer
noktalı halkalara geçti (Apple Watch kadranı tarzı). Dışta 60 noktalı kadran
adım süresini doldurur (öndeki nokta en parlak, her 5'te bir büyük nokta);
içte 4 nokta halkası ortadaki boş alan ile nefes erişimi arasında akar. Al:
halkalar açılır ve içe akar; tut: neredeyse durur, küçük titreşimle
parıldar; ver: kapanır ve dışa akıp söner. Hız/dönüş EMA ile değişir,
duraklatınca halkalar süzülerek durur, ticker durur; azaltılmış harekette
halkalar sabit, yalnız açılıp kapanır. `breathAt`, rehber saati, renk geçişi
ve ekran mantığı değişmedi; mikrofon yok, ölçüm yok. Tam test **1337 geçti,
2 skip**; `lib`/`test` format temiz; analyze'da yalnız bu işe ait olmayan
`tool/brand/render_icons_test.dart` bilgisi. Al/tut/ver kareleri test
ortamında render edilip incelendi; **cihazda gerçek kare hızında
görülmedi.**

**2026-11-06 — REL-20 IPA 1.0.0+10:** FX-09 nefes akışını içeren çalışma
ağacından imzalı App Store IPA üretildi (`build/ios/ipa/Vocalart.ipa`,
SHA-256 `0df00194785cc05043c89b64da6cac5ff7f6c9f3875001473185fe8b023db607`);
yerel doğrulayıcı passed. Upload, TestFlight ve cihaz kabulü yok.

**2026-11-06 — FX-09 nefes akışı (Hazırla · nefes egzersizi):** Nefes
ekranındaki düz ilerleme halkası, parçacık akışıyla aynı görsel dile sahip
çekirdek efekt `BreathFlow` (`lib/trainer/ui/breath_flow.dart`) ile
değiştirildi. Al: ince parçacıklar kenardan içe süzülür, küre sinüs eğrisiyle
dolar (mor). Tut: küre dolu kalır, parçacıklar yüzeyde küçük doğal titreşimle
durur (mavi-yeşil). Ver: küre yavaşça boşalır, parçacıklar dışa süzülüp söner
(yumuşak yeşil). Renk EMA ile geçer, keskin değişmez; ince halka adımın
süresini doldurur. Efekt yalnız rehber saatini izler, mikrofon kapalı ve hiçbir
şey ölçülmez. Duraklatınca küre durur, havadaki parçacıklar söner, ticker
durur; azaltılmış harekette yalnız küre + halka. Sabit 512'lik parçacık havuzu
ve tek `drawVertices`. Küre boyu ekran yüksekliğine göre 168–220. 6 yeni test;
tam test **1337 geçti, 2 skip**, `lib`/`test` format temiz. `quality_check`
format/analyze adımı bu değişiklik dışındaki commit edilmemiş
`tool/brand/render_icons_test.dart` yüzünden kırmızı. Al/tut/ver kareleri test
ortamında render edilip incelendi; **cihazda ve eğitimci onaylı nefes
içeriğiyle görülmedi** (4·2·6 desen hâlâ taslak, EDU-01).

**2026-11-06 — REL-19 yerel Android beta release APK + izin daraltma:**
`RESONIA_CHANNEL=beta` release varyantı, yalnız yerel kanıt için explicit
debug-signing override ile üretildi (`app-release.apk`, 76.452.708 byte,
SHA-256 `cd937d250d113b26a52df1747016e8ed0a3daa0bc7ceb377b8629204108ead12`).
Artifact `com.mennansevim.vocalart`, `1.0.0+9`, min 24 / target 36 ve APK
Signature Scheme v2 doğrulamasından geçti; sertifika açıkça `Android Debug`.
Bağımlılıkların eklediği gereksiz READ_EXTERNAL/READ_MEDIA_* ve
ACCESS_NETWORK_STATE izinleri merge'de kaldırıldı; artifact yalnız mikrofon,
reboot, titreşim, bildirim ve Android'in signature receiver iznini taşıyor.
Tam kapı **1331 geçti, 2 opt-in skip**. Bu APK mağazaya yüklenemez; gerçek
keystore, imzalı AAB, Play kabulü ve fiziksel Android QA açık.

**2026-11-06 — UI-01d Android markalı açılış ekranı + iOS koyu tema:**
Android 11 ve öncesindeki launch drawable artık merkezlenmiş Vocalart marka
simgesini, Android 12+ sistem splash'i explicit simge + marka arka planını
kullanıyor; açık zemin iOS ile aynı krem `#F8F5EF`. iOS metin/vurgu renkleri
named dynamic asset'e taşındı; koyu temada patlıcan metnin koyu zeminde
kaybolması engellendi. Kaynak sözleşmesi 5/5, `ibtool`, analyze, debug APK ve
paketlenmiş `aapt2` kaynak tablosu temiz; tam kapı **1331 geçti, 2 opt-in
skip**. Fiziksel Android/iOS görsel kabulü ve imzalı release artifact açık.

**2026-11-06 — UI-01c markalı iOS açılış ekranı:** Varsayılan Flutter
`LaunchImage` referansı kaldırıldı; native storyboard artık krem zemin üzerinde
patlıcan `Vocalart` yazısı ve lime vurgu çizgisi gösteriyor. Storyboard `ibtool`
ile derlendi, iOS simülatör debug derlemesi başarılı ve tam kalite kapısı
**1330 geçti, 2 opt-in skip**. Fiziksel cihazda görsel kabul yapılmadı; mevcut
imzalı 1.0.0+9 IPA bu değişiklikten önce üretildi ve UI-01c'yi içermez.

**2026-11-06 — REL-11j iOS izin/ürün beyanı kapısı:** İmzalı IPA Info.plist
artık exact device platform/SDK, arm64 capability, iPhoneOS gereksinimi,
en+tr localization, beklenmeyen background-mode ve arbitrary-network-load
yokluğu açısından doğrulanıyor. Türkçe varsayılan ile paketlenmiş Türkçe ve
İngilizce `NSMicrophoneUsageDescription` metinleri ürünün yalnız kullanıcı
başlatınca yerel kayıt sözleşmesine exact bağlı. Python paketi **16 test**;
güncel 1.0.0 build 8 IPA geçti. Fiziksel izin diyaloğu/ayar dönüşü ayrı kapı.

**2026-11-05 — REL-11i tüm privacy manifest zinciri:** App-owned manifest
kapısına ek olarak IPA içindeki framework ve plugin bundle'larındaki bütün
`PrivacyInfo.xcprivacy` dosyaları bounded okunuyor. Her beyan tracking kapalı,
tracking domain ve collected-data listeleri boş olmalı; required-reason API
girdileri eksiksiz tip + en az bir neden taşımalı. Python paketi **14 test**;
güncel 1.0.0 build 8 IPA'daki **8 manifest** geçti. Bu kontrol bağımlılık
güncellemesinin gizlilik sözleşmesini sessizce değiştirmesini engeller; mağaza
formu/hukuk incelemesi değildir.

**2026-11-05 — REL-11h device platform/minimum OS kapısı:** Arm64 tek başına
device kanıtı olmadığı için IPA doğrulayıcı artık ana app ve her embedded
framework'ün Mach-O `LC_BUILD_VERSION` bilgisini `vtool` ile okuyor. Platform
exact `IOS` olmalı; arm64 `IOSSIMULATOR` reddedilir. Ana executable minimum OS
Info.plist'teki 15.0 ile eşleşmeli, hiçbir framework uygulamadan daha yeni OS
istememeli. Python paketi **13 test**; güncel 1.0.0 build 6 IPA'da 4 bundle
device IOS olarak geçti (ana 15.0, framework'ler 13.0). Upload/cihaz yok.

**2026-11-05 — REL-11g device mimarisi kapısı:** IPA doğrulayıcı ana
uygulama ve gömülü `.framework` bundle'larının executable dosyalarını
`lipo` ile kontrol ediyor; her biri yalnız `arm64` olmalı. Simulator
`x86_64`, karışık universal veya okunamayan Mach-O artifact fail-closed
reddediliyor. Python paketi **12 test**; güncel 1.0.0 build 6 IPA'da ana
uygulama + App/Flutter/objective_c olmak üzere **4 Mach-O bundle** arm64
olarak geçti. Bu App Store sunucu kabulü veya fiziksel cihaz çalışması değil.

**2026-11-05 — REL-11f paketlenmiş privacy manifest kapısı:** IPA
doğrulayıcı artık kaynak dosyanın varlığına güvenmek yerine imzalı ana app
içindeki `PrivacyInfo.xcprivacy` dosyasını bounded plist olarak okuyor.
Ürün sözleşmesi exact doğrulanıyor: tracking kapalı, tracking domain ve
toplanan veri listeleri boş, kullanılan FileTimestamp API nedeni yalnız
`C617.1`. Eksik/bozuk veya veri topladığını belirten artifact fail-closed
reddediliyor. Python paketi **11 test**; güncel 1.0.0 build 5 IPA geçti.
Mağaza gizlilik formu/hukuk incelemesi ve upload hâlâ dış kapı.

**2026-11-06 — REL-15 IPA 1.0.0+6:** FX-02…06 (alkış kutlaması, dinleme
küresi, ses dalgaları, nabız dizisi, "sıra sende" sahnesi) commit 915049b
üstünden imzalı App Store IPA: `build/ios/ipa/Vocalart.ipa` 33,2 MB,
1.0.0 build 6 (`pubspec.yaml` +5 → +6, commit edilmedi). Önceki build 5
`build/ios/ipa-1.0.0+5/`. Güncel doğrulayıcı 14/14 test; gerçek IPA `passed`
(Apple Distribution L3Z9U2B39K, imza, entitlement, privacy manifest ve
cihaz mimarisi/platformu ve 8 privacy manifest kapısı, profile 2027-09-25).
Açılış görseli hâlâ Flutter
varsayılanı. Yükleme yok; cihazda çalıştırılmadı.

**2026-11-06 — REL-18 IPA 1.0.0+9:** FX-08 parçacık akışını içeren imzalı
IPA (`build/ios/ipa/Vocalart.ipa`, 33,2 MB) üretildi ve yerel doğrulayıcıdan
geçti (imza, entitlement, izin beyanı, 8 privacy manifest, cihaz mimarisi).
Önceki artifact `build/ios/ipa-1.0.0+8/`. Upload/TestFlight yok.

**2026-11-06 — FX-08 parçacık akışı (aralık testi):** Ses aralığı ekranındaki
katmanlı ses dalgası yerini `ParticleFlow`'a bıraktı; nota çizgileri, hedef
bandı, sahne büyümesi ve test akışı aynı. Sabit yatay konumdaki küçük işaretçi
yalnız algılanan perdeyle yukarı/aşağı gider; arkasında bıraktığı ince
parçacıklar sola akıp sönerek perde geçmişini çizer. Ses şiddeti yalnız
yoğunluk ve akış kalınlığını değiştirir. Hedef dışında mor, ±40 sent geçme
penceresinde (merdiven kuralı) yumuşak yeşil; renk ton üzerinden yumuşak
geçer. Tek tahminlik ≥150 sent sıçramalar 3 ardışık tahminle doğrulanmadan
alınmaz (~40–60 ms), 1€ filtresi korunur. İşaretçi halkası hedefte geçen süreyi
3 sn'lik kayda göre doldurur ama başarı değildir; ✓ yalnız tüm kayıt gerçek
yargıda eşleşince (`flash`) görünür. Ses yokken parçacık üretilmez, akış
söner, ticker durur; azaltılmış harekette yalnız sade işaretçi. Demo
(`particle_flow_demo.dart`, `@Preview`, "DEMO · ÖRNEK VERİ" etiketi) hedefin
2,6 yarım ton altından A3'e yaklaşıp 3 sn kalır; uygulama bu dosyayı içe
aktarmaz. Eski `VoiceWaves` dosyası filtre/kural kaynağı olarak duruyor, ekranda
kullanılmıyor. 8 yeni test; tam kapı **1329 geçti, 2 skip**, analyze/format
temiz. Demo kareleri test ortamında render edilip incelendi; **gerçek ses,
mikrofon ve cihazla görülmedi.**

**2026-11-06 — FX-06 "sıra sende" sahnesi (aralık testi):** Kullanıcı
"Şimdi sen söyle" anının anlaşılmadığını söyledi; 5 canlı akış taslağı
(`docs/design/range_scene_lab.html`, yayınlı) arasından "Sahne büyür"
seçildi. Dinleme başlayınca 0,55 sn'lik geçişle nota adı geri çekilir,
başlık mercan "Şimdi sen söyle" çipine ve "A3 notasını "aa" ile 3 saniye
tut" açıklamasına dönüşür, ses dalgası alanı 230'dan 340'a büyür, nabız
dizisinin yerini 3 sn'lik geri sayım çubuğu alır; sonuçta dizi geri gelir.
Ayrı bir bekleme adımı eklenmedi: kayıt süresi ve akışı değişmedi, geri
sayım yalnız gösterge. Dalgalarda ~0,1 sn'den kısa ses parçaları (gürültü)
artık çizilmiyor. 1 yeni widget testi; tam test **1309 geçti, 2 skip**;
analyze ve format temiz. Simülatörde piyano → sıra sende → sayım görüldü;
**gerçek ses ve cihazla görülmedi.**

**2026-11-05 — FX-05 nabız dizisi (aralık testi nota haritası):** Kullanıcı
20 taslak arasından (`docs/design/range_map_lab.html`, yayınlı taslak
sayfası) "Nabız dizisi"ni seçti. Merdivendeki klavye (`KeyboardMap`)
yerine `PulseChain` (`lib/trainer/koro/pulse_chain.dart`): ip üzerinde
yarım ses halkaları; tutturulanlar lime, sırayla nefes alan dalga; bulunan
aralık esneyen lime bant; başlangıçtan hedefe akan ışık nabızları (yön);
hedef halkasında aşama sayacı (piyanoda döner, dinlerken 3 sn'de dolar,
geri bildirimde tam); sonuçta dalga halkası + kıvılcım (tuttu) ya da
mercan/kehribar halka (kaçtı/yanlış oktav); görünen aralık yaylı geçişle
genişler. Geri bildirimde artık değerlendirilen nota gösterilir (ladder
zaten sonrakine geçmişti); aynı düzeltme `VoiceWaves` hedefine de uygulandı,
dalga geçmişi geri bildirimde silinmiyor. Puan, eşik, rubrik değişmedi.
Sonuç sayfasındaki `KeyboardMap` duruyor. 2 yeni test; tam test **1308
geçti, 2 skip**; analyze ve format temiz. Simülatörde piyano, dönüş ve
kaçırma işareti görüldü; tutturma efekti test içi PNG ile. **Gerçek ses ve
cihazla görülmedi.**

**2026-11-05 — FX-04 ses dalgaları (aralık testi dinleme anı):** Kullanıcı
15 taslak arasından "ses dalgaları"nı seçti (`docs/design/range_listening_lab.html`,
yayınlı taslak sayfası). Merdivendeki `PitchTrail` ve küre yerine
`VoiceWaves` (`lib/trainer/koro/voice_waves.dart`): altı katmanlı, farklı hız
ve derinlikte akan dalgalar; sağ kenar "şimdi", sol az önce söylenen; her
an perdeye göre renkli (lavanta pes, mercan tiz, lime notada). Piyano
çalarken nota bandında gri dalga, sonra öğrencinin ayrı cümlesi.
Akıcılık: 1€ filtresi (minCutoff 0,8 Hz, beta 0,004; ±6 sent titreme
±2,4'e iner, iki yarım seslik sıçrama 250 ms'de oturur), 120 Hz sabit
örnekli geçmiş, orta nokta eğrileri, Siri tipi sönümleme, yumuşak kenar
(tanh), sessizlikte cümle bölme, ses girişinde kabarma, notaya oturunca
parıltı. "Notada" rengi ladder geçme kuralından türetilir
(`rangeToleranceCents`·(1−`rangePassMark`/100) = 40 sent); rubrik, eşik,
puan değişmedi, yalnız gösterge. `PitchTrail` kaldırıldı; küre yalnız rahat
ses sayfasında. 7 yeni test. Tam test **1306 geçti, 2 skip**; analyze ve
format temiz. Simülatörde piyano dalgası görüldü; simülatör mikrofonu
sessiz olduğundan ses dalgası test içinde PNG'ye çizilerek kontrol edildi.
**Gerçek cihaz/mikrofonla görülmedi**; 120 Hz ekranda his kanıtsız.

**2026-11-05 — FX-03 dinleme küresi (Shazam tarzı):** Yeniden kullanılabilir
`AudioReactiveOrb` (`lib/trainer/ui/audio_reactive_orb.dart`): büyük
mikrofon çekirdeği (radyal gradyan + parıltı), 5 eşmerkezli halka, sürekli
nefes + genliğe bağlı büyüme; durumlar idle / listening / soundDetected
(yumuşatılmış seviye eşiği, histerezisli) / completed. Seviye mevcut
`record` genlik akışından (100 ms) gelir; kare başına kare-hızından bağımsız
EMA (hızlı yükseliş 60 ms, yavaş bırakış 280 ms) titremeyi siler. Tek
`AnimationController` saati, `CustomPainter(repaint:)` + `RepaintBoundary`,
widget ağacı yeniden kurulmaz; azaltılmış harekette saat durur. Küre
mikrofonu kendisi açmaz (yakalamayla çakışmasın diye). Aralık testinde:
rahat ses sayfası (dokunulabilir idle küre → dinleme) ve merdivende
çal/dinle/geri bildirim/dönüş (tutunca completed). Puan, eşik, rubrik
değişmedi; seviye yalnız gösterge. Sınır: fiziksel iPhone'da 60/120 Hz his
görülmedi. Testler: 6 yeni; `range_ladder_test` iki `pumpAndSettle` sabit
pump'a çevrildi (idle küre sürekli nefes alır). Analyze temiz; tam test
**1298 geçti, 2 skip, 1 hata** — hata FX-02'nin eşzamanlı
`applause_burst_test`'i; format kapısı da yalnız `applause_burst.dart`'ta
duruyor.

**2026-11-05 — FX-02 alkış kutlaması (etkileşim 1/3):** Hareket
araştırması `docs/design/motion_lab.html` (5 referans uygulama, 6 canlı
prototip, simüle ses). İlk etkileşim olarak yeniden kullanılabilir
`ApplauseBurst` (`lib/trainer/ui/applause_burst.dart`): lime rozet
`SpringSimulation` (420/14) ile girer, üç "alkış" dalgası halka + konfeti
(42 parça, kapalı form yol, kare başına ayırma yok) ve dokunsal
(medium + 2× light, `ResoniaHapticsScope` ve widget bayrağına bağlı) verir.
Azaltılmış harekette yalnız rozet ve tek dokunsal. Yalnız Alkışla ritim
ekranında gerçek analiz `_passed` olduğunda `_cheers++` ile çalar; puan,
eşik, rubrik değişmedi. Lottie/Rive eklenmedi (yerel çizim yeterli).
Sınır: fiziksel iPhone'da his/dokunsal/kare süresi henüz görülmedi; mevcut
alkış algılama hâlâ enerji onseti (`ClapOnsetDetector`), alkış
sınıflandırması değil. Sıradaki: seviye görselleştirici, sonra iOS
SoundAnalysis değerlendirmesi. Tam kapı **1299 test + 2 skip temiz (format, analyze, test)**.

**2026-11-05 — ECHO-TRAIN-01 alkış eğitimi, canlı ezgi grafiği, dokunma
sesi (simülatör geri bildirimi):** Alkışla ritim artık bir eğitim modülü:
dinle (eller alkışlar) → tempoda 4'lük sayım → titreşim + "başla" sesi →
limon "SIRA SENDE · Alkışla!" bandı, mikrofon açık → alkışlar canlı olarak
"Sen" çizgisine düşer → referansla vuruş vuruş karşılaştırma (ortak ritim
eşleştiricisi, değişmeyen ±120 ms; ilk alkış çapa, gecikme sayılmaz) →
tam eşleşmede sonraki ritim. 12 ritim kolaydan zora (senkop → vuruş dışı →
en kısa aralık → alkış sayısı); seviye `TrainerStore.clapLevel`. Alkış sesi
yeniden sentezlendi (3–4 mikro patlama + 1,2 kHz gövde + oda yansıması).
`ClapOnsetDetector` (5 ms enerji sıçraması, 90 ms bekleme, 150 ms ısınma)
yalnız sentetik alkışla test edildi; gerçek alkış/cihaz/oda ölçülmedi.
Ezgi tekrarı: söylerken referans bantları ve canlı perde izi aynı grafikte
(süre referansa esnetilir, çünkü yalnız sıra/perde karşılaştırılır); oktav
farkıyla söylenince ezgi kişinin oktavına taşınabilir (oktav hatası yine
tuttu sayılmaz); 250 sent üstü "çok pes/tiz"; aynı "Sıra sende · Söyle!"
bandı. Ritim tekrarında her dokunuş referansın tıkını çalar (önceden
yüklenmiş 3 oynatıcı). 1287 test geçti; simülatörde alkış akışı görüldü,
gerçek cihazda denenmedi. **2026-11-10 güncellemesi:** "Sıra sende"de bekleme
süresi yok; otomatik bitirme sayacı ilk alkışla başlar ("Bitirdim" her zaman
bitirir). 1563 test + 2 skip temiz; cihazda denenmedi.
**2026-11-10 — Ezgi tekrarı otomatik bitiş:** Dinleme artık sabit 8 sn
sürmüyor. `EchoEndDetector` canlı perde izinden (gösterim izi, puan değil)
nota parçalarını sayar; beklenen nota sayısı duyulduktan sonra 700 ms,
aksi halde 1,5 sn sessizlikte `finishResponse` çağrılır. Hiç ses yokken veya
sürekli gürültüde 8 sn penceresi yedek kalır; "Bitirdim" her zaman bitirir.
Değerlendirme yine tüm kayıt üzerinde. Eşikler sentetik dizilerle test edildi;
gerçek cihaz/sesle ayarlanmadı. Canlı iz artık söylenen notalara göre
yerleşir (`echoTraceX`): k'inci tutulan nota k'inci bandın içinde çizilir,
hız fark etmez; tutulmakta olan nota kendi bandında büyür. Fazladan nota
varsa düz zaman ölçeğine döner. Yalnız gösterim; puan değişmedi.

**2026-11-05 — RANGE-VIS-01 aralık testi görselleri (B + C):** Dinleme
sırasında hedef nota ±50 sentlik bir şerit; sesin, kalınlığı giriş
seviyesine bağlı parlak bir iz bırakır (şeritteyken yeşil, dışında mor,
uçta sent etiketi). Gerçek değerlendirme "tuttu" derse şerit ve klavye tuşu
kısa süre parlar. Basamak çubukları ve sonuçtaki basamak yerine piyano
klavyesi: ulaşılan tuşlar limon, hedef tuş çerçeveli, canlı perde tuşların
üstünde nokta; sonuçta en pes–en tiz ayracı. Canlı perde için
`PluginAudioLabBackend(livePcm: true)` kaydı PCM akışıyla alır ve aynı WAV
dosyasını yazar (sonraki analiz değişmez); `LivePitchTracker` 16 kHz'e
indirip 20 ms'de bir deneysel YIN karesi verir. Canlı değer yalnız
gösterimdir; tuttu/tutmadı kararı ve eşikler değişmedi. Cihazda denenmedi:
akış kaydının iOS/Android'de dosya kaydıyla aynı örnekleri verdiği ve canlı
YIN'in ana iş parçacığında takılma yapmadığı doğrulanmadı.

**2026-11-05 — MEL-ECHO-01 ezgi tekrarı yeniden (TestFlight geri
bildirimi):** Koro kütüphanesindeki `Ezgi tekrarı` artık
`lib/trainer/koro/melody_echo.dart`: önce referans çalar (notalar perde
yüksekliğine göre dizili hap olarak sırayla yanar), sonra mikrofon 8 sn
dinler (`Bitirdim`), ardından iki desen karşılaştırılır: nota nota
`Tuttu / n sent tiz·pes / Oktav farkı / Duyulmadı` ve mevcut perde izi
(`GhostRibbonView`). Tek birincil eylem: geçtiyse `Sonraki ezgi`, değilse
`Tekrar dinle ve söyle` (ikincil `Başka ezgi`). Kolaydan zora 6 seviye, 30
ezgi (`melody_echo_levels.dart`: 3 ses adım → 3 ses atlama → 4 ses adım →
4 ses atlama → 5 ses akan → 5 ses geniş/renkli), her biri ölçülen aralığa
(yoksa seçilen koro partisine) ±2 yarım ses rastgele tonla yerleşir.
İlerleme kapısı yeni bir rubrik değil: mevcut
`PitchSequenceEvidence.wholeSequenceCorrect` (±50 sent, oktav hatası ve
fazladan ses geçmez). Seviye `TrainerStore.melodyEchoLevel` olarak saklanır;
XP/seri/ustalık/geçmişe yazılmaz. Referans hâlâ sentetik ton (piyano kaydı
değil) ve her yeni ezgi oturumu 2 sn ortam ölçümüyle açılır. Eski
`MelodySessionScreen` kodda duruyor, kütüphaneden bağlantısı kalktı.
Alkışla ritim: Lucide el ikonları yerine parmaklı iki avuç `CustomPainter`
çizimi (bilekten açılıp kapanır, temasta kıvılcım). 1281 test geçti;
gerçek ses/cihazda denenmedi, ilerleme kapısı insan sesiyle kalibre
edilmedi.

**2026-11-05 — RHY-UX-01 ritim tekrarı sadeleştirme (TestFlight geri
bildirimi):** Desenler `orderedEasyToHard` ile içerikten türetilen
deterministik anahtara göre sıralanır (yazılı zorluk etiketi → senkop →
alt bölüm → en kısa aralık ms → vuruş sayısı). Mevcut ritim ve aksak
katalogları bu sırayla zaten uyumluydu; asıl eksik ilerleme eylemiydi —
`Sonraki desene geç` eklendi (yalnız gezinme, kayıt/ustalık sayılmaz).
Cevap sırasında vuruş alanı 200 → 136 px; sonuç gelince dinle kartı ve vuruş
alanı kalkar, sonuç + tek birincil eylem görünür (sonraki adım kartı ya da
`Tekrar dene`). Hedefli tekrar sonunda tekrarlanan başlık, vuruş çipleri,
`Tam zamanında hâlini göster` ve ölçüm ayrıntısı kalktı; birincil eylem
`Devam: tam deseni çal`. Puanlı denemede vuruş çipleri `Ölçüm ayrıntısı`
altına indi. Her beklenen vuruş alındıysa otomatik bitiş 2,5 sn yerine
desenin en uzun aralığı + değişmeyen ±120 ms penceresi (en az 0,6 sn;
dörtlüklerde 0,87 sn); eksik vuruşta 2,5 sn kalır. Rubrik/tolerans
değişmedi; sınır: tam cevaptan sonraki geç fazladan vuruş artık
yakalanmaz. 1276 test geçti; cihazda/TestFlight'ta denenmedi.

**2026-11-04 — REL-11e imzalı entitlement zinciri:** IPA kapısı artık ana
uygulamanın gömülü imzalı entitlement plist'ini doğrudan `codesign` ile okur;
`application-identifier`, Apple Team ID ve `get-task-allow=false` değerlerini
App Store profile ve beklenen uygulama kimliğiyle exact-match doğrular. Eksik,
debug'a açık veya başka profile ait imzalı entitlement fail-closed reddedilir.
Python paketi **9 test**; güncel gerçek 1.0.0 build 4 IPA profile + imza +
entitlement zincirinden geçti. Upload, Apple sunucu kabulü ve cihaz kurulumu
yapılmadı.

**2026-11-04 — REL-14 IPA 1.0.0+5:** FX-01 (Hayalet Şerit, Transient
Hizalama) dahil çalışma ağacından imzalı App Store IPA:
`build/ios/ipa/Vocalart.ipa` 33,5 MB, 1.0.0 build 5 (`pubspec.yaml` +4 → +5).
Doğrulayıcı 9/9 test; gerçek IPA `passed` (Apple Distribution L3Z9U2B39K,
profile 2027-09-25). Önceki build 4 `build/ios/ipa-1.0.0+4/`. Commit yok,
yükleme yok, cihazda çalıştırılmadı; açılış görseli hâlâ Flutter varsayılanı.

**2026-11-04 — FX-01 yankı efektleri (tasarım 1 ve 4):** Kullanıcı onayıyla
`design-exports/yanki-efektleri` keşfindeki iki öneri koda taşındı.
Ezgi tekrarı sonucuna **Hayalet Şerit** (`GhostRibbonView`): hizalanan her
aday bölümün arkasında referans sesi aligner'ın kendi ±50 sent bandıyla çizilir,
kayıttaki perde kareleri ham sent farkına göre (bant içi / dışı / oktav farkı /
eşleşmedi) renkli bir şerit olarak soldan sağa çizilir; oktav katlanmaz,
sessizlik boşluk kalır. Ritim tekrarı sonucuna **Transient Hizalama**
(`TransientAlignmentView`): üstte referans tıklar, altta dokunuşlar, eşleşen
çiftler bağla birleşir, ±120/±10 ms pencereleri gölgeli, en büyük kayma
yazılı, "tam zamanında hâli" düğmesi dokunuşları vuruşa kaydırır. Puan,
rubrik, tolerans, geçmiş kaydı değişmedi; outcome'lara yalnız çizim verisi
(`recording`, `referenceOnsetsMs`, `userOnsetsMs`) eklendi, tolerans
sabitleri tek kaynağa (`RhythmAnalysisDefaults`) alındı. Sınır: canlı perde
akışı olmadığı için şerit kayıttan sonra oynar (canlı değil); ritim dokunuş
olduğu için alt şeritte dalga formu yok. Gerçek cihaz/mikrofonla
görülmedi. Tam kapı **1269 test + 2 skip** temiz.

**2026-11-04 — REL-13 IPA 1.0.0+4:** DESIGN-14 (yeni Figma şablonu,
Manrope) ve RANGE-03 (3 sn aralık çekimi, sessizlik kırpma) içeren çalışma
ağacından imzalı App Store IPA: `build/ios/ipa/Vocalart.ipa` 33,5 MB,
1.0.0 build 4 (`pubspec.yaml` +3 → +4). Doğrulayıcı 9/9 test; gerçek IPA
`passed` (Apple Distribution L3Z9U2B39K, imzalı entitlement zinciri,
profile 2027-09-25). Önceki build 3
`build/ios/ipa-1.0.0+3/`. Değişiklikler commit edilmedi. Açılış görseli hâlâ
Flutter varsayılanı. Yükleme yok; cihazda çalıştırılmadı.

**2026-11-04 — RANGE-03 aralık çekimi:** Kullanıcı onayıyla aralık testi
çekimi 2 → 3 sn oldu; `evaluateRangeEvidence` süreklilik oranını tüm çekim
yerine ilk–son periyodik çerçeve arasında ölçüyor (baştaki/sondaki sessizlik
cezalandırılmıyor). Gereken ses miktarı eskisiyle aynı: en az **0,7 sn**
(eski 2 sn × 0,35) ve bu bölümde ≥0,35 süreklilik; ±80 sent dağılım ve
yanlış oktav kuralları değişmedi. Önce sentetik deneyle 1,4 sn gecikmeli doğru
sesin reddedildiği görüldü; YIN çekirdeği diğer 12 senaryoda (bas, soprano,
zayıf temel, vibrato, gürültü, 48 kHz) doğru, kullanıcının
`voice-recognizer/main.py` FFT-tepe yöntemi oktav/ayna hataları yaptı ve
kullanılmadı. Yeni 4 regresyon testi; tam kapı **1263 test + 2 skip** temiz.
Eşikler hâlâ taslak; **gerçek cihaz/insan sesiyle doğrulanmadı**.

**2026-11-04 — DESIGN-14 yeni Figma Make şablonu:** `outer-cane-45483491.figma.site`
tasarımının son CSS katmanı (krem `#F8F5EF` zemin, `#FFFEFA` kartlar ve sert
alt gölge, `#432A72` aubergine hero, `#D9F574` lime ana düğme, `#FF6259`
mercan ve `#7455DB` lavanta vurgular) `TC` tokenlarına ve ortak bileşenlere
taşındı. Metin renkleri 4.5:1 için koyulaştırıldı (`primary #6849CC`,
`coralDeep #B63E38`, `muted #6F6877`, `green #4F741B`). Bugün: "MERHABA AD"
eyebrow, "Bugün sesin nasıl?", seri çipi, baş harfli avatar, haftanın 7 günü
noktalı "Bu hafta N gün" çipi (gerçek aktif günler; uydurma 5 gün hedefi yok),
orb'lu plan kartı, etiketli adım çubuğu, lime "play" düğmesi, "Hızlı
egzersizler · Tümünü gör" (Egzersizler sekmesine geçer), "Kaldığın yerden" ve
koro satırı. Egzersizler: "Egzersiz ara" araması, mor aktif çipler, mercan
"Ses aralığını ölç" kartı, "Tüm egzersizler · N egzersiz", renk döngülü ızgara
ve boş durum. Gelişim: mercan halkalı seviye kartı, lime madalya, cümle
düzeni başlıklar. Ders/sonuç/koro ana düğmeleri lime; geri düğmesi yuvarlak
kart. **Bilinçli sapmalar:** tasarımdaki dakika/seviye/%XP gibi ölçülmeyen
değerler yerine gerçek ders sayıları; rota adım listesi (tekrar kartları ve
ses adımı erişimi için) plan kartının altında korundu; yazı tipi kullanıcı onayıyla
Manrope (`googlefonts/manrope` statik 400–800, OFL lisansı
`assets/fonts/OFL-Manrope.txt`); ince çizim nedeniyle `TT.small` w500 ve
alt menü pasif etiketi `TC.body` w600. Tam kalite kapısı
**1259 test + 2 opt-in skip**, analyze/format temiz. Görseller
`design-exports/figma-yeni-sablon-2026-11-04/`. **Simülatör/cihazda
denetlenmedi.**

**2026-11-04 — REL-11d Apple sahiplik zinciri:** IPA kapısı profile
`TeamIdentifier`, entitlement team kimliği ve exact application-identifier'ı
beklenen `L3Z9U2B39K` / `com.mennansevim.vocalart` ile bağlıyor. Codesign
ayrıntılarında da exact bundle/team ve ilk authority `Apple Distribution:`
olmalı; suffix veya başka team imzası reddediliyor. Python paketi **9 test**;
güncel gerçek 1.0.0 build 3 IPA bu kapıların tümünden geçti. Upload veya Apple
sunucu kabulü değildir. Tam kalite kapısı **1259 test + 2 opt-in skip**,
analyze/format temiz geçti.

**2026-11-05 — ONB-ROLE-02 çoklu rol seçimi:** Tanışmadaki "Vocalart'ı nasıl
kullanacaksın?" adımı çoklu seçim oldu (kare işaret, "Birden fazla
seçebilirsin"). `answers['role']` artık liste; eski tek-string kayıtlar
`TrainerStore.roles` ile okunur. Rol yalnız Koro sekmesinin görünürlüğünü
(`inChoir`: koroda söylüyorum / şef-eğitmen) ve "Planın kuruldu" özetindeki Koro
satırını etkiler; ders paketi, rota, aralık ve odak trainer'ı değişmez.
Tam kalite kapısı **1309 test + 2 opt-in skip**, analyze/format temiz.

**2026-11-05 — RANGE-04 aralık puanı:** Aralık sonucunda 0–100 puan
(%60 genişlik, %25 isabet, %15 ilk denemede), bu telefondaki kendi testlerine
göre sıra ve araştırma referans bandı; ⓘ butonu hesaplamayı popup'ta açıklar.
Başka kullanıcılarla sıralama yok. Ağırlıklar ürün kararı, benchmark değil;
cihazda görülmedi. Tam kapı **1321 test + 2 skip**.

**2026-11-05 — FX-07 dalga kararlılığı:** Ses dalgasının geçmiş kısmı artık
örnek id'lerine sabit (yeniden örnekleme yok), tüm katmanlar sağdan sola akar.
Cihazda akıcılık doğrulanmadı. Aralık puanı/sıralaması araştırıldı; rubrik ve
karşılaştırma tabanı kullanıcı kararı bekliyor. Tam kapı **1312 test + 2 skip**.

**2026-11-05 — MIC-02 tanı değerleri:** Gerçek cihazda sessiz odada −18 dBFS
"ortam gürültülü" görüldü. Sonuç kartı artık DC ofset, tepe, DC'siz taban ve
route gösterir (yalnız tanı; status/eşik değişmedi). Kök neden cihazda yeniden
ölçümle belirlenecek. Tam kapı **1311 test + 2 skip**, analyze/format temiz.

**2026-11-04 — MIC-01 mikrofon testi:** Tanışma akışına isteğe bağlı
"Mikrofonunu deneyelim" adımı (rol ile aralık arasında, `Ob.mic`, 6 adım) ve
Ayarlar > Ses > "Mikrofon testi" girişi eklendi. Akış: kullanıcı başlatınca
izin → 3 sn sessizlik (`NoiseFloorCalibrator`) → 3 sn rahat "aaa"
(`CaptureQualityAssessor`, ölçülen tabanla). Sonuç: Hazır · Ortam gürültülü ·
Ses çok kısık · Ses çok yüksek/kırpılıyor · İzin yok · Ölçülemedi; her biri
kısa öneri, hazır olmayanlarda "Sayılmadı · puan değil". **Yeni eşik yok**;
mevcut kalite kapısı hipotezleri kullanılıyor. Ham klipler okunup hemen
siliniyor, sonuç kalıcı yazılmıyor. Fake backend + sentetik sinyalle
widget/birim testleri (hazır, gürültülü, kısık, kırpılan, sessizlikte
konuşma, izin reddi, kayıt hatası, iptal, ses yolu değişimi, kesinti,
erişilebilirlik). Tam kalite kapısı **1259 test + 2 opt-in skip** temiz.
**Gerçek cihaz/mikrofonda doğrulanmadı**; eşikler cihaz benchmark'ı bekliyor.
Ortak `TopBar` geri butonu 44 pt (Android 48 dp kuralına uymuyor, ayrı iş).

**2026-11-04 — REL-11c iOS codesign kapısı:** IPA doğrulayıcı duplicate
archive path'i reddediyor; bounded ve symlinksiz artifact'ı geçici dizine
açıp ana bundle ile nested içerikleri `codesign --verify --deep --strict`
kapısından geçiriyor. İmza doğrulayıcı hatası başarıya çevrilmiyor. Python
paketi **7 test**; gerçek `Vocalart.ipa` codesign exit 0 geçti. Bu Apple
sunucu kabulü, upload veya fiziksel cihazda açılma kanıtı değildir. Tam kalite
kapısı **1236 test + 2 opt-in skip**, analyze/format temiz geçti.

**2026-11-04 — REL-11b iOS sürüm tek kaynağı:** İmzalı IPA export sırasında
build 2 olmuşken pubspec 1'de kalmıştı. `pubspec.yaml` artık `1.0.0+2` ve
doğrulayıcı strict `semver+build` değerini artifact içindeki marketing/build
sürümüyle exact-match karşılaştırıyor. Eski veya Xcode tarafından sessizce
değiştirilmiş artifact fail-closed reddedilir. Python paketi **5 test**;
mevcut gerçek IPA kaynakla 1.0.0+2 eşleşerek geçti. Tam kalite kapısı
**1235 test + 2 opt-in skip**, analyze/format temiz. Upload yapılmadı.

**2026-11-04 — REL-11a iOS artifact doğrulama kapısı:** İmzalı IPA için
salt-okunur, fail-closed yerel doğrulayıcı eklendi. Bounded ZIP/path/symlink,
tek ana app, Vocalart kimliği/adı, sürüm/build, minimum iOS, şifreleme beyanı,
executable, CodeResources ve App Store provisioning entitlement/süre kapıları
var. **3 Python testi geçti.** Mevcut `Vocalart.ipa` gerçek doğrulamada geçti:
`com.mennansevim.vocalart`, 1.0.0 build 2, iOS 15.0, App Store profili
2027-09-25'e kadar geçerli. Tam kalite kapısı **1235 test + 2 opt-in skip**,
analyze/format temiz geçti. Bu upload/App Store kabulü veya fiziksel cihaz
kanıtı değildir; yükleme yapılmadı.

**2026-11-04 — REL-12 tasarım IPA'sı:** Commit 4e7591e (DESIGN-09…13,
NAV-02) üzerinde imzalı App Store IPA üretildi: `build/ios/ipa/Vocalart.ipa`
33,2 MB, 1.0.0 build 3 (`pubspec.yaml` 1.0.0+3; Xcode otomatik build
artırma kapalı export ile). Doğrulayıcı 7/7 test, gerçek IPA `passed`
(codesign, App Store profile 2027-09-25). Önceki build 2 IPA
`build/ios/ipa-1.0.0+2/` altında. Açılış görseli hâlâ Flutter varsayılanı.
Yükleme yok; cihazda çalıştırılmadı.

**2026-11-04 — DESIGN-13 Gelişim ve Koro:** Gelişim'de seviye kartı
teal ilerleme ve sayılan değerlerle (toplam soru, aktif gün, seri; dakika
yok — ölçülmüyor), son 7 gün çubukları (bugün teal), beceri doğrulukları,
yeni "Ses aralığı" kartı (`stats_range`: ölçülmediyse "Ölçülmedi" boş
durum, ölçüldüyse Do2–Do6 şeridinde aralık + "TASLAK ÖLÇÜM") ve "Öneri"
(`stats_suggest`: en az 10 cevaplı beceriler içinde en düşük ilk deneme
doğruluğu; kanıt yoksa gizli). Koro kartı ikon kutusu ve 26 pt başlıkla
aynı sisteme geçti; üye sayısı/besteci gibi olmayan veri eklenmedi.
**1240 test geçti.** Figma Make planının 6 adımı kodda; simülatör/cihaz ve
gerçek kullanıcı kontrolü yapılmadı. Commit yok.

**2026-11-04 — DESIGN-12 detay → canlı → sonuç:** Beceri sayfası
kartına ikon ve ustalık çubuğu eklendi. Uygulamada gerçek zamanlı perde
çizgisi yok (söyleme kaydedilip sonra analiz ediliyor); bu yüzden canlı
çizgi uydurulmadı. Pitch dersindeki isteğe bağlı ses kontrolü canlı panele
çevrildi: hedef nota, Dinle · Bekle · Söyle · Kontrol adımları, tiz üstte
tanısal ölçek (aynı oktavda ±100 sent nötr işaret). Yanlış oktav metinle
söylenir ve işaret konmaz; ses yok/geçersiz denemede renksiz "sayılmadı"
kutusu (prototip hataları 1–3). Puan/başarı rengi yok; PUANSIZ korunur.
Sonuç ekranı halka (ilk deneme oranı), %/XP çipleri. **1238 test geçti.**
Gerçek mikrofon/cihazda bakılmadı. Commit yok.

**2026-11-04 — DESIGN-11 Egzersizler kütüphanesi:** Egzersizler sekmesi
kategori çipli kütüphane oldu (Tümü · Isınma · Kulak · Ses · Ritim · Çok
sesli; `cat_*`, başlık altında sabit). Üstte geniş "Ses aralığı testi" kartı
(`koro_range`, DENEYSEL, son ölçüm "taslak"), altında 2 sütun kartlar:
Nefes (`lib_breath`), 5 kulak yolu (`skill_*`, tamamlanan/toplam ders +
çubuk), Dinle ve söyle / Ezgi tekrarı (DENEYSEL), üç ritim (TASLAK),
Kaç ses (DİNLEME), 2/3/4 sesli (YAKINDA, soluk). Süre/seviye uydurulmadı;
yalnız ölçülen ders ilerlemesi gösterilir. Eski "Tek sesliden dört sesliye"
kartı kaldırıldı. **1236 test geçti.** Simülatör/cihazda bakılmadı. Commit yok.

**2026-11-04 — DESIGN-10 Bugün yerleşimi:** Bugün ekranı Figma Make
prototipine göre yeniden dizildi: tarih + seri + profil, "Merhaba[, ad]",
bu hafta çalışılan gün sayısı (`activeOn`, ölçülen soru günleri), koyu
"Bugünün planı" kartı (rotadaki adım kadar parçalı çubuk, "x / y adım
tamam", `today_begin` kartın içinde), adım listesi (`daily_plan`, `route_*`
korunur), yatay "Hızlı egzersizler" (`quick_*`), "Kaldığın yerden"
(`today_resume`, yalnız `lastTrainer` varsa; tamamlanan/toplam ders) ve koro
satırı. Beceri ızgarası (`skill_*`) Egzersizler'e "Kulak eğitimi" bölümü
olarak taşındı. Kontrast testi yatay kesilen metni de kesik sayıyor.
**1235 test geçti.** Simülatör/cihazda bakılmadı. Commit yok.

**2026-11-04 — NAV-02 dört sekme:** Alt menü Bugün · Egzersizler · (Koro,
role göre) · Gelişim oldu; Ayarlar her sekmenin sağ üstündeki profil
düğmesinden ayrı sayfa olarak açılıyor (`open_settings`), veri silinince
sayfa kapanıp girişe dönülüyor. Egzersizler şimdilik Ses Atölyesi içeriği,
beceri ızgarası hâlâ Bugün'de (kütüphane sonraki adım). "Ses/İlerleme
sekmesi" geçen metinler yeni adlara çekildi. **1235 test geçti.** Simülatör
ve cihazda bakılmadı. Commit yok.

**2026-11-04 — DESIGN-09 tema (Figma Make):** Rakip incelemesi sonrası
Simply Sing referans alındı; Figma Make prototipinin paleti `kit.dart`'a
işlendi: zemin #F7F8FA, koyu kart/metin #222539, mor #6A56E0 (#705CE6'nın
4,5:1 geçen tonu), ilerleme teal #45B4AC, başarı metni #2F7F7A, seri sarısı
#F2B96D; başlıklar Inter (Lora kalktı), kart köşesi 18 + ince çizgi.
Erişilebilirlik turunda kontrast kontrolü kaydırma alanının kestiği metni
artık ölçmüyor (`VisibleTextContrastGuideline`; tam görünen metin aynı
kurala tabi, kesik metin kaydırılınca ölçülür). **1235 test geçti.** Açık:
gezinme/Bugün/Egzersizler/egzersiz akışı yerleşimleri (plan:
[docs/design/figma-make-review-2026-11-04.md](./docs/design/figma-make-review-2026-11-04.md)),
simülatör ve cihazda bakılmadı. Commit yok.

**2026-11-03 — REM-02 akıllı hatırlatma:** Sabit 19:00 metni yerine
uygulama arka plana geçince 7 günlük + 2 haftalık yerel plan; metin duruma
göre (koro teslimi, tekrar kartı, seri, ara, aralık), aynı tür art arda
gelmez, saat alışkanlıktan öğrenilir, açılmazsa haftada bire iner. **1233
test geçti.** Açık: gerçek cihaz bildirim teslimi ve etki ölçümü. Commit yok.

**2026-11-03 — REVIEW-02 tekrar kartları:** Öğe başına yarı ömür modeli
(`hlr-lite-1`) ve Bugün rotasında "Tekrar kartları" adımı. Yalnız ölçülmüş
kulak cevaplarından; karışık sıra; sonraki tekrar günü gösterilir. **1221
test geçti.** Açık: parametre ayarı, gecikmeli doğruluk ölçümü, kartlara
bağlı hatırlatma (sıradaki iş), cihaz. Commit yok.

**2026-11-03 — RESEARCH-ENG-01:** Yöntem/hatırlatma/tasarım araştırması
[ENGAGEMENT_RESEARCH_2026-11.md](./ENGAGEMENT_RESEARCH_2026-11.md). Ana bulgu:
öğe başına zaman verisi yok, aralıklı tekrar yok. Önerilen sıra: tekrar
kartları (HLR-lite) + dinlenme günü → akıllı yerel hatırlatma + iç duyuş
adımı → kutlamalar + koro "provaya hazırım". Kod değişmedi.

**2026-11-03 — IA-03:** Girişten nota gösterimi adımı kalktı (5 adım, dile
göre varsayılan). 1209 test geçti.

**2026-11-03 — DESIGN-08:** Zemin sıcak kuma koyulaştı (#EDE6DA), mor ve
gri tonlar derinleşti; karşılama ekranı Kulak/Ses/Koro faydalarını gösteriyor;
Bugün'deki yinelenen aralık bağlantısı kalktı. 1208 test geçti. Bekleyen
kullanıcı kararları: nota gösterimi adımının girişten çıkması, Ses sekmesi
kahraman kartının küçülmesi. Commit yok.

**2026-11-03 — I18N-02 / RHYTHM-CLAP-01 / PIANO-NOTES-01:** Dil artık
Ayarlar'dan seçilebilir (Cihaz dili / Türkçe / English). Ses sekmesine
"Alkışla ritim": Batı ve Türk taslak ritimlerinden rastgele, sentez alkış ve
seste senkron el animasyonu. Kullanıcının piyano kayıtlarından 31'i (E1–G5)
etiket testinden geçerek eklendi; A5–C7 10 dosya bir beyaz tuş tiz çaldığı
için dışarıda (sentez çalar). **1208 test geçti**, 2 opt-in atlandı. Açık:
gerçek cihaz, çıkış gecikmesi, eğitimci onayı. Commit yok.

**2026-11-03 — CHOIR-SEP-01 / RANGE-02 / IA-02 (ADR-040):** Koro modülü
ayrı ürün (üyelikte "Koro · ayrı", satış yok); koro çalışma ekranında
eşlikle öğrenme basamakları (dinle → partin önde → birlikte → partin kısık →
partin yok). "Hangi ses grubusun" sorusu kaldırıldı: onboarding'de atlanabilir
ölçüm adımı. Aralık testi kullanıcının Agora algoritmasıyla dinle-tekrar et
merdiveni oldu; yanlış oktav başarı sayılmaz, ölçülemeyen kayıt ayrı tutulur,
başlangıç rahat "aa"dan. Kayıtlı piyano notaları hak teyidi gelene kadar
kapalı (sentez çalar). **1201 test geçti**, 2 opt-in atlandı; analyze/format
temiz. Açık: gerçek cihaz/mikrofon, piyano WAV hak teyidi, Maestro/integration
koşusu, koro entitlement altyapısı ve örnek eser çoğaltma. Commit yok.

**2026-11-03 — REL-10 TestFlight hazırlık kontrolü:** Beta kanalında
`flutter build ipa --release --no-codesign` arşivi geçti (188,6 MB; 1.0.0+1,
`com.mennansevim.vocalart`, iOS 15.0). Ana 1024 ikon asset catalog'da opak;
koyu/renklendirilmiş varyantlar saydam (Apple izinli). Team `L3Z9U2B39K`
ücretli bireysel hesap; aynı team'de Rotori App Store profilleri var, Vocalart
için profil yok. Uygulama ağ/özel şifreleme kullanmadığı için Info.plist'e
`ITSAppUsesNonExemptEncryption=false` eklendi; `release_identity_test` bunu
doğruluyor. Tam kalite kapısı: **1185 test geçti**, 2 opt-in atlandı,
analyze/format temiz. Kalan dış kapılar: App Store Connect kaydı, imzalı IPA,
yükleme (kullanıcı yetkisi), dış test için gizlilik politikası ve Beta App
Review. Flutter açılış görselinin varsayılan olduğunu uyarıyor; engelleyici
değil. Gerçek iPhone'da hiç çalışmadı. Commit/yükleme yok.

**2026-11-03 — LAUNCH-AUDIT-02 canlıya hazırlık ve pazar notu:** Yalnız
inceleme; uygulama kodu değişmedi. `dart tool/quality_check.dart` yeniden
koşuldu: **1185 test geçti**, 2 opt-in atlandı, format/analyze temiz. Karar:
açık mağaza yayınına hazır değil; en yakın hedef kapalı iç beta. İç beta
engelleri değişmedi: Android release keystore, Apple Distribution/provisioning,
gizlilik politikası URL'si, mağaza gizlilik/yaş formları, gerçek cihaz turu.
Tek ses/ezgi/söyleme puanı kapalı kaldığı sürece ürün "ses koçu" diye
pazarlanmamalı. Pazar: Türkçe ve konservatuvar sınavı odaklı rakip
doğrulanamadı; talep Ağustos–Eylül sınavlarına bağlı mevsimsel; ulusal aday
sayısı bilinmiyor. Ayrıntı ve kaynaklar: `COMPETITOR_RESEARCH.md` 3 Kasım eki.
Fiyat kararı alınmadı. Commit yok.

**2026-11-03 — REL-08b QA kapısı arıza kanıtı:** Simülatör QA turunda bir kez
görülen, adımı kaydedilemeyen `code_gate` çıkışından sonra yerel kapı artık her
adımın exit code ve süresini, ilk düşen adımı, bounded test hata özetini ve
repo yolunu maskeleyen süreç kuyruğunu JSON'a yazıyor. Testler canonical
runner gibi `--concurrency 4` kullanıyor; dashboard düşen adımı gösteriyor.
Parser/redaction için **3 Python testi** geçti. Gerçek kapı yeniden çalıştırıldı:
format **1,29 sn**, analyze **3,93 sn**, test **79,5 sn**; **1182 geçti, 0
başarısız, 2 opt-in atlandı**, tüm adımlar exit 0. Önceki tekil hatanın nedeni
geriye dönük kanıt yokluğundan belirlenmedi; yeni kayıt yalnız gelecekteki
tekrarı teşhis eder. Cihaz/ses/pilot/yayın kapısı değildir; commit/push yok.

**2026-11-03 — I18N-01 tam İngilizce (QA-DEF-009):** Kullanıcı kararıyla uygulama iki dilli: ilk cihaz dili Türkçe ise Türkçe, değilse İngilizce (koro `CT` kuralıyla aynı; dil seçici yok). `lib/domain/lang.dart` (`Lang.en`, `tr(tr, en)`, `percent`), `TrainerApp.localeResolutionCallback` dili ayarlar; müfredat, aksak/ritim kalıpları ve mikroders kataloğu dile göre önbellekli getter. Trainer ekranları, müzik sözlüğü, Ses Atölyesi'nden açılan eski ekranlar, hatırlatma bildirimi, hata ekranı ve iOS mikrofon izni (`InfoPlist.strings` en/tr) çevrildi. İngilizcede bulunan Ayarlar satır taşması düzeltildi. Testler varsayılan olarak Türkçe cihazda koşar (`test/flutter_test_config.dart`); eski bir test yalnız İngilizce locale yüzünden geçiyordu, düzeltildi. Yeni `english_ui_test` (3 test). **1185 test geçti**, 2 opt-in atlandı; analyze/format temiz; Maestro `11_english_tour` (iPhone Air EN) ve Türkçe 01/05/10 geçti. Sınırlar: çeviriler anadili İngilizce bir eğitimci/editör tarafından okunmadı; uygulamadan açılmayan eski ekranlar Türkçe; mağaza metni yok; gerçek cihaz denenmedi. Commit yok.

**2026-11-03 — QA-iOS-01 simülatör QA turu:** Maestro 2.12.1 kuruldu, `.maestro/` altında 10 yolculuk, `scripts/qa/` koşucu ve kod kapısı, `qa/dashboard` gerçek çıktılardan üretilen dashboard eklendi. 11 hata kaydedildi: 3 P1 (İlerleme ve sekmeler yeniden başlatmaya kadar bayat, yatayda onboarding tamamlanamıyor, ana CTA VoiceOver eylemsiz), 4 P2, 4 P3; 10'u doğrulandı, QA-DEF-009 (İngilizce cihazda karışık dil) ürün kararı bekliyor. `TrainerScope` artık `InheritedNotifier`; `BigButton`/`AppCard`/`HeroCard` kendi semantics sınırı; `FitOrScroll` eklendi; yazı ölçeği 2× ile sınırlı; yeni kurulum varsayılanı 10 dakika; aralık testinde "Ayarları aç". Tam **1182 test geçti**, 2 opt-in atlandı; analyze/format temiz; integration 7/7; Maestro son durum 27/27 simülatör kombinasyonu (4'ü son düzeltmeden önceki derleme). Sınırlar: gerçek cihaz, VoiceOver elle turu, gerçek ses, gerçek bildirim, performans ölçümü, iOS 15–26.4 yok. Rapor: `QA_FINAL_REPORT.md`. Commit yok.

**2026-11-02 — REL-09b yayın kimliği tutarlılık kapısı:** Güncel ürün adı ve
mağaza kimliği yayın yüzeylerinde tek sözleşmeye bağlandı: Vocalart /
`com.mennansevim.vocalart`. Yeni test Android namespace, applicationId,
launcher etiketi, Kotlin package/yolu ile iOS ana ve test target kimlikleri,
display name ve eski kimliğin platform dosyalarından kalkmasını birlikte
doğruluyor. Release uyarısı, pubspec/README, yayın kontrol listesi ve simülatör
mikrofon komutu güncellendi; ADR-039 önceki ad kararını açıkça yerine geçirdi.
Hedefli **13 test**, tam kalite kapısında **1174 test + 2 opt-in skip** geçti;
analyze/format temiz. Bu repo tutarlılığıdır: Apple Team/provisioning, Android
keystore, mağaza kaydı, imzalı arşiv ve fiziksel cihaz kurulumu hâlâ dış
kapılardır. Commit/push/yayın yapılmadı.

**2026-11-02 — PRIV-01 Verilerimi sil kapsamı:** LAUNCH-AUDIT'te bulunan hata düzeltildi. Ayarlar > Verilerimi sil ve Baştan başla artık zamanlanmış hatırlatmayı iptal ediyor, çalışma tercihlerini ve sonuç geçmişini de siliyor; koro verisi ve medya silinmeye devam ediyor. `TrainerStore` en son sıfırlanıyor: bir adım düşerse kullanıcı Ayarlar'da kalıyor, "Veriler silinemedi" mesajını görüyor ve tekrar deneyebiliyor. `PracticeReminderCoordinator.wipe()` eklendi; `disable()` kullanılmadı çünkü hata durumunda eski hatırlatmayı geri kuruyor. Onay metni yeni kapsamı söylüyor. Yeni 6 testle tam **1154 test geçti**, 2 opt-in tur atlandı; analyze/format temiz. Yeni widget testi `history.clear` çıkarılınca düştü. `integration_test/app_journeys_test.dart` iPhone 17 simülatöründe (iOS 27) 6/6 geçti: silme akışı gerçek `result_history.json`, `practice_preferences.json` ve `choir_media` üzerinde doğrulandı. Aynı dosyadaki `bySemanticsLabel('Geri')` bayat kalmıştı, `byTooltip` oldu. Sınırlar: kilitlenmeden kalan `choir-take-*`, `choir-review-*` geçici dizinleri silme kapsamında değil, `OrphanAudioCleaner` da bu önekleri temizlemiyor; hatırlatma iptali gerçek bildirimle ve gerçek telefonda denenmedi. Commit yok.

**2026-11-02 — LAUNCH-AUDIT canlıya çıkış ve rakip incelemesi:** Yalnız inceleme; uygulama kodu değişmedi. Doğrulanan: `quality_check` 1148 test geçti, 2 opt-in tur atlandı; `flutter build appbundle --release` 63,9 MB AAB üretti ancak Android debug anahtarıyla imzalı (`android/key.properties` yok), bu haliyle Play'e yüklenemez. `--no-pub` ile aynı derleme eski `GeneratedPluginRegistrant` yüzünden düştü; normal derlemede sorun yok. Hedef SDK 36, Play'in 31 Ağustos 2026 kuralını karşılıyor. Makinede yalnız Apple Development sertifikası var, Apple Distribution ve provisioning profile yok; Apple hesap üyeliği doğrulanmadı. Kodda bulunan hata (PRIV-01 ile düzeltildi): Ayarlar > Verilerimi sil yalnız `TrainerStore.resetAll` ve `ChoirStore.clearAll` çağırıyor; `FileResultHistory`, `FilePracticePreferences` ve zamanlanmış hatırlatma temizlenmiyor (kod okuması, çalıştırılarak denenmedi). Yayın riski: Kullanım koşulları metni uygulamayı beta ve içeriği taslak diye tanımlıyor, üyelik ekranı kapalı düğme gösteriyor; açık mağaza yayını öncesi ele alınmalı. Tek ses, ezgi ve trainer söyleme oturumlarında `scoringEnabled=false` sürüyor; canlı perde yok. Rakip tarafı: VocalCentric teslim toplama, take onayı, iyileştirme isteği ve AI perde geri bildirimini birlikte sunuyor; `2026-10-31-legato-and-naming.md` içindeki koro akışı farklılaşma önerisi artık bu ürüne karşı değerlendirilmeli. Chorilo arayüz dilleri arasında Türkçe var. `RELEASE_READINESS.md` kimlik satırı eski (`com.resonia.resonia`). Fiziksel cihaz, ses, eğitimci ve pilot kapıları açık kalır. Commit yok.

**2026-11-02 — DATA-03g bounded export üretimi:** Dışa aktarma yalnız importun
kabul ettiği sınırlar içinde belge üretiyor: en çok 5000 sonuç ve UTF-8 olarak
en çok 4 MB. Fazla kayıt encode edilmeden, büyük payload ise panoya gitmeden
reddediliyor; ekran bounded hata gösterip retry'ı açık bırakıyor. Böylece
uygulamanın ürettiği belge kendi decoder'ı tarafından boyut nedeniyle
reddedilecek veya panoyu gereksiz büyütecek biçimde yayımlanmıyor. Hedefli
**51 test** ve tam **1148 test geçti**, 2 opt-in tur atlandı; analyze/format
temiz. Gerçek cihaz clipboard kapasitesi ve iki cihaz kabulü hâlâ açıktır.

**2026-11-02 — DATA-03f eksiksiz export okuma kapısı:** Yerel sonuçlar
okunabilse bile taşınabilir çalışma tercihleri okunamıyorsa export artık
yakalanmamış hata veya kısmi belge üretmiyor. Kullanıcıya tercihlerin
okunamadığını ve panoya hiçbir şey yazılmadığını söylüyor; özel hata ayrıntısı
gösterilmiyor ve eylem yeniden kullanılabiliyor. Hedefli **49 test** ve tam
**1146 test geçti**, 2 opt-in tur atlandı; analyze/format temiz. Bu dosya/pano
kod kapısıdır; gerçek cihaz panosu, hesap veya bulut kabulü değildir.

**2026-11-02 — DATA-03e veri taşıma kaynak izolasyonu:** Veri taşıma ekranı
export/import başında history, profil ve taşınabilir tercih kaynaklarını tek bir
operation snapshot'ına bağlıyor. Bu bağımlılıklardan biri ekran açıkken
değişirse eski bekleyen export panoya yazamıyor; açık import onayı yeni kaynağa
uygulanamıyor ve eski başarı/hata yeni ekranda görünmüyor. Yeni kaynakta eylemler
yeniden kullanılabiliyor. Onay metni attempt ile session tekilliğini birlikte
açıklıyor. Hedefli **48 test** ve tam **1145 test geçti**, 2 opt-in tur atlandı;
analyze/format temiz. Bu yerel async izolasyondur; hesap, bulut senkronu, gerçek
iki cihaz panosu veya cross-store transaction değildir.

**2026-11-02 — SHELL-04p başlangıç kontrolü yenileme sınırı:** Başlangıç
kontrolü de ortak güvenli foreground yenileme davranışına alındı. Yalnız gerçek
arka plan→ön plan dönüşünde yerel geçmiş bir kez yeniden okunuyor; `inactive`
kesintisi ve yinelenen `resumed` okuma başlatmıyor. Repository, hedef veya
katalog değişince eski özet hemen loading arkasına alınıyor ve yeni bağımlılığın
sonucu bekleniyor. Bu yol egzersiz açmıyor, medya/mikrofon restore etmiyor ve
history yazmıyor. İlgili **41 test** ve tam **1143 test geçti**, 2 opt-in tur
atlandı; analyze/format temiz. Fiziksel lifecycle/offline cihaz kabulü ve
öğrenci/eğitimci doğrulaması açık kalır.

**2026-11-01 — REL-07e oturum kimliği tekilleştirme:** Yerel geçmiş artık
yalnız `attemptId` değil, sonuçtaki `sessionId` sınırını da tekil tutuyor. Aynı
oturumun aynı kanıtı farklı deneme kimliğiyle tekrar gelirse duplicate sayılıyor;
aynı oturum için farklı kanıt conflict olup mevcut kaydı değiştirmiyor. Toplu
içe aktarma bu kararı kapasiteden önce atomik planlıyor; diskte önceden yinelenen
attempt/session kimliği bozuk geçmiş sayılıyor ve dosya korunuyor. Eski geçmiş
sessizce göç ettirilmedi veya yeniden yazılmadı. Test fixture'larında gerçekten
ayrı turlara ayrı session kimliği verildi. Tam **1141 test geçti**, 2 opt-in tur
atlandı; analyze/format temiz. Bu yalnız yerel history bütünlüğüdür; hesap/bulut
senkronu, gerçek cihaz/ses, eğitimci/pilot veya yayın kabulü değildir.

**2026-11-01 — REL-06f protokol parmak izi:** Doğrulanmış egzersiz protokolünün
nota/ritim dizisi, sunum ve cevap sırası, akort, tempo, ölçü, recall, tekrar
kotası ve yardım politikalarının tamamı sürümlü SHA-256 kimliğine bağlandı.
Ritim sonucu bu kimliği kanıt olarak saklıyor; öğrenme kohortu, sonraki adım,
beceri durumu, haftalık rapor ve kaldığın yer yalnız tam eşleşen kimliği kabul
ediyor. Kimliği olmayan eski ritim sonuçları silinmiyor veya yeniden yazılmıyor,
ancak doğrulanabilir öğrenme kanıtı sayılmıyor. Algı modülleri protokolsüz
oldukları için değişmedi. Tam **1136 test geçti**, 2 opt-in tur atlandı;
analyze/format temiz. Bu kimlik içerik hakkı veya ses dosyası imzası değildir;
diğer oturum bağları ve dış cihaz/ses/eğitimci kapıları açık kalır.

**2026-11-01 — REL-06e oturum yardım kanıtı:** Sonuca yazılan `assistance`
kanıtı; referans çalma sayısı, perde ipucu, transpozisyon, eşlik ve yapılandırılmış
hatırlama gecikmesini katı şema ile taşır. `ExerciseProtocol` yardım izinlerini,
tekrar kotasını ve üst sınırları doğrular. Ritim sonucu bu kanıtı gerçek oturum
sayacıyla yazar. Beceri grafiği yalnız tek referans dinleme ve sıfır yardım
kullanımını bağımsız kanıt sayar; bozuk, çelişkili veya izin dışı kanıt güvenli
biçimde destekli kalır. Eski `referencePlays` sonuçları okunmaya devam eder.
Yapılandırılmış gecikme yalnız politikadır; ölçülmüş kullanıcı gecikmesi ya da
hafıza kanıtı değildir. Tam **1131 test geçti**, 2 opt-in tur atlandı;
analyze/format temiz. Puan eşikleri değişmedi; diğer oturumların bağlanması,
protokol parmak izi, gerçek cihaz/ses ve eğitimci kabulü hâlâ açıktır.

**2026-11-02 — NAME-02 görünen ad Vocalart:** Kullanıcı ad aramasından sonra Vocalart'ı seçti (NAME-01'deki Sinyorina'nın yerine). NAME-01'in değiştirdiği bütün kullanıcıya görünen yerler Vocalart oldu; Türkçe ekler ünsüzle biten ada göre düzeltildi (’a, ’ın, ’ı). Ön tarama (hukuki görüş değil): ABD/İngiltere App Store'da aynı adda uygulama yok, WIPO Global Brand Database'de "vocalart" kaydı yok; vocalart.com kayıtlı, vocalart.app ile kullanıcının düşündüğü vocalartmusic.com/.app boş. Türkiye/Almanya/İtalya mağazaları sonuç döndürmedi, TÜRKPATENT ayrıca aranmadı. Ardından kullanıcı isteğiyle uygulama kimliği `com.mennansevim.vocalart` oldu: iOS `PRODUCT_BUNDLE_IDENTIFIER` (RunnerTests `.RunnerTests`), Android `namespace`/`applicationId` ve `MainActivity` paketi (`kotlin/com/mennansevim/vocalart/`); `xcodebuild -showBuildSettings` yeni kimliği okuyor. Simülatör derlemesi denenemedi: Flutter 3.44.4'ün `debug_unpack_ios` adımı Xcode 27.0 (27A266a) `lipo -verify_arch arm64 x86_64` çağrısında "requires exactly one input file" hatasıyla düşüyor; bu araç zinciri uyumsuzluğu kimlik değişikliğinden bağımsız. Çözüm: `ios/Flutter/Debug.xcconfig` ve `Release.xcconfig` içinde `ARCHS[sdk=iphonesimulator*]=arm64` (Apple Silicon simülatörü yalnız arm64 ister; cihaz derlemesi etkilenmez). Sonra simülatör derlemesi geçti, paket `com.mennansevim.vocalart` / görünen ad `Vocalart`, uygulama iPhone 17 Pro simülatöründe karşılama ekranına açıldı; imzasız cihaz release derlemesi (`flutter build ios --release --no-codesign`) de geçti. Intel Mac simülatörü artık desteklenmiyor; Flutter Xcode 27'yi desteklediğinde bu satır kaldırılabilir. Android derlenmedi. İç kimlikler (paket, sınıf, `RESONIA_CHANNEL`, `.resonia`) değişmedi. Commit'e giren hâlin tam paketi **1100 test geçti** (çalışma alanındaki commit'lenmemiş diğer işlerle 1146), 2 opt-in tur atlandı; analyze/format temiz. Cihazda bakılmadı. Commit yok.

**2026-10-31 — NAME-01 görünen ad Sinyorina:** resonia.app başka yerlerde kullanıldığı için kullanıcı yeni adı Sinyorina olarak belirledi. Kullanıcının gördüğü her yer değişti: iOS ana ekran adı ve mikrofon izni metni, Android etiketi, uygulama başlıkları, karşılama ekranı, ayarlar, izin kurtarma ve hata metinleri (32 satır); testlerdeki beklentiler güncellendi. Değişmeyenler: Dart paketi `resonia`, sınıf/dosya adları, `RESONIA_CHANNEL`, `.resonia` koro dosyaları, kod yorumları, dokümanlar ve bundle ID `com.resonia.resonia` (TestFlight öncesi ayrı karar; ilk yüklemeden sonra değişmez). Uygulama ikonu addan bağımsız. Tam paket **1124 test geçti**, 2 opt-in tur atlandı; analyze/format temiz. Cihazda ve simülatörde bakılmadı; ad için marka/App Store uygunluğu kontrol edilmedi.

**2026-10-31 — DESIGN-07 kişisel ekranlar koro diliyle:** Kullanıcı isteğiyle koro ekranlarının görünümü kişisel ekranlara taşındı. Ortak parçalar `kit.dart`'a alındı: `CrumbBar` (geri oku + mor büyük harf yol etiketi, `ChoirPage` de bunu kullanıyor), `PageTitle`, `TT.heroCaps`, `trCaps`. Geri düğmesi her yerde yalın ok oldu, `TopBar` başlığı yol etiketine döndü. Beceri başına renkler (yeşil, kırmızı, pembe, sarı, mavi) kalktı; tek vurgu mor, beceriler ikonla ayrılıyor. Beceri ekranı, İlerleme seviye kartı ve Ses Atölyesi kartı patlıcan hero + limon etiket + Lora başlık oldu. Sekmelerde (Ses, İlerleme, Ayarlar) yol etiketi + büyük başlık var. Serbest çalışma seçimleri hap biçiminde. Ses aralığı testindeki emojiler limon kutuda Lucide ikon oldu. Ders, quiz, üyelik, beceri istatistiği ve çok seslilik ekranlarının başlıkları yol etiketi düzenine geçti. Kişisel ekran turu artık gerçek yazı tiplerini yüklüyor (`test/support/tour_fonts.dart`). Tam paket **1122 test geçti**, 2 opt-in tur atlandı; analyze/format temiz; iki tur da çalıştı ve görüntüler gözle kontrol edildi. Değişmeyenler: onboarding, nefes, oturum sonu ve quiz gövdeleri (yalnız renk ve başlık değişti), `Segmented` kontrolü. Testte ♭/♯ işaretleri kutu görünüyor; Inter alt kümesinde bu karakterler yok, cihazda sistem yazı tipine düşüp düşmediği kontrol edilmedi. Simülatörde ve gerçek telefonda bakılmadı. Commit'e yalnız bu işin dosyaları girdi; diskte yer kalmadığı için o hâlin testleri ayrıca çalıştırılamadı, yalnız analyze temiz.

**2026-10-31 — AUDIO-04c atomik reviewed chord bankası:** Özel kökteki sabit `reviewed_chords.json`, byte/UTF-8/JSON/strict schema/symlink kapılarından geçiyor; 2/3/4 kapsamının tamamı ve manifestteki bütün WAV dosyaları hash/header/path kontrolünü geçmeden `LoadedChordBank` yayımlanmıyor. Tek bozuk/eksik kayıt tüm bankayı kapatıyor; hata özel kök yolunu sızdırmıyor ve hiçbir ses/izin/mikrofon eylemi başlamıyor. 8 yeni testle tam **1122 test geçti**, 2 opt-in tur atlandı; analyze/format temiz. Bu yalnız dosya bütünlüğü ve atomik availability kapısıdır; nota/akort/tını/hak/eğitim uygunluğu, gerçek cihaz ve insan sesi kanıtı değildir. Placeholder rota gerçek kayıtların ortak incelemesine kadar kapalı.

**2026-10-31 — AUDIO-04b reviewed attempt composition:** Reviewed loader'dan geçmiş tek WAV kaydı; fresh player, PCM okuyabilen capture backend, isolate worker, referans session, kalibrasyon/cevap session ve diagnostic coordinator zincirine tek sahiplik sınırında bağlandı. Mobil fabrika yalnız nesneleri kurar; izin istemez, ses çalmaz, mikrofon açmaz ve placeholder rotayı etkinleştirmez. Geçersiz policy/tolerans native kaynak ayırmadan reddedilir; backend/worker kurulum hatalarında ayrılmış player/backend kapatılır. 5 yeni testle tam **1114 test geçti**, 2 opt-in tur atlandı; analyze/format temiz. Gerçek piyano kayıtları manifest/hak/etiket incelemesinden geçmeden kullanıcı rotası kapalı; insan sesi/VAD, fiziksel cihaz ve eğitimci kabulü açık.

**2026-10-30 — AUDIO-04a reviewed chord deneme ekranı:** Var olan CONS-01/02 zinciri dependency-injection ile açılan puansız 2/3/4 ses ekranına bağlandı: açık ortam kalibrasyonu → birlikte piyano dinleme → tek sürekli kayıtta sırayla söyleme → kalite kapısı → segment/matcher → açıklayıcı aday sonucu. Exact ve any-order yönergesi, learning notaları ve recall hedef gizleme, canlı yalnız-enerji alanı, izin/route/cancel kaynak yaşam döngüsü korunuyor. Sonuçlar eksik/fazla/farklı perde/oktavı açıklayabilir; puan/history/mastery/AI yazmaz. Placeholder rota kullanıcı piyano kayıtları reviewed manifestten geçene kadar kapalıdır. **1109 test geçti**, 2 opt-in tur atlandı; analyze/format temiz. Gerçek piyano fixture'ı, insan sesi/VAD, telefon ve eğitimci kabulü açık.

**2026-10-30 — AUDIO-03b canlı enerji frame'i:** Recorder'ın 100 ms aralıklı, cihazlar arası kalibre edilmemiş dBFS akışı provenance taşıyan `VisualFeedbackFrame` dizisine bağlandı. Kalibrasyon ve cevap fazları ayrıdır; geçersiz plugin değerleri frame üretmez. Canlı alan yalnız enerji gösterir: signed cents, confidence ve stability null kalır, tuning ekseni çizilmez ve ekranda “perde ölçülmüyor / puan değildir” yazısı korunur. Test backend'i mikrofon diye sunulmaz. Hedefli 12 ve tam **1102 test geçti**, 2 opt-in ekran turu atlandı; analyze/format temiz. Canlı pitch/sent frame'i, VAD, gerçek cihaz FPS'i ve akustik kabul AUDIO-03c/CAL-02/BENCH-01 kapısıdır.

**2026-10-30 — AUDIO-03a tanısal ses alanı:** `VisualFeedbackFrame` tek yönlü UI sözleşmesi ve Aurora `CustomPainter` ses alanı eklendi. Tek ses oturumu yalnız kalite kapısından geçmiş analiz tamamlandıktan sonra gerçek diagnostic evidence'ın signed cents ve kayıt tepe seviyesini gösteriyor. Periyodik-frame oranı güvene, pitch dispersion kararlılığa yükseltilmiyor; ikisi ölçülmediyse null ve ekranda açıkça “ölçülmedi”. Test/mock kaynak mikrofon diye sunulmuyor, renk başarı kodlamıyor, ±100 sent ekran sınırı ham sent değerini değiştirmiyor, reduced-motion/büyük yazı eşdeğer metni koruyor. **1098 test geçti**, 1 opt-in ekran turu atlandı; analyze/format temiz. Canlı frame stream, VAD, skor, gerçek telefon ve insan sesi benchmark'ı açık.

**2026-10-30 — DESIGN-06 Figma karşılaştırması:** 18 Figma ekranının tamamı okundu; kalan 14 ekran kodla tek tek karşılaştırıldı. Material ikonlar Lucide (`lucide_icons_flutter`, MIT, ince çizgi) oldu; kaydırıcı tutamağı Figma'daki küçük mor nokta oldu; parti ve filtre seçimleri kaydırmadan satır kırıyor (`OptionChip`). Durum rozetleri, son tarih kutusu, buton ikonları, kart ölçüleri ve boşluklar Figma değerlerine çekildi. Şefin işaretlediği anlar dalga üzerinde gösteriliyor; kayda yeniden başlatma düğmesi eklendi. Bilerek farklı kalanlar: muted metin rengi `6C6776` (Figma `807686` kontrastı düşük), Bugün verileri, hesap avatarı (hesap yok), kayıt öncesi mikrofon göstergesi, Otomatik hizala, eser metni yapıştırma, işaret kartında üç nokta ve işaret başına ses, Kabul/Tekrar iste kararı, Ön sayım, eserde solfej/sözlü bilgisi. Kontrol: `quality_check` 1106 geçti, 2 atlandı. Simülatörde yalnız ilk açılış ve Lucide ikonu görüldü; yeni kayıt ekranları gerçek eklentiyle, gerçek telefon, kulaklık, Bluetooth ve Android denenmedi. Commit yok.

**2026-10-30 — Ad değişikliği: Resonia:** Kullanıcı kararıyla uygulama adı her yerde Resonia oldu: görünen ad, Dart paketi (`package:resonia`), sınıf ve dosya adları, `RESONIA_CHANNEL`, `.resonia` paket uzantısı, iOS ve Android kimliği `com.resonia.resonia`. Proje klasör yolu ve dışarıdan gelen tasarım dosyalarının adları değişmedi. Eski `.harmonia` paketleri artık açılmaz (yayımlanmış sürüm yok). Tam paket 1103 geçti + 2 atlandı; iOS simülatörde çalıştı; Android derlenmedi. Adın mağazadaki ve marka olarak uygunluğu kontrol edilmedi.

**2026-10-30 — DESIGN-05 ana tasarım (ADR-037 güncellendi):** Kullanıcı `Harmonia.zip` içindeki 18 ekranı ana tasarım olarak belirledi (`design-exports/uxpilot/resonia-zip/`); uygulamanın tamamının teması buna geçti: krem zemin, patlıcan kartlar, Inter + Lora (SIL OFL, Figma değerleri), 14 yarıçaplı düğme, üstte yol etiketi. Eser detayı ödev ekranına katıldı, `piece_screen.dart` kaldırıldı; kayıt hazırlığı, kayıt, önizleme, şef dinleme, kaynak arşivi (arama, filtre) ve yeni ödev/eser formları yenilendi. Bilinçli farklar: Otomatik hizala yok (kulaklıkla kayıtta karşılaştıracak eşlik mikrofona girmez), kayıt öncesi mikrofon göstergesi yok (mikrofon kullanıcı başlatmadan açılmaz), solfej/sözlü seçimi ve Kabul/Tekrar iste korundu, Beceriler ızgarası Bugün'de kaldı, "SON BAKTIKLARIN" yerine gerçek en yakın ödev gösterilir. Dalgalar gerçek ses verisindendir. Figma bağlandı, dosya linki bekleniyor. Gerçek cihaz kapıları açık.

**2026-10-30 — DESIGN-04 UX Pilot akışı (ADR-037 güncellendi):** Kullanıcının `design-exports/uxpilot/uxpilot-export-10-30-26.pdf` 8 ekranı uygulandı: Bugün (Merhaba, Günlük rota kartı, Koro güncellemeleri, Beceriler ızgarası, beyaz alt menü), yeni eser detayı (`piece_screen.dart`), pratik mikseri, Kayıttan önce, kayıt, önizleme + hizalama, şef Ödevi dinle (not ekle, sesli not), yeni ödev. Veri olmadığı için alınmadı: şarkı sözü satırları, profil fotoğrafları, "12 arkadaşın gönderdi", tempo BPM (yüzde gösterilir), üç nokta menüsü. Ses dalgası gerçek WAV örneklerinden çizilir, yalnız yükseklik gösterir; WAV değilse sürgü kalır. Haftalık çubuk Bugün'den kalktı.

**2026-10-30 — DESIGN-03 İfade tasarım dili (ADR-037):** Kullanıcı 10 yönden 4. yönü seçti. Personal + Koro ortak temeli `lib/trainer/ui/kit.dart`: mor #6A3DE8, limon #D8F36A (yalnız koyu yazıyla), şeftali #FF8A6B, Bricolage (başlık) + Figtree (metin), hap düğmeler, 24–34 yarıçaplı kartlar, tonal alt menü. Eski ResoniaApp kabuğu değişmedi. Koro: öne çıkan tek eser, şefin yorumu Kaydet'in üstünde, dinleme ekranında tekrar eden etiketler kaldırıldı, kayıt şekli gerçek mikrofon seviyesine göre büyür (hareket azaltma açıksa durur). Yazı tipleri SIL OFL, statik kesim, `assets/fonts`. Testler ve 19 ekran görüntüsü üretildi; simülatörde gerçek yazı tipleri doğrulandı. Koro kayıt zincirinde mantık değişmedi, gerçek cihaz kapıları açık. Personal'ın tüm ekranları tek tek gözden geçirilmedi; koyu tema yok.

**2026-10-30 — CHOIR-A0 Koro modülü (kod + simülatör, ADR-036):** Kullanıcının anlattığı iş akışı uygulandı. Şef: koro oluşturur, tek ödevde birden çok eser, her eser için solfej/sözlü, ölçü aralığı veya yazılı bölüm, eşlikli kayıt isteği, MIDI + kanal→parti eşlemesi + hak beyanı, son tarih; dinleme sırası, 1/1,25× hız, ana işaret (nefes kaçağı dahil), etiket, yazılı yorum, kendi sesiyle not, kabul/tekrar iste. Korist: pakete katılır, ödev/eser/son tarih görür, MIDI ile çalışır (kendi partisi öne, diğerleri kısık, %50–120 hız, metronom, ön sayım, döngü), tek telefonda eşlikli kayıt alır, hizalama kaydırıcısıyla düzeltir, başka cihaz kaydını dosyadan ekler, şefe gönderir, geri bildirimi ve şefin sesini dinler, Personal çalışmaya geçer. Kaynaklar: nota, ders kaydı, not. Bugün sekmesinde en yakın son tarih. Sunucu yok: `.resonia` paketleri kişinin kendi paylaşımıyla taşınır; paket boyut/şema/hash/kimlik denetimli, bozuksa hiçbir şey kaydedilmez. TR/EN metin, yerel saat dilimi, yaygın dillerde parti adı önerisi. Yeni bağımlılıklar: `file_picker`, `share_plus`, `archive`, `open_filex`, `flutter_localizations`. **1095 test geçti**, 1 opt-in atlandı; analyze/format temiz. iPhone 17 Pro simülatöründe `integration_test/choir_journey_test.dart` (gerçek `record` + `just_audio` ile aynı anda çalma/kayıt, miks, hizalama, paket gidiş-dönüşü) ve `app_journeys_test.dart` 6/6 geçti; ekranlar elle gezildi, simülatör hoparlör rotasında engel doğru çıktı. **Kapılar açık:** gerçek telefonda kulaklık, bleed, gecikme ve Bluetooth (CAL-03b, CHOIR-01), Android derlemesi, gerçek koro MIDI'si, gerçek şef/koro pilotu, hukuk metni, paket imzası/kimlik, sunucu kararı (K2), son tarih bildirimi, divisi, AAC sıkıştırma (kayıt WAV, ~5 MB/2 dk). Modül ürün olarak bitmiş değildir.

**2026-10-30 — AUDIO-01 kod kapısı:** Fixture manifesti → hash/header/sample
rate/count doğrulaması → PCM16 decode → hedef bağımsız pitch frame zinciri tek
entegrasyon sözleşmesinde sabitlendi. 256 örnekli kısa WAV dosya kapılarını
geçse bile `insufficientData` kalıyor ve Hz uydurmuyor; C4/C5 fixture'ları WAV
header saatini koruyup ayrı oktavlar olarak çıkıyor, C5→C4 karşılaştırması
`octaveOffset: 1` ve yaklaşık +1200 sent. İki yeni sentetik fixture testi var;
lisanslı/etiketli insan kaydı, VAD, mikrofon, cihaz veya öğrenci başarısı kanıtı
değil. **1043 test geçti**, 1 opt-in ekran turu atlandı; analyze/format temiz.

**2026-10-30 — DESIGN-02 (tasarım devri uygulandı):** `design-exports/harmonia-design-handoff.zip` taslağı mevcut trainer bileşenleriyle uygulandı. Bugün: gradyan rota kartı + süreye göre adımlar (HOME-02: ≤3 dk yalnız ders, ≤5 dk 1 dk nefes + ders, daha uzun 2 dk nefes + ders + Koro). Yeni `BreathScreen` (PREP-01): görsel/haptik, mikrofonsuz, duraklatılabilir, arka planda durur; yalnız günün adımını işaretler, seri/XP/mastery'ye yazmaz; 4/2/6 ritmi taslak, eğitimci onayı yok. Ders sonu (RESULT-02): skor kartı + ÖLÇÜLDÜ/ÖLÇÜLMEDİ/DENEYSEL kanıt kartları + açılır ayrıntı; “Yanlışları tekrar et” (RETRY-02a) karışan seslerle 3 yeni örnek sorar, `record:false`. Ertesi gün kalıcılık kontrolü yok. Ayarlar › Üyelik önizlemesi fiyatsız ve satın alma düğmesi kapalı (taslaktaki 249/799 TL kullanılmadı). Sekmeler korunuyor. 1012 test, analyze/format temiz; iOS 26.5 simülatöründe Bugün ve Nefes elle, sonuç/üyelik ekran turuyla görüldü. Gerçek telefon, kullanıcı ve eğitimci kabulü açık.

**2026-10-30 — IA-01b Personal dil ve iddia tutarlılığı:** Ekran turunda bulunan koro dili temizlendi: İlerleme seviyeleri rol-nötr (Dinleyici → Çırak → Kalfa → Usta → Üstat → Maestro; eşikler aynı), son 7 gün iki harfli gün adlarıyla (Bugün çubuğuyla aynı), Ayarlar “SES” bölümü / “Çalışma aralığım” / “Çalışma aralığı: Alto”, nota gösterimi “Solfej (Do Re Mi)” (♭ işareti hem anlamsızdı hem test fontunda kare çıkıyordu), Premium özelliğinden “Koro” çıkarıldı. SATB seçimi uygulamanın ölçmediği bir “ses tipi” değil yalnız çalışma aralığı olarak sunuluyor; aralık testinin eğitmen/şef kararının yerini almadığı korunuyor. Personal pitch/aralık/akor/yürüyüş müfredatı koro üyeliği veya parti seçimini varsaymıyor; çok ses sonucu gelecekteki piyano kayıtlarını doğru adlandırıyor. Domain testi bu sınırı, widget testi İlerleme/Ayarlar dilini koruyor. **1041 test geçti**, 1 opt-in ekran turu atlandı; analyze/format temiz. Ses motoru, SATB sınıflandırması, gerçek cihaz ve eğitimci kabulü değişmedi.

**2026-10-30 — CHOIR-M1 + MIDI-01 (kod, UI/sunucu yok):** `lib/choir/domain/`: `Choir`, `ChoirMember` (şefin partisi olamaz), süreli `Invite` (kişisel/ortak kod, iptal > süre > kota önceliği), `ReferenceAsset` + `RightsDeclaration` (hakkı `unknown` dosya ödeve konamaz), `Assignment` (SATB sırası, kayıt sınırı 10–600 sn, varsayılan 120), `Submission` durum makinesi (taslak → gönderildi → dinlendi → kabul / tekrar iste → yeniden kayıt; puan alanı yok; yalnız aynı koronun şefi değerlendirir), `Feedback` (metin veya etiket zorunlu; etiketin Personal alanı şefin yargısıdır), parti bazlı nötr takip (taslak = gönderilmedi; parti değiştiren koristin eski kaydı sayılmaz). Katı UTC JSON. `lib/choir/midi/smf_reader.dart`: SMF tip 0/1, PPQ bölümü; running status, vel-0 note-off, FIFO çakışan nota, asılı nota sayımı, tempo haritası → saniye, ölçü işareti → ölçü başları; SysEx/kontrol/bilinmeyen chunk atlanır; tip 2, SMPTE, bozuk/kesik/sınır aşan dosya `MidiFormatException`. Fixture'lar testte üretiliyor, dış dosya kopyalanmadı. 26 yeni test; tam paket 1039 geçti, analyze/format temiz. Bağlı ekran, sunucu, gerçek koro MIDI'si ve seslendirme yok.

**2026-10-30 — IA-01 + ONB-03 (ADR-035 uygulandı):** “Koro” sekmesi herkes için **Ses** sekmesi oldu (Ses Atölyesi: aynı ses aralığı, tek sesli, aksak, kaç ses, piyano yer tutucusu; etiketler değişmedi). Günlük rotanın son adımı “Ses” (`DailyRoute.voiceStep`, `route_voice`). Onboarding: karşılama kişisel çalışma diliyle; rol sırası bireysel → enstrüman → korist → şef, alt metin “koro modülü ayrı ve henüz hazır değil”; aralık (eski parti) adımı **Atla** ile geçilebilir, “Bilmiyorum” seçeneği kaldırıldı, seçili aralığa tekrar dokunmak temizler; odak seçeneği `koro` → `voice`. Hazır ekranındaki ses satırı artık odak seçimine değil gerçekten rotada ses adımı olup olmadığına bağlı (eski satır 3–5 dk'da yanlış söz veriyordu); korist/şef rolüne “Koro modülü henüz yok” satırı. Eski kayıtlar migration gerektirmiyor (`focus: koro` yok sayılır, `partAsked` artık okunmuyor). Rol hâlâ yalnız kaydediliyor, akışı değiştirmiyor. 1013 test geçti, 1 opt-in atlandı; analyze/format temiz; ekran turu görüntüleri elle kontrol edildi. Entegrasyon yolculukları iPhone 17 Pro (iOS 26.5) simülatöründe **6/6 geçti** (~1 dk 23 sn); gerçek cihaz/kullanıcı kabulü açık. Koro modülünün kendisi (davet, ödev, şef paneli) yok.

**2026-10-30 — Personal + Choir planı (plan, kod değil):** Kullanıcı kararı: koro ayrı modül; ses, nefes, kulak eğitimi tüm kullanıcılar için. Plan [PRODUCT_PLAN_PERSONAL_CHOIR.md](./PRODUCT_PLAN_PERSONAL_CHOIR.md)'de: tek uygulama/tek hesap, Personal ana kimlik, davetli Koro modülü + Flutter web şef paneli (ADR-035). Choir C1 (koro, davet, parti, referans ses, ödev, kayıt gönder, şef dinleme kuyruğu) AI/ölçüm gerektirmez ama sunucu/hesap/upload/hukuk ister — repoda hiçbiri yok. C2 MIDI parti çalışması, C3 otomatik değerlendirme BENCH/VAD/CHOIR-01 kapılarına bağlı. 999 TL/koro örneği KDV ve kanal kesintisiyle ≈700–800 TL katkıya düzeltildi. Kullanıcı kararı bekleyenler: şef görüşmeleri, backend, reşit olmayan koristler, ödeme kanalı, pilot koro. Kararsız başlanabilecek kod: IA-01/ONB-03, CHOIR-M1 domain, MIDI-01 okuyucu.

**2026-10-29 — Ürün yönü (plan, kod değil):** Dış LLM rakip/gelir önerisi değerlendirildi; 90 günlük faz planı, kabul/uyarla/ret listesi ve KDV dahil düzeltilmiş gelir hesabı [PRODUCT_ROADMAP_90D.md](./PRODUCT_ROADMAP_90D.md)'de. Önerilen sıradaki kod işleri HOME-02 (süreye göre tek rota) → PREP-01 (ölçümsüz nefes) → RETRY-02 → RESULT-02; kullanıcı kararları §7'de bekliyor.

**2026-10-29 — E2E-01:** `integration_test/app_journeys_test.dart` ile uygulama gerçek kullanıcı gibi, production kablolamasıyla (dosya depolama, gerçek ses çalma, eklentiler) simülatörde uçtan uca test ediliyor: onboarding + sekmeler + soğuk yeniden başlatma, yarım onboarding'e dönüş, bugünkü ders + kalıcılık, 8 soruluk perde pratiği sonuna kadar, Koro aralık girişi + kaç ses, verileri sil. iPhone 17 Pro (iOS 27) simülatöründe **6/6 geçti** (~1 dk 22 sn). Komut: `flutter test integration_test -d <id>`; `quality_check` yalnız formatını kontrol ediyor (1004 kod testi + analyze/format temiz). Mikrofon, bildirim izni sistem penceresi, duyulan ses, gerçek telefon ve insan kullanıcı kapsam dışı; cihaz/pilot kapıları açık.

**2026-10-29 — TRAINER-03 (ADR-034):** Ders yolu, quiz, ders akışı, müfredat sırası/metinleri, oturum sonu ve istatistik ekranları da Resonia'ya özgü yeniden yazıldı (Basamak/Ara durak/Konser provası; Dinle → Söyle → Ayırt et; dinleme diski). Referans uygulamadan kalan metin/düzen yok; tür ortak.

**2026-10-29 — TRAINER-04a:** Pitch eğitmeninin isteğe bağlı “Söyle” adımı için UI'dan bağımsız, puansız session composition eklendi. Dersin item/bölge/parti/tını hedefi immutable MIDI+Hz referansına bağlanıyor; sentetik referans ayrı player'dan, cevap mevcut kalibrasyon/kalite/worker kapılı tek-ses oturumundan geçiyor. Çıktı yalnız tanısal candidate evidence; ders tamamlama, store, history, mastery veya unlock yazımı yok. 7 yeni testle tam paket 1000 geçti, 1 opt-in ekran turu atlandı; analyze/format/diff temiz. UI wiring, fiziksel cihaz ve insan sesi BENCH/VAD kapıları açık.

**2026-10-29 — TRAINER-04b:** Pitch dersi “Söyle” sayfasına isteğe bağlı ses kontrolü bağlandı. Ekrana giriş izin/mikrofon açmıyor; öğrenci ortam ölçümünü açıkça başlatıyor, referansı dinleyip söylüyor, yalnız kaynak etiketli tanısal sent farkı görüyor ve her an puanlı “Ayırt et” bölümüne geçebiliyor. Arka plan/çıkış denemeyi iptal ediyor, otomatik devam yok; kurulum hatası nötr ve atlanabilir. Diğer eğitmenlerde ve `liveAudio=false` test/preview'da kapalı. 4 widget testiyle tam 1004 test geçti, 1 opt-in ekran turu atlandı; analyze/format/diff temiz. Gerçek telefon, insan sesi, audibility, VAD/BENCH ve eğitimci kabulü açık.

**2026-10-29 — TRAINER-02 (farklılaşma, ADR-033):** Eğitmen modülü artık Resonia görsel kimliğinde ve koro öncelikli: Bugün / Koro / İlerleme / Ayarlar sekmeleri, 8 adımlı koro onboarding'i (rol, parti, odak), lig/kilit/kullanıcı adı kaldırıldı, seçilen parti dersleri öğrencinin aralığında çalar. Ders/quiz mekaniği hâlâ türün ortak kalıbında; cihaz/insan sesi/yayın kapıları açık.

**2026-10-29 — TRAINER-01 (ana deneyim değişti):** Uygulama artık `lib/trainer/` altındaki kulak eğitimi ikiziyle açılıyor (5 eğitmen, Öğren/Pratik, İstatistik, Sıralama, Ayarlar, kalıcı onboarding) ve **Koro Atölyesi** (ses aralığı testi, dinle-söyle, ezgi, ritim, aksak ritim, kaç ses?) ayrı kategori. Ödeme/hesap/lig sunucusu yok; ekranlar bunu açıkça söylüyor. Tam paket 978 test geçti, analyze/format temiz; iOS arm64 simülatör derlemesi başarılı. **Güncelleme (aynı gün sabah):** simülatör onarıldı, Flutter 3.47.8; `flutter run` iPhone 18 Pro (iOS 27) simülatöründe çalıştı. Ana sayfa, pratik quiz'i, ipucu sayfası, Koro Atölyesi ve mikrofonlu ses aralığı testi (izin → kayıt → çekirdek analiz → “ölçülemedi” kapısı) elle doğrulandı; 992 test geçti. Gerçek iPhone'da, insan sesiyle ve sesi kulakla dinleyerek test yapılmadı. Ayrıntı: IMPLEMENTATION_LOG “TRAINER-01”, ADR-032.

**Son kod doğrulaması (2026-10-29):** TRAINER-04b, TRAINER-04a'nın puansız pitch production session'ını yalnız açık kullanıcı eylemiyle dersin “Söyle” sayfasına bağlıyor. Kalibrasyon/dinleme/cevap/analiz durumları açıklanıyor; fake kaynak microphone'a yükseltilmiyor; sonuç store/history/mastery/completion/unlock'a yazılmıyor. Background/çıkış session'ı kapatıyor, production factory hatası öğrenciyi kilitlemiyor. Tam 1004 test geçti, 1 koşullu ekran-turu testi atlandı; analyze, format ve diff temiz. Gerçek cihaz/insan sesi BENCH-VAD ve öğretim kabulü hâlâ açık kapı.

**CAL-03a:** Ortak gözlenen saat, route/rate bağlamı ve 8–64 trial doğrulanır; medyan/MAD/ham P90–P10, aykırı trial indeksleri ve çekimser durumlar raporlanır. Planlanan playback timestamp'i duyulmuş klik değildir; mixed clock ve inferred route reddedilir. Tap hizalama motor yanlılığını içerir; loopback toplam gecikmesi dokunma pipeline'ına taşınamaz. Bu diagnostic **LatencyCalibration üretmez, ritim düzeltmez ve count-in açmaz**. Gerçek ölçüm adapter'ı/protokolü CAL-03b ve cihaz kapısı açık.

**LEARN-01a (22:05 TRT, ayrı oturum):** taslak beceri grafiği (15 düğüm; önkoşul, döngüsüzlük ve rota kuralları doğrulanır), kanıta dayalı durum merdiveni (ölçülmedi → çalışılıyor → destekle → bağımsız → sonraki gün korundu) ve hedefe göre filtrelenen “Beceri haritası” ekranı. Yalnız ritim düğümleri uygulamada ölçülüyor; diğerleri dürüstçe “henüz ölçülmedi”. 436 test (CAL-03a'nın 21 testi dahil), analyze/format temiz. Eğitimci onayı yok; kilit yok.

**PERC-01 (23:00 TRT):** “Tiz mi, pes mi?” dinleme çalışması — 8 sentetik ton çifti/tur, dengeli (her zaman aynı düğme = %50), tohumlu; cevap dokunmayla, mikrofon/DSP yok; şans düzeyi ekranda. Sonuç `touch` kaynaklı, `dimension: perception`, accuracy ölçülü, timing/stability uygulanamaz. Beceri grafiğinde “Tiz / pes ayırt etme” artık ölçülüyor (200 ve 100 cent seviyeleri, taslak ölçüt: art arda iki tur ≥7/8). Değerlendirici ortak `MeasuredExercise` arayüzüne taşındı. 448 test, analyze/format temiz. **iOS simulator build bu turda araç hatasıyla düştü** (Flutter `debug_unpack_ios` mimari kontrolü; framework doğru mimarileri içeriyor; motor önbelleği derleme sırasında yeniden yazıldı, aynı anda başka ajanın test süreci açık) — kod değişikliğinden kaynaklandığına dair kanıt yok, `flutter clean` diğer ajan bitince denenmeli.

**LEARN-03b (23:10 TRT):** Home “Bugünkü öneri” artık beceri grafiği üzerinden, hedefin rotasındaki **tüm ölçülen egzersizleri** (tiz/pes + ritim) kapsıyor: vadesi gelen kalıcılık kontrolü → rotadaki ilk tamamlanmamış ölçülebilir çalışma (tekrar/yeniden dene/sıradaki) → tamam. Ölçülemeyen önkoşullar engellemez. Algı turunda kalıcılık kontrolü = her çift tek dinleme, sonuç işaretli. 454 test, analyze/format temiz.

**iOS simulator build (2026-10-13 22:10 güncel):** Flutter 3.47.7 + Xcode 27.0 ile `flutter build ios --simulator --debug` başarılı; eski Xcode 26.6/Flutter 3.44.4 lipo engeli kapandı. iOS minimum hedef 15.0. Elle gezinti ve gerçek cihaz testi yapılmadı.

**INT-01a (23:30 TRT, ADR-024 hareketli do):** “Dereceyi bul” dinleme çalışması — her soruda tonik bağlamı (do–mi–sol), sonra do → hedef derece; ton soru başına değişir; cevap hece + aralık adı; seçenekler dengeli; şans düzeyi ve en çok karışan derece çifti gösterilir; 3 taslak seviye. Sonuç `Skill.interval`, `solfege: movable_do`, algı boyutu. Beceri grafiğinde “Tonik ve dereceler” ölçülüyor (ilk iki seviye, ≥7/8 × 2); günlük öneri rotada buraya ulaşır. 466 test, analyze/format temiz. Eğitimci terminoloji/içerik onayı yok; iOS simulator build engeli (Xcode lipo) sürüyor.

**2026-10-14 11:55 TRT — REL-09 / OPS-01a:** Beta kanalı, uygulama adı, release
imzalama yapılandırması, iOS gizlilik manifesti, yerel hata günlüğü. iOS simulator
ve Android debug APK build başarılı; gerçek cihazda çalıştırılmadı. Yayın açıkları:
[RELEASE_READINESS.md](./RELEASE_READINESS.md).

**2026-10-14 — UI-01 A+C:** Seçilen tasarım uygulandı (ayrı dal): alt sekmeli
kabuk, beceri yolu, yeni egzersiz ve rapor ekranları, gerçek veriye bağlı ses
görselleri, ikon ve açılış ekranı. Simulator'da açık/koyu kontrol edildi;
gerçek cihaz ve kullanıcı testi yapılmadı.

## Kalan işler — 2026-10-15 (A+C arayüz birleştirmesi sonrası)

Tür: **K** kodla yapılabilir · **Ka** kullanıcı kararı · **D** dış kaynak/insan/cihaz.
Ayrıntılı yayın açıkları: [RELEASE_READINESS.md](./RELEASE_READINESS.md).

**Arayüz (UI/UX)**
- [x] K — GROW-01a/b/c / F27: son7 gün çalışma dökümü, gönüllü 2/3/4/5 gün
  hedefi (günlük seri ve beceri puanından ayrı), desteklenen geçerli turlardan
  yerel takvim. Hedef yok seçeneği, değiştir/kapat, single-flight hata koruması
  ve v1→v2 yerel tercih migration'ı testli. REM-01c izinli yerel hatırlatmayı
  hedefi ve Gelişim ekranında önceki 7 günle çalışma hacmi/egzersiz kırılımı.
  Karşılaştırma öğrenme veya beceri artışı değildir. REM-01c hatırlatmayı
  kod/build seviyesinde bağladı; fiziksel teslimat cihaz kapısıdır.
  Üç ticari referansın diğer farkları ve sırası [benchmark](./COMMERCIAL_BENCHMARK_2026-10.md)
  tablosunda; aile/lig/ticari katalog çekirdek yayını engellemez.
- [x] K — Tek ses sonuç örnekleri A+C düzene taşındı (UX-02k): açık
  simülasyon shell, örnek puan etiketi, nötr invalid ve tema renkleri;
  yardım/noauto/tek işlem/hata/retry/dispose testli. Gerçek mikrofon/puan
  pipeline'ı değildir; geçmişe veya mastery'ye yazmaz.
- [x] K — Ses laboratuvarı A+C düzene taşındı (UX-02j): puansız shell,
  phase kontrolleri, açılır kayıt/gizlilik rehberi, kalite/diagnostic kartları.
  Gerçek seviye göstergesi yalnız capture fazlarında; human voice/cihaz QA
  sayılmaz. Kayıt/silme/worker/lifecycle sözleşmeleri aynı.
- [x] K — Ayarlar A+C kart düzenine taşındı (UX-02i): kısa görünür
  durumlar/açılır rehberler, erişilebilir bölüm başlıkları ve neutral eylemler.
  Profil silme geçmişi silmez; açık onay/çift işlem kilidi, pano hata/retry
  testli. Gerçek cihaz panosu/ekran okuyucu kabulü açık.
- [x] K — Çalışma geçmişi A+C kart düzenine taşındı (UX-02h): açık ölçüm
  kaynağı, karşılaştırma yardımı, büyük yazıya uygun kartlar. Beceri/sürüm/kaynak
  grupları ayrı; kronolojik son3 ve eksik alanlarda çekimser sunum. Yerel
  liste/silme onayı korunur; gerçek cihaz/ekran okuyucu kabulü açık.
- [x] K — Günlük plan A+C düzenine taşındı (UX-02g): taslak shell, açılır
  kurallar ve contextual blok eylemleri; bütçe/geçerli tur/free minutes
  korunur. Öğretim etkisi ve süre/tekrar ölçütleri gerçek pilot bekliyor.
- [x] K — Tek ses oturumu A+C düzenine taşındı (UX-02f): puansız shell,
  phase tabanlı kontrol ve canlı seviye korunur. Gerçek nota kararı/puan
  hâlâ VAD/BENCH/cihaz kapısına bağlı; yalnız UI kod/widget doğrulaması.
- [x] K — Veri taşıma A+C düzenine taşındı (UX-02e): yerel/puansız shell,
  açık onay ve pano hata/retry; çift işlem kilidi. Gerçek cihazlar arası
  pano doğrulaması açık; DATA-03b toplu sonuçları tek atomik dosya commit'inde
  uygular ve yazma hatasında kısmi önek bırakmaz. DATA-03c günlük süre/haftalık
  hedefi v2 ile taşır; hatırlatma/titreşim cihazda kalır. DATA-03d başarılı
  importu açık Bugün görünümüne yeniden başlatmadan yansıtır ve seçili sekmeyi
  korur. DATA-03e ekran bağımlılığı değişirken bekleyen export/import işlemini
  eski kaynak snapshot'ında tutar ve stale pano/yazım sunumunu engeller.
  DATA-03f tercih okuma hatasında sonuç-only kısmi export üretmez.
  DATA-03g entry/UTF-8 bütçesini clipboard çağrısından önce uygular.
  Ses/bulut aktarımı yok.
- [x] K — Piyano yer tutucusu A+C düzenine taşındı (UX-02d): kapalı shell,
  açılır akış ve altı disabled eylem; katalog retry recovery testli. Kayıt,
  hak/nota/kalite QA ve gerçek 2/3/4 modülü hâlâ bekliyor.
- [x] K — Mikroders okuyucu A+C düzenine taşındı (UX-02c): taslak/puansız
  lesson shell, özgün beş faz, açılır ders bilgisi ve geri dön. Okuma
  completion/mastery değildir; içerik/eğitimci ve gerçek cihaz kabulü açık.
- [x] K — Kısa ezgi oturumu A+C düzenine taşındı (UX-02b): kısa yönerge,
  açılır yardım, ChunkyButton, puansız lesson shell. Kod/widget doğrulaması;
  gerçek cihaz ve kullanıcı kabulü değildir.
- [x] K — Bu listede adı belirtilen kalan ekranların A+C migration'ı
  tamamlandı (UX-02b–k). Bu, aşağıdaki ek UX işleri veya cihaz/kullanıcı
  kabulünün tamamlandığı anlamına gelmez. REVIEW-01a/b görsel döküm ve
  karşılaştırmalı sentetik playback kod-test hazır; gerçek playback/cihaz/
  ekran okuyucu/eğitimci kabulü ayrı açık. GROW-01a/b/c tamamlandı; güncel açık
  işler aşağıdaki kabul kapılarında tutulur.
- [x] K — CORE-04c2b seçili ezgi dinleme ekranı: elle aralık/tekrar, parent
  session close→fresh player→route replacement; child close doğrulanmadan
  geri dönüş yok. Skor/history/mastery'ye bağlanmaz. Cihaz/focus/EDU QA açık.
- [x] K — ONB-01 günlük süre adımı (5/12/15): seçim ve kaydet ayrı;
  süreyi değiştirmeden devam mevcut tercihi korur. Kısmi hata/retry/back/
  pending/dispose testli. Kullanıcı kabulü UXR-01 hâlâ açık.
- [x] K — Tur sonu ekranı: "ne duydun / ne seçtin / doğrusu" yan yana ve
  karşılaştırmalı tekrar dinleme (rakip araştırmasındaki en güçlü fark).
  REVIEW-01a görsel döküm iki algı modülünde hazır: sekiz soru, açık doğru/farklı/
  cevap yok etiketi, çalınan sentetik örnek ve dokunma cevabı. Dar/büyük yazıda
  alt alta, genişte yan yana; ses kaydı/söyleme kanıtı değil. REVIEW-01b:
  açık dinle/durdur kontrolleri, son istek kazanır, pending-load/stop/close
  sıralaması, sonuç/history/retention koruması, lifecycle ve fail-closed route
  çıkışı fake/widget testli. Gerçek cihaz/playback/audio-focus/eğitimci kabulü D.
- [x] K — RETRY-01a: tiz/pes ve derece sonuçlarından yalnız yanlış sorularla
  kısa hedefli tekrar. Açık kullanıcı eylemi, aynı öğe/tonik, normal geri
  bildirim; history/mastery/retention/sınav kanıtından ayrı ve `toResult`
  fail-closed. Ritim/ezgi segment hedefleme F09 genişlemesi olarak açık.
- [x] K — RETRY-01b: ritim zaman çizgisindeki ilk görünür hatayı komşu
  referans vuruşlarıyla kısa kesite çevirir; kullanıcı başlatır, özgün tempo ve
  olaylar korunur. Kesit sonucu açıkça puansızdır; history/mastery/next-step'e
  yazılmaz ve domain kaydı reddeder. Ezgi tarafının güvenli diagnostic alt
  paketi RETRY-01c ile eklendi; gerçek hata/öğrenme kanıtı dış kapıda.
- [x] K — RETRY-01c: kısa ezgi diagnostic frekans adaylarıyla referans sırayı
  sembolik karşılaştırır; ilk farklı referans için iki seslik bağlamı puansız
  dinlemeye ön seçer. Kullanıcı açıkça başlatır; otomatik oynatma, skor,
  history, mastery veya hafıza sonucu yoktur. VAD/benchmark/eğitimci kapısı
  geçilmediği için “hata” değil deneysel aday bölümü olarak gösterilir.
- [x] K — RETRY-01d: ezgi sonucu aday hizalamanın her adımını toleransa yakın,
  oktav farkı, farklı perde, eşleşmeyen referans ve eşleşmeyen cevap olarak
  açıklar; hedefli bölüm önerisinin dayanağı görünür. Bunlar doğrulanmış
  nota/hata/hafıza sonucu değildir ve history/mastery/sıralamaya yazılmaz.
  Tam **1124 test** geçti, 2 opt-in tur atlandı; gerçek voice/VAD/cihaz/EDU
  kabulü açık.
- [x] K — F06a/b hata sonrası kavram tekrarı: hatalı tiz/pes, ritim ve
  tonik/derece sonuçlarından ilgili mevcut metin taslağına isteğe bağlı geçiş.
  Otomatik ses yok; okuma history/skor/mastery/sonraki adımı değiştirmez.
  Eğitimci onaylı örnekler ve öğretim pilotu olmadan F06 tamamlanmış değildir.
- [x] K — HOME-01: ana sayfada durağan yükleme iskeleti; tek semantik
  bildirim, dekoratif şekiller erişilebilirlik ağacından hariç. Yükleme/hata
  sırasında eski seri/beceri yolu/öneri gizli; açık retry ile toparlanır.
  İki tema, büyük yazı ve hareket azaltma widget testli; cihaz kabulü değil.
- [x] K — REM-01a: günlük hatırlatma saatini diğer tercihlerden bağımsız
  saklayan v3 migration, izin/schedule/cancel portu ve fail-closed coordinator.
  Native işlem doğrulanmadan yerel başarı yazılmaz; production fallback açıkça
  unavailable. Plugin, izin metni, ayarlar UI'sı ve cihaz testi hâlâ açık.
- [x] K — REM-01b: ayarlarda saat seç/aç/değiştir/kapat kabuğu ve dürüst
  unavailable durumu. İzin yalnız kullanıcı eyleminden sonra; pending/failure
  durumları açık, sahte başarı yok. Production native adapter/cihaz QA açık.
- [x] K — HAPTIC-01: varsayılan açık dokunuş geri bildirimi tercihi, v3→v4
  migration ve mevcut buton/cevap/yol/ritim titreşim çağrılarında ortak kapı.
  Kaydetme öncesi UI yayınlamaz; hata önceki değeri korur. Fiziksel cihazda
  titreşim davranışı D kapısıdır.
- [x] K — REM-01c: native günlük hatırlatma adapter'ı, cihaz saat dilimi,
  açık kullanıcı eyleminde izin, inexact Android alarmı, reboot receiver,
  iOS delegate ve izin reddinde bildirim ayarlarına geçiş. Unit/widget testleri
  ile Android debug ve iOS simulator build geçti.
- [ ] D — Hatırlatma fiziksel cihaz QA: gerçek iOS/Android izin diyaloğu,
  seçilen saatte teslimat, yeniden başlatma/DST/OEM pil kısıtı ve ayarlardan
  geri dönüş. İncelenmiş ürün metni de bu kapıda son kez onaylanır.
- [x] K / [ ] D — UI-01b iOS koyu ve renklendirilmiş (tinted) 1024 px ikon
  varyantları: modern tek-boyut catalog, saydam koyu ve gri tonlu tinted kaynak,
  asset/test/`actool` doğrulaması hazır. Fiziksel iOS görünümü, profesyonel ikon
  tasarım kabulü ve mağaza ekran görüntüleri hâlâ açık.
- [ ] D — Kullanıcı testi (UXR-01: ≥5 öğrenci + 1 eğitimci); "rakiplerden
  daha kullanışlı" iddiası ancak bununla kanıtlanır.
- [ ] D — VoiceOver/TalkBack ile elle erişilebilirlik testi; gerçek iPhone
  ve Android cihazda gezinti (şimdiye kadar yalnız simulator ve otomatik
  kılavuz testleri).

**Ürün ve ölçüm (değişmedi, dış kapı bekliyor)**
- [ ] D — Gerçek tek ses/ezgi sonucu: etiketli izinli kayıtlar (BENCH-01),
  ses etkinliği doğrulaması (VAD-01), cihaz route matrisi (CAL-02).
- [ ] D — Sayaçlı ritim için fiziksel gecikme ölçümü (CAL-03b).
- [ ] D — Eğitimci içerik/ölçüt onayı (EDU-01); 2/3/4 sesli piyano kayıtları.
- [x] K — SHELL-02 mikrofon ret kurtarma: açık retten sonra üç kayıt ekranında
  OS uygulama ayarları eylemi; otomatik prompt yok, hata ve single-flight testli.
  Gerçek iOS/Android kalıcı ret ve ayarlardan dönüş D cihaz kapısıdır.
- [x] K — SHELL-03a başlangıç kontrolü: yeni öğrenci için isteğe bağlı üç
  güvenilir dokunma turu, yerel geçmişten devam, hata/retry ve açıklamalı pratik
  odağı. Ölçülemeyen beceriler bilinmiyor; toplu seviye/ready skoru yok.
- [x] K — SHELL-04f güvenli devam: desteklenen güncel kohorttaki son yerel
  denemeden aynı çalışmanın yeni turuna döner. Yarım soru/player/mikrofon
  restore edilmez; otomatik ses/kayıt yok; stale/future kanıt fail-closed.
- [x] K — SHELL-04g ana ekran ön plan yenilemesi: yalnız gerçek arka
  plan→ön plan dönüşünde yerel kanıt tekrar okunur. `inactive` kesintisi ve
  yinelenen `resumed` görmezden gelinir; beklemede eski öneri/eylem gizlenir.
  Ses/egzersiz otomatik açılmaz; gerçek cihaz lifecycle kabulü açık.
- [x] K — SHELL-04h ortak consumer sınırı: aynı güvenli yenileme Today,
  günlük plan, beceri haritası ve çalışma geçmişinde tek yardımcıyla uygulanır.
  Yalnız yerel read projection yenilenir; yazma, rota açma ve media resume yok.
- [x] K — SHELL-04i dependency replacement: plan, harita ve geçmişe yeni
  repository/hedef/tercih verilince eski projection hemen gizlenir ve yeni
  kaynak yüklenir. Hesap/sync veya otomatik media davranışı eklenmez.
- [x] K — SHELL-04j Today tercih dependency replacement: repository kimliği
  revision'dan bağımsız izlenir; yeni store günlük süre/haftalık hedefi yeniden
  yükler ve eski store'un geç sonucu generation kapısında elenir.
- [x] K — SHELL-04k bekleyen tercih yazımı izolasyonu: store değişimi eski
  haftalık hedef save durumunu görünümden ayırır; geç başarı/hata yeni store
  hedefini, loading veya hata mesajını değiştiremez.
- [x] K — SHELL-04l tercih projection'ı fail-closed: store kimliği değiştiği
  anda önceki store'un günlük süre/hedefi gizlenir; yeni okumalar beklerken
  12 dakika/hedefsiz güvenli varsayılan gösterilir, geç eski okuma elenir.
- [x] K — SHELL-04m tercih okuma hatası matrisi: yeni store'un günlük süre
  okuması başarılı, haftalık hedef okuması hatalı olduğunda alanlar bağımsız
  sonuçlanır; eski hedef geri gelmez, UI nötr yükleme uyarısı verir ve hedefsiz
  kalır. Eski generation hataları yeni görünümde uyarı da yayınlayamaz.
- [x] K — SHELL-04n tercih retry recovery: güncel read failure için açık
  yeniden yükleme eylemi vardır; otomatik retry yoktur. Eylem yalnız bağlı
  store'u yeniden okur, başarıda yeni hedefi gösterir ve uyarıyı kaldırır.
- [x] K — SHELL-04o tercih yükleme/yazma kapısı: yeni store'un günlük süre ve
  hedef okumaları sonuçlanana kadar hedef seçimleri pasiftir ve “yükleniyor”
  görünür; tamamlanınca seçimler tekrar açılır. Bekleyen okuma ile save yarışmaz.
- [x] K — SHELL-04p başlangıç kontrolü consumer sınırı: gerçek foreground
  dönüşünde tek yerel read; inactive/repeated-resume yok. History/goal/catalog
  replacement eski özeti gizler; route/media/mikrofon restore veya write yok.
- [ ] D — SHELL-03b eğitimci onaylı seviye tanımları ve öğrenci kabul testi;
  bunlar olmadan başlangıç kontrolü yerleştirme veya sınav hazır oluşu değildir.
- [ ] Ka — Uygulama kimliği, sunucu/hesap (DATA-01), hata izleme servisi
  (OPS-01), ücretli API (AI-01), mağaza ve ödeme (PAY).

**Süreç**
- [ ] Ka — Otomatik ajan ana dalda commit'siz çalışmaya devam ediyor; büyük
  arayüz değişikliklerinden önce durdurulmalı veya ayrı dalda çalışmalı
  (2026-10-15 birleştirmesinde home_screen ve belge çakışması çıktı).

## Modül envanteri (A–Q) — kanıt durumu

**2026-10-14 15:39 TRT — REL-06b:** Protokol JSON exact fields/types/enums;
integer schema1, both≤256 event preflight, safe format errors/no partial prefix.
10 new tests, 636 suite. Valid round-trip/scorer aynı; REL-06 tüm session/hint/
cohort veya actual audio/etiket/rights/device acceptance değil.

**2026-10-14 10:36 TRT — REL-06a:** Hedef scientific nota/MIDI/frekans/A4
tutarlılığı ExerciseProtocol constructor + JSON reconstruction'da doğrulanır.
İki ondalık metadata rounding payı, öğrenci pitch toleransı değil. 10 yeni
test, 626 full suite. Gerçek sample/audio/tuning/hak/device QA ve REL-06 tüm
session/hint/cohort kabulü hâlâ açık; legacy demo/scorer değiştirilmedi.

**2026-10-14 05:35 TRT — SHELL-04d:** Beceri haritası geçmiş hatasında
“Durum alınamadı” gösterir; notMeasured/boş geçmişe dönüştürmez. Rapor/focus
kapalı, manual retry; draft okuma erişilebilir ve mastery yazmaz. 4 yeni
widget test, 616 full suite. SHELL-04 tüm consumer/resume ve dış kabulü değil.

**2026-10-14 00:13 TRT — SHELL-04c:** Günlük plan ortak loading/error/empty,
manual retry ve korunmuş bütçe. Immediate future failure next-frame gap
giderildi; error UI görünür, fake success plan yok. 3 yeni widget test, 612 full.
Session resume/tüm consumer migration ve gerçek device/pilot kapıları ayrı.

**2026-10-13 21:30 TRT — DATA-03a / LEARN-04a / SHELL-04a:** Ayarlar →
"Verilerini taşı" (ses-siz JSON panoya; strict import, çakışma korunur);
beceri haritasında rapor kartı (sayılar, bilinmeyen ≠ zayıf, tek hedef, yüzde
yok); günlük bütçe cihazda hatırlanır. 22 yeni test, 596 suite.

**2026-10-13 20:45 TRT — LEARN-03c:** Home'da Deneysel "Günlük çalışma
rotası": 5/12/15 dk plan; kalıcılık kontrolü (1/3/7/14 gün kuyruğu) → zayıf
tekrar → yeni; gün içi sabit plan ve tur ilerlemesi; boş süre açıkça yazılır.
19 yeni test, 574 suite. Süreler/aralıklar taslak; eğitimci ve öğrenme pilotu
kapısı açık. Mastery eşikleri değişmedi.

**2026-10-13 19:17 TRT — LEARN-02c:** Sürümlü draft-only JSON codec;
strict fields/types/enums/budgets, graph/phase/held-out ID yeniden doğrulama,
no accepted prefix ve sanitized parser error. 11 yeni test, son full 555.
Automatic file/asset/import UI veya gerçek onay yok. Sonraki LEARN-03 süreli
5/12/15dk günlük plan, taslak süreler/öğretim kapısı ayrı.

**2026-10-13 14:17 TRT — LEARN-02b:** Beceri haritasından iki taslak mikroders
okunuyor; görünür onay/örnek bekleme, beş faz ve algı/üretim. Practice disabled,
audio/mic/history/mastery/completion yok. 6 widget testi, 544 full suite;
okuma pedagojik kazanım değil. Sonraki LEARN-02c versioned strict JSON draft
katalog/import kapısı; EDU-01 gerçek onay ve örnek bankası hâlâ açık.

**2026-10-13 09:15 TRT — LEARN-02a:** Mikroders beş faz ve skill/route/algı-
üretim bağlama sözleşmesi; immutable/bounded, training/control ID leak reddi.
İki yalnız metin taslağı (tiz/pes, puls); boş örnek bankası ve onay/assessment
kapalı. Okuma/mastery bridge yok. 9 yeni test; sonraki LEARN-02b taslak okuma
ekranı/skill-map erişimi. 12 onaylı mikroünite veya öğretim kabulü değil.

**2026-10-13 04:20 TRT — REL-08:** Script-root Resonia guard, read-only
format→analyze→full suite, fail-fast exit, explicit locked --fetch ve --plan.
10 runner/CLI testi, 529 full suite. Hosted CI/docs taslağı etkin değil;
code checks ses/cihaz/pilot kabulü değil. Sıradaki hazır LEARN-02 mikroders
şeması; gerçek içerik için eğitimci onayı açık tutulur.

**2026-10-12 23:20 TRT — CORE-04b2:** Ana menüde Deneysel kısa ezgi kartı;
üç sentetik ton→bekle→söyle→quality→puansız detail ekranı. Girişte izin/kayıt
yok, kaynak/Hz adayları açık; history/mastery/AI/scorer bağı yok. 8 fake widget
testi (320px/1.8×, lifecycle, izin, kalite, a11y) ve 519 suite. CORE-04 gerçek
voice/device/pedagoji, recall ve hata bölüm loop kapıları açık. Sıradaki güvenli
bağımsız paket REL-08 local QA runner/CI taslağı, sonra LEARN-02 mikroders.

**2026-10-12 18:20 TRT — CORE-04b1:** Typed ezgi reference'inden 3–5 sıralı
sentetik ton WAV'ı ve capture+clip player adapter'ı; varsayılan tek C4 fallback
yok. Stop/close hata halinde iki kaynağı da kapatmayı dener; mock source korunur.
8 yeni regresyon, 511 full test. Gerçek piyano/cihaz/eğitimci kanıtı değil;
CORE-04b2 puansız ekran ve home bağlantısı sırada. Skor/başarı kapalı.

**2026-10-12 13:13 TRT — CORE-04a:** Puansız ezgi application koordinatörü;
3–5 nota reference bağlama sözleşmesi, kalibrasyon/kalite kapısı, tamamlanan
player callback sayımı ve diagnostic segment raporu. Native komutlar sıralı;
iptal, geç worker ve pending-start temizliği testli. Ürün adapter/ekranı henüz
yok (CORE-04b); callback sayısı duyma/hafıza kanıtı değil. Başarı/skor kapalı.

**2026-10-12 07:51 TRT — CORE-03b diagnostic segmentleme:** Recording frame
kanıtından hedef bağımsız periodic pitch adayları çıkaran `PitchSegmenter`
eklendi. Sessizlik/clip/unreliable ve kapsanmayan zaman boşluğu üzerinden
birleştirme yok; kısa run/spike indeksleri açıkça discarded evidence'da.
Ham oktav korunur; sınırlar window-center tahmini, gerçek onset veya VAD değil.
Ürün başarı/memory/timing/skor bağlantısı kapalı; CORE-04 oturum/UI ve gerçek
VAD/ezgi benchmark/cihaz kapıları açık. Son doğrulama IMPLEMENTATION_LOG'da.

**2026-10-12 02:47 TRT heartbeat — CORE-03a:** Mevcut beceri grafiği/günlük
plan/aralık geliştirmeleri korundu; sıradaki bağımsız ezgi altyapısı uygulandı.
Önceden segmentlenmiş monofonik olayları exact-order karşılaştıran bounded
`PitchSequenceAligner`: doğru/yanlış pitch/yanlış oktav/eksik/fazla adımları ve
immutable kaynaklı kanıt. Aynı nota sayısı, ters sıra veya tekrarlanan cevap
başarı sayılmaz. Boş/bozuk cevapta sıra kararı null; timing/memory/skor yok.
**480 test (+14), analyze temiz, format 143/0.** Mobil build/gerçek cihaz testi
yapılmadı. PCM segmentleme, VAD/insan benchmark'ı ve ezgi ekranı açık.

Durum sözlüğü: **Planlandı → Geliştiriliyor → Kod-test tamamlandı → Cihazda doğrulandı → Eğitim pilotunda doğrulandı → Yayında.** Bir modül, alt paketlerinden biri kod-test olduğunda değil, kendi kabul kapılarının hepsi geçtiğinde ilerler. Tamamlanma yüzdesi verilmez. İş ID'leri: [IMPLEMENTATION_ROADMAP.md §11](./IMPLEMENTATION_ROADMAP.md#11-modül-envanteri-iş-idleri-2026-10-11).

| Modül | Durum | Kodda olan (kanıt) | Eksik / sonraki ID | Dış kapı |
|---|---|---|---|---|
| A. Kabuk ve başlangıç | Geliştiriliyor | Misafir hedef seçimi, home, ayarlar/yardım/gizlilik/abonelik/hesap bilgi ekranları, yükleniyor/hata/yeniden dene, yerel profil silme, light/dark, 320px/1.8× testleri (SHELL-01); mikrofon reddi sonrası OS ayarları kurtarma (SHELL-02 kod/build); **Flutter erişilebilirlik kılavuz testleri: dokunma hedefi (Android/iOS), etiketli hedef, metin kontrastı — açık/koyu home/onboarding + oturum/ritim/lab/geçmiş (QA-01a)** | Başlangıç değerlendirmesi (SHELL-03), kaldığı yerden devam/offline (SHELL-04) | Fiziksel izin/ayar dönüşü, ekran okuyucu ve kullanıcı testi (UXR-01) |
| B. Ses motoru ve oturum | Geliştiriliyor | Kayıt/çalma lab, bounded WAV, YIN frame, kayıt diagnostics, native isolate, epoch iptal; **noise-floor kalibrasyonu, kalite kapısı, route politikası, latency sözleşmesi (CAL-01)**; **tek ses ürün oturum koordinatörü (SESSION-01)**; **canlı giriş seviyesi göstergesi (UX-03a; eklenti genliği, yalnız görüntü)**; just_audio tekrar oynatma düzeltmesi; **açılışta yetim geçici ses temizliği + ayarlarda hata uyarısı (SESSION-02)** | Gerçek VAD (VAD-01), latency ölçüm prosedürü (CAL-03), worker hard cancel | Fiziksel iOS/Android route matrisi (CAL-02), etiketli insan benchmark'ı (BENCH-01) |
| C. Tek ses | Geliştiriliyor | Scorer v2, oktav kuralı, nötr geçersiz sonuç; mock senaryo ekranı (Simülasyon); **gerçek kayıtlı “dinle ve söyle” oturum ekranı — puansız, doğru/yanlış kapalı** | Gerçek karar (CORE-01) yalnız VAD/benchmark sonrası | BENCH-01, cihaz QA |
| D. Ses aralığı | Planlandı | — | AUD-DEV-06 | BENCH-01; SATB/sağlık iddiası yok |
| E. Aralık / fonksiyonel duyma | Geliştiriliyor | Tiz/pes algı (PERC-01); **hareketli do derece duyma (INT-01a)**; algı ve üretim ayrı | INT-01 içerik+algı/üretim ayrımı | Eğitimci (fixed/movable-do kararı) |
| F. Ritim | Geliştiriliyor | Event alignment + vuruş bazlı hizalama; **dinle→tekrar et taklit modu (CORE-02a): pointer engine timestamp, ilk dokunuş çapası (zamanlaması ölçülmez), sentetik klik referansı, dinleme kotası, zaman çizelgesi, tempo ipucu**; 3 taslak desen | Eşzamanlı/count-in mod CAL-03'e bağlı (CORE-02b); ritim okuma/dikte | Eğitimci desen onayı ve tolerans kalibrasyonu; fiziksel dokunma örnekleme ölçümü |
| G. Ezgi | Geliştiriliyor | Fail-closed placeholder analyzer; CORE-03a symbolic alignment; CORE-03b diagnostic segmentleme; CORE-04a puansız session; CORE-04b1 sentetik reference; CORE-04b2 puansız ekran/home (8 widget testi) | Güvenilir bölüm döngüsü, gerçek segmentleme kabulü ve timing/hafıza/recall protokolü | İzinli ezgi fixture'ları, VAD/benchmark, cihaz ve eğitimci QA |
| H. 2/3/4 piyano | Geliştiriliyor (içerik bekliyor) | Kapalı placeholder katalog/ekran, renderer alternatifi, **CONS-01a–e reviewed loader/playback/composer + CONS-02a/b matcher + CONS-02c capture + CONS-02d quality/worker diagnostic + CONS-02e kalibrasyon + CONS-02f attempt coordinator** | Gerçek kayıt birlikte QA, production player/UI/result copy ve cihaz benchmark'ı | **Kullanıcının piyano kayıtları** + birlikte QA; BENCH/VAD/cihaz |
| I. Dersler / rotalar | Geliştiriliyor | Taslak graph/merdiven/harita (LEARN-01a), rota önerisi (LEARN-03a/b), süreli günlük plan (LEARN-03c), beceri raporu (LEARN-04a); LEARN-02a/b mikroders sözleşmesi + iki metin/reader; LEARN-02c strict draft JSON codec | Reviewed örnek bankası/ders akışı ve IO adapter, EDU-01 içerik/ölçüt onayı | Eğitimci ölçüt/içerik onayı ve öğrenme etkisi pilotu; okuma mastery değildir |
| J. Sonuçlar / gelişim | Geliştiriliyor | Sonuç v2 + katı `fromJson`; **yerel geçmiş (CORE-05): attempt ID tekilleştirme, çakışmada üzerine yazmama, açık kapasite, seri atomik yazma, bozuk dosyayı koruma; geçmiş ekranı (aynı cohort'ta ≥3 geçerli deneme yoksa “bilinmiyor”), tek/toplu silme**; ritim sonuçları `touch` kaynağıyla kaydediliyor | Upload/consent kısmı (DATA-03, backend) | — |
| K. Offline / hesap / backend | Geliştiriliyor | Atomik yerel JSON store + misafir profil + yerel sonuç geçmişi; DATA-03b tek-commit toplu import, attempt-id dedup/conflict ve kapasite raporu (tamamen offline) | Backend ADR (DATA-01), sync/outbox (DATA-02), sunucu consent/upload | Backend hesabı/maliyet onayı |
| L. AI koç | Geliştiriliyor | **Girdi/çıktı sözleşmesi, katı doğrulayıcı, zaman aşımı + yedek, 12 yerel eval (AI-02a); canlı çağrı yok** | AI-01 sunucu gateway, AI-03 gerçek model eval, UI bağlantısı | Ücretli API onayı, gateway |
| M. Plus eğitimci | Geliştiriliyor | HUMAN_REVIEW tasarımı; HUM-01a uzmanlık doğrulama sınırı; HUM-02a yerel draft/önizleme; HUM-03a in-memory hak ledger + HUM-03a2 taslak/hak/triage bağı; HUM-04a atama/yorum + HUM-04a2 qualification bağlı authorization; HUM-05a öğrenci teslim/açıklama/push + HUM-05a2 yetkili teslim bağı; HUM-06a hizmet operasyonları/QA/itiraz + HUM-06a2 yetkili teslim bağı + HUM-06a3 başvuru hedefi + HUM-06a4 vaka/atama sürekliliği + HUM-06a5 kayıt/atama sürekliliği + HUM-06a6 strict snapshot/restore sınırı + HUM-06a7 teslim erişim sürekliliği + HUM-06a8 revision/idempotency kontrollü yerel store + HUM-06a9 yerel geçiş sürekliliği; HUM-07a kapasite/birim maliyet stres kapısı | HUM-01b, HUM-02b, HUM-03b, HUM-04b, HUM-05b, HUM-06b, HUM-07b | Backend kimlik/yetki/audit, gerçek doğrulayıcı/eğitimci kapasitesi ve QA, kayıt/silme, hukuk/fiyat onayı, notification transport, kalıcı transaction/ödeme |
| N. İleri konservatuvar | Planlandı | — | CONS-03–05 | Güncel resmî kaynak, eğitimci rubriği |
| O. Koro | Planlandı | Route politikası: hoparlörde rehberli parti desteklenmez | CHOIR-01–05 | Kulaklıklı cihaz spike, eğitimci |
| P. Abonelik / haklar | Planlandı | Ayarlarda “satın alma yok” bilgisi | PAY-01–03 | Mağaza hesabı, sandbox, canlı ödeme onayı |
| Q. Öğretmen / sosyal | Geliştiriliyor | TEACH-01a izinli exact öğrenci bağı, özel egzersiz görevi, privacy-minimized haftalık aktivite snapshot'ı ve fail-closed gateway; SOC-01a opt-in alias-only exact cohort, minimum 10 ve mock/sentetik/unverified/range dışlama | TEACH-01b authenticated hesap/RBAC/consent audit/panel; SOC-01b auth/yaş kapısı/moderasyon/anti-cheat/backend | Backend + izinli gerçek sınıf/topluluk pilotu; rapor fayda ve ranking güvenliği testi |

## Üç teslim kapsamı

1. **Kapalı beta Core** — A (izin/kalibrasyon dahil), B (oturum + kalite kapısı + en az 1 iOS ve 1 düşük/orta Android cihaz raporu), C (benchmark kapısı geçerse gerçek tek ses; geçmezse kapalı), F (ölçülmüş gecikmeyle tap ritim), G (3–5 nota, segmentleme benchmark'ı geçerse), J yerel geçmiş, I ilk mikroüniteler (eğitimci onaylı). Ödeme, hesap, AI ve bulut yok; ham ses cihazdan çıkmaz. Internal/TestFlight dağıtımı ayrı onay ister.
2. **İlk ücretli yayın** — Core + D, E, günlük rota ve gecikmeli kontrol (I), hesap/sync/silme/export (K), isteğe bağlı sınırlı AI koç (L), Premium abonelik sandbox senaryoları (P), crash/hata izleme ve destek (OPS-01), hukuk/çocuk güvenliği/mağaza metni (LAUNCH-01). Plus, pilot kapıları geçmeden satılmaz.
3. **Genişleme** — H (kayıtlar gelince; sequence motoru hazırsa daha erken), M Plus, N ileri konservatuvar, O koro, Q öğretmen/sosyal.

## Kritik yol ve bağımlılıklar

```mermaid
flowchart LR
  REL[REL-01–05 ✓ kod] --> LAB[AUD-DEV-02/03/04 ✓ kod]
  LAB --> CAL[CAL-01 ✓ kod]
  CAL --> SES[SESSION-01 oturum]
  CAL --> CAL2[CAL-02 cihaz route matrisi]
  BENCH[BENCH-01 etiketli insan kaydı] --> VAD[VAD-01 ses etkinliği / çekimserlik]
  SES --> CORE1[CORE-01 gerçek tek ses]
  CAL2 --> CORE1
  VAD --> CORE1
  CAL --> CAL3[CAL-03 gecikme ölçümü] --> CORE2[CORE-02 tap ritim]
  CORE1 --> CORE3[CORE-03 segmentleme] --> CORE4[CORE-04 kısa ezgi]
  CORE3 --> H[H: 2/3/4 piyano]
  PIANO[Kullanıcı piyano kayıtları] --> H
  SHELL[SHELL-01 ✓ kod] --> UX[UX-01/03 + UXR-01 kullanıcı testi]
  CORE1 --> HIST[CORE-05 yerel geçmiş]
  CORE2 --> HIST
  HIST --> LEARN[LEARN-01–03 + EDU-01 eğitimci onayı]
  LEARN --> BETA((Kapalı beta Core))
  UX --> BETA
  BETA --> DATA[DATA-01–03 backend/consent] --> AI[AI-01–03]
  DATA --> PAY[PAY-01–03 sandbox] --> PAID((İlk ücretli yayın))
  AI --> PAID
  OPS[OPS-01 + LAUNCH-01] --> PAID
```

Kritik yoldaki insan/dış kapılar: etiketli izinli kayıtlar (BENCH-01), fiziksel cihazlar (CAL-02), eğitimci içerik onayı (EDU-01), kullanıcı testleri (UXR-01), piyano kayıtları (H), backend/AI/mağaza hesapları ve hukuk incelemesi. Kod işleri bu kapıları geçmiş saymaz.

## 30 / 60 / 90 günlük kapasiteye bağlı plan

Tek geliştirici + kullanıcı koordinasyonu varsayımıyla öneridir; tarih garantisi değildir, dış kapılar gecikirse kayar.

| Pencere | Kod (onay gerektirmeyen) | Kullanıcı/dış girdi gerektiren | Çıkış kanıtı |
|---|---|---|---|
| 0–30 gün | SESSION-01/02, CAL-03 prosedür kodu, CORE-02 tap ekranı, CORE-05 yerel geçmiş, SHELL-02/04 | 2 fiziksel cihazda CAL-02 protokolü; BENCH-01 için izinli 100+ kayıt planı ve ilk etiketler; UXR-01 5 kişilik ilk değer testi | Cihaz raporu, ilk etiketli set, kullanıcı testi notları |
| 31–60 gün | VAD-01 (development seti), CORE-01 kapılı bağlantı, CORE-03 segmentleme spike, EDU-01 içerik şeması | Holdout benchmark ölçümü; eğitimci ilk 12 mikroünite onayı; internal build dağıtım onayı | Holdout raporu (yanlış başarı/çekimserlik), onaylı içerik, kapalı beta adayı |
| 61–90 gün | LEARN-01–03, DATA-01 ADR + adapter'lar, AI-03 eval seti (canlı çağrısız), PAY-02 sandbox entegrasyon kodu | Kapalı beta kullanıcıları; backend/AI/mağaza hesabı ve maliyet onayları; hukuk incelemesi | Beta öğrenme/geri dönüş ölçümü, ücretli yayın kapı listesi |

## Kuzey yıldızı

Resonia, konservatuvar ve müzik sınavlarına hazırlanan öğrencinin her gün kısa bir çalışma yapmasını, hatasını anlamasını ve bir sonraki doğru egzersize yönlendirilmesini sağlamalıdır.

**Ana vaat:** “Her gün 10 dakika: duy, hatırla, tekrar et, sınava hazırlan.”

## Mevcut gerçeklik

- Ayrıntılı iş/sprint/yayın planı: [IMPLEMENTATION_ROADMAP.md](./IMPLEMENTATION_ROADMAP.md). Uygulanmış paket ve doğrulama: [IMPLEMENTATION_LOG.md](./IMPLEMENTATION_LOG.md).
- 2026-10-11 geliştirme başlangıcı: ScoreMetric/sonuç v2, valid-invalid, metrik örnek sayıları ve zorluk/mod/sürüm cohort; ritim event alignment; ezgi placeholder'ın sahte skoru kapatıldı. 58 test geçti; analyze temiz, format kontrolü değişiklik bulmadı. Gerçek ses/pedagoji kapısı geçilmedi.
- Agora Voice içinde çalışan tek sesli ses aralığı testi referans prototip olarak incelendi.
- Referans projede yukarı/aşağı nota taraması, mikrofon kontrolü, pitch analizi, ses kayıtları ve skor tablosu bulunuyor.
- Resonia'da domain/mock tek ses ekranı ve yerel kayıt→native DSP diagnostic laboratuvarı var; VAD/gerçek başarı ve fiziksel mikrofon doğrulaması bekliyor.
- Ses ölçümü deterministik ses işleme ile yapılacak; AI ölçümün yerine geçmeyecek.
- `gpt-4o-mini`, ölçüm sonuçlarını açıklayan ve egzersiz seçen metin tabanlı koç olarak kullanılacak.

## Fazlar

### 2026-10-11 eğitim ve Plus kapsam güncellemesi

[Derin inceleme](./PRODUCT_AUDIT.md) kodda olan/plandaki özellikleri ayırır. [Öğrenme modeli](./LEARNING_MODEL.md) ortak temel ve konservatuvar/koro rotalarını; [gerçek eğitimci hizmeti](./HUMAN_REVIEW.md) Plus kapsamını tanımlar. Tercih edilen tasarım Aurora marka deneyimi + Konservatuvar açıklayıcı sonuç yaklaşımıdır; kullanıcı testi bekleniyor.

- **Faz 1–2 P0:** AUD-01–07/F26: ölçülmeyen timing/memory 100, melody count=order, extra tap=100 ve koşulsuz progress ortalaması kapatılmadan gerçek eğitim değerlendirmesi yok. Nullable/status + sequence/rhythm/tuning sözleşmeleri.
- **Faz 2:** F22 mikroders/algı-üretim ayrımı/ipucusuz yeni soru; core sadece test bankası olarak çıkmaz.
- **Faz 3:** Mastery ve gecikmeli kontrol; 3 eğitimci/20 başvuruluk F21 pilotu; F23 kulaklıklı parti bağımsızlığı teknik spike. Tam sınıf paneli bu pilotun önkoşulu değil.
- **Faz 4:** Ayrı çıkış kapılarıyla ileri konservatuvar ve koro rotaları, kurum/yıl eşlemesi, Plus'ın gerçek insan teslimi. Kota/fiyat/teslim kapasite pilotundan sonra.
- **Faz 5:** Sınıf/ödev platformu ve isteğe bağlı lig. Makam/usul, enstrüman pedagojisi ve büyük repertuvar ayrı kapsam olarak kalır.

**Yeni doğrulama:** 2026-10-11'de 26 test tekrar geçti; static analysis sorun bulmadı. Bunlar mock/domain/widget testleridir; gerçek ses veya pedagojik etkililik doğrulaması değildir.

### 2026-10-10 kapsam güncellemesi

10 ilgili rakibin resmî ürün özellikleri incelendi: [araştırma](./COMPETITOR_RESEARCH.md). Eksik özellikler [F01–F20 backlog'una](./FEATURE_BACKLOG.md), beş etkileşimli tasarım [tasarım çalışmasına](./DESIGN_STUDIES.md) kaydedildi. Bunlar uygulamaya eklenmiş canlı özellikler değil; önceliklendirilmiş ürün planı ve tasarım prototipleridir.

- **Faz 1:** AUDIO-01/02/03, doğru oktav, invalid measurement, gerçek pitch/enerji görseli. 3/4 sesli sıralı cevap için erken teknik spike; canlı motor kapısı önce.
- **Faz 2:** teori mikrodersi, hata döngüsü/tempo, offline sonuç kuyruğu, beceriden ilgili egzersize geçiş (F06/F09/F14/F05).
- **Faz 3:** başlangıç/ileri düzey ve adaptif tekrar; AI yalnız ölçülen veriyi açıklar (F02/F12).
- **Faz 4:** 2/3/4 sesi birlikte duyup sırayla söyleme, akor çevrimi, fonksiyonel duyma/solfej, deşifre/dikte, kişisel preset, süreli deneme, abonelik (F07/F08/F10/F11/F13/F16).
- **Faz 5:** sınıf programı, normalize opt-in lig, öğretmen grup lisansı (F15/F17). Enstrüman bankası/MIDI/repertuvar/nefes ölçümü daha sonra ve lisans/benchmark şartıyla.

Eşzamanlı mikrofondan çoklu pitch ayırma ayrı AR-GE'dir; mevcut monofonik motoru üç kez çalıştırmak değildir. İlk 3/4 sesli ürünün önkoşulu değil. [Motor planı](./AUDIO_ENGINE_PLAN.md).

Faz süreleri tam zamanlı tek geliştirici ve dar kapsam için eski kaba tahminlerdir; yeni özelliklerin tamamı bu sürelere otomatik sığmaz. Benchmark ve pilot sonrası yeniden tahmin yapılmalı.

### Faz 0 — Keşif ve ölçüm temeli

**Süre:** 1–2 hafta

**Amaç:** Yanlış ürünü hızlıca inşa etmemek.

- 10–15 öğrenci ve 3–5 müzik öğretmeniyle görüş.
- Gerçek sınav egzersizlerini ve kullanılan terminolojiyi listele.
- En az 100 etiketli tek ses kaydı topla: doğru nota, yanlış nota, oktav hatası, gürültü, kararsız ses.
- Pitch motoru için yanlış pozitif/negatif benchmark seti oluştur.
- MVP’de hangi egzersizlerin olacağını kesinleştir.

**Çıkış kriteri:** Kullanıcı problemi, MVP kapsamı ve ölçüm başarı hedefleri yazılı hale gelmiş olmalı.

### Faz 1 — Teknik spike

**Süre:** 1–2 hafta

- Flutter ses yakalama prototipi.
- Canlı RMS ve pitch göstergesi.
- Pitch analizini UI thread’inden ayırma.
- Doğru oktavı yanlış oktavdan ayıran testler.
- Ritim için tap timestamp toplama prototipi.
- Offline modda temel analiz.

**Çıkış kriteri:** Aynı kayıt, desteklenen cihazlarda tutarlı sonuç vermeli; algoritma testleri çalışmalı.

### Faz 2 — MVP: Resonia Core

**Süre:** 6–8 hafta

Kullanıcıya görünen ilk ürün:

- Misafir başlangıç testi.
- Mikrofon kalibrasyonu.
- Tek ses dinle-söyle.
- Basit interval egzersizi.
- Ritim dinle-tıkla.
- 3–5 notalık ezgi tekrarı.
- Egzersiz sonunda açıklanabilir geri bildirim.
- Mikroders, algı/üretim ayrımı, destekten ipucusuz yeni soruya geçiş.
- Günlük mini çalışma.
- Temel ilerleme geçmişi.

**MVP dışı:** Sosyal ağ, genel chatbot, büyük şarkı kütüphanesi, öğretmen paneli, herkese açık leaderboard.

**Çıkış kriteri:** Yeni kullanıcı 3 dakika içinde ilk egzersizi tamamlayabilmeli ve neden hata yaptığını anlayabilmeli.

### Faz 3 — Adaptif öğrenme ve Resonia Coach

**Süre:** 4–6 hafta

- `gpt-4o-mini` ile egzersiz sonu koç mesajı.
- Hata türüne göre sonraki egzersiz seçimi.
- Günlük ve haftalık çalışma planı.
- Pitch, ritim, ezgi ve ses aralığı ayrı gelişim skorları.
- Tekrarlanan hatalara göre zorluk ayarı.
- AI cevaplarının JSON schema ile doğrulanması.
- Beceri önkoşulları, zorluk/mod/içerik sürümü, gecikmeli kontrol ve geçerli örnek bazlı mastery.
- Plus gerçek eğitimci pilotu: kayıt + seçili gelişim özeti → eğitimcinin yazılı yorumu → takip ödevi.
- Koro parti bağımsızlığı için kulaklıklı tek-vokal ölçüm spike'ı.

**Çıkış kriteri:** AI önerisi aynı girdide tutarlı, güvenli ve UI tarafından işlenebilir olmalı.

### Faz 4 — Konservatuvar modu ve abonelik

**Süre:** 4–6 hafta

- 2, 3 ve 4 sesli sınavlar.
- Ritim tekrarı ve tempo analizi.
- 7–10 notalık ezgi hafızası.
- Konservatuvar sınav simülasyonu.
- Premium içerik ve abonelik.
- Kişisel raporların dışa aktarımı.
- Ham ses kayıtları için açık rıza, silme ve dışa aktarma.
- Koro alt rotası: rehberi azalt/diğer partilerle söyle, giriş-bitiş ve kısa repertuvar aktarımı.
- Okul/bölüm/yıl gereksinimlerini kaynağa bağlama; çalgı/şan dış kapsamını gösterme.
- Plus: gerçek eğitimci kapasitesi, güvenli kayıt/hak ledger ve teslim/iade kapıları geçildiyse ücretli hizmet.

**Çıkış kriteri:** Kullanıcı doğrulanmış şablonla ipucusuz deneme tamamlayabilmeli; koro rotasında rehbersiz parti çalışması ayrı doğrulanmalı. Plus satılıyorsa gerçek eğitimci teslimi ve gizlilik/hak kapıları geçilmiş olmalı. Tam sınav/prova yerine geçme iddiası yok.

### Faz 5 — Öğretmen ürünü ve kontrollü sosyal sistem

**Süre:** 8–12 hafta

- Öğretmen paneli.
- Sınıf ve öğrenci grupları.
- Ödev gönderme.
- Özel sınav oluşturucu.
- Anonim ve zorluk-normalize ligler.
- Gelişim yüzdesi bazlı ödüller.

**Çıkış kriteri:** En az bir öğretmen gerçek sınıfıyla ürünü kullanmalı ve haftalık raporu faydalı bulmalı.

## Öncelik sırası

1. Oktav doğruluğu ve pitch güvenilirliği.
2. Tek ses deneyimi.
3. Ritim ve kısa ezgi tekrarı.
4. Açıklanabilir geri bildirim.
5. Adaptif çalışma planı.
6. Gerçek eğitimci hizmet pilotu ve koro parti bağımsızlığı spike'ı.
7. 2/3/4 sesli sınavlar, solfej/deşifre ve rota içerikleri.
8. Kapıları geçilmiş Premium/Plus aboneliği.
9. Tam öğretmen/sınıf paneli.
10. Leaderboard ve sosyal özellikler.

## Yapılan iş (2026-08-16)

Faz 0/1 kapsamında kod tabanı ilk kez oluşturuldu (`agoravoiceweb`'e dokunulmadı, AI hiçbir yere bağlanmadı):

- **Flutter iskeleti:** `flutter create` ile proje kuruldu (`pubspec.yaml`, `lib/main.dart`, `android/`, `ios/`).
- **Klasör yapısı** (`ARCHITECTURE.md` katmanlarını yansıtır):
  - `lib/app/` — app shell (`resonia_app.dart`).
  - `lib/domain/models/` — `User`, `Exercise`, `ExerciseAttempt`, `ExerciseResult`, `SkillProgress`.
  - `lib/domain/audio/` — `PitchAnalyzer`, `RhythmAnalyzer`, `MelodyAnalyzer` arayüzleri ve sonuç tipleri.
  - `lib/domain/scoring/` — `PitchExerciseScorer`: `PitchAnalysisResult`'ı `ExerciseResult` sözleşmesine çevirir (ADR-006 dahil: yanlış oktav asla başarı sayılmaz).
  - `lib/infrastructure/audio/mock/` — `MockPitchAnalyzer` (senaryo seçilebilir: doğru, yanlış nota, yanlış oktav aşağı/yukarı, kararsız, gürültü, sessizlik), `MockRhythmAnalyzer` (gerçek onset eşleştirme mantığı, DSP gerektirmiyor), `MockMelodyAnalyzer` (placeholder).
  - `lib/features/single_tone_exercise/` — ilk egzersiz ekranı.
- **İlk egzersiz ekranı:** Tek ses (C4) dinle-söyle ekranı. Gerçek mikrofon henüz yok; senaryo butonlarıyla mock pitch motoru tetiklenip başarı, yanlış nota, yanlış oktav (aşağı/yukarı), kararsız ses, gürültü ve sessizlik durumları gösteriliyor. Hata metinleri `AI_COACH.md` § Fallback'teki kural tabanlı, AI'siz metinlerle birebir aynı.
- **Testler:** `test/domain/...`, `test/infrastructure/audio/mock/...`, `test/widget_test.dart` — 26 test, hepsi geçiyor (`flutter test`). `flutter analyze` temiz.
- **Dokunulmadı / bağlanmadı:** `agoravoiceweb` projesi; AI Coach canlı sisteme bağlanmadı; pitch/ritim skorları hâlâ tamamen deterministik kodla hesaplanıyor (AI'ye hesaplatılmadı).

## Bir sonraki oturum

**Başka modele devir:** Önce [MODEL_HANDOFF.md](./MODEL_HANDOFF.md) ve [AGENTS.md](./AGENTS.md) oku; kod/akış haritası, gerçek doğrulama sınırları, önerilen ama kaydedilmemiş piyano listesi ve en yakın diagnostic integration dilimi burada özetlenir. Bu teslim kullanıcı isteğiyle ilk yerel commit olarak kaydediliyor; push/yayın yok.

**Yeni kullanıcı yönü (geçerli):** Hazır 2/3/4 sesli piyano kayıtları klasörlerden çalınacak; kayıtlar gelince birlikte incelenecek. O zamana kadar placeholder kapalı. Live multipitch yok. [PIANO_REFERENCES.md](./PIANO_REFERENCES.md).

**Bu oturumda tamamlanan kod paketleri:** CAL-01 (noise-floor kalibrasyonu, kayıt kalite kapısı, route politikası, latency sözleşmesi, laboratuvara bağlantı) ve SHELL-01 (Aurora token'ları, misafir hedef seçimi, home, ayarlar/yardım/gizlilik/abonelik/hesap, yerel profil). Ayrıntı: [IMPLEMENTATION_LOG.md](./IMPLEMENTATION_LOG.md).

**Güncel devir:** DATA-03c pano belgesinde günlük süre ve haftalık hedefi taşır;
hatırlatma/titreşim cihazda kalır, v1 okunur ve cross-store kısmi hata açık
raporlanır. Bunu hesap/bulut senkronu veya gerçek iki cihaz kabulü diye sunma.
DATA-03e bekleyen pano işlemini history/profile/preference kaynağına bağlar;
dependency replacement eski export/import sonucunu yeni ekrana sızdırmaz.
SHELL-04i/h stale yerel projection sınırlarını korur; medya otomatik başlamaz.
DATA-03b pano içe aktarmasını tek atomik yerel batch yazımına taşıdı; bunu
hesap, bulut senkronu veya iki cihaz teslimatı diye sunma. Backend
ADR/outbox hâlâ açık. SHELL-04p başlangıç kontrolünü ortak foreground ve
dependency-replacement sınırına aldı; bunu fiziksel lifecycle/offline kabulü
veya yarım oturum restore'u sayma. RETRY-01c ezgi frekans adaylarından yalnız puansız ve açıkça
deneysel bölüm dinleme önerisi üretir; bunu hata, nota doğruluğu veya hafıza
kanıtı sayma. SHELL-03a başlangıç kontrolünü yalnız mevcut güvenilir
dokunma turlarıyla bağladı; toplu seviye/ready skoru yok. SHELL-03b eğitimci
seviye tanımı ve öğrenci kabulüne bağlıdır. SHELL-04/F14'ün kalan kabulü artık
fiziksel offline/lifecycle/process-death matrisi ve gerçek cihaz kanıtıdır. Fiziksel
iOS/Android mikrofon izin/ayar dönüşü ve bildirim teslimatı D kapılarıdır.
CAL-03b fiziksel referans saat/pipeline
ölçüm adapter'ı ve protokolünü gerektirir. Count-in yalnız doğru pipeline'ın
bağımsız cihaz ölçümüyle açılır; tap yanlılığı veya loopback toplamını dokunma
düzeltmesi yapma. VAD/benchmark olmadan simülasyon başarı ekranını gerçek motora
bağlama; eşikleri sonuca bakarak değiştirme. Mağaza/ödeme/upload/ücretli API/
push ayrı yetki ister.

- [x] Öncelikli tasarım yönünü kaydet: Aurora + Konservatuvar. Nihai doğrulama değil.
- [ ] Öğrenci ve eğitimciyle hibrit tasarımın sonuç anlama/sonraki eylem testini yap.
- [x] REL-01/02: measurement status ve metrik durumları; tek seste timing/memory 100 kaldırıldı, invalid puanlanmıyor.
- [x] REL-03/04: metrik bazlı gelişim/cohort ve ritim extra/latency/monoton alignment.
- [x] REL-05: ezgi placeholder'da yanlış sıra/hafıza başarısı üretimini kapat; gerçek analiz yok.
- [ ] REL-06/07: tam exercise sequence/tuning/hint sözleşmesi ve provenance/fixture; gerçek melody alignment CORE-03'te.
- [x] REL-06/07 alt paketi: protokol JSON round-trip, mode/skill politikaları, immutable sonuç evidence, mock pitch provenance ve kaynak/analyzer cohort.
- [x] REL-06e alt paketi: oturumun gözlediği tekrar/ipucu/transpozisyon/eşlik
  kanıtı; ritim persistence bağlantısı ve bağımsız mastery için fail-closed
  doğrulama. Diğer session bağları, protocol fingerprint ve dış QA açık.
- [x] REL-06f alt paketi: tüm ExerciseProtocol JSON'unu sürümlü SHA-256 kimliğe
  bağla; ritim sonucu ve bütün öğrenme tüketicilerinde exact-match/fail-closed
  cohort. Eski kimliksiz ritim geçmişi saklanır ama mastery üretmez.
- [x] REL-07e alt paketi: attempt ve session kimliklerini yerel geçmişte tekil
  tut; exact tekrar duplicate, değişmiş aynı-session kanıtı conflict, bozuk
  persist edilmiş kimlikler fail-closed. Sessiz overwrite/migration yok.
- [x] AUD-DEV-01 alt paketi: PCM16 WAV ve sentetik tone testleri; fixture metadata/holdout sızıntı kontrolleri. Gerçek kayıt seti bekliyor.
- [x] AUD-DEV-01 loader alt paketi: metadata/manifest JSON, disk varlığı/hash/header/Hz/count/bütçe ve symlink/path testleri. Gerçek etiketli kayıt seti bekliyor.
- [x] AUD-DEV-02 kod alt paketi: açık kullanıcı eylemiyle yerel kayıt/çalma laboratuvarı ve fake-testli iptal/lifecycle coordinator. Fiziksel cihaz/Android QA bekliyor.
- [x] AUD-DEV-03 frame alt paketi: hedef bağımsız deneysel DSP, bounds/abstention, sentetik nota/oktav ve WAV→frame regresyonları. Tam kayıt analizi, VAD/benchmark/isolate ve cihaz kapısı açık.
- [x] AUD-DEV-03 kayıt/worker alt paketi: bounded overlapping/end-anchor frame diagnostics, tüm denominator'lar, explicit source/version, log dispersion ve native isolate testleri. Lab bağlantısı/hard cancel, VAD ve gerçek benchmark/cihaz kapısı açık.
- [x] AUD-DEV-04 diagnostic bağlantı alt paketi: owned file bütçesi/header, explicit PCM kaynak, isteğe bağlı worker, stale load/result/error ve lifecycle testleri. Yerel laboratuvar native worker'ında hard cancel kod-testli; diğer oturumlar, VAD ve cihaz kabulü açık.
- [x] CAL-01 (AUD-DEV-05 kod alt paketi): noise-floor kalibrasyonu, kalite kapısı, route politikası, latency sözleşmesi ve lab bağlantısı. Cihaz eşik doğrulaması (CAL-02) açık.
- [x] SESSION-01: tek ses ürün oturum koordinatörü + ekran; puansız, hoparlörde referans bitmeden kayıt yok, cevap analizden önce silinir. Cihaz QA açık.
- [x] INT-01a: hareketli do derece duyma (tonik bağlamı, ton değişimi, karışma analizi). Aralık söyleme (üretim), harmonik/inen aralıklar ve eğitimci onayı açık.
- [x] LEARN-03b: rota genelinde (algı + ritim) tek günlük öneri; algıda tek dinlemeli kalıcılık kontrolü.
- [x] PERC-01: tiz/pes algı çalışması (dokunma cevaplı, şans düzeyi gösterilir); beceri grafiğine bağlı. Eğitimci içerik onayı ve simülatör/cihaz denemesi açık.
- [x] LEARN-01a: taslak beceri grafiği, kanıta dayalı durum merdiveni, beceri haritası ekranı. Eğitimci onayı, mikroders içeriği (LEARN-02) açık.
- [x] QA-01a: erişilebilirlik kılavuz testleri (dokunma hedefi/etiket/kontrast). Ekran okuyucu ile manuel test açık.
- [x] UX-03a: kayıt/kalibrasyon sırasında canlı giriş seviyesi (yalnız görüntü). Cihazda dBFS doğrulaması açık.
- [x] LEARN-03a: kural tabanlı tek sonraki adım (tekrar → yeni desen → ertesi gün kalıcılık kontrolü). Eşikler taslak; eğitimci onayı ve öğrenme pilotu açık.
- [x] CORE-05: yerel sonuç geçmişi + geçmiş ekranı; aynı attempt iki kez sayılmaz.
- [x] SESSION-02: açılışta yetim geçici ses dizini temizliği; hata ayarlarda görünür.
- [x] CORE-02a: ritim taklit modu (ilk dokunuş çapası, vuruş zaman çizelgesi). Eğitimci desen onayı ve cihaz dokunma ölçümü açık; count-in modu CAL-03'e bağlı.
- [x] SHELL-01: Aurora token'ları, misafir hedef seçimi, home, ayarlar/yardım/gizlilik/abonelik/hesap, yerel profil. Kullanıcı testi (UXR-01) açık.
- [x] AUDIO-01: fixture manifest/hash/header kapısından pitch frame'e kısa buffer ve oktav sözleşmesi; kısa veri Hz uydurmaz, ham oktav korunur. Sentetik kod testi; gerçek insan/cihaz benchmark'ı BENCH-01/CAL-02'de açık.
- [ ] AUDIO-02: gerçek mikrofon + frame pipeline; ölçülmeyen timing/memory değerlerini sonuçta gösterme.
- [x] K / [ ] D — AUDIO-03a: analiz sonrası diagnostic evidence → `VisualFeedbackFrame` → Aurora CustomPainter; signed cents/kaynak/null güven açık, reduced-motion testli. Canlı worker kodu AUDIO-03c'de; cihaz performansı CAL-02'de açık.
- [x] K / [ ] D — AUDIO-03b: canlı recorder dBFS → provenance'lı kalibrasyon/cevap enerji frame'i; pitch ekseni/sent/güven/skor yok, invalid event abstain. Cihaz FPS/akustik kabul AUDIO-03c/CAL-02 bekliyor.
- [x] K / [ ] D — AUDIO-03c kod alt kapısı: 48 kHz recorder PCM → bounded canlı gösterge tracker'ı; YIN kalıcı isolate'ta, bir aktif + en yeni frame coalescing, epoch/reset/close testli. Skor/VAD yok; fiziksel cihaz performansı ve akustik kabul açık.
- [ ] AUDIO-04: 3/4 referans playback + sıralı nota segment/alignment spike; **CONS-02a reviewed-target diagnostic matcher kod-testli**, gerçek fixture/insan sesi/cihaz değerlendirmesi açık.
- [x] AUDIO-04 piyano hazırlama alt paketi: 2/3/4 bilinen MIDI hedefi/protokol + single-clock WAV mix, headroom/key/rate/tuning/runtime testleri. Bank/player/capture ve gerçek sequence benchmark açık.
- [x] K / [ ] D — AUDIO-04a: reviewed referans + attempt coordinator için puansız 2/3/4 deneme UI'sı; calibration/listen/sequential response/quality/matcher sonucu ve recall hedef gizleme testli. Placeholder route, gerçek kayıt/insan/cihaz/eğitimci kabulü bekliyor.
- [x] K / [ ] D — AUDIO-04b: reviewed WAV → player/backend/worker/session/coordinator mobil composition; autoplay/permission yok, fail-closed kaynak temizliği testli. Kullanıcı rotası gerçek kayıt QA ve cihaz/insan/eğitimci kapılarını bekliyor.
- [x] K / [ ] D — AUDIO-04c: fixed manifest + 2/3/4 coverage + tüm WAV'lar için atomik reviewed bank loader; symlink/UTF-8/schema/partial failure kapıları testli. Dosya bütünlüğü müzikal/hak/eğitim/cihaz kabulü değildir; route kapalı.
- [ ] F22: ilk 12 mikroünitenin öğrenme amaçları ve örnek/kontrol seti için eğitimci onayı.
- [ ] F21: eğitimci uzmanlık/QA rubriği, hak/kota/kapasite politikası, kayıt paylaşma-gizlilik akışı ve küçük pilot planı.
- [ ] F23: başka partiler çalarken kulaklıklı vokal kayıt ölçümü; referans sızıntısı fixture'ı.

Önceki eksik temel işler de devam eder:

- [ ] Gerçek mikrofon yakalama (Flutter ses yakalama prototipi) — `PitchAnalyzer` arayüzünü değiştirmeden `MockPitchAnalyzer`'ın yerini alacak gerçek bir implementasyon.
- [x] K / [ ] D — Canlı enerji ve pitch göstergesi mevcut; YIN UI isolate'ından ayrıldı, PCM enerji hesabı recorder callback'inde kalıyor. Fiziksel cihaz FPS/CPU/gecikme ve akustik kabul açık.
- [ ] Pitch fixture kayıtlarıyla regression test seti (Faz 0'daki 100+ etiketli kayıt toplandıktan sonra).
- [ ] `DECISIONS.md` içindeki ilk kararları onayla.
- [ ] Faz 0 görüşme sorularını yaz, 10–15 öğrenci/3–5 öğretmenle görüş.
- [x] İlk tek ses benchmark formatı: mono PCM16 WAV ve metadata kapısı. Gerçek benchmark seti henüz yok.
- [ ] Ritim için gerçek tap timestamp toplama prototipi (ekran + mikrofon/dokunma girişi).
- [ ] Ham sesin hangi durumda saklanacağını kesinleştir (rıza akışı `ExerciseAttempt.rawAudioStorageRef` alanına bağlanacak).

## Açık sorular

- İlk yayın odağı konservatuvar işitsel hazırlığı; koro ayrı rota olarak planlandı. Hangi okul/bölüm ve ilk koro düzeyi pilotu daraltacak?
- İlk dil yalnızca Türkçe mi olacak?
- İlk MVP’de sesli kullanıcı kaydı zorunlu mu, misafir modunda mı başlanacak?
- Öğretmenlerin içerik oluşturması ne zaman gerekli?
- Abonelikte hangi içerik gerçekten ödeme isteği oluşturuyor?
- Plus hak/fiyat/teslim kapasitesi, eğitimci ücreti ve kayıt saklama süreleri nasıl doğrulanacak?

## Yarım kalırsa devam notu

Kod yazmaya başlamadan önce `PRODUCT_SPEC.md`, `ARCHITECTURE.md` ve `DECISIONS.md` birlikte okunmalı. Yeni kapsam için `FEATURE_BACKLOG.md`, `AUDIO_ENGINE_PLAN.md`, `DESIGN_STUDIES.md`, `PRODUCT_AUDIT.md`, `LEARNING_MODEL.md` ve `HUMAN_REVIEW.md` de okunmalı. Ölçüm benchmark’ı yoksa AI ve leaderboard geliştirmesine geçilmemeli. Beş önizleme simülasyondur; gerçek mikrofon/abonelik/eğitimci servisi eklenmiş sayılmaz. İlk uygulama paketi skor/ölçüm sözleşmesi + gerçek tek ses pipeline; bütün ileri kapsam bir sprint değildir.

## Değişiklik günlüğü

| Tarih | Değişiklik |
|---|---|
| 2026-08-15 | İlk roadmap, mimari, ürün, AI ve karar dokümanları oluşturuldu. |
| 2026-08-16 | Flutter proje iskeleti, domain modelleri (`User`, `Exercise`, `ExerciseAttempt`, `ExerciseResult`, `SkillProgress`), pitch/ritim/ezgi analiz arayüzleri, mock pitch/ritim/ezgi motorları, `PitchExerciseScorer`, ilk tek ses egzersizi ekranı ve 26 unit/widget testi eklendi. |
| 2026-10-10 | 10 rakibin resmî kaynakları; F01–F20 özellik backlog'u; beş uçtan uca etkileşimli tasarım; 3/4 sesli sıralı cevap/multipitch ayrımı ve ses-görsel sözleşmesi. Flutter kaynakları değiştirilmedi; bu oturumda eski 26 test yeniden çalıştırılmadı. |
| 2026-10-11 | Kod/eğitim yeterliliği incelemesi; 26 test ve temiz analiz yeniden doğrulandı. Aurora + Konservatuvar öncelikli yön; öğrenme modeli/iki rota, Plus gerçek eğitimci servisi, F21–F26 ve ADR-013–016 dokümante edildi. Flutter ve Agora kaynakları değiştirilmedi; canlı servis/ödeme/AI bağlanmadı. |
| 2026-10-11 — geliştirme başlangıcı | Kullanıcı uygulama başlangıcını istedi. Ayrıntılı roadmap; REL-01–05 kaynak/test değişiklikleri ve dar ekran/büyük yazı kontrolü. 58 test geçti; önceki yalnız doküman oturumundan farklı olarak Resonia kaynakları değiştirildi. Agora, gerçek mikrofon, AI, ödeme ve dış servisler değişmedi. |
| 2026-10-11 — modül envanteri | A–Q modül envanteri, üç teslim kapsamı, kritik yol ve 30/60/90 planı. CAL-01 kalibrasyon/kalite kapısı ve SHELL-01 misafir kabuğu kod-test; 299 test, analyze/format temiz, iOS simulator build. Cihaz/pilot/yayın doğrulaması yok. |
| 2026-10-11 — oturum + ritim | SESSION-01 tek ses oturumu (puansız) ve CORE-02a ritim taklit modu; just_audio tekrar oynatma düzeltmesi. 338 test, analyze/format temiz, iOS simulator build ve elle simülatör gezintisi. Cihaz/pilot doğrulaması yok. |
| 2026-10-11 — geçmiş | CORE-05 yerel sonuç geçmişi (katı JSON, tekilleştirme/çakışma/kapasite, bozuk dosya koruma, ekran) ve SESSION-02 yetim ses temizliği. 363 test, analyze/format temiz. |
| 2026-10-11 — sonraki adım | LEARN-03a kural tabanlı sonraki adım + home “Bugünkü öneri”. 377 test, analyze/format temiz. Öğrenme etkisi doğrulanmadı. |
| 2026-10-11 — erişilebilirlik + seviye | QA-01a erişilebilirlik kılavuz testleri ve UX-03a canlı giriş seviyesi. 384 test, analyze/format temiz, iOS simulator build. |
| 2026-10-11 — metrik/ekonomi/UXR | ANALYTICS-01 olay sözleşmesi (gönderim yok), ECON-01 birim ekonomi tablosu, UXR-01 protokolü ve üretim UX akış/durum matrisi. 389 test. |
| 2026-10-11 — AI sözleşmesi | AI-02a koç girdi/çıktı sözleşmesi ve yerel eval (canlı API yok). Oturum sonu: 401 test, analyze/format temiz, iOS simulator build. |
| 2026-10-11 — beceri grafiği | LEARN-01a taslak beceri grafiği, durum merdiveni ve beceri haritası. 436 test (CAL-03a dahil), analyze/format temiz. |
| 2026-10-11 — algı | PERC-01 tiz/pes algı çalışması, ortak ölçülen egzersiz arayüzü. 448 test; iOS simulator build araç hatası (ortam). |
| 2026-10-11 — günlük öneri | LEARN-03b beceri grafiği tabanlı günlük öneri. 454 test. iOS simulator build Xcode lipo uyumsuzluğuyla engelli (ortam). |
| 2026-10-11 — aralık | INT-01a hareketli do derece duyma, ADR-024. 466 test. |


## 2026-10-31 — Legato ve isim araştırması (uygulama değişikliği yok)

Kullanıcı isteğiyle güncel Trainer/Choir kaynakları Legato'nun resmi mağaza ve ürün sayfalarıyla karşılaştırıldı. Rapor: [Legato ve isim araştırması](docs/research/2026-10-31-legato-and-naming.md). Seçili isimler için TR/US Apple Search API sonuçları aynı klasörde JSON olarak saklandı. Canlı perde/insan sesi doğrulaması, eser bazlı süre günlüğü ve cihazlar arası devamlılık öncelik önerileridir; uygulanmış özellik veya kabul edilmiş yeni kapsam değildir. Uygulama kodu, skor kapıları ve mevcut kullanıcı değişiklikleri değiştirilmedi. Bu araştırmada uygulama kurulmadı, cihaz testi veya test paketi çalıştırılmadı.

### 2026-11-11 · Nota eğitimi "Söyle" kartı canlandırıldı (PitchSingCard)
- Yeni `lib/trainer/learn/pitch_sing_card.dart`: ikonlu Dinle→Bekle→Söyle→Kontrol çubuğu (aktif adım büyür/renklenir), dinleme/söyleme boyunca `AudioReactiveOrb` canlı seviye, Söyle aşamasında `LivePitchTracker` ile canlı Pes–Tiz göstergesi (yalnız görüntü; eşiksiz, yanlış oktavda işaret yok), aynı oktavda ölçülen denemede küçük kutlama + yön geri bildirimi; "İstersen dene, istersen atla" ve PUANSIZ etiketi.
- Ölçüm/puan değişmedi: sonuç hâlâ tüm kayıt analizinden, `scoringEnabled=false`, ilerlemeye yazılmaz. Kutlama başarı değil "ses ölçüldü" anlamında; yanlış oktav/ölçülemeyen denemede yok. Reduced motion: orb durur, geçişler anında.
- Mobil kompozisyon `PluginAudioLabBackend(livePcm: true)` oldu (canlı ipucu için; WAV/analiz aynı).
- Testler: `test/trainer/pitch_sing_card_test.dart` (4), mevcut sing UI testleri `ensureVisible` ile uyarlandı. `dart tool/quality_check.dart` geçti (1635 test).
- Sınır: gerçek cihazda/mikrofonla doğrulanmadı; livePcm yolunun bu ekranda gerçek cihaz davranışı ve canlı YIN ipucunun doğruluğu bekliyor.
