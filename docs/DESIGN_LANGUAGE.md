# Vocalart tasarım dili: "Kart destesi"

Durum: DESIGN-16 (kullanıcı kararı 2026-11-16) ve DESIGN-17 (bu belge, kit
eklemeleri). Kod karşılığı `lib/trainer/ui/kit.dart`; görsel örnek
`test/trainer/design_language_sheet_test.dart` (`--dart-define=TOUR_DIR=…`
ile iki PNG üretir). Kurallar bu belgede, **bugün kurala uymayan yerler**
ayrı listede (§9). Liste, kural uygulanmış gibi okunmasın diye tutulur.

Bu belgede **hedef** diye işaretli maddeler kodda henüz yoktur.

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
