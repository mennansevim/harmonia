# Vocalart tasarım dili: "Kart destesi"

> **DESIGN-35 (kullanıcı kararı 2026-11-23): Normatif sistem kökteki
> `DESIGN.md`.** Güncel belirteçler, kurallar ve bileşenler orada ("The Sound
> Deck", hassas/profesyonel his); bu belge Türkçe karar geçmişi (DESIGN-xx)
> olarak kalır. Çelişkide kod (`kit.dart`) ve `DESIGN.md` günceldir; yeni
> görsel karar önce `DESIGN.md`'ye işlenir.

Durum: DESIGN-16 (kullanıcı kararı 2026-11-16) ve DESIGN-17 (bu belge, kit
eklemeleri). Kod karşılığı `lib/trainer/ui/kit.dart`; görsel örnek
`test/trainer/design_language_sheet_test.dart` (`--dart-define=TOUR_DIR=…`
ile iki PNG üretir). Kurallar bu belgede, **bugün kurala uymayan yerler**
ayrı listede (§9). Liste, kural uygulanmış gibi okunmasın diye tutulur.

Bu belgede **hedef** diye işaretli maddeler kodda henüz yoktur.

> **DESIGN-31 (kullanıcı kararı 2026-11-23): Önce dinle.** Dersin
> “Hangisi?” ekranı ortada ortak liquid-glass Dinle düğmesiyle açılır.
> Dokunuşta disk küçülerek üste taşınır, soru ve ayrı Ses A/B/C kartları
> görünür. Bu seçenekler piyano değildir; DESIGN-20/24'ün bu soruya özgü
> klavye kararı değişti. Nota adı klavyesi ve eğitim diyagramları korunur.
> Önce bir ses kartı dinlenip seçilir, sonra altta sabit onay görünür.
> Her soru başında dinleme aşaması sıfırlanır. Reduced motion anında
> eşdeğer düzen; dar/büyük yazıda kaydırma. Ders dışına referans eklenmez.

> **DESIGN-30a (kullanıcı kararı 2026-11-23):** Beceri yolunda henüz ders
> tamamlanmadıysa maskotun yanındaki etiket “HADİ BAŞLAYALIM”; o beceride
> ilerleme varsa “BURADASIN”. İngilizce: “LET’S GET STARTED” / “YOU ARE HERE”.
> Maskot görünürlüğü, çizimi ve hareketi değişmez.

> **DESIGN-30 (kullanıcı kararı 2026-11-22): İki açık mavi referansın birleşimi.**
> Karşılama/hedef/plan/Bugün referansı ile Gelişim/Koro/Üyelik referansı
> uygulamanın ortak görünümüdür. Önceki limon CTA kararı yerini maviye bırakır:
> açık kanvas #F3F7FC, kart beyaz, mürekkep #121F3D, marka ve ana eylem
> #2458BB, ana eylem üstü beyaz, seçim yüzeyi #DCE9FF. Lacivert koyu mod
> korunur; metin/ince çizgi vurgusu açık mavi, CTA yine koyu mavidir.
> `sun`/`lime*` adları uyumluluk için kalır; yeni rollerini paletten okur.
> Seçimler (mod, süre, OptionChip ve varsayılan Segmented) açık mavi ve
> okunur koyu yazıdır. Bireysel/koro geçişinin üstünde küçük Vocalart imzası
> bulunur. Günlük süre seçimi maskottan ayrı tam genişlikte yer alır.
> Ana düğmeler hafif mavi gradyan/gölge; ortak kart köşesi 18 pt;
> koro form alanları 16 pt ve kalıcı etikettir.
> **Efektler:** DeckCard basılma/çökme derinliği, spring/geçiş/haptik,
> maskot animasyonu, sıvı cam/specular dinleme diski, lake piyano/keçe,
> ThinkingOrbs, dalga/partikül/kutlama çizimi korunur. Bu karar ölçüm,
> tolerans, müfredat veya başarı renklerinin anlamını değiştirmez.
> Ana düğme reduced motion tercihinde ölçek geçişini anında uygular.
> Aşağıdaki eski renk açıklamalarında çelişki varsa bu karar günceldir.

> **DESIGN-18 (kullanıcı kararı 2026-11-18): Okyanus teması.** Aşağıdaki
> renk adları ve hex değerleri DESIGN-16/17 içindir ve **eskidir**. `TC`
> belirteçleri koyu lacivert "Okyanus" paletine çevrildi (kanvas #0B1E3F, kart
> #142D58, ana vurgu/CTA altın #FFC96B, yazı #F4F7FF); belirteç **adları ve
> görevleri değişmedi**: `canvas` zemin, `card` kart, `ink` yazı, `primary`
> marka vurgusu, `sun` ana eylem. Altın dolgunun üstündeki yazı ve simge
> `TC.onSun` (koyu kahve) taşır, beyaz değil. Ekran-başına renk elle yazılmaz
> kuralı geçerli. Maskot artık 9 pozlu görsel (`assets/mascot/`,
> `MascotPose`); kod-çizimli kuş yalnız görsel yüklenemezse yedektir.
> Tüm 9 poz tek bir üretimden kesilmiştir; yayın öncesi yüksek çözünürlüklü
> şeffaf dışa aktarım ve ticari kullanım şartı kontrolü gerekir.

> **DESIGN-19 (2026-11-18, ilk dilim): Figma "soft-wink".** Kanvas
> #0E1B33, kart #16294A, çizgi #2A4470; sayfa/hero göz başlığı mavi
> `TC.eyebrow`; hero 120° `heroFrom→heroTo`, `heroLine` çizgi, 18 köşe.
> Sayılar `StatTile`, listeler `RowGroup` + `GroupRow` (renkli `TintIcon`,
> sağda ok), bölüm başı `SectionHead`. Bugün ve Gelişim'e uygulandı; diğer
> ekranlar sırada. `DeckCard` sert gölgesi henüz değişmedi (Figma'da kartlar
> düz, karar kullanıcıda).

> **DESIGN-20 (kullanıcı kararı 2026-11-18): "Hangisi Do?" tuşları.**
> "Hangisi" sorusunda sesler kart satırı değil, tek panelde fildişi piyano
> tuşlarıdır (`TC.ivory`/`ivoryEdge`/`onIvory`); seçili tuş basılır, altında
> altın çizgi. Bu, §1'deki "yeni dinleme öğesi karttan türetilir" kuralına
> kullanıcı görseliyle verilmiş bilinçli istisnadır. Maskot bir başlığın
> yanında yalnız `MascotBadge` ile durur (hale + `LiveMascot`); sayfa sırası
> `PageDots`, tek pratik not `TipRow`. Çerçeveli ikincil hap `TC.pillLine`.
> Ders bilgi sayfalarının başı `LessonHero`. §2'deki "ilerleme turuncu"
> kuralı değişti: soru şeridinde şimdiki soru ve `PageDots` altın (`TC.sun`),
> görseldeki gibi; bekleyenler `TC.orangeTrack`.
> **DESIGN-20b (kullanıcı kararı 2026-11-19):** gövde yazısı `TT.body` 15 pt;
> ekranlarda daha küçük gövde boyutu elle yazılmaz.
>
> **DESIGN-21 (2026-11-19):** dinleme düğmesi (`ListenDisc`) tek düzen:
> koyu kart dairesi, `TC.orangeTrack` iz üzerinde dolan halka, ortada düz
> renkli daire. Döndürülmüş kart/deste ya da şekil bozan ölçek kullanılmaz.
> Soru başlıkları her tipte ortalıdır.

> **DESIGN-22 (kullanıcı kararı 2026-11-20): açık "gök" teması + koyu mod.**
> Varsayılan artık açık palet (`TrainerPalette.light`): kanvas #F5F9FC, kart
> beyaz, hero açık mavi (#DDEDFB→#D2E7F9), yazı lacivert #14213D, ana eylem
> limon #D4F36A ve üstünde koyu `onSun` #1E2A0A, marka vurgusu (`primary`)
> derin mavi #2A5FAE. Koyu mod (`TrainerPalette.dark`) = DESIGN-18/19
> "Okyanus" lacivert yüzeyleri + limon vurgu (kullanıcı kararı 2026-11-20):
> `primary`/`sun`/`sunInk` #D4F36A, `onSun` #1E2A0A; uyarı ve seri altın
> kalır. Seçim `TrainerStore.darkMode` (kalıcı); Bugün
> başlığındaki ay/güneş düğmesi (`AppearanceButton`) ve Ayarlar › Görünüm.
> `TC`/`TT` artık `const` değil, etkin paleti okuyan getter'lar; geçişte
> `TrainerApp` tüm elementleri yeniden kurar ve boyar (rota/durum korunur).
> Yeni kurallar: (1) `TC.sun` yalnız **dolgu**; yazı/ikon/ince çizgi olarak
> `TC.sunInk` (koyu: limon, açık: koyu yeşil). (2) Hero üstündeki güçlü
> yazı/ikon `TC.onHero`, yarı saydam satır/hap `TC.heroGlass`; hero'da elle
> `Colors.white` yazılmaz. (3) `onSun` taşıyan seçili çip/anahtar dolgusu
> `TC.sun`'dır, `TC.primary` değil. (4) `BigButton` varsayılanı her yerde
> `TC.sun`. Belirteç değeri önbelleğe (State alanı, `static final`)
> alınmaz. Erişilebilirlik denetimi iki paleti de çalıştırır.

> **DESIGN-24 (kullanıcı kararı 2026-11-20):** "Hangisi?" ses tuşları
> gerçek piyano klavyesidir (`_PianoCase`: lake gövde, kırmızı keçe, koyu
> tuş aralıkları, dekoratif siyah tuşlar); DESIGN-20'deki ayrık fildişi
> kartların yerini aldı. `ListenDisc` sıvı camdır (şeffaf kabarcık + renkli
> cam küre, speküler parlama); DESIGN-21'deki "düz renkli daire" kuralı
> buna göre değişti. Maskot ıslık çalmaz (MASCOT-07 sonrası).

> **DESIGN-27 (kullanıcı kararı 2026-11-22, motivasyon P0):** §8 maskot
> kuralı genişledi: maskot (1) beceri yolunda sıradaki dersin üstünde
> "BURADASIN" etiketinin yanında (`MascotState.lessonStart`, `path_here`) ve
> (2) yalnız derste, ilk denemede üst üste ikinci yanlıştan itibaren "Farkı
> dinle" kartında (`MascotState.encourage`, başlık "Sorun değil, farkı
> dinle") durur. Doğru cevapta maskot yok (2026-11-19 kararı geçerli; doğru
> tepkisini disk taşır). Ara durak, yerleştirme, sınav ve serbest
> çalışmada soru ekranı maskotsuz. "Maskotu göster" kapalıysa ikisi de
> gizlenir; derste kart başlık satırı her durumda 44 pt tutulur, disk
> kaymaz. Beceri ana kartının göz başlığı "SIRADAKİ DERS · BASAMAK n · x / y
> DERS"; ders sorusunun üst satırı "Beceri · Ders adı" (eskiden "Ayırt et").

> **DESIGN-28 (2026-11-22, motivasyon P1):** Günlük XP hedefi
> (`TrainerStore.dailyXpGoal`; varsayılan günlük dakikadan: 3→20, 5→30,
> 10→50, 15→80, 20→100; Ayarlar › Günlük XP hedefi ile değişir). Bugün'de
> rota kartının altında `DailyGoalCard`: halka (`GoalRing`, `TC.sunInk`),
> üç sabit görev (hedefe ulaş, bir tur bitir, 10 doğru) ve "Seri takvimini
> aç" bağlantısı; durum kartıdır, kendi dokunuşu ve limon düğmesi yoktur;
> STRAT-04 D2 gereği ilk çalışma gününden önce görünmez. Görevler XP, seri
> ya da rozet vermez. Oturum sonunda (yalnız ölçülmüş turda) hedef çubuğu
> ve haftanın 7 günü; "Günlük hedef tamam!" yalnız çizgiyi geçen turda.
> Turun XP'si WIDE-03 gereği ayrıntıda kalır. Seri sayfası
> (`StreakScreen`): hero'da seri + en uzun seri + maskot, ay takvimi, seri
> rozetleri (3/7/14/30/100) ve sıradakine kalan gün. Seri kalkanı
> DESIGN-29'da.

> **DESIGN-29 (kullanıcı kararları 2026-11-22):** (1) **Sessiz gün:**
> haftada (Pazartesi–Pazar) bir, ücretsiz, yalnız bugün için ve yalnız
> korunacak bir seri varken kullanıcı seçer (seri sayfasında `SoftButton`
> "Bugünü sessiz gün yap", o gün çalışılmadıkça "Geri al"). Seriyi köprüler
> ama sayıyı artırmaz; takvimde `TC.primarySoft` kalkan simgesi. Seri
> rozetleri köprülü koşuyu sayar (yine yalnız aktif günleri), "çalışma
> günü" rozetleri saymaz. O gün seri hatırlatması ve bildirim gelmez.
> (2) **Sosyal kıyas yok:** yalnız kişisel rekorlar; lig/sıralama sonraya.
> (3) **Hedef varsayılanları onaylandı** (10 dk → 50 XP). (4) Maskotun yol
> ve cesaret kartında görünmesi (DESIGN-27) P0 onayıyla kabul edildi.

> **DESIGN-30 (2026-11-22, motivasyon P2):** Gelişim › beceri haritasında
> her becerinin sağında `PathLevelBadge`: **yol seviyesi** 0–4 (0 başlanmadı,
> 1 ilk düğüm, 2 yolun yarısı, 3 final sınavı dahil tüm yol, 4 final
> sınavı iki ayrı günde doğrulandı = `GateEvidence.consolidated`). Seviye
> düşmez; "ustalık" ya da not diye adlandırılmaz (eğitimci onaylı yeterlik
> ölçüsü değildir). Solma ayrı gösterilir: becerinin tekrar kartları
> zamanı geldiyse rozette mercan nokta ve alt satırda "n kart tekrar
> bekliyor" (`dueCountOf`, mevcut HLR-lite modeli). Koro içi meydan okuma
> DESIGN-29 kararıyla (sosyal kıyas yok) yapılmadı.

## 1. Tek metafor: her ses bir kart

Ses, uygulamanın her yerinde bir karttır. Ders bir deste, tur kart çekmek,
cevap kartı çevirmek (**hedef**), hatalar desteye geri karışan kartlardır
(bugün ders sonundaki "Karışanları kısa tekrarla çalış" adımı). Soru
ekranındaki ses kartı (mor deste üstünde sarı kart, `ListenDisc`) bu dilin
çekirdeğidir; yeni bir dinleme öğesi bu biçimden türetilir, yeni bir biçim
icat edilmez.

## 2. Renk: her rengin tek görevi

| Belirteç | Renk | Görev | Kural |
|---|---|---|---|
| `TC.primary` / `hero` | Mor #6C3BFF | Marka, ana kart (`HeroCard`), kanvas üstündeki birincil düğme | Ekranda en fazla bir büyük mor alan |
| `TC.sun` | Sarı #FFE14D | Mor kart üstündeki ana eylem, karşılamadaki "Başlayalım", "şuna bak" hapı | Ekranda en fazla bir sarı düğme; sarı her zaman mürekkep yazı taşır, beyaz değil |
| `TC.orange` | Turuncu #FF8A3D | Tur ve ders ilerlemesi (`ProgressBar` varsayılanı, soru şeridi) | Başka bir anlam taşımaz |
| `TC.green` / `greenSoft` | Yeşil | Doğru, ölçüldü, tamamlandı | Yalnız bu anlamda |
| `TC.coral` / `coralSoft` | Mercan | Yanlış, mikrofon | Yalnız bu anlamda; açık tonu kategori satırında da kullanılır (§4) |
| `TC.canvas` | Krem #FFF6E5 | Zemin | Geçişsiz düz zemin (kontrast denetimi 1.01 vakası) |
| `TC.card` | Beyaz | Kart yüzeyi | — |
| `TC.ink` / `body` / `muted` | Mürekkep tonları | Yazı | Açık yüzeylerin hepsinde ≥ 4.5:1 |

Yeni renk gerekiyorsa önce `TC`'ye belirteç olarak eklenir; ekranlarda elle
`Color(0x…)` yazılmaz. İstisna yalnız çizimlerdir (maskot, küre, alkış
sahnesi, ses dalgası).

Adlar tarihsel: `lime*` belirteçleri artık sarıyı, `TT.serifTitle` ise
Manrope'u tutar. Geniş bir yeniden adlandırma yerine açıklamaları düzeltildi.

## 3. Kartlar

- **Durum kartı (`AppCard`):** bir şeyi gösterir (ders, rozet, ayar satırı).
  Beyaz, 22 köşe, ince `TC.line` çizgi, gölgesiz. `ledge` parametresi
  (yalnız renkli kartta gölge çizer) hiçbir ekranda kullanılmıyor ve
  aşağıdaki karar gereği kullanılmamalı.
- **Deste kartı (`DeckCard`, DESIGN-17):** basılınca bir şey açar ya da
  çalar. Beyaz (ya da kategori tonu), altında 5 dp sert kum gölgesi
  (`TC.cardShadow`, bulanıklık yok). Basılıyken kart gölgesinin üstüne iner;
  kutu yüksekliği değişmez, liste kaymaz. Azaltılmış harekette animasyonsuz
  iner. Eylemsiz hali buton olarak duyurulmaz.
- **Ana kart (`HeroCard`):** mor, ekranda en fazla bir tane; içinde sarı
  düğme olabilir.
- **Kural (kullanıcı kararı 2026-11-16):** sert gölge yalnız basılabilen
  kartta (`DeckCard`); durum kartı gölgesizdir. Kullanıcı gölgeden neye
  dokunabileceğini anlar. Bu karar DESIGN-16 kaydındaki "kum rengi sert
  gölgeli beyaz kartlar" ifadesinin yerine geçer.
- **Uygulama (DESIGN-17b):** `onTap` verilen `AppCard` kendiliğinden
  `DeckCard` çizer; `onTap` koşullu `null` olan kart (kilitli ders, kapalı
  sınav) düz kalır, böylece kilitli/açık ayrımı gölgeden okunur.
- **İstisna, `lift: false`:** seçim satırları ve cevap seçenekleri durumunu
  çerçeveyle gösterir, gölge almaz (Ayarlar'daki `ChoiceTile` ile aynı):
  onboarding hedef, koro ve seviye satırları; "Kaç ses duyuyorsun?" cevabı;
  sesle tanıma A/B/C seçenekleri.

## 4. Listeler

- **Renkli satır bir yere götürür (kategori):** `TC.deckFills` sırasıyla
  lavanta, mercan, sarı (Egzersizler, Gelişim'de dinleme çalışmaları, Bugün
  adım kutuları).
- **Beyaz kart bir durumu gösterir:** ders, rozet, ayar.
- Bir listede ikisi karışmaz.

## 5. Yazı

- Başlıklar Manrope ExtraBold: `TT.h1` 30 (sayfa), `TT.display` 22 (kart),
  `TT.serifTitle` 30 (akış adımı), `TT.section`, `TT.title`.
- Gövde Inter: `TT.body` 13, `TT.small`; küçük başlık `TT.caps`.
- Sayılar kalın. Ekranlarda elle `fontFamily` yazılmaz; DM Serif Display
  artık hiçbir ekranda kullanılmaz (karşılama başlığı DESIGN-17'de
  `TT.serifTitle`'a bağlandı; font dosyası varlıklarda duruyor).

## 6. Düğmeler

- `BigButton`: kanvasta mor, `HeroCard` içinde kendiliğinden sarı. Basılınca
  hafif küçülür.
- `SoftButton`: lavanta, ikincil eylem ("Serbest çalışma").
- Bir ekranda bir birincil eylem; ikincisi `SoftButton` ya da `TextLink`.

## 7. Nota renkleri (`TC.notes`, DESIGN-17)

- Yedi doğal nota, ada göre sabit: Do mercan, Re turuncu-sarı, Mi yeşil, Fa
  turkuaz, Sol mavi, La mor, Si eflatun (karşılama ekranındaki nota karoları
  bu listeden okur).
- Diyez ve bemol yazıldığı doğal notanın rengini alır (Re♭ = Re). Renk
  perdeye değil nota adına bağlıdır; transpozisyon ayarı rengi değiştirmez.
- Yalnız notanın nota olarak gösterildiği yerlerde: karşılama karoları, nota
  kartı, klavye açıklaması.
- **Yasak:** soru seçeneklerinde ve soru klavyesinde kullanılmaz. Renk cevabı
  ele verir ve geçme ölçütünü fiilen değiştirir. Derse uygulanması ayrı
  kullanıcı ve eğitimci kararıdır.
- Üstüne yalnız büyük, kalın glif gelir; küçük yazı taşımaz.
- Bilinen çakışma: Do (mercan) yanlış rengiyle, Mi (yeşil) başarı dolgusuyla
  aynı. Nota renkleri soru ekranına girmediği için bugün sorun değil; girerse
  önce bu çakışma çözülmeli.

## 8. Maskot, hareket, ekran kalıpları

- **Maskot** (kulaklıklı kuş) yalnız belli anlarda: tanıtım, boş durum,
  kutlama; üst üste yanlışta cesaretlendirme **hedef**.
- **Hareket** kısa ve ölçülü (90–280 ms). Deste kartı iner (var); cevap
  kartının çevrilmesi ve yanlışta hafif sallanma **hedef**. Azaltılmış
  harekette hepsi anlık.
- **Beş ekran kalıbı:**
  1. Merkez (Bugün, Egzersizler): başlık, ana kart, kategori listesi.
  2. Yol (beceri): ana kart + sarı düğme, ders kartları, altta `SoftButton`.
  3. Tur (soru): turuncu şerit, ses kartı, seçenek kartları.
  4. Sonuç: büyük sayı, ölçülen ve ölçülmeyen ayrı, tek birincil düğme.
  5. Ayar / seçim sayfası: beyaz kartlar, seçili satır mor çerçeve.

## 9. Bugün kurala uymayan yerler (2026-11-16 ekran turu)

- Ayarlar satırları dokunulabilir ama `AppCard` değil, gruplu bir liste
  içinde ve gölgesiz (ayrı karar).
- Şefin karar sayfasında (`20_sef_karar`) sarı "Kabul et" mor kartın
  dışında duruyor.
- Hızlı dokunuşta (özellikle kaydırılan listede) kart inmeden bırakılabilir;
  eski `InkWell` dalgası artık yok. Cihazda denenecek.
- Egzersizler aynı listede renkli kategori satırı, mor çerçeveli lavanta
  "Ses aralığını ölç" kartı ve beyaz "Konservatuvar denemesi" kartını
  karıştırıyor (§4'e aykırı).
- Ses aralığı tanıtımında (`38_range_intro`) mikrofon sarı daire üstünde;
  kurala göre mikrofon mercan.
- Beceri yolundaki ana kartta ve Gelişim seviye kartındaki ilerleme çubukları
  turuncu değil (mor kart üstünde beyaz/sarı).
- Onboarding üst ilerleme parçaları turuncu değil mor.
- Nota renkleri onboarding'de ad harflerini de boyuyor (`LetterTiles`,
  `03_ob_name_typed`); nota olmayan yerde nota rengi.
- Oturum sonu halkası sarı. Mor kart üstünde vurgu olarak kabul edilebilir;
  karar verilmedi.
- Bugün'ün mor kartında sarı "Şimdi" hapı ve kartın altında mor birincil
  düğme birlikte duruyor; sarı burada eylem değil işaret.
- Dizi Tanıma istatistiğinde "Majör/Minör pentatonik" etiketleri çubuğa
  değiyor (eski düzen sorunu, renkle ilgisiz).
- Bakılmadı: karanlık mod (yok), büyük yazı, İngilizce düzen, gerçek cihaz.
  Koro ve şef ekranları koro turunda (`test/choir/choir_screenshot_tour_test.dart`,
  45 kare) 2026-11-16'da gözle incelendi.

## 10. Açık kararlar (kullanıcı)

- Kapandı 2026-11-16: gölge yalnız basılabilen kartta (§3).

- Nota renklerinin derse (soru dışı nota kartı, klavye açıklaması)
  uygulanması: kullanıcı ve eğitimci kararı.


## DESIGN-31 · Üç ana sekmenin içerik hiyerarşisi (2026-11-23)

Kullanıcı isteği: Bugün, Egzersizler ve Gelişim anlaşılır, ulaşılır ve genel
uygulamayla bütün olmalı. DESIGN-30 paleti ve mevcut kart/hareket dili sürer.

- **Bugün:** günlük plan → kaldığın yer → hızlı egzersizler → çalışma düzeni.
  Seri, haftalık hedef ve günlük görevler ana başlama eyleminin önüne geçmez.
- **Egzersizler:** tek cümle yönlendirme; Tümü / Kulak / Ses / Sınav filtreleri.
  Filtreler dar ekranda satıra geçer; yatay kaydırmayla keşif gerektirmez.
  Seçim açık mavi, ana eylem koyu mavi; egzersiz ikonları tema belirteçlerinden
  okunur. Mevcut kategori içerikleri ve deneysel/taslak etiketleri korunur.
- **Gelişim:** beceri sonuçları ve açıklama → çalışma düzeni → beceri ayrıntıları
  → seviye ve rozetler. XP beceri ölçümünün önüne geçmez. Ölçüm kaynağı ve
  durumu açıklamaları kesilmeden gösterilir; eksik veri sayısal başarı olmaz.

Sonraki tasarım önerileri (henüz uygulanmadı): Gelişim'deki uzun beceri
ayrıntılarını ayrı bir detay sayfasında toplamak; Bugün'deki hızlı egzersizleri
kullanıcının seçtiği favorilerle sınırlamak. Bunlar öğrenciyle bulunabilirlik
kontrolünden sonra değerlendirilmeli. Fiziksel cihaz ve ekran okuyucu kabulü
bu düzenleme ile tamamlanmış sayılmaz.
