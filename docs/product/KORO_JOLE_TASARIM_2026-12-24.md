# Koro modülü: analiz ve yeni tasarım (KORO-JOLE-01)

24 Aralık 2026. Durum: **J1 onaylandı ve kodlandı** (telefon, kulak ve eğitimci kontrolü açık);
J2–J5 öneri. Tıklanabilir çalışma:
[design-exports/koro-jole-2026-12-24/index.html](../../design-exports/koro-jole-2026-12-24/index.html)
(ses için `file://` yerine `design-exports` sunucusuyla açılır).

## 1. Özet

Koro tarafında içerik var, sahne yok. Çalışmaların çoğu metin ve sayaçtan oluşuyor; notayı
takip etmesi gereken ekran nota göstermiyor. Öneri, ritim ekranındaki jöleleri, renkleri ve
piyanoyu bütün koro çalışmalarına tek kuralla taşımak:

> **Dolu olan çalar, boş olan senindir.** Dolu top ve dolu jöle piyanodur. Boş halka ve boş
> jöle koristindir.

En ağır dört bulgu:

1. **Eser takibinde nota görünmüyor.** Yalnız dalga çizimi var; çalma düğmesi parti
   seçimi, basamaklar, hazır kartı ve ses çubuklarının altında kalıyor.
2. **Parti dersleri sessiz.** Dört partinin on iki adımı da metin ve aynı sayaç.
3. **Ezgi tekrarında örnek ses sinüs tonu.** Uygulamanın geri kalanı gerçek piyano çalıyor.
4. **Egzersiz sekmesinde 48 benzer satır var** ve iki ayrı "5 dakika" başlangıcı yarışıyor.

## 2. Ekran ekran

### 2.1 Egzersiz sekmesi

- **Bugün:** 7 grupta 43 çalışma, hafta seçimi, iki sesli ısınma ve iki hazır rutin alt alta
  (`lib/choir/app/choir_exercises_tab.dart`). Neyle başlanacağı belli değil.
- **Yeni:** üstte tek sahne ve tek ana düğme ("Isınmaya başla", 5 ya da 10 dakika). Altında
  ezgi tekrarı, kendi parti dersi ve ödevdeki eser. 43 çalışmanın hepsi yedi kapalı grupta
  durur; hiçbiri silinmez.
- Hafta seçimi ödevdeki eserin yanında kalır; çalışmada çizilmedi.
- İki sessiz hazır rutin bugün listenin tepesinde; "Nefes ve ısınma" grubunun içine iner. Ana
  başlangıç yalnız sesli ısınmadır.

### 2.2 Ses açma

- **Bugün:** akış ve piyano iyi çalışıyor. Ekran yarı boş bir beyaz kart; "Dinle" ile
  "Şimdi sen söyle" yalnız küçük yazının rengiyle ayrılıyor. Beden adımları metin ve sayaç.
- **Yeni:** nota jöleye dönüşür: boyu perde, genişliği süre. Piyano çalarken top üstlerinde
  zıplar. Sıra koristteyken jöleler boşalır, halka ilerler, jöle heceyi ağzıyla gösterir
  ("a" geniş, "u" küçük yuvarlak, "brr" titrek, "ng" kapalı). Jöleler korist söylerken boş
  kalır; sıradaki, kalın çerçevesi ve ağzıyla belli olur.
- Sessiz sayıda atlanan jöle uyur. Beden adımında tek büyük jöle hareketi yapar, zemin
  süreyi doldurur.
- **Değişmeyen:** mikrofon kapalı, ölçüm yok, puan yok. Nefes rehberine dokunulmaz.
  "Acı ya da zorlanma varsa dur" ve taslak notu kalır.

### 2.3 Ses ve ezgi tekrarı

- **Bugün:** ölçüm var ama sahne ölü. Örnek ses `SyntheticMelodyBackend`; doğru nota da
  yanlış nota da aynı mavi kalıyor, sonuç yazıyla anlatılıyor.
- **Yeni:** aynı jöle sahnesi ve piyano kaydı. Sonuçta renk **ve** işaret birlikte: nane +
  onay, bal + aşağı ya da yukarı ok, sönük + kapalı ağız (duyulmadı). Jöleye dokununca notası
  çalar; dinlerken ve mikrofon açıkken dokunuş kapalıdır.
- Bu renkler yalnız ölçüm yapılan ekranda kullanılır. Genel puan ve XP eklenmez.
- **Dikkat:** bu ekran "Ses eğitimi" ile ortak; değişiklik orayı da etkiler. Düello ve sınav
  hâlinde ipucu eklenmez. Örnek ses değişince mikrofon ölçümü gerçek telefonda yeniden
  denenmeli.

### 2.4 Ses grubu (parti) dersleri

- **Bugün:** her parti için üç süreli metin (`partBlock`, `lib/choir/domain/guided_blocks.dart`).
  Ses yok. Ayrıca bir etiket hatası var: `partBlock` alan bilgisi vermediği için başlıkta
  "PARTİM" yerine "HAZIRLA" yazıyor.
- **Yeni:** dört jöle yan yana; kendi partin beyaz. Her adım önce o partinin oktavında çalar,
  sonra sırayı sana verir.

| Parti | Ders | Adımlar |
|---|---|---|
| Soprano | Tizde eşit ünlü | Tek notada i-e-a-o-u · aynısı biraz tizde · inen beşli "a" |
| Alto | Üst bölgeyi koru | İnen beşli "mi" · siren · partindeki en tiz yer "u" |
| Tenor | Hafif başla, aşağı taşı | Hafif tiz "u" (falseto) · yavaşça aşağı kayış · inen beşli "u" |
| Bas | Basmadan pes | İnen beşli "o" · sayarak söyle · küçük ve açık pes |

- İçerik uygulamadaki derslerin aynısı; tenorun üçüncü adımı bugün "partinde dene". Çalışmada
  inen beşliyle gösterildi, uygulamada eserden bir yer seçilebiliyorsa o çalmalı.
- Sirende basamak yanlış olurdu: jöle tek tepeye dönüşür, piyano yalnız başlangıç notasını
  verir.
- Bu derslerin parti ayrımı uygulamadaki taslaktan geliyor. Partiye özel egzersiz için
  güvenilir bir kaynak bulamadım; **eğitimci onayı burada en gerekli yer**.

### 2.5 Nota ve MIDI takibi

- **Bugün:** MIDI dosyasındaki notalar, tempo ve ölçüler okunuyor (`smf_reader.dart`) ama
  ekrana gelmiyor. Karışım üretilmiş tonlarla çalıyor. PDF nota uygulama dışında açılıyor.
- **Yeni:** şerit ve çal düğmesi en üstte. Kendi partin jöle, diğer partiler ince çizgi.
  Yalnız çalan nota yüz taşır; uzun eserde her notaya yüz koymak yorar.
- Beş basamak aynen kalır (Dinle, Partin önde, Birlikte söyle, Partin kısık, Partin yok).
  Basamak ilerledikçe jöleler boşalır; ses ne kadar kısılırsa boş yer o kadar büyür.
- Ölçü numarasına dokununca iki ölçü döner. Ses ve hız ayarları kapalı bir satırda.
- **Dizek görünümü sonraki adım.** Okuyucu ton işaretini (0x59) ve sözü (0x05) henüz almıyor;
  bunlar olmadan doğru nota yazısı ve hece gösterilemez. Çalışmadaki dizek Do majör örnektir.
  Dizekte nota başının dolu ya da boş olması yalnız süreyi anlatır; "boş olan senindir" kuralı
  orada geçmez, senin notan çerçeve içine alınır.
- MIDI yoksa ve yalnız ses dosyası varsa şerit gösterilemez; bugünkü dalga çizimi kalır,
  çal düğmesi yine yukarı çıkar.

### 2.6 Kayıt

- **Bugün:** kayıt sırasında sayaç ve seviye çubuğu var; korist nerede olduğunu göremiyor.
- **Yeni:** aynı şerit kayıtta da akar, bütün jöleler boştur, süre altta kalır. Seviye
  çubuğu uygulamada korunmalı (çalışmada mikrofon olmadığı için çizilmedi).

## 3. Eksik çalışmalar

Çalışmada denenebilen beş yeni öneri. Hepsi tek notayla çalışır; akor kaydı, mikrofon ve
sunucu istemez.

| Çalışma | Ne kazandırır | Akış |
|---|---|---|
| **Giriş notanı bul** | Şefin verdiği sesten kendi notana geçmek | Ses gelir · içinden bul · söyle · piyano gösterir |
| **Cümle zinciri** | Kendi eserini parça parça öğrenmek | İki ölçü dinle-söyle, sonraki iki ölçü, sonra ikisi birden |
| **İçinden söyle** | Ses kesilince yerini korumak | Ortadaki ölçü çalmaz; dönüşte tam yerinde girersin |
| **Perden düştü mü?** | Eşliksiz perde kontrolü | Eşliksiz söyle, sonunda piyanoyla karşılaştır, kararı sen ver |
| **Dem üstünde beşli** | Kök sese göre akort | Sen söylerken piyano yalnız kökü yineler; beşliye çıkıp durursun |

Bunlardan önce ya da sonra gelebilecekler:

| Çalışma | Durum |
|---|---|
| Notanı tut, akor kur, sırayla kay, durağında kal, kanon | Refactor planı F5'te; **akor sesi kararını** bekliyor |
| Zincir nefes ve eserdeki nefes yeri | Şefin nefes yerini işaretlemesi gerekir; veri yok |
| Nota okuma merdiveni | Egzersiz planında var, yapılmadı |

Önce yapılacak ikili: **Cümle zinciri** ve **Giriş notanı bul**. İkisi de koristin evdeki asıl
işine, kendi partisini öğrenip doğru yerde girmesine doğrudan yarar.

## 4. Araştırma

Sayfasını açıp okuduklarım: Voice Foundation özeti ve MEB ünitesi. PubMed ve JRME sayfaları
otomatik okumaya kapalıydı; onlardan yazdıklarım **yalnız arama özetine** dayanıyor. Önceki
YouTube incelemesi (altyazıdan, dinlemeden) `KORO_REFACTOR_PLANI_2026-12-22.md` §4'te.

- **Yetişkin amatör koro (okundu, yalnız özet metni):** iki karma koro, 80 kişi. Sıra: duruş,
  nefes, diyafram, mırıltı, rezonans, ünlü ve ünsüz, kesik-bağlı, aralık genişletme, çok sesli
  entonasyon. Yazar, doğru söyleme, entonasyon ve ses niteliğinde anlamlı iyileşme bildiriyor;
  özette kontrol grubundan söz edilmiyor
  ([Voice Foundation](https://voicefoundation.org/view/2026-abstracts/entry/7078/)).
  Bizim ısınma sırası buna yakın; eksik halka çok sesli kısım.
- **MEB (okundu):** Koro ve Repertuvar dersi, 2. sınıf, "Koro Oluşturalım". Eser söylemeden önce
  duruş, esneme, nefes ve ses açma istiyor; ses açma için bağlı, bağsız, kesik, artikülasyon ve
  entonasyon çalışmalarını sayıyor. Çocuklar için yazılmış; bu ünitede çok sesli söyleme yok
  ([MEB](https://tymm.meb.gov.tr/muzik-okullari-koro-repertuvar-dersi/unite/1019)).
- **Beden ve ses birlikte ısınma (yalnız arama özeti):** üç üniversite korosunda daha
  rezonanslı ve daha akortlu bulunmuş ([PubMed](https://pubmed.ncbi.nlm.nih.gov/28483445)).
- **Ezgi tekrarı (yalnız arama özeti):** çizgi, nota sayısı ve atlamanın yeri başarıyı etkiliyor
  ([JRME](https://journals.sagepub.com/doi/10.2307/3344958)). 14 seviyenin sırası buna göre
  eğitimciyle gözden geçirilebilir.
- **Rakipler, mağaza özetlerinden** (Choir Player, Choir Practice, Learn My Part, ChoraLine): parti sesi, hız,
  bölüm tekrarı ve kayan nota ortak beklenti. Bizde ilk üçü var, dördüncüsü yok.

Kanıt genel olarak küçük; sıralamanın çoğu öğretim geleneği.

## 5. Teknik yol

- **Sahne:** `JellyScene`'in fiziği ve renkleri ortak bir dosyaya çıkarılır; ritim ekranının
  davranışı değişmez. Yanına perde basamaklarını çizen kardeş sahne gelir.
- **Ses açma:** `SungPattern` hazır. Siren için kayış alanı gerekir; kayışta yalnız başlangıç
  notası çalınır.
- **Parti dersleri:** sessiz adımlar `SungPattern`'e bağlanır, partinin ses aralığı kullanılır,
  `area` düzeltilir.
- **Ezgi tekrarı:** örnek ses piyano kaydından üretilir. Beklenen notalar ve ölçüm kuralı
  aynı kalır.
- **Şerit:** nota listesi MIDI okuyucudan ekrana döndürülür; başlangıç sayımı ve hız çarpanı
  hesaba katılır. `positionStream` seyrek geldiği için ara değer gerekir.
- **Erişilebilirlik:** hareketi azalt açıkken esneme ve zıplama yok, top yer değiştirir.
  Durum ekran okuyucuya yazıyla verilir. Renk tek başına anlam taşımaz.

## 6. Sıra

| Dilim | İçerik | Sunucu | Beklediği karar |
|---|---|---|---|
| **J1** | Basamak sahnesi, ses açma, sesli parti dersleri | Yok | Kodlandı 2026-12-24; telefonda görülecek |
| **J2** | Egzersiz sekmesi, ezgi tekrarı (piyano) | Yok | J1'i telefonda görmek |
| **J3** | Eser şeridi, kayıt ekranında şerit | Yok | MIDI eşlik sesi |
| **J4** | Cümle zinciri, giriş notası; sonra diğer üçü | Yok | Eğitimci onayı |
| **J5** | Dizek ve sözler; çok sesli çalışmalar | Belirsiz | Akor sesi kararı |

Refactor planındaki F3 (sezon, prova) ve F4 (yoklama, duyuru) bu sıradan bağımsızdır.

## 7. Senden beklenen kararlar

1. ~~Bu tasarım yönü uygun mu?~~ Kullanıcı 2026-12-24'te J1'i başlattı.
2. **MIDI eşliği nasıl duyulsun?** (J3'ten önce) Dört partiyi piyano örnekleriyle birlikte
   çalmak, "akor tek notalardan kurulmaz" kararına dokunuyor. Önerim: kendi partin gerçek
   piyano, diğer partiler bugünkü yumuşak tonla ve kısık. Çalışmada yalnız tek parti çalıyor.

## 8. Sınırlar

- Sesler kulakla kontrol edilmedi. Gerçek telefonda deneme yok.
- "Bir nota pes kaldı" sonucu örnektir; sayfada ölçüm yoktur. Süreler kısaltılmıştır.
- Örnek eser Beethoven'in Neşeye Övgü ezgisi (kamu malı); dört sesli düzen bu çalışma için
  yazıldı ve bir müzisyen tarafından kontrol edilmedi.
- Bütün çalışma içerikleri taslaktır, eğitimci onayı bekler.
