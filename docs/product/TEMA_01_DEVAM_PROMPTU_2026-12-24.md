# Görev: TEMA-01 (T1–T6 kodlandı, kalan dilim yok)

> **T6 kodlandı (24 Aralık 2026).** Bu belge kurallar ve yöntem için durur. Açık kalanlar: gerçek telefon, mikrofon,
> kulak ve eğitimci kontrolü. T6'nın commit edilip edilmediğine `git log` ile bak. Koro J2–J5 ayrı onay ister.

> **24 Aralık 2026 durumu:** T3 (`b3ea244`), T4 (`6eb746e`) ve T5 kodlandı; kayıtları `IMPLEMENTATION_LOG.md` başında. T5'in commit edilip edilmediğine
> `git log` ve `git status` ile bak. T3'ün getirdiği ortak parçalar:
> `lib/trainer/ui/answer_tiles.dart` (şıklar), `lib/trainer/quiz/sound_scene.dart` (`StageSound`, `SoundScene`),
> `jelly_stage.dart` içinde `BandPill`, `compactStage`, `largeText`, `stageTitleSize`.
> T4'ünküler: `StageTone.writing` (kil), `lib/trainer/ui/note_motion.dart` (fener ve boncuğun ortak saati),
> `lib/trainer/ui/bead_scene.dart` (`BeadScene`), `lib/trainer/learn/dictation_board.dart`. Örnek test:
> `test/trainer/bead_stage_test.dart`.
> T5'inkiler: `lib/trainer/prepare/voice_scene.dart` (`VoiceScene`, `StandingScene`, `StageLevel`), `stair_scene.dart` içinde
> `SungScene`, `jelly_stage.dart` içinde `HeldText`, `HeldStagePage`, `heldWords`. Örnek test: `test/trainer/voice_stage_test.dart`.
> Tek ses ekranının sahnesi `lib/trainer/sing/dot_sphere.dart` (noktalar; kullanıcı seçti).

Sen bu işi başka bir oturumdan devralıyorsun; önceki konuşmayı görmüyorsun. Gerekli her şey bu
dosyada ve repodadır. Kullanıcıyla Türkçe yaz.

- **Repo:** `/Users/sevimm/Documents/Projects/vocalart` (Flutter). Uygulamanın adı **Vocalart**; kod ve
  belgelerde hâlâ "Resonia" ve `package:resonia` geçer.
- **Dal:** `tema-01` (`main`'in `5cb837a` commit'inden açıldı). T1 ve T2 bu dalda yerel commit olarak
  duruyor; GitHub'a gönderilmedi ve `main`'e alınmadı. Yeni klon ya da bulut oturumu bu işi görmez.
- İzlenmeyen dosyaların bir kısmı (`design-exports/`, `temp/`, `generated_images/`, `research_notes/`,
  `ob3.png` vb.) kullanıcınındır; dokunma.

## 1. İstenen

Kullanıcı bütün egzersizlerde tasarım bütünlüğü istedi: "alkış ve ritim temaları çok güzel. aynı nesneyi
kullan demiyorum ama tasarım olarak bütünlük sağlanmalı." Temayı onayladı ("seçtiğim ayarlar güzel. sadece
mavi renk hâkim olmasın … sonra değişebiliriz rengi ama tema uygun"), renkleri onayladı ("renkler güzel")
ve T3 ile kalanının yapılmasını istedi.

Kural: **sahne aynı, nesne farklı.** Başlık → ilerleme → etiketler → renkli sahne (soru sahnenin içinde,
beyaz) → şıklar → altta tek ana düğme. Her aile sahnede kendi nesnesini taşır.

Sıra T3 → T4 → T5 → T6. Her dilim tek başına yayınlanabilir olmalı. T1 ve T2 ayrı ayrı bitirilip görüntüyle
raporlandı.

**Kapsam dışı:** koro planının J2–J5 dilimleri (ezgi tekrarı `melody_echo.dart` = J2; eser takibi ve kayıt =
J3). Onların onayı ayrıdır: `docs/product/KORO_JOLE_TASARIM_2026-12-24.md`. Tanıtım sitesi de dışarıda.

## 2. Önce oku

1. `AGENTS.md` (proje kuralları; bağlayıcı).
2. `docs/product/TEMA_BUTUNLUGU_PLANI_2026-12-24.md`: planın tamamı. §3 ortak dil, §4 envanter, §5 dilimler ve
   kabul ölçütü.
3. `CURRENT_ROADMAP.md` ve `IMPLEMENTATION_LOG.md` içindeki TEMA-01 T1 ve T2 maddeleri.
4. `DESIGN.md` → "Exercise Families (TEMA-01)".
5. Tıklanabilir çalışma: `design-exports/tema-butunluk-2026-12-24/` (`nesneler.js` içinde boncuk ve fener
   çizimi, `sayfa.js` içinde renkler). Kullanıcının piyano kayıtlarını içerir; **yayınlama**.

## 3. Hazır ortak parçalar (yeniden yazma)

| Dosya | Ne verir |
|---|---|
| `lib/app/ui/stage_tone.dart` | `StageTone`: `rhythm` mavi, `direction` petrol, `distance` menekşe, `voice` mürdüm. Aile rengi yalnız burada değişir. `StageTheme` rengi sayfaya dağıtır |
| `lib/trainer/ui/exercise_page.dart` | `ExercisePage(tone, header, body, pinned)`: ortak iskelet |
| `lib/trainer/ui/exercise_header.dart` | `ExerciseHeader` (`category`, `progress`, `counter` "3/8", `chips`, `trailing`, `onInfo`), `ExerciseChip`, `showExerciseInfoSheet(footer:)` |
| `lib/trainer/ui/jelly_stage.dart` | `JellyStage` (soru, kısa satır, sahne, koyu zemindeki `band`), `StagePage`, `ListenAgainButton`, `showUnderStage`, `showStage` |
| `lib/trainer/ui/note_scene.dart` | `NoteScene`: balon ve fener. `count`, `heights`, `onsets`, `sound`, `mood`, `names`, `focus`, `dots` |
| `lib/features/rhythm_imitation/jelly_scene.dart` | Jöle ve top |
| `lib/trainer/learn/listen_stage.dart`, `listen_choice_screen.dart` | T2'nin örnek uygulaması; T3 için en iyi kalıp |
| `lib/trainer/learn/compare_buttons.dart` | "Senin seçtiğin / Doğrusu" |
| `lib/trainer/ui/shrink_or_scroll.dart` | `HeldRoom`: görünmeyen parçanın yerini tutar |

T2'de oturan davranışlar, aynen sürsün:

- Alttaki düğme durumu söyler: Dinle → Çalıyor… → Tekrar dinle → (cevaptan sonra) solda küçük "yeniden
  dinle" karesi + Sonraki.
- Soru ile sonuç aynı başlık yerinde değişir. Bütün olası yazıların yeri baştan tutulur (`titleRoom`,
  `HeldRoom`); cevap gelince sahne, şıklar ve alt düğme yerinden oynamaz.
- Şık sütunu sayısı en uzun kelimeye göre ölçülür. ✓/✕ şıkkın köşesine biner, yer kaplamaz.
- Küçük ekranda ses çalarken şıklar kendiliğinden görünür yere kayar.
- Koyu zemindeki düğmeler: ilk cevaptan önce örnekler, yanlış cevaptan sonra karşılaştırma.

## 4. Dilimler

### T3: soru ekranı

- **Dosyalar:** `lib/trainer/quiz/quiz_view.dart` (1787 satır), `lib/trainer/quiz/listen_disc.dart`,
  `lib/trainer/learn/lesson_flow.dart` (ders anlatımı).
- **`QuizView`'i açanlar:** `lesson_flow.dart`, `placement_flow.dart`, `review_cards.dart`, `session_end.dart`,
  `lib/trainer/practice/practice_setup.dart` (süreli olabilen serbest çalışma).
- **Beceriler:** nota, aralık, akor, dizi, yürüyüş. **Soru türleri:** `identify`, `yesNo`, `find`. Notada
  piyano klavyesiyle cevap ve kadanslı derece sorusu (`tonal`) da var.
- **Hedef:** noktalı başlık yerine `ExerciseHeader`; ortadaki disk yerine fener sahnesi (menekşe) ve alttaki
  çalma düğmesi; süre halkası yerine süre sahnenin koyu zemininde; ders anlatımında ortak başlık ve örnek
  sesler sahnede.
- **Kaybolmayacaklar:** "Bu adlar ne demek?" (`quiz_names_help`; yeni yeri sorunun altındaki kısa satır),
  "Farkı dinle" kartı ve `quiz_review`, `quiz_explain`, `quiz_what_is`, `quiz_find_*`, `quiz_target_play`,
  `quiz_status`, `quiz_streak`, art arda doğru serisi, "+1" hareketi, çıkış onayı ve bu sırada sürenin
  durması, iki yanlıştan sonra derste gelen cesaretlendirme, `stopWhen`, `record`, `allowRetry`.
- **Cevap sızmasın:** akorun ses sayısı, dizinin nota sayısı ve yürüyüşün akor sayısı seçenekler arasında
  değişiyorsa ipucudur; bekleyen sahne tek kapalı fener olsun. Mevcut kod "Evet" düğmesini cevaptan önce
  bilerek renksiz tutuyor; bu kalsın. Seviye testinde sahne yeni ipucu eklemez.
- **Ses eşlemesi:** sahne `TrainerAudio.play(spec, onStarted: …)` ile başlar. Notaların anı
  `SoundSpec.events[].startSeconds` içindedir; süreleri ayrıca elle yazma.
- `ListenDisc` ayrıca `wrong_note_screen.dart`, `voice_count.dart` (T4) ve `onboarding_flow.dart` içinde
  kullanılıyor. T3'te silme.
- **Elden geçecek testler:** `quiz_stable_disc_test`, `yes_no_disc_test`, `find_keys_test`,
  `progress_cues_test`, `note_names_test`, `interval_help_test`, `answer_layout_test` (quiz bölümü).

### T4: dikte ve oyun (kodlandı)

- **Dosyalar:** `lib/trainer/learn/dictation_pages.dart` (`MelodicDictationPage`), `lib/trainer/koro/dictation.dart`,
  `lib/trainer/koro/wrong_note_screen.dart`, `lib/trainer/koro/voice_count.dart`.
- **Hedef:** ezgi diktesinin iki ekranı tek görünümde birleşir; nesne ipte boncuk, cevaptan sonra ip ezginin
  şeklini alır. Yanlış notada boncuklara sahnede dokunulur. Kaç ses fenerle, cevaba kadar tek kapalı fener.
- **Yeni ton (kil), çalışmadaki değerler:** açık `field #92614A`, `deep #784D39`, `lift #C79C87`, `soft #F6E9E2`,
  `ink #784D39`; koyu `field #7A4F3B`, `deep #613D2D`, `lift #A98270`, `soft #46302A`, `ink #EBC4B1`.
  `stage_tone_test.dart` her tonun kontrastını otomatik sınar; geçmeyen değer düzeltilir.
- Dokunulan her boncuk ekran okuyucuda ayrı bir düğme olmalı, dokunma alanı yeterli olmalı.
- `dictation_pages.dart` içindeki ritim diktesi T2'de bitti. `_DictationPlayback` iki dikte arasında ortaktır;
  ritim tarafını bozma.

### T5: ses (kodlandı)

- **Dosyalar:** `lib/trainer/prepare/warm_up_screen.dart`, `lib/trainer/prepare/mic_check_screen.dart`,
  `lib/trainer/sing/sing_note_station_screen.dart`, `lib/trainer/learn/pitch_sing_card.dart`,
  `lib/trainer/learn/phrase_lesson_screen.dart`, `lib/trainer/koro/range_test.dart` (2288 satır).
- **Hedef:** `StageTone.voice` (mürdüm). Ses ısınmasında jöle basamak (kalıbı
  `lib/choir/app/choir_warm_up_screen.dart`), tek seste halka sahnede, ses aralığı ve mikrofon testinde ortak
  başlık ve sahne. Nefes halkası olduğu gibi kalır.
- Mikrofon yakalama, ölçüm, izin akışı ve kayıt davranışı değişmez. `AGENTS.md`'deki kaynak ayrımı (mock,
  synthetic, microphone, unverified) ve "ölçülmeyen değer null kalır" kuralı görünümde de geçerlidir.

### T6: sonuç ve çerçeve (kodlandı)

- **Dosyalar:** `lib/trainer/learn/listen_result.dart`, `session_end.dart`, `package_flow.dart` (seviye kontrolü),
  `lib/trainer/exam/`, `lib/trainer/ranking/duel_screen.dart`, `lib/choir/app/pulse_screen.dart`,
  `guided_block_screen.dart`, `rehearsal_warm_up_screen.dart`, `lib/features/learning/micro_lesson_screen.dart`,
  listeler (`lib/trainer/home/home_shell.dart`, `lib/trainer/koro/koro_hub.dart`, `lib/trainer/stats/`).
- **Hedef:** ortak sonuç düzeni; listelerdeki anlamsız kırmızı ikonlar kalkar. Sonuç metinlerinin anlamı aynen
  korunur (taslak ölçüt, "sıralanır, notlanmaz" gibi ifadeler).
- **T6'da kapanan taşmalar (320 px, 2× yazı):** `skill_radar.dart:241`, `stats_tab.dart:820`, `skill_screen.dart:514`,
  `kit.dart:2354` (İngilizce, iki yerde).

## 5. Değişmeyecekler

- Soru üretimi, sesler, puan, geçme ölçütü, cevap süresi, dinleme sayısı, kayıt biçimi. Bu iş yalnız görünümdür.
- Var olan düğme anahtarları (`Key`).
- **Cevaptan önce sahne cevabı ele vermez:** nesneler aynı boyda, aynı yükseklikte; sayıları soruya bağlı değil.
- Sahne yalnız gösterir; süre ölçmez, karar vermez. Hareket bitince kare istemez. "Hareketi azalt" açıkken
  zıplama ve salınım yoktur.
- Yeşil, sarı ve kırmızı aile rengi olmaz; sonucu anlatırlar. Renk tek başına bilgi taşımaz.
- `#2458BB` toplu bul-değiştir yapılmaz: La notasının rengidir.

## 6. Yetki sınırları

`AGENTS.md`'den: canlı ödeme, ücretli API, kullanıcı kaydı yükleme, mağaza yayını, satın alma, dış mesaj,
`git push` ve deployment ayrı kullanıcı yetkisi ister. Yerel commit de yalnız kullanıcı isterse yapılır;
T1 ve T2 onun isteğiyle commit edildi. Komşu `agoravoiceweb` reposuna dokunulmaz. Gerçek telefon, mikrofon ve eğitimci
kontrolleri testle geçmiş sayılmaz. Önceki oturumda danışman (`advisor`) aracının kullanılmaması kararlaştırıldı.

## 7. Kontrol

- Her dilimin kabul ölçütü planın §5'indedir: 320 ve 390 px, yazı 1× ve 2×, açık ve koyu, Türkçe ve
  İngilizce; yenilenen ekranlarda taşma yok; format, analiz ve bütün testler temiz.
- Proje komutu: `dart tool/quality_check.dart` (biçim → analiz → bütün testler). T2 sonunda durum: 3482 test
  geçti, 16 atlandı, analiz temiz.
- Testleri bölerken dosyaya göre böl. `--total-shards` her parçada bütün dosyaları yeniden derliyor; üç
  parça 15 dakikayı geçti ve makineyi (8 çekirdek, 16 GB) boğdu.
- Ekran turu: `flutter test --no-pub test/trainer/screenshot_tour_test.dart --dart-define=TOUR_DIR=<mutlak klasör>`;
  seçenekler `TOUR_WIDTH=320`, `TOUR_TEXT_SCALE=2`, `TOUR_DARK=true`, `TOUR_LANG=en`. Koro için
  `test/choir/choir_screenshot_tour_test.dart`. İki tur aynı anda koşabilir, dördü iki dakika sürdü.
- Testleri düzeltmeden önce ekrana gözle bak: her soru türünü birkaç anda (bekliyor, çalıyor, cevaplandı,
  yeniden çalıyor) PNG'ye çizen geçici bir test yaz, işin sonunda sil. Gerçek yazı tipi için
  `test/support/tour_fonts.dart` ve `theme: trainerTheme()` gerekir; yoksa yazılar kutu çıkar. ♭ ve ♯ yine kutu
  görünür, bu bilinen bir test sınırıdır.
- Örnek alınacak testler: `test/trainer/listen_stage_test.dart` (farklı doğru cevaplarda sahne pikseli
  pikseline aynı; çizimin zamanı gerçek sesle eşleşiyor; durunca kare yok) ve `answer_layout_test.dart`
  (cevap gelince hiçbir şey kaymıyor).
- Test tuzakları: `MaterialApp`'in `home`'unu değiştirerek sahneyi güncelleme, `ValueNotifier` kullan. Sahne
  durduğunda ilk `pump()` yalnız bekleyen işi çalıştırır, kareyi ikincisi çizer. Kaydırma animasyonu tek uzun
  `pump` ile bitmez.
- Kayıt biçimine yeni alan eklersen `test/trainer/fixtures/trainer_store_v1.json` da güncellenir.

## 8. Dilim bitince

`DESIGN.md`, plan belgesindeki durum sütunları, `CURRENT_ROADMAP.md` ve `IMPLEMENTATION_LOG.md` güncellenir.
Rapor Türkçe ve kısadır: ne değişti, önce/sonra görüntüsü, test sonucu, denenmeyenler.

T1 ve T2'de de denenmeyenler: gerçek iPhone ve Android'de akıcılık, kulakla ses-hareket uyumu, eğitimci görüşü.
