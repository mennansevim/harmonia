# Maskot kadrosu: kullanıcıya göre 10 karakter (MASCOT-10)

Durum: **öneri**. Hiçbirinin çizimi yok. Çizimi gelmeyen karakter
`mascotCharacters` listesine girmez. Teknik gereksinimler ve tasarım kuralları
`MASCOT_ROSTER.md`'de: 9 duruş zorunlu, 6 klip isteğe bağlı, iki kol/kanat,
mikrofon kulaklıkta.

Bu kadro hayvan listesinden farklı olarak **kullanıcı tipinden** yola çıkar.
Her kullanıcı kendine benzeyen ya da hoşuna giden bir rehber seçebilsin diye
karakterlerin her biri bir kişiliği, bir ses partisini ve bir çalışma
gerekçesini temsil eder.

## Tek sıra dizilim (grup görseli, soldan sağa)

Mağaza görseli ve seçici ekranı için karakterler boy ve renk dengesine göre bu
sırayla dizilir. Ortada varsayılan kuş durur.

| Sıra | id | Ad | Kimin için | Tip | Ses partisi | Kademe |
|---|---|---|---|---|---|---|
| 1 | `metronome` | Tik-Tak | Ritimle zorlanan, eğlence arayan herkes | Komik nesne | — (ritim) | S |
| 2 | `student` | Deniz | 13–17 yaş öğrenci, okul korosu | Genç insan, cinsiyetsiz | Değişen ses (alto/tenor) | M |
| 3 | `candidate` | Ada | Konservatuvar sınavına hazırlanan | Genç kadın | Soprano | M |
| 4 | `rocker` | Rıza | Pop/rock söylemek isteyen genç yetişkin | Genç erkek | Tenor/bariton | M |
| 5 | `selin` | Selin | İş sonrası şan çalışan yetişkin kadın | Yetişkin kadın | Mezzo-soprano | M |
| — | `lovebird` | Vocalart | Herkes (varsayılan, ücretsiz) | Kuş | — | Ücretsiz |
| 6 | `murat` | Murat | Amatör koroya katılan yetişkin erkek | Yetişkin erkek | Bas/bariton | M |
| 7 | `nermin` | Nermin Teyze | 55+ koro üyesi, emekli | İleri yaş kadın | Alto | M |
| 8 | `maestro` | Maestro Ferit | Koro şefi, öğretmen, ciddi çalışan | İleri yaş erkek | Bas (şef) | L |
| 9 | `diva` | Madam Sol | Abartıyı seven, gösteri meraklısı | Komik opera divası | Dramatik soprano | L |
| 10 | `mirnav` | Mırnav | Çocuk ruhlu, sevimli rehber isteyen | Komik hayvan (kedi) | Falsetto | S |

Dağılım: 2 kadın, 2 erkek ve 1 cinsiyetsiz genç insan; 2 ileri yaş insan
(kadın ve erkek); 3 komik karakter (nesne, abartılı insan, hayvan).
Öğrenciden şefe kadar uygulamanın bütün kullanıcı yolları temsil edilir.

## Karakterler ve duruşları

Duruş anahtarları uygulamadaki karşılıklarıdır:

| Anahtar | Durum |
|---|---|
| `sarki` | Karşılama, şarkı söyleme |
| `dinle` | Dinleme, yanlış ya da doğru cevap |
| `sef` | Koro |
| `kitap` | Ders, okuma |
| `studyo` | Kayıt, hedef nota |
| `kupa` | Tur sonu |
| `nefes` | Nefes çalışması |
| `kalp` | Cesaret mesajı |
| `buyume` | İlerleme |

Her karakterin bir de imza hareketi var. Bu hareket `05_hello` klibine
karşılık gelir.

### 1. Tik-Tak (`metronome`): komik nesne

- **Görünüm:** Ahşap piramit metronom. Sarkacı kafasında anten gibi duruyor,
  iri gözleri ve kısa kolları var, ayakları ince.
- **Kişilik:** Telaşlı, her şeyi sayarak söylüyor ("bir-iki-üç-dört!").
- **İmza hareketi:** Sarkacını iki yana sallayıp göz kırpar.
- **Duruşlar:**
  - `sarki`: Ağzı açık, sarkaç ritimde eğik.
  - `dinle`: Gözler kapalı, sarkaç durmuş.
  - `sef`: Sarkacı baget gibi kullanıyor.
  - `kitap`: Nota kâğıdına eğilmiş.
  - `studyo`: Mikrofon ayağının önünde, parmak uçlarında.
  - `kupa`: Kupanın içinden yarı beliriyor.
  - `nefes`: Şişip inen gövde.
  - `kalp`: Kalbi sarkacına asmış.
  - `buyume`: Tempo merdiveni basamaklarında.

### 2. Deniz (`student`): öğrenci, 13–17

- **Görünüm:** Kapüşonlu sweatshirt, sırt çantası, kulak üstü kulaklık,
  spor ayakkabı. Saç ve isim cinsiyetsiz.
- **Kişilik:** Biraz utangaç ama meraklı. "Ben de yeni öğreniyorum" diyen
  yol arkadaşı.
- **İmza hareketi:** Çantasının askısını tutup el sallar.
- **Duruşlar:**
  - `sarki`: Gözler kapalı, kulaklıkla söylüyor.
  - `dinle`: Kulaklığı iki eliyle bastırmış.
  - `sef`: Okul korosunun ön sırasında.
  - `kitap`: Bağdaş kurmuş, nota defterine bakıyor.
  - `studyo`: Telefonuyla kendini kaydediyor.
  - `kupa`: Okul madalyasını kaldırıyor.
  - `nefes`: Elleri karnında.
  - `kalp`: Çantasındaki kalp rozetini gösteriyor.
  - `buyume`: Okul merdiveninde zıplıyor.

### 3. Ada (`candidate`): konservatuvar adayı

- **Görünüm:** Toplu saç, kalem takılı kulak, sınav dosyası, sade elbise,
  ince çerçeveli gözlük.
- **Kişilik:** Hırslı ve düzenli. Premium'daki sınav hazırlığının yüzü.
- **İmza hareketi:** Gözlüğünü düzeltip başparmak kaldırır.
- **Duruşlar:**
  - `sarki`: Dik duruş, solfej yapıyor.
  - `dinle`: Kalemiyle havada aralık çiziyor.
  - `sef`: Partisyonu takip ediyor.
  - `kitap`: Kalın armoni kitabı.
  - `studyo`: Piyano başında ses alıyor.
  - `kupa`: Kabul mektubunu sallıyor.
  - `nefes`: Sınav öncesi derin nefes.
  - `kalp`: Dosyasında kalp çıkartması.
  - `buyume`: Sınav basamaklarında, en üstte bayrak.

### 4. Rıza (`rocker`): genç yetişkin erkek, pop/rock

- **Görünüm:** Kot ceket, bant ya da tişört, dağınık saç, kafa mikrofonu,
  sırtında gitar (elde değil).
- **Kişilik:** Rahat ve cesaret veren ("salla gitsin, tekrar dene").
- **İmza hareketi:** Rock selamı yerine iki eliyle "harika" işareti.
- **Duruşlar:**
  - `sarki`: Bir dizi kırık, sahnede.
  - `dinle`: Başıyla tempo tutuyor.
  - `sef`: Grubunu yönetiyor.
  - `kitap`: Akor defterine bakıyor.
  - `studyo`: Pop filtreli mikrofon önünde.
  - `kupa`: Gitarı havada (iki eliyle).
  - `nefes`: Sahne arkasında oturmuş.
  - `kalp`: Pena şeklinde kalp.
  - `buyume`: Konser biletleri basamak gibi.

### 5. Selin (`selin`): yetişkin kadın, hobi şan

- **Görünüm:** Trençkot, omuz çantası, elinde termos, kablosuz kulaklık.
- **Kişilik:** Sıcak ve gerçekçi ("Günde 5 dakika yeter").
- **İmza hareketi:** Termosunu kaldırıp selam verir.
- **Duruşlar:**
  - `sarki`: Mutfakta, kaşık mikrofon gibi.
  - `dinle`: Metroda, gözler kapalı.
  - `sef`: Akşam korosunda.
  - `kitap`: Kanepede, tablet.
  - `studyo`: Ev köşesinde bir halka ışık.
  - `kupa`: Termos kupa gibi kaldırılmış.
  - `nefes`: Yoga matında.
  - `kalp`: Elleri kalp şeklinde.
  - `buyume`: Takvimde işaretli günler.

### 6. Murat (`murat`): yetişkin erkek, amatör koro

- **Görünüm:** Kazak, gözlük, kır düşmüş sakal, koro dosyası.
- **Kişilik:** Mütevazı ve esprili ("Ben de 40'ımda başladım").
- **İmza hareketi:** Dosyasıyla el sallar.
- **Duruşlar:**
  - `sarki`: Bas partisini derin sesle söylüyor.
  - `dinle`: Başını eğmiş, eli kulağında.
  - `sef`: Koro sırasında, dosya açık.
  - `kitap`: Okuma gözlüğü burnunun ucunda.
  - `studyo`: Ayaklı mikrofon önünde biraz çekingen.
  - `kupa`: Koro konserinden çiçek.
  - `nefes`: Sandalyede dik oturmuş.
  - `kalp`: Kazağında kalp deseni.
  - `buyume`: Prova takvimi.

### 7. Nermin Teyze (`nermin`): ileri yaş kadın, koro

- **Görünüm:** Gümüş saç topuzu, hırka, inci kolye, büyük kulaklık.
- **Kişilik:** Şefkatli ve neşeli ("Aferin evladım!"). Yaşı ileri
  kullanıcılara kendini temsil edilmiş hissettirir.
- **İmza hareketi:** Gözlüğünü indirip göz kırpar.
- **Duruşlar:**
  - `sarki`: Elleri göğsünde.
  - `dinle`: Gözlüğünü indirmiş, kaşları kalkık.
  - `sef`: Koro arkadaşlarıyla omuz omuza.
  - `kitap`: Eski nota defteri.
  - `studyo`: Tablet ayağında kayıt.
  - `kupa`: Tepsi gibi tuttuğu kupa.
  - `nefes`: Koltukta, çay bardağıyla.
  - `kalp`: Örgü kalp.
  - `buyume`: Torunlarının çizdiği basamaklar.

### 8. Maestro Ferit (`maestro`): şef, ileri yaş erkek

- **Görünüm:** Beyaz dalgalı saç, bıyık, frak, papyon, baton (gövde
  önünde değil, yanda).
- **Kişilik:** Ciddi ama sevgi dolu; az konuşur, tam yerinde övgü verir.
  Eğitimci ve koro şefi kullanıcıların karakteri.
- **İmza hareketi:** Batonla tek vuruş, ardından hafif reverans.
- **Duruşlar:**
  - `sarki`: Notayı gösteriyor.
  - `dinle`: Gözler kapalı, eli havada duruyor.
  - `sef`: İki kolu açık, tam yönetim.
  - `kitap`: Partisyon kürsüsü.
  - `studyo`: Kayıt odasında kulaklıkla.
  - `kupa`: Selam veriyor, ayaklar önünde çiçekler.
  - `nefes`: Kollar yanlara açık, göğüs genişlemiş.
  - `kalp`: Batonun ucunda kalp.
  - `buyume`: Orkestra basamakları.

### 9. Madam Sol (`diva`): komik opera divası

- **Görünüm:** Abartılı kabarık elbise, boynuzlu kask yok (klişeden kaçın),
  tüylü yelpaze, dev topuz.
- **Kişilik:** Dramatik ve kendini beğenmiş ama tatlı ("Bravissimo!"). Yanlış
  notaya bayılır gibi yapar, asla alay etmez.
- **İmza hareketi:** Yelpazesini açıp kapatır, öpücük yollar.
- **Duruşlar:**
  - `sarki`: Kollar iki yana açık, yüksek nota.
  - `dinle`: Elini alnına koymuş.
  - `sef`: Sahnede solist.
  - `kitap`: Libretto okuyor.
  - `studyo`: Mikrofona fazla yakın.
  - `kupa`: Gül yağmuru altında.
  - `nefes`: Korse altında derin nefes.
  - `kalp`: Yelpazede kalp.
  - `buyume`: Opera merdiveninden iniyor.

### 10. Mırnav (`mirnav`): komik hayvan, kedi

- **Görünüm:** Gri tekir, kuyruğu sol anahtarı gibi kıvrık, kulak arasına
  takılmış kulaklık.
- **Kişilik:** Tembel ve tatlı. Isınma egzersizlerini mırlayarak yapar.
- **İmza hareketi:** Kuyruğunu sallayıp miyavlar.
- **Duruşlar:**
  - `sarki`: Başı geride, "miyaaav".
  - `dinle`: Kulakları dikilmiş.
  - `sef`: Kuyruğuyla yönetiyor.
  - `kitap`: Kitabın üstünde uyuklarken.
  - `studyo`: Mikrofon kablosuyla oynuyor.
  - `kupa`: Kupanın içinde oturmuş.
  - `nefes`: Kıvrılmış, karnı inip kalkıyor.
  - `kalp`: Yün yumağı kalp şeklinde.
  - `buyume`: Kedi ağacında tırmanıyor.

## Üretim notları

- **İnsan karakterlerde de iki kol kuralı geçerli.** Mikrofon kulaklıkta ya
  da ayaklı. Batonu ve yelpazeyi tutan el gövdenin önüne geçmesin.
- **Benzerlik riski.** Gerçek bir şarkıcıya, şefe ya da bilinen bir karaktere
  benzememeli; özellikle diva ve maestro klişelerinde dikkat.
- **Ten, saç ve beden çeşitliliği** kadro genelinde dengelensin. Aynı yüzün
  farklı kıyafetleri olmasın.
- **İlk üretim için öneri:** Önce kullanıcı gruplarını kapsayan 3 karakter
  yapılabilir: `student`, `maestro` ve `mirnav`. Her biri 9 duruş ister;
  Masko fiyatı üretimden önce sorulur.
